# AGENTS.md — Kernel Extension Project Guidelines & Agent Rules

This document establishes mandatory operational protocols, development standards, and verification guidelines for any AI agent or contributor working on the **Kernel-Extend-Project** (Operating System / Computer Architecture Kernel Extension based on `xv6-riscv`).

---

## 1. Golden Rules & Constraints

1. **Strict Modular Isolation**:
   - Work **ONLY** on the assigned module (e.g., Module 1).
   - **Never** modify, implement, or alter code or specifications for other modules (Modules 2 through 10) until explicitly directed.
   - Keep all module-specific documentation, test cases, and test scripts isolated within their respective module directories (e.g., `docs/module-01/`).

2. **No Ad-Hoc Test Execution**:
   - **Never** run tests using ad-hoc, manual, or one-off terminal commands without persistent logging.
   - **Always** write a repeatable, automated bash script (`.sh`) to execute builds, QEMU boot sequences, and test suites.
   - **Always** capture and save full test execution output and console/serial logs to the `logs/` directory (e.g., `logs/module-01/run_<timestamp>.log`).

3. **Strict Test-Driven Development (TDD)**:
   - Every feature, system call, and edge case must be designed test-first.
   - **Every single test case must reside in its own separate markdown file** following the strict naming convention:
     - `TC-001.md`, `TC-002.md`, `TC-003.md`, etc.
   - Test cases must be written and approved before implementation begins.
   - Test case files must be located under the corresponding module's test documentation directory: `docs/module-XX/tests/TC-XXX.md`.

4. **Visual Architecture & Flow Diagrams**:
   - All module specifications, state transitions, synchronization locks, and control flows must be accompanied by clear, readable **Mermaid diagrams** (state diagrams, sequence diagrams, or flowcharts).

---

## 2. Test-Driven Development (TDD) Workflow

Every module development cycle must strictly follow the four phases:

```mermaid
flowchart LR
    A[1. Define Test Cases<br/>TC-001.md, TC-002.md...] --> B[2. Implement User Test Suite<br/>e.g., pausetest.c & test.sh]
    B --> C[3. Run Test & Verify Failure<br/>Logs to logs/module-XX/]
    C --> D[4. Implement Kernel Changes<br/>xv6-riscv kernel code]
    D --> E[5. Run Test Suite via Script<br/>Verify Pass in logs/]
```

### Test Case File Specification (`TC-XXX.md`)
Each test case file must follow this standardized template:
- **Test ID & Title**: E.g., `TC-001: Pause Active Runnable Child Process`
- **Module**: E.g., `Module 1 - Process Pause/Resume`
- **Target Syscall(s)**: `pause_proc(int pid)`, `resume_proc(int pid)`
- **Objective & Scenario**: Plain-English description of what is being tested.
- **Prerequisites & Setup**: Initial process states, child process spawning, etc.
- **Step-by-Step Test Execution**: Exact sequence of operations.
- **Expected Results & Assertions**: Expected return values, process states, and behavioral assertions.
- **Failure Conditions**: Conditions indicating regression or failure.
- **Traceability**: Which user-space test function/binary executes this test case.

---

## 3. Test Execution & Logging Standards

### Automated Test Runner Scripts
- Test scripts must be located in scripts/ or the module directory (e.g., `scripts/run_module01_tests.sh`).
- Scripts must:
  1. Build the kernel and user space tools (`make clean` / `make -j` or specific target).
  2. Launch QEMU with timeout protection.
  3. Send test commands to the xv6 shell.
  4. Tee/redirect stdout and stderr to `logs/module-XX/<test_run_name>_<timestamp>.log`.
  5. Check exit codes / output strings and report a clean PASS/FAIL summary.

### Directory Structure for Logs
```text
logs/
└── module-01/
    ├── run_20261123_220000.log
    └── test_summary.log
```

---

## 4. xv6-riscv Kernel Extension Coding Standards

1. **Concurrency and Locking**:
   - Always respect the xv6 lock ordering: `p->lock` must be acquired before inspecting or mutating `p->state`, `p->chan`, or other protected fields.
   - Always avoid deadlocks: never acquire locks in inconsistent orders. Release locks before invoking scheduler yield (`sched()`) when following standard xv6 invariants.
2. **User/Kernel Isolation**:
   - Never directly dereference user-space pointers inside the kernel.
   - Use `argint`, `argaddr`, `argstr`, `copyin`, and `copyout` for all system call arguments and data transfer.
3. **Clean Code & Non-Invasive Changes**:
   - Keep modifications well-commented and delimited with module tags (e.g., `/* MODULE 1: Process Pause/Resume */`).
   - Do not alter core xv6 behavior for existing system calls unless specifically required by the module specification.
