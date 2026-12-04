#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/csrdump.h"
#include "user/user.h"

#define ASSERT(expr, msg) do { \
  if (!(expr)) { \
    printf("[FAIL] ASSERTION FAILED: %s at %s:%d\n", msg, __FILE__, __LINE__); \
    exit(1); \
  } \
} while (0)

static void
print_csr_dump(const char *label, const struct csr_dump *d)
{
  printf("  [CSRDUMP] %s\n", label);
  printf("    sstatus=0x%lx satp=0x%lx scause=0x%lx stval=0x%lx\n",
         d->sstatus, d->satp, d->scause, d->stval);
  printf("    sie=0x%lx sip=0x%lx sepc=0x%lx stvec=0x%lx\n",
         d->sie, d->sip, d->sepc, d->stvec);
}

void
test_syscall_wiring(void)
{
  struct csr_dump d;
  memset(&d, 0, sizeof(d));
  ASSERT(sizeof(struct csr_dump) == 8 * sizeof(uint64),
         "struct csr_dump size is 8 uint64 fields (64 bytes)");
  int rc = csrdump(&d);
  ASSERT(rc == 0, "SYS_csrdump (36) returned 0");
  printf("[TC-011] PASS: Syscall dispatch number 36 (SYS_csrdump) and user stubs confirmed working.\n");
}

void
test_basic_csrdump(void)
{
  struct csr_dump d;
  memset(&d, 0xaa, sizeof(d));
  int rc = csrdump(&d);
  ASSERT(rc == 0, "csrdump(&d) succeeds");
  ASSERT(d.satp != 0 && d.sstatus != 0 && d.stvec != 0,
         "Supervisor CSRs populated cleanly");
  print_csr_dump("Supervisor CSR Snapshot:", &d);
  printf("[TC-001] PASS: Basic csrdump(&d) succeeded and populated struct csr_dump.\n");
}

void
test_satp_sv39(void)
{
  struct csr_dump d;
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
  uint64 mode = d.satp >> 60;
  uint64 ppn = d.satp & 0xFFFFFFFFFFFULL;
  ASSERT(d.satp != 0, "satp is non-zero");
  ASSERT(mode == 8ULL, "satp mode == 8 (Sv39)");
  ASSERT(ppn != 0ULL, "satp PPN is non-zero");
  printf("[TC-002] PASS: satp reflects active Sv39 paging (mode=8, PPN != 0).\n");
}

void
test_sstatus_flags(void)
{
  struct csr_dump d;
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
  ASSERT((d.sstatus & (1ULL << 8)) == 0, "SSTATUS_SPP == 0 (entered from U-mode)");
  ASSERT((d.sstatus & (1ULL << 1)) != 0, "SSTATUS_SIE == 1 (interrupts enabled in syscall)");
  ASSERT((d.sstatus & (1ULL << 5)) != 0, "SSTATUS_SPIE == 1 (previous U-mode interrupts enabled)");
  printf("[TC-003] PASS: sstatus flags verified (SPP=0, SIE=1, SPIE=1).\n");
}

void
test_sie_bits(void)
{
  struct csr_dump d;
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
  ASSERT((d.sie & (1ULL << 9)) != 0, "SIE_SEIE (external interrupt enable) set");
  ASSERT((d.sie & (1ULL << 5)) != 0, "SIE_STIE (timer interrupt enable) set");
  printf("[TC-004] PASS: sie supervisor interrupt enable bits (SEIE, STIE) verified.\n");
}

void
test_stvec_and_sepc(void)
{
  struct csr_dump d;
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
  ASSERT(d.stvec >= 0x80000000ULL, "stvec points to kernelvec >= KERNBASE");
  ASSERT((d.stvec & 0x3ULL) == 0, "stvec 4-byte aligned in direct mode");
  ASSERT(d.sepc > 0 && d.sepc < (1ULL << 38), "sepc points inside valid user VA < MAXVA");
  printf("[TC-005] PASS: stvec (kernel trap vector) and sepc (user PC) plausibility verified.\n");
}

void
test_scause_and_stval(void)
{
  struct csr_dump d;
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
  ASSERT(d.scause == 8ULL || ((d.scause >> 63) == 1ULL),
         "scause is U-mode ecall (8) or valid supervisor interrupt");
  printf("  [CSRDUMP] scause=0x%lx stval=0x%lx\n", d.scause, d.stval);
  printf("[TC-006] PASS: scause and stval read safely in S-mode with valid trap cause.\n");
}

void
test_nondestructive_reads(void)
{
  struct csr_dump d1, d2;
  ASSERT(csrdump(&d1) == 0, "first csrdump succeeds");
  ASSERT(csrdump(&d2) == 0, "second csrdump succeeds");

  ASSERT(d1.satp == d2.satp, "satp unchanged across csrdump calls");
  ASSERT(d1.sie == d2.sie, "sie unchanged across csrdump calls");
  ASSERT(d1.stvec == d2.stvec, "stvec unchanged across csrdump calls");
  ASSERT(d1.sepc == d2.sepc && d1.sepc > 0 && d1.sepc < (1ULL << 38),
         "sepc matches csrdump ecall stub address cleanly");
  printf("[TC-007] PASS: Consecutive csrdump() calls are non-destructive and consistent.\n");
}

void
test_smp_multiprocess(void)
{
  struct csr_dump parent_csr;
  ASSERT(csrdump(&parent_csr) == 0, "parent csrdump succeeds");

  for (int w = 0; w < 3; w++) {
    int pid = fork();
    ASSERT(pid >= 0, "fork worker");
    if (pid == 0) {
      struct csr_dump child_csr;
      for (int i = 0; i < 10; i++) {
        ASSERT(csrdump(&child_csr) == 0, "child csrdump succeeds");
        ASSERT(child_csr.satp == parent_csr.satp, "child shares kernel satp in S-mode");
        ASSERT(child_csr.sie == parent_csr.sie, "child sees identical sie");
        ASSERT(child_csr.stvec == parent_csr.stvec, "child sees identical stvec");
      }
      exit(0);
    }
  }

  for (int w = 0; w < 3; w++) {
    int st = 0;
    int pid = wait(&st);
    ASSERT(pid > 0 && st == 0, "worker exited cleanly");
  }

  printf("[TC-008] PASS: Multi-process SMP csrdump() execution verified across 3 workers.\n");
}

void
test_null_pointer(void)
{
  int rc = csrdump((struct csr_dump *)0);
  ASSERT(rc == -1, "csrdump(0) returns -1");

  struct csr_dump valid_d;
  ASSERT(csrdump(&valid_d) == 0, "valid csrdump(&valid_d) succeeds after NULL test");
  printf("[TC-009] PASS: NULL pointer rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
  ASSERT(csrdump((struct csr_dump *)0x10000000ULL) == -1,
         "unmapped user VA rejected");
  ASSERT(csrdump((struct csr_dump *)(1ULL << 38)) == -1,
         "exact MAXVA rejected");
  ASSERT(csrdump((struct csr_dump *)((1ULL << 38) - 16ULL)) == -1,
         "MAXVA boundary-straddling pointer rejected");
  ASSERT(csrdump((struct csr_dump *)0xfffffffffffffff0ULL) == -1,
         "wraparound high pointer rejected");
  ASSERT(csrdump((struct csr_dump *)0x80000000ULL) == -1,
         "kernel RAM pointer rejected");
  ASSERT(csrdump((struct csr_dump *)test_invalid_pointers) == -1,
         "read-only user text pointer rejected");

  struct csr_dump valid_d;
  ASSERT(csrdump(&valid_d) == 0, "valid csrdump(&valid_d) succeeds after invalid pointer tests");
  printf("[TC-010] PASS: Invalid, unmapped, boundary, kernel, and read-only pointers rejected safely.\n");
}

int
main(int argc, char *argv[])
{
  printf("=== RUNNING MODULE 9 TEST SUITE (csrdump) ===\n");

  test_syscall_wiring();
  test_basic_csrdump();
  test_satp_sv39();
  test_sstatus_flags();
  test_sie_bits();
  test_stvec_and_sepc();
  test_scause_and_stval();
  test_nondestructive_reads();
  test_smp_multiprocess();
  test_null_pointer();
  test_invalid_pointers();

  printf("=== ALL MODULE 9 TESTS PASSED ===\n");
  exit(0);
}
