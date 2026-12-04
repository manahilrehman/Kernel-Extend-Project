#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "proc.h"
#include "syscall.h"
#include "defs.h"

// Fetch the uint64 at addr from the current process.
int
fetchaddr(uint64 addr, uint64 *ip)
{
  struct proc *p = myproc();
  if (addr >= p->sz ||
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    return -1;
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    return -1;
  return 0;
}

// Fetch the nul-terminated string at addr from the current process.
// Returns length of string, not including nul, or -1 for error.
int
fetchstr(uint64 addr, char *buf, int max)
{
  struct proc *p = myproc();
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    return -1;
  return strlen(buf);
}

static uint64
argraw(int n)
{
  struct proc *p = myproc();
  switch (n) {
  case 0:
    return p->trapframe->a0;
  case 1:
    return p->trapframe->a1;
  case 2:
    return p->trapframe->a2;
  case 3:
    return p->trapframe->a3;
  case 4:
    return p->trapframe->a4;
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
  *ip = argraw(n);
}

// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
  *ip = argraw(n);
}

// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
}

// Prototypes for the functions that handle system calls.
extern uint64 sys_fork(void);
extern uint64 sys_exit(void);
extern uint64 sys_wait(void);
extern uint64 sys_pipe(void);
extern uint64 sys_read(void);
extern uint64 sys_kill(void);
extern uint64 sys_exec(void);
extern uint64 sys_fstat(void);
extern uint64 sys_chdir(void);
extern uint64 sys_dup(void);
extern uint64 sys_getpid(void);
extern uint64 sys_sbrk(void);
extern uint64 sys_pause(void);
extern uint64 sys_uptime(void);
extern uint64 sys_open(void);
extern uint64 sys_write(void);
extern uint64 sys_mknod(void);
extern uint64 sys_unlink(void);
extern uint64 sys_link(void);
extern uint64 sys_mkdir(void);
extern uint64 sys_close(void);
extern uint64 sys_sync(void);
/* MODULE 1: Process Pause/Resume */
extern uint64 sys_pause_proc(void);
extern uint64 sys_resume_proc(void);
/* MODULE 2: Shared Memory */
extern uint64 sys_shmget(void);
extern uint64 sys_shmat(void);
extern uint64 sys_shmdt(void);
/* MODULE 3: File Descriptor Info */
extern uint64 sys_fdinfo(void);
/* MODULE 4: Kernel Log Buffer (dmesg) */
extern uint64 sys_klog(void);
/* MODULE 5: User IDs and File Permissions */
extern uint64 sys_setuid(void);
extern uint64 sys_getuid(void);
extern uint64 sys_chmod(void);
/* MODULE 6: Real-Time Clock */
extern uint64 sys_gettime(void);
/* MODULE 7: Virtio Disk Statistics */
extern uint64 sys_diskstat(void);
/* MODULE 8: Lock Statistics */
extern uint64 sys_lockstat(void);
/* MODULE 9: CSR Dump */
extern uint64 sys_csrdump(void);
/* MODULE 10: TLB Flush Counter */
extern uint64 sys_tlbstat(void);

// An array mapping syscall numbers from syscall.h
// to the function that handles the system call.
static uint64 (*syscalls[])(void) = {
  // clang-format off
  [SYS_fork]    = sys_fork,
  [SYS_exit]    = sys_exit,
  [SYS_wait]    = sys_wait,
  [SYS_pipe]    = sys_pipe,
  [SYS_read]    = sys_read,
  [SYS_kill]    = sys_kill,
  [SYS_exec]    = sys_exec,
  [SYS_fstat]   = sys_fstat,
  [SYS_chdir]   = sys_chdir,
  [SYS_dup]     = sys_dup,
  [SYS_getpid]  = sys_getpid,
  [SYS_sbrk]    = sys_sbrk,
  [SYS_pause]   = sys_pause,
  [SYS_uptime]  = sys_uptime,
  [SYS_open]    = sys_open,
  [SYS_write]   = sys_write,
  [SYS_mknod]   = sys_mknod,
  [SYS_unlink]  = sys_unlink,
  [SYS_link]    = sys_link,
  [SYS_mkdir]   = sys_mkdir,
  [SYS_close]   = sys_close,
  [SYS_sync]    = sys_sync,
  [SYS_pause_proc]  = sys_pause_proc,
  [SYS_resume_proc] = sys_resume_proc,
  /* MODULE 2: Shared Memory */
  [SYS_shmget]      = sys_shmget,
  [SYS_shmat]       = sys_shmat,
  [SYS_shmdt]       = sys_shmdt,
  /* MODULE 3: File Descriptor Info */
  [SYS_fdinfo]      = sys_fdinfo,
  /* MODULE 4: Kernel Log Buffer (dmesg) */
  [SYS_klog]        = sys_klog,
  /* MODULE 5: User IDs and File Permissions */
  [SYS_setuid]      = sys_setuid,
  [SYS_getuid]      = sys_getuid,
  [SYS_chmod]       = sys_chmod,
  /* MODULE 6: Real-Time Clock */
  [SYS_gettime]     = sys_gettime,
  /* MODULE 7: Virtio Disk Statistics */
  [SYS_diskstat]    = sys_diskstat,
  /* MODULE 8: Lock Statistics */
  [SYS_lockstat]    = sys_lockstat,
  /* MODULE 9: CSR Dump */
  [SYS_csrdump]     = sys_csrdump,
  /* MODULE 10: TLB Flush Counter */
  [SYS_tlbstat]     = sys_tlbstat,
  // clang-format on
};

void
syscall(void)
{
  int num;
  struct proc *p = myproc();

  num = p->trapframe->a7;
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    p->trapframe->a0 = -1;
  }
}
