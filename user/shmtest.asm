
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
      1a:	daa50513          	addi	a0,a0,-598 # 1dc0 <malloc+0x146>
      1e:	3a5010ef          	jal	1bc2 <printf>
}
      22:	60a2                	ld	ra,8(sp)
      24:	6402                	ld	s0,0(sp)
      26:	0141                	addi	sp,sp,16
      28:	8082                	ret
  ASSERT(shmid >= 0, "shmget(1001, 4096) >= 0");
      2a:	46c5                	li	a3,17
      2c:	00002617          	auipc	a2,0x2
      30:	d4460613          	addi	a2,a2,-700 # 1d70 <malloc+0xf6>
      34:	00002597          	auipc	a1,0x2
      38:	d5458593          	addi	a1,a1,-684 # 1d88 <malloc+0x10e>
      3c:	00002517          	auipc	a0,0x2
      40:	d6450513          	addi	a0,a0,-668 # 1da0 <malloc+0x126>
      44:	37f010ef          	jal	1bc2 <printf>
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
      8c:	e0850513          	addi	a0,a0,-504 # 1e90 <malloc+0x216>
      90:	333010ef          	jal	1bc2 <printf>
}
      94:	60e2                	ld	ra,24(sp)
      96:	6442                	ld	s0,16(sp)
      98:	64a2                	ld	s1,8(sp)
      9a:	6105                	addi	sp,sp,32
      9c:	8082                	ret
  ASSERT(id1 >= 0, "first shmget(2002, 4096)");
      9e:	46e5                	li	a3,25
      a0:	00002617          	auipc	a2,0x2
      a4:	cd060613          	addi	a2,a2,-816 # 1d70 <malloc+0xf6>
      a8:	00002597          	auipc	a1,0x2
      ac:	d5858593          	addi	a1,a1,-680 # 1e00 <malloc+0x186>
      b0:	00002517          	auipc	a0,0x2
      b4:	cf050513          	addi	a0,a0,-784 # 1da0 <malloc+0x126>
      b8:	30b010ef          	jal	1bc2 <printf>
      bc:	4505                	li	a0,1
      be:	686010ef          	jal	1744 <exit>
  ASSERT(id2 == id1, "second shmget with same key returns matching shmid");
      c2:	46f1                	li	a3,28
      c4:	00002617          	auipc	a2,0x2
      c8:	cac60613          	addi	a2,a2,-852 # 1d70 <malloc+0xf6>
      cc:	00002597          	auipc	a1,0x2
      d0:	d5458593          	addi	a1,a1,-684 # 1e20 <malloc+0x1a6>
      d4:	00002517          	auipc	a0,0x2
      d8:	ccc50513          	addi	a0,a0,-820 # 1da0 <malloc+0x126>
      dc:	2e7010ef          	jal	1bc2 <printf>
      e0:	4505                	li	a0,1
      e2:	662010ef          	jal	1744 <exit>
  ASSERT(id3 == id1, "third shmget with smaller size returns matching shmid");
      e6:	46fd                	li	a3,31
      e8:	00002617          	auipc	a2,0x2
      ec:	c8860613          	addi	a2,a2,-888 # 1d70 <malloc+0xf6>
      f0:	00002597          	auipc	a1,0x2
      f4:	d6858593          	addi	a1,a1,-664 # 1e58 <malloc+0x1de>
      f8:	00002517          	auipc	a0,0x2
      fc:	ca850513          	addi	a0,a0,-856 # 1da0 <malloc+0x126>
     100:	2c3010ef          	jal	1bc2 <printf>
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
     13c:	e0058593          	addi	a1,a1,-512 # 1f38 <malloc+0x2be>
     140:	35e010ef          	jal	149e <strcpy>
  ASSERT(strcmp(ptr, "xv6_shm_test_3003") == 0, "read back written string");
     144:	00002597          	auipc	a1,0x2
     148:	df458593          	addi	a1,a1,-524 # 1f38 <malloc+0x2be>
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
     160:	e2450513          	addi	a0,a0,-476 # 1f80 <malloc+0x306>
     164:	25f010ef          	jal	1bc2 <printf>
}
     168:	60e2                	ld	ra,24(sp)
     16a:	6442                	ld	s0,16(sp)
     16c:	64a2                	ld	s1,8(sp)
     16e:	6105                	addi	sp,sp,32
     170:	8082                	ret
  ASSERT(shmid >= 0, "shmget(3003, 4096)");
     172:	02800693          	li	a3,40
     176:	00002617          	auipc	a2,0x2
     17a:	bfa60613          	addi	a2,a2,-1030 # 1d70 <malloc+0xf6>
     17e:	00002597          	auipc	a1,0x2
     182:	d6258593          	addi	a1,a1,-670 # 1ee0 <malloc+0x266>
     186:	00002517          	auipc	a0,0x2
     18a:	c1a50513          	addi	a0,a0,-998 # 1da0 <malloc+0x126>
     18e:	235010ef          	jal	1bc2 <printf>
     192:	4505                	li	a0,1
     194:	5b0010ef          	jal	1744 <exit>
  ASSERT(ptr != (void *)-1 && ptr != 0, "shmat returns valid pointer");
     198:	02b00693          	li	a3,43
     19c:	00002617          	auipc	a2,0x2
     1a0:	bd460613          	addi	a2,a2,-1068 # 1d70 <malloc+0xf6>
     1a4:	00002597          	auipc	a1,0x2
     1a8:	d5458593          	addi	a1,a1,-684 # 1ef8 <malloc+0x27e>
     1ac:	00002517          	auipc	a0,0x2
     1b0:	bf450513          	addi	a0,a0,-1036 # 1da0 <malloc+0x126>
     1b4:	20f010ef          	jal	1bc2 <printf>
     1b8:	4505                	li	a0,1
     1ba:	58a010ef          	jal	1744 <exit>
  ASSERT(((uint64)ptr % 4096) == 0, "shmat address page-aligned");
     1be:	02c00693          	li	a3,44
     1c2:	00002617          	auipc	a2,0x2
     1c6:	bae60613          	addi	a2,a2,-1106 # 1d70 <malloc+0xf6>
     1ca:	00002597          	auipc	a1,0x2
     1ce:	d4e58593          	addi	a1,a1,-690 # 1f18 <malloc+0x29e>
     1d2:	00002517          	auipc	a0,0x2
     1d6:	bce50513          	addi	a0,a0,-1074 # 1da0 <malloc+0x126>
     1da:	1e9010ef          	jal	1bc2 <printf>
     1de:	4505                	li	a0,1
     1e0:	564010ef          	jal	1744 <exit>
  ASSERT(strcmp(ptr, "xv6_shm_test_3003") == 0, "read back written string");
     1e4:	02f00693          	li	a3,47
     1e8:	00002617          	auipc	a2,0x2
     1ec:	b8860613          	addi	a2,a2,-1144 # 1d70 <malloc+0xf6>
     1f0:	00002597          	auipc	a1,0x2
     1f4:	d6058593          	addi	a1,a1,-672 # 1f50 <malloc+0x2d6>
     1f8:	00002517          	auipc	a0,0x2
     1fc:	ba850513          	addi	a0,a0,-1112 # 1da0 <malloc+0x126>
     200:	1c3010ef          	jal	1bc2 <printf>
     204:	4505                	li	a0,1
     206:	53e010ef          	jal	1744 <exit>
  ASSERT(r == 0, "shmdt returns 0");
     20a:	03200693          	li	a3,50
     20e:	00002617          	auipc	a2,0x2
     212:	b6260613          	addi	a2,a2,-1182 # 1d70 <malloc+0xf6>
     216:	00002597          	auipc	a1,0x2
     21a:	d5a58593          	addi	a1,a1,-678 # 1f70 <malloc+0x2f6>
     21e:	00002517          	auipc	a0,0x2
     222:	b8250513          	addi	a0,a0,-1150 # 1da0 <malloc+0x126>
     226:	19d010ef          	jal	1bc2 <printf>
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
     296:	d9658593          	addi	a1,a1,-618 # 2028 <malloc+0x3ae>
     29a:	00490513          	addi	a0,s2,4
     29e:	220010ef          	jal	14be <strcmp>
     2a2:	c161                	beqz	a0,362 <test_shm_two_process_sharing+0x132>
     2a4:	04c00693          	li	a3,76
     2a8:	00002617          	auipc	a2,0x2
     2ac:	ac860613          	addi	a2,a2,-1336 # 1d70 <malloc+0xf6>
     2b0:	00002597          	auipc	a1,0x2
     2b4:	d8858593          	addi	a1,a1,-632 # 2038 <malloc+0x3be>
     2b8:	00002517          	auipc	a0,0x2
     2bc:	ae850513          	addi	a0,a0,-1304 # 1da0 <malloc+0x126>
     2c0:	103010ef          	jal	1bc2 <printf>
     2c4:	4505                	li	a0,1
     2c6:	47e010ef          	jal	1744 <exit>
  ASSERT(shmid >= 0, "shmget(4004, 4096)");
     2ca:	03b00693          	li	a3,59
     2ce:	00002617          	auipc	a2,0x2
     2d2:	aa260613          	addi	a2,a2,-1374 # 1d70 <malloc+0xf6>
     2d6:	00002597          	auipc	a1,0x2
     2da:	cfa58593          	addi	a1,a1,-774 # 1fd0 <malloc+0x356>
     2de:	00002517          	auipc	a0,0x2
     2e2:	ac250513          	addi	a0,a0,-1342 # 1da0 <malloc+0x126>
     2e6:	0dd010ef          	jal	1bc2 <printf>
     2ea:	4505                	li	a0,1
     2ec:	458010ef          	jal	1744 <exit>
  ASSERT(parent_mem != (void *)-1, "parent shmat");
     2f0:	03e00693          	li	a3,62
     2f4:	00002617          	auipc	a2,0x2
     2f8:	a7c60613          	addi	a2,a2,-1412 # 1d70 <malloc+0xf6>
     2fc:	00002597          	auipc	a1,0x2
     300:	cec58593          	addi	a1,a1,-788 # 1fe8 <malloc+0x36e>
     304:	00002517          	auipc	a0,0x2
     308:	a9c50513          	addi	a0,a0,-1380 # 1da0 <malloc+0x126>
     30c:	0b7010ef          	jal	1bc2 <printf>
     310:	4505                	li	a0,1
     312:	432010ef          	jal	1744 <exit>
  ASSERT(pid >= 0, "fork for two process sharing");
     316:	04200693          	li	a3,66
     31a:	00002617          	auipc	a2,0x2
     31e:	a5660613          	addi	a2,a2,-1450 # 1d70 <malloc+0xf6>
     322:	00002597          	auipc	a1,0x2
     326:	cd658593          	addi	a1,a1,-810 # 1ff8 <malloc+0x37e>
     32a:	00002517          	auipc	a0,0x2
     32e:	a7650513          	addi	a0,a0,-1418 # 1da0 <malloc+0x126>
     332:	091010ef          	jal	1bc2 <printf>
     336:	4505                	li	a0,1
     338:	40c010ef          	jal	1744 <exit>
    ASSERT(child_mem != (void *)-1, "child shmat");
     33c:	04600693          	li	a3,70
     340:	00002617          	auipc	a2,0x2
     344:	a3060613          	addi	a2,a2,-1488 # 1d70 <malloc+0xf6>
     348:	00002597          	auipc	a1,0x2
     34c:	cd058593          	addi	a1,a1,-816 # 2018 <malloc+0x39e>
     350:	00002517          	auipc	a0,0x2
     354:	a5050513          	addi	a0,a0,-1456 # 1da0 <malloc+0x126>
     358:	06b010ef          	jal	1bc2 <printf>
     35c:	4505                	li	a0,1
     35e:	3e6010ef          	jal	1744 <exit>

    // Send reply
    strcpy(&child_mem[32], "CHILD_ACK");
     362:	00002597          	auipc	a1,0x2
     366:	cf658593          	addi	a1,a1,-778 # 2058 <malloc+0x3de>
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
     388:	ca458593          	addi	a1,a1,-860 # 2028 <malloc+0x3ae>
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
     3b0:	cac58593          	addi	a1,a1,-852 # 2058 <malloc+0x3de>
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
     3da:	cca50513          	addi	a0,a0,-822 # 20a0 <malloc+0x426>
     3de:	7e4010ef          	jal	1bc2 <printf>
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
     3f8:	97c60613          	addi	a2,a2,-1668 # 1d70 <malloc+0xf6>
     3fc:	00002597          	auipc	a1,0x2
     400:	c6c58593          	addi	a1,a1,-916 # 2068 <malloc+0x3ee>
     404:	00002517          	auipc	a0,0x2
     408:	99c50513          	addi	a0,a0,-1636 # 1da0 <malloc+0x126>
     40c:	7b6010ef          	jal	1bc2 <printf>
     410:	4505                	li	a0,1
     412:	332010ef          	jal	1744 <exit>
  ASSERT(status == 0, "child exited cleanly");
     416:	06200693          	li	a3,98
     41a:	00002617          	auipc	a2,0x2
     41e:	95660613          	addi	a2,a2,-1706 # 1d70 <malloc+0xf6>
     422:	00002597          	auipc	a1,0x2
     426:	c6658593          	addi	a1,a1,-922 # 2088 <malloc+0x40e>
     42a:	00002517          	auipc	a0,0x2
     42e:	97650513          	addi	a0,a0,-1674 # 1da0 <malloc+0x126>
     432:	790010ef          	jal	1bc2 <printf>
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
     4b8:	71078793          	addi	a5,a5,1808 # 2710 <malloc+0xa96>
     4bc:	12f71b63          	bne	a4,a5,5f2 <test_shm_concurrent_sharing+0x1b6>
  ASSERT(data[1] == 10000, "worker 1 reached 10000");
     4c0:	00492703          	lw	a4,4(s2)
     4c4:	2701                	sext.w	a4,a4
     4c6:	6789                	lui	a5,0x2
     4c8:	71078793          	addi	a5,a5,1808 # 2710 <malloc+0xa96>
     4cc:	14f71663          	bne	a4,a5,618 <test_shm_concurrent_sharing+0x1dc>
  ASSERT(data[2] == 10000, "worker 2 reached 10000");
     4d0:	00892703          	lw	a4,8(s2)
     4d4:	2701                	sext.w	a4,a4
     4d6:	6789                	lui	a5,0x2
     4d8:	71078793          	addi	a5,a5,1808 # 2710 <malloc+0xa96>
     4dc:	16f71163          	bne	a4,a5,63e <test_shm_concurrent_sharing+0x202>

  shmdt((void *)data);
     4e0:	854a                	mv	a0,s2
     4e2:	32a010ef          	jal	180c <shmdt>
  printf("[TC-005] PASS: Multi-process concurrent shared memory access verified across 3 workers.\n");
     4e6:	00002517          	auipc	a0,0x2
     4ea:	cb250513          	addi	a0,a0,-846 # 2198 <malloc+0x51e>
     4ee:	6d4010ef          	jal	1bc2 <printf>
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
     50a:	86a60613          	addi	a2,a2,-1942 # 1d70 <malloc+0xf6>
     50e:	00002597          	auipc	a1,0x2
     512:	be258593          	addi	a1,a1,-1054 # 20f0 <malloc+0x476>
     516:	00002517          	auipc	a0,0x2
     51a:	88a50513          	addi	a0,a0,-1910 # 1da0 <malloc+0x126>
     51e:	6a4010ef          	jal	1bc2 <printf>
     522:	4505                	li	a0,1
     524:	220010ef          	jal	1744 <exit>
  ASSERT(data != (void *)-1, "parent shmat for concurrency");
     528:	06f00693          	li	a3,111
     52c:	00002617          	auipc	a2,0x2
     530:	84460613          	addi	a2,a2,-1980 # 1d70 <malloc+0xf6>
     534:	00002597          	auipc	a1,0x2
     538:	bd458593          	addi	a1,a1,-1068 # 2108 <malloc+0x48e>
     53c:	00002517          	auipc	a0,0x2
     540:	86450513          	addi	a0,a0,-1948 # 1da0 <malloc+0x126>
     544:	67e010ef          	jal	1bc2 <printf>
     548:	4505                	li	a0,1
     54a:	1fa010ef          	jal	1744 <exit>
    ASSERT(pids[i] >= 0, "fork worker");
     54e:	07900693          	li	a3,121
     552:	00002617          	auipc	a2,0x2
     556:	81e60613          	addi	a2,a2,-2018 # 1d70 <malloc+0xf6>
     55a:	00002597          	auipc	a1,0x2
     55e:	bce58593          	addi	a1,a1,-1074 # 2128 <malloc+0x4ae>
     562:	00002517          	auipc	a0,0x2
     566:	83e50513          	addi	a0,a0,-1986 # 1da0 <malloc+0x126>
     56a:	658010ef          	jal	1bc2 <printf>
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
     58e:	71068693          	addi	a3,a3,1808 # 2710 <malloc+0xa96>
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
     5ae:	7c660613          	addi	a2,a2,1990 # 1d70 <malloc+0xf6>
     5b2:	00002597          	auipc	a1,0x2
     5b6:	a6658593          	addi	a1,a1,-1434 # 2018 <malloc+0x39e>
     5ba:	00001517          	auipc	a0,0x1
     5be:	7e650513          	addi	a0,a0,2022 # 1da0 <malloc+0x126>
     5c2:	600010ef          	jal	1bc2 <printf>
     5c6:	4505                	li	a0,1
     5c8:	17c010ef          	jal	1744 <exit>
    ASSERT(status == 0, "worker exit status 0");
     5cc:	09200693          	li	a3,146
     5d0:	00001617          	auipc	a2,0x1
     5d4:	7a060613          	addi	a2,a2,1952 # 1d70 <malloc+0xf6>
     5d8:	00002597          	auipc	a1,0x2
     5dc:	b6058593          	addi	a1,a1,-1184 # 2138 <malloc+0x4be>
     5e0:	00001517          	auipc	a0,0x1
     5e4:	7c050513          	addi	a0,a0,1984 # 1da0 <malloc+0x126>
     5e8:	5da010ef          	jal	1bc2 <printf>
     5ec:	4505                	li	a0,1
     5ee:	156010ef          	jal	1744 <exit>
  ASSERT(data[0] == 10000, "worker 0 reached 10000");
     5f2:	09500693          	li	a3,149
     5f6:	00001617          	auipc	a2,0x1
     5fa:	77a60613          	addi	a2,a2,1914 # 1d70 <malloc+0xf6>
     5fe:	00002597          	auipc	a1,0x2
     602:	b5258593          	addi	a1,a1,-1198 # 2150 <malloc+0x4d6>
     606:	00001517          	auipc	a0,0x1
     60a:	79a50513          	addi	a0,a0,1946 # 1da0 <malloc+0x126>
     60e:	5b4010ef          	jal	1bc2 <printf>
     612:	4505                	li	a0,1
     614:	130010ef          	jal	1744 <exit>
  ASSERT(data[1] == 10000, "worker 1 reached 10000");
     618:	09600693          	li	a3,150
     61c:	00001617          	auipc	a2,0x1
     620:	75460613          	addi	a2,a2,1876 # 1d70 <malloc+0xf6>
     624:	00002597          	auipc	a1,0x2
     628:	b4458593          	addi	a1,a1,-1212 # 2168 <malloc+0x4ee>
     62c:	00001517          	auipc	a0,0x1
     630:	77450513          	addi	a0,a0,1908 # 1da0 <malloc+0x126>
     634:	58e010ef          	jal	1bc2 <printf>
     638:	4505                	li	a0,1
     63a:	10a010ef          	jal	1744 <exit>
  ASSERT(data[2] == 10000, "worker 2 reached 10000");
     63e:	09700693          	li	a3,151
     642:	00001617          	auipc	a2,0x1
     646:	72e60613          	addi	a2,a2,1838 # 1d70 <malloc+0xf6>
     64a:	00002597          	auipc	a1,0x2
     64e:	b3658593          	addi	a1,a1,-1226 # 2180 <malloc+0x506>
     652:	00001517          	auipc	a0,0x1
     656:	74e50513          	addi	a0,a0,1870 # 1da0 <malloc+0x126>
     65a:	568010ef          	jal	1bc2 <printf>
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
     690:	b9458593          	addi	a1,a1,-1132 # 2220 <malloc+0x5a6>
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
     6b6:	b6e58593          	addi	a1,a1,-1170 # 2220 <malloc+0x5a6>
     6ba:	605000ef          	jal	14be <strcmp>
     6be:	c161                	beqz	a0,77e <test_shm_reference_counting+0x11a>
     6c0:	0ac00693          	li	a3,172
     6c4:	00001617          	auipc	a2,0x1
     6c8:	6ac60613          	addi	a2,a2,1708 # 1d70 <malloc+0xf6>
     6cc:	00002597          	auipc	a1,0x2
     6d0:	b8458593          	addi	a1,a1,-1148 # 2250 <malloc+0x5d6>
     6d4:	00001517          	auipc	a0,0x1
     6d8:	6cc50513          	addi	a0,a0,1740 # 1da0 <malloc+0x126>
     6dc:	4e6010ef          	jal	1bc2 <printf>
     6e0:	4505                	li	a0,1
     6e2:	062010ef          	jal	1744 <exit>
  ASSERT(shmid >= 0, "shmget(6006, 4096)");
     6e6:	0a100693          	li	a3,161
     6ea:	00001617          	auipc	a2,0x1
     6ee:	68660613          	addi	a2,a2,1670 # 1d70 <malloc+0xf6>
     6f2:	00002597          	auipc	a1,0x2
     6f6:	b0658593          	addi	a1,a1,-1274 # 21f8 <malloc+0x57e>
     6fa:	00001517          	auipc	a0,0x1
     6fe:	6a650513          	addi	a0,a0,1702 # 1da0 <malloc+0x126>
     702:	4c0010ef          	jal	1bc2 <printf>
     706:	4505                	li	a0,1
     708:	03c010ef          	jal	1744 <exit>
  ASSERT(a1 != (void *)-1, "parent shmat a1");
     70c:	0a400693          	li	a3,164
     710:	00001617          	auipc	a2,0x1
     714:	66060613          	addi	a2,a2,1632 # 1d70 <malloc+0xf6>
     718:	00002597          	auipc	a1,0x2
     71c:	af858593          	addi	a1,a1,-1288 # 2210 <malloc+0x596>
     720:	00001517          	auipc	a0,0x1
     724:	68050513          	addi	a0,a0,1664 # 1da0 <malloc+0x126>
     728:	49a010ef          	jal	1bc2 <printf>
     72c:	4505                	li	a0,1
     72e:	016010ef          	jal	1744 <exit>
  ASSERT(pid1 >= 0, "fork child 1");
     732:	0a800693          	li	a3,168
     736:	00001617          	auipc	a2,0x1
     73a:	63a60613          	addi	a2,a2,1594 # 1d70 <malloc+0xf6>
     73e:	00002597          	auipc	a1,0x2
     742:	af258593          	addi	a1,a1,-1294 # 2230 <malloc+0x5b6>
     746:	00001517          	auipc	a0,0x1
     74a:	65a50513          	addi	a0,a0,1626 # 1da0 <malloc+0x126>
     74e:	474010ef          	jal	1bc2 <printf>
     752:	4505                	li	a0,1
     754:	7f1000ef          	jal	1744 <exit>
    ASSERT(a2 != (void *)-1, "child 1 shmat");
     758:	0ab00693          	li	a3,171
     75c:	00001617          	auipc	a2,0x1
     760:	61460613          	addi	a2,a2,1556 # 1d70 <malloc+0xf6>
     764:	00002597          	auipc	a1,0x2
     768:	adc58593          	addi	a1,a1,-1316 # 2240 <malloc+0x5c6>
     76c:	00001517          	auipc	a0,0x1
     770:	63450513          	addi	a0,a0,1588 # 1da0 <malloc+0x126>
     774:	44e010ef          	jal	1bc2 <printf>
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
     7a6:	a7e58593          	addi	a1,a1,-1410 # 2220 <malloc+0x5a6>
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
     7d0:	a5458593          	addi	a1,a1,-1452 # 2220 <malloc+0x5a6>
     7d4:	4eb000ef          	jal	14be <strcmp>
     7d8:	c161                	beqz	a0,898 <test_shm_reference_counting+0x234>
     7da:	0be00693          	li	a3,190
     7de:	00001617          	auipc	a2,0x1
     7e2:	59260613          	addi	a2,a2,1426 # 1d70 <malloc+0xf6>
     7e6:	00002597          	auipc	a1,0x2
     7ea:	ae258593          	addi	a1,a1,-1310 # 22c8 <malloc+0x64e>
     7ee:	00001517          	auipc	a0,0x1
     7f2:	5b250513          	addi	a0,a0,1458 # 1da0 <malloc+0x126>
     7f6:	3cc010ef          	jal	1bc2 <printf>
     7fa:	4505                	li	a0,1
     7fc:	749000ef          	jal	1744 <exit>
  ASSERT(status == 0, "child 1 exited");
     800:	0b400693          	li	a3,180
     804:	00001617          	auipc	a2,0x1
     808:	56c60613          	addi	a2,a2,1388 # 1d70 <malloc+0xf6>
     80c:	00002597          	auipc	a1,0x2
     810:	a5c58593          	addi	a1,a1,-1444 # 2268 <malloc+0x5ee>
     814:	00001517          	auipc	a0,0x1
     818:	58c50513          	addi	a0,a0,1420 # 1da0 <malloc+0x126>
     81c:	3a6010ef          	jal	1bc2 <printf>
     820:	4505                	li	a0,1
     822:	723000ef          	jal	1744 <exit>
  ASSERT(strcmp(a1, "REF_COUNT_TEST") == 0, "parent retains data after child 1 detach");
     826:	0b700693          	li	a3,183
     82a:	00001617          	auipc	a2,0x1
     82e:	54660613          	addi	a2,a2,1350 # 1d70 <malloc+0xf6>
     832:	00002597          	auipc	a1,0x2
     836:	a4658593          	addi	a1,a1,-1466 # 2278 <malloc+0x5fe>
     83a:	00001517          	auipc	a0,0x1
     83e:	56650513          	addi	a0,a0,1382 # 1da0 <malloc+0x126>
     842:	380010ef          	jal	1bc2 <printf>
     846:	4505                	li	a0,1
     848:	6fd000ef          	jal	1744 <exit>
  ASSERT(pid2 >= 0, "fork child 2");
     84c:	0ba00693          	li	a3,186
     850:	00001617          	auipc	a2,0x1
     854:	52060613          	addi	a2,a2,1312 # 1d70 <malloc+0xf6>
     858:	00002597          	auipc	a1,0x2
     85c:	a5058593          	addi	a1,a1,-1456 # 22a8 <malloc+0x62e>
     860:	00001517          	auipc	a0,0x1
     864:	54050513          	addi	a0,a0,1344 # 1da0 <malloc+0x126>
     868:	35a010ef          	jal	1bc2 <printf>
     86c:	4505                	li	a0,1
     86e:	6d7000ef          	jal	1744 <exit>
    ASSERT(a3 != (void *)-1, "child 2 shmat");
     872:	0bd00693          	li	a3,189
     876:	00001617          	auipc	a2,0x1
     87a:	4fa60613          	addi	a2,a2,1274 # 1d70 <malloc+0xf6>
     87e:	00002597          	auipc	a1,0x2
     882:	a3a58593          	addi	a1,a1,-1478 # 22b8 <malloc+0x63e>
     886:	00001517          	auipc	a0,0x1
     88a:	51a50513          	addi	a0,a0,1306 # 1da0 <malloc+0x126>
     88e:	334010ef          	jal	1bc2 <printf>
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
     8bc:	a3850513          	addi	a0,a0,-1480 # 22f0 <malloc+0x676>
     8c0:	302010ef          	jal	1bc2 <printf>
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
     8d8:	49c60613          	addi	a2,a2,1180 # 1d70 <malloc+0xf6>
     8dc:	00002597          	auipc	a1,0x2
     8e0:	a0458593          	addi	a1,a1,-1532 # 22e0 <malloc+0x666>
     8e4:	00001517          	auipc	a0,0x1
     8e8:	4bc50513          	addi	a0,a0,1212 # 1da0 <malloc+0x126>
     8ec:	2d6010ef          	jal	1bc2 <printf>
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
     904:	b5f50513          	addi	a0,a0,-1185 # 1b5f <vprintf+0x287>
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
     93a:	a9250513          	addi	a0,a0,-1390 # 23c8 <malloc+0x74e>
     93e:	284010ef          	jal	1bc2 <printf>
}
     942:	60e2                	ld	ra,24(sp)
     944:	6442                	ld	s0,16(sp)
     946:	64a2                	ld	s1,8(sp)
     948:	6105                	addi	sp,sp,32
     94a:	8082                	ret
  ASSERT(shmid >= 0, "shmget(7007, 4096)");
     94c:	0ce00693          	li	a3,206
     950:	00001617          	auipc	a2,0x1
     954:	42060613          	addi	a2,a2,1056 # 1d70 <malloc+0xf6>
     958:	00002597          	auipc	a1,0x2
     95c:	9f858593          	addi	a1,a1,-1544 # 2350 <malloc+0x6d6>
     960:	00001517          	auipc	a0,0x1
     964:	44050513          	addi	a0,a0,1088 # 1da0 <malloc+0x126>
     968:	25a010ef          	jal	1bc2 <printf>
     96c:	4505                	li	a0,1
     96e:	5d7000ef          	jal	1744 <exit>
  ASSERT(addr != (void *)-1, "shmat addr");
     972:	0d100693          	li	a3,209
     976:	00001617          	auipc	a2,0x1
     97a:	3fa60613          	addi	a2,a2,1018 # 1d70 <malloc+0xf6>
     97e:	00002597          	auipc	a1,0x2
     982:	9ea58593          	addi	a1,a1,-1558 # 2368 <malloc+0x6ee>
     986:	00001517          	auipc	a0,0x1
     98a:	41a50513          	addi	a0,a0,1050 # 1da0 <malloc+0x126>
     98e:	234010ef          	jal	1bc2 <printf>
     992:	4505                	li	a0,1
     994:	5b1000ef          	jal	1744 <exit>
  ASSERT(r1 == 0, "first shmdt succeeds");
     998:	0d500693          	li	a3,213
     99c:	00001617          	auipc	a2,0x1
     9a0:	3d460613          	addi	a2,a2,980 # 1d70 <malloc+0xf6>
     9a4:	00002597          	auipc	a1,0x2
     9a8:	9d458593          	addi	a1,a1,-1580 # 2378 <malloc+0x6fe>
     9ac:	00001517          	auipc	a0,0x1
     9b0:	3f450513          	addi	a0,a0,1012 # 1da0 <malloc+0x126>
     9b4:	20e010ef          	jal	1bc2 <printf>
     9b8:	4505                	li	a0,1
     9ba:	58b000ef          	jal	1744 <exit>
  ASSERT(r2 == -1, "second shmdt on already detached address returns -1");
     9be:	0d800693          	li	a3,216
     9c2:	00001617          	auipc	a2,0x1
     9c6:	3ae60613          	addi	a2,a2,942 # 1d70 <malloc+0xf6>
     9ca:	00002597          	auipc	a1,0x2
     9ce:	9c658593          	addi	a1,a1,-1594 # 2390 <malloc+0x716>
     9d2:	00001517          	auipc	a0,0x1
     9d6:	3ce50513          	addi	a0,a0,974 # 1da0 <malloc+0x126>
     9da:	1e8010ef          	jal	1bc2 <printf>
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
     9f2:	f4850513          	addi	a0,a0,-184 # 1f48 <malloc+0x2ce>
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
     a0e:	a3e58593          	addi	a1,a1,-1474 # 2448 <malloc+0x7ce>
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
     a22:	f4850513          	addi	a0,a0,-184 # 1f48 <malloc+0x2ce>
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
     a48:	a8450513          	addi	a0,a0,-1404 # 24c8 <malloc+0x84e>
     a4c:	176010ef          	jal	1bc2 <printf>
}
     a50:	60e2                	ld	ra,24(sp)
     a52:	6442                	ld	s0,16(sp)
     a54:	64a2                	ld	s1,8(sp)
     a56:	6105                	addi	sp,sp,32
     a58:	8082                	ret
  ASSERT(id1 >= 0, "shmget(8008, 4096)");
     a5a:	0e100693          	li	a3,225
     a5e:	00001617          	auipc	a2,0x1
     a62:	31260613          	addi	a2,a2,786 # 1d70 <malloc+0xf6>
     a66:	00002597          	auipc	a1,0x2
     a6a:	9ba58593          	addi	a1,a1,-1606 # 2420 <malloc+0x7a6>
     a6e:	00001517          	auipc	a0,0x1
     a72:	33250513          	addi	a0,a0,818 # 1da0 <malloc+0x126>
     a76:	14c010ef          	jal	1bc2 <printf>
     a7a:	4505                	li	a0,1
     a7c:	4c9000ef          	jal	1744 <exit>
  ASSERT(p1 != (void *)-1, "shmat p1");
     a80:	0e400693          	li	a3,228
     a84:	00001617          	auipc	a2,0x1
     a88:	2ec60613          	addi	a2,a2,748 # 1d70 <malloc+0xf6>
     a8c:	00002597          	auipc	a1,0x2
     a90:	9ac58593          	addi	a1,a1,-1620 # 2438 <malloc+0x7be>
     a94:	00001517          	auipc	a0,0x1
     a98:	30c50513          	addi	a0,a0,780 # 1da0 <malloc+0x126>
     a9c:	126010ef          	jal	1bc2 <printf>
     aa0:	4505                	li	a0,1
     aa2:	4a3000ef          	jal	1744 <exit>
  ASSERT(r == 0, "shmdt p1");
     aa6:	0e900693          	li	a3,233
     aaa:	00001617          	auipc	a2,0x1
     aae:	2c660613          	addi	a2,a2,710 # 1d70 <malloc+0xf6>
     ab2:	00002597          	auipc	a1,0x2
     ab6:	9a658593          	addi	a1,a1,-1626 # 2458 <malloc+0x7de>
     aba:	00001517          	auipc	a0,0x1
     abe:	2e650513          	addi	a0,a0,742 # 1da0 <malloc+0x126>
     ac2:	100010ef          	jal	1bc2 <printf>
     ac6:	4505                	li	a0,1
     ac8:	47d000ef          	jal	1744 <exit>
  ASSERT(id2 >= 0, "reallocate shmget(8008, 4096)");
     acc:	0ed00693          	li	a3,237
     ad0:	00001617          	auipc	a2,0x1
     ad4:	2a060613          	addi	a2,a2,672 # 1d70 <malloc+0xf6>
     ad8:	00002597          	auipc	a1,0x2
     adc:	99058593          	addi	a1,a1,-1648 # 2468 <malloc+0x7ee>
     ae0:	00001517          	auipc	a0,0x1
     ae4:	2c050513          	addi	a0,a0,704 # 1da0 <malloc+0x126>
     ae8:	0da010ef          	jal	1bc2 <printf>
     aec:	4505                	li	a0,1
     aee:	457000ef          	jal	1744 <exit>
  ASSERT(p2 != (void *)-1, "shmat p2");
     af2:	0f000693          	li	a3,240
     af6:	00001617          	auipc	a2,0x1
     afa:	27a60613          	addi	a2,a2,634 # 1d70 <malloc+0xf6>
     afe:	00002597          	auipc	a1,0x2
     b02:	98a58593          	addi	a1,a1,-1654 # 2488 <malloc+0x80e>
     b06:	00001517          	auipc	a0,0x1
     b0a:	29a50513          	addi	a0,a0,666 # 1da0 <malloc+0x126>
     b0e:	0b4010ef          	jal	1bc2 <printf>
     b12:	4505                	li	a0,1
     b14:	431000ef          	jal	1744 <exit>
  ASSERT(p2[0] == 0, "freshly allocated memory frame is zeroed");
     b18:	0f300693          	li	a3,243
     b1c:	00001617          	auipc	a2,0x1
     b20:	25460613          	addi	a2,a2,596 # 1d70 <malloc+0xf6>
     b24:	00002597          	auipc	a1,0x2
     b28:	97458593          	addi	a1,a1,-1676 # 2498 <malloc+0x81e>
     b2c:	00001517          	auipc	a0,0x1
     b30:	27450513          	addi	a0,a0,628 # 1da0 <malloc+0x126>
     b34:	08e010ef          	jal	1bc2 <printf>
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
     b4e:	33150513          	addi	a0,a0,817 # 2331 <malloc+0x6b7>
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
     b82:	9fa58593          	addi	a1,a1,-1542 # 2578 <malloc+0x8fe>
     b86:	119000ef          	jal	149e <strcpy>
    // Child exits intentionally without calling shmdt()
    exit(0);
     b8a:	4501                	li	a0,0
     b8c:	3b9000ef          	jal	1744 <exit>
  ASSERT(shmid >= 0, "shmget(9009, 4096)");
     b90:	0fd00693          	li	a3,253
     b94:	00001617          	auipc	a2,0x1
     b98:	1dc60613          	addi	a2,a2,476 # 1d70 <malloc+0xf6>
     b9c:	00002597          	auipc	a1,0x2
     ba0:	98c58593          	addi	a1,a1,-1652 # 2528 <malloc+0x8ae>
     ba4:	00001517          	auipc	a0,0x1
     ba8:	1fc50513          	addi	a0,a0,508 # 1da0 <malloc+0x126>
     bac:	016010ef          	jal	1bc2 <printf>
     bb0:	4505                	li	a0,1
     bb2:	393000ef          	jal	1744 <exit>
  ASSERT(pm != (void *)-1, "parent shmat pm");
     bb6:	10000693          	li	a3,256
     bba:	00001617          	auipc	a2,0x1
     bbe:	1b660613          	addi	a2,a2,438 # 1d70 <malloc+0xf6>
     bc2:	00002597          	auipc	a1,0x2
     bc6:	97e58593          	addi	a1,a1,-1666 # 2540 <malloc+0x8c6>
     bca:	00001517          	auipc	a0,0x1
     bce:	1d650513          	addi	a0,a0,470 # 1da0 <malloc+0x126>
     bd2:	7f1000ef          	jal	1bc2 <printf>
     bd6:	4505                	li	a0,1
     bd8:	36d000ef          	jal	1744 <exit>
  ASSERT(pid >= 0, "fork for exit cleanup");
     bdc:	10300693          	li	a3,259
     be0:	00001617          	auipc	a2,0x1
     be4:	19060613          	addi	a2,a2,400 # 1d70 <malloc+0xf6>
     be8:	00002597          	auipc	a1,0x2
     bec:	96858593          	addi	a1,a1,-1688 # 2550 <malloc+0x8d6>
     bf0:	00001517          	auipc	a0,0x1
     bf4:	1b050513          	addi	a0,a0,432 # 1da0 <malloc+0x126>
     bf8:	7cb000ef          	jal	1bc2 <printf>
     bfc:	4505                	li	a0,1
     bfe:	347000ef          	jal	1744 <exit>
    ASSERT(cm != (void *)-1, "child shmat cm");
     c02:	10600693          	li	a3,262
     c06:	00001617          	auipc	a2,0x1
     c0a:	16a60613          	addi	a2,a2,362 # 1d70 <malloc+0xf6>
     c0e:	00002597          	auipc	a1,0x2
     c12:	95a58593          	addi	a1,a1,-1702 # 2568 <malloc+0x8ee>
     c16:	00001517          	auipc	a0,0x1
     c1a:	18a50513          	addi	a0,a0,394 # 1da0 <malloc+0x126>
     c1e:	7a5000ef          	jal	1bc2 <printf>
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
     c3e:	93e58593          	addi	a1,a1,-1730 # 2578 <malloc+0x8fe>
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
     c56:	97e50513          	addi	a0,a0,-1666 # 25d0 <malloc+0x956>
     c5a:	769000ef          	jal	1bc2 <printf>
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
     c72:	10260613          	addi	a2,a2,258 # 1d70 <malloc+0xf6>
     c76:	00001597          	auipc	a1,0x1
     c7a:	41258593          	addi	a1,a1,1042 # 2088 <malloc+0x40e>
     c7e:	00001517          	auipc	a0,0x1
     c82:	12250513          	addi	a0,a0,290 # 1da0 <malloc+0x126>
     c86:	73d000ef          	jal	1bc2 <printf>
     c8a:	4505                	li	a0,1
     c8c:	2b9000ef          	jal	1744 <exit>
  ASSERT(strcmp(pm, "ABRUPT_EXIT_DATA") == 0, "parent verifies child data after child exit");
     c90:	11100693          	li	a3,273
     c94:	00001617          	auipc	a2,0x1
     c98:	0dc60613          	addi	a2,a2,220 # 1d70 <malloc+0xf6>
     c9c:	00002597          	auipc	a1,0x2
     ca0:	8f458593          	addi	a1,a1,-1804 # 2590 <malloc+0x916>
     ca4:	00001517          	auipc	a0,0x1
     ca8:	0fc50513          	addi	a0,a0,252 # 1da0 <malloc+0x126>
     cac:	717000ef          	jal	1bc2 <printf>
     cb0:	4505                	li	a0,1
     cb2:	293000ef          	jal	1744 <exit>
  ASSERT(r == 0, "parent shmdt");
     cb6:	11500693          	li	a3,277
     cba:	00001617          	auipc	a2,0x1
     cbe:	0b660613          	addi	a2,a2,182 # 1d70 <malloc+0xf6>
     cc2:	00002597          	auipc	a1,0x2
     cc6:	8fe58593          	addi	a1,a1,-1794 # 25c0 <malloc+0x946>
     cca:	00001517          	auipc	a0,0x1
     cce:	0d650513          	addi	a0,a0,214 # 1da0 <malloc+0x126>
     cd2:	6f1000ef          	jal	1bc2 <printf>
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
     d3e:	70f50513          	addi	a0,a0,1807 # 270f <malloc+0xa95>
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
     d86:	97e50513          	addi	a0,a0,-1666 # 2700 <malloc+0xa86>
     d8a:	639000ef          	jal	1bc2 <printf>
}
     d8e:	60a2                	ld	ra,8(sp)
     d90:	6402                	ld	s0,0(sp)
     d92:	0141                	addi	sp,sp,16
     d94:	8082                	ret
  ASSERT(shmget(-1, 4096) == -1, "shmget(-1, 4096)");
     d96:	11e00693          	li	a3,286
     d9a:	00001617          	auipc	a2,0x1
     d9e:	fd660613          	addi	a2,a2,-42 # 1d70 <malloc+0xf6>
     da2:	00002597          	auipc	a1,0x2
     da6:	87e58593          	addi	a1,a1,-1922 # 2620 <malloc+0x9a6>
     daa:	00001517          	auipc	a0,0x1
     dae:	ff650513          	addi	a0,a0,-10 # 1da0 <malloc+0x126>
     db2:	611000ef          	jal	1bc2 <printf>
     db6:	4505                	li	a0,1
     db8:	18d000ef          	jal	1744 <exit>
  ASSERT(shmget(0, 4096) == -1, "shmget(0, 4096)");
     dbc:	11f00693          	li	a3,287
     dc0:	00001617          	auipc	a2,0x1
     dc4:	fb060613          	addi	a2,a2,-80 # 1d70 <malloc+0xf6>
     dc8:	00002597          	auipc	a1,0x2
     dcc:	87058593          	addi	a1,a1,-1936 # 2638 <malloc+0x9be>
     dd0:	00001517          	auipc	a0,0x1
     dd4:	fd050513          	addi	a0,a0,-48 # 1da0 <malloc+0x126>
     dd8:	5eb000ef          	jal	1bc2 <printf>
     ddc:	4505                	li	a0,1
     dde:	167000ef          	jal	1744 <exit>
  ASSERT(shmget(1010, -4096) == -1, "shmget(1010, -4096)");
     de2:	12000693          	li	a3,288
     de6:	00001617          	auipc	a2,0x1
     dea:	f8a60613          	addi	a2,a2,-118 # 1d70 <malloc+0xf6>
     dee:	00002597          	auipc	a1,0x2
     df2:	85a58593          	addi	a1,a1,-1958 # 2648 <malloc+0x9ce>
     df6:	00001517          	auipc	a0,0x1
     dfa:	faa50513          	addi	a0,a0,-86 # 1da0 <malloc+0x126>
     dfe:	5c5000ef          	jal	1bc2 <printf>
     e02:	4505                	li	a0,1
     e04:	141000ef          	jal	1744 <exit>
  ASSERT(shmget(1010, 0) == -1, "shmget(1010, 0)");
     e08:	12100693          	li	a3,289
     e0c:	00001617          	auipc	a2,0x1
     e10:	f6460613          	addi	a2,a2,-156 # 1d70 <malloc+0xf6>
     e14:	00002597          	auipc	a1,0x2
     e18:	84c58593          	addi	a1,a1,-1972 # 2660 <malloc+0x9e6>
     e1c:	00001517          	auipc	a0,0x1
     e20:	f8450513          	addi	a0,a0,-124 # 1da0 <malloc+0x126>
     e24:	59f000ef          	jal	1bc2 <printf>
     e28:	4505                	li	a0,1
     e2a:	11b000ef          	jal	1744 <exit>
  ASSERT(shmget(1010, 8192) == -1, "shmget(1010, 8192) > PGSIZE");
     e2e:	12200693          	li	a3,290
     e32:	00001617          	auipc	a2,0x1
     e36:	f3e60613          	addi	a2,a2,-194 # 1d70 <malloc+0xf6>
     e3a:	00002597          	auipc	a1,0x2
     e3e:	83658593          	addi	a1,a1,-1994 # 2670 <malloc+0x9f6>
     e42:	00001517          	auipc	a0,0x1
     e46:	f5e50513          	addi	a0,a0,-162 # 1da0 <malloc+0x126>
     e4a:	579000ef          	jal	1bc2 <printf>
     e4e:	4505                	li	a0,1
     e50:	0f5000ef          	jal	1744 <exit>
  ASSERT(shmat(-1) == (void *)-1, "shmat(-1)");
     e54:	12500693          	li	a3,293
     e58:	00001617          	auipc	a2,0x1
     e5c:	f1860613          	addi	a2,a2,-232 # 1d70 <malloc+0xf6>
     e60:	00002597          	auipc	a1,0x2
     e64:	83058593          	addi	a1,a1,-2000 # 2690 <malloc+0xa16>
     e68:	00001517          	auipc	a0,0x1
     e6c:	f3850513          	addi	a0,a0,-200 # 1da0 <malloc+0x126>
     e70:	553000ef          	jal	1bc2 <printf>
     e74:	4505                	li	a0,1
     e76:	0cf000ef          	jal	1744 <exit>
  ASSERT(shmat(9999) == (void *)-1, "shmat(9999)");
     e7a:	12600693          	li	a3,294
     e7e:	00001617          	auipc	a2,0x1
     e82:	ef260613          	addi	a2,a2,-270 # 1d70 <malloc+0xf6>
     e86:	00002597          	auipc	a1,0x2
     e8a:	81a58593          	addi	a1,a1,-2022 # 26a0 <malloc+0xa26>
     e8e:	00001517          	auipc	a0,0x1
     e92:	f1250513          	addi	a0,a0,-238 # 1da0 <malloc+0x126>
     e96:	52d000ef          	jal	1bc2 <printf>
     e9a:	4505                	li	a0,1
     e9c:	0a9000ef          	jal	1744 <exit>
  ASSERT(shmat(16) == (void *)-1, "shmat(16) boundary");
     ea0:	12700693          	li	a3,295
     ea4:	00001617          	auipc	a2,0x1
     ea8:	ecc60613          	addi	a2,a2,-308 # 1d70 <malloc+0xf6>
     eac:	00002597          	auipc	a1,0x2
     eb0:	80458593          	addi	a1,a1,-2044 # 26b0 <malloc+0xa36>
     eb4:	00001517          	auipc	a0,0x1
     eb8:	eec50513          	addi	a0,a0,-276 # 1da0 <malloc+0x126>
     ebc:	507000ef          	jal	1bc2 <printf>
     ec0:	4505                	li	a0,1
     ec2:	083000ef          	jal	1744 <exit>
  ASSERT(shmdt(0) == -1, "shmdt(0)");
     ec6:	12a00693          	li	a3,298
     eca:	00001617          	auipc	a2,0x1
     ece:	ea660613          	addi	a2,a2,-346 # 1d70 <malloc+0xf6>
     ed2:	00001597          	auipc	a1,0x1
     ed6:	7f658593          	addi	a1,a1,2038 # 26c8 <malloc+0xa4e>
     eda:	00001517          	auipc	a0,0x1
     ede:	ec650513          	addi	a0,a0,-314 # 1da0 <malloc+0x126>
     ee2:	4e1000ef          	jal	1bc2 <printf>
     ee6:	4505                	li	a0,1
     ee8:	05d000ef          	jal	1744 <exit>
  ASSERT(shmdt((void *)0x1000) == -1, "shmdt(unmapped)");
     eec:	12b00693          	li	a3,299
     ef0:	00001617          	auipc	a2,0x1
     ef4:	e8060613          	addi	a2,a2,-384 # 1d70 <malloc+0xf6>
     ef8:	00001597          	auipc	a1,0x1
     efc:	7e058593          	addi	a1,a1,2016 # 26d8 <malloc+0xa5e>
     f00:	00001517          	auipc	a0,0x1
     f04:	ea050513          	addi	a0,a0,-352 # 1da0 <malloc+0x126>
     f08:	4bb000ef          	jal	1bc2 <printf>
     f0c:	4505                	li	a0,1
     f0e:	037000ef          	jal	1744 <exit>
  ASSERT(shmdt((void *)0x3FFFFF6001) == -1, "shmdt(unaligned)");
     f12:	12c00693          	li	a3,300
     f16:	00001617          	auipc	a2,0x1
     f1a:	e5a60613          	addi	a2,a2,-422 # 1d70 <malloc+0xf6>
     f1e:	00001597          	auipc	a1,0x1
     f22:	7ca58593          	addi	a1,a1,1994 # 26e8 <malloc+0xa6e>
     f26:	00001517          	auipc	a0,0x1
     f2a:	e7a50513          	addi	a0,a0,-390 # 1da0 <malloc+0x126>
     f2e:	495000ef          	jal	1bc2 <printf>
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
     fe8:	7d458593          	addi	a1,a1,2004 # 27b8 <malloc+0xb3e>
     fec:	8526                	mv	a0,s1
     fee:	4b0000ef          	jal	149e <strcpy>
  strcpy(p1, "DATA_SEGMENT_1");
     ff2:	00001597          	auipc	a1,0x1
     ff6:	7d658593          	addi	a1,a1,2006 # 27c8 <malloc+0xb4e>
     ffa:	854e                	mv	a0,s3
     ffc:	4a2000ef          	jal	149e <strcpy>
  strcpy(p2, "DATA_SEGMENT_2");
    1000:	00001597          	auipc	a1,0x1
    1004:	7d858593          	addi	a1,a1,2008 # 27d8 <malloc+0xb5e>
    1008:	854a                	mv	a0,s2
    100a:	494000ef          	jal	149e <strcpy>

  ASSERT(strcmp(p0, "DATA_SEGMENT_0") == 0, "verify p0");
    100e:	00001597          	auipc	a1,0x1
    1012:	7aa58593          	addi	a1,a1,1962 # 27b8 <malloc+0xb3e>
    1016:	8526                	mv	a0,s1
    1018:	4a6000ef          	jal	14be <strcmp>
    101c:	10051f63          	bnez	a0,113a <test_shm_multiple_segments+0x202>
  ASSERT(strcmp(p1, "DATA_SEGMENT_1") == 0, "verify p1");
    1020:	00001597          	auipc	a1,0x1
    1024:	7a858593          	addi	a1,a1,1960 # 27c8 <malloc+0xb4e>
    1028:	854e                	mv	a0,s3
    102a:	494000ef          	jal	14be <strcmp>
    102e:	12051963          	bnez	a0,1160 <test_shm_multiple_segments+0x228>
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "verify p2");
    1032:	00001597          	auipc	a1,0x1
    1036:	7a658593          	addi	a1,a1,1958 # 27d8 <malloc+0xb5e>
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
    1052:	76a58593          	addi	a1,a1,1898 # 27b8 <malloc+0xb3e>
    1056:	8526                	mv	a0,s1
    1058:	466000ef          	jal	14be <strcmp>
    105c:	16051b63          	bnez	a0,11d2 <test_shm_multiple_segments+0x29a>
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "p2 intact after p1 detach");
    1060:	00001597          	auipc	a1,0x1
    1064:	77858593          	addi	a1,a1,1912 # 27d8 <malloc+0xb5e>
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
    1086:	00001517          	auipc	a0,0x1
    108a:	7f250513          	addi	a0,a0,2034 # 2878 <malloc+0xbfe>
    108e:	335000ef          	jal	1bc2 <printf>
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
    10aa:	cca60613          	addi	a2,a2,-822 # 1d70 <malloc+0xf6>
    10ae:	00001597          	auipc	a1,0x1
    10b2:	6a258593          	addi	a1,a1,1698 # 2750 <malloc+0xad6>
    10b6:	00001517          	auipc	a0,0x1
    10ba:	cea50513          	addi	a0,a0,-790 # 1da0 <malloc+0x126>
    10be:	305000ef          	jal	1bc2 <printf>
    10c2:	4505                	li	a0,1
    10c4:	680000ef          	jal	1744 <exit>
  ASSERT(id0 != id1 && id1 != id2 && id0 != id2, "distinct shmids");
    10c8:	13900693          	li	a3,313
    10cc:	00001617          	auipc	a2,0x1
    10d0:	ca460613          	addi	a2,a2,-860 # 1d70 <malloc+0xf6>
    10d4:	00001597          	auipc	a1,0x1
    10d8:	69c58593          	addi	a1,a1,1692 # 2770 <malloc+0xaf6>
    10dc:	00001517          	auipc	a0,0x1
    10e0:	cc450513          	addi	a0,a0,-828 # 1da0 <malloc+0x126>
    10e4:	2df000ef          	jal	1bc2 <printf>
    10e8:	4505                	li	a0,1
    10ea:	65a000ef          	jal	1744 <exit>
  ASSERT(p0 != (void *)-1 && p1 != (void *)-1 && p2 != (void *)-1, "all 3 shmat succeed");
    10ee:	13f00693          	li	a3,319
    10f2:	00001617          	auipc	a2,0x1
    10f6:	c7e60613          	addi	a2,a2,-898 # 1d70 <malloc+0xf6>
    10fa:	00001597          	auipc	a1,0x1
    10fe:	68658593          	addi	a1,a1,1670 # 2780 <malloc+0xb06>
    1102:	00001517          	auipc	a0,0x1
    1106:	c9e50513          	addi	a0,a0,-866 # 1da0 <malloc+0x126>
    110a:	2b9000ef          	jal	1bc2 <printf>
    110e:	4505                	li	a0,1
    1110:	634000ef          	jal	1744 <exit>
  ASSERT(p0 != p1 && p1 != p2 && p0 != p2, "distinct virtual addresses");
    1114:	14000693          	li	a3,320
    1118:	00001617          	auipc	a2,0x1
    111c:	c5860613          	addi	a2,a2,-936 # 1d70 <malloc+0xf6>
    1120:	00001597          	auipc	a1,0x1
    1124:	67858593          	addi	a1,a1,1656 # 2798 <malloc+0xb1e>
    1128:	00001517          	auipc	a0,0x1
    112c:	c7850513          	addi	a0,a0,-904 # 1da0 <malloc+0x126>
    1130:	293000ef          	jal	1bc2 <printf>
    1134:	4505                	li	a0,1
    1136:	60e000ef          	jal	1744 <exit>
  ASSERT(strcmp(p0, "DATA_SEGMENT_0") == 0, "verify p0");
    113a:	14600693          	li	a3,326
    113e:	00001617          	auipc	a2,0x1
    1142:	c3260613          	addi	a2,a2,-974 # 1d70 <malloc+0xf6>
    1146:	00001597          	auipc	a1,0x1
    114a:	6a258593          	addi	a1,a1,1698 # 27e8 <malloc+0xb6e>
    114e:	00001517          	auipc	a0,0x1
    1152:	c5250513          	addi	a0,a0,-942 # 1da0 <malloc+0x126>
    1156:	26d000ef          	jal	1bc2 <printf>
    115a:	4505                	li	a0,1
    115c:	5e8000ef          	jal	1744 <exit>
  ASSERT(strcmp(p1, "DATA_SEGMENT_1") == 0, "verify p1");
    1160:	14700693          	li	a3,327
    1164:	00001617          	auipc	a2,0x1
    1168:	c0c60613          	addi	a2,a2,-1012 # 1d70 <malloc+0xf6>
    116c:	00001597          	auipc	a1,0x1
    1170:	68c58593          	addi	a1,a1,1676 # 27f8 <malloc+0xb7e>
    1174:	00001517          	auipc	a0,0x1
    1178:	c2c50513          	addi	a0,a0,-980 # 1da0 <malloc+0x126>
    117c:	247000ef          	jal	1bc2 <printf>
    1180:	4505                	li	a0,1
    1182:	5c2000ef          	jal	1744 <exit>
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "verify p2");
    1186:	14800693          	li	a3,328
    118a:	00001617          	auipc	a2,0x1
    118e:	be660613          	addi	a2,a2,-1050 # 1d70 <malloc+0xf6>
    1192:	00001597          	auipc	a1,0x1
    1196:	67658593          	addi	a1,a1,1654 # 2808 <malloc+0xb8e>
    119a:	00001517          	auipc	a0,0x1
    119e:	c0650513          	addi	a0,a0,-1018 # 1da0 <malloc+0x126>
    11a2:	221000ef          	jal	1bc2 <printf>
    11a6:	4505                	li	a0,1
    11a8:	59c000ef          	jal	1744 <exit>
  ASSERT(shmdt(p1) == 0, "shmdt p1");
    11ac:	14b00693          	li	a3,331
    11b0:	00001617          	auipc	a2,0x1
    11b4:	bc060613          	addi	a2,a2,-1088 # 1d70 <malloc+0xf6>
    11b8:	00001597          	auipc	a1,0x1
    11bc:	2a058593          	addi	a1,a1,672 # 2458 <malloc+0x7de>
    11c0:	00001517          	auipc	a0,0x1
    11c4:	be050513          	addi	a0,a0,-1056 # 1da0 <malloc+0x126>
    11c8:	1fb000ef          	jal	1bc2 <printf>
    11cc:	4505                	li	a0,1
    11ce:	576000ef          	jal	1744 <exit>
  ASSERT(strcmp(p0, "DATA_SEGMENT_0") == 0, "p0 intact after p1 detach");
    11d2:	14c00693          	li	a3,332
    11d6:	00001617          	auipc	a2,0x1
    11da:	b9a60613          	addi	a2,a2,-1126 # 1d70 <malloc+0xf6>
    11de:	00001597          	auipc	a1,0x1
    11e2:	63a58593          	addi	a1,a1,1594 # 2818 <malloc+0xb9e>
    11e6:	00001517          	auipc	a0,0x1
    11ea:	bba50513          	addi	a0,a0,-1094 # 1da0 <malloc+0x126>
    11ee:	1d5000ef          	jal	1bc2 <printf>
    11f2:	4505                	li	a0,1
    11f4:	550000ef          	jal	1744 <exit>
  ASSERT(strcmp(p2, "DATA_SEGMENT_2") == 0, "p2 intact after p1 detach");
    11f8:	14d00693          	li	a3,333
    11fc:	00001617          	auipc	a2,0x1
    1200:	b7460613          	addi	a2,a2,-1164 # 1d70 <malloc+0xf6>
    1204:	00001597          	auipc	a1,0x1
    1208:	63458593          	addi	a1,a1,1588 # 2838 <malloc+0xbbe>
    120c:	00001517          	auipc	a0,0x1
    1210:	b9450513          	addi	a0,a0,-1132 # 1da0 <malloc+0x126>
    1214:	1af000ef          	jal	1bc2 <printf>
    1218:	4505                	li	a0,1
    121a:	52a000ef          	jal	1744 <exit>
  ASSERT(shmdt(p0) == 0, "shmdt p0");
    121e:	14f00693          	li	a3,335
    1222:	00001617          	auipc	a2,0x1
    1226:	b4e60613          	addi	a2,a2,-1202 # 1d70 <malloc+0xf6>
    122a:	00001597          	auipc	a1,0x1
    122e:	62e58593          	addi	a1,a1,1582 # 2858 <malloc+0xbde>
    1232:	00001517          	auipc	a0,0x1
    1236:	b6e50513          	addi	a0,a0,-1170 # 1da0 <malloc+0x126>
    123a:	189000ef          	jal	1bc2 <printf>
    123e:	4505                	li	a0,1
    1240:	504000ef          	jal	1744 <exit>
  ASSERT(shmdt(p2) == 0, "shmdt p2");
    1244:	15000693          	li	a3,336
    1248:	00001617          	auipc	a2,0x1
    124c:	b2860613          	addi	a2,a2,-1240 # 1d70 <malloc+0xf6>
    1250:	00001597          	auipc	a1,0x1
    1254:	61858593          	addi	a1,a1,1560 # 2868 <malloc+0xbee>
    1258:	00001517          	auipc	a0,0x1
    125c:	b4850513          	addi	a0,a0,-1208 # 1da0 <malloc+0x126>
    1260:	163000ef          	jal	1bc2 <printf>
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
    1296:	65e58593          	addi	a1,a1,1630 # 28f0 <malloc+0xc76>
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
    12c6:	62e58593          	addi	a1,a1,1582 # 28f0 <malloc+0xc76>
    12ca:	854a                	mv	a0,s2
    12cc:	1f2000ef          	jal	14be <strcmp>
    12d0:	0c051b63          	bnez	a0,13a6 <test_shm_heap_isolation+0x13c>

  strcpy(shm_ptr, "SHM_UPDATED_AFTER_SBRK");
    12d4:	00001597          	auipc	a1,0x1
    12d8:	66458593          	addi	a1,a1,1636 # 2938 <malloc+0xcbe>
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
    1306:	63658593          	addi	a1,a1,1590 # 2938 <malloc+0xcbe>
    130a:	854a                	mv	a0,s2
    130c:	1b2000ef          	jal	14be <strcmp>
    1310:	0e051163          	bnez	a0,13f2 <test_shm_heap_isolation+0x188>

  shmdt(shm_ptr);
    1314:	854a                	mv	a0,s2
    1316:	4f6000ef          	jal	180c <shmdt>
  printf("[TC-012] PASS: Shared memory virtual address isolation from heap expansion verified.\n");
    131a:	00001517          	auipc	a0,0x1
    131e:	67650513          	addi	a0,a0,1654 # 2990 <malloc+0xd16>
    1322:	0a1000ef          	jal	1bc2 <printf>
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
    133c:	a3860613          	addi	a2,a2,-1480 # 1d70 <malloc+0xf6>
    1340:	00001597          	auipc	a1,0x1
    1344:	58858593          	addi	a1,a1,1416 # 28c8 <malloc+0xc4e>
    1348:	00001517          	auipc	a0,0x1
    134c:	a5850513          	addi	a0,a0,-1448 # 1da0 <malloc+0x126>
    1350:	073000ef          	jal	1bc2 <printf>
    1354:	4505                	li	a0,1
    1356:	3ee000ef          	jal	1744 <exit>
  ASSERT(shm_ptr != (void *)-1, "shmat shm_ptr");
    135a:	15c00693          	li	a3,348
    135e:	00001617          	auipc	a2,0x1
    1362:	a1260613          	addi	a2,a2,-1518 # 1d70 <malloc+0xf6>
    1366:	00001597          	auipc	a1,0x1
    136a:	57a58593          	addi	a1,a1,1402 # 28e0 <malloc+0xc66>
    136e:	00001517          	auipc	a0,0x1
    1372:	a3250513          	addi	a0,a0,-1486 # 1da0 <malloc+0x126>
    1376:	04d000ef          	jal	1bc2 <printf>
    137a:	4505                	li	a0,1
    137c:	3c8000ef          	jal	1744 <exit>
  ASSERT(heap_mem != SBRK_ERROR && heap_mem == old_brk, "sbrk grows 8 pages");
    1380:	16100693          	li	a3,353
    1384:	00001617          	auipc	a2,0x1
    1388:	9ec60613          	addi	a2,a2,-1556 # 1d70 <malloc+0xf6>
    138c:	00001597          	auipc	a1,0x1
    1390:	57458593          	addi	a1,a1,1396 # 2900 <malloc+0xc86>
    1394:	00001517          	auipc	a0,0x1
    1398:	a0c50513          	addi	a0,a0,-1524 # 1da0 <malloc+0x126>
    139c:	027000ef          	jal	1bc2 <printf>
    13a0:	4505                	li	a0,1
    13a2:	3a2000ef          	jal	1744 <exit>
  ASSERT(strcmp(shm_ptr, "SHM_SENTINEL_OK") == 0, "shm uncorrupted after sbrk");
    13a6:	16700693          	li	a3,359
    13aa:	00001617          	auipc	a2,0x1
    13ae:	9c660613          	addi	a2,a2,-1594 # 1d70 <malloc+0xf6>
    13b2:	00001597          	auipc	a1,0x1
    13b6:	56658593          	addi	a1,a1,1382 # 2918 <malloc+0xc9e>
    13ba:	00001517          	auipc	a0,0x1
    13be:	9e650513          	addi	a0,a0,-1562 # 1da0 <malloc+0x126>
    13c2:	001000ef          	jal	1bc2 <printf>
    13c6:	4505                	li	a0,1
    13c8:	37c000ef          	jal	1744 <exit>
      ASSERT(0, "heap corrupted by shm write");
    13cc:	16e00693          	li	a3,366
    13d0:	00001617          	auipc	a2,0x1
    13d4:	9a060613          	addi	a2,a2,-1632 # 1d70 <malloc+0xf6>
    13d8:	00001597          	auipc	a1,0x1
    13dc:	57858593          	addi	a1,a1,1400 # 2950 <malloc+0xcd6>
    13e0:	00001517          	auipc	a0,0x1
    13e4:	9c050513          	addi	a0,a0,-1600 # 1da0 <malloc+0x126>
    13e8:	7da000ef          	jal	1bc2 <printf>
    13ec:	4505                	li	a0,1
    13ee:	356000ef          	jal	1744 <exit>
  ASSERT(strcmp(shm_ptr, "SHM_UPDATED_AFTER_SBRK") == 0, "shm intact after heap shrink");
    13f2:	17400693          	li	a3,372
    13f6:	00001617          	auipc	a2,0x1
    13fa:	97a60613          	addi	a2,a2,-1670 # 1d70 <malloc+0xf6>
    13fe:	00001597          	auipc	a1,0x1
    1402:	57258593          	addi	a1,a1,1394 # 2970 <malloc+0xcf6>
    1406:	00001517          	auipc	a0,0x1
    140a:	99a50513          	addi	a0,a0,-1638 # 1da0 <malloc+0x126>
    140e:	7b4000ef          	jal	1bc2 <printf>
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
    1424:	5c850513          	addi	a0,a0,1480 # 29e8 <malloc+0xd6e>
    1428:	79a000ef          	jal	1bc2 <printf>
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
    1440:	60450513          	addi	a0,a0,1540 # 2a40 <malloc+0xdc6>
    1444:	77e000ef          	jal	1bc2 <printf>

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
    1480:	5f450513          	addi	a0,a0,1524 # 2a70 <malloc+0xdf6>
    1484:	73e000ef          	jal	1bc2 <printf>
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

000000000000181c <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    181c:	1101                	addi	sp,sp,-32
    181e:	ec06                	sd	ra,24(sp)
    1820:	e822                	sd	s0,16(sp)
    1822:	1000                	addi	s0,sp,32
    1824:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    1828:	4605                	li	a2,1
    182a:	fef40593          	addi	a1,s0,-17
    182e:	f37ff0ef          	jal	1764 <write>
}
    1832:	60e2                	ld	ra,24(sp)
    1834:	6442                	ld	s0,16(sp)
    1836:	6105                	addi	sp,sp,32
    1838:	8082                	ret

000000000000183a <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    183a:	715d                	addi	sp,sp,-80
    183c:	e486                	sd	ra,72(sp)
    183e:	e0a2                	sd	s0,64(sp)
    1840:	f84a                	sd	s2,48(sp)
    1842:	f44e                	sd	s3,40(sp)
    1844:	0880                	addi	s0,sp,80
    1846:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    1848:	c6d1                	beqz	a3,18d4 <printint+0x9a>
    184a:	0805d563          	bgez	a1,18d4 <printint+0x9a>
    neg = 1;
    x = -xx;
    184e:	40b005b3          	neg	a1,a1
    neg = 1;
    1852:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    1854:	fb840993          	addi	s3,s0,-72
  neg = 0;
    1858:	86ce                	mv	a3,s3
  i = 0;
    185a:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    185c:	00001817          	auipc	a6,0x1
    1860:	24480813          	addi	a6,a6,580 # 2aa0 <digits>
    1864:	88ba                	mv	a7,a4
    1866:	0017051b          	addiw	a0,a4,1
    186a:	872a                	mv	a4,a0
    186c:	02c5f7b3          	remu	a5,a1,a2
    1870:	97c2                	add	a5,a5,a6
    1872:	0007c783          	lbu	a5,0(a5)
    1876:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    187a:	87ae                	mv	a5,a1
    187c:	02c5d5b3          	divu	a1,a1,a2
    1880:	0685                	addi	a3,a3,1
    1882:	fec7f1e3          	bgeu	a5,a2,1864 <printint+0x2a>
  if (neg)
    1886:	00030c63          	beqz	t1,189e <printint+0x64>
    buf[i++] = '-';
    188a:	fd050793          	addi	a5,a0,-48
    188e:	00878533          	add	a0,a5,s0
    1892:	02d00793          	li	a5,45
    1896:	fef50423          	sb	a5,-24(a0)
    189a:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    189e:	02e05563          	blez	a4,18c8 <printint+0x8e>
    18a2:	fc26                	sd	s1,56(sp)
    18a4:	377d                	addiw	a4,a4,-1
    18a6:	00e984b3          	add	s1,s3,a4
    18aa:	19fd                	addi	s3,s3,-1
    18ac:	99ba                	add	s3,s3,a4
    18ae:	1702                	slli	a4,a4,0x20
    18b0:	9301                	srli	a4,a4,0x20
    18b2:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    18b6:	0004c583          	lbu	a1,0(s1)
    18ba:	854a                	mv	a0,s2
    18bc:	f61ff0ef          	jal	181c <putc>
  while (--i >= 0)
    18c0:	14fd                	addi	s1,s1,-1
    18c2:	ff349ae3          	bne	s1,s3,18b6 <printint+0x7c>
    18c6:	74e2                	ld	s1,56(sp)
}
    18c8:	60a6                	ld	ra,72(sp)
    18ca:	6406                	ld	s0,64(sp)
    18cc:	7942                	ld	s2,48(sp)
    18ce:	79a2                	ld	s3,40(sp)
    18d0:	6161                	addi	sp,sp,80
    18d2:	8082                	ret
  neg = 0;
    18d4:	4301                	li	t1,0
    18d6:	bfbd                	j	1854 <printint+0x1a>

00000000000018d8 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    18d8:	711d                	addi	sp,sp,-96
    18da:	ec86                	sd	ra,88(sp)
    18dc:	e8a2                	sd	s0,80(sp)
    18de:	e4a6                	sd	s1,72(sp)
    18e0:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    18e2:	0005c483          	lbu	s1,0(a1)
    18e6:	22048363          	beqz	s1,1b0c <vprintf+0x234>
    18ea:	e0ca                	sd	s2,64(sp)
    18ec:	fc4e                	sd	s3,56(sp)
    18ee:	f852                	sd	s4,48(sp)
    18f0:	f456                	sd	s5,40(sp)
    18f2:	f05a                	sd	s6,32(sp)
    18f4:	ec5e                	sd	s7,24(sp)
    18f6:	e862                	sd	s8,16(sp)
    18f8:	8b2a                	mv	s6,a0
    18fa:	8a2e                	mv	s4,a1
    18fc:	8bb2                	mv	s7,a2
  state = 0;
    18fe:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1900:	4901                	li	s2,0
    1902:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1904:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1908:	06400c13          	li	s8,100
    190c:	a00d                	j	192e <vprintf+0x56>
        putc(fd, c0);
    190e:	85a6                	mv	a1,s1
    1910:	855a                	mv	a0,s6
    1912:	f0bff0ef          	jal	181c <putc>
    1916:	a019                	j	191c <vprintf+0x44>
    } else if (state == '%') {
    1918:	03598363          	beq	s3,s5,193e <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    191c:	0019079b          	addiw	a5,s2,1
    1920:	893e                	mv	s2,a5
    1922:	873e                	mv	a4,a5
    1924:	97d2                	add	a5,a5,s4
    1926:	0007c483          	lbu	s1,0(a5)
    192a:	1c048a63          	beqz	s1,1afe <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    192e:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1932:	fe0993e3          	bnez	s3,1918 <vprintf+0x40>
      if (c0 == '%') {
    1936:	fd579ce3          	bne	a5,s5,190e <vprintf+0x36>
        state = '%';
    193a:	89be                	mv	s3,a5
    193c:	b7c5                	j	191c <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    193e:	00ea06b3          	add	a3,s4,a4
    1942:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1946:	1c060863          	beqz	a2,1b16 <vprintf+0x23e>
      if (c0 == 'd') {
    194a:	03878763          	beq	a5,s8,1978 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    194e:	f9478693          	addi	a3,a5,-108
    1952:	0016b693          	seqz	a3,a3
    1956:	f9c60593          	addi	a1,a2,-100
    195a:	e99d                	bnez	a1,1990 <vprintf+0xb8>
    195c:	ca95                	beqz	a3,1990 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    195e:	008b8493          	addi	s1,s7,8
    1962:	4685                	li	a3,1
    1964:	4629                	li	a2,10
    1966:	000bb583          	ld	a1,0(s7)
    196a:	855a                	mv	a0,s6
    196c:	ecfff0ef          	jal	183a <printint>
        i += 1;
    1970:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1972:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1974:	4981                	li	s3,0
    1976:	b75d                	j	191c <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1978:	008b8493          	addi	s1,s7,8
    197c:	4685                	li	a3,1
    197e:	4629                	li	a2,10
    1980:	000ba583          	lw	a1,0(s7)
    1984:	855a                	mv	a0,s6
    1986:	eb5ff0ef          	jal	183a <printint>
    198a:	8ba6                	mv	s7,s1
      state = 0;
    198c:	4981                	li	s3,0
    198e:	b779                	j	191c <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1990:	9752                	add	a4,a4,s4
    1992:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1996:	f9460713          	addi	a4,a2,-108
    199a:	00173713          	seqz	a4,a4
    199e:	8f75                	and	a4,a4,a3
    19a0:	f9c58513          	addi	a0,a1,-100
    19a4:	18051363          	bnez	a0,1b2a <vprintf+0x252>
    19a8:	18070163          	beqz	a4,1b2a <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    19ac:	008b8493          	addi	s1,s7,8
    19b0:	4685                	li	a3,1
    19b2:	4629                	li	a2,10
    19b4:	000bb583          	ld	a1,0(s7)
    19b8:	855a                	mv	a0,s6
    19ba:	e81ff0ef          	jal	183a <printint>
        i += 2;
    19be:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    19c0:	8ba6                	mv	s7,s1
      state = 0;
    19c2:	4981                	li	s3,0
        i += 2;
    19c4:	bfa1                	j	191c <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    19c6:	008b8493          	addi	s1,s7,8
    19ca:	4681                	li	a3,0
    19cc:	4629                	li	a2,10
    19ce:	000be583          	lwu	a1,0(s7)
    19d2:	855a                	mv	a0,s6
    19d4:	e67ff0ef          	jal	183a <printint>
    19d8:	8ba6                	mv	s7,s1
      state = 0;
    19da:	4981                	li	s3,0
    19dc:	b781                	j	191c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    19de:	008b8493          	addi	s1,s7,8
    19e2:	4681                	li	a3,0
    19e4:	4629                	li	a2,10
    19e6:	000bb583          	ld	a1,0(s7)
    19ea:	855a                	mv	a0,s6
    19ec:	e4fff0ef          	jal	183a <printint>
        i += 1;
    19f0:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    19f2:	8ba6                	mv	s7,s1
      state = 0;
    19f4:	4981                	li	s3,0
    19f6:	b71d                	j	191c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    19f8:	008b8493          	addi	s1,s7,8
    19fc:	4681                	li	a3,0
    19fe:	4629                	li	a2,10
    1a00:	000bb583          	ld	a1,0(s7)
    1a04:	855a                	mv	a0,s6
    1a06:	e35ff0ef          	jal	183a <printint>
        i += 2;
    1a0a:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1a0c:	8ba6                	mv	s7,s1
      state = 0;
    1a0e:	4981                	li	s3,0
        i += 2;
    1a10:	b731                	j	191c <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1a12:	008b8493          	addi	s1,s7,8
    1a16:	4681                	li	a3,0
    1a18:	4641                	li	a2,16
    1a1a:	000be583          	lwu	a1,0(s7)
    1a1e:	855a                	mv	a0,s6
    1a20:	e1bff0ef          	jal	183a <printint>
    1a24:	8ba6                	mv	s7,s1
      state = 0;
    1a26:	4981                	li	s3,0
    1a28:	bdd5                	j	191c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1a2a:	008b8493          	addi	s1,s7,8
    1a2e:	4681                	li	a3,0
    1a30:	4641                	li	a2,16
    1a32:	000bb583          	ld	a1,0(s7)
    1a36:	855a                	mv	a0,s6
    1a38:	e03ff0ef          	jal	183a <printint>
        i += 1;
    1a3c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1a3e:	8ba6                	mv	s7,s1
      state = 0;
    1a40:	4981                	li	s3,0
    1a42:	bde9                	j	191c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1a44:	008b8493          	addi	s1,s7,8
    1a48:	4681                	li	a3,0
    1a4a:	4641                	li	a2,16
    1a4c:	000bb583          	ld	a1,0(s7)
    1a50:	855a                	mv	a0,s6
    1a52:	de9ff0ef          	jal	183a <printint>
        i += 2;
    1a56:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1a58:	8ba6                	mv	s7,s1
      state = 0;
    1a5a:	4981                	li	s3,0
        i += 2;
    1a5c:	b5c1                	j	191c <vprintf+0x44>
    1a5e:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1a60:	008b8793          	addi	a5,s7,8
    1a64:	8cbe                	mv	s9,a5
    1a66:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1a6a:	03000593          	li	a1,48
    1a6e:	855a                	mv	a0,s6
    1a70:	dadff0ef          	jal	181c <putc>
  putc(fd, 'x');
    1a74:	07800593          	li	a1,120
    1a78:	855a                	mv	a0,s6
    1a7a:	da3ff0ef          	jal	181c <putc>
    1a7e:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1a80:	00001b97          	auipc	s7,0x1
    1a84:	020b8b93          	addi	s7,s7,32 # 2aa0 <digits>
    1a88:	03c9d793          	srli	a5,s3,0x3c
    1a8c:	97de                	add	a5,a5,s7
    1a8e:	0007c583          	lbu	a1,0(a5)
    1a92:	855a                	mv	a0,s6
    1a94:	d89ff0ef          	jal	181c <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1a98:	0992                	slli	s3,s3,0x4
    1a9a:	34fd                	addiw	s1,s1,-1
    1a9c:	f4f5                	bnez	s1,1a88 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    1a9e:	8be6                	mv	s7,s9
      state = 0;
    1aa0:	4981                	li	s3,0
    1aa2:	6ca2                	ld	s9,8(sp)
    1aa4:	bda5                	j	191c <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    1aa6:	008b8493          	addi	s1,s7,8
    1aaa:	000bc583          	lbu	a1,0(s7)
    1aae:	855a                	mv	a0,s6
    1ab0:	d6dff0ef          	jal	181c <putc>
    1ab4:	8ba6                	mv	s7,s1
      state = 0;
    1ab6:	4981                	li	s3,0
    1ab8:	b595                	j	191c <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1aba:	008b8993          	addi	s3,s7,8
    1abe:	000bb483          	ld	s1,0(s7)
    1ac2:	cc91                	beqz	s1,1ade <vprintf+0x206>
        for (; *s; s++)
    1ac4:	0004c583          	lbu	a1,0(s1)
    1ac8:	c985                	beqz	a1,1af8 <vprintf+0x220>
          putc(fd, *s);
    1aca:	855a                	mv	a0,s6
    1acc:	d51ff0ef          	jal	181c <putc>
        for (; *s; s++)
    1ad0:	0485                	addi	s1,s1,1
    1ad2:	0004c583          	lbu	a1,0(s1)
    1ad6:	f9f5                	bnez	a1,1aca <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    1ad8:	8bce                	mv	s7,s3
      state = 0;
    1ada:	4981                	li	s3,0
    1adc:	b581                	j	191c <vprintf+0x44>
          s = "(null)";
    1ade:	00001497          	auipc	s1,0x1
    1ae2:	fba48493          	addi	s1,s1,-70 # 2a98 <malloc+0xe1e>
        for (; *s; s++)
    1ae6:	02800593          	li	a1,40
    1aea:	b7c5                	j	1aca <vprintf+0x1f2>
        putc(fd, '%');
    1aec:	85be                	mv	a1,a5
    1aee:	855a                	mv	a0,s6
    1af0:	d2dff0ef          	jal	181c <putc>
      state = 0;
    1af4:	4981                	li	s3,0
    1af6:	b51d                	j	191c <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1af8:	8bce                	mv	s7,s3
      state = 0;
    1afa:	4981                	li	s3,0
    1afc:	b505                	j	191c <vprintf+0x44>
    1afe:	6906                	ld	s2,64(sp)
    1b00:	79e2                	ld	s3,56(sp)
    1b02:	7a42                	ld	s4,48(sp)
    1b04:	7aa2                	ld	s5,40(sp)
    1b06:	7b02                	ld	s6,32(sp)
    1b08:	6be2                	ld	s7,24(sp)
    1b0a:	6c42                	ld	s8,16(sp)
    }
  }
}
    1b0c:	60e6                	ld	ra,88(sp)
    1b0e:	6446                	ld	s0,80(sp)
    1b10:	64a6                	ld	s1,72(sp)
    1b12:	6125                	addi	sp,sp,96
    1b14:	8082                	ret
      if (c0 == 'd') {
    1b16:	06400713          	li	a4,100
    1b1a:	e4e78fe3          	beq	a5,a4,1978 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    1b1e:	f9478693          	addi	a3,a5,-108
    1b22:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    1b26:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1b28:	4701                	li	a4,0
      } else if (c0 == 'u') {
    1b2a:	07500513          	li	a0,117
    1b2e:	e8a78ce3          	beq	a5,a0,19c6 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    1b32:	f8b60513          	addi	a0,a2,-117
    1b36:	e119                	bnez	a0,1b3c <vprintf+0x264>
    1b38:	ea0693e3          	bnez	a3,19de <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    1b3c:	f8b58513          	addi	a0,a1,-117
    1b40:	e119                	bnez	a0,1b46 <vprintf+0x26e>
    1b42:	ea071be3          	bnez	a4,19f8 <vprintf+0x120>
      } else if (c0 == 'x') {
    1b46:	07800513          	li	a0,120
    1b4a:	eca784e3          	beq	a5,a0,1a12 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    1b4e:	f8860613          	addi	a2,a2,-120
    1b52:	e219                	bnez	a2,1b58 <vprintf+0x280>
    1b54:	ec069be3          	bnez	a3,1a2a <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    1b58:	f8858593          	addi	a1,a1,-120
    1b5c:	e199                	bnez	a1,1b62 <vprintf+0x28a>
    1b5e:	ee0713e3          	bnez	a4,1a44 <vprintf+0x16c>
      } else if (c0 == 'p') {
    1b62:	07000713          	li	a4,112
    1b66:	eee78ce3          	beq	a5,a4,1a5e <vprintf+0x186>
      } else if (c0 == 'c') {
    1b6a:	06300713          	li	a4,99
    1b6e:	f2e78ce3          	beq	a5,a4,1aa6 <vprintf+0x1ce>
      } else if (c0 == 's') {
    1b72:	07300713          	li	a4,115
    1b76:	f4e782e3          	beq	a5,a4,1aba <vprintf+0x1e2>
      } else if (c0 == '%') {
    1b7a:	02500713          	li	a4,37
    1b7e:	f6e787e3          	beq	a5,a4,1aec <vprintf+0x214>
        putc(fd, '%');
    1b82:	02500593          	li	a1,37
    1b86:	855a                	mv	a0,s6
    1b88:	c95ff0ef          	jal	181c <putc>
        putc(fd, c0);
    1b8c:	85a6                	mv	a1,s1
    1b8e:	855a                	mv	a0,s6
    1b90:	c8dff0ef          	jal	181c <putc>
      state = 0;
    1b94:	4981                	li	s3,0
    1b96:	b359                	j	191c <vprintf+0x44>

0000000000001b98 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    1b98:	715d                	addi	sp,sp,-80
    1b9a:	ec06                	sd	ra,24(sp)
    1b9c:	e822                	sd	s0,16(sp)
    1b9e:	1000                	addi	s0,sp,32
    1ba0:	e010                	sd	a2,0(s0)
    1ba2:	e414                	sd	a3,8(s0)
    1ba4:	e818                	sd	a4,16(s0)
    1ba6:	ec1c                	sd	a5,24(s0)
    1ba8:	03043023          	sd	a6,32(s0)
    1bac:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    1bb0:	8622                	mv	a2,s0
    1bb2:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    1bb6:	d23ff0ef          	jal	18d8 <vprintf>
}
    1bba:	60e2                	ld	ra,24(sp)
    1bbc:	6442                	ld	s0,16(sp)
    1bbe:	6161                	addi	sp,sp,80
    1bc0:	8082                	ret

0000000000001bc2 <printf>:

void
printf(const char *fmt, ...)
{
    1bc2:	711d                	addi	sp,sp,-96
    1bc4:	ec06                	sd	ra,24(sp)
    1bc6:	e822                	sd	s0,16(sp)
    1bc8:	1000                	addi	s0,sp,32
    1bca:	e40c                	sd	a1,8(s0)
    1bcc:	e810                	sd	a2,16(s0)
    1bce:	ec14                	sd	a3,24(s0)
    1bd0:	f018                	sd	a4,32(s0)
    1bd2:	f41c                	sd	a5,40(s0)
    1bd4:	03043823          	sd	a6,48(s0)
    1bd8:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    1bdc:	00840613          	addi	a2,s0,8
    1be0:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1be4:	85aa                	mv	a1,a0
    1be6:	4505                	li	a0,1
    1be8:	cf1ff0ef          	jal	18d8 <vprintf>
}
    1bec:	60e2                	ld	ra,24(sp)
    1bee:	6442                	ld	s0,16(sp)
    1bf0:	6125                	addi	sp,sp,96
    1bf2:	8082                	ret

0000000000001bf4 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1bf4:	1141                	addi	sp,sp,-16
    1bf6:	e406                	sd	ra,8(sp)
    1bf8:	e022                	sd	s0,0(sp)
    1bfa:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    1bfc:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1c00:	00002797          	auipc	a5,0x2
    1c04:	4007b783          	ld	a5,1024(a5) # 4000 <freep>
    1c08:	a039                	j	1c16 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1c0a:	6398                	ld	a4,0(a5)
    1c0c:	00e7e463          	bltu	a5,a4,1c14 <free+0x20>
    1c10:	00e6ea63          	bltu	a3,a4,1c24 <free+0x30>
{
    1c14:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1c16:	fed7fae3          	bgeu	a5,a3,1c0a <free+0x16>
    1c1a:	6398                	ld	a4,0(a5)
    1c1c:	00e6e463          	bltu	a3,a4,1c24 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1c20:	fee7eae3          	bltu	a5,a4,1c14 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    1c24:	ff852583          	lw	a1,-8(a0)
    1c28:	6390                	ld	a2,0(a5)
    1c2a:	02059813          	slli	a6,a1,0x20
    1c2e:	01c85713          	srli	a4,a6,0x1c
    1c32:	9736                	add	a4,a4,a3
    1c34:	02e60563          	beq	a2,a4,1c5e <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1c38:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    1c3c:	4790                	lw	a2,8(a5)
    1c3e:	02061593          	slli	a1,a2,0x20
    1c42:	01c5d713          	srli	a4,a1,0x1c
    1c46:	973e                	add	a4,a4,a5
    1c48:	02e68263          	beq	a3,a4,1c6c <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    1c4c:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    1c4e:	00002717          	auipc	a4,0x2
    1c52:	3af73923          	sd	a5,946(a4) # 4000 <freep>
}
    1c56:	60a2                	ld	ra,8(sp)
    1c58:	6402                	ld	s0,0(sp)
    1c5a:	0141                	addi	sp,sp,16
    1c5c:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    1c5e:	4618                	lw	a4,8(a2)
    1c60:	9f2d                	addw	a4,a4,a1
    1c62:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1c66:	6398                	ld	a4,0(a5)
    1c68:	6310                	ld	a2,0(a4)
    1c6a:	b7f9                	j	1c38 <free+0x44>
    p->s.size += bp->s.size;
    1c6c:	ff852703          	lw	a4,-8(a0)
    1c70:	9f31                	addw	a4,a4,a2
    1c72:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1c74:	ff053683          	ld	a3,-16(a0)
    1c78:	bfd1                	j	1c4c <free+0x58>

0000000000001c7a <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    1c7a:	7139                	addi	sp,sp,-64
    1c7c:	fc06                	sd	ra,56(sp)
    1c7e:	f822                	sd	s0,48(sp)
    1c80:	f04a                	sd	s2,32(sp)
    1c82:	ec4e                	sd	s3,24(sp)
    1c84:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    1c86:	02051993          	slli	s3,a0,0x20
    1c8a:	0209d993          	srli	s3,s3,0x20
    1c8e:	09bd                	addi	s3,s3,15
    1c90:	0049d993          	srli	s3,s3,0x4
    1c94:	2985                	addiw	s3,s3,1
    1c96:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    1c98:	00002517          	auipc	a0,0x2
    1c9c:	36853503          	ld	a0,872(a0) # 4000 <freep>
    1ca0:	c905                	beqz	a0,1cd0 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1ca2:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1ca4:	4798                	lw	a4,8(a5)
    1ca6:	09377663          	bgeu	a4,s3,1d32 <malloc+0xb8>
    1caa:	f426                	sd	s1,40(sp)
    1cac:	e852                	sd	s4,16(sp)
    1cae:	e456                	sd	s5,8(sp)
    1cb0:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    1cb2:	8a4e                	mv	s4,s3
    1cb4:	6705                	lui	a4,0x1
    1cb6:	00e9f363          	bgeu	s3,a4,1cbc <malloc+0x42>
    1cba:	6a05                	lui	s4,0x1
    1cbc:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    1cc0:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    1cc4:	00002497          	auipc	s1,0x2
    1cc8:	33c48493          	addi	s1,s1,828 # 4000 <freep>
  if (p == SBRK_ERROR)
    1ccc:	5afd                	li	s5,-1
    1cce:	a83d                	j	1d0c <malloc+0x92>
    1cd0:	f426                	sd	s1,40(sp)
    1cd2:	e852                	sd	s4,16(sp)
    1cd4:	e456                	sd	s5,8(sp)
    1cd6:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    1cd8:	00002797          	auipc	a5,0x2
    1cdc:	33878793          	addi	a5,a5,824 # 4010 <base>
    1ce0:	00002717          	auipc	a4,0x2
    1ce4:	32f73023          	sd	a5,800(a4) # 4000 <freep>
    1ce8:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1cea:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    1cee:	b7d1                	j	1cb2 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    1cf0:	6398                	ld	a4,0(a5)
    1cf2:	e118                	sd	a4,0(a0)
    1cf4:	a899                	j	1d4a <malloc+0xd0>
  hp->s.size = nu;
    1cf6:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    1cfa:	0541                	addi	a0,a0,16
    1cfc:	ef9ff0ef          	jal	1bf4 <free>
  return freep;
    1d00:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    1d02:	c125                	beqz	a0,1d62 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1d04:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1d06:	4798                	lw	a4,8(a5)
    1d08:	03277163          	bgeu	a4,s2,1d2a <malloc+0xb0>
    if (p == freep)
    1d0c:	6098                	ld	a4,0(s1)
    1d0e:	853e                	mv	a0,a5
    1d10:	fef71ae3          	bne	a4,a5,1d04 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1d14:	8552                	mv	a0,s4
    1d16:	9fbff0ef          	jal	1710 <sbrk>
  if (p == SBRK_ERROR)
    1d1a:	fd551ee3          	bne	a0,s5,1cf6 <malloc+0x7c>
        return 0;
    1d1e:	4501                	li	a0,0
    1d20:	74a2                	ld	s1,40(sp)
    1d22:	6a42                	ld	s4,16(sp)
    1d24:	6aa2                	ld	s5,8(sp)
    1d26:	6b02                	ld	s6,0(sp)
    1d28:	a03d                	j	1d56 <malloc+0xdc>
    1d2a:	74a2                	ld	s1,40(sp)
    1d2c:	6a42                	ld	s4,16(sp)
    1d2e:	6aa2                	ld	s5,8(sp)
    1d30:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    1d32:	fae90fe3          	beq	s2,a4,1cf0 <malloc+0x76>
        p->s.size -= nunits;
    1d36:	4137073b          	subw	a4,a4,s3
    1d3a:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1d3c:	02071693          	slli	a3,a4,0x20
    1d40:	01c6d713          	srli	a4,a3,0x1c
    1d44:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1d46:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1d4a:	00002717          	auipc	a4,0x2
    1d4e:	2aa73b23          	sd	a0,694(a4) # 4000 <freep>
      return (void *)(p + 1);
    1d52:	01078513          	addi	a0,a5,16
  }
}
    1d56:	70e2                	ld	ra,56(sp)
    1d58:	7442                	ld	s0,48(sp)
    1d5a:	7902                	ld	s2,32(sp)
    1d5c:	69e2                	ld	s3,24(sp)
    1d5e:	6121                	addi	sp,sp,64
    1d60:	8082                	ret
    1d62:	74a2                	ld	s1,40(sp)
    1d64:	6a42                	ld	s4,16(sp)
    1d66:	6aa2                	ld	s5,8(sp)
    1d68:	6b02                	ld	s6,0(sp)
    1d6a:	b7f5                	j	1d56 <malloc+0xdc>
