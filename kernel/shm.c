#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "defs.h"
#include "proc.h"
#include "shm.h"

/* MODULE 2: Shared Memory Implementation */

struct shm_table {
  struct spinlock lock;
  struct shm_segment segments[NSHM];
} shmtab;

void
shminit(void)
{
  initlock(&shmtab.lock, "shmtab");
  for (int i = 0; i < NSHM; i++) {
    shmtab.segments[i].valid = 0;
    shmtab.segments[i].key = 0;
    shmtab.segments[i].shmid = i;
    shmtab.segments[i].size = 0;
    shmtab.segments[i].frame = 0;
    shmtab.segments[i].refcount = 0;
  }
}

int
kshmget(int key, int size)
{
  if (key <= 0 || size <= 0 || size > SHM_MAX_SIZE)
    return -1;

  acquire(&shmtab.lock);

  // Check if segment with key already exists
  for (int i = 0; i < NSHM; i++) {
    if (shmtab.segments[i].valid && shmtab.segments[i].key == key) {
      if (size <= shmtab.segments[i].size) {
        int id = shmtab.segments[i].shmid;
        release(&shmtab.lock);
        return id;
      } else {
        release(&shmtab.lock);
        return -1; // Requested size exceeds existing segment size
      }
    }
  }

  // Find a free slot
  int free_idx = -1;
  for (int i = 0; i < NSHM; i++) {
    if (!shmtab.segments[i].valid) {
      free_idx = i;
      break;
    }
  }

  if (free_idx == -1) {
    release(&shmtab.lock);
    return -1; // Shared memory table full
  }

  // Allocate a physical page frame
  void *frame = kalloc();
  if (frame == 0) {
    release(&shmtab.lock);
    return -1; // Out of physical memory
  }

  memset(frame, 0, PGSIZE);

  shmtab.segments[free_idx].valid = 1;
  shmtab.segments[free_idx].key = key;
  shmtab.segments[free_idx].shmid = free_idx;
  shmtab.segments[free_idx].size = PGSIZE;
  shmtab.segments[free_idx].frame = frame;
  shmtab.segments[free_idx].refcount = 0;

  release(&shmtab.lock);
  return free_idx;
}

uint64
kshmat(int shmid)
{
  if (shmid < 0 || shmid >= NSHM)
    return (uint64)-1;

  struct proc *p = myproc();
  if (p == 0)
    return (uint64)-1;

  // Check if already attached in this process
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    if (p->shm[i].shmid == shmid && p->shm[i].va != 0) {
      return p->shm[i].va;
    }
  }

  // Find a free slot in process attachments
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    if (p->shm[i].va == 0) {
      proc_slot = i;
      break;
    }
  }

  if (proc_slot == -1)
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC

  uint64 va = SHM_BASE + (uint64)proc_slot * PGSIZE;

  acquire(&shmtab.lock);

  if (!shmtab.segments[shmid].valid || shmtab.segments[shmid].frame == 0) {
    release(&shmtab.lock);
    return (uint64)-1;
  }

  struct shm_segment *seg = &shmtab.segments[shmid];

  // Map physical page frame into process's user page table
  if (mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame,
               PTE_R | PTE_W | PTE_U) != 0) {
    release(&shmtab.lock);
    return (uint64)-1;
  }

  seg->refcount++;
  p->shm[proc_slot].shmid = shmid;
  p->shm[proc_slot].va = va;

  release(&shmtab.lock);

  sfence_vma();
  return va;
}

int
kshmdt(uint64 va)
{
  if ((va % PGSIZE) != 0)
    return -1; // Must be page aligned

  if (va < SHM_BASE || va >= SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)
    return -1; // Out of shared memory address range

  struct proc *p = myproc();
  if (p == 0)
    return -1;

  // Find the attachment in process table
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    if (p->shm[i].va == va) {
      proc_slot = i;
      break;
    }
  }

  if (proc_slot == -1)
    return -1; // Virtual address not attached

  int shmid = p->shm[proc_slot].shmid;
  if (shmid < 0 || shmid >= NSHM)
    return -1;

  // Unmap the page from the process page table
  // Pass do_free = 0 so uvmunmap does NOT call kfree on the shared physical frame
  uvmunmap(p->pagetable, va, 1, 0);
  sfence_vma();

  p->shm[proc_slot].shmid = -1;
  p->shm[proc_slot].va = 0;

  acquire(&shmtab.lock);

  struct shm_segment *seg = &shmtab.segments[shmid];
  if (seg->valid) {
    seg->refcount--;
    if (seg->refcount <= 0) {
      // Last process detached: free physical page and reset segment slot
      void *frame = seg->frame;
      seg->valid = 0;
      seg->key = 0;
      seg->shmid = shmid;
      seg->size = 0;
      seg->frame = 0;
      seg->refcount = 0;
      if (frame)
        kfree(frame);
    }
  }

  release(&shmtab.lock);
  return 0;
}

void
kshm_exit(struct proc *p)
{
  if (p == 0)
    return;

  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    if (p->shm[i].va != 0) {
      uint64 va = p->shm[i].va;
      int shmid = p->shm[i].shmid;

      if (p->pagetable) {
        uvmunmap(p->pagetable, va, 1, 0);
        sfence_vma();
      }

      p->shm[i].shmid = -1;
      p->shm[i].va = 0;

      if (shmid >= 0 && shmid < NSHM) {
        acquire(&shmtab.lock);
        struct shm_segment *seg = &shmtab.segments[shmid];
        if (seg->valid) {
          seg->refcount--;
          if (seg->refcount <= 0) {
            void *frame = seg->frame;
            seg->valid = 0;
            seg->key = 0;
            seg->size = 0;
            seg->frame = 0;
            seg->refcount = 0;
            if (frame)
              kfree(frame);
          }
        }
        release(&shmtab.lock);
      }
    }
  }
}
