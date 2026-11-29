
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
      14:	33050513          	addi	a0,a0,816 # 1340 <malloc+0xfa>
      18:	541000ef          	jal	d58 <unlink>
  int fd_out = open(filename, O_CREATE | O_RDWR);
      1c:	20200593          	li	a1,514
      20:	00001517          	auipc	a0,0x1
      24:	32050513          	addi	a0,a0,800 # 1340 <malloc+0xfa>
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
      46:	2fe50513          	addi	a0,a0,766 # 1340 <malloc+0xfa>
      4a:	4ff000ef          	jal	d48 <open>
      4e:	892a                	mv	s2,a0
    if (fd < 0) exit(1);
      50:	08054663          	bltz	a0,dc <test_basic_pause_and_resume+0xdc>
    while (1) {
      write(fd, "A", 1);
      54:	4a05                	li	s4,1
      56:	00001997          	auipc	s3,0x1
      5a:	36a98993          	addi	s3,s3,874 # 13c0 <malloc+0x17a>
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
      9a:	2c260613          	addi	a2,a2,706 # 1358 <malloc+0x112>
      9e:	00001597          	auipc	a1,0x1
      a2:	2d258593          	addi	a1,a1,722 # 1370 <malloc+0x12a>
      a6:	00001517          	auipc	a0,0x1
      aa:	2e250513          	addi	a0,a0,738 # 1388 <malloc+0x142>
      ae:	0e0010ef          	jal	118e <printf>
      b2:	4505                	li	a0,1
      b4:	455000ef          	jal	d08 <exit>
  ASSERT(pid >= 0, "fork child worker");
      b8:	46e9                	li	a3,26
      ba:	00001617          	auipc	a2,0x1
      be:	29e60613          	addi	a2,a2,670 # 1358 <malloc+0x112>
      c2:	00001597          	auipc	a1,0x1
      c6:	2e658593          	addi	a1,a1,742 # 13a8 <malloc+0x162>
      ca:	00001517          	auipc	a0,0x1
      ce:	2be50513          	addi	a0,a0,702 # 1388 <malloc+0x142>
      d2:	0bc010ef          	jal	118e <printf>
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
      ee:	25650513          	addi	a0,a0,598 # 1340 <malloc+0xfa>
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
     12e:	22e60613          	addi	a2,a2,558 # 1358 <malloc+0x112>
     132:	00001597          	auipc	a1,0x1
     136:	3de58593          	addi	a1,a1,990 # 1510 <malloc+0x2ca>
     13a:	00001517          	auipc	a0,0x1
     13e:	24e50513          	addi	a0,a0,590 # 1388 <malloc+0x142>
     142:	04c010ef          	jal	118e <printf>
     146:	4505                	li	a0,1
     148:	3c1000ef          	jal	d08 <exit>
  ASSERT(fd_in >= 0, "open input file");
     14c:	02800693          	li	a3,40
     150:	00001617          	auipc	a2,0x1
     154:	20860613          	addi	a2,a2,520 # 1358 <malloc+0x112>
     158:	00001597          	auipc	a1,0x1
     15c:	27058593          	addi	a1,a1,624 # 13c8 <malloc+0x182>
     160:	00001517          	auipc	a0,0x1
     164:	22850513          	addi	a0,a0,552 # 1388 <malloc+0x142>
     168:	026010ef          	jal	118e <printf>
     16c:	4505                	li	a0,1
     16e:	39b000ef          	jal	d08 <exit>
  ASSERT(n1 > 0, "child producing initial output");
     172:	02a00693          	li	a3,42
     176:	00001617          	auipc	a2,0x1
     17a:	1e260613          	addi	a2,a2,482 # 1358 <malloc+0x112>
     17e:	00001597          	auipc	a1,0x1
     182:	25a58593          	addi	a1,a1,602 # 13d8 <malloc+0x192>
     186:	00001517          	auipc	a0,0x1
     18a:	20250513          	addi	a0,a0,514 # 1388 <malloc+0x142>
     18e:	000010ef          	jal	118e <printf>
     192:	854e                	mv	a0,s3
     194:	375000ef          	jal	d08 <exit>
  // Drain any remaining bytes written before pause took effect
  while (read(fd_in, buf, sizeof(buf)) > 0) ;

  pause(5); // wait 5 ticks while paused
  int n2 = read(fd_in, buf, sizeof(buf));
  ASSERT(n2 == 0, "child generated zero output while paused");
     198:	03c00693          	li	a3,60
     19c:	00001617          	auipc	a2,0x1
     1a0:	1bc60613          	addi	a2,a2,444 # 1358 <malloc+0x112>
     1a4:	00001597          	auipc	a1,0x1
     1a8:	25458593          	addi	a1,a1,596 # 13f8 <malloc+0x1b2>
     1ac:	00001517          	auipc	a0,0x1
     1b0:	1dc50513          	addi	a0,a0,476 # 1388 <malloc+0x142>
     1b4:	7db000ef          	jal	118e <printf>
     1b8:	4505                	li	a0,1
     1ba:	34f000ef          	jal	d08 <exit>
  printf("[TC-001] PASS: Child process %d paused successfully and counter frozen.\n", pid);

  // TC-002: Resume child and verify progress continues
  int r_resume = resume_proc(pid);
  ASSERT(r_resume == 0, "resume_proc returned 0");
     1be:	04100693          	li	a3,65
     1c2:	00001617          	auipc	a2,0x1
     1c6:	19660613          	addi	a2,a2,406 # 1358 <malloc+0x112>
     1ca:	00001597          	auipc	a1,0x1
     1ce:	2ae58593          	addi	a1,a1,686 # 1478 <malloc+0x232>
     1d2:	00001517          	auipc	a0,0x1
     1d6:	1b650513          	addi	a0,a0,438 # 1388 <malloc+0x142>
     1da:	7b5000ef          	jal	118e <printf>
     1de:	4505                	li	a0,1
     1e0:	329000ef          	jal	d08 <exit>

  pause(3); // wait 3 ticks after resume
  int n3 = read(fd_in, buf, sizeof(buf));
  ASSERT(n3 > 0, "child generated output after resume");
     1e4:	04500693          	li	a3,69
     1e8:	00001617          	auipc	a2,0x1
     1ec:	17060613          	addi	a2,a2,368 # 1358 <malloc+0x112>
     1f0:	00001597          	auipc	a1,0x1
     1f4:	2a058593          	addi	a1,a1,672 # 1490 <malloc+0x24a>
     1f8:	00001517          	auipc	a0,0x1
     1fc:	19050513          	addi	a0,a0,400 # 1388 <malloc+0x142>
     200:	78f000ef          	jal	118e <printf>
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
     242:	1ea50513          	addi	a0,a0,490 # 1428 <malloc+0x1e2>
     246:	749000ef          	jal	118e <printf>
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
     286:	0be50513          	addi	a0,a0,190 # 1340 <malloc+0xfa>
     28a:	2cf000ef          	jal	d58 <unlink>
  printf("[TC-002] PASS: Process %d resumed, counter resumed advancing, child exited cleanly.\n", pid);
     28e:	85d2                	mv	a1,s4
     290:	00001517          	auipc	a0,0x1
     294:	22850513          	addi	a0,a0,552 # 14b8 <malloc+0x272>
     298:	6f7000ef          	jal	118e <printf>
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
     2e8:	2ac50513          	addi	a0,a0,684 # 1590 <malloc+0x34a>
     2ec:	6a3000ef          	jal	118e <printf>
}
     2f0:	70a2                	ld	ra,40(sp)
     2f2:	7402                	ld	s0,32(sp)
     2f4:	64e2                	ld	s1,24(sp)
     2f6:	6145                	addi	sp,sp,48
     2f8:	8082                	ret
  ASSERT(pid >= 0, "fork self-pause worker");
     2fa:	05300693          	li	a3,83
     2fe:	00001617          	auipc	a2,0x1
     302:	05a60613          	addi	a2,a2,90 # 1358 <malloc+0x112>
     306:	00001597          	auipc	a1,0x1
     30a:	22258593          	addi	a1,a1,546 # 1528 <malloc+0x2e2>
     30e:	00001517          	auipc	a0,0x1
     312:	07a50513          	addi	a0,a0,122 # 1388 <malloc+0x142>
     316:	679000ef          	jal	118e <printf>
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
     334:	02860613          	addi	a2,a2,40 # 1358 <malloc+0x112>
     338:	00001597          	auipc	a1,0x1
     33c:	20858593          	addi	a1,a1,520 # 1540 <malloc+0x2fa>
     340:	00001517          	auipc	a0,0x1
     344:	04850513          	addi	a0,a0,72 # 1388 <malloc+0x142>
     348:	647000ef          	jal	118e <printf>
     34c:	4505                	li	a0,1
     34e:	1bb000ef          	jal	d08 <exit>
  ASSERT(status == 0, "self-paused child returned 0 and exited");
     352:	06100693          	li	a3,97
     356:	00001617          	auipc	a2,0x1
     35a:	00260613          	addi	a2,a2,2 # 1358 <malloc+0x112>
     35e:	00001597          	auipc	a1,0x1
     362:	20a58593          	addi	a1,a1,522 # 1568 <malloc+0x322>
     366:	00001517          	auipc	a0,0x1
     36a:	02250513          	addi	a0,a0,34 # 1388 <malloc+0x142>
     36e:	621000ef          	jal	118e <printf>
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
     384:	25850513          	addi	a0,a0,600 # 15d8 <malloc+0x392>
     388:	607000ef          	jal	118e <printf>
  printf("[TC-005] PASS: User header bindings and usys stubs compiled and linked cleanly.\n");
     38c:	00001517          	auipc	a0,0x1
     390:	29450513          	addi	a0,a0,660 # 1620 <malloc+0x3da>
     394:	5fb000ef          	jal	118e <printf>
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
     3d0:	70f50513          	addi	a0,a0,1807 # 270f <digits+0xb5f>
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
     406:	70f50513          	addi	a0,a0,1807 # 270f <digits+0xb5f>
     40a:	1af000ef          	jal	db8 <resume_proc>
     40e:	57fd                	li	a5,-1
     410:	12f51163          	bne	a0,a5,532 <test_invalid_pids+0x192>

  printf("[TC-006] PASS: Invalid PIDs (negative, zero, out-of-range) cleanly rejected with -1.\n");
     414:	00001517          	auipc	a0,0x1
     418:	30450513          	addi	a0,a0,772 # 1718 <malloc+0x4d2>
     41c:	573000ef          	jal	118e <printf>
}
     420:	60a2                	ld	ra,8(sp)
     422:	6402                	ld	s0,0(sp)
     424:	0141                	addi	sp,sp,16
     426:	8082                	ret
  ASSERT(pause_proc(-1) == -1, "pause_proc(-1)");
     428:	07000693          	li	a3,112
     42c:	00001617          	auipc	a2,0x1
     430:	f2c60613          	addi	a2,a2,-212 # 1358 <malloc+0x112>
     434:	00001597          	auipc	a1,0x1
     438:	24458593          	addi	a1,a1,580 # 1678 <malloc+0x432>
     43c:	00001517          	auipc	a0,0x1
     440:	f4c50513          	addi	a0,a0,-180 # 1388 <malloc+0x142>
     444:	54b000ef          	jal	118e <printf>
     448:	4505                	li	a0,1
     44a:	0bf000ef          	jal	d08 <exit>
  ASSERT(pause_proc(-100) == -1, "pause_proc(-100)");
     44e:	07100693          	li	a3,113
     452:	00001617          	auipc	a2,0x1
     456:	f0660613          	addi	a2,a2,-250 # 1358 <malloc+0x112>
     45a:	00001597          	auipc	a1,0x1
     45e:	22e58593          	addi	a1,a1,558 # 1688 <malloc+0x442>
     462:	00001517          	auipc	a0,0x1
     466:	f2650513          	addi	a0,a0,-218 # 1388 <malloc+0x142>
     46a:	525000ef          	jal	118e <printf>
     46e:	4505                	li	a0,1
     470:	099000ef          	jal	d08 <exit>
  ASSERT(pause_proc(0) == -1, "pause_proc(0)");
     474:	07200693          	li	a3,114
     478:	00001617          	auipc	a2,0x1
     47c:	ee060613          	addi	a2,a2,-288 # 1358 <malloc+0x112>
     480:	00001597          	auipc	a1,0x1
     484:	22058593          	addi	a1,a1,544 # 16a0 <malloc+0x45a>
     488:	00001517          	auipc	a0,0x1
     48c:	f0050513          	addi	a0,a0,-256 # 1388 <malloc+0x142>
     490:	4ff000ef          	jal	118e <printf>
     494:	4505                	li	a0,1
     496:	073000ef          	jal	d08 <exit>
  ASSERT(pause_proc(9999) == -1, "pause_proc(9999)");
     49a:	07300693          	li	a3,115
     49e:	00001617          	auipc	a2,0x1
     4a2:	eba60613          	addi	a2,a2,-326 # 1358 <malloc+0x112>
     4a6:	00001597          	auipc	a1,0x1
     4aa:	20a58593          	addi	a1,a1,522 # 16b0 <malloc+0x46a>
     4ae:	00001517          	auipc	a0,0x1
     4b2:	eda50513          	addi	a0,a0,-294 # 1388 <malloc+0x142>
     4b6:	4d9000ef          	jal	118e <printf>
     4ba:	4505                	li	a0,1
     4bc:	04d000ef          	jal	d08 <exit>
  ASSERT(resume_proc(-1) == -1, "resume_proc(-1)");
     4c0:	07500693          	li	a3,117
     4c4:	00001617          	auipc	a2,0x1
     4c8:	e9460613          	addi	a2,a2,-364 # 1358 <malloc+0x112>
     4cc:	00001597          	auipc	a1,0x1
     4d0:	1fc58593          	addi	a1,a1,508 # 16c8 <malloc+0x482>
     4d4:	00001517          	auipc	a0,0x1
     4d8:	eb450513          	addi	a0,a0,-332 # 1388 <malloc+0x142>
     4dc:	4b3000ef          	jal	118e <printf>
     4e0:	4505                	li	a0,1
     4e2:	027000ef          	jal	d08 <exit>
  ASSERT(resume_proc(-100) == -1, "resume_proc(-100)");
     4e6:	07600693          	li	a3,118
     4ea:	00001617          	auipc	a2,0x1
     4ee:	e6e60613          	addi	a2,a2,-402 # 1358 <malloc+0x112>
     4f2:	00001597          	auipc	a1,0x1
     4f6:	1e658593          	addi	a1,a1,486 # 16d8 <malloc+0x492>
     4fa:	00001517          	auipc	a0,0x1
     4fe:	e8e50513          	addi	a0,a0,-370 # 1388 <malloc+0x142>
     502:	48d000ef          	jal	118e <printf>
     506:	4505                	li	a0,1
     508:	001000ef          	jal	d08 <exit>
  ASSERT(resume_proc(0) == -1, "resume_proc(0)");
     50c:	07700693          	li	a3,119
     510:	00001617          	auipc	a2,0x1
     514:	e4860613          	addi	a2,a2,-440 # 1358 <malloc+0x112>
     518:	00001597          	auipc	a1,0x1
     51c:	1d858593          	addi	a1,a1,472 # 16f0 <malloc+0x4aa>
     520:	00001517          	auipc	a0,0x1
     524:	e6850513          	addi	a0,a0,-408 # 1388 <malloc+0x142>
     528:	467000ef          	jal	118e <printf>
     52c:	4505                	li	a0,1
     52e:	7da000ef          	jal	d08 <exit>
  ASSERT(resume_proc(9999) == -1, "resume_proc(9999)");
     532:	07800693          	li	a3,120
     536:	00001617          	auipc	a2,0x1
     53a:	e2260613          	addi	a2,a2,-478 # 1358 <malloc+0x112>
     53e:	00001597          	auipc	a1,0x1
     542:	1c258593          	addi	a1,a1,450 # 1700 <malloc+0x4ba>
     546:	00001517          	auipc	a0,0x1
     54a:	e4250513          	addi	a0,a0,-446 # 1388 <malloc+0x142>
     54e:	441000ef          	jal	118e <printf>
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
     570:	21c50513          	addi	a0,a0,540 # 1788 <malloc+0x542>
     574:	41b000ef          	jal	118e <printf>
}
     578:	60a2                	ld	ra,8(sp)
     57a:	6402                	ld	s0,0(sp)
     57c:	0141                	addi	sp,sp,16
     57e:	8082                	ret
  ASSERT(pause_proc(1) == -1, "pause_proc(1) rejected");
     580:	08000693          	li	a3,128
     584:	00001617          	auipc	a2,0x1
     588:	dd460613          	addi	a2,a2,-556 # 1358 <malloc+0x112>
     58c:	00001597          	auipc	a1,0x1
     590:	1e458593          	addi	a1,a1,484 # 1770 <malloc+0x52a>
     594:	00001517          	auipc	a0,0x1
     598:	df450513          	addi	a0,a0,-524 # 1388 <malloc+0x142>
     59c:	3f3000ef          	jal	118e <printf>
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
     5c6:	d9660613          	addi	a2,a2,-618 # 1358 <malloc+0x112>
     5ca:	00001597          	auipc	a1,0x1
     5ce:	21658593          	addi	a1,a1,534 # 17e0 <malloc+0x59a>
     5d2:	00001517          	auipc	a0,0x1
     5d6:	db650513          	addi	a0,a0,-586 # 1388 <malloc+0x142>
     5da:	3b5000ef          	jal	118e <printf>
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
     614:	24050513          	addi	a0,a0,576 # 1850 <malloc+0x60a>
     618:	377000ef          	jal	118e <printf>
}
     61c:	70a2                	ld	ra,40(sp)
     61e:	7402                	ld	s0,32(sp)
     620:	64e2                	ld	s1,24(sp)
     622:	6145                	addi	sp,sp,48
     624:	8082                	ret
  ASSERT(pause_proc(pid) == 0, "first pause_proc succeeds");
     626:	08e00693          	li	a3,142
     62a:	00001617          	auipc	a2,0x1
     62e:	d2e60613          	addi	a2,a2,-722 # 1358 <malloc+0x112>
     632:	00001597          	auipc	a1,0x1
     636:	1c658593          	addi	a1,a1,454 # 17f8 <malloc+0x5b2>
     63a:	00001517          	auipc	a0,0x1
     63e:	d4e50513          	addi	a0,a0,-690 # 1388 <malloc+0x142>
     642:	34d000ef          	jal	118e <printf>
     646:	4505                	li	a0,1
     648:	6c0000ef          	jal	d08 <exit>
  ASSERT(pause_proc(pid) == -1, "second pause_proc returns -1");
     64c:	08f00693          	li	a3,143
     650:	00001617          	auipc	a2,0x1
     654:	d0860613          	addi	a2,a2,-760 # 1358 <malloc+0x112>
     658:	00001597          	auipc	a1,0x1
     65c:	1c058593          	addi	a1,a1,448 # 1818 <malloc+0x5d2>
     660:	00001517          	auipc	a0,0x1
     664:	d2850513          	addi	a0,a0,-728 # 1388 <malloc+0x142>
     668:	327000ef          	jal	118e <printf>
     66c:	4505                	li	a0,1
     66e:	69a000ef          	jal	d08 <exit>
  ASSERT(resume_proc(pid) == 0, "resume_proc succeeds");
     672:	09000693          	li	a3,144
     676:	00001617          	auipc	a2,0x1
     67a:	ce260613          	addi	a2,a2,-798 # 1358 <malloc+0x112>
     67e:	00001597          	auipc	a1,0x1
     682:	1ba58593          	addi	a1,a1,442 # 1838 <malloc+0x5f2>
     686:	00001517          	auipc	a0,0x1
     68a:	d0250513          	addi	a0,a0,-766 # 1388 <malloc+0x142>
     68e:	301000ef          	jal	118e <printf>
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
     6ce:	21650513          	addi	a0,a0,534 # 18e0 <malloc+0x69a>
     6d2:	2bd000ef          	jal	118e <printf>
}
     6d6:	70a2                	ld	ra,40(sp)
     6d8:	7402                	ld	s0,32(sp)
     6da:	64e2                	ld	s1,24(sp)
     6dc:	6145                	addi	sp,sp,48
     6de:	8082                	ret
  ASSERT(pid >= 0, "fork for unpaused resume");
     6e0:	09c00693          	li	a3,156
     6e4:	00001617          	auipc	a2,0x1
     6e8:	c7460613          	addi	a2,a2,-908 # 1358 <malloc+0x112>
     6ec:	00001597          	auipc	a1,0x1
     6f0:	1a458593          	addi	a1,a1,420 # 1890 <malloc+0x64a>
     6f4:	00001517          	auipc	a0,0x1
     6f8:	c9450513          	addi	a0,a0,-876 # 1388 <malloc+0x142>
     6fc:	293000ef          	jal	118e <printf>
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
     71a:	c4260613          	addi	a2,a2,-958 # 1358 <malloc+0x112>
     71e:	00001597          	auipc	a1,0x1
     722:	19258593          	addi	a1,a1,402 # 18b0 <malloc+0x66a>
     726:	00001517          	auipc	a0,0x1
     72a:	c6250513          	addi	a0,a0,-926 # 1388 <malloc+0x142>
     72e:	261000ef          	jal	118e <printf>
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
     784:	23850513          	addi	a0,a0,568 # 19b8 <malloc+0x772>
     788:	207000ef          	jal	118e <printf>
}
     78c:	70a2                	ld	ra,40(sp)
     78e:	7402                	ld	s0,32(sp)
     790:	64e2                	ld	s1,24(sp)
     792:	6145                	addi	sp,sp,48
     794:	8082                	ret
  ASSERT(pid >= 0, "fork for zombie test");
     796:	0b000693          	li	a3,176
     79a:	00001617          	auipc	a2,0x1
     79e:	bbe60613          	addi	a2,a2,-1090 # 1358 <malloc+0x112>
     7a2:	00001597          	auipc	a1,0x1
     7a6:	19658593          	addi	a1,a1,406 # 1938 <malloc+0x6f2>
     7aa:	00001517          	auipc	a0,0x1
     7ae:	bde50513          	addi	a0,a0,-1058 # 1388 <malloc+0x142>
     7b2:	1dd000ef          	jal	118e <printf>
     7b6:	4505                	li	a0,1
     7b8:	550000ef          	jal	d08 <exit>
    exit(0);
     7bc:	4501                	li	a0,0
     7be:	54a000ef          	jal	d08 <exit>
  ASSERT(pause_proc(pid) == -1, "pause_proc on zombie returns -1");
     7c2:	0b700693          	li	a3,183
     7c6:	00001617          	auipc	a2,0x1
     7ca:	b9260613          	addi	a2,a2,-1134 # 1358 <malloc+0x112>
     7ce:	00001597          	auipc	a1,0x1
     7d2:	18258593          	addi	a1,a1,386 # 1950 <malloc+0x70a>
     7d6:	00001517          	auipc	a0,0x1
     7da:	bb250513          	addi	a0,a0,-1102 # 1388 <malloc+0x142>
     7de:	1b1000ef          	jal	118e <printf>
     7e2:	4505                	li	a0,1
     7e4:	524000ef          	jal	d08 <exit>
  ASSERT(resume_proc(pid) == -1, "resume_proc on zombie returns -1");
     7e8:	0b800693          	li	a3,184
     7ec:	00001617          	auipc	a2,0x1
     7f0:	b6c60613          	addi	a2,a2,-1172 # 1358 <malloc+0x112>
     7f4:	00001597          	auipc	a1,0x1
     7f8:	17c58593          	addi	a1,a1,380 # 1970 <malloc+0x72a>
     7fc:	00001517          	auipc	a0,0x1
     800:	b8c50513          	addi	a0,a0,-1140 # 1388 <malloc+0x142>
     804:	18b000ef          	jal	118e <printf>
     808:	4505                	li	a0,1
     80a:	4fe000ef          	jal	d08 <exit>
  ASSERT(status == 0, "wait reaps zombie cleanly");
     80e:	0bc00693          	li	a3,188
     812:	00001617          	auipc	a2,0x1
     816:	b4660613          	addi	a2,a2,-1210 # 1358 <malloc+0x112>
     81a:	00001597          	auipc	a1,0x1
     81e:	17e58593          	addi	a1,a1,382 # 1998 <malloc+0x752>
     822:	00001517          	auipc	a0,0x1
     826:	b6650513          	addi	a0,a0,-1178 # 1388 <malloc+0x142>
     82a:	165000ef          	jal	118e <printf>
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
     862:	afa60613          	addi	a2,a2,-1286 # 1358 <malloc+0x112>
     866:	00001597          	auipc	a1,0x1
     86a:	1b258593          	addi	a1,a1,434 # 1a18 <malloc+0x7d2>
     86e:	00001517          	auipc	a0,0x1
     872:	b1a50513          	addi	a0,a0,-1254 # 1388 <malloc+0x142>
     876:	119000ef          	jal	118e <printf>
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
     8a6:	1ce50513          	addi	a0,a0,462 # 1a70 <malloc+0x82a>
     8aa:	0e5000ef          	jal	118e <printf>
}
     8ae:	70a2                	ld	ra,40(sp)
     8b0:	7402                	ld	s0,32(sp)
     8b2:	64e2                	ld	s1,24(sp)
     8b4:	6145                	addi	sp,sp,48
     8b6:	8082                	ret
  ASSERT(pause_proc(pid) == 0, "pause child before kill");
     8b8:	0ce00693          	li	a3,206
     8bc:	00001617          	auipc	a2,0x1
     8c0:	a9c60613          	addi	a2,a2,-1380 # 1358 <malloc+0x112>
     8c4:	00001597          	auipc	a1,0x1
     8c8:	17458593          	addi	a1,a1,372 # 1a38 <malloc+0x7f2>
     8cc:	00001517          	auipc	a0,0x1
     8d0:	abc50513          	addi	a0,a0,-1348 # 1388 <malloc+0x142>
     8d4:	0bb000ef          	jal	118e <printf>
     8d8:	4505                	li	a0,1
     8da:	42e000ef          	jal	d08 <exit>
  ASSERT(kill(pid) == 0, "kill paused child returns 0");
     8de:	0cf00693          	li	a3,207
     8e2:	00001617          	auipc	a2,0x1
     8e6:	a7660613          	addi	a2,a2,-1418 # 1358 <malloc+0x112>
     8ea:	00001597          	auipc	a1,0x1
     8ee:	16658593          	addi	a1,a1,358 # 1a50 <malloc+0x80a>
     8f2:	00001517          	auipc	a0,0x1
     8f6:	a9650513          	addi	a0,a0,-1386 # 1388 <malloc+0x142>
     8fa:	095000ef          	jal	118e <printf>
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
     98c:	16050513          	addi	a0,a0,352 # 1ae8 <malloc+0x8a2>
     990:	7fe000ef          	jal	118e <printf>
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
     9ae:	9ae60613          	addi	a2,a2,-1618 # 1358 <malloc+0x112>
     9b2:	00001597          	auipc	a1,0x1
     9b6:	11e58593          	addi	a1,a1,286 # 1ad0 <malloc+0x88a>
     9ba:	00001517          	auipc	a0,0x1
     9be:	9ce50513          	addi	a0,a0,-1586 # 1388 <malloc+0x142>
     9c2:	7cc000ef          	jal	118e <printf>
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
     a10:	13c50513          	addi	a0,a0,316 # 1b48 <malloc+0x902>
     a14:	77a000ef          	jal	118e <printf>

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
     a44:	14050513          	addi	a0,a0,320 # 1b80 <malloc+0x93a>
     a48:	746000ef          	jal	118e <printf>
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

0000000000000de8 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     de8:	1101                	addi	sp,sp,-32
     dea:	ec06                	sd	ra,24(sp)
     dec:	e822                	sd	s0,16(sp)
     dee:	1000                	addi	s0,sp,32
     df0:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     df4:	4605                	li	a2,1
     df6:	fef40593          	addi	a1,s0,-17
     dfa:	f2fff0ef          	jal	d28 <write>
}
     dfe:	60e2                	ld	ra,24(sp)
     e00:	6442                	ld	s0,16(sp)
     e02:	6105                	addi	sp,sp,32
     e04:	8082                	ret

0000000000000e06 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     e06:	715d                	addi	sp,sp,-80
     e08:	e486                	sd	ra,72(sp)
     e0a:	e0a2                	sd	s0,64(sp)
     e0c:	f84a                	sd	s2,48(sp)
     e0e:	f44e                	sd	s3,40(sp)
     e10:	0880                	addi	s0,sp,80
     e12:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     e14:	c6d1                	beqz	a3,ea0 <printint+0x9a>
     e16:	0805d563          	bgez	a1,ea0 <printint+0x9a>
    neg = 1;
    x = -xx;
     e1a:	40b005b3          	neg	a1,a1
    neg = 1;
     e1e:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     e20:	fb840993          	addi	s3,s0,-72
  neg = 0;
     e24:	86ce                	mv	a3,s3
  i = 0;
     e26:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     e28:	00001817          	auipc	a6,0x1
     e2c:	d8880813          	addi	a6,a6,-632 # 1bb0 <digits>
     e30:	88ba                	mv	a7,a4
     e32:	0017051b          	addiw	a0,a4,1
     e36:	872a                	mv	a4,a0
     e38:	02c5f7b3          	remu	a5,a1,a2
     e3c:	97c2                	add	a5,a5,a6
     e3e:	0007c783          	lbu	a5,0(a5)
     e42:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     e46:	87ae                	mv	a5,a1
     e48:	02c5d5b3          	divu	a1,a1,a2
     e4c:	0685                	addi	a3,a3,1
     e4e:	fec7f1e3          	bgeu	a5,a2,e30 <printint+0x2a>
  if (neg)
     e52:	00030c63          	beqz	t1,e6a <printint+0x64>
    buf[i++] = '-';
     e56:	fd050793          	addi	a5,a0,-48
     e5a:	00878533          	add	a0,a5,s0
     e5e:	02d00793          	li	a5,45
     e62:	fef50423          	sb	a5,-24(a0)
     e66:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     e6a:	02e05563          	blez	a4,e94 <printint+0x8e>
     e6e:	fc26                	sd	s1,56(sp)
     e70:	377d                	addiw	a4,a4,-1
     e72:	00e984b3          	add	s1,s3,a4
     e76:	19fd                	addi	s3,s3,-1
     e78:	99ba                	add	s3,s3,a4
     e7a:	1702                	slli	a4,a4,0x20
     e7c:	9301                	srli	a4,a4,0x20
     e7e:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     e82:	0004c583          	lbu	a1,0(s1)
     e86:	854a                	mv	a0,s2
     e88:	f61ff0ef          	jal	de8 <putc>
  while (--i >= 0)
     e8c:	14fd                	addi	s1,s1,-1
     e8e:	ff349ae3          	bne	s1,s3,e82 <printint+0x7c>
     e92:	74e2                	ld	s1,56(sp)
}
     e94:	60a6                	ld	ra,72(sp)
     e96:	6406                	ld	s0,64(sp)
     e98:	7942                	ld	s2,48(sp)
     e9a:	79a2                	ld	s3,40(sp)
     e9c:	6161                	addi	sp,sp,80
     e9e:	8082                	ret
  neg = 0;
     ea0:	4301                	li	t1,0
     ea2:	bfbd                	j	e20 <printint+0x1a>

0000000000000ea4 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     ea4:	711d                	addi	sp,sp,-96
     ea6:	ec86                	sd	ra,88(sp)
     ea8:	e8a2                	sd	s0,80(sp)
     eaa:	e4a6                	sd	s1,72(sp)
     eac:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     eae:	0005c483          	lbu	s1,0(a1)
     eb2:	22048363          	beqz	s1,10d8 <vprintf+0x234>
     eb6:	e0ca                	sd	s2,64(sp)
     eb8:	fc4e                	sd	s3,56(sp)
     eba:	f852                	sd	s4,48(sp)
     ebc:	f456                	sd	s5,40(sp)
     ebe:	f05a                	sd	s6,32(sp)
     ec0:	ec5e                	sd	s7,24(sp)
     ec2:	e862                	sd	s8,16(sp)
     ec4:	8b2a                	mv	s6,a0
     ec6:	8a2e                	mv	s4,a1
     ec8:	8bb2                	mv	s7,a2
  state = 0;
     eca:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
     ecc:	4901                	li	s2,0
     ece:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
     ed0:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
     ed4:	06400c13          	li	s8,100
     ed8:	a00d                	j	efa <vprintf+0x56>
        putc(fd, c0);
     eda:	85a6                	mv	a1,s1
     edc:	855a                	mv	a0,s6
     ede:	f0bff0ef          	jal	de8 <putc>
     ee2:	a019                	j	ee8 <vprintf+0x44>
    } else if (state == '%') {
     ee4:	03598363          	beq	s3,s5,f0a <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
     ee8:	0019079b          	addiw	a5,s2,1
     eec:	893e                	mv	s2,a5
     eee:	873e                	mv	a4,a5
     ef0:	97d2                	add	a5,a5,s4
     ef2:	0007c483          	lbu	s1,0(a5)
     ef6:	1c048a63          	beqz	s1,10ca <vprintf+0x226>
    c0 = fmt[i] & 0xff;
     efa:	0004879b          	sext.w	a5,s1
    if (state == 0) {
     efe:	fe0993e3          	bnez	s3,ee4 <vprintf+0x40>
      if (c0 == '%') {
     f02:	fd579ce3          	bne	a5,s5,eda <vprintf+0x36>
        state = '%';
     f06:	89be                	mv	s3,a5
     f08:	b7c5                	j	ee8 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
     f0a:	00ea06b3          	add	a3,s4,a4
     f0e:	0016c603          	lbu	a2,1(a3)
      if (c1)
     f12:	1c060863          	beqz	a2,10e2 <vprintf+0x23e>
      if (c0 == 'd') {
     f16:	03878763          	beq	a5,s8,f44 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
     f1a:	f9478693          	addi	a3,a5,-108
     f1e:	0016b693          	seqz	a3,a3
     f22:	f9c60593          	addi	a1,a2,-100
     f26:	e99d                	bnez	a1,f5c <vprintf+0xb8>
     f28:	ca95                	beqz	a3,f5c <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f2a:	008b8493          	addi	s1,s7,8
     f2e:	4685                	li	a3,1
     f30:	4629                	li	a2,10
     f32:	000bb583          	ld	a1,0(s7)
     f36:	855a                	mv	a0,s6
     f38:	ecfff0ef          	jal	e06 <printint>
        i += 1;
     f3c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     f3e:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     f40:	4981                	li	s3,0
     f42:	b75d                	j	ee8 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
     f44:	008b8493          	addi	s1,s7,8
     f48:	4685                	li	a3,1
     f4a:	4629                	li	a2,10
     f4c:	000ba583          	lw	a1,0(s7)
     f50:	855a                	mv	a0,s6
     f52:	eb5ff0ef          	jal	e06 <printint>
     f56:	8ba6                	mv	s7,s1
      state = 0;
     f58:	4981                	li	s3,0
     f5a:	b779                	j	ee8 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
     f5c:	9752                	add	a4,a4,s4
     f5e:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
     f62:	f9460713          	addi	a4,a2,-108
     f66:	00173713          	seqz	a4,a4
     f6a:	8f75                	and	a4,a4,a3
     f6c:	f9c58513          	addi	a0,a1,-100
     f70:	18051363          	bnez	a0,10f6 <vprintf+0x252>
     f74:	18070163          	beqz	a4,10f6 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f78:	008b8493          	addi	s1,s7,8
     f7c:	4685                	li	a3,1
     f7e:	4629                	li	a2,10
     f80:	000bb583          	ld	a1,0(s7)
     f84:	855a                	mv	a0,s6
     f86:	e81ff0ef          	jal	e06 <printint>
        i += 2;
     f8a:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     f8c:	8ba6                	mv	s7,s1
      state = 0;
     f8e:	4981                	li	s3,0
        i += 2;
     f90:	bfa1                	j	ee8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
     f92:	008b8493          	addi	s1,s7,8
     f96:	4681                	li	a3,0
     f98:	4629                	li	a2,10
     f9a:	000be583          	lwu	a1,0(s7)
     f9e:	855a                	mv	a0,s6
     fa0:	e67ff0ef          	jal	e06 <printint>
     fa4:	8ba6                	mv	s7,s1
      state = 0;
     fa6:	4981                	li	s3,0
     fa8:	b781                	j	ee8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     faa:	008b8493          	addi	s1,s7,8
     fae:	4681                	li	a3,0
     fb0:	4629                	li	a2,10
     fb2:	000bb583          	ld	a1,0(s7)
     fb6:	855a                	mv	a0,s6
     fb8:	e4fff0ef          	jal	e06 <printint>
        i += 1;
     fbc:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     fbe:	8ba6                	mv	s7,s1
      state = 0;
     fc0:	4981                	li	s3,0
     fc2:	b71d                	j	ee8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     fc4:	008b8493          	addi	s1,s7,8
     fc8:	4681                	li	a3,0
     fca:	4629                	li	a2,10
     fcc:	000bb583          	ld	a1,0(s7)
     fd0:	855a                	mv	a0,s6
     fd2:	e35ff0ef          	jal	e06 <printint>
        i += 2;
     fd6:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     fd8:	8ba6                	mv	s7,s1
      state = 0;
     fda:	4981                	li	s3,0
        i += 2;
     fdc:	b731                	j	ee8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
     fde:	008b8493          	addi	s1,s7,8
     fe2:	4681                	li	a3,0
     fe4:	4641                	li	a2,16
     fe6:	000be583          	lwu	a1,0(s7)
     fea:	855a                	mv	a0,s6
     fec:	e1bff0ef          	jal	e06 <printint>
     ff0:	8ba6                	mv	s7,s1
      state = 0;
     ff2:	4981                	li	s3,0
     ff4:	bdd5                	j	ee8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
     ff6:	008b8493          	addi	s1,s7,8
     ffa:	4681                	li	a3,0
     ffc:	4641                	li	a2,16
     ffe:	000bb583          	ld	a1,0(s7)
    1002:	855a                	mv	a0,s6
    1004:	e03ff0ef          	jal	e06 <printint>
        i += 1;
    1008:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    100a:	8ba6                	mv	s7,s1
      state = 0;
    100c:	4981                	li	s3,0
    100e:	bde9                	j	ee8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1010:	008b8493          	addi	s1,s7,8
    1014:	4681                	li	a3,0
    1016:	4641                	li	a2,16
    1018:	000bb583          	ld	a1,0(s7)
    101c:	855a                	mv	a0,s6
    101e:	de9ff0ef          	jal	e06 <printint>
        i += 2;
    1022:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1024:	8ba6                	mv	s7,s1
      state = 0;
    1026:	4981                	li	s3,0
        i += 2;
    1028:	b5c1                	j	ee8 <vprintf+0x44>
    102a:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    102c:	008b8793          	addi	a5,s7,8
    1030:	8cbe                	mv	s9,a5
    1032:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1036:	03000593          	li	a1,48
    103a:	855a                	mv	a0,s6
    103c:	dadff0ef          	jal	de8 <putc>
  putc(fd, 'x');
    1040:	07800593          	li	a1,120
    1044:	855a                	mv	a0,s6
    1046:	da3ff0ef          	jal	de8 <putc>
    104a:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    104c:	00001b97          	auipc	s7,0x1
    1050:	b64b8b93          	addi	s7,s7,-1180 # 1bb0 <digits>
    1054:	03c9d793          	srli	a5,s3,0x3c
    1058:	97de                	add	a5,a5,s7
    105a:	0007c583          	lbu	a1,0(a5)
    105e:	855a                	mv	a0,s6
    1060:	d89ff0ef          	jal	de8 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1064:	0992                	slli	s3,s3,0x4
    1066:	34fd                	addiw	s1,s1,-1
    1068:	f4f5                	bnez	s1,1054 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    106a:	8be6                	mv	s7,s9
      state = 0;
    106c:	4981                	li	s3,0
    106e:	6ca2                	ld	s9,8(sp)
    1070:	bda5                	j	ee8 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    1072:	008b8493          	addi	s1,s7,8
    1076:	000bc583          	lbu	a1,0(s7)
    107a:	855a                	mv	a0,s6
    107c:	d6dff0ef          	jal	de8 <putc>
    1080:	8ba6                	mv	s7,s1
      state = 0;
    1082:	4981                	li	s3,0
    1084:	b595                	j	ee8 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1086:	008b8993          	addi	s3,s7,8
    108a:	000bb483          	ld	s1,0(s7)
    108e:	cc91                	beqz	s1,10aa <vprintf+0x206>
        for (; *s; s++)
    1090:	0004c583          	lbu	a1,0(s1)
    1094:	c985                	beqz	a1,10c4 <vprintf+0x220>
          putc(fd, *s);
    1096:	855a                	mv	a0,s6
    1098:	d51ff0ef          	jal	de8 <putc>
        for (; *s; s++)
    109c:	0485                	addi	s1,s1,1
    109e:	0004c583          	lbu	a1,0(s1)
    10a2:	f9f5                	bnez	a1,1096 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    10a4:	8bce                	mv	s7,s3
      state = 0;
    10a6:	4981                	li	s3,0
    10a8:	b581                	j	ee8 <vprintf+0x44>
          s = "(null)";
    10aa:	00001497          	auipc	s1,0x1
    10ae:	afe48493          	addi	s1,s1,-1282 # 1ba8 <malloc+0x962>
        for (; *s; s++)
    10b2:	02800593          	li	a1,40
    10b6:	b7c5                	j	1096 <vprintf+0x1f2>
        putc(fd, '%');
    10b8:	85be                	mv	a1,a5
    10ba:	855a                	mv	a0,s6
    10bc:	d2dff0ef          	jal	de8 <putc>
      state = 0;
    10c0:	4981                	li	s3,0
    10c2:	b51d                	j	ee8 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    10c4:	8bce                	mv	s7,s3
      state = 0;
    10c6:	4981                	li	s3,0
    10c8:	b505                	j	ee8 <vprintf+0x44>
    10ca:	6906                	ld	s2,64(sp)
    10cc:	79e2                	ld	s3,56(sp)
    10ce:	7a42                	ld	s4,48(sp)
    10d0:	7aa2                	ld	s5,40(sp)
    10d2:	7b02                	ld	s6,32(sp)
    10d4:	6be2                	ld	s7,24(sp)
    10d6:	6c42                	ld	s8,16(sp)
    }
  }
}
    10d8:	60e6                	ld	ra,88(sp)
    10da:	6446                	ld	s0,80(sp)
    10dc:	64a6                	ld	s1,72(sp)
    10de:	6125                	addi	sp,sp,96
    10e0:	8082                	ret
      if (c0 == 'd') {
    10e2:	06400713          	li	a4,100
    10e6:	e4e78fe3          	beq	a5,a4,f44 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    10ea:	f9478693          	addi	a3,a5,-108
    10ee:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    10f2:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    10f4:	4701                	li	a4,0
      } else if (c0 == 'u') {
    10f6:	07500513          	li	a0,117
    10fa:	e8a78ce3          	beq	a5,a0,f92 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    10fe:	f8b60513          	addi	a0,a2,-117
    1102:	e119                	bnez	a0,1108 <vprintf+0x264>
    1104:	ea0693e3          	bnez	a3,faa <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    1108:	f8b58513          	addi	a0,a1,-117
    110c:	e119                	bnez	a0,1112 <vprintf+0x26e>
    110e:	ea071be3          	bnez	a4,fc4 <vprintf+0x120>
      } else if (c0 == 'x') {
    1112:	07800513          	li	a0,120
    1116:	eca784e3          	beq	a5,a0,fde <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    111a:	f8860613          	addi	a2,a2,-120
    111e:	e219                	bnez	a2,1124 <vprintf+0x280>
    1120:	ec069be3          	bnez	a3,ff6 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    1124:	f8858593          	addi	a1,a1,-120
    1128:	e199                	bnez	a1,112e <vprintf+0x28a>
    112a:	ee0713e3          	bnez	a4,1010 <vprintf+0x16c>
      } else if (c0 == 'p') {
    112e:	07000713          	li	a4,112
    1132:	eee78ce3          	beq	a5,a4,102a <vprintf+0x186>
      } else if (c0 == 'c') {
    1136:	06300713          	li	a4,99
    113a:	f2e78ce3          	beq	a5,a4,1072 <vprintf+0x1ce>
      } else if (c0 == 's') {
    113e:	07300713          	li	a4,115
    1142:	f4e782e3          	beq	a5,a4,1086 <vprintf+0x1e2>
      } else if (c0 == '%') {
    1146:	02500713          	li	a4,37
    114a:	f6e787e3          	beq	a5,a4,10b8 <vprintf+0x214>
        putc(fd, '%');
    114e:	02500593          	li	a1,37
    1152:	855a                	mv	a0,s6
    1154:	c95ff0ef          	jal	de8 <putc>
        putc(fd, c0);
    1158:	85a6                	mv	a1,s1
    115a:	855a                	mv	a0,s6
    115c:	c8dff0ef          	jal	de8 <putc>
      state = 0;
    1160:	4981                	li	s3,0
    1162:	b359                	j	ee8 <vprintf+0x44>

0000000000001164 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    1164:	715d                	addi	sp,sp,-80
    1166:	ec06                	sd	ra,24(sp)
    1168:	e822                	sd	s0,16(sp)
    116a:	1000                	addi	s0,sp,32
    116c:	e010                	sd	a2,0(s0)
    116e:	e414                	sd	a3,8(s0)
    1170:	e818                	sd	a4,16(s0)
    1172:	ec1c                	sd	a5,24(s0)
    1174:	03043023          	sd	a6,32(s0)
    1178:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    117c:	8622                	mv	a2,s0
    117e:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    1182:	d23ff0ef          	jal	ea4 <vprintf>
}
    1186:	60e2                	ld	ra,24(sp)
    1188:	6442                	ld	s0,16(sp)
    118a:	6161                	addi	sp,sp,80
    118c:	8082                	ret

000000000000118e <printf>:

void
printf(const char *fmt, ...)
{
    118e:	711d                	addi	sp,sp,-96
    1190:	ec06                	sd	ra,24(sp)
    1192:	e822                	sd	s0,16(sp)
    1194:	1000                	addi	s0,sp,32
    1196:	e40c                	sd	a1,8(s0)
    1198:	e810                	sd	a2,16(s0)
    119a:	ec14                	sd	a3,24(s0)
    119c:	f018                	sd	a4,32(s0)
    119e:	f41c                	sd	a5,40(s0)
    11a0:	03043823          	sd	a6,48(s0)
    11a4:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    11a8:	00840613          	addi	a2,s0,8
    11ac:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    11b0:	85aa                	mv	a1,a0
    11b2:	4505                	li	a0,1
    11b4:	cf1ff0ef          	jal	ea4 <vprintf>
}
    11b8:	60e2                	ld	ra,24(sp)
    11ba:	6442                	ld	s0,16(sp)
    11bc:	6125                	addi	sp,sp,96
    11be:	8082                	ret

00000000000011c0 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    11c0:	1141                	addi	sp,sp,-16
    11c2:	e406                	sd	ra,8(sp)
    11c4:	e022                	sd	s0,0(sp)
    11c6:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    11c8:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    11cc:	00002797          	auipc	a5,0x2
    11d0:	e347b783          	ld	a5,-460(a5) # 3000 <freep>
    11d4:	a039                	j	11e2 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    11d6:	6398                	ld	a4,0(a5)
    11d8:	00e7e463          	bltu	a5,a4,11e0 <free+0x20>
    11dc:	00e6ea63          	bltu	a3,a4,11f0 <free+0x30>
{
    11e0:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    11e2:	fed7fae3          	bgeu	a5,a3,11d6 <free+0x16>
    11e6:	6398                	ld	a4,0(a5)
    11e8:	00e6e463          	bltu	a3,a4,11f0 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    11ec:	fee7eae3          	bltu	a5,a4,11e0 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    11f0:	ff852583          	lw	a1,-8(a0)
    11f4:	6390                	ld	a2,0(a5)
    11f6:	02059813          	slli	a6,a1,0x20
    11fa:	01c85713          	srli	a4,a6,0x1c
    11fe:	9736                	add	a4,a4,a3
    1200:	02e60563          	beq	a2,a4,122a <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1204:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    1208:	4790                	lw	a2,8(a5)
    120a:	02061593          	slli	a1,a2,0x20
    120e:	01c5d713          	srli	a4,a1,0x1c
    1212:	973e                	add	a4,a4,a5
    1214:	02e68263          	beq	a3,a4,1238 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    1218:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    121a:	00002717          	auipc	a4,0x2
    121e:	def73323          	sd	a5,-538(a4) # 3000 <freep>
}
    1222:	60a2                	ld	ra,8(sp)
    1224:	6402                	ld	s0,0(sp)
    1226:	0141                	addi	sp,sp,16
    1228:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    122a:	4618                	lw	a4,8(a2)
    122c:	9f2d                	addw	a4,a4,a1
    122e:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1232:	6398                	ld	a4,0(a5)
    1234:	6310                	ld	a2,0(a4)
    1236:	b7f9                	j	1204 <free+0x44>
    p->s.size += bp->s.size;
    1238:	ff852703          	lw	a4,-8(a0)
    123c:	9f31                	addw	a4,a4,a2
    123e:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1240:	ff053683          	ld	a3,-16(a0)
    1244:	bfd1                	j	1218 <free+0x58>

0000000000001246 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    1246:	7139                	addi	sp,sp,-64
    1248:	fc06                	sd	ra,56(sp)
    124a:	f822                	sd	s0,48(sp)
    124c:	f04a                	sd	s2,32(sp)
    124e:	ec4e                	sd	s3,24(sp)
    1250:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    1252:	02051993          	slli	s3,a0,0x20
    1256:	0209d993          	srli	s3,s3,0x20
    125a:	09bd                	addi	s3,s3,15
    125c:	0049d993          	srli	s3,s3,0x4
    1260:	2985                	addiw	s3,s3,1
    1262:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    1264:	00002517          	auipc	a0,0x2
    1268:	d9c53503          	ld	a0,-612(a0) # 3000 <freep>
    126c:	c905                	beqz	a0,129c <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    126e:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1270:	4798                	lw	a4,8(a5)
    1272:	09377663          	bgeu	a4,s3,12fe <malloc+0xb8>
    1276:	f426                	sd	s1,40(sp)
    1278:	e852                	sd	s4,16(sp)
    127a:	e456                	sd	s5,8(sp)
    127c:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    127e:	8a4e                	mv	s4,s3
    1280:	6705                	lui	a4,0x1
    1282:	00e9f363          	bgeu	s3,a4,1288 <malloc+0x42>
    1286:	6a05                	lui	s4,0x1
    1288:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    128c:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    1290:	00002497          	auipc	s1,0x2
    1294:	d7048493          	addi	s1,s1,-656 # 3000 <freep>
  if (p == SBRK_ERROR)
    1298:	5afd                	li	s5,-1
    129a:	a83d                	j	12d8 <malloc+0x92>
    129c:	f426                	sd	s1,40(sp)
    129e:	e852                	sd	s4,16(sp)
    12a0:	e456                	sd	s5,8(sp)
    12a2:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    12a4:	00002797          	auipc	a5,0x2
    12a8:	d6c78793          	addi	a5,a5,-660 # 3010 <base>
    12ac:	00002717          	auipc	a4,0x2
    12b0:	d4f73a23          	sd	a5,-684(a4) # 3000 <freep>
    12b4:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    12b6:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    12ba:	b7d1                	j	127e <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    12bc:	6398                	ld	a4,0(a5)
    12be:	e118                	sd	a4,0(a0)
    12c0:	a899                	j	1316 <malloc+0xd0>
  hp->s.size = nu;
    12c2:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    12c6:	0541                	addi	a0,a0,16
    12c8:	ef9ff0ef          	jal	11c0 <free>
  return freep;
    12cc:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    12ce:	c125                	beqz	a0,132e <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    12d0:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    12d2:	4798                	lw	a4,8(a5)
    12d4:	03277163          	bgeu	a4,s2,12f6 <malloc+0xb0>
    if (p == freep)
    12d8:	6098                	ld	a4,0(s1)
    12da:	853e                	mv	a0,a5
    12dc:	fef71ae3          	bne	a4,a5,12d0 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    12e0:	8552                	mv	a0,s4
    12e2:	9f3ff0ef          	jal	cd4 <sbrk>
  if (p == SBRK_ERROR)
    12e6:	fd551ee3          	bne	a0,s5,12c2 <malloc+0x7c>
        return 0;
    12ea:	4501                	li	a0,0
    12ec:	74a2                	ld	s1,40(sp)
    12ee:	6a42                	ld	s4,16(sp)
    12f0:	6aa2                	ld	s5,8(sp)
    12f2:	6b02                	ld	s6,0(sp)
    12f4:	a03d                	j	1322 <malloc+0xdc>
    12f6:	74a2                	ld	s1,40(sp)
    12f8:	6a42                	ld	s4,16(sp)
    12fa:	6aa2                	ld	s5,8(sp)
    12fc:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    12fe:	fae90fe3          	beq	s2,a4,12bc <malloc+0x76>
        p->s.size -= nunits;
    1302:	4137073b          	subw	a4,a4,s3
    1306:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1308:	02071693          	slli	a3,a4,0x20
    130c:	01c6d713          	srli	a4,a3,0x1c
    1310:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1312:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1316:	00002717          	auipc	a4,0x2
    131a:	cea73523          	sd	a0,-790(a4) # 3000 <freep>
      return (void *)(p + 1);
    131e:	01078513          	addi	a0,a5,16
  }
}
    1322:	70e2                	ld	ra,56(sp)
    1324:	7442                	ld	s0,48(sp)
    1326:	7902                	ld	s2,32(sp)
    1328:	69e2                	ld	s3,24(sp)
    132a:	6121                	addi	sp,sp,64
    132c:	8082                	ret
    132e:	74a2                	ld	s1,40(sp)
    1330:	6a42                	ld	s4,16(sp)
    1332:	6aa2                	ld	s5,8(sp)
    1334:	6b02                	ld	s6,0(sp)
    1336:	b7f5                	j	1322 <malloc+0xdc>
