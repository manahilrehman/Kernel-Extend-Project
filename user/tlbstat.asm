
user/_tlbstat:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <print_tlb_stats>:
  } \
} while (0)

static void
print_tlb_stats(const char *label, const struct tlb_stats *st)
{
       0:	1141                	addi	sp,sp,-16
       2:	e406                	sd	ra,8(sp)
       4:	e022                	sd	s0,0(sp)
       6:	0800                	addi	s0,sp,16
  printf("  [TLBSTAT] %stotal=%lu vm=%lu ctx=%lu\n",
       8:	6998                	ld	a4,16(a1)
       a:	6594                	ld	a3,8(a1)
       c:	6190                	ld	a2,0(a1)
       e:	85aa                	mv	a1,a0
      10:	00002517          	auipc	a0,0x2
      14:	9e050513          	addi	a0,a0,-1568 # 19f0 <malloc+0x100>
      18:	021010ef          	jal	1838 <printf>
         label, st->total_flushes, st->vm_flushes, st->ctx_flushes);
}
      1c:	60a2                	ld	ra,8(sp)
      1e:	6402                	ld	s0,0(sp)
      20:	0141                	addi	sp,sp,16
      22:	8082                	ret

0000000000000024 <test_invalid_pointers>:
  printf("[TC-009] PASS: NULL pointer rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
      24:	7179                	addi	sp,sp,-48
      26:	f406                	sd	ra,40(sp)
      28:	f022                	sd	s0,32(sp)
      2a:	1800                	addi	s0,sp,48
  ASSERT(tlbstat((struct tlb_stats *)0x10000000ULL) == -1,
      2c:	10000537          	lui	a0,0x10000
      30:	458010ef          	jal	1488 <tlbstat>
      34:	57fd                	li	a5,-1
      36:	06f51763          	bne	a0,a5,a4 <test_invalid_pointers+0x80>
         "unmapped user VA rejected");
  ASSERT(tlbstat((struct tlb_stats *)(1ULL << 38)) == -1,
      3a:	4505                	li	a0,1
      3c:	151a                	slli	a0,a0,0x26
      3e:	44a010ef          	jal	1488 <tlbstat>
      42:	57fd                	li	a5,-1
      44:	08f51363          	bne	a0,a5,ca <test_invalid_pointers+0xa6>
         "exact MAXVA rejected");
  ASSERT(tlbstat((struct tlb_stats *)((1ULL << 38) - 8ULL)) == -1,
      48:	e0000537          	lui	a0,0xe0000
      4c:	8169                	srli	a0,a0,0x1a
      4e:	43a010ef          	jal	1488 <tlbstat>
      52:	57fd                	li	a5,-1
      54:	08f51e63          	bne	a0,a5,f0 <test_invalid_pointers+0xcc>
         "MAXVA boundary-straddling pointer rejected");
  ASSERT(tlbstat((struct tlb_stats *)0xfffffffffffffff0ULL) == -1,
      58:	5541                	li	a0,-16
      5a:	42e010ef          	jal	1488 <tlbstat>
      5e:	57fd                	li	a5,-1
      60:	0af51b63          	bne	a0,a5,116 <test_invalid_pointers+0xf2>
         "wraparound high pointer rejected");
  ASSERT(tlbstat((struct tlb_stats *)0x80000000ULL) == -1,
      64:	4505                	li	a0,1
      66:	057e                	slli	a0,a0,0x1f
      68:	420010ef          	jal	1488 <tlbstat>
      6c:	57fd                	li	a5,-1
      6e:	0cf51763          	bne	a0,a5,13c <test_invalid_pointers+0x118>
         "kernel RAM pointer rejected");
  ASSERT(tlbstat((struct tlb_stats *)test_invalid_pointers) == -1,
      72:	00000517          	auipc	a0,0x0
      76:	fb250513          	addi	a0,a0,-78 # 24 <test_invalid_pointers>
      7a:	40e010ef          	jal	1488 <tlbstat>
      7e:	57fd                	li	a5,-1
      80:	0ef51163          	bne	a0,a5,162 <test_invalid_pointers+0x13e>
         "read-only user text pointer rejected");

  struct tlb_stats valid_st;
  ASSERT(tlbstat(&valid_st) == 0, "valid tlbstat(&valid_st) succeeds after invalid pointer tests");
      84:	fd840513          	addi	a0,s0,-40
      88:	400010ef          	jal	1488 <tlbstat>
      8c:	0e051e63          	bnez	a0,188 <test_invalid_pointers+0x164>
  printf("[TC-010] PASS: Invalid, unmapped, boundary, kernel, and read-only pointers rejected safely.\n");
      90:	00002517          	auipc	a0,0x2
      94:	ae050513          	addi	a0,a0,-1312 # 1b70 <malloc+0x280>
      98:	7a0010ef          	jal	1838 <printf>
}
      9c:	70a2                	ld	ra,40(sp)
      9e:	7402                	ld	s0,32(sp)
      a0:	6145                	addi	sp,sp,48
      a2:	8082                	ret
  ASSERT(tlbstat((struct tlb_stats *)0x10000000ULL) == -1,
      a4:	10200693          	li	a3,258
      a8:	00002617          	auipc	a2,0x2
      ac:	97060613          	addi	a2,a2,-1680 # 1a18 <malloc+0x128>
      b0:	00002597          	auipc	a1,0x2
      b4:	98058593          	addi	a1,a1,-1664 # 1a30 <malloc+0x140>
      b8:	00002517          	auipc	a0,0x2
      bc:	99850513          	addi	a0,a0,-1640 # 1a50 <malloc+0x160>
      c0:	778010ef          	jal	1838 <printf>
      c4:	4505                	li	a0,1
      c6:	2a0010ef          	jal	1366 <exit>
  ASSERT(tlbstat((struct tlb_stats *)(1ULL << 38)) == -1,
      ca:	10400693          	li	a3,260
      ce:	00002617          	auipc	a2,0x2
      d2:	94a60613          	addi	a2,a2,-1718 # 1a18 <malloc+0x128>
      d6:	00002597          	auipc	a1,0x2
      da:	9a258593          	addi	a1,a1,-1630 # 1a78 <malloc+0x188>
      de:	00002517          	auipc	a0,0x2
      e2:	97250513          	addi	a0,a0,-1678 # 1a50 <malloc+0x160>
      e6:	752010ef          	jal	1838 <printf>
      ea:	4505                	li	a0,1
      ec:	27a010ef          	jal	1366 <exit>
  ASSERT(tlbstat((struct tlb_stats *)((1ULL << 38) - 8ULL)) == -1,
      f0:	10600693          	li	a3,262
      f4:	00002617          	auipc	a2,0x2
      f8:	92460613          	addi	a2,a2,-1756 # 1a18 <malloc+0x128>
      fc:	00002597          	auipc	a1,0x2
     100:	99458593          	addi	a1,a1,-1644 # 1a90 <malloc+0x1a0>
     104:	00002517          	auipc	a0,0x2
     108:	94c50513          	addi	a0,a0,-1716 # 1a50 <malloc+0x160>
     10c:	72c010ef          	jal	1838 <printf>
     110:	4505                	li	a0,1
     112:	254010ef          	jal	1366 <exit>
  ASSERT(tlbstat((struct tlb_stats *)0xfffffffffffffff0ULL) == -1,
     116:	10800693          	li	a3,264
     11a:	00002617          	auipc	a2,0x2
     11e:	8fe60613          	addi	a2,a2,-1794 # 1a18 <malloc+0x128>
     122:	00002597          	auipc	a1,0x2
     126:	99e58593          	addi	a1,a1,-1634 # 1ac0 <malloc+0x1d0>
     12a:	00002517          	auipc	a0,0x2
     12e:	92650513          	addi	a0,a0,-1754 # 1a50 <malloc+0x160>
     132:	706010ef          	jal	1838 <printf>
     136:	4505                	li	a0,1
     138:	22e010ef          	jal	1366 <exit>
  ASSERT(tlbstat((struct tlb_stats *)0x80000000ULL) == -1,
     13c:	10a00693          	li	a3,266
     140:	00002617          	auipc	a2,0x2
     144:	8d860613          	addi	a2,a2,-1832 # 1a18 <malloc+0x128>
     148:	00002597          	auipc	a1,0x2
     14c:	9a058593          	addi	a1,a1,-1632 # 1ae8 <malloc+0x1f8>
     150:	00002517          	auipc	a0,0x2
     154:	90050513          	addi	a0,a0,-1792 # 1a50 <malloc+0x160>
     158:	6e0010ef          	jal	1838 <printf>
     15c:	4505                	li	a0,1
     15e:	208010ef          	jal	1366 <exit>
  ASSERT(tlbstat((struct tlb_stats *)test_invalid_pointers) == -1,
     162:	10c00693          	li	a3,268
     166:	00002617          	auipc	a2,0x2
     16a:	8b260613          	addi	a2,a2,-1870 # 1a18 <malloc+0x128>
     16e:	00002597          	auipc	a1,0x2
     172:	99a58593          	addi	a1,a1,-1638 # 1b08 <malloc+0x218>
     176:	00002517          	auipc	a0,0x2
     17a:	8da50513          	addi	a0,a0,-1830 # 1a50 <malloc+0x160>
     17e:	6ba010ef          	jal	1838 <printf>
     182:	4505                	li	a0,1
     184:	1e2010ef          	jal	1366 <exit>
  ASSERT(tlbstat(&valid_st) == 0, "valid tlbstat(&valid_st) succeeds after invalid pointer tests");
     188:	11000693          	li	a3,272
     18c:	00002617          	auipc	a2,0x2
     190:	88c60613          	addi	a2,a2,-1908 # 1a18 <malloc+0x128>
     194:	00002597          	auipc	a1,0x2
     198:	99c58593          	addi	a1,a1,-1636 # 1b30 <malloc+0x240>
     19c:	00002517          	auipc	a0,0x2
     1a0:	8b450513          	addi	a0,a0,-1868 # 1a50 <malloc+0x160>
     1a4:	694010ef          	jal	1838 <printf>
     1a8:	4505                	li	a0,1
     1aa:	1bc010ef          	jal	1366 <exit>

00000000000001ae <test_syscall_wiring>:
{
     1ae:	7139                	addi	sp,sp,-64
     1b0:	fc06                	sd	ra,56(sp)
     1b2:	f822                	sd	s0,48(sp)
     1b4:	f426                	sd	s1,40(sp)
     1b6:	0080                	addi	s0,sp,64
  memset(&st, 0, sizeof(st));
     1b8:	fc840493          	addi	s1,s0,-56
     1bc:	4661                	li	a2,24
     1be:	4581                	li	a1,0
     1c0:	8526                	mv	a0,s1
     1c2:	77b000ef          	jal	113c <memset>
  int rc = tlbstat(&st);
     1c6:	8526                	mv	a0,s1
     1c8:	2c0010ef          	jal	1488 <tlbstat>
  ASSERT(rc == 0, "SYS_tlbstat (37) returned 0");
     1cc:	ed01                	bnez	a0,1e4 <test_syscall_wiring+0x36>
  printf("[TC-011] PASS: Syscall dispatch number 37 (SYS_tlbstat) and user stubs confirmed working.\n");
     1ce:	00002517          	auipc	a0,0x2
     1d2:	a2250513          	addi	a0,a0,-1502 # 1bf0 <malloc+0x300>
     1d6:	662010ef          	jal	1838 <printf>
}
     1da:	70e2                	ld	ra,56(sp)
     1dc:	7442                	ld	s0,48(sp)
     1de:	74a2                	ld	s1,40(sp)
     1e0:	6121                	addi	sp,sp,64
     1e2:	8082                	ret
  ASSERT(rc == 0, "SYS_tlbstat (37) returned 0");
     1e4:	46f1                	li	a3,28
     1e6:	00002617          	auipc	a2,0x2
     1ea:	83260613          	addi	a2,a2,-1998 # 1a18 <malloc+0x128>
     1ee:	00002597          	auipc	a1,0x2
     1f2:	9e258593          	addi	a1,a1,-1566 # 1bd0 <malloc+0x2e0>
     1f6:	00002517          	auipc	a0,0x2
     1fa:	85a50513          	addi	a0,a0,-1958 # 1a50 <malloc+0x160>
     1fe:	63a010ef          	jal	1838 <printf>
     202:	4505                	li	a0,1
     204:	162010ef          	jal	1366 <exit>

0000000000000208 <test_baseline_counters>:
{
     208:	7139                	addi	sp,sp,-64
     20a:	fc06                	sd	ra,56(sp)
     20c:	f822                	sd	s0,48(sp)
     20e:	f426                	sd	s1,40(sp)
     210:	0080                	addi	s0,sp,64
  memset(&st, 0xaa, sizeof(st));
     212:	fc840493          	addi	s1,s0,-56
     216:	4661                	li	a2,24
     218:	0aa00593          	li	a1,170
     21c:	8526                	mv	a0,s1
     21e:	71f000ef          	jal	113c <memset>
  int rc = tlbstat(&st);
     222:	8526                	mv	a0,s1
     224:	264010ef          	jal	1488 <tlbstat>
  ASSERT(rc == 0, "tlbstat(&st) succeeds");
     228:	ed1d                	bnez	a0,266 <test_baseline_counters+0x5e>
  ASSERT(st.vm_flushes >= 6, "boot kvminithart() recorded >= 6 VM flushes");
     22a:	fd043703          	ld	a4,-48(s0)
     22e:	4795                	li	a5,5
     230:	04e7fe63          	bgeu	a5,a4,28c <test_baseline_counters+0x84>
  ASSERT(st.ctx_flushes > 0, "boot/startup recorded ctx_flushes > 0");
     234:	fd843783          	ld	a5,-40(s0)
     238:	cfad                	beqz	a5,2b2 <test_baseline_counters+0xaa>
  ASSERT(st.total_flushes > 0, "total_flushes > 0");
     23a:	fc843783          	ld	a5,-56(s0)
     23e:	cfc9                	beqz	a5,2d8 <test_baseline_counters+0xd0>
  print_tlb_stats("Boot baseline: ", &st);
     240:	fc840593          	addi	a1,s0,-56
     244:	00002517          	auipc	a0,0x2
     248:	a9450513          	addi	a0,a0,-1388 # 1cd8 <malloc+0x3e8>
     24c:	db5ff0ef          	jal	0 <print_tlb_stats>
  printf("[TC-001] PASS: Baseline tlbstat(&st) succeeded with non-zero boot flush counters.\n");
     250:	00002517          	auipc	a0,0x2
     254:	a9850513          	addi	a0,a0,-1384 # 1ce8 <malloc+0x3f8>
     258:	5e0010ef          	jal	1838 <printf>
}
     25c:	70e2                	ld	ra,56(sp)
     25e:	7442                	ld	s0,48(sp)
     260:	74a2                	ld	s1,40(sp)
     262:	6121                	addi	sp,sp,64
     264:	8082                	ret
  ASSERT(rc == 0, "tlbstat(&st) succeeds");
     266:	02600693          	li	a3,38
     26a:	00001617          	auipc	a2,0x1
     26e:	7ae60613          	addi	a2,a2,1966 # 1a18 <malloc+0x128>
     272:	00002597          	auipc	a1,0x2
     276:	9de58593          	addi	a1,a1,-1570 # 1c50 <malloc+0x360>
     27a:	00001517          	auipc	a0,0x1
     27e:	7d650513          	addi	a0,a0,2006 # 1a50 <malloc+0x160>
     282:	5b6010ef          	jal	1838 <printf>
     286:	4505                	li	a0,1
     288:	0de010ef          	jal	1366 <exit>
  ASSERT(st.vm_flushes >= 6, "boot kvminithart() recorded >= 6 VM flushes");
     28c:	02700693          	li	a3,39
     290:	00001617          	auipc	a2,0x1
     294:	78860613          	addi	a2,a2,1928 # 1a18 <malloc+0x128>
     298:	00002597          	auipc	a1,0x2
     29c:	9d058593          	addi	a1,a1,-1584 # 1c68 <malloc+0x378>
     2a0:	00001517          	auipc	a0,0x1
     2a4:	7b050513          	addi	a0,a0,1968 # 1a50 <malloc+0x160>
     2a8:	590010ef          	jal	1838 <printf>
     2ac:	4505                	li	a0,1
     2ae:	0b8010ef          	jal	1366 <exit>
  ASSERT(st.ctx_flushes > 0, "boot/startup recorded ctx_flushes > 0");
     2b2:	02800693          	li	a3,40
     2b6:	00001617          	auipc	a2,0x1
     2ba:	76260613          	addi	a2,a2,1890 # 1a18 <malloc+0x128>
     2be:	00002597          	auipc	a1,0x2
     2c2:	9da58593          	addi	a1,a1,-1574 # 1c98 <malloc+0x3a8>
     2c6:	00001517          	auipc	a0,0x1
     2ca:	78a50513          	addi	a0,a0,1930 # 1a50 <malloc+0x160>
     2ce:	56a010ef          	jal	1838 <printf>
     2d2:	4505                	li	a0,1
     2d4:	092010ef          	jal	1366 <exit>
  ASSERT(st.total_flushes > 0, "total_flushes > 0");
     2d8:	02900693          	li	a3,41
     2dc:	00001617          	auipc	a2,0x1
     2e0:	73c60613          	addi	a2,a2,1852 # 1a18 <malloc+0x128>
     2e4:	00002597          	auipc	a1,0x2
     2e8:	9dc58593          	addi	a1,a1,-1572 # 1cc0 <malloc+0x3d0>
     2ec:	00001517          	auipc	a0,0x1
     2f0:	76450513          	addi	a0,a0,1892 # 1a50 <malloc+0x160>
     2f4:	544010ef          	jal	1838 <printf>
     2f8:	4505                	li	a0,1
     2fa:	06c010ef          	jal	1366 <exit>

00000000000002fe <test_breakdown_invariant>:
{
     2fe:	715d                	addi	sp,sp,-80
     300:	e486                	sd	ra,72(sp)
     302:	e0a2                	sd	s0,64(sp)
     304:	fc26                	sd	s1,56(sp)
     306:	f84a                	sd	s2,48(sp)
     308:	f44e                	sd	s3,40(sp)
     30a:	0880                	addi	s0,sp,80
     30c:	44a9                	li	s1,10
    ASSERT(tlbstat(&st) == 0, "tlbstat succeeds");
     30e:	fb840913          	addi	s2,s0,-72
    pause(1);
     312:	4985                	li	s3,1
    ASSERT(tlbstat(&st) == 0, "tlbstat succeeds");
     314:	854a                	mv	a0,s2
     316:	172010ef          	jal	1488 <tlbstat>
     31a:	ed15                	bnez	a0,356 <test_breakdown_invariant+0x58>
    ASSERT(st.total_flushes == st.vm_flushes + st.ctx_flushes,
     31c:	fc043783          	ld	a5,-64(s0)
     320:	fc843703          	ld	a4,-56(s0)
     324:	97ba                	add	a5,a5,a4
     326:	fb843703          	ld	a4,-72(s0)
     32a:	04f71963          	bne	a4,a5,37c <test_breakdown_invariant+0x7e>
    getpid();
     32e:	0b8010ef          	jal	13e6 <getpid>
    pause(1);
     332:	854e                	mv	a0,s3
     334:	0c2010ef          	jal	13f6 <pause>
  for (int i = 0; i < 10; i++) {
     338:	34fd                	addiw	s1,s1,-1
     33a:	fce9                	bnez	s1,314 <test_breakdown_invariant+0x16>
  printf("[TC-002] PASS: Counter breakdown invariant (total == vm + ctx) verified.\n");
     33c:	00002517          	auipc	a0,0x2
     340:	a4c50513          	addi	a0,a0,-1460 # 1d88 <malloc+0x498>
     344:	4f4010ef          	jal	1838 <printf>
}
     348:	60a6                	ld	ra,72(sp)
     34a:	6406                	ld	s0,64(sp)
     34c:	74e2                	ld	s1,56(sp)
     34e:	7942                	ld	s2,48(sp)
     350:	79a2                	ld	s3,40(sp)
     352:	6161                	addi	sp,sp,80
     354:	8082                	ret
    ASSERT(tlbstat(&st) == 0, "tlbstat succeeds");
     356:	03300693          	li	a3,51
     35a:	00001617          	auipc	a2,0x1
     35e:	6be60613          	addi	a2,a2,1726 # 1a18 <malloc+0x128>
     362:	00002597          	auipc	a1,0x2
     366:	9de58593          	addi	a1,a1,-1570 # 1d40 <malloc+0x450>
     36a:	00001517          	auipc	a0,0x1
     36e:	6e650513          	addi	a0,a0,1766 # 1a50 <malloc+0x160>
     372:	4c6010ef          	jal	1838 <printf>
     376:	4505                	li	a0,1
     378:	7ef000ef          	jal	1366 <exit>
    ASSERT(st.total_flushes == st.vm_flushes + st.ctx_flushes,
     37c:	03400693          	li	a3,52
     380:	00001617          	auipc	a2,0x1
     384:	69860613          	addi	a2,a2,1688 # 1a18 <malloc+0x128>
     388:	00002597          	auipc	a1,0x2
     38c:	9d058593          	addi	a1,a1,-1584 # 1d58 <malloc+0x468>
     390:	00001517          	auipc	a0,0x1
     394:	6c050513          	addi	a0,a0,1728 # 1a50 <malloc+0x160>
     398:	4a0010ef          	jal	1838 <printf>
     39c:	4505                	li	a0,1
     39e:	7c9000ef          	jal	1366 <exit>

00000000000003a2 <test_context_switch_flushes>:
{
     3a2:	711d                	addi	sp,sp,-96
     3a4:	ec86                	sd	ra,88(sp)
     3a6:	e8a2                	sd	s0,80(sp)
     3a8:	e4a6                	sd	s1,72(sp)
     3aa:	e0ca                	sd	s2,64(sp)
     3ac:	1080                	addi	s0,sp,96
  ASSERT(tlbstat(&before) == 0, "before tlbstat succeeds");
     3ae:	fc840513          	addi	a0,s0,-56
     3b2:	0d6010ef          	jal	1488 <tlbstat>
     3b6:	e149                	bnez	a0,438 <test_context_switch_flushes+0x96>
  pause(3);
     3b8:	450d                	li	a0,3
     3ba:	03c010ef          	jal	13f6 <pause>
     3be:	4491                	li	s1,4
    wait(&st);
     3c0:	fac40913          	addi	s2,s0,-84
    int pid = fork();
     3c4:	79b000ef          	jal	135e <fork>
    ASSERT(pid >= 0, "fork child");
     3c8:	08054b63          	bltz	a0,45e <test_context_switch_flushes+0xbc>
    if (pid == 0)
     3cc:	cd45                	beqz	a0,484 <test_context_switch_flushes+0xe2>
    int st = 0;
     3ce:	fa042623          	sw	zero,-84(s0)
    wait(&st);
     3d2:	854a                	mv	a0,s2
     3d4:	79b000ef          	jal	136e <wait>
    ASSERT(st == 0, "child exited cleanly");
     3d8:	fac42783          	lw	a5,-84(s0)
     3dc:	e7d5                	bnez	a5,488 <test_context_switch_flushes+0xe6>
  for (int i = 0; i < 4; i++) {
     3de:	34fd                	addiw	s1,s1,-1
     3e0:	f0f5                	bnez	s1,3c4 <test_context_switch_flushes+0x22>
  ASSERT(tlbstat(&after) == 0, "after tlbstat succeeds");
     3e2:	fb040513          	addi	a0,s0,-80
     3e6:	0a2010ef          	jal	1488 <tlbstat>
     3ea:	e171                	bnez	a0,4ae <test_context_switch_flushes+0x10c>
  print_tlb_stats("After pause/fork ctx switches: ", &after);
     3ec:	fb040593          	addi	a1,s0,-80
     3f0:	00002517          	auipc	a0,0x2
     3f4:	a4050513          	addi	a0,a0,-1472 # 1e30 <malloc+0x540>
     3f8:	c09ff0ef          	jal	0 <print_tlb_stats>
  ASSERT(after.ctx_flushes >= before.ctx_flushes + 20,
     3fc:	fc043783          	ld	a5,-64(s0)
     400:	fd843703          	ld	a4,-40(s0)
     404:	0751                	addi	a4,a4,20
     406:	0ce7e763          	bltu	a5,a4,4d4 <test_context_switch_flushes+0x132>
  ASSERT(after.total_flushes > before.total_flushes,
     40a:	fb043703          	ld	a4,-80(s0)
     40e:	fc843683          	ld	a3,-56(s0)
     412:	0ee6f463          	bgeu	a3,a4,4fa <test_context_switch_flushes+0x158>
  ASSERT(after.total_flushes == after.vm_flushes + after.ctx_flushes,
     416:	fb843683          	ld	a3,-72(s0)
     41a:	97b6                	add	a5,a5,a3
     41c:	10f71263          	bne	a4,a5,520 <test_context_switch_flushes+0x17e>
  printf("[TC-003] PASS: Context-switch and trap transitions advanced ctx_flushes.\n");
     420:	00002517          	auipc	a0,0x2
     424:	aa850513          	addi	a0,a0,-1368 # 1ec8 <malloc+0x5d8>
     428:	410010ef          	jal	1838 <printf>
}
     42c:	60e6                	ld	ra,88(sp)
     42e:	6446                	ld	s0,80(sp)
     430:	64a6                	ld	s1,72(sp)
     432:	6906                	ld	s2,64(sp)
     434:	6125                	addi	sp,sp,96
     436:	8082                	ret
  ASSERT(tlbstat(&before) == 0, "before tlbstat succeeds");
     438:	04000693          	li	a3,64
     43c:	00001617          	auipc	a2,0x1
     440:	5dc60613          	addi	a2,a2,1500 # 1a18 <malloc+0x128>
     444:	00002597          	auipc	a1,0x2
     448:	99458593          	addi	a1,a1,-1644 # 1dd8 <malloc+0x4e8>
     44c:	00001517          	auipc	a0,0x1
     450:	60450513          	addi	a0,a0,1540 # 1a50 <malloc+0x160>
     454:	3e4010ef          	jal	1838 <printf>
     458:	4505                	li	a0,1
     45a:	70d000ef          	jal	1366 <exit>
    ASSERT(pid >= 0, "fork child");
     45e:	04500693          	li	a3,69
     462:	00001617          	auipc	a2,0x1
     466:	5b660613          	addi	a2,a2,1462 # 1a18 <malloc+0x128>
     46a:	00002597          	auipc	a1,0x2
     46e:	98658593          	addi	a1,a1,-1658 # 1df0 <malloc+0x500>
     472:	00001517          	auipc	a0,0x1
     476:	5de50513          	addi	a0,a0,1502 # 1a50 <malloc+0x160>
     47a:	3be010ef          	jal	1838 <printf>
     47e:	4505                	li	a0,1
     480:	6e7000ef          	jal	1366 <exit>
      exit(0);
     484:	6e3000ef          	jal	1366 <exit>
    ASSERT(st == 0, "child exited cleanly");
     488:	04a00693          	li	a3,74
     48c:	00001617          	auipc	a2,0x1
     490:	58c60613          	addi	a2,a2,1420 # 1a18 <malloc+0x128>
     494:	00002597          	auipc	a1,0x2
     498:	96c58593          	addi	a1,a1,-1684 # 1e00 <malloc+0x510>
     49c:	00001517          	auipc	a0,0x1
     4a0:	5b450513          	addi	a0,a0,1460 # 1a50 <malloc+0x160>
     4a4:	394010ef          	jal	1838 <printf>
     4a8:	4505                	li	a0,1
     4aa:	6bd000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&after) == 0, "after tlbstat succeeds");
     4ae:	04d00693          	li	a3,77
     4b2:	00001617          	auipc	a2,0x1
     4b6:	56660613          	addi	a2,a2,1382 # 1a18 <malloc+0x128>
     4ba:	00002597          	auipc	a1,0x2
     4be:	95e58593          	addi	a1,a1,-1698 # 1e18 <malloc+0x528>
     4c2:	00001517          	auipc	a0,0x1
     4c6:	58e50513          	addi	a0,a0,1422 # 1a50 <malloc+0x160>
     4ca:	36e010ef          	jal	1838 <printf>
     4ce:	4505                	li	a0,1
     4d0:	697000ef          	jal	1366 <exit>
  ASSERT(after.ctx_flushes >= before.ctx_flushes + 20,
     4d4:	04f00693          	li	a3,79
     4d8:	00001617          	auipc	a2,0x1
     4dc:	54060613          	addi	a2,a2,1344 # 1a18 <malloc+0x128>
     4e0:	00002597          	auipc	a1,0x2
     4e4:	97058593          	addi	a1,a1,-1680 # 1e50 <malloc+0x560>
     4e8:	00001517          	auipc	a0,0x1
     4ec:	56850513          	addi	a0,a0,1384 # 1a50 <malloc+0x160>
     4f0:	348010ef          	jal	1838 <printf>
     4f4:	4505                	li	a0,1
     4f6:	671000ef          	jal	1366 <exit>
  ASSERT(after.total_flushes > before.total_flushes,
     4fa:	05100693          	li	a3,81
     4fe:	00001617          	auipc	a2,0x1
     502:	51a60613          	addi	a2,a2,1306 # 1a18 <malloc+0x128>
     506:	00002597          	auipc	a1,0x2
     50a:	98258593          	addi	a1,a1,-1662 # 1e88 <malloc+0x598>
     50e:	00001517          	auipc	a0,0x1
     512:	54250513          	addi	a0,a0,1346 # 1a50 <malloc+0x160>
     516:	322010ef          	jal	1838 <printf>
     51a:	4505                	li	a0,1
     51c:	64b000ef          	jal	1366 <exit>
  ASSERT(after.total_flushes == after.vm_flushes + after.ctx_flushes,
     520:	05300693          	li	a3,83
     524:	00001617          	auipc	a2,0x1
     528:	4f460613          	addi	a2,a2,1268 # 1a18 <malloc+0x128>
     52c:	00002597          	auipc	a1,0x2
     530:	97458593          	addi	a1,a1,-1676 # 1ea0 <malloc+0x5b0>
     534:	00001517          	auipc	a0,0x1
     538:	51c50513          	addi	a0,a0,1308 # 1a50 <malloc+0x160>
     53c:	2fc010ef          	jal	1838 <printf>
     540:	4505                	li	a0,1
     542:	625000ef          	jal	1366 <exit>

0000000000000546 <test_sbrk_dealloc_flushes>:
{
     546:	711d                	addi	sp,sp,-96
     548:	ec86                	sd	ra,88(sp)
     54a:	e8a2                	sd	s0,80(sp)
     54c:	e4a6                	sd	s1,72(sp)
     54e:	e0ca                	sd	s2,64(sp)
     550:	fc4e                	sd	s3,56(sp)
     552:	1080                	addi	s0,sp,96
  char *p = sbrk(4 * 4096);
     554:	6511                	lui	a0,0x4
     556:	5dd000ef          	jal	1332 <sbrk>
  ASSERT(p != (char *)-1, "sbrk(4 * 4096) succeeds");
     55a:	57fd                	li	a5,-1
     55c:	0af50263          	beq	a0,a5,600 <test_sbrk_dealloc_flushes+0xba>
    p[i * 4096] = (char)(i + 1);
     560:	4785                	li	a5,1
     562:	00f50023          	sb	a5,0(a0) # 4000 <base+0xff0>
     566:	6785                	lui	a5,0x1
     568:	97aa                	add	a5,a5,a0
     56a:	4709                	li	a4,2
     56c:	00e78023          	sb	a4,0(a5) # 1000 <test_null_pointer+0x60>
     570:	6789                	lui	a5,0x2
     572:	97aa                	add	a5,a5,a0
     574:	470d                	li	a4,3
     576:	00e78023          	sb	a4,0(a5) # 2000 <malloc+0x710>
     57a:	678d                	lui	a5,0x3
     57c:	953e                	add	a0,a0,a5
     57e:	4791                	li	a5,4
     580:	00f50023          	sb	a5,0(a0)
  ASSERT(tlbstat(&before) == 0, "before sbrk shrink tlbstat succeeds");
     584:	fb840513          	addi	a0,s0,-72
     588:	701000ef          	jal	1488 <tlbstat>
     58c:	ed49                	bnez	a0,626 <test_sbrk_dealloc_flushes+0xe0>
  print_tlb_stats("Before sbrk(-4096) x4: ", &before);
     58e:	fb840593          	addi	a1,s0,-72
     592:	00002517          	auipc	a0,0x2
     596:	9c650513          	addi	a0,a0,-1594 # 1f58 <malloc+0x668>
     59a:	a67ff0ef          	jal	0 <print_tlb_stats>
     59e:	4491                	li	s1,4
    ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");
     5a0:	79fd                	lui	s3,0xfffff
     5a2:	597d                	li	s2,-1
     5a4:	854e                	mv	a0,s3
     5a6:	58d000ef          	jal	1332 <sbrk>
     5aa:	0b250163          	beq	a0,s2,64c <test_sbrk_dealloc_flushes+0x106>
  for (int i = 0; i < 4; i++)
     5ae:	34fd                	addiw	s1,s1,-1
     5b0:	f8f5                	bnez	s1,5a4 <test_sbrk_dealloc_flushes+0x5e>
  ASSERT(tlbstat(&after) == 0, "after sbrk shrink tlbstat succeeds");
     5b2:	fa040513          	addi	a0,s0,-96
     5b6:	6d3000ef          	jal	1488 <tlbstat>
     5ba:	ed45                	bnez	a0,672 <test_sbrk_dealloc_flushes+0x12c>
  print_tlb_stats("After sbrk(-4096) x4:  ", &after);
     5bc:	fa040593          	addi	a1,s0,-96
     5c0:	00002517          	auipc	a0,0x2
     5c4:	9f050513          	addi	a0,a0,-1552 # 1fb0 <malloc+0x6c0>
     5c8:	a39ff0ef          	jal	0 <print_tlb_stats>
  ASSERT(after.vm_flushes >= before.vm_flushes + 4,
     5cc:	fc043783          	ld	a5,-64(s0)
     5d0:	0791                	addi	a5,a5,4 # 3004 <freep+0x4>
     5d2:	fa843703          	ld	a4,-88(s0)
     5d6:	0cf76163          	bltu	a4,a5,698 <test_sbrk_dealloc_flushes+0x152>
  ASSERT(after.total_flushes > before.total_flushes,
     5da:	fa043703          	ld	a4,-96(s0)
     5de:	fb843783          	ld	a5,-72(s0)
     5e2:	0ce7fe63          	bgeu	a5,a4,6be <test_sbrk_dealloc_flushes+0x178>
  printf("[TC-004] PASS: Heap shrink sbrk(-n) triggered sfence_vma() and incremented vm_flushes.\n");
     5e6:	00002517          	auipc	a0,0x2
     5ea:	a4a50513          	addi	a0,a0,-1462 # 2030 <malloc+0x740>
     5ee:	24a010ef          	jal	1838 <printf>
}
     5f2:	60e6                	ld	ra,88(sp)
     5f4:	6446                	ld	s0,80(sp)
     5f6:	64a6                	ld	s1,72(sp)
     5f8:	6906                	ld	s2,64(sp)
     5fa:	79e2                	ld	s3,56(sp)
     5fc:	6125                	addi	sp,sp,96
     5fe:	8082                	ret
  ASSERT(p != (char *)-1, "sbrk(4 * 4096) succeeds");
     600:	05e00693          	li	a3,94
     604:	00001617          	auipc	a2,0x1
     608:	41460613          	addi	a2,a2,1044 # 1a18 <malloc+0x128>
     60c:	00002597          	auipc	a1,0x2
     610:	90c58593          	addi	a1,a1,-1780 # 1f18 <malloc+0x628>
     614:	00001517          	auipc	a0,0x1
     618:	43c50513          	addi	a0,a0,1084 # 1a50 <malloc+0x160>
     61c:	21c010ef          	jal	1838 <printf>
     620:	4505                	li	a0,1
     622:	545000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&before) == 0, "before sbrk shrink tlbstat succeeds");
     626:	06200693          	li	a3,98
     62a:	00001617          	auipc	a2,0x1
     62e:	3ee60613          	addi	a2,a2,1006 # 1a18 <malloc+0x128>
     632:	00002597          	auipc	a1,0x2
     636:	8fe58593          	addi	a1,a1,-1794 # 1f30 <malloc+0x640>
     63a:	00001517          	auipc	a0,0x1
     63e:	41650513          	addi	a0,a0,1046 # 1a50 <malloc+0x160>
     642:	1f6010ef          	jal	1838 <printf>
     646:	4505                	li	a0,1
     648:	51f000ef          	jal	1366 <exit>
    ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");
     64c:	06600693          	li	a3,102
     650:	00001617          	auipc	a2,0x1
     654:	3c860613          	addi	a2,a2,968 # 1a18 <malloc+0x128>
     658:	00002597          	auipc	a1,0x2
     65c:	91858593          	addi	a1,a1,-1768 # 1f70 <malloc+0x680>
     660:	00001517          	auipc	a0,0x1
     664:	3f050513          	addi	a0,a0,1008 # 1a50 <malloc+0x160>
     668:	1d0010ef          	jal	1838 <printf>
     66c:	4505                	li	a0,1
     66e:	4f9000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&after) == 0, "after sbrk shrink tlbstat succeeds");
     672:	06800693          	li	a3,104
     676:	00001617          	auipc	a2,0x1
     67a:	3a260613          	addi	a2,a2,930 # 1a18 <malloc+0x128>
     67e:	00002597          	auipc	a1,0x2
     682:	90a58593          	addi	a1,a1,-1782 # 1f88 <malloc+0x698>
     686:	00001517          	auipc	a0,0x1
     68a:	3ca50513          	addi	a0,a0,970 # 1a50 <malloc+0x160>
     68e:	1aa010ef          	jal	1838 <printf>
     692:	4505                	li	a0,1
     694:	4d3000ef          	jal	1366 <exit>
  ASSERT(after.vm_flushes >= before.vm_flushes + 4,
     698:	06b00693          	li	a3,107
     69c:	00001617          	auipc	a2,0x1
     6a0:	37c60613          	addi	a2,a2,892 # 1a18 <malloc+0x128>
     6a4:	00002597          	auipc	a1,0x2
     6a8:	92458593          	addi	a1,a1,-1756 # 1fc8 <malloc+0x6d8>
     6ac:	00001517          	auipc	a0,0x1
     6b0:	3a450513          	addi	a0,a0,932 # 1a50 <malloc+0x160>
     6b4:	184010ef          	jal	1838 <printf>
     6b8:	4505                	li	a0,1
     6ba:	4ad000ef          	jal	1366 <exit>
  ASSERT(after.total_flushes > before.total_flushes,
     6be:	06d00693          	li	a3,109
     6c2:	00001617          	auipc	a2,0x1
     6c6:	35660613          	addi	a2,a2,854 # 1a18 <malloc+0x128>
     6ca:	00002597          	auipc	a1,0x2
     6ce:	93e58593          	addi	a1,a1,-1730 # 2008 <malloc+0x718>
     6d2:	00001517          	auipc	a0,0x1
     6d6:	37e50513          	addi	a0,a0,894 # 1a50 <malloc+0x160>
     6da:	15e010ef          	jal	1838 <printf>
     6de:	4505                	li	a0,1
     6e0:	487000ef          	jal	1366 <exit>

00000000000006e4 <test_shm_tlb_flushes>:
{
     6e4:	715d                	addi	sp,sp,-80
     6e6:	e486                	sd	ra,72(sp)
     6e8:	e0a2                	sd	s0,64(sp)
     6ea:	fc26                	sd	s1,56(sp)
     6ec:	0880                	addi	s0,sp,80
  int shmid = shmget(9100, 4096);
     6ee:	6585                	lui	a1,0x1
     6f0:	6509                	lui	a0,0x2
     6f2:	38c50513          	addi	a0,a0,908 # 238c <malloc+0xa9c>
     6f6:	529000ef          	jal	141e <shmget>
  ASSERT(shmid >= 0, "shmget(9100, 4096) succeeds");
     6fa:	04054c63          	bltz	a0,752 <test_shm_tlb_flushes+0x6e>
     6fe:	84aa                	mv	s1,a0
  ASSERT(tlbstat(&before) == 0, "before shmat/shmdt tlbstat succeeds");
     700:	fc840513          	addi	a0,s0,-56
     704:	585000ef          	jal	1488 <tlbstat>
     708:	e925                	bnez	a0,778 <test_shm_tlb_flushes+0x94>
  void *va = shmat(shmid);
     70a:	8526                	mv	a0,s1
     70c:	51b000ef          	jal	1426 <shmat>
  ASSERT(va != (void *)-1, "shmat succeeds");
     710:	57fd                	li	a5,-1
     712:	08f50663          	beq	a0,a5,79e <test_shm_tlb_flushes+0xba>
  ((volatile char *)va)[0] = 'T';
     716:	05400793          	li	a5,84
     71a:	00f50023          	sb	a5,0(a0)
  ASSERT(shmdt(va) == 0, "shmdt succeeds");
     71e:	511000ef          	jal	142e <shmdt>
     722:	e14d                	bnez	a0,7c4 <test_shm_tlb_flushes+0xe0>
  ASSERT(tlbstat(&after) == 0, "after shmat/shmdt tlbstat succeeds");
     724:	fb040513          	addi	a0,s0,-80
     728:	561000ef          	jal	1488 <tlbstat>
     72c:	ed5d                	bnez	a0,7ea <test_shm_tlb_flushes+0x106>
  ASSERT(after.vm_flushes >= before.vm_flushes + 2,
     72e:	fd043783          	ld	a5,-48(s0)
     732:	0789                	addi	a5,a5,2
     734:	fb843703          	ld	a4,-72(s0)
     738:	0cf76c63          	bltu	a4,a5,810 <test_shm_tlb_flushes+0x12c>
  printf("[TC-005] PASS: Shared memory shmat()/shmdt() incremented vm_flushes (>= +2).\n");
     73c:	00002517          	auipc	a0,0x2
     740:	a0c50513          	addi	a0,a0,-1524 # 2148 <malloc+0x858>
     744:	0f4010ef          	jal	1838 <printf>
}
     748:	60a6                	ld	ra,72(sp)
     74a:	6406                	ld	s0,64(sp)
     74c:	74e2                	ld	s1,56(sp)
     74e:	6161                	addi	sp,sp,80
     750:	8082                	ret
  ASSERT(shmid >= 0, "shmget(9100, 4096) succeeds");
     752:	07800693          	li	a3,120
     756:	00001617          	auipc	a2,0x1
     75a:	2c260613          	addi	a2,a2,706 # 1a18 <malloc+0x128>
     75e:	00002597          	auipc	a1,0x2
     762:	92a58593          	addi	a1,a1,-1750 # 2088 <malloc+0x798>
     766:	00001517          	auipc	a0,0x1
     76a:	2ea50513          	addi	a0,a0,746 # 1a50 <malloc+0x160>
     76e:	0ca010ef          	jal	1838 <printf>
     772:	4505                	li	a0,1
     774:	3f3000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&before) == 0, "before shmat/shmdt tlbstat succeeds");
     778:	07a00693          	li	a3,122
     77c:	00001617          	auipc	a2,0x1
     780:	29c60613          	addi	a2,a2,668 # 1a18 <malloc+0x128>
     784:	00002597          	auipc	a1,0x2
     788:	92458593          	addi	a1,a1,-1756 # 20a8 <malloc+0x7b8>
     78c:	00001517          	auipc	a0,0x1
     790:	2c450513          	addi	a0,a0,708 # 1a50 <malloc+0x160>
     794:	0a4010ef          	jal	1838 <printf>
     798:	4505                	li	a0,1
     79a:	3cd000ef          	jal	1366 <exit>
  ASSERT(va != (void *)-1, "shmat succeeds");
     79e:	07c00693          	li	a3,124
     7a2:	00001617          	auipc	a2,0x1
     7a6:	27660613          	addi	a2,a2,630 # 1a18 <malloc+0x128>
     7aa:	00002597          	auipc	a1,0x2
     7ae:	92658593          	addi	a1,a1,-1754 # 20d0 <malloc+0x7e0>
     7b2:	00001517          	auipc	a0,0x1
     7b6:	29e50513          	addi	a0,a0,670 # 1a50 <malloc+0x160>
     7ba:	07e010ef          	jal	1838 <printf>
     7be:	4505                	li	a0,1
     7c0:	3a7000ef          	jal	1366 <exit>
  ASSERT(shmdt(va) == 0, "shmdt succeeds");
     7c4:	07e00693          	li	a3,126
     7c8:	00001617          	auipc	a2,0x1
     7cc:	25060613          	addi	a2,a2,592 # 1a18 <malloc+0x128>
     7d0:	00002597          	auipc	a1,0x2
     7d4:	91058593          	addi	a1,a1,-1776 # 20e0 <malloc+0x7f0>
     7d8:	00001517          	auipc	a0,0x1
     7dc:	27850513          	addi	a0,a0,632 # 1a50 <malloc+0x160>
     7e0:	058010ef          	jal	1838 <printf>
     7e4:	4505                	li	a0,1
     7e6:	381000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&after) == 0, "after shmat/shmdt tlbstat succeeds");
     7ea:	07f00693          	li	a3,127
     7ee:	00001617          	auipc	a2,0x1
     7f2:	22a60613          	addi	a2,a2,554 # 1a18 <malloc+0x128>
     7f6:	00002597          	auipc	a1,0x2
     7fa:	8fa58593          	addi	a1,a1,-1798 # 20f0 <malloc+0x800>
     7fe:	00001517          	auipc	a0,0x1
     802:	25250513          	addi	a0,a0,594 # 1a50 <malloc+0x160>
     806:	032010ef          	jal	1838 <printf>
     80a:	4505                	li	a0,1
     80c:	35b000ef          	jal	1366 <exit>
  ASSERT(after.vm_flushes >= before.vm_flushes + 2,
     810:	08100693          	li	a3,129
     814:	00001617          	auipc	a2,0x1
     818:	20460613          	addi	a2,a2,516 # 1a18 <malloc+0x128>
     81c:	00002597          	auipc	a1,0x2
     820:	8fc58593          	addi	a1,a1,-1796 # 2118 <malloc+0x828>
     824:	00001517          	auipc	a0,0x1
     828:	22c50513          	addi	a0,a0,556 # 1a50 <malloc+0x160>
     82c:	00c010ef          	jal	1838 <printf>
     830:	4505                	li	a0,1
     832:	335000ef          	jal	1366 <exit>

0000000000000836 <test_exec_tlb_flushes>:
{
     836:	711d                	addi	sp,sp,-96
     838:	ec86                	sd	ra,88(sp)
     83a:	e8a2                	sd	s0,80(sp)
     83c:	1080                	addi	s0,sp,96
  ASSERT(tlbstat(&before) == 0, "before exec tlbstat succeeds");
     83e:	fd840513          	addi	a0,s0,-40
     842:	447000ef          	jal	1488 <tlbstat>
     846:	ed25                	bnez	a0,8be <test_exec_tlb_flushes+0x88>
  print_tlb_stats("Before fork/exec: ", &before);
     848:	fd840593          	addi	a1,s0,-40
     84c:	00002517          	auipc	a0,0x2
     850:	96c50513          	addi	a0,a0,-1684 # 21b8 <malloc+0x8c8>
     854:	facff0ef          	jal	0 <print_tlb_stats>
  int pid = fork();
     858:	307000ef          	jal	135e <fork>
  ASSERT(pid >= 0, "fork for exec");
     85c:	08054463          	bltz	a0,8e4 <test_exec_tlb_flushes+0xae>
  if (pid == 0) {
     860:	c54d                	beqz	a0,90a <test_exec_tlb_flushes+0xd4>
  int st = 0;
     862:	fa042e23          	sw	zero,-68(s0)
  wait(&st);
     866:	fbc40513          	addi	a0,s0,-68
     86a:	305000ef          	jal	136e <wait>
  ASSERT(st == 0, "exec echo exited cleanly");
     86e:	fbc42783          	lw	a5,-68(s0)
     872:	e7e9                	bnez	a5,93c <test_exec_tlb_flushes+0x106>
  ASSERT(tlbstat(&after) == 0, "after exec tlbstat succeeds");
     874:	fc040513          	addi	a0,s0,-64
     878:	411000ef          	jal	1488 <tlbstat>
     87c:	0e051363          	bnez	a0,962 <test_exec_tlb_flushes+0x12c>
  print_tlb_stats("After fork/exec:  ", &after);
     880:	fc040593          	addi	a1,s0,-64
     884:	00002517          	auipc	a0,0x2
     888:	9b450513          	addi	a0,a0,-1612 # 2238 <malloc+0x948>
     88c:	f74ff0ef          	jal	0 <print_tlb_stats>
  ASSERT(after.vm_flushes >= before.vm_flushes + 1,
     890:	fe043783          	ld	a5,-32(s0)
     894:	0785                	addi	a5,a5,1
     896:	fc843703          	ld	a4,-56(s0)
     89a:	0ef76763          	bltu	a4,a5,988 <test_exec_tlb_flushes+0x152>
  ASSERT(after.ctx_flushes > before.ctx_flushes,
     89e:	fd043703          	ld	a4,-48(s0)
     8a2:	fe843783          	ld	a5,-24(s0)
     8a6:	10e7f463          	bgeu	a5,a4,9ae <test_exec_tlb_flushes+0x178>
  printf("[TC-006] PASS: exec() page-table replacement incremented vm_flushes and ctx_flushes.\n");
     8aa:	00002517          	auipc	a0,0x2
     8ae:	9ee50513          	addi	a0,a0,-1554 # 2298 <malloc+0x9a8>
     8b2:	787000ef          	jal	1838 <printf>
}
     8b6:	60e6                	ld	ra,88(sp)
     8b8:	6446                	ld	s0,80(sp)
     8ba:	6125                	addi	sp,sp,96
     8bc:	8082                	ret
  ASSERT(tlbstat(&before) == 0, "before exec tlbstat succeeds");
     8be:	08a00693          	li	a3,138
     8c2:	00001617          	auipc	a2,0x1
     8c6:	15660613          	addi	a2,a2,342 # 1a18 <malloc+0x128>
     8ca:	00002597          	auipc	a1,0x2
     8ce:	8ce58593          	addi	a1,a1,-1842 # 2198 <malloc+0x8a8>
     8d2:	00001517          	auipc	a0,0x1
     8d6:	17e50513          	addi	a0,a0,382 # 1a50 <malloc+0x160>
     8da:	75f000ef          	jal	1838 <printf>
     8de:	4505                	li	a0,1
     8e0:	287000ef          	jal	1366 <exit>
  ASSERT(pid >= 0, "fork for exec");
     8e4:	08e00693          	li	a3,142
     8e8:	00001617          	auipc	a2,0x1
     8ec:	13060613          	addi	a2,a2,304 # 1a18 <malloc+0x128>
     8f0:	00002597          	auipc	a1,0x2
     8f4:	8e058593          	addi	a1,a1,-1824 # 21d0 <malloc+0x8e0>
     8f8:	00001517          	auipc	a0,0x1
     8fc:	15850513          	addi	a0,a0,344 # 1a50 <malloc+0x160>
     900:	739000ef          	jal	1838 <printf>
     904:	4505                	li	a0,1
     906:	261000ef          	jal	1366 <exit>
    char *argv[] = {"echo", "tlbstat_exec_ok", 0};
     90a:	00002797          	auipc	a5,0x2
     90e:	8d678793          	addi	a5,a5,-1834 # 21e0 <malloc+0x8f0>
     912:	faf43023          	sd	a5,-96(s0)
     916:	00002797          	auipc	a5,0x2
     91a:	8d278793          	addi	a5,a5,-1838 # 21e8 <malloc+0x8f8>
     91e:	faf43423          	sd	a5,-88(s0)
     922:	fa043823          	sd	zero,-80(s0)
    exec("echo", argv);
     926:	fa040593          	addi	a1,s0,-96
     92a:	00002517          	auipc	a0,0x2
     92e:	8b650513          	addi	a0,a0,-1866 # 21e0 <malloc+0x8f0>
     932:	26d000ef          	jal	139e <exec>
    exit(1);
     936:	4505                	li	a0,1
     938:	22f000ef          	jal	1366 <exit>
  ASSERT(st == 0, "exec echo exited cleanly");
     93c:	09600693          	li	a3,150
     940:	00001617          	auipc	a2,0x1
     944:	0d860613          	addi	a2,a2,216 # 1a18 <malloc+0x128>
     948:	00002597          	auipc	a1,0x2
     94c:	8b058593          	addi	a1,a1,-1872 # 21f8 <malloc+0x908>
     950:	00001517          	auipc	a0,0x1
     954:	10050513          	addi	a0,a0,256 # 1a50 <malloc+0x160>
     958:	6e1000ef          	jal	1838 <printf>
     95c:	4505                	li	a0,1
     95e:	209000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&after) == 0, "after exec tlbstat succeeds");
     962:	09800693          	li	a3,152
     966:	00001617          	auipc	a2,0x1
     96a:	0b260613          	addi	a2,a2,178 # 1a18 <malloc+0x128>
     96e:	00002597          	auipc	a1,0x2
     972:	8aa58593          	addi	a1,a1,-1878 # 2218 <malloc+0x928>
     976:	00001517          	auipc	a0,0x1
     97a:	0da50513          	addi	a0,a0,218 # 1a50 <malloc+0x160>
     97e:	6bb000ef          	jal	1838 <printf>
     982:	4505                	li	a0,1
     984:	1e3000ef          	jal	1366 <exit>
  ASSERT(after.vm_flushes >= before.vm_flushes + 1,
     988:	09b00693          	li	a3,155
     98c:	00001617          	auipc	a2,0x1
     990:	08c60613          	addi	a2,a2,140 # 1a18 <malloc+0x128>
     994:	00002597          	auipc	a1,0x2
     998:	8bc58593          	addi	a1,a1,-1860 # 2250 <malloc+0x960>
     99c:	00001517          	auipc	a0,0x1
     9a0:	0b450513          	addi	a0,a0,180 # 1a50 <malloc+0x160>
     9a4:	695000ef          	jal	1838 <printf>
     9a8:	4505                	li	a0,1
     9aa:	1bd000ef          	jal	1366 <exit>
  ASSERT(after.ctx_flushes > before.ctx_flushes,
     9ae:	09d00693          	li	a3,157
     9b2:	00001617          	auipc	a2,0x1
     9b6:	06660613          	addi	a2,a2,102 # 1a18 <malloc+0x128>
     9ba:	00002597          	auipc	a1,0x2
     9be:	8be58593          	addi	a1,a1,-1858 # 2278 <malloc+0x988>
     9c2:	00001517          	auipc	a0,0x1
     9c6:	08e50513          	addi	a0,a0,142 # 1a50 <malloc+0x160>
     9ca:	66f000ef          	jal	1838 <printf>
     9ce:	4505                	li	a0,1
     9d0:	197000ef          	jal	1366 <exit>

00000000000009d4 <test_monotonic_counters>:
{
     9d4:	711d                	addi	sp,sp,-96
     9d6:	ec86                	sd	ra,88(sp)
     9d8:	e8a2                	sd	s0,80(sp)
     9da:	1080                	addi	s0,sp,96
  ASSERT(tlbstat(&s0) == 0, "s0 succeeds");
     9dc:	fd840513          	addi	a0,s0,-40
     9e0:	2a9000ef          	jal	1488 <tlbstat>
     9e4:	ed49                	bnez	a0,a7e <test_monotonic_counters+0xaa>
  pause(3);
     9e6:	450d                	li	a0,3
     9e8:	20f000ef          	jal	13f6 <pause>
  ASSERT(tlbstat(&s1) == 0, "s1 succeeds");
     9ec:	fc040513          	addi	a0,s0,-64
     9f0:	299000ef          	jal	1488 <tlbstat>
     9f4:	e945                	bnez	a0,aa4 <test_monotonic_counters+0xd0>
  ASSERT(s1.vm_flushes >= s0.vm_flushes, "vm_flushes monotonic");
     9f6:	fc843703          	ld	a4,-56(s0)
     9fa:	fe043783          	ld	a5,-32(s0)
     9fe:	0cf76663          	bltu	a4,a5,aca <test_monotonic_counters+0xf6>
  ASSERT(s1.ctx_flushes >= s0.ctx_flushes, "ctx_flushes monotonic");
     a02:	fd043703          	ld	a4,-48(s0)
     a06:	fe843783          	ld	a5,-24(s0)
     a0a:	0ef76363          	bltu	a4,a5,af0 <test_monotonic_counters+0x11c>
  ASSERT(s1.total_flushes > s0.total_flushes, "total_flushes advanced across pause");
     a0e:	fc043703          	ld	a4,-64(s0)
     a12:	fd843783          	ld	a5,-40(s0)
     a16:	10e7f063          	bgeu	a5,a4,b16 <test_monotonic_counters+0x142>
  char *p = sbrk(4096);
     a1a:	6505                	lui	a0,0x1
     a1c:	117000ef          	jal	1332 <sbrk>
  ASSERT(p != (char *)-1, "sbrk(4096) succeeds");
     a20:	57fd                	li	a5,-1
     a22:	10f50d63          	beq	a0,a5,b3c <test_monotonic_counters+0x168>
  p[0] = 42;
     a26:	02a00793          	li	a5,42
     a2a:	00f50023          	sb	a5,0(a0) # 1000 <test_null_pointer+0x60>
  ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");
     a2e:	757d                	lui	a0,0xfffff
     a30:	103000ef          	jal	1332 <sbrk>
     a34:	57fd                	li	a5,-1
     a36:	12f50663          	beq	a0,a5,b62 <test_monotonic_counters+0x18e>
  ASSERT(tlbstat(&s2) == 0, "s2 succeeds");
     a3a:	fa840513          	addi	a0,s0,-88
     a3e:	24b000ef          	jal	1488 <tlbstat>
     a42:	14051363          	bnez	a0,b88 <test_monotonic_counters+0x1b4>
  ASSERT(s2.vm_flushes > s1.vm_flushes, "vm_flushes strictly increased");
     a46:	fb043703          	ld	a4,-80(s0)
     a4a:	fc843783          	ld	a5,-56(s0)
     a4e:	16e7f063          	bgeu	a5,a4,bae <test_monotonic_counters+0x1da>
  ASSERT(s2.ctx_flushes >= s1.ctx_flushes, "ctx_flushes monotonic");
     a52:	fb843703          	ld	a4,-72(s0)
     a56:	fd043783          	ld	a5,-48(s0)
     a5a:	16f76d63          	bltu	a4,a5,bd4 <test_monotonic_counters+0x200>
  ASSERT(s2.total_flushes > s1.total_flushes, "total_flushes strictly increased");
     a5e:	fa843703          	ld	a4,-88(s0)
     a62:	fc043783          	ld	a5,-64(s0)
     a66:	18e7fa63          	bgeu	a5,a4,bfa <test_monotonic_counters+0x226>
  printf("[TC-007] PASS: Monotonic non-decreasing TLB flush counter behavior verified.\n");
     a6a:	00002517          	auipc	a0,0x2
     a6e:	96e50513          	addi	a0,a0,-1682 # 23d8 <malloc+0xae8>
     a72:	5c7000ef          	jal	1838 <printf>
}
     a76:	60e6                	ld	ra,88(sp)
     a78:	6446                	ld	s0,80(sp)
     a7a:	6125                	addi	sp,sp,96
     a7c:	8082                	ret
  ASSERT(tlbstat(&s0) == 0, "s0 succeeds");
     a7e:	0a600693          	li	a3,166
     a82:	00001617          	auipc	a2,0x1
     a86:	f9660613          	addi	a2,a2,-106 # 1a18 <malloc+0x128>
     a8a:	00002597          	auipc	a1,0x2
     a8e:	86658593          	addi	a1,a1,-1946 # 22f0 <malloc+0xa00>
     a92:	00001517          	auipc	a0,0x1
     a96:	fbe50513          	addi	a0,a0,-66 # 1a50 <malloc+0x160>
     a9a:	59f000ef          	jal	1838 <printf>
     a9e:	4505                	li	a0,1
     aa0:	0c7000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&s1) == 0, "s1 succeeds");
     aa4:	0a800693          	li	a3,168
     aa8:	00001617          	auipc	a2,0x1
     aac:	f7060613          	addi	a2,a2,-144 # 1a18 <malloc+0x128>
     ab0:	00002597          	auipc	a1,0x2
     ab4:	85058593          	addi	a1,a1,-1968 # 2300 <malloc+0xa10>
     ab8:	00001517          	auipc	a0,0x1
     abc:	f9850513          	addi	a0,a0,-104 # 1a50 <malloc+0x160>
     ac0:	579000ef          	jal	1838 <printf>
     ac4:	4505                	li	a0,1
     ac6:	0a1000ef          	jal	1366 <exit>
  ASSERT(s1.vm_flushes >= s0.vm_flushes, "vm_flushes monotonic");
     aca:	0aa00693          	li	a3,170
     ace:	00001617          	auipc	a2,0x1
     ad2:	f4a60613          	addi	a2,a2,-182 # 1a18 <malloc+0x128>
     ad6:	00002597          	auipc	a1,0x2
     ada:	83a58593          	addi	a1,a1,-1990 # 2310 <malloc+0xa20>
     ade:	00001517          	auipc	a0,0x1
     ae2:	f7250513          	addi	a0,a0,-142 # 1a50 <malloc+0x160>
     ae6:	553000ef          	jal	1838 <printf>
     aea:	4505                	li	a0,1
     aec:	07b000ef          	jal	1366 <exit>
  ASSERT(s1.ctx_flushes >= s0.ctx_flushes, "ctx_flushes monotonic");
     af0:	0ab00693          	li	a3,171
     af4:	00001617          	auipc	a2,0x1
     af8:	f2460613          	addi	a2,a2,-220 # 1a18 <malloc+0x128>
     afc:	00002597          	auipc	a1,0x2
     b00:	82c58593          	addi	a1,a1,-2004 # 2328 <malloc+0xa38>
     b04:	00001517          	auipc	a0,0x1
     b08:	f4c50513          	addi	a0,a0,-180 # 1a50 <malloc+0x160>
     b0c:	52d000ef          	jal	1838 <printf>
     b10:	4505                	li	a0,1
     b12:	055000ef          	jal	1366 <exit>
  ASSERT(s1.total_flushes > s0.total_flushes, "total_flushes advanced across pause");
     b16:	0ac00693          	li	a3,172
     b1a:	00001617          	auipc	a2,0x1
     b1e:	efe60613          	addi	a2,a2,-258 # 1a18 <malloc+0x128>
     b22:	00002597          	auipc	a1,0x2
     b26:	81e58593          	addi	a1,a1,-2018 # 2340 <malloc+0xa50>
     b2a:	00001517          	auipc	a0,0x1
     b2e:	f2650513          	addi	a0,a0,-218 # 1a50 <malloc+0x160>
     b32:	507000ef          	jal	1838 <printf>
     b36:	4505                	li	a0,1
     b38:	02f000ef          	jal	1366 <exit>
  ASSERT(p != (char *)-1, "sbrk(4096) succeeds");
     b3c:	0af00693          	li	a3,175
     b40:	00001617          	auipc	a2,0x1
     b44:	ed860613          	addi	a2,a2,-296 # 1a18 <malloc+0x128>
     b48:	00002597          	auipc	a1,0x2
     b4c:	82058593          	addi	a1,a1,-2016 # 2368 <malloc+0xa78>
     b50:	00001517          	auipc	a0,0x1
     b54:	f0050513          	addi	a0,a0,-256 # 1a50 <malloc+0x160>
     b58:	4e1000ef          	jal	1838 <printf>
     b5c:	4505                	li	a0,1
     b5e:	009000ef          	jal	1366 <exit>
  ASSERT(sbrk(-4096) != (char *)-1, "sbrk(-4096) succeeds");
     b62:	0b100693          	li	a3,177
     b66:	00001617          	auipc	a2,0x1
     b6a:	eb260613          	addi	a2,a2,-334 # 1a18 <malloc+0x128>
     b6e:	00001597          	auipc	a1,0x1
     b72:	40258593          	addi	a1,a1,1026 # 1f70 <malloc+0x680>
     b76:	00001517          	auipc	a0,0x1
     b7a:	eda50513          	addi	a0,a0,-294 # 1a50 <malloc+0x160>
     b7e:	4bb000ef          	jal	1838 <printf>
     b82:	4505                	li	a0,1
     b84:	7e2000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&s2) == 0, "s2 succeeds");
     b88:	0b300693          	li	a3,179
     b8c:	00001617          	auipc	a2,0x1
     b90:	e8c60613          	addi	a2,a2,-372 # 1a18 <malloc+0x128>
     b94:	00001597          	auipc	a1,0x1
     b98:	7ec58593          	addi	a1,a1,2028 # 2380 <malloc+0xa90>
     b9c:	00001517          	auipc	a0,0x1
     ba0:	eb450513          	addi	a0,a0,-332 # 1a50 <malloc+0x160>
     ba4:	495000ef          	jal	1838 <printf>
     ba8:	4505                	li	a0,1
     baa:	7bc000ef          	jal	1366 <exit>
  ASSERT(s2.vm_flushes > s1.vm_flushes, "vm_flushes strictly increased");
     bae:	0b400693          	li	a3,180
     bb2:	00001617          	auipc	a2,0x1
     bb6:	e6660613          	addi	a2,a2,-410 # 1a18 <malloc+0x128>
     bba:	00001597          	auipc	a1,0x1
     bbe:	7d658593          	addi	a1,a1,2006 # 2390 <malloc+0xaa0>
     bc2:	00001517          	auipc	a0,0x1
     bc6:	e8e50513          	addi	a0,a0,-370 # 1a50 <malloc+0x160>
     bca:	46f000ef          	jal	1838 <printf>
     bce:	4505                	li	a0,1
     bd0:	796000ef          	jal	1366 <exit>
  ASSERT(s2.ctx_flushes >= s1.ctx_flushes, "ctx_flushes monotonic");
     bd4:	0b500693          	li	a3,181
     bd8:	00001617          	auipc	a2,0x1
     bdc:	e4060613          	addi	a2,a2,-448 # 1a18 <malloc+0x128>
     be0:	00001597          	auipc	a1,0x1
     be4:	74858593          	addi	a1,a1,1864 # 2328 <malloc+0xa38>
     be8:	00001517          	auipc	a0,0x1
     bec:	e6850513          	addi	a0,a0,-408 # 1a50 <malloc+0x160>
     bf0:	449000ef          	jal	1838 <printf>
     bf4:	4505                	li	a0,1
     bf6:	770000ef          	jal	1366 <exit>
  ASSERT(s2.total_flushes > s1.total_flushes, "total_flushes strictly increased");
     bfa:	0b600693          	li	a3,182
     bfe:	00001617          	auipc	a2,0x1
     c02:	e1a60613          	addi	a2,a2,-486 # 1a18 <malloc+0x128>
     c06:	00001597          	auipc	a1,0x1
     c0a:	7aa58593          	addi	a1,a1,1962 # 23b0 <malloc+0xac0>
     c0e:	00001517          	auipc	a0,0x1
     c12:	e4250513          	addi	a0,a0,-446 # 1a50 <malloc+0x160>
     c16:	423000ef          	jal	1838 <printf>
     c1a:	4505                	li	a0,1
     c1c:	74a000ef          	jal	1366 <exit>

0000000000000c20 <test_smp_atomic_stress>:
{
     c20:	7175                	addi	sp,sp,-144
     c22:	e506                	sd	ra,136(sp)
     c24:	e122                	sd	s0,128(sp)
     c26:	fca6                	sd	s1,120(sp)
     c28:	f8ca                	sd	s2,112(sp)
     c2a:	f4ce                	sd	s3,104(sp)
     c2c:	f0d2                	sd	s4,96(sp)
     c2e:	ecd6                	sd	s5,88(sp)
     c30:	e8da                	sd	s6,80(sp)
     c32:	0900                	addi	s0,sp,144
  ASSERT(tlbstat(&before) == 0, "before stress succeeds");
     c34:	fa840513          	addi	a0,s0,-88
     c38:	051000ef          	jal	1488 <tlbstat>
     c3c:	e51d                	bnez	a0,c6a <test_smp_atomic_stress+0x4a>
     c3e:	8aaa                	mv	s5,a0
  prev = before;
     c40:	fa843a03          	ld	s4,-88(s0)
     c44:	fb043903          	ld	s2,-80(s0)
     c48:	fb843483          	ld	s1,-72(s0)
  for (int w = 0; w < 4; w++) {
     c4c:	4b11                	li	s6,4
    int pid = fork();
     c4e:	710000ef          	jal	135e <fork>
     c52:	89aa                	mv	s3,a0
    ASSERT(pid >= 0, "fork tlb worker");
     c54:	02054e63          	bltz	a0,c90 <test_smp_atomic_stress+0x70>
    if (pid == 0) {
     c58:	cd39                	beqz	a0,cb6 <test_smp_atomic_stress+0x96>
  for (int w = 0; w < 4; w++) {
     c5a:	2a85                	addiw	s5,s5,1
     c5c:	ff6a99e3          	bne	s5,s6,c4e <test_smp_atomic_stress+0x2e>
     c60:	02800993          	li	s3,40
    ASSERT(tlbstat(&snap) == 0, "concurrent tlbstat poll succeeds");
     c64:	f9040a93          	addi	s5,s0,-112
     c68:	a29d                	j	dce <test_smp_atomic_stress+0x1ae>
  ASSERT(tlbstat(&before) == 0, "before stress succeeds");
     c6a:	0bf00693          	li	a3,191
     c6e:	00001617          	auipc	a2,0x1
     c72:	daa60613          	addi	a2,a2,-598 # 1a18 <malloc+0x128>
     c76:	00001597          	auipc	a1,0x1
     c7a:	7b258593          	addi	a1,a1,1970 # 2428 <malloc+0xb38>
     c7e:	00001517          	auipc	a0,0x1
     c82:	dd250513          	addi	a0,a0,-558 # 1a50 <malloc+0x160>
     c86:	3b3000ef          	jal	1838 <printf>
     c8a:	4505                	li	a0,1
     c8c:	6da000ef          	jal	1366 <exit>
    ASSERT(pid >= 0, "fork tlb worker");
     c90:	0c400693          	li	a3,196
     c94:	00001617          	auipc	a2,0x1
     c98:	d8460613          	addi	a2,a2,-636 # 1a18 <malloc+0x128>
     c9c:	00001597          	auipc	a1,0x1
     ca0:	7a458593          	addi	a1,a1,1956 # 2440 <malloc+0xb50>
     ca4:	00001517          	auipc	a0,0x1
     ca8:	dac50513          	addi	a0,a0,-596 # 1a50 <malloc+0x160>
     cac:	38d000ef          	jal	1838 <printf>
     cb0:	4505                	li	a0,1
     cb2:	6b4000ef          	jal	1366 <exit>
        char *m = sbrk(4096);
     cb6:	6a05                	lui	s4,0x1
        ASSERT(m != (char *)-1, "worker sbrk(4096) succeeds");
     cb8:	54fd                	li	s1,-1
        int shmid = shmget(9200 + w, 4096);
     cba:	6789                	lui	a5,0x2
     cbc:	3f07879b          	addiw	a5,a5,1008 # 23f0 <malloc+0xb00>
     cc0:	00fa8abb          	addw	s5,s5,a5
      for (int iter = 0; iter < 20; iter++) {
     cc4:	4b51                	li	s6,20
        char *m = sbrk(4096);
     cc6:	8552                	mv	a0,s4
     cc8:	66a000ef          	jal	1332 <sbrk>
        ASSERT(m != (char *)-1, "worker sbrk(4096) succeeds");
     ccc:	02950f63          	beq	a0,s1,d0a <test_smp_atomic_stress+0xea>
        m[0] = (char)iter;
     cd0:	0ff9f913          	zext.b	s2,s3
     cd4:	01250023          	sb	s2,0(a0)
        ASSERT(sbrk(-4096) != (char *)-1, "worker sbrk(-4096) succeeds");
     cd8:	757d                	lui	a0,0xfffff
     cda:	658000ef          	jal	1332 <sbrk>
     cde:	04950963          	beq	a0,s1,d30 <test_smp_atomic_stress+0x110>
        int shmid = shmget(9200 + w, 4096);
     ce2:	85d2                	mv	a1,s4
     ce4:	8556                	mv	a0,s5
     ce6:	738000ef          	jal	141e <shmget>
        ASSERT(shmid >= 0, "worker shmget succeeds");
     cea:	06054663          	bltz	a0,d56 <test_smp_atomic_stress+0x136>
        void *va = shmat(shmid);
     cee:	738000ef          	jal	1426 <shmat>
        ASSERT(va != (void *)-1, "worker shmat succeeds");
     cf2:	08950563          	beq	a0,s1,d7c <test_smp_atomic_stress+0x15c>
        ((volatile char *)va)[0] = (char)iter;
     cf6:	01250023          	sb	s2,0(a0) # fffffffffffff000 <base+0xffffffffffffbff0>
        ASSERT(shmdt(va) == 0, "worker shmdt succeeds");
     cfa:	734000ef          	jal	142e <shmdt>
     cfe:	e155                	bnez	a0,da2 <test_smp_atomic_stress+0x182>
      for (int iter = 0; iter < 20; iter++) {
     d00:	2985                	addiw	s3,s3,1 # fffffffffffff001 <base+0xffffffffffffbff1>
     d02:	fd6992e3          	bne	s3,s6,cc6 <test_smp_atomic_stress+0xa6>
      exit(0);
     d06:	660000ef          	jal	1366 <exit>
        ASSERT(m != (char *)-1, "worker sbrk(4096) succeeds");
     d0a:	0c800693          	li	a3,200
     d0e:	00001617          	auipc	a2,0x1
     d12:	d0a60613          	addi	a2,a2,-758 # 1a18 <malloc+0x128>
     d16:	00001597          	auipc	a1,0x1
     d1a:	73a58593          	addi	a1,a1,1850 # 2450 <malloc+0xb60>
     d1e:	00001517          	auipc	a0,0x1
     d22:	d3250513          	addi	a0,a0,-718 # 1a50 <malloc+0x160>
     d26:	313000ef          	jal	1838 <printf>
     d2a:	4505                	li	a0,1
     d2c:	63a000ef          	jal	1366 <exit>
        ASSERT(sbrk(-4096) != (char *)-1, "worker sbrk(-4096) succeeds");
     d30:	0ca00693          	li	a3,202
     d34:	00001617          	auipc	a2,0x1
     d38:	ce460613          	addi	a2,a2,-796 # 1a18 <malloc+0x128>
     d3c:	00001597          	auipc	a1,0x1
     d40:	73458593          	addi	a1,a1,1844 # 2470 <malloc+0xb80>
     d44:	00001517          	auipc	a0,0x1
     d48:	d0c50513          	addi	a0,a0,-756 # 1a50 <malloc+0x160>
     d4c:	2ed000ef          	jal	1838 <printf>
     d50:	4505                	li	a0,1
     d52:	614000ef          	jal	1366 <exit>
        ASSERT(shmid >= 0, "worker shmget succeeds");
     d56:	0cd00693          	li	a3,205
     d5a:	00001617          	auipc	a2,0x1
     d5e:	cbe60613          	addi	a2,a2,-834 # 1a18 <malloc+0x128>
     d62:	00001597          	auipc	a1,0x1
     d66:	72e58593          	addi	a1,a1,1838 # 2490 <malloc+0xba0>
     d6a:	00001517          	auipc	a0,0x1
     d6e:	ce650513          	addi	a0,a0,-794 # 1a50 <malloc+0x160>
     d72:	2c7000ef          	jal	1838 <printf>
     d76:	4505                	li	a0,1
     d78:	5ee000ef          	jal	1366 <exit>
        ASSERT(va != (void *)-1, "worker shmat succeeds");
     d7c:	0cf00693          	li	a3,207
     d80:	00001617          	auipc	a2,0x1
     d84:	c9860613          	addi	a2,a2,-872 # 1a18 <malloc+0x128>
     d88:	00001597          	auipc	a1,0x1
     d8c:	72058593          	addi	a1,a1,1824 # 24a8 <malloc+0xbb8>
     d90:	00001517          	auipc	a0,0x1
     d94:	cc050513          	addi	a0,a0,-832 # 1a50 <malloc+0x160>
     d98:	2a1000ef          	jal	1838 <printf>
     d9c:	4505                	li	a0,1
     d9e:	5c8000ef          	jal	1366 <exit>
        ASSERT(shmdt(va) == 0, "worker shmdt succeeds");
     da2:	0d100693          	li	a3,209
     da6:	00001617          	auipc	a2,0x1
     daa:	c7260613          	addi	a2,a2,-910 # 1a18 <malloc+0x128>
     dae:	00001597          	auipc	a1,0x1
     db2:	71258593          	addi	a1,a1,1810 # 24c0 <malloc+0xbd0>
     db6:	00001517          	auipc	a0,0x1
     dba:	c9a50513          	addi	a0,a0,-870 # 1a50 <malloc+0x160>
     dbe:	27b000ef          	jal	1838 <printf>
     dc2:	4505                	li	a0,1
     dc4:	5a2000ef          	jal	1366 <exit>
     dc8:	8a3e                	mv	s4,a5
     dca:	893a                	mv	s2,a4
     dcc:	84b6                	mv	s1,a3
    ASSERT(tlbstat(&snap) == 0, "concurrent tlbstat poll succeeds");
     dce:	8556                	mv	a0,s5
     dd0:	6b8000ef          	jal	1488 <tlbstat>
     dd4:	e169                	bnez	a0,e96 <test_smp_atomic_stress+0x276>
    ASSERT(snap.total_flushes == snap.vm_flushes + snap.ctx_flushes,
     dd6:	f9043783          	ld	a5,-112(s0)
     dda:	f9843703          	ld	a4,-104(s0)
     dde:	fa043683          	ld	a3,-96(s0)
     de2:	00d70633          	add	a2,a4,a3
     de6:	0cc79b63          	bne	a5,a2,ebc <test_smp_atomic_stress+0x29c>
    ASSERT(snap.vm_flushes >= prev.vm_flushes &&
     dea:	0096b4b3          	sltu	s1,a3,s1
     dee:	01273933          	sltu	s2,a4,s2
     df2:	0124e4b3          	or	s1,s1,s2
     df6:	0e049663          	bnez	s1,ee2 <test_smp_atomic_stress+0x2c2>
     dfa:	0f47e463          	bltu	a5,s4,ee2 <test_smp_atomic_stress+0x2c2>
  for (int k = 0; k < 40; k++) {
     dfe:	39fd                	addiw	s3,s3,-1
     e00:	fc0994e3          	bnez	s3,dc8 <test_smp_atomic_stress+0x1a8>
     e04:	4491                	li	s1,4
    int pid = wait(&st);
     e06:	f7440913          	addi	s2,s0,-140
    int st = 0;
     e0a:	f6042a23          	sw	zero,-140(s0)
    int pid = wait(&st);
     e0e:	854a                	mv	a0,s2
     e10:	55e000ef          	jal	136e <wait>
    ASSERT(pid > 0 && st == 0, "worker exited cleanly");
     e14:	0ea05a63          	blez	a0,f08 <test_smp_atomic_stress+0x2e8>
     e18:	f7442783          	lw	a5,-140(s0)
     e1c:	0e079663          	bnez	a5,f08 <test_smp_atomic_stress+0x2e8>
  for (int w = 0; w < 4; w++) {
     e20:	34fd                	addiw	s1,s1,-1
     e22:	f4e5                	bnez	s1,e0a <test_smp_atomic_stress+0x1ea>
  ASSERT(tlbstat(&after) == 0, "after stress succeeds");
     e24:	f7840513          	addi	a0,s0,-136
     e28:	660000ef          	jal	1488 <tlbstat>
     e2c:	10051163          	bnez	a0,f2e <test_smp_atomic_stress+0x30e>
  printf("  [TLBSTAT] Aggregate SMP delta: total=+%lu vm=+%lu ctx=+%lu\n",
     e30:	f8843683          	ld	a3,-120(s0)
     e34:	fb843783          	ld	a5,-72(s0)
     e38:	8e9d                	sub	a3,a3,a5
     e3a:	f8043603          	ld	a2,-128(s0)
     e3e:	fb043783          	ld	a5,-80(s0)
     e42:	8e1d                	sub	a2,a2,a5
     e44:	f7843583          	ld	a1,-136(s0)
     e48:	fa843783          	ld	a5,-88(s0)
     e4c:	8d9d                	sub	a1,a1,a5
     e4e:	00001517          	auipc	a0,0x1
     e52:	72a50513          	addi	a0,a0,1834 # 2578 <malloc+0xc88>
     e56:	1e3000ef          	jal	1838 <printf>
  ASSERT(after.vm_flushes >= before.vm_flushes + 160,
     e5a:	fb043783          	ld	a5,-80(s0)
     e5e:	0a078793          	addi	a5,a5,160
     e62:	f8043703          	ld	a4,-128(s0)
     e66:	0ef76763          	bltu	a4,a5,f54 <test_smp_atomic_stress+0x334>
  ASSERT(after.ctx_flushes > before.ctx_flushes,
     e6a:	f8843703          	ld	a4,-120(s0)
     e6e:	fb843783          	ld	a5,-72(s0)
     e72:	10e7f463          	bgeu	a5,a4,f7a <test_smp_atomic_stress+0x35a>
  printf("[TC-008] PASS: Multi-core SMP atomic TLB flush stress test verified.\n");
     e76:	00001517          	auipc	a0,0x1
     e7a:	79250513          	addi	a0,a0,1938 # 2608 <malloc+0xd18>
     e7e:	1bb000ef          	jal	1838 <printf>
}
     e82:	60aa                	ld	ra,136(sp)
     e84:	640a                	ld	s0,128(sp)
     e86:	74e6                	ld	s1,120(sp)
     e88:	7946                	ld	s2,112(sp)
     e8a:	79a6                	ld	s3,104(sp)
     e8c:	7a06                	ld	s4,96(sp)
     e8e:	6ae6                	ld	s5,88(sp)
     e90:	6b46                	ld	s6,80(sp)
     e92:	6149                	addi	sp,sp,144
     e94:	8082                	ret
    ASSERT(tlbstat(&snap) == 0, "concurrent tlbstat poll succeeds");
     e96:	0d800693          	li	a3,216
     e9a:	00001617          	auipc	a2,0x1
     e9e:	b7e60613          	addi	a2,a2,-1154 # 1a18 <malloc+0x128>
     ea2:	00001597          	auipc	a1,0x1
     ea6:	63658593          	addi	a1,a1,1590 # 24d8 <malloc+0xbe8>
     eaa:	00001517          	auipc	a0,0x1
     eae:	ba650513          	addi	a0,a0,-1114 # 1a50 <malloc+0x160>
     eb2:	187000ef          	jal	1838 <printf>
     eb6:	4505                	li	a0,1
     eb8:	4ae000ef          	jal	1366 <exit>
    ASSERT(snap.total_flushes == snap.vm_flushes + snap.ctx_flushes,
     ebc:	0d900693          	li	a3,217
     ec0:	00001617          	auipc	a2,0x1
     ec4:	b5860613          	addi	a2,a2,-1192 # 1a18 <malloc+0x128>
     ec8:	00001597          	auipc	a1,0x1
     ecc:	63858593          	addi	a1,a1,1592 # 2500 <malloc+0xc10>
     ed0:	00001517          	auipc	a0,0x1
     ed4:	b8050513          	addi	a0,a0,-1152 # 1a50 <malloc+0x160>
     ed8:	161000ef          	jal	1838 <printf>
     edc:	4505                	li	a0,1
     ede:	488000ef          	jal	1366 <exit>
    ASSERT(snap.vm_flushes >= prev.vm_flushes &&
     ee2:	0db00693          	li	a3,219
     ee6:	00001617          	auipc	a2,0x1
     eea:	b3260613          	addi	a2,a2,-1230 # 1a18 <malloc+0x128>
     eee:	00001597          	auipc	a1,0x1
     ef2:	63258593          	addi	a1,a1,1586 # 2520 <malloc+0xc30>
     ef6:	00001517          	auipc	a0,0x1
     efa:	b5a50513          	addi	a0,a0,-1190 # 1a50 <malloc+0x160>
     efe:	13b000ef          	jal	1838 <printf>
     f02:	4505                	li	a0,1
     f04:	462000ef          	jal	1366 <exit>
    ASSERT(pid > 0 && st == 0, "worker exited cleanly");
     f08:	0e500693          	li	a3,229
     f0c:	00001617          	auipc	a2,0x1
     f10:	b0c60613          	addi	a2,a2,-1268 # 1a18 <malloc+0x128>
     f14:	00001597          	auipc	a1,0x1
     f18:	63458593          	addi	a1,a1,1588 # 2548 <malloc+0xc58>
     f1c:	00001517          	auipc	a0,0x1
     f20:	b3450513          	addi	a0,a0,-1228 # 1a50 <malloc+0x160>
     f24:	115000ef          	jal	1838 <printf>
     f28:	4505                	li	a0,1
     f2a:	43c000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&after) == 0, "after stress succeeds");
     f2e:	0e800693          	li	a3,232
     f32:	00001617          	auipc	a2,0x1
     f36:	ae660613          	addi	a2,a2,-1306 # 1a18 <malloc+0x128>
     f3a:	00001597          	auipc	a1,0x1
     f3e:	62658593          	addi	a1,a1,1574 # 2560 <malloc+0xc70>
     f42:	00001517          	auipc	a0,0x1
     f46:	b0e50513          	addi	a0,a0,-1266 # 1a50 <malloc+0x160>
     f4a:	0ef000ef          	jal	1838 <printf>
     f4e:	4505                	li	a0,1
     f50:	416000ef          	jal	1366 <exit>
  ASSERT(after.vm_flushes >= before.vm_flushes + 160,
     f54:	0ed00693          	li	a3,237
     f58:	00001617          	auipc	a2,0x1
     f5c:	ac060613          	addi	a2,a2,-1344 # 1a18 <malloc+0x128>
     f60:	00001597          	auipc	a1,0x1
     f64:	65858593          	addi	a1,a1,1624 # 25b8 <malloc+0xcc8>
     f68:	00001517          	auipc	a0,0x1
     f6c:	ae850513          	addi	a0,a0,-1304 # 1a50 <malloc+0x160>
     f70:	0c9000ef          	jal	1838 <printf>
     f74:	4505                	li	a0,1
     f76:	3f0000ef          	jal	1366 <exit>
  ASSERT(after.ctx_flushes > before.ctx_flushes,
     f7a:	0ef00693          	li	a3,239
     f7e:	00001617          	auipc	a2,0x1
     f82:	a9a60613          	addi	a2,a2,-1382 # 1a18 <malloc+0x128>
     f86:	00001597          	auipc	a1,0x1
     f8a:	66258593          	addi	a1,a1,1634 # 25e8 <malloc+0xcf8>
     f8e:	00001517          	auipc	a0,0x1
     f92:	ac250513          	addi	a0,a0,-1342 # 1a50 <malloc+0x160>
     f96:	0a3000ef          	jal	1838 <printf>
     f9a:	4505                	li	a0,1
     f9c:	3ca000ef          	jal	1366 <exit>

0000000000000fa0 <test_null_pointer>:
{
     fa0:	7179                	addi	sp,sp,-48
     fa2:	f406                	sd	ra,40(sp)
     fa4:	f022                	sd	s0,32(sp)
     fa6:	1800                	addi	s0,sp,48
  int rc = tlbstat((struct tlb_stats *)0);
     fa8:	4501                	li	a0,0
     faa:	4de000ef          	jal	1488 <tlbstat>
  ASSERT(rc == -1, "tlbstat(0) returns -1");
     fae:	57fd                	li	a5,-1
     fb0:	02f51163          	bne	a0,a5,fd2 <test_null_pointer+0x32>
  ASSERT(tlbstat(&valid_st) == 0, "valid tlbstat(&valid_st) succeeds after NULL test");
     fb4:	fd840513          	addi	a0,s0,-40
     fb8:	4d0000ef          	jal	1488 <tlbstat>
     fbc:	ed15                	bnez	a0,ff8 <test_null_pointer+0x58>
  printf("[TC-009] PASS: NULL pointer rejected cleanly with -1.\n");
     fbe:	00001517          	auipc	a0,0x1
     fc2:	6e250513          	addi	a0,a0,1762 # 26a0 <malloc+0xdb0>
     fc6:	073000ef          	jal	1838 <printf>
}
     fca:	70a2                	ld	ra,40(sp)
     fcc:	7402                	ld	s0,32(sp)
     fce:	6145                	addi	sp,sp,48
     fd0:	8082                	ret
  ASSERT(rc == -1, "tlbstat(0) returns -1");
     fd2:	0f800693          	li	a3,248
     fd6:	00001617          	auipc	a2,0x1
     fda:	a4260613          	addi	a2,a2,-1470 # 1a18 <malloc+0x128>
     fde:	00001597          	auipc	a1,0x1
     fe2:	67258593          	addi	a1,a1,1650 # 2650 <malloc+0xd60>
     fe6:	00001517          	auipc	a0,0x1
     fea:	a6a50513          	addi	a0,a0,-1430 # 1a50 <malloc+0x160>
     fee:	04b000ef          	jal	1838 <printf>
     ff2:	4505                	li	a0,1
     ff4:	372000ef          	jal	1366 <exit>
  ASSERT(tlbstat(&valid_st) == 0, "valid tlbstat(&valid_st) succeeds after NULL test");
     ff8:	0fb00693          	li	a3,251
     ffc:	00001617          	auipc	a2,0x1
    1000:	a1c60613          	addi	a2,a2,-1508 # 1a18 <malloc+0x128>
    1004:	00001597          	auipc	a1,0x1
    1008:	66458593          	addi	a1,a1,1636 # 2668 <malloc+0xd78>
    100c:	00001517          	auipc	a0,0x1
    1010:	a4450513          	addi	a0,a0,-1468 # 1a50 <malloc+0x160>
    1014:	025000ef          	jal	1838 <printf>
    1018:	4505                	li	a0,1
    101a:	34c000ef          	jal	1366 <exit>

000000000000101e <main>:

int
main(int argc, char *argv[])
{
    101e:	7179                	addi	sp,sp,-48
    1020:	f406                	sd	ra,40(sp)
    1022:	f022                	sd	s0,32(sp)
    1024:	1800                	addi	s0,sp,48
  printf("=== RUNNING MODULE 10 TEST SUITE (tlbstat) ===\n");
    1026:	00001517          	auipc	a0,0x1
    102a:	6b250513          	addi	a0,a0,1714 # 26d8 <malloc+0xde8>
    102e:	00b000ef          	jal	1838 <printf>

  test_syscall_wiring();
    1032:	97cff0ef          	jal	1ae <test_syscall_wiring>
  test_baseline_counters();
    1036:	9d2ff0ef          	jal	208 <test_baseline_counters>
  test_breakdown_invariant();
    103a:	ac4ff0ef          	jal	2fe <test_breakdown_invariant>
  test_context_switch_flushes();
    103e:	b64ff0ef          	jal	3a2 <test_context_switch_flushes>
  test_sbrk_dealloc_flushes();
    1042:	d04ff0ef          	jal	546 <test_sbrk_dealloc_flushes>
  test_shm_tlb_flushes();
    1046:	e9eff0ef          	jal	6e4 <test_shm_tlb_flushes>
  test_exec_tlb_flushes();
    104a:	fecff0ef          	jal	836 <test_exec_tlb_flushes>
  test_monotonic_counters();
    104e:	987ff0ef          	jal	9d4 <test_monotonic_counters>
  test_smp_atomic_stress();
    1052:	bcfff0ef          	jal	c20 <test_smp_atomic_stress>
  test_null_pointer();
    1056:	f4bff0ef          	jal	fa0 <test_null_pointer>
  test_invalid_pointers();
    105a:	fcbfe0ef          	jal	24 <test_invalid_pointers>

  struct tlb_stats final_st;
  ASSERT(tlbstat(&final_st) == 0, "final tlbstat succeeds");
    105e:	fd840513          	addi	a0,s0,-40
    1062:	426000ef          	jal	1488 <tlbstat>
    1066:	c505                	beqz	a0,108e <main+0x70>
    1068:	12600693          	li	a3,294
    106c:	00001617          	auipc	a2,0x1
    1070:	9ac60613          	addi	a2,a2,-1620 # 1a18 <malloc+0x128>
    1074:	00001597          	auipc	a1,0x1
    1078:	69458593          	addi	a1,a1,1684 # 2708 <malloc+0xe18>
    107c:	00001517          	auipc	a0,0x1
    1080:	9d450513          	addi	a0,a0,-1580 # 1a50 <malloc+0x160>
    1084:	7b4000ef          	jal	1838 <printf>
    1088:	4505                	li	a0,1
    108a:	2dc000ef          	jal	1366 <exit>
  print_tlb_stats("Final summary: ", &final_st);
    108e:	fd840593          	addi	a1,s0,-40
    1092:	00001517          	auipc	a0,0x1
    1096:	68e50513          	addi	a0,a0,1678 # 2720 <malloc+0xe30>
    109a:	f67fe0ef          	jal	0 <print_tlb_stats>

  printf("=== ALL MODULE 10 TESTS PASSED ===\n");
    109e:	00001517          	auipc	a0,0x1
    10a2:	69250513          	addi	a0,a0,1682 # 2730 <malloc+0xe40>
    10a6:	792000ef          	jal	1838 <printf>
  exit(0);
    10aa:	4501                	li	a0,0
    10ac:	2ba000ef          	jal	1366 <exit>

00000000000010b0 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    10b0:	1141                	addi	sp,sp,-16
    10b2:	e406                	sd	ra,8(sp)
    10b4:	e022                	sd	s0,0(sp)
    10b6:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    10b8:	f67ff0ef          	jal	101e <main>
  exit(r);
    10bc:	2aa000ef          	jal	1366 <exit>

00000000000010c0 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
    10c0:	1141                	addi	sp,sp,-16
    10c2:	e406                	sd	ra,8(sp)
    10c4:	e022                	sd	s0,0(sp)
    10c6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
    10c8:	87aa                	mv	a5,a0
    10ca:	0585                	addi	a1,a1,1
    10cc:	0785                	addi	a5,a5,1
    10ce:	fff5c703          	lbu	a4,-1(a1)
    10d2:	fee78fa3          	sb	a4,-1(a5)
    10d6:	fb75                	bnez	a4,10ca <strcpy+0xa>
    ;
  return os;
}
    10d8:	60a2                	ld	ra,8(sp)
    10da:	6402                	ld	s0,0(sp)
    10dc:	0141                	addi	sp,sp,16
    10de:	8082                	ret

00000000000010e0 <strcmp>:

int
strcmp(const char *p, const char *q)
{
    10e0:	1141                	addi	sp,sp,-16
    10e2:	e406                	sd	ra,8(sp)
    10e4:	e022                	sd	s0,0(sp)
    10e6:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
    10e8:	00054783          	lbu	a5,0(a0)
    10ec:	cb91                	beqz	a5,1100 <strcmp+0x20>
    10ee:	0005c703          	lbu	a4,0(a1)
    10f2:	00f71763          	bne	a4,a5,1100 <strcmp+0x20>
    p++, q++;
    10f6:	0505                	addi	a0,a0,1
    10f8:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
    10fa:	00054783          	lbu	a5,0(a0)
    10fe:	fbe5                	bnez	a5,10ee <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
    1100:	0005c503          	lbu	a0,0(a1)
}
    1104:	40a7853b          	subw	a0,a5,a0
    1108:	60a2                	ld	ra,8(sp)
    110a:	6402                	ld	s0,0(sp)
    110c:	0141                	addi	sp,sp,16
    110e:	8082                	ret

0000000000001110 <strlen>:

uint
strlen(const char *s)
{
    1110:	1141                	addi	sp,sp,-16
    1112:	e406                	sd	ra,8(sp)
    1114:	e022                	sd	s0,0(sp)
    1116:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    1118:	00054783          	lbu	a5,0(a0)
    111c:	cf91                	beqz	a5,1138 <strlen+0x28>
    111e:	00150793          	addi	a5,a0,1
    1122:	86be                	mv	a3,a5
    1124:	0785                	addi	a5,a5,1
    1126:	fff7c703          	lbu	a4,-1(a5)
    112a:	ff65                	bnez	a4,1122 <strlen+0x12>
    112c:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    1130:	60a2                	ld	ra,8(sp)
    1132:	6402                	ld	s0,0(sp)
    1134:	0141                	addi	sp,sp,16
    1136:	8082                	ret
  for (n = 0; s[n]; n++)
    1138:	4501                	li	a0,0
    113a:	bfdd                	j	1130 <strlen+0x20>

000000000000113c <memset>:

void *
memset(void *dst, int c, uint n)
{
    113c:	1141                	addi	sp,sp,-16
    113e:	e406                	sd	ra,8(sp)
    1140:	e022                	sd	s0,0(sp)
    1142:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    1144:	ca19                	beqz	a2,115a <memset+0x1e>
    1146:	87aa                	mv	a5,a0
    1148:	1602                	slli	a2,a2,0x20
    114a:	9201                	srli	a2,a2,0x20
    114c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    1150:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    1154:	0785                	addi	a5,a5,1
    1156:	fee79de3          	bne	a5,a4,1150 <memset+0x14>
  }
  return dst;
}
    115a:	60a2                	ld	ra,8(sp)
    115c:	6402                	ld	s0,0(sp)
    115e:	0141                	addi	sp,sp,16
    1160:	8082                	ret

0000000000001162 <strchr>:

char *
strchr(const char *s, char c)
{
    1162:	1141                	addi	sp,sp,-16
    1164:	e406                	sd	ra,8(sp)
    1166:	e022                	sd	s0,0(sp)
    1168:	0800                	addi	s0,sp,16
  for (; *s; s++)
    116a:	00054783          	lbu	a5,0(a0)
    116e:	cf81                	beqz	a5,1186 <strchr+0x24>
    if (*s == c)
    1170:	00f58763          	beq	a1,a5,117e <strchr+0x1c>
  for (; *s; s++)
    1174:	0505                	addi	a0,a0,1
    1176:	00054783          	lbu	a5,0(a0)
    117a:	fbfd                	bnez	a5,1170 <strchr+0xe>
      return (char *)s;
  return 0;
    117c:	4501                	li	a0,0
}
    117e:	60a2                	ld	ra,8(sp)
    1180:	6402                	ld	s0,0(sp)
    1182:	0141                	addi	sp,sp,16
    1184:	8082                	ret
  return 0;
    1186:	4501                	li	a0,0
    1188:	bfdd                	j	117e <strchr+0x1c>

000000000000118a <gets>:

char *
gets(char *buf, int max)
{
    118a:	711d                	addi	sp,sp,-96
    118c:	ec86                	sd	ra,88(sp)
    118e:	e8a2                	sd	s0,80(sp)
    1190:	e4a6                	sd	s1,72(sp)
    1192:	e0ca                	sd	s2,64(sp)
    1194:	fc4e                	sd	s3,56(sp)
    1196:	f852                	sd	s4,48(sp)
    1198:	f456                	sd	s5,40(sp)
    119a:	f05a                	sd	s6,32(sp)
    119c:	ec5e                	sd	s7,24(sp)
    119e:	e862                	sd	s8,16(sp)
    11a0:	1080                	addi	s0,sp,96
    11a2:	8baa                	mv	s7,a0
    11a4:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
    11a6:	892a                	mv	s2,a0
    11a8:	4481                	li	s1,0
    cc = read(0, &c, 1);
    11aa:	faf40b13          	addi	s6,s0,-81
    11ae:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
    11b0:	8c26                	mv	s8,s1
    11b2:	0014899b          	addiw	s3,s1,1
    11b6:	84ce                	mv	s1,s3
    11b8:	0349d463          	bge	s3,s4,11e0 <gets+0x56>
    cc = read(0, &c, 1);
    11bc:	8656                	mv	a2,s5
    11be:	85da                	mv	a1,s6
    11c0:	4501                	li	a0,0
    11c2:	1bc000ef          	jal	137e <read>
    if (cc < 1)
    11c6:	00a05d63          	blez	a0,11e0 <gets+0x56>
      break;
    buf[i++] = c;
    11ca:	faf44783          	lbu	a5,-81(s0)
    11ce:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
    11d2:	0905                	addi	s2,s2,1
    11d4:	ff678713          	addi	a4,a5,-10
    11d8:	c319                	beqz	a4,11de <gets+0x54>
    11da:	17cd                	addi	a5,a5,-13
    11dc:	fbf1                	bnez	a5,11b0 <gets+0x26>
    buf[i++] = c;
    11de:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
    11e0:	9c5e                	add	s8,s8,s7
    11e2:	000c0023          	sb	zero,0(s8)
  return buf;
}
    11e6:	855e                	mv	a0,s7
    11e8:	60e6                	ld	ra,88(sp)
    11ea:	6446                	ld	s0,80(sp)
    11ec:	64a6                	ld	s1,72(sp)
    11ee:	6906                	ld	s2,64(sp)
    11f0:	79e2                	ld	s3,56(sp)
    11f2:	7a42                	ld	s4,48(sp)
    11f4:	7aa2                	ld	s5,40(sp)
    11f6:	7b02                	ld	s6,32(sp)
    11f8:	6be2                	ld	s7,24(sp)
    11fa:	6c42                	ld	s8,16(sp)
    11fc:	6125                	addi	sp,sp,96
    11fe:	8082                	ret

0000000000001200 <stat>:

int
stat(const char *n, struct stat *st)
{
    1200:	1101                	addi	sp,sp,-32
    1202:	ec06                	sd	ra,24(sp)
    1204:	e822                	sd	s0,16(sp)
    1206:	e04a                	sd	s2,0(sp)
    1208:	1000                	addi	s0,sp,32
    120a:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    120c:	4581                	li	a1,0
    120e:	198000ef          	jal	13a6 <open>
  if (fd < 0)
    1212:	02054263          	bltz	a0,1236 <stat+0x36>
    1216:	e426                	sd	s1,8(sp)
    1218:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    121a:	85ca                	mv	a1,s2
    121c:	1a2000ef          	jal	13be <fstat>
    1220:	892a                	mv	s2,a0
  close(fd);
    1222:	8526                	mv	a0,s1
    1224:	16a000ef          	jal	138e <close>
  return r;
    1228:	64a2                	ld	s1,8(sp)
}
    122a:	854a                	mv	a0,s2
    122c:	60e2                	ld	ra,24(sp)
    122e:	6442                	ld	s0,16(sp)
    1230:	6902                	ld	s2,0(sp)
    1232:	6105                	addi	sp,sp,32
    1234:	8082                	ret
    return -1;
    1236:	57fd                	li	a5,-1
    1238:	893e                	mv	s2,a5
    123a:	bfc5                	j	122a <stat+0x2a>

000000000000123c <atoi>:

int
atoi(const char *s)
{
    123c:	1141                	addi	sp,sp,-16
    123e:	e406                	sd	ra,8(sp)
    1240:	e022                	sd	s0,0(sp)
    1242:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
    1244:	00054683          	lbu	a3,0(a0)
    1248:	fd06879b          	addiw	a5,a3,-48
    124c:	0ff7f793          	zext.b	a5,a5
    1250:	4625                	li	a2,9
    1252:	02f66963          	bltu	a2,a5,1284 <atoi+0x48>
    1256:	872a                	mv	a4,a0
  n = 0;
    1258:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
    125a:	0705                	addi	a4,a4,1
    125c:	0025179b          	slliw	a5,a0,0x2
    1260:	9fa9                	addw	a5,a5,a0
    1262:	0017979b          	slliw	a5,a5,0x1
    1266:	9fb5                	addw	a5,a5,a3
    1268:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
    126c:	00074683          	lbu	a3,0(a4)
    1270:	fd06879b          	addiw	a5,a3,-48
    1274:	0ff7f793          	zext.b	a5,a5
    1278:	fef671e3          	bgeu	a2,a5,125a <atoi+0x1e>
  return n;
}
    127c:	60a2                	ld	ra,8(sp)
    127e:	6402                	ld	s0,0(sp)
    1280:	0141                	addi	sp,sp,16
    1282:	8082                	ret
  n = 0;
    1284:	4501                	li	a0,0
    1286:	bfdd                	j	127c <atoi+0x40>

0000000000001288 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
    1288:	1141                	addi	sp,sp,-16
    128a:	e406                	sd	ra,8(sp)
    128c:	e022                	sd	s0,0(sp)
    128e:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    1290:	02b57563          	bgeu	a0,a1,12ba <memmove+0x32>
    while (n-- > 0)
    1294:	00c05f63          	blez	a2,12b2 <memmove+0x2a>
    1298:	1602                	slli	a2,a2,0x20
    129a:	9201                	srli	a2,a2,0x20
    129c:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    12a0:	872a                	mv	a4,a0
      *dst++ = *src++;
    12a2:	0585                	addi	a1,a1,1
    12a4:	0705                	addi	a4,a4,1
    12a6:	fff5c683          	lbu	a3,-1(a1)
    12aa:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    12ae:	fee79ae3          	bne	a5,a4,12a2 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    12b2:	60a2                	ld	ra,8(sp)
    12b4:	6402                	ld	s0,0(sp)
    12b6:	0141                	addi	sp,sp,16
    12b8:	8082                	ret
    while (n-- > 0)
    12ba:	fec05ce3          	blez	a2,12b2 <memmove+0x2a>
    dst += n;
    12be:	00c50733          	add	a4,a0,a2
    src += n;
    12c2:	95b2                	add	a1,a1,a2
    12c4:	fff6079b          	addiw	a5,a2,-1
    12c8:	1782                	slli	a5,a5,0x20
    12ca:	9381                	srli	a5,a5,0x20
    12cc:	fff7c793          	not	a5,a5
    12d0:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    12d2:	15fd                	addi	a1,a1,-1
    12d4:	177d                	addi	a4,a4,-1
    12d6:	0005c683          	lbu	a3,0(a1)
    12da:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
    12de:	fef71ae3          	bne	a4,a5,12d2 <memmove+0x4a>
    12e2:	bfc1                	j	12b2 <memmove+0x2a>

00000000000012e4 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    12e4:	1141                	addi	sp,sp,-16
    12e6:	e406                	sd	ra,8(sp)
    12e8:	e022                	sd	s0,0(sp)
    12ea:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    12ec:	c61d                	beqz	a2,131a <memcmp+0x36>
    12ee:	1602                	slli	a2,a2,0x20
    12f0:	9201                	srli	a2,a2,0x20
    12f2:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
    12f6:	00054783          	lbu	a5,0(a0)
    12fa:	0005c703          	lbu	a4,0(a1)
    12fe:	00e79863          	bne	a5,a4,130e <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
    1302:	0505                	addi	a0,a0,1
    p2++;
    1304:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    1306:	fed518e3          	bne	a0,a3,12f6 <memcmp+0x12>
  }
  return 0;
    130a:	4501                	li	a0,0
    130c:	a019                	j	1312 <memcmp+0x2e>
      return *p1 - *p2;
    130e:	40e7853b          	subw	a0,a5,a4
}
    1312:	60a2                	ld	ra,8(sp)
    1314:	6402                	ld	s0,0(sp)
    1316:	0141                	addi	sp,sp,16
    1318:	8082                	ret
  return 0;
    131a:	4501                	li	a0,0
    131c:	bfdd                	j	1312 <memcmp+0x2e>

000000000000131e <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    131e:	1141                	addi	sp,sp,-16
    1320:	e406                	sd	ra,8(sp)
    1322:	e022                	sd	s0,0(sp)
    1324:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    1326:	f63ff0ef          	jal	1288 <memmove>
}
    132a:	60a2                	ld	ra,8(sp)
    132c:	6402                	ld	s0,0(sp)
    132e:	0141                	addi	sp,sp,16
    1330:	8082                	ret

0000000000001332 <sbrk>:

char *
sbrk(int n)
{
    1332:	1141                	addi	sp,sp,-16
    1334:	e406                	sd	ra,8(sp)
    1336:	e022                	sd	s0,0(sp)
    1338:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    133a:	4585                	li	a1,1
    133c:	0b2000ef          	jal	13ee <sys_sbrk>
}
    1340:	60a2                	ld	ra,8(sp)
    1342:	6402                	ld	s0,0(sp)
    1344:	0141                	addi	sp,sp,16
    1346:	8082                	ret

0000000000001348 <sbrklazy>:

char *
sbrklazy(int n)
{
    1348:	1141                	addi	sp,sp,-16
    134a:	e406                	sd	ra,8(sp)
    134c:	e022                	sd	s0,0(sp)
    134e:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    1350:	4589                	li	a1,2
    1352:	09c000ef          	jal	13ee <sys_sbrk>
}
    1356:	60a2                	ld	ra,8(sp)
    1358:	6402                	ld	s0,0(sp)
    135a:	0141                	addi	sp,sp,16
    135c:	8082                	ret

000000000000135e <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    135e:	4885                	li	a7,1
 ecall
    1360:	00000073          	ecall
 ret
    1364:	8082                	ret

0000000000001366 <exit>:
.global exit
exit:
 li a7, SYS_exit
    1366:	4889                	li	a7,2
 ecall
    1368:	00000073          	ecall
 ret
    136c:	8082                	ret

000000000000136e <wait>:
.global wait
wait:
 li a7, SYS_wait
    136e:	488d                	li	a7,3
 ecall
    1370:	00000073          	ecall
 ret
    1374:	8082                	ret

0000000000001376 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    1376:	4891                	li	a7,4
 ecall
    1378:	00000073          	ecall
 ret
    137c:	8082                	ret

000000000000137e <read>:
.global read
read:
 li a7, SYS_read
    137e:	4895                	li	a7,5
 ecall
    1380:	00000073          	ecall
 ret
    1384:	8082                	ret

0000000000001386 <write>:
.global write
write:
 li a7, SYS_write
    1386:	48c1                	li	a7,16
 ecall
    1388:	00000073          	ecall
 ret
    138c:	8082                	ret

000000000000138e <close>:
.global close
close:
 li a7, SYS_close
    138e:	48d5                	li	a7,21
 ecall
    1390:	00000073          	ecall
 ret
    1394:	8082                	ret

0000000000001396 <kill>:
.global kill
kill:
 li a7, SYS_kill
    1396:	4899                	li	a7,6
 ecall
    1398:	00000073          	ecall
 ret
    139c:	8082                	ret

000000000000139e <exec>:
.global exec
exec:
 li a7, SYS_exec
    139e:	489d                	li	a7,7
 ecall
    13a0:	00000073          	ecall
 ret
    13a4:	8082                	ret

00000000000013a6 <open>:
.global open
open:
 li a7, SYS_open
    13a6:	48bd                	li	a7,15
 ecall
    13a8:	00000073          	ecall
 ret
    13ac:	8082                	ret

00000000000013ae <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    13ae:	48c5                	li	a7,17
 ecall
    13b0:	00000073          	ecall
 ret
    13b4:	8082                	ret

00000000000013b6 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    13b6:	48c9                	li	a7,18
 ecall
    13b8:	00000073          	ecall
 ret
    13bc:	8082                	ret

00000000000013be <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    13be:	48a1                	li	a7,8
 ecall
    13c0:	00000073          	ecall
 ret
    13c4:	8082                	ret

00000000000013c6 <link>:
.global link
link:
 li a7, SYS_link
    13c6:	48cd                	li	a7,19
 ecall
    13c8:	00000073          	ecall
 ret
    13cc:	8082                	ret

00000000000013ce <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    13ce:	48d1                	li	a7,20
 ecall
    13d0:	00000073          	ecall
 ret
    13d4:	8082                	ret

00000000000013d6 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    13d6:	48a5                	li	a7,9
 ecall
    13d8:	00000073          	ecall
 ret
    13dc:	8082                	ret

00000000000013de <dup>:
.global dup
dup:
 li a7, SYS_dup
    13de:	48a9                	li	a7,10
 ecall
    13e0:	00000073          	ecall
 ret
    13e4:	8082                	ret

00000000000013e6 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    13e6:	48ad                	li	a7,11
 ecall
    13e8:	00000073          	ecall
 ret
    13ec:	8082                	ret

00000000000013ee <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    13ee:	48b1                	li	a7,12
 ecall
    13f0:	00000073          	ecall
 ret
    13f4:	8082                	ret

00000000000013f6 <pause>:
.global pause
pause:
 li a7, SYS_pause
    13f6:	48b5                	li	a7,13
 ecall
    13f8:	00000073          	ecall
 ret
    13fc:	8082                	ret

00000000000013fe <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    13fe:	48b9                	li	a7,14
 ecall
    1400:	00000073          	ecall
 ret
    1404:	8082                	ret

0000000000001406 <sync>:
.global sync
sync:
 li a7, SYS_sync
    1406:	48d9                	li	a7,22
 ecall
    1408:	00000073          	ecall
 ret
    140c:	8082                	ret

000000000000140e <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
    140e:	48dd                	li	a7,23
 ecall
    1410:	00000073          	ecall
 ret
    1414:	8082                	ret

0000000000001416 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
    1416:	48e1                	li	a7,24
 ecall
    1418:	00000073          	ecall
 ret
    141c:	8082                	ret

000000000000141e <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
    141e:	48e5                	li	a7,25
 ecall
    1420:	00000073          	ecall
 ret
    1424:	8082                	ret

0000000000001426 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
    1426:	48e9                	li	a7,26
 ecall
    1428:	00000073          	ecall
 ret
    142c:	8082                	ret

000000000000142e <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
    142e:	48ed                	li	a7,27
 ecall
    1430:	00000073          	ecall
 ret
    1434:	8082                	ret

0000000000001436 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
    1436:	48f1                	li	a7,28
 ecall
    1438:	00000073          	ecall
 ret
    143c:	8082                	ret

000000000000143e <klog>:
.global klog
klog:
 li a7, SYS_klog
    143e:	48f5                	li	a7,29
 ecall
    1440:	00000073          	ecall
 ret
    1444:	8082                	ret

0000000000001446 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
    1446:	48f9                	li	a7,30
 ecall
    1448:	00000073          	ecall
 ret
    144c:	8082                	ret

000000000000144e <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
    144e:	48fd                	li	a7,31
 ecall
    1450:	00000073          	ecall
 ret
    1454:	8082                	ret

0000000000001456 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
    1456:	02000893          	li	a7,32
 ecall
    145a:	00000073          	ecall
 ret
    145e:	8082                	ret

0000000000001460 <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
    1460:	02100893          	li	a7,33
 ecall
    1464:	00000073          	ecall
 ret
    1468:	8082                	ret

000000000000146a <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
    146a:	02200893          	li	a7,34
 ecall
    146e:	00000073          	ecall
 ret
    1472:	8082                	ret

0000000000001474 <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
    1474:	02300893          	li	a7,35
 ecall
    1478:	00000073          	ecall
 ret
    147c:	8082                	ret

000000000000147e <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
    147e:	02400893          	li	a7,36
 ecall
    1482:	00000073          	ecall
 ret
    1486:	8082                	ret

0000000000001488 <tlbstat>:
.global tlbstat
tlbstat:
 li a7, SYS_tlbstat
    1488:	02500893          	li	a7,37
 ecall
    148c:	00000073          	ecall
 ret
    1490:	8082                	ret

0000000000001492 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    1492:	1101                	addi	sp,sp,-32
    1494:	ec06                	sd	ra,24(sp)
    1496:	e822                	sd	s0,16(sp)
    1498:	1000                	addi	s0,sp,32
    149a:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    149e:	4605                	li	a2,1
    14a0:	fef40593          	addi	a1,s0,-17
    14a4:	ee3ff0ef          	jal	1386 <write>
}
    14a8:	60e2                	ld	ra,24(sp)
    14aa:	6442                	ld	s0,16(sp)
    14ac:	6105                	addi	sp,sp,32
    14ae:	8082                	ret

00000000000014b0 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    14b0:	715d                	addi	sp,sp,-80
    14b2:	e486                	sd	ra,72(sp)
    14b4:	e0a2                	sd	s0,64(sp)
    14b6:	f84a                	sd	s2,48(sp)
    14b8:	f44e                	sd	s3,40(sp)
    14ba:	0880                	addi	s0,sp,80
    14bc:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    14be:	c6d1                	beqz	a3,154a <printint+0x9a>
    14c0:	0805d563          	bgez	a1,154a <printint+0x9a>
    neg = 1;
    x = -xx;
    14c4:	40b005b3          	neg	a1,a1
    neg = 1;
    14c8:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    14ca:	fb840993          	addi	s3,s0,-72
  neg = 0;
    14ce:	86ce                	mv	a3,s3
  i = 0;
    14d0:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    14d2:	00001817          	auipc	a6,0x1
    14d6:	28e80813          	addi	a6,a6,654 # 2760 <digits>
    14da:	88ba                	mv	a7,a4
    14dc:	0017051b          	addiw	a0,a4,1
    14e0:	872a                	mv	a4,a0
    14e2:	02c5f7b3          	remu	a5,a1,a2
    14e6:	97c2                	add	a5,a5,a6
    14e8:	0007c783          	lbu	a5,0(a5)
    14ec:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    14f0:	87ae                	mv	a5,a1
    14f2:	02c5d5b3          	divu	a1,a1,a2
    14f6:	0685                	addi	a3,a3,1
    14f8:	fec7f1e3          	bgeu	a5,a2,14da <printint+0x2a>
  if (neg)
    14fc:	00030c63          	beqz	t1,1514 <printint+0x64>
    buf[i++] = '-';
    1500:	fd050793          	addi	a5,a0,-48
    1504:	00878533          	add	a0,a5,s0
    1508:	02d00793          	li	a5,45
    150c:	fef50423          	sb	a5,-24(a0)
    1510:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    1514:	02e05563          	blez	a4,153e <printint+0x8e>
    1518:	fc26                	sd	s1,56(sp)
    151a:	377d                	addiw	a4,a4,-1
    151c:	00e984b3          	add	s1,s3,a4
    1520:	19fd                	addi	s3,s3,-1
    1522:	99ba                	add	s3,s3,a4
    1524:	1702                	slli	a4,a4,0x20
    1526:	9301                	srli	a4,a4,0x20
    1528:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    152c:	0004c583          	lbu	a1,0(s1)
    1530:	854a                	mv	a0,s2
    1532:	f61ff0ef          	jal	1492 <putc>
  while (--i >= 0)
    1536:	14fd                	addi	s1,s1,-1
    1538:	ff349ae3          	bne	s1,s3,152c <printint+0x7c>
    153c:	74e2                	ld	s1,56(sp)
}
    153e:	60a6                	ld	ra,72(sp)
    1540:	6406                	ld	s0,64(sp)
    1542:	7942                	ld	s2,48(sp)
    1544:	79a2                	ld	s3,40(sp)
    1546:	6161                	addi	sp,sp,80
    1548:	8082                	ret
  neg = 0;
    154a:	4301                	li	t1,0
    154c:	bfbd                	j	14ca <printint+0x1a>

000000000000154e <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    154e:	711d                	addi	sp,sp,-96
    1550:	ec86                	sd	ra,88(sp)
    1552:	e8a2                	sd	s0,80(sp)
    1554:	e4a6                	sd	s1,72(sp)
    1556:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    1558:	0005c483          	lbu	s1,0(a1)
    155c:	22048363          	beqz	s1,1782 <vprintf+0x234>
    1560:	e0ca                	sd	s2,64(sp)
    1562:	fc4e                	sd	s3,56(sp)
    1564:	f852                	sd	s4,48(sp)
    1566:	f456                	sd	s5,40(sp)
    1568:	f05a                	sd	s6,32(sp)
    156a:	ec5e                	sd	s7,24(sp)
    156c:	e862                	sd	s8,16(sp)
    156e:	8b2a                	mv	s6,a0
    1570:	8a2e                	mv	s4,a1
    1572:	8bb2                	mv	s7,a2
  state = 0;
    1574:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1576:	4901                	li	s2,0
    1578:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    157a:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    157e:	06400c13          	li	s8,100
    1582:	a00d                	j	15a4 <vprintf+0x56>
        putc(fd, c0);
    1584:	85a6                	mv	a1,s1
    1586:	855a                	mv	a0,s6
    1588:	f0bff0ef          	jal	1492 <putc>
    158c:	a019                	j	1592 <vprintf+0x44>
    } else if (state == '%') {
    158e:	03598363          	beq	s3,s5,15b4 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1592:	0019079b          	addiw	a5,s2,1
    1596:	893e                	mv	s2,a5
    1598:	873e                	mv	a4,a5
    159a:	97d2                	add	a5,a5,s4
    159c:	0007c483          	lbu	s1,0(a5)
    15a0:	1c048a63          	beqz	s1,1774 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    15a4:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    15a8:	fe0993e3          	bnez	s3,158e <vprintf+0x40>
      if (c0 == '%') {
    15ac:	fd579ce3          	bne	a5,s5,1584 <vprintf+0x36>
        state = '%';
    15b0:	89be                	mv	s3,a5
    15b2:	b7c5                	j	1592 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    15b4:	00ea06b3          	add	a3,s4,a4
    15b8:	0016c603          	lbu	a2,1(a3)
      if (c1)
    15bc:	1c060863          	beqz	a2,178c <vprintf+0x23e>
      if (c0 == 'd') {
    15c0:	03878763          	beq	a5,s8,15ee <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    15c4:	f9478693          	addi	a3,a5,-108
    15c8:	0016b693          	seqz	a3,a3
    15cc:	f9c60593          	addi	a1,a2,-100
    15d0:	e99d                	bnez	a1,1606 <vprintf+0xb8>
    15d2:	ca95                	beqz	a3,1606 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    15d4:	008b8493          	addi	s1,s7,8
    15d8:	4685                	li	a3,1
    15da:	4629                	li	a2,10
    15dc:	000bb583          	ld	a1,0(s7)
    15e0:	855a                	mv	a0,s6
    15e2:	ecfff0ef          	jal	14b0 <printint>
        i += 1;
    15e6:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    15e8:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    15ea:	4981                	li	s3,0
    15ec:	b75d                	j	1592 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    15ee:	008b8493          	addi	s1,s7,8
    15f2:	4685                	li	a3,1
    15f4:	4629                	li	a2,10
    15f6:	000ba583          	lw	a1,0(s7)
    15fa:	855a                	mv	a0,s6
    15fc:	eb5ff0ef          	jal	14b0 <printint>
    1600:	8ba6                	mv	s7,s1
      state = 0;
    1602:	4981                	li	s3,0
    1604:	b779                	j	1592 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1606:	9752                	add	a4,a4,s4
    1608:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    160c:	f9460713          	addi	a4,a2,-108
    1610:	00173713          	seqz	a4,a4
    1614:	8f75                	and	a4,a4,a3
    1616:	f9c58513          	addi	a0,a1,-100
    161a:	18051363          	bnez	a0,17a0 <vprintf+0x252>
    161e:	18070163          	beqz	a4,17a0 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1622:	008b8493          	addi	s1,s7,8
    1626:	4685                	li	a3,1
    1628:	4629                	li	a2,10
    162a:	000bb583          	ld	a1,0(s7)
    162e:	855a                	mv	a0,s6
    1630:	e81ff0ef          	jal	14b0 <printint>
        i += 2;
    1634:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1636:	8ba6                	mv	s7,s1
      state = 0;
    1638:	4981                	li	s3,0
        i += 2;
    163a:	bfa1                	j	1592 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    163c:	008b8493          	addi	s1,s7,8
    1640:	4681                	li	a3,0
    1642:	4629                	li	a2,10
    1644:	000be583          	lwu	a1,0(s7)
    1648:	855a                	mv	a0,s6
    164a:	e67ff0ef          	jal	14b0 <printint>
    164e:	8ba6                	mv	s7,s1
      state = 0;
    1650:	4981                	li	s3,0
    1652:	b781                	j	1592 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1654:	008b8493          	addi	s1,s7,8
    1658:	4681                	li	a3,0
    165a:	4629                	li	a2,10
    165c:	000bb583          	ld	a1,0(s7)
    1660:	855a                	mv	a0,s6
    1662:	e4fff0ef          	jal	14b0 <printint>
        i += 1;
    1666:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1668:	8ba6                	mv	s7,s1
      state = 0;
    166a:	4981                	li	s3,0
    166c:	b71d                	j	1592 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    166e:	008b8493          	addi	s1,s7,8
    1672:	4681                	li	a3,0
    1674:	4629                	li	a2,10
    1676:	000bb583          	ld	a1,0(s7)
    167a:	855a                	mv	a0,s6
    167c:	e35ff0ef          	jal	14b0 <printint>
        i += 2;
    1680:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1682:	8ba6                	mv	s7,s1
      state = 0;
    1684:	4981                	li	s3,0
        i += 2;
    1686:	b731                	j	1592 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1688:	008b8493          	addi	s1,s7,8
    168c:	4681                	li	a3,0
    168e:	4641                	li	a2,16
    1690:	000be583          	lwu	a1,0(s7)
    1694:	855a                	mv	a0,s6
    1696:	e1bff0ef          	jal	14b0 <printint>
    169a:	8ba6                	mv	s7,s1
      state = 0;
    169c:	4981                	li	s3,0
    169e:	bdd5                	j	1592 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    16a0:	008b8493          	addi	s1,s7,8
    16a4:	4681                	li	a3,0
    16a6:	4641                	li	a2,16
    16a8:	000bb583          	ld	a1,0(s7)
    16ac:	855a                	mv	a0,s6
    16ae:	e03ff0ef          	jal	14b0 <printint>
        i += 1;
    16b2:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    16b4:	8ba6                	mv	s7,s1
      state = 0;
    16b6:	4981                	li	s3,0
    16b8:	bde9                	j	1592 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    16ba:	008b8493          	addi	s1,s7,8
    16be:	4681                	li	a3,0
    16c0:	4641                	li	a2,16
    16c2:	000bb583          	ld	a1,0(s7)
    16c6:	855a                	mv	a0,s6
    16c8:	de9ff0ef          	jal	14b0 <printint>
        i += 2;
    16cc:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    16ce:	8ba6                	mv	s7,s1
      state = 0;
    16d0:	4981                	li	s3,0
        i += 2;
    16d2:	b5c1                	j	1592 <vprintf+0x44>
    16d4:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    16d6:	008b8793          	addi	a5,s7,8
    16da:	8cbe                	mv	s9,a5
    16dc:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    16e0:	03000593          	li	a1,48
    16e4:	855a                	mv	a0,s6
    16e6:	dadff0ef          	jal	1492 <putc>
  putc(fd, 'x');
    16ea:	07800593          	li	a1,120
    16ee:	855a                	mv	a0,s6
    16f0:	da3ff0ef          	jal	1492 <putc>
    16f4:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    16f6:	00001b97          	auipc	s7,0x1
    16fa:	06ab8b93          	addi	s7,s7,106 # 2760 <digits>
    16fe:	03c9d793          	srli	a5,s3,0x3c
    1702:	97de                	add	a5,a5,s7
    1704:	0007c583          	lbu	a1,0(a5)
    1708:	855a                	mv	a0,s6
    170a:	d89ff0ef          	jal	1492 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    170e:	0992                	slli	s3,s3,0x4
    1710:	34fd                	addiw	s1,s1,-1
    1712:	f4f5                	bnez	s1,16fe <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    1714:	8be6                	mv	s7,s9
      state = 0;
    1716:	4981                	li	s3,0
    1718:	6ca2                	ld	s9,8(sp)
    171a:	bda5                	j	1592 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    171c:	008b8493          	addi	s1,s7,8
    1720:	000bc583          	lbu	a1,0(s7)
    1724:	855a                	mv	a0,s6
    1726:	d6dff0ef          	jal	1492 <putc>
    172a:	8ba6                	mv	s7,s1
      state = 0;
    172c:	4981                	li	s3,0
    172e:	b595                	j	1592 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1730:	008b8993          	addi	s3,s7,8
    1734:	000bb483          	ld	s1,0(s7)
    1738:	cc91                	beqz	s1,1754 <vprintf+0x206>
        for (; *s; s++)
    173a:	0004c583          	lbu	a1,0(s1)
    173e:	c985                	beqz	a1,176e <vprintf+0x220>
          putc(fd, *s);
    1740:	855a                	mv	a0,s6
    1742:	d51ff0ef          	jal	1492 <putc>
        for (; *s; s++)
    1746:	0485                	addi	s1,s1,1
    1748:	0004c583          	lbu	a1,0(s1)
    174c:	f9f5                	bnez	a1,1740 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    174e:	8bce                	mv	s7,s3
      state = 0;
    1750:	4981                	li	s3,0
    1752:	b581                	j	1592 <vprintf+0x44>
          s = "(null)";
    1754:	00001497          	auipc	s1,0x1
    1758:	00448493          	addi	s1,s1,4 # 2758 <malloc+0xe68>
        for (; *s; s++)
    175c:	02800593          	li	a1,40
    1760:	b7c5                	j	1740 <vprintf+0x1f2>
        putc(fd, '%');
    1762:	85be                	mv	a1,a5
    1764:	855a                	mv	a0,s6
    1766:	d2dff0ef          	jal	1492 <putc>
      state = 0;
    176a:	4981                	li	s3,0
    176c:	b51d                	j	1592 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    176e:	8bce                	mv	s7,s3
      state = 0;
    1770:	4981                	li	s3,0
    1772:	b505                	j	1592 <vprintf+0x44>
    1774:	6906                	ld	s2,64(sp)
    1776:	79e2                	ld	s3,56(sp)
    1778:	7a42                	ld	s4,48(sp)
    177a:	7aa2                	ld	s5,40(sp)
    177c:	7b02                	ld	s6,32(sp)
    177e:	6be2                	ld	s7,24(sp)
    1780:	6c42                	ld	s8,16(sp)
    }
  }
}
    1782:	60e6                	ld	ra,88(sp)
    1784:	6446                	ld	s0,80(sp)
    1786:	64a6                	ld	s1,72(sp)
    1788:	6125                	addi	sp,sp,96
    178a:	8082                	ret
      if (c0 == 'd') {
    178c:	06400713          	li	a4,100
    1790:	e4e78fe3          	beq	a5,a4,15ee <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    1794:	f9478693          	addi	a3,a5,-108
    1798:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    179c:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    179e:	4701                	li	a4,0
      } else if (c0 == 'u') {
    17a0:	07500513          	li	a0,117
    17a4:	e8a78ce3          	beq	a5,a0,163c <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    17a8:	f8b60513          	addi	a0,a2,-117
    17ac:	e119                	bnez	a0,17b2 <vprintf+0x264>
    17ae:	ea0693e3          	bnez	a3,1654 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    17b2:	f8b58513          	addi	a0,a1,-117
    17b6:	e119                	bnez	a0,17bc <vprintf+0x26e>
    17b8:	ea071be3          	bnez	a4,166e <vprintf+0x120>
      } else if (c0 == 'x') {
    17bc:	07800513          	li	a0,120
    17c0:	eca784e3          	beq	a5,a0,1688 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    17c4:	f8860613          	addi	a2,a2,-120
    17c8:	e219                	bnez	a2,17ce <vprintf+0x280>
    17ca:	ec069be3          	bnez	a3,16a0 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    17ce:	f8858593          	addi	a1,a1,-120
    17d2:	e199                	bnez	a1,17d8 <vprintf+0x28a>
    17d4:	ee0713e3          	bnez	a4,16ba <vprintf+0x16c>
      } else if (c0 == 'p') {
    17d8:	07000713          	li	a4,112
    17dc:	eee78ce3          	beq	a5,a4,16d4 <vprintf+0x186>
      } else if (c0 == 'c') {
    17e0:	06300713          	li	a4,99
    17e4:	f2e78ce3          	beq	a5,a4,171c <vprintf+0x1ce>
      } else if (c0 == 's') {
    17e8:	07300713          	li	a4,115
    17ec:	f4e782e3          	beq	a5,a4,1730 <vprintf+0x1e2>
      } else if (c0 == '%') {
    17f0:	02500713          	li	a4,37
    17f4:	f6e787e3          	beq	a5,a4,1762 <vprintf+0x214>
        putc(fd, '%');
    17f8:	02500593          	li	a1,37
    17fc:	855a                	mv	a0,s6
    17fe:	c95ff0ef          	jal	1492 <putc>
        putc(fd, c0);
    1802:	85a6                	mv	a1,s1
    1804:	855a                	mv	a0,s6
    1806:	c8dff0ef          	jal	1492 <putc>
      state = 0;
    180a:	4981                	li	s3,0
    180c:	b359                	j	1592 <vprintf+0x44>

000000000000180e <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    180e:	715d                	addi	sp,sp,-80
    1810:	ec06                	sd	ra,24(sp)
    1812:	e822                	sd	s0,16(sp)
    1814:	1000                	addi	s0,sp,32
    1816:	e010                	sd	a2,0(s0)
    1818:	e414                	sd	a3,8(s0)
    181a:	e818                	sd	a4,16(s0)
    181c:	ec1c                	sd	a5,24(s0)
    181e:	03043023          	sd	a6,32(s0)
    1822:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    1826:	8622                	mv	a2,s0
    1828:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    182c:	d23ff0ef          	jal	154e <vprintf>
}
    1830:	60e2                	ld	ra,24(sp)
    1832:	6442                	ld	s0,16(sp)
    1834:	6161                	addi	sp,sp,80
    1836:	8082                	ret

0000000000001838 <printf>:

void
printf(const char *fmt, ...)
{
    1838:	711d                	addi	sp,sp,-96
    183a:	ec06                	sd	ra,24(sp)
    183c:	e822                	sd	s0,16(sp)
    183e:	1000                	addi	s0,sp,32
    1840:	e40c                	sd	a1,8(s0)
    1842:	e810                	sd	a2,16(s0)
    1844:	ec14                	sd	a3,24(s0)
    1846:	f018                	sd	a4,32(s0)
    1848:	f41c                	sd	a5,40(s0)
    184a:	03043823          	sd	a6,48(s0)
    184e:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    1852:	00840613          	addi	a2,s0,8
    1856:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    185a:	85aa                	mv	a1,a0
    185c:	4505                	li	a0,1
    185e:	cf1ff0ef          	jal	154e <vprintf>
}
    1862:	60e2                	ld	ra,24(sp)
    1864:	6442                	ld	s0,16(sp)
    1866:	6125                	addi	sp,sp,96
    1868:	8082                	ret

000000000000186a <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    186a:	1141                	addi	sp,sp,-16
    186c:	e406                	sd	ra,8(sp)
    186e:	e022                	sd	s0,0(sp)
    1870:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    1872:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1876:	00001797          	auipc	a5,0x1
    187a:	78a7b783          	ld	a5,1930(a5) # 3000 <freep>
    187e:	a039                	j	188c <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1880:	6398                	ld	a4,0(a5)
    1882:	00e7e463          	bltu	a5,a4,188a <free+0x20>
    1886:	00e6ea63          	bltu	a3,a4,189a <free+0x30>
{
    188a:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    188c:	fed7fae3          	bgeu	a5,a3,1880 <free+0x16>
    1890:	6398                	ld	a4,0(a5)
    1892:	00e6e463          	bltu	a3,a4,189a <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1896:	fee7eae3          	bltu	a5,a4,188a <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    189a:	ff852583          	lw	a1,-8(a0)
    189e:	6390                	ld	a2,0(a5)
    18a0:	02059813          	slli	a6,a1,0x20
    18a4:	01c85713          	srli	a4,a6,0x1c
    18a8:	9736                	add	a4,a4,a3
    18aa:	02e60563          	beq	a2,a4,18d4 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    18ae:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    18b2:	4790                	lw	a2,8(a5)
    18b4:	02061593          	slli	a1,a2,0x20
    18b8:	01c5d713          	srli	a4,a1,0x1c
    18bc:	973e                	add	a4,a4,a5
    18be:	02e68263          	beq	a3,a4,18e2 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    18c2:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    18c4:	00001717          	auipc	a4,0x1
    18c8:	72f73e23          	sd	a5,1852(a4) # 3000 <freep>
}
    18cc:	60a2                	ld	ra,8(sp)
    18ce:	6402                	ld	s0,0(sp)
    18d0:	0141                	addi	sp,sp,16
    18d2:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    18d4:	4618                	lw	a4,8(a2)
    18d6:	9f2d                	addw	a4,a4,a1
    18d8:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    18dc:	6398                	ld	a4,0(a5)
    18de:	6310                	ld	a2,0(a4)
    18e0:	b7f9                	j	18ae <free+0x44>
    p->s.size += bp->s.size;
    18e2:	ff852703          	lw	a4,-8(a0)
    18e6:	9f31                	addw	a4,a4,a2
    18e8:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    18ea:	ff053683          	ld	a3,-16(a0)
    18ee:	bfd1                	j	18c2 <free+0x58>

00000000000018f0 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    18f0:	7139                	addi	sp,sp,-64
    18f2:	fc06                	sd	ra,56(sp)
    18f4:	f822                	sd	s0,48(sp)
    18f6:	f04a                	sd	s2,32(sp)
    18f8:	ec4e                	sd	s3,24(sp)
    18fa:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    18fc:	02051993          	slli	s3,a0,0x20
    1900:	0209d993          	srli	s3,s3,0x20
    1904:	09bd                	addi	s3,s3,15
    1906:	0049d993          	srli	s3,s3,0x4
    190a:	2985                	addiw	s3,s3,1
    190c:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    190e:	00001517          	auipc	a0,0x1
    1912:	6f253503          	ld	a0,1778(a0) # 3000 <freep>
    1916:	c905                	beqz	a0,1946 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1918:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    191a:	4798                	lw	a4,8(a5)
    191c:	09377663          	bgeu	a4,s3,19a8 <malloc+0xb8>
    1920:	f426                	sd	s1,40(sp)
    1922:	e852                	sd	s4,16(sp)
    1924:	e456                	sd	s5,8(sp)
    1926:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    1928:	8a4e                	mv	s4,s3
    192a:	6705                	lui	a4,0x1
    192c:	00e9f363          	bgeu	s3,a4,1932 <malloc+0x42>
    1930:	6a05                	lui	s4,0x1
    1932:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    1936:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    193a:	00001497          	auipc	s1,0x1
    193e:	6c648493          	addi	s1,s1,1734 # 3000 <freep>
  if (p == SBRK_ERROR)
    1942:	5afd                	li	s5,-1
    1944:	a83d                	j	1982 <malloc+0x92>
    1946:	f426                	sd	s1,40(sp)
    1948:	e852                	sd	s4,16(sp)
    194a:	e456                	sd	s5,8(sp)
    194c:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    194e:	00001797          	auipc	a5,0x1
    1952:	6c278793          	addi	a5,a5,1730 # 3010 <base>
    1956:	00001717          	auipc	a4,0x1
    195a:	6af73523          	sd	a5,1706(a4) # 3000 <freep>
    195e:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1960:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    1964:	b7d1                	j	1928 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    1966:	6398                	ld	a4,0(a5)
    1968:	e118                	sd	a4,0(a0)
    196a:	a899                	j	19c0 <malloc+0xd0>
  hp->s.size = nu;
    196c:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    1970:	0541                	addi	a0,a0,16
    1972:	ef9ff0ef          	jal	186a <free>
  return freep;
    1976:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    1978:	c125                	beqz	a0,19d8 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    197a:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    197c:	4798                	lw	a4,8(a5)
    197e:	03277163          	bgeu	a4,s2,19a0 <malloc+0xb0>
    if (p == freep)
    1982:	6098                	ld	a4,0(s1)
    1984:	853e                	mv	a0,a5
    1986:	fef71ae3          	bne	a4,a5,197a <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    198a:	8552                	mv	a0,s4
    198c:	9a7ff0ef          	jal	1332 <sbrk>
  if (p == SBRK_ERROR)
    1990:	fd551ee3          	bne	a0,s5,196c <malloc+0x7c>
        return 0;
    1994:	4501                	li	a0,0
    1996:	74a2                	ld	s1,40(sp)
    1998:	6a42                	ld	s4,16(sp)
    199a:	6aa2                	ld	s5,8(sp)
    199c:	6b02                	ld	s6,0(sp)
    199e:	a03d                	j	19cc <malloc+0xdc>
    19a0:	74a2                	ld	s1,40(sp)
    19a2:	6a42                	ld	s4,16(sp)
    19a4:	6aa2                	ld	s5,8(sp)
    19a6:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    19a8:	fae90fe3          	beq	s2,a4,1966 <malloc+0x76>
        p->s.size -= nunits;
    19ac:	4137073b          	subw	a4,a4,s3
    19b0:	c798                	sw	a4,8(a5)
        p += p->s.size;
    19b2:	02071693          	slli	a3,a4,0x20
    19b6:	01c6d713          	srli	a4,a3,0x1c
    19ba:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    19bc:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    19c0:	00001717          	auipc	a4,0x1
    19c4:	64a73023          	sd	a0,1600(a4) # 3000 <freep>
      return (void *)(p + 1);
    19c8:	01078513          	addi	a0,a5,16
  }
}
    19cc:	70e2                	ld	ra,56(sp)
    19ce:	7442                	ld	s0,48(sp)
    19d0:	7902                	ld	s2,32(sp)
    19d2:	69e2                	ld	s3,24(sp)
    19d4:	6121                	addi	sp,sp,64
    19d6:	8082                	ret
    19d8:	74a2                	ld	s1,40(sp)
    19da:	6a42                	ld	s4,16(sp)
    19dc:	6aa2                	ld	s5,8(sp)
    19de:	6b02                	ld	s6,0(sp)
    19e0:	b7f5                	j	19cc <malloc+0xdc>
