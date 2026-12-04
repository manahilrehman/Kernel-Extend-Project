#ifndef _TLBSTAT_H_
#define _TLBSTAT_H_

/* MODULE 10: TLB Flush Counter */
// Global RISC-V sfence.vma TLB invalidation counters
struct tlb_stats {
  uint64 total_flushes; // Total sfence.vma flushes (vm_flushes + ctx_flushes)
  uint64 vm_flushes;    // Explicit VM map/unmap/shm/boot sfence_vma() calls
  uint64 ctx_flushes;   // Address-space / context-switch sfence.vma flushes
};

#endif // _TLBSTAT_H_
