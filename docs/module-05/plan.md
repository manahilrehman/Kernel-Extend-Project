# Module 5: User IDs and File Permissions — Detailed Implementation Plan

## 1. Executive Summary & Objectives

- **Module**: Module 5 — User IDs and File Permissions
- **Subsystem**: Access Control & File System Security
- **Target Kernel**: `xv6-riscv`
- **New System Calls**:
  - `int setuid(int uid)` (Syscall #30)
  - `int getuid(void)` (Syscall #31)
  - `int chmod(const char *path, int mode)` (Syscall #32)
- **Sequential Syscall Numbers**:
  - Assigned numbers `30`, `31`, and `32`, cleanly succeeding Module 1 (`SYS_pause_proc` 23, `SYS_resume_proc` 24), Module 2 (`SYS_shmget` 25, `SYS_shmat` 26, `SYS_shmdt` 27), Module 3 (`SYS_fdinfo` 28), and Module 4 (`SYS_klog` 29).
- **User Verification Utility**: `permtest` (`user/permtest.c`)
- **Automated Verification Script**: `scripts/run_module05_tests.sh`
- **Target Verification Log**: `logs/module-05/verification.log`
- **Difficulty**: Medium
- **Primary Objective**:
  Introduce multi-user access control and discretionary file permission checks into `xv6-riscv`:
  1. Maintain process identity by adding a user ID (`uid`) to `struct proc`, initialized to `0` (root) for `initproc`, inherited across `fork()`, and controlled via `setuid()` and `getuid()`.
  2. Extend on-disk and in-memory inode metadata (`struct dinode` and `struct inode`) with owner `uid` and permission mode `mode` (standard Unix octal bitmask `rwx`), preserving filesystem block alignment.
  3. Implement permission enforcement across `open()`, `read()`, `write()`, and `exec()` calls, guaranteeing that file access and directory mutation adhere to owner vs. world permissions with proper root overrides.
  4. Implement `chmod()` allowing file owners and root to alter permission modes.
  5. Ensure 100% backward compatibility with zero regressions for Modules 1, 2, 3, and 4.

---

## 2. Architecture & Access Control Mechanics

### 2.1 Access Control Model
The access control subsystem models traditional Unix discretionary access control (DAC):
- **User IDs (UID)**:
  - `0`: Superuser / Root. Possesses administrative override privileges.
  - `> 0`: Unprivileged users (e.g., UID `1`, `100`, `200`).
- **Process State**:
  - Every process maintains an integer `uid`.
  - Process 1 (`initproc`) boots with `uid = 0`.
  - Child processes created via `fork()` inherit the parent's `uid`.
  - A process may inspect its identity via `getuid()`.
  - An unprivileged process cannot arbitrarily change its UID to impersonate other users; only root (`uid == 0`) may switch to any valid non-negative UID.
- **File Metadata (Inodes)**:
  - Every file and directory inode records:
    - `uid`: The owner's user ID.
    - `mode`: A 9-bit permission mask partitioned into three 3-bit octal digits:
      - **Owner (User)**: `rwx` (`0700` mask: read `0400`, write `0200`, execute `0100`).
      - **Group**: `rwx` (`0070` mask: reserved/mirrored for standard POSIX octal format).
      - **Others (World)**: `rwx` (`0007` mask: read `0004`, write `0002`, execute `0001`).

```mermaid
flowchart TD
    subgraph Process Context
        P["struct proc<br/>uid: int"]
    end

    subgraph System Calls
        SU["setuid(uid)"]
        GU["getuid()"]
        CHMOD["chmod(path, mode)"]
        OPEN["open(path, flags)"]
        EXEC["exec(path, argv)"]
    end

    subgraph Inode Metadata
        INODE["struct inode (In-Memory)<br/>dinode (On-Disk)<br/>---------------------<br/>uid: short (Owner)<br/>mode: short (rwx mask)"]
    end

    subgraph Security Decision Engine
        CHK{"check_perm(ip, req_mask)"}
        ROOT_CHK{"Is p->uid == 0?"}
        OWNER_CHK{"Is p->uid == ip->uid?"}
        EVAL_OWNER["Evaluate Owner Bits (ip->mode >> 6) & 7"]
        EVAL_OTHER["Evaluate Other Bits ip->mode & 7"]
        EXEC_ROOT_CHK{"Is any x-bit set?<br/>(ip->mode & 0111) != 0"}
    end

    P --> GU
    P --> SU
    P --> CHMOD
    P --> OPEN
    P --> EXEC

    OPEN --> CHK
    EXEC --> CHK
    CHMOD --> OWNER_CHK

    CHK --> ROOT_CHK
    ROOT_CHK -- Yes --> EXEC_ROOT_CHK
    EXEC_ROOT_CHK -- Exec Requested --> ALLOW_DENY_ROOT{"Any x-bit set?"}
    ALLOW_DENY_ROOT -- Yes --> ALLOW[Access Granted (0)]
    ALLOW_DENY_ROOT -- No --> DENY[Access Denied (-1)]
    ROOT_CHK -- Read/Write --> ALLOW

    ROOT_CHK -- No --> OWNER_CHK
    OWNER_CHK -- Yes --> EVAL_OWNER
    OWNER_CHK -- No --> EVAL_OTHER

    EVAL_OWNER --> BIT_TEST{"(bits & req) == req?"}
    EVAL_OTHER --> BIT_TEST
    BIT_TEST -- Yes --> ALLOW
    BIT_TEST -- No --> DENY
```

---

## 3. Data Structure Design & Disk Layout Compatibility

### 3.1 Process State Structure (`kernel/proc.h`)
The `struct proc` is extended with a dedicated `uid` field:

```c
struct proc {
  struct spinlock lock;

  // p->lock must be held when using these:
  enum procstate state;        // Process state
  void *chan;                  // If non-zero, sleeping on chan
  int killed;                  // If non-zero, have been killed
  int paused;                  // If non-zero, process is paused
  int xstate;                  // Exit status to be returned to parent
  int pid;                     // Process ID

  // wait_lock must be held when using this:
  struct proc *parent;         // Parent process

  // private to process (no p->lock needed):
  uint64 kstack;               // Virtual address of kernel stack
  uint64 sz;                   // Size of process memory (bytes)
  pagetable_t pagetable;       // User page table
  struct trapframe *trapframe; // data page for trampoline.S
  struct context context;      // swtch() here to run process
  struct file *ofile[NOFILE];  // Open files
  struct inode *cwd;           // Current directory
  char name[16];               // Process name (debugging)

  /* MODULE 2: Shared Memory */
  struct proc_shm shm[MAX_SHM_PER_PROC];

  /* MODULE 5: User IDs and File Permissions */
  int uid;                     // User ID of process (0 = root)
};
```

### 3.2 On-Disk Inode Structure (`kernel/fs.h` & `mkfs/mkfs.c`)
In standard `xv6-riscv`, `struct dinode` is 64 bytes:
```c
struct dinode {
  short type;              // 2 bytes
  short major;             // 2 bytes
  short minor;             // 2 bytes
  short nlink;             // 2 bytes
  uint size;               // 4 bytes
  uint addrs[NDIRECT + 1]; // 13 * 4 = 52 bytes
}; // Total: 64 bytes
```
In `mkfs/mkfs.c`, line 88 asserts:
```c
assert((BSIZE % sizeof(struct dinode)) == 0);
```
Since block size `BSIZE = 1024`, `sizeof(struct dinode)` must divide 1024 evenly.
If we pad `struct dinode` to **128 bytes**:
- `1024 % 128 == 0` (8 inodes per block `IPB = 8`).
- The assertion in `mkfs.c` passes unconditionally.
- `NDIRECT` remains intact at 12 without shrinking direct block capacity.
- `MAXFILE` and file block resolution algorithms remain 100% unchanged.

```c
// kernel/fs.h: On-disk inode structure (128 bytes)
struct dinode {
  short type;              // File type (2 bytes)
  short major;             // Major device number (2 bytes)
  short minor;             // Minor device number (2 bytes)
  short nlink;             // Number of links to inode (2 bytes)
  uint size;               // Size of file in bytes (4 bytes)
  short uid;               // Owner User ID (2 bytes)
  short mode;              // Permission bitmask rwx (2 bytes)
  uint addrs[NDIRECT + 1]; // Data block addresses (52 bytes)
  char pad[60];            // Padding to enforce exactly 128 bytes
};
```

### 3.3 In-Memory Inode Structure (`kernel/file.h`)
The in-memory `struct inode` is updated to cache the disk fields:

```c
// kernel/file.h: in-memory copy of an inode
struct inode {
  uint dev;              // Device number
  uint inum;             // Inode number
  int ref;               // Reference count
  struct sleeplock lock; // protects everything below here
  int valid;             // inode has been read from disk?

  short type;            // copy of disk inode
  short major;
  short minor;
  short nlink;
  uint size;
  short uid;             // Owner User ID (Module 5)
  short mode;            // Permission bitmask (Module 5)
  uint addrs[NDIRECT + 1];
};
```

### 3.4 Permission Mode Constants (`kernel/stat.h` / `kernel/fcntl.h`)
```c
// Permission Mode Bitmasks
#define S_IRWXU 0700 // Owner read, write, execute
#define S_IRUSR 0400 // Owner read
#define S_IWUSR 0200 // Owner write
#define S_IXUSR 0100 // Owner execute

#define S_IRWXG 0070 // Group read, write, execute
#define S_IRGRP 0040 // Group read
#define S_IWGRP 0020 // Group write
#define S_IXGRP 0010 // Group execute

#define S_IRWXO 0007 // Others read, write, execute
#define S_IROTH 0004 // Others read
#define S_IWOTH 0002 // Others write
#define S_IXOTH 0001 // Others execute

// Internal Access Request Flags
#define PERM_READ  04
#define PERM_WRITE 02
#define PERM_EXEC  01
```

---

## 4. System Call Specifications

### 4.1 `int getuid(void)`
- **Syscall Number**: `SYS_getuid 31`
- **Arguments**: None.
- **Return Value**: Current process `p->uid` (integer $\ge 0$).
- **Semantics**: Reads `myproc()->uid` and returns it. Cannot fail.

### 4.2 `int setuid(int uid)`
- **Syscall Number**: `SYS_setuid 30`
- **Arguments**:
  - `int uid`: Target user ID to assume.
- **Validation Rules**:
  1. If `uid < 0`: return `-1` (invalid UID).
  2. If calling process is root (`p->uid == 0`):
     - Transition permitted to any `uid >= 0`. `p->uid = uid; return 0;`.
  3. If calling process is unprivileged (`p->uid != 0`):
     - If `uid == p->uid`: return `0` (setting own UID succeeds as a no-op).
     - If `uid != p->uid`: return `-1` (Permission Denied).

```mermaid
stateDiagram-v2
    [*] --> Root: userinit() (UID = 0)
    Root --> Root: setuid(0) -> 0
    Root --> NonRoot: setuid(X > 0) -> 0
    NonRoot --> NonRoot: setuid(X) -> 0 (Same UID)
    NonRoot --> [*]: setuid(Y != X) -> -1 (Denied)
    NonRoot --> [*]: setuid(< 0) -> -1 (Invalid)
```

### 4.3 `int chmod(const char *path, int mode)`
- **Syscall Number**: `SYS_chmod 32`
- **Arguments**:
  - `const char *path`: Target file/directory path in user space.
  - `int mode`: New octal permission mode (masked with `0777`).
- **Validation & Execution**:
  1. Fetch `path` via `argstr(0, path, MAXPATH)`. If invalid, return `-1`.
  2. Fetch `mode` via `argint(1, &mode)`.
  3. Start filesystem transaction: `begin_op()`.
  4. Lookup inode: `ip = namei(path)`. If `ip == 0`, call `end_op()` and return `-1`.
  5. Acquire inode lock: `ilock(ip)`.
  6. Authorization Check:
     - If `p->uid != 0` AND `p->uid != ip->uid`:
       - Caller is neither root nor file owner.
       - Unlock inode: `iunlockput(ip)`, `end_op()`, return `-1`.
  7. Update mode: `ip->mode = (mode & 0777);`.
  8. Write inode update to log: `iupdate(ip)`.
  9. Release lock and transaction: `iunlockput(ip)`, `end_op()`.
  10. Return `0`.

---

## 5. Permission Enforcement Matrix & Kernel Hook Integration

### 5.1 Central Permission Evaluator (`kernel/fs.c`)
A unified helper function `check_perm(struct inode *ip, int mask)` is implemented in `kernel/fs.c`. Caller must hold `ip->lock`:

```c
// Caller must hold ip->lock
int
check_perm(struct inode *ip, int mask)
{
  struct proc *p = myproc();
  if (p == 0)
    return 0; // Kernel internal thread access permitted

  // 1. Root (UID 0) Override
  if (p->uid == 0) {
    // If execution is requested, require at least one execute bit on the file
    if (mask & PERM_EXEC) {
      if ((ip->mode & 0111) == 0)
        return -1; // Not executable by anyone
    }
    return 0; // Root has full read/write access
  }

  // 2. Select permission slice
  int effective_bits;
  if (p->uid == ip->uid) {
    // Owner bits: shift bits [8:6] down to [2:0]
    effective_bits = (ip->mode >> 6) & 07;
  } else {
    // World / other bits: bits [2:0]
    effective_bits = ip->mode & 07;
  }

  // 3. Verify all requested permission bits
  if ((effective_bits & mask) == mask)
    return 0; // Permission granted

  return -1; // Permission denied
}
```

### 5.2 Subsystem Integration Points

| Subsystem / Operation | Source File & Function | Permission Requirement | Failure Behavior |
| :--- | :--- | :--- | :--- |
| **File Open (Read)** | `kernel/sysfile.c::sys_open` | `check_perm(ip, PERM_READ)` | `iunlockput(ip); end_op(); return -1;` |
| **File Open (Write)** | `kernel/sysfile.c::sys_open` | `check_perm(ip, PERM_WRITE)` | `iunlockput(ip); end_op(); return -1;` |
| **File Open (Read/Write)** | `kernel/sysfile.c::sys_open` | `check_perm(ip, PERM_READ \| PERM_WRITE)` | `iunlockput(ip); end_op(); return -1;` |
| **File Creation (Parent Dir)** | `kernel/sysfile.c::create` | `check_perm(dp, PERM_WRITE)` | `iunlockput(dp); return 0;` (fails `open`) |
| **File Truncation (`O_TRUNC`)** | `kernel/sysfile.c::create` & `sys_open` | `check_perm(ip, PERM_WRITE)` | Fails open, inode unmodified |
| **Directory Creation (`mkdir`)** | `kernel/sysfile.c::sys_mkdir` | `check_perm(dp, PERM_WRITE)` | `mkdir` returns `-1` |
| **File Deletion (`unlink`)** | `kernel/sysfile.c::sys_unlink` | `check_perm(dp, PERM_WRITE)` | `unlink` returns `-1` |
| **Binary Execution (`exec`)** | `kernel/exec.c::exec` | `check_perm(ip, PERM_EXEC)` | `iunlockput(ip); end_op(); return -1;` |
| **Permission Change (`chmod`)** | `kernel/sysfile.c::sys_chmod` | Caller is Owner or Root | `chmod` returns `-1` |

### 5.3 Default Inode Initialization
- In `mkfs/mkfs.c`:
  - Root directory (`/`) and all pre-populated user programs (`cat`, `sh`, `ls`, etc.) are assigned:
    - `din.uid = xshort(0);`
    - `din.mode = xshort(0777);`
  - This ensures that when the system boots, all users can execute standard shell commands and test utilities without permission failure.
- In `kernel/sysfile.c::create`:
  - When a file or directory is dynamically created at runtime:
    - `ip->uid = p->uid;` (Current process owns the new file).
    - `ip->mode = (type == T_DIR) ? 0755 : 0644;` (Standard default creation permissions).

---

## 6. Locking, Concurrency & Edge Case Defenses

1. **Inode Sleep-Lock Ordering**:
   - `ip->lock` must be acquired via `ilock(ip)` before reading or evaluating `ip->uid` or `ip->mode`.
   - In `sys_chmod`, `ip->mode` is updated and committed to disk via `iupdate(ip)` within a logging transaction (`begin_op()` / `end_op()`), ensuring atomic permission modification resistant to power failure or concurrent access.
2. **Process UID Integrity**:
   - `p->uid` is modified only by the process itself during `setuid()`. Because a process's own syscall runs synchronously on its own thread of execution, no lock contention occurs on `p->uid`.
   - `fork()` copies parent's `p->uid` to child `np->uid` while child is in `UNUSED` state.
3. **Root Execute Constraint**:
   - Root can read and write any file even if `mode == 0000`.
   - However, for `exec()`, root cannot execute a file unless at least one execute bit is set (`(ip->mode & 0111) != 0`). This prevents accidental execution of data files or text documents.
4. **Directory Traversal and Write Protection**:
   - Unlinking or creating files inside a directory requires write permission on that directory (`check_perm(dp, PERM_WRITE)`).
   - A non-owner without write permission on a directory cannot delete files from it, even if they own the file inside.
5. **Memory and Stack Safety**:
   - Following findings from Module 4, `user/permtest.c` will allocate large test buffers in `.bss` as `static char ...` rather than on the 4KB user stack to eliminate stack overflow risk.

---

## 7. Test-Driven Development (TDD) Task Card Mapping

A comprehensive suite of 21 test cases (`TC-001` through `TC-021`) will be specified under `docs/module-05/tdd/`:

| Task Card ID | Test Scenario / Objective | Target System Call(s) |
| :--- | :--- | :--- |
| **TC-001** | Initial process UID is Root (`UID == 0`) | `getuid()` |
| **TC-002** | Root can change process UID to unprivileged user | `setuid(100)`, `getuid()` |
| **TC-003** | Unprivileged process cannot assume another UID | `setuid(0)`, `setuid(200)` |
| **TC-004** | Unprivileged process can call `setuid()` with current UID | `setuid(100)` |
| **TC-005** | Negative UID rejection (`-1`, `-100`) | `setuid(-1)` |
| **TC-006** | Child process inherits UID from parent across `fork()` | `fork()`, `getuid()` |
| **TC-007** | Newly created file is owned by creator's process UID | `open(O_CREATE)`, `stat`/metadata |
| **TC-008** | Owner can read and write file with `0600` permissions | `open(O_RDONLY)`, `open(O_WRONLY)` |
| **TC-009** | Non-owner is denied read and write access on `0600` file | `open()`, `setuid()` |
| **TC-010** | Non-owner read access granted on `0644` file, write denied | `open(O_RDONLY)`, `open(O_WRONLY)` |
| **TC-011** | Owner can modify file permission mode via `chmod()` | `chmod(path, mode)` |
| **TC-012** | Non-owner cannot modify file permissions via `chmod()` | `chmod()` rejection |
| **TC-013** | Root can modify permissions of any file via `chmod()` | `chmod()` override |
| **TC-014** | Root bypasses file read and write restrictions (`0000` mode) | `open()` on mode `0000` |
| **TC-015** | Execute permission enforcement on `exec()` | `exec()`, `chmod()` |
| **TC-016** | Directory write permission required to create and unlink files | `open(O_CREATE)`, `unlink()` |
| **TC-017** | System call dispatch numbers 30, 31, 32 verified | `setuid`, `getuid`, `chmod` |
| **TC-018** | Module 4 (`dmesg`) non-regression verification | `dmesg` binary execution |
| **TC-019** | Module 3 (`fdinfo`) non-regression verification | `fdinfo` binary execution |
| **TC-020** | Module 2 (`shmtest`) non-regression verification | `shmtest` binary execution |
| **TC-021** | Module 1 (`pausetest`) non-regression verification | `pausetest` binary execution |

---

## 8. Automated Test Runner & Verification Plan

### 8.1 Automated Script (`scripts/run_module05_tests.sh`)
Following the proven architecture of `scripts/run_module04_tests.sh`:
1. Clean build: `make clean && make -j kernel/kernel fs.img`.
2. Launch QEMU with a watchdog timeout.
3. Automated test driver invokes:
   - `permtest` (Module 5 verification).
   - `dmesg` (Module 4 non-regression).
   - `fdinfo` (Module 3 non-regression).
   - `shmtest` (Module 2 non-regression).
   - `pausetest` (Module 1 non-regression).
4. Full console capture redirected to `logs/module-05/verification.log` and timestamped archive `logs/module-05/permtest_<timestamp>.log`.
5. Assertion parser verifies `[TC-001]` through `[TC-021]`.
6. Exits with code `0` on 100% pass rate.

---

## 9. Backward Compatibility & Non-Regression Strategy

- **Zero Breaking Changes to Existing Syscalls**:
  - Module 1 (`pause_proc` #23, `resume_proc` #24), Module 2 (`shmget` #25, `shmat` #26, `shmdt` #27), Module 3 (`fdinfo` #28), and Module 4 (`klog` #29) retain identical numbers and signatures.
- **Default System Permissions**:
  - `mkfs` sets `0777` on all user binaries. Boot scripts and existing user programs run without friction.
- **Root Context by Default**:
  - All existing programs boot as root (`uid = 0`) unless explicitly invoking `setuid()`, preserving full compatibility with standard xv6 behaviors.

---

## 10. Implementation Sequence Checklist

```mermaid
flowchart LR
    S1[1. Create docs/module-05/plan.md] --> S2[2. Create TDD Task Cards<br/>TC-001 to TC-021]
    S2 --> S3[3. Update Inode Data Structures<br/>fs.h, file.h, mkfs.c]
    S3 --> S4[4. Implement Syscalls<br/>getuid, setuid, chmod]
    S4 --> S5[5. Implement Permission Checks<br/>check_perm in open, create, exec]
    S5 --> S6[6. Implement user/permtest.c<br/>& run_module05_tests.sh]
    S6 --> S7[7. Verify 100% Pass<br/>Logs in logs/module-05/]
```