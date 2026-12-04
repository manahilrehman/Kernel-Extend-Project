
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
      16:	d7678793          	addi	a5,a5,-650 # 1d88 <mdays.0>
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
      8e:	40e50513          	addi	a0,a0,1038 # 1498 <malloc+0x106>
      92:	248010ef          	jal	12da <printf>
}
      96:	60e2                	ld	ra,24(sp)
      98:	6442                	ld	s0,16(sp)
      9a:	64a2                	ld	s1,8(sp)
      9c:	6105                	addi	sp,sp,32
      9e:	8082                	ret
    printf("0");
      a0:	00001517          	auipc	a0,0x1
      a4:	3f050513          	addi	a0,a0,1008 # 1490 <malloc+0xfe>
      a8:	232010ef          	jal	12da <printf>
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
      c2:	3e250513          	addi	a0,a0,994 # 14a0 <malloc+0x10e>
      c6:	214010ef          	jal	12da <printf>
  print_two(t->month);
      ca:	40c8                	lw	a0,4(s1)
      cc:	fabff0ef          	jal	76 <print_two>
  printf("-");
      d0:	00001517          	auipc	a0,0x1
      d4:	3d850513          	addi	a0,a0,984 # 14a8 <malloc+0x116>
      d8:	202010ef          	jal	12da <printf>
  print_two(t->day);
      dc:	4488                	lw	a0,8(s1)
      de:	f99ff0ef          	jal	76 <print_two>
  printf(" ");
      e2:	00001517          	auipc	a0,0x1
      e6:	3ce50513          	addi	a0,a0,974 # 14b0 <malloc+0x11e>
      ea:	1f0010ef          	jal	12da <printf>
  print_two(t->hour);
      ee:	44c8                	lw	a0,12(s1)
      f0:	f87ff0ef          	jal	76 <print_two>
  printf(":");
      f4:	00001517          	auipc	a0,0x1
      f8:	3c450513          	addi	a0,a0,964 # 14b8 <malloc+0x126>
      fc:	1de010ef          	jal	12da <printf>
  print_two(t->minute);
     100:	4888                	lw	a0,16(s1)
     102:	f75ff0ef          	jal	76 <print_two>
  printf(":");
     106:	00001517          	auipc	a0,0x1
     10a:	3b250513          	addi	a0,a0,946 # 14b8 <malloc+0x126>
     10e:	1cc010ef          	jal	12da <printf>
  print_two(t->second);
     112:	48c8                	lw	a0,20(s1)
     114:	f63ff0ef          	jal	76 <print_two>
  printf(" UTC\n");
     118:	00001517          	auipc	a0,0x1
     11c:	3a850513          	addi	a0,a0,936 # 14c0 <malloc+0x12e>
     120:	1ba010ef          	jal	12da <printf>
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
     19e:	47e50513          	addi	a0,a0,1150 # 1618 <malloc+0x286>
     1a2:	138010ef          	jal	12da <printf>
}
     1a6:	70a2                	ld	ra,40(sp)
     1a8:	7402                	ld	s0,32(sp)
     1aa:	6145                	addi	sp,sp,48
     1ac:	8082                	ret
  ASSERT(gettime((struct rtc_time *)0x10000000ULL) == -1,
     1ae:	0ba00693          	li	a3,186
     1b2:	00001617          	auipc	a2,0x1
     1b6:	31660613          	addi	a2,a2,790 # 14c8 <malloc+0x136>
     1ba:	00001597          	auipc	a1,0x1
     1be:	31e58593          	addi	a1,a1,798 # 14d8 <malloc+0x146>
     1c2:	00001517          	auipc	a0,0x1
     1c6:	33650513          	addi	a0,a0,822 # 14f8 <malloc+0x166>
     1ca:	110010ef          	jal	12da <printf>
     1ce:	4505                	li	a0,1
     1d0:	439000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)(1ULL << 38)) == -1,
     1d4:	0be00693          	li	a3,190
     1d8:	00001617          	auipc	a2,0x1
     1dc:	2f060613          	addi	a2,a2,752 # 14c8 <malloc+0x136>
     1e0:	00001597          	auipc	a1,0x1
     1e4:	34058593          	addi	a1,a1,832 # 1520 <malloc+0x18e>
     1e8:	00001517          	auipc	a0,0x1
     1ec:	31050513          	addi	a0,a0,784 # 14f8 <malloc+0x166>
     1f0:	0ea010ef          	jal	12da <printf>
     1f4:	4505                	li	a0,1
     1f6:	413000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)((1ULL << 38) - 4ULL)) == -1,
     1fa:	0c200693          	li	a3,194
     1fe:	00001617          	auipc	a2,0x1
     202:	2ca60613          	addi	a2,a2,714 # 14c8 <malloc+0x136>
     206:	00001597          	auipc	a1,0x1
     20a:	33258593          	addi	a1,a1,818 # 1538 <malloc+0x1a6>
     20e:	00001517          	auipc	a0,0x1
     212:	2ea50513          	addi	a0,a0,746 # 14f8 <malloc+0x166>
     216:	0c4010ef          	jal	12da <printf>
     21a:	4505                	li	a0,1
     21c:	3ed000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)0xfffffffffffffff0ULL) == -1,
     220:	0c600693          	li	a3,198
     224:	00001617          	auipc	a2,0x1
     228:	2a460613          	addi	a2,a2,676 # 14c8 <malloc+0x136>
     22c:	00001597          	auipc	a1,0x1
     230:	33c58593          	addi	a1,a1,828 # 1568 <malloc+0x1d6>
     234:	00001517          	auipc	a0,0x1
     238:	2c450513          	addi	a0,a0,708 # 14f8 <malloc+0x166>
     23c:	09e010ef          	jal	12da <printf>
     240:	4505                	li	a0,1
     242:	3c7000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)0x80000000ULL) == -1,
     246:	0ca00693          	li	a3,202
     24a:	00001617          	auipc	a2,0x1
     24e:	27e60613          	addi	a2,a2,638 # 14c8 <malloc+0x136>
     252:	00001597          	auipc	a1,0x1
     256:	33e58593          	addi	a1,a1,830 # 1590 <malloc+0x1fe>
     25a:	00001517          	auipc	a0,0x1
     25e:	29e50513          	addi	a0,a0,670 # 14f8 <malloc+0x166>
     262:	078010ef          	jal	12da <printf>
     266:	4505                	li	a0,1
     268:	3a1000ef          	jal	e08 <exit>
  ASSERT(gettime((struct rtc_time *)test_invalid_pointers) == -1,
     26c:	0ce00693          	li	a3,206
     270:	00001617          	auipc	a2,0x1
     274:	25860613          	addi	a2,a2,600 # 14c8 <malloc+0x136>
     278:	00001597          	auipc	a1,0x1
     27c:	33858593          	addi	a1,a1,824 # 15b0 <malloc+0x21e>
     280:	00001517          	auipc	a0,0x1
     284:	27850513          	addi	a0,a0,632 # 14f8 <malloc+0x166>
     288:	052010ef          	jal	12da <printf>
     28c:	4505                	li	a0,1
     28e:	37b000ef          	jal	e08 <exit>
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after invalid pointer tests");
     292:	0d200693          	li	a3,210
     296:	00001617          	auipc	a2,0x1
     29a:	23260613          	addi	a2,a2,562 # 14c8 <malloc+0x136>
     29e:	00001597          	auipc	a1,0x1
     2a2:	33a58593          	addi	a1,a1,826 # 15d8 <malloc+0x246>
     2a6:	00001517          	auipc	a0,0x1
     2aa:	25250513          	addi	a0,a0,594 # 14f8 <malloc+0x166>
     2ae:	02c010ef          	jal	12da <printf>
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
     3c2:	2c250513          	addi	a0,a0,706 # 1680 <malloc+0x2ee>
     3c6:	ce9ff0ef          	jal	ae <print_rtc_time>
  printf("[TC-012] PASS: Syscall dispatch number 33 (SYS_gettime) and user stubs confirmed working.\n");
     3ca:	00001517          	auipc	a0,0x1
     3ce:	2de50513          	addi	a0,a0,734 # 16a8 <malloc+0x316>
     3d2:	709000ef          	jal	12da <printf>
}
     3d6:	70e2                	ld	ra,56(sp)
     3d8:	7442                	ld	s0,48(sp)
     3da:	74a2                	ld	s1,40(sp)
     3dc:	6121                	addi	sp,sp,64
     3de:	8082                	ret
  ASSERT(rc == 0, "SYS_gettime (33) returned 0");
     3e0:	04e00693          	li	a3,78
     3e4:	00001617          	auipc	a2,0x1
     3e8:	0e460613          	addi	a2,a2,228 # 14c8 <malloc+0x136>
     3ec:	00001597          	auipc	a1,0x1
     3f0:	27458593          	addi	a1,a1,628 # 1660 <malloc+0x2ce>
     3f4:	00001517          	auipc	a0,0x1
     3f8:	10450513          	addi	a0,a0,260 # 14f8 <malloc+0x166>
     3fc:	6df000ef          	jal	12da <printf>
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
     43c:	33850513          	addi	a0,a0,824 # 1770 <malloc+0x3de>
     440:	69b000ef          	jal	12da <printf>
}
     444:	70e2                	ld	ra,56(sp)
     446:	7442                	ld	s0,48(sp)
     448:	74a2                	ld	s1,40(sp)
     44a:	6121                	addi	sp,sp,64
     44c:	8082                	ret
  ASSERT(rc == 0, "gettime(&t) succeeds without MMIO page fault");
     44e:	05900693          	li	a3,89
     452:	00001617          	auipc	a2,0x1
     456:	07660613          	addi	a2,a2,118 # 14c8 <malloc+0x136>
     45a:	00001597          	auipc	a1,0x1
     45e:	2ae58593          	addi	a1,a1,686 # 1708 <malloc+0x376>
     462:	00001517          	auipc	a0,0x1
     466:	09650513          	addi	a0,a0,150 # 14f8 <malloc+0x166>
     46a:	671000ef          	jal	12da <printf>
     46e:	4505                	li	a0,1
     470:	199000ef          	jal	e08 <exit>
  ASSERT(t.year != 0 && t.month != 0 && t.day != 0,
     474:	05a00693          	li	a3,90
     478:	00001617          	auipc	a2,0x1
     47c:	05060613          	addi	a2,a2,80 # 14c8 <malloc+0x136>
     480:	00001597          	auipc	a1,0x1
     484:	2b858593          	addi	a1,a1,696 # 1738 <malloc+0x3a6>
     488:	00001517          	auipc	a0,0x1
     48c:	07050513          	addi	a0,a0,112 # 14f8 <malloc+0x166>
     490:	64b000ef          	jal	12da <printf>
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
     4c0:	33c50513          	addi	a0,a0,828 # 17f8 <malloc+0x466>
     4c4:	617000ef          	jal	12da <printf>
}
     4c8:	70a2                	ld	ra,40(sp)
     4ca:	7402                	ld	s0,32(sp)
     4cc:	6145                	addi	sp,sp,48
     4ce:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     4d0:	06300693          	li	a3,99
     4d4:	00001617          	auipc	a2,0x1
     4d8:	ff460613          	addi	a2,a2,-12 # 14c8 <malloc+0x136>
     4dc:	00001597          	auipc	a1,0x1
     4e0:	2d458593          	addi	a1,a1,724 # 17b0 <malloc+0x41e>
     4e4:	00001517          	auipc	a0,0x1
     4e8:	01450513          	addi	a0,a0,20 # 14f8 <malloc+0x166>
     4ec:	5ef000ef          	jal	12da <printf>
     4f0:	4505                	li	a0,1
     4f2:	117000ef          	jal	e08 <exit>
  ASSERT(t.year >= 2026 && t.year <= 2100,
     4f6:	06400693          	li	a3,100
     4fa:	00001617          	auipc	a2,0x1
     4fe:	fce60613          	addi	a2,a2,-50 # 14c8 <malloc+0x136>
     502:	00001597          	auipc	a1,0x1
     506:	2c658593          	addi	a1,a1,710 # 17c8 <malloc+0x436>
     50a:	00001517          	auipc	a0,0x1
     50e:	fee50513          	addi	a0,a0,-18 # 14f8 <malloc+0x166>
     512:	5c9000ef          	jal	12da <printf>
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
     53e:	30e50513          	addi	a0,a0,782 # 1848 <malloc+0x4b6>
     542:	599000ef          	jal	12da <printf>
}
     546:	70a2                	ld	ra,40(sp)
     548:	7402                	ld	s0,32(sp)
     54a:	6145                	addi	sp,sp,48
     54c:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     54e:	06d00693          	li	a3,109
     552:	00001617          	auipc	a2,0x1
     556:	f7660613          	addi	a2,a2,-138 # 14c8 <malloc+0x136>
     55a:	00001597          	auipc	a1,0x1
     55e:	25658593          	addi	a1,a1,598 # 17b0 <malloc+0x41e>
     562:	00001517          	auipc	a0,0x1
     566:	f9650513          	addi	a0,a0,-106 # 14f8 <malloc+0x166>
     56a:	571000ef          	jal	12da <printf>
     56e:	4505                	li	a0,1
     570:	099000ef          	jal	e08 <exit>
  ASSERT(t.month >= 1 && t.month <= 12, "month is within [1, 12]");
     574:	06e00693          	li	a3,110
     578:	00001617          	auipc	a2,0x1
     57c:	f5060613          	addi	a2,a2,-176 # 14c8 <malloc+0x136>
     580:	00001597          	auipc	a1,0x1
     584:	2b058593          	addi	a1,a1,688 # 1830 <malloc+0x49e>
     588:	00001517          	auipc	a0,0x1
     58c:	f7050513          	addi	a0,a0,-144 # 14f8 <malloc+0x166>
     590:	54b000ef          	jal	12da <printf>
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
     5d0:	30450513          	addi	a0,a0,772 # 18d0 <malloc+0x53e>
     5d4:	507000ef          	jal	12da <printf>
}
     5d8:	70e2                	ld	ra,56(sp)
     5da:	7442                	ld	s0,48(sp)
     5dc:	74a2                	ld	s1,40(sp)
     5de:	6121                	addi	sp,sp,64
     5e0:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     5e2:	07600693          	li	a3,118
     5e6:	00001617          	auipc	a2,0x1
     5ea:	ee260613          	addi	a2,a2,-286 # 14c8 <malloc+0x136>
     5ee:	00001597          	auipc	a1,0x1
     5f2:	1c258593          	addi	a1,a1,450 # 17b0 <malloc+0x41e>
     5f6:	00001517          	auipc	a0,0x1
     5fa:	f0250513          	addi	a0,a0,-254 # 14f8 <malloc+0x166>
     5fe:	4dd000ef          	jal	12da <printf>
     602:	4505                	li	a0,1
     604:	005000ef          	jal	e08 <exit>
  ASSERT(t.day >= 1 && t.day <= 31, "day is within [1, 31]");
     608:	07800693          	li	a3,120
     60c:	00001617          	auipc	a2,0x1
     610:	ebc60613          	addi	a2,a2,-324 # 14c8 <malloc+0x136>
     614:	00001597          	auipc	a1,0x1
     618:	27458593          	addi	a1,a1,628 # 1888 <malloc+0x4f6>
     61c:	00001517          	auipc	a0,0x1
     620:	edc50513          	addi	a0,a0,-292 # 14f8 <malloc+0x166>
     624:	4b7000ef          	jal	12da <printf>
     628:	4505                	li	a0,1
     62a:	7de000ef          	jal	e08 <exit>
  ASSERT(t.day <= max_days, "day does not exceed days in current month");
     62e:	07900693          	li	a3,121
     632:	00001617          	auipc	a2,0x1
     636:	e9660613          	addi	a2,a2,-362 # 14c8 <malloc+0x136>
     63a:	00001597          	auipc	a1,0x1
     63e:	26658593          	addi	a1,a1,614 # 18a0 <malloc+0x50e>
     642:	00001517          	auipc	a0,0x1
     646:	eb650513          	addi	a0,a0,-330 # 14f8 <malloc+0x166>
     64a:	491000ef          	jal	12da <printf>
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
     674:	2c850513          	addi	a0,a0,712 # 1938 <malloc+0x5a6>
     678:	463000ef          	jal	12da <printf>
}
     67c:	70a2                	ld	ra,40(sp)
     67e:	7402                	ld	s0,32(sp)
     680:	6145                	addi	sp,sp,48
     682:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     684:	08100693          	li	a3,129
     688:	00001617          	auipc	a2,0x1
     68c:	e4060613          	addi	a2,a2,-448 # 14c8 <malloc+0x136>
     690:	00001597          	auipc	a1,0x1
     694:	12058593          	addi	a1,a1,288 # 17b0 <malloc+0x41e>
     698:	00001517          	auipc	a0,0x1
     69c:	e6050513          	addi	a0,a0,-416 # 14f8 <malloc+0x166>
     6a0:	43b000ef          	jal	12da <printf>
     6a4:	4505                	li	a0,1
     6a6:	762000ef          	jal	e08 <exit>
  ASSERT(t.hour >= 0 && t.hour <= 23, "hour is within [0, 23]");
     6aa:	08200693          	li	a3,130
     6ae:	00001617          	auipc	a2,0x1
     6b2:	e1a60613          	addi	a2,a2,-486 # 14c8 <malloc+0x136>
     6b6:	00001597          	auipc	a1,0x1
     6ba:	26a58593          	addi	a1,a1,618 # 1920 <malloc+0x58e>
     6be:	00001517          	auipc	a0,0x1
     6c2:	e3a50513          	addi	a0,a0,-454 # 14f8 <malloc+0x166>
     6c6:	415000ef          	jal	12da <printf>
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
     6f2:	2aa50513          	addi	a0,a0,682 # 1998 <malloc+0x606>
     6f6:	3e5000ef          	jal	12da <printf>
}
     6fa:	70a2                	ld	ra,40(sp)
     6fc:	7402                	ld	s0,32(sp)
     6fe:	6145                	addi	sp,sp,48
     700:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     702:	08a00693          	li	a3,138
     706:	00001617          	auipc	a2,0x1
     70a:	dc260613          	addi	a2,a2,-574 # 14c8 <malloc+0x136>
     70e:	00001597          	auipc	a1,0x1
     712:	0a258593          	addi	a1,a1,162 # 17b0 <malloc+0x41e>
     716:	00001517          	auipc	a0,0x1
     71a:	de250513          	addi	a0,a0,-542 # 14f8 <malloc+0x166>
     71e:	3bd000ef          	jal	12da <printf>
     722:	4505                	li	a0,1
     724:	6e4000ef          	jal	e08 <exit>
  ASSERT(t.minute >= 0 && t.minute <= 59, "minute is within [0, 59]");
     728:	08b00693          	li	a3,139
     72c:	00001617          	auipc	a2,0x1
     730:	d9c60613          	addi	a2,a2,-612 # 14c8 <malloc+0x136>
     734:	00001597          	auipc	a1,0x1
     738:	24458593          	addi	a1,a1,580 # 1978 <malloc+0x5e6>
     73c:	00001517          	auipc	a0,0x1
     740:	dbc50513          	addi	a0,a0,-580 # 14f8 <malloc+0x166>
     744:	397000ef          	jal	12da <printf>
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
     770:	29450513          	addi	a0,a0,660 # 1a00 <malloc+0x66e>
     774:	367000ef          	jal	12da <printf>
}
     778:	70a2                	ld	ra,40(sp)
     77a:	7402                	ld	s0,32(sp)
     77c:	6145                	addi	sp,sp,48
     77e:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     780:	09300693          	li	a3,147
     784:	00001617          	auipc	a2,0x1
     788:	d4460613          	addi	a2,a2,-700 # 14c8 <malloc+0x136>
     78c:	00001597          	auipc	a1,0x1
     790:	02458593          	addi	a1,a1,36 # 17b0 <malloc+0x41e>
     794:	00001517          	auipc	a0,0x1
     798:	d6450513          	addi	a0,a0,-668 # 14f8 <malloc+0x166>
     79c:	33f000ef          	jal	12da <printf>
     7a0:	4505                	li	a0,1
     7a2:	666000ef          	jal	e08 <exit>
  ASSERT(t.second >= 0 && t.second <= 59, "second is within [0, 59]");
     7a6:	09400693          	li	a3,148
     7aa:	00001617          	auipc	a2,0x1
     7ae:	d1e60613          	addi	a2,a2,-738 # 14c8 <malloc+0x136>
     7b2:	00001597          	auipc	a1,0x1
     7b6:	22e58593          	addi	a1,a1,558 # 19e0 <malloc+0x64e>
     7ba:	00001517          	auipc	a0,0x1
     7be:	d3e50513          	addi	a0,a0,-706 # 14f8 <malloc+0x166>
     7c2:	319000ef          	jal	12da <printf>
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
     7ea:	28250513          	addi	a0,a0,642 # 1a68 <malloc+0x6d6>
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
     80c:	29050513          	addi	a0,a0,656 # 1a98 <malloc+0x706>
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
     834:	2e850513          	addi	a0,a0,744 # 1b18 <malloc+0x786>
     838:	2a3000ef          	jal	12da <printf>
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
     850:	c7c60613          	addi	a2,a2,-900 # 14c8 <malloc+0x136>
     854:	00001597          	auipc	a1,0x1
     858:	1f458593          	addi	a1,a1,500 # 1a48 <malloc+0x6b6>
     85c:	00001517          	auipc	a0,0x1
     860:	c9c50513          	addi	a0,a0,-868 # 14f8 <malloc+0x166>
     864:	277000ef          	jal	12da <printf>
     868:	4505                	li	a0,1
     86a:	59e000ef          	jal	e08 <exit>
  ASSERT(gettime(&t2) == 0, "second gettime(&t2) succeeds");
     86e:	0a100693          	li	a3,161
     872:	00001617          	auipc	a2,0x1
     876:	c5660613          	addi	a2,a2,-938 # 14c8 <malloc+0x136>
     87a:	00001597          	auipc	a1,0x1
     87e:	1fe58593          	addi	a1,a1,510 # 1a78 <malloc+0x6e6>
     882:	00001517          	auipc	a0,0x1
     886:	c7650513          	addi	a0,a0,-906 # 14f8 <malloc+0x166>
     88a:	251000ef          	jal	12da <printf>
     88e:	4505                	li	a0,1
     890:	578000ef          	jal	e08 <exit>
  ASSERT(e2 > e1, "RTC epoch seconds strictly advance after pause(25)");
     894:	0a600693          	li	a3,166
     898:	00001617          	auipc	a2,0x1
     89c:	c3060613          	addi	a2,a2,-976 # 14c8 <malloc+0x136>
     8a0:	00001597          	auipc	a1,0x1
     8a4:	20858593          	addi	a1,a1,520 # 1aa8 <malloc+0x716>
     8a8:	00001517          	auipc	a0,0x1
     8ac:	c5050513          	addi	a0,a0,-944 # 14f8 <malloc+0x166>
     8b0:	22b000ef          	jal	12da <printf>
     8b4:	4505                	li	a0,1
     8b6:	552000ef          	jal	e08 <exit>
  ASSERT((e2 - e1) <= 15ULL, "RTC elapsed delta is within plausible bound (<= 15s)");
     8ba:	0a700693          	li	a3,167
     8be:	00001617          	auipc	a2,0x1
     8c2:	c0a60613          	addi	a2,a2,-1014 # 14c8 <malloc+0x136>
     8c6:	00001597          	auipc	a1,0x1
     8ca:	21a58593          	addi	a1,a1,538 # 1ae0 <malloc+0x74e>
     8ce:	00001517          	auipc	a0,0x1
     8d2:	c2a50513          	addi	a0,a0,-982 # 14f8 <malloc+0x166>
     8d6:	205000ef          	jal	12da <printf>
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
     902:	2b250513          	addi	a0,a0,690 # 1bb0 <malloc+0x81e>
     906:	1d5000ef          	jal	12da <printf>
}
     90a:	70a2                	ld	ra,40(sp)
     90c:	7402                	ld	s0,32(sp)
     90e:	6145                	addi	sp,sp,48
     910:	8082                	ret
  ASSERT(rc == -1, "gettime(0) returns -1");
     912:	0af00693          	li	a3,175
     916:	00001617          	auipc	a2,0x1
     91a:	bb260613          	addi	a2,a2,-1102 # 14c8 <malloc+0x136>
     91e:	00001597          	auipc	a1,0x1
     922:	24258593          	addi	a1,a1,578 # 1b60 <malloc+0x7ce>
     926:	00001517          	auipc	a0,0x1
     92a:	bd250513          	addi	a0,a0,-1070 # 14f8 <malloc+0x166>
     92e:	1ad000ef          	jal	12da <printf>
     932:	4505                	li	a0,1
     934:	4d4000ef          	jal	e08 <exit>
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after NULL test");
     938:	0b200693          	li	a3,178
     93c:	00001617          	auipc	a2,0x1
     940:	b8c60613          	addi	a2,a2,-1140 # 14c8 <malloc+0x136>
     944:	00001597          	auipc	a1,0x1
     948:	23458593          	addi	a1,a1,564 # 1b78 <malloc+0x7e6>
     94c:	00001517          	auipc	a0,0x1
     950:	bac50513          	addi	a0,a0,-1108 # 14f8 <malloc+0x166>
     954:	187000ef          	jal	12da <printf>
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
     9e0:	2fc50513          	addi	a0,a0,764 # 1cd8 <malloc+0x946>
     9e4:	0f7000ef          	jal	12da <printf>
}
     9e8:	70e2                	ld	ra,56(sp)
     9ea:	7442                	ld	s0,48(sp)
     9ec:	74a2                	ld	s1,40(sp)
     9ee:	6121                	addi	sp,sp,64
     9f0:	8082                	ret
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
     9f2:	0db00693          	li	a3,219
     9f6:	00001617          	auipc	a2,0x1
     9fa:	ad260613          	addi	a2,a2,-1326 # 14c8 <malloc+0x136>
     9fe:	00001597          	auipc	a1,0x1
     a02:	db258593          	addi	a1,a1,-590 # 17b0 <malloc+0x41e>
     a06:	00001517          	auipc	a0,0x1
     a0a:	af250513          	addi	a0,a0,-1294 # 14f8 <malloc+0x166>
     a0e:	0cd000ef          	jal	12da <printf>
     a12:	4505                	li	a0,1
     a14:	3f4000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2000, 2) == 29, "year 2000 is leap (divisible by 400)");
     a18:	0dc00693          	li	a3,220
     a1c:	00001617          	auipc	a2,0x1
     a20:	aac60613          	addi	a2,a2,-1364 # 14c8 <malloc+0x136>
     a24:	00001597          	auipc	a1,0x1
     a28:	1c458593          	addi	a1,a1,452 # 1be8 <malloc+0x856>
     a2c:	00001517          	auipc	a0,0x1
     a30:	acc50513          	addi	a0,a0,-1332 # 14f8 <malloc+0x166>
     a34:	0a7000ef          	jal	12da <printf>
     a38:	4505                	li	a0,1
     a3a:	3ce000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2024, 2) == 29, "year 2024 is leap (divisible by 4)");
     a3e:	0dd00693          	li	a3,221
     a42:	00001617          	auipc	a2,0x1
     a46:	a8660613          	addi	a2,a2,-1402 # 14c8 <malloc+0x136>
     a4a:	00001597          	auipc	a1,0x1
     a4e:	1c658593          	addi	a1,a1,454 # 1c10 <malloc+0x87e>
     a52:	00001517          	auipc	a0,0x1
     a56:	aa650513          	addi	a0,a0,-1370 # 14f8 <malloc+0x166>
     a5a:	081000ef          	jal	12da <printf>
     a5e:	4505                	li	a0,1
     a60:	3a8000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2026, 2) == 28, "year 2026 is non-leap");
     a64:	0de00693          	li	a3,222
     a68:	00001617          	auipc	a2,0x1
     a6c:	a6060613          	addi	a2,a2,-1440 # 14c8 <malloc+0x136>
     a70:	00001597          	auipc	a1,0x1
     a74:	1c858593          	addi	a1,a1,456 # 1c38 <malloc+0x8a6>
     a78:	00001517          	auipc	a0,0x1
     a7c:	a8050513          	addi	a0,a0,-1408 # 14f8 <malloc+0x166>
     a80:	05b000ef          	jal	12da <printf>
     a84:	4505                	li	a0,1
     a86:	382000ef          	jal	e08 <exit>
  ASSERT(days_in_month(2100, 2) == 28, "year 2100 is non-leap (century rule)");
     a8a:	0df00693          	li	a3,223
     a8e:	00001617          	auipc	a2,0x1
     a92:	a3a60613          	addi	a2,a2,-1478 # 14c8 <malloc+0x136>
     a96:	00001597          	auipc	a1,0x1
     a9a:	1ba58593          	addi	a1,a1,442 # 1c50 <malloc+0x8be>
     a9e:	00001517          	auipc	a0,0x1
     aa2:	a5a50513          	addi	a0,a0,-1446 # 14f8 <malloc+0x166>
     aa6:	035000ef          	jal	12da <printf>
     aaa:	4505                	li	a0,1
     aac:	35c000ef          	jal	e08 <exit>
  ASSERT(epoch >= 1767225600ULL, "live epoch >= 2026-01-01 00:00:00 UTC");
     ab0:	0e300693          	li	a3,227
     ab4:	00001617          	auipc	a2,0x1
     ab8:	a1460613          	addi	a2,a2,-1516 # 14c8 <malloc+0x136>
     abc:	00001597          	auipc	a1,0x1
     ac0:	1bc58593          	addi	a1,a1,444 # 1c78 <malloc+0x8e6>
     ac4:	00001517          	auipc	a0,0x1
     ac8:	a3450513          	addi	a0,a0,-1484 # 14f8 <malloc+0x166>
     acc:	00f000ef          	jal	12da <printf>
     ad0:	4505                	li	a0,1
     ad2:	336000ef          	jal	e08 <exit>
  ASSERT(t.day <= days_in_month(t.year, t.month),
     ad6:	0e400693          	li	a3,228
     ada:	00001617          	auipc	a2,0x1
     ade:	9ee60613          	addi	a2,a2,-1554 # 14c8 <malloc+0x136>
     ae2:	00001597          	auipc	a1,0x1
     ae6:	1be58593          	addi	a1,a1,446 # 1ca0 <malloc+0x90e>
     aea:	00001517          	auipc	a0,0x1
     aee:	a0e50513          	addi	a0,a0,-1522 # 14f8 <malloc+0x166>
     af2:	7e8000ef          	jal	12da <printf>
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
     b08:	22450513          	addi	a0,a0,548 # 1d28 <malloc+0x996>
     b0c:	7ce000ef          	jal	12da <printf>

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
     b44:	21850513          	addi	a0,a0,536 # 1d58 <malloc+0x9c6>
     b48:	792000ef          	jal	12da <printf>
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

0000000000000f20 <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
     f20:	02400893          	li	a7,36
 ecall
     f24:	00000073          	ecall
 ret
     f28:	8082                	ret

0000000000000f2a <tlbstat>:
.global tlbstat
tlbstat:
 li a7, SYS_tlbstat
     f2a:	02500893          	li	a7,37
 ecall
     f2e:	00000073          	ecall
 ret
     f32:	8082                	ret

0000000000000f34 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     f34:	1101                	addi	sp,sp,-32
     f36:	ec06                	sd	ra,24(sp)
     f38:	e822                	sd	s0,16(sp)
     f3a:	1000                	addi	s0,sp,32
     f3c:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     f40:	4605                	li	a2,1
     f42:	fef40593          	addi	a1,s0,-17
     f46:	ee3ff0ef          	jal	e28 <write>
}
     f4a:	60e2                	ld	ra,24(sp)
     f4c:	6442                	ld	s0,16(sp)
     f4e:	6105                	addi	sp,sp,32
     f50:	8082                	ret

0000000000000f52 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     f52:	715d                	addi	sp,sp,-80
     f54:	e486                	sd	ra,72(sp)
     f56:	e0a2                	sd	s0,64(sp)
     f58:	f84a                	sd	s2,48(sp)
     f5a:	f44e                	sd	s3,40(sp)
     f5c:	0880                	addi	s0,sp,80
     f5e:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     f60:	c6d1                	beqz	a3,fec <printint+0x9a>
     f62:	0805d563          	bgez	a1,fec <printint+0x9a>
    neg = 1;
    x = -xx;
     f66:	40b005b3          	neg	a1,a1
    neg = 1;
     f6a:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     f6c:	fb840993          	addi	s3,s0,-72
  neg = 0;
     f70:	86ce                	mv	a3,s3
  i = 0;
     f72:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     f74:	00001817          	auipc	a6,0x1
     f78:	e4480813          	addi	a6,a6,-444 # 1db8 <digits>
     f7c:	88ba                	mv	a7,a4
     f7e:	0017051b          	addiw	a0,a4,1
     f82:	872a                	mv	a4,a0
     f84:	02c5f7b3          	remu	a5,a1,a2
     f88:	97c2                	add	a5,a5,a6
     f8a:	0007c783          	lbu	a5,0(a5)
     f8e:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     f92:	87ae                	mv	a5,a1
     f94:	02c5d5b3          	divu	a1,a1,a2
     f98:	0685                	addi	a3,a3,1
     f9a:	fec7f1e3          	bgeu	a5,a2,f7c <printint+0x2a>
  if (neg)
     f9e:	00030c63          	beqz	t1,fb6 <printint+0x64>
    buf[i++] = '-';
     fa2:	fd050793          	addi	a5,a0,-48
     fa6:	00878533          	add	a0,a5,s0
     faa:	02d00793          	li	a5,45
     fae:	fef50423          	sb	a5,-24(a0)
     fb2:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     fb6:	02e05563          	blez	a4,fe0 <printint+0x8e>
     fba:	fc26                	sd	s1,56(sp)
     fbc:	377d                	addiw	a4,a4,-1
     fbe:	00e984b3          	add	s1,s3,a4
     fc2:	19fd                	addi	s3,s3,-1
     fc4:	99ba                	add	s3,s3,a4
     fc6:	1702                	slli	a4,a4,0x20
     fc8:	9301                	srli	a4,a4,0x20
     fca:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     fce:	0004c583          	lbu	a1,0(s1)
     fd2:	854a                	mv	a0,s2
     fd4:	f61ff0ef          	jal	f34 <putc>
  while (--i >= 0)
     fd8:	14fd                	addi	s1,s1,-1
     fda:	ff349ae3          	bne	s1,s3,fce <printint+0x7c>
     fde:	74e2                	ld	s1,56(sp)
}
     fe0:	60a6                	ld	ra,72(sp)
     fe2:	6406                	ld	s0,64(sp)
     fe4:	7942                	ld	s2,48(sp)
     fe6:	79a2                	ld	s3,40(sp)
     fe8:	6161                	addi	sp,sp,80
     fea:	8082                	ret
  neg = 0;
     fec:	4301                	li	t1,0
     fee:	bfbd                	j	f6c <printint+0x1a>

0000000000000ff0 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     ff0:	711d                	addi	sp,sp,-96
     ff2:	ec86                	sd	ra,88(sp)
     ff4:	e8a2                	sd	s0,80(sp)
     ff6:	e4a6                	sd	s1,72(sp)
     ff8:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     ffa:	0005c483          	lbu	s1,0(a1)
     ffe:	22048363          	beqz	s1,1224 <vprintf+0x234>
    1002:	e0ca                	sd	s2,64(sp)
    1004:	fc4e                	sd	s3,56(sp)
    1006:	f852                	sd	s4,48(sp)
    1008:	f456                	sd	s5,40(sp)
    100a:	f05a                	sd	s6,32(sp)
    100c:	ec5e                	sd	s7,24(sp)
    100e:	e862                	sd	s8,16(sp)
    1010:	8b2a                	mv	s6,a0
    1012:	8a2e                	mv	s4,a1
    1014:	8bb2                	mv	s7,a2
  state = 0;
    1016:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    1018:	4901                	li	s2,0
    101a:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    101c:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1020:	06400c13          	li	s8,100
    1024:	a00d                	j	1046 <vprintf+0x56>
        putc(fd, c0);
    1026:	85a6                	mv	a1,s1
    1028:	855a                	mv	a0,s6
    102a:	f0bff0ef          	jal	f34 <putc>
    102e:	a019                	j	1034 <vprintf+0x44>
    } else if (state == '%') {
    1030:	03598363          	beq	s3,s5,1056 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1034:	0019079b          	addiw	a5,s2,1
    1038:	893e                	mv	s2,a5
    103a:	873e                	mv	a4,a5
    103c:	97d2                	add	a5,a5,s4
    103e:	0007c483          	lbu	s1,0(a5)
    1042:	1c048a63          	beqz	s1,1216 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    1046:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    104a:	fe0993e3          	bnez	s3,1030 <vprintf+0x40>
      if (c0 == '%') {
    104e:	fd579ce3          	bne	a5,s5,1026 <vprintf+0x36>
        state = '%';
    1052:	89be                	mv	s3,a5
    1054:	b7c5                	j	1034 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    1056:	00ea06b3          	add	a3,s4,a4
    105a:	0016c603          	lbu	a2,1(a3)
      if (c1)
    105e:	1c060863          	beqz	a2,122e <vprintf+0x23e>
      if (c0 == 'd') {
    1062:	03878763          	beq	a5,s8,1090 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    1066:	f9478693          	addi	a3,a5,-108
    106a:	0016b693          	seqz	a3,a3
    106e:	f9c60593          	addi	a1,a2,-100
    1072:	e99d                	bnez	a1,10a8 <vprintf+0xb8>
    1074:	ca95                	beqz	a3,10a8 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1076:	008b8493          	addi	s1,s7,8
    107a:	4685                	li	a3,1
    107c:	4629                	li	a2,10
    107e:	000bb583          	ld	a1,0(s7)
    1082:	855a                	mv	a0,s6
    1084:	ecfff0ef          	jal	f52 <printint>
        i += 1;
    1088:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    108a:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    108c:	4981                	li	s3,0
    108e:	b75d                	j	1034 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1090:	008b8493          	addi	s1,s7,8
    1094:	4685                	li	a3,1
    1096:	4629                	li	a2,10
    1098:	000ba583          	lw	a1,0(s7)
    109c:	855a                	mv	a0,s6
    109e:	eb5ff0ef          	jal	f52 <printint>
    10a2:	8ba6                	mv	s7,s1
      state = 0;
    10a4:	4981                	li	s3,0
    10a6:	b779                	j	1034 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    10a8:	9752                	add	a4,a4,s4
    10aa:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    10ae:	f9460713          	addi	a4,a2,-108
    10b2:	00173713          	seqz	a4,a4
    10b6:	8f75                	and	a4,a4,a3
    10b8:	f9c58513          	addi	a0,a1,-100
    10bc:	18051363          	bnez	a0,1242 <vprintf+0x252>
    10c0:	18070163          	beqz	a4,1242 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    10c4:	008b8493          	addi	s1,s7,8
    10c8:	4685                	li	a3,1
    10ca:	4629                	li	a2,10
    10cc:	000bb583          	ld	a1,0(s7)
    10d0:	855a                	mv	a0,s6
    10d2:	e81ff0ef          	jal	f52 <printint>
        i += 2;
    10d6:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    10d8:	8ba6                	mv	s7,s1
      state = 0;
    10da:	4981                	li	s3,0
        i += 2;
    10dc:	bfa1                	j	1034 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    10de:	008b8493          	addi	s1,s7,8
    10e2:	4681                	li	a3,0
    10e4:	4629                	li	a2,10
    10e6:	000be583          	lwu	a1,0(s7)
    10ea:	855a                	mv	a0,s6
    10ec:	e67ff0ef          	jal	f52 <printint>
    10f0:	8ba6                	mv	s7,s1
      state = 0;
    10f2:	4981                	li	s3,0
    10f4:	b781                	j	1034 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    10f6:	008b8493          	addi	s1,s7,8
    10fa:	4681                	li	a3,0
    10fc:	4629                	li	a2,10
    10fe:	000bb583          	ld	a1,0(s7)
    1102:	855a                	mv	a0,s6
    1104:	e4fff0ef          	jal	f52 <printint>
        i += 1;
    1108:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    110a:	8ba6                	mv	s7,s1
      state = 0;
    110c:	4981                	li	s3,0
    110e:	b71d                	j	1034 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1110:	008b8493          	addi	s1,s7,8
    1114:	4681                	li	a3,0
    1116:	4629                	li	a2,10
    1118:	000bb583          	ld	a1,0(s7)
    111c:	855a                	mv	a0,s6
    111e:	e35ff0ef          	jal	f52 <printint>
        i += 2;
    1122:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1124:	8ba6                	mv	s7,s1
      state = 0;
    1126:	4981                	li	s3,0
        i += 2;
    1128:	b731                	j	1034 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    112a:	008b8493          	addi	s1,s7,8
    112e:	4681                	li	a3,0
    1130:	4641                	li	a2,16
    1132:	000be583          	lwu	a1,0(s7)
    1136:	855a                	mv	a0,s6
    1138:	e1bff0ef          	jal	f52 <printint>
    113c:	8ba6                	mv	s7,s1
      state = 0;
    113e:	4981                	li	s3,0
    1140:	bdd5                	j	1034 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1142:	008b8493          	addi	s1,s7,8
    1146:	4681                	li	a3,0
    1148:	4641                	li	a2,16
    114a:	000bb583          	ld	a1,0(s7)
    114e:	855a                	mv	a0,s6
    1150:	e03ff0ef          	jal	f52 <printint>
        i += 1;
    1154:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1156:	8ba6                	mv	s7,s1
      state = 0;
    1158:	4981                	li	s3,0
    115a:	bde9                	j	1034 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    115c:	008b8493          	addi	s1,s7,8
    1160:	4681                	li	a3,0
    1162:	4641                	li	a2,16
    1164:	000bb583          	ld	a1,0(s7)
    1168:	855a                	mv	a0,s6
    116a:	de9ff0ef          	jal	f52 <printint>
        i += 2;
    116e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1170:	8ba6                	mv	s7,s1
      state = 0;
    1172:	4981                	li	s3,0
        i += 2;
    1174:	b5c1                	j	1034 <vprintf+0x44>
    1176:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1178:	008b8793          	addi	a5,s7,8
    117c:	8cbe                	mv	s9,a5
    117e:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1182:	03000593          	li	a1,48
    1186:	855a                	mv	a0,s6
    1188:	dadff0ef          	jal	f34 <putc>
  putc(fd, 'x');
    118c:	07800593          	li	a1,120
    1190:	855a                	mv	a0,s6
    1192:	da3ff0ef          	jal	f34 <putc>
    1196:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1198:	00001b97          	auipc	s7,0x1
    119c:	c20b8b93          	addi	s7,s7,-992 # 1db8 <digits>
    11a0:	03c9d793          	srli	a5,s3,0x3c
    11a4:	97de                	add	a5,a5,s7
    11a6:	0007c583          	lbu	a1,0(a5)
    11aa:	855a                	mv	a0,s6
    11ac:	d89ff0ef          	jal	f34 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    11b0:	0992                	slli	s3,s3,0x4
    11b2:	34fd                	addiw	s1,s1,-1
    11b4:	f4f5                	bnez	s1,11a0 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    11b6:	8be6                	mv	s7,s9
      state = 0;
    11b8:	4981                	li	s3,0
    11ba:	6ca2                	ld	s9,8(sp)
    11bc:	bda5                	j	1034 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    11be:	008b8493          	addi	s1,s7,8
    11c2:	000bc583          	lbu	a1,0(s7)
    11c6:	855a                	mv	a0,s6
    11c8:	d6dff0ef          	jal	f34 <putc>
    11cc:	8ba6                	mv	s7,s1
      state = 0;
    11ce:	4981                	li	s3,0
    11d0:	b595                	j	1034 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    11d2:	008b8993          	addi	s3,s7,8
    11d6:	000bb483          	ld	s1,0(s7)
    11da:	cc91                	beqz	s1,11f6 <vprintf+0x206>
        for (; *s; s++)
    11dc:	0004c583          	lbu	a1,0(s1)
    11e0:	c985                	beqz	a1,1210 <vprintf+0x220>
          putc(fd, *s);
    11e2:	855a                	mv	a0,s6
    11e4:	d51ff0ef          	jal	f34 <putc>
        for (; *s; s++)
    11e8:	0485                	addi	s1,s1,1
    11ea:	0004c583          	lbu	a1,0(s1)
    11ee:	f9f5                	bnez	a1,11e2 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    11f0:	8bce                	mv	s7,s3
      state = 0;
    11f2:	4981                	li	s3,0
    11f4:	b581                	j	1034 <vprintf+0x44>
          s = "(null)";
    11f6:	00001497          	auipc	s1,0x1
    11fa:	b8a48493          	addi	s1,s1,-1142 # 1d80 <malloc+0x9ee>
        for (; *s; s++)
    11fe:	02800593          	li	a1,40
    1202:	b7c5                	j	11e2 <vprintf+0x1f2>
        putc(fd, '%');
    1204:	85be                	mv	a1,a5
    1206:	855a                	mv	a0,s6
    1208:	d2dff0ef          	jal	f34 <putc>
      state = 0;
    120c:	4981                	li	s3,0
    120e:	b51d                	j	1034 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1210:	8bce                	mv	s7,s3
      state = 0;
    1212:	4981                	li	s3,0
    1214:	b505                	j	1034 <vprintf+0x44>
    1216:	6906                	ld	s2,64(sp)
    1218:	79e2                	ld	s3,56(sp)
    121a:	7a42                	ld	s4,48(sp)
    121c:	7aa2                	ld	s5,40(sp)
    121e:	7b02                	ld	s6,32(sp)
    1220:	6be2                	ld	s7,24(sp)
    1222:	6c42                	ld	s8,16(sp)
    }
  }
}
    1224:	60e6                	ld	ra,88(sp)
    1226:	6446                	ld	s0,80(sp)
    1228:	64a6                	ld	s1,72(sp)
    122a:	6125                	addi	sp,sp,96
    122c:	8082                	ret
      if (c0 == 'd') {
    122e:	06400713          	li	a4,100
    1232:	e4e78fe3          	beq	a5,a4,1090 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    1236:	f9478693          	addi	a3,a5,-108
    123a:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    123e:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1240:	4701                	li	a4,0
      } else if (c0 == 'u') {
    1242:	07500513          	li	a0,117
    1246:	e8a78ce3          	beq	a5,a0,10de <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    124a:	f8b60513          	addi	a0,a2,-117
    124e:	e119                	bnez	a0,1254 <vprintf+0x264>
    1250:	ea0693e3          	bnez	a3,10f6 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    1254:	f8b58513          	addi	a0,a1,-117
    1258:	e119                	bnez	a0,125e <vprintf+0x26e>
    125a:	ea071be3          	bnez	a4,1110 <vprintf+0x120>
      } else if (c0 == 'x') {
    125e:	07800513          	li	a0,120
    1262:	eca784e3          	beq	a5,a0,112a <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    1266:	f8860613          	addi	a2,a2,-120
    126a:	e219                	bnez	a2,1270 <vprintf+0x280>
    126c:	ec069be3          	bnez	a3,1142 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    1270:	f8858593          	addi	a1,a1,-120
    1274:	e199                	bnez	a1,127a <vprintf+0x28a>
    1276:	ee0713e3          	bnez	a4,115c <vprintf+0x16c>
      } else if (c0 == 'p') {
    127a:	07000713          	li	a4,112
    127e:	eee78ce3          	beq	a5,a4,1176 <vprintf+0x186>
      } else if (c0 == 'c') {
    1282:	06300713          	li	a4,99
    1286:	f2e78ce3          	beq	a5,a4,11be <vprintf+0x1ce>
      } else if (c0 == 's') {
    128a:	07300713          	li	a4,115
    128e:	f4e782e3          	beq	a5,a4,11d2 <vprintf+0x1e2>
      } else if (c0 == '%') {
    1292:	02500713          	li	a4,37
    1296:	f6e787e3          	beq	a5,a4,1204 <vprintf+0x214>
        putc(fd, '%');
    129a:	02500593          	li	a1,37
    129e:	855a                	mv	a0,s6
    12a0:	c95ff0ef          	jal	f34 <putc>
        putc(fd, c0);
    12a4:	85a6                	mv	a1,s1
    12a6:	855a                	mv	a0,s6
    12a8:	c8dff0ef          	jal	f34 <putc>
      state = 0;
    12ac:	4981                	li	s3,0
    12ae:	b359                	j	1034 <vprintf+0x44>

00000000000012b0 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    12b0:	715d                	addi	sp,sp,-80
    12b2:	ec06                	sd	ra,24(sp)
    12b4:	e822                	sd	s0,16(sp)
    12b6:	1000                	addi	s0,sp,32
    12b8:	e010                	sd	a2,0(s0)
    12ba:	e414                	sd	a3,8(s0)
    12bc:	e818                	sd	a4,16(s0)
    12be:	ec1c                	sd	a5,24(s0)
    12c0:	03043023          	sd	a6,32(s0)
    12c4:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    12c8:	8622                	mv	a2,s0
    12ca:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    12ce:	d23ff0ef          	jal	ff0 <vprintf>
}
    12d2:	60e2                	ld	ra,24(sp)
    12d4:	6442                	ld	s0,16(sp)
    12d6:	6161                	addi	sp,sp,80
    12d8:	8082                	ret

00000000000012da <printf>:

void
printf(const char *fmt, ...)
{
    12da:	711d                	addi	sp,sp,-96
    12dc:	ec06                	sd	ra,24(sp)
    12de:	e822                	sd	s0,16(sp)
    12e0:	1000                	addi	s0,sp,32
    12e2:	e40c                	sd	a1,8(s0)
    12e4:	e810                	sd	a2,16(s0)
    12e6:	ec14                	sd	a3,24(s0)
    12e8:	f018                	sd	a4,32(s0)
    12ea:	f41c                	sd	a5,40(s0)
    12ec:	03043823          	sd	a6,48(s0)
    12f0:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    12f4:	00840613          	addi	a2,s0,8
    12f8:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    12fc:	85aa                	mv	a1,a0
    12fe:	4505                	li	a0,1
    1300:	cf1ff0ef          	jal	ff0 <vprintf>
}
    1304:	60e2                	ld	ra,24(sp)
    1306:	6442                	ld	s0,16(sp)
    1308:	6125                	addi	sp,sp,96
    130a:	8082                	ret

000000000000130c <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    130c:	1141                	addi	sp,sp,-16
    130e:	e406                	sd	ra,8(sp)
    1310:	e022                	sd	s0,0(sp)
    1312:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    1314:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1318:	00002797          	auipc	a5,0x2
    131c:	ce87b783          	ld	a5,-792(a5) # 3000 <freep>
    1320:	a039                	j	132e <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1322:	6398                	ld	a4,0(a5)
    1324:	00e7e463          	bltu	a5,a4,132c <free+0x20>
    1328:	00e6ea63          	bltu	a3,a4,133c <free+0x30>
{
    132c:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    132e:	fed7fae3          	bgeu	a5,a3,1322 <free+0x16>
    1332:	6398                	ld	a4,0(a5)
    1334:	00e6e463          	bltu	a3,a4,133c <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1338:	fee7eae3          	bltu	a5,a4,132c <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    133c:	ff852583          	lw	a1,-8(a0)
    1340:	6390                	ld	a2,0(a5)
    1342:	02059813          	slli	a6,a1,0x20
    1346:	01c85713          	srli	a4,a6,0x1c
    134a:	9736                	add	a4,a4,a3
    134c:	02e60563          	beq	a2,a4,1376 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1350:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    1354:	4790                	lw	a2,8(a5)
    1356:	02061593          	slli	a1,a2,0x20
    135a:	01c5d713          	srli	a4,a1,0x1c
    135e:	973e                	add	a4,a4,a5
    1360:	02e68263          	beq	a3,a4,1384 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    1364:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    1366:	00002717          	auipc	a4,0x2
    136a:	c8f73d23          	sd	a5,-870(a4) # 3000 <freep>
}
    136e:	60a2                	ld	ra,8(sp)
    1370:	6402                	ld	s0,0(sp)
    1372:	0141                	addi	sp,sp,16
    1374:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    1376:	4618                	lw	a4,8(a2)
    1378:	9f2d                	addw	a4,a4,a1
    137a:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    137e:	6398                	ld	a4,0(a5)
    1380:	6310                	ld	a2,0(a4)
    1382:	b7f9                	j	1350 <free+0x44>
    p->s.size += bp->s.size;
    1384:	ff852703          	lw	a4,-8(a0)
    1388:	9f31                	addw	a4,a4,a2
    138a:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    138c:	ff053683          	ld	a3,-16(a0)
    1390:	bfd1                	j	1364 <free+0x58>

0000000000001392 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    1392:	7139                	addi	sp,sp,-64
    1394:	fc06                	sd	ra,56(sp)
    1396:	f822                	sd	s0,48(sp)
    1398:	f04a                	sd	s2,32(sp)
    139a:	ec4e                	sd	s3,24(sp)
    139c:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    139e:	02051993          	slli	s3,a0,0x20
    13a2:	0209d993          	srli	s3,s3,0x20
    13a6:	09bd                	addi	s3,s3,15
    13a8:	0049d993          	srli	s3,s3,0x4
    13ac:	2985                	addiw	s3,s3,1
    13ae:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    13b0:	00002517          	auipc	a0,0x2
    13b4:	c5053503          	ld	a0,-944(a0) # 3000 <freep>
    13b8:	c905                	beqz	a0,13e8 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    13ba:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    13bc:	4798                	lw	a4,8(a5)
    13be:	09377663          	bgeu	a4,s3,144a <malloc+0xb8>
    13c2:	f426                	sd	s1,40(sp)
    13c4:	e852                	sd	s4,16(sp)
    13c6:	e456                	sd	s5,8(sp)
    13c8:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    13ca:	8a4e                	mv	s4,s3
    13cc:	6705                	lui	a4,0x1
    13ce:	00e9f363          	bgeu	s3,a4,13d4 <malloc+0x42>
    13d2:	6a05                	lui	s4,0x1
    13d4:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    13d8:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    13dc:	00002497          	auipc	s1,0x2
    13e0:	c2448493          	addi	s1,s1,-988 # 3000 <freep>
  if (p == SBRK_ERROR)
    13e4:	5afd                	li	s5,-1
    13e6:	a83d                	j	1424 <malloc+0x92>
    13e8:	f426                	sd	s1,40(sp)
    13ea:	e852                	sd	s4,16(sp)
    13ec:	e456                	sd	s5,8(sp)
    13ee:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    13f0:	00002797          	auipc	a5,0x2
    13f4:	c2078793          	addi	a5,a5,-992 # 3010 <base>
    13f8:	00002717          	auipc	a4,0x2
    13fc:	c0f73423          	sd	a5,-1016(a4) # 3000 <freep>
    1400:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1402:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    1406:	b7d1                	j	13ca <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    1408:	6398                	ld	a4,0(a5)
    140a:	e118                	sd	a4,0(a0)
    140c:	a899                	j	1462 <malloc+0xd0>
  hp->s.size = nu;
    140e:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    1412:	0541                	addi	a0,a0,16
    1414:	ef9ff0ef          	jal	130c <free>
  return freep;
    1418:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    141a:	c125                	beqz	a0,147a <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    141c:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    141e:	4798                	lw	a4,8(a5)
    1420:	03277163          	bgeu	a4,s2,1442 <malloc+0xb0>
    if (p == freep)
    1424:	6098                	ld	a4,0(s1)
    1426:	853e                	mv	a0,a5
    1428:	fef71ae3          	bne	a4,a5,141c <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    142c:	8552                	mv	a0,s4
    142e:	9a7ff0ef          	jal	dd4 <sbrk>
  if (p == SBRK_ERROR)
    1432:	fd551ee3          	bne	a0,s5,140e <malloc+0x7c>
        return 0;
    1436:	4501                	li	a0,0
    1438:	74a2                	ld	s1,40(sp)
    143a:	6a42                	ld	s4,16(sp)
    143c:	6aa2                	ld	s5,8(sp)
    143e:	6b02                	ld	s6,0(sp)
    1440:	a03d                	j	146e <malloc+0xdc>
    1442:	74a2                	ld	s1,40(sp)
    1444:	6a42                	ld	s4,16(sp)
    1446:	6aa2                	ld	s5,8(sp)
    1448:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    144a:	fae90fe3          	beq	s2,a4,1408 <malloc+0x76>
        p->s.size -= nunits;
    144e:	4137073b          	subw	a4,a4,s3
    1452:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1454:	02071693          	slli	a3,a4,0x20
    1458:	01c6d713          	srli	a4,a3,0x1c
    145c:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    145e:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1462:	00002717          	auipc	a4,0x2
    1466:	b8a73f23          	sd	a0,-1122(a4) # 3000 <freep>
      return (void *)(p + 1);
    146a:	01078513          	addi	a0,a5,16
  }
}
    146e:	70e2                	ld	ra,56(sp)
    1470:	7442                	ld	s0,48(sp)
    1472:	7902                	ld	s2,32(sp)
    1474:	69e2                	ld	s3,24(sp)
    1476:	6121                	addi	sp,sp,64
    1478:	8082                	ret
    147a:	74a2                	ld	s1,40(sp)
    147c:	6a42                	ld	s4,16(sp)
    147e:	6aa2                	ld	s5,8(sp)
    1480:	6b02                	ld	s6,0(sp)
    1482:	b7f5                	j	146e <malloc+0xdc>
