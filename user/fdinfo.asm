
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
      b6:	3f650513          	addi	a0,a0,1014 # 24a8 <malloc+0x2ea>
      ba:	04c020ef          	jal	2106 <printf>
}
      be:	70a2                	ld	ra,40(sp)
      c0:	7402                	ld	s0,32(sp)
      c2:	6145                	addi	sp,sp,48
      c4:	8082                	ret
  ASSERT(r0 == 0, "fdinfo(0) returned 0");
      c6:	46d5                	li	a3,21
      c8:	00002617          	auipc	a2,0x2
      cc:	1e860613          	addi	a2,a2,488 # 22b0 <malloc+0xf2>
      d0:	00002597          	auipc	a1,0x2
      d4:	1f858593          	addi	a1,a1,504 # 22c8 <malloc+0x10a>
      d8:	00002517          	auipc	a0,0x2
      dc:	20850513          	addi	a0,a0,520 # 22e0 <malloc+0x122>
      e0:	026020ef          	jal	2106 <printf>
      e4:	4505                	li	a0,1
      e6:	3a3010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_DEVICE, "stdin is FD_TYPE_DEVICE");
      ea:	46d9                	li	a3,22
      ec:	00002617          	auipc	a2,0x2
      f0:	1c460613          	addi	a2,a2,452 # 22b0 <malloc+0xf2>
      f4:	00002597          	auipc	a1,0x2
      f8:	20c58593          	addi	a1,a1,524 # 2300 <malloc+0x142>
      fc:	00002517          	auipc	a0,0x2
     100:	1e450513          	addi	a0,a0,484 # 22e0 <malloc+0x122>
     104:	002020ef          	jal	2106 <printf>
     108:	4505                	li	a0,1
     10a:	37f010ef          	jal	1c88 <exit>
  ASSERT(info.major == 1, "stdin major is CONSOLE (1)");
     10e:	46dd                	li	a3,23
     110:	00002617          	auipc	a2,0x2
     114:	1a060613          	addi	a2,a2,416 # 22b0 <malloc+0xf2>
     118:	00002597          	auipc	a1,0x2
     11c:	20058593          	addi	a1,a1,512 # 2318 <malloc+0x15a>
     120:	00002517          	auipc	a0,0x2
     124:	1c050513          	addi	a0,a0,448 # 22e0 <malloc+0x122>
     128:	7df010ef          	jal	2106 <printf>
     12c:	4505                	li	a0,1
     12e:	35b010ef          	jal	1c88 <exit>
  ASSERT(info.readable == 1, "stdin is readable");
     132:	46e1                	li	a3,24
     134:	00002617          	auipc	a2,0x2
     138:	17c60613          	addi	a2,a2,380 # 22b0 <malloc+0xf2>
     13c:	00002597          	auipc	a1,0x2
     140:	1fc58593          	addi	a1,a1,508 # 2338 <malloc+0x17a>
     144:	00002517          	auipc	a0,0x2
     148:	19c50513          	addi	a0,a0,412 # 22e0 <malloc+0x122>
     14c:	7bb010ef          	jal	2106 <printf>
     150:	4505                	li	a0,1
     152:	337010ef          	jal	1c88 <exit>
  ASSERT(info.ref >= 1, "stdin refcount >= 1");
     156:	46e5                	li	a3,25
     158:	00002617          	auipc	a2,0x2
     15c:	15860613          	addi	a2,a2,344 # 22b0 <malloc+0xf2>
     160:	00002597          	auipc	a1,0x2
     164:	1f058593          	addi	a1,a1,496 # 2350 <malloc+0x192>
     168:	00002517          	auipc	a0,0x2
     16c:	17850513          	addi	a0,a0,376 # 22e0 <malloc+0x122>
     170:	797010ef          	jal	2106 <printf>
     174:	4505                	li	a0,1
     176:	313010ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "stdin offset == 0");
     17a:	46e9                	li	a3,26
     17c:	00002617          	auipc	a2,0x2
     180:	13460613          	addi	a2,a2,308 # 22b0 <malloc+0xf2>
     184:	00002597          	auipc	a1,0x2
     188:	1e458593          	addi	a1,a1,484 # 2368 <malloc+0x1aa>
     18c:	00002517          	auipc	a0,0x2
     190:	15450513          	addi	a0,a0,340 # 22e0 <malloc+0x122>
     194:	773010ef          	jal	2106 <printf>
     198:	4505                	li	a0,1
     19a:	2ef010ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo(1) returned 0");
     19e:	46f9                	li	a3,30
     1a0:	00002617          	auipc	a2,0x2
     1a4:	11060613          	addi	a2,a2,272 # 22b0 <malloc+0xf2>
     1a8:	00002597          	auipc	a1,0x2
     1ac:	1d858593          	addi	a1,a1,472 # 2380 <malloc+0x1c2>
     1b0:	00002517          	auipc	a0,0x2
     1b4:	13050513          	addi	a0,a0,304 # 22e0 <malloc+0x122>
     1b8:	74f010ef          	jal	2106 <printf>
     1bc:	4505                	li	a0,1
     1be:	2cb010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_DEVICE, "stdout is FD_TYPE_DEVICE");
     1c2:	46fd                	li	a3,31
     1c4:	00002617          	auipc	a2,0x2
     1c8:	0ec60613          	addi	a2,a2,236 # 22b0 <malloc+0xf2>
     1cc:	00002597          	auipc	a1,0x2
     1d0:	1cc58593          	addi	a1,a1,460 # 2398 <malloc+0x1da>
     1d4:	00002517          	auipc	a0,0x2
     1d8:	10c50513          	addi	a0,a0,268 # 22e0 <malloc+0x122>
     1dc:	72b010ef          	jal	2106 <printf>
     1e0:	4505                	li	a0,1
     1e2:	2a7010ef          	jal	1c88 <exit>
  ASSERT(info.major == 1, "stdout major is CONSOLE (1)");
     1e6:	02000693          	li	a3,32
     1ea:	00002617          	auipc	a2,0x2
     1ee:	0c660613          	addi	a2,a2,198 # 22b0 <malloc+0xf2>
     1f2:	00002597          	auipc	a1,0x2
     1f6:	1c658593          	addi	a1,a1,454 # 23b8 <malloc+0x1fa>
     1fa:	00002517          	auipc	a0,0x2
     1fe:	0e650513          	addi	a0,a0,230 # 22e0 <malloc+0x122>
     202:	705010ef          	jal	2106 <printf>
     206:	4505                	li	a0,1
     208:	281010ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "stdout is writable");
     20c:	02100693          	li	a3,33
     210:	00002617          	auipc	a2,0x2
     214:	0a060613          	addi	a2,a2,160 # 22b0 <malloc+0xf2>
     218:	00002597          	auipc	a1,0x2
     21c:	1c058593          	addi	a1,a1,448 # 23d8 <malloc+0x21a>
     220:	00002517          	auipc	a0,0x2
     224:	0c050513          	addi	a0,a0,192 # 22e0 <malloc+0x122>
     228:	6df010ef          	jal	2106 <printf>
     22c:	4505                	li	a0,1
     22e:	25b010ef          	jal	1c88 <exit>
  ASSERT(info.ref >= 1, "stdout refcount >= 1");
     232:	02200693          	li	a3,34
     236:	00002617          	auipc	a2,0x2
     23a:	07a60613          	addi	a2,a2,122 # 22b0 <malloc+0xf2>
     23e:	00002597          	auipc	a1,0x2
     242:	1b258593          	addi	a1,a1,434 # 23f0 <malloc+0x232>
     246:	00002517          	auipc	a0,0x2
     24a:	09a50513          	addi	a0,a0,154 # 22e0 <malloc+0x122>
     24e:	6b9010ef          	jal	2106 <printf>
     252:	4505                	li	a0,1
     254:	235010ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "stdout offset == 0");
     258:	02300693          	li	a3,35
     25c:	00002617          	auipc	a2,0x2
     260:	05460613          	addi	a2,a2,84 # 22b0 <malloc+0xf2>
     264:	00002597          	auipc	a1,0x2
     268:	1a458593          	addi	a1,a1,420 # 2408 <malloc+0x24a>
     26c:	00002517          	auipc	a0,0x2
     270:	07450513          	addi	a0,a0,116 # 22e0 <malloc+0x122>
     274:	693010ef          	jal	2106 <printf>
     278:	4505                	li	a0,1
     27a:	20f010ef          	jal	1c88 <exit>
  ASSERT(r2 == 0, "fdinfo(2) returned 0");
     27e:	02700693          	li	a3,39
     282:	00002617          	auipc	a2,0x2
     286:	02e60613          	addi	a2,a2,46 # 22b0 <malloc+0xf2>
     28a:	00002597          	auipc	a1,0x2
     28e:	19658593          	addi	a1,a1,406 # 2420 <malloc+0x262>
     292:	00002517          	auipc	a0,0x2
     296:	04e50513          	addi	a0,a0,78 # 22e0 <malloc+0x122>
     29a:	66d010ef          	jal	2106 <printf>
     29e:	4505                	li	a0,1
     2a0:	1e9010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_DEVICE, "stderr is FD_TYPE_DEVICE");
     2a4:	02800693          	li	a3,40
     2a8:	00002617          	auipc	a2,0x2
     2ac:	00860613          	addi	a2,a2,8 # 22b0 <malloc+0xf2>
     2b0:	00002597          	auipc	a1,0x2
     2b4:	18858593          	addi	a1,a1,392 # 2438 <malloc+0x27a>
     2b8:	00002517          	auipc	a0,0x2
     2bc:	02850513          	addi	a0,a0,40 # 22e0 <malloc+0x122>
     2c0:	647010ef          	jal	2106 <printf>
     2c4:	4505                	li	a0,1
     2c6:	1c3010ef          	jal	1c88 <exit>
  ASSERT(info.major == 1, "stderr major is CONSOLE (1)");
     2ca:	02900693          	li	a3,41
     2ce:	00002617          	auipc	a2,0x2
     2d2:	fe260613          	addi	a2,a2,-30 # 22b0 <malloc+0xf2>
     2d6:	00002597          	auipc	a1,0x2
     2da:	18258593          	addi	a1,a1,386 # 2458 <malloc+0x29a>
     2de:	00002517          	auipc	a0,0x2
     2e2:	00250513          	addi	a0,a0,2 # 22e0 <malloc+0x122>
     2e6:	621010ef          	jal	2106 <printf>
     2ea:	4505                	li	a0,1
     2ec:	19d010ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "stderr is writable");
     2f0:	02a00693          	li	a3,42
     2f4:	00002617          	auipc	a2,0x2
     2f8:	fbc60613          	addi	a2,a2,-68 # 22b0 <malloc+0xf2>
     2fc:	00002597          	auipc	a1,0x2
     300:	17c58593          	addi	a1,a1,380 # 2478 <malloc+0x2ba>
     304:	00002517          	auipc	a0,0x2
     308:	fdc50513          	addi	a0,a0,-36 # 22e0 <malloc+0x122>
     30c:	5fb010ef          	jal	2106 <printf>
     310:	4505                	li	a0,1
     312:	177010ef          	jal	1c88 <exit>
  ASSERT(info.ref >= 1, "stderr refcount >= 1");
     316:	02b00693          	li	a3,43
     31a:	00002617          	auipc	a2,0x2
     31e:	f9660613          	addi	a2,a2,-106 # 22b0 <malloc+0xf2>
     322:	00002597          	auipc	a1,0x2
     326:	16e58593          	addi	a1,a1,366 # 2490 <malloc+0x2d2>
     32a:	00002517          	auipc	a0,0x2
     32e:	fb650513          	addi	a0,a0,-74 # 22e0 <malloc+0x122>
     332:	5d5010ef          	jal	2106 <printf>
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
     34a:	1a250513          	addi	a0,a0,418 # 24e8 <malloc+0x32a>
     34e:	18b010ef          	jal	1cd8 <unlink>
  int fd = open("test_create.tmp", O_CREATE | O_RDWR);
     352:	20200593          	li	a1,514
     356:	00002517          	auipc	a0,0x2
     35a:	19250513          	addi	a0,a0,402 # 24e8 <malloc+0x32a>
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
     3bc:	13050513          	addi	a0,a0,304 # 24e8 <malloc+0x32a>
     3c0:	119010ef          	jal	1cd8 <unlink>
  printf("[TC-002] PASS: Newly created regular file metadata verified.\n");
     3c4:	00002517          	auipc	a0,0x2
     3c8:	21450513          	addi	a0,a0,532 # 25d8 <malloc+0x41a>
     3cc:	53b010ef          	jal	2106 <printf>
}
     3d0:	70e2                	ld	ra,56(sp)
     3d2:	7442                	ld	s0,48(sp)
     3d4:	74a2                	ld	s1,40(sp)
     3d6:	6121                	addi	sp,sp,64
     3d8:	8082                	ret
  ASSERT(fd >= 0, "open test_create.tmp");
     3da:	03500693          	li	a3,53
     3de:	00002617          	auipc	a2,0x2
     3e2:	ed260613          	addi	a2,a2,-302 # 22b0 <malloc+0xf2>
     3e6:	00002597          	auipc	a1,0x2
     3ea:	11258593          	addi	a1,a1,274 # 24f8 <malloc+0x33a>
     3ee:	00002517          	auipc	a0,0x2
     3f2:	ef250513          	addi	a0,a0,-270 # 22e0 <malloc+0x122>
     3f6:	511010ef          	jal	2106 <printf>
     3fa:	4505                	li	a0,1
     3fc:	08d010ef          	jal	1c88 <exit>
  ASSERT(r == 0, "fdinfo on new regular file");
     400:	03900693          	li	a3,57
     404:	00002617          	auipc	a2,0x2
     408:	eac60613          	addi	a2,a2,-340 # 22b0 <malloc+0xf2>
     40c:	00002597          	auipc	a1,0x2
     410:	10458593          	addi	a1,a1,260 # 2510 <malloc+0x352>
     414:	00002517          	auipc	a0,0x2
     418:	ecc50513          	addi	a0,a0,-308 # 22e0 <malloc+0x122>
     41c:	4eb010ef          	jal	2106 <printf>
     420:	4505                	li	a0,1
     422:	067010ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_INODE, "type is FD_TYPE_INODE");
     426:	03a00693          	li	a3,58
     42a:	00002617          	auipc	a2,0x2
     42e:	e8660613          	addi	a2,a2,-378 # 22b0 <malloc+0xf2>
     432:	00002597          	auipc	a1,0x2
     436:	0fe58593          	addi	a1,a1,254 # 2530 <malloc+0x372>
     43a:	00002517          	auipc	a0,0x2
     43e:	ea650513          	addi	a0,a0,-346 # 22e0 <malloc+0x122>
     442:	4c5010ef          	jal	2106 <printf>
     446:	4505                	li	a0,1
     448:	041010ef          	jal	1c88 <exit>
  ASSERT(info.readable == 1, "new file readable");
     44c:	03b00693          	li	a3,59
     450:	00002617          	auipc	a2,0x2
     454:	e6060613          	addi	a2,a2,-416 # 22b0 <malloc+0xf2>
     458:	00002597          	auipc	a1,0x2
     45c:	0f058593          	addi	a1,a1,240 # 2548 <malloc+0x38a>
     460:	00002517          	auipc	a0,0x2
     464:	e8050513          	addi	a0,a0,-384 # 22e0 <malloc+0x122>
     468:	49f010ef          	jal	2106 <printf>
     46c:	4505                	li	a0,1
     46e:	01b010ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "new file writable");
     472:	03c00693          	li	a3,60
     476:	00002617          	auipc	a2,0x2
     47a:	e3a60613          	addi	a2,a2,-454 # 22b0 <malloc+0xf2>
     47e:	00002597          	auipc	a1,0x2
     482:	0e258593          	addi	a1,a1,226 # 2560 <malloc+0x3a2>
     486:	00002517          	auipc	a0,0x2
     48a:	e5a50513          	addi	a0,a0,-422 # 22e0 <malloc+0x122>
     48e:	479010ef          	jal	2106 <printf>
     492:	4505                	li	a0,1
     494:	7f4010ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "initial offset is 0");
     498:	03d00693          	li	a3,61
     49c:	00002617          	auipc	a2,0x2
     4a0:	e1460613          	addi	a2,a2,-492 # 22b0 <malloc+0xf2>
     4a4:	00002597          	auipc	a1,0x2
     4a8:	0d458593          	addi	a1,a1,212 # 2578 <malloc+0x3ba>
     4ac:	00002517          	auipc	a0,0x2
     4b0:	e3450513          	addi	a0,a0,-460 # 22e0 <malloc+0x122>
     4b4:	453010ef          	jal	2106 <printf>
     4b8:	4505                	li	a0,1
     4ba:	7ce010ef          	jal	1c88 <exit>
  ASSERT(info.size == 0, "initial size is 0");
     4be:	03e00693          	li	a3,62
     4c2:	00002617          	auipc	a2,0x2
     4c6:	dee60613          	addi	a2,a2,-530 # 22b0 <malloc+0xf2>
     4ca:	00002597          	auipc	a1,0x2
     4ce:	0c658593          	addi	a1,a1,198 # 2590 <malloc+0x3d2>
     4d2:	00002517          	auipc	a0,0x2
     4d6:	e0e50513          	addi	a0,a0,-498 # 22e0 <malloc+0x122>
     4da:	42d010ef          	jal	2106 <printf>
     4de:	4505                	li	a0,1
     4e0:	7a8010ef          	jal	1c88 <exit>
  ASSERT(info.ref == 1, "initial refcount is 1");
     4e4:	03f00693          	li	a3,63
     4e8:	00002617          	auipc	a2,0x2
     4ec:	dc860613          	addi	a2,a2,-568 # 22b0 <malloc+0xf2>
     4f0:	00002597          	auipc	a1,0x2
     4f4:	0b858593          	addi	a1,a1,184 # 25a8 <malloc+0x3ea>
     4f8:	00002517          	auipc	a0,0x2
     4fc:	de850513          	addi	a0,a0,-536 # 22e0 <malloc+0x122>
     500:	407010ef          	jal	2106 <printf>
     504:	4505                	li	a0,1
     506:	782010ef          	jal	1c88 <exit>
  ASSERT(info.inum > 0, "valid inode number");
     50a:	04000693          	li	a3,64
     50e:	00002617          	auipc	a2,0x2
     512:	da260613          	addi	a2,a2,-606 # 22b0 <malloc+0xf2>
     516:	00002597          	auipc	a1,0x2
     51a:	0aa58593          	addi	a1,a1,170 # 25c0 <malloc+0x402>
     51e:	00002517          	auipc	a0,0x2
     522:	dc250513          	addi	a0,a0,-574 # 22e0 <malloc+0x122>
     526:	3e1010ef          	jal	2106 <printf>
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
     540:	0dc50513          	addi	a0,a0,220 # 2618 <malloc+0x45a>
     544:	794010ef          	jal	1cd8 <unlink>
  int fd = open("test_write.tmp", O_CREATE | O_RDWR);
     548:	20200593          	li	a1,514
     54c:	00002517          	auipc	a0,0x2
     550:	0cc50513          	addi	a0,a0,204 # 2618 <malloc+0x45a>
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
     602:	01a50513          	addi	a0,a0,26 # 2618 <malloc+0x45a>
     606:	6d2010ef          	jal	1cd8 <unlink>
  printf("[TC-003] PASS: Offset and size advancement on write verified.\n");
     60a:	00002517          	auipc	a0,0x2
     60e:	0ee50513          	addi	a0,a0,238 # 26f8 <malloc+0x53a>
     612:	2f5010ef          	jal	2106 <printf>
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
     62a:	c8a60613          	addi	a2,a2,-886 # 22b0 <malloc+0xf2>
     62e:	00002597          	auipc	a1,0x2
     632:	ffa58593          	addi	a1,a1,-6 # 2628 <malloc+0x46a>
     636:	00002517          	auipc	a0,0x2
     63a:	caa50513          	addi	a0,a0,-854 # 22e0 <malloc+0x122>
     63e:	2c9010ef          	jal	2106 <printf>
     642:	4505                	li	a0,1
     644:	644010ef          	jal	1c88 <exit>
  ASSERT(n1 == 128, "write 128 bytes");
     648:	05200693          	li	a3,82
     64c:	00002617          	auipc	a2,0x2
     650:	c6460613          	addi	a2,a2,-924 # 22b0 <malloc+0xf2>
     654:	00002597          	auipc	a1,0x2
     658:	fec58593          	addi	a1,a1,-20 # 2640 <malloc+0x482>
     65c:	00002517          	auipc	a0,0x2
     660:	c8450513          	addi	a0,a0,-892 # 22e0 <malloc+0x122>
     664:	2a3010ef          	jal	2106 <printf>
     668:	4505                	li	a0,1
     66a:	61e010ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo after 128 byte write");
     66e:	05600693          	li	a3,86
     672:	00002617          	auipc	a2,0x2
     676:	c3e60613          	addi	a2,a2,-962 # 22b0 <malloc+0xf2>
     67a:	00002597          	auipc	a1,0x2
     67e:	fd658593          	addi	a1,a1,-42 # 2650 <malloc+0x492>
     682:	00002517          	auipc	a0,0x2
     686:	c5e50513          	addi	a0,a0,-930 # 22e0 <malloc+0x122>
     68a:	27d010ef          	jal	2106 <printf>
     68e:	4505                	li	a0,1
     690:	5f8010ef          	jal	1c88 <exit>
  ASSERT(info1.offset == 128, "offset is 128");
     694:	05700693          	li	a3,87
     698:	00002617          	auipc	a2,0x2
     69c:	c1860613          	addi	a2,a2,-1000 # 22b0 <malloc+0xf2>
     6a0:	00002597          	auipc	a1,0x2
     6a4:	fd058593          	addi	a1,a1,-48 # 2670 <malloc+0x4b2>
     6a8:	00002517          	auipc	a0,0x2
     6ac:	c3850513          	addi	a0,a0,-968 # 22e0 <malloc+0x122>
     6b0:	257010ef          	jal	2106 <printf>
     6b4:	4505                	li	a0,1
     6b6:	5d2010ef          	jal	1c88 <exit>
  ASSERT(info1.size == 128, "size is 128");
     6ba:	05800693          	li	a3,88
     6be:	00002617          	auipc	a2,0x2
     6c2:	bf260613          	addi	a2,a2,-1038 # 22b0 <malloc+0xf2>
     6c6:	00002597          	auipc	a1,0x2
     6ca:	fba58593          	addi	a1,a1,-70 # 2680 <malloc+0x4c2>
     6ce:	00002517          	auipc	a0,0x2
     6d2:	c1250513          	addi	a0,a0,-1006 # 22e0 <malloc+0x122>
     6d6:	231010ef          	jal	2106 <printf>
     6da:	4505                	li	a0,1
     6dc:	5ac010ef          	jal	1c88 <exit>
  ASSERT(n2 == 64, "write 64 bytes");
     6e0:	05b00693          	li	a3,91
     6e4:	00002617          	auipc	a2,0x2
     6e8:	bcc60613          	addi	a2,a2,-1076 # 22b0 <malloc+0xf2>
     6ec:	00002597          	auipc	a1,0x2
     6f0:	fa458593          	addi	a1,a1,-92 # 2690 <malloc+0x4d2>
     6f4:	00002517          	auipc	a0,0x2
     6f8:	bec50513          	addi	a0,a0,-1044 # 22e0 <malloc+0x122>
     6fc:	20b010ef          	jal	2106 <printf>
     700:	4505                	li	a0,1
     702:	586010ef          	jal	1c88 <exit>
  ASSERT(r2 == 0, "fdinfo after 64 byte write");
     706:	05f00693          	li	a3,95
     70a:	00002617          	auipc	a2,0x2
     70e:	ba660613          	addi	a2,a2,-1114 # 22b0 <malloc+0xf2>
     712:	00002597          	auipc	a1,0x2
     716:	f8e58593          	addi	a1,a1,-114 # 26a0 <malloc+0x4e2>
     71a:	00002517          	auipc	a0,0x2
     71e:	bc650513          	addi	a0,a0,-1082 # 22e0 <malloc+0x122>
     722:	1e5010ef          	jal	2106 <printf>
     726:	4505                	li	a0,1
     728:	560010ef          	jal	1c88 <exit>
  ASSERT(info2.offset == 192, "offset is 192");
     72c:	06000693          	li	a3,96
     730:	00002617          	auipc	a2,0x2
     734:	b8060613          	addi	a2,a2,-1152 # 22b0 <malloc+0xf2>
     738:	00002597          	auipc	a1,0x2
     73c:	f8858593          	addi	a1,a1,-120 # 26c0 <malloc+0x502>
     740:	00002517          	auipc	a0,0x2
     744:	ba050513          	addi	a0,a0,-1120 # 22e0 <malloc+0x122>
     748:	1bf010ef          	jal	2106 <printf>
     74c:	4505                	li	a0,1
     74e:	53a010ef          	jal	1c88 <exit>
  ASSERT(info2.size == 192, "size is 192");
     752:	06100693          	li	a3,97
     756:	00002617          	auipc	a2,0x2
     75a:	b5a60613          	addi	a2,a2,-1190 # 22b0 <malloc+0xf2>
     75e:	00002597          	auipc	a1,0x2
     762:	f7258593          	addi	a1,a1,-142 # 26d0 <malloc+0x512>
     766:	00002517          	auipc	a0,0x2
     76a:	b7a50513          	addi	a0,a0,-1158 # 22e0 <malloc+0x122>
     76e:	199010ef          	jal	2106 <printf>
     772:	4505                	li	a0,1
     774:	514010ef          	jal	1c88 <exit>
  ASSERT(info2.readable == 1 && info2.writable == 1, "readable and writable");
     778:	06200693          	li	a3,98
     77c:	00002617          	auipc	a2,0x2
     780:	b3460613          	addi	a2,a2,-1228 # 22b0 <malloc+0xf2>
     784:	00002597          	auipc	a1,0x2
     788:	f5c58593          	addi	a1,a1,-164 # 26e0 <malloc+0x522>
     78c:	00002517          	auipc	a0,0x2
     790:	b5450513          	addi	a0,a0,-1196 # 22e0 <malloc+0x122>
     794:	173010ef          	jal	2106 <printf>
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
     7ae:	f8e50513          	addi	a0,a0,-114 # 2738 <malloc+0x57a>
     7b2:	526010ef          	jal	1cd8 <unlink>
  int fd_wr = open("test_read.tmp", O_CREATE | O_RDWR);
     7b6:	20200593          	li	a1,514
     7ba:	00002517          	auipc	a0,0x2
     7be:	f7e50513          	addi	a0,a0,-130 # 2738 <malloc+0x57a>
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
     7fe:	f3e50513          	addi	a0,a0,-194 # 2738 <malloc+0x57a>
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
     8c0:	e7c50513          	addi	a0,a0,-388 # 2738 <malloc+0x57a>
     8c4:	414010ef          	jal	1cd8 <unlink>
  printf("[TC-004] PASS: Read-only flags and offset advancement verified.\n");
     8c8:	00002517          	auipc	a0,0x2
     8cc:	fb850513          	addi	a0,a0,-72 # 2880 <malloc+0x6c2>
     8d0:	037010ef          	jal	2106 <printf>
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
     8ea:	9ca60613          	addi	a2,a2,-1590 # 22b0 <malloc+0xf2>
     8ee:	00002597          	auipc	a1,0x2
     8f2:	e5a58593          	addi	a1,a1,-422 # 2748 <malloc+0x58a>
     8f6:	00002517          	auipc	a0,0x2
     8fa:	9ea50513          	addi	a0,a0,-1558 # 22e0 <malloc+0x122>
     8fe:	009010ef          	jal	2106 <printf>
     902:	4505                	li	a0,1
     904:	384010ef          	jal	1c88 <exit>
  ASSERT(nw == 200, "wrote 200 bytes");
     908:	07300693          	li	a3,115
     90c:	00002617          	auipc	a2,0x2
     910:	9a460613          	addi	a2,a2,-1628 # 22b0 <malloc+0xf2>
     914:	00002597          	auipc	a1,0x2
     918:	e4c58593          	addi	a1,a1,-436 # 2760 <malloc+0x5a2>
     91c:	00002517          	auipc	a0,0x2
     920:	9c450513          	addi	a0,a0,-1596 # 22e0 <malloc+0x122>
     924:	7e2010ef          	jal	2106 <printf>
     928:	4505                	li	a0,1
     92a:	35e010ef          	jal	1c88 <exit>
  ASSERT(fd_rd >= 0, "open test_read.tmp O_RDONLY");
     92e:	07700693          	li	a3,119
     932:	00002617          	auipc	a2,0x2
     936:	97e60613          	addi	a2,a2,-1666 # 22b0 <malloc+0xf2>
     93a:	00002597          	auipc	a1,0x2
     93e:	e3658593          	addi	a1,a1,-458 # 2770 <malloc+0x5b2>
     942:	00002517          	auipc	a0,0x2
     946:	99e50513          	addi	a0,a0,-1634 # 22e0 <malloc+0x122>
     94a:	7bc010ef          	jal	2106 <printf>
     94e:	4505                	li	a0,1
     950:	338010ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo on O_RDONLY file");
     954:	07b00693          	li	a3,123
     958:	00002617          	auipc	a2,0x2
     95c:	95860613          	addi	a2,a2,-1704 # 22b0 <malloc+0xf2>
     960:	00002597          	auipc	a1,0x2
     964:	e3058593          	addi	a1,a1,-464 # 2790 <malloc+0x5d2>
     968:	00002517          	auipc	a0,0x2
     96c:	97850513          	addi	a0,a0,-1672 # 22e0 <malloc+0x122>
     970:	796010ef          	jal	2106 <printf>
     974:	4505                	li	a0,1
     976:	312010ef          	jal	1c88 <exit>
  ASSERT(info1.readable == 1, "readable is 1");
     97a:	07c00693          	li	a3,124
     97e:	00002617          	auipc	a2,0x2
     982:	93260613          	addi	a2,a2,-1742 # 22b0 <malloc+0xf2>
     986:	00002597          	auipc	a1,0x2
     98a:	e2258593          	addi	a1,a1,-478 # 27a8 <malloc+0x5ea>
     98e:	00002517          	auipc	a0,0x2
     992:	95250513          	addi	a0,a0,-1710 # 22e0 <malloc+0x122>
     996:	770010ef          	jal	2106 <printf>
     99a:	4505                	li	a0,1
     99c:	2ec010ef          	jal	1c88 <exit>
  ASSERT(info1.writable == 0, "writable is 0");
     9a0:	07d00693          	li	a3,125
     9a4:	00002617          	auipc	a2,0x2
     9a8:	90c60613          	addi	a2,a2,-1780 # 22b0 <malloc+0xf2>
     9ac:	00002597          	auipc	a1,0x2
     9b0:	e0c58593          	addi	a1,a1,-500 # 27b8 <malloc+0x5fa>
     9b4:	00002517          	auipc	a0,0x2
     9b8:	92c50513          	addi	a0,a0,-1748 # 22e0 <malloc+0x122>
     9bc:	74a010ef          	jal	2106 <printf>
     9c0:	4505                	li	a0,1
     9c2:	2c6010ef          	jal	1c88 <exit>
  ASSERT(info1.offset == 0, "initial offset is 0");
     9c6:	07e00693          	li	a3,126
     9ca:	00002617          	auipc	a2,0x2
     9ce:	8e660613          	addi	a2,a2,-1818 # 22b0 <malloc+0xf2>
     9d2:	00002597          	auipc	a1,0x2
     9d6:	ba658593          	addi	a1,a1,-1114 # 2578 <malloc+0x3ba>
     9da:	00002517          	auipc	a0,0x2
     9de:	90650513          	addi	a0,a0,-1786 # 22e0 <malloc+0x122>
     9e2:	724010ef          	jal	2106 <printf>
     9e6:	4505                	li	a0,1
     9e8:	2a0010ef          	jal	1c88 <exit>
  ASSERT(info1.size == 200, "size is 200");
     9ec:	07f00693          	li	a3,127
     9f0:	00002617          	auipc	a2,0x2
     9f4:	8c060613          	addi	a2,a2,-1856 # 22b0 <malloc+0xf2>
     9f8:	00002597          	auipc	a1,0x2
     9fc:	dd058593          	addi	a1,a1,-560 # 27c8 <malloc+0x60a>
     a00:	00002517          	auipc	a0,0x2
     a04:	8e050513          	addi	a0,a0,-1824 # 22e0 <malloc+0x122>
     a08:	6fe010ef          	jal	2106 <printf>
     a0c:	4505                	li	a0,1
     a0e:	27a010ef          	jal	1c88 <exit>
  ASSERT(n1 == 50, "read 50 bytes");
     a12:	08300693          	li	a3,131
     a16:	00002617          	auipc	a2,0x2
     a1a:	89a60613          	addi	a2,a2,-1894 # 22b0 <malloc+0xf2>
     a1e:	00002597          	auipc	a1,0x2
     a22:	dba58593          	addi	a1,a1,-582 # 27d8 <malloc+0x61a>
     a26:	00002517          	auipc	a0,0x2
     a2a:	8ba50513          	addi	a0,a0,-1862 # 22e0 <malloc+0x122>
     a2e:	6d8010ef          	jal	2106 <printf>
     a32:	4505                	li	a0,1
     a34:	254010ef          	jal	1c88 <exit>
  ASSERT(r2 == 0, "fdinfo after reading 50 bytes");
     a38:	08700693          	li	a3,135
     a3c:	00002617          	auipc	a2,0x2
     a40:	87460613          	addi	a2,a2,-1932 # 22b0 <malloc+0xf2>
     a44:	00002597          	auipc	a1,0x2
     a48:	da458593          	addi	a1,a1,-604 # 27e8 <malloc+0x62a>
     a4c:	00002517          	auipc	a0,0x2
     a50:	89450513          	addi	a0,a0,-1900 # 22e0 <malloc+0x122>
     a54:	6b2010ef          	jal	2106 <printf>
     a58:	4505                	li	a0,1
     a5a:	22e010ef          	jal	1c88 <exit>
  ASSERT(info2.offset == 50, "offset advanced to 50");
     a5e:	08800693          	li	a3,136
     a62:	00002617          	auipc	a2,0x2
     a66:	84e60613          	addi	a2,a2,-1970 # 22b0 <malloc+0xf2>
     a6a:	00002597          	auipc	a1,0x2
     a6e:	d9e58593          	addi	a1,a1,-610 # 2808 <malloc+0x64a>
     a72:	00002517          	auipc	a0,0x2
     a76:	86e50513          	addi	a0,a0,-1938 # 22e0 <malloc+0x122>
     a7a:	68c010ef          	jal	2106 <printf>
     a7e:	4505                	li	a0,1
     a80:	208010ef          	jal	1c88 <exit>
  ASSERT(info2.size == 200, "size remains 200");
     a84:	08900693          	li	a3,137
     a88:	00002617          	auipc	a2,0x2
     a8c:	82860613          	addi	a2,a2,-2008 # 22b0 <malloc+0xf2>
     a90:	00002597          	auipc	a1,0x2
     a94:	d9058593          	addi	a1,a1,-624 # 2820 <malloc+0x662>
     a98:	00002517          	auipc	a0,0x2
     a9c:	84850513          	addi	a0,a0,-1976 # 22e0 <malloc+0x122>
     aa0:	666010ef          	jal	2106 <printf>
     aa4:	4505                	li	a0,1
     aa6:	1e2010ef          	jal	1c88 <exit>
  ASSERT(n2 == 75, "read 75 bytes");
     aaa:	08c00693          	li	a3,140
     aae:	00002617          	auipc	a2,0x2
     ab2:	80260613          	addi	a2,a2,-2046 # 22b0 <malloc+0xf2>
     ab6:	00002597          	auipc	a1,0x2
     aba:	d8258593          	addi	a1,a1,-638 # 2838 <malloc+0x67a>
     abe:	00002517          	auipc	a0,0x2
     ac2:	82250513          	addi	a0,a0,-2014 # 22e0 <malloc+0x122>
     ac6:	640010ef          	jal	2106 <printf>
     aca:	4505                	li	a0,1
     acc:	1bc010ef          	jal	1c88 <exit>
  ASSERT(r3 == 0, "fdinfo after reading 75 bytes");
     ad0:	09000693          	li	a3,144
     ad4:	00001617          	auipc	a2,0x1
     ad8:	7dc60613          	addi	a2,a2,2012 # 22b0 <malloc+0xf2>
     adc:	00002597          	auipc	a1,0x2
     ae0:	d6c58593          	addi	a1,a1,-660 # 2848 <malloc+0x68a>
     ae4:	00001517          	auipc	a0,0x1
     ae8:	7fc50513          	addi	a0,a0,2044 # 22e0 <malloc+0x122>
     aec:	61a010ef          	jal	2106 <printf>
     af0:	4505                	li	a0,1
     af2:	196010ef          	jal	1c88 <exit>
  ASSERT(info3.offset == 125, "offset advanced to 125");
     af6:	09100693          	li	a3,145
     afa:	00001617          	auipc	a2,0x1
     afe:	7b660613          	addi	a2,a2,1974 # 22b0 <malloc+0xf2>
     b02:	00002597          	auipc	a1,0x2
     b06:	d6658593          	addi	a1,a1,-666 # 2868 <malloc+0x6aa>
     b0a:	00001517          	auipc	a0,0x1
     b0e:	7d650513          	addi	a0,a0,2006 # 22e0 <malloc+0x122>
     b12:	5f4010ef          	jal	2106 <printf>
     b16:	4505                	li	a0,1
     b18:	170010ef          	jal	1c88 <exit>
  ASSERT(info3.size == 200, "size remains 200");
     b1c:	09200693          	li	a3,146
     b20:	00001617          	auipc	a2,0x1
     b24:	79060613          	addi	a2,a2,1936 # 22b0 <malloc+0xf2>
     b28:	00002597          	auipc	a1,0x2
     b2c:	cf858593          	addi	a1,a1,-776 # 2820 <malloc+0x662>
     b30:	00001517          	auipc	a0,0x1
     b34:	7b050513          	addi	a0,a0,1968 # 22e0 <malloc+0x122>
     b38:	5ce010ef          	jal	2106 <printf>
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
     be6:	e4658593          	addi	a1,a1,-442 # 2a28 <malloc+0x86a>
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
     c20:	e4c50513          	addi	a0,a0,-436 # 2a68 <malloc+0x8aa>
     c24:	4e2010ef          	jal	2106 <printf>
}
     c28:	60e6                	ld	ra,88(sp)
     c2a:	6446                	ld	s0,80(sp)
     c2c:	6125                	addi	sp,sp,96
     c2e:	8082                	ret
  ASSERT(r == 0, "pipe creation");
     c30:	09e00693          	li	a3,158
     c34:	00001617          	auipc	a2,0x1
     c38:	67c60613          	addi	a2,a2,1660 # 22b0 <malloc+0xf2>
     c3c:	00002597          	auipc	a1,0x2
     c40:	c8c58593          	addi	a1,a1,-884 # 28c8 <malloc+0x70a>
     c44:	00001517          	auipc	a0,0x1
     c48:	69c50513          	addi	a0,a0,1692 # 22e0 <malloc+0x122>
     c4c:	4ba010ef          	jal	2106 <printf>
     c50:	4505                	li	a0,1
     c52:	036010ef          	jal	1c88 <exit>
  ASSERT(r0 == 0, "fdinfo(pfd[0])");
     c56:	0a400693          	li	a3,164
     c5a:	00001617          	auipc	a2,0x1
     c5e:	65660613          	addi	a2,a2,1622 # 22b0 <malloc+0xf2>
     c62:	00002597          	auipc	a1,0x2
     c66:	c7658593          	addi	a1,a1,-906 # 28d8 <malloc+0x71a>
     c6a:	00001517          	auipc	a0,0x1
     c6e:	67650513          	addi	a0,a0,1654 # 22e0 <malloc+0x122>
     c72:	494010ef          	jal	2106 <printf>
     c76:	4505                	li	a0,1
     c78:	010010ef          	jal	1c88 <exit>
  ASSERT(rinfo.type == FD_TYPE_PIPE, "pfd[0] is FD_TYPE_PIPE");
     c7c:	0a500693          	li	a3,165
     c80:	00001617          	auipc	a2,0x1
     c84:	63060613          	addi	a2,a2,1584 # 22b0 <malloc+0xf2>
     c88:	00002597          	auipc	a1,0x2
     c8c:	c6058593          	addi	a1,a1,-928 # 28e8 <malloc+0x72a>
     c90:	00001517          	auipc	a0,0x1
     c94:	65050513          	addi	a0,a0,1616 # 22e0 <malloc+0x122>
     c98:	46e010ef          	jal	2106 <printf>
     c9c:	4505                	li	a0,1
     c9e:	7eb000ef          	jal	1c88 <exit>
  ASSERT(rinfo.readable == 1, "pipe read-end readable");
     ca2:	0a600693          	li	a3,166
     ca6:	00001617          	auipc	a2,0x1
     caa:	60a60613          	addi	a2,a2,1546 # 22b0 <malloc+0xf2>
     cae:	00002597          	auipc	a1,0x2
     cb2:	c5258593          	addi	a1,a1,-942 # 2900 <malloc+0x742>
     cb6:	00001517          	auipc	a0,0x1
     cba:	62a50513          	addi	a0,a0,1578 # 22e0 <malloc+0x122>
     cbe:	448010ef          	jal	2106 <printf>
     cc2:	4505                	li	a0,1
     cc4:	7c5000ef          	jal	1c88 <exit>
  ASSERT(rinfo.writable == 0, "pipe read-end not writable");
     cc8:	0a700693          	li	a3,167
     ccc:	00001617          	auipc	a2,0x1
     cd0:	5e460613          	addi	a2,a2,1508 # 22b0 <malloc+0xf2>
     cd4:	00002597          	auipc	a1,0x2
     cd8:	c4458593          	addi	a1,a1,-956 # 2918 <malloc+0x75a>
     cdc:	00001517          	auipc	a0,0x1
     ce0:	60450513          	addi	a0,a0,1540 # 22e0 <malloc+0x122>
     ce4:	422010ef          	jal	2106 <printf>
     ce8:	4505                	li	a0,1
     cea:	79f000ef          	jal	1c88 <exit>
  ASSERT(rinfo.offset == 0, "pipe read-end offset 0");
     cee:	0a800693          	li	a3,168
     cf2:	00001617          	auipc	a2,0x1
     cf6:	5be60613          	addi	a2,a2,1470 # 22b0 <malloc+0xf2>
     cfa:	00002597          	auipc	a1,0x2
     cfe:	c3e58593          	addi	a1,a1,-962 # 2938 <malloc+0x77a>
     d02:	00001517          	auipc	a0,0x1
     d06:	5de50513          	addi	a0,a0,1502 # 22e0 <malloc+0x122>
     d0a:	3fc010ef          	jal	2106 <printf>
     d0e:	4505                	li	a0,1
     d10:	779000ef          	jal	1c88 <exit>
  ASSERT(rinfo.size == 0, "pipe read-end size 0");
     d14:	0a900693          	li	a3,169
     d18:	00001617          	auipc	a2,0x1
     d1c:	59860613          	addi	a2,a2,1432 # 22b0 <malloc+0xf2>
     d20:	00002597          	auipc	a1,0x2
     d24:	c3058593          	addi	a1,a1,-976 # 2950 <malloc+0x792>
     d28:	00001517          	auipc	a0,0x1
     d2c:	5b850513          	addi	a0,a0,1464 # 22e0 <malloc+0x122>
     d30:	3d6010ef          	jal	2106 <printf>
     d34:	4505                	li	a0,1
     d36:	753000ef          	jal	1c88 <exit>
  ASSERT(rinfo.ref == 1, "pipe read-end ref 1");
     d3a:	0aa00693          	li	a3,170
     d3e:	00001617          	auipc	a2,0x1
     d42:	57260613          	addi	a2,a2,1394 # 22b0 <malloc+0xf2>
     d46:	00002597          	auipc	a1,0x2
     d4a:	c2258593          	addi	a1,a1,-990 # 2968 <malloc+0x7aa>
     d4e:	00001517          	auipc	a0,0x1
     d52:	59250513          	addi	a0,a0,1426 # 22e0 <malloc+0x122>
     d56:	3b0010ef          	jal	2106 <printf>
     d5a:	4505                	li	a0,1
     d5c:	72d000ef          	jal	1c88 <exit>
  ASSERT(r1 == 0, "fdinfo(pfd[1])");
     d60:	0ae00693          	li	a3,174
     d64:	00001617          	auipc	a2,0x1
     d68:	54c60613          	addi	a2,a2,1356 # 22b0 <malloc+0xf2>
     d6c:	00002597          	auipc	a1,0x2
     d70:	c1458593          	addi	a1,a1,-1004 # 2980 <malloc+0x7c2>
     d74:	00001517          	auipc	a0,0x1
     d78:	56c50513          	addi	a0,a0,1388 # 22e0 <malloc+0x122>
     d7c:	38a010ef          	jal	2106 <printf>
     d80:	4505                	li	a0,1
     d82:	707000ef          	jal	1c88 <exit>
  ASSERT(winfo.type == FD_TYPE_PIPE, "pfd[1] is FD_TYPE_PIPE");
     d86:	0af00693          	li	a3,175
     d8a:	00001617          	auipc	a2,0x1
     d8e:	52660613          	addi	a2,a2,1318 # 22b0 <malloc+0xf2>
     d92:	00002597          	auipc	a1,0x2
     d96:	bfe58593          	addi	a1,a1,-1026 # 2990 <malloc+0x7d2>
     d9a:	00001517          	auipc	a0,0x1
     d9e:	54650513          	addi	a0,a0,1350 # 22e0 <malloc+0x122>
     da2:	364010ef          	jal	2106 <printf>
     da6:	4505                	li	a0,1
     da8:	6e1000ef          	jal	1c88 <exit>
  ASSERT(winfo.readable == 0, "pipe write-end not readable");
     dac:	0b000693          	li	a3,176
     db0:	00001617          	auipc	a2,0x1
     db4:	50060613          	addi	a2,a2,1280 # 22b0 <malloc+0xf2>
     db8:	00002597          	auipc	a1,0x2
     dbc:	bf058593          	addi	a1,a1,-1040 # 29a8 <malloc+0x7ea>
     dc0:	00001517          	auipc	a0,0x1
     dc4:	52050513          	addi	a0,a0,1312 # 22e0 <malloc+0x122>
     dc8:	33e010ef          	jal	2106 <printf>
     dcc:	4505                	li	a0,1
     dce:	6bb000ef          	jal	1c88 <exit>
  ASSERT(winfo.writable == 1, "pipe write-end writable");
     dd2:	0b100693          	li	a3,177
     dd6:	00001617          	auipc	a2,0x1
     dda:	4da60613          	addi	a2,a2,1242 # 22b0 <malloc+0xf2>
     dde:	00002597          	auipc	a1,0x2
     de2:	bea58593          	addi	a1,a1,-1046 # 29c8 <malloc+0x80a>
     de6:	00001517          	auipc	a0,0x1
     dea:	4fa50513          	addi	a0,a0,1274 # 22e0 <malloc+0x122>
     dee:	318010ef          	jal	2106 <printf>
     df2:	4505                	li	a0,1
     df4:	695000ef          	jal	1c88 <exit>
  ASSERT(winfo.offset == 0, "pipe write-end offset 0");
     df8:	0b200693          	li	a3,178
     dfc:	00001617          	auipc	a2,0x1
     e00:	4b460613          	addi	a2,a2,1204 # 22b0 <malloc+0xf2>
     e04:	00002597          	auipc	a1,0x2
     e08:	bdc58593          	addi	a1,a1,-1060 # 29e0 <malloc+0x822>
     e0c:	00001517          	auipc	a0,0x1
     e10:	4d450513          	addi	a0,a0,1236 # 22e0 <malloc+0x122>
     e14:	2f2010ef          	jal	2106 <printf>
     e18:	4505                	li	a0,1
     e1a:	66f000ef          	jal	1c88 <exit>
  ASSERT(winfo.size == 0, "pipe write-end size 0");
     e1e:	0b300693          	li	a3,179
     e22:	00001617          	auipc	a2,0x1
     e26:	48e60613          	addi	a2,a2,1166 # 22b0 <malloc+0xf2>
     e2a:	00002597          	auipc	a1,0x2
     e2e:	bce58593          	addi	a1,a1,-1074 # 29f8 <malloc+0x83a>
     e32:	00001517          	auipc	a0,0x1
     e36:	4ae50513          	addi	a0,a0,1198 # 22e0 <malloc+0x122>
     e3a:	2cc010ef          	jal	2106 <printf>
     e3e:	4505                	li	a0,1
     e40:	649000ef          	jal	1c88 <exit>
  ASSERT(winfo.ref == 1, "pipe write-end ref 1");
     e44:	0b400693          	li	a3,180
     e48:	00001617          	auipc	a2,0x1
     e4c:	46860613          	addi	a2,a2,1128 # 22b0 <malloc+0xf2>
     e50:	00002597          	auipc	a1,0x2
     e54:	bc058593          	addi	a1,a1,-1088 # 2a10 <malloc+0x852>
     e58:	00001517          	auipc	a0,0x1
     e5c:	48850513          	addi	a0,a0,1160 # 22e0 <malloc+0x122>
     e60:	2a6010ef          	jal	2106 <printf>
     e64:	4505                	li	a0,1
     e66:	623000ef          	jal	1c88 <exit>
  ASSERT(nw == 5, "write to pipe");
     e6a:	0b800693          	li	a3,184
     e6e:	00001617          	auipc	a2,0x1
     e72:	44260613          	addi	a2,a2,1090 # 22b0 <malloc+0xf2>
     e76:	00002597          	auipc	a1,0x2
     e7a:	bba58593          	addi	a1,a1,-1094 # 2a30 <malloc+0x872>
     e7e:	00001517          	auipc	a0,0x1
     e82:	46250513          	addi	a0,a0,1122 # 22e0 <malloc+0x122>
     e86:	280010ef          	jal	2106 <printf>
     e8a:	4505                	li	a0,1
     e8c:	5fd000ef          	jal	1c88 <exit>
  ASSERT(winfo.offset == 0, "pipe offset remains 0 after write");
     e90:	0ba00693          	li	a3,186
     e94:	00001617          	auipc	a2,0x1
     e98:	41c60613          	addi	a2,a2,1052 # 22b0 <malloc+0xf2>
     e9c:	00002597          	auipc	a1,0x2
     ea0:	ba458593          	addi	a1,a1,-1116 # 2a40 <malloc+0x882>
     ea4:	00001517          	auipc	a0,0x1
     ea8:	43c50513          	addi	a0,a0,1084 # 22e0 <malloc+0x122>
     eac:	25a010ef          	jal	2106 <printf>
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
     ec6:	bee50513          	addi	a0,a0,-1042 # 2ab0 <malloc+0x8f2>
     eca:	60f000ef          	jal	1cd8 <unlink>
  int fd1 = open("test_dup.tmp", O_CREATE | O_RDWR);
     ece:	20200593          	li	a1,514
     ed2:	00002517          	auipc	a0,0x2
     ed6:	bde50513          	addi	a0,a0,-1058 # 2ab0 <malloc+0x8f2>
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
     f44:	c0058593          	addi	a1,a1,-1024 # 2b40 <malloc+0x982>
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
     f86:	b2e50513          	addi	a0,a0,-1234 # 2ab0 <malloc+0x8f2>
     f8a:	54f000ef          	jal	1cd8 <unlink>
  printf("[TC-006] PASS: Reference count tracking via dup verified.\n");
     f8e:	00002517          	auipc	a0,0x2
     f92:	c1250513          	addi	a0,a0,-1006 # 2ba0 <malloc+0x9e2>
     f96:	170010ef          	jal	2106 <printf>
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
     fae:	30660613          	addi	a2,a2,774 # 22b0 <malloc+0xf2>
     fb2:	00002597          	auipc	a1,0x2
     fb6:	b0e58593          	addi	a1,a1,-1266 # 2ac0 <malloc+0x902>
     fba:	00001517          	auipc	a0,0x1
     fbe:	32650513          	addi	a0,a0,806 # 22e0 <malloc+0x122>
     fc2:	144010ef          	jal	2106 <printf>
     fc6:	4505                	li	a0,1
     fc8:	4c1000ef          	jal	1c88 <exit>
  ASSERT(info1.ref == 1, "initial ref is 1");
     fcc:	0ca00693          	li	a3,202
     fd0:	00001617          	auipc	a2,0x1
     fd4:	2e060613          	addi	a2,a2,736 # 22b0 <malloc+0xf2>
     fd8:	00002597          	auipc	a1,0x2
     fdc:	b0058593          	addi	a1,a1,-1280 # 2ad8 <malloc+0x91a>
     fe0:	00001517          	auipc	a0,0x1
     fe4:	30050513          	addi	a0,a0,768 # 22e0 <malloc+0x122>
     fe8:	11e010ef          	jal	2106 <printf>
     fec:	4505                	li	a0,1
     fee:	49b000ef          	jal	1c88 <exit>
  ASSERT(fd2 >= 0 && fd2 != fd1, "dup successful");
     ff2:	0cd00693          	li	a3,205
     ff6:	00001617          	auipc	a2,0x1
     ffa:	2ba60613          	addi	a2,a2,698 # 22b0 <malloc+0xf2>
     ffe:	00002597          	auipc	a1,0x2
    1002:	af258593          	addi	a1,a1,-1294 # 2af0 <malloc+0x932>
    1006:	00001517          	auipc	a0,0x1
    100a:	2da50513          	addi	a0,a0,730 # 22e0 <malloc+0x122>
    100e:	0f8010ef          	jal	2106 <printf>
    1012:	4505                	li	a0,1
    1014:	475000ef          	jal	1c88 <exit>
  ASSERT(dinfo1.ref == 2, "fd1 ref is 2 after dup");
    1018:	0d200693          	li	a3,210
    101c:	00001617          	auipc	a2,0x1
    1020:	29460613          	addi	a2,a2,660 # 22b0 <malloc+0xf2>
    1024:	00002597          	auipc	a1,0x2
    1028:	adc58593          	addi	a1,a1,-1316 # 2b00 <malloc+0x942>
    102c:	00001517          	auipc	a0,0x1
    1030:	2b450513          	addi	a0,a0,692 # 22e0 <malloc+0x122>
    1034:	0d2010ef          	jal	2106 <printf>
    1038:	4505                	li	a0,1
    103a:	44f000ef          	jal	1c88 <exit>
  ASSERT(dinfo2.ref == 2, "fd2 ref is 2 after dup");
    103e:	0d300693          	li	a3,211
    1042:	00001617          	auipc	a2,0x1
    1046:	26e60613          	addi	a2,a2,622 # 22b0 <malloc+0xf2>
    104a:	00002597          	auipc	a1,0x2
    104e:	ace58593          	addi	a1,a1,-1330 # 2b18 <malloc+0x95a>
    1052:	00001517          	auipc	a0,0x1
    1056:	28e50513          	addi	a0,a0,654 # 22e0 <malloc+0x122>
    105a:	0ac010ef          	jal	2106 <printf>
    105e:	4505                	li	a0,1
    1060:	429000ef          	jal	1c88 <exit>
  ASSERT(dinfo1.offset == dinfo2.offset, "shared offset");
    1064:	0d400693          	li	a3,212
    1068:	00001617          	auipc	a2,0x1
    106c:	24860613          	addi	a2,a2,584 # 22b0 <malloc+0xf2>
    1070:	00002597          	auipc	a1,0x2
    1074:	ac058593          	addi	a1,a1,-1344 # 2b30 <malloc+0x972>
    1078:	00001517          	auipc	a0,0x1
    107c:	26850513          	addi	a0,a0,616 # 22e0 <malloc+0x122>
    1080:	086010ef          	jal	2106 <printf>
    1084:	4505                	li	a0,1
    1086:	403000ef          	jal	1c88 <exit>
  ASSERT(dinfo2.offset == 9, "fd2 reflects offset from fd1 write");
    108a:	0d800693          	li	a3,216
    108e:	00001617          	auipc	a2,0x1
    1092:	22260613          	addi	a2,a2,546 # 22b0 <malloc+0xf2>
    1096:	00002597          	auipc	a1,0x2
    109a:	aba58593          	addi	a1,a1,-1350 # 2b50 <malloc+0x992>
    109e:	00001517          	auipc	a0,0x1
    10a2:	24250513          	addi	a0,a0,578 # 22e0 <malloc+0x122>
    10a6:	060010ef          	jal	2106 <printf>
    10aa:	4505                	li	a0,1
    10ac:	3dd000ef          	jal	1c88 <exit>
  ASSERT(dinfo2.ref == 1, "fd2 ref dropped to 1 after fd1 close");
    10b0:	0dc00693          	li	a3,220
    10b4:	00001617          	auipc	a2,0x1
    10b8:	1fc60613          	addi	a2,a2,508 # 22b0 <malloc+0xf2>
    10bc:	00002597          	auipc	a1,0x2
    10c0:	abc58593          	addi	a1,a1,-1348 # 2b78 <malloc+0x9ba>
    10c4:	00001517          	auipc	a0,0x1
    10c8:	21c50513          	addi	a0,a0,540 # 22e0 <malloc+0x122>
    10cc:	03a010ef          	jal	2106 <printf>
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
    10e4:	b0050513          	addi	a0,a0,-1280 # 2be0 <malloc+0xa22>
    10e8:	3f1000ef          	jal	1cd8 <unlink>
  int fd = open("test_fork.tmp", O_CREATE | O_RDWR);
    10ec:	20200593          	li	a1,514
    10f0:	00002517          	auipc	a0,0x2
    10f4:	af050513          	addi	a0,a0,-1296 # 2be0 <malloc+0xa22>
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
    113a:	17a60613          	addi	a2,a2,378 # 22b0 <malloc+0xf2>
    113e:	00002597          	auipc	a1,0x2
    1142:	af258593          	addi	a1,a1,-1294 # 2c30 <malloc+0xa72>
    1146:	00001517          	auipc	a0,0x1
    114a:	19a50513          	addi	a0,a0,410 # 22e0 <malloc+0x122>
    114e:	7b9000ef          	jal	2106 <printf>
    1152:	4505                	li	a0,1
    1154:	335000ef          	jal	1c88 <exit>
  ASSERT(fd >= 0, "open test_fork.tmp");
    1158:	0e800693          	li	a3,232
    115c:	00001617          	auipc	a2,0x1
    1160:	15460613          	addi	a2,a2,340 # 22b0 <malloc+0xf2>
    1164:	00002597          	auipc	a1,0x2
    1168:	a8c58593          	addi	a1,a1,-1396 # 2bf0 <malloc+0xa32>
    116c:	00001517          	auipc	a0,0x1
    1170:	17450513          	addi	a0,a0,372 # 22e0 <malloc+0x122>
    1174:	793000ef          	jal	2106 <printf>
    1178:	4505                	li	a0,1
    117a:	30f000ef          	jal	1c88 <exit>
  ASSERT(pinfo.ref == 1, "parent initial ref is 1");
    117e:	0ec00693          	li	a3,236
    1182:	00001617          	auipc	a2,0x1
    1186:	12e60613          	addi	a2,a2,302 # 22b0 <malloc+0xf2>
    118a:	00002597          	auipc	a1,0x2
    118e:	a7e58593          	addi	a1,a1,-1410 # 2c08 <malloc+0xa4a>
    1192:	00001517          	auipc	a0,0x1
    1196:	14e50513          	addi	a0,a0,334 # 22e0 <malloc+0x122>
    119a:	76d000ef          	jal	2106 <printf>
    119e:	4505                	li	a0,1
    11a0:	2e9000ef          	jal	1c88 <exit>
  ASSERT(pid >= 0, "fork child");
    11a4:	0ef00693          	li	a3,239
    11a8:	00001617          	auipc	a2,0x1
    11ac:	10860613          	addi	a2,a2,264 # 22b0 <malloc+0xf2>
    11b0:	00002597          	auipc	a1,0x2
    11b4:	a7058593          	addi	a1,a1,-1424 # 2c20 <malloc+0xa62>
    11b8:	00001517          	auipc	a0,0x1
    11bc:	12850513          	addi	a0,a0,296 # 22e0 <malloc+0x122>
    11c0:	747000ef          	jal	2106 <printf>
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
    1206:	9de50513          	addi	a0,a0,-1570 # 2be0 <malloc+0xa22>
    120a:	2cf000ef          	jal	1cd8 <unlink>
  printf("[TC-007] PASS: Reference count tracking across fork verified.\n");
    120e:	00002517          	auipc	a0,0x2
    1212:	a7a50513          	addi	a0,a0,-1414 # 2c88 <malloc+0xaca>
    1216:	6f1000ef          	jal	2106 <printf>
}
    121a:	70a6                	ld	ra,104(sp)
    121c:	7406                	ld	s0,96(sp)
    121e:	64e6                	ld	s1,88(sp)
    1220:	6165                	addi	sp,sp,112
    1222:	8082                	ret
  ASSERT(status == 0, "child exited cleanly");
    1224:	0fb00693          	li	a3,251
    1228:	00001617          	auipc	a2,0x1
    122c:	08860613          	addi	a2,a2,136 # 22b0 <malloc+0xf2>
    1230:	00002597          	auipc	a1,0x2
    1234:	a1858593          	addi	a1,a1,-1512 # 2c48 <malloc+0xa8a>
    1238:	00001517          	auipc	a0,0x1
    123c:	0a850513          	addi	a0,a0,168 # 22e0 <malloc+0x122>
    1240:	6c7000ef          	jal	2106 <printf>
    1244:	4505                	li	a0,1
    1246:	243000ef          	jal	1c88 <exit>
  ASSERT(pinfo.ref == 1, "parent sees ref == 1 after child exit");
    124a:	0fe00693          	li	a3,254
    124e:	00001617          	auipc	a2,0x1
    1252:	06260613          	addi	a2,a2,98 # 22b0 <malloc+0xf2>
    1256:	00002597          	auipc	a1,0x2
    125a:	a0a58593          	addi	a1,a1,-1526 # 2c60 <malloc+0xaa2>
    125e:	00001517          	auipc	a0,0x1
    1262:	08250513          	addi	a0,a0,130 # 22e0 <malloc+0x122>
    1266:	6a1000ef          	jal	2106 <printf>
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
    12d4:	70f50513          	addi	a0,a0,1807 # 270f <malloc+0x551>
    12d8:	281000ef          	jal	1d58 <fdinfo>
    12dc:	57fd                	li	a5,-1
    12de:	0af51963          	bne	a0,a5,1390 <test_invalid_descriptors+0x120>

  printf("[TC-008] PASS: Negative and out-of-range descriptor rejection verified.\n");
    12e2:	00002517          	auipc	a0,0x2
    12e6:	a6650513          	addi	a0,a0,-1434 # 2d48 <malloc+0xb8a>
    12ea:	61d000ef          	jal	2106 <printf>
}
    12ee:	70e2                	ld	ra,56(sp)
    12f0:	7442                	ld	s0,48(sp)
    12f2:	74a2                	ld	s1,40(sp)
    12f4:	6121                	addi	sp,sp,64
    12f6:	8082                	ret
  ASSERT(fdinfo(-1, &info) == -1, "fdinfo(-1) returns -1");
    12f8:	10b00693          	li	a3,267
    12fc:	00001617          	auipc	a2,0x1
    1300:	fb460613          	addi	a2,a2,-76 # 22b0 <malloc+0xf2>
    1304:	00002597          	auipc	a1,0x2
    1308:	9c458593          	addi	a1,a1,-1596 # 2cc8 <malloc+0xb0a>
    130c:	00001517          	auipc	a0,0x1
    1310:	fd450513          	addi	a0,a0,-44 # 22e0 <malloc+0x122>
    1314:	5f3000ef          	jal	2106 <printf>
    1318:	4505                	li	a0,1
    131a:	16f000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(-100, &info) == -1, "fdinfo(-100) returns -1");
    131e:	10c00693          	li	a3,268
    1322:	00001617          	auipc	a2,0x1
    1326:	f8e60613          	addi	a2,a2,-114 # 22b0 <malloc+0xf2>
    132a:	00002597          	auipc	a1,0x2
    132e:	9b658593          	addi	a1,a1,-1610 # 2ce0 <malloc+0xb22>
    1332:	00001517          	auipc	a0,0x1
    1336:	fae50513          	addi	a0,a0,-82 # 22e0 <malloc+0x122>
    133a:	5cd000ef          	jal	2106 <printf>
    133e:	4505                	li	a0,1
    1340:	149000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(16, &info) == -1, "fdinfo(NOFILE) returns -1");
    1344:	10d00693          	li	a3,269
    1348:	00001617          	auipc	a2,0x1
    134c:	f6860613          	addi	a2,a2,-152 # 22b0 <malloc+0xf2>
    1350:	00002597          	auipc	a1,0x2
    1354:	9a858593          	addi	a1,a1,-1624 # 2cf8 <malloc+0xb3a>
    1358:	00001517          	auipc	a0,0x1
    135c:	f8850513          	addi	a0,a0,-120 # 22e0 <malloc+0x122>
    1360:	5a7000ef          	jal	2106 <printf>
    1364:	4505                	li	a0,1
    1366:	123000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(100, &info) == -1, "fdinfo(100) returns -1");
    136a:	10e00693          	li	a3,270
    136e:	00001617          	auipc	a2,0x1
    1372:	f4260613          	addi	a2,a2,-190 # 22b0 <malloc+0xf2>
    1376:	00002597          	auipc	a1,0x2
    137a:	9a258593          	addi	a1,a1,-1630 # 2d18 <malloc+0xb5a>
    137e:	00001517          	auipc	a0,0x1
    1382:	f6250513          	addi	a0,a0,-158 # 22e0 <malloc+0x122>
    1386:	581000ef          	jal	2106 <printf>
    138a:	4505                	li	a0,1
    138c:	0fd000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(9999, &info) == -1, "fdinfo(9999) returns -1");
    1390:	10f00693          	li	a3,271
    1394:	00001617          	auipc	a2,0x1
    1398:	f1c60613          	addi	a2,a2,-228 # 22b0 <malloc+0xf2>
    139c:	00002597          	auipc	a1,0x2
    13a0:	99458593          	addi	a1,a1,-1644 # 2d30 <malloc+0xb72>
    13a4:	00001517          	auipc	a0,0x1
    13a8:	f3c50513          	addi	a0,a0,-196 # 22e0 <malloc+0x122>
    13ac:	55b000ef          	jal	2106 <printf>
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
    13ea:	eca60613          	addi	a2,a2,-310 # 22b0 <malloc+0xf2>
    13ee:	00002597          	auipc	a1,0x2
    13f2:	9aa58593          	addi	a1,a1,-1622 # 2d98 <malloc+0xbda>
    13f6:	00001517          	auipc	a0,0x1
    13fa:	eea50513          	addi	a0,a0,-278 # 22e0 <malloc+0x122>
    13fe:	509000ef          	jal	2106 <printf>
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
    1420:	9bc50513          	addi	a0,a0,-1604 # 2dd8 <malloc+0xc1a>
    1424:	0b5000ef          	jal	1cd8 <unlink>
  int fd = open("test_closed.tmp", O_CREATE | O_RDWR);
    1428:	20200593          	li	a1,514
    142c:	00002517          	auipc	a0,0x2
    1430:	9ac50513          	addi	a0,a0,-1620 # 2dd8 <malloc+0xc1a>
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
    1462:	97a50513          	addi	a0,a0,-1670 # 2dd8 <malloc+0xc1a>
    1466:	073000ef          	jal	1cd8 <unlink>
  printf("[TC-009] PASS: Unallocated and closed descriptor rejection verified.\n");
    146a:	00002517          	auipc	a0,0x2
    146e:	9de50513          	addi	a0,a0,-1570 # 2e48 <malloc+0xc8a>
    1472:	495000ef          	jal	2106 <printf>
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
    148e:	e2660613          	addi	a2,a2,-474 # 22b0 <malloc+0xf2>
    1492:	00002597          	auipc	a1,0x2
    1496:	92658593          	addi	a1,a1,-1754 # 2db8 <malloc+0xbfa>
    149a:	00001517          	auipc	a0,0x1
    149e:	e4650513          	addi	a0,a0,-442 # 22e0 <malloc+0x122>
    14a2:	465000ef          	jal	2106 <printf>
    14a6:	4505                	li	a0,1
    14a8:	7e0000ef          	jal	1c88 <exit>
  ASSERT(fd >= 0, "open test_closed.tmp");
    14ac:	12600693          	li	a3,294
    14b0:	00001617          	auipc	a2,0x1
    14b4:	e0060613          	addi	a2,a2,-512 # 22b0 <malloc+0xf2>
    14b8:	00002597          	auipc	a1,0x2
    14bc:	93058593          	addi	a1,a1,-1744 # 2de8 <malloc+0xc2a>
    14c0:	00001517          	auipc	a0,0x1
    14c4:	e2050513          	addi	a0,a0,-480 # 22e0 <malloc+0x122>
    14c8:	43f000ef          	jal	2106 <printf>
    14cc:	4505                	li	a0,1
    14ce:	7ba000ef          	jal	1c88 <exit>
  ASSERT(r_open == 0, "fdinfo on open file returns 0");
    14d2:	12900693          	li	a3,297
    14d6:	00001617          	auipc	a2,0x1
    14da:	dda60613          	addi	a2,a2,-550 # 22b0 <malloc+0xf2>
    14de:	00002597          	auipc	a1,0x2
    14e2:	92258593          	addi	a1,a1,-1758 # 2e00 <malloc+0xc42>
    14e6:	00001517          	auipc	a0,0x1
    14ea:	dfa50513          	addi	a0,a0,-518 # 22e0 <malloc+0x122>
    14ee:	419000ef          	jal	2106 <printf>
    14f2:	4505                	li	a0,1
    14f4:	794000ef          	jal	1c88 <exit>
  ASSERT(r_closed == -1, "fdinfo on closed file returns -1");
    14f8:	12d00693          	li	a3,301
    14fc:	00001617          	auipc	a2,0x1
    1500:	db460613          	addi	a2,a2,-588 # 22b0 <malloc+0xf2>
    1504:	00002597          	auipc	a1,0x2
    1508:	91c58593          	addi	a1,a1,-1764 # 2e20 <malloc+0xc62>
    150c:	00001517          	auipc	a0,0x1
    1510:	dd450513          	addi	a0,a0,-556 # 22e0 <malloc+0x122>
    1514:	3f3000ef          	jal	2106 <printf>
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
    1552:	9aa50513          	addi	a0,a0,-1622 # 2ef8 <malloc+0xd3a>
    1556:	3b1000ef          	jal	2106 <printf>
}
    155a:	70a2                	ld	ra,40(sp)
    155c:	7402                	ld	s0,32(sp)
    155e:	6145                	addi	sp,sp,48
    1560:	8082                	ret
  ASSERT(fdinfo(0, (struct fd_info *)0) == -1, "fdinfo with NULL pointer returns -1");
    1562:	13700693          	li	a3,311
    1566:	00001617          	auipc	a2,0x1
    156a:	d4a60613          	addi	a2,a2,-694 # 22b0 <malloc+0xf2>
    156e:	00002597          	auipc	a1,0x2
    1572:	92258593          	addi	a1,a1,-1758 # 2e90 <malloc+0xcd2>
    1576:	00001517          	auipc	a0,0x1
    157a:	d6a50513          	addi	a0,a0,-662 # 22e0 <malloc+0x122>
    157e:	389000ef          	jal	2106 <printf>
    1582:	4505                	li	a0,1
    1584:	704000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(0, (struct fd_info *)0xFFFFFFFFFFFF0000) == -1, "fdinfo with high address returns -1");
    1588:	13a00693          	li	a3,314
    158c:	00001617          	auipc	a2,0x1
    1590:	d2460613          	addi	a2,a2,-732 # 22b0 <malloc+0xf2>
    1594:	00002597          	auipc	a1,0x2
    1598:	92458593          	addi	a1,a1,-1756 # 2eb8 <malloc+0xcfa>
    159c:	00001517          	auipc	a0,0x1
    15a0:	d4450513          	addi	a0,a0,-700 # 22e0 <malloc+0x122>
    15a4:	363000ef          	jal	2106 <printf>
    15a8:	4505                	li	a0,1
    15aa:	6de000ef          	jal	1c88 <exit>
  ASSERT(fdinfo(0, &info) == 0, "valid pointer works");
    15ae:	13e00693          	li	a3,318
    15b2:	00001617          	auipc	a2,0x1
    15b6:	cfe60613          	addi	a2,a2,-770 # 22b0 <malloc+0xf2>
    15ba:	00002597          	auipc	a1,0x2
    15be:	92658593          	addi	a1,a1,-1754 # 2ee0 <malloc+0xd22>
    15c2:	00001517          	auipc	a0,0x1
    15c6:	d1e50513          	addi	a0,a0,-738 # 22e0 <malloc+0x122>
    15ca:	33d000ef          	jal	2106 <printf>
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
    15e4:	95850513          	addi	a0,a0,-1704 # 2f38 <malloc+0xd7a>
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
    163a:	9d250513          	addi	a0,a0,-1582 # 3008 <malloc+0xe4a>
    163e:	2c9000ef          	jal	2106 <printf>
}
    1642:	70e2                	ld	ra,56(sp)
    1644:	7442                	ld	s0,48(sp)
    1646:	74a2                	ld	s1,40(sp)
    1648:	6121                	addi	sp,sp,64
    164a:	8082                	ret
  ASSERT(fd >= 0, "open current directory");
    164c:	14700693          	li	a3,327
    1650:	00001617          	auipc	a2,0x1
    1654:	c6060613          	addi	a2,a2,-928 # 22b0 <malloc+0xf2>
    1658:	00002597          	auipc	a1,0x2
    165c:	8e858593          	addi	a1,a1,-1816 # 2f40 <malloc+0xd82>
    1660:	00001517          	auipc	a0,0x1
    1664:	c8050513          	addi	a0,a0,-896 # 22e0 <malloc+0x122>
    1668:	29f000ef          	jal	2106 <printf>
    166c:	4505                	li	a0,1
    166e:	61a000ef          	jal	1c88 <exit>
  ASSERT(r == 0, "fdinfo on directory");
    1672:	14b00693          	li	a3,331
    1676:	00001617          	auipc	a2,0x1
    167a:	c3a60613          	addi	a2,a2,-966 # 22b0 <malloc+0xf2>
    167e:	00002597          	auipc	a1,0x2
    1682:	8da58593          	addi	a1,a1,-1830 # 2f58 <malloc+0xd9a>
    1686:	00001517          	auipc	a0,0x1
    168a:	c5a50513          	addi	a0,a0,-934 # 22e0 <malloc+0x122>
    168e:	279000ef          	jal	2106 <printf>
    1692:	4505                	li	a0,1
    1694:	5f4000ef          	jal	1c88 <exit>
  ASSERT(info.type == FD_TYPE_INODE, "directory is FD_TYPE_INODE");
    1698:	14c00693          	li	a3,332
    169c:	00001617          	auipc	a2,0x1
    16a0:	c1460613          	addi	a2,a2,-1004 # 22b0 <malloc+0xf2>
    16a4:	00002597          	auipc	a1,0x2
    16a8:	8cc58593          	addi	a1,a1,-1844 # 2f70 <malloc+0xdb2>
    16ac:	00001517          	auipc	a0,0x1
    16b0:	c3450513          	addi	a0,a0,-972 # 22e0 <malloc+0x122>
    16b4:	253000ef          	jal	2106 <printf>
    16b8:	4505                	li	a0,1
    16ba:	5ce000ef          	jal	1c88 <exit>
  ASSERT(info.readable == 1, "directory readable");
    16be:	14d00693          	li	a3,333
    16c2:	00001617          	auipc	a2,0x1
    16c6:	bee60613          	addi	a2,a2,-1042 # 22b0 <malloc+0xf2>
    16ca:	00002597          	auipc	a1,0x2
    16ce:	8c658593          	addi	a1,a1,-1850 # 2f90 <malloc+0xdd2>
    16d2:	00001517          	auipc	a0,0x1
    16d6:	c0e50513          	addi	a0,a0,-1010 # 22e0 <malloc+0x122>
    16da:	22d000ef          	jal	2106 <printf>
    16de:	4505                	li	a0,1
    16e0:	5a8000ef          	jal	1c88 <exit>
  ASSERT(info.writable == 0, "directory not writable");
    16e4:	14e00693          	li	a3,334
    16e8:	00001617          	auipc	a2,0x1
    16ec:	bc860613          	addi	a2,a2,-1080 # 22b0 <malloc+0xf2>
    16f0:	00002597          	auipc	a1,0x2
    16f4:	8b858593          	addi	a1,a1,-1864 # 2fa8 <malloc+0xdea>
    16f8:	00001517          	auipc	a0,0x1
    16fc:	be850513          	addi	a0,a0,-1048 # 22e0 <malloc+0x122>
    1700:	207000ef          	jal	2106 <printf>
    1704:	4505                	li	a0,1
    1706:	582000ef          	jal	1c88 <exit>
  ASSERT(info.size > 0, "directory size > 0");
    170a:	14f00693          	li	a3,335
    170e:	00001617          	auipc	a2,0x1
    1712:	ba260613          	addi	a2,a2,-1118 # 22b0 <malloc+0xf2>
    1716:	00002597          	auipc	a1,0x2
    171a:	8aa58593          	addi	a1,a1,-1878 # 2fc0 <malloc+0xe02>
    171e:	00001517          	auipc	a0,0x1
    1722:	bc250513          	addi	a0,a0,-1086 # 22e0 <malloc+0x122>
    1726:	1e1000ef          	jal	2106 <printf>
    172a:	4505                	li	a0,1
    172c:	55c000ef          	jal	1c88 <exit>
  ASSERT(info.inum > 0, "directory inum > 0");
    1730:	15000693          	li	a3,336
    1734:	00001617          	auipc	a2,0x1
    1738:	b7c60613          	addi	a2,a2,-1156 # 22b0 <malloc+0xf2>
    173c:	00002597          	auipc	a1,0x2
    1740:	89c58593          	addi	a1,a1,-1892 # 2fd8 <malloc+0xe1a>
    1744:	00001517          	auipc	a0,0x1
    1748:	b9c50513          	addi	a0,a0,-1124 # 22e0 <malloc+0x122>
    174c:	1bb000ef          	jal	2106 <printf>
    1750:	4505                	li	a0,1
    1752:	536000ef          	jal	1c88 <exit>
  ASSERT(info.ref == 1, "directory ref == 1");
    1756:	15100693          	li	a3,337
    175a:	00001617          	auipc	a2,0x1
    175e:	b5660613          	addi	a2,a2,-1194 # 22b0 <malloc+0xf2>
    1762:	00002597          	auipc	a1,0x2
    1766:	88e58593          	addi	a1,a1,-1906 # 2ff0 <malloc+0xe32>
    176a:	00001517          	auipc	a0,0x1
    176e:	b7650513          	addi	a0,a0,-1162 # 22e0 <malloc+0x122>
    1772:	195000ef          	jal	2106 <printf>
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
    178a:	8ba50513          	addi	a0,a0,-1862 # 3040 <malloc+0xe82>
    178e:	54a000ef          	jal	1cd8 <unlink>
  int fd = open("test_wronly.tmp", O_CREATE | O_WRONLY);
    1792:	20100593          	li	a1,513
    1796:	00002517          	auipc	a0,0x2
    179a:	8aa50513          	addi	a0,a0,-1878 # 3040 <malloc+0xe82>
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
    17d2:	8e258593          	addi	a1,a1,-1822 # 30b0 <malloc+0xef2>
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
    180e:	83650513          	addi	a0,a0,-1994 # 3040 <malloc+0xe82>
    1812:	4c6000ef          	jal	1cd8 <unlink>
  printf("[TC-012] PASS: Write-only mode flags and offset verified.\n");
    1816:	00002517          	auipc	a0,0x2
    181a:	90250513          	addi	a0,a0,-1790 # 3118 <malloc+0xf5a>
    181e:	0e9000ef          	jal	2106 <printf>
}
    1822:	70e2                	ld	ra,56(sp)
    1824:	7442                	ld	s0,48(sp)
    1826:	74a2                	ld	s1,40(sp)
    1828:	6121                	addi	sp,sp,64
    182a:	8082                	ret
  ASSERT(fd >= 0, "open O_WRONLY");
    182c:	15c00693          	li	a3,348
    1830:	00001617          	auipc	a2,0x1
    1834:	a8060613          	addi	a2,a2,-1408 # 22b0 <malloc+0xf2>
    1838:	00002597          	auipc	a1,0x2
    183c:	81858593          	addi	a1,a1,-2024 # 3050 <malloc+0xe92>
    1840:	00001517          	auipc	a0,0x1
    1844:	aa050513          	addi	a0,a0,-1376 # 22e0 <malloc+0x122>
    1848:	0bf000ef          	jal	2106 <printf>
    184c:	4505                	li	a0,1
    184e:	43a000ef          	jal	1c88 <exit>
  ASSERT(r == 0, "fdinfo on O_WRONLY file");
    1852:	16000693          	li	a3,352
    1856:	00001617          	auipc	a2,0x1
    185a:	a5a60613          	addi	a2,a2,-1446 # 22b0 <malloc+0xf2>
    185e:	00002597          	auipc	a1,0x2
    1862:	80258593          	addi	a1,a1,-2046 # 3060 <malloc+0xea2>
    1866:	00001517          	auipc	a0,0x1
    186a:	a7a50513          	addi	a0,a0,-1414 # 22e0 <malloc+0x122>
    186e:	099000ef          	jal	2106 <printf>
    1872:	4505                	li	a0,1
    1874:	414000ef          	jal	1c88 <exit>
  ASSERT(info.readable == 0, "O_WRONLY is not readable");
    1878:	16100693          	li	a3,353
    187c:	00001617          	auipc	a2,0x1
    1880:	a3460613          	addi	a2,a2,-1484 # 22b0 <malloc+0xf2>
    1884:	00001597          	auipc	a1,0x1
    1888:	7f458593          	addi	a1,a1,2036 # 3078 <malloc+0xeba>
    188c:	00001517          	auipc	a0,0x1
    1890:	a5450513          	addi	a0,a0,-1452 # 22e0 <malloc+0x122>
    1894:	073000ef          	jal	2106 <printf>
    1898:	4505                	li	a0,1
    189a:	3ee000ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "O_WRONLY is writable");
    189e:	16200693          	li	a3,354
    18a2:	00001617          	auipc	a2,0x1
    18a6:	a0e60613          	addi	a2,a2,-1522 # 22b0 <malloc+0xf2>
    18aa:	00001597          	auipc	a1,0x1
    18ae:	7ee58593          	addi	a1,a1,2030 # 3098 <malloc+0xeda>
    18b2:	00001517          	auipc	a0,0x1
    18b6:	a2e50513          	addi	a0,a0,-1490 # 22e0 <malloc+0x122>
    18ba:	04d000ef          	jal	2106 <printf>
    18be:	4505                	li	a0,1
    18c0:	3c8000ef          	jal	1c88 <exit>
  ASSERT(info.offset == 0, "initial offset is 0");
    18c4:	16300693          	li	a3,355
    18c8:	00001617          	auipc	a2,0x1
    18cc:	9e860613          	addi	a2,a2,-1560 # 22b0 <malloc+0xf2>
    18d0:	00001597          	auipc	a1,0x1
    18d4:	ca858593          	addi	a1,a1,-856 # 2578 <malloc+0x3ba>
    18d8:	00001517          	auipc	a0,0x1
    18dc:	a0850513          	addi	a0,a0,-1528 # 22e0 <malloc+0x122>
    18e0:	027000ef          	jal	2106 <printf>
    18e4:	4505                	li	a0,1
    18e6:	3a2000ef          	jal	1c88 <exit>
  ASSERT(info.offset == 32, "offset updated to 32");
    18ea:	16700693          	li	a3,359
    18ee:	00001617          	auipc	a2,0x1
    18f2:	9c260613          	addi	a2,a2,-1598 # 22b0 <malloc+0xf2>
    18f6:	00001597          	auipc	a1,0x1
    18fa:	7e258593          	addi	a1,a1,2018 # 30d8 <malloc+0xf1a>
    18fe:	00001517          	auipc	a0,0x1
    1902:	9e250513          	addi	a0,a0,-1566 # 22e0 <malloc+0x122>
    1906:	001000ef          	jal	2106 <printf>
    190a:	4505                	li	a0,1
    190c:	37c000ef          	jal	1c88 <exit>
  ASSERT(info.readable == 0, "still not readable");
    1910:	16800693          	li	a3,360
    1914:	00001617          	auipc	a2,0x1
    1918:	99c60613          	addi	a2,a2,-1636 # 22b0 <malloc+0xf2>
    191c:	00001597          	auipc	a1,0x1
    1920:	7d458593          	addi	a1,a1,2004 # 30f0 <malloc+0xf32>
    1924:	00001517          	auipc	a0,0x1
    1928:	9bc50513          	addi	a0,a0,-1604 # 22e0 <malloc+0x122>
    192c:	7da000ef          	jal	2106 <printf>
    1930:	4505                	li	a0,1
    1932:	356000ef          	jal	1c88 <exit>
  ASSERT(info.writable == 1, "still writable");
    1936:	16900693          	li	a3,361
    193a:	00001617          	auipc	a2,0x1
    193e:	97660613          	addi	a2,a2,-1674 # 22b0 <malloc+0xf2>
    1942:	00001597          	auipc	a1,0x1
    1946:	7c658593          	addi	a1,a1,1990 # 3108 <malloc+0xf4a>
    194a:	00001517          	auipc	a0,0x1
    194e:	99650513          	addi	a0,a0,-1642 # 22e0 <malloc+0x122>
    1952:	7b4000ef          	jal	2106 <printf>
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
    1964:	00001517          	auipc	a0,0x1
    1968:	7f450513          	addi	a0,a0,2036 # 3158 <malloc+0xf9a>
    196c:	79a000ef          	jal	2106 <printf>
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
    1984:	82850513          	addi	a0,a0,-2008 # 31a8 <malloc+0xfea>
    1988:	77e000ef          	jal	2106 <printf>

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
    19c4:	81850513          	addi	a0,a0,-2024 # 31d8 <malloc+0x101a>
    19c8:	73e000ef          	jal	2106 <printf>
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

0000000000001d60 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    1d60:	1101                	addi	sp,sp,-32
    1d62:	ec06                	sd	ra,24(sp)
    1d64:	e822                	sd	s0,16(sp)
    1d66:	1000                	addi	s0,sp,32
    1d68:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    1d6c:	4605                	li	a2,1
    1d6e:	fef40593          	addi	a1,s0,-17
    1d72:	f37ff0ef          	jal	1ca8 <write>
}
    1d76:	60e2                	ld	ra,24(sp)
    1d78:	6442                	ld	s0,16(sp)
    1d7a:	6105                	addi	sp,sp,32
    1d7c:	8082                	ret

0000000000001d7e <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    1d7e:	715d                	addi	sp,sp,-80
    1d80:	e486                	sd	ra,72(sp)
    1d82:	e0a2                	sd	s0,64(sp)
    1d84:	f84a                	sd	s2,48(sp)
    1d86:	f44e                	sd	s3,40(sp)
    1d88:	0880                	addi	s0,sp,80
    1d8a:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    1d8c:	c6d1                	beqz	a3,1e18 <printint+0x9a>
    1d8e:	0805d563          	bgez	a1,1e18 <printint+0x9a>
    neg = 1;
    x = -xx;
    1d92:	40b005b3          	neg	a1,a1
    neg = 1;
    1d96:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    1d98:	fb840993          	addi	s3,s0,-72
  neg = 0;
    1d9c:	86ce                	mv	a3,s3
  i = 0;
    1d9e:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    1da0:	00001817          	auipc	a6,0x1
    1da4:	46880813          	addi	a6,a6,1128 # 3208 <digits>
    1da8:	88ba                	mv	a7,a4
    1daa:	0017051b          	addiw	a0,a4,1
    1dae:	872a                	mv	a4,a0
    1db0:	02c5f7b3          	remu	a5,a1,a2
    1db4:	97c2                	add	a5,a5,a6
    1db6:	0007c783          	lbu	a5,0(a5)
    1dba:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    1dbe:	87ae                	mv	a5,a1
    1dc0:	02c5d5b3          	divu	a1,a1,a2
    1dc4:	0685                	addi	a3,a3,1
    1dc6:	fec7f1e3          	bgeu	a5,a2,1da8 <printint+0x2a>
  if (neg)
    1dca:	00030c63          	beqz	t1,1de2 <printint+0x64>
    buf[i++] = '-';
    1dce:	fd050793          	addi	a5,a0,-48
    1dd2:	00878533          	add	a0,a5,s0
    1dd6:	02d00793          	li	a5,45
    1dda:	fef50423          	sb	a5,-24(a0)
    1dde:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    1de2:	02e05563          	blez	a4,1e0c <printint+0x8e>
    1de6:	fc26                	sd	s1,56(sp)
    1de8:	377d                	addiw	a4,a4,-1
    1dea:	00e984b3          	add	s1,s3,a4
    1dee:	19fd                	addi	s3,s3,-1
    1df0:	99ba                	add	s3,s3,a4
    1df2:	1702                	slli	a4,a4,0x20
    1df4:	9301                	srli	a4,a4,0x20
    1df6:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    1dfa:	0004c583          	lbu	a1,0(s1)
    1dfe:	854a                	mv	a0,s2
    1e00:	f61ff0ef          	jal	1d60 <putc>
  while (--i >= 0)
    1e04:	14fd                	addi	s1,s1,-1
    1e06:	ff349ae3          	bne	s1,s3,1dfa <printint+0x7c>
    1e0a:	74e2                	ld	s1,56(sp)
}
    1e0c:	60a6                	ld	ra,72(sp)
    1e0e:	6406                	ld	s0,64(sp)
    1e10:	7942                	ld	s2,48(sp)
    1e12:	79a2                	ld	s3,40(sp)
    1e14:	6161                	addi	sp,sp,80
    1e16:	8082                	ret
  neg = 0;
    1e18:	4301                	li	t1,0
    1e1a:	bfbd                	j	1d98 <printint+0x1a>

0000000000001e1c <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1e1c:	711d                	addi	sp,sp,-96
    1e1e:	ec86                	sd	ra,88(sp)
    1e20:	e8a2                	sd	s0,80(sp)
    1e22:	e4a6                	sd	s1,72(sp)
    1e24:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    1e26:	0005c483          	lbu	s1,0(a1)
    1e2a:	22048363          	beqz	s1,2050 <vprintf+0x234>
    1e2e:	e0ca                	sd	s2,64(sp)
    1e30:	fc4e                	sd	s3,56(sp)
    1e32:	f852                	sd	s4,48(sp)
    1e34:	f456                	sd	s5,40(sp)
    1e36:	f05a                	sd	s6,32(sp)
    1e38:	ec5e                	sd	s7,24(sp)
    1e3a:	e862                	sd	s8,16(sp)
    1e3c:	8b2a                	mv	s6,a0
    1e3e:	8a2e                	mv	s4,a1
    1e40:	8bb2                	mv	s7,a2
  state = 0;
    1e42:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1e44:	4901                	li	s2,0
    1e46:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1e48:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1e4c:	06400c13          	li	s8,100
    1e50:	a00d                	j	1e72 <vprintf+0x56>
        putc(fd, c0);
    1e52:	85a6                	mv	a1,s1
    1e54:	855a                	mv	a0,s6
    1e56:	f0bff0ef          	jal	1d60 <putc>
    1e5a:	a019                	j	1e60 <vprintf+0x44>
    } else if (state == '%') {
    1e5c:	03598363          	beq	s3,s5,1e82 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1e60:	0019079b          	addiw	a5,s2,1
    1e64:	893e                	mv	s2,a5
    1e66:	873e                	mv	a4,a5
    1e68:	97d2                	add	a5,a5,s4
    1e6a:	0007c483          	lbu	s1,0(a5)
    1e6e:	1c048a63          	beqz	s1,2042 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    1e72:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1e76:	fe0993e3          	bnez	s3,1e5c <vprintf+0x40>
      if (c0 == '%') {
    1e7a:	fd579ce3          	bne	a5,s5,1e52 <vprintf+0x36>
        state = '%';
    1e7e:	89be                	mv	s3,a5
    1e80:	b7c5                	j	1e60 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    1e82:	00ea06b3          	add	a3,s4,a4
    1e86:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1e8a:	1c060863          	beqz	a2,205a <vprintf+0x23e>
      if (c0 == 'd') {
    1e8e:	03878763          	beq	a5,s8,1ebc <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    1e92:	f9478693          	addi	a3,a5,-108
    1e96:	0016b693          	seqz	a3,a3
    1e9a:	f9c60593          	addi	a1,a2,-100
    1e9e:	e99d                	bnez	a1,1ed4 <vprintf+0xb8>
    1ea0:	ca95                	beqz	a3,1ed4 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1ea2:	008b8493          	addi	s1,s7,8
    1ea6:	4685                	li	a3,1
    1ea8:	4629                	li	a2,10
    1eaa:	000bb583          	ld	a1,0(s7)
    1eae:	855a                	mv	a0,s6
    1eb0:	ecfff0ef          	jal	1d7e <printint>
        i += 1;
    1eb4:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1eb6:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1eb8:	4981                	li	s3,0
    1eba:	b75d                	j	1e60 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1ebc:	008b8493          	addi	s1,s7,8
    1ec0:	4685                	li	a3,1
    1ec2:	4629                	li	a2,10
    1ec4:	000ba583          	lw	a1,0(s7)
    1ec8:	855a                	mv	a0,s6
    1eca:	eb5ff0ef          	jal	1d7e <printint>
    1ece:	8ba6                	mv	s7,s1
      state = 0;
    1ed0:	4981                	li	s3,0
    1ed2:	b779                	j	1e60 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1ed4:	9752                	add	a4,a4,s4
    1ed6:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1eda:	f9460713          	addi	a4,a2,-108
    1ede:	00173713          	seqz	a4,a4
    1ee2:	8f75                	and	a4,a4,a3
    1ee4:	f9c58513          	addi	a0,a1,-100
    1ee8:	18051363          	bnez	a0,206e <vprintf+0x252>
    1eec:	18070163          	beqz	a4,206e <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1ef0:	008b8493          	addi	s1,s7,8
    1ef4:	4685                	li	a3,1
    1ef6:	4629                	li	a2,10
    1ef8:	000bb583          	ld	a1,0(s7)
    1efc:	855a                	mv	a0,s6
    1efe:	e81ff0ef          	jal	1d7e <printint>
        i += 2;
    1f02:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f04:	8ba6                	mv	s7,s1
      state = 0;
    1f06:	4981                	li	s3,0
        i += 2;
    1f08:	bfa1                	j	1e60 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1f0a:	008b8493          	addi	s1,s7,8
    1f0e:	4681                	li	a3,0
    1f10:	4629                	li	a2,10
    1f12:	000be583          	lwu	a1,0(s7)
    1f16:	855a                	mv	a0,s6
    1f18:	e67ff0ef          	jal	1d7e <printint>
    1f1c:	8ba6                	mv	s7,s1
      state = 0;
    1f1e:	4981                	li	s3,0
    1f20:	b781                	j	1e60 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f22:	008b8493          	addi	s1,s7,8
    1f26:	4681                	li	a3,0
    1f28:	4629                	li	a2,10
    1f2a:	000bb583          	ld	a1,0(s7)
    1f2e:	855a                	mv	a0,s6
    1f30:	e4fff0ef          	jal	1d7e <printint>
        i += 1;
    1f34:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f36:	8ba6                	mv	s7,s1
      state = 0;
    1f38:	4981                	li	s3,0
    1f3a:	b71d                	j	1e60 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f3c:	008b8493          	addi	s1,s7,8
    1f40:	4681                	li	a3,0
    1f42:	4629                	li	a2,10
    1f44:	000bb583          	ld	a1,0(s7)
    1f48:	855a                	mv	a0,s6
    1f4a:	e35ff0ef          	jal	1d7e <printint>
        i += 2;
    1f4e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f50:	8ba6                	mv	s7,s1
      state = 0;
    1f52:	4981                	li	s3,0
        i += 2;
    1f54:	b731                	j	1e60 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1f56:	008b8493          	addi	s1,s7,8
    1f5a:	4681                	li	a3,0
    1f5c:	4641                	li	a2,16
    1f5e:	000be583          	lwu	a1,0(s7)
    1f62:	855a                	mv	a0,s6
    1f64:	e1bff0ef          	jal	1d7e <printint>
    1f68:	8ba6                	mv	s7,s1
      state = 0;
    1f6a:	4981                	li	s3,0
    1f6c:	bdd5                	j	1e60 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1f6e:	008b8493          	addi	s1,s7,8
    1f72:	4681                	li	a3,0
    1f74:	4641                	li	a2,16
    1f76:	000bb583          	ld	a1,0(s7)
    1f7a:	855a                	mv	a0,s6
    1f7c:	e03ff0ef          	jal	1d7e <printint>
        i += 1;
    1f80:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1f82:	8ba6                	mv	s7,s1
      state = 0;
    1f84:	4981                	li	s3,0
    1f86:	bde9                	j	1e60 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1f88:	008b8493          	addi	s1,s7,8
    1f8c:	4681                	li	a3,0
    1f8e:	4641                	li	a2,16
    1f90:	000bb583          	ld	a1,0(s7)
    1f94:	855a                	mv	a0,s6
    1f96:	de9ff0ef          	jal	1d7e <printint>
        i += 2;
    1f9a:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1f9c:	8ba6                	mv	s7,s1
      state = 0;
    1f9e:	4981                	li	s3,0
        i += 2;
    1fa0:	b5c1                	j	1e60 <vprintf+0x44>
    1fa2:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1fa4:	008b8793          	addi	a5,s7,8
    1fa8:	8cbe                	mv	s9,a5
    1faa:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1fae:	03000593          	li	a1,48
    1fb2:	855a                	mv	a0,s6
    1fb4:	dadff0ef          	jal	1d60 <putc>
  putc(fd, 'x');
    1fb8:	07800593          	li	a1,120
    1fbc:	855a                	mv	a0,s6
    1fbe:	da3ff0ef          	jal	1d60 <putc>
    1fc2:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1fc4:	00001b97          	auipc	s7,0x1
    1fc8:	244b8b93          	addi	s7,s7,580 # 3208 <digits>
    1fcc:	03c9d793          	srli	a5,s3,0x3c
    1fd0:	97de                	add	a5,a5,s7
    1fd2:	0007c583          	lbu	a1,0(a5)
    1fd6:	855a                	mv	a0,s6
    1fd8:	d89ff0ef          	jal	1d60 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1fdc:	0992                	slli	s3,s3,0x4
    1fde:	34fd                	addiw	s1,s1,-1
    1fe0:	f4f5                	bnez	s1,1fcc <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    1fe2:	8be6                	mv	s7,s9
      state = 0;
    1fe4:	4981                	li	s3,0
    1fe6:	6ca2                	ld	s9,8(sp)
    1fe8:	bda5                	j	1e60 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    1fea:	008b8493          	addi	s1,s7,8
    1fee:	000bc583          	lbu	a1,0(s7)
    1ff2:	855a                	mv	a0,s6
    1ff4:	d6dff0ef          	jal	1d60 <putc>
    1ff8:	8ba6                	mv	s7,s1
      state = 0;
    1ffa:	4981                	li	s3,0
    1ffc:	b595                	j	1e60 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1ffe:	008b8993          	addi	s3,s7,8
    2002:	000bb483          	ld	s1,0(s7)
    2006:	cc91                	beqz	s1,2022 <vprintf+0x206>
        for (; *s; s++)
    2008:	0004c583          	lbu	a1,0(s1)
    200c:	c985                	beqz	a1,203c <vprintf+0x220>
          putc(fd, *s);
    200e:	855a                	mv	a0,s6
    2010:	d51ff0ef          	jal	1d60 <putc>
        for (; *s; s++)
    2014:	0485                	addi	s1,s1,1
    2016:	0004c583          	lbu	a1,0(s1)
    201a:	f9f5                	bnez	a1,200e <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    201c:	8bce                	mv	s7,s3
      state = 0;
    201e:	4981                	li	s3,0
    2020:	b581                	j	1e60 <vprintf+0x44>
          s = "(null)";
    2022:	00001497          	auipc	s1,0x1
    2026:	1de48493          	addi	s1,s1,478 # 3200 <malloc+0x1042>
        for (; *s; s++)
    202a:	02800593          	li	a1,40
    202e:	b7c5                	j	200e <vprintf+0x1f2>
        putc(fd, '%');
    2030:	85be                	mv	a1,a5
    2032:	855a                	mv	a0,s6
    2034:	d2dff0ef          	jal	1d60 <putc>
      state = 0;
    2038:	4981                	li	s3,0
    203a:	b51d                	j	1e60 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    203c:	8bce                	mv	s7,s3
      state = 0;
    203e:	4981                	li	s3,0
    2040:	b505                	j	1e60 <vprintf+0x44>
    2042:	6906                	ld	s2,64(sp)
    2044:	79e2                	ld	s3,56(sp)
    2046:	7a42                	ld	s4,48(sp)
    2048:	7aa2                	ld	s5,40(sp)
    204a:	7b02                	ld	s6,32(sp)
    204c:	6be2                	ld	s7,24(sp)
    204e:	6c42                	ld	s8,16(sp)
    }
  }
}
    2050:	60e6                	ld	ra,88(sp)
    2052:	6446                	ld	s0,80(sp)
    2054:	64a6                	ld	s1,72(sp)
    2056:	6125                	addi	sp,sp,96
    2058:	8082                	ret
      if (c0 == 'd') {
    205a:	06400713          	li	a4,100
    205e:	e4e78fe3          	beq	a5,a4,1ebc <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    2062:	f9478693          	addi	a3,a5,-108
    2066:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    206a:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    206c:	4701                	li	a4,0
      } else if (c0 == 'u') {
    206e:	07500513          	li	a0,117
    2072:	e8a78ce3          	beq	a5,a0,1f0a <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    2076:	f8b60513          	addi	a0,a2,-117
    207a:	e119                	bnez	a0,2080 <vprintf+0x264>
    207c:	ea0693e3          	bnez	a3,1f22 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    2080:	f8b58513          	addi	a0,a1,-117
    2084:	e119                	bnez	a0,208a <vprintf+0x26e>
    2086:	ea071be3          	bnez	a4,1f3c <vprintf+0x120>
      } else if (c0 == 'x') {
    208a:	07800513          	li	a0,120
    208e:	eca784e3          	beq	a5,a0,1f56 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    2092:	f8860613          	addi	a2,a2,-120
    2096:	e219                	bnez	a2,209c <vprintf+0x280>
    2098:	ec069be3          	bnez	a3,1f6e <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    209c:	f8858593          	addi	a1,a1,-120
    20a0:	e199                	bnez	a1,20a6 <vprintf+0x28a>
    20a2:	ee0713e3          	bnez	a4,1f88 <vprintf+0x16c>
      } else if (c0 == 'p') {
    20a6:	07000713          	li	a4,112
    20aa:	eee78ce3          	beq	a5,a4,1fa2 <vprintf+0x186>
      } else if (c0 == 'c') {
    20ae:	06300713          	li	a4,99
    20b2:	f2e78ce3          	beq	a5,a4,1fea <vprintf+0x1ce>
      } else if (c0 == 's') {
    20b6:	07300713          	li	a4,115
    20ba:	f4e782e3          	beq	a5,a4,1ffe <vprintf+0x1e2>
      } else if (c0 == '%') {
    20be:	02500713          	li	a4,37
    20c2:	f6e787e3          	beq	a5,a4,2030 <vprintf+0x214>
        putc(fd, '%');
    20c6:	02500593          	li	a1,37
    20ca:	855a                	mv	a0,s6
    20cc:	c95ff0ef          	jal	1d60 <putc>
        putc(fd, c0);
    20d0:	85a6                	mv	a1,s1
    20d2:	855a                	mv	a0,s6
    20d4:	c8dff0ef          	jal	1d60 <putc>
      state = 0;
    20d8:	4981                	li	s3,0
    20da:	b359                	j	1e60 <vprintf+0x44>

00000000000020dc <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    20dc:	715d                	addi	sp,sp,-80
    20de:	ec06                	sd	ra,24(sp)
    20e0:	e822                	sd	s0,16(sp)
    20e2:	1000                	addi	s0,sp,32
    20e4:	e010                	sd	a2,0(s0)
    20e6:	e414                	sd	a3,8(s0)
    20e8:	e818                	sd	a4,16(s0)
    20ea:	ec1c                	sd	a5,24(s0)
    20ec:	03043023          	sd	a6,32(s0)
    20f0:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    20f4:	8622                	mv	a2,s0
    20f6:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    20fa:	d23ff0ef          	jal	1e1c <vprintf>
}
    20fe:	60e2                	ld	ra,24(sp)
    2100:	6442                	ld	s0,16(sp)
    2102:	6161                	addi	sp,sp,80
    2104:	8082                	ret

0000000000002106 <printf>:

void
printf(const char *fmt, ...)
{
    2106:	711d                	addi	sp,sp,-96
    2108:	ec06                	sd	ra,24(sp)
    210a:	e822                	sd	s0,16(sp)
    210c:	1000                	addi	s0,sp,32
    210e:	e40c                	sd	a1,8(s0)
    2110:	e810                	sd	a2,16(s0)
    2112:	ec14                	sd	a3,24(s0)
    2114:	f018                	sd	a4,32(s0)
    2116:	f41c                	sd	a5,40(s0)
    2118:	03043823          	sd	a6,48(s0)
    211c:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    2120:	00840613          	addi	a2,s0,8
    2124:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    2128:	85aa                	mv	a1,a0
    212a:	4505                	li	a0,1
    212c:	cf1ff0ef          	jal	1e1c <vprintf>
}
    2130:	60e2                	ld	ra,24(sp)
    2132:	6442                	ld	s0,16(sp)
    2134:	6125                	addi	sp,sp,96
    2136:	8082                	ret

0000000000002138 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    2138:	1141                	addi	sp,sp,-16
    213a:	e406                	sd	ra,8(sp)
    213c:	e022                	sd	s0,0(sp)
    213e:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    2140:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    2144:	00002797          	auipc	a5,0x2
    2148:	ebc7b783          	ld	a5,-324(a5) # 4000 <freep>
    214c:	a039                	j	215a <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    214e:	6398                	ld	a4,0(a5)
    2150:	00e7e463          	bltu	a5,a4,2158 <free+0x20>
    2154:	00e6ea63          	bltu	a3,a4,2168 <free+0x30>
{
    2158:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    215a:	fed7fae3          	bgeu	a5,a3,214e <free+0x16>
    215e:	6398                	ld	a4,0(a5)
    2160:	00e6e463          	bltu	a3,a4,2168 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    2164:	fee7eae3          	bltu	a5,a4,2158 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    2168:	ff852583          	lw	a1,-8(a0)
    216c:	6390                	ld	a2,0(a5)
    216e:	02059813          	slli	a6,a1,0x20
    2172:	01c85713          	srli	a4,a6,0x1c
    2176:	9736                	add	a4,a4,a3
    2178:	02e60563          	beq	a2,a4,21a2 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    217c:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    2180:	4790                	lw	a2,8(a5)
    2182:	02061593          	slli	a1,a2,0x20
    2186:	01c5d713          	srli	a4,a1,0x1c
    218a:	973e                	add	a4,a4,a5
    218c:	02e68263          	beq	a3,a4,21b0 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    2190:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    2192:	00002717          	auipc	a4,0x2
    2196:	e6f73723          	sd	a5,-402(a4) # 4000 <freep>
}
    219a:	60a2                	ld	ra,8(sp)
    219c:	6402                	ld	s0,0(sp)
    219e:	0141                	addi	sp,sp,16
    21a0:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    21a2:	4618                	lw	a4,8(a2)
    21a4:	9f2d                	addw	a4,a4,a1
    21a6:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    21aa:	6398                	ld	a4,0(a5)
    21ac:	6310                	ld	a2,0(a4)
    21ae:	b7f9                	j	217c <free+0x44>
    p->s.size += bp->s.size;
    21b0:	ff852703          	lw	a4,-8(a0)
    21b4:	9f31                	addw	a4,a4,a2
    21b6:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    21b8:	ff053683          	ld	a3,-16(a0)
    21bc:	bfd1                	j	2190 <free+0x58>

00000000000021be <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    21be:	7139                	addi	sp,sp,-64
    21c0:	fc06                	sd	ra,56(sp)
    21c2:	f822                	sd	s0,48(sp)
    21c4:	f04a                	sd	s2,32(sp)
    21c6:	ec4e                	sd	s3,24(sp)
    21c8:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    21ca:	02051993          	slli	s3,a0,0x20
    21ce:	0209d993          	srli	s3,s3,0x20
    21d2:	09bd                	addi	s3,s3,15
    21d4:	0049d993          	srli	s3,s3,0x4
    21d8:	2985                	addiw	s3,s3,1
    21da:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    21dc:	00002517          	auipc	a0,0x2
    21e0:	e2453503          	ld	a0,-476(a0) # 4000 <freep>
    21e4:	c905                	beqz	a0,2214 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    21e6:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    21e8:	4798                	lw	a4,8(a5)
    21ea:	09377663          	bgeu	a4,s3,2276 <malloc+0xb8>
    21ee:	f426                	sd	s1,40(sp)
    21f0:	e852                	sd	s4,16(sp)
    21f2:	e456                	sd	s5,8(sp)
    21f4:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    21f6:	8a4e                	mv	s4,s3
    21f8:	6705                	lui	a4,0x1
    21fa:	00e9f363          	bgeu	s3,a4,2200 <malloc+0x42>
    21fe:	6a05                	lui	s4,0x1
    2200:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    2204:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    2208:	00002497          	auipc	s1,0x2
    220c:	df848493          	addi	s1,s1,-520 # 4000 <freep>
  if (p == SBRK_ERROR)
    2210:	5afd                	li	s5,-1
    2212:	a83d                	j	2250 <malloc+0x92>
    2214:	f426                	sd	s1,40(sp)
    2216:	e852                	sd	s4,16(sp)
    2218:	e456                	sd	s5,8(sp)
    221a:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    221c:	00002797          	auipc	a5,0x2
    2220:	df478793          	addi	a5,a5,-524 # 4010 <base>
    2224:	00002717          	auipc	a4,0x2
    2228:	dcf73e23          	sd	a5,-548(a4) # 4000 <freep>
    222c:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    222e:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    2232:	b7d1                	j	21f6 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    2234:	6398                	ld	a4,0(a5)
    2236:	e118                	sd	a4,0(a0)
    2238:	a899                	j	228e <malloc+0xd0>
  hp->s.size = nu;
    223a:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    223e:	0541                	addi	a0,a0,16
    2240:	ef9ff0ef          	jal	2138 <free>
  return freep;
    2244:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    2246:	c125                	beqz	a0,22a6 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    2248:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    224a:	4798                	lw	a4,8(a5)
    224c:	03277163          	bgeu	a4,s2,226e <malloc+0xb0>
    if (p == freep)
    2250:	6098                	ld	a4,0(s1)
    2252:	853e                	mv	a0,a5
    2254:	fef71ae3          	bne	a4,a5,2248 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    2258:	8552                	mv	a0,s4
    225a:	9fbff0ef          	jal	1c54 <sbrk>
  if (p == SBRK_ERROR)
    225e:	fd551ee3          	bne	a0,s5,223a <malloc+0x7c>
        return 0;
    2262:	4501                	li	a0,0
    2264:	74a2                	ld	s1,40(sp)
    2266:	6a42                	ld	s4,16(sp)
    2268:	6aa2                	ld	s5,8(sp)
    226a:	6b02                	ld	s6,0(sp)
    226c:	a03d                	j	229a <malloc+0xdc>
    226e:	74a2                	ld	s1,40(sp)
    2270:	6a42                	ld	s4,16(sp)
    2272:	6aa2                	ld	s5,8(sp)
    2274:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    2276:	fae90fe3          	beq	s2,a4,2234 <malloc+0x76>
        p->s.size -= nunits;
    227a:	4137073b          	subw	a4,a4,s3
    227e:	c798                	sw	a4,8(a5)
        p += p->s.size;
    2280:	02071693          	slli	a3,a4,0x20
    2284:	01c6d713          	srli	a4,a3,0x1c
    2288:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    228a:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    228e:	00002717          	auipc	a4,0x2
    2292:	d6a73923          	sd	a0,-654(a4) # 4000 <freep>
      return (void *)(p + 1);
    2296:	01078513          	addi	a0,a5,16
  }
}
    229a:	70e2                	ld	ra,56(sp)
    229c:	7442                	ld	s0,48(sp)
    229e:	7902                	ld	s2,32(sp)
    22a0:	69e2                	ld	s3,24(sp)
    22a2:	6121                	addi	sp,sp,64
    22a4:	8082                	ret
    22a6:	74a2                	ld	s1,40(sp)
    22a8:	6a42                	ld	s4,16(sp)
    22aa:	6aa2                	ld	s5,8(sp)
    22ac:	6b02                	ld	s6,0(sp)
    22ae:	b7f5                	j	229a <malloc+0xdc>
