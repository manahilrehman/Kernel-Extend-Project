
user/_permtest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <test_initial_uid>:

static char buf[512];

void
test_initial_uid(void)
{
       0:	1141                	addi	sp,sp,-16
       2:	e406                	sd	ra,8(sp)
       4:	e022                	sd	s0,0(sp)
       6:	0800                	addi	s0,sp,16
  int uid = getuid();
       8:	56d010ef          	jal	1d74 <getuid>
  ASSERT(uid == 0, "initial process UID is 0 (root)");
       c:	e919                	bnez	a0,22 <test_initial_uid+0x22>
  printf("[TC-001] PASS: Initial process UID is root (0).\n");
       e:	00002517          	auipc	a0,0x2
      12:	32a50513          	addi	a0,a0,810 # 2338 <malloc+0x14a>
      16:	120020ef          	jal	2136 <printf>
}
      1a:	60a2                	ld	ra,8(sp)
      1c:	6402                	ld	s0,0(sp)
      1e:	0141                	addi	sp,sp,16
      20:	8082                	ret
  ASSERT(uid == 0, "initial process UID is 0 (root)");
      22:	46cd                	li	a3,19
      24:	00002617          	auipc	a2,0x2
      28:	2bc60613          	addi	a2,a2,700 # 22e0 <malloc+0xf2>
      2c:	00002597          	auipc	a1,0x2
      30:	2c458593          	addi	a1,a1,708 # 22f0 <malloc+0x102>
      34:	00002517          	auipc	a0,0x2
      38:	2dc50513          	addi	a0,a0,732 # 2310 <malloc+0x122>
      3c:	0fa020ef          	jal	2136 <printf>
      40:	4505                	li	a0,1
      42:	44b010ef          	jal	1c8c <exit>

0000000000000046 <test_root_setuid>:

void
test_root_setuid(void)
{
      46:	1101                	addi	sp,sp,-32
      48:	ec06                	sd	ra,24(sp)
      4a:	e822                	sd	s0,16(sp)
      4c:	1000                	addi	s0,sp,32
  int pid = fork();
      4e:	437010ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork child for root setuid");
      52:	04054363          	bltz	a0,98 <test_root_setuid+0x52>
  if (pid == 0) {
      56:	e955                	bnez	a0,10a <test_root_setuid+0xc4>
    ASSERT(getuid() == 0, "child begins as root");
      58:	51d010ef          	jal	1d74 <getuid>
      5c:	e125                	bnez	a0,bc <test_root_setuid+0x76>
    ASSERT(setuid(100) == 0, "setuid(100) succeeds for root");
      5e:	06400513          	li	a0,100
      62:	50b010ef          	jal	1d6c <setuid>
      66:	ed2d                	bnez	a0,e0 <test_root_setuid+0x9a>
    ASSERT(getuid() == 100, "getuid reflects updated UID 100");
      68:	50d010ef          	jal	1d74 <getuid>
      6c:	06400793          	li	a5,100
      70:	08f50a63          	beq	a0,a5,104 <test_root_setuid+0xbe>
      74:	46fd                	li	a3,31
      76:	00002617          	auipc	a2,0x2
      7a:	26a60613          	addi	a2,a2,618 # 22e0 <malloc+0xf2>
      7e:	00002597          	auipc	a1,0x2
      82:	34a58593          	addi	a1,a1,842 # 23c8 <malloc+0x1da>
      86:	00002517          	auipc	a0,0x2
      8a:	28a50513          	addi	a0,a0,650 # 2310 <malloc+0x122>
      8e:	0a8020ef          	jal	2136 <printf>
      92:	4505                	li	a0,1
      94:	3f9010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork child for root setuid");
      98:	46ed                	li	a3,27
      9a:	00002617          	auipc	a2,0x2
      9e:	24660613          	addi	a2,a2,582 # 22e0 <malloc+0xf2>
      a2:	00002597          	auipc	a1,0x2
      a6:	2ce58593          	addi	a1,a1,718 # 2370 <malloc+0x182>
      aa:	00002517          	auipc	a0,0x2
      ae:	26650513          	addi	a0,a0,614 # 2310 <malloc+0x122>
      b2:	084020ef          	jal	2136 <printf>
      b6:	4505                	li	a0,1
      b8:	3d5010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 0, "child begins as root");
      bc:	46f5                	li	a3,29
      be:	00002617          	auipc	a2,0x2
      c2:	22260613          	addi	a2,a2,546 # 22e0 <malloc+0xf2>
      c6:	00002597          	auipc	a1,0x2
      ca:	2ca58593          	addi	a1,a1,714 # 2390 <malloc+0x1a2>
      ce:	00002517          	auipc	a0,0x2
      d2:	24250513          	addi	a0,a0,578 # 2310 <malloc+0x122>
      d6:	060020ef          	jal	2136 <printf>
      da:	4505                	li	a0,1
      dc:	3b1010ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "setuid(100) succeeds for root");
      e0:	46f9                	li	a3,30
      e2:	00002617          	auipc	a2,0x2
      e6:	1fe60613          	addi	a2,a2,510 # 22e0 <malloc+0xf2>
      ea:	00002597          	auipc	a1,0x2
      ee:	2be58593          	addi	a1,a1,702 # 23a8 <malloc+0x1ba>
      f2:	00002517          	auipc	a0,0x2
      f6:	21e50513          	addi	a0,a0,542 # 2310 <malloc+0x122>
      fa:	03c020ef          	jal	2136 <printf>
      fe:	4505                	li	a0,1
     100:	38d010ef          	jal	1c8c <exit>
    exit(0);
     104:	4501                	li	a0,0
     106:	387010ef          	jal	1c8c <exit>
  }
  int status = 0;
     10a:	fe042623          	sw	zero,-20(s0)
  wait(&status);
     10e:	fec40513          	addi	a0,s0,-20
     112:	383010ef          	jal	1c94 <wait>
  ASSERT(status == 0, "child exited cleanly");
     116:	fec42783          	lw	a5,-20(s0)
     11a:	eb99                	bnez	a5,130 <test_root_setuid+0xea>
  printf("[TC-002] PASS: Root successfully changed process UID via setuid().\n");
     11c:	00002517          	auipc	a0,0x2
     120:	2e450513          	addi	a0,a0,740 # 2400 <malloc+0x212>
     124:	012020ef          	jal	2136 <printf>
}
     128:	60e2                	ld	ra,24(sp)
     12a:	6442                	ld	s0,16(sp)
     12c:	6105                	addi	sp,sp,32
     12e:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
     130:	02400693          	li	a3,36
     134:	00002617          	auipc	a2,0x2
     138:	1ac60613          	addi	a2,a2,428 # 22e0 <malloc+0xf2>
     13c:	00002597          	auipc	a1,0x2
     140:	2ac58593          	addi	a1,a1,684 # 23e8 <malloc+0x1fa>
     144:	00002517          	auipc	a0,0x2
     148:	1cc50513          	addi	a0,a0,460 # 2310 <malloc+0x122>
     14c:	7eb010ef          	jal	2136 <printf>
     150:	4505                	li	a0,1
     152:	33b010ef          	jal	1c8c <exit>

0000000000000156 <test_unprivileged_setuid_rejection>:

void
test_unprivileged_setuid_rejection(void)
{
     156:	1101                	addi	sp,sp,-32
     158:	ec06                	sd	ra,24(sp)
     15a:	e822                	sd	s0,16(sp)
     15c:	1000                	addi	s0,sp,32
  int pid = fork();
     15e:	327010ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork child for unprivileged rejection");
     162:	06054b63          	bltz	a0,1d8 <test_unprivileged_setuid_rejection+0x82>
  if (pid == 0) {
     166:	14051e63          	bnez	a0,2c2 <test_unprivileged_setuid_rejection+0x16c>
    ASSERT(setuid(100) == 0, "transition to UID 100");
     16a:	06400513          	li	a0,100
     16e:	3ff010ef          	jal	1d6c <setuid>
     172:	e551                	bnez	a0,1fe <test_unprivileged_setuid_rejection+0xa8>
    ASSERT(getuid() == 100, "confirm UID is 100");
     174:	401010ef          	jal	1d74 <getuid>
     178:	06400793          	li	a5,100
     17c:	0af51463          	bne	a0,a5,224 <test_unprivileged_setuid_rejection+0xce>

    // Unprivileged process cannot escalate to root
    ASSERT(setuid(0) == -1, "setuid(0) denied for non-root");
     180:	4501                	li	a0,0
     182:	3eb010ef          	jal	1d6c <setuid>
     186:	57fd                	li	a5,-1
     188:	0cf51163          	bne	a0,a5,24a <test_unprivileged_setuid_rejection+0xf4>
    ASSERT(getuid() == 100, "UID remains 100 after rejected escalation");
     18c:	3e9010ef          	jal	1d74 <getuid>
     190:	06400793          	li	a5,100
     194:	0cf51e63          	bne	a0,a5,270 <test_unprivileged_setuid_rejection+0x11a>

    // Unprivileged process cannot assume other non-root UIDs
    ASSERT(setuid(200) == -1, "setuid(200) denied for non-root");
     198:	0c800513          	li	a0,200
     19c:	3d1010ef          	jal	1d6c <setuid>
     1a0:	57fd                	li	a5,-1
     1a2:	0ef51a63          	bne	a0,a5,296 <test_unprivileged_setuid_rejection+0x140>
    ASSERT(getuid() == 100, "UID remains 100 after rejected switch");
     1a6:	3cf010ef          	jal	1d74 <getuid>
     1aa:	06400793          	li	a5,100
     1ae:	10f50763          	beq	a0,a5,2bc <test_unprivileged_setuid_rejection+0x166>
     1b2:	03700693          	li	a3,55
     1b6:	00002617          	auipc	a2,0x2
     1ba:	12a60613          	addi	a2,a2,298 # 22e0 <malloc+0xf2>
     1be:	00002597          	auipc	a1,0x2
     1c2:	35258593          	addi	a1,a1,850 # 2510 <malloc+0x322>
     1c6:	00002517          	auipc	a0,0x2
     1ca:	14a50513          	addi	a0,a0,330 # 2310 <malloc+0x122>
     1ce:	769010ef          	jal	2136 <printf>
     1d2:	4505                	li	a0,1
     1d4:	2b9010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork child for unprivileged rejection");
     1d8:	02c00693          	li	a3,44
     1dc:	00002617          	auipc	a2,0x2
     1e0:	10460613          	addi	a2,a2,260 # 22e0 <malloc+0xf2>
     1e4:	00002597          	auipc	a1,0x2
     1e8:	26458593          	addi	a1,a1,612 # 2448 <malloc+0x25a>
     1ec:	00002517          	auipc	a0,0x2
     1f0:	12450513          	addi	a0,a0,292 # 2310 <malloc+0x122>
     1f4:	743010ef          	jal	2136 <printf>
     1f8:	4505                	li	a0,1
     1fa:	293010ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "transition to UID 100");
     1fe:	02e00693          	li	a3,46
     202:	00002617          	auipc	a2,0x2
     206:	0de60613          	addi	a2,a2,222 # 22e0 <malloc+0xf2>
     20a:	00002597          	auipc	a1,0x2
     20e:	26658593          	addi	a1,a1,614 # 2470 <malloc+0x282>
     212:	00002517          	auipc	a0,0x2
     216:	0fe50513          	addi	a0,a0,254 # 2310 <malloc+0x122>
     21a:	71d010ef          	jal	2136 <printf>
     21e:	4505                	li	a0,1
     220:	26d010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 100, "confirm UID is 100");
     224:	02f00693          	li	a3,47
     228:	00002617          	auipc	a2,0x2
     22c:	0b860613          	addi	a2,a2,184 # 22e0 <malloc+0xf2>
     230:	00002597          	auipc	a1,0x2
     234:	25858593          	addi	a1,a1,600 # 2488 <malloc+0x29a>
     238:	00002517          	auipc	a0,0x2
     23c:	0d850513          	addi	a0,a0,216 # 2310 <malloc+0x122>
     240:	6f7010ef          	jal	2136 <printf>
     244:	4505                	li	a0,1
     246:	247010ef          	jal	1c8c <exit>
    ASSERT(setuid(0) == -1, "setuid(0) denied for non-root");
     24a:	03200693          	li	a3,50
     24e:	00002617          	auipc	a2,0x2
     252:	09260613          	addi	a2,a2,146 # 22e0 <malloc+0xf2>
     256:	00002597          	auipc	a1,0x2
     25a:	24a58593          	addi	a1,a1,586 # 24a0 <malloc+0x2b2>
     25e:	00002517          	auipc	a0,0x2
     262:	0b250513          	addi	a0,a0,178 # 2310 <malloc+0x122>
     266:	6d1010ef          	jal	2136 <printf>
     26a:	4505                	li	a0,1
     26c:	221010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 100, "UID remains 100 after rejected escalation");
     270:	03300693          	li	a3,51
     274:	00002617          	auipc	a2,0x2
     278:	06c60613          	addi	a2,a2,108 # 22e0 <malloc+0xf2>
     27c:	00002597          	auipc	a1,0x2
     280:	24458593          	addi	a1,a1,580 # 24c0 <malloc+0x2d2>
     284:	00002517          	auipc	a0,0x2
     288:	08c50513          	addi	a0,a0,140 # 2310 <malloc+0x122>
     28c:	6ab010ef          	jal	2136 <printf>
     290:	4505                	li	a0,1
     292:	1fb010ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == -1, "setuid(200) denied for non-root");
     296:	03600693          	li	a3,54
     29a:	00002617          	auipc	a2,0x2
     29e:	04660613          	addi	a2,a2,70 # 22e0 <malloc+0xf2>
     2a2:	00002597          	auipc	a1,0x2
     2a6:	24e58593          	addi	a1,a1,590 # 24f0 <malloc+0x302>
     2aa:	00002517          	auipc	a0,0x2
     2ae:	06650513          	addi	a0,a0,102 # 2310 <malloc+0x122>
     2b2:	685010ef          	jal	2136 <printf>
     2b6:	4505                	li	a0,1
     2b8:	1d5010ef          	jal	1c8c <exit>

    exit(0);
     2bc:	4501                	li	a0,0
     2be:	1cf010ef          	jal	1c8c <exit>
  }
  int status = 0;
     2c2:	fe042623          	sw	zero,-20(s0)
  wait(&status);
     2c6:	fec40513          	addi	a0,s0,-20
     2ca:	1cb010ef          	jal	1c94 <wait>
  ASSERT(status == 0, "child exited cleanly");
     2ce:	fec42783          	lw	a5,-20(s0)
     2d2:	eb99                	bnez	a5,2e8 <test_unprivileged_setuid_rejection+0x192>
  printf("[TC-003] PASS: Unprivileged process denied assuming other UIDs.\n");
     2d4:	00002517          	auipc	a0,0x2
     2d8:	26450513          	addi	a0,a0,612 # 2538 <malloc+0x34a>
     2dc:	65b010ef          	jal	2136 <printf>
}
     2e0:	60e2                	ld	ra,24(sp)
     2e2:	6442                	ld	s0,16(sp)
     2e4:	6105                	addi	sp,sp,32
     2e6:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
     2e8:	03d00693          	li	a3,61
     2ec:	00002617          	auipc	a2,0x2
     2f0:	ff460613          	addi	a2,a2,-12 # 22e0 <malloc+0xf2>
     2f4:	00002597          	auipc	a1,0x2
     2f8:	0f458593          	addi	a1,a1,244 # 23e8 <malloc+0x1fa>
     2fc:	00002517          	auipc	a0,0x2
     300:	01450513          	addi	a0,a0,20 # 2310 <malloc+0x122>
     304:	633010ef          	jal	2136 <printf>
     308:	4505                	li	a0,1
     30a:	183010ef          	jal	1c8c <exit>

000000000000030e <test_unprivileged_self_setuid>:

void
test_unprivileged_self_setuid(void)
{
     30e:	1101                	addi	sp,sp,-32
     310:	ec06                	sd	ra,24(sp)
     312:	e822                	sd	s0,16(sp)
     314:	1000                	addi	s0,sp,32
  int pid = fork();
     316:	16f010ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork child for self setuid");
     31a:	04054d63          	bltz	a0,374 <test_unprivileged_self_setuid+0x66>
  if (pid == 0) {
     31e:	0e051a63          	bnez	a0,412 <test_unprivileged_self_setuid+0x104>
    ASSERT(setuid(100) == 0, "transition to UID 100");
     322:	06400513          	li	a0,100
     326:	247010ef          	jal	1d6c <setuid>
     32a:	e925                	bnez	a0,39a <test_unprivileged_self_setuid+0x8c>
    ASSERT(getuid() == 100, "confirm UID is 100");
     32c:	249010ef          	jal	1d74 <getuid>
     330:	06400793          	li	a5,100
     334:	08f51663          	bne	a0,a5,3c0 <test_unprivileged_self_setuid+0xb2>

    // Setting own identity succeeds as authorized no-op
    ASSERT(setuid(100) == 0, "setuid(100) succeeds for UID 100");
     338:	06400513          	li	a0,100
     33c:	231010ef          	jal	1d6c <setuid>
     340:	e15d                	bnez	a0,3e6 <test_unprivileged_self_setuid+0xd8>
    ASSERT(getuid() == 100, "UID confirmed 100");
     342:	233010ef          	jal	1d74 <getuid>
     346:	06400793          	li	a5,100
     34a:	0cf50163          	beq	a0,a5,40c <test_unprivileged_self_setuid+0xfe>
     34e:	04c00693          	li	a3,76
     352:	00002617          	auipc	a2,0x2
     356:	f8e60613          	addi	a2,a2,-114 # 22e0 <malloc+0xf2>
     35a:	00002597          	auipc	a1,0x2
     35e:	26e58593          	addi	a1,a1,622 # 25c8 <malloc+0x3da>
     362:	00002517          	auipc	a0,0x2
     366:	fae50513          	addi	a0,a0,-82 # 2310 <malloc+0x122>
     36a:	5cd010ef          	jal	2136 <printf>
     36e:	4505                	li	a0,1
     370:	11d010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork child for self setuid");
     374:	04500693          	li	a3,69
     378:	00002617          	auipc	a2,0x2
     37c:	f6860613          	addi	a2,a2,-152 # 22e0 <malloc+0xf2>
     380:	00002597          	auipc	a1,0x2
     384:	20058593          	addi	a1,a1,512 # 2580 <malloc+0x392>
     388:	00002517          	auipc	a0,0x2
     38c:	f8850513          	addi	a0,a0,-120 # 2310 <malloc+0x122>
     390:	5a7010ef          	jal	2136 <printf>
     394:	4505                	li	a0,1
     396:	0f7010ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "transition to UID 100");
     39a:	04700693          	li	a3,71
     39e:	00002617          	auipc	a2,0x2
     3a2:	f4260613          	addi	a2,a2,-190 # 22e0 <malloc+0xf2>
     3a6:	00002597          	auipc	a1,0x2
     3aa:	0ca58593          	addi	a1,a1,202 # 2470 <malloc+0x282>
     3ae:	00002517          	auipc	a0,0x2
     3b2:	f6250513          	addi	a0,a0,-158 # 2310 <malloc+0x122>
     3b6:	581010ef          	jal	2136 <printf>
     3ba:	4505                	li	a0,1
     3bc:	0d1010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 100, "confirm UID is 100");
     3c0:	04800693          	li	a3,72
     3c4:	00002617          	auipc	a2,0x2
     3c8:	f1c60613          	addi	a2,a2,-228 # 22e0 <malloc+0xf2>
     3cc:	00002597          	auipc	a1,0x2
     3d0:	0bc58593          	addi	a1,a1,188 # 2488 <malloc+0x29a>
     3d4:	00002517          	auipc	a0,0x2
     3d8:	f3c50513          	addi	a0,a0,-196 # 2310 <malloc+0x122>
     3dc:	55b010ef          	jal	2136 <printf>
     3e0:	4505                	li	a0,1
     3e2:	0ab010ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "setuid(100) succeeds for UID 100");
     3e6:	04b00693          	li	a3,75
     3ea:	00002617          	auipc	a2,0x2
     3ee:	ef660613          	addi	a2,a2,-266 # 22e0 <malloc+0xf2>
     3f2:	00002597          	auipc	a1,0x2
     3f6:	1ae58593          	addi	a1,a1,430 # 25a0 <malloc+0x3b2>
     3fa:	00002517          	auipc	a0,0x2
     3fe:	f1650513          	addi	a0,a0,-234 # 2310 <malloc+0x122>
     402:	535010ef          	jal	2136 <printf>
     406:	4505                	li	a0,1
     408:	085010ef          	jal	1c8c <exit>

    exit(0);
     40c:	4501                	li	a0,0
     40e:	07f010ef          	jal	1c8c <exit>
  }
  int status = 0;
     412:	fe042623          	sw	zero,-20(s0)
  wait(&status);
     416:	fec40513          	addi	a0,s0,-20
     41a:	07b010ef          	jal	1c94 <wait>
  ASSERT(status == 0, "child exited cleanly");
     41e:	fec42783          	lw	a5,-20(s0)
     422:	eb99                	bnez	a5,438 <test_unprivileged_self_setuid+0x12a>
  printf("[TC-004] PASS: Unprivileged process successfully called setuid() with own UID.\n");
     424:	00002517          	auipc	a0,0x2
     428:	1bc50513          	addi	a0,a0,444 # 25e0 <malloc+0x3f2>
     42c:	50b010ef          	jal	2136 <printf>
}
     430:	60e2                	ld	ra,24(sp)
     432:	6442                	ld	s0,16(sp)
     434:	6105                	addi	sp,sp,32
     436:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
     438:	05200693          	li	a3,82
     43c:	00002617          	auipc	a2,0x2
     440:	ea460613          	addi	a2,a2,-348 # 22e0 <malloc+0xf2>
     444:	00002597          	auipc	a1,0x2
     448:	fa458593          	addi	a1,a1,-92 # 23e8 <malloc+0x1fa>
     44c:	00002517          	auipc	a0,0x2
     450:	ec450513          	addi	a0,a0,-316 # 2310 <malloc+0x122>
     454:	4e3010ef          	jal	2136 <printf>
     458:	4505                	li	a0,1
     45a:	033010ef          	jal	1c8c <exit>

000000000000045e <test_negative_uid_rejection>:

void
test_negative_uid_rejection(void)
{
     45e:	1101                	addi	sp,sp,-32
     460:	ec06                	sd	ra,24(sp)
     462:	e822                	sd	s0,16(sp)
     464:	e426                	sd	s1,8(sp)
     466:	1000                	addi	s0,sp,32
  int orig = getuid();
     468:	10d010ef          	jal	1d74 <getuid>
     46c:	84aa                	mv	s1,a0
  ASSERT(setuid(-1) == -1, "setuid(-1) rejected");
     46e:	557d                	li	a0,-1
     470:	0fd010ef          	jal	1d6c <setuid>
     474:	57fd                	li	a5,-1
     476:	02f51863          	bne	a0,a5,4a6 <test_negative_uid_rejection+0x48>
  ASSERT(setuid(-100) == -1, "setuid(-100) rejected");
     47a:	f9c00513          	li	a0,-100
     47e:	0ef010ef          	jal	1d6c <setuid>
     482:	57fd                	li	a5,-1
     484:	04f51463          	bne	a0,a5,4cc <test_negative_uid_rejection+0x6e>
  ASSERT(getuid() == orig, "UID unchanged after negative arguments");
     488:	0ed010ef          	jal	1d74 <getuid>
     48c:	06951363          	bne	a0,s1,4f2 <test_negative_uid_rejection+0x94>
  printf("[TC-005] PASS: Negative UID arguments rejected with -1.\n");
     490:	00002517          	auipc	a0,0x2
     494:	1f850513          	addi	a0,a0,504 # 2688 <malloc+0x49a>
     498:	49f010ef          	jal	2136 <printf>
}
     49c:	60e2                	ld	ra,24(sp)
     49e:	6442                	ld	s0,16(sp)
     4a0:	64a2                	ld	s1,8(sp)
     4a2:	6105                	addi	sp,sp,32
     4a4:	8082                	ret
  ASSERT(setuid(-1) == -1, "setuid(-1) rejected");
     4a6:	05a00693          	li	a3,90
     4aa:	00002617          	auipc	a2,0x2
     4ae:	e3660613          	addi	a2,a2,-458 # 22e0 <malloc+0xf2>
     4b2:	00002597          	auipc	a1,0x2
     4b6:	17e58593          	addi	a1,a1,382 # 2630 <malloc+0x442>
     4ba:	00002517          	auipc	a0,0x2
     4be:	e5650513          	addi	a0,a0,-426 # 2310 <malloc+0x122>
     4c2:	475010ef          	jal	2136 <printf>
     4c6:	4505                	li	a0,1
     4c8:	7c4010ef          	jal	1c8c <exit>
  ASSERT(setuid(-100) == -1, "setuid(-100) rejected");
     4cc:	05b00693          	li	a3,91
     4d0:	00002617          	auipc	a2,0x2
     4d4:	e1060613          	addi	a2,a2,-496 # 22e0 <malloc+0xf2>
     4d8:	00002597          	auipc	a1,0x2
     4dc:	17058593          	addi	a1,a1,368 # 2648 <malloc+0x45a>
     4e0:	00002517          	auipc	a0,0x2
     4e4:	e3050513          	addi	a0,a0,-464 # 2310 <malloc+0x122>
     4e8:	44f010ef          	jal	2136 <printf>
     4ec:	4505                	li	a0,1
     4ee:	79e010ef          	jal	1c8c <exit>
  ASSERT(getuid() == orig, "UID unchanged after negative arguments");
     4f2:	05c00693          	li	a3,92
     4f6:	00002617          	auipc	a2,0x2
     4fa:	dea60613          	addi	a2,a2,-534 # 22e0 <malloc+0xf2>
     4fe:	00002597          	auipc	a1,0x2
     502:	16258593          	addi	a1,a1,354 # 2660 <malloc+0x472>
     506:	00002517          	auipc	a0,0x2
     50a:	e0a50513          	addi	a0,a0,-502 # 2310 <malloc+0x122>
     50e:	429010ef          	jal	2136 <printf>
     512:	4505                	li	a0,1
     514:	778010ef          	jal	1c8c <exit>

0000000000000518 <test_fork_uid_inheritance>:

void
test_fork_uid_inheritance(void)
{
     518:	1101                	addi	sp,sp,-32
     51a:	ec06                	sd	ra,24(sp)
     51c:	e822                	sd	s0,16(sp)
     51e:	1000                	addi	s0,sp,32
  int pid = fork();
     520:	764010ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork worker");
     524:	04054e63          	bltz	a0,580 <test_fork_uid_inheritance+0x68>
  if (pid == 0) {
     528:	12051a63          	bnez	a0,65c <test_fork_uid_inheritance+0x144>
    ASSERT(setuid(105) == 0, "worker transitions to UID 105");
     52c:	06900513          	li	a0,105
     530:	03d010ef          	jal	1d6c <setuid>
     534:	e92d                	bnez	a0,5a6 <test_fork_uid_inheritance+0x8e>
    ASSERT(getuid() == 105, "confirm worker UID is 105");
     536:	03f010ef          	jal	1d74 <getuid>
     53a:	06900793          	li	a5,105
     53e:	08f51763          	bne	a0,a5,5cc <test_fork_uid_inheritance+0xb4>

    int cpid = fork();
     542:	742010ef          	jal	1c84 <fork>
    ASSERT(cpid >= 0, "worker forks grandchild");
     546:	0a054663          	bltz	a0,5f2 <test_fork_uid_inheritance+0xda>
    if (cpid == 0) {
     54a:	0c051a63          	bnez	a0,61e <test_fork_uid_inheritance+0x106>
      ASSERT(getuid() == 105, "grandchild inherited parent's UID 105 across fork");
     54e:	027010ef          	jal	1d74 <getuid>
     552:	06900793          	li	a5,105
     556:	0cf50163          	beq	a0,a5,618 <test_fork_uid_inheritance+0x100>
     55a:	06c00693          	li	a3,108
     55e:	00002617          	auipc	a2,0x2
     562:	d8260613          	addi	a2,a2,-638 # 22e0 <malloc+0xf2>
     566:	00002597          	auipc	a1,0x2
     56a:	1ca58593          	addi	a1,a1,458 # 2730 <malloc+0x542>
     56e:	00002517          	auipc	a0,0x2
     572:	da250513          	addi	a0,a0,-606 # 2310 <malloc+0x122>
     576:	3c1010ef          	jal	2136 <printf>
     57a:	4505                	li	a0,1
     57c:	710010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork worker");
     580:	06400693          	li	a3,100
     584:	00002617          	auipc	a2,0x2
     588:	d5c60613          	addi	a2,a2,-676 # 22e0 <malloc+0xf2>
     58c:	00002597          	auipc	a1,0x2
     590:	13c58593          	addi	a1,a1,316 # 26c8 <malloc+0x4da>
     594:	00002517          	auipc	a0,0x2
     598:	d7c50513          	addi	a0,a0,-644 # 2310 <malloc+0x122>
     59c:	39b010ef          	jal	2136 <printf>
     5a0:	4505                	li	a0,1
     5a2:	6ea010ef          	jal	1c8c <exit>
    ASSERT(setuid(105) == 0, "worker transitions to UID 105");
     5a6:	06600693          	li	a3,102
     5aa:	00002617          	auipc	a2,0x2
     5ae:	d3660613          	addi	a2,a2,-714 # 22e0 <malloc+0xf2>
     5b2:	00002597          	auipc	a1,0x2
     5b6:	12658593          	addi	a1,a1,294 # 26d8 <malloc+0x4ea>
     5ba:	00002517          	auipc	a0,0x2
     5be:	d5650513          	addi	a0,a0,-682 # 2310 <malloc+0x122>
     5c2:	375010ef          	jal	2136 <printf>
     5c6:	4505                	li	a0,1
     5c8:	6c4010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 105, "confirm worker UID is 105");
     5cc:	06700693          	li	a3,103
     5d0:	00002617          	auipc	a2,0x2
     5d4:	d1060613          	addi	a2,a2,-752 # 22e0 <malloc+0xf2>
     5d8:	00002597          	auipc	a1,0x2
     5dc:	12058593          	addi	a1,a1,288 # 26f8 <malloc+0x50a>
     5e0:	00002517          	auipc	a0,0x2
     5e4:	d3050513          	addi	a0,a0,-720 # 2310 <malloc+0x122>
     5e8:	34f010ef          	jal	2136 <printf>
     5ec:	4505                	li	a0,1
     5ee:	69e010ef          	jal	1c8c <exit>
    ASSERT(cpid >= 0, "worker forks grandchild");
     5f2:	06a00693          	li	a3,106
     5f6:	00002617          	auipc	a2,0x2
     5fa:	cea60613          	addi	a2,a2,-790 # 22e0 <malloc+0xf2>
     5fe:	00002597          	auipc	a1,0x2
     602:	11a58593          	addi	a1,a1,282 # 2718 <malloc+0x52a>
     606:	00002517          	auipc	a0,0x2
     60a:	d0a50513          	addi	a0,a0,-758 # 2310 <malloc+0x122>
     60e:	329010ef          	jal	2136 <printf>
     612:	4505                	li	a0,1
     614:	678010ef          	jal	1c8c <exit>
      exit(0);
     618:	4501                	li	a0,0
     61a:	672010ef          	jal	1c8c <exit>
    }
    int cstatus = 0;
     61e:	fe042423          	sw	zero,-24(s0)
    wait(&cstatus);
     622:	fe840513          	addi	a0,s0,-24
     626:	66e010ef          	jal	1c94 <wait>
    ASSERT(cstatus == 0, "grandchild exited cleanly");
     62a:	fe842783          	lw	a5,-24(s0)
     62e:	c785                	beqz	a5,656 <test_fork_uid_inheritance+0x13e>
     630:	07100693          	li	a3,113
     634:	00002617          	auipc	a2,0x2
     638:	cac60613          	addi	a2,a2,-852 # 22e0 <malloc+0xf2>
     63c:	00002597          	auipc	a1,0x2
     640:	12c58593          	addi	a1,a1,300 # 2768 <malloc+0x57a>
     644:	00002517          	auipc	a0,0x2
     648:	ccc50513          	addi	a0,a0,-820 # 2310 <malloc+0x122>
     64c:	2eb010ef          	jal	2136 <printf>
     650:	4505                	li	a0,1
     652:	63a010ef          	jal	1c8c <exit>
    exit(0);
     656:	4501                	li	a0,0
     658:	634010ef          	jal	1c8c <exit>
  }
  int status = 0;
     65c:	fe042623          	sw	zero,-20(s0)
  wait(&status);
     660:	fec40513          	addi	a0,s0,-20
     664:	630010ef          	jal	1c94 <wait>
  ASSERT(status == 0, "worker exited cleanly");
     668:	fec42783          	lw	a5,-20(s0)
     66c:	eb99                	bnez	a5,682 <test_fork_uid_inheritance+0x16a>
  printf("[TC-006] PASS: Child process inherits parent UID across fork().\n");
     66e:	00002517          	auipc	a0,0x2
     672:	13250513          	addi	a0,a0,306 # 27a0 <malloc+0x5b2>
     676:	2c1010ef          	jal	2136 <printf>
}
     67a:	60e2                	ld	ra,24(sp)
     67c:	6442                	ld	s0,16(sp)
     67e:	6105                	addi	sp,sp,32
     680:	8082                	ret
  ASSERT(status == 0, "worker exited cleanly");
     682:	07600693          	li	a3,118
     686:	00002617          	auipc	a2,0x2
     68a:	c5a60613          	addi	a2,a2,-934 # 22e0 <malloc+0xf2>
     68e:	00002597          	auipc	a1,0x2
     692:	0fa58593          	addi	a1,a1,250 # 2788 <malloc+0x59a>
     696:	00002517          	auipc	a0,0x2
     69a:	c7a50513          	addi	a0,a0,-902 # 2310 <malloc+0x122>
     69e:	299010ef          	jal	2136 <printf>
     6a2:	4505                	li	a0,1
     6a4:	5e8010ef          	jal	1c8c <exit>

00000000000006a8 <test_file_creator_ownership>:

void
test_file_creator_ownership(void)
{
     6a8:	7179                	addi	sp,sp,-48
     6aa:	f406                	sd	ra,40(sp)
     6ac:	f022                	sd	s0,32(sp)
     6ae:	1800                	addi	s0,sp,48
  unlink("test_owner.txt");
     6b0:	00002517          	auipc	a0,0x2
     6b4:	13850513          	addi	a0,a0,312 # 27e8 <malloc+0x5fa>
     6b8:	624010ef          	jal	1cdc <unlink>

  int pid = fork();
     6bc:	5c8010ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork creator");
     6c0:	06054e63          	bltz	a0,73c <test_file_creator_ownership+0x94>
  if (pid == 0) {
     6c4:	10051c63          	bnez	a0,7dc <test_file_creator_ownership+0x134>
    ASSERT(setuid(100) == 0, "creator transitions to UID 100");
     6c8:	06400513          	li	a0,100
     6cc:	6a0010ef          	jal	1d6c <setuid>
     6d0:	e951                	bnez	a0,764 <test_file_creator_ownership+0xbc>
     6d2:	ec26                	sd	s1,24(sp)
    int fd = open("test_owner.txt", O_CREATE | O_RDWR);
     6d4:	20200593          	li	a1,514
     6d8:	00002517          	auipc	a0,0x2
     6dc:	11050513          	addi	a0,a0,272 # 27e8 <malloc+0x5fa>
     6e0:	5ec010ef          	jal	1ccc <open>
     6e4:	84aa                	mv	s1,a0
    ASSERT(fd >= 0, "open test_owner.txt for creation");
     6e6:	0a054363          	bltz	a0,78c <test_file_creator_ownership+0xe4>
    ASSERT(write(fd, "test_data\n", 10) == 10, "write test data");
     6ea:	4629                	li	a2,10
     6ec:	00002597          	auipc	a1,0x2
     6f0:	16458593          	addi	a1,a1,356 # 2850 <malloc+0x662>
     6f4:	5b8010ef          	jal	1cac <write>
     6f8:	47a9                	li	a5,10
     6fa:	0af51c63          	bne	a0,a5,7b2 <test_file_creator_ownership+0x10a>
    close(fd);
     6fe:	8526                	mv	a0,s1
     700:	5b4010ef          	jal	1cb4 <close>

    // Creator should be owner and therefore permitted to chmod
    ASSERT(chmod("test_owner.txt", 0600) == 0, "creator can chmod own file to 0600");
     704:	18000593          	li	a1,384
     708:	00002517          	auipc	a0,0x2
     70c:	0e050513          	addi	a0,a0,224 # 27e8 <malloc+0x5fa>
     710:	66c010ef          	jal	1d7c <chmod>
     714:	c171                	beqz	a0,7d8 <test_file_creator_ownership+0x130>
     716:	08900693          	li	a3,137
     71a:	00002617          	auipc	a2,0x2
     71e:	bc660613          	addi	a2,a2,-1082 # 22e0 <malloc+0xf2>
     722:	00002597          	auipc	a1,0x2
     726:	14e58593          	addi	a1,a1,334 # 2870 <malloc+0x682>
     72a:	00002517          	auipc	a0,0x2
     72e:	be650513          	addi	a0,a0,-1050 # 2310 <malloc+0x122>
     732:	205010ef          	jal	2136 <printf>
     736:	4505                	li	a0,1
     738:	554010ef          	jal	1c8c <exit>
     73c:	ec26                	sd	s1,24(sp)
  ASSERT(pid >= 0, "fork creator");
     73e:	08000693          	li	a3,128
     742:	00002617          	auipc	a2,0x2
     746:	b9e60613          	addi	a2,a2,-1122 # 22e0 <malloc+0xf2>
     74a:	00002597          	auipc	a1,0x2
     74e:	0ae58593          	addi	a1,a1,174 # 27f8 <malloc+0x60a>
     752:	00002517          	auipc	a0,0x2
     756:	bbe50513          	addi	a0,a0,-1090 # 2310 <malloc+0x122>
     75a:	1dd010ef          	jal	2136 <printf>
     75e:	4505                	li	a0,1
     760:	52c010ef          	jal	1c8c <exit>
     764:	ec26                	sd	s1,24(sp)
    ASSERT(setuid(100) == 0, "creator transitions to UID 100");
     766:	08200693          	li	a3,130
     76a:	00002617          	auipc	a2,0x2
     76e:	b7660613          	addi	a2,a2,-1162 # 22e0 <malloc+0xf2>
     772:	00002597          	auipc	a1,0x2
     776:	09658593          	addi	a1,a1,150 # 2808 <malloc+0x61a>
     77a:	00002517          	auipc	a0,0x2
     77e:	b9650513          	addi	a0,a0,-1130 # 2310 <malloc+0x122>
     782:	1b5010ef          	jal	2136 <printf>
     786:	4505                	li	a0,1
     788:	504010ef          	jal	1c8c <exit>
    ASSERT(fd >= 0, "open test_owner.txt for creation");
     78c:	08400693          	li	a3,132
     790:	00002617          	auipc	a2,0x2
     794:	b5060613          	addi	a2,a2,-1200 # 22e0 <malloc+0xf2>
     798:	00002597          	auipc	a1,0x2
     79c:	09058593          	addi	a1,a1,144 # 2828 <malloc+0x63a>
     7a0:	00002517          	auipc	a0,0x2
     7a4:	b7050513          	addi	a0,a0,-1168 # 2310 <malloc+0x122>
     7a8:	18f010ef          	jal	2136 <printf>
     7ac:	4505                	li	a0,1
     7ae:	4de010ef          	jal	1c8c <exit>
    ASSERT(write(fd, "test_data\n", 10) == 10, "write test data");
     7b2:	08500693          	li	a3,133
     7b6:	00002617          	auipc	a2,0x2
     7ba:	b2a60613          	addi	a2,a2,-1238 # 22e0 <malloc+0xf2>
     7be:	00002597          	auipc	a1,0x2
     7c2:	0a258593          	addi	a1,a1,162 # 2860 <malloc+0x672>
     7c6:	00002517          	auipc	a0,0x2
     7ca:	b4a50513          	addi	a0,a0,-1206 # 2310 <malloc+0x122>
     7ce:	169010ef          	jal	2136 <printf>
     7d2:	4505                	li	a0,1
     7d4:	4b8010ef          	jal	1c8c <exit>
    exit(0);
     7d8:	4b4010ef          	jal	1c8c <exit>
  }
  int status = 0;
     7dc:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     7e0:	fdc40513          	addi	a0,s0,-36
     7e4:	4b0010ef          	jal	1c94 <wait>
  ASSERT(status == 0, "creator exited cleanly");
     7e8:	fdc42783          	lw	a5,-36(s0)
     7ec:	eb99                	bnez	a5,802 <test_file_creator_ownership+0x15a>
  printf("[TC-007] PASS: Newly created file is owned by creator process UID.\n");
     7ee:	00002517          	auipc	a0,0x2
     7f2:	0c250513          	addi	a0,a0,194 # 28b0 <malloc+0x6c2>
     7f6:	141010ef          	jal	2136 <printf>
}
     7fa:	70a2                	ld	ra,40(sp)
     7fc:	7402                	ld	s0,32(sp)
     7fe:	6145                	addi	sp,sp,48
     800:	8082                	ret
     802:	ec26                	sd	s1,24(sp)
  ASSERT(status == 0, "creator exited cleanly");
     804:	08e00693          	li	a3,142
     808:	00002617          	auipc	a2,0x2
     80c:	ad860613          	addi	a2,a2,-1320 # 22e0 <malloc+0xf2>
     810:	00002597          	auipc	a1,0x2
     814:	08858593          	addi	a1,a1,136 # 2898 <malloc+0x6aa>
     818:	00002517          	auipc	a0,0x2
     81c:	af850513          	addi	a0,a0,-1288 # 2310 <malloc+0x122>
     820:	117010ef          	jal	2136 <printf>
     824:	4505                	li	a0,1
     826:	466010ef          	jal	1c8c <exit>

000000000000082a <test_owner_rw_access>:

void
test_owner_rw_access(void)
{
     82a:	7179                	addi	sp,sp,-48
     82c:	f406                	sd	ra,40(sp)
     82e:	f022                	sd	s0,32(sp)
     830:	1800                	addi	s0,sp,48
  int pid = fork();
     832:	452010ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork owner worker");
     836:	08054863          	bltz	a0,8c6 <test_owner_rw_access+0x9c>
  if (pid == 0) {
     83a:	14051d63          	bnez	a0,994 <test_owner_rw_access+0x16a>
    ASSERT(setuid(100) == 0, "assume owner UID 100");
     83e:	06400513          	li	a0,100
     842:	52a010ef          	jal	1d6c <setuid>
     846:	e545                	bnez	a0,8ee <test_owner_rw_access+0xc4>
     848:	ec26                	sd	s1,24(sp)

    // Owner read on 0600 file
    int fd_r = open("test_owner.txt", O_RDONLY);
     84a:	4581                	li	a1,0
     84c:	00002517          	auipc	a0,0x2
     850:	f9c50513          	addi	a0,a0,-100 # 27e8 <malloc+0x5fa>
     854:	478010ef          	jal	1ccc <open>
     858:	84aa                	mv	s1,a0
    ASSERT(fd_r >= 0, "owner can open 0600 file O_RDONLY");
     85a:	0a054e63          	bltz	a0,916 <test_owner_rw_access+0xec>
    int n = read(fd_r, buf, sizeof(buf));
     85e:	20000613          	li	a2,512
     862:	00003597          	auipc	a1,0x3
     866:	7ae58593          	addi	a1,a1,1966 # 4010 <buf>
     86a:	43a010ef          	jal	1ca4 <read>
    ASSERT(n > 0, "owner can read 0600 file");
     86e:	0ca05763          	blez	a0,93c <test_owner_rw_access+0x112>
    close(fd_r);
     872:	8526                	mv	a0,s1
     874:	440010ef          	jal	1cb4 <close>

    // Owner write on 0600 file
    int fd_w = open("test_owner.txt", O_WRONLY);
     878:	4585                	li	a1,1
     87a:	00002517          	auipc	a0,0x2
     87e:	f6e50513          	addi	a0,a0,-146 # 27e8 <malloc+0x5fa>
     882:	44a010ef          	jal	1ccc <open>
     886:	84aa                	mv	s1,a0
    ASSERT(fd_w >= 0, "owner can open 0600 file O_WRONLY");
     888:	0c054d63          	bltz	a0,962 <test_owner_rw_access+0x138>
    ASSERT(write(fd_w, "more\n", 5) == 5, "owner can write 0600 file");
     88c:	4615                	li	a2,5
     88e:	00002597          	auipc	a1,0x2
     892:	10a58593          	addi	a1,a1,266 # 2998 <malloc+0x7aa>
     896:	416010ef          	jal	1cac <write>
     89a:	4795                	li	a5,5
     89c:	0ef50663          	beq	a0,a5,988 <test_owner_rw_access+0x15e>
     8a0:	0a400693          	li	a3,164
     8a4:	00002617          	auipc	a2,0x2
     8a8:	a3c60613          	addi	a2,a2,-1476 # 22e0 <malloc+0xf2>
     8ac:	00002597          	auipc	a1,0x2
     8b0:	0f458593          	addi	a1,a1,244 # 29a0 <malloc+0x7b2>
     8b4:	00002517          	auipc	a0,0x2
     8b8:	a5c50513          	addi	a0,a0,-1444 # 2310 <malloc+0x122>
     8bc:	07b010ef          	jal	2136 <printf>
     8c0:	4505                	li	a0,1
     8c2:	3ca010ef          	jal	1c8c <exit>
     8c6:	ec26                	sd	s1,24(sp)
  ASSERT(pid >= 0, "fork owner worker");
     8c8:	09600693          	li	a3,150
     8cc:	00002617          	auipc	a2,0x2
     8d0:	a1460613          	addi	a2,a2,-1516 # 22e0 <malloc+0xf2>
     8d4:	00002597          	auipc	a1,0x2
     8d8:	02458593          	addi	a1,a1,36 # 28f8 <malloc+0x70a>
     8dc:	00002517          	auipc	a0,0x2
     8e0:	a3450513          	addi	a0,a0,-1484 # 2310 <malloc+0x122>
     8e4:	053010ef          	jal	2136 <printf>
     8e8:	4505                	li	a0,1
     8ea:	3a2010ef          	jal	1c8c <exit>
     8ee:	ec26                	sd	s1,24(sp)
    ASSERT(setuid(100) == 0, "assume owner UID 100");
     8f0:	09800693          	li	a3,152
     8f4:	00002617          	auipc	a2,0x2
     8f8:	9ec60613          	addi	a2,a2,-1556 # 22e0 <malloc+0xf2>
     8fc:	00002597          	auipc	a1,0x2
     900:	01458593          	addi	a1,a1,20 # 2910 <malloc+0x722>
     904:	00002517          	auipc	a0,0x2
     908:	a0c50513          	addi	a0,a0,-1524 # 2310 <malloc+0x122>
     90c:	02b010ef          	jal	2136 <printf>
     910:	4505                	li	a0,1
     912:	37a010ef          	jal	1c8c <exit>
    ASSERT(fd_r >= 0, "owner can open 0600 file O_RDONLY");
     916:	09c00693          	li	a3,156
     91a:	00002617          	auipc	a2,0x2
     91e:	9c660613          	addi	a2,a2,-1594 # 22e0 <malloc+0xf2>
     922:	00002597          	auipc	a1,0x2
     926:	00658593          	addi	a1,a1,6 # 2928 <malloc+0x73a>
     92a:	00002517          	auipc	a0,0x2
     92e:	9e650513          	addi	a0,a0,-1562 # 2310 <malloc+0x122>
     932:	005010ef          	jal	2136 <printf>
     936:	4505                	li	a0,1
     938:	354010ef          	jal	1c8c <exit>
    ASSERT(n > 0, "owner can read 0600 file");
     93c:	09e00693          	li	a3,158
     940:	00002617          	auipc	a2,0x2
     944:	9a060613          	addi	a2,a2,-1632 # 22e0 <malloc+0xf2>
     948:	00002597          	auipc	a1,0x2
     94c:	00858593          	addi	a1,a1,8 # 2950 <malloc+0x762>
     950:	00002517          	auipc	a0,0x2
     954:	9c050513          	addi	a0,a0,-1600 # 2310 <malloc+0x122>
     958:	7de010ef          	jal	2136 <printf>
     95c:	4505                	li	a0,1
     95e:	32e010ef          	jal	1c8c <exit>
    ASSERT(fd_w >= 0, "owner can open 0600 file O_WRONLY");
     962:	0a300693          	li	a3,163
     966:	00002617          	auipc	a2,0x2
     96a:	97a60613          	addi	a2,a2,-1670 # 22e0 <malloc+0xf2>
     96e:	00002597          	auipc	a1,0x2
     972:	00258593          	addi	a1,a1,2 # 2970 <malloc+0x782>
     976:	00002517          	auipc	a0,0x2
     97a:	99a50513          	addi	a0,a0,-1638 # 2310 <malloc+0x122>
     97e:	7b8010ef          	jal	2136 <printf>
     982:	4505                	li	a0,1
     984:	308010ef          	jal	1c8c <exit>
    close(fd_w);
     988:	8526                	mv	a0,s1
     98a:	32a010ef          	jal	1cb4 <close>

    exit(0);
     98e:	4501                	li	a0,0
     990:	2fc010ef          	jal	1c8c <exit>
  }
  int status = 0;
     994:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     998:	fdc40513          	addi	a0,s0,-36
     99c:	2f8010ef          	jal	1c94 <wait>
  ASSERT(status == 0, "owner worker exited cleanly");
     9a0:	fdc42783          	lw	a5,-36(s0)
     9a4:	eb99                	bnez	a5,9ba <test_owner_rw_access+0x190>
  printf("[TC-008] PASS: Owner can read and write file with 0600 permissions.\n");
     9a6:	00002517          	auipc	a0,0x2
     9aa:	03a50513          	addi	a0,a0,58 # 29e0 <malloc+0x7f2>
     9ae:	788010ef          	jal	2136 <printf>
}
     9b2:	70a2                	ld	ra,40(sp)
     9b4:	7402                	ld	s0,32(sp)
     9b6:	6145                	addi	sp,sp,48
     9b8:	8082                	ret
     9ba:	ec26                	sd	s1,24(sp)
  ASSERT(status == 0, "owner worker exited cleanly");
     9bc:	0ab00693          	li	a3,171
     9c0:	00002617          	auipc	a2,0x2
     9c4:	92060613          	addi	a2,a2,-1760 # 22e0 <malloc+0xf2>
     9c8:	00002597          	auipc	a1,0x2
     9cc:	ff858593          	addi	a1,a1,-8 # 29c0 <malloc+0x7d2>
     9d0:	00002517          	auipc	a0,0x2
     9d4:	94050513          	addi	a0,a0,-1728 # 2310 <malloc+0x122>
     9d8:	75e010ef          	jal	2136 <printf>
     9dc:	4505                	li	a0,1
     9de:	2ae010ef          	jal	1c8c <exit>

00000000000009e2 <test_non_owner_rejection>:

void
test_non_owner_rejection(void)
{
     9e2:	1101                	addi	sp,sp,-32
     9e4:	ec06                	sd	ra,24(sp)
     9e6:	e822                	sd	s0,16(sp)
     9e8:	1000                	addi	s0,sp,32
  int pid = fork();
     9ea:	29a010ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork non-owner worker");
     9ee:	06054a63          	bltz	a0,a62 <test_non_owner_rejection+0x80>
  if (pid == 0) {
     9f2:	10051763          	bnez	a0,b00 <test_non_owner_rejection+0x11e>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     9f6:	0c800513          	li	a0,200
     9fa:	372010ef          	jal	1d6c <setuid>
     9fe:	e549                	bnez	a0,a88 <test_non_owner_rejection+0xa6>

    int fd_r = open("test_owner.txt", O_RDONLY);
     a00:	4581                	li	a1,0
     a02:	00002517          	auipc	a0,0x2
     a06:	de650513          	addi	a0,a0,-538 # 27e8 <malloc+0x5fa>
     a0a:	2c2010ef          	jal	1ccc <open>
    ASSERT(fd_r == -1, "non-owner denied O_RDONLY on 0600 file");
     a0e:	57fd                	li	a5,-1
     a10:	08f51f63          	bne	a0,a5,aae <test_non_owner_rejection+0xcc>

    int fd_w = open("test_owner.txt", O_WRONLY);
     a14:	4585                	li	a1,1
     a16:	00002517          	auipc	a0,0x2
     a1a:	dd250513          	addi	a0,a0,-558 # 27e8 <malloc+0x5fa>
     a1e:	2ae010ef          	jal	1ccc <open>
    ASSERT(fd_w == -1, "non-owner denied O_WRONLY on 0600 file");
     a22:	57fd                	li	a5,-1
     a24:	0af51863          	bne	a0,a5,ad4 <test_non_owner_rejection+0xf2>

    int fd_rw = open("test_owner.txt", O_RDWR);
     a28:	4589                	li	a1,2
     a2a:	00002517          	auipc	a0,0x2
     a2e:	dbe50513          	addi	a0,a0,-578 # 27e8 <malloc+0x5fa>
     a32:	29a010ef          	jal	1ccc <open>
    ASSERT(fd_rw == -1, "non-owner denied O_RDWR on 0600 file");
     a36:	57fd                	li	a5,-1
     a38:	0cf50163          	beq	a0,a5,afa <test_non_owner_rejection+0x118>
     a3c:	0be00693          	li	a3,190
     a40:	00002617          	auipc	a2,0x2
     a44:	8a060613          	addi	a2,a2,-1888 # 22e0 <malloc+0xf2>
     a48:	00002597          	auipc	a1,0x2
     a4c:	06858593          	addi	a1,a1,104 # 2ab0 <malloc+0x8c2>
     a50:	00002517          	auipc	a0,0x2
     a54:	8c050513          	addi	a0,a0,-1856 # 2310 <malloc+0x122>
     a58:	6de010ef          	jal	2136 <printf>
     a5c:	4505                	li	a0,1
     a5e:	22e010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork non-owner worker");
     a62:	0b300693          	li	a3,179
     a66:	00002617          	auipc	a2,0x2
     a6a:	87a60613          	addi	a2,a2,-1926 # 22e0 <malloc+0xf2>
     a6e:	00002597          	auipc	a1,0x2
     a72:	fba58593          	addi	a1,a1,-70 # 2a28 <malloc+0x83a>
     a76:	00002517          	auipc	a0,0x2
     a7a:	89a50513          	addi	a0,a0,-1894 # 2310 <malloc+0x122>
     a7e:	6b8010ef          	jal	2136 <printf>
     a82:	4505                	li	a0,1
     a84:	208010ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     a88:	0b500693          	li	a3,181
     a8c:	00002617          	auipc	a2,0x2
     a90:	85460613          	addi	a2,a2,-1964 # 22e0 <malloc+0xf2>
     a94:	00002597          	auipc	a1,0x2
     a98:	fac58593          	addi	a1,a1,-84 # 2a40 <malloc+0x852>
     a9c:	00002517          	auipc	a0,0x2
     aa0:	87450513          	addi	a0,a0,-1932 # 2310 <malloc+0x122>
     aa4:	692010ef          	jal	2136 <printf>
     aa8:	4505                	li	a0,1
     aaa:	1e2010ef          	jal	1c8c <exit>
    ASSERT(fd_r == -1, "non-owner denied O_RDONLY on 0600 file");
     aae:	0b800693          	li	a3,184
     ab2:	00002617          	auipc	a2,0x2
     ab6:	82e60613          	addi	a2,a2,-2002 # 22e0 <malloc+0xf2>
     aba:	00002597          	auipc	a1,0x2
     abe:	fa658593          	addi	a1,a1,-90 # 2a60 <malloc+0x872>
     ac2:	00002517          	auipc	a0,0x2
     ac6:	84e50513          	addi	a0,a0,-1970 # 2310 <malloc+0x122>
     aca:	66c010ef          	jal	2136 <printf>
     ace:	4505                	li	a0,1
     ad0:	1bc010ef          	jal	1c8c <exit>
    ASSERT(fd_w == -1, "non-owner denied O_WRONLY on 0600 file");
     ad4:	0bb00693          	li	a3,187
     ad8:	00002617          	auipc	a2,0x2
     adc:	80860613          	addi	a2,a2,-2040 # 22e0 <malloc+0xf2>
     ae0:	00002597          	auipc	a1,0x2
     ae4:	fa858593          	addi	a1,a1,-88 # 2a88 <malloc+0x89a>
     ae8:	00002517          	auipc	a0,0x2
     aec:	82850513          	addi	a0,a0,-2008 # 2310 <malloc+0x122>
     af0:	646010ef          	jal	2136 <printf>
     af4:	4505                	li	a0,1
     af6:	196010ef          	jal	1c8c <exit>

    exit(0);
     afa:	4501                	li	a0,0
     afc:	190010ef          	jal	1c8c <exit>
  }
  int status = 0;
     b00:	fe042623          	sw	zero,-20(s0)
  wait(&status);
     b04:	fec40513          	addi	a0,s0,-20
     b08:	18c010ef          	jal	1c94 <wait>
  ASSERT(status == 0, "non-owner worker exited cleanly");
     b0c:	fec42783          	lw	a5,-20(s0)
     b10:	eb99                	bnez	a5,b26 <test_non_owner_rejection+0x144>
  printf("[TC-009] PASS: Non-owner denied read and write access on 0600 file.\n");
     b12:	00002517          	auipc	a0,0x2
     b16:	fe650513          	addi	a0,a0,-26 # 2af8 <malloc+0x90a>
     b1a:	61c010ef          	jal	2136 <printf>
}
     b1e:	60e2                	ld	ra,24(sp)
     b20:	6442                	ld	s0,16(sp)
     b22:	6105                	addi	sp,sp,32
     b24:	8082                	ret
  ASSERT(status == 0, "non-owner worker exited cleanly");
     b26:	0c400693          	li	a3,196
     b2a:	00001617          	auipc	a2,0x1
     b2e:	7b660613          	addi	a2,a2,1974 # 22e0 <malloc+0xf2>
     b32:	00002597          	auipc	a1,0x2
     b36:	fa658593          	addi	a1,a1,-90 # 2ad8 <malloc+0x8ea>
     b3a:	00001517          	auipc	a0,0x1
     b3e:	7d650513          	addi	a0,a0,2006 # 2310 <malloc+0x122>
     b42:	5f4010ef          	jal	2136 <printf>
     b46:	4505                	li	a0,1
     b48:	144010ef          	jal	1c8c <exit>

0000000000000b4c <test_world_read_only_access>:

void
test_world_read_only_access(void)
{
     b4c:	7179                	addi	sp,sp,-48
     b4e:	f406                	sd	ra,40(sp)
     b50:	f022                	sd	s0,32(sp)
     b52:	ec26                	sd	s1,24(sp)
     b54:	1800                	addi	s0,sp,48
  unlink("f_pub_0644.txt");
     b56:	00002517          	auipc	a0,0x2
     b5a:	fea50513          	addi	a0,a0,-22 # 2b40 <malloc+0x952>
     b5e:	17e010ef          	jal	1cdc <unlink>
  int fd = open("f_pub_0644.txt", O_CREATE | O_RDWR);
     b62:	20200593          	li	a1,514
     b66:	00002517          	auipc	a0,0x2
     b6a:	fda50513          	addi	a0,a0,-38 # 2b40 <malloc+0x952>
     b6e:	15e010ef          	jal	1ccc <open>
  ASSERT(fd >= 0, "create f_pub_0644.txt");
     b72:	0c054563          	bltz	a0,c3c <test_world_read_only_access+0xf0>
     b76:	84aa                	mv	s1,a0
  ASSERT(write(fd, "public_info\n", 12) == 12, "write public info");
     b78:	4631                	li	a2,12
     b7a:	00002597          	auipc	a1,0x2
     b7e:	fee58593          	addi	a1,a1,-18 # 2b68 <malloc+0x97a>
     b82:	12a010ef          	jal	1cac <write>
     b86:	47b1                	li	a5,12
     b88:	0cf51d63          	bne	a0,a5,c62 <test_world_read_only_access+0x116>
  close(fd);
     b8c:	8526                	mv	a0,s1
     b8e:	126010ef          	jal	1cb4 <close>

  ASSERT(chmod("f_pub_0644.txt", 0644) == 0, "chmod to 0644");
     b92:	1a400593          	li	a1,420
     b96:	00002517          	auipc	a0,0x2
     b9a:	faa50513          	addi	a0,a0,-86 # 2b40 <malloc+0x952>
     b9e:	1de010ef          	jal	1d7c <chmod>
     ba2:	0e051363          	bnez	a0,c88 <test_world_read_only_access+0x13c>

  int pid = fork();
     ba6:	0de010ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork world worker");
     baa:	10054263          	bltz	a0,cae <test_world_read_only_access+0x162>
  if (pid == 0) {
     bae:	1c051263          	bnez	a0,d72 <test_world_read_only_access+0x226>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     bb2:	0c800513          	li	a0,200
     bb6:	1b6010ef          	jal	1d6c <setuid>
     bba:	10051d63          	bnez	a0,cd4 <test_world_read_only_access+0x188>

    // Read access should be granted
    int rfd = open("f_pub_0644.txt", O_RDONLY);
     bbe:	4581                	li	a1,0
     bc0:	00002517          	auipc	a0,0x2
     bc4:	f8050513          	addi	a0,a0,-128 # 2b40 <malloc+0x952>
     bc8:	104010ef          	jal	1ccc <open>
     bcc:	84aa                	mv	s1,a0
    ASSERT(rfd >= 0, "non-owner granted O_RDONLY on 0644 file");
     bce:	12054663          	bltz	a0,cfa <test_world_read_only_access+0x1ae>
    int n = read(rfd, buf, sizeof(buf));
     bd2:	20000613          	li	a2,512
     bd6:	00003597          	auipc	a1,0x3
     bda:	43a58593          	addi	a1,a1,1082 # 4010 <buf>
     bde:	0c6010ef          	jal	1ca4 <read>
    ASSERT(n == 12, "read 12 bytes from 0644 file");
     be2:	47b1                	li	a5,12
     be4:	12f51e63          	bne	a0,a5,d20 <test_world_read_only_access+0x1d4>
    close(rfd);
     be8:	8526                	mv	a0,s1
     bea:	0ca010ef          	jal	1cb4 <close>

    // Write access should be denied
    int wfd = open("f_pub_0644.txt", O_WRONLY);
     bee:	4585                	li	a1,1
     bf0:	00002517          	auipc	a0,0x2
     bf4:	f5050513          	addi	a0,a0,-176 # 2b40 <malloc+0x952>
     bf8:	0d4010ef          	jal	1ccc <open>
    ASSERT(wfd == -1, "non-owner denied O_WRONLY on 0644 file");
     bfc:	57fd                	li	a5,-1
     bfe:	14f51463          	bne	a0,a5,d46 <test_world_read_only_access+0x1fa>

    int rwfd = open("f_pub_0644.txt", O_RDWR);
     c02:	4589                	li	a1,2
     c04:	00002517          	auipc	a0,0x2
     c08:	f3c50513          	addi	a0,a0,-196 # 2b40 <malloc+0x952>
     c0c:	0c0010ef          	jal	1ccc <open>
    ASSERT(rwfd == -1, "non-owner denied O_RDWR on 0644 file");
     c10:	57fd                	li	a5,-1
     c12:	14f50d63          	beq	a0,a5,d6c <test_world_read_only_access+0x220>
     c16:	0e400693          	li	a3,228
     c1a:	00001617          	auipc	a2,0x1
     c1e:	6c660613          	addi	a2,a2,1734 # 22e0 <malloc+0xf2>
     c22:	00002597          	auipc	a1,0x2
     c26:	00658593          	addi	a1,a1,6 # 2c28 <malloc+0xa3a>
     c2a:	00001517          	auipc	a0,0x1
     c2e:	6e650513          	addi	a0,a0,1766 # 2310 <malloc+0x122>
     c32:	504010ef          	jal	2136 <printf>
     c36:	4505                	li	a0,1
     c38:	054010ef          	jal	1c8c <exit>
  ASSERT(fd >= 0, "create f_pub_0644.txt");
     c3c:	0cd00693          	li	a3,205
     c40:	00001617          	auipc	a2,0x1
     c44:	6a060613          	addi	a2,a2,1696 # 22e0 <malloc+0xf2>
     c48:	00002597          	auipc	a1,0x2
     c4c:	f0858593          	addi	a1,a1,-248 # 2b50 <malloc+0x962>
     c50:	00001517          	auipc	a0,0x1
     c54:	6c050513          	addi	a0,a0,1728 # 2310 <malloc+0x122>
     c58:	4de010ef          	jal	2136 <printf>
     c5c:	4505                	li	a0,1
     c5e:	02e010ef          	jal	1c8c <exit>
  ASSERT(write(fd, "public_info\n", 12) == 12, "write public info");
     c62:	0ce00693          	li	a3,206
     c66:	00001617          	auipc	a2,0x1
     c6a:	67a60613          	addi	a2,a2,1658 # 22e0 <malloc+0xf2>
     c6e:	00002597          	auipc	a1,0x2
     c72:	f0a58593          	addi	a1,a1,-246 # 2b78 <malloc+0x98a>
     c76:	00001517          	auipc	a0,0x1
     c7a:	69a50513          	addi	a0,a0,1690 # 2310 <malloc+0x122>
     c7e:	4b8010ef          	jal	2136 <printf>
     c82:	4505                	li	a0,1
     c84:	008010ef          	jal	1c8c <exit>
  ASSERT(chmod("f_pub_0644.txt", 0644) == 0, "chmod to 0644");
     c88:	0d100693          	li	a3,209
     c8c:	00001617          	auipc	a2,0x1
     c90:	65460613          	addi	a2,a2,1620 # 22e0 <malloc+0xf2>
     c94:	00002597          	auipc	a1,0x2
     c98:	efc58593          	addi	a1,a1,-260 # 2b90 <malloc+0x9a2>
     c9c:	00001517          	auipc	a0,0x1
     ca0:	67450513          	addi	a0,a0,1652 # 2310 <malloc+0x122>
     ca4:	492010ef          	jal	2136 <printf>
     ca8:	4505                	li	a0,1
     caa:	7e3000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork world worker");
     cae:	0d400693          	li	a3,212
     cb2:	00001617          	auipc	a2,0x1
     cb6:	62e60613          	addi	a2,a2,1582 # 22e0 <malloc+0xf2>
     cba:	00002597          	auipc	a1,0x2
     cbe:	ee658593          	addi	a1,a1,-282 # 2ba0 <malloc+0x9b2>
     cc2:	00001517          	auipc	a0,0x1
     cc6:	64e50513          	addi	a0,a0,1614 # 2310 <malloc+0x122>
     cca:	46c010ef          	jal	2136 <printf>
     cce:	4505                	li	a0,1
     cd0:	7bd000ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     cd4:	0d600693          	li	a3,214
     cd8:	00001617          	auipc	a2,0x1
     cdc:	60860613          	addi	a2,a2,1544 # 22e0 <malloc+0xf2>
     ce0:	00002597          	auipc	a1,0x2
     ce4:	d6058593          	addi	a1,a1,-672 # 2a40 <malloc+0x852>
     ce8:	00001517          	auipc	a0,0x1
     cec:	62850513          	addi	a0,a0,1576 # 2310 <malloc+0x122>
     cf0:	446010ef          	jal	2136 <printf>
     cf4:	4505                	li	a0,1
     cf6:	797000ef          	jal	1c8c <exit>
    ASSERT(rfd >= 0, "non-owner granted O_RDONLY on 0644 file");
     cfa:	0da00693          	li	a3,218
     cfe:	00001617          	auipc	a2,0x1
     d02:	5e260613          	addi	a2,a2,1506 # 22e0 <malloc+0xf2>
     d06:	00002597          	auipc	a1,0x2
     d0a:	eb258593          	addi	a1,a1,-334 # 2bb8 <malloc+0x9ca>
     d0e:	00001517          	auipc	a0,0x1
     d12:	60250513          	addi	a0,a0,1538 # 2310 <malloc+0x122>
     d16:	420010ef          	jal	2136 <printf>
     d1a:	4505                	li	a0,1
     d1c:	771000ef          	jal	1c8c <exit>
    ASSERT(n == 12, "read 12 bytes from 0644 file");
     d20:	0dc00693          	li	a3,220
     d24:	00001617          	auipc	a2,0x1
     d28:	5bc60613          	addi	a2,a2,1468 # 22e0 <malloc+0xf2>
     d2c:	00002597          	auipc	a1,0x2
     d30:	eb458593          	addi	a1,a1,-332 # 2be0 <malloc+0x9f2>
     d34:	00001517          	auipc	a0,0x1
     d38:	5dc50513          	addi	a0,a0,1500 # 2310 <malloc+0x122>
     d3c:	3fa010ef          	jal	2136 <printf>
     d40:	4505                	li	a0,1
     d42:	74b000ef          	jal	1c8c <exit>
    ASSERT(wfd == -1, "non-owner denied O_WRONLY on 0644 file");
     d46:	0e100693          	li	a3,225
     d4a:	00001617          	auipc	a2,0x1
     d4e:	59660613          	addi	a2,a2,1430 # 22e0 <malloc+0xf2>
     d52:	00002597          	auipc	a1,0x2
     d56:	eae58593          	addi	a1,a1,-338 # 2c00 <malloc+0xa12>
     d5a:	00001517          	auipc	a0,0x1
     d5e:	5b650513          	addi	a0,a0,1462 # 2310 <malloc+0x122>
     d62:	3d4010ef          	jal	2136 <printf>
     d66:	4505                	li	a0,1
     d68:	725000ef          	jal	1c8c <exit>

    exit(0);
     d6c:	4501                	li	a0,0
     d6e:	71f000ef          	jal	1c8c <exit>
  }
  int status = 0;
     d72:	fc042e23          	sw	zero,-36(s0)
  wait(&status);
     d76:	fdc40513          	addi	a0,s0,-36
     d7a:	71b000ef          	jal	1c94 <wait>
  ASSERT(status == 0, "world worker exited cleanly");
     d7e:	fdc42783          	lw	a5,-36(s0)
     d82:	e395                	bnez	a5,da6 <test_world_read_only_access+0x25a>
  unlink("f_pub_0644.txt");
     d84:	00002517          	auipc	a0,0x2
     d88:	dbc50513          	addi	a0,a0,-580 # 2b40 <malloc+0x952>
     d8c:	751000ef          	jal	1cdc <unlink>
  printf("[TC-010] PASS: Non-owner read permitted on 0644 file, write denied.\n");
     d90:	00002517          	auipc	a0,0x2
     d94:	ee050513          	addi	a0,a0,-288 # 2c70 <malloc+0xa82>
     d98:	39e010ef          	jal	2136 <printf>
}
     d9c:	70a2                	ld	ra,40(sp)
     d9e:	7402                	ld	s0,32(sp)
     da0:	64e2                	ld	s1,24(sp)
     da2:	6145                	addi	sp,sp,48
     da4:	8082                	ret
  ASSERT(status == 0, "world worker exited cleanly");
     da6:	0ea00693          	li	a3,234
     daa:	00001617          	auipc	a2,0x1
     dae:	53660613          	addi	a2,a2,1334 # 22e0 <malloc+0xf2>
     db2:	00002597          	auipc	a1,0x2
     db6:	e9e58593          	addi	a1,a1,-354 # 2c50 <malloc+0xa62>
     dba:	00001517          	auipc	a0,0x1
     dbe:	55650513          	addi	a0,a0,1366 # 2310 <malloc+0x122>
     dc2:	374010ef          	jal	2136 <printf>
     dc6:	4505                	li	a0,1
     dc8:	6c5000ef          	jal	1c8c <exit>

0000000000000dcc <test_owner_chmod>:

void
test_owner_chmod(void)
{
     dcc:	1101                	addi	sp,sp,-32
     dce:	ec06                	sd	ra,24(sp)
     dd0:	e822                	sd	s0,16(sp)
     dd2:	1000                	addi	s0,sp,32
  int pid = fork();
     dd4:	6b1000ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork owner chmod worker");
     dd8:	04054463          	bltz	a0,e20 <test_owner_chmod+0x54>
  if (pid == 0) {
     ddc:	e951                	bnez	a0,e70 <test_owner_chmod+0xa4>
    ASSERT(setuid(100) == 0, "assume owner UID 100");
     dde:	06400513          	li	a0,100
     de2:	78b000ef          	jal	1d6c <setuid>
     de6:	e125                	bnez	a0,e46 <test_owner_chmod+0x7a>

    // Owner transitions test_owner.txt from 0600 to 0666
    ASSERT(chmod("test_owner.txt", 0666) == 0, "owner successfully sets 0666");
     de8:	1b600593          	li	a1,438
     dec:	00002517          	auipc	a0,0x2
     df0:	9fc50513          	addi	a0,a0,-1540 # 27e8 <malloc+0x5fa>
     df4:	789000ef          	jal	1d7c <chmod>
     df8:	c935                	beqz	a0,e6c <test_owner_chmod+0xa0>
     dfa:	0f800693          	li	a3,248
     dfe:	00001617          	auipc	a2,0x1
     e02:	4e260613          	addi	a2,a2,1250 # 22e0 <malloc+0xf2>
     e06:	00002597          	auipc	a1,0x2
     e0a:	eca58593          	addi	a1,a1,-310 # 2cd0 <malloc+0xae2>
     e0e:	00001517          	auipc	a0,0x1
     e12:	50250513          	addi	a0,a0,1282 # 2310 <malloc+0x122>
     e16:	320010ef          	jal	2136 <printf>
     e1a:	4505                	li	a0,1
     e1c:	671000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork owner chmod worker");
     e20:	0f300693          	li	a3,243
     e24:	00001617          	auipc	a2,0x1
     e28:	4bc60613          	addi	a2,a2,1212 # 22e0 <malloc+0xf2>
     e2c:	00002597          	auipc	a1,0x2
     e30:	e8c58593          	addi	a1,a1,-372 # 2cb8 <malloc+0xaca>
     e34:	00001517          	auipc	a0,0x1
     e38:	4dc50513          	addi	a0,a0,1244 # 2310 <malloc+0x122>
     e3c:	2fa010ef          	jal	2136 <printf>
     e40:	4505                	li	a0,1
     e42:	64b000ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "assume owner UID 100");
     e46:	0f500693          	li	a3,245
     e4a:	00001617          	auipc	a2,0x1
     e4e:	49660613          	addi	a2,a2,1174 # 22e0 <malloc+0xf2>
     e52:	00002597          	auipc	a1,0x2
     e56:	abe58593          	addi	a1,a1,-1346 # 2910 <malloc+0x722>
     e5a:	00001517          	auipc	a0,0x1
     e5e:	4b650513          	addi	a0,a0,1206 # 2310 <malloc+0x122>
     e62:	2d4010ef          	jal	2136 <printf>
     e66:	4505                	li	a0,1
     e68:	625000ef          	jal	1c8c <exit>
    exit(0);
     e6c:	621000ef          	jal	1c8c <exit>
  }
  int status = 0;
     e70:	fe042623          	sw	zero,-20(s0)
  wait(&status);
     e74:	fec40513          	addi	a0,s0,-20
     e78:	61d000ef          	jal	1c94 <wait>
  ASSERT(status == 0, "owner chmod exited cleanly");
     e7c:	fec42783          	lw	a5,-20(s0)
     e80:	eb8d                	bnez	a5,eb2 <test_owner_chmod+0xe6>

  // Non-owner should now be able to write
  int pid2 = fork();
     e82:	603000ef          	jal	1c84 <fork>
  ASSERT(pid2 >= 0, "fork non-owner write test");
     e86:	04054963          	bltz	a0,ed8 <test_owner_chmod+0x10c>
  if (pid2 == 0) {
     e8a:	e161                	bnez	a0,f4a <test_owner_chmod+0x17e>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     e8c:	0c800513          	li	a0,200
     e90:	6dd000ef          	jal	1d6c <setuid>
     e94:	e52d                	bnez	a0,efe <test_owner_chmod+0x132>
    int fd = open("test_owner.txt", O_WRONLY);
     e96:	4585                	li	a1,1
     e98:	00002517          	auipc	a0,0x2
     e9c:	95050513          	addi	a0,a0,-1712 # 27e8 <malloc+0x5fa>
     ea0:	62d000ef          	jal	1ccc <open>
    ASSERT(fd >= 0, "non-owner granted write after chmod 0666");
     ea4:	08054063          	bltz	a0,f24 <test_owner_chmod+0x158>
    close(fd);
     ea8:	60d000ef          	jal	1cb4 <close>
    exit(0);
     eac:	4501                	li	a0,0
     eae:	5df000ef          	jal	1c8c <exit>
  ASSERT(status == 0, "owner chmod exited cleanly");
     eb2:	0fd00693          	li	a3,253
     eb6:	00001617          	auipc	a2,0x1
     eba:	42a60613          	addi	a2,a2,1066 # 22e0 <malloc+0xf2>
     ebe:	00002597          	auipc	a1,0x2
     ec2:	e3258593          	addi	a1,a1,-462 # 2cf0 <malloc+0xb02>
     ec6:	00001517          	auipc	a0,0x1
     eca:	44a50513          	addi	a0,a0,1098 # 2310 <malloc+0x122>
     ece:	268010ef          	jal	2136 <printf>
     ed2:	4505                	li	a0,1
     ed4:	5b9000ef          	jal	1c8c <exit>
  ASSERT(pid2 >= 0, "fork non-owner write test");
     ed8:	10100693          	li	a3,257
     edc:	00001617          	auipc	a2,0x1
     ee0:	40460613          	addi	a2,a2,1028 # 22e0 <malloc+0xf2>
     ee4:	00002597          	auipc	a1,0x2
     ee8:	e2c58593          	addi	a1,a1,-468 # 2d10 <malloc+0xb22>
     eec:	00001517          	auipc	a0,0x1
     ef0:	42450513          	addi	a0,a0,1060 # 2310 <malloc+0x122>
     ef4:	242010ef          	jal	2136 <printf>
     ef8:	4505                	li	a0,1
     efa:	593000ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     efe:	10300693          	li	a3,259
     f02:	00001617          	auipc	a2,0x1
     f06:	3de60613          	addi	a2,a2,990 # 22e0 <malloc+0xf2>
     f0a:	00002597          	auipc	a1,0x2
     f0e:	b3658593          	addi	a1,a1,-1226 # 2a40 <malloc+0x852>
     f12:	00001517          	auipc	a0,0x1
     f16:	3fe50513          	addi	a0,a0,1022 # 2310 <malloc+0x122>
     f1a:	21c010ef          	jal	2136 <printf>
     f1e:	4505                	li	a0,1
     f20:	56d000ef          	jal	1c8c <exit>
    ASSERT(fd >= 0, "non-owner granted write after chmod 0666");
     f24:	10500693          	li	a3,261
     f28:	00001617          	auipc	a2,0x1
     f2c:	3b860613          	addi	a2,a2,952 # 22e0 <malloc+0xf2>
     f30:	00002597          	auipc	a1,0x2
     f34:	e0058593          	addi	a1,a1,-512 # 2d30 <malloc+0xb42>
     f38:	00001517          	auipc	a0,0x1
     f3c:	3d850513          	addi	a0,a0,984 # 2310 <malloc+0x122>
     f40:	1f6010ef          	jal	2136 <printf>
     f44:	4505                	li	a0,1
     f46:	547000ef          	jal	1c8c <exit>
  }
  wait(&status);
     f4a:	fec40513          	addi	a0,s0,-20
     f4e:	547000ef          	jal	1c94 <wait>
  ASSERT(status == 0, "non-owner write test passed");
     f52:	fec42783          	lw	a5,-20(s0)
     f56:	eb99                	bnez	a5,f6c <test_owner_chmod+0x1a0>
  printf("[TC-011] PASS: Owner successfully modified file permissions via chmod().\n");
     f58:	00002517          	auipc	a0,0x2
     f5c:	e2850513          	addi	a0,a0,-472 # 2d80 <malloc+0xb92>
     f60:	1d6010ef          	jal	2136 <printf>
}
     f64:	60e2                	ld	ra,24(sp)
     f66:	6442                	ld	s0,16(sp)
     f68:	6105                	addi	sp,sp,32
     f6a:	8082                	ret
  ASSERT(status == 0, "non-owner write test passed");
     f6c:	10a00693          	li	a3,266
     f70:	00001617          	auipc	a2,0x1
     f74:	37060613          	addi	a2,a2,880 # 22e0 <malloc+0xf2>
     f78:	00002597          	auipc	a1,0x2
     f7c:	de858593          	addi	a1,a1,-536 # 2d60 <malloc+0xb72>
     f80:	00001517          	auipc	a0,0x1
     f84:	39050513          	addi	a0,a0,912 # 2310 <malloc+0x122>
     f88:	1ae010ef          	jal	2136 <printf>
     f8c:	4505                	li	a0,1
     f8e:	4ff000ef          	jal	1c8c <exit>

0000000000000f92 <test_non_owner_chmod_rejection>:

void
test_non_owner_chmod_rejection(void)
{
     f92:	1101                	addi	sp,sp,-32
     f94:	ec06                	sd	ra,24(sp)
     f96:	e822                	sd	s0,16(sp)
     f98:	1000                	addi	s0,sp,32
  int pid = fork();
     f9a:	4eb000ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork non-owner chmod worker");
     f9e:	04054663          	bltz	a0,fea <test_non_owner_chmod_rejection+0x58>
  if (pid == 0) {
     fa2:	ed49                	bnez	a0,103c <test_non_owner_chmod_rejection+0xaa>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     fa4:	0c800513          	li	a0,200
     fa8:	5c5000ef          	jal	1d6c <setuid>
     fac:	e135                	bnez	a0,1010 <test_non_owner_chmod_rejection+0x7e>

    // Non-owner attempting to modify permissions of test_owner.txt
    ASSERT(chmod("test_owner.txt", 0777) == -1, "non-owner denied chmod on 0666 file");
     fae:	1ff00593          	li	a1,511
     fb2:	00002517          	auipc	a0,0x2
     fb6:	83650513          	addi	a0,a0,-1994 # 27e8 <malloc+0x5fa>
     fba:	5c3000ef          	jal	1d7c <chmod>
     fbe:	57fd                	li	a5,-1
     fc0:	06f50b63          	beq	a0,a5,1036 <test_non_owner_chmod_rejection+0xa4>
     fc4:	11700693          	li	a3,279
     fc8:	00001617          	auipc	a2,0x1
     fcc:	31860613          	addi	a2,a2,792 # 22e0 <malloc+0xf2>
     fd0:	00002597          	auipc	a1,0x2
     fd4:	e2058593          	addi	a1,a1,-480 # 2df0 <malloc+0xc02>
     fd8:	00001517          	auipc	a0,0x1
     fdc:	33850513          	addi	a0,a0,824 # 2310 <malloc+0x122>
     fe0:	156010ef          	jal	2136 <printf>
     fe4:	4505                	li	a0,1
     fe6:	4a7000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork non-owner chmod worker");
     fea:	11200693          	li	a3,274
     fee:	00001617          	auipc	a2,0x1
     ff2:	2f260613          	addi	a2,a2,754 # 22e0 <malloc+0xf2>
     ff6:	00002597          	auipc	a1,0x2
     ffa:	dda58593          	addi	a1,a1,-550 # 2dd0 <malloc+0xbe2>
     ffe:	00001517          	auipc	a0,0x1
    1002:	31250513          	addi	a0,a0,786 # 2310 <malloc+0x122>
    1006:	130010ef          	jal	2136 <printf>
    100a:	4505                	li	a0,1
    100c:	481000ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
    1010:	11400693          	li	a3,276
    1014:	00001617          	auipc	a2,0x1
    1018:	2cc60613          	addi	a2,a2,716 # 22e0 <malloc+0xf2>
    101c:	00002597          	auipc	a1,0x2
    1020:	a2458593          	addi	a1,a1,-1500 # 2a40 <malloc+0x852>
    1024:	00001517          	auipc	a0,0x1
    1028:	2ec50513          	addi	a0,a0,748 # 2310 <malloc+0x122>
    102c:	10a010ef          	jal	2136 <printf>
    1030:	4505                	li	a0,1
    1032:	45b000ef          	jal	1c8c <exit>
    exit(0);
    1036:	4501                	li	a0,0
    1038:	455000ef          	jal	1c8c <exit>
  }
  int status = 0;
    103c:	fe042623          	sw	zero,-20(s0)
  wait(&status);
    1040:	fec40513          	addi	a0,s0,-20
    1044:	451000ef          	jal	1c94 <wait>
  ASSERT(status == 0, "non-owner chmod worker exited cleanly");
    1048:	fec42783          	lw	a5,-20(s0)
    104c:	eb99                	bnez	a5,1062 <test_non_owner_chmod_rejection+0xd0>
  printf("[TC-012] PASS: Non-owner denied modifying file permissions via chmod().\n");
    104e:	00002517          	auipc	a0,0x2
    1052:	df250513          	addi	a0,a0,-526 # 2e40 <malloc+0xc52>
    1056:	0e0010ef          	jal	2136 <printf>
}
    105a:	60e2                	ld	ra,24(sp)
    105c:	6442                	ld	s0,16(sp)
    105e:	6105                	addi	sp,sp,32
    1060:	8082                	ret
  ASSERT(status == 0, "non-owner chmod worker exited cleanly");
    1062:	11c00693          	li	a3,284
    1066:	00001617          	auipc	a2,0x1
    106a:	27a60613          	addi	a2,a2,634 # 22e0 <malloc+0xf2>
    106e:	00002597          	auipc	a1,0x2
    1072:	daa58593          	addi	a1,a1,-598 # 2e18 <malloc+0xc2a>
    1076:	00001517          	auipc	a0,0x1
    107a:	29a50513          	addi	a0,a0,666 # 2310 <malloc+0x122>
    107e:	0b8010ef          	jal	2136 <printf>
    1082:	4505                	li	a0,1
    1084:	409000ef          	jal	1c8c <exit>

0000000000001088 <test_root_chmod_override>:

void
test_root_chmod_override(void)
{
    1088:	1101                	addi	sp,sp,-32
    108a:	ec06                	sd	ra,24(sp)
    108c:	e822                	sd	s0,16(sp)
    108e:	1000                	addi	s0,sp,32
  ASSERT(getuid() == 0, "calling process is root");
    1090:	4e5000ef          	jal	1d74 <getuid>
    1094:	e135                	bnez	a0,10f8 <test_root_chmod_override+0x70>
  // Root can modify permissions on non-root owned file test_owner.txt
  ASSERT(chmod("test_owner.txt", 0600) == 0, "root overrides chmod on user 100 file");
    1096:	18000593          	li	a1,384
    109a:	00001517          	auipc	a0,0x1
    109e:	74e50513          	addi	a0,a0,1870 # 27e8 <malloc+0x5fa>
    10a2:	4db000ef          	jal	1d7c <chmod>
    10a6:	ed25                	bnez	a0,111e <test_root_chmod_override+0x96>

  // Non-owner write is blocked again
  int pid = fork();
    10a8:	3dd000ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork verify worker");
    10ac:	08054c63          	bltz	a0,1144 <test_root_chmod_override+0xbc>
  if (pid == 0) {
    10b0:	0e051363          	bnez	a0,1196 <test_root_chmod_override+0x10e>
    ASSERT(setuid(200) == 0, "UID 200");
    10b4:	0c800513          	li	a0,200
    10b8:	4b5000ef          	jal	1d6c <setuid>
    10bc:	e55d                	bnez	a0,116a <test_root_chmod_override+0xe2>
    ASSERT(open("test_owner.txt", O_WRONLY) == -1, "write blocked again after root chmod 0600");
    10be:	4585                	li	a1,1
    10c0:	00001517          	auipc	a0,0x1
    10c4:	72850513          	addi	a0,a0,1832 # 27e8 <malloc+0x5fa>
    10c8:	405000ef          	jal	1ccc <open>
    10cc:	57fd                	li	a5,-1
    10ce:	0cf50163          	beq	a0,a5,1190 <test_root_chmod_override+0x108>
    10d2:	12c00693          	li	a3,300
    10d6:	00001617          	auipc	a2,0x1
    10da:	20a60613          	addi	a2,a2,522 # 22e0 <malloc+0xf2>
    10de:	00002597          	auipc	a1,0x2
    10e2:	e1258593          	addi	a1,a1,-494 # 2ef0 <malloc+0xd02>
    10e6:	00001517          	auipc	a0,0x1
    10ea:	22a50513          	addi	a0,a0,554 # 2310 <malloc+0x122>
    10ee:	048010ef          	jal	2136 <printf>
    10f2:	4505                	li	a0,1
    10f4:	399000ef          	jal	1c8c <exit>
  ASSERT(getuid() == 0, "calling process is root");
    10f8:	12300693          	li	a3,291
    10fc:	00001617          	auipc	a2,0x1
    1100:	1e460613          	addi	a2,a2,484 # 22e0 <malloc+0xf2>
    1104:	00002597          	auipc	a1,0x2
    1108:	d8c58593          	addi	a1,a1,-628 # 2e90 <malloc+0xca2>
    110c:	00001517          	auipc	a0,0x1
    1110:	20450513          	addi	a0,a0,516 # 2310 <malloc+0x122>
    1114:	022010ef          	jal	2136 <printf>
    1118:	4505                	li	a0,1
    111a:	373000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_owner.txt", 0600) == 0, "root overrides chmod on user 100 file");
    111e:	12500693          	li	a3,293
    1122:	00001617          	auipc	a2,0x1
    1126:	1be60613          	addi	a2,a2,446 # 22e0 <malloc+0xf2>
    112a:	00002597          	auipc	a1,0x2
    112e:	d7e58593          	addi	a1,a1,-642 # 2ea8 <malloc+0xcba>
    1132:	00001517          	auipc	a0,0x1
    1136:	1de50513          	addi	a0,a0,478 # 2310 <malloc+0x122>
    113a:	7fd000ef          	jal	2136 <printf>
    113e:	4505                	li	a0,1
    1140:	34d000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork verify worker");
    1144:	12900693          	li	a3,297
    1148:	00001617          	auipc	a2,0x1
    114c:	19860613          	addi	a2,a2,408 # 22e0 <malloc+0xf2>
    1150:	00002597          	auipc	a1,0x2
    1154:	d8058593          	addi	a1,a1,-640 # 2ed0 <malloc+0xce2>
    1158:	00001517          	auipc	a0,0x1
    115c:	1b850513          	addi	a0,a0,440 # 2310 <malloc+0x122>
    1160:	7d7000ef          	jal	2136 <printf>
    1164:	4505                	li	a0,1
    1166:	327000ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "UID 200");
    116a:	12b00693          	li	a3,299
    116e:	00001617          	auipc	a2,0x1
    1172:	17260613          	addi	a2,a2,370 # 22e0 <malloc+0xf2>
    1176:	00002597          	auipc	a1,0x2
    117a:	d7258593          	addi	a1,a1,-654 # 2ee8 <malloc+0xcfa>
    117e:	00001517          	auipc	a0,0x1
    1182:	19250513          	addi	a0,a0,402 # 2310 <malloc+0x122>
    1186:	7b1000ef          	jal	2136 <printf>
    118a:	4505                	li	a0,1
    118c:	301000ef          	jal	1c8c <exit>
    exit(0);
    1190:	4501                	li	a0,0
    1192:	2fb000ef          	jal	1c8c <exit>
  }
  int status = 0;
    1196:	fe042623          	sw	zero,-20(s0)
  wait(&status);
    119a:	fec40513          	addi	a0,s0,-20
    119e:	2f7000ef          	jal	1c94 <wait>
  ASSERT(status == 0, "verify worker exited cleanly");
    11a2:	fec42783          	lw	a5,-20(s0)
    11a6:	eb99                	bnez	a5,11bc <test_root_chmod_override+0x134>
  printf("[TC-013] PASS: Root successfully modified permissions of non-root file via chmod().\n");
    11a8:	00002517          	auipc	a0,0x2
    11ac:	d9850513          	addi	a0,a0,-616 # 2f40 <malloc+0xd52>
    11b0:	787000ef          	jal	2136 <printf>
}
    11b4:	60e2                	ld	ra,24(sp)
    11b6:	6442                	ld	s0,16(sp)
    11b8:	6105                	addi	sp,sp,32
    11ba:	8082                	ret
  ASSERT(status == 0, "verify worker exited cleanly");
    11bc:	13100693          	li	a3,305
    11c0:	00001617          	auipc	a2,0x1
    11c4:	12060613          	addi	a2,a2,288 # 22e0 <malloc+0xf2>
    11c8:	00002597          	auipc	a1,0x2
    11cc:	d5858593          	addi	a1,a1,-680 # 2f20 <malloc+0xd32>
    11d0:	00001517          	auipc	a0,0x1
    11d4:	14050513          	addi	a0,a0,320 # 2310 <malloc+0x122>
    11d8:	75f000ef          	jal	2136 <printf>
    11dc:	4505                	li	a0,1
    11de:	2af000ef          	jal	1c8c <exit>

00000000000011e2 <test_root_rw_bypass>:

void
test_root_rw_bypass(void)
{
    11e2:	1101                	addi	sp,sp,-32
    11e4:	ec06                	sd	ra,24(sp)
    11e6:	e822                	sd	s0,16(sp)
    11e8:	1000                	addi	s0,sp,32
  ASSERT(getuid() == 0, "calling process is root");
    11ea:	38b000ef          	jal	1d74 <getuid>
    11ee:	e93d                	bnez	a0,1264 <test_root_rw_bypass+0x82>
  ASSERT(chmod("test_owner.txt", 0000) == 0, "chmod test_owner.txt to 0000");
    11f0:	4581                	li	a1,0
    11f2:	00001517          	auipc	a0,0x1
    11f6:	5f650513          	addi	a0,a0,1526 # 27e8 <malloc+0x5fa>
    11fa:	383000ef          	jal	1d7c <chmod>
    11fe:	e551                	bnez	a0,128a <test_root_rw_bypass+0xa8>

  // Non-root should be completely denied
  int pid = fork();
    1200:	285000ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork non-root worker");
    1204:	0a054663          	bltz	a0,12b0 <test_root_rw_bypass+0xce>
  if (pid == 0) {
    1208:	12051063          	bnez	a0,1328 <test_root_rw_bypass+0x146>
    ASSERT(setuid(100) == 0, "UID 100");
    120c:	06400513          	li	a0,100
    1210:	35d000ef          	jal	1d6c <setuid>
    1214:	e169                	bnez	a0,12d6 <test_root_rw_bypass+0xf4>
    ASSERT(open("test_owner.txt", O_RDONLY) == -1, "user 100 denied read on 0000 file");
    1216:	4581                	li	a1,0
    1218:	00001517          	auipc	a0,0x1
    121c:	5d050513          	addi	a0,a0,1488 # 27e8 <malloc+0x5fa>
    1220:	2ad000ef          	jal	1ccc <open>
    1224:	57fd                	li	a5,-1
    1226:	0cf51b63          	bne	a0,a5,12fc <test_root_rw_bypass+0x11a>
    ASSERT(open("test_owner.txt", O_WRONLY) == -1, "user 100 denied write on 0000 file");
    122a:	4585                	li	a1,1
    122c:	00001517          	auipc	a0,0x1
    1230:	5bc50513          	addi	a0,a0,1468 # 27e8 <malloc+0x5fa>
    1234:	299000ef          	jal	1ccc <open>
    1238:	57fd                	li	a5,-1
    123a:	0ef50463          	beq	a0,a5,1322 <test_root_rw_bypass+0x140>
    123e:	14100693          	li	a3,321
    1242:	00001617          	auipc	a2,0x1
    1246:	09e60613          	addi	a2,a2,158 # 22e0 <malloc+0xf2>
    124a:	00002597          	auipc	a1,0x2
    124e:	dae58593          	addi	a1,a1,-594 # 2ff8 <malloc+0xe0a>
    1252:	00001517          	auipc	a0,0x1
    1256:	0be50513          	addi	a0,a0,190 # 2310 <malloc+0x122>
    125a:	6dd000ef          	jal	2136 <printf>
    125e:	4505                	li	a0,1
    1260:	22d000ef          	jal	1c8c <exit>
  ASSERT(getuid() == 0, "calling process is root");
    1264:	13800693          	li	a3,312
    1268:	00001617          	auipc	a2,0x1
    126c:	07860613          	addi	a2,a2,120 # 22e0 <malloc+0xf2>
    1270:	00002597          	auipc	a1,0x2
    1274:	c2058593          	addi	a1,a1,-992 # 2e90 <malloc+0xca2>
    1278:	00001517          	auipc	a0,0x1
    127c:	09850513          	addi	a0,a0,152 # 2310 <malloc+0x122>
    1280:	6b7000ef          	jal	2136 <printf>
    1284:	4505                	li	a0,1
    1286:	207000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_owner.txt", 0000) == 0, "chmod test_owner.txt to 0000");
    128a:	13900693          	li	a3,313
    128e:	00001617          	auipc	a2,0x1
    1292:	05260613          	addi	a2,a2,82 # 22e0 <malloc+0xf2>
    1296:	00002597          	auipc	a1,0x2
    129a:	d0258593          	addi	a1,a1,-766 # 2f98 <malloc+0xdaa>
    129e:	00001517          	auipc	a0,0x1
    12a2:	07250513          	addi	a0,a0,114 # 2310 <malloc+0x122>
    12a6:	691000ef          	jal	2136 <printf>
    12aa:	4505                	li	a0,1
    12ac:	1e1000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork non-root worker");
    12b0:	13d00693          	li	a3,317
    12b4:	00001617          	auipc	a2,0x1
    12b8:	02c60613          	addi	a2,a2,44 # 22e0 <malloc+0xf2>
    12bc:	00002597          	auipc	a1,0x2
    12c0:	cfc58593          	addi	a1,a1,-772 # 2fb8 <malloc+0xdca>
    12c4:	00001517          	auipc	a0,0x1
    12c8:	04c50513          	addi	a0,a0,76 # 2310 <malloc+0x122>
    12cc:	66b000ef          	jal	2136 <printf>
    12d0:	4505                	li	a0,1
    12d2:	1bb000ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "UID 100");
    12d6:	13f00693          	li	a3,319
    12da:	00001617          	auipc	a2,0x1
    12de:	00660613          	addi	a2,a2,6 # 22e0 <malloc+0xf2>
    12e2:	00001597          	auipc	a1,0x1
    12e6:	0fe58593          	addi	a1,a1,254 # 23e0 <malloc+0x1f2>
    12ea:	00001517          	auipc	a0,0x1
    12ee:	02650513          	addi	a0,a0,38 # 2310 <malloc+0x122>
    12f2:	645000ef          	jal	2136 <printf>
    12f6:	4505                	li	a0,1
    12f8:	195000ef          	jal	1c8c <exit>
    ASSERT(open("test_owner.txt", O_RDONLY) == -1, "user 100 denied read on 0000 file");
    12fc:	14000693          	li	a3,320
    1300:	00001617          	auipc	a2,0x1
    1304:	fe060613          	addi	a2,a2,-32 # 22e0 <malloc+0xf2>
    1308:	00002597          	auipc	a1,0x2
    130c:	cc858593          	addi	a1,a1,-824 # 2fd0 <malloc+0xde2>
    1310:	00001517          	auipc	a0,0x1
    1314:	00050513          	mv	a0,a0
    1318:	61f000ef          	jal	2136 <printf>
    131c:	4505                	li	a0,1
    131e:	16f000ef          	jal	1c8c <exit>
    exit(0);
    1322:	4501                	li	a0,0
    1324:	169000ef          	jal	1c8c <exit>
  }
  int status = 0;
    1328:	fe042623          	sw	zero,-20(s0)
  wait(&status);
    132c:	fec40513          	addi	a0,s0,-20
    1330:	165000ef          	jal	1c94 <wait>
  ASSERT(status == 0, "non-root worker exited cleanly");
    1334:	fec42783          	lw	a5,-20(s0)
    1338:	e7b9                	bnez	a5,1386 <test_root_rw_bypass+0x1a4>

  // Root should bypass 0000 read/write restrictions
  int fd_r = open("test_owner.txt", O_RDONLY);
    133a:	4581                	li	a1,0
    133c:	00001517          	auipc	a0,0x1
    1340:	4ac50513          	addi	a0,a0,1196 # 27e8 <malloc+0x5fa>
    1344:	189000ef          	jal	1ccc <open>
  ASSERT(fd_r >= 0, "root bypasses 0000 mode for O_RDONLY");
    1348:	06054263          	bltz	a0,13ac <test_root_rw_bypass+0x1ca>
  close(fd_r);
    134c:	169000ef          	jal	1cb4 <close>

  int fd_w = open("test_owner.txt", O_WRONLY);
    1350:	4585                	li	a1,1
    1352:	00001517          	auipc	a0,0x1
    1356:	49650513          	addi	a0,a0,1174 # 27e8 <malloc+0x5fa>
    135a:	173000ef          	jal	1ccc <open>
  ASSERT(fd_w >= 0, "root bypasses 0000 mode for O_WRONLY");
    135e:	06054a63          	bltz	a0,13d2 <test_root_rw_bypass+0x1f0>
  close(fd_w);
    1362:	153000ef          	jal	1cb4 <close>

  unlink("test_owner.txt");
    1366:	00001517          	auipc	a0,0x1
    136a:	48250513          	addi	a0,a0,1154 # 27e8 <malloc+0x5fa>
    136e:	16f000ef          	jal	1cdc <unlink>
  printf("[TC-014] PASS: Root successfully bypassed 0000 mode read and write restrictions.\n");
    1372:	00002517          	auipc	a0,0x2
    1376:	d1e50513          	addi	a0,a0,-738 # 3090 <malloc+0xea2>
    137a:	5bd000ef          	jal	2136 <printf>
}
    137e:	60e2                	ld	ra,24(sp)
    1380:	6442                	ld	s0,16(sp)
    1382:	6105                	addi	sp,sp,32
    1384:	8082                	ret
  ASSERT(status == 0, "non-root worker exited cleanly");
    1386:	14600693          	li	a3,326
    138a:	00001617          	auipc	a2,0x1
    138e:	f5660613          	addi	a2,a2,-170 # 22e0 <malloc+0xf2>
    1392:	00002597          	auipc	a1,0x2
    1396:	c8e58593          	addi	a1,a1,-882 # 3020 <malloc+0xe32>
    139a:	00001517          	auipc	a0,0x1
    139e:	f7650513          	addi	a0,a0,-138 # 2310 <malloc+0x122>
    13a2:	595000ef          	jal	2136 <printf>
    13a6:	4505                	li	a0,1
    13a8:	0e5000ef          	jal	1c8c <exit>
  ASSERT(fd_r >= 0, "root bypasses 0000 mode for O_RDONLY");
    13ac:	14a00693          	li	a3,330
    13b0:	00001617          	auipc	a2,0x1
    13b4:	f3060613          	addi	a2,a2,-208 # 22e0 <malloc+0xf2>
    13b8:	00002597          	auipc	a1,0x2
    13bc:	c8858593          	addi	a1,a1,-888 # 3040 <malloc+0xe52>
    13c0:	00001517          	auipc	a0,0x1
    13c4:	f5050513          	addi	a0,a0,-176 # 2310 <malloc+0x122>
    13c8:	56f000ef          	jal	2136 <printf>
    13cc:	4505                	li	a0,1
    13ce:	0bf000ef          	jal	1c8c <exit>
  ASSERT(fd_w >= 0, "root bypasses 0000 mode for O_WRONLY");
    13d2:	14e00693          	li	a3,334
    13d6:	00001617          	auipc	a2,0x1
    13da:	f0a60613          	addi	a2,a2,-246 # 22e0 <malloc+0xf2>
    13de:	00002597          	auipc	a1,0x2
    13e2:	c8a58593          	addi	a1,a1,-886 # 3068 <malloc+0xe7a>
    13e6:	00001517          	auipc	a0,0x1
    13ea:	f2a50513          	addi	a0,a0,-214 # 2310 <malloc+0x122>
    13ee:	549000ef          	jal	2136 <printf>
    13f2:	4505                	li	a0,1
    13f4:	099000ef          	jal	1c8c <exit>

00000000000013f8 <test_exec_permission>:

void
test_exec_permission(void)
{
    13f8:	711d                	addi	sp,sp,-96
    13fa:	ec86                	sd	ra,88(sp)
    13fc:	e8a2                	sd	s0,80(sp)
    13fe:	e4a6                	sd	s1,72(sp)
    1400:	e0ca                	sd	s2,64(sp)
    1402:	fc4e                	sd	s3,56(sp)
    1404:	f852                	sd	s4,48(sp)
    1406:	f456                	sd	s5,40(sp)
    1408:	1080                	addi	s0,sp,96
  unlink("test_exec_bin");
    140a:	00002517          	auipc	a0,0x2
    140e:	cde50513          	addi	a0,a0,-802 # 30e8 <malloc+0xefa>
    1412:	0cb000ef          	jal	1cdc <unlink>

  // Duplicate an existing binary (echo) to test_exec_bin
  int src = open("echo", O_RDONLY);
    1416:	4581                	li	a1,0
    1418:	00002517          	auipc	a0,0x2
    141c:	ce050513          	addi	a0,a0,-800 # 30f8 <malloc+0xf0a>
    1420:	0ad000ef          	jal	1ccc <open>
  ASSERT(src >= 0, "open echo binary for cloning");
    1424:	06054663          	bltz	a0,1490 <test_exec_permission+0x98>
    1428:	89aa                	mv	s3,a0
  int dst = open("test_exec_bin", O_CREATE | O_RDWR);
    142a:	20200593          	li	a1,514
    142e:	00002517          	auipc	a0,0x2
    1432:	cba50513          	addi	a0,a0,-838 # 30e8 <malloc+0xefa>
    1436:	097000ef          	jal	1ccc <open>
    143a:	8a2a                	mv	s4,a0
  ASSERT(dst >= 0, "create test_exec_bin");

  int n;
  while ((n = read(src, buf, sizeof(buf))) > 0) {
    143c:	20000a93          	li	s5,512
    1440:	00003917          	auipc	s2,0x3
    1444:	bd090913          	addi	s2,s2,-1072 # 4010 <buf>
  ASSERT(dst >= 0, "create test_exec_bin");
    1448:	06054763          	bltz	a0,14b6 <test_exec_permission+0xbe>
  while ((n = read(src, buf, sizeof(buf))) > 0) {
    144c:	8656                	mv	a2,s5
    144e:	85ca                	mv	a1,s2
    1450:	854e                	mv	a0,s3
    1452:	053000ef          	jal	1ca4 <read>
    1456:	84aa                	mv	s1,a0
    1458:	08a05263          	blez	a0,14dc <test_exec_permission+0xe4>
    ASSERT(write(dst, buf, n) == n, "copy binary content");
    145c:	8626                	mv	a2,s1
    145e:	85ca                	mv	a1,s2
    1460:	8552                	mv	a0,s4
    1462:	04b000ef          	jal	1cac <write>
    1466:	fe9503e3          	beq	a0,s1,144c <test_exec_permission+0x54>
    146a:	16200693          	li	a3,354
    146e:	00001617          	auipc	a2,0x1
    1472:	e7260613          	addi	a2,a2,-398 # 22e0 <malloc+0xf2>
    1476:	00002597          	auipc	a1,0x2
    147a:	cc258593          	addi	a1,a1,-830 # 3138 <malloc+0xf4a>
    147e:	00001517          	auipc	a0,0x1
    1482:	e9250513          	addi	a0,a0,-366 # 2310 <malloc+0x122>
    1486:	4b1000ef          	jal	2136 <printf>
    148a:	4505                	li	a0,1
    148c:	001000ef          	jal	1c8c <exit>
  ASSERT(src >= 0, "open echo binary for cloning");
    1490:	15c00693          	li	a3,348
    1494:	00001617          	auipc	a2,0x1
    1498:	e4c60613          	addi	a2,a2,-436 # 22e0 <malloc+0xf2>
    149c:	00002597          	auipc	a1,0x2
    14a0:	c6458593          	addi	a1,a1,-924 # 3100 <malloc+0xf12>
    14a4:	00001517          	auipc	a0,0x1
    14a8:	e6c50513          	addi	a0,a0,-404 # 2310 <malloc+0x122>
    14ac:	48b000ef          	jal	2136 <printf>
    14b0:	4505                	li	a0,1
    14b2:	7da000ef          	jal	1c8c <exit>
  ASSERT(dst >= 0, "create test_exec_bin");
    14b6:	15e00693          	li	a3,350
    14ba:	00001617          	auipc	a2,0x1
    14be:	e2660613          	addi	a2,a2,-474 # 22e0 <malloc+0xf2>
    14c2:	00002597          	auipc	a1,0x2
    14c6:	c5e58593          	addi	a1,a1,-930 # 3120 <malloc+0xf32>
    14ca:	00001517          	auipc	a0,0x1
    14ce:	e4650513          	addi	a0,a0,-442 # 2310 <malloc+0x122>
    14d2:	465000ef          	jal	2136 <printf>
    14d6:	4505                	li	a0,1
    14d8:	7b4000ef          	jal	1c8c <exit>
  }
  close(src);
    14dc:	854e                	mv	a0,s3
    14de:	7d6000ef          	jal	1cb4 <close>
  close(dst);
    14e2:	8552                	mv	a0,s4
    14e4:	7d0000ef          	jal	1cb4 <close>

  // Set mode to 0644 (remove execute permission)
  ASSERT(chmod("test_exec_bin", 0644) == 0, "chmod test_exec_bin to 0644 (non-executable)");
    14e8:	1a400593          	li	a1,420
    14ec:	00002517          	auipc	a0,0x2
    14f0:	bfc50513          	addi	a0,a0,-1028 # 30e8 <malloc+0xefa>
    14f4:	089000ef          	jal	1d7c <chmod>
    14f8:	e925                	bnez	a0,1568 <test_exec_permission+0x170>

  // Attempt exec as unprivileged user (UID 100)
  int pid = fork();
    14fa:	78a000ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork exec worker");
    14fe:	08054863          	bltz	a0,158e <test_exec_permission+0x196>
  if (pid == 0) {
    1502:	0c051f63          	bnez	a0,15e0 <test_exec_permission+0x1e8>
    ASSERT(setuid(100) == 0, "assume UID 100");
    1506:	06400513          	li	a0,100
    150a:	063000ef          	jal	1d6c <setuid>
    150e:	e15d                	bnez	a0,15b4 <test_exec_permission+0x1bc>
    char *argv[] = { "test_exec_bin", "hello", 0 };
    1510:	00002797          	auipc	a5,0x2
    1514:	bd878793          	addi	a5,a5,-1064 # 30e8 <malloc+0xefa>
    1518:	faf43023          	sd	a5,-96(s0)
    151c:	00002797          	auipc	a5,0x2
    1520:	c8c78793          	addi	a5,a5,-884 # 31a8 <malloc+0xfba>
    1524:	faf43423          	sd	a5,-88(s0)
    1528:	fa043823          	sd	zero,-80(s0)
    int r = exec("test_exec_bin", argv);
    152c:	fa040593          	addi	a1,s0,-96
    1530:	00002517          	auipc	a0,0x2
    1534:	bb850513          	addi	a0,a0,-1096 # 30e8 <malloc+0xefa>
    1538:	78c000ef          	jal	1cc4 <exec>
    ASSERT(r == -1, "exec() returned -1 for non-executable file");
    153c:	57fd                	li	a5,-1
    153e:	08f50e63          	beq	a0,a5,15da <test_exec_permission+0x1e2>
    1542:	17100693          	li	a3,369
    1546:	00001617          	auipc	a2,0x1
    154a:	d9a60613          	addi	a2,a2,-614 # 22e0 <malloc+0xf2>
    154e:	00002597          	auipc	a1,0x2
    1552:	c6258593          	addi	a1,a1,-926 # 31b0 <malloc+0xfc2>
    1556:	00001517          	auipc	a0,0x1
    155a:	dba50513          	addi	a0,a0,-582 # 2310 <malloc+0x122>
    155e:	3d9000ef          	jal	2136 <printf>
    1562:	4505                	li	a0,1
    1564:	728000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_exec_bin", 0644) == 0, "chmod test_exec_bin to 0644 (non-executable)");
    1568:	16800693          	li	a3,360
    156c:	00001617          	auipc	a2,0x1
    1570:	d7460613          	addi	a2,a2,-652 # 22e0 <malloc+0xf2>
    1574:	00002597          	auipc	a1,0x2
    1578:	bdc58593          	addi	a1,a1,-1060 # 3150 <malloc+0xf62>
    157c:	00001517          	auipc	a0,0x1
    1580:	d9450513          	addi	a0,a0,-620 # 2310 <malloc+0x122>
    1584:	3b3000ef          	jal	2136 <printf>
    1588:	4505                	li	a0,1
    158a:	702000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork exec worker");
    158e:	16c00693          	li	a3,364
    1592:	00001617          	auipc	a2,0x1
    1596:	d4e60613          	addi	a2,a2,-690 # 22e0 <malloc+0xf2>
    159a:	00002597          	auipc	a1,0x2
    159e:	be658593          	addi	a1,a1,-1050 # 3180 <malloc+0xf92>
    15a2:	00001517          	auipc	a0,0x1
    15a6:	d6e50513          	addi	a0,a0,-658 # 2310 <malloc+0x122>
    15aa:	38d000ef          	jal	2136 <printf>
    15ae:	4505                	li	a0,1
    15b0:	6dc000ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "assume UID 100");
    15b4:	16e00693          	li	a3,366
    15b8:	00001617          	auipc	a2,0x1
    15bc:	d2860613          	addi	a2,a2,-728 # 22e0 <malloc+0xf2>
    15c0:	00002597          	auipc	a1,0x2
    15c4:	bd858593          	addi	a1,a1,-1064 # 3198 <malloc+0xfaa>
    15c8:	00001517          	auipc	a0,0x1
    15cc:	d4850513          	addi	a0,a0,-696 # 2310 <malloc+0x122>
    15d0:	367000ef          	jal	2136 <printf>
    15d4:	4505                	li	a0,1
    15d6:	6b6000ef          	jal	1c8c <exit>
    exit(0);
    15da:	4501                	li	a0,0
    15dc:	6b0000ef          	jal	1c8c <exit>
  }
  int status = 0;
    15e0:	fa042e23          	sw	zero,-68(s0)
  wait(&status);
    15e4:	fbc40513          	addi	a0,s0,-68
    15e8:	6ac000ef          	jal	1c94 <wait>
  ASSERT(status == 0, "child exited cleanly after rejected exec");
    15ec:	fbc42783          	lw	a5,-68(s0)
    15f0:	eba1                	bnez	a5,1640 <test_exec_permission+0x248>

  // Now add execute permission (0755)
  ASSERT(chmod("test_exec_bin", 0755) == 0, "chmod test_exec_bin to 0755 (executable)");
    15f2:	1ed00593          	li	a1,493
    15f6:	00002517          	auipc	a0,0x2
    15fa:	af250513          	addi	a0,a0,-1294 # 30e8 <malloc+0xefa>
    15fe:	77e000ef          	jal	1d7c <chmod>
    1602:	e135                	bnez	a0,1666 <test_exec_permission+0x26e>

  // Exec should now succeed
  int pid2 = fork();
    1604:	680000ef          	jal	1c84 <fork>
  ASSERT(pid2 >= 0, "fork exec worker 2");
    1608:	08054263          	bltz	a0,168c <test_exec_permission+0x294>
  if (pid2 == 0) {
    160c:	0c051c63          	bnez	a0,16e4 <test_exec_permission+0x2ec>
    ASSERT(setuid(100) == 0, "assume UID 100");
    1610:	06400513          	li	a0,100
    1614:	758000ef          	jal	1d6c <setuid>
    1618:	cd49                	beqz	a0,16b2 <test_exec_permission+0x2ba>
    161a:	17f00693          	li	a3,383
    161e:	00001617          	auipc	a2,0x1
    1622:	cc260613          	addi	a2,a2,-830 # 22e0 <malloc+0xf2>
    1626:	00002597          	auipc	a1,0x2
    162a:	b7258593          	addi	a1,a1,-1166 # 3198 <malloc+0xfaa>
    162e:	00001517          	auipc	a0,0x1
    1632:	ce250513          	addi	a0,a0,-798 # 2310 <malloc+0x122>
    1636:	301000ef          	jal	2136 <printf>
    163a:	4505                	li	a0,1
    163c:	650000ef          	jal	1c8c <exit>
  ASSERT(status == 0, "child exited cleanly after rejected exec");
    1640:	17600693          	li	a3,374
    1644:	00001617          	auipc	a2,0x1
    1648:	c9c60613          	addi	a2,a2,-868 # 22e0 <malloc+0xf2>
    164c:	00002597          	auipc	a1,0x2
    1650:	b9458593          	addi	a1,a1,-1132 # 31e0 <malloc+0xff2>
    1654:	00001517          	auipc	a0,0x1
    1658:	cbc50513          	addi	a0,a0,-836 # 2310 <malloc+0x122>
    165c:	2db000ef          	jal	2136 <printf>
    1660:	4505                	li	a0,1
    1662:	62a000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_exec_bin", 0755) == 0, "chmod test_exec_bin to 0755 (executable)");
    1666:	17900693          	li	a3,377
    166a:	00001617          	auipc	a2,0x1
    166e:	c7660613          	addi	a2,a2,-906 # 22e0 <malloc+0xf2>
    1672:	00002597          	auipc	a1,0x2
    1676:	b9e58593          	addi	a1,a1,-1122 # 3210 <malloc+0x1022>
    167a:	00001517          	auipc	a0,0x1
    167e:	c9650513          	addi	a0,a0,-874 # 2310 <malloc+0x122>
    1682:	2b5000ef          	jal	2136 <printf>
    1686:	4505                	li	a0,1
    1688:	604000ef          	jal	1c8c <exit>
  ASSERT(pid2 >= 0, "fork exec worker 2");
    168c:	17d00693          	li	a3,381
    1690:	00001617          	auipc	a2,0x1
    1694:	c5060613          	addi	a2,a2,-944 # 22e0 <malloc+0xf2>
    1698:	00002597          	auipc	a1,0x2
    169c:	ba858593          	addi	a1,a1,-1112 # 3240 <malloc+0x1052>
    16a0:	00001517          	auipc	a0,0x1
    16a4:	c7050513          	addi	a0,a0,-912 # 2310 <malloc+0x122>
    16a8:	28f000ef          	jal	2136 <printf>
    16ac:	4505                	li	a0,1
    16ae:	5de000ef          	jal	1c8c <exit>
    char *argv[] = { "test_exec_bin", "exec_perm_ok", 0 };
    16b2:	00002797          	auipc	a5,0x2
    16b6:	a3678793          	addi	a5,a5,-1482 # 30e8 <malloc+0xefa>
    16ba:	faf43023          	sd	a5,-96(s0)
    16be:	00002797          	auipc	a5,0x2
    16c2:	b9a78793          	addi	a5,a5,-1126 # 3258 <malloc+0x106a>
    16c6:	faf43423          	sd	a5,-88(s0)
    16ca:	fa043823          	sd	zero,-80(s0)
    exec("test_exec_bin", argv);
    16ce:	fa040593          	addi	a1,s0,-96
    16d2:	00002517          	auipc	a0,0x2
    16d6:	a1650513          	addi	a0,a0,-1514 # 30e8 <malloc+0xefa>
    16da:	5ea000ef          	jal	1cc4 <exec>
    // Should never reach here on success
    exit(1);
    16de:	4505                	li	a0,1
    16e0:	5ac000ef          	jal	1c8c <exit>
  }
  wait(&status);
    16e4:	fbc40513          	addi	a0,s0,-68
    16e8:	5ac000ef          	jal	1c94 <wait>
  ASSERT(status == 0, "executable child completed with exit code 0");
    16ec:	fbc42783          	lw	a5,-68(s0)
    16f0:	e795                	bnez	a5,171c <test_exec_permission+0x324>

  unlink("test_exec_bin");
    16f2:	00002517          	auipc	a0,0x2
    16f6:	9f650513          	addi	a0,a0,-1546 # 30e8 <malloc+0xefa>
    16fa:	5e2000ef          	jal	1cdc <unlink>
  printf("[TC-015] PASS: Execute permission enforcement on exec() verified.\n");
    16fe:	00002517          	auipc	a0,0x2
    1702:	b9a50513          	addi	a0,a0,-1126 # 3298 <malloc+0x10aa>
    1706:	231000ef          	jal	2136 <printf>
}
    170a:	60e6                	ld	ra,88(sp)
    170c:	6446                	ld	s0,80(sp)
    170e:	64a6                	ld	s1,72(sp)
    1710:	6906                	ld	s2,64(sp)
    1712:	79e2                	ld	s3,56(sp)
    1714:	7a42                	ld	s4,48(sp)
    1716:	7aa2                	ld	s5,40(sp)
    1718:	6125                	addi	sp,sp,96
    171a:	8082                	ret
  ASSERT(status == 0, "executable child completed with exit code 0");
    171c:	18600693          	li	a3,390
    1720:	00001617          	auipc	a2,0x1
    1724:	bc060613          	addi	a2,a2,-1088 # 22e0 <malloc+0xf2>
    1728:	00002597          	auipc	a1,0x2
    172c:	b4058593          	addi	a1,a1,-1216 # 3268 <malloc+0x107a>
    1730:	00001517          	auipc	a0,0x1
    1734:	be050513          	addi	a0,a0,-1056 # 2310 <malloc+0x122>
    1738:	1ff000ef          	jal	2136 <printf>
    173c:	4505                	li	a0,1
    173e:	54e000ef          	jal	1c8c <exit>

0000000000001742 <test_dir_write_permission>:

void
test_dir_write_permission(void)
{
    1742:	1101                	addi	sp,sp,-32
    1744:	ec06                	sd	ra,24(sp)
    1746:	e822                	sd	s0,16(sp)
    1748:	1000                	addi	s0,sp,32
  unlink("test_dir/f_inner.txt");
    174a:	00002517          	auipc	a0,0x2
    174e:	b9650513          	addi	a0,a0,-1130 # 32e0 <malloc+0x10f2>
    1752:	58a000ef          	jal	1cdc <unlink>
  unlink("test_dir");
    1756:	00002517          	auipc	a0,0x2
    175a:	ba250513          	addi	a0,a0,-1118 # 32f8 <malloc+0x110a>
    175e:	57e000ef          	jal	1cdc <unlink>
  mkdir("test_dir");
    1762:	00002517          	auipc	a0,0x2
    1766:	b9650513          	addi	a0,a0,-1130 # 32f8 <malloc+0x110a>
    176a:	58a000ef          	jal	1cf4 <mkdir>

  int fd = open("test_dir/f_inner.txt", O_CREATE | O_RDWR);
    176e:	20200593          	li	a1,514
    1772:	00002517          	auipc	a0,0x2
    1776:	b6e50513          	addi	a0,a0,-1170 # 32e0 <malloc+0x10f2>
    177a:	552000ef          	jal	1ccc <open>
  ASSERT(fd >= 0, "create test_dir/f_inner.txt");
    177e:	06054f63          	bltz	a0,17fc <test_dir_write_permission+0xba>
  close(fd);
    1782:	532000ef          	jal	1cb4 <close>

  // Make directory read/exec only (0555)
  ASSERT(chmod("test_dir", 0555) == 0, "chmod test_dir to 0555");
    1786:	16d00593          	li	a1,365
    178a:	00002517          	auipc	a0,0x2
    178e:	b6e50513          	addi	a0,a0,-1170 # 32f8 <malloc+0x110a>
    1792:	5ea000ef          	jal	1d7c <chmod>
    1796:	e551                	bnez	a0,1822 <test_dir_write_permission+0xe0>

  int pid = fork();
    1798:	4ec000ef          	jal	1c84 <fork>
  ASSERT(pid >= 0, "fork dir worker");
    179c:	0a054663          	bltz	a0,1848 <test_dir_write_permission+0x106>
  if (pid == 0) {
    17a0:	12051063          	bnez	a0,18c0 <test_dir_write_permission+0x17e>
    ASSERT(setuid(100) == 0, "assume UID 100");
    17a4:	06400513          	li	a0,100
    17a8:	5c4000ef          	jal	1d6c <setuid>
    17ac:	e169                	bnez	a0,186e <test_dir_write_permission+0x12c>

    // Creating file in read-only directory must fail
    int fd2 = open("test_dir/new_f.txt", O_CREATE | O_RDWR);
    17ae:	20200593          	li	a1,514
    17b2:	00002517          	auipc	a0,0x2
    17b6:	b9e50513          	addi	a0,a0,-1122 # 3350 <malloc+0x1162>
    17ba:	512000ef          	jal	1ccc <open>
    ASSERT(fd2 == -1, "open(O_CREATE) fails in 0555 directory");
    17be:	57fd                	li	a5,-1
    17c0:	0cf51a63          	bne	a0,a5,1894 <test_dir_write_permission+0x152>

    // Unlinking file in read-only directory must fail
    ASSERT(unlink("test_dir/f_inner.txt") == -1, "unlink() fails in 0555 directory");
    17c4:	00002517          	auipc	a0,0x2
    17c8:	b1c50513          	addi	a0,a0,-1252 # 32e0 <malloc+0x10f2>
    17cc:	510000ef          	jal	1cdc <unlink>
    17d0:	57fd                	li	a5,-1
    17d2:	0ef50463          	beq	a0,a5,18ba <test_dir_write_permission+0x178>
    17d6:	1a400693          	li	a3,420
    17da:	00001617          	auipc	a2,0x1
    17de:	b0660613          	addi	a2,a2,-1274 # 22e0 <malloc+0xf2>
    17e2:	00002597          	auipc	a1,0x2
    17e6:	bae58593          	addi	a1,a1,-1106 # 3390 <malloc+0x11a2>
    17ea:	00001517          	auipc	a0,0x1
    17ee:	b2650513          	addi	a0,a0,-1242 # 2310 <malloc+0x122>
    17f2:	145000ef          	jal	2136 <printf>
    17f6:	4505                	li	a0,1
    17f8:	494000ef          	jal	1c8c <exit>
  ASSERT(fd >= 0, "create test_dir/f_inner.txt");
    17fc:	19400693          	li	a3,404
    1800:	00001617          	auipc	a2,0x1
    1804:	ae060613          	addi	a2,a2,-1312 # 22e0 <malloc+0xf2>
    1808:	00002597          	auipc	a1,0x2
    180c:	b0058593          	addi	a1,a1,-1280 # 3308 <malloc+0x111a>
    1810:	00001517          	auipc	a0,0x1
    1814:	b0050513          	addi	a0,a0,-1280 # 2310 <malloc+0x122>
    1818:	11f000ef          	jal	2136 <printf>
    181c:	4505                	li	a0,1
    181e:	46e000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_dir", 0555) == 0, "chmod test_dir to 0555");
    1822:	19800693          	li	a3,408
    1826:	00001617          	auipc	a2,0x1
    182a:	aba60613          	addi	a2,a2,-1350 # 22e0 <malloc+0xf2>
    182e:	00002597          	auipc	a1,0x2
    1832:	afa58593          	addi	a1,a1,-1286 # 3328 <malloc+0x113a>
    1836:	00001517          	auipc	a0,0x1
    183a:	ada50513          	addi	a0,a0,-1318 # 2310 <malloc+0x122>
    183e:	0f9000ef          	jal	2136 <printf>
    1842:	4505                	li	a0,1
    1844:	448000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork dir worker");
    1848:	19b00693          	li	a3,411
    184c:	00001617          	auipc	a2,0x1
    1850:	a9460613          	addi	a2,a2,-1388 # 22e0 <malloc+0xf2>
    1854:	00002597          	auipc	a1,0x2
    1858:	aec58593          	addi	a1,a1,-1300 # 3340 <malloc+0x1152>
    185c:	00001517          	auipc	a0,0x1
    1860:	ab450513          	addi	a0,a0,-1356 # 2310 <malloc+0x122>
    1864:	0d3000ef          	jal	2136 <printf>
    1868:	4505                	li	a0,1
    186a:	422000ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "assume UID 100");
    186e:	19d00693          	li	a3,413
    1872:	00001617          	auipc	a2,0x1
    1876:	a6e60613          	addi	a2,a2,-1426 # 22e0 <malloc+0xf2>
    187a:	00002597          	auipc	a1,0x2
    187e:	91e58593          	addi	a1,a1,-1762 # 3198 <malloc+0xfaa>
    1882:	00001517          	auipc	a0,0x1
    1886:	a8e50513          	addi	a0,a0,-1394 # 2310 <malloc+0x122>
    188a:	0ad000ef          	jal	2136 <printf>
    188e:	4505                	li	a0,1
    1890:	3fc000ef          	jal	1c8c <exit>
    ASSERT(fd2 == -1, "open(O_CREATE) fails in 0555 directory");
    1894:	1a100693          	li	a3,417
    1898:	00001617          	auipc	a2,0x1
    189c:	a4860613          	addi	a2,a2,-1464 # 22e0 <malloc+0xf2>
    18a0:	00002597          	auipc	a1,0x2
    18a4:	ac858593          	addi	a1,a1,-1336 # 3368 <malloc+0x117a>
    18a8:	00001517          	auipc	a0,0x1
    18ac:	a6850513          	addi	a0,a0,-1432 # 2310 <malloc+0x122>
    18b0:	087000ef          	jal	2136 <printf>
    18b4:	4505                	li	a0,1
    18b6:	3d6000ef          	jal	1c8c <exit>

    exit(0);
    18ba:	4501                	li	a0,0
    18bc:	3d0000ef          	jal	1c8c <exit>
  }
  int status = 0;
    18c0:	fe042623          	sw	zero,-20(s0)
  wait(&status);
    18c4:	fec40513          	addi	a0,s0,-20
    18c8:	3cc000ef          	jal	1c94 <wait>
  ASSERT(status == 0, "dir worker exited cleanly");
    18cc:	fec42783          	lw	a5,-20(s0)
    18d0:	eb95                	bnez	a5,1904 <test_dir_write_permission+0x1c2>

  // Restore write permission and clean up
  ASSERT(chmod("test_dir", 0755) == 0, "restore test_dir to 0755");
    18d2:	1ed00593          	li	a1,493
    18d6:	00002517          	auipc	a0,0x2
    18da:	a2250513          	addi	a0,a0,-1502 # 32f8 <malloc+0x110a>
    18de:	49e000ef          	jal	1d7c <chmod>
    18e2:	e521                	bnez	a0,192a <test_dir_write_permission+0x1e8>
  unlink("test_dir/f_inner.txt");
    18e4:	00002517          	auipc	a0,0x2
    18e8:	9fc50513          	addi	a0,a0,-1540 # 32e0 <malloc+0x10f2>
    18ec:	3f0000ef          	jal	1cdc <unlink>

  printf("[TC-016] PASS: Directory write permission required to create and unlink files.\n");
    18f0:	00002517          	auipc	a0,0x2
    18f4:	b0850513          	addi	a0,a0,-1272 # 33f8 <malloc+0x120a>
    18f8:	03f000ef          	jal	2136 <printf>
}
    18fc:	60e2                	ld	ra,24(sp)
    18fe:	6442                	ld	s0,16(sp)
    1900:	6105                	addi	sp,sp,32
    1902:	8082                	ret
  ASSERT(status == 0, "dir worker exited cleanly");
    1904:	1aa00693          	li	a3,426
    1908:	00001617          	auipc	a2,0x1
    190c:	9d860613          	addi	a2,a2,-1576 # 22e0 <malloc+0xf2>
    1910:	00002597          	auipc	a1,0x2
    1914:	aa858593          	addi	a1,a1,-1368 # 33b8 <malloc+0x11ca>
    1918:	00001517          	auipc	a0,0x1
    191c:	9f850513          	addi	a0,a0,-1544 # 2310 <malloc+0x122>
    1920:	017000ef          	jal	2136 <printf>
    1924:	4505                	li	a0,1
    1926:	366000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_dir", 0755) == 0, "restore test_dir to 0755");
    192a:	1ad00693          	li	a3,429
    192e:	00001617          	auipc	a2,0x1
    1932:	9b260613          	addi	a2,a2,-1614 # 22e0 <malloc+0xf2>
    1936:	00002597          	auipc	a1,0x2
    193a:	aa258593          	addi	a1,a1,-1374 # 33d8 <malloc+0x11ea>
    193e:	00001517          	auipc	a0,0x1
    1942:	9d250513          	addi	a0,a0,-1582 # 2310 <malloc+0x122>
    1946:	7f0000ef          	jal	2136 <printf>
    194a:	4505                	li	a0,1
    194c:	340000ef          	jal	1c8c <exit>

0000000000001950 <test_syscall_wiring>:

void
test_syscall_wiring(void)
{
    1950:	1141                	addi	sp,sp,-16
    1952:	e406                	sd	ra,8(sp)
    1954:	e022                	sd	s0,0(sp)
    1956:	0800                	addi	s0,sp,16
  printf("[TC-017] PASS: Syscall dispatch numbers 30, 31, 32 and user stubs confirmed working.\n");
    1958:	00002517          	auipc	a0,0x2
    195c:	af050513          	addi	a0,a0,-1296 # 3448 <malloc+0x125a>
    1960:	7d6000ef          	jal	2136 <printf>
}
    1964:	60a2                	ld	ra,8(sp)
    1966:	6402                	ld	s0,0(sp)
    1968:	0141                	addi	sp,sp,16
    196a:	8082                	ret

000000000000196c <main>:

int
main(int argc, char *argv[])
{
    196c:	1141                	addi	sp,sp,-16
    196e:	e406                	sd	ra,8(sp)
    1970:	e022                	sd	s0,0(sp)
    1972:	0800                	addi	s0,sp,16
  printf("=== RUNNING MODULE 5 TEST SUITE (permtest) ===\n");
    1974:	00002517          	auipc	a0,0x2
    1978:	b2c50513          	addi	a0,a0,-1236 # 34a0 <malloc+0x12b2>
    197c:	7ba000ef          	jal	2136 <printf>

  test_syscall_wiring();
    1980:	fd1ff0ef          	jal	1950 <test_syscall_wiring>
  test_initial_uid();
    1984:	e7cfe0ef          	jal	0 <test_initial_uid>
  test_root_setuid();
    1988:	ebefe0ef          	jal	46 <test_root_setuid>
  test_unprivileged_setuid_rejection();
    198c:	fcafe0ef          	jal	156 <test_unprivileged_setuid_rejection>
  test_unprivileged_self_setuid();
    1990:	97ffe0ef          	jal	30e <test_unprivileged_self_setuid>
  test_negative_uid_rejection();
    1994:	acbfe0ef          	jal	45e <test_negative_uid_rejection>
  test_fork_uid_inheritance();
    1998:	b81fe0ef          	jal	518 <test_fork_uid_inheritance>
  test_file_creator_ownership();
    199c:	d0dfe0ef          	jal	6a8 <test_file_creator_ownership>
  test_owner_rw_access();
    19a0:	e8bfe0ef          	jal	82a <test_owner_rw_access>
  test_non_owner_rejection();
    19a4:	83eff0ef          	jal	9e2 <test_non_owner_rejection>
  test_world_read_only_access();
    19a8:	9a4ff0ef          	jal	b4c <test_world_read_only_access>
  test_owner_chmod();
    19ac:	c20ff0ef          	jal	dcc <test_owner_chmod>
  test_non_owner_chmod_rejection();
    19b0:	de2ff0ef          	jal	f92 <test_non_owner_chmod_rejection>
  test_root_chmod_override();
    19b4:	ed4ff0ef          	jal	1088 <test_root_chmod_override>
  test_root_rw_bypass();
    19b8:	82bff0ef          	jal	11e2 <test_root_rw_bypass>
  test_exec_permission();
    19bc:	a3dff0ef          	jal	13f8 <test_exec_permission>
  test_dir_write_permission();
    19c0:	d83ff0ef          	jal	1742 <test_dir_write_permission>

  printf("=== ALL MODULE 5 TESTS PASSED ===\n");
    19c4:	00002517          	auipc	a0,0x2
    19c8:	b0c50513          	addi	a0,a0,-1268 # 34d0 <malloc+0x12e2>
    19cc:	76a000ef          	jal	2136 <printf>
  exit(0);
    19d0:	4501                	li	a0,0
    19d2:	2ba000ef          	jal	1c8c <exit>

00000000000019d6 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    19d6:	1141                	addi	sp,sp,-16
    19d8:	e406                	sd	ra,8(sp)
    19da:	e022                	sd	s0,0(sp)
    19dc:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    19de:	f8fff0ef          	jal	196c <main>
  exit(r);
    19e2:	2aa000ef          	jal	1c8c <exit>

00000000000019e6 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
    19e6:	1141                	addi	sp,sp,-16
    19e8:	e406                	sd	ra,8(sp)
    19ea:	e022                	sd	s0,0(sp)
    19ec:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
    19ee:	87aa                	mv	a5,a0
    19f0:	0585                	addi	a1,a1,1
    19f2:	0785                	addi	a5,a5,1
    19f4:	fff5c703          	lbu	a4,-1(a1)
    19f8:	fee78fa3          	sb	a4,-1(a5)
    19fc:	fb75                	bnez	a4,19f0 <strcpy+0xa>
    ;
  return os;
}
    19fe:	60a2                	ld	ra,8(sp)
    1a00:	6402                	ld	s0,0(sp)
    1a02:	0141                	addi	sp,sp,16
    1a04:	8082                	ret

0000000000001a06 <strcmp>:

int
strcmp(const char *p, const char *q)
{
    1a06:	1141                	addi	sp,sp,-16
    1a08:	e406                	sd	ra,8(sp)
    1a0a:	e022                	sd	s0,0(sp)
    1a0c:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
    1a0e:	00054783          	lbu	a5,0(a0)
    1a12:	cb91                	beqz	a5,1a26 <strcmp+0x20>
    1a14:	0005c703          	lbu	a4,0(a1)
    1a18:	00f71763          	bne	a4,a5,1a26 <strcmp+0x20>
    p++, q++;
    1a1c:	0505                	addi	a0,a0,1
    1a1e:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
    1a20:	00054783          	lbu	a5,0(a0)
    1a24:	fbe5                	bnez	a5,1a14 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
    1a26:	0005c503          	lbu	a0,0(a1)
}
    1a2a:	40a7853b          	subw	a0,a5,a0
    1a2e:	60a2                	ld	ra,8(sp)
    1a30:	6402                	ld	s0,0(sp)
    1a32:	0141                	addi	sp,sp,16
    1a34:	8082                	ret

0000000000001a36 <strlen>:

uint
strlen(const char *s)
{
    1a36:	1141                	addi	sp,sp,-16
    1a38:	e406                	sd	ra,8(sp)
    1a3a:	e022                	sd	s0,0(sp)
    1a3c:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    1a3e:	00054783          	lbu	a5,0(a0)
    1a42:	cf91                	beqz	a5,1a5e <strlen+0x28>
    1a44:	00150793          	addi	a5,a0,1
    1a48:	86be                	mv	a3,a5
    1a4a:	0785                	addi	a5,a5,1
    1a4c:	fff7c703          	lbu	a4,-1(a5)
    1a50:	ff65                	bnez	a4,1a48 <strlen+0x12>
    1a52:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    1a56:	60a2                	ld	ra,8(sp)
    1a58:	6402                	ld	s0,0(sp)
    1a5a:	0141                	addi	sp,sp,16
    1a5c:	8082                	ret
  for (n = 0; s[n]; n++)
    1a5e:	4501                	li	a0,0
    1a60:	bfdd                	j	1a56 <strlen+0x20>

0000000000001a62 <memset>:

void *
memset(void *dst, int c, uint n)
{
    1a62:	1141                	addi	sp,sp,-16
    1a64:	e406                	sd	ra,8(sp)
    1a66:	e022                	sd	s0,0(sp)
    1a68:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    1a6a:	ca19                	beqz	a2,1a80 <memset+0x1e>
    1a6c:	87aa                	mv	a5,a0
    1a6e:	1602                	slli	a2,a2,0x20
    1a70:	9201                	srli	a2,a2,0x20
    1a72:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    1a76:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    1a7a:	0785                	addi	a5,a5,1
    1a7c:	fee79de3          	bne	a5,a4,1a76 <memset+0x14>
  }
  return dst;
}
    1a80:	60a2                	ld	ra,8(sp)
    1a82:	6402                	ld	s0,0(sp)
    1a84:	0141                	addi	sp,sp,16
    1a86:	8082                	ret

0000000000001a88 <strchr>:

char *
strchr(const char *s, char c)
{
    1a88:	1141                	addi	sp,sp,-16
    1a8a:	e406                	sd	ra,8(sp)
    1a8c:	e022                	sd	s0,0(sp)
    1a8e:	0800                	addi	s0,sp,16
  for (; *s; s++)
    1a90:	00054783          	lbu	a5,0(a0)
    1a94:	cf81                	beqz	a5,1aac <strchr+0x24>
    if (*s == c)
    1a96:	00f58763          	beq	a1,a5,1aa4 <strchr+0x1c>
  for (; *s; s++)
    1a9a:	0505                	addi	a0,a0,1
    1a9c:	00054783          	lbu	a5,0(a0)
    1aa0:	fbfd                	bnez	a5,1a96 <strchr+0xe>
      return (char *)s;
  return 0;
    1aa2:	4501                	li	a0,0
}
    1aa4:	60a2                	ld	ra,8(sp)
    1aa6:	6402                	ld	s0,0(sp)
    1aa8:	0141                	addi	sp,sp,16
    1aaa:	8082                	ret
  return 0;
    1aac:	4501                	li	a0,0
    1aae:	bfdd                	j	1aa4 <strchr+0x1c>

0000000000001ab0 <gets>:

char *
gets(char *buf, int max)
{
    1ab0:	711d                	addi	sp,sp,-96
    1ab2:	ec86                	sd	ra,88(sp)
    1ab4:	e8a2                	sd	s0,80(sp)
    1ab6:	e4a6                	sd	s1,72(sp)
    1ab8:	e0ca                	sd	s2,64(sp)
    1aba:	fc4e                	sd	s3,56(sp)
    1abc:	f852                	sd	s4,48(sp)
    1abe:	f456                	sd	s5,40(sp)
    1ac0:	f05a                	sd	s6,32(sp)
    1ac2:	ec5e                	sd	s7,24(sp)
    1ac4:	e862                	sd	s8,16(sp)
    1ac6:	1080                	addi	s0,sp,96
    1ac8:	8baa                	mv	s7,a0
    1aca:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
    1acc:	892a                	mv	s2,a0
    1ace:	4481                	li	s1,0
    cc = read(0, &c, 1);
    1ad0:	faf40b13          	addi	s6,s0,-81
    1ad4:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
    1ad6:	8c26                	mv	s8,s1
    1ad8:	0014899b          	addiw	s3,s1,1
    1adc:	84ce                	mv	s1,s3
    1ade:	0349d463          	bge	s3,s4,1b06 <gets+0x56>
    cc = read(0, &c, 1);
    1ae2:	8656                	mv	a2,s5
    1ae4:	85da                	mv	a1,s6
    1ae6:	4501                	li	a0,0
    1ae8:	1bc000ef          	jal	1ca4 <read>
    if (cc < 1)
    1aec:	00a05d63          	blez	a0,1b06 <gets+0x56>
      break;
    buf[i++] = c;
    1af0:	faf44783          	lbu	a5,-81(s0)
    1af4:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
    1af8:	0905                	addi	s2,s2,1
    1afa:	ff678713          	addi	a4,a5,-10
    1afe:	c319                	beqz	a4,1b04 <gets+0x54>
    1b00:	17cd                	addi	a5,a5,-13
    1b02:	fbf1                	bnez	a5,1ad6 <gets+0x26>
    buf[i++] = c;
    1b04:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
    1b06:	9c5e                	add	s8,s8,s7
    1b08:	000c0023          	sb	zero,0(s8)
  return buf;
}
    1b0c:	855e                	mv	a0,s7
    1b0e:	60e6                	ld	ra,88(sp)
    1b10:	6446                	ld	s0,80(sp)
    1b12:	64a6                	ld	s1,72(sp)
    1b14:	6906                	ld	s2,64(sp)
    1b16:	79e2                	ld	s3,56(sp)
    1b18:	7a42                	ld	s4,48(sp)
    1b1a:	7aa2                	ld	s5,40(sp)
    1b1c:	7b02                	ld	s6,32(sp)
    1b1e:	6be2                	ld	s7,24(sp)
    1b20:	6c42                	ld	s8,16(sp)
    1b22:	6125                	addi	sp,sp,96
    1b24:	8082                	ret

0000000000001b26 <stat>:

int
stat(const char *n, struct stat *st)
{
    1b26:	1101                	addi	sp,sp,-32
    1b28:	ec06                	sd	ra,24(sp)
    1b2a:	e822                	sd	s0,16(sp)
    1b2c:	e04a                	sd	s2,0(sp)
    1b2e:	1000                	addi	s0,sp,32
    1b30:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    1b32:	4581                	li	a1,0
    1b34:	198000ef          	jal	1ccc <open>
  if (fd < 0)
    1b38:	02054263          	bltz	a0,1b5c <stat+0x36>
    1b3c:	e426                	sd	s1,8(sp)
    1b3e:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    1b40:	85ca                	mv	a1,s2
    1b42:	1a2000ef          	jal	1ce4 <fstat>
    1b46:	892a                	mv	s2,a0
  close(fd);
    1b48:	8526                	mv	a0,s1
    1b4a:	16a000ef          	jal	1cb4 <close>
  return r;
    1b4e:	64a2                	ld	s1,8(sp)
}
    1b50:	854a                	mv	a0,s2
    1b52:	60e2                	ld	ra,24(sp)
    1b54:	6442                	ld	s0,16(sp)
    1b56:	6902                	ld	s2,0(sp)
    1b58:	6105                	addi	sp,sp,32
    1b5a:	8082                	ret
    return -1;
    1b5c:	57fd                	li	a5,-1
    1b5e:	893e                	mv	s2,a5
    1b60:	bfc5                	j	1b50 <stat+0x2a>

0000000000001b62 <atoi>:

int
atoi(const char *s)
{
    1b62:	1141                	addi	sp,sp,-16
    1b64:	e406                	sd	ra,8(sp)
    1b66:	e022                	sd	s0,0(sp)
    1b68:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
    1b6a:	00054683          	lbu	a3,0(a0)
    1b6e:	fd06879b          	addiw	a5,a3,-48
    1b72:	0ff7f793          	zext.b	a5,a5
    1b76:	4625                	li	a2,9
    1b78:	02f66963          	bltu	a2,a5,1baa <atoi+0x48>
    1b7c:	872a                	mv	a4,a0
  n = 0;
    1b7e:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
    1b80:	0705                	addi	a4,a4,1
    1b82:	0025179b          	slliw	a5,a0,0x2
    1b86:	9fa9                	addw	a5,a5,a0
    1b88:	0017979b          	slliw	a5,a5,0x1
    1b8c:	9fb5                	addw	a5,a5,a3
    1b8e:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
    1b92:	00074683          	lbu	a3,0(a4)
    1b96:	fd06879b          	addiw	a5,a3,-48
    1b9a:	0ff7f793          	zext.b	a5,a5
    1b9e:	fef671e3          	bgeu	a2,a5,1b80 <atoi+0x1e>
  return n;
}
    1ba2:	60a2                	ld	ra,8(sp)
    1ba4:	6402                	ld	s0,0(sp)
    1ba6:	0141                	addi	sp,sp,16
    1ba8:	8082                	ret
  n = 0;
    1baa:	4501                	li	a0,0
    1bac:	bfdd                	j	1ba2 <atoi+0x40>

0000000000001bae <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
    1bae:	1141                	addi	sp,sp,-16
    1bb0:	e406                	sd	ra,8(sp)
    1bb2:	e022                	sd	s0,0(sp)
    1bb4:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    1bb6:	02b57563          	bgeu	a0,a1,1be0 <memmove+0x32>
    while (n-- > 0)
    1bba:	00c05f63          	blez	a2,1bd8 <memmove+0x2a>
    1bbe:	1602                	slli	a2,a2,0x20
    1bc0:	9201                	srli	a2,a2,0x20
    1bc2:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    1bc6:	872a                	mv	a4,a0
      *dst++ = *src++;
    1bc8:	0585                	addi	a1,a1,1
    1bca:	0705                	addi	a4,a4,1
    1bcc:	fff5c683          	lbu	a3,-1(a1)
    1bd0:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    1bd4:	fee79ae3          	bne	a5,a4,1bc8 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    1bd8:	60a2                	ld	ra,8(sp)
    1bda:	6402                	ld	s0,0(sp)
    1bdc:	0141                	addi	sp,sp,16
    1bde:	8082                	ret
    while (n-- > 0)
    1be0:	fec05ce3          	blez	a2,1bd8 <memmove+0x2a>
    dst += n;
    1be4:	00c50733          	add	a4,a0,a2
    src += n;
    1be8:	95b2                	add	a1,a1,a2
    1bea:	fff6079b          	addiw	a5,a2,-1
    1bee:	1782                	slli	a5,a5,0x20
    1bf0:	9381                	srli	a5,a5,0x20
    1bf2:	fff7c793          	not	a5,a5
    1bf6:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    1bf8:	15fd                	addi	a1,a1,-1
    1bfa:	177d                	addi	a4,a4,-1
    1bfc:	0005c683          	lbu	a3,0(a1)
    1c00:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
    1c04:	fef71ae3          	bne	a4,a5,1bf8 <memmove+0x4a>
    1c08:	bfc1                	j	1bd8 <memmove+0x2a>

0000000000001c0a <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    1c0a:	1141                	addi	sp,sp,-16
    1c0c:	e406                	sd	ra,8(sp)
    1c0e:	e022                	sd	s0,0(sp)
    1c10:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    1c12:	c61d                	beqz	a2,1c40 <memcmp+0x36>
    1c14:	1602                	slli	a2,a2,0x20
    1c16:	9201                	srli	a2,a2,0x20
    1c18:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
    1c1c:	00054783          	lbu	a5,0(a0)
    1c20:	0005c703          	lbu	a4,0(a1)
    1c24:	00e79863          	bne	a5,a4,1c34 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
    1c28:	0505                	addi	a0,a0,1
    p2++;
    1c2a:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    1c2c:	fed518e3          	bne	a0,a3,1c1c <memcmp+0x12>
  }
  return 0;
    1c30:	4501                	li	a0,0
    1c32:	a019                	j	1c38 <memcmp+0x2e>
      return *p1 - *p2;
    1c34:	40e7853b          	subw	a0,a5,a4
}
    1c38:	60a2                	ld	ra,8(sp)
    1c3a:	6402                	ld	s0,0(sp)
    1c3c:	0141                	addi	sp,sp,16
    1c3e:	8082                	ret
  return 0;
    1c40:	4501                	li	a0,0
    1c42:	bfdd                	j	1c38 <memcmp+0x2e>

0000000000001c44 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    1c44:	1141                	addi	sp,sp,-16
    1c46:	e406                	sd	ra,8(sp)
    1c48:	e022                	sd	s0,0(sp)
    1c4a:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    1c4c:	f63ff0ef          	jal	1bae <memmove>
}
    1c50:	60a2                	ld	ra,8(sp)
    1c52:	6402                	ld	s0,0(sp)
    1c54:	0141                	addi	sp,sp,16
    1c56:	8082                	ret

0000000000001c58 <sbrk>:

char *
sbrk(int n)
{
    1c58:	1141                	addi	sp,sp,-16
    1c5a:	e406                	sd	ra,8(sp)
    1c5c:	e022                	sd	s0,0(sp)
    1c5e:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    1c60:	4585                	li	a1,1
    1c62:	0b2000ef          	jal	1d14 <sys_sbrk>
}
    1c66:	60a2                	ld	ra,8(sp)
    1c68:	6402                	ld	s0,0(sp)
    1c6a:	0141                	addi	sp,sp,16
    1c6c:	8082                	ret

0000000000001c6e <sbrklazy>:

char *
sbrklazy(int n)
{
    1c6e:	1141                	addi	sp,sp,-16
    1c70:	e406                	sd	ra,8(sp)
    1c72:	e022                	sd	s0,0(sp)
    1c74:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    1c76:	4589                	li	a1,2
    1c78:	09c000ef          	jal	1d14 <sys_sbrk>
}
    1c7c:	60a2                	ld	ra,8(sp)
    1c7e:	6402                	ld	s0,0(sp)
    1c80:	0141                	addi	sp,sp,16
    1c82:	8082                	ret

0000000000001c84 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    1c84:	4885                	li	a7,1
 ecall
    1c86:	00000073          	ecall
 ret
    1c8a:	8082                	ret

0000000000001c8c <exit>:
.global exit
exit:
 li a7, SYS_exit
    1c8c:	4889                	li	a7,2
 ecall
    1c8e:	00000073          	ecall
 ret
    1c92:	8082                	ret

0000000000001c94 <wait>:
.global wait
wait:
 li a7, SYS_wait
    1c94:	488d                	li	a7,3
 ecall
    1c96:	00000073          	ecall
 ret
    1c9a:	8082                	ret

0000000000001c9c <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    1c9c:	4891                	li	a7,4
 ecall
    1c9e:	00000073          	ecall
 ret
    1ca2:	8082                	ret

0000000000001ca4 <read>:
.global read
read:
 li a7, SYS_read
    1ca4:	4895                	li	a7,5
 ecall
    1ca6:	00000073          	ecall
 ret
    1caa:	8082                	ret

0000000000001cac <write>:
.global write
write:
 li a7, SYS_write
    1cac:	48c1                	li	a7,16
 ecall
    1cae:	00000073          	ecall
 ret
    1cb2:	8082                	ret

0000000000001cb4 <close>:
.global close
close:
 li a7, SYS_close
    1cb4:	48d5                	li	a7,21
 ecall
    1cb6:	00000073          	ecall
 ret
    1cba:	8082                	ret

0000000000001cbc <kill>:
.global kill
kill:
 li a7, SYS_kill
    1cbc:	4899                	li	a7,6
 ecall
    1cbe:	00000073          	ecall
 ret
    1cc2:	8082                	ret

0000000000001cc4 <exec>:
.global exec
exec:
 li a7, SYS_exec
    1cc4:	489d                	li	a7,7
 ecall
    1cc6:	00000073          	ecall
 ret
    1cca:	8082                	ret

0000000000001ccc <open>:
.global open
open:
 li a7, SYS_open
    1ccc:	48bd                	li	a7,15
 ecall
    1cce:	00000073          	ecall
 ret
    1cd2:	8082                	ret

0000000000001cd4 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    1cd4:	48c5                	li	a7,17
 ecall
    1cd6:	00000073          	ecall
 ret
    1cda:	8082                	ret

0000000000001cdc <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    1cdc:	48c9                	li	a7,18
 ecall
    1cde:	00000073          	ecall
 ret
    1ce2:	8082                	ret

0000000000001ce4 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    1ce4:	48a1                	li	a7,8
 ecall
    1ce6:	00000073          	ecall
 ret
    1cea:	8082                	ret

0000000000001cec <link>:
.global link
link:
 li a7, SYS_link
    1cec:	48cd                	li	a7,19
 ecall
    1cee:	00000073          	ecall
 ret
    1cf2:	8082                	ret

0000000000001cf4 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    1cf4:	48d1                	li	a7,20
 ecall
    1cf6:	00000073          	ecall
 ret
    1cfa:	8082                	ret

0000000000001cfc <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    1cfc:	48a5                	li	a7,9
 ecall
    1cfe:	00000073          	ecall
 ret
    1d02:	8082                	ret

0000000000001d04 <dup>:
.global dup
dup:
 li a7, SYS_dup
    1d04:	48a9                	li	a7,10
 ecall
    1d06:	00000073          	ecall
 ret
    1d0a:	8082                	ret

0000000000001d0c <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    1d0c:	48ad                	li	a7,11
 ecall
    1d0e:	00000073          	ecall
 ret
    1d12:	8082                	ret

0000000000001d14 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    1d14:	48b1                	li	a7,12
 ecall
    1d16:	00000073          	ecall
 ret
    1d1a:	8082                	ret

0000000000001d1c <pause>:
.global pause
pause:
 li a7, SYS_pause
    1d1c:	48b5                	li	a7,13
 ecall
    1d1e:	00000073          	ecall
 ret
    1d22:	8082                	ret

0000000000001d24 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    1d24:	48b9                	li	a7,14
 ecall
    1d26:	00000073          	ecall
 ret
    1d2a:	8082                	ret

0000000000001d2c <sync>:
.global sync
sync:
 li a7, SYS_sync
    1d2c:	48d9                	li	a7,22
 ecall
    1d2e:	00000073          	ecall
 ret
    1d32:	8082                	ret

0000000000001d34 <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
    1d34:	48dd                	li	a7,23
 ecall
    1d36:	00000073          	ecall
 ret
    1d3a:	8082                	ret

0000000000001d3c <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
    1d3c:	48e1                	li	a7,24
 ecall
    1d3e:	00000073          	ecall
 ret
    1d42:	8082                	ret

0000000000001d44 <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
    1d44:	48e5                	li	a7,25
 ecall
    1d46:	00000073          	ecall
 ret
    1d4a:	8082                	ret

0000000000001d4c <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
    1d4c:	48e9                	li	a7,26
 ecall
    1d4e:	00000073          	ecall
 ret
    1d52:	8082                	ret

0000000000001d54 <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
    1d54:	48ed                	li	a7,27
 ecall
    1d56:	00000073          	ecall
 ret
    1d5a:	8082                	ret

0000000000001d5c <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
    1d5c:	48f1                	li	a7,28
 ecall
    1d5e:	00000073          	ecall
 ret
    1d62:	8082                	ret

0000000000001d64 <klog>:
.global klog
klog:
 li a7, SYS_klog
    1d64:	48f5                	li	a7,29
 ecall
    1d66:	00000073          	ecall
 ret
    1d6a:	8082                	ret

0000000000001d6c <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
    1d6c:	48f9                	li	a7,30
 ecall
    1d6e:	00000073          	ecall
 ret
    1d72:	8082                	ret

0000000000001d74 <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
    1d74:	48fd                	li	a7,31
 ecall
    1d76:	00000073          	ecall
 ret
    1d7a:	8082                	ret

0000000000001d7c <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
    1d7c:	02000893          	li	a7,32
 ecall
    1d80:	00000073          	ecall
 ret
    1d84:	8082                	ret

0000000000001d86 <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
    1d86:	02100893          	li	a7,33
 ecall
    1d8a:	00000073          	ecall
 ret
    1d8e:	8082                	ret

0000000000001d90 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    1d90:	1101                	addi	sp,sp,-32
    1d92:	ec06                	sd	ra,24(sp)
    1d94:	e822                	sd	s0,16(sp)
    1d96:	1000                	addi	s0,sp,32
    1d98:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    1d9c:	4605                	li	a2,1
    1d9e:	fef40593          	addi	a1,s0,-17
    1da2:	f0bff0ef          	jal	1cac <write>
}
    1da6:	60e2                	ld	ra,24(sp)
    1da8:	6442                	ld	s0,16(sp)
    1daa:	6105                	addi	sp,sp,32
    1dac:	8082                	ret

0000000000001dae <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    1dae:	715d                	addi	sp,sp,-80
    1db0:	e486                	sd	ra,72(sp)
    1db2:	e0a2                	sd	s0,64(sp)
    1db4:	f84a                	sd	s2,48(sp)
    1db6:	f44e                	sd	s3,40(sp)
    1db8:	0880                	addi	s0,sp,80
    1dba:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    1dbc:	c6d1                	beqz	a3,1e48 <printint+0x9a>
    1dbe:	0805d563          	bgez	a1,1e48 <printint+0x9a>
    neg = 1;
    x = -xx;
    1dc2:	40b005b3          	neg	a1,a1
    neg = 1;
    1dc6:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    1dc8:	fb840993          	addi	s3,s0,-72
  neg = 0;
    1dcc:	86ce                	mv	a3,s3
  i = 0;
    1dce:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    1dd0:	00001817          	auipc	a6,0x1
    1dd4:	73080813          	addi	a6,a6,1840 # 3500 <digits>
    1dd8:	88ba                	mv	a7,a4
    1dda:	0017051b          	addiw	a0,a4,1
    1dde:	872a                	mv	a4,a0
    1de0:	02c5f7b3          	remu	a5,a1,a2
    1de4:	97c2                	add	a5,a5,a6
    1de6:	0007c783          	lbu	a5,0(a5)
    1dea:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    1dee:	87ae                	mv	a5,a1
    1df0:	02c5d5b3          	divu	a1,a1,a2
    1df4:	0685                	addi	a3,a3,1
    1df6:	fec7f1e3          	bgeu	a5,a2,1dd8 <printint+0x2a>
  if (neg)
    1dfa:	00030c63          	beqz	t1,1e12 <printint+0x64>
    buf[i++] = '-';
    1dfe:	fd050793          	addi	a5,a0,-48
    1e02:	00878533          	add	a0,a5,s0
    1e06:	02d00793          	li	a5,45
    1e0a:	fef50423          	sb	a5,-24(a0)
    1e0e:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    1e12:	02e05563          	blez	a4,1e3c <printint+0x8e>
    1e16:	fc26                	sd	s1,56(sp)
    1e18:	377d                	addiw	a4,a4,-1
    1e1a:	00e984b3          	add	s1,s3,a4
    1e1e:	19fd                	addi	s3,s3,-1
    1e20:	99ba                	add	s3,s3,a4
    1e22:	1702                	slli	a4,a4,0x20
    1e24:	9301                	srli	a4,a4,0x20
    1e26:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    1e2a:	0004c583          	lbu	a1,0(s1)
    1e2e:	854a                	mv	a0,s2
    1e30:	f61ff0ef          	jal	1d90 <putc>
  while (--i >= 0)
    1e34:	14fd                	addi	s1,s1,-1
    1e36:	ff349ae3          	bne	s1,s3,1e2a <printint+0x7c>
    1e3a:	74e2                	ld	s1,56(sp)
}
    1e3c:	60a6                	ld	ra,72(sp)
    1e3e:	6406                	ld	s0,64(sp)
    1e40:	7942                	ld	s2,48(sp)
    1e42:	79a2                	ld	s3,40(sp)
    1e44:	6161                	addi	sp,sp,80
    1e46:	8082                	ret
  neg = 0;
    1e48:	4301                	li	t1,0
    1e4a:	bfbd                	j	1dc8 <printint+0x1a>

0000000000001e4c <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1e4c:	711d                	addi	sp,sp,-96
    1e4e:	ec86                	sd	ra,88(sp)
    1e50:	e8a2                	sd	s0,80(sp)
    1e52:	e4a6                	sd	s1,72(sp)
    1e54:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    1e56:	0005c483          	lbu	s1,0(a1)
    1e5a:	22048363          	beqz	s1,2080 <vprintf+0x234>
    1e5e:	e0ca                	sd	s2,64(sp)
    1e60:	fc4e                	sd	s3,56(sp)
    1e62:	f852                	sd	s4,48(sp)
    1e64:	f456                	sd	s5,40(sp)
    1e66:	f05a                	sd	s6,32(sp)
    1e68:	ec5e                	sd	s7,24(sp)
    1e6a:	e862                	sd	s8,16(sp)
    1e6c:	8b2a                	mv	s6,a0
    1e6e:	8a2e                	mv	s4,a1
    1e70:	8bb2                	mv	s7,a2
  state = 0;
    1e72:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1e74:	4901                	li	s2,0
    1e76:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1e78:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1e7c:	06400c13          	li	s8,100
    1e80:	a00d                	j	1ea2 <vprintf+0x56>
        putc(fd, c0);
    1e82:	85a6                	mv	a1,s1
    1e84:	855a                	mv	a0,s6
    1e86:	f0bff0ef          	jal	1d90 <putc>
    1e8a:	a019                	j	1e90 <vprintf+0x44>
    } else if (state == '%') {
    1e8c:	03598363          	beq	s3,s5,1eb2 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1e90:	0019079b          	addiw	a5,s2,1
    1e94:	893e                	mv	s2,a5
    1e96:	873e                	mv	a4,a5
    1e98:	97d2                	add	a5,a5,s4
    1e9a:	0007c483          	lbu	s1,0(a5)
    1e9e:	1c048a63          	beqz	s1,2072 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    1ea2:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1ea6:	fe0993e3          	bnez	s3,1e8c <vprintf+0x40>
      if (c0 == '%') {
    1eaa:	fd579ce3          	bne	a5,s5,1e82 <vprintf+0x36>
        state = '%';
    1eae:	89be                	mv	s3,a5
    1eb0:	b7c5                	j	1e90 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    1eb2:	00ea06b3          	add	a3,s4,a4
    1eb6:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1eba:	1c060863          	beqz	a2,208a <vprintf+0x23e>
      if (c0 == 'd') {
    1ebe:	03878763          	beq	a5,s8,1eec <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    1ec2:	f9478693          	addi	a3,a5,-108
    1ec6:	0016b693          	seqz	a3,a3
    1eca:	f9c60593          	addi	a1,a2,-100
    1ece:	e99d                	bnez	a1,1f04 <vprintf+0xb8>
    1ed0:	ca95                	beqz	a3,1f04 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1ed2:	008b8493          	addi	s1,s7,8
    1ed6:	4685                	li	a3,1
    1ed8:	4629                	li	a2,10
    1eda:	000bb583          	ld	a1,0(s7)
    1ede:	855a                	mv	a0,s6
    1ee0:	ecfff0ef          	jal	1dae <printint>
        i += 1;
    1ee4:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1ee6:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1ee8:	4981                	li	s3,0
    1eea:	b75d                	j	1e90 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1eec:	008b8493          	addi	s1,s7,8
    1ef0:	4685                	li	a3,1
    1ef2:	4629                	li	a2,10
    1ef4:	000ba583          	lw	a1,0(s7)
    1ef8:	855a                	mv	a0,s6
    1efa:	eb5ff0ef          	jal	1dae <printint>
    1efe:	8ba6                	mv	s7,s1
      state = 0;
    1f00:	4981                	li	s3,0
    1f02:	b779                	j	1e90 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1f04:	9752                	add	a4,a4,s4
    1f06:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1f0a:	f9460713          	addi	a4,a2,-108
    1f0e:	00173713          	seqz	a4,a4
    1f12:	8f75                	and	a4,a4,a3
    1f14:	f9c58513          	addi	a0,a1,-100
    1f18:	18051363          	bnez	a0,209e <vprintf+0x252>
    1f1c:	18070163          	beqz	a4,209e <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f20:	008b8493          	addi	s1,s7,8
    1f24:	4685                	li	a3,1
    1f26:	4629                	li	a2,10
    1f28:	000bb583          	ld	a1,0(s7)
    1f2c:	855a                	mv	a0,s6
    1f2e:	e81ff0ef          	jal	1dae <printint>
        i += 2;
    1f32:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f34:	8ba6                	mv	s7,s1
      state = 0;
    1f36:	4981                	li	s3,0
        i += 2;
    1f38:	bfa1                	j	1e90 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1f3a:	008b8493          	addi	s1,s7,8
    1f3e:	4681                	li	a3,0
    1f40:	4629                	li	a2,10
    1f42:	000be583          	lwu	a1,0(s7)
    1f46:	855a                	mv	a0,s6
    1f48:	e67ff0ef          	jal	1dae <printint>
    1f4c:	8ba6                	mv	s7,s1
      state = 0;
    1f4e:	4981                	li	s3,0
    1f50:	b781                	j	1e90 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f52:	008b8493          	addi	s1,s7,8
    1f56:	4681                	li	a3,0
    1f58:	4629                	li	a2,10
    1f5a:	000bb583          	ld	a1,0(s7)
    1f5e:	855a                	mv	a0,s6
    1f60:	e4fff0ef          	jal	1dae <printint>
        i += 1;
    1f64:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f66:	8ba6                	mv	s7,s1
      state = 0;
    1f68:	4981                	li	s3,0
    1f6a:	b71d                	j	1e90 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f6c:	008b8493          	addi	s1,s7,8
    1f70:	4681                	li	a3,0
    1f72:	4629                	li	a2,10
    1f74:	000bb583          	ld	a1,0(s7)
    1f78:	855a                	mv	a0,s6
    1f7a:	e35ff0ef          	jal	1dae <printint>
        i += 2;
    1f7e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f80:	8ba6                	mv	s7,s1
      state = 0;
    1f82:	4981                	li	s3,0
        i += 2;
    1f84:	b731                	j	1e90 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1f86:	008b8493          	addi	s1,s7,8
    1f8a:	4681                	li	a3,0
    1f8c:	4641                	li	a2,16
    1f8e:	000be583          	lwu	a1,0(s7)
    1f92:	855a                	mv	a0,s6
    1f94:	e1bff0ef          	jal	1dae <printint>
    1f98:	8ba6                	mv	s7,s1
      state = 0;
    1f9a:	4981                	li	s3,0
    1f9c:	bdd5                	j	1e90 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1f9e:	008b8493          	addi	s1,s7,8
    1fa2:	4681                	li	a3,0
    1fa4:	4641                	li	a2,16
    1fa6:	000bb583          	ld	a1,0(s7)
    1faa:	855a                	mv	a0,s6
    1fac:	e03ff0ef          	jal	1dae <printint>
        i += 1;
    1fb0:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fb2:	8ba6                	mv	s7,s1
      state = 0;
    1fb4:	4981                	li	s3,0
    1fb6:	bde9                	j	1e90 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fb8:	008b8493          	addi	s1,s7,8
    1fbc:	4681                	li	a3,0
    1fbe:	4641                	li	a2,16
    1fc0:	000bb583          	ld	a1,0(s7)
    1fc4:	855a                	mv	a0,s6
    1fc6:	de9ff0ef          	jal	1dae <printint>
        i += 2;
    1fca:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fcc:	8ba6                	mv	s7,s1
      state = 0;
    1fce:	4981                	li	s3,0
        i += 2;
    1fd0:	b5c1                	j	1e90 <vprintf+0x44>
    1fd2:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1fd4:	008b8793          	addi	a5,s7,8
    1fd8:	8cbe                	mv	s9,a5
    1fda:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1fde:	03000593          	li	a1,48
    1fe2:	855a                	mv	a0,s6
    1fe4:	dadff0ef          	jal	1d90 <putc>
  putc(fd, 'x');
    1fe8:	07800593          	li	a1,120
    1fec:	855a                	mv	a0,s6
    1fee:	da3ff0ef          	jal	1d90 <putc>
    1ff2:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1ff4:	00001b97          	auipc	s7,0x1
    1ff8:	50cb8b93          	addi	s7,s7,1292 # 3500 <digits>
    1ffc:	03c9d793          	srli	a5,s3,0x3c
    2000:	97de                	add	a5,a5,s7
    2002:	0007c583          	lbu	a1,0(a5)
    2006:	855a                	mv	a0,s6
    2008:	d89ff0ef          	jal	1d90 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    200c:	0992                	slli	s3,s3,0x4
    200e:	34fd                	addiw	s1,s1,-1
    2010:	f4f5                	bnez	s1,1ffc <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    2012:	8be6                	mv	s7,s9
      state = 0;
    2014:	4981                	li	s3,0
    2016:	6ca2                	ld	s9,8(sp)
    2018:	bda5                	j	1e90 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    201a:	008b8493          	addi	s1,s7,8
    201e:	000bc583          	lbu	a1,0(s7)
    2022:	855a                	mv	a0,s6
    2024:	d6dff0ef          	jal	1d90 <putc>
    2028:	8ba6                	mv	s7,s1
      state = 0;
    202a:	4981                	li	s3,0
    202c:	b595                	j	1e90 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    202e:	008b8993          	addi	s3,s7,8
    2032:	000bb483          	ld	s1,0(s7)
    2036:	cc91                	beqz	s1,2052 <vprintf+0x206>
        for (; *s; s++)
    2038:	0004c583          	lbu	a1,0(s1)
    203c:	c985                	beqz	a1,206c <vprintf+0x220>
          putc(fd, *s);
    203e:	855a                	mv	a0,s6
    2040:	d51ff0ef          	jal	1d90 <putc>
        for (; *s; s++)
    2044:	0485                	addi	s1,s1,1
    2046:	0004c583          	lbu	a1,0(s1)
    204a:	f9f5                	bnez	a1,203e <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    204c:	8bce                	mv	s7,s3
      state = 0;
    204e:	4981                	li	s3,0
    2050:	b581                	j	1e90 <vprintf+0x44>
          s = "(null)";
    2052:	00001497          	auipc	s1,0x1
    2056:	4a648493          	addi	s1,s1,1190 # 34f8 <malloc+0x130a>
        for (; *s; s++)
    205a:	02800593          	li	a1,40
    205e:	b7c5                	j	203e <vprintf+0x1f2>
        putc(fd, '%');
    2060:	85be                	mv	a1,a5
    2062:	855a                	mv	a0,s6
    2064:	d2dff0ef          	jal	1d90 <putc>
      state = 0;
    2068:	4981                	li	s3,0
    206a:	b51d                	j	1e90 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    206c:	8bce                	mv	s7,s3
      state = 0;
    206e:	4981                	li	s3,0
    2070:	b505                	j	1e90 <vprintf+0x44>
    2072:	6906                	ld	s2,64(sp)
    2074:	79e2                	ld	s3,56(sp)
    2076:	7a42                	ld	s4,48(sp)
    2078:	7aa2                	ld	s5,40(sp)
    207a:	7b02                	ld	s6,32(sp)
    207c:	6be2                	ld	s7,24(sp)
    207e:	6c42                	ld	s8,16(sp)
    }
  }
}
    2080:	60e6                	ld	ra,88(sp)
    2082:	6446                	ld	s0,80(sp)
    2084:	64a6                	ld	s1,72(sp)
    2086:	6125                	addi	sp,sp,96
    2088:	8082                	ret
      if (c0 == 'd') {
    208a:	06400713          	li	a4,100
    208e:	e4e78fe3          	beq	a5,a4,1eec <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    2092:	f9478693          	addi	a3,a5,-108
    2096:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    209a:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    209c:	4701                	li	a4,0
      } else if (c0 == 'u') {
    209e:	07500513          	li	a0,117
    20a2:	e8a78ce3          	beq	a5,a0,1f3a <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    20a6:	f8b60513          	addi	a0,a2,-117
    20aa:	e119                	bnez	a0,20b0 <vprintf+0x264>
    20ac:	ea0693e3          	bnez	a3,1f52 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    20b0:	f8b58513          	addi	a0,a1,-117
    20b4:	e119                	bnez	a0,20ba <vprintf+0x26e>
    20b6:	ea071be3          	bnez	a4,1f6c <vprintf+0x120>
      } else if (c0 == 'x') {
    20ba:	07800513          	li	a0,120
    20be:	eca784e3          	beq	a5,a0,1f86 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    20c2:	f8860613          	addi	a2,a2,-120
    20c6:	e219                	bnez	a2,20cc <vprintf+0x280>
    20c8:	ec069be3          	bnez	a3,1f9e <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    20cc:	f8858593          	addi	a1,a1,-120
    20d0:	e199                	bnez	a1,20d6 <vprintf+0x28a>
    20d2:	ee0713e3          	bnez	a4,1fb8 <vprintf+0x16c>
      } else if (c0 == 'p') {
    20d6:	07000713          	li	a4,112
    20da:	eee78ce3          	beq	a5,a4,1fd2 <vprintf+0x186>
      } else if (c0 == 'c') {
    20de:	06300713          	li	a4,99
    20e2:	f2e78ce3          	beq	a5,a4,201a <vprintf+0x1ce>
      } else if (c0 == 's') {
    20e6:	07300713          	li	a4,115
    20ea:	f4e782e3          	beq	a5,a4,202e <vprintf+0x1e2>
      } else if (c0 == '%') {
    20ee:	02500713          	li	a4,37
    20f2:	f6e787e3          	beq	a5,a4,2060 <vprintf+0x214>
        putc(fd, '%');
    20f6:	02500593          	li	a1,37
    20fa:	855a                	mv	a0,s6
    20fc:	c95ff0ef          	jal	1d90 <putc>
        putc(fd, c0);
    2100:	85a6                	mv	a1,s1
    2102:	855a                	mv	a0,s6
    2104:	c8dff0ef          	jal	1d90 <putc>
      state = 0;
    2108:	4981                	li	s3,0
    210a:	b359                	j	1e90 <vprintf+0x44>

000000000000210c <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    210c:	715d                	addi	sp,sp,-80
    210e:	ec06                	sd	ra,24(sp)
    2110:	e822                	sd	s0,16(sp)
    2112:	1000                	addi	s0,sp,32
    2114:	e010                	sd	a2,0(s0)
    2116:	e414                	sd	a3,8(s0)
    2118:	e818                	sd	a4,16(s0)
    211a:	ec1c                	sd	a5,24(s0)
    211c:	03043023          	sd	a6,32(s0)
    2120:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    2124:	8622                	mv	a2,s0
    2126:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    212a:	d23ff0ef          	jal	1e4c <vprintf>
}
    212e:	60e2                	ld	ra,24(sp)
    2130:	6442                	ld	s0,16(sp)
    2132:	6161                	addi	sp,sp,80
    2134:	8082                	ret

0000000000002136 <printf>:

void
printf(const char *fmt, ...)
{
    2136:	711d                	addi	sp,sp,-96
    2138:	ec06                	sd	ra,24(sp)
    213a:	e822                	sd	s0,16(sp)
    213c:	1000                	addi	s0,sp,32
    213e:	e40c                	sd	a1,8(s0)
    2140:	e810                	sd	a2,16(s0)
    2142:	ec14                	sd	a3,24(s0)
    2144:	f018                	sd	a4,32(s0)
    2146:	f41c                	sd	a5,40(s0)
    2148:	03043823          	sd	a6,48(s0)
    214c:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    2150:	00840613          	addi	a2,s0,8
    2154:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    2158:	85aa                	mv	a1,a0
    215a:	4505                	li	a0,1
    215c:	cf1ff0ef          	jal	1e4c <vprintf>
}
    2160:	60e2                	ld	ra,24(sp)
    2162:	6442                	ld	s0,16(sp)
    2164:	6125                	addi	sp,sp,96
    2166:	8082                	ret

0000000000002168 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    2168:	1141                	addi	sp,sp,-16
    216a:	e406                	sd	ra,8(sp)
    216c:	e022                	sd	s0,0(sp)
    216e:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    2170:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    2174:	00002797          	auipc	a5,0x2
    2178:	e8c7b783          	ld	a5,-372(a5) # 4000 <freep>
    217c:	a039                	j	218a <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    217e:	6398                	ld	a4,0(a5)
    2180:	00e7e463          	bltu	a5,a4,2188 <free+0x20>
    2184:	00e6ea63          	bltu	a3,a4,2198 <free+0x30>
{
    2188:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    218a:	fed7fae3          	bgeu	a5,a3,217e <free+0x16>
    218e:	6398                	ld	a4,0(a5)
    2190:	00e6e463          	bltu	a3,a4,2198 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    2194:	fee7eae3          	bltu	a5,a4,2188 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    2198:	ff852583          	lw	a1,-8(a0)
    219c:	6390                	ld	a2,0(a5)
    219e:	02059813          	slli	a6,a1,0x20
    21a2:	01c85713          	srli	a4,a6,0x1c
    21a6:	9736                	add	a4,a4,a3
    21a8:	02e60563          	beq	a2,a4,21d2 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    21ac:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    21b0:	4790                	lw	a2,8(a5)
    21b2:	02061593          	slli	a1,a2,0x20
    21b6:	01c5d713          	srli	a4,a1,0x1c
    21ba:	973e                	add	a4,a4,a5
    21bc:	02e68263          	beq	a3,a4,21e0 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    21c0:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    21c2:	00002717          	auipc	a4,0x2
    21c6:	e2f73f23          	sd	a5,-450(a4) # 4000 <freep>
}
    21ca:	60a2                	ld	ra,8(sp)
    21cc:	6402                	ld	s0,0(sp)
    21ce:	0141                	addi	sp,sp,16
    21d0:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    21d2:	4618                	lw	a4,8(a2)
    21d4:	9f2d                	addw	a4,a4,a1
    21d6:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    21da:	6398                	ld	a4,0(a5)
    21dc:	6310                	ld	a2,0(a4)
    21de:	b7f9                	j	21ac <free+0x44>
    p->s.size += bp->s.size;
    21e0:	ff852703          	lw	a4,-8(a0)
    21e4:	9f31                	addw	a4,a4,a2
    21e6:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    21e8:	ff053683          	ld	a3,-16(a0)
    21ec:	bfd1                	j	21c0 <free+0x58>

00000000000021ee <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    21ee:	7139                	addi	sp,sp,-64
    21f0:	fc06                	sd	ra,56(sp)
    21f2:	f822                	sd	s0,48(sp)
    21f4:	f04a                	sd	s2,32(sp)
    21f6:	ec4e                	sd	s3,24(sp)
    21f8:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    21fa:	02051993          	slli	s3,a0,0x20
    21fe:	0209d993          	srli	s3,s3,0x20
    2202:	09bd                	addi	s3,s3,15
    2204:	0049d993          	srli	s3,s3,0x4
    2208:	2985                	addiw	s3,s3,1
    220a:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    220c:	00002517          	auipc	a0,0x2
    2210:	df453503          	ld	a0,-524(a0) # 4000 <freep>
    2214:	c905                	beqz	a0,2244 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    2216:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    2218:	4798                	lw	a4,8(a5)
    221a:	09377663          	bgeu	a4,s3,22a6 <malloc+0xb8>
    221e:	f426                	sd	s1,40(sp)
    2220:	e852                	sd	s4,16(sp)
    2222:	e456                	sd	s5,8(sp)
    2224:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    2226:	8a4e                	mv	s4,s3
    2228:	6705                	lui	a4,0x1
    222a:	00e9f363          	bgeu	s3,a4,2230 <malloc+0x42>
    222e:	6a05                	lui	s4,0x1
    2230:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    2234:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    2238:	00002497          	auipc	s1,0x2
    223c:	dc848493          	addi	s1,s1,-568 # 4000 <freep>
  if (p == SBRK_ERROR)
    2240:	5afd                	li	s5,-1
    2242:	a83d                	j	2280 <malloc+0x92>
    2244:	f426                	sd	s1,40(sp)
    2246:	e852                	sd	s4,16(sp)
    2248:	e456                	sd	s5,8(sp)
    224a:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    224c:	00002797          	auipc	a5,0x2
    2250:	fc478793          	addi	a5,a5,-60 # 4210 <base>
    2254:	00002717          	auipc	a4,0x2
    2258:	daf73623          	sd	a5,-596(a4) # 4000 <freep>
    225c:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    225e:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    2262:	b7d1                	j	2226 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    2264:	6398                	ld	a4,0(a5)
    2266:	e118                	sd	a4,0(a0)
    2268:	a899                	j	22be <malloc+0xd0>
  hp->s.size = nu;
    226a:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    226e:	0541                	addi	a0,a0,16
    2270:	ef9ff0ef          	jal	2168 <free>
  return freep;
    2274:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    2276:	c125                	beqz	a0,22d6 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    2278:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    227a:	4798                	lw	a4,8(a5)
    227c:	03277163          	bgeu	a4,s2,229e <malloc+0xb0>
    if (p == freep)
    2280:	6098                	ld	a4,0(s1)
    2282:	853e                	mv	a0,a5
    2284:	fef71ae3          	bne	a4,a5,2278 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    2288:	8552                	mv	a0,s4
    228a:	9cfff0ef          	jal	1c58 <sbrk>
  if (p == SBRK_ERROR)
    228e:	fd551ee3          	bne	a0,s5,226a <malloc+0x7c>
        return 0;
    2292:	4501                	li	a0,0
    2294:	74a2                	ld	s1,40(sp)
    2296:	6a42                	ld	s4,16(sp)
    2298:	6aa2                	ld	s5,8(sp)
    229a:	6b02                	ld	s6,0(sp)
    229c:	a03d                	j	22ca <malloc+0xdc>
    229e:	74a2                	ld	s1,40(sp)
    22a0:	6a42                	ld	s4,16(sp)
    22a2:	6aa2                	ld	s5,8(sp)
    22a4:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    22a6:	fae90fe3          	beq	s2,a4,2264 <malloc+0x76>
        p->s.size -= nunits;
    22aa:	4137073b          	subw	a4,a4,s3
    22ae:	c798                	sw	a4,8(a5)
        p += p->s.size;
    22b0:	02071693          	slli	a3,a4,0x20
    22b4:	01c6d713          	srli	a4,a3,0x1c
    22b8:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    22ba:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    22be:	00002717          	auipc	a4,0x2
    22c2:	d4a73123          	sd	a0,-702(a4) # 4000 <freep>
      return (void *)(p + 1);
    22c6:	01078513          	addi	a0,a5,16
  }
}
    22ca:	70e2                	ld	ra,56(sp)
    22cc:	7442                	ld	s0,48(sp)
    22ce:	7902                	ld	s2,32(sp)
    22d0:	69e2                	ld	s3,24(sp)
    22d2:	6121                	addi	sp,sp,64
    22d4:	8082                	ret
    22d6:	74a2                	ld	s1,40(sp)
    22d8:	6a42                	ld	s4,16(sp)
    22da:	6aa2                	ld	s5,8(sp)
    22dc:	6b02                	ld	s6,0(sp)
    22de:	b7f5                	j	22ca <malloc+0xdc>
