#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "rtc.h"
#include "diskstat.h"
#include "lockstat.h"
#include "csrdump.h"
#include "tlbstat.h"
#include "klog.h"
#include "vm.h"

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  kexit(n);
  return 0; // not reached
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return kfork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return kwait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
  argint(1, &t);
  addr = myproc()->sz;

  if (t == SBRK_EAGER || n < 0) {
    if (growproc(n) < 0) {
      return -1;
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
      return -1;
    if (addr + n > TRAPFRAME)
      return -1;
    myproc()->sz += n;
  }
  return addr;
}

uint64
sys_pause(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  if (n < 0)
    n = 0;
  acquire(&tickslock);
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    release(&tickslock);
    sleep();
    acquire(&tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kkill(pid);
}

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

/* MODULE 1: Process Pause/Resume */
uint64
sys_pause_proc(void)
{
  int pid;
  argint(0, &pid);
  return kpause_proc(pid);
}

uint64
sys_resume_proc(void)
{
  int pid;
  argint(0, &pid);
  return kresume_proc(pid);
}

/* MODULE 2: Shared Memory */
uint64
sys_shmget(void)
{
  int key, size;
  argint(0, &key);
  argint(1, &size);
  return kshmget(key, size);
}

uint64
sys_shmat(void)
{
  int shmid;
  argint(0, &shmid);
  return kshmat(shmid);
}

uint64
sys_shmdt(void)
{
  uint64 addr;
  argaddr(0, &addr);
  return kshmdt(addr);
}

/* MODULE 4: Kernel Log Buffer (dmesg) */
uint64
sys_klog(void)
{
  uint64 ubuf;
  int size;

  argaddr(0, &ubuf);
  argint(1, &size);

  return klog_to_user(ubuf, size);
}

/* MODULE 5: User IDs and File Permissions */
uint64
sys_getuid(void)
{
  return myproc()->uid;
}

uint64
sys_setuid(void)
{
  int uid;
  argint(0, &uid);

  if (uid < 0)
    return -1;

  struct proc *p = myproc();

  // Root (UID 0) can change to any valid non-negative UID
  if (p->uid == 0) {
    p->uid = uid;
    return 0;
  }

  // Non-root can only set to current UID (no-op success)
  if (p->uid == uid)
    return 0;

  // Non-root denied assuming another UID
  return -1;
}

/* MODULE 6: Real-Time Clock */
uint64
sys_gettime(void)
{
  uint64 uaddr;
  struct rtc_time kt;

  argaddr(0, &uaddr);

  // Validate user-space pointer bounds against NULL, MAXVA, and wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct rtc_time))
    return -1;

  if (rtc_get_time(&kt) < 0)
    return -1;

  if (either_copyout(1, uaddr, &kt, sizeof(kt)) < 0)
    return -1;

  return 0;
}

/* MODULE 7: Virtio Disk Statistics */
uint64
sys_diskstat(void)
{
  uint64 uaddr;
  struct disk_stats kst;

  argaddr(0, &uaddr);

  // Validate user-space pointer bounds against NULL, MAXVA, and uint64 wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct disk_stats))
    return -1;

  if (virtio_disk_stats(&kst) < 0)
    return -1;

  if (either_copyout(1, uaddr, &kst, sizeof(kst)) < 0)
    return -1;

  return 0;
}

/* MODULE 8: Lock Statistics */
uint64
sys_lockstat(void)
{
  uint64 uaddr;
  int max;

  argaddr(0, &uaddr);
  argint(1, &max);

  if (uaddr == 0 || max <= 0 || uaddr >= MAXVA)
    return -1;

  return lockstat_to_user(uaddr, max);
}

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

  read_supervisor_csrs(&kcsr);

  if (either_copyout(1, uaddr, &kcsr, sizeof(kcsr)) < 0)
    return -1;

  return 0;
}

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

  tlbstat_snapshot(&kst);

  if (either_copyout(1, uaddr, &kst, sizeof(kst)) < 0)
    return -1;

  return 0;
}
