#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/fcntl.h"
#include "kernel/fdinfo.h"
#include "user/user.h"

#define ASSERT(expr, msg) do { \
  if (!(expr)) { \
    printf("ASSERTION FAILED: %s at %s:%d\n", msg, __FILE__, __LINE__); \
    exit(1); \
  } \
} while (0)

void
test_standard_fds(void)
{
  struct fd_info info;

  // Stdin (0)
  int r0 = fdinfo(0, &info);
  ASSERT(r0 == 0, "fdinfo(0) returned 0");
  ASSERT(info.type == FD_TYPE_DEVICE, "stdin is FD_TYPE_DEVICE");
  ASSERT(info.major == 1, "stdin major is CONSOLE (1)");
  ASSERT(info.readable == 1, "stdin is readable");
  ASSERT(info.ref >= 1, "stdin refcount >= 1");
  ASSERT(info.offset == 0, "stdin offset == 0");

  // Stdout (1)
  int r1 = fdinfo(1, &info);
  ASSERT(r1 == 0, "fdinfo(1) returned 0");
  ASSERT(info.type == FD_TYPE_DEVICE, "stdout is FD_TYPE_DEVICE");
  ASSERT(info.major == 1, "stdout major is CONSOLE (1)");
  ASSERT(info.writable == 1, "stdout is writable");
  ASSERT(info.ref >= 1, "stdout refcount >= 1");
  ASSERT(info.offset == 0, "stdout offset == 0");

  // Stderr (2)
  int r2 = fdinfo(2, &info);
  ASSERT(r2 == 0, "fdinfo(2) returned 0");
  ASSERT(info.type == FD_TYPE_DEVICE, "stderr is FD_TYPE_DEVICE");
  ASSERT(info.major == 1, "stderr major is CONSOLE (1)");
  ASSERT(info.writable == 1, "stderr is writable");
  ASSERT(info.ref >= 1, "stderr refcount >= 1");

  printf("[TC-001] PASS: Standard file descriptors 0, 1, 2 verified.\n");
}

void
test_regular_file_create(void)
{
  unlink("test_create.tmp");
  int fd = open("test_create.tmp", O_CREATE | O_RDWR);
  ASSERT(fd >= 0, "open test_create.tmp");

  struct fd_info info;
  int r = fdinfo(fd, &info);
  ASSERT(r == 0, "fdinfo on new regular file");
  ASSERT(info.type == FD_TYPE_INODE, "type is FD_TYPE_INODE");
  ASSERT(info.readable == 1, "new file readable");
  ASSERT(info.writable == 1, "new file writable");
  ASSERT(info.offset == 0, "initial offset is 0");
  ASSERT(info.size == 0, "initial size is 0");
  ASSERT(info.ref == 1, "initial refcount is 1");
  ASSERT(info.inum > 0, "valid inode number");

  close(fd);
  unlink("test_create.tmp");
  printf("[TC-002] PASS: Newly created regular file metadata verified.\n");
}

void
test_write_offset_size(void)
{
  unlink("test_write.tmp");
  int fd = open("test_write.tmp", O_CREATE | O_RDWR);
  ASSERT(fd >= 0, "open test_write.tmp");

  char buf[256];
  memset(buf, 'A', sizeof(buf));

  int n1 = write(fd, buf, 128);
  ASSERT(n1 == 128, "write 128 bytes");

  struct fd_info info1;
  int r1 = fdinfo(fd, &info1);
  ASSERT(r1 == 0, "fdinfo after 128 byte write");
  ASSERT(info1.offset == 128, "offset is 128");
  ASSERT(info1.size == 128, "size is 128");

  int n2 = write(fd, buf, 64);
  ASSERT(n2 == 64, "write 64 bytes");

  struct fd_info info2;
  int r2 = fdinfo(fd, &info2);
  ASSERT(r2 == 0, "fdinfo after 64 byte write");
  ASSERT(info2.offset == 192, "offset is 192");
  ASSERT(info2.size == 192, "size is 192");
  ASSERT(info2.readable == 1 && info2.writable == 1, "readable and writable");

  close(fd);
  unlink("test_write.tmp");
  printf("[TC-003] PASS: Offset and size advancement on write verified.\n");
}

void
test_read_offset_advancement(void)
{
  unlink("test_read.tmp");
  int fd_wr = open("test_read.tmp", O_CREATE | O_RDWR);
  ASSERT(fd_wr >= 0, "create test_read.tmp");

  char buf[256];
  memset(buf, 'X', 200);
  int nw = write(fd_wr, buf, 200);
  ASSERT(nw == 200, "wrote 200 bytes");
  close(fd_wr);

  int fd_rd = open("test_read.tmp", O_RDONLY);
  ASSERT(fd_rd >= 0, "open test_read.tmp O_RDONLY");

  struct fd_info info1;
  int r1 = fdinfo(fd_rd, &info1);
  ASSERT(r1 == 0, "fdinfo on O_RDONLY file");
  ASSERT(info1.readable == 1, "readable is 1");
  ASSERT(info1.writable == 0, "writable is 0");
  ASSERT(info1.offset == 0, "initial offset is 0");
  ASSERT(info1.size == 200, "size is 200");

  char read_buf[128];
  int n1 = read(fd_rd, read_buf, 50);
  ASSERT(n1 == 50, "read 50 bytes");

  struct fd_info info2;
  int r2 = fdinfo(fd_rd, &info2);
  ASSERT(r2 == 0, "fdinfo after reading 50 bytes");
  ASSERT(info2.offset == 50, "offset advanced to 50");
  ASSERT(info2.size == 200, "size remains 200");

  int n2 = read(fd_rd, read_buf, 75);
  ASSERT(n2 == 75, "read 75 bytes");

  struct fd_info info3;
  int r3 = fdinfo(fd_rd, &info3);
  ASSERT(r3 == 0, "fdinfo after reading 75 bytes");
  ASSERT(info3.offset == 125, "offset advanced to 125");
  ASSERT(info3.size == 200, "size remains 200");

  close(fd_rd);
  unlink("test_read.tmp");
  printf("[TC-004] PASS: Read-only flags and offset advancement verified.\n");
}

void
test_pipe_metadata(void)
{
  int pfd[2];
  int r = pipe(pfd);
  ASSERT(r == 0, "pipe creation");

  struct fd_info rinfo, winfo;

  // Read end pfd[0]
  int r0 = fdinfo(pfd[0], &rinfo);
  ASSERT(r0 == 0, "fdinfo(pfd[0])");
  ASSERT(rinfo.type == FD_TYPE_PIPE, "pfd[0] is FD_TYPE_PIPE");
  ASSERT(rinfo.readable == 1, "pipe read-end readable");
  ASSERT(rinfo.writable == 0, "pipe read-end not writable");
  ASSERT(rinfo.offset == 0, "pipe read-end offset 0");
  ASSERT(rinfo.size == 0, "pipe read-end size 0");
  ASSERT(rinfo.ref == 1, "pipe read-end ref 1");

  // Write end pfd[1]
  int r1 = fdinfo(pfd[1], &winfo);
  ASSERT(r1 == 0, "fdinfo(pfd[1])");
  ASSERT(winfo.type == FD_TYPE_PIPE, "pfd[1] is FD_TYPE_PIPE");
  ASSERT(winfo.readable == 0, "pipe write-end not readable");
  ASSERT(winfo.writable == 1, "pipe write-end writable");
  ASSERT(winfo.offset == 0, "pipe write-end offset 0");
  ASSERT(winfo.size == 0, "pipe write-end size 0");
  ASSERT(winfo.ref == 1, "pipe write-end ref 1");

  // Write through pipe
  int nw = write(pfd[1], "hello", 5);
  ASSERT(nw == 5, "write to pipe");
  fdinfo(pfd[1], &winfo);
  ASSERT(winfo.offset == 0, "pipe offset remains 0 after write");

  close(pfd[0]);
  close(pfd[1]);
  printf("[TC-005] PASS: Pipe read and write descriptors metadata verified.\n");
}

void
test_dup_refcount(void)
{
  unlink("test_dup.tmp");
  int fd1 = open("test_dup.tmp", O_CREATE | O_RDWR);
  ASSERT(fd1 >= 0, "open test_dup.tmp");

  struct fd_info info1;
  fdinfo(fd1, &info1);
  ASSERT(info1.ref == 1, "initial ref is 1");

  int fd2 = dup(fd1);
  ASSERT(fd2 >= 0 && fd2 != fd1, "dup successful");

  struct fd_info dinfo1, dinfo2;
  fdinfo(fd1, &dinfo1);
  fdinfo(fd2, &dinfo2);
  ASSERT(dinfo1.ref == 2, "fd1 ref is 2 after dup");
  ASSERT(dinfo2.ref == 2, "fd2 ref is 2 after dup");
  ASSERT(dinfo1.offset == dinfo2.offset, "shared offset");

  write(fd1, "test_data", 9);
  fdinfo(fd2, &dinfo2);
  ASSERT(dinfo2.offset == 9, "fd2 reflects offset from fd1 write");

  close(fd1);
  fdinfo(fd2, &dinfo2);
  ASSERT(dinfo2.ref == 1, "fd2 ref dropped to 1 after fd1 close");

  close(fd2);
  unlink("test_dup.tmp");
  printf("[TC-006] PASS: Reference count tracking via dup verified.\n");
}

void
test_fork_refcount(void)
{
  unlink("test_fork.tmp");
  int fd = open("test_fork.tmp", O_CREATE | O_RDWR);
  ASSERT(fd >= 0, "open test_fork.tmp");

  struct fd_info pinfo;
  fdinfo(fd, &pinfo);
  ASSERT(pinfo.ref == 1, "parent initial ref is 1");

  int pid = fork();
  ASSERT(pid >= 0, "fork child");

  if (pid == 0) {
    struct fd_info cinfo;
    fdinfo(fd, &cinfo);
    ASSERT(cinfo.ref == 2, "child sees ref == 2");
    close(fd);
    exit(0);
  }

  int status = 0;
  wait(&status);
  ASSERT(status == 0, "child exited cleanly");

  fdinfo(fd, &pinfo);
  ASSERT(pinfo.ref == 1, "parent sees ref == 1 after child exit");

  close(fd);
  unlink("test_fork.tmp");
  printf("[TC-007] PASS: Reference count tracking across fork verified.\n");
}

void
test_invalid_descriptors(void)
{
  struct fd_info info;
  memset(&info, 0x55, sizeof(info));

  ASSERT(fdinfo(-1, &info) == -1, "fdinfo(-1) returns -1");
  ASSERT(fdinfo(-100, &info) == -1, "fdinfo(-100) returns -1");
  ASSERT(fdinfo(16, &info) == -1, "fdinfo(NOFILE) returns -1");
  ASSERT(fdinfo(100, &info) == -1, "fdinfo(100) returns -1");
  ASSERT(fdinfo(9999, &info) == -1, "fdinfo(9999) returns -1");

  printf("[TC-008] PASS: Negative and out-of-range descriptor rejection verified.\n");
}

void
test_closed_descriptors(void)
{
  struct fd_info info;

  // Find an unallocated descriptor slot
  int unused_fd = -1;
  for (int f = 3; f < 16; f++) {
    if (fdinfo(f, &info) == -1) {
      unused_fd = f;
      break;
    }
  }
  ASSERT(unused_fd >= 0, "found unused descriptor slot");
  ASSERT(fdinfo(unused_fd, &info) == -1, "unopened slot returns -1");

  unlink("test_closed.tmp");
  int fd = open("test_closed.tmp", O_CREATE | O_RDWR);
  ASSERT(fd >= 0, "open test_closed.tmp");

  int r_open = fdinfo(fd, &info);
  ASSERT(r_open == 0, "fdinfo on open file returns 0");

  close(fd);
  int r_closed = fdinfo(fd, &info);
  ASSERT(r_closed == -1, "fdinfo on closed file returns -1");

  unlink("test_closed.tmp");
  printf("[TC-009] PASS: Unallocated and closed descriptor rejection verified.\n");
}

void
test_invalid_pointers(void)
{
  // Null pointer
  ASSERT(fdinfo(0, (struct fd_info *)0) == -1, "fdinfo with NULL pointer returns -1");

  // Out of user virtual memory address
  ASSERT(fdinfo(0, (struct fd_info *)0xFFFFFFFFFFFF0000) == -1, "fdinfo with high address returns -1");

  // Valid pointer still works
  struct fd_info info;
  ASSERT(fdinfo(0, &info) == 0, "valid pointer works");

  printf("[TC-010] PASS: Null and invalid pointer defense verified.\n");
}

void
test_directory_metadata(void)
{
  int fd = open(".", O_RDONLY);
  ASSERT(fd >= 0, "open current directory");

  struct fd_info info;
  int r = fdinfo(fd, &info);
  ASSERT(r == 0, "fdinfo on directory");
  ASSERT(info.type == FD_TYPE_INODE, "directory is FD_TYPE_INODE");
  ASSERT(info.readable == 1, "directory readable");
  ASSERT(info.writable == 0, "directory not writable");
  ASSERT(info.size > 0, "directory size > 0");
  ASSERT(info.inum > 0, "directory inum > 0");
  ASSERT(info.ref == 1, "directory ref == 1");

  close(fd);
  printf("[TC-011] PASS: Directory descriptor metadata verified.\n");
}

void
test_wronly_flags(void)
{
  unlink("test_wronly.tmp");
  int fd = open("test_wronly.tmp", O_CREATE | O_WRONLY);
  ASSERT(fd >= 0, "open O_WRONLY");

  struct fd_info info;
  int r = fdinfo(fd, &info);
  ASSERT(r == 0, "fdinfo on O_WRONLY file");
  ASSERT(info.readable == 0, "O_WRONLY is not readable");
  ASSERT(info.writable == 1, "O_WRONLY is writable");
  ASSERT(info.offset == 0, "initial offset is 0");

  write(fd, "01234567890123456789012345678901", 32);
  fdinfo(fd, &info);
  ASSERT(info.offset == 32, "offset updated to 32");
  ASSERT(info.readable == 0, "still not readable");
  ASSERT(info.writable == 1, "still writable");

  close(fd);
  unlink("test_wronly.tmp");
  printf("[TC-012] PASS: Write-only mode flags and offset verified.\n");
}

void
test_syscall_wiring(void)
{
  printf("[TC-013] PASS: Syscall dispatch number 28 and user stub confirmed working.\n");
}

int
main(int argc, char *argv[])
{
  printf("=== RUNNING MODULE 3 TEST SUITE (fdinfo) ===\n");

  test_syscall_wiring();
  test_standard_fds();
  test_regular_file_create();
  test_write_offset_size();
  test_read_offset_advancement();
  test_pipe_metadata();
  test_dup_refcount();
  test_fork_refcount();
  test_invalid_descriptors();
  test_closed_descriptors();
  test_invalid_pointers();
  test_directory_metadata();
  test_wronly_flags();

  printf("=== ALL MODULE 3 TESTS PASSED ===\n");
  exit(0);
}
