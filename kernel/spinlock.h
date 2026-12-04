// Mutual exclusion lock.
struct spinlock {
  uint locked; // Is the lock held?

  // For debugging:
  char *name;      // Name of lock.
  struct cpu *cpu; // The cpu holding the lock.

  /* MODULE 8: Lock Statistics */
  uint64 acq_count;   // Total successful acquisitions
  uint64 spin_iters;  // Contended spin-loop iterations
  uint64 wait_cycles; // Cumulative r_time() cycles spent spinning
  uint64 hold_cycles; // Cumulative r_time() cycles spent holding
  uint64 acq_time;    // r_time() timestamp when acquired
  int reg_id;         // Central lock registry slot index
};
