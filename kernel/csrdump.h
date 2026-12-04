#ifndef _CSRDUMP_H_
#define _CSRDUMP_H_

/* MODULE 9: CSR Dump */
// Snapshot of RISC-V Supervisor Control and Status Registers (CSRs)
struct csr_dump {
  uint64 sstatus; // Supervisor Status Register
  uint64 satp;    // Supervisor Address Translation and Protection
  uint64 scause;  // Supervisor Trap Cause
  uint64 stval;   // Supervisor Trap Value
  uint64 sie;     // Supervisor Interrupt Enable
  uint64 sip;     // Supervisor Interrupt Pending
  uint64 sepc;    // Supervisor Exception Program Counter
  uint64 stvec;   // Supervisor Trap-Vector Base Address
};

#endif // _CSRDUMP_H_
