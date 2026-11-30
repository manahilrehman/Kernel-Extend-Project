# Module 6: Real-Time Clock (gettime) — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 6 — Real-Time Clock (`gettime`)
- **Subsystem**: Memory-Mapped I/O (MMIO) Hardware RTC Driver
- **Target Kernel**: `xv6-riscv`
- **New System Call**: `int gettime(struct rtc_time *t)`
- **Syscall Number**: `SYS_gettime 33` (cleanly sequenced after Module 1 `pause_proc`/`resume_proc` 23/24, Module 2 `shmget`/`shmat`/`shmdt` 25/26/27, Module 3 `fdinfo` 28, Module 4 `klog` 29, and Module 5 `setuid`/`getuid`/`chmod` 30/31/32)
- **User Verification Utility**: `datetest` (`user/datetest.c`)
- **Automated Verification Script**: `scripts/run_module06_tests.sh`
- **Target Verification Log**: `logs/module-06/verification.log`
- **Difficulty**: Easy-Medium
- **Primary Objective**:
  Introduce hardware real-time clock access and calendar time conversion into `xv6-riscv`:
  1. Map the QEMU RISC-V `virt` platform's **Goldfish RTC** MMIO registers (`0x101000`) into the kernel's virtual address space during early boot (`kernel/vm.c::kvmmake()`).
  2. Implement an atomic 64-bit hardware read sequence exploiting the Goldfish RTC latching protocol (`TIME_LOW` followed by `TIME_HIGH`) to capture current nanoseconds since Unix epoch (1970-01-01 00:00:00 UTC).
  3. Implement a pure, robust calendar conversion algorithm in the kernel that decomposes raw epoch seconds into structured calendar units: `year`, `month`, `day`, `hour`, `minute`, and `second`, properly accounting for Gregorian leap years and variable month lengths.
  4. Expose the structured hardware time to user space via `gettime(struct rtc_time *t)` with comprehensive user-space memory boundary validation (`either_copyout`).
  5. Validate implementation with test utility `user/datetest.c` and maintain 100% backward compatibility with zero regressions across Modules 1 through 5.

---

## 2. Hardware Architecture & MMIO Real-Time Clock Mechanics

### 2.1 QEMU RISC-V `virt` Platform RTC
In QEMU's RISC-V `virt` board (`hw/riscv/virt.c`), real-time clock capabilities are provided by a **Goldfish RTC** device memory-mapped into physical address space:

```text
Physical Memory Map (QEMU virt machine):
0x00100000 -- VIRT_TEST (Poweroff/Reset)
0x00101000 -- VIRT_RTC  (Goldfish RTC, 0x1000 = 4096 bytes / 1 page)
0x02000000 -- VIRT_CLINT
0x0C000000 -- VIRT_PLIC
0x10000000 -- VIRT_UART0
0x10001000 -- VIRT_VIRTIO (Disk)
0x80000000 -- VIRT_DRAM (RAM start, KERNBASE)
```

### 2.2 Goldfish RTC Register Specifications
The Goldfish RTC device defines the following 32-bit MMIO registers relative to base address `0x101000`:

| Register Name | Offset | Access | Description |
| :--- | :---: | :---: | :--- |
| `RTC_TIME_LOW` | `0x00` | Read-Only | Lower 32 bits of current time in nanoseconds since Unix epoch. **Reading this register latches the upper 32 bits into `RTC_TIME_HIGH`.** |
| `RTC_TIME_HIGH` | `0x04` | Read-Only | Upper 32 bits of time in nanoseconds latched by prior read of `RTC_TIME_LOW`. |
| `RTC_ALARM_LOW` | `0x08` | Read/Write | Lower 32 bits of alarm time. |
| `RTC_ALARM_HIGH`| `0x0C` | Read/Write | Upper 32 bits of alarm time. |
| `RTC_IRQ_ENABLED`| `0x10`| Read/Write | 1 if RTC interrupt is enabled, 0 otherwise. |
| `RTC_CLEAR_ALARM`| `0x14`| Write-Only| Write to clear alarm. |
| `RTC_ALARM_STATUS`| `0x18`| Read-Only| Alarm trigger status. |
| `RTC_CLEAR_INTERRUPT`| `0x1C`| Write-Only| Clear pending interrupt. |

### 2.3 Atomic Read Protocol
Because a 64-bit nanosecond counter continuously increments, reading two 32-bit registers independently could suffer from roll-over discrepancies (e.g. if the low word wraps from `0xFFFFFFFF` to `0x00000000` between reads).
The Goldfish RTC hardware solves this atomically:
1. When `RTC_TIME_LOW` (`offset 0x00`) is read:
   - Hardware captures the internal 64-bit nanosecond counter $T$.
   - Hardware latches $T[63:32]$ into an internal holding register for `RTC_TIME_HIGH`.
   - Hardware returns $T[31:0]$.
2. When `RTC_TIME_HIGH` (`offset 0x04`) is read:
   - Hardware returns the latched upper 32 bits $T[63:32]$.

Therefore, reading `TIME_LOW` first followed immediately by `TIME_HIGH` guarantees an atomic, jitter-free 64-bit nanosecond reading:

$$\text{time\_ns} = ((\text{uint64})\text{high} \ll 32) \mid (\text{uint64})\text{low}$$

$$\text{epoch\_seconds} = \frac{\text{time\_ns}}{1\,000\,000\,000}$$

```mermaid
sequenceDiagram
    participant User as user/datetest
    participant Sys as sys_gettime()
    participant Driver as rtc_read_time()
    participant HW as Goldfish RTC (0x101000)

    User->>Sys: gettime(&t)
    Sys->>Sys: Validate user pointer (&t != NULL, &t < MAXVA)
    Sys->>Driver: rtc_get_time(&ktime)
    Driver->>HW: Read 32-bit uint from offset 0x00 (RTC_TIME_LOW)
    Note over HW: Hardware latches upper 32 bits into RTC_TIME_HIGH
    HW-->>Driver: Returns low 32 bits
    Driver->>HW: Read 32-bit uint from offset 0x04 (RTC_TIME_HIGH)
    HW-->>Driver: Returns latched high 32 bits
    Driver->>Driver: Combine time_ns = (high << 32) | low
    Driver->>Driver: epoch_sec = time_ns / 1,000,000,000
    Driver->>Driver: Decompose epoch_sec into Year, Month, Day, Hour, Min, Sec
    Driver-->>Sys: Return populated struct rtc_time
    Sys->>User: either_copyout(1, user_addr, &ktime, sizeof(ktime))
    Sys-->>User: Return 0 (Success)
```

---

## 3. Kernel Virtual Memory & Page Table Mapping

### 3.1 Memory Layout Extension (`kernel/memlayout.h`)
Add the physical base address for the Goldfish RTC in `kernel/memlayout.h`:

```c
// kernel/memlayout.h
// QEMU Goldfish RTC MMIO interface
#define RTC_MMIO_BASE 0x101000L
```

### 3.2 Kernel Page Table Mapping (`kernel/vm.c`)
In `kernel/vm.c::kvmmake()`, add an identity direct-mapping for the RTC page into the kernel page table alongside UART, VIRTIO, and PLIC:

```c
// kernel/vm.c::kvmmake()
pagetable_t
kvmmake(void)
{
  pagetable_t kpgtbl;

  kpgtbl = (pagetable_t)kalloc();
  memset(kpgtbl, 0, PGSIZE);

  // uart registers
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);

  // goldfish rtc mmio interface (Module 6)
  kvmmap(kpgtbl, RTC_MMIO_BASE, RTC_MMIO_BASE, PGSIZE, PTE_R | PTE_W);

  // virtio mmio disk interface
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);

  // PLIC
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
  ...
```

Since `kvmmap()` identity maps virtual address `0x101000` to physical address `0x101000` with `PTE_R | PTE_W`, kernel code can directly read RTC registers through a volatile pointer.

---

## 4. Data Structure Design (`kernel/rtc.h`)

Create a unified header `kernel/rtc.h` defining the public `struct rtc_time` and internal driver prototypes:

```c
#ifndef _RTC_H_
#define _RTC_H_

#include "types.h"

// Structured date and time representation (UTC)
struct rtc_time {
  int year;   // e.g. 2026
  int month;  // 1 - 12
  int day;    // 1 - 31
  int hour;   // 0 - 23 (24-hour UTC format)
  int minute; // 0 - 59
  int second; // 0 - 59
};

// Driver interface
void rtc_init(void);
int  rtc_get_time(struct rtc_time *t);
void epoch_to_rtc(uint64 epoch_sec, struct rtc_time *t);

#endif // _RTC_H_
```

---

## 5. Calendar Date/Time Translation Mathematics

### 5.1 Epoch Decomposition
The hardware provides Unix epoch seconds $S$ where $S = 0$ corresponds to **Thursday, January 1, 1970 00:00:00 UTC**.

1. **Second**:
   $$t.\text{second} = S \pmod{60}$$
2. **Minute**:
   $$M = \lfloor S / 60 \rfloor, \quad t.\text{minute} = M \pmod{60}$$
3. **Hour**:
   $$H = \lfloor M / 60 \rfloor, \quad t.\text{hour} = H \pmod{24}$$
4. **Days elapsed**:
   $$D = \lfloor H / 24 \rfloor$$

### 5.2 Year and Leap Year Rules
A year $Y$ is a leap year if and only if:
$$(Y \equiv 0 \pmod 4 \land Y \not\equiv 0 \pmod{100}) \lor (Y \equiv 0 \pmod{400})$$

- Leap years possess 366 days; regular years possess 365 days.
- Starting from year $Y = 1970$, iteratively subtract days in year $Y$ from $D$ until $D < \text{days\_in\_year}(Y)$. The remaining $Y$ is the calendar year.

### 5.3 Month and Day Resolution
The days in each month for regular and leap years:
$$\text{days\_in\_month} = [31, \text{leap ? 29 : 28}, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]$$

- Starting from month $M = 1$ (January), iteratively subtract $\text{days\_in\_month}[M-1]$ from $D$ while $D \ge \text{days\_in\_month}[M-1]$.
- The remaining day of month is:
  $$t.\text{day} = D + 1$$
- The resulting month is:
  $$t.\text{month} = M$$

```mermaid
flowchart TD
    START[Epoch Seconds S] --> MOD_S["second = S % 60<br/>total_minutes = S / 60"]
    MOD_S --> MOD_M["minute = total_minutes % 60<br/>total_hours = total_minutes / 60"]
    MOD_M --> MOD_H["hour = total_hours % 24<br/>days = total_hours / 24"]
    MOD_H --> YEAR_LOOP["Initialize Year = 1970<br/>ydays = is_leap(Year) ? 366 : 365"]
    
    YEAR_LOOP --> YEAR_COND{"days >= ydays?"}
    YEAR_COND -- Yes --> SUB_Y["days -= ydays<br/>Year += 1"]
    SUB_Y --> YEAR_LOOP
    YEAR_COND -- No --> YEAR_DONE["year = Year<br/>mon = 0"]

    YEAR_DONE --> MON_LOOP["mdays = days_in_month[mon]"]
    MON_LOOP --> MON_COND{"days >= mdays?"}
    MON_COND -- Yes --> SUB_M["days -= mdays<br/>mon += 1"]
    SUB_M --> MON_LOOP
    MON_COND -- No --> MON_DONE["month = mon + 1<br/>day = days + 1"]
    
    MON_DONE --> FINISH["Populate struct rtc_time(year, month, day, hour, minute, second)"]
```

---

## 6. System Call Implementation (`kernel/sysproc.c`)

### 6.1 `sys_gettime` Handler
Implemented in `kernel/sysproc.c`:

```c
/* MODULE 6: Real-Time Clock - gettime */
uint64
sys_gettime(void)
{
  uint64 uaddr;
  struct rtc_time kt;

  argaddr(0, &uaddr);

  // Validate user space pointer
  if (uaddr == 0 || uaddr >= MAXVA || uaddr + sizeof(struct rtc_time) >= MAXVA)
    return -1;

  // Retrieve time from hardware and decompose into calendar format
  if (rtc_get_time(&kt) < 0)
    return -1;

  // Transfer populated structure to user space
  if (either_copyout(1, uaddr, &kt, sizeof(kt)) < 0)
    return -1;

  return 0;
}
```

### 6.2 Driver Implementation (`kernel/rtc.c`)
Create `kernel/rtc.c` added to `OBJS` in `Makefile`:

```c
#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "memlayout.h"
#include "spinlock.h"
#include "rtc.h"

static struct spinlock rtc_lock;

void
rtc_init(void)
{
  initlock(&rtc_lock, "rtc");
}

int
rtc_get_time(struct rtc_time *t)
{
  if (t == 0)
    return -1;

  acquire(&rtc_lock);

  volatile uint32 *base = (volatile uint32 *)RTC_MMIO_BASE;

  // Reading RTC_TIME_LOW atomically latches upper 32 bits into RTC_TIME_HIGH
  uint32 low = base[0];  // Offset 0x00: RTC_TIME_LOW
  uint32 high = base[1]; // Offset 0x04: RTC_TIME_HIGH

  release(&rtc_lock);

  uint64 time_ns = ((uint64)high << 32) | (uint64)low;
  uint64 epoch_sec = time_ns / 1000000000ULL;

  epoch_to_rtc(epoch_sec, t);
  return 0;
}
```

---

## 7. Edge Cases & Defensive Programming

1. **Atomic Register Latching**:
   - The Goldfish RTC hardware contract specifies reading `TIME_LOW` latches `TIME_HIGH`. Reading in reverse order would violate the latching invariant.
2. **Spinlock Protection (`rtc_lock`)**:
   - Multi-core SMP environments (e.g. 3 CPUs running concurrently) could interleave reads if uncoordinated. `rtc_lock` guarantees CPU 1 finishes reading both `TIME_LOW` and `TIME_HIGH` before CPU 2 triggers a new latch.
3. **Gregorian Leap Year Edge Cases**:
   - Century rules ($Y \% 100 == 0 \land Y \% 400 \ne 0$) correctly classify year 2100 as non-leap, year 2000 as leap, and years 2024, 2028 as leap.
4. **User Pointer Bounds Validation**:
   - Rejects `NULL` pointer (`0`).
   - Rejects addresses exceeding `MAXVA`.
   - Rejects unmapped addresses caught by `either_copyout()`.
5. **Stack Pressure Defense**:
   - Large test buffers in `user/datetest.c` are allocated in `.bss` (`static`) to prevent user stack overflows on xv6's 4KB stack.

---

## 8. Test-Driven Development (TDD) Task Card Mapping

A suite of 17 test cases (`TC-001` through `TC-017`) will be specified under `docs/module-06/tdd/`:

| Task Card ID | Test Scenario / Objective | Target System Call(s) |
| :--- | :--- | :--- |
| **TC-001** | Hardware MMIO RTC mapping and read success | `gettime(&t)` |
| **TC-002** | Valid Year range verification ($\ge 2026$) | `gettime(&t)` |
| **TC-003** | Valid Month range verification ($1 \le \text{month} \le 12$) | `gettime(&t)` |
| **TC-004** | Valid Day range verification ($1 \le \text{day} \le 31$) | `gettime(&t)` |
| **TC-005** | Valid 24-hour Hour range verification ($0 \le \text{hour} \le 23$) | `gettime(&t)` |
| **TC-006** | Valid Minute range verification ($0 \le \text{minute} \le 59$) | `gettime(&t)` |
| **TC-007** | Valid Second range verification ($0 \le \text{second} \le 59$) | `gettime(&t)` |
| **TC-008** | Monotonic time advancement across pause/delay | `gettime()`, `pause()` |
| **TC-009** | NULL pointer defense (`gettime(0) == -1`) | `gettime(0)` |
| **TC-010** | Invalid & unmapped high pointer defense | `gettime(bad_ptr)` |
| **TC-011** | Calendar conversion leap-year math integrity | Internal conversion verification |
| **TC-012** | System call dispatch number 33 and user stubs | `gettime()` |
| **TC-013** | Module 5 (`permtest`) non-regression verification | `permtest` binary execution |
| **TC-014** | Module 4 (`dmesg`) non-regression verification | `dmesg` binary execution |
| **TC-015** | Module 3 (`fdinfo`) non-regression verification | `fdinfo` binary execution |
| **TC-016** | Module 2 (`shmtest`) non-regression verification | `shmtest` binary execution |
| **TC-017** | Module 1 (`pausetest`) non-regression verification | `pausetest` binary execution |

---

## 9. Automated Test Runner & Verification Harness

### 9.1 Test Script (`scripts/run_module06_tests.sh`)
The test runner script will:
1. Build kernel and filesystem: `make -j kernel/kernel fs.img`.
2. Boot QEMU with a watchdog timeout.
3. Automatically execute the test chain:
   - `datetest` (Module 6 verification).
   - `permtest` (Module 5 non-regression).
   - `dmesg` (Module 4 non-regression).
   - `fdinfo` (Module 3 non-regression).
   - `shmtest` (Module 2 non-regression).
   - `pausetest` (Module 1 non-regression).
4. Capture and archive all console output to `logs/module-06/verification.log` and `logs/module-06/datetest_<timestamp>.log`.
5. Parse and confirm all assertions `[TC-001]` through `[TC-017]`.
6. Exit with return code `0` on 100% pass rate.

---

## 10. Backward Compatibility & Non-Regression Strategy

- **Preservation of Existing Syscalls**:
  - Module 1: `SYS_pause_proc` (23), `SYS_resume_proc` (24)
  - Module 2: `SYS_shmget` (25), `SYS_shmat` (26), `SYS_shmdt` (27)
  - Module 3: `SYS_fdinfo` (28)
  - Module 4: `SYS_klog` (29)
  - Module 5: `SYS_setuid` (30), `SYS_getuid` (31), `SYS_chmod` (32)
  - Module 6: `SYS_gettime` assigned number **33**.
- **Page Table Isolation**:
  - The Goldfish RTC is mapped at physical address `0x101000` solely in the kernel page table (`kvmmake()`). It does not overlap with RAM (`0x80000000+`) or user space page tables (`0x0` to `MAXVA`), preventing memory corruption.

---

## 11. Implementation Sequence Flowchart

```mermaid
flowchart LR
    P1[1. Plan: docs/module-06/plan.md] --> P2[2. TDD Task Cards:<br/>TC-001 to TC-017]
    P2 --> P3[3. Kernel MMIO & RTC Driver:<br/>memlayout.h, vm.c, rtc.h, rtc.c]
    P3 --> P4[4. Syscall Wiring:<br/>syscall.h, syscall.c, sysproc.c, defs.h]
    P4 --> P5[5. User Test Suite & Build:<br/>user.h, usys.pl, datetest.c, Makefile]
    P5 --> P6[6. Verification Execution:<br/>scripts/run_module06_tests.sh]
    P6 --> P7[7. Verify 100% Pass in logs/module-06/]
```