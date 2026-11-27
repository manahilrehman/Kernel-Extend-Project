# Module 1: Process Pause/Resume — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 1 — Process Pause/Resume
- **Subsystem**: Process Management & States
- **Target Kernel**: `xv6-riscv`
- **New System Calls**: `pause_proc(int pid)`, `resume_proc(int pid)`
- **User Verification Utility**: `pausetest`
- **Primary Objective**: Introduce a first-class execution control mechanism into the xv6 kernel by adding a dedicated `PAUSED` state to the Process Control Block (PCB). This allows user processes to suspend execution of target processes (or self) and resume them later without termination or state destruction, preserving all register contexts, memory mappings, open file descriptors, and scheduling metadata.

---

## 2. Architectural Analysis & xv6 Subsystem Reference

In standard `xv6-riscv`, processes cycle through six discrete states defined in `kernel/proc.h`:
```c
enum procstate { UNUSED, USED, SLEEPING, RUNNABLE, RUNNING, ZOMBIE };
```

### The Process State Machine with `PAUSED`
Module 1 extends this enumeration to include `PAUSED`. A process in the `PAUSED` state remains in memory, retains its allocated physical pages, kernel stack, and trapframe, but is completely bypassed by the CPU scheduling loop (`scheduler()`).

```mermaid
stateDiagram-v2
    [*] --> UNUSED
    UNUSED --> USED : allocproc()
    USED --> RUNNABLE : fork()
    
    RUNNABLE --> RUNNING : scheduler() selects process
    RUNNING --> RUNNABLE : yield() / timer interrupt
    
    RUNNING --> SLEEPING : sleep()
    SLEEPING --> RUNNABLE : wakeup()
    
    RUNNABLE --> PAUSED : pause_proc(pid)
    RUNNING --> PAUSED : pause_proc(self / remote)
    PAUSED --> RUNNABLE : resume_proc(pid)
    PAUSED --> RUNNABLE : kill(pid) [handles exit]
    
    RUNNING --> ZOMBIE : exit()
    ZOMBIE --> UNUSED : wait() frees proc
```

### Lock Hierarchy & Concurrency Invariants
- In xv6, `p->lock` guards process state transitions (`p->state`), sleep channels (`p->chan`), and kill signals (`p->killed`).
- To inspect or mutate any process state, `p->lock` must be acquired first.
- When searching the global `proc[NPROC]` table for a given `pid`, the caller acquires `p->lock` per entry and releases it before inspecting the next, preventing deadlock and long-held spinlocks.
- When a process pauses itself (`pid == myproc()->pid`), `p->state = PAUSED` is set while holding `p->lock`, followed immediately by a call to `sched()`. When another process resumes it (`p->state = RUNNABLE`), the scheduler eventually context-switches back to it, returning cleanly to user space.

---

## 3. Component-by-Component Implementation Plan

### Component 1: Kernel Process Header (`kernel/proc.h`)
- **Location**: `kernel/proc.h`
- **Modification**:
  - Add `PAUSED` to `enum procstate`:
    ```c
    enum procstate { UNUSED, USED, SLEEPING, RUNNABLE, RUNNING, ZOMBIE, PAUSED };
    ```
- **Rationale**: Enables compiler-level type safety and allows state checks in kernel routines.

---

### Component 2: Core Kernel Process Routines (`kernel/proc.c` & `kernel/defs.h`)
- **Location**: `kernel/proc.c`, declarations in `kernel/defs.h`
- **Implementations**:
  1. `int kpause_proc(int pid)`:
     - Rejects invalid PIDs: `pid <= 0` and `pid == 1` (initproc cannot be paused to prevent system freeze).
     - Loops through `proc[NPROC]`:
       - Acquires `p->lock`.
       - Matches `p->pid == pid`.
       - If found:
         - Verifies valid source state: `p->state == RUNNABLE` or `p->state == RUNNING`.
         - If process is already `PAUSED`, `SLEEPING`, `ZOMBIE`, or `UNUSED`, release lock and return `-1`.
         - If `p == myproc()` (self-pause):
           - Sets `p->state = PAUSED`.
           - Calls `sched()`.
           - Upon resumption, releases `p->lock` and returns `0`.
         - If `p != myproc()`:
           - Sets `p->state = PAUSED`.
           - Releases `p->lock` and returns `0`.
       - Releases `p->lock` if not matching.
     - Returns `-1` if process with `pid` is not found.
  2. `int kresume_proc(int pid)`:
     - Rejects invalid PIDs: `pid <= 0`.
     - Loops through `proc[NPROC]`:
       - Acquires `p->lock`.
       - Matches `p->pid == pid`.
       - If found:
         - Checks if `p->state == PAUSED`. If not, releases `p->lock` and returns `-1`.
         - Transitions `p->state = RUNNABLE`.
         - Releases `p->lock` and returns `0`.
       - Releases `p->lock` if not matching.
     - Returns `-1` if process with `pid` is not found.
  3. Update `kkill(int pid)` in `kernel/proc.c`:
     - If a target process is `PAUSED`, set `p->killed = 1` and wake it up to `p->state = RUNNABLE`.
     - Rationale: Without this change, a paused process that receives a kill signal would remain trapped in `PAUSED` and never schedule to reach `exit()` in `usertrap()`.
  4. Guard `yield()` in `kernel/proc.c`:
     - Ensure `yield()` does not inadvertently overwrite `p->state = PAUSED` with `RUNNABLE` if a pause request was committed.

```mermaid
flowchart TD
    StartPause([User invokes pause_proc pid]) --> CheckPid{pid <= 1 ?}
    CheckPid -- Yes --> ErrRet1[Return -1 Error]
    CheckPid -- No --> LoopProcs[Scan proc table with p->lock]
    
    LoopProcs --> Found{Match pid & active?}
    Found -- No --> ErrRet2[Return -1 Not Found]
    Found -- Yes --> CheckState{p->state in RUNNING, RUNNABLE?}
    
    CheckState -- No --> ReleaseErr[Release lock & Return -1]
    CheckState -- Yes --> CheckSelf{p == myproc?}
    
    CheckSelf -- Yes: Self Pause --> SetSelfPaused[p->state = PAUSED]
    SetSelfPaused --> CallSched[Invoke sched: Context Switch to Scheduler]
    CallSched --> WokenUp[Resumed Later: Release lock & Return 0]
    
    CheckSelf -- No: Remote Pause --> SetPaused[p->state = PAUSED]
    SetPaused --> ReleaseOk[Release lock & Return 0]
```

```mermaid
flowchart TD
    StartResume([User invokes resume_proc pid]) --> CheckPidR{pid <= 0 ?}
    CheckPidR -- Yes --> ErrResume1[Return -1 Error]
    CheckPidR -- No --> LoopProcsR[Scan proc table with p->lock]
    
    LoopProcsR --> FoundR{Match pid & active?}
    FoundR -- No --> ErrResume2[Return -1 Not Found]
    FoundR -- Yes --> CheckPaused{p->state == PAUSED?}
    
    CheckPaused -- No --> RelErrResume[Release lock & Return -1]
    CheckPaused -- Yes --> SetRunnable[p->state = RUNNABLE]
    SetRunnable --> RelOkResume[Release lock & Return 0]
```

---

### Component 3: System Call Routing & Dispatch
- **Files Modified**:
  - `kernel/syscall.h`:
    - Define `#define SYS_pause_proc 23`
    - Define `#define SYS_resume_proc 24`
  - `kernel/syscall.c`:
    - Declare extern function prototypes: `extern uint64 sys_pause_proc(void);` and `extern uint64 sys_resume_proc(void);`
    - Register them in `syscalls[]` dispatch table.
  - `kernel/sysproc.c`:
    - Implement argument extraction wrappers:
      ```c
      uint64 sys_pause_proc(void) {
        int pid;
        argint(0, &pid);
        return kpause_proc(pid);
      }
      uint64 sys_resume_proc(void) {
        int pid;
        argint(0, &pid);
        return kresume_proc(pid);
      }
      ```

---

### Component 4: User Space System Call Interface
- **Files Modified**:
  - `user/user.h`:
    - Add user prototypes:
      ```c
      int pause_proc(int pid);
      int resume_proc(int pid);
      ```
  - `user/usys.pl`:
    - Add entry points generating RISC-V assembly stubs for `ecall`:
      ```perl
      entry("pause_proc");
      entry("resume_proc");
      ```

---

### Component 5: Build System Updates (`Makefile`)
- **File**: `Makefile`
- **Modifications**:
  - Add `$U/_pausetest` to the `UPROGS` list to ensure the test binary is automatically compiled and packaged into the xv6 `fs.img` disk image.

---

### Component 6: Test Suite Program (`user/pausetest.c`)
- **Location**: `user/pausetest.c`
- **Structure**: Comprehensive test suite covering all operational and boundary conditions:
  1. `test_basic_pause_resume()`:
     - Parent forks a child worker that continuously increments a counter in a shared pipe or loop.
     - Parent records counter, pauses child with `pause_proc(child_pid)`.
     - Parent sleeps/spins and verifies counter remains constant while paused.
     - Parent calls `resume_proc(child_pid)`, verifies counter continues advancing, then terminates child.
  2. `test_self_pause()`:
     - Child process executes `pause_proc(getpid())`.
     - Parent verifies child stopped, waits 10 ticks, then calls `resume_proc(child_pid)`.
     - Child prints resume confirmation and exits normally with status 0.
  3. `test_invalid_pids()`:
     - Verify `pause_proc(-1)`, `pause_proc(0)`, `pause_proc(9999)` all return `-1`.
     - Verify `pause_proc(1)` (initproc) is protected and returns `-1`.
     - Verify `resume_proc(-1)`, `resume_proc(0)`, `resume_proc(9999)` all return `-1`.
  4. `test_invalid_state_transitions()`:
     - Double pause: Pause an already paused process -> returns `-1`.
     - Premature resume: Resume a process that is `RUNNABLE` or `SLEEPING` -> returns `-1`.
     - Zombie resume: Resume a process that has already exited -> returns `-1`.
  5. `test_kill_paused_proc()`:
     - Fork child, pause it, then call `kill(child_pid)`.
     - Verify child wakes up, exits cleanly, and parent `wait()` succeeds without hanging.

---

### Component 7: Test Automation & Logging Script (`scripts/run_module01_tests.sh`)
- **Location**: `scripts/run_module01_tests.sh`
- **Mandate Compliance**: Fulfills the `AGENTS.md` requirement that no test is run via ad-hoc terminal commands.
- **Workflow**:
  1. Prepares log directory `logs/module-01/`.
  2. Compiles kernel and file system (`make -j qemu-nox` / `make fs.img`).
  3. Boots QEMU with timeout watchdog (e.g. 30s) and feeds `pausetest` command to stdin.
  4. Captures serial output to `logs/module-01/pausetest_<timestamp>.log`.
  5. Parses output for `TEST PASSED` and checks assertion summary.
  6. Returns exit code 0 on all tests passing, non-zero on failure.

---

### Component 8: Test-Driven Development (TDD) Test Cases
Each test case will be documented in its own dedicated markdown file under `docs/module-01/tests/`:

| Test Case ID | File | Test Description |
|---|---|---|
| **TC-001** | `docs/module-01/tests/TC-001.md` | Verification of basic Pause and Resume on child worker process |
| **TC-002** | `docs/module-01/tests/TC-002.md` | Self-pause by executing process and external resume by parent |
| **TC-003** | `docs/module-01/tests/TC-003.md` | PID validation and protection of system processes (PID <= 1, non-existent) |
| **TC-004** | `docs/module-01/tests/TC-004.md` | Validation of state transitions (rejecting double pause, unpaused resume) |
| **TC-005** | `docs/module-01/tests/TC-005.md` | Termination of paused process via `kill()` without deadlock or hang |

---

## 4. Sequence Diagram: Process Execution & Lock Coordination

```mermaid
sequenceDiagram
    autonumber
    participant Parent as Parent (User Space)
    participant Kernel as xv6 Kernel
    participant Child as Child Process
    participant Sched as xv6 Scheduler

    Parent->>Kernel: pause_proc(child_pid)
    Kernel->>Kernel: acquire(&child->lock)
    Kernel->>Kernel: Verify child->state == RUNNABLE / RUNNING
    Kernel->>Kernel: child->state = PAUSED
    Kernel->>Kernel: release(&child->lock)
    Kernel-->>Parent: return 0 (Success)
    
    Note over Child,Sched: Sched ignores Child because state == PAUSED
    
    Parent->>Kernel: resume_proc(child_pid)
    Kernel->>Kernel: acquire(&child->lock)
    Kernel->>Kernel: Verify child->state == PAUSED
    Kernel->>Kernel: child->state = RUNNABLE
    Kernel->>Kernel: release(&child->lock)
    Kernel-->>Parent: return 0 (Success)
    
    Sched->>Kernel: Finds child in RUNNABLE state
    Sched->>Child: Context switch via swtch() to Child
    Child-->>Child: Resumes execution
```

---

## 5. Implementation Roadmap & Milestones

1. **Phase 1: Test Specification & Documentation**:
   - Create `docs/module-01/tests/TC-001.md` through `TC-005.md`.
2. **Phase 2: Test Suite & Script Preparation**:
   - Write `user/pausetest.c` with assertions corresponding to TC-001 through TC-005.
   - Write `scripts/run_module01_tests.sh` to execute and log test runs.
3. **Phase 3: Kernel Implementation**:
   - Update `kernel/proc.h`, `kernel/proc.c`, `kernel/defs.h`.
   - Update `kernel/syscall.h`, `kernel/syscall.c`, `kernel/sysproc.c`.
   - Update `user/user.h`, `user/usys.pl`, `Makefile`.
4. **Phase 4: Automated Verification & Audit**:
   - Execute `scripts/run_module01_tests.sh`.
   - Confirm log creation in `logs/module-01/`.
   - Verify 100% pass rate across TC-001 through TC-005.
