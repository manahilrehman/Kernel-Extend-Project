#ifndef _SHM_H_
#define _SHM_H_

#define NSHM              16      // Maximum active shared memory segments system-wide
#define MAX_SHM_PER_PROC  4       // Maximum attached shared segments per process
#define SHM_MAX_SIZE      PGSIZE  // Maximum size per segment (1 page = 4096 bytes)

// Place shared memory in user space below TRAPFRAME with guard padding
#define SHM_BASE          (TRAPFRAME - (MAX_SHM_PER_PROC + 2) * PGSIZE)

// Global Shared Memory Segment
struct shm_segment {
  int valid;            // 1 if active, 0 if free
  int key;              // User-provided identifier (> 0)
  int shmid;            // Segment ID (0 to NSHM-1)
  uint64 size;          // Segment size in bytes (PGSIZE)
  void *frame;          // Physical memory page allocated via kalloc()
  int refcount;         // Number of currently attached processes
};

// Process-specific attachment descriptor
struct proc_shm {
  int shmid;            // Attached shmid (-1 if slot is unused)
  uint64 va;            // User virtual address where segment is mapped
};

#endif // _SHM_H_
