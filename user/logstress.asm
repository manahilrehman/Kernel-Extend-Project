
user/_logstress:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
main(int argc, char **argv)
{
  int fd, n;
  enum { N = 250, SZ = 2000 };

  for (int i = 1; i < argc; i++) {
   0:	4785                	li	a5,1
   2:	0ea7de63          	bge	a5,a0,fe <main+0xfe>
{
   6:	7139                	addi	sp,sp,-64
   8:	fc06                	sd	ra,56(sp)
   a:	f822                	sd	s0,48(sp)
   c:	f426                	sd	s1,40(sp)
   e:	f04a                	sd	s2,32(sp)
  10:	ec4e                	sd	s3,24(sp)
  12:	e852                	sd	s4,16(sp)
  14:	0080                	addi	s0,sp,64
  16:	892a                	mv	s2,a0
  18:	8a2e                	mv	s4,a1
  for (int i = 1; i < argc; i++) {
  1a:	84be                	mv	s1,a5
  1c:	a011                	j	20 <main+0x20>
  1e:	84be                	mv	s1,a5
    int pid1 = fork();
  20:	390000ef          	jal	3b0 <fork>
    if (pid1 < 0) {
  24:	00054b63          	bltz	a0,3a <main+0x3a>
      printf("%s: fork failed\n", argv[0]);
      exit(1);
    }
    if (pid1 == 0) {
  28:	c505                	beqz	a0,50 <main+0x50>
  for (int i = 1; i < argc; i++) {
  2a:	0014879b          	addiw	a5,s1,1
  2e:	fef918e3          	bne	s2,a5,1e <main+0x1e>
      }
      exit(0);
    }
  }
  int xstatus;
  for (int i = 1; i < argc; i++) {
  32:	4905                	li	s2,1
    wait(&xstatus);
  34:	fcc40993          	addi	s3,s0,-52
  38:	a871                	j	d4 <main+0xd4>
      printf("%s: fork failed\n", argv[0]);
  3a:	000a3583          	ld	a1,0(s4)
  3e:	00001517          	auipc	a0,0x1
  42:	9f250513          	addi	a0,a0,-1550 # a30 <malloc+0xf8>
  46:	03b000ef          	jal	880 <printf>
      exit(1);
  4a:	4505                	li	a0,1
  4c:	36c000ef          	jal	3b8 <exit>
      fd = open(argv[i], O_CREATE | O_RDWR);
  50:	00349913          	slli	s2,s1,0x3
  54:	9952                	add	s2,s2,s4
  56:	20200593          	li	a1,514
  5a:	00093503          	ld	a0,0(s2)
  5e:	39a000ef          	jal	3f8 <open>
  62:	89aa                	mv	s3,a0
      if (fd < 0) {
  64:	04054063          	bltz	a0,a4 <main+0xa4>
      memset(buf, '0' + i, SZ);
  68:	7d000613          	li	a2,2000
  6c:	0304859b          	addiw	a1,s1,48
  70:	00001517          	auipc	a0,0x1
  74:	fa050513          	addi	a0,a0,-96 # 1010 <buf>
  78:	116000ef          	jal	18e <memset>
  7c:	0fa00493          	li	s1,250
        if ((n = write(fd, buf, SZ)) != SZ) {
  80:	7d000913          	li	s2,2000
  84:	00001a17          	auipc	s4,0x1
  88:	f8ca0a13          	addi	s4,s4,-116 # 1010 <buf>
  8c:	864a                	mv	a2,s2
  8e:	85d2                	mv	a1,s4
  90:	854e                	mv	a0,s3
  92:	346000ef          	jal	3d8 <write>
  96:	03251463          	bne	a0,s2,be <main+0xbe>
      for (i = 0; i < N; i++) {
  9a:	34fd                	addiw	s1,s1,-1
  9c:	f8e5                	bnez	s1,8c <main+0x8c>
      exit(0);
  9e:	4501                	li	a0,0
  a0:	318000ef          	jal	3b8 <exit>
        printf("%s: create %s failed\n", argv[0], argv[i]);
  a4:	00093603          	ld	a2,0(s2)
  a8:	000a3583          	ld	a1,0(s4)
  ac:	00001517          	auipc	a0,0x1
  b0:	99c50513          	addi	a0,a0,-1636 # a48 <malloc+0x110>
  b4:	7cc000ef          	jal	880 <printf>
        exit(1);
  b8:	4505                	li	a0,1
  ba:	2fe000ef          	jal	3b8 <exit>
          printf("write failed %d\n", n);
  be:	85aa                	mv	a1,a0
  c0:	00001517          	auipc	a0,0x1
  c4:	9a050513          	addi	a0,a0,-1632 # a60 <malloc+0x128>
  c8:	7b8000ef          	jal	880 <printf>
          exit(1);
  cc:	4505                	li	a0,1
  ce:	2ea000ef          	jal	3b8 <exit>
  d2:	893e                	mv	s2,a5
    wait(&xstatus);
  d4:	854e                	mv	a0,s3
  d6:	2ea000ef          	jal	3c0 <wait>
    if (xstatus != 0)
  da:	fcc42503          	lw	a0,-52(s0)
  de:	ed11                	bnez	a0,fa <main+0xfa>
  for (int i = 1; i < argc; i++) {
  e0:	0019079b          	addiw	a5,s2,1
  e4:	ff2497e3          	bne	s1,s2,d2 <main+0xd2>
      exit(xstatus);
  }
  return 0;
}
  e8:	4501                	li	a0,0
  ea:	70e2                	ld	ra,56(sp)
  ec:	7442                	ld	s0,48(sp)
  ee:	74a2                	ld	s1,40(sp)
  f0:	7902                	ld	s2,32(sp)
  f2:	69e2                	ld	s3,24(sp)
  f4:	6a42                	ld	s4,16(sp)
  f6:	6121                	addi	sp,sp,64
  f8:	8082                	ret
      exit(xstatus);
  fa:	2be000ef          	jal	3b8 <exit>
}
  fe:	4501                	li	a0,0
 100:	8082                	ret

0000000000000102 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 102:	1141                	addi	sp,sp,-16
 104:	e406                	sd	ra,8(sp)
 106:	e022                	sd	s0,0(sp)
 108:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 10a:	ef7ff0ef          	jal	0 <main>
  exit(r);
 10e:	2aa000ef          	jal	3b8 <exit>

0000000000000112 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 112:	1141                	addi	sp,sp,-16
 114:	e406                	sd	ra,8(sp)
 116:	e022                	sd	s0,0(sp)
 118:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 11a:	87aa                	mv	a5,a0
 11c:	0585                	addi	a1,a1,1
 11e:	0785                	addi	a5,a5,1
 120:	fff5c703          	lbu	a4,-1(a1)
 124:	fee78fa3          	sb	a4,-1(a5)
 128:	fb75                	bnez	a4,11c <strcpy+0xa>
    ;
  return os;
}
 12a:	60a2                	ld	ra,8(sp)
 12c:	6402                	ld	s0,0(sp)
 12e:	0141                	addi	sp,sp,16
 130:	8082                	ret

0000000000000132 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 132:	1141                	addi	sp,sp,-16
 134:	e406                	sd	ra,8(sp)
 136:	e022                	sd	s0,0(sp)
 138:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 13a:	00054783          	lbu	a5,0(a0)
 13e:	cb91                	beqz	a5,152 <strcmp+0x20>
 140:	0005c703          	lbu	a4,0(a1)
 144:	00f71763          	bne	a4,a5,152 <strcmp+0x20>
    p++, q++;
 148:	0505                	addi	a0,a0,1
 14a:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 14c:	00054783          	lbu	a5,0(a0)
 150:	fbe5                	bnez	a5,140 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 152:	0005c503          	lbu	a0,0(a1)
}
 156:	40a7853b          	subw	a0,a5,a0
 15a:	60a2                	ld	ra,8(sp)
 15c:	6402                	ld	s0,0(sp)
 15e:	0141                	addi	sp,sp,16
 160:	8082                	ret

0000000000000162 <strlen>:

uint
strlen(const char *s)
{
 162:	1141                	addi	sp,sp,-16
 164:	e406                	sd	ra,8(sp)
 166:	e022                	sd	s0,0(sp)
 168:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 16a:	00054783          	lbu	a5,0(a0)
 16e:	cf91                	beqz	a5,18a <strlen+0x28>
 170:	00150793          	addi	a5,a0,1
 174:	86be                	mv	a3,a5
 176:	0785                	addi	a5,a5,1
 178:	fff7c703          	lbu	a4,-1(a5)
 17c:	ff65                	bnez	a4,174 <strlen+0x12>
 17e:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 182:	60a2                	ld	ra,8(sp)
 184:	6402                	ld	s0,0(sp)
 186:	0141                	addi	sp,sp,16
 188:	8082                	ret
  for (n = 0; s[n]; n++)
 18a:	4501                	li	a0,0
 18c:	bfdd                	j	182 <strlen+0x20>

000000000000018e <memset>:

void *
memset(void *dst, int c, uint n)
{
 18e:	1141                	addi	sp,sp,-16
 190:	e406                	sd	ra,8(sp)
 192:	e022                	sd	s0,0(sp)
 194:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 196:	ca19                	beqz	a2,1ac <memset+0x1e>
 198:	87aa                	mv	a5,a0
 19a:	1602                	slli	a2,a2,0x20
 19c:	9201                	srli	a2,a2,0x20
 19e:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 1a2:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 1a6:	0785                	addi	a5,a5,1
 1a8:	fee79de3          	bne	a5,a4,1a2 <memset+0x14>
  }
  return dst;
}
 1ac:	60a2                	ld	ra,8(sp)
 1ae:	6402                	ld	s0,0(sp)
 1b0:	0141                	addi	sp,sp,16
 1b2:	8082                	ret

00000000000001b4 <strchr>:

char *
strchr(const char *s, char c)
{
 1b4:	1141                	addi	sp,sp,-16
 1b6:	e406                	sd	ra,8(sp)
 1b8:	e022                	sd	s0,0(sp)
 1ba:	0800                	addi	s0,sp,16
  for (; *s; s++)
 1bc:	00054783          	lbu	a5,0(a0)
 1c0:	cf81                	beqz	a5,1d8 <strchr+0x24>
    if (*s == c)
 1c2:	00f58763          	beq	a1,a5,1d0 <strchr+0x1c>
  for (; *s; s++)
 1c6:	0505                	addi	a0,a0,1
 1c8:	00054783          	lbu	a5,0(a0)
 1cc:	fbfd                	bnez	a5,1c2 <strchr+0xe>
      return (char *)s;
  return 0;
 1ce:	4501                	li	a0,0
}
 1d0:	60a2                	ld	ra,8(sp)
 1d2:	6402                	ld	s0,0(sp)
 1d4:	0141                	addi	sp,sp,16
 1d6:	8082                	ret
  return 0;
 1d8:	4501                	li	a0,0
 1da:	bfdd                	j	1d0 <strchr+0x1c>

00000000000001dc <gets>:

char *
gets(char *buf, int max)
{
 1dc:	711d                	addi	sp,sp,-96
 1de:	ec86                	sd	ra,88(sp)
 1e0:	e8a2                	sd	s0,80(sp)
 1e2:	e4a6                	sd	s1,72(sp)
 1e4:	e0ca                	sd	s2,64(sp)
 1e6:	fc4e                	sd	s3,56(sp)
 1e8:	f852                	sd	s4,48(sp)
 1ea:	f456                	sd	s5,40(sp)
 1ec:	f05a                	sd	s6,32(sp)
 1ee:	ec5e                	sd	s7,24(sp)
 1f0:	e862                	sd	s8,16(sp)
 1f2:	1080                	addi	s0,sp,96
 1f4:	8baa                	mv	s7,a0
 1f6:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 1f8:	892a                	mv	s2,a0
 1fa:	4481                	li	s1,0
    cc = read(0, &c, 1);
 1fc:	faf40b13          	addi	s6,s0,-81
 200:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 202:	8c26                	mv	s8,s1
 204:	0014899b          	addiw	s3,s1,1
 208:	84ce                	mv	s1,s3
 20a:	0349d463          	bge	s3,s4,232 <gets+0x56>
    cc = read(0, &c, 1);
 20e:	8656                	mv	a2,s5
 210:	85da                	mv	a1,s6
 212:	4501                	li	a0,0
 214:	1bc000ef          	jal	3d0 <read>
    if (cc < 1)
 218:	00a05d63          	blez	a0,232 <gets+0x56>
      break;
    buf[i++] = c;
 21c:	faf44783          	lbu	a5,-81(s0)
 220:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 224:	0905                	addi	s2,s2,1
 226:	ff678713          	addi	a4,a5,-10
 22a:	c319                	beqz	a4,230 <gets+0x54>
 22c:	17cd                	addi	a5,a5,-13
 22e:	fbf1                	bnez	a5,202 <gets+0x26>
    buf[i++] = c;
 230:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 232:	9c5e                	add	s8,s8,s7
 234:	000c0023          	sb	zero,0(s8)
  return buf;
}
 238:	855e                	mv	a0,s7
 23a:	60e6                	ld	ra,88(sp)
 23c:	6446                	ld	s0,80(sp)
 23e:	64a6                	ld	s1,72(sp)
 240:	6906                	ld	s2,64(sp)
 242:	79e2                	ld	s3,56(sp)
 244:	7a42                	ld	s4,48(sp)
 246:	7aa2                	ld	s5,40(sp)
 248:	7b02                	ld	s6,32(sp)
 24a:	6be2                	ld	s7,24(sp)
 24c:	6c42                	ld	s8,16(sp)
 24e:	6125                	addi	sp,sp,96
 250:	8082                	ret

0000000000000252 <stat>:

int
stat(const char *n, struct stat *st)
{
 252:	1101                	addi	sp,sp,-32
 254:	ec06                	sd	ra,24(sp)
 256:	e822                	sd	s0,16(sp)
 258:	e04a                	sd	s2,0(sp)
 25a:	1000                	addi	s0,sp,32
 25c:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 25e:	4581                	li	a1,0
 260:	198000ef          	jal	3f8 <open>
  if (fd < 0)
 264:	02054263          	bltz	a0,288 <stat+0x36>
 268:	e426                	sd	s1,8(sp)
 26a:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 26c:	85ca                	mv	a1,s2
 26e:	1a2000ef          	jal	410 <fstat>
 272:	892a                	mv	s2,a0
  close(fd);
 274:	8526                	mv	a0,s1
 276:	16a000ef          	jal	3e0 <close>
  return r;
 27a:	64a2                	ld	s1,8(sp)
}
 27c:	854a                	mv	a0,s2
 27e:	60e2                	ld	ra,24(sp)
 280:	6442                	ld	s0,16(sp)
 282:	6902                	ld	s2,0(sp)
 284:	6105                	addi	sp,sp,32
 286:	8082                	ret
    return -1;
 288:	57fd                	li	a5,-1
 28a:	893e                	mv	s2,a5
 28c:	bfc5                	j	27c <stat+0x2a>

000000000000028e <atoi>:

int
atoi(const char *s)
{
 28e:	1141                	addi	sp,sp,-16
 290:	e406                	sd	ra,8(sp)
 292:	e022                	sd	s0,0(sp)
 294:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 296:	00054683          	lbu	a3,0(a0)
 29a:	fd06879b          	addiw	a5,a3,-48
 29e:	0ff7f793          	zext.b	a5,a5
 2a2:	4625                	li	a2,9
 2a4:	02f66963          	bltu	a2,a5,2d6 <atoi+0x48>
 2a8:	872a                	mv	a4,a0
  n = 0;
 2aa:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 2ac:	0705                	addi	a4,a4,1
 2ae:	0025179b          	slliw	a5,a0,0x2
 2b2:	9fa9                	addw	a5,a5,a0
 2b4:	0017979b          	slliw	a5,a5,0x1
 2b8:	9fb5                	addw	a5,a5,a3
 2ba:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 2be:	00074683          	lbu	a3,0(a4)
 2c2:	fd06879b          	addiw	a5,a3,-48
 2c6:	0ff7f793          	zext.b	a5,a5
 2ca:	fef671e3          	bgeu	a2,a5,2ac <atoi+0x1e>
  return n;
}
 2ce:	60a2                	ld	ra,8(sp)
 2d0:	6402                	ld	s0,0(sp)
 2d2:	0141                	addi	sp,sp,16
 2d4:	8082                	ret
  n = 0;
 2d6:	4501                	li	a0,0
 2d8:	bfdd                	j	2ce <atoi+0x40>

00000000000002da <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 2da:	1141                	addi	sp,sp,-16
 2dc:	e406                	sd	ra,8(sp)
 2de:	e022                	sd	s0,0(sp)
 2e0:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 2e2:	02b57563          	bgeu	a0,a1,30c <memmove+0x32>
    while (n-- > 0)
 2e6:	00c05f63          	blez	a2,304 <memmove+0x2a>
 2ea:	1602                	slli	a2,a2,0x20
 2ec:	9201                	srli	a2,a2,0x20
 2ee:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 2f2:	872a                	mv	a4,a0
      *dst++ = *src++;
 2f4:	0585                	addi	a1,a1,1
 2f6:	0705                	addi	a4,a4,1
 2f8:	fff5c683          	lbu	a3,-1(a1)
 2fc:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 300:	fee79ae3          	bne	a5,a4,2f4 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 304:	60a2                	ld	ra,8(sp)
 306:	6402                	ld	s0,0(sp)
 308:	0141                	addi	sp,sp,16
 30a:	8082                	ret
    while (n-- > 0)
 30c:	fec05ce3          	blez	a2,304 <memmove+0x2a>
    dst += n;
 310:	00c50733          	add	a4,a0,a2
    src += n;
 314:	95b2                	add	a1,a1,a2
 316:	fff6079b          	addiw	a5,a2,-1
 31a:	1782                	slli	a5,a5,0x20
 31c:	9381                	srli	a5,a5,0x20
 31e:	fff7c793          	not	a5,a5
 322:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 324:	15fd                	addi	a1,a1,-1
 326:	177d                	addi	a4,a4,-1
 328:	0005c683          	lbu	a3,0(a1)
 32c:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 330:	fef71ae3          	bne	a4,a5,324 <memmove+0x4a>
 334:	bfc1                	j	304 <memmove+0x2a>

0000000000000336 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 336:	1141                	addi	sp,sp,-16
 338:	e406                	sd	ra,8(sp)
 33a:	e022                	sd	s0,0(sp)
 33c:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 33e:	c61d                	beqz	a2,36c <memcmp+0x36>
 340:	1602                	slli	a2,a2,0x20
 342:	9201                	srli	a2,a2,0x20
 344:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 348:	00054783          	lbu	a5,0(a0)
 34c:	0005c703          	lbu	a4,0(a1)
 350:	00e79863          	bne	a5,a4,360 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 354:	0505                	addi	a0,a0,1
    p2++;
 356:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 358:	fed518e3          	bne	a0,a3,348 <memcmp+0x12>
  }
  return 0;
 35c:	4501                	li	a0,0
 35e:	a019                	j	364 <memcmp+0x2e>
      return *p1 - *p2;
 360:	40e7853b          	subw	a0,a5,a4
}
 364:	60a2                	ld	ra,8(sp)
 366:	6402                	ld	s0,0(sp)
 368:	0141                	addi	sp,sp,16
 36a:	8082                	ret
  return 0;
 36c:	4501                	li	a0,0
 36e:	bfdd                	j	364 <memcmp+0x2e>

0000000000000370 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 370:	1141                	addi	sp,sp,-16
 372:	e406                	sd	ra,8(sp)
 374:	e022                	sd	s0,0(sp)
 376:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 378:	f63ff0ef          	jal	2da <memmove>
}
 37c:	60a2                	ld	ra,8(sp)
 37e:	6402                	ld	s0,0(sp)
 380:	0141                	addi	sp,sp,16
 382:	8082                	ret

0000000000000384 <sbrk>:

char *
sbrk(int n)
{
 384:	1141                	addi	sp,sp,-16
 386:	e406                	sd	ra,8(sp)
 388:	e022                	sd	s0,0(sp)
 38a:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 38c:	4585                	li	a1,1
 38e:	0b2000ef          	jal	440 <sys_sbrk>
}
 392:	60a2                	ld	ra,8(sp)
 394:	6402                	ld	s0,0(sp)
 396:	0141                	addi	sp,sp,16
 398:	8082                	ret

000000000000039a <sbrklazy>:

char *
sbrklazy(int n)
{
 39a:	1141                	addi	sp,sp,-16
 39c:	e406                	sd	ra,8(sp)
 39e:	e022                	sd	s0,0(sp)
 3a0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 3a2:	4589                	li	a1,2
 3a4:	09c000ef          	jal	440 <sys_sbrk>
}
 3a8:	60a2                	ld	ra,8(sp)
 3aa:	6402                	ld	s0,0(sp)
 3ac:	0141                	addi	sp,sp,16
 3ae:	8082                	ret

00000000000003b0 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 3b0:	4885                	li	a7,1
 ecall
 3b2:	00000073          	ecall
 ret
 3b6:	8082                	ret

00000000000003b8 <exit>:
.global exit
exit:
 li a7, SYS_exit
 3b8:	4889                	li	a7,2
 ecall
 3ba:	00000073          	ecall
 ret
 3be:	8082                	ret

00000000000003c0 <wait>:
.global wait
wait:
 li a7, SYS_wait
 3c0:	488d                	li	a7,3
 ecall
 3c2:	00000073          	ecall
 ret
 3c6:	8082                	ret

00000000000003c8 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 3c8:	4891                	li	a7,4
 ecall
 3ca:	00000073          	ecall
 ret
 3ce:	8082                	ret

00000000000003d0 <read>:
.global read
read:
 li a7, SYS_read
 3d0:	4895                	li	a7,5
 ecall
 3d2:	00000073          	ecall
 ret
 3d6:	8082                	ret

00000000000003d8 <write>:
.global write
write:
 li a7, SYS_write
 3d8:	48c1                	li	a7,16
 ecall
 3da:	00000073          	ecall
 ret
 3de:	8082                	ret

00000000000003e0 <close>:
.global close
close:
 li a7, SYS_close
 3e0:	48d5                	li	a7,21
 ecall
 3e2:	00000073          	ecall
 ret
 3e6:	8082                	ret

00000000000003e8 <kill>:
.global kill
kill:
 li a7, SYS_kill
 3e8:	4899                	li	a7,6
 ecall
 3ea:	00000073          	ecall
 ret
 3ee:	8082                	ret

00000000000003f0 <exec>:
.global exec
exec:
 li a7, SYS_exec
 3f0:	489d                	li	a7,7
 ecall
 3f2:	00000073          	ecall
 ret
 3f6:	8082                	ret

00000000000003f8 <open>:
.global open
open:
 li a7, SYS_open
 3f8:	48bd                	li	a7,15
 ecall
 3fa:	00000073          	ecall
 ret
 3fe:	8082                	ret

0000000000000400 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 400:	48c5                	li	a7,17
 ecall
 402:	00000073          	ecall
 ret
 406:	8082                	ret

0000000000000408 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 408:	48c9                	li	a7,18
 ecall
 40a:	00000073          	ecall
 ret
 40e:	8082                	ret

0000000000000410 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 410:	48a1                	li	a7,8
 ecall
 412:	00000073          	ecall
 ret
 416:	8082                	ret

0000000000000418 <link>:
.global link
link:
 li a7, SYS_link
 418:	48cd                	li	a7,19
 ecall
 41a:	00000073          	ecall
 ret
 41e:	8082                	ret

0000000000000420 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 420:	48d1                	li	a7,20
 ecall
 422:	00000073          	ecall
 ret
 426:	8082                	ret

0000000000000428 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 428:	48a5                	li	a7,9
 ecall
 42a:	00000073          	ecall
 ret
 42e:	8082                	ret

0000000000000430 <dup>:
.global dup
dup:
 li a7, SYS_dup
 430:	48a9                	li	a7,10
 ecall
 432:	00000073          	ecall
 ret
 436:	8082                	ret

0000000000000438 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 438:	48ad                	li	a7,11
 ecall
 43a:	00000073          	ecall
 ret
 43e:	8082                	ret

0000000000000440 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 440:	48b1                	li	a7,12
 ecall
 442:	00000073          	ecall
 ret
 446:	8082                	ret

0000000000000448 <pause>:
.global pause
pause:
 li a7, SYS_pause
 448:	48b5                	li	a7,13
 ecall
 44a:	00000073          	ecall
 ret
 44e:	8082                	ret

0000000000000450 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 450:	48b9                	li	a7,14
 ecall
 452:	00000073          	ecall
 ret
 456:	8082                	ret

0000000000000458 <sync>:
.global sync
sync:
 li a7, SYS_sync
 458:	48d9                	li	a7,22
 ecall
 45a:	00000073          	ecall
 ret
 45e:	8082                	ret

0000000000000460 <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
 460:	48dd                	li	a7,23
 ecall
 462:	00000073          	ecall
 ret
 466:	8082                	ret

0000000000000468 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
 468:	48e1                	li	a7,24
 ecall
 46a:	00000073          	ecall
 ret
 46e:	8082                	ret

0000000000000470 <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
 470:	48e5                	li	a7,25
 ecall
 472:	00000073          	ecall
 ret
 476:	8082                	ret

0000000000000478 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
 478:	48e9                	li	a7,26
 ecall
 47a:	00000073          	ecall
 ret
 47e:	8082                	ret

0000000000000480 <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
 480:	48ed                	li	a7,27
 ecall
 482:	00000073          	ecall
 ret
 486:	8082                	ret

0000000000000488 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
 488:	48f1                	li	a7,28
 ecall
 48a:	00000073          	ecall
 ret
 48e:	8082                	ret

0000000000000490 <klog>:
.global klog
klog:
 li a7, SYS_klog
 490:	48f5                	li	a7,29
 ecall
 492:	00000073          	ecall
 ret
 496:	8082                	ret

0000000000000498 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
 498:	48f9                	li	a7,30
 ecall
 49a:	00000073          	ecall
 ret
 49e:	8082                	ret

00000000000004a0 <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
 4a0:	48fd                	li	a7,31
 ecall
 4a2:	00000073          	ecall
 ret
 4a6:	8082                	ret

00000000000004a8 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
 4a8:	02000893          	li	a7,32
 ecall
 4ac:	00000073          	ecall
 ret
 4b0:	8082                	ret

00000000000004b2 <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
 4b2:	02100893          	li	a7,33
 ecall
 4b6:	00000073          	ecall
 ret
 4ba:	8082                	ret

00000000000004bc <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
 4bc:	02200893          	li	a7,34
 ecall
 4c0:	00000073          	ecall
 ret
 4c4:	8082                	ret

00000000000004c6 <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
 4c6:	02300893          	li	a7,35
 ecall
 4ca:	00000073          	ecall
 ret
 4ce:	8082                	ret

00000000000004d0 <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
 4d0:	02400893          	li	a7,36
 ecall
 4d4:	00000073          	ecall
 ret
 4d8:	8082                	ret

00000000000004da <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 4da:	1101                	addi	sp,sp,-32
 4dc:	ec06                	sd	ra,24(sp)
 4de:	e822                	sd	s0,16(sp)
 4e0:	1000                	addi	s0,sp,32
 4e2:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 4e6:	4605                	li	a2,1
 4e8:	fef40593          	addi	a1,s0,-17
 4ec:	eedff0ef          	jal	3d8 <write>
}
 4f0:	60e2                	ld	ra,24(sp)
 4f2:	6442                	ld	s0,16(sp)
 4f4:	6105                	addi	sp,sp,32
 4f6:	8082                	ret

00000000000004f8 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 4f8:	715d                	addi	sp,sp,-80
 4fa:	e486                	sd	ra,72(sp)
 4fc:	e0a2                	sd	s0,64(sp)
 4fe:	f84a                	sd	s2,48(sp)
 500:	f44e                	sd	s3,40(sp)
 502:	0880                	addi	s0,sp,80
 504:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 506:	c6d1                	beqz	a3,592 <printint+0x9a>
 508:	0805d563          	bgez	a1,592 <printint+0x9a>
    neg = 1;
    x = -xx;
 50c:	40b005b3          	neg	a1,a1
    neg = 1;
 510:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 512:	fb840993          	addi	s3,s0,-72
  neg = 0;
 516:	86ce                	mv	a3,s3
  i = 0;
 518:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 51a:	00000817          	auipc	a6,0x0
 51e:	56680813          	addi	a6,a6,1382 # a80 <digits>
 522:	88ba                	mv	a7,a4
 524:	0017051b          	addiw	a0,a4,1
 528:	872a                	mv	a4,a0
 52a:	02c5f7b3          	remu	a5,a1,a2
 52e:	97c2                	add	a5,a5,a6
 530:	0007c783          	lbu	a5,0(a5)
 534:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 538:	87ae                	mv	a5,a1
 53a:	02c5d5b3          	divu	a1,a1,a2
 53e:	0685                	addi	a3,a3,1
 540:	fec7f1e3          	bgeu	a5,a2,522 <printint+0x2a>
  if (neg)
 544:	00030c63          	beqz	t1,55c <printint+0x64>
    buf[i++] = '-';
 548:	fd050793          	addi	a5,a0,-48
 54c:	00878533          	add	a0,a5,s0
 550:	02d00793          	li	a5,45
 554:	fef50423          	sb	a5,-24(a0)
 558:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 55c:	02e05563          	blez	a4,586 <printint+0x8e>
 560:	fc26                	sd	s1,56(sp)
 562:	377d                	addiw	a4,a4,-1
 564:	00e984b3          	add	s1,s3,a4
 568:	19fd                	addi	s3,s3,-1
 56a:	99ba                	add	s3,s3,a4
 56c:	1702                	slli	a4,a4,0x20
 56e:	9301                	srli	a4,a4,0x20
 570:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 574:	0004c583          	lbu	a1,0(s1)
 578:	854a                	mv	a0,s2
 57a:	f61ff0ef          	jal	4da <putc>
  while (--i >= 0)
 57e:	14fd                	addi	s1,s1,-1
 580:	ff349ae3          	bne	s1,s3,574 <printint+0x7c>
 584:	74e2                	ld	s1,56(sp)
}
 586:	60a6                	ld	ra,72(sp)
 588:	6406                	ld	s0,64(sp)
 58a:	7942                	ld	s2,48(sp)
 58c:	79a2                	ld	s3,40(sp)
 58e:	6161                	addi	sp,sp,80
 590:	8082                	ret
  neg = 0;
 592:	4301                	li	t1,0
 594:	bfbd                	j	512 <printint+0x1a>

0000000000000596 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 596:	711d                	addi	sp,sp,-96
 598:	ec86                	sd	ra,88(sp)
 59a:	e8a2                	sd	s0,80(sp)
 59c:	e4a6                	sd	s1,72(sp)
 59e:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 5a0:	0005c483          	lbu	s1,0(a1)
 5a4:	22048363          	beqz	s1,7ca <vprintf+0x234>
 5a8:	e0ca                	sd	s2,64(sp)
 5aa:	fc4e                	sd	s3,56(sp)
 5ac:	f852                	sd	s4,48(sp)
 5ae:	f456                	sd	s5,40(sp)
 5b0:	f05a                	sd	s6,32(sp)
 5b2:	ec5e                	sd	s7,24(sp)
 5b4:	e862                	sd	s8,16(sp)
 5b6:	8b2a                	mv	s6,a0
 5b8:	8a2e                	mv	s4,a1
 5ba:	8bb2                	mv	s7,a2
  state = 0;
 5bc:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 5be:	4901                	li	s2,0
 5c0:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 5c2:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 5c6:	06400c13          	li	s8,100
 5ca:	a00d                	j	5ec <vprintf+0x56>
        putc(fd, c0);
 5cc:	85a6                	mv	a1,s1
 5ce:	855a                	mv	a0,s6
 5d0:	f0bff0ef          	jal	4da <putc>
 5d4:	a019                	j	5da <vprintf+0x44>
    } else if (state == '%') {
 5d6:	03598363          	beq	s3,s5,5fc <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 5da:	0019079b          	addiw	a5,s2,1
 5de:	893e                	mv	s2,a5
 5e0:	873e                	mv	a4,a5
 5e2:	97d2                	add	a5,a5,s4
 5e4:	0007c483          	lbu	s1,0(a5)
 5e8:	1c048a63          	beqz	s1,7bc <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 5ec:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 5f0:	fe0993e3          	bnez	s3,5d6 <vprintf+0x40>
      if (c0 == '%') {
 5f4:	fd579ce3          	bne	a5,s5,5cc <vprintf+0x36>
        state = '%';
 5f8:	89be                	mv	s3,a5
 5fa:	b7c5                	j	5da <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 5fc:	00ea06b3          	add	a3,s4,a4
 600:	0016c603          	lbu	a2,1(a3)
      if (c1)
 604:	1c060863          	beqz	a2,7d4 <vprintf+0x23e>
      if (c0 == 'd') {
 608:	03878763          	beq	a5,s8,636 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 60c:	f9478693          	addi	a3,a5,-108
 610:	0016b693          	seqz	a3,a3
 614:	f9c60593          	addi	a1,a2,-100
 618:	e99d                	bnez	a1,64e <vprintf+0xb8>
 61a:	ca95                	beqz	a3,64e <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 61c:	008b8493          	addi	s1,s7,8
 620:	4685                	li	a3,1
 622:	4629                	li	a2,10
 624:	000bb583          	ld	a1,0(s7)
 628:	855a                	mv	a0,s6
 62a:	ecfff0ef          	jal	4f8 <printint>
        i += 1;
 62e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 630:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 632:	4981                	li	s3,0
 634:	b75d                	j	5da <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 636:	008b8493          	addi	s1,s7,8
 63a:	4685                	li	a3,1
 63c:	4629                	li	a2,10
 63e:	000ba583          	lw	a1,0(s7)
 642:	855a                	mv	a0,s6
 644:	eb5ff0ef          	jal	4f8 <printint>
 648:	8ba6                	mv	s7,s1
      state = 0;
 64a:	4981                	li	s3,0
 64c:	b779                	j	5da <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 64e:	9752                	add	a4,a4,s4
 650:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 654:	f9460713          	addi	a4,a2,-108
 658:	00173713          	seqz	a4,a4
 65c:	8f75                	and	a4,a4,a3
 65e:	f9c58513          	addi	a0,a1,-100
 662:	18051363          	bnez	a0,7e8 <vprintf+0x252>
 666:	18070163          	beqz	a4,7e8 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 66a:	008b8493          	addi	s1,s7,8
 66e:	4685                	li	a3,1
 670:	4629                	li	a2,10
 672:	000bb583          	ld	a1,0(s7)
 676:	855a                	mv	a0,s6
 678:	e81ff0ef          	jal	4f8 <printint>
        i += 2;
 67c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 67e:	8ba6                	mv	s7,s1
      state = 0;
 680:	4981                	li	s3,0
        i += 2;
 682:	bfa1                	j	5da <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 684:	008b8493          	addi	s1,s7,8
 688:	4681                	li	a3,0
 68a:	4629                	li	a2,10
 68c:	000be583          	lwu	a1,0(s7)
 690:	855a                	mv	a0,s6
 692:	e67ff0ef          	jal	4f8 <printint>
 696:	8ba6                	mv	s7,s1
      state = 0;
 698:	4981                	li	s3,0
 69a:	b781                	j	5da <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 69c:	008b8493          	addi	s1,s7,8
 6a0:	4681                	li	a3,0
 6a2:	4629                	li	a2,10
 6a4:	000bb583          	ld	a1,0(s7)
 6a8:	855a                	mv	a0,s6
 6aa:	e4fff0ef          	jal	4f8 <printint>
        i += 1;
 6ae:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 6b0:	8ba6                	mv	s7,s1
      state = 0;
 6b2:	4981                	li	s3,0
 6b4:	b71d                	j	5da <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 6b6:	008b8493          	addi	s1,s7,8
 6ba:	4681                	li	a3,0
 6bc:	4629                	li	a2,10
 6be:	000bb583          	ld	a1,0(s7)
 6c2:	855a                	mv	a0,s6
 6c4:	e35ff0ef          	jal	4f8 <printint>
        i += 2;
 6c8:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 6ca:	8ba6                	mv	s7,s1
      state = 0;
 6cc:	4981                	li	s3,0
        i += 2;
 6ce:	b731                	j	5da <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 6d0:	008b8493          	addi	s1,s7,8
 6d4:	4681                	li	a3,0
 6d6:	4641                	li	a2,16
 6d8:	000be583          	lwu	a1,0(s7)
 6dc:	855a                	mv	a0,s6
 6de:	e1bff0ef          	jal	4f8 <printint>
 6e2:	8ba6                	mv	s7,s1
      state = 0;
 6e4:	4981                	li	s3,0
 6e6:	bdd5                	j	5da <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 6e8:	008b8493          	addi	s1,s7,8
 6ec:	4681                	li	a3,0
 6ee:	4641                	li	a2,16
 6f0:	000bb583          	ld	a1,0(s7)
 6f4:	855a                	mv	a0,s6
 6f6:	e03ff0ef          	jal	4f8 <printint>
        i += 1;
 6fa:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 6fc:	8ba6                	mv	s7,s1
      state = 0;
 6fe:	4981                	li	s3,0
 700:	bde9                	j	5da <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 702:	008b8493          	addi	s1,s7,8
 706:	4681                	li	a3,0
 708:	4641                	li	a2,16
 70a:	000bb583          	ld	a1,0(s7)
 70e:	855a                	mv	a0,s6
 710:	de9ff0ef          	jal	4f8 <printint>
        i += 2;
 714:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 716:	8ba6                	mv	s7,s1
      state = 0;
 718:	4981                	li	s3,0
        i += 2;
 71a:	b5c1                	j	5da <vprintf+0x44>
 71c:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 71e:	008b8793          	addi	a5,s7,8
 722:	8cbe                	mv	s9,a5
 724:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 728:	03000593          	li	a1,48
 72c:	855a                	mv	a0,s6
 72e:	dadff0ef          	jal	4da <putc>
  putc(fd, 'x');
 732:	07800593          	li	a1,120
 736:	855a                	mv	a0,s6
 738:	da3ff0ef          	jal	4da <putc>
 73c:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 73e:	00000b97          	auipc	s7,0x0
 742:	342b8b93          	addi	s7,s7,834 # a80 <digits>
 746:	03c9d793          	srli	a5,s3,0x3c
 74a:	97de                	add	a5,a5,s7
 74c:	0007c583          	lbu	a1,0(a5)
 750:	855a                	mv	a0,s6
 752:	d89ff0ef          	jal	4da <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 756:	0992                	slli	s3,s3,0x4
 758:	34fd                	addiw	s1,s1,-1
 75a:	f4f5                	bnez	s1,746 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 75c:	8be6                	mv	s7,s9
      state = 0;
 75e:	4981                	li	s3,0
 760:	6ca2                	ld	s9,8(sp)
 762:	bda5                	j	5da <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 764:	008b8493          	addi	s1,s7,8
 768:	000bc583          	lbu	a1,0(s7)
 76c:	855a                	mv	a0,s6
 76e:	d6dff0ef          	jal	4da <putc>
 772:	8ba6                	mv	s7,s1
      state = 0;
 774:	4981                	li	s3,0
 776:	b595                	j	5da <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 778:	008b8993          	addi	s3,s7,8
 77c:	000bb483          	ld	s1,0(s7)
 780:	cc91                	beqz	s1,79c <vprintf+0x206>
        for (; *s; s++)
 782:	0004c583          	lbu	a1,0(s1)
 786:	c985                	beqz	a1,7b6 <vprintf+0x220>
          putc(fd, *s);
 788:	855a                	mv	a0,s6
 78a:	d51ff0ef          	jal	4da <putc>
        for (; *s; s++)
 78e:	0485                	addi	s1,s1,1
 790:	0004c583          	lbu	a1,0(s1)
 794:	f9f5                	bnez	a1,788 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 796:	8bce                	mv	s7,s3
      state = 0;
 798:	4981                	li	s3,0
 79a:	b581                	j	5da <vprintf+0x44>
          s = "(null)";
 79c:	00000497          	auipc	s1,0x0
 7a0:	2dc48493          	addi	s1,s1,732 # a78 <malloc+0x140>
        for (; *s; s++)
 7a4:	02800593          	li	a1,40
 7a8:	b7c5                	j	788 <vprintf+0x1f2>
        putc(fd, '%');
 7aa:	85be                	mv	a1,a5
 7ac:	855a                	mv	a0,s6
 7ae:	d2dff0ef          	jal	4da <putc>
      state = 0;
 7b2:	4981                	li	s3,0
 7b4:	b51d                	j	5da <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 7b6:	8bce                	mv	s7,s3
      state = 0;
 7b8:	4981                	li	s3,0
 7ba:	b505                	j	5da <vprintf+0x44>
 7bc:	6906                	ld	s2,64(sp)
 7be:	79e2                	ld	s3,56(sp)
 7c0:	7a42                	ld	s4,48(sp)
 7c2:	7aa2                	ld	s5,40(sp)
 7c4:	7b02                	ld	s6,32(sp)
 7c6:	6be2                	ld	s7,24(sp)
 7c8:	6c42                	ld	s8,16(sp)
    }
  }
}
 7ca:	60e6                	ld	ra,88(sp)
 7cc:	6446                	ld	s0,80(sp)
 7ce:	64a6                	ld	s1,72(sp)
 7d0:	6125                	addi	sp,sp,96
 7d2:	8082                	ret
      if (c0 == 'd') {
 7d4:	06400713          	li	a4,100
 7d8:	e4e78fe3          	beq	a5,a4,636 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 7dc:	f9478693          	addi	a3,a5,-108
 7e0:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 7e4:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 7e6:	4701                	li	a4,0
      } else if (c0 == 'u') {
 7e8:	07500513          	li	a0,117
 7ec:	e8a78ce3          	beq	a5,a0,684 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 7f0:	f8b60513          	addi	a0,a2,-117
 7f4:	e119                	bnez	a0,7fa <vprintf+0x264>
 7f6:	ea0693e3          	bnez	a3,69c <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 7fa:	f8b58513          	addi	a0,a1,-117
 7fe:	e119                	bnez	a0,804 <vprintf+0x26e>
 800:	ea071be3          	bnez	a4,6b6 <vprintf+0x120>
      } else if (c0 == 'x') {
 804:	07800513          	li	a0,120
 808:	eca784e3          	beq	a5,a0,6d0 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 80c:	f8860613          	addi	a2,a2,-120
 810:	e219                	bnez	a2,816 <vprintf+0x280>
 812:	ec069be3          	bnez	a3,6e8 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 816:	f8858593          	addi	a1,a1,-120
 81a:	e199                	bnez	a1,820 <vprintf+0x28a>
 81c:	ee0713e3          	bnez	a4,702 <vprintf+0x16c>
      } else if (c0 == 'p') {
 820:	07000713          	li	a4,112
 824:	eee78ce3          	beq	a5,a4,71c <vprintf+0x186>
      } else if (c0 == 'c') {
 828:	06300713          	li	a4,99
 82c:	f2e78ce3          	beq	a5,a4,764 <vprintf+0x1ce>
      } else if (c0 == 's') {
 830:	07300713          	li	a4,115
 834:	f4e782e3          	beq	a5,a4,778 <vprintf+0x1e2>
      } else if (c0 == '%') {
 838:	02500713          	li	a4,37
 83c:	f6e787e3          	beq	a5,a4,7aa <vprintf+0x214>
        putc(fd, '%');
 840:	02500593          	li	a1,37
 844:	855a                	mv	a0,s6
 846:	c95ff0ef          	jal	4da <putc>
        putc(fd, c0);
 84a:	85a6                	mv	a1,s1
 84c:	855a                	mv	a0,s6
 84e:	c8dff0ef          	jal	4da <putc>
      state = 0;
 852:	4981                	li	s3,0
 854:	b359                	j	5da <vprintf+0x44>

0000000000000856 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 856:	715d                	addi	sp,sp,-80
 858:	ec06                	sd	ra,24(sp)
 85a:	e822                	sd	s0,16(sp)
 85c:	1000                	addi	s0,sp,32
 85e:	e010                	sd	a2,0(s0)
 860:	e414                	sd	a3,8(s0)
 862:	e818                	sd	a4,16(s0)
 864:	ec1c                	sd	a5,24(s0)
 866:	03043023          	sd	a6,32(s0)
 86a:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 86e:	8622                	mv	a2,s0
 870:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 874:	d23ff0ef          	jal	596 <vprintf>
}
 878:	60e2                	ld	ra,24(sp)
 87a:	6442                	ld	s0,16(sp)
 87c:	6161                	addi	sp,sp,80
 87e:	8082                	ret

0000000000000880 <printf>:

void
printf(const char *fmt, ...)
{
 880:	711d                	addi	sp,sp,-96
 882:	ec06                	sd	ra,24(sp)
 884:	e822                	sd	s0,16(sp)
 886:	1000                	addi	s0,sp,32
 888:	e40c                	sd	a1,8(s0)
 88a:	e810                	sd	a2,16(s0)
 88c:	ec14                	sd	a3,24(s0)
 88e:	f018                	sd	a4,32(s0)
 890:	f41c                	sd	a5,40(s0)
 892:	03043823          	sd	a6,48(s0)
 896:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 89a:	00840613          	addi	a2,s0,8
 89e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 8a2:	85aa                	mv	a1,a0
 8a4:	4505                	li	a0,1
 8a6:	cf1ff0ef          	jal	596 <vprintf>
}
 8aa:	60e2                	ld	ra,24(sp)
 8ac:	6442                	ld	s0,16(sp)
 8ae:	6125                	addi	sp,sp,96
 8b0:	8082                	ret

00000000000008b2 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 8b2:	1141                	addi	sp,sp,-16
 8b4:	e406                	sd	ra,8(sp)
 8b6:	e022                	sd	s0,0(sp)
 8b8:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 8ba:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8be:	00000797          	auipc	a5,0x0
 8c2:	7427b783          	ld	a5,1858(a5) # 1000 <freep>
 8c6:	a039                	j	8d4 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8c8:	6398                	ld	a4,0(a5)
 8ca:	00e7e463          	bltu	a5,a4,8d2 <free+0x20>
 8ce:	00e6ea63          	bltu	a3,a4,8e2 <free+0x30>
{
 8d2:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8d4:	fed7fae3          	bgeu	a5,a3,8c8 <free+0x16>
 8d8:	6398                	ld	a4,0(a5)
 8da:	00e6e463          	bltu	a3,a4,8e2 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8de:	fee7eae3          	bltu	a5,a4,8d2 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 8e2:	ff852583          	lw	a1,-8(a0)
 8e6:	6390                	ld	a2,0(a5)
 8e8:	02059813          	slli	a6,a1,0x20
 8ec:	01c85713          	srli	a4,a6,0x1c
 8f0:	9736                	add	a4,a4,a3
 8f2:	02e60563          	beq	a2,a4,91c <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 8f6:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 8fa:	4790                	lw	a2,8(a5)
 8fc:	02061593          	slli	a1,a2,0x20
 900:	01c5d713          	srli	a4,a1,0x1c
 904:	973e                	add	a4,a4,a5
 906:	02e68263          	beq	a3,a4,92a <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 90a:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 90c:	00000717          	auipc	a4,0x0
 910:	6ef73a23          	sd	a5,1780(a4) # 1000 <freep>
}
 914:	60a2                	ld	ra,8(sp)
 916:	6402                	ld	s0,0(sp)
 918:	0141                	addi	sp,sp,16
 91a:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 91c:	4618                	lw	a4,8(a2)
 91e:	9f2d                	addw	a4,a4,a1
 920:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 924:	6398                	ld	a4,0(a5)
 926:	6310                	ld	a2,0(a4)
 928:	b7f9                	j	8f6 <free+0x44>
    p->s.size += bp->s.size;
 92a:	ff852703          	lw	a4,-8(a0)
 92e:	9f31                	addw	a4,a4,a2
 930:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 932:	ff053683          	ld	a3,-16(a0)
 936:	bfd1                	j	90a <free+0x58>

0000000000000938 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 938:	7139                	addi	sp,sp,-64
 93a:	fc06                	sd	ra,56(sp)
 93c:	f822                	sd	s0,48(sp)
 93e:	f04a                	sd	s2,32(sp)
 940:	ec4e                	sd	s3,24(sp)
 942:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 944:	02051993          	slli	s3,a0,0x20
 948:	0209d993          	srli	s3,s3,0x20
 94c:	09bd                	addi	s3,s3,15
 94e:	0049d993          	srli	s3,s3,0x4
 952:	2985                	addiw	s3,s3,1
 954:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 956:	00000517          	auipc	a0,0x0
 95a:	6aa53503          	ld	a0,1706(a0) # 1000 <freep>
 95e:	c905                	beqz	a0,98e <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 960:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 962:	4798                	lw	a4,8(a5)
 964:	09377663          	bgeu	a4,s3,9f0 <malloc+0xb8>
 968:	f426                	sd	s1,40(sp)
 96a:	e852                	sd	s4,16(sp)
 96c:	e456                	sd	s5,8(sp)
 96e:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 970:	8a4e                	mv	s4,s3
 972:	6705                	lui	a4,0x1
 974:	00e9f363          	bgeu	s3,a4,97a <malloc+0x42>
 978:	6a05                	lui	s4,0x1
 97a:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 97e:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 982:	00000497          	auipc	s1,0x0
 986:	67e48493          	addi	s1,s1,1662 # 1000 <freep>
  if (p == SBRK_ERROR)
 98a:	5afd                	li	s5,-1
 98c:	a83d                	j	9ca <malloc+0x92>
 98e:	f426                	sd	s1,40(sp)
 990:	e852                	sd	s4,16(sp)
 992:	e456                	sd	s5,8(sp)
 994:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 996:	00001797          	auipc	a5,0x1
 99a:	87278793          	addi	a5,a5,-1934 # 1208 <base>
 99e:	00000717          	auipc	a4,0x0
 9a2:	66f73123          	sd	a5,1634(a4) # 1000 <freep>
 9a6:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 9a8:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 9ac:	b7d1                	j	970 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 9ae:	6398                	ld	a4,0(a5)
 9b0:	e118                	sd	a4,0(a0)
 9b2:	a899                	j	a08 <malloc+0xd0>
  hp->s.size = nu;
 9b4:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 9b8:	0541                	addi	a0,a0,16
 9ba:	ef9ff0ef          	jal	8b2 <free>
  return freep;
 9be:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 9c0:	c125                	beqz	a0,a20 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 9c2:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 9c4:	4798                	lw	a4,8(a5)
 9c6:	03277163          	bgeu	a4,s2,9e8 <malloc+0xb0>
    if (p == freep)
 9ca:	6098                	ld	a4,0(s1)
 9cc:	853e                	mv	a0,a5
 9ce:	fef71ae3          	bne	a4,a5,9c2 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 9d2:	8552                	mv	a0,s4
 9d4:	9b1ff0ef          	jal	384 <sbrk>
  if (p == SBRK_ERROR)
 9d8:	fd551ee3          	bne	a0,s5,9b4 <malloc+0x7c>
        return 0;
 9dc:	4501                	li	a0,0
 9de:	74a2                	ld	s1,40(sp)
 9e0:	6a42                	ld	s4,16(sp)
 9e2:	6aa2                	ld	s5,8(sp)
 9e4:	6b02                	ld	s6,0(sp)
 9e6:	a03d                	j	a14 <malloc+0xdc>
 9e8:	74a2                	ld	s1,40(sp)
 9ea:	6a42                	ld	s4,16(sp)
 9ec:	6aa2                	ld	s5,8(sp)
 9ee:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 9f0:	fae90fe3          	beq	s2,a4,9ae <malloc+0x76>
        p->s.size -= nunits;
 9f4:	4137073b          	subw	a4,a4,s3
 9f8:	c798                	sw	a4,8(a5)
        p += p->s.size;
 9fa:	02071693          	slli	a3,a4,0x20
 9fe:	01c6d713          	srli	a4,a3,0x1c
 a02:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 a04:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 a08:	00000717          	auipc	a4,0x0
 a0c:	5ea73c23          	sd	a0,1528(a4) # 1000 <freep>
      return (void *)(p + 1);
 a10:	01078513          	addi	a0,a5,16
  }
}
 a14:	70e2                	ld	ra,56(sp)
 a16:	7442                	ld	s0,48(sp)
 a18:	7902                	ld	s2,32(sp)
 a1a:	69e2                	ld	s3,24(sp)
 a1c:	6121                	addi	sp,sp,64
 a1e:	8082                	ret
 a20:	74a2                	ld	s1,40(sp)
 a22:	6a42                	ld	s4,16(sp)
 a24:	6aa2                	ld	s5,8(sp)
 a26:	6b02                	ld	s6,0(sp)
 a28:	b7f5                	j	a14 <malloc+0xdc>
