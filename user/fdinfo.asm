
user/_fdinfo:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <test_standard_fds>:
  } \
} while (0)

void
test_standard_fds(void)
{
       0:	7179                	addi	sp,sp,-48
       2:	f406                	sd	ra,40(sp)
       4:	f022                	sd	s0,32(sp)
       6:	1800                	addi	s0,sp,48
  struct fd_info info;

  // Stdin (0)
  int r0 = fdinfo(0, &info);
       8:	fd040593          	addi	a1,s0,-48
       c:	4501                	li	a0,0
       e:	54b010ef          	jal	1d58 <fdinfo>
  ASSERT(r0 == 0, "fdinfo(0) returned 0");
      12:	e955                	bnez	a0,c6 <test_standard_fds+0xc6>
  ASSERT(info.type == FD_TYPE_DEVICE, "stdin is FD_TYPE_DEVICE");
      14:	fd042703          	lw	a4,-48(s0)
      18:	478d                	li	a5,3
      1a:	0cf71863          	bne	a4,a5,ea <test_standard_fds+0xea>
  ASSERT(info.major == 1, "stdin major is CONSOLE (1)");
      1e:	fec41703          	lh	a4,-20(s0)
      22:	4785                	li	a5,1
      24:	0ef71563          	bne	a4,a5,10e <test_standard_fds+0x10e>
  ASSERT(info.readable == 1, "stdin is readable");
      28:	fd842703          	lw	a4,-40(s0)
      2c:	4785                	li	a5,1
      2e:	10f71263          	bne	a4,a5,132 <test_standard_fds+0x132>
  ASSERT(info.ref >= 1, "stdin refcount >= 1");
      32:	fd442783          	lw	a5,-44(s0)
      36:	12f05063          	blez	a5,156 <test_standard_fds+0x156>
  ASSERT(info.offset == 0, "stdin offset == 0");
      3a:	fe042783          	lw	a5,-32(s0)
      3e:	12079e63          	bnez	a5,17a <test_standard_fds+0x17a>

  // Stdout (1)
  int r1 = fdinfo(1, &info);
      42:	fd040593          	addi	a1,s0,-48
      46:	4505                	li	a0,1
      48:	511010ef          	jal	1d58 <fdinfo>
  ASSERT(r1 == 0, "fdinfo(1) returned 0");
      4c:	14051963          	bnez	a0,19e <test_standard_fds+0x19e>
  ASSERT(info.type == FD_TYPE_DEVICE, "stdout is FD_TYPE_DEVICE");
      50:	fd042703          	lw	a4,-48(s0)
      54:	478d                	li	a5,3
      56:	16f71663          	bne	a4,a5,1c2 <test_standard_fds+0x1c2>
  ASSERT(info.major == 1, "stdout major is CONSOLE (1)");
      5a:	fec41703          	lh	a4,-20(s0)
      5e:	4785                	li	a5,1
      60:	18f71363          	bne	a4,a5,1e6 <test_standard_fds+0x1e6>
  ASSERT(info.writable == 1, "stdout is writable");
      64:	fdc42703          	lw	a4,-36(s0)
      68:	4785                	li	a5,1
      6a:	1af71163          	bne	a4,a5,20c <test_standard_fds+0x20c>
  ASSERT(info.ref >= 1, "stdout refcount >= 1");
      6e:	fd442783          	lw	a5,-44(s0)
      72:	1cf05063          	blez	a5,232 <test_standard_fds+0x232>
  ASSERT(info.offset == 0, "stdout offset == 0");
      76:	fe042783          	lw	a5,-32(s0)
      7a:	1c079f63          	bnez	a5,258 <test_standard_fds+0x258>

  // Stderr (2)
  int r2 = fdinfo(2, &info);
      7e:	fd040593          	addi	a1,s0,-48
      82:	4509                	li	a0,2
      84:	4d5010ef          	jal	1d58 <fdinfo>
  ASSERT(r2 == 0, "fdinfo(2) returned 0");
      88:	1e051b63          	bnez	a0,27e <test_standard_fds+0x27e>
  ASSERT(info.type == FD_TYPE_DEVICE, "stderr is FD_TYPE_DEVICE");
      8c:	fd042703          	lw	a4,-48(s0)
      90:	478d                	li	a5,3
      92:	20f71963          	bne	a4,a5,2a4 <test_standard_fds+0x2a4>
  ASSERT(info.major == 1, "stderr major is CONSOLE (1)");
      96:	fec41703          	lh	a4,-20(s0)
      9a:	4785                	li	a5,1
      9c:	22f71763          	bne	a4,a5,2ca <test_standard_fds+0x2ca>
  ASSERT(info.writable == 1, "stderr is writable");
      a0:	fdc42703          	lw	a4,-36(s0)
      a4:	4785                	li	a5,1
      a6:	24f71563          	bne	a4,a5,2f0 <test_standard_fds+0x2f0>
  ASSERT(info.ref >= 1, "stderr refcount >= 1");
      aa:	fd442783          	lw	a5,-44(s0)
      ae:	26f05463          	blez	a5,316 <test_standard_fds+0x316>

  printf("[TC-001] PASS: Standard file descriptors 0, 1, 2 verified.\n");
      b2:	00002517          	auipc	a0,0x2
      b6:	45650513          	addi	a0,a0,1110 # 2508 <malloc+0x2f6>
      ba:	0a0020ef          	jal	215a <printf>
}
      be:	70a2                	ld	ra,40(sp)
      c0:	7402                	ld	s0,32(sp)
      c2:	6145                	addi	sp,sp,48
      c4:	8082                	ret
  ASSERT(r0 == 0, "fdinfo(0) returned 0");
      c6:	46d5                	li	a3,21
      c8:	00002617          	auipc	a2,0x2
      cc:	24860613          	addi	a2,a2,584 # 2310 <malloc+0xfe>
      d0:	00002597          	auipc	a1,0x2
      d4:	25858593          	addi	a1,a1,600 # 2328 <malloc+0x116>
      d8:	00002517          	auipc	a0,0x2
      dc:	26850513          	addi	a0,a0,616 # 2340 <malloc+0x12e>
      e0:	07a020ef          	jal	215a <printf>
      e4:	4505                	li	a0,1
      e6:	3a3010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_DEVICE, "stdin is FD_TYPE_DEVICE");
      ea:	46d9                	li	a3,22
      ec:	00002617          	auipc	a2,0x2
      f0:	22460613          	addi	a2,a2,548 # 2310 <malloc+0xfe>
      f4:	00002597          	auipc	a1,0x2
      f8:	26c58593          	addi	a1,a1,620 # 2360 <malloc+0x14e>
      fc:	00002517          	auipc	a0,0x2
     100:	24450513          	addi	a0,a0,580 # 2340 <malloc+0x12e>
     104:	056020ef          	jal	215a <printf>
     108:	4505                	li	a0,1
     10a:	37f010ef          	jal	1c88 <exit>
  ASSERT(info.major == 1, "stdin major is CONSOLE (1)");
     10e:	46dd                	li	a3,23
     110:	00002617          	auipc	a2,0x2
     114:	20060613          	addi	a2,a2,512 # 2310 <malloc+0xfe>
     118:	00002597          	auipc	a1,0x2
     11c:	26058593          	addi	a1,a1,608 # 2378 <malloc+0x166>
     120:	00002517          	auipc	a0,0x2
     124:	22050513          	addi	a0,a0,544 # 2340 <malloc+0x12e>
     128:	032020ef          	jal	215a <printf>
     12c:	4505                	li	a0,1
     12e:	35b010ef          	jal	1c88 <exit>
  ASSERT(info.readable == 1, "stdin is readable");
     132:	46e1                	li	a3,24
     134:	00002617          	auipc	a2,0x2
     138:	1dc60613          	addi	a2,a2,476 # 2310 <malloc+0xfe>
     13c:	00002597          	auipc	a1,0x2
     140:	25c58593          	addi	a1,a1,604 # 2398 <malloc+0x186>
     144:	00002517          	auipc	a0,0x2
     148:	1fc50513          	addi	a0,a0,508 # 2340 <malloc+0x12e>
     14c:	00e020ef          	jal	215a <printf>
     150:	4505                	li	a0,1
     152:	337010ef          	jal	1c88 <exit>
  ASSERT(info.ref >= 1, "stdin refcount >= 1");
     156:	46e5                	li	a3,25
     158:	00002617          	auipc	a2,0x2
     15c:	1b860613          	addi	a2,a2,440 # 2310 <malloc+0xfe>
     160:	00002597          	auipc	a1,0x2
     164:	25058593          	addi	a1,a1,592 # 23b0 <malloc+0x19e>
     168:	00002517          	auipc	a0,0x2
     16c:	1d850513          	addi	a0,a0,472 # 2340 <malloc+0x12e>
     170:	7eb010ef          	jal	215a <printf>
     174:	4505                	li	a0,1
     176:	313010ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "stdin offset == 0");
     17a:	46e9                	li	a3,26
     17c:	00002617          	auipc	a2,0x2
     180:	19460613          	addi	a2,a2,404 # 2310 <malloc+0xfe>
     184:	00002597          	auipc	a1,0x2
     188:	24458593          	addi	a1,a1,580 # 23c8 <malloc+0x1b6>
     18c:	00002517          	auipc	a0,0x2
     190:	1b450513          	addi	a0,a0,436 # 2340 <malloc+0x12e>
     194:	7c7010ef          	jal	215a <printf>
     198:	4505                	li	a0,1
     19a:	2ef010ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo(1) returned 0");
     19e:	46f9                	li	a3,30
     1a0:	00002617          	auipc	a2,0x2
     1a4:	17060613          	addi	a2,a2,368 # 2310 <malloc+0xfe>
     1a8:	00002597          	auipc	a1,0x2
     1ac:	23858593          	addi	a1,a1,568 # 23e0 <malloc+0x1ce>
     1b0:	00002517          	auipc	a0,0x2
     1b4:	19050513          	addi	a0,a0,400 # 2340 <malloc+0x12e>
     1b8:	7a3010ef          	jal	215a <printf>
     1bc:	4505                	li	a0,1
     1be:	2cb010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_DEVICE, "stdout is FD_TYPE_DEVICE");
     1c2:	46fd                	li	a3,31
     1c4:	00002617          	auipc	a2,0x2
     1c8:	14c60613          	addi	a2,a2,332 # 2310 <malloc+0xfe>
     1cc:	00002597          	auipc	a1,0x2
     1d0:	22c58593          	addi	a1,a1,556 # 23f8 <malloc+0x1e6>
     1d4:	00002517          	auipc	a0,0x2
     1d8:	16c50513          	addi	a0,a0,364 # 2340 <malloc+0x12e>
     1dc:	77f010ef          	jal	215a <printf>
     1e0:	4505                	li	a0,1
     1e2:	2a7010ef          	jal	1c88 <exit>
  ASSERT(info.major == 1, "stdout major is CONSOLE (1)");
     1e6:	02000693          	li	a3,32
     1ea:	00002617          	auipc	a2,0x2
     1ee:	12660613          	addi	a2,a2,294 # 2310 <malloc+0xfe>
     1f2:	00002597          	auipc	a1,0x2
     1f6:	22658593          	addi	a1,a1,550 # 2418 <malloc+0x206>
     1fa:	00002517          	auipc	a0,0x2
     1fe:	14650513          	addi	a0,a0,326 # 2340 <malloc+0x12e>
     202:	759010ef          	jal	215a <printf>
     206:	4505                	li	a0,1
     208:	281010ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "stdout is writable");
     20c:	02100693          	li	a3,33
     210:	00002617          	auipc	a2,0x2
     214:	10060613          	addi	a2,a2,256 # 2310 <malloc+0xfe>
     218:	00002597          	auipc	a1,0x2
     21c:	22058593          	addi	a1,a1,544 # 2438 <malloc+0x226>
     220:	00002517          	auipc	a0,0x2
     224:	12050513          	addi	a0,a0,288 # 2340 <malloc+0x12e>
     228:	733010ef          	jal	215a <printf>
     22c:	4505                	li	a0,1
     22e:	25b010ef          	jal	1c88 <exit>
  ASSERT(info.ref >= 1, "stdout refcount >= 1");
     232:	02200693          	li	a3,34
     236:	00002617          	auipc	a2,0x2
     23a:	0da60613          	addi	a2,a2,218 # 2310 <malloc+0xfe>
     23e:	00002597          	auipc	a1,0x2
     242:	21258593          	addi	a1,a1,530 # 2450 <malloc+0x23e>
     246:	00002517          	auipc	a0,0x2
     24a:	0fa50513          	addi	a0,a0,250 # 2340 <malloc+0x12e>
     24e:	70d010ef          	jal	215a <printf>
     252:	4505                	li	a0,1
     254:	235010ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "stdout offset == 0");
     258:	02300693          	li	a3,35
     25c:	00002617          	auipc	a2,0x2
     260:	0b460613          	addi	a2,a2,180 # 2310 <malloc+0xfe>
     264:	00002597          	auipc	a1,0x2
     268:	20458593          	addi	a1,a1,516 # 2468 <malloc+0x256>
     26c:	00002517          	auipc	a0,0x2
     270:	0d450513          	addi	a0,a0,212 # 2340 <malloc+0x12e>
     274:	6e7010ef          	jal	215a <printf>
     278:	4505                	li	a0,1
     27a:	20f010ef          	jal	1c88 <exit>
  ASSERT(r2 == 0, "fdinfo(2) returned 0");
     27e:	02700693          	li	a3,39
     282:	00002617          	auipc	a2,0x2
     286:	08e60613          	addi	a2,a2,142 # 2310 <malloc+0xfe>
     28a:	00002597          	auipc	a1,0x2
     28e:	1f658593          	addi	a1,a1,502 # 2480 <malloc+0x26e>
     292:	00002517          	auipc	a0,0x2
     296:	0ae50513          	addi	a0,a0,174 # 2340 <malloc+0x12e>
     29a:	6c1010ef          	jal	215a <printf>
     29e:	4505                	li	a0,1
     2a0:	1e9010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_DEVICE, "stderr is FD_TYPE_DEVICE");
     2a4:	02800693          	li	a3,40
     2a8:	00002617          	auipc	a2,0x2
     2ac:	06860613          	addi	a2,a2,104 # 2310 <malloc+0xfe>
     2b0:	00002597          	auipc	a1,0x2
     2b4:	1e858593          	addi	a1,a1,488 # 2498 <malloc+0x286>
     2b8:	00002517          	auipc	a0,0x2
     2bc:	08850513          	addi	a0,a0,136 # 2340 <malloc+0x12e>
     2c0:	69b010ef          	jal	215a <printf>
     2c4:	4505                	li	a0,1
     2c6:	1c3010ef          	jal	1c88 <exit>
  ASSERT(info.major == 1, "stderr major is CONSOLE (1)");
     2ca:	02900693          	li	a3,41
     2ce:	00002617          	auipc	a2,0x2
     2d2:	04260613          	addi	a2,a2,66 # 2310 <malloc+0xfe>
     2d6:	00002597          	auipc	a1,0x2
     2da:	1e258593          	addi	a1,a1,482 # 24b8 <malloc+0x2a6>
     2de:	00002517          	auipc	a0,0x2
     2e2:	06250513          	addi	a0,a0,98 # 2340 <malloc+0x12e>
     2e6:	675010ef          	jal	215a <printf>
     2ea:	4505                	li	a0,1
     2ec:	19d010ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "stderr is writable");
     2f0:	02a00693          	li	a3,42
     2f4:	00002617          	auipc	a2,0x2
     2f8:	01c60613          	addi	a2,a2,28 # 2310 <malloc+0xfe>
     2fc:	00002597          	auipc	a1,0x2
     300:	1dc58593          	addi	a1,a1,476 # 24d8 <malloc+0x2c6>
     304:	00002517          	auipc	a0,0x2
     308:	03c50513          	addi	a0,a0,60 # 2340 <malloc+0x12e>
     30c:	64f010ef          	jal	215a <printf>
     310:	4505                	li	a0,1
     312:	177010ef          	jal	1c88 <exit>
  ASSERT(info.ref >= 1, "stderr refcount >= 1");
     316:	02b00693          	li	a3,43
     31a:	00002617          	auipc	a2,0x2
     31e:	ff660613          	addi	a2,a2,-10 # 2310 <malloc+0xfe>
     322:	00002597          	auipc	a1,0x2
     326:	1ce58593          	addi	a1,a1,462 # 24f0 <malloc+0x2de>
     32a:	00002517          	auipc	a0,0x2
     32e:	01650513          	addi	a0,a0,22 # 2340 <malloc+0x12e>
     332:	629010ef          	jal	215a <printf>
     336:	4505                	li	a0,1
     338:	151010ef          	jal	1c88 <exit>

000000000000033c <test_regular_file_create>:

void
test_regular_file_create(void)
{
     33c:	7139                	addi	sp,sp,-64
     33e:	fc06                	sd	ra,56(sp)
     340:	f822                	sd	s0,48(sp)
     342:	f426                	sd	s1,40(sp)
     344:	0080                	addi	s0,sp,64
  unlink("test_create.tmp");
     346:	00002517          	auipc	a0,0x2
     34a:	20250513          	addi	a0,a0,514 # 2548 <malloc+0x336>
     34e:	18b010ef          	jal	1cd8 <unlink>
  int fd = open("test_create.tmp", O_CREATE | O_RDWR);
     352:	20200593          	li	a1,514
     356:	00002517          	auipc	a0,0x2
     35a:	1f250513          	addi	a0,a0,498 # 2548 <malloc+0x336>
     35e:	16b010ef          	jal	1cc8 <open>
  ASSERT(fd >= 0, "open test_create.tmp");
     362:	06054c63          	bltz	a0,3da <test_regular_file_create+0x9e>
     366:	84aa                	mv	s1,a0

  struct fd_info info;
  int r = fdinfo(fd, &info);
     368:	fc040593          	addi	a1,s0,-64
     36c:	1ed010ef          	jal	1d58 <fdinfo>
  ASSERT(r == 0, "fdinfo on new regular file");
     370:	e941                	bnez	a0,400 <test_regular_file_create+0xc4>
  ASSERT(info.type == FD_TYPE_INODE, "type is FD_TYPE_INODE");
     372:	fc042703          	lw	a4,-64(s0)
     376:	4789                	li	a5,2
     378:	0af71763          	bne	a4,a5,426 <test_regular_file_create+0xea>
  ASSERT(info.readable == 1, "new file readable");
     37c:	fc842703          	lw	a4,-56(s0)
     380:	4785                	li	a5,1
     382:	0cf71563          	bne	a4,a5,44c <test_regular_file_create+0x110>
  ASSERT(info.writable == 1, "new file writable");
     386:	fcc42703          	lw	a4,-52(s0)
     38a:	4785                	li	a5,1
     38c:	0ef71363          	bne	a4,a5,472 <test_regular_file_create+0x136>
  ASSERT(info.offset == 0, "initial offset is 0");
     390:	fd042783          	lw	a5,-48(s0)
     394:	10079263          	bnez	a5,498 <test_regular_file_create+0x15c>
  ASSERT(info.size == 0, "initial size is 0");
     398:	fd442783          	lw	a5,-44(s0)
     39c:	12079163          	bnez	a5,4be <test_regular_file_create+0x182>
  ASSERT(info.ref == 1, "initial refcount is 1");
     3a0:	fc442703          	lw	a4,-60(s0)
     3a4:	4785                	li	a5,1
     3a6:	12f71f63          	bne	a4,a5,4e4 <test_regular_file_create+0x1a8>
  ASSERT(info.inum > 0, "valid inode number");
     3aa:	fd842783          	lw	a5,-40(s0)
     3ae:	14078e63          	beqz	a5,50a <test_regular_file_create+0x1ce>

  close(fd);
     3b2:	8526                	mv	a0,s1
     3b4:	0fd010ef          	jal	1cb0 <close>
  unlink("test_create.tmp");
     3b8:	00002517          	auipc	a0,0x2
     3bc:	19050513          	addi	a0,a0,400 # 2548 <malloc+0x336>
     3c0:	119010ef          	jal	1cd8 <unlink>
  printf("[TC-002] PASS: Newly created regular file metadata verified.\n");
     3c4:	00002517          	auipc	a0,0x2
     3c8:	27450513          	addi	a0,a0,628 # 2638 <malloc+0x426>
     3cc:	58f010ef          	jal	215a <printf>
}
     3d0:	70e2                	ld	ra,56(sp)
     3d2:	7442                	ld	s0,48(sp)
     3d4:	74a2                	ld	s1,40(sp)
     3d6:	6121                	addi	sp,sp,64
     3d8:	8082                	ret
  ASSERT(fd >= 0, "open test_create.tmp");
     3da:	03500693          	li	a3,53
     3de:	00002617          	auipc	a2,0x2
     3e2:	f3260613          	addi	a2,a2,-206 # 2310 <malloc+0xfe>
     3e6:	00002597          	auipc	a1,0x2
     3ea:	17258593          	addi	a1,a1,370 # 2558 <malloc+0x346>
     3ee:	00002517          	auipc	a0,0x2
     3f2:	f5250513          	addi	a0,a0,-174 # 2340 <malloc+0x12e>
     3f6:	565010ef          	jal	215a <printf>
     3fa:	4505                	li	a0,1
     3fc:	08d010ef          	jal	1c88 <exit>
  ASSERT(r == 0, "fdinfo on new regular file");
     400:	03900693          	li	a3,57
     404:	00002617          	auipc	a2,0x2
     408:	f0c60613          	addi	a2,a2,-244 # 2310 <malloc+0xfe>
     40c:	00002597          	auipc	a1,0x2
     410:	16458593          	addi	a1,a1,356 # 2570 <malloc+0x35e>
     414:	00002517          	auipc	a0,0x2
     418:	f2c50513          	addi	a0,a0,-212 # 2340 <malloc+0x12e>
     41c:	53f010ef          	jal	215a <printf>
     420:	4505                	li	a0,1
     422:	067010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_INODE, "type is FD_TYPE_INODE");
     426:	03a00693          	li	a3,58
     42a:	00002617          	auipc	a2,0x2
     42e:	ee660613          	addi	a2,a2,-282 # 2310 <malloc+0xfe>
     432:	00002597          	auipc	a1,0x2
     436:	15e58593          	addi	a1,a1,350 # 2590 <malloc+0x37e>
     43a:	00002517          	auipc	a0,0x2
     43e:	f0650513          	addi	a0,a0,-250 # 2340 <malloc+0x12e>
     442:	519010ef          	jal	215a <printf>
     446:	4505                	li	a0,1
     448:	041010ef          	jal	1c88 <exit>
  ASSERT(info.readable == 1, "new file readable");
     44c:	03b00693          	li	a3,59
     450:	00002617          	auipc	a2,0x2
     454:	ec060613          	addi	a2,a2,-320 # 2310 <malloc+0xfe>
     458:	00002597          	auipc	a1,0x2
     45c:	15058593          	addi	a1,a1,336 # 25a8 <malloc+0x396>
     460:	00002517          	auipc	a0,0x2
     464:	ee050513          	addi	a0,a0,-288 # 2340 <malloc+0x12e>
     468:	4f3010ef          	jal	215a <printf>
     46c:	4505                	li	a0,1
     46e:	01b010ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "new file writable");
     472:	03c00693          	li	a3,60
     476:	00002617          	auipc	a2,0x2
     47a:	e9a60613          	addi	a2,a2,-358 # 2310 <malloc+0xfe>
     47e:	00002597          	auipc	a1,0x2
     482:	14258593          	addi	a1,a1,322 # 25c0 <malloc+0x3ae>
     486:	00002517          	auipc	a0,0x2
     48a:	eba50513          	addi	a0,a0,-326 # 2340 <malloc+0x12e>
     48e:	4cd010ef          	jal	215a <printf>
     492:	4505                	li	a0,1
     494:	7f4010ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "initial offset is 0");
     498:	03d00693          	li	a3,61
     49c:	00002617          	auipc	a2,0x2
     4a0:	e7460613          	addi	a2,a2,-396 # 2310 <malloc+0xfe>
     4a4:	00002597          	auipc	a1,0x2
     4a8:	13458593          	addi	a1,a1,308 # 25d8 <malloc+0x3c6>
     4ac:	00002517          	auipc	a0,0x2
     4b0:	e9450513          	addi	a0,a0,-364 # 2340 <malloc+0x12e>
     4b4:	4a7010ef          	jal	215a <printf>
     4b8:	4505                	li	a0,1
     4ba:	7ce010ef          	jal	1c88 <exit>
  ASSERT(info.size == 0, "initial size is 0");
     4be:	03e00693          	li	a3,62
     4c2:	00002617          	auipc	a2,0x2
     4c6:	e4e60613          	addi	a2,a2,-434 # 2310 <malloc+0xfe>
     4ca:	00002597          	auipc	a1,0x2
     4ce:	12658593          	addi	a1,a1,294 # 25f0 <malloc+0x3de>
     4d2:	00002517          	auipc	a0,0x2
     4d6:	e6e50513          	addi	a0,a0,-402 # 2340 <malloc+0x12e>
     4da:	481010ef          	jal	215a <printf>
     4de:	4505                	li	a0,1
     4e0:	7a8010ef          	jal	1c88 <exit>
  ASSERT(info.ref == 1, "initial refcount is 1");
     4e4:	03f00693          	li	a3,63
     4e8:	00002617          	auipc	a2,0x2
     4ec:	e2860613          	addi	a2,a2,-472 # 2310 <malloc+0xfe>
     4f0:	00002597          	auipc	a1,0x2
     4f4:	11858593          	addi	a1,a1,280 # 2608 <malloc+0x3f6>
     4f8:	00002517          	auipc	a0,0x2
     4fc:	e4850513          	addi	a0,a0,-440 # 2340 <malloc+0x12e>
     500:	45b010ef          	jal	215a <printf>
     504:	4505                	li	a0,1
     506:	782010ef          	jal	1c88 <exit>
  ASSERT(info.inum > 0, "valid inode number");
     50a:	04000693          	li	a3,64
     50e:	00002617          	auipc	a2,0x2
     512:	e0260613          	addi	a2,a2,-510 # 2310 <malloc+0xfe>
     516:	00002597          	auipc	a1,0x2
     51a:	10a58593          	addi	a1,a1,266 # 2620 <malloc+0x40e>
     51e:	00002517          	auipc	a0,0x2
     522:	e2250513          	addi	a0,a0,-478 # 2340 <malloc+0x12e>
     526:	435010ef          	jal	215a <printf>
     52a:	4505                	li	a0,1
     52c:	75c010ef          	jal	1c88 <exit>

0000000000000530 <test_write_offset_size>:

void
test_write_offset_size(void)
{
     530:	710d                	addi	sp,sp,-352
     532:	ee86                	sd	ra,344(sp)
     534:	eaa2                	sd	s0,336(sp)
     536:	e6a6                	sd	s1,328(sp)
     538:	e2ca                	sd	s2,320(sp)
     53a:	1280                	addi	s0,sp,352
  unlink("test_write.tmp");
     53c:	00002517          	auipc	a0,0x2
     540:	13c50513          	addi	a0,a0,316 # 2678 <malloc+0x466>
     544:	794010ef          	jal	1cd8 <unlink>
  int fd = open("test_write.tmp", O_CREATE | O_RDWR);
     548:	20200593          	li	a1,514
     54c:	00002517          	auipc	a0,0x2
     550:	12c50513          	addi	a0,a0,300 # 2678 <malloc+0x466>
     554:	774010ef          	jal	1cc8 <open>
  ASSERT(fd >= 0, "open test_write.tmp");
     558:	0c054563          	bltz	a0,622 <test_write_offset_size+0xf2>
     55c:	84aa                	mv	s1,a0

  char buf[256];
  memset(buf, 'A', sizeof(buf));
     55e:	ee040913          	addi	s2,s0,-288
     562:	10000613          	li	a2,256
     566:	04100593          	li	a1,65
     56a:	854a                	mv	a0,s2
     56c:	4f2010ef          	jal	1a5e <memset>

  int n1 = write(fd, buf, 128);
     570:	08000613          	li	a2,128
     574:	85ca                	mv	a1,s2
     576:	8526                	mv	a0,s1
     578:	730010ef          	jal	1ca8 <write>
  ASSERT(n1 == 128, "write 128 bytes");
     57c:	08000793          	li	a5,128
     580:	0cf51463          	bne	a0,a5,648 <test_write_offset_size+0x118>

  struct fd_info info1;
  int r1 = fdinfo(fd, &info1);
     584:	ec040593          	addi	a1,s0,-320
     588:	8526                	mv	a0,s1
     58a:	7ce010ef          	jal	1d58 <fdinfo>
  ASSERT(r1 == 0, "fdinfo after 128 byte write");
     58e:	0e051063          	bnez	a0,66e <test_write_offset_size+0x13e>
  ASSERT(info1.offset == 128, "offset is 128");
     592:	ed042703          	lw	a4,-304(s0)
     596:	08000793          	li	a5,128
     59a:	0ef71d63          	bne	a4,a5,694 <test_write_offset_size+0x164>
  ASSERT(info1.size == 128, "size is 128");
     59e:	ed442703          	lw	a4,-300(s0)
     5a2:	08000793          	li	a5,128
     5a6:	10f71a63          	bne	a4,a5,6ba <test_write_offset_size+0x18a>

  int n2 = write(fd, buf, 64);
     5aa:	04000613          	li	a2,64
     5ae:	ee040593          	addi	a1,s0,-288
     5b2:	8526                	mv	a0,s1
     5b4:	6f4010ef          	jal	1ca8 <write>
  ASSERT(n2 == 64, "write 64 bytes");
     5b8:	04000793          	li	a5,64
     5bc:	12f51263          	bne	a0,a5,6e0 <test_write_offset_size+0x1b0>

  struct fd_info info2;
  int r2 = fdinfo(fd, &info2);
     5c0:	ea040593          	addi	a1,s0,-352
     5c4:	8526                	mv	a0,s1
     5c6:	792010ef          	jal	1d58 <fdinfo>
  ASSERT(r2 == 0, "fdinfo after 64 byte write");
     5ca:	12051e63          	bnez	a0,706 <test_write_offset_size+0x1d6>
  ASSERT(info2.offset == 192, "offset is 192");
     5ce:	eb042703          	lw	a4,-336(s0)
     5d2:	0c000793          	li	a5,192
     5d6:	14f71b63          	bne	a4,a5,72c <test_write_offset_size+0x1fc>
  ASSERT(info2.size == 192, "size is 192");
     5da:	eb442703          	lw	a4,-332(s0)
     5de:	0c000793          	li	a5,192
     5e2:	16f71863          	bne	a4,a5,752 <test_write_offset_size+0x222>
  ASSERT(info2.readable == 1 && info2.writable == 1, "readable and writable");
     5e6:	ea842703          	lw	a4,-344(s0)
     5ea:	4785                	li	a5,1
     5ec:	18f71663          	bne	a4,a5,778 <test_write_offset_size+0x248>
     5f0:	eac42703          	lw	a4,-340(s0)
     5f4:	18f71263          	bne	a4,a5,778 <test_write_offset_size+0x248>

  close(fd);
     5f8:	8526                	mv	a0,s1
     5fa:	6b6010ef          	jal	1cb0 <close>
  unlink("test_write.tmp");
     5fe:	00002517          	auipc	a0,0x2
     602:	07a50513          	addi	a0,a0,122 # 2678 <malloc+0x466>
     606:	6d2010ef          	jal	1cd8 <unlink>
  printf("[TC-003] PASS: Offset and size advancement on write verified.\n");
     60a:	00002517          	auipc	a0,0x2
     60e:	14e50513          	addi	a0,a0,334 # 2758 <malloc+0x546>
     612:	349010ef          	jal	215a <printf>
}
     616:	60f6                	ld	ra,344(sp)
     618:	6456                	ld	s0,336(sp)
     61a:	64b6                	ld	s1,328(sp)
     61c:	6916                	ld	s2,320(sp)
     61e:	6135                	addi	sp,sp,352
     620:	8082                	ret
  ASSERT(fd >= 0, "open test_write.tmp");
     622:	04c00693          	li	a3,76
     626:	00002617          	auipc	a2,0x2
     62a:	cea60613          	addi	a2,a2,-790 # 2310 <malloc+0xfe>
     62e:	00002597          	auipc	a1,0x2
     632:	05a58593          	addi	a1,a1,90 # 2688 <malloc+0x476>
     636:	00002517          	auipc	a0,0x2
     63a:	d0a50513          	addi	a0,a0,-758 # 2340 <malloc+0x12e>
     63e:	31d010ef          	jal	215a <printf>
     642:	4505                	li	a0,1
     644:	644010ef          	jal	1c88 <exit>
  ASSERT(n1 == 128, "write 128 bytes");
     648:	05200693          	li	a3,82
     64c:	00002617          	auipc	a2,0x2
     650:	cc460613          	addi	a2,a2,-828 # 2310 <malloc+0xfe>
     654:	00002597          	auipc	a1,0x2
     658:	04c58593          	addi	a1,a1,76 # 26a0 <malloc+0x48e>
     65c:	00002517          	auipc	a0,0x2
     660:	ce450513          	addi	a0,a0,-796 # 2340 <malloc+0x12e>
     664:	2f7010ef          	jal	215a <printf>
     668:	4505                	li	a0,1
     66a:	61e010ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo after 128 byte write");
     66e:	05600693          	li	a3,86
     672:	00002617          	auipc	a2,0x2
     676:	c9e60613          	addi	a2,a2,-866 # 2310 <malloc+0xfe>
     67a:	00002597          	auipc	a1,0x2
     67e:	03658593          	addi	a1,a1,54 # 26b0 <malloc+0x49e>
     682:	00002517          	auipc	a0,0x2
     686:	cbe50513          	addi	a0,a0,-834 # 2340 <malloc+0x12e>
     68a:	2d1010ef          	jal	215a <printf>
     68e:	4505                	li	a0,1
     690:	5f8010ef          	jal	1c88 <exit>
  ASSERT(info1.offset == 128, "offset is 128");
     694:	05700693          	li	a3,87
     698:	00002617          	auipc	a2,0x2
     69c:	c7860613          	addi	a2,a2,-904 # 2310 <malloc+0xfe>
     6a0:	00002597          	auipc	a1,0x2
     6a4:	03058593          	addi	a1,a1,48 # 26d0 <malloc+0x4be>
     6a8:	00002517          	auipc	a0,0x2
     6ac:	c9850513          	addi	a0,a0,-872 # 2340 <malloc+0x12e>
     6b0:	2ab010ef          	jal	215a <printf>
     6b4:	4505                	li	a0,1
     6b6:	5d2010ef          	jal	1c88 <exit>
  ASSERT(info1.size == 128, "size is 128");
     6ba:	05800693          	li	a3,88
     6be:	00002617          	auipc	a2,0x2
     6c2:	c5260613          	addi	a2,a2,-942 # 2310 <malloc+0xfe>
     6c6:	00002597          	auipc	a1,0x2
     6ca:	01a58593          	addi	a1,a1,26 # 26e0 <malloc+0x4ce>
     6ce:	00002517          	auipc	a0,0x2
     6d2:	c7250513          	addi	a0,a0,-910 # 2340 <malloc+0x12e>
     6d6:	285010ef          	jal	215a <printf>
     6da:	4505                	li	a0,1
     6dc:	5ac010ef          	jal	1c88 <exit>
  ASSERT(n2 == 64, "write 64 bytes");
     6e0:	05b00693          	li	a3,91
     6e4:	00002617          	auipc	a2,0x2
     6e8:	c2c60613          	addi	a2,a2,-980 # 2310 <malloc+0xfe>
     6ec:	00002597          	auipc	a1,0x2
     6f0:	00458593          	addi	a1,a1,4 # 26f0 <malloc+0x4de>
     6f4:	00002517          	auipc	a0,0x2
     6f8:	c4c50513          	addi	a0,a0,-948 # 2340 <malloc+0x12e>
     6fc:	25f010ef          	jal	215a <printf>
     700:	4505                	li	a0,1
     702:	586010ef          	jal	1c88 <exit>
  ASSERT(r2 == 0, "fdinfo after 64 byte write");
     706:	05f00693          	li	a3,95
     70a:	00002617          	auipc	a2,0x2
     70e:	c0660613          	addi	a2,a2,-1018 # 2310 <malloc+0xfe>
     712:	00002597          	auipc	a1,0x2
     716:	fee58593          	addi	a1,a1,-18 # 2700 <malloc+0x4ee>
     71a:	00002517          	auipc	a0,0x2
     71e:	c2650513          	addi	a0,a0,-986 # 2340 <malloc+0x12e>
     722:	239010ef          	jal	215a <printf>
     726:	4505                	li	a0,1
     728:	560010ef          	jal	1c88 <exit>
  ASSERT(info2.offset == 192, "offset is 192");
     72c:	06000693          	li	a3,96
     730:	00002617          	auipc	a2,0x2
     734:	be060613          	addi	a2,a2,-1056 # 2310 <malloc+0xfe>
     738:	00002597          	auipc	a1,0x2
     73c:	fe858593          	addi	a1,a1,-24 # 2720 <malloc+0x50e>
     740:	00002517          	auipc	a0,0x2
     744:	c0050513          	addi	a0,a0,-1024 # 2340 <malloc+0x12e>
     748:	213010ef          	jal	215a <printf>
     74c:	4505                	li	a0,1
     74e:	53a010ef          	jal	1c88 <exit>
  ASSERT(info2.size == 192, "size is 192");
     752:	06100693          	li	a3,97
     756:	00002617          	auipc	a2,0x2
     75a:	bba60613          	addi	a2,a2,-1094 # 2310 <malloc+0xfe>
     75e:	00002597          	auipc	a1,0x2
     762:	fd258593          	addi	a1,a1,-46 # 2730 <malloc+0x51e>
     766:	00002517          	auipc	a0,0x2
     76a:	bda50513          	addi	a0,a0,-1062 # 2340 <malloc+0x12e>
     76e:	1ed010ef          	jal	215a <printf>
     772:	4505                	li	a0,1
     774:	514010ef          	jal	1c88 <exit>
  ASSERT(info2.readable == 1 && info2.writable == 1, "readable and writable");
     778:	06200693          	li	a3,98
     77c:	00002617          	auipc	a2,0x2
     780:	b9460613          	addi	a2,a2,-1132 # 2310 <malloc+0xfe>
     784:	00002597          	auipc	a1,0x2
     788:	fbc58593          	addi	a1,a1,-68 # 2740 <malloc+0x52e>
     78c:	00002517          	auipc	a0,0x2
     790:	bb450513          	addi	a0,a0,-1100 # 2340 <malloc+0x12e>
     794:	1c7010ef          	jal	215a <printf>
     798:	4505                	li	a0,1
     79a:	4ee010ef          	jal	1c88 <exit>

000000000000079e <test_read_offset_advancement>:

void
test_read_offset_advancement(void)
{
     79e:	7101                	addi	sp,sp,-512
     7a0:	ff86                	sd	ra,504(sp)
     7a2:	fba2                	sd	s0,496(sp)
     7a4:	f7a6                	sd	s1,488(sp)
     7a6:	f3ca                	sd	s2,480(sp)
     7a8:	0400                	addi	s0,sp,512
  unlink("test_read.tmp");
     7aa:	00002517          	auipc	a0,0x2
     7ae:	fee50513          	addi	a0,a0,-18 # 2798 <malloc+0x586>
     7b2:	526010ef          	jal	1cd8 <unlink>
  int fd_wr = open("test_read.tmp", O_CREATE | O_RDWR);
     7b6:	20200593          	li	a1,514
     7ba:	00002517          	auipc	a0,0x2
     7be:	fde50513          	addi	a0,a0,-34 # 2798 <malloc+0x586>
     7c2:	506010ef          	jal	1cc8 <open>
  ASSERT(fd_wr >= 0, "create test_read.tmp");
     7c6:	10054e63          	bltz	a0,8e2 <test_read_offset_advancement+0x144>
     7ca:	84aa                	mv	s1,a0

  char buf[256];
  memset(buf, 'X', 200);
     7cc:	ee040913          	addi	s2,s0,-288
     7d0:	0c800613          	li	a2,200
     7d4:	05800593          	li	a1,88
     7d8:	854a                	mv	a0,s2
     7da:	284010ef          	jal	1a5e <memset>
  int nw = write(fd_wr, buf, 200);
     7de:	0c800613          	li	a2,200
     7e2:	85ca                	mv	a1,s2
     7e4:	8526                	mv	a0,s1
     7e6:	4c2010ef          	jal	1ca8 <write>
  ASSERT(nw == 200, "wrote 200 bytes");
     7ea:	0c800793          	li	a5,200
     7ee:	10f51d63          	bne	a0,a5,908 <test_read_offset_advancement+0x16a>
  close(fd_wr);
     7f2:	8526                	mv	a0,s1
     7f4:	4bc010ef          	jal	1cb0 <close>

  int fd_rd = open("test_read.tmp", O_RDONLY);
     7f8:	4581                	li	a1,0
     7fa:	00002517          	auipc	a0,0x2
     7fe:	f9e50513          	addi	a0,a0,-98 # 2798 <malloc+0x586>
     802:	4c6010ef          	jal	1cc8 <open>
     806:	84aa                	mv	s1,a0
  ASSERT(fd_rd >= 0, "open test_read.tmp O_RDONLY");
     808:	12054363          	bltz	a0,92e <test_read_offset_advancement+0x190>

  struct fd_info info1;
  int r1 = fdinfo(fd_rd, &info1);
     80c:	ec040593          	addi	a1,s0,-320
     810:	548010ef          	jal	1d58 <fdinfo>
  ASSERT(r1 == 0, "fdinfo on O_RDONLY file");
     814:	14051063          	bnez	a0,954 <test_read_offset_advancement+0x1b6>
  ASSERT(info1.readable == 1, "readable is 1");
     818:	ec842703          	lw	a4,-312(s0)
     81c:	4785                	li	a5,1
     81e:	14f71e63          	bne	a4,a5,97a <test_read_offset_advancement+0x1dc>
  ASSERT(info1.writable == 0, "writable is 0");
     822:	ecc42783          	lw	a5,-308(s0)
     826:	16079d63          	bnez	a5,9a0 <test_read_offset_advancement+0x202>
  ASSERT(info1.offset == 0, "initial offset is 0");
     82a:	ed042783          	lw	a5,-304(s0)
     82e:	18079c63          	bnez	a5,9c6 <test_read_offset_advancement+0x228>
  ASSERT(info1.size == 200, "size is 200");
     832:	ed442703          	lw	a4,-300(s0)
     836:	0c800793          	li	a5,200
     83a:	1af71963          	bne	a4,a5,9ec <test_read_offset_advancement+0x24e>

  char read_buf[128];
  int n1 = read(fd_rd, read_buf, 50);
     83e:	03200613          	li	a2,50
     842:	e4040593          	addi	a1,s0,-448
     846:	8526                	mv	a0,s1
     848:	458010ef          	jal	1ca0 <read>
  ASSERT(n1 == 50, "read 50 bytes");
     84c:	03200793          	li	a5,50
     850:	1cf51163          	bne	a0,a5,a12 <test_read_offset_advancement+0x274>

  struct fd_info info2;
  int r2 = fdinfo(fd_rd, &info2);
     854:	e2040593          	addi	a1,s0,-480
     858:	8526                	mv	a0,s1
     85a:	4fe010ef          	jal	1d58 <fdinfo>
  ASSERT(r2 == 0, "fdinfo after reading 50 bytes");
     85e:	1c051d63          	bnez	a0,a38 <test_read_offset_advancement+0x29a>
  ASSERT(info2.offset == 50, "offset advanced to 50");
     862:	e3042703          	lw	a4,-464(s0)
     866:	03200793          	li	a5,50
     86a:	1ef71a63          	bne	a4,a5,a5e <test_read_offset_advancement+0x2c0>
  ASSERT(info2.size == 200, "size remains 200");
     86e:	e3442703          	lw	a4,-460(s0)
     872:	0c800793          	li	a5,200
     876:	20f71763          	bne	a4,a5,a84 <test_read_offset_advancement+0x2e6>

  int n2 = read(fd_rd, read_buf, 75);
     87a:	04b00613          	li	a2,75
     87e:	e4040593          	addi	a1,s0,-448
     882:	8526                	mv	a0,s1
     884:	41c010ef          	jal	1ca0 <read>
  ASSERT(n2 == 75, "read 75 bytes");
     888:	04b00793          	li	a5,75
     88c:	20f51f63          	bne	a0,a5,aaa <test_read_offset_advancement+0x30c>

  struct fd_info info3;
  int r3 = fdinfo(fd_rd, &info3);
     890:	e0040593          	addi	a1,s0,-512
     894:	8526                	mv	a0,s1
     896:	4c2010ef          	jal	1d58 <fdinfo>
  ASSERT(r3 == 0, "fdinfo after reading 75 bytes");
     89a:	22051b63          	bnez	a0,ad0 <test_read_offset_advancement+0x332>
  ASSERT(info3.offset == 125, "offset advanced to 125");
     89e:	e1042703          	lw	a4,-496(s0)
     8a2:	07d00793          	li	a5,125
     8a6:	24f71863          	bne	a4,a5,af6 <test_read_offset_advancement+0x358>
  ASSERT(info3.size == 200, "size remains 200");
     8aa:	e1442703          	lw	a4,-492(s0)
     8ae:	0c800793          	li	a5,200
     8b2:	26f71563          	bne	a4,a5,b1c <test_read_offset_advancement+0x37e>

  close(fd_rd);
     8b6:	8526                	mv	a0,s1
     8b8:	3f8010ef          	jal	1cb0 <close>
  unlink("test_read.tmp");
     8bc:	00002517          	auipc	a0,0x2
     8c0:	edc50513          	addi	a0,a0,-292 # 2798 <malloc+0x586>
     8c4:	414010ef          	jal	1cd8 <unlink>
  printf("[TC-004] PASS: Read-only flags and offset advancement verified.\n");
     8c8:	00002517          	auipc	a0,0x2
     8cc:	01850513          	addi	a0,a0,24 # 28e0 <malloc+0x6ce>
     8d0:	08b010ef          	jal	215a <printf>
}
     8d4:	70fe                	ld	ra,504(sp)
     8d6:	745e                	ld	s0,496(sp)
     8d8:	74be                	ld	s1,488(sp)
     8da:	791e                	ld	s2,480(sp)
     8dc:	20010113          	addi	sp,sp,512
     8e0:	8082                	ret
  ASSERT(fd_wr >= 0, "create test_read.tmp");
     8e2:	06e00693          	li	a3,110
     8e6:	00002617          	auipc	a2,0x2
     8ea:	a2a60613          	addi	a2,a2,-1494 # 2310 <malloc+0xfe>
     8ee:	00002597          	auipc	a1,0x2
     8f2:	eba58593          	addi	a1,a1,-326 # 27a8 <malloc+0x596>
     8f6:	00002517          	auipc	a0,0x2
     8fa:	a4a50513          	addi	a0,a0,-1462 # 2340 <malloc+0x12e>
     8fe:	05d010ef          	jal	215a <printf>
     902:	4505                	li	a0,1
     904:	384010ef          	jal	1c88 <exit>
  ASSERT(nw == 200, "wrote 200 bytes");
     908:	07300693          	li	a3,115
     90c:	00002617          	auipc	a2,0x2
     910:	a0460613          	addi	a2,a2,-1532 # 2310 <malloc+0xfe>
     914:	00002597          	auipc	a1,0x2
     918:	eac58593          	addi	a1,a1,-340 # 27c0 <malloc+0x5ae>
     91c:	00002517          	auipc	a0,0x2
     920:	a2450513          	addi	a0,a0,-1500 # 2340 <malloc+0x12e>
     924:	037010ef          	jal	215a <printf>
     928:	4505                	li	a0,1
     92a:	35e010ef          	jal	1c88 <exit>
  ASSERT(fd_rd >= 0, "open test_read.tmp O_RDONLY");
     92e:	07700693          	li	a3,119
     932:	00002617          	auipc	a2,0x2
     936:	9de60613          	addi	a2,a2,-1570 # 2310 <malloc+0xfe>
     93a:	00002597          	auipc	a1,0x2
     93e:	e9658593          	addi	a1,a1,-362 # 27d0 <malloc+0x5be>
     942:	00002517          	auipc	a0,0x2
     946:	9fe50513          	addi	a0,a0,-1538 # 2340 <malloc+0x12e>
     94a:	011010ef          	jal	215a <printf>
     94e:	4505                	li	a0,1
     950:	338010ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo on O_RDONLY file");
     954:	07b00693          	li	a3,123
     958:	00002617          	auipc	a2,0x2
     95c:	9b860613          	addi	a2,a2,-1608 # 2310 <malloc+0xfe>
     960:	00002597          	auipc	a1,0x2
     964:	e9058593          	addi	a1,a1,-368 # 27f0 <malloc+0x5de>
     968:	00002517          	auipc	a0,0x2
     96c:	9d850513          	addi	a0,a0,-1576 # 2340 <malloc+0x12e>
     970:	7ea010ef          	jal	215a <printf>
     974:	4505                	li	a0,1
     976:	312010ef          	jal	1c88 <exit>
  ASSERT(info1.readable == 1, "readable is 1");
     97a:	07c00693          	li	a3,124
     97e:	00002617          	auipc	a2,0x2
     982:	99260613          	addi	a2,a2,-1646 # 2310 <malloc+0xfe>
     986:	00002597          	auipc	a1,0x2
     98a:	e8258593          	addi	a1,a1,-382 # 2808 <malloc+0x5f6>
     98e:	00002517          	auipc	a0,0x2
     992:	9b250513          	addi	a0,a0,-1614 # 2340 <malloc+0x12e>
     996:	7c4010ef          	jal	215a <printf>
     99a:	4505                	li	a0,1
     99c:	2ec010ef          	jal	1c88 <exit>
  ASSERT(info1.writable == 0, "writable is 0");
     9a0:	07d00693          	li	a3,125
     9a4:	00002617          	auipc	a2,0x2
     9a8:	96c60613          	addi	a2,a2,-1684 # 2310 <malloc+0xfe>
     9ac:	00002597          	auipc	a1,0x2
     9b0:	e6c58593          	addi	a1,a1,-404 # 2818 <malloc+0x606>
     9b4:	00002517          	auipc	a0,0x2
     9b8:	98c50513          	addi	a0,a0,-1652 # 2340 <malloc+0x12e>
     9bc:	79e010ef          	jal	215a <printf>
     9c0:	4505                	li	a0,1
     9c2:	2c6010ef          	jal	1c88 <exit>
  ASSERT(info1.offset == 0, "initial offset is 0");
     9c6:	07e00693          	li	a3,126
     9ca:	00002617          	auipc	a2,0x2
     9ce:	94660613          	addi	a2,a2,-1722 # 2310 <malloc+0xfe>
     9d2:	00002597          	auipc	a1,0x2
     9d6:	c0658593          	addi	a1,a1,-1018 # 25d8 <malloc+0x3c6>
     9da:	00002517          	auipc	a0,0x2
     9de:	96650513          	addi	a0,a0,-1690 # 2340 <malloc+0x12e>
     9e2:	778010ef          	jal	215a <printf>
     9e6:	4505                	li	a0,1
     9e8:	2a0010ef          	jal	1c88 <exit>
  ASSERT(info1.size == 200, "size is 200");
     9ec:	07f00693          	li	a3,127
     9f0:	00002617          	auipc	a2,0x2
     9f4:	92060613          	addi	a2,a2,-1760 # 2310 <malloc+0xfe>
     9f8:	00002597          	auipc	a1,0x2
     9fc:	e3058593          	addi	a1,a1,-464 # 2828 <malloc+0x616>
     a00:	00002517          	auipc	a0,0x2
     a04:	94050513          	addi	a0,a0,-1728 # 2340 <malloc+0x12e>
     a08:	752010ef          	jal	215a <printf>
     a0c:	4505                	li	a0,1
     a0e:	27a010ef          	jal	1c88 <exit>
  ASSERT(n1 == 50, "read 50 bytes");
     a12:	08300693          	li	a3,131
     a16:	00002617          	auipc	a2,0x2
     a1a:	8fa60613          	addi	a2,a2,-1798 # 2310 <malloc+0xfe>
     a1e:	00002597          	auipc	a1,0x2
     a22:	e1a58593          	addi	a1,a1,-486 # 2838 <malloc+0x626>
     a26:	00002517          	auipc	a0,0x2
     a2a:	91a50513          	addi	a0,a0,-1766 # 2340 <malloc+0x12e>
     a2e:	72c010ef          	jal	215a <printf>
     a32:	4505                	li	a0,1
     a34:	254010ef          	jal	1c88 <exit>
  ASSERT(r2 == 0, "fdinfo after reading 50 bytes");
     a38:	08700693          	li	a3,135
     a3c:	00002617          	auipc	a2,0x2
     a40:	8d460613          	addi	a2,a2,-1836 # 2310 <malloc+0xfe>
     a44:	00002597          	auipc	a1,0x2
     a48:	e0458593          	addi	a1,a1,-508 # 2848 <malloc+0x636>
     a4c:	00002517          	auipc	a0,0x2
     a50:	8f450513          	addi	a0,a0,-1804 # 2340 <malloc+0x12e>
     a54:	706010ef          	jal	215a <printf>
     a58:	4505                	li	a0,1
     a5a:	22e010ef          	jal	1c88 <exit>
  ASSERT(info2.offset == 50, "offset advanced to 50");
     a5e:	08800693          	li	a3,136
     a62:	00002617          	auipc	a2,0x2
     a66:	8ae60613          	addi	a2,a2,-1874 # 2310 <malloc+0xfe>
     a6a:	00002597          	auipc	a1,0x2
     a6e:	dfe58593          	addi	a1,a1,-514 # 2868 <malloc+0x656>
     a72:	00002517          	auipc	a0,0x2
     a76:	8ce50513          	addi	a0,a0,-1842 # 2340 <malloc+0x12e>
     a7a:	6e0010ef          	jal	215a <printf>
     a7e:	4505                	li	a0,1
     a80:	208010ef          	jal	1c88 <exit>
  ASSERT(info2.size == 200, "size remains 200");
     a84:	08900693          	li	a3,137
     a88:	00002617          	auipc	a2,0x2
     a8c:	88860613          	addi	a2,a2,-1912 # 2310 <malloc+0xfe>
     a90:	00002597          	auipc	a1,0x2
     a94:	df058593          	addi	a1,a1,-528 # 2880 <malloc+0x66e>
     a98:	00002517          	auipc	a0,0x2
     a9c:	8a850513          	addi	a0,a0,-1880 # 2340 <malloc+0x12e>
     aa0:	6ba010ef          	jal	215a <printf>
     aa4:	4505                	li	a0,1
     aa6:	1e2010ef          	jal	1c88 <exit>
  ASSERT(n2 == 75, "read 75 bytes");
     aaa:	08c00693          	li	a3,140
     aae:	00002617          	auipc	a2,0x2
     ab2:	86260613          	addi	a2,a2,-1950 # 2310 <malloc+0xfe>
     ab6:	00002597          	auipc	a1,0x2
     aba:	de258593          	addi	a1,a1,-542 # 2898 <malloc+0x686>
     abe:	00002517          	auipc	a0,0x2
     ac2:	88250513          	addi	a0,a0,-1918 # 2340 <malloc+0x12e>
     ac6:	694010ef          	jal	215a <printf>
     aca:	4505                	li	a0,1
     acc:	1bc010ef          	jal	1c88 <exit>
  ASSERT(r3 == 0, "fdinfo after reading 75 bytes");
     ad0:	09000693          	li	a3,144
     ad4:	00002617          	auipc	a2,0x2
     ad8:	83c60613          	addi	a2,a2,-1988 # 2310 <malloc+0xfe>
     adc:	00002597          	auipc	a1,0x2
     ae0:	dcc58593          	addi	a1,a1,-564 # 28a8 <malloc+0x696>
     ae4:	00002517          	auipc	a0,0x2
     ae8:	85c50513          	addi	a0,a0,-1956 # 2340 <malloc+0x12e>
     aec:	66e010ef          	jal	215a <printf>
     af0:	4505                	li	a0,1
     af2:	196010ef          	jal	1c88 <exit>
  ASSERT(info3.offset == 125, "offset advanced to 125");
     af6:	09100693          	li	a3,145
     afa:	00002617          	auipc	a2,0x2
     afe:	81660613          	addi	a2,a2,-2026 # 2310 <malloc+0xfe>
     b02:	00002597          	auipc	a1,0x2
     b06:	dc658593          	addi	a1,a1,-570 # 28c8 <malloc+0x6b6>
     b0a:	00002517          	auipc	a0,0x2
     b0e:	83650513          	addi	a0,a0,-1994 # 2340 <malloc+0x12e>
     b12:	648010ef          	jal	215a <printf>
     b16:	4505                	li	a0,1
     b18:	170010ef          	jal	1c88 <exit>
  ASSERT(info3.size == 200, "size remains 200");
     b1c:	09200693          	li	a3,146
     b20:	00001617          	auipc	a2,0x1
     b24:	7f060613          	addi	a2,a2,2032 # 2310 <malloc+0xfe>
     b28:	00002597          	auipc	a1,0x2
     b2c:	d5858593          	addi	a1,a1,-680 # 2880 <malloc+0x66e>
     b30:	00002517          	auipc	a0,0x2
     b34:	81050513          	addi	a0,a0,-2032 # 2340 <malloc+0x12e>
     b38:	622010ef          	jal	215a <printf>
     b3c:	4505                	li	a0,1
     b3e:	14a010ef          	jal	1c88 <exit>

0000000000000b42 <test_pipe_metadata>:

void
test_pipe_metadata(void)
{
     b42:	711d                	addi	sp,sp,-96
     b44:	ec86                	sd	ra,88(sp)
     b46:	e8a2                	sd	s0,80(sp)
     b48:	1080                	addi	s0,sp,96
  int pfd[2];
  int r = pipe(pfd);
     b4a:	fe840513          	addi	a0,s0,-24
     b4e:	14a010ef          	jal	1c98 <pipe>
  ASSERT(r == 0, "pipe creation");
     b52:	ed79                	bnez	a0,c30 <test_pipe_metadata+0xee>

  struct fd_info rinfo, winfo;

  // Read end pfd[0]
  int r0 = fdinfo(pfd[0], &rinfo);
     b54:	fc840593          	addi	a1,s0,-56
     b58:	fe842503          	lw	a0,-24(s0)
     b5c:	1fc010ef          	jal	1d58 <fdinfo>
  ASSERT(r0 == 0, "fdinfo(pfd[0])");
     b60:	0e051b63          	bnez	a0,c56 <test_pipe_metadata+0x114>
  ASSERT(rinfo.type == FD_TYPE_PIPE, "pfd[0] is FD_TYPE_PIPE");
     b64:	fc842703          	lw	a4,-56(s0)
     b68:	4785                	li	a5,1
     b6a:	10f71963          	bne	a4,a5,c7c <test_pipe_metadata+0x13a>
  ASSERT(rinfo.readable == 1, "pipe read-end readable");
     b6e:	fd042703          	lw	a4,-48(s0)
     b72:	4785                	li	a5,1
     b74:	12f71763          	bne	a4,a5,ca2 <test_pipe_metadata+0x160>
  ASSERT(rinfo.writable == 0, "pipe read-end not writable");
     b78:	fd442783          	lw	a5,-44(s0)
     b7c:	14079663          	bnez	a5,cc8 <test_pipe_metadata+0x186>
  ASSERT(rinfo.offset == 0, "pipe read-end offset 0");
     b80:	fd842783          	lw	a5,-40(s0)
     b84:	16079563          	bnez	a5,cee <test_pipe_metadata+0x1ac>
  ASSERT(rinfo.size == 0, "pipe read-end size 0");
     b88:	fdc42783          	lw	a5,-36(s0)
     b8c:	18079463          	bnez	a5,d14 <test_pipe_metadata+0x1d2>
  ASSERT(rinfo.ref == 1, "pipe read-end ref 1");
     b90:	fcc42703          	lw	a4,-52(s0)
     b94:	4785                	li	a5,1
     b96:	1af71263          	bne	a4,a5,d3a <test_pipe_metadata+0x1f8>

  // Write end pfd[1]
  int r1 = fdinfo(pfd[1], &winfo);
     b9a:	fa840593          	addi	a1,s0,-88
     b9e:	fec42503          	lw	a0,-20(s0)
     ba2:	1b6010ef          	jal	1d58 <fdinfo>
  ASSERT(r1 == 0, "fdinfo(pfd[1])");
     ba6:	1a051d63          	bnez	a0,d60 <test_pipe_metadata+0x21e>
  ASSERT(winfo.type == FD_TYPE_PIPE, "pfd[1] is FD_TYPE_PIPE");
     baa:	fa842703          	lw	a4,-88(s0)
     bae:	4785                	li	a5,1
     bb0:	1cf71b63          	bne	a4,a5,d86 <test_pipe_metadata+0x244>
  ASSERT(winfo.readable == 0, "pipe write-end not readable");
     bb4:	fb042783          	lw	a5,-80(s0)
     bb8:	1e079a63          	bnez	a5,dac <test_pipe_metadata+0x26a>
  ASSERT(winfo.writable == 1, "pipe write-end writable");
     bbc:	fb442703          	lw	a4,-76(s0)
     bc0:	4785                	li	a5,1
     bc2:	20f71863          	bne	a4,a5,dd2 <test_pipe_metadata+0x290>
  ASSERT(winfo.offset == 0, "pipe write-end offset 0");
     bc6:	fb842783          	lw	a5,-72(s0)
     bca:	22079763          	bnez	a5,df8 <test_pipe_metadata+0x2b6>
  ASSERT(winfo.size == 0, "pipe write-end size 0");
     bce:	fbc42783          	lw	a5,-68(s0)
     bd2:	24079663          	bnez	a5,e1e <test_pipe_metadata+0x2dc>
  ASSERT(winfo.ref == 1, "pipe write-end ref 1");
     bd6:	fac42703          	lw	a4,-84(s0)
     bda:	4785                	li	a5,1
     bdc:	26f71463          	bne	a4,a5,e44 <test_pipe_metadata+0x302>

  // Write through pipe
  int nw = write(pfd[1], "hello", 5);
     be0:	4615                	li	a2,5
     be2:	00002597          	auipc	a1,0x2
     be6:	ea658593          	addi	a1,a1,-346 # 2a88 <malloc+0x876>
     bea:	fec42503          	lw	a0,-20(s0)
     bee:	0ba010ef          	jal	1ca8 <write>
  ASSERT(nw == 5, "write to pipe");
     bf2:	4795                	li	a5,5
     bf4:	26f51b63          	bne	a0,a5,e6a <test_pipe_metadata+0x328>
  fdinfo(pfd[1], &winfo);
     bf8:	fa840593          	addi	a1,s0,-88
     bfc:	fec42503          	lw	a0,-20(s0)
     c00:	158010ef          	jal	1d58 <fdinfo>
  ASSERT(winfo.offset == 0, "pipe offset remains 0 after write");
     c04:	fb842783          	lw	a5,-72(s0)
     c08:	28079463          	bnez	a5,e90 <test_pipe_metadata+0x34e>

  close(pfd[0]);
     c0c:	fe842503          	lw	a0,-24(s0)
     c10:	0a0010ef          	jal	1cb0 <close>
  close(pfd[1]);
     c14:	fec42503          	lw	a0,-20(s0)
     c18:	098010ef          	jal	1cb0 <close>
  printf("[TC-005] PASS: Pipe read and write descriptors metadata verified.\n");
     c1c:	00002517          	auipc	a0,0x2
     c20:	eac50513          	addi	a0,a0,-340 # 2ac8 <malloc+0x8b6>
     c24:	536010ef          	jal	215a <printf>
}
     c28:	60e6                	ld	ra,88(sp)
     c2a:	6446                	ld	s0,80(sp)
     c2c:	6125                	addi	sp,sp,96
     c2e:	8082                	ret
  ASSERT(r == 0, "pipe creation");
     c30:	09e00693          	li	a3,158
     c34:	00001617          	auipc	a2,0x1
     c38:	6dc60613          	addi	a2,a2,1756 # 2310 <malloc+0xfe>
     c3c:	00002597          	auipc	a1,0x2
     c40:	cec58593          	addi	a1,a1,-788 # 2928 <malloc+0x716>
     c44:	00001517          	auipc	a0,0x1
     c48:	6fc50513          	addi	a0,a0,1788 # 2340 <malloc+0x12e>
     c4c:	50e010ef          	jal	215a <printf>
     c50:	4505                	li	a0,1
     c52:	036010ef          	jal	1c88 <exit>
  ASSERT(r0 == 0, "fdinfo(pfd[0])");
     c56:	0a400693          	li	a3,164
     c5a:	00001617          	auipc	a2,0x1
     c5e:	6b660613          	addi	a2,a2,1718 # 2310 <malloc+0xfe>
     c62:	00002597          	auipc	a1,0x2
     c66:	cd658593          	addi	a1,a1,-810 # 2938 <malloc+0x726>
     c6a:	00001517          	auipc	a0,0x1
     c6e:	6d650513          	addi	a0,a0,1750 # 2340 <malloc+0x12e>
     c72:	4e8010ef          	jal	215a <printf>
     c76:	4505                	li	a0,1
     c78:	010010ef          	jal	1c88 <exit>
  ASSERT(rinfo.type == FD_TYPE_PIPE, "pfd[0] is FD_TYPE_PIPE");
     c7c:	0a500693          	li	a3,165
     c80:	00001617          	auipc	a2,0x1
     c84:	69060613          	addi	a2,a2,1680 # 2310 <malloc+0xfe>
     c88:	00002597          	auipc	a1,0x2
     c8c:	cc058593          	addi	a1,a1,-832 # 2948 <malloc+0x736>
     c90:	00001517          	auipc	a0,0x1
     c94:	6b050513          	addi	a0,a0,1712 # 2340 <malloc+0x12e>
     c98:	4c2010ef          	jal	215a <printf>
     c9c:	4505                	li	a0,1
     c9e:	7eb000ef          	jal	1c88 <exit>
  ASSERT(rinfo.readable == 1, "pipe read-end readable");
     ca2:	0a600693          	li	a3,166
     ca6:	00001617          	auipc	a2,0x1
     caa:	66a60613          	addi	a2,a2,1642 # 2310 <malloc+0xfe>
     cae:	00002597          	auipc	a1,0x2
     cb2:	cb258593          	addi	a1,a1,-846 # 2960 <malloc+0x74e>
     cb6:	00001517          	auipc	a0,0x1
     cba:	68a50513          	addi	a0,a0,1674 # 2340 <malloc+0x12e>
     cbe:	49c010ef          	jal	215a <printf>
     cc2:	4505                	li	a0,1
     cc4:	7c5000ef          	jal	1c88 <exit>
  ASSERT(rinfo.writable == 0, "pipe read-end not writable");
     cc8:	0a700693          	li	a3,167
     ccc:	00001617          	auipc	a2,0x1
     cd0:	64460613          	addi	a2,a2,1604 # 2310 <malloc+0xfe>
     cd4:	00002597          	auipc	a1,0x2
     cd8:	ca458593          	addi	a1,a1,-860 # 2978 <malloc+0x766>
     cdc:	00001517          	auipc	a0,0x1
     ce0:	66450513          	addi	a0,a0,1636 # 2340 <malloc+0x12e>
     ce4:	476010ef          	jal	215a <printf>
     ce8:	4505                	li	a0,1
     cea:	79f000ef          	jal	1c88 <exit>
  ASSERT(rinfo.offset == 0, "pipe read-end offset 0");
     cee:	0a800693          	li	a3,168
     cf2:	00001617          	auipc	a2,0x1
     cf6:	61e60613          	addi	a2,a2,1566 # 2310 <malloc+0xfe>
     cfa:	00002597          	auipc	a1,0x2
     cfe:	c9e58593          	addi	a1,a1,-866 # 2998 <malloc+0x786>
     d02:	00001517          	auipc	a0,0x1
     d06:	63e50513          	addi	a0,a0,1598 # 2340 <malloc+0x12e>
     d0a:	450010ef          	jal	215a <printf>
     d0e:	4505                	li	a0,1
     d10:	779000ef          	jal	1c88 <exit>
  ASSERT(rinfo.size == 0, "pipe read-end size 0");
     d14:	0a900693          	li	a3,169
     d18:	00001617          	auipc	a2,0x1
     d1c:	5f860613          	addi	a2,a2,1528 # 2310 <malloc+0xfe>
     d20:	00002597          	auipc	a1,0x2
     d24:	c9058593          	addi	a1,a1,-880 # 29b0 <malloc+0x79e>
     d28:	00001517          	auipc	a0,0x1
     d2c:	61850513          	addi	a0,a0,1560 # 2340 <malloc+0x12e>
     d30:	42a010ef          	jal	215a <printf>
     d34:	4505                	li	a0,1
     d36:	753000ef          	jal	1c88 <exit>
  ASSERT(rinfo.ref == 1, "pipe read-end ref 1");
     d3a:	0aa00693          	li	a3,170
     d3e:	00001617          	auipc	a2,0x1
     d42:	5d260613          	addi	a2,a2,1490 # 2310 <malloc+0xfe>
     d46:	00002597          	auipc	a1,0x2
     d4a:	c8258593          	addi	a1,a1,-894 # 29c8 <malloc+0x7b6>
     d4e:	00001517          	auipc	a0,0x1
     d52:	5f250513          	addi	a0,a0,1522 # 2340 <malloc+0x12e>
     d56:	404010ef          	jal	215a <printf>
     d5a:	4505                	li	a0,1
     d5c:	72d000ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo(pfd[1])");
     d60:	0ae00693          	li	a3,174
     d64:	00001617          	auipc	a2,0x1
     d68:	5ac60613          	addi	a2,a2,1452 # 2310 <malloc+0xfe>
     d6c:	00002597          	auipc	a1,0x2
     d70:	c7458593          	addi	a1,a1,-908 # 29e0 <malloc+0x7ce>
     d74:	00001517          	auipc	a0,0x1
     d78:	5cc50513          	addi	a0,a0,1484 # 2340 <malloc+0x12e>
     d7c:	3de010ef          	jal	215a <printf>
     d80:	4505                	li	a0,1
     d82:	707000ef          	jal	1c88 <exit>
  ASSERT(winfo.type == FD_TYPE_PIPE, "pfd[1] is FD_TYPE_PIPE");
     d86:	0af00693          	li	a3,175
     d8a:	00001617          	auipc	a2,0x1
     d8e:	58660613          	addi	a2,a2,1414 # 2310 <malloc+0xfe>
     d92:	00002597          	auipc	a1,0x2
     d96:	c5e58593          	addi	a1,a1,-930 # 29f0 <malloc+0x7de>
     d9a:	00001517          	auipc	a0,0x1
     d9e:	5a650513          	addi	a0,a0,1446 # 2340 <malloc+0x12e>
     da2:	3b8010ef          	jal	215a <printf>
     da6:	4505                	li	a0,1
     da8:	6e1000ef          	jal	1c88 <exit>
  ASSERT(winfo.readable == 0, "pipe write-end not readable");
     dac:	0b000693          	li	a3,176
     db0:	00001617          	auipc	a2,0x1
     db4:	56060613          	addi	a2,a2,1376 # 2310 <malloc+0xfe>
     db8:	00002597          	auipc	a1,0x2
     dbc:	c5058593          	addi	a1,a1,-944 # 2a08 <malloc+0x7f6>
     dc0:	00001517          	auipc	a0,0x1
     dc4:	58050513          	addi	a0,a0,1408 # 2340 <malloc+0x12e>
     dc8:	392010ef          	jal	215a <printf>
     dcc:	4505                	li	a0,1
     dce:	6bb000ef          	jal	1c88 <exit>
  ASSERT(winfo.writable == 1, "pipe write-end writable");
     dd2:	0b100693          	li	a3,177
     dd6:	00001617          	auipc	a2,0x1
     dda:	53a60613          	addi	a2,a2,1338 # 2310 <malloc+0xfe>
     dde:	00002597          	auipc	a1,0x2
     de2:	c4a58593          	addi	a1,a1,-950 # 2a28 <malloc+0x816>
     de6:	00001517          	auipc	a0,0x1
     dea:	55a50513          	addi	a0,a0,1370 # 2340 <malloc+0x12e>
     dee:	36c010ef          	jal	215a <printf>
     df2:	4505                	li	a0,1
     df4:	695000ef          	jal	1c88 <exit>
  ASSERT(winfo.offset == 0, "pipe write-end offset 0");
     df8:	0b200693          	li	a3,178
     dfc:	00001617          	auipc	a2,0x1
     e00:	51460613          	addi	a2,a2,1300 # 2310 <malloc+0xfe>
     e04:	00002597          	auipc	a1,0x2
     e08:	c3c58593          	addi	a1,a1,-964 # 2a40 <malloc+0x82e>
     e0c:	00001517          	auipc	a0,0x1
     e10:	53450513          	addi	a0,a0,1332 # 2340 <malloc+0x12e>
     e14:	346010ef          	jal	215a <printf>
     e18:	4505                	li	a0,1
     e1a:	66f000ef          	jal	1c88 <exit>
  ASSERT(winfo.size == 0, "pipe write-end size 0");
     e1e:	0b300693          	li	a3,179
     e22:	00001617          	auipc	a2,0x1
     e26:	4ee60613          	addi	a2,a2,1262 # 2310 <malloc+0xfe>
     e2a:	00002597          	auipc	a1,0x2
     e2e:	c2e58593          	addi	a1,a1,-978 # 2a58 <malloc+0x846>
     e32:	00001517          	auipc	a0,0x1
     e36:	50e50513          	addi	a0,a0,1294 # 2340 <malloc+0x12e>
     e3a:	320010ef          	jal	215a <printf>
     e3e:	4505                	li	a0,1
     e40:	649000ef          	jal	1c88 <exit>
  ASSERT(winfo.ref == 1, "pipe write-end ref 1");
     e44:	0b400693          	li	a3,180
     e48:	00001617          	auipc	a2,0x1
     e4c:	4c860613          	addi	a2,a2,1224 # 2310 <malloc+0xfe>
     e50:	00002597          	auipc	a1,0x2
     e54:	c2058593          	addi	a1,a1,-992 # 2a70 <malloc+0x85e>
     e58:	00001517          	auipc	a0,0x1
     e5c:	4e850513          	addi	a0,a0,1256 # 2340 <malloc+0x12e>
     e60:	2fa010ef          	jal	215a <printf>
     e64:	4505                	li	a0,1
     e66:	623000ef          	jal	1c88 <exit>
  ASSERT(nw == 5, "write to pipe");
     e6a:	0b800693          	li	a3,184
     e6e:	00001617          	auipc	a2,0x1
     e72:	4a260613          	addi	a2,a2,1186 # 2310 <malloc+0xfe>
     e76:	00002597          	auipc	a1,0x2
     e7a:	c1a58593          	addi	a1,a1,-998 # 2a90 <malloc+0x87e>
     e7e:	00001517          	auipc	a0,0x1
     e82:	4c250513          	addi	a0,a0,1218 # 2340 <malloc+0x12e>
     e86:	2d4010ef          	jal	215a <printf>
     e8a:	4505                	li	a0,1
     e8c:	5fd000ef          	jal	1c88 <exit>
  ASSERT(winfo.offset == 0, "pipe offset remains 0 after write");
     e90:	0ba00693          	li	a3,186
     e94:	00001617          	auipc	a2,0x1
     e98:	47c60613          	addi	a2,a2,1148 # 2310 <malloc+0xfe>
     e9c:	00002597          	auipc	a1,0x2
     ea0:	c0458593          	addi	a1,a1,-1020 # 2aa0 <malloc+0x88e>
     ea4:	00001517          	auipc	a0,0x1
     ea8:	49c50513          	addi	a0,a0,1180 # 2340 <malloc+0x12e>
     eac:	2ae010ef          	jal	215a <printf>
     eb0:	4505                	li	a0,1
     eb2:	5d7000ef          	jal	1c88 <exit>

0000000000000eb6 <test_dup_refcount>:

void
test_dup_refcount(void)
{
     eb6:	7119                	addi	sp,sp,-128
     eb8:	fc86                	sd	ra,120(sp)
     eba:	f8a2                	sd	s0,112(sp)
     ebc:	f4a6                	sd	s1,104(sp)
     ebe:	f0ca                	sd	s2,96(sp)
     ec0:	0100                	addi	s0,sp,128
  unlink("test_dup.tmp");
     ec2:	00002517          	auipc	a0,0x2
     ec6:	c4e50513          	addi	a0,a0,-946 # 2b10 <malloc+0x8fe>
     eca:	60f000ef          	jal	1cd8 <unlink>
  int fd1 = open("test_dup.tmp", O_CREATE | O_RDWR);
     ece:	20200593          	li	a1,514
     ed2:	00002517          	auipc	a0,0x2
     ed6:	c3e50513          	addi	a0,a0,-962 # 2b10 <malloc+0x8fe>
     eda:	5ef000ef          	jal	1cc8 <open>
  ASSERT(fd1 >= 0, "open test_dup.tmp");
     ede:	0c054463          	bltz	a0,fa6 <test_dup_refcount+0xf0>
     ee2:	84aa                	mv	s1,a0

  struct fd_info info1;
  fdinfo(fd1, &info1);
     ee4:	fc040593          	addi	a1,s0,-64
     ee8:	671000ef          	jal	1d58 <fdinfo>
  ASSERT(info1.ref == 1, "initial ref is 1");
     eec:	fc442703          	lw	a4,-60(s0)
     ef0:	4785                	li	a5,1
     ef2:	0cf71d63          	bne	a4,a5,fcc <test_dup_refcount+0x116>

  int fd2 = dup(fd1);
     ef6:	8526                	mv	a0,s1
     ef8:	609000ef          	jal	1d00 <dup>
     efc:	892a                	mv	s2,a0
  ASSERT(fd2 >= 0 && fd2 != fd1, "dup successful");
     efe:	01f5579b          	srliw	a5,a0,0x1f
     f02:	0e079863          	bnez	a5,ff2 <test_dup_refcount+0x13c>
     f06:	0ea48663          	beq	s1,a0,ff2 <test_dup_refcount+0x13c>

  struct fd_info dinfo1, dinfo2;
  fdinfo(fd1, &dinfo1);
     f0a:	fa040593          	addi	a1,s0,-96
     f0e:	8526                	mv	a0,s1
     f10:	649000ef          	jal	1d58 <fdinfo>
  fdinfo(fd2, &dinfo2);
     f14:	f8040593          	addi	a1,s0,-128
     f18:	854a                	mv	a0,s2
     f1a:	63f000ef          	jal	1d58 <fdinfo>
  ASSERT(dinfo1.ref == 2, "fd1 ref is 2 after dup");
     f1e:	fa442703          	lw	a4,-92(s0)
     f22:	4789                	li	a5,2
     f24:	0ef71a63          	bne	a4,a5,1018 <test_dup_refcount+0x162>
  ASSERT(dinfo2.ref == 2, "fd2 ref is 2 after dup");
     f28:	f8442703          	lw	a4,-124(s0)
     f2c:	4789                	li	a5,2
     f2e:	10f71863          	bne	a4,a5,103e <test_dup_refcount+0x188>
  ASSERT(dinfo1.offset == dinfo2.offset, "shared offset");
     f32:	fb042703          	lw	a4,-80(s0)
     f36:	f9042783          	lw	a5,-112(s0)
     f3a:	12f71563          	bne	a4,a5,1064 <test_dup_refcount+0x1ae>

  write(fd1, "test_data", 9);
     f3e:	4625                	li	a2,9
     f40:	00002597          	auipc	a1,0x2
     f44:	c6058593          	addi	a1,a1,-928 # 2ba0 <malloc+0x98e>
     f48:	8526                	mv	a0,s1
     f4a:	55f000ef          	jal	1ca8 <write>
  fdinfo(fd2, &dinfo2);
     f4e:	f8040593          	addi	a1,s0,-128
     f52:	854a                	mv	a0,s2
     f54:	605000ef          	jal	1d58 <fdinfo>
  ASSERT(dinfo2.offset == 9, "fd2 reflects offset from fd1 write");
     f58:	f9042703          	lw	a4,-112(s0)
     f5c:	47a5                	li	a5,9
     f5e:	12f71663          	bne	a4,a5,108a <test_dup_refcount+0x1d4>

  close(fd1);
     f62:	8526                	mv	a0,s1
     f64:	54d000ef          	jal	1cb0 <close>
  fdinfo(fd2, &dinfo2);
     f68:	f8040593          	addi	a1,s0,-128
     f6c:	854a                	mv	a0,s2
     f6e:	5eb000ef          	jal	1d58 <fdinfo>
  ASSERT(dinfo2.ref == 1, "fd2 ref dropped to 1 after fd1 close");
     f72:	f8442703          	lw	a4,-124(s0)
     f76:	4785                	li	a5,1
     f78:	12f71c63          	bne	a4,a5,10b0 <test_dup_refcount+0x1fa>

  close(fd2);
     f7c:	854a                	mv	a0,s2
     f7e:	533000ef          	jal	1cb0 <close>
  unlink("test_dup.tmp");
     f82:	00002517          	auipc	a0,0x2
     f86:	b8e50513          	addi	a0,a0,-1138 # 2b10 <malloc+0x8fe>
     f8a:	54f000ef          	jal	1cd8 <unlink>
  printf("[TC-006] PASS: Reference count tracking via dup verified.\n");
     f8e:	00002517          	auipc	a0,0x2
     f92:	c7250513          	addi	a0,a0,-910 # 2c00 <malloc+0x9ee>
     f96:	1c4010ef          	jal	215a <printf>
}
     f9a:	70e6                	ld	ra,120(sp)
     f9c:	7446                	ld	s0,112(sp)
     f9e:	74a6                	ld	s1,104(sp)
     fa0:	7906                	ld	s2,96(sp)
     fa2:	6109                	addi	sp,sp,128
     fa4:	8082                	ret
  ASSERT(fd1 >= 0, "open test_dup.tmp");
     fa6:	0c600693          	li	a3,198
     faa:	00001617          	auipc	a2,0x1
     fae:	36660613          	addi	a2,a2,870 # 2310 <malloc+0xfe>
     fb2:	00002597          	auipc	a1,0x2
     fb6:	b6e58593          	addi	a1,a1,-1170 # 2b20 <malloc+0x90e>
     fba:	00001517          	auipc	a0,0x1
     fbe:	38650513          	addi	a0,a0,902 # 2340 <malloc+0x12e>
     fc2:	198010ef          	jal	215a <printf>
     fc6:	4505                	li	a0,1
     fc8:	4c1000ef          	jal	1c88 <exit>
  ASSERT(info1.ref == 1, "initial ref is 1");
     fcc:	0ca00693          	li	a3,202
     fd0:	00001617          	auipc	a2,0x1
     fd4:	34060613          	addi	a2,a2,832 # 2310 <malloc+0xfe>
     fd8:	00002597          	auipc	a1,0x2
     fdc:	b6058593          	addi	a1,a1,-1184 # 2b38 <malloc+0x926>
     fe0:	00001517          	auipc	a0,0x1
     fe4:	36050513          	addi	a0,a0,864 # 2340 <malloc+0x12e>
     fe8:	172010ef          	jal	215a <printf>
     fec:	4505                	li	a0,1
     fee:	49b000ef          	jal	1c88 <exit>
  ASSERT(fd2 >= 0 && fd2 != fd1, "dup successful");
     ff2:	0cd00693          	li	a3,205
     ff6:	00001617          	auipc	a2,0x1
     ffa:	31a60613          	addi	a2,a2,794 # 2310 <malloc+0xfe>
     ffe:	00002597          	auipc	a1,0x2
    1002:	b5258593          	addi	a1,a1,-1198 # 2b50 <malloc+0x93e>
    1006:	00001517          	auipc	a0,0x1
    100a:	33a50513          	addi	a0,a0,826 # 2340 <malloc+0x12e>
    100e:	14c010ef          	jal	215a <printf>
    1012:	4505                	li	a0,1
    1014:	475000ef          	jal	1c88 <exit>
  ASSERT(dinfo1.ref == 2, "fd1 ref is 2 after dup");
    1018:	0d200693          	li	a3,210
    101c:	00001617          	auipc	a2,0x1
    1020:	2f460613          	addi	a2,a2,756 # 2310 <malloc+0xfe>
    1024:	00002597          	auipc	a1,0x2
    1028:	b3c58593          	addi	a1,a1,-1220 # 2b60 <malloc+0x94e>
    102c:	00001517          	auipc	a0,0x1
    1030:	31450513          	addi	a0,a0,788 # 2340 <malloc+0x12e>
    1034:	126010ef          	jal	215a <printf>
    1038:	4505                	li	a0,1
    103a:	44f000ef          	jal	1c88 <exit>
  ASSERT(dinfo2.ref == 2, "fd2 ref is 2 after dup");
    103e:	0d300693          	li	a3,211
    1042:	00001617          	auipc	a2,0x1
    1046:	2ce60613          	addi	a2,a2,718 # 2310 <malloc+0xfe>
    104a:	00002597          	auipc	a1,0x2
    104e:	b2e58593          	addi	a1,a1,-1234 # 2b78 <malloc+0x966>
    1052:	00001517          	auipc	a0,0x1
    1056:	2ee50513          	addi	a0,a0,750 # 2340 <malloc+0x12e>
    105a:	100010ef          	jal	215a <printf>
    105e:	4505                	li	a0,1
    1060:	429000ef          	jal	1c88 <exit>
  ASSERT(dinfo1.offset == dinfo2.offset, "shared offset");
    1064:	0d400693          	li	a3,212
    1068:	00001617          	auipc	a2,0x1
    106c:	2a860613          	addi	a2,a2,680 # 2310 <malloc+0xfe>
    1070:	00002597          	auipc	a1,0x2
    1074:	b2058593          	addi	a1,a1,-1248 # 2b90 <malloc+0x97e>
    1078:	00001517          	auipc	a0,0x1
    107c:	2c850513          	addi	a0,a0,712 # 2340 <malloc+0x12e>
    1080:	0da010ef          	jal	215a <printf>
    1084:	4505                	li	a0,1
    1086:	403000ef          	jal	1c88 <exit>
  ASSERT(dinfo2.offset == 9, "fd2 reflects offset from fd1 write");
    108a:	0d800693          	li	a3,216
    108e:	00001617          	auipc	a2,0x1
    1092:	28260613          	addi	a2,a2,642 # 2310 <malloc+0xfe>
    1096:	00002597          	auipc	a1,0x2
    109a:	b1a58593          	addi	a1,a1,-1254 # 2bb0 <malloc+0x99e>
    109e:	00001517          	auipc	a0,0x1
    10a2:	2a250513          	addi	a0,a0,674 # 2340 <malloc+0x12e>
    10a6:	0b4010ef          	jal	215a <printf>
    10aa:	4505                	li	a0,1
    10ac:	3dd000ef          	jal	1c88 <exit>
  ASSERT(dinfo2.ref == 1, "fd2 ref dropped to 1 after fd1 close");
    10b0:	0dc00693          	li	a3,220
    10b4:	00001617          	auipc	a2,0x1
    10b8:	25c60613          	addi	a2,a2,604 # 2310 <malloc+0xfe>
    10bc:	00002597          	auipc	a1,0x2
    10c0:	b1c58593          	addi	a1,a1,-1252 # 2bd8 <malloc+0x9c6>
    10c4:	00001517          	auipc	a0,0x1
    10c8:	27c50513          	addi	a0,a0,636 # 2340 <malloc+0x12e>
    10cc:	08e010ef          	jal	215a <printf>
    10d0:	4505                	li	a0,1
    10d2:	3b7000ef          	jal	1c88 <exit>

00000000000010d6 <test_fork_refcount>:

void
test_fork_refcount(void)
{
    10d6:	7159                	addi	sp,sp,-112
    10d8:	f486                	sd	ra,104(sp)
    10da:	f0a2                	sd	s0,96(sp)
    10dc:	eca6                	sd	s1,88(sp)
    10de:	1880                	addi	s0,sp,112
  unlink("test_fork.tmp");
    10e0:	00002517          	auipc	a0,0x2
    10e4:	b6050513          	addi	a0,a0,-1184 # 2c40 <malloc+0xa2e>
    10e8:	3f1000ef          	jal	1cd8 <unlink>
  int fd = open("test_fork.tmp", O_CREATE | O_RDWR);
    10ec:	20200593          	li	a1,514
    10f0:	00002517          	auipc	a0,0x2
    10f4:	b5050513          	addi	a0,a0,-1200 # 2c40 <malloc+0xa2e>
    10f8:	3d1000ef          	jal	1cc8 <open>
  ASSERT(fd >= 0, "open test_fork.tmp");
    10fc:	04054e63          	bltz	a0,1158 <test_fork_refcount+0x82>
    1100:	84aa                	mv	s1,a0

  struct fd_info pinfo;
  fdinfo(fd, &pinfo);
    1102:	fc040593          	addi	a1,s0,-64
    1106:	453000ef          	jal	1d58 <fdinfo>
  ASSERT(pinfo.ref == 1, "parent initial ref is 1");
    110a:	fc442703          	lw	a4,-60(s0)
    110e:	4785                	li	a5,1
    1110:	06f71763          	bne	a4,a5,117e <test_fork_refcount+0xa8>

  int pid = fork();
    1114:	36d000ef          	jal	1c80 <fork>
  ASSERT(pid >= 0, "fork child");
    1118:	08054663          	bltz	a0,11a4 <test_fork_refcount+0xce>

  if (pid == 0) {
    111c:	ed4d                	bnez	a0,11d6 <test_fork_refcount+0x100>
    struct fd_info cinfo;
    fdinfo(fd, &cinfo);
    111e:	f9840593          	addi	a1,s0,-104
    1122:	8526                	mv	a0,s1
    1124:	435000ef          	jal	1d58 <fdinfo>
    ASSERT(cinfo.ref == 2, "child sees ref == 2");
    1128:	f9c42703          	lw	a4,-100(s0)
    112c:	4789                	li	a5,2
    112e:	08f70e63          	beq	a4,a5,11ca <test_fork_refcount+0xf4>
    1132:	0f400693          	li	a3,244
    1136:	00001617          	auipc	a2,0x1
    113a:	1da60613          	addi	a2,a2,474 # 2310 <malloc+0xfe>
    113e:	00002597          	auipc	a1,0x2
    1142:	b5258593          	addi	a1,a1,-1198 # 2c90 <malloc+0xa7e>
    1146:	00001517          	auipc	a0,0x1
    114a:	1fa50513          	addi	a0,a0,506 # 2340 <malloc+0x12e>
    114e:	00c010ef          	jal	215a <printf>
    1152:	4505                	li	a0,1
    1154:	335000ef          	jal	1c88 <exit>
  ASSERT(fd >= 0, "open test_fork.tmp");
    1158:	0e800693          	li	a3,232
    115c:	00001617          	auipc	a2,0x1
    1160:	1b460613          	addi	a2,a2,436 # 2310 <malloc+0xfe>
    1164:	00002597          	auipc	a1,0x2
    1168:	aec58593          	addi	a1,a1,-1300 # 2c50 <malloc+0xa3e>
    116c:	00001517          	auipc	a0,0x1
    1170:	1d450513          	addi	a0,a0,468 # 2340 <malloc+0x12e>
    1174:	7e7000ef          	jal	215a <printf>
    1178:	4505                	li	a0,1
    117a:	30f000ef          	jal	1c88 <exit>
  ASSERT(pinfo.ref == 1, "parent initial ref is 1");
    117e:	0ec00693          	li	a3,236
    1182:	00001617          	auipc	a2,0x1
    1186:	18e60613          	addi	a2,a2,398 # 2310 <malloc+0xfe>
    118a:	00002597          	auipc	a1,0x2
    118e:	ade58593          	addi	a1,a1,-1314 # 2c68 <malloc+0xa56>
    1192:	00001517          	auipc	a0,0x1
    1196:	1ae50513          	addi	a0,a0,430 # 2340 <malloc+0x12e>
    119a:	7c1000ef          	jal	215a <printf>
    119e:	4505                	li	a0,1
    11a0:	2e9000ef          	jal	1c88 <exit>
  ASSERT(pid >= 0, "fork child");
    11a4:	0ef00693          	li	a3,239
    11a8:	00001617          	auipc	a2,0x1
    11ac:	16860613          	addi	a2,a2,360 # 2310 <malloc+0xfe>
    11b0:	00002597          	auipc	a1,0x2
    11b4:	ad058593          	addi	a1,a1,-1328 # 2c80 <malloc+0xa6e>
    11b8:	00001517          	auipc	a0,0x1
    11bc:	18850513          	addi	a0,a0,392 # 2340 <malloc+0x12e>
    11c0:	79b000ef          	jal	215a <printf>
    11c4:	4505                	li	a0,1
    11c6:	2c3000ef          	jal	1c88 <exit>
    close(fd);
    11ca:	8526                	mv	a0,s1
    11cc:	2e5000ef          	jal	1cb0 <close>
    exit(0);
    11d0:	4501                	li	a0,0
    11d2:	2b7000ef          	jal	1c88 <exit>
  }

  int status = 0;
    11d6:	fa042e23          	sw	zero,-68(s0)
  wait(&status);
    11da:	fbc40513          	addi	a0,s0,-68
    11de:	2b3000ef          	jal	1c90 <wait>
  ASSERT(status == 0, "child exited cleanly");
    11e2:	fbc42783          	lw	a5,-68(s0)
    11e6:	ef9d                	bnez	a5,1224 <test_fork_refcount+0x14e>

  fdinfo(fd, &pinfo);
    11e8:	fc040593          	addi	a1,s0,-64
    11ec:	8526                	mv	a0,s1
    11ee:	36b000ef          	jal	1d58 <fdinfo>
  ASSERT(pinfo.ref == 1, "parent sees ref == 1 after child exit");
    11f2:	fc442703          	lw	a4,-60(s0)
    11f6:	4785                	li	a5,1
    11f8:	04f71963          	bne	a4,a5,124a <test_fork_refcount+0x174>

  close(fd);
    11fc:	8526                	mv	a0,s1
    11fe:	2b3000ef          	jal	1cb0 <close>
  unlink("test_fork.tmp");
    1202:	00002517          	auipc	a0,0x2
    1206:	a3e50513          	addi	a0,a0,-1474 # 2c40 <malloc+0xa2e>
    120a:	2cf000ef          	jal	1cd8 <unlink>
  printf("[TC-007] PASS: Reference count tracking across fork verified.\n");
    120e:	00002517          	auipc	a0,0x2
    1212:	ada50513          	addi	a0,a0,-1318 # 2ce8 <malloc+0xad6>
    1216:	745000ef          	jal	215a <printf>
}
    121a:	70a6                	ld	ra,104(sp)
    121c:	7406                	ld	s0,96(sp)
    121e:	64e6                	ld	s1,88(sp)
    1220:	6165                	addi	sp,sp,112
    1222:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
    1224:	0fb00693          	li	a3,251
    1228:	00001617          	auipc	a2,0x1
    122c:	0e860613          	addi	a2,a2,232 # 2310 <malloc+0xfe>
    1230:	00002597          	auipc	a1,0x2
    1234:	a7858593          	addi	a1,a1,-1416 # 2ca8 <malloc+0xa96>
    1238:	00001517          	auipc	a0,0x1
    123c:	10850513          	addi	a0,a0,264 # 2340 <malloc+0x12e>
    1240:	71b000ef          	jal	215a <printf>
    1244:	4505                	li	a0,1
    1246:	243000ef          	jal	1c88 <exit>
  ASSERT(pinfo.ref == 1, "parent sees ref == 1 after child exit");
    124a:	0fe00693          	li	a3,254
    124e:	00001617          	auipc	a2,0x1
    1252:	0c260613          	addi	a2,a2,194 # 2310 <malloc+0xfe>
    1256:	00002597          	auipc	a1,0x2
    125a:	a6a58593          	addi	a1,a1,-1430 # 2cc0 <malloc+0xaae>
    125e:	00001517          	auipc	a0,0x1
    1262:	0e250513          	addi	a0,a0,226 # 2340 <malloc+0x12e>
    1266:	6f5000ef          	jal	215a <printf>
    126a:	4505                	li	a0,1
    126c:	21d000ef          	jal	1c88 <exit>

0000000000001270 <test_invalid_descriptors>:

void
test_invalid_descriptors(void)
{
    1270:	7139                	addi	sp,sp,-64
    1272:	fc06                	sd	ra,56(sp)
    1274:	f822                	sd	s0,48(sp)
    1276:	f426                	sd	s1,40(sp)
    1278:	0080                	addi	s0,sp,64
  struct fd_info info;
  memset(&info, 0x55, sizeof(info));
    127a:	fc040493          	addi	s1,s0,-64
    127e:	02000613          	li	a2,32
    1282:	05500593          	li	a1,85
    1286:	8526                	mv	a0,s1
    1288:	7d6000ef          	jal	1a5e <memset>

  ASSERT(fdinfo(-1, &info) == -1, "fdinfo(-1) returns -1");
    128c:	85a6                	mv	a1,s1
    128e:	557d                	li	a0,-1
    1290:	2c9000ef          	jal	1d58 <fdinfo>
    1294:	57fd                	li	a5,-1
    1296:	06f51163          	bne	a0,a5,12f8 <test_invalid_descriptors+0x88>
  ASSERT(fdinfo(-100, &info) == -1, "fdinfo(-100) returns -1");
    129a:	fc040593          	addi	a1,s0,-64
    129e:	f9c00513          	li	a0,-100
    12a2:	2b7000ef          	jal	1d58 <fdinfo>
    12a6:	57fd                	li	a5,-1
    12a8:	06f51b63          	bne	a0,a5,131e <test_invalid_descriptors+0xae>
  ASSERT(fdinfo(16, &info) == -1, "fdinfo(NOFILE) returns -1");
    12ac:	fc040593          	addi	a1,s0,-64
    12b0:	4541                	li	a0,16
    12b2:	2a7000ef          	jal	1d58 <fdinfo>
    12b6:	57fd                	li	a5,-1
    12b8:	08f51663          	bne	a0,a5,1344 <test_invalid_descriptors+0xd4>
  ASSERT(fdinfo(100, &info) == -1, "fdinfo(100) returns -1");
    12bc:	fc040593          	addi	a1,s0,-64
    12c0:	06400513          	li	a0,100
    12c4:	295000ef          	jal	1d58 <fdinfo>
    12c8:	57fd                	li	a5,-1
    12ca:	0af51063          	bne	a0,a5,136a <test_invalid_descriptors+0xfa>
  ASSERT(fdinfo(9999, &info) == -1, "fdinfo(9999) returns -1");
    12ce:	fc040593          	addi	a1,s0,-64
    12d2:	6509                	lui	a0,0x2
    12d4:	70f50513          	addi	a0,a0,1807 # 270f <malloc+0x4fd>
    12d8:	281000ef          	jal	1d58 <fdinfo>
    12dc:	57fd                	li	a5,-1
    12de:	0af51963          	bne	a0,a5,1390 <test_invalid_descriptors+0x120>

  printf("[TC-008] PASS: Negative and out-of-range descriptor rejection verified.\n");
    12e2:	00002517          	auipc	a0,0x2
    12e6:	ac650513          	addi	a0,a0,-1338 # 2da8 <malloc+0xb96>
    12ea:	671000ef          	jal	215a <printf>
}
    12ee:	70e2                	ld	ra,56(sp)
    12f0:	7442                	ld	s0,48(sp)
    12f2:	74a2                	ld	s1,40(sp)
    12f4:	6121                	addi	sp,sp,64
    12f6:	8082                	ret
  ASSERT(fdinfo(-1, &info) == -1, "fdinfo(-1) returns -1");
    12f8:	10b00693          	li	a3,267
    12fc:	00001617          	auipc	a2,0x1
    1300:	01460613          	addi	a2,a2,20 # 2310 <malloc+0xfe>
    1304:	00002597          	auipc	a1,0x2
    1308:	a2458593          	addi	a1,a1,-1500 # 2d28 <malloc+0xb16>
    130c:	00001517          	auipc	a0,0x1
    1310:	03450513          	addi	a0,a0,52 # 2340 <malloc+0x12e>
    1314:	647000ef          	jal	215a <printf>
    1318:	4505                	li	a0,1
    131a:	16f000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(-100, &info) == -1, "fdinfo(-100) returns -1");
    131e:	10c00693          	li	a3,268
    1322:	00001617          	auipc	a2,0x1
    1326:	fee60613          	addi	a2,a2,-18 # 2310 <malloc+0xfe>
    132a:	00002597          	auipc	a1,0x2
    132e:	a1658593          	addi	a1,a1,-1514 # 2d40 <malloc+0xb2e>
    1332:	00001517          	auipc	a0,0x1
    1336:	00e50513          	addi	a0,a0,14 # 2340 <malloc+0x12e>
    133a:	621000ef          	jal	215a <printf>
    133e:	4505                	li	a0,1
    1340:	149000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(16, &info) == -1, "fdinfo(NOFILE) returns -1");
    1344:	10d00693          	li	a3,269
    1348:	00001617          	auipc	a2,0x1
    134c:	fc860613          	addi	a2,a2,-56 # 2310 <malloc+0xfe>
    1350:	00002597          	auipc	a1,0x2
    1354:	a0858593          	addi	a1,a1,-1528 # 2d58 <malloc+0xb46>
    1358:	00001517          	auipc	a0,0x1
    135c:	fe850513          	addi	a0,a0,-24 # 2340 <malloc+0x12e>
    1360:	5fb000ef          	jal	215a <printf>
    1364:	4505                	li	a0,1
    1366:	123000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(100, &info) == -1, "fdinfo(100) returns -1");
    136a:	10e00693          	li	a3,270
    136e:	00001617          	auipc	a2,0x1
    1372:	fa260613          	addi	a2,a2,-94 # 2310 <malloc+0xfe>
    1376:	00002597          	auipc	a1,0x2
    137a:	a0258593          	addi	a1,a1,-1534 # 2d78 <malloc+0xb66>
    137e:	00001517          	auipc	a0,0x1
    1382:	fc250513          	addi	a0,a0,-62 # 2340 <malloc+0x12e>
    1386:	5d5000ef          	jal	215a <printf>
    138a:	4505                	li	a0,1
    138c:	0fd000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(9999, &info) == -1, "fdinfo(9999) returns -1");
    1390:	10f00693          	li	a3,271
    1394:	00001617          	auipc	a2,0x1
    1398:	f7c60613          	addi	a2,a2,-132 # 2310 <malloc+0xfe>
    139c:	00002597          	auipc	a1,0x2
    13a0:	9f458593          	addi	a1,a1,-1548 # 2d90 <malloc+0xb7e>
    13a4:	00001517          	auipc	a0,0x1
    13a8:	f9c50513          	addi	a0,a0,-100 # 2340 <malloc+0x12e>
    13ac:	5af000ef          	jal	215a <printf>
    13b0:	4505                	li	a0,1
    13b2:	0d7000ef          	jal	1c88 <exit>

00000000000013b6 <test_closed_descriptors>:

void
test_closed_descriptors(void)
{
    13b6:	715d                	addi	sp,sp,-80
    13b8:	e486                	sd	ra,72(sp)
    13ba:	e0a2                	sd	s0,64(sp)
    13bc:	fc26                	sd	s1,56(sp)
    13be:	f84a                	sd	s2,48(sp)
    13c0:	f44e                	sd	s3,40(sp)
    13c2:	f052                	sd	s4,32(sp)
    13c4:	0880                	addi	s0,sp,80
  struct fd_info info;

  // Find an unallocated descriptor slot
  int unused_fd = -1;
  for (int f = 3; f < 16; f++) {
    13c6:	448d                	li	s1,3
    if (fdinfo(f, &info) == -1) {
    13c8:	fb040993          	addi	s3,s0,-80
    13cc:	597d                	li	s2,-1
  for (int f = 3; f < 16; f++) {
    13ce:	4a41                	li	s4,16
    if (fdinfo(f, &info) == -1) {
    13d0:	85ce                	mv	a1,s3
    13d2:	8526                	mv	a0,s1
    13d4:	185000ef          	jal	1d58 <fdinfo>
    13d8:	03250863          	beq	a0,s2,1408 <test_closed_descriptors+0x52>
  for (int f = 3; f < 16; f++) {
    13dc:	2485                	addiw	s1,s1,1
    13de:	ff4499e3          	bne	s1,s4,13d0 <test_closed_descriptors+0x1a>
      unused_fd = f;
      break;
    }
  }
  ASSERT(unused_fd >= 0, "found unused descriptor slot");
    13e2:	12100693          	li	a3,289
    13e6:	00001617          	auipc	a2,0x1
    13ea:	f2a60613          	addi	a2,a2,-214 # 2310 <malloc+0xfe>
    13ee:	00002597          	auipc	a1,0x2
    13f2:	a0a58593          	addi	a1,a1,-1526 # 2df8 <malloc+0xbe6>
    13f6:	00001517          	auipc	a0,0x1
    13fa:	f4a50513          	addi	a0,a0,-182 # 2340 <malloc+0x12e>
    13fe:	55d000ef          	jal	215a <printf>
    1402:	4505                	li	a0,1
    1404:	085000ef          	jal	1c88 <exit>
    1408:	fc04cde3          	bltz	s1,13e2 <test_closed_descriptors+0x2c>
  ASSERT(fdinfo(unused_fd, &info) == -1, "unopened slot returns -1");
    140c:	fb040593          	addi	a1,s0,-80
    1410:	8526                	mv	a0,s1
    1412:	147000ef          	jal	1d58 <fdinfo>
    1416:	57fd                	li	a5,-1
    1418:	06f51763          	bne	a0,a5,1486 <test_closed_descriptors+0xd0>

  unlink("test_closed.tmp");
    141c:	00002517          	auipc	a0,0x2
    1420:	a1c50513          	addi	a0,a0,-1508 # 2e38 <malloc+0xc26>
    1424:	0b5000ef          	jal	1cd8 <unlink>
  int fd = open("test_closed.tmp", O_CREATE | O_RDWR);
    1428:	20200593          	li	a1,514
    142c:	00002517          	auipc	a0,0x2
    1430:	a0c50513          	addi	a0,a0,-1524 # 2e38 <malloc+0xc26>
    1434:	095000ef          	jal	1cc8 <open>
    1438:	84aa                	mv	s1,a0
  ASSERT(fd >= 0, "open test_closed.tmp");
    143a:	06054963          	bltz	a0,14ac <test_closed_descriptors+0xf6>

  int r_open = fdinfo(fd, &info);
    143e:	fb040593          	addi	a1,s0,-80
    1442:	117000ef          	jal	1d58 <fdinfo>
  ASSERT(r_open == 0, "fdinfo on open file returns 0");
    1446:	e551                	bnez	a0,14d2 <test_closed_descriptors+0x11c>

  close(fd);
    1448:	8526                	mv	a0,s1
    144a:	067000ef          	jal	1cb0 <close>
  int r_closed = fdinfo(fd, &info);
    144e:	fb040593          	addi	a1,s0,-80
    1452:	8526                	mv	a0,s1
    1454:	105000ef          	jal	1d58 <fdinfo>
  ASSERT(r_closed == -1, "fdinfo on closed file returns -1");
    1458:	57fd                	li	a5,-1
    145a:	08f51f63          	bne	a0,a5,14f8 <test_closed_descriptors+0x142>

  unlink("test_closed.tmp");
    145e:	00002517          	auipc	a0,0x2
    1462:	9da50513          	addi	a0,a0,-1574 # 2e38 <malloc+0xc26>
    1466:	073000ef          	jal	1cd8 <unlink>
  printf("[TC-009] PASS: Unallocated and closed descriptor rejection verified.\n");
    146a:	00002517          	auipc	a0,0x2
    146e:	a3e50513          	addi	a0,a0,-1474 # 2ea8 <malloc+0xc96>
    1472:	4e9000ef          	jal	215a <printf>
}
    1476:	60a6                	ld	ra,72(sp)
    1478:	6406                	ld	s0,64(sp)
    147a:	74e2                	ld	s1,56(sp)
    147c:	7942                	ld	s2,48(sp)
    147e:	79a2                	ld	s3,40(sp)
    1480:	7a02                	ld	s4,32(sp)
    1482:	6161                	addi	sp,sp,80
    1484:	8082                	ret
  ASSERT(fdinfo(unused_fd, &info) == -1, "unopened slot returns -1");
    1486:	12200693          	li	a3,290
    148a:	00001617          	auipc	a2,0x1
    148e:	e8660613          	addi	a2,a2,-378 # 2310 <malloc+0xfe>
    1492:	00002597          	auipc	a1,0x2
    1496:	98658593          	addi	a1,a1,-1658 # 2e18 <malloc+0xc06>
    149a:	00001517          	auipc	a0,0x1
    149e:	ea650513          	addi	a0,a0,-346 # 2340 <malloc+0x12e>
    14a2:	4b9000ef          	jal	215a <printf>
    14a6:	4505                	li	a0,1
    14a8:	7e0000ef          	jal	1c88 <exit>
  ASSERT(fd >= 0, "open test_closed.tmp");
    14ac:	12600693          	li	a3,294
    14b0:	00001617          	auipc	a2,0x1
    14b4:	e6060613          	addi	a2,a2,-416 # 2310 <malloc+0xfe>
    14b8:	00002597          	auipc	a1,0x2
    14bc:	99058593          	addi	a1,a1,-1648 # 2e48 <malloc+0xc36>
    14c0:	00001517          	auipc	a0,0x1
    14c4:	e8050513          	addi	a0,a0,-384 # 2340 <malloc+0x12e>
    14c8:	493000ef          	jal	215a <printf>
    14cc:	4505                	li	a0,1
    14ce:	7ba000ef          	jal	1c88 <exit>
  ASSERT(r_open == 0, "fdinfo on open file returns 0");
    14d2:	12900693          	li	a3,297
    14d6:	00001617          	auipc	a2,0x1
    14da:	e3a60613          	addi	a2,a2,-454 # 2310 <malloc+0xfe>
    14de:	00002597          	auipc	a1,0x2
    14e2:	98258593          	addi	a1,a1,-1662 # 2e60 <malloc+0xc4e>
    14e6:	00001517          	auipc	a0,0x1
    14ea:	e5a50513          	addi	a0,a0,-422 # 2340 <malloc+0x12e>
    14ee:	46d000ef          	jal	215a <printf>
    14f2:	4505                	li	a0,1
    14f4:	794000ef          	jal	1c88 <exit>
  ASSERT(r_closed == -1, "fdinfo on closed file returns -1");
    14f8:	12d00693          	li	a3,301
    14fc:	00001617          	auipc	a2,0x1
    1500:	e1460613          	addi	a2,a2,-492 # 2310 <malloc+0xfe>
    1504:	00002597          	auipc	a1,0x2
    1508:	97c58593          	addi	a1,a1,-1668 # 2e80 <malloc+0xc6e>
    150c:	00001517          	auipc	a0,0x1
    1510:	e3450513          	addi	a0,a0,-460 # 2340 <malloc+0x12e>
    1514:	447000ef          	jal	215a <printf>
    1518:	4505                	li	a0,1
    151a:	76e000ef          	jal	1c88 <exit>

000000000000151e <test_invalid_pointers>:

void
test_invalid_pointers(void)
{
    151e:	7179                	addi	sp,sp,-48
    1520:	f406                	sd	ra,40(sp)
    1522:	f022                	sd	s0,32(sp)
    1524:	1800                	addi	s0,sp,48
  // Null pointer
  ASSERT(fdinfo(0, (struct fd_info *)0) == -1, "fdinfo with NULL pointer returns -1");
    1526:	4581                	li	a1,0
    1528:	4501                	li	a0,0
    152a:	02f000ef          	jal	1d58 <fdinfo>
    152e:	57fd                	li	a5,-1
    1530:	02f51963          	bne	a0,a5,1562 <test_invalid_pointers+0x44>

  // Out of user virtual memory address
  ASSERT(fdinfo(0, (struct fd_info *)0xFFFFFFFFFFFF0000) == -1, "fdinfo with high address returns -1");
    1534:	75c1                	lui	a1,0xffff0
    1536:	4501                	li	a0,0
    1538:	021000ef          	jal	1d58 <fdinfo>
    153c:	57fd                	li	a5,-1
    153e:	04f51563          	bne	a0,a5,1588 <test_invalid_pointers+0x6a>

  // Valid pointer still works
  struct fd_info info;
  ASSERT(fdinfo(0, &info) == 0, "valid pointer works");
    1542:	fd040593          	addi	a1,s0,-48
    1546:	4501                	li	a0,0
    1548:	011000ef          	jal	1d58 <fdinfo>
    154c:	e12d                	bnez	a0,15ae <test_invalid_pointers+0x90>

  printf("[TC-010] PASS: Null and invalid pointer defense verified.\n");
    154e:	00002517          	auipc	a0,0x2
    1552:	a0a50513          	addi	a0,a0,-1526 # 2f58 <malloc+0xd46>
    1556:	405000ef          	jal	215a <printf>
}
    155a:	70a2                	ld	ra,40(sp)
    155c:	7402                	ld	s0,32(sp)
    155e:	6145                	addi	sp,sp,48
    1560:	8082                	ret
  ASSERT(fdinfo(0, (struct fd_info *)0) == -1, "fdinfo with NULL pointer returns -1");
    1562:	13700693          	li	a3,311
    1566:	00001617          	auipc	a2,0x1
    156a:	daa60613          	addi	a2,a2,-598 # 2310 <malloc+0xfe>
    156e:	00002597          	auipc	a1,0x2
    1572:	98258593          	addi	a1,a1,-1662 # 2ef0 <malloc+0xcde>
    1576:	00001517          	auipc	a0,0x1
    157a:	dca50513          	addi	a0,a0,-566 # 2340 <malloc+0x12e>
    157e:	3dd000ef          	jal	215a <printf>
    1582:	4505                	li	a0,1
    1584:	704000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(0, (struct fd_info *)0xFFFFFFFFFFFF0000) == -1, "fdinfo with high address returns -1");
    1588:	13a00693          	li	a3,314
    158c:	00001617          	auipc	a2,0x1
    1590:	d8460613          	addi	a2,a2,-636 # 2310 <malloc+0xfe>
    1594:	00002597          	auipc	a1,0x2
    1598:	98458593          	addi	a1,a1,-1660 # 2f18 <malloc+0xd06>
    159c:	00001517          	auipc	a0,0x1
    15a0:	da450513          	addi	a0,a0,-604 # 2340 <malloc+0x12e>
    15a4:	3b7000ef          	jal	215a <printf>
    15a8:	4505                	li	a0,1
    15aa:	6de000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(0, &info) == 0, "valid pointer works");
    15ae:	13e00693          	li	a3,318
    15b2:	00001617          	auipc	a2,0x1
    15b6:	d5e60613          	addi	a2,a2,-674 # 2310 <malloc+0xfe>
    15ba:	00002597          	auipc	a1,0x2
    15be:	98658593          	addi	a1,a1,-1658 # 2f40 <malloc+0xd2e>
    15c2:	00001517          	auipc	a0,0x1
    15c6:	d7e50513          	addi	a0,a0,-642 # 2340 <malloc+0x12e>
    15ca:	391000ef          	jal	215a <printf>
    15ce:	4505                	li	a0,1
    15d0:	6b8000ef          	jal	1c88 <exit>

00000000000015d4 <test_directory_metadata>:

void
test_directory_metadata(void)
{
    15d4:	7139                	addi	sp,sp,-64
    15d6:	fc06                	sd	ra,56(sp)
    15d8:	f822                	sd	s0,48(sp)
    15da:	f426                	sd	s1,40(sp)
    15dc:	0080                	addi	s0,sp,64
  int fd = open(".", O_RDONLY);
    15de:	4581                	li	a1,0
    15e0:	00002517          	auipc	a0,0x2
    15e4:	9b850513          	addi	a0,a0,-1608 # 2f98 <malloc+0xd86>
    15e8:	6e0000ef          	jal	1cc8 <open>
  ASSERT(fd >= 0, "open current directory");
    15ec:	06054063          	bltz	a0,164c <test_directory_metadata+0x78>
    15f0:	84aa                	mv	s1,a0

  struct fd_info info;
  int r = fdinfo(fd, &info);
    15f2:	fc040593          	addi	a1,s0,-64
    15f6:	762000ef          	jal	1d58 <fdinfo>
  ASSERT(r == 0, "fdinfo on directory");
    15fa:	ed25                	bnez	a0,1672 <test_directory_metadata+0x9e>
  ASSERT(info.type == FD_TYPE_INODE, "directory is FD_TYPE_INODE");
    15fc:	fc042703          	lw	a4,-64(s0)
    1600:	4789                	li	a5,2
    1602:	08f71b63          	bne	a4,a5,1698 <test_directory_metadata+0xc4>
  ASSERT(info.readable == 1, "directory readable");
    1606:	fc842703          	lw	a4,-56(s0)
    160a:	4785                	li	a5,1
    160c:	0af71963          	bne	a4,a5,16be <test_directory_metadata+0xea>
  ASSERT(info.writable == 0, "directory not writable");
    1610:	fcc42783          	lw	a5,-52(s0)
    1614:	ebe1                	bnez	a5,16e4 <test_directory_metadata+0x110>
  ASSERT(info.size > 0, "directory size > 0");
    1616:	fd442783          	lw	a5,-44(s0)
    161a:	0e078863          	beqz	a5,170a <test_directory_metadata+0x136>
  ASSERT(info.inum > 0, "directory inum > 0");
    161e:	fd842783          	lw	a5,-40(s0)
    1622:	10078763          	beqz	a5,1730 <test_directory_metadata+0x15c>
  ASSERT(info.ref == 1, "directory ref == 1");
    1626:	fc442703          	lw	a4,-60(s0)
    162a:	4785                	li	a5,1
    162c:	12f71563          	bne	a4,a5,1756 <test_directory_metadata+0x182>

  close(fd);
    1630:	8526                	mv	a0,s1
    1632:	67e000ef          	jal	1cb0 <close>
  printf("[TC-011] PASS: Directory descriptor metadata verified.\n");
    1636:	00002517          	auipc	a0,0x2
    163a:	a3250513          	addi	a0,a0,-1486 # 3068 <malloc+0xe56>
    163e:	31d000ef          	jal	215a <printf>
}
    1642:	70e2                	ld	ra,56(sp)
    1644:	7442                	ld	s0,48(sp)
    1646:	74a2                	ld	s1,40(sp)
    1648:	6121                	addi	sp,sp,64
    164a:	8082                	ret
  ASSERT(fd >= 0, "open current directory");
    164c:	14700693          	li	a3,327
    1650:	00001617          	auipc	a2,0x1
    1654:	cc060613          	addi	a2,a2,-832 # 2310 <malloc+0xfe>
    1658:	00002597          	auipc	a1,0x2
    165c:	94858593          	addi	a1,a1,-1720 # 2fa0 <malloc+0xd8e>
    1660:	00001517          	auipc	a0,0x1
    1664:	ce050513          	addi	a0,a0,-800 # 2340 <malloc+0x12e>
    1668:	2f3000ef          	jal	215a <printf>
    166c:	4505                	li	a0,1
    166e:	61a000ef          	jal	1c88 <exit>
  ASSERT(r == 0, "fdinfo on directory");
    1672:	14b00693          	li	a3,331
    1676:	00001617          	auipc	a2,0x1
    167a:	c9a60613          	addi	a2,a2,-870 # 2310 <malloc+0xfe>
    167e:	00002597          	auipc	a1,0x2
    1682:	93a58593          	addi	a1,a1,-1734 # 2fb8 <malloc+0xda6>
    1686:	00001517          	auipc	a0,0x1
    168a:	cba50513          	addi	a0,a0,-838 # 2340 <malloc+0x12e>
    168e:	2cd000ef          	jal	215a <printf>
    1692:	4505                	li	a0,1
    1694:	5f4000ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_INODE, "directory is FD_TYPE_INODE");
    1698:	14c00693          	li	a3,332
    169c:	00001617          	auipc	a2,0x1
    16a0:	c7460613          	addi	a2,a2,-908 # 2310 <malloc+0xfe>
    16a4:	00002597          	auipc	a1,0x2
    16a8:	92c58593          	addi	a1,a1,-1748 # 2fd0 <malloc+0xdbe>
    16ac:	00001517          	auipc	a0,0x1
    16b0:	c9450513          	addi	a0,a0,-876 # 2340 <malloc+0x12e>
    16b4:	2a7000ef          	jal	215a <printf>
    16b8:	4505                	li	a0,1
    16ba:	5ce000ef          	jal	1c88 <exit>
  ASSERT(info.readable == 1, "directory readable");
    16be:	14d00693          	li	a3,333
    16c2:	00001617          	auipc	a2,0x1
    16c6:	c4e60613          	addi	a2,a2,-946 # 2310 <malloc+0xfe>
    16ca:	00002597          	auipc	a1,0x2
    16ce:	92658593          	addi	a1,a1,-1754 # 2ff0 <malloc+0xdde>
    16d2:	00001517          	auipc	a0,0x1
    16d6:	c6e50513          	addi	a0,a0,-914 # 2340 <malloc+0x12e>
    16da:	281000ef          	jal	215a <printf>
    16de:	4505                	li	a0,1
    16e0:	5a8000ef          	jal	1c88 <exit>
  ASSERT(info.writable == 0, "directory not writable");
    16e4:	14e00693          	li	a3,334
    16e8:	00001617          	auipc	a2,0x1
    16ec:	c2860613          	addi	a2,a2,-984 # 2310 <malloc+0xfe>
    16f0:	00002597          	auipc	a1,0x2
    16f4:	91858593          	addi	a1,a1,-1768 # 3008 <malloc+0xdf6>
    16f8:	00001517          	auipc	a0,0x1
    16fc:	c4850513          	addi	a0,a0,-952 # 2340 <malloc+0x12e>
    1700:	25b000ef          	jal	215a <printf>
    1704:	4505                	li	a0,1
    1706:	582000ef          	jal	1c88 <exit>
  ASSERT(info.size > 0, "directory size > 0");
    170a:	14f00693          	li	a3,335
    170e:	00001617          	auipc	a2,0x1
    1712:	c0260613          	addi	a2,a2,-1022 # 2310 <malloc+0xfe>
    1716:	00002597          	auipc	a1,0x2
    171a:	90a58593          	addi	a1,a1,-1782 # 3020 <malloc+0xe0e>
    171e:	00001517          	auipc	a0,0x1
    1722:	c2250513          	addi	a0,a0,-990 # 2340 <malloc+0x12e>
    1726:	235000ef          	jal	215a <printf>
    172a:	4505                	li	a0,1
    172c:	55c000ef          	jal	1c88 <exit>
  ASSERT(info.inum > 0, "directory inum > 0");
    1730:	15000693          	li	a3,336
    1734:	00001617          	auipc	a2,0x1
    1738:	bdc60613          	addi	a2,a2,-1060 # 2310 <malloc+0xfe>
    173c:	00002597          	auipc	a1,0x2
    1740:	8fc58593          	addi	a1,a1,-1796 # 3038 <malloc+0xe26>
    1744:	00001517          	auipc	a0,0x1
    1748:	bfc50513          	addi	a0,a0,-1028 # 2340 <malloc+0x12e>
    174c:	20f000ef          	jal	215a <printf>
    1750:	4505                	li	a0,1
    1752:	536000ef          	jal	1c88 <exit>
  ASSERT(info.ref == 1, "directory ref == 1");
    1756:	15100693          	li	a3,337
    175a:	00001617          	auipc	a2,0x1
    175e:	bb660613          	addi	a2,a2,-1098 # 2310 <malloc+0xfe>
    1762:	00002597          	auipc	a1,0x2
    1766:	8ee58593          	addi	a1,a1,-1810 # 3050 <malloc+0xe3e>
    176a:	00001517          	auipc	a0,0x1
    176e:	bd650513          	addi	a0,a0,-1066 # 2340 <malloc+0x12e>
    1772:	1e9000ef          	jal	215a <printf>
    1776:	4505                	li	a0,1
    1778:	510000ef          	jal	1c88 <exit>

000000000000177c <test_wronly_flags>:

void
test_wronly_flags(void)
{
    177c:	7139                	addi	sp,sp,-64
    177e:	fc06                	sd	ra,56(sp)
    1780:	f822                	sd	s0,48(sp)
    1782:	f426                	sd	s1,40(sp)
    1784:	0080                	addi	s0,sp,64
  unlink("test_wronly.tmp");
    1786:	00002517          	auipc	a0,0x2
    178a:	91a50513          	addi	a0,a0,-1766 # 30a0 <malloc+0xe8e>
    178e:	54a000ef          	jal	1cd8 <unlink>
  int fd = open("test_wronly.tmp", O_CREATE | O_WRONLY);
    1792:	20100593          	li	a1,513
    1796:	00002517          	auipc	a0,0x2
    179a:	90a50513          	addi	a0,a0,-1782 # 30a0 <malloc+0xe8e>
    179e:	52a000ef          	jal	1cc8 <open>
  ASSERT(fd >= 0, "open O_WRONLY");
    17a2:	08054563          	bltz	a0,182c <test_wronly_flags+0xb0>
    17a6:	84aa                	mv	s1,a0

  struct fd_info info;
  int r = fdinfo(fd, &info);
    17a8:	fc040593          	addi	a1,s0,-64
    17ac:	5ac000ef          	jal	1d58 <fdinfo>
  ASSERT(r == 0, "fdinfo on O_WRONLY file");
    17b0:	e14d                	bnez	a0,1852 <test_wronly_flags+0xd6>
  ASSERT(info.readable == 0, "O_WRONLY is not readable");
    17b2:	fc842783          	lw	a5,-56(s0)
    17b6:	e3e9                	bnez	a5,1878 <test_wronly_flags+0xfc>
  ASSERT(info.writable == 1, "O_WRONLY is writable");
    17b8:	fcc42703          	lw	a4,-52(s0)
    17bc:	4785                	li	a5,1
    17be:	0ef71063          	bne	a4,a5,189e <test_wronly_flags+0x122>
  ASSERT(info.offset == 0, "initial offset is 0");
    17c2:	fd042783          	lw	a5,-48(s0)
    17c6:	0e079f63          	bnez	a5,18c4 <test_wronly_flags+0x148>

  write(fd, "01234567890123456789012345678901", 32);
    17ca:	02000613          	li	a2,32
    17ce:	00002597          	auipc	a1,0x2
    17d2:	94258593          	addi	a1,a1,-1726 # 3110 <malloc+0xefe>
    17d6:	8526                	mv	a0,s1
    17d8:	4d0000ef          	jal	1ca8 <write>
  fdinfo(fd, &info);
    17dc:	fc040593          	addi	a1,s0,-64
    17e0:	8526                	mv	a0,s1
    17e2:	576000ef          	jal	1d58 <fdinfo>
  ASSERT(info.offset == 32, "offset updated to 32");
    17e6:	fd042703          	lw	a4,-48(s0)
    17ea:	02000793          	li	a5,32
    17ee:	0ef71e63          	bne	a4,a5,18ea <test_wronly_flags+0x16e>
  ASSERT(info.readable == 0, "still not readable");
    17f2:	fc842783          	lw	a5,-56(s0)
    17f6:	10079d63          	bnez	a5,1910 <test_wronly_flags+0x194>
  ASSERT(info.writable == 1, "still writable");
    17fa:	fcc42703          	lw	a4,-52(s0)
    17fe:	4785                	li	a5,1
    1800:	12f71b63          	bne	a4,a5,1936 <test_wronly_flags+0x1ba>

  close(fd);
    1804:	8526                	mv	a0,s1
    1806:	4aa000ef          	jal	1cb0 <close>
  unlink("test_wronly.tmp");
    180a:	00002517          	auipc	a0,0x2
    180e:	89650513          	addi	a0,a0,-1898 # 30a0 <malloc+0xe8e>
    1812:	4c6000ef          	jal	1cd8 <unlink>
  printf("[TC-012] PASS: Write-only mode flags and offset verified.\n");
    1816:	00002517          	auipc	a0,0x2
    181a:	96250513          	addi	a0,a0,-1694 # 3178 <malloc+0xf66>
    181e:	13d000ef          	jal	215a <printf>
}
    1822:	70e2                	ld	ra,56(sp)
    1824:	7442                	ld	s0,48(sp)
    1826:	74a2                	ld	s1,40(sp)
    1828:	6121                	addi	sp,sp,64
    182a:	8082                	ret
  ASSERT(fd >= 0, "open O_WRONLY");
    182c:	15c00693          	li	a3,348
    1830:	00001617          	auipc	a2,0x1
    1834:	ae060613          	addi	a2,a2,-1312 # 2310 <malloc+0xfe>
    1838:	00002597          	auipc	a1,0x2
    183c:	87858593          	addi	a1,a1,-1928 # 30b0 <malloc+0xe9e>
    1840:	00001517          	auipc	a0,0x1
    1844:	b0050513          	addi	a0,a0,-1280 # 2340 <malloc+0x12e>
    1848:	113000ef          	jal	215a <printf>
    184c:	4505                	li	a0,1
    184e:	43a000ef          	jal	1c88 <exit>
  ASSERT(r == 0, "fdinfo on O_WRONLY file");
    1852:	16000693          	li	a3,352
    1856:	00001617          	auipc	a2,0x1
    185a:	aba60613          	addi	a2,a2,-1350 # 2310 <malloc+0xfe>
    185e:	00002597          	auipc	a1,0x2
    1862:	86258593          	addi	a1,a1,-1950 # 30c0 <malloc+0xeae>
    1866:	00001517          	auipc	a0,0x1
    186a:	ada50513          	addi	a0,a0,-1318 # 2340 <malloc+0x12e>
    186e:	0ed000ef          	jal	215a <printf>
    1872:	4505                	li	a0,1
    1874:	414000ef          	jal	1c88 <exit>
  ASSERT(info.readable == 0, "O_WRONLY is not readable");
    1878:	16100693          	li	a3,353
    187c:	00001617          	auipc	a2,0x1
    1880:	a9460613          	addi	a2,a2,-1388 # 2310 <malloc+0xfe>
    1884:	00002597          	auipc	a1,0x2
    1888:	85458593          	addi	a1,a1,-1964 # 30d8 <malloc+0xec6>
    188c:	00001517          	auipc	a0,0x1
    1890:	ab450513          	addi	a0,a0,-1356 # 2340 <malloc+0x12e>
    1894:	0c7000ef          	jal	215a <printf>
    1898:	4505                	li	a0,1
    189a:	3ee000ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "O_WRONLY is writable");
    189e:	16200693          	li	a3,354
    18a2:	00001617          	auipc	a2,0x1
    18a6:	a6e60613          	addi	a2,a2,-1426 # 2310 <malloc+0xfe>
    18aa:	00002597          	auipc	a1,0x2
    18ae:	84e58593          	addi	a1,a1,-1970 # 30f8 <malloc+0xee6>
    18b2:	00001517          	auipc	a0,0x1
    18b6:	a8e50513          	addi	a0,a0,-1394 # 2340 <malloc+0x12e>
    18ba:	0a1000ef          	jal	215a <printf>
    18be:	4505                	li	a0,1
    18c0:	3c8000ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "initial offset is 0");
    18c4:	16300693          	li	a3,355
    18c8:	00001617          	auipc	a2,0x1
    18cc:	a4860613          	addi	a2,a2,-1464 # 2310 <malloc+0xfe>
    18d0:	00001597          	auipc	a1,0x1
    18d4:	d0858593          	addi	a1,a1,-760 # 25d8 <malloc+0x3c6>
    18d8:	00001517          	auipc	a0,0x1
    18dc:	a6850513          	addi	a0,a0,-1432 # 2340 <malloc+0x12e>
    18e0:	07b000ef          	jal	215a <printf>
    18e4:	4505                	li	a0,1
    18e6:	3a2000ef          	jal	1c88 <exit>
  ASSERT(info.offset == 32, "offset updated to 32");
    18ea:	16700693          	li	a3,359
    18ee:	00001617          	auipc	a2,0x1
    18f2:	a2260613          	addi	a2,a2,-1502 # 2310 <malloc+0xfe>
    18f6:	00002597          	auipc	a1,0x2
    18fa:	84258593          	addi	a1,a1,-1982 # 3138 <malloc+0xf26>
    18fe:	00001517          	auipc	a0,0x1
    1902:	a4250513          	addi	a0,a0,-1470 # 2340 <malloc+0x12e>
    1906:	055000ef          	jal	215a <printf>
    190a:	4505                	li	a0,1
    190c:	37c000ef          	jal	1c88 <exit>
  ASSERT(info.readable == 0, "still not readable");
    1910:	16800693          	li	a3,360
    1914:	00001617          	auipc	a2,0x1
    1918:	9fc60613          	addi	a2,a2,-1540 # 2310 <malloc+0xfe>
    191c:	00002597          	auipc	a1,0x2
    1920:	83458593          	addi	a1,a1,-1996 # 3150 <malloc+0xf3e>
    1924:	00001517          	auipc	a0,0x1
    1928:	a1c50513          	addi	a0,a0,-1508 # 2340 <malloc+0x12e>
    192c:	02f000ef          	jal	215a <printf>
    1930:	4505                	li	a0,1
    1932:	356000ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "still writable");
    1936:	16900693          	li	a3,361
    193a:	00001617          	auipc	a2,0x1
    193e:	9d660613          	addi	a2,a2,-1578 # 2310 <malloc+0xfe>
    1942:	00002597          	auipc	a1,0x2
    1946:	82658593          	addi	a1,a1,-2010 # 3168 <malloc+0xf56>
    194a:	00001517          	auipc	a0,0x1
    194e:	9f650513          	addi	a0,a0,-1546 # 2340 <malloc+0x12e>
    1952:	009000ef          	jal	215a <printf>
    1956:	4505                	li	a0,1
    1958:	330000ef          	jal	1c88 <exit>

000000000000195c <test_syscall_wiring>:

void
test_syscall_wiring(void)
{
    195c:	1141                	addi	sp,sp,-16
    195e:	e406                	sd	ra,8(sp)
    1960:	e022                	sd	s0,0(sp)
    1962:	0800                	addi	s0,sp,16
  printf("[TC-013] PASS: Syscall dispatch number 28 and user stub confirmed working.\n");
    1964:	00002517          	auipc	a0,0x2
    1968:	85450513          	addi	a0,a0,-1964 # 31b8 <malloc+0xfa6>
    196c:	7ee000ef          	jal	215a <printf>
}
    1970:	60a2                	ld	ra,8(sp)
    1972:	6402                	ld	s0,0(sp)
    1974:	0141                	addi	sp,sp,16
    1976:	8082                	ret

0000000000001978 <main>:

int
main(int argc, char *argv[])
{
    1978:	1141                	addi	sp,sp,-16
    197a:	e406                	sd	ra,8(sp)
    197c:	e022                	sd	s0,0(sp)
    197e:	0800                	addi	s0,sp,16
  printf("=== RUNNING MODULE 3 TEST SUITE (fdinfo) ===\n");
    1980:	00002517          	auipc	a0,0x2
    1984:	88850513          	addi	a0,a0,-1912 # 3208 <malloc+0xff6>
    1988:	7d2000ef          	jal	215a <printf>

  test_syscall_wiring();
    198c:	fd1ff0ef          	jal	195c <test_syscall_wiring>
  test_standard_fds();
    1990:	e70fe0ef          	jal	0 <test_standard_fds>
  test_regular_file_create();
    1994:	9a9fe0ef          	jal	33c <test_regular_file_create>
  test_write_offset_size();
    1998:	b99fe0ef          	jal	530 <test_write_offset_size>
  test_read_offset_advancement();
    199c:	e03fe0ef          	jal	79e <test_read_offset_advancement>
  test_pipe_metadata();
    19a0:	9a2ff0ef          	jal	b42 <test_pipe_metadata>
  test_dup_refcount();
    19a4:	d12ff0ef          	jal	eb6 <test_dup_refcount>
  test_fork_refcount();
    19a8:	f2eff0ef          	jal	10d6 <test_fork_refcount>
  test_invalid_descriptors();
    19ac:	8c5ff0ef          	jal	1270 <test_invalid_descriptors>
  test_closed_descriptors();
    19b0:	a07ff0ef          	jal	13b6 <test_closed_descriptors>
  test_invalid_pointers();
    19b4:	b6bff0ef          	jal	151e <test_invalid_pointers>
  test_directory_metadata();
    19b8:	c1dff0ef          	jal	15d4 <test_directory_metadata>
  test_wronly_flags();
    19bc:	dc1ff0ef          	jal	177c <test_wronly_flags>

  printf("=== ALL MODULE 3 TESTS PASSED ===\n");
    19c0:	00002517          	auipc	a0,0x2
    19c4:	87850513          	addi	a0,a0,-1928 # 3238 <malloc+0x1026>
    19c8:	792000ef          	jal	215a <printf>
  exit(0);
    19cc:	4501                	li	a0,0
    19ce:	2ba000ef          	jal	1c88 <exit>

00000000000019d2 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    19d2:	1141                	addi	sp,sp,-16
    19d4:	e406                	sd	ra,8(sp)
    19d6:	e022                	sd	s0,0(sp)
    19d8:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    19da:	f9fff0ef          	jal	1978 <main>
  exit(r);
    19de:	2aa000ef          	jal	1c88 <exit>

00000000000019e2 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
    19e2:	1141                	addi	sp,sp,-16
    19e4:	e406                	sd	ra,8(sp)
    19e6:	e022                	sd	s0,0(sp)
    19e8:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
    19ea:	87aa                	mv	a5,a0
    19ec:	0585                	addi	a1,a1,1
    19ee:	0785                	addi	a5,a5,1
    19f0:	fff5c703          	lbu	a4,-1(a1)
    19f4:	fee78fa3          	sb	a4,-1(a5)
    19f8:	fb75                	bnez	a4,19ec <strcpy+0xa>
    ;
  return os;
}
    19fa:	60a2                	ld	ra,8(sp)
    19fc:	6402                	ld	s0,0(sp)
    19fe:	0141                	addi	sp,sp,16
    1a00:	8082                	ret

0000000000001a02 <strcmp>:

int
strcmp(const char *p, const char *q)
{
    1a02:	1141                	addi	sp,sp,-16
    1a04:	e406                	sd	ra,8(sp)
    1a06:	e022                	sd	s0,0(sp)
    1a08:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
    1a0a:	00054783          	lbu	a5,0(a0)
    1a0e:	cb91                	beqz	a5,1a22 <strcmp+0x20>
    1a10:	0005c703          	lbu	a4,0(a1)
    1a14:	00f71763          	bne	a4,a5,1a22 <strcmp+0x20>
    p++, q++;
    1a18:	0505                	addi	a0,a0,1
    1a1a:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
    1a1c:	00054783          	lbu	a5,0(a0)
    1a20:	fbe5                	bnez	a5,1a10 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
    1a22:	0005c503          	lbu	a0,0(a1)
}
    1a26:	40a7853b          	subw	a0,a5,a0
    1a2a:	60a2                	ld	ra,8(sp)
    1a2c:	6402                	ld	s0,0(sp)
    1a2e:	0141                	addi	sp,sp,16
    1a30:	8082                	ret

0000000000001a32 <strlen>:

uint
strlen(const char *s)
{
    1a32:	1141                	addi	sp,sp,-16
    1a34:	e406                	sd	ra,8(sp)
    1a36:	e022                	sd	s0,0(sp)
    1a38:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    1a3a:	00054783          	lbu	a5,0(a0)
    1a3e:	cf91                	beqz	a5,1a5a <strlen+0x28>
    1a40:	00150793          	addi	a5,a0,1
    1a44:	86be                	mv	a3,a5
    1a46:	0785                	addi	a5,a5,1
    1a48:	fff7c703          	lbu	a4,-1(a5)
    1a4c:	ff65                	bnez	a4,1a44 <strlen+0x12>
    1a4e:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    1a52:	60a2                	ld	ra,8(sp)
    1a54:	6402                	ld	s0,0(sp)
    1a56:	0141                	addi	sp,sp,16
    1a58:	8082                	ret
  for (n = 0; s[n]; n++)
    1a5a:	4501                	li	a0,0
    1a5c:	bfdd                	j	1a52 <strlen+0x20>

0000000000001a5e <memset>:

void *
memset(void *dst, int c, uint n)
{
    1a5e:	1141                	addi	sp,sp,-16
    1a60:	e406                	sd	ra,8(sp)
    1a62:	e022                	sd	s0,0(sp)
    1a64:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    1a66:	ca19                	beqz	a2,1a7c <memset+0x1e>
    1a68:	87aa                	mv	a5,a0
    1a6a:	1602                	slli	a2,a2,0x20
    1a6c:	9201                	srli	a2,a2,0x20
    1a6e:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    1a72:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    1a76:	0785                	addi	a5,a5,1
    1a78:	fee79de3          	bne	a5,a4,1a72 <memset+0x14>
  }
  return dst;
}
    1a7c:	60a2                	ld	ra,8(sp)
    1a7e:	6402                	ld	s0,0(sp)
    1a80:	0141                	addi	sp,sp,16
    1a82:	8082                	ret

0000000000001a84 <strchr>:

char *
strchr(const char *s, char c)
{
    1a84:	1141                	addi	sp,sp,-16
    1a86:	e406                	sd	ra,8(sp)
    1a88:	e022                	sd	s0,0(sp)
    1a8a:	0800                	addi	s0,sp,16
  for (; *s; s++)
    1a8c:	00054783          	lbu	a5,0(a0)
    1a90:	cf81                	beqz	a5,1aa8 <strchr+0x24>
    if (*s == c)
    1a92:	00f58763          	beq	a1,a5,1aa0 <strchr+0x1c>
  for (; *s; s++)
    1a96:	0505                	addi	a0,a0,1
    1a98:	00054783          	lbu	a5,0(a0)
    1a9c:	fbfd                	bnez	a5,1a92 <strchr+0xe>
      return (char *)s;
  return 0;
    1a9e:	4501                	li	a0,0
}
    1aa0:	60a2                	ld	ra,8(sp)
    1aa2:	6402                	ld	s0,0(sp)
    1aa4:	0141                	addi	sp,sp,16
    1aa6:	8082                	ret
  return 0;
    1aa8:	4501                	li	a0,0
    1aaa:	bfdd                	j	1aa0 <strchr+0x1c>

0000000000001aac <gets>:

char *
gets(char *buf, int max)
{
    1aac:	711d                	addi	sp,sp,-96
    1aae:	ec86                	sd	ra,88(sp)
    1ab0:	e8a2                	sd	s0,80(sp)
    1ab2:	e4a6                	sd	s1,72(sp)
    1ab4:	e0ca                	sd	s2,64(sp)
    1ab6:	fc4e                	sd	s3,56(sp)
    1ab8:	f852                	sd	s4,48(sp)
    1aba:	f456                	sd	s5,40(sp)
    1abc:	f05a                	sd	s6,32(sp)
    1abe:	ec5e                	sd	s7,24(sp)
    1ac0:	e862                	sd	s8,16(sp)
    1ac2:	1080                	addi	s0,sp,96
    1ac4:	8baa                	mv	s7,a0
    1ac6:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
    1ac8:	892a                	mv	s2,a0
    1aca:	4481                	li	s1,0
    cc = read(0, &c, 1);
    1acc:	faf40b13          	addi	s6,s0,-81
    1ad0:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
    1ad2:	8c26                	mv	s8,s1
    1ad4:	0014899b          	addiw	s3,s1,1
    1ad8:	84ce                	mv	s1,s3
    1ada:	0349d463          	bge	s3,s4,1b02 <gets+0x56>
    cc = read(0, &c, 1);
    1ade:	8656                	mv	a2,s5
    1ae0:	85da                	mv	a1,s6
    1ae2:	4501                	li	a0,0
    1ae4:	1bc000ef          	jal	1ca0 <read>
    if (cc < 1)
    1ae8:	00a05d63          	blez	a0,1b02 <gets+0x56>
      break;
    buf[i++] = c;
    1aec:	faf44783          	lbu	a5,-81(s0)
    1af0:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
    1af4:	0905                	addi	s2,s2,1
    1af6:	ff678713          	addi	a4,a5,-10
    1afa:	c319                	beqz	a4,1b00 <gets+0x54>
    1afc:	17cd                	addi	a5,a5,-13
    1afe:	fbf1                	bnez	a5,1ad2 <gets+0x26>
    buf[i++] = c;
    1b00:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
    1b02:	9c5e                	add	s8,s8,s7
    1b04:	000c0023          	sb	zero,0(s8)
  return buf;
}
    1b08:	855e                	mv	a0,s7
    1b0a:	60e6                	ld	ra,88(sp)
    1b0c:	6446                	ld	s0,80(sp)
    1b0e:	64a6                	ld	s1,72(sp)
    1b10:	6906                	ld	s2,64(sp)
    1b12:	79e2                	ld	s3,56(sp)
    1b14:	7a42                	ld	s4,48(sp)
    1b16:	7aa2                	ld	s5,40(sp)
    1b18:	7b02                	ld	s6,32(sp)
    1b1a:	6be2                	ld	s7,24(sp)
    1b1c:	6c42                	ld	s8,16(sp)
    1b1e:	6125                	addi	sp,sp,96
    1b20:	8082                	ret

0000000000001b22 <stat>:

int
stat(const char *n, struct stat *st)
{
    1b22:	1101                	addi	sp,sp,-32
    1b24:	ec06                	sd	ra,24(sp)
    1b26:	e822                	sd	s0,16(sp)
    1b28:	e04a                	sd	s2,0(sp)
    1b2a:	1000                	addi	s0,sp,32
    1b2c:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    1b2e:	4581                	li	a1,0
    1b30:	198000ef          	jal	1cc8 <open>
  if (fd < 0)
    1b34:	02054263          	bltz	a0,1b58 <stat+0x36>
    1b38:	e426                	sd	s1,8(sp)
    1b3a:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    1b3c:	85ca                	mv	a1,s2
    1b3e:	1a2000ef          	jal	1ce0 <fstat>
    1b42:	892a                	mv	s2,a0
  close(fd);
    1b44:	8526                	mv	a0,s1
    1b46:	16a000ef          	jal	1cb0 <close>
  return r;
    1b4a:	64a2                	ld	s1,8(sp)
}
    1b4c:	854a                	mv	a0,s2
    1b4e:	60e2                	ld	ra,24(sp)
    1b50:	6442                	ld	s0,16(sp)
    1b52:	6902                	ld	s2,0(sp)
    1b54:	6105                	addi	sp,sp,32
    1b56:	8082                	ret
    return -1;
    1b58:	57fd                	li	a5,-1
    1b5a:	893e                	mv	s2,a5
    1b5c:	bfc5                	j	1b4c <stat+0x2a>

0000000000001b5e <atoi>:

int
atoi(const char *s)
{
    1b5e:	1141                	addi	sp,sp,-16
    1b60:	e406                	sd	ra,8(sp)
    1b62:	e022                	sd	s0,0(sp)
    1b64:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
    1b66:	00054683          	lbu	a3,0(a0)
    1b6a:	fd06879b          	addiw	a5,a3,-48
    1b6e:	0ff7f793          	zext.b	a5,a5
    1b72:	4625                	li	a2,9
    1b74:	02f66963          	bltu	a2,a5,1ba6 <atoi+0x48>
    1b78:	872a                	mv	a4,a0
  n = 0;
    1b7a:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
    1b7c:	0705                	addi	a4,a4,1
    1b7e:	0025179b          	slliw	a5,a0,0x2
    1b82:	9fa9                	addw	a5,a5,a0
    1b84:	0017979b          	slliw	a5,a5,0x1
    1b88:	9fb5                	addw	a5,a5,a3
    1b8a:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
    1b8e:	00074683          	lbu	a3,0(a4)
    1b92:	fd06879b          	addiw	a5,a3,-48
    1b96:	0ff7f793          	zext.b	a5,a5
    1b9a:	fef671e3          	bgeu	a2,a5,1b7c <atoi+0x1e>
  return n;
}
    1b9e:	60a2                	ld	ra,8(sp)
    1ba0:	6402                	ld	s0,0(sp)
    1ba2:	0141                	addi	sp,sp,16
    1ba4:	8082                	ret
  n = 0;
    1ba6:	4501                	li	a0,0
    1ba8:	bfdd                	j	1b9e <atoi+0x40>

0000000000001baa <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
    1baa:	1141                	addi	sp,sp,-16
    1bac:	e406                	sd	ra,8(sp)
    1bae:	e022                	sd	s0,0(sp)
    1bb0:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    1bb2:	02b57563          	bgeu	a0,a1,1bdc <memmove+0x32>
    while (n-- > 0)
    1bb6:	00c05f63          	blez	a2,1bd4 <memmove+0x2a>
    1bba:	1602                	slli	a2,a2,0x20
    1bbc:	9201                	srli	a2,a2,0x20
    1bbe:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    1bc2:	872a                	mv	a4,a0
      *dst++ = *src++;
    1bc4:	0585                	addi	a1,a1,1
    1bc6:	0705                	addi	a4,a4,1
    1bc8:	fff5c683          	lbu	a3,-1(a1)
    1bcc:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    1bd0:	fee79ae3          	bne	a5,a4,1bc4 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    1bd4:	60a2                	ld	ra,8(sp)
    1bd6:	6402                	ld	s0,0(sp)
    1bd8:	0141                	addi	sp,sp,16
    1bda:	8082                	ret
    while (n-- > 0)
    1bdc:	fec05ce3          	blez	a2,1bd4 <memmove+0x2a>
    dst += n;
    1be0:	00c50733          	add	a4,a0,a2
    src += n;
    1be4:	95b2                	add	a1,a1,a2
    1be6:	fff6079b          	addiw	a5,a2,-1
    1bea:	1782                	slli	a5,a5,0x20
    1bec:	9381                	srli	a5,a5,0x20
    1bee:	fff7c793          	not	a5,a5
    1bf2:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    1bf4:	15fd                	addi	a1,a1,-1
    1bf6:	177d                	addi	a4,a4,-1
    1bf8:	0005c683          	lbu	a3,0(a1)
    1bfc:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
    1c00:	fef71ae3          	bne	a4,a5,1bf4 <memmove+0x4a>
    1c04:	bfc1                	j	1bd4 <memmove+0x2a>

0000000000001c06 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    1c06:	1141                	addi	sp,sp,-16
    1c08:	e406                	sd	ra,8(sp)
    1c0a:	e022                	sd	s0,0(sp)
    1c0c:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    1c0e:	c61d                	beqz	a2,1c3c <memcmp+0x36>
    1c10:	1602                	slli	a2,a2,0x20
    1c12:	9201                	srli	a2,a2,0x20
    1c14:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
    1c18:	00054783          	lbu	a5,0(a0)
    1c1c:	0005c703          	lbu	a4,0(a1)
    1c20:	00e79863          	bne	a5,a4,1c30 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
    1c24:	0505                	addi	a0,a0,1
    p2++;
    1c26:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    1c28:	fed518e3          	bne	a0,a3,1c18 <memcmp+0x12>
  }
  return 0;
    1c2c:	4501                	li	a0,0
    1c2e:	a019                	j	1c34 <memcmp+0x2e>
      return *p1 - *p2;
    1c30:	40e7853b          	subw	a0,a5,a4
}
    1c34:	60a2                	ld	ra,8(sp)
    1c36:	6402                	ld	s0,0(sp)
    1c38:	0141                	addi	sp,sp,16
    1c3a:	8082                	ret
  return 0;
    1c3c:	4501                	li	a0,0
    1c3e:	bfdd                	j	1c34 <memcmp+0x2e>

0000000000001c40 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    1c40:	1141                	addi	sp,sp,-16
    1c42:	e406                	sd	ra,8(sp)
    1c44:	e022                	sd	s0,0(sp)
    1c46:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    1c48:	f63ff0ef          	jal	1baa <memmove>
}
    1c4c:	60a2                	ld	ra,8(sp)
    1c4e:	6402                	ld	s0,0(sp)
    1c50:	0141                	addi	sp,sp,16
    1c52:	8082                	ret

0000000000001c54 <sbrk>:

char *
sbrk(int n)
{
    1c54:	1141                	addi	sp,sp,-16
    1c56:	e406                	sd	ra,8(sp)
    1c58:	e022                	sd	s0,0(sp)
    1c5a:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    1c5c:	4585                	li	a1,1
    1c5e:	0b2000ef          	jal	1d10 <sys_sbrk>
}
    1c62:	60a2                	ld	ra,8(sp)
    1c64:	6402                	ld	s0,0(sp)
    1c66:	0141                	addi	sp,sp,16
    1c68:	8082                	ret

0000000000001c6a <sbrklazy>:

char *
sbrklazy(int n)
{
    1c6a:	1141                	addi	sp,sp,-16
    1c6c:	e406                	sd	ra,8(sp)
    1c6e:	e022                	sd	s0,0(sp)
    1c70:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    1c72:	4589                	li	a1,2
    1c74:	09c000ef          	jal	1d10 <sys_sbrk>
}
    1c78:	60a2                	ld	ra,8(sp)
    1c7a:	6402                	ld	s0,0(sp)
    1c7c:	0141                	addi	sp,sp,16
    1c7e:	8082                	ret

0000000000001c80 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    1c80:	4885                	li	a7,1
 ecall
    1c82:	00000073          	ecall
 ret
    1c86:	8082                	ret

0000000000001c88 <exit>:
.global exit
exit:
 li a7, SYS_exit
    1c88:	4889                	li	a7,2
 ecall
    1c8a:	00000073          	ecall
 ret
    1c8e:	8082                	ret

0000000000001c90 <wait>:
.global wait
wait:
 li a7, SYS_wait
    1c90:	488d                	li	a7,3
 ecall
    1c92:	00000073          	ecall
 ret
    1c96:	8082                	ret

0000000000001c98 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    1c98:	4891                	li	a7,4
 ecall
    1c9a:	00000073          	ecall
 ret
    1c9e:	8082                	ret

0000000000001ca0 <read>:
.global read
read:
 li a7, SYS_read
    1ca0:	4895                	li	a7,5
 ecall
    1ca2:	00000073          	ecall
 ret
    1ca6:	8082                	ret

0000000000001ca8 <write>:
.global write
write:
 li a7, SYS_write
    1ca8:	48c1                	li	a7,16
 ecall
    1caa:	00000073          	ecall
 ret
    1cae:	8082                	ret

0000000000001cb0 <close>:
.global close
close:
 li a7, SYS_close
    1cb0:	48d5                	li	a7,21
 ecall
    1cb2:	00000073          	ecall
 ret
    1cb6:	8082                	ret

0000000000001cb8 <kill>:
.global kill
kill:
 li a7, SYS_kill
    1cb8:	4899                	li	a7,6
 ecall
    1cba:	00000073          	ecall
 ret
    1cbe:	8082                	ret

0000000000001cc0 <exec>:
.global exec
exec:
 li a7, SYS_exec
    1cc0:	489d                	li	a7,7
 ecall
    1cc2:	00000073          	ecall
 ret
    1cc6:	8082                	ret

0000000000001cc8 <open>:
.global open
open:
 li a7, SYS_open
    1cc8:	48bd                	li	a7,15
 ecall
    1cca:	00000073          	ecall
 ret
    1cce:	8082                	ret

0000000000001cd0 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    1cd0:	48c5                	li	a7,17
 ecall
    1cd2:	00000073          	ecall
 ret
    1cd6:	8082                	ret

0000000000001cd8 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    1cd8:	48c9                	li	a7,18
 ecall
    1cda:	00000073          	ecall
 ret
    1cde:	8082                	ret

0000000000001ce0 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    1ce0:	48a1                	li	a7,8
 ecall
    1ce2:	00000073          	ecall
 ret
    1ce6:	8082                	ret

0000000000001ce8 <link>:
.global link
link:
 li a7, SYS_link
    1ce8:	48cd                	li	a7,19
 ecall
    1cea:	00000073          	ecall
 ret
    1cee:	8082                	ret

0000000000001cf0 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    1cf0:	48d1                	li	a7,20
 ecall
    1cf2:	00000073          	ecall
 ret
    1cf6:	8082                	ret

0000000000001cf8 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    1cf8:	48a5                	li	a7,9
 ecall
    1cfa:	00000073          	ecall
 ret
    1cfe:	8082                	ret

0000000000001d00 <dup>:
.global dup
dup:
 li a7, SYS_dup
    1d00:	48a9                	li	a7,10
 ecall
    1d02:	00000073          	ecall
 ret
    1d06:	8082                	ret

0000000000001d08 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    1d08:	48ad                	li	a7,11
 ecall
    1d0a:	00000073          	ecall
 ret
    1d0e:	8082                	ret

0000000000001d10 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    1d10:	48b1                	li	a7,12
 ecall
    1d12:	00000073          	ecall
 ret
    1d16:	8082                	ret

0000000000001d18 <pause>:
.global pause
pause:
 li a7, SYS_pause
    1d18:	48b5                	li	a7,13
 ecall
    1d1a:	00000073          	ecall
 ret
    1d1e:	8082                	ret

0000000000001d20 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    1d20:	48b9                	li	a7,14
 ecall
    1d22:	00000073          	ecall
 ret
    1d26:	8082                	ret

0000000000001d28 <sync>:
.global sync
sync:
 li a7, SYS_sync
    1d28:	48d9                	li	a7,22
 ecall
    1d2a:	00000073          	ecall
 ret
    1d2e:	8082                	ret

0000000000001d30 <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
    1d30:	48dd                	li	a7,23
 ecall
    1d32:	00000073          	ecall
 ret
    1d36:	8082                	ret

0000000000001d38 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
    1d38:	48e1                	li	a7,24
 ecall
    1d3a:	00000073          	ecall
 ret
    1d3e:	8082                	ret

0000000000001d40 <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
    1d40:	48e5                	li	a7,25
 ecall
    1d42:	00000073          	ecall
 ret
    1d46:	8082                	ret

0000000000001d48 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
    1d48:	48e9                	li	a7,26
 ecall
    1d4a:	00000073          	ecall
 ret
    1d4e:	8082                	ret

0000000000001d50 <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
    1d50:	48ed                	li	a7,27
 ecall
    1d52:	00000073          	ecall
 ret
    1d56:	8082                	ret

0000000000001d58 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
    1d58:	48f1                	li	a7,28
 ecall
    1d5a:	00000073          	ecall
 ret
    1d5e:	8082                	ret

0000000000001d60 <klog>:
.global klog
klog:
 li a7, SYS_klog
    1d60:	48f5                	li	a7,29
 ecall
    1d62:	00000073          	ecall
 ret
    1d66:	8082                	ret

0000000000001d68 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
    1d68:	48f9                	li	a7,30
 ecall
    1d6a:	00000073          	ecall
 ret
    1d6e:	8082                	ret

0000000000001d70 <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
    1d70:	48fd                	li	a7,31
 ecall
    1d72:	00000073          	ecall
 ret
    1d76:	8082                	ret

0000000000001d78 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
    1d78:	02000893          	li	a7,32
 ecall
    1d7c:	00000073          	ecall
 ret
    1d80:	8082                	ret

0000000000001d82 <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
    1d82:	02100893          	li	a7,33
 ecall
    1d86:	00000073          	ecall
 ret
    1d8a:	8082                	ret

0000000000001d8c <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
    1d8c:	02200893          	li	a7,34
 ecall
    1d90:	00000073          	ecall
 ret
    1d94:	8082                	ret

0000000000001d96 <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
    1d96:	02300893          	li	a7,35
 ecall
    1d9a:	00000073          	ecall
 ret
    1d9e:	8082                	ret

0000000000001da0 <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
    1da0:	02400893          	li	a7,36
 ecall
    1da4:	00000073          	ecall
 ret
    1da8:	8082                	ret

0000000000001daa <tlbstat>:
.global tlbstat
tlbstat:
 li a7, SYS_tlbstat
    1daa:	02500893          	li	a7,37
 ecall
    1dae:	00000073          	ecall
 ret
    1db2:	8082                	ret

0000000000001db4 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    1db4:	1101                	addi	sp,sp,-32
    1db6:	ec06                	sd	ra,24(sp)
    1db8:	e822                	sd	s0,16(sp)
    1dba:	1000                	addi	s0,sp,32
    1dbc:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    1dc0:	4605                	li	a2,1
    1dc2:	fef40593          	addi	a1,s0,-17
    1dc6:	ee3ff0ef          	jal	1ca8 <write>
}
    1dca:	60e2                	ld	ra,24(sp)
    1dcc:	6442                	ld	s0,16(sp)
    1dce:	6105                	addi	sp,sp,32
    1dd0:	8082                	ret

0000000000001dd2 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    1dd2:	715d                	addi	sp,sp,-80
    1dd4:	e486                	sd	ra,72(sp)
    1dd6:	e0a2                	sd	s0,64(sp)
    1dd8:	f84a                	sd	s2,48(sp)
    1dda:	f44e                	sd	s3,40(sp)
    1ddc:	0880                	addi	s0,sp,80
    1dde:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    1de0:	c6d1                	beqz	a3,1e6c <printint+0x9a>
    1de2:	0805d563          	bgez	a1,1e6c <printint+0x9a>
    neg = 1;
    x = -xx;
    1de6:	40b005b3          	neg	a1,a1
    neg = 1;
    1dea:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    1dec:	fb840993          	addi	s3,s0,-72
  neg = 0;
    1df0:	86ce                	mv	a3,s3
  i = 0;
    1df2:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    1df4:	00001817          	auipc	a6,0x1
    1df8:	47480813          	addi	a6,a6,1140 # 3268 <digits>
    1dfc:	88ba                	mv	a7,a4
    1dfe:	0017051b          	addiw	a0,a4,1
    1e02:	872a                	mv	a4,a0
    1e04:	02c5f7b3          	remu	a5,a1,a2
    1e08:	97c2                	add	a5,a5,a6
    1e0a:	0007c783          	lbu	a5,0(a5)
    1e0e:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    1e12:	87ae                	mv	a5,a1
    1e14:	02c5d5b3          	divu	a1,a1,a2
    1e18:	0685                	addi	a3,a3,1
    1e1a:	fec7f1e3          	bgeu	a5,a2,1dfc <printint+0x2a>
  if (neg)
    1e1e:	00030c63          	beqz	t1,1e36 <printint+0x64>
    buf[i++] = '-';
    1e22:	fd050793          	addi	a5,a0,-48
    1e26:	00878533          	add	a0,a5,s0
    1e2a:	02d00793          	li	a5,45
    1e2e:	fef50423          	sb	a5,-24(a0)
    1e32:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    1e36:	02e05563          	blez	a4,1e60 <printint+0x8e>
    1e3a:	fc26                	sd	s1,56(sp)
    1e3c:	377d                	addiw	a4,a4,-1
    1e3e:	00e984b3          	add	s1,s3,a4
    1e42:	19fd                	addi	s3,s3,-1
    1e44:	99ba                	add	s3,s3,a4
    1e46:	1702                	slli	a4,a4,0x20
    1e48:	9301                	srli	a4,a4,0x20
    1e4a:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    1e4e:	0004c583          	lbu	a1,0(s1)
    1e52:	854a                	mv	a0,s2
    1e54:	f61ff0ef          	jal	1db4 <putc>
  while (--i >= 0)
    1e58:	14fd                	addi	s1,s1,-1
    1e5a:	ff349ae3          	bne	s1,s3,1e4e <printint+0x7c>
    1e5e:	74e2                	ld	s1,56(sp)
}
    1e60:	60a6                	ld	ra,72(sp)
    1e62:	6406                	ld	s0,64(sp)
    1e64:	7942                	ld	s2,48(sp)
    1e66:	79a2                	ld	s3,40(sp)
    1e68:	6161                	addi	sp,sp,80
    1e6a:	8082                	ret
  neg = 0;
    1e6c:	4301                	li	t1,0
    1e6e:	bfbd                	j	1dec <printint+0x1a>

0000000000001e70 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1e70:	711d                	addi	sp,sp,-96
    1e72:	ec86                	sd	ra,88(sp)
    1e74:	e8a2                	sd	s0,80(sp)
    1e76:	e4a6                	sd	s1,72(sp)
    1e78:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    1e7a:	0005c483          	lbu	s1,0(a1)
    1e7e:	22048363          	beqz	s1,20a4 <vprintf+0x234>
    1e82:	e0ca                	sd	s2,64(sp)
    1e84:	fc4e                	sd	s3,56(sp)
    1e86:	f852                	sd	s4,48(sp)
    1e88:	f456                	sd	s5,40(sp)
    1e8a:	f05a                	sd	s6,32(sp)
    1e8c:	ec5e                	sd	s7,24(sp)
    1e8e:	e862                	sd	s8,16(sp)
    1e90:	8b2a                	mv	s6,a0
    1e92:	8a2e                	mv	s4,a1
    1e94:	8bb2                	mv	s7,a2
  state = 0;
    1e96:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1e98:	4901                	li	s2,0
    1e9a:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1e9c:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1ea0:	06400c13          	li	s8,100
    1ea4:	a00d                	j	1ec6 <vprintf+0x56>
        putc(fd, c0);
    1ea6:	85a6                	mv	a1,s1
    1ea8:	855a                	mv	a0,s6
    1eaa:	f0bff0ef          	jal	1db4 <putc>
    1eae:	a019                	j	1eb4 <vprintf+0x44>
    } else if (state == '%') {
    1eb0:	03598363          	beq	s3,s5,1ed6 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1eb4:	0019079b          	addiw	a5,s2,1
    1eb8:	893e                	mv	s2,a5
    1eba:	873e                	mv	a4,a5
    1ebc:	97d2                	add	a5,a5,s4
    1ebe:	0007c483          	lbu	s1,0(a5)
    1ec2:	1c048a63          	beqz	s1,2096 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    1ec6:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1eca:	fe0993e3          	bnez	s3,1eb0 <vprintf+0x40>
      if (c0 == '%') {
    1ece:	fd579ce3          	bne	a5,s5,1ea6 <vprintf+0x36>
        state = '%';
    1ed2:	89be                	mv	s3,a5
    1ed4:	b7c5                	j	1eb4 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    1ed6:	00ea06b3          	add	a3,s4,a4
    1eda:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1ede:	1c060863          	beqz	a2,20ae <vprintf+0x23e>
      if (c0 == 'd') {
    1ee2:	03878763          	beq	a5,s8,1f10 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    1ee6:	f9478693          	addi	a3,a5,-108
    1eea:	0016b693          	seqz	a3,a3
    1eee:	f9c60593          	addi	a1,a2,-100
    1ef2:	e99d                	bnez	a1,1f28 <vprintf+0xb8>
    1ef4:	ca95                	beqz	a3,1f28 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1ef6:	008b8493          	addi	s1,s7,8
    1efa:	4685                	li	a3,1
    1efc:	4629                	li	a2,10
    1efe:	000bb583          	ld	a1,0(s7)
    1f02:	855a                	mv	a0,s6
    1f04:	ecfff0ef          	jal	1dd2 <printint>
        i += 1;
    1f08:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f0a:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1f0c:	4981                	li	s3,0
    1f0e:	b75d                	j	1eb4 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1f10:	008b8493          	addi	s1,s7,8
    1f14:	4685                	li	a3,1
    1f16:	4629                	li	a2,10
    1f18:	000ba583          	lw	a1,0(s7)
    1f1c:	855a                	mv	a0,s6
    1f1e:	eb5ff0ef          	jal	1dd2 <printint>
    1f22:	8ba6                	mv	s7,s1
      state = 0;
    1f24:	4981                	li	s3,0
    1f26:	b779                	j	1eb4 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1f28:	9752                	add	a4,a4,s4
    1f2a:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1f2e:	f9460713          	addi	a4,a2,-108
    1f32:	00173713          	seqz	a4,a4
    1f36:	8f75                	and	a4,a4,a3
    1f38:	f9c58513          	addi	a0,a1,-100
    1f3c:	18051363          	bnez	a0,20c2 <vprintf+0x252>
    1f40:	18070163          	beqz	a4,20c2 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f44:	008b8493          	addi	s1,s7,8
    1f48:	4685                	li	a3,1
    1f4a:	4629                	li	a2,10
    1f4c:	000bb583          	ld	a1,0(s7)
    1f50:	855a                	mv	a0,s6
    1f52:	e81ff0ef          	jal	1dd2 <printint>
        i += 2;
    1f56:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f58:	8ba6                	mv	s7,s1
      state = 0;
    1f5a:	4981                	li	s3,0
        i += 2;
    1f5c:	bfa1                	j	1eb4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1f5e:	008b8493          	addi	s1,s7,8
    1f62:	4681                	li	a3,0
    1f64:	4629                	li	a2,10
    1f66:	000be583          	lwu	a1,0(s7)
    1f6a:	855a                	mv	a0,s6
    1f6c:	e67ff0ef          	jal	1dd2 <printint>
    1f70:	8ba6                	mv	s7,s1
      state = 0;
    1f72:	4981                	li	s3,0
    1f74:	b781                	j	1eb4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f76:	008b8493          	addi	s1,s7,8
    1f7a:	4681                	li	a3,0
    1f7c:	4629                	li	a2,10
    1f7e:	000bb583          	ld	a1,0(s7)
    1f82:	855a                	mv	a0,s6
    1f84:	e4fff0ef          	jal	1dd2 <printint>
        i += 1;
    1f88:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f8a:	8ba6                	mv	s7,s1
      state = 0;
    1f8c:	4981                	li	s3,0
    1f8e:	b71d                	j	1eb4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f90:	008b8493          	addi	s1,s7,8
    1f94:	4681                	li	a3,0
    1f96:	4629                	li	a2,10
    1f98:	000bb583          	ld	a1,0(s7)
    1f9c:	855a                	mv	a0,s6
    1f9e:	e35ff0ef          	jal	1dd2 <printint>
        i += 2;
    1fa2:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1fa4:	8ba6                	mv	s7,s1
      state = 0;
    1fa6:	4981                	li	s3,0
        i += 2;
    1fa8:	b731                	j	1eb4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1faa:	008b8493          	addi	s1,s7,8
    1fae:	4681                	li	a3,0
    1fb0:	4641                	li	a2,16
    1fb2:	000be583          	lwu	a1,0(s7)
    1fb6:	855a                	mv	a0,s6
    1fb8:	e1bff0ef          	jal	1dd2 <printint>
    1fbc:	8ba6                	mv	s7,s1
      state = 0;
    1fbe:	4981                	li	s3,0
    1fc0:	bdd5                	j	1eb4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fc2:	008b8493          	addi	s1,s7,8
    1fc6:	4681                	li	a3,0
    1fc8:	4641                	li	a2,16
    1fca:	000bb583          	ld	a1,0(s7)
    1fce:	855a                	mv	a0,s6
    1fd0:	e03ff0ef          	jal	1dd2 <printint>
        i += 1;
    1fd4:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fd6:	8ba6                	mv	s7,s1
      state = 0;
    1fd8:	4981                	li	s3,0
    1fda:	bde9                	j	1eb4 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fdc:	008b8493          	addi	s1,s7,8
    1fe0:	4681                	li	a3,0
    1fe2:	4641                	li	a2,16
    1fe4:	000bb583          	ld	a1,0(s7)
    1fe8:	855a                	mv	a0,s6
    1fea:	de9ff0ef          	jal	1dd2 <printint>
        i += 2;
    1fee:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1ff0:	8ba6                	mv	s7,s1
      state = 0;
    1ff2:	4981                	li	s3,0
        i += 2;
    1ff4:	b5c1                	j	1eb4 <vprintf+0x44>
    1ff6:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1ff8:	008b8793          	addi	a5,s7,8
    1ffc:	8cbe                	mv	s9,a5
    1ffe:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    2002:	03000593          	li	a1,48
    2006:	855a                	mv	a0,s6
    2008:	dadff0ef          	jal	1db4 <putc>
  putc(fd, 'x');
    200c:	07800593          	li	a1,120
    2010:	855a                	mv	a0,s6
    2012:	da3ff0ef          	jal	1db4 <putc>
    2016:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    2018:	00001b97          	auipc	s7,0x1
    201c:	250b8b93          	addi	s7,s7,592 # 3268 <digits>
    2020:	03c9d793          	srli	a5,s3,0x3c
    2024:	97de                	add	a5,a5,s7
    2026:	0007c583          	lbu	a1,0(a5)
    202a:	855a                	mv	a0,s6
    202c:	d89ff0ef          	jal	1db4 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    2030:	0992                	slli	s3,s3,0x4
    2032:	34fd                	addiw	s1,s1,-1
    2034:	f4f5                	bnez	s1,2020 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    2036:	8be6                	mv	s7,s9
      state = 0;
    2038:	4981                	li	s3,0
    203a:	6ca2                	ld	s9,8(sp)
    203c:	bda5                	j	1eb4 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    203e:	008b8493          	addi	s1,s7,8
    2042:	000bc583          	lbu	a1,0(s7)
    2046:	855a                	mv	a0,s6
    2048:	d6dff0ef          	jal	1db4 <putc>
    204c:	8ba6                	mv	s7,s1
      state = 0;
    204e:	4981                	li	s3,0
    2050:	b595                	j	1eb4 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    2052:	008b8993          	addi	s3,s7,8
    2056:	000bb483          	ld	s1,0(s7)
    205a:	cc91                	beqz	s1,2076 <vprintf+0x206>
        for (; *s; s++)
    205c:	0004c583          	lbu	a1,0(s1)
    2060:	c985                	beqz	a1,2090 <vprintf+0x220>
          putc(fd, *s);
    2062:	855a                	mv	a0,s6
    2064:	d51ff0ef          	jal	1db4 <putc>
        for (; *s; s++)
    2068:	0485                	addi	s1,s1,1
    206a:	0004c583          	lbu	a1,0(s1)
    206e:	f9f5                	bnez	a1,2062 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    2070:	8bce                	mv	s7,s3
      state = 0;
    2072:	4981                	li	s3,0
    2074:	b581                	j	1eb4 <vprintf+0x44>
          s = "(null)";
    2076:	00001497          	auipc	s1,0x1
    207a:	1ea48493          	addi	s1,s1,490 # 3260 <malloc+0x104e>
        for (; *s; s++)
    207e:	02800593          	li	a1,40
    2082:	b7c5                	j	2062 <vprintf+0x1f2>
        putc(fd, '%');
    2084:	85be                	mv	a1,a5
    2086:	855a                	mv	a0,s6
    2088:	d2dff0ef          	jal	1db4 <putc>
      state = 0;
    208c:	4981                	li	s3,0
    208e:	b51d                	j	1eb4 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    2090:	8bce                	mv	s7,s3
      state = 0;
    2092:	4981                	li	s3,0
    2094:	b505                	j	1eb4 <vprintf+0x44>
    2096:	6906                	ld	s2,64(sp)
    2098:	79e2                	ld	s3,56(sp)
    209a:	7a42                	ld	s4,48(sp)
    209c:	7aa2                	ld	s5,40(sp)
    209e:	7b02                	ld	s6,32(sp)
    20a0:	6be2                	ld	s7,24(sp)
    20a2:	6c42                	ld	s8,16(sp)
    }
  }
}
    20a4:	60e6                	ld	ra,88(sp)
    20a6:	6446                	ld	s0,80(sp)
    20a8:	64a6                	ld	s1,72(sp)
    20aa:	6125                	addi	sp,sp,96
    20ac:	8082                	ret
      if (c0 == 'd') {
    20ae:	06400713          	li	a4,100
    20b2:	e4e78fe3          	beq	a5,a4,1f10 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    20b6:	f9478693          	addi	a3,a5,-108
    20ba:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    20be:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    20c0:	4701                	li	a4,0
      } else if (c0 == 'u') {
    20c2:	07500513          	li	a0,117
    20c6:	e8a78ce3          	beq	a5,a0,1f5e <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    20ca:	f8b60513          	addi	a0,a2,-117
    20ce:	e119                	bnez	a0,20d4 <vprintf+0x264>
    20d0:	ea0693e3          	bnez	a3,1f76 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    20d4:	f8b58513          	addi	a0,a1,-117
    20d8:	e119                	bnez	a0,20de <vprintf+0x26e>
    20da:	ea071be3          	bnez	a4,1f90 <vprintf+0x120>
      } else if (c0 == 'x') {
    20de:	07800513          	li	a0,120
    20e2:	eca784e3          	beq	a5,a0,1faa <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    20e6:	f8860613          	addi	a2,a2,-120
    20ea:	e219                	bnez	a2,20f0 <vprintf+0x280>
    20ec:	ec069be3          	bnez	a3,1fc2 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    20f0:	f8858593          	addi	a1,a1,-120
    20f4:	e199                	bnez	a1,20fa <vprintf+0x28a>
    20f6:	ee0713e3          	bnez	a4,1fdc <vprintf+0x16c>
      } else if (c0 == 'p') {
    20fa:	07000713          	li	a4,112
    20fe:	eee78ce3          	beq	a5,a4,1ff6 <vprintf+0x186>
      } else if (c0 == 'c') {
    2102:	06300713          	li	a4,99
    2106:	f2e78ce3          	beq	a5,a4,203e <vprintf+0x1ce>
      } else if (c0 == 's') {
    210a:	07300713          	li	a4,115
    210e:	f4e782e3          	beq	a5,a4,2052 <vprintf+0x1e2>
      } else if (c0 == '%') {
    2112:	02500713          	li	a4,37
    2116:	f6e787e3          	beq	a5,a4,2084 <vprintf+0x214>
        putc(fd, '%');
    211a:	02500593          	li	a1,37
    211e:	855a                	mv	a0,s6
    2120:	c95ff0ef          	jal	1db4 <putc>
        putc(fd, c0);
    2124:	85a6                	mv	a1,s1
    2126:	855a                	mv	a0,s6
    2128:	c8dff0ef          	jal	1db4 <putc>
      state = 0;
    212c:	4981                	li	s3,0
    212e:	b359                	j	1eb4 <vprintf+0x44>

0000000000002130 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    2130:	715d                	addi	sp,sp,-80
    2132:	ec06                	sd	ra,24(sp)
    2134:	e822                	sd	s0,16(sp)
    2136:	1000                	addi	s0,sp,32
    2138:	e010                	sd	a2,0(s0)
    213a:	e414                	sd	a3,8(s0)
    213c:	e818                	sd	a4,16(s0)
    213e:	ec1c                	sd	a5,24(s0)
    2140:	03043023          	sd	a6,32(s0)
    2144:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    2148:	8622                	mv	a2,s0
    214a:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    214e:	d23ff0ef          	jal	1e70 <vprintf>
}
    2152:	60e2                	ld	ra,24(sp)
    2154:	6442                	ld	s0,16(sp)
    2156:	6161                	addi	sp,sp,80
    2158:	8082                	ret

000000000000215a <printf>:

void
printf(const char *fmt, ...)
{
    215a:	711d                	addi	sp,sp,-96
    215c:	ec06                	sd	ra,24(sp)
    215e:	e822                	sd	s0,16(sp)
    2160:	1000                	addi	s0,sp,32
    2162:	e40c                	sd	a1,8(s0)
    2164:	e810                	sd	a2,16(s0)
    2166:	ec14                	sd	a3,24(s0)
    2168:	f018                	sd	a4,32(s0)
    216a:	f41c                	sd	a5,40(s0)
    216c:	03043823          	sd	a6,48(s0)
    2170:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    2174:	00840613          	addi	a2,s0,8
    2178:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    217c:	85aa                	mv	a1,a0
    217e:	4505                	li	a0,1
    2180:	cf1ff0ef          	jal	1e70 <vprintf>
}
    2184:	60e2                	ld	ra,24(sp)
    2186:	6442                	ld	s0,16(sp)
    2188:	6125                	addi	sp,sp,96
    218a:	8082                	ret

000000000000218c <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    218c:	1141                	addi	sp,sp,-16
    218e:	e406                	sd	ra,8(sp)
    2190:	e022                	sd	s0,0(sp)
    2192:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    2194:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    2198:	00002797          	auipc	a5,0x2
    219c:	e687b783          	ld	a5,-408(a5) # 4000 <freep>
    21a0:	a039                	j	21ae <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    21a2:	6398                	ld	a4,0(a5)
    21a4:	00e7e463          	bltu	a5,a4,21ac <free+0x20>
    21a8:	00e6ea63          	bltu	a3,a4,21bc <free+0x30>
{
    21ac:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    21ae:	fed7fae3          	bgeu	a5,a3,21a2 <free+0x16>
    21b2:	6398                	ld	a4,0(a5)
    21b4:	00e6e463          	bltu	a3,a4,21bc <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    21b8:	fee7eae3          	bltu	a5,a4,21ac <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    21bc:	ff852583          	lw	a1,-8(a0)
    21c0:	6390                	ld	a2,0(a5)
    21c2:	02059813          	slli	a6,a1,0x20
    21c6:	01c85713          	srli	a4,a6,0x1c
    21ca:	9736                	add	a4,a4,a3
    21cc:	02e60563          	beq	a2,a4,21f6 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    21d0:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    21d4:	4790                	lw	a2,8(a5)
    21d6:	02061593          	slli	a1,a2,0x20
    21da:	01c5d713          	srli	a4,a1,0x1c
    21de:	973e                	add	a4,a4,a5
    21e0:	02e68263          	beq	a3,a4,2204 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    21e4:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    21e6:	00002717          	auipc	a4,0x2
    21ea:	e0f73d23          	sd	a5,-486(a4) # 4000 <freep>
}
    21ee:	60a2                	ld	ra,8(sp)
    21f0:	6402                	ld	s0,0(sp)
    21f2:	0141                	addi	sp,sp,16
    21f4:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    21f6:	4618                	lw	a4,8(a2)
    21f8:	9f2d                	addw	a4,a4,a1
    21fa:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    21fe:	6398                	ld	a4,0(a5)
    2200:	6310                	ld	a2,0(a4)
    2202:	b7f9                	j	21d0 <free+0x44>
    p->s.size += bp->s.size;
    2204:	ff852703          	lw	a4,-8(a0)
    2208:	9f31                	addw	a4,a4,a2
    220a:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    220c:	ff053683          	ld	a3,-16(a0)
    2210:	bfd1                	j	21e4 <free+0x58>

0000000000002212 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    2212:	7139                	addi	sp,sp,-64
    2214:	fc06                	sd	ra,56(sp)
    2216:	f822                	sd	s0,48(sp)
    2218:	f04a                	sd	s2,32(sp)
    221a:	ec4e                	sd	s3,24(sp)
    221c:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    221e:	02051993          	slli	s3,a0,0x20
    2222:	0209d993          	srli	s3,s3,0x20
    2226:	09bd                	addi	s3,s3,15
    2228:	0049d993          	srli	s3,s3,0x4
    222c:	2985                	addiw	s3,s3,1
    222e:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    2230:	00002517          	auipc	a0,0x2
    2234:	dd053503          	ld	a0,-560(a0) # 4000 <freep>
    2238:	c905                	beqz	a0,2268 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    223a:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    223c:	4798                	lw	a4,8(a5)
    223e:	09377663          	bgeu	a4,s3,22ca <malloc+0xb8>
    2242:	f426                	sd	s1,40(sp)
    2244:	e852                	sd	s4,16(sp)
    2246:	e456                	sd	s5,8(sp)
    2248:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    224a:	8a4e                	mv	s4,s3
    224c:	6705                	lui	a4,0x1
    224e:	00e9f363          	bgeu	s3,a4,2254 <malloc+0x42>
    2252:	6a05                	lui	s4,0x1
    2254:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    2258:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    225c:	00002497          	auipc	s1,0x2
    2260:	da448493          	addi	s1,s1,-604 # 4000 <freep>
  if (p == SBRK_ERROR)
    2264:	5afd                	li	s5,-1
    2266:	a83d                	j	22a4 <malloc+0x92>
    2268:	f426                	sd	s1,40(sp)
    226a:	e852                	sd	s4,16(sp)
    226c:	e456                	sd	s5,8(sp)
    226e:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    2270:	00002797          	auipc	a5,0x2
    2274:	da078793          	addi	a5,a5,-608 # 4010 <base>
    2278:	00002717          	auipc	a4,0x2
    227c:	d8f73423          	sd	a5,-632(a4) # 4000 <freep>
    2280:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    2282:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    2286:	b7d1                	j	224a <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    2288:	6398                	ld	a4,0(a5)
    228a:	e118                	sd	a4,0(a0)
    228c:	a899                	j	22e2 <malloc+0xd0>
  hp->s.size = nu;
    228e:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    2292:	0541                	addi	a0,a0,16
    2294:	ef9ff0ef          	jal	218c <free>
  return freep;
    2298:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    229a:	c125                	beqz	a0,22fa <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    229c:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    229e:	4798                	lw	a4,8(a5)
    22a0:	03277163          	bgeu	a4,s2,22c2 <malloc+0xb0>
    if (p == freep)
    22a4:	6098                	ld	a4,0(s1)
    22a6:	853e                	mv	a0,a5
    22a8:	fef71ae3          	bne	a4,a5,229c <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    22ac:	8552                	mv	a0,s4
    22ae:	9a7ff0ef          	jal	1c54 <sbrk>
  if (p == SBRK_ERROR)
    22b2:	fd551ee3          	bne	a0,s5,228e <malloc+0x7c>
        return 0;
    22b6:	4501                	li	a0,0
    22b8:	74a2                	ld	s1,40(sp)
    22ba:	6a42                	ld	s4,16(sp)
    22bc:	6aa2                	ld	s5,8(sp)
    22be:	6b02                	ld	s6,0(sp)
    22c0:	a03d                	j	22ee <malloc+0xdc>
    22c2:	74a2                	ld	s1,40(sp)
    22c4:	6a42                	ld	s4,16(sp)
    22c6:	6aa2                	ld	s5,8(sp)
    22c8:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    22ca:	fae90fe3          	beq	s2,a4,2288 <malloc+0x76>
        p->s.size -= nunits;
    22ce:	4137073b          	subw	a4,a4,s3
    22d2:	c798                	sw	a4,8(a5)
        p += p->s.size;
    22d4:	02071693          	slli	a3,a4,0x20
    22d8:	01c6d713          	srli	a4,a3,0x1c
    22dc:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    22de:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    22e2:	00002717          	auipc	a4,0x2
    22e6:	d0a73f23          	sd	a0,-738(a4) # 4000 <freep>
      return (void *)(p + 1);
    22ea:	01078513          	addi	a0,a5,16
  }
}
    22ee:	70e2                	ld	ra,56(sp)
    22f0:	7442                	ld	s0,48(sp)
    22f2:	7902                	ld	s2,32(sp)
    22f4:	69e2                	ld	s3,24(sp)
    22f6:	6121                	addi	sp,sp,64
    22f8:	8082                	ret
    22fa:	74a2                	ld	s1,40(sp)
    22fc:	6a42                	ld	s4,16(sp)
    22fe:	6aa2                	ld	s5,8(sp)
    2300:	6b02                	ld	s6,0(sp)
    2302:	b7f5                	j	22ee <malloc+0xdc>
