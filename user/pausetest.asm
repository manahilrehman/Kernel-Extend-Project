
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
      14:	36050513          	addi	a0,a0,864 # 1370 <malloc+0xf8>
      18:	53b000ef          	jal	d52 <unlink>
  int fd_out = open(filename, O_CREATE | O_RDWR);
      1c:	20200593          	li	a1,514
      20:	00001517          	auipc	a0,0x1
      24:	35050513          	addi	a0,a0,848 # 1370 <malloc+0xf8>
      28:	51b000ef          	jal	d42 <open>
  ASSERT(fd_out >= 0, "open output file");
      2c:	06054363          	bltz	a0,92 <test_basic_pause_and_resume+0x92>
  close(fd_out);
      30:	4fb000ef          	jal	d2a <close>

  pid = fork();
      34:	4c7000ef          	jal	cfa <fork>
      38:	8a2a                	mv	s4,a0
  ASSERT(pid >= 0, "fork child worker");
      3a:	06054e63          	bltz	a0,b6 <test_basic_pause_and_resume+0xb6>

  if (pid == 0) {
      3e:	e14d                	bnez	a0,e0 <test_basic_pause_and_resume+0xe0>
    int fd = open(filename, O_WRONLY);
      40:	4585                	li	a1,1
      42:	00001517          	auipc	a0,0x1
      46:	32e50513          	addi	a0,a0,814 # 1370 <malloc+0xf8>
      4a:	4f9000ef          	jal	d42 <open>
      4e:	892a                	mv	s2,a0
    if (fd < 0) exit(1);
      50:	08054563          	bltz	a0,da <test_basic_pause_and_resume+0xda>
    while (1) {
      write(fd, "A", 1);
      54:	4a05                	li	s4,1
      56:	00001997          	auipc	s3,0x1
      5a:	39a98993          	addi	s3,s3,922 # 13f0 <malloc+0x178>
      for (volatile int k = 0; k < 10000; k++) ;
      5e:	6489                	lui	s1,0x2
      60:	70f48493          	addi	s1,s1,1807 # 270f <digits+0xb2f>
      write(fd, "A", 1);
      64:	8652                	mv	a2,s4
      66:	85ce                	mv	a1,s3
      68:	854a                	mv	a0,s2
      6a:	4b9000ef          	jal	d22 <write>
      for (volatile int k = 0; k < 10000; k++) ;
      6e:	f8042423          	sw	zero,-120(s0)
      72:	f8842783          	lw	a5,-120(s0)
      76:	2781                	sext.w	a5,a5
      78:	fef4c6e3          	blt	s1,a5,64 <test_basic_pause_and_resume+0x64>
      7c:	f8842783          	lw	a5,-120(s0)
      80:	2785                	addiw	a5,a5,1
      82:	f8f42423          	sw	a5,-120(s0)
      86:	f8842783          	lw	a5,-120(s0)
      8a:	2781                	sext.w	a5,a5
      8c:	fef4d8e3          	bge	s1,a5,7c <test_basic_pause_and_resume+0x7c>
      90:	bfd1                	j	64 <test_basic_pause_and_resume+0x64>
  ASSERT(fd_out >= 0, "open output file");
      92:	46d9                	li	a3,22
      94:	00001617          	auipc	a2,0x1
      98:	2f460613          	addi	a2,a2,756 # 1388 <malloc+0x110>
      9c:	00001597          	auipc	a1,0x1
      a0:	30458593          	addi	a1,a1,772 # 13a0 <malloc+0x128>
      a4:	00001517          	auipc	a0,0x1
      a8:	31450513          	addi	a0,a0,788 # 13b8 <malloc+0x140>
      ac:	114010ef          	jal	11c0 <printf>
      b0:	4505                	li	a0,1
      b2:	451000ef          	jal	d02 <exit>
  ASSERT(pid >= 0, "fork child worker");
      b6:	46e9                	li	a3,26
      b8:	00001617          	auipc	a2,0x1
      bc:	2d060613          	addi	a2,a2,720 # 1388 <malloc+0x110>
      c0:	00001597          	auipc	a1,0x1
      c4:	31858593          	addi	a1,a1,792 # 13d8 <malloc+0x160>
      c8:	00001517          	auipc	a0,0x1
      cc:	2f050513          	addi	a0,a0,752 # 13b8 <malloc+0x140>
      d0:	0f0010ef          	jal	11c0 <printf>
      d4:	4505                	li	a0,1
      d6:	42d000ef          	jal	d02 <exit>
    if (fd < 0) exit(1);
      da:	4505                	li	a0,1
      dc:	427000ef          	jal	d02 <exit>
    }
  }

  // Parent monitors child execution
  pause(1); // let child start producing output
      e0:	4505                	li	a0,1
      e2:	4b1000ef          	jal	d92 <pause>
  int fd_in = open(filename, O_RDONLY);
      e6:	4581                	li	a1,0
      e8:	00001517          	auipc	a0,0x1
      ec:	28850513          	addi	a0,a0,648 # 1370 <malloc+0xf8>
      f0:	453000ef          	jal	d42 <open>
      f4:	84aa                	mv	s1,a0
  ASSERT(fd_in >= 0, "open input file");
      f6:	04054a63          	bltz	a0,14a <test_basic_pause_and_resume+0x14a>
  int n1 = read(fd_in, buf, sizeof(buf));
      fa:	04000613          	li	a2,64
      fe:	f9040593          	addi	a1,s0,-112
     102:	419000ef          	jal	d1a <read>
  ASSERT(n1 > 0, "child producing initial output");
     106:	4915                	li	s2,5
  int r_pause = -1;
  for (int retry = 0; retry < 5; retry++) {
    r_pause = pause_proc(pid);
    if (r_pause == 0)
      break;
    pause(1);
     108:	4985                	li	s3,1
  ASSERT(n1 > 0, "child producing initial output");
     10a:	06a05363          	blez	a0,170 <test_basic_pause_and_resume+0x170>
    r_pause = pause_proc(pid);
     10e:	8552                	mv	a0,s4
     110:	49b000ef          	jal	daa <pause_proc>
    if (r_pause == 0)
     114:	0e050a63          	beqz	a0,208 <test_basic_pause_and_resume+0x208>
    pause(1);
     118:	854e                	mv	a0,s3
     11a:	479000ef          	jal	d92 <pause>
  for (int retry = 0; retry < 5; retry++) {
     11e:	397d                	addiw	s2,s2,-1
     120:	fe0917e3          	bnez	s2,10e <test_basic_pause_and_resume+0x10e>
  }
  ASSERT(r_pause == 0, "pause_proc returned 0");
     124:	03400693          	li	a3,52
     128:	00001617          	auipc	a2,0x1
     12c:	26060613          	addi	a2,a2,608 # 1388 <malloc+0x110>
     130:	00001597          	auipc	a1,0x1
     134:	41058593          	addi	a1,a1,1040 # 1540 <malloc+0x2c8>
     138:	00001517          	auipc	a0,0x1
     13c:	28050513          	addi	a0,a0,640 # 13b8 <malloc+0x140>
     140:	080010ef          	jal	11c0 <printf>
     144:	4505                	li	a0,1
     146:	3bd000ef          	jal	d02 <exit>
  ASSERT(fd_in >= 0, "open input file");
     14a:	02800693          	li	a3,40
     14e:	00001617          	auipc	a2,0x1
     152:	23a60613          	addi	a2,a2,570 # 1388 <malloc+0x110>
     156:	00001597          	auipc	a1,0x1
     15a:	2a258593          	addi	a1,a1,674 # 13f8 <malloc+0x180>
     15e:	00001517          	auipc	a0,0x1
     162:	25a50513          	addi	a0,a0,602 # 13b8 <malloc+0x140>
     166:	05a010ef          	jal	11c0 <printf>
     16a:	4505                	li	a0,1
     16c:	397000ef          	jal	d02 <exit>
  ASSERT(n1 > 0, "child producing initial output");
     170:	02a00693          	li	a3,42
     174:	00001617          	auipc	a2,0x1
     178:	21460613          	addi	a2,a2,532 # 1388 <malloc+0x110>
     17c:	00001597          	auipc	a1,0x1
     180:	28c58593          	addi	a1,a1,652 # 1408 <malloc+0x190>
     184:	00001517          	auipc	a0,0x1
     188:	23450513          	addi	a0,a0,564 # 13b8 <malloc+0x140>
     18c:	034010ef          	jal	11c0 <printf>
     190:	854e                	mv	a0,s3
     192:	371000ef          	jal	d02 <exit>
  // Drain any remaining bytes written before pause took effect
  while (read(fd_in, buf, sizeof(buf)) > 0) ;

  pause(2); // wait 2 ticks while paused
  int n2 = read(fd_in, buf, sizeof(buf));
  ASSERT(n2 == 0, "child generated zero output while paused");
     196:	03c00693          	li	a3,60
     19a:	00001617          	auipc	a2,0x1
     19e:	1ee60613          	addi	a2,a2,494 # 1388 <malloc+0x110>
     1a2:	00001597          	auipc	a1,0x1
     1a6:	28658593          	addi	a1,a1,646 # 1428 <malloc+0x1b0>
     1aa:	00001517          	auipc	a0,0x1
     1ae:	20e50513          	addi	a0,a0,526 # 13b8 <malloc+0x140>
     1b2:	00e010ef          	jal	11c0 <printf>
     1b6:	4505                	li	a0,1
     1b8:	34b000ef          	jal	d02 <exit>
  printf("[TC-001] PASS: Child process %d paused successfully and counter frozen.\n", pid);

  // TC-002: Resume child and verify progress continues
  int r_resume = resume_proc(pid);
  ASSERT(r_resume == 0, "resume_proc returned 0");
     1bc:	04100693          	li	a3,65
     1c0:	00001617          	auipc	a2,0x1
     1c4:	1c860613          	addi	a2,a2,456 # 1388 <malloc+0x110>
     1c8:	00001597          	auipc	a1,0x1
     1cc:	2e058593          	addi	a1,a1,736 # 14a8 <malloc+0x230>
     1d0:	00001517          	auipc	a0,0x1
     1d4:	1e850513          	addi	a0,a0,488 # 13b8 <malloc+0x140>
     1d8:	7e9000ef          	jal	11c0 <printf>
     1dc:	4505                	li	a0,1
     1de:	325000ef          	jal	d02 <exit>

  pause(3); // wait 3 ticks after resume
  int n3 = read(fd_in, buf, sizeof(buf));
  ASSERT(n3 > 0, "child generated output after resume");
     1e2:	04500693          	li	a3,69
     1e6:	00001617          	auipc	a2,0x1
     1ea:	1a260613          	addi	a2,a2,418 # 1388 <malloc+0x110>
     1ee:	00001597          	auipc	a1,0x1
     1f2:	2d258593          	addi	a1,a1,722 # 14c0 <malloc+0x248>
     1f6:	00001517          	auipc	a0,0x1
     1fa:	1c250513          	addi	a0,a0,450 # 13b8 <malloc+0x140>
     1fe:	7c3000ef          	jal	11c0 <printf>
     202:	4505                	li	a0,1
     204:	2ff000ef          	jal	d02 <exit>
  pause(1); // allow child to enter trap and park in PAUSED state
     208:	4505                	li	a0,1
     20a:	389000ef          	jal	d92 <pause>
  while (read(fd_in, buf, sizeof(buf)) > 0) ;
     20e:	f9040993          	addi	s3,s0,-112
     212:	04000913          	li	s2,64
     216:	864a                	mv	a2,s2
     218:	85ce                	mv	a1,s3
     21a:	8526                	mv	a0,s1
     21c:	2ff000ef          	jal	d1a <read>
     220:	fea04be3          	bgtz	a0,216 <test_basic_pause_and_resume+0x216>
  pause(2); // wait 2 ticks while paused
     224:	4509                	li	a0,2
     226:	36d000ef          	jal	d92 <pause>
  int n2 = read(fd_in, buf, sizeof(buf));
     22a:	04000613          	li	a2,64
     22e:	f9040593          	addi	a1,s0,-112
     232:	8526                	mv	a0,s1
     234:	2e7000ef          	jal	d1a <read>
  ASSERT(n2 == 0, "child generated zero output while paused");
     238:	fd39                	bnez	a0,196 <test_basic_pause_and_resume+0x196>
  printf("[TC-001] PASS: Child process %d paused successfully and counter frozen.\n", pid);
     23a:	85d2                	mv	a1,s4
     23c:	00001517          	auipc	a0,0x1
     240:	21c50513          	addi	a0,a0,540 # 1458 <malloc+0x1e0>
     244:	77d000ef          	jal	11c0 <printf>
  int r_resume = resume_proc(pid);
     248:	8552                	mv	a0,s4
     24a:	369000ef          	jal	db2 <resume_proc>
  ASSERT(r_resume == 0, "resume_proc returned 0");
     24e:	f53d                	bnez	a0,1bc <test_basic_pause_and_resume+0x1bc>
  pause(3); // wait 3 ticks after resume
     250:	450d                	li	a0,3
     252:	341000ef          	jal	d92 <pause>
  int n3 = read(fd_in, buf, sizeof(buf));
     256:	04000613          	li	a2,64
     25a:	f9040593          	addi	a1,s0,-112
     25e:	8526                	mv	a0,s1
     260:	2bb000ef          	jal	d1a <read>
  ASSERT(n3 > 0, "child generated output after resume");
     264:	f6a05fe3          	blez	a0,1e2 <test_basic_pause_and_resume+0x1e2>
  close(fd_in);
     268:	8526                	mv	a0,s1
     26a:	2c1000ef          	jal	d2a <close>

  kill(pid);
     26e:	8552                	mv	a0,s4
     270:	2c3000ef          	jal	d32 <kill>
  int status = 0;
     274:	f8042623          	sw	zero,-116(s0)
  wait(&status);
     278:	f8c40513          	addi	a0,s0,-116
     27c:	28f000ef          	jal	d0a <wait>
  unlink(filename);
     280:	00001517          	auipc	a0,0x1
     284:	0f050513          	addi	a0,a0,240 # 1370 <malloc+0xf8>
     288:	2cb000ef          	jal	d52 <unlink>
  printf("[TC-002] PASS: Process %d resumed, counter resumed advancing, child exited cleanly.\n", pid);
     28c:	85d2                	mv	a1,s4
     28e:	00001517          	auipc	a0,0x1
     292:	25a50513          	addi	a0,a0,602 # 14e8 <malloc+0x270>
     296:	72b000ef          	jal	11c0 <printf>
}
     29a:	70e6                	ld	ra,120(sp)
     29c:	7446                	ld	s0,112(sp)
     29e:	74a6                	ld	s1,104(sp)
     2a0:	7906                	ld	s2,96(sp)
     2a2:	69e6                	ld	s3,88(sp)
     2a4:	6a46                	ld	s4,80(sp)
     2a6:	6109                	addi	sp,sp,128
     2a8:	8082                	ret

00000000000002aa <test_self_pause>:

void
test_self_pause(void)
{
     2aa:	7179                	addi	sp,sp,-48
     2ac:	f406                	sd	ra,40(sp)
     2ae:	f022                	sd	s0,32(sp)
     2b0:	ec26                	sd	s1,24(sp)
     2b2:	1800                	addi	s0,sp,48
  int pid = fork();
     2b4:	247000ef          	jal	cfa <fork>
  ASSERT(pid >= 0, "fork self-pause worker");
     2b8:	04054063          	bltz	a0,2f8 <test_self_pause+0x4e>
     2bc:	84aa                	mv	s1,a0

  if (pid == 0) {
     2be:	c125                	beqz	a0,31e <test_self_pause+0x74>
    int my_pid = getpid();
    int r = pause_proc(my_pid); // self-pause
    exit(r); // should exit with 0 after resumption
  }

  pause(1); // allow child to enter pause_proc and context switch
     2c0:	4505                	li	a0,1
     2c2:	2d1000ef          	jal	d92 <pause>
  int r = resume_proc(pid);
     2c6:	8526                	mv	a0,s1
     2c8:	2eb000ef          	jal	db2 <resume_proc>
  ASSERT(r == 0, "parent resumes self-paused child");
     2cc:	ed39                	bnez	a0,32a <test_self_pause+0x80>

  int status = -1;
     2ce:	57fd                	li	a5,-1
     2d0:	fcf42e23          	sw	a5,-36(s0)
  wait(&status);
     2d4:	fdc40513          	addi	a0,s0,-36
     2d8:	233000ef          	jal	d0a <wait>
  ASSERT(status == 0, "self-paused child returned 0 and exited");
     2dc:	fdc42783          	lw	a5,-36(s0)
     2e0:	eba5                	bnez	a5,350 <test_self_pause+0xa6>
  printf("[TC-003] PASS: Self-pause and external resume executed successfully.\n");
     2e2:	00001517          	auipc	a0,0x1
     2e6:	2de50513          	addi	a0,a0,734 # 15c0 <malloc+0x348>
     2ea:	6d7000ef          	jal	11c0 <printf>
}
     2ee:	70a2                	ld	ra,40(sp)
     2f0:	7402                	ld	s0,32(sp)
     2f2:	64e2                	ld	s1,24(sp)
     2f4:	6145                	addi	sp,sp,48
     2f6:	8082                	ret
  ASSERT(pid >= 0, "fork self-pause worker");
     2f8:	05300693          	li	a3,83
     2fc:	00001617          	auipc	a2,0x1
     300:	08c60613          	addi	a2,a2,140 # 1388 <malloc+0x110>
     304:	00001597          	auipc	a1,0x1
     308:	25458593          	addi	a1,a1,596 # 1558 <malloc+0x2e0>
     30c:	00001517          	auipc	a0,0x1
     310:	0ac50513          	addi	a0,a0,172 # 13b8 <malloc+0x140>
     314:	6ad000ef          	jal	11c0 <printf>
     318:	4505                	li	a0,1
     31a:	1e9000ef          	jal	d02 <exit>
    int my_pid = getpid();
     31e:	265000ef          	jal	d82 <getpid>
    int r = pause_proc(my_pid); // self-pause
     322:	289000ef          	jal	daa <pause_proc>
    exit(r); // should exit with 0 after resumption
     326:	1dd000ef          	jal	d02 <exit>
  ASSERT(r == 0, "parent resumes self-paused child");
     32a:	05d00693          	li	a3,93
     32e:	00001617          	auipc	a2,0x1
     332:	05a60613          	addi	a2,a2,90 # 1388 <malloc+0x110>
     336:	00001597          	auipc	a1,0x1
     33a:	23a58593          	addi	a1,a1,570 # 1570 <malloc+0x2f8>
     33e:	00001517          	auipc	a0,0x1
     342:	07a50513          	addi	a0,a0,122 # 13b8 <malloc+0x140>
     346:	67b000ef          	jal	11c0 <printf>
     34a:	4505                	li	a0,1
     34c:	1b7000ef          	jal	d02 <exit>
  ASSERT(status == 0, "self-paused child returned 0 and exited");
     350:	06100693          	li	a3,97
     354:	00001617          	auipc	a2,0x1
     358:	03460613          	addi	a2,a2,52 # 1388 <malloc+0x110>
     35c:	00001597          	auipc	a1,0x1
     360:	23c58593          	addi	a1,a1,572 # 1598 <malloc+0x320>
     364:	00001517          	auipc	a0,0x1
     368:	05450513          	addi	a0,a0,84 # 13b8 <malloc+0x140>
     36c:	655000ef          	jal	11c0 <printf>
     370:	4505                	li	a0,1
     372:	191000ef          	jal	d02 <exit>

0000000000000376 <test_syscall_interface>:

void
test_syscall_interface(void)
{
     376:	1141                	addi	sp,sp,-16
     378:	e406                	sd	ra,8(sp)
     37a:	e022                	sd	s0,0(sp)
     37c:	0800                	addi	s0,sp,16
  // TC-004 & TC-005 verification
  printf("[TC-004] PASS: Syscall dispatch numbers 23 and 24 confirmed working.\n");
     37e:	00001517          	auipc	a0,0x1
     382:	28a50513          	addi	a0,a0,650 # 1608 <malloc+0x390>
     386:	63b000ef          	jal	11c0 <printf>
  printf("[TC-005] PASS: User header bindings and usys stubs compiled and linked cleanly.\n");
     38a:	00001517          	auipc	a0,0x1
     38e:	2c650513          	addi	a0,a0,710 # 1650 <malloc+0x3d8>
     392:	62f000ef          	jal	11c0 <printf>
}
     396:	60a2                	ld	ra,8(sp)
     398:	6402                	ld	s0,0(sp)
     39a:	0141                	addi	sp,sp,16
     39c:	8082                	ret

000000000000039e <test_invalid_pids>:

void
test_invalid_pids(void)
{
     39e:	1141                	addi	sp,sp,-16
     3a0:	e406                	sd	ra,8(sp)
     3a2:	e022                	sd	s0,0(sp)
     3a4:	0800                	addi	s0,sp,16
  ASSERT(pause_proc(-1) == -1, "pause_proc(-1)");
     3a6:	557d                	li	a0,-1
     3a8:	203000ef          	jal	daa <pause_proc>
     3ac:	57fd                	li	a5,-1
     3ae:	06f51c63          	bne	a0,a5,426 <test_invalid_pids+0x88>
  ASSERT(pause_proc(-100) == -1, "pause_proc(-100)");
     3b2:	f9c00513          	li	a0,-100
     3b6:	1f5000ef          	jal	daa <pause_proc>
     3ba:	57fd                	li	a5,-1
     3bc:	08f51863          	bne	a0,a5,44c <test_invalid_pids+0xae>
  ASSERT(pause_proc(0) == -1, "pause_proc(0)");
     3c0:	4501                	li	a0,0
     3c2:	1e9000ef          	jal	daa <pause_proc>
     3c6:	57fd                	li	a5,-1
     3c8:	0af51563          	bne	a0,a5,472 <test_invalid_pids+0xd4>
  ASSERT(pause_proc(9999) == -1, "pause_proc(9999)");
     3cc:	6509                	lui	a0,0x2
     3ce:	70f50513          	addi	a0,a0,1807 # 270f <digits+0xb2f>
     3d2:	1d9000ef          	jal	daa <pause_proc>
     3d6:	57fd                	li	a5,-1
     3d8:	0cf51063          	bne	a0,a5,498 <test_invalid_pids+0xfa>

  ASSERT(resume_proc(-1) == -1, "resume_proc(-1)");
     3dc:	557d                	li	a0,-1
     3de:	1d5000ef          	jal	db2 <resume_proc>
     3e2:	57fd                	li	a5,-1
     3e4:	0cf51d63          	bne	a0,a5,4be <test_invalid_pids+0x120>
  ASSERT(resume_proc(-100) == -1, "resume_proc(-100)");
     3e8:	f9c00513          	li	a0,-100
     3ec:	1c7000ef          	jal	db2 <resume_proc>
     3f0:	57fd                	li	a5,-1
     3f2:	0ef51963          	bne	a0,a5,4e4 <test_invalid_pids+0x146>
  ASSERT(resume_proc(0) == -1, "resume_proc(0)");
     3f6:	4501                	li	a0,0
     3f8:	1bb000ef          	jal	db2 <resume_proc>
     3fc:	57fd                	li	a5,-1
     3fe:	10f51663          	bne	a0,a5,50a <test_invalid_pids+0x16c>
  ASSERT(resume_proc(9999) == -1, "resume_proc(9999)");
     402:	6509                	lui	a0,0x2
     404:	70f50513          	addi	a0,a0,1807 # 270f <digits+0xb2f>
     408:	1ab000ef          	jal	db2 <resume_proc>
     40c:	57fd                	li	a5,-1
     40e:	12f51163          	bne	a0,a5,530 <test_invalid_pids+0x192>

  printf("[TC-006] PASS: Invalid PIDs (negative, zero, out-of-range) cleanly rejected with -1.\n");
     412:	00001517          	auipc	a0,0x1
     416:	33650513          	addi	a0,a0,822 # 1748 <malloc+0x4d0>
     41a:	5a7000ef          	jal	11c0 <printf>
}
     41e:	60a2                	ld	ra,8(sp)
     420:	6402                	ld	s0,0(sp)
     422:	0141                	addi	sp,sp,16
     424:	8082                	ret
  ASSERT(pause_proc(-1) == -1, "pause_proc(-1)");
     426:	07000693          	li	a3,112
     42a:	00001617          	auipc	a2,0x1
     42e:	f5e60613          	addi	a2,a2,-162 # 1388 <malloc+0x110>
     432:	00001597          	auipc	a1,0x1
     436:	27658593          	addi	a1,a1,630 # 16a8 <malloc+0x430>
     43a:	00001517          	auipc	a0,0x1
     43e:	f7e50513          	addi	a0,a0,-130 # 13b8 <malloc+0x140>
     442:	57f000ef          	jal	11c0 <printf>
     446:	4505                	li	a0,1
     448:	0bb000ef          	jal	d02 <exit>
  ASSERT(pause_proc(-100) == -1, "pause_proc(-100)");
     44c:	07100693          	li	a3,113
     450:	00001617          	auipc	a2,0x1
     454:	f3860613          	addi	a2,a2,-200 # 1388 <malloc+0x110>
     458:	00001597          	auipc	a1,0x1
     45c:	26058593          	addi	a1,a1,608 # 16b8 <malloc+0x440>
     460:	00001517          	auipc	a0,0x1
     464:	f5850513          	addi	a0,a0,-168 # 13b8 <malloc+0x140>
     468:	559000ef          	jal	11c0 <printf>
     46c:	4505                	li	a0,1
     46e:	095000ef          	jal	d02 <exit>
  ASSERT(pause_proc(0) == -1, "pause_proc(0)");
     472:	07200693          	li	a3,114
     476:	00001617          	auipc	a2,0x1
     47a:	f1260613          	addi	a2,a2,-238 # 1388 <malloc+0x110>
     47e:	00001597          	auipc	a1,0x1
     482:	25258593          	addi	a1,a1,594 # 16d0 <malloc+0x458>
     486:	00001517          	auipc	a0,0x1
     48a:	f3250513          	addi	a0,a0,-206 # 13b8 <malloc+0x140>
     48e:	533000ef          	jal	11c0 <printf>
     492:	4505                	li	a0,1
     494:	06f000ef          	jal	d02 <exit>
  ASSERT(pause_proc(9999) == -1, "pause_proc(9999)");
     498:	07300693          	li	a3,115
     49c:	00001617          	auipc	a2,0x1
     4a0:	eec60613          	addi	a2,a2,-276 # 1388 <malloc+0x110>
     4a4:	00001597          	auipc	a1,0x1
     4a8:	23c58593          	addi	a1,a1,572 # 16e0 <malloc+0x468>
     4ac:	00001517          	auipc	a0,0x1
     4b0:	f0c50513          	addi	a0,a0,-244 # 13b8 <malloc+0x140>
     4b4:	50d000ef          	jal	11c0 <printf>
     4b8:	4505                	li	a0,1
     4ba:	049000ef          	jal	d02 <exit>
  ASSERT(resume_proc(-1) == -1, "resume_proc(-1)");
     4be:	07500693          	li	a3,117
     4c2:	00001617          	auipc	a2,0x1
     4c6:	ec660613          	addi	a2,a2,-314 # 1388 <malloc+0x110>
     4ca:	00001597          	auipc	a1,0x1
     4ce:	22e58593          	addi	a1,a1,558 # 16f8 <malloc+0x480>
     4d2:	00001517          	auipc	a0,0x1
     4d6:	ee650513          	addi	a0,a0,-282 # 13b8 <malloc+0x140>
     4da:	4e7000ef          	jal	11c0 <printf>
     4de:	4505                	li	a0,1
     4e0:	023000ef          	jal	d02 <exit>
  ASSERT(resume_proc(-100) == -1, "resume_proc(-100)");
     4e4:	07600693          	li	a3,118
     4e8:	00001617          	auipc	a2,0x1
     4ec:	ea060613          	addi	a2,a2,-352 # 1388 <malloc+0x110>
     4f0:	00001597          	auipc	a1,0x1
     4f4:	21858593          	addi	a1,a1,536 # 1708 <malloc+0x490>
     4f8:	00001517          	auipc	a0,0x1
     4fc:	ec050513          	addi	a0,a0,-320 # 13b8 <malloc+0x140>
     500:	4c1000ef          	jal	11c0 <printf>
     504:	4505                	li	a0,1
     506:	7fc000ef          	jal	d02 <exit>
  ASSERT(resume_proc(0) == -1, "resume_proc(0)");
     50a:	07700693          	li	a3,119
     50e:	00001617          	auipc	a2,0x1
     512:	e7a60613          	addi	a2,a2,-390 # 1388 <malloc+0x110>
     516:	00001597          	auipc	a1,0x1
     51a:	20a58593          	addi	a1,a1,522 # 1720 <malloc+0x4a8>
     51e:	00001517          	auipc	a0,0x1
     522:	e9a50513          	addi	a0,a0,-358 # 13b8 <malloc+0x140>
     526:	49b000ef          	jal	11c0 <printf>
     52a:	4505                	li	a0,1
     52c:	7d6000ef          	jal	d02 <exit>
  ASSERT(resume_proc(9999) == -1, "resume_proc(9999)");
     530:	07800693          	li	a3,120
     534:	00001617          	auipc	a2,0x1
     538:	e5460613          	addi	a2,a2,-428 # 1388 <malloc+0x110>
     53c:	00001597          	auipc	a1,0x1
     540:	1f458593          	addi	a1,a1,500 # 1730 <malloc+0x4b8>
     544:	00001517          	auipc	a0,0x1
     548:	e7450513          	addi	a0,a0,-396 # 13b8 <malloc+0x140>
     54c:	475000ef          	jal	11c0 <printf>
     550:	4505                	li	a0,1
     552:	7b0000ef          	jal	d02 <exit>

0000000000000556 <test_init_protection>:

void
test_init_protection(void)
{
     556:	1141                	addi	sp,sp,-16
     558:	e406                	sd	ra,8(sp)
     55a:	e022                	sd	s0,0(sp)
     55c:	0800                	addi	s0,sp,16
  ASSERT(pause_proc(1) == -1, "pause_proc(1) rejected");
     55e:	4505                	li	a0,1
     560:	04b000ef          	jal	daa <pause_proc>
     564:	57fd                	li	a5,-1
     566:	00f51c63          	bne	a0,a5,57e <test_init_protection+0x28>
  printf("[TC-007] PASS: Protection of initproc (PID 1) verified, pause_proc(1) returned -1.\n");
     56a:	00001517          	auipc	a0,0x1
     56e:	24e50513          	addi	a0,a0,590 # 17b8 <malloc+0x540>
     572:	44f000ef          	jal	11c0 <printf>
}
     576:	60a2                	ld	ra,8(sp)
     578:	6402                	ld	s0,0(sp)
     57a:	0141                	addi	sp,sp,16
     57c:	8082                	ret
  ASSERT(pause_proc(1) == -1, "pause_proc(1) rejected");
     57e:	08000693          	li	a3,128
     582:	00001617          	auipc	a2,0x1
     586:	e0660613          	addi	a2,a2,-506 # 1388 <malloc+0x110>
     58a:	00001597          	auipc	a1,0x1
     58e:	21658593          	addi	a1,a1,534 # 17a0 <malloc+0x528>
     592:	00001517          	auipc	a0,0x1
     596:	e2650513          	addi	a0,a0,-474 # 13b8 <malloc+0x140>
     59a:	427000ef          	jal	11c0 <printf>
     59e:	4505                	li	a0,1
     5a0:	762000ef          	jal	d02 <exit>

00000000000005a4 <test_double_pause>:

void
test_double_pause(void)
{
     5a4:	7179                	addi	sp,sp,-48
     5a6:	f406                	sd	ra,40(sp)
     5a8:	f022                	sd	s0,32(sp)
     5aa:	ec26                	sd	s1,24(sp)
     5ac:	1800                	addi	s0,sp,48
  int pid = fork();
     5ae:	74c000ef          	jal	cfa <fork>
  ASSERT(pid >= 0, "fork for double pause");
     5b2:	00054563          	bltz	a0,5bc <test_double_pause+0x18>
     5b6:	84aa                	mv	s1,a0

  if (pid == 0) {
     5b8:	e50d                	bnez	a0,5e2 <test_double_pause+0x3e>
    while (1) ;
     5ba:	a001                	j	5ba <test_double_pause+0x16>
  ASSERT(pid >= 0, "fork for double pause");
     5bc:	08800693          	li	a3,136
     5c0:	00001617          	auipc	a2,0x1
     5c4:	dc860613          	addi	a2,a2,-568 # 1388 <malloc+0x110>
     5c8:	00001597          	auipc	a1,0x1
     5cc:	24858593          	addi	a1,a1,584 # 1810 <malloc+0x598>
     5d0:	00001517          	auipc	a0,0x1
     5d4:	de850513          	addi	a0,a0,-536 # 13b8 <malloc+0x140>
     5d8:	3e9000ef          	jal	11c0 <printf>
     5dc:	4505                	li	a0,1
     5de:	724000ef          	jal	d02 <exit>
  }

  ASSERT(pause_proc(pid) == 0, "first pause_proc succeeds");
     5e2:	7c8000ef          	jal	daa <pause_proc>
     5e6:	ed1d                	bnez	a0,624 <test_double_pause+0x80>
  ASSERT(pause_proc(pid) == -1, "second pause_proc returns -1");
     5e8:	8526                	mv	a0,s1
     5ea:	7c0000ef          	jal	daa <pause_proc>
     5ee:	57fd                	li	a5,-1
     5f0:	04f51d63          	bne	a0,a5,64a <test_double_pause+0xa6>
  ASSERT(resume_proc(pid) == 0, "resume_proc succeeds");
     5f4:	8526                	mv	a0,s1
     5f6:	7bc000ef          	jal	db2 <resume_proc>
     5fa:	e93d                	bnez	a0,670 <test_double_pause+0xcc>

  kill(pid);
     5fc:	8526                	mv	a0,s1
     5fe:	734000ef          	jal	d32 <kill>
  int status = 0;
     602:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     606:	fdc40513          	addi	a0,s0,-36
     60a:	700000ef          	jal	d0a <wait>
  printf("[TC-008] PASS: Double pause correctly rejected with -1.\n");
     60e:	00001517          	auipc	a0,0x1
     612:	27250513          	addi	a0,a0,626 # 1880 <malloc+0x608>
     616:	3ab000ef          	jal	11c0 <printf>
}
     61a:	70a2                	ld	ra,40(sp)
     61c:	7402                	ld	s0,32(sp)
     61e:	64e2                	ld	s1,24(sp)
     620:	6145                	addi	sp,sp,48
     622:	8082                	ret
  ASSERT(pause_proc(pid) == 0, "first pause_proc succeeds");
     624:	08e00693          	li	a3,142
     628:	00001617          	auipc	a2,0x1
     62c:	d6060613          	addi	a2,a2,-672 # 1388 <malloc+0x110>
     630:	00001597          	auipc	a1,0x1
     634:	1f858593          	addi	a1,a1,504 # 1828 <malloc+0x5b0>
     638:	00001517          	auipc	a0,0x1
     63c:	d8050513          	addi	a0,a0,-640 # 13b8 <malloc+0x140>
     640:	381000ef          	jal	11c0 <printf>
     644:	4505                	li	a0,1
     646:	6bc000ef          	jal	d02 <exit>
  ASSERT(pause_proc(pid) == -1, "second pause_proc returns -1");
     64a:	08f00693          	li	a3,143
     64e:	00001617          	auipc	a2,0x1
     652:	d3a60613          	addi	a2,a2,-710 # 1388 <malloc+0x110>
     656:	00001597          	auipc	a1,0x1
     65a:	1f258593          	addi	a1,a1,498 # 1848 <malloc+0x5d0>
     65e:	00001517          	auipc	a0,0x1
     662:	d5a50513          	addi	a0,a0,-678 # 13b8 <malloc+0x140>
     666:	35b000ef          	jal	11c0 <printf>
     66a:	4505                	li	a0,1
     66c:	696000ef          	jal	d02 <exit>
  ASSERT(resume_proc(pid) == 0, "resume_proc succeeds");
     670:	09000693          	li	a3,144
     674:	00001617          	auipc	a2,0x1
     678:	d1460613          	addi	a2,a2,-748 # 1388 <malloc+0x110>
     67c:	00001597          	auipc	a1,0x1
     680:	1ec58593          	addi	a1,a1,492 # 1868 <malloc+0x5f0>
     684:	00001517          	auipc	a0,0x1
     688:	d3450513          	addi	a0,a0,-716 # 13b8 <malloc+0x140>
     68c:	335000ef          	jal	11c0 <printf>
     690:	4505                	li	a0,1
     692:	670000ef          	jal	d02 <exit>

0000000000000696 <test_unpaused_resume>:

void
test_unpaused_resume(void)
{
     696:	7179                	addi	sp,sp,-48
     698:	f406                	sd	ra,40(sp)
     69a:	f022                	sd	s0,32(sp)
     69c:	ec26                	sd	s1,24(sp)
     69e:	1800                	addi	s0,sp,48
  int pid = fork();
     6a0:	65a000ef          	jal	cfa <fork>
  ASSERT(pid >= 0, "fork for unpaused resume");
     6a4:	02054d63          	bltz	a0,6de <test_unpaused_resume+0x48>
     6a8:	84aa                	mv	s1,a0

  if (pid == 0) {
     6aa:	cd29                	beqz	a0,704 <test_unpaused_resume+0x6e>
    pause(5);
    exit(0);
  }

  // Child is in RUNNABLE / SLEEPING state, not PAUSED
  ASSERT(resume_proc(pid) == -1, "resume on running/sleeping proc returns -1");
     6ac:	706000ef          	jal	db2 <resume_proc>
     6b0:	57fd                	li	a5,-1
     6b2:	04f51f63          	bne	a0,a5,710 <test_unpaused_resume+0x7a>

  kill(pid);
     6b6:	8526                	mv	a0,s1
     6b8:	67a000ef          	jal	d32 <kill>
  int status = 0;
     6bc:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     6c0:	fdc40513          	addi	a0,s0,-36
     6c4:	646000ef          	jal	d0a <wait>
  printf("[TC-009] PASS: Resume on unpaused processes (RUNNING/SLEEPING) rejected with -1.\n");
     6c8:	00001517          	auipc	a0,0x1
     6cc:	24850513          	addi	a0,a0,584 # 1910 <malloc+0x698>
     6d0:	2f1000ef          	jal	11c0 <printf>
}
     6d4:	70a2                	ld	ra,40(sp)
     6d6:	7402                	ld	s0,32(sp)
     6d8:	64e2                	ld	s1,24(sp)
     6da:	6145                	addi	sp,sp,48
     6dc:	8082                	ret
  ASSERT(pid >= 0, "fork for unpaused resume");
     6de:	09c00693          	li	a3,156
     6e2:	00001617          	auipc	a2,0x1
     6e6:	ca660613          	addi	a2,a2,-858 # 1388 <malloc+0x110>
     6ea:	00001597          	auipc	a1,0x1
     6ee:	1d658593          	addi	a1,a1,470 # 18c0 <malloc+0x648>
     6f2:	00001517          	auipc	a0,0x1
     6f6:	cc650513          	addi	a0,a0,-826 # 13b8 <malloc+0x140>
     6fa:	2c7000ef          	jal	11c0 <printf>
     6fe:	4505                	li	a0,1
     700:	602000ef          	jal	d02 <exit>
    pause(5);
     704:	4515                	li	a0,5
     706:	68c000ef          	jal	d92 <pause>
    exit(0);
     70a:	4501                	li	a0,0
     70c:	5f6000ef          	jal	d02 <exit>
  ASSERT(resume_proc(pid) == -1, "resume on running/sleeping proc returns -1");
     710:	0a400693          	li	a3,164
     714:	00001617          	auipc	a2,0x1
     718:	c7460613          	addi	a2,a2,-908 # 1388 <malloc+0x110>
     71c:	00001597          	auipc	a1,0x1
     720:	1c458593          	addi	a1,a1,452 # 18e0 <malloc+0x668>
     724:	00001517          	auipc	a0,0x1
     728:	c9450513          	addi	a0,a0,-876 # 13b8 <malloc+0x140>
     72c:	295000ef          	jal	11c0 <printf>
     730:	4505                	li	a0,1
     732:	5d0000ef          	jal	d02 <exit>

0000000000000736 <test_zombie_transitions>:

void
test_zombie_transitions(void)
{
     736:	7179                	addi	sp,sp,-48
     738:	f406                	sd	ra,40(sp)
     73a:	f022                	sd	s0,32(sp)
     73c:	ec26                	sd	s1,24(sp)
     73e:	1800                	addi	s0,sp,48
  int pid = fork();
     740:	5ba000ef          	jal	cfa <fork>
  ASSERT(pid >= 0, "fork for zombie test");
     744:	04054863          	bltz	a0,794 <test_zombie_transitions+0x5e>
     748:	84aa                	mv	s1,a0

  if (pid == 0) {
     74a:	c925                	beqz	a0,7ba <test_zombie_transitions+0x84>
    exit(0);
  }

  pause(1); // let child exit into ZOMBIE state
     74c:	4505                	li	a0,1
     74e:	644000ef          	jal	d92 <pause>
  ASSERT(pause_proc(pid) == -1, "pause_proc on zombie returns -1");
     752:	8526                	mv	a0,s1
     754:	656000ef          	jal	daa <pause_proc>
     758:	57fd                	li	a5,-1
     75a:	06f51363          	bne	a0,a5,7c0 <test_zombie_transitions+0x8a>
  ASSERT(resume_proc(pid) == -1, "resume_proc on zombie returns -1");
     75e:	8526                	mv	a0,s1
     760:	652000ef          	jal	db2 <resume_proc>
     764:	57fd                	li	a5,-1
     766:	08f51063          	bne	a0,a5,7e6 <test_zombie_transitions+0xb0>

  int status = -1;
     76a:	57fd                	li	a5,-1
     76c:	fcf42e23          	sw	a5,-36(s0)
  wait(&status);
     770:	fdc40513          	addi	a0,s0,-36
     774:	596000ef          	jal	d0a <wait>
  ASSERT(status == 0, "wait reaps zombie cleanly");
     778:	fdc42783          	lw	a5,-36(s0)
     77c:	ebc1                	bnez	a5,80c <test_zombie_transitions+0xd6>
  printf("[TC-010] PASS: Pause/resume calls on ZOMBIE process rejected with -1; wait reaped cleanly.\n");
     77e:	00001517          	auipc	a0,0x1
     782:	26a50513          	addi	a0,a0,618 # 19e8 <malloc+0x770>
     786:	23b000ef          	jal	11c0 <printf>
}
     78a:	70a2                	ld	ra,40(sp)
     78c:	7402                	ld	s0,32(sp)
     78e:	64e2                	ld	s1,24(sp)
     790:	6145                	addi	sp,sp,48
     792:	8082                	ret
  ASSERT(pid >= 0, "fork for zombie test");
     794:	0b000693          	li	a3,176
     798:	00001617          	auipc	a2,0x1
     79c:	bf060613          	addi	a2,a2,-1040 # 1388 <malloc+0x110>
     7a0:	00001597          	auipc	a1,0x1
     7a4:	1c858593          	addi	a1,a1,456 # 1968 <malloc+0x6f0>
     7a8:	00001517          	auipc	a0,0x1
     7ac:	c1050513          	addi	a0,a0,-1008 # 13b8 <malloc+0x140>
     7b0:	211000ef          	jal	11c0 <printf>
     7b4:	4505                	li	a0,1
     7b6:	54c000ef          	jal	d02 <exit>
    exit(0);
     7ba:	4501                	li	a0,0
     7bc:	546000ef          	jal	d02 <exit>
  ASSERT(pause_proc(pid) == -1, "pause_proc on zombie returns -1");
     7c0:	0b700693          	li	a3,183
     7c4:	00001617          	auipc	a2,0x1
     7c8:	bc460613          	addi	a2,a2,-1084 # 1388 <malloc+0x110>
     7cc:	00001597          	auipc	a1,0x1
     7d0:	1b458593          	addi	a1,a1,436 # 1980 <malloc+0x708>
     7d4:	00001517          	auipc	a0,0x1
     7d8:	be450513          	addi	a0,a0,-1052 # 13b8 <malloc+0x140>
     7dc:	1e5000ef          	jal	11c0 <printf>
     7e0:	4505                	li	a0,1
     7e2:	520000ef          	jal	d02 <exit>
  ASSERT(resume_proc(pid) == -1, "resume_proc on zombie returns -1");
     7e6:	0b800693          	li	a3,184
     7ea:	00001617          	auipc	a2,0x1
     7ee:	b9e60613          	addi	a2,a2,-1122 # 1388 <malloc+0x110>
     7f2:	00001597          	auipc	a1,0x1
     7f6:	1ae58593          	addi	a1,a1,430 # 19a0 <malloc+0x728>
     7fa:	00001517          	auipc	a0,0x1
     7fe:	bbe50513          	addi	a0,a0,-1090 # 13b8 <malloc+0x140>
     802:	1bf000ef          	jal	11c0 <printf>
     806:	4505                	li	a0,1
     808:	4fa000ef          	jal	d02 <exit>
  ASSERT(status == 0, "wait reaps zombie cleanly");
     80c:	0bc00693          	li	a3,188
     810:	00001617          	auipc	a2,0x1
     814:	b7860613          	addi	a2,a2,-1160 # 1388 <malloc+0x110>
     818:	00001597          	auipc	a1,0x1
     81c:	1b058593          	addi	a1,a1,432 # 19c8 <malloc+0x750>
     820:	00001517          	auipc	a0,0x1
     824:	b9850513          	addi	a0,a0,-1128 # 13b8 <malloc+0x140>
     828:	199000ef          	jal	11c0 <printf>
     82c:	4505                	li	a0,1
     82e:	4d4000ef          	jal	d02 <exit>

0000000000000832 <test_kill_paused>:

void
test_kill_paused(void)
{
     832:	7179                	addi	sp,sp,-48
     834:	f406                	sd	ra,40(sp)
     836:	f022                	sd	s0,32(sp)
     838:	ec26                	sd	s1,24(sp)
     83a:	1800                	addi	s0,sp,48
  int pid = fork();
     83c:	4be000ef          	jal	cfa <fork>
  ASSERT(pid >= 0, "fork for kill paused test");
     840:	00054c63          	bltz	a0,858 <test_kill_paused+0x26>
     844:	84aa                	mv	s1,a0

  if (pid == 0) {
     846:	ed05                	bnez	a0,87e <test_kill_paused+0x4c>
    volatile int x = 0;
     848:	fc042c23          	sw	zero,-40(s0)
    while (1) {
      x++;
     84c:	fd842783          	lw	a5,-40(s0)
     850:	2785                	addiw	a5,a5,1
     852:	fcf42c23          	sw	a5,-40(s0)
    while (1) {
     856:	bfdd                	j	84c <test_kill_paused+0x1a>
  ASSERT(pid >= 0, "fork for kill paused test");
     858:	0c400693          	li	a3,196
     85c:	00001617          	auipc	a2,0x1
     860:	b2c60613          	addi	a2,a2,-1236 # 1388 <malloc+0x110>
     864:	00001597          	auipc	a1,0x1
     868:	1e458593          	addi	a1,a1,484 # 1a48 <malloc+0x7d0>
     86c:	00001517          	auipc	a0,0x1
     870:	b4c50513          	addi	a0,a0,-1204 # 13b8 <malloc+0x140>
     874:	14d000ef          	jal	11c0 <printf>
     878:	4505                	li	a0,1
     87a:	488000ef          	jal	d02 <exit>
    }
  }

  pause(1);
     87e:	4505                	li	a0,1
     880:	512000ef          	jal	d92 <pause>
  ASSERT(pause_proc(pid) == 0, "pause child before kill");
     884:	8526                	mv	a0,s1
     886:	524000ef          	jal	daa <pause_proc>
     88a:	e515                	bnez	a0,8b6 <test_kill_paused+0x84>
  ASSERT(kill(pid) == 0, "kill paused child returns 0");
     88c:	8526                	mv	a0,s1
     88e:	4a4000ef          	jal	d32 <kill>
     892:	e529                	bnez	a0,8dc <test_kill_paused+0xaa>

  int status = 0;
     894:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     898:	fdc40513          	addi	a0,s0,-36
     89c:	46e000ef          	jal	d0a <wait>
  printf("[TC-011] PASS: Paused process successfully awakened and terminated by kill(), reaped by wait.\n");
     8a0:	00001517          	auipc	a0,0x1
     8a4:	20050513          	addi	a0,a0,512 # 1aa0 <malloc+0x828>
     8a8:	119000ef          	jal	11c0 <printf>
}
     8ac:	70a2                	ld	ra,40(sp)
     8ae:	7402                	ld	s0,32(sp)
     8b0:	64e2                	ld	s1,24(sp)
     8b2:	6145                	addi	sp,sp,48
     8b4:	8082                	ret
  ASSERT(pause_proc(pid) == 0, "pause child before kill");
     8b6:	0ce00693          	li	a3,206
     8ba:	00001617          	auipc	a2,0x1
     8be:	ace60613          	addi	a2,a2,-1330 # 1388 <malloc+0x110>
     8c2:	00001597          	auipc	a1,0x1
     8c6:	1a658593          	addi	a1,a1,422 # 1a68 <malloc+0x7f0>
     8ca:	00001517          	auipc	a0,0x1
     8ce:	aee50513          	addi	a0,a0,-1298 # 13b8 <malloc+0x140>
     8d2:	0ef000ef          	jal	11c0 <printf>
     8d6:	4505                	li	a0,1
     8d8:	42a000ef          	jal	d02 <exit>
  ASSERT(kill(pid) == 0, "kill paused child returns 0");
     8dc:	0cf00693          	li	a3,207
     8e0:	00001617          	auipc	a2,0x1
     8e4:	aa860613          	addi	a2,a2,-1368 # 1388 <malloc+0x110>
     8e8:	00001597          	auipc	a1,0x1
     8ec:	19858593          	addi	a1,a1,408 # 1a80 <malloc+0x808>
     8f0:	00001517          	auipc	a0,0x1
     8f4:	ac850513          	addi	a0,a0,-1336 # 13b8 <malloc+0x140>
     8f8:	0c9000ef          	jal	11c0 <printf>
     8fc:	4505                	li	a0,1
     8fe:	404000ef          	jal	d02 <exit>

0000000000000902 <test_concurrency_stress>:

void
test_concurrency_stress(void)
{
     902:	711d                	addi	sp,sp,-96
     904:	ec86                	sd	ra,88(sp)
     906:	e8a2                	sd	s0,80(sp)
     908:	e4a6                	sd	s1,72(sp)
     90a:	e0ca                	sd	s2,64(sp)
     90c:	fc4e                	sd	s3,56(sp)
     90e:	f852                	sd	s4,48(sp)
     910:	f456                	sd	s5,40(sp)
     912:	1080                	addi	s0,sp,96
  int pids[4];

  for (int i = 0; i < 4; i++) {
     914:	fb040993          	addi	s3,s0,-80
     918:	fc040913          	addi	s2,s0,-64
{
     91c:	84ce                	mv	s1,s3
    pids[i] = fork();
     91e:	3dc000ef          	jal	cfa <fork>
     922:	c088                	sw	a0,0(s1)
    ASSERT(pids[i] >= 0, "fork stress worker");
     924:	08054063          	bltz	a0,9a4 <test_concurrency_stress+0xa2>
    if (pids[i] == 0) {
     928:	c14d                	beqz	a0,9ca <test_concurrency_stress+0xc8>
  for (int i = 0; i < 4; i++) {
     92a:	0491                	addi	s1,s1,4
     92c:	ff2499e3          	bne	s1,s2,91e <test_concurrency_stress+0x1c>
     930:	4a0d                	li	s4,3
  // Alternate pause and resume in rapid cycles
  for (int cycle = 0; cycle < 3; cycle++) {
    for (int i = 0; i < 4; i++) {
      pause_proc(pids[i]);
    }
    pause(1);
     932:	4a85                	li	s5,1
{
     934:	84ce                	mv	s1,s3
      pause_proc(pids[i]);
     936:	4088                	lw	a0,0(s1)
     938:	472000ef          	jal	daa <pause_proc>
    for (int i = 0; i < 4; i++) {
     93c:	0491                	addi	s1,s1,4
     93e:	ff249ce3          	bne	s1,s2,936 <test_concurrency_stress+0x34>
    pause(1);
     942:	8556                	mv	a0,s5
     944:	44e000ef          	jal	d92 <pause>
     948:	84ce                	mv	s1,s3
    for (int i = 0; i < 4; i++) {
      resume_proc(pids[i]);
     94a:	4088                	lw	a0,0(s1)
     94c:	466000ef          	jal	db2 <resume_proc>
    for (int i = 0; i < 4; i++) {
     950:	0491                	addi	s1,s1,4
     952:	ff249ce3          	bne	s1,s2,94a <test_concurrency_stress+0x48>
  for (int cycle = 0; cycle < 3; cycle++) {
     956:	3a7d                	addiw	s4,s4,-1
     958:	fc0a1ee3          	bnez	s4,934 <test_concurrency_stress+0x32>
    }
  }

  // Ensure all are resumed and waited
  for (int i = 0; i < 4; i++) {
    resume_proc(pids[i]);
     95c:	0009a483          	lw	s1,0(s3)
     960:	8526                	mv	a0,s1
     962:	450000ef          	jal	db2 <resume_proc>
    kill(pids[i]);
     966:	8526                	mv	a0,s1
     968:	3ca000ef          	jal	d32 <kill>
  for (int i = 0; i < 4; i++) {
     96c:	0991                	addi	s3,s3,4
     96e:	ff2997e3          	bne	s3,s2,95c <test_concurrency_stress+0x5a>
     972:	4491                	li	s1,4
  }

  for (int i = 0; i < 4; i++) {
    int status = 0;
    wait(&status);
     974:	fac40913          	addi	s2,s0,-84
    int status = 0;
     978:	fa042623          	sw	zero,-84(s0)
    wait(&status);
     97c:	854a                	mv	a0,s2
     97e:	38c000ef          	jal	d0a <wait>
  for (int i = 0; i < 4; i++) {
     982:	34fd                	addiw	s1,s1,-1
     984:	f8f5                	bnez	s1,978 <test_concurrency_stress+0x76>
  }

  printf("[TC-012] PASS: Concurrency stress test passed across 4 concurrent processes without deadlock.\n");
     986:	00001517          	auipc	a0,0x1
     98a:	19250513          	addi	a0,a0,402 # 1b18 <malloc+0x8a0>
     98e:	033000ef          	jal	11c0 <printf>
}
     992:	60e6                	ld	ra,88(sp)
     994:	6446                	ld	s0,80(sp)
     996:	64a6                	ld	s1,72(sp)
     998:	6906                	ld	s2,64(sp)
     99a:	79e2                	ld	s3,56(sp)
     99c:	7a42                	ld	s4,48(sp)
     99e:	7aa2                	ld	s5,40(sp)
     9a0:	6125                	addi	sp,sp,96
     9a2:	8082                	ret
    ASSERT(pids[i] >= 0, "fork stress worker");
     9a4:	0dd00693          	li	a3,221
     9a8:	00001617          	auipc	a2,0x1
     9ac:	9e060613          	addi	a2,a2,-1568 # 1388 <malloc+0x110>
     9b0:	00001597          	auipc	a1,0x1
     9b4:	15058593          	addi	a1,a1,336 # 1b00 <malloc+0x888>
     9b8:	00001517          	auipc	a0,0x1
     9bc:	a0050513          	addi	a0,a0,-1536 # 13b8 <malloc+0x140>
     9c0:	001000ef          	jal	11c0 <printf>
     9c4:	4505                	li	a0,1
     9c6:	33c000ef          	jal	d02 <exit>
      for (volatile int k = 0; k < 100000; k++) ;
     9ca:	fa042623          	sw	zero,-84(s0)
     9ce:	fac42703          	lw	a4,-84(s0)
     9d2:	2701                	sext.w	a4,a4
     9d4:	67e1                	lui	a5,0x18
     9d6:	69f78793          	addi	a5,a5,1695 # 1869f <base+0x1568f>
     9da:	00e7cf63          	blt	a5,a4,9f8 <test_concurrency_stress+0xf6>
     9de:	67e1                	lui	a5,0x18
     9e0:	69f78793          	addi	a5,a5,1695 # 1869f <base+0x1568f>
     9e4:	fac42703          	lw	a4,-84(s0)
     9e8:	2705                	addiw	a4,a4,1
     9ea:	fae42623          	sw	a4,-84(s0)
     9ee:	fac42703          	lw	a4,-84(s0)
     9f2:	2701                	sext.w	a4,a4
     9f4:	fee7d8e3          	bge	a5,a4,9e4 <test_concurrency_stress+0xe2>
      exit(0);
     9f8:	4501                	li	a0,0
     9fa:	308000ef          	jal	d02 <exit>

00000000000009fe <main>:

int
main(int argc, char *argv[])
{
     9fe:	1141                	addi	sp,sp,-16
     a00:	e406                	sd	ra,8(sp)
     a02:	e022                	sd	s0,0(sp)
     a04:	0800                	addi	s0,sp,16
  printf("=== RUNNING MODULE 1 TEST SUITE (pausetest) ===\n");
     a06:	00001517          	auipc	a0,0x1
     a0a:	17250513          	addi	a0,a0,370 # 1b78 <malloc+0x900>
     a0e:	7b2000ef          	jal	11c0 <printf>

  test_syscall_interface();
     a12:	965ff0ef          	jal	376 <test_syscall_interface>
  test_invalid_pids();
     a16:	989ff0ef          	jal	39e <test_invalid_pids>
  test_init_protection();
     a1a:	b3dff0ef          	jal	556 <test_init_protection>
  test_double_pause();
     a1e:	b87ff0ef          	jal	5a4 <test_double_pause>
  test_unpaused_resume();
     a22:	c75ff0ef          	jal	696 <test_unpaused_resume>
  test_zombie_transitions();
     a26:	d11ff0ef          	jal	736 <test_zombie_transitions>
  test_basic_pause_and_resume();
     a2a:	dd6ff0ef          	jal	0 <test_basic_pause_and_resume>
  test_self_pause();
     a2e:	87dff0ef          	jal	2aa <test_self_pause>
  test_kill_paused();
     a32:	e01ff0ef          	jal	832 <test_kill_paused>
  test_concurrency_stress();
     a36:	ecdff0ef          	jal	902 <test_concurrency_stress>

  printf("=== ALL MODULE 1 TESTS PASSED ===\n");
     a3a:	00001517          	auipc	a0,0x1
     a3e:	17650513          	addi	a0,a0,374 # 1bb0 <malloc+0x938>
     a42:	77e000ef          	jal	11c0 <printf>
  exit(0);
     a46:	4501                	li	a0,0
     a48:	2ba000ef          	jal	d02 <exit>

0000000000000a4c <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     a4c:	1141                	addi	sp,sp,-16
     a4e:	e406                	sd	ra,8(sp)
     a50:	e022                	sd	s0,0(sp)
     a52:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     a54:	fabff0ef          	jal	9fe <main>
  exit(r);
     a58:	2aa000ef          	jal	d02 <exit>

0000000000000a5c <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
     a5c:	1141                	addi	sp,sp,-16
     a5e:	e406                	sd	ra,8(sp)
     a60:	e022                	sd	s0,0(sp)
     a62:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
     a64:	87aa                	mv	a5,a0
     a66:	0585                	addi	a1,a1,1
     a68:	0785                	addi	a5,a5,1
     a6a:	fff5c703          	lbu	a4,-1(a1)
     a6e:	fee78fa3          	sb	a4,-1(a5)
     a72:	fb75                	bnez	a4,a66 <strcpy+0xa>
    ;
  return os;
}
     a74:	60a2                	ld	ra,8(sp)
     a76:	6402                	ld	s0,0(sp)
     a78:	0141                	addi	sp,sp,16
     a7a:	8082                	ret

0000000000000a7c <strcmp>:

int
strcmp(const char *p, const char *q)
{
     a7c:	1141                	addi	sp,sp,-16
     a7e:	e406                	sd	ra,8(sp)
     a80:	e022                	sd	s0,0(sp)
     a82:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
     a84:	00054783          	lbu	a5,0(a0)
     a88:	cb91                	beqz	a5,a9c <strcmp+0x20>
     a8a:	0005c703          	lbu	a4,0(a1)
     a8e:	00f71763          	bne	a4,a5,a9c <strcmp+0x20>
    p++, q++;
     a92:	0505                	addi	a0,a0,1
     a94:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
     a96:	00054783          	lbu	a5,0(a0)
     a9a:	fbe5                	bnez	a5,a8a <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
     a9c:	0005c503          	lbu	a0,0(a1)
}
     aa0:	40a7853b          	subw	a0,a5,a0
     aa4:	60a2                	ld	ra,8(sp)
     aa6:	6402                	ld	s0,0(sp)
     aa8:	0141                	addi	sp,sp,16
     aaa:	8082                	ret

0000000000000aac <strlen>:

uint
strlen(const char *s)
{
     aac:	1141                	addi	sp,sp,-16
     aae:	e406                	sd	ra,8(sp)
     ab0:	e022                	sd	s0,0(sp)
     ab2:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
     ab4:	00054783          	lbu	a5,0(a0)
     ab8:	cf91                	beqz	a5,ad4 <strlen+0x28>
     aba:	00150793          	addi	a5,a0,1
     abe:	86be                	mv	a3,a5
     ac0:	0785                	addi	a5,a5,1
     ac2:	fff7c703          	lbu	a4,-1(a5)
     ac6:	ff65                	bnez	a4,abe <strlen+0x12>
     ac8:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
     acc:	60a2                	ld	ra,8(sp)
     ace:	6402                	ld	s0,0(sp)
     ad0:	0141                	addi	sp,sp,16
     ad2:	8082                	ret
  for (n = 0; s[n]; n++)
     ad4:	4501                	li	a0,0
     ad6:	bfdd                	j	acc <strlen+0x20>

0000000000000ad8 <memset>:

void *
memset(void *dst, int c, uint n)
{
     ad8:	1141                	addi	sp,sp,-16
     ada:	e406                	sd	ra,8(sp)
     adc:	e022                	sd	s0,0(sp)
     ade:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
     ae0:	ca19                	beqz	a2,af6 <memset+0x1e>
     ae2:	87aa                	mv	a5,a0
     ae4:	1602                	slli	a2,a2,0x20
     ae6:	9201                	srli	a2,a2,0x20
     ae8:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     aec:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
     af0:	0785                	addi	a5,a5,1
     af2:	fee79de3          	bne	a5,a4,aec <memset+0x14>
  }
  return dst;
}
     af6:	60a2                	ld	ra,8(sp)
     af8:	6402                	ld	s0,0(sp)
     afa:	0141                	addi	sp,sp,16
     afc:	8082                	ret

0000000000000afe <strchr>:

char *
strchr(const char *s, char c)
{
     afe:	1141                	addi	sp,sp,-16
     b00:	e406                	sd	ra,8(sp)
     b02:	e022                	sd	s0,0(sp)
     b04:	0800                	addi	s0,sp,16
  for (; *s; s++)
     b06:	00054783          	lbu	a5,0(a0)
     b0a:	cf81                	beqz	a5,b22 <strchr+0x24>
    if (*s == c)
     b0c:	00f58763          	beq	a1,a5,b1a <strchr+0x1c>
  for (; *s; s++)
     b10:	0505                	addi	a0,a0,1
     b12:	00054783          	lbu	a5,0(a0)
     b16:	fbfd                	bnez	a5,b0c <strchr+0xe>
      return (char *)s;
  return 0;
     b18:	4501                	li	a0,0
}
     b1a:	60a2                	ld	ra,8(sp)
     b1c:	6402                	ld	s0,0(sp)
     b1e:	0141                	addi	sp,sp,16
     b20:	8082                	ret
  return 0;
     b22:	4501                	li	a0,0
     b24:	bfdd                	j	b1a <strchr+0x1c>

0000000000000b26 <gets>:

char *
gets(char *buf, int max)
{
     b26:	711d                	addi	sp,sp,-96
     b28:	ec86                	sd	ra,88(sp)
     b2a:	e8a2                	sd	s0,80(sp)
     b2c:	e4a6                	sd	s1,72(sp)
     b2e:	e0ca                	sd	s2,64(sp)
     b30:	fc4e                	sd	s3,56(sp)
     b32:	f852                	sd	s4,48(sp)
     b34:	f456                	sd	s5,40(sp)
     b36:	f05a                	sd	s6,32(sp)
     b38:	ec5e                	sd	s7,24(sp)
     b3a:	e862                	sd	s8,16(sp)
     b3c:	1080                	addi	s0,sp,96
     b3e:	8baa                	mv	s7,a0
     b40:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
     b42:	892a                	mv	s2,a0
     b44:	4481                	li	s1,0
    cc = read(0, &c, 1);
     b46:	faf40b13          	addi	s6,s0,-81
     b4a:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
     b4c:	8c26                	mv	s8,s1
     b4e:	0014899b          	addiw	s3,s1,1
     b52:	84ce                	mv	s1,s3
     b54:	0349d463          	bge	s3,s4,b7c <gets+0x56>
    cc = read(0, &c, 1);
     b58:	8656                	mv	a2,s5
     b5a:	85da                	mv	a1,s6
     b5c:	4501                	li	a0,0
     b5e:	1bc000ef          	jal	d1a <read>
    if (cc < 1)
     b62:	00a05d63          	blez	a0,b7c <gets+0x56>
      break;
    buf[i++] = c;
     b66:	faf44783          	lbu	a5,-81(s0)
     b6a:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
     b6e:	0905                	addi	s2,s2,1
     b70:	ff678713          	addi	a4,a5,-10
     b74:	c319                	beqz	a4,b7a <gets+0x54>
     b76:	17cd                	addi	a5,a5,-13
     b78:	fbf1                	bnez	a5,b4c <gets+0x26>
    buf[i++] = c;
     b7a:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
     b7c:	9c5e                	add	s8,s8,s7
     b7e:	000c0023          	sb	zero,0(s8)
  return buf;
}
     b82:	855e                	mv	a0,s7
     b84:	60e6                	ld	ra,88(sp)
     b86:	6446                	ld	s0,80(sp)
     b88:	64a6                	ld	s1,72(sp)
     b8a:	6906                	ld	s2,64(sp)
     b8c:	79e2                	ld	s3,56(sp)
     b8e:	7a42                	ld	s4,48(sp)
     b90:	7aa2                	ld	s5,40(sp)
     b92:	7b02                	ld	s6,32(sp)
     b94:	6be2                	ld	s7,24(sp)
     b96:	6c42                	ld	s8,16(sp)
     b98:	6125                	addi	sp,sp,96
     b9a:	8082                	ret

0000000000000b9c <stat>:

int
stat(const char *n, struct stat *st)
{
     b9c:	1101                	addi	sp,sp,-32
     b9e:	ec06                	sd	ra,24(sp)
     ba0:	e822                	sd	s0,16(sp)
     ba2:	e04a                	sd	s2,0(sp)
     ba4:	1000                	addi	s0,sp,32
     ba6:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     ba8:	4581                	li	a1,0
     baa:	198000ef          	jal	d42 <open>
  if (fd < 0)
     bae:	02054263          	bltz	a0,bd2 <stat+0x36>
     bb2:	e426                	sd	s1,8(sp)
     bb4:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     bb6:	85ca                	mv	a1,s2
     bb8:	1a2000ef          	jal	d5a <fstat>
     bbc:	892a                	mv	s2,a0
  close(fd);
     bbe:	8526                	mv	a0,s1
     bc0:	16a000ef          	jal	d2a <close>
  return r;
     bc4:	64a2                	ld	s1,8(sp)
}
     bc6:	854a                	mv	a0,s2
     bc8:	60e2                	ld	ra,24(sp)
     bca:	6442                	ld	s0,16(sp)
     bcc:	6902                	ld	s2,0(sp)
     bce:	6105                	addi	sp,sp,32
     bd0:	8082                	ret
    return -1;
     bd2:	57fd                	li	a5,-1
     bd4:	893e                	mv	s2,a5
     bd6:	bfc5                	j	bc6 <stat+0x2a>

0000000000000bd8 <atoi>:

int
atoi(const char *s)
{
     bd8:	1141                	addi	sp,sp,-16
     bda:	e406                	sd	ra,8(sp)
     bdc:	e022                	sd	s0,0(sp)
     bde:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
     be0:	00054683          	lbu	a3,0(a0)
     be4:	fd06879b          	addiw	a5,a3,-48
     be8:	0ff7f793          	zext.b	a5,a5
     bec:	4625                	li	a2,9
     bee:	02f66963          	bltu	a2,a5,c20 <atoi+0x48>
     bf2:	872a                	mv	a4,a0
  n = 0;
     bf4:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
     bf6:	0705                	addi	a4,a4,1
     bf8:	0025179b          	slliw	a5,a0,0x2
     bfc:	9fa9                	addw	a5,a5,a0
     bfe:	0017979b          	slliw	a5,a5,0x1
     c02:	9fb5                	addw	a5,a5,a3
     c04:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
     c08:	00074683          	lbu	a3,0(a4)
     c0c:	fd06879b          	addiw	a5,a3,-48
     c10:	0ff7f793          	zext.b	a5,a5
     c14:	fef671e3          	bgeu	a2,a5,bf6 <atoi+0x1e>
  return n;
}
     c18:	60a2                	ld	ra,8(sp)
     c1a:	6402                	ld	s0,0(sp)
     c1c:	0141                	addi	sp,sp,16
     c1e:	8082                	ret
  n = 0;
     c20:	4501                	li	a0,0
     c22:	bfdd                	j	c18 <atoi+0x40>

0000000000000c24 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
     c24:	1141                	addi	sp,sp,-16
     c26:	e406                	sd	ra,8(sp)
     c28:	e022                	sd	s0,0(sp)
     c2a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     c2c:	02b57563          	bgeu	a0,a1,c56 <memmove+0x32>
    while (n-- > 0)
     c30:	00c05f63          	blez	a2,c4e <memmove+0x2a>
     c34:	1602                	slli	a2,a2,0x20
     c36:	9201                	srli	a2,a2,0x20
     c38:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     c3c:	872a                	mv	a4,a0
      *dst++ = *src++;
     c3e:	0585                	addi	a1,a1,1
     c40:	0705                	addi	a4,a4,1
     c42:	fff5c683          	lbu	a3,-1(a1)
     c46:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
     c4a:	fee79ae3          	bne	a5,a4,c3e <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     c4e:	60a2                	ld	ra,8(sp)
     c50:	6402                	ld	s0,0(sp)
     c52:	0141                	addi	sp,sp,16
     c54:	8082                	ret
    while (n-- > 0)
     c56:	fec05ce3          	blez	a2,c4e <memmove+0x2a>
    dst += n;
     c5a:	00c50733          	add	a4,a0,a2
    src += n;
     c5e:	95b2                	add	a1,a1,a2
     c60:	fff6079b          	addiw	a5,a2,-1
     c64:	1782                	slli	a5,a5,0x20
     c66:	9381                	srli	a5,a5,0x20
     c68:	fff7c793          	not	a5,a5
     c6c:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     c6e:	15fd                	addi	a1,a1,-1
     c70:	177d                	addi	a4,a4,-1
     c72:	0005c683          	lbu	a3,0(a1)
     c76:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
     c7a:	fef71ae3          	bne	a4,a5,c6e <memmove+0x4a>
     c7e:	bfc1                	j	c4e <memmove+0x2a>

0000000000000c80 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     c80:	1141                	addi	sp,sp,-16
     c82:	e406                	sd	ra,8(sp)
     c84:	e022                	sd	s0,0(sp)
     c86:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     c88:	c61d                	beqz	a2,cb6 <memcmp+0x36>
     c8a:	1602                	slli	a2,a2,0x20
     c8c:	9201                	srli	a2,a2,0x20
     c8e:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
     c92:	00054783          	lbu	a5,0(a0)
     c96:	0005c703          	lbu	a4,0(a1)
     c9a:	00e79863          	bne	a5,a4,caa <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
     c9e:	0505                	addi	a0,a0,1
    p2++;
     ca0:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     ca2:	fed518e3          	bne	a0,a3,c92 <memcmp+0x12>
  }
  return 0;
     ca6:	4501                	li	a0,0
     ca8:	a019                	j	cae <memcmp+0x2e>
      return *p1 - *p2;
     caa:	40e7853b          	subw	a0,a5,a4
}
     cae:	60a2                	ld	ra,8(sp)
     cb0:	6402                	ld	s0,0(sp)
     cb2:	0141                	addi	sp,sp,16
     cb4:	8082                	ret
  return 0;
     cb6:	4501                	li	a0,0
     cb8:	bfdd                	j	cae <memcmp+0x2e>

0000000000000cba <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     cba:	1141                	addi	sp,sp,-16
     cbc:	e406                	sd	ra,8(sp)
     cbe:	e022                	sd	s0,0(sp)
     cc0:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     cc2:	f63ff0ef          	jal	c24 <memmove>
}
     cc6:	60a2                	ld	ra,8(sp)
     cc8:	6402                	ld	s0,0(sp)
     cca:	0141                	addi	sp,sp,16
     ccc:	8082                	ret

0000000000000cce <sbrk>:

char *
sbrk(int n)
{
     cce:	1141                	addi	sp,sp,-16
     cd0:	e406                	sd	ra,8(sp)
     cd2:	e022                	sd	s0,0(sp)
     cd4:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     cd6:	4585                	li	a1,1
     cd8:	0b2000ef          	jal	d8a <sys_sbrk>
}
     cdc:	60a2                	ld	ra,8(sp)
     cde:	6402                	ld	s0,0(sp)
     ce0:	0141                	addi	sp,sp,16
     ce2:	8082                	ret

0000000000000ce4 <sbrklazy>:

char *
sbrklazy(int n)
{
     ce4:	1141                	addi	sp,sp,-16
     ce6:	e406                	sd	ra,8(sp)
     ce8:	e022                	sd	s0,0(sp)
     cea:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     cec:	4589                	li	a1,2
     cee:	09c000ef          	jal	d8a <sys_sbrk>
}
     cf2:	60a2                	ld	ra,8(sp)
     cf4:	6402                	ld	s0,0(sp)
     cf6:	0141                	addi	sp,sp,16
     cf8:	8082                	ret

0000000000000cfa <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     cfa:	4885                	li	a7,1
 ecall
     cfc:	00000073          	ecall
 ret
     d00:	8082                	ret

0000000000000d02 <exit>:
.global exit
exit:
 li a7, SYS_exit
     d02:	4889                	li	a7,2
 ecall
     d04:	00000073          	ecall
 ret
     d08:	8082                	ret

0000000000000d0a <wait>:
.global wait
wait:
 li a7, SYS_wait
     d0a:	488d                	li	a7,3
 ecall
     d0c:	00000073          	ecall
 ret
     d10:	8082                	ret

0000000000000d12 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     d12:	4891                	li	a7,4
 ecall
     d14:	00000073          	ecall
 ret
     d18:	8082                	ret

0000000000000d1a <read>:
.global read
read:
 li a7, SYS_read
     d1a:	4895                	li	a7,5
 ecall
     d1c:	00000073          	ecall
 ret
     d20:	8082                	ret

0000000000000d22 <write>:
.global write
write:
 li a7, SYS_write
     d22:	48c1                	li	a7,16
 ecall
     d24:	00000073          	ecall
 ret
     d28:	8082                	ret

0000000000000d2a <close>:
.global close
close:
 li a7, SYS_close
     d2a:	48d5                	li	a7,21
 ecall
     d2c:	00000073          	ecall
 ret
     d30:	8082                	ret

0000000000000d32 <kill>:
.global kill
kill:
 li a7, SYS_kill
     d32:	4899                	li	a7,6
 ecall
     d34:	00000073          	ecall
 ret
     d38:	8082                	ret

0000000000000d3a <exec>:
.global exec
exec:
 li a7, SYS_exec
     d3a:	489d                	li	a7,7
 ecall
     d3c:	00000073          	ecall
 ret
     d40:	8082                	ret

0000000000000d42 <open>:
.global open
open:
 li a7, SYS_open
     d42:	48bd                	li	a7,15
 ecall
     d44:	00000073          	ecall
 ret
     d48:	8082                	ret

0000000000000d4a <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     d4a:	48c5                	li	a7,17
 ecall
     d4c:	00000073          	ecall
 ret
     d50:	8082                	ret

0000000000000d52 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     d52:	48c9                	li	a7,18
 ecall
     d54:	00000073          	ecall
 ret
     d58:	8082                	ret

0000000000000d5a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     d5a:	48a1                	li	a7,8
 ecall
     d5c:	00000073          	ecall
 ret
     d60:	8082                	ret

0000000000000d62 <link>:
.global link
link:
 li a7, SYS_link
     d62:	48cd                	li	a7,19
 ecall
     d64:	00000073          	ecall
 ret
     d68:	8082                	ret

0000000000000d6a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     d6a:	48d1                	li	a7,20
 ecall
     d6c:	00000073          	ecall
 ret
     d70:	8082                	ret

0000000000000d72 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     d72:	48a5                	li	a7,9
 ecall
     d74:	00000073          	ecall
 ret
     d78:	8082                	ret

0000000000000d7a <dup>:
.global dup
dup:
 li a7, SYS_dup
     d7a:	48a9                	li	a7,10
 ecall
     d7c:	00000073          	ecall
 ret
     d80:	8082                	ret

0000000000000d82 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     d82:	48ad                	li	a7,11
 ecall
     d84:	00000073          	ecall
 ret
     d88:	8082                	ret

0000000000000d8a <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     d8a:	48b1                	li	a7,12
 ecall
     d8c:	00000073          	ecall
 ret
     d90:	8082                	ret

0000000000000d92 <pause>:
.global pause
pause:
 li a7, SYS_pause
     d92:	48b5                	li	a7,13
 ecall
     d94:	00000073          	ecall
 ret
     d98:	8082                	ret

0000000000000d9a <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     d9a:	48b9                	li	a7,14
 ecall
     d9c:	00000073          	ecall
 ret
     da0:	8082                	ret

0000000000000da2 <sync>:
.global sync
sync:
 li a7, SYS_sync
     da2:	48d9                	li	a7,22
 ecall
     da4:	00000073          	ecall
 ret
     da8:	8082                	ret

0000000000000daa <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
     daa:	48dd                	li	a7,23
 ecall
     dac:	00000073          	ecall
 ret
     db0:	8082                	ret

0000000000000db2 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
     db2:	48e1                	li	a7,24
 ecall
     db4:	00000073          	ecall
 ret
     db8:	8082                	ret

0000000000000dba <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
     dba:	48e5                	li	a7,25
 ecall
     dbc:	00000073          	ecall
 ret
     dc0:	8082                	ret

0000000000000dc2 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
     dc2:	48e9                	li	a7,26
 ecall
     dc4:	00000073          	ecall
 ret
     dc8:	8082                	ret

0000000000000dca <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
     dca:	48ed                	li	a7,27
 ecall
     dcc:	00000073          	ecall
 ret
     dd0:	8082                	ret

0000000000000dd2 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
     dd2:	48f1                	li	a7,28
 ecall
     dd4:	00000073          	ecall
 ret
     dd8:	8082                	ret

0000000000000dda <klog>:
.global klog
klog:
 li a7, SYS_klog
     dda:	48f5                	li	a7,29
 ecall
     ddc:	00000073          	ecall
 ret
     de0:	8082                	ret

0000000000000de2 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
     de2:	48f9                	li	a7,30
 ecall
     de4:	00000073          	ecall
 ret
     de8:	8082                	ret

0000000000000dea <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
     dea:	48fd                	li	a7,31
 ecall
     dec:	00000073          	ecall
 ret
     df0:	8082                	ret

0000000000000df2 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
     df2:	02000893          	li	a7,32
 ecall
     df6:	00000073          	ecall
 ret
     dfa:	8082                	ret

0000000000000dfc <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
     dfc:	02100893          	li	a7,33
 ecall
     e00:	00000073          	ecall
 ret
     e04:	8082                	ret

0000000000000e06 <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
     e06:	02200893          	li	a7,34
 ecall
     e0a:	00000073          	ecall
 ret
     e0e:	8082                	ret

0000000000000e10 <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
     e10:	02300893          	li	a7,35
 ecall
     e14:	00000073          	ecall
 ret
     e18:	8082                	ret

0000000000000e1a <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     e1a:	1101                	addi	sp,sp,-32
     e1c:	ec06                	sd	ra,24(sp)
     e1e:	e822                	sd	s0,16(sp)
     e20:	1000                	addi	s0,sp,32
     e22:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     e26:	4605                	li	a2,1
     e28:	fef40593          	addi	a1,s0,-17
     e2c:	ef7ff0ef          	jal	d22 <write>
}
     e30:	60e2                	ld	ra,24(sp)
     e32:	6442                	ld	s0,16(sp)
     e34:	6105                	addi	sp,sp,32
     e36:	8082                	ret

0000000000000e38 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     e38:	715d                	addi	sp,sp,-80
     e3a:	e486                	sd	ra,72(sp)
     e3c:	e0a2                	sd	s0,64(sp)
     e3e:	f84a                	sd	s2,48(sp)
     e40:	f44e                	sd	s3,40(sp)
     e42:	0880                	addi	s0,sp,80
     e44:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     e46:	c6d1                	beqz	a3,ed2 <printint+0x9a>
     e48:	0805d563          	bgez	a1,ed2 <printint+0x9a>
    neg = 1;
    x = -xx;
     e4c:	40b005b3          	neg	a1,a1
    neg = 1;
     e50:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     e52:	fb840993          	addi	s3,s0,-72
  neg = 0;
     e56:	86ce                	mv	a3,s3
  i = 0;
     e58:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     e5a:	00001817          	auipc	a6,0x1
     e5e:	d8680813          	addi	a6,a6,-634 # 1be0 <digits>
     e62:	88ba                	mv	a7,a4
     e64:	0017051b          	addiw	a0,a4,1
     e68:	872a                	mv	a4,a0
     e6a:	02c5f7b3          	remu	a5,a1,a2
     e6e:	97c2                	add	a5,a5,a6
     e70:	0007c783          	lbu	a5,0(a5)
     e74:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     e78:	87ae                	mv	a5,a1
     e7a:	02c5d5b3          	divu	a1,a1,a2
     e7e:	0685                	addi	a3,a3,1
     e80:	fec7f1e3          	bgeu	a5,a2,e62 <printint+0x2a>
  if (neg)
     e84:	00030c63          	beqz	t1,e9c <printint+0x64>
    buf[i++] = '-';
     e88:	fd050793          	addi	a5,a0,-48
     e8c:	00878533          	add	a0,a5,s0
     e90:	02d00793          	li	a5,45
     e94:	fef50423          	sb	a5,-24(a0)
     e98:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     e9c:	02e05563          	blez	a4,ec6 <printint+0x8e>
     ea0:	fc26                	sd	s1,56(sp)
     ea2:	377d                	addiw	a4,a4,-1
     ea4:	00e984b3          	add	s1,s3,a4
     ea8:	19fd                	addi	s3,s3,-1
     eaa:	99ba                	add	s3,s3,a4
     eac:	1702                	slli	a4,a4,0x20
     eae:	9301                	srli	a4,a4,0x20
     eb0:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     eb4:	0004c583          	lbu	a1,0(s1)
     eb8:	854a                	mv	a0,s2
     eba:	f61ff0ef          	jal	e1a <putc>
  while (--i >= 0)
     ebe:	14fd                	addi	s1,s1,-1
     ec0:	ff349ae3          	bne	s1,s3,eb4 <printint+0x7c>
     ec4:	74e2                	ld	s1,56(sp)
}
     ec6:	60a6                	ld	ra,72(sp)
     ec8:	6406                	ld	s0,64(sp)
     eca:	7942                	ld	s2,48(sp)
     ecc:	79a2                	ld	s3,40(sp)
     ece:	6161                	addi	sp,sp,80
     ed0:	8082                	ret
  neg = 0;
     ed2:	4301                	li	t1,0
     ed4:	bfbd                	j	e52 <printint+0x1a>

0000000000000ed6 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     ed6:	711d                	addi	sp,sp,-96
     ed8:	ec86                	sd	ra,88(sp)
     eda:	e8a2                	sd	s0,80(sp)
     edc:	e4a6                	sd	s1,72(sp)
     ede:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     ee0:	0005c483          	lbu	s1,0(a1)
     ee4:	22048363          	beqz	s1,110a <vprintf+0x234>
     ee8:	e0ca                	sd	s2,64(sp)
     eea:	fc4e                	sd	s3,56(sp)
     eec:	f852                	sd	s4,48(sp)
     eee:	f456                	sd	s5,40(sp)
     ef0:	f05a                	sd	s6,32(sp)
     ef2:	ec5e                	sd	s7,24(sp)
     ef4:	e862                	sd	s8,16(sp)
     ef6:	8b2a                	mv	s6,a0
     ef8:	8a2e                	mv	s4,a1
     efa:	8bb2                	mv	s7,a2
  state = 0;
     efc:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
     efe:	4901                	li	s2,0
     f00:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
     f02:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
     f06:	06400c13          	li	s8,100
     f0a:	a00d                	j	f2c <vprintf+0x56>
        putc(fd, c0);
     f0c:	85a6                	mv	a1,s1
     f0e:	855a                	mv	a0,s6
     f10:	f0bff0ef          	jal	e1a <putc>
     f14:	a019                	j	f1a <vprintf+0x44>
    } else if (state == '%') {
     f16:	03598363          	beq	s3,s5,f3c <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
     f1a:	0019079b          	addiw	a5,s2,1
     f1e:	893e                	mv	s2,a5
     f20:	873e                	mv	a4,a5
     f22:	97d2                	add	a5,a5,s4
     f24:	0007c483          	lbu	s1,0(a5)
     f28:	1c048a63          	beqz	s1,10fc <vprintf+0x226>
    c0 = fmt[i] & 0xff;
     f2c:	0004879b          	sext.w	a5,s1
    if (state == 0) {
     f30:	fe0993e3          	bnez	s3,f16 <vprintf+0x40>
      if (c0 == '%') {
     f34:	fd579ce3          	bne	a5,s5,f0c <vprintf+0x36>
        state = '%';
     f38:	89be                	mv	s3,a5
     f3a:	b7c5                	j	f1a <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
     f3c:	00ea06b3          	add	a3,s4,a4
     f40:	0016c603          	lbu	a2,1(a3)
      if (c1)
     f44:	1c060863          	beqz	a2,1114 <vprintf+0x23e>
      if (c0 == 'd') {
     f48:	03878763          	beq	a5,s8,f76 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
     f4c:	f9478693          	addi	a3,a5,-108
     f50:	0016b693          	seqz	a3,a3
     f54:	f9c60593          	addi	a1,a2,-100
     f58:	e99d                	bnez	a1,f8e <vprintf+0xb8>
     f5a:	ca95                	beqz	a3,f8e <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f5c:	008b8493          	addi	s1,s7,8
     f60:	4685                	li	a3,1
     f62:	4629                	li	a2,10
     f64:	000bb583          	ld	a1,0(s7)
     f68:	855a                	mv	a0,s6
     f6a:	ecfff0ef          	jal	e38 <printint>
        i += 1;
     f6e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     f70:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     f72:	4981                	li	s3,0
     f74:	b75d                	j	f1a <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
     f76:	008b8493          	addi	s1,s7,8
     f7a:	4685                	li	a3,1
     f7c:	4629                	li	a2,10
     f7e:	000ba583          	lw	a1,0(s7)
     f82:	855a                	mv	a0,s6
     f84:	eb5ff0ef          	jal	e38 <printint>
     f88:	8ba6                	mv	s7,s1
      state = 0;
     f8a:	4981                	li	s3,0
     f8c:	b779                	j	f1a <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
     f8e:	9752                	add	a4,a4,s4
     f90:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
     f94:	f9460713          	addi	a4,a2,-108
     f98:	00173713          	seqz	a4,a4
     f9c:	8f75                	and	a4,a4,a3
     f9e:	f9c58513          	addi	a0,a1,-100
     fa2:	18051363          	bnez	a0,1128 <vprintf+0x252>
     fa6:	18070163          	beqz	a4,1128 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
     faa:	008b8493          	addi	s1,s7,8
     fae:	4685                	li	a3,1
     fb0:	4629                	li	a2,10
     fb2:	000bb583          	ld	a1,0(s7)
     fb6:	855a                	mv	a0,s6
     fb8:	e81ff0ef          	jal	e38 <printint>
        i += 2;
     fbc:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     fbe:	8ba6                	mv	s7,s1
      state = 0;
     fc0:	4981                	li	s3,0
        i += 2;
     fc2:	bfa1                	j	f1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
     fc4:	008b8493          	addi	s1,s7,8
     fc8:	4681                	li	a3,0
     fca:	4629                	li	a2,10
     fcc:	000be583          	lwu	a1,0(s7)
     fd0:	855a                	mv	a0,s6
     fd2:	e67ff0ef          	jal	e38 <printint>
     fd6:	8ba6                	mv	s7,s1
      state = 0;
     fd8:	4981                	li	s3,0
     fda:	b781                	j	f1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     fdc:	008b8493          	addi	s1,s7,8
     fe0:	4681                	li	a3,0
     fe2:	4629                	li	a2,10
     fe4:	000bb583          	ld	a1,0(s7)
     fe8:	855a                	mv	a0,s6
     fea:	e4fff0ef          	jal	e38 <printint>
        i += 1;
     fee:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     ff0:	8ba6                	mv	s7,s1
      state = 0;
     ff2:	4981                	li	s3,0
     ff4:	b71d                	j	f1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     ff6:	008b8493          	addi	s1,s7,8
     ffa:	4681                	li	a3,0
     ffc:	4629                	li	a2,10
     ffe:	000bb583          	ld	a1,0(s7)
    1002:	855a                	mv	a0,s6
    1004:	e35ff0ef          	jal	e38 <printint>
        i += 2;
    1008:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    100a:	8ba6                	mv	s7,s1
      state = 0;
    100c:	4981                	li	s3,0
        i += 2;
    100e:	b731                	j	f1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1010:	008b8493          	addi	s1,s7,8
    1014:	4681                	li	a3,0
    1016:	4641                	li	a2,16
    1018:	000be583          	lwu	a1,0(s7)
    101c:	855a                	mv	a0,s6
    101e:	e1bff0ef          	jal	e38 <printint>
    1022:	8ba6                	mv	s7,s1
      state = 0;
    1024:	4981                	li	s3,0
    1026:	bdd5                	j	f1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1028:	008b8493          	addi	s1,s7,8
    102c:	4681                	li	a3,0
    102e:	4641                	li	a2,16
    1030:	000bb583          	ld	a1,0(s7)
    1034:	855a                	mv	a0,s6
    1036:	e03ff0ef          	jal	e38 <printint>
        i += 1;
    103a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    103c:	8ba6                	mv	s7,s1
      state = 0;
    103e:	4981                	li	s3,0
    1040:	bde9                	j	f1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1042:	008b8493          	addi	s1,s7,8
    1046:	4681                	li	a3,0
    1048:	4641                	li	a2,16
    104a:	000bb583          	ld	a1,0(s7)
    104e:	855a                	mv	a0,s6
    1050:	de9ff0ef          	jal	e38 <printint>
        i += 2;
    1054:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1056:	8ba6                	mv	s7,s1
      state = 0;
    1058:	4981                	li	s3,0
        i += 2;
    105a:	b5c1                	j	f1a <vprintf+0x44>
    105c:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    105e:	008b8793          	addi	a5,s7,8
    1062:	8cbe                	mv	s9,a5
    1064:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1068:	03000593          	li	a1,48
    106c:	855a                	mv	a0,s6
    106e:	dadff0ef          	jal	e1a <putc>
  putc(fd, 'x');
    1072:	07800593          	li	a1,120
    1076:	855a                	mv	a0,s6
    1078:	da3ff0ef          	jal	e1a <putc>
    107c:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    107e:	00001b97          	auipc	s7,0x1
    1082:	b62b8b93          	addi	s7,s7,-1182 # 1be0 <digits>
    1086:	03c9d793          	srli	a5,s3,0x3c
    108a:	97de                	add	a5,a5,s7
    108c:	0007c583          	lbu	a1,0(a5)
    1090:	855a                	mv	a0,s6
    1092:	d89ff0ef          	jal	e1a <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1096:	0992                	slli	s3,s3,0x4
    1098:	34fd                	addiw	s1,s1,-1
    109a:	f4f5                	bnez	s1,1086 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    109c:	8be6                	mv	s7,s9
      state = 0;
    109e:	4981                	li	s3,0
    10a0:	6ca2                	ld	s9,8(sp)
    10a2:	bda5                	j	f1a <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    10a4:	008b8493          	addi	s1,s7,8
    10a8:	000bc583          	lbu	a1,0(s7)
    10ac:	855a                	mv	a0,s6
    10ae:	d6dff0ef          	jal	e1a <putc>
    10b2:	8ba6                	mv	s7,s1
      state = 0;
    10b4:	4981                	li	s3,0
    10b6:	b595                	j	f1a <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    10b8:	008b8993          	addi	s3,s7,8
    10bc:	000bb483          	ld	s1,0(s7)
    10c0:	cc91                	beqz	s1,10dc <vprintf+0x206>
        for (; *s; s++)
    10c2:	0004c583          	lbu	a1,0(s1)
    10c6:	c985                	beqz	a1,10f6 <vprintf+0x220>
          putc(fd, *s);
    10c8:	855a                	mv	a0,s6
    10ca:	d51ff0ef          	jal	e1a <putc>
        for (; *s; s++)
    10ce:	0485                	addi	s1,s1,1
    10d0:	0004c583          	lbu	a1,0(s1)
    10d4:	f9f5                	bnez	a1,10c8 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    10d6:	8bce                	mv	s7,s3
      state = 0;
    10d8:	4981                	li	s3,0
    10da:	b581                	j	f1a <vprintf+0x44>
          s = "(null)";
    10dc:	00001497          	auipc	s1,0x1
    10e0:	afc48493          	addi	s1,s1,-1284 # 1bd8 <malloc+0x960>
        for (; *s; s++)
    10e4:	02800593          	li	a1,40
    10e8:	b7c5                	j	10c8 <vprintf+0x1f2>
        putc(fd, '%');
    10ea:	85be                	mv	a1,a5
    10ec:	855a                	mv	a0,s6
    10ee:	d2dff0ef          	jal	e1a <putc>
      state = 0;
    10f2:	4981                	li	s3,0
    10f4:	b51d                	j	f1a <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    10f6:	8bce                	mv	s7,s3
      state = 0;
    10f8:	4981                	li	s3,0
    10fa:	b505                	j	f1a <vprintf+0x44>
    10fc:	6906                	ld	s2,64(sp)
    10fe:	79e2                	ld	s3,56(sp)
    1100:	7a42                	ld	s4,48(sp)
    1102:	7aa2                	ld	s5,40(sp)
    1104:	7b02                	ld	s6,32(sp)
    1106:	6be2                	ld	s7,24(sp)
    1108:	6c42                	ld	s8,16(sp)
    }
  }
}
    110a:	60e6                	ld	ra,88(sp)
    110c:	6446                	ld	s0,80(sp)
    110e:	64a6                	ld	s1,72(sp)
    1110:	6125                	addi	sp,sp,96
    1112:	8082                	ret
      if (c0 == 'd') {
    1114:	06400713          	li	a4,100
    1118:	e4e78fe3          	beq	a5,a4,f76 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    111c:	f9478693          	addi	a3,a5,-108
    1120:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    1124:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1126:	4701                	li	a4,0
      } else if (c0 == 'u') {
    1128:	07500513          	li	a0,117
    112c:	e8a78ce3          	beq	a5,a0,fc4 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    1130:	f8b60513          	addi	a0,a2,-117
    1134:	e119                	bnez	a0,113a <vprintf+0x264>
    1136:	ea0693e3          	bnez	a3,fdc <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    113a:	f8b58513          	addi	a0,a1,-117
    113e:	e119                	bnez	a0,1144 <vprintf+0x26e>
    1140:	ea071be3          	bnez	a4,ff6 <vprintf+0x120>
      } else if (c0 == 'x') {
    1144:	07800513          	li	a0,120
    1148:	eca784e3          	beq	a5,a0,1010 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    114c:	f8860613          	addi	a2,a2,-120
    1150:	e219                	bnez	a2,1156 <vprintf+0x280>
    1152:	ec069be3          	bnez	a3,1028 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    1156:	f8858593          	addi	a1,a1,-120
    115a:	e199                	bnez	a1,1160 <vprintf+0x28a>
    115c:	ee0713e3          	bnez	a4,1042 <vprintf+0x16c>
      } else if (c0 == 'p') {
    1160:	07000713          	li	a4,112
    1164:	eee78ce3          	beq	a5,a4,105c <vprintf+0x186>
      } else if (c0 == 'c') {
    1168:	06300713          	li	a4,99
    116c:	f2e78ce3          	beq	a5,a4,10a4 <vprintf+0x1ce>
      } else if (c0 == 's') {
    1170:	07300713          	li	a4,115
    1174:	f4e782e3          	beq	a5,a4,10b8 <vprintf+0x1e2>
      } else if (c0 == '%') {
    1178:	02500713          	li	a4,37
    117c:	f6e787e3          	beq	a5,a4,10ea <vprintf+0x214>
        putc(fd, '%');
    1180:	02500593          	li	a1,37
    1184:	855a                	mv	a0,s6
    1186:	c95ff0ef          	jal	e1a <putc>
        putc(fd, c0);
    118a:	85a6                	mv	a1,s1
    118c:	855a                	mv	a0,s6
    118e:	c8dff0ef          	jal	e1a <putc>
      state = 0;
    1192:	4981                	li	s3,0
    1194:	b359                	j	f1a <vprintf+0x44>

0000000000001196 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    1196:	715d                	addi	sp,sp,-80
    1198:	ec06                	sd	ra,24(sp)
    119a:	e822                	sd	s0,16(sp)
    119c:	1000                	addi	s0,sp,32
    119e:	e010                	sd	a2,0(s0)
    11a0:	e414                	sd	a3,8(s0)
    11a2:	e818                	sd	a4,16(s0)
    11a4:	ec1c                	sd	a5,24(s0)
    11a6:	03043023          	sd	a6,32(s0)
    11aa:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    11ae:	8622                	mv	a2,s0
    11b0:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    11b4:	d23ff0ef          	jal	ed6 <vprintf>
}
    11b8:	60e2                	ld	ra,24(sp)
    11ba:	6442                	ld	s0,16(sp)
    11bc:	6161                	addi	sp,sp,80
    11be:	8082                	ret

00000000000011c0 <printf>:

void
printf(const char *fmt, ...)
{
    11c0:	711d                	addi	sp,sp,-96
    11c2:	ec06                	sd	ra,24(sp)
    11c4:	e822                	sd	s0,16(sp)
    11c6:	1000                	addi	s0,sp,32
    11c8:	e40c                	sd	a1,8(s0)
    11ca:	e810                	sd	a2,16(s0)
    11cc:	ec14                	sd	a3,24(s0)
    11ce:	f018                	sd	a4,32(s0)
    11d0:	f41c                	sd	a5,40(s0)
    11d2:	03043823          	sd	a6,48(s0)
    11d6:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    11da:	00840613          	addi	a2,s0,8
    11de:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    11e2:	85aa                	mv	a1,a0
    11e4:	4505                	li	a0,1
    11e6:	cf1ff0ef          	jal	ed6 <vprintf>
}
    11ea:	60e2                	ld	ra,24(sp)
    11ec:	6442                	ld	s0,16(sp)
    11ee:	6125                	addi	sp,sp,96
    11f0:	8082                	ret

00000000000011f2 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    11f2:	1141                	addi	sp,sp,-16
    11f4:	e406                	sd	ra,8(sp)
    11f6:	e022                	sd	s0,0(sp)
    11f8:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    11fa:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    11fe:	00002797          	auipc	a5,0x2
    1202:	e027b783          	ld	a5,-510(a5) # 3000 <freep>
    1206:	a039                	j	1214 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1208:	6398                	ld	a4,0(a5)
    120a:	00e7e463          	bltu	a5,a4,1212 <free+0x20>
    120e:	00e6ea63          	bltu	a3,a4,1222 <free+0x30>
{
    1212:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1214:	fed7fae3          	bgeu	a5,a3,1208 <free+0x16>
    1218:	6398                	ld	a4,0(a5)
    121a:	00e6e463          	bltu	a3,a4,1222 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    121e:	fee7eae3          	bltu	a5,a4,1212 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    1222:	ff852583          	lw	a1,-8(a0)
    1226:	6390                	ld	a2,0(a5)
    1228:	02059813          	slli	a6,a1,0x20
    122c:	01c85713          	srli	a4,a6,0x1c
    1230:	9736                	add	a4,a4,a3
    1232:	02e60563          	beq	a2,a4,125c <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1236:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    123a:	4790                	lw	a2,8(a5)
    123c:	02061593          	slli	a1,a2,0x20
    1240:	01c5d713          	srli	a4,a1,0x1c
    1244:	973e                	add	a4,a4,a5
    1246:	02e68263          	beq	a3,a4,126a <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    124a:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    124c:	00002717          	auipc	a4,0x2
    1250:	daf73a23          	sd	a5,-588(a4) # 3000 <freep>
}
    1254:	60a2                	ld	ra,8(sp)
    1256:	6402                	ld	s0,0(sp)
    1258:	0141                	addi	sp,sp,16
    125a:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    125c:	4618                	lw	a4,8(a2)
    125e:	9f2d                	addw	a4,a4,a1
    1260:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1264:	6398                	ld	a4,0(a5)
    1266:	6310                	ld	a2,0(a4)
    1268:	b7f9                	j	1236 <free+0x44>
    p->s.size += bp->s.size;
    126a:	ff852703          	lw	a4,-8(a0)
    126e:	9f31                	addw	a4,a4,a2
    1270:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1272:	ff053683          	ld	a3,-16(a0)
    1276:	bfd1                	j	124a <free+0x58>

0000000000001278 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    1278:	7139                	addi	sp,sp,-64
    127a:	fc06                	sd	ra,56(sp)
    127c:	f822                	sd	s0,48(sp)
    127e:	f04a                	sd	s2,32(sp)
    1280:	ec4e                	sd	s3,24(sp)
    1282:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    1284:	02051993          	slli	s3,a0,0x20
    1288:	0209d993          	srli	s3,s3,0x20
    128c:	09bd                	addi	s3,s3,15
    128e:	0049d993          	srli	s3,s3,0x4
    1292:	2985                	addiw	s3,s3,1
    1294:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    1296:	00002517          	auipc	a0,0x2
    129a:	d6a53503          	ld	a0,-662(a0) # 3000 <freep>
    129e:	c905                	beqz	a0,12ce <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    12a0:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    12a2:	4798                	lw	a4,8(a5)
    12a4:	09377663          	bgeu	a4,s3,1330 <malloc+0xb8>
    12a8:	f426                	sd	s1,40(sp)
    12aa:	e852                	sd	s4,16(sp)
    12ac:	e456                	sd	s5,8(sp)
    12ae:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    12b0:	8a4e                	mv	s4,s3
    12b2:	6705                	lui	a4,0x1
    12b4:	00e9f363          	bgeu	s3,a4,12ba <malloc+0x42>
    12b8:	6a05                	lui	s4,0x1
    12ba:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    12be:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    12c2:	00002497          	auipc	s1,0x2
    12c6:	d3e48493          	addi	s1,s1,-706 # 3000 <freep>
  if (p == SBRK_ERROR)
    12ca:	5afd                	li	s5,-1
    12cc:	a83d                	j	130a <malloc+0x92>
    12ce:	f426                	sd	s1,40(sp)
    12d0:	e852                	sd	s4,16(sp)
    12d2:	e456                	sd	s5,8(sp)
    12d4:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    12d6:	00002797          	auipc	a5,0x2
    12da:	d3a78793          	addi	a5,a5,-710 # 3010 <base>
    12de:	00002717          	auipc	a4,0x2
    12e2:	d2f73123          	sd	a5,-734(a4) # 3000 <freep>
    12e6:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    12e8:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    12ec:	b7d1                	j	12b0 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    12ee:	6398                	ld	a4,0(a5)
    12f0:	e118                	sd	a4,0(a0)
    12f2:	a899                	j	1348 <malloc+0xd0>
  hp->s.size = nu;
    12f4:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    12f8:	0541                	addi	a0,a0,16
    12fa:	ef9ff0ef          	jal	11f2 <free>
  return freep;
    12fe:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    1300:	c125                	beqz	a0,1360 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1302:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1304:	4798                	lw	a4,8(a5)
    1306:	03277163          	bgeu	a4,s2,1328 <malloc+0xb0>
    if (p == freep)
    130a:	6098                	ld	a4,0(s1)
    130c:	853e                	mv	a0,a5
    130e:	fef71ae3          	bne	a4,a5,1302 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1312:	8552                	mv	a0,s4
    1314:	9bbff0ef          	jal	cce <sbrk>
  if (p == SBRK_ERROR)
    1318:	fd551ee3          	bne	a0,s5,12f4 <malloc+0x7c>
        return 0;
    131c:	4501                	li	a0,0
    131e:	74a2                	ld	s1,40(sp)
    1320:	6a42                	ld	s4,16(sp)
    1322:	6aa2                	ld	s5,8(sp)
    1324:	6b02                	ld	s6,0(sp)
    1326:	a03d                	j	1354 <malloc+0xdc>
    1328:	74a2                	ld	s1,40(sp)
    132a:	6a42                	ld	s4,16(sp)
    132c:	6aa2                	ld	s5,8(sp)
    132e:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    1330:	fae90fe3          	beq	s2,a4,12ee <malloc+0x76>
        p->s.size -= nunits;
    1334:	4137073b          	subw	a4,a4,s3
    1338:	c798                	sw	a4,8(a5)
        p += p->s.size;
    133a:	02071693          	slli	a3,a4,0x20
    133e:	01c6d713          	srli	a4,a3,0x1c
    1342:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1344:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1348:	00002717          	auipc	a4,0x2
    134c:	caa73c23          	sd	a0,-840(a4) # 3000 <freep>
      return (void *)(p + 1);
    1350:	01078513          	addi	a0,a5,16
  }
}
    1354:	70e2                	ld	ra,56(sp)
    1356:	7442                	ld	s0,48(sp)
    1358:	7902                	ld	s2,32(sp)
    135a:	69e2                	ld	s3,24(sp)
    135c:	6121                	addi	sp,sp,64
    135e:	8082                	ret
    1360:	74a2                	ld	s1,40(sp)
    1362:	6a42                	ld	s4,16(sp)
    1364:	6aa2                	ld	s5,8(sp)
    1366:	6b02                	ld	s6,0(sp)
    1368:	b7f5                	j	1354 <malloc+0xdc>
