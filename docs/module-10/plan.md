# Module 10: TLB Flush Counter (`tlbstat`) — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 10 — TLB Flush Counter (`tlbstat`)
- **Subsystem**: RISC-V `sfence.vma` Instruction & Virtual Memory / Address Translation
- **Target Kernel**: `xv6-riscv`
- **New System Call**: `int tlbstat(struct tlb_stats *st)`
- **Syscall Number**: `SYS_tlbstat 37` (sequentially assigned after Module 1 `23–24`, Module 2 `25–27`, Module 3 `28`, Module 4 `29`, Module 5 `30–32`, Module 6 `33`, Module 7 `34`, Module 8 `35`, and Module 9 `SYS_csrdump 36`)
- **User Verification Utility**: `tlbstat` (`user/tlbstat.c`)
- **Automated Verification Script**: `scripts/run_module10_tests.sh`
- **Target Verification Log**: `logs/module-10/verification.log`
- **Difficulty**: Medium
- **Primary Objective**:
  Instrument all RISC-V `sfence.vma` Translation Lookaside Buffer (TLB) invalidation paths across `xv6-riscv` memory management and trap/context-switch address-space transitions using lock-free atomic counters, and expose global TLB flush metrics safely to user space via `tlbstat(struct tlb_stats *st)`:
  1. Hook `sfence_vma()` in `kernel/riscv.h` and instrument virtual-memory unmapping/replacement (`uvmdealloc()` in `kernel/vm.c`, `kexec()` in `kernel/exec.c`, plus existing calls in `kvminithart()` and `kernel/shm.c`) to atomically increment `tlb_vm_flushes`.
  2. Instrument `usertrap()` and `usertrapret()` in `kernel/trap.c` to atomically record the `sfence.vma zero, zero` address-space switch instructions executed in `kernel/trampoline.S` (`uservec` and `userret`) into `tlb_ctx_flushes` without touching unmapped kernel globals while `satp` points to a user page table.
  3. Define shared `struct tlb_stats` (`kernel/tlbstat.h`) exposing `total_flushes` (`vm_flushes + ctx_flushes`), `vm_flushes`, and `ctx_flushes`, and implement `sys_tlbstat()` with full user-pointer bounds validation and `either_copyout()`.
  4. Verify monotonic flush growth across `sbrk(-n)`, `exec()`, `shmget`/`shmat`/`shmdt`, `fork()`/`wait()`, SMP concurrency, and pointer defenses in `user/tlbstat.c` (`TC-001` through `TC-011`), while verifying 100% non-regression across all 9 prior modules (`TC-012` through `TC-020`).

---

## 2. Kernel `sfence.vma` Inventory & Hooking Architecture

### 2.1 Complete Audit of `sfence.vma` Sites in `xv6-riscv`
Searching `kernel/*.c`, `kernel/*.h`, and `kernel/*.S` identifies every `sfence.vma` execution path:

1. **C-Level `sfence_vma()` (`kernel/riscv.h`)**:
   - `kernel/vm.c::kvminithart()` (2 calls per hart at boot -> 6 calls across `-smp 3`).
   - `kernel/shm.c::kshmat()` (1 call on shared memory page attach).
   - `kernel/shm.c::kshmdt()` (1 call on shared memory page detach/unmap).
   - `kernel/shm.c::kshm_exit()` (1 call per attached segment cleaned up on process exit).
   - Plus explicit VM invalidation hooks to add:
     - `kernel/vm.c::uvmdealloc()`: call `sfence_vma()` when `npages > 0` pages are unmapped via `sbrk(-n)`.
     - `kernel/exec.c::kexec()`: call `sfence_vma()` when committing the new `pagetable` before freeing `oldpagetable`.
2. **Assembly-Level `sfence.vma zero, zero` (`kernel/trampoline.S`)**:
   - `uservec` (lines 88 & 94): executes `2` `sfence.vma` instructions when switching `satp` from user page table to `kernel_pagetable`.
   - `userret` (lines 109 & 111): executes `2` `sfence.vma` instructions when switching `satp` from `kernel_pagetable` to `p->pagetable` (on syscall return, trap return, and context switches scheduled via `scheduler()`).

### 2.2 Why Assembly `trampoline.S` Transitions Are Counted in `trap.c`
In `kernel/trampoline.S::uservec`, line 88 runs **before** `csrw satp, t1` (line 91), meaning `satp` still points to the user page table where kernel `.bss` variables are **not mapped**. Attempting to access a kernel global inside `uservec` before line 91 would fault, and expanding `trampoline.S` risks exceeding its single-page (`PGSIZE`) mapping.
Instead:
- `usertrap()` (`kernel/trap.c`) executes immediately after `uservec` installs `kernel_pagetable` -> calls `tlbstat_inc_ctx(2);`.
- `usertrapret()` (`kernel/trap.c`) executes immediately before jumping to `userret` while `kernel_pagetable` is still active -> calls `tlbstat_inc_ctx(2);`.
- **Result**: Every `sfence.vma` instruction in both VM management (`sfence_vma()`) and trap/context-switch transitions (`trampoline.S`) is counted accurately with zero trampoline bloat and zero unmapped memory accesses.

```mermaid
flowchart TD
    subgraph VM["Virtual Memory & SHM Operations"]
        BOOT["kvminithart() (boot)"] --> SF["sfence_vma() in kernel/riscv.h"]
        SBRK["uvmdealloc() (sbrk shrink)"] --> SF
        EXEC["kexec() (new image commit)"] --> SF
        SHM["kshmat() / kshmdt() / kshm_exit()"] --> SF
        SF --> ASM1["asm: sfence.vma zero, zero"]
        ASM1 --> INC_VM["__atomic_fetch_add(&tlb_vm_flushes, 1)"]
    end

    subgraph CTX["Address-Space & Context-Switch Transitions"]
        UV["trampoline.S::uservec (2x sfence.vma)"] --> UT["trap.c::usertrap()"]
        UT --> INC_CTX1["__atomic_fetch_add(&tlb_ctx_flushes, 2)"]
        UR["trap.c::usertrapret()"] --> INC_CTX2["__atomic_fetch_add(&tlb_ctx_flushes, 2)"]
        INC_CTX2 --> URET["trampoline.S::userret (2x sfence.vma)"]
    end

    USER["User: tlbstat(&st)"] --> SYS["sys_tlbstat()"]
    SYS --> LOAD["__atomic_load_n(&tlb_vm_flushes)<br/>__atomic_load_n(&tlb_ctx_flushes)<br/>total = vm + ctx"]
    LOAD --> COPY["either_copyout(1, uaddr, &kst, sizeof(kst))"]
```

---

## 3. Lock-Free Atomic Counter Design & Data Structure (`kernel/tlbstat.h`)

### 3.1 Shared Structure (`kernel/tlbstat.h`)
Included by both kernel (`kernel/sysproc.c`) and user space (`user/tlbstat.c`), omitting `#include "types.h"` consistent with Modules 3–9:

```c
#ifndef _TLBSTAT_H_
#define _TLBSTAT_H_

/* MODULE 10: TLB Flush Counter */
// Global RISC-V sfence.vma TLB invalidation counters
struct tlb_stats {
  uint64 total_flushes; // Total sfence.vma flushes (vm_flushes + ctx_flushes)
  uint64 vm_flushes;    // Explicit VM map/unmap/shm/boot sfence_vma() calls
  uint64 ctx_flushes;   // Address-space / context-switch sfence.vma flushes
};

#endif // _TLBSTAT_H_
```

- **Size & Alignment**: `3 * sizeof(uint64) = 24` bytes, zero padding holes.

### 3.2 Lock-Free Atomic Operations (`kernel/vm.c` / `kernel/riscv.h`)
Define two global 64-bit counters in `kernel/vm.c` (`.bss`, zero-initialized before `kvminithart()`):
```c
/* MODULE 10: TLB Flush Counter */
uint64 tlb_vm_flushes = 0;
uint64 tlb_ctx_flushes = 0;
```
And in `kernel/riscv.h` (under `#ifndef __ASSEMBLER__`):
```c
/* MODULE 10: TLB Flush Counter */
extern uint64 tlb_vm_flushes;
extern uint64 tlb_ctx_flushes;

static inline void
tlbstat_inc_ctx(uint64 n)
{
  __atomic_fetch_add(&tlb_ctx_flushes, n, __ATOMIC_RELAXED);
}

// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
  __atomic_fetch_add(&tlb_vm_flushes, 1, __ATOMIC_RELAXED);
}
```
Why lock-free `__atomic_fetch_add`?
1. **Zero Deadlocks & Zero Recursion**: `kvminithart()` runs before `procinit()`/`lockstat_init()`, and `sfence_vma()` / `usertrap()` can execute inside lock-sensitive paths. `amoadd.d` (emitted by `__atomic_fetch_add` on `rv64gc`) uses zero spinlocks, zero `push_off()`, and zero stack frames.
2. **Exact Consistency**: `sys_tlbstat()` computes `kst.total_flushes = kst.vm_flushes + kst.ctx_flushes;` after loading `vm_flushes` and `ctx_flushes` atomically, guaranteeing `total_flushes == vm_flushes + ctx_flushes` on every snapshot.

---

## 4. System Call Design & Wiring (`SYS_tlbstat = 37`)

### 4.1 Syscall Number Assignment (`kernel/syscall.h`)
```c
/* MODULE 9: CSR Dump */
#define SYS_csrdump     36
/* MODULE 10: TLB Flush Counter */
#define SYS_tlbstat     37
```

### 4.2 Kernel Handler (`kernel/sysproc.c`)
```c
/* MODULE 10: TLB Flush Counter */
uint64
sys_tlbstat(void)
{
  uint64 uaddr;
  struct tlb_stats kst;

  argaddr(0, &uaddr);

  // Validate user-space pointer bounds against NULL, MAXVA, and uint64 wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct tlb_stats))
    return -1;

  kst.vm_flushes = __atomic_load_n(&tlb_vm_flushes, __ATOMIC_RELAXED);
  kst.ctx_flushes = __atomic_load_n(&tlb_ctx_flushes, __ATOMIC_RELAXED);
  kst.total_flushes = kst.vm_flushes + kst.ctx_flushes;

  if (either_copyout(1, uaddr, &kst, sizeof(kst)) < 0)
    return -1;

  return 0;
}
```

### 4.3 Return Value & Validation Semantics
- **`0`**: Valid user pointer; `struct tlb_stats` (`24` bytes) copied to `st` via `either_copyout()`.
- **`-1`**: `st == 0` (`NULL`), `uaddr >= MAXVA`, `uaddr > MAXVA - sizeof(struct tlb_stats)` (overflow/boundary-straddling), unmapped user VA, kernel address (`0x80000000ULL`), or read-only user text page.

### 4.4 Plumbing Checklist (When Implementing)
| File | Modification |
| :--- | :--- |
| `kernel/tlbstat.h` | New shared header defining `struct tlb_stats` |
| `kernel/vm.c` | Define `tlb_vm_flushes`, `tlb_ctx_flushes`; call `sfence_vma()` in `uvmdealloc()` when `npages > 0` |
| `kernel/exec.c` | Call `sfence_vma()` in `kexec()` when committing new `p->pagetable` |
| `kernel/riscv.h` | Declare `tlb_vm_flushes`/`tlb_ctx_flushes`, add `tlbstat_inc_ctx()`, hook `sfence_vma()` |
| `kernel/trap.c` | Call `tlbstat_inc_ctx(2)` on `usertrap()` entry and `usertrapret()` exit |
| `kernel/syscall.h` | `#define SYS_tlbstat 37` |
| `kernel/syscall.c` | `extern uint64 sys_tlbstat(void);` and `[SYS_tlbstat] = sys_tlbstat,` |
| `kernel/sysproc.c` | `#include "tlbstat.h"` and implement `sys_tlbstat()` |
| `user/user.h`, `user/usys.pl` | Declare `int tlbstat(struct tlb_stats *);` and add `entry("tlbstat");` |
| `Makefile` | Add `$U/_tlbstat\` to `UPROGS` (preserving `$U/_csrdump` through `$U/_pausetest`) |
| `user/tlbstat.c` | User test program covering `TC-001`–`TC-011` |
| `scripts/run_module10_tests.sh` | Automated build, QEMU runner, and full-project Module 1–10 verification script |

---

## 5. Edge Cases & Behavioral Verification

1. **Early Boot `sfence_vma()` Safety**:
   - `kvminithart()` runs on harts 0, 1, and 2 before `userinit()`. Lock-free `__atomic_fetch_add` on `.bss` counters requires no `initlock()` call and safely records all `6` boot `kvminithart()` flushes (`vm_flushes >= 6`).
2. **Heap Shrink (`sbrk(-n)`) Unmap Hook**:
   - In `user/tlbstat.c`, calling `sbrk(8192)` then `sbrk(-8192)` invokes `uvmdealloc()` -> `uvmunmap()`, triggering `sfence_vma()` (`2` pages or `1` unmap flush per `uvmdealloc` call -> `vm_flushes` strictly increases!).
3. **Shared Memory (`shmget`/`shmat`/`shmdt`) & `exec()` Hooks**:
   - `shmat()` and `shmdt()` each invoke `sfence_vma()`, guaranteeing `vm_flushes` advances by at least `+2` across an attach/detach pair.
   - `fork()` + `exec("echo", ...)` + `wait()` advances both `vm_flushes` (via `kexec()`) and `ctx_flushes` (via trap/context-switch transitions).
4. **Multi-Hart SMP Stress**:
   - `3`–`4` forked workers running concurrent `sbrk`/`shmat`/`shmdt`/`fork` loops alongside rapid `tlbstat()` polling on `-smp 3` verify atomic counters remain monotonic with `total_flushes == vm_flushes + ctx_flushes` and zero lock contention or panics.

---

## 6. Test-Driven Development (TDD) Task Card Mapping

A suite of 20 test cases (`TC-001` through `TC-020`) will be authored under `docs/module-10/tdd/` prior to implementation:

| Task Card ID | Test Scenario / Objective | Target System Call(s) |
| :--- | :--- | :--- |
| **TC-001** | Baseline `tlbstat(&st)` success & boot `vm_flushes`/`ctx_flushes` non-zero | `tlbstat(&st)` |
| **TC-002** | Exact counter invariant (`total_flushes == vm_flushes + ctx_flushes`) | `tlbstat(&st)` |
| **TC-003** | Context-switch & trap transitions advance `ctx_flushes` across `pause()` / `fork()` | `tlbstat()`, `pause()`, `fork()` |
| **TC-004** | Heap shrink `sbrk(-n)` (`uvmdealloc`) triggers `sfence_vma()` and increments `vm_flushes` | `tlbstat()`, `sbrk()` |
| **TC-005** | Shared memory `shmat()` / `shmdt()` increments `vm_flushes` (`>= +2`) | `tlbstat()`, `shmget()`, `shmat()`, `shmdt()` |
| **TC-006** | `exec()` page-table switch increments `vm_flushes` and `ctx_flushes` | `tlbstat()`, `fork()`, `exec()`, `wait()` |
| **TC-007** | Monotonic non-decreasing counters across idle and active intervals | `tlbstat()`, `pause()` |
| **TC-008** | Multi-core SMP atomic counter stress & zero-deadlock `tlbstat()` polling | `tlbstat()`, `fork()`, `sbrk()`, `wait()` |
| **TC-009** | NULL pointer defense (`tlbstat(0) == -1`) | `tlbstat(0)` |
| **TC-010** | Invalid, unmapped, `MAXVA`/wraparound, kernel, and read-only pointer defense | `tlbstat(bad_ptr)` |
| **TC-011** | System call dispatch number `37` (`SYS_tlbstat`), shared header & `Makefile` wiring | `tlbstat()` |
| **TC-012** | Module 9 (`csrdump`) non-regression verification | `csrdump` binary execution |
| **TC-013** | Module 8 (`lockstattest`) non-regression verification | `lockstattest` binary execution |
| **TC-014** | Module 7 (`diskstat`) non-regression verification | `diskstat` binary execution |
| **TC-015** | Module 6 (`datetest`) non-regression verification | `datetest` binary execution |
| **TC-016** | Module 5 (`permtest`) non-regression verification | `permtest` binary execution |
| **TC-017** | Module 4 (`dmesg`) non-regression verification | `dmesg` binary execution |
| **TC-018** | Module 3 (`fdinfo`) non-regression verification | `fdinfo` binary execution |
| **TC-019** | Module 2 (`shmtest`) non-regression verification | `shmtest` binary execution |
| **TC-020** | Module 1 (`pausetest`) non-regression verification | `pausetest` binary execution |

---

## 7. Automated Test Runner & Verification Harness (`scripts/run_module10_tests.sh`)

1. Build `kernel/kernel` and `fs.img` via `make -j"$(nproc)" kernel/kernel fs.img`.
2. Boot QEMU with a `360s` watchdog timeout.
3. Run sequentially in the `xv6` shell across all 10 project modules:
   - `tlbstat` (`=== ALL MODULE 10 TESTS PASSED ===`)
   - `csrdump` (`=== ALL MODULE 9 TESTS PASSED ===`)
   - `lockstattest` (`=== ALL MODULE 8 TESTS PASSED ===`)
   - `diskstat` (`=== ALL MODULE 7 TESTS PASSED ===`)
   - `datetest` (`=== ALL MODULE 6 TESTS PASSED ===`)
   - `permtest` (`=== ALL MODULE 5 TESTS PASSED ===`)
   - `dmesg` (`=== ALL MODULE 4 TESTS PASSED ===`)
   - `fdinfo` (`=== ALL MODULE 3 TESTS PASSED ===`)
   - `shmtest` (`=== ALL MODULE 2 TESTS PASSED ===`)
   - `pausetest` (`=== ALL MODULE 1 TESTS PASSED ===`)
4. Capture full output to `logs/module-10/verification.log` and archive `logs/module-10/tlbstat_<timestamp>.log`.
5. Validate `[TC-001]`–`[TC-011]` pass lines and non-regression banners `TC-012`–`TC-020`, returning `0` only on a 100% pass rate.

---

## 8. Implementation Sequence Flowchart

```mermaid
flowchart LR
    P1[1. Plan: docs/module-10/plan.md] --> P2[2. TDD Task Cards:<br/>TC-001 to TC-020]
    P2 --> P3[3. Hooks & Shared Header:<br/>tlbstat.h, riscv.h, vm.c, exec.c, trap.c]
    P3 --> P4[4. Syscall Wiring:<br/>syscall.h, syscall.c, sysproc.c]
    P4 --> P5[5. User Suite & Build:<br/>user.h, usys.pl, tlbstat.c, Makefile]
    P5 --> P6[6. Full Verification:<br/>scripts/run_module10_tests.sh]
    P6 --> P7[7. Confirm 100% Pass in<br/>logs/module-10/verification.log]
```
