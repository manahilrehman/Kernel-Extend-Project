/* MODULE 8: Lock Statistics */
#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "sleeplock.h"
#include "proc.h"
#include "defs.h"
#include "lockstat.h"

struct lock_reg_entry {
  int active;
  int type;
  void *ptr;
};

static struct lock_reg_entry lock_registry[MAX_LOCK_STATS];
static volatile uint reg_flag = 0;

static struct sleeplock snap_lock;
static struct lock_stat snap_buf[MAX_LOCK_STATS];

static inline void
reg_acquire(void)
{
  push_off();
  while (__atomic_exchange_n(&reg_flag, 1, __ATOMIC_ACQUIRE) != 0)
    ;
}

static inline void
reg_release(void)
{
  __atomic_store_n(&reg_flag, 0, __ATOMIC_RELEASE);
  pop_off();
}

static int
lockstat_register_common(void *ptr, int type)
{
  int slot = -1;

  reg_acquire();

  // Reuse existing slot if this lock address is already registered with same type.
  for (int i = 0; i < MAX_LOCK_STATS; i++) {
    if (lock_registry[i].active && lock_registry[i].ptr == ptr &&
        lock_registry[i].type == type) {
      slot = i;
      goto done;
    }
  }

  for (int i = 0; i < MAX_LOCK_STATS; i++) {
    if (!lock_registry[i].active) {
      lock_registry[i].active = 1;
      lock_registry[i].type = type;
      lock_registry[i].ptr = ptr;
      slot = i;
      break;
    }
  }

done:
  reg_release();
  return slot;
}

void
lockstat_register_spin(struct spinlock *lk)
{
  lk->reg_id = lockstat_register_common((void *)lk, LOCK_TYPE_SPIN);
}

void
lockstat_register_sleep(struct sleeplock *lk)
{
  lk->reg_id = lockstat_register_common((void *)lk, LOCK_TYPE_SLEEP);
}

void
lockstat_unregister(void *ptr, int type, int reg_id)
{
  reg_acquire();
  if (reg_id >= 0 && reg_id < MAX_LOCK_STATS &&
      lock_registry[reg_id].active &&
      lock_registry[reg_id].ptr == ptr &&
      lock_registry[reg_id].type == type) {
    lock_registry[reg_id].active = 0;
    lock_registry[reg_id].ptr = 0;
  } else {
    for (int i = 0; i < MAX_LOCK_STATS; i++) {
      if (lock_registry[i].active && lock_registry[i].ptr == ptr &&
          lock_registry[i].type == type) {
        lock_registry[i].active = 0;
        lock_registry[i].ptr = 0;
        break;
      }
    }
  }
  reg_release();
}

void
lockstat_init(void)
{
  initsleeplock(&snap_lock, "lockstat_snap");
}

int
lockstat_to_user(uint64 uaddr, int max)
{
  if (uaddr == 0 || max <= 0 || uaddr >= MAXVA)
    return -1;

  int req = (max > MAX_LOCK_STATS) ? MAX_LOCK_STATS : max;

  acquiresleep(&snap_lock);

  int count = 0;
  reg_acquire();
  for (int i = 0; i < MAX_LOCK_STATS && count < req; i++) {
    if (!lock_registry[i].active || lock_registry[i].ptr == 0)
      continue;

    struct lock_stat *dst = &snap_buf[count];
    if (lock_registry[i].type == LOCK_TYPE_SPIN) {
      struct spinlock *s = (struct spinlock *)lock_registry[i].ptr;
      safestrcpy(dst->name, s->name ? s->name : "unknown", LOCK_NAME_MAX);
      dst->type = LOCK_TYPE_SPIN;
      dst->held = __atomic_load_n(&s->locked, __ATOMIC_RELAXED) ? 1 : 0;
      dst->acq_count = __atomic_load_n(&s->acq_count, __ATOMIC_RELAXED);
      dst->spin_iters = __atomic_load_n(&s->spin_iters, __ATOMIC_RELAXED);
      dst->wait_cycles = __atomic_load_n(&s->wait_cycles, __ATOMIC_RELAXED);
      dst->hold_cycles = __atomic_load_n(&s->hold_cycles, __ATOMIC_RELAXED);
    } else {
      struct sleeplock *sl = (struct sleeplock *)lock_registry[i].ptr;
      safestrcpy(dst->name, sl->name ? sl->name : "unknown", LOCK_NAME_MAX);
      dst->type = LOCK_TYPE_SLEEP;
      dst->held = __atomic_load_n(&sl->locked, __ATOMIC_RELAXED) ? 1 : 0;
      dst->acq_count = __atomic_load_n(&sl->acq_count, __ATOMIC_RELAXED);
      dst->spin_iters = __atomic_load_n(&sl->contention_count, __ATOMIC_RELAXED);
      dst->wait_cycles = __atomic_load_n(&sl->wait_cycles, __ATOMIC_RELAXED);
      dst->hold_cycles = __atomic_load_n(&sl->hold_cycles, __ATOMIC_RELAXED);
    }
    count++;
  }
  reg_release();

  if (count > 0) {
    uint64 bytes = (uint64)count * sizeof(struct lock_stat);
    if (uaddr > MAXVA - bytes) {
      releasesleep(&snap_lock);
      return -1;
    }
    if (either_copyout(1, uaddr, snap_buf, bytes) < 0) {
      releasesleep(&snap_lock);
      return -1;
    }
  }

  releasesleep(&snap_lock);
  return count;
}
