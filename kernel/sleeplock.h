// Long-term locks for processes
struct sleeplock {
  uint locked;        // Is the lock held?
  struct spinlock lk; // spinlock protecting this sleep lock

  // For debugging:
  char *name; // Name of lock.
  int pid;    // Process holding lock

  /* MODULE 8: Lock Statistics */
  uint64 acq_count;        // Total acquisitions
  uint64 contention_count; // Contended sleep-wait yields
  uint64 wait_cycles;      // Cumulative r_time() cycles spent waiting
  uint64 hold_cycles;      // Cumulative r_time() cycles spent holding
  uint64 acq_time;         // r_time() timestamp when acquired
  int reg_id;              // Central lock registry slot index
};
