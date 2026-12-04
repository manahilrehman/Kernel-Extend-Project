#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/fcntl.h"
#include "kernel/fs.h"
#include "kernel/lockstat.h"
#include "user/user.h"

#define ASSERT(expr, msg) do { \
  if (!(expr)) { \
    printf("[FAIL] ASSERTION FAILED: %s at %s:%d\n", msg, __FILE__, __LINE__); \
    exit(1); \
  } \
} while (0)

static struct lock_stat stats_a[MAX_LOCK_STATS];
static struct lock_stat stats_b[MAX_LOCK_STATS];
static struct lock_stat small_buf[8];
static char io_buf[BSIZE];

static void
sum_by_name(const struct lock_stat *arr, int n, const char *name, int type,
            int *count_out, uint64 *acq_out, uint64 *spins_out,
            uint64 *wait_out, uint64 *hold_out)
{
  int cnt = 0;
  uint64 acq = 0, spins = 0, waitc = 0, holdc = 0;
  for (int i = 0; i < n; i++) {
    if (arr[i].type == type && strcmp(arr[i].name, name) == 0) {
      cnt++;
      acq += arr[i].acq_count;
      spins += arr[i].spin_iters;
      waitc += arr[i].wait_cycles;
      holdc += arr[i].hold_cycles;
    }
  }
  if (count_out) *count_out = cnt;
  if (acq_out)   *acq_out = acq;
  if (spins_out) *spins_out = spins;
  if (wait_out)  *wait_out = waitc;
  if (hold_out)  *hold_out = holdc;
}

static void
sum_all(const struct lock_stat *arr, int n,
        uint64 *acq_out, uint64 *spins_out, uint64 *wait_out, uint64 *hold_out)
{
  uint64 acq = 0, spins = 0, waitc = 0, holdc = 0;
  for (int i = 0; i < n; i++) {
    acq += arr[i].acq_count;
    spins += arr[i].spin_iters;
    waitc += arr[i].wait_cycles;
    holdc += arr[i].hold_cycles;
  }
  *acq_out = acq;
  *spins_out = spins;
  *wait_out = waitc;
  *hold_out = holdc;
}

static void
print_lock_group(const struct lock_stat *arr, int n, const char *name, int type)
{
  int cnt = 0;
  uint64 acq = 0, spins = 0, waitc = 0, holdc = 0;
  sum_by_name(arr, n, name, type, &cnt, &acq, &spins, &waitc, &holdc);
  printf("  [LOCKSTAT] %s (%s x%d): acq=%lu spins=%lu wait=%lu hold=%lu\n",
         name,
         type == LOCK_TYPE_SPIN ? "SPIN" : "SLEEP",
         cnt, acq, spins, waitc, holdc);
}

void
test_syscall_wiring(void)
{
  ASSERT(sizeof(struct lock_stat) == 64, "struct lock_stat is 64 bytes");
  int n = lockstat(stats_a, MAX_LOCK_STATS);
  ASSERT(n > 0 && n <= MAX_LOCK_STATS, "SYS_lockstat (35) returned valid count");
  printf("  [LOCKSTAT] Total registered kernel locks at boot: %d\n", n);
  printf("[TC-011] PASS: Syscall dispatch number 35 (SYS_lockstat) and user stubs confirmed working.\n");
}

void
test_baseline_spinlocks(void)
{
  int n = lockstat(stats_a, MAX_LOCK_STATS);
  ASSERT(n >= 100, "at least 100 kernel locks registered");

  const char *required[] = {"kmem", "bcache", "itable", "proc", "virtio_disk"};
  for (int i = 0; i < 5; i++) {
    int cnt = 0;
    uint64 acq = 0;
    sum_by_name(stats_a, n, required[i], LOCK_TYPE_SPIN, &cnt, &acq, 0, 0, 0);
    ASSERT(cnt > 0, "required spinlock registered");
    ASSERT(acq > 0, "required spinlock acquired during boot");
    print_lock_group(stats_a, n, required[i], LOCK_TYPE_SPIN);
  }

  for (int i = 0; i < n; i++) {
    ASSERT(stats_a[i].type == LOCK_TYPE_SPIN || stats_a[i].type == LOCK_TYPE_SLEEP,
           "valid lock type");
    ASSERT(stats_a[i].name[0] != '\0', "non-empty lock name");
  }

  printf("[TC-001] PASS: Baseline lockstat() snapshot discovered active kernel spinlocks.\n");
}

void
test_sleeplock_registration(void)
{
  int n = lockstat(stats_a, MAX_LOCK_STATS);
  ASSERT(n > 0, "lockstat succeeds");

  int buf_cnt = 0, ino_cnt = 0;
  uint64 buf_acq = 0, ino_acq = 0;
  sum_by_name(stats_a, n, "buffer", LOCK_TYPE_SLEEP, &buf_cnt, &buf_acq, 0, 0, 0);
  sum_by_name(stats_a, n, "inode", LOCK_TYPE_SLEEP, &ino_cnt, &ino_acq, 0, 0, 0);

  print_lock_group(stats_a, n, "buffer", LOCK_TYPE_SLEEP);
  print_lock_group(stats_a, n, "inode", LOCK_TYPE_SLEEP);

  ASSERT(buf_cnt >= 30, "all NBUF=30 buffer sleep-locks registered");
  ASSERT(ino_cnt >= 50, "all NINODE=50 inode sleep-locks registered");
  ASSERT(buf_acq > 0, "buffer sleep-locks acquired during boot");
  ASSERT(ino_acq > 0, "inode sleep-locks acquired during boot");

  printf("[TC-002] PASS: Sleep-lock instrumentation and LOCK_TYPE_SLEEP differentiation verified.\n");
}

void
test_spinlock_acq_and_hold(void)
{
  int n1 = lockstat(stats_a, MAX_LOCK_STATS);
  ASSERT(n1 > 0, "before snapshot");

  uint64 b_kmem_acq = 0, b_proc_acq = 0, b_tot_acq = 0, b_tot_spins = 0, b_tot_wait = 0, b_tot_hold = 0;
  sum_by_name(stats_a, n1, "kmem", LOCK_TYPE_SPIN, 0, &b_kmem_acq, 0, 0, 0);
  sum_by_name(stats_a, n1, "proc", LOCK_TYPE_SPIN, 0, &b_proc_acq, 0, 0, 0);
  sum_all(stats_a, n1, &b_tot_acq, &b_tot_spins, &b_tot_wait, &b_tot_hold);

  for (int i = 0; i < 10; i++) {
    char *p = sbrk(4096);
    ASSERT(p != (char *)-1, "sbrk(4096) succeeds");
    p[0] = (char)i;
    ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");
  }

  for (int i = 0; i < 6; i++) {
    int pid = fork();
    ASSERT(pid >= 0, "fork child");
    if (pid == 0)
      exit(0);
    int st = 0;
    wait(&st);
    ASSERT(st == 0, "child exited cleanly");
  }

  int n2 = lockstat(stats_b, MAX_LOCK_STATS);
  ASSERT(n2 > 0, "after snapshot");

  uint64 a_kmem_acq = 0, a_proc_acq = 0, a_tot_acq = 0, a_tot_spins = 0, a_tot_wait = 0, a_tot_hold = 0;
  sum_by_name(stats_b, n2, "kmem", LOCK_TYPE_SPIN, 0, &a_kmem_acq, 0, 0, 0);
  sum_by_name(stats_b, n2, "proc", LOCK_TYPE_SPIN, 0, &a_proc_acq, 0, 0, 0);
  sum_all(stats_b, n2, &a_tot_acq, &a_tot_spins, &a_tot_wait, &a_tot_hold);

  ASSERT(a_kmem_acq > b_kmem_acq, "kmem acq_count increased");
  ASSERT(a_proc_acq > b_proc_acq, "proc acq_count increased");
  ASSERT(a_tot_hold > b_tot_hold, "total hold_cycles strictly increased");

  printf("[TC-003] PASS: Spinlock acq_count and hold_cycles advanced under kernel activity.\n");
}

void
test_sleeplock_acq_and_hold(void)
{
  int n1 = lockstat(stats_a, MAX_LOCK_STATS);
  ASSERT(n1 > 0, "before snapshot");

  uint64 b_buf_acq = 0, b_buf_hold = 0, b_ino_acq = 0, b_ino_hold = 0;
  sum_by_name(stats_a, n1, "buffer", LOCK_TYPE_SLEEP, 0, &b_buf_acq, 0, 0, &b_buf_hold);
  sum_by_name(stats_a, n1, "inode", LOCK_TYPE_SLEEP, 0, &b_ino_acq, 0, 0, &b_ino_hold);

  int fd = open("ls_io.tmp", O_CREATE | O_RDWR);
  ASSERT(fd >= 0, "create ls_io.tmp");
  memset(io_buf, 'L', sizeof(io_buf));
  for (int i = 0; i < 16; i++)
    ASSERT(write(fd, io_buf, sizeof(io_buf)) == sizeof(io_buf), "write block");
  close(fd);

  fd = open("ls_io.tmp", O_RDONLY);
  ASSERT(fd >= 0, "reopen ls_io.tmp");
  for (int i = 0; i < 16; i++)
    ASSERT(read(fd, io_buf, sizeof(io_buf)) == sizeof(io_buf), "read block");
  close(fd);
  unlink("ls_io.tmp");

  int n2 = lockstat(stats_b, MAX_LOCK_STATS);
  ASSERT(n2 > 0, "after snapshot");

  uint64 a_buf_acq = 0, a_buf_hold = 0, a_ino_acq = 0, a_ino_hold = 0;
  sum_by_name(stats_b, n2, "buffer", LOCK_TYPE_SLEEP, 0, &a_buf_acq, 0, 0, &a_buf_hold);
  sum_by_name(stats_b, n2, "inode", LOCK_TYPE_SLEEP, 0, &a_ino_acq, 0, 0, &a_ino_hold);

  ASSERT(a_buf_acq > b_buf_acq, "buffer sleep-lock acq_count increased");
  ASSERT(a_ino_acq > b_ino_acq, "inode sleep-lock acq_count increased");
  ASSERT((a_buf_hold + a_ino_hold) > (b_buf_hold + b_ino_hold),
         "sleep-lock hold_cycles increased");

  printf("[TC-004] PASS: Sleep-lock acq_count and hold_cycles advanced under file I/O.\n");
}

void
test_smp_contention_stress(void)
{
  int n1 = lockstat(stats_a, MAX_LOCK_STATS);
  ASSERT(n1 > 0, "before stress snapshot");

  uint64 b_acq = 0, b_spins = 0, b_wait = 0, b_hold = 0;
  sum_all(stats_a, n1, &b_acq, &b_spins, &b_wait, &b_hold);

  for (int w = 0; w < 4; w++) {
    int pid = fork();
    ASSERT(pid >= 0, "fork contention worker");
    if (pid == 0) {
      char fname[16];
      fname[0] = 'l';
      fname[1] = 'c';
      fname[2] = (char)('0' + w);
      fname[3] = '\0';
      for (int iter = 0; iter < 25; iter++) {
        char *mem = sbrk(4096);
        if (mem != (char *)-1) {
          mem[0] = (char)iter;
          sbrk(-4096);
        }
        int fds[2];
        if (pipe(fds) == 0) {
          char c = (char)iter;
          write(fds[1], &c, 1);
          read(fds[0], &c, 1);
          close(fds[0]);
          close(fds[1]);
        }
        int f = open(fname, O_CREATE | O_RDWR);
        if (f >= 0) {
          write(f, "xy", 2);
          close(f);
          unlink(fname);
        }
      }
      exit(0);
    }
  }

  for (int p = 0; p < 40; p++) {
    int np = lockstat(stats_b, MAX_LOCK_STATS);
    ASSERT(np > 0 && np <= MAX_LOCK_STATS, "concurrent lockstat poll valid");
    for (int i = 0; i < np; i++) {
      ASSERT(stats_b[i].type == LOCK_TYPE_SPIN || stats_b[i].type == LOCK_TYPE_SLEEP,
             "valid lock type during SMP stress");
    }
  }

  for (int w = 0; w < 4; w++) {
    int st = 0;
    int pid = wait(&st);
    ASSERT(pid > 0 && st == 0, "contention worker exited cleanly");
  }

  int n2 = lockstat(stats_b, MAX_LOCK_STATS);
  ASSERT(n2 > 0, "after stress snapshot");
  uint64 a_acq = 0, a_spins = 0, a_wait = 0, a_hold = 0;
  sum_all(stats_b, n2, &a_acq, &a_spins, &a_wait, &a_hold);

  printf("  [LOCKSTAT] Aggregate SMP delta: acq=+%lu spins=+%lu wait=+%lu hold=+%lu\n",
         a_acq - b_acq, a_spins - b_spins, a_wait - b_wait, a_hold - b_hold);
  ASSERT(a_acq > b_acq, "aggregate acq_count advanced");
  ASSERT(a_hold > b_hold, "aggregate hold_cycles advanced");
  ASSERT(a_spins >= b_spins && a_wait >= b_wait, "contention counters non-decreasing");

  printf("[TC-005] PASS: SMP contention stress test and deadlock-free lockstat polling verified.\n");
}

void
test_bounded_truncation(void)
{
  memset(small_buf, 0x5a, sizeof(small_buf));
  int n1 = lockstat(small_buf, 1);
  ASSERT(n1 == 1, "lockstat(small_buf, 1) returns 1");
  unsigned char *raw = (unsigned char *)small_buf;
  for (int i = sizeof(struct lock_stat); i < (int)sizeof(small_buf); i++)
    ASSERT(raw[i] == 0x5a, "no buffer overrun beyond max=1");

  memset(small_buf, 0x5a, sizeof(small_buf));
  int n5 = lockstat(small_buf, 5);
  ASSERT(n5 == 5, "lockstat(small_buf, 5) returns 5");
  for (int i = 5 * sizeof(struct lock_stat); i < (int)sizeof(small_buf); i++)
    ASSERT(raw[i] == 0x5a, "no buffer overrun beyond max=5");

  printf("[TC-006] PASS: Bounded buffer truncation (max = 1, max = 5) respected with zero overrun.\n");
}

void
test_dynamic_pipe_lifecycle(void)
{
  int n0 = lockstat(stats_a, MAX_LOCK_STATS);
  ASSERT(n0 > 0, "baseline lock count");

  int pfd[2];
  ASSERT(pipe(pfd) == 0, "open pipe");
  char msg[4] = {'a', 'b', 'c', 'd'};
  ASSERT(write(pfd[1], msg, 4) == 4, "write to pipe");
  ASSERT(read(pfd[0], msg, 4) == 4, "read from pipe");

  int n_open = lockstat(stats_a, MAX_LOCK_STATS);
  int pipe_cnt = 0;
  uint64 pipe_acq = 0;
  sum_by_name(stats_a, n_open, "pipe", LOCK_TYPE_SPIN, &pipe_cnt, &pipe_acq, 0, 0, 0);
  ASSERT(pipe_cnt >= 1 && pipe_acq > 0, "open pipe lock registered and acquired");

  close(pfd[0]);
  close(pfd[1]);

  for (int i = 0; i < 350; i++) {
    int fds[2];
    ASSERT(pipe(fds) == 0, "loop pipe alloc");
    char b = (char)i;
    ASSERT(write(fds[1], &b, 1) == 1, "loop pipe write");
    ASSERT(read(fds[0], &b, 1) == 1, "loop pipe read");
    close(fds[0]);
    close(fds[1]);
  }

  int n_after = lockstat(stats_b, MAX_LOCK_STATS);
  ASSERT(n_after > 0 && n_after <= n0 + 2,
         "dynamic pipe slots recycled cleanly with zero leak");
  for (int i = 0; i < n_after; i++)
    ASSERT(stats_b[i].name[0] != '\0', "all remaining locks valid after pipe free");

  printf("[TC-007] PASS: Dynamic pipe lock registration and slot recycling verified across 350 cycles.\n");
}

void
test_monotonic_static_locks(void)
{
  int n1 = lockstat(stats_a, MAX_LOCK_STATS);
  ASSERT(n1 > 0, "snapshot 1 succeeds");
  pause(5);
  int n2 = lockstat(stats_b, MAX_LOCK_STATS);
  ASSERT(n2 > 0, "snapshot 2 succeeds");

  const char *singletons[] = {"kmem", "bcache", "itable", "ftable", "time", "virtio_disk"};
  for (int s = 0; s < 6; s++) {
    uint64 a1 = 0, s1 = 0, w1 = 0, h1 = 0;
    uint64 a2 = 0, s2 = 0, w2 = 0, h2 = 0;
    sum_by_name(stats_a, n1, singletons[s], LOCK_TYPE_SPIN, 0, &a1, &s1, &w1, &h1);
    sum_by_name(stats_b, n2, singletons[s], LOCK_TYPE_SPIN, 0, &a2, &s2, &w2, &h2);
    ASSERT(a2 >= a1 && s2 >= s1 && w2 >= w1 && h2 >= h1,
           "static singleton lock monotonic");
    if (strcmp(singletons[s], "time") == 0)
      ASSERT(a2 > a1, "tickslock (time) advanced across pause(5)");
  }

  printf("[TC-008] PASS: Monotonicity invariant verified on static kernel locks.\n");
}

void
test_invalid_args_and_null(void)
{
  ASSERT(lockstat((struct lock_stat *)0, 16) == -1, "NULL buf rejected");
  ASSERT(lockstat((struct lock_stat *)0, 0) == -1, "NULL buf and max=0 rejected");
  ASSERT(lockstat(stats_a, 0) == -1, "max == 0 rejected");
  ASSERT(lockstat(stats_a, -1) == -1, "max == -1 rejected");
  ASSERT(lockstat(stats_a, -100) == -1, "max == -100 rejected");

  ASSERT(lockstat(stats_a, MAX_LOCK_STATS) > 0,
         "valid lockstat succeeds after invalid argument rejections");
  printf("[TC-009] PASS: NULL buffer and non-positive max arguments rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
  ASSERT(lockstat((struct lock_stat *)0x10000000ULL, 4) == -1,
         "unmapped user VA rejected");
  ASSERT(lockstat((struct lock_stat *)(1ULL << 38), 4) == -1,
         "exact MAXVA rejected");
  ASSERT(lockstat((struct lock_stat *)((1ULL << 38) - 16ULL), 4) == -1,
         "MAXVA boundary-straddling pointer rejected");
  ASSERT(lockstat((struct lock_stat *)0xfffffffffffffff0ULL, 4) == -1,
         "wraparound high pointer rejected");
  ASSERT(lockstat((struct lock_stat *)0x80000000ULL, 4) == -1,
         "kernel RAM pointer rejected");
  ASSERT(lockstat((struct lock_stat *)test_invalid_pointers, 1) == -1,
         "read-only user text pointer rejected");
  ASSERT(lockstat((struct lock_stat *)((1ULL << 38) - 128ULL), 0x7fffffff) == -1,
         "huge max near MAXVA overflow rejected");

  ASSERT(lockstat(stats_a, MAX_LOCK_STATS) > 0,
         "snap_lock cleanly released on all error paths");
  printf("[TC-010] PASS: Invalid, unmapped, boundary, kernel, and read-only pointers rejected safely.\n");
}

int
main(int argc, char *argv[])
{
  printf("=== RUNNING MODULE 8 TEST SUITE (lockstattest) ===\n");

  test_syscall_wiring();
  test_baseline_spinlocks();
  test_sleeplock_registration();
  test_spinlock_acq_and_hold();
  test_sleeplock_acq_and_hold();
  test_smp_contention_stress();
  test_bounded_truncation();
  test_dynamic_pipe_lifecycle();
  test_monotonic_static_locks();
  test_invalid_args_and_null();
  test_invalid_pointers();

  int n_final = lockstat(stats_a, MAX_LOCK_STATS);
  ASSERT(n_final > 0, "final snapshot succeeds");
  printf("  [LOCKSTAT] Final summary (%d locks):\n", n_final);
  print_lock_group(stats_a, n_final, "kmem", LOCK_TYPE_SPIN);
  print_lock_group(stats_a, n_final, "proc", LOCK_TYPE_SPIN);
  print_lock_group(stats_a, n_final, "bcache", LOCK_TYPE_SPIN);
  print_lock_group(stats_a, n_final, "buffer", LOCK_TYPE_SLEEP);
  print_lock_group(stats_a, n_final, "inode", LOCK_TYPE_SLEEP);

  printf("=== ALL MODULE 8 TESTS PASSED ===\n");
  exit(0);
}
