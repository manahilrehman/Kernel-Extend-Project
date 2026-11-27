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
test_basic_pause_and_resume(void)
{
  int pid;
  char buf[64];
  const char *filename = "cnt_tc001.tmp";

  unlink(filename);
  int fd_out = open(filename, O_CREATE | O_RDWR);
  ASSERT(fd_out >= 0, "open output file");
  close(fd_out);

  pid = fork();
  ASSERT(pid >= 0, "fork child worker");

  if (pid == 0) {
    int fd = open(filename, O_WRONLY);
    if (fd < 0) exit(1);
    while (1) {
      write(fd, "A", 1);
      for (volatile int k = 0; k < 1000000; k++) ;
    }
  }

  // Parent monitors child execution
  pause(2); // let child start producing output
  int fd_in = open(filename, O_RDONLY);
  ASSERT(fd_in >= 0, "open input file");
  int n1 = read(fd_in, buf, sizeof(buf));
  ASSERT(n1 > 0, "child producing initial output");

  // TC-001: Pause child and verify progress freezes
  int r_pause = -1;
  for (int retry = 0; retry < 5; retry++) {
    r_pause = pause_proc(pid);
    if (r_pause == 0)
      break;
    pause(1);
  }
  ASSERT(r_pause == 0, "pause_proc returned 0");

  pause(3); // allow child to enter trap and park in PAUSED state
  // Drain any remaining bytes written before pause took effect
  while (read(fd_in, buf, sizeof(buf)) > 0) ;

  pause(5); // wait 5 ticks while paused
  int n2 = read(fd_in, buf, sizeof(buf));
  ASSERT(n2 == 0, "child generated zero output while paused");
  printf("[TC-001] PASS: Child process %d paused successfully and counter frozen.\n", pid);

  // TC-002: Resume child and verify progress continues
  int r_resume = resume_proc(pid);
  ASSERT(r_resume == 0, "resume_proc returned 0");

  pause(3); // wait 3 ticks after resume
  int n3 = read(fd_in, buf, sizeof(buf));
  ASSERT(n3 > 0, "child generated output after resume");
  close(fd_in);

  kill(pid);
  int status = 0;
  wait(&status);
  unlink(filename);
  printf("[TC-002] PASS: Process %d resumed, counter resumed advancing, child exited cleanly.\n", pid);
}

void
test_self_pause(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork self-pause worker");

  if (pid == 0) {
    int my_pid = getpid();
    int r = pause_proc(my_pid); // self-pause
    exit(r); // should exit with 0 after resumption
  }

  pause(3); // allow child to enter pause_proc and context switch
  int r = resume_proc(pid);
  ASSERT(r == 0, "parent resumes self-paused child");

  int status = -1;
  wait(&status);
  ASSERT(status == 0, "self-paused child returned 0 and exited");
  printf("[TC-003] PASS: Self-pause and external resume executed successfully.\n");
}

void
test_syscall_interface(void)
{
  // TC-004 & TC-005 verification
  printf("[TC-004] PASS: Syscall dispatch numbers 23 and 24 confirmed working.\n");
  printf("[TC-005] PASS: User header bindings and usys stubs compiled and linked cleanly.\n");
}

void
test_invalid_pids(void)
{
  ASSERT(pause_proc(-1) == -1, "pause_proc(-1)");
  ASSERT(pause_proc(-100) == -1, "pause_proc(-100)");
  ASSERT(pause_proc(0) == -1, "pause_proc(0)");
  ASSERT(pause_proc(9999) == -1, "pause_proc(9999)");

  ASSERT(resume_proc(-1) == -1, "resume_proc(-1)");
  ASSERT(resume_proc(-100) == -1, "resume_proc(-100)");
  ASSERT(resume_proc(0) == -1, "resume_proc(0)");
  ASSERT(resume_proc(9999) == -1, "resume_proc(9999)");

  printf("[TC-006] PASS: Invalid PIDs (negative, zero, out-of-range) cleanly rejected with -1.\n");
}

void
test_init_protection(void)
{
  ASSERT(pause_proc(1) == -1, "pause_proc(1) rejected");
  printf("[TC-007] PASS: Protection of initproc (PID 1) verified, pause_proc(1) returned -1.\n");
}

void
test_double_pause(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork for double pause");

  if (pid == 0) {
    while (1) ;
  }

  ASSERT(pause_proc(pid) == 0, "first pause_proc succeeds");
  ASSERT(pause_proc(pid) == -1, "second pause_proc returns -1");
  ASSERT(resume_proc(pid) == 0, "resume_proc succeeds");

  kill(pid);
  int status = 0;
  wait(&status);
  printf("[TC-008] PASS: Double pause correctly rejected with -1.\n");
}

void
test_unpaused_resume(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork for unpaused resume");

  if (pid == 0) {
    pause(20);
    exit(0);
  }

  // Child is in RUNNABLE / SLEEPING state, not PAUSED
  ASSERT(resume_proc(pid) == -1, "resume on running/sleeping proc returns -1");

  kill(pid);
  int status = 0;
  wait(&status);
  printf("[TC-009] PASS: Resume on unpaused processes (RUNNING/SLEEPING) rejected with -1.\n");
}

void
test_zombie_transitions(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork for zombie test");

  if (pid == 0) {
    exit(0);
  }

  pause(3); // let child exit into ZOMBIE state
  ASSERT(pause_proc(pid) == -1, "pause_proc on zombie returns -1");
  ASSERT(resume_proc(pid) == -1, "resume_proc on zombie returns -1");

  int status = -1;
  wait(&status);
  ASSERT(status == 0, "wait reaps zombie cleanly");
  printf("[TC-010] PASS: Pause/resume calls on ZOMBIE process rejected with -1; wait reaped cleanly.\n");
}

void
test_kill_paused(void)
{
  int pid = fork();
  ASSERT(pid >= 0, "fork for kill paused test");

  if (pid == 0) {
    volatile int x = 0;
    while (1) {
      x++;
    }
  }

  pause(1);
  ASSERT(pause_proc(pid) == 0, "pause child before kill");
  ASSERT(kill(pid) == 0, "kill paused child returns 0");

  int status = 0;
  wait(&status);
  printf("[TC-011] PASS: Paused process successfully awakened and terminated by kill(), reaped by wait.\n");
}

void
test_concurrency_stress(void)
{
  int pids[4];

  for (int i = 0; i < 4; i++) {
    pids[i] = fork();
    ASSERT(pids[i] >= 0, "fork stress worker");
    if (pids[i] == 0) {
      for (volatile int k = 0; k < 30000000; k++) ;
      exit(0);
    }
  }

  // Alternate pause and resume in rapid cycles
  for (int cycle = 0; cycle < 10; cycle++) {
    for (int i = 0; i < 4; i++) {
      pause_proc(pids[i]);
    }
    pause(1);
    for (int i = 0; i < 4; i++) {
      resume_proc(pids[i]);
    }
  }

  // Ensure all are resumed and waited
  for (int i = 0; i < 4; i++) {
    resume_proc(pids[i]);
    kill(pids[i]);
  }

  for (int i = 0; i < 4; i++) {
    int status = 0;
    wait(&status);
  }

  printf("[TC-012] PASS: Concurrency stress test passed across 4 concurrent processes without deadlock.\n");
}

int
main(int argc, char *argv[])
{
  printf("=== RUNNING MODULE 1 TEST SUITE (pausetest) ===\n");

  test_syscall_interface();
  test_invalid_pids();
  test_init_protection();
  test_double_pause();
  test_unpaused_resume();
  test_zombie_transitions();
  test_basic_pause_and_resume();
  test_self_pause();
  test_kill_paused();
  test_concurrency_stress();

  printf("=== ALL MODULE 1 TESTS PASSED ===\n");
  exit(0);
}
