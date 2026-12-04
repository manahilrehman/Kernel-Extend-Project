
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
    80000004:	df813103          	ld	sp,-520(sp) # 8000cdf8 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffc93a7>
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
    8000011c:	358020ef          	jal	80002474 <either_copyin>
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
    80000198:	cac50513          	addi	a0,a0,-852 # 80014e40 <cons>
    8000019c:	2ed000ef          	jal	80000c88 <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00015497          	auipc	s1,0x15
    800001a4:	ca048493          	addi	s1,s1,-864 # 80014e40 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00015917          	auipc	s2,0x15
    800001ac:	d6090913          	addi	s2,s2,-672 # 80014f08 <cons+0xc8>
  while (n > 0) {
    800001b0:	0d305263          	blez	s3,80000274 <consoleread+0xfc>
    while (cons.r == cons.w) {
    800001b4:	0c84a783          	lw	a5,200(s1)
    800001b8:	0cc4a703          	lw	a4,204(s1)
    800001bc:	0af71763          	bne	a4,a5,8000026a <consoleread+0xf2>
      if (killed(myproc())) {
    800001c0:	045010ef          	jal	80001a04 <myproc>
    800001c4:	130020ef          	jal	800022f4 <killed>
    800001c8:	e925                	bnez	a0,80000238 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    800001ca:	854a                	mv	a0,s2
    800001cc:	6af010ef          	jal	8000207a <sleep_prepare>
      release(&cons.lock);
    800001d0:	8526                	mv	a0,s1
    800001d2:	383000ef          	jal	80000d54 <release>
      sleep();
    800001d6:	6e1010ef          	jal	800020b6 <sleep>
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
    800001f2:	c5270713          	addi	a4,a4,-942 # 80014e40 <cons>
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
    80000220:	208020ef          	jal	80002428 <either_copyout>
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
    8000023c:	c0850513          	addi	a0,a0,-1016 # 80014e40 <cons>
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
    80000262:	caf72523          	sw	a5,-854(a4) # 80014f08 <cons+0xc8>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00015517          	auipc	a0,0x15
    80000278:	bcc50513          	addi	a0,a0,-1076 # 80014e40 <cons>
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
    800002cc:	b7850513          	addi	a0,a0,-1160 # 80014e40 <cons>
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
    800002ea:	1d6020ef          	jal	800024c0 <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ee:	00015517          	auipc	a0,0x15
    800002f2:	b5250513          	addi	a0,a0,-1198 # 80014e40 <cons>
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
    80000310:	b3470713          	addi	a4,a4,-1228 # 80014e40 <cons>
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
    80000336:	b0e70713          	addi	a4,a4,-1266 # 80014e40 <cons>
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
    80000360:	bac72703          	lw	a4,-1108(a4) # 80014f08 <cons+0xc8>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00015717          	auipc	a4,0x15
    80000376:	ace70713          	addi	a4,a4,-1330 # 80014e40 <cons>
    8000037a:	0d072783          	lw	a5,208(a4)
    8000037e:	0cc72703          	lw	a4,204(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00015497          	auipc	s1,0x15
    80000386:	abe48493          	addi	s1,s1,-1346 # 80014e40 <cons>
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
    800003c8:	a7c70713          	addi	a4,a4,-1412 # 80014e40 <cons>
    800003cc:	0d072783          	lw	a5,208(a4)
    800003d0:	0cc72703          	lw	a4,204(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00015717          	auipc	a4,0x15
    800003de:	b2f72b23          	sw	a5,-1226(a4) # 80014f10 <cons+0xd0>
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
    800003fc:	a4878793          	addi	a5,a5,-1464 # 80014e40 <cons>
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
    8000041e:	aec7a923          	sw	a2,-1294(a5) # 80014f0c <cons+0xcc>
        wakeup(&cons.r);
    80000422:	00015517          	auipc	a0,0x15
    80000426:	ae650513          	addi	a0,a0,-1306 # 80014f08 <cons+0xc8>
    8000042a:	4bd010ef          	jal	800020e6 <wakeup>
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
    80000444:	a0050513          	addi	a0,a0,-1536 # 80014e40 <cons>
    80000448:	782000ef          	jal	80000bca <initlock>

  uartinit();
    8000044c:	46a000ef          	jal	800008b6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00029797          	auipc	a5,0x29
    80000454:	9a078793          	addi	a5,a5,-1632 # 80028df0 <devsw>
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
    80000488:	6c0060ef          	jal	80006b48 <klog_putc>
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
    8000054e:	8ca7a783          	lw	a5,-1846(a5) # 8000ce14 <panicking>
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
    80000594:	98850513          	addi	a0,a0,-1656 # 80014f18 <pr>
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
    80000790:	6887a783          	lw	a5,1672(a5) # 8000ce14 <panicking>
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
    800007b6:	00014517          	auipc	a0,0x14
    800007ba:	76250513          	addi	a0,a0,1890 # 80014f18 <pr>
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
    8000086a:	5a97a723          	sw	s1,1454(a5) # 8000ce14 <panicking>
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
    8000088c:	5897a423          	sw	s1,1416(a5) # 8000ce10 <panicked>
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
    800008a6:	67650513          	addi	a0,a0,1654 # 80014f18 <pr>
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
    800008fc:	66850513          	addi	a0,a0,1640 # 80014f60 <tx_lock>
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
    80000920:	64450513          	addi	a0,a0,1604 # 80014f60 <tx_lock>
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
    8000093e:	4e290913          	addi	s2,s2,1250 # 8000ce1c <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000942:	0000c997          	auipc	s3,0xc
    80000946:	4d698993          	addi	s3,s3,1238 # 8000ce18 <tx_chan>
      release(&tx_lock);
    8000094a:	00014497          	auipc	s1,0x14
    8000094e:	61648493          	addi	s1,s1,1558 # 80014f60 <tx_lock>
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
    8000095c:	71e010ef          	jal	8000207a <sleep_prepare>
      release(&tx_lock);
    80000960:	8526                	mv	a0,s1
    80000962:	3f2000ef          	jal	80000d54 <release>
      sleep();
    80000966:	750010ef          	jal	800020b6 <sleep>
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
    8000099e:	5c650513          	addi	a0,a0,1478 # 80014f60 <tx_lock>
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
    800009c2:	4567a783          	lw	a5,1110(a5) # 8000ce14 <panicking>
    800009c6:	cf95                	beqz	a5,80000a02 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009c8:	0000c797          	auipc	a5,0xc
    800009cc:	4487a783          	lw	a5,1096(a5) # 8000ce10 <panicked>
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
    800009f2:	4267a783          	lw	a5,1062(a5) # 8000ce14 <panicking>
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
    80000a28:	53c50513          	addi	a0,a0,1340 # 80014f60 <tx_lock>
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
    80000a42:	52250513          	addi	a0,a0,1314 # 80014f60 <tx_lock>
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
    80000a6a:	3a07ab23          	sw	zero,950(a5) # 8000ce1c <tx_busy>
    wakeup(&tx_chan);
    80000a6e:	0000c517          	auipc	a0,0xc
    80000a72:	3aa50513          	addi	a0,a0,938 # 8000ce18 <tx_chan>
    80000a76:	670010ef          	jal	800020e6 <wakeup>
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
    80000a98:	9c478793          	addi	a5,a5,-1596 # 80035458 <end>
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
    80000ac2:	4ea90913          	addi	s2,s2,1258 # 80014fa8 <kmem>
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
    80000b50:	45c50513          	addi	a0,a0,1116 # 80014fa8 <kmem>
    80000b54:	076000ef          	jal	80000bca <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b58:	45c5                	li	a1,17
    80000b5a:	05ee                	slli	a1,a1,0x1b
    80000b5c:	00035517          	auipc	a0,0x35
    80000b60:	8fc50513          	addi	a0,a0,-1796 # 80035458 <end>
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
    80000b7e:	42e50513          	addi	a0,a0,1070 # 80014fa8 <kmem>
    80000b82:	106000ef          	jal	80000c88 <acquire>
  r = kmem.freelist;
    80000b86:	00014497          	auipc	s1,0x14
    80000b8a:	46a4b483          	ld	s1,1130(s1) # 80014ff0 <kmem+0x48>
  if (r)
    80000b8e:	c49d                	beqz	s1,80000bbc <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b90:	609c                	ld	a5,0(s1)
    80000b92:	00014717          	auipc	a4,0x14
    80000b96:	44f73f23          	sd	a5,1118(a4) # 80014ff0 <kmem+0x48>
  release(&kmem.lock);
    80000b9a:	00014517          	auipc	a0,0x14
    80000b9e:	40e50513          	addi	a0,a0,1038 # 80014fa8 <kmem>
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
    80000bc0:	3ec50513          	addi	a0,a0,1004 # 80014fa8 <kmem>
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
    80000bf4:	432060ef          	jal	80007026 <lockstat_register_spin>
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
    80000c10:	454060ef          	jal	80007064 <lockstat_unregister>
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
    80000c38:	5ad000ef          	jal	800019e4 <mycpu>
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
    80000c5e:	587000ef          	jal	800019e4 <mycpu>
    80000c62:	5d3c                	lw	a5,120(a0)
    80000c64:	cb99                	beqz	a5,80000c7a <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c66:	57f000ef          	jal	800019e4 <mycpu>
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
    80000c7a:	56b000ef          	jal	800019e4 <mycpu>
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
    80000cce:	517000ef          	jal	800019e4 <mycpu>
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
    80000d14:	4d1000ef          	jal	800019e4 <mycpu>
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
    80000f5a:	277000ef          	jal	800019d0 <cpuid>
    lockstat_init();    // lock statistics registry (Module 8)
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000f5e:	0000c717          	auipc	a4,0xc
    80000f62:	ec270713          	addi	a4,a4,-318 # 8000ce20 <started>
  if (cpuid() == 0) {
    80000f66:	c51d                	beqz	a0,80000f94 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000f68:	431c                	lw	a5,0(a4)
    80000f6a:	0230000f          	fence	r,rw
    80000f6e:	2781                	sext.w	a5,a5
    80000f70:	dfe5                	beqz	a5,80000f68 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000f72:	25f000ef          	jal	800019d0 <cpuid>
    80000f76:	85aa                	mv	a1,a0
    80000f78:	00008517          	auipc	a0,0x8
    80000f7c:	12050513          	addi	a0,a0,288 # 80009098 <etext+0x98>
    80000f80:	dacff0ef          	jal	8000052c <printk>
    kvminithart();  // turn on paging
    80000f84:	092000ef          	jal	80001016 <kvminithart>
    trapinithart(); // install kernel trap vector
    80000f88:	019010ef          	jal	800027a0 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000f8c:	02c050ef          	jal	80005fb8 <plicinithart>
  }

  scheduler();
    80000f90:	71d000ef          	jal	80001eac <scheduler>
    consoleinit();
    80000f94:	c9cff0ef          	jal	80000430 <consoleinit>
    klog_init();
    80000f98:	357050ef          	jal	80006aee <klog_init>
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
    80000fc8:	2ea000ef          	jal	800012b2 <kvminit>
    kvminithart();      // turn on paging
    80000fcc:	04a000ef          	jal	80001016 <kvminithart>
    procinit();         // process table
    80000fd0:	157000ef          	jal	80001926 <procinit>
    trapinit();         // trap vectors
    80000fd4:	7a8010ef          	jal	8000277c <trapinit>
    trapinithart();     // install kernel trap vector
    80000fd8:	7c8010ef          	jal	800027a0 <trapinithart>
    plicinit();         // set up interrupt controller
    80000fdc:	7c3040ef          	jal	80005f9e <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000fe0:	7d9040ef          	jal	80005fb8 <plicinithart>
    binit();            // buffer cache
    80000fe4:	09c020ef          	jal	80003080 <binit>
    iinit();            // inode table
    80000fe8:	602020ef          	jal	800035ea <iinit>
    fileinit();         // file table
    80000fec:	74a030ef          	jal	80004736 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000ff0:	0be050ef          	jal	800060ae <virtio_disk_init>
    shminit();          // shared memory table
    80000ff4:	648050ef          	jal	8000663c <shminit>
    rtc_init();         // real-time clock driver (Module 6)
    80000ff8:	667050ef          	jal	80006e5e <rtc_init>
    lockstat_init();    // lock statistics registry (Module 8)
    80000ffc:	144060ef          	jal	80007140 <lockstat_init>
    userinit();         // first user process
    80001000:	4f9000ef          	jal	80001cf8 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80001004:	0000c797          	auipc	a5,0xc
    80001008:	e1c78793          	addi	a5,a5,-484 # 8000ce20 <started>
    8000100c:	4705                	li	a4,1
    8000100e:	0310000f          	fence	rw,w
    80001012:	c398                	sw	a4,0(a5)
    80001014:	bfb5                	j	80000f90 <main+0x3e>

0000000080001016 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80001016:	1141                	addi	sp,sp,-16
    80001018:	e406                	sd	ra,8(sp)
    8000101a:	e022                	sd	s0,0(sp)
    8000101c:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    8000101e:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80001022:	0000c797          	auipc	a5,0xc
    80001026:	e067b783          	ld	a5,-506(a5) # 8000ce28 <kernel_pagetable>
    8000102a:	83b1                	srli	a5,a5,0xc
    8000102c:	577d                	li	a4,-1
    8000102e:	177e                	slli	a4,a4,0x3f
    80001030:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    80001032:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80001036:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    8000103a:	60a2                	ld	ra,8(sp)
    8000103c:	6402                	ld	s0,0(sp)
    8000103e:	0141                	addi	sp,sp,16
    80001040:	8082                	ret

0000000080001042 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80001042:	7139                	addi	sp,sp,-64
    80001044:	fc06                	sd	ra,56(sp)
    80001046:	f822                	sd	s0,48(sp)
    80001048:	f426                	sd	s1,40(sp)
    8000104a:	f04a                	sd	s2,32(sp)
    8000104c:	ec4e                	sd	s3,24(sp)
    8000104e:	e852                	sd	s4,16(sp)
    80001050:	e456                	sd	s5,8(sp)
    80001052:	e05a                	sd	s6,0(sp)
    80001054:	0080                	addi	s0,sp,64
    80001056:	84aa                	mv	s1,a0
    80001058:	89ae                	mv	s3,a1
    8000105a:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    8000105c:	57fd                	li	a5,-1
    8000105e:	83e9                	srli	a5,a5,0x1a
    80001060:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80001062:	4ab1                	li	s5,12
  if (va >= MAXVA)
    80001064:	04b7e263          	bltu	a5,a1,800010a8 <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80001068:	0149d933          	srl	s2,s3,s4
    8000106c:	1ff97913          	andi	s2,s2,511
    80001070:	090e                	slli	s2,s2,0x3
    80001072:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80001074:	00093483          	ld	s1,0(s2)
    80001078:	0014f793          	andi	a5,s1,1
    8000107c:	cf85                	beqz	a5,800010b4 <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    8000107e:	80a9                	srli	s1,s1,0xa
    80001080:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--) {
    80001082:	3a5d                	addiw	s4,s4,-9
    80001084:	ff5a12e3          	bne	s4,s5,80001068 <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80001088:	00c9d513          	srli	a0,s3,0xc
    8000108c:	1ff57513          	andi	a0,a0,511
    80001090:	050e                	slli	a0,a0,0x3
    80001092:	9526                	add	a0,a0,s1
}
    80001094:	70e2                	ld	ra,56(sp)
    80001096:	7442                	ld	s0,48(sp)
    80001098:	74a2                	ld	s1,40(sp)
    8000109a:	7902                	ld	s2,32(sp)
    8000109c:	69e2                	ld	s3,24(sp)
    8000109e:	6a42                	ld	s4,16(sp)
    800010a0:	6aa2                	ld	s5,8(sp)
    800010a2:	6b02                	ld	s6,0(sp)
    800010a4:	6121                	addi	sp,sp,64
    800010a6:	8082                	ret
    panic("walk");
    800010a8:	00008517          	auipc	a0,0x8
    800010ac:	00850513          	addi	a0,a0,8 # 800090b0 <etext+0xb0>
    800010b0:	fa6ff0ef          	jal	80000856 <panic>
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    800010b4:	020b0263          	beqz	s6,800010d8 <walk+0x96>
    800010b8:	ab9ff0ef          	jal	80000b70 <kalloc>
    800010bc:	84aa                	mv	s1,a0
    800010be:	d979                	beqz	a0,80001094 <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    800010c0:	6605                	lui	a2,0x1
    800010c2:	4581                	li	a1,0
    800010c4:	cd9ff0ef          	jal	80000d9c <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    800010c8:	00c4d793          	srli	a5,s1,0xc
    800010cc:	07aa                	slli	a5,a5,0xa
    800010ce:	0017e793          	ori	a5,a5,1
    800010d2:	00f93023          	sd	a5,0(s2)
    800010d6:	b775                	j	80001082 <walk+0x40>
        return 0;
    800010d8:	4501                	li	a0,0
    800010da:	bf6d                	j	80001094 <walk+0x52>

00000000800010dc <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    800010dc:	57fd                	li	a5,-1
    800010de:	83e9                	srli	a5,a5,0x1a
    800010e0:	00b7f463          	bgeu	a5,a1,800010e8 <walkaddr+0xc>
    return 0;
    800010e4:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    800010e6:	8082                	ret
{
    800010e8:	1141                	addi	sp,sp,-16
    800010ea:	e406                	sd	ra,8(sp)
    800010ec:	e022                	sd	s0,0(sp)
    800010ee:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    800010f0:	4601                	li	a2,0
    800010f2:	f51ff0ef          	jal	80001042 <walk>
  if (pte == 0)
    800010f6:	c901                	beqz	a0,80001106 <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    800010f8:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    800010fa:	0117f693          	andi	a3,a5,17
    800010fe:	4745                	li	a4,17
    return 0;
    80001100:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    80001102:	00e68663          	beq	a3,a4,8000110e <walkaddr+0x32>
}
    80001106:	60a2                	ld	ra,8(sp)
    80001108:	6402                	ld	s0,0(sp)
    8000110a:	0141                	addi	sp,sp,16
    8000110c:	8082                	ret
  pa = PTE2PA(*pte);
    8000110e:	83a9                	srli	a5,a5,0xa
    80001110:	00c79513          	slli	a0,a5,0xc
  return pa;
    80001114:	bfcd                	j	80001106 <walkaddr+0x2a>

0000000080001116 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001116:	715d                	addi	sp,sp,-80
    80001118:	e486                	sd	ra,72(sp)
    8000111a:	e0a2                	sd	s0,64(sp)
    8000111c:	fc26                	sd	s1,56(sp)
    8000111e:	f84a                	sd	s2,48(sp)
    80001120:	f44e                	sd	s3,40(sp)
    80001122:	f052                	sd	s4,32(sp)
    80001124:	ec56                	sd	s5,24(sp)
    80001126:	e85a                	sd	s6,16(sp)
    80001128:	e45e                	sd	s7,8(sp)
    8000112a:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    8000112c:	03459793          	slli	a5,a1,0x34
    80001130:	eba1                	bnez	a5,80001180 <mappages+0x6a>
    80001132:	8a2a                	mv	s4,a0
    80001134:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    80001136:	03461793          	slli	a5,a2,0x34
    8000113a:	eba9                	bnez	a5,8000118c <mappages+0x76>
    panic("mappages: size not aligned");

  if (size == 0)
    8000113c:	ce31                	beqz	a2,80001198 <mappages+0x82>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    8000113e:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    80001142:	80060613          	addi	a2,a2,-2048
    80001146:	00b60933          	add	s2,a2,a1
  a = va;
    8000114a:	84ae                	mv	s1,a1
  for (;;) {
    if ((pte = walk(pagetable, a, 1)) == 0)
    8000114c:	4b05                	li	s6,1
    8000114e:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    80001152:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001154:	865a                	mv	a2,s6
    80001156:	85a6                	mv	a1,s1
    80001158:	8552                	mv	a0,s4
    8000115a:	ee9ff0ef          	jal	80001042 <walk>
    8000115e:	c929                	beqz	a0,800011b0 <mappages+0x9a>
    if (*pte & PTE_V)
    80001160:	611c                	ld	a5,0(a0)
    80001162:	8b85                	andi	a5,a5,1
    80001164:	e3a1                	bnez	a5,800011a4 <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001166:	013487b3          	add	a5,s1,s3
    8000116a:	83b1                	srli	a5,a5,0xc
    8000116c:	07aa                	slli	a5,a5,0xa
    8000116e:	0157e7b3          	or	a5,a5,s5
    80001172:	0017e793          	ori	a5,a5,1
    80001176:	e11c                	sd	a5,0(a0)
    if (a == last)
    80001178:	05248863          	beq	s1,s2,800011c8 <mappages+0xb2>
    a += PGSIZE;
    8000117c:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    8000117e:	bfd9                	j	80001154 <mappages+0x3e>
    panic("mappages: va not aligned");
    80001180:	00008517          	auipc	a0,0x8
    80001184:	f3850513          	addi	a0,a0,-200 # 800090b8 <etext+0xb8>
    80001188:	eceff0ef          	jal	80000856 <panic>
    panic("mappages: size not aligned");
    8000118c:	00008517          	auipc	a0,0x8
    80001190:	f4c50513          	addi	a0,a0,-180 # 800090d8 <etext+0xd8>
    80001194:	ec2ff0ef          	jal	80000856 <panic>
    panic("mappages: size");
    80001198:	00008517          	auipc	a0,0x8
    8000119c:	f6050513          	addi	a0,a0,-160 # 800090f8 <etext+0xf8>
    800011a0:	eb6ff0ef          	jal	80000856 <panic>
      panic("mappages: remap");
    800011a4:	00008517          	auipc	a0,0x8
    800011a8:	f6450513          	addi	a0,a0,-156 # 80009108 <etext+0x108>
    800011ac:	eaaff0ef          	jal	80000856 <panic>
      return -1;
    800011b0:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800011b2:	60a6                	ld	ra,72(sp)
    800011b4:	6406                	ld	s0,64(sp)
    800011b6:	74e2                	ld	s1,56(sp)
    800011b8:	7942                	ld	s2,48(sp)
    800011ba:	79a2                	ld	s3,40(sp)
    800011bc:	7a02                	ld	s4,32(sp)
    800011be:	6ae2                	ld	s5,24(sp)
    800011c0:	6b42                	ld	s6,16(sp)
    800011c2:	6ba2                	ld	s7,8(sp)
    800011c4:	6161                	addi	sp,sp,80
    800011c6:	8082                	ret
  return 0;
    800011c8:	4501                	li	a0,0
    800011ca:	b7e5                	j	800011b2 <mappages+0x9c>

00000000800011cc <kvmmap>:
{
    800011cc:	1141                	addi	sp,sp,-16
    800011ce:	e406                	sd	ra,8(sp)
    800011d0:	e022                	sd	s0,0(sp)
    800011d2:	0800                	addi	s0,sp,16
    800011d4:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    800011d6:	86b2                	mv	a3,a2
    800011d8:	863e                	mv	a2,a5
    800011da:	f3dff0ef          	jal	80001116 <mappages>
    800011de:	e509                	bnez	a0,800011e8 <kvmmap+0x1c>
}
    800011e0:	60a2                	ld	ra,8(sp)
    800011e2:	6402                	ld	s0,0(sp)
    800011e4:	0141                	addi	sp,sp,16
    800011e6:	8082                	ret
    panic("kvmmap");
    800011e8:	00008517          	auipc	a0,0x8
    800011ec:	f3050513          	addi	a0,a0,-208 # 80009118 <etext+0x118>
    800011f0:	e66ff0ef          	jal	80000856 <panic>

00000000800011f4 <kvmmake>:
{
    800011f4:	1101                	addi	sp,sp,-32
    800011f6:	ec06                	sd	ra,24(sp)
    800011f8:	e822                	sd	s0,16(sp)
    800011fa:	e426                	sd	s1,8(sp)
    800011fc:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    800011fe:	973ff0ef          	jal	80000b70 <kalloc>
    80001202:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    80001204:	6605                	lui	a2,0x1
    80001206:	4581                	li	a1,0
    80001208:	b95ff0ef          	jal	80000d9c <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    8000120c:	4719                	li	a4,6
    8000120e:	6685                	lui	a3,0x1
    80001210:	10000637          	lui	a2,0x10000
    80001214:	85b2                	mv	a1,a2
    80001216:	8526                	mv	a0,s1
    80001218:	fb5ff0ef          	jal	800011cc <kvmmap>
  kvmmap(kpgtbl, RTC_MMIO_BASE, RTC_MMIO_BASE, PGSIZE, PTE_R | PTE_W);
    8000121c:	4719                	li	a4,6
    8000121e:	6685                	lui	a3,0x1
    80001220:	00101637          	lui	a2,0x101
    80001224:	85b2                	mv	a1,a2
    80001226:	8526                	mv	a0,s1
    80001228:	fa5ff0ef          	jal	800011cc <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    8000122c:	4719                	li	a4,6
    8000122e:	6685                	lui	a3,0x1
    80001230:	10001637          	lui	a2,0x10001
    80001234:	85b2                	mv	a1,a2
    80001236:	8526                	mv	a0,s1
    80001238:	f95ff0ef          	jal	800011cc <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    8000123c:	4719                	li	a4,6
    8000123e:	040006b7          	lui	a3,0x4000
    80001242:	0c000637          	lui	a2,0xc000
    80001246:	85b2                	mv	a1,a2
    80001248:	8526                	mv	a0,s1
    8000124a:	f83ff0ef          	jal	800011cc <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    8000124e:	4729                	li	a4,10
    80001250:	80008697          	auipc	a3,0x80008
    80001254:	db068693          	addi	a3,a3,-592 # 9000 <_entry-0x7fff7000>
    80001258:	4605                	li	a2,1
    8000125a:	067e                	slli	a2,a2,0x1f
    8000125c:	85b2                	mv	a1,a2
    8000125e:	8526                	mv	a0,s1
    80001260:	f6dff0ef          	jal	800011cc <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    80001264:	4719                	li	a4,6
    80001266:	00008697          	auipc	a3,0x8
    8000126a:	d9a68693          	addi	a3,a3,-614 # 80009000 <etext>
    8000126e:	47c5                	li	a5,17
    80001270:	07ee                	slli	a5,a5,0x1b
    80001272:	40d786b3          	sub	a3,a5,a3
    80001276:	00008617          	auipc	a2,0x8
    8000127a:	d8a60613          	addi	a2,a2,-630 # 80009000 <etext>
    8000127e:	85b2                	mv	a1,a2
    80001280:	8526                	mv	a0,s1
    80001282:	f4bff0ef          	jal	800011cc <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001286:	4729                	li	a4,10
    80001288:	6685                	lui	a3,0x1
    8000128a:	00007617          	auipc	a2,0x7
    8000128e:	d7660613          	addi	a2,a2,-650 # 80008000 <_trampoline>
    80001292:	040005b7          	lui	a1,0x4000
    80001296:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001298:	05b2                	slli	a1,a1,0xc
    8000129a:	8526                	mv	a0,s1
    8000129c:	f31ff0ef          	jal	800011cc <kvmmap>
  proc_mapstacks(kpgtbl);
    800012a0:	8526                	mv	a0,s1
    800012a2:	5ec000ef          	jal	8000188e <proc_mapstacks>
}
    800012a6:	8526                	mv	a0,s1
    800012a8:	60e2                	ld	ra,24(sp)
    800012aa:	6442                	ld	s0,16(sp)
    800012ac:	64a2                	ld	s1,8(sp)
    800012ae:	6105                	addi	sp,sp,32
    800012b0:	8082                	ret

00000000800012b2 <kvminit>:
{
    800012b2:	1141                	addi	sp,sp,-16
    800012b4:	e406                	sd	ra,8(sp)
    800012b6:	e022                	sd	s0,0(sp)
    800012b8:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800012ba:	f3bff0ef          	jal	800011f4 <kvmmake>
    800012be:	0000c797          	auipc	a5,0xc
    800012c2:	b6a7b523          	sd	a0,-1174(a5) # 8000ce28 <kernel_pagetable>
}
    800012c6:	60a2                	ld	ra,8(sp)
    800012c8:	6402                	ld	s0,0(sp)
    800012ca:	0141                	addi	sp,sp,16
    800012cc:	8082                	ret

00000000800012ce <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    800012ce:	1101                	addi	sp,sp,-32
    800012d0:	ec06                	sd	ra,24(sp)
    800012d2:	e822                	sd	s0,16(sp)
    800012d4:	e426                	sd	s1,8(sp)
    800012d6:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    800012d8:	899ff0ef          	jal	80000b70 <kalloc>
    800012dc:	84aa                	mv	s1,a0
  if (pagetable == 0)
    800012de:	c509                	beqz	a0,800012e8 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800012e0:	6605                	lui	a2,0x1
    800012e2:	4581                	li	a1,0
    800012e4:	ab9ff0ef          	jal	80000d9c <memset>
  return pagetable;
}
    800012e8:	8526                	mv	a0,s1
    800012ea:	60e2                	ld	ra,24(sp)
    800012ec:	6442                	ld	s0,16(sp)
    800012ee:	64a2                	ld	s1,8(sp)
    800012f0:	6105                	addi	sp,sp,32
    800012f2:	8082                	ret

00000000800012f4 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800012f4:	7139                	addi	sp,sp,-64
    800012f6:	fc06                	sd	ra,56(sp)
    800012f8:	f822                	sd	s0,48(sp)
    800012fa:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    800012fc:	03459793          	slli	a5,a1,0x34
    80001300:	e38d                	bnez	a5,80001322 <uvmunmap+0x2e>
    80001302:	f04a                	sd	s2,32(sp)
    80001304:	ec4e                	sd	s3,24(sp)
    80001306:	e852                	sd	s4,16(sp)
    80001308:	e456                	sd	s5,8(sp)
    8000130a:	e05a                	sd	s6,0(sp)
    8000130c:	8a2a                	mv	s4,a0
    8000130e:	892e                	mv	s2,a1
    80001310:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    80001312:	0632                	slli	a2,a2,0xc
    80001314:	00b609b3          	add	s3,a2,a1
    80001318:	6b05                	lui	s6,0x1
    8000131a:	0535f963          	bgeu	a1,s3,8000136c <uvmunmap+0x78>
    8000131e:	f426                	sd	s1,40(sp)
    80001320:	a015                	j	80001344 <uvmunmap+0x50>
    80001322:	f426                	sd	s1,40(sp)
    80001324:	f04a                	sd	s2,32(sp)
    80001326:	ec4e                	sd	s3,24(sp)
    80001328:	e852                	sd	s4,16(sp)
    8000132a:	e456                	sd	s5,8(sp)
    8000132c:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    8000132e:	00008517          	auipc	a0,0x8
    80001332:	df250513          	addi	a0,a0,-526 # 80009120 <etext+0x120>
    80001336:	d20ff0ef          	jal	80000856 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    8000133a:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    8000133e:	995a                	add	s2,s2,s6
    80001340:	03397563          	bgeu	s2,s3,8000136a <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    80001344:	4601                	li	a2,0
    80001346:	85ca                	mv	a1,s2
    80001348:	8552                	mv	a0,s4
    8000134a:	cf9ff0ef          	jal	80001042 <walk>
    8000134e:	84aa                	mv	s1,a0
    80001350:	d57d                	beqz	a0,8000133e <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    80001352:	611c                	ld	a5,0(a0)
    80001354:	0017f713          	andi	a4,a5,1
    80001358:	d37d                	beqz	a4,8000133e <uvmunmap+0x4a>
    if (do_free) {
    8000135a:	fe0a80e3          	beqz	s5,8000133a <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    8000135e:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    80001360:	00c79513          	slli	a0,a5,0xc
    80001364:	f24ff0ef          	jal	80000a88 <kfree>
    80001368:	bfc9                	j	8000133a <uvmunmap+0x46>
    8000136a:	74a2                	ld	s1,40(sp)
    8000136c:	7902                	ld	s2,32(sp)
    8000136e:	69e2                	ld	s3,24(sp)
    80001370:	6a42                	ld	s4,16(sp)
    80001372:	6aa2                	ld	s5,8(sp)
    80001374:	6b02                	ld	s6,0(sp)
  }
}
    80001376:	70e2                	ld	ra,56(sp)
    80001378:	7442                	ld	s0,48(sp)
    8000137a:	6121                	addi	sp,sp,64
    8000137c:	8082                	ret

000000008000137e <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    8000137e:	1101                	addi	sp,sp,-32
    80001380:	ec06                	sd	ra,24(sp)
    80001382:	e822                	sd	s0,16(sp)
    80001384:	e426                	sd	s1,8(sp)
    80001386:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    80001388:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    8000138a:	00b67d63          	bgeu	a2,a1,800013a4 <uvmdealloc+0x26>
    8000138e:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    80001390:	6785                	lui	a5,0x1
    80001392:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001394:	00f60733          	add	a4,a2,a5
    80001398:	76fd                	lui	a3,0xfffff
    8000139a:	8f75                	and	a4,a4,a3
    8000139c:	97ae                	add	a5,a5,a1
    8000139e:	8ff5                	and	a5,a5,a3
    800013a0:	00f76863          	bltu	a4,a5,800013b0 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800013a4:	8526                	mv	a0,s1
    800013a6:	60e2                	ld	ra,24(sp)
    800013a8:	6442                	ld	s0,16(sp)
    800013aa:	64a2                	ld	s1,8(sp)
    800013ac:	6105                	addi	sp,sp,32
    800013ae:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800013b0:	8f99                	sub	a5,a5,a4
    800013b2:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800013b4:	4685                	li	a3,1
    800013b6:	0007861b          	sext.w	a2,a5
    800013ba:	85ba                	mv	a1,a4
    800013bc:	f39ff0ef          	jal	800012f4 <uvmunmap>
    800013c0:	b7d5                	j	800013a4 <uvmdealloc+0x26>

00000000800013c2 <uvmalloc>:
  if (newsz < oldsz)
    800013c2:	0ab66163          	bltu	a2,a1,80001464 <uvmalloc+0xa2>
{
    800013c6:	715d                	addi	sp,sp,-80
    800013c8:	e486                	sd	ra,72(sp)
    800013ca:	e0a2                	sd	s0,64(sp)
    800013cc:	f84a                	sd	s2,48(sp)
    800013ce:	f052                	sd	s4,32(sp)
    800013d0:	ec56                	sd	s5,24(sp)
    800013d2:	e45e                	sd	s7,8(sp)
    800013d4:	0880                	addi	s0,sp,80
    800013d6:	8aaa                	mv	s5,a0
    800013d8:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    800013da:	6785                	lui	a5,0x1
    800013dc:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800013de:	95be                	add	a1,a1,a5
    800013e0:	77fd                	lui	a5,0xfffff
    800013e2:	00f5f933          	and	s2,a1,a5
    800013e6:	8bca                	mv	s7,s2
  for (a = oldsz; a < newsz; a += PGSIZE) {
    800013e8:	08c97063          	bgeu	s2,a2,80001468 <uvmalloc+0xa6>
    800013ec:	fc26                	sd	s1,56(sp)
    800013ee:	f44e                	sd	s3,40(sp)
    800013f0:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    800013f2:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    800013f4:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    800013f8:	f78ff0ef          	jal	80000b70 <kalloc>
    800013fc:	84aa                	mv	s1,a0
    if (mem == 0) {
    800013fe:	c50d                	beqz	a0,80001428 <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    80001400:	864e                	mv	a2,s3
    80001402:	4581                	li	a1,0
    80001404:	999ff0ef          	jal	80000d9c <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001408:	875a                	mv	a4,s6
    8000140a:	86a6                	mv	a3,s1
    8000140c:	864e                	mv	a2,s3
    8000140e:	85ca                	mv	a1,s2
    80001410:	8556                	mv	a0,s5
    80001412:	d05ff0ef          	jal	80001116 <mappages>
    80001416:	e915                	bnez	a0,8000144a <uvmalloc+0x88>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001418:	994e                	add	s2,s2,s3
    8000141a:	fd496fe3          	bltu	s2,s4,800013f8 <uvmalloc+0x36>
  return newsz;
    8000141e:	8552                	mv	a0,s4
    80001420:	74e2                	ld	s1,56(sp)
    80001422:	79a2                	ld	s3,40(sp)
    80001424:	6b42                	ld	s6,16(sp)
    80001426:	a811                	j	8000143a <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    80001428:	865e                	mv	a2,s7
    8000142a:	85ca                	mv	a1,s2
    8000142c:	8556                	mv	a0,s5
    8000142e:	f51ff0ef          	jal	8000137e <uvmdealloc>
      return 0;
    80001432:	4501                	li	a0,0
    80001434:	74e2                	ld	s1,56(sp)
    80001436:	79a2                	ld	s3,40(sp)
    80001438:	6b42                	ld	s6,16(sp)
}
    8000143a:	60a6                	ld	ra,72(sp)
    8000143c:	6406                	ld	s0,64(sp)
    8000143e:	7942                	ld	s2,48(sp)
    80001440:	7a02                	ld	s4,32(sp)
    80001442:	6ae2                	ld	s5,24(sp)
    80001444:	6ba2                	ld	s7,8(sp)
    80001446:	6161                	addi	sp,sp,80
    80001448:	8082                	ret
      kfree(mem);
    8000144a:	8526                	mv	a0,s1
    8000144c:	e3cff0ef          	jal	80000a88 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001450:	865e                	mv	a2,s7
    80001452:	85ca                	mv	a1,s2
    80001454:	8556                	mv	a0,s5
    80001456:	f29ff0ef          	jal	8000137e <uvmdealloc>
      return 0;
    8000145a:	4501                	li	a0,0
    8000145c:	74e2                	ld	s1,56(sp)
    8000145e:	79a2                	ld	s3,40(sp)
    80001460:	6b42                	ld	s6,16(sp)
    80001462:	bfe1                	j	8000143a <uvmalloc+0x78>
    return oldsz;
    80001464:	852e                	mv	a0,a1
}
    80001466:	8082                	ret
  return newsz;
    80001468:	8532                	mv	a0,a2
    8000146a:	bfc1                	j	8000143a <uvmalloc+0x78>

000000008000146c <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    8000146c:	7179                	addi	sp,sp,-48
    8000146e:	f406                	sd	ra,40(sp)
    80001470:	f022                	sd	s0,32(sp)
    80001472:	ec26                	sd	s1,24(sp)
    80001474:	e84a                	sd	s2,16(sp)
    80001476:	e44e                	sd	s3,8(sp)
    80001478:	1800                	addi	s0,sp,48
    8000147a:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    8000147c:	84aa                	mv	s1,a0
    8000147e:	6905                	lui	s2,0x1
    80001480:	992a                	add	s2,s2,a0
    80001482:	a811                	j	80001496 <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if (pte & PTE_V) {
      panic("freewalk: leaf");
    80001484:	00008517          	auipc	a0,0x8
    80001488:	cb450513          	addi	a0,a0,-844 # 80009138 <etext+0x138>
    8000148c:	bcaff0ef          	jal	80000856 <panic>
  for (int i = 0; i < 512; i++) {
    80001490:	04a1                	addi	s1,s1,8
    80001492:	03248163          	beq	s1,s2,800014b4 <freewalk+0x48>
    pte_t pte = pagetable[i];
    80001496:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001498:	0017f713          	andi	a4,a5,1
    8000149c:	db75                	beqz	a4,80001490 <freewalk+0x24>
    8000149e:	00e7f713          	andi	a4,a5,14
    800014a2:	f36d                	bnez	a4,80001484 <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    800014a4:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800014a6:	00c79513          	slli	a0,a5,0xc
    800014aa:	fc3ff0ef          	jal	8000146c <freewalk>
      pagetable[i] = 0;
    800014ae:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    800014b2:	bff9                	j	80001490 <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
    800014b4:	854e                	mv	a0,s3
    800014b6:	dd2ff0ef          	jal	80000a88 <kfree>
}
    800014ba:	70a2                	ld	ra,40(sp)
    800014bc:	7402                	ld	s0,32(sp)
    800014be:	64e2                	ld	s1,24(sp)
    800014c0:	6942                	ld	s2,16(sp)
    800014c2:	69a2                	ld	s3,8(sp)
    800014c4:	6145                	addi	sp,sp,48
    800014c6:	8082                	ret

00000000800014c8 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800014c8:	1101                	addi	sp,sp,-32
    800014ca:	ec06                	sd	ra,24(sp)
    800014cc:	e822                	sd	s0,16(sp)
    800014ce:	e426                	sd	s1,8(sp)
    800014d0:	1000                	addi	s0,sp,32
    800014d2:	84aa                	mv	s1,a0
  if (sz > 0)
    800014d4:	e989                	bnez	a1,800014e6 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    800014d6:	8526                	mv	a0,s1
    800014d8:	f95ff0ef          	jal	8000146c <freewalk>
}
    800014dc:	60e2                	ld	ra,24(sp)
    800014de:	6442                	ld	s0,16(sp)
    800014e0:	64a2                	ld	s1,8(sp)
    800014e2:	6105                	addi	sp,sp,32
    800014e4:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    800014e6:	6785                	lui	a5,0x1
    800014e8:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800014ea:	95be                	add	a1,a1,a5
    800014ec:	4685                	li	a3,1
    800014ee:	00c5d613          	srli	a2,a1,0xc
    800014f2:	4581                	li	a1,0
    800014f4:	e01ff0ef          	jal	800012f4 <uvmunmap>
    800014f8:	bff9                	j	800014d6 <uvmfree+0xe>

00000000800014fa <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    800014fa:	ca59                	beqz	a2,80001590 <uvmcopy+0x96>
{
    800014fc:	715d                	addi	sp,sp,-80
    800014fe:	e486                	sd	ra,72(sp)
    80001500:	e0a2                	sd	s0,64(sp)
    80001502:	fc26                	sd	s1,56(sp)
    80001504:	f84a                	sd	s2,48(sp)
    80001506:	f44e                	sd	s3,40(sp)
    80001508:	f052                	sd	s4,32(sp)
    8000150a:	ec56                	sd	s5,24(sp)
    8000150c:	e85a                	sd	s6,16(sp)
    8000150e:	e45e                	sd	s7,8(sp)
    80001510:	0880                	addi	s0,sp,80
    80001512:	8b2a                	mv	s6,a0
    80001514:	8bae                	mv	s7,a1
    80001516:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    80001518:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    8000151a:	6a05                	lui	s4,0x1
    8000151c:	a021                	j	80001524 <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    8000151e:	94d2                	add	s1,s1,s4
    80001520:	0554fc63          	bgeu	s1,s5,80001578 <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    80001524:	4601                	li	a2,0
    80001526:	85a6                	mv	a1,s1
    80001528:	855a                	mv	a0,s6
    8000152a:	b19ff0ef          	jal	80001042 <walk>
    8000152e:	d965                	beqz	a0,8000151e <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    80001530:	00053983          	ld	s3,0(a0)
    80001534:	0019f793          	andi	a5,s3,1
    80001538:	d3fd                	beqz	a5,8000151e <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    8000153a:	e36ff0ef          	jal	80000b70 <kalloc>
    8000153e:	892a                	mv	s2,a0
    80001540:	c11d                	beqz	a0,80001566 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    80001542:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    80001546:	8652                	mv	a2,s4
    80001548:	05b2                	slli	a1,a1,0xc
    8000154a:	8b3ff0ef          	jal	80000dfc <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    8000154e:	3ff9f713          	andi	a4,s3,1023
    80001552:	86ca                	mv	a3,s2
    80001554:	8652                	mv	a2,s4
    80001556:	85a6                	mv	a1,s1
    80001558:	855e                	mv	a0,s7
    8000155a:	bbdff0ef          	jal	80001116 <mappages>
    8000155e:	d161                	beqz	a0,8000151e <uvmcopy+0x24>
      kfree(mem);
    80001560:	854a                	mv	a0,s2
    80001562:	d26ff0ef          	jal	80000a88 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001566:	4685                	li	a3,1
    80001568:	00c4d613          	srli	a2,s1,0xc
    8000156c:	4581                	li	a1,0
    8000156e:	855e                	mv	a0,s7
    80001570:	d85ff0ef          	jal	800012f4 <uvmunmap>
  return -1;
    80001574:	557d                	li	a0,-1
    80001576:	a011                	j	8000157a <uvmcopy+0x80>
  return 0;
    80001578:	4501                	li	a0,0
}
    8000157a:	60a6                	ld	ra,72(sp)
    8000157c:	6406                	ld	s0,64(sp)
    8000157e:	74e2                	ld	s1,56(sp)
    80001580:	7942                	ld	s2,48(sp)
    80001582:	79a2                	ld	s3,40(sp)
    80001584:	7a02                	ld	s4,32(sp)
    80001586:	6ae2                	ld	s5,24(sp)
    80001588:	6b42                	ld	s6,16(sp)
    8000158a:	6ba2                	ld	s7,8(sp)
    8000158c:	6161                	addi	sp,sp,80
    8000158e:	8082                	ret
  return 0;
    80001590:	4501                	li	a0,0
}
    80001592:	8082                	ret

0000000080001594 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80001594:	1141                	addi	sp,sp,-16
    80001596:	e406                	sd	ra,8(sp)
    80001598:	e022                	sd	s0,0(sp)
    8000159a:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    8000159c:	4601                	li	a2,0
    8000159e:	aa5ff0ef          	jal	80001042 <walk>
  if (pte == 0)
    800015a2:	c901                	beqz	a0,800015b2 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800015a4:	611c                	ld	a5,0(a0)
    800015a6:	9bbd                	andi	a5,a5,-17
    800015a8:	e11c                	sd	a5,0(a0)
}
    800015aa:	60a2                	ld	ra,8(sp)
    800015ac:	6402                	ld	s0,0(sp)
    800015ae:	0141                	addi	sp,sp,16
    800015b0:	8082                	ret
    panic("uvmclear");
    800015b2:	00008517          	auipc	a0,0x8
    800015b6:	b9650513          	addi	a0,a0,-1130 # 80009148 <etext+0x148>
    800015ba:	a9cff0ef          	jal	80000856 <panic>

00000000800015be <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    800015be:	1141                	addi	sp,sp,-16
    800015c0:	e406                	sd	ra,8(sp)
    800015c2:	e022                	sd	s0,0(sp)
    800015c4:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    800015c6:	4601                	li	a2,0
    800015c8:	a7bff0ef          	jal	80001042 <walk>
  if (pte == 0) {
    800015cc:	c119                	beqz	a0,800015d2 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V) {
    800015ce:	6108                	ld	a0,0(a0)
    800015d0:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    800015d2:	60a2                	ld	ra,8(sp)
    800015d4:	6402                	ld	s0,0(sp)
    800015d6:	0141                	addi	sp,sp,16
    800015d8:	8082                	ret

00000000800015da <vmfault>:
{
    800015da:	7179                	addi	sp,sp,-48
    800015dc:	f406                	sd	ra,40(sp)
    800015de:	f022                	sd	s0,32(sp)
    800015e0:	e052                	sd	s4,0(sp)
    800015e2:	1800                	addi	s0,sp,48
    return 0;
    800015e4:	4a01                	li	s4,0
  if (va >= psz)
    800015e6:	00b66863          	bltu	a2,a1,800015f6 <vmfault+0x1c>
}
    800015ea:	8552                	mv	a0,s4
    800015ec:	70a2                	ld	ra,40(sp)
    800015ee:	7402                	ld	s0,32(sp)
    800015f0:	6a02                	ld	s4,0(sp)
    800015f2:	6145                	addi	sp,sp,48
    800015f4:	8082                	ret
    800015f6:	ec26                	sd	s1,24(sp)
    800015f8:	e44e                	sd	s3,8(sp)
    800015fa:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    800015fc:	77fd                	lui	a5,0xfffff
    800015fe:	00f679b3          	and	s3,a2,a5
  if (ismapped(pagetable, va)) {
    80001602:	85ce                	mv	a1,s3
    80001604:	fbbff0ef          	jal	800015be <ismapped>
    return 0;
    80001608:	4a01                	li	s4,0
  if (ismapped(pagetable, va)) {
    8000160a:	c501                	beqz	a0,80001612 <vmfault+0x38>
    8000160c:	64e2                	ld	s1,24(sp)
    8000160e:	69a2                	ld	s3,8(sp)
    80001610:	bfe9                	j	800015ea <vmfault+0x10>
    80001612:	e84a                	sd	s2,16(sp)
  mem = (uint64)kalloc();
    80001614:	d5cff0ef          	jal	80000b70 <kalloc>
    80001618:	892a                	mv	s2,a0
  if (mem == 0)
    8000161a:	c915                	beqz	a0,8000164e <vmfault+0x74>
  mem = (uint64)kalloc();
    8000161c:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    8000161e:	6605                	lui	a2,0x1
    80001620:	4581                	li	a1,0
    80001622:	f7aff0ef          	jal	80000d9c <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    80001626:	4759                	li	a4,22
    80001628:	86ca                	mv	a3,s2
    8000162a:	6605                	lui	a2,0x1
    8000162c:	85ce                	mv	a1,s3
    8000162e:	8526                	mv	a0,s1
    80001630:	ae7ff0ef          	jal	80001116 <mappages>
    80001634:	e509                	bnez	a0,8000163e <vmfault+0x64>
    80001636:	64e2                	ld	s1,24(sp)
    80001638:	6942                	ld	s2,16(sp)
    8000163a:	69a2                	ld	s3,8(sp)
    8000163c:	b77d                	j	800015ea <vmfault+0x10>
    kfree((void *)mem);
    8000163e:	854a                	mv	a0,s2
    80001640:	c48ff0ef          	jal	80000a88 <kfree>
    return 0;
    80001644:	4a01                	li	s4,0
    80001646:	64e2                	ld	s1,24(sp)
    80001648:	6942                	ld	s2,16(sp)
    8000164a:	69a2                	ld	s3,8(sp)
    8000164c:	bf79                	j	800015ea <vmfault+0x10>
    8000164e:	64e2                	ld	s1,24(sp)
    80001650:	6942                	ld	s2,16(sp)
    80001652:	69a2                	ld	s3,8(sp)
    80001654:	bf59                	j	800015ea <vmfault+0x10>

0000000080001656 <copyout>:
  while (len > 0) {
    80001656:	cf49                	beqz	a4,800016f0 <copyout+0x9a>
{
    80001658:	7159                	addi	sp,sp,-112
    8000165a:	f486                	sd	ra,104(sp)
    8000165c:	f0a2                	sd	s0,96(sp)
    8000165e:	eca6                	sd	s1,88(sp)
    80001660:	e8ca                	sd	s2,80(sp)
    80001662:	e4ce                	sd	s3,72(sp)
    80001664:	e0d2                	sd	s4,64(sp)
    80001666:	fc56                	sd	s5,56(sp)
    80001668:	f85a                	sd	s6,48(sp)
    8000166a:	f45e                	sd	s7,40(sp)
    8000166c:	f062                	sd	s8,32(sp)
    8000166e:	ec66                	sd	s9,24(sp)
    80001670:	e86a                	sd	s10,16(sp)
    80001672:	e46e                	sd	s11,8(sp)
    80001674:	1880                	addi	s0,sp,112
    80001676:	8baa                	mv	s7,a0
    80001678:	8dae                	mv	s11,a1
    8000167a:	8a32                	mv	s4,a2
    8000167c:	8b36                	mv	s6,a3
    8000167e:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    80001680:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    80001682:	5cfd                	li	s9,-1
    80001684:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    80001688:	6c05                	lui	s8,0x1
    8000168a:	a005                	j	800016aa <copyout+0x54>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    8000168c:	409a0533          	sub	a0,s4,s1
    80001690:	0009061b          	sext.w	a2,s2
    80001694:	85da                	mv	a1,s6
    80001696:	954e                	add	a0,a0,s3
    80001698:	f64ff0ef          	jal	80000dfc <memmove>
    len -= n;
    8000169c:	412a8ab3          	sub	s5,s5,s2
    src += n;
    800016a0:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    800016a2:	01848a33          	add	s4,s1,s8
  while (len > 0) {
    800016a6:	040a8363          	beqz	s5,800016ec <copyout+0x96>
    va0 = PGROUNDDOWN(dstva);
    800016aa:	01aa74b3          	and	s1,s4,s10
    if (va0 >= MAXVA)
    800016ae:	049ce363          	bltu	s9,s1,800016f4 <copyout+0x9e>
    pa0 = walkaddr(pagetable, va0);
    800016b2:	85a6                	mv	a1,s1
    800016b4:	855e                	mv	a0,s7
    800016b6:	a27ff0ef          	jal	800010dc <walkaddr>
    800016ba:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    800016bc:	e909                	bnez	a0,800016ce <copyout+0x78>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    800016be:	4681                	li	a3,0
    800016c0:	8626                	mv	a2,s1
    800016c2:	85ee                	mv	a1,s11
    800016c4:	855e                	mv	a0,s7
    800016c6:	f15ff0ef          	jal	800015da <vmfault>
    800016ca:	89aa                	mv	s3,a0
    800016cc:	c521                	beqz	a0,80001714 <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    800016ce:	4601                	li	a2,0
    800016d0:	85a6                	mv	a1,s1
    800016d2:	855e                	mv	a0,s7
    800016d4:	96fff0ef          	jal	80001042 <walk>
    if ((*pte & PTE_W) == 0)
    800016d8:	611c                	ld	a5,0(a0)
    800016da:	8b91                	andi	a5,a5,4
    800016dc:	cf95                	beqz	a5,80001718 <copyout+0xc2>
    n = PGSIZE - (dstva - va0);
    800016de:	41448933          	sub	s2,s1,s4
    800016e2:	9962                	add	s2,s2,s8
    if (n > len)
    800016e4:	fb2af4e3          	bgeu	s5,s2,8000168c <copyout+0x36>
    800016e8:	8956                	mv	s2,s5
    800016ea:	b74d                	j	8000168c <copyout+0x36>
  return 0;
    800016ec:	4501                	li	a0,0
    800016ee:	a021                	j	800016f6 <copyout+0xa0>
    800016f0:	4501                	li	a0,0
}
    800016f2:	8082                	ret
      return -1;
    800016f4:	557d                	li	a0,-1
}
    800016f6:	70a6                	ld	ra,104(sp)
    800016f8:	7406                	ld	s0,96(sp)
    800016fa:	64e6                	ld	s1,88(sp)
    800016fc:	6946                	ld	s2,80(sp)
    800016fe:	69a6                	ld	s3,72(sp)
    80001700:	6a06                	ld	s4,64(sp)
    80001702:	7ae2                	ld	s5,56(sp)
    80001704:	7b42                	ld	s6,48(sp)
    80001706:	7ba2                	ld	s7,40(sp)
    80001708:	7c02                	ld	s8,32(sp)
    8000170a:	6ce2                	ld	s9,24(sp)
    8000170c:	6d42                	ld	s10,16(sp)
    8000170e:	6da2                	ld	s11,8(sp)
    80001710:	6165                	addi	sp,sp,112
    80001712:	8082                	ret
        return -1;
    80001714:	557d                	li	a0,-1
    80001716:	b7c5                	j	800016f6 <copyout+0xa0>
      return -1;
    80001718:	557d                	li	a0,-1
    8000171a:	bff1                	j	800016f6 <copyout+0xa0>

000000008000171c <copyin>:
  while (len > 0) {
    8000171c:	cf41                	beqz	a4,800017b4 <copyin+0x98>
{
    8000171e:	711d                	addi	sp,sp,-96
    80001720:	ec86                	sd	ra,88(sp)
    80001722:	e8a2                	sd	s0,80(sp)
    80001724:	e4a6                	sd	s1,72(sp)
    80001726:	e0ca                	sd	s2,64(sp)
    80001728:	fc4e                	sd	s3,56(sp)
    8000172a:	f852                	sd	s4,48(sp)
    8000172c:	f456                	sd	s5,40(sp)
    8000172e:	f05a                	sd	s6,32(sp)
    80001730:	ec5e                	sd	s7,24(sp)
    80001732:	e862                	sd	s8,16(sp)
    80001734:	e466                	sd	s9,8(sp)
    80001736:	e06a                	sd	s10,0(sp)
    80001738:	1080                	addi	s0,sp,96
    8000173a:	8baa                	mv	s7,a0
    8000173c:	8cae                	mv	s9,a1
    8000173e:	8ab2                	mv	s5,a2
    80001740:	8936                	mv	s2,a3
    80001742:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80001744:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001746:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    80001748:	6b05                	lui	s6,0x1
    8000174a:	a035                	j	80001776 <copyin+0x5a>
    8000174c:	412984b3          	sub	s1,s3,s2
    80001750:	94da                	add	s1,s1,s6
    if (n > len)
    80001752:	009a7363          	bgeu	s4,s1,80001758 <copyin+0x3c>
    80001756:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001758:	413905b3          	sub	a1,s2,s3
    8000175c:	0004861b          	sext.w	a2,s1
    80001760:	95aa                	add	a1,a1,a0
    80001762:	8556                	mv	a0,s5
    80001764:	e98ff0ef          	jal	80000dfc <memmove>
    len -= n;
    80001768:	409a0a33          	sub	s4,s4,s1
    dst += n;
    8000176c:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    8000176e:	01698933          	add	s2,s3,s6
  while (len > 0) {
    80001772:	020a0263          	beqz	s4,80001796 <copyin+0x7a>
    va0 = PGROUNDDOWN(srcva);
    80001776:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    8000177a:	85ce                	mv	a1,s3
    8000177c:	855e                	mv	a0,s7
    8000177e:	95fff0ef          	jal	800010dc <walkaddr>
    if (pa0 == 0) {
    80001782:	f569                	bnez	a0,8000174c <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001784:	86ea                	mv	a3,s10
    80001786:	864e                	mv	a2,s3
    80001788:	85e6                	mv	a1,s9
    8000178a:	855e                	mv	a0,s7
    8000178c:	e4fff0ef          	jal	800015da <vmfault>
    80001790:	fd55                	bnez	a0,8000174c <copyin+0x30>
        return -1;
    80001792:	557d                	li	a0,-1
    80001794:	a011                	j	80001798 <copyin+0x7c>
  return 0;
    80001796:	4501                	li	a0,0
}
    80001798:	60e6                	ld	ra,88(sp)
    8000179a:	6446                	ld	s0,80(sp)
    8000179c:	64a6                	ld	s1,72(sp)
    8000179e:	6906                	ld	s2,64(sp)
    800017a0:	79e2                	ld	s3,56(sp)
    800017a2:	7a42                	ld	s4,48(sp)
    800017a4:	7aa2                	ld	s5,40(sp)
    800017a6:	7b02                	ld	s6,32(sp)
    800017a8:	6be2                	ld	s7,24(sp)
    800017aa:	6c42                	ld	s8,16(sp)
    800017ac:	6ca2                	ld	s9,8(sp)
    800017ae:	6d02                	ld	s10,0(sp)
    800017b0:	6125                	addi	sp,sp,96
    800017b2:	8082                	ret
  return 0;
    800017b4:	4501                	li	a0,0
}
    800017b6:	8082                	ret

00000000800017b8 <copyinstr>:
  while (got_null == 0 && max > 0) {
    800017b8:	c769                	beqz	a4,80001882 <copyinstr+0xca>
{
    800017ba:	711d                	addi	sp,sp,-96
    800017bc:	ec86                	sd	ra,88(sp)
    800017be:	e8a2                	sd	s0,80(sp)
    800017c0:	e4a6                	sd	s1,72(sp)
    800017c2:	e0ca                	sd	s2,64(sp)
    800017c4:	fc4e                	sd	s3,56(sp)
    800017c6:	f852                	sd	s4,48(sp)
    800017c8:	f456                	sd	s5,40(sp)
    800017ca:	f05a                	sd	s6,32(sp)
    800017cc:	ec5e                	sd	s7,24(sp)
    800017ce:	e862                	sd	s8,16(sp)
    800017d0:	e466                	sd	s9,8(sp)
    800017d2:	1080                	addi	s0,sp,96
    800017d4:	8b2a                	mv	s6,a0
    800017d6:	8c2e                	mv	s8,a1
    800017d8:	89b2                	mv	s3,a2
    800017da:	84b6                	mv	s1,a3
    800017dc:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    800017de:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800017e0:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    800017e2:	6a85                	lui	s5,0x1
    800017e4:	a881                	j	80001834 <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800017e6:	86e6                	mv	a3,s9
    800017e8:	864a                	mv	a2,s2
    800017ea:	85e2                	mv	a1,s8
    800017ec:	855a                	mv	a0,s6
    800017ee:	dedff0ef          	jal	800015da <vmfault>
    800017f2:	e921                	bnez	a0,80001842 <copyinstr+0x8a>
        return -1;
    800017f4:	557d                	li	a0,-1
    800017f6:	a801                	j	80001806 <copyinstr+0x4e>
        *dst = '\0';
    800017f8:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffc9ba8>
        got_null = 1;
    800017fc:	4785                	li	a5,1
  if (got_null) {
    800017fe:	0017c793          	xori	a5,a5,1
    80001802:	40f0053b          	negw	a0,a5
}
    80001806:	60e6                	ld	ra,88(sp)
    80001808:	6446                	ld	s0,80(sp)
    8000180a:	64a6                	ld	s1,72(sp)
    8000180c:	6906                	ld	s2,64(sp)
    8000180e:	79e2                	ld	s3,56(sp)
    80001810:	7a42                	ld	s4,48(sp)
    80001812:	7aa2                	ld	s5,40(sp)
    80001814:	7b02                	ld	s6,32(sp)
    80001816:	6be2                	ld	s7,24(sp)
    80001818:	6c42                	ld	s8,16(sp)
    8000181a:	6ca2                	ld	s9,8(sp)
    8000181c:	6125                	addi	sp,sp,96
    8000181e:	8082                	ret
    80001820:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    80001824:	974e                	add	a4,a4,s3
      --max;
    80001826:	40b70a33          	sub	s4,a4,a1
    srcva = va0 + PGSIZE;
    8000182a:	015904b3          	add	s1,s2,s5
  while (got_null == 0 && max > 0) {
    8000182e:	04e58463          	beq	a1,a4,80001876 <copyinstr+0xbe>
{
    80001832:	89be                	mv	s3,a5
    va0 = PGROUNDDOWN(srcva);
    80001834:	0174f933          	and	s2,s1,s7
    pa0 = walkaddr(pagetable, va0);
    80001838:	85ca                	mv	a1,s2
    8000183a:	855a                	mv	a0,s6
    8000183c:	8a1ff0ef          	jal	800010dc <walkaddr>
    if (pa0 == 0) {
    80001840:	d15d                	beqz	a0,800017e6 <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    80001842:	40990633          	sub	a2,s2,s1
    80001846:	9656                	add	a2,a2,s5
    if (n > max)
    80001848:	00ca7363          	bgeu	s4,a2,8000184e <copyinstr+0x96>
    8000184c:	8652                	mv	a2,s4
    while (n > 0) {
    8000184e:	c615                	beqz	a2,8000187a <copyinstr+0xc2>
    char *p = (char *)(pa0 + (srcva - va0));
    80001850:	412484b3          	sub	s1,s1,s2
    80001854:	94aa                	add	s1,s1,a0
    80001856:	87ce                	mv	a5,s3
      if (*p == '\0') {
    80001858:	413484b3          	sub	s1,s1,s3
    while (n > 0) {
    8000185c:	964e                	add	a2,a2,s3
    8000185e:	85be                	mv	a1,a5
      if (*p == '\0') {
    80001860:	00f48733          	add	a4,s1,a5
    80001864:	00074683          	lbu	a3,0(a4)
    80001868:	dac1                	beqz	a3,800017f8 <copyinstr+0x40>
        *dst = *p;
    8000186a:	00d78023          	sb	a3,0(a5)
      dst++;
    8000186e:	0785                	addi	a5,a5,1
    while (n > 0) {
    80001870:	fec797e3          	bne	a5,a2,8000185e <copyinstr+0xa6>
    80001874:	b775                	j	80001820 <copyinstr+0x68>
    80001876:	4781                	li	a5,0
    80001878:	b759                	j	800017fe <copyinstr+0x46>
    srcva = va0 + PGSIZE;
    8000187a:	6485                	lui	s1,0x1
    8000187c:	94ca                	add	s1,s1,s2
    8000187e:	87ce                	mv	a5,s3
    80001880:	bf4d                	j	80001832 <copyinstr+0x7a>
  int got_null = 0;
    80001882:	4781                	li	a5,0
  if (got_null) {
    80001884:	0017c793          	xori	a5,a5,1
    80001888:	40f0053b          	negw	a0,a5
}
    8000188c:	8082                	ret

000000008000188e <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    8000188e:	715d                	addi	sp,sp,-80
    80001890:	e486                	sd	ra,72(sp)
    80001892:	e0a2                	sd	s0,64(sp)
    80001894:	fc26                	sd	s1,56(sp)
    80001896:	f84a                	sd	s2,48(sp)
    80001898:	f44e                	sd	s3,40(sp)
    8000189a:	f052                	sd	s4,32(sp)
    8000189c:	ec56                	sd	s5,24(sp)
    8000189e:	e85a                	sd	s6,16(sp)
    800018a0:	e45e                	sd	s7,8(sp)
    800018a2:	e062                	sd	s8,0(sp)
    800018a4:	0880                	addi	s0,sp,80
    800018a6:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    800018a8:	00014497          	auipc	s1,0x14
    800018ac:	be048493          	addi	s1,s1,-1056 # 80015488 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    800018b0:	8c26                	mv	s8,s1
    800018b2:	eeeef7b7          	lui	a5,0xeeeef
    800018b6:	eef78793          	addi	a5,a5,-273 # ffffffffeeeeeeef <end+0xffffffff6eeb9a97>
    800018ba:	02079993          	slli	s3,a5,0x20
    800018be:	99be                	add	s3,s3,a5
    800018c0:	04000937          	lui	s2,0x4000
    800018c4:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    800018c6:	0932                	slli	s2,s2,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800018c8:	4b99                	li	s7,6
    800018ca:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    800018cc:	0001ba97          	auipc	s5,0x1b
    800018d0:	3bca8a93          	addi	s5,s5,956 # 8001cc88 <tickslock>
    char *pa = kalloc();
    800018d4:	a9cff0ef          	jal	80000b70 <kalloc>
    800018d8:	862a                	mv	a2,a0
    if (pa == 0)
    800018da:	c121                	beqz	a0,8000191a <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int)(p - proc));
    800018dc:	418485b3          	sub	a1,s1,s8
    800018e0:	8595                	srai	a1,a1,0x5
    800018e2:	033585b3          	mul	a1,a1,s3
    800018e6:	05b6                	slli	a1,a1,0xd
    800018e8:	6789                	lui	a5,0x2
    800018ea:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800018ec:	875e                	mv	a4,s7
    800018ee:	86da                	mv	a3,s6
    800018f0:	40b905b3          	sub	a1,s2,a1
    800018f4:	8552                	mv	a0,s4
    800018f6:	8d7ff0ef          	jal	800011cc <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    800018fa:	1e048493          	addi	s1,s1,480
    800018fe:	fd549be3          	bne	s1,s5,800018d4 <proc_mapstacks+0x46>
  }
}
    80001902:	60a6                	ld	ra,72(sp)
    80001904:	6406                	ld	s0,64(sp)
    80001906:	74e2                	ld	s1,56(sp)
    80001908:	7942                	ld	s2,48(sp)
    8000190a:	79a2                	ld	s3,40(sp)
    8000190c:	7a02                	ld	s4,32(sp)
    8000190e:	6ae2                	ld	s5,24(sp)
    80001910:	6b42                	ld	s6,16(sp)
    80001912:	6ba2                	ld	s7,8(sp)
    80001914:	6c02                	ld	s8,0(sp)
    80001916:	6161                	addi	sp,sp,80
    80001918:	8082                	ret
      panic("kalloc");
    8000191a:	00008517          	auipc	a0,0x8
    8000191e:	83e50513          	addi	a0,a0,-1986 # 80009158 <etext+0x158>
    80001922:	f35fe0ef          	jal	80000856 <panic>

0000000080001926 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001926:	7139                	addi	sp,sp,-64
    80001928:	fc06                	sd	ra,56(sp)
    8000192a:	f822                	sd	s0,48(sp)
    8000192c:	f426                	sd	s1,40(sp)
    8000192e:	f04a                	sd	s2,32(sp)
    80001930:	ec4e                	sd	s3,24(sp)
    80001932:	e852                	sd	s4,16(sp)
    80001934:	e456                	sd	s5,8(sp)
    80001936:	e05a                	sd	s6,0(sp)
    80001938:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    8000193a:	00008597          	auipc	a1,0x8
    8000193e:	82658593          	addi	a1,a1,-2010 # 80009160 <etext+0x160>
    80001942:	00013517          	auipc	a0,0x13
    80001946:	6b650513          	addi	a0,a0,1718 # 80014ff8 <pid_lock>
    8000194a:	a80ff0ef          	jal	80000bca <initlock>
  initlock(&wait_lock, "wait_lock");
    8000194e:	00008597          	auipc	a1,0x8
    80001952:	81a58593          	addi	a1,a1,-2022 # 80009168 <etext+0x168>
    80001956:	00013517          	auipc	a0,0x13
    8000195a:	6ea50513          	addi	a0,a0,1770 # 80015040 <wait_lock>
    8000195e:	a6cff0ef          	jal	80000bca <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001962:	00014497          	auipc	s1,0x14
    80001966:	b2648493          	addi	s1,s1,-1242 # 80015488 <proc>
    initlock(&p->lock, "proc");
    8000196a:	00008b17          	auipc	s6,0x8
    8000196e:	80eb0b13          	addi	s6,s6,-2034 # 80009178 <etext+0x178>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    80001972:	8aa6                	mv	s5,s1
    80001974:	eeeef7b7          	lui	a5,0xeeeef
    80001978:	eef78793          	addi	a5,a5,-273 # ffffffffeeeeeeef <end+0xffffffff6eeb9a97>
    8000197c:	02079993          	slli	s3,a5,0x20
    80001980:	99be                	add	s3,s3,a5
    80001982:	04000937          	lui	s2,0x4000
    80001986:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001988:	0932                	slli	s2,s2,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    8000198a:	0001ba17          	auipc	s4,0x1b
    8000198e:	2fea0a13          	addi	s4,s4,766 # 8001cc88 <tickslock>
    initlock(&p->lock, "proc");
    80001992:	85da                	mv	a1,s6
    80001994:	8526                	mv	a0,s1
    80001996:	a34ff0ef          	jal	80000bca <initlock>
    p->state = UNUSED;
    8000199a:	0404a423          	sw	zero,72(s1)
    p->kstack = KSTACK((int)(p - proc));
    8000199e:	415487b3          	sub	a5,s1,s5
    800019a2:	8795                	srai	a5,a5,0x5
    800019a4:	033787b3          	mul	a5,a5,s3
    800019a8:	07b6                	slli	a5,a5,0xd
    800019aa:	6709                	lui	a4,0x2
    800019ac:	9fb9                	addw	a5,a5,a4
    800019ae:	40f907b3          	sub	a5,s2,a5
    800019b2:	f8bc                	sd	a5,112(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    800019b4:	1e048493          	addi	s1,s1,480
    800019b8:	fd449de3          	bne	s1,s4,80001992 <procinit+0x6c>
  }
}
    800019bc:	70e2                	ld	ra,56(sp)
    800019be:	7442                	ld	s0,48(sp)
    800019c0:	74a2                	ld	s1,40(sp)
    800019c2:	7902                	ld	s2,32(sp)
    800019c4:	69e2                	ld	s3,24(sp)
    800019c6:	6a42                	ld	s4,16(sp)
    800019c8:	6aa2                	ld	s5,8(sp)
    800019ca:	6b02                	ld	s6,0(sp)
    800019cc:	6121                	addi	sp,sp,64
    800019ce:	8082                	ret

00000000800019d0 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    800019d0:	1141                	addi	sp,sp,-16
    800019d2:	e406                	sd	ra,8(sp)
    800019d4:	e022                	sd	s0,0(sp)
    800019d6:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    800019d8:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    800019da:	2501                	sext.w	a0,a0
    800019dc:	60a2                	ld	ra,8(sp)
    800019de:	6402                	ld	s0,0(sp)
    800019e0:	0141                	addi	sp,sp,16
    800019e2:	8082                	ret

00000000800019e4 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    800019e4:	1141                	addi	sp,sp,-16
    800019e6:	e406                	sd	ra,8(sp)
    800019e8:	e022                	sd	s0,0(sp)
    800019ea:	0800                	addi	s0,sp,16
    800019ec:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    800019ee:	2781                	sext.w	a5,a5
    800019f0:	079e                	slli	a5,a5,0x7
  return c;
}
    800019f2:	00013517          	auipc	a0,0x13
    800019f6:	69650513          	addi	a0,a0,1686 # 80015088 <cpus>
    800019fa:	953e                	add	a0,a0,a5
    800019fc:	60a2                	ld	ra,8(sp)
    800019fe:	6402                	ld	s0,0(sp)
    80001a00:	0141                	addi	sp,sp,16
    80001a02:	8082                	ret

0000000080001a04 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    80001a04:	1101                	addi	sp,sp,-32
    80001a06:	ec06                	sd	ra,24(sp)
    80001a08:	e822                	sd	s0,16(sp)
    80001a0a:	e426                	sd	s1,8(sp)
    80001a0c:	1000                	addi	s0,sp,32
  push_off();
    80001a0e:	a40ff0ef          	jal	80000c4e <push_off>
    80001a12:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001a14:	2781                	sext.w	a5,a5
    80001a16:	079e                	slli	a5,a5,0x7
    80001a18:	00013717          	auipc	a4,0x13
    80001a1c:	5e070713          	addi	a4,a4,1504 # 80014ff8 <pid_lock>
    80001a20:	97ba                	add	a5,a5,a4
    80001a22:	6bdc                	ld	a5,144(a5)
    80001a24:	84be                	mv	s1,a5
  pop_off();
    80001a26:	ae6ff0ef          	jal	80000d0c <pop_off>
  return p;
}
    80001a2a:	8526                	mv	a0,s1
    80001a2c:	60e2                	ld	ra,24(sp)
    80001a2e:	6442                	ld	s0,16(sp)
    80001a30:	64a2                	ld	s1,8(sp)
    80001a32:	6105                	addi	sp,sp,32
    80001a34:	8082                	ret

0000000080001a36 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001a36:	7179                	addi	sp,sp,-48
    80001a38:	f406                	sd	ra,40(sp)
    80001a3a:	f022                	sd	s0,32(sp)
    80001a3c:	ec26                	sd	s1,24(sp)
    80001a3e:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001a40:	fc5ff0ef          	jal	80001a04 <myproc>
    80001a44:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80001a46:	b0eff0ef          	jal	80000d54 <release>

  if (first) {
    80001a4a:	0000b797          	auipc	a5,0xb
    80001a4e:	3967a783          	lw	a5,918(a5) # 8000cde0 <first.1>
    80001a52:	cf85                	beqz	a5,80001a8a <forkret+0x54>
    first = 0;
    80001a54:	0000b797          	auipc	a5,0xb
    80001a58:	3807a623          	sw	zero,908(a5) # 8000cde0 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001a5c:	4505                	li	a0,1
    80001a5e:	122020ef          	jal	80003b80 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    80001a62:	00007797          	auipc	a5,0x7
    80001a66:	71e78793          	addi	a5,a5,1822 # 80009180 <etext+0x180>
    80001a6a:	fcf43823          	sd	a5,-48(s0)
    80001a6e:	fc043c23          	sd	zero,-40(s0)
    80001a72:	fd040593          	addi	a1,s0,-48
    80001a76:	853e                	mv	a0,a5
    80001a78:	53e030ef          	jal	80004fb6 <kexec>
    80001a7c:	64dc                	ld	a5,136(s1)
    80001a7e:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80001a80:	64dc                	ld	a5,136(s1)
    80001a82:	7bb8                	ld	a4,112(a5)
    80001a84:	57fd                	li	a5,-1
    80001a86:	02f70d63          	beq	a4,a5,80001ac0 <forkret+0x8a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001a8a:	533000ef          	jal	800027bc <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001a8e:	60c8                	ld	a0,128(s1)
    80001a90:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001a92:	04000737          	lui	a4,0x4000
    80001a96:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001a98:	0732                	slli	a4,a4,0xc
    80001a9a:	00006797          	auipc	a5,0x6
    80001a9e:	60278793          	addi	a5,a5,1538 # 8000809c <userret>
    80001aa2:	00006697          	auipc	a3,0x6
    80001aa6:	55e68693          	addi	a3,a3,1374 # 80008000 <_trampoline>
    80001aaa:	8f95                	sub	a5,a5,a3
    80001aac:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001aae:	577d                	li	a4,-1
    80001ab0:	177e                	slli	a4,a4,0x3f
    80001ab2:	8d59                	or	a0,a0,a4
    80001ab4:	9782                	jalr	a5
}
    80001ab6:	70a2                	ld	ra,40(sp)
    80001ab8:	7402                	ld	s0,32(sp)
    80001aba:	64e2                	ld	s1,24(sp)
    80001abc:	6145                	addi	sp,sp,48
    80001abe:	8082                	ret
      panic("exec");
    80001ac0:	00007517          	auipc	a0,0x7
    80001ac4:	6c850513          	addi	a0,a0,1736 # 80009188 <etext+0x188>
    80001ac8:	d8ffe0ef          	jal	80000856 <panic>

0000000080001acc <allocpid>:
{
    80001acc:	1101                	addi	sp,sp,-32
    80001ace:	ec06                	sd	ra,24(sp)
    80001ad0:	e822                	sd	s0,16(sp)
    80001ad2:	e426                	sd	s1,8(sp)
    80001ad4:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001ad6:	00013517          	auipc	a0,0x13
    80001ada:	52250513          	addi	a0,a0,1314 # 80014ff8 <pid_lock>
    80001ade:	9aaff0ef          	jal	80000c88 <acquire>
  pid = nextpid;
    80001ae2:	0000b797          	auipc	a5,0xb
    80001ae6:	30278793          	addi	a5,a5,770 # 8000cde4 <nextpid>
    80001aea:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001aec:	0014871b          	addiw	a4,s1,1
    80001af0:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001af2:	00013517          	auipc	a0,0x13
    80001af6:	50650513          	addi	a0,a0,1286 # 80014ff8 <pid_lock>
    80001afa:	a5aff0ef          	jal	80000d54 <release>
}
    80001afe:	8526                	mv	a0,s1
    80001b00:	60e2                	ld	ra,24(sp)
    80001b02:	6442                	ld	s0,16(sp)
    80001b04:	64a2                	ld	s1,8(sp)
    80001b06:	6105                	addi	sp,sp,32
    80001b08:	8082                	ret

0000000080001b0a <proc_pagetable>:
{
    80001b0a:	1101                	addi	sp,sp,-32
    80001b0c:	ec06                	sd	ra,24(sp)
    80001b0e:	e822                	sd	s0,16(sp)
    80001b10:	e426                	sd	s1,8(sp)
    80001b12:	e04a                	sd	s2,0(sp)
    80001b14:	1000                	addi	s0,sp,32
    80001b16:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001b18:	fb6ff0ef          	jal	800012ce <uvmcreate>
    80001b1c:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001b1e:	cd05                	beqz	a0,80001b56 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001b20:	4729                	li	a4,10
    80001b22:	00006697          	auipc	a3,0x6
    80001b26:	4de68693          	addi	a3,a3,1246 # 80008000 <_trampoline>
    80001b2a:	6605                	lui	a2,0x1
    80001b2c:	040005b7          	lui	a1,0x4000
    80001b30:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b32:	05b2                	slli	a1,a1,0xc
    80001b34:	de2ff0ef          	jal	80001116 <mappages>
    80001b38:	02054663          	bltz	a0,80001b64 <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001b3c:	4719                	li	a4,6
    80001b3e:	08893683          	ld	a3,136(s2)
    80001b42:	6605                	lui	a2,0x1
    80001b44:	020005b7          	lui	a1,0x2000
    80001b48:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b4a:	05b6                	slli	a1,a1,0xd
    80001b4c:	8526                	mv	a0,s1
    80001b4e:	dc8ff0ef          	jal	80001116 <mappages>
    80001b52:	00054f63          	bltz	a0,80001b70 <proc_pagetable+0x66>
}
    80001b56:	8526                	mv	a0,s1
    80001b58:	60e2                	ld	ra,24(sp)
    80001b5a:	6442                	ld	s0,16(sp)
    80001b5c:	64a2                	ld	s1,8(sp)
    80001b5e:	6902                	ld	s2,0(sp)
    80001b60:	6105                	addi	sp,sp,32
    80001b62:	8082                	ret
    uvmfree(pagetable, 0);
    80001b64:	4581                	li	a1,0
    80001b66:	8526                	mv	a0,s1
    80001b68:	961ff0ef          	jal	800014c8 <uvmfree>
    return 0;
    80001b6c:	4481                	li	s1,0
    80001b6e:	b7e5                	j	80001b56 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b70:	4681                	li	a3,0
    80001b72:	4605                	li	a2,1
    80001b74:	040005b7          	lui	a1,0x4000
    80001b78:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b7a:	05b2                	slli	a1,a1,0xc
    80001b7c:	8526                	mv	a0,s1
    80001b7e:	f76ff0ef          	jal	800012f4 <uvmunmap>
    uvmfree(pagetable, 0);
    80001b82:	4581                	li	a1,0
    80001b84:	8526                	mv	a0,s1
    80001b86:	943ff0ef          	jal	800014c8 <uvmfree>
    return 0;
    80001b8a:	4481                	li	s1,0
    80001b8c:	b7e9                	j	80001b56 <proc_pagetable+0x4c>

0000000080001b8e <proc_freepagetable>:
{
    80001b8e:	1101                	addi	sp,sp,-32
    80001b90:	ec06                	sd	ra,24(sp)
    80001b92:	e822                	sd	s0,16(sp)
    80001b94:	e426                	sd	s1,8(sp)
    80001b96:	e04a                	sd	s2,0(sp)
    80001b98:	1000                	addi	s0,sp,32
    80001b9a:	84aa                	mv	s1,a0
    80001b9c:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b9e:	4681                	li	a3,0
    80001ba0:	4605                	li	a2,1
    80001ba2:	040005b7          	lui	a1,0x4000
    80001ba6:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ba8:	05b2                	slli	a1,a1,0xc
    80001baa:	f4aff0ef          	jal	800012f4 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001bae:	4681                	li	a3,0
    80001bb0:	4605                	li	a2,1
    80001bb2:	020005b7          	lui	a1,0x2000
    80001bb6:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001bb8:	05b6                	slli	a1,a1,0xd
    80001bba:	8526                	mv	a0,s1
    80001bbc:	f38ff0ef          	jal	800012f4 <uvmunmap>
  uvmfree(pagetable, sz);
    80001bc0:	85ca                	mv	a1,s2
    80001bc2:	8526                	mv	a0,s1
    80001bc4:	905ff0ef          	jal	800014c8 <uvmfree>
}
    80001bc8:	60e2                	ld	ra,24(sp)
    80001bca:	6442                	ld	s0,16(sp)
    80001bcc:	64a2                	ld	s1,8(sp)
    80001bce:	6902                	ld	s2,0(sp)
    80001bd0:	6105                	addi	sp,sp,32
    80001bd2:	8082                	ret

0000000080001bd4 <freeproc>:
{
    80001bd4:	1101                	addi	sp,sp,-32
    80001bd6:	ec06                	sd	ra,24(sp)
    80001bd8:	e822                	sd	s0,16(sp)
    80001bda:	e426                	sd	s1,8(sp)
    80001bdc:	1000                	addi	s0,sp,32
    80001bde:	84aa                	mv	s1,a0
  kshm_exit(p);
    80001be0:	629040ef          	jal	80006a08 <kshm_exit>
  if (p->trapframe)
    80001be4:	64c8                	ld	a0,136(s1)
    80001be6:	c119                	beqz	a0,80001bec <freeproc+0x18>
    kfree((void *)p->trapframe);
    80001be8:	ea1fe0ef          	jal	80000a88 <kfree>
  p->trapframe = 0;
    80001bec:	0804b423          	sd	zero,136(s1)
  if (p->pagetable)
    80001bf0:	60c8                	ld	a0,128(s1)
    80001bf2:	c501                	beqz	a0,80001bfa <freeproc+0x26>
    proc_freepagetable(p->pagetable, p->sz);
    80001bf4:	7cac                	ld	a1,120(s1)
    80001bf6:	f99ff0ef          	jal	80001b8e <proc_freepagetable>
  p->pagetable = 0;
    80001bfa:	0804b023          	sd	zero,128(s1)
  p->sz = 0;
    80001bfe:	0604bc23          	sd	zero,120(s1)
  p->pid = 0;
    80001c02:	0604a223          	sw	zero,100(s1)
  p->name[0] = 0;
    80001c06:	18048423          	sb	zero,392(s1)
  p->chan = 0;
    80001c0a:	0404b823          	sd	zero,80(s1)
  p->killed = 0;
    80001c0e:	0404ac23          	sw	zero,88(s1)
  p->paused = 0;
    80001c12:	0404ae23          	sw	zero,92(s1)
  p->xstate = 0;
    80001c16:	0604a023          	sw	zero,96(s1)
  p->state = UNUSED;
    80001c1a:	0404a423          	sw	zero,72(s1)
}
    80001c1e:	60e2                	ld	ra,24(sp)
    80001c20:	6442                	ld	s0,16(sp)
    80001c22:	64a2                	ld	s1,8(sp)
    80001c24:	6105                	addi	sp,sp,32
    80001c26:	8082                	ret

0000000080001c28 <allocproc>:
{
    80001c28:	1101                	addi	sp,sp,-32
    80001c2a:	ec06                	sd	ra,24(sp)
    80001c2c:	e822                	sd	s0,16(sp)
    80001c2e:	e426                	sd	s1,8(sp)
    80001c30:	e04a                	sd	s2,0(sp)
    80001c32:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001c34:	00014497          	auipc	s1,0x14
    80001c38:	85448493          	addi	s1,s1,-1964 # 80015488 <proc>
    80001c3c:	0001b917          	auipc	s2,0x1b
    80001c40:	04c90913          	addi	s2,s2,76 # 8001cc88 <tickslock>
    acquire(&p->lock);
    80001c44:	8526                	mv	a0,s1
    80001c46:	842ff0ef          	jal	80000c88 <acquire>
    if (p->state == UNUSED) {
    80001c4a:	44bc                	lw	a5,72(s1)
    80001c4c:	cb91                	beqz	a5,80001c60 <allocproc+0x38>
      release(&p->lock);
    80001c4e:	8526                	mv	a0,s1
    80001c50:	904ff0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001c54:	1e048493          	addi	s1,s1,480
    80001c58:	ff2496e3          	bne	s1,s2,80001c44 <allocproc+0x1c>
  return 0;
    80001c5c:	4481                	li	s1,0
    80001c5e:	a0b5                	j	80001cca <allocproc+0xa2>
  p->pid = allocpid();
    80001c60:	e6dff0ef          	jal	80001acc <allocpid>
    80001c64:	d0e8                	sw	a0,100(s1)
  p->state = USED;
    80001c66:	4785                	li	a5,1
    80001c68:	c4bc                	sw	a5,72(s1)
  p->paused = 0;
    80001c6a:	0404ae23          	sw	zero,92(s1)
  p->uid = 0; // Default root identity
    80001c6e:	1c04ac23          	sw	zero,472(s1)
    p->shm[i].shmid = -1;
    80001c72:	57fd                	li	a5,-1
    80001c74:	18f4ac23          	sw	a5,408(s1)
    p->shm[i].va = 0;
    80001c78:	1a04b023          	sd	zero,416(s1)
    p->shm[i].shmid = -1;
    80001c7c:	1af4a423          	sw	a5,424(s1)
    p->shm[i].va = 0;
    80001c80:	1a04b823          	sd	zero,432(s1)
    p->shm[i].shmid = -1;
    80001c84:	1af4ac23          	sw	a5,440(s1)
    p->shm[i].va = 0;
    80001c88:	1c04b023          	sd	zero,448(s1)
    p->shm[i].shmid = -1;
    80001c8c:	1cf4a423          	sw	a5,456(s1)
    p->shm[i].va = 0;
    80001c90:	1c04b823          	sd	zero,464(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001c94:	eddfe0ef          	jal	80000b70 <kalloc>
    80001c98:	892a                	mv	s2,a0
    80001c9a:	e4c8                	sd	a0,136(s1)
    80001c9c:	cd15                	beqz	a0,80001cd8 <allocproc+0xb0>
  p->pagetable = proc_pagetable(p);
    80001c9e:	8526                	mv	a0,s1
    80001ca0:	e6bff0ef          	jal	80001b0a <proc_pagetable>
    80001ca4:	892a                	mv	s2,a0
    80001ca6:	e0c8                	sd	a0,128(s1)
  if (p->pagetable == 0) {
    80001ca8:	c121                	beqz	a0,80001ce8 <allocproc+0xc0>
  memset(&p->context, 0, sizeof(p->context));
    80001caa:	07000613          	li	a2,112
    80001cae:	4581                	li	a1,0
    80001cb0:	09048513          	addi	a0,s1,144
    80001cb4:	8e8ff0ef          	jal	80000d9c <memset>
  p->context.ra = (uint64)forkret;
    80001cb8:	00000797          	auipc	a5,0x0
    80001cbc:	d7e78793          	addi	a5,a5,-642 # 80001a36 <forkret>
    80001cc0:	e8dc                	sd	a5,144(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001cc2:	78bc                	ld	a5,112(s1)
    80001cc4:	6705                	lui	a4,0x1
    80001cc6:	97ba                	add	a5,a5,a4
    80001cc8:	ecdc                	sd	a5,152(s1)
}
    80001cca:	8526                	mv	a0,s1
    80001ccc:	60e2                	ld	ra,24(sp)
    80001cce:	6442                	ld	s0,16(sp)
    80001cd0:	64a2                	ld	s1,8(sp)
    80001cd2:	6902                	ld	s2,0(sp)
    80001cd4:	6105                	addi	sp,sp,32
    80001cd6:	8082                	ret
    freeproc(p);
    80001cd8:	8526                	mv	a0,s1
    80001cda:	efbff0ef          	jal	80001bd4 <freeproc>
    release(&p->lock);
    80001cde:	8526                	mv	a0,s1
    80001ce0:	874ff0ef          	jal	80000d54 <release>
    return 0;
    80001ce4:	84ca                	mv	s1,s2
    80001ce6:	b7d5                	j	80001cca <allocproc+0xa2>
    freeproc(p);
    80001ce8:	8526                	mv	a0,s1
    80001cea:	eebff0ef          	jal	80001bd4 <freeproc>
    release(&p->lock);
    80001cee:	8526                	mv	a0,s1
    80001cf0:	864ff0ef          	jal	80000d54 <release>
    return 0;
    80001cf4:	84ca                	mv	s1,s2
    80001cf6:	bfd1                	j	80001cca <allocproc+0xa2>

0000000080001cf8 <userinit>:
{
    80001cf8:	1101                	addi	sp,sp,-32
    80001cfa:	ec06                	sd	ra,24(sp)
    80001cfc:	e822                	sd	s0,16(sp)
    80001cfe:	e426                	sd	s1,8(sp)
    80001d00:	1000                	addi	s0,sp,32
  p = allocproc();
    80001d02:	f27ff0ef          	jal	80001c28 <allocproc>
    80001d06:	84aa                	mv	s1,a0
  initproc = p;
    80001d08:	0000b797          	auipc	a5,0xb
    80001d0c:	12a7b423          	sd	a0,296(a5) # 8000ce30 <initproc>
  p->cwd = namei("/");
    80001d10:	00007517          	auipc	a0,0x7
    80001d14:	48050513          	addi	a0,a0,1152 # 80009190 <etext+0x190>
    80001d18:	3cc020ef          	jal	800040e4 <namei>
    80001d1c:	18a4b023          	sd	a0,384(s1)
  p->state = RUNNABLE;
    80001d20:	478d                	li	a5,3
    80001d22:	c4bc                	sw	a5,72(s1)
  release(&p->lock);
    80001d24:	8526                	mv	a0,s1
    80001d26:	82eff0ef          	jal	80000d54 <release>
}
    80001d2a:	60e2                	ld	ra,24(sp)
    80001d2c:	6442                	ld	s0,16(sp)
    80001d2e:	64a2                	ld	s1,8(sp)
    80001d30:	6105                	addi	sp,sp,32
    80001d32:	8082                	ret

0000000080001d34 <growproc>:
{
    80001d34:	1101                	addi	sp,sp,-32
    80001d36:	ec06                	sd	ra,24(sp)
    80001d38:	e822                	sd	s0,16(sp)
    80001d3a:	e426                	sd	s1,8(sp)
    80001d3c:	e04a                	sd	s2,0(sp)
    80001d3e:	1000                	addi	s0,sp,32
    80001d40:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001d42:	cc3ff0ef          	jal	80001a04 <myproc>
    80001d46:	892a                	mv	s2,a0
  sz = p->sz;
    80001d48:	7d2c                	ld	a1,120(a0)
  if (n > 0) {
    80001d4a:	02905963          	blez	s1,80001d7c <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001d4e:	00b48633          	add	a2,s1,a1
    80001d52:	020007b7          	lui	a5,0x2000
    80001d56:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001d58:	07b6                	slli	a5,a5,0xd
    80001d5a:	02c7ea63          	bltu	a5,a2,80001d8e <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001d5e:	4691                	li	a3,4
    80001d60:	6148                	ld	a0,128(a0)
    80001d62:	e60ff0ef          	jal	800013c2 <uvmalloc>
    80001d66:	85aa                	mv	a1,a0
    80001d68:	c50d                	beqz	a0,80001d92 <growproc+0x5e>
  p->sz = sz;
    80001d6a:	06b93c23          	sd	a1,120(s2)
  return 0;
    80001d6e:	4501                	li	a0,0
}
    80001d70:	60e2                	ld	ra,24(sp)
    80001d72:	6442                	ld	s0,16(sp)
    80001d74:	64a2                	ld	s1,8(sp)
    80001d76:	6902                	ld	s2,0(sp)
    80001d78:	6105                	addi	sp,sp,32
    80001d7a:	8082                	ret
  } else if (n < 0) {
    80001d7c:	fe04d7e3          	bgez	s1,80001d6a <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001d80:	00b48633          	add	a2,s1,a1
    80001d84:	6148                	ld	a0,128(a0)
    80001d86:	df8ff0ef          	jal	8000137e <uvmdealloc>
    80001d8a:	85aa                	mv	a1,a0
    80001d8c:	bff9                	j	80001d6a <growproc+0x36>
      return -1;
    80001d8e:	557d                	li	a0,-1
    80001d90:	b7c5                	j	80001d70 <growproc+0x3c>
      return -1;
    80001d92:	557d                	li	a0,-1
    80001d94:	bff1                	j	80001d70 <growproc+0x3c>

0000000080001d96 <kfork>:
{
    80001d96:	7139                	addi	sp,sp,-64
    80001d98:	fc06                	sd	ra,56(sp)
    80001d9a:	f822                	sd	s0,48(sp)
    80001d9c:	f426                	sd	s1,40(sp)
    80001d9e:	e456                	sd	s5,8(sp)
    80001da0:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001da2:	c63ff0ef          	jal	80001a04 <myproc>
    80001da6:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001da8:	e81ff0ef          	jal	80001c28 <allocproc>
    80001dac:	0e050e63          	beqz	a0,80001ea8 <kfork+0x112>
    80001db0:	ec4e                	sd	s3,24(sp)
    80001db2:	89aa                	mv	s3,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001db4:	078ab603          	ld	a2,120(s5)
    80001db8:	614c                	ld	a1,128(a0)
    80001dba:	080ab503          	ld	a0,128(s5)
    80001dbe:	f3cff0ef          	jal	800014fa <uvmcopy>
    80001dc2:	04054863          	bltz	a0,80001e12 <kfork+0x7c>
    80001dc6:	f04a                	sd	s2,32(sp)
    80001dc8:	e852                	sd	s4,16(sp)
  np->sz = p->sz;
    80001dca:	078ab783          	ld	a5,120(s5)
    80001dce:	06f9bc23          	sd	a5,120(s3) # 1078 <_entry-0x7fffef88>
  *(np->trapframe) = *(p->trapframe);
    80001dd2:	088ab683          	ld	a3,136(s5)
    80001dd6:	87b6                	mv	a5,a3
    80001dd8:	0889b703          	ld	a4,136(s3)
    80001ddc:	12068693          	addi	a3,a3,288
    80001de0:	6388                	ld	a0,0(a5)
    80001de2:	678c                	ld	a1,8(a5)
    80001de4:	6b90                	ld	a2,16(a5)
    80001de6:	e308                	sd	a0,0(a4)
    80001de8:	e70c                	sd	a1,8(a4)
    80001dea:	eb10                	sd	a2,16(a4)
    80001dec:	6f90                	ld	a2,24(a5)
    80001dee:	ef10                	sd	a2,24(a4)
    80001df0:	02078793          	addi	a5,a5,32
    80001df4:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001df8:	fed794e3          	bne	a5,a3,80001de0 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001dfc:	0889b783          	ld	a5,136(s3)
    80001e00:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001e04:	100a8493          	addi	s1,s5,256
    80001e08:	10098913          	addi	s2,s3,256
    80001e0c:	180a8a13          	addi	s4,s5,384
    80001e10:	a831                	j	80001e2c <kfork+0x96>
    freeproc(np);
    80001e12:	854e                	mv	a0,s3
    80001e14:	dc1ff0ef          	jal	80001bd4 <freeproc>
    release(&np->lock);
    80001e18:	854e                	mv	a0,s3
    80001e1a:	f3bfe0ef          	jal	80000d54 <release>
    return -1;
    80001e1e:	54fd                	li	s1,-1
    80001e20:	69e2                	ld	s3,24(sp)
    80001e22:	a8a5                	j	80001e9a <kfork+0x104>
  for (i = 0; i < NOFILE; i++)
    80001e24:	04a1                	addi	s1,s1,8
    80001e26:	0921                	addi	s2,s2,8
    80001e28:	01448963          	beq	s1,s4,80001e3a <kfork+0xa4>
    if (p->ofile[i])
    80001e2c:	6088                	ld	a0,0(s1)
    80001e2e:	d97d                	beqz	a0,80001e24 <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001e30:	189020ef          	jal	800047b8 <filedup>
    80001e34:	00a93023          	sd	a0,0(s2)
    80001e38:	b7f5                	j	80001e24 <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001e3a:	180ab503          	ld	a0,384(s5)
    80001e3e:	151010ef          	jal	8000378e <idup>
    80001e42:	18a9b023          	sd	a0,384(s3)
  np->uid = p->uid; // Child inherits parent's UID across fork()
    80001e46:	1d8aa783          	lw	a5,472(s5)
    80001e4a:	1cf9ac23          	sw	a5,472(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001e4e:	4641                	li	a2,16
    80001e50:	188a8593          	addi	a1,s5,392
    80001e54:	18898513          	addi	a0,s3,392
    80001e58:	898ff0ef          	jal	80000ef0 <safestrcpy>
  pid = np->pid;
    80001e5c:	0649a483          	lw	s1,100(s3)
  release(&np->lock);
    80001e60:	854e                	mv	a0,s3
    80001e62:	ef3fe0ef          	jal	80000d54 <release>
  acquire(&wait_lock);
    80001e66:	00013517          	auipc	a0,0x13
    80001e6a:	1da50513          	addi	a0,a0,474 # 80015040 <wait_lock>
    80001e6e:	e1bfe0ef          	jal	80000c88 <acquire>
  np->parent = p;
    80001e72:	0759b423          	sd	s5,104(s3)
  release(&wait_lock);
    80001e76:	00013517          	auipc	a0,0x13
    80001e7a:	1ca50513          	addi	a0,a0,458 # 80015040 <wait_lock>
    80001e7e:	ed7fe0ef          	jal	80000d54 <release>
  acquire(&np->lock);
    80001e82:	854e                	mv	a0,s3
    80001e84:	e05fe0ef          	jal	80000c88 <acquire>
  np->state = RUNNABLE;
    80001e88:	478d                	li	a5,3
    80001e8a:	04f9a423          	sw	a5,72(s3)
  release(&np->lock);
    80001e8e:	854e                	mv	a0,s3
    80001e90:	ec5fe0ef          	jal	80000d54 <release>
  return pid;
    80001e94:	7902                	ld	s2,32(sp)
    80001e96:	69e2                	ld	s3,24(sp)
    80001e98:	6a42                	ld	s4,16(sp)
}
    80001e9a:	8526                	mv	a0,s1
    80001e9c:	70e2                	ld	ra,56(sp)
    80001e9e:	7442                	ld	s0,48(sp)
    80001ea0:	74a2                	ld	s1,40(sp)
    80001ea2:	6aa2                	ld	s5,8(sp)
    80001ea4:	6121                	addi	sp,sp,64
    80001ea6:	8082                	ret
    return -1;
    80001ea8:	54fd                	li	s1,-1
    80001eaa:	bfc5                	j	80001e9a <kfork+0x104>

0000000080001eac <scheduler>:
{
    80001eac:	711d                	addi	sp,sp,-96
    80001eae:	ec86                	sd	ra,88(sp)
    80001eb0:	e8a2                	sd	s0,80(sp)
    80001eb2:	e4a6                	sd	s1,72(sp)
    80001eb4:	e0ca                	sd	s2,64(sp)
    80001eb6:	fc4e                	sd	s3,56(sp)
    80001eb8:	f852                	sd	s4,48(sp)
    80001eba:	f456                	sd	s5,40(sp)
    80001ebc:	f05a                	sd	s6,32(sp)
    80001ebe:	ec5e                	sd	s7,24(sp)
    80001ec0:	e862                	sd	s8,16(sp)
    80001ec2:	e466                	sd	s9,8(sp)
    80001ec4:	1080                	addi	s0,sp,96
    80001ec6:	8792                	mv	a5,tp
  int id = r_tp();
    80001ec8:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001eca:	00779a93          	slli	s5,a5,0x7
    80001ece:	00013717          	auipc	a4,0x13
    80001ed2:	12a70713          	addi	a4,a4,298 # 80014ff8 <pid_lock>
    80001ed6:	9756                	add	a4,a4,s5
    80001ed8:	08073823          	sd	zero,144(a4)
        swtch(&c->context, &p->context);
    80001edc:	00013717          	auipc	a4,0x13
    80001ee0:	1b470713          	addi	a4,a4,436 # 80015090 <cpus+0x8>
    80001ee4:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001ee6:	4c11                	li	s8,4
        c->proc = p;
    80001ee8:	00013b17          	auipc	s6,0x13
    80001eec:	110b0b13          	addi	s6,s6,272 # 80014ff8 <pid_lock>
    80001ef0:	079e                	slli	a5,a5,0x7
    80001ef2:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001ef6:	4b85                	li	s7,1
    80001ef8:	a0a9                	j	80001f42 <scheduler+0x96>
      release(&p->lock);
    80001efa:	8526                	mv	a0,s1
    80001efc:	e59fe0ef          	jal	80000d54 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001f00:	1e048493          	addi	s1,s1,480
    80001f04:	03248b63          	beq	s1,s2,80001f3a <scheduler+0x8e>
      acquire(&p->lock);
    80001f08:	8526                	mv	a0,s1
    80001f0a:	d7ffe0ef          	jal	80000c88 <acquire>
      if (p->state == RUNNABLE) {
    80001f0e:	44bc                	lw	a5,72(s1)
    80001f10:	ff3795e3          	bne	a5,s3,80001efa <scheduler+0x4e>
        p->state = RUNNING;
    80001f14:	0584a423          	sw	s8,72(s1)
        c->proc = p;
    80001f18:	089a3823          	sd	s1,144(s4)
        swtch(&c->context, &p->context);
    80001f1c:	09048593          	addi	a1,s1,144
    80001f20:	8556                	mv	a0,s5
    80001f22:	7f0000ef          	jal	80002712 <swtch>
    80001f26:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001f28:	2781                	sext.w	a5,a5
    80001f2a:	079e                	slli	a5,a5,0x7
    80001f2c:	97da                	add	a5,a5,s6
    80001f2e:	1007a623          	sw	zero,268(a5)
        c->proc = 0;
    80001f32:	080a3823          	sd	zero,144(s4)
        found = 1;
    80001f36:	8cde                	mv	s9,s7
    80001f38:	b7c9                	j	80001efa <scheduler+0x4e>
    if (found == 0) {
    80001f3a:	000c9463          	bnez	s9,80001f42 <scheduler+0x96>
      asm volatile("wfi");
    80001f3e:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001f42:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001f46:	10017073          	csrci	sstatus,2
    int found = 0;
    80001f4a:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001f4c:	00013497          	auipc	s1,0x13
    80001f50:	53c48493          	addi	s1,s1,1340 # 80015488 <proc>
      if (p->state == RUNNABLE) {
    80001f54:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001f56:	0001b917          	auipc	s2,0x1b
    80001f5a:	d3290913          	addi	s2,s2,-718 # 8001cc88 <tickslock>
    80001f5e:	b76d                	j	80001f08 <scheduler+0x5c>

0000000080001f60 <sched>:
{
    80001f60:	7179                	addi	sp,sp,-48
    80001f62:	f406                	sd	ra,40(sp)
    80001f64:	f022                	sd	s0,32(sp)
    80001f66:	ec26                	sd	s1,24(sp)
    80001f68:	e84a                	sd	s2,16(sp)
    80001f6a:	e44e                	sd	s3,8(sp)
    80001f6c:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001f6e:	a97ff0ef          	jal	80001a04 <myproc>
    80001f72:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001f74:	caffe0ef          	jal	80000c22 <holding>
    80001f78:	c935                	beqz	a0,80001fec <sched+0x8c>
  asm volatile("mv %0, tp" : "=r"(x));
    80001f7a:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001f7c:	2781                	sext.w	a5,a5
    80001f7e:	079e                	slli	a5,a5,0x7
    80001f80:	00013717          	auipc	a4,0x13
    80001f84:	07870713          	addi	a4,a4,120 # 80014ff8 <pid_lock>
    80001f88:	97ba                	add	a5,a5,a4
    80001f8a:	1087a703          	lw	a4,264(a5)
    80001f8e:	4785                	li	a5,1
    80001f90:	06f71463          	bne	a4,a5,80001ff8 <sched+0x98>
  if (p->state == RUNNING)
    80001f94:	44b8                	lw	a4,72(s1)
    80001f96:	4791                	li	a5,4
    80001f98:	06f70663          	beq	a4,a5,80002004 <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001f9c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001fa0:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001fa2:	e7bd                	bnez	a5,80002010 <sched+0xb0>
  asm volatile("mv %0, tp" : "=r"(x));
    80001fa4:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001fa6:	00013917          	auipc	s2,0x13
    80001faa:	05290913          	addi	s2,s2,82 # 80014ff8 <pid_lock>
    80001fae:	2781                	sext.w	a5,a5
    80001fb0:	079e                	slli	a5,a5,0x7
    80001fb2:	97ca                	add	a5,a5,s2
    80001fb4:	10c7a983          	lw	s3,268(a5)
    80001fb8:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001fba:	2781                	sext.w	a5,a5
    80001fbc:	079e                	slli	a5,a5,0x7
    80001fbe:	07a1                	addi	a5,a5,8
    80001fc0:	00013597          	auipc	a1,0x13
    80001fc4:	0c858593          	addi	a1,a1,200 # 80015088 <cpus>
    80001fc8:	95be                	add	a1,a1,a5
    80001fca:	09048513          	addi	a0,s1,144
    80001fce:	744000ef          	jal	80002712 <swtch>
    80001fd2:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001fd4:	2781                	sext.w	a5,a5
    80001fd6:	079e                	slli	a5,a5,0x7
    80001fd8:	993e                	add	s2,s2,a5
    80001fda:	11392623          	sw	s3,268(s2)
}
    80001fde:	70a2                	ld	ra,40(sp)
    80001fe0:	7402                	ld	s0,32(sp)
    80001fe2:	64e2                	ld	s1,24(sp)
    80001fe4:	6942                	ld	s2,16(sp)
    80001fe6:	69a2                	ld	s3,8(sp)
    80001fe8:	6145                	addi	sp,sp,48
    80001fea:	8082                	ret
    panic("sched p->lock");
    80001fec:	00007517          	auipc	a0,0x7
    80001ff0:	1ac50513          	addi	a0,a0,428 # 80009198 <etext+0x198>
    80001ff4:	863fe0ef          	jal	80000856 <panic>
    panic("sched locks");
    80001ff8:	00007517          	auipc	a0,0x7
    80001ffc:	1b050513          	addi	a0,a0,432 # 800091a8 <etext+0x1a8>
    80002000:	857fe0ef          	jal	80000856 <panic>
    panic("sched RUNNING");
    80002004:	00007517          	auipc	a0,0x7
    80002008:	1b450513          	addi	a0,a0,436 # 800091b8 <etext+0x1b8>
    8000200c:	84bfe0ef          	jal	80000856 <panic>
    panic("sched interruptible");
    80002010:	00007517          	auipc	a0,0x7
    80002014:	1b850513          	addi	a0,a0,440 # 800091c8 <etext+0x1c8>
    80002018:	83ffe0ef          	jal	80000856 <panic>

000000008000201c <yield>:
{
    8000201c:	1101                	addi	sp,sp,-32
    8000201e:	ec06                	sd	ra,24(sp)
    80002020:	e822                	sd	s0,16(sp)
    80002022:	e426                	sd	s1,8(sp)
    80002024:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002026:	9dfff0ef          	jal	80001a04 <myproc>
    8000202a:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000202c:	c5dfe0ef          	jal	80000c88 <acquire>
  p->state = RUNNABLE;
    80002030:	478d                	li	a5,3
    80002032:	c4bc                	sw	a5,72(s1)
  sched();
    80002034:	f2dff0ef          	jal	80001f60 <sched>
  release(&p->lock);
    80002038:	8526                	mv	a0,s1
    8000203a:	d1bfe0ef          	jal	80000d54 <release>
}
    8000203e:	60e2                	ld	ra,24(sp)
    80002040:	6442                	ld	s0,16(sp)
    80002042:	64a2                	ld	s1,8(sp)
    80002044:	6105                	addi	sp,sp,32
    80002046:	8082                	ret

0000000080002048 <pause_yield>:
{
    80002048:	1101                	addi	sp,sp,-32
    8000204a:	ec06                	sd	ra,24(sp)
    8000204c:	e822                	sd	s0,16(sp)
    8000204e:	e426                	sd	s1,8(sp)
    80002050:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002052:	9b3ff0ef          	jal	80001a04 <myproc>
    80002056:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002058:	c31fe0ef          	jal	80000c88 <acquire>
  if (p->paused)
    8000205c:	4cf8                	lw	a4,92(s1)
    p->state = RUNNABLE;
    8000205e:	478d                	li	a5,3
  if (p->paused)
    80002060:	c311                	beqz	a4,80002064 <pause_yield+0x1c>
    p->state = PAUSED;
    80002062:	4799                	li	a5,6
    80002064:	c4bc                	sw	a5,72(s1)
  sched();
    80002066:	efbff0ef          	jal	80001f60 <sched>
  release(&p->lock);
    8000206a:	8526                	mv	a0,s1
    8000206c:	ce9fe0ef          	jal	80000d54 <release>
}
    80002070:	60e2                	ld	ra,24(sp)
    80002072:	6442                	ld	s0,16(sp)
    80002074:	64a2                	ld	s1,8(sp)
    80002076:	6105                	addi	sp,sp,32
    80002078:	8082                	ret

000000008000207a <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    8000207a:	1101                	addi	sp,sp,-32
    8000207c:	ec06                	sd	ra,24(sp)
    8000207e:	e822                	sd	s0,16(sp)
    80002080:	e426                	sd	s1,8(sp)
    80002082:	e04a                	sd	s2,0(sp)
    80002084:	1000                	addi	s0,sp,32
    80002086:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002088:	97dff0ef          	jal	80001a04 <myproc>
    8000208c:	892a                	mv	s2,a0

  acquire(&p->lock);
    8000208e:	bfbfe0ef          	jal	80000c88 <acquire>
  if (chan == 0)
    80002092:	cc81                	beqz	s1,800020aa <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    80002094:	04993823          	sd	s1,80(s2)
  release(&p->lock);
    80002098:	854a                	mv	a0,s2
    8000209a:	cbbfe0ef          	jal	80000d54 <release>
}
    8000209e:	60e2                	ld	ra,24(sp)
    800020a0:	6442                	ld	s0,16(sp)
    800020a2:	64a2                	ld	s1,8(sp)
    800020a4:	6902                	ld	s2,0(sp)
    800020a6:	6105                	addi	sp,sp,32
    800020a8:	8082                	ret
    panic("sleep_prepare: zero chan");
    800020aa:	00007517          	auipc	a0,0x7
    800020ae:	13650513          	addi	a0,a0,310 # 800091e0 <etext+0x1e0>
    800020b2:	fa4fe0ef          	jal	80000856 <panic>

00000000800020b6 <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    800020b6:	1101                	addi	sp,sp,-32
    800020b8:	ec06                	sd	ra,24(sp)
    800020ba:	e822                	sd	s0,16(sp)
    800020bc:	e426                	sd	s1,8(sp)
    800020be:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800020c0:	945ff0ef          	jal	80001a04 <myproc>
    800020c4:	84aa                	mv	s1,a0

  acquire(&p->lock);
    800020c6:	bc3fe0ef          	jal	80000c88 <acquire>
  if (p->chan != 0) {
    800020ca:	68bc                	ld	a5,80(s1)
    800020cc:	c789                	beqz	a5,800020d6 <sleep+0x20>
    p->state = SLEEPING;
    800020ce:	4789                	li	a5,2
    800020d0:	c4bc                	sw	a5,72(s1)
    sched();
    800020d2:	e8fff0ef          	jal	80001f60 <sched>
  }
  release(&p->lock);
    800020d6:	8526                	mv	a0,s1
    800020d8:	c7dfe0ef          	jal	80000d54 <release>
}
    800020dc:	60e2                	ld	ra,24(sp)
    800020de:	6442                	ld	s0,16(sp)
    800020e0:	64a2                	ld	s1,8(sp)
    800020e2:	6105                	addi	sp,sp,32
    800020e4:	8082                	ret

00000000800020e6 <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    800020e6:	7139                	addi	sp,sp,-64
    800020e8:	fc06                	sd	ra,56(sp)
    800020ea:	f822                	sd	s0,48(sp)
    800020ec:	f426                	sd	s1,40(sp)
    800020ee:	f04a                	sd	s2,32(sp)
    800020f0:	ec4e                	sd	s3,24(sp)
    800020f2:	e852                	sd	s4,16(sp)
    800020f4:	e456                	sd	s5,8(sp)
    800020f6:	0080                	addi	s0,sp,64
    800020f8:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    800020fa:	00013497          	auipc	s1,0x13
    800020fe:	38e48493          	addi	s1,s1,910 # 80015488 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    80002102:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80002104:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80002106:	0001b997          	auipc	s3,0x1b
    8000210a:	b8298993          	addi	s3,s3,-1150 # 8001cc88 <tickslock>
    8000210e:	a801                	j	8000211e <wakeup+0x38>
      }
    }
    release(&p->lock);
    80002110:	8526                	mv	a0,s1
    80002112:	c43fe0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002116:	1e048493          	addi	s1,s1,480
    8000211a:	03348063          	beq	s1,s3,8000213a <wakeup+0x54>
    acquire(&p->lock);
    8000211e:	8526                	mv	a0,s1
    80002120:	b69fe0ef          	jal	80000c88 <acquire>
    if (p->chan == chan) {
    80002124:	68bc                	ld	a5,80(s1)
    80002126:	ff2795e3          	bne	a5,s2,80002110 <wakeup+0x2a>
      p->chan = 0;
    8000212a:	0404b823          	sd	zero,80(s1)
      if (p->state == SLEEPING) {
    8000212e:	44bc                	lw	a5,72(s1)
    80002130:	ff4790e3          	bne	a5,s4,80002110 <wakeup+0x2a>
        p->state = RUNNABLE;
    80002134:	0554a423          	sw	s5,72(s1)
    80002138:	bfe1                	j	80002110 <wakeup+0x2a>
  }
}
    8000213a:	70e2                	ld	ra,56(sp)
    8000213c:	7442                	ld	s0,48(sp)
    8000213e:	74a2                	ld	s1,40(sp)
    80002140:	7902                	ld	s2,32(sp)
    80002142:	69e2                	ld	s3,24(sp)
    80002144:	6a42                	ld	s4,16(sp)
    80002146:	6aa2                	ld	s5,8(sp)
    80002148:	6121                	addi	sp,sp,64
    8000214a:	8082                	ret

000000008000214c <reparent>:
{
    8000214c:	7179                	addi	sp,sp,-48
    8000214e:	f406                	sd	ra,40(sp)
    80002150:	f022                	sd	s0,32(sp)
    80002152:	ec26                	sd	s1,24(sp)
    80002154:	e84a                	sd	s2,16(sp)
    80002156:	e44e                	sd	s3,8(sp)
    80002158:	e052                	sd	s4,0(sp)
    8000215a:	1800                	addi	s0,sp,48
    8000215c:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000215e:	00013497          	auipc	s1,0x13
    80002162:	32a48493          	addi	s1,s1,810 # 80015488 <proc>
      pp->parent = initproc;
    80002166:	0000ba17          	auipc	s4,0xb
    8000216a:	ccaa0a13          	addi	s4,s4,-822 # 8000ce30 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000216e:	0001b997          	auipc	s3,0x1b
    80002172:	b1a98993          	addi	s3,s3,-1254 # 8001cc88 <tickslock>
    80002176:	a029                	j	80002180 <reparent+0x34>
    80002178:	1e048493          	addi	s1,s1,480
    8000217c:	01348b63          	beq	s1,s3,80002192 <reparent+0x46>
    if (pp->parent == p) {
    80002180:	74bc                	ld	a5,104(s1)
    80002182:	ff279be3          	bne	a5,s2,80002178 <reparent+0x2c>
      pp->parent = initproc;
    80002186:	000a3503          	ld	a0,0(s4)
    8000218a:	f4a8                	sd	a0,104(s1)
      wakeup(initproc);
    8000218c:	f5bff0ef          	jal	800020e6 <wakeup>
    80002190:	b7e5                	j	80002178 <reparent+0x2c>
}
    80002192:	70a2                	ld	ra,40(sp)
    80002194:	7402                	ld	s0,32(sp)
    80002196:	64e2                	ld	s1,24(sp)
    80002198:	6942                	ld	s2,16(sp)
    8000219a:	69a2                	ld	s3,8(sp)
    8000219c:	6a02                	ld	s4,0(sp)
    8000219e:	6145                	addi	sp,sp,48
    800021a0:	8082                	ret

00000000800021a2 <kexit>:
{
    800021a2:	7179                	addi	sp,sp,-48
    800021a4:	f406                	sd	ra,40(sp)
    800021a6:	f022                	sd	s0,32(sp)
    800021a8:	ec26                	sd	s1,24(sp)
    800021aa:	e84a                	sd	s2,16(sp)
    800021ac:	e44e                	sd	s3,8(sp)
    800021ae:	e052                	sd	s4,0(sp)
    800021b0:	1800                	addi	s0,sp,48
    800021b2:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800021b4:	851ff0ef          	jal	80001a04 <myproc>
    800021b8:	89aa                	mv	s3,a0
  if (p == initproc)
    800021ba:	0000b797          	auipc	a5,0xb
    800021be:	c767b783          	ld	a5,-906(a5) # 8000ce30 <initproc>
    800021c2:	10050493          	addi	s1,a0,256
    800021c6:	18050913          	addi	s2,a0,384
    800021ca:	00a79b63          	bne	a5,a0,800021e0 <kexit+0x3e>
    panic("init exiting");
    800021ce:	00007517          	auipc	a0,0x7
    800021d2:	03250513          	addi	a0,a0,50 # 80009200 <etext+0x200>
    800021d6:	e80fe0ef          	jal	80000856 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    800021da:	04a1                	addi	s1,s1,8
    800021dc:	01248963          	beq	s1,s2,800021ee <kexit+0x4c>
    if (p->ofile[fd]) {
    800021e0:	6088                	ld	a0,0(s1)
    800021e2:	dd65                	beqz	a0,800021da <kexit+0x38>
      fileclose(f);
    800021e4:	61a020ef          	jal	800047fe <fileclose>
      p->ofile[fd] = 0;
    800021e8:	0004b023          	sd	zero,0(s1)
    800021ec:	b7fd                	j	800021da <kexit+0x38>
  kshm_exit(p);
    800021ee:	854e                	mv	a0,s3
    800021f0:	019040ef          	jal	80006a08 <kshm_exit>
  begin_op();
    800021f4:	0d6020ef          	jal	800042ca <begin_op>
  iput(p->cwd);
    800021f8:	1809b503          	ld	a0,384(s3)
    800021fc:	7c8010ef          	jal	800039c4 <iput>
  end_op();
    80002200:	156020ef          	jal	80004356 <end_op>
  p->cwd = 0;
    80002204:	1809b023          	sd	zero,384(s3)
  acquire(&wait_lock);
    80002208:	00013517          	auipc	a0,0x13
    8000220c:	e3850513          	addi	a0,a0,-456 # 80015040 <wait_lock>
    80002210:	a79fe0ef          	jal	80000c88 <acquire>
  reparent(p);
    80002214:	854e                	mv	a0,s3
    80002216:	f37ff0ef          	jal	8000214c <reparent>
  wakeup(p->parent);
    8000221a:	0689b503          	ld	a0,104(s3)
    8000221e:	ec9ff0ef          	jal	800020e6 <wakeup>
  acquire(&p->lock);
    80002222:	854e                	mv	a0,s3
    80002224:	a65fe0ef          	jal	80000c88 <acquire>
  p->xstate = status;
    80002228:	0749a023          	sw	s4,96(s3)
  p->state = ZOMBIE;
    8000222c:	4795                	li	a5,5
    8000222e:	04f9a423          	sw	a5,72(s3)
  release(&wait_lock);
    80002232:	00013517          	auipc	a0,0x13
    80002236:	e0e50513          	addi	a0,a0,-498 # 80015040 <wait_lock>
    8000223a:	b1bfe0ef          	jal	80000d54 <release>
  sched();
    8000223e:	d23ff0ef          	jal	80001f60 <sched>
  panic("zombie exit");
    80002242:	00007517          	auipc	a0,0x7
    80002246:	fce50513          	addi	a0,a0,-50 # 80009210 <etext+0x210>
    8000224a:	e0cfe0ef          	jal	80000856 <panic>

000000008000224e <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    8000224e:	c535                	beqz	a0,800022ba <kkill+0x6c>
{
    80002250:	7179                	addi	sp,sp,-48
    80002252:	f406                	sd	ra,40(sp)
    80002254:	f022                	sd	s0,32(sp)
    80002256:	ec26                	sd	s1,24(sp)
    80002258:	e84a                	sd	s2,16(sp)
    8000225a:	e44e                	sd	s3,8(sp)
    8000225c:	1800                	addi	s0,sp,48
    8000225e:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002260:	00013497          	auipc	s1,0x13
    80002264:	22848493          	addi	s1,s1,552 # 80015488 <proc>
    80002268:	0001b997          	auipc	s3,0x1b
    8000226c:	a2098993          	addi	s3,s3,-1504 # 8001cc88 <tickslock>
    acquire(&p->lock);
    80002270:	8526                	mv	a0,s1
    80002272:	a17fe0ef          	jal	80000c88 <acquire>
    if (p->pid == pid) {
    80002276:	50fc                	lw	a5,100(s1)
    80002278:	01278b63          	beq	a5,s2,8000228e <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    8000227c:	8526                	mv	a0,s1
    8000227e:	ad7fe0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002282:	1e048493          	addi	s1,s1,480
    80002286:	ff3495e3          	bne	s1,s3,80002270 <kkill+0x22>
  }
  return -1;
    8000228a:	557d                	li	a0,-1
    8000228c:	a005                	j	800022ac <kkill+0x5e>
      p->killed = 1;
    8000228e:	4785                	li	a5,1
    80002290:	ccbc                	sw	a5,88(s1)
      p->paused = 0;
    80002292:	0404ae23          	sw	zero,92(s1)
      if (p->state == SLEEPING || p->state == PAUSED) {
    80002296:	44bc                	lw	a5,72(s1)
    80002298:	9bed                	andi	a5,a5,-5
    8000229a:	4709                	li	a4,2
    8000229c:	00e79463          	bne	a5,a4,800022a4 <kkill+0x56>
        p->state = RUNNABLE;
    800022a0:	478d                	li	a5,3
    800022a2:	c4bc                	sw	a5,72(s1)
      release(&p->lock);
    800022a4:	8526                	mv	a0,s1
    800022a6:	aaffe0ef          	jal	80000d54 <release>
      return 0;
    800022aa:	4501                	li	a0,0
}
    800022ac:	70a2                	ld	ra,40(sp)
    800022ae:	7402                	ld	s0,32(sp)
    800022b0:	64e2                	ld	s1,24(sp)
    800022b2:	6942                	ld	s2,16(sp)
    800022b4:	69a2                	ld	s3,8(sp)
    800022b6:	6145                	addi	sp,sp,48
    800022b8:	8082                	ret
    return -1;
    800022ba:	557d                	li	a0,-1
}
    800022bc:	8082                	ret

00000000800022be <setkilled>:

void
setkilled(struct proc *p)
{
    800022be:	1101                	addi	sp,sp,-32
    800022c0:	ec06                	sd	ra,24(sp)
    800022c2:	e822                	sd	s0,16(sp)
    800022c4:	e426                	sd	s1,8(sp)
    800022c6:	1000                	addi	s0,sp,32
    800022c8:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800022ca:	9bffe0ef          	jal	80000c88 <acquire>
  p->killed = 1;
    800022ce:	4785                	li	a5,1
    800022d0:	ccbc                	sw	a5,88(s1)
  p->paused = 0;
    800022d2:	0404ae23          	sw	zero,92(s1)
  if (p->state == PAUSED)
    800022d6:	44b8                	lw	a4,72(s1)
    800022d8:	4799                	li	a5,6
    800022da:	00f70a63          	beq	a4,a5,800022ee <setkilled+0x30>
    p->state = RUNNABLE;
  release(&p->lock);
    800022de:	8526                	mv	a0,s1
    800022e0:	a75fe0ef          	jal	80000d54 <release>
}
    800022e4:	60e2                	ld	ra,24(sp)
    800022e6:	6442                	ld	s0,16(sp)
    800022e8:	64a2                	ld	s1,8(sp)
    800022ea:	6105                	addi	sp,sp,32
    800022ec:	8082                	ret
    p->state = RUNNABLE;
    800022ee:	478d                	li	a5,3
    800022f0:	c4bc                	sw	a5,72(s1)
    800022f2:	b7f5                	j	800022de <setkilled+0x20>

00000000800022f4 <killed>:

int
killed(struct proc *p)
{
    800022f4:	1101                	addi	sp,sp,-32
    800022f6:	ec06                	sd	ra,24(sp)
    800022f8:	e822                	sd	s0,16(sp)
    800022fa:	e426                	sd	s1,8(sp)
    800022fc:	e04a                	sd	s2,0(sp)
    800022fe:	1000                	addi	s0,sp,32
    80002300:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    80002302:	987fe0ef          	jal	80000c88 <acquire>
  k = p->killed;
    80002306:	4cbc                	lw	a5,88(s1)
    80002308:	893e                	mv	s2,a5
  release(&p->lock);
    8000230a:	8526                	mv	a0,s1
    8000230c:	a49fe0ef          	jal	80000d54 <release>
  return k;
}
    80002310:	854a                	mv	a0,s2
    80002312:	60e2                	ld	ra,24(sp)
    80002314:	6442                	ld	s0,16(sp)
    80002316:	64a2                	ld	s1,8(sp)
    80002318:	6902                	ld	s2,0(sp)
    8000231a:	6105                	addi	sp,sp,32
    8000231c:	8082                	ret

000000008000231e <kwait>:
{
    8000231e:	715d                	addi	sp,sp,-80
    80002320:	e486                	sd	ra,72(sp)
    80002322:	e0a2                	sd	s0,64(sp)
    80002324:	fc26                	sd	s1,56(sp)
    80002326:	f84a                	sd	s2,48(sp)
    80002328:	f44e                	sd	s3,40(sp)
    8000232a:	f052                	sd	s4,32(sp)
    8000232c:	ec56                	sd	s5,24(sp)
    8000232e:	e85a                	sd	s6,16(sp)
    80002330:	e45e                	sd	s7,8(sp)
    80002332:	0880                	addi	s0,sp,80
    80002334:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    80002336:	eceff0ef          	jal	80001a04 <myproc>
    8000233a:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000233c:	00013517          	auipc	a0,0x13
    80002340:	d0450513          	addi	a0,a0,-764 # 80015040 <wait_lock>
    80002344:	945fe0ef          	jal	80000c88 <acquire>
        if (pp->state == ZOMBIE) {
    80002348:	4a15                	li	s4,5
        havekids = 1;
    8000234a:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000234c:	0001b997          	auipc	s3,0x1b
    80002350:	93c98993          	addi	s3,s3,-1732 # 8001cc88 <tickslock>
    release(&wait_lock);
    80002354:	00013b17          	auipc	s6,0x13
    80002358:	cecb0b13          	addi	s6,s6,-788 # 80015040 <wait_lock>
    8000235c:	a845                	j	8000240c <kwait+0xee>
          pid = pp->pid;
    8000235e:	0644a983          	lw	s3,100(s1)
          if (addr != 0 &&
    80002362:	000b8e63          	beqz	s7,8000237e <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    80002366:	4711                	li	a4,4
    80002368:	06048693          	addi	a3,s1,96
    8000236c:	865e                	mv	a2,s7
    8000236e:	07893583          	ld	a1,120(s2)
    80002372:	08093503          	ld	a0,128(s2)
    80002376:	ae0ff0ef          	jal	80001656 <copyout>
          if (addr != 0 &&
    8000237a:	02054c63          	bltz	a0,800023b2 <kwait+0x94>
          pp->parent = 0;
    8000237e:	0604b423          	sd	zero,104(s1)
          freeproc(pp);
    80002382:	8526                	mv	a0,s1
    80002384:	851ff0ef          	jal	80001bd4 <freeproc>
          release(&pp->lock);
    80002388:	8526                	mv	a0,s1
    8000238a:	9cbfe0ef          	jal	80000d54 <release>
          release(&wait_lock);
    8000238e:	00013517          	auipc	a0,0x13
    80002392:	cb250513          	addi	a0,a0,-846 # 80015040 <wait_lock>
    80002396:	9bffe0ef          	jal	80000d54 <release>
}
    8000239a:	854e                	mv	a0,s3
    8000239c:	60a6                	ld	ra,72(sp)
    8000239e:	6406                	ld	s0,64(sp)
    800023a0:	74e2                	ld	s1,56(sp)
    800023a2:	7942                	ld	s2,48(sp)
    800023a4:	79a2                	ld	s3,40(sp)
    800023a6:	7a02                	ld	s4,32(sp)
    800023a8:	6ae2                	ld	s5,24(sp)
    800023aa:	6b42                	ld	s6,16(sp)
    800023ac:	6ba2                	ld	s7,8(sp)
    800023ae:	6161                	addi	sp,sp,80
    800023b0:	8082                	ret
            release(&pp->lock);
    800023b2:	8526                	mv	a0,s1
    800023b4:	9a1fe0ef          	jal	80000d54 <release>
            release(&wait_lock);
    800023b8:	00013517          	auipc	a0,0x13
    800023bc:	c8850513          	addi	a0,a0,-888 # 80015040 <wait_lock>
    800023c0:	995fe0ef          	jal	80000d54 <release>
            return -1;
    800023c4:	59fd                	li	s3,-1
    800023c6:	bfd1                	j	8000239a <kwait+0x7c>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800023c8:	1e048493          	addi	s1,s1,480
    800023cc:	03348063          	beq	s1,s3,800023ec <kwait+0xce>
      if (pp->parent == p) {
    800023d0:	74bc                	ld	a5,104(s1)
    800023d2:	ff279be3          	bne	a5,s2,800023c8 <kwait+0xaa>
        acquire(&pp->lock);
    800023d6:	8526                	mv	a0,s1
    800023d8:	8b1fe0ef          	jal	80000c88 <acquire>
        if (pp->state == ZOMBIE) {
    800023dc:	44bc                	lw	a5,72(s1)
    800023de:	f94780e3          	beq	a5,s4,8000235e <kwait+0x40>
        release(&pp->lock);
    800023e2:	8526                	mv	a0,s1
    800023e4:	971fe0ef          	jal	80000d54 <release>
        havekids = 1;
    800023e8:	8756                	mv	a4,s5
    800023ea:	bff9                	j	800023c8 <kwait+0xaa>
    if (!havekids || killed(p)) {
    800023ec:	c715                	beqz	a4,80002418 <kwait+0xfa>
    800023ee:	854a                	mv	a0,s2
    800023f0:	f05ff0ef          	jal	800022f4 <killed>
    800023f4:	e115                	bnez	a0,80002418 <kwait+0xfa>
    sleep_prepare(p); //DOC: wait-sleep
    800023f6:	854a                	mv	a0,s2
    800023f8:	c83ff0ef          	jal	8000207a <sleep_prepare>
    release(&wait_lock);
    800023fc:	855a                	mv	a0,s6
    800023fe:	957fe0ef          	jal	80000d54 <release>
    sleep();
    80002402:	cb5ff0ef          	jal	800020b6 <sleep>
    acquire(&wait_lock);
    80002406:	855a                	mv	a0,s6
    80002408:	881fe0ef          	jal	80000c88 <acquire>
    havekids = 0;
    8000240c:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000240e:	00013497          	auipc	s1,0x13
    80002412:	07a48493          	addi	s1,s1,122 # 80015488 <proc>
    80002416:	bf6d                	j	800023d0 <kwait+0xb2>
      release(&wait_lock);
    80002418:	00013517          	auipc	a0,0x13
    8000241c:	c2850513          	addi	a0,a0,-984 # 80015040 <wait_lock>
    80002420:	935fe0ef          	jal	80000d54 <release>
      return -1;
    80002424:	59fd                	li	s3,-1
    80002426:	bf95                	j	8000239a <kwait+0x7c>

0000000080002428 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002428:	7179                	addi	sp,sp,-48
    8000242a:	f406                	sd	ra,40(sp)
    8000242c:	f022                	sd	s0,32(sp)
    8000242e:	ec26                	sd	s1,24(sp)
    80002430:	e84a                	sd	s2,16(sp)
    80002432:	e44e                	sd	s3,8(sp)
    80002434:	e052                	sd	s4,0(sp)
    80002436:	1800                	addi	s0,sp,48
    80002438:	84aa                	mv	s1,a0
    8000243a:	8a2e                	mv	s4,a1
    8000243c:	89b2                	mv	s3,a2
    8000243e:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80002440:	dc4ff0ef          	jal	80001a04 <myproc>
  if (user_dst) {
    80002444:	c085                	beqz	s1,80002464 <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    80002446:	874a                	mv	a4,s2
    80002448:	86ce                	mv	a3,s3
    8000244a:	8652                	mv	a2,s4
    8000244c:	7d2c                	ld	a1,120(a0)
    8000244e:	6148                	ld	a0,128(a0)
    80002450:	a06ff0ef          	jal	80001656 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002454:	70a2                	ld	ra,40(sp)
    80002456:	7402                	ld	s0,32(sp)
    80002458:	64e2                	ld	s1,24(sp)
    8000245a:	6942                	ld	s2,16(sp)
    8000245c:	69a2                	ld	s3,8(sp)
    8000245e:	6a02                	ld	s4,0(sp)
    80002460:	6145                	addi	sp,sp,48
    80002462:	8082                	ret
    memmove((char *)dst, src, len);
    80002464:	0009061b          	sext.w	a2,s2
    80002468:	85ce                	mv	a1,s3
    8000246a:	8552                	mv	a0,s4
    8000246c:	991fe0ef          	jal	80000dfc <memmove>
    return 0;
    80002470:	8526                	mv	a0,s1
    80002472:	b7cd                	j	80002454 <either_copyout+0x2c>

0000000080002474 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002474:	7179                	addi	sp,sp,-48
    80002476:	f406                	sd	ra,40(sp)
    80002478:	f022                	sd	s0,32(sp)
    8000247a:	ec26                	sd	s1,24(sp)
    8000247c:	e84a                	sd	s2,16(sp)
    8000247e:	e44e                	sd	s3,8(sp)
    80002480:	e052                	sd	s4,0(sp)
    80002482:	1800                	addi	s0,sp,48
    80002484:	8a2a                	mv	s4,a0
    80002486:	84ae                	mv	s1,a1
    80002488:	89b2                	mv	s3,a2
    8000248a:	8936                	mv	s2,a3
  struct proc *p = myproc();
    8000248c:	d78ff0ef          	jal	80001a04 <myproc>
  if (user_src) {
    80002490:	c085                	beqz	s1,800024b0 <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    80002492:	874a                	mv	a4,s2
    80002494:	86ce                	mv	a3,s3
    80002496:	8652                	mv	a2,s4
    80002498:	7d2c                	ld	a1,120(a0)
    8000249a:	6148                	ld	a0,128(a0)
    8000249c:	a80ff0ef          	jal	8000171c <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    800024a0:	70a2                	ld	ra,40(sp)
    800024a2:	7402                	ld	s0,32(sp)
    800024a4:	64e2                	ld	s1,24(sp)
    800024a6:	6942                	ld	s2,16(sp)
    800024a8:	69a2                	ld	s3,8(sp)
    800024aa:	6a02                	ld	s4,0(sp)
    800024ac:	6145                	addi	sp,sp,48
    800024ae:	8082                	ret
    memmove(dst, (char *)src, len);
    800024b0:	0009061b          	sext.w	a2,s2
    800024b4:	85ce                	mv	a1,s3
    800024b6:	8552                	mv	a0,s4
    800024b8:	945fe0ef          	jal	80000dfc <memmove>
    return 0;
    800024bc:	8526                	mv	a0,s1
    800024be:	b7cd                	j	800024a0 <either_copyin+0x2c>

00000000800024c0 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800024c0:	715d                	addi	sp,sp,-80
    800024c2:	e486                	sd	ra,72(sp)
    800024c4:	e0a2                	sd	s0,64(sp)
    800024c6:	fc26                	sd	s1,56(sp)
    800024c8:	f84a                	sd	s2,48(sp)
    800024ca:	f44e                	sd	s3,40(sp)
    800024cc:	f052                	sd	s4,32(sp)
    800024ce:	ec56                	sd	s5,24(sp)
    800024d0:	e85a                	sd	s6,16(sp)
    800024d2:	e45e                	sd	s7,8(sp)
    800024d4:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    800024d6:	00007517          	auipc	a0,0x7
    800024da:	ba250513          	addi	a0,a0,-1118 # 80009078 <etext+0x78>
    800024de:	84efe0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    800024e2:	00013497          	auipc	s1,0x13
    800024e6:	12e48493          	addi	s1,s1,302 # 80015610 <proc+0x188>
    800024ea:	0001b917          	auipc	s2,0x1b
    800024ee:	92690913          	addi	s2,s2,-1754 # 8001ce10 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800024f2:	4b19                	li	s6,6
      state = states[p->state];
    else
      state = "???";
    800024f4:	00007997          	auipc	s3,0x7
    800024f8:	d2c98993          	addi	s3,s3,-724 # 80009220 <etext+0x220>
    printk("%d %s %s", p->pid, state, p->name);
    800024fc:	00007a97          	auipc	s5,0x7
    80002500:	d2ca8a93          	addi	s5,s5,-724 # 80009228 <etext+0x228>
    printk("\n");
    80002504:	00007a17          	auipc	s4,0x7
    80002508:	b74a0a13          	addi	s4,s4,-1164 # 80009078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000250c:	00007b97          	auipc	s7,0x7
    80002510:	2a4b8b93          	addi	s7,s7,676 # 800097b0 <states.0>
    80002514:	a829                	j	8000252e <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002516:	edc6a583          	lw	a1,-292(a3)
    8000251a:	8556                	mv	a0,s5
    8000251c:	810fe0ef          	jal	8000052c <printk>
    printk("\n");
    80002520:	8552                	mv	a0,s4
    80002522:	80afe0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002526:	1e048493          	addi	s1,s1,480
    8000252a:	03248263          	beq	s1,s2,8000254e <procdump+0x8e>
    if (p->state == UNUSED)
    8000252e:	86a6                	mv	a3,s1
    80002530:	ec04a783          	lw	a5,-320(s1)
    80002534:	dbed                	beqz	a5,80002526 <procdump+0x66>
      state = "???";
    80002536:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002538:	fcfb6fe3          	bltu	s6,a5,80002516 <procdump+0x56>
    8000253c:	02079713          	slli	a4,a5,0x20
    80002540:	01d75793          	srli	a5,a4,0x1d
    80002544:	97de                	add	a5,a5,s7
    80002546:	6390                	ld	a2,0(a5)
    80002548:	f679                	bnez	a2,80002516 <procdump+0x56>
      state = "???";
    8000254a:	864e                	mv	a2,s3
    8000254c:	b7e9                	j	80002516 <procdump+0x56>
  }
}
    8000254e:	60a6                	ld	ra,72(sp)
    80002550:	6406                	ld	s0,64(sp)
    80002552:	74e2                	ld	s1,56(sp)
    80002554:	7942                	ld	s2,48(sp)
    80002556:	79a2                	ld	s3,40(sp)
    80002558:	7a02                	ld	s4,32(sp)
    8000255a:	6ae2                	ld	s5,24(sp)
    8000255c:	6b42                	ld	s6,16(sp)
    8000255e:	6ba2                	ld	s7,8(sp)
    80002560:	6161                	addi	sp,sp,80
    80002562:	8082                	ret

0000000080002564 <kpause_proc>:

/* MODULE 1: Process Pause/Resume */
int
kpause_proc(int pid)
{
    80002564:	7139                	addi	sp,sp,-64
    80002566:	fc06                	sd	ra,56(sp)
    80002568:	f822                	sd	s0,48(sp)
    8000256a:	ec4e                	sd	s3,24(sp)
    8000256c:	0080                	addi	s0,sp,64
  struct proc *p;

  if (pid <= 1)
    8000256e:	4785                	li	a5,1
    80002570:	12a7d463          	bge	a5,a0,80002698 <kpause_proc+0x134>
    80002574:	f426                	sd	s1,40(sp)
    80002576:	f04a                	sd	s2,32(sp)
    80002578:	892a                	mv	s2,a0
    return -1; // Cannot pause initproc (PID 1) or invalid PID

  for (p = proc; p < &proc[NPROC]; p++) {
    8000257a:	00013497          	auipc	s1,0x13
    8000257e:	f0e48493          	addi	s1,s1,-242 # 80015488 <proc>
    80002582:	0001a997          	auipc	s3,0x1a
    80002586:	70698993          	addi	s3,s3,1798 # 8001cc88 <tickslock>
    acquire(&p->lock);
    8000258a:	8526                	mv	a0,s1
    8000258c:	efcfe0ef          	jal	80000c88 <acquire>
    if (p->pid == pid) {
    80002590:	50fc                	lw	a5,100(s1)
    80002592:	01278d63          	beq	a5,s2,800025ac <kpause_proc+0x48>
          release(&p->lock);
          yield();
        }
      }
    }
    release(&p->lock);
    80002596:	8526                	mv	a0,s1
    80002598:	fbcfe0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000259c:	1e048493          	addi	s1,s1,480
    800025a0:	ff3495e3          	bne	s1,s3,8000258a <kpause_proc+0x26>
  }
  return -1;
    800025a4:	59fd                	li	s3,-1
    800025a6:	74a2                	ld	s1,40(sp)
    800025a8:	7902                	ld	s2,32(sp)
    800025aa:	a86d                	j	80002664 <kpause_proc+0x100>
      if (p->state != RUNNABLE && p->state != RUNNING && p->state != SLEEPING) {
    800025ac:	44bc                	lw	a5,72(s1)
    800025ae:	37f9                	addiw	a5,a5,-2
    800025b0:	4709                	li	a4,2
    800025b2:	06f76063          	bltu	a4,a5,80002612 <kpause_proc+0xae>
      if (p->paused || p->state == PAUSED) {
    800025b6:	05c4a983          	lw	s3,92(s1)
    800025ba:	06099363          	bnez	s3,80002620 <kpause_proc+0xbc>
      p->paused = 1;
    800025be:	4785                	li	a5,1
    800025c0:	ccfc                	sw	a5,92(s1)
      if (p == myproc()) {
    800025c2:	c42ff0ef          	jal	80001a04 <myproc>
    800025c6:	06950463          	beq	a0,s1,8000262e <kpause_proc+0xca>
      } else if (p->state == RUNNABLE) {
    800025ca:	44b8                	lw	a4,72(s1)
    800025cc:	478d                	li	a5,3
    800025ce:	06f70a63          	beq	a4,a5,80002642 <kpause_proc+0xde>
    800025d2:	e852                	sd	s4,16(sp)
    800025d4:	e456                	sd	s5,8(sp)
    800025d6:	e05a                	sd	s6,0(sp)
        release(&p->lock);
    800025d8:	8526                	mv	a0,s1
    800025da:	f7afe0ef          	jal	80000d54 <release>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    800025de:	4a15                	li	s4,5
          if (p->state == PAUSED) {
    800025e0:	4a99                	li	s5,6
          if (p->state == RUNNABLE) {
    800025e2:	4b0d                	li	s6,3
          acquire(&p->lock);
    800025e4:	8526                	mv	a0,s1
    800025e6:	ea2fe0ef          	jal	80000c88 <acquire>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    800025ea:	50fc                	lw	a5,100(s1)
    800025ec:	07279363          	bne	a5,s2,80002652 <kpause_proc+0xee>
    800025f0:	44bc                	lw	a5,72(s1)
    800025f2:	07478063          	beq	a5,s4,80002652 <kpause_proc+0xee>
    800025f6:	0584a983          	lw	s3,88(s1)
    800025fa:	04099c63          	bnez	s3,80002652 <kpause_proc+0xee>
          if (p->state == PAUSED) {
    800025fe:	07578963          	beq	a5,s5,80002670 <kpause_proc+0x10c>
          if (p->state == RUNNABLE) {
    80002602:	09678063          	beq	a5,s6,80002682 <kpause_proc+0x11e>
          release(&p->lock);
    80002606:	8526                	mv	a0,s1
    80002608:	f4cfe0ef          	jal	80000d54 <release>
          yield();
    8000260c:	a11ff0ef          	jal	8000201c <yield>
          acquire(&p->lock);
    80002610:	bfd1                	j	800025e4 <kpause_proc+0x80>
        release(&p->lock);
    80002612:	8526                	mv	a0,s1
    80002614:	f40fe0ef          	jal	80000d54 <release>
        return -1; // Cannot pause if not in an active state (e.g. ZOMBIE or UNUSED)
    80002618:	59fd                	li	s3,-1
    8000261a:	74a2                	ld	s1,40(sp)
    8000261c:	7902                	ld	s2,32(sp)
    8000261e:	a099                	j	80002664 <kpause_proc+0x100>
        release(&p->lock);
    80002620:	8526                	mv	a0,s1
    80002622:	f32fe0ef          	jal	80000d54 <release>
        return -1; // Process is already paused or pause requested
    80002626:	59fd                	li	s3,-1
    80002628:	74a2                	ld	s1,40(sp)
    8000262a:	7902                	ld	s2,32(sp)
    8000262c:	a825                	j	80002664 <kpause_proc+0x100>
        p->state = PAUSED;
    8000262e:	4799                	li	a5,6
    80002630:	c4bc                	sw	a5,72(s1)
        sched();
    80002632:	92fff0ef          	jal	80001f60 <sched>
        release(&p->lock);
    80002636:	8526                	mv	a0,s1
    80002638:	f1cfe0ef          	jal	80000d54 <release>
        return 0;
    8000263c:	74a2                	ld	s1,40(sp)
    8000263e:	7902                	ld	s2,32(sp)
    80002640:	a015                	j	80002664 <kpause_proc+0x100>
        p->state = PAUSED;
    80002642:	4799                	li	a5,6
    80002644:	c4bc                	sw	a5,72(s1)
        release(&p->lock);
    80002646:	8526                	mv	a0,s1
    80002648:	f0cfe0ef          	jal	80000d54 <release>
        return 0;
    8000264c:	74a2                	ld	s1,40(sp)
    8000264e:	7902                	ld	s2,32(sp)
    80002650:	a811                	j	80002664 <kpause_proc+0x100>
            release(&p->lock);
    80002652:	8526                	mv	a0,s1
    80002654:	f00fe0ef          	jal	80000d54 <release>
            return -1;
    80002658:	59fd                	li	s3,-1
    8000265a:	74a2                	ld	s1,40(sp)
    8000265c:	7902                	ld	s2,32(sp)
    8000265e:	6a42                	ld	s4,16(sp)
    80002660:	6aa2                	ld	s5,8(sp)
    80002662:	6b02                	ld	s6,0(sp)
}
    80002664:	854e                	mv	a0,s3
    80002666:	70e2                	ld	ra,56(sp)
    80002668:	7442                	ld	s0,48(sp)
    8000266a:	69e2                	ld	s3,24(sp)
    8000266c:	6121                	addi	sp,sp,64
    8000266e:	8082                	ret
            release(&p->lock);
    80002670:	8526                	mv	a0,s1
    80002672:	ee2fe0ef          	jal	80000d54 <release>
            return 0;
    80002676:	74a2                	ld	s1,40(sp)
    80002678:	7902                	ld	s2,32(sp)
    8000267a:	6a42                	ld	s4,16(sp)
    8000267c:	6aa2                	ld	s5,8(sp)
    8000267e:	6b02                	ld	s6,0(sp)
    80002680:	b7d5                	j	80002664 <kpause_proc+0x100>
            p->state = PAUSED;
    80002682:	4799                	li	a5,6
    80002684:	c4bc                	sw	a5,72(s1)
            release(&p->lock);
    80002686:	8526                	mv	a0,s1
    80002688:	eccfe0ef          	jal	80000d54 <release>
            return 0;
    8000268c:	74a2                	ld	s1,40(sp)
    8000268e:	7902                	ld	s2,32(sp)
    80002690:	6a42                	ld	s4,16(sp)
    80002692:	6aa2                	ld	s5,8(sp)
    80002694:	6b02                	ld	s6,0(sp)
    80002696:	b7f9                	j	80002664 <kpause_proc+0x100>
    return -1; // Cannot pause initproc (PID 1) or invalid PID
    80002698:	59fd                	li	s3,-1
    8000269a:	b7e9                	j	80002664 <kpause_proc+0x100>

000000008000269c <kresume_proc>:
int
kresume_proc(int pid)
{
  struct proc *p;

  if (pid <= 0)
    8000269c:	06a05963          	blez	a0,8000270e <kresume_proc+0x72>
{
    800026a0:	7179                	addi	sp,sp,-48
    800026a2:	f406                	sd	ra,40(sp)
    800026a4:	f022                	sd	s0,32(sp)
    800026a6:	ec26                	sd	s1,24(sp)
    800026a8:	e84a                	sd	s2,16(sp)
    800026aa:	e44e                	sd	s3,8(sp)
    800026ac:	1800                	addi	s0,sp,48
    800026ae:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    800026b0:	00013497          	auipc	s1,0x13
    800026b4:	dd848493          	addi	s1,s1,-552 # 80015488 <proc>
    800026b8:	0001a997          	auipc	s3,0x1a
    800026bc:	5d098993          	addi	s3,s3,1488 # 8001cc88 <tickslock>
    acquire(&p->lock);
    800026c0:	8526                	mv	a0,s1
    800026c2:	dc6fe0ef          	jal	80000c88 <acquire>
    if (p->pid == pid) {
    800026c6:	50fc                	lw	a5,100(s1)
    800026c8:	01278b63          	beq	a5,s2,800026de <kresume_proc+0x42>
      p->paused = 0;
      p->state = RUNNABLE;
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800026cc:	8526                	mv	a0,s1
    800026ce:	e86fe0ef          	jal	80000d54 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800026d2:	1e048493          	addi	s1,s1,480
    800026d6:	ff3495e3          	bne	s1,s3,800026c0 <kresume_proc+0x24>
  }
  return -1;
    800026da:	557d                	li	a0,-1
    800026dc:	a829                	j	800026f6 <kresume_proc+0x5a>
      if (p->state != PAUSED) {
    800026de:	44b8                	lw	a4,72(s1)
    800026e0:	4799                	li	a5,6
    800026e2:	02f71163          	bne	a4,a5,80002704 <kresume_proc+0x68>
      p->paused = 0;
    800026e6:	0404ae23          	sw	zero,92(s1)
      p->state = RUNNABLE;
    800026ea:	478d                	li	a5,3
    800026ec:	c4bc                	sw	a5,72(s1)
      release(&p->lock);
    800026ee:	8526                	mv	a0,s1
    800026f0:	e64fe0ef          	jal	80000d54 <release>
      return 0;
    800026f4:	4501                	li	a0,0
}
    800026f6:	70a2                	ld	ra,40(sp)
    800026f8:	7402                	ld	s0,32(sp)
    800026fa:	64e2                	ld	s1,24(sp)
    800026fc:	6942                	ld	s2,16(sp)
    800026fe:	69a2                	ld	s3,8(sp)
    80002700:	6145                	addi	sp,sp,48
    80002702:	8082                	ret
        release(&p->lock);
    80002704:	8526                	mv	a0,s1
    80002706:	e4efe0ef          	jal	80000d54 <release>
        return -1; // Process is not in PAUSED state
    8000270a:	557d                	li	a0,-1
    8000270c:	b7ed                	j	800026f6 <kresume_proc+0x5a>
    return -1;
    8000270e:	557d                	li	a0,-1
}
    80002710:	8082                	ret

0000000080002712 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002712:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002716:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    8000271a:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    8000271c:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    8000271e:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002722:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002726:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    8000272a:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    8000272e:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80002732:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002736:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    8000273a:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    8000273e:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80002742:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002746:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    8000274a:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    8000274e:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80002750:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80002752:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002756:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    8000275a:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    8000275e:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80002762:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002766:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    8000276a:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    8000276e:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80002772:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002776:	0685bd83          	ld	s11,104(a1)
        
        ret
    8000277a:	8082                	ret

000000008000277c <trapinit>:

extern int devintr();

void
trapinit(void)
{
    8000277c:	1141                	addi	sp,sp,-16
    8000277e:	e406                	sd	ra,8(sp)
    80002780:	e022                	sd	s0,0(sp)
    80002782:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002784:	00007597          	auipc	a1,0x7
    80002788:	aec58593          	addi	a1,a1,-1300 # 80009270 <etext+0x270>
    8000278c:	0001a517          	auipc	a0,0x1a
    80002790:	4fc50513          	addi	a0,a0,1276 # 8001cc88 <tickslock>
    80002794:	c36fe0ef          	jal	80000bca <initlock>
}
    80002798:	60a2                	ld	ra,8(sp)
    8000279a:	6402                	ld	s0,0(sp)
    8000279c:	0141                	addi	sp,sp,16
    8000279e:	8082                	ret

00000000800027a0 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    800027a0:	1141                	addi	sp,sp,-16
    800027a2:	e406                	sd	ra,8(sp)
    800027a4:	e022                	sd	s0,0(sp)
    800027a6:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    800027a8:	00003797          	auipc	a5,0x3
    800027ac:	79878793          	addi	a5,a5,1944 # 80005f40 <kernelvec>
    800027b0:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800027b4:	60a2                	ld	ra,8(sp)
    800027b6:	6402                	ld	s0,0(sp)
    800027b8:	0141                	addi	sp,sp,16
    800027ba:	8082                	ret

00000000800027bc <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    800027bc:	1141                	addi	sp,sp,-16
    800027be:	e406                	sd	ra,8(sp)
    800027c0:	e022                	sd	s0,0(sp)
    800027c2:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    800027c4:	a40ff0ef          	jal	80001a04 <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    800027c8:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    800027cc:	04000737          	lui	a4,0x4000
    800027d0:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800027d2:	0732                	slli	a4,a4,0xc
    800027d4:	00006797          	auipc	a5,0x6
    800027d8:	82c78793          	addi	a5,a5,-2004 # 80008000 <_trampoline>
    800027dc:	00006697          	auipc	a3,0x6
    800027e0:	82468693          	addi	a3,a3,-2012 # 80008000 <_trampoline>
    800027e4:	8f95                	sub	a5,a5,a3
    800027e6:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    800027e8:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800027ec:	655c                	ld	a5,136(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    800027ee:	18002773          	csrr	a4,satp
    800027f2:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800027f4:	6558                	ld	a4,136(a0)
    800027f6:	793c                	ld	a5,112(a0)
    800027f8:	6685                	lui	a3,0x1
    800027fa:	97b6                	add	a5,a5,a3
    800027fc:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800027fe:	655c                	ld	a5,136(a0)
    80002800:	00000717          	auipc	a4,0x0
    80002804:	0fc70713          	addi	a4,a4,252 # 800028fc <usertrap>
    80002808:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    8000280a:	655c                	ld	a5,136(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    8000280c:	8712                	mv	a4,tp
    8000280e:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002810:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002814:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002818:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    8000281c:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002820:	655c                	ld	a5,136(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002822:	6f9c                	ld	a5,24(a5)
    80002824:	14179073          	csrw	sepc,a5
}
    80002828:	60a2                	ld	ra,8(sp)
    8000282a:	6402                	ld	s0,0(sp)
    8000282c:	0141                	addi	sp,sp,16
    8000282e:	8082                	ret

0000000080002830 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002830:	1141                	addi	sp,sp,-16
    80002832:	e406                	sd	ra,8(sp)
    80002834:	e022                	sd	s0,0(sp)
    80002836:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80002838:	998ff0ef          	jal	800019d0 <cpuid>
    8000283c:	cd11                	beqz	a0,80002858 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    8000283e:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    80002842:	000f4737          	lui	a4,0xf4
    80002846:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    8000284a:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    8000284c:	14d79073          	csrw	stimecmp,a5
}
    80002850:	60a2                	ld	ra,8(sp)
    80002852:	6402                	ld	s0,0(sp)
    80002854:	0141                	addi	sp,sp,16
    80002856:	8082                	ret
    acquire(&tickslock);
    80002858:	0001a517          	auipc	a0,0x1a
    8000285c:	43050513          	addi	a0,a0,1072 # 8001cc88 <tickslock>
    80002860:	c28fe0ef          	jal	80000c88 <acquire>
    ticks++;
    80002864:	0000a717          	auipc	a4,0xa
    80002868:	5d470713          	addi	a4,a4,1492 # 8000ce38 <ticks>
    8000286c:	431c                	lw	a5,0(a4)
    8000286e:	2785                	addiw	a5,a5,1
    80002870:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    80002872:	853a                	mv	a0,a4
    80002874:	873ff0ef          	jal	800020e6 <wakeup>
    release(&tickslock);
    80002878:	0001a517          	auipc	a0,0x1a
    8000287c:	41050513          	addi	a0,a0,1040 # 8001cc88 <tickslock>
    80002880:	cd4fe0ef          	jal	80000d54 <release>
    80002884:	bf6d                	j	8000283e <clockintr+0xe>

0000000080002886 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002886:	1101                	addi	sp,sp,-32
    80002888:	ec06                	sd	ra,24(sp)
    8000288a:	e822                	sd	s0,16(sp)
    8000288c:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    8000288e:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    80002892:	57fd                	li	a5,-1
    80002894:	17fe                	slli	a5,a5,0x3f
    80002896:	07a5                	addi	a5,a5,9
    80002898:	00f70c63          	beq	a4,a5,800028b0 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    8000289c:	57fd                	li	a5,-1
    8000289e:	17fe                	slli	a5,a5,0x3f
    800028a0:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    800028a2:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    800028a4:	04f70863          	beq	a4,a5,800028f4 <devintr+0x6e>
  }
}
    800028a8:	60e2                	ld	ra,24(sp)
    800028aa:	6442                	ld	s0,16(sp)
    800028ac:	6105                	addi	sp,sp,32
    800028ae:	8082                	ret
    800028b0:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    800028b2:	73c030ef          	jal	80005fee <plic_claim>
    800028b6:	872a                	mv	a4,a0
    800028b8:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    800028ba:	47a9                	li	a5,10
    800028bc:	00f50963          	beq	a0,a5,800028ce <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    800028c0:	4785                	li	a5,1
    800028c2:	00f50963          	beq	a0,a5,800028d4 <devintr+0x4e>
    return 1;
    800028c6:	4505                	li	a0,1
    } else if (irq) {
    800028c8:	eb09                	bnez	a4,800028da <devintr+0x54>
    800028ca:	64a2                	ld	s1,8(sp)
    800028cc:	bff1                	j	800028a8 <devintr+0x22>
      uartintr();
    800028ce:	942fe0ef          	jal	80000a10 <uartintr>
    if (irq)
    800028d2:	a819                	j	800028e8 <devintr+0x62>
      virtio_disk_intr();
    800028d4:	43f030ef          	jal	80006512 <virtio_disk_intr>
    if (irq)
    800028d8:	a801                	j	800028e8 <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    800028da:	85ba                	mv	a1,a4
    800028dc:	00007517          	auipc	a0,0x7
    800028e0:	99c50513          	addi	a0,a0,-1636 # 80009278 <etext+0x278>
    800028e4:	c49fd0ef          	jal	8000052c <printk>
      plic_complete(irq);
    800028e8:	8526                	mv	a0,s1
    800028ea:	726030ef          	jal	80006010 <plic_complete>
    return 1;
    800028ee:	4505                	li	a0,1
    800028f0:	64a2                	ld	s1,8(sp)
    800028f2:	bf5d                	j	800028a8 <devintr+0x22>
    clockintr();
    800028f4:	f3dff0ef          	jal	80002830 <clockintr>
    return 2;
    800028f8:	4509                	li	a0,2
    800028fa:	b77d                	j	800028a8 <devintr+0x22>

00000000800028fc <usertrap>:
{
    800028fc:	1101                	addi	sp,sp,-32
    800028fe:	ec06                	sd	ra,24(sp)
    80002900:	e822                	sd	s0,16(sp)
    80002902:	e426                	sd	s1,8(sp)
    80002904:	e04a                	sd	s2,0(sp)
    80002906:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002908:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    8000290c:	1007f793          	andi	a5,a5,256
    80002910:	eba5                	bnez	a5,80002980 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002912:	00003797          	auipc	a5,0x3
    80002916:	62e78793          	addi	a5,a5,1582 # 80005f40 <kernelvec>
    8000291a:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    8000291e:	8e6ff0ef          	jal	80001a04 <myproc>
    80002922:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002924:	655c                	ld	a5,136(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002926:	14102773          	csrr	a4,sepc
    8000292a:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    8000292c:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    80002930:	47a1                	li	a5,8
    80002932:	04f70d63          	beq	a4,a5,8000298c <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    80002936:	f51ff0ef          	jal	80002886 <devintr>
    8000293a:	892a                	mv	s2,a0
    8000293c:	e525                	bnez	a0,800029a4 <usertrap+0xa8>
    8000293e:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002942:	47bd                	li	a5,15
    80002944:	08f70e63          	beq	a4,a5,800029e0 <usertrap+0xe4>
    80002948:	14202773          	csrr	a4,scause
    8000294c:	47b5                	li	a5,13
    8000294e:	08f70963          	beq	a4,a5,800029e0 <usertrap+0xe4>
    80002952:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80002956:	50f0                	lw	a2,100(s1)
    80002958:	00007517          	auipc	a0,0x7
    8000295c:	96050513          	addi	a0,a0,-1696 # 800092b8 <etext+0x2b8>
    80002960:	bcdfd0ef          	jal	8000052c <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002964:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002968:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    8000296c:	00007517          	auipc	a0,0x7
    80002970:	97c50513          	addi	a0,a0,-1668 # 800092e8 <etext+0x2e8>
    80002974:	bb9fd0ef          	jal	8000052c <printk>
    setkilled(p);
    80002978:	8526                	mv	a0,s1
    8000297a:	945ff0ef          	jal	800022be <setkilled>
    8000297e:	a01d                	j	800029a4 <usertrap+0xa8>
    panic("usertrap: not from user mode");
    80002980:	00007517          	auipc	a0,0x7
    80002984:	91850513          	addi	a0,a0,-1768 # 80009298 <etext+0x298>
    80002988:	ecffd0ef          	jal	80000856 <panic>
    if (killed(p))
    8000298c:	969ff0ef          	jal	800022f4 <killed>
    80002990:	e521                	bnez	a0,800029d8 <usertrap+0xdc>
    p->trapframe->epc += 4;
    80002992:	64d8                	ld	a4,136(s1)
    80002994:	6f1c                	ld	a5,24(a4)
    80002996:	0791                	addi	a5,a5,4
    80002998:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    8000299a:	10016073          	csrsi	sstatus,2
    syscall();
    8000299e:	256000ef          	jal	80002bf4 <syscall>
  int which_dev = 0;
    800029a2:	4901                	li	s2,0
  if (killed(p))
    800029a4:	8526                	mv	a0,s1
    800029a6:	94fff0ef          	jal	800022f4 <killed>
    800029aa:	e921                	bnez	a0,800029fa <usertrap+0xfe>
  if (p->paused)
    800029ac:	4cfc                	lw	a5,92(s1)
    800029ae:	ebb1                	bnez	a5,80002a02 <usertrap+0x106>
  else if (which_dev == 2)
    800029b0:	4789                	li	a5,2
    800029b2:	04f90b63          	beq	s2,a5,80002a08 <usertrap+0x10c>
  if (killed(p))
    800029b6:	8526                	mv	a0,s1
    800029b8:	93dff0ef          	jal	800022f4 <killed>
    800029bc:	e929                	bnez	a0,80002a0e <usertrap+0x112>
  prepare_return();
    800029be:	dffff0ef          	jal	800027bc <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800029c2:	60c8                	ld	a0,128(s1)
    800029c4:	8131                	srli	a0,a0,0xc
}
    800029c6:	57fd                	li	a5,-1
    800029c8:	17fe                	slli	a5,a5,0x3f
    800029ca:	8d5d                	or	a0,a0,a5
    800029cc:	60e2                	ld	ra,24(sp)
    800029ce:	6442                	ld	s0,16(sp)
    800029d0:	64a2                	ld	s1,8(sp)
    800029d2:	6902                	ld	s2,0(sp)
    800029d4:	6105                	addi	sp,sp,32
    800029d6:	8082                	ret
      kexit(-1);
    800029d8:	557d                	li	a0,-1
    800029da:	fc8ff0ef          	jal	800021a2 <kexit>
    800029de:	bf55                	j	80002992 <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    800029e0:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    800029e4:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    800029e8:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    800029ea:	0016b693          	seqz	a3,a3
    800029ee:	7cac                	ld	a1,120(s1)
    800029f0:	60c8                	ld	a0,128(s1)
    800029f2:	be9fe0ef          	jal	800015da <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800029f6:	f55d                	bnez	a0,800029a4 <usertrap+0xa8>
    800029f8:	bfa9                	j	80002952 <usertrap+0x56>
    kexit(-1);
    800029fa:	557d                	li	a0,-1
    800029fc:	fa6ff0ef          	jal	800021a2 <kexit>
    80002a00:	b775                	j	800029ac <usertrap+0xb0>
    pause_yield();
    80002a02:	e46ff0ef          	jal	80002048 <pause_yield>
    80002a06:	bf45                	j	800029b6 <usertrap+0xba>
    yield();
    80002a08:	e14ff0ef          	jal	8000201c <yield>
    80002a0c:	b76d                	j	800029b6 <usertrap+0xba>
    kexit(-1);
    80002a0e:	557d                	li	a0,-1
    80002a10:	f92ff0ef          	jal	800021a2 <kexit>
    80002a14:	b76d                	j	800029be <usertrap+0xc2>

0000000080002a16 <kerneltrap>:
{
    80002a16:	7179                	addi	sp,sp,-48
    80002a18:	f406                	sd	ra,40(sp)
    80002a1a:	f022                	sd	s0,32(sp)
    80002a1c:	ec26                	sd	s1,24(sp)
    80002a1e:	e84a                	sd	s2,16(sp)
    80002a20:	e44e                	sd	s3,8(sp)
    80002a22:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002a24:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002a28:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    80002a2c:	142027f3          	csrr	a5,scause
    80002a30:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    80002a32:	1004f793          	andi	a5,s1,256
    80002a36:	c795                	beqz	a5,80002a62 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002a38:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002a3c:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    80002a3e:	eb85                	bnez	a5,80002a6e <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    80002a40:	e47ff0ef          	jal	80002886 <devintr>
    80002a44:	c91d                	beqz	a0,80002a7a <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    80002a46:	4789                	li	a5,2
    80002a48:	04f50a63          	beq	a0,a5,80002a9c <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002a4c:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80002a50:	10049073          	csrw	sstatus,s1
}
    80002a54:	70a2                	ld	ra,40(sp)
    80002a56:	7402                	ld	s0,32(sp)
    80002a58:	64e2                	ld	s1,24(sp)
    80002a5a:	6942                	ld	s2,16(sp)
    80002a5c:	69a2                	ld	s3,8(sp)
    80002a5e:	6145                	addi	sp,sp,48
    80002a60:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002a62:	00007517          	auipc	a0,0x7
    80002a66:	8ae50513          	addi	a0,a0,-1874 # 80009310 <etext+0x310>
    80002a6a:	dedfd0ef          	jal	80000856 <panic>
    panic("kerneltrap: interrupts enabled");
    80002a6e:	00007517          	auipc	a0,0x7
    80002a72:	8ca50513          	addi	a0,a0,-1846 # 80009338 <etext+0x338>
    80002a76:	de1fd0ef          	jal	80000856 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002a7a:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002a7e:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80002a82:	85ce                	mv	a1,s3
    80002a84:	00007517          	auipc	a0,0x7
    80002a88:	8d450513          	addi	a0,a0,-1836 # 80009358 <etext+0x358>
    80002a8c:	aa1fd0ef          	jal	8000052c <printk>
    panic("kerneltrap");
    80002a90:	00007517          	auipc	a0,0x7
    80002a94:	8f050513          	addi	a0,a0,-1808 # 80009380 <etext+0x380>
    80002a98:	dbffd0ef          	jal	80000856 <panic>
  if (which_dev == 2 && myproc() != 0)
    80002a9c:	f69fe0ef          	jal	80001a04 <myproc>
    80002aa0:	d555                	beqz	a0,80002a4c <kerneltrap+0x36>
    yield();
    80002aa2:	d7aff0ef          	jal	8000201c <yield>
    80002aa6:	b75d                	j	80002a4c <kerneltrap+0x36>

0000000080002aa8 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002aa8:	1101                	addi	sp,sp,-32
    80002aaa:	ec06                	sd	ra,24(sp)
    80002aac:	e822                	sd	s0,16(sp)
    80002aae:	e426                	sd	s1,8(sp)
    80002ab0:	1000                	addi	s0,sp,32
    80002ab2:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002ab4:	f51fe0ef          	jal	80001a04 <myproc>
  switch (n) {
    80002ab8:	4795                	li	a5,5
    80002aba:	0497e163          	bltu	a5,s1,80002afc <argraw+0x54>
    80002abe:	048a                	slli	s1,s1,0x2
    80002ac0:	00007717          	auipc	a4,0x7
    80002ac4:	d2870713          	addi	a4,a4,-728 # 800097e8 <states.0+0x38>
    80002ac8:	94ba                	add	s1,s1,a4
    80002aca:	409c                	lw	a5,0(s1)
    80002acc:	97ba                	add	a5,a5,a4
    80002ace:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002ad0:	655c                	ld	a5,136(a0)
    80002ad2:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002ad4:	60e2                	ld	ra,24(sp)
    80002ad6:	6442                	ld	s0,16(sp)
    80002ad8:	64a2                	ld	s1,8(sp)
    80002ada:	6105                	addi	sp,sp,32
    80002adc:	8082                	ret
    return p->trapframe->a1;
    80002ade:	655c                	ld	a5,136(a0)
    80002ae0:	7fa8                	ld	a0,120(a5)
    80002ae2:	bfcd                	j	80002ad4 <argraw+0x2c>
    return p->trapframe->a2;
    80002ae4:	655c                	ld	a5,136(a0)
    80002ae6:	63c8                	ld	a0,128(a5)
    80002ae8:	b7f5                	j	80002ad4 <argraw+0x2c>
    return p->trapframe->a3;
    80002aea:	655c                	ld	a5,136(a0)
    80002aec:	67c8                	ld	a0,136(a5)
    80002aee:	b7dd                	j	80002ad4 <argraw+0x2c>
    return p->trapframe->a4;
    80002af0:	655c                	ld	a5,136(a0)
    80002af2:	6bc8                	ld	a0,144(a5)
    80002af4:	b7c5                	j	80002ad4 <argraw+0x2c>
    return p->trapframe->a5;
    80002af6:	655c                	ld	a5,136(a0)
    80002af8:	6fc8                	ld	a0,152(a5)
    80002afa:	bfe9                	j	80002ad4 <argraw+0x2c>
  panic("argraw");
    80002afc:	00007517          	auipc	a0,0x7
    80002b00:	89450513          	addi	a0,a0,-1900 # 80009390 <etext+0x390>
    80002b04:	d53fd0ef          	jal	80000856 <panic>

0000000080002b08 <fetchaddr>:
{
    80002b08:	1101                	addi	sp,sp,-32
    80002b0a:	ec06                	sd	ra,24(sp)
    80002b0c:	e822                	sd	s0,16(sp)
    80002b0e:	e426                	sd	s1,8(sp)
    80002b10:	e04a                	sd	s2,0(sp)
    80002b12:	1000                	addi	s0,sp,32
    80002b14:	84aa                	mv	s1,a0
    80002b16:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002b18:	eedfe0ef          	jal	80001a04 <myproc>
  if (addr >= p->sz ||
    80002b1c:	7d2c                	ld	a1,120(a0)
    80002b1e:	02b4f663          	bgeu	s1,a1,80002b4a <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002b22:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80002b26:	02f5e463          	bltu	a1,a5,80002b4e <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002b2a:	4721                	li	a4,8
    80002b2c:	86a6                	mv	a3,s1
    80002b2e:	864a                	mv	a2,s2
    80002b30:	6148                	ld	a0,128(a0)
    80002b32:	bebfe0ef          	jal	8000171c <copyin>
    80002b36:	00a03533          	snez	a0,a0
    80002b3a:	40a0053b          	negw	a0,a0
}
    80002b3e:	60e2                	ld	ra,24(sp)
    80002b40:	6442                	ld	s0,16(sp)
    80002b42:	64a2                	ld	s1,8(sp)
    80002b44:	6902                	ld	s2,0(sp)
    80002b46:	6105                	addi	sp,sp,32
    80002b48:	8082                	ret
    return -1;
    80002b4a:	557d                	li	a0,-1
    80002b4c:	bfcd                	j	80002b3e <fetchaddr+0x36>
    80002b4e:	557d                	li	a0,-1
    80002b50:	b7fd                	j	80002b3e <fetchaddr+0x36>

0000000080002b52 <fetchstr>:
{
    80002b52:	7179                	addi	sp,sp,-48
    80002b54:	f406                	sd	ra,40(sp)
    80002b56:	f022                	sd	s0,32(sp)
    80002b58:	ec26                	sd	s1,24(sp)
    80002b5a:	e84a                	sd	s2,16(sp)
    80002b5c:	e44e                	sd	s3,8(sp)
    80002b5e:	1800                	addi	s0,sp,48
    80002b60:	89aa                	mv	s3,a0
    80002b62:	84ae                	mv	s1,a1
    80002b64:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002b66:	e9ffe0ef          	jal	80001a04 <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80002b6a:	874a                	mv	a4,s2
    80002b6c:	86ce                	mv	a3,s3
    80002b6e:	8626                	mv	a2,s1
    80002b70:	7d2c                	ld	a1,120(a0)
    80002b72:	6148                	ld	a0,128(a0)
    80002b74:	c45fe0ef          	jal	800017b8 <copyinstr>
    80002b78:	00054c63          	bltz	a0,80002b90 <fetchstr+0x3e>
  return strlen(buf);
    80002b7c:	8526                	mv	a0,s1
    80002b7e:	ba8fe0ef          	jal	80000f26 <strlen>
}
    80002b82:	70a2                	ld	ra,40(sp)
    80002b84:	7402                	ld	s0,32(sp)
    80002b86:	64e2                	ld	s1,24(sp)
    80002b88:	6942                	ld	s2,16(sp)
    80002b8a:	69a2                	ld	s3,8(sp)
    80002b8c:	6145                	addi	sp,sp,48
    80002b8e:	8082                	ret
    return -1;
    80002b90:	557d                	li	a0,-1
    80002b92:	bfc5                	j	80002b82 <fetchstr+0x30>

0000000080002b94 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002b94:	1101                	addi	sp,sp,-32
    80002b96:	ec06                	sd	ra,24(sp)
    80002b98:	e822                	sd	s0,16(sp)
    80002b9a:	e426                	sd	s1,8(sp)
    80002b9c:	1000                	addi	s0,sp,32
    80002b9e:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002ba0:	f09ff0ef          	jal	80002aa8 <argraw>
    80002ba4:	c088                	sw	a0,0(s1)
}
    80002ba6:	60e2                	ld	ra,24(sp)
    80002ba8:	6442                	ld	s0,16(sp)
    80002baa:	64a2                	ld	s1,8(sp)
    80002bac:	6105                	addi	sp,sp,32
    80002bae:	8082                	ret

0000000080002bb0 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002bb0:	1101                	addi	sp,sp,-32
    80002bb2:	ec06                	sd	ra,24(sp)
    80002bb4:	e822                	sd	s0,16(sp)
    80002bb6:	e426                	sd	s1,8(sp)
    80002bb8:	1000                	addi	s0,sp,32
    80002bba:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002bbc:	eedff0ef          	jal	80002aa8 <argraw>
    80002bc0:	e088                	sd	a0,0(s1)
}
    80002bc2:	60e2                	ld	ra,24(sp)
    80002bc4:	6442                	ld	s0,16(sp)
    80002bc6:	64a2                	ld	s1,8(sp)
    80002bc8:	6105                	addi	sp,sp,32
    80002bca:	8082                	ret

0000000080002bcc <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002bcc:	1101                	addi	sp,sp,-32
    80002bce:	ec06                	sd	ra,24(sp)
    80002bd0:	e822                	sd	s0,16(sp)
    80002bd2:	e426                	sd	s1,8(sp)
    80002bd4:	e04a                	sd	s2,0(sp)
    80002bd6:	1000                	addi	s0,sp,32
    80002bd8:	892e                	mv	s2,a1
    80002bda:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002bdc:	ecdff0ef          	jal	80002aa8 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002be0:	8626                	mv	a2,s1
    80002be2:	85ca                	mv	a1,s2
    80002be4:	f6fff0ef          	jal	80002b52 <fetchstr>
}
    80002be8:	60e2                	ld	ra,24(sp)
    80002bea:	6442                	ld	s0,16(sp)
    80002bec:	64a2                	ld	s1,8(sp)
    80002bee:	6902                	ld	s2,0(sp)
    80002bf0:	6105                	addi	sp,sp,32
    80002bf2:	8082                	ret

0000000080002bf4 <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80002bf4:	1101                	addi	sp,sp,-32
    80002bf6:	ec06                	sd	ra,24(sp)
    80002bf8:	e822                	sd	s0,16(sp)
    80002bfa:	e426                	sd	s1,8(sp)
    80002bfc:	e04a                	sd	s2,0(sp)
    80002bfe:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002c00:	e05fe0ef          	jal	80001a04 <myproc>
    80002c04:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002c06:	08853903          	ld	s2,136(a0)
    80002c0a:	0a893783          	ld	a5,168(s2)
    80002c0e:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002c12:	37fd                	addiw	a5,a5,-1
    80002c14:	02200713          	li	a4,34
    80002c18:	00f76f63          	bltu	a4,a5,80002c36 <syscall+0x42>
    80002c1c:	00369713          	slli	a4,a3,0x3
    80002c20:	00007797          	auipc	a5,0x7
    80002c24:	be078793          	addi	a5,a5,-1056 # 80009800 <syscalls>
    80002c28:	97ba                	add	a5,a5,a4
    80002c2a:	639c                	ld	a5,0(a5)
    80002c2c:	c789                	beqz	a5,80002c36 <syscall+0x42>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002c2e:	9782                	jalr	a5
    80002c30:	06a93823          	sd	a0,112(s2)
    80002c34:	a829                	j	80002c4e <syscall+0x5a>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80002c36:	18848613          	addi	a2,s1,392
    80002c3a:	50ec                	lw	a1,100(s1)
    80002c3c:	00006517          	auipc	a0,0x6
    80002c40:	75c50513          	addi	a0,a0,1884 # 80009398 <etext+0x398>
    80002c44:	8e9fd0ef          	jal	8000052c <printk>
    p->trapframe->a0 = -1;
    80002c48:	64dc                	ld	a5,136(s1)
    80002c4a:	577d                	li	a4,-1
    80002c4c:	fbb8                	sd	a4,112(a5)
  }
}
    80002c4e:	60e2                	ld	ra,24(sp)
    80002c50:	6442                	ld	s0,16(sp)
    80002c52:	64a2                	ld	s1,8(sp)
    80002c54:	6902                	ld	s2,0(sp)
    80002c56:	6105                	addi	sp,sp,32
    80002c58:	8082                	ret

0000000080002c5a <sys_exit>:
#include "klog.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002c5a:	1101                	addi	sp,sp,-32
    80002c5c:	ec06                	sd	ra,24(sp)
    80002c5e:	e822                	sd	s0,16(sp)
    80002c60:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002c62:	fec40593          	addi	a1,s0,-20
    80002c66:	4501                	li	a0,0
    80002c68:	f2dff0ef          	jal	80002b94 <argint>
  kexit(n);
    80002c6c:	fec42503          	lw	a0,-20(s0)
    80002c70:	d32ff0ef          	jal	800021a2 <kexit>
  return 0; // not reached
}
    80002c74:	4501                	li	a0,0
    80002c76:	60e2                	ld	ra,24(sp)
    80002c78:	6442                	ld	s0,16(sp)
    80002c7a:	6105                	addi	sp,sp,32
    80002c7c:	8082                	ret

0000000080002c7e <sys_getpid>:

uint64
sys_getpid(void)
{
    80002c7e:	1141                	addi	sp,sp,-16
    80002c80:	e406                	sd	ra,8(sp)
    80002c82:	e022                	sd	s0,0(sp)
    80002c84:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002c86:	d7ffe0ef          	jal	80001a04 <myproc>
}
    80002c8a:	5168                	lw	a0,100(a0)
    80002c8c:	60a2                	ld	ra,8(sp)
    80002c8e:	6402                	ld	s0,0(sp)
    80002c90:	0141                	addi	sp,sp,16
    80002c92:	8082                	ret

0000000080002c94 <sys_fork>:

uint64
sys_fork(void)
{
    80002c94:	1141                	addi	sp,sp,-16
    80002c96:	e406                	sd	ra,8(sp)
    80002c98:	e022                	sd	s0,0(sp)
    80002c9a:	0800                	addi	s0,sp,16
  return kfork();
    80002c9c:	8faff0ef          	jal	80001d96 <kfork>
}
    80002ca0:	60a2                	ld	ra,8(sp)
    80002ca2:	6402                	ld	s0,0(sp)
    80002ca4:	0141                	addi	sp,sp,16
    80002ca6:	8082                	ret

0000000080002ca8 <sys_wait>:

uint64
sys_wait(void)
{
    80002ca8:	1101                	addi	sp,sp,-32
    80002caa:	ec06                	sd	ra,24(sp)
    80002cac:	e822                	sd	s0,16(sp)
    80002cae:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002cb0:	fe840593          	addi	a1,s0,-24
    80002cb4:	4501                	li	a0,0
    80002cb6:	efbff0ef          	jal	80002bb0 <argaddr>
  return kwait(p);
    80002cba:	fe843503          	ld	a0,-24(s0)
    80002cbe:	e60ff0ef          	jal	8000231e <kwait>
}
    80002cc2:	60e2                	ld	ra,24(sp)
    80002cc4:	6442                	ld	s0,16(sp)
    80002cc6:	6105                	addi	sp,sp,32
    80002cc8:	8082                	ret

0000000080002cca <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002cca:	7179                	addi	sp,sp,-48
    80002ccc:	f406                	sd	ra,40(sp)
    80002cce:	f022                	sd	s0,32(sp)
    80002cd0:	ec26                	sd	s1,24(sp)
    80002cd2:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002cd4:	fd840593          	addi	a1,s0,-40
    80002cd8:	4501                	li	a0,0
    80002cda:	ebbff0ef          	jal	80002b94 <argint>
  argint(1, &t);
    80002cde:	fdc40593          	addi	a1,s0,-36
    80002ce2:	4505                	li	a0,1
    80002ce4:	eb1ff0ef          	jal	80002b94 <argint>
  addr = myproc()->sz;
    80002ce8:	d1dfe0ef          	jal	80001a04 <myproc>
    80002cec:	7d24                	ld	s1,120(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002cee:	fdc42703          	lw	a4,-36(s0)
    80002cf2:	4785                	li	a5,1
    80002cf4:	02f70763          	beq	a4,a5,80002d22 <sys_sbrk+0x58>
    80002cf8:	fd842783          	lw	a5,-40(s0)
    80002cfc:	0207c363          	bltz	a5,80002d22 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002d00:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80002d02:	02000737          	lui	a4,0x2000
    80002d06:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002d08:	0736                	slli	a4,a4,0xd
    80002d0a:	02f76a63          	bltu	a4,a5,80002d3e <sys_sbrk+0x74>
    80002d0e:	0297e863          	bltu	a5,s1,80002d3e <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002d12:	cf3fe0ef          	jal	80001a04 <myproc>
    80002d16:	fd842703          	lw	a4,-40(s0)
    80002d1a:	7d3c                	ld	a5,120(a0)
    80002d1c:	97ba                	add	a5,a5,a4
    80002d1e:	fd3c                	sd	a5,120(a0)
    80002d20:	a039                	j	80002d2e <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80002d22:	fd842503          	lw	a0,-40(s0)
    80002d26:	80eff0ef          	jal	80001d34 <growproc>
    80002d2a:	00054863          	bltz	a0,80002d3a <sys_sbrk+0x70>
  }
  return addr;
}
    80002d2e:	8526                	mv	a0,s1
    80002d30:	70a2                	ld	ra,40(sp)
    80002d32:	7402                	ld	s0,32(sp)
    80002d34:	64e2                	ld	s1,24(sp)
    80002d36:	6145                	addi	sp,sp,48
    80002d38:	8082                	ret
      return -1;
    80002d3a:	54fd                	li	s1,-1
    80002d3c:	bfcd                	j	80002d2e <sys_sbrk+0x64>
      return -1;
    80002d3e:	54fd                	li	s1,-1
    80002d40:	b7fd                	j	80002d2e <sys_sbrk+0x64>

0000000080002d42 <sys_pause>:

uint64
sys_pause(void)
{
    80002d42:	7139                	addi	sp,sp,-64
    80002d44:	fc06                	sd	ra,56(sp)
    80002d46:	f822                	sd	s0,48(sp)
    80002d48:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002d4a:	fcc40593          	addi	a1,s0,-52
    80002d4e:	4501                	li	a0,0
    80002d50:	e45ff0ef          	jal	80002b94 <argint>
  if (n < 0)
    80002d54:	fcc42783          	lw	a5,-52(s0)
    80002d58:	0807c063          	bltz	a5,80002dd8 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002d5c:	0001a517          	auipc	a0,0x1a
    80002d60:	f2c50513          	addi	a0,a0,-212 # 8001cc88 <tickslock>
    80002d64:	f25fd0ef          	jal	80000c88 <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80002d68:	fcc42783          	lw	a5,-52(s0)
    80002d6c:	cbb9                	beqz	a5,80002dc2 <sys_pause+0x80>
    80002d6e:	f426                	sd	s1,40(sp)
    80002d70:	f04a                	sd	s2,32(sp)
    80002d72:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002d74:	0000a997          	auipc	s3,0xa
    80002d78:	0c49a983          	lw	s3,196(s3) # 8000ce38 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002d7c:	0000a917          	auipc	s2,0xa
    80002d80:	0bc90913          	addi	s2,s2,188 # 8000ce38 <ticks>
    release(&tickslock);
    80002d84:	0001a497          	auipc	s1,0x1a
    80002d88:	f0448493          	addi	s1,s1,-252 # 8001cc88 <tickslock>
    if (killed(myproc())) {
    80002d8c:	c79fe0ef          	jal	80001a04 <myproc>
    80002d90:	d64ff0ef          	jal	800022f4 <killed>
    80002d94:	e529                	bnez	a0,80002dde <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002d96:	854a                	mv	a0,s2
    80002d98:	ae2ff0ef          	jal	8000207a <sleep_prepare>
    release(&tickslock);
    80002d9c:	8526                	mv	a0,s1
    80002d9e:	fb7fd0ef          	jal	80000d54 <release>
    sleep();
    80002da2:	b14ff0ef          	jal	800020b6 <sleep>
    acquire(&tickslock);
    80002da6:	8526                	mv	a0,s1
    80002da8:	ee1fd0ef          	jal	80000c88 <acquire>
  while (ticks - ticks0 < n) {
    80002dac:	00092783          	lw	a5,0(s2)
    80002db0:	413787bb          	subw	a5,a5,s3
    80002db4:	fcc42703          	lw	a4,-52(s0)
    80002db8:	fce7eae3          	bltu	a5,a4,80002d8c <sys_pause+0x4a>
    80002dbc:	74a2                	ld	s1,40(sp)
    80002dbe:	7902                	ld	s2,32(sp)
    80002dc0:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002dc2:	0001a517          	auipc	a0,0x1a
    80002dc6:	ec650513          	addi	a0,a0,-314 # 8001cc88 <tickslock>
    80002dca:	f8bfd0ef          	jal	80000d54 <release>
  return 0;
    80002dce:	4501                	li	a0,0
}
    80002dd0:	70e2                	ld	ra,56(sp)
    80002dd2:	7442                	ld	s0,48(sp)
    80002dd4:	6121                	addi	sp,sp,64
    80002dd6:	8082                	ret
    n = 0;
    80002dd8:	fc042623          	sw	zero,-52(s0)
    80002ddc:	b741                	j	80002d5c <sys_pause+0x1a>
      release(&tickslock);
    80002dde:	0001a517          	auipc	a0,0x1a
    80002de2:	eaa50513          	addi	a0,a0,-342 # 8001cc88 <tickslock>
    80002de6:	f6ffd0ef          	jal	80000d54 <release>
      return -1;
    80002dea:	557d                	li	a0,-1
    80002dec:	74a2                	ld	s1,40(sp)
    80002dee:	7902                	ld	s2,32(sp)
    80002df0:	69e2                	ld	s3,24(sp)
    80002df2:	bff9                	j	80002dd0 <sys_pause+0x8e>

0000000080002df4 <sys_kill>:

uint64
sys_kill(void)
{
    80002df4:	1101                	addi	sp,sp,-32
    80002df6:	ec06                	sd	ra,24(sp)
    80002df8:	e822                	sd	s0,16(sp)
    80002dfa:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002dfc:	fec40593          	addi	a1,s0,-20
    80002e00:	4501                	li	a0,0
    80002e02:	d93ff0ef          	jal	80002b94 <argint>
  return kkill(pid);
    80002e06:	fec42503          	lw	a0,-20(s0)
    80002e0a:	c44ff0ef          	jal	8000224e <kkill>
}
    80002e0e:	60e2                	ld	ra,24(sp)
    80002e10:	6442                	ld	s0,16(sp)
    80002e12:	6105                	addi	sp,sp,32
    80002e14:	8082                	ret

0000000080002e16 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002e16:	1101                	addi	sp,sp,-32
    80002e18:	ec06                	sd	ra,24(sp)
    80002e1a:	e822                	sd	s0,16(sp)
    80002e1c:	e426                	sd	s1,8(sp)
    80002e1e:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002e20:	0001a517          	auipc	a0,0x1a
    80002e24:	e6850513          	addi	a0,a0,-408 # 8001cc88 <tickslock>
    80002e28:	e61fd0ef          	jal	80000c88 <acquire>
  xticks = ticks;
    80002e2c:	0000a797          	auipc	a5,0xa
    80002e30:	00c7a783          	lw	a5,12(a5) # 8000ce38 <ticks>
    80002e34:	84be                	mv	s1,a5
  release(&tickslock);
    80002e36:	0001a517          	auipc	a0,0x1a
    80002e3a:	e5250513          	addi	a0,a0,-430 # 8001cc88 <tickslock>
    80002e3e:	f17fd0ef          	jal	80000d54 <release>
  return xticks;
}
    80002e42:	02049513          	slli	a0,s1,0x20
    80002e46:	9101                	srli	a0,a0,0x20
    80002e48:	60e2                	ld	ra,24(sp)
    80002e4a:	6442                	ld	s0,16(sp)
    80002e4c:	64a2                	ld	s1,8(sp)
    80002e4e:	6105                	addi	sp,sp,32
    80002e50:	8082                	ret

0000000080002e52 <sys_pause_proc>:

/* MODULE 1: Process Pause/Resume */
uint64
sys_pause_proc(void)
{
    80002e52:	1101                	addi	sp,sp,-32
    80002e54:	ec06                	sd	ra,24(sp)
    80002e56:	e822                	sd	s0,16(sp)
    80002e58:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002e5a:	fec40593          	addi	a1,s0,-20
    80002e5e:	4501                	li	a0,0
    80002e60:	d35ff0ef          	jal	80002b94 <argint>
  return kpause_proc(pid);
    80002e64:	fec42503          	lw	a0,-20(s0)
    80002e68:	efcff0ef          	jal	80002564 <kpause_proc>
}
    80002e6c:	60e2                	ld	ra,24(sp)
    80002e6e:	6442                	ld	s0,16(sp)
    80002e70:	6105                	addi	sp,sp,32
    80002e72:	8082                	ret

0000000080002e74 <sys_resume_proc>:

uint64
sys_resume_proc(void)
{
    80002e74:	1101                	addi	sp,sp,-32
    80002e76:	ec06                	sd	ra,24(sp)
    80002e78:	e822                	sd	s0,16(sp)
    80002e7a:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002e7c:	fec40593          	addi	a1,s0,-20
    80002e80:	4501                	li	a0,0
    80002e82:	d13ff0ef          	jal	80002b94 <argint>
  return kresume_proc(pid);
    80002e86:	fec42503          	lw	a0,-20(s0)
    80002e8a:	813ff0ef          	jal	8000269c <kresume_proc>
}
    80002e8e:	60e2                	ld	ra,24(sp)
    80002e90:	6442                	ld	s0,16(sp)
    80002e92:	6105                	addi	sp,sp,32
    80002e94:	8082                	ret

0000000080002e96 <sys_shmget>:

/* MODULE 2: Shared Memory */
uint64
sys_shmget(void)
{
    80002e96:	1101                	addi	sp,sp,-32
    80002e98:	ec06                	sd	ra,24(sp)
    80002e9a:	e822                	sd	s0,16(sp)
    80002e9c:	1000                	addi	s0,sp,32
  int key, size;
  argint(0, &key);
    80002e9e:	fec40593          	addi	a1,s0,-20
    80002ea2:	4501                	li	a0,0
    80002ea4:	cf1ff0ef          	jal	80002b94 <argint>
  argint(1, &size);
    80002ea8:	fe840593          	addi	a1,s0,-24
    80002eac:	4505                	li	a0,1
    80002eae:	ce7ff0ef          	jal	80002b94 <argint>
  return kshmget(key, size);
    80002eb2:	fe842583          	lw	a1,-24(s0)
    80002eb6:	fec42503          	lw	a0,-20(s0)
    80002eba:	7d2030ef          	jal	8000668c <kshmget>
}
    80002ebe:	60e2                	ld	ra,24(sp)
    80002ec0:	6442                	ld	s0,16(sp)
    80002ec2:	6105                	addi	sp,sp,32
    80002ec4:	8082                	ret

0000000080002ec6 <sys_shmat>:

uint64
sys_shmat(void)
{
    80002ec6:	1101                	addi	sp,sp,-32
    80002ec8:	ec06                	sd	ra,24(sp)
    80002eca:	e822                	sd	s0,16(sp)
    80002ecc:	1000                	addi	s0,sp,32
  int shmid;
  argint(0, &shmid);
    80002ece:	fec40593          	addi	a1,s0,-20
    80002ed2:	4501                	li	a0,0
    80002ed4:	cc1ff0ef          	jal	80002b94 <argint>
  return kshmat(shmid);
    80002ed8:	fec42503          	lw	a0,-20(s0)
    80002edc:	0db030ef          	jal	800067b6 <kshmat>
}
    80002ee0:	60e2                	ld	ra,24(sp)
    80002ee2:	6442                	ld	s0,16(sp)
    80002ee4:	6105                	addi	sp,sp,32
    80002ee6:	8082                	ret

0000000080002ee8 <sys_shmdt>:

uint64
sys_shmdt(void)
{
    80002ee8:	1101                	addi	sp,sp,-32
    80002eea:	ec06                	sd	ra,24(sp)
    80002eec:	e822                	sd	s0,16(sp)
    80002eee:	1000                	addi	s0,sp,32
  uint64 addr;
  argaddr(0, &addr);
    80002ef0:	fe840593          	addi	a1,s0,-24
    80002ef4:	4501                	li	a0,0
    80002ef6:	cbbff0ef          	jal	80002bb0 <argaddr>
  return kshmdt(addr);
    80002efa:	fe843503          	ld	a0,-24(s0)
    80002efe:	1f5030ef          	jal	800068f2 <kshmdt>
}
    80002f02:	60e2                	ld	ra,24(sp)
    80002f04:	6442                	ld	s0,16(sp)
    80002f06:	6105                	addi	sp,sp,32
    80002f08:	8082                	ret

0000000080002f0a <sys_klog>:

/* MODULE 4: Kernel Log Buffer (dmesg) */
uint64
sys_klog(void)
{
    80002f0a:	1101                	addi	sp,sp,-32
    80002f0c:	ec06                	sd	ra,24(sp)
    80002f0e:	e822                	sd	s0,16(sp)
    80002f10:	1000                	addi	s0,sp,32
  uint64 ubuf;
  int size;

  argaddr(0, &ubuf);
    80002f12:	fe840593          	addi	a1,s0,-24
    80002f16:	4501                	li	a0,0
    80002f18:	c99ff0ef          	jal	80002bb0 <argaddr>
  argint(1, &size);
    80002f1c:	fe440593          	addi	a1,s0,-28
    80002f20:	4505                	li	a0,1
    80002f22:	c73ff0ef          	jal	80002b94 <argint>

  return klog_to_user(ubuf, size);
    80002f26:	fe442583          	lw	a1,-28(s0)
    80002f2a:	fe843503          	ld	a0,-24(s0)
    80002f2e:	547030ef          	jal	80006c74 <klog_to_user>
}
    80002f32:	60e2                	ld	ra,24(sp)
    80002f34:	6442                	ld	s0,16(sp)
    80002f36:	6105                	addi	sp,sp,32
    80002f38:	8082                	ret

0000000080002f3a <sys_getuid>:

/* MODULE 5: User IDs and File Permissions */
uint64
sys_getuid(void)
{
    80002f3a:	1141                	addi	sp,sp,-16
    80002f3c:	e406                	sd	ra,8(sp)
    80002f3e:	e022                	sd	s0,0(sp)
    80002f40:	0800                	addi	s0,sp,16
  return myproc()->uid;
    80002f42:	ac3fe0ef          	jal	80001a04 <myproc>
}
    80002f46:	1d852503          	lw	a0,472(a0)
    80002f4a:	60a2                	ld	ra,8(sp)
    80002f4c:	6402                	ld	s0,0(sp)
    80002f4e:	0141                	addi	sp,sp,16
    80002f50:	8082                	ret

0000000080002f52 <sys_setuid>:

uint64
sys_setuid(void)
{
    80002f52:	1101                	addi	sp,sp,-32
    80002f54:	ec06                	sd	ra,24(sp)
    80002f56:	e822                	sd	s0,16(sp)
    80002f58:	1000                	addi	s0,sp,32
  int uid;
  argint(0, &uid);
    80002f5a:	fec40593          	addi	a1,s0,-20
    80002f5e:	4501                	li	a0,0
    80002f60:	c35ff0ef          	jal	80002b94 <argint>

  if (uid < 0)
    80002f64:	fec42783          	lw	a5,-20(s0)
    return -1;
    80002f68:	557d                	li	a0,-1
  if (uid < 0)
    80002f6a:	0007ce63          	bltz	a5,80002f86 <sys_setuid+0x34>

  struct proc *p = myproc();
    80002f6e:	a97fe0ef          	jal	80001a04 <myproc>

  // Root (UID 0) can change to any valid non-negative UID
  if (p->uid == 0) {
    80002f72:	1d852783          	lw	a5,472(a0)
    80002f76:	cf81                	beqz	a5,80002f8e <sys_setuid+0x3c>
    p->uid = uid;
    return 0;
  }

  // Non-root can only set to current UID (no-op success)
  if (p->uid == uid)
    80002f78:	fec42503          	lw	a0,-20(s0)
    80002f7c:	8d1d                	sub	a0,a0,a5
    80002f7e:	00a03533          	snez	a0,a0
    80002f82:	40a00533          	neg	a0,a0
    return 0;

  // Non-root denied assuming another UID
  return -1;
}
    80002f86:	60e2                	ld	ra,24(sp)
    80002f88:	6442                	ld	s0,16(sp)
    80002f8a:	6105                	addi	sp,sp,32
    80002f8c:	8082                	ret
    p->uid = uid;
    80002f8e:	fec42783          	lw	a5,-20(s0)
    80002f92:	1cf52c23          	sw	a5,472(a0)
    return 0;
    80002f96:	4501                	li	a0,0
    80002f98:	b7fd                	j	80002f86 <sys_setuid+0x34>

0000000080002f9a <sys_gettime>:

/* MODULE 6: Real-Time Clock */
uint64
sys_gettime(void)
{
    80002f9a:	7179                	addi	sp,sp,-48
    80002f9c:	f406                	sd	ra,40(sp)
    80002f9e:	f022                	sd	s0,32(sp)
    80002fa0:	1800                	addi	s0,sp,48
  uint64 uaddr;
  struct rtc_time kt;

  argaddr(0, &uaddr);
    80002fa2:	fe840593          	addi	a1,s0,-24
    80002fa6:	4501                	li	a0,0
    80002fa8:	c09ff0ef          	jal	80002bb0 <argaddr>

  // Validate user-space pointer bounds against NULL, MAXVA, and wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct rtc_time))
    80002fac:	fe843703          	ld	a4,-24(s0)
    80002fb0:	177d                	addi	a4,a4,-1
    80002fb2:	9c0007b7          	lui	a5,0x9c000
    80002fb6:	83e9                	srli	a5,a5,0x1a
    return -1;
    80002fb8:	557d                	li	a0,-1
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct rtc_time))
    80002fba:	02e7e363          	bltu	a5,a4,80002fe0 <sys_gettime+0x46>

  if (rtc_get_time(&kt) < 0)
    80002fbe:	fd040513          	addi	a0,s0,-48
    80002fc2:	739030ef          	jal	80006efa <rtc_get_time>
    80002fc6:	87aa                	mv	a5,a0
    return -1;
    80002fc8:	557d                	li	a0,-1
  if (rtc_get_time(&kt) < 0)
    80002fca:	0007cb63          	bltz	a5,80002fe0 <sys_gettime+0x46>

  if (either_copyout(1, uaddr, &kt, sizeof(kt)) < 0)
    80002fce:	46e1                	li	a3,24
    80002fd0:	fd040613          	addi	a2,s0,-48
    80002fd4:	fe843583          	ld	a1,-24(s0)
    80002fd8:	4505                	li	a0,1
    80002fda:	c4eff0ef          	jal	80002428 <either_copyout>
    80002fde:	957d                	srai	a0,a0,0x3f
    return -1;

  return 0;
}
    80002fe0:	70a2                	ld	ra,40(sp)
    80002fe2:	7402                	ld	s0,32(sp)
    80002fe4:	6145                	addi	sp,sp,48
    80002fe6:	8082                	ret

0000000080002fe8 <sys_diskstat>:

/* MODULE 7: Virtio Disk Statistics */
uint64
sys_diskstat(void)
{
    80002fe8:	715d                	addi	sp,sp,-80
    80002fea:	e486                	sd	ra,72(sp)
    80002fec:	e0a2                	sd	s0,64(sp)
    80002fee:	0880                	addi	s0,sp,80
  uint64 uaddr;
  struct disk_stats kst;

  argaddr(0, &uaddr);
    80002ff0:	fe840593          	addi	a1,s0,-24
    80002ff4:	4501                	li	a0,0
    80002ff6:	bbbff0ef          	jal	80002bb0 <argaddr>

  // Validate user-space pointer bounds against NULL, MAXVA, and uint64 wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct disk_stats))
    80002ffa:	fe843703          	ld	a4,-24(s0)
    80002ffe:	177d                	addi	a4,a4,-1
    80003000:	4785                	li	a5,1
    80003002:	179a                	slli	a5,a5,0x26
    80003004:	fc778793          	addi	a5,a5,-57 # ffffffff9bffffc7 <end+0xffffffff1bfcab6f>
    return -1;
    80003008:	557d                	li	a0,-1
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct disk_stats))
    8000300a:	02e7e463          	bltu	a5,a4,80003032 <sys_diskstat+0x4a>

  if (virtio_disk_stats(&kst) < 0)
    8000300e:	fb040513          	addi	a0,s0,-80
    80003012:	5be030ef          	jal	800065d0 <virtio_disk_stats>
    80003016:	87aa                	mv	a5,a0
    return -1;
    80003018:	557d                	li	a0,-1
  if (virtio_disk_stats(&kst) < 0)
    8000301a:	0007cc63          	bltz	a5,80003032 <sys_diskstat+0x4a>

  if (either_copyout(1, uaddr, &kst, sizeof(kst)) < 0)
    8000301e:	03800693          	li	a3,56
    80003022:	fb040613          	addi	a2,s0,-80
    80003026:	fe843583          	ld	a1,-24(s0)
    8000302a:	4505                	li	a0,1
    8000302c:	bfcff0ef          	jal	80002428 <either_copyout>
    80003030:	957d                	srai	a0,a0,0x3f
    return -1;

  return 0;
}
    80003032:	60a6                	ld	ra,72(sp)
    80003034:	6406                	ld	s0,64(sp)
    80003036:	6161                	addi	sp,sp,80
    80003038:	8082                	ret

000000008000303a <sys_lockstat>:

/* MODULE 8: Lock Statistics */
uint64
sys_lockstat(void)
{
    8000303a:	1101                	addi	sp,sp,-32
    8000303c:	ec06                	sd	ra,24(sp)
    8000303e:	e822                	sd	s0,16(sp)
    80003040:	1000                	addi	s0,sp,32
  uint64 uaddr;
  int max;

  argaddr(0, &uaddr);
    80003042:	fe840593          	addi	a1,s0,-24
    80003046:	4501                	li	a0,0
    80003048:	b69ff0ef          	jal	80002bb0 <argaddr>
  argint(1, &max);
    8000304c:	fe440593          	addi	a1,s0,-28
    80003050:	4505                	li	a0,1
    80003052:	b43ff0ef          	jal	80002b94 <argint>

  if (uaddr == 0 || max <= 0 || uaddr >= MAXVA)
    80003056:	fe843783          	ld	a5,-24(s0)
    return -1;
    8000305a:	557d                	li	a0,-1
  if (uaddr == 0 || max <= 0 || uaddr >= MAXVA)
    8000305c:	cf81                	beqz	a5,80003074 <sys_lockstat+0x3a>
    8000305e:	fe442583          	lw	a1,-28(s0)
    80003062:	4705                	li	a4,1
    80003064:	171a                	slli	a4,a4,0x26
    80003066:	00e7fb63          	bgeu	a5,a4,8000307c <sys_lockstat+0x42>
    8000306a:	00b05963          	blez	a1,8000307c <sys_lockstat+0x42>

  return lockstat_to_user(uaddr, max);
    8000306e:	853e                	mv	a0,a5
    80003070:	0f4040ef          	jal	80007164 <lockstat_to_user>
}
    80003074:	60e2                	ld	ra,24(sp)
    80003076:	6442                	ld	s0,16(sp)
    80003078:	6105                	addi	sp,sp,32
    8000307a:	8082                	ret
    return -1;
    8000307c:	557d                	li	a0,-1
    8000307e:	bfdd                	j	80003074 <sys_lockstat+0x3a>

0000000080003080 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80003080:	7179                	addi	sp,sp,-48
    80003082:	f406                	sd	ra,40(sp)
    80003084:	f022                	sd	s0,32(sp)
    80003086:	ec26                	sd	s1,24(sp)
    80003088:	e84a                	sd	s2,16(sp)
    8000308a:	e44e                	sd	s3,8(sp)
    8000308c:	e052                	sd	s4,0(sp)
    8000308e:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80003090:	00006597          	auipc	a1,0x6
    80003094:	32858593          	addi	a1,a1,808 # 800093b8 <etext+0x3b8>
    80003098:	0001a517          	auipc	a0,0x1a
    8000309c:	c3850513          	addi	a0,a0,-968 # 8001ccd0 <bcache>
    800030a0:	b2bfd0ef          	jal	80000bca <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    800030a4:	00023797          	auipc	a5,0x23
    800030a8:	c2c78793          	addi	a5,a5,-980 # 80025cd0 <bcache+0x9000>
    800030ac:	00023717          	auipc	a4,0x23
    800030b0:	9fc70713          	addi	a4,a4,-1540 # 80025aa8 <bcache+0x8dd8>
    800030b4:	e8e7b023          	sd	a4,-384(a5)
  bcache.head.next = &bcache.head;
    800030b8:	e8e7b423          	sd	a4,-376(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    800030bc:	0001a497          	auipc	s1,0x1a
    800030c0:	c5c48493          	addi	s1,s1,-932 # 8001cd18 <bcache+0x48>
    b->next = bcache.head.next;
    800030c4:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    800030c6:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    800030c8:	00006a17          	auipc	s4,0x6
    800030cc:	2f8a0a13          	addi	s4,s4,760 # 800093c0 <etext+0x3c0>
    b->next = bcache.head.next;
    800030d0:	e8893783          	ld	a5,-376(s2)
    800030d4:	f8dc                	sd	a5,176(s1)
    b->prev = &bcache.head;
    800030d6:	0b34b423          	sd	s3,168(s1)
    initsleeplock(&b->lock, "buffer");
    800030da:	85d2                	mv	a1,s4
    800030dc:	01048513          	addi	a0,s1,16
    800030e0:	4d0010ef          	jal	800045b0 <initsleeplock>
    bcache.head.next->prev = b;
    800030e4:	e8893783          	ld	a5,-376(s2)
    800030e8:	f7c4                	sd	s1,168(a5)
    bcache.head.next = b;
    800030ea:	e8993423          	sd	s1,-376(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    800030ee:	4b848493          	addi	s1,s1,1208
    800030f2:	fd349fe3          	bne	s1,s3,800030d0 <binit+0x50>
  }
}
    800030f6:	70a2                	ld	ra,40(sp)
    800030f8:	7402                	ld	s0,32(sp)
    800030fa:	64e2                	ld	s1,24(sp)
    800030fc:	6942                	ld	s2,16(sp)
    800030fe:	69a2                	ld	s3,8(sp)
    80003100:	6a02                	ld	s4,0(sp)
    80003102:	6145                	addi	sp,sp,48
    80003104:	8082                	ret

0000000080003106 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80003106:	7179                	addi	sp,sp,-48
    80003108:	f406                	sd	ra,40(sp)
    8000310a:	f022                	sd	s0,32(sp)
    8000310c:	ec26                	sd	s1,24(sp)
    8000310e:	e84a                	sd	s2,16(sp)
    80003110:	e44e                	sd	s3,8(sp)
    80003112:	1800                	addi	s0,sp,48
    80003114:	892a                	mv	s2,a0
    80003116:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80003118:	0001a517          	auipc	a0,0x1a
    8000311c:	bb850513          	addi	a0,a0,-1096 # 8001ccd0 <bcache>
    80003120:	b69fd0ef          	jal	80000c88 <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80003124:	00023497          	auipc	s1,0x23
    80003128:	a344b483          	ld	s1,-1484(s1) # 80025b58 <bcache+0x8e88>
    8000312c:	00023797          	auipc	a5,0x23
    80003130:	97c78793          	addi	a5,a5,-1668 # 80025aa8 <bcache+0x8dd8>
    80003134:	02f48d63          	beq	s1,a5,8000316e <bread+0x68>
    80003138:	873e                	mv	a4,a5
    8000313a:	a021                	j	80003142 <bread+0x3c>
    8000313c:	78c4                	ld	s1,176(s1)
    8000313e:	02e48863          	beq	s1,a4,8000316e <bread+0x68>
    if (b->dev == dev && b->blockno == blockno) {
    80003142:	449c                	lw	a5,8(s1)
    80003144:	ff279ce3          	bne	a5,s2,8000313c <bread+0x36>
    80003148:	44dc                	lw	a5,12(s1)
    8000314a:	ff3799e3          	bne	a5,s3,8000313c <bread+0x36>
      b->refcnt++;
    8000314e:	0a04a783          	lw	a5,160(s1)
    80003152:	2785                	addiw	a5,a5,1
    80003154:	0af4a023          	sw	a5,160(s1)
      release(&bcache.lock);
    80003158:	0001a517          	auipc	a0,0x1a
    8000315c:	b7850513          	addi	a0,a0,-1160 # 8001ccd0 <bcache>
    80003160:	bf5fd0ef          	jal	80000d54 <release>
      acquiresleep(&b->lock);
    80003164:	01048513          	addi	a0,s1,16
    80003168:	49e010ef          	jal	80004606 <acquiresleep>
      return b;
    8000316c:	a899                	j	800031c2 <bread+0xbc>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    8000316e:	00023497          	auipc	s1,0x23
    80003172:	9e24b483          	ld	s1,-1566(s1) # 80025b50 <bcache+0x8e80>
    80003176:	00023797          	auipc	a5,0x23
    8000317a:	93278793          	addi	a5,a5,-1742 # 80025aa8 <bcache+0x8dd8>
    8000317e:	00f48963          	beq	s1,a5,80003190 <bread+0x8a>
    80003182:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80003184:	0a04a783          	lw	a5,160(s1)
    80003188:	cb91                	beqz	a5,8000319c <bread+0x96>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    8000318a:	74c4                	ld	s1,168(s1)
    8000318c:	fee49ce3          	bne	s1,a4,80003184 <bread+0x7e>
  panic("bget: no buffers");
    80003190:	00006517          	auipc	a0,0x6
    80003194:	23850513          	addi	a0,a0,568 # 800093c8 <etext+0x3c8>
    80003198:	ebefd0ef          	jal	80000856 <panic>
      b->dev = dev;
    8000319c:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    800031a0:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    800031a4:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    800031a8:	4785                	li	a5,1
    800031aa:	0af4a023          	sw	a5,160(s1)
      release(&bcache.lock);
    800031ae:	0001a517          	auipc	a0,0x1a
    800031b2:	b2250513          	addi	a0,a0,-1246 # 8001ccd0 <bcache>
    800031b6:	b9ffd0ef          	jal	80000d54 <release>
      acquiresleep(&b->lock);
    800031ba:	01048513          	addi	a0,s1,16
    800031be:	448010ef          	jal	80004606 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    800031c2:	409c                	lw	a5,0(s1)
    800031c4:	cb89                	beqz	a5,800031d6 <bread+0xd0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    800031c6:	8526                	mv	a0,s1
    800031c8:	70a2                	ld	ra,40(sp)
    800031ca:	7402                	ld	s0,32(sp)
    800031cc:	64e2                	ld	s1,24(sp)
    800031ce:	6942                	ld	s2,16(sp)
    800031d0:	69a2                	ld	s3,8(sp)
    800031d2:	6145                	addi	sp,sp,48
    800031d4:	8082                	ret
    virtio_disk_rw(b, 0);
    800031d6:	4581                	li	a1,0
    800031d8:	8526                	mv	a0,s1
    800031da:	0ae030ef          	jal	80006288 <virtio_disk_rw>
    b->valid = 1;
    800031de:	4785                	li	a5,1
    800031e0:	c09c                	sw	a5,0(s1)
  return b;
    800031e2:	b7d5                	j	800031c6 <bread+0xc0>

00000000800031e4 <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    800031e4:	1101                	addi	sp,sp,-32
    800031e6:	ec06                	sd	ra,24(sp)
    800031e8:	e822                	sd	s0,16(sp)
    800031ea:	e426                	sd	s1,8(sp)
    800031ec:	1000                	addi	s0,sp,32
    800031ee:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    800031f0:	0541                	addi	a0,a0,16
    800031f2:	4fa010ef          	jal	800046ec <holdingsleep>
    800031f6:	c911                	beqz	a0,8000320a <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    800031f8:	4585                	li	a1,1
    800031fa:	8526                	mv	a0,s1
    800031fc:	08c030ef          	jal	80006288 <virtio_disk_rw>
}
    80003200:	60e2                	ld	ra,24(sp)
    80003202:	6442                	ld	s0,16(sp)
    80003204:	64a2                	ld	s1,8(sp)
    80003206:	6105                	addi	sp,sp,32
    80003208:	8082                	ret
    panic("bwrite");
    8000320a:	00006517          	auipc	a0,0x6
    8000320e:	1d650513          	addi	a0,a0,470 # 800093e0 <etext+0x3e0>
    80003212:	e44fd0ef          	jal	80000856 <panic>

0000000080003216 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80003216:	1101                	addi	sp,sp,-32
    80003218:	ec06                	sd	ra,24(sp)
    8000321a:	e822                	sd	s0,16(sp)
    8000321c:	e426                	sd	s1,8(sp)
    8000321e:	e04a                	sd	s2,0(sp)
    80003220:	1000                	addi	s0,sp,32
    80003222:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80003224:	01050913          	addi	s2,a0,16
    80003228:	854a                	mv	a0,s2
    8000322a:	4c2010ef          	jal	800046ec <holdingsleep>
    8000322e:	c135                	beqz	a0,80003292 <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80003230:	854a                	mv	a0,s2
    80003232:	472010ef          	jal	800046a4 <releasesleep>

  acquire(&bcache.lock);
    80003236:	0001a517          	auipc	a0,0x1a
    8000323a:	a9a50513          	addi	a0,a0,-1382 # 8001ccd0 <bcache>
    8000323e:	a4bfd0ef          	jal	80000c88 <acquire>
  b->refcnt--;
    80003242:	0a04a783          	lw	a5,160(s1)
    80003246:	37fd                	addiw	a5,a5,-1
    80003248:	0af4a023          	sw	a5,160(s1)
  if (b->refcnt == 0) {
    8000324c:	e79d                	bnez	a5,8000327a <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    8000324e:	78d8                	ld	a4,176(s1)
    80003250:	74dc                	ld	a5,168(s1)
    80003252:	f75c                	sd	a5,168(a4)
    b->prev->next = b->next;
    80003254:	78d8                	ld	a4,176(s1)
    80003256:	fbd8                	sd	a4,176(a5)
    b->next = bcache.head.next;
    80003258:	00023797          	auipc	a5,0x23
    8000325c:	a7878793          	addi	a5,a5,-1416 # 80025cd0 <bcache+0x9000>
    80003260:	e887b703          	ld	a4,-376(a5)
    80003264:	f8d8                	sd	a4,176(s1)
    b->prev = &bcache.head;
    80003266:	00023717          	auipc	a4,0x23
    8000326a:	84270713          	addi	a4,a4,-1982 # 80025aa8 <bcache+0x8dd8>
    8000326e:	f4d8                	sd	a4,168(s1)
    bcache.head.next->prev = b;
    80003270:	e887b703          	ld	a4,-376(a5)
    80003274:	f744                	sd	s1,168(a4)
    bcache.head.next = b;
    80003276:	e897b423          	sd	s1,-376(a5)
  }

  release(&bcache.lock);
    8000327a:	0001a517          	auipc	a0,0x1a
    8000327e:	a5650513          	addi	a0,a0,-1450 # 8001ccd0 <bcache>
    80003282:	ad3fd0ef          	jal	80000d54 <release>
}
    80003286:	60e2                	ld	ra,24(sp)
    80003288:	6442                	ld	s0,16(sp)
    8000328a:	64a2                	ld	s1,8(sp)
    8000328c:	6902                	ld	s2,0(sp)
    8000328e:	6105                	addi	sp,sp,32
    80003290:	8082                	ret
    panic("brelse");
    80003292:	00006517          	auipc	a0,0x6
    80003296:	15650513          	addi	a0,a0,342 # 800093e8 <etext+0x3e8>
    8000329a:	dbcfd0ef          	jal	80000856 <panic>

000000008000329e <bpin>:

void
bpin(struct buf *b)
{
    8000329e:	1101                	addi	sp,sp,-32
    800032a0:	ec06                	sd	ra,24(sp)
    800032a2:	e822                	sd	s0,16(sp)
    800032a4:	e426                	sd	s1,8(sp)
    800032a6:	1000                	addi	s0,sp,32
    800032a8:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800032aa:	0001a517          	auipc	a0,0x1a
    800032ae:	a2650513          	addi	a0,a0,-1498 # 8001ccd0 <bcache>
    800032b2:	9d7fd0ef          	jal	80000c88 <acquire>
  b->refcnt++;
    800032b6:	0a04a783          	lw	a5,160(s1)
    800032ba:	2785                	addiw	a5,a5,1
    800032bc:	0af4a023          	sw	a5,160(s1)
  release(&bcache.lock);
    800032c0:	0001a517          	auipc	a0,0x1a
    800032c4:	a1050513          	addi	a0,a0,-1520 # 8001ccd0 <bcache>
    800032c8:	a8dfd0ef          	jal	80000d54 <release>
}
    800032cc:	60e2                	ld	ra,24(sp)
    800032ce:	6442                	ld	s0,16(sp)
    800032d0:	64a2                	ld	s1,8(sp)
    800032d2:	6105                	addi	sp,sp,32
    800032d4:	8082                	ret

00000000800032d6 <bunpin>:

void
bunpin(struct buf *b)
{
    800032d6:	1101                	addi	sp,sp,-32
    800032d8:	ec06                	sd	ra,24(sp)
    800032da:	e822                	sd	s0,16(sp)
    800032dc:	e426                	sd	s1,8(sp)
    800032de:	1000                	addi	s0,sp,32
    800032e0:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800032e2:	0001a517          	auipc	a0,0x1a
    800032e6:	9ee50513          	addi	a0,a0,-1554 # 8001ccd0 <bcache>
    800032ea:	99ffd0ef          	jal	80000c88 <acquire>
  b->refcnt--;
    800032ee:	0a04a783          	lw	a5,160(s1)
    800032f2:	37fd                	addiw	a5,a5,-1
    800032f4:	0af4a023          	sw	a5,160(s1)
  release(&bcache.lock);
    800032f8:	0001a517          	auipc	a0,0x1a
    800032fc:	9d850513          	addi	a0,a0,-1576 # 8001ccd0 <bcache>
    80003300:	a55fd0ef          	jal	80000d54 <release>
}
    80003304:	60e2                	ld	ra,24(sp)
    80003306:	6442                	ld	s0,16(sp)
    80003308:	64a2                	ld	s1,8(sp)
    8000330a:	6105                	addi	sp,sp,32
    8000330c:	8082                	ret

000000008000330e <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    8000330e:	1101                	addi	sp,sp,-32
    80003310:	ec06                	sd	ra,24(sp)
    80003312:	e822                	sd	s0,16(sp)
    80003314:	e426                	sd	s1,8(sp)
    80003316:	e04a                	sd	s2,0(sp)
    80003318:	1000                	addi	s0,sp,32
    8000331a:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    8000331c:	00d5d79b          	srliw	a5,a1,0xd
    80003320:	00023597          	auipc	a1,0x23
    80003324:	c5c5a583          	lw	a1,-932(a1) # 80025f7c <sb+0x1c>
    80003328:	9dbd                	addw	a1,a1,a5
    8000332a:	dddff0ef          	jal	80003106 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    8000332e:	0074f713          	andi	a4,s1,7
    80003332:	4785                	li	a5,1
    80003334:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80003338:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    8000333a:	90d9                	srli	s1,s1,0x36
    8000333c:	00950733          	add	a4,a0,s1
    80003340:	0b874703          	lbu	a4,184(a4)
    80003344:	00e7f6b3          	and	a3,a5,a4
    80003348:	c29d                	beqz	a3,8000336e <bfree+0x60>
    8000334a:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    8000334c:	94aa                	add	s1,s1,a0
    8000334e:	fff7c793          	not	a5,a5
    80003352:	8f7d                	and	a4,a4,a5
    80003354:	0ae48c23          	sb	a4,184(s1)
  log_write(bp);
    80003358:	120010ef          	jal	80004478 <log_write>
  brelse(bp);
    8000335c:	854a                	mv	a0,s2
    8000335e:	eb9ff0ef          	jal	80003216 <brelse>
}
    80003362:	60e2                	ld	ra,24(sp)
    80003364:	6442                	ld	s0,16(sp)
    80003366:	64a2                	ld	s1,8(sp)
    80003368:	6902                	ld	s2,0(sp)
    8000336a:	6105                	addi	sp,sp,32
    8000336c:	8082                	ret
    panic("freeing free block");
    8000336e:	00006517          	auipc	a0,0x6
    80003372:	08250513          	addi	a0,a0,130 # 800093f0 <etext+0x3f0>
    80003376:	ce0fd0ef          	jal	80000856 <panic>

000000008000337a <balloc>:
{
    8000337a:	715d                	addi	sp,sp,-80
    8000337c:	e486                	sd	ra,72(sp)
    8000337e:	e0a2                	sd	s0,64(sp)
    80003380:	fc26                	sd	s1,56(sp)
    80003382:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    80003384:	00023797          	auipc	a5,0x23
    80003388:	be07a783          	lw	a5,-1056(a5) # 80025f64 <sb+0x4>
    8000338c:	0e078263          	beqz	a5,80003470 <balloc+0xf6>
    80003390:	f84a                	sd	s2,48(sp)
    80003392:	f44e                	sd	s3,40(sp)
    80003394:	f052                	sd	s4,32(sp)
    80003396:	ec56                	sd	s5,24(sp)
    80003398:	e85a                	sd	s6,16(sp)
    8000339a:	e45e                	sd	s7,8(sp)
    8000339c:	e062                	sd	s8,0(sp)
    8000339e:	8baa                	mv	s7,a0
    800033a0:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800033a2:	00023b17          	auipc	s6,0x23
    800033a6:	bbeb0b13          	addi	s6,s6,-1090 # 80025f60 <sb>
      m = 1 << (bi % 8);
    800033aa:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800033ac:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    800033ae:	6c09                	lui	s8,0x2
    800033b0:	a09d                	j	80003416 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    800033b2:	97ca                	add	a5,a5,s2
    800033b4:	8e55                	or	a2,a2,a3
    800033b6:	0ac78c23          	sb	a2,184(a5)
        log_write(bp);
    800033ba:	854a                	mv	a0,s2
    800033bc:	0bc010ef          	jal	80004478 <log_write>
        brelse(bp);
    800033c0:	854a                	mv	a0,s2
    800033c2:	e55ff0ef          	jal	80003216 <brelse>
  bp = bread(dev, bno);
    800033c6:	85a6                	mv	a1,s1
    800033c8:	855e                	mv	a0,s7
    800033ca:	d3dff0ef          	jal	80003106 <bread>
    800033ce:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800033d0:	40000613          	li	a2,1024
    800033d4:	4581                	li	a1,0
    800033d6:	0b850513          	addi	a0,a0,184
    800033da:	9c3fd0ef          	jal	80000d9c <memset>
  log_write(bp);
    800033de:	854a                	mv	a0,s2
    800033e0:	098010ef          	jal	80004478 <log_write>
  brelse(bp);
    800033e4:	854a                	mv	a0,s2
    800033e6:	e31ff0ef          	jal	80003216 <brelse>
}
    800033ea:	7942                	ld	s2,48(sp)
    800033ec:	79a2                	ld	s3,40(sp)
    800033ee:	7a02                	ld	s4,32(sp)
    800033f0:	6ae2                	ld	s5,24(sp)
    800033f2:	6b42                	ld	s6,16(sp)
    800033f4:	6ba2                	ld	s7,8(sp)
    800033f6:	6c02                	ld	s8,0(sp)
}
    800033f8:	8526                	mv	a0,s1
    800033fa:	60a6                	ld	ra,72(sp)
    800033fc:	6406                	ld	s0,64(sp)
    800033fe:	74e2                	ld	s1,56(sp)
    80003400:	6161                	addi	sp,sp,80
    80003402:	8082                	ret
    brelse(bp);
    80003404:	854a                	mv	a0,s2
    80003406:	e11ff0ef          	jal	80003216 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    8000340a:	015c0abb          	addw	s5,s8,s5
    8000340e:	004b2783          	lw	a5,4(s6)
    80003412:	04faf863          	bgeu	s5,a5,80003462 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    80003416:	40dad59b          	sraiw	a1,s5,0xd
    8000341a:	01cb2783          	lw	a5,28(s6)
    8000341e:	9dbd                	addw	a1,a1,a5
    80003420:	855e                	mv	a0,s7
    80003422:	ce5ff0ef          	jal	80003106 <bread>
    80003426:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003428:	004b2503          	lw	a0,4(s6)
    8000342c:	84d6                	mv	s1,s5
    8000342e:	4701                	li	a4,0
    80003430:	fca4fae3          	bgeu	s1,a0,80003404 <balloc+0x8a>
      m = 1 << (bi % 8);
    80003434:	00777693          	andi	a3,a4,7
    80003438:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    8000343c:	41f7579b          	sraiw	a5,a4,0x1f
    80003440:	01d7d79b          	srliw	a5,a5,0x1d
    80003444:	9fb9                	addw	a5,a5,a4
    80003446:	4037d79b          	sraiw	a5,a5,0x3
    8000344a:	00f90633          	add	a2,s2,a5
    8000344e:	0b864603          	lbu	a2,184(a2) # 10b8 <_entry-0x7fffef48>
    80003452:	00c6f5b3          	and	a1,a3,a2
    80003456:	ddb1                	beqz	a1,800033b2 <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003458:	2705                	addiw	a4,a4,1
    8000345a:	2485                	addiw	s1,s1,1
    8000345c:	fd471ae3          	bne	a4,s4,80003430 <balloc+0xb6>
    80003460:	b755                	j	80003404 <balloc+0x8a>
    80003462:	7942                	ld	s2,48(sp)
    80003464:	79a2                	ld	s3,40(sp)
    80003466:	7a02                	ld	s4,32(sp)
    80003468:	6ae2                	ld	s5,24(sp)
    8000346a:	6b42                	ld	s6,16(sp)
    8000346c:	6ba2                	ld	s7,8(sp)
    8000346e:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    80003470:	00006517          	auipc	a0,0x6
    80003474:	f9850513          	addi	a0,a0,-104 # 80009408 <etext+0x408>
    80003478:	8b4fd0ef          	jal	8000052c <printk>
  return 0;
    8000347c:	4481                	li	s1,0
    8000347e:	bfad                	j	800033f8 <balloc+0x7e>

0000000080003480 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80003480:	7179                	addi	sp,sp,-48
    80003482:	f406                	sd	ra,40(sp)
    80003484:	f022                	sd	s0,32(sp)
    80003486:	ec26                	sd	s1,24(sp)
    80003488:	e84a                	sd	s2,16(sp)
    8000348a:	e44e                	sd	s3,8(sp)
    8000348c:	1800                	addi	s0,sp,48
    8000348e:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    80003490:	47ad                	li	a5,11
    80003492:	02b7e363          	bltu	a5,a1,800034b8 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    80003496:	02059793          	slli	a5,a1,0x20
    8000349a:	01e7d593          	srli	a1,a5,0x1e
    8000349e:	00b509b3          	add	s3,a0,a1
    800034a2:	0b49a483          	lw	s1,180(s3)
    800034a6:	e0b5                	bnez	s1,8000350a <bmap+0x8a>
      addr = balloc(ip->dev);
    800034a8:	4108                	lw	a0,0(a0)
    800034aa:	ed1ff0ef          	jal	8000337a <balloc>
    800034ae:	84aa                	mv	s1,a0
      if (addr == 0)
    800034b0:	cd29                	beqz	a0,8000350a <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    800034b2:	0aa9aa23          	sw	a0,180(s3)
    800034b6:	a891                	j	8000350a <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800034b8:	ff45879b          	addiw	a5,a1,-12
    800034bc:	873e                	mv	a4,a5
    800034be:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    800034c0:	0ff00793          	li	a5,255
    800034c4:	06e7e763          	bltu	a5,a4,80003532 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    800034c8:	0e452483          	lw	s1,228(a0)
    800034cc:	e891                	bnez	s1,800034e0 <bmap+0x60>
      addr = balloc(ip->dev);
    800034ce:	4108                	lw	a0,0(a0)
    800034d0:	eabff0ef          	jal	8000337a <balloc>
    800034d4:	84aa                	mv	s1,a0
      if (addr == 0)
    800034d6:	c915                	beqz	a0,8000350a <bmap+0x8a>
    800034d8:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800034da:	0ea92223          	sw	a0,228(s2)
    800034de:	a011                	j	800034e2 <bmap+0x62>
    800034e0:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800034e2:	85a6                	mv	a1,s1
    800034e4:	00092503          	lw	a0,0(s2)
    800034e8:	c1fff0ef          	jal	80003106 <bread>
    800034ec:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    800034ee:	0b850793          	addi	a5,a0,184
    if ((addr = a[bn]) == 0) {
    800034f2:	02099713          	slli	a4,s3,0x20
    800034f6:	01e75593          	srli	a1,a4,0x1e
    800034fa:	97ae                	add	a5,a5,a1
    800034fc:	89be                	mv	s3,a5
    800034fe:	4384                	lw	s1,0(a5)
    80003500:	cc89                	beqz	s1,8000351a <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80003502:	8552                	mv	a0,s4
    80003504:	d13ff0ef          	jal	80003216 <brelse>
    return addr;
    80003508:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    8000350a:	8526                	mv	a0,s1
    8000350c:	70a2                	ld	ra,40(sp)
    8000350e:	7402                	ld	s0,32(sp)
    80003510:	64e2                	ld	s1,24(sp)
    80003512:	6942                	ld	s2,16(sp)
    80003514:	69a2                	ld	s3,8(sp)
    80003516:	6145                	addi	sp,sp,48
    80003518:	8082                	ret
      addr = balloc(ip->dev);
    8000351a:	00092503          	lw	a0,0(s2)
    8000351e:	e5dff0ef          	jal	8000337a <balloc>
    80003522:	84aa                	mv	s1,a0
      if (addr) {
    80003524:	dd79                	beqz	a0,80003502 <bmap+0x82>
        a[bn] = addr;
    80003526:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    8000352a:	8552                	mv	a0,s4
    8000352c:	74d000ef          	jal	80004478 <log_write>
    80003530:	bfc9                	j	80003502 <bmap+0x82>
    80003532:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003534:	00006517          	auipc	a0,0x6
    80003538:	eec50513          	addi	a0,a0,-276 # 80009420 <etext+0x420>
    8000353c:	b1afd0ef          	jal	80000856 <panic>

0000000080003540 <iget>:
{
    80003540:	7179                	addi	sp,sp,-48
    80003542:	f406                	sd	ra,40(sp)
    80003544:	f022                	sd	s0,32(sp)
    80003546:	ec26                	sd	s1,24(sp)
    80003548:	e84a                	sd	s2,16(sp)
    8000354a:	e44e                	sd	s3,8(sp)
    8000354c:	e052                	sd	s4,0(sp)
    8000354e:	1800                	addi	s0,sp,48
    80003550:	892a                	mv	s2,a0
    80003552:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003554:	00023517          	auipc	a0,0x23
    80003558:	a2c50513          	addi	a0,a0,-1492 # 80025f80 <itable>
    8000355c:	f2cfd0ef          	jal	80000c88 <acquire>
  empty = 0;
    80003560:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80003562:	00023497          	auipc	s1,0x23
    80003566:	a6648493          	addi	s1,s1,-1434 # 80025fc8 <itable+0x48>
    8000356a:	00025697          	auipc	a3,0x25
    8000356e:	7ae68693          	addi	a3,a3,1966 # 80028d18 <log>
    80003572:	a809                	j	80003584 <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    80003574:	e781                	bnez	a5,8000357c <iget+0x3c>
    80003576:	00099363          	bnez	s3,8000357c <iget+0x3c>
      empty = ip;
    8000357a:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    8000357c:	0e848493          	addi	s1,s1,232
    80003580:	02d48563          	beq	s1,a3,800035aa <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80003584:	449c                	lw	a5,8(s1)
    80003586:	fef057e3          	blez	a5,80003574 <iget+0x34>
    8000358a:	4098                	lw	a4,0(s1)
    8000358c:	ff2718e3          	bne	a4,s2,8000357c <iget+0x3c>
    80003590:	40d8                	lw	a4,4(s1)
    80003592:	ff4715e3          	bne	a4,s4,8000357c <iget+0x3c>
      ip->ref++;
    80003596:	2785                	addiw	a5,a5,1
    80003598:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    8000359a:	00023517          	auipc	a0,0x23
    8000359e:	9e650513          	addi	a0,a0,-1562 # 80025f80 <itable>
    800035a2:	fb2fd0ef          	jal	80000d54 <release>
      return ip;
    800035a6:	89a6                	mv	s3,s1
    800035a8:	a015                	j	800035cc <iget+0x8c>
  if (empty == 0)
    800035aa:	02098a63          	beqz	s3,800035de <iget+0x9e>
  ip->dev = dev;
    800035ae:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    800035b2:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    800035b6:	4785                	li	a5,1
    800035b8:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    800035bc:	0a09a023          	sw	zero,160(s3)
  release(&itable.lock);
    800035c0:	00023517          	auipc	a0,0x23
    800035c4:	9c050513          	addi	a0,a0,-1600 # 80025f80 <itable>
    800035c8:	f8cfd0ef          	jal	80000d54 <release>
}
    800035cc:	854e                	mv	a0,s3
    800035ce:	70a2                	ld	ra,40(sp)
    800035d0:	7402                	ld	s0,32(sp)
    800035d2:	64e2                	ld	s1,24(sp)
    800035d4:	6942                	ld	s2,16(sp)
    800035d6:	69a2                	ld	s3,8(sp)
    800035d8:	6a02                	ld	s4,0(sp)
    800035da:	6145                	addi	sp,sp,48
    800035dc:	8082                	ret
    panic("iget: no inodes");
    800035de:	00006517          	auipc	a0,0x6
    800035e2:	e5a50513          	addi	a0,a0,-422 # 80009438 <etext+0x438>
    800035e6:	a70fd0ef          	jal	80000856 <panic>

00000000800035ea <iinit>:
{
    800035ea:	7179                	addi	sp,sp,-48
    800035ec:	f406                	sd	ra,40(sp)
    800035ee:	f022                	sd	s0,32(sp)
    800035f0:	ec26                	sd	s1,24(sp)
    800035f2:	e84a                	sd	s2,16(sp)
    800035f4:	e44e                	sd	s3,8(sp)
    800035f6:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800035f8:	00006597          	auipc	a1,0x6
    800035fc:	e5058593          	addi	a1,a1,-432 # 80009448 <etext+0x448>
    80003600:	00023517          	auipc	a0,0x23
    80003604:	98050513          	addi	a0,a0,-1664 # 80025f80 <itable>
    80003608:	dc2fd0ef          	jal	80000bca <initlock>
  for (i = 0; i < NINODE; i++) {
    8000360c:	00023497          	auipc	s1,0x23
    80003610:	9cc48493          	addi	s1,s1,-1588 # 80025fd8 <itable+0x58>
    80003614:	00025997          	auipc	s3,0x25
    80003618:	71498993          	addi	s3,s3,1812 # 80028d28 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    8000361c:	00006917          	auipc	s2,0x6
    80003620:	e3490913          	addi	s2,s2,-460 # 80009450 <etext+0x450>
    80003624:	85ca                	mv	a1,s2
    80003626:	8526                	mv	a0,s1
    80003628:	789000ef          	jal	800045b0 <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    8000362c:	0e848493          	addi	s1,s1,232
    80003630:	ff349ae3          	bne	s1,s3,80003624 <iinit+0x3a>
}
    80003634:	70a2                	ld	ra,40(sp)
    80003636:	7402                	ld	s0,32(sp)
    80003638:	64e2                	ld	s1,24(sp)
    8000363a:	6942                	ld	s2,16(sp)
    8000363c:	69a2                	ld	s3,8(sp)
    8000363e:	6145                	addi	sp,sp,48
    80003640:	8082                	ret

0000000080003642 <ialloc>:
{
    80003642:	7139                	addi	sp,sp,-64
    80003644:	fc06                	sd	ra,56(sp)
    80003646:	f822                	sd	s0,48(sp)
    80003648:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    8000364a:	00023717          	auipc	a4,0x23
    8000364e:	92272703          	lw	a4,-1758(a4) # 80025f6c <sb+0xc>
    80003652:	4785                	li	a5,1
    80003654:	06e7f063          	bgeu	a5,a4,800036b4 <ialloc+0x72>
    80003658:	f426                	sd	s1,40(sp)
    8000365a:	f04a                	sd	s2,32(sp)
    8000365c:	ec4e                	sd	s3,24(sp)
    8000365e:	e852                	sd	s4,16(sp)
    80003660:	e456                	sd	s5,8(sp)
    80003662:	e05a                	sd	s6,0(sp)
    80003664:	8aaa                	mv	s5,a0
    80003666:	8b2e                	mv	s6,a1
    80003668:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    8000366a:	00023a17          	auipc	s4,0x23
    8000366e:	8f6a0a13          	addi	s4,s4,-1802 # 80025f60 <sb>
    80003672:	00395593          	srli	a1,s2,0x3
    80003676:	018a2783          	lw	a5,24(s4)
    8000367a:	9dbd                	addw	a1,a1,a5
    8000367c:	8556                	mv	a0,s5
    8000367e:	a89ff0ef          	jal	80003106 <bread>
    80003682:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    80003684:	0b850993          	addi	s3,a0,184
    80003688:	00797793          	andi	a5,s2,7
    8000368c:	079e                	slli	a5,a5,0x7
    8000368e:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    80003690:	00099783          	lh	a5,0(s3)
    80003694:	cb9d                	beqz	a5,800036ca <ialloc+0x88>
    brelse(bp);
    80003696:	b81ff0ef          	jal	80003216 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    8000369a:	0905                	addi	s2,s2,1
    8000369c:	00ca2703          	lw	a4,12(s4)
    800036a0:	0009079b          	sext.w	a5,s2
    800036a4:	fce7e7e3          	bltu	a5,a4,80003672 <ialloc+0x30>
    800036a8:	74a2                	ld	s1,40(sp)
    800036aa:	7902                	ld	s2,32(sp)
    800036ac:	69e2                	ld	s3,24(sp)
    800036ae:	6a42                	ld	s4,16(sp)
    800036b0:	6aa2                	ld	s5,8(sp)
    800036b2:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    800036b4:	00006517          	auipc	a0,0x6
    800036b8:	da450513          	addi	a0,a0,-604 # 80009458 <etext+0x458>
    800036bc:	e71fc0ef          	jal	8000052c <printk>
  return 0;
    800036c0:	4501                	li	a0,0
}
    800036c2:	70e2                	ld	ra,56(sp)
    800036c4:	7442                	ld	s0,48(sp)
    800036c6:	6121                	addi	sp,sp,64
    800036c8:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800036ca:	08000613          	li	a2,128
    800036ce:	4581                	li	a1,0
    800036d0:	854e                	mv	a0,s3
    800036d2:	ecafd0ef          	jal	80000d9c <memset>
      dip->type = type;
    800036d6:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    800036da:	8526                	mv	a0,s1
    800036dc:	59d000ef          	jal	80004478 <log_write>
      brelse(bp);
    800036e0:	8526                	mv	a0,s1
    800036e2:	b35ff0ef          	jal	80003216 <brelse>
      return iget(dev, inum);
    800036e6:	0009059b          	sext.w	a1,s2
    800036ea:	8556                	mv	a0,s5
    800036ec:	e55ff0ef          	jal	80003540 <iget>
    800036f0:	74a2                	ld	s1,40(sp)
    800036f2:	7902                	ld	s2,32(sp)
    800036f4:	69e2                	ld	s3,24(sp)
    800036f6:	6a42                	ld	s4,16(sp)
    800036f8:	6aa2                	ld	s5,8(sp)
    800036fa:	6b02                	ld	s6,0(sp)
    800036fc:	b7d9                	j	800036c2 <ialloc+0x80>

00000000800036fe <iupdate>:
{
    800036fe:	1101                	addi	sp,sp,-32
    80003700:	ec06                	sd	ra,24(sp)
    80003702:	e822                	sd	s0,16(sp)
    80003704:	e426                	sd	s1,8(sp)
    80003706:	e04a                	sd	s2,0(sp)
    80003708:	1000                	addi	s0,sp,32
    8000370a:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000370c:	415c                	lw	a5,4(a0)
    8000370e:	0037d79b          	srliw	a5,a5,0x3
    80003712:	00023597          	auipc	a1,0x23
    80003716:	8665a583          	lw	a1,-1946(a1) # 80025f78 <sb+0x18>
    8000371a:	9dbd                	addw	a1,a1,a5
    8000371c:	4108                	lw	a0,0(a0)
    8000371e:	9e9ff0ef          	jal	80003106 <bread>
    80003722:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003724:	0b850793          	addi	a5,a0,184
    80003728:	40d8                	lw	a4,4(s1)
    8000372a:	8b1d                	andi	a4,a4,7
    8000372c:	071e                	slli	a4,a4,0x7
    8000372e:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003730:	0a449703          	lh	a4,164(s1)
    80003734:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003738:	0a649703          	lh	a4,166(s1)
    8000373c:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003740:	0a849703          	lh	a4,168(s1)
    80003744:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003748:	0aa49703          	lh	a4,170(s1)
    8000374c:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003750:	0ac4a703          	lw	a4,172(s1)
    80003754:	c798                	sw	a4,8(a5)
  dip->uid = ip->uid;
    80003756:	0b049703          	lh	a4,176(s1)
    8000375a:	00e79623          	sh	a4,12(a5)
  dip->mode = ip->mode;
    8000375e:	0b249703          	lh	a4,178(s1)
    80003762:	00e79723          	sh	a4,14(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003766:	03400613          	li	a2,52
    8000376a:	0b448593          	addi	a1,s1,180
    8000376e:	01078513          	addi	a0,a5,16
    80003772:	e8afd0ef          	jal	80000dfc <memmove>
  log_write(bp);
    80003776:	854a                	mv	a0,s2
    80003778:	501000ef          	jal	80004478 <log_write>
  brelse(bp);
    8000377c:	854a                	mv	a0,s2
    8000377e:	a99ff0ef          	jal	80003216 <brelse>
}
    80003782:	60e2                	ld	ra,24(sp)
    80003784:	6442                	ld	s0,16(sp)
    80003786:	64a2                	ld	s1,8(sp)
    80003788:	6902                	ld	s2,0(sp)
    8000378a:	6105                	addi	sp,sp,32
    8000378c:	8082                	ret

000000008000378e <idup>:
{
    8000378e:	1101                	addi	sp,sp,-32
    80003790:	ec06                	sd	ra,24(sp)
    80003792:	e822                	sd	s0,16(sp)
    80003794:	e426                	sd	s1,8(sp)
    80003796:	1000                	addi	s0,sp,32
    80003798:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    8000379a:	00022517          	auipc	a0,0x22
    8000379e:	7e650513          	addi	a0,a0,2022 # 80025f80 <itable>
    800037a2:	ce6fd0ef          	jal	80000c88 <acquire>
  ip->ref++;
    800037a6:	449c                	lw	a5,8(s1)
    800037a8:	2785                	addiw	a5,a5,1
    800037aa:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800037ac:	00022517          	auipc	a0,0x22
    800037b0:	7d450513          	addi	a0,a0,2004 # 80025f80 <itable>
    800037b4:	da0fd0ef          	jal	80000d54 <release>
}
    800037b8:	8526                	mv	a0,s1
    800037ba:	60e2                	ld	ra,24(sp)
    800037bc:	6442                	ld	s0,16(sp)
    800037be:	64a2                	ld	s1,8(sp)
    800037c0:	6105                	addi	sp,sp,32
    800037c2:	8082                	ret

00000000800037c4 <ilock>:
{
    800037c4:	1101                	addi	sp,sp,-32
    800037c6:	ec06                	sd	ra,24(sp)
    800037c8:	e822                	sd	s0,16(sp)
    800037ca:	e426                	sd	s1,8(sp)
    800037cc:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    800037ce:	c105                	beqz	a0,800037ee <ilock+0x2a>
    800037d0:	84aa                	mv	s1,a0
    800037d2:	451c                	lw	a5,8(a0)
    800037d4:	00f05d63          	blez	a5,800037ee <ilock+0x2a>
  acquiresleep(&ip->lock);
    800037d8:	0541                	addi	a0,a0,16
    800037da:	62d000ef          	jal	80004606 <acquiresleep>
  if (ip->valid == 0) {
    800037de:	0a04a783          	lw	a5,160(s1)
    800037e2:	cf89                	beqz	a5,800037fc <ilock+0x38>
}
    800037e4:	60e2                	ld	ra,24(sp)
    800037e6:	6442                	ld	s0,16(sp)
    800037e8:	64a2                	ld	s1,8(sp)
    800037ea:	6105                	addi	sp,sp,32
    800037ec:	8082                	ret
    800037ee:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800037f0:	00006517          	auipc	a0,0x6
    800037f4:	c8050513          	addi	a0,a0,-896 # 80009470 <etext+0x470>
    800037f8:	85efd0ef          	jal	80000856 <panic>
    800037fc:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800037fe:	40dc                	lw	a5,4(s1)
    80003800:	0037d79b          	srliw	a5,a5,0x3
    80003804:	00022597          	auipc	a1,0x22
    80003808:	7745a583          	lw	a1,1908(a1) # 80025f78 <sb+0x18>
    8000380c:	9dbd                	addw	a1,a1,a5
    8000380e:	4088                	lw	a0,0(s1)
    80003810:	8f7ff0ef          	jal	80003106 <bread>
    80003814:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003816:	0b850593          	addi	a1,a0,184
    8000381a:	40dc                	lw	a5,4(s1)
    8000381c:	8b9d                	andi	a5,a5,7
    8000381e:	079e                	slli	a5,a5,0x7
    80003820:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003822:	00059783          	lh	a5,0(a1)
    80003826:	0af49223          	sh	a5,164(s1)
    ip->major = dip->major;
    8000382a:	00259783          	lh	a5,2(a1)
    8000382e:	0af49323          	sh	a5,166(s1)
    ip->minor = dip->minor;
    80003832:	00459783          	lh	a5,4(a1)
    80003836:	0af49423          	sh	a5,168(s1)
    ip->nlink = dip->nlink;
    8000383a:	00659783          	lh	a5,6(a1)
    8000383e:	0af49523          	sh	a5,170(s1)
    ip->size = dip->size;
    80003842:	459c                	lw	a5,8(a1)
    80003844:	0af4a623          	sw	a5,172(s1)
    ip->uid = dip->uid;
    80003848:	00c59783          	lh	a5,12(a1)
    8000384c:	0af49823          	sh	a5,176(s1)
    ip->mode = dip->mode;
    80003850:	00e59783          	lh	a5,14(a1)
    80003854:	0af49923          	sh	a5,178(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003858:	03400613          	li	a2,52
    8000385c:	05c1                	addi	a1,a1,16
    8000385e:	0b448513          	addi	a0,s1,180
    80003862:	d9afd0ef          	jal	80000dfc <memmove>
    brelse(bp);
    80003866:	854a                	mv	a0,s2
    80003868:	9afff0ef          	jal	80003216 <brelse>
    ip->valid = 1;
    8000386c:	4785                	li	a5,1
    8000386e:	0af4a023          	sw	a5,160(s1)
    if (ip->type == 0)
    80003872:	0a449783          	lh	a5,164(s1)
    80003876:	c399                	beqz	a5,8000387c <ilock+0xb8>
    80003878:	6902                	ld	s2,0(sp)
    8000387a:	b7ad                	j	800037e4 <ilock+0x20>
      panic("ilock: no type");
    8000387c:	00006517          	auipc	a0,0x6
    80003880:	bfc50513          	addi	a0,a0,-1028 # 80009478 <etext+0x478>
    80003884:	fd3fc0ef          	jal	80000856 <panic>

0000000080003888 <iunlock>:
{
    80003888:	1101                	addi	sp,sp,-32
    8000388a:	ec06                	sd	ra,24(sp)
    8000388c:	e822                	sd	s0,16(sp)
    8000388e:	e426                	sd	s1,8(sp)
    80003890:	e04a                	sd	s2,0(sp)
    80003892:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003894:	c505                	beqz	a0,800038bc <iunlock+0x34>
    80003896:	84aa                	mv	s1,a0
    80003898:	01050913          	addi	s2,a0,16
    8000389c:	854a                	mv	a0,s2
    8000389e:	64f000ef          	jal	800046ec <holdingsleep>
    800038a2:	cd09                	beqz	a0,800038bc <iunlock+0x34>
    800038a4:	449c                	lw	a5,8(s1)
    800038a6:	00f05b63          	blez	a5,800038bc <iunlock+0x34>
  releasesleep(&ip->lock);
    800038aa:	854a                	mv	a0,s2
    800038ac:	5f9000ef          	jal	800046a4 <releasesleep>
}
    800038b0:	60e2                	ld	ra,24(sp)
    800038b2:	6442                	ld	s0,16(sp)
    800038b4:	64a2                	ld	s1,8(sp)
    800038b6:	6902                	ld	s2,0(sp)
    800038b8:	6105                	addi	sp,sp,32
    800038ba:	8082                	ret
    panic("iunlock");
    800038bc:	00006517          	auipc	a0,0x6
    800038c0:	bcc50513          	addi	a0,a0,-1076 # 80009488 <etext+0x488>
    800038c4:	f93fc0ef          	jal	80000856 <panic>

00000000800038c8 <check_perm>:
{
    800038c8:	1101                	addi	sp,sp,-32
    800038ca:	ec06                	sd	ra,24(sp)
    800038cc:	e822                	sd	s0,16(sp)
    800038ce:	e426                	sd	s1,8(sp)
    800038d0:	e04a                	sd	s2,0(sp)
    800038d2:	1000                	addi	s0,sp,32
    800038d4:	892a                	mv	s2,a0
    800038d6:	84ae                	mv	s1,a1
  struct proc *p = myproc();
    800038d8:	92cfe0ef          	jal	80001a04 <myproc>
  if (p == 0)
    800038dc:	cd0d                	beqz	a0,80003916 <check_perm+0x4e>
  if (p->uid == 0) {
    800038de:	1d852783          	lw	a5,472(a0)
    800038e2:	ef89                	bnez	a5,800038fc <check_perm+0x34>
    if (mask & PERM_EXEC) {
    800038e4:	0014f513          	andi	a0,s1,1
    800038e8:	c51d                	beqz	a0,80003916 <check_perm+0x4e>
      if ((ip->mode & 0111) == 0)
    800038ea:	0b295503          	lhu	a0,178(s2)
    800038ee:	04957513          	andi	a0,a0,73
    800038f2:	00153513          	seqz	a0,a0
    800038f6:	40a0053b          	negw	a0,a0
    800038fa:	a831                	j	80003916 <check_perm+0x4e>
  if (p->uid == ip->uid) {
    800038fc:	0b091703          	lh	a4,176(s2)
    80003900:	02f70163          	beq	a4,a5,80003922 <check_perm+0x5a>
    effective_bits = ip->mode & 07;
    80003904:	0b295503          	lhu	a0,178(s2)
    80003908:	891d                	andi	a0,a0,7
  if ((effective_bits & mask) == mask)
    8000390a:	8d65                	and	a0,a0,s1
    8000390c:	8d05                	sub	a0,a0,s1
    8000390e:	00a03533          	snez	a0,a0
    80003912:	40a0053b          	negw	a0,a0
}
    80003916:	60e2                	ld	ra,24(sp)
    80003918:	6442                	ld	s0,16(sp)
    8000391a:	64a2                	ld	s1,8(sp)
    8000391c:	6902                	ld	s2,0(sp)
    8000391e:	6105                	addi	sp,sp,32
    80003920:	8082                	ret
    effective_bits = (ip->mode >> 6) & 07;
    80003922:	0b291503          	lh	a0,178(s2)
    80003926:	03751793          	slli	a5,a0,0x37
    8000392a:	03d7d513          	srli	a0,a5,0x3d
    8000392e:	bff1                	j	8000390a <check_perm+0x42>

0000000080003930 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003930:	7179                	addi	sp,sp,-48
    80003932:	f406                	sd	ra,40(sp)
    80003934:	f022                	sd	s0,32(sp)
    80003936:	ec26                	sd	s1,24(sp)
    80003938:	e84a                	sd	s2,16(sp)
    8000393a:	e44e                	sd	s3,8(sp)
    8000393c:	1800                	addi	s0,sp,48
    8000393e:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003940:	0b450493          	addi	s1,a0,180
    80003944:	0e450913          	addi	s2,a0,228
    80003948:	a021                	j	80003950 <itrunc+0x20>
    8000394a:	0491                	addi	s1,s1,4
    8000394c:	01248b63          	beq	s1,s2,80003962 <itrunc+0x32>
    if (ip->addrs[i]) {
    80003950:	408c                	lw	a1,0(s1)
    80003952:	dde5                	beqz	a1,8000394a <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003954:	0009a503          	lw	a0,0(s3)
    80003958:	9b7ff0ef          	jal	8000330e <bfree>
      ip->addrs[i] = 0;
    8000395c:	0004a023          	sw	zero,0(s1)
    80003960:	b7ed                	j	8000394a <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    80003962:	0e49a583          	lw	a1,228(s3)
    80003966:	ed89                	bnez	a1,80003980 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003968:	0a09a623          	sw	zero,172(s3)
  iupdate(ip);
    8000396c:	854e                	mv	a0,s3
    8000396e:	d91ff0ef          	jal	800036fe <iupdate>
}
    80003972:	70a2                	ld	ra,40(sp)
    80003974:	7402                	ld	s0,32(sp)
    80003976:	64e2                	ld	s1,24(sp)
    80003978:	6942                	ld	s2,16(sp)
    8000397a:	69a2                	ld	s3,8(sp)
    8000397c:	6145                	addi	sp,sp,48
    8000397e:	8082                	ret
    80003980:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003982:	0009a503          	lw	a0,0(s3)
    80003986:	f80ff0ef          	jal	80003106 <bread>
    8000398a:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    8000398c:	0b850493          	addi	s1,a0,184
    80003990:	4b850913          	addi	s2,a0,1208
    80003994:	a021                	j	8000399c <itrunc+0x6c>
    80003996:	0491                	addi	s1,s1,4
    80003998:	01248963          	beq	s1,s2,800039aa <itrunc+0x7a>
      if (a[j])
    8000399c:	408c                	lw	a1,0(s1)
    8000399e:	dde5                	beqz	a1,80003996 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    800039a0:	0009a503          	lw	a0,0(s3)
    800039a4:	96bff0ef          	jal	8000330e <bfree>
    800039a8:	b7fd                	j	80003996 <itrunc+0x66>
    brelse(bp);
    800039aa:	8552                	mv	a0,s4
    800039ac:	86bff0ef          	jal	80003216 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    800039b0:	0e49a583          	lw	a1,228(s3)
    800039b4:	0009a503          	lw	a0,0(s3)
    800039b8:	957ff0ef          	jal	8000330e <bfree>
    ip->addrs[NDIRECT] = 0;
    800039bc:	0e09a223          	sw	zero,228(s3)
    800039c0:	6a02                	ld	s4,0(sp)
    800039c2:	b75d                	j	80003968 <itrunc+0x38>

00000000800039c4 <iput>:
{
    800039c4:	7179                	addi	sp,sp,-48
    800039c6:	f406                	sd	ra,40(sp)
    800039c8:	f022                	sd	s0,32(sp)
    800039ca:	ec26                	sd	s1,24(sp)
    800039cc:	1800                	addi	s0,sp,48
    800039ce:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800039d0:	00022517          	auipc	a0,0x22
    800039d4:	5b050513          	addi	a0,a0,1456 # 80025f80 <itable>
    800039d8:	ab0fd0ef          	jal	80000c88 <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800039dc:	449c                	lw	a5,8(s1)
    800039de:	4705                	li	a4,1
    800039e0:	00e78f63          	beq	a5,a4,800039fe <iput+0x3a>
  ip->ref--;
    800039e4:	37fd                	addiw	a5,a5,-1
    800039e6:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800039e8:	00022517          	auipc	a0,0x22
    800039ec:	59850513          	addi	a0,a0,1432 # 80025f80 <itable>
    800039f0:	b64fd0ef          	jal	80000d54 <release>
}
    800039f4:	70a2                	ld	ra,40(sp)
    800039f6:	7402                	ld	s0,32(sp)
    800039f8:	64e2                	ld	s1,24(sp)
    800039fa:	6145                	addi	sp,sp,48
    800039fc:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800039fe:	0a04a703          	lw	a4,160(s1)
    80003a02:	d36d                	beqz	a4,800039e4 <iput+0x20>
    80003a04:	e84a                	sd	s2,16(sp)
    80003a06:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    80003a08:	0004aa03          	lw	s4,0(s1)
    80003a0c:	0044a903          	lw	s2,4(s1)
  if (last) {
    80003a10:	0aa49703          	lh	a4,170(s1)
    80003a14:	ef3d                	bnez	a4,80003a92 <iput+0xce>
    80003a16:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    80003a18:	01048793          	addi	a5,s1,16
    80003a1c:	89be                	mv	s3,a5
    80003a1e:	853e                	mv	a0,a5
    80003a20:	3e7000ef          	jal	80004606 <acquiresleep>
    release(&itable.lock);
    80003a24:	00022517          	auipc	a0,0x22
    80003a28:	55c50513          	addi	a0,a0,1372 # 80025f80 <itable>
    80003a2c:	b28fd0ef          	jal	80000d54 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    80003a30:	8526                	mv	a0,s1
    80003a32:	effff0ef          	jal	80003930 <itrunc>
    ip->valid = 0;
    80003a36:	0a04a023          	sw	zero,160(s1)
    releasesleep(&ip->lock);
    80003a3a:	854e                	mv	a0,s3
    80003a3c:	469000ef          	jal	800046a4 <releasesleep>
    acquire(&itable.lock);
    80003a40:	00022517          	auipc	a0,0x22
    80003a44:	54050513          	addi	a0,a0,1344 # 80025f80 <itable>
    80003a48:	a40fd0ef          	jal	80000c88 <acquire>
  ip->ref--;
    80003a4c:	449c                	lw	a5,8(s1)
    80003a4e:	37fd                	addiw	a5,a5,-1
    80003a50:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003a52:	00022517          	auipc	a0,0x22
    80003a56:	52e50513          	addi	a0,a0,1326 # 80025f80 <itable>
    80003a5a:	afafd0ef          	jal	80000d54 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003a5e:	0039579b          	srliw	a5,s2,0x3
    80003a62:	00022597          	auipc	a1,0x22
    80003a66:	5165a583          	lw	a1,1302(a1) # 80025f78 <sb+0x18>
    80003a6a:	9dbd                	addw	a1,a1,a5
    80003a6c:	8552                	mv	a0,s4
    80003a6e:	e98ff0ef          	jal	80003106 <bread>
    80003a72:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003a74:	00797793          	andi	a5,s2,7
  dip->type = 0;
    80003a78:	079e                	slli	a5,a5,0x7
    80003a7a:	97aa                	add	a5,a5,a0
    80003a7c:	0a079c23          	sh	zero,184(a5)
  log_write(bp);
    80003a80:	1f9000ef          	jal	80004478 <log_write>
  brelse(bp);
    80003a84:	8526                	mv	a0,s1
    80003a86:	f90ff0ef          	jal	80003216 <brelse>
}
    80003a8a:	6942                	ld	s2,16(sp)
    80003a8c:	69a2                	ld	s3,8(sp)
    80003a8e:	6a02                	ld	s4,0(sp)
    80003a90:	b795                	j	800039f4 <iput+0x30>
    80003a92:	6942                	ld	s2,16(sp)
    80003a94:	6a02                	ld	s4,0(sp)
    80003a96:	b7b9                	j	800039e4 <iput+0x20>

0000000080003a98 <iunlockput>:
{
    80003a98:	1101                	addi	sp,sp,-32
    80003a9a:	ec06                	sd	ra,24(sp)
    80003a9c:	e822                	sd	s0,16(sp)
    80003a9e:	e426                	sd	s1,8(sp)
    80003aa0:	1000                	addi	s0,sp,32
    80003aa2:	84aa                	mv	s1,a0
  iunlock(ip);
    80003aa4:	de5ff0ef          	jal	80003888 <iunlock>
  iput(ip);
    80003aa8:	8526                	mv	a0,s1
    80003aaa:	f1bff0ef          	jal	800039c4 <iput>
}
    80003aae:	60e2                	ld	ra,24(sp)
    80003ab0:	6442                	ld	s0,16(sp)
    80003ab2:	64a2                	ld	s1,8(sp)
    80003ab4:	6105                	addi	sp,sp,32
    80003ab6:	8082                	ret

0000000080003ab8 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003ab8:	00022717          	auipc	a4,0x22
    80003abc:	4b472703          	lw	a4,1204(a4) # 80025f6c <sb+0xc>
    80003ac0:	4785                	li	a5,1
    80003ac2:	0ae7fe63          	bgeu	a5,a4,80003b7e <ireclaim+0xc6>
{
    80003ac6:	7139                	addi	sp,sp,-64
    80003ac8:	fc06                	sd	ra,56(sp)
    80003aca:	f822                	sd	s0,48(sp)
    80003acc:	f426                	sd	s1,40(sp)
    80003ace:	f04a                	sd	s2,32(sp)
    80003ad0:	ec4e                	sd	s3,24(sp)
    80003ad2:	e852                	sd	s4,16(sp)
    80003ad4:	e456                	sd	s5,8(sp)
    80003ad6:	e05a                	sd	s6,0(sp)
    80003ad8:	0080                	addi	s0,sp,64
    80003ada:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003adc:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003ade:	00022a17          	auipc	s4,0x22
    80003ae2:	482a0a13          	addi	s4,s4,1154 # 80025f60 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    80003ae6:	00006b17          	auipc	s6,0x6
    80003aea:	9aab0b13          	addi	s6,s6,-1622 # 80009490 <etext+0x490>
    80003aee:	a099                	j	80003b34 <ireclaim+0x7c>
    80003af0:	85ce                	mv	a1,s3
    80003af2:	855a                	mv	a0,s6
    80003af4:	a39fc0ef          	jal	8000052c <printk>
      ip = iget(dev, inum);
    80003af8:	85ce                	mv	a1,s3
    80003afa:	8556                	mv	a0,s5
    80003afc:	a45ff0ef          	jal	80003540 <iget>
    80003b00:	89aa                	mv	s3,a0
    brelse(bp);
    80003b02:	854a                	mv	a0,s2
    80003b04:	f12ff0ef          	jal	80003216 <brelse>
    if (ip) {
    80003b08:	00098f63          	beqz	s3,80003b26 <ireclaim+0x6e>
      begin_op();
    80003b0c:	7be000ef          	jal	800042ca <begin_op>
      ilock(ip);
    80003b10:	854e                	mv	a0,s3
    80003b12:	cb3ff0ef          	jal	800037c4 <ilock>
      iunlock(ip);
    80003b16:	854e                	mv	a0,s3
    80003b18:	d71ff0ef          	jal	80003888 <iunlock>
      iput(ip);
    80003b1c:	854e                	mv	a0,s3
    80003b1e:	ea7ff0ef          	jal	800039c4 <iput>
      end_op();
    80003b22:	035000ef          	jal	80004356 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003b26:	0485                	addi	s1,s1,1
    80003b28:	00ca2703          	lw	a4,12(s4)
    80003b2c:	0004879b          	sext.w	a5,s1
    80003b30:	02e7fd63          	bgeu	a5,a4,80003b6a <ireclaim+0xb2>
    80003b34:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003b38:	0034d593          	srli	a1,s1,0x3
    80003b3c:	018a2783          	lw	a5,24(s4)
    80003b40:	9dbd                	addw	a1,a1,a5
    80003b42:	8556                	mv	a0,s5
    80003b44:	dc2ff0ef          	jal	80003106 <bread>
    80003b48:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003b4a:	0b850793          	addi	a5,a0,184
    80003b4e:	0079f713          	andi	a4,s3,7
    80003b52:	071e                	slli	a4,a4,0x7
    80003b54:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    80003b56:	00079703          	lh	a4,0(a5)
    80003b5a:	c701                	beqz	a4,80003b62 <ireclaim+0xaa>
    80003b5c:	00679783          	lh	a5,6(a5)
    80003b60:	dbc1                	beqz	a5,80003af0 <ireclaim+0x38>
    brelse(bp);
    80003b62:	854a                	mv	a0,s2
    80003b64:	eb2ff0ef          	jal	80003216 <brelse>
    if (ip) {
    80003b68:	bf7d                	j	80003b26 <ireclaim+0x6e>
}
    80003b6a:	70e2                	ld	ra,56(sp)
    80003b6c:	7442                	ld	s0,48(sp)
    80003b6e:	74a2                	ld	s1,40(sp)
    80003b70:	7902                	ld	s2,32(sp)
    80003b72:	69e2                	ld	s3,24(sp)
    80003b74:	6a42                	ld	s4,16(sp)
    80003b76:	6aa2                	ld	s5,8(sp)
    80003b78:	6b02                	ld	s6,0(sp)
    80003b7a:	6121                	addi	sp,sp,64
    80003b7c:	8082                	ret
    80003b7e:	8082                	ret

0000000080003b80 <fsinit>:
{
    80003b80:	1101                	addi	sp,sp,-32
    80003b82:	ec06                	sd	ra,24(sp)
    80003b84:	e822                	sd	s0,16(sp)
    80003b86:	e426                	sd	s1,8(sp)
    80003b88:	e04a                	sd	s2,0(sp)
    80003b8a:	1000                	addi	s0,sp,32
    80003b8c:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003b8e:	4585                	li	a1,1
    80003b90:	d76ff0ef          	jal	80003106 <bread>
    80003b94:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003b96:	02000613          	li	a2,32
    80003b9a:	0b850593          	addi	a1,a0,184
    80003b9e:	00022517          	auipc	a0,0x22
    80003ba2:	3c250513          	addi	a0,a0,962 # 80025f60 <sb>
    80003ba6:	a56fd0ef          	jal	80000dfc <memmove>
  brelse(bp);
    80003baa:	8526                	mv	a0,s1
    80003bac:	e6aff0ef          	jal	80003216 <brelse>
  if (sb.magic != FSMAGIC)
    80003bb0:	00022717          	auipc	a4,0x22
    80003bb4:	3b072703          	lw	a4,944(a4) # 80025f60 <sb>
    80003bb8:	102037b7          	lui	a5,0x10203
    80003bbc:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003bc0:	02f71263          	bne	a4,a5,80003be4 <fsinit+0x64>
  initlog(dev, &sb);
    80003bc4:	00022597          	auipc	a1,0x22
    80003bc8:	39c58593          	addi	a1,a1,924 # 80025f60 <sb>
    80003bcc:	854a                	mv	a0,s2
    80003bce:	676000ef          	jal	80004244 <initlog>
  ireclaim(dev);
    80003bd2:	854a                	mv	a0,s2
    80003bd4:	ee5ff0ef          	jal	80003ab8 <ireclaim>
}
    80003bd8:	60e2                	ld	ra,24(sp)
    80003bda:	6442                	ld	s0,16(sp)
    80003bdc:	64a2                	ld	s1,8(sp)
    80003bde:	6902                	ld	s2,0(sp)
    80003be0:	6105                	addi	sp,sp,32
    80003be2:	8082                	ret
    panic("invalid file system");
    80003be4:	00006517          	auipc	a0,0x6
    80003be8:	8cc50513          	addi	a0,a0,-1844 # 800094b0 <etext+0x4b0>
    80003bec:	c6bfc0ef          	jal	80000856 <panic>

0000000080003bf0 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003bf0:	1141                	addi	sp,sp,-16
    80003bf2:	e406                	sd	ra,8(sp)
    80003bf4:	e022                	sd	s0,0(sp)
    80003bf6:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003bf8:	411c                	lw	a5,0(a0)
    80003bfa:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003bfc:	415c                	lw	a5,4(a0)
    80003bfe:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003c00:	0a451783          	lh	a5,164(a0)
    80003c04:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003c08:	0aa51783          	lh	a5,170(a0)
    80003c0c:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003c10:	0ac56783          	lwu	a5,172(a0)
    80003c14:	e99c                	sd	a5,16(a1)
}
    80003c16:	60a2                	ld	ra,8(sp)
    80003c18:	6402                	ld	s0,0(sp)
    80003c1a:	0141                	addi	sp,sp,16
    80003c1c:	8082                	ret

0000000080003c1e <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003c1e:	0ac52783          	lw	a5,172(a0)
    80003c22:	0ed7e663          	bltu	a5,a3,80003d0e <readi+0xf0>
{
    80003c26:	7159                	addi	sp,sp,-112
    80003c28:	f486                	sd	ra,104(sp)
    80003c2a:	f0a2                	sd	s0,96(sp)
    80003c2c:	eca6                	sd	s1,88(sp)
    80003c2e:	e0d2                	sd	s4,64(sp)
    80003c30:	fc56                	sd	s5,56(sp)
    80003c32:	f85a                	sd	s6,48(sp)
    80003c34:	f45e                	sd	s7,40(sp)
    80003c36:	1880                	addi	s0,sp,112
    80003c38:	8b2a                	mv	s6,a0
    80003c3a:	8bae                	mv	s7,a1
    80003c3c:	8a32                	mv	s4,a2
    80003c3e:	84b6                	mv	s1,a3
    80003c40:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003c42:	9f35                	addw	a4,a4,a3
    return 0;
    80003c44:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003c46:	0ad76b63          	bltu	a4,a3,80003cfc <readi+0xde>
    80003c4a:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80003c4c:	00e7f463          	bgeu	a5,a4,80003c54 <readi+0x36>
    n = ip->size - off;
    80003c50:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003c54:	080a8b63          	beqz	s5,80003cea <readi+0xcc>
    80003c58:	e8ca                	sd	s2,80(sp)
    80003c5a:	f062                	sd	s8,32(sp)
    80003c5c:	ec66                	sd	s9,24(sp)
    80003c5e:	e86a                	sd	s10,16(sp)
    80003c60:	e46e                	sd	s11,8(sp)
    80003c62:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003c64:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003c68:	5c7d                	li	s8,-1
    80003c6a:	a80d                	j	80003c9c <readi+0x7e>
    80003c6c:	020d1d93          	slli	s11,s10,0x20
    80003c70:	020ddd93          	srli	s11,s11,0x20
    80003c74:	0b890613          	addi	a2,s2,184
    80003c78:	86ee                	mv	a3,s11
    80003c7a:	963e                	add	a2,a2,a5
    80003c7c:	85d2                	mv	a1,s4
    80003c7e:	855e                	mv	a0,s7
    80003c80:	fa8fe0ef          	jal	80002428 <either_copyout>
    80003c84:	05850363          	beq	a0,s8,80003cca <readi+0xac>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003c88:	854a                	mv	a0,s2
    80003c8a:	d8cff0ef          	jal	80003216 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003c8e:	013d09bb          	addw	s3,s10,s3
    80003c92:	009d04bb          	addw	s1,s10,s1
    80003c96:	9a6e                	add	s4,s4,s11
    80003c98:	0559f363          	bgeu	s3,s5,80003cde <readi+0xc0>
    uint addr = bmap(ip, off / BSIZE);
    80003c9c:	00a4d59b          	srliw	a1,s1,0xa
    80003ca0:	855a                	mv	a0,s6
    80003ca2:	fdeff0ef          	jal	80003480 <bmap>
    80003ca6:	85aa                	mv	a1,a0
    if (addr == 0)
    80003ca8:	c139                	beqz	a0,80003cee <readi+0xd0>
    bp = bread(ip->dev, addr);
    80003caa:	000b2503          	lw	a0,0(s6)
    80003cae:	c58ff0ef          	jal	80003106 <bread>
    80003cb2:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003cb4:	3ff4f793          	andi	a5,s1,1023
    80003cb8:	40fc873b          	subw	a4,s9,a5
    80003cbc:	413a86bb          	subw	a3,s5,s3
    80003cc0:	8d3a                	mv	s10,a4
    80003cc2:	fae6f5e3          	bgeu	a3,a4,80003c6c <readi+0x4e>
    80003cc6:	8d36                	mv	s10,a3
    80003cc8:	b755                	j	80003c6c <readi+0x4e>
      brelse(bp);
    80003cca:	854a                	mv	a0,s2
    80003ccc:	d4aff0ef          	jal	80003216 <brelse>
      tot = -1;
    80003cd0:	59fd                	li	s3,-1
      break;
    80003cd2:	6946                	ld	s2,80(sp)
    80003cd4:	7c02                	ld	s8,32(sp)
    80003cd6:	6ce2                	ld	s9,24(sp)
    80003cd8:	6d42                	ld	s10,16(sp)
    80003cda:	6da2                	ld	s11,8(sp)
    80003cdc:	a831                	j	80003cf8 <readi+0xda>
    80003cde:	6946                	ld	s2,80(sp)
    80003ce0:	7c02                	ld	s8,32(sp)
    80003ce2:	6ce2                	ld	s9,24(sp)
    80003ce4:	6d42                	ld	s10,16(sp)
    80003ce6:	6da2                	ld	s11,8(sp)
    80003ce8:	a801                	j	80003cf8 <readi+0xda>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003cea:	89d6                	mv	s3,s5
    80003cec:	a031                	j	80003cf8 <readi+0xda>
    80003cee:	6946                	ld	s2,80(sp)
    80003cf0:	7c02                	ld	s8,32(sp)
    80003cf2:	6ce2                	ld	s9,24(sp)
    80003cf4:	6d42                	ld	s10,16(sp)
    80003cf6:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003cf8:	854e                	mv	a0,s3
    80003cfa:	69a6                	ld	s3,72(sp)
}
    80003cfc:	70a6                	ld	ra,104(sp)
    80003cfe:	7406                	ld	s0,96(sp)
    80003d00:	64e6                	ld	s1,88(sp)
    80003d02:	6a06                	ld	s4,64(sp)
    80003d04:	7ae2                	ld	s5,56(sp)
    80003d06:	7b42                	ld	s6,48(sp)
    80003d08:	7ba2                	ld	s7,40(sp)
    80003d0a:	6165                	addi	sp,sp,112
    80003d0c:	8082                	ret
    return 0;
    80003d0e:	4501                	li	a0,0
}
    80003d10:	8082                	ret

0000000080003d12 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003d12:	0ac52783          	lw	a5,172(a0)
    80003d16:	0ed7ee63          	bltu	a5,a3,80003e12 <writei+0x100>
{
    80003d1a:	7159                	addi	sp,sp,-112
    80003d1c:	f486                	sd	ra,104(sp)
    80003d1e:	f0a2                	sd	s0,96(sp)
    80003d20:	e8ca                	sd	s2,80(sp)
    80003d22:	e0d2                	sd	s4,64(sp)
    80003d24:	fc56                	sd	s5,56(sp)
    80003d26:	f85a                	sd	s6,48(sp)
    80003d28:	f45e                	sd	s7,40(sp)
    80003d2a:	1880                	addi	s0,sp,112
    80003d2c:	8aaa                	mv	s5,a0
    80003d2e:	8bae                	mv	s7,a1
    80003d30:	8a32                	mv	s4,a2
    80003d32:	8936                	mv	s2,a3
    80003d34:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003d36:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003d3a:	00043737          	lui	a4,0x43
    80003d3e:	0cf76c63          	bltu	a4,a5,80003e16 <writei+0x104>
    80003d42:	0cd7ea63          	bltu	a5,a3,80003e16 <writei+0x104>
    80003d46:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003d48:	0a0b0d63          	beqz	s6,80003e02 <writei+0xf0>
    80003d4c:	eca6                	sd	s1,88(sp)
    80003d4e:	f062                	sd	s8,32(sp)
    80003d50:	ec66                	sd	s9,24(sp)
    80003d52:	e86a                	sd	s10,16(sp)
    80003d54:	e46e                	sd	s11,8(sp)
    80003d56:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003d58:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003d5c:	5c7d                	li	s8,-1
    80003d5e:	a825                	j	80003d96 <writei+0x84>
    80003d60:	020d1d93          	slli	s11,s10,0x20
    80003d64:	020ddd93          	srli	s11,s11,0x20
    80003d68:	0b848513          	addi	a0,s1,184
    80003d6c:	86ee                	mv	a3,s11
    80003d6e:	8652                	mv	a2,s4
    80003d70:	85de                	mv	a1,s7
    80003d72:	953e                	add	a0,a0,a5
    80003d74:	f00fe0ef          	jal	80002474 <either_copyin>
    80003d78:	05850663          	beq	a0,s8,80003dc4 <writei+0xb2>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003d7c:	8526                	mv	a0,s1
    80003d7e:	6fa000ef          	jal	80004478 <log_write>
    brelse(bp);
    80003d82:	8526                	mv	a0,s1
    80003d84:	c92ff0ef          	jal	80003216 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003d88:	013d09bb          	addw	s3,s10,s3
    80003d8c:	012d093b          	addw	s2,s10,s2
    80003d90:	9a6e                	add	s4,s4,s11
    80003d92:	0369ff63          	bgeu	s3,s6,80003dd0 <writei+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80003d96:	00a9559b          	srliw	a1,s2,0xa
    80003d9a:	8556                	mv	a0,s5
    80003d9c:	ee4ff0ef          	jal	80003480 <bmap>
    80003da0:	85aa                	mv	a1,a0
    if (addr == 0)
    80003da2:	c51d                	beqz	a0,80003dd0 <writei+0xbe>
    bp = bread(ip->dev, addr);
    80003da4:	000aa503          	lw	a0,0(s5)
    80003da8:	b5eff0ef          	jal	80003106 <bread>
    80003dac:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003dae:	3ff97793          	andi	a5,s2,1023
    80003db2:	40fc873b          	subw	a4,s9,a5
    80003db6:	413b06bb          	subw	a3,s6,s3
    80003dba:	8d3a                	mv	s10,a4
    80003dbc:	fae6f2e3          	bgeu	a3,a4,80003d60 <writei+0x4e>
    80003dc0:	8d36                	mv	s10,a3
    80003dc2:	bf79                	j	80003d60 <writei+0x4e>
      log_write(bp);
    80003dc4:	8526                	mv	a0,s1
    80003dc6:	6b2000ef          	jal	80004478 <log_write>
      brelse(bp);
    80003dca:	8526                	mv	a0,s1
    80003dcc:	c4aff0ef          	jal	80003216 <brelse>
  }

  if (off > ip->size)
    80003dd0:	0acaa783          	lw	a5,172(s5)
    80003dd4:	0327f963          	bgeu	a5,s2,80003e06 <writei+0xf4>
    ip->size = off;
    80003dd8:	0b2aa623          	sw	s2,172(s5)
    80003ddc:	64e6                	ld	s1,88(sp)
    80003dde:	7c02                	ld	s8,32(sp)
    80003de0:	6ce2                	ld	s9,24(sp)
    80003de2:	6d42                	ld	s10,16(sp)
    80003de4:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003de6:	8556                	mv	a0,s5
    80003de8:	917ff0ef          	jal	800036fe <iupdate>

  return tot;
    80003dec:	854e                	mv	a0,s3
    80003dee:	69a6                	ld	s3,72(sp)
}
    80003df0:	70a6                	ld	ra,104(sp)
    80003df2:	7406                	ld	s0,96(sp)
    80003df4:	6946                	ld	s2,80(sp)
    80003df6:	6a06                	ld	s4,64(sp)
    80003df8:	7ae2                	ld	s5,56(sp)
    80003dfa:	7b42                	ld	s6,48(sp)
    80003dfc:	7ba2                	ld	s7,40(sp)
    80003dfe:	6165                	addi	sp,sp,112
    80003e00:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003e02:	89da                	mv	s3,s6
    80003e04:	b7cd                	j	80003de6 <writei+0xd4>
    80003e06:	64e6                	ld	s1,88(sp)
    80003e08:	7c02                	ld	s8,32(sp)
    80003e0a:	6ce2                	ld	s9,24(sp)
    80003e0c:	6d42                	ld	s10,16(sp)
    80003e0e:	6da2                	ld	s11,8(sp)
    80003e10:	bfd9                	j	80003de6 <writei+0xd4>
    return -1;
    80003e12:	557d                	li	a0,-1
}
    80003e14:	8082                	ret
    return -1;
    80003e16:	557d                	li	a0,-1
    80003e18:	bfe1                	j	80003df0 <writei+0xde>

0000000080003e1a <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003e1a:	1141                	addi	sp,sp,-16
    80003e1c:	e406                	sd	ra,8(sp)
    80003e1e:	e022                	sd	s0,0(sp)
    80003e20:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003e22:	4639                	li	a2,14
    80003e24:	84cfd0ef          	jal	80000e70 <strncmp>
}
    80003e28:	60a2                	ld	ra,8(sp)
    80003e2a:	6402                	ld	s0,0(sp)
    80003e2c:	0141                	addi	sp,sp,16
    80003e2e:	8082                	ret

0000000080003e30 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003e30:	711d                	addi	sp,sp,-96
    80003e32:	ec86                	sd	ra,88(sp)
    80003e34:	e8a2                	sd	s0,80(sp)
    80003e36:	e4a6                	sd	s1,72(sp)
    80003e38:	e0ca                	sd	s2,64(sp)
    80003e3a:	fc4e                	sd	s3,56(sp)
    80003e3c:	f852                	sd	s4,48(sp)
    80003e3e:	f456                	sd	s5,40(sp)
    80003e40:	f05a                	sd	s6,32(sp)
    80003e42:	ec5e                	sd	s7,24(sp)
    80003e44:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003e46:	0a451703          	lh	a4,164(a0)
    80003e4a:	4785                	li	a5,1
    80003e4c:	02f71063          	bne	a4,a5,80003e6c <dirlookup+0x3c>
    80003e50:	892a                	mv	s2,a0
    80003e52:	8aae                	mv	s5,a1
    80003e54:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003e56:	0ac52783          	lw	a5,172(a0)
    80003e5a:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003e5c:	fa040a13          	addi	s4,s0,-96
    80003e60:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003e62:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003e66:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003e68:	e39d                	bnez	a5,80003e8e <dirlookup+0x5e>
    80003e6a:	a8b9                	j	80003ec8 <dirlookup+0x98>
    panic("dirlookup not DIR");
    80003e6c:	00005517          	auipc	a0,0x5
    80003e70:	65c50513          	addi	a0,a0,1628 # 800094c8 <etext+0x4c8>
    80003e74:	9e3fc0ef          	jal	80000856 <panic>
      panic("dirlookup read");
    80003e78:	00005517          	auipc	a0,0x5
    80003e7c:	66850513          	addi	a0,a0,1640 # 800094e0 <etext+0x4e0>
    80003e80:	9d7fc0ef          	jal	80000856 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003e84:	24c1                	addiw	s1,s1,16
    80003e86:	0ac92783          	lw	a5,172(s2)
    80003e8a:	02f4fe63          	bgeu	s1,a5,80003ec6 <dirlookup+0x96>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003e8e:	874e                	mv	a4,s3
    80003e90:	86a6                	mv	a3,s1
    80003e92:	8652                	mv	a2,s4
    80003e94:	4581                	li	a1,0
    80003e96:	854a                	mv	a0,s2
    80003e98:	d87ff0ef          	jal	80003c1e <readi>
    80003e9c:	fd351ee3          	bne	a0,s3,80003e78 <dirlookup+0x48>
    if (de.inum == 0)
    80003ea0:	fa045783          	lhu	a5,-96(s0)
    80003ea4:	d3e5                	beqz	a5,80003e84 <dirlookup+0x54>
    if (namecmp(name, de.name) == 0) {
    80003ea6:	85da                	mv	a1,s6
    80003ea8:	8556                	mv	a0,s5
    80003eaa:	f71ff0ef          	jal	80003e1a <namecmp>
    80003eae:	f979                	bnez	a0,80003e84 <dirlookup+0x54>
      if (poff)
    80003eb0:	000b8463          	beqz	s7,80003eb8 <dirlookup+0x88>
        *poff = off;
    80003eb4:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003eb8:	fa045583          	lhu	a1,-96(s0)
    80003ebc:	00092503          	lw	a0,0(s2)
    80003ec0:	e80ff0ef          	jal	80003540 <iget>
    80003ec4:	a011                	j	80003ec8 <dirlookup+0x98>
  return 0;
    80003ec6:	4501                	li	a0,0
}
    80003ec8:	60e6                	ld	ra,88(sp)
    80003eca:	6446                	ld	s0,80(sp)
    80003ecc:	64a6                	ld	s1,72(sp)
    80003ece:	6906                	ld	s2,64(sp)
    80003ed0:	79e2                	ld	s3,56(sp)
    80003ed2:	7a42                	ld	s4,48(sp)
    80003ed4:	7aa2                	ld	s5,40(sp)
    80003ed6:	7b02                	ld	s6,32(sp)
    80003ed8:	6be2                	ld	s7,24(sp)
    80003eda:	6125                	addi	sp,sp,96
    80003edc:	8082                	ret

0000000080003ede <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80003ede:	711d                	addi	sp,sp,-96
    80003ee0:	ec86                	sd	ra,88(sp)
    80003ee2:	e8a2                	sd	s0,80(sp)
    80003ee4:	e4a6                	sd	s1,72(sp)
    80003ee6:	e0ca                	sd	s2,64(sp)
    80003ee8:	fc4e                	sd	s3,56(sp)
    80003eea:	f852                	sd	s4,48(sp)
    80003eec:	f456                	sd	s5,40(sp)
    80003eee:	f05a                	sd	s6,32(sp)
    80003ef0:	ec5e                	sd	s7,24(sp)
    80003ef2:	e862                	sd	s8,16(sp)
    80003ef4:	e466                	sd	s9,8(sp)
    80003ef6:	e06a                	sd	s10,0(sp)
    80003ef8:	1080                	addi	s0,sp,96
    80003efa:	84aa                	mv	s1,a0
    80003efc:	8b2e                	mv	s6,a1
    80003efe:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80003f00:	00054703          	lbu	a4,0(a0)
    80003f04:	02f00793          	li	a5,47
    80003f08:	00f70f63          	beq	a4,a5,80003f26 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003f0c:	af9fd0ef          	jal	80001a04 <myproc>
    80003f10:	18053503          	ld	a0,384(a0)
    80003f14:	87bff0ef          	jal	8000378e <idup>
    80003f18:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003f1a:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80003f1e:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003f20:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003f22:	4b85                	li	s7,1
    80003f24:	a07d                	j	80003fd2 <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80003f26:	4585                	li	a1,1
    80003f28:	852e                	mv	a0,a1
    80003f2a:	e16ff0ef          	jal	80003540 <iget>
    80003f2e:	8a2a                	mv	s4,a0
    80003f30:	b7ed                	j	80003f1a <namex+0x3c>
      iunlockput(ip);
    80003f32:	8552                	mv	a0,s4
    80003f34:	b65ff0ef          	jal	80003a98 <iunlockput>
      return 0;
    80003f38:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003f3a:	8552                	mv	a0,s4
    80003f3c:	60e6                	ld	ra,88(sp)
    80003f3e:	6446                	ld	s0,80(sp)
    80003f40:	64a6                	ld	s1,72(sp)
    80003f42:	6906                	ld	s2,64(sp)
    80003f44:	79e2                	ld	s3,56(sp)
    80003f46:	7a42                	ld	s4,48(sp)
    80003f48:	7aa2                	ld	s5,40(sp)
    80003f4a:	7b02                	ld	s6,32(sp)
    80003f4c:	6be2                	ld	s7,24(sp)
    80003f4e:	6c42                	ld	s8,16(sp)
    80003f50:	6ca2                	ld	s9,8(sp)
    80003f52:	6d02                	ld	s10,0(sp)
    80003f54:	6125                	addi	sp,sp,96
    80003f56:	8082                	ret
      iunlockput(ip);
    80003f58:	8552                	mv	a0,s4
    80003f5a:	b3fff0ef          	jal	80003a98 <iunlockput>
      return 0;
    80003f5e:	4a01                	li	s4,0
    80003f60:	bfe9                	j	80003f3a <namex+0x5c>
      iunlock(ip);
    80003f62:	8552                	mv	a0,s4
    80003f64:	925ff0ef          	jal	80003888 <iunlock>
      return ip;
    80003f68:	bfc9                	j	80003f3a <namex+0x5c>
      iunlockput(ip);
    80003f6a:	8552                	mv	a0,s4
    80003f6c:	b2dff0ef          	jal	80003a98 <iunlockput>
      return 0;
    80003f70:	8a4a                	mv	s4,s2
    80003f72:	b7e1                	j	80003f3a <namex+0x5c>
  while (*path != '/' && *path != 0)
    80003f74:	8926                	mv	s2,s1
  len = path - s;
    80003f76:	4d01                	li	s10,0
    80003f78:	4601                	li	a2,0
    memmove(name, s, len);
    80003f7a:	2601                	sext.w	a2,a2
    80003f7c:	85a6                	mv	a1,s1
    80003f7e:	8556                	mv	a0,s5
    80003f80:	e7dfc0ef          	jal	80000dfc <memmove>
    name[len] = 0;
    80003f84:	9d56                	add	s10,s10,s5
    80003f86:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffc9ba8>
  while (*path == '/')
    80003f8a:	00094783          	lbu	a5,0(s2)
    80003f8e:	09379b63          	bne	a5,s3,80004024 <namex+0x146>
    80003f92:	84ca                	mv	s1,s2
    path++;
    80003f94:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003f96:	0004c783          	lbu	a5,0(s1)
    80003f9a:	ff378de3          	beq	a5,s3,80003f94 <namex+0xb6>
    ilock(ip);
    80003f9e:	8552                	mv	a0,s4
    80003fa0:	825ff0ef          	jal	800037c4 <ilock>
    if (ip->type != T_DIR) {
    80003fa4:	0a4a1783          	lh	a5,164(s4)
    80003fa8:	f97795e3          	bne	a5,s7,80003f32 <namex+0x54>
    if (ip->nlink == 0) {
    80003fac:	0aaa1783          	lh	a5,170(s4)
    80003fb0:	d7c5                	beqz	a5,80003f58 <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80003fb2:	000b0563          	beqz	s6,80003fbc <namex+0xde>
    80003fb6:	0004c783          	lbu	a5,0(s1)
    80003fba:	d7c5                	beqz	a5,80003f62 <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003fbc:	4601                	li	a2,0
    80003fbe:	85d6                	mv	a1,s5
    80003fc0:	8552                	mv	a0,s4
    80003fc2:	e6fff0ef          	jal	80003e30 <dirlookup>
    80003fc6:	892a                	mv	s2,a0
    80003fc8:	d14d                	beqz	a0,80003f6a <namex+0x8c>
    iunlockput(ip);
    80003fca:	8552                	mv	a0,s4
    80003fcc:	acdff0ef          	jal	80003a98 <iunlockput>
    ip = next;
    80003fd0:	8a4a                	mv	s4,s2
  while (*path == '/')
    80003fd2:	0004c783          	lbu	a5,0(s1)
    80003fd6:	01379763          	bne	a5,s3,80003fe4 <namex+0x106>
    path++;
    80003fda:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003fdc:	0004c783          	lbu	a5,0(s1)
    80003fe0:	ff378de3          	beq	a5,s3,80003fda <namex+0xfc>
  if (*path == 0)
    80003fe4:	c7a1                	beqz	a5,8000402c <namex+0x14e>
  while (*path != '/' && *path != 0)
    80003fe6:	0004c783          	lbu	a5,0(s1)
    80003fea:	fd178713          	addi	a4,a5,-47
    80003fee:	d359                	beqz	a4,80003f74 <namex+0x96>
    80003ff0:	d3d1                	beqz	a5,80003f74 <namex+0x96>
    80003ff2:	8926                	mv	s2,s1
    path++;
    80003ff4:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80003ff6:	00094783          	lbu	a5,0(s2)
    80003ffa:	fd178713          	addi	a4,a5,-47
    80003ffe:	c311                	beqz	a4,80004002 <namex+0x124>
    80004000:	fbf5                	bnez	a5,80003ff4 <namex+0x116>
  len = path - s;
    80004002:	40990633          	sub	a2,s2,s1
    80004006:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    8000400a:	f7ac58e3          	bge	s8,s10,80003f7a <namex+0x9c>
    memmove(name, s, DIRSIZ);
    8000400e:	8666                	mv	a2,s9
    80004010:	85a6                	mv	a1,s1
    80004012:	8556                	mv	a0,s5
    80004014:	de9fc0ef          	jal	80000dfc <memmove>
  while (*path == '/')
    80004018:	00094783          	lbu	a5,0(s2)
    8000401c:	84ca                	mv	s1,s2
    8000401e:	f7378be3          	beq	a5,s3,80003f94 <namex+0xb6>
    80004022:	bfb5                	j	80003f9e <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80004024:	00090463          	beqz	s2,8000402c <namex+0x14e>
    80004028:	84ca                	mv	s1,s2
    8000402a:	bf95                	j	80003f9e <namex+0xc0>
  if (nameiparent) {
    8000402c:	f00b07e3          	beqz	s6,80003f3a <namex+0x5c>
    iput(ip);
    80004030:	8552                	mv	a0,s4
    80004032:	993ff0ef          	jal	800039c4 <iput>
    return 0;
    80004036:	4a01                	li	s4,0
    80004038:	b709                	j	80003f3a <namex+0x5c>

000000008000403a <dirlink>:
{
    8000403a:	715d                	addi	sp,sp,-80
    8000403c:	e486                	sd	ra,72(sp)
    8000403e:	e0a2                	sd	s0,64(sp)
    80004040:	f84a                	sd	s2,48(sp)
    80004042:	ec56                	sd	s5,24(sp)
    80004044:	e85a                	sd	s6,16(sp)
    80004046:	0880                	addi	s0,sp,80
    80004048:	892a                	mv	s2,a0
    8000404a:	8aae                	mv	s5,a1
    8000404c:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    8000404e:	4601                	li	a2,0
    80004050:	de1ff0ef          	jal	80003e30 <dirlookup>
    80004054:	ed1d                	bnez	a0,80004092 <dirlink+0x58>
    80004056:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80004058:	0ac92483          	lw	s1,172(s2)
    8000405c:	c4b9                	beqz	s1,800040aa <dirlink+0x70>
    8000405e:	f44e                	sd	s3,40(sp)
    80004060:	f052                	sd	s4,32(sp)
    80004062:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004064:	fb040a13          	addi	s4,s0,-80
    80004068:	49c1                	li	s3,16
    8000406a:	874e                	mv	a4,s3
    8000406c:	86a6                	mv	a3,s1
    8000406e:	8652                	mv	a2,s4
    80004070:	4581                	li	a1,0
    80004072:	854a                	mv	a0,s2
    80004074:	babff0ef          	jal	80003c1e <readi>
    80004078:	03351163          	bne	a0,s3,8000409a <dirlink+0x60>
    if (de.inum == 0)
    8000407c:	fb045783          	lhu	a5,-80(s0)
    80004080:	c39d                	beqz	a5,800040a6 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80004082:	24c1                	addiw	s1,s1,16
    80004084:	0ac92783          	lw	a5,172(s2)
    80004088:	fef4e1e3          	bltu	s1,a5,8000406a <dirlink+0x30>
    8000408c:	79a2                	ld	s3,40(sp)
    8000408e:	7a02                	ld	s4,32(sp)
    80004090:	a829                	j	800040aa <dirlink+0x70>
    iput(ip);
    80004092:	933ff0ef          	jal	800039c4 <iput>
    return -1;
    80004096:	557d                	li	a0,-1
    80004098:	a83d                	j	800040d6 <dirlink+0x9c>
      panic("dirlink read");
    8000409a:	00005517          	auipc	a0,0x5
    8000409e:	45650513          	addi	a0,a0,1110 # 800094f0 <etext+0x4f0>
    800040a2:	fb4fc0ef          	jal	80000856 <panic>
    800040a6:	79a2                	ld	s3,40(sp)
    800040a8:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    800040aa:	4639                	li	a2,14
    800040ac:	85d6                	mv	a1,s5
    800040ae:	fb240513          	addi	a0,s0,-78
    800040b2:	df9fc0ef          	jal	80000eaa <strncpy>
  de.inum = inum;
    800040b6:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800040ba:	4741                	li	a4,16
    800040bc:	86a6                	mv	a3,s1
    800040be:	fb040613          	addi	a2,s0,-80
    800040c2:	4581                	li	a1,0
    800040c4:	854a                	mv	a0,s2
    800040c6:	c4dff0ef          	jal	80003d12 <writei>
    800040ca:	1541                	addi	a0,a0,-16
    800040cc:	00a03533          	snez	a0,a0
    800040d0:	40a0053b          	negw	a0,a0
    800040d4:	74e2                	ld	s1,56(sp)
}
    800040d6:	60a6                	ld	ra,72(sp)
    800040d8:	6406                	ld	s0,64(sp)
    800040da:	7942                	ld	s2,48(sp)
    800040dc:	6ae2                	ld	s5,24(sp)
    800040de:	6b42                	ld	s6,16(sp)
    800040e0:	6161                	addi	sp,sp,80
    800040e2:	8082                	ret

00000000800040e4 <namei>:

struct inode *
namei(char *path)
{
    800040e4:	1101                	addi	sp,sp,-32
    800040e6:	ec06                	sd	ra,24(sp)
    800040e8:	e822                	sd	s0,16(sp)
    800040ea:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    800040ec:	fe040613          	addi	a2,s0,-32
    800040f0:	4581                	li	a1,0
    800040f2:	dedff0ef          	jal	80003ede <namex>
}
    800040f6:	60e2                	ld	ra,24(sp)
    800040f8:	6442                	ld	s0,16(sp)
    800040fa:	6105                	addi	sp,sp,32
    800040fc:	8082                	ret

00000000800040fe <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    800040fe:	1141                	addi	sp,sp,-16
    80004100:	e406                	sd	ra,8(sp)
    80004102:	e022                	sd	s0,0(sp)
    80004104:	0800                	addi	s0,sp,16
    80004106:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80004108:	4585                	li	a1,1
    8000410a:	dd5ff0ef          	jal	80003ede <namex>
}
    8000410e:	60a2                	ld	ra,8(sp)
    80004110:	6402                	ld	s0,0(sp)
    80004112:	0141                	addi	sp,sp,16
    80004114:	8082                	ret

0000000080004116 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80004116:	1101                	addi	sp,sp,-32
    80004118:	ec06                	sd	ra,24(sp)
    8000411a:	e822                	sd	s0,16(sp)
    8000411c:	e426                	sd	s1,8(sp)
    8000411e:	e04a                	sd	s2,0(sp)
    80004120:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80004122:	00025917          	auipc	s2,0x25
    80004126:	bf690913          	addi	s2,s2,-1034 # 80028d18 <log>
    8000412a:	04892583          	lw	a1,72(s2)
    8000412e:	05492503          	lw	a0,84(s2)
    80004132:	fd5fe0ef          	jal	80003106 <bread>
    80004136:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80004138:	05c92603          	lw	a2,92(s2)
    8000413c:	0ac52c23          	sw	a2,184(a0)
  for (i = 0; i < log.lh.n; i++) {
    80004140:	02c05063          	blez	a2,80004160 <write_head+0x4a>
    80004144:	00025717          	auipc	a4,0x25
    80004148:	c3470713          	addi	a4,a4,-972 # 80028d78 <log+0x60>
    8000414c:	87aa                	mv	a5,a0
    8000414e:	060a                	slli	a2,a2,0x2
    80004150:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80004152:	4314                	lw	a3,0(a4)
    80004154:	0ad7ae23          	sw	a3,188(a5)
  for (i = 0; i < log.lh.n; i++) {
    80004158:	0711                	addi	a4,a4,4
    8000415a:	0791                	addi	a5,a5,4
    8000415c:	fec79be3          	bne	a5,a2,80004152 <write_head+0x3c>
  }
  bwrite(buf);
    80004160:	8526                	mv	a0,s1
    80004162:	882ff0ef          	jal	800031e4 <bwrite>
  brelse(buf);
    80004166:	8526                	mv	a0,s1
    80004168:	8aeff0ef          	jal	80003216 <brelse>
}
    8000416c:	60e2                	ld	ra,24(sp)
    8000416e:	6442                	ld	s0,16(sp)
    80004170:	64a2                	ld	s1,8(sp)
    80004172:	6902                	ld	s2,0(sp)
    80004174:	6105                	addi	sp,sp,32
    80004176:	8082                	ret

0000000080004178 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004178:	00025797          	auipc	a5,0x25
    8000417c:	bfc7a783          	lw	a5,-1028(a5) # 80028d74 <log+0x5c>
    80004180:	0cf05163          	blez	a5,80004242 <install_trans+0xca>
{
    80004184:	715d                	addi	sp,sp,-80
    80004186:	e486                	sd	ra,72(sp)
    80004188:	e0a2                	sd	s0,64(sp)
    8000418a:	fc26                	sd	s1,56(sp)
    8000418c:	f84a                	sd	s2,48(sp)
    8000418e:	f44e                	sd	s3,40(sp)
    80004190:	f052                	sd	s4,32(sp)
    80004192:	ec56                	sd	s5,24(sp)
    80004194:	e85a                	sd	s6,16(sp)
    80004196:	e45e                	sd	s7,8(sp)
    80004198:	e062                	sd	s8,0(sp)
    8000419a:	0880                	addi	s0,sp,80
    8000419c:	8b2a                	mv	s6,a0
    8000419e:	00025a97          	auipc	s5,0x25
    800041a2:	bdaa8a93          	addi	s5,s5,-1062 # 80028d78 <log+0x60>
  for (tail = 0; tail < log.lh.n; tail++) {
    800041a6:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800041a8:	00005c17          	auipc	s8,0x5
    800041ac:	358c0c13          	addi	s8,s8,856 # 80009500 <etext+0x500>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    800041b0:	00025a17          	auipc	s4,0x25
    800041b4:	b68a0a13          	addi	s4,s4,-1176 # 80028d18 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    800041b8:	40000b93          	li	s7,1024
    800041bc:	a025                	j	800041e4 <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800041be:	000aa603          	lw	a2,0(s5)
    800041c2:	85ce                	mv	a1,s3
    800041c4:	8562                	mv	a0,s8
    800041c6:	b66fc0ef          	jal	8000052c <printk>
    800041ca:	a839                	j	800041e8 <install_trans+0x70>
    brelse(lbuf);
    800041cc:	854a                	mv	a0,s2
    800041ce:	848ff0ef          	jal	80003216 <brelse>
    brelse(dbuf);
    800041d2:	8526                	mv	a0,s1
    800041d4:	842ff0ef          	jal	80003216 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800041d8:	2985                	addiw	s3,s3,1
    800041da:	0a91                	addi	s5,s5,4
    800041dc:	05ca2783          	lw	a5,92(s4)
    800041e0:	04f9d563          	bge	s3,a5,8000422a <install_trans+0xb2>
    if (recovering) {
    800041e4:	fc0b1de3          	bnez	s6,800041be <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    800041e8:	048a2583          	lw	a1,72(s4)
    800041ec:	013585bb          	addw	a1,a1,s3
    800041f0:	2585                	addiw	a1,a1,1
    800041f2:	054a2503          	lw	a0,84(s4)
    800041f6:	f11fe0ef          	jal	80003106 <bread>
    800041fa:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    800041fc:	000aa583          	lw	a1,0(s5)
    80004200:	054a2503          	lw	a0,84(s4)
    80004204:	f03fe0ef          	jal	80003106 <bread>
    80004208:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    8000420a:	865e                	mv	a2,s7
    8000420c:	0b890593          	addi	a1,s2,184
    80004210:	0b850513          	addi	a0,a0,184
    80004214:	be9fc0ef          	jal	80000dfc <memmove>
    bwrite(dbuf);                           // write dst to disk
    80004218:	8526                	mv	a0,s1
    8000421a:	fcbfe0ef          	jal	800031e4 <bwrite>
    if (recovering == 0)
    8000421e:	fa0b17e3          	bnez	s6,800041cc <install_trans+0x54>
      bunpin(dbuf);
    80004222:	8526                	mv	a0,s1
    80004224:	8b2ff0ef          	jal	800032d6 <bunpin>
    80004228:	b755                	j	800041cc <install_trans+0x54>
}
    8000422a:	60a6                	ld	ra,72(sp)
    8000422c:	6406                	ld	s0,64(sp)
    8000422e:	74e2                	ld	s1,56(sp)
    80004230:	7942                	ld	s2,48(sp)
    80004232:	79a2                	ld	s3,40(sp)
    80004234:	7a02                	ld	s4,32(sp)
    80004236:	6ae2                	ld	s5,24(sp)
    80004238:	6b42                	ld	s6,16(sp)
    8000423a:	6ba2                	ld	s7,8(sp)
    8000423c:	6c02                	ld	s8,0(sp)
    8000423e:	6161                	addi	sp,sp,80
    80004240:	8082                	ret
    80004242:	8082                	ret

0000000080004244 <initlog>:
{
    80004244:	7179                	addi	sp,sp,-48
    80004246:	f406                	sd	ra,40(sp)
    80004248:	f022                	sd	s0,32(sp)
    8000424a:	ec26                	sd	s1,24(sp)
    8000424c:	e84a                	sd	s2,16(sp)
    8000424e:	e44e                	sd	s3,8(sp)
    80004250:	1800                	addi	s0,sp,48
    80004252:	84aa                	mv	s1,a0
    80004254:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80004256:	00025917          	auipc	s2,0x25
    8000425a:	ac290913          	addi	s2,s2,-1342 # 80028d18 <log>
    8000425e:	00005597          	auipc	a1,0x5
    80004262:	2c258593          	addi	a1,a1,706 # 80009520 <etext+0x520>
    80004266:	854a                	mv	a0,s2
    80004268:	963fc0ef          	jal	80000bca <initlock>
  log.start = sb->logstart;
    8000426c:	0149a583          	lw	a1,20(s3)
    80004270:	04b92423          	sw	a1,72(s2)
  log.dev = dev;
    80004274:	04992a23          	sw	s1,84(s2)
  struct buf *buf = bread(log.dev, log.start);
    80004278:	8526                	mv	a0,s1
    8000427a:	e8dfe0ef          	jal	80003106 <bread>
  log.lh.n = lh->n;
    8000427e:	0b852603          	lw	a2,184(a0)
    80004282:	04c92e23          	sw	a2,92(s2)
  for (i = 0; i < log.lh.n; i++) {
    80004286:	02c05063          	blez	a2,800042a6 <initlog+0x62>
    8000428a:	87aa                	mv	a5,a0
    8000428c:	00025717          	auipc	a4,0x25
    80004290:	aec70713          	addi	a4,a4,-1300 # 80028d78 <log+0x60>
    80004294:	060a                	slli	a2,a2,0x2
    80004296:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004298:	0bc7a683          	lw	a3,188(a5)
    8000429c:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    8000429e:	0791                	addi	a5,a5,4
    800042a0:	0711                	addi	a4,a4,4
    800042a2:	fec79be3          	bne	a5,a2,80004298 <initlog+0x54>
  brelse(buf);
    800042a6:	f71fe0ef          	jal	80003216 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    800042aa:	4505                	li	a0,1
    800042ac:	ecdff0ef          	jal	80004178 <install_trans>
  log.lh.n = 0;
    800042b0:	00025797          	auipc	a5,0x25
    800042b4:	ac07a223          	sw	zero,-1340(a5) # 80028d74 <log+0x5c>
  write_head(); // clear the log
    800042b8:	e5fff0ef          	jal	80004116 <write_head>
}
    800042bc:	70a2                	ld	ra,40(sp)
    800042be:	7402                	ld	s0,32(sp)
    800042c0:	64e2                	ld	s1,24(sp)
    800042c2:	6942                	ld	s2,16(sp)
    800042c4:	69a2                	ld	s3,8(sp)
    800042c6:	6145                	addi	sp,sp,48
    800042c8:	8082                	ret

00000000800042ca <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    800042ca:	1101                	addi	sp,sp,-32
    800042cc:	ec06                	sd	ra,24(sp)
    800042ce:	e822                	sd	s0,16(sp)
    800042d0:	e426                	sd	s1,8(sp)
    800042d2:	e04a                	sd	s2,0(sp)
    800042d4:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800042d6:	00025517          	auipc	a0,0x25
    800042da:	a4250513          	addi	a0,a0,-1470 # 80028d18 <log>
    800042de:	9abfc0ef          	jal	80000c88 <acquire>
  while (1) {
    if (log.committing) {
    800042e2:	00025497          	auipc	s1,0x25
    800042e6:	a3648493          	addi	s1,s1,-1482 # 80028d18 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    800042ea:	4979                	li	s2,30
    800042ec:	a821                	j	80004304 <begin_op+0x3a>
      sleep_prepare(&log);
    800042ee:	8526                	mv	a0,s1
    800042f0:	d8bfd0ef          	jal	8000207a <sleep_prepare>
      release(&log.lock);
    800042f4:	8526                	mv	a0,s1
    800042f6:	a5ffc0ef          	jal	80000d54 <release>
      sleep();
    800042fa:	dbdfd0ef          	jal	800020b6 <sleep>
      acquire(&log.lock);
    800042fe:	8526                	mv	a0,s1
    80004300:	989fc0ef          	jal	80000c88 <acquire>
    if (log.committing) {
    80004304:	48bc                	lw	a5,80(s1)
    80004306:	f7e5                	bnez	a5,800042ee <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80004308:	44f8                	lw	a4,76(s1)
    8000430a:	2705                	addiw	a4,a4,1
    8000430c:	0027179b          	slliw	a5,a4,0x2
    80004310:	9fb9                	addw	a5,a5,a4
    80004312:	0017979b          	slliw	a5,a5,0x1
    80004316:	4cf4                	lw	a3,92(s1)
    80004318:	9fb5                	addw	a5,a5,a3
    8000431a:	00f95e63          	bge	s2,a5,80004336 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    8000431e:	8526                	mv	a0,s1
    80004320:	d5bfd0ef          	jal	8000207a <sleep_prepare>
      release(&log.lock);
    80004324:	8526                	mv	a0,s1
    80004326:	a2ffc0ef          	jal	80000d54 <release>
      sleep();
    8000432a:	d8dfd0ef          	jal	800020b6 <sleep>
      acquire(&log.lock);
    8000432e:	8526                	mv	a0,s1
    80004330:	959fc0ef          	jal	80000c88 <acquire>
    80004334:	bfc1                	j	80004304 <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80004336:	00025797          	auipc	a5,0x25
    8000433a:	a2e7a723          	sw	a4,-1490(a5) # 80028d64 <log+0x4c>
      release(&log.lock);
    8000433e:	00025517          	auipc	a0,0x25
    80004342:	9da50513          	addi	a0,a0,-1574 # 80028d18 <log>
    80004346:	a0ffc0ef          	jal	80000d54 <release>
      break;
    }
  }
}
    8000434a:	60e2                	ld	ra,24(sp)
    8000434c:	6442                	ld	s0,16(sp)
    8000434e:	64a2                	ld	s1,8(sp)
    80004350:	6902                	ld	s2,0(sp)
    80004352:	6105                	addi	sp,sp,32
    80004354:	8082                	ret

0000000080004356 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80004356:	7139                	addi	sp,sp,-64
    80004358:	fc06                	sd	ra,56(sp)
    8000435a:	f822                	sd	s0,48(sp)
    8000435c:	f426                	sd	s1,40(sp)
    8000435e:	f04a                	sd	s2,32(sp)
    80004360:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80004362:	00025497          	auipc	s1,0x25
    80004366:	9b648493          	addi	s1,s1,-1610 # 80028d18 <log>
    8000436a:	8526                	mv	a0,s1
    8000436c:	91dfc0ef          	jal	80000c88 <acquire>
  log.outstanding -= 1;
    80004370:	44fc                	lw	a5,76(s1)
    80004372:	37fd                	addiw	a5,a5,-1
    80004374:	893e                	mv	s2,a5
    80004376:	c4fc                	sw	a5,76(s1)
  if (log.committing)
    80004378:	48bc                	lw	a5,80(s1)
    8000437a:	e3b1                	bnez	a5,800043be <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    8000437c:	04091a63          	bnez	s2,800043d0 <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    80004380:	00025497          	auipc	s1,0x25
    80004384:	99848493          	addi	s1,s1,-1640 # 80028d18 <log>
    80004388:	4785                	li	a5,1
    8000438a:	c8bc                	sw	a5,80(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    8000438c:	8526                	mv	a0,s1
    8000438e:	9c7fc0ef          	jal	80000d54 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80004392:	4cfc                	lw	a5,92(s1)
    80004394:	06f04063          	bgtz	a5,800043f4 <end_op+0x9e>
    acquire(&log.lock);
    80004398:	00025497          	auipc	s1,0x25
    8000439c:	98048493          	addi	s1,s1,-1664 # 80028d18 <log>
    800043a0:	8526                	mv	a0,s1
    800043a2:	8e7fc0ef          	jal	80000c88 <acquire>
    log.committing = 0;
    800043a6:	0404a823          	sw	zero,80(s1)
    log.ncommit += 1;
    800043aa:	4cbc                	lw	a5,88(s1)
    800043ac:	2785                	addiw	a5,a5,1
    800043ae:	ccbc                	sw	a5,88(s1)
    wakeup(&log);
    800043b0:	8526                	mv	a0,s1
    800043b2:	d35fd0ef          	jal	800020e6 <wakeup>
    release(&log.lock);
    800043b6:	8526                	mv	a0,s1
    800043b8:	99dfc0ef          	jal	80000d54 <release>
}
    800043bc:	a035                	j	800043e8 <end_op+0x92>
    800043be:	ec4e                	sd	s3,24(sp)
    800043c0:	e852                	sd	s4,16(sp)
    800043c2:	e456                	sd	s5,8(sp)
    panic("log.committing");
    800043c4:	00005517          	auipc	a0,0x5
    800043c8:	16450513          	addi	a0,a0,356 # 80009528 <etext+0x528>
    800043cc:	c8afc0ef          	jal	80000856 <panic>
    wakeup(&log);
    800043d0:	00025517          	auipc	a0,0x25
    800043d4:	94850513          	addi	a0,a0,-1720 # 80028d18 <log>
    800043d8:	d0ffd0ef          	jal	800020e6 <wakeup>
  release(&log.lock);
    800043dc:	00025517          	auipc	a0,0x25
    800043e0:	93c50513          	addi	a0,a0,-1732 # 80028d18 <log>
    800043e4:	971fc0ef          	jal	80000d54 <release>
}
    800043e8:	70e2                	ld	ra,56(sp)
    800043ea:	7442                	ld	s0,48(sp)
    800043ec:	74a2                	ld	s1,40(sp)
    800043ee:	7902                	ld	s2,32(sp)
    800043f0:	6121                	addi	sp,sp,64
    800043f2:	8082                	ret
    800043f4:	ec4e                	sd	s3,24(sp)
    800043f6:	e852                	sd	s4,16(sp)
    800043f8:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    800043fa:	00025a97          	auipc	s5,0x25
    800043fe:	97ea8a93          	addi	s5,s5,-1666 # 80028d78 <log+0x60>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    80004402:	00025a17          	auipc	s4,0x25
    80004406:	916a0a13          	addi	s4,s4,-1770 # 80028d18 <log>
    8000440a:	048a2583          	lw	a1,72(s4)
    8000440e:	012585bb          	addw	a1,a1,s2
    80004412:	2585                	addiw	a1,a1,1
    80004414:	054a2503          	lw	a0,84(s4)
    80004418:	ceffe0ef          	jal	80003106 <bread>
    8000441c:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    8000441e:	000aa583          	lw	a1,0(s5)
    80004422:	054a2503          	lw	a0,84(s4)
    80004426:	ce1fe0ef          	jal	80003106 <bread>
    8000442a:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    8000442c:	40000613          	li	a2,1024
    80004430:	0b850593          	addi	a1,a0,184
    80004434:	0b848513          	addi	a0,s1,184
    80004438:	9c5fc0ef          	jal	80000dfc <memmove>
    bwrite(to); // write the log
    8000443c:	8526                	mv	a0,s1
    8000443e:	da7fe0ef          	jal	800031e4 <bwrite>
    brelse(from);
    80004442:	854e                	mv	a0,s3
    80004444:	dd3fe0ef          	jal	80003216 <brelse>
    brelse(to);
    80004448:	8526                	mv	a0,s1
    8000444a:	dcdfe0ef          	jal	80003216 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000444e:	2905                	addiw	s2,s2,1
    80004450:	0a91                	addi	s5,s5,4
    80004452:	05ca2783          	lw	a5,92(s4)
    80004456:	faf94ae3          	blt	s2,a5,8000440a <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    8000445a:	cbdff0ef          	jal	80004116 <write_head>
    install_trans(0); // Now install writes to home locations
    8000445e:	4501                	li	a0,0
    80004460:	d19ff0ef          	jal	80004178 <install_trans>
    log.lh.n = 0;
    80004464:	00025797          	auipc	a5,0x25
    80004468:	9007a823          	sw	zero,-1776(a5) # 80028d74 <log+0x5c>
    write_head(); // Erase the transaction from the log
    8000446c:	cabff0ef          	jal	80004116 <write_head>
    80004470:	69e2                	ld	s3,24(sp)
    80004472:	6a42                	ld	s4,16(sp)
    80004474:	6aa2                	ld	s5,8(sp)
    80004476:	b70d                	j	80004398 <end_op+0x42>

0000000080004478 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004478:	1101                	addi	sp,sp,-32
    8000447a:	ec06                	sd	ra,24(sp)
    8000447c:	e822                	sd	s0,16(sp)
    8000447e:	e426                	sd	s1,8(sp)
    80004480:	1000                	addi	s0,sp,32
    80004482:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004484:	00025517          	auipc	a0,0x25
    80004488:	89450513          	addi	a0,a0,-1900 # 80028d18 <log>
    8000448c:	ffcfc0ef          	jal	80000c88 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80004490:	00025617          	auipc	a2,0x25
    80004494:	8e462603          	lw	a2,-1820(a2) # 80028d74 <log+0x5c>
    80004498:	47f5                	li	a5,29
    8000449a:	04c7cd63          	blt	a5,a2,800044f4 <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    8000449e:	00025797          	auipc	a5,0x25
    800044a2:	8c67a783          	lw	a5,-1850(a5) # 80028d64 <log+0x4c>
    800044a6:	04f05d63          	blez	a5,80004500 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800044aa:	4781                	li	a5,0
    800044ac:	06c05063          	blez	a2,8000450c <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    800044b0:	44cc                	lw	a1,12(s1)
    800044b2:	00025717          	auipc	a4,0x25
    800044b6:	8c670713          	addi	a4,a4,-1850 # 80028d78 <log+0x60>
  for (i = 0; i < log.lh.n; i++) {
    800044ba:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    800044bc:	4314                	lw	a3,0(a4)
    800044be:	04b68763          	beq	a3,a1,8000450c <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    800044c2:	2785                	addiw	a5,a5,1
    800044c4:	0711                	addi	a4,a4,4
    800044c6:	fef61be3          	bne	a2,a5,800044bc <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    800044ca:	060a                	slli	a2,a2,0x2
    800044cc:	05060613          	addi	a2,a2,80
    800044d0:	00025797          	auipc	a5,0x25
    800044d4:	84878793          	addi	a5,a5,-1976 # 80028d18 <log>
    800044d8:	97b2                	add	a5,a5,a2
    800044da:	44d8                	lw	a4,12(s1)
    800044dc:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    800044de:	8526                	mv	a0,s1
    800044e0:	dbffe0ef          	jal	8000329e <bpin>
    log.lh.n++;
    800044e4:	00025717          	auipc	a4,0x25
    800044e8:	83470713          	addi	a4,a4,-1996 # 80028d18 <log>
    800044ec:	4f7c                	lw	a5,92(a4)
    800044ee:	2785                	addiw	a5,a5,1
    800044f0:	cf7c                	sw	a5,92(a4)
    800044f2:	a815                	j	80004526 <log_write+0xae>
    panic("too big a transaction");
    800044f4:	00005517          	auipc	a0,0x5
    800044f8:	04450513          	addi	a0,a0,68 # 80009538 <etext+0x538>
    800044fc:	b5afc0ef          	jal	80000856 <panic>
    panic("log_write outside of trans");
    80004500:	00005517          	auipc	a0,0x5
    80004504:	05050513          	addi	a0,a0,80 # 80009550 <etext+0x550>
    80004508:	b4efc0ef          	jal	80000856 <panic>
  log.lh.block[i] = b->blockno;
    8000450c:	00279693          	slli	a3,a5,0x2
    80004510:	05068693          	addi	a3,a3,80
    80004514:	00025717          	auipc	a4,0x25
    80004518:	80470713          	addi	a4,a4,-2044 # 80028d18 <log>
    8000451c:	9736                	add	a4,a4,a3
    8000451e:	44d4                	lw	a3,12(s1)
    80004520:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    80004522:	faf60ee3          	beq	a2,a5,800044de <log_write+0x66>
  }
  release(&log.lock);
    80004526:	00024517          	auipc	a0,0x24
    8000452a:	7f250513          	addi	a0,a0,2034 # 80028d18 <log>
    8000452e:	827fc0ef          	jal	80000d54 <release>
}
    80004532:	60e2                	ld	ra,24(sp)
    80004534:	6442                	ld	s0,16(sp)
    80004536:	64a2                	ld	s1,8(sp)
    80004538:	6105                	addi	sp,sp,32
    8000453a:	8082                	ret

000000008000453c <sys_sync>:

uint64
sys_sync(void)
{
    8000453c:	1101                	addi	sp,sp,-32
    8000453e:	ec06                	sd	ra,24(sp)
    80004540:	e822                	sd	s0,16(sp)
    80004542:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004544:	00024517          	auipc	a0,0x24
    80004548:	7d450513          	addi	a0,a0,2004 # 80028d18 <log>
    8000454c:	f3cfc0ef          	jal	80000c88 <acquire>
  if (log.committing || log.outstanding > 0) {
    80004550:	00025797          	auipc	a5,0x25
    80004554:	8187a783          	lw	a5,-2024(a5) # 80028d68 <log+0x50>
    80004558:	e799                	bnez	a5,80004566 <sys_sync+0x2a>
    8000455a:	00025797          	auipc	a5,0x25
    8000455e:	80a7a783          	lw	a5,-2038(a5) # 80028d64 <log+0x4c>
    80004562:	02f05c63          	blez	a5,8000459a <sys_sync+0x5e>
    80004566:	e426                	sd	s1,8(sp)
    80004568:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    8000456a:	00025917          	auipc	s2,0x25
    8000456e:	80692903          	lw	s2,-2042(s2) # 80028d70 <log+0x58>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    80004572:	00024497          	auipc	s1,0x24
    80004576:	7a648493          	addi	s1,s1,1958 # 80028d18 <log>
    8000457a:	8526                	mv	a0,s1
    8000457c:	afffd0ef          	jal	8000207a <sleep_prepare>
      release(&log.lock);
    80004580:	8526                	mv	a0,s1
    80004582:	fd2fc0ef          	jal	80000d54 <release>
      sleep();
    80004586:	b31fd0ef          	jal	800020b6 <sleep>
      acquire(&log.lock);
    8000458a:	8526                	mv	a0,s1
    8000458c:	efcfc0ef          	jal	80000c88 <acquire>
    while (log.ncommit < n) {
    80004590:	4cbc                	lw	a5,88(s1)
    80004592:	fef954e3          	bge	s2,a5,8000457a <sys_sync+0x3e>
    80004596:	64a2                	ld	s1,8(sp)
    80004598:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    8000459a:	00024517          	auipc	a0,0x24
    8000459e:	77e50513          	addi	a0,a0,1918 # 80028d18 <log>
    800045a2:	fb2fc0ef          	jal	80000d54 <release>
  return 0;
}
    800045a6:	4501                	li	a0,0
    800045a8:	60e2                	ld	ra,24(sp)
    800045aa:	6442                	ld	s0,16(sp)
    800045ac:	6105                	addi	sp,sp,32
    800045ae:	8082                	ret

00000000800045b0 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800045b0:	1101                	addi	sp,sp,-32
    800045b2:	ec06                	sd	ra,24(sp)
    800045b4:	e822                	sd	s0,16(sp)
    800045b6:	e426                	sd	s1,8(sp)
    800045b8:	e04a                	sd	s2,0(sp)
    800045ba:	1000                	addi	s0,sp,32
    800045bc:	84aa                	mv	s1,a0
    800045be:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800045c0:	00005597          	auipc	a1,0x5
    800045c4:	fb058593          	addi	a1,a1,-80 # 80009570 <etext+0x570>
    800045c8:	0521                	addi	a0,a0,8
    800045ca:	e00fc0ef          	jal	80000bca <initlock>
  lk->name = name;
    800045ce:	0524b823          	sd	s2,80(s1)
  lk->locked = 0;
    800045d2:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800045d6:	0404ac23          	sw	zero,88(s1)
  /* MODULE 8: Lock Statistics */
  lk->acq_count = 0;
    800045da:	0604b023          	sd	zero,96(s1)
  lk->contention_count = 0;
    800045de:	0604b423          	sd	zero,104(s1)
  lk->wait_cycles = 0;
    800045e2:	0604b823          	sd	zero,112(s1)
  lk->hold_cycles = 0;
    800045e6:	0604bc23          	sd	zero,120(s1)
  lk->acq_time = 0;
    800045ea:	0804b023          	sd	zero,128(s1)
  lk->reg_id = -1;
    800045ee:	57fd                	li	a5,-1
    800045f0:	08f4a423          	sw	a5,136(s1)
  lockstat_register_sleep(lk);
    800045f4:	8526                	mv	a0,s1
    800045f6:	24f020ef          	jal	80007044 <lockstat_register_sleep>
}
    800045fa:	60e2                	ld	ra,24(sp)
    800045fc:	6442                	ld	s0,16(sp)
    800045fe:	64a2                	ld	s1,8(sp)
    80004600:	6902                	ld	s2,0(sp)
    80004602:	6105                	addi	sp,sp,32
    80004604:	8082                	ret

0000000080004606 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004606:	7139                	addi	sp,sp,-64
    80004608:	fc06                	sd	ra,56(sp)
    8000460a:	f822                	sd	s0,48(sp)
    8000460c:	f426                	sd	s1,40(sp)
    8000460e:	f04a                	sd	s2,32(sp)
    80004610:	ec4e                	sd	s3,24(sp)
    80004612:	e852                	sd	s4,16(sp)
    80004614:	e456                	sd	s5,8(sp)
    80004616:	e05a                	sd	s6,0(sp)
    80004618:	0080                	addi	s0,sp,64
    8000461a:	84aa                	mv	s1,a0
  asm volatile("csrr %0, time" : "=r"(x));
    8000461c:	c01027f3          	rdtime	a5
    80004620:	8b3e                	mv	s6,a5
  uint64 t_start = r_time();
  uint64 sleep_waits = 0;

  acquire(&lk->lk);
    80004622:	00850913          	addi	s2,a0,8
    80004626:	854a                	mv	a0,s2
    80004628:	e60fc0ef          	jal	80000c88 <acquire>
  while (lk->locked) {
    8000462c:	409c                	lw	a5,0(s1)
    8000462e:	cfb1                	beqz	a5,8000468a <acquiresleep+0x84>
  uint64 sleep_waits = 0;
    80004630:	4981                	li	s3,0
    sleep_waits++;
    80004632:	0985                	addi	s3,s3,1
    sleep_prepare(lk);
    80004634:	8526                	mv	a0,s1
    80004636:	a45fd0ef          	jal	8000207a <sleep_prepare>
    release(&lk->lk);
    8000463a:	854a                	mv	a0,s2
    8000463c:	f18fc0ef          	jal	80000d54 <release>
    sleep();
    80004640:	a77fd0ef          	jal	800020b6 <sleep>
    acquire(&lk->lk);
    80004644:	854a                	mv	a0,s2
    80004646:	e42fc0ef          	jal	80000c88 <acquire>
  while (lk->locked) {
    8000464a:	409c                	lw	a5,0(s1)
    8000464c:	f3fd                	bnez	a5,80004632 <acquiresleep+0x2c>
    8000464e:	c0102af3          	rdtime	s5
  }
  uint64 t_acq = r_time();
  lk->locked = 1;
    80004652:	4a05                	li	s4,1
    80004654:	0144a023          	sw	s4,0(s1)
  lk->pid = myproc()->pid;
    80004658:	bacfd0ef          	jal	80001a04 <myproc>
    8000465c:	517c                	lw	a5,100(a0)
    8000465e:	ccbc                	sw	a5,88(s1)
  /* MODULE 8: Lock Statistics */
  lk->acq_time = t_acq;
    80004660:	0954b023          	sd	s5,128(s1)
  __atomic_fetch_add(&lk->acq_count, 1, __ATOMIC_RELAXED);
    80004664:	06048793          	addi	a5,s1,96
    80004668:	0147b02f          	amoadd.d	zero,s4,(a5)
  if (sleep_waits > 0) {
    8000466c:	02099163          	bnez	s3,8000468e <acquiresleep+0x88>
    __atomic_fetch_add(&lk->contention_count, sleep_waits, __ATOMIC_RELAXED);
    __atomic_fetch_add(&lk->wait_cycles, t_acq - t_start, __ATOMIC_RELAXED);
  }
  release(&lk->lk);
    80004670:	854a                	mv	a0,s2
    80004672:	ee2fc0ef          	jal	80000d54 <release>
}
    80004676:	70e2                	ld	ra,56(sp)
    80004678:	7442                	ld	s0,48(sp)
    8000467a:	74a2                	ld	s1,40(sp)
    8000467c:	7902                	ld	s2,32(sp)
    8000467e:	69e2                	ld	s3,24(sp)
    80004680:	6a42                	ld	s4,16(sp)
    80004682:	6aa2                	ld	s5,8(sp)
    80004684:	6b02                	ld	s6,0(sp)
    80004686:	6121                	addi	sp,sp,64
    80004688:	8082                	ret
  uint64 sleep_waits = 0;
    8000468a:	4981                	li	s3,0
    8000468c:	b7c9                	j	8000464e <acquiresleep+0x48>
    __atomic_fetch_add(&lk->contention_count, sleep_waits, __ATOMIC_RELAXED);
    8000468e:	06848793          	addi	a5,s1,104
    80004692:	0137b02f          	amoadd.d	zero,s3,(a5)
    __atomic_fetch_add(&lk->wait_cycles, t_acq - t_start, __ATOMIC_RELAXED);
    80004696:	416a8ab3          	sub	s5,s5,s6
    8000469a:	07048793          	addi	a5,s1,112
    8000469e:	0157b02f          	amoadd.d	zero,s5,(a5)
    800046a2:	b7f9                	j	80004670 <acquiresleep+0x6a>

00000000800046a4 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800046a4:	1101                	addi	sp,sp,-32
    800046a6:	ec06                	sd	ra,24(sp)
    800046a8:	e822                	sd	s0,16(sp)
    800046aa:	e426                	sd	s1,8(sp)
    800046ac:	e04a                	sd	s2,0(sp)
    800046ae:	1000                	addi	s0,sp,32
    800046b0:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800046b2:	00850913          	addi	s2,a0,8
    800046b6:	854a                	mv	a0,s2
    800046b8:	dd0fc0ef          	jal	80000c88 <acquire>
    800046bc:	c01027f3          	rdtime	a5
  /* MODULE 8: Lock Statistics */
  uint64 held = r_time() - lk->acq_time;
    800046c0:	60d8                	ld	a4,128(s1)
    800046c2:	8f99                	sub	a5,a5,a4
  __atomic_fetch_add(&lk->hold_cycles, held, __ATOMIC_RELAXED);
    800046c4:	07848713          	addi	a4,s1,120
    800046c8:	00f7302f          	amoadd.d	zero,a5,(a4)
  lk->locked = 0;
    800046cc:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800046d0:	0404ac23          	sw	zero,88(s1)
  wakeup(lk);
    800046d4:	8526                	mv	a0,s1
    800046d6:	a11fd0ef          	jal	800020e6 <wakeup>
  release(&lk->lk);
    800046da:	854a                	mv	a0,s2
    800046dc:	e78fc0ef          	jal	80000d54 <release>
}
    800046e0:	60e2                	ld	ra,24(sp)
    800046e2:	6442                	ld	s0,16(sp)
    800046e4:	64a2                	ld	s1,8(sp)
    800046e6:	6902                	ld	s2,0(sp)
    800046e8:	6105                	addi	sp,sp,32
    800046ea:	8082                	ret

00000000800046ec <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800046ec:	7179                	addi	sp,sp,-48
    800046ee:	f406                	sd	ra,40(sp)
    800046f0:	f022                	sd	s0,32(sp)
    800046f2:	ec26                	sd	s1,24(sp)
    800046f4:	e84a                	sd	s2,16(sp)
    800046f6:	1800                	addi	s0,sp,48
    800046f8:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    800046fa:	00850913          	addi	s2,a0,8
    800046fe:	854a                	mv	a0,s2
    80004700:	d88fc0ef          	jal	80000c88 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004704:	409c                	lw	a5,0(s1)
    80004706:	ef81                	bnez	a5,8000471e <holdingsleep+0x32>
    80004708:	4481                	li	s1,0
  release(&lk->lk);
    8000470a:	854a                	mv	a0,s2
    8000470c:	e48fc0ef          	jal	80000d54 <release>
  return r;
}
    80004710:	8526                	mv	a0,s1
    80004712:	70a2                	ld	ra,40(sp)
    80004714:	7402                	ld	s0,32(sp)
    80004716:	64e2                	ld	s1,24(sp)
    80004718:	6942                	ld	s2,16(sp)
    8000471a:	6145                	addi	sp,sp,48
    8000471c:	8082                	ret
    8000471e:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004720:	0584a983          	lw	s3,88(s1)
    80004724:	ae0fd0ef          	jal	80001a04 <myproc>
    80004728:	5164                	lw	s1,100(a0)
    8000472a:	413484b3          	sub	s1,s1,s3
    8000472e:	0014b493          	seqz	s1,s1
    80004732:	69a2                	ld	s3,8(sp)
    80004734:	bfd9                	j	8000470a <holdingsleep+0x1e>

0000000080004736 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004736:	1141                	addi	sp,sp,-16
    80004738:	e406                	sd	ra,8(sp)
    8000473a:	e022                	sd	s0,0(sp)
    8000473c:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000473e:	00005597          	auipc	a1,0x5
    80004742:	e4258593          	addi	a1,a1,-446 # 80009580 <etext+0x580>
    80004746:	00024517          	auipc	a0,0x24
    8000474a:	74a50513          	addi	a0,a0,1866 # 80028e90 <ftable>
    8000474e:	c7cfc0ef          	jal	80000bca <initlock>
}
    80004752:	60a2                	ld	ra,8(sp)
    80004754:	6402                	ld	s0,0(sp)
    80004756:	0141                	addi	sp,sp,16
    80004758:	8082                	ret

000000008000475a <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    8000475a:	1101                	addi	sp,sp,-32
    8000475c:	ec06                	sd	ra,24(sp)
    8000475e:	e822                	sd	s0,16(sp)
    80004760:	e426                	sd	s1,8(sp)
    80004762:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004764:	00024517          	auipc	a0,0x24
    80004768:	72c50513          	addi	a0,a0,1836 # 80028e90 <ftable>
    8000476c:	d1cfc0ef          	jal	80000c88 <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004770:	00024497          	auipc	s1,0x24
    80004774:	76848493          	addi	s1,s1,1896 # 80028ed8 <ftable+0x48>
    80004778:	00025717          	auipc	a4,0x25
    8000477c:	70070713          	addi	a4,a4,1792 # 80029e78 <disk>
    if (f->ref == 0) {
    80004780:	40dc                	lw	a5,4(s1)
    80004782:	cf89                	beqz	a5,8000479c <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004784:	02848493          	addi	s1,s1,40
    80004788:	fee49ce3          	bne	s1,a4,80004780 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    8000478c:	00024517          	auipc	a0,0x24
    80004790:	70450513          	addi	a0,a0,1796 # 80028e90 <ftable>
    80004794:	dc0fc0ef          	jal	80000d54 <release>
  return 0;
    80004798:	4481                	li	s1,0
    8000479a:	a809                	j	800047ac <filealloc+0x52>
      f->ref = 1;
    8000479c:	4785                	li	a5,1
    8000479e:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800047a0:	00024517          	auipc	a0,0x24
    800047a4:	6f050513          	addi	a0,a0,1776 # 80028e90 <ftable>
    800047a8:	dacfc0ef          	jal	80000d54 <release>
}
    800047ac:	8526                	mv	a0,s1
    800047ae:	60e2                	ld	ra,24(sp)
    800047b0:	6442                	ld	s0,16(sp)
    800047b2:	64a2                	ld	s1,8(sp)
    800047b4:	6105                	addi	sp,sp,32
    800047b6:	8082                	ret

00000000800047b8 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    800047b8:	1101                	addi	sp,sp,-32
    800047ba:	ec06                	sd	ra,24(sp)
    800047bc:	e822                	sd	s0,16(sp)
    800047be:	e426                	sd	s1,8(sp)
    800047c0:	1000                	addi	s0,sp,32
    800047c2:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800047c4:	00024517          	auipc	a0,0x24
    800047c8:	6cc50513          	addi	a0,a0,1740 # 80028e90 <ftable>
    800047cc:	cbcfc0ef          	jal	80000c88 <acquire>
  if (f->ref < 1)
    800047d0:	40dc                	lw	a5,4(s1)
    800047d2:	02f05063          	blez	a5,800047f2 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800047d6:	2785                	addiw	a5,a5,1
    800047d8:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800047da:	00024517          	auipc	a0,0x24
    800047de:	6b650513          	addi	a0,a0,1718 # 80028e90 <ftable>
    800047e2:	d72fc0ef          	jal	80000d54 <release>
  return f;
}
    800047e6:	8526                	mv	a0,s1
    800047e8:	60e2                	ld	ra,24(sp)
    800047ea:	6442                	ld	s0,16(sp)
    800047ec:	64a2                	ld	s1,8(sp)
    800047ee:	6105                	addi	sp,sp,32
    800047f0:	8082                	ret
    panic("filedup");
    800047f2:	00005517          	auipc	a0,0x5
    800047f6:	d9650513          	addi	a0,a0,-618 # 80009588 <etext+0x588>
    800047fa:	85cfc0ef          	jal	80000856 <panic>

00000000800047fe <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800047fe:	7139                	addi	sp,sp,-64
    80004800:	fc06                	sd	ra,56(sp)
    80004802:	f822                	sd	s0,48(sp)
    80004804:	f426                	sd	s1,40(sp)
    80004806:	0080                	addi	s0,sp,64
    80004808:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    8000480a:	00024517          	auipc	a0,0x24
    8000480e:	68650513          	addi	a0,a0,1670 # 80028e90 <ftable>
    80004812:	c76fc0ef          	jal	80000c88 <acquire>
  if (f->ref < 1)
    80004816:	40dc                	lw	a5,4(s1)
    80004818:	04f05a63          	blez	a5,8000486c <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    8000481c:	37fd                	addiw	a5,a5,-1
    8000481e:	c0dc                	sw	a5,4(s1)
    80004820:	06f04063          	bgtz	a5,80004880 <fileclose+0x82>
    80004824:	f04a                	sd	s2,32(sp)
    80004826:	ec4e                	sd	s3,24(sp)
    80004828:	e852                	sd	s4,16(sp)
    8000482a:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000482c:	0004a903          	lw	s2,0(s1)
    80004830:	0094c783          	lbu	a5,9(s1)
    80004834:	89be                	mv	s3,a5
    80004836:	689c                	ld	a5,16(s1)
    80004838:	8a3e                	mv	s4,a5
    8000483a:	6c9c                	ld	a5,24(s1)
    8000483c:	8abe                	mv	s5,a5
  f->ref = 0;
    8000483e:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004842:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004846:	00024517          	auipc	a0,0x24
    8000484a:	64a50513          	addi	a0,a0,1610 # 80028e90 <ftable>
    8000484e:	d06fc0ef          	jal	80000d54 <release>

  if (ff.type == FD_PIPE) {
    80004852:	4785                	li	a5,1
    80004854:	04f90163          	beq	s2,a5,80004896 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    80004858:	ffe9079b          	addiw	a5,s2,-2
    8000485c:	4705                	li	a4,1
    8000485e:	04f77563          	bgeu	a4,a5,800048a8 <fileclose+0xaa>
    80004862:	7902                	ld	s2,32(sp)
    80004864:	69e2                	ld	s3,24(sp)
    80004866:	6a42                	ld	s4,16(sp)
    80004868:	6aa2                	ld	s5,8(sp)
    8000486a:	a00d                	j	8000488c <fileclose+0x8e>
    8000486c:	f04a                	sd	s2,32(sp)
    8000486e:	ec4e                	sd	s3,24(sp)
    80004870:	e852                	sd	s4,16(sp)
    80004872:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004874:	00005517          	auipc	a0,0x5
    80004878:	d1c50513          	addi	a0,a0,-740 # 80009590 <etext+0x590>
    8000487c:	fdbfb0ef          	jal	80000856 <panic>
    release(&ftable.lock);
    80004880:	00024517          	auipc	a0,0x24
    80004884:	61050513          	addi	a0,a0,1552 # 80028e90 <ftable>
    80004888:	cccfc0ef          	jal	80000d54 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    8000488c:	70e2                	ld	ra,56(sp)
    8000488e:	7442                	ld	s0,48(sp)
    80004890:	74a2                	ld	s1,40(sp)
    80004892:	6121                	addi	sp,sp,64
    80004894:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004896:	85ce                	mv	a1,s3
    80004898:	8552                	mv	a0,s4
    8000489a:	45e000ef          	jal	80004cf8 <pipeclose>
    8000489e:	7902                	ld	s2,32(sp)
    800048a0:	69e2                	ld	s3,24(sp)
    800048a2:	6a42                	ld	s4,16(sp)
    800048a4:	6aa2                	ld	s5,8(sp)
    800048a6:	b7dd                	j	8000488c <fileclose+0x8e>
    begin_op();
    800048a8:	a23ff0ef          	jal	800042ca <begin_op>
    iput(ff.ip);
    800048ac:	8556                	mv	a0,s5
    800048ae:	916ff0ef          	jal	800039c4 <iput>
    end_op();
    800048b2:	aa5ff0ef          	jal	80004356 <end_op>
    800048b6:	7902                	ld	s2,32(sp)
    800048b8:	69e2                	ld	s3,24(sp)
    800048ba:	6a42                	ld	s4,16(sp)
    800048bc:	6aa2                	ld	s5,8(sp)
    800048be:	b7f9                	j	8000488c <fileclose+0x8e>

00000000800048c0 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800048c0:	715d                	addi	sp,sp,-80
    800048c2:	e486                	sd	ra,72(sp)
    800048c4:	e0a2                	sd	s0,64(sp)
    800048c6:	fc26                	sd	s1,56(sp)
    800048c8:	f052                	sd	s4,32(sp)
    800048ca:	0880                	addi	s0,sp,80
    800048cc:	84aa                	mv	s1,a0
    800048ce:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    800048d0:	934fd0ef          	jal	80001a04 <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    800048d4:	409c                	lw	a5,0(s1)
    800048d6:	37f9                	addiw	a5,a5,-2
    800048d8:	4705                	li	a4,1
    800048da:	04f76963          	bltu	a4,a5,8000492c <filestat+0x6c>
    800048de:	f84a                	sd	s2,48(sp)
    800048e0:	f44e                	sd	s3,40(sp)
    800048e2:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    800048e4:	fb840993          	addi	s3,s0,-72
    800048e8:	4661                	li	a2,24
    800048ea:	4581                	li	a1,0
    800048ec:	854e                	mv	a0,s3
    800048ee:	caefc0ef          	jal	80000d9c <memset>
    ilock(f->ip);
    800048f2:	6c88                	ld	a0,24(s1)
    800048f4:	ed1fe0ef          	jal	800037c4 <ilock>
    stati(f->ip, &st);
    800048f8:	85ce                	mv	a1,s3
    800048fa:	6c88                	ld	a0,24(s1)
    800048fc:	af4ff0ef          	jal	80003bf0 <stati>
    iunlock(f->ip);
    80004900:	6c88                	ld	a0,24(s1)
    80004902:	f87fe0ef          	jal	80003888 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004906:	4761                	li	a4,24
    80004908:	86ce                	mv	a3,s3
    8000490a:	8652                	mv	a2,s4
    8000490c:	07893583          	ld	a1,120(s2)
    80004910:	08093503          	ld	a0,128(s2)
    80004914:	d43fc0ef          	jal	80001656 <copyout>
    80004918:	41f5551b          	sraiw	a0,a0,0x1f
    8000491c:	7942                	ld	s2,48(sp)
    8000491e:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004920:	60a6                	ld	ra,72(sp)
    80004922:	6406                	ld	s0,64(sp)
    80004924:	74e2                	ld	s1,56(sp)
    80004926:	7a02                	ld	s4,32(sp)
    80004928:	6161                	addi	sp,sp,80
    8000492a:	8082                	ret
  return -1;
    8000492c:	557d                	li	a0,-1
    8000492e:	bfcd                	j	80004920 <filestat+0x60>

0000000080004930 <fileinfo>:

/* MODULE 3: File Descriptor Info */
int
fileinfo(struct file *f, uint64 addr)
{
    80004930:	7139                	addi	sp,sp,-64
    80004932:	fc06                	sd	ra,56(sp)
    80004934:	f822                	sd	s0,48(sp)
    80004936:	f426                	sd	s1,40(sp)
    80004938:	f04a                	sd	s2,32(sp)
    8000493a:	0080                	addi	s0,sp,64
    8000493c:	84aa                	mv	s1,a0
    8000493e:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80004940:	8c4fd0ef          	jal	80001a04 <myproc>
  struct fd_info kinfo;

  if (f == 0 || p == 0)
    80004944:	ccf1                	beqz	s1,80004a20 <fileinfo+0xf0>
    80004946:	cd69                	beqz	a0,80004a20 <fileinfo+0xf0>
    return -1;

  memset(&kinfo, 0, sizeof(kinfo));
    80004948:	02000613          	li	a2,32
    8000494c:	4581                	li	a1,0
    8000494e:	fc040513          	addi	a0,s0,-64
    80004952:	c4afc0ef          	jal	80000d9c <memset>

  acquire(&ftable.lock);
    80004956:	00024517          	auipc	a0,0x24
    8000495a:	53a50513          	addi	a0,a0,1338 # 80028e90 <ftable>
    8000495e:	b2afc0ef          	jal	80000c88 <acquire>
  kinfo.ref = f->ref;
    80004962:	40dc                	lw	a5,4(s1)
    80004964:	fcf42223          	sw	a5,-60(s0)
  kinfo.readable = f->readable ? 1 : 0;
    80004968:	0084c783          	lbu	a5,8(s1)
    8000496c:	00f037b3          	snez	a5,a5
    80004970:	fcf42423          	sw	a5,-56(s0)
  kinfo.writable = f->writable ? 1 : 0;
    80004974:	0094c783          	lbu	a5,9(s1)
    80004978:	00f037b3          	snez	a5,a5
    8000497c:	fcf42623          	sw	a5,-52(s0)

  if (f->type == FD_PIPE) {
    80004980:	409c                	lw	a5,0(s1)
    80004982:	4705                	li	a4,1
    80004984:	00e78b63          	beq	a5,a4,8000499a <fileinfo+0x6a>
    kinfo.offset = 0;
    kinfo.size = 0;
    kinfo.inum = 0;
    kinfo.major = 0;
    kinfo.minor = 0;
  } else if (f->type == FD_INODE) {
    80004988:	4709                	li	a4,2
    8000498a:	04e78a63          	beq	a5,a4,800049de <fileinfo+0xae>
    kinfo.offset = f->off;
    if (f->ip) {
      kinfo.size = f->ip->size;
      kinfo.inum = f->ip->inum;
    }
  } else if (f->type == FD_DEVICE) {
    8000498e:	470d                	li	a4,3
    80004990:	06e78663          	beq	a5,a4,800049fc <fileinfo+0xcc>
    if (f->ip) {
      kinfo.inum = f->ip->inum;
      kinfo.minor = f->ip->minor;
    }
  } else {
    kinfo.type = FD_TYPE_NONE;
    80004994:	fc042023          	sw	zero,-64(s0)
    80004998:	a829                	j	800049b2 <fileinfo+0x82>
    kinfo.type = FD_TYPE_PIPE;
    8000499a:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    8000499e:	fc042823          	sw	zero,-48(s0)
    kinfo.size = 0;
    800049a2:	fc042a23          	sw	zero,-44(s0)
    kinfo.inum = 0;
    800049a6:	fc042c23          	sw	zero,-40(s0)
    kinfo.major = 0;
    800049aa:	fc041e23          	sh	zero,-36(s0)
    kinfo.minor = 0;
    800049ae:	fc041f23          	sh	zero,-34(s0)
  }
  release(&ftable.lock);
    800049b2:	00024517          	auipc	a0,0x24
    800049b6:	4de50513          	addi	a0,a0,1246 # 80028e90 <ftable>
    800049ba:	b9afc0ef          	jal	80000d54 <release>

  if (either_copyout(1, addr, &kinfo, sizeof(kinfo)) < 0)
    800049be:	02000693          	li	a3,32
    800049c2:	fc040613          	addi	a2,s0,-64
    800049c6:	85ca                	mv	a1,s2
    800049c8:	4505                	li	a0,1
    800049ca:	a5ffd0ef          	jal	80002428 <either_copyout>
    800049ce:	41f5551b          	sraiw	a0,a0,0x1f
    return -1;

  return 0;
}
    800049d2:	70e2                	ld	ra,56(sp)
    800049d4:	7442                	ld	s0,48(sp)
    800049d6:	74a2                	ld	s1,40(sp)
    800049d8:	7902                	ld	s2,32(sp)
    800049da:	6121                	addi	sp,sp,64
    800049dc:	8082                	ret
    kinfo.type = FD_TYPE_INODE;
    800049de:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = f->off;
    800049e2:	509c                	lw	a5,32(s1)
    800049e4:	fcf42823          	sw	a5,-48(s0)
    if (f->ip) {
    800049e8:	6c9c                	ld	a5,24(s1)
    800049ea:	d7e1                	beqz	a5,800049b2 <fileinfo+0x82>
      kinfo.size = f->ip->size;
    800049ec:	0ac7a703          	lw	a4,172(a5)
    800049f0:	fce42a23          	sw	a4,-44(s0)
      kinfo.inum = f->ip->inum;
    800049f4:	43dc                	lw	a5,4(a5)
    800049f6:	fcf42c23          	sw	a5,-40(s0)
    800049fa:	bf65                	j	800049b2 <fileinfo+0x82>
    kinfo.type = FD_TYPE_DEVICE;
    800049fc:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    80004a00:	fc042823          	sw	zero,-48(s0)
    kinfo.major = f->major;
    80004a04:	0244d783          	lhu	a5,36(s1)
    80004a08:	fcf41e23          	sh	a5,-36(s0)
    if (f->ip) {
    80004a0c:	6c9c                	ld	a5,24(s1)
    80004a0e:	d3d5                	beqz	a5,800049b2 <fileinfo+0x82>
      kinfo.inum = f->ip->inum;
    80004a10:	43d8                	lw	a4,4(a5)
    80004a12:	fce42c23          	sw	a4,-40(s0)
      kinfo.minor = f->ip->minor;
    80004a16:	0a87d783          	lhu	a5,168(a5)
    80004a1a:	fcf41f23          	sh	a5,-34(s0)
    80004a1e:	bf51                	j	800049b2 <fileinfo+0x82>
    return -1;
    80004a20:	557d                	li	a0,-1
    80004a22:	bf45                	j	800049d2 <fileinfo+0xa2>

0000000080004a24 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004a24:	7179                	addi	sp,sp,-48
    80004a26:	f406                	sd	ra,40(sp)
    80004a28:	f022                	sd	s0,32(sp)
    80004a2a:	e84a                	sd	s2,16(sp)
    80004a2c:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    80004a2e:	00854783          	lbu	a5,8(a0)
    80004a32:	c3dd                	beqz	a5,80004ad8 <fileread+0xb4>
    80004a34:	ec26                	sd	s1,24(sp)
    80004a36:	e44e                	sd	s3,8(sp)
    80004a38:	84aa                	mv	s1,a0
    80004a3a:	892e                	mv	s2,a1
    80004a3c:	89b2                	mv	s3,a2
    80004a3e:	01f6579b          	srliw	a5,a2,0x1f
    80004a42:	ebc9                	bnez	a5,80004ad4 <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    80004a44:	411c                	lw	a5,0(a0)
    80004a46:	4705                	li	a4,1
    80004a48:	04e78363          	beq	a5,a4,80004a8e <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004a4c:	470d                	li	a4,3
    80004a4e:	04e78763          	beq	a5,a4,80004a9c <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004a52:	4709                	li	a4,2
    80004a54:	06e79a63          	bne	a5,a4,80004ac8 <fileread+0xa4>
    ilock(f->ip);
    80004a58:	6d08                	ld	a0,24(a0)
    80004a5a:	d6bfe0ef          	jal	800037c4 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004a5e:	874e                	mv	a4,s3
    80004a60:	5094                	lw	a3,32(s1)
    80004a62:	864a                	mv	a2,s2
    80004a64:	4585                	li	a1,1
    80004a66:	6c88                	ld	a0,24(s1)
    80004a68:	9b6ff0ef          	jal	80003c1e <readi>
    80004a6c:	892a                	mv	s2,a0
    80004a6e:	00a05563          	blez	a0,80004a78 <fileread+0x54>
      f->off += r;
    80004a72:	509c                	lw	a5,32(s1)
    80004a74:	9fa9                	addw	a5,a5,a0
    80004a76:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004a78:	6c88                	ld	a0,24(s1)
    80004a7a:	e0ffe0ef          	jal	80003888 <iunlock>
    80004a7e:	64e2                	ld	s1,24(sp)
    80004a80:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004a82:	854a                	mv	a0,s2
    80004a84:	70a2                	ld	ra,40(sp)
    80004a86:	7402                	ld	s0,32(sp)
    80004a88:	6942                	ld	s2,16(sp)
    80004a8a:	6145                	addi	sp,sp,48
    80004a8c:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004a8e:	6908                	ld	a0,16(a0)
    80004a90:	3e8000ef          	jal	80004e78 <piperead>
    80004a94:	892a                	mv	s2,a0
    80004a96:	64e2                	ld	s1,24(sp)
    80004a98:	69a2                	ld	s3,8(sp)
    80004a9a:	b7e5                	j	80004a82 <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004a9c:	02451783          	lh	a5,36(a0)
    80004aa0:	03079693          	slli	a3,a5,0x30
    80004aa4:	92c1                	srli	a3,a3,0x30
    80004aa6:	4725                	li	a4,9
    80004aa8:	02d76b63          	bltu	a4,a3,80004ade <fileread+0xba>
    80004aac:	0792                	slli	a5,a5,0x4
    80004aae:	00024717          	auipc	a4,0x24
    80004ab2:	34270713          	addi	a4,a4,834 # 80028df0 <devsw>
    80004ab6:	97ba                	add	a5,a5,a4
    80004ab8:	639c                	ld	a5,0(a5)
    80004aba:	c79d                	beqz	a5,80004ae8 <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    80004abc:	4505                	li	a0,1
    80004abe:	9782                	jalr	a5
    80004ac0:	892a                	mv	s2,a0
    80004ac2:	64e2                	ld	s1,24(sp)
    80004ac4:	69a2                	ld	s3,8(sp)
    80004ac6:	bf75                	j	80004a82 <fileread+0x5e>
    panic("fileread");
    80004ac8:	00005517          	auipc	a0,0x5
    80004acc:	ad850513          	addi	a0,a0,-1320 # 800095a0 <etext+0x5a0>
    80004ad0:	d87fb0ef          	jal	80000856 <panic>
    80004ad4:	64e2                	ld	s1,24(sp)
    80004ad6:	69a2                	ld	s3,8(sp)
    return -1;
    80004ad8:	57fd                	li	a5,-1
    80004ada:	893e                	mv	s2,a5
    80004adc:	b75d                	j	80004a82 <fileread+0x5e>
      return -1;
    80004ade:	57fd                	li	a5,-1
    80004ae0:	893e                	mv	s2,a5
    80004ae2:	64e2                	ld	s1,24(sp)
    80004ae4:	69a2                	ld	s3,8(sp)
    80004ae6:	bf71                	j	80004a82 <fileread+0x5e>
    80004ae8:	57fd                	li	a5,-1
    80004aea:	893e                	mv	s2,a5
    80004aec:	64e2                	ld	s1,24(sp)
    80004aee:	69a2                	ld	s3,8(sp)
    80004af0:	bf49                	j	80004a82 <fileread+0x5e>

0000000080004af2 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    80004af2:	00954783          	lbu	a5,9(a0)
    80004af6:	12078b63          	beqz	a5,80004c2c <filewrite+0x13a>
{
    80004afa:	711d                	addi	sp,sp,-96
    80004afc:	ec86                	sd	ra,88(sp)
    80004afe:	e8a2                	sd	s0,80(sp)
    80004b00:	e0ca                	sd	s2,64(sp)
    80004b02:	f456                	sd	s5,40(sp)
    80004b04:	f05a                	sd	s6,32(sp)
    80004b06:	1080                	addi	s0,sp,96
    80004b08:	892a                	mv	s2,a0
    80004b0a:	8b2e                	mv	s6,a1
    80004b0c:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    80004b0e:	01f6579b          	srliw	a5,a2,0x1f
    80004b12:	0e079d63          	bnez	a5,80004c0c <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    80004b16:	411c                	lw	a5,0(a0)
    80004b18:	4705                	li	a4,1
    80004b1a:	02e78a63          	beq	a5,a4,80004b4e <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004b1e:	470d                	li	a4,3
    80004b20:	02e78b63          	beq	a5,a4,80004b56 <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004b24:	4709                	li	a4,2
    80004b26:	0ce79763          	bne	a5,a4,80004bf4 <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    80004b2a:	0ec05763          	blez	a2,80004c18 <filewrite+0x126>
    80004b2e:	e4a6                	sd	s1,72(sp)
    80004b30:	fc4e                	sd	s3,56(sp)
    80004b32:	f852                	sd	s4,48(sp)
    80004b34:	ec5e                	sd	s7,24(sp)
    80004b36:	e862                	sd	s8,16(sp)
    80004b38:	e466                	sd	s9,8(sp)
    int i = 0;
    80004b3a:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    80004b3c:	6b85                	lui	s7,0x1
    80004b3e:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004b42:	6785                	lui	a5,0x1
    80004b44:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004b48:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004b4a:	4c05                	li	s8,1
    80004b4c:	a8ad                	j	80004bc6 <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    80004b4e:	6908                	ld	a0,16(a0)
    80004b50:	20c000ef          	jal	80004d5c <pipewrite>
    80004b54:	a849                	j	80004be6 <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004b56:	02451783          	lh	a5,36(a0)
    80004b5a:	03079693          	slli	a3,a5,0x30
    80004b5e:	92c1                	srli	a3,a3,0x30
    80004b60:	4725                	li	a4,9
    80004b62:	0ad76763          	bltu	a4,a3,80004c10 <filewrite+0x11e>
    80004b66:	0792                	slli	a5,a5,0x4
    80004b68:	00024717          	auipc	a4,0x24
    80004b6c:	28870713          	addi	a4,a4,648 # 80028df0 <devsw>
    80004b70:	97ba                	add	a5,a5,a4
    80004b72:	679c                	ld	a5,8(a5)
    80004b74:	c3c5                	beqz	a5,80004c14 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004b76:	4505                	li	a0,1
    80004b78:	9782                	jalr	a5
    80004b7a:	a0b5                	j	80004be6 <filewrite+0xf4>
      if (n1 > max)
    80004b7c:	2981                	sext.w	s3,s3
      begin_op();
    80004b7e:	f4cff0ef          	jal	800042ca <begin_op>
      ilock(f->ip);
    80004b82:	01893503          	ld	a0,24(s2)
    80004b86:	c3ffe0ef          	jal	800037c4 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004b8a:	874e                	mv	a4,s3
    80004b8c:	02092683          	lw	a3,32(s2)
    80004b90:	016a0633          	add	a2,s4,s6
    80004b94:	85e2                	mv	a1,s8
    80004b96:	01893503          	ld	a0,24(s2)
    80004b9a:	978ff0ef          	jal	80003d12 <writei>
    80004b9e:	84aa                	mv	s1,a0
    80004ba0:	00a05763          	blez	a0,80004bae <filewrite+0xbc>
        f->off += r;
    80004ba4:	02092783          	lw	a5,32(s2)
    80004ba8:	9fa9                	addw	a5,a5,a0
    80004baa:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004bae:	01893503          	ld	a0,24(s2)
    80004bb2:	cd7fe0ef          	jal	80003888 <iunlock>
      end_op();
    80004bb6:	fa0ff0ef          	jal	80004356 <end_op>

      if (r != n1) {
    80004bba:	00999d63          	bne	s3,s1,80004bd4 <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    80004bbe:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    80004bc2:	015a5963          	bge	s4,s5,80004bd4 <filewrite+0xe2>
      int n1 = n - i;
    80004bc6:	414a87bb          	subw	a5,s5,s4
    80004bca:	89be                	mv	s3,a5
      if (n1 > max)
    80004bcc:	fafbd8e3          	bge	s7,a5,80004b7c <filewrite+0x8a>
    80004bd0:	89e6                	mv	s3,s9
    80004bd2:	b76d                	j	80004b7c <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    80004bd4:	054a9463          	bne	s5,s4,80004c1c <filewrite+0x12a>
    80004bd8:	8556                	mv	a0,s5
    80004bda:	64a6                	ld	s1,72(sp)
    80004bdc:	79e2                	ld	s3,56(sp)
    80004bde:	7a42                	ld	s4,48(sp)
    80004be0:	6be2                	ld	s7,24(sp)
    80004be2:	6c42                	ld	s8,16(sp)
    80004be4:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004be6:	60e6                	ld	ra,88(sp)
    80004be8:	6446                	ld	s0,80(sp)
    80004bea:	6906                	ld	s2,64(sp)
    80004bec:	7aa2                	ld	s5,40(sp)
    80004bee:	7b02                	ld	s6,32(sp)
    80004bf0:	6125                	addi	sp,sp,96
    80004bf2:	8082                	ret
    80004bf4:	e4a6                	sd	s1,72(sp)
    80004bf6:	fc4e                	sd	s3,56(sp)
    80004bf8:	f852                	sd	s4,48(sp)
    80004bfa:	ec5e                	sd	s7,24(sp)
    80004bfc:	e862                	sd	s8,16(sp)
    80004bfe:	e466                	sd	s9,8(sp)
    panic("filewrite");
    80004c00:	00005517          	auipc	a0,0x5
    80004c04:	9b050513          	addi	a0,a0,-1616 # 800095b0 <etext+0x5b0>
    80004c08:	c4ffb0ef          	jal	80000856 <panic>
    return -1;
    80004c0c:	557d                	li	a0,-1
    80004c0e:	bfe1                	j	80004be6 <filewrite+0xf4>
      return -1;
    80004c10:	557d                	li	a0,-1
    80004c12:	bfd1                	j	80004be6 <filewrite+0xf4>
    80004c14:	557d                	li	a0,-1
    80004c16:	bfc1                	j	80004be6 <filewrite+0xf4>
    ret = (i == n ? n : -1);
    80004c18:	8532                	mv	a0,a2
    80004c1a:	b7f1                	j	80004be6 <filewrite+0xf4>
    80004c1c:	557d                	li	a0,-1
    80004c1e:	64a6                	ld	s1,72(sp)
    80004c20:	79e2                	ld	s3,56(sp)
    80004c22:	7a42                	ld	s4,48(sp)
    80004c24:	6be2                	ld	s7,24(sp)
    80004c26:	6c42                	ld	s8,16(sp)
    80004c28:	6ca2                	ld	s9,8(sp)
    80004c2a:	bf75                	j	80004be6 <filewrite+0xf4>
    return -1;
    80004c2c:	557d                	li	a0,-1
}
    80004c2e:	8082                	ret

0000000080004c30 <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004c30:	7179                	addi	sp,sp,-48
    80004c32:	f406                	sd	ra,40(sp)
    80004c34:	f022                	sd	s0,32(sp)
    80004c36:	ec26                	sd	s1,24(sp)
    80004c38:	e052                	sd	s4,0(sp)
    80004c3a:	1800                	addi	s0,sp,48
    80004c3c:	84aa                	mv	s1,a0
    80004c3e:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004c40:	0005b023          	sd	zero,0(a1)
    80004c44:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004c48:	b13ff0ef          	jal	8000475a <filealloc>
    80004c4c:	e088                	sd	a0,0(s1)
    80004c4e:	c549                	beqz	a0,80004cd8 <pipealloc+0xa8>
    80004c50:	b0bff0ef          	jal	8000475a <filealloc>
    80004c54:	00aa3023          	sd	a0,0(s4)
    80004c58:	cd25                	beqz	a0,80004cd0 <pipealloc+0xa0>
    80004c5a:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004c5c:	f15fb0ef          	jal	80000b70 <kalloc>
    80004c60:	892a                	mv	s2,a0
    80004c62:	c12d                	beqz	a0,80004cc4 <pipealloc+0x94>
    80004c64:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004c66:	4985                	li	s3,1
    80004c68:	25352823          	sw	s3,592(a0)
  pi->writeopen = 1;
    80004c6c:	25352a23          	sw	s3,596(a0)
  pi->nwrite = 0;
    80004c70:	24052623          	sw	zero,588(a0)
  pi->nread = 0;
    80004c74:	24052423          	sw	zero,584(a0)
  initlock(&pi->lock, "pipe");
    80004c78:	00005597          	auipc	a1,0x5
    80004c7c:	94858593          	addi	a1,a1,-1720 # 800095c0 <etext+0x5c0>
    80004c80:	f4bfb0ef          	jal	80000bca <initlock>
  (*f0)->type = FD_PIPE;
    80004c84:	609c                	ld	a5,0(s1)
    80004c86:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004c8a:	609c                	ld	a5,0(s1)
    80004c8c:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004c90:	609c                	ld	a5,0(s1)
    80004c92:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004c96:	609c                	ld	a5,0(s1)
    80004c98:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004c9c:	000a3783          	ld	a5,0(s4)
    80004ca0:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004ca4:	000a3783          	ld	a5,0(s4)
    80004ca8:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004cac:	000a3783          	ld	a5,0(s4)
    80004cb0:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004cb4:	000a3783          	ld	a5,0(s4)
    80004cb8:	0127b823          	sd	s2,16(a5)
  return 0;
    80004cbc:	4501                	li	a0,0
    80004cbe:	6942                	ld	s2,16(sp)
    80004cc0:	69a2                	ld	s3,8(sp)
    80004cc2:	a01d                	j	80004ce8 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    80004cc4:	6088                	ld	a0,0(s1)
    80004cc6:	c119                	beqz	a0,80004ccc <pipealloc+0x9c>
    80004cc8:	6942                	ld	s2,16(sp)
    80004cca:	a029                	j	80004cd4 <pipealloc+0xa4>
    80004ccc:	6942                	ld	s2,16(sp)
    80004cce:	a029                	j	80004cd8 <pipealloc+0xa8>
    80004cd0:	6088                	ld	a0,0(s1)
    80004cd2:	c10d                	beqz	a0,80004cf4 <pipealloc+0xc4>
    fileclose(*f0);
    80004cd4:	b2bff0ef          	jal	800047fe <fileclose>
  if (*f1)
    80004cd8:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004cdc:	557d                	li	a0,-1
  if (*f1)
    80004cde:	c789                	beqz	a5,80004ce8 <pipealloc+0xb8>
    fileclose(*f1);
    80004ce0:	853e                	mv	a0,a5
    80004ce2:	b1dff0ef          	jal	800047fe <fileclose>
  return -1;
    80004ce6:	557d                	li	a0,-1
}
    80004ce8:	70a2                	ld	ra,40(sp)
    80004cea:	7402                	ld	s0,32(sp)
    80004cec:	64e2                	ld	s1,24(sp)
    80004cee:	6a02                	ld	s4,0(sp)
    80004cf0:	6145                	addi	sp,sp,48
    80004cf2:	8082                	ret
  return -1;
    80004cf4:	557d                	li	a0,-1
    80004cf6:	bfcd                	j	80004ce8 <pipealloc+0xb8>

0000000080004cf8 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004cf8:	1101                	addi	sp,sp,-32
    80004cfa:	ec06                	sd	ra,24(sp)
    80004cfc:	e822                	sd	s0,16(sp)
    80004cfe:	e426                	sd	s1,8(sp)
    80004d00:	e04a                	sd	s2,0(sp)
    80004d02:	1000                	addi	s0,sp,32
    80004d04:	84aa                	mv	s1,a0
    80004d06:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004d08:	f81fb0ef          	jal	80000c88 <acquire>
  if (writable) {
    80004d0c:	02090763          	beqz	s2,80004d3a <pipeclose+0x42>
    pi->writeopen = 0;
    80004d10:	2404aa23          	sw	zero,596(s1)
    wakeup(&pi->nread);
    80004d14:	24848513          	addi	a0,s1,584
    80004d18:	bcefd0ef          	jal	800020e6 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004d1c:	2504a783          	lw	a5,592(s1)
    80004d20:	e781                	bnez	a5,80004d28 <pipeclose+0x30>
    80004d22:	2544a783          	lw	a5,596(s1)
    80004d26:	c38d                	beqz	a5,80004d48 <pipeclose+0x50>
    release(&pi->lock);
    /* MODULE 8: Lock Statistics */
    destroylock(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80004d28:	8526                	mv	a0,s1
    80004d2a:	82afc0ef          	jal	80000d54 <release>
}
    80004d2e:	60e2                	ld	ra,24(sp)
    80004d30:	6442                	ld	s0,16(sp)
    80004d32:	64a2                	ld	s1,8(sp)
    80004d34:	6902                	ld	s2,0(sp)
    80004d36:	6105                	addi	sp,sp,32
    80004d38:	8082                	ret
    pi->readopen = 0;
    80004d3a:	2404a823          	sw	zero,592(s1)
    wakeup(&pi->nwrite);
    80004d3e:	24c48513          	addi	a0,s1,588
    80004d42:	ba4fd0ef          	jal	800020e6 <wakeup>
    80004d46:	bfd9                	j	80004d1c <pipeclose+0x24>
    release(&pi->lock);
    80004d48:	8526                	mv	a0,s1
    80004d4a:	80afc0ef          	jal	80000d54 <release>
    destroylock(&pi->lock);
    80004d4e:	8526                	mv	a0,s1
    80004d50:	eb1fb0ef          	jal	80000c00 <destroylock>
    kfree((char *)pi);
    80004d54:	8526                	mv	a0,s1
    80004d56:	d33fb0ef          	jal	80000a88 <kfree>
    80004d5a:	bfd1                	j	80004d2e <pipeclose+0x36>

0000000080004d5c <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004d5c:	7159                	addi	sp,sp,-112
    80004d5e:	f486                	sd	ra,104(sp)
    80004d60:	f0a2                	sd	s0,96(sp)
    80004d62:	eca6                	sd	s1,88(sp)
    80004d64:	e8ca                	sd	s2,80(sp)
    80004d66:	e4ce                	sd	s3,72(sp)
    80004d68:	e0d2                	sd	s4,64(sp)
    80004d6a:	fc56                	sd	s5,56(sp)
    80004d6c:	1880                	addi	s0,sp,112
    80004d6e:	84aa                	mv	s1,a0
    80004d70:	8aae                	mv	s5,a1
    80004d72:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004d74:	c91fc0ef          	jal	80001a04 <myproc>
    80004d78:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004d7a:	8526                	mv	a0,s1
    80004d7c:	f0dfb0ef          	jal	80000c88 <acquire>
  while (i < n) {
    80004d80:	0f405a63          	blez	s4,80004e74 <pipewrite+0x118>
    80004d84:	f85a                	sd	s6,48(sp)
    80004d86:	f45e                	sd	s7,40(sp)
    80004d88:	f062                	sd	s8,32(sp)
    80004d8a:	ec66                	sd	s9,24(sp)
    80004d8c:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004d8e:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004d90:	f9f40c13          	addi	s8,s0,-97
    80004d94:	4b85                	li	s7,1
    80004d96:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004d98:	24848d13          	addi	s10,s1,584
      sleep_prepare(&pi->nwrite);
    80004d9c:	24c48c93          	addi	s9,s1,588
    80004da0:	a0a1                	j	80004de8 <pipewrite+0x8c>
      release(&pi->lock);
    80004da2:	8526                	mv	a0,s1
    80004da4:	fb1fb0ef          	jal	80000d54 <release>
      return -1;
    80004da8:	597d                	li	s2,-1
    80004daa:	7b42                	ld	s6,48(sp)
    80004dac:	7ba2                	ld	s7,40(sp)
    80004dae:	7c02                	ld	s8,32(sp)
    80004db0:	6ce2                	ld	s9,24(sp)
    80004db2:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004db4:	854a                	mv	a0,s2
    80004db6:	70a6                	ld	ra,104(sp)
    80004db8:	7406                	ld	s0,96(sp)
    80004dba:	64e6                	ld	s1,88(sp)
    80004dbc:	6946                	ld	s2,80(sp)
    80004dbe:	69a6                	ld	s3,72(sp)
    80004dc0:	6a06                	ld	s4,64(sp)
    80004dc2:	7ae2                	ld	s5,56(sp)
    80004dc4:	6165                	addi	sp,sp,112
    80004dc6:	8082                	ret
      wakeup(&pi->nread);
    80004dc8:	856a                	mv	a0,s10
    80004dca:	b1cfd0ef          	jal	800020e6 <wakeup>
      sleep_prepare(&pi->nwrite);
    80004dce:	8566                	mv	a0,s9
    80004dd0:	aaafd0ef          	jal	8000207a <sleep_prepare>
      release(&pi->lock);
    80004dd4:	8526                	mv	a0,s1
    80004dd6:	f7ffb0ef          	jal	80000d54 <release>
      sleep();
    80004dda:	adcfd0ef          	jal	800020b6 <sleep>
      acquire(&pi->lock);
    80004dde:	8526                	mv	a0,s1
    80004de0:	ea9fb0ef          	jal	80000c88 <acquire>
  while (i < n) {
    80004de4:	07495b63          	bge	s2,s4,80004e5a <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004de8:	2504a783          	lw	a5,592(s1)
    80004dec:	dbdd                	beqz	a5,80004da2 <pipewrite+0x46>
    80004dee:	854e                	mv	a0,s3
    80004df0:	d04fd0ef          	jal	800022f4 <killed>
    80004df4:	f55d                	bnez	a0,80004da2 <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004df6:	2484a783          	lw	a5,584(s1)
    80004dfa:	24c4a703          	lw	a4,588(s1)
    80004dfe:	2007879b          	addiw	a5,a5,512
    80004e02:	fcf703e3          	beq	a4,a5,80004dc8 <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004e06:	875e                	mv	a4,s7
    80004e08:	015906b3          	add	a3,s2,s5
    80004e0c:	8662                	mv	a2,s8
    80004e0e:	0789b583          	ld	a1,120(s3)
    80004e12:	0809b503          	ld	a0,128(s3)
    80004e16:	907fc0ef          	jal	8000171c <copyin>
    80004e1a:	03650163          	beq	a0,s6,80004e3c <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004e1e:	24c4a783          	lw	a5,588(s1)
    80004e22:	0017871b          	addiw	a4,a5,1
    80004e26:	24e4a623          	sw	a4,588(s1)
    80004e2a:	1ff7f793          	andi	a5,a5,511
    80004e2e:	97a6                	add	a5,a5,s1
    80004e30:	f9f44703          	lbu	a4,-97(s0)
    80004e34:	04e78423          	sb	a4,72(a5)
      i++;
    80004e38:	2905                	addiw	s2,s2,1
    80004e3a:	b76d                	j	80004de4 <pipewrite+0x88>
        if (i == 0)
    80004e3c:	00090863          	beqz	s2,80004e4c <pipewrite+0xf0>
    80004e40:	7b42                	ld	s6,48(sp)
    80004e42:	7ba2                	ld	s7,40(sp)
    80004e44:	7c02                	ld	s8,32(sp)
    80004e46:	6ce2                	ld	s9,24(sp)
    80004e48:	6d42                	ld	s10,16(sp)
    80004e4a:	a829                	j	80004e64 <pipewrite+0x108>
          i = -1;
    80004e4c:	892a                	mv	s2,a0
        break;
    80004e4e:	7b42                	ld	s6,48(sp)
    80004e50:	7ba2                	ld	s7,40(sp)
    80004e52:	7c02                	ld	s8,32(sp)
    80004e54:	6ce2                	ld	s9,24(sp)
    80004e56:	6d42                	ld	s10,16(sp)
    80004e58:	a031                	j	80004e64 <pipewrite+0x108>
    80004e5a:	7b42                	ld	s6,48(sp)
    80004e5c:	7ba2                	ld	s7,40(sp)
    80004e5e:	7c02                	ld	s8,32(sp)
    80004e60:	6ce2                	ld	s9,24(sp)
    80004e62:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004e64:	24848513          	addi	a0,s1,584
    80004e68:	a7efd0ef          	jal	800020e6 <wakeup>
  release(&pi->lock);
    80004e6c:	8526                	mv	a0,s1
    80004e6e:	ee7fb0ef          	jal	80000d54 <release>
  return i;
    80004e72:	b789                	j	80004db4 <pipewrite+0x58>
  int i = 0;
    80004e74:	4901                	li	s2,0
    80004e76:	b7fd                	j	80004e64 <pipewrite+0x108>

0000000080004e78 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004e78:	711d                	addi	sp,sp,-96
    80004e7a:	ec86                	sd	ra,88(sp)
    80004e7c:	e8a2                	sd	s0,80(sp)
    80004e7e:	e4a6                	sd	s1,72(sp)
    80004e80:	e0ca                	sd	s2,64(sp)
    80004e82:	fc4e                	sd	s3,56(sp)
    80004e84:	f852                	sd	s4,48(sp)
    80004e86:	f456                	sd	s5,40(sp)
    80004e88:	1080                	addi	s0,sp,96
    80004e8a:	84aa                	mv	s1,a0
    80004e8c:	89ae                	mv	s3,a1
    80004e8e:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004e90:	b75fc0ef          	jal	80001a04 <myproc>
    80004e94:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004e96:	8526                	mv	a0,s1
    80004e98:	df1fb0ef          	jal	80000c88 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004e9c:	0d505263          	blez	s5,80004f60 <piperead+0xe8>
    80004ea0:	2484a703          	lw	a4,584(s1)
    80004ea4:	24c4a783          	lw	a5,588(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004ea8:	24848a13          	addi	s4,s1,584
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004eac:	02f71e63          	bne	a4,a5,80004ee8 <piperead+0x70>
    80004eb0:	2544a783          	lw	a5,596(s1)
    80004eb4:	c3b9                	beqz	a5,80004efa <piperead+0x82>
    if (killed(pr)) {
    80004eb6:	854a                	mv	a0,s2
    80004eb8:	c3cfd0ef          	jal	800022f4 <killed>
    80004ebc:	e915                	bnez	a0,80004ef0 <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004ebe:	8552                	mv	a0,s4
    80004ec0:	9bafd0ef          	jal	8000207a <sleep_prepare>
    release(&pi->lock);
    80004ec4:	8526                	mv	a0,s1
    80004ec6:	e8ffb0ef          	jal	80000d54 <release>
    sleep();
    80004eca:	9ecfd0ef          	jal	800020b6 <sleep>
    acquire(&pi->lock);
    80004ece:	8526                	mv	a0,s1
    80004ed0:	db9fb0ef          	jal	80000c88 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004ed4:	2484a703          	lw	a4,584(s1)
    80004ed8:	24c4a783          	lw	a5,588(s1)
    80004edc:	fcf70ae3          	beq	a4,a5,80004eb0 <piperead+0x38>
    80004ee0:	f05a                	sd	s6,32(sp)
    80004ee2:	ec5e                	sd	s7,24(sp)
    80004ee4:	e862                	sd	s8,16(sp)
    80004ee6:	a829                	j	80004f00 <piperead+0x88>
    80004ee8:	f05a                	sd	s6,32(sp)
    80004eea:	ec5e                	sd	s7,24(sp)
    80004eec:	e862                	sd	s8,16(sp)
    80004eee:	a809                	j	80004f00 <piperead+0x88>
      release(&pi->lock);
    80004ef0:	8526                	mv	a0,s1
    80004ef2:	e63fb0ef          	jal	80000d54 <release>
      return -1;
    80004ef6:	5a7d                	li	s4,-1
    80004ef8:	a8a5                	j	80004f70 <piperead+0xf8>
    80004efa:	f05a                	sd	s6,32(sp)
    80004efc:	ec5e                	sd	s7,24(sp)
    80004efe:	e862                	sd	s8,16(sp)
{
    80004f00:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004f02:	faf40c13          	addi	s8,s0,-81
    80004f06:	4b85                	li	s7,1
    80004f08:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80004f0a:	2484a783          	lw	a5,584(s1)
    80004f0e:	24c4a703          	lw	a4,588(s1)
    80004f12:	06f70e63          	beq	a4,a5,80004f8e <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    80004f16:	1ff7f793          	andi	a5,a5,511
    80004f1a:	97a6                	add	a5,a5,s1
    80004f1c:	0487c783          	lbu	a5,72(a5)
    80004f20:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004f24:	875e                	mv	a4,s7
    80004f26:	86e2                	mv	a3,s8
    80004f28:	864e                	mv	a2,s3
    80004f2a:	07893583          	ld	a1,120(s2)
    80004f2e:	08093503          	ld	a0,128(s2)
    80004f32:	f24fc0ef          	jal	80001656 <copyout>
    80004f36:	01650f63          	beq	a0,s6,80004f54 <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004f3a:	2484a783          	lw	a5,584(s1)
    80004f3e:	2785                	addiw	a5,a5,1
    80004f40:	24f4a423          	sw	a5,584(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004f44:	2a05                	addiw	s4,s4,1
    80004f46:	0985                	addi	s3,s3,1
    80004f48:	fd4a91e3          	bne	s5,s4,80004f0a <piperead+0x92>
    80004f4c:	7b02                	ld	s6,32(sp)
    80004f4e:	6be2                	ld	s7,24(sp)
    80004f50:	6c42                	ld	s8,16(sp)
    80004f52:	a801                	j	80004f62 <piperead+0xea>
      if (i == 0)
    80004f54:	020a0863          	beqz	s4,80004f84 <piperead+0x10c>
    80004f58:	7b02                	ld	s6,32(sp)
    80004f5a:	6be2                	ld	s7,24(sp)
    80004f5c:	6c42                	ld	s8,16(sp)
    80004f5e:	a011                	j	80004f62 <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004f60:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004f62:	24c48513          	addi	a0,s1,588
    80004f66:	980fd0ef          	jal	800020e6 <wakeup>
  release(&pi->lock);
    80004f6a:	8526                	mv	a0,s1
    80004f6c:	de9fb0ef          	jal	80000d54 <release>
  return i;
}
    80004f70:	8552                	mv	a0,s4
    80004f72:	60e6                	ld	ra,88(sp)
    80004f74:	6446                	ld	s0,80(sp)
    80004f76:	64a6                	ld	s1,72(sp)
    80004f78:	6906                	ld	s2,64(sp)
    80004f7a:	79e2                	ld	s3,56(sp)
    80004f7c:	7a42                	ld	s4,48(sp)
    80004f7e:	7aa2                	ld	s5,40(sp)
    80004f80:	6125                	addi	sp,sp,96
    80004f82:	8082                	ret
        i = -1;
    80004f84:	8a2a                	mv	s4,a0
    80004f86:	7b02                	ld	s6,32(sp)
    80004f88:	6be2                	ld	s7,24(sp)
    80004f8a:	6c42                	ld	s8,16(sp)
    80004f8c:	bfd9                	j	80004f62 <piperead+0xea>
    80004f8e:	7b02                	ld	s6,32(sp)
    80004f90:	6be2                	ld	s7,24(sp)
    80004f92:	6c42                	ld	s8,16(sp)
    80004f94:	b7f9                	j	80004f62 <piperead+0xea>

0000000080004f96 <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004f96:	1141                	addi	sp,sp,-16
    80004f98:	e406                	sd	ra,8(sp)
    80004f9a:	e022                	sd	s0,0(sp)
    80004f9c:	0800                	addi	s0,sp,16
    80004f9e:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80004fa0:	0035151b          	slliw	a0,a0,0x3
    80004fa4:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80004fa6:	8b89                	andi	a5,a5,2
    80004fa8:	c399                	beqz	a5,80004fae <flags2perm+0x18>
    perm |= PTE_W;
    80004faa:	00456513          	ori	a0,a0,4
  return perm;
}
    80004fae:	60a2                	ld	ra,8(sp)
    80004fb0:	6402                	ld	s0,0(sp)
    80004fb2:	0141                	addi	sp,sp,16
    80004fb4:	8082                	ret

0000000080004fb6 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004fb6:	df010113          	addi	sp,sp,-528
    80004fba:	20113423          	sd	ra,520(sp)
    80004fbe:	20813023          	sd	s0,512(sp)
    80004fc2:	ffa6                	sd	s1,504(sp)
    80004fc4:	fbca                	sd	s2,496(sp)
    80004fc6:	0c00                	addi	s0,sp,528
    80004fc8:	892a                	mv	s2,a0
    80004fca:	e0a43023          	sd	a0,-512(s0)
    80004fce:	e0b43423          	sd	a1,-504(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004fd2:	a33fc0ef          	jal	80001a04 <myproc>
    80004fd6:	84aa                	mv	s1,a0

  begin_op();
    80004fd8:	af2ff0ef          	jal	800042ca <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004fdc:	854a                	mv	a0,s2
    80004fde:	906ff0ef          	jal	800040e4 <namei>
    80004fe2:	c125                	beqz	a0,80005042 <kexec+0x8c>
    80004fe4:	f7ce                	sd	s3,488(sp)
    80004fe6:	89aa                	mv	s3,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004fe8:	fdcfe0ef          	jal	800037c4 <ilock>

  // MODULE 5: Enforce execute permission
  if (check_perm(ip, PERM_EXEC) < 0)
    80004fec:	4585                	li	a1,1
    80004fee:	854e                	mv	a0,s3
    80004ff0:	8d9fe0ef          	jal	800038c8 <check_perm>
    80004ff4:	02054763          	bltz	a0,80005022 <kexec+0x6c>
    goto bad;

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004ff8:	04000713          	li	a4,64
    80004ffc:	4681                	li	a3,0
    80004ffe:	e5040613          	addi	a2,s0,-432
    80005002:	4581                	li	a1,0
    80005004:	854e                	mv	a0,s3
    80005006:	c19fe0ef          	jal	80003c1e <readi>
    8000500a:	04000793          	li	a5,64
    8000500e:	00f51a63          	bne	a0,a5,80005022 <kexec+0x6c>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80005012:	e5042703          	lw	a4,-432(s0)
    80005016:	464c47b7          	lui	a5,0x464c4
    8000501a:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000501e:	02f70663          	beq	a4,a5,8000504a <kexec+0x94>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80005022:	854e                	mv	a0,s3
    80005024:	a75fe0ef          	jal	80003a98 <iunlockput>
    end_op();
    80005028:	b2eff0ef          	jal	80004356 <end_op>
  }
  return -1;
    8000502c:	557d                	li	a0,-1
    8000502e:	79be                	ld	s3,488(sp)
}
    80005030:	20813083          	ld	ra,520(sp)
    80005034:	20013403          	ld	s0,512(sp)
    80005038:	74fe                	ld	s1,504(sp)
    8000503a:	795e                	ld	s2,496(sp)
    8000503c:	21010113          	addi	sp,sp,528
    80005040:	8082                	ret
    end_op();
    80005042:	b14ff0ef          	jal	80004356 <end_op>
    return -1;
    80005046:	557d                	li	a0,-1
    80005048:	b7e5                	j	80005030 <kexec+0x7a>
    8000504a:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    8000504c:	8526                	mv	a0,s1
    8000504e:	abdfc0ef          	jal	80001b0a <proc_pagetable>
    80005052:	8b2a                	mv	s6,a0
    80005054:	26050e63          	beqz	a0,800052d0 <kexec+0x31a>
    80005058:	f3d2                	sd	s4,480(sp)
    8000505a:	efd6                	sd	s5,472(sp)
    8000505c:	e7de                	sd	s7,456(sp)
    8000505e:	e3e2                	sd	s8,448(sp)
    80005060:	ff66                	sd	s9,440(sp)
    80005062:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80005064:	e8845783          	lhu	a5,-376(s0)
    80005068:	14078063          	beqz	a5,800051a8 <kexec+0x1f2>
    8000506c:	f76e                	sd	s11,424(sp)
    8000506e:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80005072:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80005074:	4d01                	li	s10,0
    if (ph.vaddr % PGSIZE != 0)
    80005076:	6c85                	lui	s9,0x1
    80005078:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    8000507c:	def43823          	sd	a5,-528(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80005080:	6a85                	lui	s5,0x1
    80005082:	a8b1                	j	800050de <kexec+0x128>
      panic("loadseg: address should exist");
    80005084:	00004517          	auipc	a0,0x4
    80005088:	54450513          	addi	a0,a0,1348 # 800095c8 <etext+0x5c8>
    8000508c:	fcafb0ef          	jal	80000856 <panic>
    if (sz - i < PGSIZE)
    80005090:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80005092:	874a                	mv	a4,s2
    80005094:	009b86bb          	addw	a3,s7,s1
    80005098:	4581                	li	a1,0
    8000509a:	854e                	mv	a0,s3
    8000509c:	b83fe0ef          	jal	80003c1e <readi>
    800050a0:	22a91c63          	bne	s2,a0,800052d8 <kexec+0x322>
  for (i = 0; i < sz; i += PGSIZE) {
    800050a4:	009a84bb          	addw	s1,s5,s1
    800050a8:	0344f263          	bgeu	s1,s4,800050cc <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    800050ac:	02049593          	slli	a1,s1,0x20
    800050b0:	9181                	srli	a1,a1,0x20
    800050b2:	95e2                	add	a1,a1,s8
    800050b4:	855a                	mv	a0,s6
    800050b6:	826fc0ef          	jal	800010dc <walkaddr>
    800050ba:	862a                	mv	a2,a0
    if (pa == 0)
    800050bc:	d561                	beqz	a0,80005084 <kexec+0xce>
    if (sz - i < PGSIZE)
    800050be:	409a07bb          	subw	a5,s4,s1
    800050c2:	893e                	mv	s2,a5
    800050c4:	fcfcf6e3          	bgeu	s9,a5,80005090 <kexec+0xda>
    800050c8:	8956                	mv	s2,s5
    800050ca:	b7d9                	j	80005090 <kexec+0xda>
    sz = sz1;
    800050cc:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    800050d0:	2d05                	addiw	s10,s10,1
    800050d2:	038d869b          	addiw	a3,s11,56
    800050d6:	e8845783          	lhu	a5,-376(s0)
    800050da:	06fd5f63          	bge	s10,a5,80005158 <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800050de:	8db6                	mv	s11,a3
    800050e0:	03800713          	li	a4,56
    800050e4:	e1840613          	addi	a2,s0,-488
    800050e8:	4581                	li	a1,0
    800050ea:	854e                	mv	a0,s3
    800050ec:	b33fe0ef          	jal	80003c1e <readi>
    800050f0:	03800793          	li	a5,56
    800050f4:	1ef51063          	bne	a0,a5,800052d4 <kexec+0x31e>
    if (ph.type != ELF_PROG_LOAD)
    800050f8:	e1842783          	lw	a5,-488(s0)
    800050fc:	4705                	li	a4,1
    800050fe:	fce799e3          	bne	a5,a4,800050d0 <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    80005102:	e4043483          	ld	s1,-448(s0)
    80005106:	e3843783          	ld	a5,-456(s0)
    8000510a:	1ef4e563          	bltu	s1,a5,800052f4 <kexec+0x33e>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    8000510e:	e2843783          	ld	a5,-472(s0)
    80005112:	94be                	add	s1,s1,a5
    80005114:	1ef4e363          	bltu	s1,a5,800052fa <kexec+0x344>
    if (ph.vaddr % PGSIZE != 0)
    80005118:	df043703          	ld	a4,-528(s0)
    8000511c:	8ff9                	and	a5,a5,a4
    8000511e:	1e079163          	bnez	a5,80005300 <kexec+0x34a>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80005122:	e1c42503          	lw	a0,-484(s0)
    80005126:	e71ff0ef          	jal	80004f96 <flags2perm>
    8000512a:	86aa                	mv	a3,a0
    8000512c:	8626                	mv	a2,s1
    8000512e:	85ca                	mv	a1,s2
    80005130:	855a                	mv	a0,s6
    80005132:	a90fc0ef          	jal	800013c2 <uvmalloc>
    80005136:	dea43c23          	sd	a0,-520(s0)
    8000513a:	1c050663          	beqz	a0,80005306 <kexec+0x350>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    8000513e:	e3842a03          	lw	s4,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80005142:	000a0863          	beqz	s4,80005152 <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80005146:	e2843c03          	ld	s8,-472(s0)
    8000514a:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    8000514e:	4481                	li	s1,0
    80005150:	bfb1                	j	800050ac <kexec+0xf6>
    sz = sz1;
    80005152:	df843903          	ld	s2,-520(s0)
    80005156:	bfad                	j	800050d0 <kexec+0x11a>
    80005158:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    8000515a:	854e                	mv	a0,s3
    8000515c:	93dfe0ef          	jal	80003a98 <iunlockput>
  end_op();
    80005160:	9f6ff0ef          	jal	80004356 <end_op>
  p = myproc();
    80005164:	8a1fc0ef          	jal	80001a04 <myproc>
    80005168:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    8000516a:	07853a83          	ld	s5,120(a0)
  sz = PGROUNDUP(sz);
    8000516e:	6c05                	lui	s8,0x1
    80005170:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    80005172:	9c4a                	add	s8,s8,s2
    80005174:	77fd                	lui	a5,0xfffff
    80005176:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    8000517a:	4691                	li	a3,4
    8000517c:	6609                	lui	a2,0x2
    8000517e:	9662                	add	a2,a2,s8
    80005180:	85e2                	mv	a1,s8
    80005182:	855a                	mv	a0,s6
    80005184:	a3efc0ef          	jal	800013c2 <uvmalloc>
    80005188:	892a                	mv	s2,a0
    8000518a:	e10d                	bnez	a0,800051ac <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    8000518c:	85e2                	mv	a1,s8
    8000518e:	855a                	mv	a0,s6
    80005190:	9fffc0ef          	jal	80001b8e <proc_freepagetable>
  return -1;
    80005194:	557d                	li	a0,-1
    80005196:	79be                	ld	s3,488(sp)
    80005198:	7a1e                	ld	s4,480(sp)
    8000519a:	6afe                	ld	s5,472(sp)
    8000519c:	6b5e                	ld	s6,464(sp)
    8000519e:	6bbe                	ld	s7,456(sp)
    800051a0:	6c1e                	ld	s8,448(sp)
    800051a2:	7cfa                	ld	s9,440(sp)
    800051a4:	7d5a                	ld	s10,432(sp)
    800051a6:	b569                	j	80005030 <kexec+0x7a>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800051a8:	4901                	li	s2,0
    800051aa:	bf45                	j	8000515a <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    800051ac:	75f9                	lui	a1,0xffffe
    800051ae:	95aa                	add	a1,a1,a0
    800051b0:	855a                	mv	a0,s6
    800051b2:	be2fc0ef          	jal	80001594 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    800051b6:	80090a13          	addi	s4,s2,-2048
    800051ba:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    800051be:	e0843783          	ld	a5,-504(s0)
    800051c2:	6388                	ld	a0,0(a5)
    800051c4:	c555                	beqz	a0,80005270 <kexec+0x2ba>
  sp = sz;
    800051c6:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    800051c8:	4481                	li	s1,0
    ustack[argc] = sp;
    800051ca:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    800051ce:	d59fb0ef          	jal	80000f26 <strlen>
    800051d2:	0015079b          	addiw	a5,a0,1
    800051d6:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    800051da:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    800051de:	134c6763          	bltu	s8,s4,8000530c <kexec+0x356>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    800051e2:	e0843d03          	ld	s10,-504(s0)
    800051e6:	000d3c83          	ld	s9,0(s10)
    800051ea:	8566                	mv	a0,s9
    800051ec:	d3bfb0ef          	jal	80000f26 <strlen>
    800051f0:	0015071b          	addiw	a4,a0,1
    800051f4:	86e6                	mv	a3,s9
    800051f6:	8662                	mv	a2,s8
    800051f8:	85ca                	mv	a1,s2
    800051fa:	855a                	mv	a0,s6
    800051fc:	c5afc0ef          	jal	80001656 <copyout>
    80005200:	10054863          	bltz	a0,80005310 <kexec+0x35a>
    ustack[argc] = sp;
    80005204:	00349793          	slli	a5,s1,0x3
    80005208:	97de                	add	a5,a5,s7
    8000520a:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffc9ba8>
  for (argc = 0; argv[argc]; argc++) {
    8000520e:	0485                	addi	s1,s1,1
    80005210:	008d0793          	addi	a5,s10,8
    80005214:	e0f43423          	sd	a5,-504(s0)
    80005218:	008d3503          	ld	a0,8(s10)
    8000521c:	f94d                	bnez	a0,800051ce <kexec+0x218>
  ustack[argc] = 0;
    8000521e:	00349793          	slli	a5,s1,0x3
    80005222:	fa078793          	addi	a5,a5,-96
    80005226:	ff040713          	addi	a4,s0,-16
    8000522a:	97ba                	add	a5,a5,a4
    8000522c:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80005230:	00349713          	slli	a4,s1,0x3
    80005234:	0721                	addi	a4,a4,8
    80005236:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    8000523a:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    8000523e:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    80005240:	f54be6e3          	bltu	s7,s4,8000518c <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80005244:	e9040693          	addi	a3,s0,-368
    80005248:	865e                	mv	a2,s7
    8000524a:	85ca                	mv	a1,s2
    8000524c:	855a                	mv	a0,s6
    8000524e:	c08fc0ef          	jal	80001656 <copyout>
    80005252:	f2054de3          	bltz	a0,8000518c <kexec+0x1d6>
  p->trapframe->a1 = sp;
    80005256:	0889b783          	ld	a5,136(s3)
    8000525a:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    8000525e:	e0043783          	ld	a5,-512(s0)
    80005262:	0007c703          	lbu	a4,0(a5)
    80005266:	c30d                	beqz	a4,80005288 <kexec+0x2d2>
    80005268:	0785                	addi	a5,a5,1
    if (*s == '/')
    8000526a:	02f00693          	li	a3,47
    8000526e:	a801                	j	8000527e <kexec+0x2c8>
  sp = sz;
    80005270:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80005272:	4481                	li	s1,0
    80005274:	b76d                	j	8000521e <kexec+0x268>
  for (last = s = path; *s; s++)
    80005276:	0785                	addi	a5,a5,1
    80005278:	fff7c703          	lbu	a4,-1(a5)
    8000527c:	c711                	beqz	a4,80005288 <kexec+0x2d2>
    if (*s == '/')
    8000527e:	fed71ce3          	bne	a4,a3,80005276 <kexec+0x2c0>
      last = s + 1;
    80005282:	e0f43023          	sd	a5,-512(s0)
    80005286:	bfc5                	j	80005276 <kexec+0x2c0>
  safestrcpy(p->name, last, sizeof(p->name));
    80005288:	4641                	li	a2,16
    8000528a:	e0043583          	ld	a1,-512(s0)
    8000528e:	18898513          	addi	a0,s3,392
    80005292:	c5ffb0ef          	jal	80000ef0 <safestrcpy>
  oldpagetable = p->pagetable;
    80005296:	0809b503          	ld	a0,128(s3)
  p->pagetable = pagetable;
    8000529a:	0969b023          	sd	s6,128(s3)
  p->sz = sz;
    8000529e:	0729bc23          	sd	s2,120(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    800052a2:	0889b783          	ld	a5,136(s3)
    800052a6:	e6843703          	ld	a4,-408(s0)
    800052aa:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    800052ac:	0889b783          	ld	a5,136(s3)
    800052b0:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    800052b4:	85d6                	mv	a1,s5
    800052b6:	8d9fc0ef          	jal	80001b8e <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    800052ba:	0004851b          	sext.w	a0,s1
    800052be:	79be                	ld	s3,488(sp)
    800052c0:	7a1e                	ld	s4,480(sp)
    800052c2:	6afe                	ld	s5,472(sp)
    800052c4:	6b5e                	ld	s6,464(sp)
    800052c6:	6bbe                	ld	s7,456(sp)
    800052c8:	6c1e                	ld	s8,448(sp)
    800052ca:	7cfa                	ld	s9,440(sp)
    800052cc:	7d5a                	ld	s10,432(sp)
    800052ce:	b38d                	j	80005030 <kexec+0x7a>
    800052d0:	6b5e                	ld	s6,464(sp)
    800052d2:	bb81                	j	80005022 <kexec+0x6c>
    800052d4:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    800052d8:	df843583          	ld	a1,-520(s0)
    800052dc:	855a                	mv	a0,s6
    800052de:	8b1fc0ef          	jal	80001b8e <proc_freepagetable>
  if (ip) {
    800052e2:	7a1e                	ld	s4,480(sp)
    800052e4:	6afe                	ld	s5,472(sp)
    800052e6:	6b5e                	ld	s6,464(sp)
    800052e8:	6bbe                	ld	s7,456(sp)
    800052ea:	6c1e                	ld	s8,448(sp)
    800052ec:	7cfa                	ld	s9,440(sp)
    800052ee:	7d5a                	ld	s10,432(sp)
    800052f0:	7dba                	ld	s11,424(sp)
    800052f2:	bb05                	j	80005022 <kexec+0x6c>
    800052f4:	df243c23          	sd	s2,-520(s0)
    800052f8:	b7c5                	j	800052d8 <kexec+0x322>
    800052fa:	df243c23          	sd	s2,-520(s0)
    800052fe:	bfe9                	j	800052d8 <kexec+0x322>
    80005300:	df243c23          	sd	s2,-520(s0)
    80005304:	bfd1                	j	800052d8 <kexec+0x322>
    80005306:	df243c23          	sd	s2,-520(s0)
    8000530a:	b7f9                	j	800052d8 <kexec+0x322>
  sz = sz1;
    8000530c:	8c4a                	mv	s8,s2
    8000530e:	bdbd                	j	8000518c <kexec+0x1d6>
    80005310:	8c4a                	mv	s8,s2
    80005312:	bdad                	j	8000518c <kexec+0x1d6>

0000000080005314 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005314:	7179                	addi	sp,sp,-48
    80005316:	f406                	sd	ra,40(sp)
    80005318:	f022                	sd	s0,32(sp)
    8000531a:	ec26                	sd	s1,24(sp)
    8000531c:	e84a                	sd	s2,16(sp)
    8000531e:	1800                	addi	s0,sp,48
    80005320:	892e                	mv	s2,a1
    80005322:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80005324:	fdc40593          	addi	a1,s0,-36
    80005328:	86dfd0ef          	jal	80002b94 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    8000532c:	fdc42703          	lw	a4,-36(s0)
    80005330:	47bd                	li	a5,15
    80005332:	02e7ea63          	bltu	a5,a4,80005366 <argfd+0x52>
    80005336:	ecefc0ef          	jal	80001a04 <myproc>
    8000533a:	fdc42703          	lw	a4,-36(s0)
    8000533e:	00371793          	slli	a5,a4,0x3
    80005342:	10078793          	addi	a5,a5,256
    80005346:	953e                	add	a0,a0,a5
    80005348:	611c                	ld	a5,0(a0)
    8000534a:	c385                	beqz	a5,8000536a <argfd+0x56>
    return -1;
  if (pfd)
    8000534c:	00090463          	beqz	s2,80005354 <argfd+0x40>
    *pfd = fd;
    80005350:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80005354:	4501                	li	a0,0
  if (pf)
    80005356:	c091                	beqz	s1,8000535a <argfd+0x46>
    *pf = f;
    80005358:	e09c                	sd	a5,0(s1)
}
    8000535a:	70a2                	ld	ra,40(sp)
    8000535c:	7402                	ld	s0,32(sp)
    8000535e:	64e2                	ld	s1,24(sp)
    80005360:	6942                	ld	s2,16(sp)
    80005362:	6145                	addi	sp,sp,48
    80005364:	8082                	ret
    return -1;
    80005366:	557d                	li	a0,-1
    80005368:	bfcd                	j	8000535a <argfd+0x46>
    8000536a:	557d                	li	a0,-1
    8000536c:	b7fd                	j	8000535a <argfd+0x46>

000000008000536e <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    8000536e:	1101                	addi	sp,sp,-32
    80005370:	ec06                	sd	ra,24(sp)
    80005372:	e822                	sd	s0,16(sp)
    80005374:	e426                	sd	s1,8(sp)
    80005376:	1000                	addi	s0,sp,32
    80005378:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    8000537a:	e8afc0ef          	jal	80001a04 <myproc>
    8000537e:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80005380:	10050793          	addi	a5,a0,256
    80005384:	4501                	li	a0,0
    80005386:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80005388:	6398                	ld	a4,0(a5)
    8000538a:	cb19                	beqz	a4,800053a0 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    8000538c:	2505                	addiw	a0,a0,1
    8000538e:	07a1                	addi	a5,a5,8
    80005390:	fed51ce3          	bne	a0,a3,80005388 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005394:	557d                	li	a0,-1
}
    80005396:	60e2                	ld	ra,24(sp)
    80005398:	6442                	ld	s0,16(sp)
    8000539a:	64a2                	ld	s1,8(sp)
    8000539c:	6105                	addi	sp,sp,32
    8000539e:	8082                	ret
      p->ofile[fd] = f;
    800053a0:	00351793          	slli	a5,a0,0x3
    800053a4:	10078793          	addi	a5,a5,256
    800053a8:	963e                	add	a2,a2,a5
    800053aa:	e204                	sd	s1,0(a2)
      return fd;
    800053ac:	b7ed                	j	80005396 <fdalloc+0x28>

00000000800053ae <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    800053ae:	715d                	addi	sp,sp,-80
    800053b0:	e486                	sd	ra,72(sp)
    800053b2:	e0a2                	sd	s0,64(sp)
    800053b4:	fc26                	sd	s1,56(sp)
    800053b6:	f84a                	sd	s2,48(sp)
    800053b8:	f44e                	sd	s3,40(sp)
    800053ba:	f052                	sd	s4,32(sp)
    800053bc:	ec56                	sd	s5,24(sp)
    800053be:	0880                	addi	s0,sp,80
    800053c0:	89ae                	mv	s3,a1
    800053c2:	8a32                	mv	s4,a2
    800053c4:	8ab6                	mv	s5,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    800053c6:	fb040593          	addi	a1,s0,-80
    800053ca:	d35fe0ef          	jal	800040fe <nameiparent>
    800053ce:	84aa                	mv	s1,a0
    800053d0:	12050163          	beqz	a0,800054f2 <create+0x144>
    return 0;

  ilock(dp);
    800053d4:	bf0fe0ef          	jal	800037c4 <ilock>

  if (dp->nlink == 0) {
    800053d8:	0aa49783          	lh	a5,170(s1)
    800053dc:	c7d9                	beqz	a5,8000546a <create+0xbc>
    iunlockput(dp);
    return 0;
  }

  // MODULE 5: Check write permission on parent directory dp
  if (check_perm(dp, PERM_WRITE) < 0) {
    800053de:	4589                	li	a1,2
    800053e0:	8526                	mv	a0,s1
    800053e2:	ce6fe0ef          	jal	800038c8 <check_perm>
    800053e6:	08054763          	bltz	a0,80005474 <create+0xc6>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    800053ea:	4785                	li	a5,1
    800053ec:	08f99e63          	bne	s3,a5,80005488 <create+0xda>
    800053f0:	0aa49703          	lh	a4,170(s1)
    800053f4:	67a1                	lui	a5,0x8
    800053f6:	17fd                	addi	a5,a5,-1 # 7fff <_entry-0x7fff8001>
    800053f8:	08f70363          	beq	a4,a5,8000547e <create+0xd0>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    800053fc:	4601                	li	a2,0
    800053fe:	fb040593          	addi	a1,s0,-80
    80005402:	8526                	mv	a0,s1
    80005404:	a2dfe0ef          	jal	80003e30 <dirlookup>
    80005408:	892a                	mv	s2,a0
    8000540a:	14051463          	bnez	a0,80005552 <create+0x1a4>
    }
    iunlockput(ip);
    return 0;
  }

  if ((ip = ialloc(dp->dev, type)) == 0) {
    8000540e:	85ce                	mv	a1,s3
    80005410:	4088                	lw	a0,0(s1)
    80005412:	a30fe0ef          	jal	80003642 <ialloc>
    80005416:	892a                	mv	s2,a0
    80005418:	cd45                	beqz	a0,800054d0 <create+0x122>
    iunlockput(dp);
    return 0;
  }

  ilock(ip);
    8000541a:	baafe0ef          	jal	800037c4 <ilock>
  ip->major = major;
    8000541e:	0b491323          	sh	s4,166(s2)
  ip->minor = minor;
    80005422:	0b591423          	sh	s5,168(s2)
  ip->nlink = 1;
    80005426:	4785                	li	a5,1
    80005428:	0af91523          	sh	a5,170(s2)

  // MODULE 5: Initialize ownership and permissions
  struct proc *p = myproc();
    8000542c:	dd8fc0ef          	jal	80001a04 <myproc>
  ip->uid = p ? p->uid : 0;
    80005430:	4781                	li	a5,0
    80005432:	c119                	beqz	a0,80005438 <create+0x8a>
    80005434:	1d851783          	lh	a5,472(a0)
    80005438:	0af91823          	sh	a5,176(s2)
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    8000543c:	4785                	li	a5,1
    8000543e:	0af98c63          	beq	s3,a5,800054f6 <create+0x148>
    80005442:	1a400793          	li	a5,420
    80005446:	0af91923          	sh	a5,178(s2)

  iupdate(ip);
    8000544a:	854a                	mv	a0,s2
    8000544c:	ab2fe0ef          	jal	800036fe <iupdate>
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
      goto fail;
  }

  if (dirlink(dp, name, ip->inum) < 0)
    80005450:	00492603          	lw	a2,4(s2)
    80005454:	fb040593          	addi	a1,s0,-80
    80005458:	8526                	mv	a0,s1
    8000545a:	be1fe0ef          	jal	8000403a <dirlink>
    8000545e:	06054d63          	bltz	a0,800054d8 <create+0x12a>
    // now that success is guaranteed:
    dp->nlink++; // for ".."
    iupdate(dp);
  }

  iunlockput(dp);
    80005462:	8526                	mv	a0,s1
    80005464:	e34fe0ef          	jal	80003a98 <iunlockput>

  return ip;
    80005468:	a8fd                	j	80005566 <create+0x1b8>
    iunlockput(dp);
    8000546a:	8526                	mv	a0,s1
    8000546c:	e2cfe0ef          	jal	80003a98 <iunlockput>
    return 0;
    80005470:	4901                	li	s2,0
    80005472:	a8d5                	j	80005566 <create+0x1b8>
    iunlockput(dp);
    80005474:	8526                	mv	a0,s1
    80005476:	e22fe0ef          	jal	80003a98 <iunlockput>
    return 0;
    8000547a:	4901                	li	s2,0
    8000547c:	a0ed                	j	80005566 <create+0x1b8>
    iunlockput(dp);
    8000547e:	8526                	mv	a0,s1
    80005480:	e18fe0ef          	jal	80003a98 <iunlockput>
    return 0;
    80005484:	4901                	li	s2,0
    80005486:	a0c5                	j	80005566 <create+0x1b8>
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80005488:	4601                	li	a2,0
    8000548a:	fb040593          	addi	a1,s0,-80
    8000548e:	8526                	mv	a0,s1
    80005490:	9a1fe0ef          	jal	80003e30 <dirlookup>
    80005494:	892a                	mv	s2,a0
    80005496:	dd25                	beqz	a0,8000540e <create+0x60>
    iunlockput(dp);
    80005498:	8526                	mv	a0,s1
    8000549a:	dfefe0ef          	jal	80003a98 <iunlockput>
    ilock(ip);
    8000549e:	854a                	mv	a0,s2
    800054a0:	b24fe0ef          	jal	800037c4 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE)) {
    800054a4:	4789                	li	a5,2
    800054a6:	0af99c63          	bne	s3,a5,8000555e <create+0x1b0>
    800054aa:	0a495783          	lhu	a5,164(s2)
    800054ae:	37f9                	addiw	a5,a5,-2
    800054b0:	17c2                	slli	a5,a5,0x30
    800054b2:	93c1                	srli	a5,a5,0x30
    800054b4:	4705                	li	a4,1
    800054b6:	0af76463          	bltu	a4,a5,8000555e <create+0x1b0>
      if (check_perm(ip, PERM_WRITE) < 0) {
    800054ba:	4589                	li	a1,2
    800054bc:	854a                	mv	a0,s2
    800054be:	c0afe0ef          	jal	800038c8 <check_perm>
    800054c2:	0a055263          	bgez	a0,80005566 <create+0x1b8>
        iunlockput(ip);
    800054c6:	854a                	mv	a0,s2
    800054c8:	dd0fe0ef          	jal	80003a98 <iunlockput>
        return 0;
    800054cc:	4901                	li	s2,0
    800054ce:	a861                	j	80005566 <create+0x1b8>
    iunlockput(dp);
    800054d0:	8526                	mv	a0,s1
    800054d2:	dc6fe0ef          	jal	80003a98 <iunlockput>
    return 0;
    800054d6:	a841                	j	80005566 <create+0x1b8>

fail:
  // something went wrong. de-allocate ip.
  ip->nlink = 0;
    800054d8:	0a091523          	sh	zero,170(s2)
  iupdate(ip);
    800054dc:	854a                	mv	a0,s2
    800054de:	a20fe0ef          	jal	800036fe <iupdate>
  iunlockput(ip);
    800054e2:	854a                	mv	a0,s2
    800054e4:	db4fe0ef          	jal	80003a98 <iunlockput>
  iunlockput(dp);
    800054e8:	8526                	mv	a0,s1
    800054ea:	daefe0ef          	jal	80003a98 <iunlockput>
  return 0;
    800054ee:	4901                	li	s2,0
    800054f0:	a89d                	j	80005566 <create+0x1b8>
    return 0;
    800054f2:	892a                	mv	s2,a0
    800054f4:	a88d                	j	80005566 <create+0x1b8>
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    800054f6:	1ed00793          	li	a5,493
    800054fa:	0af91923          	sh	a5,178(s2)
  iupdate(ip);
    800054fe:	854a                	mv	a0,s2
    80005500:	9fefe0ef          	jal	800036fe <iupdate>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80005504:	00492603          	lw	a2,4(s2)
    80005508:	00004597          	auipc	a1,0x4
    8000550c:	0e858593          	addi	a1,a1,232 # 800095f0 <etext+0x5f0>
    80005510:	854a                	mv	a0,s2
    80005512:	b29fe0ef          	jal	8000403a <dirlink>
    80005516:	fc0541e3          	bltz	a0,800054d8 <create+0x12a>
    8000551a:	40d0                	lw	a2,4(s1)
    8000551c:	00004597          	auipc	a1,0x4
    80005520:	0cc58593          	addi	a1,a1,204 # 800095e8 <etext+0x5e8>
    80005524:	854a                	mv	a0,s2
    80005526:	b15fe0ef          	jal	8000403a <dirlink>
    8000552a:	fa0547e3          	bltz	a0,800054d8 <create+0x12a>
  if (dirlink(dp, name, ip->inum) < 0)
    8000552e:	00492603          	lw	a2,4(s2)
    80005532:	fb040593          	addi	a1,s0,-80
    80005536:	8526                	mv	a0,s1
    80005538:	b03fe0ef          	jal	8000403a <dirlink>
    8000553c:	f8054ee3          	bltz	a0,800054d8 <create+0x12a>
    dp->nlink++; // for ".."
    80005540:	0aa4d783          	lhu	a5,170(s1)
    80005544:	2785                	addiw	a5,a5,1
    80005546:	0af49523          	sh	a5,170(s1)
    iupdate(dp);
    8000554a:	8526                	mv	a0,s1
    8000554c:	9b2fe0ef          	jal	800036fe <iupdate>
    80005550:	bf09                	j	80005462 <create+0xb4>
    iunlockput(dp);
    80005552:	8526                	mv	a0,s1
    80005554:	d44fe0ef          	jal	80003a98 <iunlockput>
    ilock(ip);
    80005558:	854a                	mv	a0,s2
    8000555a:	a6afe0ef          	jal	800037c4 <ilock>
    iunlockput(ip);
    8000555e:	854a                	mv	a0,s2
    80005560:	d38fe0ef          	jal	80003a98 <iunlockput>
    return 0;
    80005564:	4901                	li	s2,0
}
    80005566:	854a                	mv	a0,s2
    80005568:	60a6                	ld	ra,72(sp)
    8000556a:	6406                	ld	s0,64(sp)
    8000556c:	74e2                	ld	s1,56(sp)
    8000556e:	7942                	ld	s2,48(sp)
    80005570:	79a2                	ld	s3,40(sp)
    80005572:	7a02                	ld	s4,32(sp)
    80005574:	6ae2                	ld	s5,24(sp)
    80005576:	6161                	addi	sp,sp,80
    80005578:	8082                	ret

000000008000557a <sys_dup>:
{
    8000557a:	7179                	addi	sp,sp,-48
    8000557c:	f406                	sd	ra,40(sp)
    8000557e:	f022                	sd	s0,32(sp)
    80005580:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80005582:	fd840613          	addi	a2,s0,-40
    80005586:	4581                	li	a1,0
    80005588:	4501                	li	a0,0
    8000558a:	d8bff0ef          	jal	80005314 <argfd>
    return -1;
    8000558e:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    80005590:	02054363          	bltz	a0,800055b6 <sys_dup+0x3c>
    80005594:	ec26                	sd	s1,24(sp)
    80005596:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    80005598:	fd843483          	ld	s1,-40(s0)
    8000559c:	8526                	mv	a0,s1
    8000559e:	dd1ff0ef          	jal	8000536e <fdalloc>
    800055a2:	892a                	mv	s2,a0
    return -1;
    800055a4:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    800055a6:	00054d63          	bltz	a0,800055c0 <sys_dup+0x46>
  filedup(f);
    800055aa:	8526                	mv	a0,s1
    800055ac:	a0cff0ef          	jal	800047b8 <filedup>
  return fd;
    800055b0:	87ca                	mv	a5,s2
    800055b2:	64e2                	ld	s1,24(sp)
    800055b4:	6942                	ld	s2,16(sp)
}
    800055b6:	853e                	mv	a0,a5
    800055b8:	70a2                	ld	ra,40(sp)
    800055ba:	7402                	ld	s0,32(sp)
    800055bc:	6145                	addi	sp,sp,48
    800055be:	8082                	ret
    800055c0:	64e2                	ld	s1,24(sp)
    800055c2:	6942                	ld	s2,16(sp)
    800055c4:	bfcd                	j	800055b6 <sys_dup+0x3c>

00000000800055c6 <sys_read>:
{
    800055c6:	7179                	addi	sp,sp,-48
    800055c8:	f406                	sd	ra,40(sp)
    800055ca:	f022                	sd	s0,32(sp)
    800055cc:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    800055ce:	fd840593          	addi	a1,s0,-40
    800055d2:	4505                	li	a0,1
    800055d4:	ddcfd0ef          	jal	80002bb0 <argaddr>
  argint(2, &n);
    800055d8:	fe440593          	addi	a1,s0,-28
    800055dc:	4509                	li	a0,2
    800055de:	db6fd0ef          	jal	80002b94 <argint>
  if (argfd(0, 0, &f) < 0)
    800055e2:	fe840613          	addi	a2,s0,-24
    800055e6:	4581                	li	a1,0
    800055e8:	4501                	li	a0,0
    800055ea:	d2bff0ef          	jal	80005314 <argfd>
    800055ee:	87aa                	mv	a5,a0
    return -1;
    800055f0:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800055f2:	0007ca63          	bltz	a5,80005606 <sys_read+0x40>
  return fileread(f, p, n);
    800055f6:	fe442603          	lw	a2,-28(s0)
    800055fa:	fd843583          	ld	a1,-40(s0)
    800055fe:	fe843503          	ld	a0,-24(s0)
    80005602:	c22ff0ef          	jal	80004a24 <fileread>
}
    80005606:	70a2                	ld	ra,40(sp)
    80005608:	7402                	ld	s0,32(sp)
    8000560a:	6145                	addi	sp,sp,48
    8000560c:	8082                	ret

000000008000560e <sys_write>:
{
    8000560e:	7179                	addi	sp,sp,-48
    80005610:	f406                	sd	ra,40(sp)
    80005612:	f022                	sd	s0,32(sp)
    80005614:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005616:	fd840593          	addi	a1,s0,-40
    8000561a:	4505                	li	a0,1
    8000561c:	d94fd0ef          	jal	80002bb0 <argaddr>
  argint(2, &n);
    80005620:	fe440593          	addi	a1,s0,-28
    80005624:	4509                	li	a0,2
    80005626:	d6efd0ef          	jal	80002b94 <argint>
  if (argfd(0, 0, &f) < 0)
    8000562a:	fe840613          	addi	a2,s0,-24
    8000562e:	4581                	li	a1,0
    80005630:	4501                	li	a0,0
    80005632:	ce3ff0ef          	jal	80005314 <argfd>
    80005636:	87aa                	mv	a5,a0
    return -1;
    80005638:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000563a:	0007ca63          	bltz	a5,8000564e <sys_write+0x40>
  return filewrite(f, p, n);
    8000563e:	fe442603          	lw	a2,-28(s0)
    80005642:	fd843583          	ld	a1,-40(s0)
    80005646:	fe843503          	ld	a0,-24(s0)
    8000564a:	ca8ff0ef          	jal	80004af2 <filewrite>
}
    8000564e:	70a2                	ld	ra,40(sp)
    80005650:	7402                	ld	s0,32(sp)
    80005652:	6145                	addi	sp,sp,48
    80005654:	8082                	ret

0000000080005656 <sys_close>:
{
    80005656:	1101                	addi	sp,sp,-32
    80005658:	ec06                	sd	ra,24(sp)
    8000565a:	e822                	sd	s0,16(sp)
    8000565c:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    8000565e:	fe040613          	addi	a2,s0,-32
    80005662:	fec40593          	addi	a1,s0,-20
    80005666:	4501                	li	a0,0
    80005668:	cadff0ef          	jal	80005314 <argfd>
    return -1;
    8000566c:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    8000566e:	02054163          	bltz	a0,80005690 <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    80005672:	b92fc0ef          	jal	80001a04 <myproc>
    80005676:	fec42783          	lw	a5,-20(s0)
    8000567a:	078e                	slli	a5,a5,0x3
    8000567c:	10078793          	addi	a5,a5,256
    80005680:	953e                	add	a0,a0,a5
    80005682:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80005686:	fe043503          	ld	a0,-32(s0)
    8000568a:	974ff0ef          	jal	800047fe <fileclose>
  return 0;
    8000568e:	4781                	li	a5,0
}
    80005690:	853e                	mv	a0,a5
    80005692:	60e2                	ld	ra,24(sp)
    80005694:	6442                	ld	s0,16(sp)
    80005696:	6105                	addi	sp,sp,32
    80005698:	8082                	ret

000000008000569a <sys_fstat>:
{
    8000569a:	1101                	addi	sp,sp,-32
    8000569c:	ec06                	sd	ra,24(sp)
    8000569e:	e822                	sd	s0,16(sp)
    800056a0:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    800056a2:	fe040593          	addi	a1,s0,-32
    800056a6:	4505                	li	a0,1
    800056a8:	d08fd0ef          	jal	80002bb0 <argaddr>
  if (argfd(0, 0, &f) < 0)
    800056ac:	fe840613          	addi	a2,s0,-24
    800056b0:	4581                	li	a1,0
    800056b2:	4501                	li	a0,0
    800056b4:	c61ff0ef          	jal	80005314 <argfd>
    800056b8:	87aa                	mv	a5,a0
    return -1;
    800056ba:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800056bc:	0007c863          	bltz	a5,800056cc <sys_fstat+0x32>
  return filestat(f, st);
    800056c0:	fe043583          	ld	a1,-32(s0)
    800056c4:	fe843503          	ld	a0,-24(s0)
    800056c8:	9f8ff0ef          	jal	800048c0 <filestat>
}
    800056cc:	60e2                	ld	ra,24(sp)
    800056ce:	6442                	ld	s0,16(sp)
    800056d0:	6105                	addi	sp,sp,32
    800056d2:	8082                	ret

00000000800056d4 <sys_link>:
{
    800056d4:	7169                	addi	sp,sp,-304
    800056d6:	f606                	sd	ra,296(sp)
    800056d8:	f222                	sd	s0,288(sp)
    800056da:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800056dc:	08000613          	li	a2,128
    800056e0:	ed040593          	addi	a1,s0,-304
    800056e4:	4501                	li	a0,0
    800056e6:	ce6fd0ef          	jal	80002bcc <argstr>
    return -1;
    800056ea:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800056ec:	10054163          	bltz	a0,800057ee <sys_link+0x11a>
    800056f0:	08000613          	li	a2,128
    800056f4:	f5040593          	addi	a1,s0,-176
    800056f8:	4505                	li	a0,1
    800056fa:	cd2fd0ef          	jal	80002bcc <argstr>
    return -1;
    800056fe:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005700:	0e054763          	bltz	a0,800057ee <sys_link+0x11a>
    80005704:	ee26                	sd	s1,280(sp)
  begin_op();
    80005706:	bc5fe0ef          	jal	800042ca <begin_op>
  if ((ip = namei(old)) == 0) {
    8000570a:	ed040513          	addi	a0,s0,-304
    8000570e:	9d7fe0ef          	jal	800040e4 <namei>
    80005712:	84aa                	mv	s1,a0
    80005714:	cd35                	beqz	a0,80005790 <sys_link+0xbc>
  ilock(ip);
    80005716:	8aefe0ef          	jal	800037c4 <ilock>
  if (ip->type == T_DIR) {
    8000571a:	0a449703          	lh	a4,164(s1)
    8000571e:	4785                	li	a5,1
    80005720:	06f70d63          	beq	a4,a5,8000579a <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    80005724:	0aa49783          	lh	a5,170(s1)
    80005728:	6721                	lui	a4,0x8
    8000572a:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    8000572c:	06e78f63          	beq	a5,a4,800057aa <sys_link+0xd6>
    80005730:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005732:	2785                	addiw	a5,a5,1
    80005734:	0af49523          	sh	a5,170(s1)
  iupdate(ip);
    80005738:	8526                	mv	a0,s1
    8000573a:	fc5fd0ef          	jal	800036fe <iupdate>
  iunlock(ip);
    8000573e:	8526                	mv	a0,s1
    80005740:	948fe0ef          	jal	80003888 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80005744:	fd040593          	addi	a1,s0,-48
    80005748:	f5040513          	addi	a0,s0,-176
    8000574c:	9b3fe0ef          	jal	800040fe <nameiparent>
    80005750:	892a                	mv	s2,a0
    80005752:	c93d                	beqz	a0,800057c8 <sys_link+0xf4>
  ilock(dp);
    80005754:	870fe0ef          	jal	800037c4 <ilock>
  if (dp->nlink == 0) {
    80005758:	0aa91783          	lh	a5,170(s2)
    8000575c:	cfb9                	beqz	a5,800057ba <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    8000575e:	854a                	mv	a0,s2
    80005760:	00092703          	lw	a4,0(s2)
    80005764:	409c                	lw	a5,0(s1)
    80005766:	04f71e63          	bne	a4,a5,800057c2 <sys_link+0xee>
    8000576a:	40d0                	lw	a2,4(s1)
    8000576c:	fd040593          	addi	a1,s0,-48
    80005770:	8cbfe0ef          	jal	8000403a <dirlink>
    80005774:	04054763          	bltz	a0,800057c2 <sys_link+0xee>
  iunlockput(dp);
    80005778:	854a                	mv	a0,s2
    8000577a:	b1efe0ef          	jal	80003a98 <iunlockput>
  iput(ip);
    8000577e:	8526                	mv	a0,s1
    80005780:	a44fe0ef          	jal	800039c4 <iput>
  end_op();
    80005784:	bd3fe0ef          	jal	80004356 <end_op>
  return 0;
    80005788:	4781                	li	a5,0
    8000578a:	64f2                	ld	s1,280(sp)
    8000578c:	6952                	ld	s2,272(sp)
    8000578e:	a085                	j	800057ee <sys_link+0x11a>
    end_op();
    80005790:	bc7fe0ef          	jal	80004356 <end_op>
    return -1;
    80005794:	57fd                	li	a5,-1
    80005796:	64f2                	ld	s1,280(sp)
    80005798:	a899                	j	800057ee <sys_link+0x11a>
    iunlockput(ip);
    8000579a:	8526                	mv	a0,s1
    8000579c:	afcfe0ef          	jal	80003a98 <iunlockput>
    end_op();
    800057a0:	bb7fe0ef          	jal	80004356 <end_op>
    return -1;
    800057a4:	57fd                	li	a5,-1
    800057a6:	64f2                	ld	s1,280(sp)
    800057a8:	a099                	j	800057ee <sys_link+0x11a>
    iunlockput(ip);
    800057aa:	8526                	mv	a0,s1
    800057ac:	aecfe0ef          	jal	80003a98 <iunlockput>
    end_op();
    800057b0:	ba7fe0ef          	jal	80004356 <end_op>
    return -1;
    800057b4:	57fd                	li	a5,-1
    800057b6:	64f2                	ld	s1,280(sp)
    800057b8:	a81d                	j	800057ee <sys_link+0x11a>
    iunlockput(dp);
    800057ba:	854a                	mv	a0,s2
    800057bc:	adcfe0ef          	jal	80003a98 <iunlockput>
    goto bad;
    800057c0:	a021                	j	800057c8 <sys_link+0xf4>
    iunlockput(dp);
    800057c2:	854a                	mv	a0,s2
    800057c4:	ad4fe0ef          	jal	80003a98 <iunlockput>
  ilock(ip);
    800057c8:	8526                	mv	a0,s1
    800057ca:	ffbfd0ef          	jal	800037c4 <ilock>
  ip->nlink--;
    800057ce:	0aa4d783          	lhu	a5,170(s1)
    800057d2:	37fd                	addiw	a5,a5,-1
    800057d4:	0af49523          	sh	a5,170(s1)
  iupdate(ip);
    800057d8:	8526                	mv	a0,s1
    800057da:	f25fd0ef          	jal	800036fe <iupdate>
  iunlockput(ip);
    800057de:	8526                	mv	a0,s1
    800057e0:	ab8fe0ef          	jal	80003a98 <iunlockput>
  end_op();
    800057e4:	b73fe0ef          	jal	80004356 <end_op>
  return -1;
    800057e8:	57fd                	li	a5,-1
    800057ea:	64f2                	ld	s1,280(sp)
    800057ec:	6952                	ld	s2,272(sp)
}
    800057ee:	853e                	mv	a0,a5
    800057f0:	70b2                	ld	ra,296(sp)
    800057f2:	7412                	ld	s0,288(sp)
    800057f4:	6155                	addi	sp,sp,304
    800057f6:	8082                	ret

00000000800057f8 <sys_unlink>:
{
    800057f8:	7151                	addi	sp,sp,-240
    800057fa:	f586                	sd	ra,232(sp)
    800057fc:	f1a2                	sd	s0,224(sp)
    800057fe:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80005800:	08000613          	li	a2,128
    80005804:	f3040593          	addi	a1,s0,-208
    80005808:	4501                	li	a0,0
    8000580a:	bc2fd0ef          	jal	80002bcc <argstr>
    8000580e:	16054363          	bltz	a0,80005974 <sys_unlink+0x17c>
    80005812:	eda6                	sd	s1,216(sp)
  begin_op();
    80005814:	ab7fe0ef          	jal	800042ca <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    80005818:	fb040593          	addi	a1,s0,-80
    8000581c:	f3040513          	addi	a0,s0,-208
    80005820:	8dffe0ef          	jal	800040fe <nameiparent>
    80005824:	84aa                	mv	s1,a0
    80005826:	c161                	beqz	a0,800058e6 <sys_unlink+0xee>
  ilock(dp);
    80005828:	f9dfd0ef          	jal	800037c4 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    8000582c:	00004597          	auipc	a1,0x4
    80005830:	dc458593          	addi	a1,a1,-572 # 800095f0 <etext+0x5f0>
    80005834:	fb040513          	addi	a0,s0,-80
    80005838:	de2fe0ef          	jal	80003e1a <namecmp>
    8000583c:	12050163          	beqz	a0,8000595e <sys_unlink+0x166>
    80005840:	00004597          	auipc	a1,0x4
    80005844:	da858593          	addi	a1,a1,-600 # 800095e8 <etext+0x5e8>
    80005848:	fb040513          	addi	a0,s0,-80
    8000584c:	dcefe0ef          	jal	80003e1a <namecmp>
    80005850:	10050763          	beqz	a0,8000595e <sys_unlink+0x166>
  if (check_perm(dp, PERM_WRITE) < 0)
    80005854:	4589                	li	a1,2
    80005856:	8526                	mv	a0,s1
    80005858:	870fe0ef          	jal	800038c8 <check_perm>
    8000585c:	10054163          	bltz	a0,8000595e <sys_unlink+0x166>
    80005860:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    80005862:	f2c40613          	addi	a2,s0,-212
    80005866:	fb040593          	addi	a1,s0,-80
    8000586a:	8526                	mv	a0,s1
    8000586c:	dc4fe0ef          	jal	80003e30 <dirlookup>
    80005870:	892a                	mv	s2,a0
    80005872:	0e050563          	beqz	a0,8000595c <sys_unlink+0x164>
    80005876:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    80005878:	f4dfd0ef          	jal	800037c4 <ilock>
  if (ip->nlink < 1)
    8000587c:	0aa91783          	lh	a5,170(s2)
    80005880:	06f05863          	blez	a5,800058f0 <sys_unlink+0xf8>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    80005884:	0a491703          	lh	a4,164(s2)
    80005888:	4785                	li	a5,1
    8000588a:	06f70963          	beq	a4,a5,800058fc <sys_unlink+0x104>
  memset(&de, 0, sizeof(de));
    8000588e:	fc040993          	addi	s3,s0,-64
    80005892:	4641                	li	a2,16
    80005894:	4581                	li	a1,0
    80005896:	854e                	mv	a0,s3
    80005898:	d04fb0ef          	jal	80000d9c <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000589c:	4741                	li	a4,16
    8000589e:	f2c42683          	lw	a3,-212(s0)
    800058a2:	864e                	mv	a2,s3
    800058a4:	4581                	li	a1,0
    800058a6:	8526                	mv	a0,s1
    800058a8:	c6afe0ef          	jal	80003d12 <writei>
    800058ac:	47c1                	li	a5,16
    800058ae:	08f51863          	bne	a0,a5,8000593e <sys_unlink+0x146>
  if (ip->type == T_DIR) {
    800058b2:	0a491703          	lh	a4,164(s2)
    800058b6:	4785                	li	a5,1
    800058b8:	08f70963          	beq	a4,a5,8000594a <sys_unlink+0x152>
  iunlockput(dp);
    800058bc:	8526                	mv	a0,s1
    800058be:	9dafe0ef          	jal	80003a98 <iunlockput>
  ip->nlink--;
    800058c2:	0aa95783          	lhu	a5,170(s2)
    800058c6:	37fd                	addiw	a5,a5,-1
    800058c8:	0af91523          	sh	a5,170(s2)
  iupdate(ip);
    800058cc:	854a                	mv	a0,s2
    800058ce:	e31fd0ef          	jal	800036fe <iupdate>
  iunlockput(ip);
    800058d2:	854a                	mv	a0,s2
    800058d4:	9c4fe0ef          	jal	80003a98 <iunlockput>
  end_op();
    800058d8:	a7ffe0ef          	jal	80004356 <end_op>
  return 0;
    800058dc:	4501                	li	a0,0
    800058de:	64ee                	ld	s1,216(sp)
    800058e0:	694e                	ld	s2,208(sp)
    800058e2:	69ae                	ld	s3,200(sp)
    800058e4:	a061                	j	8000596c <sys_unlink+0x174>
    end_op();
    800058e6:	a71fe0ef          	jal	80004356 <end_op>
    return -1;
    800058ea:	557d                	li	a0,-1
    800058ec:	64ee                	ld	s1,216(sp)
    800058ee:	a8bd                	j	8000596c <sys_unlink+0x174>
    panic("unlink: nlink < 1");
    800058f0:	00004517          	auipc	a0,0x4
    800058f4:	d0850513          	addi	a0,a0,-760 # 800095f8 <etext+0x5f8>
    800058f8:	f5ffa0ef          	jal	80000856 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800058fc:	0ac92703          	lw	a4,172(s2)
    80005900:	02000793          	li	a5,32
    80005904:	f8e7f5e3          	bgeu	a5,a4,8000588e <sys_unlink+0x96>
    80005908:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000590a:	4741                	li	a4,16
    8000590c:	86ce                	mv	a3,s3
    8000590e:	f1840613          	addi	a2,s0,-232
    80005912:	4581                	li	a1,0
    80005914:	854a                	mv	a0,s2
    80005916:	b08fe0ef          	jal	80003c1e <readi>
    8000591a:	47c1                	li	a5,16
    8000591c:	00f51b63          	bne	a0,a5,80005932 <sys_unlink+0x13a>
    if (de.inum != 0)
    80005920:	f1845783          	lhu	a5,-232(s0)
    80005924:	ebb1                	bnez	a5,80005978 <sys_unlink+0x180>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005926:	29c1                	addiw	s3,s3,16
    80005928:	0ac92783          	lw	a5,172(s2)
    8000592c:	fcf9efe3          	bltu	s3,a5,8000590a <sys_unlink+0x112>
    80005930:	bfb9                	j	8000588e <sys_unlink+0x96>
      panic("isdirempty: readi");
    80005932:	00004517          	auipc	a0,0x4
    80005936:	cde50513          	addi	a0,a0,-802 # 80009610 <etext+0x610>
    8000593a:	f1dfa0ef          	jal	80000856 <panic>
    panic("unlink: writei");
    8000593e:	00004517          	auipc	a0,0x4
    80005942:	cea50513          	addi	a0,a0,-790 # 80009628 <etext+0x628>
    80005946:	f11fa0ef          	jal	80000856 <panic>
    dp->nlink--;
    8000594a:	0aa4d783          	lhu	a5,170(s1)
    8000594e:	37fd                	addiw	a5,a5,-1
    80005950:	0af49523          	sh	a5,170(s1)
    iupdate(dp);
    80005954:	8526                	mv	a0,s1
    80005956:	da9fd0ef          	jal	800036fe <iupdate>
    8000595a:	b78d                	j	800058bc <sys_unlink+0xc4>
    8000595c:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    8000595e:	8526                	mv	a0,s1
    80005960:	938fe0ef          	jal	80003a98 <iunlockput>
  end_op();
    80005964:	9f3fe0ef          	jal	80004356 <end_op>
  return -1;
    80005968:	557d                	li	a0,-1
    8000596a:	64ee                	ld	s1,216(sp)
}
    8000596c:	70ae                	ld	ra,232(sp)
    8000596e:	740e                	ld	s0,224(sp)
    80005970:	616d                	addi	sp,sp,240
    80005972:	8082                	ret
    return -1;
    80005974:	557d                	li	a0,-1
    80005976:	bfdd                	j	8000596c <sys_unlink+0x174>
    iunlockput(ip);
    80005978:	854a                	mv	a0,s2
    8000597a:	91efe0ef          	jal	80003a98 <iunlockput>
    goto bad;
    8000597e:	694e                	ld	s2,208(sp)
    80005980:	69ae                	ld	s3,200(sp)
    80005982:	bff1                	j	8000595e <sys_unlink+0x166>

0000000080005984 <sys_open>:

uint64
sys_open(void)
{
    80005984:	7131                	addi	sp,sp,-192
    80005986:	fd06                	sd	ra,184(sp)
    80005988:	f922                	sd	s0,176(sp)
    8000598a:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    8000598c:	f4c40593          	addi	a1,s0,-180
    80005990:	4505                	li	a0,1
    80005992:	a02fd0ef          	jal	80002b94 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005996:	08000613          	li	a2,128
    8000599a:	f5040593          	addi	a1,s0,-176
    8000599e:	4501                	li	a0,0
    800059a0:	a2cfd0ef          	jal	80002bcc <argstr>
    800059a4:	87aa                	mv	a5,a0
    return -1;
    800059a6:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800059a8:	0a07c563          	bltz	a5,80005a52 <sys_open+0xce>
    800059ac:	f526                	sd	s1,168(sp)
    800059ae:	f14a                	sd	s2,160(sp)

  begin_op();
    800059b0:	91bfe0ef          	jal	800042ca <begin_op>

  if (omode & O_CREATE) {
    800059b4:	f4c42903          	lw	s2,-180(s0)
    800059b8:	20097913          	andi	s2,s2,512
    800059bc:	0a090563          	beqz	s2,80005a66 <sys_open+0xe2>
    ip = create(path, T_FILE, 0, 0);
    800059c0:	4681                	li	a3,0
    800059c2:	4601                	li	a2,0
    800059c4:	4589                	li	a1,2
    800059c6:	f5040513          	addi	a0,s0,-176
    800059ca:	9e5ff0ef          	jal	800053ae <create>
    800059ce:	84aa                	mv	s1,a0
    if (ip == 0) {
    800059d0:	c549                	beqz	a0,80005a5a <sys_open+0xd6>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    800059d2:	0a449703          	lh	a4,164(s1)
    800059d6:	478d                	li	a5,3
    800059d8:	00f71763          	bne	a4,a5,800059e6 <sys_open+0x62>
    800059dc:	0a64d703          	lhu	a4,166(s1)
    800059e0:	47a5                	li	a5,9
    800059e2:	10e7e763          	bltu	a5,a4,80005af0 <sys_open+0x16c>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    800059e6:	d75fe0ef          	jal	8000475a <filealloc>
    800059ea:	892a                	mv	s2,a0
    800059ec:	10050f63          	beqz	a0,80005b0a <sys_open+0x186>
    800059f0:	ed4e                	sd	s3,152(sp)
    800059f2:	97dff0ef          	jal	8000536e <fdalloc>
    800059f6:	89aa                	mv	s3,a0
    800059f8:	10054563          	bltz	a0,80005b02 <sys_open+0x17e>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    800059fc:	0a449703          	lh	a4,164(s1)
    80005a00:	478d                	li	a5,3
    80005a02:	10f70d63          	beq	a4,a5,80005b1c <sys_open+0x198>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005a06:	4789                	li	a5,2
    80005a08:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005a0c:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005a10:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005a14:	f4c42783          	lw	a5,-180(s0)
    80005a18:	0017f713          	andi	a4,a5,1
    80005a1c:	00174713          	xori	a4,a4,1
    80005a20:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005a24:	0037f713          	andi	a4,a5,3
    80005a28:	00e03733          	snez	a4,a4
    80005a2c:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    80005a30:	4007f793          	andi	a5,a5,1024
    80005a34:	c791                	beqz	a5,80005a40 <sys_open+0xbc>
    80005a36:	0a449703          	lh	a4,164(s1)
    80005a3a:	4789                	li	a5,2
    80005a3c:	0ef70763          	beq	a4,a5,80005b2a <sys_open+0x1a6>
    itrunc(ip);
  }

  iunlock(ip);
    80005a40:	8526                	mv	a0,s1
    80005a42:	e47fd0ef          	jal	80003888 <iunlock>
  end_op();
    80005a46:	911fe0ef          	jal	80004356 <end_op>

  return fd;
    80005a4a:	854e                	mv	a0,s3
    80005a4c:	74aa                	ld	s1,168(sp)
    80005a4e:	790a                	ld	s2,160(sp)
    80005a50:	69ea                	ld	s3,152(sp)
}
    80005a52:	70ea                	ld	ra,184(sp)
    80005a54:	744a                	ld	s0,176(sp)
    80005a56:	6129                	addi	sp,sp,192
    80005a58:	8082                	ret
      end_op();
    80005a5a:	8fdfe0ef          	jal	80004356 <end_op>
      return -1;
    80005a5e:	557d                	li	a0,-1
    80005a60:	74aa                	ld	s1,168(sp)
    80005a62:	790a                	ld	s2,160(sp)
    80005a64:	b7fd                	j	80005a52 <sys_open+0xce>
    if ((ip = namei(path)) == 0) {
    80005a66:	f5040513          	addi	a0,s0,-176
    80005a6a:	e7afe0ef          	jal	800040e4 <namei>
    80005a6e:	84aa                	mv	s1,a0
    80005a70:	c539                	beqz	a0,80005abe <sys_open+0x13a>
    ilock(ip);
    80005a72:	d53fd0ef          	jal	800037c4 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005a76:	0a449703          	lh	a4,164(s1)
    80005a7a:	4785                	li	a5,1
    80005a7c:	04f70763          	beq	a4,a5,80005aca <sys_open+0x146>
    if ((omode & 3) == O_RDONLY)
    80005a80:	f4c42783          	lw	a5,-180(s0)
    80005a84:	0037f713          	andi	a4,a5,3
    80005a88:	cf31                	beqz	a4,80005ae4 <sys_open+0x160>
    else if ((omode & 3) == O_WRONLY)
    80005a8a:	4685                	li	a3,1
    80005a8c:	04d70e63          	beq	a4,a3,80005ae8 <sys_open+0x164>
    else if ((omode & 3) == O_RDWR)
    80005a90:	4689                	li	a3,2
    80005a92:	04d70d63          	beq	a4,a3,80005aec <sys_open+0x168>
    if (omode & O_TRUNC)
    80005a96:	4007f793          	andi	a5,a5,1024
    80005a9a:	c399                	beqz	a5,80005aa0 <sys_open+0x11c>
      mask |= PERM_WRITE;
    80005a9c:	00296913          	ori	s2,s2,2
    if (check_perm(ip, mask) < 0) {
    80005aa0:	85ca                	mv	a1,s2
    80005aa2:	8526                	mv	a0,s1
    80005aa4:	e25fd0ef          	jal	800038c8 <check_perm>
    80005aa8:	f20555e3          	bgez	a0,800059d2 <sys_open+0x4e>
      iunlockput(ip);
    80005aac:	8526                	mv	a0,s1
    80005aae:	febfd0ef          	jal	80003a98 <iunlockput>
      end_op();
    80005ab2:	8a5fe0ef          	jal	80004356 <end_op>
      return -1;
    80005ab6:	557d                	li	a0,-1
    80005ab8:	74aa                	ld	s1,168(sp)
    80005aba:	790a                	ld	s2,160(sp)
    80005abc:	bf59                	j	80005a52 <sys_open+0xce>
      end_op();
    80005abe:	899fe0ef          	jal	80004356 <end_op>
      return -1;
    80005ac2:	557d                	li	a0,-1
    80005ac4:	74aa                	ld	s1,168(sp)
    80005ac6:	790a                	ld	s2,160(sp)
    80005ac8:	b769                	j	80005a52 <sys_open+0xce>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005aca:	f4c42783          	lw	a5,-180(s0)
      mask |= PERM_READ;
    80005ace:	4911                	li	s2,4
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005ad0:	dbe1                	beqz	a5,80005aa0 <sys_open+0x11c>
      iunlockput(ip);
    80005ad2:	8526                	mv	a0,s1
    80005ad4:	fc5fd0ef          	jal	80003a98 <iunlockput>
      end_op();
    80005ad8:	87ffe0ef          	jal	80004356 <end_op>
      return -1;
    80005adc:	557d                	li	a0,-1
    80005ade:	74aa                	ld	s1,168(sp)
    80005ae0:	790a                	ld	s2,160(sp)
    80005ae2:	bf85                	j	80005a52 <sys_open+0xce>
      mask |= PERM_READ;
    80005ae4:	4911                	li	s2,4
    80005ae6:	bf45                	j	80005a96 <sys_open+0x112>
      mask |= PERM_WRITE;
    80005ae8:	4909                	li	s2,2
    80005aea:	b775                	j	80005a96 <sys_open+0x112>
      mask |= (PERM_READ | PERM_WRITE);
    80005aec:	4919                	li	s2,6
    80005aee:	b765                	j	80005a96 <sys_open+0x112>
    iunlockput(ip);
    80005af0:	8526                	mv	a0,s1
    80005af2:	fa7fd0ef          	jal	80003a98 <iunlockput>
    end_op();
    80005af6:	861fe0ef          	jal	80004356 <end_op>
    return -1;
    80005afa:	557d                	li	a0,-1
    80005afc:	74aa                	ld	s1,168(sp)
    80005afe:	790a                	ld	s2,160(sp)
    80005b00:	bf89                	j	80005a52 <sys_open+0xce>
      fileclose(f);
    80005b02:	854a                	mv	a0,s2
    80005b04:	cfbfe0ef          	jal	800047fe <fileclose>
    80005b08:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80005b0a:	8526                	mv	a0,s1
    80005b0c:	f8dfd0ef          	jal	80003a98 <iunlockput>
    end_op();
    80005b10:	847fe0ef          	jal	80004356 <end_op>
    return -1;
    80005b14:	557d                	li	a0,-1
    80005b16:	74aa                	ld	s1,168(sp)
    80005b18:	790a                	ld	s2,160(sp)
    80005b1a:	bf25                	j	80005a52 <sys_open+0xce>
    f->type = FD_DEVICE;
    80005b1c:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005b20:	0a649783          	lh	a5,166(s1)
    80005b24:	02f91223          	sh	a5,36(s2)
    80005b28:	b5e5                	j	80005a10 <sys_open+0x8c>
    itrunc(ip);
    80005b2a:	8526                	mv	a0,s1
    80005b2c:	e05fd0ef          	jal	80003930 <itrunc>
    80005b30:	bf01                	j	80005a40 <sys_open+0xbc>

0000000080005b32 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005b32:	7175                	addi	sp,sp,-144
    80005b34:	e506                	sd	ra,136(sp)
    80005b36:	e122                	sd	s0,128(sp)
    80005b38:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005b3a:	f90fe0ef          	jal	800042ca <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    80005b3e:	08000613          	li	a2,128
    80005b42:	f7040593          	addi	a1,s0,-144
    80005b46:	4501                	li	a0,0
    80005b48:	884fd0ef          	jal	80002bcc <argstr>
    80005b4c:	02054363          	bltz	a0,80005b72 <sys_mkdir+0x40>
    80005b50:	4681                	li	a3,0
    80005b52:	4601                	li	a2,0
    80005b54:	4585                	li	a1,1
    80005b56:	f7040513          	addi	a0,s0,-144
    80005b5a:	855ff0ef          	jal	800053ae <create>
    80005b5e:	c911                	beqz	a0,80005b72 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005b60:	f39fd0ef          	jal	80003a98 <iunlockput>
  end_op();
    80005b64:	ff2fe0ef          	jal	80004356 <end_op>
  return 0;
    80005b68:	4501                	li	a0,0
}
    80005b6a:	60aa                	ld	ra,136(sp)
    80005b6c:	640a                	ld	s0,128(sp)
    80005b6e:	6149                	addi	sp,sp,144
    80005b70:	8082                	ret
    end_op();
    80005b72:	fe4fe0ef          	jal	80004356 <end_op>
    return -1;
    80005b76:	557d                	li	a0,-1
    80005b78:	bfcd                	j	80005b6a <sys_mkdir+0x38>

0000000080005b7a <sys_mknod>:

uint64
sys_mknod(void)
{
    80005b7a:	7135                	addi	sp,sp,-160
    80005b7c:	ed06                	sd	ra,152(sp)
    80005b7e:	e922                	sd	s0,144(sp)
    80005b80:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005b82:	f48fe0ef          	jal	800042ca <begin_op>
  argint(1, &major);
    80005b86:	f6c40593          	addi	a1,s0,-148
    80005b8a:	4505                	li	a0,1
    80005b8c:	808fd0ef          	jal	80002b94 <argint>
  argint(2, &minor);
    80005b90:	f6840593          	addi	a1,s0,-152
    80005b94:	4509                	li	a0,2
    80005b96:	ffffc0ef          	jal	80002b94 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005b9a:	08000613          	li	a2,128
    80005b9e:	f7040593          	addi	a1,s0,-144
    80005ba2:	4501                	li	a0,0
    80005ba4:	828fd0ef          	jal	80002bcc <argstr>
    80005ba8:	02054563          	bltz	a0,80005bd2 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    80005bac:	f6841683          	lh	a3,-152(s0)
    80005bb0:	f6c41603          	lh	a2,-148(s0)
    80005bb4:	458d                	li	a1,3
    80005bb6:	f7040513          	addi	a0,s0,-144
    80005bba:	ff4ff0ef          	jal	800053ae <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005bbe:	c911                	beqz	a0,80005bd2 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005bc0:	ed9fd0ef          	jal	80003a98 <iunlockput>
  end_op();
    80005bc4:	f92fe0ef          	jal	80004356 <end_op>
  return 0;
    80005bc8:	4501                	li	a0,0
}
    80005bca:	60ea                	ld	ra,152(sp)
    80005bcc:	644a                	ld	s0,144(sp)
    80005bce:	610d                	addi	sp,sp,160
    80005bd0:	8082                	ret
    end_op();
    80005bd2:	f84fe0ef          	jal	80004356 <end_op>
    return -1;
    80005bd6:	557d                	li	a0,-1
    80005bd8:	bfcd                	j	80005bca <sys_mknod+0x50>

0000000080005bda <sys_chdir>:

uint64
sys_chdir(void)
{
    80005bda:	7135                	addi	sp,sp,-160
    80005bdc:	ed06                	sd	ra,152(sp)
    80005bde:	e922                	sd	s0,144(sp)
    80005be0:	e14a                	sd	s2,128(sp)
    80005be2:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005be4:	e21fb0ef          	jal	80001a04 <myproc>
    80005be8:	892a                	mv	s2,a0

  begin_op();
    80005bea:	ee0fe0ef          	jal	800042ca <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    80005bee:	08000613          	li	a2,128
    80005bf2:	f6040593          	addi	a1,s0,-160
    80005bf6:	4501                	li	a0,0
    80005bf8:	fd5fc0ef          	jal	80002bcc <argstr>
    80005bfc:	04054363          	bltz	a0,80005c42 <sys_chdir+0x68>
    80005c00:	e526                	sd	s1,136(sp)
    80005c02:	f6040513          	addi	a0,s0,-160
    80005c06:	cdefe0ef          	jal	800040e4 <namei>
    80005c0a:	84aa                	mv	s1,a0
    80005c0c:	c915                	beqz	a0,80005c40 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005c0e:	bb7fd0ef          	jal	800037c4 <ilock>
  if (ip->type != T_DIR) {
    80005c12:	0a449703          	lh	a4,164(s1)
    80005c16:	4785                	li	a5,1
    80005c18:	02f71963          	bne	a4,a5,80005c4a <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005c1c:	8526                	mv	a0,s1
    80005c1e:	c6bfd0ef          	jal	80003888 <iunlock>
  iput(p->cwd);
    80005c22:	18093503          	ld	a0,384(s2)
    80005c26:	d9ffd0ef          	jal	800039c4 <iput>
  end_op();
    80005c2a:	f2cfe0ef          	jal	80004356 <end_op>
  p->cwd = ip;
    80005c2e:	18993023          	sd	s1,384(s2)
  return 0;
    80005c32:	4501                	li	a0,0
    80005c34:	64aa                	ld	s1,136(sp)
}
    80005c36:	60ea                	ld	ra,152(sp)
    80005c38:	644a                	ld	s0,144(sp)
    80005c3a:	690a                	ld	s2,128(sp)
    80005c3c:	610d                	addi	sp,sp,160
    80005c3e:	8082                	ret
    80005c40:	64aa                	ld	s1,136(sp)
    end_op();
    80005c42:	f14fe0ef          	jal	80004356 <end_op>
    return -1;
    80005c46:	557d                	li	a0,-1
    80005c48:	b7fd                	j	80005c36 <sys_chdir+0x5c>
    iunlockput(ip);
    80005c4a:	8526                	mv	a0,s1
    80005c4c:	e4dfd0ef          	jal	80003a98 <iunlockput>
    end_op();
    80005c50:	f06fe0ef          	jal	80004356 <end_op>
    return -1;
    80005c54:	557d                	li	a0,-1
    80005c56:	64aa                	ld	s1,136(sp)
    80005c58:	bff9                	j	80005c36 <sys_chdir+0x5c>

0000000080005c5a <sys_exec>:

uint64
sys_exec(void)
{
    80005c5a:	7105                	addi	sp,sp,-480
    80005c5c:	ef86                	sd	ra,472(sp)
    80005c5e:	eba2                	sd	s0,464(sp)
    80005c60:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005c62:	e2840593          	addi	a1,s0,-472
    80005c66:	4505                	li	a0,1
    80005c68:	f49fc0ef          	jal	80002bb0 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    80005c6c:	08000613          	li	a2,128
    80005c70:	f3040593          	addi	a1,s0,-208
    80005c74:	4501                	li	a0,0
    80005c76:	f57fc0ef          	jal	80002bcc <argstr>
    80005c7a:	87aa                	mv	a5,a0
    return -1;
    80005c7c:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005c7e:	0e07c063          	bltz	a5,80005d5e <sys_exec+0x104>
    80005c82:	e7a6                	sd	s1,456(sp)
    80005c84:	e3ca                	sd	s2,448(sp)
    80005c86:	ff4e                	sd	s3,440(sp)
    80005c88:	fb52                	sd	s4,432(sp)
    80005c8a:	f756                	sd	s5,424(sp)
    80005c8c:	f35a                	sd	s6,416(sp)
    80005c8e:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005c90:	e3040a13          	addi	s4,s0,-464
    80005c94:	10000613          	li	a2,256
    80005c98:	4581                	li	a1,0
    80005c9a:	8552                	mv	a0,s4
    80005c9c:	900fb0ef          	jal	80000d9c <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    80005ca0:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005ca2:	89d2                	mv	s3,s4
    80005ca4:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005ca6:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005caa:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    80005cac:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005cb0:	00391513          	slli	a0,s2,0x3
    80005cb4:	85d6                	mv	a1,s5
    80005cb6:	e2843783          	ld	a5,-472(s0)
    80005cba:	953e                	add	a0,a0,a5
    80005cbc:	e4dfc0ef          	jal	80002b08 <fetchaddr>
    80005cc0:	02054663          	bltz	a0,80005cec <sys_exec+0x92>
    if (uarg == 0) {
    80005cc4:	e2043783          	ld	a5,-480(s0)
    80005cc8:	c7a1                	beqz	a5,80005d10 <sys_exec+0xb6>
    argv[i] = kalloc();
    80005cca:	ea7fa0ef          	jal	80000b70 <kalloc>
    80005cce:	85aa                	mv	a1,a0
    80005cd0:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    80005cd4:	cd01                	beqz	a0,80005cec <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005cd6:	865a                	mv	a2,s6
    80005cd8:	e2043503          	ld	a0,-480(s0)
    80005cdc:	e77fc0ef          	jal	80002b52 <fetchstr>
    80005ce0:	00054663          	bltz	a0,80005cec <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    80005ce4:	0905                	addi	s2,s2,1
    80005ce6:	09a1                	addi	s3,s3,8
    80005ce8:	fd7914e3          	bne	s2,s7,80005cb0 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005cec:	100a0a13          	addi	s4,s4,256
    80005cf0:	6088                	ld	a0,0(s1)
    80005cf2:	cd31                	beqz	a0,80005d4e <sys_exec+0xf4>
    kfree(argv[i]);
    80005cf4:	d95fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005cf8:	04a1                	addi	s1,s1,8
    80005cfa:	ff449be3          	bne	s1,s4,80005cf0 <sys_exec+0x96>
  return -1;
    80005cfe:	557d                	li	a0,-1
    80005d00:	64be                	ld	s1,456(sp)
    80005d02:	691e                	ld	s2,448(sp)
    80005d04:	79fa                	ld	s3,440(sp)
    80005d06:	7a5a                	ld	s4,432(sp)
    80005d08:	7aba                	ld	s5,424(sp)
    80005d0a:	7b1a                	ld	s6,416(sp)
    80005d0c:	6bfa                	ld	s7,408(sp)
    80005d0e:	a881                	j	80005d5e <sys_exec+0x104>
      argv[i] = 0;
    80005d10:	0009079b          	sext.w	a5,s2
    80005d14:	e3040593          	addi	a1,s0,-464
    80005d18:	078e                	slli	a5,a5,0x3
    80005d1a:	97ae                	add	a5,a5,a1
    80005d1c:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005d20:	f3040513          	addi	a0,s0,-208
    80005d24:	a92ff0ef          	jal	80004fb6 <kexec>
    80005d28:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005d2a:	100a0a13          	addi	s4,s4,256
    80005d2e:	6088                	ld	a0,0(s1)
    80005d30:	c511                	beqz	a0,80005d3c <sys_exec+0xe2>
    kfree(argv[i]);
    80005d32:	d57fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005d36:	04a1                	addi	s1,s1,8
    80005d38:	ff449be3          	bne	s1,s4,80005d2e <sys_exec+0xd4>
  return ret;
    80005d3c:	854a                	mv	a0,s2
    80005d3e:	64be                	ld	s1,456(sp)
    80005d40:	691e                	ld	s2,448(sp)
    80005d42:	79fa                	ld	s3,440(sp)
    80005d44:	7a5a                	ld	s4,432(sp)
    80005d46:	7aba                	ld	s5,424(sp)
    80005d48:	7b1a                	ld	s6,416(sp)
    80005d4a:	6bfa                	ld	s7,408(sp)
    80005d4c:	a809                	j	80005d5e <sys_exec+0x104>
  return -1;
    80005d4e:	557d                	li	a0,-1
    80005d50:	64be                	ld	s1,456(sp)
    80005d52:	691e                	ld	s2,448(sp)
    80005d54:	79fa                	ld	s3,440(sp)
    80005d56:	7a5a                	ld	s4,432(sp)
    80005d58:	7aba                	ld	s5,424(sp)
    80005d5a:	7b1a                	ld	s6,416(sp)
    80005d5c:	6bfa                	ld	s7,408(sp)
}
    80005d5e:	60fe                	ld	ra,472(sp)
    80005d60:	645e                	ld	s0,464(sp)
    80005d62:	613d                	addi	sp,sp,480
    80005d64:	8082                	ret

0000000080005d66 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005d66:	7139                	addi	sp,sp,-64
    80005d68:	fc06                	sd	ra,56(sp)
    80005d6a:	f822                	sd	s0,48(sp)
    80005d6c:	f426                	sd	s1,40(sp)
    80005d6e:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005d70:	c95fb0ef          	jal	80001a04 <myproc>
    80005d74:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005d76:	fd840593          	addi	a1,s0,-40
    80005d7a:	4501                	li	a0,0
    80005d7c:	e35fc0ef          	jal	80002bb0 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005d80:	fc840593          	addi	a1,s0,-56
    80005d84:	fd040513          	addi	a0,s0,-48
    80005d88:	ea9fe0ef          	jal	80004c30 <pipealloc>
    return -1;
    80005d8c:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005d8e:	0a054963          	bltz	a0,80005e40 <sys_pipe+0xda>
  fd0 = -1;
    80005d92:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005d96:	fd043503          	ld	a0,-48(s0)
    80005d9a:	dd4ff0ef          	jal	8000536e <fdalloc>
    80005d9e:	fca42223          	sw	a0,-60(s0)
    80005da2:	08054663          	bltz	a0,80005e2e <sys_pipe+0xc8>
    80005da6:	fc843503          	ld	a0,-56(s0)
    80005daa:	dc4ff0ef          	jal	8000536e <fdalloc>
    80005dae:	fca42023          	sw	a0,-64(s0)
    80005db2:	06054463          	bltz	a0,80005e1a <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005db6:	4711                	li	a4,4
    80005db8:	fc440693          	addi	a3,s0,-60
    80005dbc:	fd843603          	ld	a2,-40(s0)
    80005dc0:	7cac                	ld	a1,120(s1)
    80005dc2:	60c8                	ld	a0,128(s1)
    80005dc4:	893fb0ef          	jal	80001656 <copyout>
    80005dc8:	00054f63          	bltz	a0,80005de6 <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80005dcc:	4711                	li	a4,4
    80005dce:	fc040693          	addi	a3,s0,-64
    80005dd2:	fd843603          	ld	a2,-40(s0)
    80005dd6:	963a                	add	a2,a2,a4
    80005dd8:	7cac                	ld	a1,120(s1)
    80005dda:	60c8                	ld	a0,128(s1)
    80005ddc:	87bfb0ef          	jal	80001656 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005de0:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005de2:	04055f63          	bgez	a0,80005e40 <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    80005de6:	fc442783          	lw	a5,-60(s0)
    80005dea:	078e                	slli	a5,a5,0x3
    80005dec:	10078793          	addi	a5,a5,256
    80005df0:	97a6                	add	a5,a5,s1
    80005df2:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005df6:	fc042783          	lw	a5,-64(s0)
    80005dfa:	078e                	slli	a5,a5,0x3
    80005dfc:	10078793          	addi	a5,a5,256
    80005e00:	94be                	add	s1,s1,a5
    80005e02:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005e06:	fd043503          	ld	a0,-48(s0)
    80005e0a:	9f5fe0ef          	jal	800047fe <fileclose>
    fileclose(wf);
    80005e0e:	fc843503          	ld	a0,-56(s0)
    80005e12:	9edfe0ef          	jal	800047fe <fileclose>
    return -1;
    80005e16:	57fd                	li	a5,-1
    80005e18:	a025                	j	80005e40 <sys_pipe+0xda>
    if (fd0 >= 0)
    80005e1a:	fc442783          	lw	a5,-60(s0)
    80005e1e:	0007c863          	bltz	a5,80005e2e <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80005e22:	078e                	slli	a5,a5,0x3
    80005e24:	10078793          	addi	a5,a5,256
    80005e28:	97a6                	add	a5,a5,s1
    80005e2a:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005e2e:	fd043503          	ld	a0,-48(s0)
    80005e32:	9cdfe0ef          	jal	800047fe <fileclose>
    fileclose(wf);
    80005e36:	fc843503          	ld	a0,-56(s0)
    80005e3a:	9c5fe0ef          	jal	800047fe <fileclose>
    return -1;
    80005e3e:	57fd                	li	a5,-1
}
    80005e40:	853e                	mv	a0,a5
    80005e42:	70e2                	ld	ra,56(sp)
    80005e44:	7442                	ld	s0,48(sp)
    80005e46:	74a2                	ld	s1,40(sp)
    80005e48:	6121                	addi	sp,sp,64
    80005e4a:	8082                	ret

0000000080005e4c <sys_fdinfo>:

/* MODULE 3: File Descriptor Info */
uint64
sys_fdinfo(void)
{
    80005e4c:	7179                	addi	sp,sp,-48
    80005e4e:	f406                	sd	ra,40(sp)
    80005e50:	f022                	sd	s0,32(sp)
    80005e52:	1800                	addi	s0,sp,48
  int fd;
  struct file *f;
  uint64 info_addr;

  argaddr(1, &info_addr);
    80005e54:	fd840593          	addi	a1,s0,-40
    80005e58:	4505                	li	a0,1
    80005e5a:	d57fc0ef          	jal	80002bb0 <argaddr>
  if (info_addr == 0 || info_addr >= MAXVA)
    80005e5e:	fd843703          	ld	a4,-40(s0)
    80005e62:	177d                	addi	a4,a4,-1
    80005e64:	f80007b7          	lui	a5,0xf8000
    80005e68:	83e9                	srli	a5,a5,0x1a
    return -1;
    80005e6a:	557d                	li	a0,-1
  if (info_addr == 0 || info_addr >= MAXVA)
    80005e6c:	02e7e363          	bltu	a5,a4,80005e92 <sys_fdinfo+0x46>

  if (argfd(0, &fd, &f) < 0)
    80005e70:	fe040613          	addi	a2,s0,-32
    80005e74:	fec40593          	addi	a1,s0,-20
    80005e78:	4501                	li	a0,0
    80005e7a:	c9aff0ef          	jal	80005314 <argfd>
    80005e7e:	87aa                	mv	a5,a0
    return -1;
    80005e80:	557d                	li	a0,-1
  if (argfd(0, &fd, &f) < 0)
    80005e82:	0007c863          	bltz	a5,80005e92 <sys_fdinfo+0x46>

  return fileinfo(f, info_addr);
    80005e86:	fd843583          	ld	a1,-40(s0)
    80005e8a:	fe043503          	ld	a0,-32(s0)
    80005e8e:	aa3fe0ef          	jal	80004930 <fileinfo>
}
    80005e92:	70a2                	ld	ra,40(sp)
    80005e94:	7402                	ld	s0,32(sp)
    80005e96:	6145                	addi	sp,sp,48
    80005e98:	8082                	ret

0000000080005e9a <sys_chmod>:

/* MODULE 5: User IDs and File Permissions - chmod */
uint64
sys_chmod(void)
{
    80005e9a:	7171                	addi	sp,sp,-176
    80005e9c:	f506                	sd	ra,168(sp)
    80005e9e:	f122                	sd	s0,160(sp)
    80005ea0:	e94a                	sd	s2,144(sp)
    80005ea2:	1900                	addi	s0,sp,176
  char path[MAXPATH];
  int mode;
  struct inode *ip;
  struct proc *p = myproc();
    80005ea4:	b61fb0ef          	jal	80001a04 <myproc>
    80005ea8:	892a                	mv	s2,a0

  if (argstr(0, path, MAXPATH) < 0)
    80005eaa:	08000613          	li	a2,128
    80005eae:	f6040593          	addi	a1,s0,-160
    80005eb2:	4501                	li	a0,0
    80005eb4:	d19fc0ef          	jal	80002bcc <argstr>
    return -1;
    80005eb8:	57fd                	li	a5,-1
  if (argstr(0, path, MAXPATH) < 0)
    80005eba:	04054963          	bltz	a0,80005f0c <sys_chmod+0x72>
    80005ebe:	ed26                	sd	s1,152(sp)
  argint(1, &mode);
    80005ec0:	f5c40593          	addi	a1,s0,-164
    80005ec4:	4505                	li	a0,1
    80005ec6:	ccffc0ef          	jal	80002b94 <argint>

  begin_op();
    80005eca:	c00fe0ef          	jal	800042ca <begin_op>
  if ((ip = namei(path)) == 0) {
    80005ece:	f6040513          	addi	a0,s0,-160
    80005ed2:	a12fe0ef          	jal	800040e4 <namei>
    80005ed6:	84aa                	mv	s1,a0
    80005ed8:	c121                	beqz	a0,80005f18 <sys_chmod+0x7e>
    end_op();
    return -1;
  }

  ilock(ip);
    80005eda:	8ebfd0ef          	jal	800037c4 <ilock>

  // Only the owner of the file or root (UID 0) may change its permissions
  if (p->uid != 0 && p->uid != ip->uid) {
    80005ede:	1d892783          	lw	a5,472(s2)
    80005ee2:	c789                	beqz	a5,80005eec <sys_chmod+0x52>
    80005ee4:	0b049703          	lh	a4,176(s1)
    80005ee8:	02f71d63          	bne	a4,a5,80005f22 <sys_chmod+0x88>
    iunlockput(ip);
    end_op();
    return -1;
  }

  ip->mode = (mode & 0777);
    80005eec:	f5c42783          	lw	a5,-164(s0)
    80005ef0:	1ff7f793          	andi	a5,a5,511
    80005ef4:	0af49923          	sh	a5,178(s1)
  iupdate(ip);
    80005ef8:	8526                	mv	a0,s1
    80005efa:	805fd0ef          	jal	800036fe <iupdate>

  iunlockput(ip);
    80005efe:	8526                	mv	a0,s1
    80005f00:	b99fd0ef          	jal	80003a98 <iunlockput>
  end_op();
    80005f04:	c52fe0ef          	jal	80004356 <end_op>
  return 0;
    80005f08:	4781                	li	a5,0
    80005f0a:	64ea                	ld	s1,152(sp)
}
    80005f0c:	853e                	mv	a0,a5
    80005f0e:	70aa                	ld	ra,168(sp)
    80005f10:	740a                	ld	s0,160(sp)
    80005f12:	694a                	ld	s2,144(sp)
    80005f14:	614d                	addi	sp,sp,176
    80005f16:	8082                	ret
    end_op();
    80005f18:	c3efe0ef          	jal	80004356 <end_op>
    return -1;
    80005f1c:	57fd                	li	a5,-1
    80005f1e:	64ea                	ld	s1,152(sp)
    80005f20:	b7f5                	j	80005f0c <sys_chmod+0x72>
    iunlockput(ip);
    80005f22:	8526                	mv	a0,s1
    80005f24:	b75fd0ef          	jal	80003a98 <iunlockput>
    end_op();
    80005f28:	c2efe0ef          	jal	80004356 <end_op>
    return -1;
    80005f2c:	57fd                	li	a5,-1
    80005f2e:	64ea                	ld	s1,152(sp)
    80005f30:	bff1                	j	80005f0c <sys_chmod+0x72>
	...

0000000080005f40 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005f40:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005f42:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005f44:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005f46:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005f48:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80005f4a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80005f4c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005f4e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005f50:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005f52:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005f54:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005f56:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005f58:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80005f5a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80005f5c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005f5e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005f60:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005f62:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005f64:	ab3fc0ef          	jal	80002a16 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005f68:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80005f6a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80005f6c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005f6e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005f70:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005f72:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005f74:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005f76:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005f78:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80005f7a:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80005f7c:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005f7e:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005f80:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005f82:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005f84:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005f86:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005f88:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80005f8a:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80005f8c:	10200073          	sret
    80005f90:	0001                	nop
    80005f92:	00000013          	nop
    80005f96:	00000013          	nop
    80005f9a:	00000013          	nop

0000000080005f9e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005f9e:	1141                	addi	sp,sp,-16
    80005fa0:	e406                	sd	ra,8(sp)
    80005fa2:	e022                	sd	s0,0(sp)
    80005fa4:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005fa6:	0c000737          	lui	a4,0xc000
    80005faa:	4785                	li	a5,1
    80005fac:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80005fae:	c35c                	sw	a5,4(a4)
}
    80005fb0:	60a2                	ld	ra,8(sp)
    80005fb2:	6402                	ld	s0,0(sp)
    80005fb4:	0141                	addi	sp,sp,16
    80005fb6:	8082                	ret

0000000080005fb8 <plicinithart>:

void
plicinithart(void)
{
    80005fb8:	1141                	addi	sp,sp,-16
    80005fba:	e406                	sd	ra,8(sp)
    80005fbc:	e022                	sd	s0,0(sp)
    80005fbe:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005fc0:	a11fb0ef          	jal	800019d0 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80005fc4:	0085179b          	slliw	a5,a0,0x8
    80005fc8:	0c002737          	lui	a4,0xc002
    80005fcc:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005fd0:	97ba                	add	a5,a5,a4
    80005fd2:	40200713          	li	a4,1026
    80005fd6:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005fd8:	00d5151b          	slliw	a0,a0,0xd
    80005fdc:	0c2017b7          	lui	a5,0xc201
    80005fe0:	953e                	add	a0,a0,a5
    80005fe2:	00052023          	sw	zero,0(a0)
}
    80005fe6:	60a2                	ld	ra,8(sp)
    80005fe8:	6402                	ld	s0,0(sp)
    80005fea:	0141                	addi	sp,sp,16
    80005fec:	8082                	ret

0000000080005fee <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005fee:	1141                	addi	sp,sp,-16
    80005ff0:	e406                	sd	ra,8(sp)
    80005ff2:	e022                	sd	s0,0(sp)
    80005ff4:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005ff6:	9dbfb0ef          	jal	800019d0 <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    80005ffa:	00d5151b          	slliw	a0,a0,0xd
    80005ffe:	0c2017b7          	lui	a5,0xc201
    80006002:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80006004:	953e                	add	a0,a0,a5
    80006006:	4108                	lw	a0,0(a0)
  return irq;
}
    80006008:	60a2                	ld	ra,8(sp)
    8000600a:	6402                	ld	s0,0(sp)
    8000600c:	0141                	addi	sp,sp,16
    8000600e:	8082                	ret

0000000080006010 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80006010:	1101                	addi	sp,sp,-32
    80006012:	ec06                	sd	ra,24(sp)
    80006014:	e822                	sd	s0,16(sp)
    80006016:	e426                	sd	s1,8(sp)
    80006018:	1000                	addi	s0,sp,32
    8000601a:	84aa                	mv	s1,a0
  int hart = cpuid();
    8000601c:	9b5fb0ef          	jal	800019d0 <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80006020:	00d5179b          	slliw	a5,a0,0xd
    80006024:	0c201737          	lui	a4,0xc201
    80006028:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    8000602a:	97ba                	add	a5,a5,a4
    8000602c:	c384                	sw	s1,0(a5)
}
    8000602e:	60e2                	ld	ra,24(sp)
    80006030:	6442                	ld	s0,16(sp)
    80006032:	64a2                	ld	s1,8(sp)
    80006034:	6105                	addi	sp,sp,32
    80006036:	8082                	ret

0000000080006038 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80006038:	1141                	addi	sp,sp,-16
    8000603a:	e406                	sd	ra,8(sp)
    8000603c:	e022                	sd	s0,0(sp)
    8000603e:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80006040:	479d                	li	a5,7
    80006042:	04a7ca63          	blt	a5,a0,80006096 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80006046:	00024797          	auipc	a5,0x24
    8000604a:	e3278793          	addi	a5,a5,-462 # 80029e78 <disk>
    8000604e:	97aa                	add	a5,a5,a0
    80006050:	0187c783          	lbu	a5,24(a5)
    80006054:	e7b9                	bnez	a5,800060a2 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80006056:	00451693          	slli	a3,a0,0x4
    8000605a:	00024797          	auipc	a5,0x24
    8000605e:	e1e78793          	addi	a5,a5,-482 # 80029e78 <disk>
    80006062:	6398                	ld	a4,0(a5)
    80006064:	9736                	add	a4,a4,a3
    80006066:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    8000606a:	6398                	ld	a4,0(a5)
    8000606c:	9736                	add	a4,a4,a3
    8000606e:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80006072:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80006076:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    8000607a:	97aa                	add	a5,a5,a0
    8000607c:	4705                	li	a4,1
    8000607e:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80006082:	00024517          	auipc	a0,0x24
    80006086:	e0e50513          	addi	a0,a0,-498 # 80029e90 <disk+0x18>
    8000608a:	85cfc0ef          	jal	800020e6 <wakeup>
}
    8000608e:	60a2                	ld	ra,8(sp)
    80006090:	6402                	ld	s0,0(sp)
    80006092:	0141                	addi	sp,sp,16
    80006094:	8082                	ret
    panic("free_desc 1");
    80006096:	00003517          	auipc	a0,0x3
    8000609a:	5a250513          	addi	a0,a0,1442 # 80009638 <etext+0x638>
    8000609e:	fb8fa0ef          	jal	80000856 <panic>
    panic("free_desc 2");
    800060a2:	00003517          	auipc	a0,0x3
    800060a6:	5a650513          	addi	a0,a0,1446 # 80009648 <etext+0x648>
    800060aa:	facfa0ef          	jal	80000856 <panic>

00000000800060ae <virtio_disk_init>:
{
    800060ae:	1101                	addi	sp,sp,-32
    800060b0:	ec06                	sd	ra,24(sp)
    800060b2:	e822                	sd	s0,16(sp)
    800060b4:	e426                	sd	s1,8(sp)
    800060b6:	e04a                	sd	s2,0(sp)
    800060b8:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800060ba:	00003597          	auipc	a1,0x3
    800060be:	59e58593          	addi	a1,a1,1438 # 80009658 <etext+0x658>
    800060c2:	00024517          	auipc	a0,0x24
    800060c6:	ede50513          	addi	a0,a0,-290 # 80029fa0 <disk+0x128>
    800060ca:	b01fa0ef          	jal	80000bca <initlock>
  memset(&disk.stats, 0, sizeof(disk.stats));
    800060ce:	03800613          	li	a2,56
    800060d2:	4581                	li	a1,0
    800060d4:	00024517          	auipc	a0,0x24
    800060d8:	f1450513          	addi	a0,a0,-236 # 80029fe8 <disk+0x170>
    800060dc:	cc1fa0ef          	jal	80000d9c <memset>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800060e0:	100017b7          	lui	a5,0x10001
    800060e4:	4398                	lw	a4,0(a5)
    800060e6:	2701                	sext.w	a4,a4
    800060e8:	747277b7          	lui	a5,0x74727
    800060ec:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800060f0:	14f71863          	bne	a4,a5,80006240 <virtio_disk_init+0x192>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800060f4:	100017b7          	lui	a5,0x10001
    800060f8:	43dc                	lw	a5,4(a5)
    800060fa:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800060fc:	4709                	li	a4,2
    800060fe:	14e79163          	bne	a5,a4,80006240 <virtio_disk_init+0x192>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80006102:	100017b7          	lui	a5,0x10001
    80006106:	479c                	lw	a5,8(a5)
    80006108:	2781                	sext.w	a5,a5
    8000610a:	12e79b63          	bne	a5,a4,80006240 <virtio_disk_init+0x192>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    8000610e:	100017b7          	lui	a5,0x10001
    80006112:	47d8                	lw	a4,12(a5)
    80006114:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80006116:	554d47b7          	lui	a5,0x554d4
    8000611a:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    8000611e:	12f71163          	bne	a4,a5,80006240 <virtio_disk_init+0x192>
  *R(VIRTIO_MMIO_STATUS) = status;
    80006122:	100017b7          	lui	a5,0x10001
    80006126:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000612a:	4705                	li	a4,1
    8000612c:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000612e:	470d                	li	a4,3
    80006130:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80006132:	10001737          	lui	a4,0x10001
    80006136:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80006138:	c7ffe6b7          	lui	a3,0xc7ffe
    8000613c:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fc9107>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80006140:	8f75                	and	a4,a4,a3
    80006142:	100016b7          	lui	a3,0x10001
    80006146:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006148:	472d                	li	a4,11
    8000614a:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000614c:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80006150:	439c                	lw	a5,0(a5)
    80006152:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80006156:	8ba1                	andi	a5,a5,8
    80006158:	0e078a63          	beqz	a5,8000624c <virtio_disk_init+0x19e>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    8000615c:	100017b7          	lui	a5,0x10001
    80006160:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80006164:	43fc                	lw	a5,68(a5)
    80006166:	2781                	sext.w	a5,a5
    80006168:	0e079863          	bnez	a5,80006258 <virtio_disk_init+0x1aa>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    8000616c:	100017b7          	lui	a5,0x10001
    80006170:	5bdc                	lw	a5,52(a5)
    80006172:	2781                	sext.w	a5,a5
  if (max == 0)
    80006174:	0e078863          	beqz	a5,80006264 <virtio_disk_init+0x1b6>
  if (max < NUM)
    80006178:	471d                	li	a4,7
    8000617a:	0ef77b63          	bgeu	a4,a5,80006270 <virtio_disk_init+0x1c2>
  disk.desc = kalloc();
    8000617e:	9f3fa0ef          	jal	80000b70 <kalloc>
    80006182:	00024497          	auipc	s1,0x24
    80006186:	cf648493          	addi	s1,s1,-778 # 80029e78 <disk>
    8000618a:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    8000618c:	9e5fa0ef          	jal	80000b70 <kalloc>
    80006190:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80006192:	9dffa0ef          	jal	80000b70 <kalloc>
    80006196:	87aa                	mv	a5,a0
    80006198:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    8000619a:	6088                	ld	a0,0(s1)
    8000619c:	0e050063          	beqz	a0,8000627c <virtio_disk_init+0x1ce>
    800061a0:	00024717          	auipc	a4,0x24
    800061a4:	ce073703          	ld	a4,-800(a4) # 80029e80 <disk+0x8>
    800061a8:	cb71                	beqz	a4,8000627c <virtio_disk_init+0x1ce>
    800061aa:	cbe9                	beqz	a5,8000627c <virtio_disk_init+0x1ce>
  memset(disk.desc, 0, PGSIZE);
    800061ac:	6605                	lui	a2,0x1
    800061ae:	4581                	li	a1,0
    800061b0:	bedfa0ef          	jal	80000d9c <memset>
  memset(disk.avail, 0, PGSIZE);
    800061b4:	00024497          	auipc	s1,0x24
    800061b8:	cc448493          	addi	s1,s1,-828 # 80029e78 <disk>
    800061bc:	6605                	lui	a2,0x1
    800061be:	4581                	li	a1,0
    800061c0:	6488                	ld	a0,8(s1)
    800061c2:	bdbfa0ef          	jal	80000d9c <memset>
  memset(disk.used, 0, PGSIZE);
    800061c6:	6605                	lui	a2,0x1
    800061c8:	4581                	li	a1,0
    800061ca:	6888                	ld	a0,16(s1)
    800061cc:	bd1fa0ef          	jal	80000d9c <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800061d0:	100017b7          	lui	a5,0x10001
    800061d4:	4721                	li	a4,8
    800061d6:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800061d8:	4098                	lw	a4,0(s1)
    800061da:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    800061de:	40d8                	lw	a4,4(s1)
    800061e0:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    800061e4:	649c                	ld	a5,8(s1)
    800061e6:	0007869b          	sext.w	a3,a5
    800061ea:	10001737          	lui	a4,0x10001
    800061ee:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    800061f2:	9781                	srai	a5,a5,0x20
    800061f4:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    800061f8:	689c                	ld	a5,16(s1)
    800061fa:	0007869b          	sext.w	a3,a5
    800061fe:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80006202:	9781                	srai	a5,a5,0x20
    80006204:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80006208:	4785                	li	a5,1
    8000620a:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    8000620c:	00f48c23          	sb	a5,24(s1)
    80006210:	00f48ca3          	sb	a5,25(s1)
    80006214:	00f48d23          	sb	a5,26(s1)
    80006218:	00f48da3          	sb	a5,27(s1)
    8000621c:	00f48e23          	sb	a5,28(s1)
    80006220:	00f48ea3          	sb	a5,29(s1)
    80006224:	00f48f23          	sb	a5,30(s1)
    80006228:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    8000622c:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80006230:	07272823          	sw	s2,112(a4)
}
    80006234:	60e2                	ld	ra,24(sp)
    80006236:	6442                	ld	s0,16(sp)
    80006238:	64a2                	ld	s1,8(sp)
    8000623a:	6902                	ld	s2,0(sp)
    8000623c:	6105                	addi	sp,sp,32
    8000623e:	8082                	ret
    panic("could not find virtio disk");
    80006240:	00003517          	auipc	a0,0x3
    80006244:	42850513          	addi	a0,a0,1064 # 80009668 <etext+0x668>
    80006248:	e0efa0ef          	jal	80000856 <panic>
    panic("virtio disk FEATURES_OK unset");
    8000624c:	00003517          	auipc	a0,0x3
    80006250:	43c50513          	addi	a0,a0,1084 # 80009688 <etext+0x688>
    80006254:	e02fa0ef          	jal	80000856 <panic>
    panic("virtio disk should not be ready");
    80006258:	00003517          	auipc	a0,0x3
    8000625c:	45050513          	addi	a0,a0,1104 # 800096a8 <etext+0x6a8>
    80006260:	df6fa0ef          	jal	80000856 <panic>
    panic("virtio disk has no queue 0");
    80006264:	00003517          	auipc	a0,0x3
    80006268:	46450513          	addi	a0,a0,1124 # 800096c8 <etext+0x6c8>
    8000626c:	deafa0ef          	jal	80000856 <panic>
    panic("virtio disk max queue too short");
    80006270:	00003517          	auipc	a0,0x3
    80006274:	47850513          	addi	a0,a0,1144 # 800096e8 <etext+0x6e8>
    80006278:	ddefa0ef          	jal	80000856 <panic>
    panic("virtio disk kalloc");
    8000627c:	00003517          	auipc	a0,0x3
    80006280:	48c50513          	addi	a0,a0,1164 # 80009708 <etext+0x708>
    80006284:	dd2fa0ef          	jal	80000856 <panic>

0000000080006288 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80006288:	711d                	addi	sp,sp,-96
    8000628a:	ec86                	sd	ra,88(sp)
    8000628c:	e8a2                	sd	s0,80(sp)
    8000628e:	e4a6                	sd	s1,72(sp)
    80006290:	e0ca                	sd	s2,64(sp)
    80006292:	fc4e                	sd	s3,56(sp)
    80006294:	f852                	sd	s4,48(sp)
    80006296:	f456                	sd	s5,40(sp)
    80006298:	f05a                	sd	s6,32(sp)
    8000629a:	ec5e                	sd	s7,24(sp)
    8000629c:	e862                	sd	s8,16(sp)
    8000629e:	1080                	addi	s0,sp,96
    800062a0:	89aa                	mv	s3,a0
    800062a2:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800062a4:	00c52b83          	lw	s7,12(a0)
    800062a8:	001b9b9b          	slliw	s7,s7,0x1
    800062ac:	1b82                	slli	s7,s7,0x20
    800062ae:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    800062b2:	00024517          	auipc	a0,0x24
    800062b6:	cee50513          	addi	a0,a0,-786 # 80029fa0 <disk+0x128>
    800062ba:	9cffa0ef          	jal	80000c88 <acquire>
  for (int i = 0; i < NUM; i++) {
    800062be:	44a1                	li	s1,8
      disk.free[i] = 0;
    800062c0:	00024a97          	auipc	s5,0x24
    800062c4:	bb8a8a93          	addi	s5,s5,-1096 # 80029e78 <disk>
  for (int i = 0; i < 3; i++) {
    800062c8:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    800062ca:	5c7d                	li	s8,-1
    800062cc:	a8a5                	j	80006344 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    800062ce:	00fa8733          	add	a4,s5,a5
    800062d2:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    800062d6:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    800062d8:	0207c563          	bltz	a5,80006302 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    800062dc:	2905                	addiw	s2,s2,1
    800062de:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    800062e0:	09490b63          	beq	s2,s4,80006376 <virtio_disk_rw+0xee>
    idx[i] = alloc_desc();
    800062e4:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    800062e6:	00024717          	auipc	a4,0x24
    800062ea:	b9270713          	addi	a4,a4,-1134 # 80029e78 <disk>
    800062ee:	4781                	li	a5,0
    if (disk.free[i]) {
    800062f0:	01874683          	lbu	a3,24(a4)
    800062f4:	fee9                	bnez	a3,800062ce <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    800062f6:	2785                	addiw	a5,a5,1
    800062f8:	0705                	addi	a4,a4,1
    800062fa:	fe979be3          	bne	a5,s1,800062f0 <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    800062fe:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80006302:	01205d63          	blez	s2,8000631c <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80006306:	fa042503          	lw	a0,-96(s0)
    8000630a:	d2fff0ef          	jal	80006038 <free_desc>
      for (int j = 0; j < i; j++)
    8000630e:	4785                	li	a5,1
    80006310:	0127d663          	bge	a5,s2,8000631c <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80006314:	fa442503          	lw	a0,-92(s0)
    80006318:	d21ff0ef          	jal	80006038 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    8000631c:	00024517          	auipc	a0,0x24
    80006320:	b7450513          	addi	a0,a0,-1164 # 80029e90 <disk+0x18>
    80006324:	d57fb0ef          	jal	8000207a <sleep_prepare>
    release(&disk.vdisk_lock);
    80006328:	00024517          	auipc	a0,0x24
    8000632c:	c7850513          	addi	a0,a0,-904 # 80029fa0 <disk+0x128>
    80006330:	a25fa0ef          	jal	80000d54 <release>
    sleep();
    80006334:	d83fb0ef          	jal	800020b6 <sleep>
    acquire(&disk.vdisk_lock);
    80006338:	00024517          	auipc	a0,0x24
    8000633c:	c6850513          	addi	a0,a0,-920 # 80029fa0 <disk+0x128>
    80006340:	949fa0ef          	jal	80000c88 <acquire>
  for (int i = 0; i < 3; i++) {
    80006344:	fa040613          	addi	a2,s0,-96
    80006348:	4901                	li	s2,0
    8000634a:	bf69                	j	800062e4 <virtio_disk_rw+0x5c>
  if (write) {
    disk.stats.write_ops++;
    disk.stats.sectors_written += nsectors;
    disk.stats.bytes_written += BSIZE;
  } else {
    disk.stats.read_ops++;
    8000634c:	00024797          	auipc	a5,0x24
    80006350:	b2c78793          	addi	a5,a5,-1236 # 80029e78 <disk>
    80006354:	1707b703          	ld	a4,368(a5)
    80006358:	0705                	addi	a4,a4,1
    8000635a:	16e7b823          	sd	a4,368(a5)
    disk.stats.sectors_read += nsectors;
    8000635e:	1807b703          	ld	a4,384(a5)
    80006362:	0709                	addi	a4,a4,2
    80006364:	18e7b023          	sd	a4,384(a5)
    disk.stats.bytes_read += BSIZE;
    80006368:	1907b703          	ld	a4,400(a5)
    8000636c:	40070713          	addi	a4,a4,1024
    80006370:	18e7b823          	sd	a4,400(a5)
    80006374:	aaad                	j	800064ee <virtio_disk_rw+0x266>
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006376:	fa042503          	lw	a0,-96(s0)
    8000637a:	00451693          	slli	a3,a0,0x4
  if (write)
    8000637e:	00024797          	auipc	a5,0x24
    80006382:	afa78793          	addi	a5,a5,-1286 # 80029e78 <disk>
    80006386:	00451713          	slli	a4,a0,0x4
    8000638a:	0a070713          	addi	a4,a4,160
    8000638e:	973e                	add	a4,a4,a5
    80006390:	01603633          	snez	a2,s6
    80006394:	c710                	sw	a2,8(a4)
  buf0->reserved = 0;
    80006396:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    8000639a:	01773823          	sd	s7,16(a4)
  disk.desc[idx[0]].addr = (uint64)buf0;
    8000639e:	6398                	ld	a4,0(a5)
    800063a0:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800063a2:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    800063a6:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    800063a8:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    800063aa:	6390                	ld	a2,0(a5)
    800063ac:	00d60833          	add	a6,a2,a3
    800063b0:	4741                	li	a4,16
    800063b2:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800063b6:	4585                	li	a1,1
    800063b8:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    800063bc:	fa442703          	lw	a4,-92(s0)
    800063c0:	00e81723          	sh	a4,14(a6)
  disk.desc[idx[1]].addr = (uint64)b->data;
    800063c4:	0712                	slli	a4,a4,0x4
    800063c6:	963a                	add	a2,a2,a4
    800063c8:	0b898813          	addi	a6,s3,184
    800063cc:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    800063d0:	0007b883          	ld	a7,0(a5)
    800063d4:	9746                	add	a4,a4,a7
    800063d6:	40000613          	li	a2,1024
    800063da:	c710                	sw	a2,8(a4)
  if (write)
    800063dc:	001b3613          	seqz	a2,s6
    800063e0:	0016161b          	slliw	a2,a2,0x1
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800063e4:	8e4d                	or	a2,a2,a1
    800063e6:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    800063ea:	fa842603          	lw	a2,-88(s0)
    800063ee:	00c71723          	sh	a2,14(a4)
  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    800063f2:	00451813          	slli	a6,a0,0x4
    800063f6:	02080813          	addi	a6,a6,32
    800063fa:	983e                	add	a6,a6,a5
    800063fc:	577d                	li	a4,-1
    800063fe:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80006402:	0612                	slli	a2,a2,0x4
    80006404:	98b2                	add	a7,a7,a2
    80006406:	03068713          	addi	a4,a3,48
    8000640a:	973e                	add	a4,a4,a5
    8000640c:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80006410:	6398                	ld	a4,0(a5)
    80006412:	9732                	add	a4,a4,a2
    80006414:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80006416:	4689                	li	a3,2
    80006418:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    8000641c:	00071723          	sh	zero,14(a4)
  b->disk = 1;
    80006420:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80006424:	01383423          	sd	s3,8(a6)
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80006428:	6794                	ld	a3,8(a5)
    8000642a:	0026d703          	lhu	a4,2(a3)
    8000642e:	8b1d                	andi	a4,a4,7
    80006430:	0706                	slli	a4,a4,0x1
    80006432:	96ba                	add	a3,a3,a4
    80006434:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80006438:	0ff0000f          	fence
  disk.avail->idx += 1; // not % NUM ...
    8000643c:	6798                	ld	a4,8(a5)
    8000643e:	00275783          	lhu	a5,2(a4)
    80006442:	2785                	addiw	a5,a5,1
    80006444:	00f71123          	sh	a5,2(a4)
    80006448:	0ff0000f          	fence
  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    8000644c:	100017b7          	lui	a5,0x10001
    80006450:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>
  while (b->disk == 1) {
    80006454:	0049a783          	lw	a5,4(s3)
    release(&disk.vdisk_lock);
    80006458:	00024497          	auipc	s1,0x24
    8000645c:	b4848493          	addi	s1,s1,-1208 # 80029fa0 <disk+0x128>
  while (b->disk == 1) {
    80006460:	892e                	mv	s2,a1
    80006462:	02b79163          	bne	a5,a1,80006484 <virtio_disk_rw+0x1fc>
    sleep_prepare(b);
    80006466:	854e                	mv	a0,s3
    80006468:	c13fb0ef          	jal	8000207a <sleep_prepare>
    release(&disk.vdisk_lock);
    8000646c:	8526                	mv	a0,s1
    8000646e:	8e7fa0ef          	jal	80000d54 <release>
    sleep();
    80006472:	c45fb0ef          	jal	800020b6 <sleep>
    acquire(&disk.vdisk_lock);
    80006476:	8526                	mv	a0,s1
    80006478:	811fa0ef          	jal	80000c88 <acquire>
  while (b->disk == 1) {
    8000647c:	0049a783          	lw	a5,4(s3)
    80006480:	ff2783e3          	beq	a5,s2,80006466 <virtio_disk_rw+0x1de>
  disk.info[idx[0]].b = 0;
    80006484:	fa042903          	lw	s2,-96(s0)
    80006488:	00491713          	slli	a4,s2,0x4
    8000648c:	02070713          	addi	a4,a4,32
    80006490:	00024797          	auipc	a5,0x24
    80006494:	9e878793          	addi	a5,a5,-1560 # 80029e78 <disk>
    80006498:	97ba                	add	a5,a5,a4
    8000649a:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    8000649e:	00024997          	auipc	s3,0x24
    800064a2:	9da98993          	addi	s3,s3,-1574 # 80029e78 <disk>
    800064a6:	00491713          	slli	a4,s2,0x4
    800064aa:	0009b783          	ld	a5,0(s3)
    800064ae:	97ba                	add	a5,a5,a4
    800064b0:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    800064b4:	854a                	mv	a0,s2
    800064b6:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    800064ba:	b7fff0ef          	jal	80006038 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    800064be:	8885                	andi	s1,s1,1
    800064c0:	f0fd                	bnez	s1,800064a6 <virtio_disk_rw+0x21e>
  if (write) {
    800064c2:	e80b05e3          	beqz	s6,8000634c <virtio_disk_rw+0xc4>
    disk.stats.write_ops++;
    800064c6:	00024797          	auipc	a5,0x24
    800064ca:	9b278793          	addi	a5,a5,-1614 # 80029e78 <disk>
    800064ce:	1787b703          	ld	a4,376(a5)
    800064d2:	0705                	addi	a4,a4,1
    800064d4:	16e7bc23          	sd	a4,376(a5)
    disk.stats.sectors_written += nsectors;
    800064d8:	1887b703          	ld	a4,392(a5)
    800064dc:	0709                	addi	a4,a4,2
    800064de:	18e7b423          	sd	a4,392(a5)
    disk.stats.bytes_written += BSIZE;
    800064e2:	1987b703          	ld	a4,408(a5)
    800064e6:	40070713          	addi	a4,a4,1024
    800064ea:	18e7bc23          	sd	a4,408(a5)
  }

  release(&disk.vdisk_lock);
    800064ee:	00024517          	auipc	a0,0x24
    800064f2:	ab250513          	addi	a0,a0,-1358 # 80029fa0 <disk+0x128>
    800064f6:	85ffa0ef          	jal	80000d54 <release>
}
    800064fa:	60e6                	ld	ra,88(sp)
    800064fc:	6446                	ld	s0,80(sp)
    800064fe:	64a6                	ld	s1,72(sp)
    80006500:	6906                	ld	s2,64(sp)
    80006502:	79e2                	ld	s3,56(sp)
    80006504:	7a42                	ld	s4,48(sp)
    80006506:	7aa2                	ld	s5,40(sp)
    80006508:	7b02                	ld	s6,32(sp)
    8000650a:	6be2                	ld	s7,24(sp)
    8000650c:	6c42                	ld	s8,16(sp)
    8000650e:	6125                	addi	sp,sp,96
    80006510:	8082                	ret

0000000080006512 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006512:	1101                	addi	sp,sp,-32
    80006514:	ec06                	sd	ra,24(sp)
    80006516:	e822                	sd	s0,16(sp)
    80006518:	e426                	sd	s1,8(sp)
    8000651a:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    8000651c:	00024497          	auipc	s1,0x24
    80006520:	95c48493          	addi	s1,s1,-1700 # 80029e78 <disk>
    80006524:	00024517          	auipc	a0,0x24
    80006528:	a7c50513          	addi	a0,a0,-1412 # 80029fa0 <disk+0x128>
    8000652c:	f5cfa0ef          	jal	80000c88 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006530:	100017b7          	lui	a5,0x10001
    80006534:	53bc                	lw	a5,96(a5)
    80006536:	8b8d                	andi	a5,a5,3
    80006538:	10001737          	lui	a4,0x10001
    8000653c:	d37c                	sw	a5,100(a4)
    8000653e:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    80006542:	689c                	ld	a5,16(s1)
    80006544:	0204d703          	lhu	a4,32(s1)
    80006548:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    8000654c:	04f70863          	beq	a4,a5,8000659c <virtio_disk_intr+0x8a>
    80006550:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80006554:	6898                	ld	a4,16(s1)
    80006556:	0204d783          	lhu	a5,32(s1)
    8000655a:	8b9d                	andi	a5,a5,7
    8000655c:	078e                	slli	a5,a5,0x3
    8000655e:	97ba                	add	a5,a5,a4
    80006560:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0) {
    80006562:	00479713          	slli	a4,a5,0x4
    80006566:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    8000656a:	9726                	add	a4,a4,s1
    8000656c:	01074703          	lbu	a4,16(a4)
    80006570:	e329                	bnez	a4,800065b2 <virtio_disk_intr+0xa0>
      /* MODULE 7: Virtio Disk Statistics */
      disk.stats.io_errors++;
      panic("virtio_disk_intr status");
    }

    struct buf *b = disk.info[id].b;
    80006572:	0792                	slli	a5,a5,0x4
    80006574:	02078793          	addi	a5,a5,32
    80006578:	97a6                	add	a5,a5,s1
    8000657a:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    8000657c:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80006580:	b67fb0ef          	jal	800020e6 <wakeup>

    disk.used_idx += 1;
    80006584:	0204d783          	lhu	a5,32(s1)
    80006588:	2785                	addiw	a5,a5,1
    8000658a:	17c2                	slli	a5,a5,0x30
    8000658c:	93c1                	srli	a5,a5,0x30
    8000658e:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    80006592:	6898                	ld	a4,16(s1)
    80006594:	00275703          	lhu	a4,2(a4)
    80006598:	faf71ce3          	bne	a4,a5,80006550 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    8000659c:	00024517          	auipc	a0,0x24
    800065a0:	a0450513          	addi	a0,a0,-1532 # 80029fa0 <disk+0x128>
    800065a4:	fb0fa0ef          	jal	80000d54 <release>
}
    800065a8:	60e2                	ld	ra,24(sp)
    800065aa:	6442                	ld	s0,16(sp)
    800065ac:	64a2                	ld	s1,8(sp)
    800065ae:	6105                	addi	sp,sp,32
    800065b0:	8082                	ret
      disk.stats.io_errors++;
    800065b2:	00024717          	auipc	a4,0x24
    800065b6:	8c670713          	addi	a4,a4,-1850 # 80029e78 <disk>
    800065ba:	1a073783          	ld	a5,416(a4)
    800065be:	0785                	addi	a5,a5,1
    800065c0:	1af73023          	sd	a5,416(a4)
      panic("virtio_disk_intr status");
    800065c4:	00003517          	auipc	a0,0x3
    800065c8:	15c50513          	addi	a0,a0,348 # 80009720 <etext+0x720>
    800065cc:	a8afa0ef          	jal	80000856 <panic>

00000000800065d0 <virtio_disk_stats>:

/* MODULE 7: Virtio Disk Statistics */
int
virtio_disk_stats(struct disk_stats *st)
{
  if (st == 0)
    800065d0:	c525                	beqz	a0,80006638 <virtio_disk_stats+0x68>
{
    800065d2:	1101                	addi	sp,sp,-32
    800065d4:	ec06                	sd	ra,24(sp)
    800065d6:	e822                	sd	s0,16(sp)
    800065d8:	e426                	sd	s1,8(sp)
    800065da:	e04a                	sd	s2,0(sp)
    800065dc:	1000                	addi	s0,sp,32
    800065de:	84aa                	mv	s1,a0
    return -1;

  acquire(&disk.vdisk_lock);
    800065e0:	00024917          	auipc	s2,0x24
    800065e4:	89890913          	addi	s2,s2,-1896 # 80029e78 <disk>
    800065e8:	00024517          	auipc	a0,0x24
    800065ec:	9b850513          	addi	a0,a0,-1608 # 80029fa0 <disk+0x128>
    800065f0:	e98fa0ef          	jal	80000c88 <acquire>
  *st = disk.stats;
    800065f4:	17093503          	ld	a0,368(s2)
    800065f8:	17893583          	ld	a1,376(s2)
    800065fc:	18093603          	ld	a2,384(s2)
    80006600:	18893683          	ld	a3,392(s2)
    80006604:	19093703          	ld	a4,400(s2)
    80006608:	19893783          	ld	a5,408(s2)
    8000660c:	e088                	sd	a0,0(s1)
    8000660e:	e48c                	sd	a1,8(s1)
    80006610:	e890                	sd	a2,16(s1)
    80006612:	ec94                	sd	a3,24(s1)
    80006614:	f098                	sd	a4,32(s1)
    80006616:	f49c                	sd	a5,40(s1)
    80006618:	1a093783          	ld	a5,416(s2)
    8000661c:	f89c                	sd	a5,48(s1)
  release(&disk.vdisk_lock);
    8000661e:	00024517          	auipc	a0,0x24
    80006622:	98250513          	addi	a0,a0,-1662 # 80029fa0 <disk+0x128>
    80006626:	f2efa0ef          	jal	80000d54 <release>
  return 0;
    8000662a:	4501                	li	a0,0
}
    8000662c:	60e2                	ld	ra,24(sp)
    8000662e:	6442                	ld	s0,16(sp)
    80006630:	64a2                	ld	s1,8(sp)
    80006632:	6902                	ld	s2,0(sp)
    80006634:	6105                	addi	sp,sp,32
    80006636:	8082                	ret
    return -1;
    80006638:	557d                	li	a0,-1
}
    8000663a:	8082                	ret

000000008000663c <shminit>:
  struct shm_segment segments[NSHM];
} shmtab;

void
shminit(void)
{
    8000663c:	1141                	addi	sp,sp,-16
    8000663e:	e406                	sd	ra,8(sp)
    80006640:	e022                	sd	s0,0(sp)
    80006642:	0800                	addi	s0,sp,16
  initlock(&shmtab.lock, "shmtab");
    80006644:	00003597          	auipc	a1,0x3
    80006648:	0f458593          	addi	a1,a1,244 # 80009738 <etext+0x738>
    8000664c:	00024517          	auipc	a0,0x24
    80006650:	9d450513          	addi	a0,a0,-1580 # 8002a020 <shmtab>
    80006654:	d76fa0ef          	jal	80000bca <initlock>
  for (int i = 0; i < NSHM; i++) {
    80006658:	00024797          	auipc	a5,0x24
    8000665c:	a1078793          	addi	a5,a5,-1520 # 8002a068 <shmtab+0x48>
    80006660:	4701                	li	a4,0
    80006662:	46c1                	li	a3,16
    shmtab.segments[i].valid = 0;
    80006664:	0007a023          	sw	zero,0(a5)
    shmtab.segments[i].key = 0;
    80006668:	0007a223          	sw	zero,4(a5)
    shmtab.segments[i].shmid = i;
    8000666c:	c798                	sw	a4,8(a5)
    shmtab.segments[i].size = 0;
    8000666e:	0007b823          	sd	zero,16(a5)
    shmtab.segments[i].frame = 0;
    80006672:	0007bc23          	sd	zero,24(a5)
    shmtab.segments[i].refcount = 0;
    80006676:	0207a023          	sw	zero,32(a5)
  for (int i = 0; i < NSHM; i++) {
    8000667a:	2705                	addiw	a4,a4,1
    8000667c:	02878793          	addi	a5,a5,40
    80006680:	fed712e3          	bne	a4,a3,80006664 <shminit+0x28>
  }
}
    80006684:	60a2                	ld	ra,8(sp)
    80006686:	6402                	ld	s0,0(sp)
    80006688:	0141                	addi	sp,sp,16
    8000668a:	8082                	ret

000000008000668c <kshmget>:

int
kshmget(int key, int size)
{
    8000668c:	7179                	addi	sp,sp,-48
    8000668e:	f406                	sd	ra,40(sp)
    80006690:	f022                	sd	s0,32(sp)
    80006692:	ec26                	sd	s1,24(sp)
    80006694:	1800                	addi	s0,sp,48
  if (key <= 0 || size <= 0 || size > SHM_MAX_SIZE)
    80006696:	fff5871b          	addiw	a4,a1,-1
    8000669a:	6785                	lui	a5,0x1
    8000669c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000669e:	10e7ea63          	bltu	a5,a4,800067b2 <kshmget+0x126>
    800066a2:	e84a                	sd	s2,16(sp)
    800066a4:	892a                	mv	s2,a0
    800066a6:	84ae                	mv	s1,a1
    800066a8:	10a05463          	blez	a0,800067b0 <kshmget+0x124>
    return -1;

  acquire(&shmtab.lock);
    800066ac:	00024517          	auipc	a0,0x24
    800066b0:	97450513          	addi	a0,a0,-1676 # 8002a020 <shmtab>
    800066b4:	dd4fa0ef          	jal	80000c88 <acquire>

  // Check if segment with key already exists
  for (int i = 0; i < NSHM; i++) {
    800066b8:	00024617          	auipc	a2,0x24
    800066bc:	9b060613          	addi	a2,a2,-1616 # 8002a068 <shmtab+0x48>
  acquire(&shmtab.lock);
    800066c0:	87b2                	mv	a5,a2
  for (int i = 0; i < NSHM; i++) {
    800066c2:	4701                	li	a4,0
    800066c4:	4841                	li	a6,16
    800066c6:	a839                	j	800066e4 <kshmget+0x58>
      if (size <= shmtab.segments[i].size) {
        int id = shmtab.segments[i].shmid;
        release(&shmtab.lock);
        return id;
      } else {
        release(&shmtab.lock);
    800066c8:	00024517          	auipc	a0,0x24
    800066cc:	95850513          	addi	a0,a0,-1704 # 8002a020 <shmtab>
    800066d0:	e84fa0ef          	jal	80000d54 <release>
        return -1; // Requested size exceeds existing segment size
    800066d4:	54fd                	li	s1,-1
    800066d6:	6942                	ld	s2,16(sp)
    800066d8:	a865                	j	80006790 <kshmget+0x104>
  for (int i = 0; i < NSHM; i++) {
    800066da:	2705                	addiw	a4,a4,1
    800066dc:	02878793          	addi	a5,a5,40
    800066e0:	03070e63          	beq	a4,a6,8000671c <kshmget+0x90>
    if (shmtab.segments[i].valid && shmtab.segments[i].key == key) {
    800066e4:	4394                	lw	a3,0(a5)
    800066e6:	daf5                	beqz	a3,800066da <kshmget+0x4e>
    800066e8:	43d4                	lw	a3,4(a5)
    800066ea:	ff2698e3          	bne	a3,s2,800066da <kshmget+0x4e>
      if (size <= shmtab.segments[i].size) {
    800066ee:	00271793          	slli	a5,a4,0x2
    800066f2:	97ba                	add	a5,a5,a4
    800066f4:	078e                	slli	a5,a5,0x3
    800066f6:	00024697          	auipc	a3,0x24
    800066fa:	92a68693          	addi	a3,a3,-1750 # 8002a020 <shmtab>
    800066fe:	97b6                	add	a5,a5,a3
    80006700:	6fbc                	ld	a5,88(a5)
    80006702:	fc97e3e3          	bltu	a5,s1,800066c8 <kshmget+0x3c>
        int id = shmtab.segments[i].shmid;
    80006706:	00271793          	slli	a5,a4,0x2
    8000670a:	97ba                	add	a5,a5,a4
    8000670c:	078e                	slli	a5,a5,0x3
    8000670e:	97b6                	add	a5,a5,a3
    80006710:	4ba4                	lw	s1,80(a5)
        release(&shmtab.lock);
    80006712:	8536                	mv	a0,a3
    80006714:	e40fa0ef          	jal	80000d54 <release>
        return id;
    80006718:	6942                	ld	s2,16(sp)
    8000671a:	a89d                	j	80006790 <kshmget+0x104>
    }
  }

  // Find a free slot
  int free_idx = -1;
  for (int i = 0; i < NSHM; i++) {
    8000671c:	4481                	li	s1,0
    8000671e:	4741                	li	a4,16
    if (!shmtab.segments[i].valid) {
    80006720:	421c                	lw	a5,0(a2)
    80006722:	cf99                	beqz	a5,80006740 <kshmget+0xb4>
  for (int i = 0; i < NSHM; i++) {
    80006724:	2485                	addiw	s1,s1,1
    80006726:	02860613          	addi	a2,a2,40
    8000672a:	fee49be3          	bne	s1,a4,80006720 <kshmget+0x94>
      break;
    }
  }

  if (free_idx == -1) {
    release(&shmtab.lock);
    8000672e:	00024517          	auipc	a0,0x24
    80006732:	8f250513          	addi	a0,a0,-1806 # 8002a020 <shmtab>
    80006736:	e1efa0ef          	jal	80000d54 <release>
    return -1; // Shared memory table full
    8000673a:	54fd                	li	s1,-1
    8000673c:	6942                	ld	s2,16(sp)
    8000673e:	a889                	j	80006790 <kshmget+0x104>
  if (free_idx == -1) {
    80006740:	57fd                	li	a5,-1
    80006742:	fef486e3          	beq	s1,a5,8000672e <kshmget+0xa2>
    80006746:	e44e                	sd	s3,8(sp)
  }

  // Allocate a physical page frame
  void *frame = kalloc();
    80006748:	c28fa0ef          	jal	80000b70 <kalloc>
    8000674c:	89aa                	mv	s3,a0
  if (frame == 0) {
    8000674e:	c539                	beqz	a0,8000679c <kshmget+0x110>
    release(&shmtab.lock);
    return -1; // Out of physical memory
  }

  memset(frame, 0, PGSIZE);
    80006750:	6605                	lui	a2,0x1
    80006752:	4581                	li	a1,0
    80006754:	e48fa0ef          	jal	80000d9c <memset>

  shmtab.segments[free_idx].valid = 1;
    80006758:	00249713          	slli	a4,s1,0x2
    8000675c:	9726                	add	a4,a4,s1
    8000675e:	070e                	slli	a4,a4,0x3
    80006760:	00024797          	auipc	a5,0x24
    80006764:	8c078793          	addi	a5,a5,-1856 # 8002a020 <shmtab>
    80006768:	97ba                	add	a5,a5,a4
    8000676a:	4705                	li	a4,1
    8000676c:	c7b8                	sw	a4,72(a5)
  shmtab.segments[free_idx].key = key;
    8000676e:	0527a623          	sw	s2,76(a5)
  shmtab.segments[free_idx].shmid = free_idx;
    80006772:	cba4                	sw	s1,80(a5)
  shmtab.segments[free_idx].size = PGSIZE;
    80006774:	6705                	lui	a4,0x1
    80006776:	efb8                	sd	a4,88(a5)
  shmtab.segments[free_idx].frame = frame;
    80006778:	0737b023          	sd	s3,96(a5)
  shmtab.segments[free_idx].refcount = 0;
    8000677c:	0607a423          	sw	zero,104(a5)

  release(&shmtab.lock);
    80006780:	00024517          	auipc	a0,0x24
    80006784:	8a050513          	addi	a0,a0,-1888 # 8002a020 <shmtab>
    80006788:	dccfa0ef          	jal	80000d54 <release>
  return free_idx;
    8000678c:	6942                	ld	s2,16(sp)
    8000678e:	69a2                	ld	s3,8(sp)
}
    80006790:	8526                	mv	a0,s1
    80006792:	70a2                	ld	ra,40(sp)
    80006794:	7402                	ld	s0,32(sp)
    80006796:	64e2                	ld	s1,24(sp)
    80006798:	6145                	addi	sp,sp,48
    8000679a:	8082                	ret
    release(&shmtab.lock);
    8000679c:	00024517          	auipc	a0,0x24
    800067a0:	88450513          	addi	a0,a0,-1916 # 8002a020 <shmtab>
    800067a4:	db0fa0ef          	jal	80000d54 <release>
    return -1; // Out of physical memory
    800067a8:	54fd                	li	s1,-1
    800067aa:	6942                	ld	s2,16(sp)
    800067ac:	69a2                	ld	s3,8(sp)
    800067ae:	b7cd                	j	80006790 <kshmget+0x104>
    800067b0:	6942                	ld	s2,16(sp)
    return -1;
    800067b2:	54fd                	li	s1,-1
    800067b4:	bff1                	j	80006790 <kshmget+0x104>

00000000800067b6 <kshmat>:

uint64
kshmat(int shmid)
{
    800067b6:	7179                	addi	sp,sp,-48
    800067b8:	f406                	sd	ra,40(sp)
    800067ba:	f022                	sd	s0,32(sp)
    800067bc:	e44e                	sd	s3,8(sp)
    800067be:	1800                	addi	s0,sp,48
  if (shmid < 0 || shmid >= NSHM)
    800067c0:	47bd                	li	a5,15
    return (uint64)-1;
    800067c2:	59fd                	li	s3,-1
  if (shmid < 0 || shmid >= NSHM)
    800067c4:	04a7eb63          	bltu	a5,a0,8000681a <kshmat+0x64>
    800067c8:	ec26                	sd	s1,24(sp)
    800067ca:	e052                	sd	s4,0(sp)
    800067cc:	84aa                	mv	s1,a0

  struct proc *p = myproc();
    800067ce:	a36fb0ef          	jal	80001a04 <myproc>
    800067d2:	8a2a                	mv	s4,a0
  if (p == 0)
    800067d4:	10050663          	beqz	a0,800068e0 <kshmat+0x12a>
    800067d8:	19850793          	addi	a5,a0,408
    800067dc:	1d850693          	addi	a3,a0,472
    800067e0:	a021                	j	800067e8 <kshmat+0x32>
    return (uint64)-1;

  // Check if already attached in this process
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800067e2:	07c1                	addi	a5,a5,16
    800067e4:	00d78c63          	beq	a5,a3,800067fc <kshmat+0x46>
    if (p->shm[i].shmid == shmid && p->shm[i].va != 0) {
    800067e8:	4398                	lw	a4,0(a5)
    800067ea:	fe971ce3          	bne	a4,s1,800067e2 <kshmat+0x2c>
    800067ee:	0087b983          	ld	s3,8(a5)
    800067f2:	fe0988e3          	beqz	s3,800067e2 <kshmat+0x2c>
    800067f6:	64e2                	ld	s1,24(sp)
    800067f8:	6a02                	ld	s4,0(sp)
    800067fa:	a005                	j	8000681a <kshmat+0x64>
    800067fc:	e84a                	sd	s2,16(sp)
    800067fe:	1a0a0793          	addi	a5,s4,416
    }
  }

  // Find a free slot in process attachments
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006802:	4901                	li	s2,0
    80006804:	4691                	li	a3,4
    if (p->shm[i].va == 0) {
    80006806:	6398                	ld	a4,0(a5)
    80006808:	cf19                	beqz	a4,80006826 <kshmat+0x70>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000680a:	2905                	addiw	s2,s2,1
    8000680c:	07c1                	addi	a5,a5,16
    8000680e:	fed91ce3          	bne	s2,a3,80006806 <kshmat+0x50>
      break;
    }
  }

  if (proc_slot == -1)
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    80006812:	59fd                	li	s3,-1
    80006814:	64e2                	ld	s1,24(sp)
    80006816:	6942                	ld	s2,16(sp)
    80006818:	6a02                	ld	s4,0(sp)

  release(&shmtab.lock);

  sfence_vma();
  return va;
}
    8000681a:	854e                	mv	a0,s3
    8000681c:	70a2                	ld	ra,40(sp)
    8000681e:	7402                	ld	s0,32(sp)
    80006820:	69a2                	ld	s3,8(sp)
    80006822:	6145                	addi	sp,sp,48
    80006824:	8082                	ret
  if (proc_slot == -1)
    80006826:	57fd                	li	a5,-1
    80006828:	0cf90063          	beq	s2,a5,800068e8 <kshmat+0x132>
  acquire(&shmtab.lock);
    8000682c:	00023517          	auipc	a0,0x23
    80006830:	7f450513          	addi	a0,a0,2036 # 8002a020 <shmtab>
    80006834:	c54fa0ef          	jal	80000c88 <acquire>
  if (!shmtab.segments[shmid].valid || shmtab.segments[shmid].frame == 0) {
    80006838:	00249793          	slli	a5,s1,0x2
    8000683c:	97a6                	add	a5,a5,s1
    8000683e:	078e                	slli	a5,a5,0x3
    80006840:	00023717          	auipc	a4,0x23
    80006844:	7e070713          	addi	a4,a4,2016 # 8002a020 <shmtab>
    80006848:	97ba                	add	a5,a5,a4
    8000684a:	47bc                	lw	a5,72(a5)
    8000684c:	c7a5                	beqz	a5,800068b4 <kshmat+0xfe>
    8000684e:	00249793          	slli	a5,s1,0x2
    80006852:	97a6                	add	a5,a5,s1
    80006854:	078e                	slli	a5,a5,0x3
    80006856:	97ba                	add	a5,a5,a4
    80006858:	73b4                	ld	a3,96(a5)
    8000685a:	cea9                	beqz	a3,800068b4 <kshmat+0xfe>
  uint64 va = SHM_BASE + (uint64)proc_slot * PGSIZE;
    8000685c:	040009b7          	lui	s3,0x4000
    80006860:	39e1                	addiw	s3,s3,-8 # 3fffff8 <_entry-0x7c000008>
    80006862:	013909bb          	addw	s3,s2,s3
    80006866:	09b2                	slli	s3,s3,0xc
  if (mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame,
    80006868:	4759                	li	a4,22
    8000686a:	6605                	lui	a2,0x1
    8000686c:	85ce                	mv	a1,s3
    8000686e:	080a3503          	ld	a0,128(s4)
    80006872:	8a5fa0ef          	jal	80001116 <mappages>
    80006876:	e931                	bnez	a0,800068ca <kshmat+0x114>
  seg->refcount++;
    80006878:	00249793          	slli	a5,s1,0x2
    8000687c:	97a6                	add	a5,a5,s1
    8000687e:	078e                	slli	a5,a5,0x3
    80006880:	00023717          	auipc	a4,0x23
    80006884:	7a070713          	addi	a4,a4,1952 # 8002a020 <shmtab>
    80006888:	97ba                	add	a5,a5,a4
    8000688a:	57b8                	lw	a4,104(a5)
    8000688c:	2705                	addiw	a4,a4,1
    8000688e:	d7b8                	sw	a4,104(a5)
  p->shm[proc_slot].shmid = shmid;
    80006890:	0912                	slli	s2,s2,0x4
    80006892:	9a4a                	add	s4,s4,s2
    80006894:	189a2c23          	sw	s1,408(s4)
  p->shm[proc_slot].va = va;
    80006898:	1b3a3023          	sd	s3,416(s4)
  release(&shmtab.lock);
    8000689c:	00023517          	auipc	a0,0x23
    800068a0:	78450513          	addi	a0,a0,1924 # 8002a020 <shmtab>
    800068a4:	cb0fa0ef          	jal	80000d54 <release>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800068a8:	12000073          	sfence.vma
  return va;
    800068ac:	64e2                	ld	s1,24(sp)
    800068ae:	6942                	ld	s2,16(sp)
    800068b0:	6a02                	ld	s4,0(sp)
    800068b2:	b7a5                	j	8000681a <kshmat+0x64>
    release(&shmtab.lock);
    800068b4:	00023517          	auipc	a0,0x23
    800068b8:	76c50513          	addi	a0,a0,1900 # 8002a020 <shmtab>
    800068bc:	c98fa0ef          	jal	80000d54 <release>
    return (uint64)-1;
    800068c0:	59fd                	li	s3,-1
    800068c2:	64e2                	ld	s1,24(sp)
    800068c4:	6942                	ld	s2,16(sp)
    800068c6:	6a02                	ld	s4,0(sp)
    800068c8:	bf89                	j	8000681a <kshmat+0x64>
    release(&shmtab.lock);
    800068ca:	00023517          	auipc	a0,0x23
    800068ce:	75650513          	addi	a0,a0,1878 # 8002a020 <shmtab>
    800068d2:	c82fa0ef          	jal	80000d54 <release>
    return (uint64)-1;
    800068d6:	59fd                	li	s3,-1
    800068d8:	64e2                	ld	s1,24(sp)
    800068da:	6942                	ld	s2,16(sp)
    800068dc:	6a02                	ld	s4,0(sp)
    800068de:	bf35                	j	8000681a <kshmat+0x64>
    return (uint64)-1;
    800068e0:	59fd                	li	s3,-1
    800068e2:	64e2                	ld	s1,24(sp)
    800068e4:	6a02                	ld	s4,0(sp)
    800068e6:	bf15                	j	8000681a <kshmat+0x64>
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    800068e8:	59fd                	li	s3,-1
    800068ea:	64e2                	ld	s1,24(sp)
    800068ec:	6942                	ld	s2,16(sp)
    800068ee:	6a02                	ld	s4,0(sp)
    800068f0:	b72d                	j	8000681a <kshmat+0x64>

00000000800068f2 <kshmdt>:

int
kshmdt(uint64 va)
{
  if ((va % PGSIZE) != 0)
    800068f2:	03451793          	slli	a5,a0,0x34
    800068f6:	0e079f63          	bnez	a5,800069f4 <kshmdt+0x102>
{
    800068fa:	7179                	addi	sp,sp,-48
    800068fc:	f406                	sd	ra,40(sp)
    800068fe:	f022                	sd	s0,32(sp)
    80006900:	e84a                	sd	s2,16(sp)
    80006902:	1800                	addi	s0,sp,48
    80006904:	892a                	mv	s2,a0
    return -1; // Must be page aligned

  if (va < SHM_BASE || va >= SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)
    80006906:	ff8007b7          	lui	a5,0xff800
    8000690a:	0785                	addi	a5,a5,1 # ffffffffff800001 <end+0xffffffff7f7caba9>
    8000690c:	07be                	slli	a5,a5,0xf
    8000690e:	97aa                	add	a5,a5,a0
    80006910:	6711                	lui	a4,0x4
    80006912:	0ee7f363          	bgeu	a5,a4,800069f8 <kshmdt+0x106>
    return -1; // Out of shared memory address range

  struct proc *p = myproc();
    80006916:	8eefb0ef          	jal	80001a04 <myproc>
    8000691a:	872a                	mv	a4,a0
  if (p == 0)
    8000691c:	c165                	beqz	a0,800069fc <kshmdt+0x10a>
    8000691e:	1a050793          	addi	a5,a0,416
    return -1;

  // Find the attachment in process table
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006922:	4501                	li	a0,0
    80006924:	4611                	li	a2,4
    if (p->shm[i].va == va) {
    80006926:	6394                	ld	a3,0(a5)
    80006928:	01268863          	beq	a3,s2,80006938 <kshmdt+0x46>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000692c:	2505                	addiw	a0,a0,1
    8000692e:	07c1                	addi	a5,a5,16
    80006930:	fec51be3          	bne	a0,a2,80006926 <kshmdt+0x34>
      break;
    }
  }

  if (proc_slot == -1)
    return -1; // Virtual address not attached
    80006934:	557d                	li	a0,-1
    80006936:	a8bd                	j	800069b4 <kshmdt+0xc2>
  if (proc_slot == -1)
    80006938:	57fd                	li	a5,-1
    8000693a:	06f50d63          	beq	a0,a5,800069b4 <kshmdt+0xc2>
    8000693e:	ec26                	sd	s1,24(sp)
    80006940:	e44e                	sd	s3,8(sp)

  int shmid = p->shm[proc_slot].shmid;
    80006942:	00451493          	slli	s1,a0,0x4
    80006946:	94ba                	add	s1,s1,a4
    80006948:	1984a983          	lw	s3,408(s1)
  if (shmid < 0 || shmid >= NSHM)
    8000694c:	47bd                	li	a5,15
    8000694e:	0b37e963          	bltu	a5,s3,80006a00 <kshmdt+0x10e>
    return -1;

  // Unmap the page from the process page table
  // Pass do_free = 0 so uvmunmap does NOT call kfree on the shared physical frame
  uvmunmap(p->pagetable, va, 1, 0);
    80006952:	4681                	li	a3,0
    80006954:	4605                	li	a2,1
    80006956:	85ca                	mv	a1,s2
    80006958:	6348                	ld	a0,128(a4)
    8000695a:	99bfa0ef          	jal	800012f4 <uvmunmap>
    8000695e:	12000073          	sfence.vma
  sfence_vma();

  p->shm[proc_slot].shmid = -1;
    80006962:	57fd                	li	a5,-1
    80006964:	18f4ac23          	sw	a5,408(s1)
  p->shm[proc_slot].va = 0;
    80006968:	1a04b023          	sd	zero,416(s1)

  acquire(&shmtab.lock);
    8000696c:	00023517          	auipc	a0,0x23
    80006970:	6b450513          	addi	a0,a0,1716 # 8002a020 <shmtab>
    80006974:	b14fa0ef          	jal	80000c88 <acquire>

  struct shm_segment *seg = &shmtab.segments[shmid];
  if (seg->valid) {
    80006978:	00299793          	slli	a5,s3,0x2
    8000697c:	97ce                	add	a5,a5,s3
    8000697e:	078e                	slli	a5,a5,0x3
    80006980:	00023717          	auipc	a4,0x23
    80006984:	6a070713          	addi	a4,a4,1696 # 8002a020 <shmtab>
    80006988:	97ba                	add	a5,a5,a4
    8000698a:	47bc                	lw	a5,72(a5)
    8000698c:	cb99                	beqz	a5,800069a2 <kshmdt+0xb0>
    seg->refcount--;
    8000698e:	00299793          	slli	a5,s3,0x2
    80006992:	97ce                	add	a5,a5,s3
    80006994:	078e                	slli	a5,a5,0x3
    80006996:	973e                	add	a4,a4,a5
    80006998:	573c                	lw	a5,104(a4)
    8000699a:	37fd                	addiw	a5,a5,-1
    8000699c:	d73c                	sw	a5,104(a4)
    if (seg->refcount <= 0) {
    8000699e:	02f05063          	blez	a5,800069be <kshmdt+0xcc>
      if (frame)
        kfree(frame);
    }
  }

  release(&shmtab.lock);
    800069a2:	00023517          	auipc	a0,0x23
    800069a6:	67e50513          	addi	a0,a0,1662 # 8002a020 <shmtab>
    800069aa:	baafa0ef          	jal	80000d54 <release>
  return 0;
    800069ae:	4501                	li	a0,0
    800069b0:	64e2                	ld	s1,24(sp)
    800069b2:	69a2                	ld	s3,8(sp)
}
    800069b4:	70a2                	ld	ra,40(sp)
    800069b6:	7402                	ld	s0,32(sp)
    800069b8:	6942                	ld	s2,16(sp)
    800069ba:	6145                	addi	sp,sp,48
    800069bc:	8082                	ret
      void *frame = seg->frame;
    800069be:	00023697          	auipc	a3,0x23
    800069c2:	66268693          	addi	a3,a3,1634 # 8002a020 <shmtab>
    800069c6:	00299713          	slli	a4,s3,0x2
    800069ca:	013707b3          	add	a5,a4,s3
    800069ce:	078e                	slli	a5,a5,0x3
    800069d0:	97b6                	add	a5,a5,a3
    800069d2:	73a8                	ld	a0,96(a5)
      seg->valid = 0;
    800069d4:	0407a423          	sw	zero,72(a5)
      seg->key = 0;
    800069d8:	0407a623          	sw	zero,76(a5)
      seg->shmid = shmid;
    800069dc:	0537a823          	sw	s3,80(a5)
      seg->size = 0;
    800069e0:	0407bc23          	sd	zero,88(a5)
      seg->frame = 0;
    800069e4:	0607b023          	sd	zero,96(a5)
      seg->refcount = 0;
    800069e8:	0607a423          	sw	zero,104(a5)
      if (frame)
    800069ec:	d95d                	beqz	a0,800069a2 <kshmdt+0xb0>
        kfree(frame);
    800069ee:	89afa0ef          	jal	80000a88 <kfree>
    800069f2:	bf45                	j	800069a2 <kshmdt+0xb0>
    return -1; // Must be page aligned
    800069f4:	557d                	li	a0,-1
}
    800069f6:	8082                	ret
    return -1; // Out of shared memory address range
    800069f8:	557d                	li	a0,-1
    800069fa:	bf6d                	j	800069b4 <kshmdt+0xc2>
    return -1;
    800069fc:	557d                	li	a0,-1
    800069fe:	bf5d                	j	800069b4 <kshmdt+0xc2>
    return -1;
    80006a00:	557d                	li	a0,-1
    80006a02:	64e2                	ld	s1,24(sp)
    80006a04:	69a2                	ld	s3,8(sp)
    80006a06:	b77d                	j	800069b4 <kshmdt+0xc2>

0000000080006a08 <kshm_exit>:

void
kshm_exit(struct proc *p)
{
  if (p == 0)
    80006a08:	c175                	beqz	a0,80006aec <kshm_exit+0xe4>
{
    80006a0a:	715d                	addi	sp,sp,-80
    80006a0c:	e486                	sd	ra,72(sp)
    80006a0e:	e0a2                	sd	s0,64(sp)
    80006a10:	fc26                	sd	s1,56(sp)
    80006a12:	f84a                	sd	s2,48(sp)
    80006a14:	f44e                	sd	s3,40(sp)
    80006a16:	f052                	sd	s4,32(sp)
    80006a18:	ec56                	sd	s5,24(sp)
    80006a1a:	e85a                	sd	s6,16(sp)
    80006a1c:	e45e                	sd	s7,8(sp)
    80006a1e:	0880                	addi	s0,sp,80
    80006a20:	892a                	mv	s2,a0
    80006a22:	19850493          	addi	s1,a0,408
    80006a26:	1d850a93          	addi	s5,a0,472
      if (p->pagetable) {
        uvmunmap(p->pagetable, va, 1, 0);
        sfence_vma();
      }

      p->shm[i].shmid = -1;
    80006a2a:	5bfd                	li	s7,-1
      p->shm[i].va = 0;

      if (shmid >= 0 && shmid < NSHM) {
    80006a2c:	4b3d                	li	s6,15
    80006a2e:	a811                	j	80006a42 <kshm_exit+0x3a>
      p->shm[i].shmid = -1;
    80006a30:	0179a023          	sw	s7,0(s3)
      p->shm[i].va = 0;
    80006a34:	0009b423          	sd	zero,8(s3)
      if (shmid >= 0 && shmid < NSHM) {
    80006a38:	034b7463          	bgeu	s6,s4,80006a60 <kshm_exit+0x58>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006a3c:	04c1                	addi	s1,s1,16
    80006a3e:	09548c63          	beq	s1,s5,80006ad6 <kshm_exit+0xce>
    if (p->shm[i].va != 0) {
    80006a42:	89a6                	mv	s3,s1
    80006a44:	648c                	ld	a1,8(s1)
    80006a46:	d9fd                	beqz	a1,80006a3c <kshm_exit+0x34>
      int shmid = p->shm[i].shmid;
    80006a48:	0004aa03          	lw	s4,0(s1)
      if (p->pagetable) {
    80006a4c:	08093503          	ld	a0,128(s2)
    80006a50:	d165                	beqz	a0,80006a30 <kshm_exit+0x28>
        uvmunmap(p->pagetable, va, 1, 0);
    80006a52:	4681                	li	a3,0
    80006a54:	4605                	li	a2,1
    80006a56:	89ffa0ef          	jal	800012f4 <uvmunmap>
    80006a5a:	12000073          	sfence.vma
}
    80006a5e:	bfc9                	j	80006a30 <kshm_exit+0x28>
        acquire(&shmtab.lock);
    80006a60:	00023517          	auipc	a0,0x23
    80006a64:	5c050513          	addi	a0,a0,1472 # 8002a020 <shmtab>
    80006a68:	a20fa0ef          	jal	80000c88 <acquire>
        struct shm_segment *seg = &shmtab.segments[shmid];
        if (seg->valid) {
    80006a6c:	002a1793          	slli	a5,s4,0x2
    80006a70:	97d2                	add	a5,a5,s4
    80006a72:	078e                	slli	a5,a5,0x3
    80006a74:	00023717          	auipc	a4,0x23
    80006a78:	5ac70713          	addi	a4,a4,1452 # 8002a020 <shmtab>
    80006a7c:	97ba                	add	a5,a5,a4
    80006a7e:	47bc                	lw	a5,72(a5)
    80006a80:	cb99                	beqz	a5,80006a96 <kshm_exit+0x8e>
          seg->refcount--;
    80006a82:	002a1793          	slli	a5,s4,0x2
    80006a86:	97d2                	add	a5,a5,s4
    80006a88:	078e                	slli	a5,a5,0x3
    80006a8a:	973e                	add	a4,a4,a5
    80006a8c:	573c                	lw	a5,104(a4)
    80006a8e:	37fd                	addiw	a5,a5,-1
    80006a90:	d73c                	sw	a5,104(a4)
          if (seg->refcount <= 0) {
    80006a92:	00f05963          	blez	a5,80006aa4 <kshm_exit+0x9c>
            seg->refcount = 0;
            if (frame)
              kfree(frame);
          }
        }
        release(&shmtab.lock);
    80006a96:	00023517          	auipc	a0,0x23
    80006a9a:	58a50513          	addi	a0,a0,1418 # 8002a020 <shmtab>
    80006a9e:	ab6fa0ef          	jal	80000d54 <release>
    80006aa2:	bf69                	j	80006a3c <kshm_exit+0x34>
            void *frame = seg->frame;
    80006aa4:	00023697          	auipc	a3,0x23
    80006aa8:	57c68693          	addi	a3,a3,1404 # 8002a020 <shmtab>
    80006aac:	002a1713          	slli	a4,s4,0x2
    80006ab0:	014707b3          	add	a5,a4,s4
    80006ab4:	078e                	slli	a5,a5,0x3
    80006ab6:	97b6                	add	a5,a5,a3
    80006ab8:	73a8                	ld	a0,96(a5)
            seg->valid = 0;
    80006aba:	0407a423          	sw	zero,72(a5)
            seg->key = 0;
    80006abe:	0407a623          	sw	zero,76(a5)
            seg->size = 0;
    80006ac2:	0407bc23          	sd	zero,88(a5)
            seg->frame = 0;
    80006ac6:	0607b023          	sd	zero,96(a5)
            seg->refcount = 0;
    80006aca:	0607a423          	sw	zero,104(a5)
            if (frame)
    80006ace:	d561                	beqz	a0,80006a96 <kshm_exit+0x8e>
              kfree(frame);
    80006ad0:	fb9f90ef          	jal	80000a88 <kfree>
    80006ad4:	b7c9                	j	80006a96 <kshm_exit+0x8e>
      }
    }
  }
}
    80006ad6:	60a6                	ld	ra,72(sp)
    80006ad8:	6406                	ld	s0,64(sp)
    80006ada:	74e2                	ld	s1,56(sp)
    80006adc:	7942                	ld	s2,48(sp)
    80006ade:	79a2                	ld	s3,40(sp)
    80006ae0:	7a02                	ld	s4,32(sp)
    80006ae2:	6ae2                	ld	s5,24(sp)
    80006ae4:	6b42                	ld	s6,16(sp)
    80006ae6:	6ba2                	ld	s7,8(sp)
    80006ae8:	6161                	addi	sp,sp,80
    80006aea:	8082                	ret
    80006aec:	8082                	ret

0000000080006aee <klog_init>:

extern volatile int panicking;

void
klog_init(void)
{
    80006aee:	1141                	addi	sp,sp,-16
    80006af0:	e406                	sd	ra,8(sp)
    80006af2:	e022                	sd	s0,0(sp)
    80006af4:	0800                	addi	s0,sp,16
  initlock(&klog_buf.lock, "klog");
    80006af6:	00003597          	auipc	a1,0x3
    80006afa:	c4a58593          	addi	a1,a1,-950 # 80009740 <etext+0x740>
    80006afe:	00024517          	auipc	a0,0x24
    80006b02:	03250513          	addi	a0,a0,50 # 8002ab30 <klog_buf>
    80006b06:	8c4fa0ef          	jal	80000bca <initlock>
  initlock(&klog_copy_lock, "klog_copy");
    80006b0a:	00003597          	auipc	a1,0x3
    80006b0e:	c3e58593          	addi	a1,a1,-962 # 80009748 <etext+0x748>
    80006b12:	00023517          	auipc	a0,0x23
    80006b16:	7d650513          	addi	a0,a0,2006 # 8002a2e8 <klog_copy_lock>
    80006b1a:	8b0fa0ef          	jal	80000bca <initlock>
  klog_buf.head = 0;
    80006b1e:	00025797          	auipc	a5,0x25
    80006b22:	8407ad23          	sw	zero,-1958(a5) # 8002b378 <klog_buf+0x848>
  for (int i = 0; i < KLOG_SIZE; i++)
    80006b26:	00024797          	auipc	a5,0x24
    80006b2a:	05278793          	addi	a5,a5,82 # 8002ab78 <klog_buf+0x48>
    80006b2e:	00025717          	auipc	a4,0x25
    80006b32:	84a70713          	addi	a4,a4,-1974 # 8002b378 <klog_buf+0x848>
    klog_buf.buf[i] = 0;
    80006b36:	00078023          	sb	zero,0(a5)
  for (int i = 0; i < KLOG_SIZE; i++)
    80006b3a:	0785                	addi	a5,a5,1
    80006b3c:	fee79de3          	bne	a5,a4,80006b36 <klog_init+0x48>
}
    80006b40:	60a2                	ld	ra,8(sp)
    80006b42:	6402                	ld	s0,0(sp)
    80006b44:	0141                	addi	sp,sp,16
    80006b46:	8082                	ret

0000000080006b48 <klog_putc>:

void
klog_putc(char c)
{
    80006b48:	1101                	addi	sp,sp,-32
    80006b4a:	ec06                	sd	ra,24(sp)
    80006b4c:	e822                	sd	s0,16(sp)
    80006b4e:	e426                	sd	s1,8(sp)
    80006b50:	1000                	addi	s0,sp,32
    80006b52:	84aa                	mv	s1,a0
  int need_lock = (panicking == 0);
    80006b54:	00006797          	auipc	a5,0x6
    80006b58:	2c07a783          	lw	a5,704(a5) # 8000ce14 <panicking>

  if (need_lock)
    80006b5c:	cb85                	beqz	a5,80006b8c <klog_putc+0x44>
    acquire(&klog_buf.lock);

  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006b5e:	00025697          	auipc	a3,0x25
    80006b62:	fd268693          	addi	a3,a3,-46 # 8002bb30 <snap_buf+0x6d8>
    80006b66:	8486a783          	lw	a5,-1976(a3)
    80006b6a:	7ff7f613          	andi	a2,a5,2047
    80006b6e:	00024717          	auipc	a4,0x24
    80006b72:	fc270713          	addi	a4,a4,-62 # 8002ab30 <klog_buf>
    80006b76:	9732                	add	a4,a4,a2
    80006b78:	04a70423          	sb	a0,72(a4)
  klog_buf.head++;
    80006b7c:	2785                	addiw	a5,a5,1
    80006b7e:	84f6a423          	sw	a5,-1976(a3)

  if (need_lock)
    release(&klog_buf.lock);
}
    80006b82:	60e2                	ld	ra,24(sp)
    80006b84:	6442                	ld	s0,16(sp)
    80006b86:	64a2                	ld	s1,8(sp)
    80006b88:	6105                	addi	sp,sp,32
    80006b8a:	8082                	ret
    acquire(&klog_buf.lock);
    80006b8c:	00024517          	auipc	a0,0x24
    80006b90:	fa450513          	addi	a0,a0,-92 # 8002ab30 <klog_buf>
    80006b94:	8f4fa0ef          	jal	80000c88 <acquire>
  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006b98:	00025697          	auipc	a3,0x25
    80006b9c:	f9868693          	addi	a3,a3,-104 # 8002bb30 <snap_buf+0x6d8>
    80006ba0:	8486a783          	lw	a5,-1976(a3)
    80006ba4:	7ff7f613          	andi	a2,a5,2047
    80006ba8:	00024717          	auipc	a4,0x24
    80006bac:	f8870713          	addi	a4,a4,-120 # 8002ab30 <klog_buf>
    80006bb0:	9732                	add	a4,a4,a2
    80006bb2:	04970423          	sb	s1,72(a4)
  klog_buf.head++;
    80006bb6:	2785                	addiw	a5,a5,1
    80006bb8:	84f6a423          	sw	a5,-1976(a3)
    release(&klog_buf.lock);
    80006bbc:	00024517          	auipc	a0,0x24
    80006bc0:	f7450513          	addi	a0,a0,-140 # 8002ab30 <klog_buf>
    80006bc4:	990fa0ef          	jal	80000d54 <release>
}
    80006bc8:	bf6d                	j	80006b82 <klog_putc+0x3a>

0000000080006bca <klog_read>:

int
klog_read(char *dst, int max_bytes)
{
  if (dst == 0 || max_bytes <= 0)
    80006bca:	c15d                	beqz	a0,80006c70 <klog_read+0xa6>
{
    80006bcc:	1101                	addi	sp,sp,-32
    80006bce:	ec06                	sd	ra,24(sp)
    80006bd0:	e822                	sd	s0,16(sp)
    80006bd2:	e426                	sd	s1,8(sp)
    80006bd4:	e04a                	sd	s2,0(sp)
    80006bd6:	1000                	addi	s0,sp,32
    80006bd8:	84aa                	mv	s1,a0
    80006bda:	892e                	mv	s2,a1
  if (dst == 0 || max_bytes <= 0)
    80006bdc:	08b05863          	blez	a1,80006c6c <klog_read+0xa2>
    return -1;

  acquire(&klog_buf.lock);
    80006be0:	00024517          	auipc	a0,0x24
    80006be4:	f5050513          	addi	a0,a0,-176 # 8002ab30 <klog_buf>
    80006be8:	8a0fa0ef          	jal	80000c88 <acquire>

  uint total = klog_buf.head;
    80006bec:	00024697          	auipc	a3,0x24
    80006bf0:	78c6a683          	lw	a3,1932(a3) # 8002b378 <klog_buf+0x848>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;

  if (available == 0) {
    80006bf4:	c6a5                	beqz	a3,80006c5c <klog_read+0x92>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;
    80006bf6:	87b6                	mv	a5,a3
    80006bf8:	6705                	lui	a4,0x1
    80006bfa:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80006bfe:	00d77563          	bgeu	a4,a3,80006c08 <klog_read+0x3e>
    80006c02:	6785                	lui	a5,0x1
    80006c04:	8007879b          	addiw	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    release(&klog_buf.lock);
    return 0;
  }

  uint n = (available < (uint)max_bytes) ? available : (uint)max_bytes;
    80006c08:	863e                	mv	a2,a5
    80006c0a:	2781                	sext.w	a5,a5
    80006c0c:	00f97363          	bgeu	s2,a5,80006c12 <klog_read+0x48>
    80006c10:	864a                	mv	a2,s2
    80006c12:	0006091b          	sext.w	s2,a2
  uint start = total - n;
    80006c16:	9e91                	subw	a3,a3,a2

  for (uint i = 0; i < n; i++) {
    80006c18:	1602                	slli	a2,a2,0x20
    80006c1a:	9201                	srli	a2,a2,0x20
    80006c1c:	9626                	add	a2,a2,s1
  uint start = total - n;
    80006c1e:	8726                	mv	a4,s1
    dst[i] = klog_buf.buf[(start + i) % KLOG_SIZE];
    80006c20:	00024597          	auipc	a1,0x24
    80006c24:	f1058593          	addi	a1,a1,-240 # 8002ab30 <klog_buf>
    80006c28:	9e85                	subw	a3,a3,s1
    80006c2a:	00e687bb          	addw	a5,a3,a4
    80006c2e:	7ff7f793          	andi	a5,a5,2047
    80006c32:	97ae                	add	a5,a5,a1
    80006c34:	0487c783          	lbu	a5,72(a5)
    80006c38:	00f70023          	sb	a5,0(a4)
  for (uint i = 0; i < n; i++) {
    80006c3c:	0705                	addi	a4,a4,1
    80006c3e:	fec716e3          	bne	a4,a2,80006c2a <klog_read+0x60>
  }

  release(&klog_buf.lock);
    80006c42:	00024517          	auipc	a0,0x24
    80006c46:	eee50513          	addi	a0,a0,-274 # 8002ab30 <klog_buf>
    80006c4a:	90afa0ef          	jal	80000d54 <release>
  return n;
    80006c4e:	854a                	mv	a0,s2
}
    80006c50:	60e2                	ld	ra,24(sp)
    80006c52:	6442                	ld	s0,16(sp)
    80006c54:	64a2                	ld	s1,8(sp)
    80006c56:	6902                	ld	s2,0(sp)
    80006c58:	6105                	addi	sp,sp,32
    80006c5a:	8082                	ret
    release(&klog_buf.lock);
    80006c5c:	00024517          	auipc	a0,0x24
    80006c60:	ed450513          	addi	a0,a0,-300 # 8002ab30 <klog_buf>
    80006c64:	8f0fa0ef          	jal	80000d54 <release>
    return 0;
    80006c68:	4501                	li	a0,0
    80006c6a:	b7dd                	j	80006c50 <klog_read+0x86>
    return -1;
    80006c6c:	557d                	li	a0,-1
    80006c6e:	b7cd                	j	80006c50 <klog_read+0x86>
    80006c70:	557d                	li	a0,-1
}
    80006c72:	8082                	ret

0000000080006c74 <klog_to_user>:

int
klog_to_user(uint64 ubuf, int max_bytes)
{
    80006c74:	1101                	addi	sp,sp,-32
    80006c76:	ec06                	sd	ra,24(sp)
    80006c78:	e822                	sd	s0,16(sp)
    80006c7a:	e426                	sd	s1,8(sp)
    80006c7c:	1000                	addi	s0,sp,32
  if (ubuf == 0 || ubuf >= MAXVA || max_bytes <= 0)
    80006c7e:	fff50713          	addi	a4,a0,-1
    80006c82:	57fd                	li	a5,-1
    80006c84:	83e9                	srli	a5,a5,0x1a
    80006c86:	08f77d63          	bgeu	a4,a5,80006d20 <klog_to_user+0xac>
    80006c8a:	e04a                	sd	s2,0(sp)
    80006c8c:	892a                	mv	s2,a0
    80006c8e:	84ae                	mv	s1,a1
    80006c90:	08b05763          	blez	a1,80006d1e <klog_to_user+0xaa>
    return -1;

  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;

  acquire(&klog_copy_lock);
    80006c94:	00023517          	auipc	a0,0x23
    80006c98:	65450513          	addi	a0,a0,1620 # 8002a2e8 <klog_copy_lock>
    80006c9c:	fedf90ef          	jal	80000c88 <acquire>
  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;
    80006ca0:	85a6                	mv	a1,s1
    80006ca2:	6785                	lui	a5,0x1
    80006ca4:	80078793          	addi	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    80006ca8:	0097d563          	bge	a5,s1,80006cb2 <klog_to_user+0x3e>
    80006cac:	6585                	lui	a1,0x1
    80006cae:	8005859b          	addiw	a1,a1,-2048 # 800 <_entry-0x7ffff800>
  int n = klog_read(klog_copy_buf, req);
    80006cb2:	2581                	sext.w	a1,a1
    80006cb4:	00023517          	auipc	a0,0x23
    80006cb8:	67c50513          	addi	a0,a0,1660 # 8002a330 <klog_copy_buf>
    80006cbc:	f0fff0ef          	jal	80006bca <klog_read>
    80006cc0:	84aa                	mv	s1,a0
  if (n < 0) {
    80006cc2:	02054c63          	bltz	a0,80006cfa <klog_to_user+0x86>
    release(&klog_copy_lock);
    return -1;
  }

  if (n > 0) {
    80006cc6:	00a05d63          	blez	a0,80006ce0 <klog_to_user+0x6c>
    if (either_copyout(1, ubuf, klog_copy_buf, n) < 0) {
    80006cca:	86aa                	mv	a3,a0
    80006ccc:	00023617          	auipc	a2,0x23
    80006cd0:	66460613          	addi	a2,a2,1636 # 8002a330 <klog_copy_buf>
    80006cd4:	85ca                	mv	a1,s2
    80006cd6:	4505                	li	a0,1
    80006cd8:	f50fb0ef          	jal	80002428 <either_copyout>
    80006cdc:	02054863          	bltz	a0,80006d0c <klog_to_user+0x98>
      release(&klog_copy_lock);
      return -1;
    }
  }

  release(&klog_copy_lock);
    80006ce0:	00023517          	auipc	a0,0x23
    80006ce4:	60850513          	addi	a0,a0,1544 # 8002a2e8 <klog_copy_lock>
    80006ce8:	86cfa0ef          	jal	80000d54 <release>
  return n;
    80006cec:	6902                	ld	s2,0(sp)
}
    80006cee:	8526                	mv	a0,s1
    80006cf0:	60e2                	ld	ra,24(sp)
    80006cf2:	6442                	ld	s0,16(sp)
    80006cf4:	64a2                	ld	s1,8(sp)
    80006cf6:	6105                	addi	sp,sp,32
    80006cf8:	8082                	ret
    release(&klog_copy_lock);
    80006cfa:	00023517          	auipc	a0,0x23
    80006cfe:	5ee50513          	addi	a0,a0,1518 # 8002a2e8 <klog_copy_lock>
    80006d02:	852fa0ef          	jal	80000d54 <release>
    return -1;
    80006d06:	54fd                	li	s1,-1
    80006d08:	6902                	ld	s2,0(sp)
    80006d0a:	b7d5                	j	80006cee <klog_to_user+0x7a>
      release(&klog_copy_lock);
    80006d0c:	00023517          	auipc	a0,0x23
    80006d10:	5dc50513          	addi	a0,a0,1500 # 8002a2e8 <klog_copy_lock>
    80006d14:	840fa0ef          	jal	80000d54 <release>
      return -1;
    80006d18:	54fd                	li	s1,-1
    80006d1a:	6902                	ld	s2,0(sp)
    80006d1c:	bfc9                	j	80006cee <klog_to_user+0x7a>
    80006d1e:	6902                	ld	s2,0(sp)
    return -1;
    80006d20:	54fd                	li	s1,-1
    80006d22:	b7f1                	j	80006cee <klog_to_user+0x7a>

0000000080006d24 <epoch_to_rtc>:
}

// Convert Unix epoch seconds (since 1970-01-01 00:00:00 UTC) into struct rtc_time.
void
epoch_to_rtc(uint64 epoch_sec, struct rtc_time *t)
{
    80006d24:	1141                	addi	sp,sp,-16
    80006d26:	e406                	sd	ra,8(sp)
    80006d28:	e022                	sd	s0,0(sp)
    80006d2a:	0800                	addi	s0,sp,16
  uint64 total_minutes = epoch_sec / 60ULL;
    80006d2c:	88889737          	lui	a4,0x88889
    80006d30:	88970713          	addi	a4,a4,-1911 # ffffffff88888889 <end+0xffffffff08853431>
    80006d34:	02071793          	slli	a5,a4,0x20
    80006d38:	97ba                	add	a5,a5,a4
    80006d3a:	02f53733          	mulhu	a4,a0,a5
    80006d3e:	8315                	srli	a4,a4,0x5
  t->second = (int)(epoch_sec % 60ULL);
    80006d40:	00471693          	slli	a3,a4,0x4
    80006d44:	8e99                	sub	a3,a3,a4
    80006d46:	068a                	slli	a3,a3,0x2
    80006d48:	8d15                	sub	a0,a0,a3
    80006d4a:	c9c8                	sw	a0,20(a1)

  uint64 total_hours = total_minutes / 60ULL;
    80006d4c:	02f737b3          	mulhu	a5,a4,a5
    80006d50:	8395                	srli	a5,a5,0x5
  t->minute = (int)(total_minutes % 60ULL);
    80006d52:	00479693          	slli	a3,a5,0x4
    80006d56:	8e9d                	sub	a3,a3,a5
    80006d58:	068a                	slli	a3,a3,0x2
    80006d5a:	8f15                	sub	a4,a4,a3
    80006d5c:	c998                	sw	a4,16(a1)

  uint64 days = total_hours / 24ULL;
    80006d5e:	aaaab737          	lui	a4,0xaaaab
    80006d62:	aab70713          	addi	a4,a4,-1365 # ffffffffaaaaaaab <end+0xffffffff2aa75653>
    80006d66:	02071693          	slli	a3,a4,0x20
    80006d6a:	96ba                	add	a3,a3,a4
    80006d6c:	02d7b6b3          	mulhu	a3,a5,a3
    80006d70:	8291                	srli	a3,a3,0x4
  t->hour = (int)(total_hours % 24ULL);
    80006d72:	00169713          	slli	a4,a3,0x1
    80006d76:	9736                	add	a4,a4,a3
    80006d78:	070e                	slli	a4,a4,0x3
    80006d7a:	8f99                	sub	a5,a5,a4
    80006d7c:	c5dc                	sw	a5,12(a1)

  int year = 1970;
    80006d7e:	7b200713          	li	a4,1970
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006d82:	51eb8837          	lui	a6,0x51eb8
    80006d86:	51f80813          	addi	a6,a6,1311 # 51eb851f <_entry-0x2e147ae1>
    80006d8a:	19000893          	li	a7,400
    80006d8e:	06400e13          	li	t3,100
    80006d92:	4305                	li	t1,1
    80006d94:	a01d                	j	80006dba <epoch_to_rtc+0x96>
    80006d96:	030707b3          	mul	a5,a4,a6
    80006d9a:	979d                	srai	a5,a5,0x27
    80006d9c:	41f7561b          	sraiw	a2,a4,0x1f
    80006da0:	9f91                	subw	a5,a5,a2
    80006da2:	02f887bb          	mulw	a5,a7,a5
    80006da6:	40f707bb          	subw	a5,a4,a5
    80006daa:	0017b793          	seqz	a5,a5
  for (;;) {
    uint64 ydays = is_leap_year(year) ? 366ULL : 365ULL;
    80006dae:	16d7879b          	addiw	a5,a5,365
    if (days < ydays)
    80006db2:	02f6e463          	bltu	a3,a5,80006dda <epoch_to_rtc+0xb6>
      break;
    days -= ydays;
    80006db6:	8e9d                	sub	a3,a3,a5
    year++;
    80006db8:	2705                	addiw	a4,a4,1
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006dba:	00377513          	andi	a0,a4,3
    80006dbe:	fd61                	bnez	a0,80006d96 <epoch_to_rtc+0x72>
    80006dc0:	03070633          	mul	a2,a4,a6
    80006dc4:	9615                	srai	a2,a2,0x25
    80006dc6:	41f7579b          	sraiw	a5,a4,0x1f
    80006dca:	9e1d                	subw	a2,a2,a5
    80006dcc:	02ce063b          	mulw	a2,t3,a2
    80006dd0:	40c7063b          	subw	a2,a4,a2
    80006dd4:	879a                	mv	a5,t1
    80006dd6:	fe61                	bnez	a2,80006dae <epoch_to_rtc+0x8a>
    80006dd8:	bf7d                	j	80006d96 <epoch_to_rtc+0x72>
  }
  t->year = year;
    80006dda:	c198                	sw	a4,0(a1)
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006ddc:	51eb87b7          	lui	a5,0x51eb8
    80006de0:	51f78793          	addi	a5,a5,1311 # 51eb851f <_entry-0x2e147ae1>
    80006de4:	02f707b3          	mul	a5,a4,a5
    80006de8:	4257d613          	srai	a2,a5,0x25
    80006dec:	41f7581b          	sraiw	a6,a4,0x1f
    80006df0:	4106063b          	subw	a2,a2,a6
    80006df4:	06400e13          	li	t3,100
    80006df8:	02ce0e3b          	mulw	t3,t3,a2
    80006dfc:	41c70e3b          	subw	t3,a4,t3
    80006e00:	979d                	srai	a5,a5,0x27
    80006e02:	410787bb          	subw	a5,a5,a6
    80006e06:	19000613          	li	a2,400
    80006e0a:	02f607bb          	mulw	a5,a2,a5
    80006e0e:	9f1d                	subw	a4,a4,a5
    80006e10:	00003617          	auipc	a2,0x3
    80006e14:	b1060613          	addi	a2,a2,-1264 # 80009920 <mdays.1>

  int mon = 0;
    80006e18:	4781                	li	a5,0
  if (month_idx == 1 && is_leap_year(year))
    80006e1a:	4885                	li	a7,1
  while (mon < 11) {
    80006e1c:	432d                	li	t1,11
    80006e1e:	a821                	j	80006e36 <epoch_to_rtc+0x112>
  if (month_idx == 1 && is_leap_year(year))
    80006e20:	c305                	beqz	a4,80006e40 <epoch_to_rtc+0x11c>
    uint64 md = (uint64)month_days(year, mon);
    80006e22:	00062803          	lw	a6,0(a2)
    if (days < md)
    80006e26:	0306e463          	bltu	a3,a6,80006e4e <epoch_to_rtc+0x12a>
      break;
    days -= md;
    80006e2a:	410686b3          	sub	a3,a3,a6
    mon++;
    80006e2e:	2785                	addiw	a5,a5,1
  while (mon < 11) {
    80006e30:	00678f63          	beq	a5,t1,80006e4e <epoch_to_rtc+0x12a>
    80006e34:	0611                	addi	a2,a2,4
  if (month_idx == 1 && is_leap_year(year))
    80006e36:	ff1796e3          	bne	a5,a7,80006e22 <epoch_to_rtc+0xfe>
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006e3a:	f17d                	bnez	a0,80006e20 <epoch_to_rtc+0xfc>
    80006e3c:	fe0e02e3          	beqz	t3,80006e20 <epoch_to_rtc+0xfc>
    if (days < md)
    80006e40:	4871                	li	a6,28
    80006e42:	00d87663          	bgeu	a6,a3,80006e4e <epoch_to_rtc+0x12a>
    days -= md;
    80006e46:	168d                	addi	a3,a3,-29
    mon++;
    80006e48:	2785                	addiw	a5,a5,1
  while (mon < 11) {
    80006e4a:	0611                	addi	a2,a2,4
    80006e4c:	b7ed                	j	80006e36 <epoch_to_rtc+0x112>
  }
  t->month = mon + 1;
    80006e4e:	2785                	addiw	a5,a5,1
    80006e50:	c1dc                	sw	a5,4(a1)
  t->day = (int)days + 1;
    80006e52:	2685                	addiw	a3,a3,1
    80006e54:	c594                	sw	a3,8(a1)
}
    80006e56:	60a2                	ld	ra,8(sp)
    80006e58:	6402                	ld	s0,0(sp)
    80006e5a:	0141                	addi	sp,sp,16
    80006e5c:	8082                	ret

0000000080006e5e <rtc_init>:
  }
}

void
rtc_init(void)
{
    80006e5e:	715d                	addi	sp,sp,-80
    80006e60:	e486                	sd	ra,72(sp)
    80006e62:	e0a2                	sd	s0,64(sp)
    80006e64:	fc26                	sd	s1,56(sp)
    80006e66:	f84a                	sd	s2,48(sp)
    80006e68:	f44e                	sd	s3,40(sp)
    80006e6a:	0880                	addi	s0,sp,80
  initlock(&rtc_lock, "rtc");
    80006e6c:	00003597          	auipc	a1,0x3
    80006e70:	8ec58593          	addi	a1,a1,-1812 # 80009758 <etext+0x758>
    80006e74:	00024517          	auipc	a0,0x24
    80006e78:	50c50513          	addi	a0,a0,1292 # 8002b380 <rtc_lock>
    80006e7c:	d4ff90ef          	jal	80000bca <initlock>
  for (int i = 0; i < (int)(sizeof(vectors) / sizeof(vectors[0])); i++) {
    80006e80:	00003497          	auipc	s1,0x3
    80006e84:	ad048493          	addi	s1,s1,-1328 # 80009950 <vectors.0>
    80006e88:	00003997          	auipc	s3,0x3
    80006e8c:	c2898993          	addi	s3,s3,-984 # 80009ab0 <vectors.0+0x160>
    epoch_to_rtc(vectors[i].epoch, &out);
    80006e90:	fb840913          	addi	s2,s0,-72
    80006e94:	85ca                	mv	a1,s2
    80006e96:	6088                	ld	a0,0(s1)
    80006e98:	e8dff0ef          	jal	80006d24 <epoch_to_rtc>
    if (out.year != vectors[i].year || out.month != vectors[i].month ||
    80006e9c:	fb842703          	lw	a4,-72(s0)
    80006ea0:	449c                	lw	a5,8(s1)
    80006ea2:	04f71663          	bne	a4,a5,80006eee <rtc_init+0x90>
    80006ea6:	fbc42703          	lw	a4,-68(s0)
    80006eaa:	44dc                	lw	a5,12(s1)
    80006eac:	04f71163          	bne	a4,a5,80006eee <rtc_init+0x90>
    80006eb0:	fc042703          	lw	a4,-64(s0)
    80006eb4:	489c                	lw	a5,16(s1)
    80006eb6:	02f71c63          	bne	a4,a5,80006eee <rtc_init+0x90>
        out.day != vectors[i].day || out.hour != vectors[i].hour ||
    80006eba:	fc442703          	lw	a4,-60(s0)
    80006ebe:	48dc                	lw	a5,20(s1)
    80006ec0:	02f71763          	bne	a4,a5,80006eee <rtc_init+0x90>
    80006ec4:	fc842703          	lw	a4,-56(s0)
    80006ec8:	4c9c                	lw	a5,24(s1)
    80006eca:	02f71263          	bne	a4,a5,80006eee <rtc_init+0x90>
        out.minute != vectors[i].minute || out.second != vectors[i].second) {
    80006ece:	fcc42703          	lw	a4,-52(s0)
    80006ed2:	4cdc                	lw	a5,28(s1)
    80006ed4:	00f71d63          	bne	a4,a5,80006eee <rtc_init+0x90>
  for (int i = 0; i < (int)(sizeof(vectors) / sizeof(vectors[0])); i++) {
    80006ed8:	02048493          	addi	s1,s1,32
    80006edc:	fb349ce3          	bne	s1,s3,80006e94 <rtc_init+0x36>
  rtc_verify_calendar_vectors();
}
    80006ee0:	60a6                	ld	ra,72(sp)
    80006ee2:	6406                	ld	s0,64(sp)
    80006ee4:	74e2                	ld	s1,56(sp)
    80006ee6:	7942                	ld	s2,48(sp)
    80006ee8:	79a2                	ld	s3,40(sp)
    80006eea:	6161                	addi	sp,sp,80
    80006eec:	8082                	ret
      panic("rtc_verify_calendar_vectors");
    80006eee:	00003517          	auipc	a0,0x3
    80006ef2:	87250513          	addi	a0,a0,-1934 # 80009760 <etext+0x760>
    80006ef6:	961f90ef          	jal	80000856 <panic>

0000000080006efa <rtc_get_time>:

int
rtc_get_time(struct rtc_time *t)
{
  if (t == 0)
    80006efa:	cd3d                	beqz	a0,80006f78 <rtc_get_time+0x7e>
{
    80006efc:	7179                	addi	sp,sp,-48
    80006efe:	f406                	sd	ra,40(sp)
    80006f00:	f022                	sd	s0,32(sp)
    80006f02:	ec26                	sd	s1,24(sp)
    80006f04:	e84a                	sd	s2,16(sp)
    80006f06:	e44e                	sd	s3,8(sp)
    80006f08:	1800                	addi	s0,sp,48
    80006f0a:	892a                	mv	s2,a0
    return -1;

  acquire(&rtc_lock);
    80006f0c:	00024517          	auipc	a0,0x24
    80006f10:	47450513          	addi	a0,a0,1140 # 8002b380 <rtc_lock>
    80006f14:	d75f90ef          	jal	80000c88 <acquire>

  volatile uint32 *base = (volatile uint32 *)RTC_MMIO_BASE;
  // Reading RTC_TIME_LOW (0x00) latches upper 32 bits into RTC_TIME_HIGH (0x04).
  uint32 low = base[0];
    80006f18:	001017b7          	lui	a5,0x101
    80006f1c:	439c                	lw	a5,0(a5)
    80006f1e:	0007899b          	sext.w	s3,a5
  __sync_synchronize();
    80006f22:	0330000f          	fence	rw,rw
  uint32 high = base[1];
    80006f26:	001017b7          	lui	a5,0x101
    80006f2a:	43c4                	lw	s1,4(a5)
    80006f2c:	2481                	sext.w	s1,s1

  release(&rtc_lock);
    80006f2e:	00024517          	auipc	a0,0x24
    80006f32:	45250513          	addi	a0,a0,1106 # 8002b380 <rtc_lock>
    80006f36:	e1ff90ef          	jal	80000d54 <release>

  uint64 time_ns = ((uint64)high << 32) | (uint64)low;
    80006f3a:	1482                	slli	s1,s1,0x20
    80006f3c:	02099793          	slli	a5,s3,0x20
    80006f40:	9381                	srli	a5,a5,0x20
    80006f42:	8cdd                	or	s1,s1,a5
  uint64 epoch_sec = time_ns / 1000000000ULL;
    80006f44:	80a5                	srli	s1,s1,0x9
    80006f46:	0225c7b7          	lui	a5,0x225c
    80006f4a:	17d78793          	addi	a5,a5,381 # 225c17d <_entry-0x7dda3e83>
    80006f4e:	07c2                	slli	a5,a5,0x10
    80006f50:	4db78793          	addi	a5,a5,1243
    80006f54:	07b6                	slli	a5,a5,0xd
    80006f56:	a5378793          	addi	a5,a5,-1453
    80006f5a:	02f4b4b3          	mulhu	s1,s1,a5

  epoch_to_rtc(epoch_sec, t);
    80006f5e:	85ca                	mv	a1,s2
    80006f60:	00b4d513          	srli	a0,s1,0xb
    80006f64:	dc1ff0ef          	jal	80006d24 <epoch_to_rtc>
  return 0;
    80006f68:	4501                	li	a0,0
}
    80006f6a:	70a2                	ld	ra,40(sp)
    80006f6c:	7402                	ld	s0,32(sp)
    80006f6e:	64e2                	ld	s1,24(sp)
    80006f70:	6942                	ld	s2,16(sp)
    80006f72:	69a2                	ld	s3,8(sp)
    80006f74:	6145                	addi	sp,sp,48
    80006f76:	8082                	ret
    return -1;
    80006f78:	557d                	li	a0,-1
}
    80006f7a:	8082                	ret

0000000080006f7c <lockstat_register_common>:
  pop_off();
}

static int
lockstat_register_common(void *ptr, int type)
{
    80006f7c:	7179                	addi	sp,sp,-48
    80006f7e:	f406                	sd	ra,40(sp)
    80006f80:	f022                	sd	s0,32(sp)
    80006f82:	ec26                	sd	s1,24(sp)
    80006f84:	e84a                	sd	s2,16(sp)
    80006f86:	e44e                	sd	s3,8(sp)
    80006f88:	1800                	addi	s0,sp,48
    80006f8a:	892a                	mv	s2,a0
    80006f8c:	89ae                	mv	s3,a1
  push_off();
    80006f8e:	cc1f90ef          	jal	80000c4e <push_off>
  while (__atomic_exchange_n(&reg_flag, 1, __ATOMIC_ACQUIRE) != 0)
    80006f92:	00006717          	auipc	a4,0x6
    80006f96:	eaa70713          	addi	a4,a4,-342 # 8000ce3c <reg_flag>
    80006f9a:	4685                	li	a3,1
    80006f9c:	87b6                	mv	a5,a3
    80006f9e:	0cf727af          	amoswap.w.aq	a5,a5,(a4)
    80006fa2:	2781                	sext.w	a5,a5
    80006fa4:	ffe5                	bnez	a5,80006f9c <lockstat_register_common+0x20>
    80006fa6:	0002c617          	auipc	a2,0x2c
    80006faa:	4b260613          	addi	a2,a2,1202 # 80033458 <lock_registry>
    80006fae:	87b2                	mv	a5,a2
  int slot = -1;

  reg_acquire();

  // Reuse existing slot if this lock address is already registered with same type.
  for (int i = 0; i < MAX_LOCK_STATS; i++) {
    80006fb0:	4481                	li	s1,0
    80006fb2:	20000693          	li	a3,512
    80006fb6:	a029                	j	80006fc0 <lockstat_register_common+0x44>
    80006fb8:	2485                	addiw	s1,s1,1
    80006fba:	07c1                	addi	a5,a5,16
    80006fbc:	00d48b63          	beq	s1,a3,80006fd2 <lockstat_register_common+0x56>
    if (lock_registry[i].active && lock_registry[i].ptr == ptr &&
    80006fc0:	4398                	lw	a4,0(a5)
    80006fc2:	db7d                	beqz	a4,80006fb8 <lockstat_register_common+0x3c>
    80006fc4:	6798                	ld	a4,8(a5)
    80006fc6:	ff2719e3          	bne	a4,s2,80006fb8 <lockstat_register_common+0x3c>
    80006fca:	43d8                	lw	a4,4(a5)
    80006fcc:	ff3716e3          	bne	a4,s3,80006fb8 <lockstat_register_common+0x3c>
    80006fd0:	a80d                	j	80007002 <lockstat_register_common+0x86>
      slot = i;
      goto done;
    }
  }

  for (int i = 0; i < MAX_LOCK_STATS; i++) {
    80006fd2:	4481                	li	s1,0
    80006fd4:	20000713          	li	a4,512
    if (!lock_registry[i].active) {
    80006fd8:	421c                	lw	a5,0(a2)
    80006fda:	c799                	beqz	a5,80006fe8 <lockstat_register_common+0x6c>
  for (int i = 0; i < MAX_LOCK_STATS; i++) {
    80006fdc:	2485                	addiw	s1,s1,1
    80006fde:	0641                	addi	a2,a2,16
    80006fe0:	fee49ce3          	bne	s1,a4,80006fd8 <lockstat_register_common+0x5c>
  int slot = -1;
    80006fe4:	54fd                	li	s1,-1
    80006fe6:	a831                	j	80007002 <lockstat_register_common+0x86>
      lock_registry[i].active = 1;
    80006fe8:	00449713          	slli	a4,s1,0x4
    80006fec:	0002c797          	auipc	a5,0x2c
    80006ff0:	46c78793          	addi	a5,a5,1132 # 80033458 <lock_registry>
    80006ff4:	97ba                	add	a5,a5,a4
    80006ff6:	4705                	li	a4,1
    80006ff8:	c398                	sw	a4,0(a5)
      lock_registry[i].type = type;
    80006ffa:	0137a223          	sw	s3,4(a5)
      lock_registry[i].ptr = ptr;
    80006ffe:	0127b423          	sd	s2,8(a5)
  __atomic_store_n(&reg_flag, 0, __ATOMIC_RELEASE);
    80007002:	00006797          	auipc	a5,0x6
    80007006:	e3a78793          	addi	a5,a5,-454 # 8000ce3c <reg_flag>
    8000700a:	0310000f          	fence	rw,w
    8000700e:	0007a023          	sw	zero,0(a5)
  pop_off();
    80007012:	cfbf90ef          	jal	80000d0c <pop_off>
  }

done:
  reg_release();
  return slot;
}
    80007016:	8526                	mv	a0,s1
    80007018:	70a2                	ld	ra,40(sp)
    8000701a:	7402                	ld	s0,32(sp)
    8000701c:	64e2                	ld	s1,24(sp)
    8000701e:	6942                	ld	s2,16(sp)
    80007020:	69a2                	ld	s3,8(sp)
    80007022:	6145                	addi	sp,sp,48
    80007024:	8082                	ret

0000000080007026 <lockstat_register_spin>:

void
lockstat_register_spin(struct spinlock *lk)
{
    80007026:	1101                	addi	sp,sp,-32
    80007028:	ec06                	sd	ra,24(sp)
    8000702a:	e822                	sd	s0,16(sp)
    8000702c:	e426                	sd	s1,8(sp)
    8000702e:	1000                	addi	s0,sp,32
    80007030:	84aa                	mv	s1,a0
  lk->reg_id = lockstat_register_common((void *)lk, LOCK_TYPE_SPIN);
    80007032:	4581                	li	a1,0
    80007034:	f49ff0ef          	jal	80006f7c <lockstat_register_common>
    80007038:	c0a8                	sw	a0,64(s1)
}
    8000703a:	60e2                	ld	ra,24(sp)
    8000703c:	6442                	ld	s0,16(sp)
    8000703e:	64a2                	ld	s1,8(sp)
    80007040:	6105                	addi	sp,sp,32
    80007042:	8082                	ret

0000000080007044 <lockstat_register_sleep>:

void
lockstat_register_sleep(struct sleeplock *lk)
{
    80007044:	1101                	addi	sp,sp,-32
    80007046:	ec06                	sd	ra,24(sp)
    80007048:	e822                	sd	s0,16(sp)
    8000704a:	e426                	sd	s1,8(sp)
    8000704c:	1000                	addi	s0,sp,32
    8000704e:	84aa                	mv	s1,a0
  lk->reg_id = lockstat_register_common((void *)lk, LOCK_TYPE_SLEEP);
    80007050:	4585                	li	a1,1
    80007052:	f2bff0ef          	jal	80006f7c <lockstat_register_common>
    80007056:	08a4a423          	sw	a0,136(s1)
}
    8000705a:	60e2                	ld	ra,24(sp)
    8000705c:	6442                	ld	s0,16(sp)
    8000705e:	64a2                	ld	s1,8(sp)
    80007060:	6105                	addi	sp,sp,32
    80007062:	8082                	ret

0000000080007064 <lockstat_unregister>:

void
lockstat_unregister(void *ptr, int type, int reg_id)
{
    80007064:	7179                	addi	sp,sp,-48
    80007066:	f406                	sd	ra,40(sp)
    80007068:	f022                	sd	s0,32(sp)
    8000706a:	ec26                	sd	s1,24(sp)
    8000706c:	e84a                	sd	s2,16(sp)
    8000706e:	e44e                	sd	s3,8(sp)
    80007070:	1800                	addi	s0,sp,48
    80007072:	84aa                	mv	s1,a0
    80007074:	892e                	mv	s2,a1
    80007076:	89b2                	mv	s3,a2
  push_off();
    80007078:	bd7f90ef          	jal	80000c4e <push_off>
  while (__atomic_exchange_n(&reg_flag, 1, __ATOMIC_ACQUIRE) != 0)
    8000707c:	00006717          	auipc	a4,0x6
    80007080:	dc070713          	addi	a4,a4,-576 # 8000ce3c <reg_flag>
    80007084:	4685                	li	a3,1
    80007086:	87b6                	mv	a5,a3
    80007088:	0cf727af          	amoswap.w.aq	a5,a5,(a4)
    8000708c:	2781                	sext.w	a5,a5
    8000708e:	ffe5                	bnez	a5,80007086 <lockstat_unregister+0x22>
  reg_acquire();
  if (reg_id >= 0 && reg_id < MAX_LOCK_STATS &&
    80007090:	1ff00793          	li	a5,511
    80007094:	0137eb63          	bltu	a5,s3,800070aa <lockstat_unregister+0x46>
      lock_registry[reg_id].active &&
    80007098:	00499713          	slli	a4,s3,0x4
    8000709c:	0002c797          	auipc	a5,0x2c
    800070a0:	3bc78793          	addi	a5,a5,956 # 80033458 <lock_registry>
    800070a4:	97ba                	add	a5,a5,a4
  if (reg_id >= 0 && reg_id < MAX_LOCK_STATS &&
    800070a6:	439c                	lw	a5,0(a5)
    800070a8:	eb89                	bnez	a5,800070ba <lockstat_unregister+0x56>
      lock_registry[reg_id].ptr == ptr &&
      lock_registry[reg_id].type == type) {
    lock_registry[reg_id].active = 0;
    lock_registry[reg_id].ptr = 0;
  } else {
    for (int i = 0; i < MAX_LOCK_STATS; i++) {
    800070aa:	0002c797          	auipc	a5,0x2c
    800070ae:	3ae78793          	addi	a5,a5,942 # 80033458 <lock_registry>
{
    800070b2:	4701                	li	a4,0
    for (int i = 0; i < MAX_LOCK_STATS; i++) {
    800070b4:	20000613          	li	a2,512
    800070b8:	a089                	j	800070fa <lockstat_unregister+0x96>
      lock_registry[reg_id].ptr == ptr &&
    800070ba:	00499713          	slli	a4,s3,0x4
    800070be:	0002c797          	auipc	a5,0x2c
    800070c2:	39a78793          	addi	a5,a5,922 # 80033458 <lock_registry>
    800070c6:	97ba                	add	a5,a5,a4
      lock_registry[reg_id].active &&
    800070c8:	679c                	ld	a5,8(a5)
    800070ca:	fe9790e3          	bne	a5,s1,800070aa <lockstat_unregister+0x46>
      lock_registry[reg_id].type == type) {
    800070ce:	0002c797          	auipc	a5,0x2c
    800070d2:	38a78793          	addi	a5,a5,906 # 80033458 <lock_registry>
    800070d6:	97ba                	add	a5,a5,a4
      lock_registry[reg_id].ptr == ptr &&
    800070d8:	43dc                	lw	a5,4(a5)
    800070da:	fd2798e3          	bne	a5,s2,800070aa <lockstat_unregister+0x46>
    lock_registry[reg_id].active = 0;
    800070de:	0002c797          	auipc	a5,0x2c
    800070e2:	37a78793          	addi	a5,a5,890 # 80033458 <lock_registry>
    800070e6:	97ba                	add	a5,a5,a4
    800070e8:	0007a023          	sw	zero,0(a5)
    lock_registry[reg_id].ptr = 0;
    800070ec:	0007b423          	sd	zero,8(a5)
    800070f0:	a03d                	j	8000711e <lockstat_unregister+0xba>
    for (int i = 0; i < MAX_LOCK_STATS; i++) {
    800070f2:	2705                	addiw	a4,a4,1
    800070f4:	07c1                	addi	a5,a5,16
    800070f6:	02c70463          	beq	a4,a2,8000711e <lockstat_unregister+0xba>
      if (lock_registry[i].active && lock_registry[i].ptr == ptr &&
    800070fa:	4394                	lw	a3,0(a5)
    800070fc:	dafd                	beqz	a3,800070f2 <lockstat_unregister+0x8e>
    800070fe:	6794                	ld	a3,8(a5)
    80007100:	fe9699e3          	bne	a3,s1,800070f2 <lockstat_unregister+0x8e>
    80007104:	43d4                	lw	a3,4(a5)
    80007106:	ff2696e3          	bne	a3,s2,800070f2 <lockstat_unregister+0x8e>
          lock_registry[i].type == type) {
        lock_registry[i].active = 0;
    8000710a:	0712                	slli	a4,a4,0x4
    8000710c:	0002c797          	auipc	a5,0x2c
    80007110:	34c78793          	addi	a5,a5,844 # 80033458 <lock_registry>
    80007114:	97ba                	add	a5,a5,a4
    80007116:	0007a023          	sw	zero,0(a5)
        lock_registry[i].ptr = 0;
    8000711a:	0007b423          	sd	zero,8(a5)
  __atomic_store_n(&reg_flag, 0, __ATOMIC_RELEASE);
    8000711e:	00006797          	auipc	a5,0x6
    80007122:	d1e78793          	addi	a5,a5,-738 # 8000ce3c <reg_flag>
    80007126:	0310000f          	fence	rw,w
    8000712a:	0007a023          	sw	zero,0(a5)
  pop_off();
    8000712e:	bdff90ef          	jal	80000d0c <pop_off>
        break;
      }
    }
  }
  reg_release();
}
    80007132:	70a2                	ld	ra,40(sp)
    80007134:	7402                	ld	s0,32(sp)
    80007136:	64e2                	ld	s1,24(sp)
    80007138:	6942                	ld	s2,16(sp)
    8000713a:	69a2                	ld	s3,8(sp)
    8000713c:	6145                	addi	sp,sp,48
    8000713e:	8082                	ret

0000000080007140 <lockstat_init>:

void
lockstat_init(void)
{
    80007140:	1141                	addi	sp,sp,-16
    80007142:	e406                	sd	ra,8(sp)
    80007144:	e022                	sd	s0,0(sp)
    80007146:	0800                	addi	s0,sp,16
  initsleeplock(&snap_lock, "lockstat_snap");
    80007148:	00002597          	auipc	a1,0x2
    8000714c:	63858593          	addi	a1,a1,1592 # 80009780 <etext+0x780>
    80007150:	00024517          	auipc	a0,0x24
    80007154:	27850513          	addi	a0,a0,632 # 8002b3c8 <snap_lock>
    80007158:	c58fd0ef          	jal	800045b0 <initsleeplock>
}
    8000715c:	60a2                	ld	ra,8(sp)
    8000715e:	6402                	ld	s0,0(sp)
    80007160:	0141                	addi	sp,sp,16
    80007162:	8082                	ret

0000000080007164 <lockstat_to_user>:

int
lockstat_to_user(uint64 uaddr, int max)
{
    80007164:	711d                	addi	sp,sp,-96
    80007166:	ec86                	sd	ra,88(sp)
    80007168:	e8a2                	sd	s0,80(sp)
    8000716a:	fc4e                	sd	s3,56(sp)
    8000716c:	1080                	addi	s0,sp,96
  if (uaddr == 0 || max <= 0 || uaddr >= MAXVA)
    8000716e:	fff50713          	addi	a4,a0,-1
    80007172:	57fd                	li	a5,-1
    80007174:	83e9                	srli	a5,a5,0x1a
    80007176:	1cf77a63          	bgeu	a4,a5,8000734a <lockstat_to_user+0x1e6>
    8000717a:	f05a                	sd	s6,32(sp)
    8000717c:	8b2a                	mv	s6,a0
    8000717e:	1cb05563          	blez	a1,80007348 <lockstat_to_user+0x1e4>
    80007182:	e4a6                	sd	s1,72(sp)
    80007184:	e0ca                	sd	s2,64(sp)
    80007186:	f852                	sd	s4,48(sp)
    80007188:	f456                	sd	s5,40(sp)
    8000718a:	ec5e                	sd	s7,24(sp)
    8000718c:	e862                	sd	s8,16(sp)
    8000718e:	e466                	sd	s9,8(sp)
    return -1;

  int req = (max > MAX_LOCK_STATS) ? MAX_LOCK_STATS : max;
    80007190:	8aae                	mv	s5,a1
    80007192:	20000793          	li	a5,512
    80007196:	00b7d463          	bge	a5,a1,8000719e <lockstat_to_user+0x3a>
    8000719a:	20000a93          	li	s5,512
    8000719e:	2a81                	sext.w	s5,s5

  acquiresleep(&snap_lock);
    800071a0:	00024517          	auipc	a0,0x24
    800071a4:	22850513          	addi	a0,a0,552 # 8002b3c8 <snap_lock>
    800071a8:	c5efd0ef          	jal	80004606 <acquiresleep>
  push_off();
    800071ac:	aa3f90ef          	jal	80000c4e <push_off>
  while (__atomic_exchange_n(&reg_flag, 1, __ATOMIC_ACQUIRE) != 0)
    800071b0:	00006717          	auipc	a4,0x6
    800071b4:	c8c70713          	addi	a4,a4,-884 # 8000ce3c <reg_flag>
    800071b8:	4685                	li	a3,1
    800071ba:	87b6                	mv	a5,a3
    800071bc:	0cf727af          	amoswap.w.aq	a5,a5,(a4)
    800071c0:	2781                	sext.w	a5,a5
    800071c2:	ffe5                	bnez	a5,800071ba <lockstat_to_user+0x56>
    800071c4:	0002c917          	auipc	s2,0x2c
    800071c8:	29490913          	addi	s2,s2,660 # 80033458 <lock_registry>

  int count = 0;
  reg_acquire();
  for (int i = 0; i < MAX_LOCK_STATS && count < req; i++) {
    800071cc:	4a01                	li	s4,0
  int count = 0;
    800071ce:	4981                	li	s3,0
      dst->type = LOCK_TYPE_SPIN;
      dst->held = __atomic_load_n(&s->locked, __ATOMIC_RELAXED) ? 1 : 0;
      dst->acq_count = __atomic_load_n(&s->acq_count, __ATOMIC_RELAXED);
      dst->spin_iters = __atomic_load_n(&s->spin_iters, __ATOMIC_RELAXED);
      dst->wait_cycles = __atomic_load_n(&s->wait_cycles, __ATOMIC_RELAXED);
      dst->hold_cycles = __atomic_load_n(&s->hold_cycles, __ATOMIC_RELAXED);
    800071d0:	00024b97          	auipc	s7,0x24
    800071d4:	288b8b93          	addi	s7,s7,648 # 8002b458 <snap_buf>
    } else {
      struct sleeplock *sl = (struct sleeplock *)lock_registry[i].ptr;
      safestrcpy(dst->name, sl->name ? sl->name : "unknown", LOCK_NAME_MAX);
    800071d8:	4c61                	li	s8,24
      dst->type = LOCK_TYPE_SLEEP;
    800071da:	4c85                	li	s9,1
    800071dc:	a899                	j	80007232 <lockstat_to_user+0xce>
      safestrcpy(dst->name, s->name ? s->name : "unknown", LOCK_NAME_MAX);
    800071de:	8662                	mv	a2,s8
    800071e0:	d11f90ef          	jal	80000ef0 <safestrcpy>
      dst->type = LOCK_TYPE_SPIN;
    800071e4:	00699793          	slli	a5,s3,0x6
    800071e8:	97de                	add	a5,a5,s7
    800071ea:	0007ac23          	sw	zero,24(a5)
      dst->held = __atomic_load_n(&s->locked, __ATOMIC_RELAXED) ? 1 : 0;
    800071ee:	4098                	lw	a4,0(s1)
    800071f0:	2701                	sext.w	a4,a4
    800071f2:	00e03733          	snez	a4,a4
    800071f6:	cfd8                	sw	a4,28(a5)
      dst->acq_count = __atomic_load_n(&s->acq_count, __ATOMIC_RELAXED);
    800071f8:	01848713          	addi	a4,s1,24
    800071fc:	6318                	ld	a4,0(a4)
    800071fe:	f398                	sd	a4,32(a5)
      dst->spin_iters = __atomic_load_n(&s->spin_iters, __ATOMIC_RELAXED);
    80007200:	02048713          	addi	a4,s1,32
    80007204:	6318                	ld	a4,0(a4)
    80007206:	f798                	sd	a4,40(a5)
      dst->wait_cycles = __atomic_load_n(&s->wait_cycles, __ATOMIC_RELAXED);
    80007208:	02848713          	addi	a4,s1,40
    8000720c:	6318                	ld	a4,0(a4)
    8000720e:	fb98                	sd	a4,48(a5)
      dst->hold_cycles = __atomic_load_n(&s->hold_cycles, __ATOMIC_RELAXED);
    80007210:	03048793          	addi	a5,s1,48
    80007214:	6398                	ld	a4,0(a5)
    80007216:	00699793          	slli	a5,s3,0x6
    8000721a:	97de                	add	a5,a5,s7
    8000721c:	ff98                	sd	a4,56(a5)
      dst->acq_count = __atomic_load_n(&sl->acq_count, __ATOMIC_RELAXED);
      dst->spin_iters = __atomic_load_n(&sl->contention_count, __ATOMIC_RELAXED);
      dst->wait_cycles = __atomic_load_n(&sl->wait_cycles, __ATOMIC_RELAXED);
      dst->hold_cycles = __atomic_load_n(&sl->hold_cycles, __ATOMIC_RELAXED);
    }
    count++;
    8000721e:	2985                	addiw	s3,s3,1
  for (int i = 0; i < MAX_LOCK_STATS && count < req; i++) {
    80007220:	001a079b          	addiw	a5,s4,1
    80007224:	8a3e                	mv	s4,a5
    80007226:	0941                	addi	s2,s2,16
    80007228:	2007a793          	slti	a5,a5,512
    8000722c:	cfad                	beqz	a5,800072a6 <lockstat_to_user+0x142>
    8000722e:	0759dc63          	bge	s3,s5,800072a6 <lockstat_to_user+0x142>
    if (!lock_registry[i].active || lock_registry[i].ptr == 0)
    80007232:	00092783          	lw	a5,0(s2)
    80007236:	d7ed                	beqz	a5,80007220 <lockstat_to_user+0xbc>
    80007238:	00893483          	ld	s1,8(s2)
    8000723c:	d0f5                	beqz	s1,80007220 <lockstat_to_user+0xbc>
    if (lock_registry[i].type == LOCK_TYPE_SPIN) {
    8000723e:	00492783          	lw	a5,4(s2)
    80007242:	eb99                	bnez	a5,80007258 <lockstat_to_user+0xf4>
      safestrcpy(dst->name, s->name ? s->name : "unknown", LOCK_NAME_MAX);
    80007244:	00699513          	slli	a0,s3,0x6
    80007248:	955e                	add	a0,a0,s7
    8000724a:	648c                	ld	a1,8(s1)
    8000724c:	f9c9                	bnez	a1,800071de <lockstat_to_user+0x7a>
    8000724e:	00002597          	auipc	a1,0x2
    80007252:	54258593          	addi	a1,a1,1346 # 80009790 <etext+0x790>
    80007256:	b761                	j	800071de <lockstat_to_user+0x7a>
      safestrcpy(dst->name, sl->name ? sl->name : "unknown", LOCK_NAME_MAX);
    80007258:	00699513          	slli	a0,s3,0x6
    8000725c:	955e                	add	a0,a0,s7
    8000725e:	68ac                	ld	a1,80(s1)
    80007260:	cd95                	beqz	a1,8000729c <lockstat_to_user+0x138>
    80007262:	8662                	mv	a2,s8
    80007264:	c8df90ef          	jal	80000ef0 <safestrcpy>
      dst->type = LOCK_TYPE_SLEEP;
    80007268:	00699793          	slli	a5,s3,0x6
    8000726c:	97de                	add	a5,a5,s7
    8000726e:	0197ac23          	sw	s9,24(a5)
      dst->held = __atomic_load_n(&sl->locked, __ATOMIC_RELAXED) ? 1 : 0;
    80007272:	4098                	lw	a4,0(s1)
    80007274:	2701                	sext.w	a4,a4
    80007276:	00e03733          	snez	a4,a4
    8000727a:	cfd8                	sw	a4,28(a5)
      dst->acq_count = __atomic_load_n(&sl->acq_count, __ATOMIC_RELAXED);
    8000727c:	06048713          	addi	a4,s1,96
    80007280:	6318                	ld	a4,0(a4)
    80007282:	f398                	sd	a4,32(a5)
      dst->spin_iters = __atomic_load_n(&sl->contention_count, __ATOMIC_RELAXED);
    80007284:	06848713          	addi	a4,s1,104
    80007288:	6318                	ld	a4,0(a4)
    8000728a:	f798                	sd	a4,40(a5)
      dst->wait_cycles = __atomic_load_n(&sl->wait_cycles, __ATOMIC_RELAXED);
    8000728c:	07048713          	addi	a4,s1,112
    80007290:	6318                	ld	a4,0(a4)
    80007292:	fb98                	sd	a4,48(a5)
      dst->hold_cycles = __atomic_load_n(&sl->hold_cycles, __ATOMIC_RELAXED);
    80007294:	07848793          	addi	a5,s1,120
    80007298:	6398                	ld	a4,0(a5)
    8000729a:	bfb5                	j	80007216 <lockstat_to_user+0xb2>
      safestrcpy(dst->name, sl->name ? sl->name : "unknown", LOCK_NAME_MAX);
    8000729c:	00002597          	auipc	a1,0x2
    800072a0:	4f458593          	addi	a1,a1,1268 # 80009790 <etext+0x790>
    800072a4:	bf7d                	j	80007262 <lockstat_to_user+0xfe>
  __atomic_store_n(&reg_flag, 0, __ATOMIC_RELEASE);
    800072a6:	00006797          	auipc	a5,0x6
    800072aa:	b9678793          	addi	a5,a5,-1130 # 8000ce3c <reg_flag>
    800072ae:	0310000f          	fence	rw,w
    800072b2:	0007a023          	sw	zero,0(a5)
  pop_off();
    800072b6:	a57f90ef          	jal	80000d0c <pop_off>
  }
  reg_release();

  if (count > 0) {
    800072ba:	03305363          	blez	s3,800072e0 <lockstat_to_user+0x17c>
    uint64 bytes = (uint64)count * sizeof(struct lock_stat);
    800072be:	00699693          	slli	a3,s3,0x6
    if (uaddr > MAXVA - bytes) {
    800072c2:	4785                	li	a5,1
    800072c4:	179a                	slli	a5,a5,0x26
    800072c6:	8f95                	sub	a5,a5,a3
    800072c8:	0567e063          	bltu	a5,s6,80007308 <lockstat_to_user+0x1a4>
      releasesleep(&snap_lock);
      return -1;
    }
    if (either_copyout(1, uaddr, snap_buf, bytes) < 0) {
    800072cc:	00024617          	auipc	a2,0x24
    800072d0:	18c60613          	addi	a2,a2,396 # 8002b458 <snap_buf>
    800072d4:	85da                	mv	a1,s6
    800072d6:	4505                	li	a0,1
    800072d8:	950fb0ef          	jal	80002428 <either_copyout>
    800072dc:	04054663          	bltz	a0,80007328 <lockstat_to_user+0x1c4>
      releasesleep(&snap_lock);
      return -1;
    }
  }

  releasesleep(&snap_lock);
    800072e0:	00024517          	auipc	a0,0x24
    800072e4:	0e850513          	addi	a0,a0,232 # 8002b3c8 <snap_lock>
    800072e8:	bbcfd0ef          	jal	800046a4 <releasesleep>
  return count;
    800072ec:	64a6                	ld	s1,72(sp)
    800072ee:	6906                	ld	s2,64(sp)
    800072f0:	7a42                	ld	s4,48(sp)
    800072f2:	7aa2                	ld	s5,40(sp)
    800072f4:	7b02                	ld	s6,32(sp)
    800072f6:	6be2                	ld	s7,24(sp)
    800072f8:	6c42                	ld	s8,16(sp)
    800072fa:	6ca2                	ld	s9,8(sp)
}
    800072fc:	854e                	mv	a0,s3
    800072fe:	60e6                	ld	ra,88(sp)
    80007300:	6446                	ld	s0,80(sp)
    80007302:	79e2                	ld	s3,56(sp)
    80007304:	6125                	addi	sp,sp,96
    80007306:	8082                	ret
      releasesleep(&snap_lock);
    80007308:	00024517          	auipc	a0,0x24
    8000730c:	0c050513          	addi	a0,a0,192 # 8002b3c8 <snap_lock>
    80007310:	b94fd0ef          	jal	800046a4 <releasesleep>
      return -1;
    80007314:	59fd                	li	s3,-1
    80007316:	64a6                	ld	s1,72(sp)
    80007318:	6906                	ld	s2,64(sp)
    8000731a:	7a42                	ld	s4,48(sp)
    8000731c:	7aa2                	ld	s5,40(sp)
    8000731e:	7b02                	ld	s6,32(sp)
    80007320:	6be2                	ld	s7,24(sp)
    80007322:	6c42                	ld	s8,16(sp)
    80007324:	6ca2                	ld	s9,8(sp)
    80007326:	bfd9                	j	800072fc <lockstat_to_user+0x198>
      releasesleep(&snap_lock);
    80007328:	00024517          	auipc	a0,0x24
    8000732c:	0a050513          	addi	a0,a0,160 # 8002b3c8 <snap_lock>
    80007330:	b74fd0ef          	jal	800046a4 <releasesleep>
      return -1;
    80007334:	59fd                	li	s3,-1
    80007336:	64a6                	ld	s1,72(sp)
    80007338:	6906                	ld	s2,64(sp)
    8000733a:	7a42                	ld	s4,48(sp)
    8000733c:	7aa2                	ld	s5,40(sp)
    8000733e:	7b02                	ld	s6,32(sp)
    80007340:	6be2                	ld	s7,24(sp)
    80007342:	6c42                	ld	s8,16(sp)
    80007344:	6ca2                	ld	s9,8(sp)
    80007346:	bf5d                	j	800072fc <lockstat_to_user+0x198>
    80007348:	7b02                	ld	s6,32(sp)
    return -1;
    8000734a:	59fd                	li	s3,-1
    8000734c:	bf45                	j	800072fc <lockstat_to_user+0x198>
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
