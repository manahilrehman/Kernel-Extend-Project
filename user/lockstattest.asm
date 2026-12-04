
user/_lockstattest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <sum_all>:
}

static void
sum_all(const struct lock_stat *arr, int n,
        uint64 *acq_out, uint64 *spins_out, uint64 *wait_out, uint64 *hold_out)
{
       0:	1141                	addi	sp,sp,-16
       2:	e406                	sd	ra,8(sp)
       4:	e022                	sd	s0,0(sp)
       6:	0800                	addi	s0,sp,16
  uint64 acq = 0, spins = 0, waitc = 0, holdc = 0;
  for (int i = 0; i < n; i++) {
       8:	04b05463          	blez	a1,50 <sum_all+0x50>
       c:	882a                	mv	a6,a0
       e:	059a                	slli	a1,a1,0x6
      10:	952e                	add	a0,a0,a1
  uint64 acq = 0, spins = 0, waitc = 0, holdc = 0;
      12:	4581                	li	a1,0
      14:	4881                	li	a7,0
      16:	4301                	li	t1,0
      18:	4e01                	li	t3,0
    acq += arr[i].acq_count;
      1a:	02083e83          	ld	t4,32(a6)
      1e:	9e76                	add	t3,t3,t4
    spins += arr[i].spin_iters;
      20:	02883e83          	ld	t4,40(a6)
      24:	9376                	add	t1,t1,t4
    waitc += arr[i].wait_cycles;
      26:	03083e83          	ld	t4,48(a6)
      2a:	98f6                	add	a7,a7,t4
    holdc += arr[i].hold_cycles;
      2c:	03883e83          	ld	t4,56(a6)
      30:	95f6                	add	a1,a1,t4
  for (int i = 0; i < n; i++) {
      32:	04080813          	addi	a6,a6,64
      36:	fea812e3          	bne	a6,a0,1a <sum_all+0x1a>
  }
  *acq_out = acq;
      3a:	01c63023          	sd	t3,0(a2)
  *spins_out = spins;
      3e:	0066b023          	sd	t1,0(a3)
  *wait_out = waitc;
      42:	01173023          	sd	a7,0(a4)
  *hold_out = holdc;
      46:	e38c                	sd	a1,0(a5)
}
      48:	60a2                	ld	ra,8(sp)
      4a:	6402                	ld	s0,0(sp)
      4c:	0141                	addi	sp,sp,16
      4e:	8082                	ret
  uint64 acq = 0, spins = 0, waitc = 0, holdc = 0;
      50:	4581                	li	a1,0
      52:	4881                	li	a7,0
      54:	4301                	li	t1,0
      56:	4e01                	li	t3,0
      58:	b7cd                	j	3a <sum_all+0x3a>

000000000000005a <test_invalid_pointers>:
  printf("[TC-009] PASS: NULL buffer and non-positive max arguments rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
      5a:	1141                	addi	sp,sp,-16
      5c:	e406                	sd	ra,8(sp)
      5e:	e022                	sd	s0,0(sp)
      60:	0800                	addi	s0,sp,16
  ASSERT(lockstat((struct lock_stat *)0x10000000ULL, 4) == -1,
      62:	4591                	li	a1,4
      64:	10000537          	lui	a0,0x10000
      68:	519010ef          	jal	1d80 <lockstat>
      6c:	57fd                	li	a5,-1
      6e:	08f51d63          	bne	a0,a5,108 <test_invalid_pointers+0xae>
         "unmapped user VA rejected");
  ASSERT(lockstat((struct lock_stat *)(1ULL << 38), 4) == -1,
      72:	4591                	li	a1,4
      74:	4505                	li	a0,1
      76:	151a                	slli	a0,a0,0x26
      78:	509010ef          	jal	1d80 <lockstat>
      7c:	57fd                	li	a5,-1
      7e:	0af51863          	bne	a0,a5,12e <test_invalid_pointers+0xd4>
         "exact MAXVA rejected");
  ASSERT(lockstat((struct lock_stat *)((1ULL << 38) - 16ULL), 4) == -1,
      82:	4591                	li	a1,4
      84:	c0000537          	lui	a0,0xc0000
      88:	8169                	srli	a0,a0,0x1a
      8a:	4f7010ef          	jal	1d80 <lockstat>
      8e:	57fd                	li	a5,-1
      90:	0cf51263          	bne	a0,a5,154 <test_invalid_pointers+0xfa>
         "MAXVA boundary-straddling pointer rejected");
  ASSERT(lockstat((struct lock_stat *)0xfffffffffffffff0ULL, 4) == -1,
      94:	4591                	li	a1,4
      96:	5541                	li	a0,-16
      98:	4e9010ef          	jal	1d80 <lockstat>
      9c:	57fd                	li	a5,-1
      9e:	0cf51e63          	bne	a0,a5,17a <test_invalid_pointers+0x120>
         "wraparound high pointer rejected");
  ASSERT(lockstat((struct lock_stat *)0x80000000ULL, 4) == -1,
      a2:	4591                	li	a1,4
      a4:	4505                	li	a0,1
      a6:	057e                	slli	a0,a0,0x1f
      a8:	4d9010ef          	jal	1d80 <lockstat>
      ac:	57fd                	li	a5,-1
      ae:	0ef51963          	bne	a0,a5,1a0 <test_invalid_pointers+0x146>
         "kernel RAM pointer rejected");
  ASSERT(lockstat((struct lock_stat *)test_invalid_pointers, 1) == -1,
      b2:	4585                	li	a1,1
      b4:	00000517          	auipc	a0,0x0
      b8:	fa650513          	addi	a0,a0,-90 # 5a <test_invalid_pointers>
      bc:	4c5010ef          	jal	1d80 <lockstat>
      c0:	57fd                	li	a5,-1
      c2:	10f51263          	bne	a0,a5,1c6 <test_invalid_pointers+0x16c>
         "read-only user text pointer rejected");
  ASSERT(lockstat((struct lock_stat *)((1ULL << 38) - 128ULL), 0x7fffffff) == -1,
      c6:	800005b7          	lui	a1,0x80000
      ca:	fff5c593          	not	a1,a1
      ce:	4505                	li	a0,1
      d0:	151a                	slli	a0,a0,0x26
      d2:	f8050513          	addi	a0,a0,-128
      d6:	4ab010ef          	jal	1d80 <lockstat>
      da:	57fd                	li	a5,-1
      dc:	10f51863          	bne	a0,a5,1ec <test_invalid_pointers+0x192>
         "huge max near MAXVA overflow rejected");

  ASSERT(lockstat(stats_a, MAX_LOCK_STATS) > 0,
      e0:	20000593          	li	a1,512
      e4:	0000c517          	auipc	a0,0xc
      e8:	52c50513          	addi	a0,a0,1324 # c610 <stats_a>
      ec:	495010ef          	jal	1d80 <lockstat>
      f0:	12a05163          	blez	a0,212 <test_invalid_pointers+0x1b8>
         "snap_lock cleanly released on all error paths");
  printf("[TC-010] PASS: Invalid, unmapped, boundary, kernel, and read-only pointers rejected safely.\n");
      f4:	00002517          	auipc	a0,0x2
      f8:	36c50513          	addi	a0,a0,876 # 2460 <malloc+0x264>
      fc:	048020ef          	jal	2144 <printf>
}
     100:	60a2                	ld	ra,8(sp)
     102:	6402                	ld	s0,0(sp)
     104:	0141                	addi	sp,sp,16
     106:	8082                	ret
  ASSERT(lockstat((struct lock_stat *)0x10000000ULL, 4) == -1,
     108:	17f00693          	li	a3,383
     10c:	00002617          	auipc	a2,0x2
     110:	1e460613          	addi	a2,a2,484 # 22f0 <malloc+0xf4>
     114:	00002597          	auipc	a1,0x2
     118:	1f458593          	addi	a1,a1,500 # 2308 <malloc+0x10c>
     11c:	00002517          	auipc	a0,0x2
     120:	20c50513          	addi	a0,a0,524 # 2328 <malloc+0x12c>
     124:	020020ef          	jal	2144 <printf>
     128:	4505                	li	a0,1
     12a:	349010ef          	jal	1c72 <exit>
  ASSERT(lockstat((struct lock_stat *)(1ULL << 38), 4) == -1,
     12e:	18100693          	li	a3,385
     132:	00002617          	auipc	a2,0x2
     136:	1be60613          	addi	a2,a2,446 # 22f0 <malloc+0xf4>
     13a:	00002597          	auipc	a1,0x2
     13e:	21658593          	addi	a1,a1,534 # 2350 <malloc+0x154>
     142:	00002517          	auipc	a0,0x2
     146:	1e650513          	addi	a0,a0,486 # 2328 <malloc+0x12c>
     14a:	7fb010ef          	jal	2144 <printf>
     14e:	4505                	li	a0,1
     150:	323010ef          	jal	1c72 <exit>
  ASSERT(lockstat((struct lock_stat *)((1ULL << 38) - 16ULL), 4) == -1,
     154:	18300693          	li	a3,387
     158:	00002617          	auipc	a2,0x2
     15c:	19860613          	addi	a2,a2,408 # 22f0 <malloc+0xf4>
     160:	00002597          	auipc	a1,0x2
     164:	20858593          	addi	a1,a1,520 # 2368 <malloc+0x16c>
     168:	00002517          	auipc	a0,0x2
     16c:	1c050513          	addi	a0,a0,448 # 2328 <malloc+0x12c>
     170:	7d5010ef          	jal	2144 <printf>
     174:	4505                	li	a0,1
     176:	2fd010ef          	jal	1c72 <exit>
  ASSERT(lockstat((struct lock_stat *)0xfffffffffffffff0ULL, 4) == -1,
     17a:	18500693          	li	a3,389
     17e:	00002617          	auipc	a2,0x2
     182:	17260613          	addi	a2,a2,370 # 22f0 <malloc+0xf4>
     186:	00002597          	auipc	a1,0x2
     18a:	21258593          	addi	a1,a1,530 # 2398 <malloc+0x19c>
     18e:	00002517          	auipc	a0,0x2
     192:	19a50513          	addi	a0,a0,410 # 2328 <malloc+0x12c>
     196:	7af010ef          	jal	2144 <printf>
     19a:	4505                	li	a0,1
     19c:	2d7010ef          	jal	1c72 <exit>
  ASSERT(lockstat((struct lock_stat *)0x80000000ULL, 4) == -1,
     1a0:	18700693          	li	a3,391
     1a4:	00002617          	auipc	a2,0x2
     1a8:	14c60613          	addi	a2,a2,332 # 22f0 <malloc+0xf4>
     1ac:	00002597          	auipc	a1,0x2
     1b0:	21458593          	addi	a1,a1,532 # 23c0 <malloc+0x1c4>
     1b4:	00002517          	auipc	a0,0x2
     1b8:	17450513          	addi	a0,a0,372 # 2328 <malloc+0x12c>
     1bc:	789010ef          	jal	2144 <printf>
     1c0:	4505                	li	a0,1
     1c2:	2b1010ef          	jal	1c72 <exit>
  ASSERT(lockstat((struct lock_stat *)test_invalid_pointers, 1) == -1,
     1c6:	18900693          	li	a3,393
     1ca:	00002617          	auipc	a2,0x2
     1ce:	12660613          	addi	a2,a2,294 # 22f0 <malloc+0xf4>
     1d2:	00002597          	auipc	a1,0x2
     1d6:	20e58593          	addi	a1,a1,526 # 23e0 <malloc+0x1e4>
     1da:	00002517          	auipc	a0,0x2
     1de:	14e50513          	addi	a0,a0,334 # 2328 <malloc+0x12c>
     1e2:	763010ef          	jal	2144 <printf>
     1e6:	4505                	li	a0,1
     1e8:	28b010ef          	jal	1c72 <exit>
  ASSERT(lockstat((struct lock_stat *)((1ULL << 38) - 128ULL), 0x7fffffff) == -1,
     1ec:	18b00693          	li	a3,395
     1f0:	00002617          	auipc	a2,0x2
     1f4:	10060613          	addi	a2,a2,256 # 22f0 <malloc+0xf4>
     1f8:	00002597          	auipc	a1,0x2
     1fc:	21058593          	addi	a1,a1,528 # 2408 <malloc+0x20c>
     200:	00002517          	auipc	a0,0x2
     204:	12850513          	addi	a0,a0,296 # 2328 <malloc+0x12c>
     208:	73d010ef          	jal	2144 <printf>
     20c:	4505                	li	a0,1
     20e:	265010ef          	jal	1c72 <exit>
  ASSERT(lockstat(stats_a, MAX_LOCK_STATS) > 0,
     212:	18e00693          	li	a3,398
     216:	00002617          	auipc	a2,0x2
     21a:	0da60613          	addi	a2,a2,218 # 22f0 <malloc+0xf4>
     21e:	00002597          	auipc	a1,0x2
     222:	21258593          	addi	a1,a1,530 # 2430 <malloc+0x234>
     226:	00002517          	auipc	a0,0x2
     22a:	10250513          	addi	a0,a0,258 # 2328 <malloc+0x12c>
     22e:	717010ef          	jal	2144 <printf>
     232:	4505                	li	a0,1
     234:	23f010ef          	jal	1c72 <exit>

0000000000000238 <sum_by_name>:
{
     238:	7119                	addi	sp,sp,-128
     23a:	fc86                	sd	ra,120(sp)
     23c:	f8a2                	sd	s0,112(sp)
     23e:	e8d2                	sd	s4,80(sp)
     240:	e4d6                	sd	s5,72(sp)
     242:	e0da                	sd	s6,64(sp)
     244:	fc5e                	sd	s7,56(sp)
     246:	f862                	sd	s8,48(sp)
     248:	f466                	sd	s9,40(sp)
     24a:	f06a                	sd	s10,32(sp)
     24c:	ec6e                	sd	s11,24(sp)
     24e:	0100                	addi	s0,sp,128
     250:	f8c43423          	sd	a2,-120(s0)
     254:	8b3a                	mv	s6,a4
     256:	8abe                	mv	s5,a5
     258:	8a42                	mv	s4,a6
     25a:	f9143023          	sd	a7,-128(s0)
  for (int i = 0; i < n; i++) {
     25e:	08b05b63          	blez	a1,2f4 <sum_by_name+0xbc>
     262:	f4a6                	sd	s1,104(sp)
     264:	f0ca                	sd	s2,96(sp)
     266:	ecce                	sd	s3,88(sp)
     268:	89b6                	mv	s3,a3
     26a:	84aa                	mv	s1,a0
     26c:	059a                	slli	a1,a1,0x6
     26e:	00b50933          	add	s2,a0,a1
  uint64 acq = 0, spins = 0, waitc = 0, holdc = 0;
     272:	4b81                	li	s7,0
     274:	4c01                	li	s8,0
     276:	4c81                	li	s9,0
     278:	4d01                	li	s10,0
  int cnt = 0;
     27a:	4d81                	li	s11,0
     27c:	a029                	j	286 <sum_by_name+0x4e>
  for (int i = 0; i < n; i++) {
     27e:	04048493          	addi	s1,s1,64
     282:	03248563          	beq	s1,s2,2ac <sum_by_name+0x74>
    if (arr[i].type == type && strcmp(arr[i].name, name) == 0) {
     286:	4c9c                	lw	a5,24(s1)
     288:	ff379be3          	bne	a5,s3,27e <sum_by_name+0x46>
     28c:	f8843583          	ld	a1,-120(s0)
     290:	8526                	mv	a0,s1
     292:	75a010ef          	jal	19ec <strcmp>
     296:	f565                	bnez	a0,27e <sum_by_name+0x46>
      cnt++;
     298:	2d85                	addiw	s11,s11,1
      acq += arr[i].acq_count;
     29a:	709c                	ld	a5,32(s1)
     29c:	9d3e                	add	s10,s10,a5
      spins += arr[i].spin_iters;
     29e:	749c                	ld	a5,40(s1)
     2a0:	9cbe                	add	s9,s9,a5
      waitc += arr[i].wait_cycles;
     2a2:	789c                	ld	a5,48(s1)
     2a4:	9c3e                	add	s8,s8,a5
      holdc += arr[i].hold_cycles;
     2a6:	7c9c                	ld	a5,56(s1)
     2a8:	9bbe                	add	s7,s7,a5
     2aa:	bfd1                	j	27e <sum_by_name+0x46>
     2ac:	74a6                	ld	s1,104(sp)
     2ae:	7906                	ld	s2,96(sp)
     2b0:	69e6                	ld	s3,88(sp)
  if (count_out) *count_out = cnt;
     2b2:	000b0463          	beqz	s6,2ba <sum_by_name+0x82>
     2b6:	01bb2023          	sw	s11,0(s6)
  if (acq_out)   *acq_out = acq;
     2ba:	000a8463          	beqz	s5,2c2 <sum_by_name+0x8a>
     2be:	01aab023          	sd	s10,0(s5)
  if (spins_out) *spins_out = spins;
     2c2:	000a0463          	beqz	s4,2ca <sum_by_name+0x92>
     2c6:	019a3023          	sd	s9,0(s4)
  if (wait_out)  *wait_out = waitc;
     2ca:	f8043783          	ld	a5,-128(s0)
     2ce:	c399                	beqz	a5,2d4 <sum_by_name+0x9c>
     2d0:	0187b023          	sd	s8,0(a5)
  if (hold_out)  *hold_out = holdc;
     2d4:	601c                	ld	a5,0(s0)
     2d6:	c399                	beqz	a5,2dc <sum_by_name+0xa4>
     2d8:	0177b023          	sd	s7,0(a5)
}
     2dc:	70e6                	ld	ra,120(sp)
     2de:	7446                	ld	s0,112(sp)
     2e0:	6a46                	ld	s4,80(sp)
     2e2:	6aa6                	ld	s5,72(sp)
     2e4:	6b06                	ld	s6,64(sp)
     2e6:	7be2                	ld	s7,56(sp)
     2e8:	7c42                	ld	s8,48(sp)
     2ea:	7ca2                	ld	s9,40(sp)
     2ec:	7d02                	ld	s10,32(sp)
     2ee:	6de2                	ld	s11,24(sp)
     2f0:	6109                	addi	sp,sp,128
     2f2:	8082                	ret
  uint64 acq = 0, spins = 0, waitc = 0, holdc = 0;
     2f4:	4b81                	li	s7,0
     2f6:	4c01                	li	s8,0
     2f8:	4c81                	li	s9,0
     2fa:	4d01                	li	s10,0
  int cnt = 0;
     2fc:	4d81                	li	s11,0
     2fe:	bf55                	j	2b2 <sum_by_name+0x7a>

0000000000000300 <print_lock_group>:
{
     300:	711d                	addi	sp,sp,-96
     302:	ec86                	sd	ra,88(sp)
     304:	e8a2                	sd	s0,80(sp)
     306:	e4a6                	sd	s1,72(sp)
     308:	e0ca                	sd	s2,64(sp)
     30a:	1080                	addi	s0,sp,96
     30c:	8932                	mv	s2,a2
     30e:	84b6                	mv	s1,a3
  int cnt = 0;
     310:	fc042e23          	sw	zero,-36(s0)
  uint64 acq = 0, spins = 0, waitc = 0, holdc = 0;
     314:	fc043823          	sd	zero,-48(s0)
     318:	fc043423          	sd	zero,-56(s0)
     31c:	fc043023          	sd	zero,-64(s0)
     320:	fa043c23          	sd	zero,-72(s0)
  sum_by_name(arr, n, name, type, &cnt, &acq, &spins, &waitc, &holdc);
     324:	fb840793          	addi	a5,s0,-72
     328:	e03e                	sd	a5,0(sp)
     32a:	fc040893          	addi	a7,s0,-64
     32e:	fc840813          	addi	a6,s0,-56
     332:	fd040793          	addi	a5,s0,-48
     336:	fdc40713          	addi	a4,s0,-36
     33a:	effff0ef          	jal	238 <sum_by_name>
  printf("  [LOCKSTAT] %s (%s x%d): acq=%lu spins=%lu wait=%lu hold=%lu\n",
     33e:	00002617          	auipc	a2,0x2
     342:	18a60613          	addi	a2,a2,394 # 24c8 <malloc+0x2cc>
     346:	e489                	bnez	s1,350 <print_lock_group+0x50>
     348:	00002617          	auipc	a2,0x2
     34c:	17860613          	addi	a2,a2,376 # 24c0 <malloc+0x2c4>
     350:	fb843883          	ld	a7,-72(s0)
     354:	fc043803          	ld	a6,-64(s0)
     358:	fc843783          	ld	a5,-56(s0)
     35c:	fd043703          	ld	a4,-48(s0)
     360:	fdc42683          	lw	a3,-36(s0)
     364:	85ca                	mv	a1,s2
     366:	00002517          	auipc	a0,0x2
     36a:	16a50513          	addi	a0,a0,362 # 24d0 <malloc+0x2d4>
     36e:	5d7010ef          	jal	2144 <printf>
}
     372:	60e6                	ld	ra,88(sp)
     374:	6446                	ld	s0,80(sp)
     376:	64a6                	ld	s1,72(sp)
     378:	6906                	ld	s2,64(sp)
     37a:	6125                	addi	sp,sp,96
     37c:	8082                	ret

000000000000037e <test_syscall_wiring>:
{
     37e:	1141                	addi	sp,sp,-16
     380:	e406                	sd	ra,8(sp)
     382:	e022                	sd	s0,0(sp)
     384:	0800                	addi	s0,sp,16
  int n = lockstat(stats_a, MAX_LOCK_STATS);
     386:	20000593          	li	a1,512
     38a:	0000c517          	auipc	a0,0xc
     38e:	28650513          	addi	a0,a0,646 # c610 <stats_a>
     392:	1ef010ef          	jal	1d80 <lockstat>
  ASSERT(n > 0 && n <= MAX_LOCK_STATS, "SYS_lockstat (35) returned valid count");
     396:	fff5071b          	addiw	a4,a0,-1
     39a:	1ff00793          	li	a5,511
     39e:	02e7e363          	bltu	a5,a4,3c4 <test_syscall_wiring+0x46>
     3a2:	85aa                	mv	a1,a0
  printf("  [LOCKSTAT] Total registered kernel locks at boot: %d\n", n);
     3a4:	00002517          	auipc	a0,0x2
     3a8:	19450513          	addi	a0,a0,404 # 2538 <malloc+0x33c>
     3ac:	599010ef          	jal	2144 <printf>
  printf("[TC-011] PASS: Syscall dispatch number 35 (SYS_lockstat) and user stubs confirmed working.\n");
     3b0:	00002517          	auipc	a0,0x2
     3b4:	1c050513          	addi	a0,a0,448 # 2570 <malloc+0x374>
     3b8:	58d010ef          	jal	2144 <printf>
}
     3bc:	60a2                	ld	ra,8(sp)
     3be:	6402                	ld	s0,0(sp)
     3c0:	0141                	addi	sp,sp,16
     3c2:	8082                	ret
  ASSERT(n > 0 && n <= MAX_LOCK_STATS, "SYS_lockstat (35) returned valid count");
     3c4:	04d00693          	li	a3,77
     3c8:	00002617          	auipc	a2,0x2
     3cc:	f2860613          	addi	a2,a2,-216 # 22f0 <malloc+0xf4>
     3d0:	00002597          	auipc	a1,0x2
     3d4:	14058593          	addi	a1,a1,320 # 2510 <malloc+0x314>
     3d8:	00002517          	auipc	a0,0x2
     3dc:	f5050513          	addi	a0,a0,-176 # 2328 <malloc+0x12c>
     3e0:	565010ef          	jal	2144 <printf>
     3e4:	4505                	li	a0,1
     3e6:	08d010ef          	jal	1c72 <exit>

00000000000003ea <test_baseline_spinlocks>:
{
     3ea:	7135                	addi	sp,sp,-160
     3ec:	ed06                	sd	ra,152(sp)
     3ee:	e922                	sd	s0,144(sp)
     3f0:	e526                	sd	s1,136(sp)
     3f2:	e14a                	sd	s2,128(sp)
     3f4:	fcce                	sd	s3,120(sp)
     3f6:	f8d2                	sd	s4,112(sp)
     3f8:	f4d6                	sd	s5,104(sp)
     3fa:	f0da                	sd	s6,96(sp)
     3fc:	ecde                	sd	s7,88(sp)
     3fe:	1100                	addi	s0,sp,160
  int n = lockstat(stats_a, MAX_LOCK_STATS);
     400:	20000593          	li	a1,512
     404:	0000c517          	auipc	a0,0xc
     408:	20c50513          	addi	a0,a0,524 # c610 <stats_a>
     40c:	175010ef          	jal	1d80 <lockstat>
  ASSERT(n >= 100, "at least 100 kernel locks registered");
     410:	06300793          	li	a5,99
     414:	0ca7d663          	bge	a5,a0,4e0 <test_baseline_spinlocks+0xf6>
     418:	84aa                	mv	s1,a0
  const char *required[] = {"kmem", "bcache", "itable", "proc", "virtio_disk"};
     41a:	00003797          	auipc	a5,0x3
     41e:	d3678793          	addi	a5,a5,-714 # 3150 <malloc+0xf54>
     422:	638c                	ld	a1,0(a5)
     424:	6790                	ld	a2,8(a5)
     426:	6b94                	ld	a3,16(a5)
     428:	6f98                	ld	a4,24(a5)
     42a:	f8b43423          	sd	a1,-120(s0)
     42e:	f8c43823          	sd	a2,-112(s0)
     432:	f8d43c23          	sd	a3,-104(s0)
     436:	fae43023          	sd	a4,-96(s0)
     43a:	739c                	ld	a5,32(a5)
     43c:	faf43423          	sd	a5,-88(s0)
  for (int i = 0; i < 5; i++) {
     440:	f8840913          	addi	s2,s0,-120
     444:	fb040b93          	addi	s7,s0,-80
    sum_by_name(stats_a, n, required[i], LOCK_TYPE_SPIN, &cnt, &acq, 0, 0, 0);
     448:	f8040b13          	addi	s6,s0,-128
     44c:	f7c40a93          	addi	s5,s0,-132
     450:	0000ca17          	auipc	s4,0xc
     454:	1c0a0a13          	addi	s4,s4,448 # c610 <stats_a>
    int cnt = 0;
     458:	f6042e23          	sw	zero,-132(s0)
    uint64 acq = 0;
     45c:	f8043023          	sd	zero,-128(s0)
    sum_by_name(stats_a, n, required[i], LOCK_TYPE_SPIN, &cnt, &acq, 0, 0, 0);
     460:	00093983          	ld	s3,0(s2)
     464:	e002                	sd	zero,0(sp)
     466:	4881                	li	a7,0
     468:	4801                	li	a6,0
     46a:	87da                	mv	a5,s6
     46c:	8756                	mv	a4,s5
     46e:	4681                	li	a3,0
     470:	864e                	mv	a2,s3
     472:	85a6                	mv	a1,s1
     474:	8552                	mv	a0,s4
     476:	dc3ff0ef          	jal	238 <sum_by_name>
    ASSERT(cnt > 0, "required spinlock registered");
     47a:	f7c42783          	lw	a5,-132(s0)
     47e:	08f05463          	blez	a5,506 <test_baseline_spinlocks+0x11c>
    ASSERT(acq > 0, "required spinlock acquired during boot");
     482:	f8043783          	ld	a5,-128(s0)
     486:	c3dd                	beqz	a5,52c <test_baseline_spinlocks+0x142>
    print_lock_group(stats_a, n, required[i], LOCK_TYPE_SPIN);
     488:	4681                	li	a3,0
     48a:	864e                	mv	a2,s3
     48c:	85a6                	mv	a1,s1
     48e:	8552                	mv	a0,s4
     490:	e71ff0ef          	jal	300 <print_lock_group>
  for (int i = 0; i < 5; i++) {
     494:	0921                	addi	s2,s2,8
     496:	fd7911e3          	bne	s2,s7,458 <test_baseline_spinlocks+0x6e>
     49a:	0000c797          	auipc	a5,0xc
     49e:	17678793          	addi	a5,a5,374 # c610 <stats_a>
     4a2:	00649693          	slli	a3,s1,0x6
     4a6:	96be                	add	a3,a3,a5
    ASSERT(stats_a[i].type == LOCK_TYPE_SPIN || stats_a[i].type == LOCK_TYPE_SLEEP,
     4a8:	4605                	li	a2,1
     4aa:	4f98                	lw	a4,24(a5)
     4ac:	0ae66363          	bltu	a2,a4,552 <test_baseline_spinlocks+0x168>
    ASSERT(stats_a[i].name[0] != '\0', "non-empty lock name");
     4b0:	0007c703          	lbu	a4,0(a5)
     4b4:	c371                	beqz	a4,578 <test_baseline_spinlocks+0x18e>
  for (int i = 0; i < n; i++) {
     4b6:	04078793          	addi	a5,a5,64
     4ba:	fed798e3          	bne	a5,a3,4aa <test_baseline_spinlocks+0xc0>
  printf("[TC-001] PASS: Baseline lockstat() snapshot discovered active kernel spinlocks.\n");
     4be:	00002517          	auipc	a0,0x2
     4c2:	1aa50513          	addi	a0,a0,426 # 2668 <malloc+0x46c>
     4c6:	47f010ef          	jal	2144 <printf>
}
     4ca:	60ea                	ld	ra,152(sp)
     4cc:	644a                	ld	s0,144(sp)
     4ce:	64aa                	ld	s1,136(sp)
     4d0:	690a                	ld	s2,128(sp)
     4d2:	79e6                	ld	s3,120(sp)
     4d4:	7a46                	ld	s4,112(sp)
     4d6:	7aa6                	ld	s5,104(sp)
     4d8:	7b06                	ld	s6,96(sp)
     4da:	6be6                	ld	s7,88(sp)
     4dc:	610d                	addi	sp,sp,160
     4de:	8082                	ret
  ASSERT(n >= 100, "at least 100 kernel locks registered");
     4e0:	05600693          	li	a3,86
     4e4:	00002617          	auipc	a2,0x2
     4e8:	e0c60613          	addi	a2,a2,-500 # 22f0 <malloc+0xf4>
     4ec:	00002597          	auipc	a1,0x2
     4f0:	0e458593          	addi	a1,a1,228 # 25d0 <malloc+0x3d4>
     4f4:	00002517          	auipc	a0,0x2
     4f8:	e3450513          	addi	a0,a0,-460 # 2328 <malloc+0x12c>
     4fc:	449010ef          	jal	2144 <printf>
     500:	4505                	li	a0,1
     502:	770010ef          	jal	1c72 <exit>
    ASSERT(cnt > 0, "required spinlock registered");
     506:	05d00693          	li	a3,93
     50a:	00002617          	auipc	a2,0x2
     50e:	de660613          	addi	a2,a2,-538 # 22f0 <malloc+0xf4>
     512:	00002597          	auipc	a1,0x2
     516:	0e658593          	addi	a1,a1,230 # 25f8 <malloc+0x3fc>
     51a:	00002517          	auipc	a0,0x2
     51e:	e0e50513          	addi	a0,a0,-498 # 2328 <malloc+0x12c>
     522:	423010ef          	jal	2144 <printf>
     526:	4505                	li	a0,1
     528:	74a010ef          	jal	1c72 <exit>
    ASSERT(acq > 0, "required spinlock acquired during boot");
     52c:	05e00693          	li	a3,94
     530:	00002617          	auipc	a2,0x2
     534:	dc060613          	addi	a2,a2,-576 # 22f0 <malloc+0xf4>
     538:	00002597          	auipc	a1,0x2
     53c:	0e058593          	addi	a1,a1,224 # 2618 <malloc+0x41c>
     540:	00002517          	auipc	a0,0x2
     544:	de850513          	addi	a0,a0,-536 # 2328 <malloc+0x12c>
     548:	3fd010ef          	jal	2144 <printf>
     54c:	4505                	li	a0,1
     54e:	724010ef          	jal	1c72 <exit>
    ASSERT(stats_a[i].type == LOCK_TYPE_SPIN || stats_a[i].type == LOCK_TYPE_SLEEP,
     552:	06300693          	li	a3,99
     556:	00002617          	auipc	a2,0x2
     55a:	d9a60613          	addi	a2,a2,-614 # 22f0 <malloc+0xf4>
     55e:	00002597          	auipc	a1,0x2
     562:	0e258593          	addi	a1,a1,226 # 2640 <malloc+0x444>
     566:	00002517          	auipc	a0,0x2
     56a:	dc250513          	addi	a0,a0,-574 # 2328 <malloc+0x12c>
     56e:	3d7010ef          	jal	2144 <printf>
     572:	4505                	li	a0,1
     574:	6fe010ef          	jal	1c72 <exit>
    ASSERT(stats_a[i].name[0] != '\0', "non-empty lock name");
     578:	06500693          	li	a3,101
     57c:	00002617          	auipc	a2,0x2
     580:	d7460613          	addi	a2,a2,-652 # 22f0 <malloc+0xf4>
     584:	00002597          	auipc	a1,0x2
     588:	0cc58593          	addi	a1,a1,204 # 2650 <malloc+0x454>
     58c:	00002517          	auipc	a0,0x2
     590:	d9c50513          	addi	a0,a0,-612 # 2328 <malloc+0x12c>
     594:	3b1010ef          	jal	2144 <printf>
     598:	4505                	li	a0,1
     59a:	6d8010ef          	jal	1c72 <exit>

000000000000059e <test_sleeplock_registration>:
{
     59e:	715d                	addi	sp,sp,-80
     5a0:	e486                	sd	ra,72(sp)
     5a2:	e0a2                	sd	s0,64(sp)
     5a4:	fc26                	sd	s1,56(sp)
     5a6:	0880                	addi	s0,sp,80
  int n = lockstat(stats_a, MAX_LOCK_STATS);
     5a8:	20000593          	li	a1,512
     5ac:	0000c517          	auipc	a0,0xc
     5b0:	06450513          	addi	a0,a0,100 # c610 <stats_a>
     5b4:	7cc010ef          	jal	1d80 <lockstat>
  ASSERT(n > 0, "lockstat succeeds");
     5b8:	0ca05563          	blez	a0,682 <test_sleeplock_registration+0xe4>
     5bc:	84aa                	mv	s1,a0
  int buf_cnt = 0, ino_cnt = 0;
     5be:	fc042e23          	sw	zero,-36(s0)
     5c2:	fc042c23          	sw	zero,-40(s0)
  uint64 buf_acq = 0, ino_acq = 0;
     5c6:	fc043823          	sd	zero,-48(s0)
     5ca:	fc043423          	sd	zero,-56(s0)
  sum_by_name(stats_a, n, "buffer", LOCK_TYPE_SLEEP, &buf_cnt, &buf_acq, 0, 0, 0);
     5ce:	e002                	sd	zero,0(sp)
     5d0:	4881                	li	a7,0
     5d2:	4801                	li	a6,0
     5d4:	fd040793          	addi	a5,s0,-48
     5d8:	fdc40713          	addi	a4,s0,-36
     5dc:	4685                	li	a3,1
     5de:	00002617          	auipc	a2,0x2
     5e2:	0fa60613          	addi	a2,a2,250 # 26d8 <malloc+0x4dc>
     5e6:	85aa                	mv	a1,a0
     5e8:	0000c517          	auipc	a0,0xc
     5ec:	02850513          	addi	a0,a0,40 # c610 <stats_a>
     5f0:	c49ff0ef          	jal	238 <sum_by_name>
  sum_by_name(stats_a, n, "inode", LOCK_TYPE_SLEEP, &ino_cnt, &ino_acq, 0, 0, 0);
     5f4:	e002                	sd	zero,0(sp)
     5f6:	4881                	li	a7,0
     5f8:	4801                	li	a6,0
     5fa:	fc840793          	addi	a5,s0,-56
     5fe:	fd840713          	addi	a4,s0,-40
     602:	4685                	li	a3,1
     604:	00002617          	auipc	a2,0x2
     608:	0dc60613          	addi	a2,a2,220 # 26e0 <malloc+0x4e4>
     60c:	85a6                	mv	a1,s1
     60e:	0000c517          	auipc	a0,0xc
     612:	00250513          	addi	a0,a0,2 # c610 <stats_a>
     616:	c23ff0ef          	jal	238 <sum_by_name>
  print_lock_group(stats_a, n, "buffer", LOCK_TYPE_SLEEP);
     61a:	4685                	li	a3,1
     61c:	00002617          	auipc	a2,0x2
     620:	0bc60613          	addi	a2,a2,188 # 26d8 <malloc+0x4dc>
     624:	85a6                	mv	a1,s1
     626:	0000c517          	auipc	a0,0xc
     62a:	fea50513          	addi	a0,a0,-22 # c610 <stats_a>
     62e:	cd3ff0ef          	jal	300 <print_lock_group>
  print_lock_group(stats_a, n, "inode", LOCK_TYPE_SLEEP);
     632:	4685                	li	a3,1
     634:	00002617          	auipc	a2,0x2
     638:	0ac60613          	addi	a2,a2,172 # 26e0 <malloc+0x4e4>
     63c:	85a6                	mv	a1,s1
     63e:	0000c517          	auipc	a0,0xc
     642:	fd250513          	addi	a0,a0,-46 # c610 <stats_a>
     646:	cbbff0ef          	jal	300 <print_lock_group>
  ASSERT(buf_cnt >= 30, "all NBUF=30 buffer sleep-locks registered");
     64a:	fdc42703          	lw	a4,-36(s0)
     64e:	47f5                	li	a5,29
     650:	04e7dc63          	bge	a5,a4,6a8 <test_sleeplock_registration+0x10a>
  ASSERT(ino_cnt >= 50, "all NINODE=50 inode sleep-locks registered");
     654:	fd842703          	lw	a4,-40(s0)
     658:	03100793          	li	a5,49
     65c:	06e7d963          	bge	a5,a4,6ce <test_sleeplock_registration+0x130>
  ASSERT(buf_acq > 0, "buffer sleep-locks acquired during boot");
     660:	fd043783          	ld	a5,-48(s0)
     664:	cbc1                	beqz	a5,6f4 <test_sleeplock_registration+0x156>
  ASSERT(ino_acq > 0, "inode sleep-locks acquired during boot");
     666:	fc843783          	ld	a5,-56(s0)
     66a:	cbc5                	beqz	a5,71a <test_sleeplock_registration+0x17c>
  printf("[TC-002] PASS: Sleep-lock instrumentation and LOCK_TYPE_SLEEP differentiation verified.\n");
     66c:	00002517          	auipc	a0,0x2
     670:	12c50513          	addi	a0,a0,300 # 2798 <malloc+0x59c>
     674:	2d1010ef          	jal	2144 <printf>
}
     678:	60a6                	ld	ra,72(sp)
     67a:	6406                	ld	s0,64(sp)
     67c:	74e2                	ld	s1,56(sp)
     67e:	6161                	addi	sp,sp,80
     680:	8082                	ret
  ASSERT(n > 0, "lockstat succeeds");
     682:	06f00693          	li	a3,111
     686:	00002617          	auipc	a2,0x2
     68a:	c6a60613          	addi	a2,a2,-918 # 22f0 <malloc+0xf4>
     68e:	00002597          	auipc	a1,0x2
     692:	03258593          	addi	a1,a1,50 # 26c0 <malloc+0x4c4>
     696:	00002517          	auipc	a0,0x2
     69a:	c9250513          	addi	a0,a0,-878 # 2328 <malloc+0x12c>
     69e:	2a7010ef          	jal	2144 <printf>
     6a2:	4505                	li	a0,1
     6a4:	5ce010ef          	jal	1c72 <exit>
  ASSERT(buf_cnt >= 30, "all NBUF=30 buffer sleep-locks registered");
     6a8:	07900693          	li	a3,121
     6ac:	00002617          	auipc	a2,0x2
     6b0:	c4460613          	addi	a2,a2,-956 # 22f0 <malloc+0xf4>
     6b4:	00002597          	auipc	a1,0x2
     6b8:	03458593          	addi	a1,a1,52 # 26e8 <malloc+0x4ec>
     6bc:	00002517          	auipc	a0,0x2
     6c0:	c6c50513          	addi	a0,a0,-916 # 2328 <malloc+0x12c>
     6c4:	281010ef          	jal	2144 <printf>
     6c8:	4505                	li	a0,1
     6ca:	5a8010ef          	jal	1c72 <exit>
  ASSERT(ino_cnt >= 50, "all NINODE=50 inode sleep-locks registered");
     6ce:	07a00693          	li	a3,122
     6d2:	00002617          	auipc	a2,0x2
     6d6:	c1e60613          	addi	a2,a2,-994 # 22f0 <malloc+0xf4>
     6da:	00002597          	auipc	a1,0x2
     6de:	03e58593          	addi	a1,a1,62 # 2718 <malloc+0x51c>
     6e2:	00002517          	auipc	a0,0x2
     6e6:	c4650513          	addi	a0,a0,-954 # 2328 <malloc+0x12c>
     6ea:	25b010ef          	jal	2144 <printf>
     6ee:	4505                	li	a0,1
     6f0:	582010ef          	jal	1c72 <exit>
  ASSERT(buf_acq > 0, "buffer sleep-locks acquired during boot");
     6f4:	07b00693          	li	a3,123
     6f8:	00002617          	auipc	a2,0x2
     6fc:	bf860613          	addi	a2,a2,-1032 # 22f0 <malloc+0xf4>
     700:	00002597          	auipc	a1,0x2
     704:	04858593          	addi	a1,a1,72 # 2748 <malloc+0x54c>
     708:	00002517          	auipc	a0,0x2
     70c:	c2050513          	addi	a0,a0,-992 # 2328 <malloc+0x12c>
     710:	235010ef          	jal	2144 <printf>
     714:	4505                	li	a0,1
     716:	55c010ef          	jal	1c72 <exit>
  ASSERT(ino_acq > 0, "inode sleep-locks acquired during boot");
     71a:	07c00693          	li	a3,124
     71e:	00002617          	auipc	a2,0x2
     722:	bd260613          	addi	a2,a2,-1070 # 22f0 <malloc+0xf4>
     726:	00002597          	auipc	a1,0x2
     72a:	04a58593          	addi	a1,a1,74 # 2770 <malloc+0x574>
     72e:	00002517          	auipc	a0,0x2
     732:	bfa50513          	addi	a0,a0,-1030 # 2328 <malloc+0x12c>
     736:	20f010ef          	jal	2144 <printf>
     73a:	4505                	li	a0,1
     73c:	536010ef          	jal	1c72 <exit>

0000000000000740 <test_spinlock_acq_and_hold>:
{
     740:	7131                	addi	sp,sp,-192
     742:	fd06                	sd	ra,184(sp)
     744:	f922                	sd	s0,176(sp)
     746:	f526                	sd	s1,168(sp)
     748:	f14a                	sd	s2,160(sp)
     74a:	ed4e                	sd	s3,152(sp)
     74c:	e952                	sd	s4,144(sp)
     74e:	e556                	sd	s5,136(sp)
     750:	0180                	addi	s0,sp,192
  int n1 = lockstat(stats_a, MAX_LOCK_STATS);
     752:	20000593          	li	a1,512
     756:	0000c517          	auipc	a0,0xc
     75a:	eba50513          	addi	a0,a0,-326 # c610 <stats_a>
     75e:	622010ef          	jal	1d80 <lockstat>
  ASSERT(n1 > 0, "before snapshot");
     762:	18a05563          	blez	a0,8ec <test_spinlock_acq_and_hold+0x1ac>
     766:	84aa                	mv	s1,a0
  uint64 b_kmem_acq = 0, b_proc_acq = 0, b_tot_acq = 0, b_tot_spins = 0, b_tot_wait = 0, b_tot_hold = 0;
     768:	fa043c23          	sd	zero,-72(s0)
     76c:	fa043823          	sd	zero,-80(s0)
  sum_by_name(stats_a, n1, "kmem", LOCK_TYPE_SPIN, 0, &b_kmem_acq, 0, 0, 0);
     770:	e002                	sd	zero,0(sp)
     772:	4881                	li	a7,0
     774:	4801                	li	a6,0
     776:	fb840793          	addi	a5,s0,-72
     77a:	4701                	li	a4,0
     77c:	4681                	li	a3,0
     77e:	00002617          	auipc	a2,0x2
     782:	08a60613          	addi	a2,a2,138 # 2808 <malloc+0x60c>
     786:	85aa                	mv	a1,a0
     788:	0000c517          	auipc	a0,0xc
     78c:	e8850513          	addi	a0,a0,-376 # c610 <stats_a>
     790:	aa9ff0ef          	jal	238 <sum_by_name>
  sum_by_name(stats_a, n1, "proc", LOCK_TYPE_SPIN, 0, &b_proc_acq, 0, 0, 0);
     794:	e002                	sd	zero,0(sp)
     796:	4881                	li	a7,0
     798:	4801                	li	a6,0
     79a:	fb040793          	addi	a5,s0,-80
     79e:	4701                	li	a4,0
     7a0:	4681                	li	a3,0
     7a2:	00002617          	auipc	a2,0x2
     7a6:	06e60613          	addi	a2,a2,110 # 2810 <malloc+0x614>
     7aa:	85a6                	mv	a1,s1
     7ac:	0000c517          	auipc	a0,0xc
     7b0:	e6450513          	addi	a0,a0,-412 # c610 <stats_a>
     7b4:	a85ff0ef          	jal	238 <sum_by_name>
  sum_all(stats_a, n1, &b_tot_acq, &b_tot_spins, &b_tot_wait, &b_tot_hold);
     7b8:	f9040793          	addi	a5,s0,-112
     7bc:	f9840713          	addi	a4,s0,-104
     7c0:	fa040693          	addi	a3,s0,-96
     7c4:	fa840613          	addi	a2,s0,-88
     7c8:	85a6                	mv	a1,s1
     7ca:	0000c517          	auipc	a0,0xc
     7ce:	e4650513          	addi	a0,a0,-442 # c610 <stats_a>
     7d2:	82fff0ef          	jal	0 <sum_all>
  for (int i = 0; i < 10; i++) {
     7d6:	4481                	li	s1,0
    char *p = sbrk(4096);
     7d8:	6985                	lui	s3,0x1
    ASSERT(p != (char *)-1, "sbrk(4096) succeeds");
     7da:	597d                	li	s2,-1
    ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");
     7dc:	7afd                	lui	s5,0xfffff
  for (int i = 0; i < 10; i++) {
     7de:	4a29                	li	s4,10
    char *p = sbrk(4096);
     7e0:	854e                	mv	a0,s3
     7e2:	45c010ef          	jal	1c3e <sbrk>
    ASSERT(p != (char *)-1, "sbrk(4096) succeeds");
     7e6:	13250663          	beq	a0,s2,912 <test_spinlock_acq_and_hold+0x1d2>
    p[0] = (char)i;
     7ea:	00950023          	sb	s1,0(a0)
    ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");
     7ee:	8556                	mv	a0,s5
     7f0:	44e010ef          	jal	1c3e <sbrk>
     7f4:	15250263          	beq	a0,s2,938 <test_spinlock_acq_and_hold+0x1f8>
  for (int i = 0; i < 10; i++) {
     7f8:	2485                	addiw	s1,s1,1
     7fa:	ff4493e3          	bne	s1,s4,7e0 <test_spinlock_acq_and_hold+0xa0>
     7fe:	4499                	li	s1,6
    wait(&st);
     800:	f5c40913          	addi	s2,s0,-164
    int pid = fork();
     804:	466010ef          	jal	1c6a <fork>
    ASSERT(pid >= 0, "fork child");
     808:	14054b63          	bltz	a0,95e <test_spinlock_acq_and_hold+0x21e>
    if (pid == 0)
     80c:	16050c63          	beqz	a0,984 <test_spinlock_acq_and_hold+0x244>
    int st = 0;
     810:	f4042e23          	sw	zero,-164(s0)
    wait(&st);
     814:	854a                	mv	a0,s2
     816:	464010ef          	jal	1c7a <wait>
    ASSERT(st == 0, "child exited cleanly");
     81a:	f5c42783          	lw	a5,-164(s0)
     81e:	16079563          	bnez	a5,988 <test_spinlock_acq_and_hold+0x248>
  for (int i = 0; i < 6; i++) {
     822:	34fd                	addiw	s1,s1,-1
     824:	f0e5                	bnez	s1,804 <test_spinlock_acq_and_hold+0xc4>
  int n2 = lockstat(stats_b, MAX_LOCK_STATS);
     826:	20000593          	li	a1,512
     82a:	00004517          	auipc	a0,0x4
     82e:	de650513          	addi	a0,a0,-538 # 4610 <stats_b>
     832:	54e010ef          	jal	1d80 <lockstat>
     836:	84aa                	mv	s1,a0
  ASSERT(n2 > 0, "after snapshot");
     838:	16a05b63          	blez	a0,9ae <test_spinlock_acq_and_hold+0x26e>
  uint64 a_kmem_acq = 0, a_proc_acq = 0, a_tot_acq = 0, a_tot_spins = 0, a_tot_wait = 0, a_tot_hold = 0;
     83c:	f8043423          	sd	zero,-120(s0)
     840:	f8043023          	sd	zero,-128(s0)
  sum_by_name(stats_b, n2, "kmem", LOCK_TYPE_SPIN, 0, &a_kmem_acq, 0, 0, 0);
     844:	e002                	sd	zero,0(sp)
     846:	4881                	li	a7,0
     848:	4801                	li	a6,0
     84a:	f8840793          	addi	a5,s0,-120
     84e:	4701                	li	a4,0
     850:	4681                	li	a3,0
     852:	00002617          	auipc	a2,0x2
     856:	fb660613          	addi	a2,a2,-74 # 2808 <malloc+0x60c>
     85a:	85aa                	mv	a1,a0
     85c:	00004517          	auipc	a0,0x4
     860:	db450513          	addi	a0,a0,-588 # 4610 <stats_b>
     864:	9d5ff0ef          	jal	238 <sum_by_name>
  sum_by_name(stats_b, n2, "proc", LOCK_TYPE_SPIN, 0, &a_proc_acq, 0, 0, 0);
     868:	e002                	sd	zero,0(sp)
     86a:	4881                	li	a7,0
     86c:	4801                	li	a6,0
     86e:	f8040793          	addi	a5,s0,-128
     872:	4701                	li	a4,0
     874:	4681                	li	a3,0
     876:	00002617          	auipc	a2,0x2
     87a:	f9a60613          	addi	a2,a2,-102 # 2810 <malloc+0x614>
     87e:	85a6                	mv	a1,s1
     880:	00004517          	auipc	a0,0x4
     884:	d9050513          	addi	a0,a0,-624 # 4610 <stats_b>
     888:	9b1ff0ef          	jal	238 <sum_by_name>
  sum_all(stats_b, n2, &a_tot_acq, &a_tot_spins, &a_tot_wait, &a_tot_hold);
     88c:	f6040793          	addi	a5,s0,-160
     890:	f6840713          	addi	a4,s0,-152
     894:	f7040693          	addi	a3,s0,-144
     898:	f7840613          	addi	a2,s0,-136
     89c:	85a6                	mv	a1,s1
     89e:	00004517          	auipc	a0,0x4
     8a2:	d7250513          	addi	a0,a0,-654 # 4610 <stats_b>
     8a6:	f5aff0ef          	jal	0 <sum_all>
  ASSERT(a_kmem_acq > b_kmem_acq, "kmem acq_count increased");
     8aa:	f8843703          	ld	a4,-120(s0)
     8ae:	fb843783          	ld	a5,-72(s0)
     8b2:	12e7f163          	bgeu	a5,a4,9d4 <test_spinlock_acq_and_hold+0x294>
  ASSERT(a_proc_acq > b_proc_acq, "proc acq_count increased");
     8b6:	f8043703          	ld	a4,-128(s0)
     8ba:	fb043783          	ld	a5,-80(s0)
     8be:	12e7fe63          	bgeu	a5,a4,9fa <test_spinlock_acq_and_hold+0x2ba>
  ASSERT(a_tot_hold > b_tot_hold, "total hold_cycles strictly increased");
     8c2:	f6043703          	ld	a4,-160(s0)
     8c6:	f9043783          	ld	a5,-112(s0)
     8ca:	14e7fb63          	bgeu	a5,a4,a20 <test_spinlock_acq_and_hold+0x2e0>
  printf("[TC-003] PASS: Spinlock acq_count and hold_cycles advanced under kernel activity.\n");
     8ce:	00002517          	auipc	a0,0x2
     8d2:	01a50513          	addi	a0,a0,26 # 28e8 <malloc+0x6ec>
     8d6:	06f010ef          	jal	2144 <printf>
}
     8da:	70ea                	ld	ra,184(sp)
     8dc:	744a                	ld	s0,176(sp)
     8de:	74aa                	ld	s1,168(sp)
     8e0:	790a                	ld	s2,160(sp)
     8e2:	69ea                	ld	s3,152(sp)
     8e4:	6a4a                	ld	s4,144(sp)
     8e6:	6aaa                	ld	s5,136(sp)
     8e8:	6129                	addi	sp,sp,192
     8ea:	8082                	ret
  ASSERT(n1 > 0, "before snapshot");
     8ec:	08500693          	li	a3,133
     8f0:	00002617          	auipc	a2,0x2
     8f4:	a0060613          	addi	a2,a2,-1536 # 22f0 <malloc+0xf4>
     8f8:	00002597          	auipc	a1,0x2
     8fc:	f0058593          	addi	a1,a1,-256 # 27f8 <malloc+0x5fc>
     900:	00002517          	auipc	a0,0x2
     904:	a2850513          	addi	a0,a0,-1496 # 2328 <malloc+0x12c>
     908:	03d010ef          	jal	2144 <printf>
     90c:	4505                	li	a0,1
     90e:	364010ef          	jal	1c72 <exit>
    ASSERT(p != (char *)-1, "sbrk(4096) succeeds");
     912:	08e00693          	li	a3,142
     916:	00002617          	auipc	a2,0x2
     91a:	9da60613          	addi	a2,a2,-1574 # 22f0 <malloc+0xf4>
     91e:	00002597          	auipc	a1,0x2
     922:	efa58593          	addi	a1,a1,-262 # 2818 <malloc+0x61c>
     926:	00002517          	auipc	a0,0x2
     92a:	a0250513          	addi	a0,a0,-1534 # 2328 <malloc+0x12c>
     92e:	017010ef          	jal	2144 <printf>
     932:	4505                	li	a0,1
     934:	33e010ef          	jal	1c72 <exit>
    ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");
     938:	09000693          	li	a3,144
     93c:	00002617          	auipc	a2,0x2
     940:	9b460613          	addi	a2,a2,-1612 # 22f0 <malloc+0xf4>
     944:	00002597          	auipc	a1,0x2
     948:	eec58593          	addi	a1,a1,-276 # 2830 <malloc+0x634>
     94c:	00002517          	auipc	a0,0x2
     950:	9dc50513          	addi	a0,a0,-1572 # 2328 <malloc+0x12c>
     954:	7f0010ef          	jal	2144 <printf>
     958:	4505                	li	a0,1
     95a:	318010ef          	jal	1c72 <exit>
    ASSERT(pid >= 0, "fork child");
     95e:	09500693          	li	a3,149
     962:	00002617          	auipc	a2,0x2
     966:	98e60613          	addi	a2,a2,-1650 # 22f0 <malloc+0xf4>
     96a:	00002597          	auipc	a1,0x2
     96e:	ede58593          	addi	a1,a1,-290 # 2848 <malloc+0x64c>
     972:	00002517          	auipc	a0,0x2
     976:	9b650513          	addi	a0,a0,-1610 # 2328 <malloc+0x12c>
     97a:	7ca010ef          	jal	2144 <printf>
     97e:	4505                	li	a0,1
     980:	2f2010ef          	jal	1c72 <exit>
      exit(0);
     984:	2ee010ef          	jal	1c72 <exit>
    ASSERT(st == 0, "child exited cleanly");
     988:	09a00693          	li	a3,154
     98c:	00002617          	auipc	a2,0x2
     990:	96460613          	addi	a2,a2,-1692 # 22f0 <malloc+0xf4>
     994:	00002597          	auipc	a1,0x2
     998:	ec458593          	addi	a1,a1,-316 # 2858 <malloc+0x65c>
     99c:	00002517          	auipc	a0,0x2
     9a0:	98c50513          	addi	a0,a0,-1652 # 2328 <malloc+0x12c>
     9a4:	7a0010ef          	jal	2144 <printf>
     9a8:	4505                	li	a0,1
     9aa:	2c8010ef          	jal	1c72 <exit>
  ASSERT(n2 > 0, "after snapshot");
     9ae:	09e00693          	li	a3,158
     9b2:	00002617          	auipc	a2,0x2
     9b6:	93e60613          	addi	a2,a2,-1730 # 22f0 <malloc+0xf4>
     9ba:	00002597          	auipc	a1,0x2
     9be:	eb658593          	addi	a1,a1,-330 # 2870 <malloc+0x674>
     9c2:	00002517          	auipc	a0,0x2
     9c6:	96650513          	addi	a0,a0,-1690 # 2328 <malloc+0x12c>
     9ca:	77a010ef          	jal	2144 <printf>
     9ce:	4505                	li	a0,1
     9d0:	2a2010ef          	jal	1c72 <exit>
  ASSERT(a_kmem_acq > b_kmem_acq, "kmem acq_count increased");
     9d4:	0a500693          	li	a3,165
     9d8:	00002617          	auipc	a2,0x2
     9dc:	91860613          	addi	a2,a2,-1768 # 22f0 <malloc+0xf4>
     9e0:	00002597          	auipc	a1,0x2
     9e4:	ea058593          	addi	a1,a1,-352 # 2880 <malloc+0x684>
     9e8:	00002517          	auipc	a0,0x2
     9ec:	94050513          	addi	a0,a0,-1728 # 2328 <malloc+0x12c>
     9f0:	754010ef          	jal	2144 <printf>
     9f4:	4505                	li	a0,1
     9f6:	27c010ef          	jal	1c72 <exit>
  ASSERT(a_proc_acq > b_proc_acq, "proc acq_count increased");
     9fa:	0a600693          	li	a3,166
     9fe:	00002617          	auipc	a2,0x2
     a02:	8f260613          	addi	a2,a2,-1806 # 22f0 <malloc+0xf4>
     a06:	00002597          	auipc	a1,0x2
     a0a:	e9a58593          	addi	a1,a1,-358 # 28a0 <malloc+0x6a4>
     a0e:	00002517          	auipc	a0,0x2
     a12:	91a50513          	addi	a0,a0,-1766 # 2328 <malloc+0x12c>
     a16:	72e010ef          	jal	2144 <printf>
     a1a:	4505                	li	a0,1
     a1c:	256010ef          	jal	1c72 <exit>
  ASSERT(a_tot_hold > b_tot_hold, "total hold_cycles strictly increased");
     a20:	0a700693          	li	a3,167
     a24:	00002617          	auipc	a2,0x2
     a28:	8cc60613          	addi	a2,a2,-1844 # 22f0 <malloc+0xf4>
     a2c:	00002597          	auipc	a1,0x2
     a30:	e9458593          	addi	a1,a1,-364 # 28c0 <malloc+0x6c4>
     a34:	00002517          	auipc	a0,0x2
     a38:	8f450513          	addi	a0,a0,-1804 # 2328 <malloc+0x12c>
     a3c:	708010ef          	jal	2144 <printf>
     a40:	4505                	li	a0,1
     a42:	230010ef          	jal	1c72 <exit>

0000000000000a46 <test_sleeplock_acq_and_hold>:
{
     a46:	7119                	addi	sp,sp,-128
     a48:	fc86                	sd	ra,120(sp)
     a4a:	f8a2                	sd	s0,112(sp)
     a4c:	f4a6                	sd	s1,104(sp)
     a4e:	f0ca                	sd	s2,96(sp)
     a50:	ecce                	sd	s3,88(sp)
     a52:	e8d2                	sd	s4,80(sp)
     a54:	0100                	addi	s0,sp,128
  int n1 = lockstat(stats_a, MAX_LOCK_STATS);
     a56:	20000593          	li	a1,512
     a5a:	0000c517          	auipc	a0,0xc
     a5e:	bb650513          	addi	a0,a0,-1098 # c610 <stats_a>
     a62:	31e010ef          	jal	1d80 <lockstat>
  ASSERT(n1 > 0, "before snapshot");
     a66:	1aa05f63          	blez	a0,c24 <test_sleeplock_acq_and_hold+0x1de>
     a6a:	84aa                	mv	s1,a0
  uint64 b_buf_acq = 0, b_buf_hold = 0, b_ino_acq = 0, b_ino_hold = 0;
     a6c:	fc043423          	sd	zero,-56(s0)
     a70:	fc043023          	sd	zero,-64(s0)
     a74:	fa043c23          	sd	zero,-72(s0)
     a78:	fa043823          	sd	zero,-80(s0)
  sum_by_name(stats_a, n1, "buffer", LOCK_TYPE_SLEEP, 0, &b_buf_acq, 0, 0, &b_buf_hold);
     a7c:	fc040793          	addi	a5,s0,-64
     a80:	e03e                	sd	a5,0(sp)
     a82:	4881                	li	a7,0
     a84:	4801                	li	a6,0
     a86:	fc840793          	addi	a5,s0,-56
     a8a:	4701                	li	a4,0
     a8c:	4685                	li	a3,1
     a8e:	00002617          	auipc	a2,0x2
     a92:	c4a60613          	addi	a2,a2,-950 # 26d8 <malloc+0x4dc>
     a96:	85aa                	mv	a1,a0
     a98:	0000c517          	auipc	a0,0xc
     a9c:	b7850513          	addi	a0,a0,-1160 # c610 <stats_a>
     aa0:	f98ff0ef          	jal	238 <sum_by_name>
  sum_by_name(stats_a, n1, "inode", LOCK_TYPE_SLEEP, 0, &b_ino_acq, 0, 0, &b_ino_hold);
     aa4:	fb040793          	addi	a5,s0,-80
     aa8:	e03e                	sd	a5,0(sp)
     aaa:	4881                	li	a7,0
     aac:	4801                	li	a6,0
     aae:	fb840793          	addi	a5,s0,-72
     ab2:	4701                	li	a4,0
     ab4:	4685                	li	a3,1
     ab6:	00002617          	auipc	a2,0x2
     aba:	c2a60613          	addi	a2,a2,-982 # 26e0 <malloc+0x4e4>
     abe:	85a6                	mv	a1,s1
     ac0:	0000c517          	auipc	a0,0xc
     ac4:	b5050513          	addi	a0,a0,-1200 # c610 <stats_a>
     ac8:	f70ff0ef          	jal	238 <sum_by_name>
  int fd = open("ls_io.tmp", O_CREATE | O_RDWR);
     acc:	20200593          	li	a1,514
     ad0:	00002517          	auipc	a0,0x2
     ad4:	e7050513          	addi	a0,a0,-400 # 2940 <malloc+0x744>
     ad8:	1da010ef          	jal	1cb2 <open>
     adc:	89aa                	mv	s3,a0
  ASSERT(fd >= 0, "create ls_io.tmp");
     ade:	16054663          	bltz	a0,c4a <test_sleeplock_acq_and_hold+0x204>
  memset(io_buf, 'L', sizeof(io_buf));
     ae2:	40000613          	li	a2,1024
     ae6:	04c00593          	li	a1,76
     aea:	00003517          	auipc	a0,0x3
     aee:	52650513          	addi	a0,a0,1318 # 4010 <io_buf>
     af2:	757000ef          	jal	1a48 <memset>
     af6:	44c1                	li	s1,16
    ASSERT(write(fd, io_buf, sizeof(io_buf)) == sizeof(io_buf), "write block");
     af8:	40000913          	li	s2,1024
     afc:	00003a17          	auipc	s4,0x3
     b00:	514a0a13          	addi	s4,s4,1300 # 4010 <io_buf>
     b04:	864a                	mv	a2,s2
     b06:	85d2                	mv	a1,s4
     b08:	854e                	mv	a0,s3
     b0a:	188010ef          	jal	1c92 <write>
     b0e:	17251163          	bne	a0,s2,c70 <test_sleeplock_acq_and_hold+0x22a>
  for (int i = 0; i < 16; i++)
     b12:	34fd                	addiw	s1,s1,-1
     b14:	f8e5                	bnez	s1,b04 <test_sleeplock_acq_and_hold+0xbe>
  close(fd);
     b16:	854e                	mv	a0,s3
     b18:	182010ef          	jal	1c9a <close>
  fd = open("ls_io.tmp", O_RDONLY);
     b1c:	4581                	li	a1,0
     b1e:	00002517          	auipc	a0,0x2
     b22:	e2250513          	addi	a0,a0,-478 # 2940 <malloc+0x744>
     b26:	18c010ef          	jal	1cb2 <open>
     b2a:	89aa                	mv	s3,a0
  ASSERT(fd >= 0, "reopen ls_io.tmp");
     b2c:	44c1                	li	s1,16
    ASSERT(read(fd, io_buf, sizeof(io_buf)) == sizeof(io_buf), "read block");
     b2e:	40000913          	li	s2,1024
     b32:	00003a17          	auipc	s4,0x3
     b36:	4dea0a13          	addi	s4,s4,1246 # 4010 <io_buf>
  ASSERT(fd >= 0, "reopen ls_io.tmp");
     b3a:	14054e63          	bltz	a0,c96 <test_sleeplock_acq_and_hold+0x250>
    ASSERT(read(fd, io_buf, sizeof(io_buf)) == sizeof(io_buf), "read block");
     b3e:	864a                	mv	a2,s2
     b40:	85d2                	mv	a1,s4
     b42:	854e                	mv	a0,s3
     b44:	146010ef          	jal	1c8a <read>
     b48:	17251a63          	bne	a0,s2,cbc <test_sleeplock_acq_and_hold+0x276>
  for (int i = 0; i < 16; i++)
     b4c:	34fd                	addiw	s1,s1,-1
     b4e:	f8e5                	bnez	s1,b3e <test_sleeplock_acq_and_hold+0xf8>
  close(fd);
     b50:	854e                	mv	a0,s3
     b52:	148010ef          	jal	1c9a <close>
  unlink("ls_io.tmp");
     b56:	00002517          	auipc	a0,0x2
     b5a:	dea50513          	addi	a0,a0,-534 # 2940 <malloc+0x744>
     b5e:	164010ef          	jal	1cc2 <unlink>
  int n2 = lockstat(stats_b, MAX_LOCK_STATS);
     b62:	20000593          	li	a1,512
     b66:	00004517          	auipc	a0,0x4
     b6a:	aaa50513          	addi	a0,a0,-1366 # 4610 <stats_b>
     b6e:	212010ef          	jal	1d80 <lockstat>
     b72:	84aa                	mv	s1,a0
  ASSERT(n2 > 0, "after snapshot");
     b74:	16a05763          	blez	a0,ce2 <test_sleeplock_acq_and_hold+0x29c>
  uint64 a_buf_acq = 0, a_buf_hold = 0, a_ino_acq = 0, a_ino_hold = 0;
     b78:	fa043423          	sd	zero,-88(s0)
     b7c:	fa043023          	sd	zero,-96(s0)
     b80:	f8043c23          	sd	zero,-104(s0)
     b84:	f8043823          	sd	zero,-112(s0)
  sum_by_name(stats_b, n2, "buffer", LOCK_TYPE_SLEEP, 0, &a_buf_acq, 0, 0, &a_buf_hold);
     b88:	fa040793          	addi	a5,s0,-96
     b8c:	e03e                	sd	a5,0(sp)
     b8e:	4881                	li	a7,0
     b90:	4801                	li	a6,0
     b92:	fa840793          	addi	a5,s0,-88
     b96:	4701                	li	a4,0
     b98:	4685                	li	a3,1
     b9a:	00002617          	auipc	a2,0x2
     b9e:	b3e60613          	addi	a2,a2,-1218 # 26d8 <malloc+0x4dc>
     ba2:	85aa                	mv	a1,a0
     ba4:	00004517          	auipc	a0,0x4
     ba8:	a6c50513          	addi	a0,a0,-1428 # 4610 <stats_b>
     bac:	e8cff0ef          	jal	238 <sum_by_name>
  sum_by_name(stats_b, n2, "inode", LOCK_TYPE_SLEEP, 0, &a_ino_acq, 0, 0, &a_ino_hold);
     bb0:	f9040793          	addi	a5,s0,-112
     bb4:	e03e                	sd	a5,0(sp)
     bb6:	4881                	li	a7,0
     bb8:	4801                	li	a6,0
     bba:	f9840793          	addi	a5,s0,-104
     bbe:	4701                	li	a4,0
     bc0:	4685                	li	a3,1
     bc2:	00002617          	auipc	a2,0x2
     bc6:	b1e60613          	addi	a2,a2,-1250 # 26e0 <malloc+0x4e4>
     bca:	85a6                	mv	a1,s1
     bcc:	00004517          	auipc	a0,0x4
     bd0:	a4450513          	addi	a0,a0,-1468 # 4610 <stats_b>
     bd4:	e64ff0ef          	jal	238 <sum_by_name>
  ASSERT(a_buf_acq > b_buf_acq, "buffer sleep-lock acq_count increased");
     bd8:	fa843703          	ld	a4,-88(s0)
     bdc:	fc843783          	ld	a5,-56(s0)
     be0:	12e7f463          	bgeu	a5,a4,d08 <test_sleeplock_acq_and_hold+0x2c2>
  ASSERT(a_ino_acq > b_ino_acq, "inode sleep-lock acq_count increased");
     be4:	f9843703          	ld	a4,-104(s0)
     be8:	fb843783          	ld	a5,-72(s0)
     bec:	14e7f163          	bgeu	a5,a4,d2e <test_sleeplock_acq_and_hold+0x2e8>
  ASSERT((a_buf_hold + a_ino_hold) > (b_buf_hold + b_ino_hold),
     bf0:	fa043703          	ld	a4,-96(s0)
     bf4:	f9043783          	ld	a5,-112(s0)
     bf8:	973e                	add	a4,a4,a5
     bfa:	fc043783          	ld	a5,-64(s0)
     bfe:	fb043683          	ld	a3,-80(s0)
     c02:	97b6                	add	a5,a5,a3
     c04:	14e7f863          	bgeu	a5,a4,d54 <test_sleeplock_acq_and_hold+0x30e>
  printf("[TC-004] PASS: Sleep-lock acq_count and hold_cycles advanced under file I/O.\n");
     c08:	00002517          	auipc	a0,0x2
     c0c:	e1050513          	addi	a0,a0,-496 # 2a18 <malloc+0x81c>
     c10:	534010ef          	jal	2144 <printf>
}
     c14:	70e6                	ld	ra,120(sp)
     c16:	7446                	ld	s0,112(sp)
     c18:	74a6                	ld	s1,104(sp)
     c1a:	7906                	ld	s2,96(sp)
     c1c:	69e6                	ld	s3,88(sp)
     c1e:	6a46                	ld	s4,80(sp)
     c20:	6109                	addi	sp,sp,128
     c22:	8082                	ret
  ASSERT(n1 > 0, "before snapshot");
     c24:	0b000693          	li	a3,176
     c28:	00001617          	auipc	a2,0x1
     c2c:	6c860613          	addi	a2,a2,1736 # 22f0 <malloc+0xf4>
     c30:	00002597          	auipc	a1,0x2
     c34:	bc858593          	addi	a1,a1,-1080 # 27f8 <malloc+0x5fc>
     c38:	00001517          	auipc	a0,0x1
     c3c:	6f050513          	addi	a0,a0,1776 # 2328 <malloc+0x12c>
     c40:	504010ef          	jal	2144 <printf>
     c44:	4505                	li	a0,1
     c46:	02c010ef          	jal	1c72 <exit>
  ASSERT(fd >= 0, "create ls_io.tmp");
     c4a:	0b700693          	li	a3,183
     c4e:	00001617          	auipc	a2,0x1
     c52:	6a260613          	addi	a2,a2,1698 # 22f0 <malloc+0xf4>
     c56:	00002597          	auipc	a1,0x2
     c5a:	cfa58593          	addi	a1,a1,-774 # 2950 <malloc+0x754>
     c5e:	00001517          	auipc	a0,0x1
     c62:	6ca50513          	addi	a0,a0,1738 # 2328 <malloc+0x12c>
     c66:	4de010ef          	jal	2144 <printf>
     c6a:	4505                	li	a0,1
     c6c:	006010ef          	jal	1c72 <exit>
    ASSERT(write(fd, io_buf, sizeof(io_buf)) == sizeof(io_buf), "write block");
     c70:	0ba00693          	li	a3,186
     c74:	00001617          	auipc	a2,0x1
     c78:	67c60613          	addi	a2,a2,1660 # 22f0 <malloc+0xf4>
     c7c:	00002597          	auipc	a1,0x2
     c80:	cec58593          	addi	a1,a1,-788 # 2968 <malloc+0x76c>
     c84:	00001517          	auipc	a0,0x1
     c88:	6a450513          	addi	a0,a0,1700 # 2328 <malloc+0x12c>
     c8c:	4b8010ef          	jal	2144 <printf>
     c90:	4505                	li	a0,1
     c92:	7e1000ef          	jal	1c72 <exit>
  ASSERT(fd >= 0, "reopen ls_io.tmp");
     c96:	0be00693          	li	a3,190
     c9a:	00001617          	auipc	a2,0x1
     c9e:	65660613          	addi	a2,a2,1622 # 22f0 <malloc+0xf4>
     ca2:	00002597          	auipc	a1,0x2
     ca6:	cd658593          	addi	a1,a1,-810 # 2978 <malloc+0x77c>
     caa:	00001517          	auipc	a0,0x1
     cae:	67e50513          	addi	a0,a0,1662 # 2328 <malloc+0x12c>
     cb2:	492010ef          	jal	2144 <printf>
     cb6:	4505                	li	a0,1
     cb8:	7bb000ef          	jal	1c72 <exit>
    ASSERT(read(fd, io_buf, sizeof(io_buf)) == sizeof(io_buf), "read block");
     cbc:	0c000693          	li	a3,192
     cc0:	00001617          	auipc	a2,0x1
     cc4:	63060613          	addi	a2,a2,1584 # 22f0 <malloc+0xf4>
     cc8:	00002597          	auipc	a1,0x2
     ccc:	cc858593          	addi	a1,a1,-824 # 2990 <malloc+0x794>
     cd0:	00001517          	auipc	a0,0x1
     cd4:	65850513          	addi	a0,a0,1624 # 2328 <malloc+0x12c>
     cd8:	46c010ef          	jal	2144 <printf>
     cdc:	4505                	li	a0,1
     cde:	795000ef          	jal	1c72 <exit>
  ASSERT(n2 > 0, "after snapshot");
     ce2:	0c500693          	li	a3,197
     ce6:	00001617          	auipc	a2,0x1
     cea:	60a60613          	addi	a2,a2,1546 # 22f0 <malloc+0xf4>
     cee:	00002597          	auipc	a1,0x2
     cf2:	b8258593          	addi	a1,a1,-1150 # 2870 <malloc+0x674>
     cf6:	00001517          	auipc	a0,0x1
     cfa:	63250513          	addi	a0,a0,1586 # 2328 <malloc+0x12c>
     cfe:	446010ef          	jal	2144 <printf>
     d02:	4505                	li	a0,1
     d04:	76f000ef          	jal	1c72 <exit>
  ASSERT(a_buf_acq > b_buf_acq, "buffer sleep-lock acq_count increased");
     d08:	0cb00693          	li	a3,203
     d0c:	00001617          	auipc	a2,0x1
     d10:	5e460613          	addi	a2,a2,1508 # 22f0 <malloc+0xf4>
     d14:	00002597          	auipc	a1,0x2
     d18:	c8c58593          	addi	a1,a1,-884 # 29a0 <malloc+0x7a4>
     d1c:	00001517          	auipc	a0,0x1
     d20:	60c50513          	addi	a0,a0,1548 # 2328 <malloc+0x12c>
     d24:	420010ef          	jal	2144 <printf>
     d28:	4505                	li	a0,1
     d2a:	749000ef          	jal	1c72 <exit>
  ASSERT(a_ino_acq > b_ino_acq, "inode sleep-lock acq_count increased");
     d2e:	0cc00693          	li	a3,204
     d32:	00001617          	auipc	a2,0x1
     d36:	5be60613          	addi	a2,a2,1470 # 22f0 <malloc+0xf4>
     d3a:	00002597          	auipc	a1,0x2
     d3e:	c8e58593          	addi	a1,a1,-882 # 29c8 <malloc+0x7cc>
     d42:	00001517          	auipc	a0,0x1
     d46:	5e650513          	addi	a0,a0,1510 # 2328 <malloc+0x12c>
     d4a:	3fa010ef          	jal	2144 <printf>
     d4e:	4505                	li	a0,1
     d50:	723000ef          	jal	1c72 <exit>
  ASSERT((a_buf_hold + a_ino_hold) > (b_buf_hold + b_ino_hold),
     d54:	0cd00693          	li	a3,205
     d58:	00001617          	auipc	a2,0x1
     d5c:	59860613          	addi	a2,a2,1432 # 22f0 <malloc+0xf4>
     d60:	00002597          	auipc	a1,0x2
     d64:	c9058593          	addi	a1,a1,-880 # 29f0 <malloc+0x7f4>
     d68:	00001517          	auipc	a0,0x1
     d6c:	5c050513          	addi	a0,a0,1472 # 2328 <malloc+0x12c>
     d70:	3d4010ef          	jal	2144 <printf>
     d74:	4505                	li	a0,1
     d76:	6fd000ef          	jal	1c72 <exit>

0000000000000d7a <test_smp_contention_stress>:
{
     d7a:	7171                	addi	sp,sp,-176
     d7c:	f506                	sd	ra,168(sp)
     d7e:	f122                	sd	s0,160(sp)
     d80:	ed26                	sd	s1,152(sp)
     d82:	e94a                	sd	s2,144(sp)
     d84:	e54e                	sd	s3,136(sp)
     d86:	e152                	sd	s4,128(sp)
     d88:	fcd6                	sd	s5,120(sp)
     d8a:	f8da                	sd	s6,112(sp)
     d8c:	f4de                	sd	s7,104(sp)
     d8e:	f0e2                	sd	s8,96(sp)
     d90:	1900                	addi	s0,sp,176
  int n1 = lockstat(stats_a, MAX_LOCK_STATS);
     d92:	20000593          	li	a1,512
     d96:	0000c517          	auipc	a0,0xc
     d9a:	87a50513          	addi	a0,a0,-1926 # c610 <stats_a>
     d9e:	7e3000ef          	jal	1d80 <lockstat>
  ASSERT(n1 > 0, "before stress snapshot");
     da2:	14a05263          	blez	a0,ee6 <test_smp_contention_stress+0x16c>
     da6:	85aa                	mv	a1,a0
  sum_all(stats_a, n1, &b_acq, &b_spins, &b_wait, &b_hold);
     da8:	f9040793          	addi	a5,s0,-112
     dac:	f9840713          	addi	a4,s0,-104
     db0:	fa040693          	addi	a3,s0,-96
     db4:	fa840613          	addi	a2,s0,-88
     db8:	0000c517          	auipc	a0,0xc
     dbc:	85850513          	addi	a0,a0,-1960 # c610 <stats_a>
     dc0:	a40ff0ef          	jal	0 <sum_all>
  for (int w = 0; w < 4; w++) {
     dc4:	4901                	li	s2,0
     dc6:	4991                	li	s3,4
    int pid = fork();
     dc8:	6a3000ef          	jal	1c6a <fork>
     dcc:	84aa                	mv	s1,a0
    ASSERT(pid >= 0, "fork contention worker");
     dce:	12054f63          	bltz	a0,f0c <test_smp_contention_stress+0x192>
    if (pid == 0) {
     dd2:	16050063          	beqz	a0,f32 <test_smp_contention_stress+0x1b8>
  for (int w = 0; w < 4; w++) {
     dd6:	2905                	addiw	s2,s2,1
     dd8:	ff3918e3          	bne	s2,s3,dc8 <test_smp_contention_stress+0x4e>
     ddc:	02800913          	li	s2,40
    int np = lockstat(stats_b, MAX_LOCK_STATS);
     de0:	20000a93          	li	s5,512
     de4:	00004a17          	auipc	s4,0x4
     de8:	82ca0a13          	addi	s4,s4,-2004 # 4610 <stats_b>
    ASSERT(np > 0 && np <= MAX_LOCK_STATS, "concurrent lockstat poll valid");
     dec:	1ff00993          	li	s3,511
      ASSERT(stats_b[i].type == LOCK_TYPE_SPIN || stats_b[i].type == LOCK_TYPE_SLEEP,
     df0:	4485                	li	s1,1
    int np = lockstat(stats_b, MAX_LOCK_STATS);
     df2:	85d6                	mv	a1,s5
     df4:	8552                	mv	a0,s4
     df6:	78b000ef          	jal	1d80 <lockstat>
    ASSERT(np > 0 && np <= MAX_LOCK_STATS, "concurrent lockstat poll valid");
     dfa:	fff5079b          	addiw	a5,a0,-1
     dfe:	1ef9e563          	bltu	s3,a5,fe8 <test_smp_contention_stress+0x26e>
     e02:	00004797          	auipc	a5,0x4
     e06:	82678793          	addi	a5,a5,-2010 # 4628 <stats_b+0x18>
     e0a:	00651693          	slli	a3,a0,0x6
     e0e:	96be                	add	a3,a3,a5
      ASSERT(stats_b[i].type == LOCK_TYPE_SPIN || stats_b[i].type == LOCK_TYPE_SLEEP,
     e10:	4398                	lw	a4,0(a5)
     e12:	1ee4ee63          	bltu	s1,a4,100e <test_smp_contention_stress+0x294>
    for (int i = 0; i < np; i++) {
     e16:	04078793          	addi	a5,a5,64
     e1a:	fed79be3          	bne	a5,a3,e10 <test_smp_contention_stress+0x96>
  for (int p = 0; p < 40; p++) {
     e1e:	397d                	addiw	s2,s2,-1
     e20:	fc0919e3          	bnez	s2,df2 <test_smp_contention_stress+0x78>
     e24:	4491                	li	s1,4
    int pid = wait(&st);
     e26:	f6040913          	addi	s2,s0,-160
    int st = 0;
     e2a:	f6042023          	sw	zero,-160(s0)
    int pid = wait(&st);
     e2e:	854a                	mv	a0,s2
     e30:	64b000ef          	jal	1c7a <wait>
    ASSERT(pid > 0 && st == 0, "contention worker exited cleanly");
     e34:	20a05063          	blez	a0,1034 <test_smp_contention_stress+0x2ba>
     e38:	f6042783          	lw	a5,-160(s0)
     e3c:	1e079c63          	bnez	a5,1034 <test_smp_contention_stress+0x2ba>
  for (int w = 0; w < 4; w++) {
     e40:	34fd                	addiw	s1,s1,-1
     e42:	f4e5                	bnez	s1,e2a <test_smp_contention_stress+0xb0>
  int n2 = lockstat(stats_b, MAX_LOCK_STATS);
     e44:	20000593          	li	a1,512
     e48:	00003517          	auipc	a0,0x3
     e4c:	7c850513          	addi	a0,a0,1992 # 4610 <stats_b>
     e50:	731000ef          	jal	1d80 <lockstat>
     e54:	85aa                	mv	a1,a0
  ASSERT(n2 > 0, "after stress snapshot");
     e56:	20a05263          	blez	a0,105a <test_smp_contention_stress+0x2e0>
  sum_all(stats_b, n2, &a_acq, &a_spins, &a_wait, &a_hold);
     e5a:	f7040793          	addi	a5,s0,-144
     e5e:	f7840713          	addi	a4,s0,-136
     e62:	f8040693          	addi	a3,s0,-128
     e66:	f8840613          	addi	a2,s0,-120
     e6a:	00003517          	auipc	a0,0x3
     e6e:	7a650513          	addi	a0,a0,1958 # 4610 <stats_b>
     e72:	98eff0ef          	jal	0 <sum_all>
  printf("  [LOCKSTAT] Aggregate SMP delta: acq=+%lu spins=+%lu wait=+%lu hold=+%lu\n",
     e76:	f8843c03          	ld	s8,-120(s0)
     e7a:	fa843b83          	ld	s7,-88(s0)
     e7e:	f8043903          	ld	s2,-128(s0)
     e82:	fa043483          	ld	s1,-96(s0)
     e86:	f7843a03          	ld	s4,-136(s0)
     e8a:	f9843983          	ld	s3,-104(s0)
     e8e:	f7043b03          	ld	s6,-144(s0)
     e92:	f9043a83          	ld	s5,-112(s0)
     e96:	415b0733          	sub	a4,s6,s5
     e9a:	413a06b3          	sub	a3,s4,s3
     e9e:	40990633          	sub	a2,s2,s1
     ea2:	417c05b3          	sub	a1,s8,s7
     ea6:	00002517          	auipc	a0,0x2
     eaa:	c8250513          	addi	a0,a0,-894 # 2b28 <malloc+0x92c>
     eae:	296010ef          	jal	2144 <printf>
  ASSERT(a_acq > b_acq, "aggregate acq_count advanced");
     eb2:	1d8bf763          	bgeu	s7,s8,1080 <test_smp_contention_stress+0x306>
  ASSERT(a_hold > b_hold, "aggregate hold_cycles advanced");
     eb6:	1f6af863          	bgeu	s5,s6,10a6 <test_smp_contention_stress+0x32c>
  ASSERT(a_spins >= b_spins && a_wait >= b_wait, "contention counters non-decreasing");
     eba:	213a6963          	bltu	s4,s3,10cc <test_smp_contention_stress+0x352>
     ebe:	20996763          	bltu	s2,s1,10cc <test_smp_contention_stress+0x352>
  printf("[TC-005] PASS: SMP contention stress test and deadlock-free lockstat polling verified.\n");
     ec2:	00002517          	auipc	a0,0x2
     ec6:	d1e50513          	addi	a0,a0,-738 # 2be0 <malloc+0x9e4>
     eca:	27a010ef          	jal	2144 <printf>
}
     ece:	70aa                	ld	ra,168(sp)
     ed0:	740a                	ld	s0,160(sp)
     ed2:	64ea                	ld	s1,152(sp)
     ed4:	694a                	ld	s2,144(sp)
     ed6:	69aa                	ld	s3,136(sp)
     ed8:	6a0a                	ld	s4,128(sp)
     eda:	7ae6                	ld	s5,120(sp)
     edc:	7b46                	ld	s6,112(sp)
     ede:	7ba6                	ld	s7,104(sp)
     ee0:	7c06                	ld	s8,96(sp)
     ee2:	614d                	addi	sp,sp,176
     ee4:	8082                	ret
  ASSERT(n1 > 0, "before stress snapshot");
     ee6:	0d700693          	li	a3,215
     eea:	00001617          	auipc	a2,0x1
     eee:	40660613          	addi	a2,a2,1030 # 22f0 <malloc+0xf4>
     ef2:	00002597          	auipc	a1,0x2
     ef6:	b7658593          	addi	a1,a1,-1162 # 2a68 <malloc+0x86c>
     efa:	00001517          	auipc	a0,0x1
     efe:	42e50513          	addi	a0,a0,1070 # 2328 <malloc+0x12c>
     f02:	242010ef          	jal	2144 <printf>
     f06:	4505                	li	a0,1
     f08:	56b000ef          	jal	1c72 <exit>
    ASSERT(pid >= 0, "fork contention worker");
     f0c:	0de00693          	li	a3,222
     f10:	00001617          	auipc	a2,0x1
     f14:	3e060613          	addi	a2,a2,992 # 22f0 <malloc+0xf4>
     f18:	00002597          	auipc	a1,0x2
     f1c:	b6858593          	addi	a1,a1,-1176 # 2a80 <malloc+0x884>
     f20:	00001517          	auipc	a0,0x1
     f24:	40850513          	addi	a0,a0,1032 # 2328 <malloc+0x12c>
     f28:	21c010ef          	jal	2144 <printf>
     f2c:	4505                	li	a0,1
     f2e:	545000ef          	jal	1c72 <exit>
      fname[0] = 'l';
     f32:	06c00793          	li	a5,108
     f36:	f6f40023          	sb	a5,-160(s0)
      fname[1] = 'c';
     f3a:	06300793          	li	a5,99
     f3e:	f6f400a3          	sb	a5,-159(s0)
      fname[2] = (char)('0' + w);
     f42:	0309091b          	addiw	s2,s2,48
     f46:	f7240123          	sb	s2,-158(s0)
      fname[3] = '\0';
     f4a:	f60401a3          	sb	zero,-157(s0)
        if (mem != (char *)-1) {
     f4e:	5bfd                	li	s7,-1
          sbrk(-4096);
     f50:	7c7d                	lui	s8,0xfffff
        if (pipe(fds) == 0) {
     f52:	f5840b13          	addi	s6,s0,-168
          write(fds[1], &c, 1);
     f56:	f5740a93          	addi	s5,s0,-169
     f5a:	4a05                	li	s4,1
        int f = open(fname, O_CREATE | O_RDWR);
     f5c:	f6040993          	addi	s3,s0,-160
     f60:	a00d                	j	f82 <test_smp_contention_stress+0x208>
        if (pipe(fds) == 0) {
     f62:	855a                	mv	a0,s6
     f64:	51f000ef          	jal	1c82 <pipe>
     f68:	c905                	beqz	a0,f98 <test_smp_contention_stress+0x21e>
        int f = open(fname, O_CREATE | O_RDWR);
     f6a:	20200593          	li	a1,514
     f6e:	854e                	mv	a0,s3
     f70:	543000ef          	jal	1cb2 <open>
     f74:	892a                	mv	s2,a0
        if (f >= 0) {
     f76:	04055863          	bgez	a0,fc6 <test_smp_contention_stress+0x24c>
      for (int iter = 0; iter < 25; iter++) {
     f7a:	2485                	addiw	s1,s1,1
     f7c:	47e5                	li	a5,25
     f7e:	06f48263          	beq	s1,a5,fe2 <test_smp_contention_stress+0x268>
        char *mem = sbrk(4096);
     f82:	6505                	lui	a0,0x1
     f84:	4bb000ef          	jal	1c3e <sbrk>
        if (mem != (char *)-1) {
     f88:	fd750de3          	beq	a0,s7,f62 <test_smp_contention_stress+0x1e8>
          mem[0] = (char)iter;
     f8c:	00950023          	sb	s1,0(a0) # 1000 <test_smp_contention_stress+0x286>
          sbrk(-4096);
     f90:	8562                	mv	a0,s8
     f92:	4ad000ef          	jal	1c3e <sbrk>
     f96:	b7f1                	j	f62 <test_smp_contention_stress+0x1e8>
          char c = (char)iter;
     f98:	f4940ba3          	sb	s1,-169(s0)
          write(fds[1], &c, 1);
     f9c:	8652                	mv	a2,s4
     f9e:	85d6                	mv	a1,s5
     fa0:	f5c42503          	lw	a0,-164(s0)
     fa4:	4ef000ef          	jal	1c92 <write>
          read(fds[0], &c, 1);
     fa8:	8652                	mv	a2,s4
     faa:	85d6                	mv	a1,s5
     fac:	f5842503          	lw	a0,-168(s0)
     fb0:	4db000ef          	jal	1c8a <read>
          close(fds[0]);
     fb4:	f5842503          	lw	a0,-168(s0)
     fb8:	4e3000ef          	jal	1c9a <close>
          close(fds[1]);
     fbc:	f5c42503          	lw	a0,-164(s0)
     fc0:	4db000ef          	jal	1c9a <close>
     fc4:	b75d                	j	f6a <test_smp_contention_stress+0x1f0>
          write(f, "xy", 2);
     fc6:	4609                	li	a2,2
     fc8:	00002597          	auipc	a1,0x2
     fcc:	ad058593          	addi	a1,a1,-1328 # 2a98 <malloc+0x89c>
     fd0:	4c3000ef          	jal	1c92 <write>
          close(f);
     fd4:	854a                	mv	a0,s2
     fd6:	4c5000ef          	jal	1c9a <close>
          unlink(fname);
     fda:	854e                	mv	a0,s3
     fdc:	4e7000ef          	jal	1cc2 <unlink>
     fe0:	bf69                	j	f7a <test_smp_contention_stress+0x200>
      exit(0);
     fe2:	4501                	li	a0,0
     fe4:	48f000ef          	jal	1c72 <exit>
    ASSERT(np > 0 && np <= MAX_LOCK_STATS, "concurrent lockstat poll valid");
     fe8:	10000693          	li	a3,256
     fec:	00001617          	auipc	a2,0x1
     ff0:	30460613          	addi	a2,a2,772 # 22f0 <malloc+0xf4>
     ff4:	00002597          	auipc	a1,0x2
     ff8:	aac58593          	addi	a1,a1,-1364 # 2aa0 <malloc+0x8a4>
     ffc:	00001517          	auipc	a0,0x1
    1000:	32c50513          	addi	a0,a0,812 # 2328 <malloc+0x12c>
    1004:	140010ef          	jal	2144 <printf>
    1008:	4505                	li	a0,1
    100a:	469000ef          	jal	1c72 <exit>
      ASSERT(stats_b[i].type == LOCK_TYPE_SPIN || stats_b[i].type == LOCK_TYPE_SLEEP,
    100e:	10200693          	li	a3,258
    1012:	00001617          	auipc	a2,0x1
    1016:	2de60613          	addi	a2,a2,734 # 22f0 <malloc+0xf4>
    101a:	00002597          	auipc	a1,0x2
    101e:	aa658593          	addi	a1,a1,-1370 # 2ac0 <malloc+0x8c4>
    1022:	00001517          	auipc	a0,0x1
    1026:	30650513          	addi	a0,a0,774 # 2328 <malloc+0x12c>
    102a:	11a010ef          	jal	2144 <printf>
    102e:	4505                	li	a0,1
    1030:	443000ef          	jal	1c72 <exit>
    ASSERT(pid > 0 && st == 0, "contention worker exited cleanly");
    1034:	10a00693          	li	a3,266
    1038:	00001617          	auipc	a2,0x1
    103c:	2b860613          	addi	a2,a2,696 # 22f0 <malloc+0xf4>
    1040:	00002597          	auipc	a1,0x2
    1044:	aa858593          	addi	a1,a1,-1368 # 2ae8 <malloc+0x8ec>
    1048:	00001517          	auipc	a0,0x1
    104c:	2e050513          	addi	a0,a0,736 # 2328 <malloc+0x12c>
    1050:	0f4010ef          	jal	2144 <printf>
    1054:	4505                	li	a0,1
    1056:	41d000ef          	jal	1c72 <exit>
  ASSERT(n2 > 0, "after stress snapshot");
    105a:	10e00693          	li	a3,270
    105e:	00001617          	auipc	a2,0x1
    1062:	29260613          	addi	a2,a2,658 # 22f0 <malloc+0xf4>
    1066:	00002597          	auipc	a1,0x2
    106a:	aaa58593          	addi	a1,a1,-1366 # 2b10 <malloc+0x914>
    106e:	00001517          	auipc	a0,0x1
    1072:	2ba50513          	addi	a0,a0,698 # 2328 <malloc+0x12c>
    1076:	0ce010ef          	jal	2144 <printf>
    107a:	4505                	li	a0,1
    107c:	3f7000ef          	jal	1c72 <exit>
  ASSERT(a_acq > b_acq, "aggregate acq_count advanced");
    1080:	11400693          	li	a3,276
    1084:	00001617          	auipc	a2,0x1
    1088:	26c60613          	addi	a2,a2,620 # 22f0 <malloc+0xf4>
    108c:	00002597          	auipc	a1,0x2
    1090:	aec58593          	addi	a1,a1,-1300 # 2b78 <malloc+0x97c>
    1094:	00001517          	auipc	a0,0x1
    1098:	29450513          	addi	a0,a0,660 # 2328 <malloc+0x12c>
    109c:	0a8010ef          	jal	2144 <printf>
    10a0:	4505                	li	a0,1
    10a2:	3d1000ef          	jal	1c72 <exit>
  ASSERT(a_hold > b_hold, "aggregate hold_cycles advanced");
    10a6:	11500693          	li	a3,277
    10aa:	00001617          	auipc	a2,0x1
    10ae:	24660613          	addi	a2,a2,582 # 22f0 <malloc+0xf4>
    10b2:	00002597          	auipc	a1,0x2
    10b6:	ae658593          	addi	a1,a1,-1306 # 2b98 <malloc+0x99c>
    10ba:	00001517          	auipc	a0,0x1
    10be:	26e50513          	addi	a0,a0,622 # 2328 <malloc+0x12c>
    10c2:	082010ef          	jal	2144 <printf>
    10c6:	4505                	li	a0,1
    10c8:	3ab000ef          	jal	1c72 <exit>
  ASSERT(a_spins >= b_spins && a_wait >= b_wait, "contention counters non-decreasing");
    10cc:	11600693          	li	a3,278
    10d0:	00001617          	auipc	a2,0x1
    10d4:	22060613          	addi	a2,a2,544 # 22f0 <malloc+0xf4>
    10d8:	00002597          	auipc	a1,0x2
    10dc:	ae058593          	addi	a1,a1,-1312 # 2bb8 <malloc+0x9bc>
    10e0:	00001517          	auipc	a0,0x1
    10e4:	24850513          	addi	a0,a0,584 # 2328 <malloc+0x12c>
    10e8:	05c010ef          	jal	2144 <printf>
    10ec:	4505                	li	a0,1
    10ee:	385000ef          	jal	1c72 <exit>

00000000000010f2 <test_bounded_truncation>:
{
    10f2:	1101                	addi	sp,sp,-32
    10f4:	ec06                	sd	ra,24(sp)
    10f6:	e822                	sd	s0,16(sp)
    10f8:	e426                	sd	s1,8(sp)
    10fa:	1000                	addi	s0,sp,32
  memset(small_buf, 0x5a, sizeof(small_buf));
    10fc:	20000613          	li	a2,512
    1100:	05a00593          	li	a1,90
    1104:	00003517          	auipc	a0,0x3
    1108:	30c50513          	addi	a0,a0,780 # 4410 <small_buf>
    110c:	13d000ef          	jal	1a48 <memset>
  int n1 = lockstat(small_buf, 1);
    1110:	4585                	li	a1,1
    1112:	00003517          	auipc	a0,0x3
    1116:	2fe50513          	addi	a0,a0,766 # 4410 <small_buf>
    111a:	467000ef          	jal	1d80 <lockstat>
  ASSERT(n1 == 1, "lockstat(small_buf, 1) returns 1");
    111e:	4705                	li	a4,1
    1120:	00003797          	auipc	a5,0x3
    1124:	33078793          	addi	a5,a5,816 # 4450 <small_buf+0x40>
    1128:	00003497          	auipc	s1,0x3
    112c:	4e848493          	addi	s1,s1,1256 # 4610 <stats_b>
    ASSERT(raw[i] == 0x5a, "no buffer overrun beyond max=1");
    1130:	05a00693          	li	a3,90
  ASSERT(n1 == 1, "lockstat(small_buf, 1) returns 1");
    1134:	06e51563          	bne	a0,a4,119e <test_bounded_truncation+0xac>
    ASSERT(raw[i] == 0x5a, "no buffer overrun beyond max=1");
    1138:	0007c703          	lbu	a4,0(a5)
    113c:	08d71463          	bne	a4,a3,11c4 <test_bounded_truncation+0xd2>
  for (int i = sizeof(struct lock_stat); i < (int)sizeof(small_buf); i++)
    1140:	0785                	addi	a5,a5,1
    1142:	fe979be3          	bne	a5,s1,1138 <test_bounded_truncation+0x46>
  memset(small_buf, 0x5a, sizeof(small_buf));
    1146:	20000613          	li	a2,512
    114a:	05a00593          	li	a1,90
    114e:	00003517          	auipc	a0,0x3
    1152:	2c250513          	addi	a0,a0,706 # 4410 <small_buf>
    1156:	0f3000ef          	jal	1a48 <memset>
  int n5 = lockstat(small_buf, 5);
    115a:	4595                	li	a1,5
    115c:	00003517          	auipc	a0,0x3
    1160:	2b450513          	addi	a0,a0,692 # 4410 <small_buf>
    1164:	41d000ef          	jal	1d80 <lockstat>
  ASSERT(n5 == 5, "lockstat(small_buf, 5) returns 5");
    1168:	4715                	li	a4,5
    116a:	00003797          	auipc	a5,0x3
    116e:	3e678793          	addi	a5,a5,998 # 4550 <small_buf+0x140>
    ASSERT(raw[i] == 0x5a, "no buffer overrun beyond max=5");
    1172:	05a00693          	li	a3,90
  ASSERT(n5 == 5, "lockstat(small_buf, 5) returns 5");
    1176:	06e51a63          	bne	a0,a4,11ea <test_bounded_truncation+0xf8>
    ASSERT(raw[i] == 0x5a, "no buffer overrun beyond max=5");
    117a:	0007c703          	lbu	a4,0(a5)
    117e:	08d71963          	bne	a4,a3,1210 <test_bounded_truncation+0x11e>
  for (int i = 5 * sizeof(struct lock_stat); i < (int)sizeof(small_buf); i++)
    1182:	0785                	addi	a5,a5,1
    1184:	fe979be3          	bne	a5,s1,117a <test_bounded_truncation+0x88>
  printf("[TC-006] PASS: Bounded buffer truncation (max = 1, max = 5) respected with zero overrun.\n");
    1188:	00002517          	auipc	a0,0x2
    118c:	b4050513          	addi	a0,a0,-1216 # 2cc8 <malloc+0xacc>
    1190:	7b5000ef          	jal	2144 <printf>
}
    1194:	60e2                	ld	ra,24(sp)
    1196:	6442                	ld	s0,16(sp)
    1198:	64a2                	ld	s1,8(sp)
    119a:	6105                	addi	sp,sp,32
    119c:	8082                	ret
  ASSERT(n1 == 1, "lockstat(small_buf, 1) returns 1");
    119e:	12000693          	li	a3,288
    11a2:	00001617          	auipc	a2,0x1
    11a6:	14e60613          	addi	a2,a2,334 # 22f0 <malloc+0xf4>
    11aa:	00002597          	auipc	a1,0x2
    11ae:	a8e58593          	addi	a1,a1,-1394 # 2c38 <malloc+0xa3c>
    11b2:	00001517          	auipc	a0,0x1
    11b6:	17650513          	addi	a0,a0,374 # 2328 <malloc+0x12c>
    11ba:	78b000ef          	jal	2144 <printf>
    11be:	4505                	li	a0,1
    11c0:	2b3000ef          	jal	1c72 <exit>
    ASSERT(raw[i] == 0x5a, "no buffer overrun beyond max=1");
    11c4:	12300693          	li	a3,291
    11c8:	00001617          	auipc	a2,0x1
    11cc:	12860613          	addi	a2,a2,296 # 22f0 <malloc+0xf4>
    11d0:	00002597          	auipc	a1,0x2
    11d4:	a9058593          	addi	a1,a1,-1392 # 2c60 <malloc+0xa64>
    11d8:	00001517          	auipc	a0,0x1
    11dc:	15050513          	addi	a0,a0,336 # 2328 <malloc+0x12c>
    11e0:	765000ef          	jal	2144 <printf>
    11e4:	4505                	li	a0,1
    11e6:	28d000ef          	jal	1c72 <exit>
  ASSERT(n5 == 5, "lockstat(small_buf, 5) returns 5");
    11ea:	12700693          	li	a3,295
    11ee:	00001617          	auipc	a2,0x1
    11f2:	10260613          	addi	a2,a2,258 # 22f0 <malloc+0xf4>
    11f6:	00002597          	auipc	a1,0x2
    11fa:	a8a58593          	addi	a1,a1,-1398 # 2c80 <malloc+0xa84>
    11fe:	00001517          	auipc	a0,0x1
    1202:	12a50513          	addi	a0,a0,298 # 2328 <malloc+0x12c>
    1206:	73f000ef          	jal	2144 <printf>
    120a:	4505                	li	a0,1
    120c:	267000ef          	jal	1c72 <exit>
    ASSERT(raw[i] == 0x5a, "no buffer overrun beyond max=5");
    1210:	12900693          	li	a3,297
    1214:	00001617          	auipc	a2,0x1
    1218:	0dc60613          	addi	a2,a2,220 # 22f0 <malloc+0xf4>
    121c:	00002597          	auipc	a1,0x2
    1220:	a8c58593          	addi	a1,a1,-1396 # 2ca8 <malloc+0xaac>
    1224:	00001517          	auipc	a0,0x1
    1228:	10450513          	addi	a0,a0,260 # 2328 <malloc+0x12c>
    122c:	719000ef          	jal	2144 <printf>
    1230:	4505                	li	a0,1
    1232:	241000ef          	jal	1c72 <exit>

0000000000001236 <test_dynamic_pipe_lifecycle>:
{
    1236:	7119                	addi	sp,sp,-128
    1238:	fc86                	sd	ra,120(sp)
    123a:	f8a2                	sd	s0,112(sp)
    123c:	f4a6                	sd	s1,104(sp)
    123e:	f0ca                	sd	s2,96(sp)
    1240:	ecce                	sd	s3,88(sp)
    1242:	e8d2                	sd	s4,80(sp)
    1244:	e4d6                	sd	s5,72(sp)
    1246:	e0da                	sd	s6,64(sp)
    1248:	0100                	addi	s0,sp,128
  int n0 = lockstat(stats_a, MAX_LOCK_STATS);
    124a:	20000593          	li	a1,512
    124e:	0000b517          	auipc	a0,0xb
    1252:	3c250513          	addi	a0,a0,962 # c610 <stats_a>
    1256:	32b000ef          	jal	1d80 <lockstat>
  ASSERT(n0 > 0, "baseline lock count");
    125a:	14a05863          	blez	a0,13aa <test_dynamic_pipe_lifecycle+0x174>
    125e:	8b2a                	mv	s6,a0
  ASSERT(pipe(pfd) == 0, "open pipe");
    1260:	fb840513          	addi	a0,s0,-72
    1264:	21f000ef          	jal	1c82 <pipe>
    1268:	84aa                	mv	s1,a0
    126a:	16051363          	bnez	a0,13d0 <test_dynamic_pipe_lifecycle+0x19a>
  char msg[4] = {'a', 'b', 'c', 'd'};
    126e:	646367b7          	lui	a5,0x64636
    1272:	26178793          	addi	a5,a5,609 # 64636261 <base+0x64621c51>
    1276:	faf42823          	sw	a5,-80(s0)
  ASSERT(write(pfd[1], msg, 4) == 4, "write to pipe");
    127a:	4611                	li	a2,4
    127c:	fb040593          	addi	a1,s0,-80
    1280:	fbc42503          	lw	a0,-68(s0)
    1284:	20f000ef          	jal	1c92 <write>
    1288:	4791                	li	a5,4
    128a:	16f51663          	bne	a0,a5,13f6 <test_dynamic_pipe_lifecycle+0x1c0>
  ASSERT(read(pfd[0], msg, 4) == 4, "read from pipe");
    128e:	4611                	li	a2,4
    1290:	fb040593          	addi	a1,s0,-80
    1294:	fb842503          	lw	a0,-72(s0)
    1298:	1f3000ef          	jal	1c8a <read>
    129c:	4791                	li	a5,4
    129e:	16f51f63          	bne	a0,a5,141c <test_dynamic_pipe_lifecycle+0x1e6>
  int n_open = lockstat(stats_a, MAX_LOCK_STATS);
    12a2:	20000593          	li	a1,512
    12a6:	0000b517          	auipc	a0,0xb
    12aa:	36a50513          	addi	a0,a0,874 # c610 <stats_a>
    12ae:	2d3000ef          	jal	1d80 <lockstat>
    12b2:	85aa                	mv	a1,a0
  int pipe_cnt = 0;
    12b4:	fa042623          	sw	zero,-84(s0)
  uint64 pipe_acq = 0;
    12b8:	fa043023          	sd	zero,-96(s0)
  sum_by_name(stats_a, n_open, "pipe", LOCK_TYPE_SPIN, &pipe_cnt, &pipe_acq, 0, 0, 0);
    12bc:	e002                	sd	zero,0(sp)
    12be:	4881                	li	a7,0
    12c0:	4801                	li	a6,0
    12c2:	fa040793          	addi	a5,s0,-96
    12c6:	fac40713          	addi	a4,s0,-84
    12ca:	4681                	li	a3,0
    12cc:	00002617          	auipc	a2,0x2
    12d0:	aa460613          	addi	a2,a2,-1372 # 2d70 <malloc+0xb74>
    12d4:	0000b517          	auipc	a0,0xb
    12d8:	33c50513          	addi	a0,a0,828 # c610 <stats_a>
    12dc:	f5dfe0ef          	jal	238 <sum_by_name>
  ASSERT(pipe_cnt >= 1 && pipe_acq > 0, "open pipe lock registered and acquired");
    12e0:	fac42783          	lw	a5,-84(s0)
    12e4:	14f05f63          	blez	a5,1442 <test_dynamic_pipe_lifecycle+0x20c>
    12e8:	fa043783          	ld	a5,-96(s0)
    12ec:	14078b63          	beqz	a5,1442 <test_dynamic_pipe_lifecycle+0x20c>
  close(pfd[0]);
    12f0:	fb842503          	lw	a0,-72(s0)
    12f4:	1a7000ef          	jal	1c9a <close>
  close(pfd[1]);
    12f8:	fbc42503          	lw	a0,-68(s0)
    12fc:	19f000ef          	jal	1c9a <close>
    ASSERT(pipe(fds) == 0, "loop pipe alloc");
    1300:	f9840a13          	addi	s4,s0,-104
    ASSERT(write(fds[1], &b, 1) == 1, "loop pipe write");
    1304:	f9740993          	addi	s3,s0,-105
    1308:	4905                	li	s2,1
  for (int i = 0; i < 350; i++) {
    130a:	15e00a93          	li	s5,350
    ASSERT(pipe(fds) == 0, "loop pipe alloc");
    130e:	8552                	mv	a0,s4
    1310:	173000ef          	jal	1c82 <pipe>
    1314:	14051a63          	bnez	a0,1468 <test_dynamic_pipe_lifecycle+0x232>
    char b = (char)i;
    1318:	f8940ba3          	sb	s1,-105(s0)
    ASSERT(write(fds[1], &b, 1) == 1, "loop pipe write");
    131c:	864a                	mv	a2,s2
    131e:	85ce                	mv	a1,s3
    1320:	f9c42503          	lw	a0,-100(s0)
    1324:	16f000ef          	jal	1c92 <write>
    1328:	17251363          	bne	a0,s2,148e <test_dynamic_pipe_lifecycle+0x258>
    ASSERT(read(fds[0], &b, 1) == 1, "loop pipe read");
    132c:	864a                	mv	a2,s2
    132e:	85ce                	mv	a1,s3
    1330:	f9842503          	lw	a0,-104(s0)
    1334:	157000ef          	jal	1c8a <read>
    1338:	17251e63          	bne	a0,s2,14b4 <test_dynamic_pipe_lifecycle+0x27e>
    close(fds[0]);
    133c:	f9842503          	lw	a0,-104(s0)
    1340:	15b000ef          	jal	1c9a <close>
    close(fds[1]);
    1344:	f9c42503          	lw	a0,-100(s0)
    1348:	153000ef          	jal	1c9a <close>
  for (int i = 0; i < 350; i++) {
    134c:	2485                	addiw	s1,s1,1
    134e:	fd5490e3          	bne	s1,s5,130e <test_dynamic_pipe_lifecycle+0xd8>
  int n_after = lockstat(stats_b, MAX_LOCK_STATS);
    1352:	20000593          	li	a1,512
    1356:	00003517          	auipc	a0,0x3
    135a:	2ba50513          	addi	a0,a0,698 # 4610 <stats_b>
    135e:	223000ef          	jal	1d80 <lockstat>
  ASSERT(n_after > 0 && n_after <= n0 + 2,
    1362:	16a05c63          	blez	a0,14da <test_dynamic_pipe_lifecycle+0x2a4>
    1366:	2b09                	addiw	s6,s6,2
    1368:	16ab4963          	blt	s6,a0,14da <test_dynamic_pipe_lifecycle+0x2a4>
    136c:	00003797          	auipc	a5,0x3
    1370:	2a478793          	addi	a5,a5,676 # 4610 <stats_b>
    1374:	00651693          	slli	a3,a0,0x6
    1378:	96be                	add	a3,a3,a5
    ASSERT(stats_b[i].name[0] != '\0', "all remaining locks valid after pipe free");
    137a:	0007c703          	lbu	a4,0(a5)
    137e:	18070163          	beqz	a4,1500 <test_dynamic_pipe_lifecycle+0x2ca>
  for (int i = 0; i < n_after; i++)
    1382:	04078793          	addi	a5,a5,64
    1386:	fed79ae3          	bne	a5,a3,137a <test_dynamic_pipe_lifecycle+0x144>
  printf("[TC-007] PASS: Dynamic pipe lock registration and slot recycling verified across 350 cycles.\n");
    138a:	00002517          	auipc	a0,0x2
    138e:	aae50513          	addi	a0,a0,-1362 # 2e38 <malloc+0xc3c>
    1392:	5b3000ef          	jal	2144 <printf>
}
    1396:	70e6                	ld	ra,120(sp)
    1398:	7446                	ld	s0,112(sp)
    139a:	74a6                	ld	s1,104(sp)
    139c:	7906                	ld	s2,96(sp)
    139e:	69e6                	ld	s3,88(sp)
    13a0:	6a46                	ld	s4,80(sp)
    13a2:	6aa6                	ld	s5,72(sp)
    13a4:	6b06                	ld	s6,64(sp)
    13a6:	6109                	addi	sp,sp,128
    13a8:	8082                	ret
  ASSERT(n0 > 0, "baseline lock count");
    13aa:	13200693          	li	a3,306
    13ae:	00001617          	auipc	a2,0x1
    13b2:	f4260613          	addi	a2,a2,-190 # 22f0 <malloc+0xf4>
    13b6:	00002597          	auipc	a1,0x2
    13ba:	97258593          	addi	a1,a1,-1678 # 2d28 <malloc+0xb2c>
    13be:	00001517          	auipc	a0,0x1
    13c2:	f6a50513          	addi	a0,a0,-150 # 2328 <malloc+0x12c>
    13c6:	57f000ef          	jal	2144 <printf>
    13ca:	4505                	li	a0,1
    13cc:	0a7000ef          	jal	1c72 <exit>
  ASSERT(pipe(pfd) == 0, "open pipe");
    13d0:	13500693          	li	a3,309
    13d4:	00001617          	auipc	a2,0x1
    13d8:	f1c60613          	addi	a2,a2,-228 # 22f0 <malloc+0xf4>
    13dc:	00002597          	auipc	a1,0x2
    13e0:	96458593          	addi	a1,a1,-1692 # 2d40 <malloc+0xb44>
    13e4:	00001517          	auipc	a0,0x1
    13e8:	f4450513          	addi	a0,a0,-188 # 2328 <malloc+0x12c>
    13ec:	559000ef          	jal	2144 <printf>
    13f0:	4505                	li	a0,1
    13f2:	081000ef          	jal	1c72 <exit>
  ASSERT(write(pfd[1], msg, 4) == 4, "write to pipe");
    13f6:	13700693          	li	a3,311
    13fa:	00001617          	auipc	a2,0x1
    13fe:	ef660613          	addi	a2,a2,-266 # 22f0 <malloc+0xf4>
    1402:	00002597          	auipc	a1,0x2
    1406:	94e58593          	addi	a1,a1,-1714 # 2d50 <malloc+0xb54>
    140a:	00001517          	auipc	a0,0x1
    140e:	f1e50513          	addi	a0,a0,-226 # 2328 <malloc+0x12c>
    1412:	533000ef          	jal	2144 <printf>
    1416:	4505                	li	a0,1
    1418:	05b000ef          	jal	1c72 <exit>
  ASSERT(read(pfd[0], msg, 4) == 4, "read from pipe");
    141c:	13800693          	li	a3,312
    1420:	00001617          	auipc	a2,0x1
    1424:	ed060613          	addi	a2,a2,-304 # 22f0 <malloc+0xf4>
    1428:	00002597          	auipc	a1,0x2
    142c:	93858593          	addi	a1,a1,-1736 # 2d60 <malloc+0xb64>
    1430:	00001517          	auipc	a0,0x1
    1434:	ef850513          	addi	a0,a0,-264 # 2328 <malloc+0x12c>
    1438:	50d000ef          	jal	2144 <printf>
    143c:	4505                	li	a0,1
    143e:	035000ef          	jal	1c72 <exit>
  ASSERT(pipe_cnt >= 1 && pipe_acq > 0, "open pipe lock registered and acquired");
    1442:	13e00693          	li	a3,318
    1446:	00001617          	auipc	a2,0x1
    144a:	eaa60613          	addi	a2,a2,-342 # 22f0 <malloc+0xf4>
    144e:	00002597          	auipc	a1,0x2
    1452:	92a58593          	addi	a1,a1,-1750 # 2d78 <malloc+0xb7c>
    1456:	00001517          	auipc	a0,0x1
    145a:	ed250513          	addi	a0,a0,-302 # 2328 <malloc+0x12c>
    145e:	4e7000ef          	jal	2144 <printf>
    1462:	4505                	li	a0,1
    1464:	00f000ef          	jal	1c72 <exit>
    ASSERT(pipe(fds) == 0, "loop pipe alloc");
    1468:	14500693          	li	a3,325
    146c:	00001617          	auipc	a2,0x1
    1470:	e8460613          	addi	a2,a2,-380 # 22f0 <malloc+0xf4>
    1474:	00002597          	auipc	a1,0x2
    1478:	92c58593          	addi	a1,a1,-1748 # 2da0 <malloc+0xba4>
    147c:	00001517          	auipc	a0,0x1
    1480:	eac50513          	addi	a0,a0,-340 # 2328 <malloc+0x12c>
    1484:	4c1000ef          	jal	2144 <printf>
    1488:	4505                	li	a0,1
    148a:	7e8000ef          	jal	1c72 <exit>
    ASSERT(write(fds[1], &b, 1) == 1, "loop pipe write");
    148e:	14700693          	li	a3,327
    1492:	00001617          	auipc	a2,0x1
    1496:	e5e60613          	addi	a2,a2,-418 # 22f0 <malloc+0xf4>
    149a:	00002597          	auipc	a1,0x2
    149e:	91658593          	addi	a1,a1,-1770 # 2db0 <malloc+0xbb4>
    14a2:	00001517          	auipc	a0,0x1
    14a6:	e8650513          	addi	a0,a0,-378 # 2328 <malloc+0x12c>
    14aa:	49b000ef          	jal	2144 <printf>
    14ae:	4505                	li	a0,1
    14b0:	7c2000ef          	jal	1c72 <exit>
    ASSERT(read(fds[0], &b, 1) == 1, "loop pipe read");
    14b4:	14800693          	li	a3,328
    14b8:	00001617          	auipc	a2,0x1
    14bc:	e3860613          	addi	a2,a2,-456 # 22f0 <malloc+0xf4>
    14c0:	00002597          	auipc	a1,0x2
    14c4:	90058593          	addi	a1,a1,-1792 # 2dc0 <malloc+0xbc4>
    14c8:	00001517          	auipc	a0,0x1
    14cc:	e6050513          	addi	a0,a0,-416 # 2328 <malloc+0x12c>
    14d0:	475000ef          	jal	2144 <printf>
    14d4:	4505                	li	a0,1
    14d6:	79c000ef          	jal	1c72 <exit>
  ASSERT(n_after > 0 && n_after <= n0 + 2,
    14da:	14e00693          	li	a3,334
    14de:	00001617          	auipc	a2,0x1
    14e2:	e1260613          	addi	a2,a2,-494 # 22f0 <malloc+0xf4>
    14e6:	00002597          	auipc	a1,0x2
    14ea:	8ea58593          	addi	a1,a1,-1814 # 2dd0 <malloc+0xbd4>
    14ee:	00001517          	auipc	a0,0x1
    14f2:	e3a50513          	addi	a0,a0,-454 # 2328 <malloc+0x12c>
    14f6:	44f000ef          	jal	2144 <printf>
    14fa:	4505                	li	a0,1
    14fc:	776000ef          	jal	1c72 <exit>
    ASSERT(stats_b[i].name[0] != '\0', "all remaining locks valid after pipe free");
    1500:	15100693          	li	a3,337
    1504:	00001617          	auipc	a2,0x1
    1508:	dec60613          	addi	a2,a2,-532 # 22f0 <malloc+0xf4>
    150c:	00002597          	auipc	a1,0x2
    1510:	8fc58593          	addi	a1,a1,-1796 # 2e08 <malloc+0xc0c>
    1514:	00001517          	auipc	a0,0x1
    1518:	e1450513          	addi	a0,a0,-492 # 2328 <malloc+0x12c>
    151c:	429000ef          	jal	2144 <printf>
    1520:	4505                	li	a0,1
    1522:	750000ef          	jal	1c72 <exit>

0000000000001526 <test_monotonic_static_locks>:
{
    1526:	7111                	addi	sp,sp,-256
    1528:	fd86                	sd	ra,248(sp)
    152a:	f9a2                	sd	s0,240(sp)
    152c:	f5a6                	sd	s1,232(sp)
    152e:	f1ca                	sd	s2,224(sp)
    1530:	edce                	sd	s3,216(sp)
    1532:	e9d2                	sd	s4,208(sp)
    1534:	e5d6                	sd	s5,200(sp)
    1536:	e1da                	sd	s6,192(sp)
    1538:	fd5e                	sd	s7,184(sp)
    153a:	f962                	sd	s8,176(sp)
    153c:	f566                	sd	s9,168(sp)
    153e:	f16a                	sd	s10,160(sp)
    1540:	ed6e                	sd	s11,152(sp)
    1542:	0200                	addi	s0,sp,256
  int n1 = lockstat(stats_a, MAX_LOCK_STATS);
    1544:	20000593          	li	a1,512
    1548:	0000b517          	auipc	a0,0xb
    154c:	0c850513          	addi	a0,a0,200 # c610 <stats_a>
    1550:	031000ef          	jal	1d80 <lockstat>
    1554:	f0a43c23          	sd	a0,-232(s0)
  ASSERT(n1 > 0, "snapshot 1 succeeds");
    1558:	06a05563          	blez	a0,15c2 <test_monotonic_static_locks+0x9c>
  pause(5);
    155c:	4515                	li	a0,5
    155e:	7a4000ef          	jal	1d02 <pause>
  int n2 = lockstat(stats_b, MAX_LOCK_STATS);
    1562:	20000593          	li	a1,512
    1566:	00003517          	auipc	a0,0x3
    156a:	0aa50513          	addi	a0,a0,170 # 4610 <stats_b>
    156e:	013000ef          	jal	1d80 <lockstat>
    1572:	8aaa                	mv	s5,a0
  ASSERT(n2 > 0, "snapshot 2 succeeds");
    1574:	06a05a63          	blez	a0,15e8 <test_monotonic_static_locks+0xc2>
  const char *singletons[] = {"kmem", "bcache", "itable", "ftable", "time", "virtio_disk"};
    1578:	00002797          	auipc	a5,0x2
    157c:	bd878793          	addi	a5,a5,-1064 # 3150 <malloc+0xf54>
    1580:	7788                	ld	a0,40(a5)
    1582:	7b8c                	ld	a1,48(a5)
    1584:	7f90                	ld	a2,56(a5)
    1586:	63b4                	ld	a3,64(a5)
    1588:	67b8                	ld	a4,72(a5)
    158a:	f6a43023          	sd	a0,-160(s0)
    158e:	f6b43423          	sd	a1,-152(s0)
    1592:	f6c43823          	sd	a2,-144(s0)
    1596:	f6d43c23          	sd	a3,-136(s0)
    159a:	f8e43023          	sd	a4,-128(s0)
    159e:	6bbc                	ld	a5,80(a5)
    15a0:	f8f43423          	sd	a5,-120(s0)
  for (int s = 0; s < 6; s++) {
    15a4:	f6040493          	addi	s1,s0,-160
    sum_by_name(stats_a, n1, singletons[s], LOCK_TYPE_SPIN, 0, &a1, &s1, &w1, &h1);
    15a8:	f3040d93          	addi	s11,s0,-208
    15ac:	f2840d13          	addi	s10,s0,-216
    15b0:	f2040c93          	addi	s9,s0,-224
    15b4:	f3840c13          	addi	s8,s0,-200
    sum_by_name(stats_b, n2, singletons[s], LOCK_TYPE_SPIN, 0, &a2, &s2, &w2, &h2);
    15b8:	f5040b93          	addi	s7,s0,-176
    15bc:	f4840b13          	addi	s6,s0,-184
    15c0:	a8bd                	j	163e <test_monotonic_static_locks+0x118>
  ASSERT(n1 > 0, "snapshot 1 succeeds");
    15c2:	15a00693          	li	a3,346
    15c6:	00001617          	auipc	a2,0x1
    15ca:	d2a60613          	addi	a2,a2,-726 # 22f0 <malloc+0xf4>
    15ce:	00002597          	auipc	a1,0x2
    15d2:	8ca58593          	addi	a1,a1,-1846 # 2e98 <malloc+0xc9c>
    15d6:	00001517          	auipc	a0,0x1
    15da:	d5250513          	addi	a0,a0,-686 # 2328 <malloc+0x12c>
    15de:	367000ef          	jal	2144 <printf>
    15e2:	4505                	li	a0,1
    15e4:	68e000ef          	jal	1c72 <exit>
  ASSERT(n2 > 0, "snapshot 2 succeeds");
    15e8:	15d00693          	li	a3,349
    15ec:	00001617          	auipc	a2,0x1
    15f0:	d0460613          	addi	a2,a2,-764 # 22f0 <malloc+0xf4>
    15f4:	00002597          	auipc	a1,0x2
    15f8:	8bc58593          	addi	a1,a1,-1860 # 2eb0 <malloc+0xcb4>
    15fc:	00001517          	auipc	a0,0x1
    1600:	d2c50513          	addi	a0,a0,-724 # 2328 <malloc+0x12c>
    1604:	341000ef          	jal	2144 <printf>
    1608:	4505                	li	a0,1
    160a:	668000ef          	jal	1c72 <exit>
    ASSERT(a2 >= a1 && s2 >= s1 && w2 >= w1 && h2 >= h1,
    160e:	16500693          	li	a3,357
    1612:	00001617          	auipc	a2,0x1
    1616:	cde60613          	addi	a2,a2,-802 # 22f0 <malloc+0xf4>
    161a:	00002597          	auipc	a1,0x2
    161e:	8ae58593          	addi	a1,a1,-1874 # 2ec8 <malloc+0xccc>
    1622:	00001517          	auipc	a0,0x1
    1626:	d0650513          	addi	a0,a0,-762 # 2328 <malloc+0x12c>
    162a:	31b000ef          	jal	2144 <printf>
    162e:	4505                	li	a0,1
    1630:	642000ef          	jal	1c72 <exit>
  for (int s = 0; s < 6; s++) {
    1634:	04a1                	addi	s1,s1,8
    1636:	f9040793          	addi	a5,s0,-112
    163a:	0cf48963          	beq	s1,a5,170c <test_monotonic_static_locks+0x1e6>
    uint64 a1 = 0, s1 = 0, w1 = 0, h1 = 0;
    163e:	f2043023          	sd	zero,-224(s0)
    1642:	f2043423          	sd	zero,-216(s0)
    1646:	f2043823          	sd	zero,-208(s0)
    164a:	f2043c23          	sd	zero,-200(s0)
    uint64 a2 = 0, s2 = 0, w2 = 0, h2 = 0;
    164e:	f4043023          	sd	zero,-192(s0)
    1652:	f4043423          	sd	zero,-184(s0)
    1656:	f4043823          	sd	zero,-176(s0)
    165a:	f4043c23          	sd	zero,-168(s0)
    sum_by_name(stats_a, n1, singletons[s], LOCK_TYPE_SPIN, 0, &a1, &s1, &w1, &h1);
    165e:	0004b903          	ld	s2,0(s1)
    1662:	e062                	sd	s8,0(sp)
    1664:	88ee                	mv	a7,s11
    1666:	886a                	mv	a6,s10
    1668:	87e6                	mv	a5,s9
    166a:	4701                	li	a4,0
    166c:	4681                	li	a3,0
    166e:	864a                	mv	a2,s2
    1670:	f1843583          	ld	a1,-232(s0)
    1674:	0000b517          	auipc	a0,0xb
    1678:	f9c50513          	addi	a0,a0,-100 # c610 <stats_a>
    167c:	bbdfe0ef          	jal	238 <sum_by_name>
    sum_by_name(stats_b, n2, singletons[s], LOCK_TYPE_SPIN, 0, &a2, &s2, &w2, &h2);
    1680:	f5840793          	addi	a5,s0,-168
    1684:	e03e                	sd	a5,0(sp)
    1686:	88de                	mv	a7,s7
    1688:	885a                	mv	a6,s6
    168a:	f4040793          	addi	a5,s0,-192
    168e:	4701                	li	a4,0
    1690:	4681                	li	a3,0
    1692:	864a                	mv	a2,s2
    1694:	85d6                	mv	a1,s5
    1696:	00003517          	auipc	a0,0x3
    169a:	f7a50513          	addi	a0,a0,-134 # 4610 <stats_b>
    169e:	b9bfe0ef          	jal	238 <sum_by_name>
    ASSERT(a2 >= a1 && s2 >= s1 && w2 >= w1 && h2 >= h1,
    16a2:	f4043a03          	ld	s4,-192(s0)
    16a6:	f2043983          	ld	s3,-224(s0)
    16aa:	f73a62e3          	bltu	s4,s3,160e <test_monotonic_static_locks+0xe8>
    16ae:	f4843703          	ld	a4,-184(s0)
    16b2:	f2843783          	ld	a5,-216(s0)
    16b6:	f4f76ce3          	bltu	a4,a5,160e <test_monotonic_static_locks+0xe8>
    16ba:	f5043703          	ld	a4,-176(s0)
    16be:	f3043783          	ld	a5,-208(s0)
    16c2:	f4f766e3          	bltu	a4,a5,160e <test_monotonic_static_locks+0xe8>
    16c6:	f5843703          	ld	a4,-168(s0)
    16ca:	f3843783          	ld	a5,-200(s0)
    16ce:	f4f760e3          	bltu	a4,a5,160e <test_monotonic_static_locks+0xe8>
    if (strcmp(singletons[s], "time") == 0)
    16d2:	00002597          	auipc	a1,0x2
    16d6:	81658593          	addi	a1,a1,-2026 # 2ee8 <malloc+0xcec>
    16da:	854a                	mv	a0,s2
    16dc:	310000ef          	jal	19ec <strcmp>
      ASSERT(a2 > a1, "tickslock (time) advanced across pause(5)");
    16e0:	f53a1ae3          	bne	s4,s3,1634 <test_monotonic_static_locks+0x10e>
    16e4:	f921                	bnez	a0,1634 <test_monotonic_static_locks+0x10e>
    16e6:	16800693          	li	a3,360
    16ea:	00001617          	auipc	a2,0x1
    16ee:	c0660613          	addi	a2,a2,-1018 # 22f0 <malloc+0xf4>
    16f2:	00001597          	auipc	a1,0x1
    16f6:	7fe58593          	addi	a1,a1,2046 # 2ef0 <malloc+0xcf4>
    16fa:	00001517          	auipc	a0,0x1
    16fe:	c2e50513          	addi	a0,a0,-978 # 2328 <malloc+0x12c>
    1702:	243000ef          	jal	2144 <printf>
    1706:	4505                	li	a0,1
    1708:	56a000ef          	jal	1c72 <exit>
  printf("[TC-008] PASS: Monotonicity invariant verified on static kernel locks.\n");
    170c:	00002517          	auipc	a0,0x2
    1710:	81450513          	addi	a0,a0,-2028 # 2f20 <malloc+0xd24>
    1714:	231000ef          	jal	2144 <printf>
}
    1718:	70ee                	ld	ra,248(sp)
    171a:	744e                	ld	s0,240(sp)
    171c:	74ae                	ld	s1,232(sp)
    171e:	790e                	ld	s2,224(sp)
    1720:	69ee                	ld	s3,216(sp)
    1722:	6a4e                	ld	s4,208(sp)
    1724:	6aae                	ld	s5,200(sp)
    1726:	6b0e                	ld	s6,192(sp)
    1728:	7bea                	ld	s7,184(sp)
    172a:	7c4a                	ld	s8,176(sp)
    172c:	7caa                	ld	s9,168(sp)
    172e:	7d0a                	ld	s10,160(sp)
    1730:	6dea                	ld	s11,152(sp)
    1732:	6111                	addi	sp,sp,256
    1734:	8082                	ret

0000000000001736 <test_invalid_args_and_null>:
{
    1736:	1141                	addi	sp,sp,-16
    1738:	e406                	sd	ra,8(sp)
    173a:	e022                	sd	s0,0(sp)
    173c:	0800                	addi	s0,sp,16
  ASSERT(lockstat((struct lock_stat *)0, 16) == -1, "NULL buf rejected");
    173e:	45c1                	li	a1,16
    1740:	4501                	li	a0,0
    1742:	63e000ef          	jal	1d80 <lockstat>
    1746:	57fd                	li	a5,-1
    1748:	06f51c63          	bne	a0,a5,17c0 <test_invalid_args_and_null+0x8a>
  ASSERT(lockstat((struct lock_stat *)0, 0) == -1, "NULL buf and max=0 rejected");
    174c:	4581                	li	a1,0
    174e:	4501                	li	a0,0
    1750:	630000ef          	jal	1d80 <lockstat>
    1754:	57fd                	li	a5,-1
    1756:	08f51863          	bne	a0,a5,17e6 <test_invalid_args_and_null+0xb0>
  ASSERT(lockstat(stats_a, 0) == -1, "max == 0 rejected");
    175a:	4581                	li	a1,0
    175c:	0000b517          	auipc	a0,0xb
    1760:	eb450513          	addi	a0,a0,-332 # c610 <stats_a>
    1764:	61c000ef          	jal	1d80 <lockstat>
    1768:	57fd                	li	a5,-1
    176a:	0af51163          	bne	a0,a5,180c <test_invalid_args_and_null+0xd6>
  ASSERT(lockstat(stats_a, -1) == -1, "max == -1 rejected");
    176e:	55fd                	li	a1,-1
    1770:	0000b517          	auipc	a0,0xb
    1774:	ea050513          	addi	a0,a0,-352 # c610 <stats_a>
    1778:	608000ef          	jal	1d80 <lockstat>
    177c:	57fd                	li	a5,-1
    177e:	0af51a63          	bne	a0,a5,1832 <test_invalid_args_and_null+0xfc>
  ASSERT(lockstat(stats_a, -100) == -1, "max == -100 rejected");
    1782:	f9c00593          	li	a1,-100
    1786:	0000b517          	auipc	a0,0xb
    178a:	e8a50513          	addi	a0,a0,-374 # c610 <stats_a>
    178e:	5f2000ef          	jal	1d80 <lockstat>
    1792:	57fd                	li	a5,-1
    1794:	0cf51263          	bne	a0,a5,1858 <test_invalid_args_and_null+0x122>
  ASSERT(lockstat(stats_a, MAX_LOCK_STATS) > 0,
    1798:	20000593          	li	a1,512
    179c:	0000b517          	auipc	a0,0xb
    17a0:	e7450513          	addi	a0,a0,-396 # c610 <stats_a>
    17a4:	5dc000ef          	jal	1d80 <lockstat>
    17a8:	0ca05b63          	blez	a0,187e <test_invalid_args_and_null+0x148>
  printf("[TC-009] PASS: NULL buffer and non-positive max arguments rejected cleanly with -1.\n");
    17ac:	00002517          	auipc	a0,0x2
    17b0:	87c50513          	addi	a0,a0,-1924 # 3028 <malloc+0xe2c>
    17b4:	191000ef          	jal	2144 <printf>
}
    17b8:	60a2                	ld	ra,8(sp)
    17ba:	6402                	ld	s0,0(sp)
    17bc:	0141                	addi	sp,sp,16
    17be:	8082                	ret
  ASSERT(lockstat((struct lock_stat *)0, 16) == -1, "NULL buf rejected");
    17c0:	17100693          	li	a3,369
    17c4:	00001617          	auipc	a2,0x1
    17c8:	b2c60613          	addi	a2,a2,-1236 # 22f0 <malloc+0xf4>
    17cc:	00001597          	auipc	a1,0x1
    17d0:	79c58593          	addi	a1,a1,1948 # 2f68 <malloc+0xd6c>
    17d4:	00001517          	auipc	a0,0x1
    17d8:	b5450513          	addi	a0,a0,-1196 # 2328 <malloc+0x12c>
    17dc:	169000ef          	jal	2144 <printf>
    17e0:	4505                	li	a0,1
    17e2:	490000ef          	jal	1c72 <exit>
  ASSERT(lockstat((struct lock_stat *)0, 0) == -1, "NULL buf and max=0 rejected");
    17e6:	17200693          	li	a3,370
    17ea:	00001617          	auipc	a2,0x1
    17ee:	b0660613          	addi	a2,a2,-1274 # 22f0 <malloc+0xf4>
    17f2:	00001597          	auipc	a1,0x1
    17f6:	78e58593          	addi	a1,a1,1934 # 2f80 <malloc+0xd84>
    17fa:	00001517          	auipc	a0,0x1
    17fe:	b2e50513          	addi	a0,a0,-1234 # 2328 <malloc+0x12c>
    1802:	143000ef          	jal	2144 <printf>
    1806:	4505                	li	a0,1
    1808:	46a000ef          	jal	1c72 <exit>
  ASSERT(lockstat(stats_a, 0) == -1, "max == 0 rejected");
    180c:	17300693          	li	a3,371
    1810:	00001617          	auipc	a2,0x1
    1814:	ae060613          	addi	a2,a2,-1312 # 22f0 <malloc+0xf4>
    1818:	00001597          	auipc	a1,0x1
    181c:	78858593          	addi	a1,a1,1928 # 2fa0 <malloc+0xda4>
    1820:	00001517          	auipc	a0,0x1
    1824:	b0850513          	addi	a0,a0,-1272 # 2328 <malloc+0x12c>
    1828:	11d000ef          	jal	2144 <printf>
    182c:	4505                	li	a0,1
    182e:	444000ef          	jal	1c72 <exit>
  ASSERT(lockstat(stats_a, -1) == -1, "max == -1 rejected");
    1832:	17400693          	li	a3,372
    1836:	00001617          	auipc	a2,0x1
    183a:	aba60613          	addi	a2,a2,-1350 # 22f0 <malloc+0xf4>
    183e:	00001597          	auipc	a1,0x1
    1842:	77a58593          	addi	a1,a1,1914 # 2fb8 <malloc+0xdbc>
    1846:	00001517          	auipc	a0,0x1
    184a:	ae250513          	addi	a0,a0,-1310 # 2328 <malloc+0x12c>
    184e:	0f7000ef          	jal	2144 <printf>
    1852:	4505                	li	a0,1
    1854:	41e000ef          	jal	1c72 <exit>
  ASSERT(lockstat(stats_a, -100) == -1, "max == -100 rejected");
    1858:	17500693          	li	a3,373
    185c:	00001617          	auipc	a2,0x1
    1860:	a9460613          	addi	a2,a2,-1388 # 22f0 <malloc+0xf4>
    1864:	00001597          	auipc	a1,0x1
    1868:	76c58593          	addi	a1,a1,1900 # 2fd0 <malloc+0xdd4>
    186c:	00001517          	auipc	a0,0x1
    1870:	abc50513          	addi	a0,a0,-1348 # 2328 <malloc+0x12c>
    1874:	0d1000ef          	jal	2144 <printf>
    1878:	4505                	li	a0,1
    187a:	3f8000ef          	jal	1c72 <exit>
  ASSERT(lockstat(stats_a, MAX_LOCK_STATS) > 0,
    187e:	17700693          	li	a3,375
    1882:	00001617          	auipc	a2,0x1
    1886:	a6e60613          	addi	a2,a2,-1426 # 22f0 <malloc+0xf4>
    188a:	00001597          	auipc	a1,0x1
    188e:	75e58593          	addi	a1,a1,1886 # 2fe8 <malloc+0xdec>
    1892:	00001517          	auipc	a0,0x1
    1896:	a9650513          	addi	a0,a0,-1386 # 2328 <malloc+0x12c>
    189a:	0ab000ef          	jal	2144 <printf>
    189e:	4505                	li	a0,1
    18a0:	3d2000ef          	jal	1c72 <exit>

00000000000018a4 <main>:

int
main(int argc, char *argv[])
{
    18a4:	1101                	addi	sp,sp,-32
    18a6:	ec06                	sd	ra,24(sp)
    18a8:	e822                	sd	s0,16(sp)
    18aa:	1000                	addi	s0,sp,32
  printf("=== RUNNING MODULE 8 TEST SUITE (lockstattest) ===\n");
    18ac:	00001517          	auipc	a0,0x1
    18b0:	7d450513          	addi	a0,a0,2004 # 3080 <malloc+0xe84>
    18b4:	091000ef          	jal	2144 <printf>

  test_syscall_wiring();
    18b8:	ac7fe0ef          	jal	37e <test_syscall_wiring>
  test_baseline_spinlocks();
    18bc:	b2ffe0ef          	jal	3ea <test_baseline_spinlocks>
  test_sleeplock_registration();
    18c0:	cdffe0ef          	jal	59e <test_sleeplock_registration>
  test_spinlock_acq_and_hold();
    18c4:	e7dfe0ef          	jal	740 <test_spinlock_acq_and_hold>
  test_sleeplock_acq_and_hold();
    18c8:	97eff0ef          	jal	a46 <test_sleeplock_acq_and_hold>
  test_smp_contention_stress();
    18cc:	caeff0ef          	jal	d7a <test_smp_contention_stress>
  test_bounded_truncation();
    18d0:	823ff0ef          	jal	10f2 <test_bounded_truncation>
  test_dynamic_pipe_lifecycle();
    18d4:	963ff0ef          	jal	1236 <test_dynamic_pipe_lifecycle>
  test_monotonic_static_locks();
    18d8:	c4fff0ef          	jal	1526 <test_monotonic_static_locks>
  test_invalid_args_and_null();
    18dc:	e5bff0ef          	jal	1736 <test_invalid_args_and_null>
  test_invalid_pointers();
    18e0:	f7afe0ef          	jal	5a <test_invalid_pointers>

  int n_final = lockstat(stats_a, MAX_LOCK_STATS);
    18e4:	20000593          	li	a1,512
    18e8:	0000b517          	auipc	a0,0xb
    18ec:	d2850513          	addi	a0,a0,-728 # c610 <stats_a>
    18f0:	490000ef          	jal	1d80 <lockstat>
  ASSERT(n_final > 0, "final snapshot succeeds");
    18f4:	0aa05063          	blez	a0,1994 <main+0xf0>
    18f8:	e426                	sd	s1,8(sp)
    18fa:	84aa                	mv	s1,a0
  printf("  [LOCKSTAT] Final summary (%d locks):\n", n_final);
    18fc:	85aa                	mv	a1,a0
    18fe:	00001517          	auipc	a0,0x1
    1902:	7d250513          	addi	a0,a0,2002 # 30d0 <malloc+0xed4>
    1906:	03f000ef          	jal	2144 <printf>
  print_lock_group(stats_a, n_final, "kmem", LOCK_TYPE_SPIN);
    190a:	4681                	li	a3,0
    190c:	00001617          	auipc	a2,0x1
    1910:	efc60613          	addi	a2,a2,-260 # 2808 <malloc+0x60c>
    1914:	85a6                	mv	a1,s1
    1916:	0000b517          	auipc	a0,0xb
    191a:	cfa50513          	addi	a0,a0,-774 # c610 <stats_a>
    191e:	9e3fe0ef          	jal	300 <print_lock_group>
  print_lock_group(stats_a, n_final, "proc", LOCK_TYPE_SPIN);
    1922:	4681                	li	a3,0
    1924:	00001617          	auipc	a2,0x1
    1928:	eec60613          	addi	a2,a2,-276 # 2810 <malloc+0x614>
    192c:	85a6                	mv	a1,s1
    192e:	0000b517          	auipc	a0,0xb
    1932:	ce250513          	addi	a0,a0,-798 # c610 <stats_a>
    1936:	9cbfe0ef          	jal	300 <print_lock_group>
  print_lock_group(stats_a, n_final, "bcache", LOCK_TYPE_SPIN);
    193a:	4681                	li	a3,0
    193c:	00001617          	auipc	a2,0x1
    1940:	7bc60613          	addi	a2,a2,1980 # 30f8 <malloc+0xefc>
    1944:	85a6                	mv	a1,s1
    1946:	0000b517          	auipc	a0,0xb
    194a:	cca50513          	addi	a0,a0,-822 # c610 <stats_a>
    194e:	9b3fe0ef          	jal	300 <print_lock_group>
  print_lock_group(stats_a, n_final, "buffer", LOCK_TYPE_SLEEP);
    1952:	4685                	li	a3,1
    1954:	00001617          	auipc	a2,0x1
    1958:	d8460613          	addi	a2,a2,-636 # 26d8 <malloc+0x4dc>
    195c:	85a6                	mv	a1,s1
    195e:	0000b517          	auipc	a0,0xb
    1962:	cb250513          	addi	a0,a0,-846 # c610 <stats_a>
    1966:	99bfe0ef          	jal	300 <print_lock_group>
  print_lock_group(stats_a, n_final, "inode", LOCK_TYPE_SLEEP);
    196a:	4685                	li	a3,1
    196c:	00001617          	auipc	a2,0x1
    1970:	d7460613          	addi	a2,a2,-652 # 26e0 <malloc+0x4e4>
    1974:	85a6                	mv	a1,s1
    1976:	0000b517          	auipc	a0,0xb
    197a:	c9a50513          	addi	a0,a0,-870 # c610 <stats_a>
    197e:	983fe0ef          	jal	300 <print_lock_group>

  printf("=== ALL MODULE 8 TESTS PASSED ===\n");
    1982:	00001517          	auipc	a0,0x1
    1986:	77e50513          	addi	a0,a0,1918 # 3100 <malloc+0xf04>
    198a:	7ba000ef          	jal	2144 <printf>
  exit(0);
    198e:	4501                	li	a0,0
    1990:	2e2000ef          	jal	1c72 <exit>
    1994:	e426                	sd	s1,8(sp)
  ASSERT(n_final > 0, "final snapshot succeeds");
    1996:	1a500693          	li	a3,421
    199a:	00001617          	auipc	a2,0x1
    199e:	95660613          	addi	a2,a2,-1706 # 22f0 <malloc+0xf4>
    19a2:	00001597          	auipc	a1,0x1
    19a6:	71658593          	addi	a1,a1,1814 # 30b8 <malloc+0xebc>
    19aa:	00001517          	auipc	a0,0x1
    19ae:	97e50513          	addi	a0,a0,-1666 # 2328 <malloc+0x12c>
    19b2:	792000ef          	jal	2144 <printf>
    19b6:	4505                	li	a0,1
    19b8:	2ba000ef          	jal	1c72 <exit>

00000000000019bc <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    19bc:	1141                	addi	sp,sp,-16
    19be:	e406                	sd	ra,8(sp)
    19c0:	e022                	sd	s0,0(sp)
    19c2:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    19c4:	ee1ff0ef          	jal	18a4 <main>
  exit(r);
    19c8:	2aa000ef          	jal	1c72 <exit>

00000000000019cc <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
    19cc:	1141                	addi	sp,sp,-16
    19ce:	e406                	sd	ra,8(sp)
    19d0:	e022                	sd	s0,0(sp)
    19d2:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
    19d4:	87aa                	mv	a5,a0
    19d6:	0585                	addi	a1,a1,1
    19d8:	0785                	addi	a5,a5,1
    19da:	fff5c703          	lbu	a4,-1(a1)
    19de:	fee78fa3          	sb	a4,-1(a5)
    19e2:	fb75                	bnez	a4,19d6 <strcpy+0xa>
    ;
  return os;
}
    19e4:	60a2                	ld	ra,8(sp)
    19e6:	6402                	ld	s0,0(sp)
    19e8:	0141                	addi	sp,sp,16
    19ea:	8082                	ret

00000000000019ec <strcmp>:

int
strcmp(const char *p, const char *q)
{
    19ec:	1141                	addi	sp,sp,-16
    19ee:	e406                	sd	ra,8(sp)
    19f0:	e022                	sd	s0,0(sp)
    19f2:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
    19f4:	00054783          	lbu	a5,0(a0)
    19f8:	cb91                	beqz	a5,1a0c <strcmp+0x20>
    19fa:	0005c703          	lbu	a4,0(a1)
    19fe:	00f71763          	bne	a4,a5,1a0c <strcmp+0x20>
    p++, q++;
    1a02:	0505                	addi	a0,a0,1
    1a04:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
    1a06:	00054783          	lbu	a5,0(a0)
    1a0a:	fbe5                	bnez	a5,19fa <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
    1a0c:	0005c503          	lbu	a0,0(a1)
}
    1a10:	40a7853b          	subw	a0,a5,a0
    1a14:	60a2                	ld	ra,8(sp)
    1a16:	6402                	ld	s0,0(sp)
    1a18:	0141                	addi	sp,sp,16
    1a1a:	8082                	ret

0000000000001a1c <strlen>:

uint
strlen(const char *s)
{
    1a1c:	1141                	addi	sp,sp,-16
    1a1e:	e406                	sd	ra,8(sp)
    1a20:	e022                	sd	s0,0(sp)
    1a22:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    1a24:	00054783          	lbu	a5,0(a0)
    1a28:	cf91                	beqz	a5,1a44 <strlen+0x28>
    1a2a:	00150793          	addi	a5,a0,1
    1a2e:	86be                	mv	a3,a5
    1a30:	0785                	addi	a5,a5,1
    1a32:	fff7c703          	lbu	a4,-1(a5)
    1a36:	ff65                	bnez	a4,1a2e <strlen+0x12>
    1a38:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    1a3c:	60a2                	ld	ra,8(sp)
    1a3e:	6402                	ld	s0,0(sp)
    1a40:	0141                	addi	sp,sp,16
    1a42:	8082                	ret
  for (n = 0; s[n]; n++)
    1a44:	4501                	li	a0,0
    1a46:	bfdd                	j	1a3c <strlen+0x20>

0000000000001a48 <memset>:

void *
memset(void *dst, int c, uint n)
{
    1a48:	1141                	addi	sp,sp,-16
    1a4a:	e406                	sd	ra,8(sp)
    1a4c:	e022                	sd	s0,0(sp)
    1a4e:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    1a50:	ca19                	beqz	a2,1a66 <memset+0x1e>
    1a52:	87aa                	mv	a5,a0
    1a54:	1602                	slli	a2,a2,0x20
    1a56:	9201                	srli	a2,a2,0x20
    1a58:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    1a5c:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    1a60:	0785                	addi	a5,a5,1
    1a62:	fee79de3          	bne	a5,a4,1a5c <memset+0x14>
  }
  return dst;
}
    1a66:	60a2                	ld	ra,8(sp)
    1a68:	6402                	ld	s0,0(sp)
    1a6a:	0141                	addi	sp,sp,16
    1a6c:	8082                	ret

0000000000001a6e <strchr>:

char *
strchr(const char *s, char c)
{
    1a6e:	1141                	addi	sp,sp,-16
    1a70:	e406                	sd	ra,8(sp)
    1a72:	e022                	sd	s0,0(sp)
    1a74:	0800                	addi	s0,sp,16
  for (; *s; s++)
    1a76:	00054783          	lbu	a5,0(a0)
    1a7a:	cf81                	beqz	a5,1a92 <strchr+0x24>
    if (*s == c)
    1a7c:	00f58763          	beq	a1,a5,1a8a <strchr+0x1c>
  for (; *s; s++)
    1a80:	0505                	addi	a0,a0,1
    1a82:	00054783          	lbu	a5,0(a0)
    1a86:	fbfd                	bnez	a5,1a7c <strchr+0xe>
      return (char *)s;
  return 0;
    1a88:	4501                	li	a0,0
}
    1a8a:	60a2                	ld	ra,8(sp)
    1a8c:	6402                	ld	s0,0(sp)
    1a8e:	0141                	addi	sp,sp,16
    1a90:	8082                	ret
  return 0;
    1a92:	4501                	li	a0,0
    1a94:	bfdd                	j	1a8a <strchr+0x1c>

0000000000001a96 <gets>:

char *
gets(char *buf, int max)
{
    1a96:	711d                	addi	sp,sp,-96
    1a98:	ec86                	sd	ra,88(sp)
    1a9a:	e8a2                	sd	s0,80(sp)
    1a9c:	e4a6                	sd	s1,72(sp)
    1a9e:	e0ca                	sd	s2,64(sp)
    1aa0:	fc4e                	sd	s3,56(sp)
    1aa2:	f852                	sd	s4,48(sp)
    1aa4:	f456                	sd	s5,40(sp)
    1aa6:	f05a                	sd	s6,32(sp)
    1aa8:	ec5e                	sd	s7,24(sp)
    1aaa:	e862                	sd	s8,16(sp)
    1aac:	1080                	addi	s0,sp,96
    1aae:	8baa                	mv	s7,a0
    1ab0:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
    1ab2:	892a                	mv	s2,a0
    1ab4:	4481                	li	s1,0
    cc = read(0, &c, 1);
    1ab6:	faf40b13          	addi	s6,s0,-81
    1aba:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
    1abc:	8c26                	mv	s8,s1
    1abe:	0014899b          	addiw	s3,s1,1
    1ac2:	84ce                	mv	s1,s3
    1ac4:	0349d463          	bge	s3,s4,1aec <gets+0x56>
    cc = read(0, &c, 1);
    1ac8:	8656                	mv	a2,s5
    1aca:	85da                	mv	a1,s6
    1acc:	4501                	li	a0,0
    1ace:	1bc000ef          	jal	1c8a <read>
    if (cc < 1)
    1ad2:	00a05d63          	blez	a0,1aec <gets+0x56>
      break;
    buf[i++] = c;
    1ad6:	faf44783          	lbu	a5,-81(s0)
    1ada:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
    1ade:	0905                	addi	s2,s2,1
    1ae0:	ff678713          	addi	a4,a5,-10
    1ae4:	c319                	beqz	a4,1aea <gets+0x54>
    1ae6:	17cd                	addi	a5,a5,-13
    1ae8:	fbf1                	bnez	a5,1abc <gets+0x26>
    buf[i++] = c;
    1aea:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
    1aec:	9c5e                	add	s8,s8,s7
    1aee:	000c0023          	sb	zero,0(s8) # fffffffffffff000 <base+0xfffffffffffea9f0>
  return buf;
}
    1af2:	855e                	mv	a0,s7
    1af4:	60e6                	ld	ra,88(sp)
    1af6:	6446                	ld	s0,80(sp)
    1af8:	64a6                	ld	s1,72(sp)
    1afa:	6906                	ld	s2,64(sp)
    1afc:	79e2                	ld	s3,56(sp)
    1afe:	7a42                	ld	s4,48(sp)
    1b00:	7aa2                	ld	s5,40(sp)
    1b02:	7b02                	ld	s6,32(sp)
    1b04:	6be2                	ld	s7,24(sp)
    1b06:	6c42                	ld	s8,16(sp)
    1b08:	6125                	addi	sp,sp,96
    1b0a:	8082                	ret

0000000000001b0c <stat>:

int
stat(const char *n, struct stat *st)
{
    1b0c:	1101                	addi	sp,sp,-32
    1b0e:	ec06                	sd	ra,24(sp)
    1b10:	e822                	sd	s0,16(sp)
    1b12:	e04a                	sd	s2,0(sp)
    1b14:	1000                	addi	s0,sp,32
    1b16:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    1b18:	4581                	li	a1,0
    1b1a:	198000ef          	jal	1cb2 <open>
  if (fd < 0)
    1b1e:	02054263          	bltz	a0,1b42 <stat+0x36>
    1b22:	e426                	sd	s1,8(sp)
    1b24:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    1b26:	85ca                	mv	a1,s2
    1b28:	1a2000ef          	jal	1cca <fstat>
    1b2c:	892a                	mv	s2,a0
  close(fd);
    1b2e:	8526                	mv	a0,s1
    1b30:	16a000ef          	jal	1c9a <close>
  return r;
    1b34:	64a2                	ld	s1,8(sp)
}
    1b36:	854a                	mv	a0,s2
    1b38:	60e2                	ld	ra,24(sp)
    1b3a:	6442                	ld	s0,16(sp)
    1b3c:	6902                	ld	s2,0(sp)
    1b3e:	6105                	addi	sp,sp,32
    1b40:	8082                	ret
    return -1;
    1b42:	57fd                	li	a5,-1
    1b44:	893e                	mv	s2,a5
    1b46:	bfc5                	j	1b36 <stat+0x2a>

0000000000001b48 <atoi>:

int
atoi(const char *s)
{
    1b48:	1141                	addi	sp,sp,-16
    1b4a:	e406                	sd	ra,8(sp)
    1b4c:	e022                	sd	s0,0(sp)
    1b4e:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
    1b50:	00054683          	lbu	a3,0(a0)
    1b54:	fd06879b          	addiw	a5,a3,-48
    1b58:	0ff7f793          	zext.b	a5,a5
    1b5c:	4625                	li	a2,9
    1b5e:	02f66963          	bltu	a2,a5,1b90 <atoi+0x48>
    1b62:	872a                	mv	a4,a0
  n = 0;
    1b64:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
    1b66:	0705                	addi	a4,a4,1
    1b68:	0025179b          	slliw	a5,a0,0x2
    1b6c:	9fa9                	addw	a5,a5,a0
    1b6e:	0017979b          	slliw	a5,a5,0x1
    1b72:	9fb5                	addw	a5,a5,a3
    1b74:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
    1b78:	00074683          	lbu	a3,0(a4)
    1b7c:	fd06879b          	addiw	a5,a3,-48
    1b80:	0ff7f793          	zext.b	a5,a5
    1b84:	fef671e3          	bgeu	a2,a5,1b66 <atoi+0x1e>
  return n;
}
    1b88:	60a2                	ld	ra,8(sp)
    1b8a:	6402                	ld	s0,0(sp)
    1b8c:	0141                	addi	sp,sp,16
    1b8e:	8082                	ret
  n = 0;
    1b90:	4501                	li	a0,0
    1b92:	bfdd                	j	1b88 <atoi+0x40>

0000000000001b94 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
    1b94:	1141                	addi	sp,sp,-16
    1b96:	e406                	sd	ra,8(sp)
    1b98:	e022                	sd	s0,0(sp)
    1b9a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    1b9c:	02b57563          	bgeu	a0,a1,1bc6 <memmove+0x32>
    while (n-- > 0)
    1ba0:	00c05f63          	blez	a2,1bbe <memmove+0x2a>
    1ba4:	1602                	slli	a2,a2,0x20
    1ba6:	9201                	srli	a2,a2,0x20
    1ba8:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    1bac:	872a                	mv	a4,a0
      *dst++ = *src++;
    1bae:	0585                	addi	a1,a1,1
    1bb0:	0705                	addi	a4,a4,1
    1bb2:	fff5c683          	lbu	a3,-1(a1)
    1bb6:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    1bba:	fee79ae3          	bne	a5,a4,1bae <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    1bbe:	60a2                	ld	ra,8(sp)
    1bc0:	6402                	ld	s0,0(sp)
    1bc2:	0141                	addi	sp,sp,16
    1bc4:	8082                	ret
    while (n-- > 0)
    1bc6:	fec05ce3          	blez	a2,1bbe <memmove+0x2a>
    dst += n;
    1bca:	00c50733          	add	a4,a0,a2
    src += n;
    1bce:	95b2                	add	a1,a1,a2
    1bd0:	fff6079b          	addiw	a5,a2,-1
    1bd4:	1782                	slli	a5,a5,0x20
    1bd6:	9381                	srli	a5,a5,0x20
    1bd8:	fff7c793          	not	a5,a5
    1bdc:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    1bde:	15fd                	addi	a1,a1,-1
    1be0:	177d                	addi	a4,a4,-1
    1be2:	0005c683          	lbu	a3,0(a1)
    1be6:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
    1bea:	fef71ae3          	bne	a4,a5,1bde <memmove+0x4a>
    1bee:	bfc1                	j	1bbe <memmove+0x2a>

0000000000001bf0 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    1bf0:	1141                	addi	sp,sp,-16
    1bf2:	e406                	sd	ra,8(sp)
    1bf4:	e022                	sd	s0,0(sp)
    1bf6:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    1bf8:	c61d                	beqz	a2,1c26 <memcmp+0x36>
    1bfa:	1602                	slli	a2,a2,0x20
    1bfc:	9201                	srli	a2,a2,0x20
    1bfe:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
    1c02:	00054783          	lbu	a5,0(a0)
    1c06:	0005c703          	lbu	a4,0(a1)
    1c0a:	00e79863          	bne	a5,a4,1c1a <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
    1c0e:	0505                	addi	a0,a0,1
    p2++;
    1c10:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    1c12:	fed518e3          	bne	a0,a3,1c02 <memcmp+0x12>
  }
  return 0;
    1c16:	4501                	li	a0,0
    1c18:	a019                	j	1c1e <memcmp+0x2e>
      return *p1 - *p2;
    1c1a:	40e7853b          	subw	a0,a5,a4
}
    1c1e:	60a2                	ld	ra,8(sp)
    1c20:	6402                	ld	s0,0(sp)
    1c22:	0141                	addi	sp,sp,16
    1c24:	8082                	ret
  return 0;
    1c26:	4501                	li	a0,0
    1c28:	bfdd                	j	1c1e <memcmp+0x2e>

0000000000001c2a <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    1c2a:	1141                	addi	sp,sp,-16
    1c2c:	e406                	sd	ra,8(sp)
    1c2e:	e022                	sd	s0,0(sp)
    1c30:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    1c32:	f63ff0ef          	jal	1b94 <memmove>
}
    1c36:	60a2                	ld	ra,8(sp)
    1c38:	6402                	ld	s0,0(sp)
    1c3a:	0141                	addi	sp,sp,16
    1c3c:	8082                	ret

0000000000001c3e <sbrk>:

char *
sbrk(int n)
{
    1c3e:	1141                	addi	sp,sp,-16
    1c40:	e406                	sd	ra,8(sp)
    1c42:	e022                	sd	s0,0(sp)
    1c44:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    1c46:	4585                	li	a1,1
    1c48:	0b2000ef          	jal	1cfa <sys_sbrk>
}
    1c4c:	60a2                	ld	ra,8(sp)
    1c4e:	6402                	ld	s0,0(sp)
    1c50:	0141                	addi	sp,sp,16
    1c52:	8082                	ret

0000000000001c54 <sbrklazy>:

char *
sbrklazy(int n)
{
    1c54:	1141                	addi	sp,sp,-16
    1c56:	e406                	sd	ra,8(sp)
    1c58:	e022                	sd	s0,0(sp)
    1c5a:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    1c5c:	4589                	li	a1,2
    1c5e:	09c000ef          	jal	1cfa <sys_sbrk>
}
    1c62:	60a2                	ld	ra,8(sp)
    1c64:	6402                	ld	s0,0(sp)
    1c66:	0141                	addi	sp,sp,16
    1c68:	8082                	ret

0000000000001c6a <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    1c6a:	4885                	li	a7,1
 ecall
    1c6c:	00000073          	ecall
 ret
    1c70:	8082                	ret

0000000000001c72 <exit>:
.global exit
exit:
 li a7, SYS_exit
    1c72:	4889                	li	a7,2
 ecall
    1c74:	00000073          	ecall
 ret
    1c78:	8082                	ret

0000000000001c7a <wait>:
.global wait
wait:
 li a7, SYS_wait
    1c7a:	488d                	li	a7,3
 ecall
    1c7c:	00000073          	ecall
 ret
    1c80:	8082                	ret

0000000000001c82 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    1c82:	4891                	li	a7,4
 ecall
    1c84:	00000073          	ecall
 ret
    1c88:	8082                	ret

0000000000001c8a <read>:
.global read
read:
 li a7, SYS_read
    1c8a:	4895                	li	a7,5
 ecall
    1c8c:	00000073          	ecall
 ret
    1c90:	8082                	ret

0000000000001c92 <write>:
.global write
write:
 li a7, SYS_write
    1c92:	48c1                	li	a7,16
 ecall
    1c94:	00000073          	ecall
 ret
    1c98:	8082                	ret

0000000000001c9a <close>:
.global close
close:
 li a7, SYS_close
    1c9a:	48d5                	li	a7,21
 ecall
    1c9c:	00000073          	ecall
 ret
    1ca0:	8082                	ret

0000000000001ca2 <kill>:
.global kill
kill:
 li a7, SYS_kill
    1ca2:	4899                	li	a7,6
 ecall
    1ca4:	00000073          	ecall
 ret
    1ca8:	8082                	ret

0000000000001caa <exec>:
.global exec
exec:
 li a7, SYS_exec
    1caa:	489d                	li	a7,7
 ecall
    1cac:	00000073          	ecall
 ret
    1cb0:	8082                	ret

0000000000001cb2 <open>:
.global open
open:
 li a7, SYS_open
    1cb2:	48bd                	li	a7,15
 ecall
    1cb4:	00000073          	ecall
 ret
    1cb8:	8082                	ret

0000000000001cba <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    1cba:	48c5                	li	a7,17
 ecall
    1cbc:	00000073          	ecall
 ret
    1cc0:	8082                	ret

0000000000001cc2 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    1cc2:	48c9                	li	a7,18
 ecall
    1cc4:	00000073          	ecall
 ret
    1cc8:	8082                	ret

0000000000001cca <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    1cca:	48a1                	li	a7,8
 ecall
    1ccc:	00000073          	ecall
 ret
    1cd0:	8082                	ret

0000000000001cd2 <link>:
.global link
link:
 li a7, SYS_link
    1cd2:	48cd                	li	a7,19
 ecall
    1cd4:	00000073          	ecall
 ret
    1cd8:	8082                	ret

0000000000001cda <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    1cda:	48d1                	li	a7,20
 ecall
    1cdc:	00000073          	ecall
 ret
    1ce0:	8082                	ret

0000000000001ce2 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    1ce2:	48a5                	li	a7,9
 ecall
    1ce4:	00000073          	ecall
 ret
    1ce8:	8082                	ret

0000000000001cea <dup>:
.global dup
dup:
 li a7, SYS_dup
    1cea:	48a9                	li	a7,10
 ecall
    1cec:	00000073          	ecall
 ret
    1cf0:	8082                	ret

0000000000001cf2 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    1cf2:	48ad                	li	a7,11
 ecall
    1cf4:	00000073          	ecall
 ret
    1cf8:	8082                	ret

0000000000001cfa <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    1cfa:	48b1                	li	a7,12
 ecall
    1cfc:	00000073          	ecall
 ret
    1d00:	8082                	ret

0000000000001d02 <pause>:
.global pause
pause:
 li a7, SYS_pause
    1d02:	48b5                	li	a7,13
 ecall
    1d04:	00000073          	ecall
 ret
    1d08:	8082                	ret

0000000000001d0a <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    1d0a:	48b9                	li	a7,14
 ecall
    1d0c:	00000073          	ecall
 ret
    1d10:	8082                	ret

0000000000001d12 <sync>:
.global sync
sync:
 li a7, SYS_sync
    1d12:	48d9                	li	a7,22
 ecall
    1d14:	00000073          	ecall
 ret
    1d18:	8082                	ret

0000000000001d1a <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
    1d1a:	48dd                	li	a7,23
 ecall
    1d1c:	00000073          	ecall
 ret
    1d20:	8082                	ret

0000000000001d22 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
    1d22:	48e1                	li	a7,24
 ecall
    1d24:	00000073          	ecall
 ret
    1d28:	8082                	ret

0000000000001d2a <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
    1d2a:	48e5                	li	a7,25
 ecall
    1d2c:	00000073          	ecall
 ret
    1d30:	8082                	ret

0000000000001d32 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
    1d32:	48e9                	li	a7,26
 ecall
    1d34:	00000073          	ecall
 ret
    1d38:	8082                	ret

0000000000001d3a <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
    1d3a:	48ed                	li	a7,27
 ecall
    1d3c:	00000073          	ecall
 ret
    1d40:	8082                	ret

0000000000001d42 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
    1d42:	48f1                	li	a7,28
 ecall
    1d44:	00000073          	ecall
 ret
    1d48:	8082                	ret

0000000000001d4a <klog>:
.global klog
klog:
 li a7, SYS_klog
    1d4a:	48f5                	li	a7,29
 ecall
    1d4c:	00000073          	ecall
 ret
    1d50:	8082                	ret

0000000000001d52 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
    1d52:	48f9                	li	a7,30
 ecall
    1d54:	00000073          	ecall
 ret
    1d58:	8082                	ret

0000000000001d5a <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
    1d5a:	48fd                	li	a7,31
 ecall
    1d5c:	00000073          	ecall
 ret
    1d60:	8082                	ret

0000000000001d62 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
    1d62:	02000893          	li	a7,32
 ecall
    1d66:	00000073          	ecall
 ret
    1d6a:	8082                	ret

0000000000001d6c <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
    1d6c:	02100893          	li	a7,33
 ecall
    1d70:	00000073          	ecall
 ret
    1d74:	8082                	ret

0000000000001d76 <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
    1d76:	02200893          	li	a7,34
 ecall
    1d7a:	00000073          	ecall
 ret
    1d7e:	8082                	ret

0000000000001d80 <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
    1d80:	02300893          	li	a7,35
 ecall
    1d84:	00000073          	ecall
 ret
    1d88:	8082                	ret

0000000000001d8a <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
    1d8a:	02400893          	li	a7,36
 ecall
    1d8e:	00000073          	ecall
 ret
    1d92:	8082                	ret

0000000000001d94 <tlbstat>:
.global tlbstat
tlbstat:
 li a7, SYS_tlbstat
    1d94:	02500893          	li	a7,37
 ecall
    1d98:	00000073          	ecall
 ret
    1d9c:	8082                	ret

0000000000001d9e <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    1d9e:	1101                	addi	sp,sp,-32
    1da0:	ec06                	sd	ra,24(sp)
    1da2:	e822                	sd	s0,16(sp)
    1da4:	1000                	addi	s0,sp,32
    1da6:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    1daa:	4605                	li	a2,1
    1dac:	fef40593          	addi	a1,s0,-17
    1db0:	ee3ff0ef          	jal	1c92 <write>
}
    1db4:	60e2                	ld	ra,24(sp)
    1db6:	6442                	ld	s0,16(sp)
    1db8:	6105                	addi	sp,sp,32
    1dba:	8082                	ret

0000000000001dbc <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    1dbc:	715d                	addi	sp,sp,-80
    1dbe:	e486                	sd	ra,72(sp)
    1dc0:	e0a2                	sd	s0,64(sp)
    1dc2:	f84a                	sd	s2,48(sp)
    1dc4:	f44e                	sd	s3,40(sp)
    1dc6:	0880                	addi	s0,sp,80
    1dc8:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    1dca:	c6d1                	beqz	a3,1e56 <printint+0x9a>
    1dcc:	0805d563          	bgez	a1,1e56 <printint+0x9a>
    neg = 1;
    x = -xx;
    1dd0:	40b005b3          	neg	a1,a1
    neg = 1;
    1dd4:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    1dd6:	fb840993          	addi	s3,s0,-72
  neg = 0;
    1dda:	86ce                	mv	a3,s3
  i = 0;
    1ddc:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    1dde:	00001817          	auipc	a6,0x1
    1de2:	3ca80813          	addi	a6,a6,970 # 31a8 <digits>
    1de6:	88ba                	mv	a7,a4
    1de8:	0017051b          	addiw	a0,a4,1
    1dec:	872a                	mv	a4,a0
    1dee:	02c5f7b3          	remu	a5,a1,a2
    1df2:	97c2                	add	a5,a5,a6
    1df4:	0007c783          	lbu	a5,0(a5)
    1df8:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    1dfc:	87ae                	mv	a5,a1
    1dfe:	02c5d5b3          	divu	a1,a1,a2
    1e02:	0685                	addi	a3,a3,1
    1e04:	fec7f1e3          	bgeu	a5,a2,1de6 <printint+0x2a>
  if (neg)
    1e08:	00030c63          	beqz	t1,1e20 <printint+0x64>
    buf[i++] = '-';
    1e0c:	fd050793          	addi	a5,a0,-48
    1e10:	00878533          	add	a0,a5,s0
    1e14:	02d00793          	li	a5,45
    1e18:	fef50423          	sb	a5,-24(a0)
    1e1c:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    1e20:	02e05563          	blez	a4,1e4a <printint+0x8e>
    1e24:	fc26                	sd	s1,56(sp)
    1e26:	377d                	addiw	a4,a4,-1
    1e28:	00e984b3          	add	s1,s3,a4
    1e2c:	19fd                	addi	s3,s3,-1 # fff <test_smp_contention_stress+0x285>
    1e2e:	99ba                	add	s3,s3,a4
    1e30:	1702                	slli	a4,a4,0x20
    1e32:	9301                	srli	a4,a4,0x20
    1e34:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    1e38:	0004c583          	lbu	a1,0(s1)
    1e3c:	854a                	mv	a0,s2
    1e3e:	f61ff0ef          	jal	1d9e <putc>
  while (--i >= 0)
    1e42:	14fd                	addi	s1,s1,-1
    1e44:	ff349ae3          	bne	s1,s3,1e38 <printint+0x7c>
    1e48:	74e2                	ld	s1,56(sp)
}
    1e4a:	60a6                	ld	ra,72(sp)
    1e4c:	6406                	ld	s0,64(sp)
    1e4e:	7942                	ld	s2,48(sp)
    1e50:	79a2                	ld	s3,40(sp)
    1e52:	6161                	addi	sp,sp,80
    1e54:	8082                	ret
  neg = 0;
    1e56:	4301                	li	t1,0
    1e58:	bfbd                	j	1dd6 <printint+0x1a>

0000000000001e5a <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1e5a:	711d                	addi	sp,sp,-96
    1e5c:	ec86                	sd	ra,88(sp)
    1e5e:	e8a2                	sd	s0,80(sp)
    1e60:	e4a6                	sd	s1,72(sp)
    1e62:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    1e64:	0005c483          	lbu	s1,0(a1)
    1e68:	22048363          	beqz	s1,208e <vprintf+0x234>
    1e6c:	e0ca                	sd	s2,64(sp)
    1e6e:	fc4e                	sd	s3,56(sp)
    1e70:	f852                	sd	s4,48(sp)
    1e72:	f456                	sd	s5,40(sp)
    1e74:	f05a                	sd	s6,32(sp)
    1e76:	ec5e                	sd	s7,24(sp)
    1e78:	e862                	sd	s8,16(sp)
    1e7a:	8b2a                	mv	s6,a0
    1e7c:	8a2e                	mv	s4,a1
    1e7e:	8bb2                	mv	s7,a2
  state = 0;
    1e80:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1e82:	4901                	li	s2,0
    1e84:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1e86:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1e8a:	06400c13          	li	s8,100
    1e8e:	a00d                	j	1eb0 <vprintf+0x56>
        putc(fd, c0);
    1e90:	85a6                	mv	a1,s1
    1e92:	855a                	mv	a0,s6
    1e94:	f0bff0ef          	jal	1d9e <putc>
    1e98:	a019                	j	1e9e <vprintf+0x44>
    } else if (state == '%') {
    1e9a:	03598363          	beq	s3,s5,1ec0 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1e9e:	0019079b          	addiw	a5,s2,1
    1ea2:	893e                	mv	s2,a5
    1ea4:	873e                	mv	a4,a5
    1ea6:	97d2                	add	a5,a5,s4
    1ea8:	0007c483          	lbu	s1,0(a5)
    1eac:	1c048a63          	beqz	s1,2080 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    1eb0:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1eb4:	fe0993e3          	bnez	s3,1e9a <vprintf+0x40>
      if (c0 == '%') {
    1eb8:	fd579ce3          	bne	a5,s5,1e90 <vprintf+0x36>
        state = '%';
    1ebc:	89be                	mv	s3,a5
    1ebe:	b7c5                	j	1e9e <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    1ec0:	00ea06b3          	add	a3,s4,a4
    1ec4:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1ec8:	1c060863          	beqz	a2,2098 <vprintf+0x23e>
      if (c0 == 'd') {
    1ecc:	03878763          	beq	a5,s8,1efa <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    1ed0:	f9478693          	addi	a3,a5,-108
    1ed4:	0016b693          	seqz	a3,a3
    1ed8:	f9c60593          	addi	a1,a2,-100
    1edc:	e99d                	bnez	a1,1f12 <vprintf+0xb8>
    1ede:	ca95                	beqz	a3,1f12 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1ee0:	008b8493          	addi	s1,s7,8
    1ee4:	4685                	li	a3,1
    1ee6:	4629                	li	a2,10
    1ee8:	000bb583          	ld	a1,0(s7)
    1eec:	855a                	mv	a0,s6
    1eee:	ecfff0ef          	jal	1dbc <printint>
        i += 1;
    1ef2:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1ef4:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1ef6:	4981                	li	s3,0
    1ef8:	b75d                	j	1e9e <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1efa:	008b8493          	addi	s1,s7,8
    1efe:	4685                	li	a3,1
    1f00:	4629                	li	a2,10
    1f02:	000ba583          	lw	a1,0(s7)
    1f06:	855a                	mv	a0,s6
    1f08:	eb5ff0ef          	jal	1dbc <printint>
    1f0c:	8ba6                	mv	s7,s1
      state = 0;
    1f0e:	4981                	li	s3,0
    1f10:	b779                	j	1e9e <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1f12:	9752                	add	a4,a4,s4
    1f14:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1f18:	f9460713          	addi	a4,a2,-108
    1f1c:	00173713          	seqz	a4,a4
    1f20:	8f75                	and	a4,a4,a3
    1f22:	f9c58513          	addi	a0,a1,-100
    1f26:	18051363          	bnez	a0,20ac <vprintf+0x252>
    1f2a:	18070163          	beqz	a4,20ac <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f2e:	008b8493          	addi	s1,s7,8
    1f32:	4685                	li	a3,1
    1f34:	4629                	li	a2,10
    1f36:	000bb583          	ld	a1,0(s7)
    1f3a:	855a                	mv	a0,s6
    1f3c:	e81ff0ef          	jal	1dbc <printint>
        i += 2;
    1f40:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1f42:	8ba6                	mv	s7,s1
      state = 0;
    1f44:	4981                	li	s3,0
        i += 2;
    1f46:	bfa1                	j	1e9e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1f48:	008b8493          	addi	s1,s7,8
    1f4c:	4681                	li	a3,0
    1f4e:	4629                	li	a2,10
    1f50:	000be583          	lwu	a1,0(s7)
    1f54:	855a                	mv	a0,s6
    1f56:	e67ff0ef          	jal	1dbc <printint>
    1f5a:	8ba6                	mv	s7,s1
      state = 0;
    1f5c:	4981                	li	s3,0
    1f5e:	b781                	j	1e9e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f60:	008b8493          	addi	s1,s7,8
    1f64:	4681                	li	a3,0
    1f66:	4629                	li	a2,10
    1f68:	000bb583          	ld	a1,0(s7)
    1f6c:	855a                	mv	a0,s6
    1f6e:	e4fff0ef          	jal	1dbc <printint>
        i += 1;
    1f72:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f74:	8ba6                	mv	s7,s1
      state = 0;
    1f76:	4981                	li	s3,0
    1f78:	b71d                	j	1e9e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f7a:	008b8493          	addi	s1,s7,8
    1f7e:	4681                	li	a3,0
    1f80:	4629                	li	a2,10
    1f82:	000bb583          	ld	a1,0(s7)
    1f86:	855a                	mv	a0,s6
    1f88:	e35ff0ef          	jal	1dbc <printint>
        i += 2;
    1f8c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1f8e:	8ba6                	mv	s7,s1
      state = 0;
    1f90:	4981                	li	s3,0
        i += 2;
    1f92:	b731                	j	1e9e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1f94:	008b8493          	addi	s1,s7,8
    1f98:	4681                	li	a3,0
    1f9a:	4641                	li	a2,16
    1f9c:	000be583          	lwu	a1,0(s7)
    1fa0:	855a                	mv	a0,s6
    1fa2:	e1bff0ef          	jal	1dbc <printint>
    1fa6:	8ba6                	mv	s7,s1
      state = 0;
    1fa8:	4981                	li	s3,0
    1faa:	bdd5                	j	1e9e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fac:	008b8493          	addi	s1,s7,8
    1fb0:	4681                	li	a3,0
    1fb2:	4641                	li	a2,16
    1fb4:	000bb583          	ld	a1,0(s7)
    1fb8:	855a                	mv	a0,s6
    1fba:	e03ff0ef          	jal	1dbc <printint>
        i += 1;
    1fbe:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fc0:	8ba6                	mv	s7,s1
      state = 0;
    1fc2:	4981                	li	s3,0
    1fc4:	bde9                	j	1e9e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fc6:	008b8493          	addi	s1,s7,8
    1fca:	4681                	li	a3,0
    1fcc:	4641                	li	a2,16
    1fce:	000bb583          	ld	a1,0(s7)
    1fd2:	855a                	mv	a0,s6
    1fd4:	de9ff0ef          	jal	1dbc <printint>
        i += 2;
    1fd8:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1fda:	8ba6                	mv	s7,s1
      state = 0;
    1fdc:	4981                	li	s3,0
        i += 2;
    1fde:	b5c1                	j	1e9e <vprintf+0x44>
    1fe0:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1fe2:	008b8793          	addi	a5,s7,8
    1fe6:	8cbe                	mv	s9,a5
    1fe8:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1fec:	03000593          	li	a1,48
    1ff0:	855a                	mv	a0,s6
    1ff2:	dadff0ef          	jal	1d9e <putc>
  putc(fd, 'x');
    1ff6:	07800593          	li	a1,120
    1ffa:	855a                	mv	a0,s6
    1ffc:	da3ff0ef          	jal	1d9e <putc>
    2000:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    2002:	00001b97          	auipc	s7,0x1
    2006:	1a6b8b93          	addi	s7,s7,422 # 31a8 <digits>
    200a:	03c9d793          	srli	a5,s3,0x3c
    200e:	97de                	add	a5,a5,s7
    2010:	0007c583          	lbu	a1,0(a5)
    2014:	855a                	mv	a0,s6
    2016:	d89ff0ef          	jal	1d9e <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    201a:	0992                	slli	s3,s3,0x4
    201c:	34fd                	addiw	s1,s1,-1
    201e:	f4f5                	bnez	s1,200a <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    2020:	8be6                	mv	s7,s9
      state = 0;
    2022:	4981                	li	s3,0
    2024:	6ca2                	ld	s9,8(sp)
    2026:	bda5                	j	1e9e <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    2028:	008b8493          	addi	s1,s7,8
    202c:	000bc583          	lbu	a1,0(s7)
    2030:	855a                	mv	a0,s6
    2032:	d6dff0ef          	jal	1d9e <putc>
    2036:	8ba6                	mv	s7,s1
      state = 0;
    2038:	4981                	li	s3,0
    203a:	b595                	j	1e9e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    203c:	008b8993          	addi	s3,s7,8
    2040:	000bb483          	ld	s1,0(s7)
    2044:	cc91                	beqz	s1,2060 <vprintf+0x206>
        for (; *s; s++)
    2046:	0004c583          	lbu	a1,0(s1)
    204a:	c985                	beqz	a1,207a <vprintf+0x220>
          putc(fd, *s);
    204c:	855a                	mv	a0,s6
    204e:	d51ff0ef          	jal	1d9e <putc>
        for (; *s; s++)
    2052:	0485                	addi	s1,s1,1
    2054:	0004c583          	lbu	a1,0(s1)
    2058:	f9f5                	bnez	a1,204c <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    205a:	8bce                	mv	s7,s3
      state = 0;
    205c:	4981                	li	s3,0
    205e:	b581                	j	1e9e <vprintf+0x44>
          s = "(null)";
    2060:	00001497          	auipc	s1,0x1
    2064:	0e848493          	addi	s1,s1,232 # 3148 <malloc+0xf4c>
        for (; *s; s++)
    2068:	02800593          	li	a1,40
    206c:	b7c5                	j	204c <vprintf+0x1f2>
        putc(fd, '%');
    206e:	85be                	mv	a1,a5
    2070:	855a                	mv	a0,s6
    2072:	d2dff0ef          	jal	1d9e <putc>
      state = 0;
    2076:	4981                	li	s3,0
    2078:	b51d                	j	1e9e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    207a:	8bce                	mv	s7,s3
      state = 0;
    207c:	4981                	li	s3,0
    207e:	b505                	j	1e9e <vprintf+0x44>
    2080:	6906                	ld	s2,64(sp)
    2082:	79e2                	ld	s3,56(sp)
    2084:	7a42                	ld	s4,48(sp)
    2086:	7aa2                	ld	s5,40(sp)
    2088:	7b02                	ld	s6,32(sp)
    208a:	6be2                	ld	s7,24(sp)
    208c:	6c42                	ld	s8,16(sp)
    }
  }
}
    208e:	60e6                	ld	ra,88(sp)
    2090:	6446                	ld	s0,80(sp)
    2092:	64a6                	ld	s1,72(sp)
    2094:	6125                	addi	sp,sp,96
    2096:	8082                	ret
      if (c0 == 'd') {
    2098:	06400713          	li	a4,100
    209c:	e4e78fe3          	beq	a5,a4,1efa <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    20a0:	f9478693          	addi	a3,a5,-108
    20a4:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    20a8:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    20aa:	4701                	li	a4,0
      } else if (c0 == 'u') {
    20ac:	07500513          	li	a0,117
    20b0:	e8a78ce3          	beq	a5,a0,1f48 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    20b4:	f8b60513          	addi	a0,a2,-117
    20b8:	e119                	bnez	a0,20be <vprintf+0x264>
    20ba:	ea0693e3          	bnez	a3,1f60 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    20be:	f8b58513          	addi	a0,a1,-117
    20c2:	e119                	bnez	a0,20c8 <vprintf+0x26e>
    20c4:	ea071be3          	bnez	a4,1f7a <vprintf+0x120>
      } else if (c0 == 'x') {
    20c8:	07800513          	li	a0,120
    20cc:	eca784e3          	beq	a5,a0,1f94 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    20d0:	f8860613          	addi	a2,a2,-120
    20d4:	e219                	bnez	a2,20da <vprintf+0x280>
    20d6:	ec069be3          	bnez	a3,1fac <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    20da:	f8858593          	addi	a1,a1,-120
    20de:	e199                	bnez	a1,20e4 <vprintf+0x28a>
    20e0:	ee0713e3          	bnez	a4,1fc6 <vprintf+0x16c>
      } else if (c0 == 'p') {
    20e4:	07000713          	li	a4,112
    20e8:	eee78ce3          	beq	a5,a4,1fe0 <vprintf+0x186>
      } else if (c0 == 'c') {
    20ec:	06300713          	li	a4,99
    20f0:	f2e78ce3          	beq	a5,a4,2028 <vprintf+0x1ce>
      } else if (c0 == 's') {
    20f4:	07300713          	li	a4,115
    20f8:	f4e782e3          	beq	a5,a4,203c <vprintf+0x1e2>
      } else if (c0 == '%') {
    20fc:	02500713          	li	a4,37
    2100:	f6e787e3          	beq	a5,a4,206e <vprintf+0x214>
        putc(fd, '%');
    2104:	02500593          	li	a1,37
    2108:	855a                	mv	a0,s6
    210a:	c95ff0ef          	jal	1d9e <putc>
        putc(fd, c0);
    210e:	85a6                	mv	a1,s1
    2110:	855a                	mv	a0,s6
    2112:	c8dff0ef          	jal	1d9e <putc>
      state = 0;
    2116:	4981                	li	s3,0
    2118:	b359                	j	1e9e <vprintf+0x44>

000000000000211a <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    211a:	715d                	addi	sp,sp,-80
    211c:	ec06                	sd	ra,24(sp)
    211e:	e822                	sd	s0,16(sp)
    2120:	1000                	addi	s0,sp,32
    2122:	e010                	sd	a2,0(s0)
    2124:	e414                	sd	a3,8(s0)
    2126:	e818                	sd	a4,16(s0)
    2128:	ec1c                	sd	a5,24(s0)
    212a:	03043023          	sd	a6,32(s0)
    212e:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    2132:	8622                	mv	a2,s0
    2134:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    2138:	d23ff0ef          	jal	1e5a <vprintf>
}
    213c:	60e2                	ld	ra,24(sp)
    213e:	6442                	ld	s0,16(sp)
    2140:	6161                	addi	sp,sp,80
    2142:	8082                	ret

0000000000002144 <printf>:

void
printf(const char *fmt, ...)
{
    2144:	711d                	addi	sp,sp,-96
    2146:	ec06                	sd	ra,24(sp)
    2148:	e822                	sd	s0,16(sp)
    214a:	1000                	addi	s0,sp,32
    214c:	e40c                	sd	a1,8(s0)
    214e:	e810                	sd	a2,16(s0)
    2150:	ec14                	sd	a3,24(s0)
    2152:	f018                	sd	a4,32(s0)
    2154:	f41c                	sd	a5,40(s0)
    2156:	03043823          	sd	a6,48(s0)
    215a:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    215e:	00840613          	addi	a2,s0,8
    2162:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    2166:	85aa                	mv	a1,a0
    2168:	4505                	li	a0,1
    216a:	cf1ff0ef          	jal	1e5a <vprintf>
}
    216e:	60e2                	ld	ra,24(sp)
    2170:	6442                	ld	s0,16(sp)
    2172:	6125                	addi	sp,sp,96
    2174:	8082                	ret

0000000000002176 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    2176:	1141                	addi	sp,sp,-16
    2178:	e406                	sd	ra,8(sp)
    217a:	e022                	sd	s0,0(sp)
    217c:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    217e:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    2182:	00002797          	auipc	a5,0x2
    2186:	e7e7b783          	ld	a5,-386(a5) # 4000 <freep>
    218a:	a039                	j	2198 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    218c:	6398                	ld	a4,0(a5)
    218e:	00e7e463          	bltu	a5,a4,2196 <free+0x20>
    2192:	00e6ea63          	bltu	a3,a4,21a6 <free+0x30>
{
    2196:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    2198:	fed7fae3          	bgeu	a5,a3,218c <free+0x16>
    219c:	6398                	ld	a4,0(a5)
    219e:	00e6e463          	bltu	a3,a4,21a6 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    21a2:	fee7eae3          	bltu	a5,a4,2196 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    21a6:	ff852583          	lw	a1,-8(a0)
    21aa:	6390                	ld	a2,0(a5)
    21ac:	02059813          	slli	a6,a1,0x20
    21b0:	01c85713          	srli	a4,a6,0x1c
    21b4:	9736                	add	a4,a4,a3
    21b6:	02e60563          	beq	a2,a4,21e0 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    21ba:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    21be:	4790                	lw	a2,8(a5)
    21c0:	02061593          	slli	a1,a2,0x20
    21c4:	01c5d713          	srli	a4,a1,0x1c
    21c8:	973e                	add	a4,a4,a5
    21ca:	02e68263          	beq	a3,a4,21ee <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    21ce:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    21d0:	00002717          	auipc	a4,0x2
    21d4:	e2f73823          	sd	a5,-464(a4) # 4000 <freep>
}
    21d8:	60a2                	ld	ra,8(sp)
    21da:	6402                	ld	s0,0(sp)
    21dc:	0141                	addi	sp,sp,16
    21de:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    21e0:	4618                	lw	a4,8(a2)
    21e2:	9f2d                	addw	a4,a4,a1
    21e4:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    21e8:	6398                	ld	a4,0(a5)
    21ea:	6310                	ld	a2,0(a4)
    21ec:	b7f9                	j	21ba <free+0x44>
    p->s.size += bp->s.size;
    21ee:	ff852703          	lw	a4,-8(a0)
    21f2:	9f31                	addw	a4,a4,a2
    21f4:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    21f6:	ff053683          	ld	a3,-16(a0)
    21fa:	bfd1                	j	21ce <free+0x58>

00000000000021fc <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    21fc:	7139                	addi	sp,sp,-64
    21fe:	fc06                	sd	ra,56(sp)
    2200:	f822                	sd	s0,48(sp)
    2202:	f04a                	sd	s2,32(sp)
    2204:	ec4e                	sd	s3,24(sp)
    2206:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    2208:	02051993          	slli	s3,a0,0x20
    220c:	0209d993          	srli	s3,s3,0x20
    2210:	09bd                	addi	s3,s3,15
    2212:	0049d993          	srli	s3,s3,0x4
    2216:	2985                	addiw	s3,s3,1
    2218:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    221a:	00002517          	auipc	a0,0x2
    221e:	de653503          	ld	a0,-538(a0) # 4000 <freep>
    2222:	c905                	beqz	a0,2252 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    2224:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    2226:	4798                	lw	a4,8(a5)
    2228:	09377663          	bgeu	a4,s3,22b4 <malloc+0xb8>
    222c:	f426                	sd	s1,40(sp)
    222e:	e852                	sd	s4,16(sp)
    2230:	e456                	sd	s5,8(sp)
    2232:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    2234:	8a4e                	mv	s4,s3
    2236:	6705                	lui	a4,0x1
    2238:	00e9f363          	bgeu	s3,a4,223e <malloc+0x42>
    223c:	6a05                	lui	s4,0x1
    223e:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    2242:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    2246:	00002497          	auipc	s1,0x2
    224a:	dba48493          	addi	s1,s1,-582 # 4000 <freep>
  if (p == SBRK_ERROR)
    224e:	5afd                	li	s5,-1
    2250:	a83d                	j	228e <malloc+0x92>
    2252:	f426                	sd	s1,40(sp)
    2254:	e852                	sd	s4,16(sp)
    2256:	e456                	sd	s5,8(sp)
    2258:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    225a:	00012797          	auipc	a5,0x12
    225e:	3b678793          	addi	a5,a5,950 # 14610 <base>
    2262:	00002717          	auipc	a4,0x2
    2266:	d8f73f23          	sd	a5,-610(a4) # 4000 <freep>
    226a:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    226c:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    2270:	b7d1                	j	2234 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    2272:	6398                	ld	a4,0(a5)
    2274:	e118                	sd	a4,0(a0)
    2276:	a899                	j	22cc <malloc+0xd0>
  hp->s.size = nu;
    2278:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    227c:	0541                	addi	a0,a0,16
    227e:	ef9ff0ef          	jal	2176 <free>
  return freep;
    2282:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    2284:	c125                	beqz	a0,22e4 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    2286:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    2288:	4798                	lw	a4,8(a5)
    228a:	03277163          	bgeu	a4,s2,22ac <malloc+0xb0>
    if (p == freep)
    228e:	6098                	ld	a4,0(s1)
    2290:	853e                	mv	a0,a5
    2292:	fef71ae3          	bne	a4,a5,2286 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    2296:	8552                	mv	a0,s4
    2298:	9a7ff0ef          	jal	1c3e <sbrk>
  if (p == SBRK_ERROR)
    229c:	fd551ee3          	bne	a0,s5,2278 <malloc+0x7c>
        return 0;
    22a0:	4501                	li	a0,0
    22a2:	74a2                	ld	s1,40(sp)
    22a4:	6a42                	ld	s4,16(sp)
    22a6:	6aa2                	ld	s5,8(sp)
    22a8:	6b02                	ld	s6,0(sp)
    22aa:	a03d                	j	22d8 <malloc+0xdc>
    22ac:	74a2                	ld	s1,40(sp)
    22ae:	6a42                	ld	s4,16(sp)
    22b0:	6aa2                	ld	s5,8(sp)
    22b2:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    22b4:	fae90fe3          	beq	s2,a4,2272 <malloc+0x76>
        p->s.size -= nunits;
    22b8:	4137073b          	subw	a4,a4,s3
    22bc:	c798                	sw	a4,8(a5)
        p += p->s.size;
    22be:	02071693          	slli	a3,a4,0x20
    22c2:	01c6d713          	srli	a4,a3,0x1c
    22c6:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    22c8:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    22cc:	00002717          	auipc	a4,0x2
    22d0:	d2a73a23          	sd	a0,-716(a4) # 4000 <freep>
      return (void *)(p + 1);
    22d4:	01078513          	addi	a0,a5,16
  }
}
    22d8:	70e2                	ld	ra,56(sp)
    22da:	7442                	ld	s0,48(sp)
    22dc:	7902                	ld	s2,32(sp)
    22de:	69e2                	ld	s3,24(sp)
    22e0:	6121                	addi	sp,sp,64
    22e2:	8082                	ret
    22e4:	74a2                	ld	s1,40(sp)
    22e6:	6a42                	ld	s4,16(sp)
    22e8:	6aa2                	ld	s5,8(sp)
    22ea:	6b02                	ld	s6,0(sp)
    22ec:	b7f5                	j	22d8 <malloc+0xdc>
