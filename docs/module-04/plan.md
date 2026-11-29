# Module 4: Kernel Log Buffer (dmesg) — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 4 — Kernel Log Buffer (`dmesg`)
- **Subsystem**: Kernel Logging & Diagnostic Ring Buffer
- **Target Kernel**: `xv6-riscv`
- **New System Call**: `int klog(char *buf, int size)`
- **Syscall Number**: `SYS_klog 29` (cleanly sequenced after Module 1 `pause_proc`/`resume_proc` 23/24, Module 2 `shmget`/`shmat`/`shmdt` 25/26/27, and Module 3 `fdinfo` 28)
- **User Verification Utility**: `dmesg` (`user/dmesg.c`)
- **Automated Verification Script**: `scripts/run_module04_tests.sh`
- **Target Verification Log**: `logs/module-04/verification.log`
- **Difficulty**: Easy-Medium
- **Primary Objective**: Implement an in-memory circular ring buffer inside the xv6 kernel that concurrently intercepts all formatted kernel console outputs (`printk()` / `printf()`). Provide a secure user-space system call `klog(buf, size)` allowing user-land diagnostic utilities (such as `dmesg`) to extract historical and runtime kernel log records without blocking console drivers, corrupting memory, or suffering from race conditions and deadlocks.

---

## 2. Architectural Analysis & Circular Ring Buffer Mechanics

### 2.1 The Kernel Logging Subsystem
In standard `xv6-riscv`, kernel messages (e.g. boot messages `"xv6 kernel is booting"`, CPU status `"hart 1 starting"`, traps, process terminations) are emitted through `printk()` in `kernel/printk.c`. Output is routed immediately to the UART hardware via `consputc()`. Once characters scroll off the terminal emulator, they are lost forever.

Module 4 introduces an internal **Kernel Log Ring Buffer (`klog`)** that hooks into character output, capturing every byte printed by the kernel into a fixed-size memory buffer (`KLOG_SIZE`).

```mermaid
graph TD
    subgraph Kernel Space
        KP["kernel/printk.c<br/>printk(fmt, ...)"]
        CP["consputc(char c)"]
        UART["UART Hardware<br/>(Serial Terminal Console)"]
        
        subgraph Kernel Log Buffer Subsystem
            KL_LOCK["klog.lock (Spinlock)"]
            KLOG_PUT["klog_putc(char c)"]
            RING_BUF[("Circular Ring Buffer<br/>buf[KLOG_SIZE]<br/>head monotonic counter<br/>KLOG_SIZE = 2048 bytes")]
        end
        
        SYS_KLOG["kernel/sysproc.c<br/>sys_klog()"]
    end

    subgraph User Space
        DMESG["user/dmesg<br/>dmesg.c"]
        USER_BUF["User Memory Buffer<br/>char buf[size]"]
    end

    KP -->|"1. Format chars"| CP
    CP -->|"2a. Serial Output"| UART
    CP -->|"2b. Log Interception"| KLOG_PUT
    KLOG_PUT -->|"3. Synchronized write"| KL_LOCK
    KL_LOCK -->|"4. Overwrite oldest on wrap"| RING_BUF

    DMESG -->|"5. invoke klog(buf, size)"| SYS_KLOG
    SYS_KLOG -->|"6. Snapshot under klog.lock"| RING_BUF
    SYS_KLOG -->|"7. either_copyout()"| USER_BUF
```

---

## 3. Data Structure Design (`kernel/klog.h` & `kernel/klog.c`)

### 3.1 Ring Buffer Sizing & Counter Layout
The kernel log buffer is designed with a fixed capacity of **2048 bytes** (`KLOG_SIZE = 2048`). Sizing at 2048 bytes ensures sufficient storage for all boot banner messages, driver initializations, trap warnings, and module test outputs while remaining lightweight and easily copied to user space.

```c
#ifndef _KLOG_H_
#define _KLOG_H_

#define KLOG_SIZE 2048   // Capacity of kernel log ring buffer in bytes

// Kernel Log Ring Buffer State
struct klog_buffer {
  struct spinlock lock;       // Protects head counter and buffer contents
  char buf[KLOG_SIZE];        // Circular storage array
  uint head;                  // Monotonically increasing write sequence counter
};

#endif // _KLOG_H_
```

### 3.2 Monotonic Sequence Math & Overwrite Policy
Rather than maintaining separate wrap-around read and write pointers that risk ambiguity between empty and full states, the subsystem uses a **monotonically increasing sequence counter (`head`)**:

1. **Write Operation (`klog_putc(char c)`)**:
   - The character is placed at index `head % KLOG_SIZE`.
   - `head` is incremented: `head++`.
   - When `head >= KLOG_SIZE`, the buffer has wrapped around. The oldest stored byte was previously at `(head - KLOG_SIZE) % KLOG_SIZE` and is overwritten automatically in $O(1)$ time. No memory allocations or buffer shifts occur.
2. **Buffer Fill State**:
   - Total valid bytes available in the buffer is:
     $$\text{available} = \begin{cases} \text{head}, & \text{if } \text{head} < \text{KLOG\_SIZE} \\ \text{KLOG\_SIZE}, & \text{if } \text{head} \ge \text{KLOG\_SIZE} \end{cases}$$
   - Oldest available byte is at index:
     $$\text{oldest\_idx} = (\text{head} - \text{available}) \pmod{\text{KLOG\_SIZE}}$$
3. **Sequential Read Extraction**:
   - When extracting $N$ bytes (where $N = \min(\text{available}, \text{user\_size})$):
   - The reader copies $N$ bytes starting from logical offset `head - N` up to `head - 1`.
   - For any offset $i \in [0, N-1]$, character is retrieved from:
     $$\text{char} = \text{buf}[(\text{head} - N + i) \pmod{\text{KLOG\_SIZE}}]$$
   - This guarantees strictly chronological ordering (oldest log record to newest).

---

## 4. Concurrency, Locking & Deadlock Prevention

Kernel logging is invoked across diverse contexts, including normal syscalls, interrupt handlers (UART, timer, disk), and fatal kernel `panic()`. The synchronization architecture must guarantee:

```mermaid
sequenceDiagram
    autonumber
    participant CPU1 as CPU 1 (printk)
    participant PR as pr.lock
    participant KL as klog.lock
    participant RB as Ring Buffer
    participant CPU2 as CPU 2 (klog syscall)
    participant VM as either_copyout()

    CPU1->>PR: acquire(&pr.lock)
    CPU1->>KL: acquire(&klog.lock)
    CPU1->>RB: buf[head % KLOG_SIZE] = c; head++
    CPU1->>KL: release(&klog.lock)
    CPU1->>PR: release(&pr.lock)

    CPU2->>KL: acquire(&klog.lock)
    CPU2->>RB: Snapshot N bytes into local stack buffer
    CPU2->>KL: release(&klog.lock)
    CPU2->>VM: either_copyout(1, ubuf, kbuf, N)
```

1. **Strict Lock Ordering (`pr.lock` $\rightarrow$ `klog.lock`)**:
   - `printk()` holds `pr.lock` to prevent garbled console lines. Inside `consputc()`, `klog_putc()` acquires `klog.lock`.
   - `sys_klog()` acquires **ONLY** `klog.lock`. It never touches `pr.lock`.
   - Because `sys_klog()` never acquires `pr.lock`, an AB-BA deadlock between console output and log reading is mathematically impossible.
2. **No Memory Allocation or Sleep in `klog_putc()`**:
   - `klog_putc()` executes in $O(1)$ constant time, performs only memory assignment and integer increment, and never sleeps or allocates memory. It is 100% safe to invoke from interrupt handlers.
3. **Panic State Bypass**:
   - If `panicking != 0` (kernel panic in progress), `klog_putc()` bypasses `klog.lock` acquisition if the current CPU already holds it, ensuring fatal crash diagnostics are recorded without freezing CPUs in infinite lock contention.
4. **Zero Recursive Print Loops**:
   - Under no circumstances does any code inside `klog.c`, `klog_putc()`, or `sys_klog()` call `printk()`, `printf()`, or `consputc()`. This eliminates recursive re-entrant print loops.
5. **No Locks Held Across `copyout`**:
   - `sys_klog()` snapshots the requested log bytes into a local temporary buffer `kbuf[KLOG_SIZE]` while holding `klog.lock`.
   - `klog.lock` is **released prior to invoking `either_copyout()`**, respecting the core xv6 invariant that spinlocks must never be held during user memory access.

---

## 5. Syscall Specification: `klog(buf, size)`

### 5.1 Signature & Return Semantics
- **User-space Prototype**:
  ```c
  int klog(char *buf, int size);
  ```
- **Arguments**:
  - `buf`: User-space pointer to character buffer where log bytes will be stored.
  - `size`: Maximum number of bytes to retrieve (positive integer).
- **Return Values**:
  - `> 0`: Success. Returns the exact number of bytes copied into `buf`.
  - `0`: Success. Buffer is empty (no logs recorded yet).
  - `-1`: Error. Invalid buffer pointer (`NULL` or $\ge$ `MAXVA`), non-positive size (`size <= 0`), or user copyout failure.

### 5.2 Control Flow Diagram

```mermaid
sequenceDiagram
    autonumber
    participant U as User Utility (dmesg)
    participant SK as sys_klog() (kernel/sysproc.c)
    participant KL as klog_read() (kernel/klog.c)
    participant VM as either_copyout()

    U->>SK: klog(buf, size)
    SK->>SK: argaddr(0, &ubuf) & argint(1, &size)
    SK->>SK: Validate ubuf != NULL && ubuf < MAXVA && size > 0
    alt Invalid Arguments
        SK-->>U: return -1
    end

    SK->>KL: klog_read(kbuf, size)
    KL->>KL: acquire(&klog.lock)
    KL->>KL: n = min(available, size)
    KL->>KL: Copy n bytes from logical head-n..head into kbuf
    KL->>KL: release(&klog.lock)
    KL-->>SK: return n

    alt n == 0 (Buffer Empty)
        SK-->>U: return 0
    end

    SK->>VM: either_copyout(1, ubuf, kbuf, n)
    alt Copyout Error
        SK-->>U: return -1
    end

    SK-->>U: return n (Bytes Copied)
```

---

## 6. Defensive Error Matrix & Edge Cases

| Scenario | Input Condition | Expected Return | System Defense & Safety |
| :--- | :--- | :--- | :--- |
| **Negative / Zero Size** | `size = 0`, `size = -5` | `-1` | Rejected at syscall argument validation |
| **Null User Buffer** | `buf = NULL (0)` | `-1` | Rejected before reading buffer |
| **Invalid High Address** | `buf = 0xFFFFFFFFFFFF` | `-1` | Rejected by `buf >= MAXVA` boundary check |
| **Unmapped User Memory** | Valid range but unmapped page | `-1` | `either_copyout()` detects fault and safely returns `-1` |
| **Empty Log Buffer** | Before any print output | `0` | Returns 0 bytes copied cleanly |
| **Size Exceeds Buffer** | `size > KLOG_SIZE` (e.g. 8192) | Up to `KLOG_SIZE` | Clamped to total available bytes (`n = min(avail, size)`) |
| **Partial Read** | `size < available` | Exactly `size` | Copies the most recent `size` bytes |
| **Wrap-Around Overwrite** | Logs exceed `KLOG_SIZE` | Oldest overwritten | Sequence arithmetic continuously streams chronological text |
| **Concurrent Print Activity** | Another core calls `printk()` | Thread-safe | Protected by `klog.lock`, snapshot is internally coherent |

---

## 7. User Test Suite (`user/dmesg.c`)

The user-space utility `$U/_dmesg` (`user/dmesg.c`) serves dual purposes:
1. When executed as a tool: reads and prints the kernel log buffer to stdout.
2. When executed in automated test mode: comprehensively validates all functional and boundary requirements:

- **TC-001: Capture Kernel Boot Messages**:
  - Invokes `klog()`, searches returned buffer for known boot strings (`"xv6 kernel is booting"`, `"hart 1 starting"`).
- **TC-002: Runtime Log Interception**:
  - Triggers kernel message via known syscall or user operation.
  - Verifies that new message appears in subsequent `klog()` buffer.
- **TC-003: Ring Buffer Wrap-Around & Overwrite**:
  - Writes extensive diagnostic messages exceeding `KLOG_SIZE` (2048 bytes).
  - Asserts oldest messages are cleanly overwritten while recent messages remain intact and correctly ordered.
- **TC-004: Byte Count Return Accuracy**:
  - Asserts `klog(buf, size)` returns exact count $N \le size$.
- **TC-005: Boundary Defense for Non-Positive Size**:
  - Asserts `klog(buf, 0) == -1` and `klog(buf, -1) == -1`.
- **TC-006: Defense Against NULL Buffer Pointer**:
  - Asserts `klog(0, 1024) == -1`.
- **TC-007: Defense Against Invalid / Unmapped Pointers**:
  - Asserts `klog((char*)0xFFFFFFFFFFFF0000, 512) == -1`.
- **TC-008: Partial Buffer Retrieval**:
  - Queries with small `size = 64`. Asserts exactly 64 bytes returned.
- **TC-009: Chronological Ordering Verification**:
  - Asserts sequential timestamp/message tags appear in strictly ascending chronological order.
- **TC-010: Concurrency Stress Test**:
  - Spawns multiple concurrent processes triggering kernel output while a reader polls `klog()`.
  - Asserts no deadlocks, memory corruptions, or kernel panics.
- **TC-011: Syscall Wiring & Dispatch Table (SYS_klog 29)**:
  - Validates syscall number 29 dispatch and user stub linkage.
- **TC-012: Non-Regression for Module 3 (`fdinfo`)**:
  - Confirms `fdinfo` test suite passes with 100% success rate.
- **TC-013: Non-Regression for Module 2 (`shmtest`)**:
  - Confirms `shmtest` test suite passes with 100% success rate.
- **TC-014: Non-Regression for Module 1 (`pausetest`)**:
  - Confirms `pausetest` test suite passes with 100% success rate.

---

## 8. Verification Plan & Automated Runner

An automated bash test runner script `scripts/run_module04_tests.sh` will orchestrate the verification pipeline:

```mermaid
flowchart TD
    A["scripts/run_module04_tests.sh"] --> B["1. Compile kernel/kernel & fs.img"]
    B --> C["2. Boot QEMU with Watchdog (150s)"]
    C --> D["3. Run dmesg (Module 4 Test Suite)"]
    D --> E["4. Run fdinfo (Module 3 Non-Regression)"]
    E --> F["5. Run shmtest (Module 2 Non-Regression)"]
    F --> G["6. Run pausetest (Module 1 Non-Regression)"]
    G --> H["7. Archive to logs/module-04/"]
    H --> I["8. Parse TC-001 through TC-014 assertions"]
    I --> J["9. Output Overall PASS/FAIL Banner"]
```

### Outputs & Logging
- **Execution Script**: `scripts/run_module04_tests.sh`
- **Primary Log**: `logs/module-04/verification.log`
- **Archived Log**: `logs/module-04/dmesg_<timestamp>.log`
- **Success Criteria**:
  - `=== ALL MODULE 4 TESTS PASSED ===`
  - `=== ALL MODULE 3 TESTS PASSED ===`
  - `=== ALL MODULE 2 TESTS PASSED ===`
  - `=== ALL MODULE 1 TESTS PASSED ===`
  - `>>> OVERALL RESULT: ALL MODULE 4 TESTS PASSED (100% SUCCESS) <<<`

---

## 9. File Touch Points & Modifications

1. `kernel/klog.h` *(NEW)*:
   - Buffer size macro `KLOG_SIZE`, `struct klog_buffer`, and helper prototypes.
2. `kernel/klog.c` *(NEW)*:
   - Ring buffer initialization `klog_init()`.
   - Character write helper `klog_putc(char c)`.
   - Buffer extraction helper `klog_read(char *dst, int max_bytes)`.
3. `kernel/console.c`:
   - Hook `klog_putc(c)` into `consputc()` (or inside `kernel/printk.c`).
4. `kernel/main.c`:
   - Add `klog_init();` during initial kernel boot sequence.
5. `kernel/defs.h`:
   - Declare `klog_init(void);`, `klog_putc(char);`, `klog_read(char*, int);`.
6. `kernel/syscall.h`:
   - Add `#define SYS_klog 29`.
7. `kernel/syscall.c`:
   - Add `extern uint64 sys_klog(void);` and `[SYS_klog] = sys_klog`.
8. `kernel/sysproc.c`:
   - Implement `sys_klog(void)`.
9. `user/user.h`:
   - Add `int klog(char *, int);`.
10. `user/usys.pl`:
    - Add `entry("klog");`.
11. `Makefile`:
    - Add `$K/klog.o` to `OBJS`.
    - Add `$U/_dmesg\` to `UPROGS` (preserving `_pausetest`, `_shmtest`, and `_fdinfo`).
12. `user/dmesg.c` *(NEW)*:
    - User program and TDD verification suite.
13. `scripts/run_module04_tests.sh` *(NEW)*:
    - Automated test runner script.
