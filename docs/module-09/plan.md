# Module 9: CSR Dump (`csrdump`) — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 9 — CSR Dump (`csrdump`)
- **Subsystem**: RISC-V Supervisor Control and Status Registers (`sstatus`, `satp`, `scause`, `stval`, `sie`, `sip`, `sepc`, `stvec`)
- **Target Kernel**: `xv6-riscv`
- **New System Call**: `int csrdump(struct csr_dump *out)`
- **Syscall Number**: `SYS_csrdump 36` (sequentially assigned after Module 1 `23–24`, Module 2 `25–27`, Module 3 `28`, Module 4 `29`, Module 5 `30–32`, Module 6 `33`, Module 7 `34`, and Module 8 `SYS_lockstat 35`)
- **User Verification Utility**: `csrdump` (`user/csrdump.c`)
- **Automated Verification Script**: `scripts/run_module09_tests.sh`
- **Target Verification Log**: `logs/module-09/verification.log`
- **Difficulty**: Easy
- **Primary Objective**:
  Provide user-space diagnostic visibility into RISC-V Supervisor-mode Control and Status Registers (CSRs) via inline `csrr` assembly helpers in `kernel/riscv.h` without altering CSR state, trapping on Machine-mode registers, or disturbing existing trap/paging behavior:
  1. Define a shared user/kernel header (`kernel/csrdump.h`) containing `struct csr_dump` (`64` bytes, naturally aligned `uint64` fields).
  2. Read Supervisor CSRs safely inside `sys_csrdump()` using the read-only `csrr` helpers already defined in `kernel/riscv.h` (`r_sstatus()`, `r_satp()`, `r_scause()`, `r_stval()`, `r_sie()`, `r_sip()`, `r_sepc()`, `r_stvec()`).
  3. Validate the user-space destination pointer (`out != 0`, `out < MAXVA`, overflow-safe `uaddr <= MAXVA - sizeof(struct csr_dump)`) and copy the populated struct via `either_copyout()`.
  4. Verify register plausibility (`satp` Sv39 paging mode, `sstatus` `SPP`/`SIE`/`SPIE` bits, `sie` `SEIE`/`STIE` bits, `stvec` kernel vector), non-destructive reads, SMP safety, and pointer defenses in `user/csrdump.c` (`TC-001` through `TC-011`), while maintaining 100% non-regression across Modules 1–8 (`TC-012` through `TC-019`).

---

## 2. RISC-V Supervisor CSR Architecture & Trap Context

### 2.1 Privilege Boundary & Safe `csrr` Selection
In `xv6-riscv`, user programs execute in **User mode (U-mode)** and enter the kernel in **Supervisor mode (S-mode)** via `ecall`:
- Attempting to read **Machine-mode CSRs** (`mstatus`, `mhartid`, `medeleg`, `mideleg`, `mie`) from S-mode would raise an **Illegal Instruction** exception (`scause = 2`) and panic the kernel.
- Therefore, `csrdump()` strictly reads **Supervisor-mode CSRs** using the existing inline `asm volatile("csrr %0, <csr>" : "=r"(x))` helpers in `kernel/riscv.h`:

| Register | Helper (`kernel/riscv.h`) | Architectural Meaning in `sys_csrdump()` |
| :--- | :--- | :--- |
| `sstatus` | `r_sstatus()` | Supervisor status: `SPP` (`bit 8`) = `0` (entered from U-mode), `SIE` (`bit 1`) = `1` (enabled in `usertrap()`), `SPIE` (`bit 5`) = `1` |
| `satp` | `r_satp()` | Kernel page table translation: `MODE` (`[63:60]`) = `8` (`SATP_SV39`), `PPN` (`[43:0]`) = `((uint64)kernel_pagetable) >> 12` (`!= 0`) |
| `scause` | `r_scause()` | Trap cause: `8` (U-mode `ecall`) or a supervisor interrupt (`bit 63 == 1`) if preempted after `intr_on()` |
| `stval` | `r_stval()` | Trap-specific auxiliary value (e.g., `0` on `ecall`, or faulting address/instruction on prior trap) |
| `sie` | `r_sie()` | Supervisor interrupt enable mask: `SIE_SEIE` (`1L << 9`) and `SIE_STIE` (`1L << 5`) enabled in `start.c` |
| `sip` | `r_sip()` | Supervisor interrupt pending bitmask |
| `sepc` | `r_sepc()` | User PC captured at trap entry (saved in `p->trapframe->epc` by `usertrap()`, points to user `ecall` address `< MAXVA`) |
| `stvec` | `r_stvec()` | Supervisor trap vector base set in `usertrap()` to `kernelvec` (`>= KERNBASE` `0x80000000L`) |

### 2.2 Why Interrupt State Must Not Be Mutated Before Reading `sstatus`
In `kernel/trap.c::usertrap()`:
1. `usertrap()` verifies `(r_sstatus() & SSTATUS_SPP) == 0` and sets `w_stvec((uint64)kernelvec)`.
2. For `ecall` (`r_scause() == 8`), `usertrap()` enables supervisor interrupts via `intr_on()` (`s_sstatus(SSTATUS_SIE)`) and calls `syscall()`.
3. Notice that calling `push_off()` (`rc_sstatus(SSTATUS_SIE)`) clears `SSTATUS_SIE`! Thus `sys_csrdump()` reads CSRs **directly** without calling `push_off()` or acquiring any spinlocks, preserving the true `sstatus` (`SIE == 1`) and ensuring zero side effects on CSR state.

```mermaid
sequenceDiagram
    participant User as user/csrdump (U-Mode)
    participant Tramp as trampoline.S (uservec)
    participant Trap as trap.c::usertrap()
    participant Sys as sysproc.c::sys_csrdump()
    participant CSR as S-Mode Hardware CSRs

    User->>Tramp: ecall (a7 = SYS_csrdump = 36)
    Tramp->>Tramp: Switch satp -> kernel_pagetable (Sv39)
    Tramp->>Trap: Jump to usertrap() in S-mode
    Trap->>Trap: w_stvec(kernelvec), intr_on(), syscall()
    Trap->>Sys: Dispatch syscalls[SYS_csrdump]
    Sys->>Sys: Validate uaddr (non-NULL, < MAXVA, no overflow)
    Sys->>CSR: csrr sstatus, satp, scause, stval, sie, sip, sepc, stvec
    CSR-->>Sys: Read-only 64-bit register snapshots
    Sys->>User: either_copyout(1, uaddr, &kcsr, sizeof(kcsr))
    Sys-->>User: Return 0 (Success) or -1 (Invalid pointer)
```

---

## 3. Data Structure Design (`kernel/csrdump.h`)

Create a shared header `kernel/csrdump.h` included by both `kernel/sysproc.c` and `user/csrdump.c`. Consistent with `kernel/fdinfo.h`, `kernel/rtc.h`, `kernel/diskstat.h`, and `kernel/lockstat.h`, `kernel/csrdump.h` omits `#include "types.h"` and relies on `"types.h"` / `"kernel/types.h"` being included first.

```c
#ifndef _CSRDUMP_H_
#define _CSRDUMP_H_

/* MODULE 9: CSR Dump */
// Snapshot of RISC-V Supervisor Control and Status Registers (CSRs)
struct csr_dump {
  uint64 sstatus; // Supervisor Status Register
  uint64 satp;    // Supervisor Address Translation and Protection
  uint64 scause;  // Supervisor Trap Cause
  uint64 stval;   // Supervisor Trap Value
  uint64 sie;     // Supervisor Interrupt Enable
  uint64 sip;     // Supervisor Interrupt Pending
  uint64 sepc;    // Supervisor Exception Program Counter
  uint64 stvec;   // Supervisor Trap-Vector Base Address
};

#endif // _CSRDUMP_H_
```

- **Size & Alignment**: `8 * sizeof(uint64) = 64` bytes, naturally 8-byte aligned with zero compiler padding.

---

## 4. System Call Design & Wiring (`SYS_csrdump = 36`)

### 4.1 Syscall Number Assignment (`kernel/syscall.h`)
Sequentially numbered after Module 8 (`SYS_lockstat 35`):
```c
/* MODULE 8: Lock Statistics */
#define SYS_lockstat    35
/* MODULE 9: CSR Dump */
#define SYS_csrdump     36
```

### 4.2 Kernel Handler (`kernel/sysproc.c`)
Include `"csrdump.h"` in `kernel/sysproc.c` and implement `sys_csrdump(void)`:
```c
/* MODULE 9: CSR Dump */
uint64
sys_csrdump(void)
{
  uint64 uaddr;
  struct csr_dump kcsr;

  argaddr(0, &uaddr);

  // Validate user-space pointer bounds against NULL, MAXVA, and uint64 wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct csr_dump))
    return -1;

  kcsr.sstatus = r_sstatus();
  kcsr.satp = r_satp();
  kcsr.scause = r_scause();
  kcsr.stval = r_stval();
  kcsr.sie = r_sie();
  kcsr.sip = r_sip();
  kcsr.sepc = r_sepc();
  kcsr.stvec = r_stvec();

  if (either_copyout(1, uaddr, &kcsr, sizeof(kcsr)) < 0)
    return -1;

  return 0;
}
```

### 4.3 Return Value & Validation Semantics
- **`0`**: All 8 Supervisor CSRs read cleanly and copied to `out` via `either_copyout(1, uaddr, &kcsr, sizeof(kcsr))`.
- **`-1`**:
  - `out == 0` (`NULL`).
  - `uaddr >= MAXVA` or `uaddr > MAXVA - sizeof(struct csr_dump)` (boundary-straddling or `uint64` wraparound).
  - Unmapped user VA, kernel address (`0x80000000ULL`), or read-only user text page (rejected by `either_copyout()` -> `copyout()`).

### 4.4 Plumbing Checklist (When Implementing)
| File | Modification |
| :--- | :--- |
| `kernel/csrdump.h` | New shared header defining `struct csr_dump` |
| `kernel/syscall.h` | `#define SYS_csrdump 36` |
| `kernel/syscall.c` | `extern uint64 sys_csrdump(void);` and `[SYS_csrdump] = sys_csrdump,` |
| `kernel/sysproc.c` | `#include "csrdump.h"` and `sys_csrdump()` |
| `user/user.h` | `struct csr_dump; int csrdump(struct csr_dump *);` |
| `user/usys.pl` | `entry("csrdump");` |
| `Makefile` | Add `$U/_csrdump\` to `UPROGS` (keeping `$U/_lockstattest` through `$U/_pausetest`) |
| `user/csrdump.c` | User test program covering `TC-001`–`TC-011` |
| `scripts/run_module09_tests.sh` | Automated build, QEMU runner, and Module 1–9 verification script |

---

## 5. Edge Cases & Plausibility Considerations

1. **Kernel Interrupt Preemption (`scause`)**:
   - In `kernel/trap.c::usertrap()`, `intr_on()` is enabled before `syscall()` runs. `kerneltrap()` restores `sepc` and `sstatus` on return, but does not restore `scause`.
   - Therefore, while `scause` is typically `8` (U-mode `ecall`), a timer or external interrupt occurring right before `r_scause()` yields an interrupt cause with bit 63 set (`scause >> 63 == 1`). `TC-006` accepts either `scause == 8` or `(scause >> 63) == 1`.
2. **`satp` Sv39 Paging Verification**:
   - `SATP_SV39` is `8L << 60`. Checking `(d.satp >> 60) == 8` and `(d.satp & 0xFFFFFFFFFFFULL) != 0` directly confirms Sv39 virtual memory translation is enabled with a non-zero root page table physical page number.
3. **Non-Destructive Reads**:
   - Reading `csrr` instructions must not mutate `satp`, `sie`, `stvec`, or `sstatus` bits; consecutive `csrdump()` calls must produce identical `satp`, `sie`, and `stvec` values.
4. **Multi-Hart SMP Safety**:
   - Because `csrr` reads per-hart CSRs directly on whichever hart executes the syscall (`-smp 3`) without shared mutable state, concurrent `csrdump()` calls across multiple forked processes require no locks and cannot deadlock.

---

## 6. Test-Driven Development (TDD) Task Card Mapping

A suite of 19 test cases (`TC-001` through `TC-019`) will be authored under `docs/module-09/tdd/` prior to implementation:

| Task Card ID | Test Scenario / Objective | Target System Call(s) |
| :--- | :--- | :--- |
| **TC-001** | Basic `csrdump(&d)` success & `64`-byte `struct csr_dump` population | `csrdump(&d)` |
| **TC-002** | `satp` non-zero Sv39 paging mode (`MODE == 8`, `PPN != 0`) verification | `csrdump(&d)` |
| **TC-003** | `sstatus` privilege/interrupt flags (`SPP == 0`, `SIE == 1`, `SPIE == 1`) | `csrdump(&d)` |
| **TC-004** | `sie` supervisor interrupt enable bits (`SIE_SEIE`, `SIE_STIE`) verification | `csrdump(&d)` |
| **TC-005** | `stvec` (`>= 0x80000000`) & `sepc` (`> 0 && < MAXVA`) plausibility | `csrdump(&d)` |
| **TC-006** | `scause` (`8` or interrupt bit 63) & `stval` safe S-mode `csrr` read | `csrdump(&d)` |
| **TC-007** | Non-destructive consecutive reads (`satp`, `sie`, `stvec` invariant) | `csrdump(&d)` |
| **TC-008** | Multi-process SMP `csrdump()` execution across forked children (`-smp 3`) | `csrdump()`, `fork()`, `wait()` |
| **TC-009** | NULL pointer defense (`csrdump(0) == -1`) | `csrdump(0)` |
| **TC-010** | Invalid, unmapped, `MAXVA`/wraparound, kernel, and read-only pointer defense | `csrdump(bad_ptr)` |
| **TC-011** | System call dispatch number `36` (`SYS_csrdump`), shared header & `Makefile` wiring | `csrdump()` |
| **TC-012** | Module 8 (`lockstattest`) non-regression verification | `lockstattest` binary execution |
| **TC-013** | Module 7 (`diskstat`) non-regression verification | `diskstat` binary execution |
| **TC-014** | Module 6 (`datetest`) non-regression verification | `datetest` binary execution |
| **TC-015** | Module 5 (`permtest`) non-regression verification | `permtest` binary execution |
| **TC-016** | Module 4 (`dmesg`) non-regression verification | `dmesg` binary execution |
| **TC-017** | Module 3 (`fdinfo`) non-regression verification | `fdinfo` binary execution |
| **TC-018** | Module 2 (`shmtest`) non-regression verification | `shmtest` binary execution |
| **TC-019** | Module 1 (`pausetest`) non-regression verification | `pausetest` binary execution |

---

## 7. Automated Test Runner & Verification Harness

### 7.1 Test Script (`scripts/run_module09_tests.sh`)
1. Build `kernel/kernel` and `fs.img` via `make -j"$(nproc)" kernel/kernel fs.img`.
2. Boot QEMU with a `300s` watchdog timeout.
3. Run sequentially in the `xv6` shell:
   - `csrdump` (`=== ALL MODULE 9 TESTS PASSED ===`)
   - `lockstattest` (`=== ALL MODULE 8 TESTS PASSED ===`)
   - `diskstat` (`=== ALL MODULE 7 TESTS PASSED ===`)
   - `datetest` (`=== ALL MODULE 6 TESTS PASSED ===`)
   - `permtest` (`=== ALL MODULE 5 TESTS PASSED ===`)
   - `dmesg` (`=== ALL MODULE 4 TESTS PASSED ===`)
   - `fdinfo` (`=== ALL MODULE 3 TESTS PASSED ===`)
   - `shmtest` (`=== ALL MODULE 2 TESTS PASSED ===`)
   - `pausetest` (`=== ALL MODULE 1 TESTS PASSED ===`)
4. Capture full output to `logs/module-09/verification.log` and archive `logs/module-09/csrdump_<timestamp>.log`.
5. Validate `[TC-001]`–`[TC-011]` pass lines and non-regression banners `TC-012`–`TC-019`, returning `0` only on a 100% pass rate.

---

## 8. Implementation Sequence Flowchart

```mermaid
flowchart LR
    P1[1. Plan: docs/module-09/plan.md] --> P2[2. TDD Task Cards:<br/>TC-001 to TC-019]
    P2 --> P3[3. Shared Header & Syscall:<br/>csrdump.h, syscall.h, syscall.c, sysproc.c]
    P3 --> P4[4. User Suite & Build:<br/>user.h, usys.pl, csrdump.c, Makefile]
    P4 --> P5[5. Verification Execution:<br/>scripts/run_module09_tests.sh]
    P5 --> P6[6. Confirm 100% Pass in<br/>logs/module-09/verification.log]
```
