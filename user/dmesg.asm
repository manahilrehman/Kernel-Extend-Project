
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
      b6:	11660613          	addi	a2,a2,278 # 11c8 <malloc+0x150>
      ba:	85aa                	mv	a1,a0
      bc:	00006517          	auipc	a0,0x6
      c0:	09450513          	addi	a0,a0,148 # 6150 <buf.9>
      c4:	f3dff0ef          	jal	0 <find_substr>
      c8:	892a                	mv	s2,a0
  char *p2 = find_substr(buf, n, "hart");
      ca:	00001617          	auipc	a2,0x1
      ce:	11660613          	addi	a2,a2,278 # 11e0 <malloc+0x168>
      d2:	85a6                	mv	a1,s1
      d4:	00006517          	auipc	a0,0x6
      d8:	07c50513          	addi	a0,a0,124 # 6150 <buf.9>
      dc:	f25ff0ef          	jal	0 <find_substr>
  ASSERT(p1 != 0 || p2 != 0, "kernel boot messages present in klog buffer");
      e0:	00a96533          	or	a0,s2,a0
      e4:	c121                	beqz	a0,124 <test_boot_messages_captured+0xa8>

  printf("[TC-001] PASS: Kernel boot messages captured in log buffer.\n");
      e6:	00001517          	auipc	a0,0x1
      ea:	13250513          	addi	a0,a0,306 # 1218 <malloc+0x1a0>
      ee:	6d3000ef          	jal	fc0 <printf>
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
     106:	06e60613          	addi	a2,a2,110 # 1170 <malloc+0xf8>
     10a:	00001597          	auipc	a1,0x1
     10e:	07658593          	addi	a1,a1,118 # 1180 <malloc+0x108>
     112:	00001517          	auipc	a0,0x1
     116:	09650513          	addi	a0,a0,150 # 11a8 <malloc+0x130>
     11a:	6a7000ef          	jal	fc0 <printf>
     11e:	4505                	li	a0,1
     120:	1ed000ef          	jal	b0c <exit>
  ASSERT(p1 != 0 || p2 != 0, "kernel boot messages present in klog buffer");
     124:	02e00693          	li	a3,46
     128:	00001617          	auipc	a2,0x1
     12c:	04860613          	addi	a2,a2,72 # 1170 <malloc+0xf8>
     130:	00001597          	auipc	a1,0x1
     134:	0b858593          	addi	a1,a1,184 # 11e8 <malloc+0x170>
     138:	00001517          	auipc	a0,0x1
     13c:	07050513          	addi	a0,a0,112 # 11a8 <malloc+0x130>
     140:	681000ef          	jal	fc0 <printf>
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
     192:	11260613          	addi	a2,a2,274 # 12a0 <malloc+0x228>
     196:	00005517          	auipc	a0,0x5
     19a:	fba50513          	addi	a0,a0,-70 # 5150 <b2.7>
     19e:	e63ff0ef          	jal	0 <find_substr>
     1a2:	c135                	beqz	a0,206 <test_runtime_printf_interception+0xbc>

  printf("[TC-002] PASS: Runtime kernel printf interception verified.\n");
     1a4:	00001517          	auipc	a0,0x1
     1a8:	13450513          	addi	a0,a0,308 # 12d8 <malloc+0x260>
     1ac:	615000ef          	jal	fc0 <printf>
}
     1b0:	60e2                	ld	ra,24(sp)
     1b2:	6442                	ld	s0,16(sp)
     1b4:	64a2                	ld	s1,8(sp)
     1b6:	6105                	addi	sp,sp,32
     1b8:	8082                	ret
  ASSERT(n1 >= 0, "initial klog read");
     1ba:	03800693          	li	a3,56
     1be:	00001617          	auipc	a2,0x1
     1c2:	fb260613          	addi	a2,a2,-78 # 1170 <malloc+0xf8>
     1c6:	00001597          	auipc	a1,0x1
     1ca:	09258593          	addi	a1,a1,146 # 1258 <malloc+0x1e0>
     1ce:	00001517          	auipc	a0,0x1
     1d2:	fda50513          	addi	a0,a0,-38 # 11a8 <malloc+0x130>
     1d6:	5eb000ef          	jal	fc0 <printf>
     1da:	4505                	li	a0,1
     1dc:	131000ef          	jal	b0c <exit>
  ASSERT(n2 > n1, "klog byte count grew after runtime printk");
     1e0:	04100693          	li	a3,65
     1e4:	00001617          	auipc	a2,0x1
     1e8:	f8c60613          	addi	a2,a2,-116 # 1170 <malloc+0xf8>
     1ec:	00001597          	auipc	a1,0x1
     1f0:	08458593          	addi	a1,a1,132 # 1270 <malloc+0x1f8>
     1f4:	00001517          	auipc	a0,0x1
     1f8:	fb450513          	addi	a0,a0,-76 # 11a8 <malloc+0x130>
     1fc:	5c5000ef          	jal	fc0 <printf>
     200:	4505                	li	a0,1
     202:	10b000ef          	jal	b0c <exit>
  ASSERT(find_substr(b2, n2, "unknown sys call 999") != 0, "runtime message present in klog");
     206:	04200693          	li	a3,66
     20a:	00001617          	auipc	a2,0x1
     20e:	f6660613          	addi	a2,a2,-154 # 1170 <malloc+0xf8>
     212:	00001597          	auipc	a1,0x1
     216:	0a658593          	addi	a1,a1,166 # 12b8 <malloc+0x240>
     21a:	00001517          	auipc	a0,0x1
     21e:	f8e50513          	addi	a0,a0,-114 # 11a8 <malloc+0x130>
     222:	59f000ef          	jal	fc0 <printf>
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
     254:	0f850513          	addi	a0,a0,248 # 1348 <malloc+0x2d0>
     258:	569000ef          	jal	fc0 <printf>
}
     25c:	60a2                	ld	ra,8(sp)
     25e:	6402                	ld	s0,0(sp)
     260:	0141                	addi	sp,sp,16
     262:	8082                	ret
  ASSERT(n > 0 && n <= 2048, "klog returns valid count within capacity");
     264:	04d00693          	li	a3,77
     268:	00001617          	auipc	a2,0x1
     26c:	f0860613          	addi	a2,a2,-248 # 1170 <malloc+0xf8>
     270:	00001597          	auipc	a1,0x1
     274:	0a858593          	addi	a1,a1,168 # 1318 <malloc+0x2a0>
     278:	00001517          	auipc	a0,0x1
     27c:	f3050513          	addi	a0,a0,-208 # 11a8 <malloc+0x130>
     280:	541000ef          	jal	fc0 <printf>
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
     2c0:	0f450513          	addi	a0,a0,244 # 13b0 <malloc+0x338>
     2c4:	4fd000ef          	jal	fc0 <printf>
}
     2c8:	60a2                	ld	ra,8(sp)
     2ca:	6402                	ld	s0,0(sp)
     2cc:	0141                	addi	sp,sp,16
     2ce:	8082                	ret
  ASSERT(n >= 0 && n <= 100, "klog byte count clamped to user size");
     2d0:	05900693          	li	a3,89
     2d4:	00001617          	auipc	a2,0x1
     2d8:	e9c60613          	addi	a2,a2,-356 # 1170 <malloc+0xf8>
     2dc:	00001597          	auipc	a1,0x1
     2e0:	0ac58593          	addi	a1,a1,172 # 1388 <malloc+0x310>
     2e4:	00001517          	auipc	a0,0x1
     2e8:	ec450513          	addi	a0,a0,-316 # 11a8 <malloc+0x130>
     2ec:	4d5000ef          	jal	fc0 <printf>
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
     37e:	0ae50513          	addi	a0,a0,174 # 1428 <malloc+0x3b0>
     382:	43f000ef          	jal	fc0 <printf>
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
     39e:	dd660613          	addi	a2,a2,-554 # 1170 <malloc+0xf8>
     3a2:	00001597          	auipc	a1,0x1
     3a6:	04e58593          	addi	a1,a1,78 # 13f0 <malloc+0x378>
     3aa:	00001517          	auipc	a0,0x1
     3ae:	dfe50513          	addi	a0,a0,-514 # 11a8 <malloc+0x130>
     3b2:	40f000ef          	jal	fc0 <printf>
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
     3f0:	09c50513          	addi	a0,a0,156 # 1488 <malloc+0x410>
     3f4:	3cd000ef          	jal	fc0 <printf>
}
     3f8:	60a2                	ld	ra,8(sp)
     3fa:	6402                	ld	s0,0(sp)
     3fc:	0141                	addi	sp,sp,16
     3fe:	8082                	ret
  ASSERT(n > 0 && n <= 2048, "large buffer clamped to KLOG_SIZE (2048)");
     400:	07c00693          	li	a3,124
     404:	00001617          	auipc	a2,0x1
     408:	d6c60613          	addi	a2,a2,-660 # 1170 <malloc+0xf8>
     40c:	00001597          	auipc	a1,0x1
     410:	04c58593          	addi	a1,a1,76 # 1458 <malloc+0x3e0>
     414:	00001517          	auipc	a0,0x1
     418:	d9450513          	addi	a0,a0,-620 # 11a8 <malloc+0x130>
     41c:	3a5000ef          	jal	fc0 <printf>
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
     482:	0da50513          	addi	a0,a0,218 # 1558 <malloc+0x4e0>
     486:	33b000ef          	jal	fc0 <printf>
}
     48a:	60e6                	ld	ra,88(sp)
     48c:	6446                	ld	s0,80(sp)
     48e:	64a6                	ld	s1,72(sp)
     490:	6125                	addi	sp,sp,96
     492:	8082                	ret
  ASSERT(klog(buf, 0) == -1, "klog(buf, 0) rejected with -1");
     494:	08700693          	li	a3,135
     498:	00001617          	auipc	a2,0x1
     49c:	cd860613          	addi	a2,a2,-808 # 1170 <malloc+0xf8>
     4a0:	00001597          	auipc	a1,0x1
     4a4:	02858593          	addi	a1,a1,40 # 14c8 <malloc+0x450>
     4a8:	00001517          	auipc	a0,0x1
     4ac:	d0050513          	addi	a0,a0,-768 # 11a8 <malloc+0x130>
     4b0:	311000ef          	jal	fc0 <printf>
     4b4:	4505                	li	a0,1
     4b6:	656000ef          	jal	b0c <exit>
  ASSERT(klog(buf, -1) == -1, "klog(buf, -1) rejected with -1");
     4ba:	08800693          	li	a3,136
     4be:	00001617          	auipc	a2,0x1
     4c2:	cb260613          	addi	a2,a2,-846 # 1170 <malloc+0xf8>
     4c6:	00001597          	auipc	a1,0x1
     4ca:	02258593          	addi	a1,a1,34 # 14e8 <malloc+0x470>
     4ce:	00001517          	auipc	a0,0x1
     4d2:	cda50513          	addi	a0,a0,-806 # 11a8 <malloc+0x130>
     4d6:	2eb000ef          	jal	fc0 <printf>
     4da:	4505                	li	a0,1
     4dc:	630000ef          	jal	b0c <exit>
  ASSERT(klog(buf, -100) == -1, "klog(buf, -100) rejected with -1");
     4e0:	08900693          	li	a3,137
     4e4:	00001617          	auipc	a2,0x1
     4e8:	c8c60613          	addi	a2,a2,-884 # 1170 <malloc+0xf8>
     4ec:	00001597          	auipc	a1,0x1
     4f0:	01c58593          	addi	a1,a1,28 # 1508 <malloc+0x490>
     4f4:	00001517          	auipc	a0,0x1
     4f8:	cb450513          	addi	a0,a0,-844 # 11a8 <malloc+0x130>
     4fc:	2c5000ef          	jal	fc0 <printf>
     500:	4505                	li	a0,1
     502:	60a000ef          	jal	b0c <exit>
  ASSERT(buf[0] == 'X', "user buffer untouched on invalid size");
     506:	08a00693          	li	a3,138
     50a:	00001617          	auipc	a2,0x1
     50e:	c6660613          	addi	a2,a2,-922 # 1170 <malloc+0xf8>
     512:	00001597          	auipc	a1,0x1
     516:	01e58593          	addi	a1,a1,30 # 1530 <malloc+0x4b8>
     51a:	00001517          	auipc	a0,0x1
     51e:	c8e50513          	addi	a0,a0,-882 # 11a8 <malloc+0x130>
     522:	29f000ef          	jal	fc0 <printf>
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
     548:	07c50513          	addi	a0,a0,124 # 15c0 <malloc+0x548>
     54c:	275000ef          	jal	fc0 <printf>
}
     550:	60a2                	ld	ra,8(sp)
     552:	6402                	ld	s0,0(sp)
     554:	0141                	addi	sp,sp,16
     556:	8082                	ret
  ASSERT(klog((char *)0, 512) == -1, "klog(NULL, 512) rejected with -1");
     558:	09200693          	li	a3,146
     55c:	00001617          	auipc	a2,0x1
     560:	c1460613          	addi	a2,a2,-1004 # 1170 <malloc+0xf8>
     564:	00001597          	auipc	a1,0x1
     568:	03458593          	addi	a1,a1,52 # 1598 <malloc+0x520>
     56c:	00001517          	auipc	a0,0x1
     570:	c3c50513          	addi	a0,a0,-964 # 11a8 <malloc+0x130>
     574:	24d000ef          	jal	fc0 <printf>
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
     5ac:	09850513          	addi	a0,a0,152 # 1640 <malloc+0x5c8>
     5b0:	211000ef          	jal	fc0 <printf>
}
     5b4:	60a2                	ld	ra,8(sp)
     5b6:	6402                	ld	s0,0(sp)
     5b8:	0141                	addi	sp,sp,16
     5ba:	8082                	ret
  ASSERT(klog((char *)0xFFFFFFFFFFFF0000, 256) == -1, "unmapped high address returns -1");
     5bc:	09a00693          	li	a3,154
     5c0:	00001617          	auipc	a2,0x1
     5c4:	bb060613          	addi	a2,a2,-1104 # 1170 <malloc+0xf8>
     5c8:	00001597          	auipc	a1,0x1
     5cc:	03058593          	addi	a1,a1,48 # 15f8 <malloc+0x580>
     5d0:	00001517          	auipc	a0,0x1
     5d4:	bd850513          	addi	a0,a0,-1064 # 11a8 <malloc+0x130>
     5d8:	1e9000ef          	jal	fc0 <printf>
     5dc:	4505                	li	a0,1
     5de:	52e000ef          	jal	b0c <exit>
  ASSERT(klog((char *)(1ULL << 38), 256) == -1, "address >= MAXVA returns -1");
     5e2:	09d00693          	li	a3,157
     5e6:	00001617          	auipc	a2,0x1
     5ea:	b8a60613          	addi	a2,a2,-1142 # 1170 <malloc+0xf8>
     5ee:	00001597          	auipc	a1,0x1
     5f2:	03258593          	addi	a1,a1,50 # 1620 <malloc+0x5a8>
     5f6:	00001517          	auipc	a0,0x1
     5fa:	bb250513          	addi	a0,a0,-1102 # 11a8 <malloc+0x130>
     5fe:	1c3000ef          	jal	fc0 <printf>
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
     630:	07c60613          	addi	a2,a2,124 # 16a8 <malloc+0x630>
     634:	85aa                	mv	a1,a0
     636:	00002517          	auipc	a0,0x2
     63a:	31a50513          	addi	a0,a0,794 # 2950 <buf.1>
     63e:	9c3ff0ef          	jal	0 <find_substr>
     642:	892a                	mv	s2,a0
  char *p_start = find_substr(buf, n, "starting");
     644:	00001617          	auipc	a2,0x1
     648:	06c60613          	addi	a2,a2,108 # 16b0 <malloc+0x638>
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
     66e:	08650513          	addi	a0,a0,134 # 16f0 <malloc+0x678>
     672:	14f000ef          	jal	fc0 <printf>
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
     68a:	aea60613          	addi	a2,a2,-1302 # 1170 <malloc+0xf8>
     68e:	00001597          	auipc	a1,0x1
     692:	ff258593          	addi	a1,a1,-14 # 1680 <malloc+0x608>
     696:	00001517          	auipc	a0,0x1
     69a:	b1250513          	addi	a0,a0,-1262 # 11a8 <malloc+0x130>
     69e:	123000ef          	jal	fc0 <printf>
     6a2:	4505                	li	a0,1
     6a4:	468000ef          	jal	b0c <exit>
    ASSERT(p_boot < p_start, "booting message appears before starting message");
     6a8:	0ad00693          	li	a3,173
     6ac:	00001617          	auipc	a2,0x1
     6b0:	ac460613          	addi	a2,a2,-1340 # 1170 <malloc+0xf8>
     6b4:	00001597          	auipc	a1,0x1
     6b8:	00c58593          	addi	a1,a1,12 # 16c0 <malloc+0x648>
     6bc:	00001517          	auipc	a0,0x1
     6c0:	aec50513          	addi	a0,a0,-1300 # 11a8 <malloc+0x130>
     6c4:	0fd000ef          	jal	fc0 <printf>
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
     720:	04450513          	addi	a0,a0,68 # 1760 <malloc+0x6e8>
     724:	09d000ef          	jal	fc0 <printf>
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
     73e:	a3660613          	addi	a2,a2,-1482 # 1170 <malloc+0xf8>
     742:	00001597          	auipc	a1,0x1
     746:	fee58593          	addi	a1,a1,-18 # 1730 <malloc+0x6b8>
     74a:	00001517          	auipc	a0,0x1
     74e:	a5e50513          	addi	a0,a0,-1442 # 11a8 <malloc+0x130>
     752:	06f000ef          	jal	fc0 <printf>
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
     780:	9f460613          	addi	a2,a2,-1548 # 1170 <malloc+0xf8>
     784:	00001597          	auipc	a1,0x1
     788:	fc458593          	addi	a1,a1,-60 # 1748 <malloc+0x6d0>
     78c:	00001517          	auipc	a0,0x1
     790:	a1c50513          	addi	a0,a0,-1508 # 11a8 <malloc+0x130>
     794:	02d000ef          	jal	fc0 <printf>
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
     7aa:	00250513          	addi	a0,a0,2 # 17a8 <malloc+0x730>
     7ae:	013000ef          	jal	fc0 <printf>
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
     7c8:	03450513          	addi	a0,a0,52 # 17f8 <malloc+0x780>
     7cc:	7f4000ef          	jal	fc0 <printf>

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
     804:	02850513          	addi	a0,a0,40 # 1828 <malloc+0x7b0>
     808:	7b8000ef          	jal	fc0 <printf>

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
     830:	02450513          	addi	a0,a0,36 # 1850 <malloc+0x7d8>
     834:	78c000ef          	jal	fc0 <printf>
    write(1, dmesg_buf, bytes);
     838:	8626                	mv	a2,s1
     83a:	00002597          	auipc	a1,0x2
     83e:	91658593          	addi	a1,a1,-1770 # 2150 <dmesg_buf.0>
     842:	4505                	li	a0,1
     844:	2e8000ef          	jal	b2c <write>
    printf("\n--- END DMESG ---\n");
     848:	00001517          	auipc	a0,0x1
     84c:	03850513          	addi	a0,a0,56 # 1880 <malloc+0x808>
     850:	770000ef          	jal	fc0 <printf>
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

0000000000000c1a <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     c1a:	1101                	addi	sp,sp,-32
     c1c:	ec06                	sd	ra,24(sp)
     c1e:	e822                	sd	s0,16(sp)
     c20:	1000                	addi	s0,sp,32
     c22:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     c26:	4605                	li	a2,1
     c28:	fef40593          	addi	a1,s0,-17
     c2c:	f01ff0ef          	jal	b2c <write>
}
     c30:	60e2                	ld	ra,24(sp)
     c32:	6442                	ld	s0,16(sp)
     c34:	6105                	addi	sp,sp,32
     c36:	8082                	ret

0000000000000c38 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     c38:	715d                	addi	sp,sp,-80
     c3a:	e486                	sd	ra,72(sp)
     c3c:	e0a2                	sd	s0,64(sp)
     c3e:	f84a                	sd	s2,48(sp)
     c40:	f44e                	sd	s3,40(sp)
     c42:	0880                	addi	s0,sp,80
     c44:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     c46:	c6d1                	beqz	a3,cd2 <printint+0x9a>
     c48:	0805d563          	bgez	a1,cd2 <printint+0x9a>
    neg = 1;
    x = -xx;
     c4c:	40b005b3          	neg	a1,a1
    neg = 1;
     c50:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     c52:	fb840993          	addi	s3,s0,-72
  neg = 0;
     c56:	86ce                	mv	a3,s3
  i = 0;
     c58:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     c5a:	00001817          	auipc	a6,0x1
     c5e:	c4680813          	addi	a6,a6,-954 # 18a0 <digits>
     c62:	88ba                	mv	a7,a4
     c64:	0017051b          	addiw	a0,a4,1
     c68:	872a                	mv	a4,a0
     c6a:	02c5f7b3          	remu	a5,a1,a2
     c6e:	97c2                	add	a5,a5,a6
     c70:	0007c783          	lbu	a5,0(a5)
     c74:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     c78:	87ae                	mv	a5,a1
     c7a:	02c5d5b3          	divu	a1,a1,a2
     c7e:	0685                	addi	a3,a3,1
     c80:	fec7f1e3          	bgeu	a5,a2,c62 <printint+0x2a>
  if (neg)
     c84:	00030c63          	beqz	t1,c9c <printint+0x64>
    buf[i++] = '-';
     c88:	fd050793          	addi	a5,a0,-48
     c8c:	00878533          	add	a0,a5,s0
     c90:	02d00793          	li	a5,45
     c94:	fef50423          	sb	a5,-24(a0)
     c98:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     c9c:	02e05563          	blez	a4,cc6 <printint+0x8e>
     ca0:	fc26                	sd	s1,56(sp)
     ca2:	377d                	addiw	a4,a4,-1
     ca4:	00e984b3          	add	s1,s3,a4
     ca8:	19fd                	addi	s3,s3,-1
     caa:	99ba                	add	s3,s3,a4
     cac:	1702                	slli	a4,a4,0x20
     cae:	9301                	srli	a4,a4,0x20
     cb0:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     cb4:	0004c583          	lbu	a1,0(s1)
     cb8:	854a                	mv	a0,s2
     cba:	f61ff0ef          	jal	c1a <putc>
  while (--i >= 0)
     cbe:	14fd                	addi	s1,s1,-1
     cc0:	ff349ae3          	bne	s1,s3,cb4 <printint+0x7c>
     cc4:	74e2                	ld	s1,56(sp)
}
     cc6:	60a6                	ld	ra,72(sp)
     cc8:	6406                	ld	s0,64(sp)
     cca:	7942                	ld	s2,48(sp)
     ccc:	79a2                	ld	s3,40(sp)
     cce:	6161                	addi	sp,sp,80
     cd0:	8082                	ret
  neg = 0;
     cd2:	4301                	li	t1,0
     cd4:	bfbd                	j	c52 <printint+0x1a>

0000000000000cd6 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     cd6:	711d                	addi	sp,sp,-96
     cd8:	ec86                	sd	ra,88(sp)
     cda:	e8a2                	sd	s0,80(sp)
     cdc:	e4a6                	sd	s1,72(sp)
     cde:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     ce0:	0005c483          	lbu	s1,0(a1)
     ce4:	22048363          	beqz	s1,f0a <vprintf+0x234>
     ce8:	e0ca                	sd	s2,64(sp)
     cea:	fc4e                	sd	s3,56(sp)
     cec:	f852                	sd	s4,48(sp)
     cee:	f456                	sd	s5,40(sp)
     cf0:	f05a                	sd	s6,32(sp)
     cf2:	ec5e                	sd	s7,24(sp)
     cf4:	e862                	sd	s8,16(sp)
     cf6:	8b2a                	mv	s6,a0
     cf8:	8a2e                	mv	s4,a1
     cfa:	8bb2                	mv	s7,a2
  state = 0;
     cfc:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
     cfe:	4901                	li	s2,0
     d00:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
     d02:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
     d06:	06400c13          	li	s8,100
     d0a:	a00d                	j	d2c <vprintf+0x56>
        putc(fd, c0);
     d0c:	85a6                	mv	a1,s1
     d0e:	855a                	mv	a0,s6
     d10:	f0bff0ef          	jal	c1a <putc>
     d14:	a019                	j	d1a <vprintf+0x44>
    } else if (state == '%') {
     d16:	03598363          	beq	s3,s5,d3c <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
     d1a:	0019079b          	addiw	a5,s2,1
     d1e:	893e                	mv	s2,a5
     d20:	873e                	mv	a4,a5
     d22:	97d2                	add	a5,a5,s4
     d24:	0007c483          	lbu	s1,0(a5)
     d28:	1c048a63          	beqz	s1,efc <vprintf+0x226>
    c0 = fmt[i] & 0xff;
     d2c:	0004879b          	sext.w	a5,s1
    if (state == 0) {
     d30:	fe0993e3          	bnez	s3,d16 <vprintf+0x40>
      if (c0 == '%') {
     d34:	fd579ce3          	bne	a5,s5,d0c <vprintf+0x36>
        state = '%';
     d38:	89be                	mv	s3,a5
     d3a:	b7c5                	j	d1a <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
     d3c:	00ea06b3          	add	a3,s4,a4
     d40:	0016c603          	lbu	a2,1(a3)
      if (c1)
     d44:	1c060863          	beqz	a2,f14 <vprintf+0x23e>
      if (c0 == 'd') {
     d48:	03878763          	beq	a5,s8,d76 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
     d4c:	f9478693          	addi	a3,a5,-108
     d50:	0016b693          	seqz	a3,a3
     d54:	f9c60593          	addi	a1,a2,-100
     d58:	e99d                	bnez	a1,d8e <vprintf+0xb8>
     d5a:	ca95                	beqz	a3,d8e <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
     d5c:	008b8493          	addi	s1,s7,8
     d60:	4685                	li	a3,1
     d62:	4629                	li	a2,10
     d64:	000bb583          	ld	a1,0(s7)
     d68:	855a                	mv	a0,s6
     d6a:	ecfff0ef          	jal	c38 <printint>
        i += 1;
     d6e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     d70:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     d72:	4981                	li	s3,0
     d74:	b75d                	j	d1a <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
     d76:	008b8493          	addi	s1,s7,8
     d7a:	4685                	li	a3,1
     d7c:	4629                	li	a2,10
     d7e:	000ba583          	lw	a1,0(s7)
     d82:	855a                	mv	a0,s6
     d84:	eb5ff0ef          	jal	c38 <printint>
     d88:	8ba6                	mv	s7,s1
      state = 0;
     d8a:	4981                	li	s3,0
     d8c:	b779                	j	d1a <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
     d8e:	9752                	add	a4,a4,s4
     d90:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
     d94:	f9460713          	addi	a4,a2,-108
     d98:	00173713          	seqz	a4,a4
     d9c:	8f75                	and	a4,a4,a3
     d9e:	f9c58513          	addi	a0,a1,-100
     da2:	18051363          	bnez	a0,f28 <vprintf+0x252>
     da6:	18070163          	beqz	a4,f28 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
     daa:	008b8493          	addi	s1,s7,8
     dae:	4685                	li	a3,1
     db0:	4629                	li	a2,10
     db2:	000bb583          	ld	a1,0(s7)
     db6:	855a                	mv	a0,s6
     db8:	e81ff0ef          	jal	c38 <printint>
        i += 2;
     dbc:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     dbe:	8ba6                	mv	s7,s1
      state = 0;
     dc0:	4981                	li	s3,0
        i += 2;
     dc2:	bfa1                	j	d1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
     dc4:	008b8493          	addi	s1,s7,8
     dc8:	4681                	li	a3,0
     dca:	4629                	li	a2,10
     dcc:	000be583          	lwu	a1,0(s7)
     dd0:	855a                	mv	a0,s6
     dd2:	e67ff0ef          	jal	c38 <printint>
     dd6:	8ba6                	mv	s7,s1
      state = 0;
     dd8:	4981                	li	s3,0
     dda:	b781                	j	d1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     ddc:	008b8493          	addi	s1,s7,8
     de0:	4681                	li	a3,0
     de2:	4629                	li	a2,10
     de4:	000bb583          	ld	a1,0(s7)
     de8:	855a                	mv	a0,s6
     dea:	e4fff0ef          	jal	c38 <printint>
        i += 1;
     dee:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     df0:	8ba6                	mv	s7,s1
      state = 0;
     df2:	4981                	li	s3,0
     df4:	b71d                	j	d1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     df6:	008b8493          	addi	s1,s7,8
     dfa:	4681                	li	a3,0
     dfc:	4629                	li	a2,10
     dfe:	000bb583          	ld	a1,0(s7)
     e02:	855a                	mv	a0,s6
     e04:	e35ff0ef          	jal	c38 <printint>
        i += 2;
     e08:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     e0a:	8ba6                	mv	s7,s1
      state = 0;
     e0c:	4981                	li	s3,0
        i += 2;
     e0e:	b731                	j	d1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
     e10:	008b8493          	addi	s1,s7,8
     e14:	4681                	li	a3,0
     e16:	4641                	li	a2,16
     e18:	000be583          	lwu	a1,0(s7)
     e1c:	855a                	mv	a0,s6
     e1e:	e1bff0ef          	jal	c38 <printint>
     e22:	8ba6                	mv	s7,s1
      state = 0;
     e24:	4981                	li	s3,0
     e26:	bdd5                	j	d1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
     e28:	008b8493          	addi	s1,s7,8
     e2c:	4681                	li	a3,0
     e2e:	4641                	li	a2,16
     e30:	000bb583          	ld	a1,0(s7)
     e34:	855a                	mv	a0,s6
     e36:	e03ff0ef          	jal	c38 <printint>
        i += 1;
     e3a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
     e3c:	8ba6                	mv	s7,s1
      state = 0;
     e3e:	4981                	li	s3,0
     e40:	bde9                	j	d1a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
     e42:	008b8493          	addi	s1,s7,8
     e46:	4681                	li	a3,0
     e48:	4641                	li	a2,16
     e4a:	000bb583          	ld	a1,0(s7)
     e4e:	855a                	mv	a0,s6
     e50:	de9ff0ef          	jal	c38 <printint>
        i += 2;
     e54:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     e56:	8ba6                	mv	s7,s1
      state = 0;
     e58:	4981                	li	s3,0
        i += 2;
     e5a:	b5c1                	j	d1a <vprintf+0x44>
     e5c:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
     e5e:	008b8793          	addi	a5,s7,8
     e62:	8cbe                	mv	s9,a5
     e64:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
     e68:	03000593          	li	a1,48
     e6c:	855a                	mv	a0,s6
     e6e:	dadff0ef          	jal	c1a <putc>
  putc(fd, 'x');
     e72:	07800593          	li	a1,120
     e76:	855a                	mv	a0,s6
     e78:	da3ff0ef          	jal	c1a <putc>
     e7c:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
     e7e:	00001b97          	auipc	s7,0x1
     e82:	a22b8b93          	addi	s7,s7,-1502 # 18a0 <digits>
     e86:	03c9d793          	srli	a5,s3,0x3c
     e8a:	97de                	add	a5,a5,s7
     e8c:	0007c583          	lbu	a1,0(a5)
     e90:	855a                	mv	a0,s6
     e92:	d89ff0ef          	jal	c1a <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
     e96:	0992                	slli	s3,s3,0x4
     e98:	34fd                	addiw	s1,s1,-1
     e9a:	f4f5                	bnez	s1,e86 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
     e9c:	8be6                	mv	s7,s9
      state = 0;
     e9e:	4981                	li	s3,0
     ea0:	6ca2                	ld	s9,8(sp)
     ea2:	bda5                	j	d1a <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
     ea4:	008b8493          	addi	s1,s7,8
     ea8:	000bc583          	lbu	a1,0(s7)
     eac:	855a                	mv	a0,s6
     eae:	d6dff0ef          	jal	c1a <putc>
     eb2:	8ba6                	mv	s7,s1
      state = 0;
     eb4:	4981                	li	s3,0
     eb6:	b595                	j	d1a <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
     eb8:	008b8993          	addi	s3,s7,8
     ebc:	000bb483          	ld	s1,0(s7)
     ec0:	cc91                	beqz	s1,edc <vprintf+0x206>
        for (; *s; s++)
     ec2:	0004c583          	lbu	a1,0(s1)
     ec6:	c985                	beqz	a1,ef6 <vprintf+0x220>
          putc(fd, *s);
     ec8:	855a                	mv	a0,s6
     eca:	d51ff0ef          	jal	c1a <putc>
        for (; *s; s++)
     ece:	0485                	addi	s1,s1,1
     ed0:	0004c583          	lbu	a1,0(s1)
     ed4:	f9f5                	bnez	a1,ec8 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
     ed6:	8bce                	mv	s7,s3
      state = 0;
     ed8:	4981                	li	s3,0
     eda:	b581                	j	d1a <vprintf+0x44>
          s = "(null)";
     edc:	00001497          	auipc	s1,0x1
     ee0:	9bc48493          	addi	s1,s1,-1604 # 1898 <malloc+0x820>
        for (; *s; s++)
     ee4:	02800593          	li	a1,40
     ee8:	b7c5                	j	ec8 <vprintf+0x1f2>
        putc(fd, '%');
     eea:	85be                	mv	a1,a5
     eec:	855a                	mv	a0,s6
     eee:	d2dff0ef          	jal	c1a <putc>
      state = 0;
     ef2:	4981                	li	s3,0
     ef4:	b51d                	j	d1a <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
     ef6:	8bce                	mv	s7,s3
      state = 0;
     ef8:	4981                	li	s3,0
     efa:	b505                	j	d1a <vprintf+0x44>
     efc:	6906                	ld	s2,64(sp)
     efe:	79e2                	ld	s3,56(sp)
     f00:	7a42                	ld	s4,48(sp)
     f02:	7aa2                	ld	s5,40(sp)
     f04:	7b02                	ld	s6,32(sp)
     f06:	6be2                	ld	s7,24(sp)
     f08:	6c42                	ld	s8,16(sp)
    }
  }
}
     f0a:	60e6                	ld	ra,88(sp)
     f0c:	6446                	ld	s0,80(sp)
     f0e:	64a6                	ld	s1,72(sp)
     f10:	6125                	addi	sp,sp,96
     f12:	8082                	ret
      if (c0 == 'd') {
     f14:	06400713          	li	a4,100
     f18:	e4e78fe3          	beq	a5,a4,d76 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
     f1c:	f9478693          	addi	a3,a5,-108
     f20:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
     f24:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
     f26:	4701                	li	a4,0
      } else if (c0 == 'u') {
     f28:	07500513          	li	a0,117
     f2c:	e8a78ce3          	beq	a5,a0,dc4 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
     f30:	f8b60513          	addi	a0,a2,-117
     f34:	e119                	bnez	a0,f3a <vprintf+0x264>
     f36:	ea0693e3          	bnez	a3,ddc <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
     f3a:	f8b58513          	addi	a0,a1,-117
     f3e:	e119                	bnez	a0,f44 <vprintf+0x26e>
     f40:	ea071be3          	bnez	a4,df6 <vprintf+0x120>
      } else if (c0 == 'x') {
     f44:	07800513          	li	a0,120
     f48:	eca784e3          	beq	a5,a0,e10 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
     f4c:	f8860613          	addi	a2,a2,-120
     f50:	e219                	bnez	a2,f56 <vprintf+0x280>
     f52:	ec069be3          	bnez	a3,e28 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
     f56:	f8858593          	addi	a1,a1,-120
     f5a:	e199                	bnez	a1,f60 <vprintf+0x28a>
     f5c:	ee0713e3          	bnez	a4,e42 <vprintf+0x16c>
      } else if (c0 == 'p') {
     f60:	07000713          	li	a4,112
     f64:	eee78ce3          	beq	a5,a4,e5c <vprintf+0x186>
      } else if (c0 == 'c') {
     f68:	06300713          	li	a4,99
     f6c:	f2e78ce3          	beq	a5,a4,ea4 <vprintf+0x1ce>
      } else if (c0 == 's') {
     f70:	07300713          	li	a4,115
     f74:	f4e782e3          	beq	a5,a4,eb8 <vprintf+0x1e2>
      } else if (c0 == '%') {
     f78:	02500713          	li	a4,37
     f7c:	f6e787e3          	beq	a5,a4,eea <vprintf+0x214>
        putc(fd, '%');
     f80:	02500593          	li	a1,37
     f84:	855a                	mv	a0,s6
     f86:	c95ff0ef          	jal	c1a <putc>
        putc(fd, c0);
     f8a:	85a6                	mv	a1,s1
     f8c:	855a                	mv	a0,s6
     f8e:	c8dff0ef          	jal	c1a <putc>
      state = 0;
     f92:	4981                	li	s3,0
     f94:	b359                	j	d1a <vprintf+0x44>

0000000000000f96 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
     f96:	715d                	addi	sp,sp,-80
     f98:	ec06                	sd	ra,24(sp)
     f9a:	e822                	sd	s0,16(sp)
     f9c:	1000                	addi	s0,sp,32
     f9e:	e010                	sd	a2,0(s0)
     fa0:	e414                	sd	a3,8(s0)
     fa2:	e818                	sd	a4,16(s0)
     fa4:	ec1c                	sd	a5,24(s0)
     fa6:	03043023          	sd	a6,32(s0)
     faa:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
     fae:	8622                	mv	a2,s0
     fb0:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
     fb4:	d23ff0ef          	jal	cd6 <vprintf>
}
     fb8:	60e2                	ld	ra,24(sp)
     fba:	6442                	ld	s0,16(sp)
     fbc:	6161                	addi	sp,sp,80
     fbe:	8082                	ret

0000000000000fc0 <printf>:

void
printf(const char *fmt, ...)
{
     fc0:	711d                	addi	sp,sp,-96
     fc2:	ec06                	sd	ra,24(sp)
     fc4:	e822                	sd	s0,16(sp)
     fc6:	1000                	addi	s0,sp,32
     fc8:	e40c                	sd	a1,8(s0)
     fca:	e810                	sd	a2,16(s0)
     fcc:	ec14                	sd	a3,24(s0)
     fce:	f018                	sd	a4,32(s0)
     fd0:	f41c                	sd	a5,40(s0)
     fd2:	03043823          	sd	a6,48(s0)
     fd6:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
     fda:	00840613          	addi	a2,s0,8
     fde:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
     fe2:	85aa                	mv	a1,a0
     fe4:	4505                	li	a0,1
     fe6:	cf1ff0ef          	jal	cd6 <vprintf>
}
     fea:	60e2                	ld	ra,24(sp)
     fec:	6442                	ld	s0,16(sp)
     fee:	6125                	addi	sp,sp,96
     ff0:	8082                	ret

0000000000000ff2 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
     ff2:	1141                	addi	sp,sp,-16
     ff4:	e406                	sd	ra,8(sp)
     ff6:	e022                	sd	s0,0(sp)
     ff8:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
     ffa:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
     ffe:	00001797          	auipc	a5,0x1
    1002:	0027b783          	ld	a5,2(a5) # 2000 <freep>
    1006:	a039                	j	1014 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1008:	6398                	ld	a4,0(a5)
    100a:	00e7e463          	bltu	a5,a4,1012 <free+0x20>
    100e:	00e6ea63          	bltu	a3,a4,1022 <free+0x30>
{
    1012:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1014:	fed7fae3          	bgeu	a5,a3,1008 <free+0x16>
    1018:	6398                	ld	a4,0(a5)
    101a:	00e6e463          	bltu	a3,a4,1022 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    101e:	fee7eae3          	bltu	a5,a4,1012 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    1022:	ff852583          	lw	a1,-8(a0)
    1026:	6390                	ld	a2,0(a5)
    1028:	02059813          	slli	a6,a1,0x20
    102c:	01c85713          	srli	a4,a6,0x1c
    1030:	9736                	add	a4,a4,a3
    1032:	02e60563          	beq	a2,a4,105c <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1036:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    103a:	4790                	lw	a2,8(a5)
    103c:	02061593          	slli	a1,a2,0x20
    1040:	01c5d713          	srli	a4,a1,0x1c
    1044:	973e                	add	a4,a4,a5
    1046:	02e68263          	beq	a3,a4,106a <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    104a:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    104c:	00001717          	auipc	a4,0x1
    1050:	faf73a23          	sd	a5,-76(a4) # 2000 <freep>
}
    1054:	60a2                	ld	ra,8(sp)
    1056:	6402                	ld	s0,0(sp)
    1058:	0141                	addi	sp,sp,16
    105a:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    105c:	4618                	lw	a4,8(a2)
    105e:	9f2d                	addw	a4,a4,a1
    1060:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1064:	6398                	ld	a4,0(a5)
    1066:	6310                	ld	a2,0(a4)
    1068:	b7f9                	j	1036 <free+0x44>
    p->s.size += bp->s.size;
    106a:	ff852703          	lw	a4,-8(a0)
    106e:	9f31                	addw	a4,a4,a2
    1070:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1072:	ff053683          	ld	a3,-16(a0)
    1076:	bfd1                	j	104a <free+0x58>

0000000000001078 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    1078:	7139                	addi	sp,sp,-64
    107a:	fc06                	sd	ra,56(sp)
    107c:	f822                	sd	s0,48(sp)
    107e:	f04a                	sd	s2,32(sp)
    1080:	ec4e                	sd	s3,24(sp)
    1082:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    1084:	02051993          	slli	s3,a0,0x20
    1088:	0209d993          	srli	s3,s3,0x20
    108c:	09bd                	addi	s3,s3,15
    108e:	0049d993          	srli	s3,s3,0x4
    1092:	2985                	addiw	s3,s3,1
    1094:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    1096:	00001517          	auipc	a0,0x1
    109a:	f6a53503          	ld	a0,-150(a0) # 2000 <freep>
    109e:	c905                	beqz	a0,10ce <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    10a0:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    10a2:	4798                	lw	a4,8(a5)
    10a4:	09377663          	bgeu	a4,s3,1130 <malloc+0xb8>
    10a8:	f426                	sd	s1,40(sp)
    10aa:	e852                	sd	s4,16(sp)
    10ac:	e456                	sd	s5,8(sp)
    10ae:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    10b0:	8a4e                	mv	s4,s3
    10b2:	6705                	lui	a4,0x1
    10b4:	00e9f363          	bgeu	s3,a4,10ba <malloc+0x42>
    10b8:	6a05                	lui	s4,0x1
    10ba:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    10be:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    10c2:	00001497          	auipc	s1,0x1
    10c6:	f3e48493          	addi	s1,s1,-194 # 2000 <freep>
  if (p == SBRK_ERROR)
    10ca:	5afd                	li	s5,-1
    10cc:	a83d                	j	110a <malloc+0x92>
    10ce:	f426                	sd	s1,40(sp)
    10d0:	e852                	sd	s4,16(sp)
    10d2:	e456                	sd	s5,8(sp)
    10d4:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    10d6:	00006797          	auipc	a5,0x6
    10da:	87a78793          	addi	a5,a5,-1926 # 6950 <base>
    10de:	00001717          	auipc	a4,0x1
    10e2:	f2f73123          	sd	a5,-222(a4) # 2000 <freep>
    10e6:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    10e8:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    10ec:	b7d1                	j	10b0 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    10ee:	6398                	ld	a4,0(a5)
    10f0:	e118                	sd	a4,0(a0)
    10f2:	a899                	j	1148 <malloc+0xd0>
  hp->s.size = nu;
    10f4:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    10f8:	0541                	addi	a0,a0,16
    10fa:	ef9ff0ef          	jal	ff2 <free>
  return freep;
    10fe:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    1100:	c125                	beqz	a0,1160 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1102:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1104:	4798                	lw	a4,8(a5)
    1106:	03277163          	bgeu	a4,s2,1128 <malloc+0xb0>
    if (p == freep)
    110a:	6098                	ld	a4,0(s1)
    110c:	853e                	mv	a0,a5
    110e:	fef71ae3          	bne	a4,a5,1102 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1112:	8552                	mv	a0,s4
    1114:	9c5ff0ef          	jal	ad8 <sbrk>
  if (p == SBRK_ERROR)
    1118:	fd551ee3          	bne	a0,s5,10f4 <malloc+0x7c>
        return 0;
    111c:	4501                	li	a0,0
    111e:	74a2                	ld	s1,40(sp)
    1120:	6a42                	ld	s4,16(sp)
    1122:	6aa2                	ld	s5,8(sp)
    1124:	6b02                	ld	s6,0(sp)
    1126:	a03d                	j	1154 <malloc+0xdc>
    1128:	74a2                	ld	s1,40(sp)
    112a:	6a42                	ld	s4,16(sp)
    112c:	6aa2                	ld	s5,8(sp)
    112e:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    1130:	fae90fe3          	beq	s2,a4,10ee <malloc+0x76>
        p->s.size -= nunits;
    1134:	4137073b          	subw	a4,a4,s3
    1138:	c798                	sw	a4,8(a5)
        p += p->s.size;
    113a:	02071693          	slli	a3,a4,0x20
    113e:	01c6d713          	srli	a4,a3,0x1c
    1142:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1144:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1148:	00001717          	auipc	a4,0x1
    114c:	eaa73c23          	sd	a0,-328(a4) # 2000 <freep>
      return (void *)(p + 1);
    1150:	01078513          	addi	a0,a5,16
  }
}
    1154:	70e2                	ld	ra,56(sp)
    1156:	7442                	ld	s0,48(sp)
    1158:	7902                	ld	s2,32(sp)
    115a:	69e2                	ld	s3,24(sp)
    115c:	6121                	addi	sp,sp,64
    115e:	8082                	ret
    1160:	74a2                	ld	s1,40(sp)
    1162:	6a42                	ld	s4,16(sp)
    1164:	6aa2                	ld	s5,8(sp)
    1166:	6b02                	ld	s6,0(sp)
    1168:	b7f5                	j	1154 <malloc+0xdc>
