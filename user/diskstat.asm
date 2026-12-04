
user/_diskstat:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <print_disk_stats>:

static char io_buf[BSIZE];

static void
print_disk_stats(const char *label, const struct disk_stats *st)
{
       0:	1101                	addi	sp,sp,-32
       2:	ec06                	sd	ra,24(sp)
       4:	e822                	sd	s0,16(sp)
       6:	1000                	addi	s0,sp,32
  printf("  [DISKSTAT] %sread_ops=%lu write_ops=%lu sectors_read=%lu sectors_written=%lu bytes_read=%lu bytes_written=%lu io_errors=%lu\n",
       8:	799c                	ld	a5,48(a1)
       a:	e03e                	sd	a5,0(sp)
       c:	0285b883          	ld	a7,40(a1)
      10:	0205b803          	ld	a6,32(a1)
      14:	6d9c                	ld	a5,24(a1)
      16:	6998                	ld	a4,16(a1)
      18:	6594                	ld	a3,8(a1)
      1a:	6190                	ld	a2,0(a1)
      1c:	85aa                	mv	a1,a0
      1e:	00002517          	auipc	a0,0x2
      22:	9d250513          	addi	a0,a0,-1582 # 19f0 <malloc+0xf6>
      26:	01d010ef          	jal	1842 <printf>
         st->sectors_read,
         st->sectors_written,
         st->bytes_read,
         st->bytes_written,
         st->io_errors);
}
      2a:	60e2                	ld	ra,24(sp)
      2c:	6442                	ld	s0,16(sp)
      2e:	6105                	addi	sp,sp,32
      30:	8082                	ret

0000000000000032 <assert_invariants>:

static void
assert_invariants(const struct disk_stats *st)
{
      32:	1141                	addi	sp,sp,-16
      34:	e406                	sd	ra,8(sp)
      36:	e022                	sd	s0,0(sp)
      38:	0800                	addi	s0,sp,16
  ASSERT(st->sectors_read == st->read_ops * (BSIZE / 512),
      3a:	611c                	ld	a5,0(a0)
      3c:	00179713          	slli	a4,a5,0x1
      40:	6914                	ld	a3,16(a0)
      42:	02e69463          	bne	a3,a4,6a <assert_invariants+0x38>
         "sectors_read == read_ops * 2");
  ASSERT(st->sectors_written == st->write_ops * (BSIZE / 512),
      46:	6518                	ld	a4,8(a0)
      48:	00171693          	slli	a3,a4,0x1
      4c:	6d10                	ld	a2,24(a0)
      4e:	04d61163          	bne	a2,a3,90 <assert_invariants+0x5e>
         "sectors_written == write_ops * 2");
  ASSERT(st->bytes_read == st->read_ops * BSIZE,
      52:	07aa                	slli	a5,a5,0xa
      54:	7114                	ld	a3,32(a0)
      56:	06f69063          	bne	a3,a5,b6 <assert_invariants+0x84>
         "bytes_read == read_ops * BSIZE");
  ASSERT(st->bytes_written == st->write_ops * BSIZE,
      5a:	072a                	slli	a4,a4,0xa
      5c:	751c                	ld	a5,40(a0)
      5e:	06e79f63          	bne	a5,a4,dc <assert_invariants+0xaa>
         "bytes_written == write_ops * BSIZE");
}
      62:	60a2                	ld	ra,8(sp)
      64:	6402                	ld	s0,0(sp)
      66:	0141                	addi	sp,sp,16
      68:	8082                	ret
  ASSERT(st->sectors_read == st->read_ops * (BSIZE / 512),
      6a:	02200693          	li	a3,34
      6e:	00002617          	auipc	a2,0x2
      72:	a0a60613          	addi	a2,a2,-1526 # 1a78 <malloc+0x17e>
      76:	00002597          	auipc	a1,0x2
      7a:	a1258593          	addi	a1,a1,-1518 # 1a88 <malloc+0x18e>
      7e:	00002517          	auipc	a0,0x2
      82:	a2a50513          	addi	a0,a0,-1494 # 1aa8 <malloc+0x1ae>
      86:	7bc010ef          	jal	1842 <printf>
      8a:	4505                	li	a0,1
      8c:	2e4010ef          	jal	1370 <exit>
  ASSERT(st->sectors_written == st->write_ops * (BSIZE / 512),
      90:	02400693          	li	a3,36
      94:	00002617          	auipc	a2,0x2
      98:	9e460613          	addi	a2,a2,-1564 # 1a78 <malloc+0x17e>
      9c:	00002597          	auipc	a1,0x2
      a0:	a3458593          	addi	a1,a1,-1484 # 1ad0 <malloc+0x1d6>
      a4:	00002517          	auipc	a0,0x2
      a8:	a0450513          	addi	a0,a0,-1532 # 1aa8 <malloc+0x1ae>
      ac:	796010ef          	jal	1842 <printf>
      b0:	4505                	li	a0,1
      b2:	2be010ef          	jal	1370 <exit>
  ASSERT(st->bytes_read == st->read_ops * BSIZE,
      b6:	02600693          	li	a3,38
      ba:	00002617          	auipc	a2,0x2
      be:	9be60613          	addi	a2,a2,-1602 # 1a78 <malloc+0x17e>
      c2:	00002597          	auipc	a1,0x2
      c6:	a3658593          	addi	a1,a1,-1482 # 1af8 <malloc+0x1fe>
      ca:	00002517          	auipc	a0,0x2
      ce:	9de50513          	addi	a0,a0,-1570 # 1aa8 <malloc+0x1ae>
      d2:	770010ef          	jal	1842 <printf>
      d6:	4505                	li	a0,1
      d8:	298010ef          	jal	1370 <exit>
  ASSERT(st->bytes_written == st->write_ops * BSIZE,
      dc:	02800693          	li	a3,40
      e0:	00002617          	auipc	a2,0x2
      e4:	99860613          	addi	a2,a2,-1640 # 1a78 <malloc+0x17e>
      e8:	00002597          	auipc	a1,0x2
      ec:	a3058593          	addi	a1,a1,-1488 # 1b18 <malloc+0x21e>
      f0:	00002517          	auipc	a0,0x2
      f4:	9b850513          	addi	a0,a0,-1608 # 1aa8 <malloc+0x1ae>
      f8:	74a010ef          	jal	1842 <printf>
      fc:	4505                	li	a0,1
      fe:	272010ef          	jal	1370 <exit>

0000000000000102 <assert_monotonic>:

static void
assert_monotonic(const struct disk_stats *prev, const struct disk_stats *curr)
{
     102:	1141                	addi	sp,sp,-16
     104:	e406                	sd	ra,8(sp)
     106:	e022                	sd	s0,0(sp)
     108:	0800                	addi	s0,sp,16
  ASSERT(curr->read_ops >= prev->read_ops, "read_ops monotonic");
     10a:	6198                	ld	a4,0(a1)
     10c:	611c                	ld	a5,0(a0)
     10e:	02f76e63          	bltu	a4,a5,14a <assert_monotonic+0x48>
  ASSERT(curr->write_ops >= prev->write_ops, "write_ops monotonic");
     112:	6598                	ld	a4,8(a1)
     114:	651c                	ld	a5,8(a0)
     116:	04f76d63          	bltu	a4,a5,170 <assert_monotonic+0x6e>
  ASSERT(curr->sectors_read >= prev->sectors_read, "sectors_read monotonic");
     11a:	6998                	ld	a4,16(a1)
     11c:	691c                	ld	a5,16(a0)
     11e:	06f76c63          	bltu	a4,a5,196 <assert_monotonic+0x94>
  ASSERT(curr->sectors_written >= prev->sectors_written, "sectors_written monotonic");
     122:	6d98                	ld	a4,24(a1)
     124:	6d1c                	ld	a5,24(a0)
     126:	08f76b63          	bltu	a4,a5,1bc <assert_monotonic+0xba>
  ASSERT(curr->bytes_read >= prev->bytes_read, "bytes_read monotonic");
     12a:	7198                	ld	a4,32(a1)
     12c:	711c                	ld	a5,32(a0)
     12e:	0af76a63          	bltu	a4,a5,1e2 <assert_monotonic+0xe0>
  ASSERT(curr->bytes_written >= prev->bytes_written, "bytes_written monotonic");
     132:	7598                	ld	a4,40(a1)
     134:	751c                	ld	a5,40(a0)
     136:	0cf76963          	bltu	a4,a5,208 <assert_monotonic+0x106>
  ASSERT(curr->io_errors >= prev->io_errors, "io_errors monotonic");
     13a:	7998                	ld	a4,48(a1)
     13c:	791c                	ld	a5,48(a0)
     13e:	0ef76863          	bltu	a4,a5,22e <assert_monotonic+0x12c>
}
     142:	60a2                	ld	ra,8(sp)
     144:	6402                	ld	s0,0(sp)
     146:	0141                	addi	sp,sp,16
     148:	8082                	ret
  ASSERT(curr->read_ops >= prev->read_ops, "read_ops monotonic");
     14a:	02f00693          	li	a3,47
     14e:	00002617          	auipc	a2,0x2
     152:	92a60613          	addi	a2,a2,-1750 # 1a78 <malloc+0x17e>
     156:	00002597          	auipc	a1,0x2
     15a:	9ea58593          	addi	a1,a1,-1558 # 1b40 <malloc+0x246>
     15e:	00002517          	auipc	a0,0x2
     162:	94a50513          	addi	a0,a0,-1718 # 1aa8 <malloc+0x1ae>
     166:	6dc010ef          	jal	1842 <printf>
     16a:	4505                	li	a0,1
     16c:	204010ef          	jal	1370 <exit>
  ASSERT(curr->write_ops >= prev->write_ops, "write_ops monotonic");
     170:	03000693          	li	a3,48
     174:	00002617          	auipc	a2,0x2
     178:	90460613          	addi	a2,a2,-1788 # 1a78 <malloc+0x17e>
     17c:	00002597          	auipc	a1,0x2
     180:	9dc58593          	addi	a1,a1,-1572 # 1b58 <malloc+0x25e>
     184:	00002517          	auipc	a0,0x2
     188:	92450513          	addi	a0,a0,-1756 # 1aa8 <malloc+0x1ae>
     18c:	6b6010ef          	jal	1842 <printf>
     190:	4505                	li	a0,1
     192:	1de010ef          	jal	1370 <exit>
  ASSERT(curr->sectors_read >= prev->sectors_read, "sectors_read monotonic");
     196:	03100693          	li	a3,49
     19a:	00002617          	auipc	a2,0x2
     19e:	8de60613          	addi	a2,a2,-1826 # 1a78 <malloc+0x17e>
     1a2:	00002597          	auipc	a1,0x2
     1a6:	9ce58593          	addi	a1,a1,-1586 # 1b70 <malloc+0x276>
     1aa:	00002517          	auipc	a0,0x2
     1ae:	8fe50513          	addi	a0,a0,-1794 # 1aa8 <malloc+0x1ae>
     1b2:	690010ef          	jal	1842 <printf>
     1b6:	4505                	li	a0,1
     1b8:	1b8010ef          	jal	1370 <exit>
  ASSERT(curr->sectors_written >= prev->sectors_written, "sectors_written monotonic");
     1bc:	03200693          	li	a3,50
     1c0:	00002617          	auipc	a2,0x2
     1c4:	8b860613          	addi	a2,a2,-1864 # 1a78 <malloc+0x17e>
     1c8:	00002597          	auipc	a1,0x2
     1cc:	9c058593          	addi	a1,a1,-1600 # 1b88 <malloc+0x28e>
     1d0:	00002517          	auipc	a0,0x2
     1d4:	8d850513          	addi	a0,a0,-1832 # 1aa8 <malloc+0x1ae>
     1d8:	66a010ef          	jal	1842 <printf>
     1dc:	4505                	li	a0,1
     1de:	192010ef          	jal	1370 <exit>
  ASSERT(curr->bytes_read >= prev->bytes_read, "bytes_read monotonic");
     1e2:	03300693          	li	a3,51
     1e6:	00002617          	auipc	a2,0x2
     1ea:	89260613          	addi	a2,a2,-1902 # 1a78 <malloc+0x17e>
     1ee:	00002597          	auipc	a1,0x2
     1f2:	9ba58593          	addi	a1,a1,-1606 # 1ba8 <malloc+0x2ae>
     1f6:	00002517          	auipc	a0,0x2
     1fa:	8b250513          	addi	a0,a0,-1870 # 1aa8 <malloc+0x1ae>
     1fe:	644010ef          	jal	1842 <printf>
     202:	4505                	li	a0,1
     204:	16c010ef          	jal	1370 <exit>
  ASSERT(curr->bytes_written >= prev->bytes_written, "bytes_written monotonic");
     208:	03400693          	li	a3,52
     20c:	00002617          	auipc	a2,0x2
     210:	86c60613          	addi	a2,a2,-1940 # 1a78 <malloc+0x17e>
     214:	00002597          	auipc	a1,0x2
     218:	9ac58593          	addi	a1,a1,-1620 # 1bc0 <malloc+0x2c6>
     21c:	00002517          	auipc	a0,0x2
     220:	88c50513          	addi	a0,a0,-1908 # 1aa8 <malloc+0x1ae>
     224:	61e010ef          	jal	1842 <printf>
     228:	4505                	li	a0,1
     22a:	146010ef          	jal	1370 <exit>
  ASSERT(curr->io_errors >= prev->io_errors, "io_errors monotonic");
     22e:	03500693          	li	a3,53
     232:	00002617          	auipc	a2,0x2
     236:	84660613          	addi	a2,a2,-1978 # 1a78 <malloc+0x17e>
     23a:	00002597          	auipc	a1,0x2
     23e:	99e58593          	addi	a1,a1,-1634 # 1bd8 <malloc+0x2de>
     242:	00002517          	auipc	a0,0x2
     246:	86650513          	addi	a0,a0,-1946 # 1aa8 <malloc+0x1ae>
     24a:	5f8010ef          	jal	1842 <printf>
     24e:	4505                	li	a0,1
     250:	120010ef          	jal	1370 <exit>

0000000000000254 <test_invalid_pointers>:
  printf("[TC-008] PASS: NULL pointer rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
     254:	715d                	addi	sp,sp,-80
     256:	e486                	sd	ra,72(sp)
     258:	e0a2                	sd	s0,64(sp)
     25a:	0880                	addi	s0,sp,80
  // Unmapped user virtual address above process size
  ASSERT(diskstat((struct disk_stats *)0x10000000ULL) == -1,
     25c:	10000537          	lui	a0,0x10000
     260:	214010ef          	jal	1474 <diskstat>
     264:	57fd                	li	a5,-1
     266:	06f51763          	bne	a0,a5,2d4 <test_invalid_pointers+0x80>
         "unmapped user VA rejected");

  // Exact MAXVA boundary (1ULL << 38 on Sv39)
  ASSERT(diskstat((struct disk_stats *)(1ULL << 38)) == -1,
     26a:	4505                	li	a0,1
     26c:	151a                	slli	a0,a0,0x26
     26e:	206010ef          	jal	1474 <diskstat>
     272:	57fd                	li	a5,-1
     274:	08f51363          	bne	a0,a5,2fa <test_invalid_pointers+0xa6>
         "MAXVA pointer rejected");

  // Struct-straddling boundary at MAXVA - 8
  ASSERT(diskstat((struct disk_stats *)((1ULL << 38) - 8ULL)) == -1,
     278:	e0000537          	lui	a0,0xe0000
     27c:	8169                	srli	a0,a0,0x1a
     27e:	1f6010ef          	jal	1474 <diskstat>
     282:	57fd                	li	a5,-1
     284:	08f51e63          	bne	a0,a5,320 <test_invalid_pointers+0xcc>
         "MAXVA boundary-crossing pointer rejected");

  // Integer wraparound boundary near UINT64_MAX
  ASSERT(diskstat((struct disk_stats *)0xfffffffffffffff0ULL) == -1,
     288:	5541                	li	a0,-16
     28a:	1ea010ef          	jal	1474 <diskstat>
     28e:	57fd                	li	a5,-1
     290:	0af51b63          	bne	a0,a5,346 <test_invalid_pointers+0xf2>
         "wraparound high pointer rejected");

  // Kernel RAM address
  ASSERT(diskstat((struct disk_stats *)0x80000000ULL) == -1,
     294:	4505                	li	a0,1
     296:	057e                	slli	a0,a0,0x1f
     298:	1dc010ef          	jal	1474 <diskstat>
     29c:	57fd                	li	a5,-1
     29e:	0cf51763          	bne	a0,a5,36c <test_invalid_pointers+0x118>
         "kernel RAM pointer rejected");

  // Read-only user text page address
  ASSERT(diskstat((struct disk_stats *)test_invalid_pointers) == -1,
     2a2:	00000517          	auipc	a0,0x0
     2a6:	fb250513          	addi	a0,a0,-78 # 254 <test_invalid_pointers>
     2aa:	1ca010ef          	jal	1474 <diskstat>
     2ae:	57fd                	li	a5,-1
     2b0:	0ef51163          	bne	a0,a5,392 <test_invalid_pointers+0x13e>
         "read-only user text pointer rejected");

  struct disk_stats valid_st;
  ASSERT(diskstat(&valid_st) == 0, "valid diskstat(&valid_st) succeeds after invalid pointer tests");
     2b4:	fb840513          	addi	a0,s0,-72
     2b8:	1bc010ef          	jal	1474 <diskstat>
     2bc:	0e051e63          	bnez	a0,3b8 <test_invalid_pointers+0x164>
  printf("[TC-009] PASS: Invalid, unmapped, boundary, kernel, and read-only pointers rejected safely.\n");
     2c0:	00002517          	auipc	a0,0x2
     2c4:	a4850513          	addi	a0,a0,-1464 # 1d08 <malloc+0x40e>
     2c8:	57a010ef          	jal	1842 <printf>
}
     2cc:	60a6                	ld	ra,72(sp)
     2ce:	6406                	ld	s0,64(sp)
     2d0:	6161                	addi	sp,sp,80
     2d2:	8082                	ret
  ASSERT(diskstat((struct disk_stats *)0x10000000ULL) == -1,
     2d4:	10900693          	li	a3,265
     2d8:	00001617          	auipc	a2,0x1
     2dc:	7a060613          	addi	a2,a2,1952 # 1a78 <malloc+0x17e>
     2e0:	00002597          	auipc	a1,0x2
     2e4:	91058593          	addi	a1,a1,-1776 # 1bf0 <malloc+0x2f6>
     2e8:	00001517          	auipc	a0,0x1
     2ec:	7c050513          	addi	a0,a0,1984 # 1aa8 <malloc+0x1ae>
     2f0:	552010ef          	jal	1842 <printf>
     2f4:	4505                	li	a0,1
     2f6:	07a010ef          	jal	1370 <exit>
  ASSERT(diskstat((struct disk_stats *)(1ULL << 38)) == -1,
     2fa:	10d00693          	li	a3,269
     2fe:	00001617          	auipc	a2,0x1
     302:	77a60613          	addi	a2,a2,1914 # 1a78 <malloc+0x17e>
     306:	00002597          	auipc	a1,0x2
     30a:	90a58593          	addi	a1,a1,-1782 # 1c10 <malloc+0x316>
     30e:	00001517          	auipc	a0,0x1
     312:	79a50513          	addi	a0,a0,1946 # 1aa8 <malloc+0x1ae>
     316:	52c010ef          	jal	1842 <printf>
     31a:	4505                	li	a0,1
     31c:	054010ef          	jal	1370 <exit>
  ASSERT(diskstat((struct disk_stats *)((1ULL << 38) - 8ULL)) == -1,
     320:	11100693          	li	a3,273
     324:	00001617          	auipc	a2,0x1
     328:	75460613          	addi	a2,a2,1876 # 1a78 <malloc+0x17e>
     32c:	00002597          	auipc	a1,0x2
     330:	8fc58593          	addi	a1,a1,-1796 # 1c28 <malloc+0x32e>
     334:	00001517          	auipc	a0,0x1
     338:	77450513          	addi	a0,a0,1908 # 1aa8 <malloc+0x1ae>
     33c:	506010ef          	jal	1842 <printf>
     340:	4505                	li	a0,1
     342:	02e010ef          	jal	1370 <exit>
  ASSERT(diskstat((struct disk_stats *)0xfffffffffffffff0ULL) == -1,
     346:	11500693          	li	a3,277
     34a:	00001617          	auipc	a2,0x1
     34e:	72e60613          	addi	a2,a2,1838 # 1a78 <malloc+0x17e>
     352:	00002597          	auipc	a1,0x2
     356:	90658593          	addi	a1,a1,-1786 # 1c58 <malloc+0x35e>
     35a:	00001517          	auipc	a0,0x1
     35e:	74e50513          	addi	a0,a0,1870 # 1aa8 <malloc+0x1ae>
     362:	4e0010ef          	jal	1842 <printf>
     366:	4505                	li	a0,1
     368:	008010ef          	jal	1370 <exit>
  ASSERT(diskstat((struct disk_stats *)0x80000000ULL) == -1,
     36c:	11900693          	li	a3,281
     370:	00001617          	auipc	a2,0x1
     374:	70860613          	addi	a2,a2,1800 # 1a78 <malloc+0x17e>
     378:	00002597          	auipc	a1,0x2
     37c:	90858593          	addi	a1,a1,-1784 # 1c80 <malloc+0x386>
     380:	00001517          	auipc	a0,0x1
     384:	72850513          	addi	a0,a0,1832 # 1aa8 <malloc+0x1ae>
     388:	4ba010ef          	jal	1842 <printf>
     38c:	4505                	li	a0,1
     38e:	7e3000ef          	jal	1370 <exit>
  ASSERT(diskstat((struct disk_stats *)test_invalid_pointers) == -1,
     392:	11d00693          	li	a3,285
     396:	00001617          	auipc	a2,0x1
     39a:	6e260613          	addi	a2,a2,1762 # 1a78 <malloc+0x17e>
     39e:	00002597          	auipc	a1,0x2
     3a2:	90258593          	addi	a1,a1,-1790 # 1ca0 <malloc+0x3a6>
     3a6:	00001517          	auipc	a0,0x1
     3aa:	70250513          	addi	a0,a0,1794 # 1aa8 <malloc+0x1ae>
     3ae:	494010ef          	jal	1842 <printf>
     3b2:	4505                	li	a0,1
     3b4:	7bd000ef          	jal	1370 <exit>
  ASSERT(diskstat(&valid_st) == 0, "valid diskstat(&valid_st) succeeds after invalid pointer tests");
     3b8:	12100693          	li	a3,289
     3bc:	00001617          	auipc	a2,0x1
     3c0:	6bc60613          	addi	a2,a2,1724 # 1a78 <malloc+0x17e>
     3c4:	00002597          	auipc	a1,0x2
     3c8:	90458593          	addi	a1,a1,-1788 # 1cc8 <malloc+0x3ce>
     3cc:	00001517          	auipc	a0,0x1
     3d0:	6dc50513          	addi	a0,a0,1756 # 1aa8 <malloc+0x1ae>
     3d4:	46e010ef          	jal	1842 <printf>
     3d8:	4505                	li	a0,1
     3da:	797000ef          	jal	1370 <exit>

00000000000003de <write_blocks>:
{
     3de:	7139                	addi	sp,sp,-64
     3e0:	fc06                	sd	ra,56(sp)
     3e2:	f822                	sd	s0,48(sp)
     3e4:	f426                	sd	s1,40(sp)
     3e6:	e456                	sd	s5,8(sp)
     3e8:	0080                	addi	s0,sp,64
     3ea:	8aae                	mv	s5,a1
     3ec:	84b2                	mv	s1,a2
  int fd = open(path, O_CREATE | O_RDWR);
     3ee:	20200593          	li	a1,514
     3f2:	7bf000ef          	jal	13b0 <open>
  ASSERT(fd >= 0, "open file for write_blocks");
     3f6:	06054063          	bltz	a0,456 <write_blocks+0x78>
     3fa:	e852                	sd	s4,16(sp)
     3fc:	8a2a                	mv	s4,a0
  memset(io_buf, fill, sizeof(io_buf));
     3fe:	40000613          	li	a2,1024
     402:	85a6                	mv	a1,s1
     404:	00003517          	auipc	a0,0x3
     408:	c0c50513          	addi	a0,a0,-1012 # 3010 <io_buf>
     40c:	53b000ef          	jal	1146 <memset>
  for (int i = 0; i < nblocks; i++) {
     410:	03505963          	blez	s5,442 <write_blocks+0x64>
     414:	f04a                	sd	s2,32(sp)
     416:	ec4e                	sd	s3,24(sp)
     418:	4481                	li	s1,0
    io_buf[0] = (char)i;
     41a:	00003997          	auipc	s3,0x3
     41e:	bf698993          	addi	s3,s3,-1034 # 3010 <io_buf>
    int n = write(fd, io_buf, sizeof(io_buf));
     422:	40000913          	li	s2,1024
    io_buf[0] = (char)i;
     426:	00998023          	sb	s1,0(s3)
    int n = write(fd, io_buf, sizeof(io_buf));
     42a:	864a                	mv	a2,s2
     42c:	85ce                	mv	a1,s3
     42e:	8552                	mv	a0,s4
     430:	761000ef          	jal	1390 <write>
    ASSERT(n == sizeof(io_buf), "write full BSIZE block");
     434:	05251763          	bne	a0,s2,482 <write_blocks+0xa4>
  for (int i = 0; i < nblocks; i++) {
     438:	2485                	addiw	s1,s1,1
     43a:	fe9a96e3          	bne	s5,s1,426 <write_blocks+0x48>
     43e:	7902                	ld	s2,32(sp)
     440:	69e2                	ld	s3,24(sp)
  close(fd);
     442:	8552                	mv	a0,s4
     444:	755000ef          	jal	1398 <close>
     448:	6a42                	ld	s4,16(sp)
}
     44a:	70e2                	ld	ra,56(sp)
     44c:	7442                	ld	s0,48(sp)
     44e:	74a2                	ld	s1,40(sp)
     450:	6aa2                	ld	s5,8(sp)
     452:	6121                	addi	sp,sp,64
     454:	8082                	ret
     456:	f04a                	sd	s2,32(sp)
     458:	ec4e                	sd	s3,24(sp)
     45a:	e852                	sd	s4,16(sp)
  ASSERT(fd >= 0, "open file for write_blocks");
     45c:	03c00693          	li	a3,60
     460:	00001617          	auipc	a2,0x1
     464:	61860613          	addi	a2,a2,1560 # 1a78 <malloc+0x17e>
     468:	00002597          	auipc	a1,0x2
     46c:	90058593          	addi	a1,a1,-1792 # 1d68 <malloc+0x46e>
     470:	00001517          	auipc	a0,0x1
     474:	63850513          	addi	a0,a0,1592 # 1aa8 <malloc+0x1ae>
     478:	3ca010ef          	jal	1842 <printf>
     47c:	4505                	li	a0,1
     47e:	6f3000ef          	jal	1370 <exit>
    ASSERT(n == sizeof(io_buf), "write full BSIZE block");
     482:	04100693          	li	a3,65
     486:	00001617          	auipc	a2,0x1
     48a:	5f260613          	addi	a2,a2,1522 # 1a78 <malloc+0x17e>
     48e:	00002597          	auipc	a1,0x2
     492:	8fa58593          	addi	a1,a1,-1798 # 1d88 <malloc+0x48e>
     496:	00001517          	auipc	a0,0x1
     49a:	61250513          	addi	a0,a0,1554 # 1aa8 <malloc+0x1ae>
     49e:	3a4010ef          	jal	1842 <printf>
     4a2:	4505                	li	a0,1
     4a4:	6cd000ef          	jal	1370 <exit>

00000000000004a8 <read_blocks>:
{
     4a8:	7139                	addi	sp,sp,-64
     4aa:	fc06                	sd	ra,56(sp)
     4ac:	f822                	sd	s0,48(sp)
     4ae:	f426                	sd	s1,40(sp)
     4b0:	f04a                	sd	s2,32(sp)
     4b2:	ec4e                	sd	s3,24(sp)
     4b4:	e852                	sd	s4,16(sp)
     4b6:	e456                	sd	s5,8(sp)
     4b8:	0080                	addi	s0,sp,64
     4ba:	8a2e                	mv	s4,a1
  int fd = open(path, O_RDONLY);
     4bc:	4581                	li	a1,0
     4be:	6f3000ef          	jal	13b0 <open>
  ASSERT(fd >= 0, "open file for read_blocks");
     4c2:	04054263          	bltz	a0,506 <read_blocks+0x5e>
     4c6:	89aa                	mv	s3,a0
  for (int i = 0; i < nblocks; i++) {
     4c8:	4481                	li	s1,0
    int n = read(fd, io_buf, sizeof(io_buf));
     4ca:	40000913          	li	s2,1024
     4ce:	00003a97          	auipc	s5,0x3
     4d2:	b42a8a93          	addi	s5,s5,-1214 # 3010 <io_buf>
  for (int i = 0; i < nblocks; i++) {
     4d6:	01405c63          	blez	s4,4ee <read_blocks+0x46>
    int n = read(fd, io_buf, sizeof(io_buf));
     4da:	864a                	mv	a2,s2
     4dc:	85d6                	mv	a1,s5
     4de:	854e                	mv	a0,s3
     4e0:	6a9000ef          	jal	1388 <read>
    ASSERT(n == sizeof(io_buf), "read full BSIZE block");
     4e4:	05251463          	bne	a0,s2,52c <read_blocks+0x84>
  for (int i = 0; i < nblocks; i++) {
     4e8:	2485                	addiw	s1,s1,1
     4ea:	fe9a18e3          	bne	s4,s1,4da <read_blocks+0x32>
  close(fd);
     4ee:	854e                	mv	a0,s3
     4f0:	6a9000ef          	jal	1398 <close>
}
     4f4:	70e2                	ld	ra,56(sp)
     4f6:	7442                	ld	s0,48(sp)
     4f8:	74a2                	ld	s1,40(sp)
     4fa:	7902                	ld	s2,32(sp)
     4fc:	69e2                	ld	s3,24(sp)
     4fe:	6a42                	ld	s4,16(sp)
     500:	6aa2                	ld	s5,8(sp)
     502:	6121                	addi	sp,sp,64
     504:	8082                	ret
  ASSERT(fd >= 0, "open file for read_blocks");
     506:	04a00693          	li	a3,74
     50a:	00001617          	auipc	a2,0x1
     50e:	56e60613          	addi	a2,a2,1390 # 1a78 <malloc+0x17e>
     512:	00002597          	auipc	a1,0x2
     516:	88e58593          	addi	a1,a1,-1906 # 1da0 <malloc+0x4a6>
     51a:	00001517          	auipc	a0,0x1
     51e:	58e50513          	addi	a0,a0,1422 # 1aa8 <malloc+0x1ae>
     522:	320010ef          	jal	1842 <printf>
     526:	4505                	li	a0,1
     528:	649000ef          	jal	1370 <exit>
    ASSERT(n == sizeof(io_buf), "read full BSIZE block");
     52c:	04d00693          	li	a3,77
     530:	00001617          	auipc	a2,0x1
     534:	54860613          	addi	a2,a2,1352 # 1a78 <malloc+0x17e>
     538:	00002597          	auipc	a1,0x2
     53c:	88858593          	addi	a1,a1,-1912 # 1dc0 <malloc+0x4c6>
     540:	00001517          	auipc	a0,0x1
     544:	56850513          	addi	a0,a0,1384 # 1aa8 <malloc+0x1ae>
     548:	2fa010ef          	jal	1842 <printf>
     54c:	4505                	li	a0,1
     54e:	623000ef          	jal	1370 <exit>

0000000000000552 <test_syscall_wiring>:
{
     552:	711d                	addi	sp,sp,-96
     554:	ec86                	sd	ra,88(sp)
     556:	e8a2                	sd	s0,80(sp)
     558:	e4a6                	sd	s1,72(sp)
     55a:	1080                	addi	s0,sp,96
  memset(&st, 0, sizeof(st));
     55c:	fa840493          	addi	s1,s0,-88
     560:	03800613          	li	a2,56
     564:	4581                	li	a1,0
     566:	8526                	mv	a0,s1
     568:	3df000ef          	jal	1146 <memset>
  int rc = diskstat(&st);
     56c:	8526                	mv	a0,s1
     56e:	707000ef          	jal	1474 <diskstat>
  ASSERT(rc == 0, "SYS_diskstat (34) returned 0");
     572:	e505                	bnez	a0,59a <test_syscall_wiring+0x48>
  print_disk_stats("Boot snapshot: ", &st);
     574:	fa840593          	addi	a1,s0,-88
     578:	00002517          	auipc	a0,0x2
     57c:	88050513          	addi	a0,a0,-1920 # 1df8 <malloc+0x4fe>
     580:	a81ff0ef          	jal	0 <print_disk_stats>
  printf("[TC-011] PASS: Syscall dispatch number 34 (SYS_diskstat) and user stubs confirmed working.\n");
     584:	00002517          	auipc	a0,0x2
     588:	88450513          	addi	a0,a0,-1916 # 1e08 <malloc+0x50e>
     58c:	2b6010ef          	jal	1842 <printf>
}
     590:	60e6                	ld	ra,88(sp)
     592:	6446                	ld	s0,80(sp)
     594:	64a6                	ld	s1,72(sp)
     596:	6125                	addi	sp,sp,96
     598:	8082                	ret
  ASSERT(rc == 0, "SYS_diskstat (34) returned 0");
     59a:	05a00693          	li	a3,90
     59e:	00001617          	auipc	a2,0x1
     5a2:	4da60613          	addi	a2,a2,1242 # 1a78 <malloc+0x17e>
     5a6:	00002597          	auipc	a1,0x2
     5aa:	83258593          	addi	a1,a1,-1998 # 1dd8 <malloc+0x4de>
     5ae:	00001517          	auipc	a0,0x1
     5b2:	4fa50513          	addi	a0,a0,1274 # 1aa8 <malloc+0x1ae>
     5b6:	28c010ef          	jal	1842 <printf>
     5ba:	4505                	li	a0,1
     5bc:	5b5000ef          	jal	1370 <exit>

00000000000005c0 <test_baseline_snapshot>:
{
     5c0:	711d                	addi	sp,sp,-96
     5c2:	ec86                	sd	ra,88(sp)
     5c4:	e8a2                	sd	s0,80(sp)
     5c6:	e4a6                	sd	s1,72(sp)
     5c8:	1080                	addi	s0,sp,96
  memset(&st, 0xaa, sizeof(st));
     5ca:	fa840493          	addi	s1,s0,-88
     5ce:	03800613          	li	a2,56
     5d2:	0aa00593          	li	a1,170
     5d6:	8526                	mv	a0,s1
     5d8:	36f000ef          	jal	1146 <memset>
  int rc = diskstat(&st);
     5dc:	8526                	mv	a0,s1
     5de:	697000ef          	jal	1474 <diskstat>
  ASSERT(rc == 0, "diskstat(&st) succeeded");
     5e2:	e515                	bnez	a0,60e <test_baseline_snapshot+0x4e>
  ASSERT(st.read_ops > 0, "booting xv6 and diskstat produced read_ops > 0");
     5e4:	fa843783          	ld	a5,-88(s0)
     5e8:	c7b1                	beqz	a5,634 <test_baseline_snapshot+0x74>
  assert_invariants(&st);
     5ea:	fa840513          	addi	a0,s0,-88
     5ee:	a45ff0ef          	jal	32 <assert_invariants>
  ASSERT(st.io_errors == 0, "initial io_errors == 0");
     5f2:	fd843783          	ld	a5,-40(s0)
     5f6:	e3b5                	bnez	a5,65a <test_baseline_snapshot+0x9a>
  printf("[TC-001] PASS: Baseline diskstat(&st) succeeded with valid initial read metrics.\n");
     5f8:	00002517          	auipc	a0,0x2
     5fc:	8d050513          	addi	a0,a0,-1840 # 1ec8 <malloc+0x5ce>
     600:	242010ef          	jal	1842 <printf>
}
     604:	60e6                	ld	ra,88(sp)
     606:	6446                	ld	s0,80(sp)
     608:	64a6                	ld	s1,72(sp)
     60a:	6125                	addi	sp,sp,96
     60c:	8082                	ret
  ASSERT(rc == 0, "diskstat(&st) succeeded");
     60e:	06500693          	li	a3,101
     612:	00001617          	auipc	a2,0x1
     616:	46660613          	addi	a2,a2,1126 # 1a78 <malloc+0x17e>
     61a:	00002597          	auipc	a1,0x2
     61e:	84e58593          	addi	a1,a1,-1970 # 1e68 <malloc+0x56e>
     622:	00001517          	auipc	a0,0x1
     626:	48650513          	addi	a0,a0,1158 # 1aa8 <malloc+0x1ae>
     62a:	218010ef          	jal	1842 <printf>
     62e:	4505                	li	a0,1
     630:	541000ef          	jal	1370 <exit>
  ASSERT(st.read_ops > 0, "booting xv6 and diskstat produced read_ops > 0");
     634:	06600693          	li	a3,102
     638:	00001617          	auipc	a2,0x1
     63c:	44060613          	addi	a2,a2,1088 # 1a78 <malloc+0x17e>
     640:	00002597          	auipc	a1,0x2
     644:	84058593          	addi	a1,a1,-1984 # 1e80 <malloc+0x586>
     648:	00001517          	auipc	a0,0x1
     64c:	46050513          	addi	a0,a0,1120 # 1aa8 <malloc+0x1ae>
     650:	1f2010ef          	jal	1842 <printf>
     654:	4505                	li	a0,1
     656:	51b000ef          	jal	1370 <exit>
  ASSERT(st.io_errors == 0, "initial io_errors == 0");
     65a:	06800693          	li	a3,104
     65e:	00001617          	auipc	a2,0x1
     662:	41a60613          	addi	a2,a2,1050 # 1a78 <malloc+0x17e>
     666:	00002597          	auipc	a1,0x2
     66a:	84a58593          	addi	a1,a1,-1974 # 1eb0 <malloc+0x5b6>
     66e:	00001517          	auipc	a0,0x1
     672:	43a50513          	addi	a0,a0,1082 # 1aa8 <malloc+0x1ae>
     676:	1cc010ef          	jal	1842 <printf>
     67a:	4505                	li	a0,1
     67c:	4f5000ef          	jal	1370 <exit>

0000000000000680 <test_read_increments>:
{
     680:	7119                	addi	sp,sp,-128
     682:	fc86                	sd	ra,120(sp)
     684:	f8a2                	sd	s0,112(sp)
     686:	0100                	addi	s0,sp,128
  write_blocks("ds_read.tmp", 36, 'R');
     688:	05200613          	li	a2,82
     68c:	02400593          	li	a1,36
     690:	00002517          	auipc	a0,0x2
     694:	89050513          	addi	a0,a0,-1904 # 1f20 <malloc+0x626>
     698:	d47ff0ef          	jal	3de <write_blocks>
  write_blocks("ds_flush.tmp", 32, 'F');
     69c:	04600613          	li	a2,70
     6a0:	02000593          	li	a1,32
     6a4:	00002517          	auipc	a0,0x2
     6a8:	88c50513          	addi	a0,a0,-1908 # 1f30 <malloc+0x636>
     6ac:	d33ff0ef          	jal	3de <write_blocks>
  read_blocks("ds_flush.tmp", 32);
     6b0:	02000593          	li	a1,32
     6b4:	00002517          	auipc	a0,0x2
     6b8:	87c50513          	addi	a0,a0,-1924 # 1f30 <malloc+0x636>
     6bc:	dedff0ef          	jal	4a8 <read_blocks>
  ASSERT(diskstat(&before) == 0, "diskstat(&before) succeeds");
     6c0:	fb840513          	addi	a0,s0,-72
     6c4:	5b1000ef          	jal	1474 <diskstat>
     6c8:	e541                	bnez	a0,750 <test_read_increments+0xd0>
  read_blocks("ds_read.tmp", 36);
     6ca:	02400593          	li	a1,36
     6ce:	00002517          	auipc	a0,0x2
     6d2:	85250513          	addi	a0,a0,-1966 # 1f20 <malloc+0x626>
     6d6:	dd3ff0ef          	jal	4a8 <read_blocks>
  ASSERT(diskstat(&after) == 0, "diskstat(&after) succeeds");
     6da:	f8040513          	addi	a0,s0,-128
     6de:	597000ef          	jal	1474 <diskstat>
     6e2:	e951                	bnez	a0,776 <test_read_increments+0xf6>
  print_disk_stats("After uncached reads: ", &after);
     6e4:	f8040593          	addi	a1,s0,-128
     6e8:	00002517          	auipc	a0,0x2
     6ec:	89850513          	addi	a0,a0,-1896 # 1f80 <malloc+0x686>
     6f0:	911ff0ef          	jal	0 <print_disk_stats>
  ASSERT(after.read_ops > before.read_ops, "read_ops increased on uncached reads");
     6f4:	f8043783          	ld	a5,-128(s0)
     6f8:	fb843703          	ld	a4,-72(s0)
     6fc:	0af77063          	bgeu	a4,a5,79c <test_read_increments+0x11c>
  uint64 d_ops = after.read_ops - before.read_ops;
     700:	8f99                	sub	a5,a5,a4
  ASSERT((after.sectors_read - before.sectors_read) == d_ops * (BSIZE / 512),
     702:	f9043703          	ld	a4,-112(s0)
     706:	fc843683          	ld	a3,-56(s0)
     70a:	8f15                	sub	a4,a4,a3
     70c:	00179693          	slli	a3,a5,0x1
     710:	0ad71963          	bne	a4,a3,7c2 <test_read_increments+0x142>
  ASSERT((after.bytes_read - before.bytes_read) == d_ops * BSIZE,
     714:	fa043703          	ld	a4,-96(s0)
     718:	fd843683          	ld	a3,-40(s0)
     71c:	8f15                	sub	a4,a4,a3
     71e:	07aa                	slli	a5,a5,0xa
     720:	0cf71463          	bne	a4,a5,7e8 <test_read_increments+0x168>
  unlink("ds_read.tmp");
     724:	00001517          	auipc	a0,0x1
     728:	7fc50513          	addi	a0,a0,2044 # 1f20 <malloc+0x626>
     72c:	495000ef          	jal	13c0 <unlink>
  unlink("ds_flush.tmp");
     730:	00002517          	auipc	a0,0x2
     734:	80050513          	addi	a0,a0,-2048 # 1f30 <malloc+0x636>
     738:	489000ef          	jal	13c0 <unlink>
  printf("[TC-002] PASS: Read ops, sectors read, and bytes read incremented on uncached disk reads.\n");
     73c:	00002517          	auipc	a0,0x2
     740:	8e450513          	addi	a0,a0,-1820 # 2020 <malloc+0x726>
     744:	0fe010ef          	jal	1842 <printf>
}
     748:	70e6                	ld	ra,120(sp)
     74a:	7446                	ld	s0,112(sp)
     74c:	6109                	addi	sp,sp,128
     74e:	8082                	ret
  ASSERT(diskstat(&before) == 0, "diskstat(&before) succeeds");
     750:	07700693          	li	a3,119
     754:	00001617          	auipc	a2,0x1
     758:	32460613          	addi	a2,a2,804 # 1a78 <malloc+0x17e>
     75c:	00001597          	auipc	a1,0x1
     760:	7e458593          	addi	a1,a1,2020 # 1f40 <malloc+0x646>
     764:	00001517          	auipc	a0,0x1
     768:	34450513          	addi	a0,a0,836 # 1aa8 <malloc+0x1ae>
     76c:	0d6010ef          	jal	1842 <printf>
     770:	4505                	li	a0,1
     772:	3ff000ef          	jal	1370 <exit>
  ASSERT(diskstat(&after) == 0, "diskstat(&after) succeeds");
     776:	07900693          	li	a3,121
     77a:	00001617          	auipc	a2,0x1
     77e:	2fe60613          	addi	a2,a2,766 # 1a78 <malloc+0x17e>
     782:	00001597          	auipc	a1,0x1
     786:	7de58593          	addi	a1,a1,2014 # 1f60 <malloc+0x666>
     78a:	00001517          	auipc	a0,0x1
     78e:	31e50513          	addi	a0,a0,798 # 1aa8 <malloc+0x1ae>
     792:	0b0010ef          	jal	1842 <printf>
     796:	4505                	li	a0,1
     798:	3d9000ef          	jal	1370 <exit>
  ASSERT(after.read_ops > before.read_ops, "read_ops increased on uncached reads");
     79c:	07c00693          	li	a3,124
     7a0:	00001617          	auipc	a2,0x1
     7a4:	2d860613          	addi	a2,a2,728 # 1a78 <malloc+0x17e>
     7a8:	00001597          	auipc	a1,0x1
     7ac:	7f058593          	addi	a1,a1,2032 # 1f98 <malloc+0x69e>
     7b0:	00001517          	auipc	a0,0x1
     7b4:	2f850513          	addi	a0,a0,760 # 1aa8 <malloc+0x1ae>
     7b8:	08a010ef          	jal	1842 <printf>
     7bc:	4505                	li	a0,1
     7be:	3b3000ef          	jal	1370 <exit>
  ASSERT((after.sectors_read - before.sectors_read) == d_ops * (BSIZE / 512),
     7c2:	07e00693          	li	a3,126
     7c6:	00001617          	auipc	a2,0x1
     7ca:	2b260613          	addi	a2,a2,690 # 1a78 <malloc+0x17e>
     7ce:	00001597          	auipc	a1,0x1
     7d2:	7f258593          	addi	a1,a1,2034 # 1fc0 <malloc+0x6c6>
     7d6:	00001517          	auipc	a0,0x1
     7da:	2d250513          	addi	a0,a0,722 # 1aa8 <malloc+0x1ae>
     7de:	064010ef          	jal	1842 <printf>
     7e2:	4505                	li	a0,1
     7e4:	38d000ef          	jal	1370 <exit>
  ASSERT((after.bytes_read - before.bytes_read) == d_ops * BSIZE,
     7e8:	08000693          	li	a3,128
     7ec:	00001617          	auipc	a2,0x1
     7f0:	28c60613          	addi	a2,a2,652 # 1a78 <malloc+0x17e>
     7f4:	00001597          	auipc	a1,0x1
     7f8:	7fc58593          	addi	a1,a1,2044 # 1ff0 <malloc+0x6f6>
     7fc:	00001517          	auipc	a0,0x1
     800:	2ac50513          	addi	a0,a0,684 # 1aa8 <malloc+0x1ae>
     804:	03e010ef          	jal	1842 <printf>
     808:	4505                	li	a0,1
     80a:	367000ef          	jal	1370 <exit>

000000000000080e <test_write_increments>:
{
     80e:	7119                	addi	sp,sp,-128
     810:	fc86                	sd	ra,120(sp)
     812:	f8a2                	sd	s0,112(sp)
     814:	0100                	addi	s0,sp,128
  ASSERT(diskstat(&before) == 0, "diskstat(&before) succeeds");
     816:	fb840513          	addi	a0,s0,-72
     81a:	45b000ef          	jal	1474 <diskstat>
     81e:	e159                	bnez	a0,8a4 <test_write_increments+0x96>
  write_blocks("ds_write.tmp", 12, 'W');
     820:	05700613          	li	a2,87
     824:	45b1                	li	a1,12
     826:	00002517          	auipc	a0,0x2
     82a:	85a50513          	addi	a0,a0,-1958 # 2080 <malloc+0x786>
     82e:	bb1ff0ef          	jal	3de <write_blocks>
  sync();
     832:	3df000ef          	jal	1410 <sync>
  ASSERT(diskstat(&after) == 0, "diskstat(&after) succeeds");
     836:	f8040513          	addi	a0,s0,-128
     83a:	43b000ef          	jal	1474 <diskstat>
     83e:	e551                	bnez	a0,8ca <test_write_increments+0xbc>
  print_disk_stats("After writes: ", &after);
     840:	f8040593          	addi	a1,s0,-128
     844:	00002517          	auipc	a0,0x2
     848:	84c50513          	addi	a0,a0,-1972 # 2090 <malloc+0x796>
     84c:	fb4ff0ef          	jal	0 <print_disk_stats>
  ASSERT(after.write_ops >= before.write_ops + 12,
     850:	f8843783          	ld	a5,-120(s0)
     854:	fc043703          	ld	a4,-64(s0)
     858:	00c70693          	addi	a3,a4,12
     85c:	08d7ea63          	bltu	a5,a3,8f0 <test_write_increments+0xe2>
  uint64 d_ops = after.write_ops - before.write_ops;
     860:	8f99                	sub	a5,a5,a4
  ASSERT((after.sectors_written - before.sectors_written) == d_ops * (BSIZE / 512),
     862:	f9843703          	ld	a4,-104(s0)
     866:	fd043683          	ld	a3,-48(s0)
     86a:	8f15                	sub	a4,a4,a3
     86c:	00179693          	slli	a3,a5,0x1
     870:	0ad71363          	bne	a4,a3,916 <test_write_increments+0x108>
  ASSERT((after.bytes_written - before.bytes_written) == d_ops * BSIZE,
     874:	fa843703          	ld	a4,-88(s0)
     878:	fe043683          	ld	a3,-32(s0)
     87c:	8f15                	sub	a4,a4,a3
     87e:	07aa                	slli	a5,a5,0xa
     880:	0af71e63          	bne	a4,a5,93c <test_write_increments+0x12e>
  unlink("ds_write.tmp");
     884:	00001517          	auipc	a0,0x1
     888:	7fc50513          	addi	a0,a0,2044 # 2080 <malloc+0x786>
     88c:	335000ef          	jal	13c0 <unlink>
  printf("[TC-003] PASS: Write ops, sectors written, and bytes written incremented on disk writes.\n");
     890:	00002517          	auipc	a0,0x2
     894:	8a050513          	addi	a0,a0,-1888 # 2130 <malloc+0x836>
     898:	7ab000ef          	jal	1842 <printf>
}
     89c:	70e6                	ld	ra,120(sp)
     89e:	7446                	ld	s0,112(sp)
     8a0:	6109                	addi	sp,sp,128
     8a2:	8082                	ret
  ASSERT(diskstat(&before) == 0, "diskstat(&before) succeeds");
     8a4:	08c00693          	li	a3,140
     8a8:	00001617          	auipc	a2,0x1
     8ac:	1d060613          	addi	a2,a2,464 # 1a78 <malloc+0x17e>
     8b0:	00001597          	auipc	a1,0x1
     8b4:	69058593          	addi	a1,a1,1680 # 1f40 <malloc+0x646>
     8b8:	00001517          	auipc	a0,0x1
     8bc:	1f050513          	addi	a0,a0,496 # 1aa8 <malloc+0x1ae>
     8c0:	783000ef          	jal	1842 <printf>
     8c4:	4505                	li	a0,1
     8c6:	2ab000ef          	jal	1370 <exit>
  ASSERT(diskstat(&after) == 0, "diskstat(&after) succeeds");
     8ca:	09100693          	li	a3,145
     8ce:	00001617          	auipc	a2,0x1
     8d2:	1aa60613          	addi	a2,a2,426 # 1a78 <malloc+0x17e>
     8d6:	00001597          	auipc	a1,0x1
     8da:	68a58593          	addi	a1,a1,1674 # 1f60 <malloc+0x666>
     8de:	00001517          	auipc	a0,0x1
     8e2:	1ca50513          	addi	a0,a0,458 # 1aa8 <malloc+0x1ae>
     8e6:	75d000ef          	jal	1842 <printf>
     8ea:	4505                	li	a0,1
     8ec:	285000ef          	jal	1370 <exit>
  ASSERT(after.write_ops >= before.write_ops + 12,
     8f0:	09400693          	li	a3,148
     8f4:	00001617          	auipc	a2,0x1
     8f8:	18460613          	addi	a2,a2,388 # 1a78 <malloc+0x17e>
     8fc:	00001597          	auipc	a1,0x1
     900:	7a458593          	addi	a1,a1,1956 # 20a0 <malloc+0x7a6>
     904:	00001517          	auipc	a0,0x1
     908:	1a450513          	addi	a0,a0,420 # 1aa8 <malloc+0x1ae>
     90c:	737000ef          	jal	1842 <printf>
     910:	4505                	li	a0,1
     912:	25f000ef          	jal	1370 <exit>
  ASSERT((after.sectors_written - before.sectors_written) == d_ops * (BSIZE / 512),
     916:	09700693          	li	a3,151
     91a:	00001617          	auipc	a2,0x1
     91e:	15e60613          	addi	a2,a2,350 # 1a78 <malloc+0x17e>
     922:	00001597          	auipc	a1,0x1
     926:	7ae58593          	addi	a1,a1,1966 # 20d0 <malloc+0x7d6>
     92a:	00001517          	auipc	a0,0x1
     92e:	17e50513          	addi	a0,a0,382 # 1aa8 <malloc+0x1ae>
     932:	711000ef          	jal	1842 <printf>
     936:	4505                	li	a0,1
     938:	239000ef          	jal	1370 <exit>
  ASSERT((after.bytes_written - before.bytes_written) == d_ops * BSIZE,
     93c:	09900693          	li	a3,153
     940:	00001617          	auipc	a2,0x1
     944:	13860613          	addi	a2,a2,312 # 1a78 <malloc+0x17e>
     948:	00001597          	auipc	a1,0x1
     94c:	7b858593          	addi	a1,a1,1976 # 2100 <malloc+0x806>
     950:	00001517          	auipc	a0,0x1
     954:	15850513          	addi	a0,a0,344 # 1aa8 <malloc+0x1ae>
     958:	6eb000ef          	jal	1842 <printf>
     95c:	4505                	li	a0,1
     95e:	213000ef          	jal	1370 <exit>

0000000000000962 <test_proportionality_invariants>:
{
     962:	715d                	addi	sp,sp,-80
     964:	e486                	sd	ra,72(sp)
     966:	e0a2                	sd	s0,64(sp)
     968:	0880                	addi	s0,sp,80
  ASSERT(diskstat(&st) == 0, "diskstat(&st) succeeds");
     96a:	fb840513          	addi	a0,s0,-72
     96e:	307000ef          	jal	1474 <diskstat>
     972:	e50d                	bnez	a0,99c <test_proportionality_invariants+0x3a>
  ASSERT(st.read_ops > 0 && st.write_ops > 0, "both read_ops and write_ops > 0");
     974:	fb843783          	ld	a5,-72(s0)
     978:	c7a9                	beqz	a5,9c2 <test_proportionality_invariants+0x60>
     97a:	fc043783          	ld	a5,-64(s0)
     97e:	c3b1                	beqz	a5,9c2 <test_proportionality_invariants+0x60>
  assert_invariants(&st);
     980:	fb840513          	addi	a0,s0,-72
     984:	eaeff0ef          	jal	32 <assert_invariants>
  printf("[TC-004] PASS: Sector (2x) and byte (1024x) proportionality invariants verified.\n");
     988:	00002517          	auipc	a0,0x2
     98c:	84050513          	addi	a0,a0,-1984 # 21c8 <malloc+0x8ce>
     990:	6b3000ef          	jal	1842 <printf>
}
     994:	60a6                	ld	ra,72(sp)
     996:	6406                	ld	s0,64(sp)
     998:	6161                	addi	sp,sp,80
     99a:	8082                	ret
  ASSERT(diskstat(&st) == 0, "diskstat(&st) succeeds");
     99c:	0a400693          	li	a3,164
     9a0:	00001617          	auipc	a2,0x1
     9a4:	0d860613          	addi	a2,a2,216 # 1a78 <malloc+0x17e>
     9a8:	00001597          	auipc	a1,0x1
     9ac:	7e858593          	addi	a1,a1,2024 # 2190 <malloc+0x896>
     9b0:	00001517          	auipc	a0,0x1
     9b4:	0f850513          	addi	a0,a0,248 # 1aa8 <malloc+0x1ae>
     9b8:	68b000ef          	jal	1842 <printf>
     9bc:	4505                	li	a0,1
     9be:	1b3000ef          	jal	1370 <exit>
  ASSERT(st.read_ops > 0 && st.write_ops > 0, "both read_ops and write_ops > 0");
     9c2:	0a500693          	li	a3,165
     9c6:	00001617          	auipc	a2,0x1
     9ca:	0b260613          	addi	a2,a2,178 # 1a78 <malloc+0x17e>
     9ce:	00001597          	auipc	a1,0x1
     9d2:	7da58593          	addi	a1,a1,2010 # 21a8 <malloc+0x8ae>
     9d6:	00001517          	auipc	a0,0x1
     9da:	0d250513          	addi	a0,a0,210 # 1aa8 <malloc+0x1ae>
     9de:	665000ef          	jal	1842 <printf>
     9e2:	4505                	li	a0,1
     9e4:	18d000ef          	jal	1370 <exit>

00000000000009e8 <test_monotonic_counters>:
{
     9e8:	7155                	addi	sp,sp,-208
     9ea:	e586                	sd	ra,200(sp)
     9ec:	e1a2                	sd	s0,192(sp)
     9ee:	fd26                	sd	s1,184(sp)
     9f0:	0980                	addi	s0,sp,208
  ASSERT(diskstat(&s0) == 0, "snapshot s0 succeeds");
     9f2:	fa840513          	addi	a0,s0,-88
     9f6:	27f000ef          	jal	1474 <diskstat>
     9fa:	e959                	bnez	a0,a90 <test_monotonic_counters+0xa8>
  pause(5);
     9fc:	4515                	li	a0,5
     9fe:	203000ef          	jal	1400 <pause>
  ASSERT(diskstat(&s1) == 0, "snapshot s1 after idle pause succeeds");
     a02:	f7040513          	addi	a0,s0,-144
     a06:	26f000ef          	jal	1474 <diskstat>
     a0a:	e555                	bnez	a0,ab6 <test_monotonic_counters+0xce>
  assert_monotonic(&s0, &s1);
     a0c:	f7040493          	addi	s1,s0,-144
     a10:	85a6                	mv	a1,s1
     a12:	fa840513          	addi	a0,s0,-88
     a16:	eecff0ef          	jal	102 <assert_monotonic>
  assert_invariants(&s1);
     a1a:	8526                	mv	a0,s1
     a1c:	e16ff0ef          	jal	32 <assert_invariants>
  write_blocks("ds_mono.tmp", 4, 'M');
     a20:	04d00613          	li	a2,77
     a24:	4591                	li	a1,4
     a26:	00002517          	auipc	a0,0x2
     a2a:	83a50513          	addi	a0,a0,-1990 # 2260 <malloc+0x966>
     a2e:	9b1ff0ef          	jal	3de <write_blocks>
  read_blocks("ds_mono.tmp", 4);
     a32:	4591                	li	a1,4
     a34:	00002517          	auipc	a0,0x2
     a38:	82c50513          	addi	a0,a0,-2004 # 2260 <malloc+0x966>
     a3c:	a6dff0ef          	jal	4a8 <read_blocks>
  unlink("ds_mono.tmp");
     a40:	00002517          	auipc	a0,0x2
     a44:	82050513          	addi	a0,a0,-2016 # 2260 <malloc+0x966>
     a48:	179000ef          	jal	13c0 <unlink>
  sync();
     a4c:	1c5000ef          	jal	1410 <sync>
  ASSERT(diskstat(&s2) == 0, "snapshot s2 after I/O succeeds");
     a50:	f3840513          	addi	a0,s0,-200
     a54:	221000ef          	jal	1474 <diskstat>
     a58:	e151                	bnez	a0,adc <test_monotonic_counters+0xf4>
  assert_monotonic(&s1, &s2);
     a5a:	f3840493          	addi	s1,s0,-200
     a5e:	85a6                	mv	a1,s1
     a60:	f7040513          	addi	a0,s0,-144
     a64:	e9eff0ef          	jal	102 <assert_monotonic>
  assert_invariants(&s2);
     a68:	8526                	mv	a0,s1
     a6a:	dc8ff0ef          	jal	32 <assert_invariants>
  ASSERT(s2.write_ops > s1.write_ops, "write_ops advanced after disk writes");
     a6e:	f4043703          	ld	a4,-192(s0)
     a72:	f7843783          	ld	a5,-136(s0)
     a76:	08e7f663          	bgeu	a5,a4,b02 <test_monotonic_counters+0x11a>
  printf("[TC-005] PASS: Monotonic non-decreasing counter behavior verified.\n");
     a7a:	00002517          	auipc	a0,0x2
     a7e:	83e50513          	addi	a0,a0,-1986 # 22b8 <malloc+0x9be>
     a82:	5c1000ef          	jal	1842 <printf>
}
     a86:	60ae                	ld	ra,200(sp)
     a88:	640e                	ld	s0,192(sp)
     a8a:	74ea                	ld	s1,184(sp)
     a8c:	6169                	addi	sp,sp,208
     a8e:	8082                	ret
  ASSERT(diskstat(&s0) == 0, "snapshot s0 succeeds");
     a90:	0ae00693          	li	a3,174
     a94:	00001617          	auipc	a2,0x1
     a98:	fe460613          	addi	a2,a2,-28 # 1a78 <malloc+0x17e>
     a9c:	00001597          	auipc	a1,0x1
     aa0:	78458593          	addi	a1,a1,1924 # 2220 <malloc+0x926>
     aa4:	00001517          	auipc	a0,0x1
     aa8:	00450513          	addi	a0,a0,4 # 1aa8 <malloc+0x1ae>
     aac:	597000ef          	jal	1842 <printf>
     ab0:	4505                	li	a0,1
     ab2:	0bf000ef          	jal	1370 <exit>
  ASSERT(diskstat(&s1) == 0, "snapshot s1 after idle pause succeeds");
     ab6:	0b100693          	li	a3,177
     aba:	00001617          	auipc	a2,0x1
     abe:	fbe60613          	addi	a2,a2,-66 # 1a78 <malloc+0x17e>
     ac2:	00001597          	auipc	a1,0x1
     ac6:	77658593          	addi	a1,a1,1910 # 2238 <malloc+0x93e>
     aca:	00001517          	auipc	a0,0x1
     ace:	fde50513          	addi	a0,a0,-34 # 1aa8 <malloc+0x1ae>
     ad2:	571000ef          	jal	1842 <printf>
     ad6:	4505                	li	a0,1
     ad8:	099000ef          	jal	1370 <exit>
  ASSERT(diskstat(&s2) == 0, "snapshot s2 after I/O succeeds");
     adc:	0ba00693          	li	a3,186
     ae0:	00001617          	auipc	a2,0x1
     ae4:	f9860613          	addi	a2,a2,-104 # 1a78 <malloc+0x17e>
     ae8:	00001597          	auipc	a1,0x1
     aec:	78858593          	addi	a1,a1,1928 # 2270 <malloc+0x976>
     af0:	00001517          	auipc	a0,0x1
     af4:	fb850513          	addi	a0,a0,-72 # 1aa8 <malloc+0x1ae>
     af8:	54b000ef          	jal	1842 <printf>
     afc:	4505                	li	a0,1
     afe:	073000ef          	jal	1370 <exit>
  ASSERT(s2.write_ops > s1.write_ops, "write_ops advanced after disk writes");
     b02:	0bd00693          	li	a3,189
     b06:	00001617          	auipc	a2,0x1
     b0a:	f7260613          	addi	a2,a2,-142 # 1a78 <malloc+0x17e>
     b0e:	00001597          	auipc	a1,0x1
     b12:	78258593          	addi	a1,a1,1922 # 2290 <malloc+0x996>
     b16:	00001517          	auipc	a0,0x1
     b1a:	f9250513          	addi	a0,a0,-110 # 1aa8 <malloc+0x1ae>
     b1e:	525000ef          	jal	1842 <printf>
     b22:	4505                	li	a0,1
     b24:	04d000ef          	jal	1370 <exit>

0000000000000b28 <test_io_error_baseline>:
{
     b28:	7119                	addi	sp,sp,-128
     b2a:	fc86                	sd	ra,120(sp)
     b2c:	f8a2                	sd	s0,112(sp)
     b2e:	0100                	addi	s0,sp,128
  ASSERT(diskstat(&st1) == 0, "diskstat(&st1) succeeds");
     b30:	fb840513          	addi	a0,s0,-72
     b34:	141000ef          	jal	1474 <diskstat>
     b38:	ed21                	bnez	a0,b90 <test_io_error_baseline+0x68>
  ASSERT(st1.io_errors == 0, "io_errors == 0 before I/O");
     b3a:	fe843783          	ld	a5,-24(s0)
     b3e:	efa5                	bnez	a5,bb6 <test_io_error_baseline+0x8e>
  write_blocks("ds_err.tmp", 8, 'E');
     b40:	04500613          	li	a2,69
     b44:	45a1                	li	a1,8
     b46:	00001517          	auipc	a0,0x1
     b4a:	7f250513          	addi	a0,a0,2034 # 2338 <malloc+0xa3e>
     b4e:	891ff0ef          	jal	3de <write_blocks>
  read_blocks("ds_err.tmp", 8);
     b52:	45a1                	li	a1,8
     b54:	00001517          	auipc	a0,0x1
     b58:	7e450513          	addi	a0,a0,2020 # 2338 <malloc+0xa3e>
     b5c:	94dff0ef          	jal	4a8 <read_blocks>
  unlink("ds_err.tmp");
     b60:	00001517          	auipc	a0,0x1
     b64:	7d850513          	addi	a0,a0,2008 # 2338 <malloc+0xa3e>
     b68:	059000ef          	jal	13c0 <unlink>
  ASSERT(diskstat(&st2) == 0, "diskstat(&st2) succeeds");
     b6c:	f8040513          	addi	a0,s0,-128
     b70:	105000ef          	jal	1474 <diskstat>
     b74:	e525                	bnez	a0,bdc <test_io_error_baseline+0xb4>
  ASSERT(st2.io_errors == 0, "io_errors == 0 after healthy Virtio I/O");
     b76:	fb043783          	ld	a5,-80(s0)
     b7a:	e7c1                	bnez	a5,c02 <test_io_error_baseline+0xda>
  printf("[TC-006] PASS: Device io_errors counter baseline (0) and error accounting verified.\n");
     b7c:	00002517          	auipc	a0,0x2
     b80:	80c50513          	addi	a0,a0,-2036 # 2388 <malloc+0xa8e>
     b84:	4bf000ef          	jal	1842 <printf>
}
     b88:	70e6                	ld	ra,120(sp)
     b8a:	7446                	ld	s0,112(sp)
     b8c:	6109                	addi	sp,sp,128
     b8e:	8082                	ret
  ASSERT(diskstat(&st1) == 0, "diskstat(&st1) succeeds");
     b90:	0c600693          	li	a3,198
     b94:	00001617          	auipc	a2,0x1
     b98:	ee460613          	addi	a2,a2,-284 # 1a78 <malloc+0x17e>
     b9c:	00001597          	auipc	a1,0x1
     ba0:	76458593          	addi	a1,a1,1892 # 2300 <malloc+0xa06>
     ba4:	00001517          	auipc	a0,0x1
     ba8:	f0450513          	addi	a0,a0,-252 # 1aa8 <malloc+0x1ae>
     bac:	497000ef          	jal	1842 <printf>
     bb0:	4505                	li	a0,1
     bb2:	7be000ef          	jal	1370 <exit>
  ASSERT(st1.io_errors == 0, "io_errors == 0 before I/O");
     bb6:	0c700693          	li	a3,199
     bba:	00001617          	auipc	a2,0x1
     bbe:	ebe60613          	addi	a2,a2,-322 # 1a78 <malloc+0x17e>
     bc2:	00001597          	auipc	a1,0x1
     bc6:	75658593          	addi	a1,a1,1878 # 2318 <malloc+0xa1e>
     bca:	00001517          	auipc	a0,0x1
     bce:	ede50513          	addi	a0,a0,-290 # 1aa8 <malloc+0x1ae>
     bd2:	471000ef          	jal	1842 <printf>
     bd6:	4505                	li	a0,1
     bd8:	798000ef          	jal	1370 <exit>
  ASSERT(diskstat(&st2) == 0, "diskstat(&st2) succeeds");
     bdc:	0cd00693          	li	a3,205
     be0:	00001617          	auipc	a2,0x1
     be4:	e9860613          	addi	a2,a2,-360 # 1a78 <malloc+0x17e>
     be8:	00001597          	auipc	a1,0x1
     bec:	76058593          	addi	a1,a1,1888 # 2348 <malloc+0xa4e>
     bf0:	00001517          	auipc	a0,0x1
     bf4:	eb850513          	addi	a0,a0,-328 # 1aa8 <malloc+0x1ae>
     bf8:	44b000ef          	jal	1842 <printf>
     bfc:	4505                	li	a0,1
     bfe:	772000ef          	jal	1370 <exit>
  ASSERT(st2.io_errors == 0, "io_errors == 0 after healthy Virtio I/O");
     c02:	0ce00693          	li	a3,206
     c06:	00001617          	auipc	a2,0x1
     c0a:	e7260613          	addi	a2,a2,-398 # 1a78 <malloc+0x17e>
     c0e:	00001597          	auipc	a1,0x1
     c12:	75258593          	addi	a1,a1,1874 # 2360 <malloc+0xa66>
     c16:	00001517          	auipc	a0,0x1
     c1a:	e9250513          	addi	a0,a0,-366 # 1aa8 <malloc+0x1ae>
     c1e:	425000ef          	jal	1842 <printf>
     c22:	4505                	li	a0,1
     c24:	74c000ef          	jal	1370 <exit>

0000000000000c28 <test_concurrent_io_and_snapshots>:
{
     c28:	7169                	addi	sp,sp,-304
     c2a:	f606                	sd	ra,296(sp)
     c2c:	f222                	sd	s0,288(sp)
     c2e:	ee26                	sd	s1,280(sp)
     c30:	ea4a                	sd	s2,272(sp)
     c32:	e64e                	sd	s3,264(sp)
     c34:	1a00                	addi	s0,sp,304
  ASSERT(diskstat(&before) == 0, "diskstat(&before) succeeds");
     c36:	f9840513          	addi	a0,s0,-104
     c3a:	03b000ef          	jal	1474 <diskstat>
     c3e:	12051e63          	bnez	a0,d7a <test_concurrent_io_and_snapshots+0x152>
     c42:	84aa                	mv	s1,a0
  prev = before;
     c44:	f9843783          	ld	a5,-104(s0)
     c48:	f6f43023          	sd	a5,-160(s0)
     c4c:	fa043783          	ld	a5,-96(s0)
     c50:	f6f43423          	sd	a5,-152(s0)
     c54:	fa843783          	ld	a5,-88(s0)
     c58:	f6f43823          	sd	a5,-144(s0)
     c5c:	fb043783          	ld	a5,-80(s0)
     c60:	f6f43c23          	sd	a5,-136(s0)
     c64:	fb843783          	ld	a5,-72(s0)
     c68:	f8f43023          	sd	a5,-128(s0)
     c6c:	fc043783          	ld	a5,-64(s0)
     c70:	f8f43423          	sd	a5,-120(s0)
     c74:	fc843783          	ld	a5,-56(s0)
     c78:	f8f43823          	sd	a5,-112(s0)
  const char *names[3] = {"ds_c0.tmp", "ds_c1.tmp", "ds_c2.tmp"};
     c7c:	00001797          	auipc	a5,0x1
     c80:	76478793          	addi	a5,a5,1892 # 23e0 <malloc+0xae6>
     c84:	ecf43c23          	sd	a5,-296(s0)
     c88:	00001797          	auipc	a5,0x1
     c8c:	76878793          	addi	a5,a5,1896 # 23f0 <malloc+0xaf6>
     c90:	eef43023          	sd	a5,-288(s0)
     c94:	00001797          	auipc	a5,0x1
     c98:	76c78793          	addi	a5,a5,1900 # 2400 <malloc+0xb06>
     c9c:	eef43423          	sd	a5,-280(s0)
  for (int i = 0; i < 3; i++) {
     ca0:	490d                	li	s2,3
    int pid = fork();
     ca2:	6c6000ef          	jal	1368 <fork>
    ASSERT(pid >= 0, "fork diskstat worker");
     ca6:	0e054d63          	bltz	a0,da0 <test_concurrent_io_and_snapshots+0x178>
    if (pid == 0) {
     caa:	10050e63          	beqz	a0,dc6 <test_concurrent_io_and_snapshots+0x19e>
  for (int i = 0; i < 3; i++) {
     cae:	2485                	addiw	s1,s1,1
     cb0:	ff2499e3          	bne	s1,s2,ca2 <test_concurrent_io_and_snapshots+0x7a>
     cb4:	4979                	li	s2,30
    ASSERT(diskstat(&snap) == 0, "concurrent diskstat poll succeeds");
     cb6:	f2840493          	addi	s1,s0,-216
    assert_monotonic(&prev, &snap);
     cba:	f6040993          	addi	s3,s0,-160
    ASSERT(diskstat(&snap) == 0, "concurrent diskstat poll succeeds");
     cbe:	8526                	mv	a0,s1
     cc0:	7b4000ef          	jal	1474 <diskstat>
     cc4:	12051a63          	bnez	a0,df8 <test_concurrent_io_and_snapshots+0x1d0>
    assert_invariants(&snap);
     cc8:	8526                	mv	a0,s1
     cca:	b68ff0ef          	jal	32 <assert_invariants>
    assert_monotonic(&prev, &snap);
     cce:	85a6                	mv	a1,s1
     cd0:	854e                	mv	a0,s3
     cd2:	c30ff0ef          	jal	102 <assert_monotonic>
    prev = snap;
     cd6:	f2843783          	ld	a5,-216(s0)
     cda:	f6f43023          	sd	a5,-160(s0)
     cde:	f3043783          	ld	a5,-208(s0)
     ce2:	f6f43423          	sd	a5,-152(s0)
     ce6:	f3843783          	ld	a5,-200(s0)
     cea:	f6f43823          	sd	a5,-144(s0)
     cee:	f4043783          	ld	a5,-192(s0)
     cf2:	f6f43c23          	sd	a5,-136(s0)
     cf6:	f4843783          	ld	a5,-184(s0)
     cfa:	f8f43023          	sd	a5,-128(s0)
     cfe:	f5043783          	ld	a5,-176(s0)
     d02:	f8f43423          	sd	a5,-120(s0)
     d06:	f5843783          	ld	a5,-168(s0)
     d0a:	f8f43823          	sd	a5,-112(s0)
  for (int k = 0; k < 30; k++) {
     d0e:	397d                	addiw	s2,s2,-1
     d10:	fa0917e3          	bnez	s2,cbe <test_concurrent_io_and_snapshots+0x96>
     d14:	448d                	li	s1,3
    int pid = wait(&status);
     d16:	ed440913          	addi	s2,s0,-300
    int status = 0;
     d1a:	ec042a23          	sw	zero,-300(s0)
    int pid = wait(&status);
     d1e:	854a                	mv	a0,s2
     d20:	658000ef          	jal	1378 <wait>
    ASSERT(pid > 0 && status == 0, "worker exited cleanly");
     d24:	0ea05d63          	blez	a0,e1e <test_concurrent_io_and_snapshots+0x1f6>
     d28:	ed442783          	lw	a5,-300(s0)
     d2c:	0e079963          	bnez	a5,e1e <test_concurrent_io_and_snapshots+0x1f6>
  for (int i = 0; i < 3; i++) {
     d30:	34fd                	addiw	s1,s1,-1
     d32:	f4e5                	bnez	s1,d1a <test_concurrent_io_and_snapshots+0xf2>
  ASSERT(diskstat(&after) == 0, "diskstat(&after) succeeds");
     d34:	ef040513          	addi	a0,s0,-272
     d38:	73c000ef          	jal	1474 <diskstat>
     d3c:	10051463          	bnez	a0,e44 <test_concurrent_io_and_snapshots+0x21c>
  assert_invariants(&after);
     d40:	ef040493          	addi	s1,s0,-272
     d44:	8526                	mv	a0,s1
     d46:	aecff0ef          	jal	32 <assert_invariants>
  assert_monotonic(&prev, &after);
     d4a:	85a6                	mv	a1,s1
     d4c:	f6040513          	addi	a0,s0,-160
     d50:	bb2ff0ef          	jal	102 <assert_monotonic>
  ASSERT(after.write_ops > before.write_ops, "concurrent I/O increased write_ops");
     d54:	ef843703          	ld	a4,-264(s0)
     d58:	fa043783          	ld	a5,-96(s0)
     d5c:	10e7f763          	bgeu	a5,a4,e6a <test_concurrent_io_and_snapshots+0x242>
  printf("[TC-007] PASS: Concurrent multi-process disk I/O and atomic snapshot consistency verified.\n");
     d60:	00001517          	auipc	a0,0x1
     d64:	73050513          	addi	a0,a0,1840 # 2490 <malloc+0xb96>
     d68:	2db000ef          	jal	1842 <printf>
}
     d6c:	70b2                	ld	ra,296(sp)
     d6e:	7412                	ld	s0,288(sp)
     d70:	64f2                	ld	s1,280(sp)
     d72:	6952                	ld	s2,272(sp)
     d74:	69b2                	ld	s3,264(sp)
     d76:	6155                	addi	sp,sp,304
     d78:	8082                	ret
  ASSERT(diskstat(&before) == 0, "diskstat(&before) succeeds");
     d7a:	0d600693          	li	a3,214
     d7e:	00001617          	auipc	a2,0x1
     d82:	cfa60613          	addi	a2,a2,-774 # 1a78 <malloc+0x17e>
     d86:	00001597          	auipc	a1,0x1
     d8a:	1ba58593          	addi	a1,a1,442 # 1f40 <malloc+0x646>
     d8e:	00001517          	auipc	a0,0x1
     d92:	d1a50513          	addi	a0,a0,-742 # 1aa8 <malloc+0x1ae>
     d96:	2ad000ef          	jal	1842 <printf>
     d9a:	4505                	li	a0,1
     d9c:	5d4000ef          	jal	1370 <exit>
    ASSERT(pid >= 0, "fork diskstat worker");
     da0:	0dc00693          	li	a3,220
     da4:	00001617          	auipc	a2,0x1
     da8:	cd460613          	addi	a2,a2,-812 # 1a78 <malloc+0x17e>
     dac:	00001597          	auipc	a1,0x1
     db0:	66458593          	addi	a1,a1,1636 # 2410 <malloc+0xb16>
     db4:	00001517          	auipc	a0,0x1
     db8:	cf450513          	addi	a0,a0,-780 # 1aa8 <malloc+0x1ae>
     dbc:	287000ef          	jal	1842 <printf>
     dc0:	4505                	li	a0,1
     dc2:	5ae000ef          	jal	1370 <exit>
      write_blocks(names[i], 8, (char)('A' + i));
     dc6:	00349793          	slli	a5,s1,0x3
     dca:	fd078793          	addi	a5,a5,-48
     dce:	97a2                	add	a5,a5,s0
     dd0:	f087b903          	ld	s2,-248(a5)
     dd4:	0414861b          	addiw	a2,s1,65
     dd8:	0ff67613          	zext.b	a2,a2
     ddc:	45a1                	li	a1,8
     dde:	854a                	mv	a0,s2
     de0:	dfeff0ef          	jal	3de <write_blocks>
      read_blocks(names[i], 8);
     de4:	45a1                	li	a1,8
     de6:	854a                	mv	a0,s2
     de8:	ec0ff0ef          	jal	4a8 <read_blocks>
      unlink(names[i]);
     dec:	854a                	mv	a0,s2
     dee:	5d2000ef          	jal	13c0 <unlink>
      exit(0);
     df2:	4501                	li	a0,0
     df4:	57c000ef          	jal	1370 <exit>
    ASSERT(diskstat(&snap) == 0, "concurrent diskstat poll succeeds");
     df8:	0e600693          	li	a3,230
     dfc:	00001617          	auipc	a2,0x1
     e00:	c7c60613          	addi	a2,a2,-900 # 1a78 <malloc+0x17e>
     e04:	00001597          	auipc	a1,0x1
     e08:	62458593          	addi	a1,a1,1572 # 2428 <malloc+0xb2e>
     e0c:	00001517          	auipc	a0,0x1
     e10:	c9c50513          	addi	a0,a0,-868 # 1aa8 <malloc+0x1ae>
     e14:	22f000ef          	jal	1842 <printf>
     e18:	4505                	li	a0,1
     e1a:	556000ef          	jal	1370 <exit>
    ASSERT(pid > 0 && status == 0, "worker exited cleanly");
     e1e:	0ef00693          	li	a3,239
     e22:	00001617          	auipc	a2,0x1
     e26:	c5660613          	addi	a2,a2,-938 # 1a78 <malloc+0x17e>
     e2a:	00001597          	auipc	a1,0x1
     e2e:	62658593          	addi	a1,a1,1574 # 2450 <malloc+0xb56>
     e32:	00001517          	auipc	a0,0x1
     e36:	c7650513          	addi	a0,a0,-906 # 1aa8 <malloc+0x1ae>
     e3a:	209000ef          	jal	1842 <printf>
     e3e:	4505                	li	a0,1
     e40:	530000ef          	jal	1370 <exit>
  ASSERT(diskstat(&after) == 0, "diskstat(&after) succeeds");
     e44:	0f200693          	li	a3,242
     e48:	00001617          	auipc	a2,0x1
     e4c:	c3060613          	addi	a2,a2,-976 # 1a78 <malloc+0x17e>
     e50:	00001597          	auipc	a1,0x1
     e54:	11058593          	addi	a1,a1,272 # 1f60 <malloc+0x666>
     e58:	00001517          	auipc	a0,0x1
     e5c:	c5050513          	addi	a0,a0,-944 # 1aa8 <malloc+0x1ae>
     e60:	1e3000ef          	jal	1842 <printf>
     e64:	4505                	li	a0,1
     e66:	50a000ef          	jal	1370 <exit>
  ASSERT(after.write_ops > before.write_ops, "concurrent I/O increased write_ops");
     e6a:	0f500693          	li	a3,245
     e6e:	00001617          	auipc	a2,0x1
     e72:	c0a60613          	addi	a2,a2,-1014 # 1a78 <malloc+0x17e>
     e76:	00001597          	auipc	a1,0x1
     e7a:	5f258593          	addi	a1,a1,1522 # 2468 <malloc+0xb6e>
     e7e:	00001517          	auipc	a0,0x1
     e82:	c2a50513          	addi	a0,a0,-982 # 1aa8 <malloc+0x1ae>
     e86:	1bd000ef          	jal	1842 <printf>
     e8a:	4505                	li	a0,1
     e8c:	4e4000ef          	jal	1370 <exit>

0000000000000e90 <test_null_pointer>:
{
     e90:	715d                	addi	sp,sp,-80
     e92:	e486                	sd	ra,72(sp)
     e94:	e0a2                	sd	s0,64(sp)
     e96:	0880                	addi	s0,sp,80
  int rc = diskstat((struct disk_stats *)0);
     e98:	4501                	li	a0,0
     e9a:	5da000ef          	jal	1474 <diskstat>
  ASSERT(rc == -1, "diskstat(0) returns -1");
     e9e:	57fd                	li	a5,-1
     ea0:	02f51163          	bne	a0,a5,ec2 <test_null_pointer+0x32>
  ASSERT(diskstat(&valid_st) == 0, "valid diskstat(&valid_st) succeeds after NULL test");
     ea4:	fb840513          	addi	a0,s0,-72
     ea8:	5cc000ef          	jal	1474 <diskstat>
     eac:	ed15                	bnez	a0,ee8 <test_null_pointer+0x58>
  printf("[TC-008] PASS: NULL pointer rejected cleanly with -1.\n");
     eae:	00001517          	auipc	a0,0x1
     eb2:	69250513          	addi	a0,a0,1682 # 2540 <malloc+0xc46>
     eb6:	18d000ef          	jal	1842 <printf>
}
     eba:	60a6                	ld	ra,72(sp)
     ebc:	6406                	ld	s0,64(sp)
     ebe:	6161                	addi	sp,sp,80
     ec0:	8082                	ret
  ASSERT(rc == -1, "diskstat(0) returns -1");
     ec2:	0fe00693          	li	a3,254
     ec6:	00001617          	auipc	a2,0x1
     eca:	bb260613          	addi	a2,a2,-1102 # 1a78 <malloc+0x17e>
     ece:	00001597          	auipc	a1,0x1
     ed2:	62258593          	addi	a1,a1,1570 # 24f0 <malloc+0xbf6>
     ed6:	00001517          	auipc	a0,0x1
     eda:	bd250513          	addi	a0,a0,-1070 # 1aa8 <malloc+0x1ae>
     ede:	165000ef          	jal	1842 <printf>
     ee2:	4505                	li	a0,1
     ee4:	48c000ef          	jal	1370 <exit>
  ASSERT(diskstat(&valid_st) == 0, "valid diskstat(&valid_st) succeeds after NULL test");
     ee8:	10100693          	li	a3,257
     eec:	00001617          	auipc	a2,0x1
     ef0:	b8c60613          	addi	a2,a2,-1140 # 1a78 <malloc+0x17e>
     ef4:	00001597          	auipc	a1,0x1
     ef8:	61458593          	addi	a1,a1,1556 # 2508 <malloc+0xc0e>
     efc:	00001517          	auipc	a0,0x1
     f00:	bac50513          	addi	a0,a0,-1108 # 1aa8 <malloc+0x1ae>
     f04:	13f000ef          	jal	1842 <printf>
     f08:	4505                	li	a0,1
     f0a:	466000ef          	jal	1370 <exit>

0000000000000f0e <test_bcache_hit_stability>:

void
test_bcache_hit_stability(void)
{
     f0e:	7119                	addi	sp,sp,-128
     f10:	fc86                	sd	ra,120(sp)
     f12:	f8a2                	sd	s0,112(sp)
     f14:	0100                	addi	s0,sp,128
  struct disk_stats before_hit, after_hit;

  write_blocks("ds_cache.tmp", 1, 'C');
     f16:	04300613          	li	a2,67
     f1a:	4585                	li	a1,1
     f1c:	00001517          	auipc	a0,0x1
     f20:	65c50513          	addi	a0,a0,1628 # 2578 <malloc+0xc7e>
     f24:	cbaff0ef          	jal	3de <write_blocks>
  read_blocks("ds_cache.tmp", 1);
     f28:	4585                	li	a1,1
     f2a:	00001517          	auipc	a0,0x1
     f2e:	64e50513          	addi	a0,a0,1614 # 2578 <malloc+0xc7e>
     f32:	d76ff0ef          	jal	4a8 <read_blocks>

  ASSERT(diskstat(&before_hit) == 0, "diskstat(&before_hit) succeeds");
     f36:	fb840513          	addi	a0,s0,-72
     f3a:	53a000ef          	jal	1474 <diskstat>
     f3e:	e929                	bnez	a0,f90 <test_bcache_hit_stability+0x82>
  read_blocks("ds_cache.tmp", 1);
     f40:	4585                	li	a1,1
     f42:	00001517          	auipc	a0,0x1
     f46:	63650513          	addi	a0,a0,1590 # 2578 <malloc+0xc7e>
     f4a:	d5eff0ef          	jal	4a8 <read_blocks>
  ASSERT(diskstat(&after_hit) == 0, "diskstat(&after_hit) succeeds");
     f4e:	f8040513          	addi	a0,s0,-128
     f52:	522000ef          	jal	1474 <diskstat>
     f56:	e125                	bnez	a0,fb6 <test_bcache_hit_stability+0xa8>

  ASSERT(after_hit.read_ops == before_hit.read_ops,
     f58:	f8043703          	ld	a4,-128(s0)
     f5c:	fb843783          	ld	a5,-72(s0)
     f60:	06f71e63          	bne	a4,a5,fdc <test_bcache_hit_stability+0xce>
         "hot 1-block bcache hit performs 0 Virtio disk reads");
  ASSERT(after_hit.write_ops == before_hit.write_ops,
     f64:	f8843703          	ld	a4,-120(s0)
     f68:	fc043783          	ld	a5,-64(s0)
     f6c:	08f71b63          	bne	a4,a5,1002 <test_bcache_hit_stability+0xf4>
         "hot 1-block bcache hit performs 0 Virtio disk writes");

  unlink("ds_cache.tmp");
     f70:	00001517          	auipc	a0,0x1
     f74:	60850513          	addi	a0,a0,1544 # 2578 <malloc+0xc7e>
     f78:	448000ef          	jal	13c0 <unlink>
  printf("[TC-010] PASS: Buffer cache hits do not inflate Virtio disk read counters.\n");
     f7c:	00001517          	auipc	a0,0x1
     f80:	6bc50513          	addi	a0,a0,1724 # 2638 <malloc+0xd3e>
     f84:	0bf000ef          	jal	1842 <printf>
}
     f88:	70e6                	ld	ra,120(sp)
     f8a:	7446                	ld	s0,112(sp)
     f8c:	6109                	addi	sp,sp,128
     f8e:	8082                	ret
  ASSERT(diskstat(&before_hit) == 0, "diskstat(&before_hit) succeeds");
     f90:	12d00693          	li	a3,301
     f94:	00001617          	auipc	a2,0x1
     f98:	ae460613          	addi	a2,a2,-1308 # 1a78 <malloc+0x17e>
     f9c:	00001597          	auipc	a1,0x1
     fa0:	5ec58593          	addi	a1,a1,1516 # 2588 <malloc+0xc8e>
     fa4:	00001517          	auipc	a0,0x1
     fa8:	b0450513          	addi	a0,a0,-1276 # 1aa8 <malloc+0x1ae>
     fac:	097000ef          	jal	1842 <printf>
     fb0:	4505                	li	a0,1
     fb2:	3be000ef          	jal	1370 <exit>
  ASSERT(diskstat(&after_hit) == 0, "diskstat(&after_hit) succeeds");
     fb6:	12f00693          	li	a3,303
     fba:	00001617          	auipc	a2,0x1
     fbe:	abe60613          	addi	a2,a2,-1346 # 1a78 <malloc+0x17e>
     fc2:	00001597          	auipc	a1,0x1
     fc6:	5e658593          	addi	a1,a1,1510 # 25a8 <malloc+0xcae>
     fca:	00001517          	auipc	a0,0x1
     fce:	ade50513          	addi	a0,a0,-1314 # 1aa8 <malloc+0x1ae>
     fd2:	071000ef          	jal	1842 <printf>
     fd6:	4505                	li	a0,1
     fd8:	398000ef          	jal	1370 <exit>
  ASSERT(after_hit.read_ops == before_hit.read_ops,
     fdc:	13100693          	li	a3,305
     fe0:	00001617          	auipc	a2,0x1
     fe4:	a9860613          	addi	a2,a2,-1384 # 1a78 <malloc+0x17e>
     fe8:	00001597          	auipc	a1,0x1
     fec:	5e058593          	addi	a1,a1,1504 # 25c8 <malloc+0xcce>
     ff0:	00001517          	auipc	a0,0x1
     ff4:	ab850513          	addi	a0,a0,-1352 # 1aa8 <malloc+0x1ae>
     ff8:	04b000ef          	jal	1842 <printf>
     ffc:	4505                	li	a0,1
     ffe:	372000ef          	jal	1370 <exit>
  ASSERT(after_hit.write_ops == before_hit.write_ops,
    1002:	13300693          	li	a3,307
    1006:	00001617          	auipc	a2,0x1
    100a:	a7260613          	addi	a2,a2,-1422 # 1a78 <malloc+0x17e>
    100e:	00001597          	auipc	a1,0x1
    1012:	5f258593          	addi	a1,a1,1522 # 2600 <malloc+0xd06>
    1016:	00001517          	auipc	a0,0x1
    101a:	a9250513          	addi	a0,a0,-1390 # 1aa8 <malloc+0x1ae>
    101e:	025000ef          	jal	1842 <printf>
    1022:	4505                	li	a0,1
    1024:	34c000ef          	jal	1370 <exit>

0000000000001028 <main>:

int
main(int argc, char *argv[])
{
    1028:	715d                	addi	sp,sp,-80
    102a:	e486                	sd	ra,72(sp)
    102c:	e0a2                	sd	s0,64(sp)
    102e:	0880                	addi	s0,sp,80
  printf("=== RUNNING MODULE 7 TEST SUITE (diskstat) ===\n");
    1030:	00001517          	auipc	a0,0x1
    1034:	65850513          	addi	a0,a0,1624 # 2688 <malloc+0xd8e>
    1038:	00b000ef          	jal	1842 <printf>

  test_syscall_wiring();
    103c:	d16ff0ef          	jal	552 <test_syscall_wiring>
  test_baseline_snapshot();
    1040:	d80ff0ef          	jal	5c0 <test_baseline_snapshot>
  test_read_increments();
    1044:	e3cff0ef          	jal	680 <test_read_increments>
  test_write_increments();
    1048:	fc6ff0ef          	jal	80e <test_write_increments>
  test_proportionality_invariants();
    104c:	917ff0ef          	jal	962 <test_proportionality_invariants>
  test_monotonic_counters();
    1050:	999ff0ef          	jal	9e8 <test_monotonic_counters>
  test_io_error_baseline();
    1054:	ad5ff0ef          	jal	b28 <test_io_error_baseline>
  test_concurrent_io_and_snapshots();
    1058:	bd1ff0ef          	jal	c28 <test_concurrent_io_and_snapshots>
  test_null_pointer();
    105c:	e35ff0ef          	jal	e90 <test_null_pointer>
  test_invalid_pointers();
    1060:	9f4ff0ef          	jal	254 <test_invalid_pointers>
  test_bcache_hit_stability();
    1064:	eabff0ef          	jal	f0e <test_bcache_hit_stability>

  struct disk_stats final_st;
  ASSERT(diskstat(&final_st) == 0, "final diskstat(&final_st) succeeds");
    1068:	fb840513          	addi	a0,s0,-72
    106c:	408000ef          	jal	1474 <diskstat>
    1070:	c505                	beqz	a0,1098 <main+0x70>
    1072:	14c00693          	li	a3,332
    1076:	00001617          	auipc	a2,0x1
    107a:	a0260613          	addi	a2,a2,-1534 # 1a78 <malloc+0x17e>
    107e:	00001597          	auipc	a1,0x1
    1082:	63a58593          	addi	a1,a1,1594 # 26b8 <malloc+0xdbe>
    1086:	00001517          	auipc	a0,0x1
    108a:	a2250513          	addi	a0,a0,-1502 # 1aa8 <malloc+0x1ae>
    108e:	7b4000ef          	jal	1842 <printf>
    1092:	4505                	li	a0,1
    1094:	2dc000ef          	jal	1370 <exit>
  print_disk_stats("Final snapshot: ", &final_st);
    1098:	fb840593          	addi	a1,s0,-72
    109c:	00001517          	auipc	a0,0x1
    10a0:	64450513          	addi	a0,a0,1604 # 26e0 <malloc+0xde6>
    10a4:	f5dfe0ef          	jal	0 <print_disk_stats>

  printf("=== ALL MODULE 7 TESTS PASSED ===\n");
    10a8:	00001517          	auipc	a0,0x1
    10ac:	65050513          	addi	a0,a0,1616 # 26f8 <malloc+0xdfe>
    10b0:	792000ef          	jal	1842 <printf>
  exit(0);
    10b4:	4501                	li	a0,0
    10b6:	2ba000ef          	jal	1370 <exit>

00000000000010ba <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    10ba:	1141                	addi	sp,sp,-16
    10bc:	e406                	sd	ra,8(sp)
    10be:	e022                	sd	s0,0(sp)
    10c0:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    10c2:	f67ff0ef          	jal	1028 <main>
  exit(r);
    10c6:	2aa000ef          	jal	1370 <exit>

00000000000010ca <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
    10ca:	1141                	addi	sp,sp,-16
    10cc:	e406                	sd	ra,8(sp)
    10ce:	e022                	sd	s0,0(sp)
    10d0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
    10d2:	87aa                	mv	a5,a0
    10d4:	0585                	addi	a1,a1,1
    10d6:	0785                	addi	a5,a5,1
    10d8:	fff5c703          	lbu	a4,-1(a1)
    10dc:	fee78fa3          	sb	a4,-1(a5)
    10e0:	fb75                	bnez	a4,10d4 <strcpy+0xa>
    ;
  return os;
}
    10e2:	60a2                	ld	ra,8(sp)
    10e4:	6402                	ld	s0,0(sp)
    10e6:	0141                	addi	sp,sp,16
    10e8:	8082                	ret

00000000000010ea <strcmp>:

int
strcmp(const char *p, const char *q)
{
    10ea:	1141                	addi	sp,sp,-16
    10ec:	e406                	sd	ra,8(sp)
    10ee:	e022                	sd	s0,0(sp)
    10f0:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
    10f2:	00054783          	lbu	a5,0(a0)
    10f6:	cb91                	beqz	a5,110a <strcmp+0x20>
    10f8:	0005c703          	lbu	a4,0(a1)
    10fc:	00f71763          	bne	a4,a5,110a <strcmp+0x20>
    p++, q++;
    1100:	0505                	addi	a0,a0,1
    1102:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
    1104:	00054783          	lbu	a5,0(a0)
    1108:	fbe5                	bnez	a5,10f8 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
    110a:	0005c503          	lbu	a0,0(a1)
}
    110e:	40a7853b          	subw	a0,a5,a0
    1112:	60a2                	ld	ra,8(sp)
    1114:	6402                	ld	s0,0(sp)
    1116:	0141                	addi	sp,sp,16
    1118:	8082                	ret

000000000000111a <strlen>:

uint
strlen(const char *s)
{
    111a:	1141                	addi	sp,sp,-16
    111c:	e406                	sd	ra,8(sp)
    111e:	e022                	sd	s0,0(sp)
    1120:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    1122:	00054783          	lbu	a5,0(a0)
    1126:	cf91                	beqz	a5,1142 <strlen+0x28>
    1128:	00150793          	addi	a5,a0,1
    112c:	86be                	mv	a3,a5
    112e:	0785                	addi	a5,a5,1
    1130:	fff7c703          	lbu	a4,-1(a5)
    1134:	ff65                	bnez	a4,112c <strlen+0x12>
    1136:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    113a:	60a2                	ld	ra,8(sp)
    113c:	6402                	ld	s0,0(sp)
    113e:	0141                	addi	sp,sp,16
    1140:	8082                	ret
  for (n = 0; s[n]; n++)
    1142:	4501                	li	a0,0
    1144:	bfdd                	j	113a <strlen+0x20>

0000000000001146 <memset>:

void *
memset(void *dst, int c, uint n)
{
    1146:	1141                	addi	sp,sp,-16
    1148:	e406                	sd	ra,8(sp)
    114a:	e022                	sd	s0,0(sp)
    114c:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    114e:	ca19                	beqz	a2,1164 <memset+0x1e>
    1150:	87aa                	mv	a5,a0
    1152:	1602                	slli	a2,a2,0x20
    1154:	9201                	srli	a2,a2,0x20
    1156:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    115a:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    115e:	0785                	addi	a5,a5,1
    1160:	fee79de3          	bne	a5,a4,115a <memset+0x14>
  }
  return dst;
}
    1164:	60a2                	ld	ra,8(sp)
    1166:	6402                	ld	s0,0(sp)
    1168:	0141                	addi	sp,sp,16
    116a:	8082                	ret

000000000000116c <strchr>:

char *
strchr(const char *s, char c)
{
    116c:	1141                	addi	sp,sp,-16
    116e:	e406                	sd	ra,8(sp)
    1170:	e022                	sd	s0,0(sp)
    1172:	0800                	addi	s0,sp,16
  for (; *s; s++)
    1174:	00054783          	lbu	a5,0(a0)
    1178:	cf81                	beqz	a5,1190 <strchr+0x24>
    if (*s == c)
    117a:	00f58763          	beq	a1,a5,1188 <strchr+0x1c>
  for (; *s; s++)
    117e:	0505                	addi	a0,a0,1
    1180:	00054783          	lbu	a5,0(a0)
    1184:	fbfd                	bnez	a5,117a <strchr+0xe>
      return (char *)s;
  return 0;
    1186:	4501                	li	a0,0
}
    1188:	60a2                	ld	ra,8(sp)
    118a:	6402                	ld	s0,0(sp)
    118c:	0141                	addi	sp,sp,16
    118e:	8082                	ret
  return 0;
    1190:	4501                	li	a0,0
    1192:	bfdd                	j	1188 <strchr+0x1c>

0000000000001194 <gets>:

char *
gets(char *buf, int max)
{
    1194:	711d                	addi	sp,sp,-96
    1196:	ec86                	sd	ra,88(sp)
    1198:	e8a2                	sd	s0,80(sp)
    119a:	e4a6                	sd	s1,72(sp)
    119c:	e0ca                	sd	s2,64(sp)
    119e:	fc4e                	sd	s3,56(sp)
    11a0:	f852                	sd	s4,48(sp)
    11a2:	f456                	sd	s5,40(sp)
    11a4:	f05a                	sd	s6,32(sp)
    11a6:	ec5e                	sd	s7,24(sp)
    11a8:	e862                	sd	s8,16(sp)
    11aa:	1080                	addi	s0,sp,96
    11ac:	8baa                	mv	s7,a0
    11ae:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
    11b0:	892a                	mv	s2,a0
    11b2:	4481                	li	s1,0
    cc = read(0, &c, 1);
    11b4:	faf40b13          	addi	s6,s0,-81
    11b8:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
    11ba:	8c26                	mv	s8,s1
    11bc:	0014899b          	addiw	s3,s1,1
    11c0:	84ce                	mv	s1,s3
    11c2:	0349d463          	bge	s3,s4,11ea <gets+0x56>
    cc = read(0, &c, 1);
    11c6:	8656                	mv	a2,s5
    11c8:	85da                	mv	a1,s6
    11ca:	4501                	li	a0,0
    11cc:	1bc000ef          	jal	1388 <read>
    if (cc < 1)
    11d0:	00a05d63          	blez	a0,11ea <gets+0x56>
      break;
    buf[i++] = c;
    11d4:	faf44783          	lbu	a5,-81(s0)
    11d8:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
    11dc:	0905                	addi	s2,s2,1
    11de:	ff678713          	addi	a4,a5,-10
    11e2:	c319                	beqz	a4,11e8 <gets+0x54>
    11e4:	17cd                	addi	a5,a5,-13
    11e6:	fbf1                	bnez	a5,11ba <gets+0x26>
    buf[i++] = c;
    11e8:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
    11ea:	9c5e                	add	s8,s8,s7
    11ec:	000c0023          	sb	zero,0(s8)
  return buf;
}
    11f0:	855e                	mv	a0,s7
    11f2:	60e6                	ld	ra,88(sp)
    11f4:	6446                	ld	s0,80(sp)
    11f6:	64a6                	ld	s1,72(sp)
    11f8:	6906                	ld	s2,64(sp)
    11fa:	79e2                	ld	s3,56(sp)
    11fc:	7a42                	ld	s4,48(sp)
    11fe:	7aa2                	ld	s5,40(sp)
    1200:	7b02                	ld	s6,32(sp)
    1202:	6be2                	ld	s7,24(sp)
    1204:	6c42                	ld	s8,16(sp)
    1206:	6125                	addi	sp,sp,96
    1208:	8082                	ret

000000000000120a <stat>:

int
stat(const char *n, struct stat *st)
{
    120a:	1101                	addi	sp,sp,-32
    120c:	ec06                	sd	ra,24(sp)
    120e:	e822                	sd	s0,16(sp)
    1210:	e04a                	sd	s2,0(sp)
    1212:	1000                	addi	s0,sp,32
    1214:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    1216:	4581                	li	a1,0
    1218:	198000ef          	jal	13b0 <open>
  if (fd < 0)
    121c:	02054263          	bltz	a0,1240 <stat+0x36>
    1220:	e426                	sd	s1,8(sp)
    1222:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    1224:	85ca                	mv	a1,s2
    1226:	1a2000ef          	jal	13c8 <fstat>
    122a:	892a                	mv	s2,a0
  close(fd);
    122c:	8526                	mv	a0,s1
    122e:	16a000ef          	jal	1398 <close>
  return r;
    1232:	64a2                	ld	s1,8(sp)
}
    1234:	854a                	mv	a0,s2
    1236:	60e2                	ld	ra,24(sp)
    1238:	6442                	ld	s0,16(sp)
    123a:	6902                	ld	s2,0(sp)
    123c:	6105                	addi	sp,sp,32
    123e:	8082                	ret
    return -1;
    1240:	57fd                	li	a5,-1
    1242:	893e                	mv	s2,a5
    1244:	bfc5                	j	1234 <stat+0x2a>

0000000000001246 <atoi>:

int
atoi(const char *s)
{
    1246:	1141                	addi	sp,sp,-16
    1248:	e406                	sd	ra,8(sp)
    124a:	e022                	sd	s0,0(sp)
    124c:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
    124e:	00054683          	lbu	a3,0(a0)
    1252:	fd06879b          	addiw	a5,a3,-48
    1256:	0ff7f793          	zext.b	a5,a5
    125a:	4625                	li	a2,9
    125c:	02f66963          	bltu	a2,a5,128e <atoi+0x48>
    1260:	872a                	mv	a4,a0
  n = 0;
    1262:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
    1264:	0705                	addi	a4,a4,1
    1266:	0025179b          	slliw	a5,a0,0x2
    126a:	9fa9                	addw	a5,a5,a0
    126c:	0017979b          	slliw	a5,a5,0x1
    1270:	9fb5                	addw	a5,a5,a3
    1272:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
    1276:	00074683          	lbu	a3,0(a4)
    127a:	fd06879b          	addiw	a5,a3,-48
    127e:	0ff7f793          	zext.b	a5,a5
    1282:	fef671e3          	bgeu	a2,a5,1264 <atoi+0x1e>
  return n;
}
    1286:	60a2                	ld	ra,8(sp)
    1288:	6402                	ld	s0,0(sp)
    128a:	0141                	addi	sp,sp,16
    128c:	8082                	ret
  n = 0;
    128e:	4501                	li	a0,0
    1290:	bfdd                	j	1286 <atoi+0x40>

0000000000001292 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
    1292:	1141                	addi	sp,sp,-16
    1294:	e406                	sd	ra,8(sp)
    1296:	e022                	sd	s0,0(sp)
    1298:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    129a:	02b57563          	bgeu	a0,a1,12c4 <memmove+0x32>
    while (n-- > 0)
    129e:	00c05f63          	blez	a2,12bc <memmove+0x2a>
    12a2:	1602                	slli	a2,a2,0x20
    12a4:	9201                	srli	a2,a2,0x20
    12a6:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    12aa:	872a                	mv	a4,a0
      *dst++ = *src++;
    12ac:	0585                	addi	a1,a1,1
    12ae:	0705                	addi	a4,a4,1
    12b0:	fff5c683          	lbu	a3,-1(a1)
    12b4:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    12b8:	fee79ae3          	bne	a5,a4,12ac <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    12bc:	60a2                	ld	ra,8(sp)
    12be:	6402                	ld	s0,0(sp)
    12c0:	0141                	addi	sp,sp,16
    12c2:	8082                	ret
    while (n-- > 0)
    12c4:	fec05ce3          	blez	a2,12bc <memmove+0x2a>
    dst += n;
    12c8:	00c50733          	add	a4,a0,a2
    src += n;
    12cc:	95b2                	add	a1,a1,a2
    12ce:	fff6079b          	addiw	a5,a2,-1
    12d2:	1782                	slli	a5,a5,0x20
    12d4:	9381                	srli	a5,a5,0x20
    12d6:	fff7c793          	not	a5,a5
    12da:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    12dc:	15fd                	addi	a1,a1,-1
    12de:	177d                	addi	a4,a4,-1
    12e0:	0005c683          	lbu	a3,0(a1)
    12e4:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
    12e8:	fef71ae3          	bne	a4,a5,12dc <memmove+0x4a>
    12ec:	bfc1                	j	12bc <memmove+0x2a>

00000000000012ee <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    12ee:	1141                	addi	sp,sp,-16
    12f0:	e406                	sd	ra,8(sp)
    12f2:	e022                	sd	s0,0(sp)
    12f4:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    12f6:	c61d                	beqz	a2,1324 <memcmp+0x36>
    12f8:	1602                	slli	a2,a2,0x20
    12fa:	9201                	srli	a2,a2,0x20
    12fc:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
    1300:	00054783          	lbu	a5,0(a0)
    1304:	0005c703          	lbu	a4,0(a1)
    1308:	00e79863          	bne	a5,a4,1318 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
    130c:	0505                	addi	a0,a0,1
    p2++;
    130e:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    1310:	fed518e3          	bne	a0,a3,1300 <memcmp+0x12>
  }
  return 0;
    1314:	4501                	li	a0,0
    1316:	a019                	j	131c <memcmp+0x2e>
      return *p1 - *p2;
    1318:	40e7853b          	subw	a0,a5,a4
}
    131c:	60a2                	ld	ra,8(sp)
    131e:	6402                	ld	s0,0(sp)
    1320:	0141                	addi	sp,sp,16
    1322:	8082                	ret
  return 0;
    1324:	4501                	li	a0,0
    1326:	bfdd                	j	131c <memcmp+0x2e>

0000000000001328 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    1328:	1141                	addi	sp,sp,-16
    132a:	e406                	sd	ra,8(sp)
    132c:	e022                	sd	s0,0(sp)
    132e:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    1330:	f63ff0ef          	jal	1292 <memmove>
}
    1334:	60a2                	ld	ra,8(sp)
    1336:	6402                	ld	s0,0(sp)
    1338:	0141                	addi	sp,sp,16
    133a:	8082                	ret

000000000000133c <sbrk>:

char *
sbrk(int n)
{
    133c:	1141                	addi	sp,sp,-16
    133e:	e406                	sd	ra,8(sp)
    1340:	e022                	sd	s0,0(sp)
    1342:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    1344:	4585                	li	a1,1
    1346:	0b2000ef          	jal	13f8 <sys_sbrk>
}
    134a:	60a2                	ld	ra,8(sp)
    134c:	6402                	ld	s0,0(sp)
    134e:	0141                	addi	sp,sp,16
    1350:	8082                	ret

0000000000001352 <sbrklazy>:

char *
sbrklazy(int n)
{
    1352:	1141                	addi	sp,sp,-16
    1354:	e406                	sd	ra,8(sp)
    1356:	e022                	sd	s0,0(sp)
    1358:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    135a:	4589                	li	a1,2
    135c:	09c000ef          	jal	13f8 <sys_sbrk>
}
    1360:	60a2                	ld	ra,8(sp)
    1362:	6402                	ld	s0,0(sp)
    1364:	0141                	addi	sp,sp,16
    1366:	8082                	ret

0000000000001368 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    1368:	4885                	li	a7,1
 ecall
    136a:	00000073          	ecall
 ret
    136e:	8082                	ret

0000000000001370 <exit>:
.global exit
exit:
 li a7, SYS_exit
    1370:	4889                	li	a7,2
 ecall
    1372:	00000073          	ecall
 ret
    1376:	8082                	ret

0000000000001378 <wait>:
.global wait
wait:
 li a7, SYS_wait
    1378:	488d                	li	a7,3
 ecall
    137a:	00000073          	ecall
 ret
    137e:	8082                	ret

0000000000001380 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    1380:	4891                	li	a7,4
 ecall
    1382:	00000073          	ecall
 ret
    1386:	8082                	ret

0000000000001388 <read>:
.global read
read:
 li a7, SYS_read
    1388:	4895                	li	a7,5
 ecall
    138a:	00000073          	ecall
 ret
    138e:	8082                	ret

0000000000001390 <write>:
.global write
write:
 li a7, SYS_write
    1390:	48c1                	li	a7,16
 ecall
    1392:	00000073          	ecall
 ret
    1396:	8082                	ret

0000000000001398 <close>:
.global close
close:
 li a7, SYS_close
    1398:	48d5                	li	a7,21
 ecall
    139a:	00000073          	ecall
 ret
    139e:	8082                	ret

00000000000013a0 <kill>:
.global kill
kill:
 li a7, SYS_kill
    13a0:	4899                	li	a7,6
 ecall
    13a2:	00000073          	ecall
 ret
    13a6:	8082                	ret

00000000000013a8 <exec>:
.global exec
exec:
 li a7, SYS_exec
    13a8:	489d                	li	a7,7
 ecall
    13aa:	00000073          	ecall
 ret
    13ae:	8082                	ret

00000000000013b0 <open>:
.global open
open:
 li a7, SYS_open
    13b0:	48bd                	li	a7,15
 ecall
    13b2:	00000073          	ecall
 ret
    13b6:	8082                	ret

00000000000013b8 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    13b8:	48c5                	li	a7,17
 ecall
    13ba:	00000073          	ecall
 ret
    13be:	8082                	ret

00000000000013c0 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    13c0:	48c9                	li	a7,18
 ecall
    13c2:	00000073          	ecall
 ret
    13c6:	8082                	ret

00000000000013c8 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    13c8:	48a1                	li	a7,8
 ecall
    13ca:	00000073          	ecall
 ret
    13ce:	8082                	ret

00000000000013d0 <link>:
.global link
link:
 li a7, SYS_link
    13d0:	48cd                	li	a7,19
 ecall
    13d2:	00000073          	ecall
 ret
    13d6:	8082                	ret

00000000000013d8 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    13d8:	48d1                	li	a7,20
 ecall
    13da:	00000073          	ecall
 ret
    13de:	8082                	ret

00000000000013e0 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    13e0:	48a5                	li	a7,9
 ecall
    13e2:	00000073          	ecall
 ret
    13e6:	8082                	ret

00000000000013e8 <dup>:
.global dup
dup:
 li a7, SYS_dup
    13e8:	48a9                	li	a7,10
 ecall
    13ea:	00000073          	ecall
 ret
    13ee:	8082                	ret

00000000000013f0 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    13f0:	48ad                	li	a7,11
 ecall
    13f2:	00000073          	ecall
 ret
    13f6:	8082                	ret

00000000000013f8 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    13f8:	48b1                	li	a7,12
 ecall
    13fa:	00000073          	ecall
 ret
    13fe:	8082                	ret

0000000000001400 <pause>:
.global pause
pause:
 li a7, SYS_pause
    1400:	48b5                	li	a7,13
 ecall
    1402:	00000073          	ecall
 ret
    1406:	8082                	ret

0000000000001408 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    1408:	48b9                	li	a7,14
 ecall
    140a:	00000073          	ecall
 ret
    140e:	8082                	ret

0000000000001410 <sync>:
.global sync
sync:
 li a7, SYS_sync
    1410:	48d9                	li	a7,22
 ecall
    1412:	00000073          	ecall
 ret
    1416:	8082                	ret

0000000000001418 <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
    1418:	48dd                	li	a7,23
 ecall
    141a:	00000073          	ecall
 ret
    141e:	8082                	ret

0000000000001420 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
    1420:	48e1                	li	a7,24
 ecall
    1422:	00000073          	ecall
 ret
    1426:	8082                	ret

0000000000001428 <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
    1428:	48e5                	li	a7,25
 ecall
    142a:	00000073          	ecall
 ret
    142e:	8082                	ret

0000000000001430 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
    1430:	48e9                	li	a7,26
 ecall
    1432:	00000073          	ecall
 ret
    1436:	8082                	ret

0000000000001438 <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
    1438:	48ed                	li	a7,27
 ecall
    143a:	00000073          	ecall
 ret
    143e:	8082                	ret

0000000000001440 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
    1440:	48f1                	li	a7,28
 ecall
    1442:	00000073          	ecall
 ret
    1446:	8082                	ret

0000000000001448 <klog>:
.global klog
klog:
 li a7, SYS_klog
    1448:	48f5                	li	a7,29
 ecall
    144a:	00000073          	ecall
 ret
    144e:	8082                	ret

0000000000001450 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
    1450:	48f9                	li	a7,30
 ecall
    1452:	00000073          	ecall
 ret
    1456:	8082                	ret

0000000000001458 <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
    1458:	48fd                	li	a7,31
 ecall
    145a:	00000073          	ecall
 ret
    145e:	8082                	ret

0000000000001460 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
    1460:	02000893          	li	a7,32
 ecall
    1464:	00000073          	ecall
 ret
    1468:	8082                	ret

000000000000146a <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
    146a:	02100893          	li	a7,33
 ecall
    146e:	00000073          	ecall
 ret
    1472:	8082                	ret

0000000000001474 <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
    1474:	02200893          	li	a7,34
 ecall
    1478:	00000073          	ecall
 ret
    147c:	8082                	ret

000000000000147e <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
    147e:	02300893          	li	a7,35
 ecall
    1482:	00000073          	ecall
 ret
    1486:	8082                	ret

0000000000001488 <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
    1488:	02400893          	li	a7,36
 ecall
    148c:	00000073          	ecall
 ret
    1490:	8082                	ret

0000000000001492 <tlbstat>:
.global tlbstat
tlbstat:
 li a7, SYS_tlbstat
    1492:	02500893          	li	a7,37
 ecall
    1496:	00000073          	ecall
 ret
    149a:	8082                	ret

000000000000149c <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    149c:	1101                	addi	sp,sp,-32
    149e:	ec06                	sd	ra,24(sp)
    14a0:	e822                	sd	s0,16(sp)
    14a2:	1000                	addi	s0,sp,32
    14a4:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    14a8:	4605                	li	a2,1
    14aa:	fef40593          	addi	a1,s0,-17
    14ae:	ee3ff0ef          	jal	1390 <write>
}
    14b2:	60e2                	ld	ra,24(sp)
    14b4:	6442                	ld	s0,16(sp)
    14b6:	6105                	addi	sp,sp,32
    14b8:	8082                	ret

00000000000014ba <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    14ba:	715d                	addi	sp,sp,-80
    14bc:	e486                	sd	ra,72(sp)
    14be:	e0a2                	sd	s0,64(sp)
    14c0:	f84a                	sd	s2,48(sp)
    14c2:	f44e                	sd	s3,40(sp)
    14c4:	0880                	addi	s0,sp,80
    14c6:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    14c8:	c6d1                	beqz	a3,1554 <printint+0x9a>
    14ca:	0805d563          	bgez	a1,1554 <printint+0x9a>
    neg = 1;
    x = -xx;
    14ce:	40b005b3          	neg	a1,a1
    neg = 1;
    14d2:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    14d4:	fb840993          	addi	s3,s0,-72
  neg = 0;
    14d8:	86ce                	mv	a3,s3
  i = 0;
    14da:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    14dc:	00001817          	auipc	a6,0x1
    14e0:	24c80813          	addi	a6,a6,588 # 2728 <digits>
    14e4:	88ba                	mv	a7,a4
    14e6:	0017051b          	addiw	a0,a4,1
    14ea:	872a                	mv	a4,a0
    14ec:	02c5f7b3          	remu	a5,a1,a2
    14f0:	97c2                	add	a5,a5,a6
    14f2:	0007c783          	lbu	a5,0(a5)
    14f6:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    14fa:	87ae                	mv	a5,a1
    14fc:	02c5d5b3          	divu	a1,a1,a2
    1500:	0685                	addi	a3,a3,1
    1502:	fec7f1e3          	bgeu	a5,a2,14e4 <printint+0x2a>
  if (neg)
    1506:	00030c63          	beqz	t1,151e <printint+0x64>
    buf[i++] = '-';
    150a:	fd050793          	addi	a5,a0,-48
    150e:	00878533          	add	a0,a5,s0
    1512:	02d00793          	li	a5,45
    1516:	fef50423          	sb	a5,-24(a0)
    151a:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    151e:	02e05563          	blez	a4,1548 <printint+0x8e>
    1522:	fc26                	sd	s1,56(sp)
    1524:	377d                	addiw	a4,a4,-1
    1526:	00e984b3          	add	s1,s3,a4
    152a:	19fd                	addi	s3,s3,-1
    152c:	99ba                	add	s3,s3,a4
    152e:	1702                	slli	a4,a4,0x20
    1530:	9301                	srli	a4,a4,0x20
    1532:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    1536:	0004c583          	lbu	a1,0(s1)
    153a:	854a                	mv	a0,s2
    153c:	f61ff0ef          	jal	149c <putc>
  while (--i >= 0)
    1540:	14fd                	addi	s1,s1,-1
    1542:	ff349ae3          	bne	s1,s3,1536 <printint+0x7c>
    1546:	74e2                	ld	s1,56(sp)
}
    1548:	60a6                	ld	ra,72(sp)
    154a:	6406                	ld	s0,64(sp)
    154c:	7942                	ld	s2,48(sp)
    154e:	79a2                	ld	s3,40(sp)
    1550:	6161                	addi	sp,sp,80
    1552:	8082                	ret
  neg = 0;
    1554:	4301                	li	t1,0
    1556:	bfbd                	j	14d4 <printint+0x1a>

0000000000001558 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1558:	711d                	addi	sp,sp,-96
    155a:	ec86                	sd	ra,88(sp)
    155c:	e8a2                	sd	s0,80(sp)
    155e:	e4a6                	sd	s1,72(sp)
    1560:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    1562:	0005c483          	lbu	s1,0(a1)
    1566:	22048363          	beqz	s1,178c <vprintf+0x234>
    156a:	e0ca                	sd	s2,64(sp)
    156c:	fc4e                	sd	s3,56(sp)
    156e:	f852                	sd	s4,48(sp)
    1570:	f456                	sd	s5,40(sp)
    1572:	f05a                	sd	s6,32(sp)
    1574:	ec5e                	sd	s7,24(sp)
    1576:	e862                	sd	s8,16(sp)
    1578:	8b2a                	mv	s6,a0
    157a:	8a2e                	mv	s4,a1
    157c:	8bb2                	mv	s7,a2
  state = 0;
    157e:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1580:	4901                	li	s2,0
    1582:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1584:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1588:	06400c13          	li	s8,100
    158c:	a00d                	j	15ae <vprintf+0x56>
        putc(fd, c0);
    158e:	85a6                	mv	a1,s1
    1590:	855a                	mv	a0,s6
    1592:	f0bff0ef          	jal	149c <putc>
    1596:	a019                	j	159c <vprintf+0x44>
    } else if (state == '%') {
    1598:	03598363          	beq	s3,s5,15be <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    159c:	0019079b          	addiw	a5,s2,1
    15a0:	893e                	mv	s2,a5
    15a2:	873e                	mv	a4,a5
    15a4:	97d2                	add	a5,a5,s4
    15a6:	0007c483          	lbu	s1,0(a5)
    15aa:	1c048a63          	beqz	s1,177e <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    15ae:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    15b2:	fe0993e3          	bnez	s3,1598 <vprintf+0x40>
      if (c0 == '%') {
    15b6:	fd579ce3          	bne	a5,s5,158e <vprintf+0x36>
        state = '%';
    15ba:	89be                	mv	s3,a5
    15bc:	b7c5                	j	159c <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    15be:	00ea06b3          	add	a3,s4,a4
    15c2:	0016c603          	lbu	a2,1(a3)
      if (c1)
    15c6:	1c060863          	beqz	a2,1796 <vprintf+0x23e>
      if (c0 == 'd') {
    15ca:	03878763          	beq	a5,s8,15f8 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    15ce:	f9478693          	addi	a3,a5,-108
    15d2:	0016b693          	seqz	a3,a3
    15d6:	f9c60593          	addi	a1,a2,-100
    15da:	e99d                	bnez	a1,1610 <vprintf+0xb8>
    15dc:	ca95                	beqz	a3,1610 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    15de:	008b8493          	addi	s1,s7,8
    15e2:	4685                	li	a3,1
    15e4:	4629                	li	a2,10
    15e6:	000bb583          	ld	a1,0(s7)
    15ea:	855a                	mv	a0,s6
    15ec:	ecfff0ef          	jal	14ba <printint>
        i += 1;
    15f0:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    15f2:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    15f4:	4981                	li	s3,0
    15f6:	b75d                	j	159c <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    15f8:	008b8493          	addi	s1,s7,8
    15fc:	4685                	li	a3,1
    15fe:	4629                	li	a2,10
    1600:	000ba583          	lw	a1,0(s7)
    1604:	855a                	mv	a0,s6
    1606:	eb5ff0ef          	jal	14ba <printint>
    160a:	8ba6                	mv	s7,s1
      state = 0;
    160c:	4981                	li	s3,0
    160e:	b779                	j	159c <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1610:	9752                	add	a4,a4,s4
    1612:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1616:	f9460713          	addi	a4,a2,-108
    161a:	00173713          	seqz	a4,a4
    161e:	8f75                	and	a4,a4,a3
    1620:	f9c58513          	addi	a0,a1,-100
    1624:	18051363          	bnez	a0,17aa <vprintf+0x252>
    1628:	18070163          	beqz	a4,17aa <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    162c:	008b8493          	addi	s1,s7,8
    1630:	4685                	li	a3,1
    1632:	4629                	li	a2,10
    1634:	000bb583          	ld	a1,0(s7)
    1638:	855a                	mv	a0,s6
    163a:	e81ff0ef          	jal	14ba <printint>
        i += 2;
    163e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1640:	8ba6                	mv	s7,s1
      state = 0;
    1642:	4981                	li	s3,0
        i += 2;
    1644:	bfa1                	j	159c <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1646:	008b8493          	addi	s1,s7,8
    164a:	4681                	li	a3,0
    164c:	4629                	li	a2,10
    164e:	000be583          	lwu	a1,0(s7)
    1652:	855a                	mv	a0,s6
    1654:	e67ff0ef          	jal	14ba <printint>
    1658:	8ba6                	mv	s7,s1
      state = 0;
    165a:	4981                	li	s3,0
    165c:	b781                	j	159c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    165e:	008b8493          	addi	s1,s7,8
    1662:	4681                	li	a3,0
    1664:	4629                	li	a2,10
    1666:	000bb583          	ld	a1,0(s7)
    166a:	855a                	mv	a0,s6
    166c:	e4fff0ef          	jal	14ba <printint>
        i += 1;
    1670:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1672:	8ba6                	mv	s7,s1
      state = 0;
    1674:	4981                	li	s3,0
    1676:	b71d                	j	159c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1678:	008b8493          	addi	s1,s7,8
    167c:	4681                	li	a3,0
    167e:	4629                	li	a2,10
    1680:	000bb583          	ld	a1,0(s7)
    1684:	855a                	mv	a0,s6
    1686:	e35ff0ef          	jal	14ba <printint>
        i += 2;
    168a:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    168c:	8ba6                	mv	s7,s1
      state = 0;
    168e:	4981                	li	s3,0
        i += 2;
    1690:	b731                	j	159c <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1692:	008b8493          	addi	s1,s7,8
    1696:	4681                	li	a3,0
    1698:	4641                	li	a2,16
    169a:	000be583          	lwu	a1,0(s7)
    169e:	855a                	mv	a0,s6
    16a0:	e1bff0ef          	jal	14ba <printint>
    16a4:	8ba6                	mv	s7,s1
      state = 0;
    16a6:	4981                	li	s3,0
    16a8:	bdd5                	j	159c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    16aa:	008b8493          	addi	s1,s7,8
    16ae:	4681                	li	a3,0
    16b0:	4641                	li	a2,16
    16b2:	000bb583          	ld	a1,0(s7)
    16b6:	855a                	mv	a0,s6
    16b8:	e03ff0ef          	jal	14ba <printint>
        i += 1;
    16bc:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    16be:	8ba6                	mv	s7,s1
      state = 0;
    16c0:	4981                	li	s3,0
    16c2:	bde9                	j	159c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    16c4:	008b8493          	addi	s1,s7,8
    16c8:	4681                	li	a3,0
    16ca:	4641                	li	a2,16
    16cc:	000bb583          	ld	a1,0(s7)
    16d0:	855a                	mv	a0,s6
    16d2:	de9ff0ef          	jal	14ba <printint>
        i += 2;
    16d6:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    16d8:	8ba6                	mv	s7,s1
      state = 0;
    16da:	4981                	li	s3,0
        i += 2;
    16dc:	b5c1                	j	159c <vprintf+0x44>
    16de:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    16e0:	008b8793          	addi	a5,s7,8
    16e4:	8cbe                	mv	s9,a5
    16e6:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    16ea:	03000593          	li	a1,48
    16ee:	855a                	mv	a0,s6
    16f0:	dadff0ef          	jal	149c <putc>
  putc(fd, 'x');
    16f4:	07800593          	li	a1,120
    16f8:	855a                	mv	a0,s6
    16fa:	da3ff0ef          	jal	149c <putc>
    16fe:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1700:	00001b97          	auipc	s7,0x1
    1704:	028b8b93          	addi	s7,s7,40 # 2728 <digits>
    1708:	03c9d793          	srli	a5,s3,0x3c
    170c:	97de                	add	a5,a5,s7
    170e:	0007c583          	lbu	a1,0(a5)
    1712:	855a                	mv	a0,s6
    1714:	d89ff0ef          	jal	149c <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1718:	0992                	slli	s3,s3,0x4
    171a:	34fd                	addiw	s1,s1,-1
    171c:	f4f5                	bnez	s1,1708 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    171e:	8be6                	mv	s7,s9
      state = 0;
    1720:	4981                	li	s3,0
    1722:	6ca2                	ld	s9,8(sp)
    1724:	bda5                	j	159c <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    1726:	008b8493          	addi	s1,s7,8
    172a:	000bc583          	lbu	a1,0(s7)
    172e:	855a                	mv	a0,s6
    1730:	d6dff0ef          	jal	149c <putc>
    1734:	8ba6                	mv	s7,s1
      state = 0;
    1736:	4981                	li	s3,0
    1738:	b595                	j	159c <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    173a:	008b8993          	addi	s3,s7,8
    173e:	000bb483          	ld	s1,0(s7)
    1742:	cc91                	beqz	s1,175e <vprintf+0x206>
        for (; *s; s++)
    1744:	0004c583          	lbu	a1,0(s1)
    1748:	c985                	beqz	a1,1778 <vprintf+0x220>
          putc(fd, *s);
    174a:	855a                	mv	a0,s6
    174c:	d51ff0ef          	jal	149c <putc>
        for (; *s; s++)
    1750:	0485                	addi	s1,s1,1
    1752:	0004c583          	lbu	a1,0(s1)
    1756:	f9f5                	bnez	a1,174a <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    1758:	8bce                	mv	s7,s3
      state = 0;
    175a:	4981                	li	s3,0
    175c:	b581                	j	159c <vprintf+0x44>
          s = "(null)";
    175e:	00001497          	auipc	s1,0x1
    1762:	fc248493          	addi	s1,s1,-62 # 2720 <malloc+0xe26>
        for (; *s; s++)
    1766:	02800593          	li	a1,40
    176a:	b7c5                	j	174a <vprintf+0x1f2>
        putc(fd, '%');
    176c:	85be                	mv	a1,a5
    176e:	855a                	mv	a0,s6
    1770:	d2dff0ef          	jal	149c <putc>
      state = 0;
    1774:	4981                	li	s3,0
    1776:	b51d                	j	159c <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1778:	8bce                	mv	s7,s3
      state = 0;
    177a:	4981                	li	s3,0
    177c:	b505                	j	159c <vprintf+0x44>
    177e:	6906                	ld	s2,64(sp)
    1780:	79e2                	ld	s3,56(sp)
    1782:	7a42                	ld	s4,48(sp)
    1784:	7aa2                	ld	s5,40(sp)
    1786:	7b02                	ld	s6,32(sp)
    1788:	6be2                	ld	s7,24(sp)
    178a:	6c42                	ld	s8,16(sp)
    }
  }
}
    178c:	60e6                	ld	ra,88(sp)
    178e:	6446                	ld	s0,80(sp)
    1790:	64a6                	ld	s1,72(sp)
    1792:	6125                	addi	sp,sp,96
    1794:	8082                	ret
      if (c0 == 'd') {
    1796:	06400713          	li	a4,100
    179a:	e4e78fe3          	beq	a5,a4,15f8 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    179e:	f9478693          	addi	a3,a5,-108
    17a2:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    17a6:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    17a8:	4701                	li	a4,0
      } else if (c0 == 'u') {
    17aa:	07500513          	li	a0,117
    17ae:	e8a78ce3          	beq	a5,a0,1646 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    17b2:	f8b60513          	addi	a0,a2,-117
    17b6:	e119                	bnez	a0,17bc <vprintf+0x264>
    17b8:	ea0693e3          	bnez	a3,165e <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    17bc:	f8b58513          	addi	a0,a1,-117
    17c0:	e119                	bnez	a0,17c6 <vprintf+0x26e>
    17c2:	ea071be3          	bnez	a4,1678 <vprintf+0x120>
      } else if (c0 == 'x') {
    17c6:	07800513          	li	a0,120
    17ca:	eca784e3          	beq	a5,a0,1692 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    17ce:	f8860613          	addi	a2,a2,-120
    17d2:	e219                	bnez	a2,17d8 <vprintf+0x280>
    17d4:	ec069be3          	bnez	a3,16aa <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    17d8:	f8858593          	addi	a1,a1,-120
    17dc:	e199                	bnez	a1,17e2 <vprintf+0x28a>
    17de:	ee0713e3          	bnez	a4,16c4 <vprintf+0x16c>
      } else if (c0 == 'p') {
    17e2:	07000713          	li	a4,112
    17e6:	eee78ce3          	beq	a5,a4,16de <vprintf+0x186>
      } else if (c0 == 'c') {
    17ea:	06300713          	li	a4,99
    17ee:	f2e78ce3          	beq	a5,a4,1726 <vprintf+0x1ce>
      } else if (c0 == 's') {
    17f2:	07300713          	li	a4,115
    17f6:	f4e782e3          	beq	a5,a4,173a <vprintf+0x1e2>
      } else if (c0 == '%') {
    17fa:	02500713          	li	a4,37
    17fe:	f6e787e3          	beq	a5,a4,176c <vprintf+0x214>
        putc(fd, '%');
    1802:	02500593          	li	a1,37
    1806:	855a                	mv	a0,s6
    1808:	c95ff0ef          	jal	149c <putc>
        putc(fd, c0);
    180c:	85a6                	mv	a1,s1
    180e:	855a                	mv	a0,s6
    1810:	c8dff0ef          	jal	149c <putc>
      state = 0;
    1814:	4981                	li	s3,0
    1816:	b359                	j	159c <vprintf+0x44>

0000000000001818 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    1818:	715d                	addi	sp,sp,-80
    181a:	ec06                	sd	ra,24(sp)
    181c:	e822                	sd	s0,16(sp)
    181e:	1000                	addi	s0,sp,32
    1820:	e010                	sd	a2,0(s0)
    1822:	e414                	sd	a3,8(s0)
    1824:	e818                	sd	a4,16(s0)
    1826:	ec1c                	sd	a5,24(s0)
    1828:	03043023          	sd	a6,32(s0)
    182c:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    1830:	8622                	mv	a2,s0
    1832:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    1836:	d23ff0ef          	jal	1558 <vprintf>
}
    183a:	60e2                	ld	ra,24(sp)
    183c:	6442                	ld	s0,16(sp)
    183e:	6161                	addi	sp,sp,80
    1840:	8082                	ret

0000000000001842 <printf>:

void
printf(const char *fmt, ...)
{
    1842:	711d                	addi	sp,sp,-96
    1844:	ec06                	sd	ra,24(sp)
    1846:	e822                	sd	s0,16(sp)
    1848:	1000                	addi	s0,sp,32
    184a:	e40c                	sd	a1,8(s0)
    184c:	e810                	sd	a2,16(s0)
    184e:	ec14                	sd	a3,24(s0)
    1850:	f018                	sd	a4,32(s0)
    1852:	f41c                	sd	a5,40(s0)
    1854:	03043823          	sd	a6,48(s0)
    1858:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    185c:	00840613          	addi	a2,s0,8
    1860:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1864:	85aa                	mv	a1,a0
    1866:	4505                	li	a0,1
    1868:	cf1ff0ef          	jal	1558 <vprintf>
}
    186c:	60e2                	ld	ra,24(sp)
    186e:	6442                	ld	s0,16(sp)
    1870:	6125                	addi	sp,sp,96
    1872:	8082                	ret

0000000000001874 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1874:	1141                	addi	sp,sp,-16
    1876:	e406                	sd	ra,8(sp)
    1878:	e022                	sd	s0,0(sp)
    187a:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    187c:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1880:	00001797          	auipc	a5,0x1
    1884:	7807b783          	ld	a5,1920(a5) # 3000 <freep>
    1888:	a039                	j	1896 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    188a:	6398                	ld	a4,0(a5)
    188c:	00e7e463          	bltu	a5,a4,1894 <free+0x20>
    1890:	00e6ea63          	bltu	a3,a4,18a4 <free+0x30>
{
    1894:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1896:	fed7fae3          	bgeu	a5,a3,188a <free+0x16>
    189a:	6398                	ld	a4,0(a5)
    189c:	00e6e463          	bltu	a3,a4,18a4 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    18a0:	fee7eae3          	bltu	a5,a4,1894 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    18a4:	ff852583          	lw	a1,-8(a0)
    18a8:	6390                	ld	a2,0(a5)
    18aa:	02059813          	slli	a6,a1,0x20
    18ae:	01c85713          	srli	a4,a6,0x1c
    18b2:	9736                	add	a4,a4,a3
    18b4:	02e60563          	beq	a2,a4,18de <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    18b8:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    18bc:	4790                	lw	a2,8(a5)
    18be:	02061593          	slli	a1,a2,0x20
    18c2:	01c5d713          	srli	a4,a1,0x1c
    18c6:	973e                	add	a4,a4,a5
    18c8:	02e68263          	beq	a3,a4,18ec <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    18cc:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    18ce:	00001717          	auipc	a4,0x1
    18d2:	72f73923          	sd	a5,1842(a4) # 3000 <freep>
}
    18d6:	60a2                	ld	ra,8(sp)
    18d8:	6402                	ld	s0,0(sp)
    18da:	0141                	addi	sp,sp,16
    18dc:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    18de:	4618                	lw	a4,8(a2)
    18e0:	9f2d                	addw	a4,a4,a1
    18e2:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    18e6:	6398                	ld	a4,0(a5)
    18e8:	6310                	ld	a2,0(a4)
    18ea:	b7f9                	j	18b8 <free+0x44>
    p->s.size += bp->s.size;
    18ec:	ff852703          	lw	a4,-8(a0)
    18f0:	9f31                	addw	a4,a4,a2
    18f2:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    18f4:	ff053683          	ld	a3,-16(a0)
    18f8:	bfd1                	j	18cc <free+0x58>

00000000000018fa <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    18fa:	7139                	addi	sp,sp,-64
    18fc:	fc06                	sd	ra,56(sp)
    18fe:	f822                	sd	s0,48(sp)
    1900:	f04a                	sd	s2,32(sp)
    1902:	ec4e                	sd	s3,24(sp)
    1904:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    1906:	02051993          	slli	s3,a0,0x20
    190a:	0209d993          	srli	s3,s3,0x20
    190e:	09bd                	addi	s3,s3,15
    1910:	0049d993          	srli	s3,s3,0x4
    1914:	2985                	addiw	s3,s3,1
    1916:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    1918:	00001517          	auipc	a0,0x1
    191c:	6e853503          	ld	a0,1768(a0) # 3000 <freep>
    1920:	c905                	beqz	a0,1950 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1922:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1924:	4798                	lw	a4,8(a5)
    1926:	09377663          	bgeu	a4,s3,19b2 <malloc+0xb8>
    192a:	f426                	sd	s1,40(sp)
    192c:	e852                	sd	s4,16(sp)
    192e:	e456                	sd	s5,8(sp)
    1930:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    1932:	8a4e                	mv	s4,s3
    1934:	6705                	lui	a4,0x1
    1936:	00e9f363          	bgeu	s3,a4,193c <malloc+0x42>
    193a:	6a05                	lui	s4,0x1
    193c:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    1940:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    1944:	00001497          	auipc	s1,0x1
    1948:	6bc48493          	addi	s1,s1,1724 # 3000 <freep>
  if (p == SBRK_ERROR)
    194c:	5afd                	li	s5,-1
    194e:	a83d                	j	198c <malloc+0x92>
    1950:	f426                	sd	s1,40(sp)
    1952:	e852                	sd	s4,16(sp)
    1954:	e456                	sd	s5,8(sp)
    1956:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    1958:	00002797          	auipc	a5,0x2
    195c:	ab878793          	addi	a5,a5,-1352 # 3410 <base>
    1960:	00001717          	auipc	a4,0x1
    1964:	6af73023          	sd	a5,1696(a4) # 3000 <freep>
    1968:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    196a:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    196e:	b7d1                	j	1932 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    1970:	6398                	ld	a4,0(a5)
    1972:	e118                	sd	a4,0(a0)
    1974:	a899                	j	19ca <malloc+0xd0>
  hp->s.size = nu;
    1976:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    197a:	0541                	addi	a0,a0,16
    197c:	ef9ff0ef          	jal	1874 <free>
  return freep;
    1980:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    1982:	c125                	beqz	a0,19e2 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1984:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1986:	4798                	lw	a4,8(a5)
    1988:	03277163          	bgeu	a4,s2,19aa <malloc+0xb0>
    if (p == freep)
    198c:	6098                	ld	a4,0(s1)
    198e:	853e                	mv	a0,a5
    1990:	fef71ae3          	bne	a4,a5,1984 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1994:	8552                	mv	a0,s4
    1996:	9a7ff0ef          	jal	133c <sbrk>
  if (p == SBRK_ERROR)
    199a:	fd551ee3          	bne	a0,s5,1976 <malloc+0x7c>
        return 0;
    199e:	4501                	li	a0,0
    19a0:	74a2                	ld	s1,40(sp)
    19a2:	6a42                	ld	s4,16(sp)
    19a4:	6aa2                	ld	s5,8(sp)
    19a6:	6b02                	ld	s6,0(sp)
    19a8:	a03d                	j	19d6 <malloc+0xdc>
    19aa:	74a2                	ld	s1,40(sp)
    19ac:	6a42                	ld	s4,16(sp)
    19ae:	6aa2                	ld	s5,8(sp)
    19b0:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    19b2:	fae90fe3          	beq	s2,a4,1970 <malloc+0x76>
        p->s.size -= nunits;
    19b6:	4137073b          	subw	a4,a4,s3
    19ba:	c798                	sw	a4,8(a5)
        p += p->s.size;
    19bc:	02071693          	slli	a3,a4,0x20
    19c0:	01c6d713          	srli	a4,a3,0x1c
    19c4:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    19c6:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    19ca:	00001717          	auipc	a4,0x1
    19ce:	62a73b23          	sd	a0,1590(a4) # 3000 <freep>
      return (void *)(p + 1);
    19d2:	01078513          	addi	a0,a5,16
  }
}
    19d6:	70e2                	ld	ra,56(sp)
    19d8:	7442                	ld	s0,48(sp)
    19da:	7902                	ld	s2,32(sp)
    19dc:	69e2                	ld	s3,24(sp)
    19de:	6121                	addi	sp,sp,64
    19e0:	8082                	ret
    19e2:	74a2                	ld	s1,40(sp)
    19e4:	6a42                	ld	s4,16(sp)
    19e6:	6aa2                	ld	s5,8(sp)
    19e8:	6b02                	ld	s6,0(sp)
    19ea:	b7f5                	j	19d6 <malloc+0xdc>
