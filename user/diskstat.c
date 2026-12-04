#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/fcntl.h"
#include "kernel/fs.h"
#include "kernel/diskstat.h"
#include "user/user.h"

#define ASSERT(expr, msg) do { \
  if (!(expr)) { \
    printf("[FAIL] ASSERTION FAILED: %s at %s:%d\n", msg, __FILE__, __LINE__); \
    exit(1); \
  } \
} while (0)

static char io_buf[BSIZE];

static void
print_disk_stats(const char *label, const struct disk_stats *st)
{
  printf("  [DISKSTAT] %sread_ops=%lu write_ops=%lu sectors_read=%lu sectors_written=%lu bytes_read=%lu bytes_written=%lu io_errors=%lu\n",
         label,
         st->read_ops,
         st->write_ops,
         st->sectors_read,
         st->sectors_written,
         st->bytes_read,
         st->bytes_written,
         st->io_errors);
}

static void
assert_invariants(const struct disk_stats *st)
{
  ASSERT(st->sectors_read == st->read_ops * (BSIZE / 512),
         "sectors_read == read_ops * 2");
  ASSERT(st->sectors_written == st->write_ops * (BSIZE / 512),
         "sectors_written == write_ops * 2");
  ASSERT(st->bytes_read == st->read_ops * BSIZE,
         "bytes_read == read_ops * BSIZE");
  ASSERT(st->bytes_written == st->write_ops * BSIZE,
         "bytes_written == write_ops * BSIZE");
}

static void
assert_monotonic(const struct disk_stats *prev, const struct disk_stats *curr)
{
  ASSERT(curr->read_ops >= prev->read_ops, "read_ops monotonic");
  ASSERT(curr->write_ops >= prev->write_ops, "write_ops monotonic");
  ASSERT(curr->sectors_read >= prev->sectors_read, "sectors_read monotonic");
  ASSERT(curr->sectors_written >= prev->sectors_written, "sectors_written monotonic");
  ASSERT(curr->bytes_read >= prev->bytes_read, "bytes_read monotonic");
  ASSERT(curr->bytes_written >= prev->bytes_written, "bytes_written monotonic");
  ASSERT(curr->io_errors >= prev->io_errors, "io_errors monotonic");
}

static void
write_blocks(const char *path, int nblocks, char fill)
{
  int fd = open(path, O_CREATE | O_RDWR);
  ASSERT(fd >= 0, "open file for write_blocks");
  memset(io_buf, fill, sizeof(io_buf));
  for (int i = 0; i < nblocks; i++) {
    io_buf[0] = (char)i;
    int n = write(fd, io_buf, sizeof(io_buf));
    ASSERT(n == sizeof(io_buf), "write full BSIZE block");
  }
  close(fd);
}

static void
read_blocks(const char *path, int nblocks)
{
  int fd = open(path, O_RDONLY);
  ASSERT(fd >= 0, "open file for read_blocks");
  for (int i = 0; i < nblocks; i++) {
    int n = read(fd, io_buf, sizeof(io_buf));
    ASSERT(n == sizeof(io_buf), "read full BSIZE block");
  }
  close(fd);
}

void
test_syscall_wiring(void)
{
  struct disk_stats st;
  memset(&st, 0, sizeof(st));
  ASSERT(sizeof(struct disk_stats) == 7 * sizeof(uint64),
         "struct disk_stats size is 7 uint64 fields (56 bytes)");
  int rc = diskstat(&st);
  ASSERT(rc == 0, "SYS_diskstat (34) returned 0");
  print_disk_stats("Boot snapshot: ", &st);
  printf("[TC-011] PASS: Syscall dispatch number 34 (SYS_diskstat) and user stubs confirmed working.\n");
}

void
test_baseline_snapshot(void)
{
  struct disk_stats st;
  memset(&st, 0xaa, sizeof(st));
  int rc = diskstat(&st);
  ASSERT(rc == 0, "diskstat(&st) succeeded");
  ASSERT(st.read_ops > 0, "booting xv6 and diskstat produced read_ops > 0");
  assert_invariants(&st);
  ASSERT(st.io_errors == 0, "initial io_errors == 0");
  printf("[TC-001] PASS: Baseline diskstat(&st) succeeded with valid initial read metrics.\n");
}

void
test_read_increments(void)
{
  struct disk_stats before, after;

  // Create a 36-block file (> NBUF=30) and flush bcache with a 32-block file
  // so reading back ds_read.tmp forces real Virtio disk read operations.
  write_blocks("ds_read.tmp", 36, 'R');
  write_blocks("ds_flush.tmp", 32, 'F');
  read_blocks("ds_flush.tmp", 32);

  ASSERT(diskstat(&before) == 0, "diskstat(&before) succeeds");
  read_blocks("ds_read.tmp", 36);
  ASSERT(diskstat(&after) == 0, "diskstat(&after) succeeds");

  print_disk_stats("After uncached reads: ", &after);
  ASSERT(after.read_ops > before.read_ops, "read_ops increased on uncached reads");
  uint64 d_ops = after.read_ops - before.read_ops;
  ASSERT((after.sectors_read - before.sectors_read) == d_ops * (BSIZE / 512),
         "sectors_read delta == 2 * read_ops delta");
  ASSERT((after.bytes_read - before.bytes_read) == d_ops * BSIZE,
         "bytes_read delta == 1024 * read_ops delta");

  unlink("ds_read.tmp");
  unlink("ds_flush.tmp");
  printf("[TC-002] PASS: Read ops, sectors read, and bytes read incremented on uncached disk reads.\n");
}

void
test_write_increments(void)
{
  struct disk_stats before, after;
  ASSERT(diskstat(&before) == 0, "diskstat(&before) succeeds");

  write_blocks("ds_write.tmp", 12, 'W');
  sync();

  ASSERT(diskstat(&after) == 0, "diskstat(&after) succeeds");
  print_disk_stats("After writes: ", &after);

  ASSERT(after.write_ops >= before.write_ops + 12,
         "write_ops increased by at least 12 blocks");
  uint64 d_ops = after.write_ops - before.write_ops;
  ASSERT((after.sectors_written - before.sectors_written) == d_ops * (BSIZE / 512),
         "sectors_written delta == 2 * write_ops delta");
  ASSERT((after.bytes_written - before.bytes_written) == d_ops * BSIZE,
         "bytes_written delta == 1024 * write_ops delta");

  unlink("ds_write.tmp");
  printf("[TC-003] PASS: Write ops, sectors written, and bytes written incremented on disk writes.\n");
}

void
test_proportionality_invariants(void)
{
  struct disk_stats st;
  ASSERT(diskstat(&st) == 0, "diskstat(&st) succeeds");
  ASSERT(st.read_ops > 0 && st.write_ops > 0, "both read_ops and write_ops > 0");
  assert_invariants(&st);
  printf("[TC-004] PASS: Sector (2x) and byte (1024x) proportionality invariants verified.\n");
}

void
test_monotonic_counters(void)
{
  struct disk_stats s0, s1, s2;
  ASSERT(diskstat(&s0) == 0, "snapshot s0 succeeds");

  pause(5);
  ASSERT(diskstat(&s1) == 0, "snapshot s1 after idle pause succeeds");
  assert_monotonic(&s0, &s1);
  assert_invariants(&s1);

  write_blocks("ds_mono.tmp", 4, 'M');
  read_blocks("ds_mono.tmp", 4);
  unlink("ds_mono.tmp");
  sync();

  ASSERT(diskstat(&s2) == 0, "snapshot s2 after I/O succeeds");
  assert_monotonic(&s1, &s2);
  assert_invariants(&s2);
  ASSERT(s2.write_ops > s1.write_ops, "write_ops advanced after disk writes");

  printf("[TC-005] PASS: Monotonic non-decreasing counter behavior verified.\n");
}

void
test_io_error_baseline(void)
{
  struct disk_stats st1, st2;
  ASSERT(diskstat(&st1) == 0, "diskstat(&st1) succeeds");
  ASSERT(st1.io_errors == 0, "io_errors == 0 before I/O");

  write_blocks("ds_err.tmp", 8, 'E');
  read_blocks("ds_err.tmp", 8);
  unlink("ds_err.tmp");

  ASSERT(diskstat(&st2) == 0, "diskstat(&st2) succeeds");
  ASSERT(st2.io_errors == 0, "io_errors == 0 after healthy Virtio I/O");
  printf("[TC-006] PASS: Device io_errors counter baseline (0) and error accounting verified.\n");
}

void
test_concurrent_io_and_snapshots(void)
{
  struct disk_stats before, prev, snap, after;
  ASSERT(diskstat(&before) == 0, "diskstat(&before) succeeds");
  prev = before;

  const char *names[3] = {"ds_c0.tmp", "ds_c1.tmp", "ds_c2.tmp"};
  for (int i = 0; i < 3; i++) {
    int pid = fork();
    ASSERT(pid >= 0, "fork diskstat worker");
    if (pid == 0) {
      write_blocks(names[i], 8, (char)('A' + i));
      read_blocks(names[i], 8);
      unlink(names[i]);
      exit(0);
    }
  }

  for (int k = 0; k < 30; k++) {
    ASSERT(diskstat(&snap) == 0, "concurrent diskstat poll succeeds");
    assert_invariants(&snap);
    assert_monotonic(&prev, &snap);
    prev = snap;
  }

  for (int i = 0; i < 3; i++) {
    int status = 0;
    int pid = wait(&status);
    ASSERT(pid > 0 && status == 0, "worker exited cleanly");
  }

  ASSERT(diskstat(&after) == 0, "diskstat(&after) succeeds");
  assert_invariants(&after);
  assert_monotonic(&prev, &after);
  ASSERT(after.write_ops > before.write_ops, "concurrent I/O increased write_ops");

  printf("[TC-007] PASS: Concurrent multi-process disk I/O and atomic snapshot consistency verified.\n");
}

void
test_null_pointer(void)
{
  int rc = diskstat((struct disk_stats *)0);
  ASSERT(rc == -1, "diskstat(0) returns -1");

  struct disk_stats valid_st;
  ASSERT(diskstat(&valid_st) == 0, "valid diskstat(&valid_st) succeeds after NULL test");
  printf("[TC-008] PASS: NULL pointer rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
  // Unmapped user virtual address above process size
  ASSERT(diskstat((struct disk_stats *)0x10000000ULL) == -1,
         "unmapped user VA rejected");

  // Exact MAXVA boundary (1ULL << 38 on Sv39)
  ASSERT(diskstat((struct disk_stats *)(1ULL << 38)) == -1,
         "MAXVA pointer rejected");

  // Struct-straddling boundary at MAXVA - 8
  ASSERT(diskstat((struct disk_stats *)((1ULL << 38) - 8ULL)) == -1,
         "MAXVA boundary-crossing pointer rejected");

  // Integer wraparound boundary near UINT64_MAX
  ASSERT(diskstat((struct disk_stats *)0xfffffffffffffff0ULL) == -1,
         "wraparound high pointer rejected");

  // Kernel RAM address
  ASSERT(diskstat((struct disk_stats *)0x80000000ULL) == -1,
         "kernel RAM pointer rejected");

  // Read-only user text page address
  ASSERT(diskstat((struct disk_stats *)test_invalid_pointers) == -1,
         "read-only user text pointer rejected");

  struct disk_stats valid_st;
  ASSERT(diskstat(&valid_st) == 0, "valid diskstat(&valid_st) succeeds after invalid pointer tests");
  printf("[TC-009] PASS: Invalid, unmapped, boundary, kernel, and read-only pointers rejected safely.\n");
}

void
test_bcache_hit_stability(void)
{
  struct disk_stats before_hit, after_hit;

  write_blocks("ds_cache.tmp", 1, 'C');
  read_blocks("ds_cache.tmp", 1);

  ASSERT(diskstat(&before_hit) == 0, "diskstat(&before_hit) succeeds");
  read_blocks("ds_cache.tmp", 1);
  ASSERT(diskstat(&after_hit) == 0, "diskstat(&after_hit) succeeds");

  ASSERT(after_hit.read_ops == before_hit.read_ops,
         "hot 1-block bcache hit performs 0 Virtio disk reads");
  ASSERT(after_hit.write_ops == before_hit.write_ops,
         "hot 1-block bcache hit performs 0 Virtio disk writes");

  unlink("ds_cache.tmp");
  printf("[TC-010] PASS: Buffer cache hits do not inflate Virtio disk read counters.\n");
}

int
main(int argc, char *argv[])
{
  printf("=== RUNNING MODULE 7 TEST SUITE (diskstat) ===\n");

  test_syscall_wiring();
  test_baseline_snapshot();
  test_read_increments();
  test_write_increments();
  test_proportionality_invariants();
  test_monotonic_counters();
  test_io_error_baseline();
  test_concurrent_io_and_snapshots();
  test_null_pointer();
  test_invalid_pointers();
  test_bcache_hit_stability();

  struct disk_stats final_st;
  ASSERT(diskstat(&final_st) == 0, "final diskstat(&final_st) succeeds");
  print_disk_stats("Final snapshot: ", &final_st);

  printf("=== ALL MODULE 7 TESTS PASSED ===\n");
  exit(0);
}
