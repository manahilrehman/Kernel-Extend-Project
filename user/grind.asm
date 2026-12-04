
user/_grind:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <do_rand>:
#include "kernel/riscv.h"

// from FreeBSD.
int
do_rand(unsigned long *ctx)
{
       0:	1141                	addi	sp,sp,-16
       2:	e406                	sd	ra,8(sp)
       4:	e022                	sd	s0,0(sp)
       6:	0800                	addi	s0,sp,16
   * October 1988, p. 1195.
   */
  long hi, lo, x;

  /* Transform to [1, 0x7ffffffe] range. */
  x = (*ctx % 0x7ffffffe) + 1;
       8:	611c                	ld	a5,0(a0)
       a:	0017d693          	srli	a3,a5,0x1
       e:	c0000737          	lui	a4,0xc0000
      12:	0705                	addi	a4,a4,1 # ffffffffc0000001 <base+0xffffffffbfffdbf9>
      14:	1706                	slli	a4,a4,0x21
      16:	0725                	addi	a4,a4,9
      18:	02e6b733          	mulhu	a4,a3,a4
      1c:	8375                	srli	a4,a4,0x1d
      1e:	01e71693          	slli	a3,a4,0x1e
      22:	40e68733          	sub	a4,a3,a4
      26:	0706                	slli	a4,a4,0x1
      28:	8f99                	sub	a5,a5,a4
      2a:	0785                	addi	a5,a5,1
  hi = x / 127773;
  lo = x % 127773;
      2c:	1fe406b7          	lui	a3,0x1fe40
      30:	b7968693          	addi	a3,a3,-1159 # 1fe3fb79 <base+0x1fe3d771>
      34:	41a70737          	lui	a4,0x41a70
      38:	5af70713          	addi	a4,a4,1455 # 41a705af <base+0x41a6e1a7>
      3c:	1702                	slli	a4,a4,0x20
      3e:	9736                	add	a4,a4,a3
      40:	02e79733          	mulh	a4,a5,a4
      44:	873d                	srai	a4,a4,0xf
      46:	43f7d693          	srai	a3,a5,0x3f
      4a:	8f15                	sub	a4,a4,a3
      4c:	66fd                	lui	a3,0x1f
      4e:	31d68693          	addi	a3,a3,797 # 1f31d <base+0x1cf15>
      52:	02d706b3          	mul	a3,a4,a3
      56:	8f95                	sub	a5,a5,a3
  x = 16807 * lo - 2836 * hi;
      58:	6691                	lui	a3,0x4
      5a:	1a768693          	addi	a3,a3,423 # 41a7 <base+0x1d9f>
      5e:	02d787b3          	mul	a5,a5,a3
      62:	76fd                	lui	a3,0xfffff
      64:	4ec68693          	addi	a3,a3,1260 # fffffffffffff4ec <base+0xffffffffffffd0e4>
      68:	02d70733          	mul	a4,a4,a3
      6c:	97ba                	add	a5,a5,a4
  if (x < 0)
      6e:	0007ca63          	bltz	a5,82 <do_rand+0x82>
    x += 0x7fffffff;
  /* Transform to [0, 0x7ffffffd] range. */
  x--;
      72:	17fd                	addi	a5,a5,-1
  *ctx = x;
      74:	e11c                	sd	a5,0(a0)
  return (x);
}
      76:	0007851b          	sext.w	a0,a5
      7a:	60a2                	ld	ra,8(sp)
      7c:	6402                	ld	s0,0(sp)
      7e:	0141                	addi	sp,sp,16
      80:	8082                	ret
    x += 0x7fffffff;
      82:	80000737          	lui	a4,0x80000
      86:	fff74713          	not	a4,a4
      8a:	97ba                	add	a5,a5,a4
      8c:	b7dd                	j	72 <do_rand+0x72>

000000000000008e <rand>:

unsigned long rand_next = 1;

int
rand(void)
{
      8e:	1141                	addi	sp,sp,-16
      90:	e406                	sd	ra,8(sp)
      92:	e022                	sd	s0,0(sp)
      94:	0800                	addi	s0,sp,16
  return (do_rand(&rand_next));
      96:	00002517          	auipc	a0,0x2
      9a:	f6a50513          	addi	a0,a0,-150 # 2000 <rand_next>
      9e:	f63ff0ef          	jal	0 <do_rand>
}
      a2:	60a2                	ld	ra,8(sp)
      a4:	6402                	ld	s0,0(sp)
      a6:	0141                	addi	sp,sp,16
      a8:	8082                	ret

00000000000000aa <go>:

void
go(int which_child)
{
      aa:	7171                	addi	sp,sp,-176
      ac:	f506                	sd	ra,168(sp)
      ae:	f122                	sd	s0,160(sp)
      b0:	ed26                	sd	s1,152(sp)
      b2:	1900                	addi	s0,sp,176
      b4:	84aa                	mv	s1,a0
  int fd = -1;
  static char buf[999];
  char *break0 = sbrk(0);
      b6:	4501                	li	a0,0
      b8:	347000ef          	jal	bfe <sbrk>
      bc:	f4a43c23          	sd	a0,-168(s0)
  uint64 iters = 0;

  mkdir("grindir");
      c0:	00001517          	auipc	a0,0x1
      c4:	1d050513          	addi	a0,a0,464 # 1290 <malloc+0xfc>
      c8:	3d3000ef          	jal	c9a <mkdir>
  if (chdir("grindir") != 0) {
      cc:	00001517          	auipc	a0,0x1
      d0:	1c450513          	addi	a0,a0,452 # 1290 <malloc+0xfc>
      d4:	3cf000ef          	jal	ca2 <chdir>
      d8:	c505                	beqz	a0,100 <go+0x56>
      da:	e94a                	sd	s2,144(sp)
      dc:	e54e                	sd	s3,136(sp)
      de:	e152                	sd	s4,128(sp)
      e0:	fcd6                	sd	s5,120(sp)
      e2:	f8da                	sd	s6,112(sp)
      e4:	f4de                	sd	s7,104(sp)
      e6:	f0e2                	sd	s8,96(sp)
      e8:	ece6                	sd	s9,88(sp)
      ea:	e8ea                	sd	s10,80(sp)
      ec:	e4ee                	sd	s11,72(sp)
    printf("grind: chdir grindir failed\n");
      ee:	00001517          	auipc	a0,0x1
      f2:	1aa50513          	addi	a0,a0,426 # 1298 <malloc+0x104>
      f6:	7e7000ef          	jal	10dc <printf>
    exit(1);
      fa:	4505                	li	a0,1
      fc:	337000ef          	jal	c32 <exit>
     100:	e94a                	sd	s2,144(sp)
     102:	e54e                	sd	s3,136(sp)
     104:	e152                	sd	s4,128(sp)
     106:	fcd6                	sd	s5,120(sp)
     108:	f8da                	sd	s6,112(sp)
     10a:	f4de                	sd	s7,104(sp)
     10c:	f0e2                	sd	s8,96(sp)
     10e:	ece6                	sd	s9,88(sp)
     110:	e8ea                	sd	s10,80(sp)
     112:	e4ee                	sd	s11,72(sp)
  }
  chdir("/");
     114:	00001517          	auipc	a0,0x1
     118:	1ac50513          	addi	a0,a0,428 # 12c0 <malloc+0x12c>
     11c:	387000ef          	jal	ca2 <chdir>
     120:	00001c17          	auipc	s8,0x1
     124:	1b0c0c13          	addi	s8,s8,432 # 12d0 <malloc+0x13c>
     128:	c489                	beqz	s1,132 <go+0x88>
     12a:	00001c17          	auipc	s8,0x1
     12e:	19ec0c13          	addi	s8,s8,414 # 12c8 <malloc+0x134>
  uint64 iters = 0;
     132:	4481                	li	s1,0
  int fd = -1;
     134:	5cfd                	li	s9,-1

  while (1) {
    iters++;
    if ((iters % 500) == 0)
     136:	106259b7          	lui	s3,0x10625
     13a:	dd398993          	addi	s3,s3,-557 # 10624dd3 <base+0x106229cb>
     13e:	09be                	slli	s3,s3,0xf
     140:	8d598993          	addi	s3,s3,-1835
     144:	09ca                	slli	s3,s3,0x12
     146:	80098993          	addi	s3,s3,-2048
     14a:	fcf98993          	addi	s3,s3,-49
     14e:	1f400b93          	li	s7,500
      write(1, which_child ? "B" : "A", 1);
     152:	4a05                	li	s4,1
    int what = rand() % 23;
     154:	b2164ab7          	lui	s5,0xb2164
     158:	2c9a8a93          	addi	s5,s5,713 # ffffffffb21642c9 <base+0xffffffffb2161ec1>
     15c:	4b59                	li	s6,22
     15e:	00001917          	auipc	s2,0x1
     162:	44290913          	addi	s2,s2,1090 # 15a0 <malloc+0x40c>
      close(fd1);
      unlink("c");
    } else if (what == 22) {
      // echo hi | cat
      int aa[2], bb[2];
      if (pipe(aa) < 0) {
     166:	f6840d93          	addi	s11,s0,-152
     16a:	a819                	j	180 <go+0xd6>
      close(open("grindir/../a", O_CREATE | O_RDWR));
     16c:	20200593          	li	a1,514
     170:	00001517          	auipc	a0,0x1
     174:	16850513          	addi	a0,a0,360 # 12d8 <malloc+0x144>
     178:	2fb000ef          	jal	c72 <open>
     17c:	2df000ef          	jal	c5a <close>
    iters++;
     180:	0485                	addi	s1,s1,1
    if ((iters % 500) == 0)
     182:	0024d793          	srli	a5,s1,0x2
     186:	0337b7b3          	mulhu	a5,a5,s3
     18a:	8391                	srli	a5,a5,0x4
     18c:	037787b3          	mul	a5,a5,s7
     190:	00f49763          	bne	s1,a5,19e <go+0xf4>
      write(1, which_child ? "B" : "A", 1);
     194:	8652                	mv	a2,s4
     196:	85e2                	mv	a1,s8
     198:	8552                	mv	a0,s4
     19a:	2b9000ef          	jal	c52 <write>
    int what = rand() % 23;
     19e:	ef1ff0ef          	jal	8e <rand>
     1a2:	035507b3          	mul	a5,a0,s5
     1a6:	9381                	srli	a5,a5,0x20
     1a8:	9fa9                	addw	a5,a5,a0
     1aa:	4047d79b          	sraiw	a5,a5,0x4
     1ae:	41f5571b          	sraiw	a4,a0,0x1f
     1b2:	9f99                	subw	a5,a5,a4
     1b4:	0017971b          	slliw	a4,a5,0x1
     1b8:	9f3d                	addw	a4,a4,a5
     1ba:	0037171b          	slliw	a4,a4,0x3
     1be:	40f707bb          	subw	a5,a4,a5
     1c2:	9d1d                	subw	a0,a0,a5
     1c4:	faab6ee3          	bltu	s6,a0,180 <go+0xd6>
     1c8:	02051793          	slli	a5,a0,0x20
     1cc:	01e7d513          	srli	a0,a5,0x1e
     1d0:	954a                	add	a0,a0,s2
     1d2:	411c                	lw	a5,0(a0)
     1d4:	97ca                	add	a5,a5,s2
     1d6:	8782                	jr	a5
      close(open("grindir/../grindir/../b", O_CREATE | O_RDWR));
     1d8:	20200593          	li	a1,514
     1dc:	00001517          	auipc	a0,0x1
     1e0:	10c50513          	addi	a0,a0,268 # 12e8 <malloc+0x154>
     1e4:	28f000ef          	jal	c72 <open>
     1e8:	273000ef          	jal	c5a <close>
     1ec:	bf51                	j	180 <go+0xd6>
      unlink("grindir/../a");
     1ee:	00001517          	auipc	a0,0x1
     1f2:	0ea50513          	addi	a0,a0,234 # 12d8 <malloc+0x144>
     1f6:	28d000ef          	jal	c82 <unlink>
     1fa:	b759                	j	180 <go+0xd6>
      if (chdir("grindir") != 0) {
     1fc:	00001517          	auipc	a0,0x1
     200:	09450513          	addi	a0,a0,148 # 1290 <malloc+0xfc>
     204:	29f000ef          	jal	ca2 <chdir>
     208:	ed11                	bnez	a0,224 <go+0x17a>
      unlink("../b");
     20a:	00001517          	auipc	a0,0x1
     20e:	0f650513          	addi	a0,a0,246 # 1300 <malloc+0x16c>
     212:	271000ef          	jal	c82 <unlink>
      chdir("/");
     216:	00001517          	auipc	a0,0x1
     21a:	0aa50513          	addi	a0,a0,170 # 12c0 <malloc+0x12c>
     21e:	285000ef          	jal	ca2 <chdir>
     222:	bfb9                	j	180 <go+0xd6>
        printf("grind: chdir grindir failed\n");
     224:	00001517          	auipc	a0,0x1
     228:	07450513          	addi	a0,a0,116 # 1298 <malloc+0x104>
     22c:	6b1000ef          	jal	10dc <printf>
        exit(1);
     230:	4505                	li	a0,1
     232:	201000ef          	jal	c32 <exit>
      close(fd);
     236:	8566                	mv	a0,s9
     238:	223000ef          	jal	c5a <close>
      fd = open("/grindir/../a", O_CREATE | O_RDWR);
     23c:	20200593          	li	a1,514
     240:	00001517          	auipc	a0,0x1
     244:	0c850513          	addi	a0,a0,200 # 1308 <malloc+0x174>
     248:	22b000ef          	jal	c72 <open>
     24c:	8caa                	mv	s9,a0
     24e:	bf0d                	j	180 <go+0xd6>
      close(fd);
     250:	8566                	mv	a0,s9
     252:	209000ef          	jal	c5a <close>
      fd = open("/./grindir/./../b", O_CREATE | O_RDWR);
     256:	20200593          	li	a1,514
     25a:	00001517          	auipc	a0,0x1
     25e:	0be50513          	addi	a0,a0,190 # 1318 <malloc+0x184>
     262:	211000ef          	jal	c72 <open>
     266:	8caa                	mv	s9,a0
     268:	bf21                	j	180 <go+0xd6>
      write(fd, buf, sizeof(buf));
     26a:	3e700613          	li	a2,999
     26e:	00002597          	auipc	a1,0x2
     272:	db258593          	addi	a1,a1,-590 # 2020 <buf.0>
     276:	8566                	mv	a0,s9
     278:	1db000ef          	jal	c52 <write>
     27c:	b711                	j	180 <go+0xd6>
      read(fd, buf, sizeof(buf));
     27e:	3e700613          	li	a2,999
     282:	00002597          	auipc	a1,0x2
     286:	d9e58593          	addi	a1,a1,-610 # 2020 <buf.0>
     28a:	8566                	mv	a0,s9
     28c:	1bf000ef          	jal	c4a <read>
     290:	bdc5                	j	180 <go+0xd6>
      mkdir("grindir/../a");
     292:	00001517          	auipc	a0,0x1
     296:	04650513          	addi	a0,a0,70 # 12d8 <malloc+0x144>
     29a:	201000ef          	jal	c9a <mkdir>
      close(open("a/../a/./a", O_CREATE | O_RDWR));
     29e:	20200593          	li	a1,514
     2a2:	00001517          	auipc	a0,0x1
     2a6:	08e50513          	addi	a0,a0,142 # 1330 <malloc+0x19c>
     2aa:	1c9000ef          	jal	c72 <open>
     2ae:	1ad000ef          	jal	c5a <close>
      unlink("a/a");
     2b2:	00001517          	auipc	a0,0x1
     2b6:	08e50513          	addi	a0,a0,142 # 1340 <malloc+0x1ac>
     2ba:	1c9000ef          	jal	c82 <unlink>
     2be:	b5c9                	j	180 <go+0xd6>
      mkdir("/../b");
     2c0:	00001517          	auipc	a0,0x1
     2c4:	08850513          	addi	a0,a0,136 # 1348 <malloc+0x1b4>
     2c8:	1d3000ef          	jal	c9a <mkdir>
      close(open("grindir/../b/b", O_CREATE | O_RDWR));
     2cc:	20200593          	li	a1,514
     2d0:	00001517          	auipc	a0,0x1
     2d4:	08050513          	addi	a0,a0,128 # 1350 <malloc+0x1bc>
     2d8:	19b000ef          	jal	c72 <open>
     2dc:	17f000ef          	jal	c5a <close>
      unlink("b/b");
     2e0:	00001517          	auipc	a0,0x1
     2e4:	08050513          	addi	a0,a0,128 # 1360 <malloc+0x1cc>
     2e8:	19b000ef          	jal	c82 <unlink>
     2ec:	bd51                	j	180 <go+0xd6>
      unlink("b");
     2ee:	00001517          	auipc	a0,0x1
     2f2:	07a50513          	addi	a0,a0,122 # 1368 <malloc+0x1d4>
     2f6:	18d000ef          	jal	c82 <unlink>
      link("../grindir/./../a", "../b");
     2fa:	00001597          	auipc	a1,0x1
     2fe:	00658593          	addi	a1,a1,6 # 1300 <malloc+0x16c>
     302:	00001517          	auipc	a0,0x1
     306:	06e50513          	addi	a0,a0,110 # 1370 <malloc+0x1dc>
     30a:	189000ef          	jal	c92 <link>
     30e:	bd8d                	j	180 <go+0xd6>
      unlink("../grindir/../a");
     310:	00001517          	auipc	a0,0x1
     314:	07850513          	addi	a0,a0,120 # 1388 <malloc+0x1f4>
     318:	16b000ef          	jal	c82 <unlink>
      link(".././b", "/grindir/../a");
     31c:	00001597          	auipc	a1,0x1
     320:	fec58593          	addi	a1,a1,-20 # 1308 <malloc+0x174>
     324:	00001517          	auipc	a0,0x1
     328:	07450513          	addi	a0,a0,116 # 1398 <malloc+0x204>
     32c:	167000ef          	jal	c92 <link>
     330:	bd81                	j	180 <go+0xd6>
      int pid = fork();
     332:	0f9000ef          	jal	c2a <fork>
      if (pid == 0) {
     336:	c519                	beqz	a0,344 <go+0x29a>
      } else if (pid < 0) {
     338:	00054863          	bltz	a0,348 <go+0x29e>
      wait(0);
     33c:	4501                	li	a0,0
     33e:	0fd000ef          	jal	c3a <wait>
     342:	bd3d                	j	180 <go+0xd6>
        exit(0);
     344:	0ef000ef          	jal	c32 <exit>
        printf("grind: fork failed\n");
     348:	00001517          	auipc	a0,0x1
     34c:	05850513          	addi	a0,a0,88 # 13a0 <malloc+0x20c>
     350:	58d000ef          	jal	10dc <printf>
        exit(1);
     354:	4505                	li	a0,1
     356:	0dd000ef          	jal	c32 <exit>
      int pid = fork();
     35a:	0d1000ef          	jal	c2a <fork>
      if (pid == 0) {
     35e:	c519                	beqz	a0,36c <go+0x2c2>
      } else if (pid < 0) {
     360:	00054d63          	bltz	a0,37a <go+0x2d0>
      wait(0);
     364:	4501                	li	a0,0
     366:	0d5000ef          	jal	c3a <wait>
     36a:	bd19                	j	180 <go+0xd6>
        fork();
     36c:	0bf000ef          	jal	c2a <fork>
        fork();
     370:	0bb000ef          	jal	c2a <fork>
        exit(0);
     374:	4501                	li	a0,0
     376:	0bd000ef          	jal	c32 <exit>
        printf("grind: fork failed\n");
     37a:	00001517          	auipc	a0,0x1
     37e:	02650513          	addi	a0,a0,38 # 13a0 <malloc+0x20c>
     382:	55b000ef          	jal	10dc <printf>
        exit(1);
     386:	4505                	li	a0,1
     388:	0ab000ef          	jal	c32 <exit>
      sbrk(6011);
     38c:	6505                	lui	a0,0x1
     38e:	77b50513          	addi	a0,a0,1915 # 177b <digits+0x17b>
     392:	06d000ef          	jal	bfe <sbrk>
     396:	b3ed                	j	180 <go+0xd6>
      if (sbrk(0) > break0)
     398:	4501                	li	a0,0
     39a:	065000ef          	jal	bfe <sbrk>
     39e:	f5843783          	ld	a5,-168(s0)
     3a2:	dca7ffe3          	bgeu	a5,a0,180 <go+0xd6>
        sbrk(-(sbrk(0) - break0));
     3a6:	4501                	li	a0,0
     3a8:	057000ef          	jal	bfe <sbrk>
     3ac:	f5843783          	ld	a5,-168(s0)
     3b0:	40a7853b          	subw	a0,a5,a0
     3b4:	04b000ef          	jal	bfe <sbrk>
     3b8:	b3e1                	j	180 <go+0xd6>
      int pid = fork();
     3ba:	071000ef          	jal	c2a <fork>
     3be:	8d2a                	mv	s10,a0
      if (pid == 0) {
     3c0:	c10d                	beqz	a0,3e2 <go+0x338>
      } else if (pid < 0) {
     3c2:	02054d63          	bltz	a0,3fc <go+0x352>
      if (chdir("../grindir/..") != 0) {
     3c6:	00001517          	auipc	a0,0x1
     3ca:	ffa50513          	addi	a0,a0,-6 # 13c0 <malloc+0x22c>
     3ce:	0d5000ef          	jal	ca2 <chdir>
     3d2:	ed15                	bnez	a0,40e <go+0x364>
      kill(pid);
     3d4:	856a                	mv	a0,s10
     3d6:	08d000ef          	jal	c62 <kill>
      wait(0);
     3da:	4501                	li	a0,0
     3dc:	05f000ef          	jal	c3a <wait>
     3e0:	b345                	j	180 <go+0xd6>
        close(open("a", O_CREATE | O_RDWR));
     3e2:	20200593          	li	a1,514
     3e6:	00001517          	auipc	a0,0x1
     3ea:	fd250513          	addi	a0,a0,-46 # 13b8 <malloc+0x224>
     3ee:	085000ef          	jal	c72 <open>
     3f2:	069000ef          	jal	c5a <close>
        exit(0);
     3f6:	4501                	li	a0,0
     3f8:	03b000ef          	jal	c32 <exit>
        printf("grind: fork failed\n");
     3fc:	00001517          	auipc	a0,0x1
     400:	fa450513          	addi	a0,a0,-92 # 13a0 <malloc+0x20c>
     404:	4d9000ef          	jal	10dc <printf>
        exit(1);
     408:	4505                	li	a0,1
     40a:	029000ef          	jal	c32 <exit>
        printf("grind: chdir failed\n");
     40e:	00001517          	auipc	a0,0x1
     412:	fc250513          	addi	a0,a0,-62 # 13d0 <malloc+0x23c>
     416:	4c7000ef          	jal	10dc <printf>
        exit(1);
     41a:	4505                	li	a0,1
     41c:	017000ef          	jal	c32 <exit>
      int pid = fork();
     420:	00b000ef          	jal	c2a <fork>
      if (pid == 0) {
     424:	c519                	beqz	a0,432 <go+0x388>
      } else if (pid < 0) {
     426:	00054d63          	bltz	a0,440 <go+0x396>
      wait(0);
     42a:	4501                	li	a0,0
     42c:	00f000ef          	jal	c3a <wait>
     430:	bb81                	j	180 <go+0xd6>
        kill(getpid());
     432:	081000ef          	jal	cb2 <getpid>
     436:	02d000ef          	jal	c62 <kill>
        exit(0);
     43a:	4501                	li	a0,0
     43c:	7f6000ef          	jal	c32 <exit>
        printf("grind: fork failed\n");
     440:	00001517          	auipc	a0,0x1
     444:	f6050513          	addi	a0,a0,-160 # 13a0 <malloc+0x20c>
     448:	495000ef          	jal	10dc <printf>
        exit(1);
     44c:	4505                	li	a0,1
     44e:	7e4000ef          	jal	c32 <exit>
      if (pipe(fds) < 0) {
     452:	f7840513          	addi	a0,s0,-136
     456:	7ec000ef          	jal	c42 <pipe>
     45a:	02054363          	bltz	a0,480 <go+0x3d6>
      int pid = fork();
     45e:	7cc000ef          	jal	c2a <fork>
      if (pid == 0) {
     462:	c905                	beqz	a0,492 <go+0x3e8>
      } else if (pid < 0) {
     464:	08054263          	bltz	a0,4e8 <go+0x43e>
      close(fds[0]);
     468:	f7842503          	lw	a0,-136(s0)
     46c:	7ee000ef          	jal	c5a <close>
      close(fds[1]);
     470:	f7c42503          	lw	a0,-132(s0)
     474:	7e6000ef          	jal	c5a <close>
      wait(0);
     478:	4501                	li	a0,0
     47a:	7c0000ef          	jal	c3a <wait>
     47e:	b309                	j	180 <go+0xd6>
        printf("grind: pipe failed\n");
     480:	00001517          	auipc	a0,0x1
     484:	f6850513          	addi	a0,a0,-152 # 13e8 <malloc+0x254>
     488:	455000ef          	jal	10dc <printf>
        exit(1);
     48c:	4505                	li	a0,1
     48e:	7a4000ef          	jal	c32 <exit>
        fork();
     492:	798000ef          	jal	c2a <fork>
        fork();
     496:	794000ef          	jal	c2a <fork>
        if (write(fds[1], "x", 1) != 1)
     49a:	4605                	li	a2,1
     49c:	00001597          	auipc	a1,0x1
     4a0:	f6458593          	addi	a1,a1,-156 # 1400 <malloc+0x26c>
     4a4:	f7c42503          	lw	a0,-132(s0)
     4a8:	7aa000ef          	jal	c52 <write>
     4ac:	4785                	li	a5,1
     4ae:	00f51f63          	bne	a0,a5,4cc <go+0x422>
        if (read(fds[0], &c, 1) != 1)
     4b2:	4605                	li	a2,1
     4b4:	f7040593          	addi	a1,s0,-144
     4b8:	f7842503          	lw	a0,-136(s0)
     4bc:	78e000ef          	jal	c4a <read>
     4c0:	4785                	li	a5,1
     4c2:	00f51c63          	bne	a0,a5,4da <go+0x430>
        exit(0);
     4c6:	4501                	li	a0,0
     4c8:	76a000ef          	jal	c32 <exit>
          printf("grind: pipe write failed\n");
     4cc:	00001517          	auipc	a0,0x1
     4d0:	f3c50513          	addi	a0,a0,-196 # 1408 <malloc+0x274>
     4d4:	409000ef          	jal	10dc <printf>
     4d8:	bfe9                	j	4b2 <go+0x408>
          printf("grind: pipe read failed\n");
     4da:	00001517          	auipc	a0,0x1
     4de:	f4e50513          	addi	a0,a0,-178 # 1428 <malloc+0x294>
     4e2:	3fb000ef          	jal	10dc <printf>
     4e6:	b7c5                	j	4c6 <go+0x41c>
        printf("grind: fork failed\n");
     4e8:	00001517          	auipc	a0,0x1
     4ec:	eb850513          	addi	a0,a0,-328 # 13a0 <malloc+0x20c>
     4f0:	3ed000ef          	jal	10dc <printf>
        exit(1);
     4f4:	4505                	li	a0,1
     4f6:	73c000ef          	jal	c32 <exit>
      int pid = fork();
     4fa:	730000ef          	jal	c2a <fork>
      if (pid == 0) {
     4fe:	c519                	beqz	a0,50c <go+0x462>
      } else if (pid < 0) {
     500:	04054f63          	bltz	a0,55e <go+0x4b4>
      wait(0);
     504:	4501                	li	a0,0
     506:	734000ef          	jal	c3a <wait>
     50a:	b99d                	j	180 <go+0xd6>
        unlink("a");
     50c:	00001517          	auipc	a0,0x1
     510:	eac50513          	addi	a0,a0,-340 # 13b8 <malloc+0x224>
     514:	76e000ef          	jal	c82 <unlink>
        mkdir("a");
     518:	00001517          	auipc	a0,0x1
     51c:	ea050513          	addi	a0,a0,-352 # 13b8 <malloc+0x224>
     520:	77a000ef          	jal	c9a <mkdir>
        chdir("a");
     524:	00001517          	auipc	a0,0x1
     528:	e9450513          	addi	a0,a0,-364 # 13b8 <malloc+0x224>
     52c:	776000ef          	jal	ca2 <chdir>
        unlink("../a");
     530:	00001517          	auipc	a0,0x1
     534:	f1850513          	addi	a0,a0,-232 # 1448 <malloc+0x2b4>
     538:	74a000ef          	jal	c82 <unlink>
        fd = open("x", O_CREATE | O_RDWR);
     53c:	20200593          	li	a1,514
     540:	00001517          	auipc	a0,0x1
     544:	ec050513          	addi	a0,a0,-320 # 1400 <malloc+0x26c>
     548:	72a000ef          	jal	c72 <open>
        unlink("x");
     54c:	00001517          	auipc	a0,0x1
     550:	eb450513          	addi	a0,a0,-332 # 1400 <malloc+0x26c>
     554:	72e000ef          	jal	c82 <unlink>
        exit(0);
     558:	4501                	li	a0,0
     55a:	6d8000ef          	jal	c32 <exit>
        printf("grind: fork failed\n");
     55e:	00001517          	auipc	a0,0x1
     562:	e4250513          	addi	a0,a0,-446 # 13a0 <malloc+0x20c>
     566:	377000ef          	jal	10dc <printf>
        exit(1);
     56a:	4505                	li	a0,1
     56c:	6c6000ef          	jal	c32 <exit>
      unlink("c");
     570:	00001517          	auipc	a0,0x1
     574:	ee050513          	addi	a0,a0,-288 # 1450 <malloc+0x2bc>
     578:	70a000ef          	jal	c82 <unlink>
      int fd1 = open("c", O_CREATE | O_RDWR);
     57c:	20200593          	li	a1,514
     580:	00001517          	auipc	a0,0x1
     584:	ed050513          	addi	a0,a0,-304 # 1450 <malloc+0x2bc>
     588:	6ea000ef          	jal	c72 <open>
     58c:	8d2a                	mv	s10,a0
      if (fd1 < 0) {
     58e:	04054563          	bltz	a0,5d8 <go+0x52e>
      if (write(fd1, "x", 1) != 1) {
     592:	8652                	mv	a2,s4
     594:	00001597          	auipc	a1,0x1
     598:	e6c58593          	addi	a1,a1,-404 # 1400 <malloc+0x26c>
     59c:	6b6000ef          	jal	c52 <write>
     5a0:	05451563          	bne	a0,s4,5ea <go+0x540>
      if (fstat(fd1, &st) != 0) {
     5a4:	f7840593          	addi	a1,s0,-136
     5a8:	856a                	mv	a0,s10
     5aa:	6e0000ef          	jal	c8a <fstat>
     5ae:	e539                	bnez	a0,5fc <go+0x552>
      if (st.size != 1) {
     5b0:	f8843583          	ld	a1,-120(s0)
     5b4:	05459d63          	bne	a1,s4,60e <go+0x564>
      if (st.ino > 200) {
     5b8:	f7c42583          	lw	a1,-132(s0)
     5bc:	0c800793          	li	a5,200
     5c0:	06b7e163          	bltu	a5,a1,622 <go+0x578>
      close(fd1);
     5c4:	856a                	mv	a0,s10
     5c6:	694000ef          	jal	c5a <close>
      unlink("c");
     5ca:	00001517          	auipc	a0,0x1
     5ce:	e8650513          	addi	a0,a0,-378 # 1450 <malloc+0x2bc>
     5d2:	6b0000ef          	jal	c82 <unlink>
     5d6:	b66d                	j	180 <go+0xd6>
        printf("grind: create c failed\n");
     5d8:	00001517          	auipc	a0,0x1
     5dc:	e8050513          	addi	a0,a0,-384 # 1458 <malloc+0x2c4>
     5e0:	2fd000ef          	jal	10dc <printf>
        exit(1);
     5e4:	4505                	li	a0,1
     5e6:	64c000ef          	jal	c32 <exit>
        printf("grind: write c failed\n");
     5ea:	00001517          	auipc	a0,0x1
     5ee:	e8650513          	addi	a0,a0,-378 # 1470 <malloc+0x2dc>
     5f2:	2eb000ef          	jal	10dc <printf>
        exit(1);
     5f6:	4505                	li	a0,1
     5f8:	63a000ef          	jal	c32 <exit>
        printf("grind: fstat failed\n");
     5fc:	00001517          	auipc	a0,0x1
     600:	e8c50513          	addi	a0,a0,-372 # 1488 <malloc+0x2f4>
     604:	2d9000ef          	jal	10dc <printf>
        exit(1);
     608:	4505                	li	a0,1
     60a:	628000ef          	jal	c32 <exit>
        printf("grind: fstat reports wrong size %d\n", (int)st.size);
     60e:	2581                	sext.w	a1,a1
     610:	00001517          	auipc	a0,0x1
     614:	e9050513          	addi	a0,a0,-368 # 14a0 <malloc+0x30c>
     618:	2c5000ef          	jal	10dc <printf>
        exit(1);
     61c:	4505                	li	a0,1
     61e:	614000ef          	jal	c32 <exit>
        printf("grind: fstat reports crazy i-number %d\n", st.ino);
     622:	00001517          	auipc	a0,0x1
     626:	ea650513          	addi	a0,a0,-346 # 14c8 <malloc+0x334>
     62a:	2b3000ef          	jal	10dc <printf>
        exit(1);
     62e:	4505                	li	a0,1
     630:	602000ef          	jal	c32 <exit>
      if (pipe(aa) < 0) {
     634:	856e                	mv	a0,s11
     636:	60c000ef          	jal	c42 <pipe>
     63a:	0c054263          	bltz	a0,6fe <go+0x654>
        fprintf(2, "grind: pipe failed\n");
        exit(1);
      }
      if (pipe(bb) < 0) {
     63e:	f7040513          	addi	a0,s0,-144
     642:	600000ef          	jal	c42 <pipe>
     646:	0c054663          	bltz	a0,712 <go+0x668>
        fprintf(2, "grind: pipe failed\n");
        exit(1);
      }
      int pid1 = fork();
     64a:	5e0000ef          	jal	c2a <fork>
      if (pid1 == 0) {
     64e:	0c050c63          	beqz	a0,726 <go+0x67c>
        close(aa[1]);
        char *args[3] = {"echo", "hi", 0};
        exec("grindir/../echo", args);
        fprintf(2, "grind: echo: not found\n");
        exit(2);
      } else if (pid1 < 0) {
     652:	14054e63          	bltz	a0,7ae <go+0x704>
        fprintf(2, "grind: fork failed\n");
        exit(3);
      }
      int pid2 = fork();
     656:	5d4000ef          	jal	c2a <fork>
      if (pid2 == 0) {
     65a:	16050463          	beqz	a0,7c2 <go+0x718>
        close(bb[1]);
        char *args[2] = {"cat", 0};
        exec("/cat", args);
        fprintf(2, "grind: cat: not found\n");
        exit(6);
      } else if (pid2 < 0) {
     65e:	20054263          	bltz	a0,862 <go+0x7b8>
        fprintf(2, "grind: fork failed\n");
        exit(7);
      }
      close(aa[0]);
     662:	f6842503          	lw	a0,-152(s0)
     666:	5f4000ef          	jal	c5a <close>
      close(aa[1]);
     66a:	f6c42503          	lw	a0,-148(s0)
     66e:	5ec000ef          	jal	c5a <close>
      close(bb[1]);
     672:	f7442503          	lw	a0,-140(s0)
     676:	5e4000ef          	jal	c5a <close>
      char buf[4] = {0, 0, 0, 0};
     67a:	f6042023          	sw	zero,-160(s0)
      read(bb[0], buf + 0, 1);
     67e:	8652                	mv	a2,s4
     680:	f6040593          	addi	a1,s0,-160
     684:	f7042503          	lw	a0,-144(s0)
     688:	5c2000ef          	jal	c4a <read>
      read(bb[0], buf + 1, 1);
     68c:	8652                	mv	a2,s4
     68e:	f6140593          	addi	a1,s0,-159
     692:	f7042503          	lw	a0,-144(s0)
     696:	5b4000ef          	jal	c4a <read>
      read(bb[0], buf + 2, 1);
     69a:	8652                	mv	a2,s4
     69c:	f6240593          	addi	a1,s0,-158
     6a0:	f7042503          	lw	a0,-144(s0)
     6a4:	5a6000ef          	jal	c4a <read>
      close(bb[0]);
     6a8:	f7042503          	lw	a0,-144(s0)
     6ac:	5ae000ef          	jal	c5a <close>
      int st1, st2;
      wait(&st1);
     6b0:	f6440513          	addi	a0,s0,-156
     6b4:	586000ef          	jal	c3a <wait>
      wait(&st2);
     6b8:	f7840513          	addi	a0,s0,-136
     6bc:	57e000ef          	jal	c3a <wait>
      if (st1 != 0 || st2 != 0 || strcmp(buf, "hi\n") != 0) {
     6c0:	f6442783          	lw	a5,-156(s0)
     6c4:	f7842703          	lw	a4,-136(s0)
     6c8:	8fd9                	or	a5,a5,a4
     6ca:	eb99                	bnez	a5,6e0 <go+0x636>
     6cc:	00001597          	auipc	a1,0x1
     6d0:	e9c58593          	addi	a1,a1,-356 # 1568 <malloc+0x3d4>
     6d4:	f6040513          	addi	a0,s0,-160
     6d8:	2d4000ef          	jal	9ac <strcmp>
     6dc:	aa0502e3          	beqz	a0,180 <go+0xd6>
        printf("grind: exec pipeline failed %d %d \"%s\"\n", st1, st2, buf);
     6e0:	f6040693          	addi	a3,s0,-160
     6e4:	f7842603          	lw	a2,-136(s0)
     6e8:	f6442583          	lw	a1,-156(s0)
     6ec:	00001517          	auipc	a0,0x1
     6f0:	e8450513          	addi	a0,a0,-380 # 1570 <malloc+0x3dc>
     6f4:	1e9000ef          	jal	10dc <printf>
        exit(1);
     6f8:	4505                	li	a0,1
     6fa:	538000ef          	jal	c32 <exit>
        fprintf(2, "grind: pipe failed\n");
     6fe:	00001597          	auipc	a1,0x1
     702:	cea58593          	addi	a1,a1,-790 # 13e8 <malloc+0x254>
     706:	4509                	li	a0,2
     708:	1ab000ef          	jal	10b2 <fprintf>
        exit(1);
     70c:	4505                	li	a0,1
     70e:	524000ef          	jal	c32 <exit>
        fprintf(2, "grind: pipe failed\n");
     712:	00001597          	auipc	a1,0x1
     716:	cd658593          	addi	a1,a1,-810 # 13e8 <malloc+0x254>
     71a:	4509                	li	a0,2
     71c:	197000ef          	jal	10b2 <fprintf>
        exit(1);
     720:	4505                	li	a0,1
     722:	510000ef          	jal	c32 <exit>
        close(bb[0]);
     726:	f7042503          	lw	a0,-144(s0)
     72a:	530000ef          	jal	c5a <close>
        close(bb[1]);
     72e:	f7442503          	lw	a0,-140(s0)
     732:	528000ef          	jal	c5a <close>
        close(aa[0]);
     736:	f6842503          	lw	a0,-152(s0)
     73a:	520000ef          	jal	c5a <close>
        close(1);
     73e:	4505                	li	a0,1
     740:	51a000ef          	jal	c5a <close>
        if (dup(aa[1]) != 1) {
     744:	f6c42503          	lw	a0,-148(s0)
     748:	562000ef          	jal	caa <dup>
     74c:	4785                	li	a5,1
     74e:	00f50c63          	beq	a0,a5,766 <go+0x6bc>
          fprintf(2, "grind: dup failed\n");
     752:	00001597          	auipc	a1,0x1
     756:	d9e58593          	addi	a1,a1,-610 # 14f0 <malloc+0x35c>
     75a:	4509                	li	a0,2
     75c:	157000ef          	jal	10b2 <fprintf>
          exit(1);
     760:	4505                	li	a0,1
     762:	4d0000ef          	jal	c32 <exit>
        close(aa[1]);
     766:	f6c42503          	lw	a0,-148(s0)
     76a:	4f0000ef          	jal	c5a <close>
        char *args[3] = {"echo", "hi", 0};
     76e:	00001797          	auipc	a5,0x1
     772:	d9a78793          	addi	a5,a5,-614 # 1508 <malloc+0x374>
     776:	f6f43c23          	sd	a5,-136(s0)
     77a:	00001797          	auipc	a5,0x1
     77e:	d9678793          	addi	a5,a5,-618 # 1510 <malloc+0x37c>
     782:	f8f43023          	sd	a5,-128(s0)
     786:	f8043423          	sd	zero,-120(s0)
        exec("grindir/../echo", args);
     78a:	f7840593          	addi	a1,s0,-136
     78e:	00001517          	auipc	a0,0x1
     792:	d8a50513          	addi	a0,a0,-630 # 1518 <malloc+0x384>
     796:	4d4000ef          	jal	c6a <exec>
        fprintf(2, "grind: echo: not found\n");
     79a:	00001597          	auipc	a1,0x1
     79e:	d8e58593          	addi	a1,a1,-626 # 1528 <malloc+0x394>
     7a2:	4509                	li	a0,2
     7a4:	10f000ef          	jal	10b2 <fprintf>
        exit(2);
     7a8:	4509                	li	a0,2
     7aa:	488000ef          	jal	c32 <exit>
        fprintf(2, "grind: fork failed\n");
     7ae:	00001597          	auipc	a1,0x1
     7b2:	bf258593          	addi	a1,a1,-1038 # 13a0 <malloc+0x20c>
     7b6:	4509                	li	a0,2
     7b8:	0fb000ef          	jal	10b2 <fprintf>
        exit(3);
     7bc:	450d                	li	a0,3
     7be:	474000ef          	jal	c32 <exit>
        close(aa[1]);
     7c2:	f6c42503          	lw	a0,-148(s0)
     7c6:	494000ef          	jal	c5a <close>
        close(bb[0]);
     7ca:	f7042503          	lw	a0,-144(s0)
     7ce:	48c000ef          	jal	c5a <close>
        close(0);
     7d2:	4501                	li	a0,0
     7d4:	486000ef          	jal	c5a <close>
        if (dup(aa[0]) != 0) {
     7d8:	f6842503          	lw	a0,-152(s0)
     7dc:	4ce000ef          	jal	caa <dup>
     7e0:	c919                	beqz	a0,7f6 <go+0x74c>
          fprintf(2, "grind: dup failed\n");
     7e2:	00001597          	auipc	a1,0x1
     7e6:	d0e58593          	addi	a1,a1,-754 # 14f0 <malloc+0x35c>
     7ea:	4509                	li	a0,2
     7ec:	0c7000ef          	jal	10b2 <fprintf>
          exit(4);
     7f0:	4511                	li	a0,4
     7f2:	440000ef          	jal	c32 <exit>
        close(aa[0]);
     7f6:	f6842503          	lw	a0,-152(s0)
     7fa:	460000ef          	jal	c5a <close>
        close(1);
     7fe:	4505                	li	a0,1
     800:	45a000ef          	jal	c5a <close>
        if (dup(bb[1]) != 1) {
     804:	f7442503          	lw	a0,-140(s0)
     808:	4a2000ef          	jal	caa <dup>
     80c:	4785                	li	a5,1
     80e:	00f50c63          	beq	a0,a5,826 <go+0x77c>
          fprintf(2, "grind: dup failed\n");
     812:	00001597          	auipc	a1,0x1
     816:	cde58593          	addi	a1,a1,-802 # 14f0 <malloc+0x35c>
     81a:	4509                	li	a0,2
     81c:	097000ef          	jal	10b2 <fprintf>
          exit(5);
     820:	4515                	li	a0,5
     822:	410000ef          	jal	c32 <exit>
        close(bb[1]);
     826:	f7442503          	lw	a0,-140(s0)
     82a:	430000ef          	jal	c5a <close>
        char *args[2] = {"cat", 0};
     82e:	00001797          	auipc	a5,0x1
     832:	d1278793          	addi	a5,a5,-750 # 1540 <malloc+0x3ac>
     836:	f6f43c23          	sd	a5,-136(s0)
     83a:	f8043023          	sd	zero,-128(s0)
        exec("/cat", args);
     83e:	f7840593          	addi	a1,s0,-136
     842:	00001517          	auipc	a0,0x1
     846:	d0650513          	addi	a0,a0,-762 # 1548 <malloc+0x3b4>
     84a:	420000ef          	jal	c6a <exec>
        fprintf(2, "grind: cat: not found\n");
     84e:	00001597          	auipc	a1,0x1
     852:	d0258593          	addi	a1,a1,-766 # 1550 <malloc+0x3bc>
     856:	4509                	li	a0,2
     858:	05b000ef          	jal	10b2 <fprintf>
        exit(6);
     85c:	4519                	li	a0,6
     85e:	3d4000ef          	jal	c32 <exit>
        fprintf(2, "grind: fork failed\n");
     862:	00001597          	auipc	a1,0x1
     866:	b3e58593          	addi	a1,a1,-1218 # 13a0 <malloc+0x20c>
     86a:	4509                	li	a0,2
     86c:	047000ef          	jal	10b2 <fprintf>
        exit(7);
     870:	451d                	li	a0,7
     872:	3c0000ef          	jal	c32 <exit>

0000000000000876 <iter>:
  }
}

void
iter()
{
     876:	7179                	addi	sp,sp,-48
     878:	f406                	sd	ra,40(sp)
     87a:	f022                	sd	s0,32(sp)
     87c:	1800                	addi	s0,sp,48
  unlink("a");
     87e:	00001517          	auipc	a0,0x1
     882:	b3a50513          	addi	a0,a0,-1222 # 13b8 <malloc+0x224>
     886:	3fc000ef          	jal	c82 <unlink>
  unlink("b");
     88a:	00001517          	auipc	a0,0x1
     88e:	ade50513          	addi	a0,a0,-1314 # 1368 <malloc+0x1d4>
     892:	3f0000ef          	jal	c82 <unlink>

  int pid1 = fork();
     896:	394000ef          	jal	c2a <fork>
  if (pid1 < 0) {
     89a:	02054163          	bltz	a0,8bc <iter+0x46>
     89e:	ec26                	sd	s1,24(sp)
     8a0:	84aa                	mv	s1,a0
    printf("grind: fork failed\n");
    exit(1);
  }
  if (pid1 == 0) {
     8a2:	e905                	bnez	a0,8d2 <iter+0x5c>
     8a4:	e84a                	sd	s2,16(sp)
    rand_next ^= 31;
     8a6:	00001717          	auipc	a4,0x1
     8aa:	75a70713          	addi	a4,a4,1882 # 2000 <rand_next>
     8ae:	631c                	ld	a5,0(a4)
     8b0:	01f7c793          	xori	a5,a5,31
     8b4:	e31c                	sd	a5,0(a4)
    go(0);
     8b6:	4501                	li	a0,0
     8b8:	ff2ff0ef          	jal	aa <go>
     8bc:	ec26                	sd	s1,24(sp)
     8be:	e84a                	sd	s2,16(sp)
    printf("grind: fork failed\n");
     8c0:	00001517          	auipc	a0,0x1
     8c4:	ae050513          	addi	a0,a0,-1312 # 13a0 <malloc+0x20c>
     8c8:	015000ef          	jal	10dc <printf>
    exit(1);
     8cc:	4505                	li	a0,1
     8ce:	364000ef          	jal	c32 <exit>
     8d2:	e84a                	sd	s2,16(sp)
    exit(0);
  }

  int pid2 = fork();
     8d4:	356000ef          	jal	c2a <fork>
     8d8:	892a                	mv	s2,a0
  if (pid2 < 0) {
     8da:	02054063          	bltz	a0,8fa <iter+0x84>
    printf("grind: fork failed\n");
    exit(1);
  }
  if (pid2 == 0) {
     8de:	e51d                	bnez	a0,90c <iter+0x96>
    rand_next ^= 7177;
     8e0:	00001697          	auipc	a3,0x1
     8e4:	72068693          	addi	a3,a3,1824 # 2000 <rand_next>
     8e8:	629c                	ld	a5,0(a3)
     8ea:	6709                	lui	a4,0x2
     8ec:	c0970713          	addi	a4,a4,-1015 # 1c09 <digits+0x609>
     8f0:	8fb9                	xor	a5,a5,a4
     8f2:	e29c                	sd	a5,0(a3)
    go(1);
     8f4:	4505                	li	a0,1
     8f6:	fb4ff0ef          	jal	aa <go>
    printf("grind: fork failed\n");
     8fa:	00001517          	auipc	a0,0x1
     8fe:	aa650513          	addi	a0,a0,-1370 # 13a0 <malloc+0x20c>
     902:	7da000ef          	jal	10dc <printf>
    exit(1);
     906:	4505                	li	a0,1
     908:	32a000ef          	jal	c32 <exit>
    exit(0);
  }

  int st1 = -1;
     90c:	57fd                	li	a5,-1
     90e:	fcf42e23          	sw	a5,-36(s0)
  wait(&st1);
     912:	fdc40513          	addi	a0,s0,-36
     916:	324000ef          	jal	c3a <wait>
  if (st1 != 0) {
     91a:	fdc42783          	lw	a5,-36(s0)
     91e:	eb99                	bnez	a5,934 <iter+0xbe>
    kill(pid1);
    kill(pid2);
  }
  int st2 = -1;
     920:	57fd                	li	a5,-1
     922:	fcf42c23          	sw	a5,-40(s0)
  wait(&st2);
     926:	fd840513          	addi	a0,s0,-40
     92a:	310000ef          	jal	c3a <wait>

  exit(0);
     92e:	4501                	li	a0,0
     930:	302000ef          	jal	c32 <exit>
    kill(pid1);
     934:	8526                	mv	a0,s1
     936:	32c000ef          	jal	c62 <kill>
    kill(pid2);
     93a:	854a                	mv	a0,s2
     93c:	326000ef          	jal	c62 <kill>
     940:	b7c5                	j	920 <iter+0xaa>

0000000000000942 <main>:
}

int
main()
{
     942:	1101                	addi	sp,sp,-32
     944:	ec06                	sd	ra,24(sp)
     946:	e822                	sd	s0,16(sp)
     948:	e426                	sd	s1,8(sp)
     94a:	e04a                	sd	s2,0(sp)
     94c:	1000                	addi	s0,sp,32
      exit(0);
    }
    if (pid > 0) {
      wait(0);
    }
    pause(20);
     94e:	4951                	li	s2,20
    rand_next += 1;
     950:	00001497          	auipc	s1,0x1
     954:	6b048493          	addi	s1,s1,1712 # 2000 <rand_next>
     958:	a809                	j	96a <main+0x28>
      iter();
     95a:	f1dff0ef          	jal	876 <iter>
    pause(20);
     95e:	854a                	mv	a0,s2
     960:	362000ef          	jal	cc2 <pause>
    rand_next += 1;
     964:	609c                	ld	a5,0(s1)
     966:	0785                	addi	a5,a5,1
     968:	e09c                	sd	a5,0(s1)
    int pid = fork();
     96a:	2c0000ef          	jal	c2a <fork>
    if (pid == 0) {
     96e:	d575                	beqz	a0,95a <main+0x18>
    if (pid > 0) {
     970:	fea057e3          	blez	a0,95e <main+0x1c>
      wait(0);
     974:	4501                	li	a0,0
     976:	2c4000ef          	jal	c3a <wait>
     97a:	b7d5                	j	95e <main+0x1c>

000000000000097c <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     97c:	1141                	addi	sp,sp,-16
     97e:	e406                	sd	ra,8(sp)
     980:	e022                	sd	s0,0(sp)
     982:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     984:	fbfff0ef          	jal	942 <main>
  exit(r);
     988:	2aa000ef          	jal	c32 <exit>

000000000000098c <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
     98c:	1141                	addi	sp,sp,-16
     98e:	e406                	sd	ra,8(sp)
     990:	e022                	sd	s0,0(sp)
     992:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
     994:	87aa                	mv	a5,a0
     996:	0585                	addi	a1,a1,1
     998:	0785                	addi	a5,a5,1
     99a:	fff5c703          	lbu	a4,-1(a1)
     99e:	fee78fa3          	sb	a4,-1(a5)
     9a2:	fb75                	bnez	a4,996 <strcpy+0xa>
    ;
  return os;
}
     9a4:	60a2                	ld	ra,8(sp)
     9a6:	6402                	ld	s0,0(sp)
     9a8:	0141                	addi	sp,sp,16
     9aa:	8082                	ret

00000000000009ac <strcmp>:

int
strcmp(const char *p, const char *q)
{
     9ac:	1141                	addi	sp,sp,-16
     9ae:	e406                	sd	ra,8(sp)
     9b0:	e022                	sd	s0,0(sp)
     9b2:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
     9b4:	00054783          	lbu	a5,0(a0)
     9b8:	cb91                	beqz	a5,9cc <strcmp+0x20>
     9ba:	0005c703          	lbu	a4,0(a1)
     9be:	00f71763          	bne	a4,a5,9cc <strcmp+0x20>
    p++, q++;
     9c2:	0505                	addi	a0,a0,1
     9c4:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
     9c6:	00054783          	lbu	a5,0(a0)
     9ca:	fbe5                	bnez	a5,9ba <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
     9cc:	0005c503          	lbu	a0,0(a1)
}
     9d0:	40a7853b          	subw	a0,a5,a0
     9d4:	60a2                	ld	ra,8(sp)
     9d6:	6402                	ld	s0,0(sp)
     9d8:	0141                	addi	sp,sp,16
     9da:	8082                	ret

00000000000009dc <strlen>:

uint
strlen(const char *s)
{
     9dc:	1141                	addi	sp,sp,-16
     9de:	e406                	sd	ra,8(sp)
     9e0:	e022                	sd	s0,0(sp)
     9e2:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
     9e4:	00054783          	lbu	a5,0(a0)
     9e8:	cf91                	beqz	a5,a04 <strlen+0x28>
     9ea:	00150793          	addi	a5,a0,1
     9ee:	86be                	mv	a3,a5
     9f0:	0785                	addi	a5,a5,1
     9f2:	fff7c703          	lbu	a4,-1(a5)
     9f6:	ff65                	bnez	a4,9ee <strlen+0x12>
     9f8:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
     9fc:	60a2                	ld	ra,8(sp)
     9fe:	6402                	ld	s0,0(sp)
     a00:	0141                	addi	sp,sp,16
     a02:	8082                	ret
  for (n = 0; s[n]; n++)
     a04:	4501                	li	a0,0
     a06:	bfdd                	j	9fc <strlen+0x20>

0000000000000a08 <memset>:

void *
memset(void *dst, int c, uint n)
{
     a08:	1141                	addi	sp,sp,-16
     a0a:	e406                	sd	ra,8(sp)
     a0c:	e022                	sd	s0,0(sp)
     a0e:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
     a10:	ca19                	beqz	a2,a26 <memset+0x1e>
     a12:	87aa                	mv	a5,a0
     a14:	1602                	slli	a2,a2,0x20
     a16:	9201                	srli	a2,a2,0x20
     a18:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     a1c:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
     a20:	0785                	addi	a5,a5,1
     a22:	fee79de3          	bne	a5,a4,a1c <memset+0x14>
  }
  return dst;
}
     a26:	60a2                	ld	ra,8(sp)
     a28:	6402                	ld	s0,0(sp)
     a2a:	0141                	addi	sp,sp,16
     a2c:	8082                	ret

0000000000000a2e <strchr>:

char *
strchr(const char *s, char c)
{
     a2e:	1141                	addi	sp,sp,-16
     a30:	e406                	sd	ra,8(sp)
     a32:	e022                	sd	s0,0(sp)
     a34:	0800                	addi	s0,sp,16
  for (; *s; s++)
     a36:	00054783          	lbu	a5,0(a0)
     a3a:	cf81                	beqz	a5,a52 <strchr+0x24>
    if (*s == c)
     a3c:	00f58763          	beq	a1,a5,a4a <strchr+0x1c>
  for (; *s; s++)
     a40:	0505                	addi	a0,a0,1
     a42:	00054783          	lbu	a5,0(a0)
     a46:	fbfd                	bnez	a5,a3c <strchr+0xe>
      return (char *)s;
  return 0;
     a48:	4501                	li	a0,0
}
     a4a:	60a2                	ld	ra,8(sp)
     a4c:	6402                	ld	s0,0(sp)
     a4e:	0141                	addi	sp,sp,16
     a50:	8082                	ret
  return 0;
     a52:	4501                	li	a0,0
     a54:	bfdd                	j	a4a <strchr+0x1c>

0000000000000a56 <gets>:

char *
gets(char *buf, int max)
{
     a56:	711d                	addi	sp,sp,-96
     a58:	ec86                	sd	ra,88(sp)
     a5a:	e8a2                	sd	s0,80(sp)
     a5c:	e4a6                	sd	s1,72(sp)
     a5e:	e0ca                	sd	s2,64(sp)
     a60:	fc4e                	sd	s3,56(sp)
     a62:	f852                	sd	s4,48(sp)
     a64:	f456                	sd	s5,40(sp)
     a66:	f05a                	sd	s6,32(sp)
     a68:	ec5e                	sd	s7,24(sp)
     a6a:	e862                	sd	s8,16(sp)
     a6c:	1080                	addi	s0,sp,96
     a6e:	8baa                	mv	s7,a0
     a70:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
     a72:	892a                	mv	s2,a0
     a74:	4481                	li	s1,0
    cc = read(0, &c, 1);
     a76:	faf40b13          	addi	s6,s0,-81
     a7a:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
     a7c:	8c26                	mv	s8,s1
     a7e:	0014899b          	addiw	s3,s1,1
     a82:	84ce                	mv	s1,s3
     a84:	0349d463          	bge	s3,s4,aac <gets+0x56>
    cc = read(0, &c, 1);
     a88:	8656                	mv	a2,s5
     a8a:	85da                	mv	a1,s6
     a8c:	4501                	li	a0,0
     a8e:	1bc000ef          	jal	c4a <read>
    if (cc < 1)
     a92:	00a05d63          	blez	a0,aac <gets+0x56>
      break;
    buf[i++] = c;
     a96:	faf44783          	lbu	a5,-81(s0)
     a9a:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
     a9e:	0905                	addi	s2,s2,1
     aa0:	ff678713          	addi	a4,a5,-10
     aa4:	c319                	beqz	a4,aaa <gets+0x54>
     aa6:	17cd                	addi	a5,a5,-13
     aa8:	fbf1                	bnez	a5,a7c <gets+0x26>
    buf[i++] = c;
     aaa:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
     aac:	9c5e                	add	s8,s8,s7
     aae:	000c0023          	sb	zero,0(s8)
  return buf;
}
     ab2:	855e                	mv	a0,s7
     ab4:	60e6                	ld	ra,88(sp)
     ab6:	6446                	ld	s0,80(sp)
     ab8:	64a6                	ld	s1,72(sp)
     aba:	6906                	ld	s2,64(sp)
     abc:	79e2                	ld	s3,56(sp)
     abe:	7a42                	ld	s4,48(sp)
     ac0:	7aa2                	ld	s5,40(sp)
     ac2:	7b02                	ld	s6,32(sp)
     ac4:	6be2                	ld	s7,24(sp)
     ac6:	6c42                	ld	s8,16(sp)
     ac8:	6125                	addi	sp,sp,96
     aca:	8082                	ret

0000000000000acc <stat>:

int
stat(const char *n, struct stat *st)
{
     acc:	1101                	addi	sp,sp,-32
     ace:	ec06                	sd	ra,24(sp)
     ad0:	e822                	sd	s0,16(sp)
     ad2:	e04a                	sd	s2,0(sp)
     ad4:	1000                	addi	s0,sp,32
     ad6:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     ad8:	4581                	li	a1,0
     ada:	198000ef          	jal	c72 <open>
  if (fd < 0)
     ade:	02054263          	bltz	a0,b02 <stat+0x36>
     ae2:	e426                	sd	s1,8(sp)
     ae4:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     ae6:	85ca                	mv	a1,s2
     ae8:	1a2000ef          	jal	c8a <fstat>
     aec:	892a                	mv	s2,a0
  close(fd);
     aee:	8526                	mv	a0,s1
     af0:	16a000ef          	jal	c5a <close>
  return r;
     af4:	64a2                	ld	s1,8(sp)
}
     af6:	854a                	mv	a0,s2
     af8:	60e2                	ld	ra,24(sp)
     afa:	6442                	ld	s0,16(sp)
     afc:	6902                	ld	s2,0(sp)
     afe:	6105                	addi	sp,sp,32
     b00:	8082                	ret
    return -1;
     b02:	57fd                	li	a5,-1
     b04:	893e                	mv	s2,a5
     b06:	bfc5                	j	af6 <stat+0x2a>

0000000000000b08 <atoi>:

int
atoi(const char *s)
{
     b08:	1141                	addi	sp,sp,-16
     b0a:	e406                	sd	ra,8(sp)
     b0c:	e022                	sd	s0,0(sp)
     b0e:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
     b10:	00054683          	lbu	a3,0(a0)
     b14:	fd06879b          	addiw	a5,a3,-48
     b18:	0ff7f793          	zext.b	a5,a5
     b1c:	4625                	li	a2,9
     b1e:	02f66963          	bltu	a2,a5,b50 <atoi+0x48>
     b22:	872a                	mv	a4,a0
  n = 0;
     b24:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
     b26:	0705                	addi	a4,a4,1
     b28:	0025179b          	slliw	a5,a0,0x2
     b2c:	9fa9                	addw	a5,a5,a0
     b2e:	0017979b          	slliw	a5,a5,0x1
     b32:	9fb5                	addw	a5,a5,a3
     b34:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
     b38:	00074683          	lbu	a3,0(a4)
     b3c:	fd06879b          	addiw	a5,a3,-48
     b40:	0ff7f793          	zext.b	a5,a5
     b44:	fef671e3          	bgeu	a2,a5,b26 <atoi+0x1e>
  return n;
}
     b48:	60a2                	ld	ra,8(sp)
     b4a:	6402                	ld	s0,0(sp)
     b4c:	0141                	addi	sp,sp,16
     b4e:	8082                	ret
  n = 0;
     b50:	4501                	li	a0,0
     b52:	bfdd                	j	b48 <atoi+0x40>

0000000000000b54 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
     b54:	1141                	addi	sp,sp,-16
     b56:	e406                	sd	ra,8(sp)
     b58:	e022                	sd	s0,0(sp)
     b5a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     b5c:	02b57563          	bgeu	a0,a1,b86 <memmove+0x32>
    while (n-- > 0)
     b60:	00c05f63          	blez	a2,b7e <memmove+0x2a>
     b64:	1602                	slli	a2,a2,0x20
     b66:	9201                	srli	a2,a2,0x20
     b68:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     b6c:	872a                	mv	a4,a0
      *dst++ = *src++;
     b6e:	0585                	addi	a1,a1,1
     b70:	0705                	addi	a4,a4,1
     b72:	fff5c683          	lbu	a3,-1(a1)
     b76:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
     b7a:	fee79ae3          	bne	a5,a4,b6e <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     b7e:	60a2                	ld	ra,8(sp)
     b80:	6402                	ld	s0,0(sp)
     b82:	0141                	addi	sp,sp,16
     b84:	8082                	ret
    while (n-- > 0)
     b86:	fec05ce3          	blez	a2,b7e <memmove+0x2a>
    dst += n;
     b8a:	00c50733          	add	a4,a0,a2
    src += n;
     b8e:	95b2                	add	a1,a1,a2
     b90:	fff6079b          	addiw	a5,a2,-1
     b94:	1782                	slli	a5,a5,0x20
     b96:	9381                	srli	a5,a5,0x20
     b98:	fff7c793          	not	a5,a5
     b9c:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     b9e:	15fd                	addi	a1,a1,-1
     ba0:	177d                	addi	a4,a4,-1
     ba2:	0005c683          	lbu	a3,0(a1)
     ba6:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
     baa:	fef71ae3          	bne	a4,a5,b9e <memmove+0x4a>
     bae:	bfc1                	j	b7e <memmove+0x2a>

0000000000000bb0 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     bb0:	1141                	addi	sp,sp,-16
     bb2:	e406                	sd	ra,8(sp)
     bb4:	e022                	sd	s0,0(sp)
     bb6:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     bb8:	c61d                	beqz	a2,be6 <memcmp+0x36>
     bba:	1602                	slli	a2,a2,0x20
     bbc:	9201                	srli	a2,a2,0x20
     bbe:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
     bc2:	00054783          	lbu	a5,0(a0)
     bc6:	0005c703          	lbu	a4,0(a1)
     bca:	00e79863          	bne	a5,a4,bda <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
     bce:	0505                	addi	a0,a0,1
    p2++;
     bd0:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     bd2:	fed518e3          	bne	a0,a3,bc2 <memcmp+0x12>
  }
  return 0;
     bd6:	4501                	li	a0,0
     bd8:	a019                	j	bde <memcmp+0x2e>
      return *p1 - *p2;
     bda:	40e7853b          	subw	a0,a5,a4
}
     bde:	60a2                	ld	ra,8(sp)
     be0:	6402                	ld	s0,0(sp)
     be2:	0141                	addi	sp,sp,16
     be4:	8082                	ret
  return 0;
     be6:	4501                	li	a0,0
     be8:	bfdd                	j	bde <memcmp+0x2e>

0000000000000bea <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     bea:	1141                	addi	sp,sp,-16
     bec:	e406                	sd	ra,8(sp)
     bee:	e022                	sd	s0,0(sp)
     bf0:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     bf2:	f63ff0ef          	jal	b54 <memmove>
}
     bf6:	60a2                	ld	ra,8(sp)
     bf8:	6402                	ld	s0,0(sp)
     bfa:	0141                	addi	sp,sp,16
     bfc:	8082                	ret

0000000000000bfe <sbrk>:

char *
sbrk(int n)
{
     bfe:	1141                	addi	sp,sp,-16
     c00:	e406                	sd	ra,8(sp)
     c02:	e022                	sd	s0,0(sp)
     c04:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     c06:	4585                	li	a1,1
     c08:	0b2000ef          	jal	cba <sys_sbrk>
}
     c0c:	60a2                	ld	ra,8(sp)
     c0e:	6402                	ld	s0,0(sp)
     c10:	0141                	addi	sp,sp,16
     c12:	8082                	ret

0000000000000c14 <sbrklazy>:

char *
sbrklazy(int n)
{
     c14:	1141                	addi	sp,sp,-16
     c16:	e406                	sd	ra,8(sp)
     c18:	e022                	sd	s0,0(sp)
     c1a:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     c1c:	4589                	li	a1,2
     c1e:	09c000ef          	jal	cba <sys_sbrk>
}
     c22:	60a2                	ld	ra,8(sp)
     c24:	6402                	ld	s0,0(sp)
     c26:	0141                	addi	sp,sp,16
     c28:	8082                	ret

0000000000000c2a <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     c2a:	4885                	li	a7,1
 ecall
     c2c:	00000073          	ecall
 ret
     c30:	8082                	ret

0000000000000c32 <exit>:
.global exit
exit:
 li a7, SYS_exit
     c32:	4889                	li	a7,2
 ecall
     c34:	00000073          	ecall
 ret
     c38:	8082                	ret

0000000000000c3a <wait>:
.global wait
wait:
 li a7, SYS_wait
     c3a:	488d                	li	a7,3
 ecall
     c3c:	00000073          	ecall
 ret
     c40:	8082                	ret

0000000000000c42 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     c42:	4891                	li	a7,4
 ecall
     c44:	00000073          	ecall
 ret
     c48:	8082                	ret

0000000000000c4a <read>:
.global read
read:
 li a7, SYS_read
     c4a:	4895                	li	a7,5
 ecall
     c4c:	00000073          	ecall
 ret
     c50:	8082                	ret

0000000000000c52 <write>:
.global write
write:
 li a7, SYS_write
     c52:	48c1                	li	a7,16
 ecall
     c54:	00000073          	ecall
 ret
     c58:	8082                	ret

0000000000000c5a <close>:
.global close
close:
 li a7, SYS_close
     c5a:	48d5                	li	a7,21
 ecall
     c5c:	00000073          	ecall
 ret
     c60:	8082                	ret

0000000000000c62 <kill>:
.global kill
kill:
 li a7, SYS_kill
     c62:	4899                	li	a7,6
 ecall
     c64:	00000073          	ecall
 ret
     c68:	8082                	ret

0000000000000c6a <exec>:
.global exec
exec:
 li a7, SYS_exec
     c6a:	489d                	li	a7,7
 ecall
     c6c:	00000073          	ecall
 ret
     c70:	8082                	ret

0000000000000c72 <open>:
.global open
open:
 li a7, SYS_open
     c72:	48bd                	li	a7,15
 ecall
     c74:	00000073          	ecall
 ret
     c78:	8082                	ret

0000000000000c7a <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     c7a:	48c5                	li	a7,17
 ecall
     c7c:	00000073          	ecall
 ret
     c80:	8082                	ret

0000000000000c82 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     c82:	48c9                	li	a7,18
 ecall
     c84:	00000073          	ecall
 ret
     c88:	8082                	ret

0000000000000c8a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     c8a:	48a1                	li	a7,8
 ecall
     c8c:	00000073          	ecall
 ret
     c90:	8082                	ret

0000000000000c92 <link>:
.global link
link:
 li a7, SYS_link
     c92:	48cd                	li	a7,19
 ecall
     c94:	00000073          	ecall
 ret
     c98:	8082                	ret

0000000000000c9a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     c9a:	48d1                	li	a7,20
 ecall
     c9c:	00000073          	ecall
 ret
     ca0:	8082                	ret

0000000000000ca2 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     ca2:	48a5                	li	a7,9
 ecall
     ca4:	00000073          	ecall
 ret
     ca8:	8082                	ret

0000000000000caa <dup>:
.global dup
dup:
 li a7, SYS_dup
     caa:	48a9                	li	a7,10
 ecall
     cac:	00000073          	ecall
 ret
     cb0:	8082                	ret

0000000000000cb2 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     cb2:	48ad                	li	a7,11
 ecall
     cb4:	00000073          	ecall
 ret
     cb8:	8082                	ret

0000000000000cba <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     cba:	48b1                	li	a7,12
 ecall
     cbc:	00000073          	ecall
 ret
     cc0:	8082                	ret

0000000000000cc2 <pause>:
.global pause
pause:
 li a7, SYS_pause
     cc2:	48b5                	li	a7,13
 ecall
     cc4:	00000073          	ecall
 ret
     cc8:	8082                	ret

0000000000000cca <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     cca:	48b9                	li	a7,14
 ecall
     ccc:	00000073          	ecall
 ret
     cd0:	8082                	ret

0000000000000cd2 <sync>:
.global sync
sync:
 li a7, SYS_sync
     cd2:	48d9                	li	a7,22
 ecall
     cd4:	00000073          	ecall
 ret
     cd8:	8082                	ret

0000000000000cda <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
     cda:	48dd                	li	a7,23
 ecall
     cdc:	00000073          	ecall
 ret
     ce0:	8082                	ret

0000000000000ce2 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
     ce2:	48e1                	li	a7,24
 ecall
     ce4:	00000073          	ecall
 ret
     ce8:	8082                	ret

0000000000000cea <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
     cea:	48e5                	li	a7,25
 ecall
     cec:	00000073          	ecall
 ret
     cf0:	8082                	ret

0000000000000cf2 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
     cf2:	48e9                	li	a7,26
 ecall
     cf4:	00000073          	ecall
 ret
     cf8:	8082                	ret

0000000000000cfa <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
     cfa:	48ed                	li	a7,27
 ecall
     cfc:	00000073          	ecall
 ret
     d00:	8082                	ret

0000000000000d02 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
     d02:	48f1                	li	a7,28
 ecall
     d04:	00000073          	ecall
 ret
     d08:	8082                	ret

0000000000000d0a <klog>:
.global klog
klog:
 li a7, SYS_klog
     d0a:	48f5                	li	a7,29
 ecall
     d0c:	00000073          	ecall
 ret
     d10:	8082                	ret

0000000000000d12 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
     d12:	48f9                	li	a7,30
 ecall
     d14:	00000073          	ecall
 ret
     d18:	8082                	ret

0000000000000d1a <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
     d1a:	48fd                	li	a7,31
 ecall
     d1c:	00000073          	ecall
 ret
     d20:	8082                	ret

0000000000000d22 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
     d22:	02000893          	li	a7,32
 ecall
     d26:	00000073          	ecall
 ret
     d2a:	8082                	ret

0000000000000d2c <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
     d2c:	02100893          	li	a7,33
 ecall
     d30:	00000073          	ecall
 ret
     d34:	8082                	ret

0000000000000d36 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     d36:	1101                	addi	sp,sp,-32
     d38:	ec06                	sd	ra,24(sp)
     d3a:	e822                	sd	s0,16(sp)
     d3c:	1000                	addi	s0,sp,32
     d3e:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     d42:	4605                	li	a2,1
     d44:	fef40593          	addi	a1,s0,-17
     d48:	f0bff0ef          	jal	c52 <write>
}
     d4c:	60e2                	ld	ra,24(sp)
     d4e:	6442                	ld	s0,16(sp)
     d50:	6105                	addi	sp,sp,32
     d52:	8082                	ret

0000000000000d54 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     d54:	715d                	addi	sp,sp,-80
     d56:	e486                	sd	ra,72(sp)
     d58:	e0a2                	sd	s0,64(sp)
     d5a:	f84a                	sd	s2,48(sp)
     d5c:	f44e                	sd	s3,40(sp)
     d5e:	0880                	addi	s0,sp,80
     d60:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     d62:	c6d1                	beqz	a3,dee <printint+0x9a>
     d64:	0805d563          	bgez	a1,dee <printint+0x9a>
    neg = 1;
    x = -xx;
     d68:	40b005b3          	neg	a1,a1
    neg = 1;
     d6c:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     d6e:	fb840993          	addi	s3,s0,-72
  neg = 0;
     d72:	86ce                	mv	a3,s3
  i = 0;
     d74:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     d76:	00001817          	auipc	a6,0x1
     d7a:	88a80813          	addi	a6,a6,-1910 # 1600 <digits>
     d7e:	88ba                	mv	a7,a4
     d80:	0017051b          	addiw	a0,a4,1
     d84:	872a                	mv	a4,a0
     d86:	02c5f7b3          	remu	a5,a1,a2
     d8a:	97c2                	add	a5,a5,a6
     d8c:	0007c783          	lbu	a5,0(a5)
     d90:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     d94:	87ae                	mv	a5,a1
     d96:	02c5d5b3          	divu	a1,a1,a2
     d9a:	0685                	addi	a3,a3,1
     d9c:	fec7f1e3          	bgeu	a5,a2,d7e <printint+0x2a>
  if (neg)
     da0:	00030c63          	beqz	t1,db8 <printint+0x64>
    buf[i++] = '-';
     da4:	fd050793          	addi	a5,a0,-48
     da8:	00878533          	add	a0,a5,s0
     dac:	02d00793          	li	a5,45
     db0:	fef50423          	sb	a5,-24(a0)
     db4:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     db8:	02e05563          	blez	a4,de2 <printint+0x8e>
     dbc:	fc26                	sd	s1,56(sp)
     dbe:	377d                	addiw	a4,a4,-1
     dc0:	00e984b3          	add	s1,s3,a4
     dc4:	19fd                	addi	s3,s3,-1
     dc6:	99ba                	add	s3,s3,a4
     dc8:	1702                	slli	a4,a4,0x20
     dca:	9301                	srli	a4,a4,0x20
     dcc:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     dd0:	0004c583          	lbu	a1,0(s1)
     dd4:	854a                	mv	a0,s2
     dd6:	f61ff0ef          	jal	d36 <putc>
  while (--i >= 0)
     dda:	14fd                	addi	s1,s1,-1
     ddc:	ff349ae3          	bne	s1,s3,dd0 <printint+0x7c>
     de0:	74e2                	ld	s1,56(sp)
}
     de2:	60a6                	ld	ra,72(sp)
     de4:	6406                	ld	s0,64(sp)
     de6:	7942                	ld	s2,48(sp)
     de8:	79a2                	ld	s3,40(sp)
     dea:	6161                	addi	sp,sp,80
     dec:	8082                	ret
  neg = 0;
     dee:	4301                	li	t1,0
     df0:	bfbd                	j	d6e <printint+0x1a>

0000000000000df2 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     df2:	711d                	addi	sp,sp,-96
     df4:	ec86                	sd	ra,88(sp)
     df6:	e8a2                	sd	s0,80(sp)
     df8:	e4a6                	sd	s1,72(sp)
     dfa:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     dfc:	0005c483          	lbu	s1,0(a1)
     e00:	22048363          	beqz	s1,1026 <vprintf+0x234>
     e04:	e0ca                	sd	s2,64(sp)
     e06:	fc4e                	sd	s3,56(sp)
     e08:	f852                	sd	s4,48(sp)
     e0a:	f456                	sd	s5,40(sp)
     e0c:	f05a                	sd	s6,32(sp)
     e0e:	ec5e                	sd	s7,24(sp)
     e10:	e862                	sd	s8,16(sp)
     e12:	8b2a                	mv	s6,a0
     e14:	8a2e                	mv	s4,a1
     e16:	8bb2                	mv	s7,a2
  state = 0;
     e18:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
     e1a:	4901                	li	s2,0
     e1c:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
     e1e:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
     e22:	06400c13          	li	s8,100
     e26:	a00d                	j	e48 <vprintf+0x56>
        putc(fd, c0);
     e28:	85a6                	mv	a1,s1
     e2a:	855a                	mv	a0,s6
     e2c:	f0bff0ef          	jal	d36 <putc>
     e30:	a019                	j	e36 <vprintf+0x44>
    } else if (state == '%') {
     e32:	03598363          	beq	s3,s5,e58 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
     e36:	0019079b          	addiw	a5,s2,1
     e3a:	893e                	mv	s2,a5
     e3c:	873e                	mv	a4,a5
     e3e:	97d2                	add	a5,a5,s4
     e40:	0007c483          	lbu	s1,0(a5)
     e44:	1c048a63          	beqz	s1,1018 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
     e48:	0004879b          	sext.w	a5,s1
    if (state == 0) {
     e4c:	fe0993e3          	bnez	s3,e32 <vprintf+0x40>
      if (c0 == '%') {
     e50:	fd579ce3          	bne	a5,s5,e28 <vprintf+0x36>
        state = '%';
     e54:	89be                	mv	s3,a5
     e56:	b7c5                	j	e36 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
     e58:	00ea06b3          	add	a3,s4,a4
     e5c:	0016c603          	lbu	a2,1(a3)
      if (c1)
     e60:	1c060863          	beqz	a2,1030 <vprintf+0x23e>
      if (c0 == 'd') {
     e64:	03878763          	beq	a5,s8,e92 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
     e68:	f9478693          	addi	a3,a5,-108
     e6c:	0016b693          	seqz	a3,a3
     e70:	f9c60593          	addi	a1,a2,-100
     e74:	e99d                	bnez	a1,eaa <vprintf+0xb8>
     e76:	ca95                	beqz	a3,eaa <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
     e78:	008b8493          	addi	s1,s7,8
     e7c:	4685                	li	a3,1
     e7e:	4629                	li	a2,10
     e80:	000bb583          	ld	a1,0(s7)
     e84:	855a                	mv	a0,s6
     e86:	ecfff0ef          	jal	d54 <printint>
        i += 1;
     e8a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     e8c:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     e8e:	4981                	li	s3,0
     e90:	b75d                	j	e36 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
     e92:	008b8493          	addi	s1,s7,8
     e96:	4685                	li	a3,1
     e98:	4629                	li	a2,10
     e9a:	000ba583          	lw	a1,0(s7)
     e9e:	855a                	mv	a0,s6
     ea0:	eb5ff0ef          	jal	d54 <printint>
     ea4:	8ba6                	mv	s7,s1
      state = 0;
     ea6:	4981                	li	s3,0
     ea8:	b779                	j	e36 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
     eaa:	9752                	add	a4,a4,s4
     eac:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
     eb0:	f9460713          	addi	a4,a2,-108
     eb4:	00173713          	seqz	a4,a4
     eb8:	8f75                	and	a4,a4,a3
     eba:	f9c58513          	addi	a0,a1,-100
     ebe:	18051363          	bnez	a0,1044 <vprintf+0x252>
     ec2:	18070163          	beqz	a4,1044 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
     ec6:	008b8493          	addi	s1,s7,8
     eca:	4685                	li	a3,1
     ecc:	4629                	li	a2,10
     ece:	000bb583          	ld	a1,0(s7)
     ed2:	855a                	mv	a0,s6
     ed4:	e81ff0ef          	jal	d54 <printint>
        i += 2;
     ed8:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     eda:	8ba6                	mv	s7,s1
      state = 0;
     edc:	4981                	li	s3,0
        i += 2;
     ede:	bfa1                	j	e36 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
     ee0:	008b8493          	addi	s1,s7,8
     ee4:	4681                	li	a3,0
     ee6:	4629                	li	a2,10
     ee8:	000be583          	lwu	a1,0(s7)
     eec:	855a                	mv	a0,s6
     eee:	e67ff0ef          	jal	d54 <printint>
     ef2:	8ba6                	mv	s7,s1
      state = 0;
     ef4:	4981                	li	s3,0
     ef6:	b781                	j	e36 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     ef8:	008b8493          	addi	s1,s7,8
     efc:	4681                	li	a3,0
     efe:	4629                	li	a2,10
     f00:	000bb583          	ld	a1,0(s7)
     f04:	855a                	mv	a0,s6
     f06:	e4fff0ef          	jal	d54 <printint>
        i += 1;
     f0a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     f0c:	8ba6                	mv	s7,s1
      state = 0;
     f0e:	4981                	li	s3,0
     f10:	b71d                	j	e36 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     f12:	008b8493          	addi	s1,s7,8
     f16:	4681                	li	a3,0
     f18:	4629                	li	a2,10
     f1a:	000bb583          	ld	a1,0(s7)
     f1e:	855a                	mv	a0,s6
     f20:	e35ff0ef          	jal	d54 <printint>
        i += 2;
     f24:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     f26:	8ba6                	mv	s7,s1
      state = 0;
     f28:	4981                	li	s3,0
        i += 2;
     f2a:	b731                	j	e36 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
     f2c:	008b8493          	addi	s1,s7,8
     f30:	4681                	li	a3,0
     f32:	4641                	li	a2,16
     f34:	000be583          	lwu	a1,0(s7)
     f38:	855a                	mv	a0,s6
     f3a:	e1bff0ef          	jal	d54 <printint>
     f3e:	8ba6                	mv	s7,s1
      state = 0;
     f40:	4981                	li	s3,0
     f42:	bdd5                	j	e36 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
     f44:	008b8493          	addi	s1,s7,8
     f48:	4681                	li	a3,0
     f4a:	4641                	li	a2,16
     f4c:	000bb583          	ld	a1,0(s7)
     f50:	855a                	mv	a0,s6
     f52:	e03ff0ef          	jal	d54 <printint>
        i += 1;
     f56:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
     f58:	8ba6                	mv	s7,s1
      state = 0;
     f5a:	4981                	li	s3,0
     f5c:	bde9                	j	e36 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
     f5e:	008b8493          	addi	s1,s7,8
     f62:	4681                	li	a3,0
     f64:	4641                	li	a2,16
     f66:	000bb583          	ld	a1,0(s7)
     f6a:	855a                	mv	a0,s6
     f6c:	de9ff0ef          	jal	d54 <printint>
        i += 2;
     f70:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     f72:	8ba6                	mv	s7,s1
      state = 0;
     f74:	4981                	li	s3,0
        i += 2;
     f76:	b5c1                	j	e36 <vprintf+0x44>
     f78:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
     f7a:	008b8793          	addi	a5,s7,8
     f7e:	8cbe                	mv	s9,a5
     f80:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
     f84:	03000593          	li	a1,48
     f88:	855a                	mv	a0,s6
     f8a:	dadff0ef          	jal	d36 <putc>
  putc(fd, 'x');
     f8e:	07800593          	li	a1,120
     f92:	855a                	mv	a0,s6
     f94:	da3ff0ef          	jal	d36 <putc>
     f98:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
     f9a:	00000b97          	auipc	s7,0x0
     f9e:	666b8b93          	addi	s7,s7,1638 # 1600 <digits>
     fa2:	03c9d793          	srli	a5,s3,0x3c
     fa6:	97de                	add	a5,a5,s7
     fa8:	0007c583          	lbu	a1,0(a5)
     fac:	855a                	mv	a0,s6
     fae:	d89ff0ef          	jal	d36 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
     fb2:	0992                	slli	s3,s3,0x4
     fb4:	34fd                	addiw	s1,s1,-1
     fb6:	f4f5                	bnez	s1,fa2 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
     fb8:	8be6                	mv	s7,s9
      state = 0;
     fba:	4981                	li	s3,0
     fbc:	6ca2                	ld	s9,8(sp)
     fbe:	bda5                	j	e36 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
     fc0:	008b8493          	addi	s1,s7,8
     fc4:	000bc583          	lbu	a1,0(s7)
     fc8:	855a                	mv	a0,s6
     fca:	d6dff0ef          	jal	d36 <putc>
     fce:	8ba6                	mv	s7,s1
      state = 0;
     fd0:	4981                	li	s3,0
     fd2:	b595                	j	e36 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
     fd4:	008b8993          	addi	s3,s7,8
     fd8:	000bb483          	ld	s1,0(s7)
     fdc:	cc91                	beqz	s1,ff8 <vprintf+0x206>
        for (; *s; s++)
     fde:	0004c583          	lbu	a1,0(s1)
     fe2:	c985                	beqz	a1,1012 <vprintf+0x220>
          putc(fd, *s);
     fe4:	855a                	mv	a0,s6
     fe6:	d51ff0ef          	jal	d36 <putc>
        for (; *s; s++)
     fea:	0485                	addi	s1,s1,1
     fec:	0004c583          	lbu	a1,0(s1)
     ff0:	f9f5                	bnez	a1,fe4 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
     ff2:	8bce                	mv	s7,s3
      state = 0;
     ff4:	4981                	li	s3,0
     ff6:	b581                	j	e36 <vprintf+0x44>
          s = "(null)";
     ff8:	00000497          	auipc	s1,0x0
     ffc:	5a048493          	addi	s1,s1,1440 # 1598 <malloc+0x404>
        for (; *s; s++)
    1000:	02800593          	li	a1,40
    1004:	b7c5                	j	fe4 <vprintf+0x1f2>
        putc(fd, '%');
    1006:	85be                	mv	a1,a5
    1008:	855a                	mv	a0,s6
    100a:	d2dff0ef          	jal	d36 <putc>
      state = 0;
    100e:	4981                	li	s3,0
    1010:	b51d                	j	e36 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1012:	8bce                	mv	s7,s3
      state = 0;
    1014:	4981                	li	s3,0
    1016:	b505                	j	e36 <vprintf+0x44>
    1018:	6906                	ld	s2,64(sp)
    101a:	79e2                	ld	s3,56(sp)
    101c:	7a42                	ld	s4,48(sp)
    101e:	7aa2                	ld	s5,40(sp)
    1020:	7b02                	ld	s6,32(sp)
    1022:	6be2                	ld	s7,24(sp)
    1024:	6c42                	ld	s8,16(sp)
    }
  }
}
    1026:	60e6                	ld	ra,88(sp)
    1028:	6446                	ld	s0,80(sp)
    102a:	64a6                	ld	s1,72(sp)
    102c:	6125                	addi	sp,sp,96
    102e:	8082                	ret
      if (c0 == 'd') {
    1030:	06400713          	li	a4,100
    1034:	e4e78fe3          	beq	a5,a4,e92 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    1038:	f9478693          	addi	a3,a5,-108
    103c:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    1040:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1042:	4701                	li	a4,0
      } else if (c0 == 'u') {
    1044:	07500513          	li	a0,117
    1048:	e8a78ce3          	beq	a5,a0,ee0 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    104c:	f8b60513          	addi	a0,a2,-117
    1050:	e119                	bnez	a0,1056 <vprintf+0x264>
    1052:	ea0693e3          	bnez	a3,ef8 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    1056:	f8b58513          	addi	a0,a1,-117
    105a:	e119                	bnez	a0,1060 <vprintf+0x26e>
    105c:	ea071be3          	bnez	a4,f12 <vprintf+0x120>
      } else if (c0 == 'x') {
    1060:	07800513          	li	a0,120
    1064:	eca784e3          	beq	a5,a0,f2c <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    1068:	f8860613          	addi	a2,a2,-120
    106c:	e219                	bnez	a2,1072 <vprintf+0x280>
    106e:	ec069be3          	bnez	a3,f44 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    1072:	f8858593          	addi	a1,a1,-120
    1076:	e199                	bnez	a1,107c <vprintf+0x28a>
    1078:	ee0713e3          	bnez	a4,f5e <vprintf+0x16c>
      } else if (c0 == 'p') {
    107c:	07000713          	li	a4,112
    1080:	eee78ce3          	beq	a5,a4,f78 <vprintf+0x186>
      } else if (c0 == 'c') {
    1084:	06300713          	li	a4,99
    1088:	f2e78ce3          	beq	a5,a4,fc0 <vprintf+0x1ce>
      } else if (c0 == 's') {
    108c:	07300713          	li	a4,115
    1090:	f4e782e3          	beq	a5,a4,fd4 <vprintf+0x1e2>
      } else if (c0 == '%') {
    1094:	02500713          	li	a4,37
    1098:	f6e787e3          	beq	a5,a4,1006 <vprintf+0x214>
        putc(fd, '%');
    109c:	02500593          	li	a1,37
    10a0:	855a                	mv	a0,s6
    10a2:	c95ff0ef          	jal	d36 <putc>
        putc(fd, c0);
    10a6:	85a6                	mv	a1,s1
    10a8:	855a                	mv	a0,s6
    10aa:	c8dff0ef          	jal	d36 <putc>
      state = 0;
    10ae:	4981                	li	s3,0
    10b0:	b359                	j	e36 <vprintf+0x44>

00000000000010b2 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    10b2:	715d                	addi	sp,sp,-80
    10b4:	ec06                	sd	ra,24(sp)
    10b6:	e822                	sd	s0,16(sp)
    10b8:	1000                	addi	s0,sp,32
    10ba:	e010                	sd	a2,0(s0)
    10bc:	e414                	sd	a3,8(s0)
    10be:	e818                	sd	a4,16(s0)
    10c0:	ec1c                	sd	a5,24(s0)
    10c2:	03043023          	sd	a6,32(s0)
    10c6:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    10ca:	8622                	mv	a2,s0
    10cc:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    10d0:	d23ff0ef          	jal	df2 <vprintf>
}
    10d4:	60e2                	ld	ra,24(sp)
    10d6:	6442                	ld	s0,16(sp)
    10d8:	6161                	addi	sp,sp,80
    10da:	8082                	ret

00000000000010dc <printf>:

void
printf(const char *fmt, ...)
{
    10dc:	711d                	addi	sp,sp,-96
    10de:	ec06                	sd	ra,24(sp)
    10e0:	e822                	sd	s0,16(sp)
    10e2:	1000                	addi	s0,sp,32
    10e4:	e40c                	sd	a1,8(s0)
    10e6:	e810                	sd	a2,16(s0)
    10e8:	ec14                	sd	a3,24(s0)
    10ea:	f018                	sd	a4,32(s0)
    10ec:	f41c                	sd	a5,40(s0)
    10ee:	03043823          	sd	a6,48(s0)
    10f2:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    10f6:	00840613          	addi	a2,s0,8
    10fa:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    10fe:	85aa                	mv	a1,a0
    1100:	4505                	li	a0,1
    1102:	cf1ff0ef          	jal	df2 <vprintf>
}
    1106:	60e2                	ld	ra,24(sp)
    1108:	6442                	ld	s0,16(sp)
    110a:	6125                	addi	sp,sp,96
    110c:	8082                	ret

000000000000110e <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    110e:	1141                	addi	sp,sp,-16
    1110:	e406                	sd	ra,8(sp)
    1112:	e022                	sd	s0,0(sp)
    1114:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    1116:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    111a:	00001797          	auipc	a5,0x1
    111e:	ef67b783          	ld	a5,-266(a5) # 2010 <freep>
    1122:	a039                	j	1130 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1124:	6398                	ld	a4,0(a5)
    1126:	00e7e463          	bltu	a5,a4,112e <free+0x20>
    112a:	00e6ea63          	bltu	a3,a4,113e <free+0x30>
{
    112e:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1130:	fed7fae3          	bgeu	a5,a3,1124 <free+0x16>
    1134:	6398                	ld	a4,0(a5)
    1136:	00e6e463          	bltu	a3,a4,113e <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    113a:	fee7eae3          	bltu	a5,a4,112e <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    113e:	ff852583          	lw	a1,-8(a0)
    1142:	6390                	ld	a2,0(a5)
    1144:	02059813          	slli	a6,a1,0x20
    1148:	01c85713          	srli	a4,a6,0x1c
    114c:	9736                	add	a4,a4,a3
    114e:	02e60563          	beq	a2,a4,1178 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1152:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    1156:	4790                	lw	a2,8(a5)
    1158:	02061593          	slli	a1,a2,0x20
    115c:	01c5d713          	srli	a4,a1,0x1c
    1160:	973e                	add	a4,a4,a5
    1162:	02e68263          	beq	a3,a4,1186 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    1166:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    1168:	00001717          	auipc	a4,0x1
    116c:	eaf73423          	sd	a5,-344(a4) # 2010 <freep>
}
    1170:	60a2                	ld	ra,8(sp)
    1172:	6402                	ld	s0,0(sp)
    1174:	0141                	addi	sp,sp,16
    1176:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    1178:	4618                	lw	a4,8(a2)
    117a:	9f2d                	addw	a4,a4,a1
    117c:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1180:	6398                	ld	a4,0(a5)
    1182:	6310                	ld	a2,0(a4)
    1184:	b7f9                	j	1152 <free+0x44>
    p->s.size += bp->s.size;
    1186:	ff852703          	lw	a4,-8(a0)
    118a:	9f31                	addw	a4,a4,a2
    118c:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    118e:	ff053683          	ld	a3,-16(a0)
    1192:	bfd1                	j	1166 <free+0x58>

0000000000001194 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    1194:	7139                	addi	sp,sp,-64
    1196:	fc06                	sd	ra,56(sp)
    1198:	f822                	sd	s0,48(sp)
    119a:	f04a                	sd	s2,32(sp)
    119c:	ec4e                	sd	s3,24(sp)
    119e:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    11a0:	02051993          	slli	s3,a0,0x20
    11a4:	0209d993          	srli	s3,s3,0x20
    11a8:	09bd                	addi	s3,s3,15
    11aa:	0049d993          	srli	s3,s3,0x4
    11ae:	2985                	addiw	s3,s3,1
    11b0:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    11b2:	00001517          	auipc	a0,0x1
    11b6:	e5e53503          	ld	a0,-418(a0) # 2010 <freep>
    11ba:	c905                	beqz	a0,11ea <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    11bc:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    11be:	4798                	lw	a4,8(a5)
    11c0:	09377663          	bgeu	a4,s3,124c <malloc+0xb8>
    11c4:	f426                	sd	s1,40(sp)
    11c6:	e852                	sd	s4,16(sp)
    11c8:	e456                	sd	s5,8(sp)
    11ca:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    11cc:	8a4e                	mv	s4,s3
    11ce:	6705                	lui	a4,0x1
    11d0:	00e9f363          	bgeu	s3,a4,11d6 <malloc+0x42>
    11d4:	6a05                	lui	s4,0x1
    11d6:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    11da:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    11de:	00001497          	auipc	s1,0x1
    11e2:	e3248493          	addi	s1,s1,-462 # 2010 <freep>
  if (p == SBRK_ERROR)
    11e6:	5afd                	li	s5,-1
    11e8:	a83d                	j	1226 <malloc+0x92>
    11ea:	f426                	sd	s1,40(sp)
    11ec:	e852                	sd	s4,16(sp)
    11ee:	e456                	sd	s5,8(sp)
    11f0:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    11f2:	00001797          	auipc	a5,0x1
    11f6:	21678793          	addi	a5,a5,534 # 2408 <base>
    11fa:	00001717          	auipc	a4,0x1
    11fe:	e0f73b23          	sd	a5,-490(a4) # 2010 <freep>
    1202:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1204:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    1208:	b7d1                	j	11cc <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    120a:	6398                	ld	a4,0(a5)
    120c:	e118                	sd	a4,0(a0)
    120e:	a899                	j	1264 <malloc+0xd0>
  hp->s.size = nu;
    1210:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    1214:	0541                	addi	a0,a0,16
    1216:	ef9ff0ef          	jal	110e <free>
  return freep;
    121a:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    121c:	c125                	beqz	a0,127c <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    121e:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1220:	4798                	lw	a4,8(a5)
    1222:	03277163          	bgeu	a4,s2,1244 <malloc+0xb0>
    if (p == freep)
    1226:	6098                	ld	a4,0(s1)
    1228:	853e                	mv	a0,a5
    122a:	fef71ae3          	bne	a4,a5,121e <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    122e:	8552                	mv	a0,s4
    1230:	9cfff0ef          	jal	bfe <sbrk>
  if (p == SBRK_ERROR)
    1234:	fd551ee3          	bne	a0,s5,1210 <malloc+0x7c>
        return 0;
    1238:	4501                	li	a0,0
    123a:	74a2                	ld	s1,40(sp)
    123c:	6a42                	ld	s4,16(sp)
    123e:	6aa2                	ld	s5,8(sp)
    1240:	6b02                	ld	s6,0(sp)
    1242:	a03d                	j	1270 <malloc+0xdc>
    1244:	74a2                	ld	s1,40(sp)
    1246:	6a42                	ld	s4,16(sp)
    1248:	6aa2                	ld	s5,8(sp)
    124a:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    124c:	fae90fe3          	beq	s2,a4,120a <malloc+0x76>
        p->s.size -= nunits;
    1250:	4137073b          	subw	a4,a4,s3
    1254:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1256:	02071693          	slli	a3,a4,0x20
    125a:	01c6d713          	srli	a4,a3,0x1c
    125e:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1260:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1264:	00001717          	auipc	a4,0x1
    1268:	daa73623          	sd	a0,-596(a4) # 2010 <freep>
      return (void *)(p + 1);
    126c:	01078513          	addi	a0,a5,16
  }
}
    1270:	70e2                	ld	ra,56(sp)
    1272:	7442                	ld	s0,48(sp)
    1274:	7902                	ld	s2,32(sp)
    1276:	69e2                	ld	s3,24(sp)
    1278:	6121                	addi	sp,sp,64
    127a:	8082                	ret
    127c:	74a2                	ld	s1,40(sp)
    127e:	6a42                	ld	s4,16(sp)
    1280:	6aa2                	ld	s5,8(sp)
    1282:	6b02                	ld	s6,0(sp)
    1284:	b7f5                	j	1270 <malloc+0xdc>
