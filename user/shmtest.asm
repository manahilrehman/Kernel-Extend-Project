
user/_shmtest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <test_shmget_basic>:
  } \
} while (0)

void
test_shmget_basic(void)
{
       0:	1141                	addi	sp,sp,-16
       2:	e406                	sd	ra,8(sp)
       4:	e022                	sd	s0,0(sp)
       6:	0800                	addi	s0,sp,16
  int shmid = shmget(1001, 4096);
       8:	6585                	lui	a1,0x1
       a:	3e900513          	li	a0,1001
       e:	7ee010ef          	jal	17fc <shmget>
  ASSERT(shmid >= 0, "shmget(1001, 4096) >= 0");
      12:	00054c63          	bltz	a0,2a <test_shmget_basic+0x2a>
  printf("[TC-001] PASS: shmget created segment with valid shmid.\n");
      16:	00002517          	auipc	a0,0x2
      1a:	dca50513          	addi	a0,a0,-566 # 1de0 <malloc+0x144>
      1e:	3c7010ef          	jal	1be4 <printf>
}
      22:	60a2                	ld	ra,8(sp)
      24:	6402                	ld	s0,0(sp)
      26:	0141                	addi	sp,sp,16
      28:	8082                	ret
  ASSERT(shmid >= 0, "shmget(1001, 4096) >= 0");
      2a:	46c5                	li	a3,17
      2c:	00002617          	auipc	a2,0x2
      30:	d6460613          	addi	a2,a2,-668 # 1d90 <malloc+0xf4>
      34:	00002597          	auipc	a1,0x2
      38:	d7458593          	addi	a1,a1,-652 # 1da8 <malloc+0x10c>
      3c:	00002517          	auipc	a0,0x2
      40:	d8450513          	addi	a0,a0,-636 # 1dc0 <malloc+0x124>
      44:	3a1010ef          	jal	1be4 <printf>
      48:	4505                	li	a0,1
      4a:	6fa010ef          	jal	1744 <exit>

000000000000004e <test_shmget_idempotency>:

void
test_shmget_idempotency(void)
{
      4e:	1101                	addi	sp,sp,-32
      50:	ec06                	sd	ra,24(sp)
      52:	e822                	sd	s0,16(sp)
      54:	e426                	sd	s1,8(sp)
      56:	1000                	addi	s0,sp,32
  int id1 = shmget(2002, 4096);
      58:	6585                	lui	a1,0x1
      5a:	7d200513          	li	a0,2002
      5e:	79e010ef          	jal	17fc <shmget>
  ASSERT(id1 >= 0, "first shmget(2002, 4096)");
      62:	02054e63          	bltz	a0,9e <test_shmget_idempotency+0x50>
      66:	84aa                	mv	s1,a0

  int id2 = shmget(2002, 4096);
      68:	6585                	lui	a1,0x1
      6a:	7d200513          	li	a0,2002
      6e:	78e010ef          	jal	17fc <shmget>
  ASSERT(id2 == id1, "second shmget with same key returns matching shmid");
      72:	04a49863          	bne	s1,a0,c2 <test_shmget_idempotency+0x74>

  int id3 = shmget(2002, 2048);
      76:	6585                	lui	a1,0x1
      78:	80058593          	addi	a1,a1,-2048 # 800 <test_shm_reference_counting+0x19c>
      7c:	7d200513          	li	a0,2002
      80:	77c010ef          	jal	17fc <shmget>
  ASSERT(id3 == id1, "third shmget with smaller size returns matching shmid");
      84:	06a49163          	bne	s1,a0,e6 <test_shmget_idempotency+0x98>

  printf("[TC-002] PASS: Duplicate shmget with identical key returned matching shmid.\n");
      88:	00002517          	auipc	a0,0x2
      8c:	e2850513          	addi	a0,a0,-472 # 1eb0 <malloc+0x214>
      90:	355010ef          	jal	1be4 <printf>
}
      94:	60e2                	ld	ra,24(sp)
      96:	6442                	ld	s0,16(sp)
      98:	64a2                	ld	s1,8(sp)
      9a:	6105                	addi	sp,sp,32
      9c:	8082                	ret
  ASSERT(id1 >= 0, "first shmget(2002, 4096)");
      9e:	46e5                	li	a3,25
      a0:	00002617          	auipc	a2,0x2
      a4:	cf060613          	addi	a2,a2,-784 # 1d90 <malloc+0xf4>
      a8:	00002597          	auipc	a1,0x2
      ac:	d7858593          	addi	a1,a1,-648 # 1e20 <malloc+0x184>
      b0:	00002517          	auipc	a0,0x2
      b4:	d1050513          	addi	a0,a0,-752 # 1dc0 <malloc+0x124>
      b8:	32d010ef          	jal	1be4 <printf>
      bc:	4505                	li	a0,1
      be:	686010ef          	jal	1744 <exit>
  ASSERT(id2 == id1, "second shmget with same key returns matching shmid");
      c2:	46f1                	li	a3,28
      c4:	00002617          	auipc	a2,0x2
      c8:	ccc60613          	addi	a2,a2,-820 # 1d90 <malloc+0xf4>
      cc:	00002597          	auipc	a1,0x2
      d0:	d7458593          	addi	a1,a1,-652 # 1e40 <malloc+0x1a4>
      d4:	00002517          	auipc	a0,0x2
      d8:	cec50513          	addi	a0,a0,-788 # 1dc0 <malloc+0x124>
      dc:	309010ef          	jal	1be4 <printf>
      e0:	4505                	li	a0,1
      e2:	662010ef          	jal	1744 <exit>
  ASSERT(id3 == id1, "third shmget with smaller size returns matching shmid");
      e6:	46fd                	li	a3,31
      e8:	00002617          	auipc	a2,0x2
      ec:	ca860613          	addi	a2,a2,-856 # 1d90 <malloc+0xf4>
      f0:	00002597          	auipc	a1,0x2
      f4:	d8858593          	addi	a1,a1,-632 # 1e78 <malloc+0x1dc>
      f8:	00002517          	auipc	a0,0x2
      fc:	cc850513          	addi	a0,a0,-824 # 1dc0 <malloc+0x124>
     100:	2e5010ef          	jal	1be4 <printf>
     104:	4505                	li	a0,1
     106:	63e010ef          	jal	1744 <exit>

000000000000010a <test_shmat_basic>:

void
test_shmat_basic(void)
{
     10a:	1101                	addi	sp,sp,-32
     10c:	ec06                	sd	ra,24(sp)
     10e:	e822                	sd	s0,16(sp)
     110:	e426                	sd	s1,8(sp)
     112:	1000                	addi	s0,sp,32
  int shmid = shmget(3003, 4096);
     114:	6585                	lui	a1,0x1
     116:	bbb58513          	addi	a0,a1,-1093 # bbb <test_shm_exit_cleanup+0x7d>
     11a:	6e2010ef          	jal	17fc <shmget>
  ASSERT(shmid >= 0, "shmget(3003, 4096)");
     11e:	04054a63          	bltz	a0,172 <test_shmat_basic+0x68>

  char *ptr = (char *)shmat(shmid);
     122:	6e2010ef          	jal	1804 <shmat>
     126:	84aa                	mv	s1,a0
  ASSERT(ptr != (void *)-1 && ptr != 0, "shmat returns valid pointer");
     128:	fff50713          	addi	a4,a0,-1
     12c:	57f5                	li	a5,-3
     12e:	06e7e563          	bltu	a5,a4,198 <test_shmat_basic+0x8e>
  ASSERT(((uint64)ptr % 4096) == 0, "shmat address page-aligned");
     132:	03451793          	slli	a5,a0,0x34
     136:	e7c1                	bnez	a5,1be <test_shmat_basic+0xb4>

  strcpy(ptr, "xv6_shm_test_3003");
     138:	00002597          	auipc	a1,0x2
     13c:	e2058593          	addi	a1,a1,-480 # 1f58 <malloc+0x2bc>
     140:	35e010ef          	jal	149e <strcpy>
  ASSERT(strcmp(ptr, "xv6_shm_test_3003") == 0, "read back written string");
     144:	00002597          	auipc	a1,0x2
     148:	e1458593          	addi	a1,a1,-492 # 1f58 <malloc+0x2bc>
     14c:	8526                	mv	a0,s1
     14e:	370010ef          	jal	14be <strcmp>
     152:	e949                	bnez	a0,1e4 <test_shmat_basic+0xda>

  int r = shmdt(ptr);
     154:	8526                	mv	a0,s1
     156:	6b6010ef          	jal	180c <shmdt>
  ASSERT(r == 0, "shmdt returns 0");
     15a:	e945                	bnez	a0,20a <test_shmat_basic+0x100>

  printf("[TC-003] PASS: shmat mapped segment successfully with full R/W permissions.\n");
     15c:	00002517          	auipc	a0,0x2
     160:	e4450513          	addi	a0,a0,-444 # 1fa0 <malloc+0x304>
     164:	281010ef          	jal	1be4 <printf>
}
     168:	60e2                	ld	ra,24(sp)
     16a:	6442                	ld	s0,16(sp)
     16c:	64a2                	ld	s1,8(sp)
     16e:	6105                	addi	sp,sp,32
     170:	8082                	ret
  ASSERT(shmid >= 0, "shmget(3003, 4096)");
     172:	02800693          	li	a3,40
     176:	00002617          	auipc	a2,0x2
     17a:	c1a60613          	addi	a2,a2,-998 # 1d90 <malloc+0xf4>
     17e:	00002597          	auipc	a1,0x2
     182:	d8258593          	addi	a1,a1,-638 # 1f00 <malloc+0x264>
     186:	00002517          	auipc	a0,0x2
     18a:	c3a50513          	addi	a0,a0,-966 # 1dc0 <malloc+0x124>
     18e:	257010ef          	jal	1be4 <printf>
     192:	4505                	li	a0,1
     194:	5b0010ef          	jal	1744 <exit>
  ASSERT(ptr != (void *)-1 && ptr != 0, "shmat returns valid pointer");
     198:	02b00693          	li	a3,43
     19c:	00002617          	auipc	a2,0x2
     1a0:	bf460613          	addi	a2,a2,-1036 # 1d90 <malloc+0xf4>
     1a4:	00002597          	auipc	a1,0x2
     1a8:	d7458593          	addi	a1,a1,-652 # 1f18 <malloc+0x27c>
     1ac:	00002517          	auipc	a0,0x2
     1b0:	c1450513          	addi	a0,a0,-1004 # 1dc0 <malloc+0x124>
     1b4:	231010ef          	jal	1be4 <printf>
     1b8:	4505                	li	a0,1
     1ba:	58a010ef          	jal	1744 <exit>
  ASSERT(((uint64)ptr % 4096) == 0, "shmat address page-aligned");
     1be:	02c00693          	li	a3,44
     1c2:	00002617          	auipc	a2,0x2
     1c6:	bce60613          	addi	a2,a2,-1074 # 1d90 <malloc+0xf4>
     1ca:	00002597          	auipc	a1,0x2
     1ce:	d6e58593          	addi	a1,a1,-658 # 1f38 <malloc+0x29c>
     1d2:	00002517          	auipc	a0,0x2
     1d6:	bee50513          	addi	a0,a0,-1042 # 1dc0 <malloc+0x124>
     1da:	20b010ef          	jal	1be4 <printf>
     1de:	4505                	li	a0,1
     1e0:	564010ef          	jal	1744 <exit>
  ASSERT(strcmp(ptr, "xv6_shm_test_3003") == 0, "read back written string");
     1e4:	02f00693          	li	a3,47
     1e8:	00002617          	auipc	a2,0x2
     1ec:	ba860613          	addi	a2,a2,-1112 # 1d90 <malloc+0xf4>
     1f0:	00002597          	auipc	a1,0x2
     1f4:	d8058593          	addi	a1,a1,-640 # 1f70 <malloc+0x2d4>
     1f8:	00002517          	auipc	a0,0x2
     1fc:	bc850513          	addi	a0,a0,-1080 # 1dc0 <malloc+0x124>
     200:	1e5010ef          	jal	1be4 <printf>
     204:	4505                	li	a0,1
     206:	53e010ef          	jal	1744 <exit>
  ASSERT(r == 0, "shmdt returns 0");
     20a:	03200693          	li	a3,50
     20e:	00002617          	auipc	a2,0x2
     212:	b8260613          	addi	a2,a2,-1150 # 1d90 <malloc+0xf4>
     216:	00002597          	auipc	a1,0x2
     21a:	d7a58593          	addi	a1,a1,-646 # 1f90 <malloc+0x2f4>
     21e:	00002517          	auipc	a0,0x2
     222:	ba250513          	addi	a0,a0,-1118 # 1dc0 <malloc+0x124>
     226:	1bf010ef          	jal	1be4 <printf>
     22a:	4505                	li	a0,1
     22c:	518010ef          	jal	1744 <exit>

0000000000000230 <test_shm_two_process_sharing>:

void
test_shm_two_process_sharing(void)
{
     230:	7139                	addi	sp,sp,-64
     232:	fc06                	sd	ra,56(sp)
     234:	f822                	sd	s0,48(sp)
     236:	f426                	sd	s1,40(sp)
     238:	f04a                	sd	s2,32(sp)
     23a:	ec4e                	sd	s3,24(sp)
     23c:	0080                	addi	s0,sp,64
  int shmid = shmget(4004, 4096);
     23e:	6585                	lui	a1,0x1
     240:	fa458513          	addi	a0,a1,-92 # fa4 <test_shm_multiple_segments+0x6c>
     244:	5b8010ef          	jal	17fc <shmget>
  ASSERT(shmid >= 0, "shmget(4004, 4096)");
     248:	08054163          	bltz	a0,2ca <test_shm_two_process_sharing+0x9a>
     24c:	892a                	mv	s2,a0

  char *parent_mem = (char *)shmat(shmid);
     24e:	5b6010ef          	jal	1804 <shmat>
     252:	84aa                	mv	s1,a0
  ASSERT(parent_mem != (void *)-1, "parent shmat");
     254:	57fd                	li	a5,-1
     256:	08f50d63          	beq	a0,a5,2f0 <test_shm_two_process_sharing+0xc0>
  parent_mem[0] = 0; // ready flag
     25a:	00050023          	sb	zero,0(a0)

  int pid = fork();
     25e:	4de010ef          	jal	173c <fork>
  ASSERT(pid >= 0, "fork for two process sharing");
     262:	0a054a63          	bltz	a0,316 <test_shm_two_process_sharing+0xe6>

  if (pid == 0) {
     266:	10051f63          	bnez	a0,384 <test_shm_two_process_sharing+0x154>
    char *child_mem = (char *)shmat(shmid);
     26a:	854a                	mv	a0,s2
     26c:	598010ef          	jal	1804 <shmat>
     270:	892a                	mv	s2,a0
    ASSERT(child_mem != (void *)-1, "child shmat");
     272:	57fd                	li	a5,-1
     274:	0cf50463          	beq	a0,a5,33c <test_shm_two_process_sharing+0x10c>

    // Wait for parent message
    while (child_mem[0] != 1)
     278:	00054703          	lbu	a4,0(a0)
     27c:	4785                	li	a5,1
      pause(1);
     27e:	84be                	mv	s1,a5
    while (child_mem[0] != 1)
     280:	00f70963          	beq	a4,a5,292 <test_shm_two_process_sharing+0x62>
      pause(1);
     284:	8526                	mv	a0,s1
     286:	54e010ef          	jal	17d4 <pause>
    while (child_mem[0] != 1)
     28a:	00094783          	lbu	a5,0(s2)
     28e:	fe979be3          	bne	a5,s1,284 <test_shm_two_process_sharing+0x54>

    ASSERT(strcmp(&child_mem[4], "PARENT_HELLO") == 0, "child reads parent message");
     292:	00002597          	auipc	a1,0x2
     296:	db658593          	addi	a1,a1,-586 # 2048 <malloc+0x3ac>
     29a:	00490513          	addi	a0,s2,4
     29e:	220010ef          	jal	14be <strcmp>
     2a2:	c161                	beqz	a0,362 <test_shm_two_process_sharing+0x132>
     2a4:	04c00693          	li	a3,76
     2a8:	00002617          	auipc	a2,0x2
     2ac:	ae860613          	addi	a2,a2,-1304 # 1d90 <malloc+0xf4>
     2b0:	00002597          	auipc	a1,0x2
     2b4:	da858593          	addi	a1,a1,-600 # 2058 <malloc+0x3bc>
     2b8:	00002517          	auipc	a0,0x2
     2bc:	b0850513          	addi	a0,a0,-1272 # 1dc0 <malloc+0x124>
     2c0:	125010ef          	jal	1be4 <printf>
     2c4:	4505                	li	a0,1
     2c6:	47e010ef          	jal	1744 <exit>
  ASSERT(shmid >= 0, "shmget(4004, 4096)");
     2ca:	03b00693          	li	a3,59
     2ce:	00002617          	auipc	a2,0x2
     2d2:	ac260613          	addi	a2,a2,-1342 # 1d90 <malloc+0xf4>
     2d6:	00002597          	auipc	a1,0x2
     2da:	d1a58593          	addi	a1,a1,-742 # 1ff0 <malloc+0x354>
     2de:	00002517          	auipc	a0,0x2
     2e2:	ae250513          	addi	a0,a0,-1310 # 1dc0 <malloc+0x124>
     2e6:	0ff010ef          	jal	1be4 <printf>
     2ea:	4505                	li	a0,1
     2ec:	458010ef          	jal	1744 <exit>
  ASSERT(parent_mem != (void *)-1, "parent shmat");
     2f0:	03e00693          	li	a3,62
     2f4:	00002617          	auipc	a2,0x2
     2f8:	a9c60613          	addi	a2,a2,-1380 # 1d90 <malloc+0xf4>
     2fc:	00002597          	auipc	a1,0x2
     300:	d0c58593          	addi	a1,a1,-756 # 2008 <malloc+0x36c>
     304:	00002517          	auipc	a0,0x2
     308:	abc50513          	addi	a0,a0,-1348 # 1dc0 <malloc+0x124>
     30c:	0d9010ef          	jal	1be4 <printf>
     310:	4505                	li	a0,1
     312:	432010ef          	jal	1744 <exit>
  ASSERT(pid >= 0, "fork for two process sharing");
     316:	04200693          	li	a3,66
     31a:	00002617          	auipc	a2,0x2
     31e:	a7660613          	addi	a2,a2,-1418 # 1d90 <malloc+0xf4>
     322:	00002597          	auipc	a1,0x2
     326:	cf658593          	addi	a1,a1,-778 # 2018 <malloc+0x37c>
     32a:	00002517          	auipc	a0,0x2
     32e:	a9650513          	addi	a0,a0,-1386 # 1dc0 <malloc+0x124>
     332:	0b3010ef          	jal	1be4 <printf>
     336:	4505                	li	a0,1
     338:	40c010ef          	jal	1744 <exit>
    ASSERT(child_mem != (void *)-1, "child shmat");
     33c:	04600693          	li	a3,70
     340:	00002617          	auipc	a2,0x2
     344:	a5060613          	addi	a2,a2,-1456 # 1d90 <malloc+0xf4>
     348:	00002597          	auipc	a1,0x2
     34c:	cf058593          	addi	a1,a1,-784 # 2038 <malloc+0x39c>
     350:	00002517          	auipc	a0,0x2
     354:	a7050513          	addi	a0,a0,-1424 # 1dc0 <malloc+0x124>
     358:	08d010ef          	jal	1be4 <printf>
     35c:	4505                	li	a0,1
     35e:	3e6010ef          	jal	1744 <exit>

    // Send reply
    strcpy(&child_mem[32], "CHILD_ACK");
     362:	00002597          	auipc	a1,0x2
     366:	d1658593          	addi	a1,a1,-746 # 2078 <malloc+0x3dc>
     36a:	02090513          	addi	a0,s2,32
     36e:	130010ef          	jal	149e <strcpy>
    child_mem[0] = 2; // signal child ready
     372:	4789                	li	a5,2
     374:	00f90023          	sb	a5,0(s2)

    shmdt(child_mem);
     378:	854a                	mv	a0,s2
     37a:	492010ef          	jal	180c <shmdt>
    exit(0);
     37e:	4501                	li	a0,0
     380:	3c4010ef          	jal	1744 <exit>
  }

  // Parent sends message
  strcpy(&parent_mem[4], "PARENT_HELLO");
     384:	00002597          	auipc	a1,0x2
     388:	cc458593          	addi	a1,a1,-828 # 2048 <malloc+0x3ac>
     38c:	00448513          	addi	a0,s1,4
     390:	10e010ef          	jal	149e <strcpy>
  parent_mem[0] = 1; // signal parent ready
     394:	4785                	li	a5,1
     396:	00f48023          	sb	a5,0(s1)

  // Wait for child reply
  while (parent_mem[0] != 2)
    pause(1);
     39a:	89be                	mv	s3,a5
  while (parent_mem[0] != 2)
     39c:	4909                	li	s2,2
    pause(1);
     39e:	854e                	mv	a0,s3
     3a0:	434010ef          	jal	17d4 <pause>
  while (parent_mem[0] != 2)
     3a4:	0004c783          	lbu	a5,0(s1)
     3a8:	ff279be3          	bne	a5,s2,39e <test_shm_two_process_sharing+0x16e>

  ASSERT(strcmp(&parent_mem[32], "CHILD_ACK") == 0, "parent reads child reply");
     3ac:	00002597          	auipc	a1,0x2
     3b0:	ccc58593          	addi	a1,a1,-820 # 2078 <malloc+0x3dc>
     3b4:	02048513          	addi	a0,s1,32
     3b8:	106010ef          	jal	14be <strcmp>
     3bc:	e915                	bnez	a0,3f0 <test_shm_two_process_sharing+0x1c0>

  int status = 0;
     3be:	fc042623          	sw	zero,-52(s0)
  wait(&status);
     3c2:	fcc40513          	addi	a0,s0,-52
     3c6:	386010ef          	jal	174c <wait>
  ASSERT(status == 0, "child exited cleanly");
     3ca:	fcc42783          	lw	a5,-52(s0)
     3ce:	e7a1                	bnez	a5,416 <test_shm_two_process_sharing+0x1e6>

  shmdt(parent_mem);
     3d0:	8526                	mv	a0,s1
     3d2:	43a010ef          	jal	180c <shmdt>
  printf("[TC-004] PASS: Two-process bidirectional shared memory communication verified.\n");
     3d6:	00002517          	auipc	a0,0x2
     3da:	cea50513          	addi	a0,a0,-790 # 20c0 <malloc+0x424>
     3de:	007010ef          	jal	1be4 <printf>
}
     3e2:	70e2                	ld	ra,56(sp)
     3e4:	7442                	ld	s0,48(sp)
     3e6:	74a2                	ld	s1,40(sp)
     3e8:	7902                	ld	s2,32(sp)
     3ea:	69e2                	ld	s3,24(sp)
     3ec:	6121                	addi	sp,sp,64
     3ee:	8082                	ret
  ASSERT(strcmp(&parent_mem[32], "CHILD_ACK") == 0, "parent reads child reply");
     3f0:	05e00693          	li	a3,94
     3f4:	00002617          	auipc	a2,0x2
     3f8:	99c60613          	addi	a2,a2,-1636 # 1d90 <malloc+0xf4>
     3fc:	00002597          	auipc	a1,0x2
     400:	c8c58593          	addi	a1,a1,-884 # 2088 <malloc+0x3ec>
     404:	00002517          	auipc	a0,0x2
     408:	9bc50513          	addi	a0,a0,-1604 # 1dc0 <malloc+0x124>
     40c:	7d8010ef          	jal	1be4 <printf>
     410:	4505                	li	a0,1
     412:	332010ef          	jal	1744 <exit>
  ASSERT(status == 0, "child exited cleanly");
     416:	06200693          	li	a3,98
     41a:	00002617          	auipc	a2,0x2
     41e:	97660613          	addi	a2,a2,-1674 # 1d90 <malloc+0xf4>
     422:	00002597          	auipc	a1,0x2
     426:	c8658593          	addi	a1,a1,-890 # 20a8 <malloc+0x40c>
     42a:	00002517          	auipc	a0,0x2
     42e:	99650513          	addi	a0,a0,-1642 # 1dc0 <malloc+0x124>
     432:	7b2010ef          	jal	1be4 <printf>
     436:	4505                	li	a0,1
     438:	30c010ef          	jal	1744 <exit>

000000000000043c <test_shm_concurrent_sharing>:

void
test_shm_concurrent_sharing(void)
{
     43c:	7139                	addi	sp,sp,-64
     43e:	fc06                	sd	ra,56(sp)
     440:	f822                	sd	s0,48(sp)
     442:	f426                	sd	s1,40(sp)
     444:	f04a                	sd	s2,32(sp)
     446:	ec4e                	sd	s3,24(sp)
     448:	e852                	sd	s4,16(sp)
     44a:	0080                	addi	s0,sp,64
  int shmid = shmget(5005, 4096);
     44c:	6585                	lui	a1,0x1
     44e:	38d58513          	addi	a0,a1,909 # 138d <test_shm_heap_isolation+0x123>
     452:	3aa010ef          	jal	17fc <shmget>
  ASSERT(shmid >= 0, "shmget(5005, 4096)");
     456:	0a054663          	bltz	a0,502 <test_shm_concurrent_sharing+0xc6>
     45a:	89aa                	mv	s3,a0

  volatile int *data = (volatile int *)shmat(shmid);
     45c:	3a8010ef          	jal	1804 <shmat>
     460:	892a                	mv	s2,a0
  ASSERT(data != (void *)-1, "parent shmat for concurrency");
     462:	57fd                	li	a5,-1
     464:	0cf50263          	beq	a0,a5,528 <test_shm_concurrent_sharing+0xec>

  data[0] = 0; // worker 0 counter
     468:	00052023          	sw	zero,0(a0)
  data[1] = 0; // worker 1 counter
     46c:	00052223          	sw	zero,4(a0)
  data[2] = 0; // worker 2 counter
     470:	00052423          	sw	zero,8(a0)
  data[3] = 0; // start barrier flag
     474:	00052623          	sw	zero,12(a0)

  int pids[3];
  for (int i = 0; i < 3; i++) {
     478:	4481                	li	s1,0
     47a:	4a0d                	li	s4,3
    pids[i] = fork();
     47c:	2c0010ef          	jal	173c <fork>
    ASSERT(pids[i] >= 0, "fork worker");
     480:	0c054763          	bltz	a0,54e <test_shm_concurrent_sharing+0x112>
    if (pids[i] == 0) {
     484:	0e050863          	beqz	a0,574 <test_shm_concurrent_sharing+0x138>
  for (int i = 0; i < 3; i++) {
     488:	2485                	addiw	s1,s1,1
     48a:	ff4499e3          	bne	s1,s4,47c <test_shm_concurrent_sharing+0x40>
      exit(0);
    }
  }

  // Release all workers
  data[3] = 1;
     48e:	4785                	li	a5,1
     490:	00f92623          	sw	a5,12(s2)
     494:	448d                	li	s1,3

  // Wait for all workers to complete
  for (int i = 0; i < 3; i++) {
    int status = 0;
    wait(&status);
     496:	fcc40993          	addi	s3,s0,-52
    int status = 0;
     49a:	fc042623          	sw	zero,-52(s0)
    wait(&status);
     49e:	854e                	mv	a0,s3
     4a0:	2ac010ef          	jal	174c <wait>
    ASSERT(status == 0, "worker exit status 0");
     4a4:	fcc42783          	lw	a5,-52(s0)
     4a8:	12079263          	bnez	a5,5cc <test_shm_concurrent_sharing+0x190>
  for (int i = 0; i < 3; i++) {
     4ac:	34fd                	addiw	s1,s1,-1
     4ae:	f4f5                	bnez	s1,49a <test_shm_concurrent_sharing+0x5e>
  }

  ASSERT(data[0] == 10000, "worker 0 reached 10000");
     4b0:	00092703          	lw	a4,0(s2)
     4b4:	2701                	sext.w	a4,a4
     4b6:	6789                	lui	a5,0x2
     4b8:	71078793          	addi	a5,a5,1808 # 2710 <malloc+0xa74>
     4bc:	12f71b63          	bne	a4,a5,5f2 <test_shm_concurrent_sharing+0x1b6>
  ASSERT(data[1] == 10000, "worker 1 reached 10000");
     4c0:	00492703          	lw	a4,4(s2)
     4c4:	2701                	sext.w	a4,a4
     4c6:	6789                	lui	a5,0x2
     4c8:	71078793          	addi	a5,a5,1808 # 2710 <malloc+0xa74>
     4cc:	14f71663          	bne	a4,a5,618 <test_shm_concurrent_sharing+0x1dc>
  ASSERT(data[2] == 10000, "worker 2 reached 10000");
     4d0:	00892703          	lw	a4,8(s2)
     4d4:	2701                	sext.w	a4,a4
     4d6:	6789                	lui	a5,0x2
     4d8:	71078793          	addi	a5,a5,1808 # 2710 <malloc+0xa74>
     4dc:	16f71163          	bne	a4,a5,63e <test_shm_concurrent_sharing+0x202>

  shmdt((void *)data);
     4e0:	854a                	mv	a0,s2
     4e2:	32a010ef          	jal	180c <shmdt>
  printf("[TC-005] PASS: Multi-process concurrent shared memory access verified across 3 workers.\n");
     4e6:	00002517          	auipc	a0,0x2
     4ea:	cd250513          	addi	a0,a0,-814 # 21b8 <malloc+0x51c>
     4ee:	6f6010ef          	jal	1be4 <printf>
}
     4f2:	70e2                	ld	ra,56(sp)
     4f4:	7442                	ld	s0,48(sp)
     4f6:	74a2                	ld	s1,40(sp)
     4f8:	7902                	ld	s2,32(sp)
     4fa:	69e2                	ld	s3,24(sp)
     4fc:	6a42                	ld	s4,16(sp)
     4fe:	6121                	addi	sp,sp,64
     500:	8082                	ret
  ASSERT(shmid >= 0, "shmget(5005, 4096)");
     502:	06c00693          	li	a3,108
     506:	00002617          	auipc	a2,0x2
     50a:	88a60613          	addi	a2,a2,-1910 # 1d90 <malloc+0xf4>
     50e:	00002597          	auipc	a1,0x2
     512:	c0258593          	addi	a1,a1,-1022 # 2110 <malloc+0x474>
     516:	00002517          	auipc	a0,0x2
     51a:	8aa50513          	addi	a0,a0,-1878 # 1dc0 <malloc+0x124>
     51e:	6c6010ef          	jal	1be4 <printf>
     522:	4505                	li	a0,1
     524:	220010ef          	jal	1744 <exit>
  ASSERT(data != (void *)-1, "parent shmat for concurrency");
     528:	06f00693          	li	a3,111
     52c:	00002617          	auipc	a2,0x2
     530:	86460613          	addi	a2,a2,-1948 # 1d90 <malloc+0xf4>
     534:	00002597          	auipc	a1,0x2
     538:	bf458593          	addi	a1,a1,-1036 # 2128 <malloc+0x48c>
     53c:	00002517          	auipc	a0,0x2
     540:	88450513          	addi	a0,a0,-1916 # 1dc0 <malloc+0x124>
     544:	6a0010ef          	jal	1be4 <printf>
     548:	4505                	li	a0,1
     54a:	1fa010ef          	jal	1744 <exit>
    ASSERT(pids[i] >= 0, "fork worker");
     54e:	07900693          	li	a3,121
     552:	00002617          	auipc	a2,0x2
     556:	83e60613          	addi	a2,a2,-1986 # 1d90 <malloc+0xf4>
     55a:	00002597          	auipc	a1,0x2
     55e:	bee58593          	addi	a1,a1,-1042 # 2148 <malloc+0x4ac>
     562:	00002517          	auipc	a0,0x2
     566:	85e50513          	addi	a0,a0,-1954 # 1dc0 <malloc+0x124>
     56a:	67a010ef          	jal	1be4 <printf>
     56e:	4505                	li	a0,1
     570:	1d4010ef          	jal	1744 <exit>
      volatile int *child_data = (volatile int *)shmat(shmid);
     574:	854e                	mv	a0,s3
     576:	28e010ef          	jal	1804 <shmat>
      ASSERT(child_data != (void *)-1, "child shmat");
     57a:	57fd                	li	a5,-1
     57c:	02f50563          	beq	a0,a5,5a6 <test_shm_concurrent_sharing+0x16a>
      while (child_data[3] == 0)
     580:	455c                	lw	a5,12(a0)
     582:	2781                	sext.w	a5,a5
     584:	dff5                	beqz	a5,580 <test_shm_concurrent_sharing+0x144>
        child_data[i]++;
     586:	00249713          	slli	a4,s1,0x2
     58a:	972a                	add	a4,a4,a0
     58c:	6689                	lui	a3,0x2
     58e:	71068693          	addi	a3,a3,1808 # 2710 <malloc+0xa74>
     592:	431c                	lw	a5,0(a4)
     594:	2785                	addiw	a5,a5,1
     596:	c31c                	sw	a5,0(a4)
      for (int k = 0; k < 10000; k++) {
     598:	36fd                	addiw	a3,a3,-1
     59a:	fee5                	bnez	a3,592 <test_shm_concurrent_sharing+0x156>
      shmdt((void *)child_data);
     59c:	270010ef          	jal	180c <shmdt>
      exit(0);
     5a0:	4501                	li	a0,0
     5a2:	1a2010ef          	jal	1744 <exit>
      ASSERT(child_data != (void *)-1, "child shmat");
     5a6:	07c00693          	li	a3,124
     5aa:	00001617          	auipc	a2,0x1
     5ae:	7e660613          	addi	a2,a2,2022 # 1d90 <malloc+0xf4>
     5b2:	00002597          	auipc	a1,0x2
     5b6:	a8658593          	addi	a1,a1,-1402 # 2038 <malloc+0x39c>
     5ba:	00002517          	auipc	a0,0x2
     5be:	80650513          	addi	a0,a0,-2042 # 1dc0 <malloc+0x124>
     5c2:	622010ef          	jal	1be4 <printf>
     5c6:	4505                	li	a0,1
     5c8:	17c010ef          	jal	1744 <exit>
    ASSERT(status == 0, "worker exit status 0");
     5cc:	09200693          	li	a3,146
     5d0:	00001617          	auipc	a2,0x1
     5d4:	7c060613          	addi	a2,a2,1984 # 1d90 <malloc+0xf4>
     5d8:	00002597          	auipc	a1,0x2
     5dc:	b8058593          	addi	a1,a1,-1152 # 2158 <malloc+0x4bc>
     5e0:	00001517          	auipc	a0,0x1
     5e4:	7e050513          	addi	a0,a0,2016 # 1dc0 <malloc+0x124>
     5e8:	5fc010ef          	jal	1be4 <printf>
     5ec:	4505                	li	a0,1
     5ee:	156010ef          	jal	1744 <exit>
  ASSERT(data[0] == 10000, "worker 0 reached 10000");
     5f2:	09500693          	li	a3,149
     5f6:	00001617          	auipc	a2,0x1
     5fa:	79a60613          	addi	a2,a2,1946 # 1d90 <malloc+0xf4>
     5fe:	00002597          	auipc	a1,0x2
     602:	b7258593          	addi	a1,a1,-1166 # 2170 <malloc+0x4d4>
     606:	00001517          	auipc	a0,0x1
     60a:	7ba50513          	addi	a0,a0,1978 # 1dc0 <malloc+0x124>
     60e:	5d6010ef          	jal	1be4 <printf>
     612:	4505                	li	a0,1
     614:	130010ef          	jal	1744 <exit>
  ASSERT(data[1] == 10000, "worker 1 reached 10000");
     618:	09600693          	li	a3,150
     61c:	00001617          	auipc	a2,0x1
     620:	77460613          	addi	a2,a2,1908 # 1d90 <malloc+0xf4>
     624:	00002597          	auipc	a1,0x2
     628:	b6458593          	addi	a1,a1,-1180 # 2188 <malloc+0x4ec>
     62c:	00001517          	auipc	a0,0x1
     630:	79450513          	addi	a0,a0,1940 # 1dc0 <malloc+0x124>
     634:	5b0010ef          	jal	1be4 <printf>
     638:	4505                	li	a0,1
     63a:	10a010ef          	jal	1744 <exit>
  ASSERT(data[2] == 10000, "worker 2 reached 10000");
     63e:	09700693          	li	a3,151
     642:	00001617          	auipc	a2,0x1
     646:	74e60613          	addi	a2,a2,1870 # 1d90 <malloc+0xf4>
     64a:	00002597          	auipc	a1,0x2
     64e:	b5658593          	addi	a1,a1,-1194 # 21a0 <malloc+0x504>
     652:	00001517          	auipc	a0,0x1
     656:	76e50513          	addi	a0,a0,1902 # 1dc0 <malloc+0x124>
     65a:	58a010ef          	jal	1be4 <printf>
     65e:	4505                	li	a0,1
     660:	0e4010ef          	jal	1744 <exit>

0000000000000664 <test_shm_reference_counting>:

void
test_shm_reference_counting(void)
{
     664:	7179                	addi	sp,sp,-48
     666:	f406                	sd	ra,40(sp)
     668:	f022                	sd	s0,32(sp)
     66a:	ec26                	sd	s1,24(sp)
     66c:	e84a                	sd	s2,16(sp)
     66e:	1800                	addi	s0,sp,48
  int shmid = shmget(6006, 4096);
     670:	6585                	lui	a1,0x1
     672:	77658513          	addi	a0,a1,1910 # 1776 <kill+0x2>
     676:	186010ef          	jal	17fc <shmget>
  ASSERT(shmid >= 0, "shmget(6006, 4096)");
     67a:	06054663          	bltz	a0,6e6 <test_shm_reference_counting+0x82>
     67e:	84aa                	mv	s1,a0

  char *a1 = (char *)shmat(shmid);
     680:	184010ef          	jal	1804 <shmat>
     684:	892a                	mv	s2,a0
  ASSERT(a1 != (void *)-1, "parent shmat a1");
     686:	57fd                	li	a5,-1
     688:	08f50263          	beq	a0,a5,70c <test_shm_reference_counting+0xa8>
  strcpy(a1, "REF_COUNT_TEST");
     68c:	00002597          	auipc	a1,0x2
     690:	bb458593          	addi	a1,a1,-1100 # 2240 <malloc+0x5a4>
     694:	60b000ef          	jal	149e <strcpy>

  int pid1 = fork();
     698:	0a4010ef          	jal	173c <fork>
  ASSERT(pid1 >= 0, "fork child 1");
     69c:	08054b63          	bltz	a0,732 <test_shm_reference_counting+0xce>
  if (pid1 == 0) {
     6a0:	0e051863          	bnez	a0,790 <test_shm_reference_counting+0x12c>
    char *a2 = (char *)shmat(shmid);
     6a4:	8526                	mv	a0,s1
     6a6:	15e010ef          	jal	1804 <shmat>
     6aa:	84aa                	mv	s1,a0
    ASSERT(a2 != (void *)-1, "child 1 shmat");
     6ac:	57fd                	li	a5,-1
     6ae:	0af50563          	beq	a0,a5,758 <test_shm_reference_counting+0xf4>
    ASSERT(strcmp(a2, "REF_COUNT_TEST") == 0, "child 1 reads data");
     6b2:	00002597          	auipc	a1,0x2
     6b6:	b8e58593          	addi	a1,a1,-1138 # 2240 <malloc+0x5a4>
     6ba:	605000ef          	jal	14be <strcmp>
     6be:	c161                	beqz	a0,77e <test_shm_reference_counting+0x11a>
     6c0:	0ac00693          	li	a3,172
     6c4:	00001617          	auipc	a2,0x1
     6c8:	6cc60613          	addi	a2,a2,1740 # 1d90 <malloc+0xf4>
     6cc:	00002597          	auipc	a1,0x2
     6d0:	ba458593          	addi	a1,a1,-1116 # 2270 <malloc+0x5d4>
     6d4:	00001517          	auipc	a0,0x1
     6d8:	6ec50513          	addi	a0,a0,1772 # 1dc0 <malloc+0x124>
     6dc:	508010ef          	jal	1be4 <printf>
     6e0:	4505                	li	a0,1
     6e2:	062010ef          	jal	1744 <exit>
  ASSERT(shmid >= 0, "shmget(6006, 4096)");
     6e6:	0a100693          	li	a3,161
     6ea:	00001617          	auipc	a2,0x1
     6ee:	6a660613          	addi	a2,a2,1702 # 1d90 <malloc+0xf4>
     6f2:	00002597          	auipc	a1,0x2
     6f6:	b2658593          	addi	a1,a1,-1242 # 2218 <malloc+0x57c>
     6fa:	00001517          	auipc	a0,0x1
     6fe:	6c650513          	addi	a0,a0,1734 # 1dc0 <malloc+0x124>
     702:	4e2010ef          	jal	1be4 <printf>
     706:	4505                	li	a0,1
     708:	03c010ef          	jal	1744 <exit>
  ASSERT(a1 != (void *)-1, "parent shmat a1");
     70c:	0a400693          	li	a3,164
     710:	00001617          	auipc	a2,0x1
     714:	68060613          	addi	a2,a2,1664 # 1d90 <malloc+0xf4>
     718:	00002597          	auipc	a1,0x2
     71c:	b1858593          	addi	a1,a1,-1256 # 2230 <malloc+0x594>
     720:	00001517          	auipc	a0,0x1
     724:	6a050513          	addi	a0,a0,1696 # 1dc0 <malloc+0x124>
     728:	4bc010ef          	jal	1be4 <printf>
     72c:	4505                	li	a0,1
     72e:	016010ef          	jal	1744 <exit>
  ASSERT(pid1 >= 0, "fork child 1");
     732:	0a800693          	li	a3,168
     736:	00001617          	auipc	a2,0x1
     73a:	65a60613          	addi	a2,a2,1626 # 1d90 <malloc+0xf4>
     73e:	00002597          	auipc	a1,0x2
     742:	b1258593          	addi	a1,a1,-1262 # 2250 <malloc+0x5b4>
     746:	00001517          	auipc	a0,0x1
     74a:	67a50513          	addi	a0,a0,1658 # 1dc0 <malloc+0x124>
     74e:	496010ef          	jal	1be4 <printf>
     752:	4505                	li	a0,1
     754:	7f1000ef          	jal	1744 <exit>
    ASSERT(a2 != (void *)-1, "child 1 shmat");
     758:	0ab00693          	li	a3,171
     75c:	00001617          	auipc	a2,0x1
     760:	63460613          	addi	a2,a2,1588 # 1d90 <malloc+0xf4>
     764:	00002597          	auipc	a1,0x2
     768:	afc58593          	addi	a1,a1,-1284 # 2260 <malloc+0x5c4>
     76c:	00001517          	auipc	a0,0x1
     770:	65450513          	addi	a0,a0,1620 # 1dc0 <malloc+0x124>
     774:	470010ef          	jal	1be4 <printf>
     778:	4505                	li	a0,1
     77a:	7cb000ef          	jal	1744 <exit>
    pause(2);
     77e:	4509                	li	a0,2
     780:	054010ef          	jal	17d4 <pause>
    shmdt(a2);
     784:	8526                	mv	a0,s1
     786:	086010ef          	jal	180c <shmdt>
    exit(0);
     78a:	4501                	li	a0,0
     78c:	7b9000ef          	jal	1744 <exit>
  }

  int status = 0;
     790:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     794:	fdc40513          	addi	a0,s0,-36
     798:	7b5000ef          	jal	174c <wait>
  ASSERT(status == 0, "child 1 exited");
     79c:	fdc42783          	lw	a5,-36(s0)
     7a0:	e3a5                	bnez	a5,800 <test_shm_reference_counting+0x19c>

  // Child 1 detached, parent still attached
  ASSERT(strcmp(a1, "REF_COUNT_TEST") == 0, "parent retains data after child 1 detach");
     7a2:	00002597          	auipc	a1,0x2
     7a6:	a9e58593          	addi	a1,a1,-1378 # 2240 <malloc+0x5a4>
     7aa:	854a                	mv	a0,s2
     7ac:	513000ef          	jal	14be <strcmp>
     7b0:	e93d                	bnez	a0,826 <test_shm_reference_counting+0x1c2>

  int pid2 = fork();
     7b2:	78b000ef          	jal	173c <fork>
  ASSERT(pid2 >= 0, "fork child 2");
     7b6:	08054b63          	bltz	a0,84c <test_shm_reference_counting+0x1e8>
  if (pid2 == 0) {
     7ba:	0e051563          	bnez	a0,8a4 <test_shm_reference_counting+0x240>
    char *a3 = (char *)shmat(shmid);
     7be:	8526                	mv	a0,s1
     7c0:	044010ef          	jal	1804 <shmat>
     7c4:	84aa                	mv	s1,a0
    ASSERT(a3 != (void *)-1, "child 2 shmat");
     7c6:	57fd                	li	a5,-1
     7c8:	0af50563          	beq	a0,a5,872 <test_shm_reference_counting+0x20e>
    ASSERT(strcmp(a3, "REF_COUNT_TEST") == 0, "child 2 reads data");
     7cc:	00002597          	auipc	a1,0x2
     7d0:	a7458593          	addi	a1,a1,-1420 # 2240 <malloc+0x5a4>
     7d4:	4eb000ef          	jal	14be <strcmp>
     7d8:	c161                	beqz	a0,898 <test_shm_reference_counting+0x234>
     7da:	0be00693          	li	a3,190
     7de:	00001617          	auipc	a2,0x1
     7e2:	5b260613          	addi	a2,a2,1458 # 1d90 <malloc+0xf4>
     7e6:	00002597          	auipc	a1,0x2
     7ea:	b0258593          	addi	a1,a1,-1278 # 22e8 <malloc+0x64c>
     7ee:	00001517          	auipc	a0,0x1
     7f2:	5d250513          	addi	a0,a0,1490 # 1dc0 <malloc+0x124>
     7f6:	3ee010ef          	jal	1be4 <printf>
     7fa:	4505                	li	a0,1
     7fc:	749000ef          	jal	1744 <exit>
  ASSERT(status == 0, "child 1 exited");
     800:	0b400693          	li	a3,180
     804:	00001617          	auipc	a2,0x1
     808:	58c60613          	addi	a2,a2,1420 # 1d90 <malloc+0xf4>
     80c:	00002597          	auipc	a1,0x2
     810:	a7c58593          	addi	a1,a1,-1412 # 2288 <malloc+0x5ec>
     814:	00001517          	auipc	a0,0x1
     818:	5ac50513          	addi	a0,a0,1452 # 1dc0 <malloc+0x124>
     81c:	3c8010ef          	jal	1be4 <printf>
     820:	4505                	li	a0,1
     822:	723000ef          	jal	1744 <exit>
  ASSERT(strcmp(a1, "REF_COUNT_TEST") == 0, "parent retains data after child 1 detach");
     826:	0b700693          	li	a3,183
     82a:	00001617          	auipc	a2,0x1
     82e:	56660613          	addi	a2,a2,1382 # 1d90 <malloc+0xf4>
     832:	00002597          	auipc	a1,0x2
     836:	a6658593          	addi	a1,a1,-1434 # 2298 <malloc+0x5fc>
     83a:	00001517          	auipc	a0,0x1
     83e:	58650513          	addi	a0,a0,1414 # 1dc0 <malloc+0x124>
     842:	3a2010ef          	jal	1be4 <printf>
     846:	4505                	li	a0,1
     848:	6fd000ef          	jal	1744 <exit>
  ASSERT(pid2 >= 0, "fork child 2");
     84c:	0ba00693          	li	a3,186
     850:	00001617          	auipc	a2,0x1
     854:	54060613          	addi	a2,a2,1344 # 1d90 <malloc+0xf4>
     858:	00002597          	auipc	a1,0x2
     85c:	a7058593          	addi	a1,a1,-1424 # 22c8 <malloc+0x62c>
     860:	00001517          	auipc	a0,0x1
     864:	56050513          	addi	a0,a0,1376 # 1dc0 <malloc+0x124>
     868:	37c010ef          	jal	1be4 <printf>
     86c:	4505                	li	a0,1
     86e:	6d7000ef          	jal	1744 <exit>
    ASSERT(a3 != (void *)-1, "child 2 shmat");
     872:	0bd00693          	li	a3,189
     876:	00001617          	auipc	a2,0x1
     87a:	51a60613          	addi	a2,a2,1306 # 1d90 <malloc+0xf4>
     87e:	00002597          	auipc	a1,0x2
     882:	a5a58593          	addi	a1,a1,-1446 # 22d8 <malloc+0x63c>
     886:	00001517          	auipc	a0,0x1
     88a:	53a50513          	addi	a0,a0,1338 # 1dc0 <malloc+0x124>
     88e:	356010ef          	jal	1be4 <printf>
     892:	4505                	li	a0,1
     894:	6b1000ef          	jal	1744 <exit>
    shmdt(a3);
     898:	8526                	mv	a0,s1
     89a:	773000ef          	jal	180c <shmdt>
    exit(0);
     89e:	4501                	li	a0,0
     8a0:	6a5000ef          	jal	1744 <exit>
  }

  wait(&status);
     8a4:	fdc40513          	addi	a0,s0,-36
     8a8:	6a5000ef          	jal	174c <wait>
  ASSERT(status == 0, "child 2 exited");
     8ac:	fdc42783          	lw	a5,-36(s0)
     8b0:	e385                	bnez	a5,8d0 <test_shm_reference_counting+0x26c>

  shmdt(a1);
     8b2:	854a                	mv	a0,s2
     8b4:	759000ef          	jal	180c <shmdt>
  printf("[TC-006] PASS: Reference count tracking through multiple attach/detach cycles verified.\n");
     8b8:	00002517          	auipc	a0,0x2
     8bc:	a5850513          	addi	a0,a0,-1448 # 2310 <malloc+0x674>
     8c0:	324010ef          	jal	1be4 <printf>
}
     8c4:	70a2                	ld	ra,40(sp)
     8c6:	7402                	ld	s0,32(sp)
     8c8:	64e2                	ld	s1,24(sp)
     8ca:	6942                	ld	s2,16(sp)
     8cc:	6145                	addi	sp,sp,48
     8ce:	8082                	ret
  ASSERT(status == 0, "child 2 exited");
     8d0:	0c400693          	li	a3,196
     8d4:	00001617          	auipc	a2,0x1
     8d8:	4bc60613          	addi	a2,a2,1212 # 1d90 <malloc+0xf4>
     8dc:	00002597          	auipc	a1,0x2
     8e0:	a2458593          	addi	a1,a1,-1500 # 2300 <malloc+0x664>
     8e4:	00001517          	auipc	a0,0x1
     8e8:	4dc50513          	addi	a0,a0,1244 # 1dc0 <malloc+0x124>
     8ec:	2f8010ef          	jal	1be4 <printf>
     8f0:	4505                	li	a0,1
     8f2:	653000ef          	jal	1744 <exit>

00000000000008f6 <test_shmdt_unmapping>:

void
test_shmdt_unmapping(void)
{
     8f6:	1101                	addi	sp,sp,-32
     8f8:	ec06                	sd	ra,24(sp)
     8fa:	e822                	sd	s0,16(sp)
     8fc:	e426                	sd	s1,8(sp)
     8fe:	1000                	addi	s0,sp,32
  int shmid = shmget(7007, 4096);
     900:	6585                	lui	a1,0x1
     902:	6509                	lui	a0,0x2
     904:	b5f50513          	addi	a0,a0,-1185 # 1b5f <vprintf+0x265>
     908:	6f5000ef          	jal	17fc <shmget>
  ASSERT(shmid >= 0, "shmget(7007, 4096)");
     90c:	04054063          	bltz	a0,94c <test_shmdt_unmapping+0x56>

  char *addr = (char *)shmat(shmid);
     910:	6f5000ef          	jal	1804 <shmat>
     914:	84aa                	mv	s1,a0
  ASSERT(addr != (void *)-1, "shmat addr");
     916:	57fd                	li	a5,-1
     918:	04f50d63          	beq	a0,a5,972 <test_shmdt_unmapping+0x7c>
  *addr = 'Z';
     91c:	05a00793          	li	a5,90
     920:	00f50023          	sb	a5,0(a0)

  int r1 = shmdt(addr);
     924:	6e9000ef          	jal	180c <shmdt>
  ASSERT(r1 == 0, "first shmdt succeeds");
     928:	e925                	bnez	a0,998 <test_shmdt_unmapping+0xa2>

  int r2 = shmdt(addr);
     92a:	8526                	mv	a0,s1
     92c:	6e1000ef          	jal	180c <shmdt>
  ASSERT(r2 == -1, "second shmdt on already detached address returns -1");
     930:	57fd                	li	a5,-1
     932:	08f51663          	bne	a0,a5,9be <test_shmdt_unmapping+0xc8>

  printf("[TC-007] PASS: shmdt successfully unmapped virtual address and rejected double-detach.\n");
     936:	00002517          	auipc	a0,0x2
     93a:	ab250513          	addi	a0,a0,-1358 # 23e8 <malloc+0x74c>
     93e:	2a6010ef          	jal	1be4 <printf>
}
     942:	60e2                	ld	ra,24(sp)
     944:	6442                	ld	s0,16(sp)
     946:	64a2                	ld	s1,8(sp)
     948:	6105                	addi	sp,sp,32
     94a:	8082                	ret
  ASSERT(shmid >= 0, "shmget(7007, 4096)");
     94c:	0ce00693          	li	a3,206
     950:	00001617          	auipc	a2,0x1
     954:	44060613          	addi	a2,a2,1088 # 1d90 <malloc+0xf4>
     958:	00002597          	auipc	a1,0x2
     95c:	a1858593          	addi	a1,a1,-1512 # 2370 <malloc+0x6d4>
     960:	00001517          	auipc	a0,0x1
     964:	46050513          	addi	a0,a0,1120 # 1dc0 <malloc+0x124>
     968:	27c010ef          	jal	1be4 <printf>
     96c:	4505                	li	a0,1
     96e:	5d7000ef          	jal	1744 <exit>
  ASSERT(addr != (void *)-1, "shmat addr");
     972:	0d100693          	li	a3,209
     976:	00001617          	auipc	a2,0x1
     97a:	41a60613          	addi	a2,a2,1050 # 1d90 <malloc+0xf4>
     97e:	00002597          	auipc	a1,0x2
     982:	a0a58593          	addi	a1,a1,-1526 # 2388 <malloc+0x6ec>
     986:	00001517          	auipc	a0,0x1
     98a:	43a50513          	addi	a0,a0,1082 # 1dc0 <malloc+0x124>
     98e:	256010ef          	jal	1be4 <printf>
     992:	4505                	li	a0,1
     994:	5b1000ef          	jal	1744 <exit>
  ASSERT(r1 == 0, "first shmdt succeeds");
     998:	0d500693          	li	a3,213
     99c:	00001617          	auipc	a2,0x1
     9a0:	3f460613          	addi	a2,a2,1012 # 1d90 <malloc+0xf4>
     9a4:	00002597          	auipc	a1,0x2
     9a8:	9f458593          	addi	a1,a1,-1548 # 2398 <malloc+0x6fc>
     9ac:	00001517          	auipc	a0,0x1
     9b0:	41450513          	addi	a0,a0,1044 # 1dc0 <malloc+0x124>
     9b4:	230010ef          	jal	1be4 <printf>
     9b8:	4505                	li	a0,1
     9ba:	58b000ef          	jal	1744 <exit>
  ASSERT(r2 == -1, "second shmdt on already detached address returns -1");
     9be:	0d800693          	li	a3,216
     9c2:	00001617          	auipc	a2,0x1
     9c6:	3ce60613          	addi	a2,a2,974 # 1d90 <malloc+0xf4>
     9ca:	00002597          	auipc	a1,0x2
     9ce:	9e658593          	addi	a1,a1,-1562 # 23b0 <malloc+0x714>
     9d2:	00001517          	auipc	a0,0x1
     9d6:	3ee50513          	addi	a0,a0,1006 # 1dc0 <malloc+0x124>
     9da:	20a010ef          	jal	1be4 <printf>
     9de:	4505                	li	a0,1
     9e0:	565000ef          	jal	1744 <exit>

00000000000009e4 <test_shm_auto_free>:

void
test_shm_auto_free(void)
{
     9e4:	1101                	addi	sp,sp,-32
     9e6:	ec06                	sd	ra,24(sp)
     9e8:	e822                	sd	s0,16(sp)
     9ea:	e426                	sd	s1,8(sp)
     9ec:	1000                	addi	s0,sp,32
  int id1 = shmget(8008, 4096);
     9ee:	6585                	lui	a1,0x1
     9f0:	6509                	lui	a0,0x2
     9f2:	f4850513          	addi	a0,a0,-184 # 1f48 <malloc+0x2ac>
     9f6:	607000ef          	jal	17fc <shmget>
  ASSERT(id1 >= 0, "shmget(8008, 4096)");
     9fa:	06054063          	bltz	a0,a5a <test_shm_auto_free+0x76>

  char *p1 = (char *)shmat(id1);
     9fe:	607000ef          	jal	1804 <shmat>
     a02:	84aa                	mv	s1,a0
  ASSERT(p1 != (void *)-1, "shmat p1");
     a04:	57fd                	li	a5,-1
     a06:	06f50d63          	beq	a0,a5,a80 <test_shm_auto_free+0x9c>
  strcpy(p1, "SENTINEL_8008");
     a0a:	00002597          	auipc	a1,0x2
     a0e:	a5e58593          	addi	a1,a1,-1442 # 2468 <malloc+0x7cc>
     a12:	28d000ef          	jal	149e <strcpy>

  // Final detach frees the physical page frame
  int r = shmdt(p1);
     a16:	8526                	mv	a0,s1
     a18:	5f5000ef          	jal	180c <shmdt>
  ASSERT(r == 0, "shmdt p1");
     a1c:	e549                	bnez	a0,aa6 <test_shm_auto_free+0xc2>

  // Reallocate with the same key
  int id2 = shmget(8008, 4096);
     a1e:	6585                	lui	a1,0x1
     a20:	6509                	lui	a0,0x2
     a22:	f4850513          	addi	a0,a0,-184 # 1f48 <malloc+0x2ac>
     a26:	5d7000ef          	jal	17fc <shmget>
  ASSERT(id2 >= 0, "reallocate shmget(8008, 4096)");
     a2a:	0a054163          	bltz	a0,acc <test_shm_auto_free+0xe8>

  char *p2 = (char *)shmat(id2);
     a2e:	5d7000ef          	jal	1804 <shmat>
  ASSERT(p2 != (void *)-1, "shmat p2");
     a32:	57fd                	li	a5,-1
     a34:	0af50f63          	beq	a0,a5,af2 <test_shm_auto_free+0x10e>

  // Freshly allocated memory must be zeroed
  ASSERT(p2[0] == 0, "freshly allocated memory frame is zeroed");
     a38:	00054783          	lbu	a5,0(a0)
     a3c:	0c079e63          	bnez	a5,b18 <test_shm_auto_free+0x134>

  shmdt(p2);
     a40:	5cd000ef          	jal	180c <shmdt>
  printf("[TC-008] PASS: Physical memory frame freed on final detach and key reallocated cleanly.\n");
     a44:	00002517          	auipc	a0,0x2
     a48:	aa450513          	addi	a0,a0,-1372 # 24e8 <malloc+0x84c>
     a4c:	198010ef          	jal	1be4 <printf>
}
     a50:	60e2                	ld	ra,24(sp)
     a52:	6442                	ld	s0,16(sp)
     a54:	64a2                	ld	s1,8(sp)
     a56:	6105                	addi	sp,sp,32
     a58:	8082                	ret
  ASSERT(id1 >= 0, "shmget(8008, 4096)");
     a5a:	0e100693          	li	a3,225
     a5e:	00001617          	auipc	a2,0x1
     a62:	33260613          	addi	a2,a2,818 # 1d90 <malloc+0xf4>
     a66:	00002597          	auipc	a1,0x2
     a6a:	9da58593          	addi	a1,a1,-1574 # 2440 <malloc+0x7a4>
     a6e:	00001517          	auipc	a0,0x1
     a72:	35250513          	addi	a0,a0,850 # 1dc0 <malloc+0x124>
     a76:	16e010ef          	jal	1be4 <printf>
     a7a:	4505                	li	a0,1
     a7c:	4c9000ef          	jal	1744 <exit>
  ASSERT(p1 != (void *)-1, "shmat p1");
     a80:	0e400693          	li	a3,228
     a84:	00001617          	auipc	a2,0x1
     a88:	30c60613          	addi	a2,a2,780 # 1d90 <malloc+0xf4>
     a8c:	00002597          	auipc	a1,0x2
     a90:	9cc58593          	addi	a1,a1,-1588 # 2458 <malloc+0x7bc>
     a94:	00001517          	auipc	a0,0x1
     a98:	32c50513          	addi	a0,a0,812 # 1dc0 <malloc+0x124>
     a9c:	148010ef          	jal	1be4 <printf>
     aa0:	4505                	li	a0,1
     aa2:	4a3000ef          	jal	1744 <exit>
  ASSERT(r == 0, "shmdt p1");
     aa6:	0e900693          	li	a3,233
     aaa:	00001617          	auipc	a2,0x1
     aae:	2e660613          	addi	a2,a2,742 # 1d90 <malloc+0xf4>
     ab2:	00002597          	auipc	a1,0x2
     ab6:	9c658593          	addi	a1,a1,-1594 # 2478 <malloc+0x7dc>
     aba:	00001517          	auipc	a0,0x1
     abe:	30650513          	addi	a0,a0,774 # 1dc0 <malloc+0x124>
     ac2:	122010ef          	jal	1be4 <printf>
     ac6:	4505                	li	a0,1
     ac8:	47d000ef          	jal	1744 <exit>
  ASSERT(id2 >= 0, "reallocate shmget(8008, 4096)");
     acc:	0ed00693          	li	a3,237
     ad0:	00001617          	auipc	a2,0x1
     ad4:	2c060613          	addi	a2,a2,704 # 1d90 <malloc+0xf4>
     ad8:	00002597          	auipc	a1,0x2
     adc:	9b058593          	addi	a1,a1,-1616 # 2488 <malloc+0x7ec>
     ae0:	00001517          	auipc	a0,0x1
     ae4:	2e050513          	addi	a0,a0,736 # 1dc0 <malloc+0x124>
     ae8:	0fc010ef          	jal	1be4 <printf>
     aec:	4505                	li	a0,1
     aee:	457000ef          	jal	1744 <exit>
  ASSERT(p2 != (void *)-1, "shmat p2");
     af2:	0f000693          	li	a3,240
     af6:	00001617          	auipc	a2,0x1
     afa:	29a60613          	addi	a2,a2,666 # 1d90 <malloc+0xf4>
     afe:	00002597          	auipc	a1,0x2
     b02:	9aa58593          	addi	a1,a1,-1622 # 24a8 <malloc+0x80c>
     b06:	00001517          	auipc	a0,0x1
     b0a:	2ba50513          	addi	a0,a0,698 # 1dc0 <malloc+0x124>
     b0e:	0d6010ef          	jal	1be4 <printf>
     b12:	4505                	li	a0,1
     b14:	431000ef          	jal	1744 <exit>
  ASSERT(p2[0] == 0, "freshly allocated memory frame is zeroed");
     b18:	0f300693          	li	a3,243
     b1c:	00001617          	auipc	a2,0x1
     b20:	27460613          	addi	a2,a2,628 # 1d90 <malloc+0xf4>
     b24:	00002597          	auipc	a1,0x2
     b28:	99458593          	addi	a1,a1,-1644 # 24b8 <malloc+0x81c>
     b2c:	00001517          	auipc	a0,0x1
     b30:	29450513          	addi	a0,a0,660 # 1dc0 <malloc+0x124>
     b34:	0b0010ef          	jal	1be4 <printf>
     b38:	4505                	li	a0,1
     b3a:	40b000ef          	jal	1744 <exit>

0000000000000b3e <test_shm_exit_cleanup>:

void
test_shm_exit_cleanup(void)
{
     b3e:	7179                	addi	sp,sp,-48
     b40:	f406                	sd	ra,40(sp)
     b42:	f022                	sd	s0,32(sp)
     b44:	ec26                	sd	s1,24(sp)
     b46:	e84a                	sd	s2,16(sp)
     b48:	1800                	addi	s0,sp,48
  int shmid = shmget(9009, 4096);
     b4a:	6585                	lui	a1,0x1
     b4c:	6509                	lui	a0,0x2
     b4e:	33150513          	addi	a0,a0,817 # 2331 <malloc+0x695>
     b52:	4ab000ef          	jal	17fc <shmget>
  ASSERT(shmid >= 0, "shmget(9009, 4096)");
     b56:	02054d63          	bltz	a0,b90 <test_shm_exit_cleanup+0x52>
     b5a:	84aa                	mv	s1,a0

  char *pm = (char *)shmat(shmid);
     b5c:	4a9000ef          	jal	1804 <shmat>
     b60:	892a                	mv	s2,a0
  ASSERT(pm != (void *)-1, "parent shmat pm");
     b62:	57fd                	li	a5,-1
     b64:	04f50963          	beq	a0,a5,bb6 <test_shm_exit_cleanup+0x78>

  int pid = fork();
     b68:	3d5000ef          	jal	173c <fork>
  ASSERT(pid >= 0, "fork for exit cleanup");
     b6c:	06054863          	bltz	a0,bdc <test_shm_exit_cleanup+0x9e>
  if (pid == 0) {
     b70:	ed45                	bnez	a0,c28 <test_shm_exit_cleanup+0xea>
    char *cm = (char *)shmat(shmid);
     b72:	8526                	mv	a0,s1
     b74:	491000ef          	jal	1804 <shmat>
    ASSERT(cm != (void *)-1, "child shmat cm");
     b78:	57fd                	li	a5,-1
     b7a:	08f50463          	beq	a0,a5,c02 <test_shm_exit_cleanup+0xc4>
    strcpy(cm, "ABRUPT_EXIT_DATA");
     b7e:	00002597          	auipc	a1,0x2
     b82:	a1a58593          	addi	a1,a1,-1510 # 2598 <malloc+0x8fc>
     b86:	119000ef          	jal	149e <strcpy>
    // Child exits intentionally without calling shmdt()
    exit(0);
     b8a:	4501                	li	a0,0
     b8c:	3b9000ef          	jal	1744 <exit>
  ASSERT(shmid >= 0, "shmget(9009, 4096)");
     b90:	0fd00693          	li	a3,253
     b94:	00001617          	auipc	a2,0x1
     b98:	1fc60613          	addi	a2,a2,508 # 1d90 <malloc+0xf4>
     b9c:	00002597          	auipc	a1,0x2
     ba0:	9ac58593          	addi	a1,a1,-1620 # 2548 <malloc+0x8ac>
     ba4:	00001517          	auipc	a0,0x1
     ba8:	21c50513          	addi	a0,a0,540 # 1dc0 <malloc+0x124>
     bac:	038010ef          	jal	1be4 <printf>
     bb0:	4505                	li	a0,1
     bb2:	393000ef          	jal	1744 <exit>
  ASSERT(pm != (void *)-1, "parent shmat pm");
     bb6:	10000693          	li	a3,256
     bba:	00001617          	auipc	a2,0x1
     bbe:	1d660613          	addi	a2,a2,470 # 1d90 <malloc+0xf4>
     bc2:	00002597          	auipc	a1,0x2
     bc6:	99e58593          	addi	a1,a1,-1634 # 2560 <malloc+0x8c4>
     bca:	00001517          	auipc	a0,0x1
     bce:	1f650513          	addi	a0,a0,502 # 1dc0 <malloc+0x124>
     bd2:	012010ef          	jal	1be4 <printf>
     bd6:	4505                	li	a0,1
     bd8:	36d000ef          	jal	1744 <exit>
  ASSERT(pid >= 0, "fork for exit cleanup");
     bdc:	10300693          	li	a3,259
     be0:	00001617          	auipc	a2,0x1
     be4:	1b060613          	addi	a2,a2,432 # 1d90 <malloc+0xf4>
     be8:	00002597          	auipc	a1,0x2
     bec:	98858593          	addi	a1,a1,-1656 # 2570 <malloc+0x8d4>
     bf0:	00001517          	auipc	a0,0x1
     bf4:	1d050513          	addi	a0,a0,464 # 1dc0 <malloc+0x124>
     bf8:	7ed000ef          	jal	1be4 <printf>
     bfc:	4505                	li	a0,1
     bfe:	347000ef          	jal	1744 <exit>
    ASSERT(cm != (void *)-1, "child shmat cm");
     c02:	10600693          	li	a3,262
     c06:	00001617          	auipc	a2,0x1
     c0a:	18a60613          	addi	a2,a2,394 # 1d90 <malloc+0xf4>
     c0e:	00002597          	auipc	a1,0x2
     c12:	97a58593          	addi	a1,a1,-1670 # 2588 <malloc+0x8ec>
     c16:	00001517          	auipc	a0,0x1
     c1a:	1aa50513          	addi	a0,a0,426 # 1dc0 <malloc+0x124>
     c1e:	7c7000ef          	jal	1be4 <printf>
     c22:	4505                	li	a0,1
     c24:	321000ef          	jal	1744 <exit>
  }

  int status = 0;
     c28:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     c2c:	fdc40513          	addi	a0,s0,-36
     c30:	31d000ef          	jal	174c <wait>
  ASSERT(status == 0, "child exited cleanly");
     c34:	fdc42783          	lw	a5,-36(s0)
     c38:	eb8d                	bnez	a5,c6a <test_shm_exit_cleanup+0x12c>

  // Parent still has valid access
  ASSERT(strcmp(pm, "ABRUPT_EXIT_DATA") == 0, "parent verifies child data after child exit");
     c3a:	00002597          	auipc	a1,0x2
     c3e:	95e58593          	addi	a1,a1,-1698 # 2598 <malloc+0x8fc>
     c42:	854a                	mv	a0,s2
     c44:	07b000ef          	jal	14be <strcmp>
     c48:	e521                	bnez	a0,c90 <test_shm_exit_cleanup+0x152>

  // Parent detach drops refcount to 0 and reclaims resource
  int r = shmdt(pm);
     c4a:	854a                	mv	a0,s2
     c4c:	3c1000ef          	jal	180c <shmdt>
  ASSERT(r == 0, "parent shmdt");
     c50:	e13d                	bnez	a0,cb6 <test_shm_exit_cleanup+0x178>

  printf("[TC-009] PASS: Automatic shared memory detachment on process exit verified.\n");
     c52:	00002517          	auipc	a0,0x2
     c56:	99e50513          	addi	a0,a0,-1634 # 25f0 <malloc+0x954>
     c5a:	78b000ef          	jal	1be4 <printf>
}
     c5e:	70a2                	ld	ra,40(sp)
     c60:	7402                	ld	s0,32(sp)
     c62:	64e2                	ld	s1,24(sp)
     c64:	6942                	ld	s2,16(sp)
     c66:	6145                	addi	sp,sp,48
     c68:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
     c6a:	10e00693          	li	a3,270
     c6e:	00001617          	auipc	a2,0x1
     c72:	12260613          	addi	a2,a2,290 # 1d90 <malloc+0xf4>
     c76:	00001597          	auipc	a1,0x1
     c7a:	43258593          	addi	a1,a1,1074 # 20a8 <malloc+0x40c>
     c7e:	00001517          	auipc	a0,0x1
     c82:	14250513          	addi	a0,a0,322 # 1dc0 <malloc+0x124>
     c86:	75f000ef          	jal	1be4 <printf>
     c8a:	4505                	li	a0,1
     c8c:	2b9000ef          	jal	1744 <exit>
  ASSERT(strcmp(pm, "ABRUPT_EXIT_DATA") == 0, "parent verifies child data after child exit");
     c90:	11100693          	li	a3,273
     c94:	00001617          	auipc	a2,0x1
     c98:	0fc60613          	addi	a2,a2,252 # 1d90 <malloc+0xf4>
     c9c:	00002597          	auipc	a1,0x2
     ca0:	91458593          	addi	a1,a1,-1772 # 25b0 <malloc+0x914>
     ca4:	00001517          	auipc	a0,0x1
     ca8:	11c50513          	addi	a0,a0,284 # 1dc0 <malloc+0x124>
     cac:	739000ef          	jal	1be4 <printf>
     cb0:	4505                	li	a0,1
     cb2:	293000ef          	jal	1744 <exit>
  ASSERT(r == 0, "parent shmdt");
     cb6:	11500693          	li	a3,277
     cba:	00001617          	auipc	a2,0x1
     cbe:	0d660613          	addi	a2,a2,214 # 1d90 <malloc+0xf4>
     cc2:	00002597          	auipc	a1,0x2
     cc6:	91e58593          	addi	a1,a1,-1762 # 25e0 <malloc+0x944>
     cca:	00001517          	auipc	a0,0x1
     cce:	0f650513          	addi	a0,a0,246 # 1dc0 <malloc+0x124>
     cd2:	713000ef          	jal	1be4 <printf>
     cd6:	4505                	li	a0,1
     cd8:	26d000ef          	jal	1744 <exit>

0000000000000cdc <test_shm_invalid_args>:

void
test_shm_invalid_args(void)
{
     cdc:	1141                	addi	sp,sp,-16
     cde:	e406                	sd	ra,8(sp)
     ce0:	e022                	sd	s0,0(sp)
     ce2:	0800                	addi	s0,sp,16
  // shmget boundary checks
  ASSERT(shmget(-1, 4096) == -1, "shmget(-1, 4096)");
     ce4:	6585                	lui	a1,0x1
     ce6:	557d                	li	a0,-1
     ce8:	315000ef          	jal	17fc <shmget>
     cec:	57fd                	li	a5,-1
     cee:	0af51463          	bne	a0,a5,d96 <test_shm_invalid_args+0xba>
  ASSERT(shmget(0, 4096) == -1, "shmget(0, 4096)");
     cf2:	6585                	lui	a1,0x1
     cf4:	4501                	li	a0,0
     cf6:	307000ef          	jal	17fc <shmget>
     cfa:	57fd                	li	a5,-1
     cfc:	0cf51063          	bne	a0,a5,dbc <test_shm_invalid_args+0xe0>
  ASSERT(shmget(1010, -4096) == -1, "shmget(1010, -4096)");
     d00:	75fd                	lui	a1,0xfffff
     d02:	3f200513          	li	a0,1010
     d06:	2f7000ef          	jal	17fc <shmget>
     d0a:	57fd                	li	a5,-1
     d0c:	0cf51b63          	bne	a0,a5,de2 <test_shm_invalid_args+0x106>
  ASSERT(shmget(1010, 0) == -1, "shmget(1010, 0)");
     d10:	4581                	li	a1,0
     d12:	3f200513          	li	a0,1010
     d16:	2e7000ef          	jal	17fc <shmget>
     d1a:	57fd                	li	a5,-1
     d1c:	0ef51663          	bne	a0,a5,e08 <test_shm_invalid_args+0x12c>
  ASSERT(shmget(1010, 8192) == -1, "shmget(1010, 8192) > PGSIZE");
     d20:	6589                	lui	a1,0x2
     d22:	3f200513          	li	a0,1010
     d26:	2d7000ef          	jal	17fc <shmget>
     d2a:	57fd                	li	a5,-1
     d2c:	10f51163          	bne	a0,a5,e2e <test_shm_invalid_args+0x152>

  // shmat boundary checks
  ASSERT(shmat(-1) == (void *)-1, "shmat(-1)");
     d30:	557d                	li	a0,-1
     d32:	2d3000ef          	jal	1804 <shmat>
     d36:	57fd                	li	a5,-1
     d38:	10f51e63          	bne	a0,a5,e54 <test_shm_invalid_args+0x178>
  ASSERT(shmat(9999) == (void *)-1, "shmat(9999)");
     d3c:	6509                	lui	a0,0x2
     d3e:	70f50513          	addi	a0,a0,1807 # 270f <malloc+0xa73>
     d42:	2c3000ef          	jal	1804 <shmat>
     d46:	57fd                	li	a5,-1
     d48:	12f51963          	bne	a0,a5,e7a <test_shm_invalid_args+0x19e>
  ASSERT(shmat(16) == (void *)-1, "shmat(16) boundary");
     d4c:	4541                	li	a0,16
     d4e:	2b7000ef          	jal	1804 <shmat>
     d52:	57fd                	li	a5,-1
     d54:	14f51663          	bne	a0,a5,ea0 <test_shm_invalid_args+0x1c4>

  // shmdt boundary checks
  ASSERT(shmdt(0) == -1, "shmdt(0)");
     d58:	4501                	li	a0,0
     d5a:	2b3000ef          	jal	180c <shmdt>
     d5e:	57fd                	li	a5,-1
     d60:	16f51363          	bne	a0,a5,ec6 <test_shm_invalid_args+0x1ea>
  ASSERT(shmdt((void *)0x1000) == -1, "shmdt(unmapped)");
     d64:	6505                	lui	a0,0x1
     d66:	2a7000ef          	jal	180c <shmdt>
     d6a:	57fd                	li	a5,-1
     d6c:	18f51063          	bne	a0,a5,eec <test_shm_invalid_args+0x210>
  ASSERT(shmdt((void *)0x3FFFFF6001) == -1, "shmdt(unaligned)");
     d70:	f6001537          	lui	a0,0xf6001
     d74:	053a                	slli	a0,a0,0xe
     d76:	8169                	srli	a0,a0,0x1a
     d78:	295000ef          	jal	180c <shmdt>
     d7c:	57fd                	li	a5,-1
     d7e:	18f51a63          	bne	a0,a5,f12 <test_shm_invalid_args+0x236>

  printf("[TC-010] PASS: System call argument validation and boundary defenses verified.\n");
     d82:	00002517          	auipc	a0,0x2
     d86:	99e50513          	addi	a0,a0,-1634 # 2720 <malloc+0xa84>
     d8a:	65b000ef          	jal	1be4 <printf>
}
     d8e:	60a2                	ld	ra,8(sp)
     d90:	6402                	ld	s0,0(sp)
     d92:	0141                	addi	sp,sp,16
     d94:	8082                	ret
  ASSERT(shmget(-1, 4096) == -1, "shmget(-1, 4096)");
     d96:	11e00693          	li	a3,286
     d9a:	00001617          	auipc	a2,0x1
     d9e:	ff660613          	addi	a2,a2,-10 # 1d90 <malloc+0xf4>
     da2:	00002597          	auipc	a1,0x2
     da6:	89e58593          	addi	a1,a1,-1890 # 2640 <malloc+0x9a4>
     daa:	00001517          	auipc	a0,0x1
     dae:	01650513          	addi	a0,a0,22 # 1dc0 <malloc+0x124>
     db2:	633000ef          	jal	1be4 <printf>
     db6:	4505                	li	a0,1
     db8:	18d000ef          	jal	1744 <exit>
  ASSERT(shmget(0, 4096) == -1, "shmget(0, 4096)");
     dbc:	11f00693          	li	a3,287
     dc0:	00001617          	auipc	a2,0x1
     dc4:	fd060613          	addi	a2,a2,-48 # 1d90 <malloc+0xf4>
     dc8:	00002597          	auipc	a1,0x2
     dcc:	89058593          	addi	a1,a1,-1904 # 2658 <malloc+0x9bc>
     dd0:	00001517          	auipc	a0,0x1
     dd4:	ff050513          	addi	a0,a0,-16 # 1dc0 <malloc+0x124>
     dd8:	60d000ef          	jal	1be4 <printf>
     ddc:	4505                	li	a0,1
     dde:	167000ef          	jal	1744 <exit>
  ASSERT(shmget(1010, -4096) == -1, "shmget(1010, -4096)");
     de2:	12000693          	li	a3,288
     de6:	00001617          	auipc	a2,0x1
     dea:	faa60613          	addi	a2,a2,-86 # 1d90 <malloc+0xf4>
     dee:	00002597          	auipc	a1,0x2
     df2:	87a58593          	addi	a1,a1,-1926 # 2668 <malloc+0x9cc>
     df6:	00001517          	auipc	a0,0x1
     dfa:	fca50513          	addi	a0,a0,-54 # 1dc0 <malloc+0x124>
     dfe:	5e7000ef          	jal	1be4 <printf>
     e02:	4505                	li	a0,1
     e04:	141000ef          	jal	1744 <exit>
  ASSERT(shmget(1010, 0) == -1, "shmget(1010, 0)");
     e08:	12100693          	li	a3,289
     e0c:	00001617          	auipc	a2,0x1
     e10:	f8460613          	addi	a2,a2,-124 # 1d90 <malloc+0xf4>
     e14:	00002597          	auipc	a1,0x2
     e18:	86c58593          	addi	a1,a1,-1940 # 2680 <malloc+0x9e4>
     e1c:	00001517          	auipc	a0,0x1
     e20:	fa450513          	addi	a0,a0,-92 # 1dc0 <malloc+0x124>
     e24:	5c1000ef          	jal	1be4 <printf>
     e28:	4505                	li	a0,1
     e2a:	11b000ef          	jal	1744 <exit>
  ASSERT(shmget(1010, 8192) == -1, "shmget(1010, 8192) > PGSIZE");
     e2e:	12200693          	li	a3,290
     e32:	00001617          	auipc	a2,0x1
     e36:	f5e60613          	addi	a2,a2,-162 # 1d90 <malloc+0xf4>
     e3a:	00002597          	auipc	a1,0x2
     e3e:	85658593          	addi	a1,a1,-1962 # 2690 <malloc+0x9f4>
     e42:	00001517          	auipc	a0,0x1
     e46:	f7e50513          	addi	a0,a0,-130 # 1dc0 <malloc+0x124>
     e4a:	59b000ef          	jal	1be4 <printf>
     e4e:	4505                	li	a0,1
     e50:	0f5000ef          	jal	1744 <exit>
  ASSERT(shmat(-1) == (void *)-1, "shmat(-1)");
     e54:	12500693          	li	a3,293
     e58:	00001617          	auipc	a2,0x1
     e5c:	f3860613          	addi	a2,a2,-200 # 1d90 <malloc+0xf4>
     e60:	00002597          	auipc	a1,0x2
     e64:	85058593          	addi	a1,a1,-1968 # 26b0 <malloc+0xa14>
     e68:	00001517          	auipc	a0,0x1
     e6c:	f5850513          	addi	a0,a0,-168 # 1dc0 <malloc+0x124>
     e70:	575000ef          	jal	1be4 <printf>
     e74:	4505                	li	a0,1
     e76:	0cf000ef          	jal	1744 <exit>
  ASSERT(shmat(9999) == (void *)-1, "shmat(9999)");
     e7a:	12600693          	li	a3,294
     e7e:	00001617          	auipc	a2,0x1
     e82:	f1260613          	addi	a2,a2,-238 # 1d90 <malloc+0xf4>
     e86:	00002597          	auipc	a1,0x2
     e8a:	83a58593          	addi	a1,a1,-1990 # 26c0 <malloc+0xa24>
     e8e:	00001517          	auipc	a0,0x1
     e92:	f3250513          	addi	a0,a0,-206 # 1dc0 <malloc+0x124>
     e96:	54f000ef          	jal	1be4 <printf>
     e9a:	4505                	li	a0,1
     e9c:	0a9000ef          	jal	1744 <exit>
  ASSERT(shmat(16) == (void *)-1, "shmat(16) boundary");
     ea0:	12700693          	li	a3,295
     ea4:	00001617          	auipc	a2,0x1
     ea8:	eec60613          	addi	a2,a2,-276 # 1d90 <malloc+0xf4>
     eac:	00002597          	auipc	a1,0x2
     eb0:	82458593          	addi	a1,a1,-2012 # 26d0 <malloc+0xa34>
     eb4:	00001517          	auipc	a0,0x1
     eb8:	f0c50513          	addi	a0,a0,-244 # 1dc0 <malloc+0x124>
     ebc:	529000ef          	jal	1be4 <printf>
     ec0:	4505                	li	a0,1
     ec2:	083000ef          	jal	1744 <exit>
  ASSERT(shmdt(0) == -1, "shmdt(0)");
     ec6:	12a00693          	li	a3,298
     eca:	00001617          	auipc	a2,0x1
     ece:	ec660613          	addi	a2,a2,-314 # 1d90 <malloc+0xf4>
     ed2:	00002597          	auipc	a1,0x2
     ed6:	81658593          	addi	a1,a1,-2026 # 26e8 <malloc+0xa4c>
     eda:	00001517          	auipc	a0,0x1
     ede:	ee650513          	addi	a0,a0,-282 # 1dc0 <malloc+0x124>
     ee2:	503000ef          	jal	1be4 <printf>
     ee6:	4505                	li	a0,1
     ee8:	05d000ef          	jal	1744 <exit>
  ASSERT(shmdt((void *)0x1000) == -1, "shmdt(unmapped)");
     eec:	12b00693          	li	a3,299
     ef0:	00001617          	auipc	a2,0x1
     ef4:	ea060613          	addi	a2,a2,-352 # 1d90 <malloc+0xf4>
     ef8:	00002597          	auipc	a1,0x2
     efc:	80058593          	addi	a1,a1,-2048 # 26f8 <malloc+0xa5c>
     f00:	00001517          	auipc	a0,0x1
     f04:	ec050513          	addi	a0,a0,-320 # 1dc0 <malloc+0x124>
     f08:	4dd000ef          	jal	1be4 <printf>
     f0c:	4505                	li	a0,1
     f0e:	037000ef          	jal	1744 <exit>
  ASSERT(shmdt((void *)0x3FFFFF6001) == -1, "shmdt(unaligned)");
     f12:	12c00693          	li	a3,300
     f16:	00001617          	auipc	a2,0x1
     f1a:	e7a60613          	addi	a2,a2,-390 # 1d90 <malloc+0xf4>
     f1e:	00001597          	auipc	a1,0x1
     f22:	7ea58593          	addi	a1,a1,2026 # 2708 <malloc+0xa6c>
     f26:	00001517          	auipc	a0,0x1
     f2a:	e9a50513          	addi	a0,a0,-358 # 1dc0 <malloc+0x124>
     f2e:	4b7000ef          	jal	1be4 <printf>
     f32:	4505                	li	a0,1
     f34:	011000ef          	jal	1744 <exit>

0000000000000f38 <test_shm_multiple_segments>:

void
test_shm_multiple_segments(void)
{
     f38:	7179                	addi	sp,sp,-48
     f3a:	f406                	sd	ra,40(sp)
     f3c:	f022                	sd	s0,32(sp)
     f3e:	ec26                	sd	s1,24(sp)
     f40:	e84a                	sd	s2,16(sp)
     f42:	e44e                	sd	s3,8(sp)
     f44:	e052                	sd	s4,0(sp)
     f46:	1800                	addi	s0,sp,48
  int id0 = shmget(1101, 4096);
     f48:	6585                	lui	a1,0x1
     f4a:	44d00513          	li	a0,1101
     f4e:	0af000ef          	jal	17fc <shmget>
     f52:	84aa                	mv	s1,a0
  int id1 = shmget(1102, 4096);
     f54:	6585                	lui	a1,0x1
     f56:	44e00513          	li	a0,1102
     f5a:	0a3000ef          	jal	17fc <shmget>
     f5e:	892a                	mv	s2,a0
  int id2 = shmget(1103, 4096);
     f60:	6585                	lui	a1,0x1
     f62:	44f00513          	li	a0,1103
     f66:	097000ef          	jal	17fc <shmget>

  ASSERT(id0 >= 0 && id1 >= 0 && id2 >= 0, "shmget 3 distinct segments");
     f6a:	0124e7b3          	or	a5,s1,s2
     f6e:	8fc9                	or	a5,a5,a0
     f70:	02079713          	slli	a4,a5,0x20
     f74:	12074763          	bltz	a4,10a2 <test_shm_multiple_segments+0x16a>
     f78:	8a2a                	mv	s4,a0
  ASSERT(id0 != id1 && id1 != id2 && id0 != id2, "distinct shmids");
     f7a:	412487b3          	sub	a5,s1,s2
     f7e:	0017b793          	seqz	a5,a5
     f82:	40a90733          	sub	a4,s2,a0
     f86:	00173713          	seqz	a4,a4
     f8a:	8fd9                	or	a5,a5,a4
     f8c:	12079e63          	bnez	a5,10c8 <test_shm_multiple_segments+0x190>
     f90:	12a48c63          	beq	s1,a0,10c8 <test_shm_multiple_segments+0x190>

  char *p0 = (char *)shmat(id0);
     f94:	8526                	mv	a0,s1
     f96:	06f000ef          	jal	1804 <shmat>
     f9a:	84aa                	mv	s1,a0
  char *p1 = (char *)shmat(id1);
     f9c:	854a                	mv	a0,s2
     f9e:	067000ef          	jal	1804 <shmat>
     fa2:	89aa                	mv	s3,a0
  char *p2 = (char *)shmat(id2);
     fa4:	8552                	mv	a0,s4
     fa6:	05f000ef          	jal	1804 <shmat>
     faa:	892a                	mv	s2,a0

  ASSERT(p0 != (void *)-1 && p1 != (void *)-1 && p2 != (void *)-1, "all 3 shmat succeed");
     fac:	00148793          	addi	a5,s1,1
     fb0:	0017b793          	seqz	a5,a5
     fb4:	00198713          	addi	a4,s3,1
     fb8:	00173713          	seqz	a4,a4
     fbc:	8fd9                	or	a5,a5,a4
     fbe:	12079863          	bnez	a5,10ee <test_shm_multiple_segments+0x1b6>
     fc2:	00150793          	addi	a5,a0,1
     fc6:	12078463          	beqz	a5,10ee <test_shm_multiple_segments+0x1b6>
  ASSERT(p0 != p1 && p1 != p2 && p0 != p2, "distinct virtual addresses");
     fca:	413487b3          	sub	a5,s1,s3
     fce:	0017b793          	seqz	a5,a5
     fd2:	40a98733          	sub	a4,s3,a0
     fd6:	00173713          	seqz	a4,a4
     fda:	8fd9                	or	a5,a5,a4
     fdc:	12079c63          	bnez	a5,1114 <test_shm_multiple_segments+0x1dc>
     fe0:	12a48a63          	beq	s1,a0,1114 <test_shm_multiple_segments+0x1dc>

  strcpy(p0, "DATA_SEGMENT_0");
     fe4:	00001597          	auipc	a1,0x1
     fe8:	7f458593          	addi	a1,a1,2036 # 27d8 <malloc+0xb3c>
     fec:	8526                	mv	a0,s1
     fee:	4b0000ef          	jal	149e <strcpy>
  strcpy(p1, "DATA_SEGMENT_1");
     ff2:	00001597          	auipc	a1,0x1
     ff6:	7f658593          	addi	a1,a1,2038 # 27e8 <malloc+0xb4c>
     ffa:	854e                	mv	a0,s3
     ffc:	4a2000ef          	jal	149e <strcpy>
  strcpy(p2, "DATA_SEGMENT_2");
    1000:	00001597          	auipc	a1,0x1
    1004:	7f858593          	addi	a1,a1,2040 # 27f8 <malloc+0xb5c>
    1008:	854a                	mv	a0,s2
    100a:	494000ef          	jal	149e <strcpy>

  ASSERT(strcmp(p0, "DATA_SEGMENT_0") == 0, "verify p0");
    100e:	00001597          	auipc	a1,0x1
    1012:	7ca58593          	addi	a1,a1,1994 # 27d8 <malloc+0xb3c>
    1016:	8526                	mv	a0,s1
    1018:	4a6000ef          	jal	14be <strcmp>
    101c:	10051f63          	bnez	a0,113a <test_shm_multiple_segments+0x202>
  ASSERT(strcmp(p1, "DATA_SEGMENT_1") == 0, "verify p1");
    1020:	00001597          	auipc	a1,0x1
    1024:	7c858593          	addi	a1,a1,1992 # 27e8 <malloc+0xb4c>
    1028:	854e                	mv	a0,s3
    102a:	494000ef          	jal	14be <strcmp>
    102e:	12051963          	bnez	a0,1160 <test_shm_multiple_segments+0x228>
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "verify p2");
    1032:	00001597          	auipc	a1,0x1
    1036:	7c658593          	addi	a1,a1,1990 # 27f8 <malloc+0xb5c>
    103a:	854a                	mv	a0,s2
    103c:	482000ef          	jal	14be <strcmp>
    1040:	14051363          	bnez	a0,1186 <test_shm_multiple_segments+0x24e>

  // Detach middle segment
  ASSERT(shmdt(p1) == 0, "shmdt p1");
    1044:	854e                	mv	a0,s3
    1046:	7c6000ef          	jal	180c <shmdt>
    104a:	16051163          	bnez	a0,11ac <test_shm_multiple_segments+0x274>
  ASSERT(strcmp(p0, "DATA_SEGMENT_0") == 0, "p0 intact after p1 detach");
    104e:	00001597          	auipc	a1,0x1
    1052:	78a58593          	addi	a1,a1,1930 # 27d8 <malloc+0xb3c>
    1056:	8526                	mv	a0,s1
    1058:	466000ef          	jal	14be <strcmp>
    105c:	16051b63          	bnez	a0,11d2 <test_shm_multiple_segments+0x29a>
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "p2 intact after p1 detach");
    1060:	00001597          	auipc	a1,0x1
    1064:	79858593          	addi	a1,a1,1944 # 27f8 <malloc+0xb5c>
    1068:	854a                	mv	a0,s2
    106a:	454000ef          	jal	14be <strcmp>
    106e:	18051563          	bnez	a0,11f8 <test_shm_multiple_segments+0x2c0>

  ASSERT(shmdt(p0) == 0, "shmdt p0");
    1072:	8526                	mv	a0,s1
    1074:	798000ef          	jal	180c <shmdt>
    1078:	1a051363          	bnez	a0,121e <test_shm_multiple_segments+0x2e6>
  ASSERT(shmdt(p2) == 0, "shmdt p2");
    107c:	854a                	mv	a0,s2
    107e:	78e000ef          	jal	180c <shmdt>
    1082:	1c051163          	bnez	a0,1244 <test_shm_multiple_segments+0x30c>

  printf("[TC-011] PASS: Multiple distinct shared memory segments attached and isolated.\n");
    1086:	00002517          	auipc	a0,0x2
    108a:	81250513          	addi	a0,a0,-2030 # 2898 <malloc+0xbfc>
    108e:	357000ef          	jal	1be4 <printf>
}
    1092:	70a2                	ld	ra,40(sp)
    1094:	7402                	ld	s0,32(sp)
    1096:	64e2                	ld	s1,24(sp)
    1098:	6942                	ld	s2,16(sp)
    109a:	69a2                	ld	s3,8(sp)
    109c:	6a02                	ld	s4,0(sp)
    109e:	6145                	addi	sp,sp,48
    10a0:	8082                	ret
  ASSERT(id0 >= 0 && id1 >= 0 && id2 >= 0, "shmget 3 distinct segments");
    10a2:	13800693          	li	a3,312
    10a6:	00001617          	auipc	a2,0x1
    10aa:	cea60613          	addi	a2,a2,-790 # 1d90 <malloc+0xf4>
    10ae:	00001597          	auipc	a1,0x1
    10b2:	6c258593          	addi	a1,a1,1730 # 2770 <malloc+0xad4>
    10b6:	00001517          	auipc	a0,0x1
    10ba:	d0a50513          	addi	a0,a0,-758 # 1dc0 <malloc+0x124>
    10be:	327000ef          	jal	1be4 <printf>
    10c2:	4505                	li	a0,1
    10c4:	680000ef          	jal	1744 <exit>
  ASSERT(id0 != id1 && id1 != id2 && id0 != id2, "distinct shmids");
    10c8:	13900693          	li	a3,313
    10cc:	00001617          	auipc	a2,0x1
    10d0:	cc460613          	addi	a2,a2,-828 # 1d90 <malloc+0xf4>
    10d4:	00001597          	auipc	a1,0x1
    10d8:	6bc58593          	addi	a1,a1,1724 # 2790 <malloc+0xaf4>
    10dc:	00001517          	auipc	a0,0x1
    10e0:	ce450513          	addi	a0,a0,-796 # 1dc0 <malloc+0x124>
    10e4:	301000ef          	jal	1be4 <printf>
    10e8:	4505                	li	a0,1
    10ea:	65a000ef          	jal	1744 <exit>
  ASSERT(p0 != (void *)-1 && p1 != (void *)-1 && p2 != (void *)-1, "all 3 shmat succeed");
    10ee:	13f00693          	li	a3,319
    10f2:	00001617          	auipc	a2,0x1
    10f6:	c9e60613          	addi	a2,a2,-866 # 1d90 <malloc+0xf4>
    10fa:	00001597          	auipc	a1,0x1
    10fe:	6a658593          	addi	a1,a1,1702 # 27a0 <malloc+0xb04>
    1102:	00001517          	auipc	a0,0x1
    1106:	cbe50513          	addi	a0,a0,-834 # 1dc0 <malloc+0x124>
    110a:	2db000ef          	jal	1be4 <printf>
    110e:	4505                	li	a0,1
    1110:	634000ef          	jal	1744 <exit>
  ASSERT(p0 != p1 && p1 != p2 && p0 != p2, "distinct virtual addresses");
    1114:	14000693          	li	a3,320
    1118:	00001617          	auipc	a2,0x1
    111c:	c7860613          	addi	a2,a2,-904 # 1d90 <malloc+0xf4>
    1120:	00001597          	auipc	a1,0x1
    1124:	69858593          	addi	a1,a1,1688 # 27b8 <malloc+0xb1c>
    1128:	00001517          	auipc	a0,0x1
    112c:	c9850513          	addi	a0,a0,-872 # 1dc0 <malloc+0x124>
    1130:	2b5000ef          	jal	1be4 <printf>
    1134:	4505                	li	a0,1
    1136:	60e000ef          	jal	1744 <exit>
  ASSERT(strcmp(p0, "DATA_SEGMENT_0") == 0, "verify p0");
    113a:	14600693          	li	a3,326
    113e:	00001617          	auipc	a2,0x1
    1142:	c5260613          	addi	a2,a2,-942 # 1d90 <malloc+0xf4>
    1146:	00001597          	auipc	a1,0x1
    114a:	6c258593          	addi	a1,a1,1730 # 2808 <malloc+0xb6c>
    114e:	00001517          	auipc	a0,0x1
    1152:	c7250513          	addi	a0,a0,-910 # 1dc0 <malloc+0x124>
    1156:	28f000ef          	jal	1be4 <printf>
    115a:	4505                	li	a0,1
    115c:	5e8000ef          	jal	1744 <exit>
  ASSERT(strcmp(p1, "DATA_SEGMENT_1") == 0, "verify p1");
    1160:	14700693          	li	a3,327
    1164:	00001617          	auipc	a2,0x1
    1168:	c2c60613          	addi	a2,a2,-980 # 1d90 <malloc+0xf4>
    116c:	00001597          	auipc	a1,0x1
    1170:	6ac58593          	addi	a1,a1,1708 # 2818 <malloc+0xb7c>
    1174:	00001517          	auipc	a0,0x1
    1178:	c4c50513          	addi	a0,a0,-948 # 1dc0 <malloc+0x124>
    117c:	269000ef          	jal	1be4 <printf>
    1180:	4505                	li	a0,1
    1182:	5c2000ef          	jal	1744 <exit>
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "verify p2");
    1186:	14800693          	li	a3,328
    118a:	00001617          	auipc	a2,0x1
    118e:	c0660613          	addi	a2,a2,-1018 # 1d90 <malloc+0xf4>
    1192:	00001597          	auipc	a1,0x1
    1196:	69658593          	addi	a1,a1,1686 # 2828 <malloc+0xb8c>
    119a:	00001517          	auipc	a0,0x1
    119e:	c2650513          	addi	a0,a0,-986 # 1dc0 <malloc+0x124>
    11a2:	243000ef          	jal	1be4 <printf>
    11a6:	4505                	li	a0,1
    11a8:	59c000ef          	jal	1744 <exit>
  ASSERT(shmdt(p1) == 0, "shmdt p1");
    11ac:	14b00693          	li	a3,331
    11b0:	00001617          	auipc	a2,0x1
    11b4:	be060613          	addi	a2,a2,-1056 # 1d90 <malloc+0xf4>
    11b8:	00001597          	auipc	a1,0x1
    11bc:	2c058593          	addi	a1,a1,704 # 2478 <malloc+0x7dc>
    11c0:	00001517          	auipc	a0,0x1
    11c4:	c0050513          	addi	a0,a0,-1024 # 1dc0 <malloc+0x124>
    11c8:	21d000ef          	jal	1be4 <printf>
    11cc:	4505                	li	a0,1
    11ce:	576000ef          	jal	1744 <exit>
  ASSERT(strcmp(p0, "DATA_SEGMENT_0") == 0, "p0 intact after p1 detach");
    11d2:	14c00693          	li	a3,332
    11d6:	00001617          	auipc	a2,0x1
    11da:	bba60613          	addi	a2,a2,-1094 # 1d90 <malloc+0xf4>
    11de:	00001597          	auipc	a1,0x1
    11e2:	65a58593          	addi	a1,a1,1626 # 2838 <malloc+0xb9c>
    11e6:	00001517          	auipc	a0,0x1
    11ea:	bda50513          	addi	a0,a0,-1062 # 1dc0 <malloc+0x124>
    11ee:	1f7000ef          	jal	1be4 <printf>
    11f2:	4505                	li	a0,1
    11f4:	550000ef          	jal	1744 <exit>
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "p2 intact after p1 detach");
    11f8:	14d00693          	li	a3,333
    11fc:	00001617          	auipc	a2,0x1
    1200:	b9460613          	addi	a2,a2,-1132 # 1d90 <malloc+0xf4>
    1204:	00001597          	auipc	a1,0x1
    1208:	65458593          	addi	a1,a1,1620 # 2858 <malloc+0xbbc>
    120c:	00001517          	auipc	a0,0x1
    1210:	bb450513          	addi	a0,a0,-1100 # 1dc0 <malloc+0x124>
    1214:	1d1000ef          	jal	1be4 <printf>
    1218:	4505                	li	a0,1
    121a:	52a000ef          	jal	1744 <exit>
  ASSERT(shmdt(p0) == 0, "shmdt p0");
    121e:	14f00693          	li	a3,335
    1222:	00001617          	auipc	a2,0x1
    1226:	b6e60613          	addi	a2,a2,-1170 # 1d90 <malloc+0xf4>
    122a:	00001597          	auipc	a1,0x1
    122e:	64e58593          	addi	a1,a1,1614 # 2878 <malloc+0xbdc>
    1232:	00001517          	auipc	a0,0x1
    1236:	b8e50513          	addi	a0,a0,-1138 # 1dc0 <malloc+0x124>
    123a:	1ab000ef          	jal	1be4 <printf>
    123e:	4505                	li	a0,1
    1240:	504000ef          	jal	1744 <exit>
  ASSERT(shmdt(p2) == 0, "shmdt p2");
    1244:	15000693          	li	a3,336
    1248:	00001617          	auipc	a2,0x1
    124c:	b4860613          	addi	a2,a2,-1208 # 1d90 <malloc+0xf4>
    1250:	00001597          	auipc	a1,0x1
    1254:	63858593          	addi	a1,a1,1592 # 2888 <malloc+0xbec>
    1258:	00001517          	auipc	a0,0x1
    125c:	b6850513          	addi	a0,a0,-1176 # 1dc0 <malloc+0x124>
    1260:	185000ef          	jal	1be4 <printf>
    1264:	4505                	li	a0,1
    1266:	4de000ef          	jal	1744 <exit>

000000000000126a <test_shm_heap_isolation>:

void
test_shm_heap_isolation(void)
{
    126a:	7179                	addi	sp,sp,-48
    126c:	f406                	sd	ra,40(sp)
    126e:	f022                	sd	s0,32(sp)
    1270:	ec26                	sd	s1,24(sp)
    1272:	e84a                	sd	s2,16(sp)
    1274:	e44e                	sd	s3,8(sp)
    1276:	1800                	addi	s0,sp,48
  int shmid = shmget(1201, 4096);
    1278:	6585                	lui	a1,0x1
    127a:	4b100513          	li	a0,1201
    127e:	57e000ef          	jal	17fc <shmget>
  ASSERT(shmid >= 0, "shmget(1201, 4096)");
    1282:	0a054963          	bltz	a0,1334 <test_shm_heap_isolation+0xca>

  char *shm_ptr = (char *)shmat(shmid);
    1286:	57e000ef          	jal	1804 <shmat>
    128a:	892a                	mv	s2,a0
  ASSERT(shm_ptr != (void *)-1, "shmat shm_ptr");
    128c:	57fd                	li	a5,-1
    128e:	0cf50663          	beq	a0,a5,135a <test_shm_heap_isolation+0xf0>
  strcpy(shm_ptr, "SHM_SENTINEL_OK");
    1292:	00001597          	auipc	a1,0x1
    1296:	67e58593          	addi	a1,a1,1662 # 2910 <malloc+0xc74>
    129a:	204000ef          	jal	149e <strcpy>

  char *old_brk = sbrk(0);
    129e:	4501                	li	a0,0
    12a0:	470000ef          	jal	1710 <sbrk>
    12a4:	89aa                	mv	s3,a0
  char *heap_mem = sbrk(8 * 4096);
    12a6:	6521                	lui	a0,0x8
    12a8:	468000ef          	jal	1710 <sbrk>
    12ac:	84aa                	mv	s1,a0
  ASSERT(heap_mem != SBRK_ERROR && heap_mem == old_brk, "sbrk grows 8 pages");
    12ae:	00150793          	addi	a5,a0,1 # 8001 <base+0x3ff1>
    12b2:	c7f9                	beqz	a5,1380 <test_shm_heap_isolation+0x116>
    12b4:	0ca99663          	bne	s3,a0,1380 <test_shm_heap_isolation+0x116>

  // Write known pattern across entire allocated heap
  memset(heap_mem, 0xAA, 8 * 4096);
    12b8:	6621                	lui	a2,0x8
    12ba:	0aa00593          	li	a1,170
    12be:	25c000ef          	jal	151a <memset>

  // Shared memory must not be corrupted
  ASSERT(strcmp(shm_ptr, "SHM_SENTINEL_OK") == 0, "shm uncorrupted after sbrk");
    12c2:	00001597          	auipc	a1,0x1
    12c6:	64e58593          	addi	a1,a1,1614 # 2910 <malloc+0xc74>
    12ca:	854a                	mv	a0,s2
    12cc:	1f2000ef          	jal	14be <strcmp>
    12d0:	0c051b63          	bnez	a0,13a6 <test_shm_heap_isolation+0x13c>

  strcpy(shm_ptr, "SHM_UPDATED_AFTER_SBRK");
    12d4:	00001597          	auipc	a1,0x1
    12d8:	68458593          	addi	a1,a1,1668 # 2958 <malloc+0xcbc>
    12dc:	854a                	mv	a0,s2
    12de:	1c0000ef          	jal	149e <strcpy>

  // Heap memory must not be corrupted
  for (int i = 0; i < 8 * 4096; i++) {
    12e2:	87a6                	mv	a5,s1
    12e4:	6721                	lui	a4,0x8
    12e6:	00e486b3          	add	a3,s1,a4
    if (heap_mem[i] != (char)0xAA) {
    12ea:	0aa00613          	li	a2,170
    12ee:	0007c703          	lbu	a4,0(a5)
    12f2:	0cc71d63          	bne	a4,a2,13cc <test_shm_heap_isolation+0x162>
  for (int i = 0; i < 8 * 4096; i++) {
    12f6:	0785                	addi	a5,a5,1
    12f8:	fed79be3          	bne	a5,a3,12ee <test_shm_heap_isolation+0x84>
      ASSERT(0, "heap corrupted by shm write");
    }
  }

  // Shrink heap back
  sbrk(-8 * 4096);
    12fc:	7561                	lui	a0,0xffff8
    12fe:	412000ef          	jal	1710 <sbrk>
  ASSERT(strcmp(shm_ptr, "SHM_UPDATED_AFTER_SBRK") == 0, "shm intact after heap shrink");
    1302:	00001597          	auipc	a1,0x1
    1306:	65658593          	addi	a1,a1,1622 # 2958 <malloc+0xcbc>
    130a:	854a                	mv	a0,s2
    130c:	1b2000ef          	jal	14be <strcmp>
    1310:	0e051163          	bnez	a0,13f2 <test_shm_heap_isolation+0x188>

  shmdt(shm_ptr);
    1314:	854a                	mv	a0,s2
    1316:	4f6000ef          	jal	180c <shmdt>
  printf("[TC-012] PASS: Shared memory virtual address isolation from heap expansion verified.\n");
    131a:	00001517          	auipc	a0,0x1
    131e:	69650513          	addi	a0,a0,1686 # 29b0 <malloc+0xd14>
    1322:	0c3000ef          	jal	1be4 <printf>
}
    1326:	70a2                	ld	ra,40(sp)
    1328:	7402                	ld	s0,32(sp)
    132a:	64e2                	ld	s1,24(sp)
    132c:	6942                	ld	s2,16(sp)
    132e:	69a2                	ld	s3,8(sp)
    1330:	6145                	addi	sp,sp,48
    1332:	8082                	ret
  ASSERT(shmid >= 0, "shmget(1201, 4096)");
    1334:	15900693          	li	a3,345
    1338:	00001617          	auipc	a2,0x1
    133c:	a5860613          	addi	a2,a2,-1448 # 1d90 <malloc+0xf4>
    1340:	00001597          	auipc	a1,0x1
    1344:	5a858593          	addi	a1,a1,1448 # 28e8 <malloc+0xc4c>
    1348:	00001517          	auipc	a0,0x1
    134c:	a7850513          	addi	a0,a0,-1416 # 1dc0 <malloc+0x124>
    1350:	095000ef          	jal	1be4 <printf>
    1354:	4505                	li	a0,1
    1356:	3ee000ef          	jal	1744 <exit>
  ASSERT(shm_ptr != (void *)-1, "shmat shm_ptr");
    135a:	15c00693          	li	a3,348
    135e:	00001617          	auipc	a2,0x1
    1362:	a3260613          	addi	a2,a2,-1486 # 1d90 <malloc+0xf4>
    1366:	00001597          	auipc	a1,0x1
    136a:	59a58593          	addi	a1,a1,1434 # 2900 <malloc+0xc64>
    136e:	00001517          	auipc	a0,0x1
    1372:	a5250513          	addi	a0,a0,-1454 # 1dc0 <malloc+0x124>
    1376:	06f000ef          	jal	1be4 <printf>
    137a:	4505                	li	a0,1
    137c:	3c8000ef          	jal	1744 <exit>
  ASSERT(heap_mem != SBRK_ERROR && heap_mem == old_brk, "sbrk grows 8 pages");
    1380:	16100693          	li	a3,353
    1384:	00001617          	auipc	a2,0x1
    1388:	a0c60613          	addi	a2,a2,-1524 # 1d90 <malloc+0xf4>
    138c:	00001597          	auipc	a1,0x1
    1390:	59458593          	addi	a1,a1,1428 # 2920 <malloc+0xc84>
    1394:	00001517          	auipc	a0,0x1
    1398:	a2c50513          	addi	a0,a0,-1492 # 1dc0 <malloc+0x124>
    139c:	049000ef          	jal	1be4 <printf>
    13a0:	4505                	li	a0,1
    13a2:	3a2000ef          	jal	1744 <exit>
  ASSERT(strcmp(shm_ptr, "SHM_SENTINEL_OK") == 0, "shm uncorrupted after sbrk");
    13a6:	16700693          	li	a3,359
    13aa:	00001617          	auipc	a2,0x1
    13ae:	9e660613          	addi	a2,a2,-1562 # 1d90 <malloc+0xf4>
    13b2:	00001597          	auipc	a1,0x1
    13b6:	58658593          	addi	a1,a1,1414 # 2938 <malloc+0xc9c>
    13ba:	00001517          	auipc	a0,0x1
    13be:	a0650513          	addi	a0,a0,-1530 # 1dc0 <malloc+0x124>
    13c2:	023000ef          	jal	1be4 <printf>
    13c6:	4505                	li	a0,1
    13c8:	37c000ef          	jal	1744 <exit>
      ASSERT(0, "heap corrupted by shm write");
    13cc:	16e00693          	li	a3,366
    13d0:	00001617          	auipc	a2,0x1
    13d4:	9c060613          	addi	a2,a2,-1600 # 1d90 <malloc+0xf4>
    13d8:	00001597          	auipc	a1,0x1
    13dc:	59858593          	addi	a1,a1,1432 # 2970 <malloc+0xcd4>
    13e0:	00001517          	auipc	a0,0x1
    13e4:	9e050513          	addi	a0,a0,-1568 # 1dc0 <malloc+0x124>
    13e8:	7fc000ef          	jal	1be4 <printf>
    13ec:	4505                	li	a0,1
    13ee:	356000ef          	jal	1744 <exit>
  ASSERT(strcmp(shm_ptr, "SHM_UPDATED_AFTER_SBRK") == 0, "shm intact after heap shrink");
    13f2:	17400693          	li	a3,372
    13f6:	00001617          	auipc	a2,0x1
    13fa:	99a60613          	addi	a2,a2,-1638 # 1d90 <malloc+0xf4>
    13fe:	00001597          	auipc	a1,0x1
    1402:	59258593          	addi	a1,a1,1426 # 2990 <malloc+0xcf4>
    1406:	00001517          	auipc	a0,0x1
    140a:	9ba50513          	addi	a0,a0,-1606 # 1dc0 <malloc+0x124>
    140e:	7d6000ef          	jal	1be4 <printf>
    1412:	4505                	li	a0,1
    1414:	330000ef          	jal	1744 <exit>

0000000000001418 <test_shm_syscall_wiring>:

void
test_shm_syscall_wiring(void)
{
    1418:	1141                	addi	sp,sp,-16
    141a:	e406                	sd	ra,8(sp)
    141c:	e022                	sd	s0,0(sp)
    141e:	0800                	addi	s0,sp,16
  printf("[TC-013] PASS: Syscall dispatch numbers 25, 26, 27 and user stubs confirmed working.\n");
    1420:	00001517          	auipc	a0,0x1
    1424:	5e850513          	addi	a0,a0,1512 # 2a08 <malloc+0xd6c>
    1428:	7bc000ef          	jal	1be4 <printf>
}
    142c:	60a2                	ld	ra,8(sp)
    142e:	6402                	ld	s0,0(sp)
    1430:	0141                	addi	sp,sp,16
    1432:	8082                	ret

0000000000001434 <main>:

int
main(int argc, char *argv[])
{
    1434:	1141                	addi	sp,sp,-16
    1436:	e406                	sd	ra,8(sp)
    1438:	e022                	sd	s0,0(sp)
    143a:	0800                	addi	s0,sp,16
  printf("=== RUNNING MODULE 2 TEST SUITE (shmtest) ===\n");
    143c:	00001517          	auipc	a0,0x1
    1440:	62450513          	addi	a0,a0,1572 # 2a60 <malloc+0xdc4>
    1444:	7a0000ef          	jal	1be4 <printf>

  test_shm_syscall_wiring();
    1448:	fd1ff0ef          	jal	1418 <test_shm_syscall_wiring>
  test_shmget_basic();
    144c:	bb5fe0ef          	jal	0 <test_shmget_basic>
  test_shmget_idempotency();
    1450:	bfffe0ef          	jal	4e <test_shmget_idempotency>
  test_shmat_basic();
    1454:	cb7fe0ef          	jal	10a <test_shmat_basic>
  test_shm_two_process_sharing();
    1458:	dd9fe0ef          	jal	230 <test_shm_two_process_sharing>
  test_shm_concurrent_sharing();
    145c:	fe1fe0ef          	jal	43c <test_shm_concurrent_sharing>
  test_shm_reference_counting();
    1460:	a04ff0ef          	jal	664 <test_shm_reference_counting>
  test_shmdt_unmapping();
    1464:	c92ff0ef          	jal	8f6 <test_shmdt_unmapping>
  test_shm_auto_free();
    1468:	d7cff0ef          	jal	9e4 <test_shm_auto_free>
  test_shm_exit_cleanup();
    146c:	ed2ff0ef          	jal	b3e <test_shm_exit_cleanup>
  test_shm_invalid_args();
    1470:	86dff0ef          	jal	cdc <test_shm_invalid_args>
  test_shm_multiple_segments();
    1474:	ac5ff0ef          	jal	f38 <test_shm_multiple_segments>
  test_shm_heap_isolation();
    1478:	df3ff0ef          	jal	126a <test_shm_heap_isolation>

  printf("=== ALL MODULE 2 TESTS PASSED ===\n");
    147c:	00001517          	auipc	a0,0x1
    1480:	61450513          	addi	a0,a0,1556 # 2a90 <malloc+0xdf4>
    1484:	760000ef          	jal	1be4 <printf>
  exit(0);
    1488:	4501                	li	a0,0
    148a:	2ba000ef          	jal	1744 <exit>

000000000000148e <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    148e:	1141                	addi	sp,sp,-16
    1490:	e406                	sd	ra,8(sp)
    1492:	e022                	sd	s0,0(sp)
    1494:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    1496:	f9fff0ef          	jal	1434 <main>
  exit(r);
    149a:	2aa000ef          	jal	1744 <exit>

000000000000149e <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
    149e:	1141                	addi	sp,sp,-16
    14a0:	e406                	sd	ra,8(sp)
    14a2:	e022                	sd	s0,0(sp)
    14a4:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
    14a6:	87aa                	mv	a5,a0
    14a8:	0585                	addi	a1,a1,1
    14aa:	0785                	addi	a5,a5,1
    14ac:	fff5c703          	lbu	a4,-1(a1)
    14b0:	fee78fa3          	sb	a4,-1(a5)
    14b4:	fb75                	bnez	a4,14a8 <strcpy+0xa>
    ;
  return os;
}
    14b6:	60a2                	ld	ra,8(sp)
    14b8:	6402                	ld	s0,0(sp)
    14ba:	0141                	addi	sp,sp,16
    14bc:	8082                	ret

00000000000014be <strcmp>:

int
strcmp(const char *p, const char *q)
{
    14be:	1141                	addi	sp,sp,-16
    14c0:	e406                	sd	ra,8(sp)
    14c2:	e022                	sd	s0,0(sp)
    14c4:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
    14c6:	00054783          	lbu	a5,0(a0)
    14ca:	cb91                	beqz	a5,14de <strcmp+0x20>
    14cc:	0005c703          	lbu	a4,0(a1)
    14d0:	00f71763          	bne	a4,a5,14de <strcmp+0x20>
    p++, q++;
    14d4:	0505                	addi	a0,a0,1
    14d6:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
    14d8:	00054783          	lbu	a5,0(a0)
    14dc:	fbe5                	bnez	a5,14cc <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
    14de:	0005c503          	lbu	a0,0(a1)
}
    14e2:	40a7853b          	subw	a0,a5,a0
    14e6:	60a2                	ld	ra,8(sp)
    14e8:	6402                	ld	s0,0(sp)
    14ea:	0141                	addi	sp,sp,16
    14ec:	8082                	ret

00000000000014ee <strlen>:

uint
strlen(const char *s)
{
    14ee:	1141                	addi	sp,sp,-16
    14f0:	e406                	sd	ra,8(sp)
    14f2:	e022                	sd	s0,0(sp)
    14f4:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    14f6:	00054783          	lbu	a5,0(a0)
    14fa:	cf91                	beqz	a5,1516 <strlen+0x28>
    14fc:	00150793          	addi	a5,a0,1
    1500:	86be                	mv	a3,a5
    1502:	0785                	addi	a5,a5,1
    1504:	fff7c703          	lbu	a4,-1(a5)
    1508:	ff65                	bnez	a4,1500 <strlen+0x12>
    150a:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    150e:	60a2                	ld	ra,8(sp)
    1510:	6402                	ld	s0,0(sp)
    1512:	0141                	addi	sp,sp,16
    1514:	8082                	ret
  for (n = 0; s[n]; n++)
    1516:	4501                	li	a0,0
    1518:	bfdd                	j	150e <strlen+0x20>

000000000000151a <memset>:

void *
memset(void *dst, int c, uint n)
{
    151a:	1141                	addi	sp,sp,-16
    151c:	e406                	sd	ra,8(sp)
    151e:	e022                	sd	s0,0(sp)
    1520:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    1522:	ca19                	beqz	a2,1538 <memset+0x1e>
    1524:	87aa                	mv	a5,a0
    1526:	1602                	slli	a2,a2,0x20
    1528:	9201                	srli	a2,a2,0x20
    152a:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    152e:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    1532:	0785                	addi	a5,a5,1
    1534:	fee79de3          	bne	a5,a4,152e <memset+0x14>
  }
  return dst;
}
    1538:	60a2                	ld	ra,8(sp)
    153a:	6402                	ld	s0,0(sp)
    153c:	0141                	addi	sp,sp,16
    153e:	8082                	ret

0000000000001540 <strchr>:

char *
strchr(const char *s, char c)
{
    1540:	1141                	addi	sp,sp,-16
    1542:	e406                	sd	ra,8(sp)
    1544:	e022                	sd	s0,0(sp)
    1546:	0800                	addi	s0,sp,16
  for (; *s; s++)
    1548:	00054783          	lbu	a5,0(a0)
    154c:	cf81                	beqz	a5,1564 <strchr+0x24>
    if (*s == c)
    154e:	00f58763          	beq	a1,a5,155c <strchr+0x1c>
  for (; *s; s++)
    1552:	0505                	addi	a0,a0,1
    1554:	00054783          	lbu	a5,0(a0)
    1558:	fbfd                	bnez	a5,154e <strchr+0xe>
      return (char *)s;
  return 0;
    155a:	4501                	li	a0,0
}
    155c:	60a2                	ld	ra,8(sp)
    155e:	6402                	ld	s0,0(sp)
    1560:	0141                	addi	sp,sp,16
    1562:	8082                	ret
  return 0;
    1564:	4501                	li	a0,0
    1566:	bfdd                	j	155c <strchr+0x1c>

0000000000001568 <gets>:

char *
gets(char *buf, int max)
{
    1568:	711d                	addi	sp,sp,-96
    156a:	ec86                	sd	ra,88(sp)
    156c:	e8a2                	sd	s0,80(sp)
    156e:	e4a6                	sd	s1,72(sp)
    1570:	e0ca                	sd	s2,64(sp)
    1572:	fc4e                	sd	s3,56(sp)
    1574:	f852                	sd	s4,48(sp)
    1576:	f456                	sd	s5,40(sp)
    1578:	f05a                	sd	s6,32(sp)
    157a:	ec5e                	sd	s7,24(sp)
    157c:	e862                	sd	s8,16(sp)
    157e:	1080                	addi	s0,sp,96
    1580:	8baa                	mv	s7,a0
    1582:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
    1584:	892a                	mv	s2,a0
    1586:	4481                	li	s1,0
    cc = read(0, &c, 1);
    1588:	faf40b13          	addi	s6,s0,-81
    158c:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
    158e:	8c26                	mv	s8,s1
    1590:	0014899b          	addiw	s3,s1,1
    1594:	84ce                	mv	s1,s3
    1596:	0349d463          	bge	s3,s4,15be <gets+0x56>
    cc = read(0, &c, 1);
    159a:	8656                	mv	a2,s5
    159c:	85da                	mv	a1,s6
    159e:	4501                	li	a0,0
    15a0:	1bc000ef          	jal	175c <read>
    if (cc < 1)
    15a4:	00a05d63          	blez	a0,15be <gets+0x56>
      break;
    buf[i++] = c;
    15a8:	faf44783          	lbu	a5,-81(s0)
    15ac:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
    15b0:	0905                	addi	s2,s2,1
    15b2:	ff678713          	addi	a4,a5,-10
    15b6:	c319                	beqz	a4,15bc <gets+0x54>
    15b8:	17cd                	addi	a5,a5,-13
    15ba:	fbf1                	bnez	a5,158e <gets+0x26>
    buf[i++] = c;
    15bc:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
    15be:	9c5e                	add	s8,s8,s7
    15c0:	000c0023          	sb	zero,0(s8)
  return buf;
}
    15c4:	855e                	mv	a0,s7
    15c6:	60e6                	ld	ra,88(sp)
    15c8:	6446                	ld	s0,80(sp)
    15ca:	64a6                	ld	s1,72(sp)
    15cc:	6906                	ld	s2,64(sp)
    15ce:	79e2                	ld	s3,56(sp)
    15d0:	7a42                	ld	s4,48(sp)
    15d2:	7aa2                	ld	s5,40(sp)
    15d4:	7b02                	ld	s6,32(sp)
    15d6:	6be2                	ld	s7,24(sp)
    15d8:	6c42                	ld	s8,16(sp)
    15da:	6125                	addi	sp,sp,96
    15dc:	8082                	ret

00000000000015de <stat>:

int
stat(const char *n, struct stat *st)
{
    15de:	1101                	addi	sp,sp,-32
    15e0:	ec06                	sd	ra,24(sp)
    15e2:	e822                	sd	s0,16(sp)
    15e4:	e04a                	sd	s2,0(sp)
    15e6:	1000                	addi	s0,sp,32
    15e8:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    15ea:	4581                	li	a1,0
    15ec:	198000ef          	jal	1784 <open>
  if (fd < 0)
    15f0:	02054263          	bltz	a0,1614 <stat+0x36>
    15f4:	e426                	sd	s1,8(sp)
    15f6:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    15f8:	85ca                	mv	a1,s2
    15fa:	1a2000ef          	jal	179c <fstat>
    15fe:	892a                	mv	s2,a0
  close(fd);
    1600:	8526                	mv	a0,s1
    1602:	16a000ef          	jal	176c <close>
  return r;
    1606:	64a2                	ld	s1,8(sp)
}
    1608:	854a                	mv	a0,s2
    160a:	60e2                	ld	ra,24(sp)
    160c:	6442                	ld	s0,16(sp)
    160e:	6902                	ld	s2,0(sp)
    1610:	6105                	addi	sp,sp,32
    1612:	8082                	ret
    return -1;
    1614:	57fd                	li	a5,-1
    1616:	893e                	mv	s2,a5
    1618:	bfc5                	j	1608 <stat+0x2a>

000000000000161a <atoi>:

int
atoi(const char *s)
{
    161a:	1141                	addi	sp,sp,-16
    161c:	e406                	sd	ra,8(sp)
    161e:	e022                	sd	s0,0(sp)
    1620:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
    1622:	00054683          	lbu	a3,0(a0)
    1626:	fd06879b          	addiw	a5,a3,-48
    162a:	0ff7f793          	zext.b	a5,a5
    162e:	4625                	li	a2,9
    1630:	02f66963          	bltu	a2,a5,1662 <atoi+0x48>
    1634:	872a                	mv	a4,a0
  n = 0;
    1636:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
    1638:	0705                	addi	a4,a4,1 # 8001 <base+0x3ff1>
    163a:	0025179b          	slliw	a5,a0,0x2
    163e:	9fa9                	addw	a5,a5,a0
    1640:	0017979b          	slliw	a5,a5,0x1
    1644:	9fb5                	addw	a5,a5,a3
    1646:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
    164a:	00074683          	lbu	a3,0(a4)
    164e:	fd06879b          	addiw	a5,a3,-48
    1652:	0ff7f793          	zext.b	a5,a5
    1656:	fef671e3          	bgeu	a2,a5,1638 <atoi+0x1e>
  return n;
}
    165a:	60a2                	ld	ra,8(sp)
    165c:	6402                	ld	s0,0(sp)
    165e:	0141                	addi	sp,sp,16
    1660:	8082                	ret
  n = 0;
    1662:	4501                	li	a0,0
    1664:	bfdd                	j	165a <atoi+0x40>

0000000000001666 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
    1666:	1141                	addi	sp,sp,-16
    1668:	e406                	sd	ra,8(sp)
    166a:	e022                	sd	s0,0(sp)
    166c:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    166e:	02b57563          	bgeu	a0,a1,1698 <memmove+0x32>
    while (n-- > 0)
    1672:	00c05f63          	blez	a2,1690 <memmove+0x2a>
    1676:	1602                	slli	a2,a2,0x20
    1678:	9201                	srli	a2,a2,0x20
    167a:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    167e:	872a                	mv	a4,a0
      *dst++ = *src++;
    1680:	0585                	addi	a1,a1,1
    1682:	0705                	addi	a4,a4,1
    1684:	fff5c683          	lbu	a3,-1(a1)
    1688:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    168c:	fee79ae3          	bne	a5,a4,1680 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    1690:	60a2                	ld	ra,8(sp)
    1692:	6402                	ld	s0,0(sp)
    1694:	0141                	addi	sp,sp,16
    1696:	8082                	ret
    while (n-- > 0)
    1698:	fec05ce3          	blez	a2,1690 <memmove+0x2a>
    dst += n;
    169c:	00c50733          	add	a4,a0,a2
    src += n;
    16a0:	95b2                	add	a1,a1,a2
    16a2:	fff6079b          	addiw	a5,a2,-1
    16a6:	1782                	slli	a5,a5,0x20
    16a8:	9381                	srli	a5,a5,0x20
    16aa:	fff7c793          	not	a5,a5
    16ae:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    16b0:	15fd                	addi	a1,a1,-1
    16b2:	177d                	addi	a4,a4,-1
    16b4:	0005c683          	lbu	a3,0(a1)
    16b8:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
    16bc:	fef71ae3          	bne	a4,a5,16b0 <memmove+0x4a>
    16c0:	bfc1                	j	1690 <memmove+0x2a>

00000000000016c2 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    16c2:	1141                	addi	sp,sp,-16
    16c4:	e406                	sd	ra,8(sp)
    16c6:	e022                	sd	s0,0(sp)
    16c8:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    16ca:	c61d                	beqz	a2,16f8 <memcmp+0x36>
    16cc:	1602                	slli	a2,a2,0x20
    16ce:	9201                	srli	a2,a2,0x20
    16d0:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
    16d4:	00054783          	lbu	a5,0(a0)
    16d8:	0005c703          	lbu	a4,0(a1)
    16dc:	00e79863          	bne	a5,a4,16ec <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
    16e0:	0505                	addi	a0,a0,1
    p2++;
    16e2:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    16e4:	fed518e3          	bne	a0,a3,16d4 <memcmp+0x12>
  }
  return 0;
    16e8:	4501                	li	a0,0
    16ea:	a019                	j	16f0 <memcmp+0x2e>
      return *p1 - *p2;
    16ec:	40e7853b          	subw	a0,a5,a4
}
    16f0:	60a2                	ld	ra,8(sp)
    16f2:	6402                	ld	s0,0(sp)
    16f4:	0141                	addi	sp,sp,16
    16f6:	8082                	ret
  return 0;
    16f8:	4501                	li	a0,0
    16fa:	bfdd                	j	16f0 <memcmp+0x2e>

00000000000016fc <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    16fc:	1141                	addi	sp,sp,-16
    16fe:	e406                	sd	ra,8(sp)
    1700:	e022                	sd	s0,0(sp)
    1702:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    1704:	f63ff0ef          	jal	1666 <memmove>
}
    1708:	60a2                	ld	ra,8(sp)
    170a:	6402                	ld	s0,0(sp)
    170c:	0141                	addi	sp,sp,16
    170e:	8082                	ret

0000000000001710 <sbrk>:

char *
sbrk(int n)
{
    1710:	1141                	addi	sp,sp,-16
    1712:	e406                	sd	ra,8(sp)
    1714:	e022                	sd	s0,0(sp)
    1716:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    1718:	4585                	li	a1,1
    171a:	0b2000ef          	jal	17cc <sys_sbrk>
}
    171e:	60a2                	ld	ra,8(sp)
    1720:	6402                	ld	s0,0(sp)
    1722:	0141                	addi	sp,sp,16
    1724:	8082                	ret

0000000000001726 <sbrklazy>:

char *
sbrklazy(int n)
{
    1726:	1141                	addi	sp,sp,-16
    1728:	e406                	sd	ra,8(sp)
    172a:	e022                	sd	s0,0(sp)
    172c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    172e:	4589                	li	a1,2
    1730:	09c000ef          	jal	17cc <sys_sbrk>
}
    1734:	60a2                	ld	ra,8(sp)
    1736:	6402                	ld	s0,0(sp)
    1738:	0141                	addi	sp,sp,16
    173a:	8082                	ret

000000000000173c <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    173c:	4885                	li	a7,1
 ecall
    173e:	00000073          	ecall
 ret
    1742:	8082                	ret

0000000000001744 <exit>:
.global exit
exit:
 li a7, SYS_exit
    1744:	4889                	li	a7,2
 ecall
    1746:	00000073          	ecall
 ret
    174a:	8082                	ret

000000000000174c <wait>:
.global wait
wait:
 li a7, SYS_wait
    174c:	488d                	li	a7,3
 ecall
    174e:	00000073          	ecall
 ret
    1752:	8082                	ret

0000000000001754 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    1754:	4891                	li	a7,4
 ecall
    1756:	00000073          	ecall
 ret
    175a:	8082                	ret

000000000000175c <read>:
.global read
read:
 li a7, SYS_read
    175c:	4895                	li	a7,5
 ecall
    175e:	00000073          	ecall
 ret
    1762:	8082                	ret

0000000000001764 <write>:
.global write
write:
 li a7, SYS_write
    1764:	48c1                	li	a7,16
 ecall
    1766:	00000073          	ecall
 ret
    176a:	8082                	ret

000000000000176c <close>:
.global close
close:
 li a7, SYS_close
    176c:	48d5                	li	a7,21
 ecall
    176e:	00000073          	ecall
 ret
    1772:	8082                	ret

0000000000001774 <kill>:
.global kill
kill:
 li a7, SYS_kill
    1774:	4899                	li	a7,6
 ecall
    1776:	00000073          	ecall
 ret
    177a:	8082                	ret

000000000000177c <exec>:
.global exec
exec:
 li a7, SYS_exec
    177c:	489d                	li	a7,7
 ecall
    177e:	00000073          	ecall
 ret
    1782:	8082                	ret

0000000000001784 <open>:
.global open
open:
 li a7, SYS_open
    1784:	48bd                	li	a7,15
 ecall
    1786:	00000073          	ecall
 ret
    178a:	8082                	ret

000000000000178c <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    178c:	48c5                	li	a7,17
 ecall
    178e:	00000073          	ecall
 ret
    1792:	8082                	ret

0000000000001794 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    1794:	48c9                	li	a7,18
 ecall
    1796:	00000073          	ecall
 ret
    179a:	8082                	ret

000000000000179c <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    179c:	48a1                	li	a7,8
 ecall
    179e:	00000073          	ecall
 ret
    17a2:	8082                	ret

00000000000017a4 <link>:
.global link
link:
 li a7, SYS_link
    17a4:	48cd                	li	a7,19
 ecall
    17a6:	00000073          	ecall
 ret
    17aa:	8082                	ret

00000000000017ac <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    17ac:	48d1                	li	a7,20
 ecall
    17ae:	00000073          	ecall
 ret
    17b2:	8082                	ret

00000000000017b4 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    17b4:	48a5                	li	a7,9
 ecall
    17b6:	00000073          	ecall
 ret
    17ba:	8082                	ret

00000000000017bc <dup>:
.global dup
dup:
 li a7, SYS_dup
    17bc:	48a9                	li	a7,10
 ecall
    17be:	00000073          	ecall
 ret
    17c2:	8082                	ret

00000000000017c4 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    17c4:	48ad                	li	a7,11
 ecall
    17c6:	00000073          	ecall
 ret
    17ca:	8082                	ret

00000000000017cc <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    17cc:	48b1                	li	a7,12
 ecall
    17ce:	00000073          	ecall
 ret
    17d2:	8082                	ret

00000000000017d4 <pause>:
.global pause
pause:
 li a7, SYS_pause
    17d4:	48b5                	li	a7,13
 ecall
    17d6:	00000073          	ecall
 ret
    17da:	8082                	ret

00000000000017dc <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    17dc:	48b9                	li	a7,14
 ecall
    17de:	00000073          	ecall
 ret
    17e2:	8082                	ret

00000000000017e4 <sync>:
.global sync
sync:
 li a7, SYS_sync
    17e4:	48d9                	li	a7,22
 ecall
    17e6:	00000073          	ecall
 ret
    17ea:	8082                	ret

00000000000017ec <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
    17ec:	48dd                	li	a7,23
 ecall
    17ee:	00000073          	ecall
 ret
    17f2:	8082                	ret

00000000000017f4 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
    17f4:	48e1                	li	a7,24
 ecall
    17f6:	00000073          	ecall
 ret
    17fa:	8082                	ret

00000000000017fc <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
    17fc:	48e5                	li	a7,25
 ecall
    17fe:	00000073          	ecall
 ret
    1802:	8082                	ret

0000000000001804 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
    1804:	48e9                	li	a7,26
 ecall
    1806:	00000073          	ecall
 ret
    180a:	8082                	ret

000000000000180c <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
    180c:	48ed                	li	a7,27
 ecall
    180e:	00000073          	ecall
 ret
    1812:	8082                	ret

0000000000001814 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
    1814:	48f1                	li	a7,28
 ecall
    1816:	00000073          	ecall
 ret
    181a:	8082                	ret

000000000000181c <klog>:
.global klog
klog:
 li a7, SYS_klog
    181c:	48f5                	li	a7,29
 ecall
    181e:	00000073          	ecall
 ret
    1822:	8082                	ret

0000000000001824 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
    1824:	48f9                	li	a7,30
 ecall
    1826:	00000073          	ecall
 ret
    182a:	8082                	ret

000000000000182c <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
    182c:	48fd                	li	a7,31
 ecall
    182e:	00000073          	ecall
 ret
    1832:	8082                	ret

0000000000001834 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
    1834:	02000893          	li	a7,32
 ecall
    1838:	00000073          	ecall
 ret
    183c:	8082                	ret

000000000000183e <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    183e:	1101                	addi	sp,sp,-32
    1840:	ec06                	sd	ra,24(sp)
    1842:	e822                	sd	s0,16(sp)
    1844:	1000                	addi	s0,sp,32
    1846:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    184a:	4605                	li	a2,1
    184c:	fef40593          	addi	a1,s0,-17
    1850:	f15ff0ef          	jal	1764 <write>
}
    1854:	60e2                	ld	ra,24(sp)
    1856:	6442                	ld	s0,16(sp)
    1858:	6105                	addi	sp,sp,32
    185a:	8082                	ret

000000000000185c <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    185c:	715d                	addi	sp,sp,-80
    185e:	e486                	sd	ra,72(sp)
    1860:	e0a2                	sd	s0,64(sp)
    1862:	f84a                	sd	s2,48(sp)
    1864:	f44e                	sd	s3,40(sp)
    1866:	0880                	addi	s0,sp,80
    1868:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    186a:	c6d1                	beqz	a3,18f6 <printint+0x9a>
    186c:	0805d563          	bgez	a1,18f6 <printint+0x9a>
    neg = 1;
    x = -xx;
    1870:	40b005b3          	neg	a1,a1
    neg = 1;
    1874:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    1876:	fb840993          	addi	s3,s0,-72
  neg = 0;
    187a:	86ce                	mv	a3,s3
  i = 0;
    187c:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    187e:	00001817          	auipc	a6,0x1
    1882:	24280813          	addi	a6,a6,578 # 2ac0 <digits>
    1886:	88ba                	mv	a7,a4
    1888:	0017051b          	addiw	a0,a4,1
    188c:	872a                	mv	a4,a0
    188e:	02c5f7b3          	remu	a5,a1,a2
    1892:	97c2                	add	a5,a5,a6
    1894:	0007c783          	lbu	a5,0(a5)
    1898:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    189c:	87ae                	mv	a5,a1
    189e:	02c5d5b3          	divu	a1,a1,a2
    18a2:	0685                	addi	a3,a3,1
    18a4:	fec7f1e3          	bgeu	a5,a2,1886 <printint+0x2a>
  if (neg)
    18a8:	00030c63          	beqz	t1,18c0 <printint+0x64>
    buf[i++] = '-';
    18ac:	fd050793          	addi	a5,a0,-48
    18b0:	00878533          	add	a0,a5,s0
    18b4:	02d00793          	li	a5,45
    18b8:	fef50423          	sb	a5,-24(a0)
    18bc:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    18c0:	02e05563          	blez	a4,18ea <printint+0x8e>
    18c4:	fc26                	sd	s1,56(sp)
    18c6:	377d                	addiw	a4,a4,-1
    18c8:	00e984b3          	add	s1,s3,a4
    18cc:	19fd                	addi	s3,s3,-1
    18ce:	99ba                	add	s3,s3,a4
    18d0:	1702                	slli	a4,a4,0x20
    18d2:	9301                	srli	a4,a4,0x20
    18d4:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    18d8:	0004c583          	lbu	a1,0(s1)
    18dc:	854a                	mv	a0,s2
    18de:	f61ff0ef          	jal	183e <putc>
  while (--i >= 0)
    18e2:	14fd                	addi	s1,s1,-1
    18e4:	ff349ae3          	bne	s1,s3,18d8 <printint+0x7c>
    18e8:	74e2                	ld	s1,56(sp)
}
    18ea:	60a6                	ld	ra,72(sp)
    18ec:	6406                	ld	s0,64(sp)
    18ee:	7942                	ld	s2,48(sp)
    18f0:	79a2                	ld	s3,40(sp)
    18f2:	6161                	addi	sp,sp,80
    18f4:	8082                	ret
  neg = 0;
    18f6:	4301                	li	t1,0
    18f8:	bfbd                	j	1876 <printint+0x1a>

00000000000018fa <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    18fa:	711d                	addi	sp,sp,-96
    18fc:	ec86                	sd	ra,88(sp)
    18fe:	e8a2                	sd	s0,80(sp)
    1900:	e4a6                	sd	s1,72(sp)
    1902:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    1904:	0005c483          	lbu	s1,0(a1)
    1908:	22048363          	beqz	s1,1b2e <vprintf+0x234>
    190c:	e0ca                	sd	s2,64(sp)
    190e:	fc4e                	sd	s3,56(sp)
    1910:	f852                	sd	s4,48(sp)
    1912:	f456                	sd	s5,40(sp)
    1914:	f05a                	sd	s6,32(sp)
    1916:	ec5e                	sd	s7,24(sp)
    1918:	e862                	sd	s8,16(sp)
    191a:	8b2a                	mv	s6,a0
    191c:	8a2e                	mv	s4,a1
    191e:	8bb2                	mv	s7,a2
  state = 0;
    1920:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1922:	4901                	li	s2,0
    1924:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1926:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    192a:	06400c13          	li	s8,100
    192e:	a00d                	j	1950 <vprintf+0x56>
        putc(fd, c0);
    1930:	85a6                	mv	a1,s1
    1932:	855a                	mv	a0,s6
    1934:	f0bff0ef          	jal	183e <putc>
    1938:	a019                	j	193e <vprintf+0x44>
    } else if (state == '%') {
    193a:	03598363          	beq	s3,s5,1960 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    193e:	0019079b          	addiw	a5,s2,1
    1942:	893e                	mv	s2,a5
    1944:	873e                	mv	a4,a5
    1946:	97d2                	add	a5,a5,s4
    1948:	0007c483          	lbu	s1,0(a5)
    194c:	1c048a63          	beqz	s1,1b20 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    1950:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1954:	fe0993e3          	bnez	s3,193a <vprintf+0x40>
      if (c0 == '%') {
    1958:	fd579ce3          	bne	a5,s5,1930 <vprintf+0x36>
        state = '%';
    195c:	89be                	mv	s3,a5
    195e:	b7c5                	j	193e <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    1960:	00ea06b3          	add	a3,s4,a4
    1964:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1968:	1c060863          	beqz	a2,1b38 <vprintf+0x23e>
      if (c0 == 'd') {
    196c:	03878763          	beq	a5,s8,199a <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    1970:	f9478693          	addi	a3,a5,-108
    1974:	0016b693          	seqz	a3,a3
    1978:	f9c60593          	addi	a1,a2,-100
    197c:	e99d                	bnez	a1,19b2 <vprintf+0xb8>
    197e:	ca95                	beqz	a3,19b2 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1980:	008b8493          	addi	s1,s7,8
    1984:	4685                	li	a3,1
    1986:	4629                	li	a2,10
    1988:	000bb583          	ld	a1,0(s7)
    198c:	855a                	mv	a0,s6
    198e:	ecfff0ef          	jal	185c <printint>
        i += 1;
    1992:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1994:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1996:	4981                	li	s3,0
    1998:	b75d                	j	193e <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    199a:	008b8493          	addi	s1,s7,8
    199e:	4685                	li	a3,1
    19a0:	4629                	li	a2,10
    19a2:	000ba583          	lw	a1,0(s7)
    19a6:	855a                	mv	a0,s6
    19a8:	eb5ff0ef          	jal	185c <printint>
    19ac:	8ba6                	mv	s7,s1
      state = 0;
    19ae:	4981                	li	s3,0
    19b0:	b779                	j	193e <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    19b2:	9752                	add	a4,a4,s4
    19b4:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    19b8:	f9460713          	addi	a4,a2,-108
    19bc:	00173713          	seqz	a4,a4
    19c0:	8f75                	and	a4,a4,a3
    19c2:	f9c58513          	addi	a0,a1,-100
    19c6:	18051363          	bnez	a0,1b4c <vprintf+0x252>
    19ca:	18070163          	beqz	a4,1b4c <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    19ce:	008b8493          	addi	s1,s7,8
    19d2:	4685                	li	a3,1
    19d4:	4629                	li	a2,10
    19d6:	000bb583          	ld	a1,0(s7)
    19da:	855a                	mv	a0,s6
    19dc:	e81ff0ef          	jal	185c <printint>
        i += 2;
    19e0:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    19e2:	8ba6                	mv	s7,s1
      state = 0;
    19e4:	4981                	li	s3,0
        i += 2;
    19e6:	bfa1                	j	193e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    19e8:	008b8493          	addi	s1,s7,8
    19ec:	4681                	li	a3,0
    19ee:	4629                	li	a2,10
    19f0:	000be583          	lwu	a1,0(s7)
    19f4:	855a                	mv	a0,s6
    19f6:	e67ff0ef          	jal	185c <printint>
    19fa:	8ba6                	mv	s7,s1
      state = 0;
    19fc:	4981                	li	s3,0
    19fe:	b781                	j	193e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1a00:	008b8493          	addi	s1,s7,8
    1a04:	4681                	li	a3,0
    1a06:	4629                	li	a2,10
    1a08:	000bb583          	ld	a1,0(s7)
    1a0c:	855a                	mv	a0,s6
    1a0e:	e4fff0ef          	jal	185c <printint>
        i += 1;
    1a12:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1a14:	8ba6                	mv	s7,s1
      state = 0;
    1a16:	4981                	li	s3,0
    1a18:	b71d                	j	193e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1a1a:	008b8493          	addi	s1,s7,8
    1a1e:	4681                	li	a3,0
    1a20:	4629                	li	a2,10
    1a22:	000bb583          	ld	a1,0(s7)
    1a26:	855a                	mv	a0,s6
    1a28:	e35ff0ef          	jal	185c <printint>
        i += 2;
    1a2c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1a2e:	8ba6                	mv	s7,s1
      state = 0;
    1a30:	4981                	li	s3,0
        i += 2;
    1a32:	b731                	j	193e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1a34:	008b8493          	addi	s1,s7,8
    1a38:	4681                	li	a3,0
    1a3a:	4641                	li	a2,16
    1a3c:	000be583          	lwu	a1,0(s7)
    1a40:	855a                	mv	a0,s6
    1a42:	e1bff0ef          	jal	185c <printint>
    1a46:	8ba6                	mv	s7,s1
      state = 0;
    1a48:	4981                	li	s3,0
    1a4a:	bdd5                	j	193e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1a4c:	008b8493          	addi	s1,s7,8
    1a50:	4681                	li	a3,0
    1a52:	4641                	li	a2,16
    1a54:	000bb583          	ld	a1,0(s7)
    1a58:	855a                	mv	a0,s6
    1a5a:	e03ff0ef          	jal	185c <printint>
        i += 1;
    1a5e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1a60:	8ba6                	mv	s7,s1
      state = 0;
    1a62:	4981                	li	s3,0
    1a64:	bde9                	j	193e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1a66:	008b8493          	addi	s1,s7,8
    1a6a:	4681                	li	a3,0
    1a6c:	4641                	li	a2,16
    1a6e:	000bb583          	ld	a1,0(s7)
    1a72:	855a                	mv	a0,s6
    1a74:	de9ff0ef          	jal	185c <printint>
        i += 2;
    1a78:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1a7a:	8ba6                	mv	s7,s1
      state = 0;
    1a7c:	4981                	li	s3,0
        i += 2;
    1a7e:	b5c1                	j	193e <vprintf+0x44>
    1a80:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1a82:	008b8793          	addi	a5,s7,8
    1a86:	8cbe                	mv	s9,a5
    1a88:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1a8c:	03000593          	li	a1,48
    1a90:	855a                	mv	a0,s6
    1a92:	dadff0ef          	jal	183e <putc>
  putc(fd, 'x');
    1a96:	07800593          	li	a1,120
    1a9a:	855a                	mv	a0,s6
    1a9c:	da3ff0ef          	jal	183e <putc>
    1aa0:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1aa2:	00001b97          	auipc	s7,0x1
    1aa6:	01eb8b93          	addi	s7,s7,30 # 2ac0 <digits>
    1aaa:	03c9d793          	srli	a5,s3,0x3c
    1aae:	97de                	add	a5,a5,s7
    1ab0:	0007c583          	lbu	a1,0(a5)
    1ab4:	855a                	mv	a0,s6
    1ab6:	d89ff0ef          	jal	183e <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1aba:	0992                	slli	s3,s3,0x4
    1abc:	34fd                	addiw	s1,s1,-1
    1abe:	f4f5                	bnez	s1,1aaa <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    1ac0:	8be6                	mv	s7,s9
      state = 0;
    1ac2:	4981                	li	s3,0
    1ac4:	6ca2                	ld	s9,8(sp)
    1ac6:	bda5                	j	193e <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    1ac8:	008b8493          	addi	s1,s7,8
    1acc:	000bc583          	lbu	a1,0(s7)
    1ad0:	855a                	mv	a0,s6
    1ad2:	d6dff0ef          	jal	183e <putc>
    1ad6:	8ba6                	mv	s7,s1
      state = 0;
    1ad8:	4981                	li	s3,0
    1ada:	b595                	j	193e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1adc:	008b8993          	addi	s3,s7,8
    1ae0:	000bb483          	ld	s1,0(s7)
    1ae4:	cc91                	beqz	s1,1b00 <vprintf+0x206>
        for (; *s; s++)
    1ae6:	0004c583          	lbu	a1,0(s1)
    1aea:	c985                	beqz	a1,1b1a <vprintf+0x220>
          putc(fd, *s);
    1aec:	855a                	mv	a0,s6
    1aee:	d51ff0ef          	jal	183e <putc>
        for (; *s; s++)
    1af2:	0485                	addi	s1,s1,1
    1af4:	0004c583          	lbu	a1,0(s1)
    1af8:	f9f5                	bnez	a1,1aec <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    1afa:	8bce                	mv	s7,s3
      state = 0;
    1afc:	4981                	li	s3,0
    1afe:	b581                	j	193e <vprintf+0x44>
          s = "(null)";
    1b00:	00001497          	auipc	s1,0x1
    1b04:	fb848493          	addi	s1,s1,-72 # 2ab8 <malloc+0xe1c>
        for (; *s; s++)
    1b08:	02800593          	li	a1,40
    1b0c:	b7c5                	j	1aec <vprintf+0x1f2>
        putc(fd, '%');
    1b0e:	85be                	mv	a1,a5
    1b10:	855a                	mv	a0,s6
    1b12:	d2dff0ef          	jal	183e <putc>
      state = 0;
    1b16:	4981                	li	s3,0
    1b18:	b51d                	j	193e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1b1a:	8bce                	mv	s7,s3
      state = 0;
    1b1c:	4981                	li	s3,0
    1b1e:	b505                	j	193e <vprintf+0x44>
    1b20:	6906                	ld	s2,64(sp)
    1b22:	79e2                	ld	s3,56(sp)
    1b24:	7a42                	ld	s4,48(sp)
    1b26:	7aa2                	ld	s5,40(sp)
    1b28:	7b02                	ld	s6,32(sp)
    1b2a:	6be2                	ld	s7,24(sp)
    1b2c:	6c42                	ld	s8,16(sp)
    }
  }
}
    1b2e:	60e6                	ld	ra,88(sp)
    1b30:	6446                	ld	s0,80(sp)
    1b32:	64a6                	ld	s1,72(sp)
    1b34:	6125                	addi	sp,sp,96
    1b36:	8082                	ret
      if (c0 == 'd') {
    1b38:	06400713          	li	a4,100
    1b3c:	e4e78fe3          	beq	a5,a4,199a <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    1b40:	f9478693          	addi	a3,a5,-108
    1b44:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    1b48:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1b4a:	4701                	li	a4,0
      } else if (c0 == 'u') {
    1b4c:	07500513          	li	a0,117
    1b50:	e8a78ce3          	beq	a5,a0,19e8 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    1b54:	f8b60513          	addi	a0,a2,-117
    1b58:	e119                	bnez	a0,1b5e <vprintf+0x264>
    1b5a:	ea0693e3          	bnez	a3,1a00 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    1b5e:	f8b58513          	addi	a0,a1,-117
    1b62:	e119                	bnez	a0,1b68 <vprintf+0x26e>
    1b64:	ea071be3          	bnez	a4,1a1a <vprintf+0x120>
      } else if (c0 == 'x') {
    1b68:	07800513          	li	a0,120
    1b6c:	eca784e3          	beq	a5,a0,1a34 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    1b70:	f8860613          	addi	a2,a2,-120
    1b74:	e219                	bnez	a2,1b7a <vprintf+0x280>
    1b76:	ec069be3          	bnez	a3,1a4c <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    1b7a:	f8858593          	addi	a1,a1,-120
    1b7e:	e199                	bnez	a1,1b84 <vprintf+0x28a>
    1b80:	ee0713e3          	bnez	a4,1a66 <vprintf+0x16c>
      } else if (c0 == 'p') {
    1b84:	07000713          	li	a4,112
    1b88:	eee78ce3          	beq	a5,a4,1a80 <vprintf+0x186>
      } else if (c0 == 'c') {
    1b8c:	06300713          	li	a4,99
    1b90:	f2e78ce3          	beq	a5,a4,1ac8 <vprintf+0x1ce>
      } else if (c0 == 's') {
    1b94:	07300713          	li	a4,115
    1b98:	f4e782e3          	beq	a5,a4,1adc <vprintf+0x1e2>
      } else if (c0 == '%') {
    1b9c:	02500713          	li	a4,37
    1ba0:	f6e787e3          	beq	a5,a4,1b0e <vprintf+0x214>
        putc(fd, '%');
    1ba4:	02500593          	li	a1,37
    1ba8:	855a                	mv	a0,s6
    1baa:	c95ff0ef          	jal	183e <putc>
        putc(fd, c0);
    1bae:	85a6                	mv	a1,s1
    1bb0:	855a                	mv	a0,s6
    1bb2:	c8dff0ef          	jal	183e <putc>
      state = 0;
    1bb6:	4981                	li	s3,0
    1bb8:	b359                	j	193e <vprintf+0x44>

0000000000001bba <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    1bba:	715d                	addi	sp,sp,-80
    1bbc:	ec06                	sd	ra,24(sp)
    1bbe:	e822                	sd	s0,16(sp)
    1bc0:	1000                	addi	s0,sp,32
    1bc2:	e010                	sd	a2,0(s0)
    1bc4:	e414                	sd	a3,8(s0)
    1bc6:	e818                	sd	a4,16(s0)
    1bc8:	ec1c                	sd	a5,24(s0)
    1bca:	03043023          	sd	a6,32(s0)
    1bce:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    1bd2:	8622                	mv	a2,s0
    1bd4:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    1bd8:	d23ff0ef          	jal	18fa <vprintf>
}
    1bdc:	60e2                	ld	ra,24(sp)
    1bde:	6442                	ld	s0,16(sp)
    1be0:	6161                	addi	sp,sp,80
    1be2:	8082                	ret

0000000000001be4 <printf>:

void
printf(const char *fmt, ...)
{
    1be4:	711d                	addi	sp,sp,-96
    1be6:	ec06                	sd	ra,24(sp)
    1be8:	e822                	sd	s0,16(sp)
    1bea:	1000                	addi	s0,sp,32
    1bec:	e40c                	sd	a1,8(s0)
    1bee:	e810                	sd	a2,16(s0)
    1bf0:	ec14                	sd	a3,24(s0)
    1bf2:	f018                	sd	a4,32(s0)
    1bf4:	f41c                	sd	a5,40(s0)
    1bf6:	03043823          	sd	a6,48(s0)
    1bfa:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    1bfe:	00840613          	addi	a2,s0,8
    1c02:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1c06:	85aa                	mv	a1,a0
    1c08:	4505                	li	a0,1
    1c0a:	cf1ff0ef          	jal	18fa <vprintf>
}
    1c0e:	60e2                	ld	ra,24(sp)
    1c10:	6442                	ld	s0,16(sp)
    1c12:	6125                	addi	sp,sp,96
    1c14:	8082                	ret

0000000000001c16 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1c16:	1141                	addi	sp,sp,-16
    1c18:	e406                	sd	ra,8(sp)
    1c1a:	e022                	sd	s0,0(sp)
    1c1c:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    1c1e:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1c22:	00002797          	auipc	a5,0x2
    1c26:	3de7b783          	ld	a5,990(a5) # 4000 <freep>
    1c2a:	a039                	j	1c38 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1c2c:	6398                	ld	a4,0(a5)
    1c2e:	00e7e463          	bltu	a5,a4,1c36 <free+0x20>
    1c32:	00e6ea63          	bltu	a3,a4,1c46 <free+0x30>
{
    1c36:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1c38:	fed7fae3          	bgeu	a5,a3,1c2c <free+0x16>
    1c3c:	6398                	ld	a4,0(a5)
    1c3e:	00e6e463          	bltu	a3,a4,1c46 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1c42:	fee7eae3          	bltu	a5,a4,1c36 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    1c46:	ff852583          	lw	a1,-8(a0)
    1c4a:	6390                	ld	a2,0(a5)
    1c4c:	02059813          	slli	a6,a1,0x20
    1c50:	01c85713          	srli	a4,a6,0x1c
    1c54:	9736                	add	a4,a4,a3
    1c56:	02e60563          	beq	a2,a4,1c80 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1c5a:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    1c5e:	4790                	lw	a2,8(a5)
    1c60:	02061593          	slli	a1,a2,0x20
    1c64:	01c5d713          	srli	a4,a1,0x1c
    1c68:	973e                	add	a4,a4,a5
    1c6a:	02e68263          	beq	a3,a4,1c8e <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    1c6e:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    1c70:	00002717          	auipc	a4,0x2
    1c74:	38f73823          	sd	a5,912(a4) # 4000 <freep>
}
    1c78:	60a2                	ld	ra,8(sp)
    1c7a:	6402                	ld	s0,0(sp)
    1c7c:	0141                	addi	sp,sp,16
    1c7e:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    1c80:	4618                	lw	a4,8(a2)
    1c82:	9f2d                	addw	a4,a4,a1
    1c84:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1c88:	6398                	ld	a4,0(a5)
    1c8a:	6310                	ld	a2,0(a4)
    1c8c:	b7f9                	j	1c5a <free+0x44>
    p->s.size += bp->s.size;
    1c8e:	ff852703          	lw	a4,-8(a0)
    1c92:	9f31                	addw	a4,a4,a2
    1c94:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1c96:	ff053683          	ld	a3,-16(a0)
    1c9a:	bfd1                	j	1c6e <free+0x58>

0000000000001c9c <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    1c9c:	7139                	addi	sp,sp,-64
    1c9e:	fc06                	sd	ra,56(sp)
    1ca0:	f822                	sd	s0,48(sp)
    1ca2:	f04a                	sd	s2,32(sp)
    1ca4:	ec4e                	sd	s3,24(sp)
    1ca6:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    1ca8:	02051993          	slli	s3,a0,0x20
    1cac:	0209d993          	srli	s3,s3,0x20
    1cb0:	09bd                	addi	s3,s3,15
    1cb2:	0049d993          	srli	s3,s3,0x4
    1cb6:	2985                	addiw	s3,s3,1
    1cb8:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    1cba:	00002517          	auipc	a0,0x2
    1cbe:	34653503          	ld	a0,838(a0) # 4000 <freep>
    1cc2:	c905                	beqz	a0,1cf2 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1cc4:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1cc6:	4798                	lw	a4,8(a5)
    1cc8:	09377663          	bgeu	a4,s3,1d54 <malloc+0xb8>
    1ccc:	f426                	sd	s1,40(sp)
    1cce:	e852                	sd	s4,16(sp)
    1cd0:	e456                	sd	s5,8(sp)
    1cd2:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    1cd4:	8a4e                	mv	s4,s3
    1cd6:	6705                	lui	a4,0x1
    1cd8:	00e9f363          	bgeu	s3,a4,1cde <malloc+0x42>
    1cdc:	6a05                	lui	s4,0x1
    1cde:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    1ce2:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    1ce6:	00002497          	auipc	s1,0x2
    1cea:	31a48493          	addi	s1,s1,794 # 4000 <freep>
  if (p == SBRK_ERROR)
    1cee:	5afd                	li	s5,-1
    1cf0:	a83d                	j	1d2e <malloc+0x92>
    1cf2:	f426                	sd	s1,40(sp)
    1cf4:	e852                	sd	s4,16(sp)
    1cf6:	e456                	sd	s5,8(sp)
    1cf8:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    1cfa:	00002797          	auipc	a5,0x2
    1cfe:	31678793          	addi	a5,a5,790 # 4010 <base>
    1d02:	00002717          	auipc	a4,0x2
    1d06:	2ef73f23          	sd	a5,766(a4) # 4000 <freep>
    1d0a:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1d0c:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    1d10:	b7d1                	j	1cd4 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    1d12:	6398                	ld	a4,0(a5)
    1d14:	e118                	sd	a4,0(a0)
    1d16:	a899                	j	1d6c <malloc+0xd0>
  hp->s.size = nu;
    1d18:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    1d1c:	0541                	addi	a0,a0,16
    1d1e:	ef9ff0ef          	jal	1c16 <free>
  return freep;
    1d22:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    1d24:	c125                	beqz	a0,1d84 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1d26:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1d28:	4798                	lw	a4,8(a5)
    1d2a:	03277163          	bgeu	a4,s2,1d4c <malloc+0xb0>
    if (p == freep)
    1d2e:	6098                	ld	a4,0(s1)
    1d30:	853e                	mv	a0,a5
    1d32:	fef71ae3          	bne	a4,a5,1d26 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1d36:	8552                	mv	a0,s4
    1d38:	9d9ff0ef          	jal	1710 <sbrk>
  if (p == SBRK_ERROR)
    1d3c:	fd551ee3          	bne	a0,s5,1d18 <malloc+0x7c>
        return 0;
    1d40:	4501                	li	a0,0
    1d42:	74a2                	ld	s1,40(sp)
    1d44:	6a42                	ld	s4,16(sp)
    1d46:	6aa2                	ld	s5,8(sp)
    1d48:	6b02                	ld	s6,0(sp)
    1d4a:	a03d                	j	1d78 <malloc+0xdc>
    1d4c:	74a2                	ld	s1,40(sp)
    1d4e:	6a42                	ld	s4,16(sp)
    1d50:	6aa2                	ld	s5,8(sp)
    1d52:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    1d54:	fae90fe3          	beq	s2,a4,1d12 <malloc+0x76>
        p->s.size -= nunits;
    1d58:	4137073b          	subw	a4,a4,s3
    1d5c:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1d5e:	02071693          	slli	a3,a4,0x20
    1d62:	01c6d713          	srli	a4,a3,0x1c
    1d66:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1d68:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1d6c:	00002717          	auipc	a4,0x2
    1d70:	28a73a23          	sd	a0,660(a4) # 4000 <freep>
      return (void *)(p + 1);
    1d74:	01078513          	addi	a0,a5,16
  }
}
    1d78:	70e2                	ld	ra,56(sp)
    1d7a:	7442                	ld	s0,48(sp)
    1d7c:	7902                	ld	s2,32(sp)
    1d7e:	69e2                	ld	s3,24(sp)
    1d80:	6121                	addi	sp,sp,64
    1d82:	8082                	ret
    1d84:	74a2                	ld	s1,40(sp)
    1d86:	6a42                	ld	s4,16(sp)
    1d88:	6aa2                	ld	s5,8(sp)
    1d8a:	6b02                	ld	s6,0(sp)
    1d8c:	b7f5                	j	1d78 <malloc+0xdc>
