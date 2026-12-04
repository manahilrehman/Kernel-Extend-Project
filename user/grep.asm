
user/_grep:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <matchstar>:
}

// matchstar: search for c*re at beginning of text
int
matchstar(int c, char *re, char *text)
{
   0:	7179                	addi	sp,sp,-48
   2:	f406                	sd	ra,40(sp)
   4:	f022                	sd	s0,32(sp)
   6:	ec26                	sd	s1,24(sp)
   8:	e84a                	sd	s2,16(sp)
   a:	e44e                	sd	s3,8(sp)
   c:	e052                	sd	s4,0(sp)
   e:	1800                	addi	s0,sp,48
  10:	892a                	mv	s2,a0
  12:	89ae                	mv	s3,a1
  14:	84b2                	mv	s1,a2
  do { // a * matches zero or more instances
    if (matchhere(re, text))
      return 1;
  } while (*text != '\0' && (*text++ == c || c == '.'));
  16:	fd250a13          	addi	s4,a0,-46
  1a:	001a3a13          	seqz	s4,s4
    if (matchhere(re, text))
  1e:	85a6                	mv	a1,s1
  20:	854e                	mv	a0,s3
  22:	02a000ef          	jal	4c <matchhere>
  26:	e911                	bnez	a0,3a <matchstar+0x3a>
  } while (*text != '\0' && (*text++ == c || c == '.'));
  28:	0004c783          	lbu	a5,0(s1)
  2c:	cb81                	beqz	a5,3c <matchstar+0x3c>
  2e:	0485                	addi	s1,s1,1
  30:	ff2787e3          	beq	a5,s2,1e <matchstar+0x1e>
  34:	fe0a15e3          	bnez	s4,1e <matchstar+0x1e>
  38:	a011                	j	3c <matchstar+0x3c>
      return 1;
  3a:	4505                	li	a0,1
  return 0;
}
  3c:	70a2                	ld	ra,40(sp)
  3e:	7402                	ld	s0,32(sp)
  40:	64e2                	ld	s1,24(sp)
  42:	6942                	ld	s2,16(sp)
  44:	69a2                	ld	s3,8(sp)
  46:	6a02                	ld	s4,0(sp)
  48:	6145                	addi	sp,sp,48
  4a:	8082                	ret

000000000000004c <matchhere>:
  if (re[0] == '\0')
  4c:	00054703          	lbu	a4,0(a0)
  50:	cf39                	beqz	a4,ae <matchhere+0x62>
{
  52:	1141                	addi	sp,sp,-16
  54:	e406                	sd	ra,8(sp)
  56:	e022                	sd	s0,0(sp)
  58:	0800                	addi	s0,sp,16
  5a:	87aa                	mv	a5,a0
  if (re[1] == '*')
  5c:	00154683          	lbu	a3,1(a0)
  60:	02a00613          	li	a2,42
  64:	02c68363          	beq	a3,a2,8a <matchhere+0x3e>
  if (re[0] == '$' && re[1] == '\0')
  68:	e681                	bnez	a3,70 <matchhere+0x24>
  6a:	fdc70693          	addi	a3,a4,-36
  6e:	c68d                	beqz	a3,98 <matchhere+0x4c>
  if (*text != '\0' && (re[0] == '.' || re[0] == *text))
  70:	0005c683          	lbu	a3,0(a1)
  return 0;
  74:	4501                	li	a0,0
  if (*text != '\0' && (re[0] == '.' || re[0] == *text))
  76:	c691                	beqz	a3,82 <matchhere+0x36>
  78:	02d70563          	beq	a4,a3,a2 <matchhere+0x56>
  7c:	fd270713          	addi	a4,a4,-46
  80:	c30d                	beqz	a4,a2 <matchhere+0x56>
}
  82:	60a2                	ld	ra,8(sp)
  84:	6402                	ld	s0,0(sp)
  86:	0141                	addi	sp,sp,16
  88:	8082                	ret
    return matchstar(re[0], re + 2, text);
  8a:	862e                	mv	a2,a1
  8c:	00250593          	addi	a1,a0,2
  90:	853a                	mv	a0,a4
  92:	f6fff0ef          	jal	0 <matchstar>
  96:	b7f5                	j	82 <matchhere+0x36>
    return *text == '\0';
  98:	0005c503          	lbu	a0,0(a1)
  9c:	00153513          	seqz	a0,a0
  a0:	b7cd                	j	82 <matchhere+0x36>
    return matchhere(re + 1, text + 1);
  a2:	0585                	addi	a1,a1,1
  a4:	00178513          	addi	a0,a5,1
  a8:	fa5ff0ef          	jal	4c <matchhere>
  ac:	bfd9                	j	82 <matchhere+0x36>
    return 1;
  ae:	4505                	li	a0,1
}
  b0:	8082                	ret

00000000000000b2 <match>:
{
  b2:	1101                	addi	sp,sp,-32
  b4:	ec06                	sd	ra,24(sp)
  b6:	e822                	sd	s0,16(sp)
  b8:	e426                	sd	s1,8(sp)
  ba:	e04a                	sd	s2,0(sp)
  bc:	1000                	addi	s0,sp,32
  be:	892a                	mv	s2,a0
  c0:	84ae                	mv	s1,a1
  if (re[0] == '^')
  c2:	00054703          	lbu	a4,0(a0)
  c6:	05e00793          	li	a5,94
  ca:	00f70c63          	beq	a4,a5,e2 <match+0x30>
    if (matchhere(re, text))
  ce:	85a6                	mv	a1,s1
  d0:	854a                	mv	a0,s2
  d2:	f7bff0ef          	jal	4c <matchhere>
  d6:	e911                	bnez	a0,ea <match+0x38>
  } while (*text++ != '\0');
  d8:	0485                	addi	s1,s1,1
  da:	fff4c783          	lbu	a5,-1(s1)
  de:	fbe5                	bnez	a5,ce <match+0x1c>
  e0:	a031                	j	ec <match+0x3a>
    return matchhere(re + 1, text);
  e2:	0505                	addi	a0,a0,1
  e4:	f69ff0ef          	jal	4c <matchhere>
  e8:	a011                	j	ec <match+0x3a>
      return 1;
  ea:	4505                	li	a0,1
}
  ec:	60e2                	ld	ra,24(sp)
  ee:	6442                	ld	s0,16(sp)
  f0:	64a2                	ld	s1,8(sp)
  f2:	6902                	ld	s2,0(sp)
  f4:	6105                	addi	sp,sp,32
  f6:	8082                	ret

00000000000000f8 <grep>:
{
  f8:	711d                	addi	sp,sp,-96
  fa:	ec86                	sd	ra,88(sp)
  fc:	e8a2                	sd	s0,80(sp)
  fe:	e4a6                	sd	s1,72(sp)
 100:	e0ca                	sd	s2,64(sp)
 102:	fc4e                	sd	s3,56(sp)
 104:	f852                	sd	s4,48(sp)
 106:	f456                	sd	s5,40(sp)
 108:	f05a                	sd	s6,32(sp)
 10a:	ec5e                	sd	s7,24(sp)
 10c:	e862                	sd	s8,16(sp)
 10e:	e466                	sd	s9,8(sp)
 110:	e06a                	sd	s10,0(sp)
 112:	1080                	addi	s0,sp,96
 114:	8aaa                	mv	s5,a0
 116:	8cae                	mv	s9,a1
  m = 0;
 118:	4b01                	li	s6,0
  while ((n = read(fd, buf + m, sizeof(buf) - m - 1)) > 0) {
 11a:	3ff00d13          	li	s10,1023
 11e:	00002b97          	auipc	s7,0x2
 122:	ef2b8b93          	addi	s7,s7,-270 # 2010 <buf>
    while ((q = strchr(p, '\n')) != 0) {
 126:	49a9                	li	s3,10
        write(1, p, q + 1 - p);
 128:	4c05                	li	s8,1
  while ((n = read(fd, buf + m, sizeof(buf) - m - 1)) > 0) {
 12a:	a82d                	j	164 <grep+0x6c>
      p = q + 1;
 12c:	00148913          	addi	s2,s1,1
    while ((q = strchr(p, '\n')) != 0) {
 130:	85ce                	mv	a1,s3
 132:	854a                	mv	a0,s2
 134:	1da000ef          	jal	30e <strchr>
 138:	84aa                	mv	s1,a0
 13a:	c11d                	beqz	a0,160 <grep+0x68>
      *q = 0;
 13c:	00048023          	sb	zero,0(s1)
      if (match(pattern, p)) {
 140:	85ca                	mv	a1,s2
 142:	8556                	mv	a0,s5
 144:	f6fff0ef          	jal	b2 <match>
 148:	d175                	beqz	a0,12c <grep+0x34>
        *q = '\n';
 14a:	01348023          	sb	s3,0(s1)
        write(1, p, q + 1 - p);
 14e:	00148613          	addi	a2,s1,1
 152:	4126063b          	subw	a2,a2,s2
 156:	85ca                	mv	a1,s2
 158:	8562                	mv	a0,s8
 15a:	3d8000ef          	jal	532 <write>
 15e:	b7f9                	j	12c <grep+0x34>
    if (m > 0) {
 160:	03604463          	bgtz	s6,188 <grep+0x90>
  while ((n = read(fd, buf + m, sizeof(buf) - m - 1)) > 0) {
 164:	416d063b          	subw	a2,s10,s6
 168:	016b85b3          	add	a1,s7,s6
 16c:	8566                	mv	a0,s9
 16e:	3bc000ef          	jal	52a <read>
 172:	02a05c63          	blez	a0,1aa <grep+0xb2>
    m += n;
 176:	00ab0a3b          	addw	s4,s6,a0
 17a:	8b52                	mv	s6,s4
    buf[m] = '\0';
 17c:	014b87b3          	add	a5,s7,s4
 180:	00078023          	sb	zero,0(a5)
    p = buf;
 184:	895e                	mv	s2,s7
    while ((q = strchr(p, '\n')) != 0) {
 186:	b76d                	j	130 <grep+0x38>
      m -= p - buf;
 188:	00002797          	auipc	a5,0x2
 18c:	e8878793          	addi	a5,a5,-376 # 2010 <buf>
 190:	40f907b3          	sub	a5,s2,a5
 194:	40fa063b          	subw	a2,s4,a5
 198:	8b32                	mv	s6,a2
      memmove(buf, p, m);
 19a:	85ca                	mv	a1,s2
 19c:	00002517          	auipc	a0,0x2
 1a0:	e7450513          	addi	a0,a0,-396 # 2010 <buf>
 1a4:	290000ef          	jal	434 <memmove>
 1a8:	bf75                	j	164 <grep+0x6c>
}
 1aa:	60e6                	ld	ra,88(sp)
 1ac:	6446                	ld	s0,80(sp)
 1ae:	64a6                	ld	s1,72(sp)
 1b0:	6906                	ld	s2,64(sp)
 1b2:	79e2                	ld	s3,56(sp)
 1b4:	7a42                	ld	s4,48(sp)
 1b6:	7aa2                	ld	s5,40(sp)
 1b8:	7b02                	ld	s6,32(sp)
 1ba:	6be2                	ld	s7,24(sp)
 1bc:	6c42                	ld	s8,16(sp)
 1be:	6ca2                	ld	s9,8(sp)
 1c0:	6d02                	ld	s10,0(sp)
 1c2:	6125                	addi	sp,sp,96
 1c4:	8082                	ret

00000000000001c6 <main>:
{
 1c6:	7179                	addi	sp,sp,-48
 1c8:	f406                	sd	ra,40(sp)
 1ca:	f022                	sd	s0,32(sp)
 1cc:	ec26                	sd	s1,24(sp)
 1ce:	e84a                	sd	s2,16(sp)
 1d0:	e44e                	sd	s3,8(sp)
 1d2:	e052                	sd	s4,0(sp)
 1d4:	1800                	addi	s0,sp,48
  if (argc <= 1) {
 1d6:	4785                	li	a5,1
 1d8:	04a7d663          	bge	a5,a0,224 <main+0x5e>
  pattern = argv[1];
 1dc:	0085ba03          	ld	s4,8(a1)
  if (argc <= 2) {
 1e0:	4789                	li	a5,2
 1e2:	04a7db63          	bge	a5,a0,238 <main+0x72>
 1e6:	01058913          	addi	s2,a1,16
 1ea:	ffd5099b          	addiw	s3,a0,-3
 1ee:	02099793          	slli	a5,s3,0x20
 1f2:	01d7d993          	srli	s3,a5,0x1d
 1f6:	05e1                	addi	a1,a1,24
 1f8:	99ae                	add	s3,s3,a1
    if ((fd = open(argv[i], O_RDONLY)) < 0) {
 1fa:	4581                	li	a1,0
 1fc:	00093503          	ld	a0,0(s2)
 200:	352000ef          	jal	552 <open>
 204:	84aa                	mv	s1,a0
 206:	04054063          	bltz	a0,246 <main+0x80>
    grep(pattern, fd);
 20a:	85aa                	mv	a1,a0
 20c:	8552                	mv	a0,s4
 20e:	eebff0ef          	jal	f8 <grep>
    close(fd);
 212:	8526                	mv	a0,s1
 214:	326000ef          	jal	53a <close>
  for (i = 2; i < argc; i++) {
 218:	0921                	addi	s2,s2,8
 21a:	ff3910e3          	bne	s2,s3,1fa <main+0x34>
  exit(0);
 21e:	4501                	li	a0,0
 220:	2f2000ef          	jal	512 <exit>
    fprintf(2, "usage: grep pattern [file ...]\n");
 224:	00001597          	auipc	a1,0x1
 228:	96c58593          	addi	a1,a1,-1684 # b90 <malloc+0xfe>
 22c:	4509                	li	a0,2
 22e:	782000ef          	jal	9b0 <fprintf>
    exit(1);
 232:	4505                	li	a0,1
 234:	2de000ef          	jal	512 <exit>
    grep(pattern, 0);
 238:	4581                	li	a1,0
 23a:	8552                	mv	a0,s4
 23c:	ebdff0ef          	jal	f8 <grep>
    exit(0);
 240:	4501                	li	a0,0
 242:	2d0000ef          	jal	512 <exit>
      printf("grep: cannot open %s\n", argv[i]);
 246:	00093583          	ld	a1,0(s2)
 24a:	00001517          	auipc	a0,0x1
 24e:	96650513          	addi	a0,a0,-1690 # bb0 <malloc+0x11e>
 252:	788000ef          	jal	9da <printf>
      exit(1);
 256:	4505                	li	a0,1
 258:	2ba000ef          	jal	512 <exit>

000000000000025c <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 25c:	1141                	addi	sp,sp,-16
 25e:	e406                	sd	ra,8(sp)
 260:	e022                	sd	s0,0(sp)
 262:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 264:	f63ff0ef          	jal	1c6 <main>
  exit(r);
 268:	2aa000ef          	jal	512 <exit>

000000000000026c <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 26c:	1141                	addi	sp,sp,-16
 26e:	e406                	sd	ra,8(sp)
 270:	e022                	sd	s0,0(sp)
 272:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 274:	87aa                	mv	a5,a0
 276:	0585                	addi	a1,a1,1
 278:	0785                	addi	a5,a5,1
 27a:	fff5c703          	lbu	a4,-1(a1)
 27e:	fee78fa3          	sb	a4,-1(a5)
 282:	fb75                	bnez	a4,276 <strcpy+0xa>
    ;
  return os;
}
 284:	60a2                	ld	ra,8(sp)
 286:	6402                	ld	s0,0(sp)
 288:	0141                	addi	sp,sp,16
 28a:	8082                	ret

000000000000028c <strcmp>:

int
strcmp(const char *p, const char *q)
{
 28c:	1141                	addi	sp,sp,-16
 28e:	e406                	sd	ra,8(sp)
 290:	e022                	sd	s0,0(sp)
 292:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 294:	00054783          	lbu	a5,0(a0)
 298:	cb91                	beqz	a5,2ac <strcmp+0x20>
 29a:	0005c703          	lbu	a4,0(a1)
 29e:	00f71763          	bne	a4,a5,2ac <strcmp+0x20>
    p++, q++;
 2a2:	0505                	addi	a0,a0,1
 2a4:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 2a6:	00054783          	lbu	a5,0(a0)
 2aa:	fbe5                	bnez	a5,29a <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 2ac:	0005c503          	lbu	a0,0(a1)
}
 2b0:	40a7853b          	subw	a0,a5,a0
 2b4:	60a2                	ld	ra,8(sp)
 2b6:	6402                	ld	s0,0(sp)
 2b8:	0141                	addi	sp,sp,16
 2ba:	8082                	ret

00000000000002bc <strlen>:

uint
strlen(const char *s)
{
 2bc:	1141                	addi	sp,sp,-16
 2be:	e406                	sd	ra,8(sp)
 2c0:	e022                	sd	s0,0(sp)
 2c2:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 2c4:	00054783          	lbu	a5,0(a0)
 2c8:	cf91                	beqz	a5,2e4 <strlen+0x28>
 2ca:	00150793          	addi	a5,a0,1
 2ce:	86be                	mv	a3,a5
 2d0:	0785                	addi	a5,a5,1
 2d2:	fff7c703          	lbu	a4,-1(a5)
 2d6:	ff65                	bnez	a4,2ce <strlen+0x12>
 2d8:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 2dc:	60a2                	ld	ra,8(sp)
 2de:	6402                	ld	s0,0(sp)
 2e0:	0141                	addi	sp,sp,16
 2e2:	8082                	ret
  for (n = 0; s[n]; n++)
 2e4:	4501                	li	a0,0
 2e6:	bfdd                	j	2dc <strlen+0x20>

00000000000002e8 <memset>:

void *
memset(void *dst, int c, uint n)
{
 2e8:	1141                	addi	sp,sp,-16
 2ea:	e406                	sd	ra,8(sp)
 2ec:	e022                	sd	s0,0(sp)
 2ee:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 2f0:	ca19                	beqz	a2,306 <memset+0x1e>
 2f2:	87aa                	mv	a5,a0
 2f4:	1602                	slli	a2,a2,0x20
 2f6:	9201                	srli	a2,a2,0x20
 2f8:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 2fc:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 300:	0785                	addi	a5,a5,1
 302:	fee79de3          	bne	a5,a4,2fc <memset+0x14>
  }
  return dst;
}
 306:	60a2                	ld	ra,8(sp)
 308:	6402                	ld	s0,0(sp)
 30a:	0141                	addi	sp,sp,16
 30c:	8082                	ret

000000000000030e <strchr>:

char *
strchr(const char *s, char c)
{
 30e:	1141                	addi	sp,sp,-16
 310:	e406                	sd	ra,8(sp)
 312:	e022                	sd	s0,0(sp)
 314:	0800                	addi	s0,sp,16
  for (; *s; s++)
 316:	00054783          	lbu	a5,0(a0)
 31a:	cf81                	beqz	a5,332 <strchr+0x24>
    if (*s == c)
 31c:	00f58763          	beq	a1,a5,32a <strchr+0x1c>
  for (; *s; s++)
 320:	0505                	addi	a0,a0,1
 322:	00054783          	lbu	a5,0(a0)
 326:	fbfd                	bnez	a5,31c <strchr+0xe>
      return (char *)s;
  return 0;
 328:	4501                	li	a0,0
}
 32a:	60a2                	ld	ra,8(sp)
 32c:	6402                	ld	s0,0(sp)
 32e:	0141                	addi	sp,sp,16
 330:	8082                	ret
  return 0;
 332:	4501                	li	a0,0
 334:	bfdd                	j	32a <strchr+0x1c>

0000000000000336 <gets>:

char *
gets(char *buf, int max)
{
 336:	711d                	addi	sp,sp,-96
 338:	ec86                	sd	ra,88(sp)
 33a:	e8a2                	sd	s0,80(sp)
 33c:	e4a6                	sd	s1,72(sp)
 33e:	e0ca                	sd	s2,64(sp)
 340:	fc4e                	sd	s3,56(sp)
 342:	f852                	sd	s4,48(sp)
 344:	f456                	sd	s5,40(sp)
 346:	f05a                	sd	s6,32(sp)
 348:	ec5e                	sd	s7,24(sp)
 34a:	e862                	sd	s8,16(sp)
 34c:	1080                	addi	s0,sp,96
 34e:	8baa                	mv	s7,a0
 350:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 352:	892a                	mv	s2,a0
 354:	4481                	li	s1,0
    cc = read(0, &c, 1);
 356:	faf40b13          	addi	s6,s0,-81
 35a:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 35c:	8c26                	mv	s8,s1
 35e:	0014899b          	addiw	s3,s1,1
 362:	84ce                	mv	s1,s3
 364:	0349d463          	bge	s3,s4,38c <gets+0x56>
    cc = read(0, &c, 1);
 368:	8656                	mv	a2,s5
 36a:	85da                	mv	a1,s6
 36c:	4501                	li	a0,0
 36e:	1bc000ef          	jal	52a <read>
    if (cc < 1)
 372:	00a05d63          	blez	a0,38c <gets+0x56>
      break;
    buf[i++] = c;
 376:	faf44783          	lbu	a5,-81(s0)
 37a:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 37e:	0905                	addi	s2,s2,1
 380:	ff678713          	addi	a4,a5,-10
 384:	c319                	beqz	a4,38a <gets+0x54>
 386:	17cd                	addi	a5,a5,-13
 388:	fbf1                	bnez	a5,35c <gets+0x26>
    buf[i++] = c;
 38a:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 38c:	9c5e                	add	s8,s8,s7
 38e:	000c0023          	sb	zero,0(s8)
  return buf;
}
 392:	855e                	mv	a0,s7
 394:	60e6                	ld	ra,88(sp)
 396:	6446                	ld	s0,80(sp)
 398:	64a6                	ld	s1,72(sp)
 39a:	6906                	ld	s2,64(sp)
 39c:	79e2                	ld	s3,56(sp)
 39e:	7a42                	ld	s4,48(sp)
 3a0:	7aa2                	ld	s5,40(sp)
 3a2:	7b02                	ld	s6,32(sp)
 3a4:	6be2                	ld	s7,24(sp)
 3a6:	6c42                	ld	s8,16(sp)
 3a8:	6125                	addi	sp,sp,96
 3aa:	8082                	ret

00000000000003ac <stat>:

int
stat(const char *n, struct stat *st)
{
 3ac:	1101                	addi	sp,sp,-32
 3ae:	ec06                	sd	ra,24(sp)
 3b0:	e822                	sd	s0,16(sp)
 3b2:	e04a                	sd	s2,0(sp)
 3b4:	1000                	addi	s0,sp,32
 3b6:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 3b8:	4581                	li	a1,0
 3ba:	198000ef          	jal	552 <open>
  if (fd < 0)
 3be:	02054263          	bltz	a0,3e2 <stat+0x36>
 3c2:	e426                	sd	s1,8(sp)
 3c4:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 3c6:	85ca                	mv	a1,s2
 3c8:	1a2000ef          	jal	56a <fstat>
 3cc:	892a                	mv	s2,a0
  close(fd);
 3ce:	8526                	mv	a0,s1
 3d0:	16a000ef          	jal	53a <close>
  return r;
 3d4:	64a2                	ld	s1,8(sp)
}
 3d6:	854a                	mv	a0,s2
 3d8:	60e2                	ld	ra,24(sp)
 3da:	6442                	ld	s0,16(sp)
 3dc:	6902                	ld	s2,0(sp)
 3de:	6105                	addi	sp,sp,32
 3e0:	8082                	ret
    return -1;
 3e2:	57fd                	li	a5,-1
 3e4:	893e                	mv	s2,a5
 3e6:	bfc5                	j	3d6 <stat+0x2a>

00000000000003e8 <atoi>:

int
atoi(const char *s)
{
 3e8:	1141                	addi	sp,sp,-16
 3ea:	e406                	sd	ra,8(sp)
 3ec:	e022                	sd	s0,0(sp)
 3ee:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 3f0:	00054683          	lbu	a3,0(a0)
 3f4:	fd06879b          	addiw	a5,a3,-48
 3f8:	0ff7f793          	zext.b	a5,a5
 3fc:	4625                	li	a2,9
 3fe:	02f66963          	bltu	a2,a5,430 <atoi+0x48>
 402:	872a                	mv	a4,a0
  n = 0;
 404:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 406:	0705                	addi	a4,a4,1
 408:	0025179b          	slliw	a5,a0,0x2
 40c:	9fa9                	addw	a5,a5,a0
 40e:	0017979b          	slliw	a5,a5,0x1
 412:	9fb5                	addw	a5,a5,a3
 414:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 418:	00074683          	lbu	a3,0(a4)
 41c:	fd06879b          	addiw	a5,a3,-48
 420:	0ff7f793          	zext.b	a5,a5
 424:	fef671e3          	bgeu	a2,a5,406 <atoi+0x1e>
  return n;
}
 428:	60a2                	ld	ra,8(sp)
 42a:	6402                	ld	s0,0(sp)
 42c:	0141                	addi	sp,sp,16
 42e:	8082                	ret
  n = 0;
 430:	4501                	li	a0,0
 432:	bfdd                	j	428 <atoi+0x40>

0000000000000434 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 434:	1141                	addi	sp,sp,-16
 436:	e406                	sd	ra,8(sp)
 438:	e022                	sd	s0,0(sp)
 43a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 43c:	02b57563          	bgeu	a0,a1,466 <memmove+0x32>
    while (n-- > 0)
 440:	00c05f63          	blez	a2,45e <memmove+0x2a>
 444:	1602                	slli	a2,a2,0x20
 446:	9201                	srli	a2,a2,0x20
 448:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 44c:	872a                	mv	a4,a0
      *dst++ = *src++;
 44e:	0585                	addi	a1,a1,1
 450:	0705                	addi	a4,a4,1
 452:	fff5c683          	lbu	a3,-1(a1)
 456:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 45a:	fee79ae3          	bne	a5,a4,44e <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 45e:	60a2                	ld	ra,8(sp)
 460:	6402                	ld	s0,0(sp)
 462:	0141                	addi	sp,sp,16
 464:	8082                	ret
    while (n-- > 0)
 466:	fec05ce3          	blez	a2,45e <memmove+0x2a>
    dst += n;
 46a:	00c50733          	add	a4,a0,a2
    src += n;
 46e:	95b2                	add	a1,a1,a2
 470:	fff6079b          	addiw	a5,a2,-1
 474:	1782                	slli	a5,a5,0x20
 476:	9381                	srli	a5,a5,0x20
 478:	fff7c793          	not	a5,a5
 47c:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 47e:	15fd                	addi	a1,a1,-1
 480:	177d                	addi	a4,a4,-1
 482:	0005c683          	lbu	a3,0(a1)
 486:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 48a:	fef71ae3          	bne	a4,a5,47e <memmove+0x4a>
 48e:	bfc1                	j	45e <memmove+0x2a>

0000000000000490 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 490:	1141                	addi	sp,sp,-16
 492:	e406                	sd	ra,8(sp)
 494:	e022                	sd	s0,0(sp)
 496:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 498:	c61d                	beqz	a2,4c6 <memcmp+0x36>
 49a:	1602                	slli	a2,a2,0x20
 49c:	9201                	srli	a2,a2,0x20
 49e:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 4a2:	00054783          	lbu	a5,0(a0)
 4a6:	0005c703          	lbu	a4,0(a1)
 4aa:	00e79863          	bne	a5,a4,4ba <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 4ae:	0505                	addi	a0,a0,1
    p2++;
 4b0:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 4b2:	fed518e3          	bne	a0,a3,4a2 <memcmp+0x12>
  }
  return 0;
 4b6:	4501                	li	a0,0
 4b8:	a019                	j	4be <memcmp+0x2e>
      return *p1 - *p2;
 4ba:	40e7853b          	subw	a0,a5,a4
}
 4be:	60a2                	ld	ra,8(sp)
 4c0:	6402                	ld	s0,0(sp)
 4c2:	0141                	addi	sp,sp,16
 4c4:	8082                	ret
  return 0;
 4c6:	4501                	li	a0,0
 4c8:	bfdd                	j	4be <memcmp+0x2e>

00000000000004ca <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 4ca:	1141                	addi	sp,sp,-16
 4cc:	e406                	sd	ra,8(sp)
 4ce:	e022                	sd	s0,0(sp)
 4d0:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 4d2:	f63ff0ef          	jal	434 <memmove>
}
 4d6:	60a2                	ld	ra,8(sp)
 4d8:	6402                	ld	s0,0(sp)
 4da:	0141                	addi	sp,sp,16
 4dc:	8082                	ret

00000000000004de <sbrk>:

char *
sbrk(int n)
{
 4de:	1141                	addi	sp,sp,-16
 4e0:	e406                	sd	ra,8(sp)
 4e2:	e022                	sd	s0,0(sp)
 4e4:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 4e6:	4585                	li	a1,1
 4e8:	0b2000ef          	jal	59a <sys_sbrk>
}
 4ec:	60a2                	ld	ra,8(sp)
 4ee:	6402                	ld	s0,0(sp)
 4f0:	0141                	addi	sp,sp,16
 4f2:	8082                	ret

00000000000004f4 <sbrklazy>:

char *
sbrklazy(int n)
{
 4f4:	1141                	addi	sp,sp,-16
 4f6:	e406                	sd	ra,8(sp)
 4f8:	e022                	sd	s0,0(sp)
 4fa:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 4fc:	4589                	li	a1,2
 4fe:	09c000ef          	jal	59a <sys_sbrk>
}
 502:	60a2                	ld	ra,8(sp)
 504:	6402                	ld	s0,0(sp)
 506:	0141                	addi	sp,sp,16
 508:	8082                	ret

000000000000050a <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 50a:	4885                	li	a7,1
 ecall
 50c:	00000073          	ecall
 ret
 510:	8082                	ret

0000000000000512 <exit>:
.global exit
exit:
 li a7, SYS_exit
 512:	4889                	li	a7,2
 ecall
 514:	00000073          	ecall
 ret
 518:	8082                	ret

000000000000051a <wait>:
.global wait
wait:
 li a7, SYS_wait
 51a:	488d                	li	a7,3
 ecall
 51c:	00000073          	ecall
 ret
 520:	8082                	ret

0000000000000522 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 522:	4891                	li	a7,4
 ecall
 524:	00000073          	ecall
 ret
 528:	8082                	ret

000000000000052a <read>:
.global read
read:
 li a7, SYS_read
 52a:	4895                	li	a7,5
 ecall
 52c:	00000073          	ecall
 ret
 530:	8082                	ret

0000000000000532 <write>:
.global write
write:
 li a7, SYS_write
 532:	48c1                	li	a7,16
 ecall
 534:	00000073          	ecall
 ret
 538:	8082                	ret

000000000000053a <close>:
.global close
close:
 li a7, SYS_close
 53a:	48d5                	li	a7,21
 ecall
 53c:	00000073          	ecall
 ret
 540:	8082                	ret

0000000000000542 <kill>:
.global kill
kill:
 li a7, SYS_kill
 542:	4899                	li	a7,6
 ecall
 544:	00000073          	ecall
 ret
 548:	8082                	ret

000000000000054a <exec>:
.global exec
exec:
 li a7, SYS_exec
 54a:	489d                	li	a7,7
 ecall
 54c:	00000073          	ecall
 ret
 550:	8082                	ret

0000000000000552 <open>:
.global open
open:
 li a7, SYS_open
 552:	48bd                	li	a7,15
 ecall
 554:	00000073          	ecall
 ret
 558:	8082                	ret

000000000000055a <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 55a:	48c5                	li	a7,17
 ecall
 55c:	00000073          	ecall
 ret
 560:	8082                	ret

0000000000000562 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 562:	48c9                	li	a7,18
 ecall
 564:	00000073          	ecall
 ret
 568:	8082                	ret

000000000000056a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 56a:	48a1                	li	a7,8
 ecall
 56c:	00000073          	ecall
 ret
 570:	8082                	ret

0000000000000572 <link>:
.global link
link:
 li a7, SYS_link
 572:	48cd                	li	a7,19
 ecall
 574:	00000073          	ecall
 ret
 578:	8082                	ret

000000000000057a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 57a:	48d1                	li	a7,20
 ecall
 57c:	00000073          	ecall
 ret
 580:	8082                	ret

0000000000000582 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 582:	48a5                	li	a7,9
 ecall
 584:	00000073          	ecall
 ret
 588:	8082                	ret

000000000000058a <dup>:
.global dup
dup:
 li a7, SYS_dup
 58a:	48a9                	li	a7,10
 ecall
 58c:	00000073          	ecall
 ret
 590:	8082                	ret

0000000000000592 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 592:	48ad                	li	a7,11
 ecall
 594:	00000073          	ecall
 ret
 598:	8082                	ret

000000000000059a <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 59a:	48b1                	li	a7,12
 ecall
 59c:	00000073          	ecall
 ret
 5a0:	8082                	ret

00000000000005a2 <pause>:
.global pause
pause:
 li a7, SYS_pause
 5a2:	48b5                	li	a7,13
 ecall
 5a4:	00000073          	ecall
 ret
 5a8:	8082                	ret

00000000000005aa <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 5aa:	48b9                	li	a7,14
 ecall
 5ac:	00000073          	ecall
 ret
 5b0:	8082                	ret

00000000000005b2 <sync>:
.global sync
sync:
 li a7, SYS_sync
 5b2:	48d9                	li	a7,22
 ecall
 5b4:	00000073          	ecall
 ret
 5b8:	8082                	ret

00000000000005ba <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
 5ba:	48dd                	li	a7,23
 ecall
 5bc:	00000073          	ecall
 ret
 5c0:	8082                	ret

00000000000005c2 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
 5c2:	48e1                	li	a7,24
 ecall
 5c4:	00000073          	ecall
 ret
 5c8:	8082                	ret

00000000000005ca <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
 5ca:	48e5                	li	a7,25
 ecall
 5cc:	00000073          	ecall
 ret
 5d0:	8082                	ret

00000000000005d2 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
 5d2:	48e9                	li	a7,26
 ecall
 5d4:	00000073          	ecall
 ret
 5d8:	8082                	ret

00000000000005da <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
 5da:	48ed                	li	a7,27
 ecall
 5dc:	00000073          	ecall
 ret
 5e0:	8082                	ret

00000000000005e2 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
 5e2:	48f1                	li	a7,28
 ecall
 5e4:	00000073          	ecall
 ret
 5e8:	8082                	ret

00000000000005ea <klog>:
.global klog
klog:
 li a7, SYS_klog
 5ea:	48f5                	li	a7,29
 ecall
 5ec:	00000073          	ecall
 ret
 5f0:	8082                	ret

00000000000005f2 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
 5f2:	48f9                	li	a7,30
 ecall
 5f4:	00000073          	ecall
 ret
 5f8:	8082                	ret

00000000000005fa <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
 5fa:	48fd                	li	a7,31
 ecall
 5fc:	00000073          	ecall
 ret
 600:	8082                	ret

0000000000000602 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
 602:	02000893          	li	a7,32
 ecall
 606:	00000073          	ecall
 ret
 60a:	8082                	ret

000000000000060c <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
 60c:	02100893          	li	a7,33
 ecall
 610:	00000073          	ecall
 ret
 614:	8082                	ret

0000000000000616 <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
 616:	02200893          	li	a7,34
 ecall
 61a:	00000073          	ecall
 ret
 61e:	8082                	ret

0000000000000620 <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
 620:	02300893          	li	a7,35
 ecall
 624:	00000073          	ecall
 ret
 628:	8082                	ret

000000000000062a <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
 62a:	02400893          	li	a7,36
 ecall
 62e:	00000073          	ecall
 ret
 632:	8082                	ret

0000000000000634 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 634:	1101                	addi	sp,sp,-32
 636:	ec06                	sd	ra,24(sp)
 638:	e822                	sd	s0,16(sp)
 63a:	1000                	addi	s0,sp,32
 63c:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 640:	4605                	li	a2,1
 642:	fef40593          	addi	a1,s0,-17
 646:	eedff0ef          	jal	532 <write>
}
 64a:	60e2                	ld	ra,24(sp)
 64c:	6442                	ld	s0,16(sp)
 64e:	6105                	addi	sp,sp,32
 650:	8082                	ret

0000000000000652 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 652:	715d                	addi	sp,sp,-80
 654:	e486                	sd	ra,72(sp)
 656:	e0a2                	sd	s0,64(sp)
 658:	f84a                	sd	s2,48(sp)
 65a:	f44e                	sd	s3,40(sp)
 65c:	0880                	addi	s0,sp,80
 65e:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 660:	c6d1                	beqz	a3,6ec <printint+0x9a>
 662:	0805d563          	bgez	a1,6ec <printint+0x9a>
    neg = 1;
    x = -xx;
 666:	40b005b3          	neg	a1,a1
    neg = 1;
 66a:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 66c:	fb840993          	addi	s3,s0,-72
  neg = 0;
 670:	86ce                	mv	a3,s3
  i = 0;
 672:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 674:	00000817          	auipc	a6,0x0
 678:	55c80813          	addi	a6,a6,1372 # bd0 <digits>
 67c:	88ba                	mv	a7,a4
 67e:	0017051b          	addiw	a0,a4,1
 682:	872a                	mv	a4,a0
 684:	02c5f7b3          	remu	a5,a1,a2
 688:	97c2                	add	a5,a5,a6
 68a:	0007c783          	lbu	a5,0(a5)
 68e:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 692:	87ae                	mv	a5,a1
 694:	02c5d5b3          	divu	a1,a1,a2
 698:	0685                	addi	a3,a3,1
 69a:	fec7f1e3          	bgeu	a5,a2,67c <printint+0x2a>
  if (neg)
 69e:	00030c63          	beqz	t1,6b6 <printint+0x64>
    buf[i++] = '-';
 6a2:	fd050793          	addi	a5,a0,-48
 6a6:	00878533          	add	a0,a5,s0
 6aa:	02d00793          	li	a5,45
 6ae:	fef50423          	sb	a5,-24(a0)
 6b2:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 6b6:	02e05563          	blez	a4,6e0 <printint+0x8e>
 6ba:	fc26                	sd	s1,56(sp)
 6bc:	377d                	addiw	a4,a4,-1
 6be:	00e984b3          	add	s1,s3,a4
 6c2:	19fd                	addi	s3,s3,-1
 6c4:	99ba                	add	s3,s3,a4
 6c6:	1702                	slli	a4,a4,0x20
 6c8:	9301                	srli	a4,a4,0x20
 6ca:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 6ce:	0004c583          	lbu	a1,0(s1)
 6d2:	854a                	mv	a0,s2
 6d4:	f61ff0ef          	jal	634 <putc>
  while (--i >= 0)
 6d8:	14fd                	addi	s1,s1,-1
 6da:	ff349ae3          	bne	s1,s3,6ce <printint+0x7c>
 6de:	74e2                	ld	s1,56(sp)
}
 6e0:	60a6                	ld	ra,72(sp)
 6e2:	6406                	ld	s0,64(sp)
 6e4:	7942                	ld	s2,48(sp)
 6e6:	79a2                	ld	s3,40(sp)
 6e8:	6161                	addi	sp,sp,80
 6ea:	8082                	ret
  neg = 0;
 6ec:	4301                	li	t1,0
 6ee:	bfbd                	j	66c <printint+0x1a>

00000000000006f0 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 6f0:	711d                	addi	sp,sp,-96
 6f2:	ec86                	sd	ra,88(sp)
 6f4:	e8a2                	sd	s0,80(sp)
 6f6:	e4a6                	sd	s1,72(sp)
 6f8:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 6fa:	0005c483          	lbu	s1,0(a1)
 6fe:	22048363          	beqz	s1,924 <vprintf+0x234>
 702:	e0ca                	sd	s2,64(sp)
 704:	fc4e                	sd	s3,56(sp)
 706:	f852                	sd	s4,48(sp)
 708:	f456                	sd	s5,40(sp)
 70a:	f05a                	sd	s6,32(sp)
 70c:	ec5e                	sd	s7,24(sp)
 70e:	e862                	sd	s8,16(sp)
 710:	8b2a                	mv	s6,a0
 712:	8a2e                	mv	s4,a1
 714:	8bb2                	mv	s7,a2
  state = 0;
 716:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 718:	4901                	li	s2,0
 71a:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 71c:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 720:	06400c13          	li	s8,100
 724:	a00d                	j	746 <vprintf+0x56>
        putc(fd, c0);
 726:	85a6                	mv	a1,s1
 728:	855a                	mv	a0,s6
 72a:	f0bff0ef          	jal	634 <putc>
 72e:	a019                	j	734 <vprintf+0x44>
    } else if (state == '%') {
 730:	03598363          	beq	s3,s5,756 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 734:	0019079b          	addiw	a5,s2,1
 738:	893e                	mv	s2,a5
 73a:	873e                	mv	a4,a5
 73c:	97d2                	add	a5,a5,s4
 73e:	0007c483          	lbu	s1,0(a5)
 742:	1c048a63          	beqz	s1,916 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 746:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 74a:	fe0993e3          	bnez	s3,730 <vprintf+0x40>
      if (c0 == '%') {
 74e:	fd579ce3          	bne	a5,s5,726 <vprintf+0x36>
        state = '%';
 752:	89be                	mv	s3,a5
 754:	b7c5                	j	734 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 756:	00ea06b3          	add	a3,s4,a4
 75a:	0016c603          	lbu	a2,1(a3)
      if (c1)
 75e:	1c060863          	beqz	a2,92e <vprintf+0x23e>
      if (c0 == 'd') {
 762:	03878763          	beq	a5,s8,790 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 766:	f9478693          	addi	a3,a5,-108
 76a:	0016b693          	seqz	a3,a3
 76e:	f9c60593          	addi	a1,a2,-100
 772:	e99d                	bnez	a1,7a8 <vprintf+0xb8>
 774:	ca95                	beqz	a3,7a8 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 776:	008b8493          	addi	s1,s7,8
 77a:	4685                	li	a3,1
 77c:	4629                	li	a2,10
 77e:	000bb583          	ld	a1,0(s7)
 782:	855a                	mv	a0,s6
 784:	ecfff0ef          	jal	652 <printint>
        i += 1;
 788:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 78a:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 78c:	4981                	li	s3,0
 78e:	b75d                	j	734 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 790:	008b8493          	addi	s1,s7,8
 794:	4685                	li	a3,1
 796:	4629                	li	a2,10
 798:	000ba583          	lw	a1,0(s7)
 79c:	855a                	mv	a0,s6
 79e:	eb5ff0ef          	jal	652 <printint>
 7a2:	8ba6                	mv	s7,s1
      state = 0;
 7a4:	4981                	li	s3,0
 7a6:	b779                	j	734 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 7a8:	9752                	add	a4,a4,s4
 7aa:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 7ae:	f9460713          	addi	a4,a2,-108
 7b2:	00173713          	seqz	a4,a4
 7b6:	8f75                	and	a4,a4,a3
 7b8:	f9c58513          	addi	a0,a1,-100
 7bc:	18051363          	bnez	a0,942 <vprintf+0x252>
 7c0:	18070163          	beqz	a4,942 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 7c4:	008b8493          	addi	s1,s7,8
 7c8:	4685                	li	a3,1
 7ca:	4629                	li	a2,10
 7cc:	000bb583          	ld	a1,0(s7)
 7d0:	855a                	mv	a0,s6
 7d2:	e81ff0ef          	jal	652 <printint>
        i += 2;
 7d6:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 7d8:	8ba6                	mv	s7,s1
      state = 0;
 7da:	4981                	li	s3,0
        i += 2;
 7dc:	bfa1                	j	734 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 7de:	008b8493          	addi	s1,s7,8
 7e2:	4681                	li	a3,0
 7e4:	4629                	li	a2,10
 7e6:	000be583          	lwu	a1,0(s7)
 7ea:	855a                	mv	a0,s6
 7ec:	e67ff0ef          	jal	652 <printint>
 7f0:	8ba6                	mv	s7,s1
      state = 0;
 7f2:	4981                	li	s3,0
 7f4:	b781                	j	734 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7f6:	008b8493          	addi	s1,s7,8
 7fa:	4681                	li	a3,0
 7fc:	4629                	li	a2,10
 7fe:	000bb583          	ld	a1,0(s7)
 802:	855a                	mv	a0,s6
 804:	e4fff0ef          	jal	652 <printint>
        i += 1;
 808:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 80a:	8ba6                	mv	s7,s1
      state = 0;
 80c:	4981                	li	s3,0
 80e:	b71d                	j	734 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 810:	008b8493          	addi	s1,s7,8
 814:	4681                	li	a3,0
 816:	4629                	li	a2,10
 818:	000bb583          	ld	a1,0(s7)
 81c:	855a                	mv	a0,s6
 81e:	e35ff0ef          	jal	652 <printint>
        i += 2;
 822:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 824:	8ba6                	mv	s7,s1
      state = 0;
 826:	4981                	li	s3,0
        i += 2;
 828:	b731                	j	734 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 82a:	008b8493          	addi	s1,s7,8
 82e:	4681                	li	a3,0
 830:	4641                	li	a2,16
 832:	000be583          	lwu	a1,0(s7)
 836:	855a                	mv	a0,s6
 838:	e1bff0ef          	jal	652 <printint>
 83c:	8ba6                	mv	s7,s1
      state = 0;
 83e:	4981                	li	s3,0
 840:	bdd5                	j	734 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 842:	008b8493          	addi	s1,s7,8
 846:	4681                	li	a3,0
 848:	4641                	li	a2,16
 84a:	000bb583          	ld	a1,0(s7)
 84e:	855a                	mv	a0,s6
 850:	e03ff0ef          	jal	652 <printint>
        i += 1;
 854:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 856:	8ba6                	mv	s7,s1
      state = 0;
 858:	4981                	li	s3,0
 85a:	bde9                	j	734 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 85c:	008b8493          	addi	s1,s7,8
 860:	4681                	li	a3,0
 862:	4641                	li	a2,16
 864:	000bb583          	ld	a1,0(s7)
 868:	855a                	mv	a0,s6
 86a:	de9ff0ef          	jal	652 <printint>
        i += 2;
 86e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 870:	8ba6                	mv	s7,s1
      state = 0;
 872:	4981                	li	s3,0
        i += 2;
 874:	b5c1                	j	734 <vprintf+0x44>
 876:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 878:	008b8793          	addi	a5,s7,8
 87c:	8cbe                	mv	s9,a5
 87e:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 882:	03000593          	li	a1,48
 886:	855a                	mv	a0,s6
 888:	dadff0ef          	jal	634 <putc>
  putc(fd, 'x');
 88c:	07800593          	li	a1,120
 890:	855a                	mv	a0,s6
 892:	da3ff0ef          	jal	634 <putc>
 896:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 898:	00000b97          	auipc	s7,0x0
 89c:	338b8b93          	addi	s7,s7,824 # bd0 <digits>
 8a0:	03c9d793          	srli	a5,s3,0x3c
 8a4:	97de                	add	a5,a5,s7
 8a6:	0007c583          	lbu	a1,0(a5)
 8aa:	855a                	mv	a0,s6
 8ac:	d89ff0ef          	jal	634 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 8b0:	0992                	slli	s3,s3,0x4
 8b2:	34fd                	addiw	s1,s1,-1
 8b4:	f4f5                	bnez	s1,8a0 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 8b6:	8be6                	mv	s7,s9
      state = 0;
 8b8:	4981                	li	s3,0
 8ba:	6ca2                	ld	s9,8(sp)
 8bc:	bda5                	j	734 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 8be:	008b8493          	addi	s1,s7,8
 8c2:	000bc583          	lbu	a1,0(s7)
 8c6:	855a                	mv	a0,s6
 8c8:	d6dff0ef          	jal	634 <putc>
 8cc:	8ba6                	mv	s7,s1
      state = 0;
 8ce:	4981                	li	s3,0
 8d0:	b595                	j	734 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 8d2:	008b8993          	addi	s3,s7,8
 8d6:	000bb483          	ld	s1,0(s7)
 8da:	cc91                	beqz	s1,8f6 <vprintf+0x206>
        for (; *s; s++)
 8dc:	0004c583          	lbu	a1,0(s1)
 8e0:	c985                	beqz	a1,910 <vprintf+0x220>
          putc(fd, *s);
 8e2:	855a                	mv	a0,s6
 8e4:	d51ff0ef          	jal	634 <putc>
        for (; *s; s++)
 8e8:	0485                	addi	s1,s1,1
 8ea:	0004c583          	lbu	a1,0(s1)
 8ee:	f9f5                	bnez	a1,8e2 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 8f0:	8bce                	mv	s7,s3
      state = 0;
 8f2:	4981                	li	s3,0
 8f4:	b581                	j	734 <vprintf+0x44>
          s = "(null)";
 8f6:	00000497          	auipc	s1,0x0
 8fa:	2d248493          	addi	s1,s1,722 # bc8 <malloc+0x136>
        for (; *s; s++)
 8fe:	02800593          	li	a1,40
 902:	b7c5                	j	8e2 <vprintf+0x1f2>
        putc(fd, '%');
 904:	85be                	mv	a1,a5
 906:	855a                	mv	a0,s6
 908:	d2dff0ef          	jal	634 <putc>
      state = 0;
 90c:	4981                	li	s3,0
 90e:	b51d                	j	734 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 910:	8bce                	mv	s7,s3
      state = 0;
 912:	4981                	li	s3,0
 914:	b505                	j	734 <vprintf+0x44>
 916:	6906                	ld	s2,64(sp)
 918:	79e2                	ld	s3,56(sp)
 91a:	7a42                	ld	s4,48(sp)
 91c:	7aa2                	ld	s5,40(sp)
 91e:	7b02                	ld	s6,32(sp)
 920:	6be2                	ld	s7,24(sp)
 922:	6c42                	ld	s8,16(sp)
    }
  }
}
 924:	60e6                	ld	ra,88(sp)
 926:	6446                	ld	s0,80(sp)
 928:	64a6                	ld	s1,72(sp)
 92a:	6125                	addi	sp,sp,96
 92c:	8082                	ret
      if (c0 == 'd') {
 92e:	06400713          	li	a4,100
 932:	e4e78fe3          	beq	a5,a4,790 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 936:	f9478693          	addi	a3,a5,-108
 93a:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 93e:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 940:	4701                	li	a4,0
      } else if (c0 == 'u') {
 942:	07500513          	li	a0,117
 946:	e8a78ce3          	beq	a5,a0,7de <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 94a:	f8b60513          	addi	a0,a2,-117
 94e:	e119                	bnez	a0,954 <vprintf+0x264>
 950:	ea0693e3          	bnez	a3,7f6 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 954:	f8b58513          	addi	a0,a1,-117
 958:	e119                	bnez	a0,95e <vprintf+0x26e>
 95a:	ea071be3          	bnez	a4,810 <vprintf+0x120>
      } else if (c0 == 'x') {
 95e:	07800513          	li	a0,120
 962:	eca784e3          	beq	a5,a0,82a <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 966:	f8860613          	addi	a2,a2,-120
 96a:	e219                	bnez	a2,970 <vprintf+0x280>
 96c:	ec069be3          	bnez	a3,842 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 970:	f8858593          	addi	a1,a1,-120
 974:	e199                	bnez	a1,97a <vprintf+0x28a>
 976:	ee0713e3          	bnez	a4,85c <vprintf+0x16c>
      } else if (c0 == 'p') {
 97a:	07000713          	li	a4,112
 97e:	eee78ce3          	beq	a5,a4,876 <vprintf+0x186>
      } else if (c0 == 'c') {
 982:	06300713          	li	a4,99
 986:	f2e78ce3          	beq	a5,a4,8be <vprintf+0x1ce>
      } else if (c0 == 's') {
 98a:	07300713          	li	a4,115
 98e:	f4e782e3          	beq	a5,a4,8d2 <vprintf+0x1e2>
      } else if (c0 == '%') {
 992:	02500713          	li	a4,37
 996:	f6e787e3          	beq	a5,a4,904 <vprintf+0x214>
        putc(fd, '%');
 99a:	02500593          	li	a1,37
 99e:	855a                	mv	a0,s6
 9a0:	c95ff0ef          	jal	634 <putc>
        putc(fd, c0);
 9a4:	85a6                	mv	a1,s1
 9a6:	855a                	mv	a0,s6
 9a8:	c8dff0ef          	jal	634 <putc>
      state = 0;
 9ac:	4981                	li	s3,0
 9ae:	b359                	j	734 <vprintf+0x44>

00000000000009b0 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 9b0:	715d                	addi	sp,sp,-80
 9b2:	ec06                	sd	ra,24(sp)
 9b4:	e822                	sd	s0,16(sp)
 9b6:	1000                	addi	s0,sp,32
 9b8:	e010                	sd	a2,0(s0)
 9ba:	e414                	sd	a3,8(s0)
 9bc:	e818                	sd	a4,16(s0)
 9be:	ec1c                	sd	a5,24(s0)
 9c0:	03043023          	sd	a6,32(s0)
 9c4:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 9c8:	8622                	mv	a2,s0
 9ca:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 9ce:	d23ff0ef          	jal	6f0 <vprintf>
}
 9d2:	60e2                	ld	ra,24(sp)
 9d4:	6442                	ld	s0,16(sp)
 9d6:	6161                	addi	sp,sp,80
 9d8:	8082                	ret

00000000000009da <printf>:

void
printf(const char *fmt, ...)
{
 9da:	711d                	addi	sp,sp,-96
 9dc:	ec06                	sd	ra,24(sp)
 9de:	e822                	sd	s0,16(sp)
 9e0:	1000                	addi	s0,sp,32
 9e2:	e40c                	sd	a1,8(s0)
 9e4:	e810                	sd	a2,16(s0)
 9e6:	ec14                	sd	a3,24(s0)
 9e8:	f018                	sd	a4,32(s0)
 9ea:	f41c                	sd	a5,40(s0)
 9ec:	03043823          	sd	a6,48(s0)
 9f0:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 9f4:	00840613          	addi	a2,s0,8
 9f8:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 9fc:	85aa                	mv	a1,a0
 9fe:	4505                	li	a0,1
 a00:	cf1ff0ef          	jal	6f0 <vprintf>
}
 a04:	60e2                	ld	ra,24(sp)
 a06:	6442                	ld	s0,16(sp)
 a08:	6125                	addi	sp,sp,96
 a0a:	8082                	ret

0000000000000a0c <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 a0c:	1141                	addi	sp,sp,-16
 a0e:	e406                	sd	ra,8(sp)
 a10:	e022                	sd	s0,0(sp)
 a12:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 a14:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a18:	00001797          	auipc	a5,0x1
 a1c:	5e87b783          	ld	a5,1512(a5) # 2000 <freep>
 a20:	a039                	j	a2e <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a22:	6398                	ld	a4,0(a5)
 a24:	00e7e463          	bltu	a5,a4,a2c <free+0x20>
 a28:	00e6ea63          	bltu	a3,a4,a3c <free+0x30>
{
 a2c:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a2e:	fed7fae3          	bgeu	a5,a3,a22 <free+0x16>
 a32:	6398                	ld	a4,0(a5)
 a34:	00e6e463          	bltu	a3,a4,a3c <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a38:	fee7eae3          	bltu	a5,a4,a2c <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 a3c:	ff852583          	lw	a1,-8(a0)
 a40:	6390                	ld	a2,0(a5)
 a42:	02059813          	slli	a6,a1,0x20
 a46:	01c85713          	srli	a4,a6,0x1c
 a4a:	9736                	add	a4,a4,a3
 a4c:	02e60563          	beq	a2,a4,a76 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 a50:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 a54:	4790                	lw	a2,8(a5)
 a56:	02061593          	slli	a1,a2,0x20
 a5a:	01c5d713          	srli	a4,a1,0x1c
 a5e:	973e                	add	a4,a4,a5
 a60:	02e68263          	beq	a3,a4,a84 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 a64:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 a66:	00001717          	auipc	a4,0x1
 a6a:	58f73d23          	sd	a5,1434(a4) # 2000 <freep>
}
 a6e:	60a2                	ld	ra,8(sp)
 a70:	6402                	ld	s0,0(sp)
 a72:	0141                	addi	sp,sp,16
 a74:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 a76:	4618                	lw	a4,8(a2)
 a78:	9f2d                	addw	a4,a4,a1
 a7a:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 a7e:	6398                	ld	a4,0(a5)
 a80:	6310                	ld	a2,0(a4)
 a82:	b7f9                	j	a50 <free+0x44>
    p->s.size += bp->s.size;
 a84:	ff852703          	lw	a4,-8(a0)
 a88:	9f31                	addw	a4,a4,a2
 a8a:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 a8c:	ff053683          	ld	a3,-16(a0)
 a90:	bfd1                	j	a64 <free+0x58>

0000000000000a92 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 a92:	7139                	addi	sp,sp,-64
 a94:	fc06                	sd	ra,56(sp)
 a96:	f822                	sd	s0,48(sp)
 a98:	f04a                	sd	s2,32(sp)
 a9a:	ec4e                	sd	s3,24(sp)
 a9c:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 a9e:	02051993          	slli	s3,a0,0x20
 aa2:	0209d993          	srli	s3,s3,0x20
 aa6:	09bd                	addi	s3,s3,15
 aa8:	0049d993          	srli	s3,s3,0x4
 aac:	2985                	addiw	s3,s3,1
 aae:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 ab0:	00001517          	auipc	a0,0x1
 ab4:	55053503          	ld	a0,1360(a0) # 2000 <freep>
 ab8:	c905                	beqz	a0,ae8 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 aba:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 abc:	4798                	lw	a4,8(a5)
 abe:	09377663          	bgeu	a4,s3,b4a <malloc+0xb8>
 ac2:	f426                	sd	s1,40(sp)
 ac4:	e852                	sd	s4,16(sp)
 ac6:	e456                	sd	s5,8(sp)
 ac8:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 aca:	8a4e                	mv	s4,s3
 acc:	6705                	lui	a4,0x1
 ace:	00e9f363          	bgeu	s3,a4,ad4 <malloc+0x42>
 ad2:	6a05                	lui	s4,0x1
 ad4:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 ad8:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 adc:	00001497          	auipc	s1,0x1
 ae0:	52448493          	addi	s1,s1,1316 # 2000 <freep>
  if (p == SBRK_ERROR)
 ae4:	5afd                	li	s5,-1
 ae6:	a83d                	j	b24 <malloc+0x92>
 ae8:	f426                	sd	s1,40(sp)
 aea:	e852                	sd	s4,16(sp)
 aec:	e456                	sd	s5,8(sp)
 aee:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 af0:	00002797          	auipc	a5,0x2
 af4:	92078793          	addi	a5,a5,-1760 # 2410 <base>
 af8:	00001717          	auipc	a4,0x1
 afc:	50f73423          	sd	a5,1288(a4) # 2000 <freep>
 b00:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 b02:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 b06:	b7d1                	j	aca <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 b08:	6398                	ld	a4,0(a5)
 b0a:	e118                	sd	a4,0(a0)
 b0c:	a899                	j	b62 <malloc+0xd0>
  hp->s.size = nu;
 b0e:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 b12:	0541                	addi	a0,a0,16
 b14:	ef9ff0ef          	jal	a0c <free>
  return freep;
 b18:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 b1a:	c125                	beqz	a0,b7a <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 b1c:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 b1e:	4798                	lw	a4,8(a5)
 b20:	03277163          	bgeu	a4,s2,b42 <malloc+0xb0>
    if (p == freep)
 b24:	6098                	ld	a4,0(s1)
 b26:	853e                	mv	a0,a5
 b28:	fef71ae3          	bne	a4,a5,b1c <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 b2c:	8552                	mv	a0,s4
 b2e:	9b1ff0ef          	jal	4de <sbrk>
  if (p == SBRK_ERROR)
 b32:	fd551ee3          	bne	a0,s5,b0e <malloc+0x7c>
        return 0;
 b36:	4501                	li	a0,0
 b38:	74a2                	ld	s1,40(sp)
 b3a:	6a42                	ld	s4,16(sp)
 b3c:	6aa2                	ld	s5,8(sp)
 b3e:	6b02                	ld	s6,0(sp)
 b40:	a03d                	j	b6e <malloc+0xdc>
 b42:	74a2                	ld	s1,40(sp)
 b44:	6a42                	ld	s4,16(sp)
 b46:	6aa2                	ld	s5,8(sp)
 b48:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 b4a:	fae90fe3          	beq	s2,a4,b08 <malloc+0x76>
        p->s.size -= nunits;
 b4e:	4137073b          	subw	a4,a4,s3
 b52:	c798                	sw	a4,8(a5)
        p += p->s.size;
 b54:	02071693          	slli	a3,a4,0x20
 b58:	01c6d713          	srli	a4,a3,0x1c
 b5c:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 b5e:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 b62:	00001717          	auipc	a4,0x1
 b66:	48a73f23          	sd	a0,1182(a4) # 2000 <freep>
      return (void *)(p + 1);
 b6a:	01078513          	addi	a0,a5,16
  }
}
 b6e:	70e2                	ld	ra,56(sp)
 b70:	7442                	ld	s0,48(sp)
 b72:	7902                	ld	s2,32(sp)
 b74:	69e2                	ld	s3,24(sp)
 b76:	6121                	addi	sp,sp,64
 b78:	8082                	ret
 b7a:	74a2                	ld	s1,40(sp)
 b7c:	6a42                	ld	s4,16(sp)
 b7e:	6aa2                	ld	s5,8(sp)
 b80:	6b02                	ld	s6,0(sp)
 b82:	b7f5                	j	b6e <malloc+0xdc>
