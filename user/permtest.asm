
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
      12:	35a50513          	addi	a0,a0,858 # 2368 <malloc+0x152>
      16:	148020ef          	jal	215e <printf>
}
      1a:	60a2                	ld	ra,8(sp)
      1c:	6402                	ld	s0,0(sp)
      1e:	0141                	addi	sp,sp,16
      20:	8082                	ret
  ASSERT(uid == 0, "initial process UID is 0 (root)");
      22:	46cd                	li	a3,19
      24:	00002617          	auipc	a2,0x2
      28:	2ec60613          	addi	a2,a2,748 # 2310 <malloc+0xfa>
      2c:	00002597          	auipc	a1,0x2
      30:	2f458593          	addi	a1,a1,756 # 2320 <malloc+0x10a>
      34:	00002517          	auipc	a0,0x2
      38:	30c50513          	addi	a0,a0,780 # 2340 <malloc+0x12a>
      3c:	122020ef          	jal	215e <printf>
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
      7a:	29a60613          	addi	a2,a2,666 # 2310 <malloc+0xfa>
      7e:	00002597          	auipc	a1,0x2
      82:	37a58593          	addi	a1,a1,890 # 23f8 <malloc+0x1e2>
      86:	00002517          	auipc	a0,0x2
      8a:	2ba50513          	addi	a0,a0,698 # 2340 <malloc+0x12a>
      8e:	0d0020ef          	jal	215e <printf>
      92:	4505                	li	a0,1
      94:	3f9010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork child for root setuid");
      98:	46ed                	li	a3,27
      9a:	00002617          	auipc	a2,0x2
      9e:	27660613          	addi	a2,a2,630 # 2310 <malloc+0xfa>
      a2:	00002597          	auipc	a1,0x2
      a6:	2fe58593          	addi	a1,a1,766 # 23a0 <malloc+0x18a>
      aa:	00002517          	auipc	a0,0x2
      ae:	29650513          	addi	a0,a0,662 # 2340 <malloc+0x12a>
      b2:	0ac020ef          	jal	215e <printf>
      b6:	4505                	li	a0,1
      b8:	3d5010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 0, "child begins as root");
      bc:	46f5                	li	a3,29
      be:	00002617          	auipc	a2,0x2
      c2:	25260613          	addi	a2,a2,594 # 2310 <malloc+0xfa>
      c6:	00002597          	auipc	a1,0x2
      ca:	2fa58593          	addi	a1,a1,762 # 23c0 <malloc+0x1aa>
      ce:	00002517          	auipc	a0,0x2
      d2:	27250513          	addi	a0,a0,626 # 2340 <malloc+0x12a>
      d6:	088020ef          	jal	215e <printf>
      da:	4505                	li	a0,1
      dc:	3b1010ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "setuid(100) succeeds for root");
      e0:	46f9                	li	a3,30
      e2:	00002617          	auipc	a2,0x2
      e6:	22e60613          	addi	a2,a2,558 # 2310 <malloc+0xfa>
      ea:	00002597          	auipc	a1,0x2
      ee:	2ee58593          	addi	a1,a1,750 # 23d8 <malloc+0x1c2>
      f2:	00002517          	auipc	a0,0x2
      f6:	24e50513          	addi	a0,a0,590 # 2340 <malloc+0x12a>
      fa:	064020ef          	jal	215e <printf>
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
     120:	31450513          	addi	a0,a0,788 # 2430 <malloc+0x21a>
     124:	03a020ef          	jal	215e <printf>
}
     128:	60e2                	ld	ra,24(sp)
     12a:	6442                	ld	s0,16(sp)
     12c:	6105                	addi	sp,sp,32
     12e:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
     130:	02400693          	li	a3,36
     134:	00002617          	auipc	a2,0x2
     138:	1dc60613          	addi	a2,a2,476 # 2310 <malloc+0xfa>
     13c:	00002597          	auipc	a1,0x2
     140:	2dc58593          	addi	a1,a1,732 # 2418 <malloc+0x202>
     144:	00002517          	auipc	a0,0x2
     148:	1fc50513          	addi	a0,a0,508 # 2340 <malloc+0x12a>
     14c:	012020ef          	jal	215e <printf>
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
     1ba:	15a60613          	addi	a2,a2,346 # 2310 <malloc+0xfa>
     1be:	00002597          	auipc	a1,0x2
     1c2:	38258593          	addi	a1,a1,898 # 2540 <malloc+0x32a>
     1c6:	00002517          	auipc	a0,0x2
     1ca:	17a50513          	addi	a0,a0,378 # 2340 <malloc+0x12a>
     1ce:	791010ef          	jal	215e <printf>
     1d2:	4505                	li	a0,1
     1d4:	2b9010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork child for unprivileged rejection");
     1d8:	02c00693          	li	a3,44
     1dc:	00002617          	auipc	a2,0x2
     1e0:	13460613          	addi	a2,a2,308 # 2310 <malloc+0xfa>
     1e4:	00002597          	auipc	a1,0x2
     1e8:	29458593          	addi	a1,a1,660 # 2478 <malloc+0x262>
     1ec:	00002517          	auipc	a0,0x2
     1f0:	15450513          	addi	a0,a0,340 # 2340 <malloc+0x12a>
     1f4:	76b010ef          	jal	215e <printf>
     1f8:	4505                	li	a0,1
     1fa:	293010ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "transition to UID 100");
     1fe:	02e00693          	li	a3,46
     202:	00002617          	auipc	a2,0x2
     206:	10e60613          	addi	a2,a2,270 # 2310 <malloc+0xfa>
     20a:	00002597          	auipc	a1,0x2
     20e:	29658593          	addi	a1,a1,662 # 24a0 <malloc+0x28a>
     212:	00002517          	auipc	a0,0x2
     216:	12e50513          	addi	a0,a0,302 # 2340 <malloc+0x12a>
     21a:	745010ef          	jal	215e <printf>
     21e:	4505                	li	a0,1
     220:	26d010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 100, "confirm UID is 100");
     224:	02f00693          	li	a3,47
     228:	00002617          	auipc	a2,0x2
     22c:	0e860613          	addi	a2,a2,232 # 2310 <malloc+0xfa>
     230:	00002597          	auipc	a1,0x2
     234:	28858593          	addi	a1,a1,648 # 24b8 <malloc+0x2a2>
     238:	00002517          	auipc	a0,0x2
     23c:	10850513          	addi	a0,a0,264 # 2340 <malloc+0x12a>
     240:	71f010ef          	jal	215e <printf>
     244:	4505                	li	a0,1
     246:	247010ef          	jal	1c8c <exit>
    ASSERT(setuid(0) == -1, "setuid(0) denied for non-root");
     24a:	03200693          	li	a3,50
     24e:	00002617          	auipc	a2,0x2
     252:	0c260613          	addi	a2,a2,194 # 2310 <malloc+0xfa>
     256:	00002597          	auipc	a1,0x2
     25a:	27a58593          	addi	a1,a1,634 # 24d0 <malloc+0x2ba>
     25e:	00002517          	auipc	a0,0x2
     262:	0e250513          	addi	a0,a0,226 # 2340 <malloc+0x12a>
     266:	6f9010ef          	jal	215e <printf>
     26a:	4505                	li	a0,1
     26c:	221010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 100, "UID remains 100 after rejected escalation");
     270:	03300693          	li	a3,51
     274:	00002617          	auipc	a2,0x2
     278:	09c60613          	addi	a2,a2,156 # 2310 <malloc+0xfa>
     27c:	00002597          	auipc	a1,0x2
     280:	27458593          	addi	a1,a1,628 # 24f0 <malloc+0x2da>
     284:	00002517          	auipc	a0,0x2
     288:	0bc50513          	addi	a0,a0,188 # 2340 <malloc+0x12a>
     28c:	6d3010ef          	jal	215e <printf>
     290:	4505                	li	a0,1
     292:	1fb010ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == -1, "setuid(200) denied for non-root");
     296:	03600693          	li	a3,54
     29a:	00002617          	auipc	a2,0x2
     29e:	07660613          	addi	a2,a2,118 # 2310 <malloc+0xfa>
     2a2:	00002597          	auipc	a1,0x2
     2a6:	27e58593          	addi	a1,a1,638 # 2520 <malloc+0x30a>
     2aa:	00002517          	auipc	a0,0x2
     2ae:	09650513          	addi	a0,a0,150 # 2340 <malloc+0x12a>
     2b2:	6ad010ef          	jal	215e <printf>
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
     2d8:	29450513          	addi	a0,a0,660 # 2568 <malloc+0x352>
     2dc:	683010ef          	jal	215e <printf>
}
     2e0:	60e2                	ld	ra,24(sp)
     2e2:	6442                	ld	s0,16(sp)
     2e4:	6105                	addi	sp,sp,32
     2e6:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
     2e8:	03d00693          	li	a3,61
     2ec:	00002617          	auipc	a2,0x2
     2f0:	02460613          	addi	a2,a2,36 # 2310 <malloc+0xfa>
     2f4:	00002597          	auipc	a1,0x2
     2f8:	12458593          	addi	a1,a1,292 # 2418 <malloc+0x202>
     2fc:	00002517          	auipc	a0,0x2
     300:	04450513          	addi	a0,a0,68 # 2340 <malloc+0x12a>
     304:	65b010ef          	jal	215e <printf>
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
     356:	fbe60613          	addi	a2,a2,-66 # 2310 <malloc+0xfa>
     35a:	00002597          	auipc	a1,0x2
     35e:	29e58593          	addi	a1,a1,670 # 25f8 <malloc+0x3e2>
     362:	00002517          	auipc	a0,0x2
     366:	fde50513          	addi	a0,a0,-34 # 2340 <malloc+0x12a>
     36a:	5f5010ef          	jal	215e <printf>
     36e:	4505                	li	a0,1
     370:	11d010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork child for self setuid");
     374:	04500693          	li	a3,69
     378:	00002617          	auipc	a2,0x2
     37c:	f9860613          	addi	a2,a2,-104 # 2310 <malloc+0xfa>
     380:	00002597          	auipc	a1,0x2
     384:	23058593          	addi	a1,a1,560 # 25b0 <malloc+0x39a>
     388:	00002517          	auipc	a0,0x2
     38c:	fb850513          	addi	a0,a0,-72 # 2340 <malloc+0x12a>
     390:	5cf010ef          	jal	215e <printf>
     394:	4505                	li	a0,1
     396:	0f7010ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "transition to UID 100");
     39a:	04700693          	li	a3,71
     39e:	00002617          	auipc	a2,0x2
     3a2:	f7260613          	addi	a2,a2,-142 # 2310 <malloc+0xfa>
     3a6:	00002597          	auipc	a1,0x2
     3aa:	0fa58593          	addi	a1,a1,250 # 24a0 <malloc+0x28a>
     3ae:	00002517          	auipc	a0,0x2
     3b2:	f9250513          	addi	a0,a0,-110 # 2340 <malloc+0x12a>
     3b6:	5a9010ef          	jal	215e <printf>
     3ba:	4505                	li	a0,1
     3bc:	0d1010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 100, "confirm UID is 100");
     3c0:	04800693          	li	a3,72
     3c4:	00002617          	auipc	a2,0x2
     3c8:	f4c60613          	addi	a2,a2,-180 # 2310 <malloc+0xfa>
     3cc:	00002597          	auipc	a1,0x2
     3d0:	0ec58593          	addi	a1,a1,236 # 24b8 <malloc+0x2a2>
     3d4:	00002517          	auipc	a0,0x2
     3d8:	f6c50513          	addi	a0,a0,-148 # 2340 <malloc+0x12a>
     3dc:	583010ef          	jal	215e <printf>
     3e0:	4505                	li	a0,1
     3e2:	0ab010ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "setuid(100) succeeds for UID 100");
     3e6:	04b00693          	li	a3,75
     3ea:	00002617          	auipc	a2,0x2
     3ee:	f2660613          	addi	a2,a2,-218 # 2310 <malloc+0xfa>
     3f2:	00002597          	auipc	a1,0x2
     3f6:	1de58593          	addi	a1,a1,478 # 25d0 <malloc+0x3ba>
     3fa:	00002517          	auipc	a0,0x2
     3fe:	f4650513          	addi	a0,a0,-186 # 2340 <malloc+0x12a>
     402:	55d010ef          	jal	215e <printf>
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
     428:	1ec50513          	addi	a0,a0,492 # 2610 <malloc+0x3fa>
     42c:	533010ef          	jal	215e <printf>
}
     430:	60e2                	ld	ra,24(sp)
     432:	6442                	ld	s0,16(sp)
     434:	6105                	addi	sp,sp,32
     436:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
     438:	05200693          	li	a3,82
     43c:	00002617          	auipc	a2,0x2
     440:	ed460613          	addi	a2,a2,-300 # 2310 <malloc+0xfa>
     444:	00002597          	auipc	a1,0x2
     448:	fd458593          	addi	a1,a1,-44 # 2418 <malloc+0x202>
     44c:	00002517          	auipc	a0,0x2
     450:	ef450513          	addi	a0,a0,-268 # 2340 <malloc+0x12a>
     454:	50b010ef          	jal	215e <printf>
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
     494:	22850513          	addi	a0,a0,552 # 26b8 <malloc+0x4a2>
     498:	4c7010ef          	jal	215e <printf>
}
     49c:	60e2                	ld	ra,24(sp)
     49e:	6442                	ld	s0,16(sp)
     4a0:	64a2                	ld	s1,8(sp)
     4a2:	6105                	addi	sp,sp,32
     4a4:	8082                	ret
  ASSERT(setuid(-1) == -1, "setuid(-1) rejected");
     4a6:	05a00693          	li	a3,90
     4aa:	00002617          	auipc	a2,0x2
     4ae:	e6660613          	addi	a2,a2,-410 # 2310 <malloc+0xfa>
     4b2:	00002597          	auipc	a1,0x2
     4b6:	1ae58593          	addi	a1,a1,430 # 2660 <malloc+0x44a>
     4ba:	00002517          	auipc	a0,0x2
     4be:	e8650513          	addi	a0,a0,-378 # 2340 <malloc+0x12a>
     4c2:	49d010ef          	jal	215e <printf>
     4c6:	4505                	li	a0,1
     4c8:	7c4010ef          	jal	1c8c <exit>
  ASSERT(setuid(-100) == -1, "setuid(-100) rejected");
     4cc:	05b00693          	li	a3,91
     4d0:	00002617          	auipc	a2,0x2
     4d4:	e4060613          	addi	a2,a2,-448 # 2310 <malloc+0xfa>
     4d8:	00002597          	auipc	a1,0x2
     4dc:	1a058593          	addi	a1,a1,416 # 2678 <malloc+0x462>
     4e0:	00002517          	auipc	a0,0x2
     4e4:	e6050513          	addi	a0,a0,-416 # 2340 <malloc+0x12a>
     4e8:	477010ef          	jal	215e <printf>
     4ec:	4505                	li	a0,1
     4ee:	79e010ef          	jal	1c8c <exit>
  ASSERT(getuid() == orig, "UID unchanged after negative arguments");
     4f2:	05c00693          	li	a3,92
     4f6:	00002617          	auipc	a2,0x2
     4fa:	e1a60613          	addi	a2,a2,-486 # 2310 <malloc+0xfa>
     4fe:	00002597          	auipc	a1,0x2
     502:	19258593          	addi	a1,a1,402 # 2690 <malloc+0x47a>
     506:	00002517          	auipc	a0,0x2
     50a:	e3a50513          	addi	a0,a0,-454 # 2340 <malloc+0x12a>
     50e:	451010ef          	jal	215e <printf>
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
     562:	db260613          	addi	a2,a2,-590 # 2310 <malloc+0xfa>
     566:	00002597          	auipc	a1,0x2
     56a:	1fa58593          	addi	a1,a1,506 # 2760 <malloc+0x54a>
     56e:	00002517          	auipc	a0,0x2
     572:	dd250513          	addi	a0,a0,-558 # 2340 <malloc+0x12a>
     576:	3e9010ef          	jal	215e <printf>
     57a:	4505                	li	a0,1
     57c:	710010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork worker");
     580:	06400693          	li	a3,100
     584:	00002617          	auipc	a2,0x2
     588:	d8c60613          	addi	a2,a2,-628 # 2310 <malloc+0xfa>
     58c:	00002597          	auipc	a1,0x2
     590:	16c58593          	addi	a1,a1,364 # 26f8 <malloc+0x4e2>
     594:	00002517          	auipc	a0,0x2
     598:	dac50513          	addi	a0,a0,-596 # 2340 <malloc+0x12a>
     59c:	3c3010ef          	jal	215e <printf>
     5a0:	4505                	li	a0,1
     5a2:	6ea010ef          	jal	1c8c <exit>
    ASSERT(setuid(105) == 0, "worker transitions to UID 105");
     5a6:	06600693          	li	a3,102
     5aa:	00002617          	auipc	a2,0x2
     5ae:	d6660613          	addi	a2,a2,-666 # 2310 <malloc+0xfa>
     5b2:	00002597          	auipc	a1,0x2
     5b6:	15658593          	addi	a1,a1,342 # 2708 <malloc+0x4f2>
     5ba:	00002517          	auipc	a0,0x2
     5be:	d8650513          	addi	a0,a0,-634 # 2340 <malloc+0x12a>
     5c2:	39d010ef          	jal	215e <printf>
     5c6:	4505                	li	a0,1
     5c8:	6c4010ef          	jal	1c8c <exit>
    ASSERT(getuid() == 105, "confirm worker UID is 105");
     5cc:	06700693          	li	a3,103
     5d0:	00002617          	auipc	a2,0x2
     5d4:	d4060613          	addi	a2,a2,-704 # 2310 <malloc+0xfa>
     5d8:	00002597          	auipc	a1,0x2
     5dc:	15058593          	addi	a1,a1,336 # 2728 <malloc+0x512>
     5e0:	00002517          	auipc	a0,0x2
     5e4:	d6050513          	addi	a0,a0,-672 # 2340 <malloc+0x12a>
     5e8:	377010ef          	jal	215e <printf>
     5ec:	4505                	li	a0,1
     5ee:	69e010ef          	jal	1c8c <exit>
    ASSERT(cpid >= 0, "worker forks grandchild");
     5f2:	06a00693          	li	a3,106
     5f6:	00002617          	auipc	a2,0x2
     5fa:	d1a60613          	addi	a2,a2,-742 # 2310 <malloc+0xfa>
     5fe:	00002597          	auipc	a1,0x2
     602:	14a58593          	addi	a1,a1,330 # 2748 <malloc+0x532>
     606:	00002517          	auipc	a0,0x2
     60a:	d3a50513          	addi	a0,a0,-710 # 2340 <malloc+0x12a>
     60e:	351010ef          	jal	215e <printf>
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
     638:	cdc60613          	addi	a2,a2,-804 # 2310 <malloc+0xfa>
     63c:	00002597          	auipc	a1,0x2
     640:	15c58593          	addi	a1,a1,348 # 2798 <malloc+0x582>
     644:	00002517          	auipc	a0,0x2
     648:	cfc50513          	addi	a0,a0,-772 # 2340 <malloc+0x12a>
     64c:	313010ef          	jal	215e <printf>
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
     672:	16250513          	addi	a0,a0,354 # 27d0 <malloc+0x5ba>
     676:	2e9010ef          	jal	215e <printf>
}
     67a:	60e2                	ld	ra,24(sp)
     67c:	6442                	ld	s0,16(sp)
     67e:	6105                	addi	sp,sp,32
     680:	8082                	ret
  ASSERT(status == 0, "worker exited cleanly");
     682:	07600693          	li	a3,118
     686:	00002617          	auipc	a2,0x2
     68a:	c8a60613          	addi	a2,a2,-886 # 2310 <malloc+0xfa>
     68e:	00002597          	auipc	a1,0x2
     692:	12a58593          	addi	a1,a1,298 # 27b8 <malloc+0x5a2>
     696:	00002517          	auipc	a0,0x2
     69a:	caa50513          	addi	a0,a0,-854 # 2340 <malloc+0x12a>
     69e:	2c1010ef          	jal	215e <printf>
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
     6b4:	16850513          	addi	a0,a0,360 # 2818 <malloc+0x602>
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
     6dc:	14050513          	addi	a0,a0,320 # 2818 <malloc+0x602>
     6e0:	5ec010ef          	jal	1ccc <open>
     6e4:	84aa                	mv	s1,a0
    ASSERT(fd >= 0, "open test_owner.txt for creation");
     6e6:	0a054363          	bltz	a0,78c <test_file_creator_ownership+0xe4>
    ASSERT(write(fd, "test_data\n", 10) == 10, "write test data");
     6ea:	4629                	li	a2,10
     6ec:	00002597          	auipc	a1,0x2
     6f0:	19458593          	addi	a1,a1,404 # 2880 <malloc+0x66a>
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
     70c:	11050513          	addi	a0,a0,272 # 2818 <malloc+0x602>
     710:	66c010ef          	jal	1d7c <chmod>
     714:	c171                	beqz	a0,7d8 <test_file_creator_ownership+0x130>
     716:	08900693          	li	a3,137
     71a:	00002617          	auipc	a2,0x2
     71e:	bf660613          	addi	a2,a2,-1034 # 2310 <malloc+0xfa>
     722:	00002597          	auipc	a1,0x2
     726:	17e58593          	addi	a1,a1,382 # 28a0 <malloc+0x68a>
     72a:	00002517          	auipc	a0,0x2
     72e:	c1650513          	addi	a0,a0,-1002 # 2340 <malloc+0x12a>
     732:	22d010ef          	jal	215e <printf>
     736:	4505                	li	a0,1
     738:	554010ef          	jal	1c8c <exit>
     73c:	ec26                	sd	s1,24(sp)
  ASSERT(pid >= 0, "fork creator");
     73e:	08000693          	li	a3,128
     742:	00002617          	auipc	a2,0x2
     746:	bce60613          	addi	a2,a2,-1074 # 2310 <malloc+0xfa>
     74a:	00002597          	auipc	a1,0x2
     74e:	0de58593          	addi	a1,a1,222 # 2828 <malloc+0x612>
     752:	00002517          	auipc	a0,0x2
     756:	bee50513          	addi	a0,a0,-1042 # 2340 <malloc+0x12a>
     75a:	205010ef          	jal	215e <printf>
     75e:	4505                	li	a0,1
     760:	52c010ef          	jal	1c8c <exit>
     764:	ec26                	sd	s1,24(sp)
    ASSERT(setuid(100) == 0, "creator transitions to UID 100");
     766:	08200693          	li	a3,130
     76a:	00002617          	auipc	a2,0x2
     76e:	ba660613          	addi	a2,a2,-1114 # 2310 <malloc+0xfa>
     772:	00002597          	auipc	a1,0x2
     776:	0c658593          	addi	a1,a1,198 # 2838 <malloc+0x622>
     77a:	00002517          	auipc	a0,0x2
     77e:	bc650513          	addi	a0,a0,-1082 # 2340 <malloc+0x12a>
     782:	1dd010ef          	jal	215e <printf>
     786:	4505                	li	a0,1
     788:	504010ef          	jal	1c8c <exit>
    ASSERT(fd >= 0, "open test_owner.txt for creation");
     78c:	08400693          	li	a3,132
     790:	00002617          	auipc	a2,0x2
     794:	b8060613          	addi	a2,a2,-1152 # 2310 <malloc+0xfa>
     798:	00002597          	auipc	a1,0x2
     79c:	0c058593          	addi	a1,a1,192 # 2858 <malloc+0x642>
     7a0:	00002517          	auipc	a0,0x2
     7a4:	ba050513          	addi	a0,a0,-1120 # 2340 <malloc+0x12a>
     7a8:	1b7010ef          	jal	215e <printf>
     7ac:	4505                	li	a0,1
     7ae:	4de010ef          	jal	1c8c <exit>
    ASSERT(write(fd, "test_data\n", 10) == 10, "write test data");
     7b2:	08500693          	li	a3,133
     7b6:	00002617          	auipc	a2,0x2
     7ba:	b5a60613          	addi	a2,a2,-1190 # 2310 <malloc+0xfa>
     7be:	00002597          	auipc	a1,0x2
     7c2:	0d258593          	addi	a1,a1,210 # 2890 <malloc+0x67a>
     7c6:	00002517          	auipc	a0,0x2
     7ca:	b7a50513          	addi	a0,a0,-1158 # 2340 <malloc+0x12a>
     7ce:	191010ef          	jal	215e <printf>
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
     7f2:	0f250513          	addi	a0,a0,242 # 28e0 <malloc+0x6ca>
     7f6:	169010ef          	jal	215e <printf>
}
     7fa:	70a2                	ld	ra,40(sp)
     7fc:	7402                	ld	s0,32(sp)
     7fe:	6145                	addi	sp,sp,48
     800:	8082                	ret
     802:	ec26                	sd	s1,24(sp)
  ASSERT(status == 0, "creator exited cleanly");
     804:	08e00693          	li	a3,142
     808:	00002617          	auipc	a2,0x2
     80c:	b0860613          	addi	a2,a2,-1272 # 2310 <malloc+0xfa>
     810:	00002597          	auipc	a1,0x2
     814:	0b858593          	addi	a1,a1,184 # 28c8 <malloc+0x6b2>
     818:	00002517          	auipc	a0,0x2
     81c:	b2850513          	addi	a0,a0,-1240 # 2340 <malloc+0x12a>
     820:	13f010ef          	jal	215e <printf>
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
     850:	fcc50513          	addi	a0,a0,-52 # 2818 <malloc+0x602>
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
     87e:	f9e50513          	addi	a0,a0,-98 # 2818 <malloc+0x602>
     882:	44a010ef          	jal	1ccc <open>
     886:	84aa                	mv	s1,a0
    ASSERT(fd_w >= 0, "owner can open 0600 file O_WRONLY");
     888:	0c054d63          	bltz	a0,962 <test_owner_rw_access+0x138>
    ASSERT(write(fd_w, "more\n", 5) == 5, "owner can write 0600 file");
     88c:	4615                	li	a2,5
     88e:	00002597          	auipc	a1,0x2
     892:	13a58593          	addi	a1,a1,314 # 29c8 <malloc+0x7b2>
     896:	416010ef          	jal	1cac <write>
     89a:	4795                	li	a5,5
     89c:	0ef50663          	beq	a0,a5,988 <test_owner_rw_access+0x15e>
     8a0:	0a400693          	li	a3,164
     8a4:	00002617          	auipc	a2,0x2
     8a8:	a6c60613          	addi	a2,a2,-1428 # 2310 <malloc+0xfa>
     8ac:	00002597          	auipc	a1,0x2
     8b0:	12458593          	addi	a1,a1,292 # 29d0 <malloc+0x7ba>
     8b4:	00002517          	auipc	a0,0x2
     8b8:	a8c50513          	addi	a0,a0,-1396 # 2340 <malloc+0x12a>
     8bc:	0a3010ef          	jal	215e <printf>
     8c0:	4505                	li	a0,1
     8c2:	3ca010ef          	jal	1c8c <exit>
     8c6:	ec26                	sd	s1,24(sp)
  ASSERT(pid >= 0, "fork owner worker");
     8c8:	09600693          	li	a3,150
     8cc:	00002617          	auipc	a2,0x2
     8d0:	a4460613          	addi	a2,a2,-1468 # 2310 <malloc+0xfa>
     8d4:	00002597          	auipc	a1,0x2
     8d8:	05458593          	addi	a1,a1,84 # 2928 <malloc+0x712>
     8dc:	00002517          	auipc	a0,0x2
     8e0:	a6450513          	addi	a0,a0,-1436 # 2340 <malloc+0x12a>
     8e4:	07b010ef          	jal	215e <printf>
     8e8:	4505                	li	a0,1
     8ea:	3a2010ef          	jal	1c8c <exit>
     8ee:	ec26                	sd	s1,24(sp)
    ASSERT(setuid(100) == 0, "assume owner UID 100");
     8f0:	09800693          	li	a3,152
     8f4:	00002617          	auipc	a2,0x2
     8f8:	a1c60613          	addi	a2,a2,-1508 # 2310 <malloc+0xfa>
     8fc:	00002597          	auipc	a1,0x2
     900:	04458593          	addi	a1,a1,68 # 2940 <malloc+0x72a>
     904:	00002517          	auipc	a0,0x2
     908:	a3c50513          	addi	a0,a0,-1476 # 2340 <malloc+0x12a>
     90c:	053010ef          	jal	215e <printf>
     910:	4505                	li	a0,1
     912:	37a010ef          	jal	1c8c <exit>
    ASSERT(fd_r >= 0, "owner can open 0600 file O_RDONLY");
     916:	09c00693          	li	a3,156
     91a:	00002617          	auipc	a2,0x2
     91e:	9f660613          	addi	a2,a2,-1546 # 2310 <malloc+0xfa>
     922:	00002597          	auipc	a1,0x2
     926:	03658593          	addi	a1,a1,54 # 2958 <malloc+0x742>
     92a:	00002517          	auipc	a0,0x2
     92e:	a1650513          	addi	a0,a0,-1514 # 2340 <malloc+0x12a>
     932:	02d010ef          	jal	215e <printf>
     936:	4505                	li	a0,1
     938:	354010ef          	jal	1c8c <exit>
    ASSERT(n > 0, "owner can read 0600 file");
     93c:	09e00693          	li	a3,158
     940:	00002617          	auipc	a2,0x2
     944:	9d060613          	addi	a2,a2,-1584 # 2310 <malloc+0xfa>
     948:	00002597          	auipc	a1,0x2
     94c:	03858593          	addi	a1,a1,56 # 2980 <malloc+0x76a>
     950:	00002517          	auipc	a0,0x2
     954:	9f050513          	addi	a0,a0,-1552 # 2340 <malloc+0x12a>
     958:	007010ef          	jal	215e <printf>
     95c:	4505                	li	a0,1
     95e:	32e010ef          	jal	1c8c <exit>
    ASSERT(fd_w >= 0, "owner can open 0600 file O_WRONLY");
     962:	0a300693          	li	a3,163
     966:	00002617          	auipc	a2,0x2
     96a:	9aa60613          	addi	a2,a2,-1622 # 2310 <malloc+0xfa>
     96e:	00002597          	auipc	a1,0x2
     972:	03258593          	addi	a1,a1,50 # 29a0 <malloc+0x78a>
     976:	00002517          	auipc	a0,0x2
     97a:	9ca50513          	addi	a0,a0,-1590 # 2340 <malloc+0x12a>
     97e:	7e0010ef          	jal	215e <printf>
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
     9aa:	06a50513          	addi	a0,a0,106 # 2a10 <malloc+0x7fa>
     9ae:	7b0010ef          	jal	215e <printf>
}
     9b2:	70a2                	ld	ra,40(sp)
     9b4:	7402                	ld	s0,32(sp)
     9b6:	6145                	addi	sp,sp,48
     9b8:	8082                	ret
     9ba:	ec26                	sd	s1,24(sp)
  ASSERT(status == 0, "owner worker exited cleanly");
     9bc:	0ab00693          	li	a3,171
     9c0:	00002617          	auipc	a2,0x2
     9c4:	95060613          	addi	a2,a2,-1712 # 2310 <malloc+0xfa>
     9c8:	00002597          	auipc	a1,0x2
     9cc:	02858593          	addi	a1,a1,40 # 29f0 <malloc+0x7da>
     9d0:	00002517          	auipc	a0,0x2
     9d4:	97050513          	addi	a0,a0,-1680 # 2340 <malloc+0x12a>
     9d8:	786010ef          	jal	215e <printf>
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
     a06:	e1650513          	addi	a0,a0,-490 # 2818 <malloc+0x602>
     a0a:	2c2010ef          	jal	1ccc <open>
    ASSERT(fd_r == -1, "non-owner denied O_RDONLY on 0600 file");
     a0e:	57fd                	li	a5,-1
     a10:	08f51f63          	bne	a0,a5,aae <test_non_owner_rejection+0xcc>

    int fd_w = open("test_owner.txt", O_WRONLY);
     a14:	4585                	li	a1,1
     a16:	00002517          	auipc	a0,0x2
     a1a:	e0250513          	addi	a0,a0,-510 # 2818 <malloc+0x602>
     a1e:	2ae010ef          	jal	1ccc <open>
    ASSERT(fd_w == -1, "non-owner denied O_WRONLY on 0600 file");
     a22:	57fd                	li	a5,-1
     a24:	0af51863          	bne	a0,a5,ad4 <test_non_owner_rejection+0xf2>

    int fd_rw = open("test_owner.txt", O_RDWR);
     a28:	4589                	li	a1,2
     a2a:	00002517          	auipc	a0,0x2
     a2e:	dee50513          	addi	a0,a0,-530 # 2818 <malloc+0x602>
     a32:	29a010ef          	jal	1ccc <open>
    ASSERT(fd_rw == -1, "non-owner denied O_RDWR on 0600 file");
     a36:	57fd                	li	a5,-1
     a38:	0cf50163          	beq	a0,a5,afa <test_non_owner_rejection+0x118>
     a3c:	0be00693          	li	a3,190
     a40:	00002617          	auipc	a2,0x2
     a44:	8d060613          	addi	a2,a2,-1840 # 2310 <malloc+0xfa>
     a48:	00002597          	auipc	a1,0x2
     a4c:	09858593          	addi	a1,a1,152 # 2ae0 <malloc+0x8ca>
     a50:	00002517          	auipc	a0,0x2
     a54:	8f050513          	addi	a0,a0,-1808 # 2340 <malloc+0x12a>
     a58:	706010ef          	jal	215e <printf>
     a5c:	4505                	li	a0,1
     a5e:	22e010ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork non-owner worker");
     a62:	0b300693          	li	a3,179
     a66:	00002617          	auipc	a2,0x2
     a6a:	8aa60613          	addi	a2,a2,-1878 # 2310 <malloc+0xfa>
     a6e:	00002597          	auipc	a1,0x2
     a72:	fea58593          	addi	a1,a1,-22 # 2a58 <malloc+0x842>
     a76:	00002517          	auipc	a0,0x2
     a7a:	8ca50513          	addi	a0,a0,-1846 # 2340 <malloc+0x12a>
     a7e:	6e0010ef          	jal	215e <printf>
     a82:	4505                	li	a0,1
     a84:	208010ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     a88:	0b500693          	li	a3,181
     a8c:	00002617          	auipc	a2,0x2
     a90:	88460613          	addi	a2,a2,-1916 # 2310 <malloc+0xfa>
     a94:	00002597          	auipc	a1,0x2
     a98:	fdc58593          	addi	a1,a1,-36 # 2a70 <malloc+0x85a>
     a9c:	00002517          	auipc	a0,0x2
     aa0:	8a450513          	addi	a0,a0,-1884 # 2340 <malloc+0x12a>
     aa4:	6ba010ef          	jal	215e <printf>
     aa8:	4505                	li	a0,1
     aaa:	1e2010ef          	jal	1c8c <exit>
    ASSERT(fd_r == -1, "non-owner denied O_RDONLY on 0600 file");
     aae:	0b800693          	li	a3,184
     ab2:	00002617          	auipc	a2,0x2
     ab6:	85e60613          	addi	a2,a2,-1954 # 2310 <malloc+0xfa>
     aba:	00002597          	auipc	a1,0x2
     abe:	fd658593          	addi	a1,a1,-42 # 2a90 <malloc+0x87a>
     ac2:	00002517          	auipc	a0,0x2
     ac6:	87e50513          	addi	a0,a0,-1922 # 2340 <malloc+0x12a>
     aca:	694010ef          	jal	215e <printf>
     ace:	4505                	li	a0,1
     ad0:	1bc010ef          	jal	1c8c <exit>
    ASSERT(fd_w == -1, "non-owner denied O_WRONLY on 0600 file");
     ad4:	0bb00693          	li	a3,187
     ad8:	00002617          	auipc	a2,0x2
     adc:	83860613          	addi	a2,a2,-1992 # 2310 <malloc+0xfa>
     ae0:	00002597          	auipc	a1,0x2
     ae4:	fd858593          	addi	a1,a1,-40 # 2ab8 <malloc+0x8a2>
     ae8:	00002517          	auipc	a0,0x2
     aec:	85850513          	addi	a0,a0,-1960 # 2340 <malloc+0x12a>
     af0:	66e010ef          	jal	215e <printf>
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
     b16:	01650513          	addi	a0,a0,22 # 2b28 <malloc+0x912>
     b1a:	644010ef          	jal	215e <printf>
}
     b1e:	60e2                	ld	ra,24(sp)
     b20:	6442                	ld	s0,16(sp)
     b22:	6105                	addi	sp,sp,32
     b24:	8082                	ret
  ASSERT(status == 0, "non-owner worker exited cleanly");
     b26:	0c400693          	li	a3,196
     b2a:	00001617          	auipc	a2,0x1
     b2e:	7e660613          	addi	a2,a2,2022 # 2310 <malloc+0xfa>
     b32:	00002597          	auipc	a1,0x2
     b36:	fd658593          	addi	a1,a1,-42 # 2b08 <malloc+0x8f2>
     b3a:	00002517          	auipc	a0,0x2
     b3e:	80650513          	addi	a0,a0,-2042 # 2340 <malloc+0x12a>
     b42:	61c010ef          	jal	215e <printf>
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
     b5a:	01a50513          	addi	a0,a0,26 # 2b70 <malloc+0x95a>
     b5e:	17e010ef          	jal	1cdc <unlink>
  int fd = open("f_pub_0644.txt", O_CREATE | O_RDWR);
     b62:	20200593          	li	a1,514
     b66:	00002517          	auipc	a0,0x2
     b6a:	00a50513          	addi	a0,a0,10 # 2b70 <malloc+0x95a>
     b6e:	15e010ef          	jal	1ccc <open>
  ASSERT(fd >= 0, "create f_pub_0644.txt");
     b72:	0c054563          	bltz	a0,c3c <test_world_read_only_access+0xf0>
     b76:	84aa                	mv	s1,a0
  ASSERT(write(fd, "public_info\n", 12) == 12, "write public info");
     b78:	4631                	li	a2,12
     b7a:	00002597          	auipc	a1,0x2
     b7e:	01e58593          	addi	a1,a1,30 # 2b98 <malloc+0x982>
     b82:	12a010ef          	jal	1cac <write>
     b86:	47b1                	li	a5,12
     b88:	0cf51d63          	bne	a0,a5,c62 <test_world_read_only_access+0x116>
  close(fd);
     b8c:	8526                	mv	a0,s1
     b8e:	126010ef          	jal	1cb4 <close>

  ASSERT(chmod("f_pub_0644.txt", 0644) == 0, "chmod to 0644");
     b92:	1a400593          	li	a1,420
     b96:	00002517          	auipc	a0,0x2
     b9a:	fda50513          	addi	a0,a0,-38 # 2b70 <malloc+0x95a>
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
     bc4:	fb050513          	addi	a0,a0,-80 # 2b70 <malloc+0x95a>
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
     bf4:	f8050513          	addi	a0,a0,-128 # 2b70 <malloc+0x95a>
     bf8:	0d4010ef          	jal	1ccc <open>
    ASSERT(wfd == -1, "non-owner denied O_WRONLY on 0644 file");
     bfc:	57fd                	li	a5,-1
     bfe:	14f51463          	bne	a0,a5,d46 <test_world_read_only_access+0x1fa>

    int rwfd = open("f_pub_0644.txt", O_RDWR);
     c02:	4589                	li	a1,2
     c04:	00002517          	auipc	a0,0x2
     c08:	f6c50513          	addi	a0,a0,-148 # 2b70 <malloc+0x95a>
     c0c:	0c0010ef          	jal	1ccc <open>
    ASSERT(rwfd == -1, "non-owner denied O_RDWR on 0644 file");
     c10:	57fd                	li	a5,-1
     c12:	14f50d63          	beq	a0,a5,d6c <test_world_read_only_access+0x220>
     c16:	0e400693          	li	a3,228
     c1a:	00001617          	auipc	a2,0x1
     c1e:	6f660613          	addi	a2,a2,1782 # 2310 <malloc+0xfa>
     c22:	00002597          	auipc	a1,0x2
     c26:	03658593          	addi	a1,a1,54 # 2c58 <malloc+0xa42>
     c2a:	00001517          	auipc	a0,0x1
     c2e:	71650513          	addi	a0,a0,1814 # 2340 <malloc+0x12a>
     c32:	52c010ef          	jal	215e <printf>
     c36:	4505                	li	a0,1
     c38:	054010ef          	jal	1c8c <exit>
  ASSERT(fd >= 0, "create f_pub_0644.txt");
     c3c:	0cd00693          	li	a3,205
     c40:	00001617          	auipc	a2,0x1
     c44:	6d060613          	addi	a2,a2,1744 # 2310 <malloc+0xfa>
     c48:	00002597          	auipc	a1,0x2
     c4c:	f3858593          	addi	a1,a1,-200 # 2b80 <malloc+0x96a>
     c50:	00001517          	auipc	a0,0x1
     c54:	6f050513          	addi	a0,a0,1776 # 2340 <malloc+0x12a>
     c58:	506010ef          	jal	215e <printf>
     c5c:	4505                	li	a0,1
     c5e:	02e010ef          	jal	1c8c <exit>
  ASSERT(write(fd, "public_info\n", 12) == 12, "write public info");
     c62:	0ce00693          	li	a3,206
     c66:	00001617          	auipc	a2,0x1
     c6a:	6aa60613          	addi	a2,a2,1706 # 2310 <malloc+0xfa>
     c6e:	00002597          	auipc	a1,0x2
     c72:	f3a58593          	addi	a1,a1,-198 # 2ba8 <malloc+0x992>
     c76:	00001517          	auipc	a0,0x1
     c7a:	6ca50513          	addi	a0,a0,1738 # 2340 <malloc+0x12a>
     c7e:	4e0010ef          	jal	215e <printf>
     c82:	4505                	li	a0,1
     c84:	008010ef          	jal	1c8c <exit>
  ASSERT(chmod("f_pub_0644.txt", 0644) == 0, "chmod to 0644");
     c88:	0d100693          	li	a3,209
     c8c:	00001617          	auipc	a2,0x1
     c90:	68460613          	addi	a2,a2,1668 # 2310 <malloc+0xfa>
     c94:	00002597          	auipc	a1,0x2
     c98:	f2c58593          	addi	a1,a1,-212 # 2bc0 <malloc+0x9aa>
     c9c:	00001517          	auipc	a0,0x1
     ca0:	6a450513          	addi	a0,a0,1700 # 2340 <malloc+0x12a>
     ca4:	4ba010ef          	jal	215e <printf>
     ca8:	4505                	li	a0,1
     caa:	7e3000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork world worker");
     cae:	0d400693          	li	a3,212
     cb2:	00001617          	auipc	a2,0x1
     cb6:	65e60613          	addi	a2,a2,1630 # 2310 <malloc+0xfa>
     cba:	00002597          	auipc	a1,0x2
     cbe:	f1658593          	addi	a1,a1,-234 # 2bd0 <malloc+0x9ba>
     cc2:	00001517          	auipc	a0,0x1
     cc6:	67e50513          	addi	a0,a0,1662 # 2340 <malloc+0x12a>
     cca:	494010ef          	jal	215e <printf>
     cce:	4505                	li	a0,1
     cd0:	7bd000ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     cd4:	0d600693          	li	a3,214
     cd8:	00001617          	auipc	a2,0x1
     cdc:	63860613          	addi	a2,a2,1592 # 2310 <malloc+0xfa>
     ce0:	00002597          	auipc	a1,0x2
     ce4:	d9058593          	addi	a1,a1,-624 # 2a70 <malloc+0x85a>
     ce8:	00001517          	auipc	a0,0x1
     cec:	65850513          	addi	a0,a0,1624 # 2340 <malloc+0x12a>
     cf0:	46e010ef          	jal	215e <printf>
     cf4:	4505                	li	a0,1
     cf6:	797000ef          	jal	1c8c <exit>
    ASSERT(rfd >= 0, "non-owner granted O_RDONLY on 0644 file");
     cfa:	0da00693          	li	a3,218
     cfe:	00001617          	auipc	a2,0x1
     d02:	61260613          	addi	a2,a2,1554 # 2310 <malloc+0xfa>
     d06:	00002597          	auipc	a1,0x2
     d0a:	ee258593          	addi	a1,a1,-286 # 2be8 <malloc+0x9d2>
     d0e:	00001517          	auipc	a0,0x1
     d12:	63250513          	addi	a0,a0,1586 # 2340 <malloc+0x12a>
     d16:	448010ef          	jal	215e <printf>
     d1a:	4505                	li	a0,1
     d1c:	771000ef          	jal	1c8c <exit>
    ASSERT(n == 12, "read 12 bytes from 0644 file");
     d20:	0dc00693          	li	a3,220
     d24:	00001617          	auipc	a2,0x1
     d28:	5ec60613          	addi	a2,a2,1516 # 2310 <malloc+0xfa>
     d2c:	00002597          	auipc	a1,0x2
     d30:	ee458593          	addi	a1,a1,-284 # 2c10 <malloc+0x9fa>
     d34:	00001517          	auipc	a0,0x1
     d38:	60c50513          	addi	a0,a0,1548 # 2340 <malloc+0x12a>
     d3c:	422010ef          	jal	215e <printf>
     d40:	4505                	li	a0,1
     d42:	74b000ef          	jal	1c8c <exit>
    ASSERT(wfd == -1, "non-owner denied O_WRONLY on 0644 file");
     d46:	0e100693          	li	a3,225
     d4a:	00001617          	auipc	a2,0x1
     d4e:	5c660613          	addi	a2,a2,1478 # 2310 <malloc+0xfa>
     d52:	00002597          	auipc	a1,0x2
     d56:	ede58593          	addi	a1,a1,-290 # 2c30 <malloc+0xa1a>
     d5a:	00001517          	auipc	a0,0x1
     d5e:	5e650513          	addi	a0,a0,1510 # 2340 <malloc+0x12a>
     d62:	3fc010ef          	jal	215e <printf>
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
     d88:	dec50513          	addi	a0,a0,-532 # 2b70 <malloc+0x95a>
     d8c:	751000ef          	jal	1cdc <unlink>
  printf("[TC-010] PASS: Non-owner read permitted on 0644 file, write denied.\n");
     d90:	00002517          	auipc	a0,0x2
     d94:	f1050513          	addi	a0,a0,-240 # 2ca0 <malloc+0xa8a>
     d98:	3c6010ef          	jal	215e <printf>
}
     d9c:	70a2                	ld	ra,40(sp)
     d9e:	7402                	ld	s0,32(sp)
     da0:	64e2                	ld	s1,24(sp)
     da2:	6145                	addi	sp,sp,48
     da4:	8082                	ret
  ASSERT(status == 0, "world worker exited cleanly");
     da6:	0ea00693          	li	a3,234
     daa:	00001617          	auipc	a2,0x1
     dae:	56660613          	addi	a2,a2,1382 # 2310 <malloc+0xfa>
     db2:	00002597          	auipc	a1,0x2
     db6:	ece58593          	addi	a1,a1,-306 # 2c80 <malloc+0xa6a>
     dba:	00001517          	auipc	a0,0x1
     dbe:	58650513          	addi	a0,a0,1414 # 2340 <malloc+0x12a>
     dc2:	39c010ef          	jal	215e <printf>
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
     df0:	a2c50513          	addi	a0,a0,-1492 # 2818 <malloc+0x602>
     df4:	789000ef          	jal	1d7c <chmod>
     df8:	c935                	beqz	a0,e6c <test_owner_chmod+0xa0>
     dfa:	0f800693          	li	a3,248
     dfe:	00001617          	auipc	a2,0x1
     e02:	51260613          	addi	a2,a2,1298 # 2310 <malloc+0xfa>
     e06:	00002597          	auipc	a1,0x2
     e0a:	efa58593          	addi	a1,a1,-262 # 2d00 <malloc+0xaea>
     e0e:	00001517          	auipc	a0,0x1
     e12:	53250513          	addi	a0,a0,1330 # 2340 <malloc+0x12a>
     e16:	348010ef          	jal	215e <printf>
     e1a:	4505                	li	a0,1
     e1c:	671000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork owner chmod worker");
     e20:	0f300693          	li	a3,243
     e24:	00001617          	auipc	a2,0x1
     e28:	4ec60613          	addi	a2,a2,1260 # 2310 <malloc+0xfa>
     e2c:	00002597          	auipc	a1,0x2
     e30:	ebc58593          	addi	a1,a1,-324 # 2ce8 <malloc+0xad2>
     e34:	00001517          	auipc	a0,0x1
     e38:	50c50513          	addi	a0,a0,1292 # 2340 <malloc+0x12a>
     e3c:	322010ef          	jal	215e <printf>
     e40:	4505                	li	a0,1
     e42:	64b000ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "assume owner UID 100");
     e46:	0f500693          	li	a3,245
     e4a:	00001617          	auipc	a2,0x1
     e4e:	4c660613          	addi	a2,a2,1222 # 2310 <malloc+0xfa>
     e52:	00002597          	auipc	a1,0x2
     e56:	aee58593          	addi	a1,a1,-1298 # 2940 <malloc+0x72a>
     e5a:	00001517          	auipc	a0,0x1
     e5e:	4e650513          	addi	a0,a0,1254 # 2340 <malloc+0x12a>
     e62:	2fc010ef          	jal	215e <printf>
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
     e9c:	98050513          	addi	a0,a0,-1664 # 2818 <malloc+0x602>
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
     eba:	45a60613          	addi	a2,a2,1114 # 2310 <malloc+0xfa>
     ebe:	00002597          	auipc	a1,0x2
     ec2:	e6258593          	addi	a1,a1,-414 # 2d20 <malloc+0xb0a>
     ec6:	00001517          	auipc	a0,0x1
     eca:	47a50513          	addi	a0,a0,1146 # 2340 <malloc+0x12a>
     ece:	290010ef          	jal	215e <printf>
     ed2:	4505                	li	a0,1
     ed4:	5b9000ef          	jal	1c8c <exit>
  ASSERT(pid2 >= 0, "fork non-owner write test");
     ed8:	10100693          	li	a3,257
     edc:	00001617          	auipc	a2,0x1
     ee0:	43460613          	addi	a2,a2,1076 # 2310 <malloc+0xfa>
     ee4:	00002597          	auipc	a1,0x2
     ee8:	e5c58593          	addi	a1,a1,-420 # 2d40 <malloc+0xb2a>
     eec:	00001517          	auipc	a0,0x1
     ef0:	45450513          	addi	a0,a0,1108 # 2340 <malloc+0x12a>
     ef4:	26a010ef          	jal	215e <printf>
     ef8:	4505                	li	a0,1
     efa:	593000ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
     efe:	10300693          	li	a3,259
     f02:	00001617          	auipc	a2,0x1
     f06:	40e60613          	addi	a2,a2,1038 # 2310 <malloc+0xfa>
     f0a:	00002597          	auipc	a1,0x2
     f0e:	b6658593          	addi	a1,a1,-1178 # 2a70 <malloc+0x85a>
     f12:	00001517          	auipc	a0,0x1
     f16:	42e50513          	addi	a0,a0,1070 # 2340 <malloc+0x12a>
     f1a:	244010ef          	jal	215e <printf>
     f1e:	4505                	li	a0,1
     f20:	56d000ef          	jal	1c8c <exit>
    ASSERT(fd >= 0, "non-owner granted write after chmod 0666");
     f24:	10500693          	li	a3,261
     f28:	00001617          	auipc	a2,0x1
     f2c:	3e860613          	addi	a2,a2,1000 # 2310 <malloc+0xfa>
     f30:	00002597          	auipc	a1,0x2
     f34:	e3058593          	addi	a1,a1,-464 # 2d60 <malloc+0xb4a>
     f38:	00001517          	auipc	a0,0x1
     f3c:	40850513          	addi	a0,a0,1032 # 2340 <malloc+0x12a>
     f40:	21e010ef          	jal	215e <printf>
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
     f5c:	e5850513          	addi	a0,a0,-424 # 2db0 <malloc+0xb9a>
     f60:	1fe010ef          	jal	215e <printf>
}
     f64:	60e2                	ld	ra,24(sp)
     f66:	6442                	ld	s0,16(sp)
     f68:	6105                	addi	sp,sp,32
     f6a:	8082                	ret
  ASSERT(status == 0, "non-owner write test passed");
     f6c:	10a00693          	li	a3,266
     f70:	00001617          	auipc	a2,0x1
     f74:	3a060613          	addi	a2,a2,928 # 2310 <malloc+0xfa>
     f78:	00002597          	auipc	a1,0x2
     f7c:	e1858593          	addi	a1,a1,-488 # 2d90 <malloc+0xb7a>
     f80:	00001517          	auipc	a0,0x1
     f84:	3c050513          	addi	a0,a0,960 # 2340 <malloc+0x12a>
     f88:	1d6010ef          	jal	215e <printf>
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
     fb6:	86650513          	addi	a0,a0,-1946 # 2818 <malloc+0x602>
     fba:	5c3000ef          	jal	1d7c <chmod>
     fbe:	57fd                	li	a5,-1
     fc0:	06f50b63          	beq	a0,a5,1036 <test_non_owner_chmod_rejection+0xa4>
     fc4:	11700693          	li	a3,279
     fc8:	00001617          	auipc	a2,0x1
     fcc:	34860613          	addi	a2,a2,840 # 2310 <malloc+0xfa>
     fd0:	00002597          	auipc	a1,0x2
     fd4:	e5058593          	addi	a1,a1,-432 # 2e20 <malloc+0xc0a>
     fd8:	00001517          	auipc	a0,0x1
     fdc:	36850513          	addi	a0,a0,872 # 2340 <malloc+0x12a>
     fe0:	17e010ef          	jal	215e <printf>
     fe4:	4505                	li	a0,1
     fe6:	4a7000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork non-owner chmod worker");
     fea:	11200693          	li	a3,274
     fee:	00001617          	auipc	a2,0x1
     ff2:	32260613          	addi	a2,a2,802 # 2310 <malloc+0xfa>
     ff6:	00002597          	auipc	a1,0x2
     ffa:	e0a58593          	addi	a1,a1,-502 # 2e00 <malloc+0xbea>
     ffe:	00001517          	auipc	a0,0x1
    1002:	34250513          	addi	a0,a0,834 # 2340 <malloc+0x12a>
    1006:	158010ef          	jal	215e <printf>
    100a:	4505                	li	a0,1
    100c:	481000ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "assume non-owner UID 200");
    1010:	11400693          	li	a3,276
    1014:	00001617          	auipc	a2,0x1
    1018:	2fc60613          	addi	a2,a2,764 # 2310 <malloc+0xfa>
    101c:	00002597          	auipc	a1,0x2
    1020:	a5458593          	addi	a1,a1,-1452 # 2a70 <malloc+0x85a>
    1024:	00001517          	auipc	a0,0x1
    1028:	31c50513          	addi	a0,a0,796 # 2340 <malloc+0x12a>
    102c:	132010ef          	jal	215e <printf>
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
    1052:	e2250513          	addi	a0,a0,-478 # 2e70 <malloc+0xc5a>
    1056:	108010ef          	jal	215e <printf>
}
    105a:	60e2                	ld	ra,24(sp)
    105c:	6442                	ld	s0,16(sp)
    105e:	6105                	addi	sp,sp,32
    1060:	8082                	ret
  ASSERT(status == 0, "non-owner chmod worker exited cleanly");
    1062:	11c00693          	li	a3,284
    1066:	00001617          	auipc	a2,0x1
    106a:	2aa60613          	addi	a2,a2,682 # 2310 <malloc+0xfa>
    106e:	00002597          	auipc	a1,0x2
    1072:	dda58593          	addi	a1,a1,-550 # 2e48 <malloc+0xc32>
    1076:	00001517          	auipc	a0,0x1
    107a:	2ca50513          	addi	a0,a0,714 # 2340 <malloc+0x12a>
    107e:	0e0010ef          	jal	215e <printf>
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
    109e:	77e50513          	addi	a0,a0,1918 # 2818 <malloc+0x602>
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
    10c4:	75850513          	addi	a0,a0,1880 # 2818 <malloc+0x602>
    10c8:	405000ef          	jal	1ccc <open>
    10cc:	57fd                	li	a5,-1
    10ce:	0cf50163          	beq	a0,a5,1190 <test_root_chmod_override+0x108>
    10d2:	12c00693          	li	a3,300
    10d6:	00001617          	auipc	a2,0x1
    10da:	23a60613          	addi	a2,a2,570 # 2310 <malloc+0xfa>
    10de:	00002597          	auipc	a1,0x2
    10e2:	e4258593          	addi	a1,a1,-446 # 2f20 <malloc+0xd0a>
    10e6:	00001517          	auipc	a0,0x1
    10ea:	25a50513          	addi	a0,a0,602 # 2340 <malloc+0x12a>
    10ee:	070010ef          	jal	215e <printf>
    10f2:	4505                	li	a0,1
    10f4:	399000ef          	jal	1c8c <exit>
  ASSERT(getuid() == 0, "calling process is root");
    10f8:	12300693          	li	a3,291
    10fc:	00001617          	auipc	a2,0x1
    1100:	21460613          	addi	a2,a2,532 # 2310 <malloc+0xfa>
    1104:	00002597          	auipc	a1,0x2
    1108:	dbc58593          	addi	a1,a1,-580 # 2ec0 <malloc+0xcaa>
    110c:	00001517          	auipc	a0,0x1
    1110:	23450513          	addi	a0,a0,564 # 2340 <malloc+0x12a>
    1114:	04a010ef          	jal	215e <printf>
    1118:	4505                	li	a0,1
    111a:	373000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_owner.txt", 0600) == 0, "root overrides chmod on user 100 file");
    111e:	12500693          	li	a3,293
    1122:	00001617          	auipc	a2,0x1
    1126:	1ee60613          	addi	a2,a2,494 # 2310 <malloc+0xfa>
    112a:	00002597          	auipc	a1,0x2
    112e:	dae58593          	addi	a1,a1,-594 # 2ed8 <malloc+0xcc2>
    1132:	00001517          	auipc	a0,0x1
    1136:	20e50513          	addi	a0,a0,526 # 2340 <malloc+0x12a>
    113a:	024010ef          	jal	215e <printf>
    113e:	4505                	li	a0,1
    1140:	34d000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork verify worker");
    1144:	12900693          	li	a3,297
    1148:	00001617          	auipc	a2,0x1
    114c:	1c860613          	addi	a2,a2,456 # 2310 <malloc+0xfa>
    1150:	00002597          	auipc	a1,0x2
    1154:	db058593          	addi	a1,a1,-592 # 2f00 <malloc+0xcea>
    1158:	00001517          	auipc	a0,0x1
    115c:	1e850513          	addi	a0,a0,488 # 2340 <malloc+0x12a>
    1160:	7ff000ef          	jal	215e <printf>
    1164:	4505                	li	a0,1
    1166:	327000ef          	jal	1c8c <exit>
    ASSERT(setuid(200) == 0, "UID 200");
    116a:	12b00693          	li	a3,299
    116e:	00001617          	auipc	a2,0x1
    1172:	1a260613          	addi	a2,a2,418 # 2310 <malloc+0xfa>
    1176:	00002597          	auipc	a1,0x2
    117a:	da258593          	addi	a1,a1,-606 # 2f18 <malloc+0xd02>
    117e:	00001517          	auipc	a0,0x1
    1182:	1c250513          	addi	a0,a0,450 # 2340 <malloc+0x12a>
    1186:	7d9000ef          	jal	215e <printf>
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
    11ac:	dc850513          	addi	a0,a0,-568 # 2f70 <malloc+0xd5a>
    11b0:	7af000ef          	jal	215e <printf>
}
    11b4:	60e2                	ld	ra,24(sp)
    11b6:	6442                	ld	s0,16(sp)
    11b8:	6105                	addi	sp,sp,32
    11ba:	8082                	ret
  ASSERT(status == 0, "verify worker exited cleanly");
    11bc:	13100693          	li	a3,305
    11c0:	00001617          	auipc	a2,0x1
    11c4:	15060613          	addi	a2,a2,336 # 2310 <malloc+0xfa>
    11c8:	00002597          	auipc	a1,0x2
    11cc:	d8858593          	addi	a1,a1,-632 # 2f50 <malloc+0xd3a>
    11d0:	00001517          	auipc	a0,0x1
    11d4:	17050513          	addi	a0,a0,368 # 2340 <malloc+0x12a>
    11d8:	787000ef          	jal	215e <printf>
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
    11f6:	62650513          	addi	a0,a0,1574 # 2818 <malloc+0x602>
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
    121c:	60050513          	addi	a0,a0,1536 # 2818 <malloc+0x602>
    1220:	2ad000ef          	jal	1ccc <open>
    1224:	57fd                	li	a5,-1
    1226:	0cf51b63          	bne	a0,a5,12fc <test_root_rw_bypass+0x11a>
    ASSERT(open("test_owner.txt", O_WRONLY) == -1, "user 100 denied write on 0000 file");
    122a:	4585                	li	a1,1
    122c:	00001517          	auipc	a0,0x1
    1230:	5ec50513          	addi	a0,a0,1516 # 2818 <malloc+0x602>
    1234:	299000ef          	jal	1ccc <open>
    1238:	57fd                	li	a5,-1
    123a:	0ef50463          	beq	a0,a5,1322 <test_root_rw_bypass+0x140>
    123e:	14100693          	li	a3,321
    1242:	00001617          	auipc	a2,0x1
    1246:	0ce60613          	addi	a2,a2,206 # 2310 <malloc+0xfa>
    124a:	00002597          	auipc	a1,0x2
    124e:	dde58593          	addi	a1,a1,-546 # 3028 <malloc+0xe12>
    1252:	00001517          	auipc	a0,0x1
    1256:	0ee50513          	addi	a0,a0,238 # 2340 <malloc+0x12a>
    125a:	705000ef          	jal	215e <printf>
    125e:	4505                	li	a0,1
    1260:	22d000ef          	jal	1c8c <exit>
  ASSERT(getuid() == 0, "calling process is root");
    1264:	13800693          	li	a3,312
    1268:	00001617          	auipc	a2,0x1
    126c:	0a860613          	addi	a2,a2,168 # 2310 <malloc+0xfa>
    1270:	00002597          	auipc	a1,0x2
    1274:	c5058593          	addi	a1,a1,-944 # 2ec0 <malloc+0xcaa>
    1278:	00001517          	auipc	a0,0x1
    127c:	0c850513          	addi	a0,a0,200 # 2340 <malloc+0x12a>
    1280:	6df000ef          	jal	215e <printf>
    1284:	4505                	li	a0,1
    1286:	207000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_owner.txt", 0000) == 0, "chmod test_owner.txt to 0000");
    128a:	13900693          	li	a3,313
    128e:	00001617          	auipc	a2,0x1
    1292:	08260613          	addi	a2,a2,130 # 2310 <malloc+0xfa>
    1296:	00002597          	auipc	a1,0x2
    129a:	d3258593          	addi	a1,a1,-718 # 2fc8 <malloc+0xdb2>
    129e:	00001517          	auipc	a0,0x1
    12a2:	0a250513          	addi	a0,a0,162 # 2340 <malloc+0x12a>
    12a6:	6b9000ef          	jal	215e <printf>
    12aa:	4505                	li	a0,1
    12ac:	1e1000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork non-root worker");
    12b0:	13d00693          	li	a3,317
    12b4:	00001617          	auipc	a2,0x1
    12b8:	05c60613          	addi	a2,a2,92 # 2310 <malloc+0xfa>
    12bc:	00002597          	auipc	a1,0x2
    12c0:	d2c58593          	addi	a1,a1,-724 # 2fe8 <malloc+0xdd2>
    12c4:	00001517          	auipc	a0,0x1
    12c8:	07c50513          	addi	a0,a0,124 # 2340 <malloc+0x12a>
    12cc:	693000ef          	jal	215e <printf>
    12d0:	4505                	li	a0,1
    12d2:	1bb000ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "UID 100");
    12d6:	13f00693          	li	a3,319
    12da:	00001617          	auipc	a2,0x1
    12de:	03660613          	addi	a2,a2,54 # 2310 <malloc+0xfa>
    12e2:	00001597          	auipc	a1,0x1
    12e6:	12e58593          	addi	a1,a1,302 # 2410 <malloc+0x1fa>
    12ea:	00001517          	auipc	a0,0x1
    12ee:	05650513          	addi	a0,a0,86 # 2340 <malloc+0x12a>
    12f2:	66d000ef          	jal	215e <printf>
    12f6:	4505                	li	a0,1
    12f8:	195000ef          	jal	1c8c <exit>
    ASSERT(open("test_owner.txt", O_RDONLY) == -1, "user 100 denied read on 0000 file");
    12fc:	14000693          	li	a3,320
    1300:	00001617          	auipc	a2,0x1
    1304:	01060613          	addi	a2,a2,16 # 2310 <malloc+0xfa>
    1308:	00002597          	auipc	a1,0x2
    130c:	cf858593          	addi	a1,a1,-776 # 3000 <malloc+0xdea>
    1310:	00001517          	auipc	a0,0x1
    1314:	03050513          	addi	a0,a0,48 # 2340 <malloc+0x12a>
    1318:	647000ef          	jal	215e <printf>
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
    1340:	4dc50513          	addi	a0,a0,1244 # 2818 <malloc+0x602>
    1344:	189000ef          	jal	1ccc <open>
  ASSERT(fd_r >= 0, "root bypasses 0000 mode for O_RDONLY");
    1348:	06054263          	bltz	a0,13ac <test_root_rw_bypass+0x1ca>
  close(fd_r);
    134c:	169000ef          	jal	1cb4 <close>

  int fd_w = open("test_owner.txt", O_WRONLY);
    1350:	4585                	li	a1,1
    1352:	00001517          	auipc	a0,0x1
    1356:	4c650513          	addi	a0,a0,1222 # 2818 <malloc+0x602>
    135a:	173000ef          	jal	1ccc <open>
  ASSERT(fd_w >= 0, "root bypasses 0000 mode for O_WRONLY");
    135e:	06054a63          	bltz	a0,13d2 <test_root_rw_bypass+0x1f0>
  close(fd_w);
    1362:	153000ef          	jal	1cb4 <close>

  unlink("test_owner.txt");
    1366:	00001517          	auipc	a0,0x1
    136a:	4b250513          	addi	a0,a0,1202 # 2818 <malloc+0x602>
    136e:	16f000ef          	jal	1cdc <unlink>
  printf("[TC-014] PASS: Root successfully bypassed 0000 mode read and write restrictions.\n");
    1372:	00002517          	auipc	a0,0x2
    1376:	d4e50513          	addi	a0,a0,-690 # 30c0 <malloc+0xeaa>
    137a:	5e5000ef          	jal	215e <printf>
}
    137e:	60e2                	ld	ra,24(sp)
    1380:	6442                	ld	s0,16(sp)
    1382:	6105                	addi	sp,sp,32
    1384:	8082                	ret
  ASSERT(status == 0, "non-root worker exited cleanly");
    1386:	14600693          	li	a3,326
    138a:	00001617          	auipc	a2,0x1
    138e:	f8660613          	addi	a2,a2,-122 # 2310 <malloc+0xfa>
    1392:	00002597          	auipc	a1,0x2
    1396:	cbe58593          	addi	a1,a1,-834 # 3050 <malloc+0xe3a>
    139a:	00001517          	auipc	a0,0x1
    139e:	fa650513          	addi	a0,a0,-90 # 2340 <malloc+0x12a>
    13a2:	5bd000ef          	jal	215e <printf>
    13a6:	4505                	li	a0,1
    13a8:	0e5000ef          	jal	1c8c <exit>
  ASSERT(fd_r >= 0, "root bypasses 0000 mode for O_RDONLY");
    13ac:	14a00693          	li	a3,330
    13b0:	00001617          	auipc	a2,0x1
    13b4:	f6060613          	addi	a2,a2,-160 # 2310 <malloc+0xfa>
    13b8:	00002597          	auipc	a1,0x2
    13bc:	cb858593          	addi	a1,a1,-840 # 3070 <malloc+0xe5a>
    13c0:	00001517          	auipc	a0,0x1
    13c4:	f8050513          	addi	a0,a0,-128 # 2340 <malloc+0x12a>
    13c8:	597000ef          	jal	215e <printf>
    13cc:	4505                	li	a0,1
    13ce:	0bf000ef          	jal	1c8c <exit>
  ASSERT(fd_w >= 0, "root bypasses 0000 mode for O_WRONLY");
    13d2:	14e00693          	li	a3,334
    13d6:	00001617          	auipc	a2,0x1
    13da:	f3a60613          	addi	a2,a2,-198 # 2310 <malloc+0xfa>
    13de:	00002597          	auipc	a1,0x2
    13e2:	cba58593          	addi	a1,a1,-838 # 3098 <malloc+0xe82>
    13e6:	00001517          	auipc	a0,0x1
    13ea:	f5a50513          	addi	a0,a0,-166 # 2340 <malloc+0x12a>
    13ee:	571000ef          	jal	215e <printf>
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
    140e:	d0e50513          	addi	a0,a0,-754 # 3118 <malloc+0xf02>
    1412:	0cb000ef          	jal	1cdc <unlink>

  // Duplicate an existing binary (echo) to test_exec_bin
  int src = open("echo", O_RDONLY);
    1416:	4581                	li	a1,0
    1418:	00002517          	auipc	a0,0x2
    141c:	d1050513          	addi	a0,a0,-752 # 3128 <malloc+0xf12>
    1420:	0ad000ef          	jal	1ccc <open>
  ASSERT(src >= 0, "open echo binary for cloning");
    1424:	06054663          	bltz	a0,1490 <test_exec_permission+0x98>
    1428:	89aa                	mv	s3,a0
  int dst = open("test_exec_bin", O_CREATE | O_RDWR);
    142a:	20200593          	li	a1,514
    142e:	00002517          	auipc	a0,0x2
    1432:	cea50513          	addi	a0,a0,-790 # 3118 <malloc+0xf02>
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
    1472:	ea260613          	addi	a2,a2,-350 # 2310 <malloc+0xfa>
    1476:	00002597          	auipc	a1,0x2
    147a:	cf258593          	addi	a1,a1,-782 # 3168 <malloc+0xf52>
    147e:	00001517          	auipc	a0,0x1
    1482:	ec250513          	addi	a0,a0,-318 # 2340 <malloc+0x12a>
    1486:	4d9000ef          	jal	215e <printf>
    148a:	4505                	li	a0,1
    148c:	001000ef          	jal	1c8c <exit>
  ASSERT(src >= 0, "open echo binary for cloning");
    1490:	15c00693          	li	a3,348
    1494:	00001617          	auipc	a2,0x1
    1498:	e7c60613          	addi	a2,a2,-388 # 2310 <malloc+0xfa>
    149c:	00002597          	auipc	a1,0x2
    14a0:	c9458593          	addi	a1,a1,-876 # 3130 <malloc+0xf1a>
    14a4:	00001517          	auipc	a0,0x1
    14a8:	e9c50513          	addi	a0,a0,-356 # 2340 <malloc+0x12a>
    14ac:	4b3000ef          	jal	215e <printf>
    14b0:	4505                	li	a0,1
    14b2:	7da000ef          	jal	1c8c <exit>
  ASSERT(dst >= 0, "create test_exec_bin");
    14b6:	15e00693          	li	a3,350
    14ba:	00001617          	auipc	a2,0x1
    14be:	e5660613          	addi	a2,a2,-426 # 2310 <malloc+0xfa>
    14c2:	00002597          	auipc	a1,0x2
    14c6:	c8e58593          	addi	a1,a1,-882 # 3150 <malloc+0xf3a>
    14ca:	00001517          	auipc	a0,0x1
    14ce:	e7650513          	addi	a0,a0,-394 # 2340 <malloc+0x12a>
    14d2:	48d000ef          	jal	215e <printf>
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
    14f0:	c2c50513          	addi	a0,a0,-980 # 3118 <malloc+0xf02>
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
    1514:	c0878793          	addi	a5,a5,-1016 # 3118 <malloc+0xf02>
    1518:	faf43023          	sd	a5,-96(s0)
    151c:	00002797          	auipc	a5,0x2
    1520:	cbc78793          	addi	a5,a5,-836 # 31d8 <malloc+0xfc2>
    1524:	faf43423          	sd	a5,-88(s0)
    1528:	fa043823          	sd	zero,-80(s0)
    int r = exec("test_exec_bin", argv);
    152c:	fa040593          	addi	a1,s0,-96
    1530:	00002517          	auipc	a0,0x2
    1534:	be850513          	addi	a0,a0,-1048 # 3118 <malloc+0xf02>
    1538:	78c000ef          	jal	1cc4 <exec>
    ASSERT(r == -1, "exec() returned -1 for non-executable file");
    153c:	57fd                	li	a5,-1
    153e:	08f50e63          	beq	a0,a5,15da <test_exec_permission+0x1e2>
    1542:	17100693          	li	a3,369
    1546:	00001617          	auipc	a2,0x1
    154a:	dca60613          	addi	a2,a2,-566 # 2310 <malloc+0xfa>
    154e:	00002597          	auipc	a1,0x2
    1552:	c9258593          	addi	a1,a1,-878 # 31e0 <malloc+0xfca>
    1556:	00001517          	auipc	a0,0x1
    155a:	dea50513          	addi	a0,a0,-534 # 2340 <malloc+0x12a>
    155e:	401000ef          	jal	215e <printf>
    1562:	4505                	li	a0,1
    1564:	728000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_exec_bin", 0644) == 0, "chmod test_exec_bin to 0644 (non-executable)");
    1568:	16800693          	li	a3,360
    156c:	00001617          	auipc	a2,0x1
    1570:	da460613          	addi	a2,a2,-604 # 2310 <malloc+0xfa>
    1574:	00002597          	auipc	a1,0x2
    1578:	c0c58593          	addi	a1,a1,-1012 # 3180 <malloc+0xf6a>
    157c:	00001517          	auipc	a0,0x1
    1580:	dc450513          	addi	a0,a0,-572 # 2340 <malloc+0x12a>
    1584:	3db000ef          	jal	215e <printf>
    1588:	4505                	li	a0,1
    158a:	702000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork exec worker");
    158e:	16c00693          	li	a3,364
    1592:	00001617          	auipc	a2,0x1
    1596:	d7e60613          	addi	a2,a2,-642 # 2310 <malloc+0xfa>
    159a:	00002597          	auipc	a1,0x2
    159e:	c1658593          	addi	a1,a1,-1002 # 31b0 <malloc+0xf9a>
    15a2:	00001517          	auipc	a0,0x1
    15a6:	d9e50513          	addi	a0,a0,-610 # 2340 <malloc+0x12a>
    15aa:	3b5000ef          	jal	215e <printf>
    15ae:	4505                	li	a0,1
    15b0:	6dc000ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "assume UID 100");
    15b4:	16e00693          	li	a3,366
    15b8:	00001617          	auipc	a2,0x1
    15bc:	d5860613          	addi	a2,a2,-680 # 2310 <malloc+0xfa>
    15c0:	00002597          	auipc	a1,0x2
    15c4:	c0858593          	addi	a1,a1,-1016 # 31c8 <malloc+0xfb2>
    15c8:	00001517          	auipc	a0,0x1
    15cc:	d7850513          	addi	a0,a0,-648 # 2340 <malloc+0x12a>
    15d0:	38f000ef          	jal	215e <printf>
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
    15fa:	b2250513          	addi	a0,a0,-1246 # 3118 <malloc+0xf02>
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
    1622:	cf260613          	addi	a2,a2,-782 # 2310 <malloc+0xfa>
    1626:	00002597          	auipc	a1,0x2
    162a:	ba258593          	addi	a1,a1,-1118 # 31c8 <malloc+0xfb2>
    162e:	00001517          	auipc	a0,0x1
    1632:	d1250513          	addi	a0,a0,-750 # 2340 <malloc+0x12a>
    1636:	329000ef          	jal	215e <printf>
    163a:	4505                	li	a0,1
    163c:	650000ef          	jal	1c8c <exit>
  ASSERT(status == 0, "child exited cleanly after rejected exec");
    1640:	17600693          	li	a3,374
    1644:	00001617          	auipc	a2,0x1
    1648:	ccc60613          	addi	a2,a2,-820 # 2310 <malloc+0xfa>
    164c:	00002597          	auipc	a1,0x2
    1650:	bc458593          	addi	a1,a1,-1084 # 3210 <malloc+0xffa>
    1654:	00001517          	auipc	a0,0x1
    1658:	cec50513          	addi	a0,a0,-788 # 2340 <malloc+0x12a>
    165c:	303000ef          	jal	215e <printf>
    1660:	4505                	li	a0,1
    1662:	62a000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_exec_bin", 0755) == 0, "chmod test_exec_bin to 0755 (executable)");
    1666:	17900693          	li	a3,377
    166a:	00001617          	auipc	a2,0x1
    166e:	ca660613          	addi	a2,a2,-858 # 2310 <malloc+0xfa>
    1672:	00002597          	auipc	a1,0x2
    1676:	bce58593          	addi	a1,a1,-1074 # 3240 <malloc+0x102a>
    167a:	00001517          	auipc	a0,0x1
    167e:	cc650513          	addi	a0,a0,-826 # 2340 <malloc+0x12a>
    1682:	2dd000ef          	jal	215e <printf>
    1686:	4505                	li	a0,1
    1688:	604000ef          	jal	1c8c <exit>
  ASSERT(pid2 >= 0, "fork exec worker 2");
    168c:	17d00693          	li	a3,381
    1690:	00001617          	auipc	a2,0x1
    1694:	c8060613          	addi	a2,a2,-896 # 2310 <malloc+0xfa>
    1698:	00002597          	auipc	a1,0x2
    169c:	bd858593          	addi	a1,a1,-1064 # 3270 <malloc+0x105a>
    16a0:	00001517          	auipc	a0,0x1
    16a4:	ca050513          	addi	a0,a0,-864 # 2340 <malloc+0x12a>
    16a8:	2b7000ef          	jal	215e <printf>
    16ac:	4505                	li	a0,1
    16ae:	5de000ef          	jal	1c8c <exit>
    char *argv[] = { "test_exec_bin", "exec_perm_ok", 0 };
    16b2:	00002797          	auipc	a5,0x2
    16b6:	a6678793          	addi	a5,a5,-1434 # 3118 <malloc+0xf02>
    16ba:	faf43023          	sd	a5,-96(s0)
    16be:	00002797          	auipc	a5,0x2
    16c2:	bca78793          	addi	a5,a5,-1078 # 3288 <malloc+0x1072>
    16c6:	faf43423          	sd	a5,-88(s0)
    16ca:	fa043823          	sd	zero,-80(s0)
    exec("test_exec_bin", argv);
    16ce:	fa040593          	addi	a1,s0,-96
    16d2:	00002517          	auipc	a0,0x2
    16d6:	a4650513          	addi	a0,a0,-1466 # 3118 <malloc+0xf02>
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
    16f6:	a2650513          	addi	a0,a0,-1498 # 3118 <malloc+0xf02>
    16fa:	5e2000ef          	jal	1cdc <unlink>
  printf("[TC-015] PASS: Execute permission enforcement on exec() verified.\n");
    16fe:	00002517          	auipc	a0,0x2
    1702:	bca50513          	addi	a0,a0,-1078 # 32c8 <malloc+0x10b2>
    1706:	259000ef          	jal	215e <printf>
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
    1724:	bf060613          	addi	a2,a2,-1040 # 2310 <malloc+0xfa>
    1728:	00002597          	auipc	a1,0x2
    172c:	b7058593          	addi	a1,a1,-1168 # 3298 <malloc+0x1082>
    1730:	00001517          	auipc	a0,0x1
    1734:	c1050513          	addi	a0,a0,-1008 # 2340 <malloc+0x12a>
    1738:	227000ef          	jal	215e <printf>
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
    174e:	bc650513          	addi	a0,a0,-1082 # 3310 <malloc+0x10fa>
    1752:	58a000ef          	jal	1cdc <unlink>
  unlink("test_dir");
    1756:	00002517          	auipc	a0,0x2
    175a:	bd250513          	addi	a0,a0,-1070 # 3328 <malloc+0x1112>
    175e:	57e000ef          	jal	1cdc <unlink>
  mkdir("test_dir");
    1762:	00002517          	auipc	a0,0x2
    1766:	bc650513          	addi	a0,a0,-1082 # 3328 <malloc+0x1112>
    176a:	58a000ef          	jal	1cf4 <mkdir>

  int fd = open("test_dir/f_inner.txt", O_CREATE | O_RDWR);
    176e:	20200593          	li	a1,514
    1772:	00002517          	auipc	a0,0x2
    1776:	b9e50513          	addi	a0,a0,-1122 # 3310 <malloc+0x10fa>
    177a:	552000ef          	jal	1ccc <open>
  ASSERT(fd >= 0, "create test_dir/f_inner.txt");
    177e:	06054f63          	bltz	a0,17fc <test_dir_write_permission+0xba>
  close(fd);
    1782:	532000ef          	jal	1cb4 <close>

  // Make directory read/exec only (0555)
  ASSERT(chmod("test_dir", 0555) == 0, "chmod test_dir to 0555");
    1786:	16d00593          	li	a1,365
    178a:	00002517          	auipc	a0,0x2
    178e:	b9e50513          	addi	a0,a0,-1122 # 3328 <malloc+0x1112>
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
    17b6:	bce50513          	addi	a0,a0,-1074 # 3380 <malloc+0x116a>
    17ba:	512000ef          	jal	1ccc <open>
    ASSERT(fd2 == -1, "open(O_CREATE) fails in 0555 directory");
    17be:	57fd                	li	a5,-1
    17c0:	0cf51a63          	bne	a0,a5,1894 <test_dir_write_permission+0x152>

    // Unlinking file in read-only directory must fail
    ASSERT(unlink("test_dir/f_inner.txt") == -1, "unlink() fails in 0555 directory");
    17c4:	00002517          	auipc	a0,0x2
    17c8:	b4c50513          	addi	a0,a0,-1204 # 3310 <malloc+0x10fa>
    17cc:	510000ef          	jal	1cdc <unlink>
    17d0:	57fd                	li	a5,-1
    17d2:	0ef50463          	beq	a0,a5,18ba <test_dir_write_permission+0x178>
    17d6:	1a400693          	li	a3,420
    17da:	00001617          	auipc	a2,0x1
    17de:	b3660613          	addi	a2,a2,-1226 # 2310 <malloc+0xfa>
    17e2:	00002597          	auipc	a1,0x2
    17e6:	bde58593          	addi	a1,a1,-1058 # 33c0 <malloc+0x11aa>
    17ea:	00001517          	auipc	a0,0x1
    17ee:	b5650513          	addi	a0,a0,-1194 # 2340 <malloc+0x12a>
    17f2:	16d000ef          	jal	215e <printf>
    17f6:	4505                	li	a0,1
    17f8:	494000ef          	jal	1c8c <exit>
  ASSERT(fd >= 0, "create test_dir/f_inner.txt");
    17fc:	19400693          	li	a3,404
    1800:	00001617          	auipc	a2,0x1
    1804:	b1060613          	addi	a2,a2,-1264 # 2310 <malloc+0xfa>
    1808:	00002597          	auipc	a1,0x2
    180c:	b3058593          	addi	a1,a1,-1232 # 3338 <malloc+0x1122>
    1810:	00001517          	auipc	a0,0x1
    1814:	b3050513          	addi	a0,a0,-1232 # 2340 <malloc+0x12a>
    1818:	147000ef          	jal	215e <printf>
    181c:	4505                	li	a0,1
    181e:	46e000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_dir", 0555) == 0, "chmod test_dir to 0555");
    1822:	19800693          	li	a3,408
    1826:	00001617          	auipc	a2,0x1
    182a:	aea60613          	addi	a2,a2,-1302 # 2310 <malloc+0xfa>
    182e:	00002597          	auipc	a1,0x2
    1832:	b2a58593          	addi	a1,a1,-1238 # 3358 <malloc+0x1142>
    1836:	00001517          	auipc	a0,0x1
    183a:	b0a50513          	addi	a0,a0,-1270 # 2340 <malloc+0x12a>
    183e:	121000ef          	jal	215e <printf>
    1842:	4505                	li	a0,1
    1844:	448000ef          	jal	1c8c <exit>
  ASSERT(pid >= 0, "fork dir worker");
    1848:	19b00693          	li	a3,411
    184c:	00001617          	auipc	a2,0x1
    1850:	ac460613          	addi	a2,a2,-1340 # 2310 <malloc+0xfa>
    1854:	00002597          	auipc	a1,0x2
    1858:	b1c58593          	addi	a1,a1,-1252 # 3370 <malloc+0x115a>
    185c:	00001517          	auipc	a0,0x1
    1860:	ae450513          	addi	a0,a0,-1308 # 2340 <malloc+0x12a>
    1864:	0fb000ef          	jal	215e <printf>
    1868:	4505                	li	a0,1
    186a:	422000ef          	jal	1c8c <exit>
    ASSERT(setuid(100) == 0, "assume UID 100");
    186e:	19d00693          	li	a3,413
    1872:	00001617          	auipc	a2,0x1
    1876:	a9e60613          	addi	a2,a2,-1378 # 2310 <malloc+0xfa>
    187a:	00002597          	auipc	a1,0x2
    187e:	94e58593          	addi	a1,a1,-1714 # 31c8 <malloc+0xfb2>
    1882:	00001517          	auipc	a0,0x1
    1886:	abe50513          	addi	a0,a0,-1346 # 2340 <malloc+0x12a>
    188a:	0d5000ef          	jal	215e <printf>
    188e:	4505                	li	a0,1
    1890:	3fc000ef          	jal	1c8c <exit>
    ASSERT(fd2 == -1, "open(O_CREATE) fails in 0555 directory");
    1894:	1a100693          	li	a3,417
    1898:	00001617          	auipc	a2,0x1
    189c:	a7860613          	addi	a2,a2,-1416 # 2310 <malloc+0xfa>
    18a0:	00002597          	auipc	a1,0x2
    18a4:	af858593          	addi	a1,a1,-1288 # 3398 <malloc+0x1182>
    18a8:	00001517          	auipc	a0,0x1
    18ac:	a9850513          	addi	a0,a0,-1384 # 2340 <malloc+0x12a>
    18b0:	0af000ef          	jal	215e <printf>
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
    18da:	a5250513          	addi	a0,a0,-1454 # 3328 <malloc+0x1112>
    18de:	49e000ef          	jal	1d7c <chmod>
    18e2:	e521                	bnez	a0,192a <test_dir_write_permission+0x1e8>
  unlink("test_dir/f_inner.txt");
    18e4:	00002517          	auipc	a0,0x2
    18e8:	a2c50513          	addi	a0,a0,-1492 # 3310 <malloc+0x10fa>
    18ec:	3f0000ef          	jal	1cdc <unlink>

  printf("[TC-016] PASS: Directory write permission required to create and unlink files.\n");
    18f0:	00002517          	auipc	a0,0x2
    18f4:	b3850513          	addi	a0,a0,-1224 # 3428 <malloc+0x1212>
    18f8:	067000ef          	jal	215e <printf>
}
    18fc:	60e2                	ld	ra,24(sp)
    18fe:	6442                	ld	s0,16(sp)
    1900:	6105                	addi	sp,sp,32
    1902:	8082                	ret
  ASSERT(status == 0, "dir worker exited cleanly");
    1904:	1aa00693          	li	a3,426
    1908:	00001617          	auipc	a2,0x1
    190c:	a0860613          	addi	a2,a2,-1528 # 2310 <malloc+0xfa>
    1910:	00002597          	auipc	a1,0x2
    1914:	ad858593          	addi	a1,a1,-1320 # 33e8 <malloc+0x11d2>
    1918:	00001517          	auipc	a0,0x1
    191c:	a2850513          	addi	a0,a0,-1496 # 2340 <malloc+0x12a>
    1920:	03f000ef          	jal	215e <printf>
    1924:	4505                	li	a0,1
    1926:	366000ef          	jal	1c8c <exit>
  ASSERT(chmod("test_dir", 0755) == 0, "restore test_dir to 0755");
    192a:	1ad00693          	li	a3,429
    192e:	00001617          	auipc	a2,0x1
    1932:	9e260613          	addi	a2,a2,-1566 # 2310 <malloc+0xfa>
    1936:	00002597          	auipc	a1,0x2
    193a:	ad258593          	addi	a1,a1,-1326 # 3408 <malloc+0x11f2>
    193e:	00001517          	auipc	a0,0x1
    1942:	a0250513          	addi	a0,a0,-1534 # 2340 <malloc+0x12a>
    1946:	019000ef          	jal	215e <printf>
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
    195c:	b2050513          	addi	a0,a0,-1248 # 3478 <malloc+0x1262>
    1960:	7fe000ef          	jal	215e <printf>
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
    1978:	b5c50513          	addi	a0,a0,-1188 # 34d0 <malloc+0x12ba>
    197c:	7e2000ef          	jal	215e <printf>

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
    19c8:	b3c50513          	addi	a0,a0,-1220 # 3500 <malloc+0x12ea>
    19cc:	792000ef          	jal	215e <printf>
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

0000000000001d90 <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
    1d90:	02200893          	li	a7,34
 ecall
    1d94:	00000073          	ecall
 ret
    1d98:	8082                	ret

0000000000001d9a <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
    1d9a:	02300893          	li	a7,35
 ecall
    1d9e:	00000073          	ecall
 ret
    1da2:	8082                	ret

0000000000001da4 <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
    1da4:	02400893          	li	a7,36
 ecall
    1da8:	00000073          	ecall
 ret
    1dac:	8082                	ret

0000000000001dae <tlbstat>:
.global tlbstat
tlbstat:
 li a7, SYS_tlbstat
    1dae:	02500893          	li	a7,37
 ecall
    1db2:	00000073          	ecall
 ret
    1db6:	8082                	ret

0000000000001db8 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    1db8:	1101                	addi	sp,sp,-32
    1dba:	ec06                	sd	ra,24(sp)
    1dbc:	e822                	sd	s0,16(sp)
    1dbe:	1000                	addi	s0,sp,32
    1dc0:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    1dc4:	4605                	li	a2,1
    1dc6:	fef40593          	addi	a1,s0,-17
    1dca:	ee3ff0ef          	jal	1cac <write>
}
    1dce:	60e2                	ld	ra,24(sp)
    1dd0:	6442                	ld	s0,16(sp)
    1dd2:	6105                	addi	sp,sp,32
    1dd4:	8082                	ret

0000000000001dd6 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    1dd6:	715d                	addi	sp,sp,-80
    1dd8:	e486                	sd	ra,72(sp)
    1dda:	e0a2                	sd	s0,64(sp)
    1ddc:	f84a                	sd	s2,48(sp)
    1dde:	f44e                	sd	s3,40(sp)
    1de0:	0880                	addi	s0,sp,80
    1de2:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    1de4:	c6d1                	beqz	a3,1e70 <printint+0x9a>
    1de6:	0805d563          	bgez	a1,1e70 <printint+0x9a>
    neg = 1;
    x = -xx;
    1dea:	40b005b3          	neg	a1,a1
    neg = 1;
    1dee:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    1df0:	fb840993          	addi	s3,s0,-72
  neg = 0;
    1df4:	86ce                	mv	a3,s3
  i = 0;
    1df6:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    1df8:	00001817          	auipc	a6,0x1
    1dfc:	73880813          	addi	a6,a6,1848 # 3530 <digits>
    1e00:	88ba                	mv	a7,a4
    1e02:	0017051b          	addiw	a0,a4,1
    1e06:	872a                	mv	a4,a0
    1e08:	02c5f7b3          	remu	a5,a1,a2
    1e0c:	97c2                	add	a5,a5,a6
    1e0e:	0007c783          	lbu	a5,0(a5)
    1e12:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    1e16:	87ae                	mv	a5,a1
    1e18:	02c5d5b3          	divu	a1,a1,a2
    1e1c:	0685                	addi	a3,a3,1
    1e1e:	fec7f1e3          	bgeu	a5,a2,1e00 <printint+0x2a>
  if (neg)
    1e22:	00030c63          	beqz	t1,1e3a <printint+0x64>
    buf[i++] = '-';
    1e26:	fd050793          	addi	a5,a0,-48
    1e2a:	00878533          	add	a0,a5,s0
    1e2e:	02d00793          	li	a5,45
    1e32:	fef50423          	sb	a5,-24(a0)
    1e36:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    1e3a:	02e05563          	blez	a4,1e64 <printint+0x8e>
    1e3e:	fc26                	sd	s1,56(sp)
    1e40:	377d                	addiw	a4,a4,-1
    1e42:	00e984b3          	add	s1,s3,a4
    1e46:	19fd                	addi	s3,s3,-1
    1e48:	99ba                	add	s3,s3,a4
    1e4a:	1702                	slli	a4,a4,0x20
    1e4c:	9301                	srli	a4,a4,0x20
    1e4e:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    1e52:	0004c583          	lbu	a1,0(s1)
    1e56:	854a                	mv	a0,s2
    1e58:	f61ff0ef          	jal	1db8 <putc>
  while (--i >= 0)
    1e5c:	14fd                	addi	s1,s1,-1
    1e5e:	ff349ae3          	bne	s1,s3,1e52 <printint+0x7c>
    1e62:	74e2                	ld	s1,56(sp)
}
    1e64:	60a6                	ld	ra,72(sp)
    1e66:	6406                	ld	s0,64(sp)
    1e68:	7942                	ld	s2,48(sp)
    1e6a:	79a2                	ld	s3,40(sp)
    1e6c:	6161                	addi	sp,sp,80
    1e6e:	8082                	ret
  neg = 0;
    1e70:	4301                	li	t1,0
    1e72:	bfbd                	j	1df0 <printint+0x1a>

0000000000001e74 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1e74:	711d                	addi	sp,sp,-96
    1e76:	ec86                	sd	ra,88(sp)
    1e78:	e8a2                	sd	s0,80(sp)
    1e7a:	e4a6                	sd	s1,72(sp)
    1e7c:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    1e7e:	0005c483          	lbu	s1,0(a1)
    1e82:	22048363          	beqz	s1,20a8 <vprintf+0x234>
    1e86:	e0ca                	sd	s2,64(sp)
    1e88:	fc4e                	sd	s3,56(sp)
    1e8a:	f852                	sd	s4,48(sp)
    1e8c:	f456                	sd	s5,40(sp)
    1e8e:	f05a                	sd	s6,32(sp)
    1e90:	ec5e                	sd	s7,24(sp)
    1e92:	e862                	sd	s8,16(sp)
    1e94:	8b2a                	mv	s6,a0
    1e96:	8a2e                	mv	s4,a1
    1e98:	8bb2                	mv	s7,a2
  state = 0;
    1e9a:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1e9c:	4901                	li	s2,0
    1e9e:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1ea0:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1ea4:	06400c13          	li	s8,100
    1ea8:	a00d                	j	1eca <vprintf+0x56>
        putc(fd, c0);
    1eaa:	85a6                	mv	a1,s1
    1eac:	855a                	mv	a0,s6
    1eae:	f0bff0ef          	jal	1db8 <putc>
    1eb2:	a019                	j	1eb8 <vprintf+0x44>
    } else if (state == '%') {
    1eb4:	03598363          	beq	s3,s5,1eda <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1eb8:	0019079b          	addiw	a5,s2,1
    1ebc:	893e                	mv	s2,a5
    1ebe:	873e                	mv	a4,a5
    1ec0:	97d2                	add	a5,a5,s4
    1ec2:	0007c483          	lbu	s1,0(a5)
    1ec6:	1c048a63          	beqz	s1,209a <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    1eca:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1ece:	fe0993e3          	bnez	s3,1eb4 <vprintf+0x40>
      if (c0 == '%') {
    1ed2:	fd579ce3          	bne	a5,s5,1eaa <vprintf+0x36>
        state = '%';
    1ed6:	89be                	mv	s3,a5
    1ed8:	b7c5                	j	1eb8 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    1eda:	00ea06b3          	add	a3,s4,a4
    1ede:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1ee2:	1c060863          	beqz	a2,20b2 <vprintf+0x23e>
      if (c0 == 'd') {
    1ee6:	03878763          	beq	a5,s8,1f14 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    1eea:	f9478693          	addi	a3,a5,-108
    1eee:	0016b693          	seqz	a3,a3
    1ef2:	f9c60593          	addi	a1,a2,-100
    1ef6:	e99d                	bnez	a1,1f2c <vprintf+0xb8>
    1ef8:	ca95                	beqz	a3,1f2c <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1efa:	008b8493          	addi	s1,s7,8
    1efe:	4685                	li	a3,1
    1f00:	4629                	li	a2,10
    1f02:	000bb583          	ld	a1,0(s7)
    1f06:	855a                	mv	a0,s6
    1f08:	ecfff0ef          	jal	1dd6 <printint>
        i += 1;
    1f0c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f0e:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1f10:	4981                	li	s3,0
    1f12:	b75d                	j	1eb8 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1f14:	008b8493          	addi	s1,s7,8
    1f18:	4685                	li	a3,1
    1f1a:	4629                	li	a2,10
    1f1c:	000ba583          	lw	a1,0(s7)
    1f20:	855a                	mv	a0,s6
    1f22:	eb5ff0ef          	jal	1dd6 <printint>
    1f26:	8ba6                	mv	s7,s1
      state = 0;
    1f28:	4981                	li	s3,0
    1f2a:	b779                	j	1eb8 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1f2c:	9752                	add	a4,a4,s4
    1f2e:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1f32:	f9460713          	addi	a4,a2,-108
    1f36:	00173713          	seqz	a4,a4
    1f3a:	8f75                	and	a4,a4,a3
    1f3c:	f9c58513          	addi	a0,a1,-100
    1f40:	18051363          	bnez	a0,20c6 <vprintf+0x252>
    1f44:	18070163          	beqz	a4,20c6 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f48:	008b8493          	addi	s1,s7,8
    1f4c:	4685                	li	a3,1
    1f4e:	4629                	li	a2,10
    1f50:	000bb583          	ld	a1,0(s7)
    1f54:	855a                	mv	a0,s6
    1f56:	e81ff0ef          	jal	1dd6 <printint>
        i += 2;
    1f5a:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f5c:	8ba6                	mv	s7,s1
      state = 0;
    1f5e:	4981                	li	s3,0
        i += 2;
    1f60:	bfa1                	j	1eb8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1f62:	008b8493          	addi	s1,s7,8
    1f66:	4681                	li	a3,0
    1f68:	4629                	li	a2,10
    1f6a:	000be583          	lwu	a1,0(s7)
    1f6e:	855a                	mv	a0,s6
    1f70:	e67ff0ef          	jal	1dd6 <printint>
    1f74:	8ba6                	mv	s7,s1
      state = 0;
    1f76:	4981                	li	s3,0
    1f78:	b781                	j	1eb8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f7a:	008b8493          	addi	s1,s7,8
    1f7e:	4681                	li	a3,0
    1f80:	4629                	li	a2,10
    1f82:	000bb583          	ld	a1,0(s7)
    1f86:	855a                	mv	a0,s6
    1f88:	e4fff0ef          	jal	1dd6 <printint>
        i += 1;
    1f8c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f8e:	8ba6                	mv	s7,s1
      state = 0;
    1f90:	4981                	li	s3,0
    1f92:	b71d                	j	1eb8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f94:	008b8493          	addi	s1,s7,8
    1f98:	4681                	li	a3,0
    1f9a:	4629                	li	a2,10
    1f9c:	000bb583          	ld	a1,0(s7)
    1fa0:	855a                	mv	a0,s6
    1fa2:	e35ff0ef          	jal	1dd6 <printint>
        i += 2;
    1fa6:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1fa8:	8ba6                	mv	s7,s1
      state = 0;
    1faa:	4981                	li	s3,0
        i += 2;
    1fac:	b731                	j	1eb8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1fae:	008b8493          	addi	s1,s7,8
    1fb2:	4681                	li	a3,0
    1fb4:	4641                	li	a2,16
    1fb6:	000be583          	lwu	a1,0(s7)
    1fba:	855a                	mv	a0,s6
    1fbc:	e1bff0ef          	jal	1dd6 <printint>
    1fc0:	8ba6                	mv	s7,s1
      state = 0;
    1fc2:	4981                	li	s3,0
    1fc4:	bdd5                	j	1eb8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fc6:	008b8493          	addi	s1,s7,8
    1fca:	4681                	li	a3,0
    1fcc:	4641                	li	a2,16
    1fce:	000bb583          	ld	a1,0(s7)
    1fd2:	855a                	mv	a0,s6
    1fd4:	e03ff0ef          	jal	1dd6 <printint>
        i += 1;
    1fd8:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fda:	8ba6                	mv	s7,s1
      state = 0;
    1fdc:	4981                	li	s3,0
    1fde:	bde9                	j	1eb8 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fe0:	008b8493          	addi	s1,s7,8
    1fe4:	4681                	li	a3,0
    1fe6:	4641                	li	a2,16
    1fe8:	000bb583          	ld	a1,0(s7)
    1fec:	855a                	mv	a0,s6
    1fee:	de9ff0ef          	jal	1dd6 <printint>
        i += 2;
    1ff2:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1ff4:	8ba6                	mv	s7,s1
      state = 0;
    1ff6:	4981                	li	s3,0
        i += 2;
    1ff8:	b5c1                	j	1eb8 <vprintf+0x44>
    1ffa:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1ffc:	008b8793          	addi	a5,s7,8
    2000:	8cbe                	mv	s9,a5
    2002:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    2006:	03000593          	li	a1,48
    200a:	855a                	mv	a0,s6
    200c:	dadff0ef          	jal	1db8 <putc>
  putc(fd, 'x');
    2010:	07800593          	li	a1,120
    2014:	855a                	mv	a0,s6
    2016:	da3ff0ef          	jal	1db8 <putc>
    201a:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    201c:	00001b97          	auipc	s7,0x1
    2020:	514b8b93          	addi	s7,s7,1300 # 3530 <digits>
    2024:	03c9d793          	srli	a5,s3,0x3c
    2028:	97de                	add	a5,a5,s7
    202a:	0007c583          	lbu	a1,0(a5)
    202e:	855a                	mv	a0,s6
    2030:	d89ff0ef          	jal	1db8 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    2034:	0992                	slli	s3,s3,0x4
    2036:	34fd                	addiw	s1,s1,-1
    2038:	f4f5                	bnez	s1,2024 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    203a:	8be6                	mv	s7,s9
      state = 0;
    203c:	4981                	li	s3,0
    203e:	6ca2                	ld	s9,8(sp)
    2040:	bda5                	j	1eb8 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    2042:	008b8493          	addi	s1,s7,8
    2046:	000bc583          	lbu	a1,0(s7)
    204a:	855a                	mv	a0,s6
    204c:	d6dff0ef          	jal	1db8 <putc>
    2050:	8ba6                	mv	s7,s1
      state = 0;
    2052:	4981                	li	s3,0
    2054:	b595                	j	1eb8 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    2056:	008b8993          	addi	s3,s7,8
    205a:	000bb483          	ld	s1,0(s7)
    205e:	cc91                	beqz	s1,207a <vprintf+0x206>
        for (; *s; s++)
    2060:	0004c583          	lbu	a1,0(s1)
    2064:	c985                	beqz	a1,2094 <vprintf+0x220>
          putc(fd, *s);
    2066:	855a                	mv	a0,s6
    2068:	d51ff0ef          	jal	1db8 <putc>
        for (; *s; s++)
    206c:	0485                	addi	s1,s1,1
    206e:	0004c583          	lbu	a1,0(s1)
    2072:	f9f5                	bnez	a1,2066 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    2074:	8bce                	mv	s7,s3
      state = 0;
    2076:	4981                	li	s3,0
    2078:	b581                	j	1eb8 <vprintf+0x44>
          s = "(null)";
    207a:	00001497          	auipc	s1,0x1
    207e:	4ae48493          	addi	s1,s1,1198 # 3528 <malloc+0x1312>
        for (; *s; s++)
    2082:	02800593          	li	a1,40
    2086:	b7c5                	j	2066 <vprintf+0x1f2>
        putc(fd, '%');
    2088:	85be                	mv	a1,a5
    208a:	855a                	mv	a0,s6
    208c:	d2dff0ef          	jal	1db8 <putc>
      state = 0;
    2090:	4981                	li	s3,0
    2092:	b51d                	j	1eb8 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    2094:	8bce                	mv	s7,s3
      state = 0;
    2096:	4981                	li	s3,0
    2098:	b505                	j	1eb8 <vprintf+0x44>
    209a:	6906                	ld	s2,64(sp)
    209c:	79e2                	ld	s3,56(sp)
    209e:	7a42                	ld	s4,48(sp)
    20a0:	7aa2                	ld	s5,40(sp)
    20a2:	7b02                	ld	s6,32(sp)
    20a4:	6be2                	ld	s7,24(sp)
    20a6:	6c42                	ld	s8,16(sp)
    }
  }
}
    20a8:	60e6                	ld	ra,88(sp)
    20aa:	6446                	ld	s0,80(sp)
    20ac:	64a6                	ld	s1,72(sp)
    20ae:	6125                	addi	sp,sp,96
    20b0:	8082                	ret
      if (c0 == 'd') {
    20b2:	06400713          	li	a4,100
    20b6:	e4e78fe3          	beq	a5,a4,1f14 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    20ba:	f9478693          	addi	a3,a5,-108
    20be:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    20c2:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    20c4:	4701                	li	a4,0
      } else if (c0 == 'u') {
    20c6:	07500513          	li	a0,117
    20ca:	e8a78ce3          	beq	a5,a0,1f62 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    20ce:	f8b60513          	addi	a0,a2,-117
    20d2:	e119                	bnez	a0,20d8 <vprintf+0x264>
    20d4:	ea0693e3          	bnez	a3,1f7a <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    20d8:	f8b58513          	addi	a0,a1,-117
    20dc:	e119                	bnez	a0,20e2 <vprintf+0x26e>
    20de:	ea071be3          	bnez	a4,1f94 <vprintf+0x120>
      } else if (c0 == 'x') {
    20e2:	07800513          	li	a0,120
    20e6:	eca784e3          	beq	a5,a0,1fae <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    20ea:	f8860613          	addi	a2,a2,-120
    20ee:	e219                	bnez	a2,20f4 <vprintf+0x280>
    20f0:	ec069be3          	bnez	a3,1fc6 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    20f4:	f8858593          	addi	a1,a1,-120
    20f8:	e199                	bnez	a1,20fe <vprintf+0x28a>
    20fa:	ee0713e3          	bnez	a4,1fe0 <vprintf+0x16c>
      } else if (c0 == 'p') {
    20fe:	07000713          	li	a4,112
    2102:	eee78ce3          	beq	a5,a4,1ffa <vprintf+0x186>
      } else if (c0 == 'c') {
    2106:	06300713          	li	a4,99
    210a:	f2e78ce3          	beq	a5,a4,2042 <vprintf+0x1ce>
      } else if (c0 == 's') {
    210e:	07300713          	li	a4,115
    2112:	f4e782e3          	beq	a5,a4,2056 <vprintf+0x1e2>
      } else if (c0 == '%') {
    2116:	02500713          	li	a4,37
    211a:	f6e787e3          	beq	a5,a4,2088 <vprintf+0x214>
        putc(fd, '%');
    211e:	02500593          	li	a1,37
    2122:	855a                	mv	a0,s6
    2124:	c95ff0ef          	jal	1db8 <putc>
        putc(fd, c0);
    2128:	85a6                	mv	a1,s1
    212a:	855a                	mv	a0,s6
    212c:	c8dff0ef          	jal	1db8 <putc>
      state = 0;
    2130:	4981                	li	s3,0
    2132:	b359                	j	1eb8 <vprintf+0x44>

0000000000002134 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    2134:	715d                	addi	sp,sp,-80
    2136:	ec06                	sd	ra,24(sp)
    2138:	e822                	sd	s0,16(sp)
    213a:	1000                	addi	s0,sp,32
    213c:	e010                	sd	a2,0(s0)
    213e:	e414                	sd	a3,8(s0)
    2140:	e818                	sd	a4,16(s0)
    2142:	ec1c                	sd	a5,24(s0)
    2144:	03043023          	sd	a6,32(s0)
    2148:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    214c:	8622                	mv	a2,s0
    214e:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    2152:	d23ff0ef          	jal	1e74 <vprintf>
}
    2156:	60e2                	ld	ra,24(sp)
    2158:	6442                	ld	s0,16(sp)
    215a:	6161                	addi	sp,sp,80
    215c:	8082                	ret

000000000000215e <printf>:

void
printf(const char *fmt, ...)
{
    215e:	711d                	addi	sp,sp,-96
    2160:	ec06                	sd	ra,24(sp)
    2162:	e822                	sd	s0,16(sp)
    2164:	1000                	addi	s0,sp,32
    2166:	e40c                	sd	a1,8(s0)
    2168:	e810                	sd	a2,16(s0)
    216a:	ec14                	sd	a3,24(s0)
    216c:	f018                	sd	a4,32(s0)
    216e:	f41c                	sd	a5,40(s0)
    2170:	03043823          	sd	a6,48(s0)
    2174:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    2178:	00840613          	addi	a2,s0,8
    217c:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    2180:	85aa                	mv	a1,a0
    2182:	4505                	li	a0,1
    2184:	cf1ff0ef          	jal	1e74 <vprintf>
}
    2188:	60e2                	ld	ra,24(sp)
    218a:	6442                	ld	s0,16(sp)
    218c:	6125                	addi	sp,sp,96
    218e:	8082                	ret

0000000000002190 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    2190:	1141                	addi	sp,sp,-16
    2192:	e406                	sd	ra,8(sp)
    2194:	e022                	sd	s0,0(sp)
    2196:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    2198:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    219c:	00002797          	auipc	a5,0x2
    21a0:	e647b783          	ld	a5,-412(a5) # 4000 <freep>
    21a4:	a039                	j	21b2 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    21a6:	6398                	ld	a4,0(a5)
    21a8:	00e7e463          	bltu	a5,a4,21b0 <free+0x20>
    21ac:	00e6ea63          	bltu	a3,a4,21c0 <free+0x30>
{
    21b0:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    21b2:	fed7fae3          	bgeu	a5,a3,21a6 <free+0x16>
    21b6:	6398                	ld	a4,0(a5)
    21b8:	00e6e463          	bltu	a3,a4,21c0 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    21bc:	fee7eae3          	bltu	a5,a4,21b0 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    21c0:	ff852583          	lw	a1,-8(a0)
    21c4:	6390                	ld	a2,0(a5)
    21c6:	02059813          	slli	a6,a1,0x20
    21ca:	01c85713          	srli	a4,a6,0x1c
    21ce:	9736                	add	a4,a4,a3
    21d0:	02e60563          	beq	a2,a4,21fa <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    21d4:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    21d8:	4790                	lw	a2,8(a5)
    21da:	02061593          	slli	a1,a2,0x20
    21de:	01c5d713          	srli	a4,a1,0x1c
    21e2:	973e                	add	a4,a4,a5
    21e4:	02e68263          	beq	a3,a4,2208 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    21e8:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    21ea:	00002717          	auipc	a4,0x2
    21ee:	e0f73b23          	sd	a5,-490(a4) # 4000 <freep>
}
    21f2:	60a2                	ld	ra,8(sp)
    21f4:	6402                	ld	s0,0(sp)
    21f6:	0141                	addi	sp,sp,16
    21f8:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    21fa:	4618                	lw	a4,8(a2)
    21fc:	9f2d                	addw	a4,a4,a1
    21fe:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    2202:	6398                	ld	a4,0(a5)
    2204:	6310                	ld	a2,0(a4)
    2206:	b7f9                	j	21d4 <free+0x44>
    p->s.size += bp->s.size;
    2208:	ff852703          	lw	a4,-8(a0)
    220c:	9f31                	addw	a4,a4,a2
    220e:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    2210:	ff053683          	ld	a3,-16(a0)
    2214:	bfd1                	j	21e8 <free+0x58>

0000000000002216 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    2216:	7139                	addi	sp,sp,-64
    2218:	fc06                	sd	ra,56(sp)
    221a:	f822                	sd	s0,48(sp)
    221c:	f04a                	sd	s2,32(sp)
    221e:	ec4e                	sd	s3,24(sp)
    2220:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    2222:	02051993          	slli	s3,a0,0x20
    2226:	0209d993          	srli	s3,s3,0x20
    222a:	09bd                	addi	s3,s3,15
    222c:	0049d993          	srli	s3,s3,0x4
    2230:	2985                	addiw	s3,s3,1
    2232:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    2234:	00002517          	auipc	a0,0x2
    2238:	dcc53503          	ld	a0,-564(a0) # 4000 <freep>
    223c:	c905                	beqz	a0,226c <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    223e:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    2240:	4798                	lw	a4,8(a5)
    2242:	09377663          	bgeu	a4,s3,22ce <malloc+0xb8>
    2246:	f426                	sd	s1,40(sp)
    2248:	e852                	sd	s4,16(sp)
    224a:	e456                	sd	s5,8(sp)
    224c:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    224e:	8a4e                	mv	s4,s3
    2250:	6705                	lui	a4,0x1
    2252:	00e9f363          	bgeu	s3,a4,2258 <malloc+0x42>
    2256:	6a05                	lui	s4,0x1
    2258:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    225c:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    2260:	00002497          	auipc	s1,0x2
    2264:	da048493          	addi	s1,s1,-608 # 4000 <freep>
  if (p == SBRK_ERROR)
    2268:	5afd                	li	s5,-1
    226a:	a83d                	j	22a8 <malloc+0x92>
    226c:	f426                	sd	s1,40(sp)
    226e:	e852                	sd	s4,16(sp)
    2270:	e456                	sd	s5,8(sp)
    2272:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    2274:	00002797          	auipc	a5,0x2
    2278:	f9c78793          	addi	a5,a5,-100 # 4210 <base>
    227c:	00002717          	auipc	a4,0x2
    2280:	d8f73223          	sd	a5,-636(a4) # 4000 <freep>
    2284:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    2286:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    228a:	b7d1                	j	224e <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    228c:	6398                	ld	a4,0(a5)
    228e:	e118                	sd	a4,0(a0)
    2290:	a899                	j	22e6 <malloc+0xd0>
  hp->s.size = nu;
    2292:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    2296:	0541                	addi	a0,a0,16
    2298:	ef9ff0ef          	jal	2190 <free>
  return freep;
    229c:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    229e:	c125                	beqz	a0,22fe <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    22a0:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    22a2:	4798                	lw	a4,8(a5)
    22a4:	03277163          	bgeu	a4,s2,22c6 <malloc+0xb0>
    if (p == freep)
    22a8:	6098                	ld	a4,0(s1)
    22aa:	853e                	mv	a0,a5
    22ac:	fef71ae3          	bne	a4,a5,22a0 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    22b0:	8552                	mv	a0,s4
    22b2:	9a7ff0ef          	jal	1c58 <sbrk>
  if (p == SBRK_ERROR)
    22b6:	fd551ee3          	bne	a0,s5,2292 <malloc+0x7c>
        return 0;
    22ba:	4501                	li	a0,0
    22bc:	74a2                	ld	s1,40(sp)
    22be:	6a42                	ld	s4,16(sp)
    22c0:	6aa2                	ld	s5,8(sp)
    22c2:	6b02                	ld	s6,0(sp)
    22c4:	a03d                	j	22f2 <malloc+0xdc>
    22c6:	74a2                	ld	s1,40(sp)
    22c8:	6a42                	ld	s4,16(sp)
    22ca:	6aa2                	ld	s5,8(sp)
    22cc:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    22ce:	fae90fe3          	beq	s2,a4,228c <malloc+0x76>
        p->s.size -= nunits;
    22d2:	4137073b          	subw	a4,a4,s3
    22d6:	c798                	sw	a4,8(a5)
        p += p->s.size;
    22d8:	02071693          	slli	a3,a4,0x20
    22dc:	01c6d713          	srli	a4,a3,0x1c
    22e0:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    22e2:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    22e6:	00002717          	auipc	a4,0x2
    22ea:	d0a73d23          	sd	a0,-742(a4) # 4000 <freep>
      return (void *)(p + 1);
    22ee:	01078513          	addi	a0,a5,16
  }
}
    22f2:	70e2                	ld	ra,56(sp)
    22f4:	7442                	ld	s0,48(sp)
    22f6:	7902                	ld	s2,32(sp)
    22f8:	69e2                	ld	s3,24(sp)
    22fa:	6121                	addi	sp,sp,64
    22fc:	8082                	ret
    22fe:	74a2                	ld	s1,40(sp)
    2300:	6a42                	ld	s4,16(sp)
    2302:	6aa2                	ld	s5,8(sp)
    2304:	6b02                	ld	s6,0(sp)
    2306:	b7f5                	j	22f2 <malloc+0xdc>
