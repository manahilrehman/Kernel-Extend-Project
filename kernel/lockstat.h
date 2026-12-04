#ifndef _LOCKSTAT_H_
#define _LOCKSTAT_H_

/* MODULE 8: Lock Statistics */
#define LOCK_NAME_MAX   24
#define LOCK_TYPE_SPIN  0
#define LOCK_TYPE_SLEEP 1
#define MAX_LOCK_STATS  512

struct lock_stat {
  char name[LOCK_NAME_MAX]; // Null-terminated lock name
  int type;                 // LOCK_TYPE_SPIN (0) or LOCK_TYPE_SLEEP (1)
  int held;                 // 1 if held at snapshot time, 0 otherwise
  uint64 acq_count;         // Total acquisition count
  uint64 spin_iters;        // Contention iterations (spin loops or sleep waits)
  uint64 wait_cycles;       // Cumulative r_time() cycles spent waiting
  uint64 hold_cycles;       // Cumulative r_time() cycles spent holding
};

#endif // _LOCKSTAT_H_
