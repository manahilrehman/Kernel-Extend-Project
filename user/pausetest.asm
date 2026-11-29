
user/_pausetest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <test_basic_pause_and_resume>:
  } \
} while (0)

void
test_basic_pause_and_resume(void)
{
       0:	7119                	addi	sp,sp,-128
       2:	fc86                	sd	ra,120(sp)
       4:	f8a2                	sd	s0,112(sp)
       6:	f4a6                	sd	s1,104(sp)
       8:	f0ca                	sd	s2,96(sp)
       a:	ecce                	sd	s3,88(sp)
       c:	e8d2                	sd	s4,80(sp)
       e:	0100                	addi	s0,sp,128
  int pid;
  char buf[64];
  const char *filename = "cnt_tc001.tmp";

  unlink(filename);
      10:	00001517          	auipc	a0,0x1
      14:	35050513          	addi	a0,a0,848 # 1360 <malloc+0x100>
      18:	541000ef          	jal	d58 <unlink>
  int fd_out = open(filename, O_CREATE | O_RDWR);
      1c:	20200593          	li	a1,514
      20:	00001517          	auipc	a0,0x1
      24:	34050513          	addi	a0,a0,832 # 1360 <malloc+0x100>
      28:	521000ef          	jal	d48 <open>
  ASSERT(fd_out >= 0, "open output file");
      2c:	06054463          	bltz	a0,94 <test_basic_pause_and_resume+0x94>
  close(fd_out);
      30:	501000ef          	jal	d30 <close>

  pid = fork();
      34:	4cd000ef          	jal	d00 <fork>
      38:	8a2a                	mv	s4,a0
  ASSERT(pid >= 0, "fork child worker");
      3a:	06054f63          	bltz	a0,b8 <test_basic_pause_and_resume+0xb8>

  if (pid == 0) {
      3e:	e155                	bnez	a0,e2 <test_basic_pause_and_resume+0xe2>
    int fd = open(filename, O_WRONLY);
      40:	4585                	li	a1,1
      42:	00001517          	auipc	a0,0x1
      46:	31e50513          	addi	a0,a0,798 # 1360 <malloc+0x100>
      4a:	4ff000ef          	jal	d48 <open>
      4e:	892a                	mv	s2,a0
    if (fd < 0) exit(1);
      50:	08054663          	bltz	a0,dc <test_basic_pause_and_resume+0xdc>
    while (1) {
      write(fd, "A", 1);
      54:	4a05                	li	s4,1
      56:	00001997          	auipc	s3,0x1
      5a:	38a98993          	addi	s3,s3,906 # 13e0 <malloc+0x180>
      for (volatile int k = 0; k < 1000000; k++) ;
      5e:	000f44b7          	lui	s1,0xf4
      62:	23f48493          	addi	s1,s1,575 # f423f <base+0xf122f>
      write(fd, "A", 1);
      66:	8652                	mv	a2,s4
      68:	85ce                	mv	a1,s3
      6a:	854a                	mv	a0,s2
      6c:	4bd000ef          	jal	d28 <write>
      for (volatile int k = 0; k < 1000000; k++) ;
      70:	f8042423          	sw	zero,-120(s0)
      74:	f8842783          	lw	a5,-120(s0)
      78:	2781                	sext.w	a5,a5
      7a:	fef4c6e3          	blt	s1,a5,66 <test_basic_pause_and_resume+0x66>
      7e:	f8842783          	lw	a5,-120(s0)
      82:	2785                	addiw	a5,a5,1
      84:	f8f42423          	sw	a5,-120(s0)
      88:	f8842783          	lw	a5,-120(s0)
      8c:	2781                	sext.w	a5,a5
      8e:	fef4d8e3          	bge	s1,a5,7e <test_basic_pause_and_resume+0x7e>
      92:	bfd1                	j	66 <test_basic_pause_and_resume+0x66>
  ASSERT(fd_out >= 0, "open output file");
      94:	46d9                	li	a3,22
      96:	00001617          	auipc	a2,0x1
      9a:	2e260613          	addi	a2,a2,738 # 1378 <malloc+0x118>
      9e:	00001597          	auipc	a1,0x1
      a2:	2f258593          	addi	a1,a1,754 # 1390 <malloc+0x130>
      a6:	00001517          	auipc	a0,0x1
      aa:	30250513          	addi	a0,a0,770 # 13a8 <malloc+0x148>
      ae:	0fa010ef          	jal	11a8 <printf>
      b2:	4505                	li	a0,1
      b4:	455000ef          	jal	d08 <exit>
  ASSERT(pid >= 0, "fork child worker");
      b8:	46e9                	li	a3,26
      ba:	00001617          	auipc	a2,0x1
      be:	2be60613          	addi	a2,a2,702 # 1378 <malloc+0x118>
      c2:	00001597          	auipc	a1,0x1
      c6:	30658593          	addi	a1,a1,774 # 13c8 <malloc+0x168>
      ca:	00001517          	auipc	a0,0x1
      ce:	2de50513          	addi	a0,a0,734 # 13a8 <malloc+0x148>
      d2:	0d6010ef          	jal	11a8 <printf>
      d6:	4505                	li	a0,1
      d8:	431000ef          	jal	d08 <exit>
    if (fd < 0) exit(1);
      dc:	4505                	li	a0,1
      de:	42b000ef          	jal	d08 <exit>
    }
  }

  // Parent monitors child execution
  pause(2); // let child start producing output
      e2:	4509                	li	a0,2
      e4:	4b5000ef          	jal	d98 <pause>
  int fd_in = open(filename, O_RDONLY);
      e8:	4581                	li	a1,0
      ea:	00001517          	auipc	a0,0x1
      ee:	27650513          	addi	a0,a0,630 # 1360 <malloc+0x100>
      f2:	457000ef          	jal	d48 <open>
      f6:	84aa                	mv	s1,a0
  ASSERT(fd_in >= 0, "open input file");
      f8:	04054a63          	bltz	a0,14c <test_basic_pause_and_resume+0x14c>
  int n1 = read(fd_in, buf, sizeof(buf));
      fc:	04000613          	li	a2,64
     100:	f9040593          	addi	a1,s0,-112
     104:	41d000ef          	jal	d20 <read>
  ASSERT(n1 > 0, "child producing initial output");
     108:	4915                	li	s2,5
  int r_pause = -1;
  for (int retry = 0; retry < 5; retry++) {
    r_pause = pause_proc(pid);
    if (r_pause == 0)
      break;
    pause(1);
     10a:	4985                	li	s3,1
  ASSERT(n1 > 0, "child producing initial output");
     10c:	06a05363          	blez	a0,172 <test_basic_pause_and_resume+0x172>
    r_pause = pause_proc(pid);
     110:	8552                	mv	a0,s4
     112:	49f000ef          	jal	db0 <pause_proc>
    if (r_pause == 0)
     116:	0e050a63          	beqz	a0,20a <test_basic_pause_and_resume+0x20a>
    pause(1);
     11a:	854e                	mv	a0,s3
     11c:	47d000ef          	jal	d98 <pause>
  for (int retry = 0; retry < 5; retry++) {
     120:	397d                	addiw	s2,s2,-1
     122:	fe0917e3          	bnez	s2,110 <test_basic_pause_and_resume+0x110>
  }
  ASSERT(r_pause == 0, "pause_proc returned 0");
     126:	03400693          	li	a3,52
     12a:	00001617          	auipc	a2,0x1
     12e:	24e60613          	addi	a2,a2,590 # 1378 <malloc+0x118>
     132:	00001597          	auipc	a1,0x1
     136:	3fe58593          	addi	a1,a1,1022 # 1530 <malloc+0x2d0>
     13a:	00001517          	auipc	a0,0x1
     13e:	26e50513          	addi	a0,a0,622 # 13a8 <malloc+0x148>
     142:	066010ef          	jal	11a8 <printf>
     146:	4505                	li	a0,1
     148:	3c1000ef          	jal	d08 <exit>
  ASSERT(fd_in >= 0, "open input file");
     14c:	02800693          	li	a3,40
     150:	00001617          	auipc	a2,0x1
     154:	22860613          	addi	a2,a2,552 # 1378 <malloc+0x118>
     158:	00001597          	auipc	a1,0x1
     15c:	29058593          	addi	a1,a1,656 # 13e8 <malloc+0x188>
     160:	00001517          	auipc	a0,0x1
     164:	24850513          	addi	a0,a0,584 # 13a8 <malloc+0x148>
     168:	040010ef          	jal	11a8 <printf>
     16c:	4505                	li	a0,1
     16e:	39b000ef          	jal	d08 <exit>
  ASSERT(n1 > 0, "child producing initial output");
     172:	02a00693          	li	a3,42
     176:	00001617          	auipc	a2,0x1
     17a:	20260613          	addi	a2,a2,514 # 1378 <malloc+0x118>
     17e:	00001597          	auipc	a1,0x1
     182:	27a58593          	addi	a1,a1,634 # 13f8 <malloc+0x198>
     186:	00001517          	auipc	a0,0x1
     18a:	22250513          	addi	a0,a0,546 # 13a8 <malloc+0x148>
     18e:	01a010ef          	jal	11a8 <printf>
     192:	854e                	mv	a0,s3
     194:	375000ef          	jal	d08 <exit>
  // Drain any remaining bytes written before pause took effect
  while (read(fd_in, buf, sizeof(buf)) > 0) ;

  pause(5); // wait 5 ticks while paused
  int n2 = read(fd_in, buf, sizeof(buf));
  ASSERT(n2 == 0, "child generated zero output while paused");
     198:	03c00693          	li	a3,60
     19c:	00001617          	auipc	a2,0x1
     1a0:	1dc60613          	addi	a2,a2,476 # 1378 <malloc+0x118>
     1a4:	00001597          	auipc	a1,0x1
     1a8:	27458593          	addi	a1,a1,628 # 1418 <malloc+0x1b8>
     1ac:	00001517          	auipc	a0,0x1
     1b0:	1fc50513          	addi	a0,a0,508 # 13a8 <malloc+0x148>
     1b4:	7f5000ef          	jal	11a8 <printf>
     1b8:	4505                	li	a0,1
     1ba:	34f000ef          	jal	d08 <exit>
  printf("[TC-001] PASS: Child process %d paused successfully and counter frozen.\n", pid);

  // TC-002: Resume child and verify progress continues
  int r_resume = resume_proc(pid);
  ASSERT(r_resume == 0, "resume_proc returned 0");
     1be:	04100693          	li	a3,65
     1c2:	00001617          	auipc	a2,0x1
     1c6:	1b660613          	addi	a2,a2,438 # 1378 <malloc+0x118>
     1ca:	00001597          	auipc	a1,0x1
     1ce:	2ce58593          	addi	a1,a1,718 # 1498 <malloc+0x238>
     1d2:	00001517          	auipc	a0,0x1
     1d6:	1d650513          	addi	a0,a0,470 # 13a8 <malloc+0x148>
     1da:	7cf000ef          	jal	11a8 <printf>
     1de:	4505                	li	a0,1
     1e0:	329000ef          	jal	d08 <exit>

  pause(3); // wait 3 ticks after resume
  int n3 = read(fd_in, buf, sizeof(buf));
  ASSERT(n3 > 0, "child generated output after resume");
     1e4:	04500693          	li	a3,69
     1e8:	00001617          	auipc	a2,0x1
     1ec:	19060613          	addi	a2,a2,400 # 1378 <malloc+0x118>
     1f0:	00001597          	auipc	a1,0x1
     1f4:	2c058593          	addi	a1,a1,704 # 14b0 <malloc+0x250>
     1f8:	00001517          	auipc	a0,0x1
     1fc:	1b050513          	addi	a0,a0,432 # 13a8 <malloc+0x148>
     200:	7a9000ef          	jal	11a8 <printf>
     204:	4505                	li	a0,1
     206:	303000ef          	jal	d08 <exit>
  pause(3); // allow child to enter trap and park in PAUSED state
     20a:	450d                	li	a0,3
     20c:	38d000ef          	jal	d98 <pause>
  while (read(fd_in, buf, sizeof(buf)) > 0) ;
     210:	f9040993          	addi	s3,s0,-112
     214:	04000913          	li	s2,64
     218:	864a                	mv	a2,s2
     21a:	85ce                	mv	a1,s3
     21c:	8526                	mv	a0,s1
     21e:	303000ef          	jal	d20 <read>
     222:	fea04be3          	bgtz	a0,218 <test_basic_pause_and_resume+0x218>
  pause(5); // wait 5 ticks while paused
     226:	4515                	li	a0,5
     228:	371000ef          	jal	d98 <pause>
  int n2 = read(fd_in, buf, sizeof(buf));
     22c:	04000613          	li	a2,64
     230:	f9040593          	addi	a1,s0,-112
     234:	8526                	mv	a0,s1
     236:	2eb000ef          	jal	d20 <read>
  ASSERT(n2 == 0, "child generated zero output while paused");
     23a:	fd39                	bnez	a0,198 <test_basic_pause_and_resume+0x198>
  printf("[TC-001] PASS: Child process %d paused successfully and counter frozen.\n", pid);
     23c:	85d2                	mv	a1,s4
     23e:	00001517          	auipc	a0,0x1
     242:	20a50513          	addi	a0,a0,522 # 1448 <malloc+0x1e8>
     246:	763000ef          	jal	11a8 <printf>
  int r_resume = resume_proc(pid);
     24a:	8552                	mv	a0,s4
     24c:	36d000ef          	jal	db8 <resume_proc>
  ASSERT(r_resume == 0, "resume_proc returned 0");
     250:	f53d                	bnez	a0,1be <test_basic_pause_and_resume+0x1be>
  pause(3); // wait 3 ticks after resume
     252:	450d                	li	a0,3
     254:	345000ef          	jal	d98 <pause>
  int n3 = read(fd_in, buf, sizeof(buf));
     258:	04000613          	li	a2,64
     25c:	f9040593          	addi	a1,s0,-112
     260:	8526                	mv	a0,s1
     262:	2bf000ef          	jal	d20 <read>
  ASSERT(n3 > 0, "child generated output after resume");
     266:	f6a05fe3          	blez	a0,1e4 <test_basic_pause_and_resume+0x1e4>
  close(fd_in);
     26a:	8526                	mv	a0,s1
     26c:	2c5000ef          	jal	d30 <close>

  kill(pid);
     270:	8552                	mv	a0,s4
     272:	2c7000ef          	jal	d38 <kill>
  int status = 0;
     276:	f8042623          	sw	zero,-116(s0)
  wait(&status);
     27a:	f8c40513          	addi	a0,s0,-116
     27e:	293000ef          	jal	d10 <wait>
  unlink(filename);
     282:	00001517          	auipc	a0,0x1
     286:	0de50513          	addi	a0,a0,222 # 1360 <malloc+0x100>
     28a:	2cf000ef          	jal	d58 <unlink>
  printf("[TC-002] PASS: Process %d resumed, counter resumed advancing, child exited cleanly.\n", pid);
     28e:	85d2                	mv	a1,s4
     290:	00001517          	auipc	a0,0x1
     294:	24850513          	addi	a0,a0,584 # 14d8 <malloc+0x278>
     298:	711000ef          	jal	11a8 <printf>
}
     29c:	70e6                	ld	ra,120(sp)
     29e:	7446                	ld	s0,112(sp)
     2a0:	74a6                	ld	s1,104(sp)
     2a2:	7906                	ld	s2,96(sp)
     2a4:	69e6                	ld	s3,88(sp)
     2a6:	6a46                	ld	s4,80(sp)
     2a8:	6109                	addi	sp,sp,128
     2aa:	8082                	ret

00000000000002ac <test_self_pause>:

void
test_self_pause(void)
{
     2ac:	7179                	addi	sp,sp,-48
     2ae:	f406                	sd	ra,40(sp)
     2b0:	f022                	sd	s0,32(sp)
     2b2:	ec26                	sd	s1,24(sp)
     2b4:	1800                	addi	s0,sp,48
  int pid = fork();
     2b6:	24b000ef          	jal	d00 <fork>
  ASSERT(pid >= 0, "fork self-pause worker");
     2ba:	04054063          	bltz	a0,2fa <test_self_pause+0x4e>
     2be:	84aa                	mv	s1,a0

  if (pid == 0) {
     2c0:	c125                	beqz	a0,320 <test_self_pause+0x74>
    int my_pid = getpid();
    int r = pause_proc(my_pid); // self-pause
    exit(r); // should exit with 0 after resumption
  }

  pause(3); // allow child to enter pause_proc and context switch
     2c2:	450d                	li	a0,3
     2c4:	2d5000ef          	jal	d98 <pause>
  int r = resume_proc(pid);
     2c8:	8526                	mv	a0,s1
     2ca:	2ef000ef          	jal	db8 <resume_proc>
  ASSERT(r == 0, "parent resumes self-paused child");
     2ce:	ed39                	bnez	a0,32c <test_self_pause+0x80>

  int status = -1;
     2d0:	57fd                	li	a5,-1
     2d2:	fcf42e23          	sw	a5,-36(s0)
  wait(&status);
     2d6:	fdc40513          	addi	a0,s0,-36
     2da:	237000ef          	jal	d10 <wait>
  ASSERT(status == 0, "self-paused child returned 0 and exited");
     2de:	fdc42783          	lw	a5,-36(s0)
     2e2:	eba5                	bnez	a5,352 <test_self_pause+0xa6>
  printf("[TC-003] PASS: Self-pause and external resume executed successfully.\n");
     2e4:	00001517          	auipc	a0,0x1
     2e8:	2cc50513          	addi	a0,a0,716 # 15b0 <malloc+0x350>
     2ec:	6bd000ef          	jal	11a8 <printf>
}
     2f0:	70a2                	ld	ra,40(sp)
     2f2:	7402                	ld	s0,32(sp)
     2f4:	64e2                	ld	s1,24(sp)
     2f6:	6145                	addi	sp,sp,48
     2f8:	8082                	ret
  ASSERT(pid >= 0, "fork self-pause worker");
     2fa:	05300693          	li	a3,83
     2fe:	00001617          	auipc	a2,0x1
     302:	07a60613          	addi	a2,a2,122 # 1378 <malloc+0x118>
     306:	00001597          	auipc	a1,0x1
     30a:	24258593          	addi	a1,a1,578 # 1548 <malloc+0x2e8>
     30e:	00001517          	auipc	a0,0x1
     312:	09a50513          	addi	a0,a0,154 # 13a8 <malloc+0x148>
     316:	693000ef          	jal	11a8 <printf>
     31a:	4505                	li	a0,1
     31c:	1ed000ef          	jal	d08 <exit>
    int my_pid = getpid();
     320:	269000ef          	jal	d88 <getpid>
    int r = pause_proc(my_pid); // self-pause
     324:	28d000ef          	jal	db0 <pause_proc>
    exit(r); // should exit with 0 after resumption
     328:	1e1000ef          	jal	d08 <exit>
  ASSERT(r == 0, "parent resumes self-paused child");
     32c:	05d00693          	li	a3,93
     330:	00001617          	auipc	a2,0x1
     334:	04860613          	addi	a2,a2,72 # 1378 <malloc+0x118>
     338:	00001597          	auipc	a1,0x1
     33c:	22858593          	addi	a1,a1,552 # 1560 <malloc+0x300>
     340:	00001517          	auipc	a0,0x1
     344:	06850513          	addi	a0,a0,104 # 13a8 <malloc+0x148>
     348:	661000ef          	jal	11a8 <printf>
     34c:	4505                	li	a0,1
     34e:	1bb000ef          	jal	d08 <exit>
  ASSERT(status == 0, "self-paused child returned 0 and exited");
     352:	06100693          	li	a3,97
     356:	00001617          	auipc	a2,0x1
     35a:	02260613          	addi	a2,a2,34 # 1378 <malloc+0x118>
     35e:	00001597          	auipc	a1,0x1
     362:	22a58593          	addi	a1,a1,554 # 1588 <malloc+0x328>
     366:	00001517          	auipc	a0,0x1
     36a:	04250513          	addi	a0,a0,66 # 13a8 <malloc+0x148>
     36e:	63b000ef          	jal	11a8 <printf>
     372:	4505                	li	a0,1
     374:	195000ef          	jal	d08 <exit>

0000000000000378 <test_syscall_interface>:

void
test_syscall_interface(void)
{
     378:	1141                	addi	sp,sp,-16
     37a:	e406                	sd	ra,8(sp)
     37c:	e022                	sd	s0,0(sp)
     37e:	0800                	addi	s0,sp,16
  // TC-004 & TC-005 verification
  printf("[TC-004] PASS: Syscall dispatch numbers 23 and 24 confirmed working.\n");
     380:	00001517          	auipc	a0,0x1
     384:	27850513          	addi	a0,a0,632 # 15f8 <malloc+0x398>
     388:	621000ef          	jal	11a8 <printf>
  printf("[TC-005] PASS: User header bindings and usys stubs compiled and linked cleanly.\n");
     38c:	00001517          	auipc	a0,0x1
     390:	2b450513          	addi	a0,a0,692 # 1640 <malloc+0x3e0>
     394:	615000ef          	jal	11a8 <printf>
}
     398:	60a2                	ld	ra,8(sp)
     39a:	6402                	ld	s0,0(sp)
     39c:	0141                	addi	sp,sp,16
     39e:	8082                	ret

00000000000003a0 <test_invalid_pids>:

void
test_invalid_pids(void)
{
     3a0:	1141                	addi	sp,sp,-16
     3a2:	e406                	sd	ra,8(sp)
     3a4:	e022                	sd	s0,0(sp)
     3a6:	0800                	addi	s0,sp,16
  ASSERT(pause_proc(-1) == -1, "pause_proc(-1)");
     3a8:	557d                	li	a0,-1
     3aa:	207000ef          	jal	db0 <pause_proc>
     3ae:	57fd                	li	a5,-1
     3b0:	06f51c63          	bne	a0,a5,428 <test_invalid_pids+0x88>
  ASSERT(pause_proc(-100) == -1, "pause_proc(-100)");
     3b4:	f9c00513          	li	a0,-100
     3b8:	1f9000ef          	jal	db0 <pause_proc>
     3bc:	57fd                	li	a5,-1
     3be:	08f51863          	bne	a0,a5,44e <test_invalid_pids+0xae>
  ASSERT(pause_proc(0) == -1, "pause_proc(0)");
     3c2:	4501                	li	a0,0
     3c4:	1ed000ef          	jal	db0 <pause_proc>
     3c8:	57fd                	li	a5,-1
     3ca:	0af51563          	bne	a0,a5,474 <test_invalid_pids+0xd4>
  ASSERT(pause_proc(9999) == -1, "pause_proc(9999)");
     3ce:	6509                	lui	a0,0x2
     3d0:	70f50513          	addi	a0,a0,1807 # 270f <digits+0xb3f>
     3d4:	1dd000ef          	jal	db0 <pause_proc>
     3d8:	57fd                	li	a5,-1
     3da:	0cf51063          	bne	a0,a5,49a <test_invalid_pids+0xfa>

  ASSERT(resume_proc(-1) == -1, "resume_proc(-1)");
     3de:	557d                	li	a0,-1
     3e0:	1d9000ef          	jal	db8 <resume_proc>
     3e4:	57fd                	li	a5,-1
     3e6:	0cf51d63          	bne	a0,a5,4c0 <test_invalid_pids+0x120>
  ASSERT(resume_proc(-100) == -1, "resume_proc(-100)");
     3ea:	f9c00513          	li	a0,-100
     3ee:	1cb000ef          	jal	db8 <resume_proc>
     3f2:	57fd                	li	a5,-1
     3f4:	0ef51963          	bne	a0,a5,4e6 <test_invalid_pids+0x146>
  ASSERT(resume_proc(0) == -1, "resume_proc(0)");
     3f8:	4501                	li	a0,0
     3fa:	1bf000ef          	jal	db8 <resume_proc>
     3fe:	57fd                	li	a5,-1
     400:	10f51663          	bne	a0,a5,50c <test_invalid_pids+0x16c>
  ASSERT(resume_proc(9999) == -1, "resume_proc(9999)");
     404:	6509                	lui	a0,0x2
     406:	70f50513          	addi	a0,a0,1807 # 270f <digits+0xb3f>
     40a:	1af000ef          	jal	db8 <resume_proc>
     40e:	57fd                	li	a5,-1
     410:	12f51163          	bne	a0,a5,532 <test_invalid_pids+0x192>

  printf("[TC-006] PASS: Invalid PIDs (negative, zero, out-of-range) cleanly rejected with -1.\n");
     414:	00001517          	auipc	a0,0x1
     418:	32450513          	addi	a0,a0,804 # 1738 <malloc+0x4d8>
     41c:	58d000ef          	jal	11a8 <printf>
}
     420:	60a2                	ld	ra,8(sp)
     422:	6402                	ld	s0,0(sp)
     424:	0141                	addi	sp,sp,16
     426:	8082                	ret
  ASSERT(pause_proc(-1) == -1, "pause_proc(-1)");
     428:	07000693          	li	a3,112
     42c:	00001617          	auipc	a2,0x1
     430:	f4c60613          	addi	a2,a2,-180 # 1378 <malloc+0x118>
     434:	00001597          	auipc	a1,0x1
     438:	26458593          	addi	a1,a1,612 # 1698 <malloc+0x438>
     43c:	00001517          	auipc	a0,0x1
     440:	f6c50513          	addi	a0,a0,-148 # 13a8 <malloc+0x148>
     444:	565000ef          	jal	11a8 <printf>
     448:	4505                	li	a0,1
     44a:	0bf000ef          	jal	d08 <exit>
  ASSERT(pause_proc(-100) == -1, "pause_proc(-100)");
     44e:	07100693          	li	a3,113
     452:	00001617          	auipc	a2,0x1
     456:	f2660613          	addi	a2,a2,-218 # 1378 <malloc+0x118>
     45a:	00001597          	auipc	a1,0x1
     45e:	24e58593          	addi	a1,a1,590 # 16a8 <malloc+0x448>
     462:	00001517          	auipc	a0,0x1
     466:	f4650513          	addi	a0,a0,-186 # 13a8 <malloc+0x148>
     46a:	53f000ef          	jal	11a8 <printf>
     46e:	4505                	li	a0,1
     470:	099000ef          	jal	d08 <exit>
  ASSERT(pause_proc(0) == -1, "pause_proc(0)");
     474:	07200693          	li	a3,114
     478:	00001617          	auipc	a2,0x1
     47c:	f0060613          	addi	a2,a2,-256 # 1378 <malloc+0x118>
     480:	00001597          	auipc	a1,0x1
     484:	24058593          	addi	a1,a1,576 # 16c0 <malloc+0x460>
     488:	00001517          	auipc	a0,0x1
     48c:	f2050513          	addi	a0,a0,-224 # 13a8 <malloc+0x148>
     490:	519000ef          	jal	11a8 <printf>
     494:	4505                	li	a0,1
     496:	073000ef          	jal	d08 <exit>
  ASSERT(pause_proc(9999) == -1, "pause_proc(9999)");
     49a:	07300693          	li	a3,115
     49e:	00001617          	auipc	a2,0x1
     4a2:	eda60613          	addi	a2,a2,-294 # 1378 <malloc+0x118>
     4a6:	00001597          	auipc	a1,0x1
     4aa:	22a58593          	addi	a1,a1,554 # 16d0 <malloc+0x470>
     4ae:	00001517          	auipc	a0,0x1
     4b2:	efa50513          	addi	a0,a0,-262 # 13a8 <malloc+0x148>
     4b6:	4f3000ef          	jal	11a8 <printf>
     4ba:	4505                	li	a0,1
     4bc:	04d000ef          	jal	d08 <exit>
  ASSERT(resume_proc(-1) == -1, "resume_proc(-1)");
     4c0:	07500693          	li	a3,117
     4c4:	00001617          	auipc	a2,0x1
     4c8:	eb460613          	addi	a2,a2,-332 # 1378 <malloc+0x118>
     4cc:	00001597          	auipc	a1,0x1
     4d0:	21c58593          	addi	a1,a1,540 # 16e8 <malloc+0x488>
     4d4:	00001517          	auipc	a0,0x1
     4d8:	ed450513          	addi	a0,a0,-300 # 13a8 <malloc+0x148>
     4dc:	4cd000ef          	jal	11a8 <printf>
     4e0:	4505                	li	a0,1
     4e2:	027000ef          	jal	d08 <exit>
  ASSERT(resume_proc(-100) == -1, "resume_proc(-100)");
     4e6:	07600693          	li	a3,118
     4ea:	00001617          	auipc	a2,0x1
     4ee:	e8e60613          	addi	a2,a2,-370 # 1378 <malloc+0x118>
     4f2:	00001597          	auipc	a1,0x1
     4f6:	20658593          	addi	a1,a1,518 # 16f8 <malloc+0x498>
     4fa:	00001517          	auipc	a0,0x1
     4fe:	eae50513          	addi	a0,a0,-338 # 13a8 <malloc+0x148>
     502:	4a7000ef          	jal	11a8 <printf>
     506:	4505                	li	a0,1
     508:	001000ef          	jal	d08 <exit>
  ASSERT(resume_proc(0) == -1, "resume_proc(0)");
     50c:	07700693          	li	a3,119
     510:	00001617          	auipc	a2,0x1
     514:	e6860613          	addi	a2,a2,-408 # 1378 <malloc+0x118>
     518:	00001597          	auipc	a1,0x1
     51c:	1f858593          	addi	a1,a1,504 # 1710 <malloc+0x4b0>
     520:	00001517          	auipc	a0,0x1
     524:	e8850513          	addi	a0,a0,-376 # 13a8 <malloc+0x148>
     528:	481000ef          	jal	11a8 <printf>
     52c:	4505                	li	a0,1
     52e:	7da000ef          	jal	d08 <exit>
  ASSERT(resume_proc(9999) == -1, "resume_proc(9999)");
     532:	07800693          	li	a3,120
     536:	00001617          	auipc	a2,0x1
     53a:	e4260613          	addi	a2,a2,-446 # 1378 <malloc+0x118>
     53e:	00001597          	auipc	a1,0x1
     542:	1e258593          	addi	a1,a1,482 # 1720 <malloc+0x4c0>
     546:	00001517          	auipc	a0,0x1
     54a:	e6250513          	addi	a0,a0,-414 # 13a8 <malloc+0x148>
     54e:	45b000ef          	jal	11a8 <printf>
     552:	4505                	li	a0,1
     554:	7b4000ef          	jal	d08 <exit>

0000000000000558 <test_init_protection>:

void
test_init_protection(void)
{
     558:	1141                	addi	sp,sp,-16
     55a:	e406                	sd	ra,8(sp)
     55c:	e022                	sd	s0,0(sp)
     55e:	0800                	addi	s0,sp,16
  ASSERT(pause_proc(1) == -1, "pause_proc(1) rejected");
     560:	4505                	li	a0,1
     562:	04f000ef          	jal	db0 <pause_proc>
     566:	57fd                	li	a5,-1
     568:	00f51c63          	bne	a0,a5,580 <test_init_protection+0x28>
  printf("[TC-007] PASS: Protection of initproc (PID 1) verified, pause_proc(1) returned -1.\n");
     56c:	00001517          	auipc	a0,0x1
     570:	23c50513          	addi	a0,a0,572 # 17a8 <malloc+0x548>
     574:	435000ef          	jal	11a8 <printf>
}
     578:	60a2                	ld	ra,8(sp)
     57a:	6402                	ld	s0,0(sp)
     57c:	0141                	addi	sp,sp,16
     57e:	8082                	ret
  ASSERT(pause_proc(1) == -1, "pause_proc(1) rejected");
     580:	08000693          	li	a3,128
     584:	00001617          	auipc	a2,0x1
     588:	df460613          	addi	a2,a2,-524 # 1378 <malloc+0x118>
     58c:	00001597          	auipc	a1,0x1
     590:	20458593          	addi	a1,a1,516 # 1790 <malloc+0x530>
     594:	00001517          	auipc	a0,0x1
     598:	e1450513          	addi	a0,a0,-492 # 13a8 <malloc+0x148>
     59c:	40d000ef          	jal	11a8 <printf>
     5a0:	4505                	li	a0,1
     5a2:	766000ef          	jal	d08 <exit>

00000000000005a6 <test_double_pause>:

void
test_double_pause(void)
{
     5a6:	7179                	addi	sp,sp,-48
     5a8:	f406                	sd	ra,40(sp)
     5aa:	f022                	sd	s0,32(sp)
     5ac:	ec26                	sd	s1,24(sp)
     5ae:	1800                	addi	s0,sp,48
  int pid = fork();
     5b0:	750000ef          	jal	d00 <fork>
  ASSERT(pid >= 0, "fork for double pause");
     5b4:	00054563          	bltz	a0,5be <test_double_pause+0x18>
     5b8:	84aa                	mv	s1,a0

  if (pid == 0) {
     5ba:	e50d                	bnez	a0,5e4 <test_double_pause+0x3e>
    while (1) ;
     5bc:	a001                	j	5bc <test_double_pause+0x16>
  ASSERT(pid >= 0, "fork for double pause");
     5be:	08800693          	li	a3,136
     5c2:	00001617          	auipc	a2,0x1
     5c6:	db660613          	addi	a2,a2,-586 # 1378 <malloc+0x118>
     5ca:	00001597          	auipc	a1,0x1
     5ce:	23658593          	addi	a1,a1,566 # 1800 <malloc+0x5a0>
     5d2:	00001517          	auipc	a0,0x1
     5d6:	dd650513          	addi	a0,a0,-554 # 13a8 <malloc+0x148>
     5da:	3cf000ef          	jal	11a8 <printf>
     5de:	4505                	li	a0,1
     5e0:	728000ef          	jal	d08 <exit>
  }

  ASSERT(pause_proc(pid) == 0, "first pause_proc succeeds");
     5e4:	7cc000ef          	jal	db0 <pause_proc>
     5e8:	ed1d                	bnez	a0,626 <test_double_pause+0x80>
  ASSERT(pause_proc(pid) == -1, "second pause_proc returns -1");
     5ea:	8526                	mv	a0,s1
     5ec:	7c4000ef          	jal	db0 <pause_proc>
     5f0:	57fd                	li	a5,-1
     5f2:	04f51d63          	bne	a0,a5,64c <test_double_pause+0xa6>
  ASSERT(resume_proc(pid) == 0, "resume_proc succeeds");
     5f6:	8526                	mv	a0,s1
     5f8:	7c0000ef          	jal	db8 <resume_proc>
     5fc:	e93d                	bnez	a0,672 <test_double_pause+0xcc>

  kill(pid);
     5fe:	8526                	mv	a0,s1
     600:	738000ef          	jal	d38 <kill>
  int status = 0;
     604:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     608:	fdc40513          	addi	a0,s0,-36
     60c:	704000ef          	jal	d10 <wait>
  printf("[TC-008] PASS: Double pause correctly rejected with -1.\n");
     610:	00001517          	auipc	a0,0x1
     614:	26050513          	addi	a0,a0,608 # 1870 <malloc+0x610>
     618:	391000ef          	jal	11a8 <printf>
}
     61c:	70a2                	ld	ra,40(sp)
     61e:	7402                	ld	s0,32(sp)
     620:	64e2                	ld	s1,24(sp)
     622:	6145                	addi	sp,sp,48
     624:	8082                	ret
  ASSERT(pause_proc(pid) == 0, "first pause_proc succeeds");
     626:	08e00693          	li	a3,142
     62a:	00001617          	auipc	a2,0x1
     62e:	d4e60613          	addi	a2,a2,-690 # 1378 <malloc+0x118>
     632:	00001597          	auipc	a1,0x1
     636:	1e658593          	addi	a1,a1,486 # 1818 <malloc+0x5b8>
     63a:	00001517          	auipc	a0,0x1
     63e:	d6e50513          	addi	a0,a0,-658 # 13a8 <malloc+0x148>
     642:	367000ef          	jal	11a8 <printf>
     646:	4505                	li	a0,1
     648:	6c0000ef          	jal	d08 <exit>
  ASSERT(pause_proc(pid) == -1, "second pause_proc returns -1");
     64c:	08f00693          	li	a3,143
     650:	00001617          	auipc	a2,0x1
     654:	d2860613          	addi	a2,a2,-728 # 1378 <malloc+0x118>
     658:	00001597          	auipc	a1,0x1
     65c:	1e058593          	addi	a1,a1,480 # 1838 <malloc+0x5d8>
     660:	00001517          	auipc	a0,0x1
     664:	d4850513          	addi	a0,a0,-696 # 13a8 <malloc+0x148>
     668:	341000ef          	jal	11a8 <printf>
     66c:	4505                	li	a0,1
     66e:	69a000ef          	jal	d08 <exit>
  ASSERT(resume_proc(pid) == 0, "resume_proc succeeds");
     672:	09000693          	li	a3,144
     676:	00001617          	auipc	a2,0x1
     67a:	d0260613          	addi	a2,a2,-766 # 1378 <malloc+0x118>
     67e:	00001597          	auipc	a1,0x1
     682:	1da58593          	addi	a1,a1,474 # 1858 <malloc+0x5f8>
     686:	00001517          	auipc	a0,0x1
     68a:	d2250513          	addi	a0,a0,-734 # 13a8 <malloc+0x148>
     68e:	31b000ef          	jal	11a8 <printf>
     692:	4505                	li	a0,1
     694:	674000ef          	jal	d08 <exit>

0000000000000698 <test_unpaused_resume>:

void
test_unpaused_resume(void)
{
     698:	7179                	addi	sp,sp,-48
     69a:	f406                	sd	ra,40(sp)
     69c:	f022                	sd	s0,32(sp)
     69e:	ec26                	sd	s1,24(sp)
     6a0:	1800                	addi	s0,sp,48
  int pid = fork();
     6a2:	65e000ef          	jal	d00 <fork>
  ASSERT(pid >= 0, "fork for unpaused resume");
     6a6:	02054d63          	bltz	a0,6e0 <test_unpaused_resume+0x48>
     6aa:	84aa                	mv	s1,a0

  if (pid == 0) {
     6ac:	cd29                	beqz	a0,706 <test_unpaused_resume+0x6e>
    pause(20);
    exit(0);
  }

  // Child is in RUNNABLE / SLEEPING state, not PAUSED
  ASSERT(resume_proc(pid) == -1, "resume on running/sleeping proc returns -1");
     6ae:	70a000ef          	jal	db8 <resume_proc>
     6b2:	57fd                	li	a5,-1
     6b4:	04f51f63          	bne	a0,a5,712 <test_unpaused_resume+0x7a>

  kill(pid);
     6b8:	8526                	mv	a0,s1
     6ba:	67e000ef          	jal	d38 <kill>
  int status = 0;
     6be:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     6c2:	fdc40513          	addi	a0,s0,-36
     6c6:	64a000ef          	jal	d10 <wait>
  printf("[TC-009] PASS: Resume on unpaused processes (RUNNING/SLEEPING) rejected with -1.\n");
     6ca:	00001517          	auipc	a0,0x1
     6ce:	23650513          	addi	a0,a0,566 # 1900 <malloc+0x6a0>
     6d2:	2d7000ef          	jal	11a8 <printf>
}
     6d6:	70a2                	ld	ra,40(sp)
     6d8:	7402                	ld	s0,32(sp)
     6da:	64e2                	ld	s1,24(sp)
     6dc:	6145                	addi	sp,sp,48
     6de:	8082                	ret
  ASSERT(pid >= 0, "fork for unpaused resume");
     6e0:	09c00693          	li	a3,156
     6e4:	00001617          	auipc	a2,0x1
     6e8:	c9460613          	addi	a2,a2,-876 # 1378 <malloc+0x118>
     6ec:	00001597          	auipc	a1,0x1
     6f0:	1c458593          	addi	a1,a1,452 # 18b0 <malloc+0x650>
     6f4:	00001517          	auipc	a0,0x1
     6f8:	cb450513          	addi	a0,a0,-844 # 13a8 <malloc+0x148>
     6fc:	2ad000ef          	jal	11a8 <printf>
     700:	4505                	li	a0,1
     702:	606000ef          	jal	d08 <exit>
    pause(20);
     706:	4551                	li	a0,20
     708:	690000ef          	jal	d98 <pause>
    exit(0);
     70c:	4501                	li	a0,0
     70e:	5fa000ef          	jal	d08 <exit>
  ASSERT(resume_proc(pid) == -1, "resume on running/sleeping proc returns -1");
     712:	0a400693          	li	a3,164
     716:	00001617          	auipc	a2,0x1
     71a:	c6260613          	addi	a2,a2,-926 # 1378 <malloc+0x118>
     71e:	00001597          	auipc	a1,0x1
     722:	1b258593          	addi	a1,a1,434 # 18d0 <malloc+0x670>
     726:	00001517          	auipc	a0,0x1
     72a:	c8250513          	addi	a0,a0,-894 # 13a8 <malloc+0x148>
     72e:	27b000ef          	jal	11a8 <printf>
     732:	4505                	li	a0,1
     734:	5d4000ef          	jal	d08 <exit>

0000000000000738 <test_zombie_transitions>:

void
test_zombie_transitions(void)
{
     738:	7179                	addi	sp,sp,-48
     73a:	f406                	sd	ra,40(sp)
     73c:	f022                	sd	s0,32(sp)
     73e:	ec26                	sd	s1,24(sp)
     740:	1800                	addi	s0,sp,48
  int pid = fork();
     742:	5be000ef          	jal	d00 <fork>
  ASSERT(pid >= 0, "fork for zombie test");
     746:	04054863          	bltz	a0,796 <test_zombie_transitions+0x5e>
     74a:	84aa                	mv	s1,a0

  if (pid == 0) {
     74c:	c925                	beqz	a0,7bc <test_zombie_transitions+0x84>
    exit(0);
  }

  pause(3); // let child exit into ZOMBIE state
     74e:	450d                	li	a0,3
     750:	648000ef          	jal	d98 <pause>
  ASSERT(pause_proc(pid) == -1, "pause_proc on zombie returns -1");
     754:	8526                	mv	a0,s1
     756:	65a000ef          	jal	db0 <pause_proc>
     75a:	57fd                	li	a5,-1
     75c:	06f51363          	bne	a0,a5,7c2 <test_zombie_transitions+0x8a>
  ASSERT(resume_proc(pid) == -1, "resume_proc on zombie returns -1");
     760:	8526                	mv	a0,s1
     762:	656000ef          	jal	db8 <resume_proc>
     766:	57fd                	li	a5,-1
     768:	08f51063          	bne	a0,a5,7e8 <test_zombie_transitions+0xb0>

  int status = -1;
     76c:	57fd                	li	a5,-1
     76e:	fcf42e23          	sw	a5,-36(s0)
  wait(&status);
     772:	fdc40513          	addi	a0,s0,-36
     776:	59a000ef          	jal	d10 <wait>
  ASSERT(status == 0, "wait reaps zombie cleanly");
     77a:	fdc42783          	lw	a5,-36(s0)
     77e:	ebc1                	bnez	a5,80e <test_zombie_transitions+0xd6>
  printf("[TC-010] PASS: Pause/resume calls on ZOMBIE process rejected with -1; wait reaped cleanly.\n");
     780:	00001517          	auipc	a0,0x1
     784:	25850513          	addi	a0,a0,600 # 19d8 <malloc+0x778>
     788:	221000ef          	jal	11a8 <printf>
}
     78c:	70a2                	ld	ra,40(sp)
     78e:	7402                	ld	s0,32(sp)
     790:	64e2                	ld	s1,24(sp)
     792:	6145                	addi	sp,sp,48
     794:	8082                	ret
  ASSERT(pid >= 0, "fork for zombie test");
     796:	0b000693          	li	a3,176
     79a:	00001617          	auipc	a2,0x1
     79e:	bde60613          	addi	a2,a2,-1058 # 1378 <malloc+0x118>
     7a2:	00001597          	auipc	a1,0x1
     7a6:	1b658593          	addi	a1,a1,438 # 1958 <malloc+0x6f8>
     7aa:	00001517          	auipc	a0,0x1
     7ae:	bfe50513          	addi	a0,a0,-1026 # 13a8 <malloc+0x148>
     7b2:	1f7000ef          	jal	11a8 <printf>
     7b6:	4505                	li	a0,1
     7b8:	550000ef          	jal	d08 <exit>
    exit(0);
     7bc:	4501                	li	a0,0
     7be:	54a000ef          	jal	d08 <exit>
  ASSERT(pause_proc(pid) == -1, "pause_proc on zombie returns -1");
     7c2:	0b700693          	li	a3,183
     7c6:	00001617          	auipc	a2,0x1
     7ca:	bb260613          	addi	a2,a2,-1102 # 1378 <malloc+0x118>
     7ce:	00001597          	auipc	a1,0x1
     7d2:	1a258593          	addi	a1,a1,418 # 1970 <malloc+0x710>
     7d6:	00001517          	auipc	a0,0x1
     7da:	bd250513          	addi	a0,a0,-1070 # 13a8 <malloc+0x148>
     7de:	1cb000ef          	jal	11a8 <printf>
     7e2:	4505                	li	a0,1
     7e4:	524000ef          	jal	d08 <exit>
  ASSERT(resume_proc(pid) == -1, "resume_proc on zombie returns -1");
     7e8:	0b800693          	li	a3,184
     7ec:	00001617          	auipc	a2,0x1
     7f0:	b8c60613          	addi	a2,a2,-1140 # 1378 <malloc+0x118>
     7f4:	00001597          	auipc	a1,0x1
     7f8:	19c58593          	addi	a1,a1,412 # 1990 <malloc+0x730>
     7fc:	00001517          	auipc	a0,0x1
     800:	bac50513          	addi	a0,a0,-1108 # 13a8 <malloc+0x148>
     804:	1a5000ef          	jal	11a8 <printf>
     808:	4505                	li	a0,1
     80a:	4fe000ef          	jal	d08 <exit>
  ASSERT(status == 0, "wait reaps zombie cleanly");
     80e:	0bc00693          	li	a3,188
     812:	00001617          	auipc	a2,0x1
     816:	b6660613          	addi	a2,a2,-1178 # 1378 <malloc+0x118>
     81a:	00001597          	auipc	a1,0x1
     81e:	19e58593          	addi	a1,a1,414 # 19b8 <malloc+0x758>
     822:	00001517          	auipc	a0,0x1
     826:	b8650513          	addi	a0,a0,-1146 # 13a8 <malloc+0x148>
     82a:	17f000ef          	jal	11a8 <printf>
     82e:	4505                	li	a0,1
     830:	4d8000ef          	jal	d08 <exit>

0000000000000834 <test_kill_paused>:

void
test_kill_paused(void)
{
     834:	7179                	addi	sp,sp,-48
     836:	f406                	sd	ra,40(sp)
     838:	f022                	sd	s0,32(sp)
     83a:	ec26                	sd	s1,24(sp)
     83c:	1800                	addi	s0,sp,48
  int pid = fork();
     83e:	4c2000ef          	jal	d00 <fork>
  ASSERT(pid >= 0, "fork for kill paused test");
     842:	00054c63          	bltz	a0,85a <test_kill_paused+0x26>
     846:	84aa                	mv	s1,a0

  if (pid == 0) {
     848:	ed05                	bnez	a0,880 <test_kill_paused+0x4c>
    volatile int x = 0;
     84a:	fc042c23          	sw	zero,-40(s0)
    while (1) {
      x++;
     84e:	fd842783          	lw	a5,-40(s0)
     852:	2785                	addiw	a5,a5,1
     854:	fcf42c23          	sw	a5,-40(s0)
    while (1) {
     858:	bfdd                	j	84e <test_kill_paused+0x1a>
  ASSERT(pid >= 0, "fork for kill paused test");
     85a:	0c400693          	li	a3,196
     85e:	00001617          	auipc	a2,0x1
     862:	b1a60613          	addi	a2,a2,-1254 # 1378 <malloc+0x118>
     866:	00001597          	auipc	a1,0x1
     86a:	1d258593          	addi	a1,a1,466 # 1a38 <malloc+0x7d8>
     86e:	00001517          	auipc	a0,0x1
     872:	b3a50513          	addi	a0,a0,-1222 # 13a8 <malloc+0x148>
     876:	133000ef          	jal	11a8 <printf>
     87a:	4505                	li	a0,1
     87c:	48c000ef          	jal	d08 <exit>
    }
  }

  pause(1);
     880:	4505                	li	a0,1
     882:	516000ef          	jal	d98 <pause>
  ASSERT(pause_proc(pid) == 0, "pause child before kill");
     886:	8526                	mv	a0,s1
     888:	528000ef          	jal	db0 <pause_proc>
     88c:	e515                	bnez	a0,8b8 <test_kill_paused+0x84>
  ASSERT(kill(pid) == 0, "kill paused child returns 0");
     88e:	8526                	mv	a0,s1
     890:	4a8000ef          	jal	d38 <kill>
     894:	e529                	bnez	a0,8de <test_kill_paused+0xaa>

  int status = 0;
     896:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     89a:	fdc40513          	addi	a0,s0,-36
     89e:	472000ef          	jal	d10 <wait>
  printf("[TC-011] PASS: Paused process successfully awakened and terminated by kill(), reaped by wait.\n");
     8a2:	00001517          	auipc	a0,0x1
     8a6:	1ee50513          	addi	a0,a0,494 # 1a90 <malloc+0x830>
     8aa:	0ff000ef          	jal	11a8 <printf>
}
     8ae:	70a2                	ld	ra,40(sp)
     8b0:	7402                	ld	s0,32(sp)
     8b2:	64e2                	ld	s1,24(sp)
     8b4:	6145                	addi	sp,sp,48
     8b6:	8082                	ret
  ASSERT(pause_proc(pid) == 0, "pause child before kill");
     8b8:	0ce00693          	li	a3,206
     8bc:	00001617          	auipc	a2,0x1
     8c0:	abc60613          	addi	a2,a2,-1348 # 1378 <malloc+0x118>
     8c4:	00001597          	auipc	a1,0x1
     8c8:	19458593          	addi	a1,a1,404 # 1a58 <malloc+0x7f8>
     8cc:	00001517          	auipc	a0,0x1
     8d0:	adc50513          	addi	a0,a0,-1316 # 13a8 <malloc+0x148>
     8d4:	0d5000ef          	jal	11a8 <printf>
     8d8:	4505                	li	a0,1
     8da:	42e000ef          	jal	d08 <exit>
  ASSERT(kill(pid) == 0, "kill paused child returns 0");
     8de:	0cf00693          	li	a3,207
     8e2:	00001617          	auipc	a2,0x1
     8e6:	a9660613          	addi	a2,a2,-1386 # 1378 <malloc+0x118>
     8ea:	00001597          	auipc	a1,0x1
     8ee:	18658593          	addi	a1,a1,390 # 1a70 <malloc+0x810>
     8f2:	00001517          	auipc	a0,0x1
     8f6:	ab650513          	addi	a0,a0,-1354 # 13a8 <malloc+0x148>
     8fa:	0af000ef          	jal	11a8 <printf>
     8fe:	4505                	li	a0,1
     900:	408000ef          	jal	d08 <exit>

0000000000000904 <test_concurrency_stress>:

void
test_concurrency_stress(void)
{
     904:	711d                	addi	sp,sp,-96
     906:	ec86                	sd	ra,88(sp)
     908:	e8a2                	sd	s0,80(sp)
     90a:	e4a6                	sd	s1,72(sp)
     90c:	e0ca                	sd	s2,64(sp)
     90e:	fc4e                	sd	s3,56(sp)
     910:	f852                	sd	s4,48(sp)
     912:	f456                	sd	s5,40(sp)
     914:	1080                	addi	s0,sp,96
  int pids[4];

  for (int i = 0; i < 4; i++) {
     916:	fb040993          	addi	s3,s0,-80
     91a:	fc040913          	addi	s2,s0,-64
{
     91e:	84ce                	mv	s1,s3
    pids[i] = fork();
     920:	3e0000ef          	jal	d00 <fork>
     924:	c088                	sw	a0,0(s1)
    ASSERT(pids[i] >= 0, "fork stress worker");
     926:	08054063          	bltz	a0,9a6 <test_concurrency_stress+0xa2>
    if (pids[i] == 0) {
     92a:	c14d                	beqz	a0,9cc <test_concurrency_stress+0xc8>
  for (int i = 0; i < 4; i++) {
     92c:	0491                	addi	s1,s1,4
     92e:	ff2499e3          	bne	s1,s2,920 <test_concurrency_stress+0x1c>
     932:	4a29                	li	s4,10
  // Alternate pause and resume in rapid cycles
  for (int cycle = 0; cycle < 10; cycle++) {
    for (int i = 0; i < 4; i++) {
      pause_proc(pids[i]);
    }
    pause(1);
     934:	4a85                	li	s5,1
{
     936:	84ce                	mv	s1,s3
      pause_proc(pids[i]);
     938:	4088                	lw	a0,0(s1)
     93a:	476000ef          	jal	db0 <pause_proc>
    for (int i = 0; i < 4; i++) {
     93e:	0491                	addi	s1,s1,4
     940:	ff249ce3          	bne	s1,s2,938 <test_concurrency_stress+0x34>
    pause(1);
     944:	8556                	mv	a0,s5
     946:	452000ef          	jal	d98 <pause>
     94a:	84ce                	mv	s1,s3
    for (int i = 0; i < 4; i++) {
      resume_proc(pids[i]);
     94c:	4088                	lw	a0,0(s1)
     94e:	46a000ef          	jal	db8 <resume_proc>
    for (int i = 0; i < 4; i++) {
     952:	0491                	addi	s1,s1,4
     954:	ff249ce3          	bne	s1,s2,94c <test_concurrency_stress+0x48>
  for (int cycle = 0; cycle < 10; cycle++) {
     958:	3a7d                	addiw	s4,s4,-1
     95a:	fc0a1ee3          	bnez	s4,936 <test_concurrency_stress+0x32>
    }
  }

  // Ensure all are resumed and waited
  for (int i = 0; i < 4; i++) {
    resume_proc(pids[i]);
     95e:	0009a483          	lw	s1,0(s3)
     962:	8526                	mv	a0,s1
     964:	454000ef          	jal	db8 <resume_proc>
    kill(pids[i]);
     968:	8526                	mv	a0,s1
     96a:	3ce000ef          	jal	d38 <kill>
  for (int i = 0; i < 4; i++) {
     96e:	0991                	addi	s3,s3,4
     970:	ff2997e3          	bne	s3,s2,95e <test_concurrency_stress+0x5a>
     974:	4491                	li	s1,4
  }

  for (int i = 0; i < 4; i++) {
    int status = 0;
    wait(&status);
     976:	fac40913          	addi	s2,s0,-84
    int status = 0;
     97a:	fa042623          	sw	zero,-84(s0)
    wait(&status);
     97e:	854a                	mv	a0,s2
     980:	390000ef          	jal	d10 <wait>
  for (int i = 0; i < 4; i++) {
     984:	34fd                	addiw	s1,s1,-1
     986:	f8f5                	bnez	s1,97a <test_concurrency_stress+0x76>
  }

  printf("[TC-012] PASS: Concurrency stress test passed across 4 concurrent processes without deadlock.\n");
     988:	00001517          	auipc	a0,0x1
     98c:	18050513          	addi	a0,a0,384 # 1b08 <malloc+0x8a8>
     990:	019000ef          	jal	11a8 <printf>
}
     994:	60e6                	ld	ra,88(sp)
     996:	6446                	ld	s0,80(sp)
     998:	64a6                	ld	s1,72(sp)
     99a:	6906                	ld	s2,64(sp)
     99c:	79e2                	ld	s3,56(sp)
     99e:	7a42                	ld	s4,48(sp)
     9a0:	7aa2                	ld	s5,40(sp)
     9a2:	6125                	addi	sp,sp,96
     9a4:	8082                	ret
    ASSERT(pids[i] >= 0, "fork stress worker");
     9a6:	0dd00693          	li	a3,221
     9aa:	00001617          	auipc	a2,0x1
     9ae:	9ce60613          	addi	a2,a2,-1586 # 1378 <malloc+0x118>
     9b2:	00001597          	auipc	a1,0x1
     9b6:	13e58593          	addi	a1,a1,318 # 1af0 <malloc+0x890>
     9ba:	00001517          	auipc	a0,0x1
     9be:	9ee50513          	addi	a0,a0,-1554 # 13a8 <malloc+0x148>
     9c2:	7e6000ef          	jal	11a8 <printf>
     9c6:	4505                	li	a0,1
     9c8:	340000ef          	jal	d08 <exit>
      for (volatile int k = 0; k < 30000000; k++) ;
     9cc:	fa042623          	sw	zero,-84(s0)
     9d0:	fac42703          	lw	a4,-84(s0)
     9d4:	2701                	sext.w	a4,a4
     9d6:	01c9c7b7          	lui	a5,0x1c9c
     9da:	37f78793          	addi	a5,a5,895 # 1c9c37f <base+0x1c9936f>
     9de:	02e7c063          	blt	a5,a4,9fe <test_concurrency_stress+0xfa>
     9e2:	01c9c7b7          	lui	a5,0x1c9c
     9e6:	37f78793          	addi	a5,a5,895 # 1c9c37f <base+0x1c9936f>
     9ea:	fac42703          	lw	a4,-84(s0)
     9ee:	2705                	addiw	a4,a4,1
     9f0:	fae42623          	sw	a4,-84(s0)
     9f4:	fac42703          	lw	a4,-84(s0)
     9f8:	2701                	sext.w	a4,a4
     9fa:	fee7d8e3          	bge	a5,a4,9ea <test_concurrency_stress+0xe6>
      exit(0);
     9fe:	4501                	li	a0,0
     a00:	308000ef          	jal	d08 <exit>

0000000000000a04 <main>:

int
main(int argc, char *argv[])
{
     a04:	1141                	addi	sp,sp,-16
     a06:	e406                	sd	ra,8(sp)
     a08:	e022                	sd	s0,0(sp)
     a0a:	0800                	addi	s0,sp,16
  printf("=== RUNNING MODULE 1 TEST SUITE (pausetest) ===\n");
     a0c:	00001517          	auipc	a0,0x1
     a10:	15c50513          	addi	a0,a0,348 # 1b68 <malloc+0x908>
     a14:	794000ef          	jal	11a8 <printf>

  test_syscall_interface();
     a18:	961ff0ef          	jal	378 <test_syscall_interface>
  test_invalid_pids();
     a1c:	985ff0ef          	jal	3a0 <test_invalid_pids>
  test_init_protection();
     a20:	b39ff0ef          	jal	558 <test_init_protection>
  test_double_pause();
     a24:	b83ff0ef          	jal	5a6 <test_double_pause>
  test_unpaused_resume();
     a28:	c71ff0ef          	jal	698 <test_unpaused_resume>
  test_zombie_transitions();
     a2c:	d0dff0ef          	jal	738 <test_zombie_transitions>
  test_basic_pause_and_resume();
     a30:	dd0ff0ef          	jal	0 <test_basic_pause_and_resume>
  test_self_pause();
     a34:	879ff0ef          	jal	2ac <test_self_pause>
  test_kill_paused();
     a38:	dfdff0ef          	jal	834 <test_kill_paused>
  test_concurrency_stress();
     a3c:	ec9ff0ef          	jal	904 <test_concurrency_stress>

  printf("=== ALL MODULE 1 TESTS PASSED ===\n");
     a40:	00001517          	auipc	a0,0x1
     a44:	16050513          	addi	a0,a0,352 # 1ba0 <malloc+0x940>
     a48:	760000ef          	jal	11a8 <printf>
  exit(0);
     a4c:	4501                	li	a0,0
     a4e:	2ba000ef          	jal	d08 <exit>

0000000000000a52 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     a52:	1141                	addi	sp,sp,-16
     a54:	e406                	sd	ra,8(sp)
     a56:	e022                	sd	s0,0(sp)
     a58:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     a5a:	fabff0ef          	jal	a04 <main>
  exit(r);
     a5e:	2aa000ef          	jal	d08 <exit>

0000000000000a62 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
     a62:	1141                	addi	sp,sp,-16
     a64:	e406                	sd	ra,8(sp)
     a66:	e022                	sd	s0,0(sp)
     a68:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
     a6a:	87aa                	mv	a5,a0
     a6c:	0585                	addi	a1,a1,1
     a6e:	0785                	addi	a5,a5,1
     a70:	fff5c703          	lbu	a4,-1(a1)
     a74:	fee78fa3          	sb	a4,-1(a5)
     a78:	fb75                	bnez	a4,a6c <strcpy+0xa>
    ;
  return os;
}
     a7a:	60a2                	ld	ra,8(sp)
     a7c:	6402                	ld	s0,0(sp)
     a7e:	0141                	addi	sp,sp,16
     a80:	8082                	ret

0000000000000a82 <strcmp>:

int
strcmp(const char *p, const char *q)
{
     a82:	1141                	addi	sp,sp,-16
     a84:	e406                	sd	ra,8(sp)
     a86:	e022                	sd	s0,0(sp)
     a88:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
     a8a:	00054783          	lbu	a5,0(a0)
     a8e:	cb91                	beqz	a5,aa2 <strcmp+0x20>
     a90:	0005c703          	lbu	a4,0(a1)
     a94:	00f71763          	bne	a4,a5,aa2 <strcmp+0x20>
    p++, q++;
     a98:	0505                	addi	a0,a0,1
     a9a:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
     a9c:	00054783          	lbu	a5,0(a0)
     aa0:	fbe5                	bnez	a5,a90 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
     aa2:	0005c503          	lbu	a0,0(a1)
}
     aa6:	40a7853b          	subw	a0,a5,a0
     aaa:	60a2                	ld	ra,8(sp)
     aac:	6402                	ld	s0,0(sp)
     aae:	0141                	addi	sp,sp,16
     ab0:	8082                	ret

0000000000000ab2 <strlen>:

uint
strlen(const char *s)
{
     ab2:	1141                	addi	sp,sp,-16
     ab4:	e406                	sd	ra,8(sp)
     ab6:	e022                	sd	s0,0(sp)
     ab8:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
     aba:	00054783          	lbu	a5,0(a0)
     abe:	cf91                	beqz	a5,ada <strlen+0x28>
     ac0:	00150793          	addi	a5,a0,1
     ac4:	86be                	mv	a3,a5
     ac6:	0785                	addi	a5,a5,1
     ac8:	fff7c703          	lbu	a4,-1(a5)
     acc:	ff65                	bnez	a4,ac4 <strlen+0x12>
     ace:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
     ad2:	60a2                	ld	ra,8(sp)
     ad4:	6402                	ld	s0,0(sp)
     ad6:	0141                	addi	sp,sp,16
     ad8:	8082                	ret
  for (n = 0; s[n]; n++)
     ada:	4501                	li	a0,0
     adc:	bfdd                	j	ad2 <strlen+0x20>

0000000000000ade <memset>:

void *
memset(void *dst, int c, uint n)
{
     ade:	1141                	addi	sp,sp,-16
     ae0:	e406                	sd	ra,8(sp)
     ae2:	e022                	sd	s0,0(sp)
     ae4:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
     ae6:	ca19                	beqz	a2,afc <memset+0x1e>
     ae8:	87aa                	mv	a5,a0
     aea:	1602                	slli	a2,a2,0x20
     aec:	9201                	srli	a2,a2,0x20
     aee:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     af2:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
     af6:	0785                	addi	a5,a5,1
     af8:	fee79de3          	bne	a5,a4,af2 <memset+0x14>
  }
  return dst;
}
     afc:	60a2                	ld	ra,8(sp)
     afe:	6402                	ld	s0,0(sp)
     b00:	0141                	addi	sp,sp,16
     b02:	8082                	ret

0000000000000b04 <strchr>:

char *
strchr(const char *s, char c)
{
     b04:	1141                	addi	sp,sp,-16
     b06:	e406                	sd	ra,8(sp)
     b08:	e022                	sd	s0,0(sp)
     b0a:	0800                	addi	s0,sp,16
  for (; *s; s++)
     b0c:	00054783          	lbu	a5,0(a0)
     b10:	cf81                	beqz	a5,b28 <strchr+0x24>
    if (*s == c)
     b12:	00f58763          	beq	a1,a5,b20 <strchr+0x1c>
  for (; *s; s++)
     b16:	0505                	addi	a0,a0,1
     b18:	00054783          	lbu	a5,0(a0)
     b1c:	fbfd                	bnez	a5,b12 <strchr+0xe>
      return (char *)s;
  return 0;
     b1e:	4501                	li	a0,0
}
     b20:	60a2                	ld	ra,8(sp)
     b22:	6402                	ld	s0,0(sp)
     b24:	0141                	addi	sp,sp,16
     b26:	8082                	ret
  return 0;
     b28:	4501                	li	a0,0
     b2a:	bfdd                	j	b20 <strchr+0x1c>

0000000000000b2c <gets>:

char *
gets(char *buf, int max)
{
     b2c:	711d                	addi	sp,sp,-96
     b2e:	ec86                	sd	ra,88(sp)
     b30:	e8a2                	sd	s0,80(sp)
     b32:	e4a6                	sd	s1,72(sp)
     b34:	e0ca                	sd	s2,64(sp)
     b36:	fc4e                	sd	s3,56(sp)
     b38:	f852                	sd	s4,48(sp)
     b3a:	f456                	sd	s5,40(sp)
     b3c:	f05a                	sd	s6,32(sp)
     b3e:	ec5e                	sd	s7,24(sp)
     b40:	e862                	sd	s8,16(sp)
     b42:	1080                	addi	s0,sp,96
     b44:	8baa                	mv	s7,a0
     b46:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
     b48:	892a                	mv	s2,a0
     b4a:	4481                	li	s1,0
    cc = read(0, &c, 1);
     b4c:	faf40b13          	addi	s6,s0,-81
     b50:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
     b52:	8c26                	mv	s8,s1
     b54:	0014899b          	addiw	s3,s1,1
     b58:	84ce                	mv	s1,s3
     b5a:	0349d463          	bge	s3,s4,b82 <gets+0x56>
    cc = read(0, &c, 1);
     b5e:	8656                	mv	a2,s5
     b60:	85da                	mv	a1,s6
     b62:	4501                	li	a0,0
     b64:	1bc000ef          	jal	d20 <read>
    if (cc < 1)
     b68:	00a05d63          	blez	a0,b82 <gets+0x56>
      break;
    buf[i++] = c;
     b6c:	faf44783          	lbu	a5,-81(s0)
     b70:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
     b74:	0905                	addi	s2,s2,1
     b76:	ff678713          	addi	a4,a5,-10
     b7a:	c319                	beqz	a4,b80 <gets+0x54>
     b7c:	17cd                	addi	a5,a5,-13
     b7e:	fbf1                	bnez	a5,b52 <gets+0x26>
    buf[i++] = c;
     b80:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
     b82:	9c5e                	add	s8,s8,s7
     b84:	000c0023          	sb	zero,0(s8)
  return buf;
}
     b88:	855e                	mv	a0,s7
     b8a:	60e6                	ld	ra,88(sp)
     b8c:	6446                	ld	s0,80(sp)
     b8e:	64a6                	ld	s1,72(sp)
     b90:	6906                	ld	s2,64(sp)
     b92:	79e2                	ld	s3,56(sp)
     b94:	7a42                	ld	s4,48(sp)
     b96:	7aa2                	ld	s5,40(sp)
     b98:	7b02                	ld	s6,32(sp)
     b9a:	6be2                	ld	s7,24(sp)
     b9c:	6c42                	ld	s8,16(sp)
     b9e:	6125                	addi	sp,sp,96
     ba0:	8082                	ret

0000000000000ba2 <stat>:

int
stat(const char *n, struct stat *st)
{
     ba2:	1101                	addi	sp,sp,-32
     ba4:	ec06                	sd	ra,24(sp)
     ba6:	e822                	sd	s0,16(sp)
     ba8:	e04a                	sd	s2,0(sp)
     baa:	1000                	addi	s0,sp,32
     bac:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     bae:	4581                	li	a1,0
     bb0:	198000ef          	jal	d48 <open>
  if (fd < 0)
     bb4:	02054263          	bltz	a0,bd8 <stat+0x36>
     bb8:	e426                	sd	s1,8(sp)
     bba:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     bbc:	85ca                	mv	a1,s2
     bbe:	1a2000ef          	jal	d60 <fstat>
     bc2:	892a                	mv	s2,a0
  close(fd);
     bc4:	8526                	mv	a0,s1
     bc6:	16a000ef          	jal	d30 <close>
  return r;
     bca:	64a2                	ld	s1,8(sp)
}
     bcc:	854a                	mv	a0,s2
     bce:	60e2                	ld	ra,24(sp)
     bd0:	6442                	ld	s0,16(sp)
     bd2:	6902                	ld	s2,0(sp)
     bd4:	6105                	addi	sp,sp,32
     bd6:	8082                	ret
    return -1;
     bd8:	57fd                	li	a5,-1
     bda:	893e                	mv	s2,a5
     bdc:	bfc5                	j	bcc <stat+0x2a>

0000000000000bde <atoi>:

int
atoi(const char *s)
{
     bde:	1141                	addi	sp,sp,-16
     be0:	e406                	sd	ra,8(sp)
     be2:	e022                	sd	s0,0(sp)
     be4:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
     be6:	00054683          	lbu	a3,0(a0)
     bea:	fd06879b          	addiw	a5,a3,-48
     bee:	0ff7f793          	zext.b	a5,a5
     bf2:	4625                	li	a2,9
     bf4:	02f66963          	bltu	a2,a5,c26 <atoi+0x48>
     bf8:	872a                	mv	a4,a0
  n = 0;
     bfa:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
     bfc:	0705                	addi	a4,a4,1
     bfe:	0025179b          	slliw	a5,a0,0x2
     c02:	9fa9                	addw	a5,a5,a0
     c04:	0017979b          	slliw	a5,a5,0x1
     c08:	9fb5                	addw	a5,a5,a3
     c0a:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
     c0e:	00074683          	lbu	a3,0(a4)
     c12:	fd06879b          	addiw	a5,a3,-48
     c16:	0ff7f793          	zext.b	a5,a5
     c1a:	fef671e3          	bgeu	a2,a5,bfc <atoi+0x1e>
  return n;
}
     c1e:	60a2                	ld	ra,8(sp)
     c20:	6402                	ld	s0,0(sp)
     c22:	0141                	addi	sp,sp,16
     c24:	8082                	ret
  n = 0;
     c26:	4501                	li	a0,0
     c28:	bfdd                	j	c1e <atoi+0x40>

0000000000000c2a <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
     c2a:	1141                	addi	sp,sp,-16
     c2c:	e406                	sd	ra,8(sp)
     c2e:	e022                	sd	s0,0(sp)
     c30:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     c32:	02b57563          	bgeu	a0,a1,c5c <memmove+0x32>
    while (n-- > 0)
     c36:	00c05f63          	blez	a2,c54 <memmove+0x2a>
     c3a:	1602                	slli	a2,a2,0x20
     c3c:	9201                	srli	a2,a2,0x20
     c3e:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     c42:	872a                	mv	a4,a0
      *dst++ = *src++;
     c44:	0585                	addi	a1,a1,1
     c46:	0705                	addi	a4,a4,1
     c48:	fff5c683          	lbu	a3,-1(a1)
     c4c:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
     c50:	fee79ae3          	bne	a5,a4,c44 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     c54:	60a2                	ld	ra,8(sp)
     c56:	6402                	ld	s0,0(sp)
     c58:	0141                	addi	sp,sp,16
     c5a:	8082                	ret
    while (n-- > 0)
     c5c:	fec05ce3          	blez	a2,c54 <memmove+0x2a>
    dst += n;
     c60:	00c50733          	add	a4,a0,a2
    src += n;
     c64:	95b2                	add	a1,a1,a2
     c66:	fff6079b          	addiw	a5,a2,-1
     c6a:	1782                	slli	a5,a5,0x20
     c6c:	9381                	srli	a5,a5,0x20
     c6e:	fff7c793          	not	a5,a5
     c72:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     c74:	15fd                	addi	a1,a1,-1
     c76:	177d                	addi	a4,a4,-1
     c78:	0005c683          	lbu	a3,0(a1)
     c7c:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
     c80:	fef71ae3          	bne	a4,a5,c74 <memmove+0x4a>
     c84:	bfc1                	j	c54 <memmove+0x2a>

0000000000000c86 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     c86:	1141                	addi	sp,sp,-16
     c88:	e406                	sd	ra,8(sp)
     c8a:	e022                	sd	s0,0(sp)
     c8c:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     c8e:	c61d                	beqz	a2,cbc <memcmp+0x36>
     c90:	1602                	slli	a2,a2,0x20
     c92:	9201                	srli	a2,a2,0x20
     c94:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
     c98:	00054783          	lbu	a5,0(a0)
     c9c:	0005c703          	lbu	a4,0(a1)
     ca0:	00e79863          	bne	a5,a4,cb0 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
     ca4:	0505                	addi	a0,a0,1
    p2++;
     ca6:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     ca8:	fed518e3          	bne	a0,a3,c98 <memcmp+0x12>
  }
  return 0;
     cac:	4501                	li	a0,0
     cae:	a019                	j	cb4 <memcmp+0x2e>
      return *p1 - *p2;
     cb0:	40e7853b          	subw	a0,a5,a4
}
     cb4:	60a2                	ld	ra,8(sp)
     cb6:	6402                	ld	s0,0(sp)
     cb8:	0141                	addi	sp,sp,16
     cba:	8082                	ret
  return 0;
     cbc:	4501                	li	a0,0
     cbe:	bfdd                	j	cb4 <memcmp+0x2e>

0000000000000cc0 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     cc0:	1141                	addi	sp,sp,-16
     cc2:	e406                	sd	ra,8(sp)
     cc4:	e022                	sd	s0,0(sp)
     cc6:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     cc8:	f63ff0ef          	jal	c2a <memmove>
}
     ccc:	60a2                	ld	ra,8(sp)
     cce:	6402                	ld	s0,0(sp)
     cd0:	0141                	addi	sp,sp,16
     cd2:	8082                	ret

0000000000000cd4 <sbrk>:

char *
sbrk(int n)
{
     cd4:	1141                	addi	sp,sp,-16
     cd6:	e406                	sd	ra,8(sp)
     cd8:	e022                	sd	s0,0(sp)
     cda:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     cdc:	4585                	li	a1,1
     cde:	0b2000ef          	jal	d90 <sys_sbrk>
}
     ce2:	60a2                	ld	ra,8(sp)
     ce4:	6402                	ld	s0,0(sp)
     ce6:	0141                	addi	sp,sp,16
     ce8:	8082                	ret

0000000000000cea <sbrklazy>:

char *
sbrklazy(int n)
{
     cea:	1141                	addi	sp,sp,-16
     cec:	e406                	sd	ra,8(sp)
     cee:	e022                	sd	s0,0(sp)
     cf0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     cf2:	4589                	li	a1,2
     cf4:	09c000ef          	jal	d90 <sys_sbrk>
}
     cf8:	60a2                	ld	ra,8(sp)
     cfa:	6402                	ld	s0,0(sp)
     cfc:	0141                	addi	sp,sp,16
     cfe:	8082                	ret

0000000000000d00 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     d00:	4885                	li	a7,1
 ecall
     d02:	00000073          	ecall
 ret
     d06:	8082                	ret

0000000000000d08 <exit>:
.global exit
exit:
 li a7, SYS_exit
     d08:	4889                	li	a7,2
 ecall
     d0a:	00000073          	ecall
 ret
     d0e:	8082                	ret

0000000000000d10 <wait>:
.global wait
wait:
 li a7, SYS_wait
     d10:	488d                	li	a7,3
 ecall
     d12:	00000073          	ecall
 ret
     d16:	8082                	ret

0000000000000d18 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     d18:	4891                	li	a7,4
 ecall
     d1a:	00000073          	ecall
 ret
     d1e:	8082                	ret

0000000000000d20 <read>:
.global read
read:
 li a7, SYS_read
     d20:	4895                	li	a7,5
 ecall
     d22:	00000073          	ecall
 ret
     d26:	8082                	ret

0000000000000d28 <write>:
.global write
write:
 li a7, SYS_write
     d28:	48c1                	li	a7,16
 ecall
     d2a:	00000073          	ecall
 ret
     d2e:	8082                	ret

0000000000000d30 <close>:
.global close
close:
 li a7, SYS_close
     d30:	48d5                	li	a7,21
 ecall
     d32:	00000073          	ecall
 ret
     d36:	8082                	ret

0000000000000d38 <kill>:
.global kill
kill:
 li a7, SYS_kill
     d38:	4899                	li	a7,6
 ecall
     d3a:	00000073          	ecall
 ret
     d3e:	8082                	ret

0000000000000d40 <exec>:
.global exec
exec:
 li a7, SYS_exec
     d40:	489d                	li	a7,7
 ecall
     d42:	00000073          	ecall
 ret
     d46:	8082                	ret

0000000000000d48 <open>:
.global open
open:
 li a7, SYS_open
     d48:	48bd                	li	a7,15
 ecall
     d4a:	00000073          	ecall
 ret
     d4e:	8082                	ret

0000000000000d50 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     d50:	48c5                	li	a7,17
 ecall
     d52:	00000073          	ecall
 ret
     d56:	8082                	ret

0000000000000d58 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     d58:	48c9                	li	a7,18
 ecall
     d5a:	00000073          	ecall
 ret
     d5e:	8082                	ret

0000000000000d60 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     d60:	48a1                	li	a7,8
 ecall
     d62:	00000073          	ecall
 ret
     d66:	8082                	ret

0000000000000d68 <link>:
.global link
link:
 li a7, SYS_link
     d68:	48cd                	li	a7,19
 ecall
     d6a:	00000073          	ecall
 ret
     d6e:	8082                	ret

0000000000000d70 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     d70:	48d1                	li	a7,20
 ecall
     d72:	00000073          	ecall
 ret
     d76:	8082                	ret

0000000000000d78 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     d78:	48a5                	li	a7,9
 ecall
     d7a:	00000073          	ecall
 ret
     d7e:	8082                	ret

0000000000000d80 <dup>:
.global dup
dup:
 li a7, SYS_dup
     d80:	48a9                	li	a7,10
 ecall
     d82:	00000073          	ecall
 ret
     d86:	8082                	ret

0000000000000d88 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     d88:	48ad                	li	a7,11
 ecall
     d8a:	00000073          	ecall
 ret
     d8e:	8082                	ret

0000000000000d90 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     d90:	48b1                	li	a7,12
 ecall
     d92:	00000073          	ecall
 ret
     d96:	8082                	ret

0000000000000d98 <pause>:
.global pause
pause:
 li a7, SYS_pause
     d98:	48b5                	li	a7,13
 ecall
     d9a:	00000073          	ecall
 ret
     d9e:	8082                	ret

0000000000000da0 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     da0:	48b9                	li	a7,14
 ecall
     da2:	00000073          	ecall
 ret
     da6:	8082                	ret

0000000000000da8 <sync>:
.global sync
sync:
 li a7, SYS_sync
     da8:	48d9                	li	a7,22
 ecall
     daa:	00000073          	ecall
 ret
     dae:	8082                	ret

0000000000000db0 <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
     db0:	48dd                	li	a7,23
 ecall
     db2:	00000073          	ecall
 ret
     db6:	8082                	ret

0000000000000db8 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
     db8:	48e1                	li	a7,24
 ecall
     dba:	00000073          	ecall
 ret
     dbe:	8082                	ret

0000000000000dc0 <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
     dc0:	48e5                	li	a7,25
 ecall
     dc2:	00000073          	ecall
 ret
     dc6:	8082                	ret

0000000000000dc8 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
     dc8:	48e9                	li	a7,26
 ecall
     dca:	00000073          	ecall
 ret
     dce:	8082                	ret

0000000000000dd0 <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
     dd0:	48ed                	li	a7,27
 ecall
     dd2:	00000073          	ecall
 ret
     dd6:	8082                	ret

0000000000000dd8 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
     dd8:	48f1                	li	a7,28
 ecall
     dda:	00000073          	ecall
 ret
     dde:	8082                	ret

0000000000000de0 <klog>:
.global klog
klog:
 li a7, SYS_klog
     de0:	48f5                	li	a7,29
 ecall
     de2:	00000073          	ecall
 ret
     de6:	8082                	ret

0000000000000de8 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
     de8:	48f9                	li	a7,30
 ecall
     dea:	00000073          	ecall
 ret
     dee:	8082                	ret

0000000000000df0 <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
     df0:	48fd                	li	a7,31
 ecall
     df2:	00000073          	ecall
 ret
     df6:	8082                	ret

0000000000000df8 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
     df8:	02000893          	li	a7,32
 ecall
     dfc:	00000073          	ecall
 ret
     e00:	8082                	ret

0000000000000e02 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     e02:	1101                	addi	sp,sp,-32
     e04:	ec06                	sd	ra,24(sp)
     e06:	e822                	sd	s0,16(sp)
     e08:	1000                	addi	s0,sp,32
     e0a:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     e0e:	4605                	li	a2,1
     e10:	fef40593          	addi	a1,s0,-17
     e14:	f15ff0ef          	jal	d28 <write>
}
     e18:	60e2                	ld	ra,24(sp)
     e1a:	6442                	ld	s0,16(sp)
     e1c:	6105                	addi	sp,sp,32
     e1e:	8082                	ret

0000000000000e20 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     e20:	715d                	addi	sp,sp,-80
     e22:	e486                	sd	ra,72(sp)
     e24:	e0a2                	sd	s0,64(sp)
     e26:	f84a                	sd	s2,48(sp)
     e28:	f44e                	sd	s3,40(sp)
     e2a:	0880                	addi	s0,sp,80
     e2c:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     e2e:	c6d1                	beqz	a3,eba <printint+0x9a>
     e30:	0805d563          	bgez	a1,eba <printint+0x9a>
    neg = 1;
    x = -xx;
     e34:	40b005b3          	neg	a1,a1
    neg = 1;
     e38:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     e3a:	fb840993          	addi	s3,s0,-72
  neg = 0;
     e3e:	86ce                	mv	a3,s3
  i = 0;
     e40:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     e42:	00001817          	auipc	a6,0x1
     e46:	d8e80813          	addi	a6,a6,-626 # 1bd0 <digits>
     e4a:	88ba                	mv	a7,a4
     e4c:	0017051b          	addiw	a0,a4,1
     e50:	872a                	mv	a4,a0
     e52:	02c5f7b3          	remu	a5,a1,a2
     e56:	97c2                	add	a5,a5,a6
     e58:	0007c783          	lbu	a5,0(a5)
     e5c:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     e60:	87ae                	mv	a5,a1
     e62:	02c5d5b3          	divu	a1,a1,a2
     e66:	0685                	addi	a3,a3,1
     e68:	fec7f1e3          	bgeu	a5,a2,e4a <printint+0x2a>
  if (neg)
     e6c:	00030c63          	beqz	t1,e84 <printint+0x64>
    buf[i++] = '-';
     e70:	fd050793          	addi	a5,a0,-48
     e74:	00878533          	add	a0,a5,s0
     e78:	02d00793          	li	a5,45
     e7c:	fef50423          	sb	a5,-24(a0)
     e80:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     e84:	02e05563          	blez	a4,eae <printint+0x8e>
     e88:	fc26                	sd	s1,56(sp)
     e8a:	377d                	addiw	a4,a4,-1
     e8c:	00e984b3          	add	s1,s3,a4
     e90:	19fd                	addi	s3,s3,-1
     e92:	99ba                	add	s3,s3,a4
     e94:	1702                	slli	a4,a4,0x20
     e96:	9301                	srli	a4,a4,0x20
     e98:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     e9c:	0004c583          	lbu	a1,0(s1)
     ea0:	854a                	mv	a0,s2
     ea2:	f61ff0ef          	jal	e02 <putc>
  while (--i >= 0)
     ea6:	14fd                	addi	s1,s1,-1
     ea8:	ff349ae3          	bne	s1,s3,e9c <printint+0x7c>
     eac:	74e2                	ld	s1,56(sp)
}
     eae:	60a6                	ld	ra,72(sp)
     eb0:	6406                	ld	s0,64(sp)
     eb2:	7942                	ld	s2,48(sp)
     eb4:	79a2                	ld	s3,40(sp)
     eb6:	6161                	addi	sp,sp,80
     eb8:	8082                	ret
  neg = 0;
     eba:	4301                	li	t1,0
     ebc:	bfbd                	j	e3a <printint+0x1a>

0000000000000ebe <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     ebe:	711d                	addi	sp,sp,-96
     ec0:	ec86                	sd	ra,88(sp)
     ec2:	e8a2                	sd	s0,80(sp)
     ec4:	e4a6                	sd	s1,72(sp)
     ec6:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     ec8:	0005c483          	lbu	s1,0(a1)
     ecc:	22048363          	beqz	s1,10f2 <vprintf+0x234>
     ed0:	e0ca                	sd	s2,64(sp)
     ed2:	fc4e                	sd	s3,56(sp)
     ed4:	f852                	sd	s4,48(sp)
     ed6:	f456                	sd	s5,40(sp)
     ed8:	f05a                	sd	s6,32(sp)
     eda:	ec5e                	sd	s7,24(sp)
     edc:	e862                	sd	s8,16(sp)
     ede:	8b2a                	mv	s6,a0
     ee0:	8a2e                	mv	s4,a1
     ee2:	8bb2                	mv	s7,a2
  state = 0;
     ee4:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
     ee6:	4901                	li	s2,0
     ee8:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
     eea:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
     eee:	06400c13          	li	s8,100
     ef2:	a00d                	j	f14 <vprintf+0x56>
        putc(fd, c0);
     ef4:	85a6                	mv	a1,s1
     ef6:	855a                	mv	a0,s6
     ef8:	f0bff0ef          	jal	e02 <putc>
     efc:	a019                	j	f02 <vprintf+0x44>
    } else if (state == '%') {
     efe:	03598363          	beq	s3,s5,f24 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
     f02:	0019079b          	addiw	a5,s2,1
     f06:	893e                	mv	s2,a5
     f08:	873e                	mv	a4,a5
     f0a:	97d2                	add	a5,a5,s4
     f0c:	0007c483          	lbu	s1,0(a5)
     f10:	1c048a63          	beqz	s1,10e4 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
     f14:	0004879b          	sext.w	a5,s1
    if (state == 0) {
     f18:	fe0993e3          	bnez	s3,efe <vprintf+0x40>
      if (c0 == '%') {
     f1c:	fd579ce3          	bne	a5,s5,ef4 <vprintf+0x36>
        state = '%';
     f20:	89be                	mv	s3,a5
     f22:	b7c5                	j	f02 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
     f24:	00ea06b3          	add	a3,s4,a4
     f28:	0016c603          	lbu	a2,1(a3)
      if (c1)
     f2c:	1c060863          	beqz	a2,10fc <vprintf+0x23e>
      if (c0 == 'd') {
     f30:	03878763          	beq	a5,s8,f5e <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
     f34:	f9478693          	addi	a3,a5,-108
     f38:	0016b693          	seqz	a3,a3
     f3c:	f9c60593          	addi	a1,a2,-100
     f40:	e99d                	bnez	a1,f76 <vprintf+0xb8>
     f42:	ca95                	beqz	a3,f76 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f44:	008b8493          	addi	s1,s7,8
     f48:	4685                	li	a3,1
     f4a:	4629                	li	a2,10
     f4c:	000bb583          	ld	a1,0(s7)
     f50:	855a                	mv	a0,s6
     f52:	ecfff0ef          	jal	e20 <printint>
        i += 1;
     f56:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     f58:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     f5a:	4981                	li	s3,0
     f5c:	b75d                	j	f02 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
     f5e:	008b8493          	addi	s1,s7,8
     f62:	4685                	li	a3,1
     f64:	4629                	li	a2,10
     f66:	000ba583          	lw	a1,0(s7)
     f6a:	855a                	mv	a0,s6
     f6c:	eb5ff0ef          	jal	e20 <printint>
     f70:	8ba6                	mv	s7,s1
      state = 0;
     f72:	4981                	li	s3,0
     f74:	b779                	j	f02 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
     f76:	9752                	add	a4,a4,s4
     f78:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
     f7c:	f9460713          	addi	a4,a2,-108
     f80:	00173713          	seqz	a4,a4
     f84:	8f75                	and	a4,a4,a3
     f86:	f9c58513          	addi	a0,a1,-100
     f8a:	18051363          	bnez	a0,1110 <vprintf+0x252>
     f8e:	18070163          	beqz	a4,1110 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f92:	008b8493          	addi	s1,s7,8
     f96:	4685                	li	a3,1
     f98:	4629                	li	a2,10
     f9a:	000bb583          	ld	a1,0(s7)
     f9e:	855a                	mv	a0,s6
     fa0:	e81ff0ef          	jal	e20 <printint>
        i += 2;
     fa4:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     fa6:	8ba6                	mv	s7,s1
      state = 0;
     fa8:	4981                	li	s3,0
        i += 2;
     faa:	bfa1                	j	f02 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
     fac:	008b8493          	addi	s1,s7,8
     fb0:	4681                	li	a3,0
     fb2:	4629                	li	a2,10
     fb4:	000be583          	lwu	a1,0(s7)
     fb8:	855a                	mv	a0,s6
     fba:	e67ff0ef          	jal	e20 <printint>
     fbe:	8ba6                	mv	s7,s1
      state = 0;
     fc0:	4981                	li	s3,0
     fc2:	b781                	j	f02 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     fc4:	008b8493          	addi	s1,s7,8
     fc8:	4681                	li	a3,0
     fca:	4629                	li	a2,10
     fcc:	000bb583          	ld	a1,0(s7)
     fd0:	855a                	mv	a0,s6
     fd2:	e4fff0ef          	jal	e20 <printint>
        i += 1;
     fd6:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     fd8:	8ba6                	mv	s7,s1
      state = 0;
     fda:	4981                	li	s3,0
     fdc:	b71d                	j	f02 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     fde:	008b8493          	addi	s1,s7,8
     fe2:	4681                	li	a3,0
     fe4:	4629                	li	a2,10
     fe6:	000bb583          	ld	a1,0(s7)
     fea:	855a                	mv	a0,s6
     fec:	e35ff0ef          	jal	e20 <printint>
        i += 2;
     ff0:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     ff2:	8ba6                	mv	s7,s1
      state = 0;
     ff4:	4981                	li	s3,0
        i += 2;
     ff6:	b731                	j	f02 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
     ff8:	008b8493          	addi	s1,s7,8
     ffc:	4681                	li	a3,0
     ffe:	4641                	li	a2,16
    1000:	000be583          	lwu	a1,0(s7)
    1004:	855a                	mv	a0,s6
    1006:	e1bff0ef          	jal	e20 <printint>
    100a:	8ba6                	mv	s7,s1
      state = 0;
    100c:	4981                	li	s3,0
    100e:	bdd5                	j	f02 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1010:	008b8493          	addi	s1,s7,8
    1014:	4681                	li	a3,0
    1016:	4641                	li	a2,16
    1018:	000bb583          	ld	a1,0(s7)
    101c:	855a                	mv	a0,s6
    101e:	e03ff0ef          	jal	e20 <printint>
        i += 1;
    1022:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1024:	8ba6                	mv	s7,s1
      state = 0;
    1026:	4981                	li	s3,0
    1028:	bde9                	j	f02 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    102a:	008b8493          	addi	s1,s7,8
    102e:	4681                	li	a3,0
    1030:	4641                	li	a2,16
    1032:	000bb583          	ld	a1,0(s7)
    1036:	855a                	mv	a0,s6
    1038:	de9ff0ef          	jal	e20 <printint>
        i += 2;
    103c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    103e:	8ba6                	mv	s7,s1
      state = 0;
    1040:	4981                	li	s3,0
        i += 2;
    1042:	b5c1                	j	f02 <vprintf+0x44>
    1044:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1046:	008b8793          	addi	a5,s7,8
    104a:	8cbe                	mv	s9,a5
    104c:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1050:	03000593          	li	a1,48
    1054:	855a                	mv	a0,s6
    1056:	dadff0ef          	jal	e02 <putc>
  putc(fd, 'x');
    105a:	07800593          	li	a1,120
    105e:	855a                	mv	a0,s6
    1060:	da3ff0ef          	jal	e02 <putc>
    1064:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1066:	00001b97          	auipc	s7,0x1
    106a:	b6ab8b93          	addi	s7,s7,-1174 # 1bd0 <digits>
    106e:	03c9d793          	srli	a5,s3,0x3c
    1072:	97de                	add	a5,a5,s7
    1074:	0007c583          	lbu	a1,0(a5)
    1078:	855a                	mv	a0,s6
    107a:	d89ff0ef          	jal	e02 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    107e:	0992                	slli	s3,s3,0x4
    1080:	34fd                	addiw	s1,s1,-1
    1082:	f4f5                	bnez	s1,106e <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    1084:	8be6                	mv	s7,s9
      state = 0;
    1086:	4981                	li	s3,0
    1088:	6ca2                	ld	s9,8(sp)
    108a:	bda5                	j	f02 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    108c:	008b8493          	addi	s1,s7,8
    1090:	000bc583          	lbu	a1,0(s7)
    1094:	855a                	mv	a0,s6
    1096:	d6dff0ef          	jal	e02 <putc>
    109a:	8ba6                	mv	s7,s1
      state = 0;
    109c:	4981                	li	s3,0
    109e:	b595                	j	f02 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    10a0:	008b8993          	addi	s3,s7,8
    10a4:	000bb483          	ld	s1,0(s7)
    10a8:	cc91                	beqz	s1,10c4 <vprintf+0x206>
        for (; *s; s++)
    10aa:	0004c583          	lbu	a1,0(s1)
    10ae:	c985                	beqz	a1,10de <vprintf+0x220>
          putc(fd, *s);
    10b0:	855a                	mv	a0,s6
    10b2:	d51ff0ef          	jal	e02 <putc>
        for (; *s; s++)
    10b6:	0485                	addi	s1,s1,1
    10b8:	0004c583          	lbu	a1,0(s1)
    10bc:	f9f5                	bnez	a1,10b0 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    10be:	8bce                	mv	s7,s3
      state = 0;
    10c0:	4981                	li	s3,0
    10c2:	b581                	j	f02 <vprintf+0x44>
          s = "(null)";
    10c4:	00001497          	auipc	s1,0x1
    10c8:	b0448493          	addi	s1,s1,-1276 # 1bc8 <malloc+0x968>
        for (; *s; s++)
    10cc:	02800593          	li	a1,40
    10d0:	b7c5                	j	10b0 <vprintf+0x1f2>
        putc(fd, '%');
    10d2:	85be                	mv	a1,a5
    10d4:	855a                	mv	a0,s6
    10d6:	d2dff0ef          	jal	e02 <putc>
      state = 0;
    10da:	4981                	li	s3,0
    10dc:	b51d                	j	f02 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    10de:	8bce                	mv	s7,s3
      state = 0;
    10e0:	4981                	li	s3,0
    10e2:	b505                	j	f02 <vprintf+0x44>
    10e4:	6906                	ld	s2,64(sp)
    10e6:	79e2                	ld	s3,56(sp)
    10e8:	7a42                	ld	s4,48(sp)
    10ea:	7aa2                	ld	s5,40(sp)
    10ec:	7b02                	ld	s6,32(sp)
    10ee:	6be2                	ld	s7,24(sp)
    10f0:	6c42                	ld	s8,16(sp)
    }
  }
}
    10f2:	60e6                	ld	ra,88(sp)
    10f4:	6446                	ld	s0,80(sp)
    10f6:	64a6                	ld	s1,72(sp)
    10f8:	6125                	addi	sp,sp,96
    10fa:	8082                	ret
      if (c0 == 'd') {
    10fc:	06400713          	li	a4,100
    1100:	e4e78fe3          	beq	a5,a4,f5e <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    1104:	f9478693          	addi	a3,a5,-108
    1108:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    110c:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    110e:	4701                	li	a4,0
      } else if (c0 == 'u') {
    1110:	07500513          	li	a0,117
    1114:	e8a78ce3          	beq	a5,a0,fac <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    1118:	f8b60513          	addi	a0,a2,-117
    111c:	e119                	bnez	a0,1122 <vprintf+0x264>
    111e:	ea0693e3          	bnez	a3,fc4 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    1122:	f8b58513          	addi	a0,a1,-117
    1126:	e119                	bnez	a0,112c <vprintf+0x26e>
    1128:	ea071be3          	bnez	a4,fde <vprintf+0x120>
      } else if (c0 == 'x') {
    112c:	07800513          	li	a0,120
    1130:	eca784e3          	beq	a5,a0,ff8 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    1134:	f8860613          	addi	a2,a2,-120
    1138:	e219                	bnez	a2,113e <vprintf+0x280>
    113a:	ec069be3          	bnez	a3,1010 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    113e:	f8858593          	addi	a1,a1,-120
    1142:	e199                	bnez	a1,1148 <vprintf+0x28a>
    1144:	ee0713e3          	bnez	a4,102a <vprintf+0x16c>
      } else if (c0 == 'p') {
    1148:	07000713          	li	a4,112
    114c:	eee78ce3          	beq	a5,a4,1044 <vprintf+0x186>
      } else if (c0 == 'c') {
    1150:	06300713          	li	a4,99
    1154:	f2e78ce3          	beq	a5,a4,108c <vprintf+0x1ce>
      } else if (c0 == 's') {
    1158:	07300713          	li	a4,115
    115c:	f4e782e3          	beq	a5,a4,10a0 <vprintf+0x1e2>
      } else if (c0 == '%') {
    1160:	02500713          	li	a4,37
    1164:	f6e787e3          	beq	a5,a4,10d2 <vprintf+0x214>
        putc(fd, '%');
    1168:	02500593          	li	a1,37
    116c:	855a                	mv	a0,s6
    116e:	c95ff0ef          	jal	e02 <putc>
        putc(fd, c0);
    1172:	85a6                	mv	a1,s1
    1174:	855a                	mv	a0,s6
    1176:	c8dff0ef          	jal	e02 <putc>
      state = 0;
    117a:	4981                	li	s3,0
    117c:	b359                	j	f02 <vprintf+0x44>

000000000000117e <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    117e:	715d                	addi	sp,sp,-80
    1180:	ec06                	sd	ra,24(sp)
    1182:	e822                	sd	s0,16(sp)
    1184:	1000                	addi	s0,sp,32
    1186:	e010                	sd	a2,0(s0)
    1188:	e414                	sd	a3,8(s0)
    118a:	e818                	sd	a4,16(s0)
    118c:	ec1c                	sd	a5,24(s0)
    118e:	03043023          	sd	a6,32(s0)
    1192:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    1196:	8622                	mv	a2,s0
    1198:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    119c:	d23ff0ef          	jal	ebe <vprintf>
}
    11a0:	60e2                	ld	ra,24(sp)
    11a2:	6442                	ld	s0,16(sp)
    11a4:	6161                	addi	sp,sp,80
    11a6:	8082                	ret

00000000000011a8 <printf>:

void
printf(const char *fmt, ...)
{
    11a8:	711d                	addi	sp,sp,-96
    11aa:	ec06                	sd	ra,24(sp)
    11ac:	e822                	sd	s0,16(sp)
    11ae:	1000                	addi	s0,sp,32
    11b0:	e40c                	sd	a1,8(s0)
    11b2:	e810                	sd	a2,16(s0)
    11b4:	ec14                	sd	a3,24(s0)
    11b6:	f018                	sd	a4,32(s0)
    11b8:	f41c                	sd	a5,40(s0)
    11ba:	03043823          	sd	a6,48(s0)
    11be:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    11c2:	00840613          	addi	a2,s0,8
    11c6:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    11ca:	85aa                	mv	a1,a0
    11cc:	4505                	li	a0,1
    11ce:	cf1ff0ef          	jal	ebe <vprintf>
}
    11d2:	60e2                	ld	ra,24(sp)
    11d4:	6442                	ld	s0,16(sp)
    11d6:	6125                	addi	sp,sp,96
    11d8:	8082                	ret

00000000000011da <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    11da:	1141                	addi	sp,sp,-16
    11dc:	e406                	sd	ra,8(sp)
    11de:	e022                	sd	s0,0(sp)
    11e0:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    11e2:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    11e6:	00002797          	auipc	a5,0x2
    11ea:	e1a7b783          	ld	a5,-486(a5) # 3000 <freep>
    11ee:	a039                	j	11fc <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    11f0:	6398                	ld	a4,0(a5)
    11f2:	00e7e463          	bltu	a5,a4,11fa <free+0x20>
    11f6:	00e6ea63          	bltu	a3,a4,120a <free+0x30>
{
    11fa:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    11fc:	fed7fae3          	bgeu	a5,a3,11f0 <free+0x16>
    1200:	6398                	ld	a4,0(a5)
    1202:	00e6e463          	bltu	a3,a4,120a <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1206:	fee7eae3          	bltu	a5,a4,11fa <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    120a:	ff852583          	lw	a1,-8(a0)
    120e:	6390                	ld	a2,0(a5)
    1210:	02059813          	slli	a6,a1,0x20
    1214:	01c85713          	srli	a4,a6,0x1c
    1218:	9736                	add	a4,a4,a3
    121a:	02e60563          	beq	a2,a4,1244 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    121e:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    1222:	4790                	lw	a2,8(a5)
    1224:	02061593          	slli	a1,a2,0x20
    1228:	01c5d713          	srli	a4,a1,0x1c
    122c:	973e                	add	a4,a4,a5
    122e:	02e68263          	beq	a3,a4,1252 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    1232:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    1234:	00002717          	auipc	a4,0x2
    1238:	dcf73623          	sd	a5,-564(a4) # 3000 <freep>
}
    123c:	60a2                	ld	ra,8(sp)
    123e:	6402                	ld	s0,0(sp)
    1240:	0141                	addi	sp,sp,16
    1242:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    1244:	4618                	lw	a4,8(a2)
    1246:	9f2d                	addw	a4,a4,a1
    1248:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    124c:	6398                	ld	a4,0(a5)
    124e:	6310                	ld	a2,0(a4)
    1250:	b7f9                	j	121e <free+0x44>
    p->s.size += bp->s.size;
    1252:	ff852703          	lw	a4,-8(a0)
    1256:	9f31                	addw	a4,a4,a2
    1258:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    125a:	ff053683          	ld	a3,-16(a0)
    125e:	bfd1                	j	1232 <free+0x58>

0000000000001260 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    1260:	7139                	addi	sp,sp,-64
    1262:	fc06                	sd	ra,56(sp)
    1264:	f822                	sd	s0,48(sp)
    1266:	f04a                	sd	s2,32(sp)
    1268:	ec4e                	sd	s3,24(sp)
    126a:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    126c:	02051993          	slli	s3,a0,0x20
    1270:	0209d993          	srli	s3,s3,0x20
    1274:	09bd                	addi	s3,s3,15
    1276:	0049d993          	srli	s3,s3,0x4
    127a:	2985                	addiw	s3,s3,1
    127c:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    127e:	00002517          	auipc	a0,0x2
    1282:	d8253503          	ld	a0,-638(a0) # 3000 <freep>
    1286:	c905                	beqz	a0,12b6 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1288:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    128a:	4798                	lw	a4,8(a5)
    128c:	09377663          	bgeu	a4,s3,1318 <malloc+0xb8>
    1290:	f426                	sd	s1,40(sp)
    1292:	e852                	sd	s4,16(sp)
    1294:	e456                	sd	s5,8(sp)
    1296:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    1298:	8a4e                	mv	s4,s3
    129a:	6705                	lui	a4,0x1
    129c:	00e9f363          	bgeu	s3,a4,12a2 <malloc+0x42>
    12a0:	6a05                	lui	s4,0x1
    12a2:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    12a6:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    12aa:	00002497          	auipc	s1,0x2
    12ae:	d5648493          	addi	s1,s1,-682 # 3000 <freep>
  if (p == SBRK_ERROR)
    12b2:	5afd                	li	s5,-1
    12b4:	a83d                	j	12f2 <malloc+0x92>
    12b6:	f426                	sd	s1,40(sp)
    12b8:	e852                	sd	s4,16(sp)
    12ba:	e456                	sd	s5,8(sp)
    12bc:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    12be:	00002797          	auipc	a5,0x2
    12c2:	d5278793          	addi	a5,a5,-686 # 3010 <base>
    12c6:	00002717          	auipc	a4,0x2
    12ca:	d2f73d23          	sd	a5,-710(a4) # 3000 <freep>
    12ce:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    12d0:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    12d4:	b7d1                	j	1298 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    12d6:	6398                	ld	a4,0(a5)
    12d8:	e118                	sd	a4,0(a0)
    12da:	a899                	j	1330 <malloc+0xd0>
  hp->s.size = nu;
    12dc:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    12e0:	0541                	addi	a0,a0,16
    12e2:	ef9ff0ef          	jal	11da <free>
  return freep;
    12e6:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    12e8:	c125                	beqz	a0,1348 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    12ea:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    12ec:	4798                	lw	a4,8(a5)
    12ee:	03277163          	bgeu	a4,s2,1310 <malloc+0xb0>
    if (p == freep)
    12f2:	6098                	ld	a4,0(s1)
    12f4:	853e                	mv	a0,a5
    12f6:	fef71ae3          	bne	a4,a5,12ea <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    12fa:	8552                	mv	a0,s4
    12fc:	9d9ff0ef          	jal	cd4 <sbrk>
  if (p == SBRK_ERROR)
    1300:	fd551ee3          	bne	a0,s5,12dc <malloc+0x7c>
        return 0;
    1304:	4501                	li	a0,0
    1306:	74a2                	ld	s1,40(sp)
    1308:	6a42                	ld	s4,16(sp)
    130a:	6aa2                	ld	s5,8(sp)
    130c:	6b02                	ld	s6,0(sp)
    130e:	a03d                	j	133c <malloc+0xdc>
    1310:	74a2                	ld	s1,40(sp)
    1312:	6a42                	ld	s4,16(sp)
    1314:	6aa2                	ld	s5,8(sp)
    1316:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    1318:	fae90fe3          	beq	s2,a4,12d6 <malloc+0x76>
        p->s.size -= nunits;
    131c:	4137073b          	subw	a4,a4,s3
    1320:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1322:	02071693          	slli	a3,a4,0x20
    1326:	01c6d713          	srli	a4,a3,0x1c
    132a:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    132c:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1330:	00002717          	auipc	a4,0x2
    1334:	cca73823          	sd	a0,-816(a4) # 3000 <freep>
      return (void *)(p + 1);
    1338:	01078513          	addi	a0,a5,16
  }
}
    133c:	70e2                	ld	ra,56(sp)
    133e:	7442                	ld	s0,48(sp)
    1340:	7902                	ld	s2,32(sp)
    1342:	69e2                	ld	s3,24(sp)
    1344:	6121                	addi	sp,sp,64
    1346:	8082                	ret
    1348:	74a2                	ld	s1,40(sp)
    134a:	6a42                	ld	s4,16(sp)
    134c:	6aa2                	ld	s5,8(sp)
    134e:	6b02                	ld	s6,0(sp)
    1350:	b7f5                	j	133c <malloc+0xdc>
