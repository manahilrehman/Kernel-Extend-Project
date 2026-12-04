#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/tlbstat.h"
#include "user/user.h"

#define ASSERT(expr, msg) do { \
  if (!(expr)) { \
    printf("[FAIL] ASSERTION FAILED: %s at %s:%d\n", msg, __FILE__, __LINE__); \
    exit(1); \
  } \
} while (0)

static void
print_tlb_stats(const char *label, const struct tlb_stats *st)
{
  printf("  [TLBSTAT] %stotal=%lu vm=%lu ctx=%lu\n",
         label, st->total_flushes, st->vm_flushes, st->ctx_flushes);
}

void
test_syscall_wiring(void)
{
  struct tlb_stats st;
  memset(&st, 0, sizeof(st));
  ASSERT(sizeof(struct tlb_stats) == 3 * sizeof(uint64),
         "struct tlb_stats size is 3 uint64 fields (24 bytes)");
  int rc = tlbstat(&st);
  ASSERT(rc == 0, "SYS_tlbstat (37) returned 0");
  printf("[TC-011] PASS: Syscall dispatch number 37 (SYS_tlbstat) and user stubs confirmed working.\n");
}

void
test_baseline_counters(void)
{
  struct tlb_stats st;
  memset(&st, 0xaa, sizeof(st));
  int rc = tlbstat(&st);
  ASSERT(rc == 0, "tlbstat(&st) succeeds");
  ASSERT(st.vm_flushes >= 6, "boot kvminithart() recorded >= 6 VM flushes");
  ASSERT(st.ctx_flushes > 0, "boot/startup recorded ctx_flushes > 0");
  ASSERT(st.total_flushes > 0, "total_flushes > 0");
  print_tlb_stats("Boot baseline: ", &st);
  printf("[TC-001] PASS: Baseline tlbstat(&st) succeeded with non-zero boot flush counters.\n");
}

void
test_breakdown_invariant(void)
{
  struct tlb_stats st;
  for (int i = 0; i < 10; i++) {
    ASSERT(tlbstat(&st) == 0, "tlbstat succeeds");
    ASSERT(st.total_flushes == st.vm_flushes + st.ctx_flushes,
           "total_flushes == vm_flushes + ctx_flushes");
    getpid();
    pause(1);
  }
  printf("[TC-002] PASS: Counter breakdown invariant (total == vm + ctx) verified.\n");
}

void
test_context_switch_flushes(void)
{
  struct tlb_stats before, after;
  ASSERT(tlbstat(&before) == 0, "before tlbstat succeeds");

  pause(3);
  for (int i = 0; i < 4; i++) {
    int pid = fork();
    ASSERT(pid >= 0, "fork child");
    if (pid == 0)
      exit(0);
    int st = 0;
    wait(&st);
    ASSERT(st == 0, "child exited cleanly");
  }

  ASSERT(tlbstat(&after) == 0, "after tlbstat succeeds");
  print_tlb_stats("After pause/fork ctx switches: ", &after);
  ASSERT(after.ctx_flushes >= before.ctx_flushes + 20,
         "ctx_flushes increased by >= 20 across pause/fork/wait");
  ASSERT(after.total_flushes > before.total_flushes,
         "total_flushes advanced");
  ASSERT(after.total_flushes == after.vm_flushes + after.ctx_flushes,
         "invariant holds after context switches");

  printf("[TC-003] PASS: Context-switch and trap transitions advanced ctx_flushes.\n");
}

void
test_sbrk_dealloc_flushes(void)
{
  struct tlb_stats before, after;
  char *p = sbrk(4 * 4096);
  ASSERT(p != (char *)-1, "sbrk(4 * 4096) succeeds");
  for (int i = 0; i < 4; i++)
    p[i * 4096] = (char)(i + 1);

  ASSERT(tlbstat(&before) == 0, "before sbrk shrink tlbstat succeeds");
  print_tlb_stats("Before sbrk(-4096) x4: ", &before);

  for (int i = 0; i < 4; i++)
    ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");

  ASSERT(tlbstat(&after) == 0, "after sbrk shrink tlbstat succeeds");
  print_tlb_stats("After sbrk(-4096) x4:  ", &after);

  ASSERT(after.vm_flushes >= before.vm_flushes + 4,
         "vm_flushes increased by >= 4 across 4 sbrk(-4096) unmaps");
  ASSERT(after.total_flushes > before.total_flushes,
         "total_flushes increased after sbrk(-n)");

  printf("[TC-004] PASS: Heap shrink sbrk(-n) triggered sfence_vma() and incremented vm_flushes.\n");
}

void
test_shm_tlb_flushes(void)
{
  struct tlb_stats before, after;
  int shmid = shmget(9100, 4096);
  ASSERT(shmid >= 0, "shmget(9100, 4096) succeeds");

  ASSERT(tlbstat(&before) == 0, "before shmat/shmdt tlbstat succeeds");
  void *va = shmat(shmid);
  ASSERT(va != (void *)-1, "shmat succeeds");
  ((volatile char *)va)[0] = 'T';
  ASSERT(shmdt(va) == 0, "shmdt succeeds");
  ASSERT(tlbstat(&after) == 0, "after shmat/shmdt tlbstat succeeds");

  ASSERT(after.vm_flushes >= before.vm_flushes + 2,
         "shmat + shmdt incremented vm_flushes by >= 2");
  printf("[TC-005] PASS: Shared memory shmat()/shmdt() incremented vm_flushes (>= +2).\n");
}

void
test_exec_tlb_flushes(void)
{
  struct tlb_stats before, after;
  ASSERT(tlbstat(&before) == 0, "before exec tlbstat succeeds");
  print_tlb_stats("Before fork/exec: ", &before);

  int pid = fork();
  ASSERT(pid >= 0, "fork for exec");
  if (pid == 0) {
    char *argv[] = {"echo", "tlbstat_exec_ok", 0};
    exec("echo", argv);
    exit(1);
  }
  int st = 0;
  wait(&st);
  ASSERT(st == 0, "exec echo exited cleanly");

  ASSERT(tlbstat(&after) == 0, "after exec tlbstat succeeds");
  print_tlb_stats("After fork/exec:  ", &after);

  ASSERT(after.vm_flushes >= before.vm_flushes + 1,
         "exec incremented vm_flushes by >= 1");
  ASSERT(after.ctx_flushes > before.ctx_flushes,
         "exec incremented ctx_flushes");
  printf("[TC-006] PASS: exec() page-table replacement incremented vm_flushes and ctx_flushes.\n");
}

void
test_monotonic_counters(void)
{
  struct tlb_stats s0, s1, s2;
  ASSERT(tlbstat(&s0) == 0, "s0 succeeds");
  pause(3);
  ASSERT(tlbstat(&s1) == 0, "s1 succeeds");

  ASSERT(s1.vm_flushes >= s0.vm_flushes, "vm_flushes monotonic");
  ASSERT(s1.ctx_flushes >= s0.ctx_flushes, "ctx_flushes monotonic");
  ASSERT(s1.total_flushes > s0.total_flushes, "total_flushes advanced across pause");

  char *p = sbrk(4096);
  ASSERT(p != (char *)-1, "sbrk(4096) succeeds");
  p[0] = 42;
  ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");

  ASSERT(tlbstat(&s2) == 0, "s2 succeeds");
  ASSERT(s2.vm_flushes > s1.vm_flushes, "vm_flushes strictly increased");
  ASSERT(s2.ctx_flushes >= s1.ctx_flushes, "ctx_flushes monotonic");
  ASSERT(s2.total_flushes > s1.total_flushes, "total_flushes strictly increased");

  printf("[TC-007] PASS: Monotonic non-decreasing TLB flush counter behavior verified.\n");
}

void
test_smp_atomic_stress(void)
{
  struct tlb_stats before, prev, snap, after;
  ASSERT(tlbstat(&before) == 0, "before stress succeeds");
  prev = before;

  for (int w = 0; w < 4; w++) {
    int pid = fork();
    ASSERT(pid >= 0, "fork tlb worker");
    if (pid == 0) {
      for (int iter = 0; iter < 20; iter++) {
        char *m = sbrk(4096);
        ASSERT(m != (char *)-1, "worker sbrk(4096) succeeds");
        m[0] = (char)iter;
        ASSERT(sbrk(-4096) != (char *)-1, "worker sbrk(-4096) succeeds");

        int shmid = shmget(9200 + w, 4096);
        ASSERT(shmid >= 0, "worker shmget succeeds");
        void *va = shmat(shmid);
        ASSERT(va != (void *)-1, "worker shmat succeeds");
        ((volatile char *)va)[0] = (char)iter;
        ASSERT(shmdt(va) == 0, "worker shmdt succeeds");
      }
      exit(0);
    }
  }

  for (int k = 0; k < 40; k++) {
    ASSERT(tlbstat(&snap) == 0, "concurrent tlbstat poll succeeds");
    ASSERT(snap.total_flushes == snap.vm_flushes + snap.ctx_flushes,
           "concurrent invariant holds");
    ASSERT(snap.vm_flushes >= prev.vm_flushes &&
           snap.ctx_flushes >= prev.ctx_flushes &&
           snap.total_flushes >= prev.total_flushes,
           "concurrent monotonic progression holds");
    prev = snap;
  }

  for (int w = 0; w < 4; w++) {
    int st = 0;
    int pid = wait(&st);
    ASSERT(pid > 0 && st == 0, "worker exited cleanly");
  }

  ASSERT(tlbstat(&after) == 0, "after stress succeeds");
  printf("  [TLBSTAT] Aggregate SMP delta: total=+%lu vm=+%lu ctx=+%lu\n",
         after.total_flushes - before.total_flushes,
         after.vm_flushes - before.vm_flushes,
         after.ctx_flushes - before.ctx_flushes);
  ASSERT(after.vm_flushes >= before.vm_flushes + 160,
         "SMP stress generated >= 160 VM TLB flushes");
  ASSERT(after.ctx_flushes > before.ctx_flushes,
         "SMP stress advanced ctx_flushes");
  printf("[TC-008] PASS: Multi-core SMP atomic TLB flush stress test verified.\n");
}

void
test_null_pointer(void)
{
  int rc = tlbstat((struct tlb_stats *)0);
  ASSERT(rc == -1, "tlbstat(0) returns -1");

  struct tlb_stats valid_st;
  ASSERT(tlbstat(&valid_st) == 0, "valid tlbstat(&valid_st) succeeds after NULL test");
  printf("[TC-009] PASS: NULL pointer rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
  ASSERT(tlbstat((struct tlb_stats *)0x10000000ULL) == -1,
         "unmapped user VA rejected");
  ASSERT(tlbstat((struct tlb_stats *)(1ULL << 38)) == -1,
         "exact MAXVA rejected");
  ASSERT(tlbstat((struct tlb_stats *)((1ULL << 38) - 8ULL)) == -1,
         "MAXVA boundary-straddling pointer rejected");
  ASSERT(tlbstat((struct tlb_stats *)0xfffffffffffffff0ULL) == -1,
         "wraparound high pointer rejected");
  ASSERT(tlbstat((struct tlb_stats *)0x80000000ULL) == -1,
         "kernel RAM pointer rejected");
  ASSERT(tlbstat((struct tlb_stats *)test_invalid_pointers) == -1,
         "read-only user text pointer rejected");

  struct tlb_stats valid_st;
  ASSERT(tlbstat(&valid_st) == 0, "valid tlbstat(&valid_st) succeeds after invalid pointer tests");
  printf("[TC-010] PASS: Invalid, unmapped, boundary, kernel, and read-only pointers rejected safely.\n");
}

int
main(int argc, char *argv[])
{
  printf("=== RUNNING MODULE 10 TEST SUITE (tlbstat) ===\n");

  test_syscall_wiring();
  test_baseline_counters();
  test_breakdown_invariant();
  test_context_switch_flushes();
  test_sbrk_dealloc_flushes();
  test_shm_tlb_flushes();
  test_exec_tlb_flushes();
  test_monotonic_counters();
  test_smp_atomic_stress();
  test_null_pointer();
  test_invalid_pointers();

  struct tlb_stats final_st;
  ASSERT(tlbstat(&final_st) == 0, "final tlbstat succeeds");
  print_tlb_stats("Final summary: ", &final_st);

  printf("=== ALL MODULE 10 TESTS PASSED ===\n");
  exit(0);
}
