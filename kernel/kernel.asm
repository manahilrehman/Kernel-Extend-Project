
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000d117          	auipc	sp,0xd
    80000004:	ea813103          	ld	sp,-344(sp) # 8000cea8 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	042000ef          	jal	80000058 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e406                	sd	ra,8(sp)
    80000020:	e022                	sd	s0,0(sp)
    80000022:	0800                	addi	s0,sp,16
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    80000024:	30a027f3          	csrr	a5,0x30a
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | MENVCFG_STCE);
    80000028:	577d                	li	a4,-1
    8000002a:	177e                	slli	a4,a4,0x3f
    8000002c:	8fd9                	or	a5,a5,a4

static inline void
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    8000002e:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r"(x));
    80000032:	306027f3          	csrr	a5,mcounteren

  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000036:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r"(x));
    8000003a:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r"(x));
    8000003e:	c01027f3          	rdtime	a5

  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    80000042:	000f4737          	lui	a4,0xf4
    80000046:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    8000004a:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    8000004c:	14d79073          	csrw	stimecmp,a5
}
    80000050:	60a2                	ld	ra,8(sp)
    80000052:	6402                	ld	s0,0(sp)
    80000054:	0141                	addi	sp,sp,16
    80000056:	8082                	ret

0000000080000058 <start>:
{
    80000058:	1141                	addi	sp,sp,-16
    8000005a:	e406                	sd	ra,8(sp)
    8000005c:	e022                	sd	s0,0(sp)
    8000005e:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r"(x));
    80000060:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000064:	7779                	lui	a4,0xffffe
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffc92e7>
    8000006a:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    8000006c:	6705                	lui	a4,0x1
    8000006e:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80000072:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    80000074:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    80000078:	00001797          	auipc	a5,0x1
    8000007c:	eda78793          	addi	a5,a5,-294 # 80000f52 <main>
    80000080:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r"(x));
    80000084:	4781                	li	a5,0
    80000086:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r"(x));
    8000008a:	67c1                	lui	a5,0x10
    8000008c:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    8000008e:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r"(x));
    80000092:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r"(x));
    80000096:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    8000009a:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r"(x));
    8000009e:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r"(x));
    800000a2:	57fd                	li	a5,-1
    800000a4:	83a9                	srli	a5,a5,0xa
    800000a6:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r"(x));
    800000aa:	47bd                	li	a5,15
    800000ac:	3a079073          	csrw	pmpcfg0,a5
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    800000b0:	30a027f3          	csrr	a5,0x30a
  w_menvcfg(r_menvcfg() | MENVCFG_ADUE);
    800000b4:	4705                	li	a4,1
    800000b6:	1776                	slli	a4,a4,0x3d
    800000b8:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    800000ba:	30a79073          	csrw	0x30a,a5
  timerinit();
    800000be:	f5fff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r"(x));
    800000c2:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c6:	2781                	sext.w	a5,a5
}

static inline void
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r"(x));
    800000c8:	823e                	mv	tp,a5
  asm volatile("mret");
    800000ca:	30200073          	mret
}
    800000ce:	60a2                	ld	ra,8(sp)
    800000d0:	6402                	ld	s0,0(sp)
    800000d2:	0141                	addi	sp,sp,16
    800000d4:	8082                	ret

00000000800000d6 <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d6:	7119                	addi	sp,sp,-128
    800000d8:	fc86                	sd	ra,120(sp)
    800000da:	f8a2                	sd	s0,112(sp)
    800000dc:	f4a6                	sd	s1,104(sp)
    800000de:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while (i < n) {
    800000e0:	06c05b63          	blez	a2,80000156 <consolewrite+0x80>
    800000e4:	f0ca                	sd	s2,96(sp)
    800000e6:	ecce                	sd	s3,88(sp)
    800000e8:	e8d2                	sd	s4,80(sp)
    800000ea:	e4d6                	sd	s5,72(sp)
    800000ec:	e0da                	sd	s6,64(sp)
    800000ee:	fc5e                	sd	s7,56(sp)
    800000f0:	f862                	sd	s8,48(sp)
    800000f2:	f466                	sd	s9,40(sp)
    800000f4:	f06a                	sd	s10,32(sp)
    800000f6:	8b2a                	mv	s6,a0
    800000f8:	8bae                	mv	s7,a1
    800000fa:	8a32                	mv	s4,a2
  int i = 0;
    800000fc:	4481                	li	s1,0
    int nn = sizeof(buf);
    if (nn > n - i)
    800000fe:	02000c93          	li	s9,32
    80000102:	02000d13          	li	s10,32
      nn = n - i;
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000106:	f8040a93          	addi	s5,s0,-128
    8000010a:	5c7d                	li	s8,-1
    8000010c:	a025                	j	80000134 <consolewrite+0x5e>
    if (nn > n - i)
    8000010e:	0009099b          	sext.w	s3,s2
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000112:	86ce                	mv	a3,s3
    80000114:	01748633          	add	a2,s1,s7
    80000118:	85da                	mv	a1,s6
    8000011a:	8556                	mv	a0,s5
    8000011c:	3a8020ef          	jal	800024c4 <either_copyin>
    80000120:	03850d63          	beq	a0,s8,8000015a <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80000124:	85ce                	mv	a1,s3
    80000126:	8556                	mv	a0,s5
    80000128:	7e4000ef          	jal	8000090c <uartwrite>
    i += nn;
    8000012c:	009904bb          	addw	s1,s2,s1
  while (i < n) {
    80000130:	0144d963          	bge	s1,s4,80000142 <consolewrite+0x6c>
    if (nn > n - i)
    80000134:	409a07bb          	subw	a5,s4,s1
    80000138:	893e                	mv	s2,a5
    8000013a:	fcfcdae3          	bge	s9,a5,8000010e <consolewrite+0x38>
    8000013e:	896a                	mv	s2,s10
    80000140:	b7f9                	j	8000010e <consolewrite+0x38>
    80000142:	7906                	ld	s2,96(sp)
    80000144:	69e6                	ld	s3,88(sp)
    80000146:	6a46                	ld	s4,80(sp)
    80000148:	6aa6                	ld	s5,72(sp)
    8000014a:	6b06                	ld	s6,64(sp)
    8000014c:	7be2                	ld	s7,56(sp)
    8000014e:	7c42                	ld	s8,48(sp)
    80000150:	7ca2                	ld	s9,40(sp)
    80000152:	7d02                	ld	s10,32(sp)
    80000154:	a821                	j	8000016c <consolewrite+0x96>
  int i = 0;
    80000156:	4481                	li	s1,0
    80000158:	a811                	j	8000016c <consolewrite+0x96>
    8000015a:	7906                	ld	s2,96(sp)
    8000015c:	69e6                	ld	s3,88(sp)
    8000015e:	6a46                	ld	s4,80(sp)
    80000160:	6aa6                	ld	s5,72(sp)
    80000162:	6b06                	ld	s6,64(sp)
    80000164:	7be2                	ld	s7,56(sp)
    80000166:	7c42                	ld	s8,48(sp)
    80000168:	7ca2                	ld	s9,40(sp)
    8000016a:	7d02                	ld	s10,32(sp)
  }

  return i;
}
    8000016c:	8526                	mv	a0,s1
    8000016e:	70e6                	ld	ra,120(sp)
    80000170:	7446                	ld	s0,112(sp)
    80000172:	74a6                	ld	s1,104(sp)
    80000174:	6109                	addi	sp,sp,128
    80000176:	8082                	ret

0000000080000178 <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000178:	711d                	addi	sp,sp,-96
    8000017a:	ec86                	sd	ra,88(sp)
    8000017c:	e8a2                	sd	s0,80(sp)
    8000017e:	e4a6                	sd	s1,72(sp)
    80000180:	e0ca                	sd	s2,64(sp)
    80000182:	fc4e                	sd	s3,56(sp)
    80000184:	f852                	sd	s4,48(sp)
    80000186:	f05a                	sd	s6,32(sp)
    80000188:	ec5e                	sd	s7,24(sp)
    8000018a:	1080                	addi	s0,sp,96
    8000018c:	8b2a                	mv	s6,a0
    8000018e:	8a2e                	mv	s4,a1
    80000190:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000192:	8bb2                	mv	s7,a2
  acquire(&cons.lock);
    80000194:	00015517          	auipc	a0,0x15
    80000198:	d6c50513          	addi	a0,a0,-660 # 80014f00 <cons>
    8000019c:	2ed000ef          	jal	80000c88 <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00015497          	auipc	s1,0x15
    800001a4:	d6048493          	addi	s1,s1,-672 # 80014f00 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00015917          	auipc	s2,0x15
    800001ac:	e2090913          	addi	s2,s2,-480 # 80014fc8 <cons+0xc8>
  while (n > 0) {
    800001b0:	0d305263          	blez	s3,80000274 <consoleread+0xfc>
    while (cons.r == cons.w) {
    800001b4:	0c84a783          	lw	a5,200(s1)
    800001b8:	0cc4a703          	lw	a4,204(s1)
    800001bc:	0af71763          	bne	a4,a5,8000026a <consoleread+0xf2>
      if (killed(myproc())) {
    800001c0:	095010ef          	jal	80001a54 <myproc>
    800001c4:	180020ef          	jal	80002344 <killed>
    800001c8:	e925                	bnez	a0,80000238 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    800001ca:	854a                	mv	a0,s2
    800001cc:	6ff010ef          	jal	800020ca <sleep_prepare>
      release(&cons.lock);
    800001d0:	8526                	mv	a0,s1
    800001d2:	383000ef          	jal	80000d54 <release>
      sleep();
    800001d6:	731010ef          	jal	80002106 <sleep>
      acquire(&cons.lock);
    800001da:	8526                	mv	a0,s1
    800001dc:	2ad000ef          	jal	80000c88 <acquire>
    while (cons.r == cons.w) {
    800001e0:	0c84a783          	lw	a5,200(s1)
    800001e4:	0cc4a703          	lw	a4,204(s1)
    800001e8:	fcf70ce3          	beq	a4,a5,800001c0 <consoleread+0x48>
    800001ec:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001ee:	00015717          	auipc	a4,0x15
    800001f2:	d1270713          	addi	a4,a4,-750 # 80014f00 <cons>
    800001f6:	0017869b          	addiw	a3,a5,1
    800001fa:	0cd72423          	sw	a3,200(a4)
    800001fe:	07f7f693          	andi	a3,a5,127
    80000202:	9736                	add	a4,a4,a3
    80000204:	04874703          	lbu	a4,72(a4)
    80000208:	00070a9b          	sext.w	s5,a4

    if (c == C('D')) { // end-of-file
    8000020c:	4691                	li	a3,4
    8000020e:	04da8663          	beq	s5,a3,8000025a <consoleread+0xe2>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80000212:	fae407a3          	sb	a4,-81(s0)
    if (either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000216:	4685                	li	a3,1
    80000218:	faf40613          	addi	a2,s0,-81
    8000021c:	85d2                	mv	a1,s4
    8000021e:	855a                	mv	a0,s6
    80000220:	258020ef          	jal	80002478 <either_copyout>
    80000224:	57fd                	li	a5,-1
    80000226:	04f50663          	beq	a0,a5,80000272 <consoleread+0xfa>
      break;

    dst++;
    8000022a:	0a05                	addi	s4,s4,1
    --n;
    8000022c:	39fd                	addiw	s3,s3,-1

    if (c == '\n') {
    8000022e:	47a9                	li	a5,10
    80000230:	04fa8b63          	beq	s5,a5,80000286 <consoleread+0x10e>
    80000234:	7aa2                	ld	s5,40(sp)
    80000236:	bfad                	j	800001b0 <consoleread+0x38>
        release(&cons.lock);
    80000238:	00015517          	auipc	a0,0x15
    8000023c:	cc850513          	addi	a0,a0,-824 # 80014f00 <cons>
    80000240:	315000ef          	jal	80000d54 <release>
        return -1;
    80000244:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000246:	60e6                	ld	ra,88(sp)
    80000248:	6446                	ld	s0,80(sp)
    8000024a:	64a6                	ld	s1,72(sp)
    8000024c:	6906                	ld	s2,64(sp)
    8000024e:	79e2                	ld	s3,56(sp)
    80000250:	7a42                	ld	s4,48(sp)
    80000252:	7b02                	ld	s6,32(sp)
    80000254:	6be2                	ld	s7,24(sp)
    80000256:	6125                	addi	sp,sp,96
    80000258:	8082                	ret
      if (n < target) {
    8000025a:	0179fa63          	bgeu	s3,s7,8000026e <consoleread+0xf6>
        cons.r--;
    8000025e:	00015717          	auipc	a4,0x15
    80000262:	d6f72523          	sw	a5,-662(a4) # 80014fc8 <cons+0xc8>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00015517          	auipc	a0,0x15
    80000278:	c8c50513          	addi	a0,a0,-884 # 80014f00 <cons>
    8000027c:	2d9000ef          	jal	80000d54 <release>
  return target - n;
    80000280:	413b853b          	subw	a0,s7,s3
    80000284:	b7c9                	j	80000246 <consoleread+0xce>
    80000286:	7aa2                	ld	s5,40(sp)
    80000288:	b7f5                	j	80000274 <consoleread+0xfc>

000000008000028a <consputc>:
{
    8000028a:	1141                	addi	sp,sp,-16
    8000028c:	e406                	sd	ra,8(sp)
    8000028e:	e022                	sd	s0,0(sp)
    80000290:	0800                	addi	s0,sp,16
  if (c == BACKSPACE) {
    80000292:	10000793          	li	a5,256
    80000296:	00f50863          	beq	a0,a5,800002a6 <consputc+0x1c>
    uartputc_sync(c);
    8000029a:	718000ef          	jal	800009b2 <uartputc_sync>
}
    8000029e:	60a2                	ld	ra,8(sp)
    800002a0:	6402                	ld	s0,0(sp)
    800002a2:	0141                	addi	sp,sp,16
    800002a4:	8082                	ret
    uartputc_sync('\b');
    800002a6:	4521                	li	a0,8
    800002a8:	70a000ef          	jal	800009b2 <uartputc_sync>
    uartputc_sync(' ');
    800002ac:	02000513          	li	a0,32
    800002b0:	702000ef          	jal	800009b2 <uartputc_sync>
    uartputc_sync('\b');
    800002b4:	4521                	li	a0,8
    800002b6:	6fc000ef          	jal	800009b2 <uartputc_sync>
    800002ba:	b7d5                	j	8000029e <consputc+0x14>

00000000800002bc <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002bc:	1101                	addi	sp,sp,-32
    800002be:	ec06                	sd	ra,24(sp)
    800002c0:	e822                	sd	s0,16(sp)
    800002c2:	e426                	sd	s1,8(sp)
    800002c4:	1000                	addi	s0,sp,32
    800002c6:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002c8:	00015517          	auipc	a0,0x15
    800002cc:	c3850513          	addi	a0,a0,-968 # 80014f00 <cons>
    800002d0:	1b9000ef          	jal	80000c88 <acquire>

  switch (c) {
    800002d4:	47d5                	li	a5,21
    800002d6:	08f48d63          	beq	s1,a5,80000370 <consoleintr+0xb4>
    800002da:	0297c563          	blt	a5,s1,80000304 <consoleintr+0x48>
    800002de:	47a1                	li	a5,8
    800002e0:	0ef48263          	beq	s1,a5,800003c4 <consoleintr+0x108>
    800002e4:	47c1                	li	a5,16
    800002e6:	10f49363          	bne	s1,a5,800003ec <consoleintr+0x130>
  case C('P'): // Print process list.
    procdump();
    800002ea:	226020ef          	jal	80002510 <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ee:	00015517          	auipc	a0,0x15
    800002f2:	c1250513          	addi	a0,a0,-1006 # 80014f00 <cons>
    800002f6:	25f000ef          	jal	80000d54 <release>
}
    800002fa:	60e2                	ld	ra,24(sp)
    800002fc:	6442                	ld	s0,16(sp)
    800002fe:	64a2                	ld	s1,8(sp)
    80000300:	6105                	addi	sp,sp,32
    80000302:	8082                	ret
  switch (c) {
    80000304:	07f00793          	li	a5,127
    80000308:	0af48e63          	beq	s1,a5,800003c4 <consoleintr+0x108>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    8000030c:	00015717          	auipc	a4,0x15
    80000310:	bf470713          	addi	a4,a4,-1036 # 80014f00 <cons>
    80000314:	0d072783          	lw	a5,208(a4)
    80000318:	0c872703          	lw	a4,200(a4)
    8000031c:	9f99                	subw	a5,a5,a4
    8000031e:	07f00713          	li	a4,127
    80000322:	fcf766e3          	bltu	a4,a5,800002ee <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000326:	47b5                	li	a5,13
    80000328:	0cf48563          	beq	s1,a5,800003f2 <consoleintr+0x136>
      consputc(c);
    8000032c:	8526                	mv	a0,s1
    8000032e:	f5dff0ef          	jal	8000028a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000332:	00015717          	auipc	a4,0x15
    80000336:	bce70713          	addi	a4,a4,-1074 # 80014f00 <cons>
    8000033a:	0d072683          	lw	a3,208(a4)
    8000033e:	0016879b          	addiw	a5,a3,1
    80000342:	863e                	mv	a2,a5
    80000344:	0cf72823          	sw	a5,208(a4)
    80000348:	07f6f693          	andi	a3,a3,127
    8000034c:	9736                	add	a4,a4,a3
    8000034e:	04970423          	sb	s1,72(a4)
      if (c == '\n' || c == C('D') || cons.e - cons.r == INPUT_BUF_SIZE) {
    80000352:	ff648713          	addi	a4,s1,-10
    80000356:	c371                	beqz	a4,8000041a <consoleintr+0x15e>
    80000358:	14f1                	addi	s1,s1,-4
    8000035a:	c0e1                	beqz	s1,8000041a <consoleintr+0x15e>
    8000035c:	00015717          	auipc	a4,0x15
    80000360:	c6c72703          	lw	a4,-916(a4) # 80014fc8 <cons+0xc8>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00015717          	auipc	a4,0x15
    80000376:	b8e70713          	addi	a4,a4,-1138 # 80014f00 <cons>
    8000037a:	0d072783          	lw	a5,208(a4)
    8000037e:	0cc72703          	lw	a4,204(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00015497          	auipc	s1,0x15
    80000386:	b7e48493          	addi	s1,s1,-1154 # 80014f00 <cons>
    while (cons.e != cons.w &&
    8000038a:	4929                	li	s2,10
    8000038c:	02f70863          	beq	a4,a5,800003bc <consoleintr+0x100>
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000390:	37fd                	addiw	a5,a5,-1
    80000392:	07f7f713          	andi	a4,a5,127
    80000396:	9726                	add	a4,a4,s1
    while (cons.e != cons.w &&
    80000398:	04874703          	lbu	a4,72(a4)
    8000039c:	03270263          	beq	a4,s2,800003c0 <consoleintr+0x104>
      cons.e--;
    800003a0:	0cf4a823          	sw	a5,208(s1)
      consputc(BACKSPACE);
    800003a4:	10000513          	li	a0,256
    800003a8:	ee3ff0ef          	jal	8000028a <consputc>
    while (cons.e != cons.w &&
    800003ac:	0d04a783          	lw	a5,208(s1)
    800003b0:	0cc4a703          	lw	a4,204(s1)
    800003b4:	fcf71ee3          	bne	a4,a5,80000390 <consoleintr+0xd4>
    800003b8:	6902                	ld	s2,0(sp)
    800003ba:	bf15                	j	800002ee <consoleintr+0x32>
    800003bc:	6902                	ld	s2,0(sp)
    800003be:	bf05                	j	800002ee <consoleintr+0x32>
    800003c0:	6902                	ld	s2,0(sp)
    800003c2:	b735                	j	800002ee <consoleintr+0x32>
    if (cons.e != cons.w) {
    800003c4:	00015717          	auipc	a4,0x15
    800003c8:	b3c70713          	addi	a4,a4,-1220 # 80014f00 <cons>
    800003cc:	0d072783          	lw	a5,208(a4)
    800003d0:	0cc72703          	lw	a4,204(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00015717          	auipc	a4,0x15
    800003de:	bef72b23          	sw	a5,-1034(a4) # 80014fd0 <cons+0xd0>
      consputc(BACKSPACE);
    800003e2:	10000513          	li	a0,256
    800003e6:	ea5ff0ef          	jal	8000028a <consputc>
    800003ea:	b711                	j	800002ee <consoleintr+0x32>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    800003ec:	f00481e3          	beqz	s1,800002ee <consoleintr+0x32>
    800003f0:	bf31                	j	8000030c <consoleintr+0x50>
      consputc(c);
    800003f2:	4529                	li	a0,10
    800003f4:	e97ff0ef          	jal	8000028a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003f8:	00015797          	auipc	a5,0x15
    800003fc:	b0878793          	addi	a5,a5,-1272 # 80014f00 <cons>
    80000400:	0d07a703          	lw	a4,208(a5)
    80000404:	0017069b          	addiw	a3,a4,1
    80000408:	8636                	mv	a2,a3
    8000040a:	0cd7a823          	sw	a3,208(a5)
    8000040e:	07f77713          	andi	a4,a4,127
    80000412:	97ba                	add	a5,a5,a4
    80000414:	4729                	li	a4,10
    80000416:	04e78423          	sb	a4,72(a5)
        cons.w = cons.e;
    8000041a:	00015797          	auipc	a5,0x15
    8000041e:	bac7a923          	sw	a2,-1102(a5) # 80014fcc <cons+0xcc>
        wakeup(&cons.r);
    80000422:	00015517          	auipc	a0,0x15
    80000426:	ba650513          	addi	a0,a0,-1114 # 80014fc8 <cons+0xc8>
    8000042a:	50d010ef          	jal	80002136 <wakeup>
    8000042e:	b5c1                	j	800002ee <consoleintr+0x32>

0000000080000430 <consoleinit>:

void
consoleinit(void)
{
    80000430:	1141                	addi	sp,sp,-16
    80000432:	e406                	sd	ra,8(sp)
    80000434:	e022                	sd	s0,0(sp)
    80000436:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    80000438:	00009597          	auipc	a1,0x9
    8000043c:	bc858593          	addi	a1,a1,-1080 # 80009000 <etext>
    80000440:	00015517          	auipc	a0,0x15
    80000444:	ac050513          	addi	a0,a0,-1344 # 80014f00 <cons>
    80000448:	782000ef          	jal	80000bca <initlock>

  uartinit();
    8000044c:	46a000ef          	jal	800008b6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00029797          	auipc	a5,0x29
    80000454:	a6078793          	addi	a5,a5,-1440 # 80028eb0 <devsw>
    80000458:	00000717          	auipc	a4,0x0
    8000045c:	d2070713          	addi	a4,a4,-736 # 80000178 <consoleread>
    80000460:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000462:	00000717          	auipc	a4,0x0
    80000466:	c7470713          	addi	a4,a4,-908 # 800000d6 <consolewrite>
    8000046a:	ef98                	sd	a4,24(a5)
}
    8000046c:	60a2                	ld	ra,8(sp)
    8000046e:	6402                	ld	s0,0(sp)
    80000470:	0141                	addi	sp,sp,16
    80000472:	8082                	ret

0000000080000474 <printc>:
  struct spinlock lock;
} pr;

static void
printc(int c)
{
    80000474:	1101                	addi	sp,sp,-32
    80000476:	ec06                	sd	ra,24(sp)
    80000478:	e822                	sd	s0,16(sp)
    8000047a:	e426                	sd	s1,8(sp)
    8000047c:	1000                	addi	s0,sp,32
    8000047e:	84aa                	mv	s1,a0
  consputc(c);
    80000480:	e0bff0ef          	jal	8000028a <consputc>
  klog_putc((char)c);
    80000484:	0ff4f513          	zext.b	a0,s1
    80000488:	033060ef          	jal	80006cba <klog_putc>
}
    8000048c:	60e2                	ld	ra,24(sp)
    8000048e:	6442                	ld	s0,16(sp)
    80000490:	64a2                	ld	s1,8(sp)
    80000492:	6105                	addi	sp,sp,32
    80000494:	8082                	ret

0000000080000496 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000496:	7139                	addi	sp,sp,-64
    80000498:	fc06                	sd	ra,56(sp)
    8000049a:	f822                	sd	s0,48(sp)
    8000049c:	f04a                	sd	s2,32(sp)
    8000049e:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if (sign && (sign = (xx < 0)))
    800004a0:	c219                	beqz	a2,800004a6 <printint+0x10>
    800004a2:	08054163          	bltz	a0,80000524 <printint+0x8e>
    x = -xx;
  else
    x = xx;
    800004a6:	4301                	li	t1,0

  i = 0;
    800004a8:	fc840913          	addi	s2,s0,-56
    x = xx;
    800004ac:	86ca                	mv	a3,s2
  i = 0;
    800004ae:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    800004b0:	00009817          	auipc	a6,0x9
    800004b4:	2e880813          	addi	a6,a6,744 # 80009798 <digits>
    800004b8:	88ba                	mv	a7,a4
    800004ba:	0017061b          	addiw	a2,a4,1
    800004be:	8732                	mv	a4,a2
    800004c0:	02b577b3          	remu	a5,a0,a1
    800004c4:	97c2                	add	a5,a5,a6
    800004c6:	0007c783          	lbu	a5,0(a5)
    800004ca:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    800004ce:	87aa                	mv	a5,a0
    800004d0:	02b55533          	divu	a0,a0,a1
    800004d4:	0685                	addi	a3,a3,1
    800004d6:	feb7f1e3          	bgeu	a5,a1,800004b8 <printint+0x22>

  if (sign)
    800004da:	00030c63          	beqz	t1,800004f2 <printint+0x5c>
    buf[i++] = '-';
    800004de:	fe060793          	addi	a5,a2,-32
    800004e2:	00878633          	add	a2,a5,s0
    800004e6:	02d00793          	li	a5,45
    800004ea:	fef60423          	sb	a5,-24(a2)
    800004ee:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    800004f2:	02e05463          	blez	a4,8000051a <printint+0x84>
    800004f6:	f426                	sd	s1,40(sp)
    800004f8:	377d                	addiw	a4,a4,-1
    800004fa:	00e904b3          	add	s1,s2,a4
    800004fe:	197d                	addi	s2,s2,-1
    80000500:	993a                	add	s2,s2,a4
    80000502:	1702                	slli	a4,a4,0x20
    80000504:	9301                	srli	a4,a4,0x20
    80000506:	40e90933          	sub	s2,s2,a4
    printc(buf[i]);
    8000050a:	0004c503          	lbu	a0,0(s1)
    8000050e:	f67ff0ef          	jal	80000474 <printc>
  while (--i >= 0)
    80000512:	14fd                	addi	s1,s1,-1
    80000514:	ff249be3          	bne	s1,s2,8000050a <printint+0x74>
    80000518:	74a2                	ld	s1,40(sp)
}
    8000051a:	70e2                	ld	ra,56(sp)
    8000051c:	7442                	ld	s0,48(sp)
    8000051e:	7902                	ld	s2,32(sp)
    80000520:	6121                	addi	sp,sp,64
    80000522:	8082                	ret
    x = -xx;
    80000524:	40a00533          	neg	a0,a0
  if (sign && (sign = (xx < 0)))
    80000528:	4305                	li	t1,1
    x = -xx;
    8000052a:	bfbd                	j	800004a8 <printint+0x12>

000000008000052c <printk>:
}

// Print to the console.
int
printk(char *fmt, ...)
{
    8000052c:	7131                	addi	sp,sp,-192
    8000052e:	fc86                	sd	ra,120(sp)
    80000530:	f8a2                	sd	s0,112(sp)
    80000532:	f0ca                	sd	s2,96(sp)
    80000534:	0100                	addi	s0,sp,128
    80000536:	892a                	mv	s2,a0
    80000538:	e40c                	sd	a1,8(s0)
    8000053a:	e810                	sd	a2,16(s0)
    8000053c:	ec14                	sd	a3,24(s0)
    8000053e:	f018                	sd	a4,32(s0)
    80000540:	f41c                	sd	a5,40(s0)
    80000542:	03043823          	sd	a6,48(s0)
    80000546:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if (panicking == 0)
    8000054a:	0000d797          	auipc	a5,0xd
    8000054e:	97a7a783          	lw	a5,-1670(a5) # 8000cec4 <panicking>
    80000552:	cf9d                	beqz	a5,80000590 <printk+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000554:	00840793          	addi	a5,s0,8
    80000558:	f8f43423          	sd	a5,-120(s0)
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    8000055c:	00094503          	lbu	a0,0(s2)
    80000560:	22050663          	beqz	a0,8000078c <printk+0x260>
    80000564:	f4a6                	sd	s1,104(sp)
    80000566:	ecce                	sd	s3,88(sp)
    80000568:	e8d2                	sd	s4,80(sp)
    8000056a:	e4d6                	sd	s5,72(sp)
    8000056c:	e0da                	sd	s6,64(sp)
    8000056e:	fc5e                	sd	s7,56(sp)
    80000570:	f862                	sd	s8,48(sp)
    80000572:	f06a                	sd	s10,32(sp)
    80000574:	ec6e                	sd	s11,24(sp)
    80000576:	4a01                	li	s4,0
    if (cx != '%') {
    80000578:	02500993          	li	s3,37
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if (c0 == 'u') {
    8000057c:	07500c13          	li	s8,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if (c0 == 'x') {
    80000580:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if (c0 == 'p') {
    80000584:	07000d93          	li	s11,112
      printint(va_arg(ap, uint64), 10, 0);
    80000588:	4b29                	li	s6,10
    if (c0 == 'd') {
    8000058a:	06400b93          	li	s7,100
    8000058e:	a015                	j	800005b2 <printk+0x86>
    acquire(&pr.lock);
    80000590:	00015517          	auipc	a0,0x15
    80000594:	a4850513          	addi	a0,a0,-1464 # 80014fd8 <pr>
    80000598:	6f0000ef          	jal	80000c88 <acquire>
    8000059c:	bf65                	j	80000554 <printk+0x28>
      printc(cx);
    8000059e:	ed7ff0ef          	jal	80000474 <printc>
      continue;
    800005a2:	84d2                	mv	s1,s4
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    800005a4:	2485                	addiw	s1,s1,1
    800005a6:	8a26                	mv	s4,s1
    800005a8:	94ca                	add	s1,s1,s2
    800005aa:	0004c503          	lbu	a0,0(s1)
    800005ae:	1c050663          	beqz	a0,8000077a <printk+0x24e>
    if (cx != '%') {
    800005b2:	ff3516e3          	bne	a0,s3,8000059e <printk+0x72>
    i++;
    800005b6:	001a079b          	addiw	a5,s4,1
    800005ba:	84be                	mv	s1,a5
    c0 = fmt[i + 0] & 0xff;
    800005bc:	00f90733          	add	a4,s2,a5
    800005c0:	00074a83          	lbu	s5,0(a4)
    if (c0)
    800005c4:	200a8963          	beqz	s5,800007d6 <printk+0x2aa>
      c1 = fmt[i + 1] & 0xff;
    800005c8:	00174683          	lbu	a3,1(a4)
    if (c1)
    800005cc:	1e068c63          	beqz	a3,800007c4 <printk+0x298>
    if (c0 == 'd') {
    800005d0:	037a8863          	beq	s5,s7,80000600 <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    800005d4:	f94a8713          	addi	a4,s5,-108
    800005d8:	00173713          	seqz	a4,a4
    800005dc:	f9c68613          	addi	a2,a3,-100
    800005e0:	ee05                	bnez	a2,80000618 <printk+0xec>
    800005e2:	cb1d                	beqz	a4,80000618 <printk+0xec>
      printint(va_arg(ap, uint64), 10, 1);
    800005e4:	f8843783          	ld	a5,-120(s0)
    800005e8:	00878713          	addi	a4,a5,8
    800005ec:	f8e43423          	sd	a4,-120(s0)
    800005f0:	4605                	li	a2,1
    800005f2:	85da                	mv	a1,s6
    800005f4:	6388                	ld	a0,0(a5)
    800005f6:	ea1ff0ef          	jal	80000496 <printint>
      i += 1;
    800005fa:	002a049b          	addiw	s1,s4,2
    800005fe:	b75d                	j	800005a4 <printk+0x78>
      printint(va_arg(ap, int), 10, 1);
    80000600:	f8843783          	ld	a5,-120(s0)
    80000604:	00878713          	addi	a4,a5,8
    80000608:	f8e43423          	sd	a4,-120(s0)
    8000060c:	4605                	li	a2,1
    8000060e:	85da                	mv	a1,s6
    80000610:	4388                	lw	a0,0(a5)
    80000612:	e85ff0ef          	jal	80000496 <printint>
    80000616:	b779                	j	800005a4 <printk+0x78>
      c2 = fmt[i + 2] & 0xff;
    80000618:	97ca                	add	a5,a5,s2
    8000061a:	8636                	mv	a2,a3
    8000061c:	0027c683          	lbu	a3,2(a5)
    80000620:	a2c9                	j	800007e2 <printk+0x2b6>
      printint(va_arg(ap, uint64), 10, 1);
    80000622:	f8843783          	ld	a5,-120(s0)
    80000626:	00878713          	addi	a4,a5,8
    8000062a:	f8e43423          	sd	a4,-120(s0)
    8000062e:	4605                	li	a2,1
    80000630:	45a9                	li	a1,10
    80000632:	6388                	ld	a0,0(a5)
    80000634:	e63ff0ef          	jal	80000496 <printint>
      i += 2;
    80000638:	003a049b          	addiw	s1,s4,3
    8000063c:	b7a5                	j	800005a4 <printk+0x78>
      printint(va_arg(ap, uint32), 10, 0);
    8000063e:	f8843783          	ld	a5,-120(s0)
    80000642:	00878713          	addi	a4,a5,8
    80000646:	f8e43423          	sd	a4,-120(s0)
    8000064a:	4601                	li	a2,0
    8000064c:	85da                	mv	a1,s6
    8000064e:	0007e503          	lwu	a0,0(a5)
    80000652:	e45ff0ef          	jal	80000496 <printint>
    80000656:	b7b9                	j	800005a4 <printk+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000658:	f8843783          	ld	a5,-120(s0)
    8000065c:	00878713          	addi	a4,a5,8
    80000660:	f8e43423          	sd	a4,-120(s0)
    80000664:	4601                	li	a2,0
    80000666:	85da                	mv	a1,s6
    80000668:	6388                	ld	a0,0(a5)
    8000066a:	e2dff0ef          	jal	80000496 <printint>
      i += 1;
    8000066e:	002a049b          	addiw	s1,s4,2
    80000672:	bf0d                	j	800005a4 <printk+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000674:	f8843783          	ld	a5,-120(s0)
    80000678:	00878713          	addi	a4,a5,8
    8000067c:	f8e43423          	sd	a4,-120(s0)
    80000680:	4601                	li	a2,0
    80000682:	45a9                	li	a1,10
    80000684:	6388                	ld	a0,0(a5)
    80000686:	e11ff0ef          	jal	80000496 <printint>
      i += 2;
    8000068a:	003a049b          	addiw	s1,s4,3
    8000068e:	bf19                	j	800005a4 <printk+0x78>
      printint(va_arg(ap, uint32), 16, 0);
    80000690:	f8843783          	ld	a5,-120(s0)
    80000694:	00878713          	addi	a4,a5,8
    80000698:	f8e43423          	sd	a4,-120(s0)
    8000069c:	4601                	li	a2,0
    8000069e:	45c1                	li	a1,16
    800006a0:	0007e503          	lwu	a0,0(a5)
    800006a4:	df3ff0ef          	jal	80000496 <printint>
    800006a8:	bdf5                	j	800005a4 <printk+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    800006aa:	f8843783          	ld	a5,-120(s0)
    800006ae:	00878713          	addi	a4,a5,8
    800006b2:	f8e43423          	sd	a4,-120(s0)
    800006b6:	45c1                	li	a1,16
    800006b8:	6388                	ld	a0,0(a5)
    800006ba:	dddff0ef          	jal	80000496 <printint>
      i += 1;
    800006be:	002a049b          	addiw	s1,s4,2
    800006c2:	b5cd                	j	800005a4 <printk+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    800006c4:	f8843783          	ld	a5,-120(s0)
    800006c8:	00878713          	addi	a4,a5,8
    800006cc:	f8e43423          	sd	a4,-120(s0)
    800006d0:	4601                	li	a2,0
    800006d2:	45c1                	li	a1,16
    800006d4:	6388                	ld	a0,0(a5)
    800006d6:	dc1ff0ef          	jal	80000496 <printint>
      i += 2;
    800006da:	003a049b          	addiw	s1,s4,3
    800006de:	b5d9                	j	800005a4 <printk+0x78>
    800006e0:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    800006e2:	f8843783          	ld	a5,-120(s0)
    800006e6:	00878713          	addi	a4,a5,8
    800006ea:	f8e43423          	sd	a4,-120(s0)
    800006ee:	0007ba83          	ld	s5,0(a5)
  printc('0');
    800006f2:	03000513          	li	a0,48
    800006f6:	d7fff0ef          	jal	80000474 <printc>
  printc('x');
    800006fa:	07800513          	li	a0,120
    800006fe:	d77ff0ef          	jal	80000474 <printc>
    80000702:	4a41                	li	s4,16
    printc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000704:	00009c97          	auipc	s9,0x9
    80000708:	094c8c93          	addi	s9,s9,148 # 80009798 <digits>
    8000070c:	03cad793          	srli	a5,s5,0x3c
    80000710:	97e6                	add	a5,a5,s9
    80000712:	0007c503          	lbu	a0,0(a5)
    80000716:	d5fff0ef          	jal	80000474 <printc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000071a:	0a92                	slli	s5,s5,0x4
    8000071c:	3a7d                	addiw	s4,s4,-1
    8000071e:	fe0a17e3          	bnez	s4,8000070c <printk+0x1e0>
    80000722:	7ca2                	ld	s9,40(sp)
    80000724:	b541                	j	800005a4 <printk+0x78>
    } else if (c0 == 'c') {
      printc(va_arg(ap, uint));
    80000726:	f8843783          	ld	a5,-120(s0)
    8000072a:	00878713          	addi	a4,a5,8
    8000072e:	f8e43423          	sd	a4,-120(s0)
    80000732:	4388                	lw	a0,0(a5)
    80000734:	d41ff0ef          	jal	80000474 <printc>
    80000738:	b5b5                	j	800005a4 <printk+0x78>
    } else if (c0 == 's') {
      if ((s = va_arg(ap, char *)) == 0)
    8000073a:	f8843783          	ld	a5,-120(s0)
    8000073e:	00878713          	addi	a4,a5,8
    80000742:	f8e43423          	sd	a4,-120(s0)
    80000746:	0007ba03          	ld	s4,0(a5)
    8000074a:	000a0d63          	beqz	s4,80000764 <printk+0x238>
        s = "(null)";
      for (; *s; s++)
    8000074e:	000a4503          	lbu	a0,0(s4)
    80000752:	e40509e3          	beqz	a0,800005a4 <printk+0x78>
        printc(*s);
    80000756:	d1fff0ef          	jal	80000474 <printc>
      for (; *s; s++)
    8000075a:	0a05                	addi	s4,s4,1
    8000075c:	000a4503          	lbu	a0,0(s4)
    80000760:	f97d                	bnez	a0,80000756 <printk+0x22a>
    80000762:	b589                	j	800005a4 <printk+0x78>
        s = "(null)";
    80000764:	00009a17          	auipc	s4,0x9
    80000768:	8a4a0a13          	addi	s4,s4,-1884 # 80009008 <etext+0x8>
      for (; *s; s++)
    8000076c:	02800513          	li	a0,40
    80000770:	b7dd                	j	80000756 <printk+0x22a>
    } else if (c0 == '%') {
      printc('%');
    80000772:	8556                	mv	a0,s5
    80000774:	d01ff0ef          	jal	80000474 <printc>
    80000778:	b535                	j	800005a4 <printk+0x78>
    8000077a:	74a6                	ld	s1,104(sp)
    8000077c:	69e6                	ld	s3,88(sp)
    8000077e:	6a46                	ld	s4,80(sp)
    80000780:	6aa6                	ld	s5,72(sp)
    80000782:	6b06                	ld	s6,64(sp)
    80000784:	7be2                	ld	s7,56(sp)
    80000786:	7c42                	ld	s8,48(sp)
    80000788:	7d02                	ld	s10,32(sp)
    8000078a:	6de2                	ld	s11,24(sp)
      printc(c0);
    }
  }
  va_end(ap);

  if (panicking == 0)
    8000078c:	0000c797          	auipc	a5,0xc
    80000790:	7387a783          	lw	a5,1848(a5) # 8000cec4 <panicking>
    80000794:	c38d                	beqz	a5,800007b6 <printk+0x28a>
    release(&pr.lock);

  return 0;
}
    80000796:	4501                	li	a0,0
    80000798:	70e6                	ld	ra,120(sp)
    8000079a:	7446                	ld	s0,112(sp)
    8000079c:	7906                	ld	s2,96(sp)
    8000079e:	6129                	addi	sp,sp,192
    800007a0:	8082                	ret
    800007a2:	74a6                	ld	s1,104(sp)
    800007a4:	69e6                	ld	s3,88(sp)
    800007a6:	6a46                	ld	s4,80(sp)
    800007a8:	6aa6                	ld	s5,72(sp)
    800007aa:	6b06                	ld	s6,64(sp)
    800007ac:	7be2                	ld	s7,56(sp)
    800007ae:	7c42                	ld	s8,48(sp)
    800007b0:	7d02                	ld	s10,32(sp)
    800007b2:	6de2                	ld	s11,24(sp)
    800007b4:	bfe1                	j	8000078c <printk+0x260>
    release(&pr.lock);
    800007b6:	00015517          	auipc	a0,0x15
    800007ba:	82250513          	addi	a0,a0,-2014 # 80014fd8 <pr>
    800007be:	596000ef          	jal	80000d54 <release>
  return 0;
    800007c2:	bfd1                	j	80000796 <printk+0x26a>
    if (c0 == 'd') {
    800007c4:	e37a8ee3          	beq	s5,s7,80000600 <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    800007c8:	f94a8713          	addi	a4,s5,-108
    800007cc:	00173713          	seqz	a4,a4
    800007d0:	8636                	mv	a2,a3
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    800007d2:	4781                	li	a5,0
    800007d4:	a00d                	j	800007f6 <printk+0x2ca>
    } else if (c0 == 'l' && c1 == 'd') {
    800007d6:	f94a8713          	addi	a4,s5,-108
    800007da:	00173713          	seqz	a4,a4
    c1 = c2 = 0;
    800007de:	8656                	mv	a2,s5
    800007e0:	86d6                	mv	a3,s5
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    800007e2:	f9460793          	addi	a5,a2,-108
    800007e6:	0017b793          	seqz	a5,a5
    800007ea:	8ff9                	and	a5,a5,a4
    800007ec:	f9c68593          	addi	a1,a3,-100
    800007f0:	e199                	bnez	a1,800007f6 <printk+0x2ca>
    800007f2:	e20798e3          	bnez	a5,80000622 <printk+0xf6>
    } else if (c0 == 'u') {
    800007f6:	e58a84e3          	beq	s5,s8,8000063e <printk+0x112>
    } else if (c0 == 'l' && c1 == 'u') {
    800007fa:	f8b60593          	addi	a1,a2,-117
    800007fe:	e199                	bnez	a1,80000804 <printk+0x2d8>
    80000800:	e4071ce3          	bnez	a4,80000658 <printk+0x12c>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    80000804:	f8b68593          	addi	a1,a3,-117
    80000808:	e199                	bnez	a1,8000080e <printk+0x2e2>
    8000080a:	e60795e3          	bnez	a5,80000674 <printk+0x148>
    } else if (c0 == 'x') {
    8000080e:	e9aa81e3          	beq	s5,s10,80000690 <printk+0x164>
    } else if (c0 == 'l' && c1 == 'x') {
    80000812:	f8860613          	addi	a2,a2,-120
    80000816:	e219                	bnez	a2,8000081c <printk+0x2f0>
    80000818:	e80719e3          	bnez	a4,800006aa <printk+0x17e>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    8000081c:	f8868693          	addi	a3,a3,-120
    80000820:	e299                	bnez	a3,80000826 <printk+0x2fa>
    80000822:	ea0791e3          	bnez	a5,800006c4 <printk+0x198>
    } else if (c0 == 'p') {
    80000826:	ebba8de3          	beq	s5,s11,800006e0 <printk+0x1b4>
    } else if (c0 == 'c') {
    8000082a:	06300793          	li	a5,99
    8000082e:	eefa8ce3          	beq	s5,a5,80000726 <printk+0x1fa>
    } else if (c0 == 's') {
    80000832:	07300793          	li	a5,115
    80000836:	f0fa82e3          	beq	s5,a5,8000073a <printk+0x20e>
    } else if (c0 == '%') {
    8000083a:	02500793          	li	a5,37
    8000083e:	f2fa8ae3          	beq	s5,a5,80000772 <printk+0x246>
    } else if (c0 == 0) {
    80000842:	f60a80e3          	beqz	s5,800007a2 <printk+0x276>
      printc('%');
    80000846:	02500513          	li	a0,37
    8000084a:	c2bff0ef          	jal	80000474 <printc>
      printc(c0);
    8000084e:	8556                	mv	a0,s5
    80000850:	c25ff0ef          	jal	80000474 <printc>
    80000854:	bb81                	j	800005a4 <printk+0x78>

0000000080000856 <panic>:

void
panic(char *s)
{
    80000856:	1101                	addi	sp,sp,-32
    80000858:	ec06                	sd	ra,24(sp)
    8000085a:	e822                	sd	s0,16(sp)
    8000085c:	e426                	sd	s1,8(sp)
    8000085e:	e04a                	sd	s2,0(sp)
    80000860:	1000                	addi	s0,sp,32
    80000862:	892a                	mv	s2,a0
  panicking = 1;
    80000864:	4485                	li	s1,1
    80000866:	0000c797          	auipc	a5,0xc
    8000086a:	6497af23          	sw	s1,1630(a5) # 8000cec4 <panicking>
  printk("panic: ");
    8000086e:	00008517          	auipc	a0,0x8
    80000872:	7aa50513          	addi	a0,a0,1962 # 80009018 <etext+0x18>
    80000876:	cb7ff0ef          	jal	8000052c <printk>
  printk("%s\n", s);
    8000087a:	85ca                	mv	a1,s2
    8000087c:	00008517          	auipc	a0,0x8
    80000880:	7a450513          	addi	a0,a0,1956 # 80009020 <etext+0x20>
    80000884:	ca9ff0ef          	jal	8000052c <printk>
  panicked = 1; // freeze uart output from other CPUs
    80000888:	0000c797          	auipc	a5,0xc
    8000088c:	6297ac23          	sw	s1,1592(a5) # 8000cec0 <panicked>
  for (;;)
    80000890:	a001                	j	80000890 <panic+0x3a>

0000000080000892 <printkinit>:
    ;
}

void
printkinit(void)
{
    80000892:	1141                	addi	sp,sp,-16
    80000894:	e406                	sd	ra,8(sp)
    80000896:	e022                	sd	s0,0(sp)
    80000898:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    8000089a:	00008597          	auipc	a1,0x8
    8000089e:	78e58593          	addi	a1,a1,1934 # 80009028 <etext+0x28>
    800008a2:	00014517          	auipc	a0,0x14
    800008a6:	73650513          	addi	a0,a0,1846 # 80014fd8 <pr>
    800008aa:	320000ef          	jal	80000bca <initlock>
}
    800008ae:	60a2                	ld	ra,8(sp)
    800008b0:	6402                	ld	s0,0(sp)
    800008b2:	0141                	addi	sp,sp,16
    800008b4:	8082                	ret

00000000800008b6 <uartinit>:
extern volatile int panicking; // from printk.c
extern volatile int panicked;  // from printk.c

void
uartinit(void)
{
    800008b6:	1141                	addi	sp,sp,-16
    800008b8:	e406                	sd	ra,8(sp)
    800008ba:	e022                	sd	s0,0(sp)
    800008bc:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800008be:	100007b7          	lui	a5,0x10000
    800008c2:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800008c6:	10000737          	lui	a4,0x10000
    800008ca:	f8000693          	li	a3,-128
    800008ce:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800008d2:	468d                	li	a3,3
    800008d4:	10000637          	lui	a2,0x10000
    800008d8:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800008dc:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800008e0:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800008e4:	8732                	mv	a4,a2
    800008e6:	461d                	li	a2,7
    800008e8:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800008ec:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    800008f0:	00008597          	auipc	a1,0x8
    800008f4:	74058593          	addi	a1,a1,1856 # 80009030 <etext+0x30>
    800008f8:	00014517          	auipc	a0,0x14
    800008fc:	72850513          	addi	a0,a0,1832 # 80015020 <tx_lock>
    80000900:	2ca000ef          	jal	80000bca <initlock>
}
    80000904:	60a2                	ld	ra,8(sp)
    80000906:	6402                	ld	s0,0(sp)
    80000908:	0141                	addi	sp,sp,16
    8000090a:	8082                	ret

000000008000090c <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    8000090c:	715d                	addi	sp,sp,-80
    8000090e:	e486                	sd	ra,72(sp)
    80000910:	e0a2                	sd	s0,64(sp)
    80000912:	fc26                	sd	s1,56(sp)
    80000914:	ec56                	sd	s5,24(sp)
    80000916:	0880                	addi	s0,sp,80
    80000918:	8aaa                	mv	s5,a0
    8000091a:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    8000091c:	00014517          	auipc	a0,0x14
    80000920:	70450513          	addi	a0,a0,1796 # 80015020 <tx_lock>
    80000924:	364000ef          	jal	80000c88 <acquire>

  int i = 0;
  while (i < n) {
    80000928:	06905963          	blez	s1,8000099a <uartwrite+0x8e>
    8000092c:	f84a                	sd	s2,48(sp)
    8000092e:	f44e                	sd	s3,40(sp)
    80000930:	f052                	sd	s4,32(sp)
    80000932:	e85a                	sd	s6,16(sp)
    80000934:	e45e                	sd	s7,8(sp)
    80000936:	8a56                	mv	s4,s5
    80000938:	9aa6                	add	s5,s5,s1
    while (tx_busy != 0) {
    8000093a:	0000c917          	auipc	s2,0xc
    8000093e:	59290913          	addi	s2,s2,1426 # 8000cecc <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000942:	0000c997          	auipc	s3,0xc
    80000946:	58698993          	addi	s3,s3,1414 # 8000cec8 <tx_chan>
      release(&tx_lock);
    8000094a:	00014497          	auipc	s1,0x14
    8000094e:	6d648493          	addi	s1,s1,1750 # 80015020 <tx_lock>
      sleep();
      acquire(&tx_lock);
    }
    WriteReg(THR, buf[i]);
    80000952:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    80000956:	4b05                	li	s6,1
    80000958:	a805                	j	80000988 <uartwrite+0x7c>
      sleep_prepare(&tx_chan);
    8000095a:	854e                	mv	a0,s3
    8000095c:	76e010ef          	jal	800020ca <sleep_prepare>
      release(&tx_lock);
    80000960:	8526                	mv	a0,s1
    80000962:	3f2000ef          	jal	80000d54 <release>
      sleep();
    80000966:	7a0010ef          	jal	80002106 <sleep>
      acquire(&tx_lock);
    8000096a:	8526                	mv	a0,s1
    8000096c:	31c000ef          	jal	80000c88 <acquire>
    while (tx_busy != 0) {
    80000970:	00092783          	lw	a5,0(s2)
    80000974:	f3fd                	bnez	a5,8000095a <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80000976:	000a4783          	lbu	a5,0(s4)
    8000097a:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    8000097e:	01692023          	sw	s6,0(s2)
  while (i < n) {
    80000982:	0a05                	addi	s4,s4,1
    80000984:	015a0663          	beq	s4,s5,80000990 <uartwrite+0x84>
    while (tx_busy != 0) {
    80000988:	00092783          	lw	a5,0(s2)
    8000098c:	f7f9                	bnez	a5,8000095a <uartwrite+0x4e>
    8000098e:	b7e5                	j	80000976 <uartwrite+0x6a>
    80000990:	7942                	ld	s2,48(sp)
    80000992:	79a2                	ld	s3,40(sp)
    80000994:	7a02                	ld	s4,32(sp)
    80000996:	6b42                	ld	s6,16(sp)
    80000998:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    8000099a:	00014517          	auipc	a0,0x14
    8000099e:	68650513          	addi	a0,a0,1670 # 80015020 <tx_lock>
    800009a2:	3b2000ef          	jal	80000d54 <release>
}
    800009a6:	60a6                	ld	ra,72(sp)
    800009a8:	6406                	ld	s0,64(sp)
    800009aa:	74e2                	ld	s1,56(sp)
    800009ac:	6ae2                	ld	s5,24(sp)
    800009ae:	6161                	addi	sp,sp,80
    800009b0:	8082                	ret

00000000800009b2 <uartputc_sync>:
// interrupts, for use by kernel printk() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    800009b2:	1101                	addi	sp,sp,-32
    800009b4:	ec06                	sd	ra,24(sp)
    800009b6:	e822                	sd	s0,16(sp)
    800009b8:	e426                	sd	s1,8(sp)
    800009ba:	1000                	addi	s0,sp,32
    800009bc:	84aa                	mv	s1,a0
  if (panicking == 0)
    800009be:	0000c797          	auipc	a5,0xc
    800009c2:	5067a783          	lw	a5,1286(a5) # 8000cec4 <panicking>
    800009c6:	cf95                	beqz	a5,80000a02 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009c8:	0000c797          	auipc	a5,0xc
    800009cc:	4f87a783          	lw	a5,1272(a5) # 8000cec0 <panicked>
    800009d0:	ef85                	bnez	a5,80000a08 <uartputc_sync+0x56>
    for (;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    800009d2:	10000737          	lui	a4,0x10000
    800009d6:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    800009d8:	00074783          	lbu	a5,0(a4)
    800009dc:	0207f793          	andi	a5,a5,32
    800009e0:	dfe5                	beqz	a5,800009d8 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    800009e2:	0ff4f513          	zext.b	a0,s1
    800009e6:	100007b7          	lui	a5,0x10000
    800009ea:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if (panicking == 0)
    800009ee:	0000c797          	auipc	a5,0xc
    800009f2:	4d67a783          	lw	a5,1238(a5) # 8000cec4 <panicking>
    800009f6:	cb91                	beqz	a5,80000a0a <uartputc_sync+0x58>
    pop_off();
}
    800009f8:	60e2                	ld	ra,24(sp)
    800009fa:	6442                	ld	s0,16(sp)
    800009fc:	64a2                	ld	s1,8(sp)
    800009fe:	6105                	addi	sp,sp,32
    80000a00:	8082                	ret
    push_off();
    80000a02:	24c000ef          	jal	80000c4e <push_off>
    80000a06:	b7c9                	j	800009c8 <uartputc_sync+0x16>
    for (;;)
    80000a08:	a001                	j	80000a08 <uartputc_sync+0x56>
    pop_off();
    80000a0a:	302000ef          	jal	80000d0c <pop_off>
}
    80000a0e:	b7ed                	j	800009f8 <uartputc_sync+0x46>

0000000080000a10 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    80000a10:	1101                	addi	sp,sp,-32
    80000a12:	ec06                	sd	ra,24(sp)
    80000a14:	e822                	sd	s0,16(sp)
    80000a16:	e426                	sd	s1,8(sp)
    80000a18:	e04a                	sd	s2,0(sp)
    80000a1a:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    80000a1c:	100007b7          	lui	a5,0x10000
    80000a20:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  acquire(&tx_lock);
    80000a24:	00014517          	auipc	a0,0x14
    80000a28:	5fc50513          	addi	a0,a0,1532 # 80015020 <tx_lock>
    80000a2c:	25c000ef          	jal	80000c88 <acquire>
  if (ReadReg(LSR) & LSR_TX_IDLE) {
    80000a30:	100007b7          	lui	a5,0x10000
    80000a34:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80000a38:	0207f793          	andi	a5,a5,32
    80000a3c:	e78d                	bnez	a5,80000a66 <uartintr+0x56>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    80000a3e:	00014517          	auipc	a0,0x14
    80000a42:	5e250513          	addi	a0,a0,1506 # 80015020 <tx_lock>
    80000a46:	30e000ef          	jal	80000d54 <release>
  if (ReadReg(LSR) & LSR_RX_READY) {
    80000a4a:	100004b7          	lui	s1,0x10000
    80000a4e:	0495                	addi	s1,s1,5 # 10000005 <_entry-0x6ffffffb>
    return ReadReg(RHR);
    80000a50:	10000937          	lui	s2,0x10000
  if (ReadReg(LSR) & LSR_RX_READY) {
    80000a54:	0004c783          	lbu	a5,0(s1)
    80000a58:	8b85                	andi	a5,a5,1
    80000a5a:	c38d                	beqz	a5,80000a7c <uartintr+0x6c>
    return ReadReg(RHR);
    80000a5c:	00094503          	lbu	a0,0(s2) # 10000000 <_entry-0x70000000>
  // read and process incoming characters, if any.
  while (1) {
    int c = uartgetc();
    if (c == -1)
      break;
    consoleintr(c);
    80000a60:	85dff0ef          	jal	800002bc <consoleintr>
  while (1) {
    80000a64:	bfc5                	j	80000a54 <uartintr+0x44>
    tx_busy = 0;
    80000a66:	0000c797          	auipc	a5,0xc
    80000a6a:	4607a323          	sw	zero,1126(a5) # 8000cecc <tx_busy>
    wakeup(&tx_chan);
    80000a6e:	0000c517          	auipc	a0,0xc
    80000a72:	45a50513          	addi	a0,a0,1114 # 8000cec8 <tx_chan>
    80000a76:	6c0010ef          	jal	80002136 <wakeup>
    80000a7a:	b7d1                	j	80000a3e <uartintr+0x2e>
  }
}
    80000a7c:	60e2                	ld	ra,24(sp)
    80000a7e:	6442                	ld	s0,16(sp)
    80000a80:	64a2                	ld	s1,8(sp)
    80000a82:	6902                	ld	s2,0(sp)
    80000a84:	6105                	addi	sp,sp,32
    80000a86:	8082                	ret

0000000080000a88 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a88:	1101                	addi	sp,sp,-32
    80000a8a:	ec06                	sd	ra,24(sp)
    80000a8c:	e822                	sd	s0,16(sp)
    80000a8e:	e426                	sd	s1,8(sp)
    80000a90:	e04a                	sd	s2,0(sp)
    80000a92:	1000                	addi	s0,sp,32
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    80000a94:	00035797          	auipc	a5,0x35
    80000a98:	a8478793          	addi	a5,a5,-1404 # 80035518 <end>
    80000a9c:	00f53733          	sltu	a4,a0,a5
    80000aa0:	47c5                	li	a5,17
    80000aa2:	07ee                	slli	a5,a5,0x1b
    80000aa4:	17fd                	addi	a5,a5,-1
    80000aa6:	00a7b7b3          	sltu	a5,a5,a0
    80000aaa:	8fd9                	or	a5,a5,a4
    80000aac:	ef95                	bnez	a5,80000ae8 <kfree+0x60>
    80000aae:	84aa                	mv	s1,a0
    80000ab0:	03451793          	slli	a5,a0,0x34
    80000ab4:	eb95                	bnez	a5,80000ae8 <kfree+0x60>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000ab6:	6605                	lui	a2,0x1
    80000ab8:	4585                	li	a1,1
    80000aba:	2e2000ef          	jal	80000d9c <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000abe:	00014917          	auipc	s2,0x14
    80000ac2:	5aa90913          	addi	s2,s2,1450 # 80015068 <kmem>
    80000ac6:	854a                	mv	a0,s2
    80000ac8:	1c0000ef          	jal	80000c88 <acquire>
  r->next = kmem.freelist;
    80000acc:	04893783          	ld	a5,72(s2)
    80000ad0:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000ad2:	04993423          	sd	s1,72(s2)
  release(&kmem.lock);
    80000ad6:	854a                	mv	a0,s2
    80000ad8:	27c000ef          	jal	80000d54 <release>
}
    80000adc:	60e2                	ld	ra,24(sp)
    80000ade:	6442                	ld	s0,16(sp)
    80000ae0:	64a2                	ld	s1,8(sp)
    80000ae2:	6902                	ld	s2,0(sp)
    80000ae4:	6105                	addi	sp,sp,32
    80000ae6:	8082                	ret
    panic("kfree");
    80000ae8:	00008517          	auipc	a0,0x8
    80000aec:	55050513          	addi	a0,a0,1360 # 80009038 <etext+0x38>
    80000af0:	d67ff0ef          	jal	80000856 <panic>

0000000080000af4 <freerange>:
{
    80000af4:	7179                	addi	sp,sp,-48
    80000af6:	f406                	sd	ra,40(sp)
    80000af8:	f022                	sd	s0,32(sp)
    80000afa:	ec26                	sd	s1,24(sp)
    80000afc:	1800                	addi	s0,sp,48
  p = (char *)PGROUNDUP((uint64)pa_start);
    80000afe:	6785                	lui	a5,0x1
    80000b00:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000b04:	00e504b3          	add	s1,a0,a4
    80000b08:	777d                	lui	a4,0xfffff
    80000b0a:	8cf9                	and	s1,s1,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000b0c:	94be                	add	s1,s1,a5
    80000b0e:	0295e263          	bltu	a1,s1,80000b32 <freerange+0x3e>
    80000b12:	e84a                	sd	s2,16(sp)
    80000b14:	e44e                	sd	s3,8(sp)
    80000b16:	e052                	sd	s4,0(sp)
    80000b18:	892e                	mv	s2,a1
    kfree(p);
    80000b1a:	8a3a                	mv	s4,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000b1c:	89be                	mv	s3,a5
    kfree(p);
    80000b1e:	01448533          	add	a0,s1,s4
    80000b22:	f67ff0ef          	jal	80000a88 <kfree>
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000b26:	94ce                	add	s1,s1,s3
    80000b28:	fe997be3          	bgeu	s2,s1,80000b1e <freerange+0x2a>
    80000b2c:	6942                	ld	s2,16(sp)
    80000b2e:	69a2                	ld	s3,8(sp)
    80000b30:	6a02                	ld	s4,0(sp)
}
    80000b32:	70a2                	ld	ra,40(sp)
    80000b34:	7402                	ld	s0,32(sp)
    80000b36:	64e2                	ld	s1,24(sp)
    80000b38:	6145                	addi	sp,sp,48
    80000b3a:	8082                	ret

0000000080000b3c <kinit>:
{
    80000b3c:	1141                	addi	sp,sp,-16
    80000b3e:	e406                	sd	ra,8(sp)
    80000b40:	e022                	sd	s0,0(sp)
    80000b42:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b44:	00008597          	auipc	a1,0x8
    80000b48:	4fc58593          	addi	a1,a1,1276 # 80009040 <etext+0x40>
    80000b4c:	00014517          	auipc	a0,0x14
    80000b50:	51c50513          	addi	a0,a0,1308 # 80015068 <kmem>
    80000b54:	076000ef          	jal	80000bca <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b58:	45c5                	li	a1,17
    80000b5a:	05ee                	slli	a1,a1,0x1b
    80000b5c:	00035517          	auipc	a0,0x35
    80000b60:	9bc50513          	addi	a0,a0,-1604 # 80035518 <end>
    80000b64:	f91ff0ef          	jal	80000af4 <freerange>
}
    80000b68:	60a2                	ld	ra,8(sp)
    80000b6a:	6402                	ld	s0,0(sp)
    80000b6c:	0141                	addi	sp,sp,16
    80000b6e:	8082                	ret

0000000080000b70 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b70:	1101                	addi	sp,sp,-32
    80000b72:	ec06                	sd	ra,24(sp)
    80000b74:	e822                	sd	s0,16(sp)
    80000b76:	e426                	sd	s1,8(sp)
    80000b78:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b7a:	00014517          	auipc	a0,0x14
    80000b7e:	4ee50513          	addi	a0,a0,1262 # 80015068 <kmem>
    80000b82:	106000ef          	jal	80000c88 <acquire>
  r = kmem.freelist;
    80000b86:	00014497          	auipc	s1,0x14
    80000b8a:	52a4b483          	ld	s1,1322(s1) # 800150b0 <kmem+0x48>
  if (r)
    80000b8e:	c49d                	beqz	s1,80000bbc <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b90:	609c                	ld	a5,0(s1)
    80000b92:	00014717          	auipc	a4,0x14
    80000b96:	50f73f23          	sd	a5,1310(a4) # 800150b0 <kmem+0x48>
  release(&kmem.lock);
    80000b9a:	00014517          	auipc	a0,0x14
    80000b9e:	4ce50513          	addi	a0,a0,1230 # 80015068 <kmem>
    80000ba2:	1b2000ef          	jal	80000d54 <release>

  if (r)
    memset((char *)r, 5, PGSIZE); // fill with junk
    80000ba6:	6605                	lui	a2,0x1
    80000ba8:	4595                	li	a1,5
    80000baa:	8526                	mv	a0,s1
    80000bac:	1f0000ef          	jal	80000d9c <memset>
  return (void *)r;
}
    80000bb0:	8526                	mv	a0,s1
    80000bb2:	60e2                	ld	ra,24(sp)
    80000bb4:	6442                	ld	s0,16(sp)
    80000bb6:	64a2                	ld	s1,8(sp)
    80000bb8:	6105                	addi	sp,sp,32
    80000bba:	8082                	ret
  release(&kmem.lock);
    80000bbc:	00014517          	auipc	a0,0x14
    80000bc0:	4ac50513          	addi	a0,a0,1196 # 80015068 <kmem>
    80000bc4:	190000ef          	jal	80000d54 <release>
  if (r)
    80000bc8:	b7e5                	j	80000bb0 <kalloc+0x40>

0000000080000bca <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000bca:	1141                	addi	sp,sp,-16
    80000bcc:	e406                	sd	ra,8(sp)
    80000bce:	e022                	sd	s0,0(sp)
    80000bd0:	0800                	addi	s0,sp,16
  lk->name = name;
    80000bd2:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000bd4:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bd8:	00053823          	sd	zero,16(a0)
  /* MODULE 8: Lock Statistics */
  lk->acq_count = 0;
    80000bdc:	00053c23          	sd	zero,24(a0)
  lk->spin_iters = 0;
    80000be0:	02053023          	sd	zero,32(a0)
  lk->wait_cycles = 0;
    80000be4:	02053423          	sd	zero,40(a0)
  lk->hold_cycles = 0;
    80000be8:	02053823          	sd	zero,48(a0)
  lk->acq_time = 0;
    80000bec:	02053c23          	sd	zero,56(a0)
  lk->reg_id = -1;
    80000bf0:	577d                	li	a4,-1
    80000bf2:	c138                	sw	a4,64(a0)
  lockstat_register_spin(lk);
    80000bf4:	5a4060ef          	jal	80007198 <lockstat_register_spin>
}
    80000bf8:	60a2                	ld	ra,8(sp)
    80000bfa:	6402                	ld	s0,0(sp)
    80000bfc:	0141                	addi	sp,sp,16
    80000bfe:	8082                	ret

0000000080000c00 <destroylock>:

/* MODULE 8: Lock Statistics */
void
destroylock(struct spinlock *lk)
{
    80000c00:	1101                	addi	sp,sp,-32
    80000c02:	ec06                	sd	ra,24(sp)
    80000c04:	e822                	sd	s0,16(sp)
    80000c06:	e426                	sd	s1,8(sp)
    80000c08:	1000                	addi	s0,sp,32
    80000c0a:	84aa                	mv	s1,a0
  lockstat_unregister((void *)lk, 0, lk->reg_id);
    80000c0c:	4130                	lw	a2,64(a0)
    80000c0e:	4581                	li	a1,0
    80000c10:	5c6060ef          	jal	800071d6 <lockstat_unregister>
  lk->reg_id = -1;
    80000c14:	57fd                	li	a5,-1
    80000c16:	c0bc                	sw	a5,64(s1)
}
    80000c18:	60e2                	ld	ra,24(sp)
    80000c1a:	6442                	ld	s0,16(sp)
    80000c1c:	64a2                	ld	s1,8(sp)
    80000c1e:	6105                	addi	sp,sp,32
    80000c20:	8082                	ret

0000000080000c22 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000c22:	411c                	lw	a5,0(a0)
    80000c24:	e399                	bnez	a5,80000c2a <holding+0x8>
    80000c26:	4501                	li	a0,0
  return r;
}
    80000c28:	8082                	ret
{
    80000c2a:	1101                	addi	sp,sp,-32
    80000c2c:	ec06                	sd	ra,24(sp)
    80000c2e:	e822                	sd	s0,16(sp)
    80000c30:	e426                	sd	s1,8(sp)
    80000c32:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000c34:	691c                	ld	a5,16(a0)
    80000c36:	84be                	mv	s1,a5
    80000c38:	5fd000ef          	jal	80001a34 <mycpu>
    80000c3c:	40a48533          	sub	a0,s1,a0
    80000c40:	00153513          	seqz	a0,a0
}
    80000c44:	60e2                	ld	ra,24(sp)
    80000c46:	6442                	ld	s0,16(sp)
    80000c48:	64a2                	ld	s1,8(sp)
    80000c4a:	6105                	addi	sp,sp,32
    80000c4c:	8082                	ret

0000000080000c4e <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000c4e:	1101                	addi	sp,sp,-32
    80000c50:	ec06                	sd	ra,24(sp)
    80000c52:	e822                	sd	s0,16(sp)
    80000c54:	e426                	sd	s1,8(sp)
    80000c56:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80000c58:	100177f3          	csrrci	a5,sstatus,2
    80000c5c:	84be                	mv	s1,a5
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80000c5e:	5d7000ef          	jal	80001a34 <mycpu>
    80000c62:	5d3c                	lw	a5,120(a0)
    80000c64:	cb99                	beqz	a5,80000c7a <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c66:	5cf000ef          	jal	80001a34 <mycpu>
    80000c6a:	5d3c                	lw	a5,120(a0)
    80000c6c:	2785                	addiw	a5,a5,1
    80000c6e:	dd3c                	sw	a5,120(a0)
}
    80000c70:	60e2                	ld	ra,24(sp)
    80000c72:	6442                	ld	s0,16(sp)
    80000c74:	64a2                	ld	s1,8(sp)
    80000c76:	6105                	addi	sp,sp,32
    80000c78:	8082                	ret
    mycpu()->intena = old;
    80000c7a:	5bb000ef          	jal	80001a34 <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80000c7e:	0014d793          	srli	a5,s1,0x1
    80000c82:	8b85                	andi	a5,a5,1
    mycpu()->intena = old;
    80000c84:	dd7c                	sw	a5,124(a0)
    80000c86:	b7c5                	j	80000c66 <push_off+0x18>

0000000080000c88 <acquire>:
{
    80000c88:	7179                	addi	sp,sp,-48
    80000c8a:	f406                	sd	ra,40(sp)
    80000c8c:	f022                	sd	s0,32(sp)
    80000c8e:	ec26                	sd	s1,24(sp)
    80000c90:	e84a                	sd	s2,16(sp)
    80000c92:	e44e                	sd	s3,8(sp)
    80000c94:	e052                	sd	s4,0(sp)
    80000c96:	1800                	addi	s0,sp,48
    80000c98:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c9a:	fb5ff0ef          	jal	80000c4e <push_off>
  if (holding(lk))
    80000c9e:	8526                	mv	a0,s1
    80000ca0:	f83ff0ef          	jal	80000c22 <holding>
    80000ca4:	e519                	bnez	a0,80000cb2 <acquire+0x2a>
  asm volatile("csrr %0, time" : "=r"(x));
    80000ca6:	c01027f3          	rdtime	a5
    80000caa:	8a3e                	mv	s4,a5
  uint64 spins = 0;
    80000cac:	4901                	li	s2,0
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0) {
    80000cae:	4705                	li	a4,1
    80000cb0:	a801                	j	80000cc0 <acquire+0x38>
    panic("acquire");
    80000cb2:	00008517          	auipc	a0,0x8
    80000cb6:	39650513          	addi	a0,a0,918 # 80009048 <etext+0x48>
    80000cba:	b9dff0ef          	jal	80000856 <panic>
    spins++;
    80000cbe:	0905                	addi	s2,s2,1
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0) {
    80000cc0:	87ba                	mv	a5,a4
    80000cc2:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000cc6:	2781                	sext.w	a5,a5
    80000cc8:	fbfd                	bnez	a5,80000cbe <acquire+0x36>
    80000cca:	c01029f3          	rdtime	s3
  lk->cpu = mycpu();
    80000cce:	567000ef          	jal	80001a34 <mycpu>
    80000cd2:	e888                	sd	a0,16(s1)
  lk->acq_time = t_acq;
    80000cd4:	0334bc23          	sd	s3,56(s1)
  __atomic_fetch_add(&lk->acq_count, 1, __ATOMIC_RELAXED);
    80000cd8:	4785                	li	a5,1
    80000cda:	01848713          	addi	a4,s1,24
    80000cde:	00f7302f          	amoadd.d	zero,a5,(a4)
  if (spins > 0) {
    80000ce2:	00091a63          	bnez	s2,80000cf6 <acquire+0x6e>
}
    80000ce6:	70a2                	ld	ra,40(sp)
    80000ce8:	7402                	ld	s0,32(sp)
    80000cea:	64e2                	ld	s1,24(sp)
    80000cec:	6942                	ld	s2,16(sp)
    80000cee:	69a2                	ld	s3,8(sp)
    80000cf0:	6a02                	ld	s4,0(sp)
    80000cf2:	6145                	addi	sp,sp,48
    80000cf4:	8082                	ret
    __atomic_fetch_add(&lk->spin_iters, spins, __ATOMIC_RELAXED);
    80000cf6:	02048793          	addi	a5,s1,32
    80000cfa:	0127b02f          	amoadd.d	zero,s2,(a5)
    __atomic_fetch_add(&lk->wait_cycles, t_acq - t_start, __ATOMIC_RELAXED);
    80000cfe:	414989b3          	sub	s3,s3,s4
    80000d02:	02848793          	addi	a5,s1,40
    80000d06:	0137b02f          	amoadd.d	zero,s3,(a5)
}
    80000d0a:	bff1                	j	80000ce6 <acquire+0x5e>

0000000080000d0c <pop_off>:

void
pop_off(void)
{
    80000d0c:	1141                	addi	sp,sp,-16
    80000d0e:	e406                	sd	ra,8(sp)
    80000d10:	e022                	sd	s0,0(sp)
    80000d12:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000d14:	521000ef          	jal	80001a34 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80000d18:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000d1c:	8b89                	andi	a5,a5,2
  if (intr_get())
    80000d1e:	ef99                	bnez	a5,80000d3c <pop_off+0x30>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80000d20:	5d3c                	lw	a5,120(a0)
    80000d22:	02f05363          	blez	a5,80000d48 <pop_off+0x3c>
    panic("pop_off");
  c->noff -= 1;
    80000d26:	37fd                	addiw	a5,a5,-1
    80000d28:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80000d2a:	e789                	bnez	a5,80000d34 <pop_off+0x28>
    80000d2c:	5d7c                	lw	a5,124(a0)
    80000d2e:	c399                	beqz	a5,80000d34 <pop_off+0x28>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80000d30:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80000d34:	60a2                	ld	ra,8(sp)
    80000d36:	6402                	ld	s0,0(sp)
    80000d38:	0141                	addi	sp,sp,16
    80000d3a:	8082                	ret
    panic("pop_off - interruptible");
    80000d3c:	00008517          	auipc	a0,0x8
    80000d40:	31450513          	addi	a0,a0,788 # 80009050 <etext+0x50>
    80000d44:	b13ff0ef          	jal	80000856 <panic>
    panic("pop_off");
    80000d48:	00008517          	auipc	a0,0x8
    80000d4c:	32050513          	addi	a0,a0,800 # 80009068 <etext+0x68>
    80000d50:	b07ff0ef          	jal	80000856 <panic>

0000000080000d54 <release>:
{
    80000d54:	1101                	addi	sp,sp,-32
    80000d56:	ec06                	sd	ra,24(sp)
    80000d58:	e822                	sd	s0,16(sp)
    80000d5a:	e426                	sd	s1,8(sp)
    80000d5c:	1000                	addi	s0,sp,32
    80000d5e:	84aa                	mv	s1,a0
  if (!holding(lk))
    80000d60:	ec3ff0ef          	jal	80000c22 <holding>
    80000d64:	c515                	beqz	a0,80000d90 <release+0x3c>
  asm volatile("csrr %0, time" : "=r"(x));
    80000d66:	c01027f3          	rdtime	a5
  uint64 held = r_time() - lk->acq_time;
    80000d6a:	7c98                	ld	a4,56(s1)
    80000d6c:	8f99                	sub	a5,a5,a4
  __atomic_fetch_add(&lk->hold_cycles, held, __ATOMIC_RELAXED);
    80000d6e:	03048713          	addi	a4,s1,48
    80000d72:	00f7302f          	amoadd.d	zero,a5,(a4)
  lk->cpu = 0;
    80000d76:	0004b823          	sd	zero,16(s1)
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80000d7a:	0310000f          	fence	rw,w
    80000d7e:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000d82:	f8bff0ef          	jal	80000d0c <pop_off>
}
    80000d86:	60e2                	ld	ra,24(sp)
    80000d88:	6442                	ld	s0,16(sp)
    80000d8a:	64a2                	ld	s1,8(sp)
    80000d8c:	6105                	addi	sp,sp,32
    80000d8e:	8082                	ret
    panic("release");
    80000d90:	00008517          	auipc	a0,0x8
    80000d94:	2e050513          	addi	a0,a0,736 # 80009070 <etext+0x70>
    80000d98:	abfff0ef          	jal	80000856 <panic>

0000000080000d9c <memset>:
#include "types.h"

void *
memset(void *dst, int c, uint n)
{
    80000d9c:	1141                	addi	sp,sp,-16
    80000d9e:	e406                	sd	ra,8(sp)
    80000da0:	e022                	sd	s0,0(sp)
    80000da2:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    80000da4:	ca19                	beqz	a2,80000dba <memset+0x1e>
    80000da6:	87aa                	mv	a5,a0
    80000da8:	1602                	slli	a2,a2,0x20
    80000daa:	9201                	srli	a2,a2,0x20
    80000dac:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000db0:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    80000db4:	0785                	addi	a5,a5,1
    80000db6:	fee79de3          	bne	a5,a4,80000db0 <memset+0x14>
  }
  return dst;
}
    80000dba:	60a2                	ld	ra,8(sp)
    80000dbc:	6402                	ld	s0,0(sp)
    80000dbe:	0141                	addi	sp,sp,16
    80000dc0:	8082                	ret

0000000080000dc2 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000dc2:	1141                	addi	sp,sp,-16
    80000dc4:	e406                	sd	ra,8(sp)
    80000dc6:	e022                	sd	s0,0(sp)
    80000dc8:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while (n-- > 0) {
    80000dca:	c61d                	beqz	a2,80000df8 <memcmp+0x36>
    80000dcc:	1602                	slli	a2,a2,0x20
    80000dce:	9201                	srli	a2,a2,0x20
    80000dd0:	00c506b3          	add	a3,a0,a2
    if (*s1 != *s2)
    80000dd4:	00054783          	lbu	a5,0(a0)
    80000dd8:	0005c703          	lbu	a4,0(a1)
    80000ddc:	00e79863          	bne	a5,a4,80000dec <memcmp+0x2a>
      return *s1 - *s2;
    s1++, s2++;
    80000de0:	0505                	addi	a0,a0,1
    80000de2:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    80000de4:	fed518e3          	bne	a0,a3,80000dd4 <memcmp+0x12>
  }

  return 0;
    80000de8:	4501                	li	a0,0
    80000dea:	a019                	j	80000df0 <memcmp+0x2e>
      return *s1 - *s2;
    80000dec:	40e7853b          	subw	a0,a5,a4
}
    80000df0:	60a2                	ld	ra,8(sp)
    80000df2:	6402                	ld	s0,0(sp)
    80000df4:	0141                	addi	sp,sp,16
    80000df6:	8082                	ret
  return 0;
    80000df8:	4501                	li	a0,0
    80000dfa:	bfdd                	j	80000df0 <memcmp+0x2e>

0000000080000dfc <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    80000dfc:	1141                	addi	sp,sp,-16
    80000dfe:	e406                	sd	ra,8(sp)
    80000e00:	e022                	sd	s0,0(sp)
    80000e02:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    80000e04:	c205                	beqz	a2,80000e24 <memmove+0x28>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    80000e06:	02a5e363          	bltu	a1,a0,80000e2c <memmove+0x30>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    80000e0a:	1602                	slli	a2,a2,0x20
    80000e0c:	9201                	srli	a2,a2,0x20
    80000e0e:	00c587b3          	add	a5,a1,a2
{
    80000e12:	872a                	mv	a4,a0
      *d++ = *s++;
    80000e14:	0585                	addi	a1,a1,1
    80000e16:	0705                	addi	a4,a4,1
    80000e18:	fff5c683          	lbu	a3,-1(a1)
    80000e1c:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    80000e20:	feb79ae3          	bne	a5,a1,80000e14 <memmove+0x18>

  return dst;
}
    80000e24:	60a2                	ld	ra,8(sp)
    80000e26:	6402                	ld	s0,0(sp)
    80000e28:	0141                	addi	sp,sp,16
    80000e2a:	8082                	ret
  if (s < d && s + n > d) {
    80000e2c:	02061693          	slli	a3,a2,0x20
    80000e30:	9281                	srli	a3,a3,0x20
    80000e32:	00d58733          	add	a4,a1,a3
    80000e36:	fce57ae3          	bgeu	a0,a4,80000e0a <memmove+0xe>
    d += n;
    80000e3a:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    80000e3c:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    80000e40:	1782                	slli	a5,a5,0x20
    80000e42:	9381                	srli	a5,a5,0x20
    80000e44:	fff7c793          	not	a5,a5
    80000e48:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000e4a:	177d                	addi	a4,a4,-1
    80000e4c:	16fd                	addi	a3,a3,-1
    80000e4e:	00074603          	lbu	a2,0(a4)
    80000e52:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000e56:	fee79ae3          	bne	a5,a4,80000e4a <memmove+0x4e>
    80000e5a:	b7e9                	j	80000e24 <memmove+0x28>

0000000080000e5c <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    80000e5c:	1141                	addi	sp,sp,-16
    80000e5e:	e406                	sd	ra,8(sp)
    80000e60:	e022                	sd	s0,0(sp)
    80000e62:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000e64:	f99ff0ef          	jal	80000dfc <memmove>
}
    80000e68:	60a2                	ld	ra,8(sp)
    80000e6a:	6402                	ld	s0,0(sp)
    80000e6c:	0141                	addi	sp,sp,16
    80000e6e:	8082                	ret

0000000080000e70 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000e70:	1141                	addi	sp,sp,-16
    80000e72:	e406                	sd	ra,8(sp)
    80000e74:	e022                	sd	s0,0(sp)
    80000e76:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    80000e78:	ce11                	beqz	a2,80000e94 <strncmp+0x24>
    80000e7a:	00054783          	lbu	a5,0(a0)
    80000e7e:	cf89                	beqz	a5,80000e98 <strncmp+0x28>
    80000e80:	0005c703          	lbu	a4,0(a1)
    80000e84:	00f71a63          	bne	a4,a5,80000e98 <strncmp+0x28>
    n--, p++, q++;
    80000e88:	367d                	addiw	a2,a2,-1
    80000e8a:	0505                	addi	a0,a0,1
    80000e8c:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    80000e8e:	f675                	bnez	a2,80000e7a <strncmp+0xa>
  if (n == 0)
    return 0;
    80000e90:	4501                	li	a0,0
    80000e92:	a801                	j	80000ea2 <strncmp+0x32>
    80000e94:	4501                	li	a0,0
    80000e96:	a031                	j	80000ea2 <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    80000e98:	00054503          	lbu	a0,0(a0)
    80000e9c:	0005c783          	lbu	a5,0(a1)
    80000ea0:	9d1d                	subw	a0,a0,a5
}
    80000ea2:	60a2                	ld	ra,8(sp)
    80000ea4:	6402                	ld	s0,0(sp)
    80000ea6:	0141                	addi	sp,sp,16
    80000ea8:	8082                	ret

0000000080000eaa <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    80000eaa:	1141                	addi	sp,sp,-16
    80000eac:	e406                	sd	ra,8(sp)
    80000eae:	e022                	sd	s0,0(sp)
    80000eb0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    80000eb2:	87aa                	mv	a5,a0
    80000eb4:	a011                	j	80000eb8 <strncpy+0xe>
    80000eb6:	8636                	mv	a2,a3
    80000eb8:	02c05863          	blez	a2,80000ee8 <strncpy+0x3e>
    80000ebc:	fff6069b          	addiw	a3,a2,-1
    80000ec0:	8836                	mv	a6,a3
    80000ec2:	0785                	addi	a5,a5,1
    80000ec4:	0005c703          	lbu	a4,0(a1)
    80000ec8:	fee78fa3          	sb	a4,-1(a5)
    80000ecc:	0585                	addi	a1,a1,1
    80000ece:	f765                	bnez	a4,80000eb6 <strncpy+0xc>
    ;
  while (n-- > 0)
    80000ed0:	873e                	mv	a4,a5
    80000ed2:	01005b63          	blez	a6,80000ee8 <strncpy+0x3e>
    80000ed6:	9fb1                	addw	a5,a5,a2
    80000ed8:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000eda:	0705                	addi	a4,a4,1
    80000edc:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    80000ee0:	40e786bb          	subw	a3,a5,a4
    80000ee4:	fed04be3          	bgtz	a3,80000eda <strncpy+0x30>
  return os;
}
    80000ee8:	60a2                	ld	ra,8(sp)
    80000eea:	6402                	ld	s0,0(sp)
    80000eec:	0141                	addi	sp,sp,16
    80000eee:	8082                	ret

0000000080000ef0 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    80000ef0:	1141                	addi	sp,sp,-16
    80000ef2:	e406                	sd	ra,8(sp)
    80000ef4:	e022                	sd	s0,0(sp)
    80000ef6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    80000ef8:	02c05363          	blez	a2,80000f1e <safestrcpy+0x2e>
    80000efc:	fff6069b          	addiw	a3,a2,-1
    80000f00:	1682                	slli	a3,a3,0x20
    80000f02:	9281                	srli	a3,a3,0x20
    80000f04:	96ae                	add	a3,a3,a1
    80000f06:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    80000f08:	00d58963          	beq	a1,a3,80000f1a <safestrcpy+0x2a>
    80000f0c:	0585                	addi	a1,a1,1
    80000f0e:	0785                	addi	a5,a5,1
    80000f10:	fff5c703          	lbu	a4,-1(a1)
    80000f14:	fee78fa3          	sb	a4,-1(a5)
    80000f18:	fb65                	bnez	a4,80000f08 <safestrcpy+0x18>
    ;
  *s = 0;
    80000f1a:	00078023          	sb	zero,0(a5)
  return os;
}
    80000f1e:	60a2                	ld	ra,8(sp)
    80000f20:	6402                	ld	s0,0(sp)
    80000f22:	0141                	addi	sp,sp,16
    80000f24:	8082                	ret

0000000080000f26 <strlen>:

int
strlen(const char *s)
{
    80000f26:	1141                	addi	sp,sp,-16
    80000f28:	e406                	sd	ra,8(sp)
    80000f2a:	e022                	sd	s0,0(sp)
    80000f2c:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    80000f2e:	00054783          	lbu	a5,0(a0)
    80000f32:	cf91                	beqz	a5,80000f4e <strlen+0x28>
    80000f34:	00150793          	addi	a5,a0,1
    80000f38:	86be                	mv	a3,a5
    80000f3a:	0785                	addi	a5,a5,1
    80000f3c:	fff7c703          	lbu	a4,-1(a5)
    80000f40:	ff65                	bnez	a4,80000f38 <strlen+0x12>
    80000f42:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    80000f46:	60a2                	ld	ra,8(sp)
    80000f48:	6402                	ld	s0,0(sp)
    80000f4a:	0141                	addi	sp,sp,16
    80000f4c:	8082                	ret
  for (n = 0; s[n]; n++)
    80000f4e:	4501                	li	a0,0
    80000f50:	bfdd                	j	80000f46 <strlen+0x20>

0000000080000f52 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000f52:	1141                	addi	sp,sp,-16
    80000f54:	e406                	sd	ra,8(sp)
    80000f56:	e022                	sd	s0,0(sp)
    80000f58:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80000f5a:	2c7000ef          	jal	80001a20 <cpuid>
    lockstat_init();    // lock statistics registry (Module 8)
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000f5e:	0000c717          	auipc	a4,0xc
    80000f62:	f7270713          	addi	a4,a4,-142 # 8000ced0 <started>
  if (cpuid() == 0) {
    80000f66:	c51d                	beqz	a0,80000f94 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000f68:	431c                	lw	a5,0(a4)
    80000f6a:	0230000f          	fence	r,rw
    80000f6e:	2781                	sext.w	a5,a5
    80000f70:	dfe5                	beqz	a5,80000f68 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000f72:	2af000ef          	jal	80001a20 <cpuid>
    80000f76:	85aa                	mv	a1,a0
    80000f78:	00008517          	auipc	a0,0x8
    80000f7c:	12050513          	addi	a0,a0,288 # 80009098 <etext+0x98>
    80000f80:	dacff0ef          	jal	8000052c <printk>
    kvminithart();  // turn on paging
    80000f84:	0be000ef          	jal	80001042 <kvminithart>
    trapinithart(); // install kernel trap vector
    80000f88:	069010ef          	jal	800027f0 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000f8c:	16c050ef          	jal	800060f8 <plicinithart>
  }

  scheduler();
    80000f90:	76d000ef          	jal	80001efc <scheduler>
    consoleinit();
    80000f94:	c9cff0ef          	jal	80000430 <consoleinit>
    klog_init();
    80000f98:	4c9050ef          	jal	80006c60 <klog_init>
    printkinit();
    80000f9c:	8f7ff0ef          	jal	80000892 <printkinit>
    printk("\n");
    80000fa0:	00008517          	auipc	a0,0x8
    80000fa4:	0d850513          	addi	a0,a0,216 # 80009078 <etext+0x78>
    80000fa8:	d84ff0ef          	jal	8000052c <printk>
    printk("xv6 kernel is booting\n");
    80000fac:	00008517          	auipc	a0,0x8
    80000fb0:	0d450513          	addi	a0,a0,212 # 80009080 <etext+0x80>
    80000fb4:	d78ff0ef          	jal	8000052c <printk>
    printk("\n");
    80000fb8:	00008517          	auipc	a0,0x8
    80000fbc:	0c050513          	addi	a0,a0,192 # 80009078 <etext+0x78>
    80000fc0:	d6cff0ef          	jal	8000052c <printk>
    kinit();            // physical page allocator
    80000fc4:	b79ff0ef          	jal	80000b3c <kinit>
    kvminit();          // create kernel page table
    80000fc8:	328000ef          	jal	800012f0 <kvminit>
    kvminithart();      // turn on paging
    80000fcc:	076000ef          	jal	80001042 <kvminithart>
    procinit();         // process table
    80000fd0:	1a7000ef          	jal	80001976 <procinit>
    trapinit();         // trap vectors
    80000fd4:	7f8010ef          	jal	800027cc <trapinit>
    trapinithart();     // install kernel trap vector
    80000fd8:	019010ef          	jal	800027f0 <trapinithart>
    plicinit();         // set up interrupt controller
    80000fdc:	102050ef          	jal	800060de <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000fe0:	118050ef          	jal	800060f8 <plicinithart>
    binit();            // buffer cache
    80000fe4:	1d8020ef          	jal	800031bc <binit>
    iinit();            // inode table
    80000fe8:	73e020ef          	jal	80003726 <iinit>
    fileinit();         // file table
    80000fec:	087030ef          	jal	80004872 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000ff0:	1fe050ef          	jal	800061ee <virtio_disk_init>
    shminit();          // shared memory table
    80000ff4:	788050ef          	jal	8000677c <shminit>
    rtc_init();         // real-time clock driver (Module 6)
    80000ff8:	7d9050ef          	jal	80006fd0 <rtc_init>
    lockstat_init();    // lock statistics registry (Module 8)
    80000ffc:	2b6060ef          	jal	800072b2 <lockstat_init>
    userinit();         // first user process
    80001000:	549000ef          	jal	80001d48 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80001004:	0000c797          	auipc	a5,0xc
    80001008:	ecc78793          	addi	a5,a5,-308 # 8000ced0 <started>
    8000100c:	4705                	li	a4,1
    8000100e:	0310000f          	fence	rw,w
    80001012:	c398                	sw	a4,0(a5)
    80001014:	bfb5                	j	80000f90 <main+0x3e>

0000000080001016 <tlbstat_snapshot>:
uint64 tlb_vm_flushes = 0;
uint64 tlb_ctx_flushes = 0;

void
tlbstat_snapshot(struct tlb_stats *st)
{
    80001016:	1141                	addi	sp,sp,-16
    80001018:	e406                	sd	ra,8(sp)
    8000101a:	e022                	sd	s0,0(sp)
    8000101c:	0800                	addi	s0,sp,16
  st->vm_flushes = __atomic_load_n(&tlb_vm_flushes, __ATOMIC_RELAXED);
    8000101e:	0000c797          	auipc	a5,0xc
    80001022:	eca78793          	addi	a5,a5,-310 # 8000cee8 <tlb_vm_flushes>
    80001026:	639c                	ld	a5,0(a5)
    80001028:	e51c                	sd	a5,8(a0)
  st->ctx_flushes = __atomic_load_n(&tlb_ctx_flushes, __ATOMIC_RELAXED);
    8000102a:	0000c717          	auipc	a4,0xc
    8000102e:	eb670713          	addi	a4,a4,-330 # 8000cee0 <tlb_ctx_flushes>
    80001032:	6318                	ld	a4,0(a4)
    80001034:	e918                	sd	a4,16(a0)
  st->total_flushes = st->vm_flushes + st->ctx_flushes;
    80001036:	97ba                	add	a5,a5,a4
    80001038:	e11c                	sd	a5,0(a0)
}
    8000103a:	60a2                	ld	ra,8(sp)
    8000103c:	6402                	ld	s0,0(sp)
    8000103e:	0141                	addi	sp,sp,16
    80001040:	8082                	ret

0000000080001042 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80001042:	1141                	addi	sp,sp,-16
    80001044:	e406                	sd	ra,8(sp)
    80001046:	e022                	sd	s0,0(sp)
    80001048:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    8000104a:	12000073          	sfence.vma
  __atomic_fetch_add(&tlb_vm_flushes, 1, __ATOMIC_RELAXED);
    8000104e:	0000c717          	auipc	a4,0xc
    80001052:	e9a70713          	addi	a4,a4,-358 # 8000cee8 <tlb_vm_flushes>
    80001056:	4605                	li	a2,1
    80001058:	00c7302f          	amoadd.d	zero,a2,(a4)
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    8000105c:	0000c797          	auipc	a5,0xc
    80001060:	e7c7b783          	ld	a5,-388(a5) # 8000ced8 <kernel_pagetable>
    80001064:	83b1                	srli	a5,a5,0xc
    80001066:	56fd                	li	a3,-1
    80001068:	16fe                	slli	a3,a3,0x3f
    8000106a:	8fd5                	or	a5,a5,a3
  asm volatile("csrw satp, %0" : : "r"(x));
    8000106c:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80001070:	12000073          	sfence.vma
  __atomic_fetch_add(&tlb_vm_flushes, 1, __ATOMIC_RELAXED);
    80001074:	00c7302f          	amoadd.d	zero,a2,(a4)

  // flush stale entries from the TLB.
  sfence_vma();
}
    80001078:	60a2                	ld	ra,8(sp)
    8000107a:	6402                	ld	s0,0(sp)
    8000107c:	0141                	addi	sp,sp,16
    8000107e:	8082                	ret

0000000080001080 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80001080:	7139                	addi	sp,sp,-64
    80001082:	fc06                	sd	ra,56(sp)
    80001084:	f822                	sd	s0,48(sp)
    80001086:	f426                	sd	s1,40(sp)
    80001088:	f04a                	sd	s2,32(sp)
    8000108a:	ec4e                	sd	s3,24(sp)
    8000108c:	e852                	sd	s4,16(sp)
    8000108e:	e456                	sd	s5,8(sp)
    80001090:	e05a                	sd	s6,0(sp)
    80001092:	0080                	addi	s0,sp,64
    80001094:	84aa                	mv	s1,a0
    80001096:	89ae                	mv	s3,a1
    80001098:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    8000109a:	57fd                	li	a5,-1
    8000109c:	83e9                	srli	a5,a5,0x1a
    8000109e:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    800010a0:	4ab1                	li	s5,12
  if (va >= MAXVA)
    800010a2:	04b7e263          	bltu	a5,a1,800010e6 <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    800010a6:	0149d933          	srl	s2,s3,s4
    800010aa:	1ff97913          	andi	s2,s2,511
    800010ae:	090e                	slli	s2,s2,0x3
    800010b0:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    800010b2:	00093483          	ld	s1,0(s2)
    800010b6:	0014f793          	andi	a5,s1,1
    800010ba:	cf85                	beqz	a5,800010f2 <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    800010bc:	80a9                	srli	s1,s1,0xa
    800010be:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--) {
    800010c0:	3a5d                	addiw	s4,s4,-9
    800010c2:	ff5a12e3          	bne	s4,s5,800010a6 <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    800010c6:	00c9d513          	srli	a0,s3,0xc
    800010ca:	1ff57513          	andi	a0,a0,511
    800010ce:	050e                	slli	a0,a0,0x3
    800010d0:	9526                	add	a0,a0,s1
}
    800010d2:	70e2                	ld	ra,56(sp)
    800010d4:	7442                	ld	s0,48(sp)
    800010d6:	74a2                	ld	s1,40(sp)
    800010d8:	7902                	ld	s2,32(sp)
    800010da:	69e2                	ld	s3,24(sp)
    800010dc:	6a42                	ld	s4,16(sp)
    800010de:	6aa2                	ld	s5,8(sp)
    800010e0:	6b02                	ld	s6,0(sp)
    800010e2:	6121                	addi	sp,sp,64
    800010e4:	8082                	ret
    panic("walk");
    800010e6:	00008517          	auipc	a0,0x8
    800010ea:	fca50513          	addi	a0,a0,-54 # 800090b0 <etext+0xb0>
    800010ee:	f68ff0ef          	jal	80000856 <panic>
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    800010f2:	020b0263          	beqz	s6,80001116 <walk+0x96>
    800010f6:	a7bff0ef          	jal	80000b70 <kalloc>
    800010fa:	84aa                	mv	s1,a0
    800010fc:	d979                	beqz	a0,800010d2 <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    800010fe:	6605                	lui	a2,0x1
    80001100:	4581                	li	a1,0
    80001102:	c9bff0ef          	jal	80000d9c <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001106:	00c4d793          	srli	a5,s1,0xc
    8000110a:	07aa                	slli	a5,a5,0xa
    8000110c:	0017e793          	ori	a5,a5,1
    80001110:	00f93023          	sd	a5,0(s2)
    80001114:	b775                	j	800010c0 <walk+0x40>
        return 0;
    80001116:	4501                	li	a0,0
    80001118:	bf6d                	j	800010d2 <walk+0x52>

000000008000111a <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    8000111a:	57fd                	li	a5,-1
    8000111c:	83e9                	srli	a5,a5,0x1a
    8000111e:	00b7f463          	bgeu	a5,a1,80001126 <walkaddr+0xc>
    return 0;
    80001122:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001124:	8082                	ret
{
    80001126:	1141                	addi	sp,sp,-16
    80001128:	e406                	sd	ra,8(sp)
    8000112a:	e022                	sd	s0,0(sp)
    8000112c:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    8000112e:	4601                	li	a2,0
    80001130:	f51ff0ef          	jal	80001080 <walk>
  if (pte == 0)
    80001134:	c901                	beqz	a0,80001144 <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    80001136:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    80001138:	0117f693          	andi	a3,a5,17
    8000113c:	4745                	li	a4,17
    return 0;
    8000113e:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    80001140:	00e68663          	beq	a3,a4,8000114c <walkaddr+0x32>
}
    80001144:	60a2                	ld	ra,8(sp)
    80001146:	6402                	ld	s0,0(sp)
    80001148:	0141                	addi	sp,sp,16
    8000114a:	8082                	ret
  pa = PTE2PA(*pte);
    8000114c:	83a9                	srli	a5,a5,0xa
    8000114e:	00c79513          	slli	a0,a5,0xc
  return pa;
    80001152:	bfcd                	j	80001144 <walkaddr+0x2a>

0000000080001154 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001154:	715d                	addi	sp,sp,-80
    80001156:	e486                	sd	ra,72(sp)
    80001158:	e0a2                	sd	s0,64(sp)
    8000115a:	fc26                	sd	s1,56(sp)
    8000115c:	f84a                	sd	s2,48(sp)
    8000115e:	f44e                	sd	s3,40(sp)
    80001160:	f052                	sd	s4,32(sp)
    80001162:	ec56                	sd	s5,24(sp)
    80001164:	e85a                	sd	s6,16(sp)
    80001166:	e45e                	sd	s7,8(sp)
    80001168:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    8000116a:	03459793          	slli	a5,a1,0x34
    8000116e:	eba1                	bnez	a5,800011be <mappages+0x6a>
    80001170:	8a2a                	mv	s4,a0
    80001172:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    80001174:	03461793          	slli	a5,a2,0x34
    80001178:	eba9                	bnez	a5,800011ca <mappages+0x76>
    panic("mappages: size not aligned");

  if (size == 0)
    8000117a:	ce31                	beqz	a2,800011d6 <mappages+0x82>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    8000117c:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    80001180:	80060613          	addi	a2,a2,-2048
    80001184:	00b60933          	add	s2,a2,a1
  a = va;
    80001188:	84ae                	mv	s1,a1
  for (;;) {
    if ((pte = walk(pagetable, a, 1)) == 0)
    8000118a:	4b05                	li	s6,1
    8000118c:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    80001190:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001192:	865a                	mv	a2,s6
    80001194:	85a6                	mv	a1,s1
    80001196:	8552                	mv	a0,s4
    80001198:	ee9ff0ef          	jal	80001080 <walk>
    8000119c:	c929                	beqz	a0,800011ee <mappages+0x9a>
    if (*pte & PTE_V)
    8000119e:	611c                	ld	a5,0(a0)
    800011a0:	8b85                	andi	a5,a5,1
    800011a2:	e3a1                	bnez	a5,800011e2 <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800011a4:	013487b3          	add	a5,s1,s3
    800011a8:	83b1                	srli	a5,a5,0xc
    800011aa:	07aa                	slli	a5,a5,0xa
    800011ac:	0157e7b3          	or	a5,a5,s5
    800011b0:	0017e793          	ori	a5,a5,1
    800011b4:	e11c                	sd	a5,0(a0)
    if (a == last)
    800011b6:	05248863          	beq	s1,s2,80001206 <mappages+0xb2>
    a += PGSIZE;
    800011ba:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    800011bc:	bfd9                	j	80001192 <mappages+0x3e>
    panic("mappages: va not aligned");
    800011be:	00008517          	auipc	a0,0x8
    800011c2:	efa50513          	addi	a0,a0,-262 # 800090b8 <etext+0xb8>
    800011c6:	e90ff0ef          	jal	80000856 <panic>
    panic("mappages: size not aligned");
    800011ca:	00008517          	auipc	a0,0x8
    800011ce:	f0e50513          	addi	a0,a0,-242 # 800090d8 <etext+0xd8>
    800011d2:	e84ff0ef          	jal	80000856 <panic>
    panic("mappages: size");
    800011d6:	00008517          	auipc	a0,0x8
    800011da:	f2250513          	addi	a0,a0,-222 # 800090f8 <etext+0xf8>
    800011de:	e78ff0ef          	jal	80000856 <panic>
      panic("mappages: remap");
    800011e2:	00008517          	auipc	a0,0x8
    800011e6:	f2650513          	addi	a0,a0,-218 # 80009108 <etext+0x108>
    800011ea:	e6cff0ef          	jal	80000856 <panic>
      return -1;
    800011ee:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800011f0:	60a6                	ld	ra,72(sp)
    800011f2:	6406                	ld	s0,64(sp)
    800011f4:	74e2                	ld	s1,56(sp)
    800011f6:	7942                	ld	s2,48(sp)
    800011f8:	79a2                	ld	s3,40(sp)
    800011fa:	7a02                	ld	s4,32(sp)
    800011fc:	6ae2                	ld	s5,24(sp)
    800011fe:	6b42                	ld	s6,16(sp)
    80001200:	6ba2                	ld	s7,8(sp)
    80001202:	6161                	addi	sp,sp,80
    80001204:	8082                	ret
  return 0;
    80001206:	4501                	li	a0,0
    80001208:	b7e5                	j	800011f0 <mappages+0x9c>

000000008000120a <kvmmap>:
{
    8000120a:	1141                	addi	sp,sp,-16
    8000120c:	e406                	sd	ra,8(sp)
    8000120e:	e022                	sd	s0,0(sp)
    80001210:	0800                	addi	s0,sp,16
    80001212:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001214:	86b2                	mv	a3,a2
    80001216:	863e                	mv	a2,a5
    80001218:	f3dff0ef          	jal	80001154 <mappages>
    8000121c:	e509                	bnez	a0,80001226 <kvmmap+0x1c>
}
    8000121e:	60a2                	ld	ra,8(sp)
    80001220:	6402                	ld	s0,0(sp)
    80001222:	0141                	addi	sp,sp,16
    80001224:	8082                	ret
    panic("kvmmap");
    80001226:	00008517          	auipc	a0,0x8
    8000122a:	ef250513          	addi	a0,a0,-270 # 80009118 <etext+0x118>
    8000122e:	e28ff0ef          	jal	80000856 <panic>

0000000080001232 <kvmmake>:
{
    80001232:	1101                	addi	sp,sp,-32
    80001234:	ec06                	sd	ra,24(sp)
    80001236:	e822                	sd	s0,16(sp)
    80001238:	e426                	sd	s1,8(sp)
    8000123a:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    8000123c:	935ff0ef          	jal	80000b70 <kalloc>
    80001240:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    80001242:	6605                	lui	a2,0x1
    80001244:	4581                	li	a1,0
    80001246:	b57ff0ef          	jal	80000d9c <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    8000124a:	4719                	li	a4,6
    8000124c:	6685                	lui	a3,0x1
    8000124e:	10000637          	lui	a2,0x10000
    80001252:	85b2                	mv	a1,a2
    80001254:	8526                	mv	a0,s1
    80001256:	fb5ff0ef          	jal	8000120a <kvmmap>
  kvmmap(kpgtbl, RTC_MMIO_BASE, RTC_MMIO_BASE, PGSIZE, PTE_R | PTE_W);
    8000125a:	4719                	li	a4,6
    8000125c:	6685                	lui	a3,0x1
    8000125e:	00101637          	lui	a2,0x101
    80001262:	85b2                	mv	a1,a2
    80001264:	8526                	mv	a0,s1
    80001266:	fa5ff0ef          	jal	8000120a <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    8000126a:	4719                	li	a4,6
    8000126c:	6685                	lui	a3,0x1
    8000126e:	10001637          	lui	a2,0x10001
    80001272:	85b2                	mv	a1,a2
    80001274:	8526                	mv	a0,s1
    80001276:	f95ff0ef          	jal	8000120a <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    8000127a:	4719                	li	a4,6
    8000127c:	040006b7          	lui	a3,0x4000
    80001280:	0c000637          	lui	a2,0xc000
    80001284:	85b2                	mv	a1,a2
    80001286:	8526                	mv	a0,s1
    80001288:	f83ff0ef          	jal	8000120a <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    8000128c:	4729                	li	a4,10
    8000128e:	80008697          	auipc	a3,0x80008
    80001292:	d7268693          	addi	a3,a3,-654 # 9000 <_entry-0x7fff7000>
    80001296:	4605                	li	a2,1
    80001298:	067e                	slli	a2,a2,0x1f
    8000129a:	85b2                	mv	a1,a2
    8000129c:	8526                	mv	a0,s1
    8000129e:	f6dff0ef          	jal	8000120a <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    800012a2:	4719                	li	a4,6
    800012a4:	00008697          	auipc	a3,0x8
    800012a8:	d5c68693          	addi	a3,a3,-676 # 80009000 <etext>
    800012ac:	47c5                	li	a5,17
    800012ae:	07ee                	slli	a5,a5,0x1b
    800012b0:	40d786b3          	sub	a3,a5,a3
    800012b4:	00008617          	auipc	a2,0x8
    800012b8:	d4c60613          	addi	a2,a2,-692 # 80009000 <etext>
    800012bc:	85b2                	mv	a1,a2
    800012be:	8526                	mv	a0,s1
    800012c0:	f4bff0ef          	jal	8000120a <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800012c4:	4729                	li	a4,10
    800012c6:	6685                	lui	a3,0x1
    800012c8:	00007617          	auipc	a2,0x7
    800012cc:	d3860613          	addi	a2,a2,-712 # 80008000 <_trampoline>
    800012d0:	040005b7          	lui	a1,0x4000
    800012d4:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800012d6:	05b2                	slli	a1,a1,0xc
    800012d8:	8526                	mv	a0,s1
    800012da:	f31ff0ef          	jal	8000120a <kvmmap>
  proc_mapstacks(kpgtbl);
    800012de:	8526                	mv	a0,s1
    800012e0:	5fe000ef          	jal	800018de <proc_mapstacks>
}
    800012e4:	8526                	mv	a0,s1
    800012e6:	60e2                	ld	ra,24(sp)
    800012e8:	6442                	ld	s0,16(sp)
    800012ea:	64a2                	ld	s1,8(sp)
    800012ec:	6105                	addi	sp,sp,32
    800012ee:	8082                	ret

00000000800012f0 <kvminit>:
{
    800012f0:	1141                	addi	sp,sp,-16
    800012f2:	e406                	sd	ra,8(sp)
    800012f4:	e022                	sd	s0,0(sp)
    800012f6:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800012f8:	f3bff0ef          	jal	80001232 <kvmmake>
    800012fc:	0000c797          	auipc	a5,0xc
    80001300:	bca7be23          	sd	a0,-1060(a5) # 8000ced8 <kernel_pagetable>
}
    80001304:	60a2                	ld	ra,8(sp)
    80001306:	6402                	ld	s0,0(sp)
    80001308:	0141                	addi	sp,sp,16
    8000130a:	8082                	ret

000000008000130c <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    8000130c:	1101                	addi	sp,sp,-32
    8000130e:	ec06                	sd	ra,24(sp)
    80001310:	e822                	sd	s0,16(sp)
    80001312:	e426                	sd	s1,8(sp)
    80001314:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    80001316:	85bff0ef          	jal	80000b70 <kalloc>
    8000131a:	84aa                	mv	s1,a0
  if (pagetable == 0)
    8000131c:	c509                	beqz	a0,80001326 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000131e:	6605                	lui	a2,0x1
    80001320:	4581                	li	a1,0
    80001322:	a7bff0ef          	jal	80000d9c <memset>
  return pagetable;
}
    80001326:	8526                	mv	a0,s1
    80001328:	60e2                	ld	ra,24(sp)
    8000132a:	6442                	ld	s0,16(sp)
    8000132c:	64a2                	ld	s1,8(sp)
    8000132e:	6105                	addi	sp,sp,32
    80001330:	8082                	ret

0000000080001332 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001332:	7139                	addi	sp,sp,-64
    80001334:	fc06                	sd	ra,56(sp)
    80001336:	f822                	sd	s0,48(sp)
    80001338:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    8000133a:	03459793          	slli	a5,a1,0x34
    8000133e:	e38d                	bnez	a5,80001360 <uvmunmap+0x2e>
    80001340:	f04a                	sd	s2,32(sp)
    80001342:	ec4e                	sd	s3,24(sp)
    80001344:	e852                	sd	s4,16(sp)
    80001346:	e456                	sd	s5,8(sp)
    80001348:	e05a                	sd	s6,0(sp)
    8000134a:	8a2a                	mv	s4,a0
    8000134c:	892e                	mv	s2,a1
    8000134e:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    80001350:	0632                	slli	a2,a2,0xc
    80001352:	00b609b3          	add	s3,a2,a1
    80001356:	6b05                	lui	s6,0x1
    80001358:	0535f963          	bgeu	a1,s3,800013aa <uvmunmap+0x78>
    8000135c:	f426                	sd	s1,40(sp)
    8000135e:	a015                	j	80001382 <uvmunmap+0x50>
    80001360:	f426                	sd	s1,40(sp)
    80001362:	f04a                	sd	s2,32(sp)
    80001364:	ec4e                	sd	s3,24(sp)
    80001366:	e852                	sd	s4,16(sp)
    80001368:	e456                	sd	s5,8(sp)
    8000136a:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    8000136c:	00008517          	auipc	a0,0x8
    80001370:	db450513          	addi	a0,a0,-588 # 80009120 <etext+0x120>
    80001374:	ce2ff0ef          	jal	80000856 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    80001378:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    8000137c:	995a                	add	s2,s2,s6
    8000137e:	03397563          	bgeu	s2,s3,800013a8 <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    80001382:	4601                	li	a2,0
    80001384:	85ca                	mv	a1,s2
    80001386:	8552                	mv	a0,s4
    80001388:	cf9ff0ef          	jal	80001080 <walk>
    8000138c:	84aa                	mv	s1,a0
    8000138e:	d57d                	beqz	a0,8000137c <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    80001390:	611c                	ld	a5,0(a0)
    80001392:	0017f713          	andi	a4,a5,1
    80001396:	d37d                	beqz	a4,8000137c <uvmunmap+0x4a>
    if (do_free) {
    80001398:	fe0a80e3          	beqz	s5,80001378 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    8000139c:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    8000139e:	00c79513          	slli	a0,a5,0xc
    800013a2:	ee6ff0ef          	jal	80000a88 <kfree>
    800013a6:	bfc9                	j	80001378 <uvmunmap+0x46>
    800013a8:	74a2                	ld	s1,40(sp)
    800013aa:	7902                	ld	s2,32(sp)
    800013ac:	69e2                	ld	s3,24(sp)
    800013ae:	6a42                	ld	s4,16(sp)
    800013b0:	6aa2                	ld	s5,8(sp)
    800013b2:	6b02                	ld	s6,0(sp)
  }
}
    800013b4:	70e2                	ld	ra,56(sp)
    800013b6:	7442                	ld	s0,48(sp)
    800013b8:	6121                	addi	sp,sp,64
    800013ba:	8082                	ret

00000000800013bc <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800013bc:	1101                	addi	sp,sp,-32
    800013be:	ec06                	sd	ra,24(sp)
    800013c0:	e822                	sd	s0,16(sp)
    800013c2:	e426                	sd	s1,8(sp)
    800013c4:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    800013c6:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    800013c8:	00b67d63          	bgeu	a2,a1,800013e2 <uvmdealloc+0x26>
    800013cc:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    800013ce:	6785                	lui	a5,0x1
    800013d0:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800013d2:	00f60733          	add	a4,a2,a5
    800013d6:	76fd                	lui	a3,0xfffff
    800013d8:	8f75                	and	a4,a4,a3
    800013da:	97ae                	add	a5,a5,a1
    800013dc:	8ff5                	and	a5,a5,a3
    800013de:	00f76863          	bltu	a4,a5,800013ee <uvmdealloc+0x32>
    /* MODULE 10: TLB Flush Counter */
    sfence_vma();
  }

  return newsz;
}
    800013e2:	8526                	mv	a0,s1
    800013e4:	60e2                	ld	ra,24(sp)
    800013e6:	6442                	ld	s0,16(sp)
    800013e8:	64a2                	ld	s1,8(sp)
    800013ea:	6105                	addi	sp,sp,32
    800013ec:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800013ee:	8f99                	sub	a5,a5,a4
    800013f0:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800013f2:	4685                	li	a3,1
    800013f4:	0007861b          	sext.w	a2,a5
    800013f8:	85ba                	mv	a1,a4
    800013fa:	f39ff0ef          	jal	80001332 <uvmunmap>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800013fe:	12000073          	sfence.vma
  __atomic_fetch_add(&tlb_vm_flushes, 1, __ATOMIC_RELAXED);
    80001402:	0000c797          	auipc	a5,0xc
    80001406:	ae678793          	addi	a5,a5,-1306 # 8000cee8 <tlb_vm_flushes>
    8000140a:	4705                	li	a4,1
    8000140c:	00e7b02f          	amoadd.d	zero,a4,(a5)
}
    80001410:	bfc9                	j	800013e2 <uvmdealloc+0x26>

0000000080001412 <uvmalloc>:
  if (newsz < oldsz)
    80001412:	0ab66163          	bltu	a2,a1,800014b4 <uvmalloc+0xa2>
{
    80001416:	715d                	addi	sp,sp,-80
    80001418:	e486                	sd	ra,72(sp)
    8000141a:	e0a2                	sd	s0,64(sp)
    8000141c:	f84a                	sd	s2,48(sp)
    8000141e:	f052                	sd	s4,32(sp)
    80001420:	ec56                	sd	s5,24(sp)
    80001422:	e45e                	sd	s7,8(sp)
    80001424:	0880                	addi	s0,sp,80
    80001426:	8aaa                	mv	s5,a0
    80001428:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    8000142a:	6785                	lui	a5,0x1
    8000142c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000142e:	95be                	add	a1,a1,a5
    80001430:	77fd                	lui	a5,0xfffff
    80001432:	00f5f933          	and	s2,a1,a5
    80001436:	8bca                	mv	s7,s2
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001438:	08c97063          	bgeu	s2,a2,800014b8 <uvmalloc+0xa6>
    8000143c:	fc26                	sd	s1,56(sp)
    8000143e:	f44e                	sd	s3,40(sp)
    80001440:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    80001442:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001444:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80001448:	f28ff0ef          	jal	80000b70 <kalloc>
    8000144c:	84aa                	mv	s1,a0
    if (mem == 0) {
    8000144e:	c50d                	beqz	a0,80001478 <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    80001450:	864e                	mv	a2,s3
    80001452:	4581                	li	a1,0
    80001454:	949ff0ef          	jal	80000d9c <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001458:	875a                	mv	a4,s6
    8000145a:	86a6                	mv	a3,s1
    8000145c:	864e                	mv	a2,s3
    8000145e:	85ca                	mv	a1,s2
    80001460:	8556                	mv	a0,s5
    80001462:	cf3ff0ef          	jal	80001154 <mappages>
    80001466:	e915                	bnez	a0,8000149a <uvmalloc+0x88>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001468:	994e                	add	s2,s2,s3
    8000146a:	fd496fe3          	bltu	s2,s4,80001448 <uvmalloc+0x36>
  return newsz;
    8000146e:	8552                	mv	a0,s4
    80001470:	74e2                	ld	s1,56(sp)
    80001472:	79a2                	ld	s3,40(sp)
    80001474:	6b42                	ld	s6,16(sp)
    80001476:	a811                	j	8000148a <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    80001478:	865e                	mv	a2,s7
    8000147a:	85ca                	mv	a1,s2
    8000147c:	8556                	mv	a0,s5
    8000147e:	f3fff0ef          	jal	800013bc <uvmdealloc>
      return 0;
    80001482:	4501                	li	a0,0
    80001484:	74e2                	ld	s1,56(sp)
    80001486:	79a2                	ld	s3,40(sp)
    80001488:	6b42                	ld	s6,16(sp)
}
    8000148a:	60a6                	ld	ra,72(sp)
    8000148c:	6406                	ld	s0,64(sp)
    8000148e:	7942                	ld	s2,48(sp)
    80001490:	7a02                	ld	s4,32(sp)
    80001492:	6ae2                	ld	s5,24(sp)
    80001494:	6ba2                	ld	s7,8(sp)
    80001496:	6161                	addi	sp,sp,80
    80001498:	8082                	ret
      kfree(mem);
    8000149a:	8526                	mv	a0,s1
    8000149c:	decff0ef          	jal	80000a88 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800014a0:	865e                	mv	a2,s7
    800014a2:	85ca                	mv	a1,s2
    800014a4:	8556                	mv	a0,s5
    800014a6:	f17ff0ef          	jal	800013bc <uvmdealloc>
      return 0;
    800014aa:	4501                	li	a0,0
    800014ac:	74e2                	ld	s1,56(sp)
    800014ae:	79a2                	ld	s3,40(sp)
    800014b0:	6b42                	ld	s6,16(sp)
    800014b2:	bfe1                	j	8000148a <uvmalloc+0x78>
    return oldsz;
    800014b4:	852e                	mv	a0,a1
}
    800014b6:	8082                	ret
  return newsz;
    800014b8:	8532                	mv	a0,a2
    800014ba:	bfc1                	j	8000148a <uvmalloc+0x78>

00000000800014bc <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800014bc:	7179                	addi	sp,sp,-48
    800014be:	f406                	sd	ra,40(sp)
    800014c0:	f022                	sd	s0,32(sp)
    800014c2:	ec26                	sd	s1,24(sp)
    800014c4:	e84a                	sd	s2,16(sp)
    800014c6:	e44e                	sd	s3,8(sp)
    800014c8:	1800                	addi	s0,sp,48
    800014ca:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    800014cc:	84aa                	mv	s1,a0
    800014ce:	6905                	lui	s2,0x1
    800014d0:	992a                	add	s2,s2,a0
    800014d2:	a811                	j	800014e6 <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if (pte & PTE_V) {
      panic("freewalk: leaf");
    800014d4:	00008517          	auipc	a0,0x8
    800014d8:	c6450513          	addi	a0,a0,-924 # 80009138 <etext+0x138>
    800014dc:	b7aff0ef          	jal	80000856 <panic>
  for (int i = 0; i < 512; i++) {
    800014e0:	04a1                	addi	s1,s1,8
    800014e2:	03248163          	beq	s1,s2,80001504 <freewalk+0x48>
    pte_t pte = pagetable[i];
    800014e6:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    800014e8:	0017f713          	andi	a4,a5,1
    800014ec:	db75                	beqz	a4,800014e0 <freewalk+0x24>
    800014ee:	00e7f713          	andi	a4,a5,14
    800014f2:	f36d                	bnez	a4,800014d4 <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    800014f4:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800014f6:	00c79513          	slli	a0,a5,0xc
    800014fa:	fc3ff0ef          	jal	800014bc <freewalk>
      pagetable[i] = 0;
    800014fe:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001502:	bff9                	j	800014e0 <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
    80001504:	854e                	mv	a0,s3
    80001506:	d82ff0ef          	jal	80000a88 <kfree>
}
    8000150a:	70a2                	ld	ra,40(sp)
    8000150c:	7402                	ld	s0,32(sp)
    8000150e:	64e2                	ld	s1,24(sp)
    80001510:	6942                	ld	s2,16(sp)
    80001512:	69a2                	ld	s3,8(sp)
    80001514:	6145                	addi	sp,sp,48
    80001516:	8082                	ret

0000000080001518 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001518:	1101                	addi	sp,sp,-32
    8000151a:	ec06                	sd	ra,24(sp)
    8000151c:	e822                	sd	s0,16(sp)
    8000151e:	e426                	sd	s1,8(sp)
    80001520:	1000                	addi	s0,sp,32
    80001522:	84aa                	mv	s1,a0
  if (sz > 0)
    80001524:	e989                	bnez	a1,80001536 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    80001526:	8526                	mv	a0,s1
    80001528:	f95ff0ef          	jal	800014bc <freewalk>
}
    8000152c:	60e2                	ld	ra,24(sp)
    8000152e:	6442                	ld	s0,16(sp)
    80001530:	64a2                	ld	s1,8(sp)
    80001532:	6105                	addi	sp,sp,32
    80001534:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    80001536:	6785                	lui	a5,0x1
    80001538:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000153a:	95be                	add	a1,a1,a5
    8000153c:	4685                	li	a3,1
    8000153e:	00c5d613          	srli	a2,a1,0xc
    80001542:	4581                	li	a1,0
    80001544:	defff0ef          	jal	80001332 <uvmunmap>
    80001548:	bff9                	j	80001526 <uvmfree+0xe>

000000008000154a <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    8000154a:	ca59                	beqz	a2,800015e0 <uvmcopy+0x96>
{
    8000154c:	715d                	addi	sp,sp,-80
    8000154e:	e486                	sd	ra,72(sp)
    80001550:	e0a2                	sd	s0,64(sp)
    80001552:	fc26                	sd	s1,56(sp)
    80001554:	f84a                	sd	s2,48(sp)
    80001556:	f44e                	sd	s3,40(sp)
    80001558:	f052                	sd	s4,32(sp)
    8000155a:	ec56                	sd	s5,24(sp)
    8000155c:	e85a                	sd	s6,16(sp)
    8000155e:	e45e                	sd	s7,8(sp)
    80001560:	0880                	addi	s0,sp,80
    80001562:	8b2a                	mv	s6,a0
    80001564:	8bae                	mv	s7,a1
    80001566:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    80001568:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    8000156a:	6a05                	lui	s4,0x1
    8000156c:	a021                	j	80001574 <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    8000156e:	94d2                	add	s1,s1,s4
    80001570:	0554fc63          	bgeu	s1,s5,800015c8 <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    80001574:	4601                	li	a2,0
    80001576:	85a6                	mv	a1,s1
    80001578:	855a                	mv	a0,s6
    8000157a:	b07ff0ef          	jal	80001080 <walk>
    8000157e:	d965                	beqz	a0,8000156e <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    80001580:	00053983          	ld	s3,0(a0)
    80001584:	0019f793          	andi	a5,s3,1
    80001588:	d3fd                	beqz	a5,8000156e <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    8000158a:	de6ff0ef          	jal	80000b70 <kalloc>
    8000158e:	892a                	mv	s2,a0
    80001590:	c11d                	beqz	a0,800015b6 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    80001592:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    80001596:	8652                	mv	a2,s4
    80001598:	05b2                	slli	a1,a1,0xc
    8000159a:	863ff0ef          	jal	80000dfc <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    8000159e:	3ff9f713          	andi	a4,s3,1023
    800015a2:	86ca                	mv	a3,s2
    800015a4:	8652                	mv	a2,s4
    800015a6:	85a6                	mv	a1,s1
    800015a8:	855e                	mv	a0,s7
    800015aa:	babff0ef          	jal	80001154 <mappages>
    800015ae:	d161                	beqz	a0,8000156e <uvmcopy+0x24>
      kfree(mem);
    800015b0:	854a                	mv	a0,s2
    800015b2:	cd6ff0ef          	jal	80000a88 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800015b6:	4685                	li	a3,1
    800015b8:	00c4d613          	srli	a2,s1,0xc
    800015bc:	4581                	li	a1,0
    800015be:	855e                	mv	a0,s7
    800015c0:	d73ff0ef          	jal	80001332 <uvmunmap>
  return -1;
    800015c4:	557d                	li	a0,-1
    800015c6:	a011                	j	800015ca <uvmcopy+0x80>
  return 0;
    800015c8:	4501                	li	a0,0
}
    800015ca:	60a6                	ld	ra,72(sp)
    800015cc:	6406                	ld	s0,64(sp)
    800015ce:	74e2                	ld	s1,56(sp)
    800015d0:	7942                	ld	s2,48(sp)
    800015d2:	79a2                	ld	s3,40(sp)
    800015d4:	7a02                	ld	s4,32(sp)
    800015d6:	6ae2                	ld	s5,24(sp)
    800015d8:	6b42                	ld	s6,16(sp)
    800015da:	6ba2                	ld	s7,8(sp)
    800015dc:	6161                	addi	sp,sp,80
    800015de:	8082                	ret
  return 0;
    800015e0:	4501                	li	a0,0
}
    800015e2:	8082                	ret

00000000800015e4 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800015e4:	1141                	addi	sp,sp,-16
    800015e6:	e406                	sd	ra,8(sp)
    800015e8:	e022                	sd	s0,0(sp)
    800015ea:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    800015ec:	4601                	li	a2,0
    800015ee:	a93ff0ef          	jal	80001080 <walk>
  if (pte == 0)
    800015f2:	c901                	beqz	a0,80001602 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800015f4:	611c                	ld	a5,0(a0)
    800015f6:	9bbd                	andi	a5,a5,-17
    800015f8:	e11c                	sd	a5,0(a0)
}
    800015fa:	60a2                	ld	ra,8(sp)
    800015fc:	6402                	ld	s0,0(sp)
    800015fe:	0141                	addi	sp,sp,16
    80001600:	8082                	ret
    panic("uvmclear");
    80001602:	00008517          	auipc	a0,0x8
    80001606:	b4650513          	addi	a0,a0,-1210 # 80009148 <etext+0x148>
    8000160a:	a4cff0ef          	jal	80000856 <panic>

000000008000160e <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    8000160e:	1141                	addi	sp,sp,-16
    80001610:	e406                	sd	ra,8(sp)
    80001612:	e022                	sd	s0,0(sp)
    80001614:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001616:	4601                	li	a2,0
    80001618:	a69ff0ef          	jal	80001080 <walk>
  if (pte == 0) {
    8000161c:	c119                	beqz	a0,80001622 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V) {
    8000161e:	6108                	ld	a0,0(a0)
    80001620:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80001622:	60a2                	ld	ra,8(sp)
    80001624:	6402                	ld	s0,0(sp)
    80001626:	0141                	addi	sp,sp,16
    80001628:	8082                	ret

000000008000162a <vmfault>:
{
    8000162a:	7179                	addi	sp,sp,-48
    8000162c:	f406                	sd	ra,40(sp)
    8000162e:	f022                	sd	s0,32(sp)
    80001630:	e052                	sd	s4,0(sp)
    80001632:	1800                	addi	s0,sp,48
    return 0;
    80001634:	4a01                	li	s4,0
  if (va >= psz)
    80001636:	00b66863          	bltu	a2,a1,80001646 <vmfault+0x1c>
}
    8000163a:	8552                	mv	a0,s4
    8000163c:	70a2                	ld	ra,40(sp)
    8000163e:	7402                	ld	s0,32(sp)
    80001640:	6a02                	ld	s4,0(sp)
    80001642:	6145                	addi	sp,sp,48
    80001644:	8082                	ret
    80001646:	ec26                	sd	s1,24(sp)
    80001648:	e44e                	sd	s3,8(sp)
    8000164a:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    8000164c:	77fd                	lui	a5,0xfffff
    8000164e:	00f679b3          	and	s3,a2,a5
  if (ismapped(pagetable, va)) {
    80001652:	85ce                	mv	a1,s3
    80001654:	fbbff0ef          	jal	8000160e <ismapped>
    return 0;
    80001658:	4a01                	li	s4,0
  if (ismapped(pagetable, va)) {
    8000165a:	c501                	beqz	a0,80001662 <vmfault+0x38>
    8000165c:	64e2                	ld	s1,24(sp)
    8000165e:	69a2                	ld	s3,8(sp)
    80001660:	bfe9                	j	8000163a <vmfault+0x10>
    80001662:	e84a                	sd	s2,16(sp)
  mem = (uint64)kalloc();
    80001664:	d0cff0ef          	jal	80000b70 <kalloc>
    80001668:	892a                	mv	s2,a0
  if (mem == 0)
    8000166a:	c915                	beqz	a0,8000169e <vmfault+0x74>
  mem = (uint64)kalloc();
    8000166c:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    8000166e:	6605                	lui	a2,0x1
    80001670:	4581                	li	a1,0
    80001672:	f2aff0ef          	jal	80000d9c <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    80001676:	4759                	li	a4,22
    80001678:	86ca                	mv	a3,s2
    8000167a:	6605                	lui	a2,0x1
    8000167c:	85ce                	mv	a1,s3
    8000167e:	8526                	mv	a0,s1
    80001680:	ad5ff0ef          	jal	80001154 <mappages>
    80001684:	e509                	bnez	a0,8000168e <vmfault+0x64>
    80001686:	64e2                	ld	s1,24(sp)
    80001688:	6942                	ld	s2,16(sp)
    8000168a:	69a2                	ld	s3,8(sp)
    8000168c:	b77d                	j	8000163a <vmfault+0x10>
    kfree((void *)mem);
    8000168e:	854a                	mv	a0,s2
    80001690:	bf8ff0ef          	jal	80000a88 <kfree>
    return 0;
    80001694:	4a01                	li	s4,0
    80001696:	64e2                	ld	s1,24(sp)
    80001698:	6942                	ld	s2,16(sp)
    8000169a:	69a2                	ld	s3,8(sp)
    8000169c:	bf79                	j	8000163a <vmfault+0x10>
    8000169e:	64e2                	ld	s1,24(sp)
    800016a0:	6942                	ld	s2,16(sp)
    800016a2:	69a2                	ld	s3,8(sp)
    800016a4:	bf59                	j	8000163a <vmfault+0x10>

00000000800016a6 <copyout>:
  while (len > 0) {
    800016a6:	cf49                	beqz	a4,80001740 <copyout+0x9a>
{
    800016a8:	7159                	addi	sp,sp,-112
    800016aa:	f486                	sd	ra,104(sp)
    800016ac:	f0a2                	sd	s0,96(sp)
    800016ae:	eca6                	sd	s1,88(sp)
    800016b0:	e8ca                	sd	s2,80(sp)
    800016b2:	e4ce                	sd	s3,72(sp)
    800016b4:	e0d2                	sd	s4,64(sp)
    800016b6:	fc56                	sd	s5,56(sp)
    800016b8:	f85a                	sd	s6,48(sp)
    800016ba:	f45e                	sd	s7,40(sp)
    800016bc:	f062                	sd	s8,32(sp)
    800016be:	ec66                	sd	s9,24(sp)
    800016c0:	e86a                	sd	s10,16(sp)
    800016c2:	e46e                	sd	s11,8(sp)
    800016c4:	1880                	addi	s0,sp,112
    800016c6:	8baa                	mv	s7,a0
    800016c8:	8dae                	mv	s11,a1
    800016ca:	8a32                	mv	s4,a2
    800016cc:	8b36                	mv	s6,a3
    800016ce:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    800016d0:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    800016d2:	5cfd                	li	s9,-1
    800016d4:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    800016d8:	6c05                	lui	s8,0x1
    800016da:	a005                	j	800016fa <copyout+0x54>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    800016dc:	409a0533          	sub	a0,s4,s1
    800016e0:	0009061b          	sext.w	a2,s2
    800016e4:	85da                	mv	a1,s6
    800016e6:	954e                	add	a0,a0,s3
    800016e8:	f14ff0ef          	jal	80000dfc <memmove>
    len -= n;
    800016ec:	412a8ab3          	sub	s5,s5,s2
    src += n;
    800016f0:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    800016f2:	01848a33          	add	s4,s1,s8
  while (len > 0) {
    800016f6:	040a8363          	beqz	s5,8000173c <copyout+0x96>
    va0 = PGROUNDDOWN(dstva);
    800016fa:	01aa74b3          	and	s1,s4,s10
    if (va0 >= MAXVA)
    800016fe:	049ce363          	bltu	s9,s1,80001744 <copyout+0x9e>
    pa0 = walkaddr(pagetable, va0);
    80001702:	85a6                	mv	a1,s1
    80001704:	855e                	mv	a0,s7
    80001706:	a15ff0ef          	jal	8000111a <walkaddr>
    8000170a:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    8000170c:	e909                	bnez	a0,8000171e <copyout+0x78>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    8000170e:	4681                	li	a3,0
    80001710:	8626                	mv	a2,s1
    80001712:	85ee                	mv	a1,s11
    80001714:	855e                	mv	a0,s7
    80001716:	f15ff0ef          	jal	8000162a <vmfault>
    8000171a:	89aa                	mv	s3,a0
    8000171c:	c521                	beqz	a0,80001764 <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    8000171e:	4601                	li	a2,0
    80001720:	85a6                	mv	a1,s1
    80001722:	855e                	mv	a0,s7
    80001724:	95dff0ef          	jal	80001080 <walk>
    if ((*pte & PTE_W) == 0)
    80001728:	611c                	ld	a5,0(a0)
    8000172a:	8b91                	andi	a5,a5,4
    8000172c:	cf95                	beqz	a5,80001768 <copyout+0xc2>
    n = PGSIZE - (dstva - va0);
    8000172e:	41448933          	sub	s2,s1,s4
    80001732:	9962                	add	s2,s2,s8
    if (n > len)
    80001734:	fb2af4e3          	bgeu	s5,s2,800016dc <copyout+0x36>
    80001738:	8956                	mv	s2,s5
    8000173a:	b74d                	j	800016dc <copyout+0x36>
  return 0;
    8000173c:	4501                	li	a0,0
    8000173e:	a021                	j	80001746 <copyout+0xa0>
    80001740:	4501                	li	a0,0
}
    80001742:	8082                	ret
      return -1;
    80001744:	557d                	li	a0,-1
}
    80001746:	70a6                	ld	ra,104(sp)
    80001748:	7406                	ld	s0,96(sp)
    8000174a:	64e6                	ld	s1,88(sp)
    8000174c:	6946                	ld	s2,80(sp)
    8000174e:	69a6                	ld	s3,72(sp)
    80001750:	6a06                	ld	s4,64(sp)
    80001752:	7ae2                	ld	s5,56(sp)
    80001754:	7b42                	ld	s6,48(sp)
    80001756:	7ba2                	ld	s7,40(sp)
    80001758:	7c02                	ld	s8,32(sp)
    8000175a:	6ce2                	ld	s9,24(sp)
    8000175c:	6d42                	ld	s10,16(sp)
    8000175e:	6da2                	ld	s11,8(sp)
    80001760:	6165                	addi	sp,sp,112
    80001762:	8082                	ret
        return -1;
    80001764:	557d                	li	a0,-1
    80001766:	b7c5                	j	80001746 <copyout+0xa0>
      return -1;
    80001768:	557d                	li	a0,-1
    8000176a:	bff1                	j	80001746 <copyout+0xa0>

000000008000176c <copyin>:
  while (len > 0) {
    8000176c:	cf41                	beqz	a4,80001804 <copyin+0x98>
{
    8000176e:	711d                	addi	sp,sp,-96
    80001770:	ec86                	sd	ra,88(sp)
    80001772:	e8a2                	sd	s0,80(sp)
    80001774:	e4a6                	sd	s1,72(sp)
    80001776:	e0ca                	sd	s2,64(sp)
    80001778:	fc4e                	sd	s3,56(sp)
    8000177a:	f852                	sd	s4,48(sp)
    8000177c:	f456                	sd	s5,40(sp)
    8000177e:	f05a                	sd	s6,32(sp)
    80001780:	ec5e                	sd	s7,24(sp)
    80001782:	e862                	sd	s8,16(sp)
    80001784:	e466                	sd	s9,8(sp)
    80001786:	e06a                	sd	s10,0(sp)
    80001788:	1080                	addi	s0,sp,96
    8000178a:	8baa                	mv	s7,a0
    8000178c:	8cae                	mv	s9,a1
    8000178e:	8ab2                	mv	s5,a2
    80001790:	8936                	mv	s2,a3
    80001792:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80001794:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001796:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    80001798:	6b05                	lui	s6,0x1
    8000179a:	a035                	j	800017c6 <copyin+0x5a>
    8000179c:	412984b3          	sub	s1,s3,s2
    800017a0:	94da                	add	s1,s1,s6
    if (n > len)
    800017a2:	009a7363          	bgeu	s4,s1,800017a8 <copyin+0x3c>
    800017a6:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800017a8:	413905b3          	sub	a1,s2,s3
    800017ac:	0004861b          	sext.w	a2,s1
    800017b0:	95aa                	add	a1,a1,a0
    800017b2:	8556                	mv	a0,s5
    800017b4:	e48ff0ef          	jal	80000dfc <memmove>
    len -= n;
    800017b8:	409a0a33          	sub	s4,s4,s1
    dst += n;
    800017bc:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    800017be:	01698933          	add	s2,s3,s6
  while (len > 0) {
    800017c2:	020a0263          	beqz	s4,800017e6 <copyin+0x7a>
    va0 = PGROUNDDOWN(srcva);
    800017c6:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    800017ca:	85ce                	mv	a1,s3
    800017cc:	855e                	mv	a0,s7
    800017ce:	94dff0ef          	jal	8000111a <walkaddr>
    if (pa0 == 0) {
    800017d2:	f569                	bnez	a0,8000179c <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800017d4:	86ea                	mv	a3,s10
    800017d6:	864e                	mv	a2,s3
    800017d8:	85e6                	mv	a1,s9
    800017da:	855e                	mv	a0,s7
    800017dc:	e4fff0ef          	jal	8000162a <vmfault>
    800017e0:	fd55                	bnez	a0,8000179c <copyin+0x30>
        return -1;
    800017e2:	557d                	li	a0,-1
    800017e4:	a011                	j	800017e8 <copyin+0x7c>
  return 0;
    800017e6:	4501                	li	a0,0
}
    800017e8:	60e6                	ld	ra,88(sp)
    800017ea:	6446                	ld	s0,80(sp)
    800017ec:	64a6                	ld	s1,72(sp)
    800017ee:	6906                	ld	s2,64(sp)
    800017f0:	79e2                	ld	s3,56(sp)
    800017f2:	7a42                	ld	s4,48(sp)
    800017f4:	7aa2                	ld	s5,40(sp)
    800017f6:	7b02                	ld	s6,32(sp)
    800017f8:	6be2                	ld	s7,24(sp)
    800017fa:	6c42                	ld	s8,16(sp)
    800017fc:	6ca2                	ld	s9,8(sp)
    800017fe:	6d02                	ld	s10,0(sp)
    80001800:	6125                	addi	sp,sp,96
    80001802:	8082                	ret
  return 0;
    80001804:	4501                	li	a0,0
}
    80001806:	8082                	ret

0000000080001808 <copyinstr>:
  while (got_null == 0 && max > 0) {
    80001808:	c769                	beqz	a4,800018d2 <copyinstr+0xca>
{
    8000180a:	711d                	addi	sp,sp,-96
    8000180c:	ec86                	sd	ra,88(sp)
    8000180e:	e8a2                	sd	s0,80(sp)
    80001810:	e4a6                	sd	s1,72(sp)
    80001812:	e0ca                	sd	s2,64(sp)
    80001814:	fc4e                	sd	s3,56(sp)
    80001816:	f852                	sd	s4,48(sp)
    80001818:	f456                	sd	s5,40(sp)
    8000181a:	f05a                	sd	s6,32(sp)
    8000181c:	ec5e                	sd	s7,24(sp)
    8000181e:	e862                	sd	s8,16(sp)
    80001820:	e466                	sd	s9,8(sp)
    80001822:	1080                	addi	s0,sp,96
    80001824:	8b2a                	mv	s6,a0
    80001826:	8c2e                	mv	s8,a1
    80001828:	89b2                	mv	s3,a2
    8000182a:	84b6                	mv	s1,a3
    8000182c:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    8000182e:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001830:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    80001832:	6a85                	lui	s5,0x1
    80001834:	a881                	j	80001884 <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001836:	86e6                	mv	a3,s9
    80001838:	864a                	mv	a2,s2
    8000183a:	85e2                	mv	a1,s8
    8000183c:	855a                	mv	a0,s6
    8000183e:	dedff0ef          	jal	8000162a <vmfault>
    80001842:	e921                	bnez	a0,80001892 <copyinstr+0x8a>
        return -1;
    80001844:	557d                	li	a0,-1
    80001846:	a801                	j	80001856 <copyinstr+0x4e>
        *dst = '\0';
    80001848:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffc9ae8>
        got_null = 1;
    8000184c:	4785                	li	a5,1
  if (got_null) {
    8000184e:	0017c793          	xori	a5,a5,1
    80001852:	40f0053b          	negw	a0,a5
}
    80001856:	60e6                	ld	ra,88(sp)
    80001858:	6446                	ld	s0,80(sp)
    8000185a:	64a6                	ld	s1,72(sp)
    8000185c:	6906                	ld	s2,64(sp)
    8000185e:	79e2                	ld	s3,56(sp)
    80001860:	7a42                	ld	s4,48(sp)
    80001862:	7aa2                	ld	s5,40(sp)
    80001864:	7b02                	ld	s6,32(sp)
    80001866:	6be2                	ld	s7,24(sp)
    80001868:	6c42                	ld	s8,16(sp)
    8000186a:	6ca2                	ld	s9,8(sp)
    8000186c:	6125                	addi	sp,sp,96
    8000186e:	8082                	ret
    80001870:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    80001874:	974e                	add	a4,a4,s3
      --max;
    80001876:	40b70a33          	sub	s4,a4,a1
    srcva = va0 + PGSIZE;
    8000187a:	015904b3          	add	s1,s2,s5
  while (got_null == 0 && max > 0) {
    8000187e:	04e58463          	beq	a1,a4,800018c6 <copyinstr+0xbe>
{
    80001882:	89be                	mv	s3,a5
    va0 = PGROUNDDOWN(srcva);
    80001884:	0174f933          	and	s2,s1,s7
    pa0 = walkaddr(pagetable, va0);
    80001888:	85ca                	mv	a1,s2
    8000188a:	855a                	mv	a0,s6
    8000188c:	88fff0ef          	jal	8000111a <walkaddr>
    if (pa0 == 0) {
    80001890:	d15d                	beqz	a0,80001836 <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    80001892:	40990633          	sub	a2,s2,s1
    80001896:	9656                	add	a2,a2,s5
    if (n > max)
    80001898:	00ca7363          	bgeu	s4,a2,8000189e <copyinstr+0x96>
    8000189c:	8652                	mv	a2,s4
    while (n > 0) {
    8000189e:	c615                	beqz	a2,800018ca <copyinstr+0xc2>
    char *p = (char *)(pa0 + (srcva - va0));
    800018a0:	412484b3          	sub	s1,s1,s2
    800018a4:	94aa                	add	s1,s1,a0
    800018a6:	87ce                	mv	a5,s3
      if (*p == '\0') {
    800018a8:	413484b3          	sub	s1,s1,s3
    while (n > 0) {
    800018ac:	964e                	add	a2,a2,s3
    800018ae:	85be                	mv	a1,a5
      if (*p == '\0') {
    800018b0:	00f48733          	add	a4,s1,a5
    800018b4:	00074683          	lbu	a3,0(a4)
    800018b8:	dac1                	beqz	a3,80001848 <copyinstr+0x40>
        *dst = *p;
    800018ba:	00d78023          	sb	a3,0(a5)
      dst++;
    800018be:	0785                	addi	a5,a5,1
    while (n > 0) {
    800018c0:	fec797e3          	bne	a5,a2,800018ae <copyinstr+0xa6>
    800018c4:	b775                	j	80001870 <copyinstr+0x68>
    800018c6:	4781                	li	a5,0
    800018c8:	b759                	j	8000184e <copyinstr+0x46>
    srcva = va0 + PGSIZE;
    800018ca:	6485                	lui	s1,0x1
    800018cc:	94ca                	add	s1,s1,s2
    800018ce:	87ce                	mv	a5,s3
    800018d0:	bf4d                	j	80001882 <copyinstr+0x7a>
  int got_null = 0;
    800018d2:	4781                	li	a5,0
  if (got_null) {
    800018d4:	0017c793          	xori	a5,a5,1
    800018d8:	40f0053b          	negw	a0,a5
}
    800018dc:	8082                	ret

00000000800018de <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800018de:	715d                	addi	sp,sp,-80
    800018e0:	e486                	sd	ra,72(sp)
    800018e2:	e0a2                	sd	s0,64(sp)
    800018e4:	fc26                	sd	s1,56(sp)
    800018e6:	f84a                	sd	s2,48(sp)
    800018e8:	f44e                	sd	s3,40(sp)
    800018ea:	f052                	sd	s4,32(sp)
    800018ec:	ec56                	sd	s5,24(sp)
    800018ee:	e85a                	sd	s6,16(sp)
    800018f0:	e45e                	sd	s7,8(sp)
    800018f2:	e062                	sd	s8,0(sp)
    800018f4:	0880                	addi	s0,sp,80
    800018f6:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    800018f8:	00014497          	auipc	s1,0x14
    800018fc:	c5048493          	addi	s1,s1,-944 # 80015548 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80001900:	8c26                	mv	s8,s1
    80001902:	eeeef7b7          	lui	a5,0xeeeef
    80001906:	eef78793          	addi	a5,a5,-273 # ffffffffeeeeeeef <end+0xffffffff6eeb99d7>
    8000190a:	02079993          	slli	s3,a5,0x20
    8000190e:	99be                	add	s3,s3,a5
    80001910:	04000937          	lui	s2,0x4000
    80001914:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001916:	0932                	slli	s2,s2,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001918:	4b99                	li	s7,6
    8000191a:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    8000191c:	0001ba97          	auipc	s5,0x1b
    80001920:	42ca8a93          	addi	s5,s5,1068 # 8001cd48 <tickslock>
    char *pa = kalloc();
    80001924:	a4cff0ef          	jal	80000b70 <kalloc>
    80001928:	862a                	mv	a2,a0
    if (pa == 0)
    8000192a:	c121                	beqz	a0,8000196a <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int)(p - proc));
    8000192c:	418485b3          	sub	a1,s1,s8
    80001930:	8595                	srai	a1,a1,0x5
    80001932:	033585b3          	mul	a1,a1,s3
    80001936:	05b6                	slli	a1,a1,0xd
    80001938:	6789                	lui	a5,0x2
    8000193a:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000193c:	875e                	mv	a4,s7
    8000193e:	86da                	mv	a3,s6
    80001940:	40b905b3          	sub	a1,s2,a1
    80001944:	8552                	mv	a0,s4
    80001946:	8c5ff0ef          	jal	8000120a <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000194a:	1e048493          	addi	s1,s1,480
    8000194e:	fd549be3          	bne	s1,s5,80001924 <proc_mapstacks+0x46>
  }
}
    80001952:	60a6                	ld	ra,72(sp)
    80001954:	6406                	ld	s0,64(sp)
    80001956:	74e2                	ld	s1,56(sp)
    80001958:	7942                	ld	s2,48(sp)
    8000195a:	79a2                	ld	s3,40(sp)
    8000195c:	7a02                	ld	s4,32(sp)
    8000195e:	6ae2                	ld	s5,24(sp)
    80001960:	6b42                	ld	s6,16(sp)
    80001962:	6ba2                	ld	s7,8(sp)
    80001964:	6c02                	ld	s8,0(sp)
    80001966:	6161                	addi	sp,sp,80
    80001968:	8082                	ret
      panic("kalloc");
    8000196a:	00007517          	auipc	a0,0x7
    8000196e:	7ee50513          	addi	a0,a0,2030 # 80009158 <etext+0x158>
    80001972:	ee5fe0ef          	jal	80000856 <panic>

0000000080001976 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001976:	7139                	addi	sp,sp,-64
    80001978:	fc06                	sd	ra,56(sp)
    8000197a:	f822                	sd	s0,48(sp)
    8000197c:	f426                	sd	s1,40(sp)
    8000197e:	f04a                	sd	s2,32(sp)
    80001980:	ec4e                	sd	s3,24(sp)
    80001982:	e852                	sd	s4,16(sp)
    80001984:	e456                	sd	s5,8(sp)
    80001986:	e05a                	sd	s6,0(sp)
    80001988:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    8000198a:	00007597          	auipc	a1,0x7
    8000198e:	7d658593          	addi	a1,a1,2006 # 80009160 <etext+0x160>
    80001992:	00013517          	auipc	a0,0x13
    80001996:	72650513          	addi	a0,a0,1830 # 800150b8 <pid_lock>
    8000199a:	a30ff0ef          	jal	80000bca <initlock>
  initlock(&wait_lock, "wait_lock");
    8000199e:	00007597          	auipc	a1,0x7
    800019a2:	7ca58593          	addi	a1,a1,1994 # 80009168 <etext+0x168>
    800019a6:	00013517          	auipc	a0,0x13
    800019aa:	75a50513          	addi	a0,a0,1882 # 80015100 <wait_lock>
    800019ae:	a1cff0ef          	jal	80000bca <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    800019b2:	00014497          	auipc	s1,0x14
    800019b6:	b9648493          	addi	s1,s1,-1130 # 80015548 <proc>
    initlock(&p->lock, "proc");
    800019ba:	00007b17          	auipc	s6,0x7
    800019be:	7beb0b13          	addi	s6,s6,1982 # 80009178 <etext+0x178>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    800019c2:	8aa6                	mv	s5,s1
    800019c4:	eeeef7b7          	lui	a5,0xeeeef
    800019c8:	eef78793          	addi	a5,a5,-273 # ffffffffeeeeeeef <end+0xffffffff6eeb99d7>
    800019cc:	02079993          	slli	s3,a5,0x20
    800019d0:	99be                	add	s3,s3,a5
    800019d2:	04000937          	lui	s2,0x4000
    800019d6:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    800019d8:	0932                	slli	s2,s2,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    800019da:	0001ba17          	auipc	s4,0x1b
    800019de:	36ea0a13          	addi	s4,s4,878 # 8001cd48 <tickslock>
    initlock(&p->lock, "proc");
    800019e2:	85da                	mv	a1,s6
    800019e4:	8526                	mv	a0,s1
    800019e6:	9e4ff0ef          	jal	80000bca <initlock>
    p->state = UNUSED;
    800019ea:	0404a423          	sw	zero,72(s1)
    p->kstack = KSTACK((int)(p - proc));
    800019ee:	415487b3          	sub	a5,s1,s5
    800019f2:	8795                	srai	a5,a5,0x5
    800019f4:	033787b3          	mul	a5,a5,s3
    800019f8:	07b6                	slli	a5,a5,0xd
    800019fa:	6709                	lui	a4,0x2
    800019fc:	9fb9                	addw	a5,a5,a4
    800019fe:	40f907b3          	sub	a5,s2,a5
    80001a02:	f8bc                	sd	a5,112(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    80001a04:	1e048493          	addi	s1,s1,480
    80001a08:	fd449de3          	bne	s1,s4,800019e2 <procinit+0x6c>
  }
}
    80001a0c:	70e2                	ld	ra,56(sp)
    80001a0e:	7442                	ld	s0,48(sp)
    80001a10:	74a2                	ld	s1,40(sp)
    80001a12:	7902                	ld	s2,32(sp)
    80001a14:	69e2                	ld	s3,24(sp)
    80001a16:	6a42                	ld	s4,16(sp)
    80001a18:	6aa2                	ld	s5,8(sp)
    80001a1a:	6b02                	ld	s6,0(sp)
    80001a1c:	6121                	addi	sp,sp,64
    80001a1e:	8082                	ret

0000000080001a20 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001a20:	1141                	addi	sp,sp,-16
    80001a22:	e406                	sd	ra,8(sp)
    80001a24:	e022                	sd	s0,0(sp)
    80001a26:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    80001a28:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001a2a:	2501                	sext.w	a0,a0
    80001a2c:	60a2                	ld	ra,8(sp)
    80001a2e:	6402                	ld	s0,0(sp)
    80001a30:	0141                	addi	sp,sp,16
    80001a32:	8082                	ret

0000000080001a34 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    80001a34:	1141                	addi	sp,sp,-16
    80001a36:	e406                	sd	ra,8(sp)
    80001a38:	e022                	sd	s0,0(sp)
    80001a3a:	0800                	addi	s0,sp,16
    80001a3c:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001a3e:	2781                	sext.w	a5,a5
    80001a40:	079e                	slli	a5,a5,0x7
  return c;
}
    80001a42:	00013517          	auipc	a0,0x13
    80001a46:	70650513          	addi	a0,a0,1798 # 80015148 <cpus>
    80001a4a:	953e                	add	a0,a0,a5
    80001a4c:	60a2                	ld	ra,8(sp)
    80001a4e:	6402                	ld	s0,0(sp)
    80001a50:	0141                	addi	sp,sp,16
    80001a52:	8082                	ret

0000000080001a54 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    80001a54:	1101                	addi	sp,sp,-32
    80001a56:	ec06                	sd	ra,24(sp)
    80001a58:	e822                	sd	s0,16(sp)
    80001a5a:	e426                	sd	s1,8(sp)
    80001a5c:	1000                	addi	s0,sp,32
  push_off();
    80001a5e:	9f0ff0ef          	jal	80000c4e <push_off>
    80001a62:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001a64:	2781                	sext.w	a5,a5
    80001a66:	079e                	slli	a5,a5,0x7
    80001a68:	00013717          	auipc	a4,0x13
    80001a6c:	65070713          	addi	a4,a4,1616 # 800150b8 <pid_lock>
    80001a70:	97ba                	add	a5,a5,a4
    80001a72:	6bdc                	ld	a5,144(a5)
    80001a74:	84be                	mv	s1,a5
  pop_off();
    80001a76:	a96ff0ef          	jal	80000d0c <pop_off>
  return p;
}
    80001a7a:	8526                	mv	a0,s1
    80001a7c:	60e2                	ld	ra,24(sp)
    80001a7e:	6442                	ld	s0,16(sp)
    80001a80:	64a2                	ld	s1,8(sp)
    80001a82:	6105                	addi	sp,sp,32
    80001a84:	8082                	ret

0000000080001a86 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001a86:	7179                	addi	sp,sp,-48
    80001a88:	f406                	sd	ra,40(sp)
    80001a8a:	f022                	sd	s0,32(sp)
    80001a8c:	ec26                	sd	s1,24(sp)
    80001a8e:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001a90:	fc5ff0ef          	jal	80001a54 <myproc>
    80001a94:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80001a96:	abeff0ef          	jal	80000d54 <release>

  if (first) {
    80001a9a:	0000b797          	auipc	a5,0xb
    80001a9e:	3f67a783          	lw	a5,1014(a5) # 8000ce90 <first.1>
    80001aa2:	cf85                	beqz	a5,80001ada <forkret+0x54>
    first = 0;
    80001aa4:	0000b797          	auipc	a5,0xb
    80001aa8:	3e07a623          	sw	zero,1004(a5) # 8000ce90 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001aac:	4505                	li	a0,1
    80001aae:	20e020ef          	jal	80003cbc <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    80001ab2:	00007797          	auipc	a5,0x7
    80001ab6:	6ce78793          	addi	a5,a5,1742 # 80009180 <etext+0x180>
    80001aba:	fcf43823          	sd	a5,-48(s0)
    80001abe:	fc043c23          	sd	zero,-40(s0)
    80001ac2:	fd040593          	addi	a1,s0,-48
    80001ac6:	853e                	mv	a0,a5
    80001ac8:	62a030ef          	jal	800050f2 <kexec>
    80001acc:	64dc                	ld	a5,136(s1)
    80001ace:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80001ad0:	64dc                	ld	a5,136(s1)
    80001ad2:	7bb8                	ld	a4,112(a5)
    80001ad4:	57fd                	li	a5,-1
    80001ad6:	02f70d63          	beq	a4,a5,80001b10 <forkret+0x8a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001ada:	533000ef          	jal	8000280c <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001ade:	60c8                	ld	a0,128(s1)
    80001ae0:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001ae2:	04000737          	lui	a4,0x4000
    80001ae6:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001ae8:	0732                	slli	a4,a4,0xc
    80001aea:	00006797          	auipc	a5,0x6
    80001aee:	5b278793          	addi	a5,a5,1458 # 8000809c <userret>
    80001af2:	00006697          	auipc	a3,0x6
    80001af6:	50e68693          	addi	a3,a3,1294 # 80008000 <_trampoline>
    80001afa:	8f95                	sub	a5,a5,a3
    80001afc:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001afe:	577d                	li	a4,-1
    80001b00:	177e                	slli	a4,a4,0x3f
    80001b02:	8d59                	or	a0,a0,a4
    80001b04:	9782                	jalr	a5
}
    80001b06:	70a2                	ld	ra,40(sp)
    80001b08:	7402                	ld	s0,32(sp)
    80001b0a:	64e2                	ld	s1,24(sp)
    80001b0c:	6145                	addi	sp,sp,48
    80001b0e:	8082                	ret
      panic("exec");
    80001b10:	00007517          	auipc	a0,0x7
    80001b14:	67850513          	addi	a0,a0,1656 # 80009188 <etext+0x188>
    80001b18:	d3ffe0ef          	jal	80000856 <panic>

0000000080001b1c <allocpid>:
{
    80001b1c:	1101                	addi	sp,sp,-32
    80001b1e:	ec06                	sd	ra,24(sp)
    80001b20:	e822                	sd	s0,16(sp)
    80001b22:	e426                	sd	s1,8(sp)
    80001b24:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001b26:	00013517          	auipc	a0,0x13
    80001b2a:	59250513          	addi	a0,a0,1426 # 800150b8 <pid_lock>
    80001b2e:	95aff0ef          	jal	80000c88 <acquire>
  pid = nextpid;
    80001b32:	0000b797          	auipc	a5,0xb
    80001b36:	36278793          	addi	a5,a5,866 # 8000ce94 <nextpid>
    80001b3a:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001b3c:	0014871b          	addiw	a4,s1,1
    80001b40:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001b42:	00013517          	auipc	a0,0x13
    80001b46:	57650513          	addi	a0,a0,1398 # 800150b8 <pid_lock>
    80001b4a:	a0aff0ef          	jal	80000d54 <release>
}
    80001b4e:	8526                	mv	a0,s1
    80001b50:	60e2                	ld	ra,24(sp)
    80001b52:	6442                	ld	s0,16(sp)
    80001b54:	64a2                	ld	s1,8(sp)
    80001b56:	6105                	addi	sp,sp,32
    80001b58:	8082                	ret

0000000080001b5a <proc_pagetable>:
{
    80001b5a:	1101                	addi	sp,sp,-32
    80001b5c:	ec06                	sd	ra,24(sp)
    80001b5e:	e822                	sd	s0,16(sp)
    80001b60:	e426                	sd	s1,8(sp)
    80001b62:	e04a                	sd	s2,0(sp)
    80001b64:	1000                	addi	s0,sp,32
    80001b66:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001b68:	fa4ff0ef          	jal	8000130c <uvmcreate>
    80001b6c:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001b6e:	cd05                	beqz	a0,80001ba6 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001b70:	4729                	li	a4,10
    80001b72:	00006697          	auipc	a3,0x6
    80001b76:	48e68693          	addi	a3,a3,1166 # 80008000 <_trampoline>
    80001b7a:	6605                	lui	a2,0x1
    80001b7c:	040005b7          	lui	a1,0x4000
    80001b80:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b82:	05b2                	slli	a1,a1,0xc
    80001b84:	dd0ff0ef          	jal	80001154 <mappages>
    80001b88:	02054663          	bltz	a0,80001bb4 <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001b8c:	4719                	li	a4,6
    80001b8e:	08893683          	ld	a3,136(s2)
    80001b92:	6605                	lui	a2,0x1
    80001b94:	020005b7          	lui	a1,0x2000
    80001b98:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b9a:	05b6                	slli	a1,a1,0xd
    80001b9c:	8526                	mv	a0,s1
    80001b9e:	db6ff0ef          	jal	80001154 <mappages>
    80001ba2:	00054f63          	bltz	a0,80001bc0 <proc_pagetable+0x66>
}
    80001ba6:	8526                	mv	a0,s1
    80001ba8:	60e2                	ld	ra,24(sp)
    80001baa:	6442                	ld	s0,16(sp)
    80001bac:	64a2                	ld	s1,8(sp)
    80001bae:	6902                	ld	s2,0(sp)
    80001bb0:	6105                	addi	sp,sp,32
    80001bb2:	8082                	ret
    uvmfree(pagetable, 0);
    80001bb4:	4581                	li	a1,0
    80001bb6:	8526                	mv	a0,s1
    80001bb8:	961ff0ef          	jal	80001518 <uvmfree>
    return 0;
    80001bbc:	4481                	li	s1,0
    80001bbe:	b7e5                	j	80001ba6 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001bc0:	4681                	li	a3,0
    80001bc2:	4605                	li	a2,1
    80001bc4:	040005b7          	lui	a1,0x4000
    80001bc8:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001bca:	05b2                	slli	a1,a1,0xc
    80001bcc:	8526                	mv	a0,s1
    80001bce:	f64ff0ef          	jal	80001332 <uvmunmap>
    uvmfree(pagetable, 0);
    80001bd2:	4581                	li	a1,0
    80001bd4:	8526                	mv	a0,s1
    80001bd6:	943ff0ef          	jal	80001518 <uvmfree>
    return 0;
    80001bda:	4481                	li	s1,0
    80001bdc:	b7e9                	j	80001ba6 <proc_pagetable+0x4c>

0000000080001bde <proc_freepagetable>:
{
    80001bde:	1101                	addi	sp,sp,-32
    80001be0:	ec06                	sd	ra,24(sp)
    80001be2:	e822                	sd	s0,16(sp)
    80001be4:	e426                	sd	s1,8(sp)
    80001be6:	e04a                	sd	s2,0(sp)
    80001be8:	1000                	addi	s0,sp,32
    80001bea:	84aa                	mv	s1,a0
    80001bec:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001bee:	4681                	li	a3,0
    80001bf0:	4605                	li	a2,1
    80001bf2:	040005b7          	lui	a1,0x4000
    80001bf6:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001bf8:	05b2                	slli	a1,a1,0xc
    80001bfa:	f38ff0ef          	jal	80001332 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001bfe:	4681                	li	a3,0
    80001c00:	4605                	li	a2,1
    80001c02:	020005b7          	lui	a1,0x2000
    80001c06:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001c08:	05b6                	slli	a1,a1,0xd
    80001c0a:	8526                	mv	a0,s1
    80001c0c:	f26ff0ef          	jal	80001332 <uvmunmap>
  uvmfree(pagetable, sz);
    80001c10:	85ca                	mv	a1,s2
    80001c12:	8526                	mv	a0,s1
    80001c14:	905ff0ef          	jal	80001518 <uvmfree>
}
    80001c18:	60e2                	ld	ra,24(sp)
    80001c1a:	6442                	ld	s0,16(sp)
    80001c1c:	64a2                	ld	s1,8(sp)
    80001c1e:	6902                	ld	s2,0(sp)
    80001c20:	6105                	addi	sp,sp,32
    80001c22:	8082                	ret

0000000080001c24 <freeproc>:
{
    80001c24:	1101                	addi	sp,sp,-32
    80001c26:	ec06                	sd	ra,24(sp)
    80001c28:	e822                	sd	s0,16(sp)
    80001c2a:	e426                	sd	s1,8(sp)
    80001c2c:	1000                	addi	s0,sp,32
    80001c2e:	84aa                	mv	s1,a0
  kshm_exit(p);
    80001c30:	737040ef          	jal	80006b66 <kshm_exit>
  if (p->trapframe)
    80001c34:	64c8                	ld	a0,136(s1)
    80001c36:	c119                	beqz	a0,80001c3c <freeproc+0x18>
    kfree((void *)p->trapframe);
    80001c38:	e51fe0ef          	jal	80000a88 <kfree>
  p->trapframe = 0;
    80001c3c:	0804b423          	sd	zero,136(s1)
  if (p->pagetable)
    80001c40:	60c8                	ld	a0,128(s1)
    80001c42:	c501                	beqz	a0,80001c4a <freeproc+0x26>
    proc_freepagetable(p->pagetable, p->sz);
    80001c44:	7cac                	ld	a1,120(s1)
    80001c46:	f99ff0ef          	jal	80001bde <proc_freepagetable>
  p->pagetable = 0;
    80001c4a:	0804b023          	sd	zero,128(s1)
  p->sz = 0;
    80001c4e:	0604bc23          	sd	zero,120(s1)
  p->pid = 0;
    80001c52:	0604a223          	sw	zero,100(s1)
  p->name[0] = 0;
    80001c56:	18048423          	sb	zero,392(s1)
  p->chan = 0;
    80001c5a:	0404b823          	sd	zero,80(s1)
  p->killed = 0;
    80001c5e:	0404ac23          	sw	zero,88(s1)
  p->paused = 0;
    80001c62:	0404ae23          	sw	zero,92(s1)
  p->xstate = 0;
    80001c66:	0604a023          	sw	zero,96(s1)
  p->state = UNUSED;
    80001c6a:	0404a423          	sw	zero,72(s1)
}
    80001c6e:	60e2                	ld	ra,24(sp)
    80001c70:	6442                	ld	s0,16(sp)
    80001c72:	64a2                	ld	s1,8(sp)
    80001c74:	6105                	addi	sp,sp,32
    80001c76:	8082                	ret

0000000080001c78 <allocproc>:
{
    80001c78:	1101                	addi	sp,sp,-32
    80001c7a:	ec06                	sd	ra,24(sp)
    80001c7c:	e822                	sd	s0,16(sp)
    80001c7e:	e426                	sd	s1,8(sp)
    80001c80:	e04a                	sd	s2,0(sp)
    80001c82:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001c84:	00014497          	auipc	s1,0x14
    80001c88:	8c448493          	addi	s1,s1,-1852 # 80015548 <proc>
    80001c8c:	0001b917          	auipc	s2,0x1b
    80001c90:	0bc90913          	addi	s2,s2,188 # 8001cd48 <tickslock>
    acquire(&p->lock);
    80001c94:	8526                	mv	a0,s1
    80001c96:	ff3fe0ef          	jal	80000c88 <acquire>
    if (p->state == UNUSED) {
    80001c9a:	44bc                	lw	a5,72(s1)
    80001c9c:	cb91                	beqz	a5,80001cb0 <allocproc+0x38>
      release(&p->lock);
    80001c9e:	8526                	mv	a0,s1
    80001ca0:	8b4ff0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001ca4:	1e048493          	addi	s1,s1,480
    80001ca8:	ff2496e3          	bne	s1,s2,80001c94 <allocproc+0x1c>
  return 0;
    80001cac:	4481                	li	s1,0
    80001cae:	a0b5                	j	80001d1a <allocproc+0xa2>
  p->pid = allocpid();
    80001cb0:	e6dff0ef          	jal	80001b1c <allocpid>
    80001cb4:	d0e8                	sw	a0,100(s1)
  p->state = USED;
    80001cb6:	4785                	li	a5,1
    80001cb8:	c4bc                	sw	a5,72(s1)
  p->paused = 0;
    80001cba:	0404ae23          	sw	zero,92(s1)
  p->uid = 0; // Default root identity
    80001cbe:	1c04ac23          	sw	zero,472(s1)
    p->shm[i].shmid = -1;
    80001cc2:	57fd                	li	a5,-1
    80001cc4:	18f4ac23          	sw	a5,408(s1)
    p->shm[i].va = 0;
    80001cc8:	1a04b023          	sd	zero,416(s1)
    p->shm[i].shmid = -1;
    80001ccc:	1af4a423          	sw	a5,424(s1)
    p->shm[i].va = 0;
    80001cd0:	1a04b823          	sd	zero,432(s1)
    p->shm[i].shmid = -1;
    80001cd4:	1af4ac23          	sw	a5,440(s1)
    p->shm[i].va = 0;
    80001cd8:	1c04b023          	sd	zero,448(s1)
    p->shm[i].shmid = -1;
    80001cdc:	1cf4a423          	sw	a5,456(s1)
    p->shm[i].va = 0;
    80001ce0:	1c04b823          	sd	zero,464(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001ce4:	e8dfe0ef          	jal	80000b70 <kalloc>
    80001ce8:	892a                	mv	s2,a0
    80001cea:	e4c8                	sd	a0,136(s1)
    80001cec:	cd15                	beqz	a0,80001d28 <allocproc+0xb0>
  p->pagetable = proc_pagetable(p);
    80001cee:	8526                	mv	a0,s1
    80001cf0:	e6bff0ef          	jal	80001b5a <proc_pagetable>
    80001cf4:	892a                	mv	s2,a0
    80001cf6:	e0c8                	sd	a0,128(s1)
  if (p->pagetable == 0) {
    80001cf8:	c121                	beqz	a0,80001d38 <allocproc+0xc0>
  memset(&p->context, 0, sizeof(p->context));
    80001cfa:	07000613          	li	a2,112
    80001cfe:	4581                	li	a1,0
    80001d00:	09048513          	addi	a0,s1,144
    80001d04:	898ff0ef          	jal	80000d9c <memset>
  p->context.ra = (uint64)forkret;
    80001d08:	00000797          	auipc	a5,0x0
    80001d0c:	d7e78793          	addi	a5,a5,-642 # 80001a86 <forkret>
    80001d10:	e8dc                	sd	a5,144(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001d12:	78bc                	ld	a5,112(s1)
    80001d14:	6705                	lui	a4,0x1
    80001d16:	97ba                	add	a5,a5,a4
    80001d18:	ecdc                	sd	a5,152(s1)
}
    80001d1a:	8526                	mv	a0,s1
    80001d1c:	60e2                	ld	ra,24(sp)
    80001d1e:	6442                	ld	s0,16(sp)
    80001d20:	64a2                	ld	s1,8(sp)
    80001d22:	6902                	ld	s2,0(sp)
    80001d24:	6105                	addi	sp,sp,32
    80001d26:	8082                	ret
    freeproc(p);
    80001d28:	8526                	mv	a0,s1
    80001d2a:	efbff0ef          	jal	80001c24 <freeproc>
    release(&p->lock);
    80001d2e:	8526                	mv	a0,s1
    80001d30:	824ff0ef          	jal	80000d54 <release>
    return 0;
    80001d34:	84ca                	mv	s1,s2
    80001d36:	b7d5                	j	80001d1a <allocproc+0xa2>
    freeproc(p);
    80001d38:	8526                	mv	a0,s1
    80001d3a:	eebff0ef          	jal	80001c24 <freeproc>
    release(&p->lock);
    80001d3e:	8526                	mv	a0,s1
    80001d40:	814ff0ef          	jal	80000d54 <release>
    return 0;
    80001d44:	84ca                	mv	s1,s2
    80001d46:	bfd1                	j	80001d1a <allocproc+0xa2>

0000000080001d48 <userinit>:
{
    80001d48:	1101                	addi	sp,sp,-32
    80001d4a:	ec06                	sd	ra,24(sp)
    80001d4c:	e822                	sd	s0,16(sp)
    80001d4e:	e426                	sd	s1,8(sp)
    80001d50:	1000                	addi	s0,sp,32
  p = allocproc();
    80001d52:	f27ff0ef          	jal	80001c78 <allocproc>
    80001d56:	84aa                	mv	s1,a0
  initproc = p;
    80001d58:	0000b797          	auipc	a5,0xb
    80001d5c:	18a7bc23          	sd	a0,408(a5) # 8000cef0 <initproc>
  p->cwd = namei("/");
    80001d60:	00007517          	auipc	a0,0x7
    80001d64:	43050513          	addi	a0,a0,1072 # 80009190 <etext+0x190>
    80001d68:	4b8020ef          	jal	80004220 <namei>
    80001d6c:	18a4b023          	sd	a0,384(s1)
  p->state = RUNNABLE;
    80001d70:	478d                	li	a5,3
    80001d72:	c4bc                	sw	a5,72(s1)
  release(&p->lock);
    80001d74:	8526                	mv	a0,s1
    80001d76:	fdffe0ef          	jal	80000d54 <release>
}
    80001d7a:	60e2                	ld	ra,24(sp)
    80001d7c:	6442                	ld	s0,16(sp)
    80001d7e:	64a2                	ld	s1,8(sp)
    80001d80:	6105                	addi	sp,sp,32
    80001d82:	8082                	ret

0000000080001d84 <growproc>:
{
    80001d84:	1101                	addi	sp,sp,-32
    80001d86:	ec06                	sd	ra,24(sp)
    80001d88:	e822                	sd	s0,16(sp)
    80001d8a:	e426                	sd	s1,8(sp)
    80001d8c:	e04a                	sd	s2,0(sp)
    80001d8e:	1000                	addi	s0,sp,32
    80001d90:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001d92:	cc3ff0ef          	jal	80001a54 <myproc>
    80001d96:	892a                	mv	s2,a0
  sz = p->sz;
    80001d98:	7d2c                	ld	a1,120(a0)
  if (n > 0) {
    80001d9a:	02905963          	blez	s1,80001dcc <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001d9e:	00b48633          	add	a2,s1,a1
    80001da2:	020007b7          	lui	a5,0x2000
    80001da6:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001da8:	07b6                	slli	a5,a5,0xd
    80001daa:	02c7ea63          	bltu	a5,a2,80001dde <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001dae:	4691                	li	a3,4
    80001db0:	6148                	ld	a0,128(a0)
    80001db2:	e60ff0ef          	jal	80001412 <uvmalloc>
    80001db6:	85aa                	mv	a1,a0
    80001db8:	c50d                	beqz	a0,80001de2 <growproc+0x5e>
  p->sz = sz;
    80001dba:	06b93c23          	sd	a1,120(s2)
  return 0;
    80001dbe:	4501                	li	a0,0
}
    80001dc0:	60e2                	ld	ra,24(sp)
    80001dc2:	6442                	ld	s0,16(sp)
    80001dc4:	64a2                	ld	s1,8(sp)
    80001dc6:	6902                	ld	s2,0(sp)
    80001dc8:	6105                	addi	sp,sp,32
    80001dca:	8082                	ret
  } else if (n < 0) {
    80001dcc:	fe04d7e3          	bgez	s1,80001dba <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001dd0:	00b48633          	add	a2,s1,a1
    80001dd4:	6148                	ld	a0,128(a0)
    80001dd6:	de6ff0ef          	jal	800013bc <uvmdealloc>
    80001dda:	85aa                	mv	a1,a0
    80001ddc:	bff9                	j	80001dba <growproc+0x36>
      return -1;
    80001dde:	557d                	li	a0,-1
    80001de0:	b7c5                	j	80001dc0 <growproc+0x3c>
      return -1;
    80001de2:	557d                	li	a0,-1
    80001de4:	bff1                	j	80001dc0 <growproc+0x3c>

0000000080001de6 <kfork>:
{
    80001de6:	7139                	addi	sp,sp,-64
    80001de8:	fc06                	sd	ra,56(sp)
    80001dea:	f822                	sd	s0,48(sp)
    80001dec:	f426                	sd	s1,40(sp)
    80001dee:	e456                	sd	s5,8(sp)
    80001df0:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001df2:	c63ff0ef          	jal	80001a54 <myproc>
    80001df6:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001df8:	e81ff0ef          	jal	80001c78 <allocproc>
    80001dfc:	0e050e63          	beqz	a0,80001ef8 <kfork+0x112>
    80001e00:	ec4e                	sd	s3,24(sp)
    80001e02:	89aa                	mv	s3,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001e04:	078ab603          	ld	a2,120(s5)
    80001e08:	614c                	ld	a1,128(a0)
    80001e0a:	080ab503          	ld	a0,128(s5)
    80001e0e:	f3cff0ef          	jal	8000154a <uvmcopy>
    80001e12:	04054863          	bltz	a0,80001e62 <kfork+0x7c>
    80001e16:	f04a                	sd	s2,32(sp)
    80001e18:	e852                	sd	s4,16(sp)
  np->sz = p->sz;
    80001e1a:	078ab783          	ld	a5,120(s5)
    80001e1e:	06f9bc23          	sd	a5,120(s3) # 1078 <_entry-0x7fffef88>
  *(np->trapframe) = *(p->trapframe);
    80001e22:	088ab683          	ld	a3,136(s5)
    80001e26:	87b6                	mv	a5,a3
    80001e28:	0889b703          	ld	a4,136(s3)
    80001e2c:	12068693          	addi	a3,a3,288
    80001e30:	6388                	ld	a0,0(a5)
    80001e32:	678c                	ld	a1,8(a5)
    80001e34:	6b90                	ld	a2,16(a5)
    80001e36:	e308                	sd	a0,0(a4)
    80001e38:	e70c                	sd	a1,8(a4)
    80001e3a:	eb10                	sd	a2,16(a4)
    80001e3c:	6f90                	ld	a2,24(a5)
    80001e3e:	ef10                	sd	a2,24(a4)
    80001e40:	02078793          	addi	a5,a5,32
    80001e44:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001e48:	fed794e3          	bne	a5,a3,80001e30 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001e4c:	0889b783          	ld	a5,136(s3)
    80001e50:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001e54:	100a8493          	addi	s1,s5,256
    80001e58:	10098913          	addi	s2,s3,256
    80001e5c:	180a8a13          	addi	s4,s5,384
    80001e60:	a831                	j	80001e7c <kfork+0x96>
    freeproc(np);
    80001e62:	854e                	mv	a0,s3
    80001e64:	dc1ff0ef          	jal	80001c24 <freeproc>
    release(&np->lock);
    80001e68:	854e                	mv	a0,s3
    80001e6a:	eebfe0ef          	jal	80000d54 <release>
    return -1;
    80001e6e:	54fd                	li	s1,-1
    80001e70:	69e2                	ld	s3,24(sp)
    80001e72:	a8a5                	j	80001eea <kfork+0x104>
  for (i = 0; i < NOFILE; i++)
    80001e74:	04a1                	addi	s1,s1,8
    80001e76:	0921                	addi	s2,s2,8
    80001e78:	01448963          	beq	s1,s4,80001e8a <kfork+0xa4>
    if (p->ofile[i])
    80001e7c:	6088                	ld	a0,0(s1)
    80001e7e:	d97d                	beqz	a0,80001e74 <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001e80:	275020ef          	jal	800048f4 <filedup>
    80001e84:	00a93023          	sd	a0,0(s2)
    80001e88:	b7f5                	j	80001e74 <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001e8a:	180ab503          	ld	a0,384(s5)
    80001e8e:	23d010ef          	jal	800038ca <idup>
    80001e92:	18a9b023          	sd	a0,384(s3)
  np->uid = p->uid; // Child inherits parent's UID across fork()
    80001e96:	1d8aa783          	lw	a5,472(s5)
    80001e9a:	1cf9ac23          	sw	a5,472(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001e9e:	4641                	li	a2,16
    80001ea0:	188a8593          	addi	a1,s5,392
    80001ea4:	18898513          	addi	a0,s3,392
    80001ea8:	848ff0ef          	jal	80000ef0 <safestrcpy>
  pid = np->pid;
    80001eac:	0649a483          	lw	s1,100(s3)
  release(&np->lock);
    80001eb0:	854e                	mv	a0,s3
    80001eb2:	ea3fe0ef          	jal	80000d54 <release>
  acquire(&wait_lock);
    80001eb6:	00013517          	auipc	a0,0x13
    80001eba:	24a50513          	addi	a0,a0,586 # 80015100 <wait_lock>
    80001ebe:	dcbfe0ef          	jal	80000c88 <acquire>
  np->parent = p;
    80001ec2:	0759b423          	sd	s5,104(s3)
  release(&wait_lock);
    80001ec6:	00013517          	auipc	a0,0x13
    80001eca:	23a50513          	addi	a0,a0,570 # 80015100 <wait_lock>
    80001ece:	e87fe0ef          	jal	80000d54 <release>
  acquire(&np->lock);
    80001ed2:	854e                	mv	a0,s3
    80001ed4:	db5fe0ef          	jal	80000c88 <acquire>
  np->state = RUNNABLE;
    80001ed8:	478d                	li	a5,3
    80001eda:	04f9a423          	sw	a5,72(s3)
  release(&np->lock);
    80001ede:	854e                	mv	a0,s3
    80001ee0:	e75fe0ef          	jal	80000d54 <release>
  return pid;
    80001ee4:	7902                	ld	s2,32(sp)
    80001ee6:	69e2                	ld	s3,24(sp)
    80001ee8:	6a42                	ld	s4,16(sp)
}
    80001eea:	8526                	mv	a0,s1
    80001eec:	70e2                	ld	ra,56(sp)
    80001eee:	7442                	ld	s0,48(sp)
    80001ef0:	74a2                	ld	s1,40(sp)
    80001ef2:	6aa2                	ld	s5,8(sp)
    80001ef4:	6121                	addi	sp,sp,64
    80001ef6:	8082                	ret
    return -1;
    80001ef8:	54fd                	li	s1,-1
    80001efa:	bfc5                	j	80001eea <kfork+0x104>

0000000080001efc <scheduler>:
{
    80001efc:	711d                	addi	sp,sp,-96
    80001efe:	ec86                	sd	ra,88(sp)
    80001f00:	e8a2                	sd	s0,80(sp)
    80001f02:	e4a6                	sd	s1,72(sp)
    80001f04:	e0ca                	sd	s2,64(sp)
    80001f06:	fc4e                	sd	s3,56(sp)
    80001f08:	f852                	sd	s4,48(sp)
    80001f0a:	f456                	sd	s5,40(sp)
    80001f0c:	f05a                	sd	s6,32(sp)
    80001f0e:	ec5e                	sd	s7,24(sp)
    80001f10:	e862                	sd	s8,16(sp)
    80001f12:	e466                	sd	s9,8(sp)
    80001f14:	1080                	addi	s0,sp,96
    80001f16:	8792                	mv	a5,tp
  int id = r_tp();
    80001f18:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001f1a:	00779a93          	slli	s5,a5,0x7
    80001f1e:	00013717          	auipc	a4,0x13
    80001f22:	19a70713          	addi	a4,a4,410 # 800150b8 <pid_lock>
    80001f26:	9756                	add	a4,a4,s5
    80001f28:	08073823          	sd	zero,144(a4)
        swtch(&c->context, &p->context);
    80001f2c:	00013717          	auipc	a4,0x13
    80001f30:	22470713          	addi	a4,a4,548 # 80015150 <cpus+0x8>
    80001f34:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001f36:	4c11                	li	s8,4
        c->proc = p;
    80001f38:	00013b17          	auipc	s6,0x13
    80001f3c:	180b0b13          	addi	s6,s6,384 # 800150b8 <pid_lock>
    80001f40:	079e                	slli	a5,a5,0x7
    80001f42:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001f46:	4b85                	li	s7,1
    80001f48:	a0a9                	j	80001f92 <scheduler+0x96>
      release(&p->lock);
    80001f4a:	8526                	mv	a0,s1
    80001f4c:	e09fe0ef          	jal	80000d54 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001f50:	1e048493          	addi	s1,s1,480
    80001f54:	03248b63          	beq	s1,s2,80001f8a <scheduler+0x8e>
      acquire(&p->lock);
    80001f58:	8526                	mv	a0,s1
    80001f5a:	d2ffe0ef          	jal	80000c88 <acquire>
      if (p->state == RUNNABLE) {
    80001f5e:	44bc                	lw	a5,72(s1)
    80001f60:	ff3795e3          	bne	a5,s3,80001f4a <scheduler+0x4e>
        p->state = RUNNING;
    80001f64:	0584a423          	sw	s8,72(s1)
        c->proc = p;
    80001f68:	089a3823          	sd	s1,144(s4)
        swtch(&c->context, &p->context);
    80001f6c:	09048593          	addi	a1,s1,144
    80001f70:	8556                	mv	a0,s5
    80001f72:	7f0000ef          	jal	80002762 <swtch>
    80001f76:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001f78:	2781                	sext.w	a5,a5
    80001f7a:	079e                	slli	a5,a5,0x7
    80001f7c:	97da                	add	a5,a5,s6
    80001f7e:	1007a623          	sw	zero,268(a5)
        c->proc = 0;
    80001f82:	080a3823          	sd	zero,144(s4)
        found = 1;
    80001f86:	8cde                	mv	s9,s7
    80001f88:	b7c9                	j	80001f4a <scheduler+0x4e>
    if (found == 0) {
    80001f8a:	000c9463          	bnez	s9,80001f92 <scheduler+0x96>
      asm volatile("wfi");
    80001f8e:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001f92:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001f96:	10017073          	csrci	sstatus,2
    int found = 0;
    80001f9a:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001f9c:	00013497          	auipc	s1,0x13
    80001fa0:	5ac48493          	addi	s1,s1,1452 # 80015548 <proc>
      if (p->state == RUNNABLE) {
    80001fa4:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001fa6:	0001b917          	auipc	s2,0x1b
    80001faa:	da290913          	addi	s2,s2,-606 # 8001cd48 <tickslock>
    80001fae:	b76d                	j	80001f58 <scheduler+0x5c>

0000000080001fb0 <sched>:
{
    80001fb0:	7179                	addi	sp,sp,-48
    80001fb2:	f406                	sd	ra,40(sp)
    80001fb4:	f022                	sd	s0,32(sp)
    80001fb6:	ec26                	sd	s1,24(sp)
    80001fb8:	e84a                	sd	s2,16(sp)
    80001fba:	e44e                	sd	s3,8(sp)
    80001fbc:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001fbe:	a97ff0ef          	jal	80001a54 <myproc>
    80001fc2:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001fc4:	c5ffe0ef          	jal	80000c22 <holding>
    80001fc8:	c935                	beqz	a0,8000203c <sched+0x8c>
  asm volatile("mv %0, tp" : "=r"(x));
    80001fca:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001fcc:	2781                	sext.w	a5,a5
    80001fce:	079e                	slli	a5,a5,0x7
    80001fd0:	00013717          	auipc	a4,0x13
    80001fd4:	0e870713          	addi	a4,a4,232 # 800150b8 <pid_lock>
    80001fd8:	97ba                	add	a5,a5,a4
    80001fda:	1087a703          	lw	a4,264(a5)
    80001fde:	4785                	li	a5,1
    80001fe0:	06f71463          	bne	a4,a5,80002048 <sched+0x98>
  if (p->state == RUNNING)
    80001fe4:	44b8                	lw	a4,72(s1)
    80001fe6:	4791                	li	a5,4
    80001fe8:	06f70663          	beq	a4,a5,80002054 <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001fec:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001ff0:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001ff2:	e7bd                	bnez	a5,80002060 <sched+0xb0>
  asm volatile("mv %0, tp" : "=r"(x));
    80001ff4:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001ff6:	00013917          	auipc	s2,0x13
    80001ffa:	0c290913          	addi	s2,s2,194 # 800150b8 <pid_lock>
    80001ffe:	2781                	sext.w	a5,a5
    80002000:	079e                	slli	a5,a5,0x7
    80002002:	97ca                	add	a5,a5,s2
    80002004:	10c7a983          	lw	s3,268(a5)
    80002008:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    8000200a:	2781                	sext.w	a5,a5
    8000200c:	079e                	slli	a5,a5,0x7
    8000200e:	07a1                	addi	a5,a5,8
    80002010:	00013597          	auipc	a1,0x13
    80002014:	13858593          	addi	a1,a1,312 # 80015148 <cpus>
    80002018:	95be                	add	a1,a1,a5
    8000201a:	09048513          	addi	a0,s1,144
    8000201e:	744000ef          	jal	80002762 <swtch>
    80002022:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80002024:	2781                	sext.w	a5,a5
    80002026:	079e                	slli	a5,a5,0x7
    80002028:	993e                	add	s2,s2,a5
    8000202a:	11392623          	sw	s3,268(s2)
}
    8000202e:	70a2                	ld	ra,40(sp)
    80002030:	7402                	ld	s0,32(sp)
    80002032:	64e2                	ld	s1,24(sp)
    80002034:	6942                	ld	s2,16(sp)
    80002036:	69a2                	ld	s3,8(sp)
    80002038:	6145                	addi	sp,sp,48
    8000203a:	8082                	ret
    panic("sched p->lock");
    8000203c:	00007517          	auipc	a0,0x7
    80002040:	15c50513          	addi	a0,a0,348 # 80009198 <etext+0x198>
    80002044:	813fe0ef          	jal	80000856 <panic>
    panic("sched locks");
    80002048:	00007517          	auipc	a0,0x7
    8000204c:	16050513          	addi	a0,a0,352 # 800091a8 <etext+0x1a8>
    80002050:	807fe0ef          	jal	80000856 <panic>
    panic("sched RUNNING");
    80002054:	00007517          	auipc	a0,0x7
    80002058:	16450513          	addi	a0,a0,356 # 800091b8 <etext+0x1b8>
    8000205c:	ffafe0ef          	jal	80000856 <panic>
    panic("sched interruptible");
    80002060:	00007517          	auipc	a0,0x7
    80002064:	16850513          	addi	a0,a0,360 # 800091c8 <etext+0x1c8>
    80002068:	feefe0ef          	jal	80000856 <panic>

000000008000206c <yield>:
{
    8000206c:	1101                	addi	sp,sp,-32
    8000206e:	ec06                	sd	ra,24(sp)
    80002070:	e822                	sd	s0,16(sp)
    80002072:	e426                	sd	s1,8(sp)
    80002074:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002076:	9dfff0ef          	jal	80001a54 <myproc>
    8000207a:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000207c:	c0dfe0ef          	jal	80000c88 <acquire>
  p->state = RUNNABLE;
    80002080:	478d                	li	a5,3
    80002082:	c4bc                	sw	a5,72(s1)
  sched();
    80002084:	f2dff0ef          	jal	80001fb0 <sched>
  release(&p->lock);
    80002088:	8526                	mv	a0,s1
    8000208a:	ccbfe0ef          	jal	80000d54 <release>
}
    8000208e:	60e2                	ld	ra,24(sp)
    80002090:	6442                	ld	s0,16(sp)
    80002092:	64a2                	ld	s1,8(sp)
    80002094:	6105                	addi	sp,sp,32
    80002096:	8082                	ret

0000000080002098 <pause_yield>:
{
    80002098:	1101                	addi	sp,sp,-32
    8000209a:	ec06                	sd	ra,24(sp)
    8000209c:	e822                	sd	s0,16(sp)
    8000209e:	e426                	sd	s1,8(sp)
    800020a0:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800020a2:	9b3ff0ef          	jal	80001a54 <myproc>
    800020a6:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800020a8:	be1fe0ef          	jal	80000c88 <acquire>
  if (p->paused)
    800020ac:	4cf8                	lw	a4,92(s1)
    p->state = RUNNABLE;
    800020ae:	478d                	li	a5,3
  if (p->paused)
    800020b0:	c311                	beqz	a4,800020b4 <pause_yield+0x1c>
    p->state = PAUSED;
    800020b2:	4799                	li	a5,6
    800020b4:	c4bc                	sw	a5,72(s1)
  sched();
    800020b6:	efbff0ef          	jal	80001fb0 <sched>
  release(&p->lock);
    800020ba:	8526                	mv	a0,s1
    800020bc:	c99fe0ef          	jal	80000d54 <release>
}
    800020c0:	60e2                	ld	ra,24(sp)
    800020c2:	6442                	ld	s0,16(sp)
    800020c4:	64a2                	ld	s1,8(sp)
    800020c6:	6105                	addi	sp,sp,32
    800020c8:	8082                	ret

00000000800020ca <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    800020ca:	1101                	addi	sp,sp,-32
    800020cc:	ec06                	sd	ra,24(sp)
    800020ce:	e822                	sd	s0,16(sp)
    800020d0:	e426                	sd	s1,8(sp)
    800020d2:	e04a                	sd	s2,0(sp)
    800020d4:	1000                	addi	s0,sp,32
    800020d6:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800020d8:	97dff0ef          	jal	80001a54 <myproc>
    800020dc:	892a                	mv	s2,a0

  acquire(&p->lock);
    800020de:	babfe0ef          	jal	80000c88 <acquire>
  if (chan == 0)
    800020e2:	cc81                	beqz	s1,800020fa <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    800020e4:	04993823          	sd	s1,80(s2)
  release(&p->lock);
    800020e8:	854a                	mv	a0,s2
    800020ea:	c6bfe0ef          	jal	80000d54 <release>
}
    800020ee:	60e2                	ld	ra,24(sp)
    800020f0:	6442                	ld	s0,16(sp)
    800020f2:	64a2                	ld	s1,8(sp)
    800020f4:	6902                	ld	s2,0(sp)
    800020f6:	6105                	addi	sp,sp,32
    800020f8:	8082                	ret
    panic("sleep_prepare: zero chan");
    800020fa:	00007517          	auipc	a0,0x7
    800020fe:	0e650513          	addi	a0,a0,230 # 800091e0 <etext+0x1e0>
    80002102:	f54fe0ef          	jal	80000856 <panic>

0000000080002106 <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    80002106:	1101                	addi	sp,sp,-32
    80002108:	ec06                	sd	ra,24(sp)
    8000210a:	e822                	sd	s0,16(sp)
    8000210c:	e426                	sd	s1,8(sp)
    8000210e:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002110:	945ff0ef          	jal	80001a54 <myproc>
    80002114:	84aa                	mv	s1,a0

  acquire(&p->lock);
    80002116:	b73fe0ef          	jal	80000c88 <acquire>
  if (p->chan != 0) {
    8000211a:	68bc                	ld	a5,80(s1)
    8000211c:	c789                	beqz	a5,80002126 <sleep+0x20>
    p->state = SLEEPING;
    8000211e:	4789                	li	a5,2
    80002120:	c4bc                	sw	a5,72(s1)
    sched();
    80002122:	e8fff0ef          	jal	80001fb0 <sched>
  }
  release(&p->lock);
    80002126:	8526                	mv	a0,s1
    80002128:	c2dfe0ef          	jal	80000d54 <release>
}
    8000212c:	60e2                	ld	ra,24(sp)
    8000212e:	6442                	ld	s0,16(sp)
    80002130:	64a2                	ld	s1,8(sp)
    80002132:	6105                	addi	sp,sp,32
    80002134:	8082                	ret

0000000080002136 <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80002136:	7139                	addi	sp,sp,-64
    80002138:	fc06                	sd	ra,56(sp)
    8000213a:	f822                	sd	s0,48(sp)
    8000213c:	f426                	sd	s1,40(sp)
    8000213e:	f04a                	sd	s2,32(sp)
    80002140:	ec4e                	sd	s3,24(sp)
    80002142:	e852                	sd	s4,16(sp)
    80002144:	e456                	sd	s5,8(sp)
    80002146:	0080                	addi	s0,sp,64
    80002148:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000214a:	00013497          	auipc	s1,0x13
    8000214e:	3fe48493          	addi	s1,s1,1022 # 80015548 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    80002152:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80002154:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80002156:	0001b997          	auipc	s3,0x1b
    8000215a:	bf298993          	addi	s3,s3,-1038 # 8001cd48 <tickslock>
    8000215e:	a801                	j	8000216e <wakeup+0x38>
      }
    }
    release(&p->lock);
    80002160:	8526                	mv	a0,s1
    80002162:	bf3fe0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002166:	1e048493          	addi	s1,s1,480
    8000216a:	03348063          	beq	s1,s3,8000218a <wakeup+0x54>
    acquire(&p->lock);
    8000216e:	8526                	mv	a0,s1
    80002170:	b19fe0ef          	jal	80000c88 <acquire>
    if (p->chan == chan) {
    80002174:	68bc                	ld	a5,80(s1)
    80002176:	ff2795e3          	bne	a5,s2,80002160 <wakeup+0x2a>
      p->chan = 0;
    8000217a:	0404b823          	sd	zero,80(s1)
      if (p->state == SLEEPING) {
    8000217e:	44bc                	lw	a5,72(s1)
    80002180:	ff4790e3          	bne	a5,s4,80002160 <wakeup+0x2a>
        p->state = RUNNABLE;
    80002184:	0554a423          	sw	s5,72(s1)
    80002188:	bfe1                	j	80002160 <wakeup+0x2a>
  }
}
    8000218a:	70e2                	ld	ra,56(sp)
    8000218c:	7442                	ld	s0,48(sp)
    8000218e:	74a2                	ld	s1,40(sp)
    80002190:	7902                	ld	s2,32(sp)
    80002192:	69e2                	ld	s3,24(sp)
    80002194:	6a42                	ld	s4,16(sp)
    80002196:	6aa2                	ld	s5,8(sp)
    80002198:	6121                	addi	sp,sp,64
    8000219a:	8082                	ret

000000008000219c <reparent>:
{
    8000219c:	7179                	addi	sp,sp,-48
    8000219e:	f406                	sd	ra,40(sp)
    800021a0:	f022                	sd	s0,32(sp)
    800021a2:	ec26                	sd	s1,24(sp)
    800021a4:	e84a                	sd	s2,16(sp)
    800021a6:	e44e                	sd	s3,8(sp)
    800021a8:	e052                	sd	s4,0(sp)
    800021aa:	1800                	addi	s0,sp,48
    800021ac:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800021ae:	00013497          	auipc	s1,0x13
    800021b2:	39a48493          	addi	s1,s1,922 # 80015548 <proc>
      pp->parent = initproc;
    800021b6:	0000ba17          	auipc	s4,0xb
    800021ba:	d3aa0a13          	addi	s4,s4,-710 # 8000cef0 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800021be:	0001b997          	auipc	s3,0x1b
    800021c2:	b8a98993          	addi	s3,s3,-1142 # 8001cd48 <tickslock>
    800021c6:	a029                	j	800021d0 <reparent+0x34>
    800021c8:	1e048493          	addi	s1,s1,480
    800021cc:	01348b63          	beq	s1,s3,800021e2 <reparent+0x46>
    if (pp->parent == p) {
    800021d0:	74bc                	ld	a5,104(s1)
    800021d2:	ff279be3          	bne	a5,s2,800021c8 <reparent+0x2c>
      pp->parent = initproc;
    800021d6:	000a3503          	ld	a0,0(s4)
    800021da:	f4a8                	sd	a0,104(s1)
      wakeup(initproc);
    800021dc:	f5bff0ef          	jal	80002136 <wakeup>
    800021e0:	b7e5                	j	800021c8 <reparent+0x2c>
}
    800021e2:	70a2                	ld	ra,40(sp)
    800021e4:	7402                	ld	s0,32(sp)
    800021e6:	64e2                	ld	s1,24(sp)
    800021e8:	6942                	ld	s2,16(sp)
    800021ea:	69a2                	ld	s3,8(sp)
    800021ec:	6a02                	ld	s4,0(sp)
    800021ee:	6145                	addi	sp,sp,48
    800021f0:	8082                	ret

00000000800021f2 <kexit>:
{
    800021f2:	7179                	addi	sp,sp,-48
    800021f4:	f406                	sd	ra,40(sp)
    800021f6:	f022                	sd	s0,32(sp)
    800021f8:	ec26                	sd	s1,24(sp)
    800021fa:	e84a                	sd	s2,16(sp)
    800021fc:	e44e                	sd	s3,8(sp)
    800021fe:	e052                	sd	s4,0(sp)
    80002200:	1800                	addi	s0,sp,48
    80002202:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002204:	851ff0ef          	jal	80001a54 <myproc>
    80002208:	89aa                	mv	s3,a0
  if (p == initproc)
    8000220a:	0000b797          	auipc	a5,0xb
    8000220e:	ce67b783          	ld	a5,-794(a5) # 8000cef0 <initproc>
    80002212:	10050493          	addi	s1,a0,256
    80002216:	18050913          	addi	s2,a0,384
    8000221a:	00a79b63          	bne	a5,a0,80002230 <kexit+0x3e>
    panic("init exiting");
    8000221e:	00007517          	auipc	a0,0x7
    80002222:	fe250513          	addi	a0,a0,-30 # 80009200 <etext+0x200>
    80002226:	e30fe0ef          	jal	80000856 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    8000222a:	04a1                	addi	s1,s1,8
    8000222c:	01248963          	beq	s1,s2,8000223e <kexit+0x4c>
    if (p->ofile[fd]) {
    80002230:	6088                	ld	a0,0(s1)
    80002232:	dd65                	beqz	a0,8000222a <kexit+0x38>
      fileclose(f);
    80002234:	706020ef          	jal	8000493a <fileclose>
      p->ofile[fd] = 0;
    80002238:	0004b023          	sd	zero,0(s1)
    8000223c:	b7fd                	j	8000222a <kexit+0x38>
  kshm_exit(p);
    8000223e:	854e                	mv	a0,s3
    80002240:	127040ef          	jal	80006b66 <kshm_exit>
  begin_op();
    80002244:	1c2020ef          	jal	80004406 <begin_op>
  iput(p->cwd);
    80002248:	1809b503          	ld	a0,384(s3)
    8000224c:	0b5010ef          	jal	80003b00 <iput>
  end_op();
    80002250:	242020ef          	jal	80004492 <end_op>
  p->cwd = 0;
    80002254:	1809b023          	sd	zero,384(s3)
  acquire(&wait_lock);
    80002258:	00013517          	auipc	a0,0x13
    8000225c:	ea850513          	addi	a0,a0,-344 # 80015100 <wait_lock>
    80002260:	a29fe0ef          	jal	80000c88 <acquire>
  reparent(p);
    80002264:	854e                	mv	a0,s3
    80002266:	f37ff0ef          	jal	8000219c <reparent>
  wakeup(p->parent);
    8000226a:	0689b503          	ld	a0,104(s3)
    8000226e:	ec9ff0ef          	jal	80002136 <wakeup>
  acquire(&p->lock);
    80002272:	854e                	mv	a0,s3
    80002274:	a15fe0ef          	jal	80000c88 <acquire>
  p->xstate = status;
    80002278:	0749a023          	sw	s4,96(s3)
  p->state = ZOMBIE;
    8000227c:	4795                	li	a5,5
    8000227e:	04f9a423          	sw	a5,72(s3)
  release(&wait_lock);
    80002282:	00013517          	auipc	a0,0x13
    80002286:	e7e50513          	addi	a0,a0,-386 # 80015100 <wait_lock>
    8000228a:	acbfe0ef          	jal	80000d54 <release>
  sched();
    8000228e:	d23ff0ef          	jal	80001fb0 <sched>
  panic("zombie exit");
    80002292:	00007517          	auipc	a0,0x7
    80002296:	f7e50513          	addi	a0,a0,-130 # 80009210 <etext+0x210>
    8000229a:	dbcfe0ef          	jal	80000856 <panic>

000000008000229e <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    8000229e:	c535                	beqz	a0,8000230a <kkill+0x6c>
{
    800022a0:	7179                	addi	sp,sp,-48
    800022a2:	f406                	sd	ra,40(sp)
    800022a4:	f022                	sd	s0,32(sp)
    800022a6:	ec26                	sd	s1,24(sp)
    800022a8:	e84a                	sd	s2,16(sp)
    800022aa:	e44e                	sd	s3,8(sp)
    800022ac:	1800                	addi	s0,sp,48
    800022ae:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    800022b0:	00013497          	auipc	s1,0x13
    800022b4:	29848493          	addi	s1,s1,664 # 80015548 <proc>
    800022b8:	0001b997          	auipc	s3,0x1b
    800022bc:	a9098993          	addi	s3,s3,-1392 # 8001cd48 <tickslock>
    acquire(&p->lock);
    800022c0:	8526                	mv	a0,s1
    800022c2:	9c7fe0ef          	jal	80000c88 <acquire>
    if (p->pid == pid) {
    800022c6:	50fc                	lw	a5,100(s1)
    800022c8:	01278b63          	beq	a5,s2,800022de <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800022cc:	8526                	mv	a0,s1
    800022ce:	a87fe0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800022d2:	1e048493          	addi	s1,s1,480
    800022d6:	ff3495e3          	bne	s1,s3,800022c0 <kkill+0x22>
  }
  return -1;
    800022da:	557d                	li	a0,-1
    800022dc:	a005                	j	800022fc <kkill+0x5e>
      p->killed = 1;
    800022de:	4785                	li	a5,1
    800022e0:	ccbc                	sw	a5,88(s1)
      p->paused = 0;
    800022e2:	0404ae23          	sw	zero,92(s1)
      if (p->state == SLEEPING || p->state == PAUSED) {
    800022e6:	44bc                	lw	a5,72(s1)
    800022e8:	9bed                	andi	a5,a5,-5
    800022ea:	4709                	li	a4,2
    800022ec:	00e79463          	bne	a5,a4,800022f4 <kkill+0x56>
        p->state = RUNNABLE;
    800022f0:	478d                	li	a5,3
    800022f2:	c4bc                	sw	a5,72(s1)
      release(&p->lock);
    800022f4:	8526                	mv	a0,s1
    800022f6:	a5ffe0ef          	jal	80000d54 <release>
      return 0;
    800022fa:	4501                	li	a0,0
}
    800022fc:	70a2                	ld	ra,40(sp)
    800022fe:	7402                	ld	s0,32(sp)
    80002300:	64e2                	ld	s1,24(sp)
    80002302:	6942                	ld	s2,16(sp)
    80002304:	69a2                	ld	s3,8(sp)
    80002306:	6145                	addi	sp,sp,48
    80002308:	8082                	ret
    return -1;
    8000230a:	557d                	li	a0,-1
}
    8000230c:	8082                	ret

000000008000230e <setkilled>:

void
setkilled(struct proc *p)
{
    8000230e:	1101                	addi	sp,sp,-32
    80002310:	ec06                	sd	ra,24(sp)
    80002312:	e822                	sd	s0,16(sp)
    80002314:	e426                	sd	s1,8(sp)
    80002316:	1000                	addi	s0,sp,32
    80002318:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000231a:	96ffe0ef          	jal	80000c88 <acquire>
  p->killed = 1;
    8000231e:	4785                	li	a5,1
    80002320:	ccbc                	sw	a5,88(s1)
  p->paused = 0;
    80002322:	0404ae23          	sw	zero,92(s1)
  if (p->state == PAUSED)
    80002326:	44b8                	lw	a4,72(s1)
    80002328:	4799                	li	a5,6
    8000232a:	00f70a63          	beq	a4,a5,8000233e <setkilled+0x30>
    p->state = RUNNABLE;
  release(&p->lock);
    8000232e:	8526                	mv	a0,s1
    80002330:	a25fe0ef          	jal	80000d54 <release>
}
    80002334:	60e2                	ld	ra,24(sp)
    80002336:	6442                	ld	s0,16(sp)
    80002338:	64a2                	ld	s1,8(sp)
    8000233a:	6105                	addi	sp,sp,32
    8000233c:	8082                	ret
    p->state = RUNNABLE;
    8000233e:	478d                	li	a5,3
    80002340:	c4bc                	sw	a5,72(s1)
    80002342:	b7f5                	j	8000232e <setkilled+0x20>

0000000080002344 <killed>:

int
killed(struct proc *p)
{
    80002344:	1101                	addi	sp,sp,-32
    80002346:	ec06                	sd	ra,24(sp)
    80002348:	e822                	sd	s0,16(sp)
    8000234a:	e426                	sd	s1,8(sp)
    8000234c:	e04a                	sd	s2,0(sp)
    8000234e:	1000                	addi	s0,sp,32
    80002350:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    80002352:	937fe0ef          	jal	80000c88 <acquire>
  k = p->killed;
    80002356:	4cbc                	lw	a5,88(s1)
    80002358:	893e                	mv	s2,a5
  release(&p->lock);
    8000235a:	8526                	mv	a0,s1
    8000235c:	9f9fe0ef          	jal	80000d54 <release>
  return k;
}
    80002360:	854a                	mv	a0,s2
    80002362:	60e2                	ld	ra,24(sp)
    80002364:	6442                	ld	s0,16(sp)
    80002366:	64a2                	ld	s1,8(sp)
    80002368:	6902                	ld	s2,0(sp)
    8000236a:	6105                	addi	sp,sp,32
    8000236c:	8082                	ret

000000008000236e <kwait>:
{
    8000236e:	715d                	addi	sp,sp,-80
    80002370:	e486                	sd	ra,72(sp)
    80002372:	e0a2                	sd	s0,64(sp)
    80002374:	fc26                	sd	s1,56(sp)
    80002376:	f84a                	sd	s2,48(sp)
    80002378:	f44e                	sd	s3,40(sp)
    8000237a:	f052                	sd	s4,32(sp)
    8000237c:	ec56                	sd	s5,24(sp)
    8000237e:	e85a                	sd	s6,16(sp)
    80002380:	e45e                	sd	s7,8(sp)
    80002382:	0880                	addi	s0,sp,80
    80002384:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    80002386:	eceff0ef          	jal	80001a54 <myproc>
    8000238a:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000238c:	00013517          	auipc	a0,0x13
    80002390:	d7450513          	addi	a0,a0,-652 # 80015100 <wait_lock>
    80002394:	8f5fe0ef          	jal	80000c88 <acquire>
        if (pp->state == ZOMBIE) {
    80002398:	4a15                	li	s4,5
        havekids = 1;
    8000239a:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000239c:	0001b997          	auipc	s3,0x1b
    800023a0:	9ac98993          	addi	s3,s3,-1620 # 8001cd48 <tickslock>
    release(&wait_lock);
    800023a4:	00013b17          	auipc	s6,0x13
    800023a8:	d5cb0b13          	addi	s6,s6,-676 # 80015100 <wait_lock>
    800023ac:	a845                	j	8000245c <kwait+0xee>
          pid = pp->pid;
    800023ae:	0644a983          	lw	s3,100(s1)
          if (addr != 0 &&
    800023b2:	000b8e63          	beqz	s7,800023ce <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    800023b6:	4711                	li	a4,4
    800023b8:	06048693          	addi	a3,s1,96
    800023bc:	865e                	mv	a2,s7
    800023be:	07893583          	ld	a1,120(s2)
    800023c2:	08093503          	ld	a0,128(s2)
    800023c6:	ae0ff0ef          	jal	800016a6 <copyout>
          if (addr != 0 &&
    800023ca:	02054c63          	bltz	a0,80002402 <kwait+0x94>
          pp->parent = 0;
    800023ce:	0604b423          	sd	zero,104(s1)
          freeproc(pp);
    800023d2:	8526                	mv	a0,s1
    800023d4:	851ff0ef          	jal	80001c24 <freeproc>
          release(&pp->lock);
    800023d8:	8526                	mv	a0,s1
    800023da:	97bfe0ef          	jal	80000d54 <release>
          release(&wait_lock);
    800023de:	00013517          	auipc	a0,0x13
    800023e2:	d2250513          	addi	a0,a0,-734 # 80015100 <wait_lock>
    800023e6:	96ffe0ef          	jal	80000d54 <release>
}
    800023ea:	854e                	mv	a0,s3
    800023ec:	60a6                	ld	ra,72(sp)
    800023ee:	6406                	ld	s0,64(sp)
    800023f0:	74e2                	ld	s1,56(sp)
    800023f2:	7942                	ld	s2,48(sp)
    800023f4:	79a2                	ld	s3,40(sp)
    800023f6:	7a02                	ld	s4,32(sp)
    800023f8:	6ae2                	ld	s5,24(sp)
    800023fa:	6b42                	ld	s6,16(sp)
    800023fc:	6ba2                	ld	s7,8(sp)
    800023fe:	6161                	addi	sp,sp,80
    80002400:	8082                	ret
            release(&pp->lock);
    80002402:	8526                	mv	a0,s1
    80002404:	951fe0ef          	jal	80000d54 <release>
            release(&wait_lock);
    80002408:	00013517          	auipc	a0,0x13
    8000240c:	cf850513          	addi	a0,a0,-776 # 80015100 <wait_lock>
    80002410:	945fe0ef          	jal	80000d54 <release>
            return -1;
    80002414:	59fd                	li	s3,-1
    80002416:	bfd1                	j	800023ea <kwait+0x7c>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002418:	1e048493          	addi	s1,s1,480
    8000241c:	03348063          	beq	s1,s3,8000243c <kwait+0xce>
      if (pp->parent == p) {
    80002420:	74bc                	ld	a5,104(s1)
    80002422:	ff279be3          	bne	a5,s2,80002418 <kwait+0xaa>
        acquire(&pp->lock);
    80002426:	8526                	mv	a0,s1
    80002428:	861fe0ef          	jal	80000c88 <acquire>
        if (pp->state == ZOMBIE) {
    8000242c:	44bc                	lw	a5,72(s1)
    8000242e:	f94780e3          	beq	a5,s4,800023ae <kwait+0x40>
        release(&pp->lock);
    80002432:	8526                	mv	a0,s1
    80002434:	921fe0ef          	jal	80000d54 <release>
        havekids = 1;
    80002438:	8756                	mv	a4,s5
    8000243a:	bff9                	j	80002418 <kwait+0xaa>
    if (!havekids || killed(p)) {
    8000243c:	c715                	beqz	a4,80002468 <kwait+0xfa>
    8000243e:	854a                	mv	a0,s2
    80002440:	f05ff0ef          	jal	80002344 <killed>
    80002444:	e115                	bnez	a0,80002468 <kwait+0xfa>
    sleep_prepare(p); //DOC: wait-sleep
    80002446:	854a                	mv	a0,s2
    80002448:	c83ff0ef          	jal	800020ca <sleep_prepare>
    release(&wait_lock);
    8000244c:	855a                	mv	a0,s6
    8000244e:	907fe0ef          	jal	80000d54 <release>
    sleep();
    80002452:	cb5ff0ef          	jal	80002106 <sleep>
    acquire(&wait_lock);
    80002456:	855a                	mv	a0,s6
    80002458:	831fe0ef          	jal	80000c88 <acquire>
    havekids = 0;
    8000245c:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000245e:	00013497          	auipc	s1,0x13
    80002462:	0ea48493          	addi	s1,s1,234 # 80015548 <proc>
    80002466:	bf6d                	j	80002420 <kwait+0xb2>
      release(&wait_lock);
    80002468:	00013517          	auipc	a0,0x13
    8000246c:	c9850513          	addi	a0,a0,-872 # 80015100 <wait_lock>
    80002470:	8e5fe0ef          	jal	80000d54 <release>
      return -1;
    80002474:	59fd                	li	s3,-1
    80002476:	bf95                	j	800023ea <kwait+0x7c>

0000000080002478 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002478:	7179                	addi	sp,sp,-48
    8000247a:	f406                	sd	ra,40(sp)
    8000247c:	f022                	sd	s0,32(sp)
    8000247e:	ec26                	sd	s1,24(sp)
    80002480:	e84a                	sd	s2,16(sp)
    80002482:	e44e                	sd	s3,8(sp)
    80002484:	e052                	sd	s4,0(sp)
    80002486:	1800                	addi	s0,sp,48
    80002488:	84aa                	mv	s1,a0
    8000248a:	8a2e                	mv	s4,a1
    8000248c:	89b2                	mv	s3,a2
    8000248e:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80002490:	dc4ff0ef          	jal	80001a54 <myproc>
  if (user_dst) {
    80002494:	c085                	beqz	s1,800024b4 <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    80002496:	874a                	mv	a4,s2
    80002498:	86ce                	mv	a3,s3
    8000249a:	8652                	mv	a2,s4
    8000249c:	7d2c                	ld	a1,120(a0)
    8000249e:	6148                	ld	a0,128(a0)
    800024a0:	a06ff0ef          	jal	800016a6 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800024a4:	70a2                	ld	ra,40(sp)
    800024a6:	7402                	ld	s0,32(sp)
    800024a8:	64e2                	ld	s1,24(sp)
    800024aa:	6942                	ld	s2,16(sp)
    800024ac:	69a2                	ld	s3,8(sp)
    800024ae:	6a02                	ld	s4,0(sp)
    800024b0:	6145                	addi	sp,sp,48
    800024b2:	8082                	ret
    memmove((char *)dst, src, len);
    800024b4:	0009061b          	sext.w	a2,s2
    800024b8:	85ce                	mv	a1,s3
    800024ba:	8552                	mv	a0,s4
    800024bc:	941fe0ef          	jal	80000dfc <memmove>
    return 0;
    800024c0:	8526                	mv	a0,s1
    800024c2:	b7cd                	j	800024a4 <either_copyout+0x2c>

00000000800024c4 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800024c4:	7179                	addi	sp,sp,-48
    800024c6:	f406                	sd	ra,40(sp)
    800024c8:	f022                	sd	s0,32(sp)
    800024ca:	ec26                	sd	s1,24(sp)
    800024cc:	e84a                	sd	s2,16(sp)
    800024ce:	e44e                	sd	s3,8(sp)
    800024d0:	e052                	sd	s4,0(sp)
    800024d2:	1800                	addi	s0,sp,48
    800024d4:	8a2a                	mv	s4,a0
    800024d6:	84ae                	mv	s1,a1
    800024d8:	89b2                	mv	s3,a2
    800024da:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800024dc:	d78ff0ef          	jal	80001a54 <myproc>
  if (user_src) {
    800024e0:	c085                	beqz	s1,80002500 <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    800024e2:	874a                	mv	a4,s2
    800024e4:	86ce                	mv	a3,s3
    800024e6:	8652                	mv	a2,s4
    800024e8:	7d2c                	ld	a1,120(a0)
    800024ea:	6148                	ld	a0,128(a0)
    800024ec:	a80ff0ef          	jal	8000176c <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    800024f0:	70a2                	ld	ra,40(sp)
    800024f2:	7402                	ld	s0,32(sp)
    800024f4:	64e2                	ld	s1,24(sp)
    800024f6:	6942                	ld	s2,16(sp)
    800024f8:	69a2                	ld	s3,8(sp)
    800024fa:	6a02                	ld	s4,0(sp)
    800024fc:	6145                	addi	sp,sp,48
    800024fe:	8082                	ret
    memmove(dst, (char *)src, len);
    80002500:	0009061b          	sext.w	a2,s2
    80002504:	85ce                	mv	a1,s3
    80002506:	8552                	mv	a0,s4
    80002508:	8f5fe0ef          	jal	80000dfc <memmove>
    return 0;
    8000250c:	8526                	mv	a0,s1
    8000250e:	b7cd                	j	800024f0 <either_copyin+0x2c>

0000000080002510 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002510:	715d                	addi	sp,sp,-80
    80002512:	e486                	sd	ra,72(sp)
    80002514:	e0a2                	sd	s0,64(sp)
    80002516:	fc26                	sd	s1,56(sp)
    80002518:	f84a                	sd	s2,48(sp)
    8000251a:	f44e                	sd	s3,40(sp)
    8000251c:	f052                	sd	s4,32(sp)
    8000251e:	ec56                	sd	s5,24(sp)
    80002520:	e85a                	sd	s6,16(sp)
    80002522:	e45e                	sd	s7,8(sp)
    80002524:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    80002526:	00007517          	auipc	a0,0x7
    8000252a:	b5250513          	addi	a0,a0,-1198 # 80009078 <etext+0x78>
    8000252e:	ffffd0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002532:	00013497          	auipc	s1,0x13
    80002536:	19e48493          	addi	s1,s1,414 # 800156d0 <proc+0x188>
    8000253a:	0001b917          	auipc	s2,0x1b
    8000253e:	99690913          	addi	s2,s2,-1642 # 8001ced0 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002542:	4b19                	li	s6,6
      state = states[p->state];
    else
      state = "???";
    80002544:	00007997          	auipc	s3,0x7
    80002548:	cdc98993          	addi	s3,s3,-804 # 80009220 <etext+0x220>
    printk("%d %s %s", p->pid, state, p->name);
    8000254c:	00007a97          	auipc	s5,0x7
    80002550:	cdca8a93          	addi	s5,s5,-804 # 80009228 <etext+0x228>
    printk("\n");
    80002554:	00007a17          	auipc	s4,0x7
    80002558:	b24a0a13          	addi	s4,s4,-1244 # 80009078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000255c:	00007b97          	auipc	s7,0x7
    80002560:	254b8b93          	addi	s7,s7,596 # 800097b0 <states.0>
    80002564:	a829                	j	8000257e <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002566:	edc6a583          	lw	a1,-292(a3)
    8000256a:	8556                	mv	a0,s5
    8000256c:	fc1fd0ef          	jal	8000052c <printk>
    printk("\n");
    80002570:	8552                	mv	a0,s4
    80002572:	fbbfd0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002576:	1e048493          	addi	s1,s1,480
    8000257a:	03248263          	beq	s1,s2,8000259e <procdump+0x8e>
    if (p->state == UNUSED)
    8000257e:	86a6                	mv	a3,s1
    80002580:	ec04a783          	lw	a5,-320(s1)
    80002584:	dbed                	beqz	a5,80002576 <procdump+0x66>
      state = "???";
    80002586:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002588:	fcfb6fe3          	bltu	s6,a5,80002566 <procdump+0x56>
    8000258c:	02079713          	slli	a4,a5,0x20
    80002590:	01d75793          	srli	a5,a4,0x1d
    80002594:	97de                	add	a5,a5,s7
    80002596:	6390                	ld	a2,0(a5)
    80002598:	f679                	bnez	a2,80002566 <procdump+0x56>
      state = "???";
    8000259a:	864e                	mv	a2,s3
    8000259c:	b7e9                	j	80002566 <procdump+0x56>
  }
}
    8000259e:	60a6                	ld	ra,72(sp)
    800025a0:	6406                	ld	s0,64(sp)
    800025a2:	74e2                	ld	s1,56(sp)
    800025a4:	7942                	ld	s2,48(sp)
    800025a6:	79a2                	ld	s3,40(sp)
    800025a8:	7a02                	ld	s4,32(sp)
    800025aa:	6ae2                	ld	s5,24(sp)
    800025ac:	6b42                	ld	s6,16(sp)
    800025ae:	6ba2                	ld	s7,8(sp)
    800025b0:	6161                	addi	sp,sp,80
    800025b2:	8082                	ret

00000000800025b4 <kpause_proc>:

/* MODULE 1: Process Pause/Resume */
int
kpause_proc(int pid)
{
    800025b4:	7139                	addi	sp,sp,-64
    800025b6:	fc06                	sd	ra,56(sp)
    800025b8:	f822                	sd	s0,48(sp)
    800025ba:	ec4e                	sd	s3,24(sp)
    800025bc:	0080                	addi	s0,sp,64
  struct proc *p;

  if (pid <= 1)
    800025be:	4785                	li	a5,1
    800025c0:	12a7d463          	bge	a5,a0,800026e8 <kpause_proc+0x134>
    800025c4:	f426                	sd	s1,40(sp)
    800025c6:	f04a                	sd	s2,32(sp)
    800025c8:	892a                	mv	s2,a0
    return -1; // Cannot pause initproc (PID 1) or invalid PID

  for (p = proc; p < &proc[NPROC]; p++) {
    800025ca:	00013497          	auipc	s1,0x13
    800025ce:	f7e48493          	addi	s1,s1,-130 # 80015548 <proc>
    800025d2:	0001a997          	auipc	s3,0x1a
    800025d6:	77698993          	addi	s3,s3,1910 # 8001cd48 <tickslock>
    acquire(&p->lock);
    800025da:	8526                	mv	a0,s1
    800025dc:	eacfe0ef          	jal	80000c88 <acquire>
    if (p->pid == pid) {
    800025e0:	50fc                	lw	a5,100(s1)
    800025e2:	01278d63          	beq	a5,s2,800025fc <kpause_proc+0x48>
          release(&p->lock);
          yield();
        }
      }
    }
    release(&p->lock);
    800025e6:	8526                	mv	a0,s1
    800025e8:	f6cfe0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800025ec:	1e048493          	addi	s1,s1,480
    800025f0:	ff3495e3          	bne	s1,s3,800025da <kpause_proc+0x26>
  }
  return -1;
    800025f4:	59fd                	li	s3,-1
    800025f6:	74a2                	ld	s1,40(sp)
    800025f8:	7902                	ld	s2,32(sp)
    800025fa:	a86d                	j	800026b4 <kpause_proc+0x100>
      if (p->state != RUNNABLE && p->state != RUNNING && p->state != SLEEPING) {
    800025fc:	44bc                	lw	a5,72(s1)
    800025fe:	37f9                	addiw	a5,a5,-2
    80002600:	4709                	li	a4,2
    80002602:	06f76063          	bltu	a4,a5,80002662 <kpause_proc+0xae>
      if (p->paused || p->state == PAUSED) {
    80002606:	05c4a983          	lw	s3,92(s1)
    8000260a:	06099363          	bnez	s3,80002670 <kpause_proc+0xbc>
      p->paused = 1;
    8000260e:	4785                	li	a5,1
    80002610:	ccfc                	sw	a5,92(s1)
      if (p == myproc()) {
    80002612:	c42ff0ef          	jal	80001a54 <myproc>
    80002616:	06950463          	beq	a0,s1,8000267e <kpause_proc+0xca>
      } else if (p->state == RUNNABLE) {
    8000261a:	44b8                	lw	a4,72(s1)
    8000261c:	478d                	li	a5,3
    8000261e:	06f70a63          	beq	a4,a5,80002692 <kpause_proc+0xde>
    80002622:	e852                	sd	s4,16(sp)
    80002624:	e456                	sd	s5,8(sp)
    80002626:	e05a                	sd	s6,0(sp)
        release(&p->lock);
    80002628:	8526                	mv	a0,s1
    8000262a:	f2afe0ef          	jal	80000d54 <release>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    8000262e:	4a15                	li	s4,5
          if (p->state == PAUSED) {
    80002630:	4a99                	li	s5,6
          if (p->state == RUNNABLE) {
    80002632:	4b0d                	li	s6,3
          acquire(&p->lock);
    80002634:	8526                	mv	a0,s1
    80002636:	e52fe0ef          	jal	80000c88 <acquire>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    8000263a:	50fc                	lw	a5,100(s1)
    8000263c:	07279363          	bne	a5,s2,800026a2 <kpause_proc+0xee>
    80002640:	44bc                	lw	a5,72(s1)
    80002642:	07478063          	beq	a5,s4,800026a2 <kpause_proc+0xee>
    80002646:	0584a983          	lw	s3,88(s1)
    8000264a:	04099c63          	bnez	s3,800026a2 <kpause_proc+0xee>
          if (p->state == PAUSED) {
    8000264e:	07578963          	beq	a5,s5,800026c0 <kpause_proc+0x10c>
          if (p->state == RUNNABLE) {
    80002652:	09678063          	beq	a5,s6,800026d2 <kpause_proc+0x11e>
          release(&p->lock);
    80002656:	8526                	mv	a0,s1
    80002658:	efcfe0ef          	jal	80000d54 <release>
          yield();
    8000265c:	a11ff0ef          	jal	8000206c <yield>
          acquire(&p->lock);
    80002660:	bfd1                	j	80002634 <kpause_proc+0x80>
        release(&p->lock);
    80002662:	8526                	mv	a0,s1
    80002664:	ef0fe0ef          	jal	80000d54 <release>
        return -1; // Cannot pause if not in an active state (e.g. ZOMBIE or UNUSED)
    80002668:	59fd                	li	s3,-1
    8000266a:	74a2                	ld	s1,40(sp)
    8000266c:	7902                	ld	s2,32(sp)
    8000266e:	a099                	j	800026b4 <kpause_proc+0x100>
        release(&p->lock);
    80002670:	8526                	mv	a0,s1
    80002672:	ee2fe0ef          	jal	80000d54 <release>
        return -1; // Process is already paused or pause requested
    80002676:	59fd                	li	s3,-1
    80002678:	74a2                	ld	s1,40(sp)
    8000267a:	7902                	ld	s2,32(sp)
    8000267c:	a825                	j	800026b4 <kpause_proc+0x100>
        p->state = PAUSED;
    8000267e:	4799                	li	a5,6
    80002680:	c4bc                	sw	a5,72(s1)
        sched();
    80002682:	92fff0ef          	jal	80001fb0 <sched>
        release(&p->lock);
    80002686:	8526                	mv	a0,s1
    80002688:	eccfe0ef          	jal	80000d54 <release>
        return 0;
    8000268c:	74a2                	ld	s1,40(sp)
    8000268e:	7902                	ld	s2,32(sp)
    80002690:	a015                	j	800026b4 <kpause_proc+0x100>
        p->state = PAUSED;
    80002692:	4799                	li	a5,6
    80002694:	c4bc                	sw	a5,72(s1)
        release(&p->lock);
    80002696:	8526                	mv	a0,s1
    80002698:	ebcfe0ef          	jal	80000d54 <release>
        return 0;
    8000269c:	74a2                	ld	s1,40(sp)
    8000269e:	7902                	ld	s2,32(sp)
    800026a0:	a811                	j	800026b4 <kpause_proc+0x100>
            release(&p->lock);
    800026a2:	8526                	mv	a0,s1
    800026a4:	eb0fe0ef          	jal	80000d54 <release>
            return -1;
    800026a8:	59fd                	li	s3,-1
    800026aa:	74a2                	ld	s1,40(sp)
    800026ac:	7902                	ld	s2,32(sp)
    800026ae:	6a42                	ld	s4,16(sp)
    800026b0:	6aa2                	ld	s5,8(sp)
    800026b2:	6b02                	ld	s6,0(sp)
}
    800026b4:	854e                	mv	a0,s3
    800026b6:	70e2                	ld	ra,56(sp)
    800026b8:	7442                	ld	s0,48(sp)
    800026ba:	69e2                	ld	s3,24(sp)
    800026bc:	6121                	addi	sp,sp,64
    800026be:	8082                	ret
            release(&p->lock);
    800026c0:	8526                	mv	a0,s1
    800026c2:	e92fe0ef          	jal	80000d54 <release>
            return 0;
    800026c6:	74a2                	ld	s1,40(sp)
    800026c8:	7902                	ld	s2,32(sp)
    800026ca:	6a42                	ld	s4,16(sp)
    800026cc:	6aa2                	ld	s5,8(sp)
    800026ce:	6b02                	ld	s6,0(sp)
    800026d0:	b7d5                	j	800026b4 <kpause_proc+0x100>
            p->state = PAUSED;
    800026d2:	4799                	li	a5,6
    800026d4:	c4bc                	sw	a5,72(s1)
            release(&p->lock);
    800026d6:	8526                	mv	a0,s1
    800026d8:	e7cfe0ef          	jal	80000d54 <release>
            return 0;
    800026dc:	74a2                	ld	s1,40(sp)
    800026de:	7902                	ld	s2,32(sp)
    800026e0:	6a42                	ld	s4,16(sp)
    800026e2:	6aa2                	ld	s5,8(sp)
    800026e4:	6b02                	ld	s6,0(sp)
    800026e6:	b7f9                	j	800026b4 <kpause_proc+0x100>
    return -1; // Cannot pause initproc (PID 1) or invalid PID
    800026e8:	59fd                	li	s3,-1
    800026ea:	b7e9                	j	800026b4 <kpause_proc+0x100>

00000000800026ec <kresume_proc>:
int
kresume_proc(int pid)
{
  struct proc *p;

  if (pid <= 0)
    800026ec:	06a05963          	blez	a0,8000275e <kresume_proc+0x72>
{
    800026f0:	7179                	addi	sp,sp,-48
    800026f2:	f406                	sd	ra,40(sp)
    800026f4:	f022                	sd	s0,32(sp)
    800026f6:	ec26                	sd	s1,24(sp)
    800026f8:	e84a                	sd	s2,16(sp)
    800026fa:	e44e                	sd	s3,8(sp)
    800026fc:	1800                	addi	s0,sp,48
    800026fe:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002700:	00013497          	auipc	s1,0x13
    80002704:	e4848493          	addi	s1,s1,-440 # 80015548 <proc>
    80002708:	0001a997          	auipc	s3,0x1a
    8000270c:	64098993          	addi	s3,s3,1600 # 8001cd48 <tickslock>
    acquire(&p->lock);
    80002710:	8526                	mv	a0,s1
    80002712:	d76fe0ef          	jal	80000c88 <acquire>
    if (p->pid == pid) {
    80002716:	50fc                	lw	a5,100(s1)
    80002718:	01278b63          	beq	a5,s2,8000272e <kresume_proc+0x42>
      p->paused = 0;
      p->state = RUNNABLE;
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    8000271c:	8526                	mv	a0,s1
    8000271e:	e36fe0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002722:	1e048493          	addi	s1,s1,480
    80002726:	ff3495e3          	bne	s1,s3,80002710 <kresume_proc+0x24>
  }
  return -1;
    8000272a:	557d                	li	a0,-1
    8000272c:	a829                	j	80002746 <kresume_proc+0x5a>
      if (p->state != PAUSED) {
    8000272e:	44b8                	lw	a4,72(s1)
    80002730:	4799                	li	a5,6
    80002732:	02f71163          	bne	a4,a5,80002754 <kresume_proc+0x68>
      p->paused = 0;
    80002736:	0404ae23          	sw	zero,92(s1)
      p->state = RUNNABLE;
    8000273a:	478d                	li	a5,3
    8000273c:	c4bc                	sw	a5,72(s1)
      release(&p->lock);
    8000273e:	8526                	mv	a0,s1
    80002740:	e14fe0ef          	jal	80000d54 <release>
      return 0;
    80002744:	4501                	li	a0,0
}
    80002746:	70a2                	ld	ra,40(sp)
    80002748:	7402                	ld	s0,32(sp)
    8000274a:	64e2                	ld	s1,24(sp)
    8000274c:	6942                	ld	s2,16(sp)
    8000274e:	69a2                	ld	s3,8(sp)
    80002750:	6145                	addi	sp,sp,48
    80002752:	8082                	ret
        release(&p->lock);
    80002754:	8526                	mv	a0,s1
    80002756:	dfefe0ef          	jal	80000d54 <release>
        return -1; // Process is not in PAUSED state
    8000275a:	557d                	li	a0,-1
    8000275c:	b7ed                	j	80002746 <kresume_proc+0x5a>
    return -1;
    8000275e:	557d                	li	a0,-1
}
    80002760:	8082                	ret

0000000080002762 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002762:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002766:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    8000276a:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    8000276c:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    8000276e:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002772:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002776:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    8000277a:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    8000277e:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80002782:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002786:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    8000278a:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    8000278e:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80002792:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002796:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    8000279a:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    8000279e:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800027a0:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800027a2:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800027a6:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800027aa:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800027ae:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800027b2:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800027b6:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800027ba:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800027be:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800027c2:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800027c6:	0685bd83          	ld	s11,104(a1)
        
        ret
    800027ca:	8082                	ret

00000000800027cc <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800027cc:	1141                	addi	sp,sp,-16
    800027ce:	e406                	sd	ra,8(sp)
    800027d0:	e022                	sd	s0,0(sp)
    800027d2:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800027d4:	00007597          	auipc	a1,0x7
    800027d8:	a9c58593          	addi	a1,a1,-1380 # 80009270 <etext+0x270>
    800027dc:	0001a517          	auipc	a0,0x1a
    800027e0:	56c50513          	addi	a0,a0,1388 # 8001cd48 <tickslock>
    800027e4:	be6fe0ef          	jal	80000bca <initlock>
}
    800027e8:	60a2                	ld	ra,8(sp)
    800027ea:	6402                	ld	s0,0(sp)
    800027ec:	0141                	addi	sp,sp,16
    800027ee:	8082                	ret

00000000800027f0 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    800027f0:	1141                	addi	sp,sp,-16
    800027f2:	e406                	sd	ra,8(sp)
    800027f4:	e022                	sd	s0,0(sp)
    800027f6:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    800027f8:	00004797          	auipc	a5,0x4
    800027fc:	88878793          	addi	a5,a5,-1912 # 80006080 <kernelvec>
    80002800:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002804:	60a2                	ld	ra,8(sp)
    80002806:	6402                	ld	s0,0(sp)
    80002808:	0141                	addi	sp,sp,16
    8000280a:	8082                	ret

000000008000280c <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    8000280c:	1141                	addi	sp,sp,-16
    8000280e:	e406                	sd	ra,8(sp)
    80002810:	e022                	sd	s0,0(sp)
    80002812:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002814:	a40ff0ef          	jal	80001a54 <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002818:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000281c:	04000737          	lui	a4,0x4000
    80002820:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80002822:	0732                	slli	a4,a4,0xc
    80002824:	00005797          	auipc	a5,0x5
    80002828:	7dc78793          	addi	a5,a5,2012 # 80008000 <_trampoline>
    8000282c:	00005697          	auipc	a3,0x5
    80002830:	7d468693          	addi	a3,a3,2004 # 80008000 <_trampoline>
    80002834:	8f95                	sub	a5,a5,a3
    80002836:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002838:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    8000283c:	655c                	ld	a5,136(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    8000283e:	18002773          	csrr	a4,satp
    80002842:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002844:	6558                	ld	a4,136(a0)
    80002846:	793c                	ld	a5,112(a0)
    80002848:	6685                	lui	a3,0x1
    8000284a:	97b6                	add	a5,a5,a3
    8000284c:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000284e:	655c                	ld	a5,136(a0)
    80002850:	00000717          	auipc	a4,0x0
    80002854:	10a70713          	addi	a4,a4,266 # 8000295a <usertrap>
    80002858:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    8000285a:	655c                	ld	a5,136(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    8000285c:	8712                	mv	a4,tp
    8000285e:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002860:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002864:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002868:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    8000286c:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002870:	655c                	ld	a5,136(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002872:	6f9c                	ld	a5,24(a5)
    80002874:	14179073          	csrw	sepc,a5
  __atomic_fetch_add(&tlb_ctx_flushes, n, __ATOMIC_RELAXED);
    80002878:	0000a797          	auipc	a5,0xa
    8000287c:	66878793          	addi	a5,a5,1640 # 8000cee0 <tlb_ctx_flushes>
    80002880:	4709                	li	a4,2
    80002882:	00e7b02f          	amoadd.d	zero,a4,(a5)

  /* MODULE 10: TLB Flush Counter */
  // Account for the two sfence.vma instructions executed next in trampoline.S::userret.
  tlbstat_inc_ctx(2);
}
    80002886:	60a2                	ld	ra,8(sp)
    80002888:	6402                	ld	s0,0(sp)
    8000288a:	0141                	addi	sp,sp,16
    8000288c:	8082                	ret

000000008000288e <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    8000288e:	1141                	addi	sp,sp,-16
    80002890:	e406                	sd	ra,8(sp)
    80002892:	e022                	sd	s0,0(sp)
    80002894:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80002896:	98aff0ef          	jal	80001a20 <cpuid>
    8000289a:	cd11                	beqz	a0,800028b6 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    8000289c:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800028a0:	000f4737          	lui	a4,0xf4
    800028a4:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800028a8:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800028aa:	14d79073          	csrw	stimecmp,a5
}
    800028ae:	60a2                	ld	ra,8(sp)
    800028b0:	6402                	ld	s0,0(sp)
    800028b2:	0141                	addi	sp,sp,16
    800028b4:	8082                	ret
    acquire(&tickslock);
    800028b6:	0001a517          	auipc	a0,0x1a
    800028ba:	49250513          	addi	a0,a0,1170 # 8001cd48 <tickslock>
    800028be:	bcafe0ef          	jal	80000c88 <acquire>
    ticks++;
    800028c2:	0000a717          	auipc	a4,0xa
    800028c6:	63670713          	addi	a4,a4,1590 # 8000cef8 <ticks>
    800028ca:	431c                	lw	a5,0(a4)
    800028cc:	2785                	addiw	a5,a5,1
    800028ce:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800028d0:	853a                	mv	a0,a4
    800028d2:	865ff0ef          	jal	80002136 <wakeup>
    release(&tickslock);
    800028d6:	0001a517          	auipc	a0,0x1a
    800028da:	47250513          	addi	a0,a0,1138 # 8001cd48 <tickslock>
    800028de:	c76fe0ef          	jal	80000d54 <release>
    800028e2:	bf6d                	j	8000289c <clockintr+0xe>

00000000800028e4 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    800028e4:	1101                	addi	sp,sp,-32
    800028e6:	ec06                	sd	ra,24(sp)
    800028e8:	e822                	sd	s0,16(sp)
    800028ea:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    800028ec:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    800028f0:	57fd                	li	a5,-1
    800028f2:	17fe                	slli	a5,a5,0x3f
    800028f4:	07a5                	addi	a5,a5,9
    800028f6:	00f70c63          	beq	a4,a5,8000290e <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    800028fa:	57fd                	li	a5,-1
    800028fc:	17fe                	slli	a5,a5,0x3f
    800028fe:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80002900:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    80002902:	04f70863          	beq	a4,a5,80002952 <devintr+0x6e>
  }
}
    80002906:	60e2                	ld	ra,24(sp)
    80002908:	6442                	ld	s0,16(sp)
    8000290a:	6105                	addi	sp,sp,32
    8000290c:	8082                	ret
    8000290e:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002910:	01f030ef          	jal	8000612e <plic_claim>
    80002914:	872a                	mv	a4,a0
    80002916:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80002918:	47a9                	li	a5,10
    8000291a:	00f50963          	beq	a0,a5,8000292c <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    8000291e:	4785                	li	a5,1
    80002920:	00f50963          	beq	a0,a5,80002932 <devintr+0x4e>
    return 1;
    80002924:	4505                	li	a0,1
    } else if (irq) {
    80002926:	eb09                	bnez	a4,80002938 <devintr+0x54>
    80002928:	64a2                	ld	s1,8(sp)
    8000292a:	bff1                	j	80002906 <devintr+0x22>
      uartintr();
    8000292c:	8e4fe0ef          	jal	80000a10 <uartintr>
    if (irq)
    80002930:	a819                	j	80002946 <devintr+0x62>
      virtio_disk_intr();
    80002932:	521030ef          	jal	80006652 <virtio_disk_intr>
    if (irq)
    80002936:	a801                	j	80002946 <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    80002938:	85ba                	mv	a1,a4
    8000293a:	00007517          	auipc	a0,0x7
    8000293e:	93e50513          	addi	a0,a0,-1730 # 80009278 <etext+0x278>
    80002942:	bebfd0ef          	jal	8000052c <printk>
      plic_complete(irq);
    80002946:	8526                	mv	a0,s1
    80002948:	009030ef          	jal	80006150 <plic_complete>
    return 1;
    8000294c:	4505                	li	a0,1
    8000294e:	64a2                	ld	s1,8(sp)
    80002950:	bf5d                	j	80002906 <devintr+0x22>
    clockintr();
    80002952:	f3dff0ef          	jal	8000288e <clockintr>
    return 2;
    80002956:	4509                	li	a0,2
    80002958:	b77d                	j	80002906 <devintr+0x22>

000000008000295a <usertrap>:
{
    8000295a:	1101                	addi	sp,sp,-32
    8000295c:	ec06                	sd	ra,24(sp)
    8000295e:	e822                	sd	s0,16(sp)
    80002960:	e426                	sd	s1,8(sp)
    80002962:	e04a                	sd	s2,0(sp)
    80002964:	1000                	addi	s0,sp,32
  __atomic_fetch_add(&tlb_ctx_flushes, n, __ATOMIC_RELAXED);
    80002966:	0000a797          	auipc	a5,0xa
    8000296a:	57a78793          	addi	a5,a5,1402 # 8000cee0 <tlb_ctx_flushes>
    8000296e:	4709                	li	a4,2
    80002970:	00e7b02f          	amoadd.d	zero,a4,(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002974:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    80002978:	1007f793          	andi	a5,a5,256
    8000297c:	eba5                	bnez	a5,800029ec <usertrap+0x92>
  asm volatile("csrw stvec, %0" : : "r"(x));
    8000297e:	00003797          	auipc	a5,0x3
    80002982:	70278793          	addi	a5,a5,1794 # 80006080 <kernelvec>
    80002986:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    8000298a:	8caff0ef          	jal	80001a54 <myproc>
    8000298e:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002990:	655c                	ld	a5,136(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002992:	14102773          	csrr	a4,sepc
    80002996:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    80002998:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    8000299c:	47a1                	li	a5,8
    8000299e:	04f70d63          	beq	a4,a5,800029f8 <usertrap+0x9e>
  } else if ((which_dev = devintr()) != 0) {
    800029a2:	f43ff0ef          	jal	800028e4 <devintr>
    800029a6:	892a                	mv	s2,a0
    800029a8:	e525                	bnez	a0,80002a10 <usertrap+0xb6>
    800029aa:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800029ae:	47bd                	li	a5,15
    800029b0:	08f70e63          	beq	a4,a5,80002a4c <usertrap+0xf2>
    800029b4:	14202773          	csrr	a4,scause
    800029b8:	47b5                	li	a5,13
    800029ba:	08f70963          	beq	a4,a5,80002a4c <usertrap+0xf2>
    800029be:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800029c2:	50f0                	lw	a2,100(s1)
    800029c4:	00007517          	auipc	a0,0x7
    800029c8:	8f450513          	addi	a0,a0,-1804 # 800092b8 <etext+0x2b8>
    800029cc:	b61fd0ef          	jal	8000052c <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800029d0:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800029d4:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800029d8:	00007517          	auipc	a0,0x7
    800029dc:	91050513          	addi	a0,a0,-1776 # 800092e8 <etext+0x2e8>
    800029e0:	b4dfd0ef          	jal	8000052c <printk>
    setkilled(p);
    800029e4:	8526                	mv	a0,s1
    800029e6:	929ff0ef          	jal	8000230e <setkilled>
    800029ea:	a01d                	j	80002a10 <usertrap+0xb6>
    panic("usertrap: not from user mode");
    800029ec:	00007517          	auipc	a0,0x7
    800029f0:	8ac50513          	addi	a0,a0,-1876 # 80009298 <etext+0x298>
    800029f4:	e63fd0ef          	jal	80000856 <panic>
    if (killed(p))
    800029f8:	94dff0ef          	jal	80002344 <killed>
    800029fc:	e521                	bnez	a0,80002a44 <usertrap+0xea>
    p->trapframe->epc += 4;
    800029fe:	64d8                	ld	a4,136(s1)
    80002a00:	6f1c                	ld	a5,24(a4)
    80002a02:	0791                	addi	a5,a5,4
    80002a04:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80002a06:	10016073          	csrsi	sstatus,2
    syscall();
    80002a0a:	296000ef          	jal	80002ca0 <syscall>
  int which_dev = 0;
    80002a0e:	4901                	li	s2,0
  if (killed(p))
    80002a10:	8526                	mv	a0,s1
    80002a12:	933ff0ef          	jal	80002344 <killed>
    80002a16:	e921                	bnez	a0,80002a66 <usertrap+0x10c>
  if (p->paused)
    80002a18:	4cfc                	lw	a5,92(s1)
    80002a1a:	ebb1                	bnez	a5,80002a6e <usertrap+0x114>
  else if (which_dev == 2)
    80002a1c:	4789                	li	a5,2
    80002a1e:	04f90b63          	beq	s2,a5,80002a74 <usertrap+0x11a>
  if (killed(p))
    80002a22:	8526                	mv	a0,s1
    80002a24:	921ff0ef          	jal	80002344 <killed>
    80002a28:	e929                	bnez	a0,80002a7a <usertrap+0x120>
  prepare_return();
    80002a2a:	de3ff0ef          	jal	8000280c <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002a2e:	60c8                	ld	a0,128(s1)
    80002a30:	8131                	srli	a0,a0,0xc
}
    80002a32:	57fd                	li	a5,-1
    80002a34:	17fe                	slli	a5,a5,0x3f
    80002a36:	8d5d                	or	a0,a0,a5
    80002a38:	60e2                	ld	ra,24(sp)
    80002a3a:	6442                	ld	s0,16(sp)
    80002a3c:	64a2                	ld	s1,8(sp)
    80002a3e:	6902                	ld	s2,0(sp)
    80002a40:	6105                	addi	sp,sp,32
    80002a42:	8082                	ret
      kexit(-1);
    80002a44:	557d                	li	a0,-1
    80002a46:	facff0ef          	jal	800021f2 <kexit>
    80002a4a:	bf55                	j	800029fe <usertrap+0xa4>
  asm volatile("csrr %0, stval" : "=r"(x));
    80002a4c:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80002a50:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80002a54:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80002a56:	0016b693          	seqz	a3,a3
    80002a5a:	7cac                	ld	a1,120(s1)
    80002a5c:	60c8                	ld	a0,128(s1)
    80002a5e:	bcdfe0ef          	jal	8000162a <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002a62:	f55d                	bnez	a0,80002a10 <usertrap+0xb6>
    80002a64:	bfa9                	j	800029be <usertrap+0x64>
    kexit(-1);
    80002a66:	557d                	li	a0,-1
    80002a68:	f8aff0ef          	jal	800021f2 <kexit>
    80002a6c:	b775                	j	80002a18 <usertrap+0xbe>
    pause_yield();
    80002a6e:	e2aff0ef          	jal	80002098 <pause_yield>
    80002a72:	bf45                	j	80002a22 <usertrap+0xc8>
    yield();
    80002a74:	df8ff0ef          	jal	8000206c <yield>
    80002a78:	b76d                	j	80002a22 <usertrap+0xc8>
    kexit(-1);
    80002a7a:	557d                	li	a0,-1
    80002a7c:	f76ff0ef          	jal	800021f2 <kexit>
    80002a80:	b76d                	j	80002a2a <usertrap+0xd0>

0000000080002a82 <kerneltrap>:
{
    80002a82:	7179                	addi	sp,sp,-48
    80002a84:	f406                	sd	ra,40(sp)
    80002a86:	f022                	sd	s0,32(sp)
    80002a88:	ec26                	sd	s1,24(sp)
    80002a8a:	e84a                	sd	s2,16(sp)
    80002a8c:	e44e                	sd	s3,8(sp)
    80002a8e:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002a90:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002a94:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    80002a98:	142027f3          	csrr	a5,scause
    80002a9c:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    80002a9e:	1004f793          	andi	a5,s1,256
    80002aa2:	c795                	beqz	a5,80002ace <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002aa4:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002aa8:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    80002aaa:	eb85                	bnez	a5,80002ada <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    80002aac:	e39ff0ef          	jal	800028e4 <devintr>
    80002ab0:	c91d                	beqz	a0,80002ae6 <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    80002ab2:	4789                	li	a5,2
    80002ab4:	04f50a63          	beq	a0,a5,80002b08 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002ab8:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80002abc:	10049073          	csrw	sstatus,s1
}
    80002ac0:	70a2                	ld	ra,40(sp)
    80002ac2:	7402                	ld	s0,32(sp)
    80002ac4:	64e2                	ld	s1,24(sp)
    80002ac6:	6942                	ld	s2,16(sp)
    80002ac8:	69a2                	ld	s3,8(sp)
    80002aca:	6145                	addi	sp,sp,48
    80002acc:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002ace:	00007517          	auipc	a0,0x7
    80002ad2:	84250513          	addi	a0,a0,-1982 # 80009310 <etext+0x310>
    80002ad6:	d81fd0ef          	jal	80000856 <panic>
    panic("kerneltrap: interrupts enabled");
    80002ada:	00007517          	auipc	a0,0x7
    80002ade:	85e50513          	addi	a0,a0,-1954 # 80009338 <etext+0x338>
    80002ae2:	d75fd0ef          	jal	80000856 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002ae6:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002aea:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80002aee:	85ce                	mv	a1,s3
    80002af0:	00007517          	auipc	a0,0x7
    80002af4:	86850513          	addi	a0,a0,-1944 # 80009358 <etext+0x358>
    80002af8:	a35fd0ef          	jal	8000052c <printk>
    panic("kerneltrap");
    80002afc:	00007517          	auipc	a0,0x7
    80002b00:	88450513          	addi	a0,a0,-1916 # 80009380 <etext+0x380>
    80002b04:	d53fd0ef          	jal	80000856 <panic>
  if (which_dev == 2 && myproc() != 0)
    80002b08:	f4dfe0ef          	jal	80001a54 <myproc>
    80002b0c:	d555                	beqz	a0,80002ab8 <kerneltrap+0x36>
    yield();
    80002b0e:	d5eff0ef          	jal	8000206c <yield>
    80002b12:	b75d                	j	80002ab8 <kerneltrap+0x36>

0000000080002b14 <read_supervisor_csrs>:

/* MODULE 9: CSR Dump */
void
read_supervisor_csrs(struct csr_dump *out)
{
    80002b14:	1141                	addi	sp,sp,-16
    80002b16:	e406                	sd	ra,8(sp)
    80002b18:	e022                	sd	s0,0(sp)
    80002b1a:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002b1c:	100027f3          	csrr	a5,sstatus
  out->sstatus = r_sstatus();
    80002b20:	e11c                	sd	a5,0(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    80002b22:	180027f3          	csrr	a5,satp
  out->satp = r_satp();
    80002b26:	e51c                	sd	a5,8(a0)
  asm volatile("csrr %0, scause" : "=r"(x));
    80002b28:	142027f3          	csrr	a5,scause
  out->scause = r_scause();
    80002b2c:	e91c                	sd	a5,16(a0)
  asm volatile("csrr %0, stval" : "=r"(x));
    80002b2e:	143027f3          	csrr	a5,stval
  out->stval = r_stval();
    80002b32:	ed1c                	sd	a5,24(a0)
  asm volatile("csrr %0, sie" : "=r"(x));
    80002b34:	104027f3          	csrr	a5,sie
  out->sie = r_sie();
    80002b38:	f11c                	sd	a5,32(a0)
  asm volatile("csrr %0, sip" : "=r"(x));
    80002b3a:	144027f3          	csrr	a5,sip
  out->sip = r_sip();
    80002b3e:	f51c                	sd	a5,40(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002b40:	141027f3          	csrr	a5,sepc
  out->sepc = r_sepc();
    80002b44:	f91c                	sd	a5,48(a0)
  asm volatile("csrr %0, stvec" : "=r"(x));
    80002b46:	105027f3          	csrr	a5,stvec
  out->stvec = r_stvec();
    80002b4a:	fd1c                	sd	a5,56(a0)
}
    80002b4c:	60a2                	ld	ra,8(sp)
    80002b4e:	6402                	ld	s0,0(sp)
    80002b50:	0141                	addi	sp,sp,16
    80002b52:	8082                	ret

0000000080002b54 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002b54:	1101                	addi	sp,sp,-32
    80002b56:	ec06                	sd	ra,24(sp)
    80002b58:	e822                	sd	s0,16(sp)
    80002b5a:	e426                	sd	s1,8(sp)
    80002b5c:	1000                	addi	s0,sp,32
    80002b5e:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002b60:	ef5fe0ef          	jal	80001a54 <myproc>
  switch (n) {
    80002b64:	4795                	li	a5,5
    80002b66:	0497e163          	bltu	a5,s1,80002ba8 <argraw+0x54>
    80002b6a:	048a                	slli	s1,s1,0x2
    80002b6c:	00007717          	auipc	a4,0x7
    80002b70:	c7c70713          	addi	a4,a4,-900 # 800097e8 <states.0+0x38>
    80002b74:	94ba                	add	s1,s1,a4
    80002b76:	409c                	lw	a5,0(s1)
    80002b78:	97ba                	add	a5,a5,a4
    80002b7a:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002b7c:	655c                	ld	a5,136(a0)
    80002b7e:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002b80:	60e2                	ld	ra,24(sp)
    80002b82:	6442                	ld	s0,16(sp)
    80002b84:	64a2                	ld	s1,8(sp)
    80002b86:	6105                	addi	sp,sp,32
    80002b88:	8082                	ret
    return p->trapframe->a1;
    80002b8a:	655c                	ld	a5,136(a0)
    80002b8c:	7fa8                	ld	a0,120(a5)
    80002b8e:	bfcd                	j	80002b80 <argraw+0x2c>
    return p->trapframe->a2;
    80002b90:	655c                	ld	a5,136(a0)
    80002b92:	63c8                	ld	a0,128(a5)
    80002b94:	b7f5                	j	80002b80 <argraw+0x2c>
    return p->trapframe->a3;
    80002b96:	655c                	ld	a5,136(a0)
    80002b98:	67c8                	ld	a0,136(a5)
    80002b9a:	b7dd                	j	80002b80 <argraw+0x2c>
    return p->trapframe->a4;
    80002b9c:	655c                	ld	a5,136(a0)
    80002b9e:	6bc8                	ld	a0,144(a5)
    80002ba0:	b7c5                	j	80002b80 <argraw+0x2c>
    return p->trapframe->a5;
    80002ba2:	655c                	ld	a5,136(a0)
    80002ba4:	6fc8                	ld	a0,152(a5)
    80002ba6:	bfe9                	j	80002b80 <argraw+0x2c>
  panic("argraw");
    80002ba8:	00006517          	auipc	a0,0x6
    80002bac:	7e850513          	addi	a0,a0,2024 # 80009390 <etext+0x390>
    80002bb0:	ca7fd0ef          	jal	80000856 <panic>

0000000080002bb4 <fetchaddr>:
{
    80002bb4:	1101                	addi	sp,sp,-32
    80002bb6:	ec06                	sd	ra,24(sp)
    80002bb8:	e822                	sd	s0,16(sp)
    80002bba:	e426                	sd	s1,8(sp)
    80002bbc:	e04a                	sd	s2,0(sp)
    80002bbe:	1000                	addi	s0,sp,32
    80002bc0:	84aa                	mv	s1,a0
    80002bc2:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002bc4:	e91fe0ef          	jal	80001a54 <myproc>
  if (addr >= p->sz ||
    80002bc8:	7d2c                	ld	a1,120(a0)
    80002bca:	02b4f663          	bgeu	s1,a1,80002bf6 <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002bce:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80002bd2:	02f5e463          	bltu	a1,a5,80002bfa <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002bd6:	4721                	li	a4,8
    80002bd8:	86a6                	mv	a3,s1
    80002bda:	864a                	mv	a2,s2
    80002bdc:	6148                	ld	a0,128(a0)
    80002bde:	b8ffe0ef          	jal	8000176c <copyin>
    80002be2:	00a03533          	snez	a0,a0
    80002be6:	40a0053b          	negw	a0,a0
}
    80002bea:	60e2                	ld	ra,24(sp)
    80002bec:	6442                	ld	s0,16(sp)
    80002bee:	64a2                	ld	s1,8(sp)
    80002bf0:	6902                	ld	s2,0(sp)
    80002bf2:	6105                	addi	sp,sp,32
    80002bf4:	8082                	ret
    return -1;
    80002bf6:	557d                	li	a0,-1
    80002bf8:	bfcd                	j	80002bea <fetchaddr+0x36>
    80002bfa:	557d                	li	a0,-1
    80002bfc:	b7fd                	j	80002bea <fetchaddr+0x36>

0000000080002bfe <fetchstr>:
{
    80002bfe:	7179                	addi	sp,sp,-48
    80002c00:	f406                	sd	ra,40(sp)
    80002c02:	f022                	sd	s0,32(sp)
    80002c04:	ec26                	sd	s1,24(sp)
    80002c06:	e84a                	sd	s2,16(sp)
    80002c08:	e44e                	sd	s3,8(sp)
    80002c0a:	1800                	addi	s0,sp,48
    80002c0c:	89aa                	mv	s3,a0
    80002c0e:	84ae                	mv	s1,a1
    80002c10:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002c12:	e43fe0ef          	jal	80001a54 <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80002c16:	874a                	mv	a4,s2
    80002c18:	86ce                	mv	a3,s3
    80002c1a:	8626                	mv	a2,s1
    80002c1c:	7d2c                	ld	a1,120(a0)
    80002c1e:	6148                	ld	a0,128(a0)
    80002c20:	be9fe0ef          	jal	80001808 <copyinstr>
    80002c24:	00054c63          	bltz	a0,80002c3c <fetchstr+0x3e>
  return strlen(buf);
    80002c28:	8526                	mv	a0,s1
    80002c2a:	afcfe0ef          	jal	80000f26 <strlen>
}
    80002c2e:	70a2                	ld	ra,40(sp)
    80002c30:	7402                	ld	s0,32(sp)
    80002c32:	64e2                	ld	s1,24(sp)
    80002c34:	6942                	ld	s2,16(sp)
    80002c36:	69a2                	ld	s3,8(sp)
    80002c38:	6145                	addi	sp,sp,48
    80002c3a:	8082                	ret
    return -1;
    80002c3c:	557d                	li	a0,-1
    80002c3e:	bfc5                	j	80002c2e <fetchstr+0x30>

0000000080002c40 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002c40:	1101                	addi	sp,sp,-32
    80002c42:	ec06                	sd	ra,24(sp)
    80002c44:	e822                	sd	s0,16(sp)
    80002c46:	e426                	sd	s1,8(sp)
    80002c48:	1000                	addi	s0,sp,32
    80002c4a:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002c4c:	f09ff0ef          	jal	80002b54 <argraw>
    80002c50:	c088                	sw	a0,0(s1)
}
    80002c52:	60e2                	ld	ra,24(sp)
    80002c54:	6442                	ld	s0,16(sp)
    80002c56:	64a2                	ld	s1,8(sp)
    80002c58:	6105                	addi	sp,sp,32
    80002c5a:	8082                	ret

0000000080002c5c <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002c5c:	1101                	addi	sp,sp,-32
    80002c5e:	ec06                	sd	ra,24(sp)
    80002c60:	e822                	sd	s0,16(sp)
    80002c62:	e426                	sd	s1,8(sp)
    80002c64:	1000                	addi	s0,sp,32
    80002c66:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002c68:	eedff0ef          	jal	80002b54 <argraw>
    80002c6c:	e088                	sd	a0,0(s1)
}
    80002c6e:	60e2                	ld	ra,24(sp)
    80002c70:	6442                	ld	s0,16(sp)
    80002c72:	64a2                	ld	s1,8(sp)
    80002c74:	6105                	addi	sp,sp,32
    80002c76:	8082                	ret

0000000080002c78 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002c78:	1101                	addi	sp,sp,-32
    80002c7a:	ec06                	sd	ra,24(sp)
    80002c7c:	e822                	sd	s0,16(sp)
    80002c7e:	e426                	sd	s1,8(sp)
    80002c80:	e04a                	sd	s2,0(sp)
    80002c82:	1000                	addi	s0,sp,32
    80002c84:	892e                	mv	s2,a1
    80002c86:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002c88:	ecdff0ef          	jal	80002b54 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002c8c:	8626                	mv	a2,s1
    80002c8e:	85ca                	mv	a1,s2
    80002c90:	f6fff0ef          	jal	80002bfe <fetchstr>
}
    80002c94:	60e2                	ld	ra,24(sp)
    80002c96:	6442                	ld	s0,16(sp)
    80002c98:	64a2                	ld	s1,8(sp)
    80002c9a:	6902                	ld	s2,0(sp)
    80002c9c:	6105                	addi	sp,sp,32
    80002c9e:	8082                	ret

0000000080002ca0 <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80002ca0:	1101                	addi	sp,sp,-32
    80002ca2:	ec06                	sd	ra,24(sp)
    80002ca4:	e822                	sd	s0,16(sp)
    80002ca6:	e426                	sd	s1,8(sp)
    80002ca8:	e04a                	sd	s2,0(sp)
    80002caa:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002cac:	da9fe0ef          	jal	80001a54 <myproc>
    80002cb0:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002cb2:	08853903          	ld	s2,136(a0)
    80002cb6:	0a893783          	ld	a5,168(s2)
    80002cba:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002cbe:	37fd                	addiw	a5,a5,-1
    80002cc0:	02400713          	li	a4,36
    80002cc4:	00f76f63          	bltu	a4,a5,80002ce2 <syscall+0x42>
    80002cc8:	00369713          	slli	a4,a3,0x3
    80002ccc:	00007797          	auipc	a5,0x7
    80002cd0:	b3478793          	addi	a5,a5,-1228 # 80009800 <syscalls>
    80002cd4:	97ba                	add	a5,a5,a4
    80002cd6:	639c                	ld	a5,0(a5)
    80002cd8:	c789                	beqz	a5,80002ce2 <syscall+0x42>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002cda:	9782                	jalr	a5
    80002cdc:	06a93823          	sd	a0,112(s2)
    80002ce0:	a829                	j	80002cfa <syscall+0x5a>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80002ce2:	18848613          	addi	a2,s1,392
    80002ce6:	50ec                	lw	a1,100(s1)
    80002ce8:	00006517          	auipc	a0,0x6
    80002cec:	6b050513          	addi	a0,a0,1712 # 80009398 <etext+0x398>
    80002cf0:	83dfd0ef          	jal	8000052c <printk>
    p->trapframe->a0 = -1;
    80002cf4:	64dc                	ld	a5,136(s1)
    80002cf6:	577d                	li	a4,-1
    80002cf8:	fbb8                	sd	a4,112(a5)
  }
}
    80002cfa:	60e2                	ld	ra,24(sp)
    80002cfc:	6442                	ld	s0,16(sp)
    80002cfe:	64a2                	ld	s1,8(sp)
    80002d00:	6902                	ld	s2,0(sp)
    80002d02:	6105                	addi	sp,sp,32
    80002d04:	8082                	ret

0000000080002d06 <sys_exit>:
#include "klog.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002d06:	1101                	addi	sp,sp,-32
    80002d08:	ec06                	sd	ra,24(sp)
    80002d0a:	e822                	sd	s0,16(sp)
    80002d0c:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002d0e:	fec40593          	addi	a1,s0,-20
    80002d12:	4501                	li	a0,0
    80002d14:	f2dff0ef          	jal	80002c40 <argint>
  kexit(n);
    80002d18:	fec42503          	lw	a0,-20(s0)
    80002d1c:	cd6ff0ef          	jal	800021f2 <kexit>
  return 0; // not reached
}
    80002d20:	4501                	li	a0,0
    80002d22:	60e2                	ld	ra,24(sp)
    80002d24:	6442                	ld	s0,16(sp)
    80002d26:	6105                	addi	sp,sp,32
    80002d28:	8082                	ret

0000000080002d2a <sys_getpid>:

uint64
sys_getpid(void)
{
    80002d2a:	1141                	addi	sp,sp,-16
    80002d2c:	e406                	sd	ra,8(sp)
    80002d2e:	e022                	sd	s0,0(sp)
    80002d30:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002d32:	d23fe0ef          	jal	80001a54 <myproc>
}
    80002d36:	5168                	lw	a0,100(a0)
    80002d38:	60a2                	ld	ra,8(sp)
    80002d3a:	6402                	ld	s0,0(sp)
    80002d3c:	0141                	addi	sp,sp,16
    80002d3e:	8082                	ret

0000000080002d40 <sys_fork>:

uint64
sys_fork(void)
{
    80002d40:	1141                	addi	sp,sp,-16
    80002d42:	e406                	sd	ra,8(sp)
    80002d44:	e022                	sd	s0,0(sp)
    80002d46:	0800                	addi	s0,sp,16
  return kfork();
    80002d48:	89eff0ef          	jal	80001de6 <kfork>
}
    80002d4c:	60a2                	ld	ra,8(sp)
    80002d4e:	6402                	ld	s0,0(sp)
    80002d50:	0141                	addi	sp,sp,16
    80002d52:	8082                	ret

0000000080002d54 <sys_wait>:

uint64
sys_wait(void)
{
    80002d54:	1101                	addi	sp,sp,-32
    80002d56:	ec06                	sd	ra,24(sp)
    80002d58:	e822                	sd	s0,16(sp)
    80002d5a:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002d5c:	fe840593          	addi	a1,s0,-24
    80002d60:	4501                	li	a0,0
    80002d62:	efbff0ef          	jal	80002c5c <argaddr>
  return kwait(p);
    80002d66:	fe843503          	ld	a0,-24(s0)
    80002d6a:	e04ff0ef          	jal	8000236e <kwait>
}
    80002d6e:	60e2                	ld	ra,24(sp)
    80002d70:	6442                	ld	s0,16(sp)
    80002d72:	6105                	addi	sp,sp,32
    80002d74:	8082                	ret

0000000080002d76 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002d76:	7179                	addi	sp,sp,-48
    80002d78:	f406                	sd	ra,40(sp)
    80002d7a:	f022                	sd	s0,32(sp)
    80002d7c:	ec26                	sd	s1,24(sp)
    80002d7e:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002d80:	fd840593          	addi	a1,s0,-40
    80002d84:	4501                	li	a0,0
    80002d86:	ebbff0ef          	jal	80002c40 <argint>
  argint(1, &t);
    80002d8a:	fdc40593          	addi	a1,s0,-36
    80002d8e:	4505                	li	a0,1
    80002d90:	eb1ff0ef          	jal	80002c40 <argint>
  addr = myproc()->sz;
    80002d94:	cc1fe0ef          	jal	80001a54 <myproc>
    80002d98:	7d24                	ld	s1,120(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002d9a:	fdc42703          	lw	a4,-36(s0)
    80002d9e:	4785                	li	a5,1
    80002da0:	02f70763          	beq	a4,a5,80002dce <sys_sbrk+0x58>
    80002da4:	fd842783          	lw	a5,-40(s0)
    80002da8:	0207c363          	bltz	a5,80002dce <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002dac:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80002dae:	02000737          	lui	a4,0x2000
    80002db2:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002db4:	0736                	slli	a4,a4,0xd
    80002db6:	02f76a63          	bltu	a4,a5,80002dea <sys_sbrk+0x74>
    80002dba:	0297e863          	bltu	a5,s1,80002dea <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002dbe:	c97fe0ef          	jal	80001a54 <myproc>
    80002dc2:	fd842703          	lw	a4,-40(s0)
    80002dc6:	7d3c                	ld	a5,120(a0)
    80002dc8:	97ba                	add	a5,a5,a4
    80002dca:	fd3c                	sd	a5,120(a0)
    80002dcc:	a039                	j	80002dda <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80002dce:	fd842503          	lw	a0,-40(s0)
    80002dd2:	fb3fe0ef          	jal	80001d84 <growproc>
    80002dd6:	00054863          	bltz	a0,80002de6 <sys_sbrk+0x70>
  }
  return addr;
}
    80002dda:	8526                	mv	a0,s1
    80002ddc:	70a2                	ld	ra,40(sp)
    80002dde:	7402                	ld	s0,32(sp)
    80002de0:	64e2                	ld	s1,24(sp)
    80002de2:	6145                	addi	sp,sp,48
    80002de4:	8082                	ret
      return -1;
    80002de6:	54fd                	li	s1,-1
    80002de8:	bfcd                	j	80002dda <sys_sbrk+0x64>
      return -1;
    80002dea:	54fd                	li	s1,-1
    80002dec:	b7fd                	j	80002dda <sys_sbrk+0x64>

0000000080002dee <sys_pause>:

uint64
sys_pause(void)
{
    80002dee:	7139                	addi	sp,sp,-64
    80002df0:	fc06                	sd	ra,56(sp)
    80002df2:	f822                	sd	s0,48(sp)
    80002df4:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002df6:	fcc40593          	addi	a1,s0,-52
    80002dfa:	4501                	li	a0,0
    80002dfc:	e45ff0ef          	jal	80002c40 <argint>
  if (n < 0)
    80002e00:	fcc42783          	lw	a5,-52(s0)
    80002e04:	0807c063          	bltz	a5,80002e84 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002e08:	0001a517          	auipc	a0,0x1a
    80002e0c:	f4050513          	addi	a0,a0,-192 # 8001cd48 <tickslock>
    80002e10:	e79fd0ef          	jal	80000c88 <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80002e14:	fcc42783          	lw	a5,-52(s0)
    80002e18:	cbb9                	beqz	a5,80002e6e <sys_pause+0x80>
    80002e1a:	f426                	sd	s1,40(sp)
    80002e1c:	f04a                	sd	s2,32(sp)
    80002e1e:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002e20:	0000a997          	auipc	s3,0xa
    80002e24:	0d89a983          	lw	s3,216(s3) # 8000cef8 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002e28:	0000a917          	auipc	s2,0xa
    80002e2c:	0d090913          	addi	s2,s2,208 # 8000cef8 <ticks>
    release(&tickslock);
    80002e30:	0001a497          	auipc	s1,0x1a
    80002e34:	f1848493          	addi	s1,s1,-232 # 8001cd48 <tickslock>
    if (killed(myproc())) {
    80002e38:	c1dfe0ef          	jal	80001a54 <myproc>
    80002e3c:	d08ff0ef          	jal	80002344 <killed>
    80002e40:	e529                	bnez	a0,80002e8a <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002e42:	854a                	mv	a0,s2
    80002e44:	a86ff0ef          	jal	800020ca <sleep_prepare>
    release(&tickslock);
    80002e48:	8526                	mv	a0,s1
    80002e4a:	f0bfd0ef          	jal	80000d54 <release>
    sleep();
    80002e4e:	ab8ff0ef          	jal	80002106 <sleep>
    acquire(&tickslock);
    80002e52:	8526                	mv	a0,s1
    80002e54:	e35fd0ef          	jal	80000c88 <acquire>
  while (ticks - ticks0 < n) {
    80002e58:	00092783          	lw	a5,0(s2)
    80002e5c:	413787bb          	subw	a5,a5,s3
    80002e60:	fcc42703          	lw	a4,-52(s0)
    80002e64:	fce7eae3          	bltu	a5,a4,80002e38 <sys_pause+0x4a>
    80002e68:	74a2                	ld	s1,40(sp)
    80002e6a:	7902                	ld	s2,32(sp)
    80002e6c:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002e6e:	0001a517          	auipc	a0,0x1a
    80002e72:	eda50513          	addi	a0,a0,-294 # 8001cd48 <tickslock>
    80002e76:	edffd0ef          	jal	80000d54 <release>
  return 0;
    80002e7a:	4501                	li	a0,0
}
    80002e7c:	70e2                	ld	ra,56(sp)
    80002e7e:	7442                	ld	s0,48(sp)
    80002e80:	6121                	addi	sp,sp,64
    80002e82:	8082                	ret
    n = 0;
    80002e84:	fc042623          	sw	zero,-52(s0)
    80002e88:	b741                	j	80002e08 <sys_pause+0x1a>
      release(&tickslock);
    80002e8a:	0001a517          	auipc	a0,0x1a
    80002e8e:	ebe50513          	addi	a0,a0,-322 # 8001cd48 <tickslock>
    80002e92:	ec3fd0ef          	jal	80000d54 <release>
      return -1;
    80002e96:	557d                	li	a0,-1
    80002e98:	74a2                	ld	s1,40(sp)
    80002e9a:	7902                	ld	s2,32(sp)
    80002e9c:	69e2                	ld	s3,24(sp)
    80002e9e:	bff9                	j	80002e7c <sys_pause+0x8e>

0000000080002ea0 <sys_kill>:

uint64
sys_kill(void)
{
    80002ea0:	1101                	addi	sp,sp,-32
    80002ea2:	ec06                	sd	ra,24(sp)
    80002ea4:	e822                	sd	s0,16(sp)
    80002ea6:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002ea8:	fec40593          	addi	a1,s0,-20
    80002eac:	4501                	li	a0,0
    80002eae:	d93ff0ef          	jal	80002c40 <argint>
  return kkill(pid);
    80002eb2:	fec42503          	lw	a0,-20(s0)
    80002eb6:	be8ff0ef          	jal	8000229e <kkill>
}
    80002eba:	60e2                	ld	ra,24(sp)
    80002ebc:	6442                	ld	s0,16(sp)
    80002ebe:	6105                	addi	sp,sp,32
    80002ec0:	8082                	ret

0000000080002ec2 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002ec2:	1101                	addi	sp,sp,-32
    80002ec4:	ec06                	sd	ra,24(sp)
    80002ec6:	e822                	sd	s0,16(sp)
    80002ec8:	e426                	sd	s1,8(sp)
    80002eca:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002ecc:	0001a517          	auipc	a0,0x1a
    80002ed0:	e7c50513          	addi	a0,a0,-388 # 8001cd48 <tickslock>
    80002ed4:	db5fd0ef          	jal	80000c88 <acquire>
  xticks = ticks;
    80002ed8:	0000a797          	auipc	a5,0xa
    80002edc:	0207a783          	lw	a5,32(a5) # 8000cef8 <ticks>
    80002ee0:	84be                	mv	s1,a5
  release(&tickslock);
    80002ee2:	0001a517          	auipc	a0,0x1a
    80002ee6:	e6650513          	addi	a0,a0,-410 # 8001cd48 <tickslock>
    80002eea:	e6bfd0ef          	jal	80000d54 <release>
  return xticks;
}
    80002eee:	02049513          	slli	a0,s1,0x20
    80002ef2:	9101                	srli	a0,a0,0x20
    80002ef4:	60e2                	ld	ra,24(sp)
    80002ef6:	6442                	ld	s0,16(sp)
    80002ef8:	64a2                	ld	s1,8(sp)
    80002efa:	6105                	addi	sp,sp,32
    80002efc:	8082                	ret

0000000080002efe <sys_pause_proc>:

/* MODULE 1: Process Pause/Resume */
uint64
sys_pause_proc(void)
{
    80002efe:	1101                	addi	sp,sp,-32
    80002f00:	ec06                	sd	ra,24(sp)
    80002f02:	e822                	sd	s0,16(sp)
    80002f04:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002f06:	fec40593          	addi	a1,s0,-20
    80002f0a:	4501                	li	a0,0
    80002f0c:	d35ff0ef          	jal	80002c40 <argint>
  return kpause_proc(pid);
    80002f10:	fec42503          	lw	a0,-20(s0)
    80002f14:	ea0ff0ef          	jal	800025b4 <kpause_proc>
}
    80002f18:	60e2                	ld	ra,24(sp)
    80002f1a:	6442                	ld	s0,16(sp)
    80002f1c:	6105                	addi	sp,sp,32
    80002f1e:	8082                	ret

0000000080002f20 <sys_resume_proc>:

uint64
sys_resume_proc(void)
{
    80002f20:	1101                	addi	sp,sp,-32
    80002f22:	ec06                	sd	ra,24(sp)
    80002f24:	e822                	sd	s0,16(sp)
    80002f26:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002f28:	fec40593          	addi	a1,s0,-20
    80002f2c:	4501                	li	a0,0
    80002f2e:	d13ff0ef          	jal	80002c40 <argint>
  return kresume_proc(pid);
    80002f32:	fec42503          	lw	a0,-20(s0)
    80002f36:	fb6ff0ef          	jal	800026ec <kresume_proc>
}
    80002f3a:	60e2                	ld	ra,24(sp)
    80002f3c:	6442                	ld	s0,16(sp)
    80002f3e:	6105                	addi	sp,sp,32
    80002f40:	8082                	ret

0000000080002f42 <sys_shmget>:

/* MODULE 2: Shared Memory */
uint64
sys_shmget(void)
{
    80002f42:	1101                	addi	sp,sp,-32
    80002f44:	ec06                	sd	ra,24(sp)
    80002f46:	e822                	sd	s0,16(sp)
    80002f48:	1000                	addi	s0,sp,32
  int key, size;
  argint(0, &key);
    80002f4a:	fec40593          	addi	a1,s0,-20
    80002f4e:	4501                	li	a0,0
    80002f50:	cf1ff0ef          	jal	80002c40 <argint>
  argint(1, &size);
    80002f54:	fe840593          	addi	a1,s0,-24
    80002f58:	4505                	li	a0,1
    80002f5a:	ce7ff0ef          	jal	80002c40 <argint>
  return kshmget(key, size);
    80002f5e:	fe842583          	lw	a1,-24(s0)
    80002f62:	fec42503          	lw	a0,-20(s0)
    80002f66:	067030ef          	jal	800067cc <kshmget>
}
    80002f6a:	60e2                	ld	ra,24(sp)
    80002f6c:	6442                	ld	s0,16(sp)
    80002f6e:	6105                	addi	sp,sp,32
    80002f70:	8082                	ret

0000000080002f72 <sys_shmat>:

uint64
sys_shmat(void)
{
    80002f72:	1101                	addi	sp,sp,-32
    80002f74:	ec06                	sd	ra,24(sp)
    80002f76:	e822                	sd	s0,16(sp)
    80002f78:	1000                	addi	s0,sp,32
  int shmid;
  argint(0, &shmid);
    80002f7a:	fec40593          	addi	a1,s0,-20
    80002f7e:	4501                	li	a0,0
    80002f80:	cc1ff0ef          	jal	80002c40 <argint>
  return kshmat(shmid);
    80002f84:	fec42503          	lw	a0,-20(s0)
    80002f88:	16f030ef          	jal	800068f6 <kshmat>
}
    80002f8c:	60e2                	ld	ra,24(sp)
    80002f8e:	6442                	ld	s0,16(sp)
    80002f90:	6105                	addi	sp,sp,32
    80002f92:	8082                	ret

0000000080002f94 <sys_shmdt>:

uint64
sys_shmdt(void)
{
    80002f94:	1101                	addi	sp,sp,-32
    80002f96:	ec06                	sd	ra,24(sp)
    80002f98:	e822                	sd	s0,16(sp)
    80002f9a:	1000                	addi	s0,sp,32
  uint64 addr;
  argaddr(0, &addr);
    80002f9c:	fe840593          	addi	a1,s0,-24
    80002fa0:	4501                	li	a0,0
    80002fa2:	cbbff0ef          	jal	80002c5c <argaddr>
  return kshmdt(addr);
    80002fa6:	fe843503          	ld	a0,-24(s0)
    80002faa:	297030ef          	jal	80006a40 <kshmdt>
}
    80002fae:	60e2                	ld	ra,24(sp)
    80002fb0:	6442                	ld	s0,16(sp)
    80002fb2:	6105                	addi	sp,sp,32
    80002fb4:	8082                	ret

0000000080002fb6 <sys_klog>:

/* MODULE 4: Kernel Log Buffer (dmesg) */
uint64
sys_klog(void)
{
    80002fb6:	1101                	addi	sp,sp,-32
    80002fb8:	ec06                	sd	ra,24(sp)
    80002fba:	e822                	sd	s0,16(sp)
    80002fbc:	1000                	addi	s0,sp,32
  uint64 ubuf;
  int size;

  argaddr(0, &ubuf);
    80002fbe:	fe840593          	addi	a1,s0,-24
    80002fc2:	4501                	li	a0,0
    80002fc4:	c99ff0ef          	jal	80002c5c <argaddr>
  argint(1, &size);
    80002fc8:	fe440593          	addi	a1,s0,-28
    80002fcc:	4505                	li	a0,1
    80002fce:	c73ff0ef          	jal	80002c40 <argint>

  return klog_to_user(ubuf, size);
    80002fd2:	fe442583          	lw	a1,-28(s0)
    80002fd6:	fe843503          	ld	a0,-24(s0)
    80002fda:	60d030ef          	jal	80006de6 <klog_to_user>
}
    80002fde:	60e2                	ld	ra,24(sp)
    80002fe0:	6442                	ld	s0,16(sp)
    80002fe2:	6105                	addi	sp,sp,32
    80002fe4:	8082                	ret

0000000080002fe6 <sys_getuid>:

/* MODULE 5: User IDs and File Permissions */
uint64
sys_getuid(void)
{
    80002fe6:	1141                	addi	sp,sp,-16
    80002fe8:	e406                	sd	ra,8(sp)
    80002fea:	e022                	sd	s0,0(sp)
    80002fec:	0800                	addi	s0,sp,16
  return myproc()->uid;
    80002fee:	a67fe0ef          	jal	80001a54 <myproc>
}
    80002ff2:	1d852503          	lw	a0,472(a0)
    80002ff6:	60a2                	ld	ra,8(sp)
    80002ff8:	6402                	ld	s0,0(sp)
    80002ffa:	0141                	addi	sp,sp,16
    80002ffc:	8082                	ret

0000000080002ffe <sys_setuid>:

uint64
sys_setuid(void)
{
    80002ffe:	1101                	addi	sp,sp,-32
    80003000:	ec06                	sd	ra,24(sp)
    80003002:	e822                	sd	s0,16(sp)
    80003004:	1000                	addi	s0,sp,32
  int uid;
  argint(0, &uid);
    80003006:	fec40593          	addi	a1,s0,-20
    8000300a:	4501                	li	a0,0
    8000300c:	c35ff0ef          	jal	80002c40 <argint>

  if (uid < 0)
    80003010:	fec42783          	lw	a5,-20(s0)
    return -1;
    80003014:	557d                	li	a0,-1
  if (uid < 0)
    80003016:	0007ce63          	bltz	a5,80003032 <sys_setuid+0x34>

  struct proc *p = myproc();
    8000301a:	a3bfe0ef          	jal	80001a54 <myproc>

  // Root (UID 0) can change to any valid non-negative UID
  if (p->uid == 0) {
    8000301e:	1d852783          	lw	a5,472(a0)
    80003022:	cf81                	beqz	a5,8000303a <sys_setuid+0x3c>
    p->uid = uid;
    return 0;
  }

  // Non-root can only set to current UID (no-op success)
  if (p->uid == uid)
    80003024:	fec42503          	lw	a0,-20(s0)
    80003028:	8d1d                	sub	a0,a0,a5
    8000302a:	00a03533          	snez	a0,a0
    8000302e:	40a00533          	neg	a0,a0
    return 0;

  // Non-root denied assuming another UID
  return -1;
}
    80003032:	60e2                	ld	ra,24(sp)
    80003034:	6442                	ld	s0,16(sp)
    80003036:	6105                	addi	sp,sp,32
    80003038:	8082                	ret
    p->uid = uid;
    8000303a:	fec42783          	lw	a5,-20(s0)
    8000303e:	1cf52c23          	sw	a5,472(a0)
    return 0;
    80003042:	4501                	li	a0,0
    80003044:	b7fd                	j	80003032 <sys_setuid+0x34>

0000000080003046 <sys_gettime>:

/* MODULE 6: Real-Time Clock */
uint64
sys_gettime(void)
{
    80003046:	7179                	addi	sp,sp,-48
    80003048:	f406                	sd	ra,40(sp)
    8000304a:	f022                	sd	s0,32(sp)
    8000304c:	1800                	addi	s0,sp,48
  uint64 uaddr;
  struct rtc_time kt;

  argaddr(0, &uaddr);
    8000304e:	fe840593          	addi	a1,s0,-24
    80003052:	4501                	li	a0,0
    80003054:	c09ff0ef          	jal	80002c5c <argaddr>

  // Validate user-space pointer bounds against NULL, MAXVA, and wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct rtc_time))
    80003058:	fe843703          	ld	a4,-24(s0)
    8000305c:	177d                	addi	a4,a4,-1
    8000305e:	9c0007b7          	lui	a5,0x9c000
    80003062:	83e9                	srli	a5,a5,0x1a
    return -1;
    80003064:	557d                	li	a0,-1
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct rtc_time))
    80003066:	02e7e363          	bltu	a5,a4,8000308c <sys_gettime+0x46>

  if (rtc_get_time(&kt) < 0)
    8000306a:	fd040513          	addi	a0,s0,-48
    8000306e:	7ff030ef          	jal	8000706c <rtc_get_time>
    80003072:	87aa                	mv	a5,a0
    return -1;
    80003074:	557d                	li	a0,-1
  if (rtc_get_time(&kt) < 0)
    80003076:	0007cb63          	bltz	a5,8000308c <sys_gettime+0x46>

  if (either_copyout(1, uaddr, &kt, sizeof(kt)) < 0)
    8000307a:	46e1                	li	a3,24
    8000307c:	fd040613          	addi	a2,s0,-48
    80003080:	fe843583          	ld	a1,-24(s0)
    80003084:	4505                	li	a0,1
    80003086:	bf2ff0ef          	jal	80002478 <either_copyout>
    8000308a:	957d                	srai	a0,a0,0x3f
    return -1;

  return 0;
}
    8000308c:	70a2                	ld	ra,40(sp)
    8000308e:	7402                	ld	s0,32(sp)
    80003090:	6145                	addi	sp,sp,48
    80003092:	8082                	ret

0000000080003094 <sys_diskstat>:

/* MODULE 7: Virtio Disk Statistics */
uint64
sys_diskstat(void)
{
    80003094:	715d                	addi	sp,sp,-80
    80003096:	e486                	sd	ra,72(sp)
    80003098:	e0a2                	sd	s0,64(sp)
    8000309a:	0880                	addi	s0,sp,80
  uint64 uaddr;
  struct disk_stats kst;

  argaddr(0, &uaddr);
    8000309c:	fe840593          	addi	a1,s0,-24
    800030a0:	4501                	li	a0,0
    800030a2:	bbbff0ef          	jal	80002c5c <argaddr>

  // Validate user-space pointer bounds against NULL, MAXVA, and uint64 wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct disk_stats))
    800030a6:	fe843703          	ld	a4,-24(s0)
    800030aa:	177d                	addi	a4,a4,-1
    800030ac:	4785                	li	a5,1
    800030ae:	179a                	slli	a5,a5,0x26
    800030b0:	fc778793          	addi	a5,a5,-57 # ffffffff9bffffc7 <end+0xffffffff1bfcaaaf>
    return -1;
    800030b4:	557d                	li	a0,-1
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct disk_stats))
    800030b6:	02e7e463          	bltu	a5,a4,800030de <sys_diskstat+0x4a>

  if (virtio_disk_stats(&kst) < 0)
    800030ba:	fb040513          	addi	a0,s0,-80
    800030be:	652030ef          	jal	80006710 <virtio_disk_stats>
    800030c2:	87aa                	mv	a5,a0
    return -1;
    800030c4:	557d                	li	a0,-1
  if (virtio_disk_stats(&kst) < 0)
    800030c6:	0007cc63          	bltz	a5,800030de <sys_diskstat+0x4a>

  if (either_copyout(1, uaddr, &kst, sizeof(kst)) < 0)
    800030ca:	03800693          	li	a3,56
    800030ce:	fb040613          	addi	a2,s0,-80
    800030d2:	fe843583          	ld	a1,-24(s0)
    800030d6:	4505                	li	a0,1
    800030d8:	ba0ff0ef          	jal	80002478 <either_copyout>
    800030dc:	957d                	srai	a0,a0,0x3f
    return -1;

  return 0;
}
    800030de:	60a6                	ld	ra,72(sp)
    800030e0:	6406                	ld	s0,64(sp)
    800030e2:	6161                	addi	sp,sp,80
    800030e4:	8082                	ret

00000000800030e6 <sys_lockstat>:

/* MODULE 8: Lock Statistics */
uint64
sys_lockstat(void)
{
    800030e6:	1101                	addi	sp,sp,-32
    800030e8:	ec06                	sd	ra,24(sp)
    800030ea:	e822                	sd	s0,16(sp)
    800030ec:	1000                	addi	s0,sp,32
  uint64 uaddr;
  int max;

  argaddr(0, &uaddr);
    800030ee:	fe840593          	addi	a1,s0,-24
    800030f2:	4501                	li	a0,0
    800030f4:	b69ff0ef          	jal	80002c5c <argaddr>
  argint(1, &max);
    800030f8:	fe440593          	addi	a1,s0,-28
    800030fc:	4505                	li	a0,1
    800030fe:	b43ff0ef          	jal	80002c40 <argint>

  if (uaddr == 0 || max <= 0 || uaddr >= MAXVA)
    80003102:	fe843783          	ld	a5,-24(s0)
    return -1;
    80003106:	557d                	li	a0,-1
  if (uaddr == 0 || max <= 0 || uaddr >= MAXVA)
    80003108:	cf81                	beqz	a5,80003120 <sys_lockstat+0x3a>
    8000310a:	fe442583          	lw	a1,-28(s0)
    8000310e:	4705                	li	a4,1
    80003110:	171a                	slli	a4,a4,0x26
    80003112:	00e7fb63          	bgeu	a5,a4,80003128 <sys_lockstat+0x42>
    80003116:	00b05963          	blez	a1,80003128 <sys_lockstat+0x42>

  return lockstat_to_user(uaddr, max);
    8000311a:	853e                	mv	a0,a5
    8000311c:	1ba040ef          	jal	800072d6 <lockstat_to_user>
}
    80003120:	60e2                	ld	ra,24(sp)
    80003122:	6442                	ld	s0,16(sp)
    80003124:	6105                	addi	sp,sp,32
    80003126:	8082                	ret
    return -1;
    80003128:	557d                	li	a0,-1
    8000312a:	bfdd                	j	80003120 <sys_lockstat+0x3a>

000000008000312c <sys_csrdump>:

/* MODULE 9: CSR Dump */
uint64
sys_csrdump(void)
{
    8000312c:	711d                	addi	sp,sp,-96
    8000312e:	ec86                	sd	ra,88(sp)
    80003130:	e8a2                	sd	s0,80(sp)
    80003132:	1080                	addi	s0,sp,96
  uint64 uaddr;
  struct csr_dump kcsr;

  argaddr(0, &uaddr);
    80003134:	fe840593          	addi	a1,s0,-24
    80003138:	4501                	li	a0,0
    8000313a:	b23ff0ef          	jal	80002c5c <argaddr>

  // Validate user-space pointer bounds against NULL, MAXVA, and uint64 wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct csr_dump))
    8000313e:	fe843703          	ld	a4,-24(s0)
    80003142:	177d                	addi	a4,a4,-1
    80003144:	4785                	li	a5,1
    80003146:	179a                	slli	a5,a5,0x26
    80003148:	fbf78793          	addi	a5,a5,-65
    return -1;
    8000314c:	557d                	li	a0,-1
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct csr_dump))
    8000314e:	02e7e063          	bltu	a5,a4,8000316e <sys_csrdump+0x42>

  read_supervisor_csrs(&kcsr);
    80003152:	fa840513          	addi	a0,s0,-88
    80003156:	9bfff0ef          	jal	80002b14 <read_supervisor_csrs>

  if (either_copyout(1, uaddr, &kcsr, sizeof(kcsr)) < 0)
    8000315a:	04000693          	li	a3,64
    8000315e:	fa840613          	addi	a2,s0,-88
    80003162:	fe843583          	ld	a1,-24(s0)
    80003166:	4505                	li	a0,1
    80003168:	b10ff0ef          	jal	80002478 <either_copyout>
    8000316c:	957d                	srai	a0,a0,0x3f
    return -1;

  return 0;
}
    8000316e:	60e6                	ld	ra,88(sp)
    80003170:	6446                	ld	s0,80(sp)
    80003172:	6125                	addi	sp,sp,96
    80003174:	8082                	ret

0000000080003176 <sys_tlbstat>:

/* MODULE 10: TLB Flush Counter */
uint64
sys_tlbstat(void)
{
    80003176:	7179                	addi	sp,sp,-48
    80003178:	f406                	sd	ra,40(sp)
    8000317a:	f022                	sd	s0,32(sp)
    8000317c:	1800                	addi	s0,sp,48
  uint64 uaddr;
  struct tlb_stats kst;

  argaddr(0, &uaddr);
    8000317e:	fe840593          	addi	a1,s0,-24
    80003182:	4501                	li	a0,0
    80003184:	ad9ff0ef          	jal	80002c5c <argaddr>

  // Validate user-space pointer bounds against NULL, MAXVA, and uint64 wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct tlb_stats))
    80003188:	fe843703          	ld	a4,-24(s0)
    8000318c:	177d                	addi	a4,a4,-1
    8000318e:	9c0007b7          	lui	a5,0x9c000
    80003192:	83e9                	srli	a5,a5,0x1a
    return -1;
    80003194:	557d                	li	a0,-1
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct tlb_stats))
    80003196:	00e7ef63          	bltu	a5,a4,800031b4 <sys_tlbstat+0x3e>

  tlbstat_snapshot(&kst);
    8000319a:	fd040513          	addi	a0,s0,-48
    8000319e:	e79fd0ef          	jal	80001016 <tlbstat_snapshot>

  if (either_copyout(1, uaddr, &kst, sizeof(kst)) < 0)
    800031a2:	46e1                	li	a3,24
    800031a4:	fd040613          	addi	a2,s0,-48
    800031a8:	fe843583          	ld	a1,-24(s0)
    800031ac:	4505                	li	a0,1
    800031ae:	acaff0ef          	jal	80002478 <either_copyout>
    800031b2:	957d                	srai	a0,a0,0x3f
    return -1;

  return 0;
}
    800031b4:	70a2                	ld	ra,40(sp)
    800031b6:	7402                	ld	s0,32(sp)
    800031b8:	6145                	addi	sp,sp,48
    800031ba:	8082                	ret

00000000800031bc <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    800031bc:	7179                	addi	sp,sp,-48
    800031be:	f406                	sd	ra,40(sp)
    800031c0:	f022                	sd	s0,32(sp)
    800031c2:	ec26                	sd	s1,24(sp)
    800031c4:	e84a                	sd	s2,16(sp)
    800031c6:	e44e                	sd	s3,8(sp)
    800031c8:	e052                	sd	s4,0(sp)
    800031ca:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    800031cc:	00006597          	auipc	a1,0x6
    800031d0:	1ec58593          	addi	a1,a1,492 # 800093b8 <etext+0x3b8>
    800031d4:	0001a517          	auipc	a0,0x1a
    800031d8:	bbc50513          	addi	a0,a0,-1092 # 8001cd90 <bcache>
    800031dc:	9effd0ef          	jal	80000bca <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    800031e0:	00023797          	auipc	a5,0x23
    800031e4:	bb078793          	addi	a5,a5,-1104 # 80025d90 <bcache+0x9000>
    800031e8:	00023717          	auipc	a4,0x23
    800031ec:	98070713          	addi	a4,a4,-1664 # 80025b68 <bcache+0x8dd8>
    800031f0:	e8e7b023          	sd	a4,-384(a5)
  bcache.head.next = &bcache.head;
    800031f4:	e8e7b423          	sd	a4,-376(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    800031f8:	0001a497          	auipc	s1,0x1a
    800031fc:	be048493          	addi	s1,s1,-1056 # 8001cdd8 <bcache+0x48>
    b->next = bcache.head.next;
    80003200:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80003202:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80003204:	00006a17          	auipc	s4,0x6
    80003208:	1bca0a13          	addi	s4,s4,444 # 800093c0 <etext+0x3c0>
    b->next = bcache.head.next;
    8000320c:	e8893783          	ld	a5,-376(s2)
    80003210:	f8dc                	sd	a5,176(s1)
    b->prev = &bcache.head;
    80003212:	0b34b423          	sd	s3,168(s1)
    initsleeplock(&b->lock, "buffer");
    80003216:	85d2                	mv	a1,s4
    80003218:	01048513          	addi	a0,s1,16
    8000321c:	4d0010ef          	jal	800046ec <initsleeplock>
    bcache.head.next->prev = b;
    80003220:	e8893783          	ld	a5,-376(s2)
    80003224:	f7c4                	sd	s1,168(a5)
    bcache.head.next = b;
    80003226:	e8993423          	sd	s1,-376(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    8000322a:	4b848493          	addi	s1,s1,1208
    8000322e:	fd349fe3          	bne	s1,s3,8000320c <binit+0x50>
  }
}
    80003232:	70a2                	ld	ra,40(sp)
    80003234:	7402                	ld	s0,32(sp)
    80003236:	64e2                	ld	s1,24(sp)
    80003238:	6942                	ld	s2,16(sp)
    8000323a:	69a2                	ld	s3,8(sp)
    8000323c:	6a02                	ld	s4,0(sp)
    8000323e:	6145                	addi	sp,sp,48
    80003240:	8082                	ret

0000000080003242 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80003242:	7179                	addi	sp,sp,-48
    80003244:	f406                	sd	ra,40(sp)
    80003246:	f022                	sd	s0,32(sp)
    80003248:	ec26                	sd	s1,24(sp)
    8000324a:	e84a                	sd	s2,16(sp)
    8000324c:	e44e                	sd	s3,8(sp)
    8000324e:	1800                	addi	s0,sp,48
    80003250:	892a                	mv	s2,a0
    80003252:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80003254:	0001a517          	auipc	a0,0x1a
    80003258:	b3c50513          	addi	a0,a0,-1220 # 8001cd90 <bcache>
    8000325c:	a2dfd0ef          	jal	80000c88 <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80003260:	00023497          	auipc	s1,0x23
    80003264:	9b84b483          	ld	s1,-1608(s1) # 80025c18 <bcache+0x8e88>
    80003268:	00023797          	auipc	a5,0x23
    8000326c:	90078793          	addi	a5,a5,-1792 # 80025b68 <bcache+0x8dd8>
    80003270:	02f48d63          	beq	s1,a5,800032aa <bread+0x68>
    80003274:	873e                	mv	a4,a5
    80003276:	a021                	j	8000327e <bread+0x3c>
    80003278:	78c4                	ld	s1,176(s1)
    8000327a:	02e48863          	beq	s1,a4,800032aa <bread+0x68>
    if (b->dev == dev && b->blockno == blockno) {
    8000327e:	449c                	lw	a5,8(s1)
    80003280:	ff279ce3          	bne	a5,s2,80003278 <bread+0x36>
    80003284:	44dc                	lw	a5,12(s1)
    80003286:	ff3799e3          	bne	a5,s3,80003278 <bread+0x36>
      b->refcnt++;
    8000328a:	0a04a783          	lw	a5,160(s1)
    8000328e:	2785                	addiw	a5,a5,1
    80003290:	0af4a023          	sw	a5,160(s1)
      release(&bcache.lock);
    80003294:	0001a517          	auipc	a0,0x1a
    80003298:	afc50513          	addi	a0,a0,-1284 # 8001cd90 <bcache>
    8000329c:	ab9fd0ef          	jal	80000d54 <release>
      acquiresleep(&b->lock);
    800032a0:	01048513          	addi	a0,s1,16
    800032a4:	49e010ef          	jal	80004742 <acquiresleep>
      return b;
    800032a8:	a899                	j	800032fe <bread+0xbc>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    800032aa:	00023497          	auipc	s1,0x23
    800032ae:	9664b483          	ld	s1,-1690(s1) # 80025c10 <bcache+0x8e80>
    800032b2:	00023797          	auipc	a5,0x23
    800032b6:	8b678793          	addi	a5,a5,-1866 # 80025b68 <bcache+0x8dd8>
    800032ba:	00f48963          	beq	s1,a5,800032cc <bread+0x8a>
    800032be:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    800032c0:	0a04a783          	lw	a5,160(s1)
    800032c4:	cb91                	beqz	a5,800032d8 <bread+0x96>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    800032c6:	74c4                	ld	s1,168(s1)
    800032c8:	fee49ce3          	bne	s1,a4,800032c0 <bread+0x7e>
  panic("bget: no buffers");
    800032cc:	00006517          	auipc	a0,0x6
    800032d0:	0fc50513          	addi	a0,a0,252 # 800093c8 <etext+0x3c8>
    800032d4:	d82fd0ef          	jal	80000856 <panic>
      b->dev = dev;
    800032d8:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    800032dc:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    800032e0:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    800032e4:	4785                	li	a5,1
    800032e6:	0af4a023          	sw	a5,160(s1)
      release(&bcache.lock);
    800032ea:	0001a517          	auipc	a0,0x1a
    800032ee:	aa650513          	addi	a0,a0,-1370 # 8001cd90 <bcache>
    800032f2:	a63fd0ef          	jal	80000d54 <release>
      acquiresleep(&b->lock);
    800032f6:	01048513          	addi	a0,s1,16
    800032fa:	448010ef          	jal	80004742 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    800032fe:	409c                	lw	a5,0(s1)
    80003300:	cb89                	beqz	a5,80003312 <bread+0xd0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80003302:	8526                	mv	a0,s1
    80003304:	70a2                	ld	ra,40(sp)
    80003306:	7402                	ld	s0,32(sp)
    80003308:	64e2                	ld	s1,24(sp)
    8000330a:	6942                	ld	s2,16(sp)
    8000330c:	69a2                	ld	s3,8(sp)
    8000330e:	6145                	addi	sp,sp,48
    80003310:	8082                	ret
    virtio_disk_rw(b, 0);
    80003312:	4581                	li	a1,0
    80003314:	8526                	mv	a0,s1
    80003316:	0b2030ef          	jal	800063c8 <virtio_disk_rw>
    b->valid = 1;
    8000331a:	4785                	li	a5,1
    8000331c:	c09c                	sw	a5,0(s1)
  return b;
    8000331e:	b7d5                	j	80003302 <bread+0xc0>

0000000080003320 <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    80003320:	1101                	addi	sp,sp,-32
    80003322:	ec06                	sd	ra,24(sp)
    80003324:	e822                	sd	s0,16(sp)
    80003326:	e426                	sd	s1,8(sp)
    80003328:	1000                	addi	s0,sp,32
    8000332a:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    8000332c:	0541                	addi	a0,a0,16
    8000332e:	4fa010ef          	jal	80004828 <holdingsleep>
    80003332:	c911                	beqz	a0,80003346 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80003334:	4585                	li	a1,1
    80003336:	8526                	mv	a0,s1
    80003338:	090030ef          	jal	800063c8 <virtio_disk_rw>
}
    8000333c:	60e2                	ld	ra,24(sp)
    8000333e:	6442                	ld	s0,16(sp)
    80003340:	64a2                	ld	s1,8(sp)
    80003342:	6105                	addi	sp,sp,32
    80003344:	8082                	ret
    panic("bwrite");
    80003346:	00006517          	auipc	a0,0x6
    8000334a:	09a50513          	addi	a0,a0,154 # 800093e0 <etext+0x3e0>
    8000334e:	d08fd0ef          	jal	80000856 <panic>

0000000080003352 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80003352:	1101                	addi	sp,sp,-32
    80003354:	ec06                	sd	ra,24(sp)
    80003356:	e822                	sd	s0,16(sp)
    80003358:	e426                	sd	s1,8(sp)
    8000335a:	e04a                	sd	s2,0(sp)
    8000335c:	1000                	addi	s0,sp,32
    8000335e:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80003360:	01050913          	addi	s2,a0,16
    80003364:	854a                	mv	a0,s2
    80003366:	4c2010ef          	jal	80004828 <holdingsleep>
    8000336a:	c135                	beqz	a0,800033ce <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    8000336c:	854a                	mv	a0,s2
    8000336e:	472010ef          	jal	800047e0 <releasesleep>

  acquire(&bcache.lock);
    80003372:	0001a517          	auipc	a0,0x1a
    80003376:	a1e50513          	addi	a0,a0,-1506 # 8001cd90 <bcache>
    8000337a:	90ffd0ef          	jal	80000c88 <acquire>
  b->refcnt--;
    8000337e:	0a04a783          	lw	a5,160(s1)
    80003382:	37fd                	addiw	a5,a5,-1
    80003384:	0af4a023          	sw	a5,160(s1)
  if (b->refcnt == 0) {
    80003388:	e79d                	bnez	a5,800033b6 <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    8000338a:	78d8                	ld	a4,176(s1)
    8000338c:	74dc                	ld	a5,168(s1)
    8000338e:	f75c                	sd	a5,168(a4)
    b->prev->next = b->next;
    80003390:	78d8                	ld	a4,176(s1)
    80003392:	fbd8                	sd	a4,176(a5)
    b->next = bcache.head.next;
    80003394:	00023797          	auipc	a5,0x23
    80003398:	9fc78793          	addi	a5,a5,-1540 # 80025d90 <bcache+0x9000>
    8000339c:	e887b703          	ld	a4,-376(a5)
    800033a0:	f8d8                	sd	a4,176(s1)
    b->prev = &bcache.head;
    800033a2:	00022717          	auipc	a4,0x22
    800033a6:	7c670713          	addi	a4,a4,1990 # 80025b68 <bcache+0x8dd8>
    800033aa:	f4d8                	sd	a4,168(s1)
    bcache.head.next->prev = b;
    800033ac:	e887b703          	ld	a4,-376(a5)
    800033b0:	f744                	sd	s1,168(a4)
    bcache.head.next = b;
    800033b2:	e897b423          	sd	s1,-376(a5)
  }

  release(&bcache.lock);
    800033b6:	0001a517          	auipc	a0,0x1a
    800033ba:	9da50513          	addi	a0,a0,-1574 # 8001cd90 <bcache>
    800033be:	997fd0ef          	jal	80000d54 <release>
}
    800033c2:	60e2                	ld	ra,24(sp)
    800033c4:	6442                	ld	s0,16(sp)
    800033c6:	64a2                	ld	s1,8(sp)
    800033c8:	6902                	ld	s2,0(sp)
    800033ca:	6105                	addi	sp,sp,32
    800033cc:	8082                	ret
    panic("brelse");
    800033ce:	00006517          	auipc	a0,0x6
    800033d2:	01a50513          	addi	a0,a0,26 # 800093e8 <etext+0x3e8>
    800033d6:	c80fd0ef          	jal	80000856 <panic>

00000000800033da <bpin>:

void
bpin(struct buf *b)
{
    800033da:	1101                	addi	sp,sp,-32
    800033dc:	ec06                	sd	ra,24(sp)
    800033de:	e822                	sd	s0,16(sp)
    800033e0:	e426                	sd	s1,8(sp)
    800033e2:	1000                	addi	s0,sp,32
    800033e4:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800033e6:	0001a517          	auipc	a0,0x1a
    800033ea:	9aa50513          	addi	a0,a0,-1622 # 8001cd90 <bcache>
    800033ee:	89bfd0ef          	jal	80000c88 <acquire>
  b->refcnt++;
    800033f2:	0a04a783          	lw	a5,160(s1)
    800033f6:	2785                	addiw	a5,a5,1
    800033f8:	0af4a023          	sw	a5,160(s1)
  release(&bcache.lock);
    800033fc:	0001a517          	auipc	a0,0x1a
    80003400:	99450513          	addi	a0,a0,-1644 # 8001cd90 <bcache>
    80003404:	951fd0ef          	jal	80000d54 <release>
}
    80003408:	60e2                	ld	ra,24(sp)
    8000340a:	6442                	ld	s0,16(sp)
    8000340c:	64a2                	ld	s1,8(sp)
    8000340e:	6105                	addi	sp,sp,32
    80003410:	8082                	ret

0000000080003412 <bunpin>:

void
bunpin(struct buf *b)
{
    80003412:	1101                	addi	sp,sp,-32
    80003414:	ec06                	sd	ra,24(sp)
    80003416:	e822                	sd	s0,16(sp)
    80003418:	e426                	sd	s1,8(sp)
    8000341a:	1000                	addi	s0,sp,32
    8000341c:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000341e:	0001a517          	auipc	a0,0x1a
    80003422:	97250513          	addi	a0,a0,-1678 # 8001cd90 <bcache>
    80003426:	863fd0ef          	jal	80000c88 <acquire>
  b->refcnt--;
    8000342a:	0a04a783          	lw	a5,160(s1)
    8000342e:	37fd                	addiw	a5,a5,-1
    80003430:	0af4a023          	sw	a5,160(s1)
  release(&bcache.lock);
    80003434:	0001a517          	auipc	a0,0x1a
    80003438:	95c50513          	addi	a0,a0,-1700 # 8001cd90 <bcache>
    8000343c:	919fd0ef          	jal	80000d54 <release>
}
    80003440:	60e2                	ld	ra,24(sp)
    80003442:	6442                	ld	s0,16(sp)
    80003444:	64a2                	ld	s1,8(sp)
    80003446:	6105                	addi	sp,sp,32
    80003448:	8082                	ret

000000008000344a <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    8000344a:	1101                	addi	sp,sp,-32
    8000344c:	ec06                	sd	ra,24(sp)
    8000344e:	e822                	sd	s0,16(sp)
    80003450:	e426                	sd	s1,8(sp)
    80003452:	e04a                	sd	s2,0(sp)
    80003454:	1000                	addi	s0,sp,32
    80003456:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003458:	00d5d79b          	srliw	a5,a1,0xd
    8000345c:	00023597          	auipc	a1,0x23
    80003460:	be05a583          	lw	a1,-1056(a1) # 8002603c <sb+0x1c>
    80003464:	9dbd                	addw	a1,a1,a5
    80003466:	dddff0ef          	jal	80003242 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    8000346a:	0074f713          	andi	a4,s1,7
    8000346e:	4785                	li	a5,1
    80003470:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80003474:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    80003476:	90d9                	srli	s1,s1,0x36
    80003478:	00950733          	add	a4,a0,s1
    8000347c:	0b874703          	lbu	a4,184(a4)
    80003480:	00e7f6b3          	and	a3,a5,a4
    80003484:	c29d                	beqz	a3,800034aa <bfree+0x60>
    80003486:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    80003488:	94aa                	add	s1,s1,a0
    8000348a:	fff7c793          	not	a5,a5
    8000348e:	8f7d                	and	a4,a4,a5
    80003490:	0ae48c23          	sb	a4,184(s1)
  log_write(bp);
    80003494:	120010ef          	jal	800045b4 <log_write>
  brelse(bp);
    80003498:	854a                	mv	a0,s2
    8000349a:	eb9ff0ef          	jal	80003352 <brelse>
}
    8000349e:	60e2                	ld	ra,24(sp)
    800034a0:	6442                	ld	s0,16(sp)
    800034a2:	64a2                	ld	s1,8(sp)
    800034a4:	6902                	ld	s2,0(sp)
    800034a6:	6105                	addi	sp,sp,32
    800034a8:	8082                	ret
    panic("freeing free block");
    800034aa:	00006517          	auipc	a0,0x6
    800034ae:	f4650513          	addi	a0,a0,-186 # 800093f0 <etext+0x3f0>
    800034b2:	ba4fd0ef          	jal	80000856 <panic>

00000000800034b6 <balloc>:
{
    800034b6:	715d                	addi	sp,sp,-80
    800034b8:	e486                	sd	ra,72(sp)
    800034ba:	e0a2                	sd	s0,64(sp)
    800034bc:	fc26                	sd	s1,56(sp)
    800034be:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    800034c0:	00023797          	auipc	a5,0x23
    800034c4:	b647a783          	lw	a5,-1180(a5) # 80026024 <sb+0x4>
    800034c8:	0e078263          	beqz	a5,800035ac <balloc+0xf6>
    800034cc:	f84a                	sd	s2,48(sp)
    800034ce:	f44e                	sd	s3,40(sp)
    800034d0:	f052                	sd	s4,32(sp)
    800034d2:	ec56                	sd	s5,24(sp)
    800034d4:	e85a                	sd	s6,16(sp)
    800034d6:	e45e                	sd	s7,8(sp)
    800034d8:	e062                	sd	s8,0(sp)
    800034da:	8baa                	mv	s7,a0
    800034dc:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800034de:	00023b17          	auipc	s6,0x23
    800034e2:	b42b0b13          	addi	s6,s6,-1214 # 80026020 <sb>
      m = 1 << (bi % 8);
    800034e6:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800034e8:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    800034ea:	6c09                	lui	s8,0x2
    800034ec:	a09d                	j	80003552 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    800034ee:	97ca                	add	a5,a5,s2
    800034f0:	8e55                	or	a2,a2,a3
    800034f2:	0ac78c23          	sb	a2,184(a5)
        log_write(bp);
    800034f6:	854a                	mv	a0,s2
    800034f8:	0bc010ef          	jal	800045b4 <log_write>
        brelse(bp);
    800034fc:	854a                	mv	a0,s2
    800034fe:	e55ff0ef          	jal	80003352 <brelse>
  bp = bread(dev, bno);
    80003502:	85a6                	mv	a1,s1
    80003504:	855e                	mv	a0,s7
    80003506:	d3dff0ef          	jal	80003242 <bread>
    8000350a:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000350c:	40000613          	li	a2,1024
    80003510:	4581                	li	a1,0
    80003512:	0b850513          	addi	a0,a0,184
    80003516:	887fd0ef          	jal	80000d9c <memset>
  log_write(bp);
    8000351a:	854a                	mv	a0,s2
    8000351c:	098010ef          	jal	800045b4 <log_write>
  brelse(bp);
    80003520:	854a                	mv	a0,s2
    80003522:	e31ff0ef          	jal	80003352 <brelse>
}
    80003526:	7942                	ld	s2,48(sp)
    80003528:	79a2                	ld	s3,40(sp)
    8000352a:	7a02                	ld	s4,32(sp)
    8000352c:	6ae2                	ld	s5,24(sp)
    8000352e:	6b42                	ld	s6,16(sp)
    80003530:	6ba2                	ld	s7,8(sp)
    80003532:	6c02                	ld	s8,0(sp)
}
    80003534:	8526                	mv	a0,s1
    80003536:	60a6                	ld	ra,72(sp)
    80003538:	6406                	ld	s0,64(sp)
    8000353a:	74e2                	ld	s1,56(sp)
    8000353c:	6161                	addi	sp,sp,80
    8000353e:	8082                	ret
    brelse(bp);
    80003540:	854a                	mv	a0,s2
    80003542:	e11ff0ef          	jal	80003352 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    80003546:	015c0abb          	addw	s5,s8,s5
    8000354a:	004b2783          	lw	a5,4(s6)
    8000354e:	04faf863          	bgeu	s5,a5,8000359e <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    80003552:	40dad59b          	sraiw	a1,s5,0xd
    80003556:	01cb2783          	lw	a5,28(s6)
    8000355a:	9dbd                	addw	a1,a1,a5
    8000355c:	855e                	mv	a0,s7
    8000355e:	ce5ff0ef          	jal	80003242 <bread>
    80003562:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003564:	004b2503          	lw	a0,4(s6)
    80003568:	84d6                	mv	s1,s5
    8000356a:	4701                	li	a4,0
    8000356c:	fca4fae3          	bgeu	s1,a0,80003540 <balloc+0x8a>
      m = 1 << (bi % 8);
    80003570:	00777693          	andi	a3,a4,7
    80003574:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    80003578:	41f7579b          	sraiw	a5,a4,0x1f
    8000357c:	01d7d79b          	srliw	a5,a5,0x1d
    80003580:	9fb9                	addw	a5,a5,a4
    80003582:	4037d79b          	sraiw	a5,a5,0x3
    80003586:	00f90633          	add	a2,s2,a5
    8000358a:	0b864603          	lbu	a2,184(a2) # 10b8 <_entry-0x7fffef48>
    8000358e:	00c6f5b3          	and	a1,a3,a2
    80003592:	ddb1                	beqz	a1,800034ee <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003594:	2705                	addiw	a4,a4,1
    80003596:	2485                	addiw	s1,s1,1
    80003598:	fd471ae3          	bne	a4,s4,8000356c <balloc+0xb6>
    8000359c:	b755                	j	80003540 <balloc+0x8a>
    8000359e:	7942                	ld	s2,48(sp)
    800035a0:	79a2                	ld	s3,40(sp)
    800035a2:	7a02                	ld	s4,32(sp)
    800035a4:	6ae2                	ld	s5,24(sp)
    800035a6:	6b42                	ld	s6,16(sp)
    800035a8:	6ba2                	ld	s7,8(sp)
    800035aa:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    800035ac:	00006517          	auipc	a0,0x6
    800035b0:	e5c50513          	addi	a0,a0,-420 # 80009408 <etext+0x408>
    800035b4:	f79fc0ef          	jal	8000052c <printk>
  return 0;
    800035b8:	4481                	li	s1,0
    800035ba:	bfad                	j	80003534 <balloc+0x7e>

00000000800035bc <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800035bc:	7179                	addi	sp,sp,-48
    800035be:	f406                	sd	ra,40(sp)
    800035c0:	f022                	sd	s0,32(sp)
    800035c2:	ec26                	sd	s1,24(sp)
    800035c4:	e84a                	sd	s2,16(sp)
    800035c6:	e44e                	sd	s3,8(sp)
    800035c8:	1800                	addi	s0,sp,48
    800035ca:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    800035cc:	47ad                	li	a5,11
    800035ce:	02b7e363          	bltu	a5,a1,800035f4 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    800035d2:	02059793          	slli	a5,a1,0x20
    800035d6:	01e7d593          	srli	a1,a5,0x1e
    800035da:	00b509b3          	add	s3,a0,a1
    800035de:	0b49a483          	lw	s1,180(s3)
    800035e2:	e0b5                	bnez	s1,80003646 <bmap+0x8a>
      addr = balloc(ip->dev);
    800035e4:	4108                	lw	a0,0(a0)
    800035e6:	ed1ff0ef          	jal	800034b6 <balloc>
    800035ea:	84aa                	mv	s1,a0
      if (addr == 0)
    800035ec:	cd29                	beqz	a0,80003646 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    800035ee:	0aa9aa23          	sw	a0,180(s3)
    800035f2:	a891                	j	80003646 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800035f4:	ff45879b          	addiw	a5,a1,-12
    800035f8:	873e                	mv	a4,a5
    800035fa:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    800035fc:	0ff00793          	li	a5,255
    80003600:	06e7e763          	bltu	a5,a4,8000366e <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80003604:	0e452483          	lw	s1,228(a0)
    80003608:	e891                	bnez	s1,8000361c <bmap+0x60>
      addr = balloc(ip->dev);
    8000360a:	4108                	lw	a0,0(a0)
    8000360c:	eabff0ef          	jal	800034b6 <balloc>
    80003610:	84aa                	mv	s1,a0
      if (addr == 0)
    80003612:	c915                	beqz	a0,80003646 <bmap+0x8a>
    80003614:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003616:	0ea92223          	sw	a0,228(s2)
    8000361a:	a011                	j	8000361e <bmap+0x62>
    8000361c:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    8000361e:	85a6                	mv	a1,s1
    80003620:	00092503          	lw	a0,0(s2)
    80003624:	c1fff0ef          	jal	80003242 <bread>
    80003628:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    8000362a:	0b850793          	addi	a5,a0,184
    if ((addr = a[bn]) == 0) {
    8000362e:	02099713          	slli	a4,s3,0x20
    80003632:	01e75593          	srli	a1,a4,0x1e
    80003636:	97ae                	add	a5,a5,a1
    80003638:	89be                	mv	s3,a5
    8000363a:	4384                	lw	s1,0(a5)
    8000363c:	cc89                	beqz	s1,80003656 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    8000363e:	8552                	mv	a0,s4
    80003640:	d13ff0ef          	jal	80003352 <brelse>
    return addr;
    80003644:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003646:	8526                	mv	a0,s1
    80003648:	70a2                	ld	ra,40(sp)
    8000364a:	7402                	ld	s0,32(sp)
    8000364c:	64e2                	ld	s1,24(sp)
    8000364e:	6942                	ld	s2,16(sp)
    80003650:	69a2                	ld	s3,8(sp)
    80003652:	6145                	addi	sp,sp,48
    80003654:	8082                	ret
      addr = balloc(ip->dev);
    80003656:	00092503          	lw	a0,0(s2)
    8000365a:	e5dff0ef          	jal	800034b6 <balloc>
    8000365e:	84aa                	mv	s1,a0
      if (addr) {
    80003660:	dd79                	beqz	a0,8000363e <bmap+0x82>
        a[bn] = addr;
    80003662:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    80003666:	8552                	mv	a0,s4
    80003668:	74d000ef          	jal	800045b4 <log_write>
    8000366c:	bfc9                	j	8000363e <bmap+0x82>
    8000366e:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003670:	00006517          	auipc	a0,0x6
    80003674:	db050513          	addi	a0,a0,-592 # 80009420 <etext+0x420>
    80003678:	9defd0ef          	jal	80000856 <panic>

000000008000367c <iget>:
{
    8000367c:	7179                	addi	sp,sp,-48
    8000367e:	f406                	sd	ra,40(sp)
    80003680:	f022                	sd	s0,32(sp)
    80003682:	ec26                	sd	s1,24(sp)
    80003684:	e84a                	sd	s2,16(sp)
    80003686:	e44e                	sd	s3,8(sp)
    80003688:	e052                	sd	s4,0(sp)
    8000368a:	1800                	addi	s0,sp,48
    8000368c:	892a                	mv	s2,a0
    8000368e:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003690:	00023517          	auipc	a0,0x23
    80003694:	9b050513          	addi	a0,a0,-1616 # 80026040 <itable>
    80003698:	df0fd0ef          	jal	80000c88 <acquire>
  empty = 0;
    8000369c:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    8000369e:	00023497          	auipc	s1,0x23
    800036a2:	9ea48493          	addi	s1,s1,-1558 # 80026088 <itable+0x48>
    800036a6:	00025697          	auipc	a3,0x25
    800036aa:	73268693          	addi	a3,a3,1842 # 80028dd8 <log>
    800036ae:	a809                	j	800036c0 <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    800036b0:	e781                	bnez	a5,800036b8 <iget+0x3c>
    800036b2:	00099363          	bnez	s3,800036b8 <iget+0x3c>
      empty = ip;
    800036b6:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800036b8:	0e848493          	addi	s1,s1,232
    800036bc:	02d48563          	beq	s1,a3,800036e6 <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    800036c0:	449c                	lw	a5,8(s1)
    800036c2:	fef057e3          	blez	a5,800036b0 <iget+0x34>
    800036c6:	4098                	lw	a4,0(s1)
    800036c8:	ff2718e3          	bne	a4,s2,800036b8 <iget+0x3c>
    800036cc:	40d8                	lw	a4,4(s1)
    800036ce:	ff4715e3          	bne	a4,s4,800036b8 <iget+0x3c>
      ip->ref++;
    800036d2:	2785                	addiw	a5,a5,1
    800036d4:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800036d6:	00023517          	auipc	a0,0x23
    800036da:	96a50513          	addi	a0,a0,-1686 # 80026040 <itable>
    800036de:	e76fd0ef          	jal	80000d54 <release>
      return ip;
    800036e2:	89a6                	mv	s3,s1
    800036e4:	a015                	j	80003708 <iget+0x8c>
  if (empty == 0)
    800036e6:	02098a63          	beqz	s3,8000371a <iget+0x9e>
  ip->dev = dev;
    800036ea:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    800036ee:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    800036f2:	4785                	li	a5,1
    800036f4:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    800036f8:	0a09a023          	sw	zero,160(s3)
  release(&itable.lock);
    800036fc:	00023517          	auipc	a0,0x23
    80003700:	94450513          	addi	a0,a0,-1724 # 80026040 <itable>
    80003704:	e50fd0ef          	jal	80000d54 <release>
}
    80003708:	854e                	mv	a0,s3
    8000370a:	70a2                	ld	ra,40(sp)
    8000370c:	7402                	ld	s0,32(sp)
    8000370e:	64e2                	ld	s1,24(sp)
    80003710:	6942                	ld	s2,16(sp)
    80003712:	69a2                	ld	s3,8(sp)
    80003714:	6a02                	ld	s4,0(sp)
    80003716:	6145                	addi	sp,sp,48
    80003718:	8082                	ret
    panic("iget: no inodes");
    8000371a:	00006517          	auipc	a0,0x6
    8000371e:	d1e50513          	addi	a0,a0,-738 # 80009438 <etext+0x438>
    80003722:	934fd0ef          	jal	80000856 <panic>

0000000080003726 <iinit>:
{
    80003726:	7179                	addi	sp,sp,-48
    80003728:	f406                	sd	ra,40(sp)
    8000372a:	f022                	sd	s0,32(sp)
    8000372c:	ec26                	sd	s1,24(sp)
    8000372e:	e84a                	sd	s2,16(sp)
    80003730:	e44e                	sd	s3,8(sp)
    80003732:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003734:	00006597          	auipc	a1,0x6
    80003738:	d1458593          	addi	a1,a1,-748 # 80009448 <etext+0x448>
    8000373c:	00023517          	auipc	a0,0x23
    80003740:	90450513          	addi	a0,a0,-1788 # 80026040 <itable>
    80003744:	c86fd0ef          	jal	80000bca <initlock>
  for (i = 0; i < NINODE; i++) {
    80003748:	00023497          	auipc	s1,0x23
    8000374c:	95048493          	addi	s1,s1,-1712 # 80026098 <itable+0x58>
    80003750:	00025997          	auipc	s3,0x25
    80003754:	69898993          	addi	s3,s3,1688 # 80028de8 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003758:	00006917          	auipc	s2,0x6
    8000375c:	cf890913          	addi	s2,s2,-776 # 80009450 <etext+0x450>
    80003760:	85ca                	mv	a1,s2
    80003762:	8526                	mv	a0,s1
    80003764:	789000ef          	jal	800046ec <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    80003768:	0e848493          	addi	s1,s1,232
    8000376c:	ff349ae3          	bne	s1,s3,80003760 <iinit+0x3a>
}
    80003770:	70a2                	ld	ra,40(sp)
    80003772:	7402                	ld	s0,32(sp)
    80003774:	64e2                	ld	s1,24(sp)
    80003776:	6942                	ld	s2,16(sp)
    80003778:	69a2                	ld	s3,8(sp)
    8000377a:	6145                	addi	sp,sp,48
    8000377c:	8082                	ret

000000008000377e <ialloc>:
{
    8000377e:	7139                	addi	sp,sp,-64
    80003780:	fc06                	sd	ra,56(sp)
    80003782:	f822                	sd	s0,48(sp)
    80003784:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003786:	00023717          	auipc	a4,0x23
    8000378a:	8a672703          	lw	a4,-1882(a4) # 8002602c <sb+0xc>
    8000378e:	4785                	li	a5,1
    80003790:	06e7f063          	bgeu	a5,a4,800037f0 <ialloc+0x72>
    80003794:	f426                	sd	s1,40(sp)
    80003796:	f04a                	sd	s2,32(sp)
    80003798:	ec4e                	sd	s3,24(sp)
    8000379a:	e852                	sd	s4,16(sp)
    8000379c:	e456                	sd	s5,8(sp)
    8000379e:	e05a                	sd	s6,0(sp)
    800037a0:	8aaa                	mv	s5,a0
    800037a2:	8b2e                	mv	s6,a1
    800037a4:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    800037a6:	00023a17          	auipc	s4,0x23
    800037aa:	87aa0a13          	addi	s4,s4,-1926 # 80026020 <sb>
    800037ae:	00395593          	srli	a1,s2,0x3
    800037b2:	018a2783          	lw	a5,24(s4)
    800037b6:	9dbd                	addw	a1,a1,a5
    800037b8:	8556                	mv	a0,s5
    800037ba:	a89ff0ef          	jal	80003242 <bread>
    800037be:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    800037c0:	0b850993          	addi	s3,a0,184
    800037c4:	00797793          	andi	a5,s2,7
    800037c8:	079e                	slli	a5,a5,0x7
    800037ca:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    800037cc:	00099783          	lh	a5,0(s3)
    800037d0:	cb9d                	beqz	a5,80003806 <ialloc+0x88>
    brelse(bp);
    800037d2:	b81ff0ef          	jal	80003352 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    800037d6:	0905                	addi	s2,s2,1
    800037d8:	00ca2703          	lw	a4,12(s4)
    800037dc:	0009079b          	sext.w	a5,s2
    800037e0:	fce7e7e3          	bltu	a5,a4,800037ae <ialloc+0x30>
    800037e4:	74a2                	ld	s1,40(sp)
    800037e6:	7902                	ld	s2,32(sp)
    800037e8:	69e2                	ld	s3,24(sp)
    800037ea:	6a42                	ld	s4,16(sp)
    800037ec:	6aa2                	ld	s5,8(sp)
    800037ee:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    800037f0:	00006517          	auipc	a0,0x6
    800037f4:	c6850513          	addi	a0,a0,-920 # 80009458 <etext+0x458>
    800037f8:	d35fc0ef          	jal	8000052c <printk>
  return 0;
    800037fc:	4501                	li	a0,0
}
    800037fe:	70e2                	ld	ra,56(sp)
    80003800:	7442                	ld	s0,48(sp)
    80003802:	6121                	addi	sp,sp,64
    80003804:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003806:	08000613          	li	a2,128
    8000380a:	4581                	li	a1,0
    8000380c:	854e                	mv	a0,s3
    8000380e:	d8efd0ef          	jal	80000d9c <memset>
      dip->type = type;
    80003812:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80003816:	8526                	mv	a0,s1
    80003818:	59d000ef          	jal	800045b4 <log_write>
      brelse(bp);
    8000381c:	8526                	mv	a0,s1
    8000381e:	b35ff0ef          	jal	80003352 <brelse>
      return iget(dev, inum);
    80003822:	0009059b          	sext.w	a1,s2
    80003826:	8556                	mv	a0,s5
    80003828:	e55ff0ef          	jal	8000367c <iget>
    8000382c:	74a2                	ld	s1,40(sp)
    8000382e:	7902                	ld	s2,32(sp)
    80003830:	69e2                	ld	s3,24(sp)
    80003832:	6a42                	ld	s4,16(sp)
    80003834:	6aa2                	ld	s5,8(sp)
    80003836:	6b02                	ld	s6,0(sp)
    80003838:	b7d9                	j	800037fe <ialloc+0x80>

000000008000383a <iupdate>:
{
    8000383a:	1101                	addi	sp,sp,-32
    8000383c:	ec06                	sd	ra,24(sp)
    8000383e:	e822                	sd	s0,16(sp)
    80003840:	e426                	sd	s1,8(sp)
    80003842:	e04a                	sd	s2,0(sp)
    80003844:	1000                	addi	s0,sp,32
    80003846:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003848:	415c                	lw	a5,4(a0)
    8000384a:	0037d79b          	srliw	a5,a5,0x3
    8000384e:	00022597          	auipc	a1,0x22
    80003852:	7ea5a583          	lw	a1,2026(a1) # 80026038 <sb+0x18>
    80003856:	9dbd                	addw	a1,a1,a5
    80003858:	4108                	lw	a0,0(a0)
    8000385a:	9e9ff0ef          	jal	80003242 <bread>
    8000385e:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003860:	0b850793          	addi	a5,a0,184
    80003864:	40d8                	lw	a4,4(s1)
    80003866:	8b1d                	andi	a4,a4,7
    80003868:	071e                	slli	a4,a4,0x7
    8000386a:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    8000386c:	0a449703          	lh	a4,164(s1)
    80003870:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003874:	0a649703          	lh	a4,166(s1)
    80003878:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    8000387c:	0a849703          	lh	a4,168(s1)
    80003880:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003884:	0aa49703          	lh	a4,170(s1)
    80003888:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    8000388c:	0ac4a703          	lw	a4,172(s1)
    80003890:	c798                	sw	a4,8(a5)
  dip->uid = ip->uid;
    80003892:	0b049703          	lh	a4,176(s1)
    80003896:	00e79623          	sh	a4,12(a5)
  dip->mode = ip->mode;
    8000389a:	0b249703          	lh	a4,178(s1)
    8000389e:	00e79723          	sh	a4,14(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800038a2:	03400613          	li	a2,52
    800038a6:	0b448593          	addi	a1,s1,180
    800038aa:	01078513          	addi	a0,a5,16
    800038ae:	d4efd0ef          	jal	80000dfc <memmove>
  log_write(bp);
    800038b2:	854a                	mv	a0,s2
    800038b4:	501000ef          	jal	800045b4 <log_write>
  brelse(bp);
    800038b8:	854a                	mv	a0,s2
    800038ba:	a99ff0ef          	jal	80003352 <brelse>
}
    800038be:	60e2                	ld	ra,24(sp)
    800038c0:	6442                	ld	s0,16(sp)
    800038c2:	64a2                	ld	s1,8(sp)
    800038c4:	6902                	ld	s2,0(sp)
    800038c6:	6105                	addi	sp,sp,32
    800038c8:	8082                	ret

00000000800038ca <idup>:
{
    800038ca:	1101                	addi	sp,sp,-32
    800038cc:	ec06                	sd	ra,24(sp)
    800038ce:	e822                	sd	s0,16(sp)
    800038d0:	e426                	sd	s1,8(sp)
    800038d2:	1000                	addi	s0,sp,32
    800038d4:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800038d6:	00022517          	auipc	a0,0x22
    800038da:	76a50513          	addi	a0,a0,1898 # 80026040 <itable>
    800038de:	baafd0ef          	jal	80000c88 <acquire>
  ip->ref++;
    800038e2:	449c                	lw	a5,8(s1)
    800038e4:	2785                	addiw	a5,a5,1
    800038e6:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800038e8:	00022517          	auipc	a0,0x22
    800038ec:	75850513          	addi	a0,a0,1880 # 80026040 <itable>
    800038f0:	c64fd0ef          	jal	80000d54 <release>
}
    800038f4:	8526                	mv	a0,s1
    800038f6:	60e2                	ld	ra,24(sp)
    800038f8:	6442                	ld	s0,16(sp)
    800038fa:	64a2                	ld	s1,8(sp)
    800038fc:	6105                	addi	sp,sp,32
    800038fe:	8082                	ret

0000000080003900 <ilock>:
{
    80003900:	1101                	addi	sp,sp,-32
    80003902:	ec06                	sd	ra,24(sp)
    80003904:	e822                	sd	s0,16(sp)
    80003906:	e426                	sd	s1,8(sp)
    80003908:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    8000390a:	c105                	beqz	a0,8000392a <ilock+0x2a>
    8000390c:	84aa                	mv	s1,a0
    8000390e:	451c                	lw	a5,8(a0)
    80003910:	00f05d63          	blez	a5,8000392a <ilock+0x2a>
  acquiresleep(&ip->lock);
    80003914:	0541                	addi	a0,a0,16
    80003916:	62d000ef          	jal	80004742 <acquiresleep>
  if (ip->valid == 0) {
    8000391a:	0a04a783          	lw	a5,160(s1)
    8000391e:	cf89                	beqz	a5,80003938 <ilock+0x38>
}
    80003920:	60e2                	ld	ra,24(sp)
    80003922:	6442                	ld	s0,16(sp)
    80003924:	64a2                	ld	s1,8(sp)
    80003926:	6105                	addi	sp,sp,32
    80003928:	8082                	ret
    8000392a:	e04a                	sd	s2,0(sp)
    panic("ilock");
    8000392c:	00006517          	auipc	a0,0x6
    80003930:	b4450513          	addi	a0,a0,-1212 # 80009470 <etext+0x470>
    80003934:	f23fc0ef          	jal	80000856 <panic>
    80003938:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000393a:	40dc                	lw	a5,4(s1)
    8000393c:	0037d79b          	srliw	a5,a5,0x3
    80003940:	00022597          	auipc	a1,0x22
    80003944:	6f85a583          	lw	a1,1784(a1) # 80026038 <sb+0x18>
    80003948:	9dbd                	addw	a1,a1,a5
    8000394a:	4088                	lw	a0,0(s1)
    8000394c:	8f7ff0ef          	jal	80003242 <bread>
    80003950:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003952:	0b850593          	addi	a1,a0,184
    80003956:	40dc                	lw	a5,4(s1)
    80003958:	8b9d                	andi	a5,a5,7
    8000395a:	079e                	slli	a5,a5,0x7
    8000395c:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000395e:	00059783          	lh	a5,0(a1)
    80003962:	0af49223          	sh	a5,164(s1)
    ip->major = dip->major;
    80003966:	00259783          	lh	a5,2(a1)
    8000396a:	0af49323          	sh	a5,166(s1)
    ip->minor = dip->minor;
    8000396e:	00459783          	lh	a5,4(a1)
    80003972:	0af49423          	sh	a5,168(s1)
    ip->nlink = dip->nlink;
    80003976:	00659783          	lh	a5,6(a1)
    8000397a:	0af49523          	sh	a5,170(s1)
    ip->size = dip->size;
    8000397e:	459c                	lw	a5,8(a1)
    80003980:	0af4a623          	sw	a5,172(s1)
    ip->uid = dip->uid;
    80003984:	00c59783          	lh	a5,12(a1)
    80003988:	0af49823          	sh	a5,176(s1)
    ip->mode = dip->mode;
    8000398c:	00e59783          	lh	a5,14(a1)
    80003990:	0af49923          	sh	a5,178(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003994:	03400613          	li	a2,52
    80003998:	05c1                	addi	a1,a1,16
    8000399a:	0b448513          	addi	a0,s1,180
    8000399e:	c5efd0ef          	jal	80000dfc <memmove>
    brelse(bp);
    800039a2:	854a                	mv	a0,s2
    800039a4:	9afff0ef          	jal	80003352 <brelse>
    ip->valid = 1;
    800039a8:	4785                	li	a5,1
    800039aa:	0af4a023          	sw	a5,160(s1)
    if (ip->type == 0)
    800039ae:	0a449783          	lh	a5,164(s1)
    800039b2:	c399                	beqz	a5,800039b8 <ilock+0xb8>
    800039b4:	6902                	ld	s2,0(sp)
    800039b6:	b7ad                	j	80003920 <ilock+0x20>
      panic("ilock: no type");
    800039b8:	00006517          	auipc	a0,0x6
    800039bc:	ac050513          	addi	a0,a0,-1344 # 80009478 <etext+0x478>
    800039c0:	e97fc0ef          	jal	80000856 <panic>

00000000800039c4 <iunlock>:
{
    800039c4:	1101                	addi	sp,sp,-32
    800039c6:	ec06                	sd	ra,24(sp)
    800039c8:	e822                	sd	s0,16(sp)
    800039ca:	e426                	sd	s1,8(sp)
    800039cc:	e04a                	sd	s2,0(sp)
    800039ce:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800039d0:	c505                	beqz	a0,800039f8 <iunlock+0x34>
    800039d2:	84aa                	mv	s1,a0
    800039d4:	01050913          	addi	s2,a0,16
    800039d8:	854a                	mv	a0,s2
    800039da:	64f000ef          	jal	80004828 <holdingsleep>
    800039de:	cd09                	beqz	a0,800039f8 <iunlock+0x34>
    800039e0:	449c                	lw	a5,8(s1)
    800039e2:	00f05b63          	blez	a5,800039f8 <iunlock+0x34>
  releasesleep(&ip->lock);
    800039e6:	854a                	mv	a0,s2
    800039e8:	5f9000ef          	jal	800047e0 <releasesleep>
}
    800039ec:	60e2                	ld	ra,24(sp)
    800039ee:	6442                	ld	s0,16(sp)
    800039f0:	64a2                	ld	s1,8(sp)
    800039f2:	6902                	ld	s2,0(sp)
    800039f4:	6105                	addi	sp,sp,32
    800039f6:	8082                	ret
    panic("iunlock");
    800039f8:	00006517          	auipc	a0,0x6
    800039fc:	a9050513          	addi	a0,a0,-1392 # 80009488 <etext+0x488>
    80003a00:	e57fc0ef          	jal	80000856 <panic>

0000000080003a04 <check_perm>:
{
    80003a04:	1101                	addi	sp,sp,-32
    80003a06:	ec06                	sd	ra,24(sp)
    80003a08:	e822                	sd	s0,16(sp)
    80003a0a:	e426                	sd	s1,8(sp)
    80003a0c:	e04a                	sd	s2,0(sp)
    80003a0e:	1000                	addi	s0,sp,32
    80003a10:	892a                	mv	s2,a0
    80003a12:	84ae                	mv	s1,a1
  struct proc *p = myproc();
    80003a14:	840fe0ef          	jal	80001a54 <myproc>
  if (p == 0)
    80003a18:	cd0d                	beqz	a0,80003a52 <check_perm+0x4e>
  if (p->uid == 0) {
    80003a1a:	1d852783          	lw	a5,472(a0)
    80003a1e:	ef89                	bnez	a5,80003a38 <check_perm+0x34>
    if (mask & PERM_EXEC) {
    80003a20:	0014f513          	andi	a0,s1,1
    80003a24:	c51d                	beqz	a0,80003a52 <check_perm+0x4e>
      if ((ip->mode & 0111) == 0)
    80003a26:	0b295503          	lhu	a0,178(s2)
    80003a2a:	04957513          	andi	a0,a0,73
    80003a2e:	00153513          	seqz	a0,a0
    80003a32:	40a0053b          	negw	a0,a0
    80003a36:	a831                	j	80003a52 <check_perm+0x4e>
  if (p->uid == ip->uid) {
    80003a38:	0b091703          	lh	a4,176(s2)
    80003a3c:	02f70163          	beq	a4,a5,80003a5e <check_perm+0x5a>
    effective_bits = ip->mode & 07;
    80003a40:	0b295503          	lhu	a0,178(s2)
    80003a44:	891d                	andi	a0,a0,7
  if ((effective_bits & mask) == mask)
    80003a46:	8d65                	and	a0,a0,s1
    80003a48:	8d05                	sub	a0,a0,s1
    80003a4a:	00a03533          	snez	a0,a0
    80003a4e:	40a0053b          	negw	a0,a0
}
    80003a52:	60e2                	ld	ra,24(sp)
    80003a54:	6442                	ld	s0,16(sp)
    80003a56:	64a2                	ld	s1,8(sp)
    80003a58:	6902                	ld	s2,0(sp)
    80003a5a:	6105                	addi	sp,sp,32
    80003a5c:	8082                	ret
    effective_bits = (ip->mode >> 6) & 07;
    80003a5e:	0b291503          	lh	a0,178(s2)
    80003a62:	03751793          	slli	a5,a0,0x37
    80003a66:	03d7d513          	srli	a0,a5,0x3d
    80003a6a:	bff1                	j	80003a46 <check_perm+0x42>

0000000080003a6c <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003a6c:	7179                	addi	sp,sp,-48
    80003a6e:	f406                	sd	ra,40(sp)
    80003a70:	f022                	sd	s0,32(sp)
    80003a72:	ec26                	sd	s1,24(sp)
    80003a74:	e84a                	sd	s2,16(sp)
    80003a76:	e44e                	sd	s3,8(sp)
    80003a78:	1800                	addi	s0,sp,48
    80003a7a:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003a7c:	0b450493          	addi	s1,a0,180
    80003a80:	0e450913          	addi	s2,a0,228
    80003a84:	a021                	j	80003a8c <itrunc+0x20>
    80003a86:	0491                	addi	s1,s1,4
    80003a88:	01248b63          	beq	s1,s2,80003a9e <itrunc+0x32>
    if (ip->addrs[i]) {
    80003a8c:	408c                	lw	a1,0(s1)
    80003a8e:	dde5                	beqz	a1,80003a86 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003a90:	0009a503          	lw	a0,0(s3)
    80003a94:	9b7ff0ef          	jal	8000344a <bfree>
      ip->addrs[i] = 0;
    80003a98:	0004a023          	sw	zero,0(s1)
    80003a9c:	b7ed                	j	80003a86 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    80003a9e:	0e49a583          	lw	a1,228(s3)
    80003aa2:	ed89                	bnez	a1,80003abc <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003aa4:	0a09a623          	sw	zero,172(s3)
  iupdate(ip);
    80003aa8:	854e                	mv	a0,s3
    80003aaa:	d91ff0ef          	jal	8000383a <iupdate>
}
    80003aae:	70a2                	ld	ra,40(sp)
    80003ab0:	7402                	ld	s0,32(sp)
    80003ab2:	64e2                	ld	s1,24(sp)
    80003ab4:	6942                	ld	s2,16(sp)
    80003ab6:	69a2                	ld	s3,8(sp)
    80003ab8:	6145                	addi	sp,sp,48
    80003aba:	8082                	ret
    80003abc:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003abe:	0009a503          	lw	a0,0(s3)
    80003ac2:	f80ff0ef          	jal	80003242 <bread>
    80003ac6:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    80003ac8:	0b850493          	addi	s1,a0,184
    80003acc:	4b850913          	addi	s2,a0,1208
    80003ad0:	a021                	j	80003ad8 <itrunc+0x6c>
    80003ad2:	0491                	addi	s1,s1,4
    80003ad4:	01248963          	beq	s1,s2,80003ae6 <itrunc+0x7a>
      if (a[j])
    80003ad8:	408c                	lw	a1,0(s1)
    80003ada:	dde5                	beqz	a1,80003ad2 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003adc:	0009a503          	lw	a0,0(s3)
    80003ae0:	96bff0ef          	jal	8000344a <bfree>
    80003ae4:	b7fd                	j	80003ad2 <itrunc+0x66>
    brelse(bp);
    80003ae6:	8552                	mv	a0,s4
    80003ae8:	86bff0ef          	jal	80003352 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003aec:	0e49a583          	lw	a1,228(s3)
    80003af0:	0009a503          	lw	a0,0(s3)
    80003af4:	957ff0ef          	jal	8000344a <bfree>
    ip->addrs[NDIRECT] = 0;
    80003af8:	0e09a223          	sw	zero,228(s3)
    80003afc:	6a02                	ld	s4,0(sp)
    80003afe:	b75d                	j	80003aa4 <itrunc+0x38>

0000000080003b00 <iput>:
{
    80003b00:	7179                	addi	sp,sp,-48
    80003b02:	f406                	sd	ra,40(sp)
    80003b04:	f022                	sd	s0,32(sp)
    80003b06:	ec26                	sd	s1,24(sp)
    80003b08:	1800                	addi	s0,sp,48
    80003b0a:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003b0c:	00022517          	auipc	a0,0x22
    80003b10:	53450513          	addi	a0,a0,1332 # 80026040 <itable>
    80003b14:	974fd0ef          	jal	80000c88 <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003b18:	449c                	lw	a5,8(s1)
    80003b1a:	4705                	li	a4,1
    80003b1c:	00e78f63          	beq	a5,a4,80003b3a <iput+0x3a>
  ip->ref--;
    80003b20:	37fd                	addiw	a5,a5,-1
    80003b22:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003b24:	00022517          	auipc	a0,0x22
    80003b28:	51c50513          	addi	a0,a0,1308 # 80026040 <itable>
    80003b2c:	a28fd0ef          	jal	80000d54 <release>
}
    80003b30:	70a2                	ld	ra,40(sp)
    80003b32:	7402                	ld	s0,32(sp)
    80003b34:	64e2                	ld	s1,24(sp)
    80003b36:	6145                	addi	sp,sp,48
    80003b38:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003b3a:	0a04a703          	lw	a4,160(s1)
    80003b3e:	d36d                	beqz	a4,80003b20 <iput+0x20>
    80003b40:	e84a                	sd	s2,16(sp)
    80003b42:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    80003b44:	0004aa03          	lw	s4,0(s1)
    80003b48:	0044a903          	lw	s2,4(s1)
  if (last) {
    80003b4c:	0aa49703          	lh	a4,170(s1)
    80003b50:	ef3d                	bnez	a4,80003bce <iput+0xce>
    80003b52:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    80003b54:	01048793          	addi	a5,s1,16
    80003b58:	89be                	mv	s3,a5
    80003b5a:	853e                	mv	a0,a5
    80003b5c:	3e7000ef          	jal	80004742 <acquiresleep>
    release(&itable.lock);
    80003b60:	00022517          	auipc	a0,0x22
    80003b64:	4e050513          	addi	a0,a0,1248 # 80026040 <itable>
    80003b68:	9ecfd0ef          	jal	80000d54 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    80003b6c:	8526                	mv	a0,s1
    80003b6e:	effff0ef          	jal	80003a6c <itrunc>
    ip->valid = 0;
    80003b72:	0a04a023          	sw	zero,160(s1)
    releasesleep(&ip->lock);
    80003b76:	854e                	mv	a0,s3
    80003b78:	469000ef          	jal	800047e0 <releasesleep>
    acquire(&itable.lock);
    80003b7c:	00022517          	auipc	a0,0x22
    80003b80:	4c450513          	addi	a0,a0,1220 # 80026040 <itable>
    80003b84:	904fd0ef          	jal	80000c88 <acquire>
  ip->ref--;
    80003b88:	449c                	lw	a5,8(s1)
    80003b8a:	37fd                	addiw	a5,a5,-1
    80003b8c:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003b8e:	00022517          	auipc	a0,0x22
    80003b92:	4b250513          	addi	a0,a0,1202 # 80026040 <itable>
    80003b96:	9befd0ef          	jal	80000d54 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003b9a:	0039579b          	srliw	a5,s2,0x3
    80003b9e:	00022597          	auipc	a1,0x22
    80003ba2:	49a5a583          	lw	a1,1178(a1) # 80026038 <sb+0x18>
    80003ba6:	9dbd                	addw	a1,a1,a5
    80003ba8:	8552                	mv	a0,s4
    80003baa:	e98ff0ef          	jal	80003242 <bread>
    80003bae:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003bb0:	00797793          	andi	a5,s2,7
  dip->type = 0;
    80003bb4:	079e                	slli	a5,a5,0x7
    80003bb6:	97aa                	add	a5,a5,a0
    80003bb8:	0a079c23          	sh	zero,184(a5)
  log_write(bp);
    80003bbc:	1f9000ef          	jal	800045b4 <log_write>
  brelse(bp);
    80003bc0:	8526                	mv	a0,s1
    80003bc2:	f90ff0ef          	jal	80003352 <brelse>
}
    80003bc6:	6942                	ld	s2,16(sp)
    80003bc8:	69a2                	ld	s3,8(sp)
    80003bca:	6a02                	ld	s4,0(sp)
    80003bcc:	b795                	j	80003b30 <iput+0x30>
    80003bce:	6942                	ld	s2,16(sp)
    80003bd0:	6a02                	ld	s4,0(sp)
    80003bd2:	b7b9                	j	80003b20 <iput+0x20>

0000000080003bd4 <iunlockput>:
{
    80003bd4:	1101                	addi	sp,sp,-32
    80003bd6:	ec06                	sd	ra,24(sp)
    80003bd8:	e822                	sd	s0,16(sp)
    80003bda:	e426                	sd	s1,8(sp)
    80003bdc:	1000                	addi	s0,sp,32
    80003bde:	84aa                	mv	s1,a0
  iunlock(ip);
    80003be0:	de5ff0ef          	jal	800039c4 <iunlock>
  iput(ip);
    80003be4:	8526                	mv	a0,s1
    80003be6:	f1bff0ef          	jal	80003b00 <iput>
}
    80003bea:	60e2                	ld	ra,24(sp)
    80003bec:	6442                	ld	s0,16(sp)
    80003bee:	64a2                	ld	s1,8(sp)
    80003bf0:	6105                	addi	sp,sp,32
    80003bf2:	8082                	ret

0000000080003bf4 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003bf4:	00022717          	auipc	a4,0x22
    80003bf8:	43872703          	lw	a4,1080(a4) # 8002602c <sb+0xc>
    80003bfc:	4785                	li	a5,1
    80003bfe:	0ae7fe63          	bgeu	a5,a4,80003cba <ireclaim+0xc6>
{
    80003c02:	7139                	addi	sp,sp,-64
    80003c04:	fc06                	sd	ra,56(sp)
    80003c06:	f822                	sd	s0,48(sp)
    80003c08:	f426                	sd	s1,40(sp)
    80003c0a:	f04a                	sd	s2,32(sp)
    80003c0c:	ec4e                	sd	s3,24(sp)
    80003c0e:	e852                	sd	s4,16(sp)
    80003c10:	e456                	sd	s5,8(sp)
    80003c12:	e05a                	sd	s6,0(sp)
    80003c14:	0080                	addi	s0,sp,64
    80003c16:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003c18:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003c1a:	00022a17          	auipc	s4,0x22
    80003c1e:	406a0a13          	addi	s4,s4,1030 # 80026020 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    80003c22:	00006b17          	auipc	s6,0x6
    80003c26:	86eb0b13          	addi	s6,s6,-1938 # 80009490 <etext+0x490>
    80003c2a:	a099                	j	80003c70 <ireclaim+0x7c>
    80003c2c:	85ce                	mv	a1,s3
    80003c2e:	855a                	mv	a0,s6
    80003c30:	8fdfc0ef          	jal	8000052c <printk>
      ip = iget(dev, inum);
    80003c34:	85ce                	mv	a1,s3
    80003c36:	8556                	mv	a0,s5
    80003c38:	a45ff0ef          	jal	8000367c <iget>
    80003c3c:	89aa                	mv	s3,a0
    brelse(bp);
    80003c3e:	854a                	mv	a0,s2
    80003c40:	f12ff0ef          	jal	80003352 <brelse>
    if (ip) {
    80003c44:	00098f63          	beqz	s3,80003c62 <ireclaim+0x6e>
      begin_op();
    80003c48:	7be000ef          	jal	80004406 <begin_op>
      ilock(ip);
    80003c4c:	854e                	mv	a0,s3
    80003c4e:	cb3ff0ef          	jal	80003900 <ilock>
      iunlock(ip);
    80003c52:	854e                	mv	a0,s3
    80003c54:	d71ff0ef          	jal	800039c4 <iunlock>
      iput(ip);
    80003c58:	854e                	mv	a0,s3
    80003c5a:	ea7ff0ef          	jal	80003b00 <iput>
      end_op();
    80003c5e:	035000ef          	jal	80004492 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003c62:	0485                	addi	s1,s1,1
    80003c64:	00ca2703          	lw	a4,12(s4)
    80003c68:	0004879b          	sext.w	a5,s1
    80003c6c:	02e7fd63          	bgeu	a5,a4,80003ca6 <ireclaim+0xb2>
    80003c70:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003c74:	0034d593          	srli	a1,s1,0x3
    80003c78:	018a2783          	lw	a5,24(s4)
    80003c7c:	9dbd                	addw	a1,a1,a5
    80003c7e:	8556                	mv	a0,s5
    80003c80:	dc2ff0ef          	jal	80003242 <bread>
    80003c84:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003c86:	0b850793          	addi	a5,a0,184
    80003c8a:	0079f713          	andi	a4,s3,7
    80003c8e:	071e                	slli	a4,a4,0x7
    80003c90:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    80003c92:	00079703          	lh	a4,0(a5)
    80003c96:	c701                	beqz	a4,80003c9e <ireclaim+0xaa>
    80003c98:	00679783          	lh	a5,6(a5)
    80003c9c:	dbc1                	beqz	a5,80003c2c <ireclaim+0x38>
    brelse(bp);
    80003c9e:	854a                	mv	a0,s2
    80003ca0:	eb2ff0ef          	jal	80003352 <brelse>
    if (ip) {
    80003ca4:	bf7d                	j	80003c62 <ireclaim+0x6e>
}
    80003ca6:	70e2                	ld	ra,56(sp)
    80003ca8:	7442                	ld	s0,48(sp)
    80003caa:	74a2                	ld	s1,40(sp)
    80003cac:	7902                	ld	s2,32(sp)
    80003cae:	69e2                	ld	s3,24(sp)
    80003cb0:	6a42                	ld	s4,16(sp)
    80003cb2:	6aa2                	ld	s5,8(sp)
    80003cb4:	6b02                	ld	s6,0(sp)
    80003cb6:	6121                	addi	sp,sp,64
    80003cb8:	8082                	ret
    80003cba:	8082                	ret

0000000080003cbc <fsinit>:
{
    80003cbc:	1101                	addi	sp,sp,-32
    80003cbe:	ec06                	sd	ra,24(sp)
    80003cc0:	e822                	sd	s0,16(sp)
    80003cc2:	e426                	sd	s1,8(sp)
    80003cc4:	e04a                	sd	s2,0(sp)
    80003cc6:	1000                	addi	s0,sp,32
    80003cc8:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003cca:	4585                	li	a1,1
    80003ccc:	d76ff0ef          	jal	80003242 <bread>
    80003cd0:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003cd2:	02000613          	li	a2,32
    80003cd6:	0b850593          	addi	a1,a0,184
    80003cda:	00022517          	auipc	a0,0x22
    80003cde:	34650513          	addi	a0,a0,838 # 80026020 <sb>
    80003ce2:	91afd0ef          	jal	80000dfc <memmove>
  brelse(bp);
    80003ce6:	8526                	mv	a0,s1
    80003ce8:	e6aff0ef          	jal	80003352 <brelse>
  if (sb.magic != FSMAGIC)
    80003cec:	00022717          	auipc	a4,0x22
    80003cf0:	33472703          	lw	a4,820(a4) # 80026020 <sb>
    80003cf4:	102037b7          	lui	a5,0x10203
    80003cf8:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003cfc:	02f71263          	bne	a4,a5,80003d20 <fsinit+0x64>
  initlog(dev, &sb);
    80003d00:	00022597          	auipc	a1,0x22
    80003d04:	32058593          	addi	a1,a1,800 # 80026020 <sb>
    80003d08:	854a                	mv	a0,s2
    80003d0a:	676000ef          	jal	80004380 <initlog>
  ireclaim(dev);
    80003d0e:	854a                	mv	a0,s2
    80003d10:	ee5ff0ef          	jal	80003bf4 <ireclaim>
}
    80003d14:	60e2                	ld	ra,24(sp)
    80003d16:	6442                	ld	s0,16(sp)
    80003d18:	64a2                	ld	s1,8(sp)
    80003d1a:	6902                	ld	s2,0(sp)
    80003d1c:	6105                	addi	sp,sp,32
    80003d1e:	8082                	ret
    panic("invalid file system");
    80003d20:	00005517          	auipc	a0,0x5
    80003d24:	79050513          	addi	a0,a0,1936 # 800094b0 <etext+0x4b0>
    80003d28:	b2ffc0ef          	jal	80000856 <panic>

0000000080003d2c <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003d2c:	1141                	addi	sp,sp,-16
    80003d2e:	e406                	sd	ra,8(sp)
    80003d30:	e022                	sd	s0,0(sp)
    80003d32:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003d34:	411c                	lw	a5,0(a0)
    80003d36:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003d38:	415c                	lw	a5,4(a0)
    80003d3a:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003d3c:	0a451783          	lh	a5,164(a0)
    80003d40:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003d44:	0aa51783          	lh	a5,170(a0)
    80003d48:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003d4c:	0ac56783          	lwu	a5,172(a0)
    80003d50:	e99c                	sd	a5,16(a1)
}
    80003d52:	60a2                	ld	ra,8(sp)
    80003d54:	6402                	ld	s0,0(sp)
    80003d56:	0141                	addi	sp,sp,16
    80003d58:	8082                	ret

0000000080003d5a <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003d5a:	0ac52783          	lw	a5,172(a0)
    80003d5e:	0ed7e663          	bltu	a5,a3,80003e4a <readi+0xf0>
{
    80003d62:	7159                	addi	sp,sp,-112
    80003d64:	f486                	sd	ra,104(sp)
    80003d66:	f0a2                	sd	s0,96(sp)
    80003d68:	eca6                	sd	s1,88(sp)
    80003d6a:	e0d2                	sd	s4,64(sp)
    80003d6c:	fc56                	sd	s5,56(sp)
    80003d6e:	f85a                	sd	s6,48(sp)
    80003d70:	f45e                	sd	s7,40(sp)
    80003d72:	1880                	addi	s0,sp,112
    80003d74:	8b2a                	mv	s6,a0
    80003d76:	8bae                	mv	s7,a1
    80003d78:	8a32                	mv	s4,a2
    80003d7a:	84b6                	mv	s1,a3
    80003d7c:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003d7e:	9f35                	addw	a4,a4,a3
    return 0;
    80003d80:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003d82:	0ad76b63          	bltu	a4,a3,80003e38 <readi+0xde>
    80003d86:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80003d88:	00e7f463          	bgeu	a5,a4,80003d90 <readi+0x36>
    n = ip->size - off;
    80003d8c:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003d90:	080a8b63          	beqz	s5,80003e26 <readi+0xcc>
    80003d94:	e8ca                	sd	s2,80(sp)
    80003d96:	f062                	sd	s8,32(sp)
    80003d98:	ec66                	sd	s9,24(sp)
    80003d9a:	e86a                	sd	s10,16(sp)
    80003d9c:	e46e                	sd	s11,8(sp)
    80003d9e:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003da0:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003da4:	5c7d                	li	s8,-1
    80003da6:	a80d                	j	80003dd8 <readi+0x7e>
    80003da8:	020d1d93          	slli	s11,s10,0x20
    80003dac:	020ddd93          	srli	s11,s11,0x20
    80003db0:	0b890613          	addi	a2,s2,184
    80003db4:	86ee                	mv	a3,s11
    80003db6:	963e                	add	a2,a2,a5
    80003db8:	85d2                	mv	a1,s4
    80003dba:	855e                	mv	a0,s7
    80003dbc:	ebcfe0ef          	jal	80002478 <either_copyout>
    80003dc0:	05850363          	beq	a0,s8,80003e06 <readi+0xac>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003dc4:	854a                	mv	a0,s2
    80003dc6:	d8cff0ef          	jal	80003352 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003dca:	013d09bb          	addw	s3,s10,s3
    80003dce:	009d04bb          	addw	s1,s10,s1
    80003dd2:	9a6e                	add	s4,s4,s11
    80003dd4:	0559f363          	bgeu	s3,s5,80003e1a <readi+0xc0>
    uint addr = bmap(ip, off / BSIZE);
    80003dd8:	00a4d59b          	srliw	a1,s1,0xa
    80003ddc:	855a                	mv	a0,s6
    80003dde:	fdeff0ef          	jal	800035bc <bmap>
    80003de2:	85aa                	mv	a1,a0
    if (addr == 0)
    80003de4:	c139                	beqz	a0,80003e2a <readi+0xd0>
    bp = bread(ip->dev, addr);
    80003de6:	000b2503          	lw	a0,0(s6)
    80003dea:	c58ff0ef          	jal	80003242 <bread>
    80003dee:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003df0:	3ff4f793          	andi	a5,s1,1023
    80003df4:	40fc873b          	subw	a4,s9,a5
    80003df8:	413a86bb          	subw	a3,s5,s3
    80003dfc:	8d3a                	mv	s10,a4
    80003dfe:	fae6f5e3          	bgeu	a3,a4,80003da8 <readi+0x4e>
    80003e02:	8d36                	mv	s10,a3
    80003e04:	b755                	j	80003da8 <readi+0x4e>
      brelse(bp);
    80003e06:	854a                	mv	a0,s2
    80003e08:	d4aff0ef          	jal	80003352 <brelse>
      tot = -1;
    80003e0c:	59fd                	li	s3,-1
      break;
    80003e0e:	6946                	ld	s2,80(sp)
    80003e10:	7c02                	ld	s8,32(sp)
    80003e12:	6ce2                	ld	s9,24(sp)
    80003e14:	6d42                	ld	s10,16(sp)
    80003e16:	6da2                	ld	s11,8(sp)
    80003e18:	a831                	j	80003e34 <readi+0xda>
    80003e1a:	6946                	ld	s2,80(sp)
    80003e1c:	7c02                	ld	s8,32(sp)
    80003e1e:	6ce2                	ld	s9,24(sp)
    80003e20:	6d42                	ld	s10,16(sp)
    80003e22:	6da2                	ld	s11,8(sp)
    80003e24:	a801                	j	80003e34 <readi+0xda>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003e26:	89d6                	mv	s3,s5
    80003e28:	a031                	j	80003e34 <readi+0xda>
    80003e2a:	6946                	ld	s2,80(sp)
    80003e2c:	7c02                	ld	s8,32(sp)
    80003e2e:	6ce2                	ld	s9,24(sp)
    80003e30:	6d42                	ld	s10,16(sp)
    80003e32:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003e34:	854e                	mv	a0,s3
    80003e36:	69a6                	ld	s3,72(sp)
}
    80003e38:	70a6                	ld	ra,104(sp)
    80003e3a:	7406                	ld	s0,96(sp)
    80003e3c:	64e6                	ld	s1,88(sp)
    80003e3e:	6a06                	ld	s4,64(sp)
    80003e40:	7ae2                	ld	s5,56(sp)
    80003e42:	7b42                	ld	s6,48(sp)
    80003e44:	7ba2                	ld	s7,40(sp)
    80003e46:	6165                	addi	sp,sp,112
    80003e48:	8082                	ret
    return 0;
    80003e4a:	4501                	li	a0,0
}
    80003e4c:	8082                	ret

0000000080003e4e <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003e4e:	0ac52783          	lw	a5,172(a0)
    80003e52:	0ed7ee63          	bltu	a5,a3,80003f4e <writei+0x100>
{
    80003e56:	7159                	addi	sp,sp,-112
    80003e58:	f486                	sd	ra,104(sp)
    80003e5a:	f0a2                	sd	s0,96(sp)
    80003e5c:	e8ca                	sd	s2,80(sp)
    80003e5e:	e0d2                	sd	s4,64(sp)
    80003e60:	fc56                	sd	s5,56(sp)
    80003e62:	f85a                	sd	s6,48(sp)
    80003e64:	f45e                	sd	s7,40(sp)
    80003e66:	1880                	addi	s0,sp,112
    80003e68:	8aaa                	mv	s5,a0
    80003e6a:	8bae                	mv	s7,a1
    80003e6c:	8a32                	mv	s4,a2
    80003e6e:	8936                	mv	s2,a3
    80003e70:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003e72:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003e76:	00043737          	lui	a4,0x43
    80003e7a:	0cf76c63          	bltu	a4,a5,80003f52 <writei+0x104>
    80003e7e:	0cd7ea63          	bltu	a5,a3,80003f52 <writei+0x104>
    80003e82:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003e84:	0a0b0d63          	beqz	s6,80003f3e <writei+0xf0>
    80003e88:	eca6                	sd	s1,88(sp)
    80003e8a:	f062                	sd	s8,32(sp)
    80003e8c:	ec66                	sd	s9,24(sp)
    80003e8e:	e86a                	sd	s10,16(sp)
    80003e90:	e46e                	sd	s11,8(sp)
    80003e92:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003e94:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003e98:	5c7d                	li	s8,-1
    80003e9a:	a825                	j	80003ed2 <writei+0x84>
    80003e9c:	020d1d93          	slli	s11,s10,0x20
    80003ea0:	020ddd93          	srli	s11,s11,0x20
    80003ea4:	0b848513          	addi	a0,s1,184
    80003ea8:	86ee                	mv	a3,s11
    80003eaa:	8652                	mv	a2,s4
    80003eac:	85de                	mv	a1,s7
    80003eae:	953e                	add	a0,a0,a5
    80003eb0:	e14fe0ef          	jal	800024c4 <either_copyin>
    80003eb4:	05850663          	beq	a0,s8,80003f00 <writei+0xb2>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003eb8:	8526                	mv	a0,s1
    80003eba:	6fa000ef          	jal	800045b4 <log_write>
    brelse(bp);
    80003ebe:	8526                	mv	a0,s1
    80003ec0:	c92ff0ef          	jal	80003352 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003ec4:	013d09bb          	addw	s3,s10,s3
    80003ec8:	012d093b          	addw	s2,s10,s2
    80003ecc:	9a6e                	add	s4,s4,s11
    80003ece:	0369ff63          	bgeu	s3,s6,80003f0c <writei+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80003ed2:	00a9559b          	srliw	a1,s2,0xa
    80003ed6:	8556                	mv	a0,s5
    80003ed8:	ee4ff0ef          	jal	800035bc <bmap>
    80003edc:	85aa                	mv	a1,a0
    if (addr == 0)
    80003ede:	c51d                	beqz	a0,80003f0c <writei+0xbe>
    bp = bread(ip->dev, addr);
    80003ee0:	000aa503          	lw	a0,0(s5)
    80003ee4:	b5eff0ef          	jal	80003242 <bread>
    80003ee8:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003eea:	3ff97793          	andi	a5,s2,1023
    80003eee:	40fc873b          	subw	a4,s9,a5
    80003ef2:	413b06bb          	subw	a3,s6,s3
    80003ef6:	8d3a                	mv	s10,a4
    80003ef8:	fae6f2e3          	bgeu	a3,a4,80003e9c <writei+0x4e>
    80003efc:	8d36                	mv	s10,a3
    80003efe:	bf79                	j	80003e9c <writei+0x4e>
      log_write(bp);
    80003f00:	8526                	mv	a0,s1
    80003f02:	6b2000ef          	jal	800045b4 <log_write>
      brelse(bp);
    80003f06:	8526                	mv	a0,s1
    80003f08:	c4aff0ef          	jal	80003352 <brelse>
  }

  if (off > ip->size)
    80003f0c:	0acaa783          	lw	a5,172(s5)
    80003f10:	0327f963          	bgeu	a5,s2,80003f42 <writei+0xf4>
    ip->size = off;
    80003f14:	0b2aa623          	sw	s2,172(s5)
    80003f18:	64e6                	ld	s1,88(sp)
    80003f1a:	7c02                	ld	s8,32(sp)
    80003f1c:	6ce2                	ld	s9,24(sp)
    80003f1e:	6d42                	ld	s10,16(sp)
    80003f20:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003f22:	8556                	mv	a0,s5
    80003f24:	917ff0ef          	jal	8000383a <iupdate>

  return tot;
    80003f28:	854e                	mv	a0,s3
    80003f2a:	69a6                	ld	s3,72(sp)
}
    80003f2c:	70a6                	ld	ra,104(sp)
    80003f2e:	7406                	ld	s0,96(sp)
    80003f30:	6946                	ld	s2,80(sp)
    80003f32:	6a06                	ld	s4,64(sp)
    80003f34:	7ae2                	ld	s5,56(sp)
    80003f36:	7b42                	ld	s6,48(sp)
    80003f38:	7ba2                	ld	s7,40(sp)
    80003f3a:	6165                	addi	sp,sp,112
    80003f3c:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003f3e:	89da                	mv	s3,s6
    80003f40:	b7cd                	j	80003f22 <writei+0xd4>
    80003f42:	64e6                	ld	s1,88(sp)
    80003f44:	7c02                	ld	s8,32(sp)
    80003f46:	6ce2                	ld	s9,24(sp)
    80003f48:	6d42                	ld	s10,16(sp)
    80003f4a:	6da2                	ld	s11,8(sp)
    80003f4c:	bfd9                	j	80003f22 <writei+0xd4>
    return -1;
    80003f4e:	557d                	li	a0,-1
}
    80003f50:	8082                	ret
    return -1;
    80003f52:	557d                	li	a0,-1
    80003f54:	bfe1                	j	80003f2c <writei+0xde>

0000000080003f56 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003f56:	1141                	addi	sp,sp,-16
    80003f58:	e406                	sd	ra,8(sp)
    80003f5a:	e022                	sd	s0,0(sp)
    80003f5c:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003f5e:	4639                	li	a2,14
    80003f60:	f11fc0ef          	jal	80000e70 <strncmp>
}
    80003f64:	60a2                	ld	ra,8(sp)
    80003f66:	6402                	ld	s0,0(sp)
    80003f68:	0141                	addi	sp,sp,16
    80003f6a:	8082                	ret

0000000080003f6c <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003f6c:	711d                	addi	sp,sp,-96
    80003f6e:	ec86                	sd	ra,88(sp)
    80003f70:	e8a2                	sd	s0,80(sp)
    80003f72:	e4a6                	sd	s1,72(sp)
    80003f74:	e0ca                	sd	s2,64(sp)
    80003f76:	fc4e                	sd	s3,56(sp)
    80003f78:	f852                	sd	s4,48(sp)
    80003f7a:	f456                	sd	s5,40(sp)
    80003f7c:	f05a                	sd	s6,32(sp)
    80003f7e:	ec5e                	sd	s7,24(sp)
    80003f80:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003f82:	0a451703          	lh	a4,164(a0)
    80003f86:	4785                	li	a5,1
    80003f88:	02f71063          	bne	a4,a5,80003fa8 <dirlookup+0x3c>
    80003f8c:	892a                	mv	s2,a0
    80003f8e:	8aae                	mv	s5,a1
    80003f90:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003f92:	0ac52783          	lw	a5,172(a0)
    80003f96:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003f98:	fa040a13          	addi	s4,s0,-96
    80003f9c:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003f9e:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003fa2:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003fa4:	e39d                	bnez	a5,80003fca <dirlookup+0x5e>
    80003fa6:	a8b9                	j	80004004 <dirlookup+0x98>
    panic("dirlookup not DIR");
    80003fa8:	00005517          	auipc	a0,0x5
    80003fac:	52050513          	addi	a0,a0,1312 # 800094c8 <etext+0x4c8>
    80003fb0:	8a7fc0ef          	jal	80000856 <panic>
      panic("dirlookup read");
    80003fb4:	00005517          	auipc	a0,0x5
    80003fb8:	52c50513          	addi	a0,a0,1324 # 800094e0 <etext+0x4e0>
    80003fbc:	89bfc0ef          	jal	80000856 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003fc0:	24c1                	addiw	s1,s1,16
    80003fc2:	0ac92783          	lw	a5,172(s2)
    80003fc6:	02f4fe63          	bgeu	s1,a5,80004002 <dirlookup+0x96>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003fca:	874e                	mv	a4,s3
    80003fcc:	86a6                	mv	a3,s1
    80003fce:	8652                	mv	a2,s4
    80003fd0:	4581                	li	a1,0
    80003fd2:	854a                	mv	a0,s2
    80003fd4:	d87ff0ef          	jal	80003d5a <readi>
    80003fd8:	fd351ee3          	bne	a0,s3,80003fb4 <dirlookup+0x48>
    if (de.inum == 0)
    80003fdc:	fa045783          	lhu	a5,-96(s0)
    80003fe0:	d3e5                	beqz	a5,80003fc0 <dirlookup+0x54>
    if (namecmp(name, de.name) == 0) {
    80003fe2:	85da                	mv	a1,s6
    80003fe4:	8556                	mv	a0,s5
    80003fe6:	f71ff0ef          	jal	80003f56 <namecmp>
    80003fea:	f979                	bnez	a0,80003fc0 <dirlookup+0x54>
      if (poff)
    80003fec:	000b8463          	beqz	s7,80003ff4 <dirlookup+0x88>
        *poff = off;
    80003ff0:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003ff4:	fa045583          	lhu	a1,-96(s0)
    80003ff8:	00092503          	lw	a0,0(s2)
    80003ffc:	e80ff0ef          	jal	8000367c <iget>
    80004000:	a011                	j	80004004 <dirlookup+0x98>
  return 0;
    80004002:	4501                	li	a0,0
}
    80004004:	60e6                	ld	ra,88(sp)
    80004006:	6446                	ld	s0,80(sp)
    80004008:	64a6                	ld	s1,72(sp)
    8000400a:	6906                	ld	s2,64(sp)
    8000400c:	79e2                	ld	s3,56(sp)
    8000400e:	7a42                	ld	s4,48(sp)
    80004010:	7aa2                	ld	s5,40(sp)
    80004012:	7b02                	ld	s6,32(sp)
    80004014:	6be2                	ld	s7,24(sp)
    80004016:	6125                	addi	sp,sp,96
    80004018:	8082                	ret

000000008000401a <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    8000401a:	711d                	addi	sp,sp,-96
    8000401c:	ec86                	sd	ra,88(sp)
    8000401e:	e8a2                	sd	s0,80(sp)
    80004020:	e4a6                	sd	s1,72(sp)
    80004022:	e0ca                	sd	s2,64(sp)
    80004024:	fc4e                	sd	s3,56(sp)
    80004026:	f852                	sd	s4,48(sp)
    80004028:	f456                	sd	s5,40(sp)
    8000402a:	f05a                	sd	s6,32(sp)
    8000402c:	ec5e                	sd	s7,24(sp)
    8000402e:	e862                	sd	s8,16(sp)
    80004030:	e466                	sd	s9,8(sp)
    80004032:	e06a                	sd	s10,0(sp)
    80004034:	1080                	addi	s0,sp,96
    80004036:	84aa                	mv	s1,a0
    80004038:	8b2e                	mv	s6,a1
    8000403a:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    8000403c:	00054703          	lbu	a4,0(a0)
    80004040:	02f00793          	li	a5,47
    80004044:	00f70f63          	beq	a4,a5,80004062 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80004048:	a0dfd0ef          	jal	80001a54 <myproc>
    8000404c:	18053503          	ld	a0,384(a0)
    80004050:	87bff0ef          	jal	800038ca <idup>
    80004054:	8a2a                	mv	s4,a0
  while (*path == '/')
    80004056:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    8000405a:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    8000405c:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    8000405e:	4b85                	li	s7,1
    80004060:	a07d                	j	8000410e <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80004062:	4585                	li	a1,1
    80004064:	852e                	mv	a0,a1
    80004066:	e16ff0ef          	jal	8000367c <iget>
    8000406a:	8a2a                	mv	s4,a0
    8000406c:	b7ed                	j	80004056 <namex+0x3c>
      iunlockput(ip);
    8000406e:	8552                	mv	a0,s4
    80004070:	b65ff0ef          	jal	80003bd4 <iunlockput>
      return 0;
    80004074:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80004076:	8552                	mv	a0,s4
    80004078:	60e6                	ld	ra,88(sp)
    8000407a:	6446                	ld	s0,80(sp)
    8000407c:	64a6                	ld	s1,72(sp)
    8000407e:	6906                	ld	s2,64(sp)
    80004080:	79e2                	ld	s3,56(sp)
    80004082:	7a42                	ld	s4,48(sp)
    80004084:	7aa2                	ld	s5,40(sp)
    80004086:	7b02                	ld	s6,32(sp)
    80004088:	6be2                	ld	s7,24(sp)
    8000408a:	6c42                	ld	s8,16(sp)
    8000408c:	6ca2                	ld	s9,8(sp)
    8000408e:	6d02                	ld	s10,0(sp)
    80004090:	6125                	addi	sp,sp,96
    80004092:	8082                	ret
      iunlockput(ip);
    80004094:	8552                	mv	a0,s4
    80004096:	b3fff0ef          	jal	80003bd4 <iunlockput>
      return 0;
    8000409a:	4a01                	li	s4,0
    8000409c:	bfe9                	j	80004076 <namex+0x5c>
      iunlock(ip);
    8000409e:	8552                	mv	a0,s4
    800040a0:	925ff0ef          	jal	800039c4 <iunlock>
      return ip;
    800040a4:	bfc9                	j	80004076 <namex+0x5c>
      iunlockput(ip);
    800040a6:	8552                	mv	a0,s4
    800040a8:	b2dff0ef          	jal	80003bd4 <iunlockput>
      return 0;
    800040ac:	8a4a                	mv	s4,s2
    800040ae:	b7e1                	j	80004076 <namex+0x5c>
  while (*path != '/' && *path != 0)
    800040b0:	8926                	mv	s2,s1
  len = path - s;
    800040b2:	4d01                	li	s10,0
    800040b4:	4601                	li	a2,0
    memmove(name, s, len);
    800040b6:	2601                	sext.w	a2,a2
    800040b8:	85a6                	mv	a1,s1
    800040ba:	8556                	mv	a0,s5
    800040bc:	d41fc0ef          	jal	80000dfc <memmove>
    name[len] = 0;
    800040c0:	9d56                	add	s10,s10,s5
    800040c2:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffc9ae8>
  while (*path == '/')
    800040c6:	00094783          	lbu	a5,0(s2)
    800040ca:	09379b63          	bne	a5,s3,80004160 <namex+0x146>
    800040ce:	84ca                	mv	s1,s2
    path++;
    800040d0:	0485                	addi	s1,s1,1
  while (*path == '/')
    800040d2:	0004c783          	lbu	a5,0(s1)
    800040d6:	ff378de3          	beq	a5,s3,800040d0 <namex+0xb6>
    ilock(ip);
    800040da:	8552                	mv	a0,s4
    800040dc:	825ff0ef          	jal	80003900 <ilock>
    if (ip->type != T_DIR) {
    800040e0:	0a4a1783          	lh	a5,164(s4)
    800040e4:	f97795e3          	bne	a5,s7,8000406e <namex+0x54>
    if (ip->nlink == 0) {
    800040e8:	0aaa1783          	lh	a5,170(s4)
    800040ec:	d7c5                	beqz	a5,80004094 <namex+0x7a>
    if (nameiparent && *path == '\0') {
    800040ee:	000b0563          	beqz	s6,800040f8 <namex+0xde>
    800040f2:	0004c783          	lbu	a5,0(s1)
    800040f6:	d7c5                	beqz	a5,8000409e <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    800040f8:	4601                	li	a2,0
    800040fa:	85d6                	mv	a1,s5
    800040fc:	8552                	mv	a0,s4
    800040fe:	e6fff0ef          	jal	80003f6c <dirlookup>
    80004102:	892a                	mv	s2,a0
    80004104:	d14d                	beqz	a0,800040a6 <namex+0x8c>
    iunlockput(ip);
    80004106:	8552                	mv	a0,s4
    80004108:	acdff0ef          	jal	80003bd4 <iunlockput>
    ip = next;
    8000410c:	8a4a                	mv	s4,s2
  while (*path == '/')
    8000410e:	0004c783          	lbu	a5,0(s1)
    80004112:	01379763          	bne	a5,s3,80004120 <namex+0x106>
    path++;
    80004116:	0485                	addi	s1,s1,1
  while (*path == '/')
    80004118:	0004c783          	lbu	a5,0(s1)
    8000411c:	ff378de3          	beq	a5,s3,80004116 <namex+0xfc>
  if (*path == 0)
    80004120:	c7a1                	beqz	a5,80004168 <namex+0x14e>
  while (*path != '/' && *path != 0)
    80004122:	0004c783          	lbu	a5,0(s1)
    80004126:	fd178713          	addi	a4,a5,-47
    8000412a:	d359                	beqz	a4,800040b0 <namex+0x96>
    8000412c:	d3d1                	beqz	a5,800040b0 <namex+0x96>
    8000412e:	8926                	mv	s2,s1
    path++;
    80004130:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80004132:	00094783          	lbu	a5,0(s2)
    80004136:	fd178713          	addi	a4,a5,-47
    8000413a:	c311                	beqz	a4,8000413e <namex+0x124>
    8000413c:	fbf5                	bnez	a5,80004130 <namex+0x116>
  len = path - s;
    8000413e:	40990633          	sub	a2,s2,s1
    80004142:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80004146:	f7ac58e3          	bge	s8,s10,800040b6 <namex+0x9c>
    memmove(name, s, DIRSIZ);
    8000414a:	8666                	mv	a2,s9
    8000414c:	85a6                	mv	a1,s1
    8000414e:	8556                	mv	a0,s5
    80004150:	cadfc0ef          	jal	80000dfc <memmove>
  while (*path == '/')
    80004154:	00094783          	lbu	a5,0(s2)
    80004158:	84ca                	mv	s1,s2
    8000415a:	f7378be3          	beq	a5,s3,800040d0 <namex+0xb6>
    8000415e:	bfb5                	j	800040da <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80004160:	00090463          	beqz	s2,80004168 <namex+0x14e>
    80004164:	84ca                	mv	s1,s2
    80004166:	bf95                	j	800040da <namex+0xc0>
  if (nameiparent) {
    80004168:	f00b07e3          	beqz	s6,80004076 <namex+0x5c>
    iput(ip);
    8000416c:	8552                	mv	a0,s4
    8000416e:	993ff0ef          	jal	80003b00 <iput>
    return 0;
    80004172:	4a01                	li	s4,0
    80004174:	b709                	j	80004076 <namex+0x5c>

0000000080004176 <dirlink>:
{
    80004176:	715d                	addi	sp,sp,-80
    80004178:	e486                	sd	ra,72(sp)
    8000417a:	e0a2                	sd	s0,64(sp)
    8000417c:	f84a                	sd	s2,48(sp)
    8000417e:	ec56                	sd	s5,24(sp)
    80004180:	e85a                	sd	s6,16(sp)
    80004182:	0880                	addi	s0,sp,80
    80004184:	892a                	mv	s2,a0
    80004186:	8aae                	mv	s5,a1
    80004188:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    8000418a:	4601                	li	a2,0
    8000418c:	de1ff0ef          	jal	80003f6c <dirlookup>
    80004190:	ed1d                	bnez	a0,800041ce <dirlink+0x58>
    80004192:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80004194:	0ac92483          	lw	s1,172(s2)
    80004198:	c4b9                	beqz	s1,800041e6 <dirlink+0x70>
    8000419a:	f44e                	sd	s3,40(sp)
    8000419c:	f052                	sd	s4,32(sp)
    8000419e:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800041a0:	fb040a13          	addi	s4,s0,-80
    800041a4:	49c1                	li	s3,16
    800041a6:	874e                	mv	a4,s3
    800041a8:	86a6                	mv	a3,s1
    800041aa:	8652                	mv	a2,s4
    800041ac:	4581                	li	a1,0
    800041ae:	854a                	mv	a0,s2
    800041b0:	babff0ef          	jal	80003d5a <readi>
    800041b4:	03351163          	bne	a0,s3,800041d6 <dirlink+0x60>
    if (de.inum == 0)
    800041b8:	fb045783          	lhu	a5,-80(s0)
    800041bc:	c39d                	beqz	a5,800041e2 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    800041be:	24c1                	addiw	s1,s1,16
    800041c0:	0ac92783          	lw	a5,172(s2)
    800041c4:	fef4e1e3          	bltu	s1,a5,800041a6 <dirlink+0x30>
    800041c8:	79a2                	ld	s3,40(sp)
    800041ca:	7a02                	ld	s4,32(sp)
    800041cc:	a829                	j	800041e6 <dirlink+0x70>
    iput(ip);
    800041ce:	933ff0ef          	jal	80003b00 <iput>
    return -1;
    800041d2:	557d                	li	a0,-1
    800041d4:	a83d                	j	80004212 <dirlink+0x9c>
      panic("dirlink read");
    800041d6:	00005517          	auipc	a0,0x5
    800041da:	31a50513          	addi	a0,a0,794 # 800094f0 <etext+0x4f0>
    800041de:	e78fc0ef          	jal	80000856 <panic>
    800041e2:	79a2                	ld	s3,40(sp)
    800041e4:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    800041e6:	4639                	li	a2,14
    800041e8:	85d6                	mv	a1,s5
    800041ea:	fb240513          	addi	a0,s0,-78
    800041ee:	cbdfc0ef          	jal	80000eaa <strncpy>
  de.inum = inum;
    800041f2:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800041f6:	4741                	li	a4,16
    800041f8:	86a6                	mv	a3,s1
    800041fa:	fb040613          	addi	a2,s0,-80
    800041fe:	4581                	li	a1,0
    80004200:	854a                	mv	a0,s2
    80004202:	c4dff0ef          	jal	80003e4e <writei>
    80004206:	1541                	addi	a0,a0,-16
    80004208:	00a03533          	snez	a0,a0
    8000420c:	40a0053b          	negw	a0,a0
    80004210:	74e2                	ld	s1,56(sp)
}
    80004212:	60a6                	ld	ra,72(sp)
    80004214:	6406                	ld	s0,64(sp)
    80004216:	7942                	ld	s2,48(sp)
    80004218:	6ae2                	ld	s5,24(sp)
    8000421a:	6b42                	ld	s6,16(sp)
    8000421c:	6161                	addi	sp,sp,80
    8000421e:	8082                	ret

0000000080004220 <namei>:

struct inode *
namei(char *path)
{
    80004220:	1101                	addi	sp,sp,-32
    80004222:	ec06                	sd	ra,24(sp)
    80004224:	e822                	sd	s0,16(sp)
    80004226:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80004228:	fe040613          	addi	a2,s0,-32
    8000422c:	4581                	li	a1,0
    8000422e:	dedff0ef          	jal	8000401a <namex>
}
    80004232:	60e2                	ld	ra,24(sp)
    80004234:	6442                	ld	s0,16(sp)
    80004236:	6105                	addi	sp,sp,32
    80004238:	8082                	ret

000000008000423a <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    8000423a:	1141                	addi	sp,sp,-16
    8000423c:	e406                	sd	ra,8(sp)
    8000423e:	e022                	sd	s0,0(sp)
    80004240:	0800                	addi	s0,sp,16
    80004242:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80004244:	4585                	li	a1,1
    80004246:	dd5ff0ef          	jal	8000401a <namex>
}
    8000424a:	60a2                	ld	ra,8(sp)
    8000424c:	6402                	ld	s0,0(sp)
    8000424e:	0141                	addi	sp,sp,16
    80004250:	8082                	ret

0000000080004252 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80004252:	1101                	addi	sp,sp,-32
    80004254:	ec06                	sd	ra,24(sp)
    80004256:	e822                	sd	s0,16(sp)
    80004258:	e426                	sd	s1,8(sp)
    8000425a:	e04a                	sd	s2,0(sp)
    8000425c:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    8000425e:	00025917          	auipc	s2,0x25
    80004262:	b7a90913          	addi	s2,s2,-1158 # 80028dd8 <log>
    80004266:	04892583          	lw	a1,72(s2)
    8000426a:	05492503          	lw	a0,84(s2)
    8000426e:	fd5fe0ef          	jal	80003242 <bread>
    80004272:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80004274:	05c92603          	lw	a2,92(s2)
    80004278:	0ac52c23          	sw	a2,184(a0)
  for (i = 0; i < log.lh.n; i++) {
    8000427c:	02c05063          	blez	a2,8000429c <write_head+0x4a>
    80004280:	00025717          	auipc	a4,0x25
    80004284:	bb870713          	addi	a4,a4,-1096 # 80028e38 <log+0x60>
    80004288:	87aa                	mv	a5,a0
    8000428a:	060a                	slli	a2,a2,0x2
    8000428c:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    8000428e:	4314                	lw	a3,0(a4)
    80004290:	0ad7ae23          	sw	a3,188(a5)
  for (i = 0; i < log.lh.n; i++) {
    80004294:	0711                	addi	a4,a4,4
    80004296:	0791                	addi	a5,a5,4
    80004298:	fec79be3          	bne	a5,a2,8000428e <write_head+0x3c>
  }
  bwrite(buf);
    8000429c:	8526                	mv	a0,s1
    8000429e:	882ff0ef          	jal	80003320 <bwrite>
  brelse(buf);
    800042a2:	8526                	mv	a0,s1
    800042a4:	8aeff0ef          	jal	80003352 <brelse>
}
    800042a8:	60e2                	ld	ra,24(sp)
    800042aa:	6442                	ld	s0,16(sp)
    800042ac:	64a2                	ld	s1,8(sp)
    800042ae:	6902                	ld	s2,0(sp)
    800042b0:	6105                	addi	sp,sp,32
    800042b2:	8082                	ret

00000000800042b4 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    800042b4:	00025797          	auipc	a5,0x25
    800042b8:	b807a783          	lw	a5,-1152(a5) # 80028e34 <log+0x5c>
    800042bc:	0cf05163          	blez	a5,8000437e <install_trans+0xca>
{
    800042c0:	715d                	addi	sp,sp,-80
    800042c2:	e486                	sd	ra,72(sp)
    800042c4:	e0a2                	sd	s0,64(sp)
    800042c6:	fc26                	sd	s1,56(sp)
    800042c8:	f84a                	sd	s2,48(sp)
    800042ca:	f44e                	sd	s3,40(sp)
    800042cc:	f052                	sd	s4,32(sp)
    800042ce:	ec56                	sd	s5,24(sp)
    800042d0:	e85a                	sd	s6,16(sp)
    800042d2:	e45e                	sd	s7,8(sp)
    800042d4:	e062                	sd	s8,0(sp)
    800042d6:	0880                	addi	s0,sp,80
    800042d8:	8b2a                	mv	s6,a0
    800042da:	00025a97          	auipc	s5,0x25
    800042de:	b5ea8a93          	addi	s5,s5,-1186 # 80028e38 <log+0x60>
  for (tail = 0; tail < log.lh.n; tail++) {
    800042e2:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800042e4:	00005c17          	auipc	s8,0x5
    800042e8:	21cc0c13          	addi	s8,s8,540 # 80009500 <etext+0x500>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    800042ec:	00025a17          	auipc	s4,0x25
    800042f0:	aeca0a13          	addi	s4,s4,-1300 # 80028dd8 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    800042f4:	40000b93          	li	s7,1024
    800042f8:	a025                	j	80004320 <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800042fa:	000aa603          	lw	a2,0(s5)
    800042fe:	85ce                	mv	a1,s3
    80004300:	8562                	mv	a0,s8
    80004302:	a2afc0ef          	jal	8000052c <printk>
    80004306:	a839                	j	80004324 <install_trans+0x70>
    brelse(lbuf);
    80004308:	854a                	mv	a0,s2
    8000430a:	848ff0ef          	jal	80003352 <brelse>
    brelse(dbuf);
    8000430e:	8526                	mv	a0,s1
    80004310:	842ff0ef          	jal	80003352 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004314:	2985                	addiw	s3,s3,1
    80004316:	0a91                	addi	s5,s5,4
    80004318:	05ca2783          	lw	a5,92(s4)
    8000431c:	04f9d563          	bge	s3,a5,80004366 <install_trans+0xb2>
    if (recovering) {
    80004320:	fc0b1de3          	bnez	s6,800042fa <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80004324:	048a2583          	lw	a1,72(s4)
    80004328:	013585bb          	addw	a1,a1,s3
    8000432c:	2585                	addiw	a1,a1,1
    8000432e:	054a2503          	lw	a0,84(s4)
    80004332:	f11fe0ef          	jal	80003242 <bread>
    80004336:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80004338:	000aa583          	lw	a1,0(s5)
    8000433c:	054a2503          	lw	a0,84(s4)
    80004340:	f03fe0ef          	jal	80003242 <bread>
    80004344:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80004346:	865e                	mv	a2,s7
    80004348:	0b890593          	addi	a1,s2,184
    8000434c:	0b850513          	addi	a0,a0,184
    80004350:	aadfc0ef          	jal	80000dfc <memmove>
    bwrite(dbuf);                           // write dst to disk
    80004354:	8526                	mv	a0,s1
    80004356:	fcbfe0ef          	jal	80003320 <bwrite>
    if (recovering == 0)
    8000435a:	fa0b17e3          	bnez	s6,80004308 <install_trans+0x54>
      bunpin(dbuf);
    8000435e:	8526                	mv	a0,s1
    80004360:	8b2ff0ef          	jal	80003412 <bunpin>
    80004364:	b755                	j	80004308 <install_trans+0x54>
}
    80004366:	60a6                	ld	ra,72(sp)
    80004368:	6406                	ld	s0,64(sp)
    8000436a:	74e2                	ld	s1,56(sp)
    8000436c:	7942                	ld	s2,48(sp)
    8000436e:	79a2                	ld	s3,40(sp)
    80004370:	7a02                	ld	s4,32(sp)
    80004372:	6ae2                	ld	s5,24(sp)
    80004374:	6b42                	ld	s6,16(sp)
    80004376:	6ba2                	ld	s7,8(sp)
    80004378:	6c02                	ld	s8,0(sp)
    8000437a:	6161                	addi	sp,sp,80
    8000437c:	8082                	ret
    8000437e:	8082                	ret

0000000080004380 <initlog>:
{
    80004380:	7179                	addi	sp,sp,-48
    80004382:	f406                	sd	ra,40(sp)
    80004384:	f022                	sd	s0,32(sp)
    80004386:	ec26                	sd	s1,24(sp)
    80004388:	e84a                	sd	s2,16(sp)
    8000438a:	e44e                	sd	s3,8(sp)
    8000438c:	1800                	addi	s0,sp,48
    8000438e:	84aa                	mv	s1,a0
    80004390:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80004392:	00025917          	auipc	s2,0x25
    80004396:	a4690913          	addi	s2,s2,-1466 # 80028dd8 <log>
    8000439a:	00005597          	auipc	a1,0x5
    8000439e:	18658593          	addi	a1,a1,390 # 80009520 <etext+0x520>
    800043a2:	854a                	mv	a0,s2
    800043a4:	827fc0ef          	jal	80000bca <initlock>
  log.start = sb->logstart;
    800043a8:	0149a583          	lw	a1,20(s3)
    800043ac:	04b92423          	sw	a1,72(s2)
  log.dev = dev;
    800043b0:	04992a23          	sw	s1,84(s2)
  struct buf *buf = bread(log.dev, log.start);
    800043b4:	8526                	mv	a0,s1
    800043b6:	e8dfe0ef          	jal	80003242 <bread>
  log.lh.n = lh->n;
    800043ba:	0b852603          	lw	a2,184(a0)
    800043be:	04c92e23          	sw	a2,92(s2)
  for (i = 0; i < log.lh.n; i++) {
    800043c2:	02c05063          	blez	a2,800043e2 <initlog+0x62>
    800043c6:	87aa                	mv	a5,a0
    800043c8:	00025717          	auipc	a4,0x25
    800043cc:	a7070713          	addi	a4,a4,-1424 # 80028e38 <log+0x60>
    800043d0:	060a                	slli	a2,a2,0x2
    800043d2:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    800043d4:	0bc7a683          	lw	a3,188(a5)
    800043d8:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    800043da:	0791                	addi	a5,a5,4
    800043dc:	0711                	addi	a4,a4,4
    800043de:	fec79be3          	bne	a5,a2,800043d4 <initlog+0x54>
  brelse(buf);
    800043e2:	f71fe0ef          	jal	80003352 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    800043e6:	4505                	li	a0,1
    800043e8:	ecdff0ef          	jal	800042b4 <install_trans>
  log.lh.n = 0;
    800043ec:	00025797          	auipc	a5,0x25
    800043f0:	a407a423          	sw	zero,-1464(a5) # 80028e34 <log+0x5c>
  write_head(); // clear the log
    800043f4:	e5fff0ef          	jal	80004252 <write_head>
}
    800043f8:	70a2                	ld	ra,40(sp)
    800043fa:	7402                	ld	s0,32(sp)
    800043fc:	64e2                	ld	s1,24(sp)
    800043fe:	6942                	ld	s2,16(sp)
    80004400:	69a2                	ld	s3,8(sp)
    80004402:	6145                	addi	sp,sp,48
    80004404:	8082                	ret

0000000080004406 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80004406:	1101                	addi	sp,sp,-32
    80004408:	ec06                	sd	ra,24(sp)
    8000440a:	e822                	sd	s0,16(sp)
    8000440c:	e426                	sd	s1,8(sp)
    8000440e:	e04a                	sd	s2,0(sp)
    80004410:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004412:	00025517          	auipc	a0,0x25
    80004416:	9c650513          	addi	a0,a0,-1594 # 80028dd8 <log>
    8000441a:	86ffc0ef          	jal	80000c88 <acquire>
  while (1) {
    if (log.committing) {
    8000441e:	00025497          	auipc	s1,0x25
    80004422:	9ba48493          	addi	s1,s1,-1606 # 80028dd8 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80004426:	4979                	li	s2,30
    80004428:	a821                	j	80004440 <begin_op+0x3a>
      sleep_prepare(&log);
    8000442a:	8526                	mv	a0,s1
    8000442c:	c9ffd0ef          	jal	800020ca <sleep_prepare>
      release(&log.lock);
    80004430:	8526                	mv	a0,s1
    80004432:	923fc0ef          	jal	80000d54 <release>
      sleep();
    80004436:	cd1fd0ef          	jal	80002106 <sleep>
      acquire(&log.lock);
    8000443a:	8526                	mv	a0,s1
    8000443c:	84dfc0ef          	jal	80000c88 <acquire>
    if (log.committing) {
    80004440:	48bc                	lw	a5,80(s1)
    80004442:	f7e5                	bnez	a5,8000442a <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80004444:	44f8                	lw	a4,76(s1)
    80004446:	2705                	addiw	a4,a4,1
    80004448:	0027179b          	slliw	a5,a4,0x2
    8000444c:	9fb9                	addw	a5,a5,a4
    8000444e:	0017979b          	slliw	a5,a5,0x1
    80004452:	4cf4                	lw	a3,92(s1)
    80004454:	9fb5                	addw	a5,a5,a3
    80004456:	00f95e63          	bge	s2,a5,80004472 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    8000445a:	8526                	mv	a0,s1
    8000445c:	c6ffd0ef          	jal	800020ca <sleep_prepare>
      release(&log.lock);
    80004460:	8526                	mv	a0,s1
    80004462:	8f3fc0ef          	jal	80000d54 <release>
      sleep();
    80004466:	ca1fd0ef          	jal	80002106 <sleep>
      acquire(&log.lock);
    8000446a:	8526                	mv	a0,s1
    8000446c:	81dfc0ef          	jal	80000c88 <acquire>
    80004470:	bfc1                	j	80004440 <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80004472:	00025797          	auipc	a5,0x25
    80004476:	9ae7a923          	sw	a4,-1614(a5) # 80028e24 <log+0x4c>
      release(&log.lock);
    8000447a:	00025517          	auipc	a0,0x25
    8000447e:	95e50513          	addi	a0,a0,-1698 # 80028dd8 <log>
    80004482:	8d3fc0ef          	jal	80000d54 <release>
      break;
    }
  }
}
    80004486:	60e2                	ld	ra,24(sp)
    80004488:	6442                	ld	s0,16(sp)
    8000448a:	64a2                	ld	s1,8(sp)
    8000448c:	6902                	ld	s2,0(sp)
    8000448e:	6105                	addi	sp,sp,32
    80004490:	8082                	ret

0000000080004492 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80004492:	7139                	addi	sp,sp,-64
    80004494:	fc06                	sd	ra,56(sp)
    80004496:	f822                	sd	s0,48(sp)
    80004498:	f426                	sd	s1,40(sp)
    8000449a:	f04a                	sd	s2,32(sp)
    8000449c:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    8000449e:	00025497          	auipc	s1,0x25
    800044a2:	93a48493          	addi	s1,s1,-1734 # 80028dd8 <log>
    800044a6:	8526                	mv	a0,s1
    800044a8:	fe0fc0ef          	jal	80000c88 <acquire>
  log.outstanding -= 1;
    800044ac:	44fc                	lw	a5,76(s1)
    800044ae:	37fd                	addiw	a5,a5,-1
    800044b0:	893e                	mv	s2,a5
    800044b2:	c4fc                	sw	a5,76(s1)
  if (log.committing)
    800044b4:	48bc                	lw	a5,80(s1)
    800044b6:	e3b1                	bnez	a5,800044fa <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    800044b8:	04091a63          	bnez	s2,8000450c <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    800044bc:	00025497          	auipc	s1,0x25
    800044c0:	91c48493          	addi	s1,s1,-1764 # 80028dd8 <log>
    800044c4:	4785                	li	a5,1
    800044c6:	c8bc                	sw	a5,80(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    800044c8:	8526                	mv	a0,s1
    800044ca:	88bfc0ef          	jal	80000d54 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    800044ce:	4cfc                	lw	a5,92(s1)
    800044d0:	06f04063          	bgtz	a5,80004530 <end_op+0x9e>
    acquire(&log.lock);
    800044d4:	00025497          	auipc	s1,0x25
    800044d8:	90448493          	addi	s1,s1,-1788 # 80028dd8 <log>
    800044dc:	8526                	mv	a0,s1
    800044de:	faafc0ef          	jal	80000c88 <acquire>
    log.committing = 0;
    800044e2:	0404a823          	sw	zero,80(s1)
    log.ncommit += 1;
    800044e6:	4cbc                	lw	a5,88(s1)
    800044e8:	2785                	addiw	a5,a5,1
    800044ea:	ccbc                	sw	a5,88(s1)
    wakeup(&log);
    800044ec:	8526                	mv	a0,s1
    800044ee:	c49fd0ef          	jal	80002136 <wakeup>
    release(&log.lock);
    800044f2:	8526                	mv	a0,s1
    800044f4:	861fc0ef          	jal	80000d54 <release>
}
    800044f8:	a035                	j	80004524 <end_op+0x92>
    800044fa:	ec4e                	sd	s3,24(sp)
    800044fc:	e852                	sd	s4,16(sp)
    800044fe:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80004500:	00005517          	auipc	a0,0x5
    80004504:	02850513          	addi	a0,a0,40 # 80009528 <etext+0x528>
    80004508:	b4efc0ef          	jal	80000856 <panic>
    wakeup(&log);
    8000450c:	00025517          	auipc	a0,0x25
    80004510:	8cc50513          	addi	a0,a0,-1844 # 80028dd8 <log>
    80004514:	c23fd0ef          	jal	80002136 <wakeup>
  release(&log.lock);
    80004518:	00025517          	auipc	a0,0x25
    8000451c:	8c050513          	addi	a0,a0,-1856 # 80028dd8 <log>
    80004520:	835fc0ef          	jal	80000d54 <release>
}
    80004524:	70e2                	ld	ra,56(sp)
    80004526:	7442                	ld	s0,48(sp)
    80004528:	74a2                	ld	s1,40(sp)
    8000452a:	7902                	ld	s2,32(sp)
    8000452c:	6121                	addi	sp,sp,64
    8000452e:	8082                	ret
    80004530:	ec4e                	sd	s3,24(sp)
    80004532:	e852                	sd	s4,16(sp)
    80004534:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80004536:	00025a97          	auipc	s5,0x25
    8000453a:	902a8a93          	addi	s5,s5,-1790 # 80028e38 <log+0x60>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    8000453e:	00025a17          	auipc	s4,0x25
    80004542:	89aa0a13          	addi	s4,s4,-1894 # 80028dd8 <log>
    80004546:	048a2583          	lw	a1,72(s4)
    8000454a:	012585bb          	addw	a1,a1,s2
    8000454e:	2585                	addiw	a1,a1,1
    80004550:	054a2503          	lw	a0,84(s4)
    80004554:	ceffe0ef          	jal	80003242 <bread>
    80004558:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    8000455a:	000aa583          	lw	a1,0(s5)
    8000455e:	054a2503          	lw	a0,84(s4)
    80004562:	ce1fe0ef          	jal	80003242 <bread>
    80004566:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004568:	40000613          	li	a2,1024
    8000456c:	0b850593          	addi	a1,a0,184
    80004570:	0b848513          	addi	a0,s1,184
    80004574:	889fc0ef          	jal	80000dfc <memmove>
    bwrite(to); // write the log
    80004578:	8526                	mv	a0,s1
    8000457a:	da7fe0ef          	jal	80003320 <bwrite>
    brelse(from);
    8000457e:	854e                	mv	a0,s3
    80004580:	dd3fe0ef          	jal	80003352 <brelse>
    brelse(to);
    80004584:	8526                	mv	a0,s1
    80004586:	dcdfe0ef          	jal	80003352 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000458a:	2905                	addiw	s2,s2,1
    8000458c:	0a91                	addi	s5,s5,4
    8000458e:	05ca2783          	lw	a5,92(s4)
    80004592:	faf94ae3          	blt	s2,a5,80004546 <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    80004596:	cbdff0ef          	jal	80004252 <write_head>
    install_trans(0); // Now install writes to home locations
    8000459a:	4501                	li	a0,0
    8000459c:	d19ff0ef          	jal	800042b4 <install_trans>
    log.lh.n = 0;
    800045a0:	00025797          	auipc	a5,0x25
    800045a4:	8807aa23          	sw	zero,-1900(a5) # 80028e34 <log+0x5c>
    write_head(); // Erase the transaction from the log
    800045a8:	cabff0ef          	jal	80004252 <write_head>
    800045ac:	69e2                	ld	s3,24(sp)
    800045ae:	6a42                	ld	s4,16(sp)
    800045b0:	6aa2                	ld	s5,8(sp)
    800045b2:	b70d                	j	800044d4 <end_op+0x42>

00000000800045b4 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    800045b4:	1101                	addi	sp,sp,-32
    800045b6:	ec06                	sd	ra,24(sp)
    800045b8:	e822                	sd	s0,16(sp)
    800045ba:	e426                	sd	s1,8(sp)
    800045bc:	1000                	addi	s0,sp,32
    800045be:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    800045c0:	00025517          	auipc	a0,0x25
    800045c4:	81850513          	addi	a0,a0,-2024 # 80028dd8 <log>
    800045c8:	ec0fc0ef          	jal	80000c88 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    800045cc:	00025617          	auipc	a2,0x25
    800045d0:	86862603          	lw	a2,-1944(a2) # 80028e34 <log+0x5c>
    800045d4:	47f5                	li	a5,29
    800045d6:	04c7cd63          	blt	a5,a2,80004630 <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    800045da:	00025797          	auipc	a5,0x25
    800045de:	84a7a783          	lw	a5,-1974(a5) # 80028e24 <log+0x4c>
    800045e2:	04f05d63          	blez	a5,8000463c <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800045e6:	4781                	li	a5,0
    800045e8:	06c05063          	blez	a2,80004648 <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    800045ec:	44cc                	lw	a1,12(s1)
    800045ee:	00025717          	auipc	a4,0x25
    800045f2:	84a70713          	addi	a4,a4,-1974 # 80028e38 <log+0x60>
  for (i = 0; i < log.lh.n; i++) {
    800045f6:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    800045f8:	4314                	lw	a3,0(a4)
    800045fa:	04b68763          	beq	a3,a1,80004648 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    800045fe:	2785                	addiw	a5,a5,1
    80004600:	0711                	addi	a4,a4,4
    80004602:	fef61be3          	bne	a2,a5,800045f8 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004606:	060a                	slli	a2,a2,0x2
    80004608:	05060613          	addi	a2,a2,80
    8000460c:	00024797          	auipc	a5,0x24
    80004610:	7cc78793          	addi	a5,a5,1996 # 80028dd8 <log>
    80004614:	97b2                	add	a5,a5,a2
    80004616:	44d8                	lw	a4,12(s1)
    80004618:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    8000461a:	8526                	mv	a0,s1
    8000461c:	dbffe0ef          	jal	800033da <bpin>
    log.lh.n++;
    80004620:	00024717          	auipc	a4,0x24
    80004624:	7b870713          	addi	a4,a4,1976 # 80028dd8 <log>
    80004628:	4f7c                	lw	a5,92(a4)
    8000462a:	2785                	addiw	a5,a5,1
    8000462c:	cf7c                	sw	a5,92(a4)
    8000462e:	a815                	j	80004662 <log_write+0xae>
    panic("too big a transaction");
    80004630:	00005517          	auipc	a0,0x5
    80004634:	f0850513          	addi	a0,a0,-248 # 80009538 <etext+0x538>
    80004638:	a1efc0ef          	jal	80000856 <panic>
    panic("log_write outside of trans");
    8000463c:	00005517          	auipc	a0,0x5
    80004640:	f1450513          	addi	a0,a0,-236 # 80009550 <etext+0x550>
    80004644:	a12fc0ef          	jal	80000856 <panic>
  log.lh.block[i] = b->blockno;
    80004648:	00279693          	slli	a3,a5,0x2
    8000464c:	05068693          	addi	a3,a3,80
    80004650:	00024717          	auipc	a4,0x24
    80004654:	78870713          	addi	a4,a4,1928 # 80028dd8 <log>
    80004658:	9736                	add	a4,a4,a3
    8000465a:	44d4                	lw	a3,12(s1)
    8000465c:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    8000465e:	faf60ee3          	beq	a2,a5,8000461a <log_write+0x66>
  }
  release(&log.lock);
    80004662:	00024517          	auipc	a0,0x24
    80004666:	77650513          	addi	a0,a0,1910 # 80028dd8 <log>
    8000466a:	eeafc0ef          	jal	80000d54 <release>
}
    8000466e:	60e2                	ld	ra,24(sp)
    80004670:	6442                	ld	s0,16(sp)
    80004672:	64a2                	ld	s1,8(sp)
    80004674:	6105                	addi	sp,sp,32
    80004676:	8082                	ret

0000000080004678 <sys_sync>:

uint64
sys_sync(void)
{
    80004678:	1101                	addi	sp,sp,-32
    8000467a:	ec06                	sd	ra,24(sp)
    8000467c:	e822                	sd	s0,16(sp)
    8000467e:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004680:	00024517          	auipc	a0,0x24
    80004684:	75850513          	addi	a0,a0,1880 # 80028dd8 <log>
    80004688:	e00fc0ef          	jal	80000c88 <acquire>
  if (log.committing || log.outstanding > 0) {
    8000468c:	00024797          	auipc	a5,0x24
    80004690:	79c7a783          	lw	a5,1948(a5) # 80028e28 <log+0x50>
    80004694:	e799                	bnez	a5,800046a2 <sys_sync+0x2a>
    80004696:	00024797          	auipc	a5,0x24
    8000469a:	78e7a783          	lw	a5,1934(a5) # 80028e24 <log+0x4c>
    8000469e:	02f05c63          	blez	a5,800046d6 <sys_sync+0x5e>
    800046a2:	e426                	sd	s1,8(sp)
    800046a4:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    800046a6:	00024917          	auipc	s2,0x24
    800046aa:	78a92903          	lw	s2,1930(s2) # 80028e30 <log+0x58>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    800046ae:	00024497          	auipc	s1,0x24
    800046b2:	72a48493          	addi	s1,s1,1834 # 80028dd8 <log>
    800046b6:	8526                	mv	a0,s1
    800046b8:	a13fd0ef          	jal	800020ca <sleep_prepare>
      release(&log.lock);
    800046bc:	8526                	mv	a0,s1
    800046be:	e96fc0ef          	jal	80000d54 <release>
      sleep();
    800046c2:	a45fd0ef          	jal	80002106 <sleep>
      acquire(&log.lock);
    800046c6:	8526                	mv	a0,s1
    800046c8:	dc0fc0ef          	jal	80000c88 <acquire>
    while (log.ncommit < n) {
    800046cc:	4cbc                	lw	a5,88(s1)
    800046ce:	fef954e3          	bge	s2,a5,800046b6 <sys_sync+0x3e>
    800046d2:	64a2                	ld	s1,8(sp)
    800046d4:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    800046d6:	00024517          	auipc	a0,0x24
    800046da:	70250513          	addi	a0,a0,1794 # 80028dd8 <log>
    800046de:	e76fc0ef          	jal	80000d54 <release>
  return 0;
}
    800046e2:	4501                	li	a0,0
    800046e4:	60e2                	ld	ra,24(sp)
    800046e6:	6442                	ld	s0,16(sp)
    800046e8:	6105                	addi	sp,sp,32
    800046ea:	8082                	ret

00000000800046ec <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800046ec:	1101                	addi	sp,sp,-32
    800046ee:	ec06                	sd	ra,24(sp)
    800046f0:	e822                	sd	s0,16(sp)
    800046f2:	e426                	sd	s1,8(sp)
    800046f4:	e04a                	sd	s2,0(sp)
    800046f6:	1000                	addi	s0,sp,32
    800046f8:	84aa                	mv	s1,a0
    800046fa:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800046fc:	00005597          	auipc	a1,0x5
    80004700:	e7458593          	addi	a1,a1,-396 # 80009570 <etext+0x570>
    80004704:	0521                	addi	a0,a0,8
    80004706:	cc4fc0ef          	jal	80000bca <initlock>
  lk->name = name;
    8000470a:	0524b823          	sd	s2,80(s1)
  lk->locked = 0;
    8000470e:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004712:	0404ac23          	sw	zero,88(s1)
  /* MODULE 8: Lock Statistics */
  lk->acq_count = 0;
    80004716:	0604b023          	sd	zero,96(s1)
  lk->contention_count = 0;
    8000471a:	0604b423          	sd	zero,104(s1)
  lk->wait_cycles = 0;
    8000471e:	0604b823          	sd	zero,112(s1)
  lk->hold_cycles = 0;
    80004722:	0604bc23          	sd	zero,120(s1)
  lk->acq_time = 0;
    80004726:	0804b023          	sd	zero,128(s1)
  lk->reg_id = -1;
    8000472a:	57fd                	li	a5,-1
    8000472c:	08f4a423          	sw	a5,136(s1)
  lockstat_register_sleep(lk);
    80004730:	8526                	mv	a0,s1
    80004732:	285020ef          	jal	800071b6 <lockstat_register_sleep>
}
    80004736:	60e2                	ld	ra,24(sp)
    80004738:	6442                	ld	s0,16(sp)
    8000473a:	64a2                	ld	s1,8(sp)
    8000473c:	6902                	ld	s2,0(sp)
    8000473e:	6105                	addi	sp,sp,32
    80004740:	8082                	ret

0000000080004742 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004742:	7139                	addi	sp,sp,-64
    80004744:	fc06                	sd	ra,56(sp)
    80004746:	f822                	sd	s0,48(sp)
    80004748:	f426                	sd	s1,40(sp)
    8000474a:	f04a                	sd	s2,32(sp)
    8000474c:	ec4e                	sd	s3,24(sp)
    8000474e:	e852                	sd	s4,16(sp)
    80004750:	e456                	sd	s5,8(sp)
    80004752:	e05a                	sd	s6,0(sp)
    80004754:	0080                	addi	s0,sp,64
    80004756:	84aa                	mv	s1,a0
  asm volatile("csrr %0, time" : "=r"(x));
    80004758:	c01027f3          	rdtime	a5
    8000475c:	8b3e                	mv	s6,a5
  uint64 t_start = r_time();
  uint64 sleep_waits = 0;

  acquire(&lk->lk);
    8000475e:	00850913          	addi	s2,a0,8
    80004762:	854a                	mv	a0,s2
    80004764:	d24fc0ef          	jal	80000c88 <acquire>
  while (lk->locked) {
    80004768:	409c                	lw	a5,0(s1)
    8000476a:	cfb1                	beqz	a5,800047c6 <acquiresleep+0x84>
  uint64 sleep_waits = 0;
    8000476c:	4981                	li	s3,0
    sleep_waits++;
    8000476e:	0985                	addi	s3,s3,1
    sleep_prepare(lk);
    80004770:	8526                	mv	a0,s1
    80004772:	959fd0ef          	jal	800020ca <sleep_prepare>
    release(&lk->lk);
    80004776:	854a                	mv	a0,s2
    80004778:	ddcfc0ef          	jal	80000d54 <release>
    sleep();
    8000477c:	98bfd0ef          	jal	80002106 <sleep>
    acquire(&lk->lk);
    80004780:	854a                	mv	a0,s2
    80004782:	d06fc0ef          	jal	80000c88 <acquire>
  while (lk->locked) {
    80004786:	409c                	lw	a5,0(s1)
    80004788:	f3fd                	bnez	a5,8000476e <acquiresleep+0x2c>
    8000478a:	c0102af3          	rdtime	s5
  }
  uint64 t_acq = r_time();
  lk->locked = 1;
    8000478e:	4a05                	li	s4,1
    80004790:	0144a023          	sw	s4,0(s1)
  lk->pid = myproc()->pid;
    80004794:	ac0fd0ef          	jal	80001a54 <myproc>
    80004798:	517c                	lw	a5,100(a0)
    8000479a:	ccbc                	sw	a5,88(s1)
  /* MODULE 8: Lock Statistics */
  lk->acq_time = t_acq;
    8000479c:	0954b023          	sd	s5,128(s1)
  __atomic_fetch_add(&lk->acq_count, 1, __ATOMIC_RELAXED);
    800047a0:	06048793          	addi	a5,s1,96
    800047a4:	0147b02f          	amoadd.d	zero,s4,(a5)
  if (sleep_waits > 0) {
    800047a8:	02099163          	bnez	s3,800047ca <acquiresleep+0x88>
    __atomic_fetch_add(&lk->contention_count, sleep_waits, __ATOMIC_RELAXED);
    __atomic_fetch_add(&lk->wait_cycles, t_acq - t_start, __ATOMIC_RELAXED);
  }
  release(&lk->lk);
    800047ac:	854a                	mv	a0,s2
    800047ae:	da6fc0ef          	jal	80000d54 <release>
}
    800047b2:	70e2                	ld	ra,56(sp)
    800047b4:	7442                	ld	s0,48(sp)
    800047b6:	74a2                	ld	s1,40(sp)
    800047b8:	7902                	ld	s2,32(sp)
    800047ba:	69e2                	ld	s3,24(sp)
    800047bc:	6a42                	ld	s4,16(sp)
    800047be:	6aa2                	ld	s5,8(sp)
    800047c0:	6b02                	ld	s6,0(sp)
    800047c2:	6121                	addi	sp,sp,64
    800047c4:	8082                	ret
  uint64 sleep_waits = 0;
    800047c6:	4981                	li	s3,0
    800047c8:	b7c9                	j	8000478a <acquiresleep+0x48>
    __atomic_fetch_add(&lk->contention_count, sleep_waits, __ATOMIC_RELAXED);
    800047ca:	06848793          	addi	a5,s1,104
    800047ce:	0137b02f          	amoadd.d	zero,s3,(a5)
    __atomic_fetch_add(&lk->wait_cycles, t_acq - t_start, __ATOMIC_RELAXED);
    800047d2:	416a8ab3          	sub	s5,s5,s6
    800047d6:	07048793          	addi	a5,s1,112
    800047da:	0157b02f          	amoadd.d	zero,s5,(a5)
    800047de:	b7f9                	j	800047ac <acquiresleep+0x6a>

00000000800047e0 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800047e0:	1101                	addi	sp,sp,-32
    800047e2:	ec06                	sd	ra,24(sp)
    800047e4:	e822                	sd	s0,16(sp)
    800047e6:	e426                	sd	s1,8(sp)
    800047e8:	e04a                	sd	s2,0(sp)
    800047ea:	1000                	addi	s0,sp,32
    800047ec:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800047ee:	00850913          	addi	s2,a0,8
    800047f2:	854a                	mv	a0,s2
    800047f4:	c94fc0ef          	jal	80000c88 <acquire>
    800047f8:	c01027f3          	rdtime	a5
  /* MODULE 8: Lock Statistics */
  uint64 held = r_time() - lk->acq_time;
    800047fc:	60d8                	ld	a4,128(s1)
    800047fe:	8f99                	sub	a5,a5,a4
  __atomic_fetch_add(&lk->hold_cycles, held, __ATOMIC_RELAXED);
    80004800:	07848713          	addi	a4,s1,120
    80004804:	00f7302f          	amoadd.d	zero,a5,(a4)
  lk->locked = 0;
    80004808:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000480c:	0404ac23          	sw	zero,88(s1)
  wakeup(lk);
    80004810:	8526                	mv	a0,s1
    80004812:	925fd0ef          	jal	80002136 <wakeup>
  release(&lk->lk);
    80004816:	854a                	mv	a0,s2
    80004818:	d3cfc0ef          	jal	80000d54 <release>
}
    8000481c:	60e2                	ld	ra,24(sp)
    8000481e:	6442                	ld	s0,16(sp)
    80004820:	64a2                	ld	s1,8(sp)
    80004822:	6902                	ld	s2,0(sp)
    80004824:	6105                	addi	sp,sp,32
    80004826:	8082                	ret

0000000080004828 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80004828:	7179                	addi	sp,sp,-48
    8000482a:	f406                	sd	ra,40(sp)
    8000482c:	f022                	sd	s0,32(sp)
    8000482e:	ec26                	sd	s1,24(sp)
    80004830:	e84a                	sd	s2,16(sp)
    80004832:	1800                	addi	s0,sp,48
    80004834:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    80004836:	00850913          	addi	s2,a0,8
    8000483a:	854a                	mv	a0,s2
    8000483c:	c4cfc0ef          	jal	80000c88 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004840:	409c                	lw	a5,0(s1)
    80004842:	ef81                	bnez	a5,8000485a <holdingsleep+0x32>
    80004844:	4481                	li	s1,0
  release(&lk->lk);
    80004846:	854a                	mv	a0,s2
    80004848:	d0cfc0ef          	jal	80000d54 <release>
  return r;
}
    8000484c:	8526                	mv	a0,s1
    8000484e:	70a2                	ld	ra,40(sp)
    80004850:	7402                	ld	s0,32(sp)
    80004852:	64e2                	ld	s1,24(sp)
    80004854:	6942                	ld	s2,16(sp)
    80004856:	6145                	addi	sp,sp,48
    80004858:	8082                	ret
    8000485a:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    8000485c:	0584a983          	lw	s3,88(s1)
    80004860:	9f4fd0ef          	jal	80001a54 <myproc>
    80004864:	5164                	lw	s1,100(a0)
    80004866:	413484b3          	sub	s1,s1,s3
    8000486a:	0014b493          	seqz	s1,s1
    8000486e:	69a2                	ld	s3,8(sp)
    80004870:	bfd9                	j	80004846 <holdingsleep+0x1e>

0000000080004872 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004872:	1141                	addi	sp,sp,-16
    80004874:	e406                	sd	ra,8(sp)
    80004876:	e022                	sd	s0,0(sp)
    80004878:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000487a:	00005597          	auipc	a1,0x5
    8000487e:	d0658593          	addi	a1,a1,-762 # 80009580 <etext+0x580>
    80004882:	00024517          	auipc	a0,0x24
    80004886:	6ce50513          	addi	a0,a0,1742 # 80028f50 <ftable>
    8000488a:	b40fc0ef          	jal	80000bca <initlock>
}
    8000488e:	60a2                	ld	ra,8(sp)
    80004890:	6402                	ld	s0,0(sp)
    80004892:	0141                	addi	sp,sp,16
    80004894:	8082                	ret

0000000080004896 <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    80004896:	1101                	addi	sp,sp,-32
    80004898:	ec06                	sd	ra,24(sp)
    8000489a:	e822                	sd	s0,16(sp)
    8000489c:	e426                	sd	s1,8(sp)
    8000489e:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800048a0:	00024517          	auipc	a0,0x24
    800048a4:	6b050513          	addi	a0,a0,1712 # 80028f50 <ftable>
    800048a8:	be0fc0ef          	jal	80000c88 <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800048ac:	00024497          	auipc	s1,0x24
    800048b0:	6ec48493          	addi	s1,s1,1772 # 80028f98 <ftable+0x48>
    800048b4:	00025717          	auipc	a4,0x25
    800048b8:	68470713          	addi	a4,a4,1668 # 80029f38 <disk>
    if (f->ref == 0) {
    800048bc:	40dc                	lw	a5,4(s1)
    800048be:	cf89                	beqz	a5,800048d8 <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800048c0:	02848493          	addi	s1,s1,40
    800048c4:	fee49ce3          	bne	s1,a4,800048bc <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800048c8:	00024517          	auipc	a0,0x24
    800048cc:	68850513          	addi	a0,a0,1672 # 80028f50 <ftable>
    800048d0:	c84fc0ef          	jal	80000d54 <release>
  return 0;
    800048d4:	4481                	li	s1,0
    800048d6:	a809                	j	800048e8 <filealloc+0x52>
      f->ref = 1;
    800048d8:	4785                	li	a5,1
    800048da:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800048dc:	00024517          	auipc	a0,0x24
    800048e0:	67450513          	addi	a0,a0,1652 # 80028f50 <ftable>
    800048e4:	c70fc0ef          	jal	80000d54 <release>
}
    800048e8:	8526                	mv	a0,s1
    800048ea:	60e2                	ld	ra,24(sp)
    800048ec:	6442                	ld	s0,16(sp)
    800048ee:	64a2                	ld	s1,8(sp)
    800048f0:	6105                	addi	sp,sp,32
    800048f2:	8082                	ret

00000000800048f4 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    800048f4:	1101                	addi	sp,sp,-32
    800048f6:	ec06                	sd	ra,24(sp)
    800048f8:	e822                	sd	s0,16(sp)
    800048fa:	e426                	sd	s1,8(sp)
    800048fc:	1000                	addi	s0,sp,32
    800048fe:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004900:	00024517          	auipc	a0,0x24
    80004904:	65050513          	addi	a0,a0,1616 # 80028f50 <ftable>
    80004908:	b80fc0ef          	jal	80000c88 <acquire>
  if (f->ref < 1)
    8000490c:	40dc                	lw	a5,4(s1)
    8000490e:	02f05063          	blez	a5,8000492e <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80004912:	2785                	addiw	a5,a5,1
    80004914:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004916:	00024517          	auipc	a0,0x24
    8000491a:	63a50513          	addi	a0,a0,1594 # 80028f50 <ftable>
    8000491e:	c36fc0ef          	jal	80000d54 <release>
  return f;
}
    80004922:	8526                	mv	a0,s1
    80004924:	60e2                	ld	ra,24(sp)
    80004926:	6442                	ld	s0,16(sp)
    80004928:	64a2                	ld	s1,8(sp)
    8000492a:	6105                	addi	sp,sp,32
    8000492c:	8082                	ret
    panic("filedup");
    8000492e:	00005517          	auipc	a0,0x5
    80004932:	c5a50513          	addi	a0,a0,-934 # 80009588 <etext+0x588>
    80004936:	f21fb0ef          	jal	80000856 <panic>

000000008000493a <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    8000493a:	7139                	addi	sp,sp,-64
    8000493c:	fc06                	sd	ra,56(sp)
    8000493e:	f822                	sd	s0,48(sp)
    80004940:	f426                	sd	s1,40(sp)
    80004942:	0080                	addi	s0,sp,64
    80004944:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004946:	00024517          	auipc	a0,0x24
    8000494a:	60a50513          	addi	a0,a0,1546 # 80028f50 <ftable>
    8000494e:	b3afc0ef          	jal	80000c88 <acquire>
  if (f->ref < 1)
    80004952:	40dc                	lw	a5,4(s1)
    80004954:	04f05a63          	blez	a5,800049a8 <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    80004958:	37fd                	addiw	a5,a5,-1
    8000495a:	c0dc                	sw	a5,4(s1)
    8000495c:	06f04063          	bgtz	a5,800049bc <fileclose+0x82>
    80004960:	f04a                	sd	s2,32(sp)
    80004962:	ec4e                	sd	s3,24(sp)
    80004964:	e852                	sd	s4,16(sp)
    80004966:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004968:	0004a903          	lw	s2,0(s1)
    8000496c:	0094c783          	lbu	a5,9(s1)
    80004970:	89be                	mv	s3,a5
    80004972:	689c                	ld	a5,16(s1)
    80004974:	8a3e                	mv	s4,a5
    80004976:	6c9c                	ld	a5,24(s1)
    80004978:	8abe                	mv	s5,a5
  f->ref = 0;
    8000497a:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000497e:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004982:	00024517          	auipc	a0,0x24
    80004986:	5ce50513          	addi	a0,a0,1486 # 80028f50 <ftable>
    8000498a:	bcafc0ef          	jal	80000d54 <release>

  if (ff.type == FD_PIPE) {
    8000498e:	4785                	li	a5,1
    80004990:	04f90163          	beq	s2,a5,800049d2 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    80004994:	ffe9079b          	addiw	a5,s2,-2
    80004998:	4705                	li	a4,1
    8000499a:	04f77563          	bgeu	a4,a5,800049e4 <fileclose+0xaa>
    8000499e:	7902                	ld	s2,32(sp)
    800049a0:	69e2                	ld	s3,24(sp)
    800049a2:	6a42                	ld	s4,16(sp)
    800049a4:	6aa2                	ld	s5,8(sp)
    800049a6:	a00d                	j	800049c8 <fileclose+0x8e>
    800049a8:	f04a                	sd	s2,32(sp)
    800049aa:	ec4e                	sd	s3,24(sp)
    800049ac:	e852                	sd	s4,16(sp)
    800049ae:	e456                	sd	s5,8(sp)
    panic("fileclose");
    800049b0:	00005517          	auipc	a0,0x5
    800049b4:	be050513          	addi	a0,a0,-1056 # 80009590 <etext+0x590>
    800049b8:	e9ffb0ef          	jal	80000856 <panic>
    release(&ftable.lock);
    800049bc:	00024517          	auipc	a0,0x24
    800049c0:	59450513          	addi	a0,a0,1428 # 80028f50 <ftable>
    800049c4:	b90fc0ef          	jal	80000d54 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800049c8:	70e2                	ld	ra,56(sp)
    800049ca:	7442                	ld	s0,48(sp)
    800049cc:	74a2                	ld	s1,40(sp)
    800049ce:	6121                	addi	sp,sp,64
    800049d0:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800049d2:	85ce                	mv	a1,s3
    800049d4:	8552                	mv	a0,s4
    800049d6:	45e000ef          	jal	80004e34 <pipeclose>
    800049da:	7902                	ld	s2,32(sp)
    800049dc:	69e2                	ld	s3,24(sp)
    800049de:	6a42                	ld	s4,16(sp)
    800049e0:	6aa2                	ld	s5,8(sp)
    800049e2:	b7dd                	j	800049c8 <fileclose+0x8e>
    begin_op();
    800049e4:	a23ff0ef          	jal	80004406 <begin_op>
    iput(ff.ip);
    800049e8:	8556                	mv	a0,s5
    800049ea:	916ff0ef          	jal	80003b00 <iput>
    end_op();
    800049ee:	aa5ff0ef          	jal	80004492 <end_op>
    800049f2:	7902                	ld	s2,32(sp)
    800049f4:	69e2                	ld	s3,24(sp)
    800049f6:	6a42                	ld	s4,16(sp)
    800049f8:	6aa2                	ld	s5,8(sp)
    800049fa:	b7f9                	j	800049c8 <fileclose+0x8e>

00000000800049fc <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800049fc:	715d                	addi	sp,sp,-80
    800049fe:	e486                	sd	ra,72(sp)
    80004a00:	e0a2                	sd	s0,64(sp)
    80004a02:	fc26                	sd	s1,56(sp)
    80004a04:	f052                	sd	s4,32(sp)
    80004a06:	0880                	addi	s0,sp,80
    80004a08:	84aa                	mv	s1,a0
    80004a0a:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    80004a0c:	848fd0ef          	jal	80001a54 <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    80004a10:	409c                	lw	a5,0(s1)
    80004a12:	37f9                	addiw	a5,a5,-2
    80004a14:	4705                	li	a4,1
    80004a16:	04f76963          	bltu	a4,a5,80004a68 <filestat+0x6c>
    80004a1a:	f84a                	sd	s2,48(sp)
    80004a1c:	f44e                	sd	s3,40(sp)
    80004a1e:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    80004a20:	fb840993          	addi	s3,s0,-72
    80004a24:	4661                	li	a2,24
    80004a26:	4581                	li	a1,0
    80004a28:	854e                	mv	a0,s3
    80004a2a:	b72fc0ef          	jal	80000d9c <memset>
    ilock(f->ip);
    80004a2e:	6c88                	ld	a0,24(s1)
    80004a30:	ed1fe0ef          	jal	80003900 <ilock>
    stati(f->ip, &st);
    80004a34:	85ce                	mv	a1,s3
    80004a36:	6c88                	ld	a0,24(s1)
    80004a38:	af4ff0ef          	jal	80003d2c <stati>
    iunlock(f->ip);
    80004a3c:	6c88                	ld	a0,24(s1)
    80004a3e:	f87fe0ef          	jal	800039c4 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004a42:	4761                	li	a4,24
    80004a44:	86ce                	mv	a3,s3
    80004a46:	8652                	mv	a2,s4
    80004a48:	07893583          	ld	a1,120(s2)
    80004a4c:	08093503          	ld	a0,128(s2)
    80004a50:	c57fc0ef          	jal	800016a6 <copyout>
    80004a54:	41f5551b          	sraiw	a0,a0,0x1f
    80004a58:	7942                	ld	s2,48(sp)
    80004a5a:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004a5c:	60a6                	ld	ra,72(sp)
    80004a5e:	6406                	ld	s0,64(sp)
    80004a60:	74e2                	ld	s1,56(sp)
    80004a62:	7a02                	ld	s4,32(sp)
    80004a64:	6161                	addi	sp,sp,80
    80004a66:	8082                	ret
  return -1;
    80004a68:	557d                	li	a0,-1
    80004a6a:	bfcd                	j	80004a5c <filestat+0x60>

0000000080004a6c <fileinfo>:

/* MODULE 3: File Descriptor Info */
int
fileinfo(struct file *f, uint64 addr)
{
    80004a6c:	7139                	addi	sp,sp,-64
    80004a6e:	fc06                	sd	ra,56(sp)
    80004a70:	f822                	sd	s0,48(sp)
    80004a72:	f426                	sd	s1,40(sp)
    80004a74:	f04a                	sd	s2,32(sp)
    80004a76:	0080                	addi	s0,sp,64
    80004a78:	84aa                	mv	s1,a0
    80004a7a:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80004a7c:	fd9fc0ef          	jal	80001a54 <myproc>
  struct fd_info kinfo;

  if (f == 0 || p == 0)
    80004a80:	ccf1                	beqz	s1,80004b5c <fileinfo+0xf0>
    80004a82:	cd69                	beqz	a0,80004b5c <fileinfo+0xf0>
    return -1;

  memset(&kinfo, 0, sizeof(kinfo));
    80004a84:	02000613          	li	a2,32
    80004a88:	4581                	li	a1,0
    80004a8a:	fc040513          	addi	a0,s0,-64
    80004a8e:	b0efc0ef          	jal	80000d9c <memset>

  acquire(&ftable.lock);
    80004a92:	00024517          	auipc	a0,0x24
    80004a96:	4be50513          	addi	a0,a0,1214 # 80028f50 <ftable>
    80004a9a:	9eefc0ef          	jal	80000c88 <acquire>
  kinfo.ref = f->ref;
    80004a9e:	40dc                	lw	a5,4(s1)
    80004aa0:	fcf42223          	sw	a5,-60(s0)
  kinfo.readable = f->readable ? 1 : 0;
    80004aa4:	0084c783          	lbu	a5,8(s1)
    80004aa8:	00f037b3          	snez	a5,a5
    80004aac:	fcf42423          	sw	a5,-56(s0)
  kinfo.writable = f->writable ? 1 : 0;
    80004ab0:	0094c783          	lbu	a5,9(s1)
    80004ab4:	00f037b3          	snez	a5,a5
    80004ab8:	fcf42623          	sw	a5,-52(s0)

  if (f->type == FD_PIPE) {
    80004abc:	409c                	lw	a5,0(s1)
    80004abe:	4705                	li	a4,1
    80004ac0:	00e78b63          	beq	a5,a4,80004ad6 <fileinfo+0x6a>
    kinfo.offset = 0;
    kinfo.size = 0;
    kinfo.inum = 0;
    kinfo.major = 0;
    kinfo.minor = 0;
  } else if (f->type == FD_INODE) {
    80004ac4:	4709                	li	a4,2
    80004ac6:	04e78a63          	beq	a5,a4,80004b1a <fileinfo+0xae>
    kinfo.offset = f->off;
    if (f->ip) {
      kinfo.size = f->ip->size;
      kinfo.inum = f->ip->inum;
    }
  } else if (f->type == FD_DEVICE) {
    80004aca:	470d                	li	a4,3
    80004acc:	06e78663          	beq	a5,a4,80004b38 <fileinfo+0xcc>
    if (f->ip) {
      kinfo.inum = f->ip->inum;
      kinfo.minor = f->ip->minor;
    }
  } else {
    kinfo.type = FD_TYPE_NONE;
    80004ad0:	fc042023          	sw	zero,-64(s0)
    80004ad4:	a829                	j	80004aee <fileinfo+0x82>
    kinfo.type = FD_TYPE_PIPE;
    80004ad6:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    80004ada:	fc042823          	sw	zero,-48(s0)
    kinfo.size = 0;
    80004ade:	fc042a23          	sw	zero,-44(s0)
    kinfo.inum = 0;
    80004ae2:	fc042c23          	sw	zero,-40(s0)
    kinfo.major = 0;
    80004ae6:	fc041e23          	sh	zero,-36(s0)
    kinfo.minor = 0;
    80004aea:	fc041f23          	sh	zero,-34(s0)
  }
  release(&ftable.lock);
    80004aee:	00024517          	auipc	a0,0x24
    80004af2:	46250513          	addi	a0,a0,1122 # 80028f50 <ftable>
    80004af6:	a5efc0ef          	jal	80000d54 <release>

  if (either_copyout(1, addr, &kinfo, sizeof(kinfo)) < 0)
    80004afa:	02000693          	li	a3,32
    80004afe:	fc040613          	addi	a2,s0,-64
    80004b02:	85ca                	mv	a1,s2
    80004b04:	4505                	li	a0,1
    80004b06:	973fd0ef          	jal	80002478 <either_copyout>
    80004b0a:	41f5551b          	sraiw	a0,a0,0x1f
    return -1;

  return 0;
}
    80004b0e:	70e2                	ld	ra,56(sp)
    80004b10:	7442                	ld	s0,48(sp)
    80004b12:	74a2                	ld	s1,40(sp)
    80004b14:	7902                	ld	s2,32(sp)
    80004b16:	6121                	addi	sp,sp,64
    80004b18:	8082                	ret
    kinfo.type = FD_TYPE_INODE;
    80004b1a:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = f->off;
    80004b1e:	509c                	lw	a5,32(s1)
    80004b20:	fcf42823          	sw	a5,-48(s0)
    if (f->ip) {
    80004b24:	6c9c                	ld	a5,24(s1)
    80004b26:	d7e1                	beqz	a5,80004aee <fileinfo+0x82>
      kinfo.size = f->ip->size;
    80004b28:	0ac7a703          	lw	a4,172(a5)
    80004b2c:	fce42a23          	sw	a4,-44(s0)
      kinfo.inum = f->ip->inum;
    80004b30:	43dc                	lw	a5,4(a5)
    80004b32:	fcf42c23          	sw	a5,-40(s0)
    80004b36:	bf65                	j	80004aee <fileinfo+0x82>
    kinfo.type = FD_TYPE_DEVICE;
    80004b38:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    80004b3c:	fc042823          	sw	zero,-48(s0)
    kinfo.major = f->major;
    80004b40:	0244d783          	lhu	a5,36(s1)
    80004b44:	fcf41e23          	sh	a5,-36(s0)
    if (f->ip) {
    80004b48:	6c9c                	ld	a5,24(s1)
    80004b4a:	d3d5                	beqz	a5,80004aee <fileinfo+0x82>
      kinfo.inum = f->ip->inum;
    80004b4c:	43d8                	lw	a4,4(a5)
    80004b4e:	fce42c23          	sw	a4,-40(s0)
      kinfo.minor = f->ip->minor;
    80004b52:	0a87d783          	lhu	a5,168(a5)
    80004b56:	fcf41f23          	sh	a5,-34(s0)
    80004b5a:	bf51                	j	80004aee <fileinfo+0x82>
    return -1;
    80004b5c:	557d                	li	a0,-1
    80004b5e:	bf45                	j	80004b0e <fileinfo+0xa2>

0000000080004b60 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004b60:	7179                	addi	sp,sp,-48
    80004b62:	f406                	sd	ra,40(sp)
    80004b64:	f022                	sd	s0,32(sp)
    80004b66:	e84a                	sd	s2,16(sp)
    80004b68:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    80004b6a:	00854783          	lbu	a5,8(a0)
    80004b6e:	c3dd                	beqz	a5,80004c14 <fileread+0xb4>
    80004b70:	ec26                	sd	s1,24(sp)
    80004b72:	e44e                	sd	s3,8(sp)
    80004b74:	84aa                	mv	s1,a0
    80004b76:	892e                	mv	s2,a1
    80004b78:	89b2                	mv	s3,a2
    80004b7a:	01f6579b          	srliw	a5,a2,0x1f
    80004b7e:	ebc9                	bnez	a5,80004c10 <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    80004b80:	411c                	lw	a5,0(a0)
    80004b82:	4705                	li	a4,1
    80004b84:	04e78363          	beq	a5,a4,80004bca <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004b88:	470d                	li	a4,3
    80004b8a:	04e78763          	beq	a5,a4,80004bd8 <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004b8e:	4709                	li	a4,2
    80004b90:	06e79a63          	bne	a5,a4,80004c04 <fileread+0xa4>
    ilock(f->ip);
    80004b94:	6d08                	ld	a0,24(a0)
    80004b96:	d6bfe0ef          	jal	80003900 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004b9a:	874e                	mv	a4,s3
    80004b9c:	5094                	lw	a3,32(s1)
    80004b9e:	864a                	mv	a2,s2
    80004ba0:	4585                	li	a1,1
    80004ba2:	6c88                	ld	a0,24(s1)
    80004ba4:	9b6ff0ef          	jal	80003d5a <readi>
    80004ba8:	892a                	mv	s2,a0
    80004baa:	00a05563          	blez	a0,80004bb4 <fileread+0x54>
      f->off += r;
    80004bae:	509c                	lw	a5,32(s1)
    80004bb0:	9fa9                	addw	a5,a5,a0
    80004bb2:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004bb4:	6c88                	ld	a0,24(s1)
    80004bb6:	e0ffe0ef          	jal	800039c4 <iunlock>
    80004bba:	64e2                	ld	s1,24(sp)
    80004bbc:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004bbe:	854a                	mv	a0,s2
    80004bc0:	70a2                	ld	ra,40(sp)
    80004bc2:	7402                	ld	s0,32(sp)
    80004bc4:	6942                	ld	s2,16(sp)
    80004bc6:	6145                	addi	sp,sp,48
    80004bc8:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004bca:	6908                	ld	a0,16(a0)
    80004bcc:	3e8000ef          	jal	80004fb4 <piperead>
    80004bd0:	892a                	mv	s2,a0
    80004bd2:	64e2                	ld	s1,24(sp)
    80004bd4:	69a2                	ld	s3,8(sp)
    80004bd6:	b7e5                	j	80004bbe <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004bd8:	02451783          	lh	a5,36(a0)
    80004bdc:	03079693          	slli	a3,a5,0x30
    80004be0:	92c1                	srli	a3,a3,0x30
    80004be2:	4725                	li	a4,9
    80004be4:	02d76b63          	bltu	a4,a3,80004c1a <fileread+0xba>
    80004be8:	0792                	slli	a5,a5,0x4
    80004bea:	00024717          	auipc	a4,0x24
    80004bee:	2c670713          	addi	a4,a4,710 # 80028eb0 <devsw>
    80004bf2:	97ba                	add	a5,a5,a4
    80004bf4:	639c                	ld	a5,0(a5)
    80004bf6:	c79d                	beqz	a5,80004c24 <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    80004bf8:	4505                	li	a0,1
    80004bfa:	9782                	jalr	a5
    80004bfc:	892a                	mv	s2,a0
    80004bfe:	64e2                	ld	s1,24(sp)
    80004c00:	69a2                	ld	s3,8(sp)
    80004c02:	bf75                	j	80004bbe <fileread+0x5e>
    panic("fileread");
    80004c04:	00005517          	auipc	a0,0x5
    80004c08:	99c50513          	addi	a0,a0,-1636 # 800095a0 <etext+0x5a0>
    80004c0c:	c4bfb0ef          	jal	80000856 <panic>
    80004c10:	64e2                	ld	s1,24(sp)
    80004c12:	69a2                	ld	s3,8(sp)
    return -1;
    80004c14:	57fd                	li	a5,-1
    80004c16:	893e                	mv	s2,a5
    80004c18:	b75d                	j	80004bbe <fileread+0x5e>
      return -1;
    80004c1a:	57fd                	li	a5,-1
    80004c1c:	893e                	mv	s2,a5
    80004c1e:	64e2                	ld	s1,24(sp)
    80004c20:	69a2                	ld	s3,8(sp)
    80004c22:	bf71                	j	80004bbe <fileread+0x5e>
    80004c24:	57fd                	li	a5,-1
    80004c26:	893e                	mv	s2,a5
    80004c28:	64e2                	ld	s1,24(sp)
    80004c2a:	69a2                	ld	s3,8(sp)
    80004c2c:	bf49                	j	80004bbe <fileread+0x5e>

0000000080004c2e <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    80004c2e:	00954783          	lbu	a5,9(a0)
    80004c32:	12078b63          	beqz	a5,80004d68 <filewrite+0x13a>
{
    80004c36:	711d                	addi	sp,sp,-96
    80004c38:	ec86                	sd	ra,88(sp)
    80004c3a:	e8a2                	sd	s0,80(sp)
    80004c3c:	e0ca                	sd	s2,64(sp)
    80004c3e:	f456                	sd	s5,40(sp)
    80004c40:	f05a                	sd	s6,32(sp)
    80004c42:	1080                	addi	s0,sp,96
    80004c44:	892a                	mv	s2,a0
    80004c46:	8b2e                	mv	s6,a1
    80004c48:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    80004c4a:	01f6579b          	srliw	a5,a2,0x1f
    80004c4e:	0e079d63          	bnez	a5,80004d48 <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    80004c52:	411c                	lw	a5,0(a0)
    80004c54:	4705                	li	a4,1
    80004c56:	02e78a63          	beq	a5,a4,80004c8a <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004c5a:	470d                	li	a4,3
    80004c5c:	02e78b63          	beq	a5,a4,80004c92 <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004c60:	4709                	li	a4,2
    80004c62:	0ce79763          	bne	a5,a4,80004d30 <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    80004c66:	0ec05763          	blez	a2,80004d54 <filewrite+0x126>
    80004c6a:	e4a6                	sd	s1,72(sp)
    80004c6c:	fc4e                	sd	s3,56(sp)
    80004c6e:	f852                	sd	s4,48(sp)
    80004c70:	ec5e                	sd	s7,24(sp)
    80004c72:	e862                	sd	s8,16(sp)
    80004c74:	e466                	sd	s9,8(sp)
    int i = 0;
    80004c76:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    80004c78:	6b85                	lui	s7,0x1
    80004c7a:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004c7e:	6785                	lui	a5,0x1
    80004c80:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004c84:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004c86:	4c05                	li	s8,1
    80004c88:	a8ad                	j	80004d02 <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    80004c8a:	6908                	ld	a0,16(a0)
    80004c8c:	20c000ef          	jal	80004e98 <pipewrite>
    80004c90:	a849                	j	80004d22 <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004c92:	02451783          	lh	a5,36(a0)
    80004c96:	03079693          	slli	a3,a5,0x30
    80004c9a:	92c1                	srli	a3,a3,0x30
    80004c9c:	4725                	li	a4,9
    80004c9e:	0ad76763          	bltu	a4,a3,80004d4c <filewrite+0x11e>
    80004ca2:	0792                	slli	a5,a5,0x4
    80004ca4:	00024717          	auipc	a4,0x24
    80004ca8:	20c70713          	addi	a4,a4,524 # 80028eb0 <devsw>
    80004cac:	97ba                	add	a5,a5,a4
    80004cae:	679c                	ld	a5,8(a5)
    80004cb0:	c3c5                	beqz	a5,80004d50 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004cb2:	4505                	li	a0,1
    80004cb4:	9782                	jalr	a5
    80004cb6:	a0b5                	j	80004d22 <filewrite+0xf4>
      if (n1 > max)
    80004cb8:	2981                	sext.w	s3,s3
      begin_op();
    80004cba:	f4cff0ef          	jal	80004406 <begin_op>
      ilock(f->ip);
    80004cbe:	01893503          	ld	a0,24(s2)
    80004cc2:	c3ffe0ef          	jal	80003900 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004cc6:	874e                	mv	a4,s3
    80004cc8:	02092683          	lw	a3,32(s2)
    80004ccc:	016a0633          	add	a2,s4,s6
    80004cd0:	85e2                	mv	a1,s8
    80004cd2:	01893503          	ld	a0,24(s2)
    80004cd6:	978ff0ef          	jal	80003e4e <writei>
    80004cda:	84aa                	mv	s1,a0
    80004cdc:	00a05763          	blez	a0,80004cea <filewrite+0xbc>
        f->off += r;
    80004ce0:	02092783          	lw	a5,32(s2)
    80004ce4:	9fa9                	addw	a5,a5,a0
    80004ce6:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004cea:	01893503          	ld	a0,24(s2)
    80004cee:	cd7fe0ef          	jal	800039c4 <iunlock>
      end_op();
    80004cf2:	fa0ff0ef          	jal	80004492 <end_op>

      if (r != n1) {
    80004cf6:	00999d63          	bne	s3,s1,80004d10 <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    80004cfa:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    80004cfe:	015a5963          	bge	s4,s5,80004d10 <filewrite+0xe2>
      int n1 = n - i;
    80004d02:	414a87bb          	subw	a5,s5,s4
    80004d06:	89be                	mv	s3,a5
      if (n1 > max)
    80004d08:	fafbd8e3          	bge	s7,a5,80004cb8 <filewrite+0x8a>
    80004d0c:	89e6                	mv	s3,s9
    80004d0e:	b76d                	j	80004cb8 <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    80004d10:	054a9463          	bne	s5,s4,80004d58 <filewrite+0x12a>
    80004d14:	8556                	mv	a0,s5
    80004d16:	64a6                	ld	s1,72(sp)
    80004d18:	79e2                	ld	s3,56(sp)
    80004d1a:	7a42                	ld	s4,48(sp)
    80004d1c:	6be2                	ld	s7,24(sp)
    80004d1e:	6c42                	ld	s8,16(sp)
    80004d20:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004d22:	60e6                	ld	ra,88(sp)
    80004d24:	6446                	ld	s0,80(sp)
    80004d26:	6906                	ld	s2,64(sp)
    80004d28:	7aa2                	ld	s5,40(sp)
    80004d2a:	7b02                	ld	s6,32(sp)
    80004d2c:	6125                	addi	sp,sp,96
    80004d2e:	8082                	ret
    80004d30:	e4a6                	sd	s1,72(sp)
    80004d32:	fc4e                	sd	s3,56(sp)
    80004d34:	f852                	sd	s4,48(sp)
    80004d36:	ec5e                	sd	s7,24(sp)
    80004d38:	e862                	sd	s8,16(sp)
    80004d3a:	e466                	sd	s9,8(sp)
    panic("filewrite");
    80004d3c:	00005517          	auipc	a0,0x5
    80004d40:	87450513          	addi	a0,a0,-1932 # 800095b0 <etext+0x5b0>
    80004d44:	b13fb0ef          	jal	80000856 <panic>
    return -1;
    80004d48:	557d                	li	a0,-1
    80004d4a:	bfe1                	j	80004d22 <filewrite+0xf4>
      return -1;
    80004d4c:	557d                	li	a0,-1
    80004d4e:	bfd1                	j	80004d22 <filewrite+0xf4>
    80004d50:	557d                	li	a0,-1
    80004d52:	bfc1                	j	80004d22 <filewrite+0xf4>
    ret = (i == n ? n : -1);
    80004d54:	8532                	mv	a0,a2
    80004d56:	b7f1                	j	80004d22 <filewrite+0xf4>
    80004d58:	557d                	li	a0,-1
    80004d5a:	64a6                	ld	s1,72(sp)
    80004d5c:	79e2                	ld	s3,56(sp)
    80004d5e:	7a42                	ld	s4,48(sp)
    80004d60:	6be2                	ld	s7,24(sp)
    80004d62:	6c42                	ld	s8,16(sp)
    80004d64:	6ca2                	ld	s9,8(sp)
    80004d66:	bf75                	j	80004d22 <filewrite+0xf4>
    return -1;
    80004d68:	557d                	li	a0,-1
}
    80004d6a:	8082                	ret

0000000080004d6c <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004d6c:	7179                	addi	sp,sp,-48
    80004d6e:	f406                	sd	ra,40(sp)
    80004d70:	f022                	sd	s0,32(sp)
    80004d72:	ec26                	sd	s1,24(sp)
    80004d74:	e052                	sd	s4,0(sp)
    80004d76:	1800                	addi	s0,sp,48
    80004d78:	84aa                	mv	s1,a0
    80004d7a:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004d7c:	0005b023          	sd	zero,0(a1)
    80004d80:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004d84:	b13ff0ef          	jal	80004896 <filealloc>
    80004d88:	e088                	sd	a0,0(s1)
    80004d8a:	c549                	beqz	a0,80004e14 <pipealloc+0xa8>
    80004d8c:	b0bff0ef          	jal	80004896 <filealloc>
    80004d90:	00aa3023          	sd	a0,0(s4)
    80004d94:	cd25                	beqz	a0,80004e0c <pipealloc+0xa0>
    80004d96:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004d98:	dd9fb0ef          	jal	80000b70 <kalloc>
    80004d9c:	892a                	mv	s2,a0
    80004d9e:	c12d                	beqz	a0,80004e00 <pipealloc+0x94>
    80004da0:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004da2:	4985                	li	s3,1
    80004da4:	25352823          	sw	s3,592(a0)
  pi->writeopen = 1;
    80004da8:	25352a23          	sw	s3,596(a0)
  pi->nwrite = 0;
    80004dac:	24052623          	sw	zero,588(a0)
  pi->nread = 0;
    80004db0:	24052423          	sw	zero,584(a0)
  initlock(&pi->lock, "pipe");
    80004db4:	00005597          	auipc	a1,0x5
    80004db8:	80c58593          	addi	a1,a1,-2036 # 800095c0 <etext+0x5c0>
    80004dbc:	e0ffb0ef          	jal	80000bca <initlock>
  (*f0)->type = FD_PIPE;
    80004dc0:	609c                	ld	a5,0(s1)
    80004dc2:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004dc6:	609c                	ld	a5,0(s1)
    80004dc8:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004dcc:	609c                	ld	a5,0(s1)
    80004dce:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004dd2:	609c                	ld	a5,0(s1)
    80004dd4:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004dd8:	000a3783          	ld	a5,0(s4)
    80004ddc:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004de0:	000a3783          	ld	a5,0(s4)
    80004de4:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004de8:	000a3783          	ld	a5,0(s4)
    80004dec:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004df0:	000a3783          	ld	a5,0(s4)
    80004df4:	0127b823          	sd	s2,16(a5)
  return 0;
    80004df8:	4501                	li	a0,0
    80004dfa:	6942                	ld	s2,16(sp)
    80004dfc:	69a2                	ld	s3,8(sp)
    80004dfe:	a01d                	j	80004e24 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    80004e00:	6088                	ld	a0,0(s1)
    80004e02:	c119                	beqz	a0,80004e08 <pipealloc+0x9c>
    80004e04:	6942                	ld	s2,16(sp)
    80004e06:	a029                	j	80004e10 <pipealloc+0xa4>
    80004e08:	6942                	ld	s2,16(sp)
    80004e0a:	a029                	j	80004e14 <pipealloc+0xa8>
    80004e0c:	6088                	ld	a0,0(s1)
    80004e0e:	c10d                	beqz	a0,80004e30 <pipealloc+0xc4>
    fileclose(*f0);
    80004e10:	b2bff0ef          	jal	8000493a <fileclose>
  if (*f1)
    80004e14:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004e18:	557d                	li	a0,-1
  if (*f1)
    80004e1a:	c789                	beqz	a5,80004e24 <pipealloc+0xb8>
    fileclose(*f1);
    80004e1c:	853e                	mv	a0,a5
    80004e1e:	b1dff0ef          	jal	8000493a <fileclose>
  return -1;
    80004e22:	557d                	li	a0,-1
}
    80004e24:	70a2                	ld	ra,40(sp)
    80004e26:	7402                	ld	s0,32(sp)
    80004e28:	64e2                	ld	s1,24(sp)
    80004e2a:	6a02                	ld	s4,0(sp)
    80004e2c:	6145                	addi	sp,sp,48
    80004e2e:	8082                	ret
  return -1;
    80004e30:	557d                	li	a0,-1
    80004e32:	bfcd                	j	80004e24 <pipealloc+0xb8>

0000000080004e34 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004e34:	1101                	addi	sp,sp,-32
    80004e36:	ec06                	sd	ra,24(sp)
    80004e38:	e822                	sd	s0,16(sp)
    80004e3a:	e426                	sd	s1,8(sp)
    80004e3c:	e04a                	sd	s2,0(sp)
    80004e3e:	1000                	addi	s0,sp,32
    80004e40:	84aa                	mv	s1,a0
    80004e42:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004e44:	e45fb0ef          	jal	80000c88 <acquire>
  if (writable) {
    80004e48:	02090763          	beqz	s2,80004e76 <pipeclose+0x42>
    pi->writeopen = 0;
    80004e4c:	2404aa23          	sw	zero,596(s1)
    wakeup(&pi->nread);
    80004e50:	24848513          	addi	a0,s1,584
    80004e54:	ae2fd0ef          	jal	80002136 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004e58:	2504a783          	lw	a5,592(s1)
    80004e5c:	e781                	bnez	a5,80004e64 <pipeclose+0x30>
    80004e5e:	2544a783          	lw	a5,596(s1)
    80004e62:	c38d                	beqz	a5,80004e84 <pipeclose+0x50>
    release(&pi->lock);
    /* MODULE 8: Lock Statistics */
    destroylock(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80004e64:	8526                	mv	a0,s1
    80004e66:	eeffb0ef          	jal	80000d54 <release>
}
    80004e6a:	60e2                	ld	ra,24(sp)
    80004e6c:	6442                	ld	s0,16(sp)
    80004e6e:	64a2                	ld	s1,8(sp)
    80004e70:	6902                	ld	s2,0(sp)
    80004e72:	6105                	addi	sp,sp,32
    80004e74:	8082                	ret
    pi->readopen = 0;
    80004e76:	2404a823          	sw	zero,592(s1)
    wakeup(&pi->nwrite);
    80004e7a:	24c48513          	addi	a0,s1,588
    80004e7e:	ab8fd0ef          	jal	80002136 <wakeup>
    80004e82:	bfd9                	j	80004e58 <pipeclose+0x24>
    release(&pi->lock);
    80004e84:	8526                	mv	a0,s1
    80004e86:	ecffb0ef          	jal	80000d54 <release>
    destroylock(&pi->lock);
    80004e8a:	8526                	mv	a0,s1
    80004e8c:	d75fb0ef          	jal	80000c00 <destroylock>
    kfree((char *)pi);
    80004e90:	8526                	mv	a0,s1
    80004e92:	bf7fb0ef          	jal	80000a88 <kfree>
    80004e96:	bfd1                	j	80004e6a <pipeclose+0x36>

0000000080004e98 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004e98:	7159                	addi	sp,sp,-112
    80004e9a:	f486                	sd	ra,104(sp)
    80004e9c:	f0a2                	sd	s0,96(sp)
    80004e9e:	eca6                	sd	s1,88(sp)
    80004ea0:	e8ca                	sd	s2,80(sp)
    80004ea2:	e4ce                	sd	s3,72(sp)
    80004ea4:	e0d2                	sd	s4,64(sp)
    80004ea6:	fc56                	sd	s5,56(sp)
    80004ea8:	1880                	addi	s0,sp,112
    80004eaa:	84aa                	mv	s1,a0
    80004eac:	8aae                	mv	s5,a1
    80004eae:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004eb0:	ba5fc0ef          	jal	80001a54 <myproc>
    80004eb4:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004eb6:	8526                	mv	a0,s1
    80004eb8:	dd1fb0ef          	jal	80000c88 <acquire>
  while (i < n) {
    80004ebc:	0f405a63          	blez	s4,80004fb0 <pipewrite+0x118>
    80004ec0:	f85a                	sd	s6,48(sp)
    80004ec2:	f45e                	sd	s7,40(sp)
    80004ec4:	f062                	sd	s8,32(sp)
    80004ec6:	ec66                	sd	s9,24(sp)
    80004ec8:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004eca:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004ecc:	f9f40c13          	addi	s8,s0,-97
    80004ed0:	4b85                	li	s7,1
    80004ed2:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004ed4:	24848d13          	addi	s10,s1,584
      sleep_prepare(&pi->nwrite);
    80004ed8:	24c48c93          	addi	s9,s1,588
    80004edc:	a0a1                	j	80004f24 <pipewrite+0x8c>
      release(&pi->lock);
    80004ede:	8526                	mv	a0,s1
    80004ee0:	e75fb0ef          	jal	80000d54 <release>
      return -1;
    80004ee4:	597d                	li	s2,-1
    80004ee6:	7b42                	ld	s6,48(sp)
    80004ee8:	7ba2                	ld	s7,40(sp)
    80004eea:	7c02                	ld	s8,32(sp)
    80004eec:	6ce2                	ld	s9,24(sp)
    80004eee:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004ef0:	854a                	mv	a0,s2
    80004ef2:	70a6                	ld	ra,104(sp)
    80004ef4:	7406                	ld	s0,96(sp)
    80004ef6:	64e6                	ld	s1,88(sp)
    80004ef8:	6946                	ld	s2,80(sp)
    80004efa:	69a6                	ld	s3,72(sp)
    80004efc:	6a06                	ld	s4,64(sp)
    80004efe:	7ae2                	ld	s5,56(sp)
    80004f00:	6165                	addi	sp,sp,112
    80004f02:	8082                	ret
      wakeup(&pi->nread);
    80004f04:	856a                	mv	a0,s10
    80004f06:	a30fd0ef          	jal	80002136 <wakeup>
      sleep_prepare(&pi->nwrite);
    80004f0a:	8566                	mv	a0,s9
    80004f0c:	9befd0ef          	jal	800020ca <sleep_prepare>
      release(&pi->lock);
    80004f10:	8526                	mv	a0,s1
    80004f12:	e43fb0ef          	jal	80000d54 <release>
      sleep();
    80004f16:	9f0fd0ef          	jal	80002106 <sleep>
      acquire(&pi->lock);
    80004f1a:	8526                	mv	a0,s1
    80004f1c:	d6dfb0ef          	jal	80000c88 <acquire>
  while (i < n) {
    80004f20:	07495b63          	bge	s2,s4,80004f96 <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004f24:	2504a783          	lw	a5,592(s1)
    80004f28:	dbdd                	beqz	a5,80004ede <pipewrite+0x46>
    80004f2a:	854e                	mv	a0,s3
    80004f2c:	c18fd0ef          	jal	80002344 <killed>
    80004f30:	f55d                	bnez	a0,80004ede <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004f32:	2484a783          	lw	a5,584(s1)
    80004f36:	24c4a703          	lw	a4,588(s1)
    80004f3a:	2007879b          	addiw	a5,a5,512
    80004f3e:	fcf703e3          	beq	a4,a5,80004f04 <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004f42:	875e                	mv	a4,s7
    80004f44:	015906b3          	add	a3,s2,s5
    80004f48:	8662                	mv	a2,s8
    80004f4a:	0789b583          	ld	a1,120(s3)
    80004f4e:	0809b503          	ld	a0,128(s3)
    80004f52:	81bfc0ef          	jal	8000176c <copyin>
    80004f56:	03650163          	beq	a0,s6,80004f78 <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004f5a:	24c4a783          	lw	a5,588(s1)
    80004f5e:	0017871b          	addiw	a4,a5,1
    80004f62:	24e4a623          	sw	a4,588(s1)
    80004f66:	1ff7f793          	andi	a5,a5,511
    80004f6a:	97a6                	add	a5,a5,s1
    80004f6c:	f9f44703          	lbu	a4,-97(s0)
    80004f70:	04e78423          	sb	a4,72(a5)
      i++;
    80004f74:	2905                	addiw	s2,s2,1
    80004f76:	b76d                	j	80004f20 <pipewrite+0x88>
        if (i == 0)
    80004f78:	00090863          	beqz	s2,80004f88 <pipewrite+0xf0>
    80004f7c:	7b42                	ld	s6,48(sp)
    80004f7e:	7ba2                	ld	s7,40(sp)
    80004f80:	7c02                	ld	s8,32(sp)
    80004f82:	6ce2                	ld	s9,24(sp)
    80004f84:	6d42                	ld	s10,16(sp)
    80004f86:	a829                	j	80004fa0 <pipewrite+0x108>
          i = -1;
    80004f88:	892a                	mv	s2,a0
        break;
    80004f8a:	7b42                	ld	s6,48(sp)
    80004f8c:	7ba2                	ld	s7,40(sp)
    80004f8e:	7c02                	ld	s8,32(sp)
    80004f90:	6ce2                	ld	s9,24(sp)
    80004f92:	6d42                	ld	s10,16(sp)
    80004f94:	a031                	j	80004fa0 <pipewrite+0x108>
    80004f96:	7b42                	ld	s6,48(sp)
    80004f98:	7ba2                	ld	s7,40(sp)
    80004f9a:	7c02                	ld	s8,32(sp)
    80004f9c:	6ce2                	ld	s9,24(sp)
    80004f9e:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004fa0:	24848513          	addi	a0,s1,584
    80004fa4:	992fd0ef          	jal	80002136 <wakeup>
  release(&pi->lock);
    80004fa8:	8526                	mv	a0,s1
    80004faa:	dabfb0ef          	jal	80000d54 <release>
  return i;
    80004fae:	b789                	j	80004ef0 <pipewrite+0x58>
  int i = 0;
    80004fb0:	4901                	li	s2,0
    80004fb2:	b7fd                	j	80004fa0 <pipewrite+0x108>

0000000080004fb4 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004fb4:	711d                	addi	sp,sp,-96
    80004fb6:	ec86                	sd	ra,88(sp)
    80004fb8:	e8a2                	sd	s0,80(sp)
    80004fba:	e4a6                	sd	s1,72(sp)
    80004fbc:	e0ca                	sd	s2,64(sp)
    80004fbe:	fc4e                	sd	s3,56(sp)
    80004fc0:	f852                	sd	s4,48(sp)
    80004fc2:	f456                	sd	s5,40(sp)
    80004fc4:	1080                	addi	s0,sp,96
    80004fc6:	84aa                	mv	s1,a0
    80004fc8:	89ae                	mv	s3,a1
    80004fca:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004fcc:	a89fc0ef          	jal	80001a54 <myproc>
    80004fd0:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004fd2:	8526                	mv	a0,s1
    80004fd4:	cb5fb0ef          	jal	80000c88 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004fd8:	0d505263          	blez	s5,8000509c <piperead+0xe8>
    80004fdc:	2484a703          	lw	a4,584(s1)
    80004fe0:	24c4a783          	lw	a5,588(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004fe4:	24848a13          	addi	s4,s1,584
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004fe8:	02f71e63          	bne	a4,a5,80005024 <piperead+0x70>
    80004fec:	2544a783          	lw	a5,596(s1)
    80004ff0:	c3b9                	beqz	a5,80005036 <piperead+0x82>
    if (killed(pr)) {
    80004ff2:	854a                	mv	a0,s2
    80004ff4:	b50fd0ef          	jal	80002344 <killed>
    80004ff8:	e915                	bnez	a0,8000502c <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004ffa:	8552                	mv	a0,s4
    80004ffc:	8cefd0ef          	jal	800020ca <sleep_prepare>
    release(&pi->lock);
    80005000:	8526                	mv	a0,s1
    80005002:	d53fb0ef          	jal	80000d54 <release>
    sleep();
    80005006:	900fd0ef          	jal	80002106 <sleep>
    acquire(&pi->lock);
    8000500a:	8526                	mv	a0,s1
    8000500c:	c7dfb0ef          	jal	80000c88 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80005010:	2484a703          	lw	a4,584(s1)
    80005014:	24c4a783          	lw	a5,588(s1)
    80005018:	fcf70ae3          	beq	a4,a5,80004fec <piperead+0x38>
    8000501c:	f05a                	sd	s6,32(sp)
    8000501e:	ec5e                	sd	s7,24(sp)
    80005020:	e862                	sd	s8,16(sp)
    80005022:	a829                	j	8000503c <piperead+0x88>
    80005024:	f05a                	sd	s6,32(sp)
    80005026:	ec5e                	sd	s7,24(sp)
    80005028:	e862                	sd	s8,16(sp)
    8000502a:	a809                	j	8000503c <piperead+0x88>
      release(&pi->lock);
    8000502c:	8526                	mv	a0,s1
    8000502e:	d27fb0ef          	jal	80000d54 <release>
      return -1;
    80005032:	5a7d                	li	s4,-1
    80005034:	a8a5                	j	800050ac <piperead+0xf8>
    80005036:	f05a                	sd	s6,32(sp)
    80005038:	ec5e                	sd	s7,24(sp)
    8000503a:	e862                	sd	s8,16(sp)
{
    8000503c:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    8000503e:	faf40c13          	addi	s8,s0,-81
    80005042:	4b85                	li	s7,1
    80005044:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80005046:	2484a783          	lw	a5,584(s1)
    8000504a:	24c4a703          	lw	a4,588(s1)
    8000504e:	06f70e63          	beq	a4,a5,800050ca <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    80005052:	1ff7f793          	andi	a5,a5,511
    80005056:	97a6                	add	a5,a5,s1
    80005058:	0487c783          	lbu	a5,72(a5)
    8000505c:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80005060:	875e                	mv	a4,s7
    80005062:	86e2                	mv	a3,s8
    80005064:	864e                	mv	a2,s3
    80005066:	07893583          	ld	a1,120(s2)
    8000506a:	08093503          	ld	a0,128(s2)
    8000506e:	e38fc0ef          	jal	800016a6 <copyout>
    80005072:	01650f63          	beq	a0,s6,80005090 <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80005076:	2484a783          	lw	a5,584(s1)
    8000507a:	2785                	addiw	a5,a5,1
    8000507c:	24f4a423          	sw	a5,584(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80005080:	2a05                	addiw	s4,s4,1
    80005082:	0985                	addi	s3,s3,1
    80005084:	fd4a91e3          	bne	s5,s4,80005046 <piperead+0x92>
    80005088:	7b02                	ld	s6,32(sp)
    8000508a:	6be2                	ld	s7,24(sp)
    8000508c:	6c42                	ld	s8,16(sp)
    8000508e:	a801                	j	8000509e <piperead+0xea>
      if (i == 0)
    80005090:	020a0863          	beqz	s4,800050c0 <piperead+0x10c>
    80005094:	7b02                	ld	s6,32(sp)
    80005096:	6be2                	ld	s7,24(sp)
    80005098:	6c42                	ld	s8,16(sp)
    8000509a:	a011                	j	8000509e <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    8000509c:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    8000509e:	24c48513          	addi	a0,s1,588
    800050a2:	894fd0ef          	jal	80002136 <wakeup>
  release(&pi->lock);
    800050a6:	8526                	mv	a0,s1
    800050a8:	cadfb0ef          	jal	80000d54 <release>
  return i;
}
    800050ac:	8552                	mv	a0,s4
    800050ae:	60e6                	ld	ra,88(sp)
    800050b0:	6446                	ld	s0,80(sp)
    800050b2:	64a6                	ld	s1,72(sp)
    800050b4:	6906                	ld	s2,64(sp)
    800050b6:	79e2                	ld	s3,56(sp)
    800050b8:	7a42                	ld	s4,48(sp)
    800050ba:	7aa2                	ld	s5,40(sp)
    800050bc:	6125                	addi	sp,sp,96
    800050be:	8082                	ret
        i = -1;
    800050c0:	8a2a                	mv	s4,a0
    800050c2:	7b02                	ld	s6,32(sp)
    800050c4:	6be2                	ld	s7,24(sp)
    800050c6:	6c42                	ld	s8,16(sp)
    800050c8:	bfd9                	j	8000509e <piperead+0xea>
    800050ca:	7b02                	ld	s6,32(sp)
    800050cc:	6be2                	ld	s7,24(sp)
    800050ce:	6c42                	ld	s8,16(sp)
    800050d0:	b7f9                	j	8000509e <piperead+0xea>

00000000800050d2 <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    800050d2:	1141                	addi	sp,sp,-16
    800050d4:	e406                	sd	ra,8(sp)
    800050d6:	e022                	sd	s0,0(sp)
    800050d8:	0800                	addi	s0,sp,16
    800050da:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    800050dc:	0035151b          	slliw	a0,a0,0x3
    800050e0:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    800050e2:	8b89                	andi	a5,a5,2
    800050e4:	c399                	beqz	a5,800050ea <flags2perm+0x18>
    perm |= PTE_W;
    800050e6:	00456513          	ori	a0,a0,4
  return perm;
}
    800050ea:	60a2                	ld	ra,8(sp)
    800050ec:	6402                	ld	s0,0(sp)
    800050ee:	0141                	addi	sp,sp,16
    800050f0:	8082                	ret

00000000800050f2 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    800050f2:	df010113          	addi	sp,sp,-528
    800050f6:	20113423          	sd	ra,520(sp)
    800050fa:	20813023          	sd	s0,512(sp)
    800050fe:	ffa6                	sd	s1,504(sp)
    80005100:	fbca                	sd	s2,496(sp)
    80005102:	0c00                	addi	s0,sp,528
    80005104:	892a                	mv	s2,a0
    80005106:	e0a43023          	sd	a0,-512(s0)
    8000510a:	e0b43423          	sd	a1,-504(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    8000510e:	947fc0ef          	jal	80001a54 <myproc>
    80005112:	84aa                	mv	s1,a0

  begin_op();
    80005114:	af2ff0ef          	jal	80004406 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80005118:	854a                	mv	a0,s2
    8000511a:	906ff0ef          	jal	80004220 <namei>
    8000511e:	c125                	beqz	a0,8000517e <kexec+0x8c>
    80005120:	f7ce                	sd	s3,488(sp)
    80005122:	89aa                	mv	s3,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80005124:	fdcfe0ef          	jal	80003900 <ilock>

  // MODULE 5: Enforce execute permission
  if (check_perm(ip, PERM_EXEC) < 0)
    80005128:	4585                	li	a1,1
    8000512a:	854e                	mv	a0,s3
    8000512c:	8d9fe0ef          	jal	80003a04 <check_perm>
    80005130:	02054763          	bltz	a0,8000515e <kexec+0x6c>
    goto bad;

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80005134:	04000713          	li	a4,64
    80005138:	4681                	li	a3,0
    8000513a:	e5040613          	addi	a2,s0,-432
    8000513e:	4581                	li	a1,0
    80005140:	854e                	mv	a0,s3
    80005142:	c19fe0ef          	jal	80003d5a <readi>
    80005146:	04000793          	li	a5,64
    8000514a:	00f51a63          	bne	a0,a5,8000515e <kexec+0x6c>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    8000514e:	e5042703          	lw	a4,-432(s0)
    80005152:	464c47b7          	lui	a5,0x464c4
    80005156:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000515a:	02f70663          	beq	a4,a5,80005186 <kexec+0x94>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    8000515e:	854e                	mv	a0,s3
    80005160:	a75fe0ef          	jal	80003bd4 <iunlockput>
    end_op();
    80005164:	b2eff0ef          	jal	80004492 <end_op>
  }
  return -1;
    80005168:	557d                	li	a0,-1
    8000516a:	79be                	ld	s3,488(sp)
}
    8000516c:	20813083          	ld	ra,520(sp)
    80005170:	20013403          	ld	s0,512(sp)
    80005174:	74fe                	ld	s1,504(sp)
    80005176:	795e                	ld	s2,496(sp)
    80005178:	21010113          	addi	sp,sp,528
    8000517c:	8082                	ret
    end_op();
    8000517e:	b14ff0ef          	jal	80004492 <end_op>
    return -1;
    80005182:	557d                	li	a0,-1
    80005184:	b7e5                	j	8000516c <kexec+0x7a>
    80005186:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80005188:	8526                	mv	a0,s1
    8000518a:	9d1fc0ef          	jal	80001b5a <proc_pagetable>
    8000518e:	8b2a                	mv	s6,a0
    80005190:	28050763          	beqz	a0,8000541e <kexec+0x32c>
    80005194:	f3d2                	sd	s4,480(sp)
    80005196:	efd6                	sd	s5,472(sp)
    80005198:	e7de                	sd	s7,456(sp)
    8000519a:	e3e2                	sd	s8,448(sp)
    8000519c:	ff66                	sd	s9,440(sp)
    8000519e:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    800051a0:	e8845783          	lhu	a5,-376(s0)
    800051a4:	14078063          	beqz	a5,800052e4 <kexec+0x1f2>
    800051a8:	f76e                	sd	s11,424(sp)
    800051aa:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800051ae:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    800051b0:	4d01                	li	s10,0
    if (ph.vaddr % PGSIZE != 0)
    800051b2:	6c85                	lui	s9,0x1
    800051b4:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    800051b8:	def43823          	sd	a5,-528(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    800051bc:	6a85                	lui	s5,0x1
    800051be:	a8b1                	j	8000521a <kexec+0x128>
      panic("loadseg: address should exist");
    800051c0:	00004517          	auipc	a0,0x4
    800051c4:	40850513          	addi	a0,a0,1032 # 800095c8 <etext+0x5c8>
    800051c8:	e8efb0ef          	jal	80000856 <panic>
    if (sz - i < PGSIZE)
    800051cc:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    800051ce:	874a                	mv	a4,s2
    800051d0:	009b86bb          	addw	a3,s7,s1
    800051d4:	4581                	li	a1,0
    800051d6:	854e                	mv	a0,s3
    800051d8:	b83fe0ef          	jal	80003d5a <readi>
    800051dc:	24a91563          	bne	s2,a0,80005426 <kexec+0x334>
  for (i = 0; i < sz; i += PGSIZE) {
    800051e0:	009a84bb          	addw	s1,s5,s1
    800051e4:	0344f263          	bgeu	s1,s4,80005208 <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    800051e8:	02049593          	slli	a1,s1,0x20
    800051ec:	9181                	srli	a1,a1,0x20
    800051ee:	95e2                	add	a1,a1,s8
    800051f0:	855a                	mv	a0,s6
    800051f2:	f29fb0ef          	jal	8000111a <walkaddr>
    800051f6:	862a                	mv	a2,a0
    if (pa == 0)
    800051f8:	d561                	beqz	a0,800051c0 <kexec+0xce>
    if (sz - i < PGSIZE)
    800051fa:	409a07bb          	subw	a5,s4,s1
    800051fe:	893e                	mv	s2,a5
    80005200:	fcfcf6e3          	bgeu	s9,a5,800051cc <kexec+0xda>
    80005204:	8956                	mv	s2,s5
    80005206:	b7d9                	j	800051cc <kexec+0xda>
    sz = sz1;
    80005208:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    8000520c:	2d05                	addiw	s10,s10,1
    8000520e:	038d869b          	addiw	a3,s11,56
    80005212:	e8845783          	lhu	a5,-376(s0)
    80005216:	06fd5f63          	bge	s10,a5,80005294 <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    8000521a:	8db6                	mv	s11,a3
    8000521c:	03800713          	li	a4,56
    80005220:	e1840613          	addi	a2,s0,-488
    80005224:	4581                	li	a1,0
    80005226:	854e                	mv	a0,s3
    80005228:	b33fe0ef          	jal	80003d5a <readi>
    8000522c:	03800793          	li	a5,56
    80005230:	1ef51963          	bne	a0,a5,80005422 <kexec+0x330>
    if (ph.type != ELF_PROG_LOAD)
    80005234:	e1842783          	lw	a5,-488(s0)
    80005238:	4705                	li	a4,1
    8000523a:	fce799e3          	bne	a5,a4,8000520c <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    8000523e:	e4043483          	ld	s1,-448(s0)
    80005242:	e3843783          	ld	a5,-456(s0)
    80005246:	1ef4ee63          	bltu	s1,a5,80005442 <kexec+0x350>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    8000524a:	e2843783          	ld	a5,-472(s0)
    8000524e:	94be                	add	s1,s1,a5
    80005250:	1ef4ec63          	bltu	s1,a5,80005448 <kexec+0x356>
    if (ph.vaddr % PGSIZE != 0)
    80005254:	df043703          	ld	a4,-528(s0)
    80005258:	8ff9                	and	a5,a5,a4
    8000525a:	1e079a63          	bnez	a5,8000544e <kexec+0x35c>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    8000525e:	e1c42503          	lw	a0,-484(s0)
    80005262:	e71ff0ef          	jal	800050d2 <flags2perm>
    80005266:	86aa                	mv	a3,a0
    80005268:	8626                	mv	a2,s1
    8000526a:	85ca                	mv	a1,s2
    8000526c:	855a                	mv	a0,s6
    8000526e:	9a4fc0ef          	jal	80001412 <uvmalloc>
    80005272:	dea43c23          	sd	a0,-520(s0)
    80005276:	1c050f63          	beqz	a0,80005454 <kexec+0x362>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    8000527a:	e3842a03          	lw	s4,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    8000527e:	000a0863          	beqz	s4,8000528e <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80005282:	e2843c03          	ld	s8,-472(s0)
    80005286:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    8000528a:	4481                	li	s1,0
    8000528c:	bfb1                	j	800051e8 <kexec+0xf6>
    sz = sz1;
    8000528e:	df843903          	ld	s2,-520(s0)
    80005292:	bfad                	j	8000520c <kexec+0x11a>
    80005294:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80005296:	854e                	mv	a0,s3
    80005298:	93dfe0ef          	jal	80003bd4 <iunlockput>
  end_op();
    8000529c:	9f6ff0ef          	jal	80004492 <end_op>
  p = myproc();
    800052a0:	fb4fc0ef          	jal	80001a54 <myproc>
    800052a4:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    800052a6:	07853a83          	ld	s5,120(a0)
  sz = PGROUNDUP(sz);
    800052aa:	6c05                	lui	s8,0x1
    800052ac:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    800052ae:	9c4a                	add	s8,s8,s2
    800052b0:	77fd                	lui	a5,0xfffff
    800052b2:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    800052b6:	4691                	li	a3,4
    800052b8:	6609                	lui	a2,0x2
    800052ba:	9662                	add	a2,a2,s8
    800052bc:	85e2                	mv	a1,s8
    800052be:	855a                	mv	a0,s6
    800052c0:	952fc0ef          	jal	80001412 <uvmalloc>
    800052c4:	892a                	mv	s2,a0
    800052c6:	e10d                	bnez	a0,800052e8 <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    800052c8:	85e2                	mv	a1,s8
    800052ca:	855a                	mv	a0,s6
    800052cc:	913fc0ef          	jal	80001bde <proc_freepagetable>
  return -1;
    800052d0:	557d                	li	a0,-1
    800052d2:	79be                	ld	s3,488(sp)
    800052d4:	7a1e                	ld	s4,480(sp)
    800052d6:	6afe                	ld	s5,472(sp)
    800052d8:	6b5e                	ld	s6,464(sp)
    800052da:	6bbe                	ld	s7,456(sp)
    800052dc:	6c1e                	ld	s8,448(sp)
    800052de:	7cfa                	ld	s9,440(sp)
    800052e0:	7d5a                	ld	s10,432(sp)
    800052e2:	b569                	j	8000516c <kexec+0x7a>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800052e4:	4901                	li	s2,0
    800052e6:	bf45                	j	80005296 <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    800052e8:	75f9                	lui	a1,0xffffe
    800052ea:	95aa                	add	a1,a1,a0
    800052ec:	855a                	mv	a0,s6
    800052ee:	af6fc0ef          	jal	800015e4 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    800052f2:	80090a13          	addi	s4,s2,-2048
    800052f6:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    800052fa:	e0843783          	ld	a5,-504(s0)
    800052fe:	6388                	ld	a0,0(a5)
    80005300:	c555                	beqz	a0,800053ac <kexec+0x2ba>
  sp = sz;
    80005302:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80005304:	4481                	li	s1,0
    ustack[argc] = sp;
    80005306:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    8000530a:	c1dfb0ef          	jal	80000f26 <strlen>
    8000530e:	0015079b          	addiw	a5,a0,1
    80005312:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80005316:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    8000531a:	154c6063          	bltu	s8,s4,8000545a <kexec+0x368>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    8000531e:	e0843d03          	ld	s10,-504(s0)
    80005322:	000d3c83          	ld	s9,0(s10)
    80005326:	8566                	mv	a0,s9
    80005328:	bfffb0ef          	jal	80000f26 <strlen>
    8000532c:	0015071b          	addiw	a4,a0,1
    80005330:	86e6                	mv	a3,s9
    80005332:	8662                	mv	a2,s8
    80005334:	85ca                	mv	a1,s2
    80005336:	855a                	mv	a0,s6
    80005338:	b6efc0ef          	jal	800016a6 <copyout>
    8000533c:	12054163          	bltz	a0,8000545e <kexec+0x36c>
    ustack[argc] = sp;
    80005340:	00349793          	slli	a5,s1,0x3
    80005344:	97de                	add	a5,a5,s7
    80005346:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffc9ae8>
  for (argc = 0; argv[argc]; argc++) {
    8000534a:	0485                	addi	s1,s1,1
    8000534c:	008d0793          	addi	a5,s10,8
    80005350:	e0f43423          	sd	a5,-504(s0)
    80005354:	008d3503          	ld	a0,8(s10)
    80005358:	f94d                	bnez	a0,8000530a <kexec+0x218>
  ustack[argc] = 0;
    8000535a:	00349793          	slli	a5,s1,0x3
    8000535e:	fa078793          	addi	a5,a5,-96
    80005362:	ff040713          	addi	a4,s0,-16
    80005366:	97ba                	add	a5,a5,a4
    80005368:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    8000536c:	00349713          	slli	a4,s1,0x3
    80005370:	0721                	addi	a4,a4,8
    80005372:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    80005376:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    8000537a:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    8000537c:	f54be6e3          	bltu	s7,s4,800052c8 <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80005380:	e9040693          	addi	a3,s0,-368
    80005384:	865e                	mv	a2,s7
    80005386:	85ca                	mv	a1,s2
    80005388:	855a                	mv	a0,s6
    8000538a:	b1cfc0ef          	jal	800016a6 <copyout>
    8000538e:	f2054de3          	bltz	a0,800052c8 <kexec+0x1d6>
  p->trapframe->a1 = sp;
    80005392:	0889b783          	ld	a5,136(s3)
    80005396:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    8000539a:	e0043783          	ld	a5,-512(s0)
    8000539e:	0007c703          	lbu	a4,0(a5)
    800053a2:	c30d                	beqz	a4,800053c4 <kexec+0x2d2>
    800053a4:	0785                	addi	a5,a5,1
    if (*s == '/')
    800053a6:	02f00693          	li	a3,47
    800053aa:	a801                	j	800053ba <kexec+0x2c8>
  sp = sz;
    800053ac:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    800053ae:	4481                	li	s1,0
    800053b0:	b76d                	j	8000535a <kexec+0x268>
  for (last = s = path; *s; s++)
    800053b2:	0785                	addi	a5,a5,1
    800053b4:	fff7c703          	lbu	a4,-1(a5)
    800053b8:	c711                	beqz	a4,800053c4 <kexec+0x2d2>
    if (*s == '/')
    800053ba:	fed71ce3          	bne	a4,a3,800053b2 <kexec+0x2c0>
      last = s + 1;
    800053be:	e0f43023          	sd	a5,-512(s0)
    800053c2:	bfc5                	j	800053b2 <kexec+0x2c0>
  safestrcpy(p->name, last, sizeof(p->name));
    800053c4:	4641                	li	a2,16
    800053c6:	e0043583          	ld	a1,-512(s0)
    800053ca:	18898513          	addi	a0,s3,392
    800053ce:	b23fb0ef          	jal	80000ef0 <safestrcpy>
  oldpagetable = p->pagetable;
    800053d2:	0809b503          	ld	a0,128(s3)
  p->pagetable = pagetable;
    800053d6:	0969b023          	sd	s6,128(s3)
  p->sz = sz;
    800053da:	0729bc23          	sd	s2,120(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    800053de:	0889b783          	ld	a5,136(s3)
    800053e2:	e6843703          	ld	a4,-408(s0)
    800053e6:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    800053e8:	0889b783          	ld	a5,136(s3)
    800053ec:	0377b823          	sd	s7,48(a5)
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800053f0:	12000073          	sfence.vma
  __atomic_fetch_add(&tlb_vm_flushes, 1, __ATOMIC_RELAXED);
    800053f4:	00008797          	auipc	a5,0x8
    800053f8:	af478793          	addi	a5,a5,-1292 # 8000cee8 <tlb_vm_flushes>
    800053fc:	4705                	li	a4,1
    800053fe:	00e7b02f          	amoadd.d	zero,a4,(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80005402:	85d6                	mv	a1,s5
    80005404:	fdafc0ef          	jal	80001bde <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80005408:	0004851b          	sext.w	a0,s1
    8000540c:	79be                	ld	s3,488(sp)
    8000540e:	7a1e                	ld	s4,480(sp)
    80005410:	6afe                	ld	s5,472(sp)
    80005412:	6b5e                	ld	s6,464(sp)
    80005414:	6bbe                	ld	s7,456(sp)
    80005416:	6c1e                	ld	s8,448(sp)
    80005418:	7cfa                	ld	s9,440(sp)
    8000541a:	7d5a                	ld	s10,432(sp)
    8000541c:	bb81                	j	8000516c <kexec+0x7a>
    8000541e:	6b5e                	ld	s6,464(sp)
    80005420:	bb3d                	j	8000515e <kexec+0x6c>
    80005422:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    80005426:	df843583          	ld	a1,-520(s0)
    8000542a:	855a                	mv	a0,s6
    8000542c:	fb2fc0ef          	jal	80001bde <proc_freepagetable>
  if (ip) {
    80005430:	7a1e                	ld	s4,480(sp)
    80005432:	6afe                	ld	s5,472(sp)
    80005434:	6b5e                	ld	s6,464(sp)
    80005436:	6bbe                	ld	s7,456(sp)
    80005438:	6c1e                	ld	s8,448(sp)
    8000543a:	7cfa                	ld	s9,440(sp)
    8000543c:	7d5a                	ld	s10,432(sp)
    8000543e:	7dba                	ld	s11,424(sp)
    80005440:	bb39                	j	8000515e <kexec+0x6c>
    80005442:	df243c23          	sd	s2,-520(s0)
    80005446:	b7c5                	j	80005426 <kexec+0x334>
    80005448:	df243c23          	sd	s2,-520(s0)
    8000544c:	bfe9                	j	80005426 <kexec+0x334>
    8000544e:	df243c23          	sd	s2,-520(s0)
    80005452:	bfd1                	j	80005426 <kexec+0x334>
    80005454:	df243c23          	sd	s2,-520(s0)
    80005458:	b7f9                	j	80005426 <kexec+0x334>
  sz = sz1;
    8000545a:	8c4a                	mv	s8,s2
    8000545c:	b5b5                	j	800052c8 <kexec+0x1d6>
    8000545e:	8c4a                	mv	s8,s2
    80005460:	b5a5                	j	800052c8 <kexec+0x1d6>

0000000080005462 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005462:	7179                	addi	sp,sp,-48
    80005464:	f406                	sd	ra,40(sp)
    80005466:	f022                	sd	s0,32(sp)
    80005468:	ec26                	sd	s1,24(sp)
    8000546a:	e84a                	sd	s2,16(sp)
    8000546c:	1800                	addi	s0,sp,48
    8000546e:	892e                	mv	s2,a1
    80005470:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80005472:	fdc40593          	addi	a1,s0,-36
    80005476:	fcafd0ef          	jal	80002c40 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    8000547a:	fdc42703          	lw	a4,-36(s0)
    8000547e:	47bd                	li	a5,15
    80005480:	02e7ea63          	bltu	a5,a4,800054b4 <argfd+0x52>
    80005484:	dd0fc0ef          	jal	80001a54 <myproc>
    80005488:	fdc42703          	lw	a4,-36(s0)
    8000548c:	00371793          	slli	a5,a4,0x3
    80005490:	10078793          	addi	a5,a5,256
    80005494:	953e                	add	a0,a0,a5
    80005496:	611c                	ld	a5,0(a0)
    80005498:	c385                	beqz	a5,800054b8 <argfd+0x56>
    return -1;
  if (pfd)
    8000549a:	00090463          	beqz	s2,800054a2 <argfd+0x40>
    *pfd = fd;
    8000549e:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    800054a2:	4501                	li	a0,0
  if (pf)
    800054a4:	c091                	beqz	s1,800054a8 <argfd+0x46>
    *pf = f;
    800054a6:	e09c                	sd	a5,0(s1)
}
    800054a8:	70a2                	ld	ra,40(sp)
    800054aa:	7402                	ld	s0,32(sp)
    800054ac:	64e2                	ld	s1,24(sp)
    800054ae:	6942                	ld	s2,16(sp)
    800054b0:	6145                	addi	sp,sp,48
    800054b2:	8082                	ret
    return -1;
    800054b4:	557d                	li	a0,-1
    800054b6:	bfcd                	j	800054a8 <argfd+0x46>
    800054b8:	557d                	li	a0,-1
    800054ba:	b7fd                	j	800054a8 <argfd+0x46>

00000000800054bc <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800054bc:	1101                	addi	sp,sp,-32
    800054be:	ec06                	sd	ra,24(sp)
    800054c0:	e822                	sd	s0,16(sp)
    800054c2:	e426                	sd	s1,8(sp)
    800054c4:	1000                	addi	s0,sp,32
    800054c6:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    800054c8:	d8cfc0ef          	jal	80001a54 <myproc>
    800054cc:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    800054ce:	10050793          	addi	a5,a0,256
    800054d2:	4501                	li	a0,0
    800054d4:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    800054d6:	6398                	ld	a4,0(a5)
    800054d8:	cb19                	beqz	a4,800054ee <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    800054da:	2505                	addiw	a0,a0,1
    800054dc:	07a1                	addi	a5,a5,8
    800054de:	fed51ce3          	bne	a0,a3,800054d6 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    800054e2:	557d                	li	a0,-1
}
    800054e4:	60e2                	ld	ra,24(sp)
    800054e6:	6442                	ld	s0,16(sp)
    800054e8:	64a2                	ld	s1,8(sp)
    800054ea:	6105                	addi	sp,sp,32
    800054ec:	8082                	ret
      p->ofile[fd] = f;
    800054ee:	00351793          	slli	a5,a0,0x3
    800054f2:	10078793          	addi	a5,a5,256
    800054f6:	963e                	add	a2,a2,a5
    800054f8:	e204                	sd	s1,0(a2)
      return fd;
    800054fa:	b7ed                	j	800054e4 <fdalloc+0x28>

00000000800054fc <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    800054fc:	715d                	addi	sp,sp,-80
    800054fe:	e486                	sd	ra,72(sp)
    80005500:	e0a2                	sd	s0,64(sp)
    80005502:	fc26                	sd	s1,56(sp)
    80005504:	f84a                	sd	s2,48(sp)
    80005506:	f44e                	sd	s3,40(sp)
    80005508:	f052                	sd	s4,32(sp)
    8000550a:	ec56                	sd	s5,24(sp)
    8000550c:	0880                	addi	s0,sp,80
    8000550e:	89ae                	mv	s3,a1
    80005510:	8a32                	mv	s4,a2
    80005512:	8ab6                	mv	s5,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    80005514:	fb040593          	addi	a1,s0,-80
    80005518:	d23fe0ef          	jal	8000423a <nameiparent>
    8000551c:	84aa                	mv	s1,a0
    8000551e:	12050163          	beqz	a0,80005640 <create+0x144>
    return 0;

  ilock(dp);
    80005522:	bdefe0ef          	jal	80003900 <ilock>

  if (dp->nlink == 0) {
    80005526:	0aa49783          	lh	a5,170(s1)
    8000552a:	c7d9                	beqz	a5,800055b8 <create+0xbc>
    iunlockput(dp);
    return 0;
  }

  // MODULE 5: Check write permission on parent directory dp
  if (check_perm(dp, PERM_WRITE) < 0) {
    8000552c:	4589                	li	a1,2
    8000552e:	8526                	mv	a0,s1
    80005530:	cd4fe0ef          	jal	80003a04 <check_perm>
    80005534:	08054763          	bltz	a0,800055c2 <create+0xc6>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    80005538:	4785                	li	a5,1
    8000553a:	08f99e63          	bne	s3,a5,800055d6 <create+0xda>
    8000553e:	0aa49703          	lh	a4,170(s1)
    80005542:	67a1                	lui	a5,0x8
    80005544:	17fd                	addi	a5,a5,-1 # 7fff <_entry-0x7fff8001>
    80005546:	08f70363          	beq	a4,a5,800055cc <create+0xd0>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    8000554a:	4601                	li	a2,0
    8000554c:	fb040593          	addi	a1,s0,-80
    80005550:	8526                	mv	a0,s1
    80005552:	a1bfe0ef          	jal	80003f6c <dirlookup>
    80005556:	892a                	mv	s2,a0
    80005558:	14051463          	bnez	a0,800056a0 <create+0x1a4>
    }
    iunlockput(ip);
    return 0;
  }

  if ((ip = ialloc(dp->dev, type)) == 0) {
    8000555c:	85ce                	mv	a1,s3
    8000555e:	4088                	lw	a0,0(s1)
    80005560:	a1efe0ef          	jal	8000377e <ialloc>
    80005564:	892a                	mv	s2,a0
    80005566:	cd45                	beqz	a0,8000561e <create+0x122>
    iunlockput(dp);
    return 0;
  }

  ilock(ip);
    80005568:	b98fe0ef          	jal	80003900 <ilock>
  ip->major = major;
    8000556c:	0b491323          	sh	s4,166(s2)
  ip->minor = minor;
    80005570:	0b591423          	sh	s5,168(s2)
  ip->nlink = 1;
    80005574:	4785                	li	a5,1
    80005576:	0af91523          	sh	a5,170(s2)

  // MODULE 5: Initialize ownership and permissions
  struct proc *p = myproc();
    8000557a:	cdafc0ef          	jal	80001a54 <myproc>
  ip->uid = p ? p->uid : 0;
    8000557e:	4781                	li	a5,0
    80005580:	c119                	beqz	a0,80005586 <create+0x8a>
    80005582:	1d851783          	lh	a5,472(a0)
    80005586:	0af91823          	sh	a5,176(s2)
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    8000558a:	4785                	li	a5,1
    8000558c:	0af98c63          	beq	s3,a5,80005644 <create+0x148>
    80005590:	1a400793          	li	a5,420
    80005594:	0af91923          	sh	a5,178(s2)

  iupdate(ip);
    80005598:	854a                	mv	a0,s2
    8000559a:	aa0fe0ef          	jal	8000383a <iupdate>
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
      goto fail;
  }

  if (dirlink(dp, name, ip->inum) < 0)
    8000559e:	00492603          	lw	a2,4(s2)
    800055a2:	fb040593          	addi	a1,s0,-80
    800055a6:	8526                	mv	a0,s1
    800055a8:	bcffe0ef          	jal	80004176 <dirlink>
    800055ac:	06054d63          	bltz	a0,80005626 <create+0x12a>
    // now that success is guaranteed:
    dp->nlink++; // for ".."
    iupdate(dp);
  }

  iunlockput(dp);
    800055b0:	8526                	mv	a0,s1
    800055b2:	e22fe0ef          	jal	80003bd4 <iunlockput>

  return ip;
    800055b6:	a8fd                	j	800056b4 <create+0x1b8>
    iunlockput(dp);
    800055b8:	8526                	mv	a0,s1
    800055ba:	e1afe0ef          	jal	80003bd4 <iunlockput>
    return 0;
    800055be:	4901                	li	s2,0
    800055c0:	a8d5                	j	800056b4 <create+0x1b8>
    iunlockput(dp);
    800055c2:	8526                	mv	a0,s1
    800055c4:	e10fe0ef          	jal	80003bd4 <iunlockput>
    return 0;
    800055c8:	4901                	li	s2,0
    800055ca:	a0ed                	j	800056b4 <create+0x1b8>
    iunlockput(dp);
    800055cc:	8526                	mv	a0,s1
    800055ce:	e06fe0ef          	jal	80003bd4 <iunlockput>
    return 0;
    800055d2:	4901                	li	s2,0
    800055d4:	a0c5                	j	800056b4 <create+0x1b8>
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    800055d6:	4601                	li	a2,0
    800055d8:	fb040593          	addi	a1,s0,-80
    800055dc:	8526                	mv	a0,s1
    800055de:	98ffe0ef          	jal	80003f6c <dirlookup>
    800055e2:	892a                	mv	s2,a0
    800055e4:	dd25                	beqz	a0,8000555c <create+0x60>
    iunlockput(dp);
    800055e6:	8526                	mv	a0,s1
    800055e8:	decfe0ef          	jal	80003bd4 <iunlockput>
    ilock(ip);
    800055ec:	854a                	mv	a0,s2
    800055ee:	b12fe0ef          	jal	80003900 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE)) {
    800055f2:	4789                	li	a5,2
    800055f4:	0af99c63          	bne	s3,a5,800056ac <create+0x1b0>
    800055f8:	0a495783          	lhu	a5,164(s2)
    800055fc:	37f9                	addiw	a5,a5,-2
    800055fe:	17c2                	slli	a5,a5,0x30
    80005600:	93c1                	srli	a5,a5,0x30
    80005602:	4705                	li	a4,1
    80005604:	0af76463          	bltu	a4,a5,800056ac <create+0x1b0>
      if (check_perm(ip, PERM_WRITE) < 0) {
    80005608:	4589                	li	a1,2
    8000560a:	854a                	mv	a0,s2
    8000560c:	bf8fe0ef          	jal	80003a04 <check_perm>
    80005610:	0a055263          	bgez	a0,800056b4 <create+0x1b8>
        iunlockput(ip);
    80005614:	854a                	mv	a0,s2
    80005616:	dbefe0ef          	jal	80003bd4 <iunlockput>
        return 0;
    8000561a:	4901                	li	s2,0
    8000561c:	a861                	j	800056b4 <create+0x1b8>
    iunlockput(dp);
    8000561e:	8526                	mv	a0,s1
    80005620:	db4fe0ef          	jal	80003bd4 <iunlockput>
    return 0;
    80005624:	a841                	j	800056b4 <create+0x1b8>

fail:
  // something went wrong. de-allocate ip.
  ip->nlink = 0;
    80005626:	0a091523          	sh	zero,170(s2)
  iupdate(ip);
    8000562a:	854a                	mv	a0,s2
    8000562c:	a0efe0ef          	jal	8000383a <iupdate>
  iunlockput(ip);
    80005630:	854a                	mv	a0,s2
    80005632:	da2fe0ef          	jal	80003bd4 <iunlockput>
  iunlockput(dp);
    80005636:	8526                	mv	a0,s1
    80005638:	d9cfe0ef          	jal	80003bd4 <iunlockput>
  return 0;
    8000563c:	4901                	li	s2,0
    8000563e:	a89d                	j	800056b4 <create+0x1b8>
    return 0;
    80005640:	892a                	mv	s2,a0
    80005642:	a88d                	j	800056b4 <create+0x1b8>
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    80005644:	1ed00793          	li	a5,493
    80005648:	0af91923          	sh	a5,178(s2)
  iupdate(ip);
    8000564c:	854a                	mv	a0,s2
    8000564e:	9ecfe0ef          	jal	8000383a <iupdate>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80005652:	00492603          	lw	a2,4(s2)
    80005656:	00004597          	auipc	a1,0x4
    8000565a:	f9a58593          	addi	a1,a1,-102 # 800095f0 <etext+0x5f0>
    8000565e:	854a                	mv	a0,s2
    80005660:	b17fe0ef          	jal	80004176 <dirlink>
    80005664:	fc0541e3          	bltz	a0,80005626 <create+0x12a>
    80005668:	40d0                	lw	a2,4(s1)
    8000566a:	00004597          	auipc	a1,0x4
    8000566e:	f7e58593          	addi	a1,a1,-130 # 800095e8 <etext+0x5e8>
    80005672:	854a                	mv	a0,s2
    80005674:	b03fe0ef          	jal	80004176 <dirlink>
    80005678:	fa0547e3          	bltz	a0,80005626 <create+0x12a>
  if (dirlink(dp, name, ip->inum) < 0)
    8000567c:	00492603          	lw	a2,4(s2)
    80005680:	fb040593          	addi	a1,s0,-80
    80005684:	8526                	mv	a0,s1
    80005686:	af1fe0ef          	jal	80004176 <dirlink>
    8000568a:	f8054ee3          	bltz	a0,80005626 <create+0x12a>
    dp->nlink++; // for ".."
    8000568e:	0aa4d783          	lhu	a5,170(s1)
    80005692:	2785                	addiw	a5,a5,1
    80005694:	0af49523          	sh	a5,170(s1)
    iupdate(dp);
    80005698:	8526                	mv	a0,s1
    8000569a:	9a0fe0ef          	jal	8000383a <iupdate>
    8000569e:	bf09                	j	800055b0 <create+0xb4>
    iunlockput(dp);
    800056a0:	8526                	mv	a0,s1
    800056a2:	d32fe0ef          	jal	80003bd4 <iunlockput>
    ilock(ip);
    800056a6:	854a                	mv	a0,s2
    800056a8:	a58fe0ef          	jal	80003900 <ilock>
    iunlockput(ip);
    800056ac:	854a                	mv	a0,s2
    800056ae:	d26fe0ef          	jal	80003bd4 <iunlockput>
    return 0;
    800056b2:	4901                	li	s2,0
}
    800056b4:	854a                	mv	a0,s2
    800056b6:	60a6                	ld	ra,72(sp)
    800056b8:	6406                	ld	s0,64(sp)
    800056ba:	74e2                	ld	s1,56(sp)
    800056bc:	7942                	ld	s2,48(sp)
    800056be:	79a2                	ld	s3,40(sp)
    800056c0:	7a02                	ld	s4,32(sp)
    800056c2:	6ae2                	ld	s5,24(sp)
    800056c4:	6161                	addi	sp,sp,80
    800056c6:	8082                	ret

00000000800056c8 <sys_dup>:
{
    800056c8:	7179                	addi	sp,sp,-48
    800056ca:	f406                	sd	ra,40(sp)
    800056cc:	f022                	sd	s0,32(sp)
    800056ce:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    800056d0:	fd840613          	addi	a2,s0,-40
    800056d4:	4581                	li	a1,0
    800056d6:	4501                	li	a0,0
    800056d8:	d8bff0ef          	jal	80005462 <argfd>
    return -1;
    800056dc:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    800056de:	02054363          	bltz	a0,80005704 <sys_dup+0x3c>
    800056e2:	ec26                	sd	s1,24(sp)
    800056e4:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    800056e6:	fd843483          	ld	s1,-40(s0)
    800056ea:	8526                	mv	a0,s1
    800056ec:	dd1ff0ef          	jal	800054bc <fdalloc>
    800056f0:	892a                	mv	s2,a0
    return -1;
    800056f2:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    800056f4:	00054d63          	bltz	a0,8000570e <sys_dup+0x46>
  filedup(f);
    800056f8:	8526                	mv	a0,s1
    800056fa:	9faff0ef          	jal	800048f4 <filedup>
  return fd;
    800056fe:	87ca                	mv	a5,s2
    80005700:	64e2                	ld	s1,24(sp)
    80005702:	6942                	ld	s2,16(sp)
}
    80005704:	853e                	mv	a0,a5
    80005706:	70a2                	ld	ra,40(sp)
    80005708:	7402                	ld	s0,32(sp)
    8000570a:	6145                	addi	sp,sp,48
    8000570c:	8082                	ret
    8000570e:	64e2                	ld	s1,24(sp)
    80005710:	6942                	ld	s2,16(sp)
    80005712:	bfcd                	j	80005704 <sys_dup+0x3c>

0000000080005714 <sys_read>:
{
    80005714:	7179                	addi	sp,sp,-48
    80005716:	f406                	sd	ra,40(sp)
    80005718:	f022                	sd	s0,32(sp)
    8000571a:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000571c:	fd840593          	addi	a1,s0,-40
    80005720:	4505                	li	a0,1
    80005722:	d3afd0ef          	jal	80002c5c <argaddr>
  argint(2, &n);
    80005726:	fe440593          	addi	a1,s0,-28
    8000572a:	4509                	li	a0,2
    8000572c:	d14fd0ef          	jal	80002c40 <argint>
  if (argfd(0, 0, &f) < 0)
    80005730:	fe840613          	addi	a2,s0,-24
    80005734:	4581                	li	a1,0
    80005736:	4501                	li	a0,0
    80005738:	d2bff0ef          	jal	80005462 <argfd>
    8000573c:	87aa                	mv	a5,a0
    return -1;
    8000573e:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005740:	0007ca63          	bltz	a5,80005754 <sys_read+0x40>
  return fileread(f, p, n);
    80005744:	fe442603          	lw	a2,-28(s0)
    80005748:	fd843583          	ld	a1,-40(s0)
    8000574c:	fe843503          	ld	a0,-24(s0)
    80005750:	c10ff0ef          	jal	80004b60 <fileread>
}
    80005754:	70a2                	ld	ra,40(sp)
    80005756:	7402                	ld	s0,32(sp)
    80005758:	6145                	addi	sp,sp,48
    8000575a:	8082                	ret

000000008000575c <sys_write>:
{
    8000575c:	7179                	addi	sp,sp,-48
    8000575e:	f406                	sd	ra,40(sp)
    80005760:	f022                	sd	s0,32(sp)
    80005762:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005764:	fd840593          	addi	a1,s0,-40
    80005768:	4505                	li	a0,1
    8000576a:	cf2fd0ef          	jal	80002c5c <argaddr>
  argint(2, &n);
    8000576e:	fe440593          	addi	a1,s0,-28
    80005772:	4509                	li	a0,2
    80005774:	cccfd0ef          	jal	80002c40 <argint>
  if (argfd(0, 0, &f) < 0)
    80005778:	fe840613          	addi	a2,s0,-24
    8000577c:	4581                	li	a1,0
    8000577e:	4501                	li	a0,0
    80005780:	ce3ff0ef          	jal	80005462 <argfd>
    80005784:	87aa                	mv	a5,a0
    return -1;
    80005786:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005788:	0007ca63          	bltz	a5,8000579c <sys_write+0x40>
  return filewrite(f, p, n);
    8000578c:	fe442603          	lw	a2,-28(s0)
    80005790:	fd843583          	ld	a1,-40(s0)
    80005794:	fe843503          	ld	a0,-24(s0)
    80005798:	c96ff0ef          	jal	80004c2e <filewrite>
}
    8000579c:	70a2                	ld	ra,40(sp)
    8000579e:	7402                	ld	s0,32(sp)
    800057a0:	6145                	addi	sp,sp,48
    800057a2:	8082                	ret

00000000800057a4 <sys_close>:
{
    800057a4:	1101                	addi	sp,sp,-32
    800057a6:	ec06                	sd	ra,24(sp)
    800057a8:	e822                	sd	s0,16(sp)
    800057aa:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    800057ac:	fe040613          	addi	a2,s0,-32
    800057b0:	fec40593          	addi	a1,s0,-20
    800057b4:	4501                	li	a0,0
    800057b6:	cadff0ef          	jal	80005462 <argfd>
    return -1;
    800057ba:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    800057bc:	02054163          	bltz	a0,800057de <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    800057c0:	a94fc0ef          	jal	80001a54 <myproc>
    800057c4:	fec42783          	lw	a5,-20(s0)
    800057c8:	078e                	slli	a5,a5,0x3
    800057ca:	10078793          	addi	a5,a5,256
    800057ce:	953e                	add	a0,a0,a5
    800057d0:	00053023          	sd	zero,0(a0)
  fileclose(f);
    800057d4:	fe043503          	ld	a0,-32(s0)
    800057d8:	962ff0ef          	jal	8000493a <fileclose>
  return 0;
    800057dc:	4781                	li	a5,0
}
    800057de:	853e                	mv	a0,a5
    800057e0:	60e2                	ld	ra,24(sp)
    800057e2:	6442                	ld	s0,16(sp)
    800057e4:	6105                	addi	sp,sp,32
    800057e6:	8082                	ret

00000000800057e8 <sys_fstat>:
{
    800057e8:	1101                	addi	sp,sp,-32
    800057ea:	ec06                	sd	ra,24(sp)
    800057ec:	e822                	sd	s0,16(sp)
    800057ee:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    800057f0:	fe040593          	addi	a1,s0,-32
    800057f4:	4505                	li	a0,1
    800057f6:	c66fd0ef          	jal	80002c5c <argaddr>
  if (argfd(0, 0, &f) < 0)
    800057fa:	fe840613          	addi	a2,s0,-24
    800057fe:	4581                	li	a1,0
    80005800:	4501                	li	a0,0
    80005802:	c61ff0ef          	jal	80005462 <argfd>
    80005806:	87aa                	mv	a5,a0
    return -1;
    80005808:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000580a:	0007c863          	bltz	a5,8000581a <sys_fstat+0x32>
  return filestat(f, st);
    8000580e:	fe043583          	ld	a1,-32(s0)
    80005812:	fe843503          	ld	a0,-24(s0)
    80005816:	9e6ff0ef          	jal	800049fc <filestat>
}
    8000581a:	60e2                	ld	ra,24(sp)
    8000581c:	6442                	ld	s0,16(sp)
    8000581e:	6105                	addi	sp,sp,32
    80005820:	8082                	ret

0000000080005822 <sys_link>:
{
    80005822:	7169                	addi	sp,sp,-304
    80005824:	f606                	sd	ra,296(sp)
    80005826:	f222                	sd	s0,288(sp)
    80005828:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000582a:	08000613          	li	a2,128
    8000582e:	ed040593          	addi	a1,s0,-304
    80005832:	4501                	li	a0,0
    80005834:	c44fd0ef          	jal	80002c78 <argstr>
    return -1;
    80005838:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000583a:	10054163          	bltz	a0,8000593c <sys_link+0x11a>
    8000583e:	08000613          	li	a2,128
    80005842:	f5040593          	addi	a1,s0,-176
    80005846:	4505                	li	a0,1
    80005848:	c30fd0ef          	jal	80002c78 <argstr>
    return -1;
    8000584c:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000584e:	0e054763          	bltz	a0,8000593c <sys_link+0x11a>
    80005852:	ee26                	sd	s1,280(sp)
  begin_op();
    80005854:	bb3fe0ef          	jal	80004406 <begin_op>
  if ((ip = namei(old)) == 0) {
    80005858:	ed040513          	addi	a0,s0,-304
    8000585c:	9c5fe0ef          	jal	80004220 <namei>
    80005860:	84aa                	mv	s1,a0
    80005862:	cd35                	beqz	a0,800058de <sys_link+0xbc>
  ilock(ip);
    80005864:	89cfe0ef          	jal	80003900 <ilock>
  if (ip->type == T_DIR) {
    80005868:	0a449703          	lh	a4,164(s1)
    8000586c:	4785                	li	a5,1
    8000586e:	06f70d63          	beq	a4,a5,800058e8 <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    80005872:	0aa49783          	lh	a5,170(s1)
    80005876:	6721                	lui	a4,0x8
    80005878:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    8000587a:	06e78f63          	beq	a5,a4,800058f8 <sys_link+0xd6>
    8000587e:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005880:	2785                	addiw	a5,a5,1
    80005882:	0af49523          	sh	a5,170(s1)
  iupdate(ip);
    80005886:	8526                	mv	a0,s1
    80005888:	fb3fd0ef          	jal	8000383a <iupdate>
  iunlock(ip);
    8000588c:	8526                	mv	a0,s1
    8000588e:	936fe0ef          	jal	800039c4 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80005892:	fd040593          	addi	a1,s0,-48
    80005896:	f5040513          	addi	a0,s0,-176
    8000589a:	9a1fe0ef          	jal	8000423a <nameiparent>
    8000589e:	892a                	mv	s2,a0
    800058a0:	c93d                	beqz	a0,80005916 <sys_link+0xf4>
  ilock(dp);
    800058a2:	85efe0ef          	jal	80003900 <ilock>
  if (dp->nlink == 0) {
    800058a6:	0aa91783          	lh	a5,170(s2)
    800058aa:	cfb9                	beqz	a5,80005908 <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    800058ac:	854a                	mv	a0,s2
    800058ae:	00092703          	lw	a4,0(s2)
    800058b2:	409c                	lw	a5,0(s1)
    800058b4:	04f71e63          	bne	a4,a5,80005910 <sys_link+0xee>
    800058b8:	40d0                	lw	a2,4(s1)
    800058ba:	fd040593          	addi	a1,s0,-48
    800058be:	8b9fe0ef          	jal	80004176 <dirlink>
    800058c2:	04054763          	bltz	a0,80005910 <sys_link+0xee>
  iunlockput(dp);
    800058c6:	854a                	mv	a0,s2
    800058c8:	b0cfe0ef          	jal	80003bd4 <iunlockput>
  iput(ip);
    800058cc:	8526                	mv	a0,s1
    800058ce:	a32fe0ef          	jal	80003b00 <iput>
  end_op();
    800058d2:	bc1fe0ef          	jal	80004492 <end_op>
  return 0;
    800058d6:	4781                	li	a5,0
    800058d8:	64f2                	ld	s1,280(sp)
    800058da:	6952                	ld	s2,272(sp)
    800058dc:	a085                	j	8000593c <sys_link+0x11a>
    end_op();
    800058de:	bb5fe0ef          	jal	80004492 <end_op>
    return -1;
    800058e2:	57fd                	li	a5,-1
    800058e4:	64f2                	ld	s1,280(sp)
    800058e6:	a899                	j	8000593c <sys_link+0x11a>
    iunlockput(ip);
    800058e8:	8526                	mv	a0,s1
    800058ea:	aeafe0ef          	jal	80003bd4 <iunlockput>
    end_op();
    800058ee:	ba5fe0ef          	jal	80004492 <end_op>
    return -1;
    800058f2:	57fd                	li	a5,-1
    800058f4:	64f2                	ld	s1,280(sp)
    800058f6:	a099                	j	8000593c <sys_link+0x11a>
    iunlockput(ip);
    800058f8:	8526                	mv	a0,s1
    800058fa:	adafe0ef          	jal	80003bd4 <iunlockput>
    end_op();
    800058fe:	b95fe0ef          	jal	80004492 <end_op>
    return -1;
    80005902:	57fd                	li	a5,-1
    80005904:	64f2                	ld	s1,280(sp)
    80005906:	a81d                	j	8000593c <sys_link+0x11a>
    iunlockput(dp);
    80005908:	854a                	mv	a0,s2
    8000590a:	acafe0ef          	jal	80003bd4 <iunlockput>
    goto bad;
    8000590e:	a021                	j	80005916 <sys_link+0xf4>
    iunlockput(dp);
    80005910:	854a                	mv	a0,s2
    80005912:	ac2fe0ef          	jal	80003bd4 <iunlockput>
  ilock(ip);
    80005916:	8526                	mv	a0,s1
    80005918:	fe9fd0ef          	jal	80003900 <ilock>
  ip->nlink--;
    8000591c:	0aa4d783          	lhu	a5,170(s1)
    80005920:	37fd                	addiw	a5,a5,-1
    80005922:	0af49523          	sh	a5,170(s1)
  iupdate(ip);
    80005926:	8526                	mv	a0,s1
    80005928:	f13fd0ef          	jal	8000383a <iupdate>
  iunlockput(ip);
    8000592c:	8526                	mv	a0,s1
    8000592e:	aa6fe0ef          	jal	80003bd4 <iunlockput>
  end_op();
    80005932:	b61fe0ef          	jal	80004492 <end_op>
  return -1;
    80005936:	57fd                	li	a5,-1
    80005938:	64f2                	ld	s1,280(sp)
    8000593a:	6952                	ld	s2,272(sp)
}
    8000593c:	853e                	mv	a0,a5
    8000593e:	70b2                	ld	ra,296(sp)
    80005940:	7412                	ld	s0,288(sp)
    80005942:	6155                	addi	sp,sp,304
    80005944:	8082                	ret

0000000080005946 <sys_unlink>:
{
    80005946:	7151                	addi	sp,sp,-240
    80005948:	f586                	sd	ra,232(sp)
    8000594a:	f1a2                	sd	s0,224(sp)
    8000594c:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    8000594e:	08000613          	li	a2,128
    80005952:	f3040593          	addi	a1,s0,-208
    80005956:	4501                	li	a0,0
    80005958:	b20fd0ef          	jal	80002c78 <argstr>
    8000595c:	16054363          	bltz	a0,80005ac2 <sys_unlink+0x17c>
    80005960:	eda6                	sd	s1,216(sp)
  begin_op();
    80005962:	aa5fe0ef          	jal	80004406 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    80005966:	fb040593          	addi	a1,s0,-80
    8000596a:	f3040513          	addi	a0,s0,-208
    8000596e:	8cdfe0ef          	jal	8000423a <nameiparent>
    80005972:	84aa                	mv	s1,a0
    80005974:	c161                	beqz	a0,80005a34 <sys_unlink+0xee>
  ilock(dp);
    80005976:	f8bfd0ef          	jal	80003900 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    8000597a:	00004597          	auipc	a1,0x4
    8000597e:	c7658593          	addi	a1,a1,-906 # 800095f0 <etext+0x5f0>
    80005982:	fb040513          	addi	a0,s0,-80
    80005986:	dd0fe0ef          	jal	80003f56 <namecmp>
    8000598a:	12050163          	beqz	a0,80005aac <sys_unlink+0x166>
    8000598e:	00004597          	auipc	a1,0x4
    80005992:	c5a58593          	addi	a1,a1,-934 # 800095e8 <etext+0x5e8>
    80005996:	fb040513          	addi	a0,s0,-80
    8000599a:	dbcfe0ef          	jal	80003f56 <namecmp>
    8000599e:	10050763          	beqz	a0,80005aac <sys_unlink+0x166>
  if (check_perm(dp, PERM_WRITE) < 0)
    800059a2:	4589                	li	a1,2
    800059a4:	8526                	mv	a0,s1
    800059a6:	85efe0ef          	jal	80003a04 <check_perm>
    800059aa:	10054163          	bltz	a0,80005aac <sys_unlink+0x166>
    800059ae:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    800059b0:	f2c40613          	addi	a2,s0,-212
    800059b4:	fb040593          	addi	a1,s0,-80
    800059b8:	8526                	mv	a0,s1
    800059ba:	db2fe0ef          	jal	80003f6c <dirlookup>
    800059be:	892a                	mv	s2,a0
    800059c0:	0e050563          	beqz	a0,80005aaa <sys_unlink+0x164>
    800059c4:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800059c6:	f3bfd0ef          	jal	80003900 <ilock>
  if (ip->nlink < 1)
    800059ca:	0aa91783          	lh	a5,170(s2)
    800059ce:	06f05863          	blez	a5,80005a3e <sys_unlink+0xf8>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    800059d2:	0a491703          	lh	a4,164(s2)
    800059d6:	4785                	li	a5,1
    800059d8:	06f70963          	beq	a4,a5,80005a4a <sys_unlink+0x104>
  memset(&de, 0, sizeof(de));
    800059dc:	fc040993          	addi	s3,s0,-64
    800059e0:	4641                	li	a2,16
    800059e2:	4581                	li	a1,0
    800059e4:	854e                	mv	a0,s3
    800059e6:	bb6fb0ef          	jal	80000d9c <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800059ea:	4741                	li	a4,16
    800059ec:	f2c42683          	lw	a3,-212(s0)
    800059f0:	864e                	mv	a2,s3
    800059f2:	4581                	li	a1,0
    800059f4:	8526                	mv	a0,s1
    800059f6:	c58fe0ef          	jal	80003e4e <writei>
    800059fa:	47c1                	li	a5,16
    800059fc:	08f51863          	bne	a0,a5,80005a8c <sys_unlink+0x146>
  if (ip->type == T_DIR) {
    80005a00:	0a491703          	lh	a4,164(s2)
    80005a04:	4785                	li	a5,1
    80005a06:	08f70963          	beq	a4,a5,80005a98 <sys_unlink+0x152>
  iunlockput(dp);
    80005a0a:	8526                	mv	a0,s1
    80005a0c:	9c8fe0ef          	jal	80003bd4 <iunlockput>
  ip->nlink--;
    80005a10:	0aa95783          	lhu	a5,170(s2)
    80005a14:	37fd                	addiw	a5,a5,-1
    80005a16:	0af91523          	sh	a5,170(s2)
  iupdate(ip);
    80005a1a:	854a                	mv	a0,s2
    80005a1c:	e1ffd0ef          	jal	8000383a <iupdate>
  iunlockput(ip);
    80005a20:	854a                	mv	a0,s2
    80005a22:	9b2fe0ef          	jal	80003bd4 <iunlockput>
  end_op();
    80005a26:	a6dfe0ef          	jal	80004492 <end_op>
  return 0;
    80005a2a:	4501                	li	a0,0
    80005a2c:	64ee                	ld	s1,216(sp)
    80005a2e:	694e                	ld	s2,208(sp)
    80005a30:	69ae                	ld	s3,200(sp)
    80005a32:	a061                	j	80005aba <sys_unlink+0x174>
    end_op();
    80005a34:	a5ffe0ef          	jal	80004492 <end_op>
    return -1;
    80005a38:	557d                	li	a0,-1
    80005a3a:	64ee                	ld	s1,216(sp)
    80005a3c:	a8bd                	j	80005aba <sys_unlink+0x174>
    panic("unlink: nlink < 1");
    80005a3e:	00004517          	auipc	a0,0x4
    80005a42:	bba50513          	addi	a0,a0,-1094 # 800095f8 <etext+0x5f8>
    80005a46:	e11fa0ef          	jal	80000856 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005a4a:	0ac92703          	lw	a4,172(s2)
    80005a4e:	02000793          	li	a5,32
    80005a52:	f8e7f5e3          	bgeu	a5,a4,800059dc <sys_unlink+0x96>
    80005a56:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005a58:	4741                	li	a4,16
    80005a5a:	86ce                	mv	a3,s3
    80005a5c:	f1840613          	addi	a2,s0,-232
    80005a60:	4581                	li	a1,0
    80005a62:	854a                	mv	a0,s2
    80005a64:	af6fe0ef          	jal	80003d5a <readi>
    80005a68:	47c1                	li	a5,16
    80005a6a:	00f51b63          	bne	a0,a5,80005a80 <sys_unlink+0x13a>
    if (de.inum != 0)
    80005a6e:	f1845783          	lhu	a5,-232(s0)
    80005a72:	ebb1                	bnez	a5,80005ac6 <sys_unlink+0x180>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005a74:	29c1                	addiw	s3,s3,16
    80005a76:	0ac92783          	lw	a5,172(s2)
    80005a7a:	fcf9efe3          	bltu	s3,a5,80005a58 <sys_unlink+0x112>
    80005a7e:	bfb9                	j	800059dc <sys_unlink+0x96>
      panic("isdirempty: readi");
    80005a80:	00004517          	auipc	a0,0x4
    80005a84:	b9050513          	addi	a0,a0,-1136 # 80009610 <etext+0x610>
    80005a88:	dcffa0ef          	jal	80000856 <panic>
    panic("unlink: writei");
    80005a8c:	00004517          	auipc	a0,0x4
    80005a90:	b9c50513          	addi	a0,a0,-1124 # 80009628 <etext+0x628>
    80005a94:	dc3fa0ef          	jal	80000856 <panic>
    dp->nlink--;
    80005a98:	0aa4d783          	lhu	a5,170(s1)
    80005a9c:	37fd                	addiw	a5,a5,-1
    80005a9e:	0af49523          	sh	a5,170(s1)
    iupdate(dp);
    80005aa2:	8526                	mv	a0,s1
    80005aa4:	d97fd0ef          	jal	8000383a <iupdate>
    80005aa8:	b78d                	j	80005a0a <sys_unlink+0xc4>
    80005aaa:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005aac:	8526                	mv	a0,s1
    80005aae:	926fe0ef          	jal	80003bd4 <iunlockput>
  end_op();
    80005ab2:	9e1fe0ef          	jal	80004492 <end_op>
  return -1;
    80005ab6:	557d                	li	a0,-1
    80005ab8:	64ee                	ld	s1,216(sp)
}
    80005aba:	70ae                	ld	ra,232(sp)
    80005abc:	740e                	ld	s0,224(sp)
    80005abe:	616d                	addi	sp,sp,240
    80005ac0:	8082                	ret
    return -1;
    80005ac2:	557d                	li	a0,-1
    80005ac4:	bfdd                	j	80005aba <sys_unlink+0x174>
    iunlockput(ip);
    80005ac6:	854a                	mv	a0,s2
    80005ac8:	90cfe0ef          	jal	80003bd4 <iunlockput>
    goto bad;
    80005acc:	694e                	ld	s2,208(sp)
    80005ace:	69ae                	ld	s3,200(sp)
    80005ad0:	bff1                	j	80005aac <sys_unlink+0x166>

0000000080005ad2 <sys_open>:

uint64
sys_open(void)
{
    80005ad2:	7131                	addi	sp,sp,-192
    80005ad4:	fd06                	sd	ra,184(sp)
    80005ad6:	f922                	sd	s0,176(sp)
    80005ad8:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005ada:	f4c40593          	addi	a1,s0,-180
    80005ade:	4505                	li	a0,1
    80005ae0:	960fd0ef          	jal	80002c40 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005ae4:	08000613          	li	a2,128
    80005ae8:	f5040593          	addi	a1,s0,-176
    80005aec:	4501                	li	a0,0
    80005aee:	98afd0ef          	jal	80002c78 <argstr>
    80005af2:	87aa                	mv	a5,a0
    return -1;
    80005af4:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005af6:	0a07c563          	bltz	a5,80005ba0 <sys_open+0xce>
    80005afa:	f526                	sd	s1,168(sp)
    80005afc:	f14a                	sd	s2,160(sp)

  begin_op();
    80005afe:	909fe0ef          	jal	80004406 <begin_op>

  if (omode & O_CREATE) {
    80005b02:	f4c42903          	lw	s2,-180(s0)
    80005b06:	20097913          	andi	s2,s2,512
    80005b0a:	0a090563          	beqz	s2,80005bb4 <sys_open+0xe2>
    ip = create(path, T_FILE, 0, 0);
    80005b0e:	4681                	li	a3,0
    80005b10:	4601                	li	a2,0
    80005b12:	4589                	li	a1,2
    80005b14:	f5040513          	addi	a0,s0,-176
    80005b18:	9e5ff0ef          	jal	800054fc <create>
    80005b1c:	84aa                	mv	s1,a0
    if (ip == 0) {
    80005b1e:	c549                	beqz	a0,80005ba8 <sys_open+0xd6>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    80005b20:	0a449703          	lh	a4,164(s1)
    80005b24:	478d                	li	a5,3
    80005b26:	00f71763          	bne	a4,a5,80005b34 <sys_open+0x62>
    80005b2a:	0a64d703          	lhu	a4,166(s1)
    80005b2e:	47a5                	li	a5,9
    80005b30:	10e7e763          	bltu	a5,a4,80005c3e <sys_open+0x16c>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    80005b34:	d63fe0ef          	jal	80004896 <filealloc>
    80005b38:	892a                	mv	s2,a0
    80005b3a:	10050f63          	beqz	a0,80005c58 <sys_open+0x186>
    80005b3e:	ed4e                	sd	s3,152(sp)
    80005b40:	97dff0ef          	jal	800054bc <fdalloc>
    80005b44:	89aa                	mv	s3,a0
    80005b46:	10054563          	bltz	a0,80005c50 <sys_open+0x17e>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80005b4a:	0a449703          	lh	a4,164(s1)
    80005b4e:	478d                	li	a5,3
    80005b50:	10f70d63          	beq	a4,a5,80005c6a <sys_open+0x198>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005b54:	4789                	li	a5,2
    80005b56:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005b5a:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005b5e:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005b62:	f4c42783          	lw	a5,-180(s0)
    80005b66:	0017f713          	andi	a4,a5,1
    80005b6a:	00174713          	xori	a4,a4,1
    80005b6e:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005b72:	0037f713          	andi	a4,a5,3
    80005b76:	00e03733          	snez	a4,a4
    80005b7a:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    80005b7e:	4007f793          	andi	a5,a5,1024
    80005b82:	c791                	beqz	a5,80005b8e <sys_open+0xbc>
    80005b84:	0a449703          	lh	a4,164(s1)
    80005b88:	4789                	li	a5,2
    80005b8a:	0ef70763          	beq	a4,a5,80005c78 <sys_open+0x1a6>
    itrunc(ip);
  }

  iunlock(ip);
    80005b8e:	8526                	mv	a0,s1
    80005b90:	e35fd0ef          	jal	800039c4 <iunlock>
  end_op();
    80005b94:	8fffe0ef          	jal	80004492 <end_op>

  return fd;
    80005b98:	854e                	mv	a0,s3
    80005b9a:	74aa                	ld	s1,168(sp)
    80005b9c:	790a                	ld	s2,160(sp)
    80005b9e:	69ea                	ld	s3,152(sp)
}
    80005ba0:	70ea                	ld	ra,184(sp)
    80005ba2:	744a                	ld	s0,176(sp)
    80005ba4:	6129                	addi	sp,sp,192
    80005ba6:	8082                	ret
      end_op();
    80005ba8:	8ebfe0ef          	jal	80004492 <end_op>
      return -1;
    80005bac:	557d                	li	a0,-1
    80005bae:	74aa                	ld	s1,168(sp)
    80005bb0:	790a                	ld	s2,160(sp)
    80005bb2:	b7fd                	j	80005ba0 <sys_open+0xce>
    if ((ip = namei(path)) == 0) {
    80005bb4:	f5040513          	addi	a0,s0,-176
    80005bb8:	e68fe0ef          	jal	80004220 <namei>
    80005bbc:	84aa                	mv	s1,a0
    80005bbe:	c539                	beqz	a0,80005c0c <sys_open+0x13a>
    ilock(ip);
    80005bc0:	d41fd0ef          	jal	80003900 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005bc4:	0a449703          	lh	a4,164(s1)
    80005bc8:	4785                	li	a5,1
    80005bca:	04f70763          	beq	a4,a5,80005c18 <sys_open+0x146>
    if ((omode & 3) == O_RDONLY)
    80005bce:	f4c42783          	lw	a5,-180(s0)
    80005bd2:	0037f713          	andi	a4,a5,3
    80005bd6:	cf31                	beqz	a4,80005c32 <sys_open+0x160>
    else if ((omode & 3) == O_WRONLY)
    80005bd8:	4685                	li	a3,1
    80005bda:	04d70e63          	beq	a4,a3,80005c36 <sys_open+0x164>
    else if ((omode & 3) == O_RDWR)
    80005bde:	4689                	li	a3,2
    80005be0:	04d70d63          	beq	a4,a3,80005c3a <sys_open+0x168>
    if (omode & O_TRUNC)
    80005be4:	4007f793          	andi	a5,a5,1024
    80005be8:	c399                	beqz	a5,80005bee <sys_open+0x11c>
      mask |= PERM_WRITE;
    80005bea:	00296913          	ori	s2,s2,2
    if (check_perm(ip, mask) < 0) {
    80005bee:	85ca                	mv	a1,s2
    80005bf0:	8526                	mv	a0,s1
    80005bf2:	e13fd0ef          	jal	80003a04 <check_perm>
    80005bf6:	f20555e3          	bgez	a0,80005b20 <sys_open+0x4e>
      iunlockput(ip);
    80005bfa:	8526                	mv	a0,s1
    80005bfc:	fd9fd0ef          	jal	80003bd4 <iunlockput>
      end_op();
    80005c00:	893fe0ef          	jal	80004492 <end_op>
      return -1;
    80005c04:	557d                	li	a0,-1
    80005c06:	74aa                	ld	s1,168(sp)
    80005c08:	790a                	ld	s2,160(sp)
    80005c0a:	bf59                	j	80005ba0 <sys_open+0xce>
      end_op();
    80005c0c:	887fe0ef          	jal	80004492 <end_op>
      return -1;
    80005c10:	557d                	li	a0,-1
    80005c12:	74aa                	ld	s1,168(sp)
    80005c14:	790a                	ld	s2,160(sp)
    80005c16:	b769                	j	80005ba0 <sys_open+0xce>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005c18:	f4c42783          	lw	a5,-180(s0)
      mask |= PERM_READ;
    80005c1c:	4911                	li	s2,4
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005c1e:	dbe1                	beqz	a5,80005bee <sys_open+0x11c>
      iunlockput(ip);
    80005c20:	8526                	mv	a0,s1
    80005c22:	fb3fd0ef          	jal	80003bd4 <iunlockput>
      end_op();
    80005c26:	86dfe0ef          	jal	80004492 <end_op>
      return -1;
    80005c2a:	557d                	li	a0,-1
    80005c2c:	74aa                	ld	s1,168(sp)
    80005c2e:	790a                	ld	s2,160(sp)
    80005c30:	bf85                	j	80005ba0 <sys_open+0xce>
      mask |= PERM_READ;
    80005c32:	4911                	li	s2,4
    80005c34:	bf45                	j	80005be4 <sys_open+0x112>
      mask |= PERM_WRITE;
    80005c36:	4909                	li	s2,2
    80005c38:	b775                	j	80005be4 <sys_open+0x112>
      mask |= (PERM_READ | PERM_WRITE);
    80005c3a:	4919                	li	s2,6
    80005c3c:	b765                	j	80005be4 <sys_open+0x112>
    iunlockput(ip);
    80005c3e:	8526                	mv	a0,s1
    80005c40:	f95fd0ef          	jal	80003bd4 <iunlockput>
    end_op();
    80005c44:	84ffe0ef          	jal	80004492 <end_op>
    return -1;
    80005c48:	557d                	li	a0,-1
    80005c4a:	74aa                	ld	s1,168(sp)
    80005c4c:	790a                	ld	s2,160(sp)
    80005c4e:	bf89                	j	80005ba0 <sys_open+0xce>
      fileclose(f);
    80005c50:	854a                	mv	a0,s2
    80005c52:	ce9fe0ef          	jal	8000493a <fileclose>
    80005c56:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80005c58:	8526                	mv	a0,s1
    80005c5a:	f7bfd0ef          	jal	80003bd4 <iunlockput>
    end_op();
    80005c5e:	835fe0ef          	jal	80004492 <end_op>
    return -1;
    80005c62:	557d                	li	a0,-1
    80005c64:	74aa                	ld	s1,168(sp)
    80005c66:	790a                	ld	s2,160(sp)
    80005c68:	bf25                	j	80005ba0 <sys_open+0xce>
    f->type = FD_DEVICE;
    80005c6a:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005c6e:	0a649783          	lh	a5,166(s1)
    80005c72:	02f91223          	sh	a5,36(s2)
    80005c76:	b5e5                	j	80005b5e <sys_open+0x8c>
    itrunc(ip);
    80005c78:	8526                	mv	a0,s1
    80005c7a:	df3fd0ef          	jal	80003a6c <itrunc>
    80005c7e:	bf01                	j	80005b8e <sys_open+0xbc>

0000000080005c80 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005c80:	7175                	addi	sp,sp,-144
    80005c82:	e506                	sd	ra,136(sp)
    80005c84:	e122                	sd	s0,128(sp)
    80005c86:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005c88:	f7efe0ef          	jal	80004406 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    80005c8c:	08000613          	li	a2,128
    80005c90:	f7040593          	addi	a1,s0,-144
    80005c94:	4501                	li	a0,0
    80005c96:	fe3fc0ef          	jal	80002c78 <argstr>
    80005c9a:	02054363          	bltz	a0,80005cc0 <sys_mkdir+0x40>
    80005c9e:	4681                	li	a3,0
    80005ca0:	4601                	li	a2,0
    80005ca2:	4585                	li	a1,1
    80005ca4:	f7040513          	addi	a0,s0,-144
    80005ca8:	855ff0ef          	jal	800054fc <create>
    80005cac:	c911                	beqz	a0,80005cc0 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005cae:	f27fd0ef          	jal	80003bd4 <iunlockput>
  end_op();
    80005cb2:	fe0fe0ef          	jal	80004492 <end_op>
  return 0;
    80005cb6:	4501                	li	a0,0
}
    80005cb8:	60aa                	ld	ra,136(sp)
    80005cba:	640a                	ld	s0,128(sp)
    80005cbc:	6149                	addi	sp,sp,144
    80005cbe:	8082                	ret
    end_op();
    80005cc0:	fd2fe0ef          	jal	80004492 <end_op>
    return -1;
    80005cc4:	557d                	li	a0,-1
    80005cc6:	bfcd                	j	80005cb8 <sys_mkdir+0x38>

0000000080005cc8 <sys_mknod>:

uint64
sys_mknod(void)
{
    80005cc8:	7135                	addi	sp,sp,-160
    80005cca:	ed06                	sd	ra,152(sp)
    80005ccc:	e922                	sd	s0,144(sp)
    80005cce:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005cd0:	f36fe0ef          	jal	80004406 <begin_op>
  argint(1, &major);
    80005cd4:	f6c40593          	addi	a1,s0,-148
    80005cd8:	4505                	li	a0,1
    80005cda:	f67fc0ef          	jal	80002c40 <argint>
  argint(2, &minor);
    80005cde:	f6840593          	addi	a1,s0,-152
    80005ce2:	4509                	li	a0,2
    80005ce4:	f5dfc0ef          	jal	80002c40 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005ce8:	08000613          	li	a2,128
    80005cec:	f7040593          	addi	a1,s0,-144
    80005cf0:	4501                	li	a0,0
    80005cf2:	f87fc0ef          	jal	80002c78 <argstr>
    80005cf6:	02054563          	bltz	a0,80005d20 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    80005cfa:	f6841683          	lh	a3,-152(s0)
    80005cfe:	f6c41603          	lh	a2,-148(s0)
    80005d02:	458d                	li	a1,3
    80005d04:	f7040513          	addi	a0,s0,-144
    80005d08:	ff4ff0ef          	jal	800054fc <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005d0c:	c911                	beqz	a0,80005d20 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005d0e:	ec7fd0ef          	jal	80003bd4 <iunlockput>
  end_op();
    80005d12:	f80fe0ef          	jal	80004492 <end_op>
  return 0;
    80005d16:	4501                	li	a0,0
}
    80005d18:	60ea                	ld	ra,152(sp)
    80005d1a:	644a                	ld	s0,144(sp)
    80005d1c:	610d                	addi	sp,sp,160
    80005d1e:	8082                	ret
    end_op();
    80005d20:	f72fe0ef          	jal	80004492 <end_op>
    return -1;
    80005d24:	557d                	li	a0,-1
    80005d26:	bfcd                	j	80005d18 <sys_mknod+0x50>

0000000080005d28 <sys_chdir>:

uint64
sys_chdir(void)
{
    80005d28:	7135                	addi	sp,sp,-160
    80005d2a:	ed06                	sd	ra,152(sp)
    80005d2c:	e922                	sd	s0,144(sp)
    80005d2e:	e14a                	sd	s2,128(sp)
    80005d30:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005d32:	d23fb0ef          	jal	80001a54 <myproc>
    80005d36:	892a                	mv	s2,a0

  begin_op();
    80005d38:	ecefe0ef          	jal	80004406 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    80005d3c:	08000613          	li	a2,128
    80005d40:	f6040593          	addi	a1,s0,-160
    80005d44:	4501                	li	a0,0
    80005d46:	f33fc0ef          	jal	80002c78 <argstr>
    80005d4a:	04054363          	bltz	a0,80005d90 <sys_chdir+0x68>
    80005d4e:	e526                	sd	s1,136(sp)
    80005d50:	f6040513          	addi	a0,s0,-160
    80005d54:	cccfe0ef          	jal	80004220 <namei>
    80005d58:	84aa                	mv	s1,a0
    80005d5a:	c915                	beqz	a0,80005d8e <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005d5c:	ba5fd0ef          	jal	80003900 <ilock>
  if (ip->type != T_DIR) {
    80005d60:	0a449703          	lh	a4,164(s1)
    80005d64:	4785                	li	a5,1
    80005d66:	02f71963          	bne	a4,a5,80005d98 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005d6a:	8526                	mv	a0,s1
    80005d6c:	c59fd0ef          	jal	800039c4 <iunlock>
  iput(p->cwd);
    80005d70:	18093503          	ld	a0,384(s2)
    80005d74:	d8dfd0ef          	jal	80003b00 <iput>
  end_op();
    80005d78:	f1afe0ef          	jal	80004492 <end_op>
  p->cwd = ip;
    80005d7c:	18993023          	sd	s1,384(s2)
  return 0;
    80005d80:	4501                	li	a0,0
    80005d82:	64aa                	ld	s1,136(sp)
}
    80005d84:	60ea                	ld	ra,152(sp)
    80005d86:	644a                	ld	s0,144(sp)
    80005d88:	690a                	ld	s2,128(sp)
    80005d8a:	610d                	addi	sp,sp,160
    80005d8c:	8082                	ret
    80005d8e:	64aa                	ld	s1,136(sp)
    end_op();
    80005d90:	f02fe0ef          	jal	80004492 <end_op>
    return -1;
    80005d94:	557d                	li	a0,-1
    80005d96:	b7fd                	j	80005d84 <sys_chdir+0x5c>
    iunlockput(ip);
    80005d98:	8526                	mv	a0,s1
    80005d9a:	e3bfd0ef          	jal	80003bd4 <iunlockput>
    end_op();
    80005d9e:	ef4fe0ef          	jal	80004492 <end_op>
    return -1;
    80005da2:	557d                	li	a0,-1
    80005da4:	64aa                	ld	s1,136(sp)
    80005da6:	bff9                	j	80005d84 <sys_chdir+0x5c>

0000000080005da8 <sys_exec>:

uint64
sys_exec(void)
{
    80005da8:	7105                	addi	sp,sp,-480
    80005daa:	ef86                	sd	ra,472(sp)
    80005dac:	eba2                	sd	s0,464(sp)
    80005dae:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005db0:	e2840593          	addi	a1,s0,-472
    80005db4:	4505                	li	a0,1
    80005db6:	ea7fc0ef          	jal	80002c5c <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    80005dba:	08000613          	li	a2,128
    80005dbe:	f3040593          	addi	a1,s0,-208
    80005dc2:	4501                	li	a0,0
    80005dc4:	eb5fc0ef          	jal	80002c78 <argstr>
    80005dc8:	87aa                	mv	a5,a0
    return -1;
    80005dca:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005dcc:	0e07c063          	bltz	a5,80005eac <sys_exec+0x104>
    80005dd0:	e7a6                	sd	s1,456(sp)
    80005dd2:	e3ca                	sd	s2,448(sp)
    80005dd4:	ff4e                	sd	s3,440(sp)
    80005dd6:	fb52                	sd	s4,432(sp)
    80005dd8:	f756                	sd	s5,424(sp)
    80005dda:	f35a                	sd	s6,416(sp)
    80005ddc:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005dde:	e3040a13          	addi	s4,s0,-464
    80005de2:	10000613          	li	a2,256
    80005de6:	4581                	li	a1,0
    80005de8:	8552                	mv	a0,s4
    80005dea:	fb3fa0ef          	jal	80000d9c <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    80005dee:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005df0:	89d2                	mv	s3,s4
    80005df2:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005df4:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005df8:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    80005dfa:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005dfe:	00391513          	slli	a0,s2,0x3
    80005e02:	85d6                	mv	a1,s5
    80005e04:	e2843783          	ld	a5,-472(s0)
    80005e08:	953e                	add	a0,a0,a5
    80005e0a:	dabfc0ef          	jal	80002bb4 <fetchaddr>
    80005e0e:	02054663          	bltz	a0,80005e3a <sys_exec+0x92>
    if (uarg == 0) {
    80005e12:	e2043783          	ld	a5,-480(s0)
    80005e16:	c7a1                	beqz	a5,80005e5e <sys_exec+0xb6>
    argv[i] = kalloc();
    80005e18:	d59fa0ef          	jal	80000b70 <kalloc>
    80005e1c:	85aa                	mv	a1,a0
    80005e1e:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    80005e22:	cd01                	beqz	a0,80005e3a <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005e24:	865a                	mv	a2,s6
    80005e26:	e2043503          	ld	a0,-480(s0)
    80005e2a:	dd5fc0ef          	jal	80002bfe <fetchstr>
    80005e2e:	00054663          	bltz	a0,80005e3a <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    80005e32:	0905                	addi	s2,s2,1
    80005e34:	09a1                	addi	s3,s3,8
    80005e36:	fd7914e3          	bne	s2,s7,80005dfe <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005e3a:	100a0a13          	addi	s4,s4,256
    80005e3e:	6088                	ld	a0,0(s1)
    80005e40:	cd31                	beqz	a0,80005e9c <sys_exec+0xf4>
    kfree(argv[i]);
    80005e42:	c47fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005e46:	04a1                	addi	s1,s1,8
    80005e48:	ff449be3          	bne	s1,s4,80005e3e <sys_exec+0x96>
  return -1;
    80005e4c:	557d                	li	a0,-1
    80005e4e:	64be                	ld	s1,456(sp)
    80005e50:	691e                	ld	s2,448(sp)
    80005e52:	79fa                	ld	s3,440(sp)
    80005e54:	7a5a                	ld	s4,432(sp)
    80005e56:	7aba                	ld	s5,424(sp)
    80005e58:	7b1a                	ld	s6,416(sp)
    80005e5a:	6bfa                	ld	s7,408(sp)
    80005e5c:	a881                	j	80005eac <sys_exec+0x104>
      argv[i] = 0;
    80005e5e:	0009079b          	sext.w	a5,s2
    80005e62:	e3040593          	addi	a1,s0,-464
    80005e66:	078e                	slli	a5,a5,0x3
    80005e68:	97ae                	add	a5,a5,a1
    80005e6a:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005e6e:	f3040513          	addi	a0,s0,-208
    80005e72:	a80ff0ef          	jal	800050f2 <kexec>
    80005e76:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005e78:	100a0a13          	addi	s4,s4,256
    80005e7c:	6088                	ld	a0,0(s1)
    80005e7e:	c511                	beqz	a0,80005e8a <sys_exec+0xe2>
    kfree(argv[i]);
    80005e80:	c09fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005e84:	04a1                	addi	s1,s1,8
    80005e86:	ff449be3          	bne	s1,s4,80005e7c <sys_exec+0xd4>
  return ret;
    80005e8a:	854a                	mv	a0,s2
    80005e8c:	64be                	ld	s1,456(sp)
    80005e8e:	691e                	ld	s2,448(sp)
    80005e90:	79fa                	ld	s3,440(sp)
    80005e92:	7a5a                	ld	s4,432(sp)
    80005e94:	7aba                	ld	s5,424(sp)
    80005e96:	7b1a                	ld	s6,416(sp)
    80005e98:	6bfa                	ld	s7,408(sp)
    80005e9a:	a809                	j	80005eac <sys_exec+0x104>
  return -1;
    80005e9c:	557d                	li	a0,-1
    80005e9e:	64be                	ld	s1,456(sp)
    80005ea0:	691e                	ld	s2,448(sp)
    80005ea2:	79fa                	ld	s3,440(sp)
    80005ea4:	7a5a                	ld	s4,432(sp)
    80005ea6:	7aba                	ld	s5,424(sp)
    80005ea8:	7b1a                	ld	s6,416(sp)
    80005eaa:	6bfa                	ld	s7,408(sp)
}
    80005eac:	60fe                	ld	ra,472(sp)
    80005eae:	645e                	ld	s0,464(sp)
    80005eb0:	613d                	addi	sp,sp,480
    80005eb2:	8082                	ret

0000000080005eb4 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005eb4:	7139                	addi	sp,sp,-64
    80005eb6:	fc06                	sd	ra,56(sp)
    80005eb8:	f822                	sd	s0,48(sp)
    80005eba:	f426                	sd	s1,40(sp)
    80005ebc:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005ebe:	b97fb0ef          	jal	80001a54 <myproc>
    80005ec2:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005ec4:	fd840593          	addi	a1,s0,-40
    80005ec8:	4501                	li	a0,0
    80005eca:	d93fc0ef          	jal	80002c5c <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005ece:	fc840593          	addi	a1,s0,-56
    80005ed2:	fd040513          	addi	a0,s0,-48
    80005ed6:	e97fe0ef          	jal	80004d6c <pipealloc>
    return -1;
    80005eda:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005edc:	0a054963          	bltz	a0,80005f8e <sys_pipe+0xda>
  fd0 = -1;
    80005ee0:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005ee4:	fd043503          	ld	a0,-48(s0)
    80005ee8:	dd4ff0ef          	jal	800054bc <fdalloc>
    80005eec:	fca42223          	sw	a0,-60(s0)
    80005ef0:	08054663          	bltz	a0,80005f7c <sys_pipe+0xc8>
    80005ef4:	fc843503          	ld	a0,-56(s0)
    80005ef8:	dc4ff0ef          	jal	800054bc <fdalloc>
    80005efc:	fca42023          	sw	a0,-64(s0)
    80005f00:	06054463          	bltz	a0,80005f68 <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005f04:	4711                	li	a4,4
    80005f06:	fc440693          	addi	a3,s0,-60
    80005f0a:	fd843603          	ld	a2,-40(s0)
    80005f0e:	7cac                	ld	a1,120(s1)
    80005f10:	60c8                	ld	a0,128(s1)
    80005f12:	f94fb0ef          	jal	800016a6 <copyout>
    80005f16:	00054f63          	bltz	a0,80005f34 <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80005f1a:	4711                	li	a4,4
    80005f1c:	fc040693          	addi	a3,s0,-64
    80005f20:	fd843603          	ld	a2,-40(s0)
    80005f24:	963a                	add	a2,a2,a4
    80005f26:	7cac                	ld	a1,120(s1)
    80005f28:	60c8                	ld	a0,128(s1)
    80005f2a:	f7cfb0ef          	jal	800016a6 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005f2e:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005f30:	04055f63          	bgez	a0,80005f8e <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    80005f34:	fc442783          	lw	a5,-60(s0)
    80005f38:	078e                	slli	a5,a5,0x3
    80005f3a:	10078793          	addi	a5,a5,256
    80005f3e:	97a6                	add	a5,a5,s1
    80005f40:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005f44:	fc042783          	lw	a5,-64(s0)
    80005f48:	078e                	slli	a5,a5,0x3
    80005f4a:	10078793          	addi	a5,a5,256
    80005f4e:	94be                	add	s1,s1,a5
    80005f50:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005f54:	fd043503          	ld	a0,-48(s0)
    80005f58:	9e3fe0ef          	jal	8000493a <fileclose>
    fileclose(wf);
    80005f5c:	fc843503          	ld	a0,-56(s0)
    80005f60:	9dbfe0ef          	jal	8000493a <fileclose>
    return -1;
    80005f64:	57fd                	li	a5,-1
    80005f66:	a025                	j	80005f8e <sys_pipe+0xda>
    if (fd0 >= 0)
    80005f68:	fc442783          	lw	a5,-60(s0)
    80005f6c:	0007c863          	bltz	a5,80005f7c <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80005f70:	078e                	slli	a5,a5,0x3
    80005f72:	10078793          	addi	a5,a5,256
    80005f76:	97a6                	add	a5,a5,s1
    80005f78:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005f7c:	fd043503          	ld	a0,-48(s0)
    80005f80:	9bbfe0ef          	jal	8000493a <fileclose>
    fileclose(wf);
    80005f84:	fc843503          	ld	a0,-56(s0)
    80005f88:	9b3fe0ef          	jal	8000493a <fileclose>
    return -1;
    80005f8c:	57fd                	li	a5,-1
}
    80005f8e:	853e                	mv	a0,a5
    80005f90:	70e2                	ld	ra,56(sp)
    80005f92:	7442                	ld	s0,48(sp)
    80005f94:	74a2                	ld	s1,40(sp)
    80005f96:	6121                	addi	sp,sp,64
    80005f98:	8082                	ret

0000000080005f9a <sys_fdinfo>:

/* MODULE 3: File Descriptor Info */
uint64
sys_fdinfo(void)
{
    80005f9a:	7179                	addi	sp,sp,-48
    80005f9c:	f406                	sd	ra,40(sp)
    80005f9e:	f022                	sd	s0,32(sp)
    80005fa0:	1800                	addi	s0,sp,48
  int fd;
  struct file *f;
  uint64 info_addr;

  argaddr(1, &info_addr);
    80005fa2:	fd840593          	addi	a1,s0,-40
    80005fa6:	4505                	li	a0,1
    80005fa8:	cb5fc0ef          	jal	80002c5c <argaddr>
  if (info_addr == 0 || info_addr >= MAXVA)
    80005fac:	fd843703          	ld	a4,-40(s0)
    80005fb0:	177d                	addi	a4,a4,-1
    80005fb2:	f80007b7          	lui	a5,0xf8000
    80005fb6:	83e9                	srli	a5,a5,0x1a
    return -1;
    80005fb8:	557d                	li	a0,-1
  if (info_addr == 0 || info_addr >= MAXVA)
    80005fba:	02e7e363          	bltu	a5,a4,80005fe0 <sys_fdinfo+0x46>

  if (argfd(0, &fd, &f) < 0)
    80005fbe:	fe040613          	addi	a2,s0,-32
    80005fc2:	fec40593          	addi	a1,s0,-20
    80005fc6:	4501                	li	a0,0
    80005fc8:	c9aff0ef          	jal	80005462 <argfd>
    80005fcc:	87aa                	mv	a5,a0
    return -1;
    80005fce:	557d                	li	a0,-1
  if (argfd(0, &fd, &f) < 0)
    80005fd0:	0007c863          	bltz	a5,80005fe0 <sys_fdinfo+0x46>

  return fileinfo(f, info_addr);
    80005fd4:	fd843583          	ld	a1,-40(s0)
    80005fd8:	fe043503          	ld	a0,-32(s0)
    80005fdc:	a91fe0ef          	jal	80004a6c <fileinfo>
}
    80005fe0:	70a2                	ld	ra,40(sp)
    80005fe2:	7402                	ld	s0,32(sp)
    80005fe4:	6145                	addi	sp,sp,48
    80005fe6:	8082                	ret

0000000080005fe8 <sys_chmod>:

/* MODULE 5: User IDs and File Permissions - chmod */
uint64
sys_chmod(void)
{
    80005fe8:	7171                	addi	sp,sp,-176
    80005fea:	f506                	sd	ra,168(sp)
    80005fec:	f122                	sd	s0,160(sp)
    80005fee:	e94a                	sd	s2,144(sp)
    80005ff0:	1900                	addi	s0,sp,176
  char path[MAXPATH];
  int mode;
  struct inode *ip;
  struct proc *p = myproc();
    80005ff2:	a63fb0ef          	jal	80001a54 <myproc>
    80005ff6:	892a                	mv	s2,a0

  if (argstr(0, path, MAXPATH) < 0)
    80005ff8:	08000613          	li	a2,128
    80005ffc:	f6040593          	addi	a1,s0,-160
    80006000:	4501                	li	a0,0
    80006002:	c77fc0ef          	jal	80002c78 <argstr>
    return -1;
    80006006:	57fd                	li	a5,-1
  if (argstr(0, path, MAXPATH) < 0)
    80006008:	04054963          	bltz	a0,8000605a <sys_chmod+0x72>
    8000600c:	ed26                	sd	s1,152(sp)
  argint(1, &mode);
    8000600e:	f5c40593          	addi	a1,s0,-164
    80006012:	4505                	li	a0,1
    80006014:	c2dfc0ef          	jal	80002c40 <argint>

  begin_op();
    80006018:	beefe0ef          	jal	80004406 <begin_op>
  if ((ip = namei(path)) == 0) {
    8000601c:	f6040513          	addi	a0,s0,-160
    80006020:	a00fe0ef          	jal	80004220 <namei>
    80006024:	84aa                	mv	s1,a0
    80006026:	c121                	beqz	a0,80006066 <sys_chmod+0x7e>
    end_op();
    return -1;
  }

  ilock(ip);
    80006028:	8d9fd0ef          	jal	80003900 <ilock>

  // Only the owner of the file or root (UID 0) may change its permissions
  if (p->uid != 0 && p->uid != ip->uid) {
    8000602c:	1d892783          	lw	a5,472(s2)
    80006030:	c789                	beqz	a5,8000603a <sys_chmod+0x52>
    80006032:	0b049703          	lh	a4,176(s1)
    80006036:	02f71d63          	bne	a4,a5,80006070 <sys_chmod+0x88>
    iunlockput(ip);
    end_op();
    return -1;
  }

  ip->mode = (mode & 0777);
    8000603a:	f5c42783          	lw	a5,-164(s0)
    8000603e:	1ff7f793          	andi	a5,a5,511
    80006042:	0af49923          	sh	a5,178(s1)
  iupdate(ip);
    80006046:	8526                	mv	a0,s1
    80006048:	ff2fd0ef          	jal	8000383a <iupdate>

  iunlockput(ip);
    8000604c:	8526                	mv	a0,s1
    8000604e:	b87fd0ef          	jal	80003bd4 <iunlockput>
  end_op();
    80006052:	c40fe0ef          	jal	80004492 <end_op>
  return 0;
    80006056:	4781                	li	a5,0
    80006058:	64ea                	ld	s1,152(sp)
}
    8000605a:	853e                	mv	a0,a5
    8000605c:	70aa                	ld	ra,168(sp)
    8000605e:	740a                	ld	s0,160(sp)
    80006060:	694a                	ld	s2,144(sp)
    80006062:	614d                	addi	sp,sp,176
    80006064:	8082                	ret
    end_op();
    80006066:	c2cfe0ef          	jal	80004492 <end_op>
    return -1;
    8000606a:	57fd                	li	a5,-1
    8000606c:	64ea                	ld	s1,152(sp)
    8000606e:	b7f5                	j	8000605a <sys_chmod+0x72>
    iunlockput(ip);
    80006070:	8526                	mv	a0,s1
    80006072:	b63fd0ef          	jal	80003bd4 <iunlockput>
    end_op();
    80006076:	c1cfe0ef          	jal	80004492 <end_op>
    return -1;
    8000607a:	57fd                	li	a5,-1
    8000607c:	64ea                	ld	s1,152(sp)
    8000607e:	bff1                	j	8000605a <sys_chmod+0x72>

0000000080006080 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80006080:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80006082:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80006084:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80006086:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80006088:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000608a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000608c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    8000608e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80006090:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80006092:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80006094:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80006096:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80006098:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000609a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000609c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    8000609e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    800060a0:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    800060a2:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    800060a4:	9dffc0ef          	jal	80002a82 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    800060a8:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    800060aa:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    800060ac:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    800060ae:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    800060b0:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    800060b2:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    800060b4:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    800060b6:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    800060b8:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    800060ba:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    800060bc:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    800060be:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    800060c0:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    800060c2:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    800060c4:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    800060c6:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    800060c8:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    800060ca:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    800060cc:	10200073          	sret
    800060d0:	0001                	nop
    800060d2:	00000013          	nop
    800060d6:	00000013          	nop
    800060da:	00000013          	nop

00000000800060de <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800060de:	1141                	addi	sp,sp,-16
    800060e0:	e406                	sd	ra,8(sp)
    800060e2:	e022                	sd	s0,0(sp)
    800060e4:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    800060e6:	0c000737          	lui	a4,0xc000
    800060ea:	4785                	li	a5,1
    800060ec:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    800060ee:	c35c                	sw	a5,4(a4)
}
    800060f0:	60a2                	ld	ra,8(sp)
    800060f2:	6402                	ld	s0,0(sp)
    800060f4:	0141                	addi	sp,sp,16
    800060f6:	8082                	ret

00000000800060f8 <plicinithart>:

void
plicinithart(void)
{
    800060f8:	1141                	addi	sp,sp,-16
    800060fa:	e406                	sd	ra,8(sp)
    800060fc:	e022                	sd	s0,0(sp)
    800060fe:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80006100:	921fb0ef          	jal	80001a20 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80006104:	0085179b          	slliw	a5,a0,0x8
    80006108:	0c002737          	lui	a4,0xc002
    8000610c:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80006110:	97ba                	add	a5,a5,a4
    80006112:	40200713          	li	a4,1026
    80006116:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80006118:	00d5151b          	slliw	a0,a0,0xd
    8000611c:	0c2017b7          	lui	a5,0xc201
    80006120:	953e                	add	a0,a0,a5
    80006122:	00052023          	sw	zero,0(a0)
}
    80006126:	60a2                	ld	ra,8(sp)
    80006128:	6402                	ld	s0,0(sp)
    8000612a:	0141                	addi	sp,sp,16
    8000612c:	8082                	ret

000000008000612e <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    8000612e:	1141                	addi	sp,sp,-16
    80006130:	e406                	sd	ra,8(sp)
    80006132:	e022                	sd	s0,0(sp)
    80006134:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80006136:	8ebfb0ef          	jal	80001a20 <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    8000613a:	00d5151b          	slliw	a0,a0,0xd
    8000613e:	0c2017b7          	lui	a5,0xc201
    80006142:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80006144:	953e                	add	a0,a0,a5
    80006146:	4108                	lw	a0,0(a0)
  return irq;
}
    80006148:	60a2                	ld	ra,8(sp)
    8000614a:	6402                	ld	s0,0(sp)
    8000614c:	0141                	addi	sp,sp,16
    8000614e:	8082                	ret

0000000080006150 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80006150:	1101                	addi	sp,sp,-32
    80006152:	ec06                	sd	ra,24(sp)
    80006154:	e822                	sd	s0,16(sp)
    80006156:	e426                	sd	s1,8(sp)
    80006158:	1000                	addi	s0,sp,32
    8000615a:	84aa                	mv	s1,a0
  int hart = cpuid();
    8000615c:	8c5fb0ef          	jal	80001a20 <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80006160:	00d5179b          	slliw	a5,a0,0xd
    80006164:	0c201737          	lui	a4,0xc201
    80006168:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    8000616a:	97ba                	add	a5,a5,a4
    8000616c:	c384                	sw	s1,0(a5)
}
    8000616e:	60e2                	ld	ra,24(sp)
    80006170:	6442                	ld	s0,16(sp)
    80006172:	64a2                	ld	s1,8(sp)
    80006174:	6105                	addi	sp,sp,32
    80006176:	8082                	ret

0000000080006178 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80006178:	1141                	addi	sp,sp,-16
    8000617a:	e406                	sd	ra,8(sp)
    8000617c:	e022                	sd	s0,0(sp)
    8000617e:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80006180:	479d                	li	a5,7
    80006182:	04a7ca63          	blt	a5,a0,800061d6 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80006186:	00024797          	auipc	a5,0x24
    8000618a:	db278793          	addi	a5,a5,-590 # 80029f38 <disk>
    8000618e:	97aa                	add	a5,a5,a0
    80006190:	0187c783          	lbu	a5,24(a5)
    80006194:	e7b9                	bnez	a5,800061e2 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80006196:	00451693          	slli	a3,a0,0x4
    8000619a:	00024797          	auipc	a5,0x24
    8000619e:	d9e78793          	addi	a5,a5,-610 # 80029f38 <disk>
    800061a2:	6398                	ld	a4,0(a5)
    800061a4:	9736                	add	a4,a4,a3
    800061a6:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    800061aa:	6398                	ld	a4,0(a5)
    800061ac:	9736                	add	a4,a4,a3
    800061ae:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    800061b2:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    800061b6:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    800061ba:	97aa                	add	a5,a5,a0
    800061bc:	4705                	li	a4,1
    800061be:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    800061c2:	00024517          	auipc	a0,0x24
    800061c6:	d8e50513          	addi	a0,a0,-626 # 80029f50 <disk+0x18>
    800061ca:	f6dfb0ef          	jal	80002136 <wakeup>
}
    800061ce:	60a2                	ld	ra,8(sp)
    800061d0:	6402                	ld	s0,0(sp)
    800061d2:	0141                	addi	sp,sp,16
    800061d4:	8082                	ret
    panic("free_desc 1");
    800061d6:	00003517          	auipc	a0,0x3
    800061da:	46250513          	addi	a0,a0,1122 # 80009638 <etext+0x638>
    800061de:	e78fa0ef          	jal	80000856 <panic>
    panic("free_desc 2");
    800061e2:	00003517          	auipc	a0,0x3
    800061e6:	46650513          	addi	a0,a0,1126 # 80009648 <etext+0x648>
    800061ea:	e6cfa0ef          	jal	80000856 <panic>

00000000800061ee <virtio_disk_init>:
{
    800061ee:	1101                	addi	sp,sp,-32
    800061f0:	ec06                	sd	ra,24(sp)
    800061f2:	e822                	sd	s0,16(sp)
    800061f4:	e426                	sd	s1,8(sp)
    800061f6:	e04a                	sd	s2,0(sp)
    800061f8:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800061fa:	00003597          	auipc	a1,0x3
    800061fe:	45e58593          	addi	a1,a1,1118 # 80009658 <etext+0x658>
    80006202:	00024517          	auipc	a0,0x24
    80006206:	e5e50513          	addi	a0,a0,-418 # 8002a060 <disk+0x128>
    8000620a:	9c1fa0ef          	jal	80000bca <initlock>
  memset(&disk.stats, 0, sizeof(disk.stats));
    8000620e:	03800613          	li	a2,56
    80006212:	4581                	li	a1,0
    80006214:	00024517          	auipc	a0,0x24
    80006218:	e9450513          	addi	a0,a0,-364 # 8002a0a8 <disk+0x170>
    8000621c:	b81fa0ef          	jal	80000d9c <memset>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80006220:	100017b7          	lui	a5,0x10001
    80006224:	4398                	lw	a4,0(a5)
    80006226:	2701                	sext.w	a4,a4
    80006228:	747277b7          	lui	a5,0x74727
    8000622c:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80006230:	14f71863          	bne	a4,a5,80006380 <virtio_disk_init+0x192>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80006234:	100017b7          	lui	a5,0x10001
    80006238:	43dc                	lw	a5,4(a5)
    8000623a:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    8000623c:	4709                	li	a4,2
    8000623e:	14e79163          	bne	a5,a4,80006380 <virtio_disk_init+0x192>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80006242:	100017b7          	lui	a5,0x10001
    80006246:	479c                	lw	a5,8(a5)
    80006248:	2781                	sext.w	a5,a5
    8000624a:	12e79b63          	bne	a5,a4,80006380 <virtio_disk_init+0x192>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    8000624e:	100017b7          	lui	a5,0x10001
    80006252:	47d8                	lw	a4,12(a5)
    80006254:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80006256:	554d47b7          	lui	a5,0x554d4
    8000625a:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    8000625e:	12f71163          	bne	a4,a5,80006380 <virtio_disk_init+0x192>
  *R(VIRTIO_MMIO_STATUS) = status;
    80006262:	100017b7          	lui	a5,0x10001
    80006266:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000626a:	4705                	li	a4,1
    8000626c:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000626e:	470d                	li	a4,3
    80006270:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80006272:	10001737          	lui	a4,0x10001
    80006276:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80006278:	c7ffe6b7          	lui	a3,0xc7ffe
    8000627c:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fc9047>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80006280:	8f75                	and	a4,a4,a3
    80006282:	100016b7          	lui	a3,0x10001
    80006286:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006288:	472d                	li	a4,11
    8000628a:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000628c:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80006290:	439c                	lw	a5,0(a5)
    80006292:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80006296:	8ba1                	andi	a5,a5,8
    80006298:	0e078a63          	beqz	a5,8000638c <virtio_disk_init+0x19e>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    8000629c:	100017b7          	lui	a5,0x10001
    800062a0:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    800062a4:	43fc                	lw	a5,68(a5)
    800062a6:	2781                	sext.w	a5,a5
    800062a8:	0e079863          	bnez	a5,80006398 <virtio_disk_init+0x1aa>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    800062ac:	100017b7          	lui	a5,0x10001
    800062b0:	5bdc                	lw	a5,52(a5)
    800062b2:	2781                	sext.w	a5,a5
  if (max == 0)
    800062b4:	0e078863          	beqz	a5,800063a4 <virtio_disk_init+0x1b6>
  if (max < NUM)
    800062b8:	471d                	li	a4,7
    800062ba:	0ef77b63          	bgeu	a4,a5,800063b0 <virtio_disk_init+0x1c2>
  disk.desc = kalloc();
    800062be:	8b3fa0ef          	jal	80000b70 <kalloc>
    800062c2:	00024497          	auipc	s1,0x24
    800062c6:	c7648493          	addi	s1,s1,-906 # 80029f38 <disk>
    800062ca:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    800062cc:	8a5fa0ef          	jal	80000b70 <kalloc>
    800062d0:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    800062d2:	89ffa0ef          	jal	80000b70 <kalloc>
    800062d6:	87aa                	mv	a5,a0
    800062d8:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    800062da:	6088                	ld	a0,0(s1)
    800062dc:	0e050063          	beqz	a0,800063bc <virtio_disk_init+0x1ce>
    800062e0:	00024717          	auipc	a4,0x24
    800062e4:	c6073703          	ld	a4,-928(a4) # 80029f40 <disk+0x8>
    800062e8:	cb71                	beqz	a4,800063bc <virtio_disk_init+0x1ce>
    800062ea:	cbe9                	beqz	a5,800063bc <virtio_disk_init+0x1ce>
  memset(disk.desc, 0, PGSIZE);
    800062ec:	6605                	lui	a2,0x1
    800062ee:	4581                	li	a1,0
    800062f0:	aadfa0ef          	jal	80000d9c <memset>
  memset(disk.avail, 0, PGSIZE);
    800062f4:	00024497          	auipc	s1,0x24
    800062f8:	c4448493          	addi	s1,s1,-956 # 80029f38 <disk>
    800062fc:	6605                	lui	a2,0x1
    800062fe:	4581                	li	a1,0
    80006300:	6488                	ld	a0,8(s1)
    80006302:	a9bfa0ef          	jal	80000d9c <memset>
  memset(disk.used, 0, PGSIZE);
    80006306:	6605                	lui	a2,0x1
    80006308:	4581                	li	a1,0
    8000630a:	6888                	ld	a0,16(s1)
    8000630c:	a91fa0ef          	jal	80000d9c <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80006310:	100017b7          	lui	a5,0x10001
    80006314:	4721                	li	a4,8
    80006316:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80006318:	4098                	lw	a4,0(s1)
    8000631a:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    8000631e:	40d8                	lw	a4,4(s1)
    80006320:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80006324:	649c                	ld	a5,8(s1)
    80006326:	0007869b          	sext.w	a3,a5
    8000632a:	10001737          	lui	a4,0x10001
    8000632e:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80006332:	9781                	srai	a5,a5,0x20
    80006334:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80006338:	689c                	ld	a5,16(s1)
    8000633a:	0007869b          	sext.w	a3,a5
    8000633e:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80006342:	9781                	srai	a5,a5,0x20
    80006344:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80006348:	4785                	li	a5,1
    8000634a:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    8000634c:	00f48c23          	sb	a5,24(s1)
    80006350:	00f48ca3          	sb	a5,25(s1)
    80006354:	00f48d23          	sb	a5,26(s1)
    80006358:	00f48da3          	sb	a5,27(s1)
    8000635c:	00f48e23          	sb	a5,28(s1)
    80006360:	00f48ea3          	sb	a5,29(s1)
    80006364:	00f48f23          	sb	a5,30(s1)
    80006368:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    8000636c:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80006370:	07272823          	sw	s2,112(a4)
}
    80006374:	60e2                	ld	ra,24(sp)
    80006376:	6442                	ld	s0,16(sp)
    80006378:	64a2                	ld	s1,8(sp)
    8000637a:	6902                	ld	s2,0(sp)
    8000637c:	6105                	addi	sp,sp,32
    8000637e:	8082                	ret
    panic("could not find virtio disk");
    80006380:	00003517          	auipc	a0,0x3
    80006384:	2e850513          	addi	a0,a0,744 # 80009668 <etext+0x668>
    80006388:	ccefa0ef          	jal	80000856 <panic>
    panic("virtio disk FEATURES_OK unset");
    8000638c:	00003517          	auipc	a0,0x3
    80006390:	2fc50513          	addi	a0,a0,764 # 80009688 <etext+0x688>
    80006394:	cc2fa0ef          	jal	80000856 <panic>
    panic("virtio disk should not be ready");
    80006398:	00003517          	auipc	a0,0x3
    8000639c:	31050513          	addi	a0,a0,784 # 800096a8 <etext+0x6a8>
    800063a0:	cb6fa0ef          	jal	80000856 <panic>
    panic("virtio disk has no queue 0");
    800063a4:	00003517          	auipc	a0,0x3
    800063a8:	32450513          	addi	a0,a0,804 # 800096c8 <etext+0x6c8>
    800063ac:	caafa0ef          	jal	80000856 <panic>
    panic("virtio disk max queue too short");
    800063b0:	00003517          	auipc	a0,0x3
    800063b4:	33850513          	addi	a0,a0,824 # 800096e8 <etext+0x6e8>
    800063b8:	c9efa0ef          	jal	80000856 <panic>
    panic("virtio disk kalloc");
    800063bc:	00003517          	auipc	a0,0x3
    800063c0:	34c50513          	addi	a0,a0,844 # 80009708 <etext+0x708>
    800063c4:	c92fa0ef          	jal	80000856 <panic>

00000000800063c8 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800063c8:	711d                	addi	sp,sp,-96
    800063ca:	ec86                	sd	ra,88(sp)
    800063cc:	e8a2                	sd	s0,80(sp)
    800063ce:	e4a6                	sd	s1,72(sp)
    800063d0:	e0ca                	sd	s2,64(sp)
    800063d2:	fc4e                	sd	s3,56(sp)
    800063d4:	f852                	sd	s4,48(sp)
    800063d6:	f456                	sd	s5,40(sp)
    800063d8:	f05a                	sd	s6,32(sp)
    800063da:	ec5e                	sd	s7,24(sp)
    800063dc:	e862                	sd	s8,16(sp)
    800063de:	1080                	addi	s0,sp,96
    800063e0:	89aa                	mv	s3,a0
    800063e2:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800063e4:	00c52b83          	lw	s7,12(a0)
    800063e8:	001b9b9b          	slliw	s7,s7,0x1
    800063ec:	1b82                	slli	s7,s7,0x20
    800063ee:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    800063f2:	00024517          	auipc	a0,0x24
    800063f6:	c6e50513          	addi	a0,a0,-914 # 8002a060 <disk+0x128>
    800063fa:	88ffa0ef          	jal	80000c88 <acquire>
  for (int i = 0; i < NUM; i++) {
    800063fe:	44a1                	li	s1,8
      disk.free[i] = 0;
    80006400:	00024a97          	auipc	s5,0x24
    80006404:	b38a8a93          	addi	s5,s5,-1224 # 80029f38 <disk>
  for (int i = 0; i < 3; i++) {
    80006408:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    8000640a:	5c7d                	li	s8,-1
    8000640c:	a8a5                	j	80006484 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    8000640e:	00fa8733          	add	a4,s5,a5
    80006412:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80006416:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80006418:	0207c563          	bltz	a5,80006442 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    8000641c:	2905                	addiw	s2,s2,1
    8000641e:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80006420:	09490b63          	beq	s2,s4,800064b6 <virtio_disk_rw+0xee>
    idx[i] = alloc_desc();
    80006424:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80006426:	00024717          	auipc	a4,0x24
    8000642a:	b1270713          	addi	a4,a4,-1262 # 80029f38 <disk>
    8000642e:	4781                	li	a5,0
    if (disk.free[i]) {
    80006430:	01874683          	lbu	a3,24(a4)
    80006434:	fee9                	bnez	a3,8000640e <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    80006436:	2785                	addiw	a5,a5,1
    80006438:	0705                	addi	a4,a4,1
    8000643a:	fe979be3          	bne	a5,s1,80006430 <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    8000643e:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80006442:	01205d63          	blez	s2,8000645c <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80006446:	fa042503          	lw	a0,-96(s0)
    8000644a:	d2fff0ef          	jal	80006178 <free_desc>
      for (int j = 0; j < i; j++)
    8000644e:	4785                	li	a5,1
    80006450:	0127d663          	bge	a5,s2,8000645c <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80006454:	fa442503          	lw	a0,-92(s0)
    80006458:	d21ff0ef          	jal	80006178 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    8000645c:	00024517          	auipc	a0,0x24
    80006460:	af450513          	addi	a0,a0,-1292 # 80029f50 <disk+0x18>
    80006464:	c67fb0ef          	jal	800020ca <sleep_prepare>
    release(&disk.vdisk_lock);
    80006468:	00024517          	auipc	a0,0x24
    8000646c:	bf850513          	addi	a0,a0,-1032 # 8002a060 <disk+0x128>
    80006470:	8e5fa0ef          	jal	80000d54 <release>
    sleep();
    80006474:	c93fb0ef          	jal	80002106 <sleep>
    acquire(&disk.vdisk_lock);
    80006478:	00024517          	auipc	a0,0x24
    8000647c:	be850513          	addi	a0,a0,-1048 # 8002a060 <disk+0x128>
    80006480:	809fa0ef          	jal	80000c88 <acquire>
  for (int i = 0; i < 3; i++) {
    80006484:	fa040613          	addi	a2,s0,-96
    80006488:	4901                	li	s2,0
    8000648a:	bf69                	j	80006424 <virtio_disk_rw+0x5c>
  if (write) {
    disk.stats.write_ops++;
    disk.stats.sectors_written += nsectors;
    disk.stats.bytes_written += BSIZE;
  } else {
    disk.stats.read_ops++;
    8000648c:	00024797          	auipc	a5,0x24
    80006490:	aac78793          	addi	a5,a5,-1364 # 80029f38 <disk>
    80006494:	1707b703          	ld	a4,368(a5)
    80006498:	0705                	addi	a4,a4,1
    8000649a:	16e7b823          	sd	a4,368(a5)
    disk.stats.sectors_read += nsectors;
    8000649e:	1807b703          	ld	a4,384(a5)
    800064a2:	0709                	addi	a4,a4,2
    800064a4:	18e7b023          	sd	a4,384(a5)
    disk.stats.bytes_read += BSIZE;
    800064a8:	1907b703          	ld	a4,400(a5)
    800064ac:	40070713          	addi	a4,a4,1024
    800064b0:	18e7b823          	sd	a4,400(a5)
    800064b4:	aaad                	j	8000662e <virtio_disk_rw+0x266>
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800064b6:	fa042503          	lw	a0,-96(s0)
    800064ba:	00451693          	slli	a3,a0,0x4
  if (write)
    800064be:	00024797          	auipc	a5,0x24
    800064c2:	a7a78793          	addi	a5,a5,-1414 # 80029f38 <disk>
    800064c6:	00451713          	slli	a4,a0,0x4
    800064ca:	0a070713          	addi	a4,a4,160
    800064ce:	973e                	add	a4,a4,a5
    800064d0:	01603633          	snez	a2,s6
    800064d4:	c710                	sw	a2,8(a4)
  buf0->reserved = 0;
    800064d6:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    800064da:	01773823          	sd	s7,16(a4)
  disk.desc[idx[0]].addr = (uint64)buf0;
    800064de:	6398                	ld	a4,0(a5)
    800064e0:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800064e2:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    800064e6:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    800064e8:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    800064ea:	6390                	ld	a2,0(a5)
    800064ec:	00d60833          	add	a6,a2,a3
    800064f0:	4741                	li	a4,16
    800064f2:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800064f6:	4585                	li	a1,1
    800064f8:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    800064fc:	fa442703          	lw	a4,-92(s0)
    80006500:	00e81723          	sh	a4,14(a6)
  disk.desc[idx[1]].addr = (uint64)b->data;
    80006504:	0712                	slli	a4,a4,0x4
    80006506:	963a                	add	a2,a2,a4
    80006508:	0b898813          	addi	a6,s3,184
    8000650c:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80006510:	0007b883          	ld	a7,0(a5)
    80006514:	9746                	add	a4,a4,a7
    80006516:	40000613          	li	a2,1024
    8000651a:	c710                	sw	a2,8(a4)
  if (write)
    8000651c:	001b3613          	seqz	a2,s6
    80006520:	0016161b          	slliw	a2,a2,0x1
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80006524:	8e4d                	or	a2,a2,a1
    80006526:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    8000652a:	fa842603          	lw	a2,-88(s0)
    8000652e:	00c71723          	sh	a2,14(a4)
  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80006532:	00451813          	slli	a6,a0,0x4
    80006536:	02080813          	addi	a6,a6,32
    8000653a:	983e                	add	a6,a6,a5
    8000653c:	577d                	li	a4,-1
    8000653e:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80006542:	0612                	slli	a2,a2,0x4
    80006544:	98b2                	add	a7,a7,a2
    80006546:	03068713          	addi	a4,a3,48
    8000654a:	973e                	add	a4,a4,a5
    8000654c:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80006550:	6398                	ld	a4,0(a5)
    80006552:	9732                	add	a4,a4,a2
    80006554:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80006556:	4689                	li	a3,2
    80006558:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    8000655c:	00071723          	sh	zero,14(a4)
  b->disk = 1;
    80006560:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80006564:	01383423          	sd	s3,8(a6)
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80006568:	6794                	ld	a3,8(a5)
    8000656a:	0026d703          	lhu	a4,2(a3)
    8000656e:	8b1d                	andi	a4,a4,7
    80006570:	0706                	slli	a4,a4,0x1
    80006572:	96ba                	add	a3,a3,a4
    80006574:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80006578:	0ff0000f          	fence
  disk.avail->idx += 1; // not % NUM ...
    8000657c:	6798                	ld	a4,8(a5)
    8000657e:	00275783          	lhu	a5,2(a4)
    80006582:	2785                	addiw	a5,a5,1
    80006584:	00f71123          	sh	a5,2(a4)
    80006588:	0ff0000f          	fence
  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    8000658c:	100017b7          	lui	a5,0x10001
    80006590:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>
  while (b->disk == 1) {
    80006594:	0049a783          	lw	a5,4(s3)
    release(&disk.vdisk_lock);
    80006598:	00024497          	auipc	s1,0x24
    8000659c:	ac848493          	addi	s1,s1,-1336 # 8002a060 <disk+0x128>
  while (b->disk == 1) {
    800065a0:	892e                	mv	s2,a1
    800065a2:	02b79163          	bne	a5,a1,800065c4 <virtio_disk_rw+0x1fc>
    sleep_prepare(b);
    800065a6:	854e                	mv	a0,s3
    800065a8:	b23fb0ef          	jal	800020ca <sleep_prepare>
    release(&disk.vdisk_lock);
    800065ac:	8526                	mv	a0,s1
    800065ae:	fa6fa0ef          	jal	80000d54 <release>
    sleep();
    800065b2:	b55fb0ef          	jal	80002106 <sleep>
    acquire(&disk.vdisk_lock);
    800065b6:	8526                	mv	a0,s1
    800065b8:	ed0fa0ef          	jal	80000c88 <acquire>
  while (b->disk == 1) {
    800065bc:	0049a783          	lw	a5,4(s3)
    800065c0:	ff2783e3          	beq	a5,s2,800065a6 <virtio_disk_rw+0x1de>
  disk.info[idx[0]].b = 0;
    800065c4:	fa042903          	lw	s2,-96(s0)
    800065c8:	00491713          	slli	a4,s2,0x4
    800065cc:	02070713          	addi	a4,a4,32
    800065d0:	00024797          	auipc	a5,0x24
    800065d4:	96878793          	addi	a5,a5,-1688 # 80029f38 <disk>
    800065d8:	97ba                	add	a5,a5,a4
    800065da:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    800065de:	00024997          	auipc	s3,0x24
    800065e2:	95a98993          	addi	s3,s3,-1702 # 80029f38 <disk>
    800065e6:	00491713          	slli	a4,s2,0x4
    800065ea:	0009b783          	ld	a5,0(s3)
    800065ee:	97ba                	add	a5,a5,a4
    800065f0:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    800065f4:	854a                	mv	a0,s2
    800065f6:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    800065fa:	b7fff0ef          	jal	80006178 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    800065fe:	8885                	andi	s1,s1,1
    80006600:	f0fd                	bnez	s1,800065e6 <virtio_disk_rw+0x21e>
  if (write) {
    80006602:	e80b05e3          	beqz	s6,8000648c <virtio_disk_rw+0xc4>
    disk.stats.write_ops++;
    80006606:	00024797          	auipc	a5,0x24
    8000660a:	93278793          	addi	a5,a5,-1742 # 80029f38 <disk>
    8000660e:	1787b703          	ld	a4,376(a5)
    80006612:	0705                	addi	a4,a4,1
    80006614:	16e7bc23          	sd	a4,376(a5)
    disk.stats.sectors_written += nsectors;
    80006618:	1887b703          	ld	a4,392(a5)
    8000661c:	0709                	addi	a4,a4,2
    8000661e:	18e7b423          	sd	a4,392(a5)
    disk.stats.bytes_written += BSIZE;
    80006622:	1987b703          	ld	a4,408(a5)
    80006626:	40070713          	addi	a4,a4,1024
    8000662a:	18e7bc23          	sd	a4,408(a5)
  }

  release(&disk.vdisk_lock);
    8000662e:	00024517          	auipc	a0,0x24
    80006632:	a3250513          	addi	a0,a0,-1486 # 8002a060 <disk+0x128>
    80006636:	f1efa0ef          	jal	80000d54 <release>
}
    8000663a:	60e6                	ld	ra,88(sp)
    8000663c:	6446                	ld	s0,80(sp)
    8000663e:	64a6                	ld	s1,72(sp)
    80006640:	6906                	ld	s2,64(sp)
    80006642:	79e2                	ld	s3,56(sp)
    80006644:	7a42                	ld	s4,48(sp)
    80006646:	7aa2                	ld	s5,40(sp)
    80006648:	7b02                	ld	s6,32(sp)
    8000664a:	6be2                	ld	s7,24(sp)
    8000664c:	6c42                	ld	s8,16(sp)
    8000664e:	6125                	addi	sp,sp,96
    80006650:	8082                	ret

0000000080006652 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006652:	1101                	addi	sp,sp,-32
    80006654:	ec06                	sd	ra,24(sp)
    80006656:	e822                	sd	s0,16(sp)
    80006658:	e426                	sd	s1,8(sp)
    8000665a:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    8000665c:	00024497          	auipc	s1,0x24
    80006660:	8dc48493          	addi	s1,s1,-1828 # 80029f38 <disk>
    80006664:	00024517          	auipc	a0,0x24
    80006668:	9fc50513          	addi	a0,a0,-1540 # 8002a060 <disk+0x128>
    8000666c:	e1cfa0ef          	jal	80000c88 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006670:	100017b7          	lui	a5,0x10001
    80006674:	53bc                	lw	a5,96(a5)
    80006676:	8b8d                	andi	a5,a5,3
    80006678:	10001737          	lui	a4,0x10001
    8000667c:	d37c                	sw	a5,100(a4)
    8000667e:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    80006682:	689c                	ld	a5,16(s1)
    80006684:	0204d703          	lhu	a4,32(s1)
    80006688:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    8000668c:	04f70863          	beq	a4,a5,800066dc <virtio_disk_intr+0x8a>
    80006690:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80006694:	6898                	ld	a4,16(s1)
    80006696:	0204d783          	lhu	a5,32(s1)
    8000669a:	8b9d                	andi	a5,a5,7
    8000669c:	078e                	slli	a5,a5,0x3
    8000669e:	97ba                	add	a5,a5,a4
    800066a0:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0) {
    800066a2:	00479713          	slli	a4,a5,0x4
    800066a6:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    800066aa:	9726                	add	a4,a4,s1
    800066ac:	01074703          	lbu	a4,16(a4)
    800066b0:	e329                	bnez	a4,800066f2 <virtio_disk_intr+0xa0>
      /* MODULE 7: Virtio Disk Statistics */
      disk.stats.io_errors++;
      panic("virtio_disk_intr status");
    }

    struct buf *b = disk.info[id].b;
    800066b2:	0792                	slli	a5,a5,0x4
    800066b4:	02078793          	addi	a5,a5,32
    800066b8:	97a6                	add	a5,a5,s1
    800066ba:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    800066bc:	00052223          	sw	zero,4(a0)
    wakeup(b);
    800066c0:	a77fb0ef          	jal	80002136 <wakeup>

    disk.used_idx += 1;
    800066c4:	0204d783          	lhu	a5,32(s1)
    800066c8:	2785                	addiw	a5,a5,1
    800066ca:	17c2                	slli	a5,a5,0x30
    800066cc:	93c1                	srli	a5,a5,0x30
    800066ce:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    800066d2:	6898                	ld	a4,16(s1)
    800066d4:	00275703          	lhu	a4,2(a4)
    800066d8:	faf71ce3          	bne	a4,a5,80006690 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    800066dc:	00024517          	auipc	a0,0x24
    800066e0:	98450513          	addi	a0,a0,-1660 # 8002a060 <disk+0x128>
    800066e4:	e70fa0ef          	jal	80000d54 <release>
}
    800066e8:	60e2                	ld	ra,24(sp)
    800066ea:	6442                	ld	s0,16(sp)
    800066ec:	64a2                	ld	s1,8(sp)
    800066ee:	6105                	addi	sp,sp,32
    800066f0:	8082                	ret
      disk.stats.io_errors++;
    800066f2:	00024717          	auipc	a4,0x24
    800066f6:	84670713          	addi	a4,a4,-1978 # 80029f38 <disk>
    800066fa:	1a073783          	ld	a5,416(a4)
    800066fe:	0785                	addi	a5,a5,1
    80006700:	1af73023          	sd	a5,416(a4)
      panic("virtio_disk_intr status");
    80006704:	00003517          	auipc	a0,0x3
    80006708:	01c50513          	addi	a0,a0,28 # 80009720 <etext+0x720>
    8000670c:	94afa0ef          	jal	80000856 <panic>

0000000080006710 <virtio_disk_stats>:

/* MODULE 7: Virtio Disk Statistics */
int
virtio_disk_stats(struct disk_stats *st)
{
  if (st == 0)
    80006710:	c525                	beqz	a0,80006778 <virtio_disk_stats+0x68>
{
    80006712:	1101                	addi	sp,sp,-32
    80006714:	ec06                	sd	ra,24(sp)
    80006716:	e822                	sd	s0,16(sp)
    80006718:	e426                	sd	s1,8(sp)
    8000671a:	e04a                	sd	s2,0(sp)
    8000671c:	1000                	addi	s0,sp,32
    8000671e:	84aa                	mv	s1,a0
    return -1;

  acquire(&disk.vdisk_lock);
    80006720:	00024917          	auipc	s2,0x24
    80006724:	81890913          	addi	s2,s2,-2024 # 80029f38 <disk>
    80006728:	00024517          	auipc	a0,0x24
    8000672c:	93850513          	addi	a0,a0,-1736 # 8002a060 <disk+0x128>
    80006730:	d58fa0ef          	jal	80000c88 <acquire>
  *st = disk.stats;
    80006734:	17093503          	ld	a0,368(s2)
    80006738:	17893583          	ld	a1,376(s2)
    8000673c:	18093603          	ld	a2,384(s2)
    80006740:	18893683          	ld	a3,392(s2)
    80006744:	19093703          	ld	a4,400(s2)
    80006748:	19893783          	ld	a5,408(s2)
    8000674c:	e088                	sd	a0,0(s1)
    8000674e:	e48c                	sd	a1,8(s1)
    80006750:	e890                	sd	a2,16(s1)
    80006752:	ec94                	sd	a3,24(s1)
    80006754:	f098                	sd	a4,32(s1)
    80006756:	f49c                	sd	a5,40(s1)
    80006758:	1a093783          	ld	a5,416(s2)
    8000675c:	f89c                	sd	a5,48(s1)
  release(&disk.vdisk_lock);
    8000675e:	00024517          	auipc	a0,0x24
    80006762:	90250513          	addi	a0,a0,-1790 # 8002a060 <disk+0x128>
    80006766:	deefa0ef          	jal	80000d54 <release>
  return 0;
    8000676a:	4501                	li	a0,0
}
    8000676c:	60e2                	ld	ra,24(sp)
    8000676e:	6442                	ld	s0,16(sp)
    80006770:	64a2                	ld	s1,8(sp)
    80006772:	6902                	ld	s2,0(sp)
    80006774:	6105                	addi	sp,sp,32
    80006776:	8082                	ret
    return -1;
    80006778:	557d                	li	a0,-1
}
    8000677a:	8082                	ret

000000008000677c <shminit>:
  struct shm_segment segments[NSHM];
} shmtab;

void
shminit(void)
{
    8000677c:	1141                	addi	sp,sp,-16
    8000677e:	e406                	sd	ra,8(sp)
    80006780:	e022                	sd	s0,0(sp)
    80006782:	0800                	addi	s0,sp,16
  initlock(&shmtab.lock, "shmtab");
    80006784:	00003597          	auipc	a1,0x3
    80006788:	fb458593          	addi	a1,a1,-76 # 80009738 <etext+0x738>
    8000678c:	00024517          	auipc	a0,0x24
    80006790:	95450513          	addi	a0,a0,-1708 # 8002a0e0 <shmtab>
    80006794:	c36fa0ef          	jal	80000bca <initlock>
  for (int i = 0; i < NSHM; i++) {
    80006798:	00024797          	auipc	a5,0x24
    8000679c:	99078793          	addi	a5,a5,-1648 # 8002a128 <shmtab+0x48>
    800067a0:	4701                	li	a4,0
    800067a2:	46c1                	li	a3,16
    shmtab.segments[i].valid = 0;
    800067a4:	0007a023          	sw	zero,0(a5)
    shmtab.segments[i].key = 0;
    800067a8:	0007a223          	sw	zero,4(a5)
    shmtab.segments[i].shmid = i;
    800067ac:	c798                	sw	a4,8(a5)
    shmtab.segments[i].size = 0;
    800067ae:	0007b823          	sd	zero,16(a5)
    shmtab.segments[i].frame = 0;
    800067b2:	0007bc23          	sd	zero,24(a5)
    shmtab.segments[i].refcount = 0;
    800067b6:	0207a023          	sw	zero,32(a5)
  for (int i = 0; i < NSHM; i++) {
    800067ba:	2705                	addiw	a4,a4,1
    800067bc:	02878793          	addi	a5,a5,40
    800067c0:	fed712e3          	bne	a4,a3,800067a4 <shminit+0x28>
  }
}
    800067c4:	60a2                	ld	ra,8(sp)
    800067c6:	6402                	ld	s0,0(sp)
    800067c8:	0141                	addi	sp,sp,16
    800067ca:	8082                	ret

00000000800067cc <kshmget>:

int
kshmget(int key, int size)
{
    800067cc:	7179                	addi	sp,sp,-48
    800067ce:	f406                	sd	ra,40(sp)
    800067d0:	f022                	sd	s0,32(sp)
    800067d2:	ec26                	sd	s1,24(sp)
    800067d4:	1800                	addi	s0,sp,48
  if (key <= 0 || size <= 0 || size > SHM_MAX_SIZE)
    800067d6:	fff5871b          	addiw	a4,a1,-1
    800067da:	6785                	lui	a5,0x1
    800067dc:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800067de:	10e7ea63          	bltu	a5,a4,800068f2 <kshmget+0x126>
    800067e2:	e84a                	sd	s2,16(sp)
    800067e4:	892a                	mv	s2,a0
    800067e6:	84ae                	mv	s1,a1
    800067e8:	10a05463          	blez	a0,800068f0 <kshmget+0x124>
    return -1;

  acquire(&shmtab.lock);
    800067ec:	00024517          	auipc	a0,0x24
    800067f0:	8f450513          	addi	a0,a0,-1804 # 8002a0e0 <shmtab>
    800067f4:	c94fa0ef          	jal	80000c88 <acquire>

  // Check if segment with key already exists
  for (int i = 0; i < NSHM; i++) {
    800067f8:	00024617          	auipc	a2,0x24
    800067fc:	93060613          	addi	a2,a2,-1744 # 8002a128 <shmtab+0x48>
  acquire(&shmtab.lock);
    80006800:	87b2                	mv	a5,a2
  for (int i = 0; i < NSHM; i++) {
    80006802:	4701                	li	a4,0
    80006804:	4841                	li	a6,16
    80006806:	a839                	j	80006824 <kshmget+0x58>
      if (size <= shmtab.segments[i].size) {
        int id = shmtab.segments[i].shmid;
        release(&shmtab.lock);
        return id;
      } else {
        release(&shmtab.lock);
    80006808:	00024517          	auipc	a0,0x24
    8000680c:	8d850513          	addi	a0,a0,-1832 # 8002a0e0 <shmtab>
    80006810:	d44fa0ef          	jal	80000d54 <release>
        return -1; // Requested size exceeds existing segment size
    80006814:	54fd                	li	s1,-1
    80006816:	6942                	ld	s2,16(sp)
    80006818:	a865                	j	800068d0 <kshmget+0x104>
  for (int i = 0; i < NSHM; i++) {
    8000681a:	2705                	addiw	a4,a4,1
    8000681c:	02878793          	addi	a5,a5,40
    80006820:	03070e63          	beq	a4,a6,8000685c <kshmget+0x90>
    if (shmtab.segments[i].valid && shmtab.segments[i].key == key) {
    80006824:	4394                	lw	a3,0(a5)
    80006826:	daf5                	beqz	a3,8000681a <kshmget+0x4e>
    80006828:	43d4                	lw	a3,4(a5)
    8000682a:	ff2698e3          	bne	a3,s2,8000681a <kshmget+0x4e>
      if (size <= shmtab.segments[i].size) {
    8000682e:	00271793          	slli	a5,a4,0x2
    80006832:	97ba                	add	a5,a5,a4
    80006834:	078e                	slli	a5,a5,0x3
    80006836:	00024697          	auipc	a3,0x24
    8000683a:	8aa68693          	addi	a3,a3,-1878 # 8002a0e0 <shmtab>
    8000683e:	97b6                	add	a5,a5,a3
    80006840:	6fbc                	ld	a5,88(a5)
    80006842:	fc97e3e3          	bltu	a5,s1,80006808 <kshmget+0x3c>
        int id = shmtab.segments[i].shmid;
    80006846:	00271793          	slli	a5,a4,0x2
    8000684a:	97ba                	add	a5,a5,a4
    8000684c:	078e                	slli	a5,a5,0x3
    8000684e:	97b6                	add	a5,a5,a3
    80006850:	4ba4                	lw	s1,80(a5)
        release(&shmtab.lock);
    80006852:	8536                	mv	a0,a3
    80006854:	d00fa0ef          	jal	80000d54 <release>
        return id;
    80006858:	6942                	ld	s2,16(sp)
    8000685a:	a89d                	j	800068d0 <kshmget+0x104>
    }
  }

  // Find a free slot
  int free_idx = -1;
  for (int i = 0; i < NSHM; i++) {
    8000685c:	4481                	li	s1,0
    8000685e:	4741                	li	a4,16
    if (!shmtab.segments[i].valid) {
    80006860:	421c                	lw	a5,0(a2)
    80006862:	cf99                	beqz	a5,80006880 <kshmget+0xb4>
  for (int i = 0; i < NSHM; i++) {
    80006864:	2485                	addiw	s1,s1,1
    80006866:	02860613          	addi	a2,a2,40
    8000686a:	fee49be3          	bne	s1,a4,80006860 <kshmget+0x94>
      break;
    }
  }

  if (free_idx == -1) {
    release(&shmtab.lock);
    8000686e:	00024517          	auipc	a0,0x24
    80006872:	87250513          	addi	a0,a0,-1934 # 8002a0e0 <shmtab>
    80006876:	cdefa0ef          	jal	80000d54 <release>
    return -1; // Shared memory table full
    8000687a:	54fd                	li	s1,-1
    8000687c:	6942                	ld	s2,16(sp)
    8000687e:	a889                	j	800068d0 <kshmget+0x104>
  if (free_idx == -1) {
    80006880:	57fd                	li	a5,-1
    80006882:	fef486e3          	beq	s1,a5,8000686e <kshmget+0xa2>
    80006886:	e44e                	sd	s3,8(sp)
  }

  // Allocate a physical page frame
  void *frame = kalloc();
    80006888:	ae8fa0ef          	jal	80000b70 <kalloc>
    8000688c:	89aa                	mv	s3,a0
  if (frame == 0) {
    8000688e:	c539                	beqz	a0,800068dc <kshmget+0x110>
    release(&shmtab.lock);
    return -1; // Out of physical memory
  }

  memset(frame, 0, PGSIZE);
    80006890:	6605                	lui	a2,0x1
    80006892:	4581                	li	a1,0
    80006894:	d08fa0ef          	jal	80000d9c <memset>

  shmtab.segments[free_idx].valid = 1;
    80006898:	00249713          	slli	a4,s1,0x2
    8000689c:	9726                	add	a4,a4,s1
    8000689e:	070e                	slli	a4,a4,0x3
    800068a0:	00024797          	auipc	a5,0x24
    800068a4:	84078793          	addi	a5,a5,-1984 # 8002a0e0 <shmtab>
    800068a8:	97ba                	add	a5,a5,a4
    800068aa:	4705                	li	a4,1
    800068ac:	c7b8                	sw	a4,72(a5)
  shmtab.segments[free_idx].key = key;
    800068ae:	0527a623          	sw	s2,76(a5)
  shmtab.segments[free_idx].shmid = free_idx;
    800068b2:	cba4                	sw	s1,80(a5)
  shmtab.segments[free_idx].size = PGSIZE;
    800068b4:	6705                	lui	a4,0x1
    800068b6:	efb8                	sd	a4,88(a5)
  shmtab.segments[free_idx].frame = frame;
    800068b8:	0737b023          	sd	s3,96(a5)
  shmtab.segments[free_idx].refcount = 0;
    800068bc:	0607a423          	sw	zero,104(a5)

  release(&shmtab.lock);
    800068c0:	00024517          	auipc	a0,0x24
    800068c4:	82050513          	addi	a0,a0,-2016 # 8002a0e0 <shmtab>
    800068c8:	c8cfa0ef          	jal	80000d54 <release>
  return free_idx;
    800068cc:	6942                	ld	s2,16(sp)
    800068ce:	69a2                	ld	s3,8(sp)
}
    800068d0:	8526                	mv	a0,s1
    800068d2:	70a2                	ld	ra,40(sp)
    800068d4:	7402                	ld	s0,32(sp)
    800068d6:	64e2                	ld	s1,24(sp)
    800068d8:	6145                	addi	sp,sp,48
    800068da:	8082                	ret
    release(&shmtab.lock);
    800068dc:	00024517          	auipc	a0,0x24
    800068e0:	80450513          	addi	a0,a0,-2044 # 8002a0e0 <shmtab>
    800068e4:	c70fa0ef          	jal	80000d54 <release>
    return -1; // Out of physical memory
    800068e8:	54fd                	li	s1,-1
    800068ea:	6942                	ld	s2,16(sp)
    800068ec:	69a2                	ld	s3,8(sp)
    800068ee:	b7cd                	j	800068d0 <kshmget+0x104>
    800068f0:	6942                	ld	s2,16(sp)
    return -1;
    800068f2:	54fd                	li	s1,-1
    800068f4:	bff1                	j	800068d0 <kshmget+0x104>

00000000800068f6 <kshmat>:

uint64
kshmat(int shmid)
{
    800068f6:	7179                	addi	sp,sp,-48
    800068f8:	f406                	sd	ra,40(sp)
    800068fa:	f022                	sd	s0,32(sp)
    800068fc:	e44e                	sd	s3,8(sp)
    800068fe:	1800                	addi	s0,sp,48
  if (shmid < 0 || shmid >= NSHM)
    80006900:	47bd                	li	a5,15
    return (uint64)-1;
    80006902:	59fd                	li	s3,-1
  if (shmid < 0 || shmid >= NSHM)
    80006904:	04a7eb63          	bltu	a5,a0,8000695a <kshmat+0x64>
    80006908:	ec26                	sd	s1,24(sp)
    8000690a:	e052                	sd	s4,0(sp)
    8000690c:	84aa                	mv	s1,a0

  struct proc *p = myproc();
    8000690e:	946fb0ef          	jal	80001a54 <myproc>
    80006912:	8a2a                	mv	s4,a0
  if (p == 0)
    80006914:	10050d63          	beqz	a0,80006a2e <kshmat+0x138>
    80006918:	19850793          	addi	a5,a0,408
    8000691c:	1d850693          	addi	a3,a0,472
    80006920:	a021                	j	80006928 <kshmat+0x32>
    return (uint64)-1;

  // Check if already attached in this process
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006922:	07c1                	addi	a5,a5,16
    80006924:	00d78c63          	beq	a5,a3,8000693c <kshmat+0x46>
    if (p->shm[i].shmid == shmid && p->shm[i].va != 0) {
    80006928:	4398                	lw	a4,0(a5)
    8000692a:	fe971ce3          	bne	a4,s1,80006922 <kshmat+0x2c>
    8000692e:	0087b983          	ld	s3,8(a5)
    80006932:	fe0988e3          	beqz	s3,80006922 <kshmat+0x2c>
    80006936:	64e2                	ld	s1,24(sp)
    80006938:	6a02                	ld	s4,0(sp)
    8000693a:	a005                	j	8000695a <kshmat+0x64>
    8000693c:	e84a                	sd	s2,16(sp)
    8000693e:	1a0a0793          	addi	a5,s4,416
    }
  }

  // Find a free slot in process attachments
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006942:	4901                	li	s2,0
    80006944:	4691                	li	a3,4
    if (p->shm[i].va == 0) {
    80006946:	6398                	ld	a4,0(a5)
    80006948:	cf19                	beqz	a4,80006966 <kshmat+0x70>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000694a:	2905                	addiw	s2,s2,1
    8000694c:	07c1                	addi	a5,a5,16
    8000694e:	fed91ce3          	bne	s2,a3,80006946 <kshmat+0x50>
      break;
    }
  }

  if (proc_slot == -1)
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    80006952:	59fd                	li	s3,-1
    80006954:	64e2                	ld	s1,24(sp)
    80006956:	6942                	ld	s2,16(sp)
    80006958:	6a02                	ld	s4,0(sp)

  release(&shmtab.lock);

  sfence_vma();
  return va;
}
    8000695a:	854e                	mv	a0,s3
    8000695c:	70a2                	ld	ra,40(sp)
    8000695e:	7402                	ld	s0,32(sp)
    80006960:	69a2                	ld	s3,8(sp)
    80006962:	6145                	addi	sp,sp,48
    80006964:	8082                	ret
  if (proc_slot == -1)
    80006966:	57fd                	li	a5,-1
    80006968:	0cf90763          	beq	s2,a5,80006a36 <kshmat+0x140>
  acquire(&shmtab.lock);
    8000696c:	00023517          	auipc	a0,0x23
    80006970:	77450513          	addi	a0,a0,1908 # 8002a0e0 <shmtab>
    80006974:	b14fa0ef          	jal	80000c88 <acquire>
  if (!shmtab.segments[shmid].valid || shmtab.segments[shmid].frame == 0) {
    80006978:	00249793          	slli	a5,s1,0x2
    8000697c:	97a6                	add	a5,a5,s1
    8000697e:	078e                	slli	a5,a5,0x3
    80006980:	00023717          	auipc	a4,0x23
    80006984:	76070713          	addi	a4,a4,1888 # 8002a0e0 <shmtab>
    80006988:	97ba                	add	a5,a5,a4
    8000698a:	47bc                	lw	a5,72(a5)
    8000698c:	cbbd                	beqz	a5,80006a02 <kshmat+0x10c>
    8000698e:	00249793          	slli	a5,s1,0x2
    80006992:	97a6                	add	a5,a5,s1
    80006994:	078e                	slli	a5,a5,0x3
    80006996:	97ba                	add	a5,a5,a4
    80006998:	73b4                	ld	a3,96(a5)
    8000699a:	c6a5                	beqz	a3,80006a02 <kshmat+0x10c>
  uint64 va = SHM_BASE + (uint64)proc_slot * PGSIZE;
    8000699c:	040009b7          	lui	s3,0x4000
    800069a0:	39e1                	addiw	s3,s3,-8 # 3fffff8 <_entry-0x7c000008>
    800069a2:	013909bb          	addw	s3,s2,s3
    800069a6:	09b2                	slli	s3,s3,0xc
  if (mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame,
    800069a8:	4759                	li	a4,22
    800069aa:	6605                	lui	a2,0x1
    800069ac:	85ce                	mv	a1,s3
    800069ae:	080a3503          	ld	a0,128(s4)
    800069b2:	fa2fa0ef          	jal	80001154 <mappages>
    800069b6:	e12d                	bnez	a0,80006a18 <kshmat+0x122>
  seg->refcount++;
    800069b8:	00249793          	slli	a5,s1,0x2
    800069bc:	97a6                	add	a5,a5,s1
    800069be:	078e                	slli	a5,a5,0x3
    800069c0:	00023717          	auipc	a4,0x23
    800069c4:	72070713          	addi	a4,a4,1824 # 8002a0e0 <shmtab>
    800069c8:	97ba                	add	a5,a5,a4
    800069ca:	57b8                	lw	a4,104(a5)
    800069cc:	2705                	addiw	a4,a4,1
    800069ce:	d7b8                	sw	a4,104(a5)
  p->shm[proc_slot].shmid = shmid;
    800069d0:	0912                	slli	s2,s2,0x4
    800069d2:	9a4a                	add	s4,s4,s2
    800069d4:	189a2c23          	sw	s1,408(s4)
  p->shm[proc_slot].va = va;
    800069d8:	1b3a3023          	sd	s3,416(s4)
  release(&shmtab.lock);
    800069dc:	00023517          	auipc	a0,0x23
    800069e0:	70450513          	addi	a0,a0,1796 # 8002a0e0 <shmtab>
    800069e4:	b70fa0ef          	jal	80000d54 <release>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800069e8:	12000073          	sfence.vma
  __atomic_fetch_add(&tlb_vm_flushes, 1, __ATOMIC_RELAXED);
    800069ec:	00006797          	auipc	a5,0x6
    800069f0:	4fc78793          	addi	a5,a5,1276 # 8000cee8 <tlb_vm_flushes>
    800069f4:	4705                	li	a4,1
    800069f6:	00e7b02f          	amoadd.d	zero,a4,(a5)
}
    800069fa:	64e2                	ld	s1,24(sp)
    800069fc:	6942                	ld	s2,16(sp)
    800069fe:	6a02                	ld	s4,0(sp)
    80006a00:	bfa9                	j	8000695a <kshmat+0x64>
    release(&shmtab.lock);
    80006a02:	00023517          	auipc	a0,0x23
    80006a06:	6de50513          	addi	a0,a0,1758 # 8002a0e0 <shmtab>
    80006a0a:	b4afa0ef          	jal	80000d54 <release>
    return (uint64)-1;
    80006a0e:	59fd                	li	s3,-1
    80006a10:	64e2                	ld	s1,24(sp)
    80006a12:	6942                	ld	s2,16(sp)
    80006a14:	6a02                	ld	s4,0(sp)
    80006a16:	b791                	j	8000695a <kshmat+0x64>
    release(&shmtab.lock);
    80006a18:	00023517          	auipc	a0,0x23
    80006a1c:	6c850513          	addi	a0,a0,1736 # 8002a0e0 <shmtab>
    80006a20:	b34fa0ef          	jal	80000d54 <release>
    return (uint64)-1;
    80006a24:	59fd                	li	s3,-1
    80006a26:	64e2                	ld	s1,24(sp)
    80006a28:	6942                	ld	s2,16(sp)
    80006a2a:	6a02                	ld	s4,0(sp)
    80006a2c:	b73d                	j	8000695a <kshmat+0x64>
    return (uint64)-1;
    80006a2e:	59fd                	li	s3,-1
    80006a30:	64e2                	ld	s1,24(sp)
    80006a32:	6a02                	ld	s4,0(sp)
    80006a34:	b71d                	j	8000695a <kshmat+0x64>
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    80006a36:	59fd                	li	s3,-1
    80006a38:	64e2                	ld	s1,24(sp)
    80006a3a:	6942                	ld	s2,16(sp)
    80006a3c:	6a02                	ld	s4,0(sp)
    80006a3e:	bf31                	j	8000695a <kshmat+0x64>

0000000080006a40 <kshmdt>:

int
kshmdt(uint64 va)
{
  if ((va % PGSIZE) != 0)
    80006a40:	03451793          	slli	a5,a0,0x34
    80006a44:	10079763          	bnez	a5,80006b52 <kshmdt+0x112>
{
    80006a48:	7179                	addi	sp,sp,-48
    80006a4a:	f406                	sd	ra,40(sp)
    80006a4c:	f022                	sd	s0,32(sp)
    80006a4e:	e84a                	sd	s2,16(sp)
    80006a50:	1800                	addi	s0,sp,48
    80006a52:	892a                	mv	s2,a0
    return -1; // Must be page aligned

  if (va < SHM_BASE || va >= SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)
    80006a54:	ff8007b7          	lui	a5,0xff800
    80006a58:	0785                	addi	a5,a5,1 # ffffffffff800001 <end+0xffffffff7f7caae9>
    80006a5a:	07be                	slli	a5,a5,0xf
    80006a5c:	97aa                	add	a5,a5,a0
    80006a5e:	6711                	lui	a4,0x4
    80006a60:	0ee7fb63          	bgeu	a5,a4,80006b56 <kshmdt+0x116>
    return -1; // Out of shared memory address range

  struct proc *p = myproc();
    80006a64:	ff1fa0ef          	jal	80001a54 <myproc>
    80006a68:	872a                	mv	a4,a0
  if (p == 0)
    80006a6a:	0e050863          	beqz	a0,80006b5a <kshmdt+0x11a>
    80006a6e:	1a050793          	addi	a5,a0,416
    return -1;

  // Find the attachment in process table
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006a72:	4501                	li	a0,0
    80006a74:	4611                	li	a2,4
    if (p->shm[i].va == va) {
    80006a76:	6394                	ld	a3,0(a5)
    80006a78:	01268863          	beq	a3,s2,80006a88 <kshmdt+0x48>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006a7c:	2505                	addiw	a0,a0,1
    80006a7e:	07c1                	addi	a5,a5,16
    80006a80:	fec51be3          	bne	a0,a2,80006a76 <kshmdt+0x36>
      break;
    }
  }

  if (proc_slot == -1)
    return -1; // Virtual address not attached
    80006a84:	557d                	li	a0,-1
    80006a86:	a071                	j	80006b12 <kshmdt+0xd2>
  if (proc_slot == -1)
    80006a88:	57fd                	li	a5,-1
    80006a8a:	08f50463          	beq	a0,a5,80006b12 <kshmdt+0xd2>
    80006a8e:	ec26                	sd	s1,24(sp)
    80006a90:	e44e                	sd	s3,8(sp)

  int shmid = p->shm[proc_slot].shmid;
    80006a92:	00451493          	slli	s1,a0,0x4
    80006a96:	94ba                	add	s1,s1,a4
    80006a98:	1984a983          	lw	s3,408(s1)
  if (shmid < 0 || shmid >= NSHM)
    80006a9c:	47bd                	li	a5,15
    80006a9e:	0d37e063          	bltu	a5,s3,80006b5e <kshmdt+0x11e>
    return -1;

  // Unmap the page from the process page table
  // Pass do_free = 0 so uvmunmap does NOT call kfree on the shared physical frame
  uvmunmap(p->pagetable, va, 1, 0);
    80006aa2:	4681                	li	a3,0
    80006aa4:	4605                	li	a2,1
    80006aa6:	85ca                	mv	a1,s2
    80006aa8:	6348                	ld	a0,128(a4)
    80006aaa:	889fa0ef          	jal	80001332 <uvmunmap>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80006aae:	12000073          	sfence.vma
  __atomic_fetch_add(&tlb_vm_flushes, 1, __ATOMIC_RELAXED);
    80006ab2:	00006797          	auipc	a5,0x6
    80006ab6:	43678793          	addi	a5,a5,1078 # 8000cee8 <tlb_vm_flushes>
    80006aba:	4705                	li	a4,1
    80006abc:	00e7b02f          	amoadd.d	zero,a4,(a5)
  sfence_vma();

  p->shm[proc_slot].shmid = -1;
    80006ac0:	57fd                	li	a5,-1
    80006ac2:	18f4ac23          	sw	a5,408(s1)
  p->shm[proc_slot].va = 0;
    80006ac6:	1a04b023          	sd	zero,416(s1)

  acquire(&shmtab.lock);
    80006aca:	00023517          	auipc	a0,0x23
    80006ace:	61650513          	addi	a0,a0,1558 # 8002a0e0 <shmtab>
    80006ad2:	9b6fa0ef          	jal	80000c88 <acquire>

  struct shm_segment *seg = &shmtab.segments[shmid];
  if (seg->valid) {
    80006ad6:	00299793          	slli	a5,s3,0x2
    80006ada:	97ce                	add	a5,a5,s3
    80006adc:	078e                	slli	a5,a5,0x3
    80006ade:	00023717          	auipc	a4,0x23
    80006ae2:	60270713          	addi	a4,a4,1538 # 8002a0e0 <shmtab>
    80006ae6:	97ba                	add	a5,a5,a4
    80006ae8:	47bc                	lw	a5,72(a5)
    80006aea:	cb99                	beqz	a5,80006b00 <kshmdt+0xc0>
    seg->refcount--;
    80006aec:	00299793          	slli	a5,s3,0x2
    80006af0:	97ce                	add	a5,a5,s3
    80006af2:	078e                	slli	a5,a5,0x3
    80006af4:	973e                	add	a4,a4,a5
    80006af6:	573c                	lw	a5,104(a4)
    80006af8:	37fd                	addiw	a5,a5,-1
    80006afa:	d73c                	sw	a5,104(a4)
    if (seg->refcount <= 0) {
    80006afc:	02f05063          	blez	a5,80006b1c <kshmdt+0xdc>
      if (frame)
        kfree(frame);
    }
  }

  release(&shmtab.lock);
    80006b00:	00023517          	auipc	a0,0x23
    80006b04:	5e050513          	addi	a0,a0,1504 # 8002a0e0 <shmtab>
    80006b08:	a4cfa0ef          	jal	80000d54 <release>
  return 0;
    80006b0c:	4501                	li	a0,0
    80006b0e:	64e2                	ld	s1,24(sp)
    80006b10:	69a2                	ld	s3,8(sp)
}
    80006b12:	70a2                	ld	ra,40(sp)
    80006b14:	7402                	ld	s0,32(sp)
    80006b16:	6942                	ld	s2,16(sp)
    80006b18:	6145                	addi	sp,sp,48
    80006b1a:	8082                	ret
      void *frame = seg->frame;
    80006b1c:	00023697          	auipc	a3,0x23
    80006b20:	5c468693          	addi	a3,a3,1476 # 8002a0e0 <shmtab>
    80006b24:	00299713          	slli	a4,s3,0x2
    80006b28:	013707b3          	add	a5,a4,s3
    80006b2c:	078e                	slli	a5,a5,0x3
    80006b2e:	97b6                	add	a5,a5,a3
    80006b30:	73a8                	ld	a0,96(a5)
      seg->valid = 0;
    80006b32:	0407a423          	sw	zero,72(a5)
      seg->key = 0;
    80006b36:	0407a623          	sw	zero,76(a5)
      seg->shmid = shmid;
    80006b3a:	0537a823          	sw	s3,80(a5)
      seg->size = 0;
    80006b3e:	0407bc23          	sd	zero,88(a5)
      seg->frame = 0;
    80006b42:	0607b023          	sd	zero,96(a5)
      seg->refcount = 0;
    80006b46:	0607a423          	sw	zero,104(a5)
      if (frame)
    80006b4a:	d95d                	beqz	a0,80006b00 <kshmdt+0xc0>
        kfree(frame);
    80006b4c:	f3df90ef          	jal	80000a88 <kfree>
    80006b50:	bf45                	j	80006b00 <kshmdt+0xc0>
    return -1; // Must be page aligned
    80006b52:	557d                	li	a0,-1
}
    80006b54:	8082                	ret
    return -1; // Out of shared memory address range
    80006b56:	557d                	li	a0,-1
    80006b58:	bf6d                	j	80006b12 <kshmdt+0xd2>
    return -1;
    80006b5a:	557d                	li	a0,-1
    80006b5c:	bf5d                	j	80006b12 <kshmdt+0xd2>
    return -1;
    80006b5e:	557d                	li	a0,-1
    80006b60:	64e2                	ld	s1,24(sp)
    80006b62:	69a2                	ld	s3,8(sp)
    80006b64:	b77d                	j	80006b12 <kshmdt+0xd2>

0000000080006b66 <kshm_exit>:

void
kshm_exit(struct proc *p)
{
  if (p == 0)
    80006b66:	0e050c63          	beqz	a0,80006c5e <kshm_exit+0xf8>
{
    80006b6a:	715d                	addi	sp,sp,-80
    80006b6c:	e486                	sd	ra,72(sp)
    80006b6e:	e0a2                	sd	s0,64(sp)
    80006b70:	fc26                	sd	s1,56(sp)
    80006b72:	f84a                	sd	s2,48(sp)
    80006b74:	f44e                	sd	s3,40(sp)
    80006b76:	f052                	sd	s4,32(sp)
    80006b78:	ec56                	sd	s5,24(sp)
    80006b7a:	e85a                	sd	s6,16(sp)
    80006b7c:	e45e                	sd	s7,8(sp)
    80006b7e:	e062                	sd	s8,0(sp)
    80006b80:	0880                	addi	s0,sp,80
    80006b82:	892a                	mv	s2,a0
    80006b84:	19850493          	addi	s1,a0,408
    80006b88:	1d850a93          	addi	s5,a0,472
      if (p->pagetable) {
        uvmunmap(p->pagetable, va, 1, 0);
        sfence_vma();
      }

      p->shm[i].shmid = -1;
    80006b8c:	5c7d                	li	s8,-1
      p->shm[i].va = 0;

      if (shmid >= 0 && shmid < NSHM) {
    80006b8e:	4bbd                	li	s7,15
        uvmunmap(p->pagetable, va, 1, 0);
    80006b90:	4b05                	li	s6,1
    80006b92:	a811                	j	80006ba6 <kshm_exit+0x40>
      p->shm[i].shmid = -1;
    80006b94:	0189a023          	sw	s8,0(s3)
      p->shm[i].va = 0;
    80006b98:	0009b423          	sd	zero,8(s3)
      if (shmid >= 0 && shmid < NSHM) {
    80006b9c:	034bfa63          	bgeu	s7,s4,80006bd0 <kshm_exit+0x6a>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006ba0:	04c1                	addi	s1,s1,16
    80006ba2:	0b548263          	beq	s1,s5,80006c46 <kshm_exit+0xe0>
    if (p->shm[i].va != 0) {
    80006ba6:	89a6                	mv	s3,s1
    80006ba8:	648c                	ld	a1,8(s1)
    80006baa:	d9fd                	beqz	a1,80006ba0 <kshm_exit+0x3a>
      int shmid = p->shm[i].shmid;
    80006bac:	0004aa03          	lw	s4,0(s1)
      if (p->pagetable) {
    80006bb0:	08093503          	ld	a0,128(s2)
    80006bb4:	d165                	beqz	a0,80006b94 <kshm_exit+0x2e>
        uvmunmap(p->pagetable, va, 1, 0);
    80006bb6:	4681                	li	a3,0
    80006bb8:	865a                	mv	a2,s6
    80006bba:	f78fa0ef          	jal	80001332 <uvmunmap>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80006bbe:	12000073          	sfence.vma
  __atomic_fetch_add(&tlb_vm_flushes, 1, __ATOMIC_RELAXED);
    80006bc2:	00006797          	auipc	a5,0x6
    80006bc6:	32678793          	addi	a5,a5,806 # 8000cee8 <tlb_vm_flushes>
    80006bca:	0167b02f          	amoadd.d	zero,s6,(a5)
}
    80006bce:	b7d9                	j	80006b94 <kshm_exit+0x2e>
        acquire(&shmtab.lock);
    80006bd0:	00023517          	auipc	a0,0x23
    80006bd4:	51050513          	addi	a0,a0,1296 # 8002a0e0 <shmtab>
    80006bd8:	8b0fa0ef          	jal	80000c88 <acquire>
        struct shm_segment *seg = &shmtab.segments[shmid];
        if (seg->valid) {
    80006bdc:	002a1793          	slli	a5,s4,0x2
    80006be0:	97d2                	add	a5,a5,s4
    80006be2:	078e                	slli	a5,a5,0x3
    80006be4:	00023717          	auipc	a4,0x23
    80006be8:	4fc70713          	addi	a4,a4,1276 # 8002a0e0 <shmtab>
    80006bec:	97ba                	add	a5,a5,a4
    80006bee:	47bc                	lw	a5,72(a5)
    80006bf0:	cb99                	beqz	a5,80006c06 <kshm_exit+0xa0>
          seg->refcount--;
    80006bf2:	002a1793          	slli	a5,s4,0x2
    80006bf6:	97d2                	add	a5,a5,s4
    80006bf8:	078e                	slli	a5,a5,0x3
    80006bfa:	973e                	add	a4,a4,a5
    80006bfc:	573c                	lw	a5,104(a4)
    80006bfe:	37fd                	addiw	a5,a5,-1
    80006c00:	d73c                	sw	a5,104(a4)
          if (seg->refcount <= 0) {
    80006c02:	00f05963          	blez	a5,80006c14 <kshm_exit+0xae>
            seg->refcount = 0;
            if (frame)
              kfree(frame);
          }
        }
        release(&shmtab.lock);
    80006c06:	00023517          	auipc	a0,0x23
    80006c0a:	4da50513          	addi	a0,a0,1242 # 8002a0e0 <shmtab>
    80006c0e:	946fa0ef          	jal	80000d54 <release>
    80006c12:	b779                	j	80006ba0 <kshm_exit+0x3a>
            void *frame = seg->frame;
    80006c14:	00023697          	auipc	a3,0x23
    80006c18:	4cc68693          	addi	a3,a3,1228 # 8002a0e0 <shmtab>
    80006c1c:	002a1713          	slli	a4,s4,0x2
    80006c20:	014707b3          	add	a5,a4,s4
    80006c24:	078e                	slli	a5,a5,0x3
    80006c26:	97b6                	add	a5,a5,a3
    80006c28:	73a8                	ld	a0,96(a5)
            seg->valid = 0;
    80006c2a:	0407a423          	sw	zero,72(a5)
            seg->key = 0;
    80006c2e:	0407a623          	sw	zero,76(a5)
            seg->size = 0;
    80006c32:	0407bc23          	sd	zero,88(a5)
            seg->frame = 0;
    80006c36:	0607b023          	sd	zero,96(a5)
            seg->refcount = 0;
    80006c3a:	0607a423          	sw	zero,104(a5)
            if (frame)
    80006c3e:	d561                	beqz	a0,80006c06 <kshm_exit+0xa0>
              kfree(frame);
    80006c40:	e49f90ef          	jal	80000a88 <kfree>
    80006c44:	b7c9                	j	80006c06 <kshm_exit+0xa0>
      }
    }
  }
}
    80006c46:	60a6                	ld	ra,72(sp)
    80006c48:	6406                	ld	s0,64(sp)
    80006c4a:	74e2                	ld	s1,56(sp)
    80006c4c:	7942                	ld	s2,48(sp)
    80006c4e:	79a2                	ld	s3,40(sp)
    80006c50:	7a02                	ld	s4,32(sp)
    80006c52:	6ae2                	ld	s5,24(sp)
    80006c54:	6b42                	ld	s6,16(sp)
    80006c56:	6ba2                	ld	s7,8(sp)
    80006c58:	6c02                	ld	s8,0(sp)
    80006c5a:	6161                	addi	sp,sp,80
    80006c5c:	8082                	ret
    80006c5e:	8082                	ret

0000000080006c60 <klog_init>:

extern volatile int panicking;

void
klog_init(void)
{
    80006c60:	1141                	addi	sp,sp,-16
    80006c62:	e406                	sd	ra,8(sp)
    80006c64:	e022                	sd	s0,0(sp)
    80006c66:	0800                	addi	s0,sp,16
  initlock(&klog_buf.lock, "klog");
    80006c68:	00003597          	auipc	a1,0x3
    80006c6c:	ad858593          	addi	a1,a1,-1320 # 80009740 <etext+0x740>
    80006c70:	00024517          	auipc	a0,0x24
    80006c74:	f8050513          	addi	a0,a0,-128 # 8002abf0 <klog_buf>
    80006c78:	f53f90ef          	jal	80000bca <initlock>
  initlock(&klog_copy_lock, "klog_copy");
    80006c7c:	00003597          	auipc	a1,0x3
    80006c80:	acc58593          	addi	a1,a1,-1332 # 80009748 <etext+0x748>
    80006c84:	00023517          	auipc	a0,0x23
    80006c88:	72450513          	addi	a0,a0,1828 # 8002a3a8 <klog_copy_lock>
    80006c8c:	f3ff90ef          	jal	80000bca <initlock>
  klog_buf.head = 0;
    80006c90:	00024797          	auipc	a5,0x24
    80006c94:	7a07a423          	sw	zero,1960(a5) # 8002b438 <klog_buf+0x848>
  for (int i = 0; i < KLOG_SIZE; i++)
    80006c98:	00024797          	auipc	a5,0x24
    80006c9c:	fa078793          	addi	a5,a5,-96 # 8002ac38 <klog_buf+0x48>
    80006ca0:	00024717          	auipc	a4,0x24
    80006ca4:	79870713          	addi	a4,a4,1944 # 8002b438 <klog_buf+0x848>
    klog_buf.buf[i] = 0;
    80006ca8:	00078023          	sb	zero,0(a5)
  for (int i = 0; i < KLOG_SIZE; i++)
    80006cac:	0785                	addi	a5,a5,1
    80006cae:	fee79de3          	bne	a5,a4,80006ca8 <klog_init+0x48>
}
    80006cb2:	60a2                	ld	ra,8(sp)
    80006cb4:	6402                	ld	s0,0(sp)
    80006cb6:	0141                	addi	sp,sp,16
    80006cb8:	8082                	ret

0000000080006cba <klog_putc>:

void
klog_putc(char c)
{
    80006cba:	1101                	addi	sp,sp,-32
    80006cbc:	ec06                	sd	ra,24(sp)
    80006cbe:	e822                	sd	s0,16(sp)
    80006cc0:	e426                	sd	s1,8(sp)
    80006cc2:	1000                	addi	s0,sp,32
    80006cc4:	84aa                	mv	s1,a0
  int need_lock = (panicking == 0);
    80006cc6:	00006797          	auipc	a5,0x6
    80006cca:	1fe7a783          	lw	a5,510(a5) # 8000cec4 <panicking>

  if (need_lock)
    80006cce:	cb85                	beqz	a5,80006cfe <klog_putc+0x44>
    acquire(&klog_buf.lock);

  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006cd0:	00025697          	auipc	a3,0x25
    80006cd4:	f2068693          	addi	a3,a3,-224 # 8002bbf0 <snap_buf+0x6d8>
    80006cd8:	8486a783          	lw	a5,-1976(a3)
    80006cdc:	7ff7f613          	andi	a2,a5,2047
    80006ce0:	00024717          	auipc	a4,0x24
    80006ce4:	f1070713          	addi	a4,a4,-240 # 8002abf0 <klog_buf>
    80006ce8:	9732                	add	a4,a4,a2
    80006cea:	04a70423          	sb	a0,72(a4)
  klog_buf.head++;
    80006cee:	2785                	addiw	a5,a5,1
    80006cf0:	84f6a423          	sw	a5,-1976(a3)

  if (need_lock)
    release(&klog_buf.lock);
}
    80006cf4:	60e2                	ld	ra,24(sp)
    80006cf6:	6442                	ld	s0,16(sp)
    80006cf8:	64a2                	ld	s1,8(sp)
    80006cfa:	6105                	addi	sp,sp,32
    80006cfc:	8082                	ret
    acquire(&klog_buf.lock);
    80006cfe:	00024517          	auipc	a0,0x24
    80006d02:	ef250513          	addi	a0,a0,-270 # 8002abf0 <klog_buf>
    80006d06:	f83f90ef          	jal	80000c88 <acquire>
  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006d0a:	00025697          	auipc	a3,0x25
    80006d0e:	ee668693          	addi	a3,a3,-282 # 8002bbf0 <snap_buf+0x6d8>
    80006d12:	8486a783          	lw	a5,-1976(a3)
    80006d16:	7ff7f613          	andi	a2,a5,2047
    80006d1a:	00024717          	auipc	a4,0x24
    80006d1e:	ed670713          	addi	a4,a4,-298 # 8002abf0 <klog_buf>
    80006d22:	9732                	add	a4,a4,a2
    80006d24:	04970423          	sb	s1,72(a4)
  klog_buf.head++;
    80006d28:	2785                	addiw	a5,a5,1
    80006d2a:	84f6a423          	sw	a5,-1976(a3)
    release(&klog_buf.lock);
    80006d2e:	00024517          	auipc	a0,0x24
    80006d32:	ec250513          	addi	a0,a0,-318 # 8002abf0 <klog_buf>
    80006d36:	81efa0ef          	jal	80000d54 <release>
}
    80006d3a:	bf6d                	j	80006cf4 <klog_putc+0x3a>

0000000080006d3c <klog_read>:

int
klog_read(char *dst, int max_bytes)
{
  if (dst == 0 || max_bytes <= 0)
    80006d3c:	c15d                	beqz	a0,80006de2 <klog_read+0xa6>
{
    80006d3e:	1101                	addi	sp,sp,-32
    80006d40:	ec06                	sd	ra,24(sp)
    80006d42:	e822                	sd	s0,16(sp)
    80006d44:	e426                	sd	s1,8(sp)
    80006d46:	e04a                	sd	s2,0(sp)
    80006d48:	1000                	addi	s0,sp,32
    80006d4a:	84aa                	mv	s1,a0
    80006d4c:	892e                	mv	s2,a1
  if (dst == 0 || max_bytes <= 0)
    80006d4e:	08b05863          	blez	a1,80006dde <klog_read+0xa2>
    return -1;

  acquire(&klog_buf.lock);
    80006d52:	00024517          	auipc	a0,0x24
    80006d56:	e9e50513          	addi	a0,a0,-354 # 8002abf0 <klog_buf>
    80006d5a:	f2ff90ef          	jal	80000c88 <acquire>

  uint total = klog_buf.head;
    80006d5e:	00024697          	auipc	a3,0x24
    80006d62:	6da6a683          	lw	a3,1754(a3) # 8002b438 <klog_buf+0x848>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;

  if (available == 0) {
    80006d66:	c6a5                	beqz	a3,80006dce <klog_read+0x92>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;
    80006d68:	87b6                	mv	a5,a3
    80006d6a:	6705                	lui	a4,0x1
    80006d6c:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80006d70:	00d77563          	bgeu	a4,a3,80006d7a <klog_read+0x3e>
    80006d74:	6785                	lui	a5,0x1
    80006d76:	8007879b          	addiw	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    release(&klog_buf.lock);
    return 0;
  }

  uint n = (available < (uint)max_bytes) ? available : (uint)max_bytes;
    80006d7a:	863e                	mv	a2,a5
    80006d7c:	2781                	sext.w	a5,a5
    80006d7e:	00f97363          	bgeu	s2,a5,80006d84 <klog_read+0x48>
    80006d82:	864a                	mv	a2,s2
    80006d84:	0006091b          	sext.w	s2,a2
  uint start = total - n;
    80006d88:	9e91                	subw	a3,a3,a2

  for (uint i = 0; i < n; i++) {
    80006d8a:	1602                	slli	a2,a2,0x20
    80006d8c:	9201                	srli	a2,a2,0x20
    80006d8e:	9626                	add	a2,a2,s1
  uint start = total - n;
    80006d90:	8726                	mv	a4,s1
    dst[i] = klog_buf.buf[(start + i) % KLOG_SIZE];
    80006d92:	00024597          	auipc	a1,0x24
    80006d96:	e5e58593          	addi	a1,a1,-418 # 8002abf0 <klog_buf>
    80006d9a:	9e85                	subw	a3,a3,s1
    80006d9c:	00e687bb          	addw	a5,a3,a4
    80006da0:	7ff7f793          	andi	a5,a5,2047
    80006da4:	97ae                	add	a5,a5,a1
    80006da6:	0487c783          	lbu	a5,72(a5)
    80006daa:	00f70023          	sb	a5,0(a4)
  for (uint i = 0; i < n; i++) {
    80006dae:	0705                	addi	a4,a4,1
    80006db0:	fec716e3          	bne	a4,a2,80006d9c <klog_read+0x60>
  }

  release(&klog_buf.lock);
    80006db4:	00024517          	auipc	a0,0x24
    80006db8:	e3c50513          	addi	a0,a0,-452 # 8002abf0 <klog_buf>
    80006dbc:	f99f90ef          	jal	80000d54 <release>
  return n;
    80006dc0:	854a                	mv	a0,s2
}
    80006dc2:	60e2                	ld	ra,24(sp)
    80006dc4:	6442                	ld	s0,16(sp)
    80006dc6:	64a2                	ld	s1,8(sp)
    80006dc8:	6902                	ld	s2,0(sp)
    80006dca:	6105                	addi	sp,sp,32
    80006dcc:	8082                	ret
    release(&klog_buf.lock);
    80006dce:	00024517          	auipc	a0,0x24
    80006dd2:	e2250513          	addi	a0,a0,-478 # 8002abf0 <klog_buf>
    80006dd6:	f7ff90ef          	jal	80000d54 <release>
    return 0;
    80006dda:	4501                	li	a0,0
    80006ddc:	b7dd                	j	80006dc2 <klog_read+0x86>
    return -1;
    80006dde:	557d                	li	a0,-1
    80006de0:	b7cd                	j	80006dc2 <klog_read+0x86>
    80006de2:	557d                	li	a0,-1
}
    80006de4:	8082                	ret

0000000080006de6 <klog_to_user>:

int
klog_to_user(uint64 ubuf, int max_bytes)
{
    80006de6:	1101                	addi	sp,sp,-32
    80006de8:	ec06                	sd	ra,24(sp)
    80006dea:	e822                	sd	s0,16(sp)
    80006dec:	e426                	sd	s1,8(sp)
    80006dee:	1000                	addi	s0,sp,32
  if (ubuf == 0 || ubuf >= MAXVA || max_bytes <= 0)
    80006df0:	fff50713          	addi	a4,a0,-1
    80006df4:	57fd                	li	a5,-1
    80006df6:	83e9                	srli	a5,a5,0x1a
    80006df8:	08f77d63          	bgeu	a4,a5,80006e92 <klog_to_user+0xac>
    80006dfc:	e04a                	sd	s2,0(sp)
    80006dfe:	892a                	mv	s2,a0
    80006e00:	84ae                	mv	s1,a1
    80006e02:	08b05763          	blez	a1,80006e90 <klog_to_user+0xaa>
    return -1;

  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;

  acquire(&klog_copy_lock);
    80006e06:	00023517          	auipc	a0,0x23
    80006e0a:	5a250513          	addi	a0,a0,1442 # 8002a3a8 <klog_copy_lock>
    80006e0e:	e7bf90ef          	jal	80000c88 <acquire>
  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;
    80006e12:	85a6                	mv	a1,s1
    80006e14:	6785                	lui	a5,0x1
    80006e16:	80078793          	addi	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    80006e1a:	0097d563          	bge	a5,s1,80006e24 <klog_to_user+0x3e>
    80006e1e:	6585                	lui	a1,0x1
    80006e20:	8005859b          	addiw	a1,a1,-2048 # 800 <_entry-0x7ffff800>
  int n = klog_read(klog_copy_buf, req);
    80006e24:	2581                	sext.w	a1,a1
    80006e26:	00023517          	auipc	a0,0x23
    80006e2a:	5ca50513          	addi	a0,a0,1482 # 8002a3f0 <klog_copy_buf>
    80006e2e:	f0fff0ef          	jal	80006d3c <klog_read>
    80006e32:	84aa                	mv	s1,a0
  if (n < 0) {
    80006e34:	02054c63          	bltz	a0,80006e6c <klog_to_user+0x86>
    release(&klog_copy_lock);
    return -1;
  }

  if (n > 0) {
    80006e38:	00a05d63          	blez	a0,80006e52 <klog_to_user+0x6c>
    if (either_copyout(1, ubuf, klog_copy_buf, n) < 0) {
    80006e3c:	86aa                	mv	a3,a0
    80006e3e:	00023617          	auipc	a2,0x23
    80006e42:	5b260613          	addi	a2,a2,1458 # 8002a3f0 <klog_copy_buf>
    80006e46:	85ca                	mv	a1,s2
    80006e48:	4505                	li	a0,1
    80006e4a:	e2efb0ef          	jal	80002478 <either_copyout>
    80006e4e:	02054863          	bltz	a0,80006e7e <klog_to_user+0x98>
      release(&klog_copy_lock);
      return -1;
    }
  }

  release(&klog_copy_lock);
    80006e52:	00023517          	auipc	a0,0x23
    80006e56:	55650513          	addi	a0,a0,1366 # 8002a3a8 <klog_copy_lock>
    80006e5a:	efbf90ef          	jal	80000d54 <release>
  return n;
    80006e5e:	6902                	ld	s2,0(sp)
}
    80006e60:	8526                	mv	a0,s1
    80006e62:	60e2                	ld	ra,24(sp)
    80006e64:	6442                	ld	s0,16(sp)
    80006e66:	64a2                	ld	s1,8(sp)
    80006e68:	6105                	addi	sp,sp,32
    80006e6a:	8082                	ret
    release(&klog_copy_lock);
    80006e6c:	00023517          	auipc	a0,0x23
    80006e70:	53c50513          	addi	a0,a0,1340 # 8002a3a8 <klog_copy_lock>
    80006e74:	ee1f90ef          	jal	80000d54 <release>
    return -1;
    80006e78:	54fd                	li	s1,-1
    80006e7a:	6902                	ld	s2,0(sp)
    80006e7c:	b7d5                	j	80006e60 <klog_to_user+0x7a>
      release(&klog_copy_lock);
    80006e7e:	00023517          	auipc	a0,0x23
    80006e82:	52a50513          	addi	a0,a0,1322 # 8002a3a8 <klog_copy_lock>
    80006e86:	ecff90ef          	jal	80000d54 <release>
      return -1;
    80006e8a:	54fd                	li	s1,-1
    80006e8c:	6902                	ld	s2,0(sp)
    80006e8e:	bfc9                	j	80006e60 <klog_to_user+0x7a>
    80006e90:	6902                	ld	s2,0(sp)
    return -1;
    80006e92:	54fd                	li	s1,-1
    80006e94:	b7f1                	j	80006e60 <klog_to_user+0x7a>

0000000080006e96 <epoch_to_rtc>:
}

// Convert Unix epoch seconds (since 1970-01-01 00:00:00 UTC) into struct rtc_time.
void
epoch_to_rtc(uint64 epoch_sec, struct rtc_time *t)
{
    80006e96:	1141                	addi	sp,sp,-16
    80006e98:	e406                	sd	ra,8(sp)
    80006e9a:	e022                	sd	s0,0(sp)
    80006e9c:	0800                	addi	s0,sp,16
  uint64 total_minutes = epoch_sec / 60ULL;
    80006e9e:	88889737          	lui	a4,0x88889
    80006ea2:	88970713          	addi	a4,a4,-1911 # ffffffff88888889 <end+0xffffffff08853371>
    80006ea6:	02071793          	slli	a5,a4,0x20
    80006eaa:	97ba                	add	a5,a5,a4
    80006eac:	02f53733          	mulhu	a4,a0,a5
    80006eb0:	8315                	srli	a4,a4,0x5
  t->second = (int)(epoch_sec % 60ULL);
    80006eb2:	00471693          	slli	a3,a4,0x4
    80006eb6:	8e99                	sub	a3,a3,a4
    80006eb8:	068a                	slli	a3,a3,0x2
    80006eba:	8d15                	sub	a0,a0,a3
    80006ebc:	c9c8                	sw	a0,20(a1)

  uint64 total_hours = total_minutes / 60ULL;
    80006ebe:	02f737b3          	mulhu	a5,a4,a5
    80006ec2:	8395                	srli	a5,a5,0x5
  t->minute = (int)(total_minutes % 60ULL);
    80006ec4:	00479693          	slli	a3,a5,0x4
    80006ec8:	8e9d                	sub	a3,a3,a5
    80006eca:	068a                	slli	a3,a3,0x2
    80006ecc:	8f15                	sub	a4,a4,a3
    80006ece:	c998                	sw	a4,16(a1)

  uint64 days = total_hours / 24ULL;
    80006ed0:	aaaab737          	lui	a4,0xaaaab
    80006ed4:	aab70713          	addi	a4,a4,-1365 # ffffffffaaaaaaab <end+0xffffffff2aa75593>
    80006ed8:	02071693          	slli	a3,a4,0x20
    80006edc:	96ba                	add	a3,a3,a4
    80006ede:	02d7b6b3          	mulhu	a3,a5,a3
    80006ee2:	8291                	srli	a3,a3,0x4
  t->hour = (int)(total_hours % 24ULL);
    80006ee4:	00169713          	slli	a4,a3,0x1
    80006ee8:	9736                	add	a4,a4,a3
    80006eea:	070e                	slli	a4,a4,0x3
    80006eec:	8f99                	sub	a5,a5,a4
    80006eee:	c5dc                	sw	a5,12(a1)

  int year = 1970;
    80006ef0:	7b200713          	li	a4,1970
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006ef4:	51eb8837          	lui	a6,0x51eb8
    80006ef8:	51f80813          	addi	a6,a6,1311 # 51eb851f <_entry-0x2e147ae1>
    80006efc:	19000893          	li	a7,400
    80006f00:	06400e13          	li	t3,100
    80006f04:	4305                	li	t1,1
    80006f06:	a01d                	j	80006f2c <epoch_to_rtc+0x96>
    80006f08:	030707b3          	mul	a5,a4,a6
    80006f0c:	979d                	srai	a5,a5,0x27
    80006f0e:	41f7561b          	sraiw	a2,a4,0x1f
    80006f12:	9f91                	subw	a5,a5,a2
    80006f14:	02f887bb          	mulw	a5,a7,a5
    80006f18:	40f707bb          	subw	a5,a4,a5
    80006f1c:	0017b793          	seqz	a5,a5
  for (;;) {
    uint64 ydays = is_leap_year(year) ? 366ULL : 365ULL;
    80006f20:	16d7879b          	addiw	a5,a5,365
    if (days < ydays)
    80006f24:	02f6e463          	bltu	a3,a5,80006f4c <epoch_to_rtc+0xb6>
      break;
    days -= ydays;
    80006f28:	8e9d                	sub	a3,a3,a5
    year++;
    80006f2a:	2705                	addiw	a4,a4,1
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006f2c:	00377513          	andi	a0,a4,3
    80006f30:	fd61                	bnez	a0,80006f08 <epoch_to_rtc+0x72>
    80006f32:	03070633          	mul	a2,a4,a6
    80006f36:	9615                	srai	a2,a2,0x25
    80006f38:	41f7579b          	sraiw	a5,a4,0x1f
    80006f3c:	9e1d                	subw	a2,a2,a5
    80006f3e:	02ce063b          	mulw	a2,t3,a2
    80006f42:	40c7063b          	subw	a2,a4,a2
    80006f46:	879a                	mv	a5,t1
    80006f48:	fe61                	bnez	a2,80006f20 <epoch_to_rtc+0x8a>
    80006f4a:	bf7d                	j	80006f08 <epoch_to_rtc+0x72>
  }
  t->year = year;
    80006f4c:	c198                	sw	a4,0(a1)
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006f4e:	51eb87b7          	lui	a5,0x51eb8
    80006f52:	51f78793          	addi	a5,a5,1311 # 51eb851f <_entry-0x2e147ae1>
    80006f56:	02f707b3          	mul	a5,a4,a5
    80006f5a:	4257d613          	srai	a2,a5,0x25
    80006f5e:	41f7581b          	sraiw	a6,a4,0x1f
    80006f62:	4106063b          	subw	a2,a2,a6
    80006f66:	06400e13          	li	t3,100
    80006f6a:	02ce0e3b          	mulw	t3,t3,a2
    80006f6e:	41c70e3b          	subw	t3,a4,t3
    80006f72:	979d                	srai	a5,a5,0x27
    80006f74:	410787bb          	subw	a5,a5,a6
    80006f78:	19000613          	li	a2,400
    80006f7c:	02f607bb          	mulw	a5,a2,a5
    80006f80:	9f1d                	subw	a4,a4,a5
    80006f82:	00003617          	auipc	a2,0x3
    80006f86:	9ae60613          	addi	a2,a2,-1618 # 80009930 <mdays.1>

  int mon = 0;
    80006f8a:	4781                	li	a5,0
  if (month_idx == 1 && is_leap_year(year))
    80006f8c:	4885                	li	a7,1
  while (mon < 11) {
    80006f8e:	432d                	li	t1,11
    80006f90:	a821                	j	80006fa8 <epoch_to_rtc+0x112>
  if (month_idx == 1 && is_leap_year(year))
    80006f92:	c305                	beqz	a4,80006fb2 <epoch_to_rtc+0x11c>
    uint64 md = (uint64)month_days(year, mon);
    80006f94:	00062803          	lw	a6,0(a2)
    if (days < md)
    80006f98:	0306e463          	bltu	a3,a6,80006fc0 <epoch_to_rtc+0x12a>
      break;
    days -= md;
    80006f9c:	410686b3          	sub	a3,a3,a6
    mon++;
    80006fa0:	2785                	addiw	a5,a5,1
  while (mon < 11) {
    80006fa2:	00678f63          	beq	a5,t1,80006fc0 <epoch_to_rtc+0x12a>
    80006fa6:	0611                	addi	a2,a2,4
  if (month_idx == 1 && is_leap_year(year))
    80006fa8:	ff1796e3          	bne	a5,a7,80006f94 <epoch_to_rtc+0xfe>
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006fac:	f17d                	bnez	a0,80006f92 <epoch_to_rtc+0xfc>
    80006fae:	fe0e02e3          	beqz	t3,80006f92 <epoch_to_rtc+0xfc>
    if (days < md)
    80006fb2:	4871                	li	a6,28
    80006fb4:	00d87663          	bgeu	a6,a3,80006fc0 <epoch_to_rtc+0x12a>
    days -= md;
    80006fb8:	168d                	addi	a3,a3,-29
    mon++;
    80006fba:	2785                	addiw	a5,a5,1
  while (mon < 11) {
    80006fbc:	0611                	addi	a2,a2,4
    80006fbe:	b7ed                	j	80006fa8 <epoch_to_rtc+0x112>
  }
  t->month = mon + 1;
    80006fc0:	2785                	addiw	a5,a5,1
    80006fc2:	c1dc                	sw	a5,4(a1)
  t->day = (int)days + 1;
    80006fc4:	2685                	addiw	a3,a3,1
    80006fc6:	c594                	sw	a3,8(a1)
}
    80006fc8:	60a2                	ld	ra,8(sp)
    80006fca:	6402                	ld	s0,0(sp)
    80006fcc:	0141                	addi	sp,sp,16
    80006fce:	8082                	ret

0000000080006fd0 <rtc_init>:
  }
}

void
rtc_init(void)
{
    80006fd0:	715d                	addi	sp,sp,-80
    80006fd2:	e486                	sd	ra,72(sp)
    80006fd4:	e0a2                	sd	s0,64(sp)
    80006fd6:	fc26                	sd	s1,56(sp)
    80006fd8:	f84a                	sd	s2,48(sp)
    80006fda:	f44e                	sd	s3,40(sp)
    80006fdc:	0880                	addi	s0,sp,80
  initlock(&rtc_lock, "rtc");
    80006fde:	00002597          	auipc	a1,0x2
    80006fe2:	77a58593          	addi	a1,a1,1914 # 80009758 <etext+0x758>
    80006fe6:	00024517          	auipc	a0,0x24
    80006fea:	45a50513          	addi	a0,a0,1114 # 8002b440 <rtc_lock>
    80006fee:	bddf90ef          	jal	80000bca <initlock>
  for (int i = 0; i < (int)(sizeof(vectors) / sizeof(vectors[0])); i++) {
    80006ff2:	00003497          	auipc	s1,0x3
    80006ff6:	96e48493          	addi	s1,s1,-1682 # 80009960 <vectors.0>
    80006ffa:	00003997          	auipc	s3,0x3
    80006ffe:	ac698993          	addi	s3,s3,-1338 # 80009ac0 <vectors.0+0x160>
    epoch_to_rtc(vectors[i].epoch, &out);
    80007002:	fb840913          	addi	s2,s0,-72
    80007006:	85ca                	mv	a1,s2
    80007008:	6088                	ld	a0,0(s1)
    8000700a:	e8dff0ef          	jal	80006e96 <epoch_to_rtc>
    if (out.year != vectors[i].year || out.month != vectors[i].month ||
    8000700e:	fb842703          	lw	a4,-72(s0)
    80007012:	449c                	lw	a5,8(s1)
    80007014:	04f71663          	bne	a4,a5,80007060 <rtc_init+0x90>
    80007018:	fbc42703          	lw	a4,-68(s0)
    8000701c:	44dc                	lw	a5,12(s1)
    8000701e:	04f71163          	bne	a4,a5,80007060 <rtc_init+0x90>
    80007022:	fc042703          	lw	a4,-64(s0)
    80007026:	489c                	lw	a5,16(s1)
    80007028:	02f71c63          	bne	a4,a5,80007060 <rtc_init+0x90>
        out.day != vectors[i].day || out.hour != vectors[i].hour ||
    8000702c:	fc442703          	lw	a4,-60(s0)
    80007030:	48dc                	lw	a5,20(s1)
    80007032:	02f71763          	bne	a4,a5,80007060 <rtc_init+0x90>
    80007036:	fc842703          	lw	a4,-56(s0)
    8000703a:	4c9c                	lw	a5,24(s1)
    8000703c:	02f71263          	bne	a4,a5,80007060 <rtc_init+0x90>
        out.minute != vectors[i].minute || out.second != vectors[i].second) {
    80007040:	fcc42703          	lw	a4,-52(s0)
    80007044:	4cdc                	lw	a5,28(s1)
    80007046:	00f71d63          	bne	a4,a5,80007060 <rtc_init+0x90>
  for (int i = 0; i < (int)(sizeof(vectors) / sizeof(vectors[0])); i++) {
    8000704a:	02048493          	addi	s1,s1,32
    8000704e:	fb349ce3          	bne	s1,s3,80007006 <rtc_init+0x36>
  rtc_verify_calendar_vectors();
}
    80007052:	60a6                	ld	ra,72(sp)
    80007054:	6406                	ld	s0,64(sp)
    80007056:	74e2                	ld	s1,56(sp)
    80007058:	7942                	ld	s2,48(sp)
    8000705a:	79a2                	ld	s3,40(sp)
    8000705c:	6161                	addi	sp,sp,80
    8000705e:	8082                	ret
      panic("rtc_verify_calendar_vectors");
    80007060:	00002517          	auipc	a0,0x2
    80007064:	70050513          	addi	a0,a0,1792 # 80009760 <etext+0x760>
    80007068:	feef90ef          	jal	80000856 <panic>

000000008000706c <rtc_get_time>:

int
rtc_get_time(struct rtc_time *t)
{
  if (t == 0)
    8000706c:	cd3d                	beqz	a0,800070ea <rtc_get_time+0x7e>
{
    8000706e:	7179                	addi	sp,sp,-48
    80007070:	f406                	sd	ra,40(sp)
    80007072:	f022                	sd	s0,32(sp)
    80007074:	ec26                	sd	s1,24(sp)
    80007076:	e84a                	sd	s2,16(sp)
    80007078:	e44e                	sd	s3,8(sp)
    8000707a:	1800                	addi	s0,sp,48
    8000707c:	892a                	mv	s2,a0
    return -1;

  acquire(&rtc_lock);
    8000707e:	00024517          	auipc	a0,0x24
    80007082:	3c250513          	addi	a0,a0,962 # 8002b440 <rtc_lock>
    80007086:	c03f90ef          	jal	80000c88 <acquire>

  volatile uint32 *base = (volatile uint32 *)RTC_MMIO_BASE;
  // Reading RTC_TIME_LOW (0x00) latches upper 32 bits into RTC_TIME_HIGH (0x04).
  uint32 low = base[0];
    8000708a:	001017b7          	lui	a5,0x101
    8000708e:	439c                	lw	a5,0(a5)
    80007090:	0007899b          	sext.w	s3,a5
  __sync_synchronize();
    80007094:	0330000f          	fence	rw,rw
  uint32 high = base[1];
    80007098:	001017b7          	lui	a5,0x101
    8000709c:	43c4                	lw	s1,4(a5)
    8000709e:	2481                	sext.w	s1,s1

  release(&rtc_lock);
    800070a0:	00024517          	auipc	a0,0x24
    800070a4:	3a050513          	addi	a0,a0,928 # 8002b440 <rtc_lock>
    800070a8:	cadf90ef          	jal	80000d54 <release>

  uint64 time_ns = ((uint64)high << 32) | (uint64)low;
    800070ac:	1482                	slli	s1,s1,0x20
    800070ae:	02099793          	slli	a5,s3,0x20
    800070b2:	9381                	srli	a5,a5,0x20
    800070b4:	8cdd                	or	s1,s1,a5
  uint64 epoch_sec = time_ns / 1000000000ULL;
    800070b6:	80a5                	srli	s1,s1,0x9
    800070b8:	0225c7b7          	lui	a5,0x225c
    800070bc:	17d78793          	addi	a5,a5,381 # 225c17d <_entry-0x7dda3e83>
    800070c0:	07c2                	slli	a5,a5,0x10
    800070c2:	4db78793          	addi	a5,a5,1243
    800070c6:	07b6                	slli	a5,a5,0xd
    800070c8:	a5378793          	addi	a5,a5,-1453
    800070cc:	02f4b4b3          	mulhu	s1,s1,a5

  epoch_to_rtc(epoch_sec, t);
    800070d0:	85ca                	mv	a1,s2
    800070d2:	00b4d513          	srli	a0,s1,0xb
    800070d6:	dc1ff0ef          	jal	80006e96 <epoch_to_rtc>
  return 0;
    800070da:	4501                	li	a0,0
}
    800070dc:	70a2                	ld	ra,40(sp)
    800070de:	7402                	ld	s0,32(sp)
    800070e0:	64e2                	ld	s1,24(sp)
    800070e2:	6942                	ld	s2,16(sp)
    800070e4:	69a2                	ld	s3,8(sp)
    800070e6:	6145                	addi	sp,sp,48
    800070e8:	8082                	ret
    return -1;
    800070ea:	557d                	li	a0,-1
}
    800070ec:	8082                	ret

00000000800070ee <lockstat_register_common>:
  pop_off();
}

static int
lockstat_register_common(void *ptr, int type)
{
    800070ee:	7179                	addi	sp,sp,-48
    800070f0:	f406                	sd	ra,40(sp)
    800070f2:	f022                	sd	s0,32(sp)
    800070f4:	ec26                	sd	s1,24(sp)
    800070f6:	e84a                	sd	s2,16(sp)
    800070f8:	e44e                	sd	s3,8(sp)
    800070fa:	1800                	addi	s0,sp,48
    800070fc:	892a                	mv	s2,a0
    800070fe:	89ae                	mv	s3,a1
  push_off();
    80007100:	b4ff90ef          	jal	80000c4e <push_off>
  while (__atomic_exchange_n(&reg_flag, 1, __ATOMIC_ACQUIRE) != 0)
    80007104:	00006717          	auipc	a4,0x6
    80007108:	df870713          	addi	a4,a4,-520 # 8000cefc <reg_flag>
    8000710c:	4685                	li	a3,1
    8000710e:	87b6                	mv	a5,a3
    80007110:	0cf727af          	amoswap.w.aq	a5,a5,(a4)
    80007114:	2781                	sext.w	a5,a5
    80007116:	ffe5                	bnez	a5,8000710e <lockstat_register_common+0x20>
    80007118:	0002c617          	auipc	a2,0x2c
    8000711c:	40060613          	addi	a2,a2,1024 # 80033518 <lock_registry>
    80007120:	87b2                	mv	a5,a2
  int slot = -1;

  reg_acquire();

  // Reuse existing slot if this lock address is already registered with same type.
  for (int i = 0; i < MAX_LOCK_STATS; i++) {
    80007122:	4481                	li	s1,0
    80007124:	20000693          	li	a3,512
    80007128:	a029                	j	80007132 <lockstat_register_common+0x44>
    8000712a:	2485                	addiw	s1,s1,1
    8000712c:	07c1                	addi	a5,a5,16
    8000712e:	00d48b63          	beq	s1,a3,80007144 <lockstat_register_common+0x56>
    if (lock_registry[i].active && lock_registry[i].ptr == ptr &&
    80007132:	4398                	lw	a4,0(a5)
    80007134:	db7d                	beqz	a4,8000712a <lockstat_register_common+0x3c>
    80007136:	6798                	ld	a4,8(a5)
    80007138:	ff2719e3          	bne	a4,s2,8000712a <lockstat_register_common+0x3c>
    8000713c:	43d8                	lw	a4,4(a5)
    8000713e:	ff3716e3          	bne	a4,s3,8000712a <lockstat_register_common+0x3c>
    80007142:	a80d                	j	80007174 <lockstat_register_common+0x86>
      slot = i;
      goto done;
    }
  }

  for (int i = 0; i < MAX_LOCK_STATS; i++) {
    80007144:	4481                	li	s1,0
    80007146:	20000713          	li	a4,512
    if (!lock_registry[i].active) {
    8000714a:	421c                	lw	a5,0(a2)
    8000714c:	c799                	beqz	a5,8000715a <lockstat_register_common+0x6c>
  for (int i = 0; i < MAX_LOCK_STATS; i++) {
    8000714e:	2485                	addiw	s1,s1,1
    80007150:	0641                	addi	a2,a2,16
    80007152:	fee49ce3          	bne	s1,a4,8000714a <lockstat_register_common+0x5c>
  int slot = -1;
    80007156:	54fd                	li	s1,-1
    80007158:	a831                	j	80007174 <lockstat_register_common+0x86>
      lock_registry[i].active = 1;
    8000715a:	00449713          	slli	a4,s1,0x4
    8000715e:	0002c797          	auipc	a5,0x2c
    80007162:	3ba78793          	addi	a5,a5,954 # 80033518 <lock_registry>
    80007166:	97ba                	add	a5,a5,a4
    80007168:	4705                	li	a4,1
    8000716a:	c398                	sw	a4,0(a5)
      lock_registry[i].type = type;
    8000716c:	0137a223          	sw	s3,4(a5)
      lock_registry[i].ptr = ptr;
    80007170:	0127b423          	sd	s2,8(a5)
  __atomic_store_n(&reg_flag, 0, __ATOMIC_RELEASE);
    80007174:	00006797          	auipc	a5,0x6
    80007178:	d8878793          	addi	a5,a5,-632 # 8000cefc <reg_flag>
    8000717c:	0310000f          	fence	rw,w
    80007180:	0007a023          	sw	zero,0(a5)
  pop_off();
    80007184:	b89f90ef          	jal	80000d0c <pop_off>
  }

done:
  reg_release();
  return slot;
}
    80007188:	8526                	mv	a0,s1
    8000718a:	70a2                	ld	ra,40(sp)
    8000718c:	7402                	ld	s0,32(sp)
    8000718e:	64e2                	ld	s1,24(sp)
    80007190:	6942                	ld	s2,16(sp)
    80007192:	69a2                	ld	s3,8(sp)
    80007194:	6145                	addi	sp,sp,48
    80007196:	8082                	ret

0000000080007198 <lockstat_register_spin>:

void
lockstat_register_spin(struct spinlock *lk)
{
    80007198:	1101                	addi	sp,sp,-32
    8000719a:	ec06                	sd	ra,24(sp)
    8000719c:	e822                	sd	s0,16(sp)
    8000719e:	e426                	sd	s1,8(sp)
    800071a0:	1000                	addi	s0,sp,32
    800071a2:	84aa                	mv	s1,a0
  lk->reg_id = lockstat_register_common((void *)lk, LOCK_TYPE_SPIN);
    800071a4:	4581                	li	a1,0
    800071a6:	f49ff0ef          	jal	800070ee <lockstat_register_common>
    800071aa:	c0a8                	sw	a0,64(s1)
}
    800071ac:	60e2                	ld	ra,24(sp)
    800071ae:	6442                	ld	s0,16(sp)
    800071b0:	64a2                	ld	s1,8(sp)
    800071b2:	6105                	addi	sp,sp,32
    800071b4:	8082                	ret

00000000800071b6 <lockstat_register_sleep>:

void
lockstat_register_sleep(struct sleeplock *lk)
{
    800071b6:	1101                	addi	sp,sp,-32
    800071b8:	ec06                	sd	ra,24(sp)
    800071ba:	e822                	sd	s0,16(sp)
    800071bc:	e426                	sd	s1,8(sp)
    800071be:	1000                	addi	s0,sp,32
    800071c0:	84aa                	mv	s1,a0
  lk->reg_id = lockstat_register_common((void *)lk, LOCK_TYPE_SLEEP);
    800071c2:	4585                	li	a1,1
    800071c4:	f2bff0ef          	jal	800070ee <lockstat_register_common>
    800071c8:	08a4a423          	sw	a0,136(s1)
}
    800071cc:	60e2                	ld	ra,24(sp)
    800071ce:	6442                	ld	s0,16(sp)
    800071d0:	64a2                	ld	s1,8(sp)
    800071d2:	6105                	addi	sp,sp,32
    800071d4:	8082                	ret

00000000800071d6 <lockstat_unregister>:

void
lockstat_unregister(void *ptr, int type, int reg_id)
{
    800071d6:	7179                	addi	sp,sp,-48
    800071d8:	f406                	sd	ra,40(sp)
    800071da:	f022                	sd	s0,32(sp)
    800071dc:	ec26                	sd	s1,24(sp)
    800071de:	e84a                	sd	s2,16(sp)
    800071e0:	e44e                	sd	s3,8(sp)
    800071e2:	1800                	addi	s0,sp,48
    800071e4:	84aa                	mv	s1,a0
    800071e6:	892e                	mv	s2,a1
    800071e8:	89b2                	mv	s3,a2
  push_off();
    800071ea:	a65f90ef          	jal	80000c4e <push_off>
  while (__atomic_exchange_n(&reg_flag, 1, __ATOMIC_ACQUIRE) != 0)
    800071ee:	00006717          	auipc	a4,0x6
    800071f2:	d0e70713          	addi	a4,a4,-754 # 8000cefc <reg_flag>
    800071f6:	4685                	li	a3,1
    800071f8:	87b6                	mv	a5,a3
    800071fa:	0cf727af          	amoswap.w.aq	a5,a5,(a4)
    800071fe:	2781                	sext.w	a5,a5
    80007200:	ffe5                	bnez	a5,800071f8 <lockstat_unregister+0x22>
  reg_acquire();
  if (reg_id >= 0 && reg_id < MAX_LOCK_STATS &&
    80007202:	1ff00793          	li	a5,511
    80007206:	0137eb63          	bltu	a5,s3,8000721c <lockstat_unregister+0x46>
      lock_registry[reg_id].active &&
    8000720a:	00499713          	slli	a4,s3,0x4
    8000720e:	0002c797          	auipc	a5,0x2c
    80007212:	30a78793          	addi	a5,a5,778 # 80033518 <lock_registry>
    80007216:	97ba                	add	a5,a5,a4
  if (reg_id >= 0 && reg_id < MAX_LOCK_STATS &&
    80007218:	439c                	lw	a5,0(a5)
    8000721a:	eb89                	bnez	a5,8000722c <lockstat_unregister+0x56>
      lock_registry[reg_id].ptr == ptr &&
      lock_registry[reg_id].type == type) {
    lock_registry[reg_id].active = 0;
    lock_registry[reg_id].ptr = 0;
  } else {
    for (int i = 0; i < MAX_LOCK_STATS; i++) {
    8000721c:	0002c797          	auipc	a5,0x2c
    80007220:	2fc78793          	addi	a5,a5,764 # 80033518 <lock_registry>
{
    80007224:	4701                	li	a4,0
    for (int i = 0; i < MAX_LOCK_STATS; i++) {
    80007226:	20000613          	li	a2,512
    8000722a:	a089                	j	8000726c <lockstat_unregister+0x96>
      lock_registry[reg_id].ptr == ptr &&
    8000722c:	00499713          	slli	a4,s3,0x4
    80007230:	0002c797          	auipc	a5,0x2c
    80007234:	2e878793          	addi	a5,a5,744 # 80033518 <lock_registry>
    80007238:	97ba                	add	a5,a5,a4
      lock_registry[reg_id].active &&
    8000723a:	679c                	ld	a5,8(a5)
    8000723c:	fe9790e3          	bne	a5,s1,8000721c <lockstat_unregister+0x46>
      lock_registry[reg_id].type == type) {
    80007240:	0002c797          	auipc	a5,0x2c
    80007244:	2d878793          	addi	a5,a5,728 # 80033518 <lock_registry>
    80007248:	97ba                	add	a5,a5,a4
      lock_registry[reg_id].ptr == ptr &&
    8000724a:	43dc                	lw	a5,4(a5)
    8000724c:	fd2798e3          	bne	a5,s2,8000721c <lockstat_unregister+0x46>
    lock_registry[reg_id].active = 0;
    80007250:	0002c797          	auipc	a5,0x2c
    80007254:	2c878793          	addi	a5,a5,712 # 80033518 <lock_registry>
    80007258:	97ba                	add	a5,a5,a4
    8000725a:	0007a023          	sw	zero,0(a5)
    lock_registry[reg_id].ptr = 0;
    8000725e:	0007b423          	sd	zero,8(a5)
    80007262:	a03d                	j	80007290 <lockstat_unregister+0xba>
    for (int i = 0; i < MAX_LOCK_STATS; i++) {
    80007264:	2705                	addiw	a4,a4,1
    80007266:	07c1                	addi	a5,a5,16
    80007268:	02c70463          	beq	a4,a2,80007290 <lockstat_unregister+0xba>
      if (lock_registry[i].active && lock_registry[i].ptr == ptr &&
    8000726c:	4394                	lw	a3,0(a5)
    8000726e:	dafd                	beqz	a3,80007264 <lockstat_unregister+0x8e>
    80007270:	6794                	ld	a3,8(a5)
    80007272:	fe9699e3          	bne	a3,s1,80007264 <lockstat_unregister+0x8e>
    80007276:	43d4                	lw	a3,4(a5)
    80007278:	ff2696e3          	bne	a3,s2,80007264 <lockstat_unregister+0x8e>
          lock_registry[i].type == type) {
        lock_registry[i].active = 0;
    8000727c:	0712                	slli	a4,a4,0x4
    8000727e:	0002c797          	auipc	a5,0x2c
    80007282:	29a78793          	addi	a5,a5,666 # 80033518 <lock_registry>
    80007286:	97ba                	add	a5,a5,a4
    80007288:	0007a023          	sw	zero,0(a5)
        lock_registry[i].ptr = 0;
    8000728c:	0007b423          	sd	zero,8(a5)
  __atomic_store_n(&reg_flag, 0, __ATOMIC_RELEASE);
    80007290:	00006797          	auipc	a5,0x6
    80007294:	c6c78793          	addi	a5,a5,-916 # 8000cefc <reg_flag>
    80007298:	0310000f          	fence	rw,w
    8000729c:	0007a023          	sw	zero,0(a5)
  pop_off();
    800072a0:	a6df90ef          	jal	80000d0c <pop_off>
        break;
      }
    }
  }
  reg_release();
}
    800072a4:	70a2                	ld	ra,40(sp)
    800072a6:	7402                	ld	s0,32(sp)
    800072a8:	64e2                	ld	s1,24(sp)
    800072aa:	6942                	ld	s2,16(sp)
    800072ac:	69a2                	ld	s3,8(sp)
    800072ae:	6145                	addi	sp,sp,48
    800072b0:	8082                	ret

00000000800072b2 <lockstat_init>:

void
lockstat_init(void)
{
    800072b2:	1141                	addi	sp,sp,-16
    800072b4:	e406                	sd	ra,8(sp)
    800072b6:	e022                	sd	s0,0(sp)
    800072b8:	0800                	addi	s0,sp,16
  initsleeplock(&snap_lock, "lockstat_snap");
    800072ba:	00002597          	auipc	a1,0x2
    800072be:	4c658593          	addi	a1,a1,1222 # 80009780 <etext+0x780>
    800072c2:	00024517          	auipc	a0,0x24
    800072c6:	1c650513          	addi	a0,a0,454 # 8002b488 <snap_lock>
    800072ca:	c22fd0ef          	jal	800046ec <initsleeplock>
}
    800072ce:	60a2                	ld	ra,8(sp)
    800072d0:	6402                	ld	s0,0(sp)
    800072d2:	0141                	addi	sp,sp,16
    800072d4:	8082                	ret

00000000800072d6 <lockstat_to_user>:

int
lockstat_to_user(uint64 uaddr, int max)
{
    800072d6:	711d                	addi	sp,sp,-96
    800072d8:	ec86                	sd	ra,88(sp)
    800072da:	e8a2                	sd	s0,80(sp)
    800072dc:	fc4e                	sd	s3,56(sp)
    800072de:	1080                	addi	s0,sp,96
  if (uaddr == 0 || max <= 0 || uaddr >= MAXVA)
    800072e0:	fff50713          	addi	a4,a0,-1
    800072e4:	57fd                	li	a5,-1
    800072e6:	83e9                	srli	a5,a5,0x1a
    800072e8:	1cf77a63          	bgeu	a4,a5,800074bc <lockstat_to_user+0x1e6>
    800072ec:	f05a                	sd	s6,32(sp)
    800072ee:	8b2a                	mv	s6,a0
    800072f0:	1cb05563          	blez	a1,800074ba <lockstat_to_user+0x1e4>
    800072f4:	e4a6                	sd	s1,72(sp)
    800072f6:	e0ca                	sd	s2,64(sp)
    800072f8:	f852                	sd	s4,48(sp)
    800072fa:	f456                	sd	s5,40(sp)
    800072fc:	ec5e                	sd	s7,24(sp)
    800072fe:	e862                	sd	s8,16(sp)
    80007300:	e466                	sd	s9,8(sp)
    return -1;

  int req = (max > MAX_LOCK_STATS) ? MAX_LOCK_STATS : max;
    80007302:	8aae                	mv	s5,a1
    80007304:	20000793          	li	a5,512
    80007308:	00b7d463          	bge	a5,a1,80007310 <lockstat_to_user+0x3a>
    8000730c:	20000a93          	li	s5,512
    80007310:	2a81                	sext.w	s5,s5

  acquiresleep(&snap_lock);
    80007312:	00024517          	auipc	a0,0x24
    80007316:	17650513          	addi	a0,a0,374 # 8002b488 <snap_lock>
    8000731a:	c28fd0ef          	jal	80004742 <acquiresleep>
  push_off();
    8000731e:	931f90ef          	jal	80000c4e <push_off>
  while (__atomic_exchange_n(&reg_flag, 1, __ATOMIC_ACQUIRE) != 0)
    80007322:	00006717          	auipc	a4,0x6
    80007326:	bda70713          	addi	a4,a4,-1062 # 8000cefc <reg_flag>
    8000732a:	4685                	li	a3,1
    8000732c:	87b6                	mv	a5,a3
    8000732e:	0cf727af          	amoswap.w.aq	a5,a5,(a4)
    80007332:	2781                	sext.w	a5,a5
    80007334:	ffe5                	bnez	a5,8000732c <lockstat_to_user+0x56>
    80007336:	0002c917          	auipc	s2,0x2c
    8000733a:	1e290913          	addi	s2,s2,482 # 80033518 <lock_registry>

  int count = 0;
  reg_acquire();
  for (int i = 0; i < MAX_LOCK_STATS && count < req; i++) {
    8000733e:	4a01                	li	s4,0
  int count = 0;
    80007340:	4981                	li	s3,0
      dst->type = LOCK_TYPE_SPIN;
      dst->held = __atomic_load_n(&s->locked, __ATOMIC_RELAXED) ? 1 : 0;
      dst->acq_count = __atomic_load_n(&s->acq_count, __ATOMIC_RELAXED);
      dst->spin_iters = __atomic_load_n(&s->spin_iters, __ATOMIC_RELAXED);
      dst->wait_cycles = __atomic_load_n(&s->wait_cycles, __ATOMIC_RELAXED);
      dst->hold_cycles = __atomic_load_n(&s->hold_cycles, __ATOMIC_RELAXED);
    80007342:	00024b97          	auipc	s7,0x24
    80007346:	1d6b8b93          	addi	s7,s7,470 # 8002b518 <snap_buf>
    } else {
      struct sleeplock *sl = (struct sleeplock *)lock_registry[i].ptr;
      safestrcpy(dst->name, sl->name ? sl->name : "unknown", LOCK_NAME_MAX);
    8000734a:	4c61                	li	s8,24
      dst->type = LOCK_TYPE_SLEEP;
    8000734c:	4c85                	li	s9,1
    8000734e:	a899                	j	800073a4 <lockstat_to_user+0xce>
      safestrcpy(dst->name, s->name ? s->name : "unknown", LOCK_NAME_MAX);
    80007350:	8662                	mv	a2,s8
    80007352:	b9ff90ef          	jal	80000ef0 <safestrcpy>
      dst->type = LOCK_TYPE_SPIN;
    80007356:	00699793          	slli	a5,s3,0x6
    8000735a:	97de                	add	a5,a5,s7
    8000735c:	0007ac23          	sw	zero,24(a5)
      dst->held = __atomic_load_n(&s->locked, __ATOMIC_RELAXED) ? 1 : 0;
    80007360:	4098                	lw	a4,0(s1)
    80007362:	2701                	sext.w	a4,a4
    80007364:	00e03733          	snez	a4,a4
    80007368:	cfd8                	sw	a4,28(a5)
      dst->acq_count = __atomic_load_n(&s->acq_count, __ATOMIC_RELAXED);
    8000736a:	01848713          	addi	a4,s1,24
    8000736e:	6318                	ld	a4,0(a4)
    80007370:	f398                	sd	a4,32(a5)
      dst->spin_iters = __atomic_load_n(&s->spin_iters, __ATOMIC_RELAXED);
    80007372:	02048713          	addi	a4,s1,32
    80007376:	6318                	ld	a4,0(a4)
    80007378:	f798                	sd	a4,40(a5)
      dst->wait_cycles = __atomic_load_n(&s->wait_cycles, __ATOMIC_RELAXED);
    8000737a:	02848713          	addi	a4,s1,40
    8000737e:	6318                	ld	a4,0(a4)
    80007380:	fb98                	sd	a4,48(a5)
      dst->hold_cycles = __atomic_load_n(&s->hold_cycles, __ATOMIC_RELAXED);
    80007382:	03048793          	addi	a5,s1,48
    80007386:	6398                	ld	a4,0(a5)
    80007388:	00699793          	slli	a5,s3,0x6
    8000738c:	97de                	add	a5,a5,s7
    8000738e:	ff98                	sd	a4,56(a5)
      dst->acq_count = __atomic_load_n(&sl->acq_count, __ATOMIC_RELAXED);
      dst->spin_iters = __atomic_load_n(&sl->contention_count, __ATOMIC_RELAXED);
      dst->wait_cycles = __atomic_load_n(&sl->wait_cycles, __ATOMIC_RELAXED);
      dst->hold_cycles = __atomic_load_n(&sl->hold_cycles, __ATOMIC_RELAXED);
    }
    count++;
    80007390:	2985                	addiw	s3,s3,1
  for (int i = 0; i < MAX_LOCK_STATS && count < req; i++) {
    80007392:	001a079b          	addiw	a5,s4,1
    80007396:	8a3e                	mv	s4,a5
    80007398:	0941                	addi	s2,s2,16
    8000739a:	2007a793          	slti	a5,a5,512
    8000739e:	cfad                	beqz	a5,80007418 <lockstat_to_user+0x142>
    800073a0:	0759dc63          	bge	s3,s5,80007418 <lockstat_to_user+0x142>
    if (!lock_registry[i].active || lock_registry[i].ptr == 0)
    800073a4:	00092783          	lw	a5,0(s2)
    800073a8:	d7ed                	beqz	a5,80007392 <lockstat_to_user+0xbc>
    800073aa:	00893483          	ld	s1,8(s2)
    800073ae:	d0f5                	beqz	s1,80007392 <lockstat_to_user+0xbc>
    if (lock_registry[i].type == LOCK_TYPE_SPIN) {
    800073b0:	00492783          	lw	a5,4(s2)
    800073b4:	eb99                	bnez	a5,800073ca <lockstat_to_user+0xf4>
      safestrcpy(dst->name, s->name ? s->name : "unknown", LOCK_NAME_MAX);
    800073b6:	00699513          	slli	a0,s3,0x6
    800073ba:	955e                	add	a0,a0,s7
    800073bc:	648c                	ld	a1,8(s1)
    800073be:	f9c9                	bnez	a1,80007350 <lockstat_to_user+0x7a>
    800073c0:	00002597          	auipc	a1,0x2
    800073c4:	3d058593          	addi	a1,a1,976 # 80009790 <etext+0x790>
    800073c8:	b761                	j	80007350 <lockstat_to_user+0x7a>
      safestrcpy(dst->name, sl->name ? sl->name : "unknown", LOCK_NAME_MAX);
    800073ca:	00699513          	slli	a0,s3,0x6
    800073ce:	955e                	add	a0,a0,s7
    800073d0:	68ac                	ld	a1,80(s1)
    800073d2:	cd95                	beqz	a1,8000740e <lockstat_to_user+0x138>
    800073d4:	8662                	mv	a2,s8
    800073d6:	b1bf90ef          	jal	80000ef0 <safestrcpy>
      dst->type = LOCK_TYPE_SLEEP;
    800073da:	00699793          	slli	a5,s3,0x6
    800073de:	97de                	add	a5,a5,s7
    800073e0:	0197ac23          	sw	s9,24(a5)
      dst->held = __atomic_load_n(&sl->locked, __ATOMIC_RELAXED) ? 1 : 0;
    800073e4:	4098                	lw	a4,0(s1)
    800073e6:	2701                	sext.w	a4,a4
    800073e8:	00e03733          	snez	a4,a4
    800073ec:	cfd8                	sw	a4,28(a5)
      dst->acq_count = __atomic_load_n(&sl->acq_count, __ATOMIC_RELAXED);
    800073ee:	06048713          	addi	a4,s1,96
    800073f2:	6318                	ld	a4,0(a4)
    800073f4:	f398                	sd	a4,32(a5)
      dst->spin_iters = __atomic_load_n(&sl->contention_count, __ATOMIC_RELAXED);
    800073f6:	06848713          	addi	a4,s1,104
    800073fa:	6318                	ld	a4,0(a4)
    800073fc:	f798                	sd	a4,40(a5)
      dst->wait_cycles = __atomic_load_n(&sl->wait_cycles, __ATOMIC_RELAXED);
    800073fe:	07048713          	addi	a4,s1,112
    80007402:	6318                	ld	a4,0(a4)
    80007404:	fb98                	sd	a4,48(a5)
      dst->hold_cycles = __atomic_load_n(&sl->hold_cycles, __ATOMIC_RELAXED);
    80007406:	07848793          	addi	a5,s1,120
    8000740a:	6398                	ld	a4,0(a5)
    8000740c:	bfb5                	j	80007388 <lockstat_to_user+0xb2>
      safestrcpy(dst->name, sl->name ? sl->name : "unknown", LOCK_NAME_MAX);
    8000740e:	00002597          	auipc	a1,0x2
    80007412:	38258593          	addi	a1,a1,898 # 80009790 <etext+0x790>
    80007416:	bf7d                	j	800073d4 <lockstat_to_user+0xfe>
  __atomic_store_n(&reg_flag, 0, __ATOMIC_RELEASE);
    80007418:	00006797          	auipc	a5,0x6
    8000741c:	ae478793          	addi	a5,a5,-1308 # 8000cefc <reg_flag>
    80007420:	0310000f          	fence	rw,w
    80007424:	0007a023          	sw	zero,0(a5)
  pop_off();
    80007428:	8e5f90ef          	jal	80000d0c <pop_off>
  }
  reg_release();

  if (count > 0) {
    8000742c:	03305363          	blez	s3,80007452 <lockstat_to_user+0x17c>
    uint64 bytes = (uint64)count * sizeof(struct lock_stat);
    80007430:	00699693          	slli	a3,s3,0x6
    if (uaddr > MAXVA - bytes) {
    80007434:	4785                	li	a5,1
    80007436:	179a                	slli	a5,a5,0x26
    80007438:	8f95                	sub	a5,a5,a3
    8000743a:	0567e063          	bltu	a5,s6,8000747a <lockstat_to_user+0x1a4>
      releasesleep(&snap_lock);
      return -1;
    }
    if (either_copyout(1, uaddr, snap_buf, bytes) < 0) {
    8000743e:	00024617          	auipc	a2,0x24
    80007442:	0da60613          	addi	a2,a2,218 # 8002b518 <snap_buf>
    80007446:	85da                	mv	a1,s6
    80007448:	4505                	li	a0,1
    8000744a:	82efb0ef          	jal	80002478 <either_copyout>
    8000744e:	04054663          	bltz	a0,8000749a <lockstat_to_user+0x1c4>
      releasesleep(&snap_lock);
      return -1;
    }
  }

  releasesleep(&snap_lock);
    80007452:	00024517          	auipc	a0,0x24
    80007456:	03650513          	addi	a0,a0,54 # 8002b488 <snap_lock>
    8000745a:	b86fd0ef          	jal	800047e0 <releasesleep>
  return count;
    8000745e:	64a6                	ld	s1,72(sp)
    80007460:	6906                	ld	s2,64(sp)
    80007462:	7a42                	ld	s4,48(sp)
    80007464:	7aa2                	ld	s5,40(sp)
    80007466:	7b02                	ld	s6,32(sp)
    80007468:	6be2                	ld	s7,24(sp)
    8000746a:	6c42                	ld	s8,16(sp)
    8000746c:	6ca2                	ld	s9,8(sp)
}
    8000746e:	854e                	mv	a0,s3
    80007470:	60e6                	ld	ra,88(sp)
    80007472:	6446                	ld	s0,80(sp)
    80007474:	79e2                	ld	s3,56(sp)
    80007476:	6125                	addi	sp,sp,96
    80007478:	8082                	ret
      releasesleep(&snap_lock);
    8000747a:	00024517          	auipc	a0,0x24
    8000747e:	00e50513          	addi	a0,a0,14 # 8002b488 <snap_lock>
    80007482:	b5efd0ef          	jal	800047e0 <releasesleep>
      return -1;
    80007486:	59fd                	li	s3,-1
    80007488:	64a6                	ld	s1,72(sp)
    8000748a:	6906                	ld	s2,64(sp)
    8000748c:	7a42                	ld	s4,48(sp)
    8000748e:	7aa2                	ld	s5,40(sp)
    80007490:	7b02                	ld	s6,32(sp)
    80007492:	6be2                	ld	s7,24(sp)
    80007494:	6c42                	ld	s8,16(sp)
    80007496:	6ca2                	ld	s9,8(sp)
    80007498:	bfd9                	j	8000746e <lockstat_to_user+0x198>
      releasesleep(&snap_lock);
    8000749a:	00024517          	auipc	a0,0x24
    8000749e:	fee50513          	addi	a0,a0,-18 # 8002b488 <snap_lock>
    800074a2:	b3efd0ef          	jal	800047e0 <releasesleep>
      return -1;
    800074a6:	59fd                	li	s3,-1
    800074a8:	64a6                	ld	s1,72(sp)
    800074aa:	6906                	ld	s2,64(sp)
    800074ac:	7a42                	ld	s4,48(sp)
    800074ae:	7aa2                	ld	s5,40(sp)
    800074b0:	7b02                	ld	s6,32(sp)
    800074b2:	6be2                	ld	s7,24(sp)
    800074b4:	6c42                	ld	s8,16(sp)
    800074b6:	6ca2                	ld	s9,8(sp)
    800074b8:	bf5d                	j	8000746e <lockstat_to_user+0x198>
    800074ba:	7b02                	ld	s6,32(sp)
    return -1;
    800074bc:	59fd                	li	s3,-1
    800074be:	bf45                	j	8000746e <lockstat_to_user+0x198>
	...

0000000080008000 <_trampoline>:
    80008000:	14051073          	csrw	sscratch,a0
    80008004:	02000537          	lui	a0,0x2000
    80008008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000800a:	0536                	slli	a0,a0,0xd
    8000800c:	02153423          	sd	ra,40(a0)
    80008010:	02253823          	sd	sp,48(a0)
    80008014:	02353c23          	sd	gp,56(a0)
    80008018:	04453023          	sd	tp,64(a0)
    8000801c:	04553423          	sd	t0,72(a0)
    80008020:	04653823          	sd	t1,80(a0)
    80008024:	04753c23          	sd	t2,88(a0)
    80008028:	f120                	sd	s0,96(a0)
    8000802a:	f524                	sd	s1,104(a0)
    8000802c:	fd2c                	sd	a1,120(a0)
    8000802e:	e150                	sd	a2,128(a0)
    80008030:	e554                	sd	a3,136(a0)
    80008032:	e958                	sd	a4,144(a0)
    80008034:	ed5c                	sd	a5,152(a0)
    80008036:	0b053023          	sd	a6,160(a0)
    8000803a:	0b153423          	sd	a7,168(a0)
    8000803e:	0b253823          	sd	s2,176(a0)
    80008042:	0b353c23          	sd	s3,184(a0)
    80008046:	0d453023          	sd	s4,192(a0)
    8000804a:	0d553423          	sd	s5,200(a0)
    8000804e:	0d653823          	sd	s6,208(a0)
    80008052:	0d753c23          	sd	s7,216(a0)
    80008056:	0f853023          	sd	s8,224(a0)
    8000805a:	0f953423          	sd	s9,232(a0)
    8000805e:	0fa53823          	sd	s10,240(a0)
    80008062:	0fb53c23          	sd	s11,248(a0)
    80008066:	11c53023          	sd	t3,256(a0)
    8000806a:	11d53423          	sd	t4,264(a0)
    8000806e:	11e53823          	sd	t5,272(a0)
    80008072:	11f53c23          	sd	t6,280(a0)
    80008076:	140022f3          	csrr	t0,sscratch
    8000807a:	06553823          	sd	t0,112(a0)
    8000807e:	00853103          	ld	sp,8(a0)
    80008082:	02053203          	ld	tp,32(a0)
    80008086:	01053283          	ld	t0,16(a0)
    8000808a:	00053303          	ld	t1,0(a0)
    8000808e:	12000073          	sfence.vma
    80008092:	18031073          	csrw	satp,t1
    80008096:	12000073          	sfence.vma
    8000809a:	9282                	jalr	t0

000000008000809c <userret>:
    8000809c:	0000100f          	fence.i
    800080a0:	12000073          	sfence.vma
    800080a4:	18051073          	csrw	satp,a0
    800080a8:	12000073          	sfence.vma
    800080ac:	02000537          	lui	a0,0x2000
    800080b0:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800080b2:	0536                	slli	a0,a0,0xd
    800080b4:	02853083          	ld	ra,40(a0)
    800080b8:	03053103          	ld	sp,48(a0)
    800080bc:	03853183          	ld	gp,56(a0)
    800080c0:	04053203          	ld	tp,64(a0)
    800080c4:	04853283          	ld	t0,72(a0)
    800080c8:	05053303          	ld	t1,80(a0)
    800080cc:	05853383          	ld	t2,88(a0)
    800080d0:	7120                	ld	s0,96(a0)
    800080d2:	7524                	ld	s1,104(a0)
    800080d4:	7d2c                	ld	a1,120(a0)
    800080d6:	6150                	ld	a2,128(a0)
    800080d8:	6554                	ld	a3,136(a0)
    800080da:	6958                	ld	a4,144(a0)
    800080dc:	6d5c                	ld	a5,152(a0)
    800080de:	0a053803          	ld	a6,160(a0)
    800080e2:	0a853883          	ld	a7,168(a0)
    800080e6:	0b053903          	ld	s2,176(a0)
    800080ea:	0b853983          	ld	s3,184(a0)
    800080ee:	0c053a03          	ld	s4,192(a0)
    800080f2:	0c853a83          	ld	s5,200(a0)
    800080f6:	0d053b03          	ld	s6,208(a0)
    800080fa:	0d853b83          	ld	s7,216(a0)
    800080fe:	0e053c03          	ld	s8,224(a0)
    80008102:	0e853c83          	ld	s9,232(a0)
    80008106:	0f053d03          	ld	s10,240(a0)
    8000810a:	0f853d83          	ld	s11,248(a0)
    8000810e:	10053e03          	ld	t3,256(a0)
    80008112:	10853e83          	ld	t4,264(a0)
    80008116:	11053f03          	ld	t5,272(a0)
    8000811a:	11853f83          	ld	t6,280(a0)
    8000811e:	7928                	ld	a0,112(a0)
    80008120:	10200073          	sret
	...
