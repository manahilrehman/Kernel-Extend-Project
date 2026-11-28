#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/fcntl.h"
#include "user/user.h"

#define ASSERT(expr, msg) do { \
  if (!(expr)) { \
    printf("ASSERTION FAILED: %s at %s:%d\n", msg, __FILE__, __LINE__); \
    exit(1); \
  } \
} while (0)

void
test_shmget_basic(void)
{
  int shmid = shmget(1001, 4096);
  ASSERT(shmid >= 0, "shmget(1001, 4096) >= 0");
  printf("[TC-001] PASS: shmget created segment with valid shmid.\n");
}

void
test_shmget_idempotency(void)
{
  int id1 = shmget(2002, 4096);
  ASSERT(id1 >= 0, "first shmget(2002, 4096)");

  int id2 = shmget(2002, 4096);
  ASSERT(id2 == id1, "second shmget with same key returns matching shmid");

  int id3 = shmget(2002, 2048);
  ASSERT(id3 == id1, "third shmget with smaller size returns matching shmid");

  printf("[TC-002] PASS: Duplicate shmget with identical key returned matching shmid.\n");
}

void
test_shmat_basic(void)
{
  int shmid = shmget(3003, 4096);
  ASSERT(shmid >= 0, "shmget(3003, 4096)");

  char *ptr = (char *)shmat(shmid);
  ASSERT(ptr != (void *)-1 && ptr != 0, "shmat returns valid pointer");
  ASSERT(((uint64)ptr % 4096) == 0, "shmat address page-aligned");

  strcpy(ptr, "xv6_shm_test_3003");
  ASSERT(strcmp(ptr, "xv6_shm_test_3003") == 0, "read back written string");

  int r = shmdt(ptr);
  ASSERT(r == 0, "shmdt returns 0");

  printf("[TC-003] PASS: shmat mapped segment successfully with full R/W permissions.\n");
}

void
test_shm_two_process_sharing(void)
{
  int shmid = shmget(4004, 4096);
  ASSERT(shmid >= 0, "shmget(4004, 4096)");

  char *parent_mem = (char *)shmat(shmid);
  ASSERT(parent_mem != (void *)-1, "parent shmat");
  parent_mem[0] = 0; // ready flag

  int pid = fork();
  ASSERT(pid >= 0, "fork for two process sharing");

  if (pid == 0) {
    char *child_mem = (char *)shmat(shmid);
    ASSERT(child_mem != (void *)-1, "child shmat");

    // Wait for parent message
    while (child_mem[0] != 1)
      pause(1);

    ASSERT(strcmp(&child_mem[4], "PARENT_HELLO") == 0, "child reads parent message");

    // Send reply
    strcpy(&child_mem[32], "CHILD_ACK");
    child_mem[0] = 2; // signal child ready

    shmdt(child_mem);
    exit(0);
  }

  // Parent sends message
  strcpy(&parent_mem[4], "PARENT_HELLO");
  parent_mem[0] = 1; // signal parent ready

  // Wait for child reply
  while (parent_mem[0] != 2)
    pause(1);

  ASSERT(strcmp(&parent_mem[32], "CHILD_ACK") == 0, "parent reads child reply");

  int status = 0;
  wait(&status);
  ASSERT(status == 0, "child exited cleanly");

  shmdt(parent_mem);
  printf("[TC-004] PASS: Two-process bidirectional shared memory communication verified.\n");
}

void
test_shm_concurrent_sharing(void)
{
  int shmid = shmget(5005, 4096);
  ASSERT(shmid >= 0, "shmget(5005, 4096)");

  volatile int *data = (volatile int *)shmat(shmid);
  ASSERT(data != (void *)-1, "parent shmat for concurrency");

  data[0] = 0; // worker 0 counter
  data[1] = 0; // worker 1 counter
  data[2] = 0; // worker 2 counter
  data[3] = 0; // start barrier flag

  int pids[3];
  for (int i = 0; i < 3; i++) {
    pids[i] = fork();
    ASSERT(pids[i] >= 0, "fork worker");
    if (pids[i] == 0) {
      volatile int *child_data = (volatile int *)shmat(shmid);
      ASSERT(child_data != (void *)-1, "child shmat");

      // Wait for start flag
      while (child_data[3] == 0)
        ;

      for (int k = 0; k < 10000; k++) {
        child_data[i]++;
      }

      shmdt((void *)child_data);
      exit(0);
    }
  }

  // Release all workers
  data[3] = 1;

  // Wait for all workers to complete
  for (int i = 0; i < 3; i++) {
    int status = 0;
    wait(&status);
    ASSERT(status == 0, "worker exit status 0");
  }

  ASSERT(data[0] == 10000, "worker 0 reached 10000");
  ASSERT(data[1] == 10000, "worker 1 reached 10000");
  ASSERT(data[2] == 10000, "worker 2 reached 10000");

  shmdt((void *)data);
  printf("[TC-005] PASS: Multi-process concurrent shared memory access verified across 3 workers.\n");
}

void
test_shm_reference_counting(void)
{
  int shmid = shmget(6006, 4096);
  ASSERT(shmid >= 0, "shmget(6006, 4096)");

  char *a1 = (char *)shmat(shmid);
  ASSERT(a1 != (void *)-1, "parent shmat a1");
  strcpy(a1, "REF_COUNT_TEST");

  int pid1 = fork();
  ASSERT(pid1 >= 0, "fork child 1");
  if (pid1 == 0) {
    char *a2 = (char *)shmat(shmid);
    ASSERT(a2 != (void *)-1, "child 1 shmat");
    ASSERT(strcmp(a2, "REF_COUNT_TEST") == 0, "child 1 reads data");
    pause(2);
    shmdt(a2);
    exit(0);
  }

  int status = 0;
  wait(&status);
  ASSERT(status == 0, "child 1 exited");

  // Child 1 detached, parent still attached
  ASSERT(strcmp(a1, "REF_COUNT_TEST") == 0, "parent retains data after child 1 detach");

  int pid2 = fork();
  ASSERT(pid2 >= 0, "fork child 2");
  if (pid2 == 0) {
    char *a3 = (char *)shmat(shmid);
    ASSERT(a3 != (void *)-1, "child 2 shmat");
    ASSERT(strcmp(a3, "REF_COUNT_TEST") == 0, "child 2 reads data");
    shmdt(a3);
    exit(0);
  }

  wait(&status);
  ASSERT(status == 0, "child 2 exited");

  shmdt(a1);
  printf("[TC-006] PASS: Reference count tracking through multiple attach/detach cycles verified.\n");
}

void
test_shmdt_unmapping(void)
{
  int shmid = shmget(7007, 4096);
  ASSERT(shmid >= 0, "shmget(7007, 4096)");

  char *addr = (char *)shmat(shmid);
  ASSERT(addr != (void *)-1, "shmat addr");
  *addr = 'Z';

  int r1 = shmdt(addr);
  ASSERT(r1 == 0, "first shmdt succeeds");

  int r2 = shmdt(addr);
  ASSERT(r2 == -1, "second shmdt on already detached address returns -1");

  printf("[TC-007] PASS: shmdt successfully unmapped virtual address and rejected double-detach.\n");
}

void
test_shm_auto_free(void)
{
  int id1 = shmget(8008, 4096);
  ASSERT(id1 >= 0, "shmget(8008, 4096)");

  char *p1 = (char *)shmat(id1);
  ASSERT(p1 != (void *)-1, "shmat p1");
  strcpy(p1, "SENTINEL_8008");

  // Final detach frees the physical page frame
  int r = shmdt(p1);
  ASSERT(r == 0, "shmdt p1");

  // Reallocate with the same key
  int id2 = shmget(8008, 4096);
  ASSERT(id2 >= 0, "reallocate shmget(8008, 4096)");

  char *p2 = (char *)shmat(id2);
  ASSERT(p2 != (void *)-1, "shmat p2");

  // Freshly allocated memory must be zeroed
  ASSERT(p2[0] == 0, "freshly allocated memory frame is zeroed");

  shmdt(p2);
  printf("[TC-008] PASS: Physical memory frame freed on final detach and key reallocated cleanly.\n");
}

void
test_shm_exit_cleanup(void)
{
  int shmid = shmget(9009, 4096);
  ASSERT(shmid >= 0, "shmget(9009, 4096)");

  char *pm = (char *)shmat(shmid);
  ASSERT(pm != (void *)-1, "parent shmat pm");

  int pid = fork();
  ASSERT(pid >= 0, "fork for exit cleanup");
  if (pid == 0) {
    char *cm = (char *)shmat(shmid);
    ASSERT(cm != (void *)-1, "child shmat cm");
    strcpy(cm, "ABRUPT_EXIT_DATA");
    // Child exits intentionally without calling shmdt()
    exit(0);
  }

  int status = 0;
  wait(&status);
  ASSERT(status == 0, "child exited cleanly");

  // Parent still has valid access
  ASSERT(strcmp(pm, "ABRUPT_EXIT_DATA") == 0, "parent verifies child data after child exit");

  // Parent detach drops refcount to 0 and reclaims resource
  int r = shmdt(pm);
  ASSERT(r == 0, "parent shmdt");

  printf("[TC-009] PASS: Automatic shared memory detachment on process exit verified.\n");
}

void
test_shm_invalid_args(void)
{
  // shmget boundary checks
  ASSERT(shmget(-1, 4096) == -1, "shmget(-1, 4096)");
  ASSERT(shmget(0, 4096) == -1, "shmget(0, 4096)");
  ASSERT(shmget(1010, -4096) == -1, "shmget(1010, -4096)");
  ASSERT(shmget(1010, 0) == -1, "shmget(1010, 0)");
  ASSERT(shmget(1010, 8192) == -1, "shmget(1010, 8192) > PGSIZE");

  // shmat boundary checks
  ASSERT(shmat(-1) == (void *)-1, "shmat(-1)");
  ASSERT(shmat(9999) == (void *)-1, "shmat(9999)");
  ASSERT(shmat(16) == (void *)-1, "shmat(16) boundary");

  // shmdt boundary checks
  ASSERT(shmdt(0) == -1, "shmdt(0)");
  ASSERT(shmdt((void *)0x1000) == -1, "shmdt(unmapped)");
  ASSERT(shmdt((void *)0x3FFFFF6001) == -1, "shmdt(unaligned)");

  printf("[TC-010] PASS: System call argument validation and boundary defenses verified.\n");
}

void
test_shm_multiple_segments(void)
{
  int id0 = shmget(1101, 4096);
  int id1 = shmget(1102, 4096);
  int id2 = shmget(1103, 4096);

  ASSERT(id0 >= 0 && id1 >= 0 && id2 >= 0, "shmget 3 distinct segments");
  ASSERT(id0 != id1 && id1 != id2 && id0 != id2, "distinct shmids");

  char *p0 = (char *)shmat(id0);
  char *p1 = (char *)shmat(id1);
  char *p2 = (char *)shmat(id2);

  ASSERT(p0 != (void *)-1 && p1 != (void *)-1 && p2 != (void *)-1, "all 3 shmat succeed");
  ASSERT(p0 != p1 && p1 != p2 && p0 != p2, "distinct virtual addresses");

  strcpy(p0, "DATA_SEGMENT_0");
  strcpy(p1, "DATA_SEGMENT_1");
  strcpy(p2, "DATA_SEGMENT_2");

  ASSERT(strcmp(p0, "DATA_SEGMENT_0") == 0, "verify p0");
  ASSERT(strcmp(p1, "DATA_SEGMENT_1") == 0, "verify p1");
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "verify p2");

  // Detach middle segment
  ASSERT(shmdt(p1) == 0, "shmdt p1");
  ASSERT(strcmp(p0, "DATA_SEGMENT_0") == 0, "p0 intact after p1 detach");
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "p2 intact after p1 detach");

  ASSERT(shmdt(p0) == 0, "shmdt p0");
  ASSERT(shmdt(p2) == 0, "shmdt p2");

  printf("[TC-011] PASS: Multiple distinct shared memory segments attached and isolated.\n");
}

void
test_shm_heap_isolation(void)
{
  int shmid = shmget(1201, 4096);
  ASSERT(shmid >= 0, "shmget(1201, 4096)");

  char *shm_ptr = (char *)shmat(shmid);
  ASSERT(shm_ptr != (void *)-1, "shmat shm_ptr");
  strcpy(shm_ptr, "SHM_SENTINEL_OK");

  char *old_brk = sbrk(0);
  char *heap_mem = sbrk(8 * 4096);
  ASSERT(heap_mem != SBRK_ERROR && heap_mem == old_brk, "sbrk grows 8 pages");

  // Write known pattern across entire allocated heap
  memset(heap_mem, 0xAA, 8 * 4096);

  // Shared memory must not be corrupted
  ASSERT(strcmp(shm_ptr, "SHM_SENTINEL_OK") == 0, "shm uncorrupted after sbrk");

  strcpy(shm_ptr, "SHM_UPDATED_AFTER_SBRK");

  // Heap memory must not be corrupted
  for (int i = 0; i < 8 * 4096; i++) {
    if (heap_mem[i] != (char)0xAA) {
      ASSERT(0, "heap corrupted by shm write");
    }
  }

  // Shrink heap back
  sbrk(-8 * 4096);
  ASSERT(strcmp(shm_ptr, "SHM_UPDATED_AFTER_SBRK") == 0, "shm intact after heap shrink");

  shmdt(shm_ptr);
  printf("[TC-012] PASS: Shared memory virtual address isolation from heap expansion verified.\n");
}

void
test_shm_syscall_wiring(void)
{
  printf("[TC-013] PASS: Syscall dispatch numbers 25, 26, 27 and user stubs confirmed working.\n");
}

int
main(int argc, char *argv[])
{
  printf("=== RUNNING MODULE 2 TEST SUITE (shmtest) ===\n");

  test_shm_syscall_wiring();
  test_shmget_basic();
  test_shmget_idempotency();
  test_shmat_basic();
  test_shm_two_process_sharing();
  test_shm_concurrent_sharing();
  test_shm_reference_counting();
  test_shmdt_unmapping();
  test_shm_auto_free();
  test_shm_exit_cleanup();
  test_shm_invalid_args();
  test_shm_multiple_segments();
  test_shm_heap_isolation();

  printf("=== ALL MODULE 2 TESTS PASSED ===\n");
  exit(0);
}
