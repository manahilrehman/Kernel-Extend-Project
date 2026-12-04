
user/_datetest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <days_in_month>:
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
}

static int
days_in_month(int year, int month)
{
       0:	1141                	addi	sp,sp,-16
       2:	e406                	sd	ra,8(sp)
       4:	e022                	sd	s0,0(sp)
       6:	0800                	addi	s0,sp,16
  static const int mdays[12] = {
    31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
  };
  if (month == 2 && is_leap(year))
       8:	4709                	li	a4,2
       a:	00e58e63          	beq	a1,a4,26 <days_in_month+0x26>
    return 29;
  return mdays[month - 1];
       e:	35fd                	addiw	a1,a1,-1
      10:	058a                	slli	a1,a1,0x2
      12:	00002797          	auipc	a5,0x2
      16:	d5678793          	addi	a5,a5,-682 # 1d68 <mdays.0>
      1a:	97ae                	add	a5,a5,a1
      1c:	4388                	lw	a0,0(a5)
}
      1e:	60a2                	ld	ra,8(sp)
      20:	6402                	ld	s0,0(sp)
      22:	0141                	addi	sp,sp,16
      24:	8082                	ret
      26:	87aa                	mv	a5,a0
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
      28:	00357713          	andi	a4,a0,3
      2c:	e31d                	bnez	a4,52 <days_in_month+0x52>
      2e:	51eb8737          	lui	a4,0x51eb8
      32:	51f70713          	addi	a4,a4,1311 # 51eb851f <base+0x51eb550f>
      36:	02e50733          	mul	a4,a0,a4
      3a:	9715                	srai	a4,a4,0x25
      3c:	41f5569b          	sraiw	a3,a0,0x1f
      40:	9f15                	subw	a4,a4,a3
      42:	06400693          	li	a3,100
      46:	02e6873b          	mulw	a4,a3,a4
      4a:	40e5073b          	subw	a4,a0,a4
    return 29;
      4e:	4575                	li	a0,29
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
      50:	f779                	bnez	a4,1e <days_in_month+0x1e>
      52:	51eb8737          	lui	a4,0x51eb8
      56:	51f70713          	addi	a4,a4,1311 # 51eb851f <base+0x51eb550f>
      5a:	02e78733          	mul	a4,a5,a4
      5e:	971d                	srai	a4,a4,0x27
      60:	41f7d69b          	sraiw	a3,a5,0x1f
      64:	9f15                	subw	a4,a4,a3
      66:	19000693          	li	a3,400
      6a:	02e6873b          	mulw	a4,a3,a4
  if (month == 2 && is_leap(year))
      6e:	9f99                	subw	a5,a5,a4
      70:	ffd9                	bnez	a5,e <days_in_month+0xe>
    return 29;
      72:	4575                	li	a0,29
      74:	b76d                	j	1e <days_in_month+0x1e>

0000000000000076 <print_two>:
         (uint64)t->second;
}

static void
print_two(int v)
{
      76:	1101                	addi	sp,sp,-32
      78:	ec06                	sd	ra,24(sp)
      7a:	e822                	sd	s0,16(sp)
      7c:	e426                	sd	s1,8(sp)
      7e:	1000                	addi	s0,sp,32
      80:	84aa                	mv	s1,a0
  if (v < 10)
      82:	47a5                	li	a5,9
      84:	00a7de63          	bge	a5,a0,a0 <print_two+0x2a>
    printf("0");
  printf("%d", v);
      88:	85a6                	mv	a1,s1
      8a:	00001517          	auipc	a0,0x1
      8e:	3ee50513          	addi	a0,a0,1006 # 1478 <malloc+0xfa>
      92:	234010ef          	jal	12c6 <printf>
}
      96:	60e2                	ld	ra,24(sp)
      98:	6442                	ld	s0,16(sp)
      9a:	64a2                	ld	s1,8(sp)
      9c:	6105                	addi	sp,sp,32
      9e:	8082                	ret
    printf("0");
      a0:	00001517          	auipc	a0,0x1
      a4:	3d050513          	addi	a0,a0,976 # 1470 <malloc+0xf2>
      a8:	21e010ef          	jal	12c6 <printf>
      ac:	bff1                	j	88 <print_two+0x12>

00000000000000ae <print_rtc_time>:

static void
print_rtc_time(const char *label, const struct rtc_time *t)
{
      ae:	1101                	addi	sp,sp,-32
      b0:	ec06                	sd	ra,24(sp)
      b2:	e822                	sd	s0,16(sp)
      b4:	e426                	sd	s1,8(sp)
      b6:	1000                	addi	s0,sp,32
      b8:	84ae                	mv	s1,a1
  printf("%s%d-", label, t->year);
      ba:	4190                	lw	a2,0(a1)
      bc:	85aa                	mv	a1,a0
      be:	00001517          	auipc	a0,0x1
      c2:	3c250513          	addi	a0,a0,962 # 1480 <malloc+0x102>
      c6:	200010ef          	jal	12c6 <printf>
  print_two(t->month);
      ca:	40c8                	lw	a0,4(s1)
      cc:	fabff0ef          	jal	76 <print_two>
  printf("-");
      d0:	00001517          	auipc	a0,0x1
      d4:	3b850513          	addi	a0,a0,952 # 1488 <malloc+0x10a>
      d8:	1ee010ef          	jal	12c6 <printf>
  print_two(t->day);
      dc:	4488                	lw	a0,8(s1)
      de:	f99ff0ef          	jal	76 <print_two>
  printf(" ");
      e2:	00001517          	auipc	a0,0x1
      e6:	3ae50513          	addi	a0,a0,942 # 1490 <malloc+0x112>
      ea:	1dc010ef          	jal	12c6 <printf>
  print_two(t->hour);
      ee:	44c8                	lw	a0,12(s1)
      f0:	f87ff0ef          	jal	76 <print_two>
  printf(":");
      f4:	00001517          	auipc	a0,0x1
      f8:	3a450513          	addi	a0,a0,932 # 1498 <malloc+0x11a>
      fc:	1ca010ef          	jal	12c6 <printf>
  print_two(t->minute);
     100:	4888                	lw	a0,16(s1)
     102:	f75ff0ef          	jal	76 <print_two>
  printf(":");
     106:	00001517          	auipc	a0,0x1
     10a:	39250513          	addi	a0,a0,914 # 1498 <malloc+0x11a>
     10e:	1b8010ef          	jal	12c6 <printf>
  print_two(t->second);
     112:	48c8                	lw	a0,20(s1)
     114:	f63ff0ef          	jal	76 <print_two>
  printf(" UTC\n");
     118:	00001517          	auipc	a0,0x1
     11c:	38850513          	addi	a0,a0,904 # 14a0 <malloc+0x122>
     120:	1a6010ef          	jal	12c6 <printf>
}
     124:	60e2                	ld	ra,24(sp)
     126:	6442                	ld	s0,16(sp)
     128:	64a2                	ld	s1,8(sp)
     12a:	6105                	addi	sp,sp,32
     12c:	8082                	ret

000000000000012e <test_invalid_pointers>:
  printf("[TC-009] PASS: NULL pointer rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
     12e:	7179                	addi	sp,sp,-48
     130:	f406                	sd	ra,40(sp)
     132:	f022                	sd	s0,32(sp)
     134:	1800                	addi	s0,sp,48
  // Unmapped user virtual address above process size
  ASSERT(gettime((struct rtc_time *)0x10000000ULL) == -1,
     136:	10000537          	lui	a0,0x10000
     13a:	5c9000ef          	jal	f02 <gettime>
     13e:	57fd                	li	a5,-1
     140:	06f51763          	bne	a0,a5,1ae <test_invalid_pointers+0x80>
         "unmapped user VA rejected");

  // Exact MAXVA (1ULL << 38 on Sv39)
  ASSERT(gettime((struct rtc_time *)(1ULL << 38)) == -1,
     144:	4505                	li	a0,1
     146:	151a                	slli	a0,a0,0x26
     148:	5bb000ef          	jal	f02 <gettime>
     14c:	57fd                	li	a5,-1
     14e:	08f51363          	bne	a0,a5,1d4 <test_invalid_pointers+0xa6>
         "MAXVA pointer rejected");

  // Struct-straddling boundary at MAXVA - 4
  ASSERT(gettime((struct rtc_time *)((1ULL << 38) - 4ULL)) == -1,
     152:	f0000537          	lui	a0,0xf0000
     156:	8169                	srli	a0,a0,0x1a
     158:	5ab000ef          	jal	f02 <gettime>
     15c:	57fd                	li	a5,-1
     15e:	08f51e63          	bne	a0,a5,1fa <test_invalid_pointers+0xcc>
         "MAXVA boundary-crossing pointer rejected");

  // Integer wraparound boundary near UINT64_MAX
  ASSERT(gettime((struct rtc_time *)0xfffffffffffffff0ULL) == -1,
     162:	5541                	li	a0,-16
     164:	59f000ef          	jal	f02 <gettime>
     168:	57fd                	li	a5,-1
     16a:	0af51b63          	bne	a0,a5,220 <test_invalid_pointers+0xf2>
         "wraparound high pointer rejected");

  // Kernel RAM address
  ASSERT(gettime((struct rtc_time *)0x80000000ULL) == -1,
     16e:	4505                	li	a0,1
     170:	057e                	slli	a0,a0,0x1f
     172:	591000ef          	jal	f02 <gettime>
     176:	57fd                	li	a5,-1
     178:	0cf51763          	bne	a0,a5,246 <test_invalid_pointers+0x118>
         "kernel RAM pointer rejected");

  // Read-only user text page address
  ASSERT(gettime((struct rtc_time *)test_invalid_pointers) == -1,
     17c:	00000517          	auipc	a0,0x0
     180:	fb250513          	addi	a0,a0,-78 # 12e <test_invalid_pointers>
     184:	57f000ef          	jal	f02 <gettime>
     188:	57fd                	li	a5,-1
     18a:	0ef51163          	bne	a0,a5,26c <test_invalid_pointers+0x13e>
         "read-only user text pointer rejected");

  struct rtc_time valid_t;
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after invalid pointer tests");
     18e:	fd840513          	addi	a0,s0,-40
     192:	571000ef          	jal	f02 <gettime>
     196:	0e051e63          	bnez	a0,292 <test_invalid_pointers+0x164>
  printf("[TC-010] PASS: Invalid and unmapped high pointers rejected safely.\n");
     19a:	00001517          	auipc	a0,0x1
     19e:	45e50513          	addi	a0,a0,1118 # 15f8 <malloc+0x27a>
     1a2:	124010ef          	jal	12c6 <printf>
}
     1a6:	70a2                	ld	ra,40(sp)
     1a8:	7402                	ld	s0,32(sp)
     1aa:	6145                	addi	sp,sp,48
     1ac:	8082                	ret
  ASSERT(gettime((struct rtc_time *)0x10000000ULL) == -1,
     1ae:	0ba00693          	li	a3,186
     1b2:	00001617          	auipc	a2,0x1
     1b6:	2f660613          	addi	a2,a2,758 # 14a8 <malloc+0x12a>
     1ba:	00001597          	auipc	a1,0x1
     1be:	2fe58593          	addi	a1,a1,766 # 14b8 <malloc+0x13a>
     1c2:	00001517          	auipc	a0,0x1
     1c6:	31650513          	addi	a0,a0,790 # 14d8 <malloc+0x15a>
     1ca:	0fc010ef          	jal	12c6 <printf>
     1ce:	4505                	li	a0,1
     1d0:	439000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)(1ULL << 38)) == -1,
     1d4:	0be00693          	li	a3,190
     1d8:	00001617          	auipc	a2,0x1
     1dc:	2d060613          	addi	a2,a2,720 # 14a8 <malloc+0x12a>
     1e0:	00001597          	auipc	a1,0x1
     1e4:	32058593          	addi	a1,a1,800 # 1500 <malloc+0x182>
     1e8:	00001517          	auipc	a0,0x1
     1ec:	2f050513          	addi	a0,a0,752 # 14d8 <malloc+0x15a>
     1f0:	0d6010ef          	jal	12c6 <printf>
     1f4:	4505                	li	a0,1
     1f6:	413000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)((1ULL << 38) - 4ULL)) == -1,
     1fa:	0c200693          	li	a3,194
     1fe:	00001617          	auipc	a2,0x1
     202:	2aa60613          	addi	a2,a2,682 # 14a8 <malloc+0x12a>
     206:	00001597          	auipc	a1,0x1
     20a:	31258593          	addi	a1,a1,786 # 1518 <malloc+0x19a>
     20e:	00001517          	auipc	a0,0x1
     212:	2ca50513          	addi	a0,a0,714 # 14d8 <malloc+0x15a>
     216:	0b0010ef          	jal	12c6 <printf>
     21a:	4505                	li	a0,1
     21c:	3ed000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)0xfffffffffffffff0ULL) == -1,
     220:	0c600693          	li	a3,198
     224:	00001617          	auipc	a2,0x1
     228:	28460613          	addi	a2,a2,644 # 14a8 <malloc+0x12a>
     22c:	00001597          	auipc	a1,0x1
     230:	31c58593          	addi	a1,a1,796 # 1548 <malloc+0x1ca>
     234:	00001517          	auipc	a0,0x1
     238:	2a450513          	addi	a0,a0,676 # 14d8 <malloc+0x15a>
     23c:	08a010ef          	jal	12c6 <printf>
     240:	4505                	li	a0,1
     242:	3c7000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)0x80000000ULL) == -1,
     246:	0ca00693          	li	a3,202
     24a:	00001617          	auipc	a2,0x1
     24e:	25e60613          	addi	a2,a2,606 # 14a8 <malloc+0x12a>
     252:	00001597          	auipc	a1,0x1
     256:	31e58593          	addi	a1,a1,798 # 1570 <malloc+0x1f2>
     25a:	00001517          	auipc	a0,0x1
     25e:	27e50513          	addi	a0,a0,638 # 14d8 <malloc+0x15a>
     262:	064010ef          	jal	12c6 <printf>
     266:	4505                	li	a0,1
     268:	3a1000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)test_invalid_pointers) == -1,
     26c:	0ce00693          	li	a3,206
     270:	00001617          	auipc	a2,0x1
     274:	23860613          	addi	a2,a2,568 # 14a8 <malloc+0x12a>
     278:	00001597          	auipc	a1,0x1
     27c:	31858593          	addi	a1,a1,792 # 1590 <malloc+0x212>
     280:	00001517          	auipc	a0,0x1
     284:	25850513          	addi	a0,a0,600 # 14d8 <malloc+0x15a>
     288:	03e010ef          	jal	12c6 <printf>
     28c:	4505                	li	a0,1
     28e:	37b000ef          	jal	e08 <exit>
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after invalid pointer tests");
     292:	0d200693          	li	a3,210
     296:	00001617          	auipc	a2,0x1
     29a:	21260613          	addi	a2,a2,530 # 14a8 <malloc+0x12a>
     29e:	00001597          	auipc	a1,0x1
     2a2:	31a58593          	addi	a1,a1,794 # 15b8 <malloc+0x23a>
     2a6:	00001517          	auipc	a0,0x1
     2aa:	23250513          	addi	a0,a0,562 # 14d8 <malloc+0x15a>
     2ae:	018010ef          	jal	12c6 <printf>
     2b2:	4505                	li	a0,1
     2b4:	355000ef          	jal	e08 <exit>

00000000000002b8 <rtc_to_epoch>:
{
     2b8:	7139                	addi	sp,sp,-64
     2ba:	fc06                	sd	ra,56(sp)
     2bc:	f822                	sd	s0,48(sp)
     2be:	f426                	sd	s1,40(sp)
     2c0:	f04a                	sd	s2,32(sp)
     2c2:	ec4e                	sd	s3,24(sp)
     2c4:	e456                	sd	s5,8(sp)
     2c6:	0080                	addi	s0,sp,64
     2c8:	89aa                	mv	s3,a0
  for (int y = 1970; y < t->year; y++)
     2ca:	00052903          	lw	s2,0(a0)
     2ce:	7b200793          	li	a5,1970
     2d2:	0727d063          	bge	a5,s2,332 <rtc_to_epoch+0x7a>
     2d6:	873e                	mv	a4,a5
  uint64 days = 0;
     2d8:	4481                	li	s1,0
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
     2da:	51eb8637          	lui	a2,0x51eb8
     2de:	51f60613          	addi	a2,a2,1311 # 51eb851f <base+0x51eb550f>
     2e2:	19000593          	li	a1,400
     2e6:	06400813          	li	a6,100
     2ea:	4505                	li	a0,1
     2ec:	a01d                	j	312 <rtc_to_epoch+0x5a>
     2ee:	02c707b3          	mul	a5,a4,a2
     2f2:	979d                	srai	a5,a5,0x27
     2f4:	41f7569b          	sraiw	a3,a4,0x1f
     2f8:	9f95                	subw	a5,a5,a3
     2fa:	02f587bb          	mulw	a5,a1,a5
     2fe:	40f707bb          	subw	a5,a4,a5
     302:	0017b793          	seqz	a5,a5
    days += is_leap(y) ? 366ULL : 365ULL;
     306:	16d7879b          	addiw	a5,a5,365
     30a:	94be                	add	s1,s1,a5
  for (int y = 1970; y < t->year; y++)
     30c:	2705                	addiw	a4,a4,1
     30e:	03270363          	beq	a4,s2,334 <rtc_to_epoch+0x7c>
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
     312:	00377793          	andi	a5,a4,3
     316:	ffe1                	bnez	a5,2ee <rtc_to_epoch+0x36>
     318:	02c706b3          	mul	a3,a4,a2
     31c:	9695                	srai	a3,a3,0x25
     31e:	41f7579b          	sraiw	a5,a4,0x1f
     322:	9e9d                	subw	a3,a3,a5
     324:	02d806bb          	mulw	a3,a6,a3
     328:	40d706bb          	subw	a3,a4,a3
     32c:	87aa                	mv	a5,a0
     32e:	fee1                	bnez	a3,306 <rtc_to_epoch+0x4e>
     330:	bf7d                	j	2ee <rtc_to_epoch+0x36>
  uint64 days = 0;
     332:	4481                	li	s1,0
  for (int m = 1; m < t->month; m++)
     334:	0049aa83          	lw	s5,4(s3)
     338:	4785                	li	a5,1
     33a:	0157dd63          	bge	a5,s5,354 <rtc_to_epoch+0x9c>
     33e:	e852                	sd	s4,16(sp)
     340:	8a3e                	mv	s4,a5
    days += (uint64)days_in_month(t->year, m);
     342:	85d2                	mv	a1,s4
     344:	854a                	mv	a0,s2
     346:	cbbff0ef          	jal	0 <days_in_month>
     34a:	94aa                	add	s1,s1,a0
  for (int m = 1; m < t->month; m++)
     34c:	2a05                	addiw	s4,s4,1
     34e:	ff5a1ae3          	bne	s4,s5,342 <rtc_to_epoch+0x8a>
     352:	6a42                	ld	s4,16(sp)
         (uint64)t->hour * 3600ULL +
     354:	00c9a503          	lw	a0,12(s3)
     358:	6785                	lui	a5,0x1
     35a:	e1078793          	addi	a5,a5,-496 # e10 <wait>
     35e:	02f50533          	mul	a0,a0,a5
         (uint64)t->minute * 60ULL +
     362:	0109a703          	lw	a4,16(s3)
     366:	00471793          	slli	a5,a4,0x4
     36a:	8f99                	sub	a5,a5,a4
     36c:	078a                	slli	a5,a5,0x2
     36e:	953e                	add	a0,a0,a5
         (uint64)t->second;
     370:	0149a783          	lw	a5,20(s3)
         (uint64)t->minute * 60ULL +
     374:	953e                	add	a0,a0,a5
  days += (uint64)(t->day - 1);
     376:	0089a783          	lw	a5,8(s3)
     37a:	37fd                	addiw	a5,a5,-1
     37c:	97a6                	add	a5,a5,s1
  return days * 86400ULL +
     37e:	6755                	lui	a4,0x15
     380:	18070713          	addi	a4,a4,384 # 15180 <base+0x12170>
     384:	02e787b3          	mul	a5,a5,a4
}
     388:	953e                	add	a0,a0,a5
     38a:	70e2                	ld	ra,56(sp)
     38c:	7442                	ld	s0,48(sp)
     38e:	74a2                	ld	s1,40(sp)
     390:	7902                	ld	s2,32(sp)
     392:	69e2                	ld	s3,24(sp)
     394:	6aa2                	ld	s5,8(sp)
     396:	6121                	addi	sp,sp,64
     398:	8082                	ret

000000000000039a <test_syscall_wiring>:
{
     39a:	7139                	addi	sp,sp,-64
     39c:	fc06                	sd	ra,56(sp)
     39e:	f822                	sd	s0,48(sp)
     3a0:	f426                	sd	s1,40(sp)
     3a2:	0080                	addi	s0,sp,64
  memset(&t, 0, sizeof(t));
     3a4:	fc840493          	addi	s1,s0,-56
     3a8:	4661                	li	a2,24
     3aa:	4581                	li	a1,0
     3ac:	8526                	mv	a0,s1
     3ae:	031000ef          	jal	bde <memset>
  int rc = gettime(&t);
     3b2:	8526                	mv	a0,s1
     3b4:	34f000ef          	jal	f02 <gettime>
  ASSERT(rc == 0, "SYS_gettime (33) returned 0");
     3b8:	e505                	bnez	a0,3e0 <test_syscall_wiring+0x46>
  print_rtc_time("  [RTC] Current hardware UTC time: ", &t);
     3ba:	fc840593          	addi	a1,s0,-56
     3be:	00001517          	auipc	a0,0x1
     3c2:	2a250513          	addi	a0,a0,674 # 1660 <malloc+0x2e2>
     3c6:	ce9ff0ef          	jal	ae <print_rtc_time>
  printf("[TC-012] PASS: Syscall dispatch number 33 (SYS_gettime) and user stubs confirmed working.\n");
     3ca:	00001517          	auipc	a0,0x1
     3ce:	2be50513          	addi	a0,a0,702 # 1688 <malloc+0x30a>
     3d2:	6f5000ef          	jal	12c6 <printf>
}
     3d6:	70e2                	ld	ra,56(sp)
     3d8:	7442                	ld	s0,48(sp)
     3da:	74a2                	ld	s1,40(sp)
     3dc:	6121                	addi	sp,sp,64
     3de:	8082                	ret
  ASSERT(rc == 0, "SYS_gettime (33) returned 0");
     3e0:	04e00693          	li	a3,78
     3e4:	00001617          	auipc	a2,0x1
     3e8:	0c460613          	addi	a2,a2,196 # 14a8 <malloc+0x12a>
     3ec:	00001597          	auipc	a1,0x1
     3f0:	25458593          	addi	a1,a1,596 # 1640 <malloc+0x2c2>
     3f4:	00001517          	auipc	a0,0x1
     3f8:	0e450513          	addi	a0,a0,228 # 14d8 <malloc+0x15a>
     3fc:	6cb000ef          	jal	12c6 <printf>
     400:	4505                	li	a0,1
     402:	207000ef          	jal	e08 <exit>

0000000000000406 <test_rtc_mmio_read>:
{
     406:	7139                	addi	sp,sp,-64
     408:	fc06                	sd	ra,56(sp)
     40a:	f822                	sd	s0,48(sp)
     40c:	f426                	sd	s1,40(sp)
     40e:	0080                	addi	s0,sp,64
  memset(&t, 0, sizeof(t));
     410:	fc840493          	addi	s1,s0,-56
     414:	4661                	li	a2,24
     416:	4581                	li	a1,0
     418:	8526                	mv	a0,s1
     41a:	7c4000ef          	jal	bde <memset>
  int rc = gettime(&t);
     41e:	8526                	mv	a0,s1
     420:	2e3000ef          	jal	f02 <gettime>
  ASSERT(rc == 0, "gettime(&t) succeeds without MMIO page fault");
     424:	e50d                	bnez	a0,44e <test_rtc_mmio_read+0x48>
  ASSERT(t.year != 0 && t.month != 0 && t.day != 0,
     426:	fc842783          	lw	a5,-56(s0)
     42a:	c7a9                	beqz	a5,474 <test_rtc_mmio_read+0x6e>
     42c:	fcc42783          	lw	a5,-52(s0)
     430:	c3b1                	beqz	a5,474 <test_rtc_mmio_read+0x6e>
     432:	fd042783          	lw	a5,-48(s0)
     436:	cf9d                	beqz	a5,474 <test_rtc_mmio_read+0x6e>
  printf("[TC-001] PASS: Hardware MMIO RTC mapped and read successfully.\n");
     438:	00001517          	auipc	a0,0x1
     43c:	31850513          	addi	a0,a0,792 # 1750 <malloc+0x3d2>
     440:	687000ef          	jal	12c6 <printf>
}
     444:	70e2                	ld	ra,56(sp)
     446:	7442                	ld	s0,48(sp)
     448:	74a2                	ld	s1,40(sp)
     44a:	6121                	addi	sp,sp,64
     44c:	8082                	ret
  ASSERT(rc == 0, "gettime(&t) succeeds without MMIO page fault");
     44e:	05900693          	li	a3,89
     452:	00001617          	auipc	a2,0x1
     456:	05660613          	addi	a2,a2,86 # 14a8 <malloc+0x12a>
     45a:	00001597          	auipc	a1,0x1
     45e:	28e58593          	addi	a1,a1,654 # 16e8 <malloc+0x36a>
     462:	00001517          	auipc	a0,0x1
     466:	07650513          	addi	a0,a0,118 # 14d8 <malloc+0x15a>
     46a:	65d000ef          	jal	12c6 <printf>
     46e:	4505                	li	a0,1
     470:	199000ef          	jal	e08 <exit>
  ASSERT(t.year != 0 && t.month != 0 && t.day != 0,
     474:	05a00693          	li	a3,90
     478:	00001617          	auipc	a2,0x1
     47c:	03060613          	addi	a2,a2,48 # 14a8 <malloc+0x12a>
     480:	00001597          	auipc	a1,0x1
     484:	29858593          	addi	a1,a1,664 # 1718 <malloc+0x39a>
     488:	00001517          	auipc	a0,0x1
     48c:	05050513          	addi	a0,a0,80 # 14d8 <malloc+0x15a>
     490:	637000ef          	jal	12c6 <printf>
     494:	4505                	li	a0,1
     496:	173000ef          	jal	e08 <exit>

000000000000049a <test_valid_year_range>:
{
     49a:	7179                	addi	sp,sp,-48
     49c:	f406                	sd	ra,40(sp)
     49e:	f022                	sd	s0,32(sp)
     4a0:	1800                	addi	s0,sp,48
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     4a2:	fd840513          	addi	a0,s0,-40
     4a6:	25d000ef          	jal	f02 <gettime>
     4aa:	e11d                	bnez	a0,4d0 <test_valid_year_range+0x36>
  ASSERT(t.year >= 2026 && t.year <= 2100,
     4ac:	fd842783          	lw	a5,-40(s0)
     4b0:	8167879b          	addiw	a5,a5,-2026
     4b4:	04a00713          	li	a4,74
     4b8:	02f76f63          	bltu	a4,a5,4f6 <test_valid_year_range+0x5c>
  printf("[TC-002] PASS: Valid year range verified (>= 2026).\n");
     4bc:	00001517          	auipc	a0,0x1
     4c0:	31c50513          	addi	a0,a0,796 # 17d8 <malloc+0x45a>
     4c4:	603000ef          	jal	12c6 <printf>
}
     4c8:	70a2                	ld	ra,40(sp)
     4ca:	7402                	ld	s0,32(sp)
     4cc:	6145                	addi	sp,sp,48
     4ce:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     4d0:	06300693          	li	a3,99
     4d4:	00001617          	auipc	a2,0x1
     4d8:	fd460613          	addi	a2,a2,-44 # 14a8 <malloc+0x12a>
     4dc:	00001597          	auipc	a1,0x1
     4e0:	2b458593          	addi	a1,a1,692 # 1790 <malloc+0x412>
     4e4:	00001517          	auipc	a0,0x1
     4e8:	ff450513          	addi	a0,a0,-12 # 14d8 <malloc+0x15a>
     4ec:	5db000ef          	jal	12c6 <printf>
     4f0:	4505                	li	a0,1
     4f2:	117000ef          	jal	e08 <exit>
  ASSERT(t.year >= 2026 && t.year <= 2100,
     4f6:	06400693          	li	a3,100
     4fa:	00001617          	auipc	a2,0x1
     4fe:	fae60613          	addi	a2,a2,-82 # 14a8 <malloc+0x12a>
     502:	00001597          	auipc	a1,0x1
     506:	2a658593          	addi	a1,a1,678 # 17a8 <malloc+0x42a>
     50a:	00001517          	auipc	a0,0x1
     50e:	fce50513          	addi	a0,a0,-50 # 14d8 <malloc+0x15a>
     512:	5b5000ef          	jal	12c6 <printf>
     516:	4505                	li	a0,1
     518:	0f1000ef          	jal	e08 <exit>

000000000000051c <test_valid_month_range>:
{
     51c:	7179                	addi	sp,sp,-48
     51e:	f406                	sd	ra,40(sp)
     520:	f022                	sd	s0,32(sp)
     522:	1800                	addi	s0,sp,48
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     524:	fd840513          	addi	a0,s0,-40
     528:	1db000ef          	jal	f02 <gettime>
     52c:	e10d                	bnez	a0,54e <test_valid_month_range+0x32>
  ASSERT(t.month >= 1 && t.month <= 12, "month is within [1, 12]");
     52e:	fdc42783          	lw	a5,-36(s0)
     532:	37fd                	addiw	a5,a5,-1
     534:	472d                	li	a4,11
     536:	02f76f63          	bltu	a4,a5,574 <test_valid_month_range+0x58>
  printf("[TC-003] PASS: Valid month range verified (1 <= month <= 12).\n");
     53a:	00001517          	auipc	a0,0x1
     53e:	2ee50513          	addi	a0,a0,750 # 1828 <malloc+0x4aa>
     542:	585000ef          	jal	12c6 <printf>
}
     546:	70a2                	ld	ra,40(sp)
     548:	7402                	ld	s0,32(sp)
     54a:	6145                	addi	sp,sp,48
     54c:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     54e:	06d00693          	li	a3,109
     552:	00001617          	auipc	a2,0x1
     556:	f5660613          	addi	a2,a2,-170 # 14a8 <malloc+0x12a>
     55a:	00001597          	auipc	a1,0x1
     55e:	23658593          	addi	a1,a1,566 # 1790 <malloc+0x412>
     562:	00001517          	auipc	a0,0x1
     566:	f7650513          	addi	a0,a0,-138 # 14d8 <malloc+0x15a>
     56a:	55d000ef          	jal	12c6 <printf>
     56e:	4505                	li	a0,1
     570:	099000ef          	jal	e08 <exit>
  ASSERT(t.month >= 1 && t.month <= 12, "month is within [1, 12]");
     574:	06e00693          	li	a3,110
     578:	00001617          	auipc	a2,0x1
     57c:	f3060613          	addi	a2,a2,-208 # 14a8 <malloc+0x12a>
     580:	00001597          	auipc	a1,0x1
     584:	29058593          	addi	a1,a1,656 # 1810 <malloc+0x492>
     588:	00001517          	auipc	a0,0x1
     58c:	f5050513          	addi	a0,a0,-176 # 14d8 <malloc+0x15a>
     590:	537000ef          	jal	12c6 <printf>
     594:	4505                	li	a0,1
     596:	073000ef          	jal	e08 <exit>

000000000000059a <test_valid_day_range>:
{
     59a:	7139                	addi	sp,sp,-64
     59c:	fc06                	sd	ra,56(sp)
     59e:	f822                	sd	s0,48(sp)
     5a0:	f426                	sd	s1,40(sp)
     5a2:	0080                	addi	s0,sp,64
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     5a4:	fc840513          	addi	a0,s0,-56
     5a8:	15b000ef          	jal	f02 <gettime>
     5ac:	e91d                	bnez	a0,5e2 <test_valid_day_range+0x48>
  ASSERT(t.day >= 1 && t.day <= 31, "day is within [1, 31]");
     5ae:	fd042483          	lw	s1,-48(s0)
     5b2:	fff4871b          	addiw	a4,s1,-1
     5b6:	47f9                	li	a5,30
     5b8:	04e7e863          	bltu	a5,a4,608 <test_valid_day_range+0x6e>
  int max_days = days_in_month(t.year, t.month);
     5bc:	fcc42583          	lw	a1,-52(s0)
     5c0:	fc842503          	lw	a0,-56(s0)
     5c4:	a3dff0ef          	jal	0 <days_in_month>
  ASSERT(t.day <= max_days, "day does not exceed days in current month");
     5c8:	06954363          	blt	a0,s1,62e <test_valid_day_range+0x94>
  printf("[TC-004] PASS: Valid day range verified (1 <= day <= max_days_in_month).\n");
     5cc:	00001517          	auipc	a0,0x1
     5d0:	2e450513          	addi	a0,a0,740 # 18b0 <malloc+0x532>
     5d4:	4f3000ef          	jal	12c6 <printf>
}
     5d8:	70e2                	ld	ra,56(sp)
     5da:	7442                	ld	s0,48(sp)
     5dc:	74a2                	ld	s1,40(sp)
     5de:	6121                	addi	sp,sp,64
     5e0:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     5e2:	07600693          	li	a3,118
     5e6:	00001617          	auipc	a2,0x1
     5ea:	ec260613          	addi	a2,a2,-318 # 14a8 <malloc+0x12a>
     5ee:	00001597          	auipc	a1,0x1
     5f2:	1a258593          	addi	a1,a1,418 # 1790 <malloc+0x412>
     5f6:	00001517          	auipc	a0,0x1
     5fa:	ee250513          	addi	a0,a0,-286 # 14d8 <malloc+0x15a>
     5fe:	4c9000ef          	jal	12c6 <printf>
     602:	4505                	li	a0,1
     604:	005000ef          	jal	e08 <exit>
  ASSERT(t.day >= 1 && t.day <= 31, "day is within [1, 31]");
     608:	07800693          	li	a3,120
     60c:	00001617          	auipc	a2,0x1
     610:	e9c60613          	addi	a2,a2,-356 # 14a8 <malloc+0x12a>
     614:	00001597          	auipc	a1,0x1
     618:	25458593          	addi	a1,a1,596 # 1868 <malloc+0x4ea>
     61c:	00001517          	auipc	a0,0x1
     620:	ebc50513          	addi	a0,a0,-324 # 14d8 <malloc+0x15a>
     624:	4a3000ef          	jal	12c6 <printf>
     628:	4505                	li	a0,1
     62a:	7de000ef          	jal	e08 <exit>
  ASSERT(t.day <= max_days, "day does not exceed days in current month");
     62e:	07900693          	li	a3,121
     632:	00001617          	auipc	a2,0x1
     636:	e7660613          	addi	a2,a2,-394 # 14a8 <malloc+0x12a>
     63a:	00001597          	auipc	a1,0x1
     63e:	24658593          	addi	a1,a1,582 # 1880 <malloc+0x502>
     642:	00001517          	auipc	a0,0x1
     646:	e9650513          	addi	a0,a0,-362 # 14d8 <malloc+0x15a>
     64a:	47d000ef          	jal	12c6 <printf>
     64e:	4505                	li	a0,1
     650:	7b8000ef          	jal	e08 <exit>

0000000000000654 <test_valid_hour_range>:
{
     654:	7179                	addi	sp,sp,-48
     656:	f406                	sd	ra,40(sp)
     658:	f022                	sd	s0,32(sp)
     65a:	1800                	addi	s0,sp,48
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     65c:	fd840513          	addi	a0,s0,-40
     660:	0a3000ef          	jal	f02 <gettime>
     664:	e105                	bnez	a0,684 <test_valid_hour_range+0x30>
  ASSERT(t.hour >= 0 && t.hour <= 23, "hour is within [0, 23]");
     666:	fe442703          	lw	a4,-28(s0)
     66a:	47dd                	li	a5,23
     66c:	02e7ef63          	bltu	a5,a4,6aa <test_valid_hour_range+0x56>
  printf("[TC-005] PASS: Valid 24-hour range verified (0 <= hour <= 23).\n");
     670:	00001517          	auipc	a0,0x1
     674:	2a850513          	addi	a0,a0,680 # 1918 <malloc+0x59a>
     678:	44f000ef          	jal	12c6 <printf>
}
     67c:	70a2                	ld	ra,40(sp)
     67e:	7402                	ld	s0,32(sp)
     680:	6145                	addi	sp,sp,48
     682:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     684:	08100693          	li	a3,129
     688:	00001617          	auipc	a2,0x1
     68c:	e2060613          	addi	a2,a2,-480 # 14a8 <malloc+0x12a>
     690:	00001597          	auipc	a1,0x1
     694:	10058593          	addi	a1,a1,256 # 1790 <malloc+0x412>
     698:	00001517          	auipc	a0,0x1
     69c:	e4050513          	addi	a0,a0,-448 # 14d8 <malloc+0x15a>
     6a0:	427000ef          	jal	12c6 <printf>
     6a4:	4505                	li	a0,1
     6a6:	762000ef          	jal	e08 <exit>
  ASSERT(t.hour >= 0 && t.hour <= 23, "hour is within [0, 23]");
     6aa:	08200693          	li	a3,130
     6ae:	00001617          	auipc	a2,0x1
     6b2:	dfa60613          	addi	a2,a2,-518 # 14a8 <malloc+0x12a>
     6b6:	00001597          	auipc	a1,0x1
     6ba:	24a58593          	addi	a1,a1,586 # 1900 <malloc+0x582>
     6be:	00001517          	auipc	a0,0x1
     6c2:	e1a50513          	addi	a0,a0,-486 # 14d8 <malloc+0x15a>
     6c6:	401000ef          	jal	12c6 <printf>
     6ca:	4505                	li	a0,1
     6cc:	73c000ef          	jal	e08 <exit>

00000000000006d0 <test_valid_minute_range>:
{
     6d0:	7179                	addi	sp,sp,-48
     6d2:	f406                	sd	ra,40(sp)
     6d4:	f022                	sd	s0,32(sp)
     6d6:	1800                	addi	s0,sp,48
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     6d8:	fd840513          	addi	a0,s0,-40
     6dc:	027000ef          	jal	f02 <gettime>
     6e0:	e10d                	bnez	a0,702 <test_valid_minute_range+0x32>
  ASSERT(t.minute >= 0 && t.minute <= 59, "minute is within [0, 59]");
     6e2:	fe842703          	lw	a4,-24(s0)
     6e6:	03b00793          	li	a5,59
     6ea:	02e7ef63          	bltu	a5,a4,728 <test_valid_minute_range+0x58>
  printf("[TC-006] PASS: Valid minute range verified (0 <= minute <= 59).\n");
     6ee:	00001517          	auipc	a0,0x1
     6f2:	28a50513          	addi	a0,a0,650 # 1978 <malloc+0x5fa>
     6f6:	3d1000ef          	jal	12c6 <printf>
}
     6fa:	70a2                	ld	ra,40(sp)
     6fc:	7402                	ld	s0,32(sp)
     6fe:	6145                	addi	sp,sp,48
     700:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     702:	08a00693          	li	a3,138
     706:	00001617          	auipc	a2,0x1
     70a:	da260613          	addi	a2,a2,-606 # 14a8 <malloc+0x12a>
     70e:	00001597          	auipc	a1,0x1
     712:	08258593          	addi	a1,a1,130 # 1790 <malloc+0x412>
     716:	00001517          	auipc	a0,0x1
     71a:	dc250513          	addi	a0,a0,-574 # 14d8 <malloc+0x15a>
     71e:	3a9000ef          	jal	12c6 <printf>
     722:	4505                	li	a0,1
     724:	6e4000ef          	jal	e08 <exit>
  ASSERT(t.minute >= 0 && t.minute <= 59, "minute is within [0, 59]");
     728:	08b00693          	li	a3,139
     72c:	00001617          	auipc	a2,0x1
     730:	d7c60613          	addi	a2,a2,-644 # 14a8 <malloc+0x12a>
     734:	00001597          	auipc	a1,0x1
     738:	22458593          	addi	a1,a1,548 # 1958 <malloc+0x5da>
     73c:	00001517          	auipc	a0,0x1
     740:	d9c50513          	addi	a0,a0,-612 # 14d8 <malloc+0x15a>
     744:	383000ef          	jal	12c6 <printf>
     748:	4505                	li	a0,1
     74a:	6be000ef          	jal	e08 <exit>

000000000000074e <test_valid_second_range>:
{
     74e:	7179                	addi	sp,sp,-48
     750:	f406                	sd	ra,40(sp)
     752:	f022                	sd	s0,32(sp)
     754:	1800                	addi	s0,sp,48
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     756:	fd840513          	addi	a0,s0,-40
     75a:	7a8000ef          	jal	f02 <gettime>
     75e:	e10d                	bnez	a0,780 <test_valid_second_range+0x32>
  ASSERT(t.second >= 0 && t.second <= 59, "second is within [0, 59]");
     760:	fec42703          	lw	a4,-20(s0)
     764:	03b00793          	li	a5,59
     768:	02e7ef63          	bltu	a5,a4,7a6 <test_valid_second_range+0x58>
  printf("[TC-007] PASS: Valid second range verified (0 <= second <= 59).\n");
     76c:	00001517          	auipc	a0,0x1
     770:	27450513          	addi	a0,a0,628 # 19e0 <malloc+0x662>
     774:	353000ef          	jal	12c6 <printf>
}
     778:	70a2                	ld	ra,40(sp)
     77a:	7402                	ld	s0,32(sp)
     77c:	6145                	addi	sp,sp,48
     77e:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     780:	09300693          	li	a3,147
     784:	00001617          	auipc	a2,0x1
     788:	d2460613          	addi	a2,a2,-732 # 14a8 <malloc+0x12a>
     78c:	00001597          	auipc	a1,0x1
     790:	00458593          	addi	a1,a1,4 # 1790 <malloc+0x412>
     794:	00001517          	auipc	a0,0x1
     798:	d4450513          	addi	a0,a0,-700 # 14d8 <malloc+0x15a>
     79c:	32b000ef          	jal	12c6 <printf>
     7a0:	4505                	li	a0,1
     7a2:	666000ef          	jal	e08 <exit>
  ASSERT(t.second >= 0 && t.second <= 59, "second is within [0, 59]");
     7a6:	09400693          	li	a3,148
     7aa:	00001617          	auipc	a2,0x1
     7ae:	cfe60613          	addi	a2,a2,-770 # 14a8 <malloc+0x12a>
     7b2:	00001597          	auipc	a1,0x1
     7b6:	20e58593          	addi	a1,a1,526 # 19c0 <malloc+0x642>
     7ba:	00001517          	auipc	a0,0x1
     7be:	d1e50513          	addi	a0,a0,-738 # 14d8 <malloc+0x15a>
     7c2:	305000ef          	jal	12c6 <printf>
     7c6:	4505                	li	a0,1
     7c8:	640000ef          	jal	e08 <exit>

00000000000007cc <test_monotonic_advancement>:
{
     7cc:	715d                	addi	sp,sp,-80
     7ce:	e486                	sd	ra,72(sp)
     7d0:	e0a2                	sd	s0,64(sp)
     7d2:	fc26                	sd	s1,56(sp)
     7d4:	f84a                	sd	s2,48(sp)
     7d6:	0880                	addi	s0,sp,80
  ASSERT(gettime(&t1) == 0, "first gettime(&t1) succeeds");
     7d8:	fc840513          	addi	a0,s0,-56
     7dc:	726000ef          	jal	f02 <gettime>
     7e0:	e525                	bnez	a0,848 <test_monotonic_advancement+0x7c>
  print_rtc_time("  [RTC] t1 = ", &t1);
     7e2:	fc840593          	addi	a1,s0,-56
     7e6:	00001517          	auipc	a0,0x1
     7ea:	26250513          	addi	a0,a0,610 # 1a48 <malloc+0x6ca>
     7ee:	8c1ff0ef          	jal	ae <print_rtc_time>
  pause(25);
     7f2:	4565                	li	a0,25
     7f4:	6a4000ef          	jal	e98 <pause>
  ASSERT(gettime(&t2) == 0, "second gettime(&t2) succeeds");
     7f8:	fb040513          	addi	a0,s0,-80
     7fc:	706000ef          	jal	f02 <gettime>
     800:	e53d                	bnez	a0,86e <test_monotonic_advancement+0xa2>
  print_rtc_time("  [RTC] t2 = ", &t2);
     802:	fb040913          	addi	s2,s0,-80
     806:	85ca                	mv	a1,s2
     808:	00001517          	auipc	a0,0x1
     80c:	27050513          	addi	a0,a0,624 # 1a78 <malloc+0x6fa>
     810:	89fff0ef          	jal	ae <print_rtc_time>
  uint64 e1 = rtc_to_epoch(&t1);
     814:	fc840513          	addi	a0,s0,-56
     818:	aa1ff0ef          	jal	2b8 <rtc_to_epoch>
     81c:	84aa                	mv	s1,a0
  uint64 e2 = rtc_to_epoch(&t2);
     81e:	854a                	mv	a0,s2
     820:	a99ff0ef          	jal	2b8 <rtc_to_epoch>
  ASSERT(e2 > e1, "RTC epoch seconds strictly advance after pause(25)");
     824:	06a4f863          	bgeu	s1,a0,894 <test_monotonic_advancement+0xc8>
  ASSERT((e2 - e1) <= 15ULL, "RTC elapsed delta is within plausible bound (<= 15s)");
     828:	8d05                	sub	a0,a0,s1
     82a:	47bd                	li	a5,15
     82c:	08a7e763          	bltu	a5,a0,8ba <test_monotonic_advancement+0xee>
  printf("[TC-008] PASS: Monotonic time advancement verified across delay.\n");
     830:	00001517          	auipc	a0,0x1
     834:	2c850513          	addi	a0,a0,712 # 1af8 <malloc+0x77a>
     838:	28f000ef          	jal	12c6 <printf>
}
     83c:	60a6                	ld	ra,72(sp)
     83e:	6406                	ld	s0,64(sp)
     840:	74e2                	ld	s1,56(sp)
     842:	7942                	ld	s2,48(sp)
     844:	6161                	addi	sp,sp,80
     846:	8082                	ret
  ASSERT(gettime(&t1) == 0, "first gettime(&t1) succeeds");
     848:	09c00693          	li	a3,156
     84c:	00001617          	auipc	a2,0x1
     850:	c5c60613          	addi	a2,a2,-932 # 14a8 <malloc+0x12a>
     854:	00001597          	auipc	a1,0x1
     858:	1d458593          	addi	a1,a1,468 # 1a28 <malloc+0x6aa>
     85c:	00001517          	auipc	a0,0x1
     860:	c7c50513          	addi	a0,a0,-900 # 14d8 <malloc+0x15a>
     864:	263000ef          	jal	12c6 <printf>
     868:	4505                	li	a0,1
     86a:	59e000ef          	jal	e08 <exit>
  ASSERT(gettime(&t2) == 0, "second gettime(&t2) succeeds");
     86e:	0a100693          	li	a3,161
     872:	00001617          	auipc	a2,0x1
     876:	c3660613          	addi	a2,a2,-970 # 14a8 <malloc+0x12a>
     87a:	00001597          	auipc	a1,0x1
     87e:	1de58593          	addi	a1,a1,478 # 1a58 <malloc+0x6da>
     882:	00001517          	auipc	a0,0x1
     886:	c5650513          	addi	a0,a0,-938 # 14d8 <malloc+0x15a>
     88a:	23d000ef          	jal	12c6 <printf>
     88e:	4505                	li	a0,1
     890:	578000ef          	jal	e08 <exit>
  ASSERT(e2 > e1, "RTC epoch seconds strictly advance after pause(25)");
     894:	0a600693          	li	a3,166
     898:	00001617          	auipc	a2,0x1
     89c:	c1060613          	addi	a2,a2,-1008 # 14a8 <malloc+0x12a>
     8a0:	00001597          	auipc	a1,0x1
     8a4:	1e858593          	addi	a1,a1,488 # 1a88 <malloc+0x70a>
     8a8:	00001517          	auipc	a0,0x1
     8ac:	c3050513          	addi	a0,a0,-976 # 14d8 <malloc+0x15a>
     8b0:	217000ef          	jal	12c6 <printf>
     8b4:	4505                	li	a0,1
     8b6:	552000ef          	jal	e08 <exit>
  ASSERT((e2 - e1) <= 15ULL, "RTC elapsed delta is within plausible bound (<= 15s)");
     8ba:	0a700693          	li	a3,167
     8be:	00001617          	auipc	a2,0x1
     8c2:	bea60613          	addi	a2,a2,-1046 # 14a8 <malloc+0x12a>
     8c6:	00001597          	auipc	a1,0x1
     8ca:	1fa58593          	addi	a1,a1,506 # 1ac0 <malloc+0x742>
     8ce:	00001517          	auipc	a0,0x1
     8d2:	c0a50513          	addi	a0,a0,-1014 # 14d8 <malloc+0x15a>
     8d6:	1f1000ef          	jal	12c6 <printf>
     8da:	4505                	li	a0,1
     8dc:	52c000ef          	jal	e08 <exit>

00000000000008e0 <test_null_pointer>:
{
     8e0:	7179                	addi	sp,sp,-48
     8e2:	f406                	sd	ra,40(sp)
     8e4:	f022                	sd	s0,32(sp)
     8e6:	1800                	addi	s0,sp,48
  int rc = gettime((struct rtc_time *)0);
     8e8:	4501                	li	a0,0
     8ea:	618000ef          	jal	f02 <gettime>
  ASSERT(rc == -1, "gettime(0) returns -1");
     8ee:	57fd                	li	a5,-1
     8f0:	02f51163          	bne	a0,a5,912 <test_null_pointer+0x32>
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after NULL test");
     8f4:	fd840513          	addi	a0,s0,-40
     8f8:	60a000ef          	jal	f02 <gettime>
     8fc:	ed15                	bnez	a0,938 <test_null_pointer+0x58>
  printf("[TC-009] PASS: NULL pointer rejected cleanly with -1.\n");
     8fe:	00001517          	auipc	a0,0x1
     902:	29250513          	addi	a0,a0,658 # 1b90 <malloc+0x812>
     906:	1c1000ef          	jal	12c6 <printf>
}
     90a:	70a2                	ld	ra,40(sp)
     90c:	7402                	ld	s0,32(sp)
     90e:	6145                	addi	sp,sp,48
     910:	8082                	ret
  ASSERT(rc == -1, "gettime(0) returns -1");
     912:	0af00693          	li	a3,175
     916:	00001617          	auipc	a2,0x1
     91a:	b9260613          	addi	a2,a2,-1134 # 14a8 <malloc+0x12a>
     91e:	00001597          	auipc	a1,0x1
     922:	22258593          	addi	a1,a1,546 # 1b40 <malloc+0x7c2>
     926:	00001517          	auipc	a0,0x1
     92a:	bb250513          	addi	a0,a0,-1102 # 14d8 <malloc+0x15a>
     92e:	199000ef          	jal	12c6 <printf>
     932:	4505                	li	a0,1
     934:	4d4000ef          	jal	e08 <exit>
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after NULL test");
     938:	0b200693          	li	a3,178
     93c:	00001617          	auipc	a2,0x1
     940:	b6c60613          	addi	a2,a2,-1172 # 14a8 <malloc+0x12a>
     944:	00001597          	auipc	a1,0x1
     948:	21458593          	addi	a1,a1,532 # 1b58 <malloc+0x7da>
     94c:	00001517          	auipc	a0,0x1
     950:	b8c50513          	addi	a0,a0,-1140 # 14d8 <malloc+0x15a>
     954:	173000ef          	jal	12c6 <printf>
     958:	4505                	li	a0,1
     95a:	4ae000ef          	jal	e08 <exit>

000000000000095e <test_leap_year_calendar>:

void
test_leap_year_calendar(void)
{
     95e:	7139                	addi	sp,sp,-64
     960:	fc06                	sd	ra,56(sp)
     962:	f822                	sd	s0,48(sp)
     964:	f426                	sd	s1,40(sp)
     966:	0080                	addi	s0,sp,64
  // Verify Gregorian calendar math invariants on live RTC output and boundary rules.
  struct rtc_time t;
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     968:	fc840513          	addi	a0,s0,-56
     96c:	596000ef          	jal	f02 <gettime>
     970:	e149                	bnez	a0,9f2 <test_leap_year_calendar+0x94>
  ASSERT(days_in_month(2000, 2) == 29, "year 2000 is leap (divisible by 400)");
     972:	4589                	li	a1,2
     974:	7d000513          	li	a0,2000
     978:	e88ff0ef          	jal	0 <days_in_month>
     97c:	47f5                	li	a5,29
     97e:	08f51d63          	bne	a0,a5,a18 <test_leap_year_calendar+0xba>
  ASSERT(days_in_month(2024, 2) == 29, "year 2024 is leap (divisible by 4)");
     982:	4589                	li	a1,2
     984:	7e800513          	li	a0,2024
     988:	e78ff0ef          	jal	0 <days_in_month>
     98c:	47f5                	li	a5,29
     98e:	0af51863          	bne	a0,a5,a3e <test_leap_year_calendar+0xe0>
  ASSERT(days_in_month(2026, 2) == 28, "year 2026 is non-leap");
     992:	4589                	li	a1,2
     994:	7ea00513          	li	a0,2026
     998:	e68ff0ef          	jal	0 <days_in_month>
     99c:	47f1                	li	a5,28
     99e:	0cf51363          	bne	a0,a5,a64 <test_leap_year_calendar+0x106>
  ASSERT(days_in_month(2100, 2) == 28, "year 2100 is non-leap (century rule)");
     9a2:	4589                	li	a1,2
     9a4:	6505                	lui	a0,0x1
     9a6:	83450513          	addi	a0,a0,-1996 # 834 <test_monotonic_advancement+0x68>
     9aa:	e56ff0ef          	jal	0 <days_in_month>
     9ae:	47f1                	li	a5,28
     9b0:	0cf51d63          	bne	a0,a5,a8a <test_leap_year_calendar+0x12c>

  // Verify live struct rtc_time fits valid Gregorian month/day bounds and round-trip epoch.
  uint64 epoch = rtc_to_epoch(&t);
     9b4:	fc840513          	addi	a0,s0,-56
     9b8:	901ff0ef          	jal	2b8 <rtc_to_epoch>
  ASSERT(epoch >= 1767225600ULL, "live epoch >= 2026-01-01 00:00:00 UTC");
     9bc:	6955c7b7          	lui	a5,0x6955c
     9c0:	8ff78793          	addi	a5,a5,-1793 # 6955b8ff <base+0x695588ef>
     9c4:	0ea7f663          	bgeu	a5,a0,ab0 <test_leap_year_calendar+0x152>
  ASSERT(t.day <= days_in_month(t.year, t.month),
     9c8:	fd042483          	lw	s1,-48(s0)
     9cc:	fcc42583          	lw	a1,-52(s0)
     9d0:	fc842503          	lw	a0,-56(s0)
     9d4:	e2cff0ef          	jal	0 <days_in_month>
     9d8:	0e954f63          	blt	a0,s1,ad6 <test_leap_year_calendar+0x178>
         "live date day <= Gregorian days_in_month(year, month)");

  // Kernel boot-time rtc_init() already panic-checks all 11 epoch_to_rtc() vectors
  // (1970-01-01, 2000-02-29, 2024-02-29 -> 2024-03-01, 2026-02-28 -> 2026-03-01,
  //  2026-12-31 -> 2027-01-01, 2100-02-28 -> 2100-03-01).
  printf("[TC-011] PASS: Calendar conversion leap-year and month-boundary math verified.\n");
     9dc:	00001517          	auipc	a0,0x1
     9e0:	2dc50513          	addi	a0,a0,732 # 1cb8 <malloc+0x93a>
     9e4:	0e3000ef          	jal	12c6 <printf>
}
     9e8:	70e2                	ld	ra,56(sp)
     9ea:	7442                	ld	s0,48(sp)
     9ec:	74a2                	ld	s1,40(sp)
     9ee:	6121                	addi	sp,sp,64
     9f0:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     9f2:	0db00693          	li	a3,219
     9f6:	00001617          	auipc	a2,0x1
     9fa:	ab260613          	addi	a2,a2,-1358 # 14a8 <malloc+0x12a>
     9fe:	00001597          	auipc	a1,0x1
     a02:	d9258593          	addi	a1,a1,-622 # 1790 <malloc+0x412>
     a06:	00001517          	auipc	a0,0x1
     a0a:	ad250513          	addi	a0,a0,-1326 # 14d8 <malloc+0x15a>
     a0e:	0b9000ef          	jal	12c6 <printf>
     a12:	4505                	li	a0,1
     a14:	3f4000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2000, 2) == 29, "year 2000 is leap (divisible by 400)");
     a18:	0dc00693          	li	a3,220
     a1c:	00001617          	auipc	a2,0x1
     a20:	a8c60613          	addi	a2,a2,-1396 # 14a8 <malloc+0x12a>
     a24:	00001597          	auipc	a1,0x1
     a28:	1a458593          	addi	a1,a1,420 # 1bc8 <malloc+0x84a>
     a2c:	00001517          	auipc	a0,0x1
     a30:	aac50513          	addi	a0,a0,-1364 # 14d8 <malloc+0x15a>
     a34:	093000ef          	jal	12c6 <printf>
     a38:	4505                	li	a0,1
     a3a:	3ce000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2024, 2) == 29, "year 2024 is leap (divisible by 4)");
     a3e:	0dd00693          	li	a3,221
     a42:	00001617          	auipc	a2,0x1
     a46:	a6660613          	addi	a2,a2,-1434 # 14a8 <malloc+0x12a>
     a4a:	00001597          	auipc	a1,0x1
     a4e:	1a658593          	addi	a1,a1,422 # 1bf0 <malloc+0x872>
     a52:	00001517          	auipc	a0,0x1
     a56:	a8650513          	addi	a0,a0,-1402 # 14d8 <malloc+0x15a>
     a5a:	06d000ef          	jal	12c6 <printf>
     a5e:	4505                	li	a0,1
     a60:	3a8000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2026, 2) == 28, "year 2026 is non-leap");
     a64:	0de00693          	li	a3,222
     a68:	00001617          	auipc	a2,0x1
     a6c:	a4060613          	addi	a2,a2,-1472 # 14a8 <malloc+0x12a>
     a70:	00001597          	auipc	a1,0x1
     a74:	1a858593          	addi	a1,a1,424 # 1c18 <malloc+0x89a>
     a78:	00001517          	auipc	a0,0x1
     a7c:	a6050513          	addi	a0,a0,-1440 # 14d8 <malloc+0x15a>
     a80:	047000ef          	jal	12c6 <printf>
     a84:	4505                	li	a0,1
     a86:	382000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2100, 2) == 28, "year 2100 is non-leap (century rule)");
     a8a:	0df00693          	li	a3,223
     a8e:	00001617          	auipc	a2,0x1
     a92:	a1a60613          	addi	a2,a2,-1510 # 14a8 <malloc+0x12a>
     a96:	00001597          	auipc	a1,0x1
     a9a:	19a58593          	addi	a1,a1,410 # 1c30 <malloc+0x8b2>
     a9e:	00001517          	auipc	a0,0x1
     aa2:	a3a50513          	addi	a0,a0,-1478 # 14d8 <malloc+0x15a>
     aa6:	021000ef          	jal	12c6 <printf>
     aaa:	4505                	li	a0,1
     aac:	35c000ef          	jal	e08 <exit>
  ASSERT(epoch >= 1767225600ULL, "live epoch >= 2026-01-01 00:00:00 UTC");
     ab0:	0e300693          	li	a3,227
     ab4:	00001617          	auipc	a2,0x1
     ab8:	9f460613          	addi	a2,a2,-1548 # 14a8 <malloc+0x12a>
     abc:	00001597          	auipc	a1,0x1
     ac0:	19c58593          	addi	a1,a1,412 # 1c58 <malloc+0x8da>
     ac4:	00001517          	auipc	a0,0x1
     ac8:	a1450513          	addi	a0,a0,-1516 # 14d8 <malloc+0x15a>
     acc:	7fa000ef          	jal	12c6 <printf>
     ad0:	4505                	li	a0,1
     ad2:	336000ef          	jal	e08 <exit>
  ASSERT(t.day <= days_in_month(t.year, t.month),
     ad6:	0e400693          	li	a3,228
     ada:	00001617          	auipc	a2,0x1
     ade:	9ce60613          	addi	a2,a2,-1586 # 14a8 <malloc+0x12a>
     ae2:	00001597          	auipc	a1,0x1
     ae6:	19e58593          	addi	a1,a1,414 # 1c80 <malloc+0x902>
     aea:	00001517          	auipc	a0,0x1
     aee:	9ee50513          	addi	a0,a0,-1554 # 14d8 <malloc+0x15a>
     af2:	7d4000ef          	jal	12c6 <printf>
     af6:	4505                	li	a0,1
     af8:	310000ef          	jal	e08 <exit>

0000000000000afc <main>:

int
main(int argc, char *argv[])
{
     afc:	1141                	addi	sp,sp,-16
     afe:	e406                	sd	ra,8(sp)
     b00:	e022                	sd	s0,0(sp)
     b02:	0800                	addi	s0,sp,16
  printf("=== RUNNING MODULE 6 TEST SUITE (datetest) ===\n");
     b04:	00001517          	auipc	a0,0x1
     b08:	20450513          	addi	a0,a0,516 # 1d08 <malloc+0x98a>
     b0c:	7ba000ef          	jal	12c6 <printf>

  test_syscall_wiring();
     b10:	88bff0ef          	jal	39a <test_syscall_wiring>
  test_rtc_mmio_read();
     b14:	8f3ff0ef          	jal	406 <test_rtc_mmio_read>
  test_valid_year_range();
     b18:	983ff0ef          	jal	49a <test_valid_year_range>
  test_valid_month_range();
     b1c:	a01ff0ef          	jal	51c <test_valid_month_range>
  test_valid_day_range();
     b20:	a7bff0ef          	jal	59a <test_valid_day_range>
  test_valid_hour_range();
     b24:	b31ff0ef          	jal	654 <test_valid_hour_range>
  test_valid_minute_range();
     b28:	ba9ff0ef          	jal	6d0 <test_valid_minute_range>
  test_valid_second_range();
     b2c:	c23ff0ef          	jal	74e <test_valid_second_range>
  test_monotonic_advancement();
     b30:	c9dff0ef          	jal	7cc <test_monotonic_advancement>
  test_null_pointer();
     b34:	dadff0ef          	jal	8e0 <test_null_pointer>
  test_invalid_pointers();
     b38:	df6ff0ef          	jal	12e <test_invalid_pointers>
  test_leap_year_calendar();
     b3c:	e23ff0ef          	jal	95e <test_leap_year_calendar>

  printf("=== ALL MODULE 6 TESTS PASSED ===\n");
     b40:	00001517          	auipc	a0,0x1
     b44:	1f850513          	addi	a0,a0,504 # 1d38 <malloc+0x9ba>
     b48:	77e000ef          	jal	12c6 <printf>
  exit(0);
     b4c:	4501                	li	a0,0
     b4e:	2ba000ef          	jal	e08 <exit>

0000000000000b52 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     b52:	1141                	addi	sp,sp,-16
     b54:	e406                	sd	ra,8(sp)
     b56:	e022                	sd	s0,0(sp)
     b58:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     b5a:	fa3ff0ef          	jal	afc <main>
  exit(r);
     b5e:	2aa000ef          	jal	e08 <exit>

0000000000000b62 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
     b62:	1141                	addi	sp,sp,-16
     b64:	e406                	sd	ra,8(sp)
     b66:	e022                	sd	s0,0(sp)
     b68:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
     b6a:	87aa                	mv	a5,a0
     b6c:	0585                	addi	a1,a1,1
     b6e:	0785                	addi	a5,a5,1
     b70:	fff5c703          	lbu	a4,-1(a1)
     b74:	fee78fa3          	sb	a4,-1(a5)
     b78:	fb75                	bnez	a4,b6c <strcpy+0xa>
    ;
  return os;
}
     b7a:	60a2                	ld	ra,8(sp)
     b7c:	6402                	ld	s0,0(sp)
     b7e:	0141                	addi	sp,sp,16
     b80:	8082                	ret

0000000000000b82 <strcmp>:

int
strcmp(const char *p, const char *q)
{
     b82:	1141                	addi	sp,sp,-16
     b84:	e406                	sd	ra,8(sp)
     b86:	e022                	sd	s0,0(sp)
     b88:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
     b8a:	00054783          	lbu	a5,0(a0)
     b8e:	cb91                	beqz	a5,ba2 <strcmp+0x20>
     b90:	0005c703          	lbu	a4,0(a1)
     b94:	00f71763          	bne	a4,a5,ba2 <strcmp+0x20>
    p++, q++;
     b98:	0505                	addi	a0,a0,1
     b9a:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
     b9c:	00054783          	lbu	a5,0(a0)
     ba0:	fbe5                	bnez	a5,b90 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
     ba2:	0005c503          	lbu	a0,0(a1)
}
     ba6:	40a7853b          	subw	a0,a5,a0
     baa:	60a2                	ld	ra,8(sp)
     bac:	6402                	ld	s0,0(sp)
     bae:	0141                	addi	sp,sp,16
     bb0:	8082                	ret

0000000000000bb2 <strlen>:

uint
strlen(const char *s)
{
     bb2:	1141                	addi	sp,sp,-16
     bb4:	e406                	sd	ra,8(sp)
     bb6:	e022                	sd	s0,0(sp)
     bb8:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
     bba:	00054783          	lbu	a5,0(a0)
     bbe:	cf91                	beqz	a5,bda <strlen+0x28>
     bc0:	00150793          	addi	a5,a0,1
     bc4:	86be                	mv	a3,a5
     bc6:	0785                	addi	a5,a5,1
     bc8:	fff7c703          	lbu	a4,-1(a5)
     bcc:	ff65                	bnez	a4,bc4 <strlen+0x12>
     bce:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
     bd2:	60a2                	ld	ra,8(sp)
     bd4:	6402                	ld	s0,0(sp)
     bd6:	0141                	addi	sp,sp,16
     bd8:	8082                	ret
  for (n = 0; s[n]; n++)
     bda:	4501                	li	a0,0
     bdc:	bfdd                	j	bd2 <strlen+0x20>

0000000000000bde <memset>:

void *
memset(void *dst, int c, uint n)
{
     bde:	1141                	addi	sp,sp,-16
     be0:	e406                	sd	ra,8(sp)
     be2:	e022                	sd	s0,0(sp)
     be4:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
     be6:	ca19                	beqz	a2,bfc <memset+0x1e>
     be8:	87aa                	mv	a5,a0
     bea:	1602                	slli	a2,a2,0x20
     bec:	9201                	srli	a2,a2,0x20
     bee:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     bf2:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
     bf6:	0785                	addi	a5,a5,1
     bf8:	fee79de3          	bne	a5,a4,bf2 <memset+0x14>
  }
  return dst;
}
     bfc:	60a2                	ld	ra,8(sp)
     bfe:	6402                	ld	s0,0(sp)
     c00:	0141                	addi	sp,sp,16
     c02:	8082                	ret

0000000000000c04 <strchr>:

char *
strchr(const char *s, char c)
{
     c04:	1141                	addi	sp,sp,-16
     c06:	e406                	sd	ra,8(sp)
     c08:	e022                	sd	s0,0(sp)
     c0a:	0800                	addi	s0,sp,16
  for (; *s; s++)
     c0c:	00054783          	lbu	a5,0(a0)
     c10:	cf81                	beqz	a5,c28 <strchr+0x24>
    if (*s == c)
     c12:	00f58763          	beq	a1,a5,c20 <strchr+0x1c>
  for (; *s; s++)
     c16:	0505                	addi	a0,a0,1
     c18:	00054783          	lbu	a5,0(a0)
     c1c:	fbfd                	bnez	a5,c12 <strchr+0xe>
      return (char *)s;
  return 0;
     c1e:	4501                	li	a0,0
}
     c20:	60a2                	ld	ra,8(sp)
     c22:	6402                	ld	s0,0(sp)
     c24:	0141                	addi	sp,sp,16
     c26:	8082                	ret
  return 0;
     c28:	4501                	li	a0,0
     c2a:	bfdd                	j	c20 <strchr+0x1c>

0000000000000c2c <gets>:

char *
gets(char *buf, int max)
{
     c2c:	711d                	addi	sp,sp,-96
     c2e:	ec86                	sd	ra,88(sp)
     c30:	e8a2                	sd	s0,80(sp)
     c32:	e4a6                	sd	s1,72(sp)
     c34:	e0ca                	sd	s2,64(sp)
     c36:	fc4e                	sd	s3,56(sp)
     c38:	f852                	sd	s4,48(sp)
     c3a:	f456                	sd	s5,40(sp)
     c3c:	f05a                	sd	s6,32(sp)
     c3e:	ec5e                	sd	s7,24(sp)
     c40:	e862                	sd	s8,16(sp)
     c42:	1080                	addi	s0,sp,96
     c44:	8baa                	mv	s7,a0
     c46:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
     c48:	892a                	mv	s2,a0
     c4a:	4481                	li	s1,0
    cc = read(0, &c, 1);
     c4c:	faf40b13          	addi	s6,s0,-81
     c50:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
     c52:	8c26                	mv	s8,s1
     c54:	0014899b          	addiw	s3,s1,1
     c58:	84ce                	mv	s1,s3
     c5a:	0349d463          	bge	s3,s4,c82 <gets+0x56>
    cc = read(0, &c, 1);
     c5e:	8656                	mv	a2,s5
     c60:	85da                	mv	a1,s6
     c62:	4501                	li	a0,0
     c64:	1bc000ef          	jal	e20 <read>
    if (cc < 1)
     c68:	00a05d63          	blez	a0,c82 <gets+0x56>
      break;
    buf[i++] = c;
     c6c:	faf44783          	lbu	a5,-81(s0)
     c70:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
     c74:	0905                	addi	s2,s2,1
     c76:	ff678713          	addi	a4,a5,-10
     c7a:	c319                	beqz	a4,c80 <gets+0x54>
     c7c:	17cd                	addi	a5,a5,-13
     c7e:	fbf1                	bnez	a5,c52 <gets+0x26>
    buf[i++] = c;
     c80:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
     c82:	9c5e                	add	s8,s8,s7
     c84:	000c0023          	sb	zero,0(s8)
  return buf;
}
     c88:	855e                	mv	a0,s7
     c8a:	60e6                	ld	ra,88(sp)
     c8c:	6446                	ld	s0,80(sp)
     c8e:	64a6                	ld	s1,72(sp)
     c90:	6906                	ld	s2,64(sp)
     c92:	79e2                	ld	s3,56(sp)
     c94:	7a42                	ld	s4,48(sp)
     c96:	7aa2                	ld	s5,40(sp)
     c98:	7b02                	ld	s6,32(sp)
     c9a:	6be2                	ld	s7,24(sp)
     c9c:	6c42                	ld	s8,16(sp)
     c9e:	6125                	addi	sp,sp,96
     ca0:	8082                	ret

0000000000000ca2 <stat>:

int
stat(const char *n, struct stat *st)
{
     ca2:	1101                	addi	sp,sp,-32
     ca4:	ec06                	sd	ra,24(sp)
     ca6:	e822                	sd	s0,16(sp)
     ca8:	e04a                	sd	s2,0(sp)
     caa:	1000                	addi	s0,sp,32
     cac:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     cae:	4581                	li	a1,0
     cb0:	198000ef          	jal	e48 <open>
  if (fd < 0)
     cb4:	02054263          	bltz	a0,cd8 <stat+0x36>
     cb8:	e426                	sd	s1,8(sp)
     cba:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     cbc:	85ca                	mv	a1,s2
     cbe:	1a2000ef          	jal	e60 <fstat>
     cc2:	892a                	mv	s2,a0
  close(fd);
     cc4:	8526                	mv	a0,s1
     cc6:	16a000ef          	jal	e30 <close>
  return r;
     cca:	64a2                	ld	s1,8(sp)
}
     ccc:	854a                	mv	a0,s2
     cce:	60e2                	ld	ra,24(sp)
     cd0:	6442                	ld	s0,16(sp)
     cd2:	6902                	ld	s2,0(sp)
     cd4:	6105                	addi	sp,sp,32
     cd6:	8082                	ret
    return -1;
     cd8:	57fd                	li	a5,-1
     cda:	893e                	mv	s2,a5
     cdc:	bfc5                	j	ccc <stat+0x2a>

0000000000000cde <atoi>:

int
atoi(const char *s)
{
     cde:	1141                	addi	sp,sp,-16
     ce0:	e406                	sd	ra,8(sp)
     ce2:	e022                	sd	s0,0(sp)
     ce4:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
     ce6:	00054683          	lbu	a3,0(a0)
     cea:	fd06879b          	addiw	a5,a3,-48
     cee:	0ff7f793          	zext.b	a5,a5
     cf2:	4625                	li	a2,9
     cf4:	02f66963          	bltu	a2,a5,d26 <atoi+0x48>
     cf8:	872a                	mv	a4,a0
  n = 0;
     cfa:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
     cfc:	0705                	addi	a4,a4,1
     cfe:	0025179b          	slliw	a5,a0,0x2
     d02:	9fa9                	addw	a5,a5,a0
     d04:	0017979b          	slliw	a5,a5,0x1
     d08:	9fb5                	addw	a5,a5,a3
     d0a:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
     d0e:	00074683          	lbu	a3,0(a4)
     d12:	fd06879b          	addiw	a5,a3,-48
     d16:	0ff7f793          	zext.b	a5,a5
     d1a:	fef671e3          	bgeu	a2,a5,cfc <atoi+0x1e>
  return n;
}
     d1e:	60a2                	ld	ra,8(sp)
     d20:	6402                	ld	s0,0(sp)
     d22:	0141                	addi	sp,sp,16
     d24:	8082                	ret
  n = 0;
     d26:	4501                	li	a0,0
     d28:	bfdd                	j	d1e <atoi+0x40>

0000000000000d2a <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
     d2a:	1141                	addi	sp,sp,-16
     d2c:	e406                	sd	ra,8(sp)
     d2e:	e022                	sd	s0,0(sp)
     d30:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     d32:	02b57563          	bgeu	a0,a1,d5c <memmove+0x32>
    while (n-- > 0)
     d36:	00c05f63          	blez	a2,d54 <memmove+0x2a>
     d3a:	1602                	slli	a2,a2,0x20
     d3c:	9201                	srli	a2,a2,0x20
     d3e:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     d42:	872a                	mv	a4,a0
      *dst++ = *src++;
     d44:	0585                	addi	a1,a1,1
     d46:	0705                	addi	a4,a4,1
     d48:	fff5c683          	lbu	a3,-1(a1)
     d4c:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
     d50:	fee79ae3          	bne	a5,a4,d44 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     d54:	60a2                	ld	ra,8(sp)
     d56:	6402                	ld	s0,0(sp)
     d58:	0141                	addi	sp,sp,16
     d5a:	8082                	ret
    while (n-- > 0)
     d5c:	fec05ce3          	blez	a2,d54 <memmove+0x2a>
    dst += n;
     d60:	00c50733          	add	a4,a0,a2
    src += n;
     d64:	95b2                	add	a1,a1,a2
     d66:	fff6079b          	addiw	a5,a2,-1
     d6a:	1782                	slli	a5,a5,0x20
     d6c:	9381                	srli	a5,a5,0x20
     d6e:	fff7c793          	not	a5,a5
     d72:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     d74:	15fd                	addi	a1,a1,-1
     d76:	177d                	addi	a4,a4,-1
     d78:	0005c683          	lbu	a3,0(a1)
     d7c:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
     d80:	fef71ae3          	bne	a4,a5,d74 <memmove+0x4a>
     d84:	bfc1                	j	d54 <memmove+0x2a>

0000000000000d86 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     d86:	1141                	addi	sp,sp,-16
     d88:	e406                	sd	ra,8(sp)
     d8a:	e022                	sd	s0,0(sp)
     d8c:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     d8e:	c61d                	beqz	a2,dbc <memcmp+0x36>
     d90:	1602                	slli	a2,a2,0x20
     d92:	9201                	srli	a2,a2,0x20
     d94:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
     d98:	00054783          	lbu	a5,0(a0)
     d9c:	0005c703          	lbu	a4,0(a1)
     da0:	00e79863          	bne	a5,a4,db0 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
     da4:	0505                	addi	a0,a0,1
    p2++;
     da6:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     da8:	fed518e3          	bne	a0,a3,d98 <memcmp+0x12>
  }
  return 0;
     dac:	4501                	li	a0,0
     dae:	a019                	j	db4 <memcmp+0x2e>
      return *p1 - *p2;
     db0:	40e7853b          	subw	a0,a5,a4
}
     db4:	60a2                	ld	ra,8(sp)
     db6:	6402                	ld	s0,0(sp)
     db8:	0141                	addi	sp,sp,16
     dba:	8082                	ret
  return 0;
     dbc:	4501                	li	a0,0
     dbe:	bfdd                	j	db4 <memcmp+0x2e>

0000000000000dc0 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     dc0:	1141                	addi	sp,sp,-16
     dc2:	e406                	sd	ra,8(sp)
     dc4:	e022                	sd	s0,0(sp)
     dc6:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     dc8:	f63ff0ef          	jal	d2a <memmove>
}
     dcc:	60a2                	ld	ra,8(sp)
     dce:	6402                	ld	s0,0(sp)
     dd0:	0141                	addi	sp,sp,16
     dd2:	8082                	ret

0000000000000dd4 <sbrk>:

char *
sbrk(int n)
{
     dd4:	1141                	addi	sp,sp,-16
     dd6:	e406                	sd	ra,8(sp)
     dd8:	e022                	sd	s0,0(sp)
     dda:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     ddc:	4585                	li	a1,1
     dde:	0b2000ef          	jal	e90 <sys_sbrk>
}
     de2:	60a2                	ld	ra,8(sp)
     de4:	6402                	ld	s0,0(sp)
     de6:	0141                	addi	sp,sp,16
     de8:	8082                	ret

0000000000000dea <sbrklazy>:

char *
sbrklazy(int n)
{
     dea:	1141                	addi	sp,sp,-16
     dec:	e406                	sd	ra,8(sp)
     dee:	e022                	sd	s0,0(sp)
     df0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     df2:	4589                	li	a1,2
     df4:	09c000ef          	jal	e90 <sys_sbrk>
}
     df8:	60a2                	ld	ra,8(sp)
     dfa:	6402                	ld	s0,0(sp)
     dfc:	0141                	addi	sp,sp,16
     dfe:	8082                	ret

0000000000000e00 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     e00:	4885                	li	a7,1
 ecall
     e02:	00000073          	ecall
 ret
     e06:	8082                	ret

0000000000000e08 <exit>:
.global exit
exit:
 li a7, SYS_exit
     e08:	4889                	li	a7,2
 ecall
     e0a:	00000073          	ecall
 ret
     e0e:	8082                	ret

0000000000000e10 <wait>:
.global wait
wait:
 li a7, SYS_wait
     e10:	488d                	li	a7,3
 ecall
     e12:	00000073          	ecall
 ret
     e16:	8082                	ret

0000000000000e18 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     e18:	4891                	li	a7,4
 ecall
     e1a:	00000073          	ecall
 ret
     e1e:	8082                	ret

0000000000000e20 <read>:
.global read
read:
 li a7, SYS_read
     e20:	4895                	li	a7,5
 ecall
     e22:	00000073          	ecall
 ret
     e26:	8082                	ret

0000000000000e28 <write>:
.global write
write:
 li a7, SYS_write
     e28:	48c1                	li	a7,16
 ecall
     e2a:	00000073          	ecall
 ret
     e2e:	8082                	ret

0000000000000e30 <close>:
.global close
close:
 li a7, SYS_close
     e30:	48d5                	li	a7,21
 ecall
     e32:	00000073          	ecall
 ret
     e36:	8082                	ret

0000000000000e38 <kill>:
.global kill
kill:
 li a7, SYS_kill
     e38:	4899                	li	a7,6
 ecall
     e3a:	00000073          	ecall
 ret
     e3e:	8082                	ret

0000000000000e40 <exec>:
.global exec
exec:
 li a7, SYS_exec
     e40:	489d                	li	a7,7
 ecall
     e42:	00000073          	ecall
 ret
     e46:	8082                	ret

0000000000000e48 <open>:
.global open
open:
 li a7, SYS_open
     e48:	48bd                	li	a7,15
 ecall
     e4a:	00000073          	ecall
 ret
     e4e:	8082                	ret

0000000000000e50 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     e50:	48c5                	li	a7,17
 ecall
     e52:	00000073          	ecall
 ret
     e56:	8082                	ret

0000000000000e58 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     e58:	48c9                	li	a7,18
 ecall
     e5a:	00000073          	ecall
 ret
     e5e:	8082                	ret

0000000000000e60 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     e60:	48a1                	li	a7,8
 ecall
     e62:	00000073          	ecall
 ret
     e66:	8082                	ret

0000000000000e68 <link>:
.global link
link:
 li a7, SYS_link
     e68:	48cd                	li	a7,19
 ecall
     e6a:	00000073          	ecall
 ret
     e6e:	8082                	ret

0000000000000e70 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     e70:	48d1                	li	a7,20
 ecall
     e72:	00000073          	ecall
 ret
     e76:	8082                	ret

0000000000000e78 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     e78:	48a5                	li	a7,9
 ecall
     e7a:	00000073          	ecall
 ret
     e7e:	8082                	ret

0000000000000e80 <dup>:
.global dup
dup:
 li a7, SYS_dup
     e80:	48a9                	li	a7,10
 ecall
     e82:	00000073          	ecall
 ret
     e86:	8082                	ret

0000000000000e88 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     e88:	48ad                	li	a7,11
 ecall
     e8a:	00000073          	ecall
 ret
     e8e:	8082                	ret

0000000000000e90 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     e90:	48b1                	li	a7,12
 ecall
     e92:	00000073          	ecall
 ret
     e96:	8082                	ret

0000000000000e98 <pause>:
.global pause
pause:
 li a7, SYS_pause
     e98:	48b5                	li	a7,13
 ecall
     e9a:	00000073          	ecall
 ret
     e9e:	8082                	ret

0000000000000ea0 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     ea0:	48b9                	li	a7,14
 ecall
     ea2:	00000073          	ecall
 ret
     ea6:	8082                	ret

0000000000000ea8 <sync>:
.global sync
sync:
 li a7, SYS_sync
     ea8:	48d9                	li	a7,22
 ecall
     eaa:	00000073          	ecall
 ret
     eae:	8082                	ret

0000000000000eb0 <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
     eb0:	48dd                	li	a7,23
 ecall
     eb2:	00000073          	ecall
 ret
     eb6:	8082                	ret

0000000000000eb8 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
     eb8:	48e1                	li	a7,24
 ecall
     eba:	00000073          	ecall
 ret
     ebe:	8082                	ret

0000000000000ec0 <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
     ec0:	48e5                	li	a7,25
 ecall
     ec2:	00000073          	ecall
 ret
     ec6:	8082                	ret

0000000000000ec8 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
     ec8:	48e9                	li	a7,26
 ecall
     eca:	00000073          	ecall
 ret
     ece:	8082                	ret

0000000000000ed0 <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
     ed0:	48ed                	li	a7,27
 ecall
     ed2:	00000073          	ecall
 ret
     ed6:	8082                	ret

0000000000000ed8 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
     ed8:	48f1                	li	a7,28
 ecall
     eda:	00000073          	ecall
 ret
     ede:	8082                	ret

0000000000000ee0 <klog>:
.global klog
klog:
 li a7, SYS_klog
     ee0:	48f5                	li	a7,29
 ecall
     ee2:	00000073          	ecall
 ret
     ee6:	8082                	ret

0000000000000ee8 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
     ee8:	48f9                	li	a7,30
 ecall
     eea:	00000073          	ecall
 ret
     eee:	8082                	ret

0000000000000ef0 <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
     ef0:	48fd                	li	a7,31
 ecall
     ef2:	00000073          	ecall
 ret
     ef6:	8082                	ret

0000000000000ef8 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
     ef8:	02000893          	li	a7,32
 ecall
     efc:	00000073          	ecall
 ret
     f00:	8082                	ret

0000000000000f02 <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
     f02:	02100893          	li	a7,33
 ecall
     f06:	00000073          	ecall
 ret
     f0a:	8082                	ret

0000000000000f0c <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
     f0c:	02200893          	li	a7,34
 ecall
     f10:	00000073          	ecall
 ret
     f14:	8082                	ret

0000000000000f16 <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
     f16:	02300893          	li	a7,35
 ecall
     f1a:	00000073          	ecall
 ret
     f1e:	8082                	ret

0000000000000f20 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     f20:	1101                	addi	sp,sp,-32
     f22:	ec06                	sd	ra,24(sp)
     f24:	e822                	sd	s0,16(sp)
     f26:	1000                	addi	s0,sp,32
     f28:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     f2c:	4605                	li	a2,1
     f2e:	fef40593          	addi	a1,s0,-17
     f32:	ef7ff0ef          	jal	e28 <write>
}
     f36:	60e2                	ld	ra,24(sp)
     f38:	6442                	ld	s0,16(sp)
     f3a:	6105                	addi	sp,sp,32
     f3c:	8082                	ret

0000000000000f3e <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     f3e:	715d                	addi	sp,sp,-80
     f40:	e486                	sd	ra,72(sp)
     f42:	e0a2                	sd	s0,64(sp)
     f44:	f84a                	sd	s2,48(sp)
     f46:	f44e                	sd	s3,40(sp)
     f48:	0880                	addi	s0,sp,80
     f4a:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     f4c:	c6d1                	beqz	a3,fd8 <printint+0x9a>
     f4e:	0805d563          	bgez	a1,fd8 <printint+0x9a>
    neg = 1;
    x = -xx;
     f52:	40b005b3          	neg	a1,a1
    neg = 1;
     f56:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     f58:	fb840993          	addi	s3,s0,-72
  neg = 0;
     f5c:	86ce                	mv	a3,s3
  i = 0;
     f5e:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     f60:	00001817          	auipc	a6,0x1
     f64:	e3880813          	addi	a6,a6,-456 # 1d98 <digits>
     f68:	88ba                	mv	a7,a4
     f6a:	0017051b          	addiw	a0,a4,1
     f6e:	872a                	mv	a4,a0
     f70:	02c5f7b3          	remu	a5,a1,a2
     f74:	97c2                	add	a5,a5,a6
     f76:	0007c783          	lbu	a5,0(a5)
     f7a:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     f7e:	87ae                	mv	a5,a1
     f80:	02c5d5b3          	divu	a1,a1,a2
     f84:	0685                	addi	a3,a3,1
     f86:	fec7f1e3          	bgeu	a5,a2,f68 <printint+0x2a>
  if (neg)
     f8a:	00030c63          	beqz	t1,fa2 <printint+0x64>
    buf[i++] = '-';
     f8e:	fd050793          	addi	a5,a0,-48
     f92:	00878533          	add	a0,a5,s0
     f96:	02d00793          	li	a5,45
     f9a:	fef50423          	sb	a5,-24(a0)
     f9e:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     fa2:	02e05563          	blez	a4,fcc <printint+0x8e>
     fa6:	fc26                	sd	s1,56(sp)
     fa8:	377d                	addiw	a4,a4,-1
     faa:	00e984b3          	add	s1,s3,a4
     fae:	19fd                	addi	s3,s3,-1
     fb0:	99ba                	add	s3,s3,a4
     fb2:	1702                	slli	a4,a4,0x20
     fb4:	9301                	srli	a4,a4,0x20
     fb6:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     fba:	0004c583          	lbu	a1,0(s1)
     fbe:	854a                	mv	a0,s2
     fc0:	f61ff0ef          	jal	f20 <putc>
  while (--i >= 0)
     fc4:	14fd                	addi	s1,s1,-1
     fc6:	ff349ae3          	bne	s1,s3,fba <printint+0x7c>
     fca:	74e2                	ld	s1,56(sp)
}
     fcc:	60a6                	ld	ra,72(sp)
     fce:	6406                	ld	s0,64(sp)
     fd0:	7942                	ld	s2,48(sp)
     fd2:	79a2                	ld	s3,40(sp)
     fd4:	6161                	addi	sp,sp,80
     fd6:	8082                	ret
  neg = 0;
     fd8:	4301                	li	t1,0
     fda:	bfbd                	j	f58 <printint+0x1a>

0000000000000fdc <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     fdc:	711d                	addi	sp,sp,-96
     fde:	ec86                	sd	ra,88(sp)
     fe0:	e8a2                	sd	s0,80(sp)
     fe2:	e4a6                	sd	s1,72(sp)
     fe4:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     fe6:	0005c483          	lbu	s1,0(a1)
     fea:	22048363          	beqz	s1,1210 <vprintf+0x234>
     fee:	e0ca                	sd	s2,64(sp)
     ff0:	fc4e                	sd	s3,56(sp)
     ff2:	f852                	sd	s4,48(sp)
     ff4:	f456                	sd	s5,40(sp)
     ff6:	f05a                	sd	s6,32(sp)
     ff8:	ec5e                	sd	s7,24(sp)
     ffa:	e862                	sd	s8,16(sp)
     ffc:	8b2a                	mv	s6,a0
     ffe:	8a2e                	mv	s4,a1
    1000:	8bb2                	mv	s7,a2
  state = 0;
    1002:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1004:	4901                	li	s2,0
    1006:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1008:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    100c:	06400c13          	li	s8,100
    1010:	a00d                	j	1032 <vprintf+0x56>
        putc(fd, c0);
    1012:	85a6                	mv	a1,s1
    1014:	855a                	mv	a0,s6
    1016:	f0bff0ef          	jal	f20 <putc>
    101a:	a019                	j	1020 <vprintf+0x44>
    } else if (state == '%') {
    101c:	03598363          	beq	s3,s5,1042 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1020:	0019079b          	addiw	a5,s2,1
    1024:	893e                	mv	s2,a5
    1026:	873e                	mv	a4,a5
    1028:	97d2                	add	a5,a5,s4
    102a:	0007c483          	lbu	s1,0(a5)
    102e:	1c048a63          	beqz	s1,1202 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    1032:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1036:	fe0993e3          	bnez	s3,101c <vprintf+0x40>
      if (c0 == '%') {
    103a:	fd579ce3          	bne	a5,s5,1012 <vprintf+0x36>
        state = '%';
    103e:	89be                	mv	s3,a5
    1040:	b7c5                	j	1020 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    1042:	00ea06b3          	add	a3,s4,a4
    1046:	0016c603          	lbu	a2,1(a3)
      if (c1)
    104a:	1c060863          	beqz	a2,121a <vprintf+0x23e>
      if (c0 == 'd') {
    104e:	03878763          	beq	a5,s8,107c <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    1052:	f9478693          	addi	a3,a5,-108
    1056:	0016b693          	seqz	a3,a3
    105a:	f9c60593          	addi	a1,a2,-100
    105e:	e99d                	bnez	a1,1094 <vprintf+0xb8>
    1060:	ca95                	beqz	a3,1094 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1062:	008b8493          	addi	s1,s7,8
    1066:	4685                	li	a3,1
    1068:	4629                	li	a2,10
    106a:	000bb583          	ld	a1,0(s7)
    106e:	855a                	mv	a0,s6
    1070:	ecfff0ef          	jal	f3e <printint>
        i += 1;
    1074:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1076:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1078:	4981                	li	s3,0
    107a:	b75d                	j	1020 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    107c:	008b8493          	addi	s1,s7,8
    1080:	4685                	li	a3,1
    1082:	4629                	li	a2,10
    1084:	000ba583          	lw	a1,0(s7)
    1088:	855a                	mv	a0,s6
    108a:	eb5ff0ef          	jal	f3e <printint>
    108e:	8ba6                	mv	s7,s1
      state = 0;
    1090:	4981                	li	s3,0
    1092:	b779                	j	1020 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1094:	9752                	add	a4,a4,s4
    1096:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    109a:	f9460713          	addi	a4,a2,-108
    109e:	00173713          	seqz	a4,a4
    10a2:	8f75                	and	a4,a4,a3
    10a4:	f9c58513          	addi	a0,a1,-100
    10a8:	18051363          	bnez	a0,122e <vprintf+0x252>
    10ac:	18070163          	beqz	a4,122e <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    10b0:	008b8493          	addi	s1,s7,8
    10b4:	4685                	li	a3,1
    10b6:	4629                	li	a2,10
    10b8:	000bb583          	ld	a1,0(s7)
    10bc:	855a                	mv	a0,s6
    10be:	e81ff0ef          	jal	f3e <printint>
        i += 2;
    10c2:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    10c4:	8ba6                	mv	s7,s1
      state = 0;
    10c6:	4981                	li	s3,0
        i += 2;
    10c8:	bfa1                	j	1020 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    10ca:	008b8493          	addi	s1,s7,8
    10ce:	4681                	li	a3,0
    10d0:	4629                	li	a2,10
    10d2:	000be583          	lwu	a1,0(s7)
    10d6:	855a                	mv	a0,s6
    10d8:	e67ff0ef          	jal	f3e <printint>
    10dc:	8ba6                	mv	s7,s1
      state = 0;
    10de:	4981                	li	s3,0
    10e0:	b781                	j	1020 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    10e2:	008b8493          	addi	s1,s7,8
    10e6:	4681                	li	a3,0
    10e8:	4629                	li	a2,10
    10ea:	000bb583          	ld	a1,0(s7)
    10ee:	855a                	mv	a0,s6
    10f0:	e4fff0ef          	jal	f3e <printint>
        i += 1;
    10f4:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    10f6:	8ba6                	mv	s7,s1
      state = 0;
    10f8:	4981                	li	s3,0
    10fa:	b71d                	j	1020 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    10fc:	008b8493          	addi	s1,s7,8
    1100:	4681                	li	a3,0
    1102:	4629                	li	a2,10
    1104:	000bb583          	ld	a1,0(s7)
    1108:	855a                	mv	a0,s6
    110a:	e35ff0ef          	jal	f3e <printint>
        i += 2;
    110e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1110:	8ba6                	mv	s7,s1
      state = 0;
    1112:	4981                	li	s3,0
        i += 2;
    1114:	b731                	j	1020 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1116:	008b8493          	addi	s1,s7,8
    111a:	4681                	li	a3,0
    111c:	4641                	li	a2,16
    111e:	000be583          	lwu	a1,0(s7)
    1122:	855a                	mv	a0,s6
    1124:	e1bff0ef          	jal	f3e <printint>
    1128:	8ba6                	mv	s7,s1
      state = 0;
    112a:	4981                	li	s3,0
    112c:	bdd5                	j	1020 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    112e:	008b8493          	addi	s1,s7,8
    1132:	4681                	li	a3,0
    1134:	4641                	li	a2,16
    1136:	000bb583          	ld	a1,0(s7)
    113a:	855a                	mv	a0,s6
    113c:	e03ff0ef          	jal	f3e <printint>
        i += 1;
    1140:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1142:	8ba6                	mv	s7,s1
      state = 0;
    1144:	4981                	li	s3,0
    1146:	bde9                	j	1020 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1148:	008b8493          	addi	s1,s7,8
    114c:	4681                	li	a3,0
    114e:	4641                	li	a2,16
    1150:	000bb583          	ld	a1,0(s7)
    1154:	855a                	mv	a0,s6
    1156:	de9ff0ef          	jal	f3e <printint>
        i += 2;
    115a:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    115c:	8ba6                	mv	s7,s1
      state = 0;
    115e:	4981                	li	s3,0
        i += 2;
    1160:	b5c1                	j	1020 <vprintf+0x44>
    1162:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1164:	008b8793          	addi	a5,s7,8
    1168:	8cbe                	mv	s9,a5
    116a:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    116e:	03000593          	li	a1,48
    1172:	855a                	mv	a0,s6
    1174:	dadff0ef          	jal	f20 <putc>
  putc(fd, 'x');
    1178:	07800593          	li	a1,120
    117c:	855a                	mv	a0,s6
    117e:	da3ff0ef          	jal	f20 <putc>
    1182:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1184:	00001b97          	auipc	s7,0x1
    1188:	c14b8b93          	addi	s7,s7,-1004 # 1d98 <digits>
    118c:	03c9d793          	srli	a5,s3,0x3c
    1190:	97de                	add	a5,a5,s7
    1192:	0007c583          	lbu	a1,0(a5)
    1196:	855a                	mv	a0,s6
    1198:	d89ff0ef          	jal	f20 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    119c:	0992                	slli	s3,s3,0x4
    119e:	34fd                	addiw	s1,s1,-1
    11a0:	f4f5                	bnez	s1,118c <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    11a2:	8be6                	mv	s7,s9
      state = 0;
    11a4:	4981                	li	s3,0
    11a6:	6ca2                	ld	s9,8(sp)
    11a8:	bda5                	j	1020 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    11aa:	008b8493          	addi	s1,s7,8
    11ae:	000bc583          	lbu	a1,0(s7)
    11b2:	855a                	mv	a0,s6
    11b4:	d6dff0ef          	jal	f20 <putc>
    11b8:	8ba6                	mv	s7,s1
      state = 0;
    11ba:	4981                	li	s3,0
    11bc:	b595                	j	1020 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    11be:	008b8993          	addi	s3,s7,8
    11c2:	000bb483          	ld	s1,0(s7)
    11c6:	cc91                	beqz	s1,11e2 <vprintf+0x206>
        for (; *s; s++)
    11c8:	0004c583          	lbu	a1,0(s1)
    11cc:	c985                	beqz	a1,11fc <vprintf+0x220>
          putc(fd, *s);
    11ce:	855a                	mv	a0,s6
    11d0:	d51ff0ef          	jal	f20 <putc>
        for (; *s; s++)
    11d4:	0485                	addi	s1,s1,1
    11d6:	0004c583          	lbu	a1,0(s1)
    11da:	f9f5                	bnez	a1,11ce <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    11dc:	8bce                	mv	s7,s3
      state = 0;
    11de:	4981                	li	s3,0
    11e0:	b581                	j	1020 <vprintf+0x44>
          s = "(null)";
    11e2:	00001497          	auipc	s1,0x1
    11e6:	b7e48493          	addi	s1,s1,-1154 # 1d60 <malloc+0x9e2>
        for (; *s; s++)
    11ea:	02800593          	li	a1,40
    11ee:	b7c5                	j	11ce <vprintf+0x1f2>
        putc(fd, '%');
    11f0:	85be                	mv	a1,a5
    11f2:	855a                	mv	a0,s6
    11f4:	d2dff0ef          	jal	f20 <putc>
      state = 0;
    11f8:	4981                	li	s3,0
    11fa:	b51d                	j	1020 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    11fc:	8bce                	mv	s7,s3
      state = 0;
    11fe:	4981                	li	s3,0
    1200:	b505                	j	1020 <vprintf+0x44>
    1202:	6906                	ld	s2,64(sp)
    1204:	79e2                	ld	s3,56(sp)
    1206:	7a42                	ld	s4,48(sp)
    1208:	7aa2                	ld	s5,40(sp)
    120a:	7b02                	ld	s6,32(sp)
    120c:	6be2                	ld	s7,24(sp)
    120e:	6c42                	ld	s8,16(sp)
    }
  }
}
    1210:	60e6                	ld	ra,88(sp)
    1212:	6446                	ld	s0,80(sp)
    1214:	64a6                	ld	s1,72(sp)
    1216:	6125                	addi	sp,sp,96
    1218:	8082                	ret
      if (c0 == 'd') {
    121a:	06400713          	li	a4,100
    121e:	e4e78fe3          	beq	a5,a4,107c <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    1222:	f9478693          	addi	a3,a5,-108
    1226:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    122a:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    122c:	4701                	li	a4,0
      } else if (c0 == 'u') {
    122e:	07500513          	li	a0,117
    1232:	e8a78ce3          	beq	a5,a0,10ca <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    1236:	f8b60513          	addi	a0,a2,-117
    123a:	e119                	bnez	a0,1240 <vprintf+0x264>
    123c:	ea0693e3          	bnez	a3,10e2 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    1240:	f8b58513          	addi	a0,a1,-117
    1244:	e119                	bnez	a0,124a <vprintf+0x26e>
    1246:	ea071be3          	bnez	a4,10fc <vprintf+0x120>
      } else if (c0 == 'x') {
    124a:	07800513          	li	a0,120
    124e:	eca784e3          	beq	a5,a0,1116 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    1252:	f8860613          	addi	a2,a2,-120
    1256:	e219                	bnez	a2,125c <vprintf+0x280>
    1258:	ec069be3          	bnez	a3,112e <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    125c:	f8858593          	addi	a1,a1,-120
    1260:	e199                	bnez	a1,1266 <vprintf+0x28a>
    1262:	ee0713e3          	bnez	a4,1148 <vprintf+0x16c>
      } else if (c0 == 'p') {
    1266:	07000713          	li	a4,112
    126a:	eee78ce3          	beq	a5,a4,1162 <vprintf+0x186>
      } else if (c0 == 'c') {
    126e:	06300713          	li	a4,99
    1272:	f2e78ce3          	beq	a5,a4,11aa <vprintf+0x1ce>
      } else if (c0 == 's') {
    1276:	07300713          	li	a4,115
    127a:	f4e782e3          	beq	a5,a4,11be <vprintf+0x1e2>
      } else if (c0 == '%') {
    127e:	02500713          	li	a4,37
    1282:	f6e787e3          	beq	a5,a4,11f0 <vprintf+0x214>
        putc(fd, '%');
    1286:	02500593          	li	a1,37
    128a:	855a                	mv	a0,s6
    128c:	c95ff0ef          	jal	f20 <putc>
        putc(fd, c0);
    1290:	85a6                	mv	a1,s1
    1292:	855a                	mv	a0,s6
    1294:	c8dff0ef          	jal	f20 <putc>
      state = 0;
    1298:	4981                	li	s3,0
    129a:	b359                	j	1020 <vprintf+0x44>

000000000000129c <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    129c:	715d                	addi	sp,sp,-80
    129e:	ec06                	sd	ra,24(sp)
    12a0:	e822                	sd	s0,16(sp)
    12a2:	1000                	addi	s0,sp,32
    12a4:	e010                	sd	a2,0(s0)
    12a6:	e414                	sd	a3,8(s0)
    12a8:	e818                	sd	a4,16(s0)
    12aa:	ec1c                	sd	a5,24(s0)
    12ac:	03043023          	sd	a6,32(s0)
    12b0:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    12b4:	8622                	mv	a2,s0
    12b6:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    12ba:	d23ff0ef          	jal	fdc <vprintf>
}
    12be:	60e2                	ld	ra,24(sp)
    12c0:	6442                	ld	s0,16(sp)
    12c2:	6161                	addi	sp,sp,80
    12c4:	8082                	ret

00000000000012c6 <printf>:

void
printf(const char *fmt, ...)
{
    12c6:	711d                	addi	sp,sp,-96
    12c8:	ec06                	sd	ra,24(sp)
    12ca:	e822                	sd	s0,16(sp)
    12cc:	1000                	addi	s0,sp,32
    12ce:	e40c                	sd	a1,8(s0)
    12d0:	e810                	sd	a2,16(s0)
    12d2:	ec14                	sd	a3,24(s0)
    12d4:	f018                	sd	a4,32(s0)
    12d6:	f41c                	sd	a5,40(s0)
    12d8:	03043823          	sd	a6,48(s0)
    12dc:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    12e0:	00840613          	addi	a2,s0,8
    12e4:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    12e8:	85aa                	mv	a1,a0
    12ea:	4505                	li	a0,1
    12ec:	cf1ff0ef          	jal	fdc <vprintf>
}
    12f0:	60e2                	ld	ra,24(sp)
    12f2:	6442                	ld	s0,16(sp)
    12f4:	6125                	addi	sp,sp,96
    12f6:	8082                	ret

00000000000012f8 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    12f8:	1141                	addi	sp,sp,-16
    12fa:	e406                	sd	ra,8(sp)
    12fc:	e022                	sd	s0,0(sp)
    12fe:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    1300:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1304:	00002797          	auipc	a5,0x2
    1308:	cfc7b783          	ld	a5,-772(a5) # 3000 <freep>
    130c:	a039                	j	131a <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    130e:	6398                	ld	a4,0(a5)
    1310:	00e7e463          	bltu	a5,a4,1318 <free+0x20>
    1314:	00e6ea63          	bltu	a3,a4,1328 <free+0x30>
{
    1318:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    131a:	fed7fae3          	bgeu	a5,a3,130e <free+0x16>
    131e:	6398                	ld	a4,0(a5)
    1320:	00e6e463          	bltu	a3,a4,1328 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1324:	fee7eae3          	bltu	a5,a4,1318 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    1328:	ff852583          	lw	a1,-8(a0)
    132c:	6390                	ld	a2,0(a5)
    132e:	02059813          	slli	a6,a1,0x20
    1332:	01c85713          	srli	a4,a6,0x1c
    1336:	9736                	add	a4,a4,a3
    1338:	02e60563          	beq	a2,a4,1362 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    133c:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    1340:	4790                	lw	a2,8(a5)
    1342:	02061593          	slli	a1,a2,0x20
    1346:	01c5d713          	srli	a4,a1,0x1c
    134a:	973e                	add	a4,a4,a5
    134c:	02e68263          	beq	a3,a4,1370 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    1350:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    1352:	00002717          	auipc	a4,0x2
    1356:	caf73723          	sd	a5,-850(a4) # 3000 <freep>
}
    135a:	60a2                	ld	ra,8(sp)
    135c:	6402                	ld	s0,0(sp)
    135e:	0141                	addi	sp,sp,16
    1360:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    1362:	4618                	lw	a4,8(a2)
    1364:	9f2d                	addw	a4,a4,a1
    1366:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    136a:	6398                	ld	a4,0(a5)
    136c:	6310                	ld	a2,0(a4)
    136e:	b7f9                	j	133c <free+0x44>
    p->s.size += bp->s.size;
    1370:	ff852703          	lw	a4,-8(a0)
    1374:	9f31                	addw	a4,a4,a2
    1376:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1378:	ff053683          	ld	a3,-16(a0)
    137c:	bfd1                	j	1350 <free+0x58>

000000000000137e <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    137e:	7139                	addi	sp,sp,-64
    1380:	fc06                	sd	ra,56(sp)
    1382:	f822                	sd	s0,48(sp)
    1384:	f04a                	sd	s2,32(sp)
    1386:	ec4e                	sd	s3,24(sp)
    1388:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    138a:	02051993          	slli	s3,a0,0x20
    138e:	0209d993          	srli	s3,s3,0x20
    1392:	09bd                	addi	s3,s3,15
    1394:	0049d993          	srli	s3,s3,0x4
    1398:	2985                	addiw	s3,s3,1
    139a:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    139c:	00002517          	auipc	a0,0x2
    13a0:	c6453503          	ld	a0,-924(a0) # 3000 <freep>
    13a4:	c905                	beqz	a0,13d4 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    13a6:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    13a8:	4798                	lw	a4,8(a5)
    13aa:	09377663          	bgeu	a4,s3,1436 <malloc+0xb8>
    13ae:	f426                	sd	s1,40(sp)
    13b0:	e852                	sd	s4,16(sp)
    13b2:	e456                	sd	s5,8(sp)
    13b4:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    13b6:	8a4e                	mv	s4,s3
    13b8:	6705                	lui	a4,0x1
    13ba:	00e9f363          	bgeu	s3,a4,13c0 <malloc+0x42>
    13be:	6a05                	lui	s4,0x1
    13c0:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    13c4:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    13c8:	00002497          	auipc	s1,0x2
    13cc:	c3848493          	addi	s1,s1,-968 # 3000 <freep>
  if (p == SBRK_ERROR)
    13d0:	5afd                	li	s5,-1
    13d2:	a83d                	j	1410 <malloc+0x92>
    13d4:	f426                	sd	s1,40(sp)
    13d6:	e852                	sd	s4,16(sp)
    13d8:	e456                	sd	s5,8(sp)
    13da:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    13dc:	00002797          	auipc	a5,0x2
    13e0:	c3478793          	addi	a5,a5,-972 # 3010 <base>
    13e4:	00002717          	auipc	a4,0x2
    13e8:	c0f73e23          	sd	a5,-996(a4) # 3000 <freep>
    13ec:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    13ee:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    13f2:	b7d1                	j	13b6 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    13f4:	6398                	ld	a4,0(a5)
    13f6:	e118                	sd	a4,0(a0)
    13f8:	a899                	j	144e <malloc+0xd0>
  hp->s.size = nu;
    13fa:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    13fe:	0541                	addi	a0,a0,16
    1400:	ef9ff0ef          	jal	12f8 <free>
  return freep;
    1404:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    1406:	c125                	beqz	a0,1466 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1408:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    140a:	4798                	lw	a4,8(a5)
    140c:	03277163          	bgeu	a4,s2,142e <malloc+0xb0>
    if (p == freep)
    1410:	6098                	ld	a4,0(s1)
    1412:	853e                	mv	a0,a5
    1414:	fef71ae3          	bne	a4,a5,1408 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1418:	8552                	mv	a0,s4
    141a:	9bbff0ef          	jal	dd4 <sbrk>
  if (p == SBRK_ERROR)
    141e:	fd551ee3          	bne	a0,s5,13fa <malloc+0x7c>
        return 0;
    1422:	4501                	li	a0,0
    1424:	74a2                	ld	s1,40(sp)
    1426:	6a42                	ld	s4,16(sp)
    1428:	6aa2                	ld	s5,8(sp)
    142a:	6b02                	ld	s6,0(sp)
    142c:	a03d                	j	145a <malloc+0xdc>
    142e:	74a2                	ld	s1,40(sp)
    1430:	6a42                	ld	s4,16(sp)
    1432:	6aa2                	ld	s5,8(sp)
    1434:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    1436:	fae90fe3          	beq	s2,a4,13f4 <malloc+0x76>
        p->s.size -= nunits;
    143a:	4137073b          	subw	a4,a4,s3
    143e:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1440:	02071693          	slli	a3,a4,0x20
    1444:	01c6d713          	srli	a4,a3,0x1c
    1448:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    144a:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    144e:	00002717          	auipc	a4,0x2
    1452:	baa73923          	sd	a0,-1102(a4) # 3000 <freep>
      return (void *)(p + 1);
    1456:	01078513          	addi	a0,a5,16
  }
}
    145a:	70e2                	ld	ra,56(sp)
    145c:	7442                	ld	s0,48(sp)
    145e:	7902                	ld	s2,32(sp)
    1460:	69e2                	ld	s3,24(sp)
    1462:	6121                	addi	sp,sp,64
    1464:	8082                	ret
    1466:	74a2                	ld	s1,40(sp)
    1468:	6a42                	ld	s4,16(sp)
    146a:	6aa2                	ld	s5,8(sp)
    146c:	6b02                	ld	s6,0(sp)
    146e:	b7f5                	j	145a <malloc+0xdc>
