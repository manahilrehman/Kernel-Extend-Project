# Module 3: File Descriptor Info — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 3 — File Descriptor Info (`fdinfo`)
- **Subsystem**: Open-File Table (`proc->ofile` & `ftable`)
- **Target Kernel**: `xv6-riscv`
- **New System Call**: `int fdinfo(int fd, struct fd_info *info)`
- **Syscall Number**: `SYS_fdinfo 28` (following Module 1 `pause_proc`/`resume_proc` 23/24 and Module 2 `shmget`/`shmat`/`shmdt` 25/26/27)
- **User Verification Utility**: `fdinfo` (`user/fdinfo.c`)
- **Automated Verification Script**: `scripts/run_module03_tests.sh`
- **Target Verification Log**: `logs/module-03/verification.log`
- **Difficulty**: Easy
- **Primary Objective**: Provide user-space applications, debuggers, system monitors, and diagnostics tools with the ability to query metadata about any open file descriptor. This includes inspecting the underlying file type (`FD_PIPE`, `FD_INODE`, `FD_DEVICE`), open access flags (`readable`, `writable`), current read/write offset (`off`), file size (`size`), inode number (`inum`), major device number (`major`), and open-file reference counts (`ref`) across process hierarchies.

---

## 2. Architectural Analysis & Open-File Subsystem Mechanics

### 2.1 File Descriptor Architecture in xv6-riscv
In standard `xv6-riscv`, file abstraction consists of a two-level indirection architecture:
1. **Per-Process File Table (`p->ofile[NOFILE]`)**:
   - Each process possesses an array of `NOFILE` (16) pointers to `struct file`.
   - File descriptors (`0, 1, ..., NOFILE-1`) index directly into this array.
   - An entry is `0` (NULL) if that file descriptor is unused or closed.
2. **Global Open-File Table (`ftable`)**:
   - An array of `NFILE` (100) `struct file` entries protected by `ftable.lock`.
   - Each `struct file` tracks:
     - `type`: `FD_NONE` (0), `FD_PIPE` (1), `FD_INODE` (2), `FD_DEVICE` (3).
     - `ref`: Reference counter tracking how many descriptors across all processes point to this `struct file` (incremented on `dup()` and `fork()`, decremented on `close()` and `exit()`).
     - `readable` / `writable`: Access permission booleans established during `sys_open()` or `sys_pipe()`.
     - `off`: Byte offset for regular files (`FD_INODE`).
     - `ip`: Inode pointer for `FD_INODE` and `FD_DEVICE`.
     - `pipe`: Pipe pointer for `FD_PIPE`.
     - `major`: Device driver index for `FD_DEVICE`.

```mermaid
graph TD
    subgraph Process 1 (PID 10)
        FD0_P1["fd 0 (stdin)"]
        FD1_P1["fd 1 (stdout)"]
        FD3_P1["fd 3 (data.txt)"]
        FD4_P1["fd 4 (pipe rd)"]
    end

    subgraph Process 2 (PID 11 - Child of P1)
        FD0_P2["fd 0 (stdin)"]
        FD1_P2["fd 1 (stdout)"]
        FD3_P2["fd 3 (data.txt)"]
        FD5_P2["fd 5 (pipe wr)"]
    end

    subgraph Global File Table (ftable)
        CONSOLE_FILE["struct file (CONSOLE)<br/>type=FD_DEVICE, ref=4<br/>readable=1, writable=1"]
        INODE_FILE["struct file (data.txt)<br/>type=FD_INODE, ref=2<br/>off=128, readable=1, writable=0"]
        PIPE_RD_FILE["struct file (pipe[0])<br/>type=FD_PIPE, ref=1<br/>readable=1, writable=0"]
        PIPE_WR_FILE["struct file (pipe[1])<br/>type=FD_PIPE, ref=1<br/>readable=0, writable=1"]
    end

    subgraph Hardware & FS Backing
        DEV_CONSOLE["Console Device (major=1)"]
        FS_INODE["Disk Inode (inum=14, size=1024)"]
        PIPE_BUF["Kernel Pipe Ring Buffer"]
    end

    FD0_P1 --> CONSOLE_FILE
    FD1_P1 --> CONSOLE_FILE
    FD0_P2 --> CONSOLE_FILE
    FD1_P2 --> CONSOLE_FILE

    FD3_P1 --> INODE_FILE
    FD3_P2 --> INODE_FILE

    FD4_P1 --> PIPE_RD_FILE
    FD5_P2 --> PIPE_WR_FILE

    CONSOLE_FILE --> DEV_CONSOLE
    INODE_FILE --> FS_INODE
    PIPE_RD_FILE --> PIPE_BUF
    PIPE_WR_FILE --> PIPE_BUF
```

---

## 3. Data Structure Design (`struct fd_info`)

To guarantee strict encapsulation and cross-module safety without modifying core structures in `kernel/file.h`, a dedicated structure `struct fd_info` is defined. This structure is shared identically between user space (`user/user.h`) and kernel space (`kernel/fdinfo.h`):

```c
#ifndef _FDINFO_H_
#define _FDINFO_H_

#include "types.h"

// Underlying file types
#define FD_TYPE_NONE    0   // Unused / closed
#define FD_TYPE_PIPE    1   // UNIX Pipe
#define FD_TYPE_INODE   2   // Regular file or directory
#define FD_TYPE_DEVICE  3   // Character device (e.g., CONSOLE)

// Diagnostic metadata container
struct fd_info {
  int type;          // FD_TYPE_* enum value
  int ref;           // Reference count in ftable
  int readable;      // 1 if opened with read permission, 0 otherwise
  int writable;      // 1 if opened with write permission, 0 otherwise
  uint offset;       // Current read/write file offset (bytes)
  uint size;         // File size in bytes (FD_TYPE_INODE)
  uint inum;         // Inode number (FD_TYPE_INODE or FD_TYPE_DEVICE)
  short major;       // Major device number (FD_TYPE_DEVICE)
  short minor;       // Minor device number (FD_TYPE_DEVICE)
};

#endif // _FDINFO_H_
```

### 3.1 Field Semantics & Mapping Matrix

| Field | Source in Kernel | `FD_PIPE` | `FD_INODE` | `FD_DEVICE` |
| :--- | :--- | :--- | :--- | :--- |
| `type` | `f->type` | `FD_TYPE_PIPE` (1) | `FD_TYPE_INODE` (2) | `FD_TYPE_DEVICE` (3) |
| `ref` | `f->ref` | Exact reference count | Exact reference count | Exact reference count |
| `readable` | `f->readable` | `1` if read end, else `0` | `1` if `O_RDONLY`/`O_RDWR` | `1` if console read |
| `writable` | `f->writable` | `1` if write end, else `0` | `1` if `O_WRONLY`/`O_RDWR` | `1` if console write |
| `offset` | `f->off` | `0` (pipes have no offset) | Current byte offset | `0` (devices have no offset) |
| `size` | `f->ip->size` | `0` | Actual file size | `0` |
| `inum` | `f->ip->inum` | `0` | Disk inode number | Disk inode number (if mapped) |
| `major` | `f->major` or `f->ip->major` | `0` | `0` | Major device number (e.g. 1) |
| `minor` | `f->ip->minor` | `0` | `0` | Minor device number |

---

## 4. Syscall Specification & Control Flow

### 4.1 System Call Signature
- **User-space prototype**:
  ```c
  int fdinfo(int fd, struct fd_info *info);
  ```
- **Return Values**:
  - `0`: Success. The structure pointed to by `info` is populated with diagnostic metadata.
  - `-1`: Error. Invalid descriptor, closed descriptor, invalid pointer, or `copyout` failure.

### 4.2 Syscall Flow Diagram

```mermaid
sequenceDiagram
    autonumber
    participant U as User Program (fdinfo)
    participant SK as sys_fdinfo() (kernel/sysfile.c)
    participant PT as Process Table (myproc()->ofile)
    participant FT as Global ftable & inode
    participant VM as Virtual Memory (copyout)

    U->>SK: fdinfo(fd, &info)
    SK->>SK: argint(0, &fd) & argaddr(1, &info_addr)
    SK->>SK: Validate bounds (0 <= fd < NOFILE) & (info_addr != 0)
    alt Invalid Bounds
        SK-->>U: return -1
    end

    SK->>PT: Inspect myproc()->ofile[fd]
    alt Descriptor Closed (ofile[fd] == NULL)
        SK-->>U: return -1
    end

    SK->>FT: acquire(&ftable.lock)
    SK->>FT: Read f->type, f->ref, f->readable, f->writable, f->off
    alt f->type == FD_INODE / FD_DEVICE
        SK->>FT: Safely read f->ip->size, f->ip->inum, f->major
    end
    SK->>FT: release(&ftable.lock)

    SK->>VM: either_copyout(1, info_addr, &kinfo, sizeof(kinfo))
    alt copyout fails (bad user address)
        SK-->>U: return -1
    end

    SK-->>U: return 0 (Success)
```

---

## 5. Concurrency, Locking & Kernel Invariants

1. **Lock Ordering & Spinlock Safety**:
   - `ftable.lock` protects `f->ref` and the allocation state of `struct file`.
   - `sys_fdinfo()` acquires `ftable.lock` while extracting `f->ref`, `f->readable`, `f->writable`, `f->type`, and `f->off`.
   - `ftable.lock` must be **released before invoking `either_copyout()`**, because `copyout()` may trigger a page fault or page allocation which must never be executed while holding a spinlock.
2. **Inode Field Access**:
   - For `FD_INODE` and `FD_DEVICE`, `f->ip` is guaranteed non-null while `f->ref >= 1`.
   - Immutable fields `f->ip->inum`, `f->ip->type`, and `f->ip->major` can be inspected safely.
   - For `f->ip->size`, standard atomic word read is performed.
3. **No Side Effects on File State**:
   - `fdinfo()` is strictly an **observer** system call. It never modifies `f->off`, never alters `f->ref`, and does not lock files against concurrent readers/writers.

---

## 6. Edge Cases & Defensive Error Matrix

| Scenario | Input Parameters | Expected Return | Rationale / Defense |
| :--- | :--- | :--- | :--- |
| **Negative File Descriptor** | `fd = -1`, `fd = -100` | `-1` | Lower boundary check `fd < 0` rejected |
| **Out-of-Bounds Descriptor** | `fd = 16`, `fd = 64` | `-1` | Upper boundary check `fd >= NOFILE` rejected |
| **Unallocated Descriptor** | `fd = 7` (never opened) | `-1` | `myproc()->ofile[fd] == 0` rejected |
| **Closed Descriptor** | `close(fd)` then `fdinfo(fd)` | `-1` | Closed slot is cleared to 0 |
| **Null User Pointer** | `info = NULL (0)` | `-1` | `argaddr` validation / `copyout` fails |
| **Invalid User Virtual Address**| `info = (void*)0xFFFFFFFFFFFF` | `-1` | `copyout` returns error when unmapped |
| **Kernel Space Virtual Address**| `info = (void*)0x80000000` | `-1` | `copyout` rejects addresses >= `MAXVA` or read-only |
| **Standard File Descriptors** | `fd = 0, 1, 2` | `0` | Console device (`FD_TYPE_DEVICE`), ref >= 1 |
| **Duped File Descriptors** | `dup(fd)` | `0` | Both fds report `ref = 2`, identical offset |
| **Forked Process Descriptors** | `fork()` | `0` | Both child and parent report `ref = 2` |

---

## 7. User Verification Test Suite (`user/fdinfo.c`)

The test suite executable `$U/_fdinfo` (`user/fdinfo.c`) validates all functional aspects and boundary defenses:

1. **TC-001: Query Standard Descriptors (0, 1, 2)**:
   - Validates that stdin (0), stdout (1), stderr (2) report `FD_TYPE_DEVICE`, `major == CONSOLE (1)`, correct read/write permissions, and `ref >= 1`.
2. **TC-002: Query Newly Created Regular File**:
   - Creates file `test_file.txt` with `O_CREATE | O_RDWR`.
   - Validates `type == FD_TYPE_INODE`, `readable == 1`, `writable == 1`, `offset == 0`, `size == 0`, and valid `inum > 0`.
3. **TC-003: Verify Offset & Size Tracking on Write**:
   - Writes 256 bytes into file.
   - Validates `offset == 256`, `size == 256`.
4. **TC-004: Verify Offset Tracking on Read**:
   - Re-opens file for read (`O_RDONLY`).
   - Reads 64 bytes.
   - Validates `offset == 64`, `size == 256`, `readable == 1`, `writable == 0`.
5. **TC-005: Query Read and Write Ends of UNIX Pipe**:
   - Calls `pipe(pfd)`.
   - Validates `pfd[0]` (`readable == 1`, `writable == 0`, `type == FD_TYPE_PIPE`, `offset == 0`).
   - Validates `pfd[1]` (`readable == 0`, `writable == 1`, `type == FD_TYPE_PIPE`, `offset == 0`).
6. **TC-006: Reference Count Tracking via `dup()`**:
   - Calls `fd2 = dup(fd1)`.
   - Validates both `fd1` and `fd2` report `ref == 2`.
   - Closes `fd1`; validates `fd2` reports `ref == 1`.
7. **TC-007: Reference Count Tracking Across `fork()`**:
   - Opens file, forks child process.
   - Validates parent and child observe `ref == 2`.
   - Child closes fd and exits; validates parent observes `ref == 1`.
8. **TC-008: Boundary Checks for Negative & Out-of-Range Descriptors**:
   - Tests `fd = -1`, `fd = -10`, `fd = NOFILE`, `fd = 100`.
   - Asserts all return `-1`.
9. **TC-009: Verification of Unopened and Closed Descriptors**:
   - Asserts unallocated descriptor returns `-1`.
   - Opens file, confirms success, closes file, asserts immediate subsequent `fdinfo` returns `-1`.
10. **TC-010: Defense Against Null and Invalid User Pointers**:
    - Tests `info = 0` (NULL), `info = (void*)0xFFFFFFFFFFFF`.
    - Asserts kernel returns `-1` safely without fault or panic.
11. **TC-011: Directory File Descriptor Inspection**:
    - Opens directory `.` (`O_RDONLY`).
    - Validates `type == FD_TYPE_INODE`, `readable == 1`, `writable == 0`, `size > 0`.
12. **TC-012: Syscall Wiring & Dispatch Verification**:
    - Confirms `SYS_fdinfo` (28) dispatch table entry and user stub linkage.
13. **TC-013: Non-Regression Verification for Module 1 & Module 2**:
    - Confirms `pausetest` (Module 1) and `shmtest` (Module 2) remain 100% functional with zero regressions.

---

## 8. Verification Plan & Test Runner Script

Following `AGENTS.md` guidelines, no ad-hoc tests will be executed. An automated, reproducible test runner script `scripts/run_module03_tests.sh` will be constructed:

```mermaid
flowchart TD
    A["scripts/run_module03_tests.sh"] --> B["1. make clean && make kernel/kernel fs.img"]
    B --> C["2. Boot xv6 in QEMU with Watchdog (150s)"]
    C --> D["3. Execute 'fdinfo' (Module 3 Suite: TC-001 to TC-012)"]
    D --> E["4. Execute 'shmtest' (Module 2 Suite Non-Regression)"]
    E --> F["5. Execute 'pausetest' (Module 1 Suite Non-Regression)"]
    F --> G["6. Archive outputs to logs/module-03/"]
    G --> H["7. Verify all assertions & output PASS/FAIL summary"]
```

### Script Execution & Outputs
- **Runner Script**: `scripts/run_module03_tests.sh`
- **Output Log**: `logs/module-03/verification.log`
- **Timestamped Archive**: `logs/module-03/fdinfo_<timestamp>.log`
- **Success Criteria**:
  - All Module 3 assertions `[TC-001]` to `[TC-012]` print `PASS`.
  - Module 2 (`shmtest`) completes with `=== ALL MODULE 2 TESTS PASSED ===`.
  - Module 1 (`pausetest`) completes with `=== ALL MODULE 1 TESTS PASSED ===`.
  - Overall banner: `>>> OVERALL RESULT: ALL MODULE 3 TESTS PASSED (100% SUCCESS) <<<`.

---

## 9. Planned Code Changes & File Touch Points

1. `kernel/fdinfo.h` *(NEW)*:
   - Data structure `struct fd_info` and type constants `FD_TYPE_*`.
2. `kernel/syscall.h`:
   - `#define SYS_fdinfo 28`
3. `kernel/syscall.c`:
   - `extern uint64 sys_fdinfo(void);`
   - Dispatch table entry `[SYS_fdinfo] sys_fdinfo`.
4. `kernel/sysfile.c`:
   - Implement `sys_fdinfo(void)`.
5. `kernel/defs.h`:
   - Add `int sys_fdinfo(void);` or file inspection helpers if separated.
6. `user/user.h`:
   - `#include "kernel/fdinfo.h"` (or declare `struct fd_info;`)
   - `int fdinfo(int fd, struct fd_info *);`
7. `user/usys.pl`:
   - `entry("fdinfo");`
8. `user/fdinfo.c` *(NEW)*:
   - Comprehensive user test suite covering TC-001 through TC-012.
9. `Makefile`:
   - Add `$U/_fdinfo\` to `UPROGS` (preserving `_pausetest` and `_shmtest`).
10. `scripts/run_module03_tests.sh` *(NEW)*:
    - Automated QEMU test runner with timeout and log archiving.
