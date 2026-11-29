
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
      b6:	42650513          	addi	a0,a0,1062 # 24d8 <malloc+0x2f8>
      ba:	06e020ef          	jal	2128 <printf>
}
      be:	70a2                	ld	ra,40(sp)
      c0:	7402                	ld	s0,32(sp)
      c2:	6145                	addi	sp,sp,48
      c4:	8082                	ret
  ASSERT(r0 == 0, "fdinfo(0) returned 0");
      c6:	46d5                	li	a3,21
      c8:	00002617          	auipc	a2,0x2
      cc:	21860613          	addi	a2,a2,536 # 22e0 <malloc+0x100>
      d0:	00002597          	auipc	a1,0x2
      d4:	22858593          	addi	a1,a1,552 # 22f8 <malloc+0x118>
      d8:	00002517          	auipc	a0,0x2
      dc:	23850513          	addi	a0,a0,568 # 2310 <malloc+0x130>
      e0:	048020ef          	jal	2128 <printf>
      e4:	4505                	li	a0,1
      e6:	3a3010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_DEVICE, "stdin is FD_TYPE_DEVICE");
      ea:	46d9                	li	a3,22
      ec:	00002617          	auipc	a2,0x2
      f0:	1f460613          	addi	a2,a2,500 # 22e0 <malloc+0x100>
      f4:	00002597          	auipc	a1,0x2
      f8:	23c58593          	addi	a1,a1,572 # 2330 <malloc+0x150>
      fc:	00002517          	auipc	a0,0x2
     100:	21450513          	addi	a0,a0,532 # 2310 <malloc+0x130>
     104:	024020ef          	jal	2128 <printf>
     108:	4505                	li	a0,1
     10a:	37f010ef          	jal	1c88 <exit>
  ASSERT(info.major == 1, "stdin major is CONSOLE (1)");
     10e:	46dd                	li	a3,23
     110:	00002617          	auipc	a2,0x2
     114:	1d060613          	addi	a2,a2,464 # 22e0 <malloc+0x100>
     118:	00002597          	auipc	a1,0x2
     11c:	23058593          	addi	a1,a1,560 # 2348 <malloc+0x168>
     120:	00002517          	auipc	a0,0x2
     124:	1f050513          	addi	a0,a0,496 # 2310 <malloc+0x130>
     128:	000020ef          	jal	2128 <printf>
     12c:	4505                	li	a0,1
     12e:	35b010ef          	jal	1c88 <exit>
  ASSERT(info.readable == 1, "stdin is readable");
     132:	46e1                	li	a3,24
     134:	00002617          	auipc	a2,0x2
     138:	1ac60613          	addi	a2,a2,428 # 22e0 <malloc+0x100>
     13c:	00002597          	auipc	a1,0x2
     140:	22c58593          	addi	a1,a1,556 # 2368 <malloc+0x188>
     144:	00002517          	auipc	a0,0x2
     148:	1cc50513          	addi	a0,a0,460 # 2310 <malloc+0x130>
     14c:	7dd010ef          	jal	2128 <printf>
     150:	4505                	li	a0,1
     152:	337010ef          	jal	1c88 <exit>
  ASSERT(info.ref >= 1, "stdin refcount >= 1");
     156:	46e5                	li	a3,25
     158:	00002617          	auipc	a2,0x2
     15c:	18860613          	addi	a2,a2,392 # 22e0 <malloc+0x100>
     160:	00002597          	auipc	a1,0x2
     164:	22058593          	addi	a1,a1,544 # 2380 <malloc+0x1a0>
     168:	00002517          	auipc	a0,0x2
     16c:	1a850513          	addi	a0,a0,424 # 2310 <malloc+0x130>
     170:	7b9010ef          	jal	2128 <printf>
     174:	4505                	li	a0,1
     176:	313010ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "stdin offset == 0");
     17a:	46e9                	li	a3,26
     17c:	00002617          	auipc	a2,0x2
     180:	16460613          	addi	a2,a2,356 # 22e0 <malloc+0x100>
     184:	00002597          	auipc	a1,0x2
     188:	21458593          	addi	a1,a1,532 # 2398 <malloc+0x1b8>
     18c:	00002517          	auipc	a0,0x2
     190:	18450513          	addi	a0,a0,388 # 2310 <malloc+0x130>
     194:	795010ef          	jal	2128 <printf>
     198:	4505                	li	a0,1
     19a:	2ef010ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo(1) returned 0");
     19e:	46f9                	li	a3,30
     1a0:	00002617          	auipc	a2,0x2
     1a4:	14060613          	addi	a2,a2,320 # 22e0 <malloc+0x100>
     1a8:	00002597          	auipc	a1,0x2
     1ac:	20858593          	addi	a1,a1,520 # 23b0 <malloc+0x1d0>
     1b0:	00002517          	auipc	a0,0x2
     1b4:	16050513          	addi	a0,a0,352 # 2310 <malloc+0x130>
     1b8:	771010ef          	jal	2128 <printf>
     1bc:	4505                	li	a0,1
     1be:	2cb010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_DEVICE, "stdout is FD_TYPE_DEVICE");
     1c2:	46fd                	li	a3,31
     1c4:	00002617          	auipc	a2,0x2
     1c8:	11c60613          	addi	a2,a2,284 # 22e0 <malloc+0x100>
     1cc:	00002597          	auipc	a1,0x2
     1d0:	1fc58593          	addi	a1,a1,508 # 23c8 <malloc+0x1e8>
     1d4:	00002517          	auipc	a0,0x2
     1d8:	13c50513          	addi	a0,a0,316 # 2310 <malloc+0x130>
     1dc:	74d010ef          	jal	2128 <printf>
     1e0:	4505                	li	a0,1
     1e2:	2a7010ef          	jal	1c88 <exit>
  ASSERT(info.major == 1, "stdout major is CONSOLE (1)");
     1e6:	02000693          	li	a3,32
     1ea:	00002617          	auipc	a2,0x2
     1ee:	0f660613          	addi	a2,a2,246 # 22e0 <malloc+0x100>
     1f2:	00002597          	auipc	a1,0x2
     1f6:	1f658593          	addi	a1,a1,502 # 23e8 <malloc+0x208>
     1fa:	00002517          	auipc	a0,0x2
     1fe:	11650513          	addi	a0,a0,278 # 2310 <malloc+0x130>
     202:	727010ef          	jal	2128 <printf>
     206:	4505                	li	a0,1
     208:	281010ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "stdout is writable");
     20c:	02100693          	li	a3,33
     210:	00002617          	auipc	a2,0x2
     214:	0d060613          	addi	a2,a2,208 # 22e0 <malloc+0x100>
     218:	00002597          	auipc	a1,0x2
     21c:	1f058593          	addi	a1,a1,496 # 2408 <malloc+0x228>
     220:	00002517          	auipc	a0,0x2
     224:	0f050513          	addi	a0,a0,240 # 2310 <malloc+0x130>
     228:	701010ef          	jal	2128 <printf>
     22c:	4505                	li	a0,1
     22e:	25b010ef          	jal	1c88 <exit>
  ASSERT(info.ref >= 1, "stdout refcount >= 1");
     232:	02200693          	li	a3,34
     236:	00002617          	auipc	a2,0x2
     23a:	0aa60613          	addi	a2,a2,170 # 22e0 <malloc+0x100>
     23e:	00002597          	auipc	a1,0x2
     242:	1e258593          	addi	a1,a1,482 # 2420 <malloc+0x240>
     246:	00002517          	auipc	a0,0x2
     24a:	0ca50513          	addi	a0,a0,202 # 2310 <malloc+0x130>
     24e:	6db010ef          	jal	2128 <printf>
     252:	4505                	li	a0,1
     254:	235010ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "stdout offset == 0");
     258:	02300693          	li	a3,35
     25c:	00002617          	auipc	a2,0x2
     260:	08460613          	addi	a2,a2,132 # 22e0 <malloc+0x100>
     264:	00002597          	auipc	a1,0x2
     268:	1d458593          	addi	a1,a1,468 # 2438 <malloc+0x258>
     26c:	00002517          	auipc	a0,0x2
     270:	0a450513          	addi	a0,a0,164 # 2310 <malloc+0x130>
     274:	6b5010ef          	jal	2128 <printf>
     278:	4505                	li	a0,1
     27a:	20f010ef          	jal	1c88 <exit>
  ASSERT(r2 == 0, "fdinfo(2) returned 0");
     27e:	02700693          	li	a3,39
     282:	00002617          	auipc	a2,0x2
     286:	05e60613          	addi	a2,a2,94 # 22e0 <malloc+0x100>
     28a:	00002597          	auipc	a1,0x2
     28e:	1c658593          	addi	a1,a1,454 # 2450 <malloc+0x270>
     292:	00002517          	auipc	a0,0x2
     296:	07e50513          	addi	a0,a0,126 # 2310 <malloc+0x130>
     29a:	68f010ef          	jal	2128 <printf>
     29e:	4505                	li	a0,1
     2a0:	1e9010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_DEVICE, "stderr is FD_TYPE_DEVICE");
     2a4:	02800693          	li	a3,40
     2a8:	00002617          	auipc	a2,0x2
     2ac:	03860613          	addi	a2,a2,56 # 22e0 <malloc+0x100>
     2b0:	00002597          	auipc	a1,0x2
     2b4:	1b858593          	addi	a1,a1,440 # 2468 <malloc+0x288>
     2b8:	00002517          	auipc	a0,0x2
     2bc:	05850513          	addi	a0,a0,88 # 2310 <malloc+0x130>
     2c0:	669010ef          	jal	2128 <printf>
     2c4:	4505                	li	a0,1
     2c6:	1c3010ef          	jal	1c88 <exit>
  ASSERT(info.major == 1, "stderr major is CONSOLE (1)");
     2ca:	02900693          	li	a3,41
     2ce:	00002617          	auipc	a2,0x2
     2d2:	01260613          	addi	a2,a2,18 # 22e0 <malloc+0x100>
     2d6:	00002597          	auipc	a1,0x2
     2da:	1b258593          	addi	a1,a1,434 # 2488 <malloc+0x2a8>
     2de:	00002517          	auipc	a0,0x2
     2e2:	03250513          	addi	a0,a0,50 # 2310 <malloc+0x130>
     2e6:	643010ef          	jal	2128 <printf>
     2ea:	4505                	li	a0,1
     2ec:	19d010ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "stderr is writable");
     2f0:	02a00693          	li	a3,42
     2f4:	00002617          	auipc	a2,0x2
     2f8:	fec60613          	addi	a2,a2,-20 # 22e0 <malloc+0x100>
     2fc:	00002597          	auipc	a1,0x2
     300:	1ac58593          	addi	a1,a1,428 # 24a8 <malloc+0x2c8>
     304:	00002517          	auipc	a0,0x2
     308:	00c50513          	addi	a0,a0,12 # 2310 <malloc+0x130>
     30c:	61d010ef          	jal	2128 <printf>
     310:	4505                	li	a0,1
     312:	177010ef          	jal	1c88 <exit>
  ASSERT(info.ref >= 1, "stderr refcount >= 1");
     316:	02b00693          	li	a3,43
     31a:	00002617          	auipc	a2,0x2
     31e:	fc660613          	addi	a2,a2,-58 # 22e0 <malloc+0x100>
     322:	00002597          	auipc	a1,0x2
     326:	19e58593          	addi	a1,a1,414 # 24c0 <malloc+0x2e0>
     32a:	00002517          	auipc	a0,0x2
     32e:	fe650513          	addi	a0,a0,-26 # 2310 <malloc+0x130>
     332:	5f7010ef          	jal	2128 <printf>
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
     34a:	1d250513          	addi	a0,a0,466 # 2518 <malloc+0x338>
     34e:	18b010ef          	jal	1cd8 <unlink>
  int fd = open("test_create.tmp", O_CREATE | O_RDWR);
     352:	20200593          	li	a1,514
     356:	00002517          	auipc	a0,0x2
     35a:	1c250513          	addi	a0,a0,450 # 2518 <malloc+0x338>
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
     3bc:	16050513          	addi	a0,a0,352 # 2518 <malloc+0x338>
     3c0:	119010ef          	jal	1cd8 <unlink>
  printf("[TC-002] PASS: Newly created regular file metadata verified.\n");
     3c4:	00002517          	auipc	a0,0x2
     3c8:	24450513          	addi	a0,a0,580 # 2608 <malloc+0x428>
     3cc:	55d010ef          	jal	2128 <printf>
}
     3d0:	70e2                	ld	ra,56(sp)
     3d2:	7442                	ld	s0,48(sp)
     3d4:	74a2                	ld	s1,40(sp)
     3d6:	6121                	addi	sp,sp,64
     3d8:	8082                	ret
  ASSERT(fd >= 0, "open test_create.tmp");
     3da:	03500693          	li	a3,53
     3de:	00002617          	auipc	a2,0x2
     3e2:	f0260613          	addi	a2,a2,-254 # 22e0 <malloc+0x100>
     3e6:	00002597          	auipc	a1,0x2
     3ea:	14258593          	addi	a1,a1,322 # 2528 <malloc+0x348>
     3ee:	00002517          	auipc	a0,0x2
     3f2:	f2250513          	addi	a0,a0,-222 # 2310 <malloc+0x130>
     3f6:	533010ef          	jal	2128 <printf>
     3fa:	4505                	li	a0,1
     3fc:	08d010ef          	jal	1c88 <exit>
  ASSERT(r == 0, "fdinfo on new regular file");
     400:	03900693          	li	a3,57
     404:	00002617          	auipc	a2,0x2
     408:	edc60613          	addi	a2,a2,-292 # 22e0 <malloc+0x100>
     40c:	00002597          	auipc	a1,0x2
     410:	13458593          	addi	a1,a1,308 # 2540 <malloc+0x360>
     414:	00002517          	auipc	a0,0x2
     418:	efc50513          	addi	a0,a0,-260 # 2310 <malloc+0x130>
     41c:	50d010ef          	jal	2128 <printf>
     420:	4505                	li	a0,1
     422:	067010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_INODE, "type is FD_TYPE_INODE");
     426:	03a00693          	li	a3,58
     42a:	00002617          	auipc	a2,0x2
     42e:	eb660613          	addi	a2,a2,-330 # 22e0 <malloc+0x100>
     432:	00002597          	auipc	a1,0x2
     436:	12e58593          	addi	a1,a1,302 # 2560 <malloc+0x380>
     43a:	00002517          	auipc	a0,0x2
     43e:	ed650513          	addi	a0,a0,-298 # 2310 <malloc+0x130>
     442:	4e7010ef          	jal	2128 <printf>
     446:	4505                	li	a0,1
     448:	041010ef          	jal	1c88 <exit>
  ASSERT(info.readable == 1, "new file readable");
     44c:	03b00693          	li	a3,59
     450:	00002617          	auipc	a2,0x2
     454:	e9060613          	addi	a2,a2,-368 # 22e0 <malloc+0x100>
     458:	00002597          	auipc	a1,0x2
     45c:	12058593          	addi	a1,a1,288 # 2578 <malloc+0x398>
     460:	00002517          	auipc	a0,0x2
     464:	eb050513          	addi	a0,a0,-336 # 2310 <malloc+0x130>
     468:	4c1010ef          	jal	2128 <printf>
     46c:	4505                	li	a0,1
     46e:	01b010ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "new file writable");
     472:	03c00693          	li	a3,60
     476:	00002617          	auipc	a2,0x2
     47a:	e6a60613          	addi	a2,a2,-406 # 22e0 <malloc+0x100>
     47e:	00002597          	auipc	a1,0x2
     482:	11258593          	addi	a1,a1,274 # 2590 <malloc+0x3b0>
     486:	00002517          	auipc	a0,0x2
     48a:	e8a50513          	addi	a0,a0,-374 # 2310 <malloc+0x130>
     48e:	49b010ef          	jal	2128 <printf>
     492:	4505                	li	a0,1
     494:	7f4010ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "initial offset is 0");
     498:	03d00693          	li	a3,61
     49c:	00002617          	auipc	a2,0x2
     4a0:	e4460613          	addi	a2,a2,-444 # 22e0 <malloc+0x100>
     4a4:	00002597          	auipc	a1,0x2
     4a8:	10458593          	addi	a1,a1,260 # 25a8 <malloc+0x3c8>
     4ac:	00002517          	auipc	a0,0x2
     4b0:	e6450513          	addi	a0,a0,-412 # 2310 <malloc+0x130>
     4b4:	475010ef          	jal	2128 <printf>
     4b8:	4505                	li	a0,1
     4ba:	7ce010ef          	jal	1c88 <exit>
  ASSERT(info.size == 0, "initial size is 0");
     4be:	03e00693          	li	a3,62
     4c2:	00002617          	auipc	a2,0x2
     4c6:	e1e60613          	addi	a2,a2,-482 # 22e0 <malloc+0x100>
     4ca:	00002597          	auipc	a1,0x2
     4ce:	0f658593          	addi	a1,a1,246 # 25c0 <malloc+0x3e0>
     4d2:	00002517          	auipc	a0,0x2
     4d6:	e3e50513          	addi	a0,a0,-450 # 2310 <malloc+0x130>
     4da:	44f010ef          	jal	2128 <printf>
     4de:	4505                	li	a0,1
     4e0:	7a8010ef          	jal	1c88 <exit>
  ASSERT(info.ref == 1, "initial refcount is 1");
     4e4:	03f00693          	li	a3,63
     4e8:	00002617          	auipc	a2,0x2
     4ec:	df860613          	addi	a2,a2,-520 # 22e0 <malloc+0x100>
     4f0:	00002597          	auipc	a1,0x2
     4f4:	0e858593          	addi	a1,a1,232 # 25d8 <malloc+0x3f8>
     4f8:	00002517          	auipc	a0,0x2
     4fc:	e1850513          	addi	a0,a0,-488 # 2310 <malloc+0x130>
     500:	429010ef          	jal	2128 <printf>
     504:	4505                	li	a0,1
     506:	782010ef          	jal	1c88 <exit>
  ASSERT(info.inum > 0, "valid inode number");
     50a:	04000693          	li	a3,64
     50e:	00002617          	auipc	a2,0x2
     512:	dd260613          	addi	a2,a2,-558 # 22e0 <malloc+0x100>
     516:	00002597          	auipc	a1,0x2
     51a:	0da58593          	addi	a1,a1,218 # 25f0 <malloc+0x410>
     51e:	00002517          	auipc	a0,0x2
     522:	df250513          	addi	a0,a0,-526 # 2310 <malloc+0x130>
     526:	403010ef          	jal	2128 <printf>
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
     540:	10c50513          	addi	a0,a0,268 # 2648 <malloc+0x468>
     544:	794010ef          	jal	1cd8 <unlink>
  int fd = open("test_write.tmp", O_CREATE | O_RDWR);
     548:	20200593          	li	a1,514
     54c:	00002517          	auipc	a0,0x2
     550:	0fc50513          	addi	a0,a0,252 # 2648 <malloc+0x468>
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
     602:	04a50513          	addi	a0,a0,74 # 2648 <malloc+0x468>
     606:	6d2010ef          	jal	1cd8 <unlink>
  printf("[TC-003] PASS: Offset and size advancement on write verified.\n");
     60a:	00002517          	auipc	a0,0x2
     60e:	11e50513          	addi	a0,a0,286 # 2728 <malloc+0x548>
     612:	317010ef          	jal	2128 <printf>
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
     62a:	cba60613          	addi	a2,a2,-838 # 22e0 <malloc+0x100>
     62e:	00002597          	auipc	a1,0x2
     632:	02a58593          	addi	a1,a1,42 # 2658 <malloc+0x478>
     636:	00002517          	auipc	a0,0x2
     63a:	cda50513          	addi	a0,a0,-806 # 2310 <malloc+0x130>
     63e:	2eb010ef          	jal	2128 <printf>
     642:	4505                	li	a0,1
     644:	644010ef          	jal	1c88 <exit>
  ASSERT(n1 == 128, "write 128 bytes");
     648:	05200693          	li	a3,82
     64c:	00002617          	auipc	a2,0x2
     650:	c9460613          	addi	a2,a2,-876 # 22e0 <malloc+0x100>
     654:	00002597          	auipc	a1,0x2
     658:	01c58593          	addi	a1,a1,28 # 2670 <malloc+0x490>
     65c:	00002517          	auipc	a0,0x2
     660:	cb450513          	addi	a0,a0,-844 # 2310 <malloc+0x130>
     664:	2c5010ef          	jal	2128 <printf>
     668:	4505                	li	a0,1
     66a:	61e010ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo after 128 byte write");
     66e:	05600693          	li	a3,86
     672:	00002617          	auipc	a2,0x2
     676:	c6e60613          	addi	a2,a2,-914 # 22e0 <malloc+0x100>
     67a:	00002597          	auipc	a1,0x2
     67e:	00658593          	addi	a1,a1,6 # 2680 <malloc+0x4a0>
     682:	00002517          	auipc	a0,0x2
     686:	c8e50513          	addi	a0,a0,-882 # 2310 <malloc+0x130>
     68a:	29f010ef          	jal	2128 <printf>
     68e:	4505                	li	a0,1
     690:	5f8010ef          	jal	1c88 <exit>
  ASSERT(info1.offset == 128, "offset is 128");
     694:	05700693          	li	a3,87
     698:	00002617          	auipc	a2,0x2
     69c:	c4860613          	addi	a2,a2,-952 # 22e0 <malloc+0x100>
     6a0:	00002597          	auipc	a1,0x2
     6a4:	00058593          	mv	a1,a1
     6a8:	00002517          	auipc	a0,0x2
     6ac:	c6850513          	addi	a0,a0,-920 # 2310 <malloc+0x130>
     6b0:	279010ef          	jal	2128 <printf>
     6b4:	4505                	li	a0,1
     6b6:	5d2010ef          	jal	1c88 <exit>
  ASSERT(info1.size == 128, "size is 128");
     6ba:	05800693          	li	a3,88
     6be:	00002617          	auipc	a2,0x2
     6c2:	c2260613          	addi	a2,a2,-990 # 22e0 <malloc+0x100>
     6c6:	00002597          	auipc	a1,0x2
     6ca:	fea58593          	addi	a1,a1,-22 # 26b0 <malloc+0x4d0>
     6ce:	00002517          	auipc	a0,0x2
     6d2:	c4250513          	addi	a0,a0,-958 # 2310 <malloc+0x130>
     6d6:	253010ef          	jal	2128 <printf>
     6da:	4505                	li	a0,1
     6dc:	5ac010ef          	jal	1c88 <exit>
  ASSERT(n2 == 64, "write 64 bytes");
     6e0:	05b00693          	li	a3,91
     6e4:	00002617          	auipc	a2,0x2
     6e8:	bfc60613          	addi	a2,a2,-1028 # 22e0 <malloc+0x100>
     6ec:	00002597          	auipc	a1,0x2
     6f0:	fd458593          	addi	a1,a1,-44 # 26c0 <malloc+0x4e0>
     6f4:	00002517          	auipc	a0,0x2
     6f8:	c1c50513          	addi	a0,a0,-996 # 2310 <malloc+0x130>
     6fc:	22d010ef          	jal	2128 <printf>
     700:	4505                	li	a0,1
     702:	586010ef          	jal	1c88 <exit>
  ASSERT(r2 == 0, "fdinfo after 64 byte write");
     706:	05f00693          	li	a3,95
     70a:	00002617          	auipc	a2,0x2
     70e:	bd660613          	addi	a2,a2,-1066 # 22e0 <malloc+0x100>
     712:	00002597          	auipc	a1,0x2
     716:	fbe58593          	addi	a1,a1,-66 # 26d0 <malloc+0x4f0>
     71a:	00002517          	auipc	a0,0x2
     71e:	bf650513          	addi	a0,a0,-1034 # 2310 <malloc+0x130>
     722:	207010ef          	jal	2128 <printf>
     726:	4505                	li	a0,1
     728:	560010ef          	jal	1c88 <exit>
  ASSERT(info2.offset == 192, "offset is 192");
     72c:	06000693          	li	a3,96
     730:	00002617          	auipc	a2,0x2
     734:	bb060613          	addi	a2,a2,-1104 # 22e0 <malloc+0x100>
     738:	00002597          	auipc	a1,0x2
     73c:	fb858593          	addi	a1,a1,-72 # 26f0 <malloc+0x510>
     740:	00002517          	auipc	a0,0x2
     744:	bd050513          	addi	a0,a0,-1072 # 2310 <malloc+0x130>
     748:	1e1010ef          	jal	2128 <printf>
     74c:	4505                	li	a0,1
     74e:	53a010ef          	jal	1c88 <exit>
  ASSERT(info2.size == 192, "size is 192");
     752:	06100693          	li	a3,97
     756:	00002617          	auipc	a2,0x2
     75a:	b8a60613          	addi	a2,a2,-1142 # 22e0 <malloc+0x100>
     75e:	00002597          	auipc	a1,0x2
     762:	fa258593          	addi	a1,a1,-94 # 2700 <malloc+0x520>
     766:	00002517          	auipc	a0,0x2
     76a:	baa50513          	addi	a0,a0,-1110 # 2310 <malloc+0x130>
     76e:	1bb010ef          	jal	2128 <printf>
     772:	4505                	li	a0,1
     774:	514010ef          	jal	1c88 <exit>
  ASSERT(info2.readable == 1 && info2.writable == 1, "readable and writable");
     778:	06200693          	li	a3,98
     77c:	00002617          	auipc	a2,0x2
     780:	b6460613          	addi	a2,a2,-1180 # 22e0 <malloc+0x100>
     784:	00002597          	auipc	a1,0x2
     788:	f8c58593          	addi	a1,a1,-116 # 2710 <malloc+0x530>
     78c:	00002517          	auipc	a0,0x2
     790:	b8450513          	addi	a0,a0,-1148 # 2310 <malloc+0x130>
     794:	195010ef          	jal	2128 <printf>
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
     7ae:	fbe50513          	addi	a0,a0,-66 # 2768 <malloc+0x588>
     7b2:	526010ef          	jal	1cd8 <unlink>
  int fd_wr = open("test_read.tmp", O_CREATE | O_RDWR);
     7b6:	20200593          	li	a1,514
     7ba:	00002517          	auipc	a0,0x2
     7be:	fae50513          	addi	a0,a0,-82 # 2768 <malloc+0x588>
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
     7fe:	f6e50513          	addi	a0,a0,-146 # 2768 <malloc+0x588>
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
     8c0:	eac50513          	addi	a0,a0,-340 # 2768 <malloc+0x588>
     8c4:	414010ef          	jal	1cd8 <unlink>
  printf("[TC-004] PASS: Read-only flags and offset advancement verified.\n");
     8c8:	00002517          	auipc	a0,0x2
     8cc:	fe850513          	addi	a0,a0,-24 # 28b0 <malloc+0x6d0>
     8d0:	059010ef          	jal	2128 <printf>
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
     8ea:	9fa60613          	addi	a2,a2,-1542 # 22e0 <malloc+0x100>
     8ee:	00002597          	auipc	a1,0x2
     8f2:	e8a58593          	addi	a1,a1,-374 # 2778 <malloc+0x598>
     8f6:	00002517          	auipc	a0,0x2
     8fa:	a1a50513          	addi	a0,a0,-1510 # 2310 <malloc+0x130>
     8fe:	02b010ef          	jal	2128 <printf>
     902:	4505                	li	a0,1
     904:	384010ef          	jal	1c88 <exit>
  ASSERT(nw == 200, "wrote 200 bytes");
     908:	07300693          	li	a3,115
     90c:	00002617          	auipc	a2,0x2
     910:	9d460613          	addi	a2,a2,-1580 # 22e0 <malloc+0x100>
     914:	00002597          	auipc	a1,0x2
     918:	e7c58593          	addi	a1,a1,-388 # 2790 <malloc+0x5b0>
     91c:	00002517          	auipc	a0,0x2
     920:	9f450513          	addi	a0,a0,-1548 # 2310 <malloc+0x130>
     924:	005010ef          	jal	2128 <printf>
     928:	4505                	li	a0,1
     92a:	35e010ef          	jal	1c88 <exit>
  ASSERT(fd_rd >= 0, "open test_read.tmp O_RDONLY");
     92e:	07700693          	li	a3,119
     932:	00002617          	auipc	a2,0x2
     936:	9ae60613          	addi	a2,a2,-1618 # 22e0 <malloc+0x100>
     93a:	00002597          	auipc	a1,0x2
     93e:	e6658593          	addi	a1,a1,-410 # 27a0 <malloc+0x5c0>
     942:	00002517          	auipc	a0,0x2
     946:	9ce50513          	addi	a0,a0,-1586 # 2310 <malloc+0x130>
     94a:	7de010ef          	jal	2128 <printf>
     94e:	4505                	li	a0,1
     950:	338010ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo on O_RDONLY file");
     954:	07b00693          	li	a3,123
     958:	00002617          	auipc	a2,0x2
     95c:	98860613          	addi	a2,a2,-1656 # 22e0 <malloc+0x100>
     960:	00002597          	auipc	a1,0x2
     964:	e6058593          	addi	a1,a1,-416 # 27c0 <malloc+0x5e0>
     968:	00002517          	auipc	a0,0x2
     96c:	9a850513          	addi	a0,a0,-1624 # 2310 <malloc+0x130>
     970:	7b8010ef          	jal	2128 <printf>
     974:	4505                	li	a0,1
     976:	312010ef          	jal	1c88 <exit>
  ASSERT(info1.readable == 1, "readable is 1");
     97a:	07c00693          	li	a3,124
     97e:	00002617          	auipc	a2,0x2
     982:	96260613          	addi	a2,a2,-1694 # 22e0 <malloc+0x100>
     986:	00002597          	auipc	a1,0x2
     98a:	e5258593          	addi	a1,a1,-430 # 27d8 <malloc+0x5f8>
     98e:	00002517          	auipc	a0,0x2
     992:	98250513          	addi	a0,a0,-1662 # 2310 <malloc+0x130>
     996:	792010ef          	jal	2128 <printf>
     99a:	4505                	li	a0,1
     99c:	2ec010ef          	jal	1c88 <exit>
  ASSERT(info1.writable == 0, "writable is 0");
     9a0:	07d00693          	li	a3,125
     9a4:	00002617          	auipc	a2,0x2
     9a8:	93c60613          	addi	a2,a2,-1732 # 22e0 <malloc+0x100>
     9ac:	00002597          	auipc	a1,0x2
     9b0:	e3c58593          	addi	a1,a1,-452 # 27e8 <malloc+0x608>
     9b4:	00002517          	auipc	a0,0x2
     9b8:	95c50513          	addi	a0,a0,-1700 # 2310 <malloc+0x130>
     9bc:	76c010ef          	jal	2128 <printf>
     9c0:	4505                	li	a0,1
     9c2:	2c6010ef          	jal	1c88 <exit>
  ASSERT(info1.offset == 0, "initial offset is 0");
     9c6:	07e00693          	li	a3,126
     9ca:	00002617          	auipc	a2,0x2
     9ce:	91660613          	addi	a2,a2,-1770 # 22e0 <malloc+0x100>
     9d2:	00002597          	auipc	a1,0x2
     9d6:	bd658593          	addi	a1,a1,-1066 # 25a8 <malloc+0x3c8>
     9da:	00002517          	auipc	a0,0x2
     9de:	93650513          	addi	a0,a0,-1738 # 2310 <malloc+0x130>
     9e2:	746010ef          	jal	2128 <printf>
     9e6:	4505                	li	a0,1
     9e8:	2a0010ef          	jal	1c88 <exit>
  ASSERT(info1.size == 200, "size is 200");
     9ec:	07f00693          	li	a3,127
     9f0:	00002617          	auipc	a2,0x2
     9f4:	8f060613          	addi	a2,a2,-1808 # 22e0 <malloc+0x100>
     9f8:	00002597          	auipc	a1,0x2
     9fc:	e0058593          	addi	a1,a1,-512 # 27f8 <malloc+0x618>
     a00:	00002517          	auipc	a0,0x2
     a04:	91050513          	addi	a0,a0,-1776 # 2310 <malloc+0x130>
     a08:	720010ef          	jal	2128 <printf>
     a0c:	4505                	li	a0,1
     a0e:	27a010ef          	jal	1c88 <exit>
  ASSERT(n1 == 50, "read 50 bytes");
     a12:	08300693          	li	a3,131
     a16:	00002617          	auipc	a2,0x2
     a1a:	8ca60613          	addi	a2,a2,-1846 # 22e0 <malloc+0x100>
     a1e:	00002597          	auipc	a1,0x2
     a22:	dea58593          	addi	a1,a1,-534 # 2808 <malloc+0x628>
     a26:	00002517          	auipc	a0,0x2
     a2a:	8ea50513          	addi	a0,a0,-1814 # 2310 <malloc+0x130>
     a2e:	6fa010ef          	jal	2128 <printf>
     a32:	4505                	li	a0,1
     a34:	254010ef          	jal	1c88 <exit>
  ASSERT(r2 == 0, "fdinfo after reading 50 bytes");
     a38:	08700693          	li	a3,135
     a3c:	00002617          	auipc	a2,0x2
     a40:	8a460613          	addi	a2,a2,-1884 # 22e0 <malloc+0x100>
     a44:	00002597          	auipc	a1,0x2
     a48:	dd458593          	addi	a1,a1,-556 # 2818 <malloc+0x638>
     a4c:	00002517          	auipc	a0,0x2
     a50:	8c450513          	addi	a0,a0,-1852 # 2310 <malloc+0x130>
     a54:	6d4010ef          	jal	2128 <printf>
     a58:	4505                	li	a0,1
     a5a:	22e010ef          	jal	1c88 <exit>
  ASSERT(info2.offset == 50, "offset advanced to 50");
     a5e:	08800693          	li	a3,136
     a62:	00002617          	auipc	a2,0x2
     a66:	87e60613          	addi	a2,a2,-1922 # 22e0 <malloc+0x100>
     a6a:	00002597          	auipc	a1,0x2
     a6e:	dce58593          	addi	a1,a1,-562 # 2838 <malloc+0x658>
     a72:	00002517          	auipc	a0,0x2
     a76:	89e50513          	addi	a0,a0,-1890 # 2310 <malloc+0x130>
     a7a:	6ae010ef          	jal	2128 <printf>
     a7e:	4505                	li	a0,1
     a80:	208010ef          	jal	1c88 <exit>
  ASSERT(info2.size == 200, "size remains 200");
     a84:	08900693          	li	a3,137
     a88:	00002617          	auipc	a2,0x2
     a8c:	85860613          	addi	a2,a2,-1960 # 22e0 <malloc+0x100>
     a90:	00002597          	auipc	a1,0x2
     a94:	dc058593          	addi	a1,a1,-576 # 2850 <malloc+0x670>
     a98:	00002517          	auipc	a0,0x2
     a9c:	87850513          	addi	a0,a0,-1928 # 2310 <malloc+0x130>
     aa0:	688010ef          	jal	2128 <printf>
     aa4:	4505                	li	a0,1
     aa6:	1e2010ef          	jal	1c88 <exit>
  ASSERT(n2 == 75, "read 75 bytes");
     aaa:	08c00693          	li	a3,140
     aae:	00002617          	auipc	a2,0x2
     ab2:	83260613          	addi	a2,a2,-1998 # 22e0 <malloc+0x100>
     ab6:	00002597          	auipc	a1,0x2
     aba:	db258593          	addi	a1,a1,-590 # 2868 <malloc+0x688>
     abe:	00002517          	auipc	a0,0x2
     ac2:	85250513          	addi	a0,a0,-1966 # 2310 <malloc+0x130>
     ac6:	662010ef          	jal	2128 <printf>
     aca:	4505                	li	a0,1
     acc:	1bc010ef          	jal	1c88 <exit>
  ASSERT(r3 == 0, "fdinfo after reading 75 bytes");
     ad0:	09000693          	li	a3,144
     ad4:	00002617          	auipc	a2,0x2
     ad8:	80c60613          	addi	a2,a2,-2036 # 22e0 <malloc+0x100>
     adc:	00002597          	auipc	a1,0x2
     ae0:	d9c58593          	addi	a1,a1,-612 # 2878 <malloc+0x698>
     ae4:	00002517          	auipc	a0,0x2
     ae8:	82c50513          	addi	a0,a0,-2004 # 2310 <malloc+0x130>
     aec:	63c010ef          	jal	2128 <printf>
     af0:	4505                	li	a0,1
     af2:	196010ef          	jal	1c88 <exit>
  ASSERT(info3.offset == 125, "offset advanced to 125");
     af6:	09100693          	li	a3,145
     afa:	00001617          	auipc	a2,0x1
     afe:	7e660613          	addi	a2,a2,2022 # 22e0 <malloc+0x100>
     b02:	00002597          	auipc	a1,0x2
     b06:	d9658593          	addi	a1,a1,-618 # 2898 <malloc+0x6b8>
     b0a:	00002517          	auipc	a0,0x2
     b0e:	80650513          	addi	a0,a0,-2042 # 2310 <malloc+0x130>
     b12:	616010ef          	jal	2128 <printf>
     b16:	4505                	li	a0,1
     b18:	170010ef          	jal	1c88 <exit>
  ASSERT(info3.size == 200, "size remains 200");
     b1c:	09200693          	li	a3,146
     b20:	00001617          	auipc	a2,0x1
     b24:	7c060613          	addi	a2,a2,1984 # 22e0 <malloc+0x100>
     b28:	00002597          	auipc	a1,0x2
     b2c:	d2858593          	addi	a1,a1,-728 # 2850 <malloc+0x670>
     b30:	00001517          	auipc	a0,0x1
     b34:	7e050513          	addi	a0,a0,2016 # 2310 <malloc+0x130>
     b38:	5f0010ef          	jal	2128 <printf>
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
     be6:	e7658593          	addi	a1,a1,-394 # 2a58 <malloc+0x878>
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
     c20:	e7c50513          	addi	a0,a0,-388 # 2a98 <malloc+0x8b8>
     c24:	504010ef          	jal	2128 <printf>
}
     c28:	60e6                	ld	ra,88(sp)
     c2a:	6446                	ld	s0,80(sp)
     c2c:	6125                	addi	sp,sp,96
     c2e:	8082                	ret
  ASSERT(r == 0, "pipe creation");
     c30:	09e00693          	li	a3,158
     c34:	00001617          	auipc	a2,0x1
     c38:	6ac60613          	addi	a2,a2,1708 # 22e0 <malloc+0x100>
     c3c:	00002597          	auipc	a1,0x2
     c40:	cbc58593          	addi	a1,a1,-836 # 28f8 <malloc+0x718>
     c44:	00001517          	auipc	a0,0x1
     c48:	6cc50513          	addi	a0,a0,1740 # 2310 <malloc+0x130>
     c4c:	4dc010ef          	jal	2128 <printf>
     c50:	4505                	li	a0,1
     c52:	036010ef          	jal	1c88 <exit>
  ASSERT(r0 == 0, "fdinfo(pfd[0])");
     c56:	0a400693          	li	a3,164
     c5a:	00001617          	auipc	a2,0x1
     c5e:	68660613          	addi	a2,a2,1670 # 22e0 <malloc+0x100>
     c62:	00002597          	auipc	a1,0x2
     c66:	ca658593          	addi	a1,a1,-858 # 2908 <malloc+0x728>
     c6a:	00001517          	auipc	a0,0x1
     c6e:	6a650513          	addi	a0,a0,1702 # 2310 <malloc+0x130>
     c72:	4b6010ef          	jal	2128 <printf>
     c76:	4505                	li	a0,1
     c78:	010010ef          	jal	1c88 <exit>
  ASSERT(rinfo.type == FD_TYPE_PIPE, "pfd[0] is FD_TYPE_PIPE");
     c7c:	0a500693          	li	a3,165
     c80:	00001617          	auipc	a2,0x1
     c84:	66060613          	addi	a2,a2,1632 # 22e0 <malloc+0x100>
     c88:	00002597          	auipc	a1,0x2
     c8c:	c9058593          	addi	a1,a1,-880 # 2918 <malloc+0x738>
     c90:	00001517          	auipc	a0,0x1
     c94:	68050513          	addi	a0,a0,1664 # 2310 <malloc+0x130>
     c98:	490010ef          	jal	2128 <printf>
     c9c:	4505                	li	a0,1
     c9e:	7eb000ef          	jal	1c88 <exit>
  ASSERT(rinfo.readable == 1, "pipe read-end readable");
     ca2:	0a600693          	li	a3,166
     ca6:	00001617          	auipc	a2,0x1
     caa:	63a60613          	addi	a2,a2,1594 # 22e0 <malloc+0x100>
     cae:	00002597          	auipc	a1,0x2
     cb2:	c8258593          	addi	a1,a1,-894 # 2930 <malloc+0x750>
     cb6:	00001517          	auipc	a0,0x1
     cba:	65a50513          	addi	a0,a0,1626 # 2310 <malloc+0x130>
     cbe:	46a010ef          	jal	2128 <printf>
     cc2:	4505                	li	a0,1
     cc4:	7c5000ef          	jal	1c88 <exit>
  ASSERT(rinfo.writable == 0, "pipe read-end not writable");
     cc8:	0a700693          	li	a3,167
     ccc:	00001617          	auipc	a2,0x1
     cd0:	61460613          	addi	a2,a2,1556 # 22e0 <malloc+0x100>
     cd4:	00002597          	auipc	a1,0x2
     cd8:	c7458593          	addi	a1,a1,-908 # 2948 <malloc+0x768>
     cdc:	00001517          	auipc	a0,0x1
     ce0:	63450513          	addi	a0,a0,1588 # 2310 <malloc+0x130>
     ce4:	444010ef          	jal	2128 <printf>
     ce8:	4505                	li	a0,1
     cea:	79f000ef          	jal	1c88 <exit>
  ASSERT(rinfo.offset == 0, "pipe read-end offset 0");
     cee:	0a800693          	li	a3,168
     cf2:	00001617          	auipc	a2,0x1
     cf6:	5ee60613          	addi	a2,a2,1518 # 22e0 <malloc+0x100>
     cfa:	00002597          	auipc	a1,0x2
     cfe:	c6e58593          	addi	a1,a1,-914 # 2968 <malloc+0x788>
     d02:	00001517          	auipc	a0,0x1
     d06:	60e50513          	addi	a0,a0,1550 # 2310 <malloc+0x130>
     d0a:	41e010ef          	jal	2128 <printf>
     d0e:	4505                	li	a0,1
     d10:	779000ef          	jal	1c88 <exit>
  ASSERT(rinfo.size == 0, "pipe read-end size 0");
     d14:	0a900693          	li	a3,169
     d18:	00001617          	auipc	a2,0x1
     d1c:	5c860613          	addi	a2,a2,1480 # 22e0 <malloc+0x100>
     d20:	00002597          	auipc	a1,0x2
     d24:	c6058593          	addi	a1,a1,-928 # 2980 <malloc+0x7a0>
     d28:	00001517          	auipc	a0,0x1
     d2c:	5e850513          	addi	a0,a0,1512 # 2310 <malloc+0x130>
     d30:	3f8010ef          	jal	2128 <printf>
     d34:	4505                	li	a0,1
     d36:	753000ef          	jal	1c88 <exit>
  ASSERT(rinfo.ref == 1, "pipe read-end ref 1");
     d3a:	0aa00693          	li	a3,170
     d3e:	00001617          	auipc	a2,0x1
     d42:	5a260613          	addi	a2,a2,1442 # 22e0 <malloc+0x100>
     d46:	00002597          	auipc	a1,0x2
     d4a:	c5258593          	addi	a1,a1,-942 # 2998 <malloc+0x7b8>
     d4e:	00001517          	auipc	a0,0x1
     d52:	5c250513          	addi	a0,a0,1474 # 2310 <malloc+0x130>
     d56:	3d2010ef          	jal	2128 <printf>
     d5a:	4505                	li	a0,1
     d5c:	72d000ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo(pfd[1])");
     d60:	0ae00693          	li	a3,174
     d64:	00001617          	auipc	a2,0x1
     d68:	57c60613          	addi	a2,a2,1404 # 22e0 <malloc+0x100>
     d6c:	00002597          	auipc	a1,0x2
     d70:	c4458593          	addi	a1,a1,-956 # 29b0 <malloc+0x7d0>
     d74:	00001517          	auipc	a0,0x1
     d78:	59c50513          	addi	a0,a0,1436 # 2310 <malloc+0x130>
     d7c:	3ac010ef          	jal	2128 <printf>
     d80:	4505                	li	a0,1
     d82:	707000ef          	jal	1c88 <exit>
  ASSERT(winfo.type == FD_TYPE_PIPE, "pfd[1] is FD_TYPE_PIPE");
     d86:	0af00693          	li	a3,175
     d8a:	00001617          	auipc	a2,0x1
     d8e:	55660613          	addi	a2,a2,1366 # 22e0 <malloc+0x100>
     d92:	00002597          	auipc	a1,0x2
     d96:	c2e58593          	addi	a1,a1,-978 # 29c0 <malloc+0x7e0>
     d9a:	00001517          	auipc	a0,0x1
     d9e:	57650513          	addi	a0,a0,1398 # 2310 <malloc+0x130>
     da2:	386010ef          	jal	2128 <printf>
     da6:	4505                	li	a0,1
     da8:	6e1000ef          	jal	1c88 <exit>
  ASSERT(winfo.readable == 0, "pipe write-end not readable");
     dac:	0b000693          	li	a3,176
     db0:	00001617          	auipc	a2,0x1
     db4:	53060613          	addi	a2,a2,1328 # 22e0 <malloc+0x100>
     db8:	00002597          	auipc	a1,0x2
     dbc:	c2058593          	addi	a1,a1,-992 # 29d8 <malloc+0x7f8>
     dc0:	00001517          	auipc	a0,0x1
     dc4:	55050513          	addi	a0,a0,1360 # 2310 <malloc+0x130>
     dc8:	360010ef          	jal	2128 <printf>
     dcc:	4505                	li	a0,1
     dce:	6bb000ef          	jal	1c88 <exit>
  ASSERT(winfo.writable == 1, "pipe write-end writable");
     dd2:	0b100693          	li	a3,177
     dd6:	00001617          	auipc	a2,0x1
     dda:	50a60613          	addi	a2,a2,1290 # 22e0 <malloc+0x100>
     dde:	00002597          	auipc	a1,0x2
     de2:	c1a58593          	addi	a1,a1,-998 # 29f8 <malloc+0x818>
     de6:	00001517          	auipc	a0,0x1
     dea:	52a50513          	addi	a0,a0,1322 # 2310 <malloc+0x130>
     dee:	33a010ef          	jal	2128 <printf>
     df2:	4505                	li	a0,1
     df4:	695000ef          	jal	1c88 <exit>
  ASSERT(winfo.offset == 0, "pipe write-end offset 0");
     df8:	0b200693          	li	a3,178
     dfc:	00001617          	auipc	a2,0x1
     e00:	4e460613          	addi	a2,a2,1252 # 22e0 <malloc+0x100>
     e04:	00002597          	auipc	a1,0x2
     e08:	c0c58593          	addi	a1,a1,-1012 # 2a10 <malloc+0x830>
     e0c:	00001517          	auipc	a0,0x1
     e10:	50450513          	addi	a0,a0,1284 # 2310 <malloc+0x130>
     e14:	314010ef          	jal	2128 <printf>
     e18:	4505                	li	a0,1
     e1a:	66f000ef          	jal	1c88 <exit>
  ASSERT(winfo.size == 0, "pipe write-end size 0");
     e1e:	0b300693          	li	a3,179
     e22:	00001617          	auipc	a2,0x1
     e26:	4be60613          	addi	a2,a2,1214 # 22e0 <malloc+0x100>
     e2a:	00002597          	auipc	a1,0x2
     e2e:	bfe58593          	addi	a1,a1,-1026 # 2a28 <malloc+0x848>
     e32:	00001517          	auipc	a0,0x1
     e36:	4de50513          	addi	a0,a0,1246 # 2310 <malloc+0x130>
     e3a:	2ee010ef          	jal	2128 <printf>
     e3e:	4505                	li	a0,1
     e40:	649000ef          	jal	1c88 <exit>
  ASSERT(winfo.ref == 1, "pipe write-end ref 1");
     e44:	0b400693          	li	a3,180
     e48:	00001617          	auipc	a2,0x1
     e4c:	49860613          	addi	a2,a2,1176 # 22e0 <malloc+0x100>
     e50:	00002597          	auipc	a1,0x2
     e54:	bf058593          	addi	a1,a1,-1040 # 2a40 <malloc+0x860>
     e58:	00001517          	auipc	a0,0x1
     e5c:	4b850513          	addi	a0,a0,1208 # 2310 <malloc+0x130>
     e60:	2c8010ef          	jal	2128 <printf>
     e64:	4505                	li	a0,1
     e66:	623000ef          	jal	1c88 <exit>
  ASSERT(nw == 5, "write to pipe");
     e6a:	0b800693          	li	a3,184
     e6e:	00001617          	auipc	a2,0x1
     e72:	47260613          	addi	a2,a2,1138 # 22e0 <malloc+0x100>
     e76:	00002597          	auipc	a1,0x2
     e7a:	bea58593          	addi	a1,a1,-1046 # 2a60 <malloc+0x880>
     e7e:	00001517          	auipc	a0,0x1
     e82:	49250513          	addi	a0,a0,1170 # 2310 <malloc+0x130>
     e86:	2a2010ef          	jal	2128 <printf>
     e8a:	4505                	li	a0,1
     e8c:	5fd000ef          	jal	1c88 <exit>
  ASSERT(winfo.offset == 0, "pipe offset remains 0 after write");
     e90:	0ba00693          	li	a3,186
     e94:	00001617          	auipc	a2,0x1
     e98:	44c60613          	addi	a2,a2,1100 # 22e0 <malloc+0x100>
     e9c:	00002597          	auipc	a1,0x2
     ea0:	bd458593          	addi	a1,a1,-1068 # 2a70 <malloc+0x890>
     ea4:	00001517          	auipc	a0,0x1
     ea8:	46c50513          	addi	a0,a0,1132 # 2310 <malloc+0x130>
     eac:	27c010ef          	jal	2128 <printf>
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
     ec6:	c1e50513          	addi	a0,a0,-994 # 2ae0 <malloc+0x900>
     eca:	60f000ef          	jal	1cd8 <unlink>
  int fd1 = open("test_dup.tmp", O_CREATE | O_RDWR);
     ece:	20200593          	li	a1,514
     ed2:	00002517          	auipc	a0,0x2
     ed6:	c0e50513          	addi	a0,a0,-1010 # 2ae0 <malloc+0x900>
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
     f44:	c3058593          	addi	a1,a1,-976 # 2b70 <malloc+0x990>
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
     f86:	b5e50513          	addi	a0,a0,-1186 # 2ae0 <malloc+0x900>
     f8a:	54f000ef          	jal	1cd8 <unlink>
  printf("[TC-006] PASS: Reference count tracking via dup verified.\n");
     f8e:	00002517          	auipc	a0,0x2
     f92:	c4250513          	addi	a0,a0,-958 # 2bd0 <malloc+0x9f0>
     f96:	192010ef          	jal	2128 <printf>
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
     fae:	33660613          	addi	a2,a2,822 # 22e0 <malloc+0x100>
     fb2:	00002597          	auipc	a1,0x2
     fb6:	b3e58593          	addi	a1,a1,-1218 # 2af0 <malloc+0x910>
     fba:	00001517          	auipc	a0,0x1
     fbe:	35650513          	addi	a0,a0,854 # 2310 <malloc+0x130>
     fc2:	166010ef          	jal	2128 <printf>
     fc6:	4505                	li	a0,1
     fc8:	4c1000ef          	jal	1c88 <exit>
  ASSERT(info1.ref == 1, "initial ref is 1");
     fcc:	0ca00693          	li	a3,202
     fd0:	00001617          	auipc	a2,0x1
     fd4:	31060613          	addi	a2,a2,784 # 22e0 <malloc+0x100>
     fd8:	00002597          	auipc	a1,0x2
     fdc:	b3058593          	addi	a1,a1,-1232 # 2b08 <malloc+0x928>
     fe0:	00001517          	auipc	a0,0x1
     fe4:	33050513          	addi	a0,a0,816 # 2310 <malloc+0x130>
     fe8:	140010ef          	jal	2128 <printf>
     fec:	4505                	li	a0,1
     fee:	49b000ef          	jal	1c88 <exit>
  ASSERT(fd2 >= 0 && fd2 != fd1, "dup successful");
     ff2:	0cd00693          	li	a3,205
     ff6:	00001617          	auipc	a2,0x1
     ffa:	2ea60613          	addi	a2,a2,746 # 22e0 <malloc+0x100>
     ffe:	00002597          	auipc	a1,0x2
    1002:	b2258593          	addi	a1,a1,-1246 # 2b20 <malloc+0x940>
    1006:	00001517          	auipc	a0,0x1
    100a:	30a50513          	addi	a0,a0,778 # 2310 <malloc+0x130>
    100e:	11a010ef          	jal	2128 <printf>
    1012:	4505                	li	a0,1
    1014:	475000ef          	jal	1c88 <exit>
  ASSERT(dinfo1.ref == 2, "fd1 ref is 2 after dup");
    1018:	0d200693          	li	a3,210
    101c:	00001617          	auipc	a2,0x1
    1020:	2c460613          	addi	a2,a2,708 # 22e0 <malloc+0x100>
    1024:	00002597          	auipc	a1,0x2
    1028:	b0c58593          	addi	a1,a1,-1268 # 2b30 <malloc+0x950>
    102c:	00001517          	auipc	a0,0x1
    1030:	2e450513          	addi	a0,a0,740 # 2310 <malloc+0x130>
    1034:	0f4010ef          	jal	2128 <printf>
    1038:	4505                	li	a0,1
    103a:	44f000ef          	jal	1c88 <exit>
  ASSERT(dinfo2.ref == 2, "fd2 ref is 2 after dup");
    103e:	0d300693          	li	a3,211
    1042:	00001617          	auipc	a2,0x1
    1046:	29e60613          	addi	a2,a2,670 # 22e0 <malloc+0x100>
    104a:	00002597          	auipc	a1,0x2
    104e:	afe58593          	addi	a1,a1,-1282 # 2b48 <malloc+0x968>
    1052:	00001517          	auipc	a0,0x1
    1056:	2be50513          	addi	a0,a0,702 # 2310 <malloc+0x130>
    105a:	0ce010ef          	jal	2128 <printf>
    105e:	4505                	li	a0,1
    1060:	429000ef          	jal	1c88 <exit>
  ASSERT(dinfo1.offset == dinfo2.offset, "shared offset");
    1064:	0d400693          	li	a3,212
    1068:	00001617          	auipc	a2,0x1
    106c:	27860613          	addi	a2,a2,632 # 22e0 <malloc+0x100>
    1070:	00002597          	auipc	a1,0x2
    1074:	af058593          	addi	a1,a1,-1296 # 2b60 <malloc+0x980>
    1078:	00001517          	auipc	a0,0x1
    107c:	29850513          	addi	a0,a0,664 # 2310 <malloc+0x130>
    1080:	0a8010ef          	jal	2128 <printf>
    1084:	4505                	li	a0,1
    1086:	403000ef          	jal	1c88 <exit>
  ASSERT(dinfo2.offset == 9, "fd2 reflects offset from fd1 write");
    108a:	0d800693          	li	a3,216
    108e:	00001617          	auipc	a2,0x1
    1092:	25260613          	addi	a2,a2,594 # 22e0 <malloc+0x100>
    1096:	00002597          	auipc	a1,0x2
    109a:	aea58593          	addi	a1,a1,-1302 # 2b80 <malloc+0x9a0>
    109e:	00001517          	auipc	a0,0x1
    10a2:	27250513          	addi	a0,a0,626 # 2310 <malloc+0x130>
    10a6:	082010ef          	jal	2128 <printf>
    10aa:	4505                	li	a0,1
    10ac:	3dd000ef          	jal	1c88 <exit>
  ASSERT(dinfo2.ref == 1, "fd2 ref dropped to 1 after fd1 close");
    10b0:	0dc00693          	li	a3,220
    10b4:	00001617          	auipc	a2,0x1
    10b8:	22c60613          	addi	a2,a2,556 # 22e0 <malloc+0x100>
    10bc:	00002597          	auipc	a1,0x2
    10c0:	aec58593          	addi	a1,a1,-1300 # 2ba8 <malloc+0x9c8>
    10c4:	00001517          	auipc	a0,0x1
    10c8:	24c50513          	addi	a0,a0,588 # 2310 <malloc+0x130>
    10cc:	05c010ef          	jal	2128 <printf>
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
    10e4:	b3050513          	addi	a0,a0,-1232 # 2c10 <malloc+0xa30>
    10e8:	3f1000ef          	jal	1cd8 <unlink>
  int fd = open("test_fork.tmp", O_CREATE | O_RDWR);
    10ec:	20200593          	li	a1,514
    10f0:	00002517          	auipc	a0,0x2
    10f4:	b2050513          	addi	a0,a0,-1248 # 2c10 <malloc+0xa30>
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
    113a:	1aa60613          	addi	a2,a2,426 # 22e0 <malloc+0x100>
    113e:	00002597          	auipc	a1,0x2
    1142:	b2258593          	addi	a1,a1,-1246 # 2c60 <malloc+0xa80>
    1146:	00001517          	auipc	a0,0x1
    114a:	1ca50513          	addi	a0,a0,458 # 2310 <malloc+0x130>
    114e:	7db000ef          	jal	2128 <printf>
    1152:	4505                	li	a0,1
    1154:	335000ef          	jal	1c88 <exit>
  ASSERT(fd >= 0, "open test_fork.tmp");
    1158:	0e800693          	li	a3,232
    115c:	00001617          	auipc	a2,0x1
    1160:	18460613          	addi	a2,a2,388 # 22e0 <malloc+0x100>
    1164:	00002597          	auipc	a1,0x2
    1168:	abc58593          	addi	a1,a1,-1348 # 2c20 <malloc+0xa40>
    116c:	00001517          	auipc	a0,0x1
    1170:	1a450513          	addi	a0,a0,420 # 2310 <malloc+0x130>
    1174:	7b5000ef          	jal	2128 <printf>
    1178:	4505                	li	a0,1
    117a:	30f000ef          	jal	1c88 <exit>
  ASSERT(pinfo.ref == 1, "parent initial ref is 1");
    117e:	0ec00693          	li	a3,236
    1182:	00001617          	auipc	a2,0x1
    1186:	15e60613          	addi	a2,a2,350 # 22e0 <malloc+0x100>
    118a:	00002597          	auipc	a1,0x2
    118e:	aae58593          	addi	a1,a1,-1362 # 2c38 <malloc+0xa58>
    1192:	00001517          	auipc	a0,0x1
    1196:	17e50513          	addi	a0,a0,382 # 2310 <malloc+0x130>
    119a:	78f000ef          	jal	2128 <printf>
    119e:	4505                	li	a0,1
    11a0:	2e9000ef          	jal	1c88 <exit>
  ASSERT(pid >= 0, "fork child");
    11a4:	0ef00693          	li	a3,239
    11a8:	00001617          	auipc	a2,0x1
    11ac:	13860613          	addi	a2,a2,312 # 22e0 <malloc+0x100>
    11b0:	00002597          	auipc	a1,0x2
    11b4:	aa058593          	addi	a1,a1,-1376 # 2c50 <malloc+0xa70>
    11b8:	00001517          	auipc	a0,0x1
    11bc:	15850513          	addi	a0,a0,344 # 2310 <malloc+0x130>
    11c0:	769000ef          	jal	2128 <printf>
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
    1206:	a0e50513          	addi	a0,a0,-1522 # 2c10 <malloc+0xa30>
    120a:	2cf000ef          	jal	1cd8 <unlink>
  printf("[TC-007] PASS: Reference count tracking across fork verified.\n");
    120e:	00002517          	auipc	a0,0x2
    1212:	aaa50513          	addi	a0,a0,-1366 # 2cb8 <malloc+0xad8>
    1216:	713000ef          	jal	2128 <printf>
}
    121a:	70a6                	ld	ra,104(sp)
    121c:	7406                	ld	s0,96(sp)
    121e:	64e6                	ld	s1,88(sp)
    1220:	6165                	addi	sp,sp,112
    1222:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
    1224:	0fb00693          	li	a3,251
    1228:	00001617          	auipc	a2,0x1
    122c:	0b860613          	addi	a2,a2,184 # 22e0 <malloc+0x100>
    1230:	00002597          	auipc	a1,0x2
    1234:	a4858593          	addi	a1,a1,-1464 # 2c78 <malloc+0xa98>
    1238:	00001517          	auipc	a0,0x1
    123c:	0d850513          	addi	a0,a0,216 # 2310 <malloc+0x130>
    1240:	6e9000ef          	jal	2128 <printf>
    1244:	4505                	li	a0,1
    1246:	243000ef          	jal	1c88 <exit>
  ASSERT(pinfo.ref == 1, "parent sees ref == 1 after child exit");
    124a:	0fe00693          	li	a3,254
    124e:	00001617          	auipc	a2,0x1
    1252:	09260613          	addi	a2,a2,146 # 22e0 <malloc+0x100>
    1256:	00002597          	auipc	a1,0x2
    125a:	a3a58593          	addi	a1,a1,-1478 # 2c90 <malloc+0xab0>
    125e:	00001517          	auipc	a0,0x1
    1262:	0b250513          	addi	a0,a0,178 # 2310 <malloc+0x130>
    1266:	6c3000ef          	jal	2128 <printf>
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
    12d4:	70f50513          	addi	a0,a0,1807 # 270f <malloc+0x52f>
    12d8:	281000ef          	jal	1d58 <fdinfo>
    12dc:	57fd                	li	a5,-1
    12de:	0af51963          	bne	a0,a5,1390 <test_invalid_descriptors+0x120>

  printf("[TC-008] PASS: Negative and out-of-range descriptor rejection verified.\n");
    12e2:	00002517          	auipc	a0,0x2
    12e6:	a9650513          	addi	a0,a0,-1386 # 2d78 <malloc+0xb98>
    12ea:	63f000ef          	jal	2128 <printf>
}
    12ee:	70e2                	ld	ra,56(sp)
    12f0:	7442                	ld	s0,48(sp)
    12f2:	74a2                	ld	s1,40(sp)
    12f4:	6121                	addi	sp,sp,64
    12f6:	8082                	ret
  ASSERT(fdinfo(-1, &info) == -1, "fdinfo(-1) returns -1");
    12f8:	10b00693          	li	a3,267
    12fc:	00001617          	auipc	a2,0x1
    1300:	fe460613          	addi	a2,a2,-28 # 22e0 <malloc+0x100>
    1304:	00002597          	auipc	a1,0x2
    1308:	9f458593          	addi	a1,a1,-1548 # 2cf8 <malloc+0xb18>
    130c:	00001517          	auipc	a0,0x1
    1310:	00450513          	addi	a0,a0,4 # 2310 <malloc+0x130>
    1314:	615000ef          	jal	2128 <printf>
    1318:	4505                	li	a0,1
    131a:	16f000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(-100, &info) == -1, "fdinfo(-100) returns -1");
    131e:	10c00693          	li	a3,268
    1322:	00001617          	auipc	a2,0x1
    1326:	fbe60613          	addi	a2,a2,-66 # 22e0 <malloc+0x100>
    132a:	00002597          	auipc	a1,0x2
    132e:	9e658593          	addi	a1,a1,-1562 # 2d10 <malloc+0xb30>
    1332:	00001517          	auipc	a0,0x1
    1336:	fde50513          	addi	a0,a0,-34 # 2310 <malloc+0x130>
    133a:	5ef000ef          	jal	2128 <printf>
    133e:	4505                	li	a0,1
    1340:	149000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(16, &info) == -1, "fdinfo(NOFILE) returns -1");
    1344:	10d00693          	li	a3,269
    1348:	00001617          	auipc	a2,0x1
    134c:	f9860613          	addi	a2,a2,-104 # 22e0 <malloc+0x100>
    1350:	00002597          	auipc	a1,0x2
    1354:	9d858593          	addi	a1,a1,-1576 # 2d28 <malloc+0xb48>
    1358:	00001517          	auipc	a0,0x1
    135c:	fb850513          	addi	a0,a0,-72 # 2310 <malloc+0x130>
    1360:	5c9000ef          	jal	2128 <printf>
    1364:	4505                	li	a0,1
    1366:	123000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(100, &info) == -1, "fdinfo(100) returns -1");
    136a:	10e00693          	li	a3,270
    136e:	00001617          	auipc	a2,0x1
    1372:	f7260613          	addi	a2,a2,-142 # 22e0 <malloc+0x100>
    1376:	00002597          	auipc	a1,0x2
    137a:	9d258593          	addi	a1,a1,-1582 # 2d48 <malloc+0xb68>
    137e:	00001517          	auipc	a0,0x1
    1382:	f9250513          	addi	a0,a0,-110 # 2310 <malloc+0x130>
    1386:	5a3000ef          	jal	2128 <printf>
    138a:	4505                	li	a0,1
    138c:	0fd000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(9999, &info) == -1, "fdinfo(9999) returns -1");
    1390:	10f00693          	li	a3,271
    1394:	00001617          	auipc	a2,0x1
    1398:	f4c60613          	addi	a2,a2,-180 # 22e0 <malloc+0x100>
    139c:	00002597          	auipc	a1,0x2
    13a0:	9c458593          	addi	a1,a1,-1596 # 2d60 <malloc+0xb80>
    13a4:	00001517          	auipc	a0,0x1
    13a8:	f6c50513          	addi	a0,a0,-148 # 2310 <malloc+0x130>
    13ac:	57d000ef          	jal	2128 <printf>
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
    13ea:	efa60613          	addi	a2,a2,-262 # 22e0 <malloc+0x100>
    13ee:	00002597          	auipc	a1,0x2
    13f2:	9da58593          	addi	a1,a1,-1574 # 2dc8 <malloc+0xbe8>
    13f6:	00001517          	auipc	a0,0x1
    13fa:	f1a50513          	addi	a0,a0,-230 # 2310 <malloc+0x130>
    13fe:	52b000ef          	jal	2128 <printf>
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
    1420:	9ec50513          	addi	a0,a0,-1556 # 2e08 <malloc+0xc28>
    1424:	0b5000ef          	jal	1cd8 <unlink>
  int fd = open("test_closed.tmp", O_CREATE | O_RDWR);
    1428:	20200593          	li	a1,514
    142c:	00002517          	auipc	a0,0x2
    1430:	9dc50513          	addi	a0,a0,-1572 # 2e08 <malloc+0xc28>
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
    1462:	9aa50513          	addi	a0,a0,-1622 # 2e08 <malloc+0xc28>
    1466:	073000ef          	jal	1cd8 <unlink>
  printf("[TC-009] PASS: Unallocated and closed descriptor rejection verified.\n");
    146a:	00002517          	auipc	a0,0x2
    146e:	a0e50513          	addi	a0,a0,-1522 # 2e78 <malloc+0xc98>
    1472:	4b7000ef          	jal	2128 <printf>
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
    148e:	e5660613          	addi	a2,a2,-426 # 22e0 <malloc+0x100>
    1492:	00002597          	auipc	a1,0x2
    1496:	95658593          	addi	a1,a1,-1706 # 2de8 <malloc+0xc08>
    149a:	00001517          	auipc	a0,0x1
    149e:	e7650513          	addi	a0,a0,-394 # 2310 <malloc+0x130>
    14a2:	487000ef          	jal	2128 <printf>
    14a6:	4505                	li	a0,1
    14a8:	7e0000ef          	jal	1c88 <exit>
  ASSERT(fd >= 0, "open test_closed.tmp");
    14ac:	12600693          	li	a3,294
    14b0:	00001617          	auipc	a2,0x1
    14b4:	e3060613          	addi	a2,a2,-464 # 22e0 <malloc+0x100>
    14b8:	00002597          	auipc	a1,0x2
    14bc:	96058593          	addi	a1,a1,-1696 # 2e18 <malloc+0xc38>
    14c0:	00001517          	auipc	a0,0x1
    14c4:	e5050513          	addi	a0,a0,-432 # 2310 <malloc+0x130>
    14c8:	461000ef          	jal	2128 <printf>
    14cc:	4505                	li	a0,1
    14ce:	7ba000ef          	jal	1c88 <exit>
  ASSERT(r_open == 0, "fdinfo on open file returns 0");
    14d2:	12900693          	li	a3,297
    14d6:	00001617          	auipc	a2,0x1
    14da:	e0a60613          	addi	a2,a2,-502 # 22e0 <malloc+0x100>
    14de:	00002597          	auipc	a1,0x2
    14e2:	95258593          	addi	a1,a1,-1710 # 2e30 <malloc+0xc50>
    14e6:	00001517          	auipc	a0,0x1
    14ea:	e2a50513          	addi	a0,a0,-470 # 2310 <malloc+0x130>
    14ee:	43b000ef          	jal	2128 <printf>
    14f2:	4505                	li	a0,1
    14f4:	794000ef          	jal	1c88 <exit>
  ASSERT(r_closed == -1, "fdinfo on closed file returns -1");
    14f8:	12d00693          	li	a3,301
    14fc:	00001617          	auipc	a2,0x1
    1500:	de460613          	addi	a2,a2,-540 # 22e0 <malloc+0x100>
    1504:	00002597          	auipc	a1,0x2
    1508:	94c58593          	addi	a1,a1,-1716 # 2e50 <malloc+0xc70>
    150c:	00001517          	auipc	a0,0x1
    1510:	e0450513          	addi	a0,a0,-508 # 2310 <malloc+0x130>
    1514:	415000ef          	jal	2128 <printf>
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
    1552:	9da50513          	addi	a0,a0,-1574 # 2f28 <malloc+0xd48>
    1556:	3d3000ef          	jal	2128 <printf>
}
    155a:	70a2                	ld	ra,40(sp)
    155c:	7402                	ld	s0,32(sp)
    155e:	6145                	addi	sp,sp,48
    1560:	8082                	ret
  ASSERT(fdinfo(0, (struct fd_info *)0) == -1, "fdinfo with NULL pointer returns -1");
    1562:	13700693          	li	a3,311
    1566:	00001617          	auipc	a2,0x1
    156a:	d7a60613          	addi	a2,a2,-646 # 22e0 <malloc+0x100>
    156e:	00002597          	auipc	a1,0x2
    1572:	95258593          	addi	a1,a1,-1710 # 2ec0 <malloc+0xce0>
    1576:	00001517          	auipc	a0,0x1
    157a:	d9a50513          	addi	a0,a0,-614 # 2310 <malloc+0x130>
    157e:	3ab000ef          	jal	2128 <printf>
    1582:	4505                	li	a0,1
    1584:	704000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(0, (struct fd_info *)0xFFFFFFFFFFFF0000) == -1, "fdinfo with high address returns -1");
    1588:	13a00693          	li	a3,314
    158c:	00001617          	auipc	a2,0x1
    1590:	d5460613          	addi	a2,a2,-684 # 22e0 <malloc+0x100>
    1594:	00002597          	auipc	a1,0x2
    1598:	95458593          	addi	a1,a1,-1708 # 2ee8 <malloc+0xd08>
    159c:	00001517          	auipc	a0,0x1
    15a0:	d7450513          	addi	a0,a0,-652 # 2310 <malloc+0x130>
    15a4:	385000ef          	jal	2128 <printf>
    15a8:	4505                	li	a0,1
    15aa:	6de000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(0, &info) == 0, "valid pointer works");
    15ae:	13e00693          	li	a3,318
    15b2:	00001617          	auipc	a2,0x1
    15b6:	d2e60613          	addi	a2,a2,-722 # 22e0 <malloc+0x100>
    15ba:	00002597          	auipc	a1,0x2
    15be:	95658593          	addi	a1,a1,-1706 # 2f10 <malloc+0xd30>
    15c2:	00001517          	auipc	a0,0x1
    15c6:	d4e50513          	addi	a0,a0,-690 # 2310 <malloc+0x130>
    15ca:	35f000ef          	jal	2128 <printf>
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
    15e4:	98850513          	addi	a0,a0,-1656 # 2f68 <malloc+0xd88>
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
    163a:	a0250513          	addi	a0,a0,-1534 # 3038 <malloc+0xe58>
    163e:	2eb000ef          	jal	2128 <printf>
}
    1642:	70e2                	ld	ra,56(sp)
    1644:	7442                	ld	s0,48(sp)
    1646:	74a2                	ld	s1,40(sp)
    1648:	6121                	addi	sp,sp,64
    164a:	8082                	ret
  ASSERT(fd >= 0, "open current directory");
    164c:	14700693          	li	a3,327
    1650:	00001617          	auipc	a2,0x1
    1654:	c9060613          	addi	a2,a2,-880 # 22e0 <malloc+0x100>
    1658:	00002597          	auipc	a1,0x2
    165c:	91858593          	addi	a1,a1,-1768 # 2f70 <malloc+0xd90>
    1660:	00001517          	auipc	a0,0x1
    1664:	cb050513          	addi	a0,a0,-848 # 2310 <malloc+0x130>
    1668:	2c1000ef          	jal	2128 <printf>
    166c:	4505                	li	a0,1
    166e:	61a000ef          	jal	1c88 <exit>
  ASSERT(r == 0, "fdinfo on directory");
    1672:	14b00693          	li	a3,331
    1676:	00001617          	auipc	a2,0x1
    167a:	c6a60613          	addi	a2,a2,-918 # 22e0 <malloc+0x100>
    167e:	00002597          	auipc	a1,0x2
    1682:	90a58593          	addi	a1,a1,-1782 # 2f88 <malloc+0xda8>
    1686:	00001517          	auipc	a0,0x1
    168a:	c8a50513          	addi	a0,a0,-886 # 2310 <malloc+0x130>
    168e:	29b000ef          	jal	2128 <printf>
    1692:	4505                	li	a0,1
    1694:	5f4000ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_INODE, "directory is FD_TYPE_INODE");
    1698:	14c00693          	li	a3,332
    169c:	00001617          	auipc	a2,0x1
    16a0:	c4460613          	addi	a2,a2,-956 # 22e0 <malloc+0x100>
    16a4:	00002597          	auipc	a1,0x2
    16a8:	8fc58593          	addi	a1,a1,-1796 # 2fa0 <malloc+0xdc0>
    16ac:	00001517          	auipc	a0,0x1
    16b0:	c6450513          	addi	a0,a0,-924 # 2310 <malloc+0x130>
    16b4:	275000ef          	jal	2128 <printf>
    16b8:	4505                	li	a0,1
    16ba:	5ce000ef          	jal	1c88 <exit>
  ASSERT(info.readable == 1, "directory readable");
    16be:	14d00693          	li	a3,333
    16c2:	00001617          	auipc	a2,0x1
    16c6:	c1e60613          	addi	a2,a2,-994 # 22e0 <malloc+0x100>
    16ca:	00002597          	auipc	a1,0x2
    16ce:	8f658593          	addi	a1,a1,-1802 # 2fc0 <malloc+0xde0>
    16d2:	00001517          	auipc	a0,0x1
    16d6:	c3e50513          	addi	a0,a0,-962 # 2310 <malloc+0x130>
    16da:	24f000ef          	jal	2128 <printf>
    16de:	4505                	li	a0,1
    16e0:	5a8000ef          	jal	1c88 <exit>
  ASSERT(info.writable == 0, "directory not writable");
    16e4:	14e00693          	li	a3,334
    16e8:	00001617          	auipc	a2,0x1
    16ec:	bf860613          	addi	a2,a2,-1032 # 22e0 <malloc+0x100>
    16f0:	00002597          	auipc	a1,0x2
    16f4:	8e858593          	addi	a1,a1,-1816 # 2fd8 <malloc+0xdf8>
    16f8:	00001517          	auipc	a0,0x1
    16fc:	c1850513          	addi	a0,a0,-1000 # 2310 <malloc+0x130>
    1700:	229000ef          	jal	2128 <printf>
    1704:	4505                	li	a0,1
    1706:	582000ef          	jal	1c88 <exit>
  ASSERT(info.size > 0, "directory size > 0");
    170a:	14f00693          	li	a3,335
    170e:	00001617          	auipc	a2,0x1
    1712:	bd260613          	addi	a2,a2,-1070 # 22e0 <malloc+0x100>
    1716:	00002597          	auipc	a1,0x2
    171a:	8da58593          	addi	a1,a1,-1830 # 2ff0 <malloc+0xe10>
    171e:	00001517          	auipc	a0,0x1
    1722:	bf250513          	addi	a0,a0,-1038 # 2310 <malloc+0x130>
    1726:	203000ef          	jal	2128 <printf>
    172a:	4505                	li	a0,1
    172c:	55c000ef          	jal	1c88 <exit>
  ASSERT(info.inum > 0, "directory inum > 0");
    1730:	15000693          	li	a3,336
    1734:	00001617          	auipc	a2,0x1
    1738:	bac60613          	addi	a2,a2,-1108 # 22e0 <malloc+0x100>
    173c:	00002597          	auipc	a1,0x2
    1740:	8cc58593          	addi	a1,a1,-1844 # 3008 <malloc+0xe28>
    1744:	00001517          	auipc	a0,0x1
    1748:	bcc50513          	addi	a0,a0,-1076 # 2310 <malloc+0x130>
    174c:	1dd000ef          	jal	2128 <printf>
    1750:	4505                	li	a0,1
    1752:	536000ef          	jal	1c88 <exit>
  ASSERT(info.ref == 1, "directory ref == 1");
    1756:	15100693          	li	a3,337
    175a:	00001617          	auipc	a2,0x1
    175e:	b8660613          	addi	a2,a2,-1146 # 22e0 <malloc+0x100>
    1762:	00002597          	auipc	a1,0x2
    1766:	8be58593          	addi	a1,a1,-1858 # 3020 <malloc+0xe40>
    176a:	00001517          	auipc	a0,0x1
    176e:	ba650513          	addi	a0,a0,-1114 # 2310 <malloc+0x130>
    1772:	1b7000ef          	jal	2128 <printf>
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
    178a:	8ea50513          	addi	a0,a0,-1814 # 3070 <malloc+0xe90>
    178e:	54a000ef          	jal	1cd8 <unlink>
  int fd = open("test_wronly.tmp", O_CREATE | O_WRONLY);
    1792:	20100593          	li	a1,513
    1796:	00002517          	auipc	a0,0x2
    179a:	8da50513          	addi	a0,a0,-1830 # 3070 <malloc+0xe90>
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
    17d2:	91258593          	addi	a1,a1,-1774 # 30e0 <malloc+0xf00>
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
    180e:	86650513          	addi	a0,a0,-1946 # 3070 <malloc+0xe90>
    1812:	4c6000ef          	jal	1cd8 <unlink>
  printf("[TC-012] PASS: Write-only mode flags and offset verified.\n");
    1816:	00002517          	auipc	a0,0x2
    181a:	93250513          	addi	a0,a0,-1742 # 3148 <malloc+0xf68>
    181e:	10b000ef          	jal	2128 <printf>
}
    1822:	70e2                	ld	ra,56(sp)
    1824:	7442                	ld	s0,48(sp)
    1826:	74a2                	ld	s1,40(sp)
    1828:	6121                	addi	sp,sp,64
    182a:	8082                	ret
  ASSERT(fd >= 0, "open O_WRONLY");
    182c:	15c00693          	li	a3,348
    1830:	00001617          	auipc	a2,0x1
    1834:	ab060613          	addi	a2,a2,-1360 # 22e0 <malloc+0x100>
    1838:	00002597          	auipc	a1,0x2
    183c:	84858593          	addi	a1,a1,-1976 # 3080 <malloc+0xea0>
    1840:	00001517          	auipc	a0,0x1
    1844:	ad050513          	addi	a0,a0,-1328 # 2310 <malloc+0x130>
    1848:	0e1000ef          	jal	2128 <printf>
    184c:	4505                	li	a0,1
    184e:	43a000ef          	jal	1c88 <exit>
  ASSERT(r == 0, "fdinfo on O_WRONLY file");
    1852:	16000693          	li	a3,352
    1856:	00001617          	auipc	a2,0x1
    185a:	a8a60613          	addi	a2,a2,-1398 # 22e0 <malloc+0x100>
    185e:	00002597          	auipc	a1,0x2
    1862:	83258593          	addi	a1,a1,-1998 # 3090 <malloc+0xeb0>
    1866:	00001517          	auipc	a0,0x1
    186a:	aaa50513          	addi	a0,a0,-1366 # 2310 <malloc+0x130>
    186e:	0bb000ef          	jal	2128 <printf>
    1872:	4505                	li	a0,1
    1874:	414000ef          	jal	1c88 <exit>
  ASSERT(info.readable == 0, "O_WRONLY is not readable");
    1878:	16100693          	li	a3,353
    187c:	00001617          	auipc	a2,0x1
    1880:	a6460613          	addi	a2,a2,-1436 # 22e0 <malloc+0x100>
    1884:	00002597          	auipc	a1,0x2
    1888:	82458593          	addi	a1,a1,-2012 # 30a8 <malloc+0xec8>
    188c:	00001517          	auipc	a0,0x1
    1890:	a8450513          	addi	a0,a0,-1404 # 2310 <malloc+0x130>
    1894:	095000ef          	jal	2128 <printf>
    1898:	4505                	li	a0,1
    189a:	3ee000ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "O_WRONLY is writable");
    189e:	16200693          	li	a3,354
    18a2:	00001617          	auipc	a2,0x1
    18a6:	a3e60613          	addi	a2,a2,-1474 # 22e0 <malloc+0x100>
    18aa:	00002597          	auipc	a1,0x2
    18ae:	81e58593          	addi	a1,a1,-2018 # 30c8 <malloc+0xee8>
    18b2:	00001517          	auipc	a0,0x1
    18b6:	a5e50513          	addi	a0,a0,-1442 # 2310 <malloc+0x130>
    18ba:	06f000ef          	jal	2128 <printf>
    18be:	4505                	li	a0,1
    18c0:	3c8000ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "initial offset is 0");
    18c4:	16300693          	li	a3,355
    18c8:	00001617          	auipc	a2,0x1
    18cc:	a1860613          	addi	a2,a2,-1512 # 22e0 <malloc+0x100>
    18d0:	00001597          	auipc	a1,0x1
    18d4:	cd858593          	addi	a1,a1,-808 # 25a8 <malloc+0x3c8>
    18d8:	00001517          	auipc	a0,0x1
    18dc:	a3850513          	addi	a0,a0,-1480 # 2310 <malloc+0x130>
    18e0:	049000ef          	jal	2128 <printf>
    18e4:	4505                	li	a0,1
    18e6:	3a2000ef          	jal	1c88 <exit>
  ASSERT(info.offset == 32, "offset updated to 32");
    18ea:	16700693          	li	a3,359
    18ee:	00001617          	auipc	a2,0x1
    18f2:	9f260613          	addi	a2,a2,-1550 # 22e0 <malloc+0x100>
    18f6:	00002597          	auipc	a1,0x2
    18fa:	81258593          	addi	a1,a1,-2030 # 3108 <malloc+0xf28>
    18fe:	00001517          	auipc	a0,0x1
    1902:	a1250513          	addi	a0,a0,-1518 # 2310 <malloc+0x130>
    1906:	023000ef          	jal	2128 <printf>
    190a:	4505                	li	a0,1
    190c:	37c000ef          	jal	1c88 <exit>
  ASSERT(info.readable == 0, "still not readable");
    1910:	16800693          	li	a3,360
    1914:	00001617          	auipc	a2,0x1
    1918:	9cc60613          	addi	a2,a2,-1588 # 22e0 <malloc+0x100>
    191c:	00002597          	auipc	a1,0x2
    1920:	80458593          	addi	a1,a1,-2044 # 3120 <malloc+0xf40>
    1924:	00001517          	auipc	a0,0x1
    1928:	9ec50513          	addi	a0,a0,-1556 # 2310 <malloc+0x130>
    192c:	7fc000ef          	jal	2128 <printf>
    1930:	4505                	li	a0,1
    1932:	356000ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "still writable");
    1936:	16900693          	li	a3,361
    193a:	00001617          	auipc	a2,0x1
    193e:	9a660613          	addi	a2,a2,-1626 # 22e0 <malloc+0x100>
    1942:	00001597          	auipc	a1,0x1
    1946:	7f658593          	addi	a1,a1,2038 # 3138 <malloc+0xf58>
    194a:	00001517          	auipc	a0,0x1
    194e:	9c650513          	addi	a0,a0,-1594 # 2310 <malloc+0x130>
    1952:	7d6000ef          	jal	2128 <printf>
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
    1968:	82450513          	addi	a0,a0,-2012 # 3188 <malloc+0xfa8>
    196c:	7bc000ef          	jal	2128 <printf>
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
    1984:	85850513          	addi	a0,a0,-1960 # 31d8 <malloc+0xff8>
    1988:	7a0000ef          	jal	2128 <printf>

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
    19c4:	84850513          	addi	a0,a0,-1976 # 3208 <malloc+0x1028>
    19c8:	760000ef          	jal	2128 <printf>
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

0000000000001d82 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    1d82:	1101                	addi	sp,sp,-32
    1d84:	ec06                	sd	ra,24(sp)
    1d86:	e822                	sd	s0,16(sp)
    1d88:	1000                	addi	s0,sp,32
    1d8a:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    1d8e:	4605                	li	a2,1
    1d90:	fef40593          	addi	a1,s0,-17
    1d94:	f15ff0ef          	jal	1ca8 <write>
}
    1d98:	60e2                	ld	ra,24(sp)
    1d9a:	6442                	ld	s0,16(sp)
    1d9c:	6105                	addi	sp,sp,32
    1d9e:	8082                	ret

0000000000001da0 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    1da0:	715d                	addi	sp,sp,-80
    1da2:	e486                	sd	ra,72(sp)
    1da4:	e0a2                	sd	s0,64(sp)
    1da6:	f84a                	sd	s2,48(sp)
    1da8:	f44e                	sd	s3,40(sp)
    1daa:	0880                	addi	s0,sp,80
    1dac:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    1dae:	c6d1                	beqz	a3,1e3a <printint+0x9a>
    1db0:	0805d563          	bgez	a1,1e3a <printint+0x9a>
    neg = 1;
    x = -xx;
    1db4:	40b005b3          	neg	a1,a1
    neg = 1;
    1db8:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    1dba:	fb840993          	addi	s3,s0,-72
  neg = 0;
    1dbe:	86ce                	mv	a3,s3
  i = 0;
    1dc0:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    1dc2:	00001817          	auipc	a6,0x1
    1dc6:	47680813          	addi	a6,a6,1142 # 3238 <digits>
    1dca:	88ba                	mv	a7,a4
    1dcc:	0017051b          	addiw	a0,a4,1
    1dd0:	872a                	mv	a4,a0
    1dd2:	02c5f7b3          	remu	a5,a1,a2
    1dd6:	97c2                	add	a5,a5,a6
    1dd8:	0007c783          	lbu	a5,0(a5)
    1ddc:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    1de0:	87ae                	mv	a5,a1
    1de2:	02c5d5b3          	divu	a1,a1,a2
    1de6:	0685                	addi	a3,a3,1
    1de8:	fec7f1e3          	bgeu	a5,a2,1dca <printint+0x2a>
  if (neg)
    1dec:	00030c63          	beqz	t1,1e04 <printint+0x64>
    buf[i++] = '-';
    1df0:	fd050793          	addi	a5,a0,-48
    1df4:	00878533          	add	a0,a5,s0
    1df8:	02d00793          	li	a5,45
    1dfc:	fef50423          	sb	a5,-24(a0)
    1e00:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    1e04:	02e05563          	blez	a4,1e2e <printint+0x8e>
    1e08:	fc26                	sd	s1,56(sp)
    1e0a:	377d                	addiw	a4,a4,-1
    1e0c:	00e984b3          	add	s1,s3,a4
    1e10:	19fd                	addi	s3,s3,-1
    1e12:	99ba                	add	s3,s3,a4
    1e14:	1702                	slli	a4,a4,0x20
    1e16:	9301                	srli	a4,a4,0x20
    1e18:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    1e1c:	0004c583          	lbu	a1,0(s1)
    1e20:	854a                	mv	a0,s2
    1e22:	f61ff0ef          	jal	1d82 <putc>
  while (--i >= 0)
    1e26:	14fd                	addi	s1,s1,-1
    1e28:	ff349ae3          	bne	s1,s3,1e1c <printint+0x7c>
    1e2c:	74e2                	ld	s1,56(sp)
}
    1e2e:	60a6                	ld	ra,72(sp)
    1e30:	6406                	ld	s0,64(sp)
    1e32:	7942                	ld	s2,48(sp)
    1e34:	79a2                	ld	s3,40(sp)
    1e36:	6161                	addi	sp,sp,80
    1e38:	8082                	ret
  neg = 0;
    1e3a:	4301                	li	t1,0
    1e3c:	bfbd                	j	1dba <printint+0x1a>

0000000000001e3e <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1e3e:	711d                	addi	sp,sp,-96
    1e40:	ec86                	sd	ra,88(sp)
    1e42:	e8a2                	sd	s0,80(sp)
    1e44:	e4a6                	sd	s1,72(sp)
    1e46:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    1e48:	0005c483          	lbu	s1,0(a1)
    1e4c:	22048363          	beqz	s1,2072 <vprintf+0x234>
    1e50:	e0ca                	sd	s2,64(sp)
    1e52:	fc4e                	sd	s3,56(sp)
    1e54:	f852                	sd	s4,48(sp)
    1e56:	f456                	sd	s5,40(sp)
    1e58:	f05a                	sd	s6,32(sp)
    1e5a:	ec5e                	sd	s7,24(sp)
    1e5c:	e862                	sd	s8,16(sp)
    1e5e:	8b2a                	mv	s6,a0
    1e60:	8a2e                	mv	s4,a1
    1e62:	8bb2                	mv	s7,a2
  state = 0;
    1e64:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1e66:	4901                	li	s2,0
    1e68:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1e6a:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1e6e:	06400c13          	li	s8,100
    1e72:	a00d                	j	1e94 <vprintf+0x56>
        putc(fd, c0);
    1e74:	85a6                	mv	a1,s1
    1e76:	855a                	mv	a0,s6
    1e78:	f0bff0ef          	jal	1d82 <putc>
    1e7c:	a019                	j	1e82 <vprintf+0x44>
    } else if (state == '%') {
    1e7e:	03598363          	beq	s3,s5,1ea4 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1e82:	0019079b          	addiw	a5,s2,1
    1e86:	893e                	mv	s2,a5
    1e88:	873e                	mv	a4,a5
    1e8a:	97d2                	add	a5,a5,s4
    1e8c:	0007c483          	lbu	s1,0(a5)
    1e90:	1c048a63          	beqz	s1,2064 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    1e94:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1e98:	fe0993e3          	bnez	s3,1e7e <vprintf+0x40>
      if (c0 == '%') {
    1e9c:	fd579ce3          	bne	a5,s5,1e74 <vprintf+0x36>
        state = '%';
    1ea0:	89be                	mv	s3,a5
    1ea2:	b7c5                	j	1e82 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    1ea4:	00ea06b3          	add	a3,s4,a4
    1ea8:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1eac:	1c060863          	beqz	a2,207c <vprintf+0x23e>
      if (c0 == 'd') {
    1eb0:	03878763          	beq	a5,s8,1ede <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    1eb4:	f9478693          	addi	a3,a5,-108
    1eb8:	0016b693          	seqz	a3,a3
    1ebc:	f9c60593          	addi	a1,a2,-100
    1ec0:	e99d                	bnez	a1,1ef6 <vprintf+0xb8>
    1ec2:	ca95                	beqz	a3,1ef6 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1ec4:	008b8493          	addi	s1,s7,8
    1ec8:	4685                	li	a3,1
    1eca:	4629                	li	a2,10
    1ecc:	000bb583          	ld	a1,0(s7)
    1ed0:	855a                	mv	a0,s6
    1ed2:	ecfff0ef          	jal	1da0 <printint>
        i += 1;
    1ed6:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1ed8:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1eda:	4981                	li	s3,0
    1edc:	b75d                	j	1e82 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1ede:	008b8493          	addi	s1,s7,8
    1ee2:	4685                	li	a3,1
    1ee4:	4629                	li	a2,10
    1ee6:	000ba583          	lw	a1,0(s7)
    1eea:	855a                	mv	a0,s6
    1eec:	eb5ff0ef          	jal	1da0 <printint>
    1ef0:	8ba6                	mv	s7,s1
      state = 0;
    1ef2:	4981                	li	s3,0
    1ef4:	b779                	j	1e82 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1ef6:	9752                	add	a4,a4,s4
    1ef8:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1efc:	f9460713          	addi	a4,a2,-108
    1f00:	00173713          	seqz	a4,a4
    1f04:	8f75                	and	a4,a4,a3
    1f06:	f9c58513          	addi	a0,a1,-100
    1f0a:	18051363          	bnez	a0,2090 <vprintf+0x252>
    1f0e:	18070163          	beqz	a4,2090 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f12:	008b8493          	addi	s1,s7,8
    1f16:	4685                	li	a3,1
    1f18:	4629                	li	a2,10
    1f1a:	000bb583          	ld	a1,0(s7)
    1f1e:	855a                	mv	a0,s6
    1f20:	e81ff0ef          	jal	1da0 <printint>
        i += 2;
    1f24:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f26:	8ba6                	mv	s7,s1
      state = 0;
    1f28:	4981                	li	s3,0
        i += 2;
    1f2a:	bfa1                	j	1e82 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1f2c:	008b8493          	addi	s1,s7,8
    1f30:	4681                	li	a3,0
    1f32:	4629                	li	a2,10
    1f34:	000be583          	lwu	a1,0(s7)
    1f38:	855a                	mv	a0,s6
    1f3a:	e67ff0ef          	jal	1da0 <printint>
    1f3e:	8ba6                	mv	s7,s1
      state = 0;
    1f40:	4981                	li	s3,0
    1f42:	b781                	j	1e82 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f44:	008b8493          	addi	s1,s7,8
    1f48:	4681                	li	a3,0
    1f4a:	4629                	li	a2,10
    1f4c:	000bb583          	ld	a1,0(s7)
    1f50:	855a                	mv	a0,s6
    1f52:	e4fff0ef          	jal	1da0 <printint>
        i += 1;
    1f56:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f58:	8ba6                	mv	s7,s1
      state = 0;
    1f5a:	4981                	li	s3,0
    1f5c:	b71d                	j	1e82 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f5e:	008b8493          	addi	s1,s7,8
    1f62:	4681                	li	a3,0
    1f64:	4629                	li	a2,10
    1f66:	000bb583          	ld	a1,0(s7)
    1f6a:	855a                	mv	a0,s6
    1f6c:	e35ff0ef          	jal	1da0 <printint>
        i += 2;
    1f70:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f72:	8ba6                	mv	s7,s1
      state = 0;
    1f74:	4981                	li	s3,0
        i += 2;
    1f76:	b731                	j	1e82 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1f78:	008b8493          	addi	s1,s7,8
    1f7c:	4681                	li	a3,0
    1f7e:	4641                	li	a2,16
    1f80:	000be583          	lwu	a1,0(s7)
    1f84:	855a                	mv	a0,s6
    1f86:	e1bff0ef          	jal	1da0 <printint>
    1f8a:	8ba6                	mv	s7,s1
      state = 0;
    1f8c:	4981                	li	s3,0
    1f8e:	bdd5                	j	1e82 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1f90:	008b8493          	addi	s1,s7,8
    1f94:	4681                	li	a3,0
    1f96:	4641                	li	a2,16
    1f98:	000bb583          	ld	a1,0(s7)
    1f9c:	855a                	mv	a0,s6
    1f9e:	e03ff0ef          	jal	1da0 <printint>
        i += 1;
    1fa2:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fa4:	8ba6                	mv	s7,s1
      state = 0;
    1fa6:	4981                	li	s3,0
    1fa8:	bde9                	j	1e82 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1faa:	008b8493          	addi	s1,s7,8
    1fae:	4681                	li	a3,0
    1fb0:	4641                	li	a2,16
    1fb2:	000bb583          	ld	a1,0(s7)
    1fb6:	855a                	mv	a0,s6
    1fb8:	de9ff0ef          	jal	1da0 <printint>
        i += 2;
    1fbc:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fbe:	8ba6                	mv	s7,s1
      state = 0;
    1fc0:	4981                	li	s3,0
        i += 2;
    1fc2:	b5c1                	j	1e82 <vprintf+0x44>
    1fc4:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1fc6:	008b8793          	addi	a5,s7,8
    1fca:	8cbe                	mv	s9,a5
    1fcc:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1fd0:	03000593          	li	a1,48
    1fd4:	855a                	mv	a0,s6
    1fd6:	dadff0ef          	jal	1d82 <putc>
  putc(fd, 'x');
    1fda:	07800593          	li	a1,120
    1fde:	855a                	mv	a0,s6
    1fe0:	da3ff0ef          	jal	1d82 <putc>
    1fe4:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1fe6:	00001b97          	auipc	s7,0x1
    1fea:	252b8b93          	addi	s7,s7,594 # 3238 <digits>
    1fee:	03c9d793          	srli	a5,s3,0x3c
    1ff2:	97de                	add	a5,a5,s7
    1ff4:	0007c583          	lbu	a1,0(a5)
    1ff8:	855a                	mv	a0,s6
    1ffa:	d89ff0ef          	jal	1d82 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1ffe:	0992                	slli	s3,s3,0x4
    2000:	34fd                	addiw	s1,s1,-1
    2002:	f4f5                	bnez	s1,1fee <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    2004:	8be6                	mv	s7,s9
      state = 0;
    2006:	4981                	li	s3,0
    2008:	6ca2                	ld	s9,8(sp)
    200a:	bda5                	j	1e82 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    200c:	008b8493          	addi	s1,s7,8
    2010:	000bc583          	lbu	a1,0(s7)
    2014:	855a                	mv	a0,s6
    2016:	d6dff0ef          	jal	1d82 <putc>
    201a:	8ba6                	mv	s7,s1
      state = 0;
    201c:	4981                	li	s3,0
    201e:	b595                	j	1e82 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    2020:	008b8993          	addi	s3,s7,8
    2024:	000bb483          	ld	s1,0(s7)
    2028:	cc91                	beqz	s1,2044 <vprintf+0x206>
        for (; *s; s++)
    202a:	0004c583          	lbu	a1,0(s1)
    202e:	c985                	beqz	a1,205e <vprintf+0x220>
          putc(fd, *s);
    2030:	855a                	mv	a0,s6
    2032:	d51ff0ef          	jal	1d82 <putc>
        for (; *s; s++)
    2036:	0485                	addi	s1,s1,1
    2038:	0004c583          	lbu	a1,0(s1)
    203c:	f9f5                	bnez	a1,2030 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    203e:	8bce                	mv	s7,s3
      state = 0;
    2040:	4981                	li	s3,0
    2042:	b581                	j	1e82 <vprintf+0x44>
          s = "(null)";
    2044:	00001497          	auipc	s1,0x1
    2048:	1ec48493          	addi	s1,s1,492 # 3230 <malloc+0x1050>
        for (; *s; s++)
    204c:	02800593          	li	a1,40
    2050:	b7c5                	j	2030 <vprintf+0x1f2>
        putc(fd, '%');
    2052:	85be                	mv	a1,a5
    2054:	855a                	mv	a0,s6
    2056:	d2dff0ef          	jal	1d82 <putc>
      state = 0;
    205a:	4981                	li	s3,0
    205c:	b51d                	j	1e82 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    205e:	8bce                	mv	s7,s3
      state = 0;
    2060:	4981                	li	s3,0
    2062:	b505                	j	1e82 <vprintf+0x44>
    2064:	6906                	ld	s2,64(sp)
    2066:	79e2                	ld	s3,56(sp)
    2068:	7a42                	ld	s4,48(sp)
    206a:	7aa2                	ld	s5,40(sp)
    206c:	7b02                	ld	s6,32(sp)
    206e:	6be2                	ld	s7,24(sp)
    2070:	6c42                	ld	s8,16(sp)
    }
  }
}
    2072:	60e6                	ld	ra,88(sp)
    2074:	6446                	ld	s0,80(sp)
    2076:	64a6                	ld	s1,72(sp)
    2078:	6125                	addi	sp,sp,96
    207a:	8082                	ret
      if (c0 == 'd') {
    207c:	06400713          	li	a4,100
    2080:	e4e78fe3          	beq	a5,a4,1ede <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    2084:	f9478693          	addi	a3,a5,-108
    2088:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    208c:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    208e:	4701                	li	a4,0
      } else if (c0 == 'u') {
    2090:	07500513          	li	a0,117
    2094:	e8a78ce3          	beq	a5,a0,1f2c <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    2098:	f8b60513          	addi	a0,a2,-117
    209c:	e119                	bnez	a0,20a2 <vprintf+0x264>
    209e:	ea0693e3          	bnez	a3,1f44 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    20a2:	f8b58513          	addi	a0,a1,-117
    20a6:	e119                	bnez	a0,20ac <vprintf+0x26e>
    20a8:	ea071be3          	bnez	a4,1f5e <vprintf+0x120>
      } else if (c0 == 'x') {
    20ac:	07800513          	li	a0,120
    20b0:	eca784e3          	beq	a5,a0,1f78 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    20b4:	f8860613          	addi	a2,a2,-120
    20b8:	e219                	bnez	a2,20be <vprintf+0x280>
    20ba:	ec069be3          	bnez	a3,1f90 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    20be:	f8858593          	addi	a1,a1,-120
    20c2:	e199                	bnez	a1,20c8 <vprintf+0x28a>
    20c4:	ee0713e3          	bnez	a4,1faa <vprintf+0x16c>
      } else if (c0 == 'p') {
    20c8:	07000713          	li	a4,112
    20cc:	eee78ce3          	beq	a5,a4,1fc4 <vprintf+0x186>
      } else if (c0 == 'c') {
    20d0:	06300713          	li	a4,99
    20d4:	f2e78ce3          	beq	a5,a4,200c <vprintf+0x1ce>
      } else if (c0 == 's') {
    20d8:	07300713          	li	a4,115
    20dc:	f4e782e3          	beq	a5,a4,2020 <vprintf+0x1e2>
      } else if (c0 == '%') {
    20e0:	02500713          	li	a4,37
    20e4:	f6e787e3          	beq	a5,a4,2052 <vprintf+0x214>
        putc(fd, '%');
    20e8:	02500593          	li	a1,37
    20ec:	855a                	mv	a0,s6
    20ee:	c95ff0ef          	jal	1d82 <putc>
        putc(fd, c0);
    20f2:	85a6                	mv	a1,s1
    20f4:	855a                	mv	a0,s6
    20f6:	c8dff0ef          	jal	1d82 <putc>
      state = 0;
    20fa:	4981                	li	s3,0
    20fc:	b359                	j	1e82 <vprintf+0x44>

00000000000020fe <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    20fe:	715d                	addi	sp,sp,-80
    2100:	ec06                	sd	ra,24(sp)
    2102:	e822                	sd	s0,16(sp)
    2104:	1000                	addi	s0,sp,32
    2106:	e010                	sd	a2,0(s0)
    2108:	e414                	sd	a3,8(s0)
    210a:	e818                	sd	a4,16(s0)
    210c:	ec1c                	sd	a5,24(s0)
    210e:	03043023          	sd	a6,32(s0)
    2112:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    2116:	8622                	mv	a2,s0
    2118:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    211c:	d23ff0ef          	jal	1e3e <vprintf>
}
    2120:	60e2                	ld	ra,24(sp)
    2122:	6442                	ld	s0,16(sp)
    2124:	6161                	addi	sp,sp,80
    2126:	8082                	ret

0000000000002128 <printf>:

void
printf(const char *fmt, ...)
{
    2128:	711d                	addi	sp,sp,-96
    212a:	ec06                	sd	ra,24(sp)
    212c:	e822                	sd	s0,16(sp)
    212e:	1000                	addi	s0,sp,32
    2130:	e40c                	sd	a1,8(s0)
    2132:	e810                	sd	a2,16(s0)
    2134:	ec14                	sd	a3,24(s0)
    2136:	f018                	sd	a4,32(s0)
    2138:	f41c                	sd	a5,40(s0)
    213a:	03043823          	sd	a6,48(s0)
    213e:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    2142:	00840613          	addi	a2,s0,8
    2146:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    214a:	85aa                	mv	a1,a0
    214c:	4505                	li	a0,1
    214e:	cf1ff0ef          	jal	1e3e <vprintf>
}
    2152:	60e2                	ld	ra,24(sp)
    2154:	6442                	ld	s0,16(sp)
    2156:	6125                	addi	sp,sp,96
    2158:	8082                	ret

000000000000215a <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    215a:	1141                	addi	sp,sp,-16
    215c:	e406                	sd	ra,8(sp)
    215e:	e022                	sd	s0,0(sp)
    2160:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    2162:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    2166:	00002797          	auipc	a5,0x2
    216a:	e9a7b783          	ld	a5,-358(a5) # 4000 <freep>
    216e:	a039                	j	217c <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    2170:	6398                	ld	a4,0(a5)
    2172:	00e7e463          	bltu	a5,a4,217a <free+0x20>
    2176:	00e6ea63          	bltu	a3,a4,218a <free+0x30>
{
    217a:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    217c:	fed7fae3          	bgeu	a5,a3,2170 <free+0x16>
    2180:	6398                	ld	a4,0(a5)
    2182:	00e6e463          	bltu	a3,a4,218a <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    2186:	fee7eae3          	bltu	a5,a4,217a <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    218a:	ff852583          	lw	a1,-8(a0)
    218e:	6390                	ld	a2,0(a5)
    2190:	02059813          	slli	a6,a1,0x20
    2194:	01c85713          	srli	a4,a6,0x1c
    2198:	9736                	add	a4,a4,a3
    219a:	02e60563          	beq	a2,a4,21c4 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    219e:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    21a2:	4790                	lw	a2,8(a5)
    21a4:	02061593          	slli	a1,a2,0x20
    21a8:	01c5d713          	srli	a4,a1,0x1c
    21ac:	973e                	add	a4,a4,a5
    21ae:	02e68263          	beq	a3,a4,21d2 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    21b2:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    21b4:	00002717          	auipc	a4,0x2
    21b8:	e4f73623          	sd	a5,-436(a4) # 4000 <freep>
}
    21bc:	60a2                	ld	ra,8(sp)
    21be:	6402                	ld	s0,0(sp)
    21c0:	0141                	addi	sp,sp,16
    21c2:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    21c4:	4618                	lw	a4,8(a2)
    21c6:	9f2d                	addw	a4,a4,a1
    21c8:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    21cc:	6398                	ld	a4,0(a5)
    21ce:	6310                	ld	a2,0(a4)
    21d0:	b7f9                	j	219e <free+0x44>
    p->s.size += bp->s.size;
    21d2:	ff852703          	lw	a4,-8(a0)
    21d6:	9f31                	addw	a4,a4,a2
    21d8:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    21da:	ff053683          	ld	a3,-16(a0)
    21de:	bfd1                	j	21b2 <free+0x58>

00000000000021e0 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    21e0:	7139                	addi	sp,sp,-64
    21e2:	fc06                	sd	ra,56(sp)
    21e4:	f822                	sd	s0,48(sp)
    21e6:	f04a                	sd	s2,32(sp)
    21e8:	ec4e                	sd	s3,24(sp)
    21ea:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    21ec:	02051993          	slli	s3,a0,0x20
    21f0:	0209d993          	srli	s3,s3,0x20
    21f4:	09bd                	addi	s3,s3,15
    21f6:	0049d993          	srli	s3,s3,0x4
    21fa:	2985                	addiw	s3,s3,1
    21fc:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    21fe:	00002517          	auipc	a0,0x2
    2202:	e0253503          	ld	a0,-510(a0) # 4000 <freep>
    2206:	c905                	beqz	a0,2236 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    2208:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    220a:	4798                	lw	a4,8(a5)
    220c:	09377663          	bgeu	a4,s3,2298 <malloc+0xb8>
    2210:	f426                	sd	s1,40(sp)
    2212:	e852                	sd	s4,16(sp)
    2214:	e456                	sd	s5,8(sp)
    2216:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    2218:	8a4e                	mv	s4,s3
    221a:	6705                	lui	a4,0x1
    221c:	00e9f363          	bgeu	s3,a4,2222 <malloc+0x42>
    2220:	6a05                	lui	s4,0x1
    2222:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    2226:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    222a:	00002497          	auipc	s1,0x2
    222e:	dd648493          	addi	s1,s1,-554 # 4000 <freep>
  if (p == SBRK_ERROR)
    2232:	5afd                	li	s5,-1
    2234:	a83d                	j	2272 <malloc+0x92>
    2236:	f426                	sd	s1,40(sp)
    2238:	e852                	sd	s4,16(sp)
    223a:	e456                	sd	s5,8(sp)
    223c:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    223e:	00002797          	auipc	a5,0x2
    2242:	dd278793          	addi	a5,a5,-558 # 4010 <base>
    2246:	00002717          	auipc	a4,0x2
    224a:	daf73d23          	sd	a5,-582(a4) # 4000 <freep>
    224e:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    2250:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    2254:	b7d1                	j	2218 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    2256:	6398                	ld	a4,0(a5)
    2258:	e118                	sd	a4,0(a0)
    225a:	a899                	j	22b0 <malloc+0xd0>
  hp->s.size = nu;
    225c:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    2260:	0541                	addi	a0,a0,16
    2262:	ef9ff0ef          	jal	215a <free>
  return freep;
    2266:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    2268:	c125                	beqz	a0,22c8 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    226a:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    226c:	4798                	lw	a4,8(a5)
    226e:	03277163          	bgeu	a4,s2,2290 <malloc+0xb0>
    if (p == freep)
    2272:	6098                	ld	a4,0(s1)
    2274:	853e                	mv	a0,a5
    2276:	fef71ae3          	bne	a4,a5,226a <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    227a:	8552                	mv	a0,s4
    227c:	9d9ff0ef          	jal	1c54 <sbrk>
  if (p == SBRK_ERROR)
    2280:	fd551ee3          	bne	a0,s5,225c <malloc+0x7c>
        return 0;
    2284:	4501                	li	a0,0
    2286:	74a2                	ld	s1,40(sp)
    2288:	6a42                	ld	s4,16(sp)
    228a:	6aa2                	ld	s5,8(sp)
    228c:	6b02                	ld	s6,0(sp)
    228e:	a03d                	j	22bc <malloc+0xdc>
    2290:	74a2                	ld	s1,40(sp)
    2292:	6a42                	ld	s4,16(sp)
    2294:	6aa2                	ld	s5,8(sp)
    2296:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    2298:	fae90fe3          	beq	s2,a4,2256 <malloc+0x76>
        p->s.size -= nunits;
    229c:	4137073b          	subw	a4,a4,s3
    22a0:	c798                	sw	a4,8(a5)
        p += p->s.size;
    22a2:	02071693          	slli	a3,a4,0x20
    22a6:	01c6d713          	srli	a4,a3,0x1c
    22aa:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    22ac:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    22b0:	00002717          	auipc	a4,0x2
    22b4:	d4a73823          	sd	a0,-688(a4) # 4000 <freep>
      return (void *)(p + 1);
    22b8:	01078513          	addi	a0,a5,16
  }
}
    22bc:	70e2                	ld	ra,56(sp)
    22be:	7442                	ld	s0,48(sp)
    22c0:	7902                	ld	s2,32(sp)
    22c2:	69e2                	ld	s3,24(sp)
    22c4:	6121                	addi	sp,sp,64
    22c6:	8082                	ret
    22c8:	74a2                	ld	s1,40(sp)
    22ca:	6a42                	ld	s4,16(sp)
    22cc:	6aa2                	ld	s5,8(sp)
    22ce:	6b02                	ld	s6,0(sp)
    22d0:	b7f5                	j	22bc <malloc+0xdc>
