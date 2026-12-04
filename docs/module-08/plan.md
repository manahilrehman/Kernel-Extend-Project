# Module 8: Lock Statistics (`lockstat`) — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 8 — Lock Statistics (`lockstat`)
- **Subsystem**: Atomics, Spinlocks, and Sleep-Locks (`kernel/spinlock.c`, `kernel/sleeplock.c`)
- **Target Kernel**: `xv6-riscv`
- **New System Call**: `int lockstat(struct lock_stat *buf, int max)`
- **Syscall Number**: `SYS_lockstat 35` (sequentially assigned after Module 1 `23–24`, Module 2 `25–27`, Module 3 `28`, Module 4 `29`, Module 5 `30–32`, Module 6 `33`, and Module 7 `SYS_diskstat 34`)
- **User Verification Utility**: `lockstattest` (`user/lockstattest.c`)
- **Automated Verification Script**: `scripts/run_module08_tests.sh`
- **Target Verification Log**: `logs/module-08/verification.log`
- **Difficulty**: Medium
- **Primary Objective**:
  Instrument `xv6-riscv`'s core synchronization primitives (`struct spinlock` and `struct sleeplock`) to record per-lock acquisition counts, contention iterations/wait cycles, and cumulative hold durations using RISC-V's hardware `r_time()` counter, and expose a lock-free/deadlock-free snapshot of all active kernel locks to user space via `lockstat(struct lock_stat *buf, int max)`:
  1. Extend `struct spinlock` (`kernel/spinlock.h`) and `struct sleeplock` (`kernel/sleeplock.h`) with per-lock metrics (`acq_count`, `spin_iters` / `contention_count`, `wait_cycles`, `hold_cycles`, `acq_time`, `reg_id`) updated directly inside `acquire()`, `release()`, `acquiresleep()`, and `releasesleep()` with zero recursive lock acquisitions.
  2. Maintain a central lock registry (`kernel/lockstat.c` or inside `kernel/spinlock.c`) protected by a raw atomic flag (`reg_flag`, never registered as a tracked lock) with clean slot recycling (`destroylock()`) when dynamic locks such as `pipe` (`kernel/pipe.c`) are freed.
  3. Define a shared user/kernel header (`kernel/lockstat.h`) with `struct lock_stat` (`64` bytes, naturally aligned) and implement `sys_lockstat()` validating `buf`, `max`, `MAXVA` bounds, and copying entries safely via `either_copyout()` **without holding any spinlocks**.
  4. Verify instrumentation, contention tracking, boundary defenses, and SMP safety in `user/lockstattest.c` (`TC-001` through `TC-011`) while preserving 100% non-regression across Modules 1–7 (`TC-012` through `TC-018`).

---

## 2. Kernel Lock Inventory & Instrumentation Architecture

### 2.1 Active Locks in `xv6-riscv`
Inspection of all `initlock()` and `initsleeplock()` sites in `kernel/*.c` reveals the exact lock topology at boot and runtime:
- **Singleton Spinlocks (~11)**: `bcache` (`bio.c`), `cons` (`console.c`), `ftable` (`file.c`), `itable` (`fs.c`), `kmem` (`kalloc.c`), `klog` & `klog_copy` (`klog.c`), `log` (`log.c`), `pr` (`printk.c`), `nextpid` & `wait_lock` (`proc.c`), `rtc` (`rtc.c`), `shmtab` (`shm.c`), `time` (`trap.c`), `uart` (`uart.c`), `virtio_disk` (`virtio_disk.c`).
- **Array Spinlocks**: `NPROC` (`64`) `"proc"` spinlocks (`proc.c`).
- **Sleep-Locks + Internal Spinlocks**: `NBUF` (`30`) `"buffer"` sleeplocks (`bio.c`) and `NINODE` (`50`) `"inode"` sleeplocks (`fs.c`), each embedding an internal `"sleep lock"` spinlock (`lk->lk`).
- **Dynamic Heap Spinlocks**: `"pipe"` spinlocks allocated in `pipealloc()` and freed via `kfree()` in `pipeclose()` (`pipe.c`).

Total baseline boot locks: ~`155` spinlocks + `80` sleeplocks = ~`235` registered locks. A central registry capacity of **`MAX_LOCK_STATS = 512`** comfortably accommodates all static locks plus `250+` concurrent dynamic pipes.

### 2.2 Spinlock Instrumentation (`kernel/spinlock.h`, `kernel/spinlock.c`)
Extend `struct spinlock`:
```c
struct spinlock {
  uint locked; // Is the lock held?

  // For debugging:
  char *name;      // Name of lock.
  struct cpu *cpu; // The cpu holding the lock.

  /* MODULE 8: Lock Statistics */
  uint64 acq_count;   // Total successful acquisitions
  uint64 spin_iters;  // Total contended spin-loop iterations
  uint64 wait_cycles; // Cumulative r_time() ticks spent spinning
  uint64 hold_cycles; // Cumulative r_time() ticks lock was held
  uint64 acq_time;    // r_time() timestamp recorded on acquisition
  int reg_id;         // Slot index in central lock registry
};
```

Instrumentation in `acquire(struct spinlock *lk)` and `release(struct spinlock *lk)`:
1. **`acquire(lk)`**:
   - Calls `push_off()` and checks `holding(lk)` (preserving panic invariant).
   - Reads `uint64 t_start = r_time();` (single RISC-V `csrr time` instruction — 10 MHz clock on QEMU `virt`, zero locks or memory allocation).
   - Spins in `while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0) { spins++; }`.
   - Reads `uint64 t_acq = r_time();`.
   - Records `lk->cpu = mycpu();` and `lk->acq_time = t_acq;`.
   - Atomically increments `lk->acq_count`, and if `spins > 0`, adds `spins` to `lk->spin_iters` and `t_acq - t_start` to `lk->wait_cycles`.
2. **`release(lk)`**:
   - Checks `holding(lk)`.
   - Computes `uint64 held = r_time() - lk->acq_time;` and atomically adds `held` to `lk->hold_cycles`.
   - Clears `lk->cpu = 0;`, releases `lk->locked` with `__ATOMIC_RELEASE`, and calls `pop_off()`.

### 2.3 Sleep-Lock Instrumentation (`kernel/sleeplock.h`, `kernel/sleeplock.c`)
Extend `struct sleeplock`:
```c
struct sleeplock {
  uint locked;        // Is the lock held?
  struct spinlock lk; // spinlock protecting this sleep lock

  // For debugging:
  char *name; // Name of lock.
  int pid;    // Process holding lock

  /* MODULE 8: Lock Statistics */
  uint64 acq_count;        // Total acquisitions
  uint64 contention_count; // Contended sleep-wait yields
  uint64 wait_cycles;      // Cumulative r_time() ticks spent waiting
  uint64 hold_cycles;      // Cumulative r_time() ticks lock was held
  uint64 acq_time;         // r_time() timestamp when acquired
  int reg_id;              // Slot index in central lock registry
};
```

Instrumentation in `acquiresleep()` and `releasesleep()`:
- **`acquiresleep(lk)`**: Records `t_start = r_time();` before acquiring `lk->lk`. Each iteration where `lk->locked` is already `1` increments `sleep_waits++` before `sleep()`. Once `lk->locked = 1` is obtained, captures `t_acq = r_time()`, stores `lk->acq_time = t_acq`, increments `lk->acq_count`, and if `sleep_waits > 0`, adds `sleep_waits` to `lk->contention_count` and `t_acq - t_start` to `lk->wait_cycles`.
- **`releasesleep(lk)`**: Under `lk->lk`, computes `held = r_time() - lk->acq_time;` and adds `held` to `lk->hold_cycles` before clearing `lk->locked` and calling `wakeup(lk)`.

```mermaid
flowchart TD
    ACQ["acquire(lk)"] --> OFF["push_off() & check !holding(lk)"]
    OFF --> T0["t_start = r_time()"]
    T0 --> CAS{"__atomic_exchange_n(&lk->locked, 1) != 0?"}
    CAS -- Yes (Contended) --> SPIN["spins++"]
    SPIN --> CAS
    CAS -- No (Acquired) --> T1["t_acq = r_time()<br/>lk->cpu = mycpu(); lk->acq_time = t_acq"]
    T1 --> STATS["acq_count++<br/>if (spins > 0): spin_iters += spins; wait_cycles += (t_acq - t_start)"]
    STATS --> CRIT["Critical Section"]
    CRIT --> REL["release(lk):<br/>held = r_time() - lk->acq_time<br/>hold_cycles += held<br/>lk->cpu = 0; __atomic_store_n(&lk->locked, 0)<br/>pop_off()"]
```

---

## 3. Deadlock-Free Central Lock Registry & Snapshot Mechanism

### 3.1 Avoiding Recursion, Deadlocks, and Dangling Pointers
Instrumenting core locks (`pr.lock`, `kmem.lock`, `tickslock`, `p->lock`) creates three potential hazards that this design explicitly eliminates:

1. **No Recursive Lock Acquisition**:
   - `acquire()` and `release()` **never** call `initlock()`, `myproc()`, `printk()`, `kalloc()`, or any registry lock; they only touch fields embedded inside `lk` and `r_time()`.
   - The central lock registry itself is protected by a raw atomic spin flag (`static volatile uint reg_flag = 0;` with `push_off()`/`pop_off()`), **not** a `struct spinlock`. Thus `initlock()` never recurses into `acquire()`.
2. **No Target-Lock Acquisition During `lockstat()`**:
   - `lockstat()` **never** calls `acquire(lk)` or `acquiresleep(lk)` on any registered lock. Doing so would violate `xv6` lock ordering, perturb contention statistics, and risk deadlocks across harts.
   - Instead, under `reg_flag`, the snapshot collector reads each active lock's counters lock-free via `__atomic_load_n(..., __ATOMIC_RELAXED)`.
3. **No Spinlocks Held Across `either_copyout()` & No Stack Overflow**:
   - `512 * sizeof(struct lock_stat)` (`32 KB`) cannot fit on `xv6`'s `4 KB` kernel stack.
   - Similar to `kernel/klog.c::klog_to_user()`, `kernel/lockstat.c` maintains a static staging buffer `static struct lock_stat snap_buf[MAX_LOCK_STATS];` serialized by a **`sleeplock` (`snap_lock`)** (initialized in `lockstat_init()`):
     1. `acquiresleep(&snap_lock)` serializes concurrent `lockstat()` syscalls.
     2. Briefly acquire `reg_flag` (`push_off`), copy all active lock entries into `snap_buf`, release `reg_flag` (`pop_off`).
     3. With **zero spinlocks held**, copy `count` entries to user space via `either_copyout(1, uaddr, snap_buf, count * sizeof(struct lock_stat))` (safe even if `copyout` triggers `vmfault()` / `kalloc()`).
     4. `releasesleep(&snap_lock)`.
4. **Dynamic Pipe Lock Lifecycle (`destroylock()`)**:
   - Because `pipealloc()` initializes `&pi->lock` on `kalloc()` memory (which contains non-zero leftover bytes rather than `.bss` zeros) and `pipeclose()` calls `kfree(pi)`, `initlock()` scans active slots for an exact `ptr == lk` match before allocating a free slot (never trusting uninitialized `reg_id`), and `pipeclose()` calls `destroylock(&pi->lock)` right before `kfree((char *)pi)` to mark the slot inactive and prevent dangling pointers or slot exhaustion.

```mermaid
sequenceDiagram
    participant U as user/lockstattest
    participant S as sys_lockstat()
    participant R as lockstat.c (Registry)
    participant H as Other Harts (acquire/release)

    Note over H: Other harts update lk->acq_count, spin_iters,<br/>wait_cycles, hold_cycles atomically via r_time()

    U->>S: lockstat(buf, max)
    S->>S: Validate buf != 0, max > 0, buf < MAXVA
    S->>R: lockstat_copy_to_user(uaddr, max)
    R->>R: acquiresleep(&snap_lock)
    R->>R: Acquire raw atomic reg_flag (push_off)
    loop For each active slot in lock_registry[0..511]
        R->>R: __atomic_load_n counters & locked state (NO acquire(lk)!)
        R->>R: Write entry into static snap_buf[count++]
    end
    R->>R: Release reg_flag (pop_off)
    Note over R: Zero spinlocks held during copyout!
    R->>U: either_copyout(1, uaddr, snap_buf, count * sizeof(struct lock_stat))
    R->>R: releasesleep(&snap_lock)
    S-->>U: Return count (or -1 on fault/error)
```

---

## 4. Shared Header & Syscall Interface (`kernel/lockstat.h`, `SYS_lockstat = 35`)

### 4.1 Shared Structure (`kernel/lockstat.h`)
Included by both kernel (`kernel/spinlock.c`, `kernel/sleeplock.c`, `kernel/lockstat.c`, `kernel/sysproc.c`) and user space (`user/lockstattest.c`), without `#include "types.h"` (consistent with `kernel/fdinfo.h`, `kernel/rtc.h`, and `kernel/diskstat.h`):

```c
#ifndef _LOCKSTAT_H_
#define _LOCKSTAT_H_

/* MODULE 8: Lock Statistics */
#define LOCK_NAME_MAX   24
#define LOCK_TYPE_SPIN  0
#define LOCK_TYPE_SLEEP 1
#define MAX_LOCK_STATS  512

struct lock_stat {
  char name[LOCK_NAME_MAX]; // Null-terminated lock name
  int type;                 // LOCK_TYPE_SPIN (0) or LOCK_TYPE_SLEEP (1)
  int held;                 // 1 if held at snapshot time, 0 otherwise
  uint64 acq_count;         // Total acquisition count
  uint64 spin_iters;        // Contention iterations (spin loops or sleep waits)
  uint64 wait_cycles;       // Cumulative r_time() cycles spent waiting
  uint64 hold_cycles;       // Cumulative r_time() cycles spent holding
};

#endif // _LOCKSTAT_H_
```

### 4.2 System Call Number & Signature
- **`kernel/syscall.h`**:
  ```c
  /* MODULE 7: Virtio Disk Statistics */
  #define SYS_diskstat    34
  /* MODULE 8: Lock Statistics */
  #define SYS_lockstat    35
  ```
- **User Prototype (`user/user.h`)**:
  ```c
  /* MODULE 8: Lock Statistics */
  struct lock_stat;
  int lockstat(struct lock_stat *, int);
  ```
- **User Stub (`user/usys.pl`)**:
  ```perl
  # MODULE 8: Lock Statistics
  entry("lockstat");
  ```
- **Kernel Handler (`kernel/sysproc.c::sys_lockstat()`)**:
  ```c
  /* MODULE 8: Lock Statistics */
  uint64
  sys_lockstat(void)
  {
    uint64 uaddr;
    int max;

    argaddr(0, &uaddr);
    argint(1, &max);

    if (uaddr == 0 || max <= 0 || uaddr >= MAXVA)
      return -1;

    return lockstat_to_user(uaddr, max);
  }
  ```
- **Bounds Validation & Return Semantics**:
  Inside `lockstat_to_user(uint64 uaddr, int max)`:
  1. Cap `req = (max > MAX_LOCK_STATS) ? MAX_LOCK_STATS : max;`.
  2. Snapshot up to `req` active lock entries into `snap_buf` (`count <= req`).
  3. Compute `uint64 bytes = (uint64)count * sizeof(struct lock_stat);`.
  4. Verify `uaddr <= MAXVA - bytes` (preventing `uint64` wraparound and `MAXVA` overrun).
  5. Transfer via `either_copyout(1, uaddr, snap_buf, bytes)`. Return `-1` if `either_copyout()` fails (unmapped user VA, kernel address `0x80000000`, read-only user text page).
  6. Return `count` (`>= 0`, actual number of entries copied) on success.

### 4.3 Files to Create / Modify (When Implementing)
| File | Role |
| :--- | :--- |
| `kernel/lockstat.h` | Shared `struct lock_stat`, `LOCK_TYPE_*`, `MAX_LOCK_STATS` |
| `kernel/lockstat.c` | Central lock registry (`reg_flag`), `lockstat_init()`, register/unregister helpers, `lockstat_to_user()` |
| `kernel/spinlock.h` | Add instrumentation fields & `reg_id` to `struct spinlock` |
| `kernel/spinlock.c` | Update `initlock()`, `acquire()`, `release()`, add `destroylock()` |
| `kernel/sleeplock.h` | Add instrumentation fields & `reg_id` to `struct sleeplock` |
| `kernel/sleeplock.c` | Update `initsleeplock()`, `acquiresleep()`, `releasesleep()` |
| `kernel/pipe.c` | Call `destroylock(&pi->lock)` in `pipeclose()` before `kfree()` |
| `kernel/main.c` | Call `lockstat_init()` on hart 0 after `procinit()`/`binit()` |
| `kernel/defs.h` | Declare `lockstat_init()`, `lockstat_to_user()`, `destroylock()`, registry helpers |
| `kernel/syscall.h` | `#define SYS_lockstat 35` |
| `kernel/syscall.c` | Register `sys_lockstat` at `[SYS_lockstat]` |
| `kernel/sysproc.c` | Implement `sys_lockstat()` |
| `user/user.h`, `user/usys.pl` | Declare `lockstat()` and generate `ecall` stub |
| `Makefile` | Add `$K/lockstat.o` to `OBJS` and `$U/_lockstattest\` to `UPROGS` |
| `user/lockstattest.c` | Automated user test suite covering `TC-001`–`TC-011` |
| `scripts/run_module08_tests.sh` | Automated build, QEMU runner, and Module 1–8 verification script |

---

## 5. Edge Cases & Defensive Programming

1. **Early Boot Initialization Order**:
   - `klog_init()`, `printkinit()`, `kinit()`, and `kvminit()` run **before** `lockstat_init()`.
   - Because `lock_registry` and `reg_flag` reside in `.bss` (`0`-initialized), `lockstat_register_*()` works immediately from the very first `initlock()` call at boot; `lockstat_init()` only needs to initialize `snap_lock` (`initsleeplock(&snap_lock, "lockstat_snap")`) once `procinit()` / `sleeplock` infrastructure is ready!
   - Wait: `initsleeplock(&snap_lock, "lockstat_snap")` itself calls `initlock()`, which safely registers `"lockstat_snap"` without deadlock.
2. **User Stack Safety in `user/lockstattest.c`**:
   - An array of `512` `struct lock_stat` entries is `32 KB`, which exceeds `xv6`'s `4 KB` user stack (`USERSTACK = 1`).
   - All large `struct lock_stat` buffers in `user/lockstattest.c` **must** be `static` in `.bss` (e.g., `static struct lock_stat stats_a[MAX_LOCK_STATS]; static struct lock_stat stats_b[MAX_LOCK_STATS];`).
3. **Dynamic Pipe Cleanup**:
   - Creating and closing pipes in a loop (`TC-007`) must not leak registry slots or leave freed pointers in `lock_registry`.
4. **Pointer & Integer Boundary Validation**:
   - Reject `buf == 0`, `max <= 0`, `max` negative (`-1`), unmapped user VA, `MAXVA`, struct-straddling boundary `MAXVA - 16`, `UINT64_MAX` wraparound, kernel RAM (`0x80000000ULL`), and read-only user text pages.

---

## 6. Test-Driven Development (TDD) Task Card Mapping

A suite of 18 test cases (`TC-001` through `TC-018`) will be authored under `docs/module-08/tdd/` prior to implementation:

| Task Card ID | Test Scenario / Objective | Target System Call(s) |
| :--- | :--- | :--- |
| **TC-001** | Baseline `lockstat()` snapshot & active kernel spinlock discovery | `lockstat(buf, max)` |
| **TC-002** | Sleep-lock instrumentation (`buffer`, `inode`) & type differentiation | `lockstat(buf, max)` |
| **TC-003** | Spinlock `acq_count` and `hold_cycles` advancement under kernel activity | `lockstat()`, `fork()`, `wait()` |
| **TC-004** | Sleep-lock `acq_count` and `hold_cycles` advancement under file I/O | `lockstat()`, `open()`, `write()`, `read()` |
| **TC-005** | Multi-core SMP contention stress test (`spin_iters` / `wait_cycles` & deadlock-free polling) | `lockstat()`, `fork()`, `pipe()`, `wait()` |
| **TC-006** | Bounded buffer truncation (`max = 1`, `max = 5`) returns exact `max` entries | `lockstat(buf, max)` |
| **TC-007** | Dynamic lock lifecycle (`pipe` alloc/close slot recycling, no slot leak or crash) | `lockstat()`, `pipe()`, `close()` |
| **TC-008** | Monotonicity invariant on static kernel lock counters across snapshots | `lockstat()` |
| **TC-009** | Invalid argument & NULL pointer defense (`buf == 0`, `max <= 0`) | `lockstat(0, ...)` |
| **TC-010** | Invalid, unmapped, `MAXVA`/wraparound, kernel, and read-only pointer defense | `lockstat(bad_ptr, max)` |
| **TC-011** | System call dispatch number `35` (`SYS_lockstat`), shared header & `Makefile` wiring | `lockstat()` |
| **TC-012** | Module 7 (`diskstat`) non-regression verification | `diskstat` binary execution |
| **TC-013** | Module 6 (`datetest`) non-regression verification | `datetest` binary execution |
| **TC-014** | Module 5 (`permtest`) non-regression verification | `permtest` binary execution |
| **TC-015** | Module 4 (`dmesg`) non-regression verification | `dmesg` binary execution |
| **TC-016** | Module 3 (`fdinfo`) non-regression verification | `fdinfo` binary execution |
| **TC-017** | Module 2 (`shmtest`) non-regression verification | `shmtest` binary execution |
| **TC-018** | Module 1 (`pausetest`) non-regression verification | `pausetest` binary execution |

---

## 7. Automated Test Runner & Verification Harness

### 7.1 Test Script (`scripts/run_module08_tests.sh`)
1. Build `kernel/kernel` and `fs.img` via `make -j"$(nproc)" kernel/kernel fs.img`.
2. Boot QEMU with a `240s` watchdog timeout.
3. Run sequentially in the `xv6` shell:
   - `lockstattest` (`=== ALL MODULE 8 TESTS PASSED ===`)
   - `diskstat` (`=== ALL MODULE 7 TESTS PASSED ===`)
   - `datetest` (`=== ALL MODULE 6 TESTS PASSED ===`)
   - `permtest` (`=== ALL MODULE 5 TESTS PASSED ===`)
   - `dmesg` (`=== ALL MODULE 4 TESTS PASSED ===`)
   - `fdinfo` (`=== ALL MODULE 3 TESTS PASSED ===`)
   - `shmtest` (`=== ALL MODULE 2 TESTS PASSED ===`)
   - `pausetest` (`=== ALL MODULE 1 TESTS PASSED ===`)
4. Capture full output to `logs/module-08/verification.log` and archive `logs/module-08/lockstattest_<timestamp>.log`.
5. Validate `[TC-001]`–`[TC-011]` pass lines and non-regression banners `TC-012`–`TC-018`, returning `0` only on a 100% pass rate.

---

## 8. Implementation Sequence Flowchart

```mermaid
flowchart LR
    P1[1. Plan: docs/module-08/plan.md] --> P2[2. TDD Task Cards:<br/>TC-001 to TC-018]
    P2 --> P3[3. Lock Headers & Registry:<br/>lockstat.h, lockstat.c, spinlock.*, sleeplock.*]
    P3 --> P4[4. Pipe Cleanup & Syscall Wiring:<br/>pipe.c, main.c, defs.h, syscall.*, sysproc.c]
    P4 --> P5[5. User Test & Build:<br/>user.h, usys.pl, lockstattest.c, Makefile]
    P5 --> P6[6. Verification Execution:<br/>scripts/run_module08_tests.sh]
    P6 --> P7[7. Confirm 100% Pass in<br/>logs/module-08/verification.log]
```
