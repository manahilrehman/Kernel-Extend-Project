# Module 2: Shared Memory — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 2 — Shared Memory
- **Subsystem**: Memory Management & Inter-Process Communication (Pages Mapped into Two Processes)
- **Target Kernel**: `xv6-riscv`
- **New System Calls**:
  - `int shmget(int key, int size)`
  - `void *shmat(int shmid)`
  - `int shmdt(const void *addr)`
- **User Verification Utility**: `shmtest` (`user/shmtest.c`)
- **Primary Objective**: Facilitate ultra-low-latency, high-bandwidth Inter-Process Communication (IPC) by introducing a kernel-managed shared memory subsystem. This subsystem allocates physical memory frames (`kalloc()`), coordinates reference counts, and concurrently maps the exact same physical frame(s) into the user virtual address spaces of two or more distinct processes. This enables direct read/write sharing without kernel memory copies (`copyin`/`copyout`).

---

## 2. Architectural Analysis & xv6 Memory Subsystem Reference

### 2.1 The Concept of Shared Physical Frames
In standard `xv6-riscv`, each user process has an isolated page table (`p->pagetable`). Memory between virtual address `0` and `p->sz` maps to private physical frames allocated via `kalloc()`. When `fork()` is called, `uvmcopy()` allocates entirely separate physical pages and duplicates the contents.

Module 2 extends xv6 virtual memory by allowing two or more independent process page tables to contain Page Table Entries (PTEs) that point to the **exact same physical frame (Physical Address `pa`)**, with full User Read/Write permissions (`PTE_R | PTE_W | PTE_U | PTE_V`).

```mermaid
graph TD
    subgraph Process 1 Virtual Address Space
        P1_HEAP[Heap / sbrk: 0x0000 - 0x4000]
        P1_SHM[Shared Virtual Page: 0x3FFFD0000]
        P1_TRAP[TRAPFRAME / TRAMPOLINE]
    end

    subgraph Kernel Shared Memory Subsystem
        SHM_TAB["shmtab[shmid]<br/>key = 1001<br/>refcount = 2<br/>frame = 0x87FF0000"]
    end

    subgraph Physical RAM
        PHYS_PAGE["Physical Page Frame<br/>(PA: 0x87FF0000)<br/>Direct Zero-Copy Read/Write"]
    end

    subgraph Process 2 Virtual Address Space
        P2_HEAP[Heap / sbrk: 0x0000 - 0x6000]
        P2_SHM[Shared Virtual Page: 0x3FFFD0000]
        P2_TRAP[TRAPFRAME / TRAMPOLINE]
    end

    P1_SHM -- "PTE (PTE_R|PTE_W|PTE_U)" --> PHYS_PAGE
    P2_SHM -- "PTE (PTE_R|PTE_W|PTE_U)" --> PHYS_PAGE
    SHM_TAB -- "manages frame & refcount" --> PHYS_PAGE
```

---

### 2.2 Sequence of Operations: Creation, Mapping, Sharing & Cleanup

```mermaid
sequenceDiagram
    autonumber
    participant P1 as Process 1 (Creator)
    participant K as xv6 Kernel (SHM Table & VM)
    participant P2 as Process 2 (Peer)
    participant RAM as Physical Page (kalloc)

    P1->>K: shmget(key=1001, size=4096)
    K->>RAM: kalloc() & memset(0, PGSIZE)
    K->>K: Allocate shmtab slot (shmid=0, key=1001, refcount=0)
    K-->>P1: return shmid (0)

    P1->>K: shmat(shmid=0)
    K->>K: mappages(P1->pagetable, va1, PGSIZE, pa, PTE_R|PTE_W|PTE_U)
    K->>K: shmtab[0].refcount++ (now 1)
    K-->>P1: return va1 (e.g. 0x3FFFE0000)

    P2->>K: shmget(key=1001, size=4096)
    K->>K: Match existing key=1001 in shmtab
    K-->>P2: return shmid (0)

    P2->>K: shmat(shmid=0)
    K->>K: mappages(P2->pagetable, va2, PGSIZE, pa, PTE_R|PTE_W|PTE_U)
    K->>K: shmtab[0].refcount++ (now 2)
    K-->>P2: return va2 (e.g. 0x3FFFE0000)

    Note over P1,P2: Direct zero-copy data exchange via shared physical frame

    P1->>K: shmdt(va1)
    K->>K: uvmunmap(P1->pagetable, va1, 1, do_free=0)
    K->>K: shmtab[0].refcount-- (now 1)
    K-->>P1: return 0 (Success)

    P2->>K: shmdt(va2)
    K->>K: uvmunmap(P2->pagetable, va2, 1, do_free=0)
    K->>K: shmtab[0].refcount-- (now 0)
    K->>RAM: kfree(pa) [All references released]
    K->>K: Clear shmtab[0] (valid=0)
    K-->>P2: return 0 (Success)
```

---

### 2.3 User Virtual Memory Placement Strategy

A critical design choice is where shared memory pages are mapped in the user virtual address space:

```text
+---------------------------------------+ 0x4000000000 (MAXVA)
| Trampoline Page                       |
+---------------------------------------+ 0x3FFFFFF000 (TRAMPOLINE = MAXVA - PGSIZE)
| Trapframe Page                        |
+---------------------------------------+ 0x3FFFFFE000 (TRAPFRAME = TRAMPOLINE - PGSIZE)
| Guard Page (Unmapped)                 |
+---------------------------------------+ 0x3FFFFFD000
| Shared Memory Segment Slot 3          | (SHM_BASE + 3 * PGSIZE)
+---------------------------------------+ 0x3FFFFFC000
| Shared Memory Segment Slot 2          | (SHM_BASE + 2 * PGSIZE)
+---------------------------------------+ 0x3FFFFFB000
| Shared Memory Segment Slot 1          | (SHM_BASE + 1 * PGSIZE)
+---------------------------------------+ 0x3FFFFFA000
| Shared Memory Segment Slot 0          | (SHM_BASE = TRAPFRAME - 8 * PGSIZE)
+---------------------------------------+
| ... Unmapped Virtual Address Gap ...  |
+---------------------------------------+
| Heap (Grows Upward via sbrk)          | p->sz
+---------------------------------------+
| User Stack & Data / BSS               |
+---------------------------------------+
| User Text (Code)                      | 0x0000000000
+---------------------------------------+
```

#### Why `SHM_BASE` High Virtual Addressing is Superior:
1. **No Collision with Heap Growth**: In xv6, `sbrk()` increments `p->sz` from the bottom up. Placing shared memory in a reserved high-memory window below `TRAPFRAME` ensures `p->sz` will never collide with shared mappings.
2. **Protection from `uvmfree()` / `uvmcopy()` Corruptions**: 
   - `uvmfree(pagetable, sz)` in xv6 only frees memory from `0` to `sz`. Because `sz < SHM_BASE`, standard heap cleanup will never accidentally invoke `kfree()` on shared physical pages while other processes still reference them.
   - `uvmcopy()` in `fork()` only iterates from `0` to `sz`, guaranteeing child processes do not inadvertently perform copy-on-write or duplicate shared memory pages.

---

## 3. Data Structures & Lock Hierarchy

### 3.1 Kernel Shared Memory Segment Descriptor (`kernel/shm.h`)

```c
#ifndef _SHM_H_
#define _SHM_H_

#include "types.h"
#include "spinlock.h"

#define NSHM            16      // Maximum active shared memory segments system-wide
#define MAX_SHM_PER_PROC 4      // Maximum attached shared segments per process
#define SHM_MAX_SIZE    PGSIZE  // Maximum size per segment (1 page = 4096 bytes)
#define SHM_BASE        (TRAPFRAME - (MAX_SHM_PER_PROC + 2) * PGSIZE)

// Global Shared Memory Segment
struct shm_segment {
  int valid;            // 1 if active, 0 if free
  int key;              // User-provided identifier (> 0)
  int shmid;            // Segment ID (index 0 to NSHM-1)
  uint64 size;          // Segment size in bytes (PGSIZE)
  void *frame;          // Physical memory page allocated via kalloc()
  int refcount;         // Number of currently attached processes
};

// Global Shared Memory Table
struct shm_table {
  struct spinlock lock;
  struct shm_segment segments[NSHM];
};

// Process-specific attachment descriptor
struct proc_shm {
  int shmid;            // Target shmid (-1 if slot is unused)
  uint64 va;            // User virtual address where segment is mapped
};

#endif
```

### 3.2 Per-Process Attachment Tracking in `struct proc` (`kernel/proc.h`)

```c
struct proc {
  // ... existing xv6 proc fields ...
  
  /* MODULE 2: Shared Memory Attachments */
  struct proc_shm shm[MAX_SHM_PER_PROC];
};
```

### 3.3 Lock Hierarchy & Invariants
1. **`shm_table.lock`**:
   - Guards all access to `shmtab.segments[]`, including slot search, key lookup, `refcount` updates, and segment allocation/deallocation.
   - Must be acquired before reading or writing any `shm_segment` field.
2. **Lock Order Rule**:
   - If both `p->lock` and `shm_table.lock` must be held, `p->lock` must be acquired first, followed by `shm_table.lock`.
   - Never hold `shm_table.lock` across scheduling calls (`sched()`, `sleep()`, or `yield()`).
3. **TLB Coherence Invariant**:
   - Any modification to `p->pagetable` (`mappages` in `shmat`, `uvmunmap` in `shmdt`) must be followed by an explicit `sfence_vma()` before returning to user space.

---

## 4. Component-by-Component Implementation Plan

### Component 1: Shared Memory Subsystem Core (`kernel/shm.c` & `kernel/shm.h`)
- **Location**: `kernel/shm.c`, `kernel/shm.h`, declarations in `kernel/defs.h`
- **Functions to Implement**:
  1. `void shminit(void)`:
     - Initializes `shm_table.lock`.
     - Initializes all `segments[i].valid = 0`, `refcount = 0`, `frame = 0`.
     - Called during kernel initialization in `kernel/main.c`.
  2. `int kshmget(int key, int size)`:
     - Validates arguments: `key <= 0` or `size <= 0` or `size > SHM_MAX_SIZE` -> returns `-1`.
     - Acquires `shm_table.lock`.
     - Scans `shmtab` for existing `key`:
       - If found: checks if `size <= segment.size`. Returns existing `shmid`.
     - If not found:
       - Finds an unused slot (`valid == 0`). If full -> releases lock and returns `-1`.
       - Allocates a physical page: `mem = kalloc()`. If out of memory -> releases lock and returns `-1`.
       - Zeroes page: `memset(mem, 0, PGSIZE)`.
       - Initializes segment: `valid = 1`, `key = key`, `shmid = index`, `size = PGSIZE`, `frame = mem`, `refcount = 0`.
       - Releases lock and returns `shmid`.
  3. `uint64 kshmat(int shmid)`:
     - Validates `shmid`: `shmid < 0 || shmid >= NSHM` -> returns `-1`.
     - Inspects calling process `p = myproc()`.
     - Checks if process already has `shmid` attached in `p->shm[]`:
       - If already attached, returns the existing virtual address `p->shm[slot].va`.
     - Finds a free slot in `p->shm[]`. If process reached `MAX_SHM_PER_PROC` -> returns `-1`.
     - Calculates virtual address for attachment:
       - `va = SHM_BASE + slot * PGSIZE;`
     - Acquires `shm_table.lock`:
       - Validates segment is active (`segments[shmid].valid == 1`). If not -> releases lock and returns `-1`.
       - Maps the physical frame to user space:
         `mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame, PTE_R | PTE_W | PTE_U)`
       - If `mappages` fails -> releases lock and returns `-1`.
       - Increments reference counter: `seg->refcount++`.
       - Records in process table: `p->shm[slot].shmid = shmid; p->shm[slot].va = va;`
       - Releases `shm_table.lock`.
     - Flushes TLB: `sfence_vma()`.
     - Returns user virtual address `va`.
  4. `int kshmdt(uint64 va)`:
     - Validates `va`: must be page-aligned and within `[SHM_BASE, SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)`.
     - Inspects calling process `p = myproc()`.
     - Finds the attachment slot matching `p->shm[slot].va == va`. If not found -> returns `-1`.
     - `shmid = p->shm[slot].shmid`.
     - Unmaps the page from process page table:
       `uvmunmap(p->pagetable, va, 1, 0);` (Note: `do_free = 0` to preserve the shared physical frame).
     - Flushes TLB: `sfence_vma()`.
     - Clears process slot: `p->shm[slot].shmid = -1; p->shm[slot].va = 0;`
     - Acquires `shm_table.lock`:
       - Decrements reference count: `seg->refcount--`.
       - If `seg->refcount <= 0`:
         - Releases physical frame: `kfree((void *)seg->frame)`.
         - Resets segment: `seg->valid = 0; seg->key = 0; seg->frame = 0; seg->refcount = 0;`
       - Releases `shm_table.lock`.
     - Returns `0` (Success).
  5. `void kshm_exit(struct proc *p)`:
     - Called from `kexit()` and `freeproc()` to automatically detach all shared memory segments attached to an exiting process.
     - Loops over `p->shm[]`: if `p->shm[i].va != 0`, calls `kshmdt(p->shm[i].va)`.
     - Guarantees zero resource leaks on abrupt process crashes or exits.

---

### Component 2: Kernel Process Integration (`kernel/proc.c`, `kernel/proc.h`, `kernel/main.c`)
- **`kernel/main.c`**: Add `shminit()` invocation during system boot.
- **`kernel/proc.c`**:
  - In `allocproc()`: Initialize `p->shm[i].shmid = -1; p->shm[i].va = 0;` for all slots.
  - In `freeproc()`: Call `kshm_exit(p)` to guarantee cleanup.
  - In `kexit()`: Ensure shared memory detached before final zombie transition.

---

### Component 3: System Call Routing & Dispatch
- **`kernel/syscall.h`**:
  ```c
  #define SYS_shmget 25
  #define SYS_shmat  26
  #define SYS_shmdt  27
  ```
- **`kernel/syscall.c`**:
  - Add extern declarations:
    ```c
    extern uint64 sys_shmget(void);
    extern uint64 sys_shmat(void);
    extern uint64 sys_shmdt(void);
    ```
  - Register in `syscalls[]` dispatch table.
- **`kernel/sysproc.c`**:
  - Implement syscall argument extraction:
    ```c
    uint64 sys_shmget(void) {
      int key, size;
      argint(0, &key);
      argint(1, &size);
      return kshmget(key, size);
    }

    uint64 sys_shmat(void) {
      int shmid;
      argint(0, &shmid);
      return kshmat(shmid);
    }

    uint64 sys_shmdt(void) {
      uint64 addr;
      argaddr(0, &addr);
      return kshmdt(addr);
    }
    ```

---

### Component 4: User Space Interfaces (`user/user.h` & `user/usys.pl`)
- **`user/user.h`**:
  ```c
  /* MODULE 2: Shared Memory */
  int shmget(int key, int size);
  void *shmat(int shmid);
  int shmdt(const void *addr);
  ```
- **`user/usys.pl`**:
  ```perl
  entry("shmget");
  entry("shmat");
  entry("shmdt");
  ```

---

### Component 5: Build Configuration (`Makefile`)
- Add `kernel/shm.o` to `OBJS` in `Makefile`.
- Add `$U/_shmtest\` to `UPROGS` in `Makefile`.

---

## 5. Comprehensive Test Plan (`user/shmtest.c`)

The verification binary `user/shmtest.c` will implement 12 rigorous subtests mapping directly to dedicated TDD Task Cards (`TC-001.md` through `TC-012.md`):

| Test ID | Test Title | Objective & Description |
|---|---|---|
| **TC-001** | Basic Segment Creation | Verify `shmget(key, PGSIZE)` creates a segment and returns valid `shmid >= 0`. |
| **TC-002** | Key Re-access / Idempotency | Multiple calls to `shmget` with same key return the exact same `shmid`. |
| **TC-003** | Attachment & Memory Accessibility | `shmat(shmid)` returns non-null pointer; process can write and read without trap. |
| **TC-004** | Inter-Process Two-Way Sharing | Parent writes message to shared page; forked child reads and verifies data. Child writes reply; parent verifies. |
| **TC-005** | Multi-Process Concurrent Sharing | 3 child processes concurrently increment shared counters in the same page with atomics/spins. |
| **TC-006** | Reference Count Increment on Attach | Verify `refcount` increments as distinct processes attach. |
| **TC-007** | Detach & Unmap Verification | `shmdt(addr)` unmaps virtual address; subsequent access correctly triggers a page fault or is rejected. |
| **TC-008** | Physical Page Auto-Free on Zero Refcount | When all processes call `shmdt()`, physical page is freed and key can be reallocated cleanly. |
| **TC-009** | Automatic Detach on Process Exit | Process attaches to shared memory and terminates without calling `shmdt()`; kernel cleans up attachments and refcount. |
| **TC-010** | Invalid Arguments & Boundary Defense | Test `key <= 0`, `size <= 0`, `size > PGSIZE`, invalid `shmid`, and unaligned/unmapped `addr` on `shmdt`. |
| **TC-011** | Multiple Distinct Shared Segments | Single process allocates and attaches 3 distinct shared segments simultaneously (distinct keys and VAs). |
| **TC-012** | Isolation & No Collision with Heap | `sbrk()` expands heap while shared memory is attached; verify heap growth does not corrupt shared segment or vice-versa. |

---

## 6. Automated Runner & Verification Script (`scripts/run_module02_tests.sh`)

In strict adherence to `AGENTS.md`:
1. **Runner Script**: `scripts/run_module02_tests.sh`
   - Rebuilds kernel and `fs.img` with both `_pausetest` and `_shmtest`.
   - Boots QEMU non-interactively with a 120-second watchdog timeout.
   - Executes `shmtest` in the xv6 shell.
   - Executes `pausetest` to ensure **Module 1 has zero regressions**.
   - Streams and logs all outputs to:
     - `logs/module-02/verification.log`
     - `logs/module-02/shmtest_<timestamp>.log`
   - Parses logs for `[PASS]` assertions across all task cards.
   - Exits with return code `0` on 100% success.

---

## 7. Edge Cases & Concurrency Hazards Matrix

| Hazard / Edge Case | Risk | Prevention / Mitigation |
|---|---|---|
| **Process exits without `shmdt()`** | Physical page leaked; `refcount` never hits zero | `kshm_exit(p)` in `freeproc()` automatically unmaps and decrements `refcount`. |
| **Multiple processes attaching concurrently** | Race condition updating `refcount` or page table | All segment operations serialized under `shm_table.lock`. |
| **Fork after attach** | Child inheriting shared mapping might corrupt VM or refcounts | Child page table only clones up to `p->sz`. Child explicitly calls `shmat()` or attachments are tracked cleanly. |
| **Invalid detachment address** | Malicious or buggy pointer passed to `shmdt()` | Address strictly verified against `p->shm[i].va` and `SHM_BASE` boundary. |
| **Heap collision (`sbrk` overflow)** | Heap grows into shared memory window | `SHM_BASE` positioned at high virtual address (`TRAPFRAME - 8*PGSIZE`), safely separating heap from shared memory. |
| **Stale TLB entries after `shmdt`** | CPU uses cached translation to write to freed physical frame | Explicit `sfence_vma()` executed immediately after `uvmunmap()`. |

---

## 8. Non-Regression Commitment for Module 1

- No modification to existing syscall numbers 1 through 24 (`SYS_pause_proc` = 23, `SYS_resume_proc` = 24).
- Module 2 syscalls assigned new numbers: 25, 26, 27.
- `kernel/proc.h` retains `PAUSED` in `enum procstate` and `int paused;` in `struct proc`.
- Both `pausetest` and `shmtest` will be packaged into `fs.img` and verified sequentially in verification runs.
