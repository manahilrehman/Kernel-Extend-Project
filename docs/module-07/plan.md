# Module 7: Virtio Disk Statistics (`diskstat`) — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 7 — Virtio Disk Statistics (`diskstat`)
- **Subsystem**: Block Device / Virtio Disk Driver (`kernel/virtio_disk.c`)
- **Target Kernel**: `xv6-riscv`
- **New System Call**: `int diskstat(struct disk_stats *st)`
- **Syscall Number**: `SYS_diskstat 34` (sequentially assigned after Module 1 `23–24`, Module 2 `25–27`, Module 3 `28`, Module 4 `29`, Module 5 `30–32`, and Module 6 `SYS_gettime 33`)
- **User Verification Utility**: `diskstat` (`user/diskstat.c`)
- **Automated Verification Script**: `scripts/run_module07_tests.sh`
- **Target Verification Log**: `logs/module-07/verification.log`
- **Difficulty**: Easy
- **Primary Objective**:
  Instrument the `xv6-riscv` Virtio block device driver (`kernel/virtio_disk.c`) to track low-level storage I/O usage metrics safely across SMP cores and interrupt contexts, and expose a consistent snapshot to user space via `diskstat(struct disk_stats *st)`:
  1. Define a shared `struct disk_stats` header (`kernel/diskstat.h`) accessible to both kernel and user space (`user/diskstat.c`) tracking read/write operation counts, cumulative 512-byte sectors read/written, cumulative bytes read/written, and device I/O error count.
  2. Instrument `virtio_disk_rw()` and `virtio_disk_intr()` in `kernel/virtio_disk.c` under `disk.vdisk_lock` so counters update atomically upon request completion without introducing lock ordering cycles or interrupt deadlocks.
  3. Expose a lock-protected snapshot helper `virtio_disk_stats(struct disk_stats *st)` called by `sys_diskstat()`, validating the user pointer and transferring data cleanly via `either_copyout()` **after** releasing `disk.vdisk_lock`.
  4. Validate all metrics, monotonicity invariants, cache-miss vs. cache-hit behavior (`bcache` `NBUF = 30`), and pointer boundary defenses via `user/diskstat.c` (`TC-001` through `TC-011`), while verifying 100% non-regression across Modules 1–6 (`TC-012` through `TC-017`).

---

## 2. Virtio Disk Driver & Buffer Cache Architecture

### 2.1 I/O Path in `xv6-riscv`
In `xv6-riscv`, filesystem block I/O flows through the buffer cache (`kernel/bio.c`) before reaching the Virtio MMIO block driver (`kernel/virtio_disk.c`):

- **Reads (`bread(dev, blockno)`)**:
  - Acquires `bcache.lock`, checks the `NBUF` (`30`) cached buffers.
  - On a **cache hit** (`b->valid == 1`), returns immediately without invoking the Virtio driver.
  - On a **cache miss** (`b->valid == 0`), invokes `virtio_disk_rw(b, 0)` to issue a `VIRTIO_BLK_T_IN` DMA request.
- **Writes (`bwrite(b)`)**:
  - Requires `holdingsleep(&b->lock)` and always invokes `virtio_disk_rw(b, 1)` to issue a `VIRTIO_BLK_T_OUT` DMA request.
- **Block vs. Sector Geometry**:
  - `BSIZE` in `kernel/fs.h` is `1024` bytes.
  - Virtio block devices address storage in `512`-byte sectors (`uint64 sector = b->blockno * (BSIZE / 512);`).
  - Therefore, every completed `virtio_disk_rw()` call transfers **`BSIZE / 512 = 2` sectors (`1024` bytes)**.

```mermaid
flowchart TD
    FS[Filesystem / Log Layer] --> BIO_R["bread(dev, blockno)<br/>(kernel/bio.c)"]
    FS --> BIO_W["bwrite(b)<br/>(kernel/bio.c)"]

    BIO_R --> HIT{"b->valid == 1?<br/>(NBUF = 30 cache)"}
    HIT -- Yes --> RET[Return cached buf<br/>No Virtio I/O]
    HIT -- No --> RW_R["virtio_disk_rw(b, 0)<br/>VIRTIO_BLK_T_IN"]
    BIO_W --> RW_W["virtio_disk_rw(b, 1)<br/>VIRTIO_BLK_T_OUT"]

    RW_R --> LOCK["acquire(&disk.vdisk_lock)<br/>Submit 3-desc chain & sleep"]
    RW_W --> LOCK
    LOCK --> INTR["virtio_disk_intr()<br/>Check status & wakeup(b)"]
    INTR --> ERR{"status != 0?"}
    ERR -- Yes --> INC_ERR["disk.stats.io_errors++"]
    ERR -- No --> DONE["virtio_disk_rw() resumes<br/>under disk.vdisk_lock"]
    DONE --> UPDATE["Increment read_ops / write_ops,<br/>sectors_*, bytes_*"]
    UPDATE --> UNLOCK["release(&disk.vdisk_lock)"]

    USER["User: diskstat(&st)"] --> SYS["sys_diskstat()<br/>Validate uaddr"]
    SYS --> SNAP["virtio_disk_stats(&kst)<br/>acquire/copy/release vdisk_lock"]
    SNAP --> COPYOUT["either_copyout(1, uaddr, &kst, sizeof(kst))"]
```

---

## 3. Data Structure Design (`kernel/diskstat.h`)

Create a shared header `kernel/diskstat.h` included by both kernel code (`kernel/virtio_disk.c`, `kernel/sysproc.c`) and user code (`user/diskstat.c`).

> [!NOTE]
> `kernel/types.h` does not have include guards. Consistent with `kernel/fdinfo.h`, `kernel/buf.h`, and `kernel/rtc.h`, `kernel/diskstat.h` avoids `#include "types.h"` directly and relies on `"types.h"` / `"kernel/types.h"` being included beforehand in each `.c` translation unit.

```c
#ifndef _DISKSTAT_H_
#define _DISKSTAT_H_

/* MODULE 7: Virtio Disk Statistics */
// Snapshot of Virtio block device I/O metrics
struct disk_stats {
  uint64 read_ops;        // Total completed block read requests
  uint64 write_ops;       // Total completed block write requests
  uint64 sectors_read;    // Cumulative 512-byte sectors read (read_ops * (BSIZE / 512))
  uint64 sectors_written; // Cumulative 512-byte sectors written (write_ops * (BSIZE / 512))
  uint64 bytes_read;      // Cumulative bytes read (read_ops * BSIZE)
  uint64 bytes_written;   // Cumulative bytes written (write_ops * BSIZE)
  uint64 io_errors;       // Cumulative Virtio device I/O errors (status != 0)
};

#endif // _DISKSTAT_H_
```

### Field Semantics & Invariants
| Field | Type | Unit | Update Rule |
| :--- | :--- | :--- | :--- |
| `read_ops` | `uint64` | Requests | `+1` per completed `virtio_disk_rw(b, 0)` |
| `write_ops` | `uint64` | Requests | `+1` per completed `virtio_disk_rw(b, 1)` |
| `sectors_read` | `uint64` | 512-byte sectors | `+(BSIZE / 512)` (`+2`) per completed read |
| `sectors_written` | `uint64` | 512-byte sectors | `+(BSIZE / 512)` (`+2`) per completed write |
| `bytes_read` | `uint64` | Bytes | `+BSIZE` (`+1024`) per completed read |
| `bytes_written` | `uint64` | Bytes | `+BSIZE` (`+1024`) per completed write |
| `io_errors` | `uint64` | Errors | `+1` in `virtio_disk_intr()` if `disk.info[id].status != 0` |

Using `uint64` counters prevents 32-bit wraparound under heavy I/O workloads and guarantees every field in `struct disk_stats` is naturally 8-byte aligned (`56` bytes total, zero padding holes).

---

## 4. Synchronization, Locking & Deadlock Avoidance (`kernel/virtio_disk.c`)

### 4.1 Embedding Counters in `struct disk`
Add `struct disk_stats stats;` inside `static struct disk` in `kernel/virtio_disk.c`, protected exclusively by the existing `disk.vdisk_lock` spinlock:

```c
static struct disk {
  ...
  struct spinlock vdisk_lock;
  /* MODULE 7: Virtio Disk Statistics */
  struct disk_stats stats;
} disk;
```

In `virtio_disk_init(void)`, zero-initialize `memset(&disk.stats, 0, sizeof(disk.stats));` after `initlock(&disk.vdisk_lock, "virtio_disk");`.

### 4.2 Why `disk.vdisk_lock` Prevents Deadlocks and Races
1. **Interrupt Safety (`push_off` / `pop_off`)**:
   - `acquire(&disk.vdisk_lock)` in `xv6-riscv` disables supervisor interrupts on the calling hart before spinning.
   - Therefore, a hart inside `virtio_disk_stats()` or `virtio_disk_rw()` holding `disk.vdisk_lock` can **never** be preempted by `virtio_disk_intr()` on the same hart, eliminating self-deadlock.
2. **Atomic Multi-Field Snapshot**:
   - `virtio_disk_stats(struct disk_stats *st)` acquires `disk.vdisk_lock`, copies `disk.stats` into `*st` in one critical section, and releases `disk.vdisk_lock`.
   - This guarantees snapshot consistency: `st->sectors_read == st->read_ops * (BSIZE / 512)` and `st->bytes_read == st->read_ops * BSIZE` hold even under concurrent multi-hart disk activity.
3. **No Lock Held Across `copyout()` or `sleep()`**:
   - `virtio_disk_rw()` updates `disk.stats` **after** the `while (b->disk == 1)` sleep loop completes (while `disk.vdisk_lock` is held, right before `release(&disk.vdisk_lock)`). Because `sleep()` releases `disk.vdisk_lock` prior to acquiring `p->lock`, no new lock-ordering edges are introduced.
   - `sys_diskstat()` copies `disk.stats` into a kernel stack `struct disk_stats kst` via `virtio_disk_stats(&kst)` (which releases `disk.vdisk_lock` before returning), and **then** invokes `either_copyout(1, uaddr, &kst, sizeof(kst))`. This prevents holding a spinlock while `copyout()` walks user page tables or invokes `vmfault()` / `kalloc()`.

```mermaid
sequenceDiagram
    participant U as user/diskstat
    participant S as sys_diskstat()
    participant D as virtio_disk.c
    participant H as Virtio Hardware

    Note over D,H: Path A: Instrumented Disk I/O
    D->>D: virtio_disk_rw(b, write): acquire(&disk.vdisk_lock)
    D->>H: Notify VIRTIO_MMIO_QUEUE_NOTIFY
    D->>D: sleep_prepare(b), release(&disk.vdisk_lock), sleep()
    H-->>D: IRQ -> virtio_disk_intr(): acquire(&disk.vdisk_lock)
    D->>D: Check disk.info[id].status (if != 0, stats.io_errors++)
    D->>D: b->disk = 0, wakeup(b), release(&disk.vdisk_lock)
    D->>D: virtio_disk_rw() wakes, re-acquires &disk.vdisk_lock
    D->>D: Update stats (read_ops/write_ops, sectors_*, bytes_*)
    D->>D: free_chain(), release(&disk.vdisk_lock)

    Note over U,D: Path B: Syscall Snapshot Read
    U->>S: diskstat(&st)
    S->>S: Validate uaddr (non-NULL, < MAXVA, no overflow)
    S->>D: virtio_disk_stats(&kst)
    D->>D: acquire(&disk.vdisk_lock) -> kst = disk.stats -> release(&disk.vdisk_lock)
    S->>U: either_copyout(1, uaddr, &kst, sizeof(kst))
    S-->>U: Return 0 (or -1 on fault)
```

### 4.3 `virtio_disk_intr()` Error Tracking Semantics
In `kernel/virtio_disk.c::virtio_disk_intr()` (lines 322–323):
```c
if (disk.info[id].status != 0) {
  disk.stats.io_errors++;
  panic("virtio_disk_intr status");
}
```
Recording `disk.stats.io_errors++` under `disk.vdisk_lock` before handling the unexpected hardware status preserves existing `xv6` fatal-device-error panic behavior (per `AGENTS.md` Rule 4.3) while ensuring `io_errors` is accurately instrumented and `0` under healthy QEMU disk I/O.

---

## 5. System Call Design & Wiring

### 5.1 Syscall Number Assignment
In `kernel/syscall.h`, register `SYS_diskstat` sequentially after Module 6 (`SYS_gettime 33`):
```c
/* MODULE 6: Real-Time Clock */
#define SYS_gettime     33
/* MODULE 7: Virtio Disk Statistics */
#define SYS_diskstat    34
```

### 5.2 Kernel Handler (`kernel/sysproc.c`)
Include `"diskstat.h"` in `kernel/sysproc.c` and implement `sys_diskstat()`:
```c
/* MODULE 7: Virtio Disk Statistics */
uint64
sys_diskstat(void)
{
  uint64 uaddr;
  struct disk_stats kst;

  argaddr(0, &uaddr);

  // Validate user-space pointer bounds against NULL, MAXVA, and uint64 wraparound
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct disk_stats))
    return -1;

  if (virtio_disk_stats(&kst) < 0)
    return -1;

  if (either_copyout(1, uaddr, &kst, sizeof(kst)) < 0)
    return -1;

  return 0;
}
```

### 5.3 Return Value & Error Semantics
- **`0`**: Valid user pointer; `struct disk_stats` successfully copied out to user space.
- **`-1`**:
  - `st == 0` (`NULL` pointer).
  - `uaddr >= MAXVA` or `uaddr > MAXVA - sizeof(struct disk_stats)` (boundary-straddling or overflow/wraparound address).
  - Unmapped user virtual address, kernel-space address (`0x80000000ULL`), or read-only user text page (rejected cleanly by `either_copyout()` -> `copyout()`).

### 5.4 Kernel & User Plumbing Checklist
| File | Modification |
| :--- | :--- |
| `kernel/diskstat.h` | New header defining `struct disk_stats` |
| `kernel/defs.h` | Forward-declare `struct disk_stats;` and prototype `int virtio_disk_stats(struct disk_stats *);` under `virtio_disk.c` |
| `kernel/virtio_disk.c` | Add `struct disk_stats stats;` to `disk`, init in `virtio_disk_init()`, increment on completion in `virtio_disk_rw()`, track `io_errors` in `virtio_disk_intr()`, implement `virtio_disk_stats()` |
| `kernel/syscall.h` | `#define SYS_diskstat 34` |
| `kernel/syscall.c` | `extern uint64 sys_diskstat(void);` and `[SYS_diskstat] = sys_diskstat,` |
| `kernel/sysproc.c` | `#include "diskstat.h"` and `sys_diskstat()` |
| `user/user.h` | `struct disk_stats; int diskstat(struct disk_stats *);` |
| `user/usys.pl` | `entry("diskstat");` |
| `Makefile` | Add `$U/_diskstat\` to `UPROGS` (preserving `$U/_datetest`, `$U/_permtest`, `$U/_dmesg`, `$U/_fdinfo`, `$U/_shmtest`, `$U/_pausetest`) |

---

## 6. Edge Cases & Defensive Programming

1. **Buffer Cache (`bcache`) Hit vs. Miss Behavior**:
   - Because `bcache` caches up to `NBUF = 30` blocks, reading a small file twice in a row hits memory (`b->valid == 1`) and will **not** increment `read_ops`.
   - `user/diskstat.c` explicitly accounts for this:
     - To test **disk read increments**, it creates/writes and reads a file spanning $> 30$ blocks (e.g., `36` blocks = `36 * 1024 = 36,864` bytes, or flushes `bcache` by touching `32+` distinct blocks) and reads it back, guaranteeing cache misses and `virtio_disk_rw(b, 0)` calls.
     - To test **cache-hit stability**, reading a small already-cached block does not trigger unnecessary disk I/O and keeps `read_ops` monotonic (`after >= before`).
2. **Proportionality & Exact Math**:
   - Every `virtio_disk_rw()` operates on one `struct buf` of `BSIZE` (`1024`) bytes = `2` 512-byte sectors.
   - Thus `sectors_read == read_ops * 2`, `sectors_written == write_ops * 2`, `bytes_read == read_ops * 1024`, and `bytes_written == write_ops * 1024` must hold at all times.
3. **Wraparound-Safe Pointer Bounds Validation**:
   - Checking `uaddr > MAXVA - sizeof(struct disk_stats)` avoids integer overflow when `uaddr` is near `UINT64_MAX` (e.g., `0xfffffffffffffff0ULL`) or straddles `MAXVA` (`MAXVA - 8`).
4. **User Stack Safety in `user/diskstat.c`**:
   - Any multi-block I/O buffers (e.g., `static char io_buf[BSIZE];`) must be allocated in `.bss` (`static`) rather than on `xv6`'s 4 KB (`USERSTACK = 1` page) user stack.
5. **Multi-Core SMP Safety**:
   - Forking concurrent child processes performing file reads/writes while the parent polls `diskstat(&st)` tests `disk.vdisk_lock` contention across 3 QEMU harts (`-smp 3`) without deadlock or torn counter reads.

---

## 7. Test-Driven Development (TDD) Task Card Mapping

A suite of 17 test cases (`TC-001` through `TC-017`) will be authored under `docs/module-07/tdd/` prior to kernel implementation:

| Task Card ID | Test Scenario / Objective | Target System Call(s) |
| :--- | :--- | :--- |
| **TC-001** | Boot baseline `diskstat(&st)` success & non-zero initial read activity | `diskstat(&st)` |
| **TC-002** | `read_ops`, `sectors_read`, and `bytes_read` increment on uncached disk reads | `diskstat()`, `open()`, `read()` |
| **TC-003** | `write_ops`, `sectors_written`, and `bytes_written` increment on disk writes | `diskstat()`, `open()`, `write()`, `unlink()` |
| **TC-004** | Exact sector (`* 2`) and byte (`* 1024`) proportionality invariants | `diskstat(&st)` |
| **TC-005** | Monotonic non-decreasing counter behavior across mixed I/O & idle periods | `diskstat()`, `pause()` |
| **TC-006** | Device `io_errors` counter baseline (`== 0` during healthy QEMU Virtio I/O) | `diskstat(&st)` |
| **TC-007** | Multi-process concurrent disk I/O and atomic snapshot consistency | `diskstat()`, `fork()`, `wait()` |
| **TC-008** | NULL pointer defense (`diskstat(0) == -1`) | `diskstat(0)` |
| **TC-009** | Invalid, unmapped, `MAXVA`/wraparound, kernel, and read-only pointer defense | `diskstat(bad_ptr)` |
| **TC-010** | Buffer cache hit vs. miss behavior (`bcache` `NBUF = 30` awareness) | `diskstat()`, `read()` |
| **TC-011** | System call dispatch number `34` (`SYS_diskstat`) and user stub/`Makefile` wiring | `diskstat()` |
| **TC-012** | Module 6 (`datetest`) non-regression verification | `datetest` binary execution |
| **TC-013** | Module 5 (`permtest`) non-regression verification | `permtest` binary execution |
| **TC-014** | Module 4 (`dmesg`) non-regression verification | `dmesg` binary execution |
| **TC-015** | Module 3 (`fdinfo`) non-regression verification | `fdinfo` binary execution |
| **TC-016** | Module 2 (`shmtest`) non-regression verification | `shmtest` binary execution |
| **TC-017** | Module 1 (`pausetest`) non-regression verification | `pausetest` binary execution |

---

## 8. Automated Test Runner & Verification Harness

### 8.1 Test Script (`scripts/run_module07_tests.sh`)
Following the pattern of `scripts/run_module06_tests.sh`:
1. Build `kernel/kernel` and `fs.img` using `make -j"$(nproc)" kernel/kernel fs.img`.
2. Boot QEMU with a watchdog timeout (`240s`).
3. Sequentially execute in the `xv6` shell:
   - `diskstat` (Module 7 verification -> `=== ALL MODULE 7 TESTS PASSED ===`)
   - `datetest` (Module 6 non-regression -> `=== ALL MODULE 6 TESTS PASSED ===`)
   - `permtest` (Module 5 non-regression -> `=== ALL MODULE 5 TESTS PASSED ===`)
   - `dmesg` (Module 4 non-regression -> `=== ALL MODULE 4 TESTS PASSED ===`)
   - `fdinfo` (Module 3 non-regression -> `=== ALL MODULE 3 TESTS PASSED ===`)
   - `shmtest` (Module 2 non-regression -> `=== ALL MODULE 2 TESTS PASSED ===`)
   - `pausetest` (Module 1 non-regression -> `=== ALL MODULE 1 TESTS PASSED ===`)
4. Capture full build, boot, and serial console output to `logs/module-07/verification.log` and archive a timestamped copy to `logs/module-07/diskstat_<timestamp>.log`.
5. Grep `logs/module-07/verification.log` for `[TC-001]` through `[TC-011]` pass lines and non-regression banners `TC-012` through `TC-017`, returning exit code `0` only on a 100% pass rate.

---

## 9. Implementation Sequence Flowchart

```mermaid
flowchart LR
    P1[1. Plan: docs/module-07/plan.md] --> P2[2. TDD Task Cards:<br/>TC-001 to TC-017]
    P2 --> P3[3. Driver & Shared Header:<br/>kernel/diskstat.h, virtio_disk.c, defs.h]
    P3 --> P4[4. Syscall Wiring:<br/>syscall.h, syscall.c, sysproc.c]
    P4 --> P5[5. User Suite & Build:<br/>user.h, usys.pl, diskstat.c, Makefile]
    P5 --> P6[6. Verification Execution:<br/>scripts/run_module07_tests.sh]
    P6 --> P7[7. Confirm 100% Pass in<br/>logs/module-07/verification.log]
```
