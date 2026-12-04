// Sleeping locks

#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
  initlock(&lk->lk, "sleep lock");
  lk->name = name;
  lk->locked = 0;
  lk->pid = 0;
  /* MODULE 8: Lock Statistics */
  lk->acq_count = 0;
  lk->contention_count = 0;
  lk->wait_cycles = 0;
  lk->hold_cycles = 0;
  lk->acq_time = 0;
  lk->reg_id = -1;
  lockstat_register_sleep(lk);
}

void
acquiresleep(struct sleeplock *lk)
{
  uint64 t_start = r_time();
  uint64 sleep_waits = 0;

  acquire(&lk->lk);
  while (lk->locked) {
    sleep_waits++;
    sleep_prepare(lk);
    release(&lk->lk);
    sleep();
    acquire(&lk->lk);
  }
  uint64 t_acq = r_time();
  lk->locked = 1;
  lk->pid = myproc()->pid;
  /* MODULE 8: Lock Statistics */
  lk->acq_time = t_acq;
  __atomic_fetch_add(&lk->acq_count, 1, __ATOMIC_RELAXED);
  if (sleep_waits > 0) {
    __atomic_fetch_add(&lk->contention_count, sleep_waits, __ATOMIC_RELAXED);
    __atomic_fetch_add(&lk->wait_cycles, t_acq - t_start, __ATOMIC_RELAXED);
  }
  release(&lk->lk);
}

void
releasesleep(struct sleeplock *lk)
{
  acquire(&lk->lk);
  /* MODULE 8: Lock Statistics */
  uint64 held = r_time() - lk->acq_time;
  __atomic_fetch_add(&lk->hold_cycles, held, __ATOMIC_RELAXED);
  lk->locked = 0;
  lk->pid = 0;
  wakeup(lk);
  release(&lk->lk);
}

int
holdingsleep(struct sleeplock *lk)
{
  int r;

  acquire(&lk->lk);
  r = lk->locked && (lk->pid == myproc()->pid);
  release(&lk->lk);
  return r;
}
