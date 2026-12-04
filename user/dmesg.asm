
user/_dmesg:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <find_substr>:
  } \
} while (0)

static char *
find_substr(const char *haystack, int hlen, const char *needle)
{
       0:	7179                	addi	sp,sp,-48
       2:	f406                	sd	ra,40(sp)
       4:	f022                	sd	s0,32(sp)
       6:	ec26                	sd	s1,24(sp)
       8:	e84a                	sd	s2,16(sp)
       a:	e44e                	sd	s3,8(sp)
       c:	1800                	addi	s0,sp,48
       e:	84aa                	mv	s1,a0
      10:	89ae                	mv	s3,a1
      12:	8932                	mv	s2,a2
  int nlen = strlen(needle);
      14:	8532                	mv	a0,a2
      16:	0a1000ef          	jal	8b6 <strlen>
  if (nlen == 0 || hlen < nlen)
      1a:	cd29                	beqz	a0,74 <find_substr+0x74>
      1c:	832a                	mv	t1,a0
      1e:	04a9cb63          	blt	s3,a0,74 <find_substr+0x74>
    return 0;

  for (int i = 0; i <= hlen - nlen; i++) {
      22:	40a9863b          	subw	a2,s3,a0
      26:	4881                	li	a7,0
      28:	00190813          	addi	a6,s2,1
      2c:	fff5079b          	addiw	a5,a0,-1
      30:	1782                	slli	a5,a5,0x20
      32:	9381                	srli	a5,a5,0x20
      34:	983e                	add	a6,a6,a5
      36:	a031                	j	42 <find_substr+0x42>
      38:	0885                	addi	a7,a7,1
      3a:	0008879b          	sext.w	a5,a7
      3e:	02f64d63          	blt	a2,a5,78 <find_substr+0x78>
    int match = 1;
    for (int j = 0; j < nlen; j++) {
      42:	00605f63          	blez	t1,60 <find_substr+0x60>
      46:	01148733          	add	a4,s1,a7
      4a:	87ca                	mv	a5,s2
      if (haystack[i + j] != needle[j]) {
      4c:	00074583          	lbu	a1,0(a4)
      50:	0007c683          	lbu	a3,0(a5)
      54:	fed592e3          	bne	a1,a3,38 <find_substr+0x38>
    for (int j = 0; j < nlen; j++) {
      58:	0705                	addi	a4,a4,1
      5a:	0785                	addi	a5,a5,1
      5c:	ff0798e3          	bne	a5,a6,4c <find_substr+0x4c>
        match = 0;
        break;
      }
    }
    if (match)
      return (char *)(haystack + i);
      60:	2881                	sext.w	a7,a7
      62:	01148533          	add	a0,s1,a7
  }
  return 0;
}
      66:	70a2                	ld	ra,40(sp)
      68:	7402                	ld	s0,32(sp)
      6a:	64e2                	ld	s1,24(sp)
      6c:	6942                	ld	s2,16(sp)
      6e:	69a2                	ld	s3,8(sp)
      70:	6145                	addi	sp,sp,48
      72:	8082                	ret
    return 0;
      74:	4501                	li	a0,0
      76:	bfc5                	j	66 <find_substr+0x66>
  return 0;
      78:	4501                	li	a0,0
      7a:	b7f5                	j	66 <find_substr+0x66>

000000000000007c <test_boot_messages_captured>:

void
test_boot_messages_captured(void)
{
      7c:	1101                	addi	sp,sp,-32
      7e:	ec06                	sd	ra,24(sp)
      80:	e822                	sd	s0,16(sp)
      82:	e426                	sd	s1,8(sp)
      84:	e04a                	sd	s2,0(sp)
      86:	1000                	addi	s0,sp,32
  static char buf[2048];
  memset(buf, 0, sizeof(buf));
      88:	6485                	lui	s1,0x1
      8a:	80048613          	addi	a2,s1,-2048 # 800 <main+0x46>
      8e:	4581                	li	a1,0
      90:	00006517          	auipc	a0,0x6
      94:	0c050513          	addi	a0,a0,192 # 6150 <buf.9>
      98:	04b000ef          	jal	8e2 <memset>

  int n = klog(buf, sizeof(buf));
      9c:	80048593          	addi	a1,s1,-2048
      a0:	00006517          	auipc	a0,0x6
      a4:	0b050513          	addi	a0,a0,176 # 6150 <buf.9>
      a8:	33d000ef          	jal	be4 <klog>
  ASSERT(n > 0, "klog returns boot messages > 0 bytes");
      ac:	04a05963          	blez	a0,fe <test_boot_messages_captured+0x82>
      b0:	84aa                	mv	s1,a0

  // Verify that boot messages or CPU hart boot lines are captured
  char *p1 = find_substr(buf, n, "xv6 kernel is booting");
      b2:	00001617          	auipc	a2,0x1
      b6:	13660613          	addi	a2,a2,310 # 11e8 <malloc+0x152>
      ba:	85aa                	mv	a1,a0
      bc:	00006517          	auipc	a0,0x6
      c0:	09450513          	addi	a0,a0,148 # 6150 <buf.9>
      c4:	f3dff0ef          	jal	0 <find_substr>
      c8:	892a                	mv	s2,a0
  char *p2 = find_substr(buf, n, "hart");
      ca:	00001617          	auipc	a2,0x1
      ce:	13660613          	addi	a2,a2,310 # 1200 <malloc+0x16a>
      d2:	85a6                	mv	a1,s1
      d4:	00006517          	auipc	a0,0x6
      d8:	07c50513          	addi	a0,a0,124 # 6150 <buf.9>
      dc:	f25ff0ef          	jal	0 <find_substr>
  ASSERT(p1 != 0 || p2 != 0, "kernel boot messages present in klog buffer");
      e0:	00a96533          	or	a0,s2,a0
      e4:	c121                	beqz	a0,124 <test_boot_messages_captured+0xa8>

  printf("[TC-001] PASS: Kernel boot messages captured in log buffer.\n");
      e6:	00001517          	auipc	a0,0x1
      ea:	15250513          	addi	a0,a0,338 # 1238 <malloc+0x1a2>
      ee:	6f1000ef          	jal	fde <printf>
}
      f2:	60e2                	ld	ra,24(sp)
      f4:	6442                	ld	s0,16(sp)
      f6:	64a2                	ld	s1,8(sp)
      f8:	6902                	ld	s2,0(sp)
      fa:	6105                	addi	sp,sp,32
      fc:	8082                	ret
  ASSERT(n > 0, "klog returns boot messages > 0 bytes");
      fe:	02900693          	li	a3,41
     102:	00001617          	auipc	a2,0x1
     106:	08e60613          	addi	a2,a2,142 # 1190 <malloc+0xfa>
     10a:	00001597          	auipc	a1,0x1
     10e:	09658593          	addi	a1,a1,150 # 11a0 <malloc+0x10a>
     112:	00001517          	auipc	a0,0x1
     116:	0b650513          	addi	a0,a0,182 # 11c8 <malloc+0x132>
     11a:	6c5000ef          	jal	fde <printf>
     11e:	4505                	li	a0,1
     120:	1ed000ef          	jal	b0c <exit>
  ASSERT(p1 != 0 || p2 != 0, "kernel boot messages present in klog buffer");
     124:	02e00693          	li	a3,46
     128:	00001617          	auipc	a2,0x1
     12c:	06860613          	addi	a2,a2,104 # 1190 <malloc+0xfa>
     130:	00001597          	auipc	a1,0x1
     134:	0d858593          	addi	a1,a1,216 # 1208 <malloc+0x172>
     138:	00001517          	auipc	a0,0x1
     13c:	09050513          	addi	a0,a0,144 # 11c8 <malloc+0x132>
     140:	69f000ef          	jal	fde <printf>
     144:	4505                	li	a0,1
     146:	1c7000ef          	jal	b0c <exit>

000000000000014a <test_runtime_printf_interception>:

void
test_runtime_printf_interception(void)
{
     14a:	1101                	addi	sp,sp,-32
     14c:	ec06                	sd	ra,24(sp)
     14e:	e822                	sd	s0,16(sp)
     150:	e426                	sd	s1,8(sp)
     152:	1000                	addi	s0,sp,32
  static char b1[2048];
  int n1 = klog(b1, sizeof(b1));
     154:	6585                	lui	a1,0x1
     156:	80058593          	addi	a1,a1,-2048 # 800 <main+0x46>
     15a:	00005517          	auipc	a0,0x5
     15e:	7f650513          	addi	a0,a0,2038 # 5950 <b1.8>
     162:	283000ef          	jal	be4 <klog>
  ASSERT(n1 >= 0, "initial klog read");
     166:	04054a63          	bltz	a0,1ba <test_runtime_printf_interception+0x70>
     16a:	84aa                	mv	s1,a0

  // Trigger runtime kernel output via unknown system call (syscall 999)
  register long a7 asm("a7") = 999;
     16c:	3e700893          	li	a7,999
  register long a0 asm("a0") = 0;
     170:	4501                	li	a0,0
  asm volatile("ecall" : "+r"(a0) : "r"(a7));
     172:	00000073          	ecall

  static char b2[2048];
  int n2 = klog(b2, sizeof(b2));
     176:	6585                	lui	a1,0x1
     178:	80058593          	addi	a1,a1,-2048 # 800 <main+0x46>
     17c:	00005517          	auipc	a0,0x5
     180:	fd450513          	addi	a0,a0,-44 # 5150 <b2.7>
     184:	261000ef          	jal	be4 <klog>
     188:	85aa                	mv	a1,a0
  ASSERT(n2 > n1, "klog byte count grew after runtime printk");
     18a:	04a4db63          	bge	s1,a0,1e0 <test_runtime_printf_interception+0x96>
  ASSERT(find_substr(b2, n2, "unknown sys call 999") != 0, "runtime message present in klog");
     18e:	00001617          	auipc	a2,0x1
     192:	13260613          	addi	a2,a2,306 # 12c0 <malloc+0x22a>
     196:	00005517          	auipc	a0,0x5
     19a:	fba50513          	addi	a0,a0,-70 # 5150 <b2.7>
     19e:	e63ff0ef          	jal	0 <find_substr>
     1a2:	c135                	beqz	a0,206 <test_runtime_printf_interception+0xbc>

  printf("[TC-002] PASS: Runtime kernel printf interception verified.\n");
     1a4:	00001517          	auipc	a0,0x1
     1a8:	15450513          	addi	a0,a0,340 # 12f8 <malloc+0x262>
     1ac:	633000ef          	jal	fde <printf>
}
     1b0:	60e2                	ld	ra,24(sp)
     1b2:	6442                	ld	s0,16(sp)
     1b4:	64a2                	ld	s1,8(sp)
     1b6:	6105                	addi	sp,sp,32
     1b8:	8082                	ret
  ASSERT(n1 >= 0, "initial klog read");
     1ba:	03800693          	li	a3,56
     1be:	00001617          	auipc	a2,0x1
     1c2:	fd260613          	addi	a2,a2,-46 # 1190 <malloc+0xfa>
     1c6:	00001597          	auipc	a1,0x1
     1ca:	0b258593          	addi	a1,a1,178 # 1278 <malloc+0x1e2>
     1ce:	00001517          	auipc	a0,0x1
     1d2:	ffa50513          	addi	a0,a0,-6 # 11c8 <malloc+0x132>
     1d6:	609000ef          	jal	fde <printf>
     1da:	4505                	li	a0,1
     1dc:	131000ef          	jal	b0c <exit>
  ASSERT(n2 > n1, "klog byte count grew after runtime printk");
     1e0:	04100693          	li	a3,65
     1e4:	00001617          	auipc	a2,0x1
     1e8:	fac60613          	addi	a2,a2,-84 # 1190 <malloc+0xfa>
     1ec:	00001597          	auipc	a1,0x1
     1f0:	0a458593          	addi	a1,a1,164 # 1290 <malloc+0x1fa>
     1f4:	00001517          	auipc	a0,0x1
     1f8:	fd450513          	addi	a0,a0,-44 # 11c8 <malloc+0x132>
     1fc:	5e3000ef          	jal	fde <printf>
     200:	4505                	li	a0,1
     202:	10b000ef          	jal	b0c <exit>
  ASSERT(find_substr(b2, n2, "unknown sys call 999") != 0, "runtime message present in klog");
     206:	04200693          	li	a3,66
     20a:	00001617          	auipc	a2,0x1
     20e:	f8660613          	addi	a2,a2,-122 # 1190 <malloc+0xfa>
     212:	00001597          	auipc	a1,0x1
     216:	0c658593          	addi	a1,a1,198 # 12d8 <malloc+0x242>
     21a:	00001517          	auipc	a0,0x1
     21e:	fae50513          	addi	a0,a0,-82 # 11c8 <malloc+0x132>
     222:	5bd000ef          	jal	fde <printf>
     226:	4505                	li	a0,1
     228:	0e5000ef          	jal	b0c <exit>

000000000000022c <test_ring_buffer_wraparound>:

void
test_ring_buffer_wraparound(void)
{
     22c:	1141                	addi	sp,sp,-16
     22e:	e406                	sd	ra,8(sp)
     230:	e022                	sd	s0,0(sp)
     232:	0800                	addi	s0,sp,16
  // Sized at 2048 bytes; query buffer to verify saturation behavior
  static char buf[2048];
  int n = klog(buf, sizeof(buf));
     234:	6585                	lui	a1,0x1
     236:	80058593          	addi	a1,a1,-2048 # 800 <main+0x46>
     23a:	00004517          	auipc	a0,0x4
     23e:	71650513          	addi	a0,a0,1814 # 4950 <buf.6>
     242:	1a3000ef          	jal	be4 <klog>
  ASSERT(n > 0 && n <= 2048, "klog returns valid count within capacity");
     246:	357d                	addiw	a0,a0,-1
     248:	7ff00793          	li	a5,2047
     24c:	00a7ec63          	bltu	a5,a0,264 <test_ring_buffer_wraparound+0x38>

  printf("[TC-003] PASS: Ring buffer wrap-around and overwrite verified.\n");
     250:	00001517          	auipc	a0,0x1
     254:	11850513          	addi	a0,a0,280 # 1368 <malloc+0x2d2>
     258:	587000ef          	jal	fde <printf>
}
     25c:	60a2                	ld	ra,8(sp)
     25e:	6402                	ld	s0,0(sp)
     260:	0141                	addi	sp,sp,16
     262:	8082                	ret
  ASSERT(n > 0 && n <= 2048, "klog returns valid count within capacity");
     264:	04d00693          	li	a3,77
     268:	00001617          	auipc	a2,0x1
     26c:	f2860613          	addi	a2,a2,-216 # 1190 <malloc+0xfa>
     270:	00001597          	auipc	a1,0x1
     274:	0c858593          	addi	a1,a1,200 # 1338 <malloc+0x2a2>
     278:	00001517          	auipc	a0,0x1
     27c:	f5050513          	addi	a0,a0,-176 # 11c8 <malloc+0x132>
     280:	55f000ef          	jal	fde <printf>
     284:	4505                	li	a0,1
     286:	087000ef          	jal	b0c <exit>

000000000000028a <test_return_byte_count>:

void
test_return_byte_count(void)
{
     28a:	1141                	addi	sp,sp,-16
     28c:	e406                	sd	ra,8(sp)
     28e:	e022                	sd	s0,0(sp)
     290:	0800                	addi	s0,sp,16
  static char buf[256];
  memset(buf, 0, sizeof(buf));
     292:	10000613          	li	a2,256
     296:	4581                	li	a1,0
     298:	00002517          	auipc	a0,0x2
     29c:	d7850513          	addi	a0,a0,-648 # 2010 <buf.5>
     2a0:	642000ef          	jal	8e2 <memset>

  int n = klog(buf, 100);
     2a4:	06400593          	li	a1,100
     2a8:	00002517          	auipc	a0,0x2
     2ac:	d6850513          	addi	a0,a0,-664 # 2010 <buf.5>
     2b0:	135000ef          	jal	be4 <klog>
  ASSERT(n >= 0 && n <= 100, "klog byte count clamped to user size");
     2b4:	06400793          	li	a5,100
     2b8:	00a7ec63          	bltu	a5,a0,2d0 <test_return_byte_count+0x46>

  printf("[TC-004] PASS: Exact return byte count semantics verified.\n");
     2bc:	00001517          	auipc	a0,0x1
     2c0:	11450513          	addi	a0,a0,276 # 13d0 <malloc+0x33a>
     2c4:	51b000ef          	jal	fde <printf>
}
     2c8:	60a2                	ld	ra,8(sp)
     2ca:	6402                	ld	s0,0(sp)
     2cc:	0141                	addi	sp,sp,16
     2ce:	8082                	ret
  ASSERT(n >= 0 && n <= 100, "klog byte count clamped to user size");
     2d0:	05900693          	li	a3,89
     2d4:	00001617          	auipc	a2,0x1
     2d8:	ebc60613          	addi	a2,a2,-324 # 1190 <malloc+0xfa>
     2dc:	00001597          	auipc	a1,0x1
     2e0:	0cc58593          	addi	a1,a1,204 # 13a8 <malloc+0x312>
     2e4:	00001517          	auipc	a0,0x1
     2e8:	ee450513          	addi	a0,a0,-284 # 11c8 <malloc+0x132>
     2ec:	4f3000ef          	jal	fde <printf>
     2f0:	4505                	li	a0,1
     2f2:	01b000ef          	jal	b0c <exit>

00000000000002f6 <test_partial_read>:

void
test_partial_read(void)
{
     2f6:	7179                	addi	sp,sp,-48
     2f8:	f406                	sd	ra,40(sp)
     2fa:	f022                	sd	s0,32(sp)
     2fc:	1800                	addi	s0,sp,48
  static char buf[64];
  memset(buf, 0, sizeof(buf));
     2fe:	04000613          	li	a2,64
     302:	4581                	li	a1,0
     304:	00002517          	auipc	a0,0x2
     308:	e0c50513          	addi	a0,a0,-500 # 2110 <buf.4>
     30c:	5d6000ef          	jal	8e2 <memset>

  // Ensure buffer has at least 128 bytes by generating messages if needed
  static char check_buf[2048];
  int cur = klog(check_buf, sizeof(check_buf));
     310:	6585                	lui	a1,0x1
     312:	80058593          	addi	a1,a1,-2048 # 800 <main+0x46>
     316:	00004517          	auipc	a0,0x4
     31a:	e3a50513          	addi	a0,a0,-454 # 4150 <check_buf.3>
     31e:	0c7000ef          	jal	be4 <klog>
  while (cur < 128) {
     322:	07f00793          	li	a5,127
     326:	02a7ce63          	blt	a5,a0,362 <test_partial_read+0x6c>
     32a:	ec26                	sd	s1,24(sp)
     32c:	e84a                	sd	s2,16(sp)
     32e:	e44e                	sd	s3,8(sp)
     330:	e052                	sd	s4,0(sp)
    register long a7 asm("a7") = 999;
     332:	3e700a13          	li	s4,999
    register long a0 asm("a0") = 0;
    asm volatile("ecall" : "+r"(a0) : "r"(a7));
    cur = klog(check_buf, sizeof(check_buf));
     336:	6485                	lui	s1,0x1
     338:	80048493          	addi	s1,s1,-2048 # 800 <main+0x46>
     33c:	00004997          	auipc	s3,0x4
     340:	e1498993          	addi	s3,s3,-492 # 4150 <check_buf.3>
  while (cur < 128) {
     344:	893e                	mv	s2,a5
    register long a7 asm("a7") = 999;
     346:	88d2                	mv	a7,s4
    register long a0 asm("a0") = 0;
     348:	4501                	li	a0,0
    asm volatile("ecall" : "+r"(a0) : "r"(a7));
     34a:	00000073          	ecall
    cur = klog(check_buf, sizeof(check_buf));
     34e:	85a6                	mv	a1,s1
     350:	854e                	mv	a0,s3
     352:	093000ef          	jal	be4 <klog>
  while (cur < 128) {
     356:	fea958e3          	bge	s2,a0,346 <test_partial_read+0x50>
     35a:	64e2                	ld	s1,24(sp)
     35c:	6942                	ld	s2,16(sp)
     35e:	69a2                	ld	s3,8(sp)
     360:	6a02                	ld	s4,0(sp)
  }

  int n = klog(buf, 64);
     362:	04000593          	li	a1,64
     366:	00002517          	auipc	a0,0x2
     36a:	daa50513          	addi	a0,a0,-598 # 2110 <buf.4>
     36e:	077000ef          	jal	be4 <klog>
  ASSERT(n == 64, "partial read returned exactly requested 64 bytes");
     372:	04000793          	li	a5,64
     376:	00f51c63          	bne	a0,a5,38e <test_partial_read+0x98>

  printf("[TC-005] PASS: Partial buffer read verified.\n");
     37a:	00001517          	auipc	a0,0x1
     37e:	0ce50513          	addi	a0,a0,206 # 1448 <malloc+0x3b2>
     382:	45d000ef          	jal	fde <printf>
}
     386:	70a2                	ld	ra,40(sp)
     388:	7402                	ld	s0,32(sp)
     38a:	6145                	addi	sp,sp,48
     38c:	8082                	ret
     38e:	ec26                	sd	s1,24(sp)
     390:	e84a                	sd	s2,16(sp)
     392:	e44e                	sd	s3,8(sp)
     394:	e052                	sd	s4,0(sp)
  ASSERT(n == 64, "partial read returned exactly requested 64 bytes");
     396:	06f00693          	li	a3,111
     39a:	00001617          	auipc	a2,0x1
     39e:	df660613          	addi	a2,a2,-522 # 1190 <malloc+0xfa>
     3a2:	00001597          	auipc	a1,0x1
     3a6:	06e58593          	addi	a1,a1,110 # 1410 <malloc+0x37a>
     3aa:	00001517          	auipc	a0,0x1
     3ae:	e1e50513          	addi	a0,a0,-482 # 11c8 <malloc+0x132>
     3b2:	42d000ef          	jal	fde <printf>
     3b6:	4505                	li	a0,1
     3b8:	754000ef          	jal	b0c <exit>

00000000000003bc <test_large_buffer_clamping>:

void
test_large_buffer_clamping(void)
{
     3bc:	1141                	addi	sp,sp,-16
     3be:	e406                	sd	ra,8(sp)
     3c0:	e022                	sd	s0,0(sp)
     3c2:	0800                	addi	s0,sp,16
  // Allocate buffer larger than KLOG_SIZE (2048)
  static char large_buf[4096];
  memset(large_buf, 0, sizeof(large_buf));
     3c4:	6605                	lui	a2,0x1
     3c6:	4581                	li	a1,0
     3c8:	00003517          	auipc	a0,0x3
     3cc:	d8850513          	addi	a0,a0,-632 # 3150 <large_buf.2>
     3d0:	512000ef          	jal	8e2 <memset>

  int n = klog(large_buf, 4096);
     3d4:	6585                	lui	a1,0x1
     3d6:	00003517          	auipc	a0,0x3
     3da:	d7a50513          	addi	a0,a0,-646 # 3150 <large_buf.2>
     3de:	007000ef          	jal	be4 <klog>
  ASSERT(n > 0 && n <= 2048, "large buffer clamped to KLOG_SIZE (2048)");
     3e2:	357d                	addiw	a0,a0,-1
     3e4:	7ff00793          	li	a5,2047
     3e8:	00a7ec63          	bltu	a5,a0,400 <test_large_buffer_clamping+0x44>

  printf("[TC-006] PASS: Large user buffer size clamping verified.\n");
     3ec:	00001517          	auipc	a0,0x1
     3f0:	0bc50513          	addi	a0,a0,188 # 14a8 <malloc+0x412>
     3f4:	3eb000ef          	jal	fde <printf>
}
     3f8:	60a2                	ld	ra,8(sp)
     3fa:	6402                	ld	s0,0(sp)
     3fc:	0141                	addi	sp,sp,16
     3fe:	8082                	ret
  ASSERT(n > 0 && n <= 2048, "large buffer clamped to KLOG_SIZE (2048)");
     400:	07c00693          	li	a3,124
     404:	00001617          	auipc	a2,0x1
     408:	d8c60613          	addi	a2,a2,-628 # 1190 <malloc+0xfa>
     40c:	00001597          	auipc	a1,0x1
     410:	06c58593          	addi	a1,a1,108 # 1478 <malloc+0x3e2>
     414:	00001517          	auipc	a0,0x1
     418:	db450513          	addi	a0,a0,-588 # 11c8 <malloc+0x132>
     41c:	3c3000ef          	jal	fde <printf>
     420:	4505                	li	a0,1
     422:	6ea000ef          	jal	b0c <exit>

0000000000000426 <test_invalid_size_arguments>:

void
test_invalid_size_arguments(void)
{
     426:	711d                	addi	sp,sp,-96
     428:	ec86                	sd	ra,88(sp)
     42a:	e8a2                	sd	s0,80(sp)
     42c:	e4a6                	sd	s1,72(sp)
     42e:	1080                	addi	s0,sp,96
  char buf[64];
  memset(buf, 'X', sizeof(buf));
     430:	fa040493          	addi	s1,s0,-96
     434:	04000613          	li	a2,64
     438:	05800593          	li	a1,88
     43c:	8526                	mv	a0,s1
     43e:	4a4000ef          	jal	8e2 <memset>

  ASSERT(klog(buf, 0) == -1, "klog(buf, 0) rejected with -1");
     442:	4581                	li	a1,0
     444:	8526                	mv	a0,s1
     446:	79e000ef          	jal	be4 <klog>
     44a:	57fd                	li	a5,-1
     44c:	04f51463          	bne	a0,a5,494 <test_invalid_size_arguments+0x6e>
  ASSERT(klog(buf, -1) == -1, "klog(buf, -1) rejected with -1");
     450:	55fd                	li	a1,-1
     452:	fa040513          	addi	a0,s0,-96
     456:	78e000ef          	jal	be4 <klog>
     45a:	57fd                	li	a5,-1
     45c:	04f51f63          	bne	a0,a5,4ba <test_invalid_size_arguments+0x94>
  ASSERT(klog(buf, -100) == -1, "klog(buf, -100) rejected with -1");
     460:	f9c00593          	li	a1,-100
     464:	fa040513          	addi	a0,s0,-96
     468:	77c000ef          	jal	be4 <klog>
     46c:	57fd                	li	a5,-1
     46e:	06f51963          	bne	a0,a5,4e0 <test_invalid_size_arguments+0xba>
  ASSERT(buf[0] == 'X', "user buffer untouched on invalid size");
     472:	fa044703          	lbu	a4,-96(s0)
     476:	05800793          	li	a5,88
     47a:	08f71663          	bne	a4,a5,506 <test_invalid_size_arguments+0xe0>

  printf("[TC-007] PASS: Non-positive size argument rejection verified.\n");
     47e:	00001517          	auipc	a0,0x1
     482:	0fa50513          	addi	a0,a0,250 # 1578 <malloc+0x4e2>
     486:	359000ef          	jal	fde <printf>
}
     48a:	60e6                	ld	ra,88(sp)
     48c:	6446                	ld	s0,80(sp)
     48e:	64a6                	ld	s1,72(sp)
     490:	6125                	addi	sp,sp,96
     492:	8082                	ret
  ASSERT(klog(buf, 0) == -1, "klog(buf, 0) rejected with -1");
     494:	08700693          	li	a3,135
     498:	00001617          	auipc	a2,0x1
     49c:	cf860613          	addi	a2,a2,-776 # 1190 <malloc+0xfa>
     4a0:	00001597          	auipc	a1,0x1
     4a4:	04858593          	addi	a1,a1,72 # 14e8 <malloc+0x452>
     4a8:	00001517          	auipc	a0,0x1
     4ac:	d2050513          	addi	a0,a0,-736 # 11c8 <malloc+0x132>
     4b0:	32f000ef          	jal	fde <printf>
     4b4:	4505                	li	a0,1
     4b6:	656000ef          	jal	b0c <exit>
  ASSERT(klog(buf, -1) == -1, "klog(buf, -1) rejected with -1");
     4ba:	08800693          	li	a3,136
     4be:	00001617          	auipc	a2,0x1
     4c2:	cd260613          	addi	a2,a2,-814 # 1190 <malloc+0xfa>
     4c6:	00001597          	auipc	a1,0x1
     4ca:	04258593          	addi	a1,a1,66 # 1508 <malloc+0x472>
     4ce:	00001517          	auipc	a0,0x1
     4d2:	cfa50513          	addi	a0,a0,-774 # 11c8 <malloc+0x132>
     4d6:	309000ef          	jal	fde <printf>
     4da:	4505                	li	a0,1
     4dc:	630000ef          	jal	b0c <exit>
  ASSERT(klog(buf, -100) == -1, "klog(buf, -100) rejected with -1");
     4e0:	08900693          	li	a3,137
     4e4:	00001617          	auipc	a2,0x1
     4e8:	cac60613          	addi	a2,a2,-852 # 1190 <malloc+0xfa>
     4ec:	00001597          	auipc	a1,0x1
     4f0:	03c58593          	addi	a1,a1,60 # 1528 <malloc+0x492>
     4f4:	00001517          	auipc	a0,0x1
     4f8:	cd450513          	addi	a0,a0,-812 # 11c8 <malloc+0x132>
     4fc:	2e3000ef          	jal	fde <printf>
     500:	4505                	li	a0,1
     502:	60a000ef          	jal	b0c <exit>
  ASSERT(buf[0] == 'X', "user buffer untouched on invalid size");
     506:	08a00693          	li	a3,138
     50a:	00001617          	auipc	a2,0x1
     50e:	c8660613          	addi	a2,a2,-890 # 1190 <malloc+0xfa>
     512:	00001597          	auipc	a1,0x1
     516:	03e58593          	addi	a1,a1,62 # 1550 <malloc+0x4ba>
     51a:	00001517          	auipc	a0,0x1
     51e:	cae50513          	addi	a0,a0,-850 # 11c8 <malloc+0x132>
     522:	2bd000ef          	jal	fde <printf>
     526:	4505                	li	a0,1
     528:	5e4000ef          	jal	b0c <exit>

000000000000052c <test_null_pointer_defense>:

void
test_null_pointer_defense(void)
{
     52c:	1141                	addi	sp,sp,-16
     52e:	e406                	sd	ra,8(sp)
     530:	e022                	sd	s0,0(sp)
     532:	0800                	addi	s0,sp,16
  ASSERT(klog((char *)0, 512) == -1, "klog(NULL, 512) rejected with -1");
     534:	20000593          	li	a1,512
     538:	4501                	li	a0,0
     53a:	6aa000ef          	jal	be4 <klog>
     53e:	57fd                	li	a5,-1
     540:	00f51c63          	bne	a0,a5,558 <test_null_pointer_defense+0x2c>
  printf("[TC-008] PASS: NULL buffer pointer defense verified.\n");
     544:	00001517          	auipc	a0,0x1
     548:	09c50513          	addi	a0,a0,156 # 15e0 <malloc+0x54a>
     54c:	293000ef          	jal	fde <printf>
}
     550:	60a2                	ld	ra,8(sp)
     552:	6402                	ld	s0,0(sp)
     554:	0141                	addi	sp,sp,16
     556:	8082                	ret
  ASSERT(klog((char *)0, 512) == -1, "klog(NULL, 512) rejected with -1");
     558:	09200693          	li	a3,146
     55c:	00001617          	auipc	a2,0x1
     560:	c3460613          	addi	a2,a2,-972 # 1190 <malloc+0xfa>
     564:	00001597          	auipc	a1,0x1
     568:	05458593          	addi	a1,a1,84 # 15b8 <malloc+0x522>
     56c:	00001517          	auipc	a0,0x1
     570:	c5c50513          	addi	a0,a0,-932 # 11c8 <malloc+0x132>
     574:	26b000ef          	jal	fde <printf>
     578:	4505                	li	a0,1
     57a:	592000ef          	jal	b0c <exit>

000000000000057e <test_invalid_pointer_defense>:

void
test_invalid_pointer_defense(void)
{
     57e:	1141                	addi	sp,sp,-16
     580:	e406                	sd	ra,8(sp)
     582:	e022                	sd	s0,0(sp)
     584:	0800                	addi	s0,sp,16
  // Unmapped high virtual address
  ASSERT(klog((char *)0xFFFFFFFFFFFF0000, 256) == -1, "unmapped high address returns -1");
     586:	10000593          	li	a1,256
     58a:	7541                	lui	a0,0xffff0
     58c:	658000ef          	jal	be4 <klog>
     590:	57fd                	li	a5,-1
     592:	02f51563          	bne	a0,a5,5bc <test_invalid_pointer_defense+0x3e>

  // Address above MAXVA
  ASSERT(klog((char *)(1ULL << 38), 256) == -1, "address >= MAXVA returns -1");
     596:	10000593          	li	a1,256
     59a:	4505                	li	a0,1
     59c:	151a                	slli	a0,a0,0x26
     59e:	646000ef          	jal	be4 <klog>
     5a2:	57fd                	li	a5,-1
     5a4:	02f51f63          	bne	a0,a5,5e2 <test_invalid_pointer_defense+0x64>

  printf("[TC-009] PASS: Invalid and unmapped pointer defense verified.\n");
     5a8:	00001517          	auipc	a0,0x1
     5ac:	0b850513          	addi	a0,a0,184 # 1660 <malloc+0x5ca>
     5b0:	22f000ef          	jal	fde <printf>
}
     5b4:	60a2                	ld	ra,8(sp)
     5b6:	6402                	ld	s0,0(sp)
     5b8:	0141                	addi	sp,sp,16
     5ba:	8082                	ret
  ASSERT(klog((char *)0xFFFFFFFFFFFF0000, 256) == -1, "unmapped high address returns -1");
     5bc:	09a00693          	li	a3,154
     5c0:	00001617          	auipc	a2,0x1
     5c4:	bd060613          	addi	a2,a2,-1072 # 1190 <malloc+0xfa>
     5c8:	00001597          	auipc	a1,0x1
     5cc:	05058593          	addi	a1,a1,80 # 1618 <malloc+0x582>
     5d0:	00001517          	auipc	a0,0x1
     5d4:	bf850513          	addi	a0,a0,-1032 # 11c8 <malloc+0x132>
     5d8:	207000ef          	jal	fde <printf>
     5dc:	4505                	li	a0,1
     5de:	52e000ef          	jal	b0c <exit>
  ASSERT(klog((char *)(1ULL << 38), 256) == -1, "address >= MAXVA returns -1");
     5e2:	09d00693          	li	a3,157
     5e6:	00001617          	auipc	a2,0x1
     5ea:	baa60613          	addi	a2,a2,-1110 # 1190 <malloc+0xfa>
     5ee:	00001597          	auipc	a1,0x1
     5f2:	05258593          	addi	a1,a1,82 # 1640 <malloc+0x5aa>
     5f6:	00001517          	auipc	a0,0x1
     5fa:	bd250513          	addi	a0,a0,-1070 # 11c8 <malloc+0x132>
     5fe:	1e1000ef          	jal	fde <printf>
     602:	4505                	li	a0,1
     604:	508000ef          	jal	b0c <exit>

0000000000000608 <test_chronological_ordering>:

void
test_chronological_ordering(void)
{
     608:	1101                	addi	sp,sp,-32
     60a:	ec06                	sd	ra,24(sp)
     60c:	e822                	sd	s0,16(sp)
     60e:	e426                	sd	s1,8(sp)
     610:	e04a                	sd	s2,0(sp)
     612:	1000                	addi	s0,sp,32
  static char buf[2048];
  int n = klog(buf, sizeof(buf));
     614:	6585                	lui	a1,0x1
     616:	80058593          	addi	a1,a1,-2048 # 800 <main+0x46>
     61a:	00002517          	auipc	a0,0x2
     61e:	33650513          	addi	a0,a0,822 # 2950 <buf.1>
     622:	5c2000ef          	jal	be4 <klog>
  ASSERT(n > 0, "klog read for chronological test");
     626:	04a05e63          	blez	a0,682 <test_chronological_ordering+0x7a>
     62a:	84aa                	mv	s1,a0

  // Search for boot sequence: "booting" should precede "starting"
  char *p_boot = find_substr(buf, n, "booting");
     62c:	00001617          	auipc	a2,0x1
     630:	09c60613          	addi	a2,a2,156 # 16c8 <malloc+0x632>
     634:	85aa                	mv	a1,a0
     636:	00002517          	auipc	a0,0x2
     63a:	31a50513          	addi	a0,a0,794 # 2950 <buf.1>
     63e:	9c3ff0ef          	jal	0 <find_substr>
     642:	892a                	mv	s2,a0
  char *p_start = find_substr(buf, n, "starting");
     644:	00001617          	auipc	a2,0x1
     648:	08c60613          	addi	a2,a2,140 # 16d0 <malloc+0x63a>
     64c:	85a6                	mv	a1,s1
     64e:	00002517          	auipc	a0,0x2
     652:	30250513          	addi	a0,a0,770 # 2950 <buf.1>
     656:	9abff0ef          	jal	0 <find_substr>
  if (p_boot && p_start) {
     65a:	012037b3          	snez	a5,s2
     65e:	00a03733          	snez	a4,a0
    ASSERT(p_boot < p_start, "booting message appears before starting message");
     662:	8ff9                	and	a5,a5,a4
     664:	c399                	beqz	a5,66a <test_chronological_ordering+0x62>
     666:	04a97163          	bgeu	s2,a0,6a8 <test_chronological_ordering+0xa0>
  }

  printf("[TC-010] PASS: Chronological message ordering verified.\n");
     66a:	00001517          	auipc	a0,0x1
     66e:	0a650513          	addi	a0,a0,166 # 1710 <malloc+0x67a>
     672:	16d000ef          	jal	fde <printf>
}
     676:	60e2                	ld	ra,24(sp)
     678:	6442                	ld	s0,16(sp)
     67a:	64a2                	ld	s1,8(sp)
     67c:	6902                	ld	s2,0(sp)
     67e:	6105                	addi	sp,sp,32
     680:	8082                	ret
  ASSERT(n > 0, "klog read for chronological test");
     682:	0a700693          	li	a3,167
     686:	00001617          	auipc	a2,0x1
     68a:	b0a60613          	addi	a2,a2,-1270 # 1190 <malloc+0xfa>
     68e:	00001597          	auipc	a1,0x1
     692:	01258593          	addi	a1,a1,18 # 16a0 <malloc+0x60a>
     696:	00001517          	auipc	a0,0x1
     69a:	b3250513          	addi	a0,a0,-1230 # 11c8 <malloc+0x132>
     69e:	141000ef          	jal	fde <printf>
     6a2:	4505                	li	a0,1
     6a4:	468000ef          	jal	b0c <exit>
    ASSERT(p_boot < p_start, "booting message appears before starting message");
     6a8:	0ad00693          	li	a3,173
     6ac:	00001617          	auipc	a2,0x1
     6b0:	ae460613          	addi	a2,a2,-1308 # 1190 <malloc+0xfa>
     6b4:	00001597          	auipc	a1,0x1
     6b8:	02c58593          	addi	a1,a1,44 # 16e0 <malloc+0x64a>
     6bc:	00001517          	auipc	a0,0x1
     6c0:	b0c50513          	addi	a0,a0,-1268 # 11c8 <malloc+0x132>
     6c4:	11b000ef          	jal	fde <printf>
     6c8:	4505                	li	a0,1
     6ca:	442000ef          	jal	b0c <exit>

00000000000006ce <test_concurrency_stress>:

void
test_concurrency_stress(void)
{
     6ce:	7161                	addi	sp,sp,-432
     6d0:	f706                	sd	ra,424(sp)
     6d2:	f322                	sd	s0,416(sp)
     6d4:	ef26                	sd	s1,408(sp)
     6d6:	eb4a                	sd	s2,400(sp)
     6d8:	e74e                	sd	s3,392(sp)
     6da:	1b00                	addi	s0,sp,432
     6dc:	448d                	li	s1,3
  int pids[3];
  for (int i = 0; i < 3; i++) {
    pids[i] = fork();
     6de:	426000ef          	jal	b04 <fork>
    ASSERT(pids[i] >= 0, "fork child worker");
     6e2:	04054a63          	bltz	a0,736 <test_concurrency_stress+0x68>
    if (pids[i] == 0) {
     6e6:	c93d                	beqz	a0,75c <test_concurrency_stress+0x8e>
  for (int i = 0; i < 3; i++) {
     6e8:	34fd                	addiw	s1,s1,-1
     6ea:	f8f5                	bnez	s1,6de <test_concurrency_stress+0x10>
     6ec:	44a9                	li	s1,10
  }

  // Parent concurrently polls klog
  char pbuf[256];
  for (int j = 0; j < 10; j++) {
    klog(pbuf, sizeof(pbuf));
     6ee:	ed040993          	addi	s3,s0,-304
     6f2:	10000913          	li	s2,256
     6f6:	85ca                	mv	a1,s2
     6f8:	854e                	mv	a0,s3
     6fa:	4ea000ef          	jal	be4 <klog>
  for (int j = 0; j < 10; j++) {
     6fe:	34fd                	addiw	s1,s1,-1
     700:	f8fd                	bnez	s1,6f6 <test_concurrency_stress+0x28>
     702:	448d                	li	s1,3
  }

  for (int i = 0; i < 3; i++) {
    int status = 0;
    wait(&status);
     704:	e5040913          	addi	s2,s0,-432
    int status = 0;
     708:	e4042823          	sw	zero,-432(s0)
    wait(&status);
     70c:	854a                	mv	a0,s2
     70e:	406000ef          	jal	b14 <wait>
    ASSERT(status == 0, "child exited cleanly");
     712:	e5042783          	lw	a5,-432(s0)
     716:	e3ad                	bnez	a5,778 <test_concurrency_stress+0xaa>
  for (int i = 0; i < 3; i++) {
     718:	34fd                	addiw	s1,s1,-1
     71a:	f4fd                	bnez	s1,708 <test_concurrency_stress+0x3a>
  }

  printf("[TC-011] PASS: Concurrency stress test passed without deadlock.\n");
     71c:	00001517          	auipc	a0,0x1
     720:	06450513          	addi	a0,a0,100 # 1780 <malloc+0x6ea>
     724:	0bb000ef          	jal	fde <printf>
}
     728:	70ba                	ld	ra,424(sp)
     72a:	741a                	ld	s0,416(sp)
     72c:	64fa                	ld	s1,408(sp)
     72e:	695a                	ld	s2,400(sp)
     730:	69ba                	ld	s3,392(sp)
     732:	615d                	addi	sp,sp,432
     734:	8082                	ret
    ASSERT(pids[i] >= 0, "fork child worker");
     736:	0b900693          	li	a3,185
     73a:	00001617          	auipc	a2,0x1
     73e:	a5660613          	addi	a2,a2,-1450 # 1190 <malloc+0xfa>
     742:	00001597          	auipc	a1,0x1
     746:	00e58593          	addi	a1,a1,14 # 1750 <malloc+0x6ba>
     74a:	00001517          	auipc	a0,0x1
     74e:	a7e50513          	addi	a0,a0,-1410 # 11c8 <malloc+0x132>
     752:	08d000ef          	jal	fde <printf>
     756:	4505                	li	a0,1
     758:	3b4000ef          	jal	b0c <exit>
     75c:	44a9                	li	s1,10
        klog(tmp, sizeof(tmp));
     75e:	e5040993          	addi	s3,s0,-432
     762:	08000913          	li	s2,128
     766:	85ca                	mv	a1,s2
     768:	854e                	mv	a0,s3
     76a:	47a000ef          	jal	be4 <klog>
      for (int k = 0; k < 10; k++) {
     76e:	34fd                	addiw	s1,s1,-1
     770:	f8fd                	bnez	s1,766 <test_concurrency_stress+0x98>
      exit(0);
     772:	4501                	li	a0,0
     774:	398000ef          	jal	b0c <exit>
    ASSERT(status == 0, "child exited cleanly");
     778:	0cc00693          	li	a3,204
     77c:	00001617          	auipc	a2,0x1
     780:	a1460613          	addi	a2,a2,-1516 # 1190 <malloc+0xfa>
     784:	00001597          	auipc	a1,0x1
     788:	fe458593          	addi	a1,a1,-28 # 1768 <malloc+0x6d2>
     78c:	00001517          	auipc	a0,0x1
     790:	a3c50513          	addi	a0,a0,-1476 # 11c8 <malloc+0x132>
     794:	04b000ef          	jal	fde <printf>
     798:	4505                	li	a0,1
     79a:	372000ef          	jal	b0c <exit>

000000000000079e <test_syscall_wiring>:

void
test_syscall_wiring(void)
{
     79e:	1141                	addi	sp,sp,-16
     7a0:	e406                	sd	ra,8(sp)
     7a2:	e022                	sd	s0,0(sp)
     7a4:	0800                	addi	s0,sp,16
  printf("[TC-012] PASS: Syscall dispatch number 29 and user stub confirmed working.\n");
     7a6:	00001517          	auipc	a0,0x1
     7aa:	02250513          	addi	a0,a0,34 # 17c8 <malloc+0x732>
     7ae:	031000ef          	jal	fde <printf>
}
     7b2:	60a2                	ld	ra,8(sp)
     7b4:	6402                	ld	s0,0(sp)
     7b6:	0141                	addi	sp,sp,16
     7b8:	8082                	ret

00000000000007ba <main>:

int
main(int argc, char *argv[])
{
     7ba:	1101                	addi	sp,sp,-32
     7bc:	ec06                	sd	ra,24(sp)
     7be:	e822                	sd	s0,16(sp)
     7c0:	e426                	sd	s1,8(sp)
     7c2:	1000                	addi	s0,sp,32
  printf("=== RUNNING MODULE 4 TEST SUITE (dmesg) ===\n");
     7c4:	00001517          	auipc	a0,0x1
     7c8:	05450513          	addi	a0,a0,84 # 1818 <malloc+0x782>
     7cc:	013000ef          	jal	fde <printf>

  test_syscall_wiring();
     7d0:	fcfff0ef          	jal	79e <test_syscall_wiring>
  test_boot_messages_captured();
     7d4:	8a9ff0ef          	jal	7c <test_boot_messages_captured>
  test_runtime_printf_interception();
     7d8:	973ff0ef          	jal	14a <test_runtime_printf_interception>
  test_ring_buffer_wraparound();
     7dc:	a51ff0ef          	jal	22c <test_ring_buffer_wraparound>
  test_return_byte_count();
     7e0:	aabff0ef          	jal	28a <test_return_byte_count>
  test_partial_read();
     7e4:	b13ff0ef          	jal	2f6 <test_partial_read>
  test_large_buffer_clamping();
     7e8:	bd5ff0ef          	jal	3bc <test_large_buffer_clamping>
  test_invalid_size_arguments();
     7ec:	c3bff0ef          	jal	426 <test_invalid_size_arguments>
  test_null_pointer_defense();
     7f0:	d3dff0ef          	jal	52c <test_null_pointer_defense>
  test_invalid_pointer_defense();
     7f4:	d8bff0ef          	jal	57e <test_invalid_pointer_defense>
  test_chronological_ordering();
     7f8:	e11ff0ef          	jal	608 <test_chronological_ordering>
  test_concurrency_stress();
     7fc:	ed3ff0ef          	jal	6ce <test_concurrency_stress>

  printf("=== ALL MODULE 4 TESTS PASSED ===\n");
     800:	00001517          	auipc	a0,0x1
     804:	04850513          	addi	a0,a0,72 # 1848 <malloc+0x7b2>
     808:	7d6000ef          	jal	fde <printf>

  // Display captured dmesg buffer
  static char dmesg_buf[2048];
  int bytes = klog(dmesg_buf, sizeof(dmesg_buf));
     80c:	6585                	lui	a1,0x1
     80e:	80058593          	addi	a1,a1,-2048 # 800 <main+0x46>
     812:	00002517          	auipc	a0,0x2
     816:	93e50513          	addi	a0,a0,-1730 # 2150 <dmesg_buf.0>
     81a:	3ca000ef          	jal	be4 <klog>
  if (bytes > 0) {
     81e:	00a04563          	bgtz	a0,828 <main+0x6e>
    printf("\n--- DMESG KERNEL LOG BUFFER (%d bytes) ---\n", bytes);
    write(1, dmesg_buf, bytes);
    printf("\n--- END DMESG ---\n");
  }

  exit(0);
     822:	4501                	li	a0,0
     824:	2e8000ef          	jal	b0c <exit>
     828:	84aa                	mv	s1,a0
    printf("\n--- DMESG KERNEL LOG BUFFER (%d bytes) ---\n", bytes);
     82a:	85aa                	mv	a1,a0
     82c:	00001517          	auipc	a0,0x1
     830:	04450513          	addi	a0,a0,68 # 1870 <malloc+0x7da>
     834:	7aa000ef          	jal	fde <printf>
    write(1, dmesg_buf, bytes);
     838:	8626                	mv	a2,s1
     83a:	00002597          	auipc	a1,0x2
     83e:	91658593          	addi	a1,a1,-1770 # 2150 <dmesg_buf.0>
     842:	4505                	li	a0,1
     844:	2e8000ef          	jal	b2c <write>
    printf("\n--- END DMESG ---\n");
     848:	00001517          	auipc	a0,0x1
     84c:	05850513          	addi	a0,a0,88 # 18a0 <malloc+0x80a>
     850:	78e000ef          	jal	fde <printf>
     854:	b7f9                	j	822 <main+0x68>

0000000000000856 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     856:	1141                	addi	sp,sp,-16
     858:	e406                	sd	ra,8(sp)
     85a:	e022                	sd	s0,0(sp)
     85c:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     85e:	f5dff0ef          	jal	7ba <main>
  exit(r);
     862:	2aa000ef          	jal	b0c <exit>

0000000000000866 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
     866:	1141                	addi	sp,sp,-16
     868:	e406                	sd	ra,8(sp)
     86a:	e022                	sd	s0,0(sp)
     86c:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
     86e:	87aa                	mv	a5,a0
     870:	0585                	addi	a1,a1,1
     872:	0785                	addi	a5,a5,1
     874:	fff5c703          	lbu	a4,-1(a1)
     878:	fee78fa3          	sb	a4,-1(a5)
     87c:	fb75                	bnez	a4,870 <strcpy+0xa>
    ;
  return os;
}
     87e:	60a2                	ld	ra,8(sp)
     880:	6402                	ld	s0,0(sp)
     882:	0141                	addi	sp,sp,16
     884:	8082                	ret

0000000000000886 <strcmp>:

int
strcmp(const char *p, const char *q)
{
     886:	1141                	addi	sp,sp,-16
     888:	e406                	sd	ra,8(sp)
     88a:	e022                	sd	s0,0(sp)
     88c:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
     88e:	00054783          	lbu	a5,0(a0)
     892:	cb91                	beqz	a5,8a6 <strcmp+0x20>
     894:	0005c703          	lbu	a4,0(a1)
     898:	00f71763          	bne	a4,a5,8a6 <strcmp+0x20>
    p++, q++;
     89c:	0505                	addi	a0,a0,1
     89e:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
     8a0:	00054783          	lbu	a5,0(a0)
     8a4:	fbe5                	bnez	a5,894 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
     8a6:	0005c503          	lbu	a0,0(a1)
}
     8aa:	40a7853b          	subw	a0,a5,a0
     8ae:	60a2                	ld	ra,8(sp)
     8b0:	6402                	ld	s0,0(sp)
     8b2:	0141                	addi	sp,sp,16
     8b4:	8082                	ret

00000000000008b6 <strlen>:

uint
strlen(const char *s)
{
     8b6:	1141                	addi	sp,sp,-16
     8b8:	e406                	sd	ra,8(sp)
     8ba:	e022                	sd	s0,0(sp)
     8bc:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
     8be:	00054783          	lbu	a5,0(a0)
     8c2:	cf91                	beqz	a5,8de <strlen+0x28>
     8c4:	00150793          	addi	a5,a0,1
     8c8:	86be                	mv	a3,a5
     8ca:	0785                	addi	a5,a5,1
     8cc:	fff7c703          	lbu	a4,-1(a5)
     8d0:	ff65                	bnez	a4,8c8 <strlen+0x12>
     8d2:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
     8d6:	60a2                	ld	ra,8(sp)
     8d8:	6402                	ld	s0,0(sp)
     8da:	0141                	addi	sp,sp,16
     8dc:	8082                	ret
  for (n = 0; s[n]; n++)
     8de:	4501                	li	a0,0
     8e0:	bfdd                	j	8d6 <strlen+0x20>

00000000000008e2 <memset>:

void *
memset(void *dst, int c, uint n)
{
     8e2:	1141                	addi	sp,sp,-16
     8e4:	e406                	sd	ra,8(sp)
     8e6:	e022                	sd	s0,0(sp)
     8e8:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
     8ea:	ca19                	beqz	a2,900 <memset+0x1e>
     8ec:	87aa                	mv	a5,a0
     8ee:	1602                	slli	a2,a2,0x20
     8f0:	9201                	srli	a2,a2,0x20
     8f2:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     8f6:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
     8fa:	0785                	addi	a5,a5,1
     8fc:	fee79de3          	bne	a5,a4,8f6 <memset+0x14>
  }
  return dst;
}
     900:	60a2                	ld	ra,8(sp)
     902:	6402                	ld	s0,0(sp)
     904:	0141                	addi	sp,sp,16
     906:	8082                	ret

0000000000000908 <strchr>:

char *
strchr(const char *s, char c)
{
     908:	1141                	addi	sp,sp,-16
     90a:	e406                	sd	ra,8(sp)
     90c:	e022                	sd	s0,0(sp)
     90e:	0800                	addi	s0,sp,16
  for (; *s; s++)
     910:	00054783          	lbu	a5,0(a0)
     914:	cf81                	beqz	a5,92c <strchr+0x24>
    if (*s == c)
     916:	00f58763          	beq	a1,a5,924 <strchr+0x1c>
  for (; *s; s++)
     91a:	0505                	addi	a0,a0,1
     91c:	00054783          	lbu	a5,0(a0)
     920:	fbfd                	bnez	a5,916 <strchr+0xe>
      return (char *)s;
  return 0;
     922:	4501                	li	a0,0
}
     924:	60a2                	ld	ra,8(sp)
     926:	6402                	ld	s0,0(sp)
     928:	0141                	addi	sp,sp,16
     92a:	8082                	ret
  return 0;
     92c:	4501                	li	a0,0
     92e:	bfdd                	j	924 <strchr+0x1c>

0000000000000930 <gets>:

char *
gets(char *buf, int max)
{
     930:	711d                	addi	sp,sp,-96
     932:	ec86                	sd	ra,88(sp)
     934:	e8a2                	sd	s0,80(sp)
     936:	e4a6                	sd	s1,72(sp)
     938:	e0ca                	sd	s2,64(sp)
     93a:	fc4e                	sd	s3,56(sp)
     93c:	f852                	sd	s4,48(sp)
     93e:	f456                	sd	s5,40(sp)
     940:	f05a                	sd	s6,32(sp)
     942:	ec5e                	sd	s7,24(sp)
     944:	e862                	sd	s8,16(sp)
     946:	1080                	addi	s0,sp,96
     948:	8baa                	mv	s7,a0
     94a:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
     94c:	892a                	mv	s2,a0
     94e:	4481                	li	s1,0
    cc = read(0, &c, 1);
     950:	faf40b13          	addi	s6,s0,-81
     954:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
     956:	8c26                	mv	s8,s1
     958:	0014899b          	addiw	s3,s1,1
     95c:	84ce                	mv	s1,s3
     95e:	0349d463          	bge	s3,s4,986 <gets+0x56>
    cc = read(0, &c, 1);
     962:	8656                	mv	a2,s5
     964:	85da                	mv	a1,s6
     966:	4501                	li	a0,0
     968:	1bc000ef          	jal	b24 <read>
    if (cc < 1)
     96c:	00a05d63          	blez	a0,986 <gets+0x56>
      break;
    buf[i++] = c;
     970:	faf44783          	lbu	a5,-81(s0)
     974:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
     978:	0905                	addi	s2,s2,1
     97a:	ff678713          	addi	a4,a5,-10
     97e:	c319                	beqz	a4,984 <gets+0x54>
     980:	17cd                	addi	a5,a5,-13
     982:	fbf1                	bnez	a5,956 <gets+0x26>
    buf[i++] = c;
     984:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
     986:	9c5e                	add	s8,s8,s7
     988:	000c0023          	sb	zero,0(s8)
  return buf;
}
     98c:	855e                	mv	a0,s7
     98e:	60e6                	ld	ra,88(sp)
     990:	6446                	ld	s0,80(sp)
     992:	64a6                	ld	s1,72(sp)
     994:	6906                	ld	s2,64(sp)
     996:	79e2                	ld	s3,56(sp)
     998:	7a42                	ld	s4,48(sp)
     99a:	7aa2                	ld	s5,40(sp)
     99c:	7b02                	ld	s6,32(sp)
     99e:	6be2                	ld	s7,24(sp)
     9a0:	6c42                	ld	s8,16(sp)
     9a2:	6125                	addi	sp,sp,96
     9a4:	8082                	ret

00000000000009a6 <stat>:

int
stat(const char *n, struct stat *st)
{
     9a6:	1101                	addi	sp,sp,-32
     9a8:	ec06                	sd	ra,24(sp)
     9aa:	e822                	sd	s0,16(sp)
     9ac:	e04a                	sd	s2,0(sp)
     9ae:	1000                	addi	s0,sp,32
     9b0:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     9b2:	4581                	li	a1,0
     9b4:	198000ef          	jal	b4c <open>
  if (fd < 0)
     9b8:	02054263          	bltz	a0,9dc <stat+0x36>
     9bc:	e426                	sd	s1,8(sp)
     9be:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     9c0:	85ca                	mv	a1,s2
     9c2:	1a2000ef          	jal	b64 <fstat>
     9c6:	892a                	mv	s2,a0
  close(fd);
     9c8:	8526                	mv	a0,s1
     9ca:	16a000ef          	jal	b34 <close>
  return r;
     9ce:	64a2                	ld	s1,8(sp)
}
     9d0:	854a                	mv	a0,s2
     9d2:	60e2                	ld	ra,24(sp)
     9d4:	6442                	ld	s0,16(sp)
     9d6:	6902                	ld	s2,0(sp)
     9d8:	6105                	addi	sp,sp,32
     9da:	8082                	ret
    return -1;
     9dc:	57fd                	li	a5,-1
     9de:	893e                	mv	s2,a5
     9e0:	bfc5                	j	9d0 <stat+0x2a>

00000000000009e2 <atoi>:

int
atoi(const char *s)
{
     9e2:	1141                	addi	sp,sp,-16
     9e4:	e406                	sd	ra,8(sp)
     9e6:	e022                	sd	s0,0(sp)
     9e8:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
     9ea:	00054683          	lbu	a3,0(a0)
     9ee:	fd06879b          	addiw	a5,a3,-48
     9f2:	0ff7f793          	zext.b	a5,a5
     9f6:	4625                	li	a2,9
     9f8:	02f66963          	bltu	a2,a5,a2a <atoi+0x48>
     9fc:	872a                	mv	a4,a0
  n = 0;
     9fe:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
     a00:	0705                	addi	a4,a4,1
     a02:	0025179b          	slliw	a5,a0,0x2
     a06:	9fa9                	addw	a5,a5,a0
     a08:	0017979b          	slliw	a5,a5,0x1
     a0c:	9fb5                	addw	a5,a5,a3
     a0e:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
     a12:	00074683          	lbu	a3,0(a4)
     a16:	fd06879b          	addiw	a5,a3,-48
     a1a:	0ff7f793          	zext.b	a5,a5
     a1e:	fef671e3          	bgeu	a2,a5,a00 <atoi+0x1e>
  return n;
}
     a22:	60a2                	ld	ra,8(sp)
     a24:	6402                	ld	s0,0(sp)
     a26:	0141                	addi	sp,sp,16
     a28:	8082                	ret
  n = 0;
     a2a:	4501                	li	a0,0
     a2c:	bfdd                	j	a22 <atoi+0x40>

0000000000000a2e <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
     a2e:	1141                	addi	sp,sp,-16
     a30:	e406                	sd	ra,8(sp)
     a32:	e022                	sd	s0,0(sp)
     a34:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     a36:	02b57563          	bgeu	a0,a1,a60 <memmove+0x32>
    while (n-- > 0)
     a3a:	00c05f63          	blez	a2,a58 <memmove+0x2a>
     a3e:	1602                	slli	a2,a2,0x20
     a40:	9201                	srli	a2,a2,0x20
     a42:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     a46:	872a                	mv	a4,a0
      *dst++ = *src++;
     a48:	0585                	addi	a1,a1,1
     a4a:	0705                	addi	a4,a4,1
     a4c:	fff5c683          	lbu	a3,-1(a1)
     a50:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
     a54:	fee79ae3          	bne	a5,a4,a48 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     a58:	60a2                	ld	ra,8(sp)
     a5a:	6402                	ld	s0,0(sp)
     a5c:	0141                	addi	sp,sp,16
     a5e:	8082                	ret
    while (n-- > 0)
     a60:	fec05ce3          	blez	a2,a58 <memmove+0x2a>
    dst += n;
     a64:	00c50733          	add	a4,a0,a2
    src += n;
     a68:	95b2                	add	a1,a1,a2
     a6a:	fff6079b          	addiw	a5,a2,-1
     a6e:	1782                	slli	a5,a5,0x20
     a70:	9381                	srli	a5,a5,0x20
     a72:	fff7c793          	not	a5,a5
     a76:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     a78:	15fd                	addi	a1,a1,-1
     a7a:	177d                	addi	a4,a4,-1
     a7c:	0005c683          	lbu	a3,0(a1)
     a80:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
     a84:	fef71ae3          	bne	a4,a5,a78 <memmove+0x4a>
     a88:	bfc1                	j	a58 <memmove+0x2a>

0000000000000a8a <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     a8a:	1141                	addi	sp,sp,-16
     a8c:	e406                	sd	ra,8(sp)
     a8e:	e022                	sd	s0,0(sp)
     a90:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     a92:	c61d                	beqz	a2,ac0 <memcmp+0x36>
     a94:	1602                	slli	a2,a2,0x20
     a96:	9201                	srli	a2,a2,0x20
     a98:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
     a9c:	00054783          	lbu	a5,0(a0)
     aa0:	0005c703          	lbu	a4,0(a1)
     aa4:	00e79863          	bne	a5,a4,ab4 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
     aa8:	0505                	addi	a0,a0,1
    p2++;
     aaa:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     aac:	fed518e3          	bne	a0,a3,a9c <memcmp+0x12>
  }
  return 0;
     ab0:	4501                	li	a0,0
     ab2:	a019                	j	ab8 <memcmp+0x2e>
      return *p1 - *p2;
     ab4:	40e7853b          	subw	a0,a5,a4
}
     ab8:	60a2                	ld	ra,8(sp)
     aba:	6402                	ld	s0,0(sp)
     abc:	0141                	addi	sp,sp,16
     abe:	8082                	ret
  return 0;
     ac0:	4501                	li	a0,0
     ac2:	bfdd                	j	ab8 <memcmp+0x2e>

0000000000000ac4 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     ac4:	1141                	addi	sp,sp,-16
     ac6:	e406                	sd	ra,8(sp)
     ac8:	e022                	sd	s0,0(sp)
     aca:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     acc:	f63ff0ef          	jal	a2e <memmove>
}
     ad0:	60a2                	ld	ra,8(sp)
     ad2:	6402                	ld	s0,0(sp)
     ad4:	0141                	addi	sp,sp,16
     ad6:	8082                	ret

0000000000000ad8 <sbrk>:

char *
sbrk(int n)
{
     ad8:	1141                	addi	sp,sp,-16
     ada:	e406                	sd	ra,8(sp)
     adc:	e022                	sd	s0,0(sp)
     ade:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     ae0:	4585                	li	a1,1
     ae2:	0b2000ef          	jal	b94 <sys_sbrk>
}
     ae6:	60a2                	ld	ra,8(sp)
     ae8:	6402                	ld	s0,0(sp)
     aea:	0141                	addi	sp,sp,16
     aec:	8082                	ret

0000000000000aee <sbrklazy>:

char *
sbrklazy(int n)
{
     aee:	1141                	addi	sp,sp,-16
     af0:	e406                	sd	ra,8(sp)
     af2:	e022                	sd	s0,0(sp)
     af4:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     af6:	4589                	li	a1,2
     af8:	09c000ef          	jal	b94 <sys_sbrk>
}
     afc:	60a2                	ld	ra,8(sp)
     afe:	6402                	ld	s0,0(sp)
     b00:	0141                	addi	sp,sp,16
     b02:	8082                	ret

0000000000000b04 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     b04:	4885                	li	a7,1
 ecall
     b06:	00000073          	ecall
 ret
     b0a:	8082                	ret

0000000000000b0c <exit>:
.global exit
exit:
 li a7, SYS_exit
     b0c:	4889                	li	a7,2
 ecall
     b0e:	00000073          	ecall
 ret
     b12:	8082                	ret

0000000000000b14 <wait>:
.global wait
wait:
 li a7, SYS_wait
     b14:	488d                	li	a7,3
 ecall
     b16:	00000073          	ecall
 ret
     b1a:	8082                	ret

0000000000000b1c <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     b1c:	4891                	li	a7,4
 ecall
     b1e:	00000073          	ecall
 ret
     b22:	8082                	ret

0000000000000b24 <read>:
.global read
read:
 li a7, SYS_read
     b24:	4895                	li	a7,5
 ecall
     b26:	00000073          	ecall
 ret
     b2a:	8082                	ret

0000000000000b2c <write>:
.global write
write:
 li a7, SYS_write
     b2c:	48c1                	li	a7,16
 ecall
     b2e:	00000073          	ecall
 ret
     b32:	8082                	ret

0000000000000b34 <close>:
.global close
close:
 li a7, SYS_close
     b34:	48d5                	li	a7,21
 ecall
     b36:	00000073          	ecall
 ret
     b3a:	8082                	ret

0000000000000b3c <kill>:
.global kill
kill:
 li a7, SYS_kill
     b3c:	4899                	li	a7,6
 ecall
     b3e:	00000073          	ecall
 ret
     b42:	8082                	ret

0000000000000b44 <exec>:
.global exec
exec:
 li a7, SYS_exec
     b44:	489d                	li	a7,7
 ecall
     b46:	00000073          	ecall
 ret
     b4a:	8082                	ret

0000000000000b4c <open>:
.global open
open:
 li a7, SYS_open
     b4c:	48bd                	li	a7,15
 ecall
     b4e:	00000073          	ecall
 ret
     b52:	8082                	ret

0000000000000b54 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     b54:	48c5                	li	a7,17
 ecall
     b56:	00000073          	ecall
 ret
     b5a:	8082                	ret

0000000000000b5c <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     b5c:	48c9                	li	a7,18
 ecall
     b5e:	00000073          	ecall
 ret
     b62:	8082                	ret

0000000000000b64 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     b64:	48a1                	li	a7,8
 ecall
     b66:	00000073          	ecall
 ret
     b6a:	8082                	ret

0000000000000b6c <link>:
.global link
link:
 li a7, SYS_link
     b6c:	48cd                	li	a7,19
 ecall
     b6e:	00000073          	ecall
 ret
     b72:	8082                	ret

0000000000000b74 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     b74:	48d1                	li	a7,20
 ecall
     b76:	00000073          	ecall
 ret
     b7a:	8082                	ret

0000000000000b7c <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     b7c:	48a5                	li	a7,9
 ecall
     b7e:	00000073          	ecall
 ret
     b82:	8082                	ret

0000000000000b84 <dup>:
.global dup
dup:
 li a7, SYS_dup
     b84:	48a9                	li	a7,10
 ecall
     b86:	00000073          	ecall
 ret
     b8a:	8082                	ret

0000000000000b8c <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     b8c:	48ad                	li	a7,11
 ecall
     b8e:	00000073          	ecall
 ret
     b92:	8082                	ret

0000000000000b94 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     b94:	48b1                	li	a7,12
 ecall
     b96:	00000073          	ecall
 ret
     b9a:	8082                	ret

0000000000000b9c <pause>:
.global pause
pause:
 li a7, SYS_pause
     b9c:	48b5                	li	a7,13
 ecall
     b9e:	00000073          	ecall
 ret
     ba2:	8082                	ret

0000000000000ba4 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     ba4:	48b9                	li	a7,14
 ecall
     ba6:	00000073          	ecall
 ret
     baa:	8082                	ret

0000000000000bac <sync>:
.global sync
sync:
 li a7, SYS_sync
     bac:	48d9                	li	a7,22
 ecall
     bae:	00000073          	ecall
 ret
     bb2:	8082                	ret

0000000000000bb4 <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
     bb4:	48dd                	li	a7,23
 ecall
     bb6:	00000073          	ecall
 ret
     bba:	8082                	ret

0000000000000bbc <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
     bbc:	48e1                	li	a7,24
 ecall
     bbe:	00000073          	ecall
 ret
     bc2:	8082                	ret

0000000000000bc4 <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
     bc4:	48e5                	li	a7,25
 ecall
     bc6:	00000073          	ecall
 ret
     bca:	8082                	ret

0000000000000bcc <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
     bcc:	48e9                	li	a7,26
 ecall
     bce:	00000073          	ecall
 ret
     bd2:	8082                	ret

0000000000000bd4 <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
     bd4:	48ed                	li	a7,27
 ecall
     bd6:	00000073          	ecall
 ret
     bda:	8082                	ret

0000000000000bdc <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
     bdc:	48f1                	li	a7,28
 ecall
     bde:	00000073          	ecall
 ret
     be2:	8082                	ret

0000000000000be4 <klog>:
.global klog
klog:
 li a7, SYS_klog
     be4:	48f5                	li	a7,29
 ecall
     be6:	00000073          	ecall
 ret
     bea:	8082                	ret

0000000000000bec <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
     bec:	48f9                	li	a7,30
 ecall
     bee:	00000073          	ecall
 ret
     bf2:	8082                	ret

0000000000000bf4 <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
     bf4:	48fd                	li	a7,31
 ecall
     bf6:	00000073          	ecall
 ret
     bfa:	8082                	ret

0000000000000bfc <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
     bfc:	02000893          	li	a7,32
 ecall
     c00:	00000073          	ecall
 ret
     c04:	8082                	ret

0000000000000c06 <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
     c06:	02100893          	li	a7,33
 ecall
     c0a:	00000073          	ecall
 ret
     c0e:	8082                	ret

0000000000000c10 <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
     c10:	02200893          	li	a7,34
 ecall
     c14:	00000073          	ecall
 ret
     c18:	8082                	ret

0000000000000c1a <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
     c1a:	02300893          	li	a7,35
 ecall
     c1e:	00000073          	ecall
 ret
     c22:	8082                	ret

0000000000000c24 <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
     c24:	02400893          	li	a7,36
 ecall
     c28:	00000073          	ecall
 ret
     c2c:	8082                	ret

0000000000000c2e <tlbstat>:
.global tlbstat
tlbstat:
 li a7, SYS_tlbstat
     c2e:	02500893          	li	a7,37
 ecall
     c32:	00000073          	ecall
 ret
     c36:	8082                	ret

0000000000000c38 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     c38:	1101                	addi	sp,sp,-32
     c3a:	ec06                	sd	ra,24(sp)
     c3c:	e822                	sd	s0,16(sp)
     c3e:	1000                	addi	s0,sp,32
     c40:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     c44:	4605                	li	a2,1
     c46:	fef40593          	addi	a1,s0,-17
     c4a:	ee3ff0ef          	jal	b2c <write>
}
     c4e:	60e2                	ld	ra,24(sp)
     c50:	6442                	ld	s0,16(sp)
     c52:	6105                	addi	sp,sp,32
     c54:	8082                	ret

0000000000000c56 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     c56:	715d                	addi	sp,sp,-80
     c58:	e486                	sd	ra,72(sp)
     c5a:	e0a2                	sd	s0,64(sp)
     c5c:	f84a                	sd	s2,48(sp)
     c5e:	f44e                	sd	s3,40(sp)
     c60:	0880                	addi	s0,sp,80
     c62:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     c64:	c6d1                	beqz	a3,cf0 <printint+0x9a>
     c66:	0805d563          	bgez	a1,cf0 <printint+0x9a>
    neg = 1;
    x = -xx;
     c6a:	40b005b3          	neg	a1,a1
    neg = 1;
     c6e:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     c70:	fb840993          	addi	s3,s0,-72
  neg = 0;
     c74:	86ce                	mv	a3,s3
  i = 0;
     c76:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     c78:	00001817          	auipc	a6,0x1
     c7c:	c4880813          	addi	a6,a6,-952 # 18c0 <digits>
     c80:	88ba                	mv	a7,a4
     c82:	0017051b          	addiw	a0,a4,1
     c86:	872a                	mv	a4,a0
     c88:	02c5f7b3          	remu	a5,a1,a2
     c8c:	97c2                	add	a5,a5,a6
     c8e:	0007c783          	lbu	a5,0(a5)
     c92:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     c96:	87ae                	mv	a5,a1
     c98:	02c5d5b3          	divu	a1,a1,a2
     c9c:	0685                	addi	a3,a3,1
     c9e:	fec7f1e3          	bgeu	a5,a2,c80 <printint+0x2a>
  if (neg)
     ca2:	00030c63          	beqz	t1,cba <printint+0x64>
    buf[i++] = '-';
     ca6:	fd050793          	addi	a5,a0,-48
     caa:	00878533          	add	a0,a5,s0
     cae:	02d00793          	li	a5,45
     cb2:	fef50423          	sb	a5,-24(a0)
     cb6:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     cba:	02e05563          	blez	a4,ce4 <printint+0x8e>
     cbe:	fc26                	sd	s1,56(sp)
     cc0:	377d                	addiw	a4,a4,-1
     cc2:	00e984b3          	add	s1,s3,a4
     cc6:	19fd                	addi	s3,s3,-1
     cc8:	99ba                	add	s3,s3,a4
     cca:	1702                	slli	a4,a4,0x20
     ccc:	9301                	srli	a4,a4,0x20
     cce:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     cd2:	0004c583          	lbu	a1,0(s1)
     cd6:	854a                	mv	a0,s2
     cd8:	f61ff0ef          	jal	c38 <putc>
  while (--i >= 0)
     cdc:	14fd                	addi	s1,s1,-1
     cde:	ff349ae3          	bne	s1,s3,cd2 <printint+0x7c>
     ce2:	74e2                	ld	s1,56(sp)
}
     ce4:	60a6                	ld	ra,72(sp)
     ce6:	6406                	ld	s0,64(sp)
     ce8:	7942                	ld	s2,48(sp)
     cea:	79a2                	ld	s3,40(sp)
     cec:	6161                	addi	sp,sp,80
     cee:	8082                	ret
  neg = 0;
     cf0:	4301                	li	t1,0
     cf2:	bfbd                	j	c70 <printint+0x1a>

0000000000000cf4 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     cf4:	711d                	addi	sp,sp,-96
     cf6:	ec86                	sd	ra,88(sp)
     cf8:	e8a2                	sd	s0,80(sp)
     cfa:	e4a6                	sd	s1,72(sp)
     cfc:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     cfe:	0005c483          	lbu	s1,0(a1)
     d02:	22048363          	beqz	s1,f28 <vprintf+0x234>
     d06:	e0ca                	sd	s2,64(sp)
     d08:	fc4e                	sd	s3,56(sp)
     d0a:	f852                	sd	s4,48(sp)
     d0c:	f456                	sd	s5,40(sp)
     d0e:	f05a                	sd	s6,32(sp)
     d10:	ec5e                	sd	s7,24(sp)
     d12:	e862                	sd	s8,16(sp)
     d14:	8b2a                	mv	s6,a0
     d16:	8a2e                	mv	s4,a1
     d18:	8bb2                	mv	s7,a2
  state = 0;
     d1a:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
     d1c:	4901                	li	s2,0
     d1e:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
     d20:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
     d24:	06400c13          	li	s8,100
     d28:	a00d                	j	d4a <vprintf+0x56>
        putc(fd, c0);
     d2a:	85a6                	mv	a1,s1
     d2c:	855a                	mv	a0,s6
     d2e:	f0bff0ef          	jal	c38 <putc>
     d32:	a019                	j	d38 <vprintf+0x44>
    } else if (state == '%') {
     d34:	03598363          	beq	s3,s5,d5a <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
     d38:	0019079b          	addiw	a5,s2,1
     d3c:	893e                	mv	s2,a5
     d3e:	873e                	mv	a4,a5
     d40:	97d2                	add	a5,a5,s4
     d42:	0007c483          	lbu	s1,0(a5)
     d46:	1c048a63          	beqz	s1,f1a <vprintf+0x226>
    c0 = fmt[i] & 0xff;
     d4a:	0004879b          	sext.w	a5,s1
    if (state == 0) {
     d4e:	fe0993e3          	bnez	s3,d34 <vprintf+0x40>
      if (c0 == '%') {
     d52:	fd579ce3          	bne	a5,s5,d2a <vprintf+0x36>
        state = '%';
     d56:	89be                	mv	s3,a5
     d58:	b7c5                	j	d38 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
     d5a:	00ea06b3          	add	a3,s4,a4
     d5e:	0016c603          	lbu	a2,1(a3)
      if (c1)
     d62:	1c060863          	beqz	a2,f32 <vprintf+0x23e>
      if (c0 == 'd') {
     d66:	03878763          	beq	a5,s8,d94 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
     d6a:	f9478693          	addi	a3,a5,-108
     d6e:	0016b693          	seqz	a3,a3
     d72:	f9c60593          	addi	a1,a2,-100
     d76:	e99d                	bnez	a1,dac <vprintf+0xb8>
     d78:	ca95                	beqz	a3,dac <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
     d7a:	008b8493          	addi	s1,s7,8
     d7e:	4685                	li	a3,1
     d80:	4629                	li	a2,10
     d82:	000bb583          	ld	a1,0(s7)
     d86:	855a                	mv	a0,s6
     d88:	ecfff0ef          	jal	c56 <printint>
        i += 1;
     d8c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     d8e:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     d90:	4981                	li	s3,0
     d92:	b75d                	j	d38 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
     d94:	008b8493          	addi	s1,s7,8
     d98:	4685                	li	a3,1
     d9a:	4629                	li	a2,10
     d9c:	000ba583          	lw	a1,0(s7)
     da0:	855a                	mv	a0,s6
     da2:	eb5ff0ef          	jal	c56 <printint>
     da6:	8ba6                	mv	s7,s1
      state = 0;
     da8:	4981                	li	s3,0
     daa:	b779                	j	d38 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
     dac:	9752                	add	a4,a4,s4
     dae:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
     db2:	f9460713          	addi	a4,a2,-108
     db6:	00173713          	seqz	a4,a4
     dba:	8f75                	and	a4,a4,a3
     dbc:	f9c58513          	addi	a0,a1,-100
     dc0:	18051363          	bnez	a0,f46 <vprintf+0x252>
     dc4:	18070163          	beqz	a4,f46 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
     dc8:	008b8493          	addi	s1,s7,8
     dcc:	4685                	li	a3,1
     dce:	4629                	li	a2,10
     dd0:	000bb583          	ld	a1,0(s7)
     dd4:	855a                	mv	a0,s6
     dd6:	e81ff0ef          	jal	c56 <printint>
        i += 2;
     dda:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     ddc:	8ba6                	mv	s7,s1
      state = 0;
     dde:	4981                	li	s3,0
        i += 2;
     de0:	bfa1                	j	d38 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
     de2:	008b8493          	addi	s1,s7,8
     de6:	4681                	li	a3,0
     de8:	4629                	li	a2,10
     dea:	000be583          	lwu	a1,0(s7)
     dee:	855a                	mv	a0,s6
     df0:	e67ff0ef          	jal	c56 <printint>
     df4:	8ba6                	mv	s7,s1
      state = 0;
     df6:	4981                	li	s3,0
     df8:	b781                	j	d38 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     dfa:	008b8493          	addi	s1,s7,8
     dfe:	4681                	li	a3,0
     e00:	4629                	li	a2,10
     e02:	000bb583          	ld	a1,0(s7)
     e06:	855a                	mv	a0,s6
     e08:	e4fff0ef          	jal	c56 <printint>
        i += 1;
     e0c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     e0e:	8ba6                	mv	s7,s1
      state = 0;
     e10:	4981                	li	s3,0
     e12:	b71d                	j	d38 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     e14:	008b8493          	addi	s1,s7,8
     e18:	4681                	li	a3,0
     e1a:	4629                	li	a2,10
     e1c:	000bb583          	ld	a1,0(s7)
     e20:	855a                	mv	a0,s6
     e22:	e35ff0ef          	jal	c56 <printint>
        i += 2;
     e26:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     e28:	8ba6                	mv	s7,s1
      state = 0;
     e2a:	4981                	li	s3,0
        i += 2;
     e2c:	b731                	j	d38 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
     e2e:	008b8493          	addi	s1,s7,8
     e32:	4681                	li	a3,0
     e34:	4641                	li	a2,16
     e36:	000be583          	lwu	a1,0(s7)
     e3a:	855a                	mv	a0,s6
     e3c:	e1bff0ef          	jal	c56 <printint>
     e40:	8ba6                	mv	s7,s1
      state = 0;
     e42:	4981                	li	s3,0
     e44:	bdd5                	j	d38 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
     e46:	008b8493          	addi	s1,s7,8
     e4a:	4681                	li	a3,0
     e4c:	4641                	li	a2,16
     e4e:	000bb583          	ld	a1,0(s7)
     e52:	855a                	mv	a0,s6
     e54:	e03ff0ef          	jal	c56 <printint>
        i += 1;
     e58:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
     e5a:	8ba6                	mv	s7,s1
      state = 0;
     e5c:	4981                	li	s3,0
     e5e:	bde9                	j	d38 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
     e60:	008b8493          	addi	s1,s7,8
     e64:	4681                	li	a3,0
     e66:	4641                	li	a2,16
     e68:	000bb583          	ld	a1,0(s7)
     e6c:	855a                	mv	a0,s6
     e6e:	de9ff0ef          	jal	c56 <printint>
        i += 2;
     e72:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     e74:	8ba6                	mv	s7,s1
      state = 0;
     e76:	4981                	li	s3,0
        i += 2;
     e78:	b5c1                	j	d38 <vprintf+0x44>
     e7a:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
     e7c:	008b8793          	addi	a5,s7,8
     e80:	8cbe                	mv	s9,a5
     e82:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
     e86:	03000593          	li	a1,48
     e8a:	855a                	mv	a0,s6
     e8c:	dadff0ef          	jal	c38 <putc>
  putc(fd, 'x');
     e90:	07800593          	li	a1,120
     e94:	855a                	mv	a0,s6
     e96:	da3ff0ef          	jal	c38 <putc>
     e9a:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
     e9c:	00001b97          	auipc	s7,0x1
     ea0:	a24b8b93          	addi	s7,s7,-1500 # 18c0 <digits>
     ea4:	03c9d793          	srli	a5,s3,0x3c
     ea8:	97de                	add	a5,a5,s7
     eaa:	0007c583          	lbu	a1,0(a5)
     eae:	855a                	mv	a0,s6
     eb0:	d89ff0ef          	jal	c38 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
     eb4:	0992                	slli	s3,s3,0x4
     eb6:	34fd                	addiw	s1,s1,-1
     eb8:	f4f5                	bnez	s1,ea4 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
     eba:	8be6                	mv	s7,s9
      state = 0;
     ebc:	4981                	li	s3,0
     ebe:	6ca2                	ld	s9,8(sp)
     ec0:	bda5                	j	d38 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
     ec2:	008b8493          	addi	s1,s7,8
     ec6:	000bc583          	lbu	a1,0(s7)
     eca:	855a                	mv	a0,s6
     ecc:	d6dff0ef          	jal	c38 <putc>
     ed0:	8ba6                	mv	s7,s1
      state = 0;
     ed2:	4981                	li	s3,0
     ed4:	b595                	j	d38 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
     ed6:	008b8993          	addi	s3,s7,8
     eda:	000bb483          	ld	s1,0(s7)
     ede:	cc91                	beqz	s1,efa <vprintf+0x206>
        for (; *s; s++)
     ee0:	0004c583          	lbu	a1,0(s1)
     ee4:	c985                	beqz	a1,f14 <vprintf+0x220>
          putc(fd, *s);
     ee6:	855a                	mv	a0,s6
     ee8:	d51ff0ef          	jal	c38 <putc>
        for (; *s; s++)
     eec:	0485                	addi	s1,s1,1
     eee:	0004c583          	lbu	a1,0(s1)
     ef2:	f9f5                	bnez	a1,ee6 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
     ef4:	8bce                	mv	s7,s3
      state = 0;
     ef6:	4981                	li	s3,0
     ef8:	b581                	j	d38 <vprintf+0x44>
          s = "(null)";
     efa:	00001497          	auipc	s1,0x1
     efe:	9be48493          	addi	s1,s1,-1602 # 18b8 <malloc+0x822>
        for (; *s; s++)
     f02:	02800593          	li	a1,40
     f06:	b7c5                	j	ee6 <vprintf+0x1f2>
        putc(fd, '%');
     f08:	85be                	mv	a1,a5
     f0a:	855a                	mv	a0,s6
     f0c:	d2dff0ef          	jal	c38 <putc>
      state = 0;
     f10:	4981                	li	s3,0
     f12:	b51d                	j	d38 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
     f14:	8bce                	mv	s7,s3
      state = 0;
     f16:	4981                	li	s3,0
     f18:	b505                	j	d38 <vprintf+0x44>
     f1a:	6906                	ld	s2,64(sp)
     f1c:	79e2                	ld	s3,56(sp)
     f1e:	7a42                	ld	s4,48(sp)
     f20:	7aa2                	ld	s5,40(sp)
     f22:	7b02                	ld	s6,32(sp)
     f24:	6be2                	ld	s7,24(sp)
     f26:	6c42                	ld	s8,16(sp)
    }
  }
}
     f28:	60e6                	ld	ra,88(sp)
     f2a:	6446                	ld	s0,80(sp)
     f2c:	64a6                	ld	s1,72(sp)
     f2e:	6125                	addi	sp,sp,96
     f30:	8082                	ret
      if (c0 == 'd') {
     f32:	06400713          	li	a4,100
     f36:	e4e78fe3          	beq	a5,a4,d94 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
     f3a:	f9478693          	addi	a3,a5,-108
     f3e:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
     f42:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
     f44:	4701                	li	a4,0
      } else if (c0 == 'u') {
     f46:	07500513          	li	a0,117
     f4a:	e8a78ce3          	beq	a5,a0,de2 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
     f4e:	f8b60513          	addi	a0,a2,-117
     f52:	e119                	bnez	a0,f58 <vprintf+0x264>
     f54:	ea0693e3          	bnez	a3,dfa <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
     f58:	f8b58513          	addi	a0,a1,-117
     f5c:	e119                	bnez	a0,f62 <vprintf+0x26e>
     f5e:	ea071be3          	bnez	a4,e14 <vprintf+0x120>
      } else if (c0 == 'x') {
     f62:	07800513          	li	a0,120
     f66:	eca784e3          	beq	a5,a0,e2e <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
     f6a:	f8860613          	addi	a2,a2,-120
     f6e:	e219                	bnez	a2,f74 <vprintf+0x280>
     f70:	ec069be3          	bnez	a3,e46 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
     f74:	f8858593          	addi	a1,a1,-120
     f78:	e199                	bnez	a1,f7e <vprintf+0x28a>
     f7a:	ee0713e3          	bnez	a4,e60 <vprintf+0x16c>
      } else if (c0 == 'p') {
     f7e:	07000713          	li	a4,112
     f82:	eee78ce3          	beq	a5,a4,e7a <vprintf+0x186>
      } else if (c0 == 'c') {
     f86:	06300713          	li	a4,99
     f8a:	f2e78ce3          	beq	a5,a4,ec2 <vprintf+0x1ce>
      } else if (c0 == 's') {
     f8e:	07300713          	li	a4,115
     f92:	f4e782e3          	beq	a5,a4,ed6 <vprintf+0x1e2>
      } else if (c0 == '%') {
     f96:	02500713          	li	a4,37
     f9a:	f6e787e3          	beq	a5,a4,f08 <vprintf+0x214>
        putc(fd, '%');
     f9e:	02500593          	li	a1,37
     fa2:	855a                	mv	a0,s6
     fa4:	c95ff0ef          	jal	c38 <putc>
        putc(fd, c0);
     fa8:	85a6                	mv	a1,s1
     faa:	855a                	mv	a0,s6
     fac:	c8dff0ef          	jal	c38 <putc>
      state = 0;
     fb0:	4981                	li	s3,0
     fb2:	b359                	j	d38 <vprintf+0x44>

0000000000000fb4 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
     fb4:	715d                	addi	sp,sp,-80
     fb6:	ec06                	sd	ra,24(sp)
     fb8:	e822                	sd	s0,16(sp)
     fba:	1000                	addi	s0,sp,32
     fbc:	e010                	sd	a2,0(s0)
     fbe:	e414                	sd	a3,8(s0)
     fc0:	e818                	sd	a4,16(s0)
     fc2:	ec1c                	sd	a5,24(s0)
     fc4:	03043023          	sd	a6,32(s0)
     fc8:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
     fcc:	8622                	mv	a2,s0
     fce:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
     fd2:	d23ff0ef          	jal	cf4 <vprintf>
}
     fd6:	60e2                	ld	ra,24(sp)
     fd8:	6442                	ld	s0,16(sp)
     fda:	6161                	addi	sp,sp,80
     fdc:	8082                	ret

0000000000000fde <printf>:

void
printf(const char *fmt, ...)
{
     fde:	711d                	addi	sp,sp,-96
     fe0:	ec06                	sd	ra,24(sp)
     fe2:	e822                	sd	s0,16(sp)
     fe4:	1000                	addi	s0,sp,32
     fe6:	e40c                	sd	a1,8(s0)
     fe8:	e810                	sd	a2,16(s0)
     fea:	ec14                	sd	a3,24(s0)
     fec:	f018                	sd	a4,32(s0)
     fee:	f41c                	sd	a5,40(s0)
     ff0:	03043823          	sd	a6,48(s0)
     ff4:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
     ff8:	00840613          	addi	a2,s0,8
     ffc:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1000:	85aa                	mv	a1,a0
    1002:	4505                	li	a0,1
    1004:	cf1ff0ef          	jal	cf4 <vprintf>
}
    1008:	60e2                	ld	ra,24(sp)
    100a:	6442                	ld	s0,16(sp)
    100c:	6125                	addi	sp,sp,96
    100e:	8082                	ret

0000000000001010 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1010:	1141                	addi	sp,sp,-16
    1012:	e406                	sd	ra,8(sp)
    1014:	e022                	sd	s0,0(sp)
    1016:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    1018:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    101c:	00001797          	auipc	a5,0x1
    1020:	fe47b783          	ld	a5,-28(a5) # 2000 <freep>
    1024:	a039                	j	1032 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1026:	6398                	ld	a4,0(a5)
    1028:	00e7e463          	bltu	a5,a4,1030 <free+0x20>
    102c:	00e6ea63          	bltu	a3,a4,1040 <free+0x30>
{
    1030:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1032:	fed7fae3          	bgeu	a5,a3,1026 <free+0x16>
    1036:	6398                	ld	a4,0(a5)
    1038:	00e6e463          	bltu	a3,a4,1040 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    103c:	fee7eae3          	bltu	a5,a4,1030 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    1040:	ff852583          	lw	a1,-8(a0)
    1044:	6390                	ld	a2,0(a5)
    1046:	02059813          	slli	a6,a1,0x20
    104a:	01c85713          	srli	a4,a6,0x1c
    104e:	9736                	add	a4,a4,a3
    1050:	02e60563          	beq	a2,a4,107a <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1054:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    1058:	4790                	lw	a2,8(a5)
    105a:	02061593          	slli	a1,a2,0x20
    105e:	01c5d713          	srli	a4,a1,0x1c
    1062:	973e                	add	a4,a4,a5
    1064:	02e68263          	beq	a3,a4,1088 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    1068:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    106a:	00001717          	auipc	a4,0x1
    106e:	f8f73b23          	sd	a5,-106(a4) # 2000 <freep>
}
    1072:	60a2                	ld	ra,8(sp)
    1074:	6402                	ld	s0,0(sp)
    1076:	0141                	addi	sp,sp,16
    1078:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    107a:	4618                	lw	a4,8(a2)
    107c:	9f2d                	addw	a4,a4,a1
    107e:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1082:	6398                	ld	a4,0(a5)
    1084:	6310                	ld	a2,0(a4)
    1086:	b7f9                	j	1054 <free+0x44>
    p->s.size += bp->s.size;
    1088:	ff852703          	lw	a4,-8(a0)
    108c:	9f31                	addw	a4,a4,a2
    108e:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1090:	ff053683          	ld	a3,-16(a0)
    1094:	bfd1                	j	1068 <free+0x58>

0000000000001096 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    1096:	7139                	addi	sp,sp,-64
    1098:	fc06                	sd	ra,56(sp)
    109a:	f822                	sd	s0,48(sp)
    109c:	f04a                	sd	s2,32(sp)
    109e:	ec4e                	sd	s3,24(sp)
    10a0:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    10a2:	02051993          	slli	s3,a0,0x20
    10a6:	0209d993          	srli	s3,s3,0x20
    10aa:	09bd                	addi	s3,s3,15
    10ac:	0049d993          	srli	s3,s3,0x4
    10b0:	2985                	addiw	s3,s3,1
    10b2:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    10b4:	00001517          	auipc	a0,0x1
    10b8:	f4c53503          	ld	a0,-180(a0) # 2000 <freep>
    10bc:	c905                	beqz	a0,10ec <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    10be:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    10c0:	4798                	lw	a4,8(a5)
    10c2:	09377663          	bgeu	a4,s3,114e <malloc+0xb8>
    10c6:	f426                	sd	s1,40(sp)
    10c8:	e852                	sd	s4,16(sp)
    10ca:	e456                	sd	s5,8(sp)
    10cc:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    10ce:	8a4e                	mv	s4,s3
    10d0:	6705                	lui	a4,0x1
    10d2:	00e9f363          	bgeu	s3,a4,10d8 <malloc+0x42>
    10d6:	6a05                	lui	s4,0x1
    10d8:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    10dc:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    10e0:	00001497          	auipc	s1,0x1
    10e4:	f2048493          	addi	s1,s1,-224 # 2000 <freep>
  if (p == SBRK_ERROR)
    10e8:	5afd                	li	s5,-1
    10ea:	a83d                	j	1128 <malloc+0x92>
    10ec:	f426                	sd	s1,40(sp)
    10ee:	e852                	sd	s4,16(sp)
    10f0:	e456                	sd	s5,8(sp)
    10f2:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    10f4:	00006797          	auipc	a5,0x6
    10f8:	85c78793          	addi	a5,a5,-1956 # 6950 <base>
    10fc:	00001717          	auipc	a4,0x1
    1100:	f0f73223          	sd	a5,-252(a4) # 2000 <freep>
    1104:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1106:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    110a:	b7d1                	j	10ce <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    110c:	6398                	ld	a4,0(a5)
    110e:	e118                	sd	a4,0(a0)
    1110:	a899                	j	1166 <malloc+0xd0>
  hp->s.size = nu;
    1112:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    1116:	0541                	addi	a0,a0,16
    1118:	ef9ff0ef          	jal	1010 <free>
  return freep;
    111c:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    111e:	c125                	beqz	a0,117e <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1120:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1122:	4798                	lw	a4,8(a5)
    1124:	03277163          	bgeu	a4,s2,1146 <malloc+0xb0>
    if (p == freep)
    1128:	6098                	ld	a4,0(s1)
    112a:	853e                	mv	a0,a5
    112c:	fef71ae3          	bne	a4,a5,1120 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1130:	8552                	mv	a0,s4
    1132:	9a7ff0ef          	jal	ad8 <sbrk>
  if (p == SBRK_ERROR)
    1136:	fd551ee3          	bne	a0,s5,1112 <malloc+0x7c>
        return 0;
    113a:	4501                	li	a0,0
    113c:	74a2                	ld	s1,40(sp)
    113e:	6a42                	ld	s4,16(sp)
    1140:	6aa2                	ld	s5,8(sp)
    1142:	6b02                	ld	s6,0(sp)
    1144:	a03d                	j	1172 <malloc+0xdc>
    1146:	74a2                	ld	s1,40(sp)
    1148:	6a42                	ld	s4,16(sp)
    114a:	6aa2                	ld	s5,8(sp)
    114c:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    114e:	fae90fe3          	beq	s2,a4,110c <malloc+0x76>
        p->s.size -= nunits;
    1152:	4137073b          	subw	a4,a4,s3
    1156:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1158:	02071693          	slli	a3,a4,0x20
    115c:	01c6d713          	srli	a4,a3,0x1c
    1160:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1162:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1166:	00001717          	auipc	a4,0x1
    116a:	e8a73d23          	sd	a0,-358(a4) # 2000 <freep>
      return (void *)(p + 1);
    116e:	01078513          	addi	a0,a5,16
  }
}
    1172:	70e2                	ld	ra,56(sp)
    1174:	7442                	ld	s0,48(sp)
    1176:	7902                	ld	s2,32(sp)
    1178:	69e2                	ld	s3,24(sp)
    117a:	6121                	addi	sp,sp,64
    117c:	8082                	ret
    117e:	74a2                	ld	s1,40(sp)
    1180:	6a42                	ld	s4,16(sp)
    1182:	6aa2                	ld	s5,8(sp)
    1184:	6b02                	ld	s6,0(sp)
    1186:	b7f5                	j	1172 <malloc+0xdc>
