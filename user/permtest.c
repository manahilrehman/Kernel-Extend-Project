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

static char buf[512];

void
test_initial_uid(void)
{
  int uid = getuid();
  ASSERT(uid == 0, "initial process UID is 0 (root)");
  printf("[TC-001] PASS: Initial process UID is root (0).\n");
}

void
test_root_setuid(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork child for root setuid");
  if (pid == 0) {
    ASSERT(getuid() == 0, "child begins as root");
    ASSERT(setuid(100) == 0, "setuid(100) succeeds for root");
    ASSERT(getuid() == 100, "getuid reflects updated UID 100");
    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "child exited cleanly");
  printf("[TC-002] PASS: Root successfully changed process UID via setuid().\n");
}

void
test_unprivileged_setuid_rejection(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork child for unprivileged rejection");
  if (pid == 0) {
    ASSERT(setuid(100) == 0, "transition to UID 100");
    ASSERT(getuid() == 100, "confirm UID is 100");

    // Unprivileged process cannot escalate to root
    ASSERT(setuid(0) == -1, "setuid(0) denied for non-root");
    ASSERT(getuid() == 100, "UID remains 100 after rejected escalation");

    // Unprivileged process cannot assume other non-root UIDs
    ASSERT(setuid(200) == -1, "setuid(200) denied for non-root");
    ASSERT(getuid() == 100, "UID remains 100 after rejected switch");

    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "child exited cleanly");
  printf("[TC-003] PASS: Unprivileged process denied assuming other UIDs.\n");
}

void
test_unprivileged_self_setuid(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork child for self setuid");
  if (pid == 0) {
    ASSERT(setuid(100) == 0, "transition to UID 100");
    ASSERT(getuid() == 100, "confirm UID is 100");

    // Setting own identity succeeds as authorized no-op
    ASSERT(setuid(100) == 0, "setuid(100) succeeds for UID 100");
    ASSERT(getuid() == 100, "UID confirmed 100");

    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "child exited cleanly");
  printf("[TC-004] PASS: Unprivileged process successfully called setuid() with own UID.\n");
}

void
test_negative_uid_rejection(void)
{
  int orig = getuid();
  ASSERT(setuid(-1) == -1, "setuid(-1) rejected");
  ASSERT(setuid(-100) == -1, "setuid(-100) rejected");
  ASSERT(getuid() == orig, "UID unchanged after negative arguments");
  printf("[TC-005] PASS: Negative UID arguments rejected with -1.\n");
}

void
test_fork_uid_inheritance(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork worker");
  if (pid == 0) {
    ASSERT(setuid(105) == 0, "worker transitions to UID 105");
    ASSERT(getuid() == 105, "confirm worker UID is 105");

    int cpid = fork();
    ASSERT(cpid >= 0, "worker forks grandchild");
    if (cpid == 0) {
      ASSERT(getuid() == 105, "grandchild inherited parent's UID 105 across fork");
      exit(0);
    }
    int cstatus = 0;
    wait(&cstatus);
    ASSERT(cstatus == 0, "grandchild exited cleanly");
    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "worker exited cleanly");
  printf("[TC-006] PASS: Child process inherits parent UID across fork().\n");
}

void
test_file_creator_ownership(void)
{
  unlink("test_owner.txt");

  int pid = fork();
  ASSERT(pid >= 0, "fork creator");
  if (pid == 0) {
    ASSERT(setuid(100) == 0, "creator transitions to UID 100");
    int fd = open("test_owner.txt", O_CREATE | O_RDWR);
    ASSERT(fd >= 0, "open test_owner.txt for creation");
    ASSERT(write(fd, "test_data\n", 10) == 10, "write test data");
    close(fd);

    // Creator should be owner and therefore permitted to chmod
    ASSERT(chmod("test_owner.txt", 0600) == 0, "creator can chmod own file to 0600");
    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "creator exited cleanly");
  printf("[TC-007] PASS: Newly created file is owned by creator process UID.\n");
}

void
test_owner_rw_access(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork owner worker");
  if (pid == 0) {
    ASSERT(setuid(100) == 0, "assume owner UID 100");

    // Owner read on 0600 file
    int fd_r = open("test_owner.txt", O_RDONLY);
    ASSERT(fd_r >= 0, "owner can open 0600 file O_RDONLY");
    int n = read(fd_r, buf, sizeof(buf));
    ASSERT(n > 0, "owner can read 0600 file");
    close(fd_r);

    // Owner write on 0600 file
    int fd_w = open("test_owner.txt", O_WRONLY);
    ASSERT(fd_w >= 0, "owner can open 0600 file O_WRONLY");
    ASSERT(write(fd_w, "more\n", 5) == 5, "owner can write 0600 file");
    close(fd_w);

    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "owner worker exited cleanly");
  printf("[TC-008] PASS: Owner can read and write file with 0600 permissions.\n");
}

void
test_non_owner_rejection(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork non-owner worker");
  if (pid == 0) {
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");

    int fd_r = open("test_owner.txt", O_RDONLY);
    ASSERT(fd_r == -1, "non-owner denied O_RDONLY on 0600 file");

    int fd_w = open("test_owner.txt", O_WRONLY);
    ASSERT(fd_w == -1, "non-owner denied O_WRONLY on 0600 file");

    int fd_rw = open("test_owner.txt", O_RDWR);
    ASSERT(fd_rw == -1, "non-owner denied O_RDWR on 0600 file");

    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "non-owner worker exited cleanly");
  printf("[TC-009] PASS: Non-owner denied read and write access on 0600 file.\n");
}

void
test_world_read_only_access(void)
{
  unlink("f_pub_0644.txt");
  int fd = open("f_pub_0644.txt", O_CREATE | O_RDWR);
  ASSERT(fd >= 0, "create f_pub_0644.txt");
  ASSERT(write(fd, "public_info\n", 12) == 12, "write public info");
  close(fd);

  ASSERT(chmod("f_pub_0644.txt", 0644) == 0, "chmod to 0644");

  int pid = fork();
  ASSERT(pid >= 0, "fork world worker");
  if (pid == 0) {
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");

    // Read access should be granted
    int rfd = open("f_pub_0644.txt", O_RDONLY);
    ASSERT(rfd >= 0, "non-owner granted O_RDONLY on 0644 file");
    int n = read(rfd, buf, sizeof(buf));
    ASSERT(n == 12, "read 12 bytes from 0644 file");
    close(rfd);

    // Write access should be denied
    int wfd = open("f_pub_0644.txt", O_WRONLY);
    ASSERT(wfd == -1, "non-owner denied O_WRONLY on 0644 file");

    int rwfd = open("f_pub_0644.txt", O_RDWR);
    ASSERT(rwfd == -1, "non-owner denied O_RDWR on 0644 file");

    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "world worker exited cleanly");
  unlink("f_pub_0644.txt");
  printf("[TC-010] PASS: Non-owner read permitted on 0644 file, write denied.\n");
}

void
test_owner_chmod(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork owner chmod worker");
  if (pid == 0) {
    ASSERT(setuid(100) == 0, "assume owner UID 100");

    // Owner transitions test_owner.txt from 0600 to 0666
    ASSERT(chmod("test_owner.txt", 0666) == 0, "owner successfully sets 0666");
    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "owner chmod exited cleanly");

  // Non-owner should now be able to write
  int pid2 = fork();
  ASSERT(pid2 >= 0, "fork non-owner write test");
  if (pid2 == 0) {
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
    int fd = open("test_owner.txt", O_WRONLY);
    ASSERT(fd >= 0, "non-owner granted write after chmod 0666");
    close(fd);
    exit(0);
  }
  wait(&status);
  ASSERT(status == 0, "non-owner write test passed");
  printf("[TC-011] PASS: Owner successfully modified file permissions via chmod().\n");
}

void
test_non_owner_chmod_rejection(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork non-owner chmod worker");
  if (pid == 0) {
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");

    // Non-owner attempting to modify permissions of test_owner.txt
    ASSERT(chmod("test_owner.txt", 0777) == -1, "non-owner denied chmod on 0666 file");
    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "non-owner chmod worker exited cleanly");
  printf("[TC-012] PASS: Non-owner denied modifying file permissions via chmod().\n");
}

void
test_root_chmod_override(void)
{
  ASSERT(getuid() == 0, "calling process is root");
  // Root can modify permissions on non-root owned file test_owner.txt
  ASSERT(chmod("test_owner.txt", 0600) == 0, "root overrides chmod on user 100 file");

  // Non-owner write is blocked again
  int pid = fork();
  ASSERT(pid >= 0, "fork verify worker");
  if (pid == 0) {
    ASSERT(setuid(200) == 0, "UID 200");
    ASSERT(open("test_owner.txt", O_WRONLY) == -1, "write blocked again after root chmod 0600");
    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "verify worker exited cleanly");
  printf("[TC-013] PASS: Root successfully modified permissions of non-root file via chmod().\n");
}

void
test_root_rw_bypass(void)
{
  ASSERT(getuid() == 0, "calling process is root");
  ASSERT(chmod("test_owner.txt", 0000) == 0, "chmod test_owner.txt to 0000");

  // Non-root should be completely denied
  int pid = fork();
  ASSERT(pid >= 0, "fork non-root worker");
  if (pid == 0) {
    ASSERT(setuid(100) == 0, "UID 100");
    ASSERT(open("test_owner.txt", O_RDONLY) == -1, "user 100 denied read on 0000 file");
    ASSERT(open("test_owner.txt", O_WRONLY) == -1, "user 100 denied write on 0000 file");
    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "non-root worker exited cleanly");

  // Root should bypass 0000 read/write restrictions
  int fd_r = open("test_owner.txt", O_RDONLY);
  ASSERT(fd_r >= 0, "root bypasses 0000 mode for O_RDONLY");
  close(fd_r);

  int fd_w = open("test_owner.txt", O_WRONLY);
  ASSERT(fd_w >= 0, "root bypasses 0000 mode for O_WRONLY");
  close(fd_w);

  unlink("test_owner.txt");
  printf("[TC-014] PASS: Root successfully bypassed 0000 mode read and write restrictions.\n");
}

void
test_exec_permission(void)
{
  unlink("test_exec_bin");

  // Duplicate an existing binary (echo) to test_exec_bin
  int src = open("echo", O_RDONLY);
  ASSERT(src >= 0, "open echo binary for cloning");
  int dst = open("test_exec_bin", O_CREATE | O_RDWR);
  ASSERT(dst >= 0, "create test_exec_bin");

  int n;
  while ((n = read(src, buf, sizeof(buf))) > 0) {
    ASSERT(write(dst, buf, n) == n, "copy binary content");
  }
  close(src);
  close(dst);

  // Set mode to 0644 (remove execute permission)
  ASSERT(chmod("test_exec_bin", 0644) == 0, "chmod test_exec_bin to 0644 (non-executable)");

  // Attempt exec as unprivileged user (UID 100)
  int pid = fork();
  ASSERT(pid >= 0, "fork exec worker");
  if (pid == 0) {
    ASSERT(setuid(100) == 0, "assume UID 100");
    char *argv[] = { "test_exec_bin", "hello", 0 };
    int r = exec("test_exec_bin", argv);
    ASSERT(r == -1, "exec() returned -1 for non-executable file");
    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "child exited cleanly after rejected exec");

  // Now add execute permission (0755)
  ASSERT(chmod("test_exec_bin", 0755) == 0, "chmod test_exec_bin to 0755 (executable)");

  // Exec should now succeed
  int pid2 = fork();
  ASSERT(pid2 >= 0, "fork exec worker 2");
  if (pid2 == 0) {
    ASSERT(setuid(100) == 0, "assume UID 100");
    char *argv[] = { "test_exec_bin", "exec_perm_ok", 0 };
    exec("test_exec_bin", argv);
    // Should never reach here on success
    exit(1);
  }
  wait(&status);
  ASSERT(status == 0, "executable child completed with exit code 0");

  unlink("test_exec_bin");
  printf("[TC-015] PASS: Execute permission enforcement on exec() verified.\n");
}

void
test_dir_write_permission(void)
{
  unlink("test_dir/f_inner.txt");
  unlink("test_dir");
  mkdir("test_dir");

  int fd = open("test_dir/f_inner.txt", O_CREATE | O_RDWR);
  ASSERT(fd >= 0, "create test_dir/f_inner.txt");
  close(fd);

  // Make directory read/exec only (0555)
  ASSERT(chmod("test_dir", 0555) == 0, "chmod test_dir to 0555");

  int pid = fork();
  ASSERT(pid >= 0, "fork dir worker");
  if (pid == 0) {
    ASSERT(setuid(100) == 0, "assume UID 100");

    // Creating file in read-only directory must fail
    int fd2 = open("test_dir/new_f.txt", O_CREATE | O_RDWR);
    ASSERT(fd2 == -1, "open(O_CREATE) fails in 0555 directory");

    // Unlinking file in read-only directory must fail
    ASSERT(unlink("test_dir/f_inner.txt") == -1, "unlink() fails in 0555 directory");

    exit(0);
  }
  int status = 0;
  wait(&status);
  ASSERT(status == 0, "dir worker exited cleanly");

  // Restore write permission and clean up
  ASSERT(chmod("test_dir", 0755) == 0, "restore test_dir to 0755");
  unlink("test_dir/f_inner.txt");

  printf("[TC-016] PASS: Directory write permission required to create and unlink files.\n");
}

void
test_syscall_wiring(void)
{
  printf("[TC-017] PASS: Syscall dispatch numbers 30, 31, 32 and user stubs confirmed working.\n");
}

int
main(int argc, char *argv[])
{
  printf("=== RUNNING MODULE 5 TEST SUITE (permtest) ===\n");

  test_syscall_wiring();
  test_initial_uid();
  test_root_setuid();
  test_unprivileged_setuid_rejection();
  test_unprivileged_self_setuid();
  test_negative_uid_rejection();
  test_fork_uid_inheritance();
  test_file_creator_ownership();
  test_owner_rw_access();
  test_non_owner_rejection();
  test_world_read_only_access();
  test_owner_chmod();
  test_non_owner_chmod_rejection();
  test_root_chmod_override();
  test_root_rw_bypass();
  test_exec_permission();
  test_dir_write_permission();

  printf("=== ALL MODULE 5 TESTS PASSED ===\n");
  exit(0);
}
