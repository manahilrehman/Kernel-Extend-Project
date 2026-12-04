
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
      16:	d4678793          	addi	a5,a5,-698 # 1d58 <mdays.0>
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
      8e:	3de50513          	addi	a0,a0,990 # 1468 <malloc+0xfe>
      92:	220010ef          	jal	12b2 <printf>
}
      96:	60e2                	ld	ra,24(sp)
      98:	6442                	ld	s0,16(sp)
      9a:	64a2                	ld	s1,8(sp)
      9c:	6105                	addi	sp,sp,32
      9e:	8082                	ret
    printf("0");
      a0:	00001517          	auipc	a0,0x1
      a4:	3c050513          	addi	a0,a0,960 # 1460 <malloc+0xf6>
      a8:	20a010ef          	jal	12b2 <printf>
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
      c2:	3b250513          	addi	a0,a0,946 # 1470 <malloc+0x106>
      c6:	1ec010ef          	jal	12b2 <printf>
  print_two(t->month);
      ca:	40c8                	lw	a0,4(s1)
      cc:	fabff0ef          	jal	76 <print_two>
  printf("-");
      d0:	00001517          	auipc	a0,0x1
      d4:	3a850513          	addi	a0,a0,936 # 1478 <malloc+0x10e>
      d8:	1da010ef          	jal	12b2 <printf>
  print_two(t->day);
      dc:	4488                	lw	a0,8(s1)
      de:	f99ff0ef          	jal	76 <print_two>
  printf(" ");
      e2:	00001517          	auipc	a0,0x1
      e6:	39e50513          	addi	a0,a0,926 # 1480 <malloc+0x116>
      ea:	1c8010ef          	jal	12b2 <printf>
  print_two(t->hour);
      ee:	44c8                	lw	a0,12(s1)
      f0:	f87ff0ef          	jal	76 <print_two>
  printf(":");
      f4:	00001517          	auipc	a0,0x1
      f8:	39450513          	addi	a0,a0,916 # 1488 <malloc+0x11e>
      fc:	1b6010ef          	jal	12b2 <printf>
  print_two(t->minute);
     100:	4888                	lw	a0,16(s1)
     102:	f75ff0ef          	jal	76 <print_two>
  printf(":");
     106:	00001517          	auipc	a0,0x1
     10a:	38250513          	addi	a0,a0,898 # 1488 <malloc+0x11e>
     10e:	1a4010ef          	jal	12b2 <printf>
  print_two(t->second);
     112:	48c8                	lw	a0,20(s1)
     114:	f63ff0ef          	jal	76 <print_two>
  printf(" UTC\n");
     118:	00001517          	auipc	a0,0x1
     11c:	37850513          	addi	a0,a0,888 # 1490 <malloc+0x126>
     120:	192010ef          	jal	12b2 <printf>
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
     19e:	44e50513          	addi	a0,a0,1102 # 15e8 <malloc+0x27e>
     1a2:	110010ef          	jal	12b2 <printf>
}
     1a6:	70a2                	ld	ra,40(sp)
     1a8:	7402                	ld	s0,32(sp)
     1aa:	6145                	addi	sp,sp,48
     1ac:	8082                	ret
  ASSERT(gettime((struct rtc_time *)0x10000000ULL) == -1,
     1ae:	0ba00693          	li	a3,186
     1b2:	00001617          	auipc	a2,0x1
     1b6:	2e660613          	addi	a2,a2,742 # 1498 <malloc+0x12e>
     1ba:	00001597          	auipc	a1,0x1
     1be:	2ee58593          	addi	a1,a1,750 # 14a8 <malloc+0x13e>
     1c2:	00001517          	auipc	a0,0x1
     1c6:	30650513          	addi	a0,a0,774 # 14c8 <malloc+0x15e>
     1ca:	0e8010ef          	jal	12b2 <printf>
     1ce:	4505                	li	a0,1
     1d0:	439000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)(1ULL << 38)) == -1,
     1d4:	0be00693          	li	a3,190
     1d8:	00001617          	auipc	a2,0x1
     1dc:	2c060613          	addi	a2,a2,704 # 1498 <malloc+0x12e>
     1e0:	00001597          	auipc	a1,0x1
     1e4:	31058593          	addi	a1,a1,784 # 14f0 <malloc+0x186>
     1e8:	00001517          	auipc	a0,0x1
     1ec:	2e050513          	addi	a0,a0,736 # 14c8 <malloc+0x15e>
     1f0:	0c2010ef          	jal	12b2 <printf>
     1f4:	4505                	li	a0,1
     1f6:	413000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)((1ULL << 38) - 4ULL)) == -1,
     1fa:	0c200693          	li	a3,194
     1fe:	00001617          	auipc	a2,0x1
     202:	29a60613          	addi	a2,a2,666 # 1498 <malloc+0x12e>
     206:	00001597          	auipc	a1,0x1
     20a:	30258593          	addi	a1,a1,770 # 1508 <malloc+0x19e>
     20e:	00001517          	auipc	a0,0x1
     212:	2ba50513          	addi	a0,a0,698 # 14c8 <malloc+0x15e>
     216:	09c010ef          	jal	12b2 <printf>
     21a:	4505                	li	a0,1
     21c:	3ed000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)0xfffffffffffffff0ULL) == -1,
     220:	0c600693          	li	a3,198
     224:	00001617          	auipc	a2,0x1
     228:	27460613          	addi	a2,a2,628 # 1498 <malloc+0x12e>
     22c:	00001597          	auipc	a1,0x1
     230:	30c58593          	addi	a1,a1,780 # 1538 <malloc+0x1ce>
     234:	00001517          	auipc	a0,0x1
     238:	29450513          	addi	a0,a0,660 # 14c8 <malloc+0x15e>
     23c:	076010ef          	jal	12b2 <printf>
     240:	4505                	li	a0,1
     242:	3c7000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)0x80000000ULL) == -1,
     246:	0ca00693          	li	a3,202
     24a:	00001617          	auipc	a2,0x1
     24e:	24e60613          	addi	a2,a2,590 # 1498 <malloc+0x12e>
     252:	00001597          	auipc	a1,0x1
     256:	30e58593          	addi	a1,a1,782 # 1560 <malloc+0x1f6>
     25a:	00001517          	auipc	a0,0x1
     25e:	26e50513          	addi	a0,a0,622 # 14c8 <malloc+0x15e>
     262:	050010ef          	jal	12b2 <printf>
     266:	4505                	li	a0,1
     268:	3a1000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)test_invalid_pointers) == -1,
     26c:	0ce00693          	li	a3,206
     270:	00001617          	auipc	a2,0x1
     274:	22860613          	addi	a2,a2,552 # 1498 <malloc+0x12e>
     278:	00001597          	auipc	a1,0x1
     27c:	30858593          	addi	a1,a1,776 # 1580 <malloc+0x216>
     280:	00001517          	auipc	a0,0x1
     284:	24850513          	addi	a0,a0,584 # 14c8 <malloc+0x15e>
     288:	02a010ef          	jal	12b2 <printf>
     28c:	4505                	li	a0,1
     28e:	37b000ef          	jal	e08 <exit>
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after invalid pointer tests");
     292:	0d200693          	li	a3,210
     296:	00001617          	auipc	a2,0x1
     29a:	20260613          	addi	a2,a2,514 # 1498 <malloc+0x12e>
     29e:	00001597          	auipc	a1,0x1
     2a2:	30a58593          	addi	a1,a1,778 # 15a8 <malloc+0x23e>
     2a6:	00001517          	auipc	a0,0x1
     2aa:	22250513          	addi	a0,a0,546 # 14c8 <malloc+0x15e>
     2ae:	004010ef          	jal	12b2 <printf>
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
     3c2:	29250513          	addi	a0,a0,658 # 1650 <malloc+0x2e6>
     3c6:	ce9ff0ef          	jal	ae <print_rtc_time>
  printf("[TC-012] PASS: Syscall dispatch number 33 (SYS_gettime) and user stubs confirmed working.\n");
     3ca:	00001517          	auipc	a0,0x1
     3ce:	2ae50513          	addi	a0,a0,686 # 1678 <malloc+0x30e>
     3d2:	6e1000ef          	jal	12b2 <printf>
}
     3d6:	70e2                	ld	ra,56(sp)
     3d8:	7442                	ld	s0,48(sp)
     3da:	74a2                	ld	s1,40(sp)
     3dc:	6121                	addi	sp,sp,64
     3de:	8082                	ret
  ASSERT(rc == 0, "SYS_gettime (33) returned 0");
     3e0:	04e00693          	li	a3,78
     3e4:	00001617          	auipc	a2,0x1
     3e8:	0b460613          	addi	a2,a2,180 # 1498 <malloc+0x12e>
     3ec:	00001597          	auipc	a1,0x1
     3f0:	24458593          	addi	a1,a1,580 # 1630 <malloc+0x2c6>
     3f4:	00001517          	auipc	a0,0x1
     3f8:	0d450513          	addi	a0,a0,212 # 14c8 <malloc+0x15e>
     3fc:	6b7000ef          	jal	12b2 <printf>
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
     43c:	30850513          	addi	a0,a0,776 # 1740 <malloc+0x3d6>
     440:	673000ef          	jal	12b2 <printf>
}
     444:	70e2                	ld	ra,56(sp)
     446:	7442                	ld	s0,48(sp)
     448:	74a2                	ld	s1,40(sp)
     44a:	6121                	addi	sp,sp,64
     44c:	8082                	ret
  ASSERT(rc == 0, "gettime(&t) succeeds without MMIO page fault");
     44e:	05900693          	li	a3,89
     452:	00001617          	auipc	a2,0x1
     456:	04660613          	addi	a2,a2,70 # 1498 <malloc+0x12e>
     45a:	00001597          	auipc	a1,0x1
     45e:	27e58593          	addi	a1,a1,638 # 16d8 <malloc+0x36e>
     462:	00001517          	auipc	a0,0x1
     466:	06650513          	addi	a0,a0,102 # 14c8 <malloc+0x15e>
     46a:	649000ef          	jal	12b2 <printf>
     46e:	4505                	li	a0,1
     470:	199000ef          	jal	e08 <exit>
  ASSERT(t.year != 0 && t.month != 0 && t.day != 0,
     474:	05a00693          	li	a3,90
     478:	00001617          	auipc	a2,0x1
     47c:	02060613          	addi	a2,a2,32 # 1498 <malloc+0x12e>
     480:	00001597          	auipc	a1,0x1
     484:	28858593          	addi	a1,a1,648 # 1708 <malloc+0x39e>
     488:	00001517          	auipc	a0,0x1
     48c:	04050513          	addi	a0,a0,64 # 14c8 <malloc+0x15e>
     490:	623000ef          	jal	12b2 <printf>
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
     4c0:	30c50513          	addi	a0,a0,780 # 17c8 <malloc+0x45e>
     4c4:	5ef000ef          	jal	12b2 <printf>
}
     4c8:	70a2                	ld	ra,40(sp)
     4ca:	7402                	ld	s0,32(sp)
     4cc:	6145                	addi	sp,sp,48
     4ce:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     4d0:	06300693          	li	a3,99
     4d4:	00001617          	auipc	a2,0x1
     4d8:	fc460613          	addi	a2,a2,-60 # 1498 <malloc+0x12e>
     4dc:	00001597          	auipc	a1,0x1
     4e0:	2a458593          	addi	a1,a1,676 # 1780 <malloc+0x416>
     4e4:	00001517          	auipc	a0,0x1
     4e8:	fe450513          	addi	a0,a0,-28 # 14c8 <malloc+0x15e>
     4ec:	5c7000ef          	jal	12b2 <printf>
     4f0:	4505                	li	a0,1
     4f2:	117000ef          	jal	e08 <exit>
  ASSERT(t.year >= 2026 && t.year <= 2100,
     4f6:	06400693          	li	a3,100
     4fa:	00001617          	auipc	a2,0x1
     4fe:	f9e60613          	addi	a2,a2,-98 # 1498 <malloc+0x12e>
     502:	00001597          	auipc	a1,0x1
     506:	29658593          	addi	a1,a1,662 # 1798 <malloc+0x42e>
     50a:	00001517          	auipc	a0,0x1
     50e:	fbe50513          	addi	a0,a0,-66 # 14c8 <malloc+0x15e>
     512:	5a1000ef          	jal	12b2 <printf>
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
     53e:	2de50513          	addi	a0,a0,734 # 1818 <malloc+0x4ae>
     542:	571000ef          	jal	12b2 <printf>
}
     546:	70a2                	ld	ra,40(sp)
     548:	7402                	ld	s0,32(sp)
     54a:	6145                	addi	sp,sp,48
     54c:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     54e:	06d00693          	li	a3,109
     552:	00001617          	auipc	a2,0x1
     556:	f4660613          	addi	a2,a2,-186 # 1498 <malloc+0x12e>
     55a:	00001597          	auipc	a1,0x1
     55e:	22658593          	addi	a1,a1,550 # 1780 <malloc+0x416>
     562:	00001517          	auipc	a0,0x1
     566:	f6650513          	addi	a0,a0,-154 # 14c8 <malloc+0x15e>
     56a:	549000ef          	jal	12b2 <printf>
     56e:	4505                	li	a0,1
     570:	099000ef          	jal	e08 <exit>
  ASSERT(t.month >= 1 && t.month <= 12, "month is within [1, 12]");
     574:	06e00693          	li	a3,110
     578:	00001617          	auipc	a2,0x1
     57c:	f2060613          	addi	a2,a2,-224 # 1498 <malloc+0x12e>
     580:	00001597          	auipc	a1,0x1
     584:	28058593          	addi	a1,a1,640 # 1800 <malloc+0x496>
     588:	00001517          	auipc	a0,0x1
     58c:	f4050513          	addi	a0,a0,-192 # 14c8 <malloc+0x15e>
     590:	523000ef          	jal	12b2 <printf>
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
     5d0:	2d450513          	addi	a0,a0,724 # 18a0 <malloc+0x536>
     5d4:	4df000ef          	jal	12b2 <printf>
}
     5d8:	70e2                	ld	ra,56(sp)
     5da:	7442                	ld	s0,48(sp)
     5dc:	74a2                	ld	s1,40(sp)
     5de:	6121                	addi	sp,sp,64
     5e0:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     5e2:	07600693          	li	a3,118
     5e6:	00001617          	auipc	a2,0x1
     5ea:	eb260613          	addi	a2,a2,-334 # 1498 <malloc+0x12e>
     5ee:	00001597          	auipc	a1,0x1
     5f2:	19258593          	addi	a1,a1,402 # 1780 <malloc+0x416>
     5f6:	00001517          	auipc	a0,0x1
     5fa:	ed250513          	addi	a0,a0,-302 # 14c8 <malloc+0x15e>
     5fe:	4b5000ef          	jal	12b2 <printf>
     602:	4505                	li	a0,1
     604:	005000ef          	jal	e08 <exit>
  ASSERT(t.day >= 1 && t.day <= 31, "day is within [1, 31]");
     608:	07800693          	li	a3,120
     60c:	00001617          	auipc	a2,0x1
     610:	e8c60613          	addi	a2,a2,-372 # 1498 <malloc+0x12e>
     614:	00001597          	auipc	a1,0x1
     618:	24458593          	addi	a1,a1,580 # 1858 <malloc+0x4ee>
     61c:	00001517          	auipc	a0,0x1
     620:	eac50513          	addi	a0,a0,-340 # 14c8 <malloc+0x15e>
     624:	48f000ef          	jal	12b2 <printf>
     628:	4505                	li	a0,1
     62a:	7de000ef          	jal	e08 <exit>
  ASSERT(t.day <= max_days, "day does not exceed days in current month");
     62e:	07900693          	li	a3,121
     632:	00001617          	auipc	a2,0x1
     636:	e6660613          	addi	a2,a2,-410 # 1498 <malloc+0x12e>
     63a:	00001597          	auipc	a1,0x1
     63e:	23658593          	addi	a1,a1,566 # 1870 <malloc+0x506>
     642:	00001517          	auipc	a0,0x1
     646:	e8650513          	addi	a0,a0,-378 # 14c8 <malloc+0x15e>
     64a:	469000ef          	jal	12b2 <printf>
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
     674:	29850513          	addi	a0,a0,664 # 1908 <malloc+0x59e>
     678:	43b000ef          	jal	12b2 <printf>
}
     67c:	70a2                	ld	ra,40(sp)
     67e:	7402                	ld	s0,32(sp)
     680:	6145                	addi	sp,sp,48
     682:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     684:	08100693          	li	a3,129
     688:	00001617          	auipc	a2,0x1
     68c:	e1060613          	addi	a2,a2,-496 # 1498 <malloc+0x12e>
     690:	00001597          	auipc	a1,0x1
     694:	0f058593          	addi	a1,a1,240 # 1780 <malloc+0x416>
     698:	00001517          	auipc	a0,0x1
     69c:	e3050513          	addi	a0,a0,-464 # 14c8 <malloc+0x15e>
     6a0:	413000ef          	jal	12b2 <printf>
     6a4:	4505                	li	a0,1
     6a6:	762000ef          	jal	e08 <exit>
  ASSERT(t.hour >= 0 && t.hour <= 23, "hour is within [0, 23]");
     6aa:	08200693          	li	a3,130
     6ae:	00001617          	auipc	a2,0x1
     6b2:	dea60613          	addi	a2,a2,-534 # 1498 <malloc+0x12e>
     6b6:	00001597          	auipc	a1,0x1
     6ba:	23a58593          	addi	a1,a1,570 # 18f0 <malloc+0x586>
     6be:	00001517          	auipc	a0,0x1
     6c2:	e0a50513          	addi	a0,a0,-502 # 14c8 <malloc+0x15e>
     6c6:	3ed000ef          	jal	12b2 <printf>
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
     6f2:	27a50513          	addi	a0,a0,634 # 1968 <malloc+0x5fe>
     6f6:	3bd000ef          	jal	12b2 <printf>
}
     6fa:	70a2                	ld	ra,40(sp)
     6fc:	7402                	ld	s0,32(sp)
     6fe:	6145                	addi	sp,sp,48
     700:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     702:	08a00693          	li	a3,138
     706:	00001617          	auipc	a2,0x1
     70a:	d9260613          	addi	a2,a2,-622 # 1498 <malloc+0x12e>
     70e:	00001597          	auipc	a1,0x1
     712:	07258593          	addi	a1,a1,114 # 1780 <malloc+0x416>
     716:	00001517          	auipc	a0,0x1
     71a:	db250513          	addi	a0,a0,-590 # 14c8 <malloc+0x15e>
     71e:	395000ef          	jal	12b2 <printf>
     722:	4505                	li	a0,1
     724:	6e4000ef          	jal	e08 <exit>
  ASSERT(t.minute >= 0 && t.minute <= 59, "minute is within [0, 59]");
     728:	08b00693          	li	a3,139
     72c:	00001617          	auipc	a2,0x1
     730:	d6c60613          	addi	a2,a2,-660 # 1498 <malloc+0x12e>
     734:	00001597          	auipc	a1,0x1
     738:	21458593          	addi	a1,a1,532 # 1948 <malloc+0x5de>
     73c:	00001517          	auipc	a0,0x1
     740:	d8c50513          	addi	a0,a0,-628 # 14c8 <malloc+0x15e>
     744:	36f000ef          	jal	12b2 <printf>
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
     770:	26450513          	addi	a0,a0,612 # 19d0 <malloc+0x666>
     774:	33f000ef          	jal	12b2 <printf>
}
     778:	70a2                	ld	ra,40(sp)
     77a:	7402                	ld	s0,32(sp)
     77c:	6145                	addi	sp,sp,48
     77e:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     780:	09300693          	li	a3,147
     784:	00001617          	auipc	a2,0x1
     788:	d1460613          	addi	a2,a2,-748 # 1498 <malloc+0x12e>
     78c:	00001597          	auipc	a1,0x1
     790:	ff458593          	addi	a1,a1,-12 # 1780 <malloc+0x416>
     794:	00001517          	auipc	a0,0x1
     798:	d3450513          	addi	a0,a0,-716 # 14c8 <malloc+0x15e>
     79c:	317000ef          	jal	12b2 <printf>
     7a0:	4505                	li	a0,1
     7a2:	666000ef          	jal	e08 <exit>
  ASSERT(t.second >= 0 && t.second <= 59, "second is within [0, 59]");
     7a6:	09400693          	li	a3,148
     7aa:	00001617          	auipc	a2,0x1
     7ae:	cee60613          	addi	a2,a2,-786 # 1498 <malloc+0x12e>
     7b2:	00001597          	auipc	a1,0x1
     7b6:	1fe58593          	addi	a1,a1,510 # 19b0 <malloc+0x646>
     7ba:	00001517          	auipc	a0,0x1
     7be:	d0e50513          	addi	a0,a0,-754 # 14c8 <malloc+0x15e>
     7c2:	2f1000ef          	jal	12b2 <printf>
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
     7ea:	25250513          	addi	a0,a0,594 # 1a38 <malloc+0x6ce>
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
     80c:	26050513          	addi	a0,a0,608 # 1a68 <malloc+0x6fe>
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
     834:	2b850513          	addi	a0,a0,696 # 1ae8 <malloc+0x77e>
     838:	27b000ef          	jal	12b2 <printf>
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
     850:	c4c60613          	addi	a2,a2,-948 # 1498 <malloc+0x12e>
     854:	00001597          	auipc	a1,0x1
     858:	1c458593          	addi	a1,a1,452 # 1a18 <malloc+0x6ae>
     85c:	00001517          	auipc	a0,0x1
     860:	c6c50513          	addi	a0,a0,-916 # 14c8 <malloc+0x15e>
     864:	24f000ef          	jal	12b2 <printf>
     868:	4505                	li	a0,1
     86a:	59e000ef          	jal	e08 <exit>
  ASSERT(gettime(&t2) == 0, "second gettime(&t2) succeeds");
     86e:	0a100693          	li	a3,161
     872:	00001617          	auipc	a2,0x1
     876:	c2660613          	addi	a2,a2,-986 # 1498 <malloc+0x12e>
     87a:	00001597          	auipc	a1,0x1
     87e:	1ce58593          	addi	a1,a1,462 # 1a48 <malloc+0x6de>
     882:	00001517          	auipc	a0,0x1
     886:	c4650513          	addi	a0,a0,-954 # 14c8 <malloc+0x15e>
     88a:	229000ef          	jal	12b2 <printf>
     88e:	4505                	li	a0,1
     890:	578000ef          	jal	e08 <exit>
  ASSERT(e2 > e1, "RTC epoch seconds strictly advance after pause(25)");
     894:	0a600693          	li	a3,166
     898:	00001617          	auipc	a2,0x1
     89c:	c0060613          	addi	a2,a2,-1024 # 1498 <malloc+0x12e>
     8a0:	00001597          	auipc	a1,0x1
     8a4:	1d858593          	addi	a1,a1,472 # 1a78 <malloc+0x70e>
     8a8:	00001517          	auipc	a0,0x1
     8ac:	c2050513          	addi	a0,a0,-992 # 14c8 <malloc+0x15e>
     8b0:	203000ef          	jal	12b2 <printf>
     8b4:	4505                	li	a0,1
     8b6:	552000ef          	jal	e08 <exit>
  ASSERT((e2 - e1) <= 15ULL, "RTC elapsed delta is within plausible bound (<= 15s)");
     8ba:	0a700693          	li	a3,167
     8be:	00001617          	auipc	a2,0x1
     8c2:	bda60613          	addi	a2,a2,-1062 # 1498 <malloc+0x12e>
     8c6:	00001597          	auipc	a1,0x1
     8ca:	1ea58593          	addi	a1,a1,490 # 1ab0 <malloc+0x746>
     8ce:	00001517          	auipc	a0,0x1
     8d2:	bfa50513          	addi	a0,a0,-1030 # 14c8 <malloc+0x15e>
     8d6:	1dd000ef          	jal	12b2 <printf>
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
     902:	28250513          	addi	a0,a0,642 # 1b80 <malloc+0x816>
     906:	1ad000ef          	jal	12b2 <printf>
}
     90a:	70a2                	ld	ra,40(sp)
     90c:	7402                	ld	s0,32(sp)
     90e:	6145                	addi	sp,sp,48
     910:	8082                	ret
  ASSERT(rc == -1, "gettime(0) returns -1");
     912:	0af00693          	li	a3,175
     916:	00001617          	auipc	a2,0x1
     91a:	b8260613          	addi	a2,a2,-1150 # 1498 <malloc+0x12e>
     91e:	00001597          	auipc	a1,0x1
     922:	21258593          	addi	a1,a1,530 # 1b30 <malloc+0x7c6>
     926:	00001517          	auipc	a0,0x1
     92a:	ba250513          	addi	a0,a0,-1118 # 14c8 <malloc+0x15e>
     92e:	185000ef          	jal	12b2 <printf>
     932:	4505                	li	a0,1
     934:	4d4000ef          	jal	e08 <exit>
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after NULL test");
     938:	0b200693          	li	a3,178
     93c:	00001617          	auipc	a2,0x1
     940:	b5c60613          	addi	a2,a2,-1188 # 1498 <malloc+0x12e>
     944:	00001597          	auipc	a1,0x1
     948:	20458593          	addi	a1,a1,516 # 1b48 <malloc+0x7de>
     94c:	00001517          	auipc	a0,0x1
     950:	b7c50513          	addi	a0,a0,-1156 # 14c8 <malloc+0x15e>
     954:	15f000ef          	jal	12b2 <printf>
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
     9e0:	2cc50513          	addi	a0,a0,716 # 1ca8 <malloc+0x93e>
     9e4:	0cf000ef          	jal	12b2 <printf>
}
     9e8:	70e2                	ld	ra,56(sp)
     9ea:	7442                	ld	s0,48(sp)
     9ec:	74a2                	ld	s1,40(sp)
     9ee:	6121                	addi	sp,sp,64
     9f0:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     9f2:	0db00693          	li	a3,219
     9f6:	00001617          	auipc	a2,0x1
     9fa:	aa260613          	addi	a2,a2,-1374 # 1498 <malloc+0x12e>
     9fe:	00001597          	auipc	a1,0x1
     a02:	d8258593          	addi	a1,a1,-638 # 1780 <malloc+0x416>
     a06:	00001517          	auipc	a0,0x1
     a0a:	ac250513          	addi	a0,a0,-1342 # 14c8 <malloc+0x15e>
     a0e:	0a5000ef          	jal	12b2 <printf>
     a12:	4505                	li	a0,1
     a14:	3f4000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2000, 2) == 29, "year 2000 is leap (divisible by 400)");
     a18:	0dc00693          	li	a3,220
     a1c:	00001617          	auipc	a2,0x1
     a20:	a7c60613          	addi	a2,a2,-1412 # 1498 <malloc+0x12e>
     a24:	00001597          	auipc	a1,0x1
     a28:	19458593          	addi	a1,a1,404 # 1bb8 <malloc+0x84e>
     a2c:	00001517          	auipc	a0,0x1
     a30:	a9c50513          	addi	a0,a0,-1380 # 14c8 <malloc+0x15e>
     a34:	07f000ef          	jal	12b2 <printf>
     a38:	4505                	li	a0,1
     a3a:	3ce000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2024, 2) == 29, "year 2024 is leap (divisible by 4)");
     a3e:	0dd00693          	li	a3,221
     a42:	00001617          	auipc	a2,0x1
     a46:	a5660613          	addi	a2,a2,-1450 # 1498 <malloc+0x12e>
     a4a:	00001597          	auipc	a1,0x1
     a4e:	19658593          	addi	a1,a1,406 # 1be0 <malloc+0x876>
     a52:	00001517          	auipc	a0,0x1
     a56:	a7650513          	addi	a0,a0,-1418 # 14c8 <malloc+0x15e>
     a5a:	059000ef          	jal	12b2 <printf>
     a5e:	4505                	li	a0,1
     a60:	3a8000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2026, 2) == 28, "year 2026 is non-leap");
     a64:	0de00693          	li	a3,222
     a68:	00001617          	auipc	a2,0x1
     a6c:	a3060613          	addi	a2,a2,-1488 # 1498 <malloc+0x12e>
     a70:	00001597          	auipc	a1,0x1
     a74:	19858593          	addi	a1,a1,408 # 1c08 <malloc+0x89e>
     a78:	00001517          	auipc	a0,0x1
     a7c:	a5050513          	addi	a0,a0,-1456 # 14c8 <malloc+0x15e>
     a80:	033000ef          	jal	12b2 <printf>
     a84:	4505                	li	a0,1
     a86:	382000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2100, 2) == 28, "year 2100 is non-leap (century rule)");
     a8a:	0df00693          	li	a3,223
     a8e:	00001617          	auipc	a2,0x1
     a92:	a0a60613          	addi	a2,a2,-1526 # 1498 <malloc+0x12e>
     a96:	00001597          	auipc	a1,0x1
     a9a:	18a58593          	addi	a1,a1,394 # 1c20 <malloc+0x8b6>
     a9e:	00001517          	auipc	a0,0x1
     aa2:	a2a50513          	addi	a0,a0,-1494 # 14c8 <malloc+0x15e>
     aa6:	00d000ef          	jal	12b2 <printf>
     aaa:	4505                	li	a0,1
     aac:	35c000ef          	jal	e08 <exit>
  ASSERT(epoch >= 1767225600ULL, "live epoch >= 2026-01-01 00:00:00 UTC");
     ab0:	0e300693          	li	a3,227
     ab4:	00001617          	auipc	a2,0x1
     ab8:	9e460613          	addi	a2,a2,-1564 # 1498 <malloc+0x12e>
     abc:	00001597          	auipc	a1,0x1
     ac0:	18c58593          	addi	a1,a1,396 # 1c48 <malloc+0x8de>
     ac4:	00001517          	auipc	a0,0x1
     ac8:	a0450513          	addi	a0,a0,-1532 # 14c8 <malloc+0x15e>
     acc:	7e6000ef          	jal	12b2 <printf>
     ad0:	4505                	li	a0,1
     ad2:	336000ef          	jal	e08 <exit>
  ASSERT(t.day <= days_in_month(t.year, t.month),
     ad6:	0e400693          	li	a3,228
     ada:	00001617          	auipc	a2,0x1
     ade:	9be60613          	addi	a2,a2,-1602 # 1498 <malloc+0x12e>
     ae2:	00001597          	auipc	a1,0x1
     ae6:	18e58593          	addi	a1,a1,398 # 1c70 <malloc+0x906>
     aea:	00001517          	auipc	a0,0x1
     aee:	9de50513          	addi	a0,a0,-1570 # 14c8 <malloc+0x15e>
     af2:	7c0000ef          	jal	12b2 <printf>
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
     b08:	1f450513          	addi	a0,a0,500 # 1cf8 <malloc+0x98e>
     b0c:	7a6000ef          	jal	12b2 <printf>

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
     b44:	1e850513          	addi	a0,a0,488 # 1d28 <malloc+0x9be>
     b48:	76a000ef          	jal	12b2 <printf>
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

0000000000000f0c <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     f0c:	1101                	addi	sp,sp,-32
     f0e:	ec06                	sd	ra,24(sp)
     f10:	e822                	sd	s0,16(sp)
     f12:	1000                	addi	s0,sp,32
     f14:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     f18:	4605                	li	a2,1
     f1a:	fef40593          	addi	a1,s0,-17
     f1e:	f0bff0ef          	jal	e28 <write>
}
     f22:	60e2                	ld	ra,24(sp)
     f24:	6442                	ld	s0,16(sp)
     f26:	6105                	addi	sp,sp,32
     f28:	8082                	ret

0000000000000f2a <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     f2a:	715d                	addi	sp,sp,-80
     f2c:	e486                	sd	ra,72(sp)
     f2e:	e0a2                	sd	s0,64(sp)
     f30:	f84a                	sd	s2,48(sp)
     f32:	f44e                	sd	s3,40(sp)
     f34:	0880                	addi	s0,sp,80
     f36:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     f38:	c6d1                	beqz	a3,fc4 <printint+0x9a>
     f3a:	0805d563          	bgez	a1,fc4 <printint+0x9a>
    neg = 1;
    x = -xx;
     f3e:	40b005b3          	neg	a1,a1
    neg = 1;
     f42:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     f44:	fb840993          	addi	s3,s0,-72
  neg = 0;
     f48:	86ce                	mv	a3,s3
  i = 0;
     f4a:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     f4c:	00001817          	auipc	a6,0x1
     f50:	e3c80813          	addi	a6,a6,-452 # 1d88 <digits>
     f54:	88ba                	mv	a7,a4
     f56:	0017051b          	addiw	a0,a4,1
     f5a:	872a                	mv	a4,a0
     f5c:	02c5f7b3          	remu	a5,a1,a2
     f60:	97c2                	add	a5,a5,a6
     f62:	0007c783          	lbu	a5,0(a5)
     f66:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     f6a:	87ae                	mv	a5,a1
     f6c:	02c5d5b3          	divu	a1,a1,a2
     f70:	0685                	addi	a3,a3,1
     f72:	fec7f1e3          	bgeu	a5,a2,f54 <printint+0x2a>
  if (neg)
     f76:	00030c63          	beqz	t1,f8e <printint+0x64>
    buf[i++] = '-';
     f7a:	fd050793          	addi	a5,a0,-48
     f7e:	00878533          	add	a0,a5,s0
     f82:	02d00793          	li	a5,45
     f86:	fef50423          	sb	a5,-24(a0)
     f8a:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     f8e:	02e05563          	blez	a4,fb8 <printint+0x8e>
     f92:	fc26                	sd	s1,56(sp)
     f94:	377d                	addiw	a4,a4,-1
     f96:	00e984b3          	add	s1,s3,a4
     f9a:	19fd                	addi	s3,s3,-1
     f9c:	99ba                	add	s3,s3,a4
     f9e:	1702                	slli	a4,a4,0x20
     fa0:	9301                	srli	a4,a4,0x20
     fa2:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     fa6:	0004c583          	lbu	a1,0(s1)
     faa:	854a                	mv	a0,s2
     fac:	f61ff0ef          	jal	f0c <putc>
  while (--i >= 0)
     fb0:	14fd                	addi	s1,s1,-1
     fb2:	ff349ae3          	bne	s1,s3,fa6 <printint+0x7c>
     fb6:	74e2                	ld	s1,56(sp)
}
     fb8:	60a6                	ld	ra,72(sp)
     fba:	6406                	ld	s0,64(sp)
     fbc:	7942                	ld	s2,48(sp)
     fbe:	79a2                	ld	s3,40(sp)
     fc0:	6161                	addi	sp,sp,80
     fc2:	8082                	ret
  neg = 0;
     fc4:	4301                	li	t1,0
     fc6:	bfbd                	j	f44 <printint+0x1a>

0000000000000fc8 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     fc8:	711d                	addi	sp,sp,-96
     fca:	ec86                	sd	ra,88(sp)
     fcc:	e8a2                	sd	s0,80(sp)
     fce:	e4a6                	sd	s1,72(sp)
     fd0:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     fd2:	0005c483          	lbu	s1,0(a1)
     fd6:	22048363          	beqz	s1,11fc <vprintf+0x234>
     fda:	e0ca                	sd	s2,64(sp)
     fdc:	fc4e                	sd	s3,56(sp)
     fde:	f852                	sd	s4,48(sp)
     fe0:	f456                	sd	s5,40(sp)
     fe2:	f05a                	sd	s6,32(sp)
     fe4:	ec5e                	sd	s7,24(sp)
     fe6:	e862                	sd	s8,16(sp)
     fe8:	8b2a                	mv	s6,a0
     fea:	8a2e                	mv	s4,a1
     fec:	8bb2                	mv	s7,a2
  state = 0;
     fee:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
     ff0:	4901                	li	s2,0
     ff2:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
     ff4:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
     ff8:	06400c13          	li	s8,100
     ffc:	a00d                	j	101e <vprintf+0x56>
        putc(fd, c0);
     ffe:	85a6                	mv	a1,s1
    1000:	855a                	mv	a0,s6
    1002:	f0bff0ef          	jal	f0c <putc>
    1006:	a019                	j	100c <vprintf+0x44>
    } else if (state == '%') {
    1008:	03598363          	beq	s3,s5,102e <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    100c:	0019079b          	addiw	a5,s2,1
    1010:	893e                	mv	s2,a5
    1012:	873e                	mv	a4,a5
    1014:	97d2                	add	a5,a5,s4
    1016:	0007c483          	lbu	s1,0(a5)
    101a:	1c048a63          	beqz	s1,11ee <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    101e:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1022:	fe0993e3          	bnez	s3,1008 <vprintf+0x40>
      if (c0 == '%') {
    1026:	fd579ce3          	bne	a5,s5,ffe <vprintf+0x36>
        state = '%';
    102a:	89be                	mv	s3,a5
    102c:	b7c5                	j	100c <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    102e:	00ea06b3          	add	a3,s4,a4
    1032:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1036:	1c060863          	beqz	a2,1206 <vprintf+0x23e>
      if (c0 == 'd') {
    103a:	03878763          	beq	a5,s8,1068 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    103e:	f9478693          	addi	a3,a5,-108
    1042:	0016b693          	seqz	a3,a3
    1046:	f9c60593          	addi	a1,a2,-100
    104a:	e99d                	bnez	a1,1080 <vprintf+0xb8>
    104c:	ca95                	beqz	a3,1080 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    104e:	008b8493          	addi	s1,s7,8
    1052:	4685                	li	a3,1
    1054:	4629                	li	a2,10
    1056:	000bb583          	ld	a1,0(s7)
    105a:	855a                	mv	a0,s6
    105c:	ecfff0ef          	jal	f2a <printint>
        i += 1;
    1060:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1062:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1064:	4981                	li	s3,0
    1066:	b75d                	j	100c <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1068:	008b8493          	addi	s1,s7,8
    106c:	4685                	li	a3,1
    106e:	4629                	li	a2,10
    1070:	000ba583          	lw	a1,0(s7)
    1074:	855a                	mv	a0,s6
    1076:	eb5ff0ef          	jal	f2a <printint>
    107a:	8ba6                	mv	s7,s1
      state = 0;
    107c:	4981                	li	s3,0
    107e:	b779                	j	100c <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1080:	9752                	add	a4,a4,s4
    1082:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1086:	f9460713          	addi	a4,a2,-108
    108a:	00173713          	seqz	a4,a4
    108e:	8f75                	and	a4,a4,a3
    1090:	f9c58513          	addi	a0,a1,-100
    1094:	18051363          	bnez	a0,121a <vprintf+0x252>
    1098:	18070163          	beqz	a4,121a <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    109c:	008b8493          	addi	s1,s7,8
    10a0:	4685                	li	a3,1
    10a2:	4629                	li	a2,10
    10a4:	000bb583          	ld	a1,0(s7)
    10a8:	855a                	mv	a0,s6
    10aa:	e81ff0ef          	jal	f2a <printint>
        i += 2;
    10ae:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    10b0:	8ba6                	mv	s7,s1
      state = 0;
    10b2:	4981                	li	s3,0
        i += 2;
    10b4:	bfa1                	j	100c <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    10b6:	008b8493          	addi	s1,s7,8
    10ba:	4681                	li	a3,0
    10bc:	4629                	li	a2,10
    10be:	000be583          	lwu	a1,0(s7)
    10c2:	855a                	mv	a0,s6
    10c4:	e67ff0ef          	jal	f2a <printint>
    10c8:	8ba6                	mv	s7,s1
      state = 0;
    10ca:	4981                	li	s3,0
    10cc:	b781                	j	100c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    10ce:	008b8493          	addi	s1,s7,8
    10d2:	4681                	li	a3,0
    10d4:	4629                	li	a2,10
    10d6:	000bb583          	ld	a1,0(s7)
    10da:	855a                	mv	a0,s6
    10dc:	e4fff0ef          	jal	f2a <printint>
        i += 1;
    10e0:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    10e2:	8ba6                	mv	s7,s1
      state = 0;
    10e4:	4981                	li	s3,0
    10e6:	b71d                	j	100c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    10e8:	008b8493          	addi	s1,s7,8
    10ec:	4681                	li	a3,0
    10ee:	4629                	li	a2,10
    10f0:	000bb583          	ld	a1,0(s7)
    10f4:	855a                	mv	a0,s6
    10f6:	e35ff0ef          	jal	f2a <printint>
        i += 2;
    10fa:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    10fc:	8ba6                	mv	s7,s1
      state = 0;
    10fe:	4981                	li	s3,0
        i += 2;
    1100:	b731                	j	100c <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1102:	008b8493          	addi	s1,s7,8
    1106:	4681                	li	a3,0
    1108:	4641                	li	a2,16
    110a:	000be583          	lwu	a1,0(s7)
    110e:	855a                	mv	a0,s6
    1110:	e1bff0ef          	jal	f2a <printint>
    1114:	8ba6                	mv	s7,s1
      state = 0;
    1116:	4981                	li	s3,0
    1118:	bdd5                	j	100c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    111a:	008b8493          	addi	s1,s7,8
    111e:	4681                	li	a3,0
    1120:	4641                	li	a2,16
    1122:	000bb583          	ld	a1,0(s7)
    1126:	855a                	mv	a0,s6
    1128:	e03ff0ef          	jal	f2a <printint>
        i += 1;
    112c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    112e:	8ba6                	mv	s7,s1
      state = 0;
    1130:	4981                	li	s3,0
    1132:	bde9                	j	100c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1134:	008b8493          	addi	s1,s7,8
    1138:	4681                	li	a3,0
    113a:	4641                	li	a2,16
    113c:	000bb583          	ld	a1,0(s7)
    1140:	855a                	mv	a0,s6
    1142:	de9ff0ef          	jal	f2a <printint>
        i += 2;
    1146:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1148:	8ba6                	mv	s7,s1
      state = 0;
    114a:	4981                	li	s3,0
        i += 2;
    114c:	b5c1                	j	100c <vprintf+0x44>
    114e:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1150:	008b8793          	addi	a5,s7,8
    1154:	8cbe                	mv	s9,a5
    1156:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    115a:	03000593          	li	a1,48
    115e:	855a                	mv	a0,s6
    1160:	dadff0ef          	jal	f0c <putc>
  putc(fd, 'x');
    1164:	07800593          	li	a1,120
    1168:	855a                	mv	a0,s6
    116a:	da3ff0ef          	jal	f0c <putc>
    116e:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1170:	00001b97          	auipc	s7,0x1
    1174:	c18b8b93          	addi	s7,s7,-1000 # 1d88 <digits>
    1178:	03c9d793          	srli	a5,s3,0x3c
    117c:	97de                	add	a5,a5,s7
    117e:	0007c583          	lbu	a1,0(a5)
    1182:	855a                	mv	a0,s6
    1184:	d89ff0ef          	jal	f0c <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1188:	0992                	slli	s3,s3,0x4
    118a:	34fd                	addiw	s1,s1,-1
    118c:	f4f5                	bnez	s1,1178 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    118e:	8be6                	mv	s7,s9
      state = 0;
    1190:	4981                	li	s3,0
    1192:	6ca2                	ld	s9,8(sp)
    1194:	bda5                	j	100c <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    1196:	008b8493          	addi	s1,s7,8
    119a:	000bc583          	lbu	a1,0(s7)
    119e:	855a                	mv	a0,s6
    11a0:	d6dff0ef          	jal	f0c <putc>
    11a4:	8ba6                	mv	s7,s1
      state = 0;
    11a6:	4981                	li	s3,0
    11a8:	b595                	j	100c <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    11aa:	008b8993          	addi	s3,s7,8
    11ae:	000bb483          	ld	s1,0(s7)
    11b2:	cc91                	beqz	s1,11ce <vprintf+0x206>
        for (; *s; s++)
    11b4:	0004c583          	lbu	a1,0(s1)
    11b8:	c985                	beqz	a1,11e8 <vprintf+0x220>
          putc(fd, *s);
    11ba:	855a                	mv	a0,s6
    11bc:	d51ff0ef          	jal	f0c <putc>
        for (; *s; s++)
    11c0:	0485                	addi	s1,s1,1
    11c2:	0004c583          	lbu	a1,0(s1)
    11c6:	f9f5                	bnez	a1,11ba <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    11c8:	8bce                	mv	s7,s3
      state = 0;
    11ca:	4981                	li	s3,0
    11cc:	b581                	j	100c <vprintf+0x44>
          s = "(null)";
    11ce:	00001497          	auipc	s1,0x1
    11d2:	b8248493          	addi	s1,s1,-1150 # 1d50 <malloc+0x9e6>
        for (; *s; s++)
    11d6:	02800593          	li	a1,40
    11da:	b7c5                	j	11ba <vprintf+0x1f2>
        putc(fd, '%');
    11dc:	85be                	mv	a1,a5
    11de:	855a                	mv	a0,s6
    11e0:	d2dff0ef          	jal	f0c <putc>
      state = 0;
    11e4:	4981                	li	s3,0
    11e6:	b51d                	j	100c <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    11e8:	8bce                	mv	s7,s3
      state = 0;
    11ea:	4981                	li	s3,0
    11ec:	b505                	j	100c <vprintf+0x44>
    11ee:	6906                	ld	s2,64(sp)
    11f0:	79e2                	ld	s3,56(sp)
    11f2:	7a42                	ld	s4,48(sp)
    11f4:	7aa2                	ld	s5,40(sp)
    11f6:	7b02                	ld	s6,32(sp)
    11f8:	6be2                	ld	s7,24(sp)
    11fa:	6c42                	ld	s8,16(sp)
    }
  }
}
    11fc:	60e6                	ld	ra,88(sp)
    11fe:	6446                	ld	s0,80(sp)
    1200:	64a6                	ld	s1,72(sp)
    1202:	6125                	addi	sp,sp,96
    1204:	8082                	ret
      if (c0 == 'd') {
    1206:	06400713          	li	a4,100
    120a:	e4e78fe3          	beq	a5,a4,1068 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    120e:	f9478693          	addi	a3,a5,-108
    1212:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    1216:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1218:	4701                	li	a4,0
      } else if (c0 == 'u') {
    121a:	07500513          	li	a0,117
    121e:	e8a78ce3          	beq	a5,a0,10b6 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    1222:	f8b60513          	addi	a0,a2,-117
    1226:	e119                	bnez	a0,122c <vprintf+0x264>
    1228:	ea0693e3          	bnez	a3,10ce <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    122c:	f8b58513          	addi	a0,a1,-117
    1230:	e119                	bnez	a0,1236 <vprintf+0x26e>
    1232:	ea071be3          	bnez	a4,10e8 <vprintf+0x120>
      } else if (c0 == 'x') {
    1236:	07800513          	li	a0,120
    123a:	eca784e3          	beq	a5,a0,1102 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    123e:	f8860613          	addi	a2,a2,-120
    1242:	e219                	bnez	a2,1248 <vprintf+0x280>
    1244:	ec069be3          	bnez	a3,111a <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    1248:	f8858593          	addi	a1,a1,-120
    124c:	e199                	bnez	a1,1252 <vprintf+0x28a>
    124e:	ee0713e3          	bnez	a4,1134 <vprintf+0x16c>
      } else if (c0 == 'p') {
    1252:	07000713          	li	a4,112
    1256:	eee78ce3          	beq	a5,a4,114e <vprintf+0x186>
      } else if (c0 == 'c') {
    125a:	06300713          	li	a4,99
    125e:	f2e78ce3          	beq	a5,a4,1196 <vprintf+0x1ce>
      } else if (c0 == 's') {
    1262:	07300713          	li	a4,115
    1266:	f4e782e3          	beq	a5,a4,11aa <vprintf+0x1e2>
      } else if (c0 == '%') {
    126a:	02500713          	li	a4,37
    126e:	f6e787e3          	beq	a5,a4,11dc <vprintf+0x214>
        putc(fd, '%');
    1272:	02500593          	li	a1,37
    1276:	855a                	mv	a0,s6
    1278:	c95ff0ef          	jal	f0c <putc>
        putc(fd, c0);
    127c:	85a6                	mv	a1,s1
    127e:	855a                	mv	a0,s6
    1280:	c8dff0ef          	jal	f0c <putc>
      state = 0;
    1284:	4981                	li	s3,0
    1286:	b359                	j	100c <vprintf+0x44>

0000000000001288 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    1288:	715d                	addi	sp,sp,-80
    128a:	ec06                	sd	ra,24(sp)
    128c:	e822                	sd	s0,16(sp)
    128e:	1000                	addi	s0,sp,32
    1290:	e010                	sd	a2,0(s0)
    1292:	e414                	sd	a3,8(s0)
    1294:	e818                	sd	a4,16(s0)
    1296:	ec1c                	sd	a5,24(s0)
    1298:	03043023          	sd	a6,32(s0)
    129c:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    12a0:	8622                	mv	a2,s0
    12a2:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    12a6:	d23ff0ef          	jal	fc8 <vprintf>
}
    12aa:	60e2                	ld	ra,24(sp)
    12ac:	6442                	ld	s0,16(sp)
    12ae:	6161                	addi	sp,sp,80
    12b0:	8082                	ret

00000000000012b2 <printf>:

void
printf(const char *fmt, ...)
{
    12b2:	711d                	addi	sp,sp,-96
    12b4:	ec06                	sd	ra,24(sp)
    12b6:	e822                	sd	s0,16(sp)
    12b8:	1000                	addi	s0,sp,32
    12ba:	e40c                	sd	a1,8(s0)
    12bc:	e810                	sd	a2,16(s0)
    12be:	ec14                	sd	a3,24(s0)
    12c0:	f018                	sd	a4,32(s0)
    12c2:	f41c                	sd	a5,40(s0)
    12c4:	03043823          	sd	a6,48(s0)
    12c8:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    12cc:	00840613          	addi	a2,s0,8
    12d0:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    12d4:	85aa                	mv	a1,a0
    12d6:	4505                	li	a0,1
    12d8:	cf1ff0ef          	jal	fc8 <vprintf>
}
    12dc:	60e2                	ld	ra,24(sp)
    12de:	6442                	ld	s0,16(sp)
    12e0:	6125                	addi	sp,sp,96
    12e2:	8082                	ret

00000000000012e4 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    12e4:	1141                	addi	sp,sp,-16
    12e6:	e406                	sd	ra,8(sp)
    12e8:	e022                	sd	s0,0(sp)
    12ea:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    12ec:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    12f0:	00002797          	auipc	a5,0x2
    12f4:	d107b783          	ld	a5,-752(a5) # 3000 <freep>
    12f8:	a039                	j	1306 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    12fa:	6398                	ld	a4,0(a5)
    12fc:	00e7e463          	bltu	a5,a4,1304 <free+0x20>
    1300:	00e6ea63          	bltu	a3,a4,1314 <free+0x30>
{
    1304:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1306:	fed7fae3          	bgeu	a5,a3,12fa <free+0x16>
    130a:	6398                	ld	a4,0(a5)
    130c:	00e6e463          	bltu	a3,a4,1314 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1310:	fee7eae3          	bltu	a5,a4,1304 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    1314:	ff852583          	lw	a1,-8(a0)
    1318:	6390                	ld	a2,0(a5)
    131a:	02059813          	slli	a6,a1,0x20
    131e:	01c85713          	srli	a4,a6,0x1c
    1322:	9736                	add	a4,a4,a3
    1324:	02e60563          	beq	a2,a4,134e <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1328:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    132c:	4790                	lw	a2,8(a5)
    132e:	02061593          	slli	a1,a2,0x20
    1332:	01c5d713          	srli	a4,a1,0x1c
    1336:	973e                	add	a4,a4,a5
    1338:	02e68263          	beq	a3,a4,135c <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    133c:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    133e:	00002717          	auipc	a4,0x2
    1342:	ccf73123          	sd	a5,-830(a4) # 3000 <freep>
}
    1346:	60a2                	ld	ra,8(sp)
    1348:	6402                	ld	s0,0(sp)
    134a:	0141                	addi	sp,sp,16
    134c:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    134e:	4618                	lw	a4,8(a2)
    1350:	9f2d                	addw	a4,a4,a1
    1352:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1356:	6398                	ld	a4,0(a5)
    1358:	6310                	ld	a2,0(a4)
    135a:	b7f9                	j	1328 <free+0x44>
    p->s.size += bp->s.size;
    135c:	ff852703          	lw	a4,-8(a0)
    1360:	9f31                	addw	a4,a4,a2
    1362:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1364:	ff053683          	ld	a3,-16(a0)
    1368:	bfd1                	j	133c <free+0x58>

000000000000136a <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    136a:	7139                	addi	sp,sp,-64
    136c:	fc06                	sd	ra,56(sp)
    136e:	f822                	sd	s0,48(sp)
    1370:	f04a                	sd	s2,32(sp)
    1372:	ec4e                	sd	s3,24(sp)
    1374:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    1376:	02051993          	slli	s3,a0,0x20
    137a:	0209d993          	srli	s3,s3,0x20
    137e:	09bd                	addi	s3,s3,15
    1380:	0049d993          	srli	s3,s3,0x4
    1384:	2985                	addiw	s3,s3,1
    1386:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    1388:	00002517          	auipc	a0,0x2
    138c:	c7853503          	ld	a0,-904(a0) # 3000 <freep>
    1390:	c905                	beqz	a0,13c0 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1392:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1394:	4798                	lw	a4,8(a5)
    1396:	09377663          	bgeu	a4,s3,1422 <malloc+0xb8>
    139a:	f426                	sd	s1,40(sp)
    139c:	e852                	sd	s4,16(sp)
    139e:	e456                	sd	s5,8(sp)
    13a0:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    13a2:	8a4e                	mv	s4,s3
    13a4:	6705                	lui	a4,0x1
    13a6:	00e9f363          	bgeu	s3,a4,13ac <malloc+0x42>
    13aa:	6a05                	lui	s4,0x1
    13ac:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    13b0:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    13b4:	00002497          	auipc	s1,0x2
    13b8:	c4c48493          	addi	s1,s1,-948 # 3000 <freep>
  if (p == SBRK_ERROR)
    13bc:	5afd                	li	s5,-1
    13be:	a83d                	j	13fc <malloc+0x92>
    13c0:	f426                	sd	s1,40(sp)
    13c2:	e852                	sd	s4,16(sp)
    13c4:	e456                	sd	s5,8(sp)
    13c6:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    13c8:	00002797          	auipc	a5,0x2
    13cc:	c4878793          	addi	a5,a5,-952 # 3010 <base>
    13d0:	00002717          	auipc	a4,0x2
    13d4:	c2f73823          	sd	a5,-976(a4) # 3000 <freep>
    13d8:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    13da:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    13de:	b7d1                	j	13a2 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    13e0:	6398                	ld	a4,0(a5)
    13e2:	e118                	sd	a4,0(a0)
    13e4:	a899                	j	143a <malloc+0xd0>
  hp->s.size = nu;
    13e6:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    13ea:	0541                	addi	a0,a0,16
    13ec:	ef9ff0ef          	jal	12e4 <free>
  return freep;
    13f0:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    13f2:	c125                	beqz	a0,1452 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    13f4:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    13f6:	4798                	lw	a4,8(a5)
    13f8:	03277163          	bgeu	a4,s2,141a <malloc+0xb0>
    if (p == freep)
    13fc:	6098                	ld	a4,0(s1)
    13fe:	853e                	mv	a0,a5
    1400:	fef71ae3          	bne	a4,a5,13f4 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1404:	8552                	mv	a0,s4
    1406:	9cfff0ef          	jal	dd4 <sbrk>
  if (p == SBRK_ERROR)
    140a:	fd551ee3          	bne	a0,s5,13e6 <malloc+0x7c>
        return 0;
    140e:	4501                	li	a0,0
    1410:	74a2                	ld	s1,40(sp)
    1412:	6a42                	ld	s4,16(sp)
    1414:	6aa2                	ld	s5,8(sp)
    1416:	6b02                	ld	s6,0(sp)
    1418:	a03d                	j	1446 <malloc+0xdc>
    141a:	74a2                	ld	s1,40(sp)
    141c:	6a42                	ld	s4,16(sp)
    141e:	6aa2                	ld	s5,8(sp)
    1420:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    1422:	fae90fe3          	beq	s2,a4,13e0 <malloc+0x76>
        p->s.size -= nunits;
    1426:	4137073b          	subw	a4,a4,s3
    142a:	c798                	sw	a4,8(a5)
        p += p->s.size;
    142c:	02071693          	slli	a3,a4,0x20
    1430:	01c6d713          	srli	a4,a3,0x1c
    1434:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1436:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    143a:	00002717          	auipc	a4,0x2
    143e:	bca73323          	sd	a0,-1082(a4) # 3000 <freep>
      return (void *)(p + 1);
    1442:	01078513          	addi	a0,a5,16
  }
}
    1446:	70e2                	ld	ra,56(sp)
    1448:	7442                	ld	s0,48(sp)
    144a:	7902                	ld	s2,32(sp)
    144c:	69e2                	ld	s3,24(sp)
    144e:	6121                	addi	sp,sp,64
    1450:	8082                	ret
    1452:	74a2                	ld	s1,40(sp)
    1454:	6a42                	ld	s4,16(sp)
    1456:	6aa2                	ld	s5,8(sp)
    1458:	6b02                	ld	s6,0(sp)
    145a:	b7f5                	j	1446 <malloc+0xdc>
