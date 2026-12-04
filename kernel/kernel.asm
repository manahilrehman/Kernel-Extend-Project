
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000c117          	auipc	sp,0xc
    80000004:	b7813103          	ld	sp,-1160(sp) # 8000bb78 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd744f>
    8000006a:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    8000006c:	6705                	lui	a4,0x1
    8000006e:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80000072:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    80000074:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    80000078:	00001797          	auipc	a5,0x1
    8000007c:	e4878793          	addi	a5,a5,-440 # 80000ec0 <main>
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
    8000011c:	2d2020ef          	jal	800023ee <either_copyin>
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
    80000194:	00014517          	auipc	a0,0x14
    80000198:	a2c50513          	addi	a0,a0,-1492 # 80013bc0 <cons>
    8000019c:	2af000ef          	jal	80000c4a <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00014497          	auipc	s1,0x14
    800001a4:	a2048493          	addi	s1,s1,-1504 # 80013bc0 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00014917          	auipc	s2,0x14
    800001ac:	ab090913          	addi	s2,s2,-1360 # 80013c58 <cons+0x98>
  while (n > 0) {
    800001b0:	0d305263          	blez	s3,80000274 <consoleread+0xfc>
    while (cons.r == cons.w) {
    800001b4:	0984a783          	lw	a5,152(s1)
    800001b8:	09c4a703          	lw	a4,156(s1)
    800001bc:	0af71763          	bne	a4,a5,8000026a <consoleread+0xf2>
      if (killed(myproc())) {
    800001c0:	7be010ef          	jal	8000197e <myproc>
    800001c4:	0aa020ef          	jal	8000226e <killed>
    800001c8:	e925                	bnez	a0,80000238 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    800001ca:	854a                	mv	a0,s2
    800001cc:	629010ef          	jal	80001ff4 <sleep_prepare>
      release(&cons.lock);
    800001d0:	8526                	mv	a0,s1
    800001d2:	301000ef          	jal	80000cd2 <release>
      sleep();
    800001d6:	65b010ef          	jal	80002030 <sleep>
      acquire(&cons.lock);
    800001da:	8526                	mv	a0,s1
    800001dc:	26f000ef          	jal	80000c4a <acquire>
    while (cons.r == cons.w) {
    800001e0:	0984a783          	lw	a5,152(s1)
    800001e4:	09c4a703          	lw	a4,156(s1)
    800001e8:	fcf70ce3          	beq	a4,a5,800001c0 <consoleread+0x48>
    800001ec:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001ee:	00014717          	auipc	a4,0x14
    800001f2:	9d270713          	addi	a4,a4,-1582 # 80013bc0 <cons>
    800001f6:	0017869b          	addiw	a3,a5,1
    800001fa:	08d72c23          	sw	a3,152(a4)
    800001fe:	07f7f693          	andi	a3,a5,127
    80000202:	9736                	add	a4,a4,a3
    80000204:	01874703          	lbu	a4,24(a4)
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
    80000220:	182020ef          	jal	800023a2 <either_copyout>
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
    80000238:	00014517          	auipc	a0,0x14
    8000023c:	98850513          	addi	a0,a0,-1656 # 80013bc0 <cons>
    80000240:	293000ef          	jal	80000cd2 <release>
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
    8000025e:	00014717          	auipc	a4,0x14
    80000262:	9ef72d23          	sw	a5,-1542(a4) # 80013c58 <cons+0x98>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00014517          	auipc	a0,0x14
    80000278:	94c50513          	addi	a0,a0,-1716 # 80013bc0 <cons>
    8000027c:	257000ef          	jal	80000cd2 <release>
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
    800002c8:	00014517          	auipc	a0,0x14
    800002cc:	8f850513          	addi	a0,a0,-1800 # 80013bc0 <cons>
    800002d0:	17b000ef          	jal	80000c4a <acquire>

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
    800002ea:	150020ef          	jal	8000243a <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ee:	00014517          	auipc	a0,0x14
    800002f2:	8d250513          	addi	a0,a0,-1838 # 80013bc0 <cons>
    800002f6:	1dd000ef          	jal	80000cd2 <release>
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
    8000030c:	00014717          	auipc	a4,0x14
    80000310:	8b470713          	addi	a4,a4,-1868 # 80013bc0 <cons>
    80000314:	0a072783          	lw	a5,160(a4)
    80000318:	09872703          	lw	a4,152(a4)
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
    80000332:	00014717          	auipc	a4,0x14
    80000336:	88e70713          	addi	a4,a4,-1906 # 80013bc0 <cons>
    8000033a:	0a072683          	lw	a3,160(a4)
    8000033e:	0016879b          	addiw	a5,a3,1
    80000342:	863e                	mv	a2,a5
    80000344:	0af72023          	sw	a5,160(a4)
    80000348:	07f6f693          	andi	a3,a3,127
    8000034c:	9736                	add	a4,a4,a3
    8000034e:	00970c23          	sb	s1,24(a4)
      if (c == '\n' || c == C('D') || cons.e - cons.r == INPUT_BUF_SIZE) {
    80000352:	ff648713          	addi	a4,s1,-10
    80000356:	c371                	beqz	a4,8000041a <consoleintr+0x15e>
    80000358:	14f1                	addi	s1,s1,-4
    8000035a:	c0e1                	beqz	s1,8000041a <consoleintr+0x15e>
    8000035c:	00014717          	auipc	a4,0x14
    80000360:	8fc72703          	lw	a4,-1796(a4) # 80013c58 <cons+0x98>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00014717          	auipc	a4,0x14
    80000376:	84e70713          	addi	a4,a4,-1970 # 80013bc0 <cons>
    8000037a:	0a072783          	lw	a5,160(a4)
    8000037e:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00014497          	auipc	s1,0x14
    80000386:	83e48493          	addi	s1,s1,-1986 # 80013bc0 <cons>
    while (cons.e != cons.w &&
    8000038a:	4929                	li	s2,10
    8000038c:	02f70863          	beq	a4,a5,800003bc <consoleintr+0x100>
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000390:	37fd                	addiw	a5,a5,-1
    80000392:	07f7f713          	andi	a4,a5,127
    80000396:	9726                	add	a4,a4,s1
    while (cons.e != cons.w &&
    80000398:	01874703          	lbu	a4,24(a4)
    8000039c:	03270263          	beq	a4,s2,800003c0 <consoleintr+0x104>
      cons.e--;
    800003a0:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003a4:	10000513          	li	a0,256
    800003a8:	ee3ff0ef          	jal	8000028a <consputc>
    while (cons.e != cons.w &&
    800003ac:	0a04a783          	lw	a5,160(s1)
    800003b0:	09c4a703          	lw	a4,156(s1)
    800003b4:	fcf71ee3          	bne	a4,a5,80000390 <consoleintr+0xd4>
    800003b8:	6902                	ld	s2,0(sp)
    800003ba:	bf15                	j	800002ee <consoleintr+0x32>
    800003bc:	6902                	ld	s2,0(sp)
    800003be:	bf05                	j	800002ee <consoleintr+0x32>
    800003c0:	6902                	ld	s2,0(sp)
    800003c2:	b735                	j	800002ee <consoleintr+0x32>
    if (cons.e != cons.w) {
    800003c4:	00013717          	auipc	a4,0x13
    800003c8:	7fc70713          	addi	a4,a4,2044 # 80013bc0 <cons>
    800003cc:	0a072783          	lw	a5,160(a4)
    800003d0:	09c72703          	lw	a4,156(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00014717          	auipc	a4,0x14
    800003de:	88f72323          	sw	a5,-1914(a4) # 80013c60 <cons+0xa0>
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
    800003f8:	00013797          	auipc	a5,0x13
    800003fc:	7c878793          	addi	a5,a5,1992 # 80013bc0 <cons>
    80000400:	0a07a703          	lw	a4,160(a5)
    80000404:	0017069b          	addiw	a3,a4,1
    80000408:	8636                	mv	a2,a3
    8000040a:	0ad7a023          	sw	a3,160(a5)
    8000040e:	07f77713          	andi	a4,a4,127
    80000412:	97ba                	add	a5,a5,a4
    80000414:	4729                	li	a4,10
    80000416:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000041a:	00014797          	auipc	a5,0x14
    8000041e:	84c7a123          	sw	a2,-1982(a5) # 80013c5c <cons+0x9c>
        wakeup(&cons.r);
    80000422:	00014517          	auipc	a0,0x14
    80000426:	83650513          	addi	a0,a0,-1994 # 80013c58 <cons+0x98>
    8000042a:	437010ef          	jal	80002060 <wakeup>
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
    80000438:	00008597          	auipc	a1,0x8
    8000043c:	bc858593          	addi	a1,a1,-1080 # 80008000 <etext>
    80000440:	00013517          	auipc	a0,0x13
    80000444:	78050513          	addi	a0,a0,1920 # 80013bc0 <cons>
    80000448:	782000ef          	jal	80000bca <initlock>

  uartinit();
    8000044c:	46a000ef          	jal	800008b6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00025797          	auipc	a5,0x25
    80000454:	ae078793          	addi	a5,a5,-1312 # 80024f30 <devsw>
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
    80000488:	40a060ef          	jal	80006892 <klog_putc>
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
    800004b0:	00008817          	auipc	a6,0x8
    800004b4:	2d080813          	addi	a6,a6,720 # 80008780 <digits>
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
    8000054a:	0000b797          	auipc	a5,0xb
    8000054e:	64a7a783          	lw	a5,1610(a5) # 8000bb94 <panicking>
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
    80000590:	00013517          	auipc	a0,0x13
    80000594:	6d850513          	addi	a0,a0,1752 # 80013c68 <pr>
    80000598:	6b2000ef          	jal	80000c4a <acquire>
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
    80000704:	00008c97          	auipc	s9,0x8
    80000708:	07cc8c93          	addi	s9,s9,124 # 80008780 <digits>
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
    80000764:	00008a17          	auipc	s4,0x8
    80000768:	8a4a0a13          	addi	s4,s4,-1884 # 80008008 <etext+0x8>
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
    8000078c:	0000b797          	auipc	a5,0xb
    80000790:	4087a783          	lw	a5,1032(a5) # 8000bb94 <panicking>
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
    800007b6:	00013517          	auipc	a0,0x13
    800007ba:	4b250513          	addi	a0,a0,1202 # 80013c68 <pr>
    800007be:	514000ef          	jal	80000cd2 <release>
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
    80000866:	0000b797          	auipc	a5,0xb
    8000086a:	3297a723          	sw	s1,814(a5) # 8000bb94 <panicking>
  printk("panic: ");
    8000086e:	00007517          	auipc	a0,0x7
    80000872:	7aa50513          	addi	a0,a0,1962 # 80008018 <etext+0x18>
    80000876:	cb7ff0ef          	jal	8000052c <printk>
  printk("%s\n", s);
    8000087a:	85ca                	mv	a1,s2
    8000087c:	00007517          	auipc	a0,0x7
    80000880:	7a450513          	addi	a0,a0,1956 # 80008020 <etext+0x20>
    80000884:	ca9ff0ef          	jal	8000052c <printk>
  panicked = 1; // freeze uart output from other CPUs
    80000888:	0000b797          	auipc	a5,0xb
    8000088c:	3097a423          	sw	s1,776(a5) # 8000bb90 <panicked>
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
    8000089a:	00007597          	auipc	a1,0x7
    8000089e:	78e58593          	addi	a1,a1,1934 # 80008028 <etext+0x28>
    800008a2:	00013517          	auipc	a0,0x13
    800008a6:	3c650513          	addi	a0,a0,966 # 80013c68 <pr>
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
    800008f0:	00007597          	auipc	a1,0x7
    800008f4:	74058593          	addi	a1,a1,1856 # 80008030 <etext+0x30>
    800008f8:	00013517          	auipc	a0,0x13
    800008fc:	38850513          	addi	a0,a0,904 # 80013c80 <tx_lock>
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
    8000091c:	00013517          	auipc	a0,0x13
    80000920:	36450513          	addi	a0,a0,868 # 80013c80 <tx_lock>
    80000924:	326000ef          	jal	80000c4a <acquire>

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
    8000093a:	0000b917          	auipc	s2,0xb
    8000093e:	26290913          	addi	s2,s2,610 # 8000bb9c <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000942:	0000b997          	auipc	s3,0xb
    80000946:	25698993          	addi	s3,s3,598 # 8000bb98 <tx_chan>
      release(&tx_lock);
    8000094a:	00013497          	auipc	s1,0x13
    8000094e:	33648493          	addi	s1,s1,822 # 80013c80 <tx_lock>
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
    8000095c:	698010ef          	jal	80001ff4 <sleep_prepare>
      release(&tx_lock);
    80000960:	8526                	mv	a0,s1
    80000962:	370000ef          	jal	80000cd2 <release>
      sleep();
    80000966:	6ca010ef          	jal	80002030 <sleep>
      acquire(&tx_lock);
    8000096a:	8526                	mv	a0,s1
    8000096c:	2de000ef          	jal	80000c4a <acquire>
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
    8000099a:	00013517          	auipc	a0,0x13
    8000099e:	2e650513          	addi	a0,a0,742 # 80013c80 <tx_lock>
    800009a2:	330000ef          	jal	80000cd2 <release>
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
    800009be:	0000b797          	auipc	a5,0xb
    800009c2:	1d67a783          	lw	a5,470(a5) # 8000bb94 <panicking>
    800009c6:	cf95                	beqz	a5,80000a02 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009c8:	0000b797          	auipc	a5,0xb
    800009cc:	1c87a783          	lw	a5,456(a5) # 8000bb90 <panicked>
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
    800009ee:	0000b797          	auipc	a5,0xb
    800009f2:	1a67a783          	lw	a5,422(a5) # 8000bb94 <panicking>
    800009f6:	cb91                	beqz	a5,80000a0a <uartputc_sync+0x58>
    pop_off();
}
    800009f8:	60e2                	ld	ra,24(sp)
    800009fa:	6442                	ld	s0,16(sp)
    800009fc:	64a2                	ld	s1,8(sp)
    800009fe:	6105                	addi	sp,sp,32
    80000a00:	8082                	ret
    push_off();
    80000a02:	20e000ef          	jal	80000c10 <push_off>
    80000a06:	b7c9                	j	800009c8 <uartputc_sync+0x16>
    for (;;)
    80000a08:	a001                	j	80000a08 <uartputc_sync+0x56>
    pop_off();
    80000a0a:	280000ef          	jal	80000c8a <pop_off>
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
    80000a24:	00013517          	auipc	a0,0x13
    80000a28:	25c50513          	addi	a0,a0,604 # 80013c80 <tx_lock>
    80000a2c:	21e000ef          	jal	80000c4a <acquire>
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
    80000a3e:	00013517          	auipc	a0,0x13
    80000a42:	24250513          	addi	a0,a0,578 # 80013c80 <tx_lock>
    80000a46:	28c000ef          	jal	80000cd2 <release>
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
    80000a66:	0000b797          	auipc	a5,0xb
    80000a6a:	1207ab23          	sw	zero,310(a5) # 8000bb9c <tx_busy>
    wakeup(&tx_chan);
    80000a6e:	0000b517          	auipc	a0,0xb
    80000a72:	12a50513          	addi	a0,a0,298 # 8000bb98 <tx_chan>
    80000a76:	5ea010ef          	jal	80002060 <wakeup>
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
    80000a94:	00027797          	auipc	a5,0x27
    80000a98:	91c78793          	addi	a5,a5,-1764 # 800273b0 <end>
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
    80000aba:	250000ef          	jal	80000d0a <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000abe:	00013917          	auipc	s2,0x13
    80000ac2:	1da90913          	addi	s2,s2,474 # 80013c98 <kmem>
    80000ac6:	854a                	mv	a0,s2
    80000ac8:	182000ef          	jal	80000c4a <acquire>
  r->next = kmem.freelist;
    80000acc:	01893783          	ld	a5,24(s2)
    80000ad0:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000ad2:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000ad6:	854a                	mv	a0,s2
    80000ad8:	1fa000ef          	jal	80000cd2 <release>
}
    80000adc:	60e2                	ld	ra,24(sp)
    80000ade:	6442                	ld	s0,16(sp)
    80000ae0:	64a2                	ld	s1,8(sp)
    80000ae2:	6902                	ld	s2,0(sp)
    80000ae4:	6105                	addi	sp,sp,32
    80000ae6:	8082                	ret
    panic("kfree");
    80000ae8:	00007517          	auipc	a0,0x7
    80000aec:	55050513          	addi	a0,a0,1360 # 80008038 <etext+0x38>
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
    80000b44:	00007597          	auipc	a1,0x7
    80000b48:	4fc58593          	addi	a1,a1,1276 # 80008040 <etext+0x40>
    80000b4c:	00013517          	auipc	a0,0x13
    80000b50:	14c50513          	addi	a0,a0,332 # 80013c98 <kmem>
    80000b54:	076000ef          	jal	80000bca <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b58:	45c5                	li	a1,17
    80000b5a:	05ee                	slli	a1,a1,0x1b
    80000b5c:	00027517          	auipc	a0,0x27
    80000b60:	85450513          	addi	a0,a0,-1964 # 800273b0 <end>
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
    80000b7a:	00013517          	auipc	a0,0x13
    80000b7e:	11e50513          	addi	a0,a0,286 # 80013c98 <kmem>
    80000b82:	0c8000ef          	jal	80000c4a <acquire>
  r = kmem.freelist;
    80000b86:	00013497          	auipc	s1,0x13
    80000b8a:	12a4b483          	ld	s1,298(s1) # 80013cb0 <kmem+0x18>
  if (r)
    80000b8e:	c49d                	beqz	s1,80000bbc <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b90:	609c                	ld	a5,0(s1)
    80000b92:	00013717          	auipc	a4,0x13
    80000b96:	10f73f23          	sd	a5,286(a4) # 80013cb0 <kmem+0x18>
  release(&kmem.lock);
    80000b9a:	00013517          	auipc	a0,0x13
    80000b9e:	0fe50513          	addi	a0,a0,254 # 80013c98 <kmem>
    80000ba2:	130000ef          	jal	80000cd2 <release>

  if (r)
    memset((char *)r, 5, PGSIZE); // fill with junk
    80000ba6:	6605                	lui	a2,0x1
    80000ba8:	4595                	li	a1,5
    80000baa:	8526                	mv	a0,s1
    80000bac:	15e000ef          	jal	80000d0a <memset>
  return (void *)r;
}
    80000bb0:	8526                	mv	a0,s1
    80000bb2:	60e2                	ld	ra,24(sp)
    80000bb4:	6442                	ld	s0,16(sp)
    80000bb6:	64a2                	ld	s1,8(sp)
    80000bb8:	6105                	addi	sp,sp,32
    80000bba:	8082                	ret
  release(&kmem.lock);
    80000bbc:	00013517          	auipc	a0,0x13
    80000bc0:	0dc50513          	addi	a0,a0,220 # 80013c98 <kmem>
    80000bc4:	10e000ef          	jal	80000cd2 <release>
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
}
    80000bdc:	60a2                	ld	ra,8(sp)
    80000bde:	6402                	ld	s0,0(sp)
    80000be0:	0141                	addi	sp,sp,16
    80000be2:	8082                	ret

0000000080000be4 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000be4:	411c                	lw	a5,0(a0)
    80000be6:	e399                	bnez	a5,80000bec <holding+0x8>
    80000be8:	4501                	li	a0,0
  return r;
}
    80000bea:	8082                	ret
{
    80000bec:	1101                	addi	sp,sp,-32
    80000bee:	ec06                	sd	ra,24(sp)
    80000bf0:	e822                	sd	s0,16(sp)
    80000bf2:	e426                	sd	s1,8(sp)
    80000bf4:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000bf6:	691c                	ld	a5,16(a0)
    80000bf8:	84be                	mv	s1,a5
    80000bfa:	565000ef          	jal	8000195e <mycpu>
    80000bfe:	40a48533          	sub	a0,s1,a0
    80000c02:	00153513          	seqz	a0,a0
}
    80000c06:	60e2                	ld	ra,24(sp)
    80000c08:	6442                	ld	s0,16(sp)
    80000c0a:	64a2                	ld	s1,8(sp)
    80000c0c:	6105                	addi	sp,sp,32
    80000c0e:	8082                	ret

0000000080000c10 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000c10:	1101                	addi	sp,sp,-32
    80000c12:	ec06                	sd	ra,24(sp)
    80000c14:	e822                	sd	s0,16(sp)
    80000c16:	e426                	sd	s1,8(sp)
    80000c18:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80000c1a:	100177f3          	csrrci	a5,sstatus,2
    80000c1e:	84be                	mv	s1,a5
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80000c20:	53f000ef          	jal	8000195e <mycpu>
    80000c24:	5d3c                	lw	a5,120(a0)
    80000c26:	cb99                	beqz	a5,80000c3c <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c28:	537000ef          	jal	8000195e <mycpu>
    80000c2c:	5d3c                	lw	a5,120(a0)
    80000c2e:	2785                	addiw	a5,a5,1
    80000c30:	dd3c                	sw	a5,120(a0)
}
    80000c32:	60e2                	ld	ra,24(sp)
    80000c34:	6442                	ld	s0,16(sp)
    80000c36:	64a2                	ld	s1,8(sp)
    80000c38:	6105                	addi	sp,sp,32
    80000c3a:	8082                	ret
    mycpu()->intena = old;
    80000c3c:	523000ef          	jal	8000195e <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80000c40:	0014d793          	srli	a5,s1,0x1
    80000c44:	8b85                	andi	a5,a5,1
    mycpu()->intena = old;
    80000c46:	dd7c                	sw	a5,124(a0)
    80000c48:	b7c5                	j	80000c28 <push_off+0x18>

0000000080000c4a <acquire>:
{
    80000c4a:	1101                	addi	sp,sp,-32
    80000c4c:	ec06                	sd	ra,24(sp)
    80000c4e:	e822                	sd	s0,16(sp)
    80000c50:	e426                	sd	s1,8(sp)
    80000c52:	1000                	addi	s0,sp,32
    80000c54:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c56:	fbbff0ef          	jal	80000c10 <push_off>
  if (holding(lk))
    80000c5a:	8526                	mv	a0,s1
    80000c5c:	f89ff0ef          	jal	80000be4 <holding>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000c60:	4705                	li	a4,1
  if (holding(lk))
    80000c62:	ed11                	bnez	a0,80000c7e <acquire+0x34>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000c64:	87ba                	mv	a5,a4
    80000c66:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c6a:	2781                	sext.w	a5,a5
    80000c6c:	ffe5                	bnez	a5,80000c64 <acquire+0x1a>
  lk->cpu = mycpu();
    80000c6e:	4f1000ef          	jal	8000195e <mycpu>
    80000c72:	e888                	sd	a0,16(s1)
}
    80000c74:	60e2                	ld	ra,24(sp)
    80000c76:	6442                	ld	s0,16(sp)
    80000c78:	64a2                	ld	s1,8(sp)
    80000c7a:	6105                	addi	sp,sp,32
    80000c7c:	8082                	ret
    panic("acquire");
    80000c7e:	00007517          	auipc	a0,0x7
    80000c82:	3ca50513          	addi	a0,a0,970 # 80008048 <etext+0x48>
    80000c86:	bd1ff0ef          	jal	80000856 <panic>

0000000080000c8a <pop_off>:

void
pop_off(void)
{
    80000c8a:	1141                	addi	sp,sp,-16
    80000c8c:	e406                	sd	ra,8(sp)
    80000c8e:	e022                	sd	s0,0(sp)
    80000c90:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c92:	4cd000ef          	jal	8000195e <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80000c96:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c9a:	8b89                	andi	a5,a5,2
  if (intr_get())
    80000c9c:	ef99                	bnez	a5,80000cba <pop_off+0x30>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80000c9e:	5d3c                	lw	a5,120(a0)
    80000ca0:	02f05363          	blez	a5,80000cc6 <pop_off+0x3c>
    panic("pop_off");
  c->noff -= 1;
    80000ca4:	37fd                	addiw	a5,a5,-1
    80000ca6:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80000ca8:	e789                	bnez	a5,80000cb2 <pop_off+0x28>
    80000caa:	5d7c                	lw	a5,124(a0)
    80000cac:	c399                	beqz	a5,80000cb2 <pop_off+0x28>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80000cae:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80000cb2:	60a2                	ld	ra,8(sp)
    80000cb4:	6402                	ld	s0,0(sp)
    80000cb6:	0141                	addi	sp,sp,16
    80000cb8:	8082                	ret
    panic("pop_off - interruptible");
    80000cba:	00007517          	auipc	a0,0x7
    80000cbe:	39650513          	addi	a0,a0,918 # 80008050 <etext+0x50>
    80000cc2:	b95ff0ef          	jal	80000856 <panic>
    panic("pop_off");
    80000cc6:	00007517          	auipc	a0,0x7
    80000cca:	3a250513          	addi	a0,a0,930 # 80008068 <etext+0x68>
    80000cce:	b89ff0ef          	jal	80000856 <panic>

0000000080000cd2 <release>:
{
    80000cd2:	1101                	addi	sp,sp,-32
    80000cd4:	ec06                	sd	ra,24(sp)
    80000cd6:	e822                	sd	s0,16(sp)
    80000cd8:	e426                	sd	s1,8(sp)
    80000cda:	1000                	addi	s0,sp,32
    80000cdc:	84aa                	mv	s1,a0
  if (!holding(lk))
    80000cde:	f07ff0ef          	jal	80000be4 <holding>
    80000ce2:	cd11                	beqz	a0,80000cfe <release+0x2c>
  lk->cpu = 0;
    80000ce4:	0004b823          	sd	zero,16(s1)
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80000ce8:	0310000f          	fence	rw,w
    80000cec:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000cf0:	f9bff0ef          	jal	80000c8a <pop_off>
}
    80000cf4:	60e2                	ld	ra,24(sp)
    80000cf6:	6442                	ld	s0,16(sp)
    80000cf8:	64a2                	ld	s1,8(sp)
    80000cfa:	6105                	addi	sp,sp,32
    80000cfc:	8082                	ret
    panic("release");
    80000cfe:	00007517          	auipc	a0,0x7
    80000d02:	37250513          	addi	a0,a0,882 # 80008070 <etext+0x70>
    80000d06:	b51ff0ef          	jal	80000856 <panic>

0000000080000d0a <memset>:
#include "types.h"

void *
memset(void *dst, int c, uint n)
{
    80000d0a:	1141                	addi	sp,sp,-16
    80000d0c:	e406                	sd	ra,8(sp)
    80000d0e:	e022                	sd	s0,0(sp)
    80000d10:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    80000d12:	ca19                	beqz	a2,80000d28 <memset+0x1e>
    80000d14:	87aa                	mv	a5,a0
    80000d16:	1602                	slli	a2,a2,0x20
    80000d18:	9201                	srli	a2,a2,0x20
    80000d1a:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000d1e:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    80000d22:	0785                	addi	a5,a5,1
    80000d24:	fee79de3          	bne	a5,a4,80000d1e <memset+0x14>
  }
  return dst;
}
    80000d28:	60a2                	ld	ra,8(sp)
    80000d2a:	6402                	ld	s0,0(sp)
    80000d2c:	0141                	addi	sp,sp,16
    80000d2e:	8082                	ret

0000000080000d30 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d30:	1141                	addi	sp,sp,-16
    80000d32:	e406                	sd	ra,8(sp)
    80000d34:	e022                	sd	s0,0(sp)
    80000d36:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while (n-- > 0) {
    80000d38:	c61d                	beqz	a2,80000d66 <memcmp+0x36>
    80000d3a:	1602                	slli	a2,a2,0x20
    80000d3c:	9201                	srli	a2,a2,0x20
    80000d3e:	00c506b3          	add	a3,a0,a2
    if (*s1 != *s2)
    80000d42:	00054783          	lbu	a5,0(a0)
    80000d46:	0005c703          	lbu	a4,0(a1)
    80000d4a:	00e79863          	bne	a5,a4,80000d5a <memcmp+0x2a>
      return *s1 - *s2;
    s1++, s2++;
    80000d4e:	0505                	addi	a0,a0,1
    80000d50:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    80000d52:	fed518e3          	bne	a0,a3,80000d42 <memcmp+0x12>
  }

  return 0;
    80000d56:	4501                	li	a0,0
    80000d58:	a019                	j	80000d5e <memcmp+0x2e>
      return *s1 - *s2;
    80000d5a:	40e7853b          	subw	a0,a5,a4
}
    80000d5e:	60a2                	ld	ra,8(sp)
    80000d60:	6402                	ld	s0,0(sp)
    80000d62:	0141                	addi	sp,sp,16
    80000d64:	8082                	ret
  return 0;
    80000d66:	4501                	li	a0,0
    80000d68:	bfdd                	j	80000d5e <memcmp+0x2e>

0000000080000d6a <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    80000d6a:	1141                	addi	sp,sp,-16
    80000d6c:	e406                	sd	ra,8(sp)
    80000d6e:	e022                	sd	s0,0(sp)
    80000d70:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    80000d72:	c205                	beqz	a2,80000d92 <memmove+0x28>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    80000d74:	02a5e363          	bltu	a1,a0,80000d9a <memmove+0x30>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    80000d78:	1602                	slli	a2,a2,0x20
    80000d7a:	9201                	srli	a2,a2,0x20
    80000d7c:	00c587b3          	add	a5,a1,a2
{
    80000d80:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d82:	0585                	addi	a1,a1,1
    80000d84:	0705                	addi	a4,a4,1
    80000d86:	fff5c683          	lbu	a3,-1(a1)
    80000d8a:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    80000d8e:	feb79ae3          	bne	a5,a1,80000d82 <memmove+0x18>

  return dst;
}
    80000d92:	60a2                	ld	ra,8(sp)
    80000d94:	6402                	ld	s0,0(sp)
    80000d96:	0141                	addi	sp,sp,16
    80000d98:	8082                	ret
  if (s < d && s + n > d) {
    80000d9a:	02061693          	slli	a3,a2,0x20
    80000d9e:	9281                	srli	a3,a3,0x20
    80000da0:	00d58733          	add	a4,a1,a3
    80000da4:	fce57ae3          	bgeu	a0,a4,80000d78 <memmove+0xe>
    d += n;
    80000da8:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    80000daa:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    80000dae:	1782                	slli	a5,a5,0x20
    80000db0:	9381                	srli	a5,a5,0x20
    80000db2:	fff7c793          	not	a5,a5
    80000db6:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000db8:	177d                	addi	a4,a4,-1
    80000dba:	16fd                	addi	a3,a3,-1
    80000dbc:	00074603          	lbu	a2,0(a4)
    80000dc0:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000dc4:	fee79ae3          	bne	a5,a4,80000db8 <memmove+0x4e>
    80000dc8:	b7e9                	j	80000d92 <memmove+0x28>

0000000080000dca <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    80000dca:	1141                	addi	sp,sp,-16
    80000dcc:	e406                	sd	ra,8(sp)
    80000dce:	e022                	sd	s0,0(sp)
    80000dd0:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000dd2:	f99ff0ef          	jal	80000d6a <memmove>
}
    80000dd6:	60a2                	ld	ra,8(sp)
    80000dd8:	6402                	ld	s0,0(sp)
    80000dda:	0141                	addi	sp,sp,16
    80000ddc:	8082                	ret

0000000080000dde <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000dde:	1141                	addi	sp,sp,-16
    80000de0:	e406                	sd	ra,8(sp)
    80000de2:	e022                	sd	s0,0(sp)
    80000de4:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    80000de6:	ce11                	beqz	a2,80000e02 <strncmp+0x24>
    80000de8:	00054783          	lbu	a5,0(a0)
    80000dec:	cf89                	beqz	a5,80000e06 <strncmp+0x28>
    80000dee:	0005c703          	lbu	a4,0(a1)
    80000df2:	00f71a63          	bne	a4,a5,80000e06 <strncmp+0x28>
    n--, p++, q++;
    80000df6:	367d                	addiw	a2,a2,-1
    80000df8:	0505                	addi	a0,a0,1
    80000dfa:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    80000dfc:	f675                	bnez	a2,80000de8 <strncmp+0xa>
  if (n == 0)
    return 0;
    80000dfe:	4501                	li	a0,0
    80000e00:	a801                	j	80000e10 <strncmp+0x32>
    80000e02:	4501                	li	a0,0
    80000e04:	a031                	j	80000e10 <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    80000e06:	00054503          	lbu	a0,0(a0)
    80000e0a:	0005c783          	lbu	a5,0(a1)
    80000e0e:	9d1d                	subw	a0,a0,a5
}
    80000e10:	60a2                	ld	ra,8(sp)
    80000e12:	6402                	ld	s0,0(sp)
    80000e14:	0141                	addi	sp,sp,16
    80000e16:	8082                	ret

0000000080000e18 <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    80000e18:	1141                	addi	sp,sp,-16
    80000e1a:	e406                	sd	ra,8(sp)
    80000e1c:	e022                	sd	s0,0(sp)
    80000e1e:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    80000e20:	87aa                	mv	a5,a0
    80000e22:	a011                	j	80000e26 <strncpy+0xe>
    80000e24:	8636                	mv	a2,a3
    80000e26:	02c05863          	blez	a2,80000e56 <strncpy+0x3e>
    80000e2a:	fff6069b          	addiw	a3,a2,-1
    80000e2e:	8836                	mv	a6,a3
    80000e30:	0785                	addi	a5,a5,1
    80000e32:	0005c703          	lbu	a4,0(a1)
    80000e36:	fee78fa3          	sb	a4,-1(a5)
    80000e3a:	0585                	addi	a1,a1,1
    80000e3c:	f765                	bnez	a4,80000e24 <strncpy+0xc>
    ;
  while (n-- > 0)
    80000e3e:	873e                	mv	a4,a5
    80000e40:	01005b63          	blez	a6,80000e56 <strncpy+0x3e>
    80000e44:	9fb1                	addw	a5,a5,a2
    80000e46:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000e48:	0705                	addi	a4,a4,1
    80000e4a:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    80000e4e:	40e786bb          	subw	a3,a5,a4
    80000e52:	fed04be3          	bgtz	a3,80000e48 <strncpy+0x30>
  return os;
}
    80000e56:	60a2                	ld	ra,8(sp)
    80000e58:	6402                	ld	s0,0(sp)
    80000e5a:	0141                	addi	sp,sp,16
    80000e5c:	8082                	ret

0000000080000e5e <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    80000e5e:	1141                	addi	sp,sp,-16
    80000e60:	e406                	sd	ra,8(sp)
    80000e62:	e022                	sd	s0,0(sp)
    80000e64:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    80000e66:	02c05363          	blez	a2,80000e8c <safestrcpy+0x2e>
    80000e6a:	fff6069b          	addiw	a3,a2,-1
    80000e6e:	1682                	slli	a3,a3,0x20
    80000e70:	9281                	srli	a3,a3,0x20
    80000e72:	96ae                	add	a3,a3,a1
    80000e74:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    80000e76:	00d58963          	beq	a1,a3,80000e88 <safestrcpy+0x2a>
    80000e7a:	0585                	addi	a1,a1,1
    80000e7c:	0785                	addi	a5,a5,1
    80000e7e:	fff5c703          	lbu	a4,-1(a1)
    80000e82:	fee78fa3          	sb	a4,-1(a5)
    80000e86:	fb65                	bnez	a4,80000e76 <safestrcpy+0x18>
    ;
  *s = 0;
    80000e88:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e8c:	60a2                	ld	ra,8(sp)
    80000e8e:	6402                	ld	s0,0(sp)
    80000e90:	0141                	addi	sp,sp,16
    80000e92:	8082                	ret

0000000080000e94 <strlen>:

int
strlen(const char *s)
{
    80000e94:	1141                	addi	sp,sp,-16
    80000e96:	e406                	sd	ra,8(sp)
    80000e98:	e022                	sd	s0,0(sp)
    80000e9a:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    80000e9c:	00054783          	lbu	a5,0(a0)
    80000ea0:	cf91                	beqz	a5,80000ebc <strlen+0x28>
    80000ea2:	00150793          	addi	a5,a0,1
    80000ea6:	86be                	mv	a3,a5
    80000ea8:	0785                	addi	a5,a5,1
    80000eaa:	fff7c703          	lbu	a4,-1(a5)
    80000eae:	ff65                	bnez	a4,80000ea6 <strlen+0x12>
    80000eb0:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    80000eb4:	60a2                	ld	ra,8(sp)
    80000eb6:	6402                	ld	s0,0(sp)
    80000eb8:	0141                	addi	sp,sp,16
    80000eba:	8082                	ret
  for (n = 0; s[n]; n++)
    80000ebc:	4501                	li	a0,0
    80000ebe:	bfdd                	j	80000eb4 <strlen+0x20>

0000000080000ec0 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000ec0:	1141                	addi	sp,sp,-16
    80000ec2:	e406                	sd	ra,8(sp)
    80000ec4:	e022                	sd	s0,0(sp)
    80000ec6:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80000ec8:	283000ef          	jal	8000194a <cpuid>
    rtc_init();         // real-time clock driver (Module 6)
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000ecc:	0000b717          	auipc	a4,0xb
    80000ed0:	cd470713          	addi	a4,a4,-812 # 8000bba0 <started>
  if (cpuid() == 0) {
    80000ed4:	c51d                	beqz	a0,80000f02 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000ed6:	431c                	lw	a5,0(a4)
    80000ed8:	0230000f          	fence	r,rw
    80000edc:	2781                	sext.w	a5,a5
    80000ede:	dfe5                	beqz	a5,80000ed6 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000ee0:	26b000ef          	jal	8000194a <cpuid>
    80000ee4:	85aa                	mv	a1,a0
    80000ee6:	00007517          	auipc	a0,0x7
    80000eea:	1b250513          	addi	a0,a0,434 # 80008098 <etext+0x98>
    80000eee:	e3eff0ef          	jal	8000052c <printk>
    kvminithart();  // turn on paging
    80000ef2:	08e000ef          	jal	80000f80 <kvminithart>
    trapinithart(); // install kernel trap vector
    80000ef6:	025010ef          	jal	8000271a <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000efa:	6ef040ef          	jal	80005de8 <plicinithart>
  }

  scheduler();
    80000efe:	729000ef          	jal	80001e26 <scheduler>
    consoleinit();
    80000f02:	d2eff0ef          	jal	80000430 <consoleinit>
    klog_init();
    80000f06:	133050ef          	jal	80006838 <klog_init>
    printkinit();
    80000f0a:	989ff0ef          	jal	80000892 <printkinit>
    printk("\n");
    80000f0e:	00007517          	auipc	a0,0x7
    80000f12:	16a50513          	addi	a0,a0,362 # 80008078 <etext+0x78>
    80000f16:	e16ff0ef          	jal	8000052c <printk>
    printk("xv6 kernel is booting\n");
    80000f1a:	00007517          	auipc	a0,0x7
    80000f1e:	16650513          	addi	a0,a0,358 # 80008080 <etext+0x80>
    80000f22:	e0aff0ef          	jal	8000052c <printk>
    printk("\n");
    80000f26:	00007517          	auipc	a0,0x7
    80000f2a:	15250513          	addi	a0,a0,338 # 80008078 <etext+0x78>
    80000f2e:	dfeff0ef          	jal	8000052c <printk>
    kinit();            // physical page allocator
    80000f32:	c0bff0ef          	jal	80000b3c <kinit>
    kvminit();          // create kernel page table
    80000f36:	2e6000ef          	jal	8000121c <kvminit>
    kvminithart();      // turn on paging
    80000f3a:	046000ef          	jal	80000f80 <kvminithart>
    procinit();         // process table
    80000f3e:	15b000ef          	jal	80001898 <procinit>
    trapinit();         // trap vectors
    80000f42:	7b4010ef          	jal	800026f6 <trapinit>
    trapinithart();     // install kernel trap vector
    80000f46:	7d4010ef          	jal	8000271a <trapinithart>
    plicinit();         // set up interrupt controller
    80000f4a:	685040ef          	jal	80005dce <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000f4e:	69b040ef          	jal	80005de8 <plicinithart>
    binit();            // buffer cache
    80000f52:	010020ef          	jal	80002f62 <binit>
    iinit();            // inode table
    80000f56:	562020ef          	jal	800034b8 <iinit>
    fileinit();         // file table
    80000f5a:	618030ef          	jal	80004572 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f5e:	781040ef          	jal	80005ede <virtio_disk_init>
    shminit();          // shared memory table
    80000f62:	424050ef          	jal	80006386 <shminit>
    rtc_init();         // real-time clock driver (Module 6)
    80000f66:	443050ef          	jal	80006ba8 <rtc_init>
    userinit();         // first user process
    80000f6a:	509000ef          	jal	80001c72 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000f6e:	0000b797          	auipc	a5,0xb
    80000f72:	c3278793          	addi	a5,a5,-974 # 8000bba0 <started>
    80000f76:	4705                	li	a4,1
    80000f78:	0310000f          	fence	rw,w
    80000f7c:	c398                	sw	a4,0(a5)
    80000f7e:	b741                	j	80000efe <main+0x3e>

0000000080000f80 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000f80:	1141                	addi	sp,sp,-16
    80000f82:	e406                	sd	ra,8(sp)
    80000f84:	e022                	sd	s0,0(sp)
    80000f86:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f88:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000f8c:	0000b797          	auipc	a5,0xb
    80000f90:	c1c7b783          	ld	a5,-996(a5) # 8000bba8 <kernel_pagetable>
    80000f94:	83b1                	srli	a5,a5,0xc
    80000f96:	577d                	li	a4,-1
    80000f98:	177e                	slli	a4,a4,0x3f
    80000f9a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    80000f9c:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000fa0:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000fa4:	60a2                	ld	ra,8(sp)
    80000fa6:	6402                	ld	s0,0(sp)
    80000fa8:	0141                	addi	sp,sp,16
    80000faa:	8082                	ret

0000000080000fac <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000fac:	7139                	addi	sp,sp,-64
    80000fae:	fc06                	sd	ra,56(sp)
    80000fb0:	f822                	sd	s0,48(sp)
    80000fb2:	f426                	sd	s1,40(sp)
    80000fb4:	f04a                	sd	s2,32(sp)
    80000fb6:	ec4e                	sd	s3,24(sp)
    80000fb8:	e852                	sd	s4,16(sp)
    80000fba:	e456                	sd	s5,8(sp)
    80000fbc:	e05a                	sd	s6,0(sp)
    80000fbe:	0080                	addi	s0,sp,64
    80000fc0:	84aa                	mv	s1,a0
    80000fc2:	89ae                	mv	s3,a1
    80000fc4:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    80000fc6:	57fd                	li	a5,-1
    80000fc8:	83e9                	srli	a5,a5,0x1a
    80000fca:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80000fcc:	4ab1                	li	s5,12
  if (va >= MAXVA)
    80000fce:	04b7e263          	bltu	a5,a1,80001012 <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80000fd2:	0149d933          	srl	s2,s3,s4
    80000fd6:	1ff97913          	andi	s2,s2,511
    80000fda:	090e                	slli	s2,s2,0x3
    80000fdc:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80000fde:	00093483          	ld	s1,0(s2)
    80000fe2:	0014f793          	andi	a5,s1,1
    80000fe6:	cf85                	beqz	a5,8000101e <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000fe8:	80a9                	srli	s1,s1,0xa
    80000fea:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--) {
    80000fec:	3a5d                	addiw	s4,s4,-9
    80000fee:	ff5a12e3          	bne	s4,s5,80000fd2 <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80000ff2:	00c9d513          	srli	a0,s3,0xc
    80000ff6:	1ff57513          	andi	a0,a0,511
    80000ffa:	050e                	slli	a0,a0,0x3
    80000ffc:	9526                	add	a0,a0,s1
}
    80000ffe:	70e2                	ld	ra,56(sp)
    80001000:	7442                	ld	s0,48(sp)
    80001002:	74a2                	ld	s1,40(sp)
    80001004:	7902                	ld	s2,32(sp)
    80001006:	69e2                	ld	s3,24(sp)
    80001008:	6a42                	ld	s4,16(sp)
    8000100a:	6aa2                	ld	s5,8(sp)
    8000100c:	6b02                	ld	s6,0(sp)
    8000100e:	6121                	addi	sp,sp,64
    80001010:	8082                	ret
    panic("walk");
    80001012:	00007517          	auipc	a0,0x7
    80001016:	09e50513          	addi	a0,a0,158 # 800080b0 <etext+0xb0>
    8000101a:	83dff0ef          	jal	80000856 <panic>
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    8000101e:	020b0263          	beqz	s6,80001042 <walk+0x96>
    80001022:	b4fff0ef          	jal	80000b70 <kalloc>
    80001026:	84aa                	mv	s1,a0
    80001028:	d979                	beqz	a0,80000ffe <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    8000102a:	6605                	lui	a2,0x1
    8000102c:	4581                	li	a1,0
    8000102e:	cddff0ef          	jal	80000d0a <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001032:	00c4d793          	srli	a5,s1,0xc
    80001036:	07aa                	slli	a5,a5,0xa
    80001038:	0017e793          	ori	a5,a5,1
    8000103c:	00f93023          	sd	a5,0(s2)
    80001040:	b775                	j	80000fec <walk+0x40>
        return 0;
    80001042:	4501                	li	a0,0
    80001044:	bf6d                	j	80000ffe <walk+0x52>

0000000080001046 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    80001046:	57fd                	li	a5,-1
    80001048:	83e9                	srli	a5,a5,0x1a
    8000104a:	00b7f463          	bgeu	a5,a1,80001052 <walkaddr+0xc>
    return 0;
    8000104e:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001050:	8082                	ret
{
    80001052:	1141                	addi	sp,sp,-16
    80001054:	e406                	sd	ra,8(sp)
    80001056:	e022                	sd	s0,0(sp)
    80001058:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    8000105a:	4601                	li	a2,0
    8000105c:	f51ff0ef          	jal	80000fac <walk>
  if (pte == 0)
    80001060:	c901                	beqz	a0,80001070 <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    80001062:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    80001064:	0117f693          	andi	a3,a5,17
    80001068:	4745                	li	a4,17
    return 0;
    8000106a:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    8000106c:	00e68663          	beq	a3,a4,80001078 <walkaddr+0x32>
}
    80001070:	60a2                	ld	ra,8(sp)
    80001072:	6402                	ld	s0,0(sp)
    80001074:	0141                	addi	sp,sp,16
    80001076:	8082                	ret
  pa = PTE2PA(*pte);
    80001078:	83a9                	srli	a5,a5,0xa
    8000107a:	00c79513          	slli	a0,a5,0xc
  return pa;
    8000107e:	bfcd                	j	80001070 <walkaddr+0x2a>

0000000080001080 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001080:	715d                	addi	sp,sp,-80
    80001082:	e486                	sd	ra,72(sp)
    80001084:	e0a2                	sd	s0,64(sp)
    80001086:	fc26                	sd	s1,56(sp)
    80001088:	f84a                	sd	s2,48(sp)
    8000108a:	f44e                	sd	s3,40(sp)
    8000108c:	f052                	sd	s4,32(sp)
    8000108e:	ec56                	sd	s5,24(sp)
    80001090:	e85a                	sd	s6,16(sp)
    80001092:	e45e                	sd	s7,8(sp)
    80001094:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80001096:	03459793          	slli	a5,a1,0x34
    8000109a:	eba1                	bnez	a5,800010ea <mappages+0x6a>
    8000109c:	8a2a                	mv	s4,a0
    8000109e:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    800010a0:	03461793          	slli	a5,a2,0x34
    800010a4:	eba9                	bnez	a5,800010f6 <mappages+0x76>
    panic("mappages: size not aligned");

  if (size == 0)
    800010a6:	ce31                	beqz	a2,80001102 <mappages+0x82>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    800010a8:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    800010ac:	80060613          	addi	a2,a2,-2048
    800010b0:	00b60933          	add	s2,a2,a1
  a = va;
    800010b4:	84ae                	mv	s1,a1
  for (;;) {
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010b6:	4b05                	li	s6,1
    800010b8:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    800010bc:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010be:	865a                	mv	a2,s6
    800010c0:	85a6                	mv	a1,s1
    800010c2:	8552                	mv	a0,s4
    800010c4:	ee9ff0ef          	jal	80000fac <walk>
    800010c8:	c929                	beqz	a0,8000111a <mappages+0x9a>
    if (*pte & PTE_V)
    800010ca:	611c                	ld	a5,0(a0)
    800010cc:	8b85                	andi	a5,a5,1
    800010ce:	e3a1                	bnez	a5,8000110e <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800010d0:	013487b3          	add	a5,s1,s3
    800010d4:	83b1                	srli	a5,a5,0xc
    800010d6:	07aa                	slli	a5,a5,0xa
    800010d8:	0157e7b3          	or	a5,a5,s5
    800010dc:	0017e793          	ori	a5,a5,1
    800010e0:	e11c                	sd	a5,0(a0)
    if (a == last)
    800010e2:	05248863          	beq	s1,s2,80001132 <mappages+0xb2>
    a += PGSIZE;
    800010e6:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010e8:	bfd9                	j	800010be <mappages+0x3e>
    panic("mappages: va not aligned");
    800010ea:	00007517          	auipc	a0,0x7
    800010ee:	fce50513          	addi	a0,a0,-50 # 800080b8 <etext+0xb8>
    800010f2:	f64ff0ef          	jal	80000856 <panic>
    panic("mappages: size not aligned");
    800010f6:	00007517          	auipc	a0,0x7
    800010fa:	fe250513          	addi	a0,a0,-30 # 800080d8 <etext+0xd8>
    800010fe:	f58ff0ef          	jal	80000856 <panic>
    panic("mappages: size");
    80001102:	00007517          	auipc	a0,0x7
    80001106:	ff650513          	addi	a0,a0,-10 # 800080f8 <etext+0xf8>
    8000110a:	f4cff0ef          	jal	80000856 <panic>
      panic("mappages: remap");
    8000110e:	00007517          	auipc	a0,0x7
    80001112:	ffa50513          	addi	a0,a0,-6 # 80008108 <etext+0x108>
    80001116:	f40ff0ef          	jal	80000856 <panic>
      return -1;
    8000111a:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    8000111c:	60a6                	ld	ra,72(sp)
    8000111e:	6406                	ld	s0,64(sp)
    80001120:	74e2                	ld	s1,56(sp)
    80001122:	7942                	ld	s2,48(sp)
    80001124:	79a2                	ld	s3,40(sp)
    80001126:	7a02                	ld	s4,32(sp)
    80001128:	6ae2                	ld	s5,24(sp)
    8000112a:	6b42                	ld	s6,16(sp)
    8000112c:	6ba2                	ld	s7,8(sp)
    8000112e:	6161                	addi	sp,sp,80
    80001130:	8082                	ret
  return 0;
    80001132:	4501                	li	a0,0
    80001134:	b7e5                	j	8000111c <mappages+0x9c>

0000000080001136 <kvmmap>:
{
    80001136:	1141                	addi	sp,sp,-16
    80001138:	e406                	sd	ra,8(sp)
    8000113a:	e022                	sd	s0,0(sp)
    8000113c:	0800                	addi	s0,sp,16
    8000113e:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001140:	86b2                	mv	a3,a2
    80001142:	863e                	mv	a2,a5
    80001144:	f3dff0ef          	jal	80001080 <mappages>
    80001148:	e509                	bnez	a0,80001152 <kvmmap+0x1c>
}
    8000114a:	60a2                	ld	ra,8(sp)
    8000114c:	6402                	ld	s0,0(sp)
    8000114e:	0141                	addi	sp,sp,16
    80001150:	8082                	ret
    panic("kvmmap");
    80001152:	00007517          	auipc	a0,0x7
    80001156:	fc650513          	addi	a0,a0,-58 # 80008118 <etext+0x118>
    8000115a:	efcff0ef          	jal	80000856 <panic>

000000008000115e <kvmmake>:
{
    8000115e:	1101                	addi	sp,sp,-32
    80001160:	ec06                	sd	ra,24(sp)
    80001162:	e822                	sd	s0,16(sp)
    80001164:	e426                	sd	s1,8(sp)
    80001166:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    80001168:	a09ff0ef          	jal	80000b70 <kalloc>
    8000116c:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    8000116e:	6605                	lui	a2,0x1
    80001170:	4581                	li	a1,0
    80001172:	b99ff0ef          	jal	80000d0a <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001176:	4719                	li	a4,6
    80001178:	6685                	lui	a3,0x1
    8000117a:	10000637          	lui	a2,0x10000
    8000117e:	85b2                	mv	a1,a2
    80001180:	8526                	mv	a0,s1
    80001182:	fb5ff0ef          	jal	80001136 <kvmmap>
  kvmmap(kpgtbl, RTC_MMIO_BASE, RTC_MMIO_BASE, PGSIZE, PTE_R | PTE_W);
    80001186:	4719                	li	a4,6
    80001188:	6685                	lui	a3,0x1
    8000118a:	00101637          	lui	a2,0x101
    8000118e:	85b2                	mv	a1,a2
    80001190:	8526                	mv	a0,s1
    80001192:	fa5ff0ef          	jal	80001136 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001196:	4719                	li	a4,6
    80001198:	6685                	lui	a3,0x1
    8000119a:	10001637          	lui	a2,0x10001
    8000119e:	85b2                	mv	a1,a2
    800011a0:	8526                	mv	a0,s1
    800011a2:	f95ff0ef          	jal	80001136 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800011a6:	4719                	li	a4,6
    800011a8:	040006b7          	lui	a3,0x4000
    800011ac:	0c000637          	lui	a2,0xc000
    800011b0:	85b2                	mv	a1,a2
    800011b2:	8526                	mv	a0,s1
    800011b4:	f83ff0ef          	jal	80001136 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    800011b8:	4729                	li	a4,10
    800011ba:	80007697          	auipc	a3,0x80007
    800011be:	e4668693          	addi	a3,a3,-442 # 8000 <_entry-0x7fff8000>
    800011c2:	4605                	li	a2,1
    800011c4:	067e                	slli	a2,a2,0x1f
    800011c6:	85b2                	mv	a1,a2
    800011c8:	8526                	mv	a0,s1
    800011ca:	f6dff0ef          	jal	80001136 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    800011ce:	4719                	li	a4,6
    800011d0:	00007697          	auipc	a3,0x7
    800011d4:	e3068693          	addi	a3,a3,-464 # 80008000 <etext>
    800011d8:	47c5                	li	a5,17
    800011da:	07ee                	slli	a5,a5,0x1b
    800011dc:	40d786b3          	sub	a3,a5,a3
    800011e0:	00007617          	auipc	a2,0x7
    800011e4:	e2060613          	addi	a2,a2,-480 # 80008000 <etext>
    800011e8:	85b2                	mv	a1,a2
    800011ea:	8526                	mv	a0,s1
    800011ec:	f4bff0ef          	jal	80001136 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800011f0:	4729                	li	a4,10
    800011f2:	6685                	lui	a3,0x1
    800011f4:	00006617          	auipc	a2,0x6
    800011f8:	e0c60613          	addi	a2,a2,-500 # 80007000 <_trampoline>
    800011fc:	040005b7          	lui	a1,0x4000
    80001200:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001202:	05b2                	slli	a1,a1,0xc
    80001204:	8526                	mv	a0,s1
    80001206:	f31ff0ef          	jal	80001136 <kvmmap>
  proc_mapstacks(kpgtbl);
    8000120a:	8526                	mv	a0,s1
    8000120c:	5ec000ef          	jal	800017f8 <proc_mapstacks>
}
    80001210:	8526                	mv	a0,s1
    80001212:	60e2                	ld	ra,24(sp)
    80001214:	6442                	ld	s0,16(sp)
    80001216:	64a2                	ld	s1,8(sp)
    80001218:	6105                	addi	sp,sp,32
    8000121a:	8082                	ret

000000008000121c <kvminit>:
{
    8000121c:	1141                	addi	sp,sp,-16
    8000121e:	e406                	sd	ra,8(sp)
    80001220:	e022                	sd	s0,0(sp)
    80001222:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80001224:	f3bff0ef          	jal	8000115e <kvmmake>
    80001228:	0000b797          	auipc	a5,0xb
    8000122c:	98a7b023          	sd	a0,-1664(a5) # 8000bba8 <kernel_pagetable>
}
    80001230:	60a2                	ld	ra,8(sp)
    80001232:	6402                	ld	s0,0(sp)
    80001234:	0141                	addi	sp,sp,16
    80001236:	8082                	ret

0000000080001238 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001238:	1101                	addi	sp,sp,-32
    8000123a:	ec06                	sd	ra,24(sp)
    8000123c:	e822                	sd	s0,16(sp)
    8000123e:	e426                	sd	s1,8(sp)
    80001240:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    80001242:	92fff0ef          	jal	80000b70 <kalloc>
    80001246:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001248:	c509                	beqz	a0,80001252 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000124a:	6605                	lui	a2,0x1
    8000124c:	4581                	li	a1,0
    8000124e:	abdff0ef          	jal	80000d0a <memset>
  return pagetable;
}
    80001252:	8526                	mv	a0,s1
    80001254:	60e2                	ld	ra,24(sp)
    80001256:	6442                	ld	s0,16(sp)
    80001258:	64a2                	ld	s1,8(sp)
    8000125a:	6105                	addi	sp,sp,32
    8000125c:	8082                	ret

000000008000125e <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    8000125e:	7139                	addi	sp,sp,-64
    80001260:	fc06                	sd	ra,56(sp)
    80001262:	f822                	sd	s0,48(sp)
    80001264:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80001266:	03459793          	slli	a5,a1,0x34
    8000126a:	e38d                	bnez	a5,8000128c <uvmunmap+0x2e>
    8000126c:	f04a                	sd	s2,32(sp)
    8000126e:	ec4e                	sd	s3,24(sp)
    80001270:	e852                	sd	s4,16(sp)
    80001272:	e456                	sd	s5,8(sp)
    80001274:	e05a                	sd	s6,0(sp)
    80001276:	8a2a                	mv	s4,a0
    80001278:	892e                	mv	s2,a1
    8000127a:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    8000127c:	0632                	slli	a2,a2,0xc
    8000127e:	00b609b3          	add	s3,a2,a1
    80001282:	6b05                	lui	s6,0x1
    80001284:	0535f963          	bgeu	a1,s3,800012d6 <uvmunmap+0x78>
    80001288:	f426                	sd	s1,40(sp)
    8000128a:	a015                	j	800012ae <uvmunmap+0x50>
    8000128c:	f426                	sd	s1,40(sp)
    8000128e:	f04a                	sd	s2,32(sp)
    80001290:	ec4e                	sd	s3,24(sp)
    80001292:	e852                	sd	s4,16(sp)
    80001294:	e456                	sd	s5,8(sp)
    80001296:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    80001298:	00007517          	auipc	a0,0x7
    8000129c:	e8850513          	addi	a0,a0,-376 # 80008120 <etext+0x120>
    800012a0:	db6ff0ef          	jal	80000856 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    800012a4:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800012a8:	995a                	add	s2,s2,s6
    800012aa:	03397563          	bgeu	s2,s3,800012d4 <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    800012ae:	4601                	li	a2,0
    800012b0:	85ca                	mv	a1,s2
    800012b2:	8552                	mv	a0,s4
    800012b4:	cf9ff0ef          	jal	80000fac <walk>
    800012b8:	84aa                	mv	s1,a0
    800012ba:	d57d                	beqz	a0,800012a8 <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    800012bc:	611c                	ld	a5,0(a0)
    800012be:	0017f713          	andi	a4,a5,1
    800012c2:	d37d                	beqz	a4,800012a8 <uvmunmap+0x4a>
    if (do_free) {
    800012c4:	fe0a80e3          	beqz	s5,800012a4 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    800012c8:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    800012ca:	00c79513          	slli	a0,a5,0xc
    800012ce:	fbaff0ef          	jal	80000a88 <kfree>
    800012d2:	bfc9                	j	800012a4 <uvmunmap+0x46>
    800012d4:	74a2                	ld	s1,40(sp)
    800012d6:	7902                	ld	s2,32(sp)
    800012d8:	69e2                	ld	s3,24(sp)
    800012da:	6a42                	ld	s4,16(sp)
    800012dc:	6aa2                	ld	s5,8(sp)
    800012de:	6b02                	ld	s6,0(sp)
  }
}
    800012e0:	70e2                	ld	ra,56(sp)
    800012e2:	7442                	ld	s0,48(sp)
    800012e4:	6121                	addi	sp,sp,64
    800012e6:	8082                	ret

00000000800012e8 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800012e8:	1101                	addi	sp,sp,-32
    800012ea:	ec06                	sd	ra,24(sp)
    800012ec:	e822                	sd	s0,16(sp)
    800012ee:	e426                	sd	s1,8(sp)
    800012f0:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    800012f2:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    800012f4:	00b67d63          	bgeu	a2,a1,8000130e <uvmdealloc+0x26>
    800012f8:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    800012fa:	6785                	lui	a5,0x1
    800012fc:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012fe:	00f60733          	add	a4,a2,a5
    80001302:	76fd                	lui	a3,0xfffff
    80001304:	8f75                	and	a4,a4,a3
    80001306:	97ae                	add	a5,a5,a1
    80001308:	8ff5                	and	a5,a5,a3
    8000130a:	00f76863          	bltu	a4,a5,8000131a <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    8000130e:	8526                	mv	a0,s1
    80001310:	60e2                	ld	ra,24(sp)
    80001312:	6442                	ld	s0,16(sp)
    80001314:	64a2                	ld	s1,8(sp)
    80001316:	6105                	addi	sp,sp,32
    80001318:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    8000131a:	8f99                	sub	a5,a5,a4
    8000131c:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000131e:	4685                	li	a3,1
    80001320:	0007861b          	sext.w	a2,a5
    80001324:	85ba                	mv	a1,a4
    80001326:	f39ff0ef          	jal	8000125e <uvmunmap>
    8000132a:	b7d5                	j	8000130e <uvmdealloc+0x26>

000000008000132c <uvmalloc>:
  if (newsz < oldsz)
    8000132c:	0ab66163          	bltu	a2,a1,800013ce <uvmalloc+0xa2>
{
    80001330:	715d                	addi	sp,sp,-80
    80001332:	e486                	sd	ra,72(sp)
    80001334:	e0a2                	sd	s0,64(sp)
    80001336:	f84a                	sd	s2,48(sp)
    80001338:	f052                	sd	s4,32(sp)
    8000133a:	ec56                	sd	s5,24(sp)
    8000133c:	e45e                	sd	s7,8(sp)
    8000133e:	0880                	addi	s0,sp,80
    80001340:	8aaa                	mv	s5,a0
    80001342:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001344:	6785                	lui	a5,0x1
    80001346:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001348:	95be                	add	a1,a1,a5
    8000134a:	77fd                	lui	a5,0xfffff
    8000134c:	00f5f933          	and	s2,a1,a5
    80001350:	8bca                	mv	s7,s2
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001352:	08c97063          	bgeu	s2,a2,800013d2 <uvmalloc+0xa6>
    80001356:	fc26                	sd	s1,56(sp)
    80001358:	f44e                	sd	s3,40(sp)
    8000135a:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    8000135c:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    8000135e:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80001362:	80fff0ef          	jal	80000b70 <kalloc>
    80001366:	84aa                	mv	s1,a0
    if (mem == 0) {
    80001368:	c50d                	beqz	a0,80001392 <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    8000136a:	864e                	mv	a2,s3
    8000136c:	4581                	li	a1,0
    8000136e:	99dff0ef          	jal	80000d0a <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001372:	875a                	mv	a4,s6
    80001374:	86a6                	mv	a3,s1
    80001376:	864e                	mv	a2,s3
    80001378:	85ca                	mv	a1,s2
    8000137a:	8556                	mv	a0,s5
    8000137c:	d05ff0ef          	jal	80001080 <mappages>
    80001380:	e915                	bnez	a0,800013b4 <uvmalloc+0x88>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001382:	994e                	add	s2,s2,s3
    80001384:	fd496fe3          	bltu	s2,s4,80001362 <uvmalloc+0x36>
  return newsz;
    80001388:	8552                	mv	a0,s4
    8000138a:	74e2                	ld	s1,56(sp)
    8000138c:	79a2                	ld	s3,40(sp)
    8000138e:	6b42                	ld	s6,16(sp)
    80001390:	a811                	j	800013a4 <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    80001392:	865e                	mv	a2,s7
    80001394:	85ca                	mv	a1,s2
    80001396:	8556                	mv	a0,s5
    80001398:	f51ff0ef          	jal	800012e8 <uvmdealloc>
      return 0;
    8000139c:	4501                	li	a0,0
    8000139e:	74e2                	ld	s1,56(sp)
    800013a0:	79a2                	ld	s3,40(sp)
    800013a2:	6b42                	ld	s6,16(sp)
}
    800013a4:	60a6                	ld	ra,72(sp)
    800013a6:	6406                	ld	s0,64(sp)
    800013a8:	7942                	ld	s2,48(sp)
    800013aa:	7a02                	ld	s4,32(sp)
    800013ac:	6ae2                	ld	s5,24(sp)
    800013ae:	6ba2                	ld	s7,8(sp)
    800013b0:	6161                	addi	sp,sp,80
    800013b2:	8082                	ret
      kfree(mem);
    800013b4:	8526                	mv	a0,s1
    800013b6:	ed2ff0ef          	jal	80000a88 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800013ba:	865e                	mv	a2,s7
    800013bc:	85ca                	mv	a1,s2
    800013be:	8556                	mv	a0,s5
    800013c0:	f29ff0ef          	jal	800012e8 <uvmdealloc>
      return 0;
    800013c4:	4501                	li	a0,0
    800013c6:	74e2                	ld	s1,56(sp)
    800013c8:	79a2                	ld	s3,40(sp)
    800013ca:	6b42                	ld	s6,16(sp)
    800013cc:	bfe1                	j	800013a4 <uvmalloc+0x78>
    return oldsz;
    800013ce:	852e                	mv	a0,a1
}
    800013d0:	8082                	ret
  return newsz;
    800013d2:	8532                	mv	a0,a2
    800013d4:	bfc1                	j	800013a4 <uvmalloc+0x78>

00000000800013d6 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800013d6:	7179                	addi	sp,sp,-48
    800013d8:	f406                	sd	ra,40(sp)
    800013da:	f022                	sd	s0,32(sp)
    800013dc:	ec26                	sd	s1,24(sp)
    800013de:	e84a                	sd	s2,16(sp)
    800013e0:	e44e                	sd	s3,8(sp)
    800013e2:	1800                	addi	s0,sp,48
    800013e4:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    800013e6:	84aa                	mv	s1,a0
    800013e8:	6905                	lui	s2,0x1
    800013ea:	992a                	add	s2,s2,a0
    800013ec:	a811                	j	80001400 <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if (pte & PTE_V) {
      panic("freewalk: leaf");
    800013ee:	00007517          	auipc	a0,0x7
    800013f2:	d4a50513          	addi	a0,a0,-694 # 80008138 <etext+0x138>
    800013f6:	c60ff0ef          	jal	80000856 <panic>
  for (int i = 0; i < 512; i++) {
    800013fa:	04a1                	addi	s1,s1,8
    800013fc:	03248163          	beq	s1,s2,8000141e <freewalk+0x48>
    pte_t pte = pagetable[i];
    80001400:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001402:	0017f713          	andi	a4,a5,1
    80001406:	db75                	beqz	a4,800013fa <freewalk+0x24>
    80001408:	00e7f713          	andi	a4,a5,14
    8000140c:	f36d                	bnez	a4,800013ee <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    8000140e:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001410:	00c79513          	slli	a0,a5,0xc
    80001414:	fc3ff0ef          	jal	800013d6 <freewalk>
      pagetable[i] = 0;
    80001418:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    8000141c:	bff9                	j	800013fa <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
    8000141e:	854e                	mv	a0,s3
    80001420:	e68ff0ef          	jal	80000a88 <kfree>
}
    80001424:	70a2                	ld	ra,40(sp)
    80001426:	7402                	ld	s0,32(sp)
    80001428:	64e2                	ld	s1,24(sp)
    8000142a:	6942                	ld	s2,16(sp)
    8000142c:	69a2                	ld	s3,8(sp)
    8000142e:	6145                	addi	sp,sp,48
    80001430:	8082                	ret

0000000080001432 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001432:	1101                	addi	sp,sp,-32
    80001434:	ec06                	sd	ra,24(sp)
    80001436:	e822                	sd	s0,16(sp)
    80001438:	e426                	sd	s1,8(sp)
    8000143a:	1000                	addi	s0,sp,32
    8000143c:	84aa                	mv	s1,a0
  if (sz > 0)
    8000143e:	e989                	bnez	a1,80001450 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    80001440:	8526                	mv	a0,s1
    80001442:	f95ff0ef          	jal	800013d6 <freewalk>
}
    80001446:	60e2                	ld	ra,24(sp)
    80001448:	6442                	ld	s0,16(sp)
    8000144a:	64a2                	ld	s1,8(sp)
    8000144c:	6105                	addi	sp,sp,32
    8000144e:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    80001450:	6785                	lui	a5,0x1
    80001452:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001454:	95be                	add	a1,a1,a5
    80001456:	4685                	li	a3,1
    80001458:	00c5d613          	srli	a2,a1,0xc
    8000145c:	4581                	li	a1,0
    8000145e:	e01ff0ef          	jal	8000125e <uvmunmap>
    80001462:	bff9                	j	80001440 <uvmfree+0xe>

0000000080001464 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    80001464:	ca59                	beqz	a2,800014fa <uvmcopy+0x96>
{
    80001466:	715d                	addi	sp,sp,-80
    80001468:	e486                	sd	ra,72(sp)
    8000146a:	e0a2                	sd	s0,64(sp)
    8000146c:	fc26                	sd	s1,56(sp)
    8000146e:	f84a                	sd	s2,48(sp)
    80001470:	f44e                	sd	s3,40(sp)
    80001472:	f052                	sd	s4,32(sp)
    80001474:	ec56                	sd	s5,24(sp)
    80001476:	e85a                	sd	s6,16(sp)
    80001478:	e45e                	sd	s7,8(sp)
    8000147a:	0880                	addi	s0,sp,80
    8000147c:	8b2a                	mv	s6,a0
    8000147e:	8bae                	mv	s7,a1
    80001480:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    80001482:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    80001484:	6a05                	lui	s4,0x1
    80001486:	a021                	j	8000148e <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    80001488:	94d2                	add	s1,s1,s4
    8000148a:	0554fc63          	bgeu	s1,s5,800014e2 <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    8000148e:	4601                	li	a2,0
    80001490:	85a6                	mv	a1,s1
    80001492:	855a                	mv	a0,s6
    80001494:	b19ff0ef          	jal	80000fac <walk>
    80001498:	d965                	beqz	a0,80001488 <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    8000149a:	00053983          	ld	s3,0(a0)
    8000149e:	0019f793          	andi	a5,s3,1
    800014a2:	d3fd                	beqz	a5,80001488 <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    800014a4:	eccff0ef          	jal	80000b70 <kalloc>
    800014a8:	892a                	mv	s2,a0
    800014aa:	c11d                	beqz	a0,800014d0 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    800014ac:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    800014b0:	8652                	mv	a2,s4
    800014b2:	05b2                	slli	a1,a1,0xc
    800014b4:	8b7ff0ef          	jal	80000d6a <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    800014b8:	3ff9f713          	andi	a4,s3,1023
    800014bc:	86ca                	mv	a3,s2
    800014be:	8652                	mv	a2,s4
    800014c0:	85a6                	mv	a1,s1
    800014c2:	855e                	mv	a0,s7
    800014c4:	bbdff0ef          	jal	80001080 <mappages>
    800014c8:	d161                	beqz	a0,80001488 <uvmcopy+0x24>
      kfree(mem);
    800014ca:	854a                	mv	a0,s2
    800014cc:	dbcff0ef          	jal	80000a88 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800014d0:	4685                	li	a3,1
    800014d2:	00c4d613          	srli	a2,s1,0xc
    800014d6:	4581                	li	a1,0
    800014d8:	855e                	mv	a0,s7
    800014da:	d85ff0ef          	jal	8000125e <uvmunmap>
  return -1;
    800014de:	557d                	li	a0,-1
    800014e0:	a011                	j	800014e4 <uvmcopy+0x80>
  return 0;
    800014e2:	4501                	li	a0,0
}
    800014e4:	60a6                	ld	ra,72(sp)
    800014e6:	6406                	ld	s0,64(sp)
    800014e8:	74e2                	ld	s1,56(sp)
    800014ea:	7942                	ld	s2,48(sp)
    800014ec:	79a2                	ld	s3,40(sp)
    800014ee:	7a02                	ld	s4,32(sp)
    800014f0:	6ae2                	ld	s5,24(sp)
    800014f2:	6b42                	ld	s6,16(sp)
    800014f4:	6ba2                	ld	s7,8(sp)
    800014f6:	6161                	addi	sp,sp,80
    800014f8:	8082                	ret
  return 0;
    800014fa:	4501                	li	a0,0
}
    800014fc:	8082                	ret

00000000800014fe <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800014fe:	1141                	addi	sp,sp,-16
    80001500:	e406                	sd	ra,8(sp)
    80001502:	e022                	sd	s0,0(sp)
    80001504:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    80001506:	4601                	li	a2,0
    80001508:	aa5ff0ef          	jal	80000fac <walk>
  if (pte == 0)
    8000150c:	c901                	beqz	a0,8000151c <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    8000150e:	611c                	ld	a5,0(a0)
    80001510:	9bbd                	andi	a5,a5,-17
    80001512:	e11c                	sd	a5,0(a0)
}
    80001514:	60a2                	ld	ra,8(sp)
    80001516:	6402                	ld	s0,0(sp)
    80001518:	0141                	addi	sp,sp,16
    8000151a:	8082                	ret
    panic("uvmclear");
    8000151c:	00007517          	auipc	a0,0x7
    80001520:	c2c50513          	addi	a0,a0,-980 # 80008148 <etext+0x148>
    80001524:	b32ff0ef          	jal	80000856 <panic>

0000000080001528 <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    80001528:	1141                	addi	sp,sp,-16
    8000152a:	e406                	sd	ra,8(sp)
    8000152c:	e022                	sd	s0,0(sp)
    8000152e:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001530:	4601                	li	a2,0
    80001532:	a7bff0ef          	jal	80000fac <walk>
  if (pte == 0) {
    80001536:	c119                	beqz	a0,8000153c <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V) {
    80001538:	6108                	ld	a0,0(a0)
    8000153a:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    8000153c:	60a2                	ld	ra,8(sp)
    8000153e:	6402                	ld	s0,0(sp)
    80001540:	0141                	addi	sp,sp,16
    80001542:	8082                	ret

0000000080001544 <vmfault>:
{
    80001544:	7179                	addi	sp,sp,-48
    80001546:	f406                	sd	ra,40(sp)
    80001548:	f022                	sd	s0,32(sp)
    8000154a:	e052                	sd	s4,0(sp)
    8000154c:	1800                	addi	s0,sp,48
    return 0;
    8000154e:	4a01                	li	s4,0
  if (va >= psz)
    80001550:	00b66863          	bltu	a2,a1,80001560 <vmfault+0x1c>
}
    80001554:	8552                	mv	a0,s4
    80001556:	70a2                	ld	ra,40(sp)
    80001558:	7402                	ld	s0,32(sp)
    8000155a:	6a02                	ld	s4,0(sp)
    8000155c:	6145                	addi	sp,sp,48
    8000155e:	8082                	ret
    80001560:	ec26                	sd	s1,24(sp)
    80001562:	e44e                	sd	s3,8(sp)
    80001564:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    80001566:	77fd                	lui	a5,0xfffff
    80001568:	00f679b3          	and	s3,a2,a5
  if (ismapped(pagetable, va)) {
    8000156c:	85ce                	mv	a1,s3
    8000156e:	fbbff0ef          	jal	80001528 <ismapped>
    return 0;
    80001572:	4a01                	li	s4,0
  if (ismapped(pagetable, va)) {
    80001574:	c501                	beqz	a0,8000157c <vmfault+0x38>
    80001576:	64e2                	ld	s1,24(sp)
    80001578:	69a2                	ld	s3,8(sp)
    8000157a:	bfe9                	j	80001554 <vmfault+0x10>
    8000157c:	e84a                	sd	s2,16(sp)
  mem = (uint64)kalloc();
    8000157e:	df2ff0ef          	jal	80000b70 <kalloc>
    80001582:	892a                	mv	s2,a0
  if (mem == 0)
    80001584:	c915                	beqz	a0,800015b8 <vmfault+0x74>
  mem = (uint64)kalloc();
    80001586:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    80001588:	6605                	lui	a2,0x1
    8000158a:	4581                	li	a1,0
    8000158c:	f7eff0ef          	jal	80000d0a <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    80001590:	4759                	li	a4,22
    80001592:	86ca                	mv	a3,s2
    80001594:	6605                	lui	a2,0x1
    80001596:	85ce                	mv	a1,s3
    80001598:	8526                	mv	a0,s1
    8000159a:	ae7ff0ef          	jal	80001080 <mappages>
    8000159e:	e509                	bnez	a0,800015a8 <vmfault+0x64>
    800015a0:	64e2                	ld	s1,24(sp)
    800015a2:	6942                	ld	s2,16(sp)
    800015a4:	69a2                	ld	s3,8(sp)
    800015a6:	b77d                	j	80001554 <vmfault+0x10>
    kfree((void *)mem);
    800015a8:	854a                	mv	a0,s2
    800015aa:	cdeff0ef          	jal	80000a88 <kfree>
    return 0;
    800015ae:	4a01                	li	s4,0
    800015b0:	64e2                	ld	s1,24(sp)
    800015b2:	6942                	ld	s2,16(sp)
    800015b4:	69a2                	ld	s3,8(sp)
    800015b6:	bf79                	j	80001554 <vmfault+0x10>
    800015b8:	64e2                	ld	s1,24(sp)
    800015ba:	6942                	ld	s2,16(sp)
    800015bc:	69a2                	ld	s3,8(sp)
    800015be:	bf59                	j	80001554 <vmfault+0x10>

00000000800015c0 <copyout>:
  while (len > 0) {
    800015c0:	cf49                	beqz	a4,8000165a <copyout+0x9a>
{
    800015c2:	7159                	addi	sp,sp,-112
    800015c4:	f486                	sd	ra,104(sp)
    800015c6:	f0a2                	sd	s0,96(sp)
    800015c8:	eca6                	sd	s1,88(sp)
    800015ca:	e8ca                	sd	s2,80(sp)
    800015cc:	e4ce                	sd	s3,72(sp)
    800015ce:	e0d2                	sd	s4,64(sp)
    800015d0:	fc56                	sd	s5,56(sp)
    800015d2:	f85a                	sd	s6,48(sp)
    800015d4:	f45e                	sd	s7,40(sp)
    800015d6:	f062                	sd	s8,32(sp)
    800015d8:	ec66                	sd	s9,24(sp)
    800015da:	e86a                	sd	s10,16(sp)
    800015dc:	e46e                	sd	s11,8(sp)
    800015de:	1880                	addi	s0,sp,112
    800015e0:	8baa                	mv	s7,a0
    800015e2:	8dae                	mv	s11,a1
    800015e4:	8a32                	mv	s4,a2
    800015e6:	8b36                	mv	s6,a3
    800015e8:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    800015ea:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    800015ec:	5cfd                	li	s9,-1
    800015ee:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    800015f2:	6c05                	lui	s8,0x1
    800015f4:	a005                	j	80001614 <copyout+0x54>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    800015f6:	409a0533          	sub	a0,s4,s1
    800015fa:	0009061b          	sext.w	a2,s2
    800015fe:	85da                	mv	a1,s6
    80001600:	954e                	add	a0,a0,s3
    80001602:	f68ff0ef          	jal	80000d6a <memmove>
    len -= n;
    80001606:	412a8ab3          	sub	s5,s5,s2
    src += n;
    8000160a:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    8000160c:	01848a33          	add	s4,s1,s8
  while (len > 0) {
    80001610:	040a8363          	beqz	s5,80001656 <copyout+0x96>
    va0 = PGROUNDDOWN(dstva);
    80001614:	01aa74b3          	and	s1,s4,s10
    if (va0 >= MAXVA)
    80001618:	049ce363          	bltu	s9,s1,8000165e <copyout+0x9e>
    pa0 = walkaddr(pagetable, va0);
    8000161c:	85a6                	mv	a1,s1
    8000161e:	855e                	mv	a0,s7
    80001620:	a27ff0ef          	jal	80001046 <walkaddr>
    80001624:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    80001626:	e909                	bnez	a0,80001638 <copyout+0x78>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    80001628:	4681                	li	a3,0
    8000162a:	8626                	mv	a2,s1
    8000162c:	85ee                	mv	a1,s11
    8000162e:	855e                	mv	a0,s7
    80001630:	f15ff0ef          	jal	80001544 <vmfault>
    80001634:	89aa                	mv	s3,a0
    80001636:	c521                	beqz	a0,8000167e <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    80001638:	4601                	li	a2,0
    8000163a:	85a6                	mv	a1,s1
    8000163c:	855e                	mv	a0,s7
    8000163e:	96fff0ef          	jal	80000fac <walk>
    if ((*pte & PTE_W) == 0)
    80001642:	611c                	ld	a5,0(a0)
    80001644:	8b91                	andi	a5,a5,4
    80001646:	cf95                	beqz	a5,80001682 <copyout+0xc2>
    n = PGSIZE - (dstva - va0);
    80001648:	41448933          	sub	s2,s1,s4
    8000164c:	9962                	add	s2,s2,s8
    if (n > len)
    8000164e:	fb2af4e3          	bgeu	s5,s2,800015f6 <copyout+0x36>
    80001652:	8956                	mv	s2,s5
    80001654:	b74d                	j	800015f6 <copyout+0x36>
  return 0;
    80001656:	4501                	li	a0,0
    80001658:	a021                	j	80001660 <copyout+0xa0>
    8000165a:	4501                	li	a0,0
}
    8000165c:	8082                	ret
      return -1;
    8000165e:	557d                	li	a0,-1
}
    80001660:	70a6                	ld	ra,104(sp)
    80001662:	7406                	ld	s0,96(sp)
    80001664:	64e6                	ld	s1,88(sp)
    80001666:	6946                	ld	s2,80(sp)
    80001668:	69a6                	ld	s3,72(sp)
    8000166a:	6a06                	ld	s4,64(sp)
    8000166c:	7ae2                	ld	s5,56(sp)
    8000166e:	7b42                	ld	s6,48(sp)
    80001670:	7ba2                	ld	s7,40(sp)
    80001672:	7c02                	ld	s8,32(sp)
    80001674:	6ce2                	ld	s9,24(sp)
    80001676:	6d42                	ld	s10,16(sp)
    80001678:	6da2                	ld	s11,8(sp)
    8000167a:	6165                	addi	sp,sp,112
    8000167c:	8082                	ret
        return -1;
    8000167e:	557d                	li	a0,-1
    80001680:	b7c5                	j	80001660 <copyout+0xa0>
      return -1;
    80001682:	557d                	li	a0,-1
    80001684:	bff1                	j	80001660 <copyout+0xa0>

0000000080001686 <copyin>:
  while (len > 0) {
    80001686:	cf41                	beqz	a4,8000171e <copyin+0x98>
{
    80001688:	711d                	addi	sp,sp,-96
    8000168a:	ec86                	sd	ra,88(sp)
    8000168c:	e8a2                	sd	s0,80(sp)
    8000168e:	e4a6                	sd	s1,72(sp)
    80001690:	e0ca                	sd	s2,64(sp)
    80001692:	fc4e                	sd	s3,56(sp)
    80001694:	f852                	sd	s4,48(sp)
    80001696:	f456                	sd	s5,40(sp)
    80001698:	f05a                	sd	s6,32(sp)
    8000169a:	ec5e                	sd	s7,24(sp)
    8000169c:	e862                	sd	s8,16(sp)
    8000169e:	e466                	sd	s9,8(sp)
    800016a0:	e06a                	sd	s10,0(sp)
    800016a2:	1080                	addi	s0,sp,96
    800016a4:	8baa                	mv	s7,a0
    800016a6:	8cae                	mv	s9,a1
    800016a8:	8ab2                	mv	s5,a2
    800016aa:	8936                	mv	s2,a3
    800016ac:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    800016ae:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016b0:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    800016b2:	6b05                	lui	s6,0x1
    800016b4:	a035                	j	800016e0 <copyin+0x5a>
    800016b6:	412984b3          	sub	s1,s3,s2
    800016ba:	94da                	add	s1,s1,s6
    if (n > len)
    800016bc:	009a7363          	bgeu	s4,s1,800016c2 <copyin+0x3c>
    800016c0:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800016c2:	413905b3          	sub	a1,s2,s3
    800016c6:	0004861b          	sext.w	a2,s1
    800016ca:	95aa                	add	a1,a1,a0
    800016cc:	8556                	mv	a0,s5
    800016ce:	e9cff0ef          	jal	80000d6a <memmove>
    len -= n;
    800016d2:	409a0a33          	sub	s4,s4,s1
    dst += n;
    800016d6:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    800016d8:	01698933          	add	s2,s3,s6
  while (len > 0) {
    800016dc:	020a0263          	beqz	s4,80001700 <copyin+0x7a>
    va0 = PGROUNDDOWN(srcva);
    800016e0:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    800016e4:	85ce                	mv	a1,s3
    800016e6:	855e                	mv	a0,s7
    800016e8:	95fff0ef          	jal	80001046 <walkaddr>
    if (pa0 == 0) {
    800016ec:	f569                	bnez	a0,800016b6 <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016ee:	86ea                	mv	a3,s10
    800016f0:	864e                	mv	a2,s3
    800016f2:	85e6                	mv	a1,s9
    800016f4:	855e                	mv	a0,s7
    800016f6:	e4fff0ef          	jal	80001544 <vmfault>
    800016fa:	fd55                	bnez	a0,800016b6 <copyin+0x30>
        return -1;
    800016fc:	557d                	li	a0,-1
    800016fe:	a011                	j	80001702 <copyin+0x7c>
  return 0;
    80001700:	4501                	li	a0,0
}
    80001702:	60e6                	ld	ra,88(sp)
    80001704:	6446                	ld	s0,80(sp)
    80001706:	64a6                	ld	s1,72(sp)
    80001708:	6906                	ld	s2,64(sp)
    8000170a:	79e2                	ld	s3,56(sp)
    8000170c:	7a42                	ld	s4,48(sp)
    8000170e:	7aa2                	ld	s5,40(sp)
    80001710:	7b02                	ld	s6,32(sp)
    80001712:	6be2                	ld	s7,24(sp)
    80001714:	6c42                	ld	s8,16(sp)
    80001716:	6ca2                	ld	s9,8(sp)
    80001718:	6d02                	ld	s10,0(sp)
    8000171a:	6125                	addi	sp,sp,96
    8000171c:	8082                	ret
  return 0;
    8000171e:	4501                	li	a0,0
}
    80001720:	8082                	ret

0000000080001722 <copyinstr>:
  while (got_null == 0 && max > 0) {
    80001722:	c769                	beqz	a4,800017ec <copyinstr+0xca>
{
    80001724:	711d                	addi	sp,sp,-96
    80001726:	ec86                	sd	ra,88(sp)
    80001728:	e8a2                	sd	s0,80(sp)
    8000172a:	e4a6                	sd	s1,72(sp)
    8000172c:	e0ca                	sd	s2,64(sp)
    8000172e:	fc4e                	sd	s3,56(sp)
    80001730:	f852                	sd	s4,48(sp)
    80001732:	f456                	sd	s5,40(sp)
    80001734:	f05a                	sd	s6,32(sp)
    80001736:	ec5e                	sd	s7,24(sp)
    80001738:	e862                	sd	s8,16(sp)
    8000173a:	e466                	sd	s9,8(sp)
    8000173c:	1080                	addi	s0,sp,96
    8000173e:	8b2a                	mv	s6,a0
    80001740:	8c2e                	mv	s8,a1
    80001742:	89b2                	mv	s3,a2
    80001744:	84b6                	mv	s1,a3
    80001746:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80001748:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    8000174a:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    8000174c:	6a85                	lui	s5,0x1
    8000174e:	a881                	j	8000179e <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001750:	86e6                	mv	a3,s9
    80001752:	864a                	mv	a2,s2
    80001754:	85e2                	mv	a1,s8
    80001756:	855a                	mv	a0,s6
    80001758:	dedff0ef          	jal	80001544 <vmfault>
    8000175c:	e921                	bnez	a0,800017ac <copyinstr+0x8a>
        return -1;
    8000175e:	557d                	li	a0,-1
    80001760:	a801                	j	80001770 <copyinstr+0x4e>
        *dst = '\0';
    80001762:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffd7c50>
        got_null = 1;
    80001766:	4785                	li	a5,1
  if (got_null) {
    80001768:	0017c793          	xori	a5,a5,1
    8000176c:	40f0053b          	negw	a0,a5
}
    80001770:	60e6                	ld	ra,88(sp)
    80001772:	6446                	ld	s0,80(sp)
    80001774:	64a6                	ld	s1,72(sp)
    80001776:	6906                	ld	s2,64(sp)
    80001778:	79e2                	ld	s3,56(sp)
    8000177a:	7a42                	ld	s4,48(sp)
    8000177c:	7aa2                	ld	s5,40(sp)
    8000177e:	7b02                	ld	s6,32(sp)
    80001780:	6be2                	ld	s7,24(sp)
    80001782:	6c42                	ld	s8,16(sp)
    80001784:	6ca2                	ld	s9,8(sp)
    80001786:	6125                	addi	sp,sp,96
    80001788:	8082                	ret
    8000178a:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    8000178e:	974e                	add	a4,a4,s3
      --max;
    80001790:	40b70a33          	sub	s4,a4,a1
    srcva = va0 + PGSIZE;
    80001794:	015904b3          	add	s1,s2,s5
  while (got_null == 0 && max > 0) {
    80001798:	04e58463          	beq	a1,a4,800017e0 <copyinstr+0xbe>
{
    8000179c:	89be                	mv	s3,a5
    va0 = PGROUNDDOWN(srcva);
    8000179e:	0174f933          	and	s2,s1,s7
    pa0 = walkaddr(pagetable, va0);
    800017a2:	85ca                	mv	a1,s2
    800017a4:	855a                	mv	a0,s6
    800017a6:	8a1ff0ef          	jal	80001046 <walkaddr>
    if (pa0 == 0) {
    800017aa:	d15d                	beqz	a0,80001750 <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    800017ac:	40990633          	sub	a2,s2,s1
    800017b0:	9656                	add	a2,a2,s5
    if (n > max)
    800017b2:	00ca7363          	bgeu	s4,a2,800017b8 <copyinstr+0x96>
    800017b6:	8652                	mv	a2,s4
    while (n > 0) {
    800017b8:	c615                	beqz	a2,800017e4 <copyinstr+0xc2>
    char *p = (char *)(pa0 + (srcva - va0));
    800017ba:	412484b3          	sub	s1,s1,s2
    800017be:	94aa                	add	s1,s1,a0
    800017c0:	87ce                	mv	a5,s3
      if (*p == '\0') {
    800017c2:	413484b3          	sub	s1,s1,s3
    while (n > 0) {
    800017c6:	964e                	add	a2,a2,s3
    800017c8:	85be                	mv	a1,a5
      if (*p == '\0') {
    800017ca:	00f48733          	add	a4,s1,a5
    800017ce:	00074683          	lbu	a3,0(a4)
    800017d2:	dac1                	beqz	a3,80001762 <copyinstr+0x40>
        *dst = *p;
    800017d4:	00d78023          	sb	a3,0(a5)
      dst++;
    800017d8:	0785                	addi	a5,a5,1
    while (n > 0) {
    800017da:	fec797e3          	bne	a5,a2,800017c8 <copyinstr+0xa6>
    800017de:	b775                	j	8000178a <copyinstr+0x68>
    800017e0:	4781                	li	a5,0
    800017e2:	b759                	j	80001768 <copyinstr+0x46>
    srcva = va0 + PGSIZE;
    800017e4:	6485                	lui	s1,0x1
    800017e6:	94ca                	add	s1,s1,s2
    800017e8:	87ce                	mv	a5,s3
    800017ea:	bf4d                	j	8000179c <copyinstr+0x7a>
  int got_null = 0;
    800017ec:	4781                	li	a5,0
  if (got_null) {
    800017ee:	0017c793          	xori	a5,a5,1
    800017f2:	40f0053b          	negw	a0,a5
}
    800017f6:	8082                	ret

00000000800017f8 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800017f8:	715d                	addi	sp,sp,-80
    800017fa:	e486                	sd	ra,72(sp)
    800017fc:	e0a2                	sd	s0,64(sp)
    800017fe:	fc26                	sd	s1,56(sp)
    80001800:	f84a                	sd	s2,48(sp)
    80001802:	f44e                	sd	s3,40(sp)
    80001804:	f052                	sd	s4,32(sp)
    80001806:	ec56                	sd	s5,24(sp)
    80001808:	e85a                	sd	s6,16(sp)
    8000180a:	e45e                	sd	s7,8(sp)
    8000180c:	e062                	sd	s8,0(sp)
    8000180e:	0880                	addi	s0,sp,80
    80001810:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80001812:	00013497          	auipc	s1,0x13
    80001816:	8d648493          	addi	s1,s1,-1834 # 800140e8 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    8000181a:	8c26                	mv	s8,s1
    8000181c:	684be7b7          	lui	a5,0x684be
    80001820:	a1378793          	addi	a5,a5,-1517 # 684bda13 <_entry-0x17b425ed>
    80001824:	425ed937          	lui	s2,0x425ed
    80001828:	0906                	slli	s2,s2,0x1
    8000182a:	12f90913          	addi	s2,s2,303 # 425ed12f <_entry-0x3da12ed1>
    8000182e:	1902                	slli	s2,s2,0x20
    80001830:	993e                	add	s2,s2,a5
    80001832:	040009b7          	lui	s3,0x4000
    80001836:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001838:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000183a:	4b99                	li	s7,6
    8000183c:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    8000183e:	00019a97          	auipc	s5,0x19
    80001842:	4aaa8a93          	addi	s5,s5,1194 # 8001ace8 <tickslock>
    char *pa = kalloc();
    80001846:	b2aff0ef          	jal	80000b70 <kalloc>
    8000184a:	862a                	mv	a2,a0
    if (pa == 0)
    8000184c:	c121                	beqz	a0,8000188c <proc_mapstacks+0x94>
    uint64 va = KSTACK((int)(p - proc));
    8000184e:	418485b3          	sub	a1,s1,s8
    80001852:	8591                	srai	a1,a1,0x4
    80001854:	032585b3          	mul	a1,a1,s2
    80001858:	05b6                	slli	a1,a1,0xd
    8000185a:	6789                	lui	a5,0x2
    8000185c:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000185e:	875e                	mv	a4,s7
    80001860:	86da                	mv	a3,s6
    80001862:	40b985b3          	sub	a1,s3,a1
    80001866:	8552                	mv	a0,s4
    80001868:	8cfff0ef          	jal	80001136 <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000186c:	1b048493          	addi	s1,s1,432
    80001870:	fd549be3          	bne	s1,s5,80001846 <proc_mapstacks+0x4e>
  }
}
    80001874:	60a6                	ld	ra,72(sp)
    80001876:	6406                	ld	s0,64(sp)
    80001878:	74e2                	ld	s1,56(sp)
    8000187a:	7942                	ld	s2,48(sp)
    8000187c:	79a2                	ld	s3,40(sp)
    8000187e:	7a02                	ld	s4,32(sp)
    80001880:	6ae2                	ld	s5,24(sp)
    80001882:	6b42                	ld	s6,16(sp)
    80001884:	6ba2                	ld	s7,8(sp)
    80001886:	6c02                	ld	s8,0(sp)
    80001888:	6161                	addi	sp,sp,80
    8000188a:	8082                	ret
      panic("kalloc");
    8000188c:	00007517          	auipc	a0,0x7
    80001890:	8cc50513          	addi	a0,a0,-1844 # 80008158 <etext+0x158>
    80001894:	fc3fe0ef          	jal	80000856 <panic>

0000000080001898 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001898:	7139                	addi	sp,sp,-64
    8000189a:	fc06                	sd	ra,56(sp)
    8000189c:	f822                	sd	s0,48(sp)
    8000189e:	f426                	sd	s1,40(sp)
    800018a0:	f04a                	sd	s2,32(sp)
    800018a2:	ec4e                	sd	s3,24(sp)
    800018a4:	e852                	sd	s4,16(sp)
    800018a6:	e456                	sd	s5,8(sp)
    800018a8:	e05a                	sd	s6,0(sp)
    800018aa:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    800018ac:	00007597          	auipc	a1,0x7
    800018b0:	8b458593          	addi	a1,a1,-1868 # 80008160 <etext+0x160>
    800018b4:	00012517          	auipc	a0,0x12
    800018b8:	40450513          	addi	a0,a0,1028 # 80013cb8 <pid_lock>
    800018bc:	b0eff0ef          	jal	80000bca <initlock>
  initlock(&wait_lock, "wait_lock");
    800018c0:	00007597          	auipc	a1,0x7
    800018c4:	8a858593          	addi	a1,a1,-1880 # 80008168 <etext+0x168>
    800018c8:	00012517          	auipc	a0,0x12
    800018cc:	40850513          	addi	a0,a0,1032 # 80013cd0 <wait_lock>
    800018d0:	afaff0ef          	jal	80000bca <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    800018d4:	00013497          	auipc	s1,0x13
    800018d8:	81448493          	addi	s1,s1,-2028 # 800140e8 <proc>
    initlock(&p->lock, "proc");
    800018dc:	00007b17          	auipc	s6,0x7
    800018e0:	89cb0b13          	addi	s6,s6,-1892 # 80008178 <etext+0x178>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    800018e4:	8aa6                	mv	s5,s1
    800018e6:	684be7b7          	lui	a5,0x684be
    800018ea:	a1378793          	addi	a5,a5,-1517 # 684bda13 <_entry-0x17b425ed>
    800018ee:	425ed937          	lui	s2,0x425ed
    800018f2:	0906                	slli	s2,s2,0x1
    800018f4:	12f90913          	addi	s2,s2,303 # 425ed12f <_entry-0x3da12ed1>
    800018f8:	1902                	slli	s2,s2,0x20
    800018fa:	993e                	add	s2,s2,a5
    800018fc:	040009b7          	lui	s3,0x4000
    80001900:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001902:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    80001904:	00019a17          	auipc	s4,0x19
    80001908:	3e4a0a13          	addi	s4,s4,996 # 8001ace8 <tickslock>
    initlock(&p->lock, "proc");
    8000190c:	85da                	mv	a1,s6
    8000190e:	8526                	mv	a0,s1
    80001910:	abaff0ef          	jal	80000bca <initlock>
    p->state = UNUSED;
    80001914:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    80001918:	415487b3          	sub	a5,s1,s5
    8000191c:	8791                	srai	a5,a5,0x4
    8000191e:	032787b3          	mul	a5,a5,s2
    80001922:	07b6                	slli	a5,a5,0xd
    80001924:	6709                	lui	a4,0x2
    80001926:	9fb9                	addw	a5,a5,a4
    80001928:	40f987b3          	sub	a5,s3,a5
    8000192c:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    8000192e:	1b048493          	addi	s1,s1,432
    80001932:	fd449de3          	bne	s1,s4,8000190c <procinit+0x74>
  }
}
    80001936:	70e2                	ld	ra,56(sp)
    80001938:	7442                	ld	s0,48(sp)
    8000193a:	74a2                	ld	s1,40(sp)
    8000193c:	7902                	ld	s2,32(sp)
    8000193e:	69e2                	ld	s3,24(sp)
    80001940:	6a42                	ld	s4,16(sp)
    80001942:	6aa2                	ld	s5,8(sp)
    80001944:	6b02                	ld	s6,0(sp)
    80001946:	6121                	addi	sp,sp,64
    80001948:	8082                	ret

000000008000194a <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    8000194a:	1141                	addi	sp,sp,-16
    8000194c:	e406                	sd	ra,8(sp)
    8000194e:	e022                	sd	s0,0(sp)
    80001950:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    80001952:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001954:	2501                	sext.w	a0,a0
    80001956:	60a2                	ld	ra,8(sp)
    80001958:	6402                	ld	s0,0(sp)
    8000195a:	0141                	addi	sp,sp,16
    8000195c:	8082                	ret

000000008000195e <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    8000195e:	1141                	addi	sp,sp,-16
    80001960:	e406                	sd	ra,8(sp)
    80001962:	e022                	sd	s0,0(sp)
    80001964:	0800                	addi	s0,sp,16
    80001966:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001968:	2781                	sext.w	a5,a5
    8000196a:	079e                	slli	a5,a5,0x7
  return c;
}
    8000196c:	00012517          	auipc	a0,0x12
    80001970:	37c50513          	addi	a0,a0,892 # 80013ce8 <cpus>
    80001974:	953e                	add	a0,a0,a5
    80001976:	60a2                	ld	ra,8(sp)
    80001978:	6402                	ld	s0,0(sp)
    8000197a:	0141                	addi	sp,sp,16
    8000197c:	8082                	ret

000000008000197e <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    8000197e:	1101                	addi	sp,sp,-32
    80001980:	ec06                	sd	ra,24(sp)
    80001982:	e822                	sd	s0,16(sp)
    80001984:	e426                	sd	s1,8(sp)
    80001986:	1000                	addi	s0,sp,32
  push_off();
    80001988:	a88ff0ef          	jal	80000c10 <push_off>
    8000198c:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    8000198e:	2781                	sext.w	a5,a5
    80001990:	079e                	slli	a5,a5,0x7
    80001992:	00012717          	auipc	a4,0x12
    80001996:	32670713          	addi	a4,a4,806 # 80013cb8 <pid_lock>
    8000199a:	97ba                	add	a5,a5,a4
    8000199c:	7b9c                	ld	a5,48(a5)
    8000199e:	84be                	mv	s1,a5
  pop_off();
    800019a0:	aeaff0ef          	jal	80000c8a <pop_off>
  return p;
}
    800019a4:	8526                	mv	a0,s1
    800019a6:	60e2                	ld	ra,24(sp)
    800019a8:	6442                	ld	s0,16(sp)
    800019aa:	64a2                	ld	s1,8(sp)
    800019ac:	6105                	addi	sp,sp,32
    800019ae:	8082                	ret

00000000800019b0 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    800019b0:	7179                	addi	sp,sp,-48
    800019b2:	f406                	sd	ra,40(sp)
    800019b4:	f022                	sd	s0,32(sp)
    800019b6:	ec26                	sd	s1,24(sp)
    800019b8:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    800019ba:	fc5ff0ef          	jal	8000197e <myproc>
    800019be:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    800019c0:	b12ff0ef          	jal	80000cd2 <release>

  if (first) {
    800019c4:	0000a797          	auipc	a5,0xa
    800019c8:	19c7a783          	lw	a5,412(a5) # 8000bb60 <first.1>
    800019cc:	cf85                	beqz	a5,80001a04 <forkret+0x54>
    first = 0;
    800019ce:	0000a797          	auipc	a5,0xa
    800019d2:	1807a923          	sw	zero,402(a5) # 8000bb60 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    800019d6:	4505                	li	a0,1
    800019d8:	06c020ef          	jal	80003a44 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    800019dc:	00006797          	auipc	a5,0x6
    800019e0:	7a478793          	addi	a5,a5,1956 # 80008180 <etext+0x180>
    800019e4:	fcf43823          	sd	a5,-48(s0)
    800019e8:	fc043c23          	sd	zero,-40(s0)
    800019ec:	fd040593          	addi	a1,s0,-48
    800019f0:	853e                	mv	a0,a5
    800019f2:	3f8030ef          	jal	80004dea <kexec>
    800019f6:	6cbc                	ld	a5,88(s1)
    800019f8:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    800019fa:	6cbc                	ld	a5,88(s1)
    800019fc:	7bb8                	ld	a4,112(a5)
    800019fe:	57fd                	li	a5,-1
    80001a00:	02f70d63          	beq	a4,a5,80001a3a <forkret+0x8a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001a04:	533000ef          	jal	80002736 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001a08:	68a8                	ld	a0,80(s1)
    80001a0a:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001a0c:	04000737          	lui	a4,0x4000
    80001a10:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001a12:	0732                	slli	a4,a4,0xc
    80001a14:	00005797          	auipc	a5,0x5
    80001a18:	68878793          	addi	a5,a5,1672 # 8000709c <userret>
    80001a1c:	00005697          	auipc	a3,0x5
    80001a20:	5e468693          	addi	a3,a3,1508 # 80007000 <_trampoline>
    80001a24:	8f95                	sub	a5,a5,a3
    80001a26:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001a28:	577d                	li	a4,-1
    80001a2a:	177e                	slli	a4,a4,0x3f
    80001a2c:	8d59                	or	a0,a0,a4
    80001a2e:	9782                	jalr	a5
}
    80001a30:	70a2                	ld	ra,40(sp)
    80001a32:	7402                	ld	s0,32(sp)
    80001a34:	64e2                	ld	s1,24(sp)
    80001a36:	6145                	addi	sp,sp,48
    80001a38:	8082                	ret
      panic("exec");
    80001a3a:	00006517          	auipc	a0,0x6
    80001a3e:	74e50513          	addi	a0,a0,1870 # 80008188 <etext+0x188>
    80001a42:	e15fe0ef          	jal	80000856 <panic>

0000000080001a46 <allocpid>:
{
    80001a46:	1101                	addi	sp,sp,-32
    80001a48:	ec06                	sd	ra,24(sp)
    80001a4a:	e822                	sd	s0,16(sp)
    80001a4c:	e426                	sd	s1,8(sp)
    80001a4e:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001a50:	00012517          	auipc	a0,0x12
    80001a54:	26850513          	addi	a0,a0,616 # 80013cb8 <pid_lock>
    80001a58:	9f2ff0ef          	jal	80000c4a <acquire>
  pid = nextpid;
    80001a5c:	0000a797          	auipc	a5,0xa
    80001a60:	10878793          	addi	a5,a5,264 # 8000bb64 <nextpid>
    80001a64:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001a66:	0014871b          	addiw	a4,s1,1
    80001a6a:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001a6c:	00012517          	auipc	a0,0x12
    80001a70:	24c50513          	addi	a0,a0,588 # 80013cb8 <pid_lock>
    80001a74:	a5eff0ef          	jal	80000cd2 <release>
}
    80001a78:	8526                	mv	a0,s1
    80001a7a:	60e2                	ld	ra,24(sp)
    80001a7c:	6442                	ld	s0,16(sp)
    80001a7e:	64a2                	ld	s1,8(sp)
    80001a80:	6105                	addi	sp,sp,32
    80001a82:	8082                	ret

0000000080001a84 <proc_pagetable>:
{
    80001a84:	1101                	addi	sp,sp,-32
    80001a86:	ec06                	sd	ra,24(sp)
    80001a88:	e822                	sd	s0,16(sp)
    80001a8a:	e426                	sd	s1,8(sp)
    80001a8c:	e04a                	sd	s2,0(sp)
    80001a8e:	1000                	addi	s0,sp,32
    80001a90:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001a92:	fa6ff0ef          	jal	80001238 <uvmcreate>
    80001a96:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001a98:	cd05                	beqz	a0,80001ad0 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001a9a:	4729                	li	a4,10
    80001a9c:	00005697          	auipc	a3,0x5
    80001aa0:	56468693          	addi	a3,a3,1380 # 80007000 <_trampoline>
    80001aa4:	6605                	lui	a2,0x1
    80001aa6:	040005b7          	lui	a1,0x4000
    80001aaa:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001aac:	05b2                	slli	a1,a1,0xc
    80001aae:	dd2ff0ef          	jal	80001080 <mappages>
    80001ab2:	02054663          	bltz	a0,80001ade <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001ab6:	4719                	li	a4,6
    80001ab8:	05893683          	ld	a3,88(s2)
    80001abc:	6605                	lui	a2,0x1
    80001abe:	020005b7          	lui	a1,0x2000
    80001ac2:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001ac4:	05b6                	slli	a1,a1,0xd
    80001ac6:	8526                	mv	a0,s1
    80001ac8:	db8ff0ef          	jal	80001080 <mappages>
    80001acc:	00054f63          	bltz	a0,80001aea <proc_pagetable+0x66>
}
    80001ad0:	8526                	mv	a0,s1
    80001ad2:	60e2                	ld	ra,24(sp)
    80001ad4:	6442                	ld	s0,16(sp)
    80001ad6:	64a2                	ld	s1,8(sp)
    80001ad8:	6902                	ld	s2,0(sp)
    80001ada:	6105                	addi	sp,sp,32
    80001adc:	8082                	ret
    uvmfree(pagetable, 0);
    80001ade:	4581                	li	a1,0
    80001ae0:	8526                	mv	a0,s1
    80001ae2:	951ff0ef          	jal	80001432 <uvmfree>
    return 0;
    80001ae6:	4481                	li	s1,0
    80001ae8:	b7e5                	j	80001ad0 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001aea:	4681                	li	a3,0
    80001aec:	4605                	li	a2,1
    80001aee:	040005b7          	lui	a1,0x4000
    80001af2:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001af4:	05b2                	slli	a1,a1,0xc
    80001af6:	8526                	mv	a0,s1
    80001af8:	f66ff0ef          	jal	8000125e <uvmunmap>
    uvmfree(pagetable, 0);
    80001afc:	4581                	li	a1,0
    80001afe:	8526                	mv	a0,s1
    80001b00:	933ff0ef          	jal	80001432 <uvmfree>
    return 0;
    80001b04:	4481                	li	s1,0
    80001b06:	b7e9                	j	80001ad0 <proc_pagetable+0x4c>

0000000080001b08 <proc_freepagetable>:
{
    80001b08:	1101                	addi	sp,sp,-32
    80001b0a:	ec06                	sd	ra,24(sp)
    80001b0c:	e822                	sd	s0,16(sp)
    80001b0e:	e426                	sd	s1,8(sp)
    80001b10:	e04a                	sd	s2,0(sp)
    80001b12:	1000                	addi	s0,sp,32
    80001b14:	84aa                	mv	s1,a0
    80001b16:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b18:	4681                	li	a3,0
    80001b1a:	4605                	li	a2,1
    80001b1c:	040005b7          	lui	a1,0x4000
    80001b20:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b22:	05b2                	slli	a1,a1,0xc
    80001b24:	f3aff0ef          	jal	8000125e <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001b28:	4681                	li	a3,0
    80001b2a:	4605                	li	a2,1
    80001b2c:	020005b7          	lui	a1,0x2000
    80001b30:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b32:	05b6                	slli	a1,a1,0xd
    80001b34:	8526                	mv	a0,s1
    80001b36:	f28ff0ef          	jal	8000125e <uvmunmap>
  uvmfree(pagetable, sz);
    80001b3a:	85ca                	mv	a1,s2
    80001b3c:	8526                	mv	a0,s1
    80001b3e:	8f5ff0ef          	jal	80001432 <uvmfree>
}
    80001b42:	60e2                	ld	ra,24(sp)
    80001b44:	6442                	ld	s0,16(sp)
    80001b46:	64a2                	ld	s1,8(sp)
    80001b48:	6902                	ld	s2,0(sp)
    80001b4a:	6105                	addi	sp,sp,32
    80001b4c:	8082                	ret

0000000080001b4e <freeproc>:
{
    80001b4e:	1101                	addi	sp,sp,-32
    80001b50:	ec06                	sd	ra,24(sp)
    80001b52:	e822                	sd	s0,16(sp)
    80001b54:	e426                	sd	s1,8(sp)
    80001b56:	1000                	addi	s0,sp,32
    80001b58:	84aa                	mv	s1,a0
  kshm_exit(p);
    80001b5a:	3f9040ef          	jal	80006752 <kshm_exit>
  if (p->trapframe)
    80001b5e:	6ca8                	ld	a0,88(s1)
    80001b60:	c119                	beqz	a0,80001b66 <freeproc+0x18>
    kfree((void *)p->trapframe);
    80001b62:	f27fe0ef          	jal	80000a88 <kfree>
  p->trapframe = 0;
    80001b66:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001b6a:	68a8                	ld	a0,80(s1)
    80001b6c:	c501                	beqz	a0,80001b74 <freeproc+0x26>
    proc_freepagetable(p->pagetable, p->sz);
    80001b6e:	64ac                	ld	a1,72(s1)
    80001b70:	f99ff0ef          	jal	80001b08 <proc_freepagetable>
  p->pagetable = 0;
    80001b74:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001b78:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001b7c:	0204aa23          	sw	zero,52(s1)
  p->name[0] = 0;
    80001b80:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001b84:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001b88:	0204a423          	sw	zero,40(s1)
  p->paused = 0;
    80001b8c:	0204a623          	sw	zero,44(s1)
  p->xstate = 0;
    80001b90:	0204a823          	sw	zero,48(s1)
  p->state = UNUSED;
    80001b94:	0004ac23          	sw	zero,24(s1)
}
    80001b98:	60e2                	ld	ra,24(sp)
    80001b9a:	6442                	ld	s0,16(sp)
    80001b9c:	64a2                	ld	s1,8(sp)
    80001b9e:	6105                	addi	sp,sp,32
    80001ba0:	8082                	ret

0000000080001ba2 <allocproc>:
{
    80001ba2:	1101                	addi	sp,sp,-32
    80001ba4:	ec06                	sd	ra,24(sp)
    80001ba6:	e822                	sd	s0,16(sp)
    80001ba8:	e426                	sd	s1,8(sp)
    80001baa:	e04a                	sd	s2,0(sp)
    80001bac:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001bae:	00012497          	auipc	s1,0x12
    80001bb2:	53a48493          	addi	s1,s1,1338 # 800140e8 <proc>
    80001bb6:	00019917          	auipc	s2,0x19
    80001bba:	13290913          	addi	s2,s2,306 # 8001ace8 <tickslock>
    acquire(&p->lock);
    80001bbe:	8526                	mv	a0,s1
    80001bc0:	88aff0ef          	jal	80000c4a <acquire>
    if (p->state == UNUSED) {
    80001bc4:	4c9c                	lw	a5,24(s1)
    80001bc6:	cb91                	beqz	a5,80001bda <allocproc+0x38>
      release(&p->lock);
    80001bc8:	8526                	mv	a0,s1
    80001bca:	908ff0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001bce:	1b048493          	addi	s1,s1,432
    80001bd2:	ff2496e3          	bne	s1,s2,80001bbe <allocproc+0x1c>
  return 0;
    80001bd6:	4481                	li	s1,0
    80001bd8:	a0b5                	j	80001c44 <allocproc+0xa2>
  p->pid = allocpid();
    80001bda:	e6dff0ef          	jal	80001a46 <allocpid>
    80001bde:	d8c8                	sw	a0,52(s1)
  p->state = USED;
    80001be0:	4785                	li	a5,1
    80001be2:	cc9c                	sw	a5,24(s1)
  p->paused = 0;
    80001be4:	0204a623          	sw	zero,44(s1)
  p->uid = 0; // Default root identity
    80001be8:	1a04a423          	sw	zero,424(s1)
    p->shm[i].shmid = -1;
    80001bec:	57fd                	li	a5,-1
    80001bee:	16f4a423          	sw	a5,360(s1)
    p->shm[i].va = 0;
    80001bf2:	1604b823          	sd	zero,368(s1)
    p->shm[i].shmid = -1;
    80001bf6:	16f4ac23          	sw	a5,376(s1)
    p->shm[i].va = 0;
    80001bfa:	1804b023          	sd	zero,384(s1)
    p->shm[i].shmid = -1;
    80001bfe:	18f4a423          	sw	a5,392(s1)
    p->shm[i].va = 0;
    80001c02:	1804b823          	sd	zero,400(s1)
    p->shm[i].shmid = -1;
    80001c06:	18f4ac23          	sw	a5,408(s1)
    p->shm[i].va = 0;
    80001c0a:	1a04b023          	sd	zero,416(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001c0e:	f63fe0ef          	jal	80000b70 <kalloc>
    80001c12:	892a                	mv	s2,a0
    80001c14:	eca8                	sd	a0,88(s1)
    80001c16:	cd15                	beqz	a0,80001c52 <allocproc+0xb0>
  p->pagetable = proc_pagetable(p);
    80001c18:	8526                	mv	a0,s1
    80001c1a:	e6bff0ef          	jal	80001a84 <proc_pagetable>
    80001c1e:	892a                	mv	s2,a0
    80001c20:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001c22:	c121                	beqz	a0,80001c62 <allocproc+0xc0>
  memset(&p->context, 0, sizeof(p->context));
    80001c24:	07000613          	li	a2,112
    80001c28:	4581                	li	a1,0
    80001c2a:	06048513          	addi	a0,s1,96
    80001c2e:	8dcff0ef          	jal	80000d0a <memset>
  p->context.ra = (uint64)forkret;
    80001c32:	00000797          	auipc	a5,0x0
    80001c36:	d7e78793          	addi	a5,a5,-642 # 800019b0 <forkret>
    80001c3a:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001c3c:	60bc                	ld	a5,64(s1)
    80001c3e:	6705                	lui	a4,0x1
    80001c40:	97ba                	add	a5,a5,a4
    80001c42:	f4bc                	sd	a5,104(s1)
}
    80001c44:	8526                	mv	a0,s1
    80001c46:	60e2                	ld	ra,24(sp)
    80001c48:	6442                	ld	s0,16(sp)
    80001c4a:	64a2                	ld	s1,8(sp)
    80001c4c:	6902                	ld	s2,0(sp)
    80001c4e:	6105                	addi	sp,sp,32
    80001c50:	8082                	ret
    freeproc(p);
    80001c52:	8526                	mv	a0,s1
    80001c54:	efbff0ef          	jal	80001b4e <freeproc>
    release(&p->lock);
    80001c58:	8526                	mv	a0,s1
    80001c5a:	878ff0ef          	jal	80000cd2 <release>
    return 0;
    80001c5e:	84ca                	mv	s1,s2
    80001c60:	b7d5                	j	80001c44 <allocproc+0xa2>
    freeproc(p);
    80001c62:	8526                	mv	a0,s1
    80001c64:	eebff0ef          	jal	80001b4e <freeproc>
    release(&p->lock);
    80001c68:	8526                	mv	a0,s1
    80001c6a:	868ff0ef          	jal	80000cd2 <release>
    return 0;
    80001c6e:	84ca                	mv	s1,s2
    80001c70:	bfd1                	j	80001c44 <allocproc+0xa2>

0000000080001c72 <userinit>:
{
    80001c72:	1101                	addi	sp,sp,-32
    80001c74:	ec06                	sd	ra,24(sp)
    80001c76:	e822                	sd	s0,16(sp)
    80001c78:	e426                	sd	s1,8(sp)
    80001c7a:	1000                	addi	s0,sp,32
  p = allocproc();
    80001c7c:	f27ff0ef          	jal	80001ba2 <allocproc>
    80001c80:	84aa                	mv	s1,a0
  initproc = p;
    80001c82:	0000a797          	auipc	a5,0xa
    80001c86:	f2a7b723          	sd	a0,-210(a5) # 8000bbb0 <initproc>
  p->cwd = namei("/");
    80001c8a:	00006517          	auipc	a0,0x6
    80001c8e:	50650513          	addi	a0,a0,1286 # 80008190 <etext+0x190>
    80001c92:	310020ef          	jal	80003fa2 <namei>
    80001c96:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001c9a:	478d                	li	a5,3
    80001c9c:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001c9e:	8526                	mv	a0,s1
    80001ca0:	832ff0ef          	jal	80000cd2 <release>
}
    80001ca4:	60e2                	ld	ra,24(sp)
    80001ca6:	6442                	ld	s0,16(sp)
    80001ca8:	64a2                	ld	s1,8(sp)
    80001caa:	6105                	addi	sp,sp,32
    80001cac:	8082                	ret

0000000080001cae <growproc>:
{
    80001cae:	1101                	addi	sp,sp,-32
    80001cb0:	ec06                	sd	ra,24(sp)
    80001cb2:	e822                	sd	s0,16(sp)
    80001cb4:	e426                	sd	s1,8(sp)
    80001cb6:	e04a                	sd	s2,0(sp)
    80001cb8:	1000                	addi	s0,sp,32
    80001cba:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001cbc:	cc3ff0ef          	jal	8000197e <myproc>
    80001cc0:	892a                	mv	s2,a0
  sz = p->sz;
    80001cc2:	652c                	ld	a1,72(a0)
  if (n > 0) {
    80001cc4:	02905963          	blez	s1,80001cf6 <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001cc8:	00b48633          	add	a2,s1,a1
    80001ccc:	020007b7          	lui	a5,0x2000
    80001cd0:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001cd2:	07b6                	slli	a5,a5,0xd
    80001cd4:	02c7ea63          	bltu	a5,a2,80001d08 <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001cd8:	4691                	li	a3,4
    80001cda:	6928                	ld	a0,80(a0)
    80001cdc:	e50ff0ef          	jal	8000132c <uvmalloc>
    80001ce0:	85aa                	mv	a1,a0
    80001ce2:	c50d                	beqz	a0,80001d0c <growproc+0x5e>
  p->sz = sz;
    80001ce4:	04b93423          	sd	a1,72(s2)
  return 0;
    80001ce8:	4501                	li	a0,0
}
    80001cea:	60e2                	ld	ra,24(sp)
    80001cec:	6442                	ld	s0,16(sp)
    80001cee:	64a2                	ld	s1,8(sp)
    80001cf0:	6902                	ld	s2,0(sp)
    80001cf2:	6105                	addi	sp,sp,32
    80001cf4:	8082                	ret
  } else if (n < 0) {
    80001cf6:	fe04d7e3          	bgez	s1,80001ce4 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001cfa:	00b48633          	add	a2,s1,a1
    80001cfe:	6928                	ld	a0,80(a0)
    80001d00:	de8ff0ef          	jal	800012e8 <uvmdealloc>
    80001d04:	85aa                	mv	a1,a0
    80001d06:	bff9                	j	80001ce4 <growproc+0x36>
      return -1;
    80001d08:	557d                	li	a0,-1
    80001d0a:	b7c5                	j	80001cea <growproc+0x3c>
      return -1;
    80001d0c:	557d                	li	a0,-1
    80001d0e:	bff1                	j	80001cea <growproc+0x3c>

0000000080001d10 <kfork>:
{
    80001d10:	7139                	addi	sp,sp,-64
    80001d12:	fc06                	sd	ra,56(sp)
    80001d14:	f822                	sd	s0,48(sp)
    80001d16:	f426                	sd	s1,40(sp)
    80001d18:	e456                	sd	s5,8(sp)
    80001d1a:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001d1c:	c63ff0ef          	jal	8000197e <myproc>
    80001d20:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001d22:	e81ff0ef          	jal	80001ba2 <allocproc>
    80001d26:	0e050e63          	beqz	a0,80001e22 <kfork+0x112>
    80001d2a:	ec4e                	sd	s3,24(sp)
    80001d2c:	89aa                	mv	s3,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001d2e:	048ab603          	ld	a2,72(s5)
    80001d32:	692c                	ld	a1,80(a0)
    80001d34:	050ab503          	ld	a0,80(s5)
    80001d38:	f2cff0ef          	jal	80001464 <uvmcopy>
    80001d3c:	04054863          	bltz	a0,80001d8c <kfork+0x7c>
    80001d40:	f04a                	sd	s2,32(sp)
    80001d42:	e852                	sd	s4,16(sp)
  np->sz = p->sz;
    80001d44:	048ab783          	ld	a5,72(s5)
    80001d48:	04f9b423          	sd	a5,72(s3)
  *(np->trapframe) = *(p->trapframe);
    80001d4c:	058ab683          	ld	a3,88(s5)
    80001d50:	87b6                	mv	a5,a3
    80001d52:	0589b703          	ld	a4,88(s3)
    80001d56:	12068693          	addi	a3,a3,288
    80001d5a:	6388                	ld	a0,0(a5)
    80001d5c:	678c                	ld	a1,8(a5)
    80001d5e:	6b90                	ld	a2,16(a5)
    80001d60:	e308                	sd	a0,0(a4)
    80001d62:	e70c                	sd	a1,8(a4)
    80001d64:	eb10                	sd	a2,16(a4)
    80001d66:	6f90                	ld	a2,24(a5)
    80001d68:	ef10                	sd	a2,24(a4)
    80001d6a:	02078793          	addi	a5,a5,32
    80001d6e:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001d72:	fed794e3          	bne	a5,a3,80001d5a <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001d76:	0589b783          	ld	a5,88(s3)
    80001d7a:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001d7e:	0d0a8493          	addi	s1,s5,208
    80001d82:	0d098913          	addi	s2,s3,208
    80001d86:	150a8a13          	addi	s4,s5,336
    80001d8a:	a831                	j	80001da6 <kfork+0x96>
    freeproc(np);
    80001d8c:	854e                	mv	a0,s3
    80001d8e:	dc1ff0ef          	jal	80001b4e <freeproc>
    release(&np->lock);
    80001d92:	854e                	mv	a0,s3
    80001d94:	f3ffe0ef          	jal	80000cd2 <release>
    return -1;
    80001d98:	54fd                	li	s1,-1
    80001d9a:	69e2                	ld	s3,24(sp)
    80001d9c:	a8a5                	j	80001e14 <kfork+0x104>
  for (i = 0; i < NOFILE; i++)
    80001d9e:	04a1                	addi	s1,s1,8
    80001da0:	0921                	addi	s2,s2,8
    80001da2:	01448963          	beq	s1,s4,80001db4 <kfork+0xa4>
    if (p->ofile[i])
    80001da6:	6088                	ld	a0,0(s1)
    80001da8:	d97d                	beqz	a0,80001d9e <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001daa:	04b020ef          	jal	800045f4 <filedup>
    80001dae:	00a93023          	sd	a0,0(s2)
    80001db2:	b7f5                	j	80001d9e <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001db4:	150ab503          	ld	a0,336(s5)
    80001db8:	0a3010ef          	jal	8000365a <idup>
    80001dbc:	14a9b823          	sd	a0,336(s3)
  np->uid = p->uid; // Child inherits parent's UID across fork()
    80001dc0:	1a8aa783          	lw	a5,424(s5)
    80001dc4:	1af9a423          	sw	a5,424(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001dc8:	4641                	li	a2,16
    80001dca:	158a8593          	addi	a1,s5,344
    80001dce:	15898513          	addi	a0,s3,344
    80001dd2:	88cff0ef          	jal	80000e5e <safestrcpy>
  pid = np->pid;
    80001dd6:	0349a483          	lw	s1,52(s3)
  release(&np->lock);
    80001dda:	854e                	mv	a0,s3
    80001ddc:	ef7fe0ef          	jal	80000cd2 <release>
  acquire(&wait_lock);
    80001de0:	00012517          	auipc	a0,0x12
    80001de4:	ef050513          	addi	a0,a0,-272 # 80013cd0 <wait_lock>
    80001de8:	e63fe0ef          	jal	80000c4a <acquire>
  np->parent = p;
    80001dec:	0359bc23          	sd	s5,56(s3)
  release(&wait_lock);
    80001df0:	00012517          	auipc	a0,0x12
    80001df4:	ee050513          	addi	a0,a0,-288 # 80013cd0 <wait_lock>
    80001df8:	edbfe0ef          	jal	80000cd2 <release>
  acquire(&np->lock);
    80001dfc:	854e                	mv	a0,s3
    80001dfe:	e4dfe0ef          	jal	80000c4a <acquire>
  np->state = RUNNABLE;
    80001e02:	478d                	li	a5,3
    80001e04:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    80001e08:	854e                	mv	a0,s3
    80001e0a:	ec9fe0ef          	jal	80000cd2 <release>
  return pid;
    80001e0e:	7902                	ld	s2,32(sp)
    80001e10:	69e2                	ld	s3,24(sp)
    80001e12:	6a42                	ld	s4,16(sp)
}
    80001e14:	8526                	mv	a0,s1
    80001e16:	70e2                	ld	ra,56(sp)
    80001e18:	7442                	ld	s0,48(sp)
    80001e1a:	74a2                	ld	s1,40(sp)
    80001e1c:	6aa2                	ld	s5,8(sp)
    80001e1e:	6121                	addi	sp,sp,64
    80001e20:	8082                	ret
    return -1;
    80001e22:	54fd                	li	s1,-1
    80001e24:	bfc5                	j	80001e14 <kfork+0x104>

0000000080001e26 <scheduler>:
{
    80001e26:	711d                	addi	sp,sp,-96
    80001e28:	ec86                	sd	ra,88(sp)
    80001e2a:	e8a2                	sd	s0,80(sp)
    80001e2c:	e4a6                	sd	s1,72(sp)
    80001e2e:	e0ca                	sd	s2,64(sp)
    80001e30:	fc4e                	sd	s3,56(sp)
    80001e32:	f852                	sd	s4,48(sp)
    80001e34:	f456                	sd	s5,40(sp)
    80001e36:	f05a                	sd	s6,32(sp)
    80001e38:	ec5e                	sd	s7,24(sp)
    80001e3a:	e862                	sd	s8,16(sp)
    80001e3c:	e466                	sd	s9,8(sp)
    80001e3e:	1080                	addi	s0,sp,96
    80001e40:	8792                	mv	a5,tp
  int id = r_tp();
    80001e42:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001e44:	00779a93          	slli	s5,a5,0x7
    80001e48:	00012717          	auipc	a4,0x12
    80001e4c:	e7070713          	addi	a4,a4,-400 # 80013cb8 <pid_lock>
    80001e50:	9756                	add	a4,a4,s5
    80001e52:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001e56:	00012717          	auipc	a4,0x12
    80001e5a:	e9a70713          	addi	a4,a4,-358 # 80013cf0 <cpus+0x8>
    80001e5e:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001e60:	4c11                	li	s8,4
        c->proc = p;
    80001e62:	00012b17          	auipc	s6,0x12
    80001e66:	e56b0b13          	addi	s6,s6,-426 # 80013cb8 <pid_lock>
    80001e6a:	079e                	slli	a5,a5,0x7
    80001e6c:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001e70:	4b85                	li	s7,1
    80001e72:	a0a9                	j	80001ebc <scheduler+0x96>
      release(&p->lock);
    80001e74:	8526                	mv	a0,s1
    80001e76:	e5dfe0ef          	jal	80000cd2 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001e7a:	1b048493          	addi	s1,s1,432
    80001e7e:	03248b63          	beq	s1,s2,80001eb4 <scheduler+0x8e>
      acquire(&p->lock);
    80001e82:	8526                	mv	a0,s1
    80001e84:	dc7fe0ef          	jal	80000c4a <acquire>
      if (p->state == RUNNABLE) {
    80001e88:	4c9c                	lw	a5,24(s1)
    80001e8a:	ff3795e3          	bne	a5,s3,80001e74 <scheduler+0x4e>
        p->state = RUNNING;
    80001e8e:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001e92:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001e96:	06048593          	addi	a1,s1,96
    80001e9a:	8556                	mv	a0,s5
    80001e9c:	7f0000ef          	jal	8000268c <swtch>
    80001ea0:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001ea2:	2781                	sext.w	a5,a5
    80001ea4:	079e                	slli	a5,a5,0x7
    80001ea6:	97da                	add	a5,a5,s6
    80001ea8:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    80001eac:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001eb0:	8cde                	mv	s9,s7
    80001eb2:	b7c9                	j	80001e74 <scheduler+0x4e>
    if (found == 0) {
    80001eb4:	000c9463          	bnez	s9,80001ebc <scheduler+0x96>
      asm volatile("wfi");
    80001eb8:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001ebc:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001ec0:	10017073          	csrci	sstatus,2
    int found = 0;
    80001ec4:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001ec6:	00012497          	auipc	s1,0x12
    80001eca:	22248493          	addi	s1,s1,546 # 800140e8 <proc>
      if (p->state == RUNNABLE) {
    80001ece:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001ed0:	00019917          	auipc	s2,0x19
    80001ed4:	e1890913          	addi	s2,s2,-488 # 8001ace8 <tickslock>
    80001ed8:	b76d                	j	80001e82 <scheduler+0x5c>

0000000080001eda <sched>:
{
    80001eda:	7179                	addi	sp,sp,-48
    80001edc:	f406                	sd	ra,40(sp)
    80001ede:	f022                	sd	s0,32(sp)
    80001ee0:	ec26                	sd	s1,24(sp)
    80001ee2:	e84a                	sd	s2,16(sp)
    80001ee4:	e44e                	sd	s3,8(sp)
    80001ee6:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001ee8:	a97ff0ef          	jal	8000197e <myproc>
    80001eec:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001eee:	cf7fe0ef          	jal	80000be4 <holding>
    80001ef2:	c935                	beqz	a0,80001f66 <sched+0x8c>
  asm volatile("mv %0, tp" : "=r"(x));
    80001ef4:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001ef6:	2781                	sext.w	a5,a5
    80001ef8:	079e                	slli	a5,a5,0x7
    80001efa:	00012717          	auipc	a4,0x12
    80001efe:	dbe70713          	addi	a4,a4,-578 # 80013cb8 <pid_lock>
    80001f02:	97ba                	add	a5,a5,a4
    80001f04:	0a87a703          	lw	a4,168(a5)
    80001f08:	4785                	li	a5,1
    80001f0a:	06f71463          	bne	a4,a5,80001f72 <sched+0x98>
  if (p->state == RUNNING)
    80001f0e:	4c98                	lw	a4,24(s1)
    80001f10:	4791                	li	a5,4
    80001f12:	06f70663          	beq	a4,a5,80001f7e <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001f16:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001f1a:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001f1c:	e7bd                	bnez	a5,80001f8a <sched+0xb0>
  asm volatile("mv %0, tp" : "=r"(x));
    80001f1e:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001f20:	00012917          	auipc	s2,0x12
    80001f24:	d9890913          	addi	s2,s2,-616 # 80013cb8 <pid_lock>
    80001f28:	2781                	sext.w	a5,a5
    80001f2a:	079e                	slli	a5,a5,0x7
    80001f2c:	97ca                	add	a5,a5,s2
    80001f2e:	0ac7a983          	lw	s3,172(a5)
    80001f32:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001f34:	2781                	sext.w	a5,a5
    80001f36:	079e                	slli	a5,a5,0x7
    80001f38:	07a1                	addi	a5,a5,8
    80001f3a:	00012597          	auipc	a1,0x12
    80001f3e:	dae58593          	addi	a1,a1,-594 # 80013ce8 <cpus>
    80001f42:	95be                	add	a1,a1,a5
    80001f44:	06048513          	addi	a0,s1,96
    80001f48:	744000ef          	jal	8000268c <swtch>
    80001f4c:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001f4e:	2781                	sext.w	a5,a5
    80001f50:	079e                	slli	a5,a5,0x7
    80001f52:	993e                	add	s2,s2,a5
    80001f54:	0b392623          	sw	s3,172(s2)
}
    80001f58:	70a2                	ld	ra,40(sp)
    80001f5a:	7402                	ld	s0,32(sp)
    80001f5c:	64e2                	ld	s1,24(sp)
    80001f5e:	6942                	ld	s2,16(sp)
    80001f60:	69a2                	ld	s3,8(sp)
    80001f62:	6145                	addi	sp,sp,48
    80001f64:	8082                	ret
    panic("sched p->lock");
    80001f66:	00006517          	auipc	a0,0x6
    80001f6a:	23250513          	addi	a0,a0,562 # 80008198 <etext+0x198>
    80001f6e:	8e9fe0ef          	jal	80000856 <panic>
    panic("sched locks");
    80001f72:	00006517          	auipc	a0,0x6
    80001f76:	23650513          	addi	a0,a0,566 # 800081a8 <etext+0x1a8>
    80001f7a:	8ddfe0ef          	jal	80000856 <panic>
    panic("sched RUNNING");
    80001f7e:	00006517          	auipc	a0,0x6
    80001f82:	23a50513          	addi	a0,a0,570 # 800081b8 <etext+0x1b8>
    80001f86:	8d1fe0ef          	jal	80000856 <panic>
    panic("sched interruptible");
    80001f8a:	00006517          	auipc	a0,0x6
    80001f8e:	23e50513          	addi	a0,a0,574 # 800081c8 <etext+0x1c8>
    80001f92:	8c5fe0ef          	jal	80000856 <panic>

0000000080001f96 <yield>:
{
    80001f96:	1101                	addi	sp,sp,-32
    80001f98:	ec06                	sd	ra,24(sp)
    80001f9a:	e822                	sd	s0,16(sp)
    80001f9c:	e426                	sd	s1,8(sp)
    80001f9e:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001fa0:	9dfff0ef          	jal	8000197e <myproc>
    80001fa4:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001fa6:	ca5fe0ef          	jal	80000c4a <acquire>
  p->state = RUNNABLE;
    80001faa:	478d                	li	a5,3
    80001fac:	cc9c                	sw	a5,24(s1)
  sched();
    80001fae:	f2dff0ef          	jal	80001eda <sched>
  release(&p->lock);
    80001fb2:	8526                	mv	a0,s1
    80001fb4:	d1ffe0ef          	jal	80000cd2 <release>
}
    80001fb8:	60e2                	ld	ra,24(sp)
    80001fba:	6442                	ld	s0,16(sp)
    80001fbc:	64a2                	ld	s1,8(sp)
    80001fbe:	6105                	addi	sp,sp,32
    80001fc0:	8082                	ret

0000000080001fc2 <pause_yield>:
{
    80001fc2:	1101                	addi	sp,sp,-32
    80001fc4:	ec06                	sd	ra,24(sp)
    80001fc6:	e822                	sd	s0,16(sp)
    80001fc8:	e426                	sd	s1,8(sp)
    80001fca:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001fcc:	9b3ff0ef          	jal	8000197e <myproc>
    80001fd0:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001fd2:	c79fe0ef          	jal	80000c4a <acquire>
  if (p->paused)
    80001fd6:	54d8                	lw	a4,44(s1)
    p->state = RUNNABLE;
    80001fd8:	478d                	li	a5,3
  if (p->paused)
    80001fda:	c311                	beqz	a4,80001fde <pause_yield+0x1c>
    p->state = PAUSED;
    80001fdc:	4799                	li	a5,6
    80001fde:	cc9c                	sw	a5,24(s1)
  sched();
    80001fe0:	efbff0ef          	jal	80001eda <sched>
  release(&p->lock);
    80001fe4:	8526                	mv	a0,s1
    80001fe6:	cedfe0ef          	jal	80000cd2 <release>
}
    80001fea:	60e2                	ld	ra,24(sp)
    80001fec:	6442                	ld	s0,16(sp)
    80001fee:	64a2                	ld	s1,8(sp)
    80001ff0:	6105                	addi	sp,sp,32
    80001ff2:	8082                	ret

0000000080001ff4 <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    80001ff4:	1101                	addi	sp,sp,-32
    80001ff6:	ec06                	sd	ra,24(sp)
    80001ff8:	e822                	sd	s0,16(sp)
    80001ffa:	e426                	sd	s1,8(sp)
    80001ffc:	e04a                	sd	s2,0(sp)
    80001ffe:	1000                	addi	s0,sp,32
    80002000:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002002:	97dff0ef          	jal	8000197e <myproc>
    80002006:	892a                	mv	s2,a0

  acquire(&p->lock);
    80002008:	c43fe0ef          	jal	80000c4a <acquire>
  if (chan == 0)
    8000200c:	cc81                	beqz	s1,80002024 <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    8000200e:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    80002012:	854a                	mv	a0,s2
    80002014:	cbffe0ef          	jal	80000cd2 <release>
}
    80002018:	60e2                	ld	ra,24(sp)
    8000201a:	6442                	ld	s0,16(sp)
    8000201c:	64a2                	ld	s1,8(sp)
    8000201e:	6902                	ld	s2,0(sp)
    80002020:	6105                	addi	sp,sp,32
    80002022:	8082                	ret
    panic("sleep_prepare: zero chan");
    80002024:	00006517          	auipc	a0,0x6
    80002028:	1bc50513          	addi	a0,a0,444 # 800081e0 <etext+0x1e0>
    8000202c:	82bfe0ef          	jal	80000856 <panic>

0000000080002030 <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    80002030:	1101                	addi	sp,sp,-32
    80002032:	ec06                	sd	ra,24(sp)
    80002034:	e822                	sd	s0,16(sp)
    80002036:	e426                	sd	s1,8(sp)
    80002038:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    8000203a:	945ff0ef          	jal	8000197e <myproc>
    8000203e:	84aa                	mv	s1,a0

  acquire(&p->lock);
    80002040:	c0bfe0ef          	jal	80000c4a <acquire>
  if (p->chan != 0) {
    80002044:	709c                	ld	a5,32(s1)
    80002046:	c789                	beqz	a5,80002050 <sleep+0x20>
    p->state = SLEEPING;
    80002048:	4789                	li	a5,2
    8000204a:	cc9c                	sw	a5,24(s1)
    sched();
    8000204c:	e8fff0ef          	jal	80001eda <sched>
  }
  release(&p->lock);
    80002050:	8526                	mv	a0,s1
    80002052:	c81fe0ef          	jal	80000cd2 <release>
}
    80002056:	60e2                	ld	ra,24(sp)
    80002058:	6442                	ld	s0,16(sp)
    8000205a:	64a2                	ld	s1,8(sp)
    8000205c:	6105                	addi	sp,sp,32
    8000205e:	8082                	ret

0000000080002060 <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80002060:	7139                	addi	sp,sp,-64
    80002062:	fc06                	sd	ra,56(sp)
    80002064:	f822                	sd	s0,48(sp)
    80002066:	f426                	sd	s1,40(sp)
    80002068:	f04a                	sd	s2,32(sp)
    8000206a:	ec4e                	sd	s3,24(sp)
    8000206c:	e852                	sd	s4,16(sp)
    8000206e:	e456                	sd	s5,8(sp)
    80002070:	0080                	addi	s0,sp,64
    80002072:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002074:	00012497          	auipc	s1,0x12
    80002078:	07448493          	addi	s1,s1,116 # 800140e8 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    8000207c:	4a09                	li	s4,2
        p->state = RUNNABLE;
    8000207e:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80002080:	00019997          	auipc	s3,0x19
    80002084:	c6898993          	addi	s3,s3,-920 # 8001ace8 <tickslock>
    80002088:	a801                	j	80002098 <wakeup+0x38>
      }
    }
    release(&p->lock);
    8000208a:	8526                	mv	a0,s1
    8000208c:	c47fe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002090:	1b048493          	addi	s1,s1,432
    80002094:	03348063          	beq	s1,s3,800020b4 <wakeup+0x54>
    acquire(&p->lock);
    80002098:	8526                	mv	a0,s1
    8000209a:	bb1fe0ef          	jal	80000c4a <acquire>
    if (p->chan == chan) {
    8000209e:	709c                	ld	a5,32(s1)
    800020a0:	ff2795e3          	bne	a5,s2,8000208a <wakeup+0x2a>
      p->chan = 0;
    800020a4:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    800020a8:	4c9c                	lw	a5,24(s1)
    800020aa:	ff4790e3          	bne	a5,s4,8000208a <wakeup+0x2a>
        p->state = RUNNABLE;
    800020ae:	0154ac23          	sw	s5,24(s1)
    800020b2:	bfe1                	j	8000208a <wakeup+0x2a>
  }
}
    800020b4:	70e2                	ld	ra,56(sp)
    800020b6:	7442                	ld	s0,48(sp)
    800020b8:	74a2                	ld	s1,40(sp)
    800020ba:	7902                	ld	s2,32(sp)
    800020bc:	69e2                	ld	s3,24(sp)
    800020be:	6a42                	ld	s4,16(sp)
    800020c0:	6aa2                	ld	s5,8(sp)
    800020c2:	6121                	addi	sp,sp,64
    800020c4:	8082                	ret

00000000800020c6 <reparent>:
{
    800020c6:	7179                	addi	sp,sp,-48
    800020c8:	f406                	sd	ra,40(sp)
    800020ca:	f022                	sd	s0,32(sp)
    800020cc:	ec26                	sd	s1,24(sp)
    800020ce:	e84a                	sd	s2,16(sp)
    800020d0:	e44e                	sd	s3,8(sp)
    800020d2:	e052                	sd	s4,0(sp)
    800020d4:	1800                	addi	s0,sp,48
    800020d6:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800020d8:	00012497          	auipc	s1,0x12
    800020dc:	01048493          	addi	s1,s1,16 # 800140e8 <proc>
      pp->parent = initproc;
    800020e0:	0000aa17          	auipc	s4,0xa
    800020e4:	ad0a0a13          	addi	s4,s4,-1328 # 8000bbb0 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800020e8:	00019997          	auipc	s3,0x19
    800020ec:	c0098993          	addi	s3,s3,-1024 # 8001ace8 <tickslock>
    800020f0:	a029                	j	800020fa <reparent+0x34>
    800020f2:	1b048493          	addi	s1,s1,432
    800020f6:	01348b63          	beq	s1,s3,8000210c <reparent+0x46>
    if (pp->parent == p) {
    800020fa:	7c9c                	ld	a5,56(s1)
    800020fc:	ff279be3          	bne	a5,s2,800020f2 <reparent+0x2c>
      pp->parent = initproc;
    80002100:	000a3503          	ld	a0,0(s4)
    80002104:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80002106:	f5bff0ef          	jal	80002060 <wakeup>
    8000210a:	b7e5                	j	800020f2 <reparent+0x2c>
}
    8000210c:	70a2                	ld	ra,40(sp)
    8000210e:	7402                	ld	s0,32(sp)
    80002110:	64e2                	ld	s1,24(sp)
    80002112:	6942                	ld	s2,16(sp)
    80002114:	69a2                	ld	s3,8(sp)
    80002116:	6a02                	ld	s4,0(sp)
    80002118:	6145                	addi	sp,sp,48
    8000211a:	8082                	ret

000000008000211c <kexit>:
{
    8000211c:	7179                	addi	sp,sp,-48
    8000211e:	f406                	sd	ra,40(sp)
    80002120:	f022                	sd	s0,32(sp)
    80002122:	ec26                	sd	s1,24(sp)
    80002124:	e84a                	sd	s2,16(sp)
    80002126:	e44e                	sd	s3,8(sp)
    80002128:	e052                	sd	s4,0(sp)
    8000212a:	1800                	addi	s0,sp,48
    8000212c:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    8000212e:	851ff0ef          	jal	8000197e <myproc>
    80002132:	89aa                	mv	s3,a0
  if (p == initproc)
    80002134:	0000a797          	auipc	a5,0xa
    80002138:	a7c7b783          	ld	a5,-1412(a5) # 8000bbb0 <initproc>
    8000213c:	0d050493          	addi	s1,a0,208
    80002140:	15050913          	addi	s2,a0,336
    80002144:	00a79b63          	bne	a5,a0,8000215a <kexit+0x3e>
    panic("init exiting");
    80002148:	00006517          	auipc	a0,0x6
    8000214c:	0b850513          	addi	a0,a0,184 # 80008200 <etext+0x200>
    80002150:	f06fe0ef          	jal	80000856 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    80002154:	04a1                	addi	s1,s1,8
    80002156:	01248963          	beq	s1,s2,80002168 <kexit+0x4c>
    if (p->ofile[fd]) {
    8000215a:	6088                	ld	a0,0(s1)
    8000215c:	dd65                	beqz	a0,80002154 <kexit+0x38>
      fileclose(f);
    8000215e:	4dc020ef          	jal	8000463a <fileclose>
      p->ofile[fd] = 0;
    80002162:	0004b023          	sd	zero,0(s1)
    80002166:	b7fd                	j	80002154 <kexit+0x38>
  kshm_exit(p);
    80002168:	854e                	mv	a0,s3
    8000216a:	5e8040ef          	jal	80006752 <kshm_exit>
  begin_op();
    8000216e:	012020ef          	jal	80004180 <begin_op>
  iput(p->cwd);
    80002172:	1509b503          	ld	a0,336(s3)
    80002176:	714010ef          	jal	8000388a <iput>
  end_op();
    8000217a:	092020ef          	jal	8000420c <end_op>
  p->cwd = 0;
    8000217e:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80002182:	00012517          	auipc	a0,0x12
    80002186:	b4e50513          	addi	a0,a0,-1202 # 80013cd0 <wait_lock>
    8000218a:	ac1fe0ef          	jal	80000c4a <acquire>
  reparent(p);
    8000218e:	854e                	mv	a0,s3
    80002190:	f37ff0ef          	jal	800020c6 <reparent>
  wakeup(p->parent);
    80002194:	0389b503          	ld	a0,56(s3)
    80002198:	ec9ff0ef          	jal	80002060 <wakeup>
  acquire(&p->lock);
    8000219c:	854e                	mv	a0,s3
    8000219e:	aadfe0ef          	jal	80000c4a <acquire>
  p->xstate = status;
    800021a2:	0349a823          	sw	s4,48(s3)
  p->state = ZOMBIE;
    800021a6:	4795                	li	a5,5
    800021a8:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800021ac:	00012517          	auipc	a0,0x12
    800021b0:	b2450513          	addi	a0,a0,-1244 # 80013cd0 <wait_lock>
    800021b4:	b1ffe0ef          	jal	80000cd2 <release>
  sched();
    800021b8:	d23ff0ef          	jal	80001eda <sched>
  panic("zombie exit");
    800021bc:	00006517          	auipc	a0,0x6
    800021c0:	05450513          	addi	a0,a0,84 # 80008210 <etext+0x210>
    800021c4:	e92fe0ef          	jal	80000856 <panic>

00000000800021c8 <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    800021c8:	c535                	beqz	a0,80002234 <kkill+0x6c>
{
    800021ca:	7179                	addi	sp,sp,-48
    800021cc:	f406                	sd	ra,40(sp)
    800021ce:	f022                	sd	s0,32(sp)
    800021d0:	ec26                	sd	s1,24(sp)
    800021d2:	e84a                	sd	s2,16(sp)
    800021d4:	e44e                	sd	s3,8(sp)
    800021d6:	1800                	addi	s0,sp,48
    800021d8:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    800021da:	00012497          	auipc	s1,0x12
    800021de:	f0e48493          	addi	s1,s1,-242 # 800140e8 <proc>
    800021e2:	00019997          	auipc	s3,0x19
    800021e6:	b0698993          	addi	s3,s3,-1274 # 8001ace8 <tickslock>
    acquire(&p->lock);
    800021ea:	8526                	mv	a0,s1
    800021ec:	a5ffe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    800021f0:	58dc                	lw	a5,52(s1)
    800021f2:	01278b63          	beq	a5,s2,80002208 <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800021f6:	8526                	mv	a0,s1
    800021f8:	adbfe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800021fc:	1b048493          	addi	s1,s1,432
    80002200:	ff3495e3          	bne	s1,s3,800021ea <kkill+0x22>
  }
  return -1;
    80002204:	557d                	li	a0,-1
    80002206:	a005                	j	80002226 <kkill+0x5e>
      p->killed = 1;
    80002208:	4785                	li	a5,1
    8000220a:	d49c                	sw	a5,40(s1)
      p->paused = 0;
    8000220c:	0204a623          	sw	zero,44(s1)
      if (p->state == SLEEPING || p->state == PAUSED) {
    80002210:	4c9c                	lw	a5,24(s1)
    80002212:	9bed                	andi	a5,a5,-5
    80002214:	4709                	li	a4,2
    80002216:	00e79463          	bne	a5,a4,8000221e <kkill+0x56>
        p->state = RUNNABLE;
    8000221a:	478d                	li	a5,3
    8000221c:	cc9c                	sw	a5,24(s1)
      release(&p->lock);
    8000221e:	8526                	mv	a0,s1
    80002220:	ab3fe0ef          	jal	80000cd2 <release>
      return 0;
    80002224:	4501                	li	a0,0
}
    80002226:	70a2                	ld	ra,40(sp)
    80002228:	7402                	ld	s0,32(sp)
    8000222a:	64e2                	ld	s1,24(sp)
    8000222c:	6942                	ld	s2,16(sp)
    8000222e:	69a2                	ld	s3,8(sp)
    80002230:	6145                	addi	sp,sp,48
    80002232:	8082                	ret
    return -1;
    80002234:	557d                	li	a0,-1
}
    80002236:	8082                	ret

0000000080002238 <setkilled>:

void
setkilled(struct proc *p)
{
    80002238:	1101                	addi	sp,sp,-32
    8000223a:	ec06                	sd	ra,24(sp)
    8000223c:	e822                	sd	s0,16(sp)
    8000223e:	e426                	sd	s1,8(sp)
    80002240:	1000                	addi	s0,sp,32
    80002242:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002244:	a07fe0ef          	jal	80000c4a <acquire>
  p->killed = 1;
    80002248:	4785                	li	a5,1
    8000224a:	d49c                	sw	a5,40(s1)
  p->paused = 0;
    8000224c:	0204a623          	sw	zero,44(s1)
  if (p->state == PAUSED)
    80002250:	4c98                	lw	a4,24(s1)
    80002252:	4799                	li	a5,6
    80002254:	00f70a63          	beq	a4,a5,80002268 <setkilled+0x30>
    p->state = RUNNABLE;
  release(&p->lock);
    80002258:	8526                	mv	a0,s1
    8000225a:	a79fe0ef          	jal	80000cd2 <release>
}
    8000225e:	60e2                	ld	ra,24(sp)
    80002260:	6442                	ld	s0,16(sp)
    80002262:	64a2                	ld	s1,8(sp)
    80002264:	6105                	addi	sp,sp,32
    80002266:	8082                	ret
    p->state = RUNNABLE;
    80002268:	478d                	li	a5,3
    8000226a:	cc9c                	sw	a5,24(s1)
    8000226c:	b7f5                	j	80002258 <setkilled+0x20>

000000008000226e <killed>:

int
killed(struct proc *p)
{
    8000226e:	1101                	addi	sp,sp,-32
    80002270:	ec06                	sd	ra,24(sp)
    80002272:	e822                	sd	s0,16(sp)
    80002274:	e426                	sd	s1,8(sp)
    80002276:	e04a                	sd	s2,0(sp)
    80002278:	1000                	addi	s0,sp,32
    8000227a:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    8000227c:	9cffe0ef          	jal	80000c4a <acquire>
  k = p->killed;
    80002280:	549c                	lw	a5,40(s1)
    80002282:	893e                	mv	s2,a5
  release(&p->lock);
    80002284:	8526                	mv	a0,s1
    80002286:	a4dfe0ef          	jal	80000cd2 <release>
  return k;
}
    8000228a:	854a                	mv	a0,s2
    8000228c:	60e2                	ld	ra,24(sp)
    8000228e:	6442                	ld	s0,16(sp)
    80002290:	64a2                	ld	s1,8(sp)
    80002292:	6902                	ld	s2,0(sp)
    80002294:	6105                	addi	sp,sp,32
    80002296:	8082                	ret

0000000080002298 <kwait>:
{
    80002298:	715d                	addi	sp,sp,-80
    8000229a:	e486                	sd	ra,72(sp)
    8000229c:	e0a2                	sd	s0,64(sp)
    8000229e:	fc26                	sd	s1,56(sp)
    800022a0:	f84a                	sd	s2,48(sp)
    800022a2:	f44e                	sd	s3,40(sp)
    800022a4:	f052                	sd	s4,32(sp)
    800022a6:	ec56                	sd	s5,24(sp)
    800022a8:	e85a                	sd	s6,16(sp)
    800022aa:	e45e                	sd	s7,8(sp)
    800022ac:	0880                	addi	s0,sp,80
    800022ae:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    800022b0:	eceff0ef          	jal	8000197e <myproc>
    800022b4:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800022b6:	00012517          	auipc	a0,0x12
    800022ba:	a1a50513          	addi	a0,a0,-1510 # 80013cd0 <wait_lock>
    800022be:	98dfe0ef          	jal	80000c4a <acquire>
        if (pp->state == ZOMBIE) {
    800022c2:	4a15                	li	s4,5
        havekids = 1;
    800022c4:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800022c6:	00019997          	auipc	s3,0x19
    800022ca:	a2298993          	addi	s3,s3,-1502 # 8001ace8 <tickslock>
    release(&wait_lock);
    800022ce:	00012b17          	auipc	s6,0x12
    800022d2:	a02b0b13          	addi	s6,s6,-1534 # 80013cd0 <wait_lock>
    800022d6:	a845                	j	80002386 <kwait+0xee>
          pid = pp->pid;
    800022d8:	0344a983          	lw	s3,52(s1)
          if (addr != 0 &&
    800022dc:	000b8e63          	beqz	s7,800022f8 <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    800022e0:	4711                	li	a4,4
    800022e2:	03048693          	addi	a3,s1,48
    800022e6:	865e                	mv	a2,s7
    800022e8:	04893583          	ld	a1,72(s2)
    800022ec:	05093503          	ld	a0,80(s2)
    800022f0:	ad0ff0ef          	jal	800015c0 <copyout>
          if (addr != 0 &&
    800022f4:	02054c63          	bltz	a0,8000232c <kwait+0x94>
          pp->parent = 0;
    800022f8:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    800022fc:	8526                	mv	a0,s1
    800022fe:	851ff0ef          	jal	80001b4e <freeproc>
          release(&pp->lock);
    80002302:	8526                	mv	a0,s1
    80002304:	9cffe0ef          	jal	80000cd2 <release>
          release(&wait_lock);
    80002308:	00012517          	auipc	a0,0x12
    8000230c:	9c850513          	addi	a0,a0,-1592 # 80013cd0 <wait_lock>
    80002310:	9c3fe0ef          	jal	80000cd2 <release>
}
    80002314:	854e                	mv	a0,s3
    80002316:	60a6                	ld	ra,72(sp)
    80002318:	6406                	ld	s0,64(sp)
    8000231a:	74e2                	ld	s1,56(sp)
    8000231c:	7942                	ld	s2,48(sp)
    8000231e:	79a2                	ld	s3,40(sp)
    80002320:	7a02                	ld	s4,32(sp)
    80002322:	6ae2                	ld	s5,24(sp)
    80002324:	6b42                	ld	s6,16(sp)
    80002326:	6ba2                	ld	s7,8(sp)
    80002328:	6161                	addi	sp,sp,80
    8000232a:	8082                	ret
            release(&pp->lock);
    8000232c:	8526                	mv	a0,s1
    8000232e:	9a5fe0ef          	jal	80000cd2 <release>
            release(&wait_lock);
    80002332:	00012517          	auipc	a0,0x12
    80002336:	99e50513          	addi	a0,a0,-1634 # 80013cd0 <wait_lock>
    8000233a:	999fe0ef          	jal	80000cd2 <release>
            return -1;
    8000233e:	59fd                	li	s3,-1
    80002340:	bfd1                	j	80002314 <kwait+0x7c>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002342:	1b048493          	addi	s1,s1,432
    80002346:	03348063          	beq	s1,s3,80002366 <kwait+0xce>
      if (pp->parent == p) {
    8000234a:	7c9c                	ld	a5,56(s1)
    8000234c:	ff279be3          	bne	a5,s2,80002342 <kwait+0xaa>
        acquire(&pp->lock);
    80002350:	8526                	mv	a0,s1
    80002352:	8f9fe0ef          	jal	80000c4a <acquire>
        if (pp->state == ZOMBIE) {
    80002356:	4c9c                	lw	a5,24(s1)
    80002358:	f94780e3          	beq	a5,s4,800022d8 <kwait+0x40>
        release(&pp->lock);
    8000235c:	8526                	mv	a0,s1
    8000235e:	975fe0ef          	jal	80000cd2 <release>
        havekids = 1;
    80002362:	8756                	mv	a4,s5
    80002364:	bff9                	j	80002342 <kwait+0xaa>
    if (!havekids || killed(p)) {
    80002366:	c715                	beqz	a4,80002392 <kwait+0xfa>
    80002368:	854a                	mv	a0,s2
    8000236a:	f05ff0ef          	jal	8000226e <killed>
    8000236e:	e115                	bnez	a0,80002392 <kwait+0xfa>
    sleep_prepare(p); //DOC: wait-sleep
    80002370:	854a                	mv	a0,s2
    80002372:	c83ff0ef          	jal	80001ff4 <sleep_prepare>
    release(&wait_lock);
    80002376:	855a                	mv	a0,s6
    80002378:	95bfe0ef          	jal	80000cd2 <release>
    sleep();
    8000237c:	cb5ff0ef          	jal	80002030 <sleep>
    acquire(&wait_lock);
    80002380:	855a                	mv	a0,s6
    80002382:	8c9fe0ef          	jal	80000c4a <acquire>
    havekids = 0;
    80002386:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002388:	00012497          	auipc	s1,0x12
    8000238c:	d6048493          	addi	s1,s1,-672 # 800140e8 <proc>
    80002390:	bf6d                	j	8000234a <kwait+0xb2>
      release(&wait_lock);
    80002392:	00012517          	auipc	a0,0x12
    80002396:	93e50513          	addi	a0,a0,-1730 # 80013cd0 <wait_lock>
    8000239a:	939fe0ef          	jal	80000cd2 <release>
      return -1;
    8000239e:	59fd                	li	s3,-1
    800023a0:	bf95                	j	80002314 <kwait+0x7c>

00000000800023a2 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800023a2:	7179                	addi	sp,sp,-48
    800023a4:	f406                	sd	ra,40(sp)
    800023a6:	f022                	sd	s0,32(sp)
    800023a8:	ec26                	sd	s1,24(sp)
    800023aa:	e84a                	sd	s2,16(sp)
    800023ac:	e44e                	sd	s3,8(sp)
    800023ae:	e052                	sd	s4,0(sp)
    800023b0:	1800                	addi	s0,sp,48
    800023b2:	84aa                	mv	s1,a0
    800023b4:	8a2e                	mv	s4,a1
    800023b6:	89b2                	mv	s3,a2
    800023b8:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800023ba:	dc4ff0ef          	jal	8000197e <myproc>
  if (user_dst) {
    800023be:	c085                	beqz	s1,800023de <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    800023c0:	874a                	mv	a4,s2
    800023c2:	86ce                	mv	a3,s3
    800023c4:	8652                	mv	a2,s4
    800023c6:	652c                	ld	a1,72(a0)
    800023c8:	6928                	ld	a0,80(a0)
    800023ca:	9f6ff0ef          	jal	800015c0 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800023ce:	70a2                	ld	ra,40(sp)
    800023d0:	7402                	ld	s0,32(sp)
    800023d2:	64e2                	ld	s1,24(sp)
    800023d4:	6942                	ld	s2,16(sp)
    800023d6:	69a2                	ld	s3,8(sp)
    800023d8:	6a02                	ld	s4,0(sp)
    800023da:	6145                	addi	sp,sp,48
    800023dc:	8082                	ret
    memmove((char *)dst, src, len);
    800023de:	0009061b          	sext.w	a2,s2
    800023e2:	85ce                	mv	a1,s3
    800023e4:	8552                	mv	a0,s4
    800023e6:	985fe0ef          	jal	80000d6a <memmove>
    return 0;
    800023ea:	8526                	mv	a0,s1
    800023ec:	b7cd                	j	800023ce <either_copyout+0x2c>

00000000800023ee <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800023ee:	7179                	addi	sp,sp,-48
    800023f0:	f406                	sd	ra,40(sp)
    800023f2:	f022                	sd	s0,32(sp)
    800023f4:	ec26                	sd	s1,24(sp)
    800023f6:	e84a                	sd	s2,16(sp)
    800023f8:	e44e                	sd	s3,8(sp)
    800023fa:	e052                	sd	s4,0(sp)
    800023fc:	1800                	addi	s0,sp,48
    800023fe:	8a2a                	mv	s4,a0
    80002400:	84ae                	mv	s1,a1
    80002402:	89b2                	mv	s3,a2
    80002404:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80002406:	d78ff0ef          	jal	8000197e <myproc>
  if (user_src) {
    8000240a:	c085                	beqz	s1,8000242a <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    8000240c:	874a                	mv	a4,s2
    8000240e:	86ce                	mv	a3,s3
    80002410:	8652                	mv	a2,s4
    80002412:	652c                	ld	a1,72(a0)
    80002414:	6928                	ld	a0,80(a0)
    80002416:	a70ff0ef          	jal	80001686 <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    8000241a:	70a2                	ld	ra,40(sp)
    8000241c:	7402                	ld	s0,32(sp)
    8000241e:	64e2                	ld	s1,24(sp)
    80002420:	6942                	ld	s2,16(sp)
    80002422:	69a2                	ld	s3,8(sp)
    80002424:	6a02                	ld	s4,0(sp)
    80002426:	6145                	addi	sp,sp,48
    80002428:	8082                	ret
    memmove(dst, (char *)src, len);
    8000242a:	0009061b          	sext.w	a2,s2
    8000242e:	85ce                	mv	a1,s3
    80002430:	8552                	mv	a0,s4
    80002432:	939fe0ef          	jal	80000d6a <memmove>
    return 0;
    80002436:	8526                	mv	a0,s1
    80002438:	b7cd                	j	8000241a <either_copyin+0x2c>

000000008000243a <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    8000243a:	715d                	addi	sp,sp,-80
    8000243c:	e486                	sd	ra,72(sp)
    8000243e:	e0a2                	sd	s0,64(sp)
    80002440:	fc26                	sd	s1,56(sp)
    80002442:	f84a                	sd	s2,48(sp)
    80002444:	f44e                	sd	s3,40(sp)
    80002446:	f052                	sd	s4,32(sp)
    80002448:	ec56                	sd	s5,24(sp)
    8000244a:	e85a                	sd	s6,16(sp)
    8000244c:	e45e                	sd	s7,8(sp)
    8000244e:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    80002450:	00006517          	auipc	a0,0x6
    80002454:	c2850513          	addi	a0,a0,-984 # 80008078 <etext+0x78>
    80002458:	8d4fe0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000245c:	00012497          	auipc	s1,0x12
    80002460:	de448493          	addi	s1,s1,-540 # 80014240 <proc+0x158>
    80002464:	00019917          	auipc	s2,0x19
    80002468:	9dc90913          	addi	s2,s2,-1572 # 8001ae40 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000246c:	4b19                	li	s6,6
      state = states[p->state];
    else
      state = "???";
    8000246e:	00006997          	auipc	s3,0x6
    80002472:	db298993          	addi	s3,s3,-590 # 80008220 <etext+0x220>
    printk("%d %s %s", p->pid, state, p->name);
    80002476:	00006a97          	auipc	s5,0x6
    8000247a:	db2a8a93          	addi	s5,s5,-590 # 80008228 <etext+0x228>
    printk("\n");
    8000247e:	00006a17          	auipc	s4,0x6
    80002482:	bfaa0a13          	addi	s4,s4,-1030 # 80008078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002486:	00006b97          	auipc	s7,0x6
    8000248a:	312b8b93          	addi	s7,s7,786 # 80008798 <states.0>
    8000248e:	a829                	j	800024a8 <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002490:	edc6a583          	lw	a1,-292(a3)
    80002494:	8556                	mv	a0,s5
    80002496:	896fe0ef          	jal	8000052c <printk>
    printk("\n");
    8000249a:	8552                	mv	a0,s4
    8000249c:	890fe0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    800024a0:	1b048493          	addi	s1,s1,432
    800024a4:	03248263          	beq	s1,s2,800024c8 <procdump+0x8e>
    if (p->state == UNUSED)
    800024a8:	86a6                	mv	a3,s1
    800024aa:	ec04a783          	lw	a5,-320(s1)
    800024ae:	dbed                	beqz	a5,800024a0 <procdump+0x66>
      state = "???";
    800024b0:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800024b2:	fcfb6fe3          	bltu	s6,a5,80002490 <procdump+0x56>
    800024b6:	02079713          	slli	a4,a5,0x20
    800024ba:	01d75793          	srli	a5,a4,0x1d
    800024be:	97de                	add	a5,a5,s7
    800024c0:	6390                	ld	a2,0(a5)
    800024c2:	f679                	bnez	a2,80002490 <procdump+0x56>
      state = "???";
    800024c4:	864e                	mv	a2,s3
    800024c6:	b7e9                	j	80002490 <procdump+0x56>
  }
}
    800024c8:	60a6                	ld	ra,72(sp)
    800024ca:	6406                	ld	s0,64(sp)
    800024cc:	74e2                	ld	s1,56(sp)
    800024ce:	7942                	ld	s2,48(sp)
    800024d0:	79a2                	ld	s3,40(sp)
    800024d2:	7a02                	ld	s4,32(sp)
    800024d4:	6ae2                	ld	s5,24(sp)
    800024d6:	6b42                	ld	s6,16(sp)
    800024d8:	6ba2                	ld	s7,8(sp)
    800024da:	6161                	addi	sp,sp,80
    800024dc:	8082                	ret

00000000800024de <kpause_proc>:

/* MODULE 1: Process Pause/Resume */
int
kpause_proc(int pid)
{
    800024de:	7139                	addi	sp,sp,-64
    800024e0:	fc06                	sd	ra,56(sp)
    800024e2:	f822                	sd	s0,48(sp)
    800024e4:	ec4e                	sd	s3,24(sp)
    800024e6:	0080                	addi	s0,sp,64
  struct proc *p;

  if (pid <= 1)
    800024e8:	4785                	li	a5,1
    800024ea:	12a7d463          	bge	a5,a0,80002612 <kpause_proc+0x134>
    800024ee:	f426                	sd	s1,40(sp)
    800024f0:	f04a                	sd	s2,32(sp)
    800024f2:	892a                	mv	s2,a0
    return -1; // Cannot pause initproc (PID 1) or invalid PID

  for (p = proc; p < &proc[NPROC]; p++) {
    800024f4:	00012497          	auipc	s1,0x12
    800024f8:	bf448493          	addi	s1,s1,-1036 # 800140e8 <proc>
    800024fc:	00018997          	auipc	s3,0x18
    80002500:	7ec98993          	addi	s3,s3,2028 # 8001ace8 <tickslock>
    acquire(&p->lock);
    80002504:	8526                	mv	a0,s1
    80002506:	f44fe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    8000250a:	58dc                	lw	a5,52(s1)
    8000250c:	01278d63          	beq	a5,s2,80002526 <kpause_proc+0x48>
          release(&p->lock);
          yield();
        }
      }
    }
    release(&p->lock);
    80002510:	8526                	mv	a0,s1
    80002512:	fc0fe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002516:	1b048493          	addi	s1,s1,432
    8000251a:	ff3495e3          	bne	s1,s3,80002504 <kpause_proc+0x26>
  }
  return -1;
    8000251e:	59fd                	li	s3,-1
    80002520:	74a2                	ld	s1,40(sp)
    80002522:	7902                	ld	s2,32(sp)
    80002524:	a86d                	j	800025de <kpause_proc+0x100>
      if (p->state != RUNNABLE && p->state != RUNNING && p->state != SLEEPING) {
    80002526:	4c9c                	lw	a5,24(s1)
    80002528:	37f9                	addiw	a5,a5,-2
    8000252a:	4709                	li	a4,2
    8000252c:	06f76063          	bltu	a4,a5,8000258c <kpause_proc+0xae>
      if (p->paused || p->state == PAUSED) {
    80002530:	02c4a983          	lw	s3,44(s1)
    80002534:	06099363          	bnez	s3,8000259a <kpause_proc+0xbc>
      p->paused = 1;
    80002538:	4785                	li	a5,1
    8000253a:	d4dc                	sw	a5,44(s1)
      if (p == myproc()) {
    8000253c:	c42ff0ef          	jal	8000197e <myproc>
    80002540:	06950463          	beq	a0,s1,800025a8 <kpause_proc+0xca>
      } else if (p->state == RUNNABLE) {
    80002544:	4c98                	lw	a4,24(s1)
    80002546:	478d                	li	a5,3
    80002548:	06f70a63          	beq	a4,a5,800025bc <kpause_proc+0xde>
    8000254c:	e852                	sd	s4,16(sp)
    8000254e:	e456                	sd	s5,8(sp)
    80002550:	e05a                	sd	s6,0(sp)
        release(&p->lock);
    80002552:	8526                	mv	a0,s1
    80002554:	f7efe0ef          	jal	80000cd2 <release>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    80002558:	4a15                	li	s4,5
          if (p->state == PAUSED) {
    8000255a:	4a99                	li	s5,6
          if (p->state == RUNNABLE) {
    8000255c:	4b0d                	li	s6,3
          acquire(&p->lock);
    8000255e:	8526                	mv	a0,s1
    80002560:	eeafe0ef          	jal	80000c4a <acquire>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    80002564:	58dc                	lw	a5,52(s1)
    80002566:	07279363          	bne	a5,s2,800025cc <kpause_proc+0xee>
    8000256a:	4c9c                	lw	a5,24(s1)
    8000256c:	07478063          	beq	a5,s4,800025cc <kpause_proc+0xee>
    80002570:	0284a983          	lw	s3,40(s1)
    80002574:	04099c63          	bnez	s3,800025cc <kpause_proc+0xee>
          if (p->state == PAUSED) {
    80002578:	07578963          	beq	a5,s5,800025ea <kpause_proc+0x10c>
          if (p->state == RUNNABLE) {
    8000257c:	09678063          	beq	a5,s6,800025fc <kpause_proc+0x11e>
          release(&p->lock);
    80002580:	8526                	mv	a0,s1
    80002582:	f50fe0ef          	jal	80000cd2 <release>
          yield();
    80002586:	a11ff0ef          	jal	80001f96 <yield>
          acquire(&p->lock);
    8000258a:	bfd1                	j	8000255e <kpause_proc+0x80>
        release(&p->lock);
    8000258c:	8526                	mv	a0,s1
    8000258e:	f44fe0ef          	jal	80000cd2 <release>
        return -1; // Cannot pause if not in an active state (e.g. ZOMBIE or UNUSED)
    80002592:	59fd                	li	s3,-1
    80002594:	74a2                	ld	s1,40(sp)
    80002596:	7902                	ld	s2,32(sp)
    80002598:	a099                	j	800025de <kpause_proc+0x100>
        release(&p->lock);
    8000259a:	8526                	mv	a0,s1
    8000259c:	f36fe0ef          	jal	80000cd2 <release>
        return -1; // Process is already paused or pause requested
    800025a0:	59fd                	li	s3,-1
    800025a2:	74a2                	ld	s1,40(sp)
    800025a4:	7902                	ld	s2,32(sp)
    800025a6:	a825                	j	800025de <kpause_proc+0x100>
        p->state = PAUSED;
    800025a8:	4799                	li	a5,6
    800025aa:	cc9c                	sw	a5,24(s1)
        sched();
    800025ac:	92fff0ef          	jal	80001eda <sched>
        release(&p->lock);
    800025b0:	8526                	mv	a0,s1
    800025b2:	f20fe0ef          	jal	80000cd2 <release>
        return 0;
    800025b6:	74a2                	ld	s1,40(sp)
    800025b8:	7902                	ld	s2,32(sp)
    800025ba:	a015                	j	800025de <kpause_proc+0x100>
        p->state = PAUSED;
    800025bc:	4799                	li	a5,6
    800025be:	cc9c                	sw	a5,24(s1)
        release(&p->lock);
    800025c0:	8526                	mv	a0,s1
    800025c2:	f10fe0ef          	jal	80000cd2 <release>
        return 0;
    800025c6:	74a2                	ld	s1,40(sp)
    800025c8:	7902                	ld	s2,32(sp)
    800025ca:	a811                	j	800025de <kpause_proc+0x100>
            release(&p->lock);
    800025cc:	8526                	mv	a0,s1
    800025ce:	f04fe0ef          	jal	80000cd2 <release>
            return -1;
    800025d2:	59fd                	li	s3,-1
    800025d4:	74a2                	ld	s1,40(sp)
    800025d6:	7902                	ld	s2,32(sp)
    800025d8:	6a42                	ld	s4,16(sp)
    800025da:	6aa2                	ld	s5,8(sp)
    800025dc:	6b02                	ld	s6,0(sp)
}
    800025de:	854e                	mv	a0,s3
    800025e0:	70e2                	ld	ra,56(sp)
    800025e2:	7442                	ld	s0,48(sp)
    800025e4:	69e2                	ld	s3,24(sp)
    800025e6:	6121                	addi	sp,sp,64
    800025e8:	8082                	ret
            release(&p->lock);
    800025ea:	8526                	mv	a0,s1
    800025ec:	ee6fe0ef          	jal	80000cd2 <release>
            return 0;
    800025f0:	74a2                	ld	s1,40(sp)
    800025f2:	7902                	ld	s2,32(sp)
    800025f4:	6a42                	ld	s4,16(sp)
    800025f6:	6aa2                	ld	s5,8(sp)
    800025f8:	6b02                	ld	s6,0(sp)
    800025fa:	b7d5                	j	800025de <kpause_proc+0x100>
            p->state = PAUSED;
    800025fc:	4799                	li	a5,6
    800025fe:	cc9c                	sw	a5,24(s1)
            release(&p->lock);
    80002600:	8526                	mv	a0,s1
    80002602:	ed0fe0ef          	jal	80000cd2 <release>
            return 0;
    80002606:	74a2                	ld	s1,40(sp)
    80002608:	7902                	ld	s2,32(sp)
    8000260a:	6a42                	ld	s4,16(sp)
    8000260c:	6aa2                	ld	s5,8(sp)
    8000260e:	6b02                	ld	s6,0(sp)
    80002610:	b7f9                	j	800025de <kpause_proc+0x100>
    return -1; // Cannot pause initproc (PID 1) or invalid PID
    80002612:	59fd                	li	s3,-1
    80002614:	b7e9                	j	800025de <kpause_proc+0x100>

0000000080002616 <kresume_proc>:
int
kresume_proc(int pid)
{
  struct proc *p;

  if (pid <= 0)
    80002616:	06a05963          	blez	a0,80002688 <kresume_proc+0x72>
{
    8000261a:	7179                	addi	sp,sp,-48
    8000261c:	f406                	sd	ra,40(sp)
    8000261e:	f022                	sd	s0,32(sp)
    80002620:	ec26                	sd	s1,24(sp)
    80002622:	e84a                	sd	s2,16(sp)
    80002624:	e44e                	sd	s3,8(sp)
    80002626:	1800                	addi	s0,sp,48
    80002628:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000262a:	00012497          	auipc	s1,0x12
    8000262e:	abe48493          	addi	s1,s1,-1346 # 800140e8 <proc>
    80002632:	00018997          	auipc	s3,0x18
    80002636:	6b698993          	addi	s3,s3,1718 # 8001ace8 <tickslock>
    acquire(&p->lock);
    8000263a:	8526                	mv	a0,s1
    8000263c:	e0efe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    80002640:	58dc                	lw	a5,52(s1)
    80002642:	01278b63          	beq	a5,s2,80002658 <kresume_proc+0x42>
      p->paused = 0;
      p->state = RUNNABLE;
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002646:	8526                	mv	a0,s1
    80002648:	e8afe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000264c:	1b048493          	addi	s1,s1,432
    80002650:	ff3495e3          	bne	s1,s3,8000263a <kresume_proc+0x24>
  }
  return -1;
    80002654:	557d                	li	a0,-1
    80002656:	a829                	j	80002670 <kresume_proc+0x5a>
      if (p->state != PAUSED) {
    80002658:	4c98                	lw	a4,24(s1)
    8000265a:	4799                	li	a5,6
    8000265c:	02f71163          	bne	a4,a5,8000267e <kresume_proc+0x68>
      p->paused = 0;
    80002660:	0204a623          	sw	zero,44(s1)
      p->state = RUNNABLE;
    80002664:	478d                	li	a5,3
    80002666:	cc9c                	sw	a5,24(s1)
      release(&p->lock);
    80002668:	8526                	mv	a0,s1
    8000266a:	e68fe0ef          	jal	80000cd2 <release>
      return 0;
    8000266e:	4501                	li	a0,0
}
    80002670:	70a2                	ld	ra,40(sp)
    80002672:	7402                	ld	s0,32(sp)
    80002674:	64e2                	ld	s1,24(sp)
    80002676:	6942                	ld	s2,16(sp)
    80002678:	69a2                	ld	s3,8(sp)
    8000267a:	6145                	addi	sp,sp,48
    8000267c:	8082                	ret
        release(&p->lock);
    8000267e:	8526                	mv	a0,s1
    80002680:	e52fe0ef          	jal	80000cd2 <release>
        return -1; // Process is not in PAUSED state
    80002684:	557d                	li	a0,-1
    80002686:	b7ed                	j	80002670 <kresume_proc+0x5a>
    return -1;
    80002688:	557d                	li	a0,-1
}
    8000268a:	8082                	ret

000000008000268c <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    8000268c:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002690:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    80002694:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80002696:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80002698:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    8000269c:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800026a0:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800026a4:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800026a8:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800026ac:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800026b0:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800026b4:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800026b8:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800026bc:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800026c0:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800026c4:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800026c8:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800026ca:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800026cc:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800026d0:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800026d4:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800026d8:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800026dc:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800026e0:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800026e4:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800026e8:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800026ec:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800026f0:	0685bd83          	ld	s11,104(a1)
        
        ret
    800026f4:	8082                	ret

00000000800026f6 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800026f6:	1141                	addi	sp,sp,-16
    800026f8:	e406                	sd	ra,8(sp)
    800026fa:	e022                	sd	s0,0(sp)
    800026fc:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800026fe:	00006597          	auipc	a1,0x6
    80002702:	b7258593          	addi	a1,a1,-1166 # 80008270 <etext+0x270>
    80002706:	00018517          	auipc	a0,0x18
    8000270a:	5e250513          	addi	a0,a0,1506 # 8001ace8 <tickslock>
    8000270e:	cbcfe0ef          	jal	80000bca <initlock>
}
    80002712:	60a2                	ld	ra,8(sp)
    80002714:	6402                	ld	s0,0(sp)
    80002716:	0141                	addi	sp,sp,16
    80002718:	8082                	ret

000000008000271a <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000271a:	1141                	addi	sp,sp,-16
    8000271c:	e406                	sd	ra,8(sp)
    8000271e:	e022                	sd	s0,0(sp)
    80002720:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002722:	00003797          	auipc	a5,0x3
    80002726:	64e78793          	addi	a5,a5,1614 # 80005d70 <kernelvec>
    8000272a:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    8000272e:	60a2                	ld	ra,8(sp)
    80002730:	6402                	ld	s0,0(sp)
    80002732:	0141                	addi	sp,sp,16
    80002734:	8082                	ret

0000000080002736 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002736:	1141                	addi	sp,sp,-16
    80002738:	e406                	sd	ra,8(sp)
    8000273a:	e022                	sd	s0,0(sp)
    8000273c:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000273e:	a40ff0ef          	jal	8000197e <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002742:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002746:	04000737          	lui	a4,0x4000
    8000274a:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000274c:	0732                	slli	a4,a4,0xc
    8000274e:	00005797          	auipc	a5,0x5
    80002752:	8b278793          	addi	a5,a5,-1870 # 80007000 <_trampoline>
    80002756:	00005697          	auipc	a3,0x5
    8000275a:	8aa68693          	addi	a3,a3,-1878 # 80007000 <_trampoline>
    8000275e:	8f95                	sub	a5,a5,a3
    80002760:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002762:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002766:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    80002768:	18002773          	csrr	a4,satp
    8000276c:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    8000276e:	6d38                	ld	a4,88(a0)
    80002770:	613c                	ld	a5,64(a0)
    80002772:	6685                	lui	a3,0x1
    80002774:	97b6                	add	a5,a5,a3
    80002776:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002778:	6d3c                	ld	a5,88(a0)
    8000277a:	00000717          	auipc	a4,0x0
    8000277e:	0fc70713          	addi	a4,a4,252 # 80002876 <usertrap>
    80002782:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    80002784:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    80002786:	8712                	mv	a4,tp
    80002788:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    8000278a:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    8000278e:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002792:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80002796:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    8000279a:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    8000279c:	6f9c                	ld	a5,24(a5)
    8000279e:	14179073          	csrw	sepc,a5
}
    800027a2:	60a2                	ld	ra,8(sp)
    800027a4:	6402                	ld	s0,0(sp)
    800027a6:	0141                	addi	sp,sp,16
    800027a8:	8082                	ret

00000000800027aa <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800027aa:	1141                	addi	sp,sp,-16
    800027ac:	e406                	sd	ra,8(sp)
    800027ae:	e022                	sd	s0,0(sp)
    800027b0:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    800027b2:	998ff0ef          	jal	8000194a <cpuid>
    800027b6:	cd11                	beqz	a0,800027d2 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    800027b8:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800027bc:	000f4737          	lui	a4,0xf4
    800027c0:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800027c4:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800027c6:	14d79073          	csrw	stimecmp,a5
}
    800027ca:	60a2                	ld	ra,8(sp)
    800027cc:	6402                	ld	s0,0(sp)
    800027ce:	0141                	addi	sp,sp,16
    800027d0:	8082                	ret
    acquire(&tickslock);
    800027d2:	00018517          	auipc	a0,0x18
    800027d6:	51650513          	addi	a0,a0,1302 # 8001ace8 <tickslock>
    800027da:	c70fe0ef          	jal	80000c4a <acquire>
    ticks++;
    800027de:	00009717          	auipc	a4,0x9
    800027e2:	3da70713          	addi	a4,a4,986 # 8000bbb8 <ticks>
    800027e6:	431c                	lw	a5,0(a4)
    800027e8:	2785                	addiw	a5,a5,1
    800027ea:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800027ec:	853a                	mv	a0,a4
    800027ee:	873ff0ef          	jal	80002060 <wakeup>
    release(&tickslock);
    800027f2:	00018517          	auipc	a0,0x18
    800027f6:	4f650513          	addi	a0,a0,1270 # 8001ace8 <tickslock>
    800027fa:	cd8fe0ef          	jal	80000cd2 <release>
    800027fe:	bf6d                	j	800027b8 <clockintr+0xe>

0000000080002800 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002800:	1101                	addi	sp,sp,-32
    80002802:	ec06                	sd	ra,24(sp)
    80002804:	e822                	sd	s0,16(sp)
    80002806:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    80002808:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    8000280c:	57fd                	li	a5,-1
    8000280e:	17fe                	slli	a5,a5,0x3f
    80002810:	07a5                	addi	a5,a5,9
    80002812:	00f70c63          	beq	a4,a5,8000282a <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    80002816:	57fd                	li	a5,-1
    80002818:	17fe                	slli	a5,a5,0x3f
    8000281a:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    8000281c:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    8000281e:	04f70863          	beq	a4,a5,8000286e <devintr+0x6e>
  }
}
    80002822:	60e2                	ld	ra,24(sp)
    80002824:	6442                	ld	s0,16(sp)
    80002826:	6105                	addi	sp,sp,32
    80002828:	8082                	ret
    8000282a:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    8000282c:	5f2030ef          	jal	80005e1e <plic_claim>
    80002830:	872a                	mv	a4,a0
    80002832:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80002834:	47a9                	li	a5,10
    80002836:	00f50963          	beq	a0,a5,80002848 <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    8000283a:	4785                	li	a5,1
    8000283c:	00f50963          	beq	a0,a5,8000284e <devintr+0x4e>
    return 1;
    80002840:	4505                	li	a0,1
    } else if (irq) {
    80002842:	eb09                	bnez	a4,80002854 <devintr+0x54>
    80002844:	64a2                	ld	s1,8(sp)
    80002846:	bff1                	j	80002822 <devintr+0x22>
      uartintr();
    80002848:	9c8fe0ef          	jal	80000a10 <uartintr>
    if (irq)
    8000284c:	a819                	j	80002862 <devintr+0x62>
      virtio_disk_intr();
    8000284e:	28d030ef          	jal	800062da <virtio_disk_intr>
    if (irq)
    80002852:	a801                	j	80002862 <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    80002854:	85ba                	mv	a1,a4
    80002856:	00006517          	auipc	a0,0x6
    8000285a:	a2250513          	addi	a0,a0,-1502 # 80008278 <etext+0x278>
    8000285e:	ccffd0ef          	jal	8000052c <printk>
      plic_complete(irq);
    80002862:	8526                	mv	a0,s1
    80002864:	5dc030ef          	jal	80005e40 <plic_complete>
    return 1;
    80002868:	4505                	li	a0,1
    8000286a:	64a2                	ld	s1,8(sp)
    8000286c:	bf5d                	j	80002822 <devintr+0x22>
    clockintr();
    8000286e:	f3dff0ef          	jal	800027aa <clockintr>
    return 2;
    80002872:	4509                	li	a0,2
    80002874:	b77d                	j	80002822 <devintr+0x22>

0000000080002876 <usertrap>:
{
    80002876:	1101                	addi	sp,sp,-32
    80002878:	ec06                	sd	ra,24(sp)
    8000287a:	e822                	sd	s0,16(sp)
    8000287c:	e426                	sd	s1,8(sp)
    8000287e:	e04a                	sd	s2,0(sp)
    80002880:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002882:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    80002886:	1007f793          	andi	a5,a5,256
    8000288a:	eba5                	bnez	a5,800028fa <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    8000288c:	00003797          	auipc	a5,0x3
    80002890:	4e478793          	addi	a5,a5,1252 # 80005d70 <kernelvec>
    80002894:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002898:	8e6ff0ef          	jal	8000197e <myproc>
    8000289c:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    8000289e:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028a0:	14102773          	csrr	a4,sepc
    800028a4:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    800028a6:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    800028aa:	47a1                	li	a5,8
    800028ac:	04f70d63          	beq	a4,a5,80002906 <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    800028b0:	f51ff0ef          	jal	80002800 <devintr>
    800028b4:	892a                	mv	s2,a0
    800028b6:	e525                	bnez	a0,8000291e <usertrap+0xa8>
    800028b8:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800028bc:	47bd                	li	a5,15
    800028be:	08f70e63          	beq	a4,a5,8000295a <usertrap+0xe4>
    800028c2:	14202773          	csrr	a4,scause
    800028c6:	47b5                	li	a5,13
    800028c8:	08f70963          	beq	a4,a5,8000295a <usertrap+0xe4>
    800028cc:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800028d0:	58d0                	lw	a2,52(s1)
    800028d2:	00006517          	auipc	a0,0x6
    800028d6:	9e650513          	addi	a0,a0,-1562 # 800082b8 <etext+0x2b8>
    800028da:	c53fd0ef          	jal	8000052c <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028de:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800028e2:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800028e6:	00006517          	auipc	a0,0x6
    800028ea:	a0250513          	addi	a0,a0,-1534 # 800082e8 <etext+0x2e8>
    800028ee:	c3ffd0ef          	jal	8000052c <printk>
    setkilled(p);
    800028f2:	8526                	mv	a0,s1
    800028f4:	945ff0ef          	jal	80002238 <setkilled>
    800028f8:	a01d                	j	8000291e <usertrap+0xa8>
    panic("usertrap: not from user mode");
    800028fa:	00006517          	auipc	a0,0x6
    800028fe:	99e50513          	addi	a0,a0,-1634 # 80008298 <etext+0x298>
    80002902:	f55fd0ef          	jal	80000856 <panic>
    if (killed(p))
    80002906:	969ff0ef          	jal	8000226e <killed>
    8000290a:	e521                	bnez	a0,80002952 <usertrap+0xdc>
    p->trapframe->epc += 4;
    8000290c:	6cb8                	ld	a4,88(s1)
    8000290e:	6f1c                	ld	a5,24(a4)
    80002910:	0791                	addi	a5,a5,4
    80002912:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80002914:	10016073          	csrsi	sstatus,2
    syscall();
    80002918:	256000ef          	jal	80002b6e <syscall>
  int which_dev = 0;
    8000291c:	4901                	li	s2,0
  if (killed(p))
    8000291e:	8526                	mv	a0,s1
    80002920:	94fff0ef          	jal	8000226e <killed>
    80002924:	e921                	bnez	a0,80002974 <usertrap+0xfe>
  if (p->paused)
    80002926:	54dc                	lw	a5,44(s1)
    80002928:	ebb1                	bnez	a5,8000297c <usertrap+0x106>
  else if (which_dev == 2)
    8000292a:	4789                	li	a5,2
    8000292c:	04f90b63          	beq	s2,a5,80002982 <usertrap+0x10c>
  if (killed(p))
    80002930:	8526                	mv	a0,s1
    80002932:	93dff0ef          	jal	8000226e <killed>
    80002936:	e929                	bnez	a0,80002988 <usertrap+0x112>
  prepare_return();
    80002938:	dffff0ef          	jal	80002736 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    8000293c:	68a8                	ld	a0,80(s1)
    8000293e:	8131                	srli	a0,a0,0xc
}
    80002940:	57fd                	li	a5,-1
    80002942:	17fe                	slli	a5,a5,0x3f
    80002944:	8d5d                	or	a0,a0,a5
    80002946:	60e2                	ld	ra,24(sp)
    80002948:	6442                	ld	s0,16(sp)
    8000294a:	64a2                	ld	s1,8(sp)
    8000294c:	6902                	ld	s2,0(sp)
    8000294e:	6105                	addi	sp,sp,32
    80002950:	8082                	ret
      kexit(-1);
    80002952:	557d                	li	a0,-1
    80002954:	fc8ff0ef          	jal	8000211c <kexit>
    80002958:	bf55                	j	8000290c <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    8000295a:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    8000295e:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80002962:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80002964:	0016b693          	seqz	a3,a3
    80002968:	64ac                	ld	a1,72(s1)
    8000296a:	68a8                	ld	a0,80(s1)
    8000296c:	bd9fe0ef          	jal	80001544 <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002970:	f55d                	bnez	a0,8000291e <usertrap+0xa8>
    80002972:	bfa9                	j	800028cc <usertrap+0x56>
    kexit(-1);
    80002974:	557d                	li	a0,-1
    80002976:	fa6ff0ef          	jal	8000211c <kexit>
    8000297a:	b775                	j	80002926 <usertrap+0xb0>
    pause_yield();
    8000297c:	e46ff0ef          	jal	80001fc2 <pause_yield>
    80002980:	bf45                	j	80002930 <usertrap+0xba>
    yield();
    80002982:	e14ff0ef          	jal	80001f96 <yield>
    80002986:	b76d                	j	80002930 <usertrap+0xba>
    kexit(-1);
    80002988:	557d                	li	a0,-1
    8000298a:	f92ff0ef          	jal	8000211c <kexit>
    8000298e:	b76d                	j	80002938 <usertrap+0xc2>

0000000080002990 <kerneltrap>:
{
    80002990:	7179                	addi	sp,sp,-48
    80002992:	f406                	sd	ra,40(sp)
    80002994:	f022                	sd	s0,32(sp)
    80002996:	ec26                	sd	s1,24(sp)
    80002998:	e84a                	sd	s2,16(sp)
    8000299a:	e44e                	sd	s3,8(sp)
    8000299c:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    8000299e:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800029a2:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    800029a6:	142027f3          	csrr	a5,scause
    800029aa:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    800029ac:	1004f793          	andi	a5,s1,256
    800029b0:	c795                	beqz	a5,800029dc <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800029b2:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800029b6:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    800029b8:	eb85                	bnez	a5,800029e8 <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    800029ba:	e47ff0ef          	jal	80002800 <devintr>
    800029be:	c91d                	beqz	a0,800029f4 <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    800029c0:	4789                	li	a5,2
    800029c2:	04f50a63          	beq	a0,a5,80002a16 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    800029c6:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800029ca:	10049073          	csrw	sstatus,s1
}
    800029ce:	70a2                	ld	ra,40(sp)
    800029d0:	7402                	ld	s0,32(sp)
    800029d2:	64e2                	ld	s1,24(sp)
    800029d4:	6942                	ld	s2,16(sp)
    800029d6:	69a2                	ld	s3,8(sp)
    800029d8:	6145                	addi	sp,sp,48
    800029da:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800029dc:	00006517          	auipc	a0,0x6
    800029e0:	93450513          	addi	a0,a0,-1740 # 80008310 <etext+0x310>
    800029e4:	e73fd0ef          	jal	80000856 <panic>
    panic("kerneltrap: interrupts enabled");
    800029e8:	00006517          	auipc	a0,0x6
    800029ec:	95050513          	addi	a0,a0,-1712 # 80008338 <etext+0x338>
    800029f0:	e67fd0ef          	jal	80000856 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800029f4:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800029f8:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    800029fc:	85ce                	mv	a1,s3
    800029fe:	00006517          	auipc	a0,0x6
    80002a02:	95a50513          	addi	a0,a0,-1702 # 80008358 <etext+0x358>
    80002a06:	b27fd0ef          	jal	8000052c <printk>
    panic("kerneltrap");
    80002a0a:	00006517          	auipc	a0,0x6
    80002a0e:	97650513          	addi	a0,a0,-1674 # 80008380 <etext+0x380>
    80002a12:	e45fd0ef          	jal	80000856 <panic>
  if (which_dev == 2 && myproc() != 0)
    80002a16:	f69fe0ef          	jal	8000197e <myproc>
    80002a1a:	d555                	beqz	a0,800029c6 <kerneltrap+0x36>
    yield();
    80002a1c:	d7aff0ef          	jal	80001f96 <yield>
    80002a20:	b75d                	j	800029c6 <kerneltrap+0x36>

0000000080002a22 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002a22:	1101                	addi	sp,sp,-32
    80002a24:	ec06                	sd	ra,24(sp)
    80002a26:	e822                	sd	s0,16(sp)
    80002a28:	e426                	sd	s1,8(sp)
    80002a2a:	1000                	addi	s0,sp,32
    80002a2c:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002a2e:	f51fe0ef          	jal	8000197e <myproc>
  switch (n) {
    80002a32:	4795                	li	a5,5
    80002a34:	0497e163          	bltu	a5,s1,80002a76 <argraw+0x54>
    80002a38:	048a                	slli	s1,s1,0x2
    80002a3a:	00006717          	auipc	a4,0x6
    80002a3e:	d9670713          	addi	a4,a4,-618 # 800087d0 <states.0+0x38>
    80002a42:	94ba                	add	s1,s1,a4
    80002a44:	409c                	lw	a5,0(s1)
    80002a46:	97ba                	add	a5,a5,a4
    80002a48:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002a4a:	6d3c                	ld	a5,88(a0)
    80002a4c:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002a4e:	60e2                	ld	ra,24(sp)
    80002a50:	6442                	ld	s0,16(sp)
    80002a52:	64a2                	ld	s1,8(sp)
    80002a54:	6105                	addi	sp,sp,32
    80002a56:	8082                	ret
    return p->trapframe->a1;
    80002a58:	6d3c                	ld	a5,88(a0)
    80002a5a:	7fa8                	ld	a0,120(a5)
    80002a5c:	bfcd                	j	80002a4e <argraw+0x2c>
    return p->trapframe->a2;
    80002a5e:	6d3c                	ld	a5,88(a0)
    80002a60:	63c8                	ld	a0,128(a5)
    80002a62:	b7f5                	j	80002a4e <argraw+0x2c>
    return p->trapframe->a3;
    80002a64:	6d3c                	ld	a5,88(a0)
    80002a66:	67c8                	ld	a0,136(a5)
    80002a68:	b7dd                	j	80002a4e <argraw+0x2c>
    return p->trapframe->a4;
    80002a6a:	6d3c                	ld	a5,88(a0)
    80002a6c:	6bc8                	ld	a0,144(a5)
    80002a6e:	b7c5                	j	80002a4e <argraw+0x2c>
    return p->trapframe->a5;
    80002a70:	6d3c                	ld	a5,88(a0)
    80002a72:	6fc8                	ld	a0,152(a5)
    80002a74:	bfe9                	j	80002a4e <argraw+0x2c>
  panic("argraw");
    80002a76:	00006517          	auipc	a0,0x6
    80002a7a:	91a50513          	addi	a0,a0,-1766 # 80008390 <etext+0x390>
    80002a7e:	dd9fd0ef          	jal	80000856 <panic>

0000000080002a82 <fetchaddr>:
{
    80002a82:	1101                	addi	sp,sp,-32
    80002a84:	ec06                	sd	ra,24(sp)
    80002a86:	e822                	sd	s0,16(sp)
    80002a88:	e426                	sd	s1,8(sp)
    80002a8a:	e04a                	sd	s2,0(sp)
    80002a8c:	1000                	addi	s0,sp,32
    80002a8e:	84aa                	mv	s1,a0
    80002a90:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002a92:	eedfe0ef          	jal	8000197e <myproc>
  if (addr >= p->sz ||
    80002a96:	652c                	ld	a1,72(a0)
    80002a98:	02b4f663          	bgeu	s1,a1,80002ac4 <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002a9c:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80002aa0:	02f5e463          	bltu	a1,a5,80002ac8 <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002aa4:	4721                	li	a4,8
    80002aa6:	86a6                	mv	a3,s1
    80002aa8:	864a                	mv	a2,s2
    80002aaa:	6928                	ld	a0,80(a0)
    80002aac:	bdbfe0ef          	jal	80001686 <copyin>
    80002ab0:	00a03533          	snez	a0,a0
    80002ab4:	40a0053b          	negw	a0,a0
}
    80002ab8:	60e2                	ld	ra,24(sp)
    80002aba:	6442                	ld	s0,16(sp)
    80002abc:	64a2                	ld	s1,8(sp)
    80002abe:	6902                	ld	s2,0(sp)
    80002ac0:	6105                	addi	sp,sp,32
    80002ac2:	8082                	ret
    return -1;
    80002ac4:	557d                	li	a0,-1
    80002ac6:	bfcd                	j	80002ab8 <fetchaddr+0x36>
    80002ac8:	557d                	li	a0,-1
    80002aca:	b7fd                	j	80002ab8 <fetchaddr+0x36>

0000000080002acc <fetchstr>:
{
    80002acc:	7179                	addi	sp,sp,-48
    80002ace:	f406                	sd	ra,40(sp)
    80002ad0:	f022                	sd	s0,32(sp)
    80002ad2:	ec26                	sd	s1,24(sp)
    80002ad4:	e84a                	sd	s2,16(sp)
    80002ad6:	e44e                	sd	s3,8(sp)
    80002ad8:	1800                	addi	s0,sp,48
    80002ada:	89aa                	mv	s3,a0
    80002adc:	84ae                	mv	s1,a1
    80002ade:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002ae0:	e9ffe0ef          	jal	8000197e <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80002ae4:	874a                	mv	a4,s2
    80002ae6:	86ce                	mv	a3,s3
    80002ae8:	8626                	mv	a2,s1
    80002aea:	652c                	ld	a1,72(a0)
    80002aec:	6928                	ld	a0,80(a0)
    80002aee:	c35fe0ef          	jal	80001722 <copyinstr>
    80002af2:	00054c63          	bltz	a0,80002b0a <fetchstr+0x3e>
  return strlen(buf);
    80002af6:	8526                	mv	a0,s1
    80002af8:	b9cfe0ef          	jal	80000e94 <strlen>
}
    80002afc:	70a2                	ld	ra,40(sp)
    80002afe:	7402                	ld	s0,32(sp)
    80002b00:	64e2                	ld	s1,24(sp)
    80002b02:	6942                	ld	s2,16(sp)
    80002b04:	69a2                	ld	s3,8(sp)
    80002b06:	6145                	addi	sp,sp,48
    80002b08:	8082                	ret
    return -1;
    80002b0a:	557d                	li	a0,-1
    80002b0c:	bfc5                	j	80002afc <fetchstr+0x30>

0000000080002b0e <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002b0e:	1101                	addi	sp,sp,-32
    80002b10:	ec06                	sd	ra,24(sp)
    80002b12:	e822                	sd	s0,16(sp)
    80002b14:	e426                	sd	s1,8(sp)
    80002b16:	1000                	addi	s0,sp,32
    80002b18:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b1a:	f09ff0ef          	jal	80002a22 <argraw>
    80002b1e:	c088                	sw	a0,0(s1)
}
    80002b20:	60e2                	ld	ra,24(sp)
    80002b22:	6442                	ld	s0,16(sp)
    80002b24:	64a2                	ld	s1,8(sp)
    80002b26:	6105                	addi	sp,sp,32
    80002b28:	8082                	ret

0000000080002b2a <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002b2a:	1101                	addi	sp,sp,-32
    80002b2c:	ec06                	sd	ra,24(sp)
    80002b2e:	e822                	sd	s0,16(sp)
    80002b30:	e426                	sd	s1,8(sp)
    80002b32:	1000                	addi	s0,sp,32
    80002b34:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b36:	eedff0ef          	jal	80002a22 <argraw>
    80002b3a:	e088                	sd	a0,0(s1)
}
    80002b3c:	60e2                	ld	ra,24(sp)
    80002b3e:	6442                	ld	s0,16(sp)
    80002b40:	64a2                	ld	s1,8(sp)
    80002b42:	6105                	addi	sp,sp,32
    80002b44:	8082                	ret

0000000080002b46 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002b46:	1101                	addi	sp,sp,-32
    80002b48:	ec06                	sd	ra,24(sp)
    80002b4a:	e822                	sd	s0,16(sp)
    80002b4c:	e426                	sd	s1,8(sp)
    80002b4e:	e04a                	sd	s2,0(sp)
    80002b50:	1000                	addi	s0,sp,32
    80002b52:	892e                	mv	s2,a1
    80002b54:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002b56:	ecdff0ef          	jal	80002a22 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002b5a:	8626                	mv	a2,s1
    80002b5c:	85ca                	mv	a1,s2
    80002b5e:	f6fff0ef          	jal	80002acc <fetchstr>
}
    80002b62:	60e2                	ld	ra,24(sp)
    80002b64:	6442                	ld	s0,16(sp)
    80002b66:	64a2                	ld	s1,8(sp)
    80002b68:	6902                	ld	s2,0(sp)
    80002b6a:	6105                	addi	sp,sp,32
    80002b6c:	8082                	ret

0000000080002b6e <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80002b6e:	1101                	addi	sp,sp,-32
    80002b70:	ec06                	sd	ra,24(sp)
    80002b72:	e822                	sd	s0,16(sp)
    80002b74:	e426                	sd	s1,8(sp)
    80002b76:	e04a                	sd	s2,0(sp)
    80002b78:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002b7a:	e05fe0ef          	jal	8000197e <myproc>
    80002b7e:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002b80:	05853903          	ld	s2,88(a0)
    80002b84:	0a893783          	ld	a5,168(s2)
    80002b88:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002b8c:	37fd                	addiw	a5,a5,-1
    80002b8e:	02000713          	li	a4,32
    80002b92:	00f76f63          	bltu	a4,a5,80002bb0 <syscall+0x42>
    80002b96:	00369713          	slli	a4,a3,0x3
    80002b9a:	00006797          	auipc	a5,0x6
    80002b9e:	c4e78793          	addi	a5,a5,-946 # 800087e8 <syscalls>
    80002ba2:	97ba                	add	a5,a5,a4
    80002ba4:	639c                	ld	a5,0(a5)
    80002ba6:	c789                	beqz	a5,80002bb0 <syscall+0x42>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002ba8:	9782                	jalr	a5
    80002baa:	06a93823          	sd	a0,112(s2)
    80002bae:	a829                	j	80002bc8 <syscall+0x5a>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80002bb0:	15848613          	addi	a2,s1,344
    80002bb4:	58cc                	lw	a1,52(s1)
    80002bb6:	00005517          	auipc	a0,0x5
    80002bba:	7e250513          	addi	a0,a0,2018 # 80008398 <etext+0x398>
    80002bbe:	96ffd0ef          	jal	8000052c <printk>
    p->trapframe->a0 = -1;
    80002bc2:	6cbc                	ld	a5,88(s1)
    80002bc4:	577d                	li	a4,-1
    80002bc6:	fbb8                	sd	a4,112(a5)
  }
}
    80002bc8:	60e2                	ld	ra,24(sp)
    80002bca:	6442                	ld	s0,16(sp)
    80002bcc:	64a2                	ld	s1,8(sp)
    80002bce:	6902                	ld	s2,0(sp)
    80002bd0:	6105                	addi	sp,sp,32
    80002bd2:	8082                	ret

0000000080002bd4 <sys_exit>:
#include "klog.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002bd4:	1101                	addi	sp,sp,-32
    80002bd6:	ec06                	sd	ra,24(sp)
    80002bd8:	e822                	sd	s0,16(sp)
    80002bda:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002bdc:	fec40593          	addi	a1,s0,-20
    80002be0:	4501                	li	a0,0
    80002be2:	f2dff0ef          	jal	80002b0e <argint>
  kexit(n);
    80002be6:	fec42503          	lw	a0,-20(s0)
    80002bea:	d32ff0ef          	jal	8000211c <kexit>
  return 0; // not reached
}
    80002bee:	4501                	li	a0,0
    80002bf0:	60e2                	ld	ra,24(sp)
    80002bf2:	6442                	ld	s0,16(sp)
    80002bf4:	6105                	addi	sp,sp,32
    80002bf6:	8082                	ret

0000000080002bf8 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002bf8:	1141                	addi	sp,sp,-16
    80002bfa:	e406                	sd	ra,8(sp)
    80002bfc:	e022                	sd	s0,0(sp)
    80002bfe:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002c00:	d7ffe0ef          	jal	8000197e <myproc>
}
    80002c04:	5948                	lw	a0,52(a0)
    80002c06:	60a2                	ld	ra,8(sp)
    80002c08:	6402                	ld	s0,0(sp)
    80002c0a:	0141                	addi	sp,sp,16
    80002c0c:	8082                	ret

0000000080002c0e <sys_fork>:

uint64
sys_fork(void)
{
    80002c0e:	1141                	addi	sp,sp,-16
    80002c10:	e406                	sd	ra,8(sp)
    80002c12:	e022                	sd	s0,0(sp)
    80002c14:	0800                	addi	s0,sp,16
  return kfork();
    80002c16:	8faff0ef          	jal	80001d10 <kfork>
}
    80002c1a:	60a2                	ld	ra,8(sp)
    80002c1c:	6402                	ld	s0,0(sp)
    80002c1e:	0141                	addi	sp,sp,16
    80002c20:	8082                	ret

0000000080002c22 <sys_wait>:

uint64
sys_wait(void)
{
    80002c22:	1101                	addi	sp,sp,-32
    80002c24:	ec06                	sd	ra,24(sp)
    80002c26:	e822                	sd	s0,16(sp)
    80002c28:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002c2a:	fe840593          	addi	a1,s0,-24
    80002c2e:	4501                	li	a0,0
    80002c30:	efbff0ef          	jal	80002b2a <argaddr>
  return kwait(p);
    80002c34:	fe843503          	ld	a0,-24(s0)
    80002c38:	e60ff0ef          	jal	80002298 <kwait>
}
    80002c3c:	60e2                	ld	ra,24(sp)
    80002c3e:	6442                	ld	s0,16(sp)
    80002c40:	6105                	addi	sp,sp,32
    80002c42:	8082                	ret

0000000080002c44 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002c44:	7179                	addi	sp,sp,-48
    80002c46:	f406                	sd	ra,40(sp)
    80002c48:	f022                	sd	s0,32(sp)
    80002c4a:	ec26                	sd	s1,24(sp)
    80002c4c:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002c4e:	fd840593          	addi	a1,s0,-40
    80002c52:	4501                	li	a0,0
    80002c54:	ebbff0ef          	jal	80002b0e <argint>
  argint(1, &t);
    80002c58:	fdc40593          	addi	a1,s0,-36
    80002c5c:	4505                	li	a0,1
    80002c5e:	eb1ff0ef          	jal	80002b0e <argint>
  addr = myproc()->sz;
    80002c62:	d1dfe0ef          	jal	8000197e <myproc>
    80002c66:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002c68:	fdc42703          	lw	a4,-36(s0)
    80002c6c:	4785                	li	a5,1
    80002c6e:	02f70763          	beq	a4,a5,80002c9c <sys_sbrk+0x58>
    80002c72:	fd842783          	lw	a5,-40(s0)
    80002c76:	0207c363          	bltz	a5,80002c9c <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002c7a:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80002c7c:	02000737          	lui	a4,0x2000
    80002c80:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002c82:	0736                	slli	a4,a4,0xd
    80002c84:	02f76a63          	bltu	a4,a5,80002cb8 <sys_sbrk+0x74>
    80002c88:	0297e863          	bltu	a5,s1,80002cb8 <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002c8c:	cf3fe0ef          	jal	8000197e <myproc>
    80002c90:	fd842703          	lw	a4,-40(s0)
    80002c94:	653c                	ld	a5,72(a0)
    80002c96:	97ba                	add	a5,a5,a4
    80002c98:	e53c                	sd	a5,72(a0)
    80002c9a:	a039                	j	80002ca8 <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80002c9c:	fd842503          	lw	a0,-40(s0)
    80002ca0:	80eff0ef          	jal	80001cae <growproc>
    80002ca4:	00054863          	bltz	a0,80002cb4 <sys_sbrk+0x70>
  }
  return addr;
}
    80002ca8:	8526                	mv	a0,s1
    80002caa:	70a2                	ld	ra,40(sp)
    80002cac:	7402                	ld	s0,32(sp)
    80002cae:	64e2                	ld	s1,24(sp)
    80002cb0:	6145                	addi	sp,sp,48
    80002cb2:	8082                	ret
      return -1;
    80002cb4:	54fd                	li	s1,-1
    80002cb6:	bfcd                	j	80002ca8 <sys_sbrk+0x64>
      return -1;
    80002cb8:	54fd                	li	s1,-1
    80002cba:	b7fd                	j	80002ca8 <sys_sbrk+0x64>

0000000080002cbc <sys_pause>:

uint64
sys_pause(void)
{
    80002cbc:	7139                	addi	sp,sp,-64
    80002cbe:	fc06                	sd	ra,56(sp)
    80002cc0:	f822                	sd	s0,48(sp)
    80002cc2:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002cc4:	fcc40593          	addi	a1,s0,-52
    80002cc8:	4501                	li	a0,0
    80002cca:	e45ff0ef          	jal	80002b0e <argint>
  if (n < 0)
    80002cce:	fcc42783          	lw	a5,-52(s0)
    80002cd2:	0807c063          	bltz	a5,80002d52 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002cd6:	00018517          	auipc	a0,0x18
    80002cda:	01250513          	addi	a0,a0,18 # 8001ace8 <tickslock>
    80002cde:	f6dfd0ef          	jal	80000c4a <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80002ce2:	fcc42783          	lw	a5,-52(s0)
    80002ce6:	cbb9                	beqz	a5,80002d3c <sys_pause+0x80>
    80002ce8:	f426                	sd	s1,40(sp)
    80002cea:	f04a                	sd	s2,32(sp)
    80002cec:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002cee:	00009997          	auipc	s3,0x9
    80002cf2:	eca9a983          	lw	s3,-310(s3) # 8000bbb8 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002cf6:	00009917          	auipc	s2,0x9
    80002cfa:	ec290913          	addi	s2,s2,-318 # 8000bbb8 <ticks>
    release(&tickslock);
    80002cfe:	00018497          	auipc	s1,0x18
    80002d02:	fea48493          	addi	s1,s1,-22 # 8001ace8 <tickslock>
    if (killed(myproc())) {
    80002d06:	c79fe0ef          	jal	8000197e <myproc>
    80002d0a:	d64ff0ef          	jal	8000226e <killed>
    80002d0e:	e529                	bnez	a0,80002d58 <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002d10:	854a                	mv	a0,s2
    80002d12:	ae2ff0ef          	jal	80001ff4 <sleep_prepare>
    release(&tickslock);
    80002d16:	8526                	mv	a0,s1
    80002d18:	fbbfd0ef          	jal	80000cd2 <release>
    sleep();
    80002d1c:	b14ff0ef          	jal	80002030 <sleep>
    acquire(&tickslock);
    80002d20:	8526                	mv	a0,s1
    80002d22:	f29fd0ef          	jal	80000c4a <acquire>
  while (ticks - ticks0 < n) {
    80002d26:	00092783          	lw	a5,0(s2)
    80002d2a:	413787bb          	subw	a5,a5,s3
    80002d2e:	fcc42703          	lw	a4,-52(s0)
    80002d32:	fce7eae3          	bltu	a5,a4,80002d06 <sys_pause+0x4a>
    80002d36:	74a2                	ld	s1,40(sp)
    80002d38:	7902                	ld	s2,32(sp)
    80002d3a:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002d3c:	00018517          	auipc	a0,0x18
    80002d40:	fac50513          	addi	a0,a0,-84 # 8001ace8 <tickslock>
    80002d44:	f8ffd0ef          	jal	80000cd2 <release>
  return 0;
    80002d48:	4501                	li	a0,0
}
    80002d4a:	70e2                	ld	ra,56(sp)
    80002d4c:	7442                	ld	s0,48(sp)
    80002d4e:	6121                	addi	sp,sp,64
    80002d50:	8082                	ret
    n = 0;
    80002d52:	fc042623          	sw	zero,-52(s0)
    80002d56:	b741                	j	80002cd6 <sys_pause+0x1a>
      release(&tickslock);
    80002d58:	00018517          	auipc	a0,0x18
    80002d5c:	f9050513          	addi	a0,a0,-112 # 8001ace8 <tickslock>
    80002d60:	f73fd0ef          	jal	80000cd2 <release>
      return -1;
    80002d64:	557d                	li	a0,-1
    80002d66:	74a2                	ld	s1,40(sp)
    80002d68:	7902                	ld	s2,32(sp)
    80002d6a:	69e2                	ld	s3,24(sp)
    80002d6c:	bff9                	j	80002d4a <sys_pause+0x8e>

0000000080002d6e <sys_kill>:

uint64
sys_kill(void)
{
    80002d6e:	1101                	addi	sp,sp,-32
    80002d70:	ec06                	sd	ra,24(sp)
    80002d72:	e822                	sd	s0,16(sp)
    80002d74:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002d76:	fec40593          	addi	a1,s0,-20
    80002d7a:	4501                	li	a0,0
    80002d7c:	d93ff0ef          	jal	80002b0e <argint>
  return kkill(pid);
    80002d80:	fec42503          	lw	a0,-20(s0)
    80002d84:	c44ff0ef          	jal	800021c8 <kkill>
}
    80002d88:	60e2                	ld	ra,24(sp)
    80002d8a:	6442                	ld	s0,16(sp)
    80002d8c:	6105                	addi	sp,sp,32
    80002d8e:	8082                	ret

0000000080002d90 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002d90:	1101                	addi	sp,sp,-32
    80002d92:	ec06                	sd	ra,24(sp)
    80002d94:	e822                	sd	s0,16(sp)
    80002d96:	e426                	sd	s1,8(sp)
    80002d98:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002d9a:	00018517          	auipc	a0,0x18
    80002d9e:	f4e50513          	addi	a0,a0,-178 # 8001ace8 <tickslock>
    80002da2:	ea9fd0ef          	jal	80000c4a <acquire>
  xticks = ticks;
    80002da6:	00009797          	auipc	a5,0x9
    80002daa:	e127a783          	lw	a5,-494(a5) # 8000bbb8 <ticks>
    80002dae:	84be                	mv	s1,a5
  release(&tickslock);
    80002db0:	00018517          	auipc	a0,0x18
    80002db4:	f3850513          	addi	a0,a0,-200 # 8001ace8 <tickslock>
    80002db8:	f1bfd0ef          	jal	80000cd2 <release>
  return xticks;
}
    80002dbc:	02049513          	slli	a0,s1,0x20
    80002dc0:	9101                	srli	a0,a0,0x20
    80002dc2:	60e2                	ld	ra,24(sp)
    80002dc4:	6442                	ld	s0,16(sp)
    80002dc6:	64a2                	ld	s1,8(sp)
    80002dc8:	6105                	addi	sp,sp,32
    80002dca:	8082                	ret

0000000080002dcc <sys_pause_proc>:

/* MODULE 1: Process Pause/Resume */
uint64
sys_pause_proc(void)
{
    80002dcc:	1101                	addi	sp,sp,-32
    80002dce:	ec06                	sd	ra,24(sp)
    80002dd0:	e822                	sd	s0,16(sp)
    80002dd2:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002dd4:	fec40593          	addi	a1,s0,-20
    80002dd8:	4501                	li	a0,0
    80002dda:	d35ff0ef          	jal	80002b0e <argint>
  return kpause_proc(pid);
    80002dde:	fec42503          	lw	a0,-20(s0)
    80002de2:	efcff0ef          	jal	800024de <kpause_proc>
}
    80002de6:	60e2                	ld	ra,24(sp)
    80002de8:	6442                	ld	s0,16(sp)
    80002dea:	6105                	addi	sp,sp,32
    80002dec:	8082                	ret

0000000080002dee <sys_resume_proc>:

uint64
sys_resume_proc(void)
{
    80002dee:	1101                	addi	sp,sp,-32
    80002df0:	ec06                	sd	ra,24(sp)
    80002df2:	e822                	sd	s0,16(sp)
    80002df4:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002df6:	fec40593          	addi	a1,s0,-20
    80002dfa:	4501                	li	a0,0
    80002dfc:	d13ff0ef          	jal	80002b0e <argint>
  return kresume_proc(pid);
    80002e00:	fec42503          	lw	a0,-20(s0)
    80002e04:	813ff0ef          	jal	80002616 <kresume_proc>
}
    80002e08:	60e2                	ld	ra,24(sp)
    80002e0a:	6442                	ld	s0,16(sp)
    80002e0c:	6105                	addi	sp,sp,32
    80002e0e:	8082                	ret

0000000080002e10 <sys_shmget>:

/* MODULE 2: Shared Memory */
uint64
sys_shmget(void)
{
    80002e10:	1101                	addi	sp,sp,-32
    80002e12:	ec06                	sd	ra,24(sp)
    80002e14:	e822                	sd	s0,16(sp)
    80002e16:	1000                	addi	s0,sp,32
  int key, size;
  argint(0, &key);
    80002e18:	fec40593          	addi	a1,s0,-20
    80002e1c:	4501                	li	a0,0
    80002e1e:	cf1ff0ef          	jal	80002b0e <argint>
  argint(1, &size);
    80002e22:	fe840593          	addi	a1,s0,-24
    80002e26:	4505                	li	a0,1
    80002e28:	ce7ff0ef          	jal	80002b0e <argint>
  return kshmget(key, size);
    80002e2c:	fe842583          	lw	a1,-24(s0)
    80002e30:	fec42503          	lw	a0,-20(s0)
    80002e34:	5a2030ef          	jal	800063d6 <kshmget>
}
    80002e38:	60e2                	ld	ra,24(sp)
    80002e3a:	6442                	ld	s0,16(sp)
    80002e3c:	6105                	addi	sp,sp,32
    80002e3e:	8082                	ret

0000000080002e40 <sys_shmat>:

uint64
sys_shmat(void)
{
    80002e40:	1101                	addi	sp,sp,-32
    80002e42:	ec06                	sd	ra,24(sp)
    80002e44:	e822                	sd	s0,16(sp)
    80002e46:	1000                	addi	s0,sp,32
  int shmid;
  argint(0, &shmid);
    80002e48:	fec40593          	addi	a1,s0,-20
    80002e4c:	4501                	li	a0,0
    80002e4e:	cc1ff0ef          	jal	80002b0e <argint>
  return kshmat(shmid);
    80002e52:	fec42503          	lw	a0,-20(s0)
    80002e56:	6aa030ef          	jal	80006500 <kshmat>
}
    80002e5a:	60e2                	ld	ra,24(sp)
    80002e5c:	6442                	ld	s0,16(sp)
    80002e5e:	6105                	addi	sp,sp,32
    80002e60:	8082                	ret

0000000080002e62 <sys_shmdt>:

uint64
sys_shmdt(void)
{
    80002e62:	1101                	addi	sp,sp,-32
    80002e64:	ec06                	sd	ra,24(sp)
    80002e66:	e822                	sd	s0,16(sp)
    80002e68:	1000                	addi	s0,sp,32
  uint64 addr;
  argaddr(0, &addr);
    80002e6a:	fe840593          	addi	a1,s0,-24
    80002e6e:	4501                	li	a0,0
    80002e70:	cbbff0ef          	jal	80002b2a <argaddr>
  return kshmdt(addr);
    80002e74:	fe843503          	ld	a0,-24(s0)
    80002e78:	7c4030ef          	jal	8000663c <kshmdt>
}
    80002e7c:	60e2                	ld	ra,24(sp)
    80002e7e:	6442                	ld	s0,16(sp)
    80002e80:	6105                	addi	sp,sp,32
    80002e82:	8082                	ret

0000000080002e84 <sys_klog>:

/* MODULE 4: Kernel Log Buffer (dmesg) */
uint64
sys_klog(void)
{
    80002e84:	1101                	addi	sp,sp,-32
    80002e86:	ec06                	sd	ra,24(sp)
    80002e88:	e822                	sd	s0,16(sp)
    80002e8a:	1000                	addi	s0,sp,32
  uint64 ubuf;
  int size;

  argaddr(0, &ubuf);
    80002e8c:	fe840593          	addi	a1,s0,-24
    80002e90:	4501                	li	a0,0
    80002e92:	c99ff0ef          	jal	80002b2a <argaddr>
  argint(1, &size);
    80002e96:	fe440593          	addi	a1,s0,-28
    80002e9a:	4505                	li	a0,1
    80002e9c:	c73ff0ef          	jal	80002b0e <argint>

  return klog_to_user(ubuf, size);
    80002ea0:	fe442583          	lw	a1,-28(s0)
    80002ea4:	fe843503          	ld	a0,-24(s0)
    80002ea8:	317030ef          	jal	800069be <klog_to_user>
}
    80002eac:	60e2                	ld	ra,24(sp)
    80002eae:	6442                	ld	s0,16(sp)
    80002eb0:	6105                	addi	sp,sp,32
    80002eb2:	8082                	ret

0000000080002eb4 <sys_getuid>:

/* MODULE 5: User IDs and File Permissions */
uint64
sys_getuid(void)
{
    80002eb4:	1141                	addi	sp,sp,-16
    80002eb6:	e406                	sd	ra,8(sp)
    80002eb8:	e022                	sd	s0,0(sp)
    80002eba:	0800                	addi	s0,sp,16
  return myproc()->uid;
    80002ebc:	ac3fe0ef          	jal	8000197e <myproc>
}
    80002ec0:	1a852503          	lw	a0,424(a0)
    80002ec4:	60a2                	ld	ra,8(sp)
    80002ec6:	6402                	ld	s0,0(sp)
    80002ec8:	0141                	addi	sp,sp,16
    80002eca:	8082                	ret

0000000080002ecc <sys_setuid>:

uint64
sys_setuid(void)
{
    80002ecc:	1101                	addi	sp,sp,-32
    80002ece:	ec06                	sd	ra,24(sp)
    80002ed0:	e822                	sd	s0,16(sp)
    80002ed2:	1000                	addi	s0,sp,32
  int uid;
  argint(0, &uid);
    80002ed4:	fec40593          	addi	a1,s0,-20
    80002ed8:	4501                	li	a0,0
    80002eda:	c35ff0ef          	jal	80002b0e <argint>

  if (uid < 0)
    80002ede:	fec42783          	lw	a5,-20(s0)
    return -1;
    80002ee2:	557d                	li	a0,-1
  if (uid < 0)
    80002ee4:	0007ce63          	bltz	a5,80002f00 <sys_setuid+0x34>

  struct proc *p = myproc();
    80002ee8:	a97fe0ef          	jal	8000197e <myproc>

  // Root (UID 0) can change to any valid non-negative UID
  if (p->uid == 0) {
    80002eec:	1a852783          	lw	a5,424(a0)
    80002ef0:	cf81                	beqz	a5,80002f08 <sys_setuid+0x3c>
    p->uid = uid;
    return 0;
  }

  // Non-root can only set to current UID (no-op success)
  if (p->uid == uid)
    80002ef2:	fec42503          	lw	a0,-20(s0)
    80002ef6:	8d1d                	sub	a0,a0,a5
    80002ef8:	00a03533          	snez	a0,a0
    80002efc:	40a00533          	neg	a0,a0
    return 0;

  // Non-root denied assuming another UID
  return -1;
}
    80002f00:	60e2                	ld	ra,24(sp)
    80002f02:	6442                	ld	s0,16(sp)
    80002f04:	6105                	addi	sp,sp,32
    80002f06:	8082                	ret
    p->uid = uid;
    80002f08:	fec42783          	lw	a5,-20(s0)
    80002f0c:	1af52423          	sw	a5,424(a0)
    return 0;
    80002f10:	4501                	li	a0,0
    80002f12:	b7fd                	j	80002f00 <sys_setuid+0x34>

0000000080002f14 <sys_gettime>:

/* MODULE 6: Real-Time Clock */
uint64
sys_gettime(void)
{
    80002f14:	7179                	addi	sp,sp,-48
    80002f16:	f406                	sd	ra,40(sp)
    80002f18:	f022                	sd	s0,32(sp)
    80002f1a:	1800                	addi	s0,sp,48
  uint64 uaddr;
  struct rtc_time kt;

  argaddr(0, &uaddr);
    80002f1c:	fe840593          	addi	a1,s0,-24
    80002f20:	4501                	li	a0,0
    80002f22:	c09ff0ef          	jal	80002b2a <argaddr>

  // Validate user-space pointer bounds against NULL, MAXVA, and wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct rtc_time))
    80002f26:	fe843703          	ld	a4,-24(s0)
    80002f2a:	177d                	addi	a4,a4,-1
    80002f2c:	9c0007b7          	lui	a5,0x9c000
    80002f30:	83e9                	srli	a5,a5,0x1a
    return -1;
    80002f32:	557d                	li	a0,-1
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct rtc_time))
    80002f34:	02e7e363          	bltu	a5,a4,80002f5a <sys_gettime+0x46>

  if (rtc_get_time(&kt) < 0)
    80002f38:	fd040513          	addi	a0,s0,-48
    80002f3c:	509030ef          	jal	80006c44 <rtc_get_time>
    80002f40:	87aa                	mv	a5,a0
    return -1;
    80002f42:	557d                	li	a0,-1
  if (rtc_get_time(&kt) < 0)
    80002f44:	0007cb63          	bltz	a5,80002f5a <sys_gettime+0x46>

  if (either_copyout(1, uaddr, &kt, sizeof(kt)) < 0)
    80002f48:	46e1                	li	a3,24
    80002f4a:	fd040613          	addi	a2,s0,-48
    80002f4e:	fe843583          	ld	a1,-24(s0)
    80002f52:	4505                	li	a0,1
    80002f54:	c4eff0ef          	jal	800023a2 <either_copyout>
    80002f58:	957d                	srai	a0,a0,0x3f
    return -1;

  return 0;
}
    80002f5a:	70a2                	ld	ra,40(sp)
    80002f5c:	7402                	ld	s0,32(sp)
    80002f5e:	6145                	addi	sp,sp,48
    80002f60:	8082                	ret

0000000080002f62 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002f62:	7179                	addi	sp,sp,-48
    80002f64:	f406                	sd	ra,40(sp)
    80002f66:	f022                	sd	s0,32(sp)
    80002f68:	ec26                	sd	s1,24(sp)
    80002f6a:	e84a                	sd	s2,16(sp)
    80002f6c:	e44e                	sd	s3,8(sp)
    80002f6e:	e052                	sd	s4,0(sp)
    80002f70:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002f72:	00005597          	auipc	a1,0x5
    80002f76:	44658593          	addi	a1,a1,1094 # 800083b8 <etext+0x3b8>
    80002f7a:	00018517          	auipc	a0,0x18
    80002f7e:	d8650513          	addi	a0,a0,-634 # 8001ad00 <bcache>
    80002f82:	c49fd0ef          	jal	80000bca <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002f86:	00020797          	auipc	a5,0x20
    80002f8a:	d7a78793          	addi	a5,a5,-646 # 80022d00 <bcache+0x8000>
    80002f8e:	00020717          	auipc	a4,0x20
    80002f92:	fda70713          	addi	a4,a4,-38 # 80022f68 <bcache+0x8268>
    80002f96:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002f9a:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002f9e:	00018497          	auipc	s1,0x18
    80002fa2:	d7a48493          	addi	s1,s1,-646 # 8001ad18 <bcache+0x18>
    b->next = bcache.head.next;
    80002fa6:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002fa8:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002faa:	00005a17          	auipc	s4,0x5
    80002fae:	416a0a13          	addi	s4,s4,1046 # 800083c0 <etext+0x3c0>
    b->next = bcache.head.next;
    80002fb2:	2b893783          	ld	a5,696(s2)
    80002fb6:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002fb8:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002fbc:	85d2                	mv	a1,s4
    80002fbe:	01048513          	addi	a0,s1,16
    80002fc2:	4a4010ef          	jal	80004466 <initsleeplock>
    bcache.head.next->prev = b;
    80002fc6:	2b893783          	ld	a5,696(s2)
    80002fca:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002fcc:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002fd0:	45848493          	addi	s1,s1,1112
    80002fd4:	fd349fe3          	bne	s1,s3,80002fb2 <binit+0x50>
  }
}
    80002fd8:	70a2                	ld	ra,40(sp)
    80002fda:	7402                	ld	s0,32(sp)
    80002fdc:	64e2                	ld	s1,24(sp)
    80002fde:	6942                	ld	s2,16(sp)
    80002fe0:	69a2                	ld	s3,8(sp)
    80002fe2:	6a02                	ld	s4,0(sp)
    80002fe4:	6145                	addi	sp,sp,48
    80002fe6:	8082                	ret

0000000080002fe8 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002fe8:	7179                	addi	sp,sp,-48
    80002fea:	f406                	sd	ra,40(sp)
    80002fec:	f022                	sd	s0,32(sp)
    80002fee:	ec26                	sd	s1,24(sp)
    80002ff0:	e84a                	sd	s2,16(sp)
    80002ff2:	e44e                	sd	s3,8(sp)
    80002ff4:	1800                	addi	s0,sp,48
    80002ff6:	892a                	mv	s2,a0
    80002ff8:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002ffa:	00018517          	auipc	a0,0x18
    80002ffe:	d0650513          	addi	a0,a0,-762 # 8001ad00 <bcache>
    80003002:	c49fd0ef          	jal	80000c4a <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80003006:	00020497          	auipc	s1,0x20
    8000300a:	fb24b483          	ld	s1,-78(s1) # 80022fb8 <bcache+0x82b8>
    8000300e:	00020797          	auipc	a5,0x20
    80003012:	f5a78793          	addi	a5,a5,-166 # 80022f68 <bcache+0x8268>
    80003016:	02f48b63          	beq	s1,a5,8000304c <bread+0x64>
    8000301a:	873e                	mv	a4,a5
    8000301c:	a021                	j	80003024 <bread+0x3c>
    8000301e:	68a4                	ld	s1,80(s1)
    80003020:	02e48663          	beq	s1,a4,8000304c <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80003024:	449c                	lw	a5,8(s1)
    80003026:	ff279ce3          	bne	a5,s2,8000301e <bread+0x36>
    8000302a:	44dc                	lw	a5,12(s1)
    8000302c:	ff3799e3          	bne	a5,s3,8000301e <bread+0x36>
      b->refcnt++;
    80003030:	40bc                	lw	a5,64(s1)
    80003032:	2785                	addiw	a5,a5,1
    80003034:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003036:	00018517          	auipc	a0,0x18
    8000303a:	cca50513          	addi	a0,a0,-822 # 8001ad00 <bcache>
    8000303e:	c95fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    80003042:	01048513          	addi	a0,s1,16
    80003046:	456010ef          	jal	8000449c <acquiresleep>
      return b;
    8000304a:	a889                	j	8000309c <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    8000304c:	00020497          	auipc	s1,0x20
    80003050:	f644b483          	ld	s1,-156(s1) # 80022fb0 <bcache+0x82b0>
    80003054:	00020797          	auipc	a5,0x20
    80003058:	f1478793          	addi	a5,a5,-236 # 80022f68 <bcache+0x8268>
    8000305c:	00f48863          	beq	s1,a5,8000306c <bread+0x84>
    80003060:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80003062:	40bc                	lw	a5,64(s1)
    80003064:	cb91                	beqz	a5,80003078 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80003066:	64a4                	ld	s1,72(s1)
    80003068:	fee49de3          	bne	s1,a4,80003062 <bread+0x7a>
  panic("bget: no buffers");
    8000306c:	00005517          	auipc	a0,0x5
    80003070:	35c50513          	addi	a0,a0,860 # 800083c8 <etext+0x3c8>
    80003074:	fe2fd0ef          	jal	80000856 <panic>
      b->dev = dev;
    80003078:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    8000307c:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80003080:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80003084:	4785                	li	a5,1
    80003086:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003088:	00018517          	auipc	a0,0x18
    8000308c:	c7850513          	addi	a0,a0,-904 # 8001ad00 <bcache>
    80003090:	c43fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    80003094:	01048513          	addi	a0,s1,16
    80003098:	404010ef          	jal	8000449c <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    8000309c:	409c                	lw	a5,0(s1)
    8000309e:	cb89                	beqz	a5,800030b0 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    800030a0:	8526                	mv	a0,s1
    800030a2:	70a2                	ld	ra,40(sp)
    800030a4:	7402                	ld	s0,32(sp)
    800030a6:	64e2                	ld	s1,24(sp)
    800030a8:	6942                	ld	s2,16(sp)
    800030aa:	69a2                	ld	s3,8(sp)
    800030ac:	6145                	addi	sp,sp,48
    800030ae:	8082                	ret
    virtio_disk_rw(b, 0);
    800030b0:	4581                	li	a1,0
    800030b2:	8526                	mv	a0,s1
    800030b4:	7f3020ef          	jal	800060a6 <virtio_disk_rw>
    b->valid = 1;
    800030b8:	4785                	li	a5,1
    800030ba:	c09c                	sw	a5,0(s1)
  return b;
    800030bc:	b7d5                	j	800030a0 <bread+0xb8>

00000000800030be <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    800030be:	1101                	addi	sp,sp,-32
    800030c0:	ec06                	sd	ra,24(sp)
    800030c2:	e822                	sd	s0,16(sp)
    800030c4:	e426                	sd	s1,8(sp)
    800030c6:	1000                	addi	s0,sp,32
    800030c8:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    800030ca:	0541                	addi	a0,a0,16
    800030cc:	45c010ef          	jal	80004528 <holdingsleep>
    800030d0:	c911                	beqz	a0,800030e4 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    800030d2:	4585                	li	a1,1
    800030d4:	8526                	mv	a0,s1
    800030d6:	7d1020ef          	jal	800060a6 <virtio_disk_rw>
}
    800030da:	60e2                	ld	ra,24(sp)
    800030dc:	6442                	ld	s0,16(sp)
    800030de:	64a2                	ld	s1,8(sp)
    800030e0:	6105                	addi	sp,sp,32
    800030e2:	8082                	ret
    panic("bwrite");
    800030e4:	00005517          	auipc	a0,0x5
    800030e8:	2fc50513          	addi	a0,a0,764 # 800083e0 <etext+0x3e0>
    800030ec:	f6afd0ef          	jal	80000856 <panic>

00000000800030f0 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    800030f0:	1101                	addi	sp,sp,-32
    800030f2:	ec06                	sd	ra,24(sp)
    800030f4:	e822                	sd	s0,16(sp)
    800030f6:	e426                	sd	s1,8(sp)
    800030f8:	e04a                	sd	s2,0(sp)
    800030fa:	1000                	addi	s0,sp,32
    800030fc:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    800030fe:	01050913          	addi	s2,a0,16
    80003102:	854a                	mv	a0,s2
    80003104:	424010ef          	jal	80004528 <holdingsleep>
    80003108:	c125                	beqz	a0,80003168 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    8000310a:	854a                	mv	a0,s2
    8000310c:	3e4010ef          	jal	800044f0 <releasesleep>

  acquire(&bcache.lock);
    80003110:	00018517          	auipc	a0,0x18
    80003114:	bf050513          	addi	a0,a0,-1040 # 8001ad00 <bcache>
    80003118:	b33fd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    8000311c:	40bc                	lw	a5,64(s1)
    8000311e:	37fd                	addiw	a5,a5,-1
    80003120:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80003122:	e79d                	bnez	a5,80003150 <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80003124:	68b8                	ld	a4,80(s1)
    80003126:	64bc                	ld	a5,72(s1)
    80003128:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    8000312a:	68b8                	ld	a4,80(s1)
    8000312c:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    8000312e:	00020797          	auipc	a5,0x20
    80003132:	bd278793          	addi	a5,a5,-1070 # 80022d00 <bcache+0x8000>
    80003136:	2b87b703          	ld	a4,696(a5)
    8000313a:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    8000313c:	00020717          	auipc	a4,0x20
    80003140:	e2c70713          	addi	a4,a4,-468 # 80022f68 <bcache+0x8268>
    80003144:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003146:	2b87b703          	ld	a4,696(a5)
    8000314a:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    8000314c:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    80003150:	00018517          	auipc	a0,0x18
    80003154:	bb050513          	addi	a0,a0,-1104 # 8001ad00 <bcache>
    80003158:	b7bfd0ef          	jal	80000cd2 <release>
}
    8000315c:	60e2                	ld	ra,24(sp)
    8000315e:	6442                	ld	s0,16(sp)
    80003160:	64a2                	ld	s1,8(sp)
    80003162:	6902                	ld	s2,0(sp)
    80003164:	6105                	addi	sp,sp,32
    80003166:	8082                	ret
    panic("brelse");
    80003168:	00005517          	auipc	a0,0x5
    8000316c:	28050513          	addi	a0,a0,640 # 800083e8 <etext+0x3e8>
    80003170:	ee6fd0ef          	jal	80000856 <panic>

0000000080003174 <bpin>:

void
bpin(struct buf *b)
{
    80003174:	1101                	addi	sp,sp,-32
    80003176:	ec06                	sd	ra,24(sp)
    80003178:	e822                	sd	s0,16(sp)
    8000317a:	e426                	sd	s1,8(sp)
    8000317c:	1000                	addi	s0,sp,32
    8000317e:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003180:	00018517          	auipc	a0,0x18
    80003184:	b8050513          	addi	a0,a0,-1152 # 8001ad00 <bcache>
    80003188:	ac3fd0ef          	jal	80000c4a <acquire>
  b->refcnt++;
    8000318c:	40bc                	lw	a5,64(s1)
    8000318e:	2785                	addiw	a5,a5,1
    80003190:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003192:	00018517          	auipc	a0,0x18
    80003196:	b6e50513          	addi	a0,a0,-1170 # 8001ad00 <bcache>
    8000319a:	b39fd0ef          	jal	80000cd2 <release>
}
    8000319e:	60e2                	ld	ra,24(sp)
    800031a0:	6442                	ld	s0,16(sp)
    800031a2:	64a2                	ld	s1,8(sp)
    800031a4:	6105                	addi	sp,sp,32
    800031a6:	8082                	ret

00000000800031a8 <bunpin>:

void
bunpin(struct buf *b)
{
    800031a8:	1101                	addi	sp,sp,-32
    800031aa:	ec06                	sd	ra,24(sp)
    800031ac:	e822                	sd	s0,16(sp)
    800031ae:	e426                	sd	s1,8(sp)
    800031b0:	1000                	addi	s0,sp,32
    800031b2:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800031b4:	00018517          	auipc	a0,0x18
    800031b8:	b4c50513          	addi	a0,a0,-1204 # 8001ad00 <bcache>
    800031bc:	a8ffd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    800031c0:	40bc                	lw	a5,64(s1)
    800031c2:	37fd                	addiw	a5,a5,-1
    800031c4:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800031c6:	00018517          	auipc	a0,0x18
    800031ca:	b3a50513          	addi	a0,a0,-1222 # 8001ad00 <bcache>
    800031ce:	b05fd0ef          	jal	80000cd2 <release>
}
    800031d2:	60e2                	ld	ra,24(sp)
    800031d4:	6442                	ld	s0,16(sp)
    800031d6:	64a2                	ld	s1,8(sp)
    800031d8:	6105                	addi	sp,sp,32
    800031da:	8082                	ret

00000000800031dc <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    800031dc:	1101                	addi	sp,sp,-32
    800031de:	ec06                	sd	ra,24(sp)
    800031e0:	e822                	sd	s0,16(sp)
    800031e2:	e426                	sd	s1,8(sp)
    800031e4:	e04a                	sd	s2,0(sp)
    800031e6:	1000                	addi	s0,sp,32
    800031e8:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    800031ea:	00d5d79b          	srliw	a5,a1,0xd
    800031ee:	00020597          	auipc	a1,0x20
    800031f2:	1ee5a583          	lw	a1,494(a1) # 800233dc <sb+0x1c>
    800031f6:	9dbd                	addw	a1,a1,a5
    800031f8:	df1ff0ef          	jal	80002fe8 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800031fc:	0074f713          	andi	a4,s1,7
    80003200:	4785                	li	a5,1
    80003202:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80003206:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    80003208:	90d9                	srli	s1,s1,0x36
    8000320a:	00950733          	add	a4,a0,s1
    8000320e:	05874703          	lbu	a4,88(a4)
    80003212:	00e7f6b3          	and	a3,a5,a4
    80003216:	c29d                	beqz	a3,8000323c <bfree+0x60>
    80003218:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    8000321a:	94aa                	add	s1,s1,a0
    8000321c:	fff7c793          	not	a5,a5
    80003220:	8f7d                	and	a4,a4,a5
    80003222:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003226:	108010ef          	jal	8000432e <log_write>
  brelse(bp);
    8000322a:	854a                	mv	a0,s2
    8000322c:	ec5ff0ef          	jal	800030f0 <brelse>
}
    80003230:	60e2                	ld	ra,24(sp)
    80003232:	6442                	ld	s0,16(sp)
    80003234:	64a2                	ld	s1,8(sp)
    80003236:	6902                	ld	s2,0(sp)
    80003238:	6105                	addi	sp,sp,32
    8000323a:	8082                	ret
    panic("freeing free block");
    8000323c:	00005517          	auipc	a0,0x5
    80003240:	1b450513          	addi	a0,a0,436 # 800083f0 <etext+0x3f0>
    80003244:	e12fd0ef          	jal	80000856 <panic>

0000000080003248 <balloc>:
{
    80003248:	715d                	addi	sp,sp,-80
    8000324a:	e486                	sd	ra,72(sp)
    8000324c:	e0a2                	sd	s0,64(sp)
    8000324e:	fc26                	sd	s1,56(sp)
    80003250:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    80003252:	00020797          	auipc	a5,0x20
    80003256:	1727a783          	lw	a5,370(a5) # 800233c4 <sb+0x4>
    8000325a:	0e078263          	beqz	a5,8000333e <balloc+0xf6>
    8000325e:	f84a                	sd	s2,48(sp)
    80003260:	f44e                	sd	s3,40(sp)
    80003262:	f052                	sd	s4,32(sp)
    80003264:	ec56                	sd	s5,24(sp)
    80003266:	e85a                	sd	s6,16(sp)
    80003268:	e45e                	sd	s7,8(sp)
    8000326a:	e062                	sd	s8,0(sp)
    8000326c:	8baa                	mv	s7,a0
    8000326e:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003270:	00020b17          	auipc	s6,0x20
    80003274:	150b0b13          	addi	s6,s6,336 # 800233c0 <sb>
      m = 1 << (bi % 8);
    80003278:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    8000327a:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    8000327c:	6c09                	lui	s8,0x2
    8000327e:	a09d                	j	800032e4 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    80003280:	97ca                	add	a5,a5,s2
    80003282:	8e55                	or	a2,a2,a3
    80003284:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80003288:	854a                	mv	a0,s2
    8000328a:	0a4010ef          	jal	8000432e <log_write>
        brelse(bp);
    8000328e:	854a                	mv	a0,s2
    80003290:	e61ff0ef          	jal	800030f0 <brelse>
  bp = bread(dev, bno);
    80003294:	85a6                	mv	a1,s1
    80003296:	855e                	mv	a0,s7
    80003298:	d51ff0ef          	jal	80002fe8 <bread>
    8000329c:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000329e:	40000613          	li	a2,1024
    800032a2:	4581                	li	a1,0
    800032a4:	05850513          	addi	a0,a0,88
    800032a8:	a63fd0ef          	jal	80000d0a <memset>
  log_write(bp);
    800032ac:	854a                	mv	a0,s2
    800032ae:	080010ef          	jal	8000432e <log_write>
  brelse(bp);
    800032b2:	854a                	mv	a0,s2
    800032b4:	e3dff0ef          	jal	800030f0 <brelse>
}
    800032b8:	7942                	ld	s2,48(sp)
    800032ba:	79a2                	ld	s3,40(sp)
    800032bc:	7a02                	ld	s4,32(sp)
    800032be:	6ae2                	ld	s5,24(sp)
    800032c0:	6b42                	ld	s6,16(sp)
    800032c2:	6ba2                	ld	s7,8(sp)
    800032c4:	6c02                	ld	s8,0(sp)
}
    800032c6:	8526                	mv	a0,s1
    800032c8:	60a6                	ld	ra,72(sp)
    800032ca:	6406                	ld	s0,64(sp)
    800032cc:	74e2                	ld	s1,56(sp)
    800032ce:	6161                	addi	sp,sp,80
    800032d0:	8082                	ret
    brelse(bp);
    800032d2:	854a                	mv	a0,s2
    800032d4:	e1dff0ef          	jal	800030f0 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    800032d8:	015c0abb          	addw	s5,s8,s5
    800032dc:	004b2783          	lw	a5,4(s6)
    800032e0:	04faf863          	bgeu	s5,a5,80003330 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    800032e4:	40dad59b          	sraiw	a1,s5,0xd
    800032e8:	01cb2783          	lw	a5,28(s6)
    800032ec:	9dbd                	addw	a1,a1,a5
    800032ee:	855e                	mv	a0,s7
    800032f0:	cf9ff0ef          	jal	80002fe8 <bread>
    800032f4:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800032f6:	004b2503          	lw	a0,4(s6)
    800032fa:	84d6                	mv	s1,s5
    800032fc:	4701                	li	a4,0
    800032fe:	fca4fae3          	bgeu	s1,a0,800032d2 <balloc+0x8a>
      m = 1 << (bi % 8);
    80003302:	00777693          	andi	a3,a4,7
    80003306:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    8000330a:	41f7579b          	sraiw	a5,a4,0x1f
    8000330e:	01d7d79b          	srliw	a5,a5,0x1d
    80003312:	9fb9                	addw	a5,a5,a4
    80003314:	4037d79b          	sraiw	a5,a5,0x3
    80003318:	00f90633          	add	a2,s2,a5
    8000331c:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    80003320:	00c6f5b3          	and	a1,a3,a2
    80003324:	ddb1                	beqz	a1,80003280 <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003326:	2705                	addiw	a4,a4,1
    80003328:	2485                	addiw	s1,s1,1
    8000332a:	fd471ae3          	bne	a4,s4,800032fe <balloc+0xb6>
    8000332e:	b755                	j	800032d2 <balloc+0x8a>
    80003330:	7942                	ld	s2,48(sp)
    80003332:	79a2                	ld	s3,40(sp)
    80003334:	7a02                	ld	s4,32(sp)
    80003336:	6ae2                	ld	s5,24(sp)
    80003338:	6b42                	ld	s6,16(sp)
    8000333a:	6ba2                	ld	s7,8(sp)
    8000333c:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    8000333e:	00005517          	auipc	a0,0x5
    80003342:	0ca50513          	addi	a0,a0,202 # 80008408 <etext+0x408>
    80003346:	9e6fd0ef          	jal	8000052c <printk>
  return 0;
    8000334a:	4481                	li	s1,0
    8000334c:	bfad                	j	800032c6 <balloc+0x7e>

000000008000334e <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    8000334e:	7179                	addi	sp,sp,-48
    80003350:	f406                	sd	ra,40(sp)
    80003352:	f022                	sd	s0,32(sp)
    80003354:	ec26                	sd	s1,24(sp)
    80003356:	e84a                	sd	s2,16(sp)
    80003358:	e44e                	sd	s3,8(sp)
    8000335a:	1800                	addi	s0,sp,48
    8000335c:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    8000335e:	47ad                	li	a5,11
    80003360:	02b7e363          	bltu	a5,a1,80003386 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    80003364:	02059793          	slli	a5,a1,0x20
    80003368:	01e7d593          	srli	a1,a5,0x1e
    8000336c:	00b509b3          	add	s3,a0,a1
    80003370:	0549a483          	lw	s1,84(s3)
    80003374:	e0b5                	bnez	s1,800033d8 <bmap+0x8a>
      addr = balloc(ip->dev);
    80003376:	4108                	lw	a0,0(a0)
    80003378:	ed1ff0ef          	jal	80003248 <balloc>
    8000337c:	84aa                	mv	s1,a0
      if (addr == 0)
    8000337e:	cd29                	beqz	a0,800033d8 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    80003380:	04a9aa23          	sw	a0,84(s3)
    80003384:	a891                	j	800033d8 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003386:	ff45879b          	addiw	a5,a1,-12
    8000338a:	873e                	mv	a4,a5
    8000338c:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    8000338e:	0ff00793          	li	a5,255
    80003392:	06e7e763          	bltu	a5,a4,80003400 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80003396:	08452483          	lw	s1,132(a0)
    8000339a:	e891                	bnez	s1,800033ae <bmap+0x60>
      addr = balloc(ip->dev);
    8000339c:	4108                	lw	a0,0(a0)
    8000339e:	eabff0ef          	jal	80003248 <balloc>
    800033a2:	84aa                	mv	s1,a0
      if (addr == 0)
    800033a4:	c915                	beqz	a0,800033d8 <bmap+0x8a>
    800033a6:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800033a8:	08a92223          	sw	a0,132(s2)
    800033ac:	a011                	j	800033b0 <bmap+0x62>
    800033ae:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800033b0:	85a6                	mv	a1,s1
    800033b2:	00092503          	lw	a0,0(s2)
    800033b6:	c33ff0ef          	jal	80002fe8 <bread>
    800033ba:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    800033bc:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    800033c0:	02099713          	slli	a4,s3,0x20
    800033c4:	01e75593          	srli	a1,a4,0x1e
    800033c8:	97ae                	add	a5,a5,a1
    800033ca:	89be                	mv	s3,a5
    800033cc:	4384                	lw	s1,0(a5)
    800033ce:	cc89                	beqz	s1,800033e8 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    800033d0:	8552                	mv	a0,s4
    800033d2:	d1fff0ef          	jal	800030f0 <brelse>
    return addr;
    800033d6:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    800033d8:	8526                	mv	a0,s1
    800033da:	70a2                	ld	ra,40(sp)
    800033dc:	7402                	ld	s0,32(sp)
    800033de:	64e2                	ld	s1,24(sp)
    800033e0:	6942                	ld	s2,16(sp)
    800033e2:	69a2                	ld	s3,8(sp)
    800033e4:	6145                	addi	sp,sp,48
    800033e6:	8082                	ret
      addr = balloc(ip->dev);
    800033e8:	00092503          	lw	a0,0(s2)
    800033ec:	e5dff0ef          	jal	80003248 <balloc>
    800033f0:	84aa                	mv	s1,a0
      if (addr) {
    800033f2:	dd79                	beqz	a0,800033d0 <bmap+0x82>
        a[bn] = addr;
    800033f4:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    800033f8:	8552                	mv	a0,s4
    800033fa:	735000ef          	jal	8000432e <log_write>
    800033fe:	bfc9                	j	800033d0 <bmap+0x82>
    80003400:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003402:	00005517          	auipc	a0,0x5
    80003406:	01e50513          	addi	a0,a0,30 # 80008420 <etext+0x420>
    8000340a:	c4cfd0ef          	jal	80000856 <panic>

000000008000340e <iget>:
{
    8000340e:	7179                	addi	sp,sp,-48
    80003410:	f406                	sd	ra,40(sp)
    80003412:	f022                	sd	s0,32(sp)
    80003414:	ec26                	sd	s1,24(sp)
    80003416:	e84a                	sd	s2,16(sp)
    80003418:	e44e                	sd	s3,8(sp)
    8000341a:	e052                	sd	s4,0(sp)
    8000341c:	1800                	addi	s0,sp,48
    8000341e:	892a                	mv	s2,a0
    80003420:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003422:	00020517          	auipc	a0,0x20
    80003426:	fbe50513          	addi	a0,a0,-66 # 800233e0 <itable>
    8000342a:	821fd0ef          	jal	80000c4a <acquire>
  empty = 0;
    8000342e:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80003430:	00020497          	auipc	s1,0x20
    80003434:	fc848493          	addi	s1,s1,-56 # 800233f8 <itable+0x18>
    80003438:	00022697          	auipc	a3,0x22
    8000343c:	a5068693          	addi	a3,a3,-1456 # 80024e88 <log>
    80003440:	a809                	j	80003452 <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    80003442:	e781                	bnez	a5,8000344a <iget+0x3c>
    80003444:	00099363          	bnez	s3,8000344a <iget+0x3c>
      empty = ip;
    80003448:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    8000344a:	08848493          	addi	s1,s1,136
    8000344e:	02d48563          	beq	s1,a3,80003478 <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80003452:	449c                	lw	a5,8(s1)
    80003454:	fef057e3          	blez	a5,80003442 <iget+0x34>
    80003458:	4098                	lw	a4,0(s1)
    8000345a:	ff2718e3          	bne	a4,s2,8000344a <iget+0x3c>
    8000345e:	40d8                	lw	a4,4(s1)
    80003460:	ff4715e3          	bne	a4,s4,8000344a <iget+0x3c>
      ip->ref++;
    80003464:	2785                	addiw	a5,a5,1
    80003466:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003468:	00020517          	auipc	a0,0x20
    8000346c:	f7850513          	addi	a0,a0,-136 # 800233e0 <itable>
    80003470:	863fd0ef          	jal	80000cd2 <release>
      return ip;
    80003474:	89a6                	mv	s3,s1
    80003476:	a015                	j	8000349a <iget+0x8c>
  if (empty == 0)
    80003478:	02098a63          	beqz	s3,800034ac <iget+0x9e>
  ip->dev = dev;
    8000347c:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    80003480:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    80003484:	4785                	li	a5,1
    80003486:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    8000348a:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    8000348e:	00020517          	auipc	a0,0x20
    80003492:	f5250513          	addi	a0,a0,-174 # 800233e0 <itable>
    80003496:	83dfd0ef          	jal	80000cd2 <release>
}
    8000349a:	854e                	mv	a0,s3
    8000349c:	70a2                	ld	ra,40(sp)
    8000349e:	7402                	ld	s0,32(sp)
    800034a0:	64e2                	ld	s1,24(sp)
    800034a2:	6942                	ld	s2,16(sp)
    800034a4:	69a2                	ld	s3,8(sp)
    800034a6:	6a02                	ld	s4,0(sp)
    800034a8:	6145                	addi	sp,sp,48
    800034aa:	8082                	ret
    panic("iget: no inodes");
    800034ac:	00005517          	auipc	a0,0x5
    800034b0:	f8c50513          	addi	a0,a0,-116 # 80008438 <etext+0x438>
    800034b4:	ba2fd0ef          	jal	80000856 <panic>

00000000800034b8 <iinit>:
{
    800034b8:	7179                	addi	sp,sp,-48
    800034ba:	f406                	sd	ra,40(sp)
    800034bc:	f022                	sd	s0,32(sp)
    800034be:	ec26                	sd	s1,24(sp)
    800034c0:	e84a                	sd	s2,16(sp)
    800034c2:	e44e                	sd	s3,8(sp)
    800034c4:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800034c6:	00005597          	auipc	a1,0x5
    800034ca:	f8258593          	addi	a1,a1,-126 # 80008448 <etext+0x448>
    800034ce:	00020517          	auipc	a0,0x20
    800034d2:	f1250513          	addi	a0,a0,-238 # 800233e0 <itable>
    800034d6:	ef4fd0ef          	jal	80000bca <initlock>
  for (i = 0; i < NINODE; i++) {
    800034da:	00020497          	auipc	s1,0x20
    800034de:	f2e48493          	addi	s1,s1,-210 # 80023408 <itable+0x28>
    800034e2:	00022997          	auipc	s3,0x22
    800034e6:	9b698993          	addi	s3,s3,-1610 # 80024e98 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800034ea:	00005917          	auipc	s2,0x5
    800034ee:	f6690913          	addi	s2,s2,-154 # 80008450 <etext+0x450>
    800034f2:	85ca                	mv	a1,s2
    800034f4:	8526                	mv	a0,s1
    800034f6:	771000ef          	jal	80004466 <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    800034fa:	08848493          	addi	s1,s1,136
    800034fe:	ff349ae3          	bne	s1,s3,800034f2 <iinit+0x3a>
}
    80003502:	70a2                	ld	ra,40(sp)
    80003504:	7402                	ld	s0,32(sp)
    80003506:	64e2                	ld	s1,24(sp)
    80003508:	6942                	ld	s2,16(sp)
    8000350a:	69a2                	ld	s3,8(sp)
    8000350c:	6145                	addi	sp,sp,48
    8000350e:	8082                	ret

0000000080003510 <ialloc>:
{
    80003510:	7139                	addi	sp,sp,-64
    80003512:	fc06                	sd	ra,56(sp)
    80003514:	f822                	sd	s0,48(sp)
    80003516:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003518:	00020717          	auipc	a4,0x20
    8000351c:	eb472703          	lw	a4,-332(a4) # 800233cc <sb+0xc>
    80003520:	4785                	li	a5,1
    80003522:	06e7f063          	bgeu	a5,a4,80003582 <ialloc+0x72>
    80003526:	f426                	sd	s1,40(sp)
    80003528:	f04a                	sd	s2,32(sp)
    8000352a:	ec4e                	sd	s3,24(sp)
    8000352c:	e852                	sd	s4,16(sp)
    8000352e:	e456                	sd	s5,8(sp)
    80003530:	e05a                	sd	s6,0(sp)
    80003532:	8aaa                	mv	s5,a0
    80003534:	8b2e                	mv	s6,a1
    80003536:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    80003538:	00020a17          	auipc	s4,0x20
    8000353c:	e88a0a13          	addi	s4,s4,-376 # 800233c0 <sb>
    80003540:	00395593          	srli	a1,s2,0x3
    80003544:	018a2783          	lw	a5,24(s4)
    80003548:	9dbd                	addw	a1,a1,a5
    8000354a:	8556                	mv	a0,s5
    8000354c:	a9dff0ef          	jal	80002fe8 <bread>
    80003550:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    80003552:	05850993          	addi	s3,a0,88
    80003556:	00797793          	andi	a5,s2,7
    8000355a:	079e                	slli	a5,a5,0x7
    8000355c:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    8000355e:	00099783          	lh	a5,0(s3)
    80003562:	cb9d                	beqz	a5,80003598 <ialloc+0x88>
    brelse(bp);
    80003564:	b8dff0ef          	jal	800030f0 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003568:	0905                	addi	s2,s2,1
    8000356a:	00ca2703          	lw	a4,12(s4)
    8000356e:	0009079b          	sext.w	a5,s2
    80003572:	fce7e7e3          	bltu	a5,a4,80003540 <ialloc+0x30>
    80003576:	74a2                	ld	s1,40(sp)
    80003578:	7902                	ld	s2,32(sp)
    8000357a:	69e2                	ld	s3,24(sp)
    8000357c:	6a42                	ld	s4,16(sp)
    8000357e:	6aa2                	ld	s5,8(sp)
    80003580:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    80003582:	00005517          	auipc	a0,0x5
    80003586:	ed650513          	addi	a0,a0,-298 # 80008458 <etext+0x458>
    8000358a:	fa3fc0ef          	jal	8000052c <printk>
  return 0;
    8000358e:	4501                	li	a0,0
}
    80003590:	70e2                	ld	ra,56(sp)
    80003592:	7442                	ld	s0,48(sp)
    80003594:	6121                	addi	sp,sp,64
    80003596:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003598:	08000613          	li	a2,128
    8000359c:	4581                	li	a1,0
    8000359e:	854e                	mv	a0,s3
    800035a0:	f6afd0ef          	jal	80000d0a <memset>
      dip->type = type;
    800035a4:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    800035a8:	8526                	mv	a0,s1
    800035aa:	585000ef          	jal	8000432e <log_write>
      brelse(bp);
    800035ae:	8526                	mv	a0,s1
    800035b0:	b41ff0ef          	jal	800030f0 <brelse>
      return iget(dev, inum);
    800035b4:	0009059b          	sext.w	a1,s2
    800035b8:	8556                	mv	a0,s5
    800035ba:	e55ff0ef          	jal	8000340e <iget>
    800035be:	74a2                	ld	s1,40(sp)
    800035c0:	7902                	ld	s2,32(sp)
    800035c2:	69e2                	ld	s3,24(sp)
    800035c4:	6a42                	ld	s4,16(sp)
    800035c6:	6aa2                	ld	s5,8(sp)
    800035c8:	6b02                	ld	s6,0(sp)
    800035ca:	b7d9                	j	80003590 <ialloc+0x80>

00000000800035cc <iupdate>:
{
    800035cc:	1101                	addi	sp,sp,-32
    800035ce:	ec06                	sd	ra,24(sp)
    800035d0:	e822                	sd	s0,16(sp)
    800035d2:	e426                	sd	s1,8(sp)
    800035d4:	e04a                	sd	s2,0(sp)
    800035d6:	1000                	addi	s0,sp,32
    800035d8:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800035da:	415c                	lw	a5,4(a0)
    800035dc:	0037d79b          	srliw	a5,a5,0x3
    800035e0:	00020597          	auipc	a1,0x20
    800035e4:	df85a583          	lw	a1,-520(a1) # 800233d8 <sb+0x18>
    800035e8:	9dbd                	addw	a1,a1,a5
    800035ea:	4108                	lw	a0,0(a0)
    800035ec:	9fdff0ef          	jal	80002fe8 <bread>
    800035f0:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    800035f2:	05850793          	addi	a5,a0,88
    800035f6:	40d8                	lw	a4,4(s1)
    800035f8:	8b1d                	andi	a4,a4,7
    800035fa:	071e                	slli	a4,a4,0x7
    800035fc:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800035fe:	04449703          	lh	a4,68(s1)
    80003602:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003606:	04649703          	lh	a4,70(s1)
    8000360a:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    8000360e:	04849703          	lh	a4,72(s1)
    80003612:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003616:	04a49703          	lh	a4,74(s1)
    8000361a:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    8000361e:	44f8                	lw	a4,76(s1)
    80003620:	c798                	sw	a4,8(a5)
  dip->uid = ip->uid;
    80003622:	05049703          	lh	a4,80(s1)
    80003626:	00e79623          	sh	a4,12(a5)
  dip->mode = ip->mode;
    8000362a:	05249703          	lh	a4,82(s1)
    8000362e:	00e79723          	sh	a4,14(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003632:	03400613          	li	a2,52
    80003636:	05448593          	addi	a1,s1,84
    8000363a:	01078513          	addi	a0,a5,16
    8000363e:	f2cfd0ef          	jal	80000d6a <memmove>
  log_write(bp);
    80003642:	854a                	mv	a0,s2
    80003644:	4eb000ef          	jal	8000432e <log_write>
  brelse(bp);
    80003648:	854a                	mv	a0,s2
    8000364a:	aa7ff0ef          	jal	800030f0 <brelse>
}
    8000364e:	60e2                	ld	ra,24(sp)
    80003650:	6442                	ld	s0,16(sp)
    80003652:	64a2                	ld	s1,8(sp)
    80003654:	6902                	ld	s2,0(sp)
    80003656:	6105                	addi	sp,sp,32
    80003658:	8082                	ret

000000008000365a <idup>:
{
    8000365a:	1101                	addi	sp,sp,-32
    8000365c:	ec06                	sd	ra,24(sp)
    8000365e:	e822                	sd	s0,16(sp)
    80003660:	e426                	sd	s1,8(sp)
    80003662:	1000                	addi	s0,sp,32
    80003664:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003666:	00020517          	auipc	a0,0x20
    8000366a:	d7a50513          	addi	a0,a0,-646 # 800233e0 <itable>
    8000366e:	ddcfd0ef          	jal	80000c4a <acquire>
  ip->ref++;
    80003672:	449c                	lw	a5,8(s1)
    80003674:	2785                	addiw	a5,a5,1
    80003676:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003678:	00020517          	auipc	a0,0x20
    8000367c:	d6850513          	addi	a0,a0,-664 # 800233e0 <itable>
    80003680:	e52fd0ef          	jal	80000cd2 <release>
}
    80003684:	8526                	mv	a0,s1
    80003686:	60e2                	ld	ra,24(sp)
    80003688:	6442                	ld	s0,16(sp)
    8000368a:	64a2                	ld	s1,8(sp)
    8000368c:	6105                	addi	sp,sp,32
    8000368e:	8082                	ret

0000000080003690 <ilock>:
{
    80003690:	1101                	addi	sp,sp,-32
    80003692:	ec06                	sd	ra,24(sp)
    80003694:	e822                	sd	s0,16(sp)
    80003696:	e426                	sd	s1,8(sp)
    80003698:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    8000369a:	cd19                	beqz	a0,800036b8 <ilock+0x28>
    8000369c:	84aa                	mv	s1,a0
    8000369e:	451c                	lw	a5,8(a0)
    800036a0:	00f05c63          	blez	a5,800036b8 <ilock+0x28>
  acquiresleep(&ip->lock);
    800036a4:	0541                	addi	a0,a0,16
    800036a6:	5f7000ef          	jal	8000449c <acquiresleep>
  if (ip->valid == 0) {
    800036aa:	40bc                	lw	a5,64(s1)
    800036ac:	cf89                	beqz	a5,800036c6 <ilock+0x36>
}
    800036ae:	60e2                	ld	ra,24(sp)
    800036b0:	6442                	ld	s0,16(sp)
    800036b2:	64a2                	ld	s1,8(sp)
    800036b4:	6105                	addi	sp,sp,32
    800036b6:	8082                	ret
    800036b8:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800036ba:	00005517          	auipc	a0,0x5
    800036be:	db650513          	addi	a0,a0,-586 # 80008470 <etext+0x470>
    800036c2:	994fd0ef          	jal	80000856 <panic>
    800036c6:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800036c8:	40dc                	lw	a5,4(s1)
    800036ca:	0037d79b          	srliw	a5,a5,0x3
    800036ce:	00020597          	auipc	a1,0x20
    800036d2:	d0a5a583          	lw	a1,-758(a1) # 800233d8 <sb+0x18>
    800036d6:	9dbd                	addw	a1,a1,a5
    800036d8:	4088                	lw	a0,0(s1)
    800036da:	90fff0ef          	jal	80002fe8 <bread>
    800036de:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    800036e0:	05850593          	addi	a1,a0,88
    800036e4:	40dc                	lw	a5,4(s1)
    800036e6:	8b9d                	andi	a5,a5,7
    800036e8:	079e                	slli	a5,a5,0x7
    800036ea:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800036ec:	00059783          	lh	a5,0(a1)
    800036f0:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800036f4:	00259783          	lh	a5,2(a1)
    800036f8:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800036fc:	00459783          	lh	a5,4(a1)
    80003700:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003704:	00659783          	lh	a5,6(a1)
    80003708:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000370c:	459c                	lw	a5,8(a1)
    8000370e:	c4fc                	sw	a5,76(s1)
    ip->uid = dip->uid;
    80003710:	00c59783          	lh	a5,12(a1)
    80003714:	04f49823          	sh	a5,80(s1)
    ip->mode = dip->mode;
    80003718:	00e59783          	lh	a5,14(a1)
    8000371c:	04f49923          	sh	a5,82(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003720:	03400613          	li	a2,52
    80003724:	05c1                	addi	a1,a1,16
    80003726:	05448513          	addi	a0,s1,84
    8000372a:	e40fd0ef          	jal	80000d6a <memmove>
    brelse(bp);
    8000372e:	854a                	mv	a0,s2
    80003730:	9c1ff0ef          	jal	800030f0 <brelse>
    ip->valid = 1;
    80003734:	4785                	li	a5,1
    80003736:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    80003738:	04449783          	lh	a5,68(s1)
    8000373c:	c399                	beqz	a5,80003742 <ilock+0xb2>
    8000373e:	6902                	ld	s2,0(sp)
    80003740:	b7bd                	j	800036ae <ilock+0x1e>
      panic("ilock: no type");
    80003742:	00005517          	auipc	a0,0x5
    80003746:	d3650513          	addi	a0,a0,-714 # 80008478 <etext+0x478>
    8000374a:	90cfd0ef          	jal	80000856 <panic>

000000008000374e <iunlock>:
{
    8000374e:	1101                	addi	sp,sp,-32
    80003750:	ec06                	sd	ra,24(sp)
    80003752:	e822                	sd	s0,16(sp)
    80003754:	e426                	sd	s1,8(sp)
    80003756:	e04a                	sd	s2,0(sp)
    80003758:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    8000375a:	c505                	beqz	a0,80003782 <iunlock+0x34>
    8000375c:	84aa                	mv	s1,a0
    8000375e:	01050913          	addi	s2,a0,16
    80003762:	854a                	mv	a0,s2
    80003764:	5c5000ef          	jal	80004528 <holdingsleep>
    80003768:	cd09                	beqz	a0,80003782 <iunlock+0x34>
    8000376a:	449c                	lw	a5,8(s1)
    8000376c:	00f05b63          	blez	a5,80003782 <iunlock+0x34>
  releasesleep(&ip->lock);
    80003770:	854a                	mv	a0,s2
    80003772:	57f000ef          	jal	800044f0 <releasesleep>
}
    80003776:	60e2                	ld	ra,24(sp)
    80003778:	6442                	ld	s0,16(sp)
    8000377a:	64a2                	ld	s1,8(sp)
    8000377c:	6902                	ld	s2,0(sp)
    8000377e:	6105                	addi	sp,sp,32
    80003780:	8082                	ret
    panic("iunlock");
    80003782:	00005517          	auipc	a0,0x5
    80003786:	d0650513          	addi	a0,a0,-762 # 80008488 <etext+0x488>
    8000378a:	8ccfd0ef          	jal	80000856 <panic>

000000008000378e <check_perm>:
{
    8000378e:	1101                	addi	sp,sp,-32
    80003790:	ec06                	sd	ra,24(sp)
    80003792:	e822                	sd	s0,16(sp)
    80003794:	e426                	sd	s1,8(sp)
    80003796:	e04a                	sd	s2,0(sp)
    80003798:	1000                	addi	s0,sp,32
    8000379a:	892a                	mv	s2,a0
    8000379c:	84ae                	mv	s1,a1
  struct proc *p = myproc();
    8000379e:	9e0fe0ef          	jal	8000197e <myproc>
  if (p == 0)
    800037a2:	cd0d                	beqz	a0,800037dc <check_perm+0x4e>
  if (p->uid == 0) {
    800037a4:	1a852783          	lw	a5,424(a0)
    800037a8:	ef89                	bnez	a5,800037c2 <check_perm+0x34>
    if (mask & PERM_EXEC) {
    800037aa:	0014f513          	andi	a0,s1,1
    800037ae:	c51d                	beqz	a0,800037dc <check_perm+0x4e>
      if ((ip->mode & 0111) == 0)
    800037b0:	05295503          	lhu	a0,82(s2)
    800037b4:	04957513          	andi	a0,a0,73
    800037b8:	00153513          	seqz	a0,a0
    800037bc:	40a0053b          	negw	a0,a0
    800037c0:	a831                	j	800037dc <check_perm+0x4e>
  if (p->uid == ip->uid) {
    800037c2:	05091703          	lh	a4,80(s2)
    800037c6:	02f70163          	beq	a4,a5,800037e8 <check_perm+0x5a>
    effective_bits = ip->mode & 07;
    800037ca:	05295503          	lhu	a0,82(s2)
    800037ce:	891d                	andi	a0,a0,7
  if ((effective_bits & mask) == mask)
    800037d0:	8d65                	and	a0,a0,s1
    800037d2:	8d05                	sub	a0,a0,s1
    800037d4:	00a03533          	snez	a0,a0
    800037d8:	40a0053b          	negw	a0,a0
}
    800037dc:	60e2                	ld	ra,24(sp)
    800037de:	6442                	ld	s0,16(sp)
    800037e0:	64a2                	ld	s1,8(sp)
    800037e2:	6902                	ld	s2,0(sp)
    800037e4:	6105                	addi	sp,sp,32
    800037e6:	8082                	ret
    effective_bits = (ip->mode >> 6) & 07;
    800037e8:	05291503          	lh	a0,82(s2)
    800037ec:	03751793          	slli	a5,a0,0x37
    800037f0:	03d7d513          	srli	a0,a5,0x3d
    800037f4:	bff1                	j	800037d0 <check_perm+0x42>

00000000800037f6 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800037f6:	7179                	addi	sp,sp,-48
    800037f8:	f406                	sd	ra,40(sp)
    800037fa:	f022                	sd	s0,32(sp)
    800037fc:	ec26                	sd	s1,24(sp)
    800037fe:	e84a                	sd	s2,16(sp)
    80003800:	e44e                	sd	s3,8(sp)
    80003802:	1800                	addi	s0,sp,48
    80003804:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003806:	05450493          	addi	s1,a0,84
    8000380a:	08450913          	addi	s2,a0,132
    8000380e:	a021                	j	80003816 <itrunc+0x20>
    80003810:	0491                	addi	s1,s1,4
    80003812:	01248b63          	beq	s1,s2,80003828 <itrunc+0x32>
    if (ip->addrs[i]) {
    80003816:	408c                	lw	a1,0(s1)
    80003818:	dde5                	beqz	a1,80003810 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    8000381a:	0009a503          	lw	a0,0(s3)
    8000381e:	9bfff0ef          	jal	800031dc <bfree>
      ip->addrs[i] = 0;
    80003822:	0004a023          	sw	zero,0(s1)
    80003826:	b7ed                	j	80003810 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    80003828:	0849a583          	lw	a1,132(s3)
    8000382c:	ed89                	bnez	a1,80003846 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    8000382e:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003832:	854e                	mv	a0,s3
    80003834:	d99ff0ef          	jal	800035cc <iupdate>
}
    80003838:	70a2                	ld	ra,40(sp)
    8000383a:	7402                	ld	s0,32(sp)
    8000383c:	64e2                	ld	s1,24(sp)
    8000383e:	6942                	ld	s2,16(sp)
    80003840:	69a2                	ld	s3,8(sp)
    80003842:	6145                	addi	sp,sp,48
    80003844:	8082                	ret
    80003846:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003848:	0009a503          	lw	a0,0(s3)
    8000384c:	f9cff0ef          	jal	80002fe8 <bread>
    80003850:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    80003852:	05850493          	addi	s1,a0,88
    80003856:	45850913          	addi	s2,a0,1112
    8000385a:	a021                	j	80003862 <itrunc+0x6c>
    8000385c:	0491                	addi	s1,s1,4
    8000385e:	01248963          	beq	s1,s2,80003870 <itrunc+0x7a>
      if (a[j])
    80003862:	408c                	lw	a1,0(s1)
    80003864:	dde5                	beqz	a1,8000385c <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003866:	0009a503          	lw	a0,0(s3)
    8000386a:	973ff0ef          	jal	800031dc <bfree>
    8000386e:	b7fd                	j	8000385c <itrunc+0x66>
    brelse(bp);
    80003870:	8552                	mv	a0,s4
    80003872:	87fff0ef          	jal	800030f0 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003876:	0849a583          	lw	a1,132(s3)
    8000387a:	0009a503          	lw	a0,0(s3)
    8000387e:	95fff0ef          	jal	800031dc <bfree>
    ip->addrs[NDIRECT] = 0;
    80003882:	0809a223          	sw	zero,132(s3)
    80003886:	6a02                	ld	s4,0(sp)
    80003888:	b75d                	j	8000382e <itrunc+0x38>

000000008000388a <iput>:
{
    8000388a:	7179                	addi	sp,sp,-48
    8000388c:	f406                	sd	ra,40(sp)
    8000388e:	f022                	sd	s0,32(sp)
    80003890:	ec26                	sd	s1,24(sp)
    80003892:	1800                	addi	s0,sp,48
    80003894:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003896:	00020517          	auipc	a0,0x20
    8000389a:	b4a50513          	addi	a0,a0,-1206 # 800233e0 <itable>
    8000389e:	bacfd0ef          	jal	80000c4a <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800038a2:	449c                	lw	a5,8(s1)
    800038a4:	4705                	li	a4,1
    800038a6:	00e78f63          	beq	a5,a4,800038c4 <iput+0x3a>
  ip->ref--;
    800038aa:	37fd                	addiw	a5,a5,-1
    800038ac:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800038ae:	00020517          	auipc	a0,0x20
    800038b2:	b3250513          	addi	a0,a0,-1230 # 800233e0 <itable>
    800038b6:	c1cfd0ef          	jal	80000cd2 <release>
}
    800038ba:	70a2                	ld	ra,40(sp)
    800038bc:	7402                	ld	s0,32(sp)
    800038be:	64e2                	ld	s1,24(sp)
    800038c0:	6145                	addi	sp,sp,48
    800038c2:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800038c4:	40b8                	lw	a4,64(s1)
    800038c6:	d375                	beqz	a4,800038aa <iput+0x20>
    800038c8:	e84a                	sd	s2,16(sp)
    800038ca:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    800038cc:	0004aa03          	lw	s4,0(s1)
    800038d0:	0044a903          	lw	s2,4(s1)
  if (last) {
    800038d4:	04a49703          	lh	a4,74(s1)
    800038d8:	ef3d                	bnez	a4,80003956 <iput+0xcc>
    800038da:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    800038dc:	01048793          	addi	a5,s1,16
    800038e0:	89be                	mv	s3,a5
    800038e2:	853e                	mv	a0,a5
    800038e4:	3b9000ef          	jal	8000449c <acquiresleep>
    release(&itable.lock);
    800038e8:	00020517          	auipc	a0,0x20
    800038ec:	af850513          	addi	a0,a0,-1288 # 800233e0 <itable>
    800038f0:	be2fd0ef          	jal	80000cd2 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    800038f4:	8526                	mv	a0,s1
    800038f6:	f01ff0ef          	jal	800037f6 <itrunc>
    ip->valid = 0;
    800038fa:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800038fe:	854e                	mv	a0,s3
    80003900:	3f1000ef          	jal	800044f0 <releasesleep>
    acquire(&itable.lock);
    80003904:	00020517          	auipc	a0,0x20
    80003908:	adc50513          	addi	a0,a0,-1316 # 800233e0 <itable>
    8000390c:	b3efd0ef          	jal	80000c4a <acquire>
  ip->ref--;
    80003910:	449c                	lw	a5,8(s1)
    80003912:	37fd                	addiw	a5,a5,-1
    80003914:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003916:	00020517          	auipc	a0,0x20
    8000391a:	aca50513          	addi	a0,a0,-1334 # 800233e0 <itable>
    8000391e:	bb4fd0ef          	jal	80000cd2 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003922:	0039579b          	srliw	a5,s2,0x3
    80003926:	00020597          	auipc	a1,0x20
    8000392a:	ab25a583          	lw	a1,-1358(a1) # 800233d8 <sb+0x18>
    8000392e:	9dbd                	addw	a1,a1,a5
    80003930:	8552                	mv	a0,s4
    80003932:	eb6ff0ef          	jal	80002fe8 <bread>
    80003936:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003938:	00797793          	andi	a5,s2,7
  dip->type = 0;
    8000393c:	079e                	slli	a5,a5,0x7
    8000393e:	97aa                	add	a5,a5,a0
    80003940:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    80003944:	1eb000ef          	jal	8000432e <log_write>
  brelse(bp);
    80003948:	8526                	mv	a0,s1
    8000394a:	fa6ff0ef          	jal	800030f0 <brelse>
}
    8000394e:	6942                	ld	s2,16(sp)
    80003950:	69a2                	ld	s3,8(sp)
    80003952:	6a02                	ld	s4,0(sp)
    80003954:	b79d                	j	800038ba <iput+0x30>
    80003956:	6942                	ld	s2,16(sp)
    80003958:	6a02                	ld	s4,0(sp)
    8000395a:	bf81                	j	800038aa <iput+0x20>

000000008000395c <iunlockput>:
{
    8000395c:	1101                	addi	sp,sp,-32
    8000395e:	ec06                	sd	ra,24(sp)
    80003960:	e822                	sd	s0,16(sp)
    80003962:	e426                	sd	s1,8(sp)
    80003964:	1000                	addi	s0,sp,32
    80003966:	84aa                	mv	s1,a0
  iunlock(ip);
    80003968:	de7ff0ef          	jal	8000374e <iunlock>
  iput(ip);
    8000396c:	8526                	mv	a0,s1
    8000396e:	f1dff0ef          	jal	8000388a <iput>
}
    80003972:	60e2                	ld	ra,24(sp)
    80003974:	6442                	ld	s0,16(sp)
    80003976:	64a2                	ld	s1,8(sp)
    80003978:	6105                	addi	sp,sp,32
    8000397a:	8082                	ret

000000008000397c <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000397c:	00020717          	auipc	a4,0x20
    80003980:	a5072703          	lw	a4,-1456(a4) # 800233cc <sb+0xc>
    80003984:	4785                	li	a5,1
    80003986:	0ae7fe63          	bgeu	a5,a4,80003a42 <ireclaim+0xc6>
{
    8000398a:	7139                	addi	sp,sp,-64
    8000398c:	fc06                	sd	ra,56(sp)
    8000398e:	f822                	sd	s0,48(sp)
    80003990:	f426                	sd	s1,40(sp)
    80003992:	f04a                	sd	s2,32(sp)
    80003994:	ec4e                	sd	s3,24(sp)
    80003996:	e852                	sd	s4,16(sp)
    80003998:	e456                	sd	s5,8(sp)
    8000399a:	e05a                	sd	s6,0(sp)
    8000399c:	0080                	addi	s0,sp,64
    8000399e:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800039a0:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800039a2:	00020a17          	auipc	s4,0x20
    800039a6:	a1ea0a13          	addi	s4,s4,-1506 # 800233c0 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    800039aa:	00005b17          	auipc	s6,0x5
    800039ae:	ae6b0b13          	addi	s6,s6,-1306 # 80008490 <etext+0x490>
    800039b2:	a099                	j	800039f8 <ireclaim+0x7c>
    800039b4:	85ce                	mv	a1,s3
    800039b6:	855a                	mv	a0,s6
    800039b8:	b75fc0ef          	jal	8000052c <printk>
      ip = iget(dev, inum);
    800039bc:	85ce                	mv	a1,s3
    800039be:	8556                	mv	a0,s5
    800039c0:	a4fff0ef          	jal	8000340e <iget>
    800039c4:	89aa                	mv	s3,a0
    brelse(bp);
    800039c6:	854a                	mv	a0,s2
    800039c8:	f28ff0ef          	jal	800030f0 <brelse>
    if (ip) {
    800039cc:	00098f63          	beqz	s3,800039ea <ireclaim+0x6e>
      begin_op();
    800039d0:	7b0000ef          	jal	80004180 <begin_op>
      ilock(ip);
    800039d4:	854e                	mv	a0,s3
    800039d6:	cbbff0ef          	jal	80003690 <ilock>
      iunlock(ip);
    800039da:	854e                	mv	a0,s3
    800039dc:	d73ff0ef          	jal	8000374e <iunlock>
      iput(ip);
    800039e0:	854e                	mv	a0,s3
    800039e2:	ea9ff0ef          	jal	8000388a <iput>
      end_op();
    800039e6:	027000ef          	jal	8000420c <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800039ea:	0485                	addi	s1,s1,1
    800039ec:	00ca2703          	lw	a4,12(s4)
    800039f0:	0004879b          	sext.w	a5,s1
    800039f4:	02e7fd63          	bgeu	a5,a4,80003a2e <ireclaim+0xb2>
    800039f8:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800039fc:	0034d593          	srli	a1,s1,0x3
    80003a00:	018a2783          	lw	a5,24(s4)
    80003a04:	9dbd                	addw	a1,a1,a5
    80003a06:	8556                	mv	a0,s5
    80003a08:	de0ff0ef          	jal	80002fe8 <bread>
    80003a0c:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003a0e:	05850793          	addi	a5,a0,88
    80003a12:	0079f713          	andi	a4,s3,7
    80003a16:	071e                	slli	a4,a4,0x7
    80003a18:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    80003a1a:	00079703          	lh	a4,0(a5)
    80003a1e:	c701                	beqz	a4,80003a26 <ireclaim+0xaa>
    80003a20:	00679783          	lh	a5,6(a5)
    80003a24:	dbc1                	beqz	a5,800039b4 <ireclaim+0x38>
    brelse(bp);
    80003a26:	854a                	mv	a0,s2
    80003a28:	ec8ff0ef          	jal	800030f0 <brelse>
    if (ip) {
    80003a2c:	bf7d                	j	800039ea <ireclaim+0x6e>
}
    80003a2e:	70e2                	ld	ra,56(sp)
    80003a30:	7442                	ld	s0,48(sp)
    80003a32:	74a2                	ld	s1,40(sp)
    80003a34:	7902                	ld	s2,32(sp)
    80003a36:	69e2                	ld	s3,24(sp)
    80003a38:	6a42                	ld	s4,16(sp)
    80003a3a:	6aa2                	ld	s5,8(sp)
    80003a3c:	6b02                	ld	s6,0(sp)
    80003a3e:	6121                	addi	sp,sp,64
    80003a40:	8082                	ret
    80003a42:	8082                	ret

0000000080003a44 <fsinit>:
{
    80003a44:	1101                	addi	sp,sp,-32
    80003a46:	ec06                	sd	ra,24(sp)
    80003a48:	e822                	sd	s0,16(sp)
    80003a4a:	e426                	sd	s1,8(sp)
    80003a4c:	e04a                	sd	s2,0(sp)
    80003a4e:	1000                	addi	s0,sp,32
    80003a50:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003a52:	4585                	li	a1,1
    80003a54:	d94ff0ef          	jal	80002fe8 <bread>
    80003a58:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003a5a:	02000613          	li	a2,32
    80003a5e:	05850593          	addi	a1,a0,88
    80003a62:	00020517          	auipc	a0,0x20
    80003a66:	95e50513          	addi	a0,a0,-1698 # 800233c0 <sb>
    80003a6a:	b00fd0ef          	jal	80000d6a <memmove>
  brelse(bp);
    80003a6e:	8526                	mv	a0,s1
    80003a70:	e80ff0ef          	jal	800030f0 <brelse>
  if (sb.magic != FSMAGIC)
    80003a74:	00020717          	auipc	a4,0x20
    80003a78:	94c72703          	lw	a4,-1716(a4) # 800233c0 <sb>
    80003a7c:	102037b7          	lui	a5,0x10203
    80003a80:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003a84:	02f71263          	bne	a4,a5,80003aa8 <fsinit+0x64>
  initlog(dev, &sb);
    80003a88:	00020597          	auipc	a1,0x20
    80003a8c:	93858593          	addi	a1,a1,-1736 # 800233c0 <sb>
    80003a90:	854a                	mv	a0,s2
    80003a92:	66c000ef          	jal	800040fe <initlog>
  ireclaim(dev);
    80003a96:	854a                	mv	a0,s2
    80003a98:	ee5ff0ef          	jal	8000397c <ireclaim>
}
    80003a9c:	60e2                	ld	ra,24(sp)
    80003a9e:	6442                	ld	s0,16(sp)
    80003aa0:	64a2                	ld	s1,8(sp)
    80003aa2:	6902                	ld	s2,0(sp)
    80003aa4:	6105                	addi	sp,sp,32
    80003aa6:	8082                	ret
    panic("invalid file system");
    80003aa8:	00005517          	auipc	a0,0x5
    80003aac:	a0850513          	addi	a0,a0,-1528 # 800084b0 <etext+0x4b0>
    80003ab0:	da7fc0ef          	jal	80000856 <panic>

0000000080003ab4 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003ab4:	1141                	addi	sp,sp,-16
    80003ab6:	e406                	sd	ra,8(sp)
    80003ab8:	e022                	sd	s0,0(sp)
    80003aba:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003abc:	411c                	lw	a5,0(a0)
    80003abe:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003ac0:	415c                	lw	a5,4(a0)
    80003ac2:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003ac4:	04451783          	lh	a5,68(a0)
    80003ac8:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003acc:	04a51783          	lh	a5,74(a0)
    80003ad0:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003ad4:	04c56783          	lwu	a5,76(a0)
    80003ad8:	e99c                	sd	a5,16(a1)
}
    80003ada:	60a2                	ld	ra,8(sp)
    80003adc:	6402                	ld	s0,0(sp)
    80003ade:	0141                	addi	sp,sp,16
    80003ae0:	8082                	ret

0000000080003ae2 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003ae2:	457c                	lw	a5,76(a0)
    80003ae4:	0ed7e663          	bltu	a5,a3,80003bd0 <readi+0xee>
{
    80003ae8:	7159                	addi	sp,sp,-112
    80003aea:	f486                	sd	ra,104(sp)
    80003aec:	f0a2                	sd	s0,96(sp)
    80003aee:	eca6                	sd	s1,88(sp)
    80003af0:	e0d2                	sd	s4,64(sp)
    80003af2:	fc56                	sd	s5,56(sp)
    80003af4:	f85a                	sd	s6,48(sp)
    80003af6:	f45e                	sd	s7,40(sp)
    80003af8:	1880                	addi	s0,sp,112
    80003afa:	8b2a                	mv	s6,a0
    80003afc:	8bae                	mv	s7,a1
    80003afe:	8a32                	mv	s4,a2
    80003b00:	84b6                	mv	s1,a3
    80003b02:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003b04:	9f35                	addw	a4,a4,a3
    return 0;
    80003b06:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003b08:	0ad76b63          	bltu	a4,a3,80003bbe <readi+0xdc>
    80003b0c:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80003b0e:	00e7f463          	bgeu	a5,a4,80003b16 <readi+0x34>
    n = ip->size - off;
    80003b12:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003b16:	080a8b63          	beqz	s5,80003bac <readi+0xca>
    80003b1a:	e8ca                	sd	s2,80(sp)
    80003b1c:	f062                	sd	s8,32(sp)
    80003b1e:	ec66                	sd	s9,24(sp)
    80003b20:	e86a                	sd	s10,16(sp)
    80003b22:	e46e                	sd	s11,8(sp)
    80003b24:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003b26:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003b2a:	5c7d                	li	s8,-1
    80003b2c:	a80d                	j	80003b5e <readi+0x7c>
    80003b2e:	020d1d93          	slli	s11,s10,0x20
    80003b32:	020ddd93          	srli	s11,s11,0x20
    80003b36:	05890613          	addi	a2,s2,88
    80003b3a:	86ee                	mv	a3,s11
    80003b3c:	963e                	add	a2,a2,a5
    80003b3e:	85d2                	mv	a1,s4
    80003b40:	855e                	mv	a0,s7
    80003b42:	861fe0ef          	jal	800023a2 <either_copyout>
    80003b46:	05850363          	beq	a0,s8,80003b8c <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003b4a:	854a                	mv	a0,s2
    80003b4c:	da4ff0ef          	jal	800030f0 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003b50:	013d09bb          	addw	s3,s10,s3
    80003b54:	009d04bb          	addw	s1,s10,s1
    80003b58:	9a6e                	add	s4,s4,s11
    80003b5a:	0559f363          	bgeu	s3,s5,80003ba0 <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80003b5e:	00a4d59b          	srliw	a1,s1,0xa
    80003b62:	855a                	mv	a0,s6
    80003b64:	feaff0ef          	jal	8000334e <bmap>
    80003b68:	85aa                	mv	a1,a0
    if (addr == 0)
    80003b6a:	c139                	beqz	a0,80003bb0 <readi+0xce>
    bp = bread(ip->dev, addr);
    80003b6c:	000b2503          	lw	a0,0(s6)
    80003b70:	c78ff0ef          	jal	80002fe8 <bread>
    80003b74:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003b76:	3ff4f793          	andi	a5,s1,1023
    80003b7a:	40fc873b          	subw	a4,s9,a5
    80003b7e:	413a86bb          	subw	a3,s5,s3
    80003b82:	8d3a                	mv	s10,a4
    80003b84:	fae6f5e3          	bgeu	a3,a4,80003b2e <readi+0x4c>
    80003b88:	8d36                	mv	s10,a3
    80003b8a:	b755                	j	80003b2e <readi+0x4c>
      brelse(bp);
    80003b8c:	854a                	mv	a0,s2
    80003b8e:	d62ff0ef          	jal	800030f0 <brelse>
      tot = -1;
    80003b92:	59fd                	li	s3,-1
      break;
    80003b94:	6946                	ld	s2,80(sp)
    80003b96:	7c02                	ld	s8,32(sp)
    80003b98:	6ce2                	ld	s9,24(sp)
    80003b9a:	6d42                	ld	s10,16(sp)
    80003b9c:	6da2                	ld	s11,8(sp)
    80003b9e:	a831                	j	80003bba <readi+0xd8>
    80003ba0:	6946                	ld	s2,80(sp)
    80003ba2:	7c02                	ld	s8,32(sp)
    80003ba4:	6ce2                	ld	s9,24(sp)
    80003ba6:	6d42                	ld	s10,16(sp)
    80003ba8:	6da2                	ld	s11,8(sp)
    80003baa:	a801                	j	80003bba <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003bac:	89d6                	mv	s3,s5
    80003bae:	a031                	j	80003bba <readi+0xd8>
    80003bb0:	6946                	ld	s2,80(sp)
    80003bb2:	7c02                	ld	s8,32(sp)
    80003bb4:	6ce2                	ld	s9,24(sp)
    80003bb6:	6d42                	ld	s10,16(sp)
    80003bb8:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003bba:	854e                	mv	a0,s3
    80003bbc:	69a6                	ld	s3,72(sp)
}
    80003bbe:	70a6                	ld	ra,104(sp)
    80003bc0:	7406                	ld	s0,96(sp)
    80003bc2:	64e6                	ld	s1,88(sp)
    80003bc4:	6a06                	ld	s4,64(sp)
    80003bc6:	7ae2                	ld	s5,56(sp)
    80003bc8:	7b42                	ld	s6,48(sp)
    80003bca:	7ba2                	ld	s7,40(sp)
    80003bcc:	6165                	addi	sp,sp,112
    80003bce:	8082                	ret
    return 0;
    80003bd0:	4501                	li	a0,0
}
    80003bd2:	8082                	ret

0000000080003bd4 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003bd4:	457c                	lw	a5,76(a0)
    80003bd6:	0ed7ee63          	bltu	a5,a3,80003cd2 <writei+0xfe>
{
    80003bda:	7159                	addi	sp,sp,-112
    80003bdc:	f486                	sd	ra,104(sp)
    80003bde:	f0a2                	sd	s0,96(sp)
    80003be0:	e8ca                	sd	s2,80(sp)
    80003be2:	e0d2                	sd	s4,64(sp)
    80003be4:	fc56                	sd	s5,56(sp)
    80003be6:	f85a                	sd	s6,48(sp)
    80003be8:	f45e                	sd	s7,40(sp)
    80003bea:	1880                	addi	s0,sp,112
    80003bec:	8aaa                	mv	s5,a0
    80003bee:	8bae                	mv	s7,a1
    80003bf0:	8a32                	mv	s4,a2
    80003bf2:	8936                	mv	s2,a3
    80003bf4:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003bf6:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003bfa:	00043737          	lui	a4,0x43
    80003bfe:	0cf76c63          	bltu	a4,a5,80003cd6 <writei+0x102>
    80003c02:	0cd7ea63          	bltu	a5,a3,80003cd6 <writei+0x102>
    80003c06:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003c08:	0a0b0d63          	beqz	s6,80003cc2 <writei+0xee>
    80003c0c:	eca6                	sd	s1,88(sp)
    80003c0e:	f062                	sd	s8,32(sp)
    80003c10:	ec66                	sd	s9,24(sp)
    80003c12:	e86a                	sd	s10,16(sp)
    80003c14:	e46e                	sd	s11,8(sp)
    80003c16:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003c18:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003c1c:	5c7d                	li	s8,-1
    80003c1e:	a825                	j	80003c56 <writei+0x82>
    80003c20:	020d1d93          	slli	s11,s10,0x20
    80003c24:	020ddd93          	srli	s11,s11,0x20
    80003c28:	05848513          	addi	a0,s1,88
    80003c2c:	86ee                	mv	a3,s11
    80003c2e:	8652                	mv	a2,s4
    80003c30:	85de                	mv	a1,s7
    80003c32:	953e                	add	a0,a0,a5
    80003c34:	fbafe0ef          	jal	800023ee <either_copyin>
    80003c38:	05850663          	beq	a0,s8,80003c84 <writei+0xb0>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003c3c:	8526                	mv	a0,s1
    80003c3e:	6f0000ef          	jal	8000432e <log_write>
    brelse(bp);
    80003c42:	8526                	mv	a0,s1
    80003c44:	cacff0ef          	jal	800030f0 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003c48:	013d09bb          	addw	s3,s10,s3
    80003c4c:	012d093b          	addw	s2,s10,s2
    80003c50:	9a6e                	add	s4,s4,s11
    80003c52:	0369ff63          	bgeu	s3,s6,80003c90 <writei+0xbc>
    uint addr = bmap(ip, off / BSIZE);
    80003c56:	00a9559b          	srliw	a1,s2,0xa
    80003c5a:	8556                	mv	a0,s5
    80003c5c:	ef2ff0ef          	jal	8000334e <bmap>
    80003c60:	85aa                	mv	a1,a0
    if (addr == 0)
    80003c62:	c51d                	beqz	a0,80003c90 <writei+0xbc>
    bp = bread(ip->dev, addr);
    80003c64:	000aa503          	lw	a0,0(s5)
    80003c68:	b80ff0ef          	jal	80002fe8 <bread>
    80003c6c:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003c6e:	3ff97793          	andi	a5,s2,1023
    80003c72:	40fc873b          	subw	a4,s9,a5
    80003c76:	413b06bb          	subw	a3,s6,s3
    80003c7a:	8d3a                	mv	s10,a4
    80003c7c:	fae6f2e3          	bgeu	a3,a4,80003c20 <writei+0x4c>
    80003c80:	8d36                	mv	s10,a3
    80003c82:	bf79                	j	80003c20 <writei+0x4c>
      log_write(bp);
    80003c84:	8526                	mv	a0,s1
    80003c86:	6a8000ef          	jal	8000432e <log_write>
      brelse(bp);
    80003c8a:	8526                	mv	a0,s1
    80003c8c:	c64ff0ef          	jal	800030f0 <brelse>
  }

  if (off > ip->size)
    80003c90:	04caa783          	lw	a5,76(s5)
    80003c94:	0327f963          	bgeu	a5,s2,80003cc6 <writei+0xf2>
    ip->size = off;
    80003c98:	052aa623          	sw	s2,76(s5)
    80003c9c:	64e6                	ld	s1,88(sp)
    80003c9e:	7c02                	ld	s8,32(sp)
    80003ca0:	6ce2                	ld	s9,24(sp)
    80003ca2:	6d42                	ld	s10,16(sp)
    80003ca4:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003ca6:	8556                	mv	a0,s5
    80003ca8:	925ff0ef          	jal	800035cc <iupdate>

  return tot;
    80003cac:	854e                	mv	a0,s3
    80003cae:	69a6                	ld	s3,72(sp)
}
    80003cb0:	70a6                	ld	ra,104(sp)
    80003cb2:	7406                	ld	s0,96(sp)
    80003cb4:	6946                	ld	s2,80(sp)
    80003cb6:	6a06                	ld	s4,64(sp)
    80003cb8:	7ae2                	ld	s5,56(sp)
    80003cba:	7b42                	ld	s6,48(sp)
    80003cbc:	7ba2                	ld	s7,40(sp)
    80003cbe:	6165                	addi	sp,sp,112
    80003cc0:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003cc2:	89da                	mv	s3,s6
    80003cc4:	b7cd                	j	80003ca6 <writei+0xd2>
    80003cc6:	64e6                	ld	s1,88(sp)
    80003cc8:	7c02                	ld	s8,32(sp)
    80003cca:	6ce2                	ld	s9,24(sp)
    80003ccc:	6d42                	ld	s10,16(sp)
    80003cce:	6da2                	ld	s11,8(sp)
    80003cd0:	bfd9                	j	80003ca6 <writei+0xd2>
    return -1;
    80003cd2:	557d                	li	a0,-1
}
    80003cd4:	8082                	ret
    return -1;
    80003cd6:	557d                	li	a0,-1
    80003cd8:	bfe1                	j	80003cb0 <writei+0xdc>

0000000080003cda <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003cda:	1141                	addi	sp,sp,-16
    80003cdc:	e406                	sd	ra,8(sp)
    80003cde:	e022                	sd	s0,0(sp)
    80003ce0:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003ce2:	4639                	li	a2,14
    80003ce4:	8fafd0ef          	jal	80000dde <strncmp>
}
    80003ce8:	60a2                	ld	ra,8(sp)
    80003cea:	6402                	ld	s0,0(sp)
    80003cec:	0141                	addi	sp,sp,16
    80003cee:	8082                	ret

0000000080003cf0 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003cf0:	711d                	addi	sp,sp,-96
    80003cf2:	ec86                	sd	ra,88(sp)
    80003cf4:	e8a2                	sd	s0,80(sp)
    80003cf6:	e4a6                	sd	s1,72(sp)
    80003cf8:	e0ca                	sd	s2,64(sp)
    80003cfa:	fc4e                	sd	s3,56(sp)
    80003cfc:	f852                	sd	s4,48(sp)
    80003cfe:	f456                	sd	s5,40(sp)
    80003d00:	f05a                	sd	s6,32(sp)
    80003d02:	ec5e                	sd	s7,24(sp)
    80003d04:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003d06:	04451703          	lh	a4,68(a0)
    80003d0a:	4785                	li	a5,1
    80003d0c:	00f71f63          	bne	a4,a5,80003d2a <dirlookup+0x3a>
    80003d10:	892a                	mv	s2,a0
    80003d12:	8aae                	mv	s5,a1
    80003d14:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003d16:	457c                	lw	a5,76(a0)
    80003d18:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d1a:	fa040a13          	addi	s4,s0,-96
    80003d1e:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003d20:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003d24:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003d26:	e39d                	bnez	a5,80003d4c <dirlookup+0x5c>
    80003d28:	a8b9                	j	80003d86 <dirlookup+0x96>
    panic("dirlookup not DIR");
    80003d2a:	00004517          	auipc	a0,0x4
    80003d2e:	79e50513          	addi	a0,a0,1950 # 800084c8 <etext+0x4c8>
    80003d32:	b25fc0ef          	jal	80000856 <panic>
      panic("dirlookup read");
    80003d36:	00004517          	auipc	a0,0x4
    80003d3a:	7aa50513          	addi	a0,a0,1962 # 800084e0 <etext+0x4e0>
    80003d3e:	b19fc0ef          	jal	80000856 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003d42:	24c1                	addiw	s1,s1,16
    80003d44:	04c92783          	lw	a5,76(s2)
    80003d48:	02f4fe63          	bgeu	s1,a5,80003d84 <dirlookup+0x94>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d4c:	874e                	mv	a4,s3
    80003d4e:	86a6                	mv	a3,s1
    80003d50:	8652                	mv	a2,s4
    80003d52:	4581                	li	a1,0
    80003d54:	854a                	mv	a0,s2
    80003d56:	d8dff0ef          	jal	80003ae2 <readi>
    80003d5a:	fd351ee3          	bne	a0,s3,80003d36 <dirlookup+0x46>
    if (de.inum == 0)
    80003d5e:	fa045783          	lhu	a5,-96(s0)
    80003d62:	d3e5                	beqz	a5,80003d42 <dirlookup+0x52>
    if (namecmp(name, de.name) == 0) {
    80003d64:	85da                	mv	a1,s6
    80003d66:	8556                	mv	a0,s5
    80003d68:	f73ff0ef          	jal	80003cda <namecmp>
    80003d6c:	f979                	bnez	a0,80003d42 <dirlookup+0x52>
      if (poff)
    80003d6e:	000b8463          	beqz	s7,80003d76 <dirlookup+0x86>
        *poff = off;
    80003d72:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003d76:	fa045583          	lhu	a1,-96(s0)
    80003d7a:	00092503          	lw	a0,0(s2)
    80003d7e:	e90ff0ef          	jal	8000340e <iget>
    80003d82:	a011                	j	80003d86 <dirlookup+0x96>
  return 0;
    80003d84:	4501                	li	a0,0
}
    80003d86:	60e6                	ld	ra,88(sp)
    80003d88:	6446                	ld	s0,80(sp)
    80003d8a:	64a6                	ld	s1,72(sp)
    80003d8c:	6906                	ld	s2,64(sp)
    80003d8e:	79e2                	ld	s3,56(sp)
    80003d90:	7a42                	ld	s4,48(sp)
    80003d92:	7aa2                	ld	s5,40(sp)
    80003d94:	7b02                	ld	s6,32(sp)
    80003d96:	6be2                	ld	s7,24(sp)
    80003d98:	6125                	addi	sp,sp,96
    80003d9a:	8082                	ret

0000000080003d9c <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80003d9c:	711d                	addi	sp,sp,-96
    80003d9e:	ec86                	sd	ra,88(sp)
    80003da0:	e8a2                	sd	s0,80(sp)
    80003da2:	e4a6                	sd	s1,72(sp)
    80003da4:	e0ca                	sd	s2,64(sp)
    80003da6:	fc4e                	sd	s3,56(sp)
    80003da8:	f852                	sd	s4,48(sp)
    80003daa:	f456                	sd	s5,40(sp)
    80003dac:	f05a                	sd	s6,32(sp)
    80003dae:	ec5e                	sd	s7,24(sp)
    80003db0:	e862                	sd	s8,16(sp)
    80003db2:	e466                	sd	s9,8(sp)
    80003db4:	e06a                	sd	s10,0(sp)
    80003db6:	1080                	addi	s0,sp,96
    80003db8:	84aa                	mv	s1,a0
    80003dba:	8b2e                	mv	s6,a1
    80003dbc:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80003dbe:	00054703          	lbu	a4,0(a0)
    80003dc2:	02f00793          	li	a5,47
    80003dc6:	00f70f63          	beq	a4,a5,80003de4 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003dca:	bb5fd0ef          	jal	8000197e <myproc>
    80003dce:	15053503          	ld	a0,336(a0)
    80003dd2:	889ff0ef          	jal	8000365a <idup>
    80003dd6:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003dd8:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80003ddc:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003dde:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003de0:	4b85                	li	s7,1
    80003de2:	a07d                	j	80003e90 <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80003de4:	4585                	li	a1,1
    80003de6:	852e                	mv	a0,a1
    80003de8:	e26ff0ef          	jal	8000340e <iget>
    80003dec:	8a2a                	mv	s4,a0
    80003dee:	b7ed                	j	80003dd8 <namex+0x3c>
      iunlockput(ip);
    80003df0:	8552                	mv	a0,s4
    80003df2:	b6bff0ef          	jal	8000395c <iunlockput>
      return 0;
    80003df6:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003df8:	8552                	mv	a0,s4
    80003dfa:	60e6                	ld	ra,88(sp)
    80003dfc:	6446                	ld	s0,80(sp)
    80003dfe:	64a6                	ld	s1,72(sp)
    80003e00:	6906                	ld	s2,64(sp)
    80003e02:	79e2                	ld	s3,56(sp)
    80003e04:	7a42                	ld	s4,48(sp)
    80003e06:	7aa2                	ld	s5,40(sp)
    80003e08:	7b02                	ld	s6,32(sp)
    80003e0a:	6be2                	ld	s7,24(sp)
    80003e0c:	6c42                	ld	s8,16(sp)
    80003e0e:	6ca2                	ld	s9,8(sp)
    80003e10:	6d02                	ld	s10,0(sp)
    80003e12:	6125                	addi	sp,sp,96
    80003e14:	8082                	ret
      iunlockput(ip);
    80003e16:	8552                	mv	a0,s4
    80003e18:	b45ff0ef          	jal	8000395c <iunlockput>
      return 0;
    80003e1c:	4a01                	li	s4,0
    80003e1e:	bfe9                	j	80003df8 <namex+0x5c>
      iunlock(ip);
    80003e20:	8552                	mv	a0,s4
    80003e22:	92dff0ef          	jal	8000374e <iunlock>
      return ip;
    80003e26:	bfc9                	j	80003df8 <namex+0x5c>
      iunlockput(ip);
    80003e28:	8552                	mv	a0,s4
    80003e2a:	b33ff0ef          	jal	8000395c <iunlockput>
      return 0;
    80003e2e:	8a4a                	mv	s4,s2
    80003e30:	b7e1                	j	80003df8 <namex+0x5c>
  while (*path != '/' && *path != 0)
    80003e32:	8926                	mv	s2,s1
  len = path - s;
    80003e34:	4d01                	li	s10,0
    80003e36:	4601                	li	a2,0
    memmove(name, s, len);
    80003e38:	2601                	sext.w	a2,a2
    80003e3a:	85a6                	mv	a1,s1
    80003e3c:	8556                	mv	a0,s5
    80003e3e:	f2dfc0ef          	jal	80000d6a <memmove>
    name[len] = 0;
    80003e42:	9d56                	add	s10,s10,s5
    80003e44:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffd7c50>
  while (*path == '/')
    80003e48:	00094783          	lbu	a5,0(s2)
    80003e4c:	09379b63          	bne	a5,s3,80003ee2 <namex+0x146>
    80003e50:	84ca                	mv	s1,s2
    path++;
    80003e52:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003e54:	0004c783          	lbu	a5,0(s1)
    80003e58:	ff378de3          	beq	a5,s3,80003e52 <namex+0xb6>
    ilock(ip);
    80003e5c:	8552                	mv	a0,s4
    80003e5e:	833ff0ef          	jal	80003690 <ilock>
    if (ip->type != T_DIR) {
    80003e62:	044a1783          	lh	a5,68(s4)
    80003e66:	f97795e3          	bne	a5,s7,80003df0 <namex+0x54>
    if (ip->nlink == 0) {
    80003e6a:	04aa1783          	lh	a5,74(s4)
    80003e6e:	d7c5                	beqz	a5,80003e16 <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80003e70:	000b0563          	beqz	s6,80003e7a <namex+0xde>
    80003e74:	0004c783          	lbu	a5,0(s1)
    80003e78:	d7c5                	beqz	a5,80003e20 <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003e7a:	4601                	li	a2,0
    80003e7c:	85d6                	mv	a1,s5
    80003e7e:	8552                	mv	a0,s4
    80003e80:	e71ff0ef          	jal	80003cf0 <dirlookup>
    80003e84:	892a                	mv	s2,a0
    80003e86:	d14d                	beqz	a0,80003e28 <namex+0x8c>
    iunlockput(ip);
    80003e88:	8552                	mv	a0,s4
    80003e8a:	ad3ff0ef          	jal	8000395c <iunlockput>
    ip = next;
    80003e8e:	8a4a                	mv	s4,s2
  while (*path == '/')
    80003e90:	0004c783          	lbu	a5,0(s1)
    80003e94:	01379763          	bne	a5,s3,80003ea2 <namex+0x106>
    path++;
    80003e98:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003e9a:	0004c783          	lbu	a5,0(s1)
    80003e9e:	ff378de3          	beq	a5,s3,80003e98 <namex+0xfc>
  if (*path == 0)
    80003ea2:	c7a1                	beqz	a5,80003eea <namex+0x14e>
  while (*path != '/' && *path != 0)
    80003ea4:	0004c783          	lbu	a5,0(s1)
    80003ea8:	fd178713          	addi	a4,a5,-47
    80003eac:	d359                	beqz	a4,80003e32 <namex+0x96>
    80003eae:	d3d1                	beqz	a5,80003e32 <namex+0x96>
    80003eb0:	8926                	mv	s2,s1
    path++;
    80003eb2:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80003eb4:	00094783          	lbu	a5,0(s2)
    80003eb8:	fd178713          	addi	a4,a5,-47
    80003ebc:	c311                	beqz	a4,80003ec0 <namex+0x124>
    80003ebe:	fbf5                	bnez	a5,80003eb2 <namex+0x116>
  len = path - s;
    80003ec0:	40990633          	sub	a2,s2,s1
    80003ec4:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80003ec8:	f7ac58e3          	bge	s8,s10,80003e38 <namex+0x9c>
    memmove(name, s, DIRSIZ);
    80003ecc:	8666                	mv	a2,s9
    80003ece:	85a6                	mv	a1,s1
    80003ed0:	8556                	mv	a0,s5
    80003ed2:	e99fc0ef          	jal	80000d6a <memmove>
  while (*path == '/')
    80003ed6:	00094783          	lbu	a5,0(s2)
    80003eda:	84ca                	mv	s1,s2
    80003edc:	f7378be3          	beq	a5,s3,80003e52 <namex+0xb6>
    80003ee0:	bfb5                	j	80003e5c <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80003ee2:	00090463          	beqz	s2,80003eea <namex+0x14e>
    80003ee6:	84ca                	mv	s1,s2
    80003ee8:	bf95                	j	80003e5c <namex+0xc0>
  if (nameiparent) {
    80003eea:	f00b07e3          	beqz	s6,80003df8 <namex+0x5c>
    iput(ip);
    80003eee:	8552                	mv	a0,s4
    80003ef0:	99bff0ef          	jal	8000388a <iput>
    return 0;
    80003ef4:	4a01                	li	s4,0
    80003ef6:	b709                	j	80003df8 <namex+0x5c>

0000000080003ef8 <dirlink>:
{
    80003ef8:	715d                	addi	sp,sp,-80
    80003efa:	e486                	sd	ra,72(sp)
    80003efc:	e0a2                	sd	s0,64(sp)
    80003efe:	f84a                	sd	s2,48(sp)
    80003f00:	ec56                	sd	s5,24(sp)
    80003f02:	e85a                	sd	s6,16(sp)
    80003f04:	0880                	addi	s0,sp,80
    80003f06:	892a                	mv	s2,a0
    80003f08:	8aae                	mv	s5,a1
    80003f0a:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003f0c:	4601                	li	a2,0
    80003f0e:	de3ff0ef          	jal	80003cf0 <dirlookup>
    80003f12:	ed1d                	bnez	a0,80003f50 <dirlink+0x58>
    80003f14:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003f16:	04c92483          	lw	s1,76(s2)
    80003f1a:	c4b9                	beqz	s1,80003f68 <dirlink+0x70>
    80003f1c:	f44e                	sd	s3,40(sp)
    80003f1e:	f052                	sd	s4,32(sp)
    80003f20:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003f22:	fb040a13          	addi	s4,s0,-80
    80003f26:	49c1                	li	s3,16
    80003f28:	874e                	mv	a4,s3
    80003f2a:	86a6                	mv	a3,s1
    80003f2c:	8652                	mv	a2,s4
    80003f2e:	4581                	li	a1,0
    80003f30:	854a                	mv	a0,s2
    80003f32:	bb1ff0ef          	jal	80003ae2 <readi>
    80003f36:	03351163          	bne	a0,s3,80003f58 <dirlink+0x60>
    if (de.inum == 0)
    80003f3a:	fb045783          	lhu	a5,-80(s0)
    80003f3e:	c39d                	beqz	a5,80003f64 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003f40:	24c1                	addiw	s1,s1,16
    80003f42:	04c92783          	lw	a5,76(s2)
    80003f46:	fef4e1e3          	bltu	s1,a5,80003f28 <dirlink+0x30>
    80003f4a:	79a2                	ld	s3,40(sp)
    80003f4c:	7a02                	ld	s4,32(sp)
    80003f4e:	a829                	j	80003f68 <dirlink+0x70>
    iput(ip);
    80003f50:	93bff0ef          	jal	8000388a <iput>
    return -1;
    80003f54:	557d                	li	a0,-1
    80003f56:	a83d                	j	80003f94 <dirlink+0x9c>
      panic("dirlink read");
    80003f58:	00004517          	auipc	a0,0x4
    80003f5c:	59850513          	addi	a0,a0,1432 # 800084f0 <etext+0x4f0>
    80003f60:	8f7fc0ef          	jal	80000856 <panic>
    80003f64:	79a2                	ld	s3,40(sp)
    80003f66:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003f68:	4639                	li	a2,14
    80003f6a:	85d6                	mv	a1,s5
    80003f6c:	fb240513          	addi	a0,s0,-78
    80003f70:	ea9fc0ef          	jal	80000e18 <strncpy>
  de.inum = inum;
    80003f74:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003f78:	4741                	li	a4,16
    80003f7a:	86a6                	mv	a3,s1
    80003f7c:	fb040613          	addi	a2,s0,-80
    80003f80:	4581                	li	a1,0
    80003f82:	854a                	mv	a0,s2
    80003f84:	c51ff0ef          	jal	80003bd4 <writei>
    80003f88:	1541                	addi	a0,a0,-16
    80003f8a:	00a03533          	snez	a0,a0
    80003f8e:	40a0053b          	negw	a0,a0
    80003f92:	74e2                	ld	s1,56(sp)
}
    80003f94:	60a6                	ld	ra,72(sp)
    80003f96:	6406                	ld	s0,64(sp)
    80003f98:	7942                	ld	s2,48(sp)
    80003f9a:	6ae2                	ld	s5,24(sp)
    80003f9c:	6b42                	ld	s6,16(sp)
    80003f9e:	6161                	addi	sp,sp,80
    80003fa0:	8082                	ret

0000000080003fa2 <namei>:

struct inode *
namei(char *path)
{
    80003fa2:	1101                	addi	sp,sp,-32
    80003fa4:	ec06                	sd	ra,24(sp)
    80003fa6:	e822                	sd	s0,16(sp)
    80003fa8:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003faa:	fe040613          	addi	a2,s0,-32
    80003fae:	4581                	li	a1,0
    80003fb0:	dedff0ef          	jal	80003d9c <namex>
}
    80003fb4:	60e2                	ld	ra,24(sp)
    80003fb6:	6442                	ld	s0,16(sp)
    80003fb8:	6105                	addi	sp,sp,32
    80003fba:	8082                	ret

0000000080003fbc <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003fbc:	1141                	addi	sp,sp,-16
    80003fbe:	e406                	sd	ra,8(sp)
    80003fc0:	e022                	sd	s0,0(sp)
    80003fc2:	0800                	addi	s0,sp,16
    80003fc4:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003fc6:	4585                	li	a1,1
    80003fc8:	dd5ff0ef          	jal	80003d9c <namex>
}
    80003fcc:	60a2                	ld	ra,8(sp)
    80003fce:	6402                	ld	s0,0(sp)
    80003fd0:	0141                	addi	sp,sp,16
    80003fd2:	8082                	ret

0000000080003fd4 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003fd4:	1101                	addi	sp,sp,-32
    80003fd6:	ec06                	sd	ra,24(sp)
    80003fd8:	e822                	sd	s0,16(sp)
    80003fda:	e426                	sd	s1,8(sp)
    80003fdc:	e04a                	sd	s2,0(sp)
    80003fde:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003fe0:	00021917          	auipc	s2,0x21
    80003fe4:	ea890913          	addi	s2,s2,-344 # 80024e88 <log>
    80003fe8:	01892583          	lw	a1,24(s2)
    80003fec:	02492503          	lw	a0,36(s2)
    80003ff0:	ff9fe0ef          	jal	80002fe8 <bread>
    80003ff4:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003ff6:	02c92603          	lw	a2,44(s2)
    80003ffa:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003ffc:	00c05f63          	blez	a2,8000401a <write_head+0x46>
    80004000:	00021717          	auipc	a4,0x21
    80004004:	eb870713          	addi	a4,a4,-328 # 80024eb8 <log+0x30>
    80004008:	87aa                	mv	a5,a0
    8000400a:	060a                	slli	a2,a2,0x2
    8000400c:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    8000400e:	4314                	lw	a3,0(a4)
    80004010:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80004012:	0711                	addi	a4,a4,4
    80004014:	0791                	addi	a5,a5,4
    80004016:	fec79ce3          	bne	a5,a2,8000400e <write_head+0x3a>
  }
  bwrite(buf);
    8000401a:	8526                	mv	a0,s1
    8000401c:	8a2ff0ef          	jal	800030be <bwrite>
  brelse(buf);
    80004020:	8526                	mv	a0,s1
    80004022:	8ceff0ef          	jal	800030f0 <brelse>
}
    80004026:	60e2                	ld	ra,24(sp)
    80004028:	6442                	ld	s0,16(sp)
    8000402a:	64a2                	ld	s1,8(sp)
    8000402c:	6902                	ld	s2,0(sp)
    8000402e:	6105                	addi	sp,sp,32
    80004030:	8082                	ret

0000000080004032 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004032:	00021797          	auipc	a5,0x21
    80004036:	e827a783          	lw	a5,-382(a5) # 80024eb4 <log+0x2c>
    8000403a:	0cf05163          	blez	a5,800040fc <install_trans+0xca>
{
    8000403e:	715d                	addi	sp,sp,-80
    80004040:	e486                	sd	ra,72(sp)
    80004042:	e0a2                	sd	s0,64(sp)
    80004044:	fc26                	sd	s1,56(sp)
    80004046:	f84a                	sd	s2,48(sp)
    80004048:	f44e                	sd	s3,40(sp)
    8000404a:	f052                	sd	s4,32(sp)
    8000404c:	ec56                	sd	s5,24(sp)
    8000404e:	e85a                	sd	s6,16(sp)
    80004050:	e45e                	sd	s7,8(sp)
    80004052:	e062                	sd	s8,0(sp)
    80004054:	0880                	addi	s0,sp,80
    80004056:	8b2a                	mv	s6,a0
    80004058:	00021a97          	auipc	s5,0x21
    8000405c:	e60a8a93          	addi	s5,s5,-416 # 80024eb8 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004060:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004062:	00004c17          	auipc	s8,0x4
    80004066:	49ec0c13          	addi	s8,s8,1182 # 80008500 <etext+0x500>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    8000406a:	00021a17          	auipc	s4,0x21
    8000406e:	e1ea0a13          	addi	s4,s4,-482 # 80024e88 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80004072:	40000b93          	li	s7,1024
    80004076:	a025                	j	8000409e <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004078:	000aa603          	lw	a2,0(s5)
    8000407c:	85ce                	mv	a1,s3
    8000407e:	8562                	mv	a0,s8
    80004080:	cacfc0ef          	jal	8000052c <printk>
    80004084:	a839                	j	800040a2 <install_trans+0x70>
    brelse(lbuf);
    80004086:	854a                	mv	a0,s2
    80004088:	868ff0ef          	jal	800030f0 <brelse>
    brelse(dbuf);
    8000408c:	8526                	mv	a0,s1
    8000408e:	862ff0ef          	jal	800030f0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004092:	2985                	addiw	s3,s3,1
    80004094:	0a91                	addi	s5,s5,4
    80004096:	02ca2783          	lw	a5,44(s4)
    8000409a:	04f9d563          	bge	s3,a5,800040e4 <install_trans+0xb2>
    if (recovering) {
    8000409e:	fc0b1de3          	bnez	s6,80004078 <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    800040a2:	018a2583          	lw	a1,24(s4)
    800040a6:	013585bb          	addw	a1,a1,s3
    800040aa:	2585                	addiw	a1,a1,1
    800040ac:	024a2503          	lw	a0,36(s4)
    800040b0:	f39fe0ef          	jal	80002fe8 <bread>
    800040b4:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    800040b6:	000aa583          	lw	a1,0(s5)
    800040ba:	024a2503          	lw	a0,36(s4)
    800040be:	f2bfe0ef          	jal	80002fe8 <bread>
    800040c2:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    800040c4:	865e                	mv	a2,s7
    800040c6:	05890593          	addi	a1,s2,88
    800040ca:	05850513          	addi	a0,a0,88
    800040ce:	c9dfc0ef          	jal	80000d6a <memmove>
    bwrite(dbuf);                           // write dst to disk
    800040d2:	8526                	mv	a0,s1
    800040d4:	febfe0ef          	jal	800030be <bwrite>
    if (recovering == 0)
    800040d8:	fa0b17e3          	bnez	s6,80004086 <install_trans+0x54>
      bunpin(dbuf);
    800040dc:	8526                	mv	a0,s1
    800040de:	8caff0ef          	jal	800031a8 <bunpin>
    800040e2:	b755                	j	80004086 <install_trans+0x54>
}
    800040e4:	60a6                	ld	ra,72(sp)
    800040e6:	6406                	ld	s0,64(sp)
    800040e8:	74e2                	ld	s1,56(sp)
    800040ea:	7942                	ld	s2,48(sp)
    800040ec:	79a2                	ld	s3,40(sp)
    800040ee:	7a02                	ld	s4,32(sp)
    800040f0:	6ae2                	ld	s5,24(sp)
    800040f2:	6b42                	ld	s6,16(sp)
    800040f4:	6ba2                	ld	s7,8(sp)
    800040f6:	6c02                	ld	s8,0(sp)
    800040f8:	6161                	addi	sp,sp,80
    800040fa:	8082                	ret
    800040fc:	8082                	ret

00000000800040fe <initlog>:
{
    800040fe:	7179                	addi	sp,sp,-48
    80004100:	f406                	sd	ra,40(sp)
    80004102:	f022                	sd	s0,32(sp)
    80004104:	ec26                	sd	s1,24(sp)
    80004106:	e84a                	sd	s2,16(sp)
    80004108:	e44e                	sd	s3,8(sp)
    8000410a:	1800                	addi	s0,sp,48
    8000410c:	84aa                	mv	s1,a0
    8000410e:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80004110:	00021917          	auipc	s2,0x21
    80004114:	d7890913          	addi	s2,s2,-648 # 80024e88 <log>
    80004118:	00004597          	auipc	a1,0x4
    8000411c:	40858593          	addi	a1,a1,1032 # 80008520 <etext+0x520>
    80004120:	854a                	mv	a0,s2
    80004122:	aa9fc0ef          	jal	80000bca <initlock>
  log.start = sb->logstart;
    80004126:	0149a583          	lw	a1,20(s3)
    8000412a:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    8000412e:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80004132:	8526                	mv	a0,s1
    80004134:	eb5fe0ef          	jal	80002fe8 <bread>
  log.lh.n = lh->n;
    80004138:	4d30                	lw	a2,88(a0)
    8000413a:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    8000413e:	00c05f63          	blez	a2,8000415c <initlog+0x5e>
    80004142:	87aa                	mv	a5,a0
    80004144:	00021717          	auipc	a4,0x21
    80004148:	d7470713          	addi	a4,a4,-652 # 80024eb8 <log+0x30>
    8000414c:	060a                	slli	a2,a2,0x2
    8000414e:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004150:	4ff4                	lw	a3,92(a5)
    80004152:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80004154:	0791                	addi	a5,a5,4
    80004156:	0711                	addi	a4,a4,4
    80004158:	fec79ce3          	bne	a5,a2,80004150 <initlog+0x52>
  brelse(buf);
    8000415c:	f95fe0ef          	jal	800030f0 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80004160:	4505                	li	a0,1
    80004162:	ed1ff0ef          	jal	80004032 <install_trans>
  log.lh.n = 0;
    80004166:	00021797          	auipc	a5,0x21
    8000416a:	d407a723          	sw	zero,-690(a5) # 80024eb4 <log+0x2c>
  write_head(); // clear the log
    8000416e:	e67ff0ef          	jal	80003fd4 <write_head>
}
    80004172:	70a2                	ld	ra,40(sp)
    80004174:	7402                	ld	s0,32(sp)
    80004176:	64e2                	ld	s1,24(sp)
    80004178:	6942                	ld	s2,16(sp)
    8000417a:	69a2                	ld	s3,8(sp)
    8000417c:	6145                	addi	sp,sp,48
    8000417e:	8082                	ret

0000000080004180 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80004180:	1101                	addi	sp,sp,-32
    80004182:	ec06                	sd	ra,24(sp)
    80004184:	e822                	sd	s0,16(sp)
    80004186:	e426                	sd	s1,8(sp)
    80004188:	e04a                	sd	s2,0(sp)
    8000418a:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    8000418c:	00021517          	auipc	a0,0x21
    80004190:	cfc50513          	addi	a0,a0,-772 # 80024e88 <log>
    80004194:	ab7fc0ef          	jal	80000c4a <acquire>
  while (1) {
    if (log.committing) {
    80004198:	00021497          	auipc	s1,0x21
    8000419c:	cf048493          	addi	s1,s1,-784 # 80024e88 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    800041a0:	4979                	li	s2,30
    800041a2:	a821                	j	800041ba <begin_op+0x3a>
      sleep_prepare(&log);
    800041a4:	8526                	mv	a0,s1
    800041a6:	e4ffd0ef          	jal	80001ff4 <sleep_prepare>
      release(&log.lock);
    800041aa:	8526                	mv	a0,s1
    800041ac:	b27fc0ef          	jal	80000cd2 <release>
      sleep();
    800041b0:	e81fd0ef          	jal	80002030 <sleep>
      acquire(&log.lock);
    800041b4:	8526                	mv	a0,s1
    800041b6:	a95fc0ef          	jal	80000c4a <acquire>
    if (log.committing) {
    800041ba:	509c                	lw	a5,32(s1)
    800041bc:	f7e5                	bnez	a5,800041a4 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    800041be:	4cd8                	lw	a4,28(s1)
    800041c0:	2705                	addiw	a4,a4,1
    800041c2:	0027179b          	slliw	a5,a4,0x2
    800041c6:	9fb9                	addw	a5,a5,a4
    800041c8:	0017979b          	slliw	a5,a5,0x1
    800041cc:	54d4                	lw	a3,44(s1)
    800041ce:	9fb5                	addw	a5,a5,a3
    800041d0:	00f95e63          	bge	s2,a5,800041ec <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    800041d4:	8526                	mv	a0,s1
    800041d6:	e1ffd0ef          	jal	80001ff4 <sleep_prepare>
      release(&log.lock);
    800041da:	8526                	mv	a0,s1
    800041dc:	af7fc0ef          	jal	80000cd2 <release>
      sleep();
    800041e0:	e51fd0ef          	jal	80002030 <sleep>
      acquire(&log.lock);
    800041e4:	8526                	mv	a0,s1
    800041e6:	a65fc0ef          	jal	80000c4a <acquire>
    800041ea:	bfc1                	j	800041ba <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    800041ec:	00021797          	auipc	a5,0x21
    800041f0:	cae7ac23          	sw	a4,-840(a5) # 80024ea4 <log+0x1c>
      release(&log.lock);
    800041f4:	00021517          	auipc	a0,0x21
    800041f8:	c9450513          	addi	a0,a0,-876 # 80024e88 <log>
    800041fc:	ad7fc0ef          	jal	80000cd2 <release>
      break;
    }
  }
}
    80004200:	60e2                	ld	ra,24(sp)
    80004202:	6442                	ld	s0,16(sp)
    80004204:	64a2                	ld	s1,8(sp)
    80004206:	6902                	ld	s2,0(sp)
    80004208:	6105                	addi	sp,sp,32
    8000420a:	8082                	ret

000000008000420c <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    8000420c:	7139                	addi	sp,sp,-64
    8000420e:	fc06                	sd	ra,56(sp)
    80004210:	f822                	sd	s0,48(sp)
    80004212:	f426                	sd	s1,40(sp)
    80004214:	f04a                	sd	s2,32(sp)
    80004216:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80004218:	00021497          	auipc	s1,0x21
    8000421c:	c7048493          	addi	s1,s1,-912 # 80024e88 <log>
    80004220:	8526                	mv	a0,s1
    80004222:	a29fc0ef          	jal	80000c4a <acquire>
  log.outstanding -= 1;
    80004226:	4cdc                	lw	a5,28(s1)
    80004228:	37fd                	addiw	a5,a5,-1
    8000422a:	893e                	mv	s2,a5
    8000422c:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    8000422e:	509c                	lw	a5,32(s1)
    80004230:	e3b1                	bnez	a5,80004274 <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    80004232:	04091a63          	bnez	s2,80004286 <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    80004236:	00021497          	auipc	s1,0x21
    8000423a:	c5248493          	addi	s1,s1,-942 # 80024e88 <log>
    8000423e:	4785                	li	a5,1
    80004240:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004242:	8526                	mv	a0,s1
    80004244:	a8ffc0ef          	jal	80000cd2 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80004248:	54dc                	lw	a5,44(s1)
    8000424a:	06f04063          	bgtz	a5,800042aa <end_op+0x9e>
    acquire(&log.lock);
    8000424e:	00021497          	auipc	s1,0x21
    80004252:	c3a48493          	addi	s1,s1,-966 # 80024e88 <log>
    80004256:	8526                	mv	a0,s1
    80004258:	9f3fc0ef          	jal	80000c4a <acquire>
    log.committing = 0;
    8000425c:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    80004260:	549c                	lw	a5,40(s1)
    80004262:	2785                	addiw	a5,a5,1
    80004264:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    80004266:	8526                	mv	a0,s1
    80004268:	df9fd0ef          	jal	80002060 <wakeup>
    release(&log.lock);
    8000426c:	8526                	mv	a0,s1
    8000426e:	a65fc0ef          	jal	80000cd2 <release>
}
    80004272:	a035                	j	8000429e <end_op+0x92>
    80004274:	ec4e                	sd	s3,24(sp)
    80004276:	e852                	sd	s4,16(sp)
    80004278:	e456                	sd	s5,8(sp)
    panic("log.committing");
    8000427a:	00004517          	auipc	a0,0x4
    8000427e:	2ae50513          	addi	a0,a0,686 # 80008528 <etext+0x528>
    80004282:	dd4fc0ef          	jal	80000856 <panic>
    wakeup(&log);
    80004286:	00021517          	auipc	a0,0x21
    8000428a:	c0250513          	addi	a0,a0,-1022 # 80024e88 <log>
    8000428e:	dd3fd0ef          	jal	80002060 <wakeup>
  release(&log.lock);
    80004292:	00021517          	auipc	a0,0x21
    80004296:	bf650513          	addi	a0,a0,-1034 # 80024e88 <log>
    8000429a:	a39fc0ef          	jal	80000cd2 <release>
}
    8000429e:	70e2                	ld	ra,56(sp)
    800042a0:	7442                	ld	s0,48(sp)
    800042a2:	74a2                	ld	s1,40(sp)
    800042a4:	7902                	ld	s2,32(sp)
    800042a6:	6121                	addi	sp,sp,64
    800042a8:	8082                	ret
    800042aa:	ec4e                	sd	s3,24(sp)
    800042ac:	e852                	sd	s4,16(sp)
    800042ae:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    800042b0:	00021a97          	auipc	s5,0x21
    800042b4:	c08a8a93          	addi	s5,s5,-1016 # 80024eb8 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    800042b8:	00021a17          	auipc	s4,0x21
    800042bc:	bd0a0a13          	addi	s4,s4,-1072 # 80024e88 <log>
    800042c0:	018a2583          	lw	a1,24(s4)
    800042c4:	012585bb          	addw	a1,a1,s2
    800042c8:	2585                	addiw	a1,a1,1
    800042ca:	024a2503          	lw	a0,36(s4)
    800042ce:	d1bfe0ef          	jal	80002fe8 <bread>
    800042d2:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800042d4:	000aa583          	lw	a1,0(s5)
    800042d8:	024a2503          	lw	a0,36(s4)
    800042dc:	d0dfe0ef          	jal	80002fe8 <bread>
    800042e0:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800042e2:	40000613          	li	a2,1024
    800042e6:	05850593          	addi	a1,a0,88
    800042ea:	05848513          	addi	a0,s1,88
    800042ee:	a7dfc0ef          	jal	80000d6a <memmove>
    bwrite(to); // write the log
    800042f2:	8526                	mv	a0,s1
    800042f4:	dcbfe0ef          	jal	800030be <bwrite>
    brelse(from);
    800042f8:	854e                	mv	a0,s3
    800042fa:	df7fe0ef          	jal	800030f0 <brelse>
    brelse(to);
    800042fe:	8526                	mv	a0,s1
    80004300:	df1fe0ef          	jal	800030f0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004304:	2905                	addiw	s2,s2,1
    80004306:	0a91                	addi	s5,s5,4
    80004308:	02ca2783          	lw	a5,44(s4)
    8000430c:	faf94ae3          	blt	s2,a5,800042c0 <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    80004310:	cc5ff0ef          	jal	80003fd4 <write_head>
    install_trans(0); // Now install writes to home locations
    80004314:	4501                	li	a0,0
    80004316:	d1dff0ef          	jal	80004032 <install_trans>
    log.lh.n = 0;
    8000431a:	00021797          	auipc	a5,0x21
    8000431e:	b807ad23          	sw	zero,-1126(a5) # 80024eb4 <log+0x2c>
    write_head(); // Erase the transaction from the log
    80004322:	cb3ff0ef          	jal	80003fd4 <write_head>
    80004326:	69e2                	ld	s3,24(sp)
    80004328:	6a42                	ld	s4,16(sp)
    8000432a:	6aa2                	ld	s5,8(sp)
    8000432c:	b70d                	j	8000424e <end_op+0x42>

000000008000432e <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    8000432e:	1101                	addi	sp,sp,-32
    80004330:	ec06                	sd	ra,24(sp)
    80004332:	e822                	sd	s0,16(sp)
    80004334:	e426                	sd	s1,8(sp)
    80004336:	1000                	addi	s0,sp,32
    80004338:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    8000433a:	00021517          	auipc	a0,0x21
    8000433e:	b4e50513          	addi	a0,a0,-1202 # 80024e88 <log>
    80004342:	909fc0ef          	jal	80000c4a <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80004346:	00021617          	auipc	a2,0x21
    8000434a:	b6e62603          	lw	a2,-1170(a2) # 80024eb4 <log+0x2c>
    8000434e:	47f5                	li	a5,29
    80004350:	04c7cd63          	blt	a5,a2,800043aa <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004354:	00021797          	auipc	a5,0x21
    80004358:	b507a783          	lw	a5,-1200(a5) # 80024ea4 <log+0x1c>
    8000435c:	04f05d63          	blez	a5,800043b6 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004360:	4781                	li	a5,0
    80004362:	06c05063          	blez	a2,800043c2 <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    80004366:	44cc                	lw	a1,12(s1)
    80004368:	00021717          	auipc	a4,0x21
    8000436c:	b5070713          	addi	a4,a4,-1200 # 80024eb8 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80004370:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    80004372:	4314                	lw	a3,0(a4)
    80004374:	04b68763          	beq	a3,a1,800043c2 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    80004378:	2785                	addiw	a5,a5,1
    8000437a:	0711                	addi	a4,a4,4
    8000437c:	fef61be3          	bne	a2,a5,80004372 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004380:	060a                	slli	a2,a2,0x2
    80004382:	02060613          	addi	a2,a2,32
    80004386:	00021797          	auipc	a5,0x21
    8000438a:	b0278793          	addi	a5,a5,-1278 # 80024e88 <log>
    8000438e:	97b2                	add	a5,a5,a2
    80004390:	44d8                	lw	a4,12(s1)
    80004392:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80004394:	8526                	mv	a0,s1
    80004396:	ddffe0ef          	jal	80003174 <bpin>
    log.lh.n++;
    8000439a:	00021717          	auipc	a4,0x21
    8000439e:	aee70713          	addi	a4,a4,-1298 # 80024e88 <log>
    800043a2:	575c                	lw	a5,44(a4)
    800043a4:	2785                	addiw	a5,a5,1
    800043a6:	d75c                	sw	a5,44(a4)
    800043a8:	a815                	j	800043dc <log_write+0xae>
    panic("too big a transaction");
    800043aa:	00004517          	auipc	a0,0x4
    800043ae:	18e50513          	addi	a0,a0,398 # 80008538 <etext+0x538>
    800043b2:	ca4fc0ef          	jal	80000856 <panic>
    panic("log_write outside of trans");
    800043b6:	00004517          	auipc	a0,0x4
    800043ba:	19a50513          	addi	a0,a0,410 # 80008550 <etext+0x550>
    800043be:	c98fc0ef          	jal	80000856 <panic>
  log.lh.block[i] = b->blockno;
    800043c2:	00279693          	slli	a3,a5,0x2
    800043c6:	02068693          	addi	a3,a3,32
    800043ca:	00021717          	auipc	a4,0x21
    800043ce:	abe70713          	addi	a4,a4,-1346 # 80024e88 <log>
    800043d2:	9736                	add	a4,a4,a3
    800043d4:	44d4                	lw	a3,12(s1)
    800043d6:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    800043d8:	faf60ee3          	beq	a2,a5,80004394 <log_write+0x66>
  }
  release(&log.lock);
    800043dc:	00021517          	auipc	a0,0x21
    800043e0:	aac50513          	addi	a0,a0,-1364 # 80024e88 <log>
    800043e4:	8effc0ef          	jal	80000cd2 <release>
}
    800043e8:	60e2                	ld	ra,24(sp)
    800043ea:	6442                	ld	s0,16(sp)
    800043ec:	64a2                	ld	s1,8(sp)
    800043ee:	6105                	addi	sp,sp,32
    800043f0:	8082                	ret

00000000800043f2 <sys_sync>:

uint64
sys_sync(void)
{
    800043f2:	1101                	addi	sp,sp,-32
    800043f4:	ec06                	sd	ra,24(sp)
    800043f6:	e822                	sd	s0,16(sp)
    800043f8:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800043fa:	00021517          	auipc	a0,0x21
    800043fe:	a8e50513          	addi	a0,a0,-1394 # 80024e88 <log>
    80004402:	849fc0ef          	jal	80000c4a <acquire>
  if (log.committing || log.outstanding > 0) {
    80004406:	00021797          	auipc	a5,0x21
    8000440a:	aa27a783          	lw	a5,-1374(a5) # 80024ea8 <log+0x20>
    8000440e:	e799                	bnez	a5,8000441c <sys_sync+0x2a>
    80004410:	00021797          	auipc	a5,0x21
    80004414:	a947a783          	lw	a5,-1388(a5) # 80024ea4 <log+0x1c>
    80004418:	02f05c63          	blez	a5,80004450 <sys_sync+0x5e>
    8000441c:	e426                	sd	s1,8(sp)
    8000441e:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80004420:	00021917          	auipc	s2,0x21
    80004424:	a9092903          	lw	s2,-1392(s2) # 80024eb0 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    80004428:	00021497          	auipc	s1,0x21
    8000442c:	a6048493          	addi	s1,s1,-1440 # 80024e88 <log>
    80004430:	8526                	mv	a0,s1
    80004432:	bc3fd0ef          	jal	80001ff4 <sleep_prepare>
      release(&log.lock);
    80004436:	8526                	mv	a0,s1
    80004438:	89bfc0ef          	jal	80000cd2 <release>
      sleep();
    8000443c:	bf5fd0ef          	jal	80002030 <sleep>
      acquire(&log.lock);
    80004440:	8526                	mv	a0,s1
    80004442:	809fc0ef          	jal	80000c4a <acquire>
    while (log.ncommit < n) {
    80004446:	549c                	lw	a5,40(s1)
    80004448:	fef954e3          	bge	s2,a5,80004430 <sys_sync+0x3e>
    8000444c:	64a2                	ld	s1,8(sp)
    8000444e:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    80004450:	00021517          	auipc	a0,0x21
    80004454:	a3850513          	addi	a0,a0,-1480 # 80024e88 <log>
    80004458:	87bfc0ef          	jal	80000cd2 <release>
  return 0;
}
    8000445c:	4501                	li	a0,0
    8000445e:	60e2                	ld	ra,24(sp)
    80004460:	6442                	ld	s0,16(sp)
    80004462:	6105                	addi	sp,sp,32
    80004464:	8082                	ret

0000000080004466 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004466:	1101                	addi	sp,sp,-32
    80004468:	ec06                	sd	ra,24(sp)
    8000446a:	e822                	sd	s0,16(sp)
    8000446c:	e426                	sd	s1,8(sp)
    8000446e:	e04a                	sd	s2,0(sp)
    80004470:	1000                	addi	s0,sp,32
    80004472:	84aa                	mv	s1,a0
    80004474:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004476:	00004597          	auipc	a1,0x4
    8000447a:	0fa58593          	addi	a1,a1,250 # 80008570 <etext+0x570>
    8000447e:	0521                	addi	a0,a0,8
    80004480:	f4afc0ef          	jal	80000bca <initlock>
  lk->name = name;
    80004484:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004488:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000448c:	0204a423          	sw	zero,40(s1)
}
    80004490:	60e2                	ld	ra,24(sp)
    80004492:	6442                	ld	s0,16(sp)
    80004494:	64a2                	ld	s1,8(sp)
    80004496:	6902                	ld	s2,0(sp)
    80004498:	6105                	addi	sp,sp,32
    8000449a:	8082                	ret

000000008000449c <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    8000449c:	1101                	addi	sp,sp,-32
    8000449e:	ec06                	sd	ra,24(sp)
    800044a0:	e822                	sd	s0,16(sp)
    800044a2:	e426                	sd	s1,8(sp)
    800044a4:	e04a                	sd	s2,0(sp)
    800044a6:	1000                	addi	s0,sp,32
    800044a8:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800044aa:	00850913          	addi	s2,a0,8
    800044ae:	854a                	mv	a0,s2
    800044b0:	f9afc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    800044b4:	409c                	lw	a5,0(s1)
    800044b6:	cf91                	beqz	a5,800044d2 <acquiresleep+0x36>
    sleep_prepare(lk);
    800044b8:	8526                	mv	a0,s1
    800044ba:	b3bfd0ef          	jal	80001ff4 <sleep_prepare>
    release(&lk->lk);
    800044be:	854a                	mv	a0,s2
    800044c0:	813fc0ef          	jal	80000cd2 <release>
    sleep();
    800044c4:	b6dfd0ef          	jal	80002030 <sleep>
    acquire(&lk->lk);
    800044c8:	854a                	mv	a0,s2
    800044ca:	f80fc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    800044ce:	409c                	lw	a5,0(s1)
    800044d0:	f7e5                	bnez	a5,800044b8 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    800044d2:	4785                	li	a5,1
    800044d4:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800044d6:	ca8fd0ef          	jal	8000197e <myproc>
    800044da:	595c                	lw	a5,52(a0)
    800044dc:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800044de:	854a                	mv	a0,s2
    800044e0:	ff2fc0ef          	jal	80000cd2 <release>
}
    800044e4:	60e2                	ld	ra,24(sp)
    800044e6:	6442                	ld	s0,16(sp)
    800044e8:	64a2                	ld	s1,8(sp)
    800044ea:	6902                	ld	s2,0(sp)
    800044ec:	6105                	addi	sp,sp,32
    800044ee:	8082                	ret

00000000800044f0 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800044f0:	1101                	addi	sp,sp,-32
    800044f2:	ec06                	sd	ra,24(sp)
    800044f4:	e822                	sd	s0,16(sp)
    800044f6:	e426                	sd	s1,8(sp)
    800044f8:	e04a                	sd	s2,0(sp)
    800044fa:	1000                	addi	s0,sp,32
    800044fc:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800044fe:	00850913          	addi	s2,a0,8
    80004502:	854a                	mv	a0,s2
    80004504:	f46fc0ef          	jal	80000c4a <acquire>
  lk->locked = 0;
    80004508:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000450c:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004510:	8526                	mv	a0,s1
    80004512:	b4ffd0ef          	jal	80002060 <wakeup>
  release(&lk->lk);
    80004516:	854a                	mv	a0,s2
    80004518:	fbafc0ef          	jal	80000cd2 <release>
}
    8000451c:	60e2                	ld	ra,24(sp)
    8000451e:	6442                	ld	s0,16(sp)
    80004520:	64a2                	ld	s1,8(sp)
    80004522:	6902                	ld	s2,0(sp)
    80004524:	6105                	addi	sp,sp,32
    80004526:	8082                	ret

0000000080004528 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80004528:	7179                	addi	sp,sp,-48
    8000452a:	f406                	sd	ra,40(sp)
    8000452c:	f022                	sd	s0,32(sp)
    8000452e:	ec26                	sd	s1,24(sp)
    80004530:	e84a                	sd	s2,16(sp)
    80004532:	1800                	addi	s0,sp,48
    80004534:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    80004536:	00850913          	addi	s2,a0,8
    8000453a:	854a                	mv	a0,s2
    8000453c:	f0efc0ef          	jal	80000c4a <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004540:	409c                	lw	a5,0(s1)
    80004542:	ef81                	bnez	a5,8000455a <holdingsleep+0x32>
    80004544:	4481                	li	s1,0
  release(&lk->lk);
    80004546:	854a                	mv	a0,s2
    80004548:	f8afc0ef          	jal	80000cd2 <release>
  return r;
}
    8000454c:	8526                	mv	a0,s1
    8000454e:	70a2                	ld	ra,40(sp)
    80004550:	7402                	ld	s0,32(sp)
    80004552:	64e2                	ld	s1,24(sp)
    80004554:	6942                	ld	s2,16(sp)
    80004556:	6145                	addi	sp,sp,48
    80004558:	8082                	ret
    8000455a:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    8000455c:	0284a983          	lw	s3,40(s1)
    80004560:	c1efd0ef          	jal	8000197e <myproc>
    80004564:	5944                	lw	s1,52(a0)
    80004566:	413484b3          	sub	s1,s1,s3
    8000456a:	0014b493          	seqz	s1,s1
    8000456e:	69a2                	ld	s3,8(sp)
    80004570:	bfd9                	j	80004546 <holdingsleep+0x1e>

0000000080004572 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004572:	1141                	addi	sp,sp,-16
    80004574:	e406                	sd	ra,8(sp)
    80004576:	e022                	sd	s0,0(sp)
    80004578:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000457a:	00004597          	auipc	a1,0x4
    8000457e:	00658593          	addi	a1,a1,6 # 80008580 <etext+0x580>
    80004582:	00021517          	auipc	a0,0x21
    80004586:	a4e50513          	addi	a0,a0,-1458 # 80024fd0 <ftable>
    8000458a:	e40fc0ef          	jal	80000bca <initlock>
}
    8000458e:	60a2                	ld	ra,8(sp)
    80004590:	6402                	ld	s0,0(sp)
    80004592:	0141                	addi	sp,sp,16
    80004594:	8082                	ret

0000000080004596 <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    80004596:	1101                	addi	sp,sp,-32
    80004598:	ec06                	sd	ra,24(sp)
    8000459a:	e822                	sd	s0,16(sp)
    8000459c:	e426                	sd	s1,8(sp)
    8000459e:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800045a0:	00021517          	auipc	a0,0x21
    800045a4:	a3050513          	addi	a0,a0,-1488 # 80024fd0 <ftable>
    800045a8:	ea2fc0ef          	jal	80000c4a <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800045ac:	00021497          	auipc	s1,0x21
    800045b0:	a3c48493          	addi	s1,s1,-1476 # 80024fe8 <ftable+0x18>
    800045b4:	00022717          	auipc	a4,0x22
    800045b8:	9d470713          	addi	a4,a4,-1580 # 80025f88 <disk>
    if (f->ref == 0) {
    800045bc:	40dc                	lw	a5,4(s1)
    800045be:	cf89                	beqz	a5,800045d8 <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800045c0:	02848493          	addi	s1,s1,40
    800045c4:	fee49ce3          	bne	s1,a4,800045bc <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800045c8:	00021517          	auipc	a0,0x21
    800045cc:	a0850513          	addi	a0,a0,-1528 # 80024fd0 <ftable>
    800045d0:	f02fc0ef          	jal	80000cd2 <release>
  return 0;
    800045d4:	4481                	li	s1,0
    800045d6:	a809                	j	800045e8 <filealloc+0x52>
      f->ref = 1;
    800045d8:	4785                	li	a5,1
    800045da:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800045dc:	00021517          	auipc	a0,0x21
    800045e0:	9f450513          	addi	a0,a0,-1548 # 80024fd0 <ftable>
    800045e4:	eeefc0ef          	jal	80000cd2 <release>
}
    800045e8:	8526                	mv	a0,s1
    800045ea:	60e2                	ld	ra,24(sp)
    800045ec:	6442                	ld	s0,16(sp)
    800045ee:	64a2                	ld	s1,8(sp)
    800045f0:	6105                	addi	sp,sp,32
    800045f2:	8082                	ret

00000000800045f4 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    800045f4:	1101                	addi	sp,sp,-32
    800045f6:	ec06                	sd	ra,24(sp)
    800045f8:	e822                	sd	s0,16(sp)
    800045fa:	e426                	sd	s1,8(sp)
    800045fc:	1000                	addi	s0,sp,32
    800045fe:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004600:	00021517          	auipc	a0,0x21
    80004604:	9d050513          	addi	a0,a0,-1584 # 80024fd0 <ftable>
    80004608:	e42fc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    8000460c:	40dc                	lw	a5,4(s1)
    8000460e:	02f05063          	blez	a5,8000462e <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80004612:	2785                	addiw	a5,a5,1
    80004614:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004616:	00021517          	auipc	a0,0x21
    8000461a:	9ba50513          	addi	a0,a0,-1606 # 80024fd0 <ftable>
    8000461e:	eb4fc0ef          	jal	80000cd2 <release>
  return f;
}
    80004622:	8526                	mv	a0,s1
    80004624:	60e2                	ld	ra,24(sp)
    80004626:	6442                	ld	s0,16(sp)
    80004628:	64a2                	ld	s1,8(sp)
    8000462a:	6105                	addi	sp,sp,32
    8000462c:	8082                	ret
    panic("filedup");
    8000462e:	00004517          	auipc	a0,0x4
    80004632:	f5a50513          	addi	a0,a0,-166 # 80008588 <etext+0x588>
    80004636:	a20fc0ef          	jal	80000856 <panic>

000000008000463a <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    8000463a:	7139                	addi	sp,sp,-64
    8000463c:	fc06                	sd	ra,56(sp)
    8000463e:	f822                	sd	s0,48(sp)
    80004640:	f426                	sd	s1,40(sp)
    80004642:	0080                	addi	s0,sp,64
    80004644:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004646:	00021517          	auipc	a0,0x21
    8000464a:	98a50513          	addi	a0,a0,-1654 # 80024fd0 <ftable>
    8000464e:	dfcfc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    80004652:	40dc                	lw	a5,4(s1)
    80004654:	04f05a63          	blez	a5,800046a8 <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    80004658:	37fd                	addiw	a5,a5,-1
    8000465a:	c0dc                	sw	a5,4(s1)
    8000465c:	06f04063          	bgtz	a5,800046bc <fileclose+0x82>
    80004660:	f04a                	sd	s2,32(sp)
    80004662:	ec4e                	sd	s3,24(sp)
    80004664:	e852                	sd	s4,16(sp)
    80004666:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004668:	0004a903          	lw	s2,0(s1)
    8000466c:	0094c783          	lbu	a5,9(s1)
    80004670:	89be                	mv	s3,a5
    80004672:	689c                	ld	a5,16(s1)
    80004674:	8a3e                	mv	s4,a5
    80004676:	6c9c                	ld	a5,24(s1)
    80004678:	8abe                	mv	s5,a5
  f->ref = 0;
    8000467a:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000467e:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004682:	00021517          	auipc	a0,0x21
    80004686:	94e50513          	addi	a0,a0,-1714 # 80024fd0 <ftable>
    8000468a:	e48fc0ef          	jal	80000cd2 <release>

  if (ff.type == FD_PIPE) {
    8000468e:	4785                	li	a5,1
    80004690:	04f90163          	beq	s2,a5,800046d2 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    80004694:	ffe9079b          	addiw	a5,s2,-2
    80004698:	4705                	li	a4,1
    8000469a:	04f77563          	bgeu	a4,a5,800046e4 <fileclose+0xaa>
    8000469e:	7902                	ld	s2,32(sp)
    800046a0:	69e2                	ld	s3,24(sp)
    800046a2:	6a42                	ld	s4,16(sp)
    800046a4:	6aa2                	ld	s5,8(sp)
    800046a6:	a00d                	j	800046c8 <fileclose+0x8e>
    800046a8:	f04a                	sd	s2,32(sp)
    800046aa:	ec4e                	sd	s3,24(sp)
    800046ac:	e852                	sd	s4,16(sp)
    800046ae:	e456                	sd	s5,8(sp)
    panic("fileclose");
    800046b0:	00004517          	auipc	a0,0x4
    800046b4:	ee050513          	addi	a0,a0,-288 # 80008590 <etext+0x590>
    800046b8:	99efc0ef          	jal	80000856 <panic>
    release(&ftable.lock);
    800046bc:	00021517          	auipc	a0,0x21
    800046c0:	91450513          	addi	a0,a0,-1772 # 80024fd0 <ftable>
    800046c4:	e0efc0ef          	jal	80000cd2 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800046c8:	70e2                	ld	ra,56(sp)
    800046ca:	7442                	ld	s0,48(sp)
    800046cc:	74a2                	ld	s1,40(sp)
    800046ce:	6121                	addi	sp,sp,64
    800046d0:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800046d2:	85ce                	mv	a1,s3
    800046d4:	8552                	mv	a0,s4
    800046d6:	45c000ef          	jal	80004b32 <pipeclose>
    800046da:	7902                	ld	s2,32(sp)
    800046dc:	69e2                	ld	s3,24(sp)
    800046de:	6a42                	ld	s4,16(sp)
    800046e0:	6aa2                	ld	s5,8(sp)
    800046e2:	b7dd                	j	800046c8 <fileclose+0x8e>
    begin_op();
    800046e4:	a9dff0ef          	jal	80004180 <begin_op>
    iput(ff.ip);
    800046e8:	8556                	mv	a0,s5
    800046ea:	9a0ff0ef          	jal	8000388a <iput>
    end_op();
    800046ee:	b1fff0ef          	jal	8000420c <end_op>
    800046f2:	7902                	ld	s2,32(sp)
    800046f4:	69e2                	ld	s3,24(sp)
    800046f6:	6a42                	ld	s4,16(sp)
    800046f8:	6aa2                	ld	s5,8(sp)
    800046fa:	b7f9                	j	800046c8 <fileclose+0x8e>

00000000800046fc <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800046fc:	715d                	addi	sp,sp,-80
    800046fe:	e486                	sd	ra,72(sp)
    80004700:	e0a2                	sd	s0,64(sp)
    80004702:	fc26                	sd	s1,56(sp)
    80004704:	f052                	sd	s4,32(sp)
    80004706:	0880                	addi	s0,sp,80
    80004708:	84aa                	mv	s1,a0
    8000470a:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    8000470c:	a72fd0ef          	jal	8000197e <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    80004710:	409c                	lw	a5,0(s1)
    80004712:	37f9                	addiw	a5,a5,-2
    80004714:	4705                	li	a4,1
    80004716:	04f76963          	bltu	a4,a5,80004768 <filestat+0x6c>
    8000471a:	f84a                	sd	s2,48(sp)
    8000471c:	f44e                	sd	s3,40(sp)
    8000471e:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    80004720:	fb840993          	addi	s3,s0,-72
    80004724:	4661                	li	a2,24
    80004726:	4581                	li	a1,0
    80004728:	854e                	mv	a0,s3
    8000472a:	de0fc0ef          	jal	80000d0a <memset>
    ilock(f->ip);
    8000472e:	6c88                	ld	a0,24(s1)
    80004730:	f61fe0ef          	jal	80003690 <ilock>
    stati(f->ip, &st);
    80004734:	85ce                	mv	a1,s3
    80004736:	6c88                	ld	a0,24(s1)
    80004738:	b7cff0ef          	jal	80003ab4 <stati>
    iunlock(f->ip);
    8000473c:	6c88                	ld	a0,24(s1)
    8000473e:	810ff0ef          	jal	8000374e <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004742:	4761                	li	a4,24
    80004744:	86ce                	mv	a3,s3
    80004746:	8652                	mv	a2,s4
    80004748:	04893583          	ld	a1,72(s2)
    8000474c:	05093503          	ld	a0,80(s2)
    80004750:	e71fc0ef          	jal	800015c0 <copyout>
    80004754:	41f5551b          	sraiw	a0,a0,0x1f
    80004758:	7942                	ld	s2,48(sp)
    8000475a:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    8000475c:	60a6                	ld	ra,72(sp)
    8000475e:	6406                	ld	s0,64(sp)
    80004760:	74e2                	ld	s1,56(sp)
    80004762:	7a02                	ld	s4,32(sp)
    80004764:	6161                	addi	sp,sp,80
    80004766:	8082                	ret
  return -1;
    80004768:	557d                	li	a0,-1
    8000476a:	bfcd                	j	8000475c <filestat+0x60>

000000008000476c <fileinfo>:

/* MODULE 3: File Descriptor Info */
int
fileinfo(struct file *f, uint64 addr)
{
    8000476c:	7139                	addi	sp,sp,-64
    8000476e:	fc06                	sd	ra,56(sp)
    80004770:	f822                	sd	s0,48(sp)
    80004772:	f426                	sd	s1,40(sp)
    80004774:	f04a                	sd	s2,32(sp)
    80004776:	0080                	addi	s0,sp,64
    80004778:	84aa                	mv	s1,a0
    8000477a:	892e                	mv	s2,a1
  struct proc *p = myproc();
    8000477c:	a02fd0ef          	jal	8000197e <myproc>
  struct fd_info kinfo;

  if (f == 0 || p == 0)
    80004780:	cce9                	beqz	s1,8000485a <fileinfo+0xee>
    80004782:	cd61                	beqz	a0,8000485a <fileinfo+0xee>
    return -1;

  memset(&kinfo, 0, sizeof(kinfo));
    80004784:	02000613          	li	a2,32
    80004788:	4581                	li	a1,0
    8000478a:	fc040513          	addi	a0,s0,-64
    8000478e:	d7cfc0ef          	jal	80000d0a <memset>

  acquire(&ftable.lock);
    80004792:	00021517          	auipc	a0,0x21
    80004796:	83e50513          	addi	a0,a0,-1986 # 80024fd0 <ftable>
    8000479a:	cb0fc0ef          	jal	80000c4a <acquire>
  kinfo.ref = f->ref;
    8000479e:	40dc                	lw	a5,4(s1)
    800047a0:	fcf42223          	sw	a5,-60(s0)
  kinfo.readable = f->readable ? 1 : 0;
    800047a4:	0084c783          	lbu	a5,8(s1)
    800047a8:	00f037b3          	snez	a5,a5
    800047ac:	fcf42423          	sw	a5,-56(s0)
  kinfo.writable = f->writable ? 1 : 0;
    800047b0:	0094c783          	lbu	a5,9(s1)
    800047b4:	00f037b3          	snez	a5,a5
    800047b8:	fcf42623          	sw	a5,-52(s0)

  if (f->type == FD_PIPE) {
    800047bc:	409c                	lw	a5,0(s1)
    800047be:	4705                	li	a4,1
    800047c0:	00e78b63          	beq	a5,a4,800047d6 <fileinfo+0x6a>
    kinfo.offset = 0;
    kinfo.size = 0;
    kinfo.inum = 0;
    kinfo.major = 0;
    kinfo.minor = 0;
  } else if (f->type == FD_INODE) {
    800047c4:	4709                	li	a4,2
    800047c6:	04e78a63          	beq	a5,a4,8000481a <fileinfo+0xae>
    kinfo.offset = f->off;
    if (f->ip) {
      kinfo.size = f->ip->size;
      kinfo.inum = f->ip->inum;
    }
  } else if (f->type == FD_DEVICE) {
    800047ca:	470d                	li	a4,3
    800047cc:	06e78563          	beq	a5,a4,80004836 <fileinfo+0xca>
    if (f->ip) {
      kinfo.inum = f->ip->inum;
      kinfo.minor = f->ip->minor;
    }
  } else {
    kinfo.type = FD_TYPE_NONE;
    800047d0:	fc042023          	sw	zero,-64(s0)
    800047d4:	a829                	j	800047ee <fileinfo+0x82>
    kinfo.type = FD_TYPE_PIPE;
    800047d6:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    800047da:	fc042823          	sw	zero,-48(s0)
    kinfo.size = 0;
    800047de:	fc042a23          	sw	zero,-44(s0)
    kinfo.inum = 0;
    800047e2:	fc042c23          	sw	zero,-40(s0)
    kinfo.major = 0;
    800047e6:	fc041e23          	sh	zero,-36(s0)
    kinfo.minor = 0;
    800047ea:	fc041f23          	sh	zero,-34(s0)
  }
  release(&ftable.lock);
    800047ee:	00020517          	auipc	a0,0x20
    800047f2:	7e250513          	addi	a0,a0,2018 # 80024fd0 <ftable>
    800047f6:	cdcfc0ef          	jal	80000cd2 <release>

  if (either_copyout(1, addr, &kinfo, sizeof(kinfo)) < 0)
    800047fa:	02000693          	li	a3,32
    800047fe:	fc040613          	addi	a2,s0,-64
    80004802:	85ca                	mv	a1,s2
    80004804:	4505                	li	a0,1
    80004806:	b9dfd0ef          	jal	800023a2 <either_copyout>
    8000480a:	41f5551b          	sraiw	a0,a0,0x1f
    return -1;

  return 0;
}
    8000480e:	70e2                	ld	ra,56(sp)
    80004810:	7442                	ld	s0,48(sp)
    80004812:	74a2                	ld	s1,40(sp)
    80004814:	7902                	ld	s2,32(sp)
    80004816:	6121                	addi	sp,sp,64
    80004818:	8082                	ret
    kinfo.type = FD_TYPE_INODE;
    8000481a:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = f->off;
    8000481e:	509c                	lw	a5,32(s1)
    80004820:	fcf42823          	sw	a5,-48(s0)
    if (f->ip) {
    80004824:	6c9c                	ld	a5,24(s1)
    80004826:	d7e1                	beqz	a5,800047ee <fileinfo+0x82>
      kinfo.size = f->ip->size;
    80004828:	47f8                	lw	a4,76(a5)
    8000482a:	fce42a23          	sw	a4,-44(s0)
      kinfo.inum = f->ip->inum;
    8000482e:	43dc                	lw	a5,4(a5)
    80004830:	fcf42c23          	sw	a5,-40(s0)
    80004834:	bf6d                	j	800047ee <fileinfo+0x82>
    kinfo.type = FD_TYPE_DEVICE;
    80004836:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    8000483a:	fc042823          	sw	zero,-48(s0)
    kinfo.major = f->major;
    8000483e:	0244d783          	lhu	a5,36(s1)
    80004842:	fcf41e23          	sh	a5,-36(s0)
    if (f->ip) {
    80004846:	6c9c                	ld	a5,24(s1)
    80004848:	d3dd                	beqz	a5,800047ee <fileinfo+0x82>
      kinfo.inum = f->ip->inum;
    8000484a:	43d8                	lw	a4,4(a5)
    8000484c:	fce42c23          	sw	a4,-40(s0)
      kinfo.minor = f->ip->minor;
    80004850:	0487d783          	lhu	a5,72(a5)
    80004854:	fcf41f23          	sh	a5,-34(s0)
    80004858:	bf59                	j	800047ee <fileinfo+0x82>
    return -1;
    8000485a:	557d                	li	a0,-1
    8000485c:	bf4d                	j	8000480e <fileinfo+0xa2>

000000008000485e <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    8000485e:	7179                	addi	sp,sp,-48
    80004860:	f406                	sd	ra,40(sp)
    80004862:	f022                	sd	s0,32(sp)
    80004864:	e84a                	sd	s2,16(sp)
    80004866:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    80004868:	00854783          	lbu	a5,8(a0)
    8000486c:	c3dd                	beqz	a5,80004912 <fileread+0xb4>
    8000486e:	ec26                	sd	s1,24(sp)
    80004870:	e44e                	sd	s3,8(sp)
    80004872:	84aa                	mv	s1,a0
    80004874:	892e                	mv	s2,a1
    80004876:	89b2                	mv	s3,a2
    80004878:	01f6579b          	srliw	a5,a2,0x1f
    8000487c:	ebc9                	bnez	a5,8000490e <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    8000487e:	411c                	lw	a5,0(a0)
    80004880:	4705                	li	a4,1
    80004882:	04e78363          	beq	a5,a4,800048c8 <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004886:	470d                	li	a4,3
    80004888:	04e78763          	beq	a5,a4,800048d6 <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    8000488c:	4709                	li	a4,2
    8000488e:	06e79a63          	bne	a5,a4,80004902 <fileread+0xa4>
    ilock(f->ip);
    80004892:	6d08                	ld	a0,24(a0)
    80004894:	dfdfe0ef          	jal	80003690 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004898:	874e                	mv	a4,s3
    8000489a:	5094                	lw	a3,32(s1)
    8000489c:	864a                	mv	a2,s2
    8000489e:	4585                	li	a1,1
    800048a0:	6c88                	ld	a0,24(s1)
    800048a2:	a40ff0ef          	jal	80003ae2 <readi>
    800048a6:	892a                	mv	s2,a0
    800048a8:	00a05563          	blez	a0,800048b2 <fileread+0x54>
      f->off += r;
    800048ac:	509c                	lw	a5,32(s1)
    800048ae:	9fa9                	addw	a5,a5,a0
    800048b0:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800048b2:	6c88                	ld	a0,24(s1)
    800048b4:	e9bfe0ef          	jal	8000374e <iunlock>
    800048b8:	64e2                	ld	s1,24(sp)
    800048ba:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    800048bc:	854a                	mv	a0,s2
    800048be:	70a2                	ld	ra,40(sp)
    800048c0:	7402                	ld	s0,32(sp)
    800048c2:	6942                	ld	s2,16(sp)
    800048c4:	6145                	addi	sp,sp,48
    800048c6:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800048c8:	6908                	ld	a0,16(a0)
    800048ca:	3e2000ef          	jal	80004cac <piperead>
    800048ce:	892a                	mv	s2,a0
    800048d0:	64e2                	ld	s1,24(sp)
    800048d2:	69a2                	ld	s3,8(sp)
    800048d4:	b7e5                	j	800048bc <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800048d6:	02451783          	lh	a5,36(a0)
    800048da:	03079693          	slli	a3,a5,0x30
    800048de:	92c1                	srli	a3,a3,0x30
    800048e0:	4725                	li	a4,9
    800048e2:	02d76b63          	bltu	a4,a3,80004918 <fileread+0xba>
    800048e6:	0792                	slli	a5,a5,0x4
    800048e8:	00020717          	auipc	a4,0x20
    800048ec:	64870713          	addi	a4,a4,1608 # 80024f30 <devsw>
    800048f0:	97ba                	add	a5,a5,a4
    800048f2:	639c                	ld	a5,0(a5)
    800048f4:	c79d                	beqz	a5,80004922 <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    800048f6:	4505                	li	a0,1
    800048f8:	9782                	jalr	a5
    800048fa:	892a                	mv	s2,a0
    800048fc:	64e2                	ld	s1,24(sp)
    800048fe:	69a2                	ld	s3,8(sp)
    80004900:	bf75                	j	800048bc <fileread+0x5e>
    panic("fileread");
    80004902:	00004517          	auipc	a0,0x4
    80004906:	c9e50513          	addi	a0,a0,-866 # 800085a0 <etext+0x5a0>
    8000490a:	f4dfb0ef          	jal	80000856 <panic>
    8000490e:	64e2                	ld	s1,24(sp)
    80004910:	69a2                	ld	s3,8(sp)
    return -1;
    80004912:	57fd                	li	a5,-1
    80004914:	893e                	mv	s2,a5
    80004916:	b75d                	j	800048bc <fileread+0x5e>
      return -1;
    80004918:	57fd                	li	a5,-1
    8000491a:	893e                	mv	s2,a5
    8000491c:	64e2                	ld	s1,24(sp)
    8000491e:	69a2                	ld	s3,8(sp)
    80004920:	bf71                	j	800048bc <fileread+0x5e>
    80004922:	57fd                	li	a5,-1
    80004924:	893e                	mv	s2,a5
    80004926:	64e2                	ld	s1,24(sp)
    80004928:	69a2                	ld	s3,8(sp)
    8000492a:	bf49                	j	800048bc <fileread+0x5e>

000000008000492c <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    8000492c:	00954783          	lbu	a5,9(a0)
    80004930:	12078b63          	beqz	a5,80004a66 <filewrite+0x13a>
{
    80004934:	711d                	addi	sp,sp,-96
    80004936:	ec86                	sd	ra,88(sp)
    80004938:	e8a2                	sd	s0,80(sp)
    8000493a:	e0ca                	sd	s2,64(sp)
    8000493c:	f456                	sd	s5,40(sp)
    8000493e:	f05a                	sd	s6,32(sp)
    80004940:	1080                	addi	s0,sp,96
    80004942:	892a                	mv	s2,a0
    80004944:	8b2e                	mv	s6,a1
    80004946:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    80004948:	01f6579b          	srliw	a5,a2,0x1f
    8000494c:	0e079d63          	bnez	a5,80004a46 <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    80004950:	411c                	lw	a5,0(a0)
    80004952:	4705                	li	a4,1
    80004954:	02e78a63          	beq	a5,a4,80004988 <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004958:	470d                	li	a4,3
    8000495a:	02e78b63          	beq	a5,a4,80004990 <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    8000495e:	4709                	li	a4,2
    80004960:	0ce79763          	bne	a5,a4,80004a2e <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    80004964:	0ec05763          	blez	a2,80004a52 <filewrite+0x126>
    80004968:	e4a6                	sd	s1,72(sp)
    8000496a:	fc4e                	sd	s3,56(sp)
    8000496c:	f852                	sd	s4,48(sp)
    8000496e:	ec5e                	sd	s7,24(sp)
    80004970:	e862                	sd	s8,16(sp)
    80004972:	e466                	sd	s9,8(sp)
    int i = 0;
    80004974:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    80004976:	6b85                	lui	s7,0x1
    80004978:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    8000497c:	6785                	lui	a5,0x1
    8000497e:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004982:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004984:	4c05                	li	s8,1
    80004986:	a8ad                	j	80004a00 <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    80004988:	6908                	ld	a0,16(a0)
    8000498a:	206000ef          	jal	80004b90 <pipewrite>
    8000498e:	a849                	j	80004a20 <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004990:	02451783          	lh	a5,36(a0)
    80004994:	03079693          	slli	a3,a5,0x30
    80004998:	92c1                	srli	a3,a3,0x30
    8000499a:	4725                	li	a4,9
    8000499c:	0ad76763          	bltu	a4,a3,80004a4a <filewrite+0x11e>
    800049a0:	0792                	slli	a5,a5,0x4
    800049a2:	00020717          	auipc	a4,0x20
    800049a6:	58e70713          	addi	a4,a4,1422 # 80024f30 <devsw>
    800049aa:	97ba                	add	a5,a5,a4
    800049ac:	679c                	ld	a5,8(a5)
    800049ae:	c3c5                	beqz	a5,80004a4e <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    800049b0:	4505                	li	a0,1
    800049b2:	9782                	jalr	a5
    800049b4:	a0b5                	j	80004a20 <filewrite+0xf4>
      if (n1 > max)
    800049b6:	2981                	sext.w	s3,s3
      begin_op();
    800049b8:	fc8ff0ef          	jal	80004180 <begin_op>
      ilock(f->ip);
    800049bc:	01893503          	ld	a0,24(s2)
    800049c0:	cd1fe0ef          	jal	80003690 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800049c4:	874e                	mv	a4,s3
    800049c6:	02092683          	lw	a3,32(s2)
    800049ca:	016a0633          	add	a2,s4,s6
    800049ce:	85e2                	mv	a1,s8
    800049d0:	01893503          	ld	a0,24(s2)
    800049d4:	a00ff0ef          	jal	80003bd4 <writei>
    800049d8:	84aa                	mv	s1,a0
    800049da:	00a05763          	blez	a0,800049e8 <filewrite+0xbc>
        f->off += r;
    800049de:	02092783          	lw	a5,32(s2)
    800049e2:	9fa9                	addw	a5,a5,a0
    800049e4:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800049e8:	01893503          	ld	a0,24(s2)
    800049ec:	d63fe0ef          	jal	8000374e <iunlock>
      end_op();
    800049f0:	81dff0ef          	jal	8000420c <end_op>

      if (r != n1) {
    800049f4:	00999d63          	bne	s3,s1,80004a0e <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    800049f8:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    800049fc:	015a5963          	bge	s4,s5,80004a0e <filewrite+0xe2>
      int n1 = n - i;
    80004a00:	414a87bb          	subw	a5,s5,s4
    80004a04:	89be                	mv	s3,a5
      if (n1 > max)
    80004a06:	fafbd8e3          	bge	s7,a5,800049b6 <filewrite+0x8a>
    80004a0a:	89e6                	mv	s3,s9
    80004a0c:	b76d                	j	800049b6 <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    80004a0e:	054a9463          	bne	s5,s4,80004a56 <filewrite+0x12a>
    80004a12:	8556                	mv	a0,s5
    80004a14:	64a6                	ld	s1,72(sp)
    80004a16:	79e2                	ld	s3,56(sp)
    80004a18:	7a42                	ld	s4,48(sp)
    80004a1a:	6be2                	ld	s7,24(sp)
    80004a1c:	6c42                	ld	s8,16(sp)
    80004a1e:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004a20:	60e6                	ld	ra,88(sp)
    80004a22:	6446                	ld	s0,80(sp)
    80004a24:	6906                	ld	s2,64(sp)
    80004a26:	7aa2                	ld	s5,40(sp)
    80004a28:	7b02                	ld	s6,32(sp)
    80004a2a:	6125                	addi	sp,sp,96
    80004a2c:	8082                	ret
    80004a2e:	e4a6                	sd	s1,72(sp)
    80004a30:	fc4e                	sd	s3,56(sp)
    80004a32:	f852                	sd	s4,48(sp)
    80004a34:	ec5e                	sd	s7,24(sp)
    80004a36:	e862                	sd	s8,16(sp)
    80004a38:	e466                	sd	s9,8(sp)
    panic("filewrite");
    80004a3a:	00004517          	auipc	a0,0x4
    80004a3e:	b7650513          	addi	a0,a0,-1162 # 800085b0 <etext+0x5b0>
    80004a42:	e15fb0ef          	jal	80000856 <panic>
    return -1;
    80004a46:	557d                	li	a0,-1
    80004a48:	bfe1                	j	80004a20 <filewrite+0xf4>
      return -1;
    80004a4a:	557d                	li	a0,-1
    80004a4c:	bfd1                	j	80004a20 <filewrite+0xf4>
    80004a4e:	557d                	li	a0,-1
    80004a50:	bfc1                	j	80004a20 <filewrite+0xf4>
    ret = (i == n ? n : -1);
    80004a52:	8532                	mv	a0,a2
    80004a54:	b7f1                	j	80004a20 <filewrite+0xf4>
    80004a56:	557d                	li	a0,-1
    80004a58:	64a6                	ld	s1,72(sp)
    80004a5a:	79e2                	ld	s3,56(sp)
    80004a5c:	7a42                	ld	s4,48(sp)
    80004a5e:	6be2                	ld	s7,24(sp)
    80004a60:	6c42                	ld	s8,16(sp)
    80004a62:	6ca2                	ld	s9,8(sp)
    80004a64:	bf75                	j	80004a20 <filewrite+0xf4>
    return -1;
    80004a66:	557d                	li	a0,-1
}
    80004a68:	8082                	ret

0000000080004a6a <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004a6a:	7179                	addi	sp,sp,-48
    80004a6c:	f406                	sd	ra,40(sp)
    80004a6e:	f022                	sd	s0,32(sp)
    80004a70:	ec26                	sd	s1,24(sp)
    80004a72:	e052                	sd	s4,0(sp)
    80004a74:	1800                	addi	s0,sp,48
    80004a76:	84aa                	mv	s1,a0
    80004a78:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004a7a:	0005b023          	sd	zero,0(a1)
    80004a7e:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004a82:	b15ff0ef          	jal	80004596 <filealloc>
    80004a86:	e088                	sd	a0,0(s1)
    80004a88:	c549                	beqz	a0,80004b12 <pipealloc+0xa8>
    80004a8a:	b0dff0ef          	jal	80004596 <filealloc>
    80004a8e:	00aa3023          	sd	a0,0(s4)
    80004a92:	cd25                	beqz	a0,80004b0a <pipealloc+0xa0>
    80004a94:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004a96:	8dafc0ef          	jal	80000b70 <kalloc>
    80004a9a:	892a                	mv	s2,a0
    80004a9c:	c12d                	beqz	a0,80004afe <pipealloc+0x94>
    80004a9e:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004aa0:	4985                	li	s3,1
    80004aa2:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004aa6:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004aaa:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004aae:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004ab2:	00004597          	auipc	a1,0x4
    80004ab6:	b0e58593          	addi	a1,a1,-1266 # 800085c0 <etext+0x5c0>
    80004aba:	910fc0ef          	jal	80000bca <initlock>
  (*f0)->type = FD_PIPE;
    80004abe:	609c                	ld	a5,0(s1)
    80004ac0:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004ac4:	609c                	ld	a5,0(s1)
    80004ac6:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004aca:	609c                	ld	a5,0(s1)
    80004acc:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004ad0:	609c                	ld	a5,0(s1)
    80004ad2:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004ad6:	000a3783          	ld	a5,0(s4)
    80004ada:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004ade:	000a3783          	ld	a5,0(s4)
    80004ae2:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004ae6:	000a3783          	ld	a5,0(s4)
    80004aea:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004aee:	000a3783          	ld	a5,0(s4)
    80004af2:	0127b823          	sd	s2,16(a5)
  return 0;
    80004af6:	4501                	li	a0,0
    80004af8:	6942                	ld	s2,16(sp)
    80004afa:	69a2                	ld	s3,8(sp)
    80004afc:	a01d                	j	80004b22 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    80004afe:	6088                	ld	a0,0(s1)
    80004b00:	c119                	beqz	a0,80004b06 <pipealloc+0x9c>
    80004b02:	6942                	ld	s2,16(sp)
    80004b04:	a029                	j	80004b0e <pipealloc+0xa4>
    80004b06:	6942                	ld	s2,16(sp)
    80004b08:	a029                	j	80004b12 <pipealloc+0xa8>
    80004b0a:	6088                	ld	a0,0(s1)
    80004b0c:	c10d                	beqz	a0,80004b2e <pipealloc+0xc4>
    fileclose(*f0);
    80004b0e:	b2dff0ef          	jal	8000463a <fileclose>
  if (*f1)
    80004b12:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004b16:	557d                	li	a0,-1
  if (*f1)
    80004b18:	c789                	beqz	a5,80004b22 <pipealloc+0xb8>
    fileclose(*f1);
    80004b1a:	853e                	mv	a0,a5
    80004b1c:	b1fff0ef          	jal	8000463a <fileclose>
  return -1;
    80004b20:	557d                	li	a0,-1
}
    80004b22:	70a2                	ld	ra,40(sp)
    80004b24:	7402                	ld	s0,32(sp)
    80004b26:	64e2                	ld	s1,24(sp)
    80004b28:	6a02                	ld	s4,0(sp)
    80004b2a:	6145                	addi	sp,sp,48
    80004b2c:	8082                	ret
  return -1;
    80004b2e:	557d                	li	a0,-1
    80004b30:	bfcd                	j	80004b22 <pipealloc+0xb8>

0000000080004b32 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004b32:	1101                	addi	sp,sp,-32
    80004b34:	ec06                	sd	ra,24(sp)
    80004b36:	e822                	sd	s0,16(sp)
    80004b38:	e426                	sd	s1,8(sp)
    80004b3a:	e04a                	sd	s2,0(sp)
    80004b3c:	1000                	addi	s0,sp,32
    80004b3e:	84aa                	mv	s1,a0
    80004b40:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004b42:	908fc0ef          	jal	80000c4a <acquire>
  if (writable) {
    80004b46:	02090763          	beqz	s2,80004b74 <pipeclose+0x42>
    pi->writeopen = 0;
    80004b4a:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004b4e:	21848513          	addi	a0,s1,536
    80004b52:	d0efd0ef          	jal	80002060 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004b56:	2204a783          	lw	a5,544(s1)
    80004b5a:	e781                	bnez	a5,80004b62 <pipeclose+0x30>
    80004b5c:	2244a783          	lw	a5,548(s1)
    80004b60:	c38d                	beqz	a5,80004b82 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80004b62:	8526                	mv	a0,s1
    80004b64:	96efc0ef          	jal	80000cd2 <release>
}
    80004b68:	60e2                	ld	ra,24(sp)
    80004b6a:	6442                	ld	s0,16(sp)
    80004b6c:	64a2                	ld	s1,8(sp)
    80004b6e:	6902                	ld	s2,0(sp)
    80004b70:	6105                	addi	sp,sp,32
    80004b72:	8082                	ret
    pi->readopen = 0;
    80004b74:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004b78:	21c48513          	addi	a0,s1,540
    80004b7c:	ce4fd0ef          	jal	80002060 <wakeup>
    80004b80:	bfd9                	j	80004b56 <pipeclose+0x24>
    release(&pi->lock);
    80004b82:	8526                	mv	a0,s1
    80004b84:	94efc0ef          	jal	80000cd2 <release>
    kfree((char *)pi);
    80004b88:	8526                	mv	a0,s1
    80004b8a:	efffb0ef          	jal	80000a88 <kfree>
    80004b8e:	bfe9                	j	80004b68 <pipeclose+0x36>

0000000080004b90 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004b90:	7159                	addi	sp,sp,-112
    80004b92:	f486                	sd	ra,104(sp)
    80004b94:	f0a2                	sd	s0,96(sp)
    80004b96:	eca6                	sd	s1,88(sp)
    80004b98:	e8ca                	sd	s2,80(sp)
    80004b9a:	e4ce                	sd	s3,72(sp)
    80004b9c:	e0d2                	sd	s4,64(sp)
    80004b9e:	fc56                	sd	s5,56(sp)
    80004ba0:	1880                	addi	s0,sp,112
    80004ba2:	84aa                	mv	s1,a0
    80004ba4:	8aae                	mv	s5,a1
    80004ba6:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004ba8:	dd7fc0ef          	jal	8000197e <myproc>
    80004bac:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004bae:	8526                	mv	a0,s1
    80004bb0:	89afc0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004bb4:	0f405a63          	blez	s4,80004ca8 <pipewrite+0x118>
    80004bb8:	f85a                	sd	s6,48(sp)
    80004bba:	f45e                	sd	s7,40(sp)
    80004bbc:	f062                	sd	s8,32(sp)
    80004bbe:	ec66                	sd	s9,24(sp)
    80004bc0:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004bc2:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004bc4:	f9f40c13          	addi	s8,s0,-97
    80004bc8:	4b85                	li	s7,1
    80004bca:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004bcc:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80004bd0:	21c48c93          	addi	s9,s1,540
    80004bd4:	a0a1                	j	80004c1c <pipewrite+0x8c>
      release(&pi->lock);
    80004bd6:	8526                	mv	a0,s1
    80004bd8:	8fafc0ef          	jal	80000cd2 <release>
      return -1;
    80004bdc:	597d                	li	s2,-1
    80004bde:	7b42                	ld	s6,48(sp)
    80004be0:	7ba2                	ld	s7,40(sp)
    80004be2:	7c02                	ld	s8,32(sp)
    80004be4:	6ce2                	ld	s9,24(sp)
    80004be6:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004be8:	854a                	mv	a0,s2
    80004bea:	70a6                	ld	ra,104(sp)
    80004bec:	7406                	ld	s0,96(sp)
    80004bee:	64e6                	ld	s1,88(sp)
    80004bf0:	6946                	ld	s2,80(sp)
    80004bf2:	69a6                	ld	s3,72(sp)
    80004bf4:	6a06                	ld	s4,64(sp)
    80004bf6:	7ae2                	ld	s5,56(sp)
    80004bf8:	6165                	addi	sp,sp,112
    80004bfa:	8082                	ret
      wakeup(&pi->nread);
    80004bfc:	856a                	mv	a0,s10
    80004bfe:	c62fd0ef          	jal	80002060 <wakeup>
      sleep_prepare(&pi->nwrite);
    80004c02:	8566                	mv	a0,s9
    80004c04:	bf0fd0ef          	jal	80001ff4 <sleep_prepare>
      release(&pi->lock);
    80004c08:	8526                	mv	a0,s1
    80004c0a:	8c8fc0ef          	jal	80000cd2 <release>
      sleep();
    80004c0e:	c22fd0ef          	jal	80002030 <sleep>
      acquire(&pi->lock);
    80004c12:	8526                	mv	a0,s1
    80004c14:	836fc0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004c18:	07495b63          	bge	s2,s4,80004c8e <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004c1c:	2204a783          	lw	a5,544(s1)
    80004c20:	dbdd                	beqz	a5,80004bd6 <pipewrite+0x46>
    80004c22:	854e                	mv	a0,s3
    80004c24:	e4afd0ef          	jal	8000226e <killed>
    80004c28:	f55d                	bnez	a0,80004bd6 <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004c2a:	2184a783          	lw	a5,536(s1)
    80004c2e:	21c4a703          	lw	a4,540(s1)
    80004c32:	2007879b          	addiw	a5,a5,512
    80004c36:	fcf703e3          	beq	a4,a5,80004bfc <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004c3a:	875e                	mv	a4,s7
    80004c3c:	015906b3          	add	a3,s2,s5
    80004c40:	8662                	mv	a2,s8
    80004c42:	0489b583          	ld	a1,72(s3)
    80004c46:	0509b503          	ld	a0,80(s3)
    80004c4a:	a3dfc0ef          	jal	80001686 <copyin>
    80004c4e:	03650163          	beq	a0,s6,80004c70 <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004c52:	21c4a783          	lw	a5,540(s1)
    80004c56:	0017871b          	addiw	a4,a5,1
    80004c5a:	20e4ae23          	sw	a4,540(s1)
    80004c5e:	1ff7f793          	andi	a5,a5,511
    80004c62:	97a6                	add	a5,a5,s1
    80004c64:	f9f44703          	lbu	a4,-97(s0)
    80004c68:	00e78c23          	sb	a4,24(a5)
      i++;
    80004c6c:	2905                	addiw	s2,s2,1
    80004c6e:	b76d                	j	80004c18 <pipewrite+0x88>
        if (i == 0)
    80004c70:	00090863          	beqz	s2,80004c80 <pipewrite+0xf0>
    80004c74:	7b42                	ld	s6,48(sp)
    80004c76:	7ba2                	ld	s7,40(sp)
    80004c78:	7c02                	ld	s8,32(sp)
    80004c7a:	6ce2                	ld	s9,24(sp)
    80004c7c:	6d42                	ld	s10,16(sp)
    80004c7e:	a829                	j	80004c98 <pipewrite+0x108>
          i = -1;
    80004c80:	892a                	mv	s2,a0
        break;
    80004c82:	7b42                	ld	s6,48(sp)
    80004c84:	7ba2                	ld	s7,40(sp)
    80004c86:	7c02                	ld	s8,32(sp)
    80004c88:	6ce2                	ld	s9,24(sp)
    80004c8a:	6d42                	ld	s10,16(sp)
    80004c8c:	a031                	j	80004c98 <pipewrite+0x108>
    80004c8e:	7b42                	ld	s6,48(sp)
    80004c90:	7ba2                	ld	s7,40(sp)
    80004c92:	7c02                	ld	s8,32(sp)
    80004c94:	6ce2                	ld	s9,24(sp)
    80004c96:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004c98:	21848513          	addi	a0,s1,536
    80004c9c:	bc4fd0ef          	jal	80002060 <wakeup>
  release(&pi->lock);
    80004ca0:	8526                	mv	a0,s1
    80004ca2:	830fc0ef          	jal	80000cd2 <release>
  return i;
    80004ca6:	b789                	j	80004be8 <pipewrite+0x58>
  int i = 0;
    80004ca8:	4901                	li	s2,0
    80004caa:	b7fd                	j	80004c98 <pipewrite+0x108>

0000000080004cac <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004cac:	711d                	addi	sp,sp,-96
    80004cae:	ec86                	sd	ra,88(sp)
    80004cb0:	e8a2                	sd	s0,80(sp)
    80004cb2:	e4a6                	sd	s1,72(sp)
    80004cb4:	e0ca                	sd	s2,64(sp)
    80004cb6:	fc4e                	sd	s3,56(sp)
    80004cb8:	f852                	sd	s4,48(sp)
    80004cba:	f456                	sd	s5,40(sp)
    80004cbc:	1080                	addi	s0,sp,96
    80004cbe:	84aa                	mv	s1,a0
    80004cc0:	89ae                	mv	s3,a1
    80004cc2:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004cc4:	cbbfc0ef          	jal	8000197e <myproc>
    80004cc8:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004cca:	8526                	mv	a0,s1
    80004ccc:	f7ffb0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004cd0:	0d505263          	blez	s5,80004d94 <piperead+0xe8>
    80004cd4:	2184a703          	lw	a4,536(s1)
    80004cd8:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004cdc:	21848a13          	addi	s4,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004ce0:	02f71e63          	bne	a4,a5,80004d1c <piperead+0x70>
    80004ce4:	2244a783          	lw	a5,548(s1)
    80004ce8:	c3b9                	beqz	a5,80004d2e <piperead+0x82>
    if (killed(pr)) {
    80004cea:	854a                	mv	a0,s2
    80004cec:	d82fd0ef          	jal	8000226e <killed>
    80004cf0:	e915                	bnez	a0,80004d24 <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004cf2:	8552                	mv	a0,s4
    80004cf4:	b00fd0ef          	jal	80001ff4 <sleep_prepare>
    release(&pi->lock);
    80004cf8:	8526                	mv	a0,s1
    80004cfa:	fd9fb0ef          	jal	80000cd2 <release>
    sleep();
    80004cfe:	b32fd0ef          	jal	80002030 <sleep>
    acquire(&pi->lock);
    80004d02:	8526                	mv	a0,s1
    80004d04:	f47fb0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004d08:	2184a703          	lw	a4,536(s1)
    80004d0c:	21c4a783          	lw	a5,540(s1)
    80004d10:	fcf70ae3          	beq	a4,a5,80004ce4 <piperead+0x38>
    80004d14:	f05a                	sd	s6,32(sp)
    80004d16:	ec5e                	sd	s7,24(sp)
    80004d18:	e862                	sd	s8,16(sp)
    80004d1a:	a829                	j	80004d34 <piperead+0x88>
    80004d1c:	f05a                	sd	s6,32(sp)
    80004d1e:	ec5e                	sd	s7,24(sp)
    80004d20:	e862                	sd	s8,16(sp)
    80004d22:	a809                	j	80004d34 <piperead+0x88>
      release(&pi->lock);
    80004d24:	8526                	mv	a0,s1
    80004d26:	fadfb0ef          	jal	80000cd2 <release>
      return -1;
    80004d2a:	5a7d                	li	s4,-1
    80004d2c:	a8a5                	j	80004da4 <piperead+0xf8>
    80004d2e:	f05a                	sd	s6,32(sp)
    80004d30:	ec5e                	sd	s7,24(sp)
    80004d32:	e862                	sd	s8,16(sp)
{
    80004d34:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004d36:	faf40c13          	addi	s8,s0,-81
    80004d3a:	4b85                	li	s7,1
    80004d3c:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80004d3e:	2184a783          	lw	a5,536(s1)
    80004d42:	21c4a703          	lw	a4,540(s1)
    80004d46:	06f70e63          	beq	a4,a5,80004dc2 <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    80004d4a:	1ff7f793          	andi	a5,a5,511
    80004d4e:	97a6                	add	a5,a5,s1
    80004d50:	0187c783          	lbu	a5,24(a5)
    80004d54:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004d58:	875e                	mv	a4,s7
    80004d5a:	86e2                	mv	a3,s8
    80004d5c:	864e                	mv	a2,s3
    80004d5e:	04893583          	ld	a1,72(s2)
    80004d62:	05093503          	ld	a0,80(s2)
    80004d66:	85bfc0ef          	jal	800015c0 <copyout>
    80004d6a:	01650f63          	beq	a0,s6,80004d88 <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004d6e:	2184a783          	lw	a5,536(s1)
    80004d72:	2785                	addiw	a5,a5,1
    80004d74:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004d78:	2a05                	addiw	s4,s4,1
    80004d7a:	0985                	addi	s3,s3,1
    80004d7c:	fd4a91e3          	bne	s5,s4,80004d3e <piperead+0x92>
    80004d80:	7b02                	ld	s6,32(sp)
    80004d82:	6be2                	ld	s7,24(sp)
    80004d84:	6c42                	ld	s8,16(sp)
    80004d86:	a801                	j	80004d96 <piperead+0xea>
      if (i == 0)
    80004d88:	020a0863          	beqz	s4,80004db8 <piperead+0x10c>
    80004d8c:	7b02                	ld	s6,32(sp)
    80004d8e:	6be2                	ld	s7,24(sp)
    80004d90:	6c42                	ld	s8,16(sp)
    80004d92:	a011                	j	80004d96 <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004d94:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004d96:	21c48513          	addi	a0,s1,540
    80004d9a:	ac6fd0ef          	jal	80002060 <wakeup>
  release(&pi->lock);
    80004d9e:	8526                	mv	a0,s1
    80004da0:	f33fb0ef          	jal	80000cd2 <release>
  return i;
}
    80004da4:	8552                	mv	a0,s4
    80004da6:	60e6                	ld	ra,88(sp)
    80004da8:	6446                	ld	s0,80(sp)
    80004daa:	64a6                	ld	s1,72(sp)
    80004dac:	6906                	ld	s2,64(sp)
    80004dae:	79e2                	ld	s3,56(sp)
    80004db0:	7a42                	ld	s4,48(sp)
    80004db2:	7aa2                	ld	s5,40(sp)
    80004db4:	6125                	addi	sp,sp,96
    80004db6:	8082                	ret
        i = -1;
    80004db8:	8a2a                	mv	s4,a0
    80004dba:	7b02                	ld	s6,32(sp)
    80004dbc:	6be2                	ld	s7,24(sp)
    80004dbe:	6c42                	ld	s8,16(sp)
    80004dc0:	bfd9                	j	80004d96 <piperead+0xea>
    80004dc2:	7b02                	ld	s6,32(sp)
    80004dc4:	6be2                	ld	s7,24(sp)
    80004dc6:	6c42                	ld	s8,16(sp)
    80004dc8:	b7f9                	j	80004d96 <piperead+0xea>

0000000080004dca <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004dca:	1141                	addi	sp,sp,-16
    80004dcc:	e406                	sd	ra,8(sp)
    80004dce:	e022                	sd	s0,0(sp)
    80004dd0:	0800                	addi	s0,sp,16
    80004dd2:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80004dd4:	0035151b          	slliw	a0,a0,0x3
    80004dd8:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80004dda:	8b89                	andi	a5,a5,2
    80004ddc:	c399                	beqz	a5,80004de2 <flags2perm+0x18>
    perm |= PTE_W;
    80004dde:	00456513          	ori	a0,a0,4
  return perm;
}
    80004de2:	60a2                	ld	ra,8(sp)
    80004de4:	6402                	ld	s0,0(sp)
    80004de6:	0141                	addi	sp,sp,16
    80004de8:	8082                	ret

0000000080004dea <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004dea:	df010113          	addi	sp,sp,-528
    80004dee:	20113423          	sd	ra,520(sp)
    80004df2:	20813023          	sd	s0,512(sp)
    80004df6:	ffa6                	sd	s1,504(sp)
    80004df8:	fbca                	sd	s2,496(sp)
    80004dfa:	0c00                	addi	s0,sp,528
    80004dfc:	892a                	mv	s2,a0
    80004dfe:	e0a43023          	sd	a0,-512(s0)
    80004e02:	e0b43423          	sd	a1,-504(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004e06:	b79fc0ef          	jal	8000197e <myproc>
    80004e0a:	84aa                	mv	s1,a0

  begin_op();
    80004e0c:	b74ff0ef          	jal	80004180 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004e10:	854a                	mv	a0,s2
    80004e12:	990ff0ef          	jal	80003fa2 <namei>
    80004e16:	c125                	beqz	a0,80004e76 <kexec+0x8c>
    80004e18:	f7ce                	sd	s3,488(sp)
    80004e1a:	89aa                	mv	s3,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004e1c:	875fe0ef          	jal	80003690 <ilock>

  // MODULE 5: Enforce execute permission
  if (check_perm(ip, PERM_EXEC) < 0)
    80004e20:	4585                	li	a1,1
    80004e22:	854e                	mv	a0,s3
    80004e24:	96bfe0ef          	jal	8000378e <check_perm>
    80004e28:	02054763          	bltz	a0,80004e56 <kexec+0x6c>
    goto bad;

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004e2c:	04000713          	li	a4,64
    80004e30:	4681                	li	a3,0
    80004e32:	e5040613          	addi	a2,s0,-432
    80004e36:	4581                	li	a1,0
    80004e38:	854e                	mv	a0,s3
    80004e3a:	ca9fe0ef          	jal	80003ae2 <readi>
    80004e3e:	04000793          	li	a5,64
    80004e42:	00f51a63          	bne	a0,a5,80004e56 <kexec+0x6c>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004e46:	e5042703          	lw	a4,-432(s0)
    80004e4a:	464c47b7          	lui	a5,0x464c4
    80004e4e:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004e52:	02f70663          	beq	a4,a5,80004e7e <kexec+0x94>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80004e56:	854e                	mv	a0,s3
    80004e58:	b05fe0ef          	jal	8000395c <iunlockput>
    end_op();
    80004e5c:	bb0ff0ef          	jal	8000420c <end_op>
  }
  return -1;
    80004e60:	557d                	li	a0,-1
    80004e62:	79be                	ld	s3,488(sp)
}
    80004e64:	20813083          	ld	ra,520(sp)
    80004e68:	20013403          	ld	s0,512(sp)
    80004e6c:	74fe                	ld	s1,504(sp)
    80004e6e:	795e                	ld	s2,496(sp)
    80004e70:	21010113          	addi	sp,sp,528
    80004e74:	8082                	ret
    end_op();
    80004e76:	b96ff0ef          	jal	8000420c <end_op>
    return -1;
    80004e7a:	557d                	li	a0,-1
    80004e7c:	b7e5                	j	80004e64 <kexec+0x7a>
    80004e7e:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004e80:	8526                	mv	a0,s1
    80004e82:	c03fc0ef          	jal	80001a84 <proc_pagetable>
    80004e86:	8b2a                	mv	s6,a0
    80004e88:	26050e63          	beqz	a0,80005104 <kexec+0x31a>
    80004e8c:	f3d2                	sd	s4,480(sp)
    80004e8e:	efd6                	sd	s5,472(sp)
    80004e90:	e7de                	sd	s7,456(sp)
    80004e92:	e3e2                	sd	s8,448(sp)
    80004e94:	ff66                	sd	s9,440(sp)
    80004e96:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004e98:	e8845783          	lhu	a5,-376(s0)
    80004e9c:	14078063          	beqz	a5,80004fdc <kexec+0x1f2>
    80004ea0:	f76e                	sd	s11,424(sp)
    80004ea2:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004ea6:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004ea8:	4d01                	li	s10,0
    if (ph.vaddr % PGSIZE != 0)
    80004eaa:	6c85                	lui	s9,0x1
    80004eac:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004eb0:	def43823          	sd	a5,-528(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80004eb4:	6a85                	lui	s5,0x1
    80004eb6:	a8b1                	j	80004f12 <kexec+0x128>
      panic("loadseg: address should exist");
    80004eb8:	00003517          	auipc	a0,0x3
    80004ebc:	71050513          	addi	a0,a0,1808 # 800085c8 <etext+0x5c8>
    80004ec0:	997fb0ef          	jal	80000856 <panic>
    if (sz - i < PGSIZE)
    80004ec4:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80004ec6:	874a                	mv	a4,s2
    80004ec8:	009b86bb          	addw	a3,s7,s1
    80004ecc:	4581                	li	a1,0
    80004ece:	854e                	mv	a0,s3
    80004ed0:	c13fe0ef          	jal	80003ae2 <readi>
    80004ed4:	22a91c63          	bne	s2,a0,8000510c <kexec+0x322>
  for (i = 0; i < sz; i += PGSIZE) {
    80004ed8:	009a84bb          	addw	s1,s5,s1
    80004edc:	0344f263          	bgeu	s1,s4,80004f00 <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80004ee0:	02049593          	slli	a1,s1,0x20
    80004ee4:	9181                	srli	a1,a1,0x20
    80004ee6:	95e2                	add	a1,a1,s8
    80004ee8:	855a                	mv	a0,s6
    80004eea:	95cfc0ef          	jal	80001046 <walkaddr>
    80004eee:	862a                	mv	a2,a0
    if (pa == 0)
    80004ef0:	d561                	beqz	a0,80004eb8 <kexec+0xce>
    if (sz - i < PGSIZE)
    80004ef2:	409a07bb          	subw	a5,s4,s1
    80004ef6:	893e                	mv	s2,a5
    80004ef8:	fcfcf6e3          	bgeu	s9,a5,80004ec4 <kexec+0xda>
    80004efc:	8956                	mv	s2,s5
    80004efe:	b7d9                	j	80004ec4 <kexec+0xda>
    sz = sz1;
    80004f00:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004f04:	2d05                	addiw	s10,s10,1
    80004f06:	038d869b          	addiw	a3,s11,56
    80004f0a:	e8845783          	lhu	a5,-376(s0)
    80004f0e:	06fd5f63          	bge	s10,a5,80004f8c <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004f12:	8db6                	mv	s11,a3
    80004f14:	03800713          	li	a4,56
    80004f18:	e1840613          	addi	a2,s0,-488
    80004f1c:	4581                	li	a1,0
    80004f1e:	854e                	mv	a0,s3
    80004f20:	bc3fe0ef          	jal	80003ae2 <readi>
    80004f24:	03800793          	li	a5,56
    80004f28:	1ef51063          	bne	a0,a5,80005108 <kexec+0x31e>
    if (ph.type != ELF_PROG_LOAD)
    80004f2c:	e1842783          	lw	a5,-488(s0)
    80004f30:	4705                	li	a4,1
    80004f32:	fce799e3          	bne	a5,a4,80004f04 <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    80004f36:	e4043483          	ld	s1,-448(s0)
    80004f3a:	e3843783          	ld	a5,-456(s0)
    80004f3e:	1ef4e563          	bltu	s1,a5,80005128 <kexec+0x33e>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80004f42:	e2843783          	ld	a5,-472(s0)
    80004f46:	94be                	add	s1,s1,a5
    80004f48:	1ef4e363          	bltu	s1,a5,8000512e <kexec+0x344>
    if (ph.vaddr % PGSIZE != 0)
    80004f4c:	df043703          	ld	a4,-528(s0)
    80004f50:	8ff9                	and	a5,a5,a4
    80004f52:	1e079163          	bnez	a5,80005134 <kexec+0x34a>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80004f56:	e1c42503          	lw	a0,-484(s0)
    80004f5a:	e71ff0ef          	jal	80004dca <flags2perm>
    80004f5e:	86aa                	mv	a3,a0
    80004f60:	8626                	mv	a2,s1
    80004f62:	85ca                	mv	a1,s2
    80004f64:	855a                	mv	a0,s6
    80004f66:	bc6fc0ef          	jal	8000132c <uvmalloc>
    80004f6a:	dea43c23          	sd	a0,-520(s0)
    80004f6e:	1c050663          	beqz	a0,8000513a <kexec+0x350>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004f72:	e3842a03          	lw	s4,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004f76:	000a0863          	beqz	s4,80004f86 <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004f7a:	e2843c03          	ld	s8,-472(s0)
    80004f7e:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004f82:	4481                	li	s1,0
    80004f84:	bfb1                	j	80004ee0 <kexec+0xf6>
    sz = sz1;
    80004f86:	df843903          	ld	s2,-520(s0)
    80004f8a:	bfad                	j	80004f04 <kexec+0x11a>
    80004f8c:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004f8e:	854e                	mv	a0,s3
    80004f90:	9cdfe0ef          	jal	8000395c <iunlockput>
  end_op();
    80004f94:	a78ff0ef          	jal	8000420c <end_op>
  p = myproc();
    80004f98:	9e7fc0ef          	jal	8000197e <myproc>
    80004f9c:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004f9e:	04853a83          	ld	s5,72(a0)
  sz = PGROUNDUP(sz);
    80004fa2:	6c05                	lui	s8,0x1
    80004fa4:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    80004fa6:	9c4a                	add	s8,s8,s2
    80004fa8:	77fd                	lui	a5,0xfffff
    80004faa:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80004fae:	4691                	li	a3,4
    80004fb0:	6609                	lui	a2,0x2
    80004fb2:	9662                	add	a2,a2,s8
    80004fb4:	85e2                	mv	a1,s8
    80004fb6:	855a                	mv	a0,s6
    80004fb8:	b74fc0ef          	jal	8000132c <uvmalloc>
    80004fbc:	892a                	mv	s2,a0
    80004fbe:	e10d                	bnez	a0,80004fe0 <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    80004fc0:	85e2                	mv	a1,s8
    80004fc2:	855a                	mv	a0,s6
    80004fc4:	b45fc0ef          	jal	80001b08 <proc_freepagetable>
  return -1;
    80004fc8:	557d                	li	a0,-1
    80004fca:	79be                	ld	s3,488(sp)
    80004fcc:	7a1e                	ld	s4,480(sp)
    80004fce:	6afe                	ld	s5,472(sp)
    80004fd0:	6b5e                	ld	s6,464(sp)
    80004fd2:	6bbe                	ld	s7,456(sp)
    80004fd4:	6c1e                	ld	s8,448(sp)
    80004fd6:	7cfa                	ld	s9,440(sp)
    80004fd8:	7d5a                	ld	s10,432(sp)
    80004fda:	b569                	j	80004e64 <kexec+0x7a>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004fdc:	4901                	li	s2,0
    80004fde:	bf45                	j	80004f8e <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80004fe0:	75f9                	lui	a1,0xffffe
    80004fe2:	95aa                	add	a1,a1,a0
    80004fe4:	855a                	mv	a0,s6
    80004fe6:	d18fc0ef          	jal	800014fe <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004fea:	80090a13          	addi	s4,s2,-2048
    80004fee:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    80004ff2:	e0843783          	ld	a5,-504(s0)
    80004ff6:	6388                	ld	a0,0(a5)
    80004ff8:	c555                	beqz	a0,800050a4 <kexec+0x2ba>
  sp = sz;
    80004ffa:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80004ffc:	4481                	li	s1,0
    ustack[argc] = sp;
    80004ffe:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80005002:	e93fb0ef          	jal	80000e94 <strlen>
    80005006:	0015079b          	addiw	a5,a0,1
    8000500a:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    8000500e:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80005012:	134c6763          	bltu	s8,s4,80005140 <kexec+0x356>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80005016:	e0843d03          	ld	s10,-504(s0)
    8000501a:	000d3c83          	ld	s9,0(s10)
    8000501e:	8566                	mv	a0,s9
    80005020:	e75fb0ef          	jal	80000e94 <strlen>
    80005024:	0015071b          	addiw	a4,a0,1
    80005028:	86e6                	mv	a3,s9
    8000502a:	8662                	mv	a2,s8
    8000502c:	85ca                	mv	a1,s2
    8000502e:	855a                	mv	a0,s6
    80005030:	d90fc0ef          	jal	800015c0 <copyout>
    80005034:	10054863          	bltz	a0,80005144 <kexec+0x35a>
    ustack[argc] = sp;
    80005038:	00349793          	slli	a5,s1,0x3
    8000503c:	97de                	add	a5,a5,s7
    8000503e:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffd7c50>
  for (argc = 0; argv[argc]; argc++) {
    80005042:	0485                	addi	s1,s1,1
    80005044:	008d0793          	addi	a5,s10,8
    80005048:	e0f43423          	sd	a5,-504(s0)
    8000504c:	008d3503          	ld	a0,8(s10)
    80005050:	f94d                	bnez	a0,80005002 <kexec+0x218>
  ustack[argc] = 0;
    80005052:	00349793          	slli	a5,s1,0x3
    80005056:	fa078793          	addi	a5,a5,-96
    8000505a:	ff040713          	addi	a4,s0,-16
    8000505e:	97ba                	add	a5,a5,a4
    80005060:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80005064:	00349713          	slli	a4,s1,0x3
    80005068:	0721                	addi	a4,a4,8
    8000506a:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    8000506e:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    80005072:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    80005074:	f54be6e3          	bltu	s7,s4,80004fc0 <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80005078:	e9040693          	addi	a3,s0,-368
    8000507c:	865e                	mv	a2,s7
    8000507e:	85ca                	mv	a1,s2
    80005080:	855a                	mv	a0,s6
    80005082:	d3efc0ef          	jal	800015c0 <copyout>
    80005086:	f2054de3          	bltz	a0,80004fc0 <kexec+0x1d6>
  p->trapframe->a1 = sp;
    8000508a:	0589b783          	ld	a5,88(s3)
    8000508e:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    80005092:	e0043783          	ld	a5,-512(s0)
    80005096:	0007c703          	lbu	a4,0(a5)
    8000509a:	c30d                	beqz	a4,800050bc <kexec+0x2d2>
    8000509c:	0785                	addi	a5,a5,1
    if (*s == '/')
    8000509e:	02f00693          	li	a3,47
    800050a2:	a801                	j	800050b2 <kexec+0x2c8>
  sp = sz;
    800050a4:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    800050a6:	4481                	li	s1,0
    800050a8:	b76d                	j	80005052 <kexec+0x268>
  for (last = s = path; *s; s++)
    800050aa:	0785                	addi	a5,a5,1
    800050ac:	fff7c703          	lbu	a4,-1(a5)
    800050b0:	c711                	beqz	a4,800050bc <kexec+0x2d2>
    if (*s == '/')
    800050b2:	fed71ce3          	bne	a4,a3,800050aa <kexec+0x2c0>
      last = s + 1;
    800050b6:	e0f43023          	sd	a5,-512(s0)
    800050ba:	bfc5                	j	800050aa <kexec+0x2c0>
  safestrcpy(p->name, last, sizeof(p->name));
    800050bc:	4641                	li	a2,16
    800050be:	e0043583          	ld	a1,-512(s0)
    800050c2:	15898513          	addi	a0,s3,344
    800050c6:	d99fb0ef          	jal	80000e5e <safestrcpy>
  oldpagetable = p->pagetable;
    800050ca:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    800050ce:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    800050d2:	0529b423          	sd	s2,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    800050d6:	0589b783          	ld	a5,88(s3)
    800050da:	e6843703          	ld	a4,-408(s0)
    800050de:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    800050e0:	0589b783          	ld	a5,88(s3)
    800050e4:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    800050e8:	85d6                	mv	a1,s5
    800050ea:	a1ffc0ef          	jal	80001b08 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    800050ee:	0004851b          	sext.w	a0,s1
    800050f2:	79be                	ld	s3,488(sp)
    800050f4:	7a1e                	ld	s4,480(sp)
    800050f6:	6afe                	ld	s5,472(sp)
    800050f8:	6b5e                	ld	s6,464(sp)
    800050fa:	6bbe                	ld	s7,456(sp)
    800050fc:	6c1e                	ld	s8,448(sp)
    800050fe:	7cfa                	ld	s9,440(sp)
    80005100:	7d5a                	ld	s10,432(sp)
    80005102:	b38d                	j	80004e64 <kexec+0x7a>
    80005104:	6b5e                	ld	s6,464(sp)
    80005106:	bb81                	j	80004e56 <kexec+0x6c>
    80005108:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    8000510c:	df843583          	ld	a1,-520(s0)
    80005110:	855a                	mv	a0,s6
    80005112:	9f7fc0ef          	jal	80001b08 <proc_freepagetable>
  if (ip) {
    80005116:	7a1e                	ld	s4,480(sp)
    80005118:	6afe                	ld	s5,472(sp)
    8000511a:	6b5e                	ld	s6,464(sp)
    8000511c:	6bbe                	ld	s7,456(sp)
    8000511e:	6c1e                	ld	s8,448(sp)
    80005120:	7cfa                	ld	s9,440(sp)
    80005122:	7d5a                	ld	s10,432(sp)
    80005124:	7dba                	ld	s11,424(sp)
    80005126:	bb05                	j	80004e56 <kexec+0x6c>
    80005128:	df243c23          	sd	s2,-520(s0)
    8000512c:	b7c5                	j	8000510c <kexec+0x322>
    8000512e:	df243c23          	sd	s2,-520(s0)
    80005132:	bfe9                	j	8000510c <kexec+0x322>
    80005134:	df243c23          	sd	s2,-520(s0)
    80005138:	bfd1                	j	8000510c <kexec+0x322>
    8000513a:	df243c23          	sd	s2,-520(s0)
    8000513e:	b7f9                	j	8000510c <kexec+0x322>
  sz = sz1;
    80005140:	8c4a                	mv	s8,s2
    80005142:	bdbd                	j	80004fc0 <kexec+0x1d6>
    80005144:	8c4a                	mv	s8,s2
    80005146:	bdad                	j	80004fc0 <kexec+0x1d6>

0000000080005148 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005148:	7179                	addi	sp,sp,-48
    8000514a:	f406                	sd	ra,40(sp)
    8000514c:	f022                	sd	s0,32(sp)
    8000514e:	ec26                	sd	s1,24(sp)
    80005150:	e84a                	sd	s2,16(sp)
    80005152:	1800                	addi	s0,sp,48
    80005154:	892e                	mv	s2,a1
    80005156:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80005158:	fdc40593          	addi	a1,s0,-36
    8000515c:	9b3fd0ef          	jal	80002b0e <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80005160:	fdc42703          	lw	a4,-36(s0)
    80005164:	47bd                	li	a5,15
    80005166:	02e7ea63          	bltu	a5,a4,8000519a <argfd+0x52>
    8000516a:	815fc0ef          	jal	8000197e <myproc>
    8000516e:	fdc42703          	lw	a4,-36(s0)
    80005172:	00371793          	slli	a5,a4,0x3
    80005176:	0d078793          	addi	a5,a5,208
    8000517a:	953e                	add	a0,a0,a5
    8000517c:	611c                	ld	a5,0(a0)
    8000517e:	c385                	beqz	a5,8000519e <argfd+0x56>
    return -1;
  if (pfd)
    80005180:	00090463          	beqz	s2,80005188 <argfd+0x40>
    *pfd = fd;
    80005184:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80005188:	4501                	li	a0,0
  if (pf)
    8000518a:	c091                	beqz	s1,8000518e <argfd+0x46>
    *pf = f;
    8000518c:	e09c                	sd	a5,0(s1)
}
    8000518e:	70a2                	ld	ra,40(sp)
    80005190:	7402                	ld	s0,32(sp)
    80005192:	64e2                	ld	s1,24(sp)
    80005194:	6942                	ld	s2,16(sp)
    80005196:	6145                	addi	sp,sp,48
    80005198:	8082                	ret
    return -1;
    8000519a:	557d                	li	a0,-1
    8000519c:	bfcd                	j	8000518e <argfd+0x46>
    8000519e:	557d                	li	a0,-1
    800051a0:	b7fd                	j	8000518e <argfd+0x46>

00000000800051a2 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800051a2:	1101                	addi	sp,sp,-32
    800051a4:	ec06                	sd	ra,24(sp)
    800051a6:	e822                	sd	s0,16(sp)
    800051a8:	e426                	sd	s1,8(sp)
    800051aa:	1000                	addi	s0,sp,32
    800051ac:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    800051ae:	fd0fc0ef          	jal	8000197e <myproc>
    800051b2:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    800051b4:	0d050793          	addi	a5,a0,208
    800051b8:	4501                	li	a0,0
    800051ba:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    800051bc:	6398                	ld	a4,0(a5)
    800051be:	cb19                	beqz	a4,800051d4 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    800051c0:	2505                	addiw	a0,a0,1
    800051c2:	07a1                	addi	a5,a5,8
    800051c4:	fed51ce3          	bne	a0,a3,800051bc <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    800051c8:	557d                	li	a0,-1
}
    800051ca:	60e2                	ld	ra,24(sp)
    800051cc:	6442                	ld	s0,16(sp)
    800051ce:	64a2                	ld	s1,8(sp)
    800051d0:	6105                	addi	sp,sp,32
    800051d2:	8082                	ret
      p->ofile[fd] = f;
    800051d4:	00351793          	slli	a5,a0,0x3
    800051d8:	0d078793          	addi	a5,a5,208
    800051dc:	963e                	add	a2,a2,a5
    800051de:	e204                	sd	s1,0(a2)
      return fd;
    800051e0:	b7ed                	j	800051ca <fdalloc+0x28>

00000000800051e2 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    800051e2:	715d                	addi	sp,sp,-80
    800051e4:	e486                	sd	ra,72(sp)
    800051e6:	e0a2                	sd	s0,64(sp)
    800051e8:	fc26                	sd	s1,56(sp)
    800051ea:	f84a                	sd	s2,48(sp)
    800051ec:	f44e                	sd	s3,40(sp)
    800051ee:	f052                	sd	s4,32(sp)
    800051f0:	ec56                	sd	s5,24(sp)
    800051f2:	0880                	addi	s0,sp,80
    800051f4:	89ae                	mv	s3,a1
    800051f6:	8a32                	mv	s4,a2
    800051f8:	8ab6                	mv	s5,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    800051fa:	fb040593          	addi	a1,s0,-80
    800051fe:	dbffe0ef          	jal	80003fbc <nameiparent>
    80005202:	84aa                	mv	s1,a0
    80005204:	12050163          	beqz	a0,80005326 <create+0x144>
    return 0;

  ilock(dp);
    80005208:	c88fe0ef          	jal	80003690 <ilock>

  if (dp->nlink == 0) {
    8000520c:	04a49783          	lh	a5,74(s1)
    80005210:	c7d9                	beqz	a5,8000529e <create+0xbc>
    iunlockput(dp);
    return 0;
  }

  // MODULE 5: Check write permission on parent directory dp
  if (check_perm(dp, PERM_WRITE) < 0) {
    80005212:	4589                	li	a1,2
    80005214:	8526                	mv	a0,s1
    80005216:	d78fe0ef          	jal	8000378e <check_perm>
    8000521a:	08054763          	bltz	a0,800052a8 <create+0xc6>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    8000521e:	4785                	li	a5,1
    80005220:	08f99e63          	bne	s3,a5,800052bc <create+0xda>
    80005224:	04a49703          	lh	a4,74(s1)
    80005228:	67a1                	lui	a5,0x8
    8000522a:	17fd                	addi	a5,a5,-1 # 7fff <_entry-0x7fff8001>
    8000522c:	08f70363          	beq	a4,a5,800052b2 <create+0xd0>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80005230:	4601                	li	a2,0
    80005232:	fb040593          	addi	a1,s0,-80
    80005236:	8526                	mv	a0,s1
    80005238:	ab9fe0ef          	jal	80003cf0 <dirlookup>
    8000523c:	892a                	mv	s2,a0
    8000523e:	14051463          	bnez	a0,80005386 <create+0x1a4>
    }
    iunlockput(ip);
    return 0;
  }

  if ((ip = ialloc(dp->dev, type)) == 0) {
    80005242:	85ce                	mv	a1,s3
    80005244:	4088                	lw	a0,0(s1)
    80005246:	acafe0ef          	jal	80003510 <ialloc>
    8000524a:	892a                	mv	s2,a0
    8000524c:	cd45                	beqz	a0,80005304 <create+0x122>
    iunlockput(dp);
    return 0;
  }

  ilock(ip);
    8000524e:	c42fe0ef          	jal	80003690 <ilock>
  ip->major = major;
    80005252:	05491323          	sh	s4,70(s2)
  ip->minor = minor;
    80005256:	05591423          	sh	s5,72(s2)
  ip->nlink = 1;
    8000525a:	4785                	li	a5,1
    8000525c:	04f91523          	sh	a5,74(s2)

  // MODULE 5: Initialize ownership and permissions
  struct proc *p = myproc();
    80005260:	f1efc0ef          	jal	8000197e <myproc>
  ip->uid = p ? p->uid : 0;
    80005264:	4781                	li	a5,0
    80005266:	c119                	beqz	a0,8000526c <create+0x8a>
    80005268:	1a851783          	lh	a5,424(a0)
    8000526c:	04f91823          	sh	a5,80(s2)
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    80005270:	4785                	li	a5,1
    80005272:	0af98c63          	beq	s3,a5,8000532a <create+0x148>
    80005276:	1a400793          	li	a5,420
    8000527a:	04f91923          	sh	a5,82(s2)

  iupdate(ip);
    8000527e:	854a                	mv	a0,s2
    80005280:	b4cfe0ef          	jal	800035cc <iupdate>
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
      goto fail;
  }

  if (dirlink(dp, name, ip->inum) < 0)
    80005284:	00492603          	lw	a2,4(s2)
    80005288:	fb040593          	addi	a1,s0,-80
    8000528c:	8526                	mv	a0,s1
    8000528e:	c6bfe0ef          	jal	80003ef8 <dirlink>
    80005292:	06054d63          	bltz	a0,8000530c <create+0x12a>
    // now that success is guaranteed:
    dp->nlink++; // for ".."
    iupdate(dp);
  }

  iunlockput(dp);
    80005296:	8526                	mv	a0,s1
    80005298:	ec4fe0ef          	jal	8000395c <iunlockput>

  return ip;
    8000529c:	a8fd                	j	8000539a <create+0x1b8>
    iunlockput(dp);
    8000529e:	8526                	mv	a0,s1
    800052a0:	ebcfe0ef          	jal	8000395c <iunlockput>
    return 0;
    800052a4:	4901                	li	s2,0
    800052a6:	a8d5                	j	8000539a <create+0x1b8>
    iunlockput(dp);
    800052a8:	8526                	mv	a0,s1
    800052aa:	eb2fe0ef          	jal	8000395c <iunlockput>
    return 0;
    800052ae:	4901                	li	s2,0
    800052b0:	a0ed                	j	8000539a <create+0x1b8>
    iunlockput(dp);
    800052b2:	8526                	mv	a0,s1
    800052b4:	ea8fe0ef          	jal	8000395c <iunlockput>
    return 0;
    800052b8:	4901                	li	s2,0
    800052ba:	a0c5                	j	8000539a <create+0x1b8>
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    800052bc:	4601                	li	a2,0
    800052be:	fb040593          	addi	a1,s0,-80
    800052c2:	8526                	mv	a0,s1
    800052c4:	a2dfe0ef          	jal	80003cf0 <dirlookup>
    800052c8:	892a                	mv	s2,a0
    800052ca:	dd25                	beqz	a0,80005242 <create+0x60>
    iunlockput(dp);
    800052cc:	8526                	mv	a0,s1
    800052ce:	e8efe0ef          	jal	8000395c <iunlockput>
    ilock(ip);
    800052d2:	854a                	mv	a0,s2
    800052d4:	bbcfe0ef          	jal	80003690 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE)) {
    800052d8:	4789                	li	a5,2
    800052da:	0af99c63          	bne	s3,a5,80005392 <create+0x1b0>
    800052de:	04495783          	lhu	a5,68(s2)
    800052e2:	37f9                	addiw	a5,a5,-2
    800052e4:	17c2                	slli	a5,a5,0x30
    800052e6:	93c1                	srli	a5,a5,0x30
    800052e8:	4705                	li	a4,1
    800052ea:	0af76463          	bltu	a4,a5,80005392 <create+0x1b0>
      if (check_perm(ip, PERM_WRITE) < 0) {
    800052ee:	4589                	li	a1,2
    800052f0:	854a                	mv	a0,s2
    800052f2:	c9cfe0ef          	jal	8000378e <check_perm>
    800052f6:	0a055263          	bgez	a0,8000539a <create+0x1b8>
        iunlockput(ip);
    800052fa:	854a                	mv	a0,s2
    800052fc:	e60fe0ef          	jal	8000395c <iunlockput>
        return 0;
    80005300:	4901                	li	s2,0
    80005302:	a861                	j	8000539a <create+0x1b8>
    iunlockput(dp);
    80005304:	8526                	mv	a0,s1
    80005306:	e56fe0ef          	jal	8000395c <iunlockput>
    return 0;
    8000530a:	a841                	j	8000539a <create+0x1b8>

fail:
  // something went wrong. de-allocate ip.
  ip->nlink = 0;
    8000530c:	04091523          	sh	zero,74(s2)
  iupdate(ip);
    80005310:	854a                	mv	a0,s2
    80005312:	abafe0ef          	jal	800035cc <iupdate>
  iunlockput(ip);
    80005316:	854a                	mv	a0,s2
    80005318:	e44fe0ef          	jal	8000395c <iunlockput>
  iunlockput(dp);
    8000531c:	8526                	mv	a0,s1
    8000531e:	e3efe0ef          	jal	8000395c <iunlockput>
  return 0;
    80005322:	4901                	li	s2,0
    80005324:	a89d                	j	8000539a <create+0x1b8>
    return 0;
    80005326:	892a                	mv	s2,a0
    80005328:	a88d                	j	8000539a <create+0x1b8>
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    8000532a:	1ed00793          	li	a5,493
    8000532e:	04f91923          	sh	a5,82(s2)
  iupdate(ip);
    80005332:	854a                	mv	a0,s2
    80005334:	a98fe0ef          	jal	800035cc <iupdate>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80005338:	00492603          	lw	a2,4(s2)
    8000533c:	00003597          	auipc	a1,0x3
    80005340:	2b458593          	addi	a1,a1,692 # 800085f0 <etext+0x5f0>
    80005344:	854a                	mv	a0,s2
    80005346:	bb3fe0ef          	jal	80003ef8 <dirlink>
    8000534a:	fc0541e3          	bltz	a0,8000530c <create+0x12a>
    8000534e:	40d0                	lw	a2,4(s1)
    80005350:	00003597          	auipc	a1,0x3
    80005354:	29858593          	addi	a1,a1,664 # 800085e8 <etext+0x5e8>
    80005358:	854a                	mv	a0,s2
    8000535a:	b9ffe0ef          	jal	80003ef8 <dirlink>
    8000535e:	fa0547e3          	bltz	a0,8000530c <create+0x12a>
  if (dirlink(dp, name, ip->inum) < 0)
    80005362:	00492603          	lw	a2,4(s2)
    80005366:	fb040593          	addi	a1,s0,-80
    8000536a:	8526                	mv	a0,s1
    8000536c:	b8dfe0ef          	jal	80003ef8 <dirlink>
    80005370:	f8054ee3          	bltz	a0,8000530c <create+0x12a>
    dp->nlink++; // for ".."
    80005374:	04a4d783          	lhu	a5,74(s1)
    80005378:	2785                	addiw	a5,a5,1
    8000537a:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000537e:	8526                	mv	a0,s1
    80005380:	a4cfe0ef          	jal	800035cc <iupdate>
    80005384:	bf09                	j	80005296 <create+0xb4>
    iunlockput(dp);
    80005386:	8526                	mv	a0,s1
    80005388:	dd4fe0ef          	jal	8000395c <iunlockput>
    ilock(ip);
    8000538c:	854a                	mv	a0,s2
    8000538e:	b02fe0ef          	jal	80003690 <ilock>
    iunlockput(ip);
    80005392:	854a                	mv	a0,s2
    80005394:	dc8fe0ef          	jal	8000395c <iunlockput>
    return 0;
    80005398:	4901                	li	s2,0
}
    8000539a:	854a                	mv	a0,s2
    8000539c:	60a6                	ld	ra,72(sp)
    8000539e:	6406                	ld	s0,64(sp)
    800053a0:	74e2                	ld	s1,56(sp)
    800053a2:	7942                	ld	s2,48(sp)
    800053a4:	79a2                	ld	s3,40(sp)
    800053a6:	7a02                	ld	s4,32(sp)
    800053a8:	6ae2                	ld	s5,24(sp)
    800053aa:	6161                	addi	sp,sp,80
    800053ac:	8082                	ret

00000000800053ae <sys_dup>:
{
    800053ae:	7179                	addi	sp,sp,-48
    800053b0:	f406                	sd	ra,40(sp)
    800053b2:	f022                	sd	s0,32(sp)
    800053b4:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    800053b6:	fd840613          	addi	a2,s0,-40
    800053ba:	4581                	li	a1,0
    800053bc:	4501                	li	a0,0
    800053be:	d8bff0ef          	jal	80005148 <argfd>
    return -1;
    800053c2:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    800053c4:	02054363          	bltz	a0,800053ea <sys_dup+0x3c>
    800053c8:	ec26                	sd	s1,24(sp)
    800053ca:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    800053cc:	fd843483          	ld	s1,-40(s0)
    800053d0:	8526                	mv	a0,s1
    800053d2:	dd1ff0ef          	jal	800051a2 <fdalloc>
    800053d6:	892a                	mv	s2,a0
    return -1;
    800053d8:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    800053da:	00054d63          	bltz	a0,800053f4 <sys_dup+0x46>
  filedup(f);
    800053de:	8526                	mv	a0,s1
    800053e0:	a14ff0ef          	jal	800045f4 <filedup>
  return fd;
    800053e4:	87ca                	mv	a5,s2
    800053e6:	64e2                	ld	s1,24(sp)
    800053e8:	6942                	ld	s2,16(sp)
}
    800053ea:	853e                	mv	a0,a5
    800053ec:	70a2                	ld	ra,40(sp)
    800053ee:	7402                	ld	s0,32(sp)
    800053f0:	6145                	addi	sp,sp,48
    800053f2:	8082                	ret
    800053f4:	64e2                	ld	s1,24(sp)
    800053f6:	6942                	ld	s2,16(sp)
    800053f8:	bfcd                	j	800053ea <sys_dup+0x3c>

00000000800053fa <sys_read>:
{
    800053fa:	7179                	addi	sp,sp,-48
    800053fc:	f406                	sd	ra,40(sp)
    800053fe:	f022                	sd	s0,32(sp)
    80005400:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005402:	fd840593          	addi	a1,s0,-40
    80005406:	4505                	li	a0,1
    80005408:	f22fd0ef          	jal	80002b2a <argaddr>
  argint(2, &n);
    8000540c:	fe440593          	addi	a1,s0,-28
    80005410:	4509                	li	a0,2
    80005412:	efcfd0ef          	jal	80002b0e <argint>
  if (argfd(0, 0, &f) < 0)
    80005416:	fe840613          	addi	a2,s0,-24
    8000541a:	4581                	li	a1,0
    8000541c:	4501                	li	a0,0
    8000541e:	d2bff0ef          	jal	80005148 <argfd>
    80005422:	87aa                	mv	a5,a0
    return -1;
    80005424:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005426:	0007ca63          	bltz	a5,8000543a <sys_read+0x40>
  return fileread(f, p, n);
    8000542a:	fe442603          	lw	a2,-28(s0)
    8000542e:	fd843583          	ld	a1,-40(s0)
    80005432:	fe843503          	ld	a0,-24(s0)
    80005436:	c28ff0ef          	jal	8000485e <fileread>
}
    8000543a:	70a2                	ld	ra,40(sp)
    8000543c:	7402                	ld	s0,32(sp)
    8000543e:	6145                	addi	sp,sp,48
    80005440:	8082                	ret

0000000080005442 <sys_write>:
{
    80005442:	7179                	addi	sp,sp,-48
    80005444:	f406                	sd	ra,40(sp)
    80005446:	f022                	sd	s0,32(sp)
    80005448:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000544a:	fd840593          	addi	a1,s0,-40
    8000544e:	4505                	li	a0,1
    80005450:	edafd0ef          	jal	80002b2a <argaddr>
  argint(2, &n);
    80005454:	fe440593          	addi	a1,s0,-28
    80005458:	4509                	li	a0,2
    8000545a:	eb4fd0ef          	jal	80002b0e <argint>
  if (argfd(0, 0, &f) < 0)
    8000545e:	fe840613          	addi	a2,s0,-24
    80005462:	4581                	li	a1,0
    80005464:	4501                	li	a0,0
    80005466:	ce3ff0ef          	jal	80005148 <argfd>
    8000546a:	87aa                	mv	a5,a0
    return -1;
    8000546c:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000546e:	0007ca63          	bltz	a5,80005482 <sys_write+0x40>
  return filewrite(f, p, n);
    80005472:	fe442603          	lw	a2,-28(s0)
    80005476:	fd843583          	ld	a1,-40(s0)
    8000547a:	fe843503          	ld	a0,-24(s0)
    8000547e:	caeff0ef          	jal	8000492c <filewrite>
}
    80005482:	70a2                	ld	ra,40(sp)
    80005484:	7402                	ld	s0,32(sp)
    80005486:	6145                	addi	sp,sp,48
    80005488:	8082                	ret

000000008000548a <sys_close>:
{
    8000548a:	1101                	addi	sp,sp,-32
    8000548c:	ec06                	sd	ra,24(sp)
    8000548e:	e822                	sd	s0,16(sp)
    80005490:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    80005492:	fe040613          	addi	a2,s0,-32
    80005496:	fec40593          	addi	a1,s0,-20
    8000549a:	4501                	li	a0,0
    8000549c:	cadff0ef          	jal	80005148 <argfd>
    return -1;
    800054a0:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    800054a2:	02054163          	bltz	a0,800054c4 <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    800054a6:	cd8fc0ef          	jal	8000197e <myproc>
    800054aa:	fec42783          	lw	a5,-20(s0)
    800054ae:	078e                	slli	a5,a5,0x3
    800054b0:	0d078793          	addi	a5,a5,208
    800054b4:	953e                	add	a0,a0,a5
    800054b6:	00053023          	sd	zero,0(a0)
  fileclose(f);
    800054ba:	fe043503          	ld	a0,-32(s0)
    800054be:	97cff0ef          	jal	8000463a <fileclose>
  return 0;
    800054c2:	4781                	li	a5,0
}
    800054c4:	853e                	mv	a0,a5
    800054c6:	60e2                	ld	ra,24(sp)
    800054c8:	6442                	ld	s0,16(sp)
    800054ca:	6105                	addi	sp,sp,32
    800054cc:	8082                	ret

00000000800054ce <sys_fstat>:
{
    800054ce:	1101                	addi	sp,sp,-32
    800054d0:	ec06                	sd	ra,24(sp)
    800054d2:	e822                	sd	s0,16(sp)
    800054d4:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    800054d6:	fe040593          	addi	a1,s0,-32
    800054da:	4505                	li	a0,1
    800054dc:	e4efd0ef          	jal	80002b2a <argaddr>
  if (argfd(0, 0, &f) < 0)
    800054e0:	fe840613          	addi	a2,s0,-24
    800054e4:	4581                	li	a1,0
    800054e6:	4501                	li	a0,0
    800054e8:	c61ff0ef          	jal	80005148 <argfd>
    800054ec:	87aa                	mv	a5,a0
    return -1;
    800054ee:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800054f0:	0007c863          	bltz	a5,80005500 <sys_fstat+0x32>
  return filestat(f, st);
    800054f4:	fe043583          	ld	a1,-32(s0)
    800054f8:	fe843503          	ld	a0,-24(s0)
    800054fc:	a00ff0ef          	jal	800046fc <filestat>
}
    80005500:	60e2                	ld	ra,24(sp)
    80005502:	6442                	ld	s0,16(sp)
    80005504:	6105                	addi	sp,sp,32
    80005506:	8082                	ret

0000000080005508 <sys_link>:
{
    80005508:	7169                	addi	sp,sp,-304
    8000550a:	f606                	sd	ra,296(sp)
    8000550c:	f222                	sd	s0,288(sp)
    8000550e:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005510:	08000613          	li	a2,128
    80005514:	ed040593          	addi	a1,s0,-304
    80005518:	4501                	li	a0,0
    8000551a:	e2cfd0ef          	jal	80002b46 <argstr>
    return -1;
    8000551e:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005520:	10054163          	bltz	a0,80005622 <sys_link+0x11a>
    80005524:	08000613          	li	a2,128
    80005528:	f5040593          	addi	a1,s0,-176
    8000552c:	4505                	li	a0,1
    8000552e:	e18fd0ef          	jal	80002b46 <argstr>
    return -1;
    80005532:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005534:	0e054763          	bltz	a0,80005622 <sys_link+0x11a>
    80005538:	ee26                	sd	s1,280(sp)
  begin_op();
    8000553a:	c47fe0ef          	jal	80004180 <begin_op>
  if ((ip = namei(old)) == 0) {
    8000553e:	ed040513          	addi	a0,s0,-304
    80005542:	a61fe0ef          	jal	80003fa2 <namei>
    80005546:	84aa                	mv	s1,a0
    80005548:	cd35                	beqz	a0,800055c4 <sys_link+0xbc>
  ilock(ip);
    8000554a:	946fe0ef          	jal	80003690 <ilock>
  if (ip->type == T_DIR) {
    8000554e:	04449703          	lh	a4,68(s1)
    80005552:	4785                	li	a5,1
    80005554:	06f70d63          	beq	a4,a5,800055ce <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    80005558:	04a49783          	lh	a5,74(s1)
    8000555c:	6721                	lui	a4,0x8
    8000555e:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80005560:	06e78f63          	beq	a5,a4,800055de <sys_link+0xd6>
    80005564:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005566:	2785                	addiw	a5,a5,1
    80005568:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000556c:	8526                	mv	a0,s1
    8000556e:	85efe0ef          	jal	800035cc <iupdate>
  iunlock(ip);
    80005572:	8526                	mv	a0,s1
    80005574:	9dafe0ef          	jal	8000374e <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80005578:	fd040593          	addi	a1,s0,-48
    8000557c:	f5040513          	addi	a0,s0,-176
    80005580:	a3dfe0ef          	jal	80003fbc <nameiparent>
    80005584:	892a                	mv	s2,a0
    80005586:	c93d                	beqz	a0,800055fc <sys_link+0xf4>
  ilock(dp);
    80005588:	908fe0ef          	jal	80003690 <ilock>
  if (dp->nlink == 0) {
    8000558c:	04a91783          	lh	a5,74(s2)
    80005590:	cfb9                	beqz	a5,800055ee <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    80005592:	854a                	mv	a0,s2
    80005594:	00092703          	lw	a4,0(s2)
    80005598:	409c                	lw	a5,0(s1)
    8000559a:	04f71e63          	bne	a4,a5,800055f6 <sys_link+0xee>
    8000559e:	40d0                	lw	a2,4(s1)
    800055a0:	fd040593          	addi	a1,s0,-48
    800055a4:	955fe0ef          	jal	80003ef8 <dirlink>
    800055a8:	04054763          	bltz	a0,800055f6 <sys_link+0xee>
  iunlockput(dp);
    800055ac:	854a                	mv	a0,s2
    800055ae:	baefe0ef          	jal	8000395c <iunlockput>
  iput(ip);
    800055b2:	8526                	mv	a0,s1
    800055b4:	ad6fe0ef          	jal	8000388a <iput>
  end_op();
    800055b8:	c55fe0ef          	jal	8000420c <end_op>
  return 0;
    800055bc:	4781                	li	a5,0
    800055be:	64f2                	ld	s1,280(sp)
    800055c0:	6952                	ld	s2,272(sp)
    800055c2:	a085                	j	80005622 <sys_link+0x11a>
    end_op();
    800055c4:	c49fe0ef          	jal	8000420c <end_op>
    return -1;
    800055c8:	57fd                	li	a5,-1
    800055ca:	64f2                	ld	s1,280(sp)
    800055cc:	a899                	j	80005622 <sys_link+0x11a>
    iunlockput(ip);
    800055ce:	8526                	mv	a0,s1
    800055d0:	b8cfe0ef          	jal	8000395c <iunlockput>
    end_op();
    800055d4:	c39fe0ef          	jal	8000420c <end_op>
    return -1;
    800055d8:	57fd                	li	a5,-1
    800055da:	64f2                	ld	s1,280(sp)
    800055dc:	a099                	j	80005622 <sys_link+0x11a>
    iunlockput(ip);
    800055de:	8526                	mv	a0,s1
    800055e0:	b7cfe0ef          	jal	8000395c <iunlockput>
    end_op();
    800055e4:	c29fe0ef          	jal	8000420c <end_op>
    return -1;
    800055e8:	57fd                	li	a5,-1
    800055ea:	64f2                	ld	s1,280(sp)
    800055ec:	a81d                	j	80005622 <sys_link+0x11a>
    iunlockput(dp);
    800055ee:	854a                	mv	a0,s2
    800055f0:	b6cfe0ef          	jal	8000395c <iunlockput>
    goto bad;
    800055f4:	a021                	j	800055fc <sys_link+0xf4>
    iunlockput(dp);
    800055f6:	854a                	mv	a0,s2
    800055f8:	b64fe0ef          	jal	8000395c <iunlockput>
  ilock(ip);
    800055fc:	8526                	mv	a0,s1
    800055fe:	892fe0ef          	jal	80003690 <ilock>
  ip->nlink--;
    80005602:	04a4d783          	lhu	a5,74(s1)
    80005606:	37fd                	addiw	a5,a5,-1
    80005608:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000560c:	8526                	mv	a0,s1
    8000560e:	fbffd0ef          	jal	800035cc <iupdate>
  iunlockput(ip);
    80005612:	8526                	mv	a0,s1
    80005614:	b48fe0ef          	jal	8000395c <iunlockput>
  end_op();
    80005618:	bf5fe0ef          	jal	8000420c <end_op>
  return -1;
    8000561c:	57fd                	li	a5,-1
    8000561e:	64f2                	ld	s1,280(sp)
    80005620:	6952                	ld	s2,272(sp)
}
    80005622:	853e                	mv	a0,a5
    80005624:	70b2                	ld	ra,296(sp)
    80005626:	7412                	ld	s0,288(sp)
    80005628:	6155                	addi	sp,sp,304
    8000562a:	8082                	ret

000000008000562c <sys_unlink>:
{
    8000562c:	7151                	addi	sp,sp,-240
    8000562e:	f586                	sd	ra,232(sp)
    80005630:	f1a2                	sd	s0,224(sp)
    80005632:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80005634:	08000613          	li	a2,128
    80005638:	f3040593          	addi	a1,s0,-208
    8000563c:	4501                	li	a0,0
    8000563e:	d08fd0ef          	jal	80002b46 <argstr>
    80005642:	16054363          	bltz	a0,800057a8 <sys_unlink+0x17c>
    80005646:	eda6                	sd	s1,216(sp)
  begin_op();
    80005648:	b39fe0ef          	jal	80004180 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    8000564c:	fb040593          	addi	a1,s0,-80
    80005650:	f3040513          	addi	a0,s0,-208
    80005654:	969fe0ef          	jal	80003fbc <nameiparent>
    80005658:	84aa                	mv	s1,a0
    8000565a:	c161                	beqz	a0,8000571a <sys_unlink+0xee>
  ilock(dp);
    8000565c:	834fe0ef          	jal	80003690 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005660:	00003597          	auipc	a1,0x3
    80005664:	f9058593          	addi	a1,a1,-112 # 800085f0 <etext+0x5f0>
    80005668:	fb040513          	addi	a0,s0,-80
    8000566c:	e6efe0ef          	jal	80003cda <namecmp>
    80005670:	12050163          	beqz	a0,80005792 <sys_unlink+0x166>
    80005674:	00003597          	auipc	a1,0x3
    80005678:	f7458593          	addi	a1,a1,-140 # 800085e8 <etext+0x5e8>
    8000567c:	fb040513          	addi	a0,s0,-80
    80005680:	e5afe0ef          	jal	80003cda <namecmp>
    80005684:	10050763          	beqz	a0,80005792 <sys_unlink+0x166>
  if (check_perm(dp, PERM_WRITE) < 0)
    80005688:	4589                	li	a1,2
    8000568a:	8526                	mv	a0,s1
    8000568c:	902fe0ef          	jal	8000378e <check_perm>
    80005690:	10054163          	bltz	a0,80005792 <sys_unlink+0x166>
    80005694:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    80005696:	f2c40613          	addi	a2,s0,-212
    8000569a:	fb040593          	addi	a1,s0,-80
    8000569e:	8526                	mv	a0,s1
    800056a0:	e50fe0ef          	jal	80003cf0 <dirlookup>
    800056a4:	892a                	mv	s2,a0
    800056a6:	0e050563          	beqz	a0,80005790 <sys_unlink+0x164>
    800056aa:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800056ac:	fe5fd0ef          	jal	80003690 <ilock>
  if (ip->nlink < 1)
    800056b0:	04a91783          	lh	a5,74(s2)
    800056b4:	06f05863          	blez	a5,80005724 <sys_unlink+0xf8>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    800056b8:	04491703          	lh	a4,68(s2)
    800056bc:	4785                	li	a5,1
    800056be:	06f70963          	beq	a4,a5,80005730 <sys_unlink+0x104>
  memset(&de, 0, sizeof(de));
    800056c2:	fc040993          	addi	s3,s0,-64
    800056c6:	4641                	li	a2,16
    800056c8:	4581                	li	a1,0
    800056ca:	854e                	mv	a0,s3
    800056cc:	e3efb0ef          	jal	80000d0a <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800056d0:	4741                	li	a4,16
    800056d2:	f2c42683          	lw	a3,-212(s0)
    800056d6:	864e                	mv	a2,s3
    800056d8:	4581                	li	a1,0
    800056da:	8526                	mv	a0,s1
    800056dc:	cf8fe0ef          	jal	80003bd4 <writei>
    800056e0:	47c1                	li	a5,16
    800056e2:	08f51863          	bne	a0,a5,80005772 <sys_unlink+0x146>
  if (ip->type == T_DIR) {
    800056e6:	04491703          	lh	a4,68(s2)
    800056ea:	4785                	li	a5,1
    800056ec:	08f70963          	beq	a4,a5,8000577e <sys_unlink+0x152>
  iunlockput(dp);
    800056f0:	8526                	mv	a0,s1
    800056f2:	a6afe0ef          	jal	8000395c <iunlockput>
  ip->nlink--;
    800056f6:	04a95783          	lhu	a5,74(s2)
    800056fa:	37fd                	addiw	a5,a5,-1
    800056fc:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005700:	854a                	mv	a0,s2
    80005702:	ecbfd0ef          	jal	800035cc <iupdate>
  iunlockput(ip);
    80005706:	854a                	mv	a0,s2
    80005708:	a54fe0ef          	jal	8000395c <iunlockput>
  end_op();
    8000570c:	b01fe0ef          	jal	8000420c <end_op>
  return 0;
    80005710:	4501                	li	a0,0
    80005712:	64ee                	ld	s1,216(sp)
    80005714:	694e                	ld	s2,208(sp)
    80005716:	69ae                	ld	s3,200(sp)
    80005718:	a061                	j	800057a0 <sys_unlink+0x174>
    end_op();
    8000571a:	af3fe0ef          	jal	8000420c <end_op>
    return -1;
    8000571e:	557d                	li	a0,-1
    80005720:	64ee                	ld	s1,216(sp)
    80005722:	a8bd                	j	800057a0 <sys_unlink+0x174>
    panic("unlink: nlink < 1");
    80005724:	00003517          	auipc	a0,0x3
    80005728:	ed450513          	addi	a0,a0,-300 # 800085f8 <etext+0x5f8>
    8000572c:	92afb0ef          	jal	80000856 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005730:	04c92703          	lw	a4,76(s2)
    80005734:	02000793          	li	a5,32
    80005738:	f8e7f5e3          	bgeu	a5,a4,800056c2 <sys_unlink+0x96>
    8000573c:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000573e:	4741                	li	a4,16
    80005740:	86ce                	mv	a3,s3
    80005742:	f1840613          	addi	a2,s0,-232
    80005746:	4581                	li	a1,0
    80005748:	854a                	mv	a0,s2
    8000574a:	b98fe0ef          	jal	80003ae2 <readi>
    8000574e:	47c1                	li	a5,16
    80005750:	00f51b63          	bne	a0,a5,80005766 <sys_unlink+0x13a>
    if (de.inum != 0)
    80005754:	f1845783          	lhu	a5,-232(s0)
    80005758:	ebb1                	bnez	a5,800057ac <sys_unlink+0x180>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    8000575a:	29c1                	addiw	s3,s3,16
    8000575c:	04c92783          	lw	a5,76(s2)
    80005760:	fcf9efe3          	bltu	s3,a5,8000573e <sys_unlink+0x112>
    80005764:	bfb9                	j	800056c2 <sys_unlink+0x96>
      panic("isdirempty: readi");
    80005766:	00003517          	auipc	a0,0x3
    8000576a:	eaa50513          	addi	a0,a0,-342 # 80008610 <etext+0x610>
    8000576e:	8e8fb0ef          	jal	80000856 <panic>
    panic("unlink: writei");
    80005772:	00003517          	auipc	a0,0x3
    80005776:	eb650513          	addi	a0,a0,-330 # 80008628 <etext+0x628>
    8000577a:	8dcfb0ef          	jal	80000856 <panic>
    dp->nlink--;
    8000577e:	04a4d783          	lhu	a5,74(s1)
    80005782:	37fd                	addiw	a5,a5,-1
    80005784:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005788:	8526                	mv	a0,s1
    8000578a:	e43fd0ef          	jal	800035cc <iupdate>
    8000578e:	b78d                	j	800056f0 <sys_unlink+0xc4>
    80005790:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005792:	8526                	mv	a0,s1
    80005794:	9c8fe0ef          	jal	8000395c <iunlockput>
  end_op();
    80005798:	a75fe0ef          	jal	8000420c <end_op>
  return -1;
    8000579c:	557d                	li	a0,-1
    8000579e:	64ee                	ld	s1,216(sp)
}
    800057a0:	70ae                	ld	ra,232(sp)
    800057a2:	740e                	ld	s0,224(sp)
    800057a4:	616d                	addi	sp,sp,240
    800057a6:	8082                	ret
    return -1;
    800057a8:	557d                	li	a0,-1
    800057aa:	bfdd                	j	800057a0 <sys_unlink+0x174>
    iunlockput(ip);
    800057ac:	854a                	mv	a0,s2
    800057ae:	9aefe0ef          	jal	8000395c <iunlockput>
    goto bad;
    800057b2:	694e                	ld	s2,208(sp)
    800057b4:	69ae                	ld	s3,200(sp)
    800057b6:	bff1                	j	80005792 <sys_unlink+0x166>

00000000800057b8 <sys_open>:

uint64
sys_open(void)
{
    800057b8:	7131                	addi	sp,sp,-192
    800057ba:	fd06                	sd	ra,184(sp)
    800057bc:	f922                	sd	s0,176(sp)
    800057be:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800057c0:	f4c40593          	addi	a1,s0,-180
    800057c4:	4505                	li	a0,1
    800057c6:	b48fd0ef          	jal	80002b0e <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800057ca:	08000613          	li	a2,128
    800057ce:	f5040593          	addi	a1,s0,-176
    800057d2:	4501                	li	a0,0
    800057d4:	b72fd0ef          	jal	80002b46 <argstr>
    800057d8:	87aa                	mv	a5,a0
    return -1;
    800057da:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800057dc:	0a07c563          	bltz	a5,80005886 <sys_open+0xce>
    800057e0:	f526                	sd	s1,168(sp)
    800057e2:	f14a                	sd	s2,160(sp)

  begin_op();
    800057e4:	99dfe0ef          	jal	80004180 <begin_op>

  if (omode & O_CREATE) {
    800057e8:	f4c42903          	lw	s2,-180(s0)
    800057ec:	20097913          	andi	s2,s2,512
    800057f0:	0a090563          	beqz	s2,8000589a <sys_open+0xe2>
    ip = create(path, T_FILE, 0, 0);
    800057f4:	4681                	li	a3,0
    800057f6:	4601                	li	a2,0
    800057f8:	4589                	li	a1,2
    800057fa:	f5040513          	addi	a0,s0,-176
    800057fe:	9e5ff0ef          	jal	800051e2 <create>
    80005802:	84aa                	mv	s1,a0
    if (ip == 0) {
    80005804:	c549                	beqz	a0,8000588e <sys_open+0xd6>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    80005806:	04449703          	lh	a4,68(s1)
    8000580a:	478d                	li	a5,3
    8000580c:	00f71763          	bne	a4,a5,8000581a <sys_open+0x62>
    80005810:	0464d703          	lhu	a4,70(s1)
    80005814:	47a5                	li	a5,9
    80005816:	10e7e763          	bltu	a5,a4,80005924 <sys_open+0x16c>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    8000581a:	d7dfe0ef          	jal	80004596 <filealloc>
    8000581e:	892a                	mv	s2,a0
    80005820:	10050f63          	beqz	a0,8000593e <sys_open+0x186>
    80005824:	ed4e                	sd	s3,152(sp)
    80005826:	97dff0ef          	jal	800051a2 <fdalloc>
    8000582a:	89aa                	mv	s3,a0
    8000582c:	10054563          	bltz	a0,80005936 <sys_open+0x17e>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80005830:	04449703          	lh	a4,68(s1)
    80005834:	478d                	li	a5,3
    80005836:	10f70d63          	beq	a4,a5,80005950 <sys_open+0x198>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000583a:	4789                	li	a5,2
    8000583c:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005840:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005844:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005848:	f4c42783          	lw	a5,-180(s0)
    8000584c:	0017f713          	andi	a4,a5,1
    80005850:	00174713          	xori	a4,a4,1
    80005854:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005858:	0037f713          	andi	a4,a5,3
    8000585c:	00e03733          	snez	a4,a4
    80005860:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    80005864:	4007f793          	andi	a5,a5,1024
    80005868:	c791                	beqz	a5,80005874 <sys_open+0xbc>
    8000586a:	04449703          	lh	a4,68(s1)
    8000586e:	4789                	li	a5,2
    80005870:	0ef70763          	beq	a4,a5,8000595e <sys_open+0x1a6>
    itrunc(ip);
  }

  iunlock(ip);
    80005874:	8526                	mv	a0,s1
    80005876:	ed9fd0ef          	jal	8000374e <iunlock>
  end_op();
    8000587a:	993fe0ef          	jal	8000420c <end_op>

  return fd;
    8000587e:	854e                	mv	a0,s3
    80005880:	74aa                	ld	s1,168(sp)
    80005882:	790a                	ld	s2,160(sp)
    80005884:	69ea                	ld	s3,152(sp)
}
    80005886:	70ea                	ld	ra,184(sp)
    80005888:	744a                	ld	s0,176(sp)
    8000588a:	6129                	addi	sp,sp,192
    8000588c:	8082                	ret
      end_op();
    8000588e:	97ffe0ef          	jal	8000420c <end_op>
      return -1;
    80005892:	557d                	li	a0,-1
    80005894:	74aa                	ld	s1,168(sp)
    80005896:	790a                	ld	s2,160(sp)
    80005898:	b7fd                	j	80005886 <sys_open+0xce>
    if ((ip = namei(path)) == 0) {
    8000589a:	f5040513          	addi	a0,s0,-176
    8000589e:	f04fe0ef          	jal	80003fa2 <namei>
    800058a2:	84aa                	mv	s1,a0
    800058a4:	c539                	beqz	a0,800058f2 <sys_open+0x13a>
    ilock(ip);
    800058a6:	debfd0ef          	jal	80003690 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800058aa:	04449703          	lh	a4,68(s1)
    800058ae:	4785                	li	a5,1
    800058b0:	04f70763          	beq	a4,a5,800058fe <sys_open+0x146>
    if ((omode & 3) == O_RDONLY)
    800058b4:	f4c42783          	lw	a5,-180(s0)
    800058b8:	0037f713          	andi	a4,a5,3
    800058bc:	cf31                	beqz	a4,80005918 <sys_open+0x160>
    else if ((omode & 3) == O_WRONLY)
    800058be:	4685                	li	a3,1
    800058c0:	04d70e63          	beq	a4,a3,8000591c <sys_open+0x164>
    else if ((omode & 3) == O_RDWR)
    800058c4:	4689                	li	a3,2
    800058c6:	04d70d63          	beq	a4,a3,80005920 <sys_open+0x168>
    if (omode & O_TRUNC)
    800058ca:	4007f793          	andi	a5,a5,1024
    800058ce:	c399                	beqz	a5,800058d4 <sys_open+0x11c>
      mask |= PERM_WRITE;
    800058d0:	00296913          	ori	s2,s2,2
    if (check_perm(ip, mask) < 0) {
    800058d4:	85ca                	mv	a1,s2
    800058d6:	8526                	mv	a0,s1
    800058d8:	eb7fd0ef          	jal	8000378e <check_perm>
    800058dc:	f20555e3          	bgez	a0,80005806 <sys_open+0x4e>
      iunlockput(ip);
    800058e0:	8526                	mv	a0,s1
    800058e2:	87afe0ef          	jal	8000395c <iunlockput>
      end_op();
    800058e6:	927fe0ef          	jal	8000420c <end_op>
      return -1;
    800058ea:	557d                	li	a0,-1
    800058ec:	74aa                	ld	s1,168(sp)
    800058ee:	790a                	ld	s2,160(sp)
    800058f0:	bf59                	j	80005886 <sys_open+0xce>
      end_op();
    800058f2:	91bfe0ef          	jal	8000420c <end_op>
      return -1;
    800058f6:	557d                	li	a0,-1
    800058f8:	74aa                	ld	s1,168(sp)
    800058fa:	790a                	ld	s2,160(sp)
    800058fc:	b769                	j	80005886 <sys_open+0xce>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800058fe:	f4c42783          	lw	a5,-180(s0)
      mask |= PERM_READ;
    80005902:	4911                	li	s2,4
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005904:	dbe1                	beqz	a5,800058d4 <sys_open+0x11c>
      iunlockput(ip);
    80005906:	8526                	mv	a0,s1
    80005908:	854fe0ef          	jal	8000395c <iunlockput>
      end_op();
    8000590c:	901fe0ef          	jal	8000420c <end_op>
      return -1;
    80005910:	557d                	li	a0,-1
    80005912:	74aa                	ld	s1,168(sp)
    80005914:	790a                	ld	s2,160(sp)
    80005916:	bf85                	j	80005886 <sys_open+0xce>
      mask |= PERM_READ;
    80005918:	4911                	li	s2,4
    8000591a:	bf45                	j	800058ca <sys_open+0x112>
      mask |= PERM_WRITE;
    8000591c:	4909                	li	s2,2
    8000591e:	b775                	j	800058ca <sys_open+0x112>
      mask |= (PERM_READ | PERM_WRITE);
    80005920:	4919                	li	s2,6
    80005922:	b765                	j	800058ca <sys_open+0x112>
    iunlockput(ip);
    80005924:	8526                	mv	a0,s1
    80005926:	836fe0ef          	jal	8000395c <iunlockput>
    end_op();
    8000592a:	8e3fe0ef          	jal	8000420c <end_op>
    return -1;
    8000592e:	557d                	li	a0,-1
    80005930:	74aa                	ld	s1,168(sp)
    80005932:	790a                	ld	s2,160(sp)
    80005934:	bf89                	j	80005886 <sys_open+0xce>
      fileclose(f);
    80005936:	854a                	mv	a0,s2
    80005938:	d03fe0ef          	jal	8000463a <fileclose>
    8000593c:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000593e:	8526                	mv	a0,s1
    80005940:	81cfe0ef          	jal	8000395c <iunlockput>
    end_op();
    80005944:	8c9fe0ef          	jal	8000420c <end_op>
    return -1;
    80005948:	557d                	li	a0,-1
    8000594a:	74aa                	ld	s1,168(sp)
    8000594c:	790a                	ld	s2,160(sp)
    8000594e:	bf25                	j	80005886 <sys_open+0xce>
    f->type = FD_DEVICE;
    80005950:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005954:	04649783          	lh	a5,70(s1)
    80005958:	02f91223          	sh	a5,36(s2)
    8000595c:	b5e5                	j	80005844 <sys_open+0x8c>
    itrunc(ip);
    8000595e:	8526                	mv	a0,s1
    80005960:	e97fd0ef          	jal	800037f6 <itrunc>
    80005964:	bf01                	j	80005874 <sys_open+0xbc>

0000000080005966 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005966:	7175                	addi	sp,sp,-144
    80005968:	e506                	sd	ra,136(sp)
    8000596a:	e122                	sd	s0,128(sp)
    8000596c:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000596e:	813fe0ef          	jal	80004180 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    80005972:	08000613          	li	a2,128
    80005976:	f7040593          	addi	a1,s0,-144
    8000597a:	4501                	li	a0,0
    8000597c:	9cafd0ef          	jal	80002b46 <argstr>
    80005980:	02054363          	bltz	a0,800059a6 <sys_mkdir+0x40>
    80005984:	4681                	li	a3,0
    80005986:	4601                	li	a2,0
    80005988:	4585                	li	a1,1
    8000598a:	f7040513          	addi	a0,s0,-144
    8000598e:	855ff0ef          	jal	800051e2 <create>
    80005992:	c911                	beqz	a0,800059a6 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005994:	fc9fd0ef          	jal	8000395c <iunlockput>
  end_op();
    80005998:	875fe0ef          	jal	8000420c <end_op>
  return 0;
    8000599c:	4501                	li	a0,0
}
    8000599e:	60aa                	ld	ra,136(sp)
    800059a0:	640a                	ld	s0,128(sp)
    800059a2:	6149                	addi	sp,sp,144
    800059a4:	8082                	ret
    end_op();
    800059a6:	867fe0ef          	jal	8000420c <end_op>
    return -1;
    800059aa:	557d                	li	a0,-1
    800059ac:	bfcd                	j	8000599e <sys_mkdir+0x38>

00000000800059ae <sys_mknod>:

uint64
sys_mknod(void)
{
    800059ae:	7135                	addi	sp,sp,-160
    800059b0:	ed06                	sd	ra,152(sp)
    800059b2:	e922                	sd	s0,144(sp)
    800059b4:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800059b6:	fcafe0ef          	jal	80004180 <begin_op>
  argint(1, &major);
    800059ba:	f6c40593          	addi	a1,s0,-148
    800059be:	4505                	li	a0,1
    800059c0:	94efd0ef          	jal	80002b0e <argint>
  argint(2, &minor);
    800059c4:	f6840593          	addi	a1,s0,-152
    800059c8:	4509                	li	a0,2
    800059ca:	944fd0ef          	jal	80002b0e <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800059ce:	08000613          	li	a2,128
    800059d2:	f7040593          	addi	a1,s0,-144
    800059d6:	4501                	li	a0,0
    800059d8:	96efd0ef          	jal	80002b46 <argstr>
    800059dc:	02054563          	bltz	a0,80005a06 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    800059e0:	f6841683          	lh	a3,-152(s0)
    800059e4:	f6c41603          	lh	a2,-148(s0)
    800059e8:	458d                	li	a1,3
    800059ea:	f7040513          	addi	a0,s0,-144
    800059ee:	ff4ff0ef          	jal	800051e2 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800059f2:	c911                	beqz	a0,80005a06 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800059f4:	f69fd0ef          	jal	8000395c <iunlockput>
  end_op();
    800059f8:	815fe0ef          	jal	8000420c <end_op>
  return 0;
    800059fc:	4501                	li	a0,0
}
    800059fe:	60ea                	ld	ra,152(sp)
    80005a00:	644a                	ld	s0,144(sp)
    80005a02:	610d                	addi	sp,sp,160
    80005a04:	8082                	ret
    end_op();
    80005a06:	807fe0ef          	jal	8000420c <end_op>
    return -1;
    80005a0a:	557d                	li	a0,-1
    80005a0c:	bfcd                	j	800059fe <sys_mknod+0x50>

0000000080005a0e <sys_chdir>:

uint64
sys_chdir(void)
{
    80005a0e:	7135                	addi	sp,sp,-160
    80005a10:	ed06                	sd	ra,152(sp)
    80005a12:	e922                	sd	s0,144(sp)
    80005a14:	e14a                	sd	s2,128(sp)
    80005a16:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005a18:	f67fb0ef          	jal	8000197e <myproc>
    80005a1c:	892a                	mv	s2,a0

  begin_op();
    80005a1e:	f62fe0ef          	jal	80004180 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    80005a22:	08000613          	li	a2,128
    80005a26:	f6040593          	addi	a1,s0,-160
    80005a2a:	4501                	li	a0,0
    80005a2c:	91afd0ef          	jal	80002b46 <argstr>
    80005a30:	04054363          	bltz	a0,80005a76 <sys_chdir+0x68>
    80005a34:	e526                	sd	s1,136(sp)
    80005a36:	f6040513          	addi	a0,s0,-160
    80005a3a:	d68fe0ef          	jal	80003fa2 <namei>
    80005a3e:	84aa                	mv	s1,a0
    80005a40:	c915                	beqz	a0,80005a74 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005a42:	c4ffd0ef          	jal	80003690 <ilock>
  if (ip->type != T_DIR) {
    80005a46:	04449703          	lh	a4,68(s1)
    80005a4a:	4785                	li	a5,1
    80005a4c:	02f71963          	bne	a4,a5,80005a7e <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005a50:	8526                	mv	a0,s1
    80005a52:	cfdfd0ef          	jal	8000374e <iunlock>
  iput(p->cwd);
    80005a56:	15093503          	ld	a0,336(s2)
    80005a5a:	e31fd0ef          	jal	8000388a <iput>
  end_op();
    80005a5e:	faefe0ef          	jal	8000420c <end_op>
  p->cwd = ip;
    80005a62:	14993823          	sd	s1,336(s2)
  return 0;
    80005a66:	4501                	li	a0,0
    80005a68:	64aa                	ld	s1,136(sp)
}
    80005a6a:	60ea                	ld	ra,152(sp)
    80005a6c:	644a                	ld	s0,144(sp)
    80005a6e:	690a                	ld	s2,128(sp)
    80005a70:	610d                	addi	sp,sp,160
    80005a72:	8082                	ret
    80005a74:	64aa                	ld	s1,136(sp)
    end_op();
    80005a76:	f96fe0ef          	jal	8000420c <end_op>
    return -1;
    80005a7a:	557d                	li	a0,-1
    80005a7c:	b7fd                	j	80005a6a <sys_chdir+0x5c>
    iunlockput(ip);
    80005a7e:	8526                	mv	a0,s1
    80005a80:	eddfd0ef          	jal	8000395c <iunlockput>
    end_op();
    80005a84:	f88fe0ef          	jal	8000420c <end_op>
    return -1;
    80005a88:	557d                	li	a0,-1
    80005a8a:	64aa                	ld	s1,136(sp)
    80005a8c:	bff9                	j	80005a6a <sys_chdir+0x5c>

0000000080005a8e <sys_exec>:

uint64
sys_exec(void)
{
    80005a8e:	7105                	addi	sp,sp,-480
    80005a90:	ef86                	sd	ra,472(sp)
    80005a92:	eba2                	sd	s0,464(sp)
    80005a94:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005a96:	e2840593          	addi	a1,s0,-472
    80005a9a:	4505                	li	a0,1
    80005a9c:	88efd0ef          	jal	80002b2a <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    80005aa0:	08000613          	li	a2,128
    80005aa4:	f3040593          	addi	a1,s0,-208
    80005aa8:	4501                	li	a0,0
    80005aaa:	89cfd0ef          	jal	80002b46 <argstr>
    80005aae:	87aa                	mv	a5,a0
    return -1;
    80005ab0:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005ab2:	0e07c063          	bltz	a5,80005b92 <sys_exec+0x104>
    80005ab6:	e7a6                	sd	s1,456(sp)
    80005ab8:	e3ca                	sd	s2,448(sp)
    80005aba:	ff4e                	sd	s3,440(sp)
    80005abc:	fb52                	sd	s4,432(sp)
    80005abe:	f756                	sd	s5,424(sp)
    80005ac0:	f35a                	sd	s6,416(sp)
    80005ac2:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005ac4:	e3040a13          	addi	s4,s0,-464
    80005ac8:	10000613          	li	a2,256
    80005acc:	4581                	li	a1,0
    80005ace:	8552                	mv	a0,s4
    80005ad0:	a3afb0ef          	jal	80000d0a <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    80005ad4:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005ad6:	89d2                	mv	s3,s4
    80005ad8:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005ada:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005ade:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    80005ae0:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005ae4:	00391513          	slli	a0,s2,0x3
    80005ae8:	85d6                	mv	a1,s5
    80005aea:	e2843783          	ld	a5,-472(s0)
    80005aee:	953e                	add	a0,a0,a5
    80005af0:	f93fc0ef          	jal	80002a82 <fetchaddr>
    80005af4:	02054663          	bltz	a0,80005b20 <sys_exec+0x92>
    if (uarg == 0) {
    80005af8:	e2043783          	ld	a5,-480(s0)
    80005afc:	c7a1                	beqz	a5,80005b44 <sys_exec+0xb6>
    argv[i] = kalloc();
    80005afe:	872fb0ef          	jal	80000b70 <kalloc>
    80005b02:	85aa                	mv	a1,a0
    80005b04:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    80005b08:	cd01                	beqz	a0,80005b20 <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005b0a:	865a                	mv	a2,s6
    80005b0c:	e2043503          	ld	a0,-480(s0)
    80005b10:	fbdfc0ef          	jal	80002acc <fetchstr>
    80005b14:	00054663          	bltz	a0,80005b20 <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    80005b18:	0905                	addi	s2,s2,1
    80005b1a:	09a1                	addi	s3,s3,8
    80005b1c:	fd7914e3          	bne	s2,s7,80005ae4 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b20:	100a0a13          	addi	s4,s4,256
    80005b24:	6088                	ld	a0,0(s1)
    80005b26:	cd31                	beqz	a0,80005b82 <sys_exec+0xf4>
    kfree(argv[i]);
    80005b28:	f61fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b2c:	04a1                	addi	s1,s1,8
    80005b2e:	ff449be3          	bne	s1,s4,80005b24 <sys_exec+0x96>
  return -1;
    80005b32:	557d                	li	a0,-1
    80005b34:	64be                	ld	s1,456(sp)
    80005b36:	691e                	ld	s2,448(sp)
    80005b38:	79fa                	ld	s3,440(sp)
    80005b3a:	7a5a                	ld	s4,432(sp)
    80005b3c:	7aba                	ld	s5,424(sp)
    80005b3e:	7b1a                	ld	s6,416(sp)
    80005b40:	6bfa                	ld	s7,408(sp)
    80005b42:	a881                	j	80005b92 <sys_exec+0x104>
      argv[i] = 0;
    80005b44:	0009079b          	sext.w	a5,s2
    80005b48:	e3040593          	addi	a1,s0,-464
    80005b4c:	078e                	slli	a5,a5,0x3
    80005b4e:	97ae                	add	a5,a5,a1
    80005b50:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005b54:	f3040513          	addi	a0,s0,-208
    80005b58:	a92ff0ef          	jal	80004dea <kexec>
    80005b5c:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b5e:	100a0a13          	addi	s4,s4,256
    80005b62:	6088                	ld	a0,0(s1)
    80005b64:	c511                	beqz	a0,80005b70 <sys_exec+0xe2>
    kfree(argv[i]);
    80005b66:	f23fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b6a:	04a1                	addi	s1,s1,8
    80005b6c:	ff449be3          	bne	s1,s4,80005b62 <sys_exec+0xd4>
  return ret;
    80005b70:	854a                	mv	a0,s2
    80005b72:	64be                	ld	s1,456(sp)
    80005b74:	691e                	ld	s2,448(sp)
    80005b76:	79fa                	ld	s3,440(sp)
    80005b78:	7a5a                	ld	s4,432(sp)
    80005b7a:	7aba                	ld	s5,424(sp)
    80005b7c:	7b1a                	ld	s6,416(sp)
    80005b7e:	6bfa                	ld	s7,408(sp)
    80005b80:	a809                	j	80005b92 <sys_exec+0x104>
  return -1;
    80005b82:	557d                	li	a0,-1
    80005b84:	64be                	ld	s1,456(sp)
    80005b86:	691e                	ld	s2,448(sp)
    80005b88:	79fa                	ld	s3,440(sp)
    80005b8a:	7a5a                	ld	s4,432(sp)
    80005b8c:	7aba                	ld	s5,424(sp)
    80005b8e:	7b1a                	ld	s6,416(sp)
    80005b90:	6bfa                	ld	s7,408(sp)
}
    80005b92:	60fe                	ld	ra,472(sp)
    80005b94:	645e                	ld	s0,464(sp)
    80005b96:	613d                	addi	sp,sp,480
    80005b98:	8082                	ret

0000000080005b9a <sys_pipe>:

uint64
sys_pipe(void)
{
    80005b9a:	7139                	addi	sp,sp,-64
    80005b9c:	fc06                	sd	ra,56(sp)
    80005b9e:	f822                	sd	s0,48(sp)
    80005ba0:	f426                	sd	s1,40(sp)
    80005ba2:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005ba4:	ddbfb0ef          	jal	8000197e <myproc>
    80005ba8:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005baa:	fd840593          	addi	a1,s0,-40
    80005bae:	4501                	li	a0,0
    80005bb0:	f7bfc0ef          	jal	80002b2a <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005bb4:	fc840593          	addi	a1,s0,-56
    80005bb8:	fd040513          	addi	a0,s0,-48
    80005bbc:	eaffe0ef          	jal	80004a6a <pipealloc>
    return -1;
    80005bc0:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005bc2:	0a054963          	bltz	a0,80005c74 <sys_pipe+0xda>
  fd0 = -1;
    80005bc6:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005bca:	fd043503          	ld	a0,-48(s0)
    80005bce:	dd4ff0ef          	jal	800051a2 <fdalloc>
    80005bd2:	fca42223          	sw	a0,-60(s0)
    80005bd6:	08054663          	bltz	a0,80005c62 <sys_pipe+0xc8>
    80005bda:	fc843503          	ld	a0,-56(s0)
    80005bde:	dc4ff0ef          	jal	800051a2 <fdalloc>
    80005be2:	fca42023          	sw	a0,-64(s0)
    80005be6:	06054463          	bltz	a0,80005c4e <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005bea:	4711                	li	a4,4
    80005bec:	fc440693          	addi	a3,s0,-60
    80005bf0:	fd843603          	ld	a2,-40(s0)
    80005bf4:	64ac                	ld	a1,72(s1)
    80005bf6:	68a8                	ld	a0,80(s1)
    80005bf8:	9c9fb0ef          	jal	800015c0 <copyout>
    80005bfc:	00054f63          	bltz	a0,80005c1a <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80005c00:	4711                	li	a4,4
    80005c02:	fc040693          	addi	a3,s0,-64
    80005c06:	fd843603          	ld	a2,-40(s0)
    80005c0a:	963a                	add	a2,a2,a4
    80005c0c:	64ac                	ld	a1,72(s1)
    80005c0e:	68a8                	ld	a0,80(s1)
    80005c10:	9b1fb0ef          	jal	800015c0 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005c14:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005c16:	04055f63          	bgez	a0,80005c74 <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    80005c1a:	fc442783          	lw	a5,-60(s0)
    80005c1e:	078e                	slli	a5,a5,0x3
    80005c20:	0d078793          	addi	a5,a5,208
    80005c24:	97a6                	add	a5,a5,s1
    80005c26:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005c2a:	fc042783          	lw	a5,-64(s0)
    80005c2e:	078e                	slli	a5,a5,0x3
    80005c30:	0d078793          	addi	a5,a5,208
    80005c34:	94be                	add	s1,s1,a5
    80005c36:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005c3a:	fd043503          	ld	a0,-48(s0)
    80005c3e:	9fdfe0ef          	jal	8000463a <fileclose>
    fileclose(wf);
    80005c42:	fc843503          	ld	a0,-56(s0)
    80005c46:	9f5fe0ef          	jal	8000463a <fileclose>
    return -1;
    80005c4a:	57fd                	li	a5,-1
    80005c4c:	a025                	j	80005c74 <sys_pipe+0xda>
    if (fd0 >= 0)
    80005c4e:	fc442783          	lw	a5,-60(s0)
    80005c52:	0007c863          	bltz	a5,80005c62 <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80005c56:	078e                	slli	a5,a5,0x3
    80005c58:	0d078793          	addi	a5,a5,208
    80005c5c:	97a6                	add	a5,a5,s1
    80005c5e:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005c62:	fd043503          	ld	a0,-48(s0)
    80005c66:	9d5fe0ef          	jal	8000463a <fileclose>
    fileclose(wf);
    80005c6a:	fc843503          	ld	a0,-56(s0)
    80005c6e:	9cdfe0ef          	jal	8000463a <fileclose>
    return -1;
    80005c72:	57fd                	li	a5,-1
}
    80005c74:	853e                	mv	a0,a5
    80005c76:	70e2                	ld	ra,56(sp)
    80005c78:	7442                	ld	s0,48(sp)
    80005c7a:	74a2                	ld	s1,40(sp)
    80005c7c:	6121                	addi	sp,sp,64
    80005c7e:	8082                	ret

0000000080005c80 <sys_fdinfo>:

/* MODULE 3: File Descriptor Info */
uint64
sys_fdinfo(void)
{
    80005c80:	7179                	addi	sp,sp,-48
    80005c82:	f406                	sd	ra,40(sp)
    80005c84:	f022                	sd	s0,32(sp)
    80005c86:	1800                	addi	s0,sp,48
  int fd;
  struct file *f;
  uint64 info_addr;

  argaddr(1, &info_addr);
    80005c88:	fd840593          	addi	a1,s0,-40
    80005c8c:	4505                	li	a0,1
    80005c8e:	e9dfc0ef          	jal	80002b2a <argaddr>
  if (info_addr == 0 || info_addr >= MAXVA)
    80005c92:	fd843703          	ld	a4,-40(s0)
    80005c96:	177d                	addi	a4,a4,-1
    80005c98:	f80007b7          	lui	a5,0xf8000
    80005c9c:	83e9                	srli	a5,a5,0x1a
    return -1;
    80005c9e:	557d                	li	a0,-1
  if (info_addr == 0 || info_addr >= MAXVA)
    80005ca0:	02e7e363          	bltu	a5,a4,80005cc6 <sys_fdinfo+0x46>

  if (argfd(0, &fd, &f) < 0)
    80005ca4:	fe040613          	addi	a2,s0,-32
    80005ca8:	fec40593          	addi	a1,s0,-20
    80005cac:	4501                	li	a0,0
    80005cae:	c9aff0ef          	jal	80005148 <argfd>
    80005cb2:	87aa                	mv	a5,a0
    return -1;
    80005cb4:	557d                	li	a0,-1
  if (argfd(0, &fd, &f) < 0)
    80005cb6:	0007c863          	bltz	a5,80005cc6 <sys_fdinfo+0x46>

  return fileinfo(f, info_addr);
    80005cba:	fd843583          	ld	a1,-40(s0)
    80005cbe:	fe043503          	ld	a0,-32(s0)
    80005cc2:	aabfe0ef          	jal	8000476c <fileinfo>
}
    80005cc6:	70a2                	ld	ra,40(sp)
    80005cc8:	7402                	ld	s0,32(sp)
    80005cca:	6145                	addi	sp,sp,48
    80005ccc:	8082                	ret

0000000080005cce <sys_chmod>:

/* MODULE 5: User IDs and File Permissions - chmod */
uint64
sys_chmod(void)
{
    80005cce:	7171                	addi	sp,sp,-176
    80005cd0:	f506                	sd	ra,168(sp)
    80005cd2:	f122                	sd	s0,160(sp)
    80005cd4:	e94a                	sd	s2,144(sp)
    80005cd6:	1900                	addi	s0,sp,176
  char path[MAXPATH];
  int mode;
  struct inode *ip;
  struct proc *p = myproc();
    80005cd8:	ca7fb0ef          	jal	8000197e <myproc>
    80005cdc:	892a                	mv	s2,a0

  if (argstr(0, path, MAXPATH) < 0)
    80005cde:	08000613          	li	a2,128
    80005ce2:	f6040593          	addi	a1,s0,-160
    80005ce6:	4501                	li	a0,0
    80005ce8:	e5ffc0ef          	jal	80002b46 <argstr>
    return -1;
    80005cec:	57fd                	li	a5,-1
  if (argstr(0, path, MAXPATH) < 0)
    80005cee:	04054963          	bltz	a0,80005d40 <sys_chmod+0x72>
    80005cf2:	ed26                	sd	s1,152(sp)
  argint(1, &mode);
    80005cf4:	f5c40593          	addi	a1,s0,-164
    80005cf8:	4505                	li	a0,1
    80005cfa:	e15fc0ef          	jal	80002b0e <argint>

  begin_op();
    80005cfe:	c82fe0ef          	jal	80004180 <begin_op>
  if ((ip = namei(path)) == 0) {
    80005d02:	f6040513          	addi	a0,s0,-160
    80005d06:	a9cfe0ef          	jal	80003fa2 <namei>
    80005d0a:	84aa                	mv	s1,a0
    80005d0c:	c121                	beqz	a0,80005d4c <sys_chmod+0x7e>
    end_op();
    return -1;
  }

  ilock(ip);
    80005d0e:	983fd0ef          	jal	80003690 <ilock>

  // Only the owner of the file or root (UID 0) may change its permissions
  if (p->uid != 0 && p->uid != ip->uid) {
    80005d12:	1a892783          	lw	a5,424(s2)
    80005d16:	c789                	beqz	a5,80005d20 <sys_chmod+0x52>
    80005d18:	05049703          	lh	a4,80(s1)
    80005d1c:	02f71d63          	bne	a4,a5,80005d56 <sys_chmod+0x88>
    iunlockput(ip);
    end_op();
    return -1;
  }

  ip->mode = (mode & 0777);
    80005d20:	f5c42783          	lw	a5,-164(s0)
    80005d24:	1ff7f793          	andi	a5,a5,511
    80005d28:	04f49923          	sh	a5,82(s1)
  iupdate(ip);
    80005d2c:	8526                	mv	a0,s1
    80005d2e:	89ffd0ef          	jal	800035cc <iupdate>

  iunlockput(ip);
    80005d32:	8526                	mv	a0,s1
    80005d34:	c29fd0ef          	jal	8000395c <iunlockput>
  end_op();
    80005d38:	cd4fe0ef          	jal	8000420c <end_op>
  return 0;
    80005d3c:	4781                	li	a5,0
    80005d3e:	64ea                	ld	s1,152(sp)
}
    80005d40:	853e                	mv	a0,a5
    80005d42:	70aa                	ld	ra,168(sp)
    80005d44:	740a                	ld	s0,160(sp)
    80005d46:	694a                	ld	s2,144(sp)
    80005d48:	614d                	addi	sp,sp,176
    80005d4a:	8082                	ret
    end_op();
    80005d4c:	cc0fe0ef          	jal	8000420c <end_op>
    return -1;
    80005d50:	57fd                	li	a5,-1
    80005d52:	64ea                	ld	s1,152(sp)
    80005d54:	b7f5                	j	80005d40 <sys_chmod+0x72>
    iunlockput(ip);
    80005d56:	8526                	mv	a0,s1
    80005d58:	c05fd0ef          	jal	8000395c <iunlockput>
    end_op();
    80005d5c:	cb0fe0ef          	jal	8000420c <end_op>
    return -1;
    80005d60:	57fd                	li	a5,-1
    80005d62:	64ea                	ld	s1,152(sp)
    80005d64:	bff1                	j	80005d40 <sys_chmod+0x72>
	...

0000000080005d70 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005d70:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005d72:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005d74:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005d76:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005d78:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80005d7a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80005d7c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005d7e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005d80:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005d82:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005d84:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005d86:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005d88:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80005d8a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80005d8c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005d8e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005d90:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005d92:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005d94:	bfdfc0ef          	jal	80002990 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005d98:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80005d9a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80005d9c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005d9e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005da0:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005da2:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005da4:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005da6:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005da8:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80005daa:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80005dac:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005dae:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005db0:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005db2:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005db4:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005db6:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005db8:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80005dba:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80005dbc:	10200073          	sret
    80005dc0:	0001                	nop
    80005dc2:	00000013          	nop
    80005dc6:	00000013          	nop
    80005dca:	00000013          	nop

0000000080005dce <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005dce:	1141                	addi	sp,sp,-16
    80005dd0:	e406                	sd	ra,8(sp)
    80005dd2:	e022                	sd	s0,0(sp)
    80005dd4:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005dd6:	0c000737          	lui	a4,0xc000
    80005dda:	4785                	li	a5,1
    80005ddc:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80005dde:	c35c                	sw	a5,4(a4)
}
    80005de0:	60a2                	ld	ra,8(sp)
    80005de2:	6402                	ld	s0,0(sp)
    80005de4:	0141                	addi	sp,sp,16
    80005de6:	8082                	ret

0000000080005de8 <plicinithart>:

void
plicinithart(void)
{
    80005de8:	1141                	addi	sp,sp,-16
    80005dea:	e406                	sd	ra,8(sp)
    80005dec:	e022                	sd	s0,0(sp)
    80005dee:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005df0:	b5bfb0ef          	jal	8000194a <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80005df4:	0085179b          	slliw	a5,a0,0x8
    80005df8:	0c002737          	lui	a4,0xc002
    80005dfc:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005e00:	97ba                	add	a5,a5,a4
    80005e02:	40200713          	li	a4,1026
    80005e06:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005e08:	00d5151b          	slliw	a0,a0,0xd
    80005e0c:	0c2017b7          	lui	a5,0xc201
    80005e10:	953e                	add	a0,a0,a5
    80005e12:	00052023          	sw	zero,0(a0)
}
    80005e16:	60a2                	ld	ra,8(sp)
    80005e18:	6402                	ld	s0,0(sp)
    80005e1a:	0141                	addi	sp,sp,16
    80005e1c:	8082                	ret

0000000080005e1e <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005e1e:	1141                	addi	sp,sp,-16
    80005e20:	e406                	sd	ra,8(sp)
    80005e22:	e022                	sd	s0,0(sp)
    80005e24:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005e26:	b25fb0ef          	jal	8000194a <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    80005e2a:	00d5151b          	slliw	a0,a0,0xd
    80005e2e:	0c2017b7          	lui	a5,0xc201
    80005e32:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005e34:	953e                	add	a0,a0,a5
    80005e36:	4108                	lw	a0,0(a0)
  return irq;
}
    80005e38:	60a2                	ld	ra,8(sp)
    80005e3a:	6402                	ld	s0,0(sp)
    80005e3c:	0141                	addi	sp,sp,16
    80005e3e:	8082                	ret

0000000080005e40 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005e40:	1101                	addi	sp,sp,-32
    80005e42:	ec06                	sd	ra,24(sp)
    80005e44:	e822                	sd	s0,16(sp)
    80005e46:	e426                	sd	s1,8(sp)
    80005e48:	1000                	addi	s0,sp,32
    80005e4a:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005e4c:	afffb0ef          	jal	8000194a <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005e50:	00d5179b          	slliw	a5,a0,0xd
    80005e54:	0c201737          	lui	a4,0xc201
    80005e58:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    80005e5a:	97ba                	add	a5,a5,a4
    80005e5c:	c384                	sw	s1,0(a5)
}
    80005e5e:	60e2                	ld	ra,24(sp)
    80005e60:	6442                	ld	s0,16(sp)
    80005e62:	64a2                	ld	s1,8(sp)
    80005e64:	6105                	addi	sp,sp,32
    80005e66:	8082                	ret

0000000080005e68 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005e68:	1141                	addi	sp,sp,-16
    80005e6a:	e406                	sd	ra,8(sp)
    80005e6c:	e022                	sd	s0,0(sp)
    80005e6e:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005e70:	479d                	li	a5,7
    80005e72:	04a7ca63          	blt	a5,a0,80005ec6 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005e76:	00020797          	auipc	a5,0x20
    80005e7a:	11278793          	addi	a5,a5,274 # 80025f88 <disk>
    80005e7e:	97aa                	add	a5,a5,a0
    80005e80:	0187c783          	lbu	a5,24(a5)
    80005e84:	e7b9                	bnez	a5,80005ed2 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005e86:	00451693          	slli	a3,a0,0x4
    80005e8a:	00020797          	auipc	a5,0x20
    80005e8e:	0fe78793          	addi	a5,a5,254 # 80025f88 <disk>
    80005e92:	6398                	ld	a4,0(a5)
    80005e94:	9736                	add	a4,a4,a3
    80005e96:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005e9a:	6398                	ld	a4,0(a5)
    80005e9c:	9736                	add	a4,a4,a3
    80005e9e:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005ea2:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005ea6:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005eaa:	97aa                	add	a5,a5,a0
    80005eac:	4705                	li	a4,1
    80005eae:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005eb2:	00020517          	auipc	a0,0x20
    80005eb6:	0ee50513          	addi	a0,a0,238 # 80025fa0 <disk+0x18>
    80005eba:	9a6fc0ef          	jal	80002060 <wakeup>
}
    80005ebe:	60a2                	ld	ra,8(sp)
    80005ec0:	6402                	ld	s0,0(sp)
    80005ec2:	0141                	addi	sp,sp,16
    80005ec4:	8082                	ret
    panic("free_desc 1");
    80005ec6:	00002517          	auipc	a0,0x2
    80005eca:	77250513          	addi	a0,a0,1906 # 80008638 <etext+0x638>
    80005ece:	989fa0ef          	jal	80000856 <panic>
    panic("free_desc 2");
    80005ed2:	00002517          	auipc	a0,0x2
    80005ed6:	77650513          	addi	a0,a0,1910 # 80008648 <etext+0x648>
    80005eda:	97dfa0ef          	jal	80000856 <panic>

0000000080005ede <virtio_disk_init>:
{
    80005ede:	1101                	addi	sp,sp,-32
    80005ee0:	ec06                	sd	ra,24(sp)
    80005ee2:	e822                	sd	s0,16(sp)
    80005ee4:	e426                	sd	s1,8(sp)
    80005ee6:	e04a                	sd	s2,0(sp)
    80005ee8:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005eea:	00002597          	auipc	a1,0x2
    80005eee:	76e58593          	addi	a1,a1,1902 # 80008658 <etext+0x658>
    80005ef2:	00020517          	auipc	a0,0x20
    80005ef6:	1be50513          	addi	a0,a0,446 # 800260b0 <disk+0x128>
    80005efa:	cd1fa0ef          	jal	80000bca <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005efe:	100017b7          	lui	a5,0x10001
    80005f02:	4398                	lw	a4,0(a5)
    80005f04:	2701                	sext.w	a4,a4
    80005f06:	747277b7          	lui	a5,0x74727
    80005f0a:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005f0e:	14f71863          	bne	a4,a5,8000605e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f12:	100017b7          	lui	a5,0x10001
    80005f16:	43dc                	lw	a5,4(a5)
    80005f18:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005f1a:	4709                	li	a4,2
    80005f1c:	14e79163          	bne	a5,a4,8000605e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f20:	100017b7          	lui	a5,0x10001
    80005f24:	479c                	lw	a5,8(a5)
    80005f26:	2781                	sext.w	a5,a5
    80005f28:	12e79b63          	bne	a5,a4,8000605e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005f2c:	100017b7          	lui	a5,0x10001
    80005f30:	47d8                	lw	a4,12(a5)
    80005f32:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f34:	554d47b7          	lui	a5,0x554d4
    80005f38:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005f3c:	12f71163          	bne	a4,a5,8000605e <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f40:	100017b7          	lui	a5,0x10001
    80005f44:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f48:	4705                	li	a4,1
    80005f4a:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f4c:	470d                	li	a4,3
    80005f4e:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005f50:	10001737          	lui	a4,0x10001
    80005f54:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005f56:	c7ffe6b7          	lui	a3,0xc7ffe
    80005f5a:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fd71af>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005f5e:	8f75                	and	a4,a4,a3
    80005f60:	100016b7          	lui	a3,0x10001
    80005f64:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f66:	472d                	li	a4,11
    80005f68:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f6a:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005f6e:	439c                	lw	a5,0(a5)
    80005f70:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005f74:	8ba1                	andi	a5,a5,8
    80005f76:	0e078a63          	beqz	a5,8000606a <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005f7a:	100017b7          	lui	a5,0x10001
    80005f7e:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005f82:	43fc                	lw	a5,68(a5)
    80005f84:	2781                	sext.w	a5,a5
    80005f86:	0e079863          	bnez	a5,80006076 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005f8a:	100017b7          	lui	a5,0x10001
    80005f8e:	5bdc                	lw	a5,52(a5)
    80005f90:	2781                	sext.w	a5,a5
  if (max == 0)
    80005f92:	0e078863          	beqz	a5,80006082 <virtio_disk_init+0x1a4>
  if (max < NUM)
    80005f96:	471d                	li	a4,7
    80005f98:	0ef77b63          	bgeu	a4,a5,8000608e <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80005f9c:	bd5fa0ef          	jal	80000b70 <kalloc>
    80005fa0:	00020497          	auipc	s1,0x20
    80005fa4:	fe848493          	addi	s1,s1,-24 # 80025f88 <disk>
    80005fa8:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005faa:	bc7fa0ef          	jal	80000b70 <kalloc>
    80005fae:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80005fb0:	bc1fa0ef          	jal	80000b70 <kalloc>
    80005fb4:	87aa                	mv	a5,a0
    80005fb6:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80005fb8:	6088                	ld	a0,0(s1)
    80005fba:	0e050063          	beqz	a0,8000609a <virtio_disk_init+0x1bc>
    80005fbe:	00020717          	auipc	a4,0x20
    80005fc2:	fd273703          	ld	a4,-46(a4) # 80025f90 <disk+0x8>
    80005fc6:	cb71                	beqz	a4,8000609a <virtio_disk_init+0x1bc>
    80005fc8:	cbe9                	beqz	a5,8000609a <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80005fca:	6605                	lui	a2,0x1
    80005fcc:	4581                	li	a1,0
    80005fce:	d3dfa0ef          	jal	80000d0a <memset>
  memset(disk.avail, 0, PGSIZE);
    80005fd2:	00020497          	auipc	s1,0x20
    80005fd6:	fb648493          	addi	s1,s1,-74 # 80025f88 <disk>
    80005fda:	6605                	lui	a2,0x1
    80005fdc:	4581                	li	a1,0
    80005fde:	6488                	ld	a0,8(s1)
    80005fe0:	d2bfa0ef          	jal	80000d0a <memset>
  memset(disk.used, 0, PGSIZE);
    80005fe4:	6605                	lui	a2,0x1
    80005fe6:	4581                	li	a1,0
    80005fe8:	6888                	ld	a0,16(s1)
    80005fea:	d21fa0ef          	jal	80000d0a <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005fee:	100017b7          	lui	a5,0x10001
    80005ff2:	4721                	li	a4,8
    80005ff4:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005ff6:	4098                	lw	a4,0(s1)
    80005ff8:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005ffc:	40d8                	lw	a4,4(s1)
    80005ffe:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80006002:	649c                	ld	a5,8(s1)
    80006004:	0007869b          	sext.w	a3,a5
    80006008:	10001737          	lui	a4,0x10001
    8000600c:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80006010:	9781                	srai	a5,a5,0x20
    80006012:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80006016:	689c                	ld	a5,16(s1)
    80006018:	0007869b          	sext.w	a3,a5
    8000601c:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80006020:	9781                	srai	a5,a5,0x20
    80006022:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80006026:	4785                	li	a5,1
    80006028:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    8000602a:	00f48c23          	sb	a5,24(s1)
    8000602e:	00f48ca3          	sb	a5,25(s1)
    80006032:	00f48d23          	sb	a5,26(s1)
    80006036:	00f48da3          	sb	a5,27(s1)
    8000603a:	00f48e23          	sb	a5,28(s1)
    8000603e:	00f48ea3          	sb	a5,29(s1)
    80006042:	00f48f23          	sb	a5,30(s1)
    80006046:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    8000604a:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    8000604e:	07272823          	sw	s2,112(a4)
}
    80006052:	60e2                	ld	ra,24(sp)
    80006054:	6442                	ld	s0,16(sp)
    80006056:	64a2                	ld	s1,8(sp)
    80006058:	6902                	ld	s2,0(sp)
    8000605a:	6105                	addi	sp,sp,32
    8000605c:	8082                	ret
    panic("could not find virtio disk");
    8000605e:	00002517          	auipc	a0,0x2
    80006062:	60a50513          	addi	a0,a0,1546 # 80008668 <etext+0x668>
    80006066:	ff0fa0ef          	jal	80000856 <panic>
    panic("virtio disk FEATURES_OK unset");
    8000606a:	00002517          	auipc	a0,0x2
    8000606e:	61e50513          	addi	a0,a0,1566 # 80008688 <etext+0x688>
    80006072:	fe4fa0ef          	jal	80000856 <panic>
    panic("virtio disk should not be ready");
    80006076:	00002517          	auipc	a0,0x2
    8000607a:	63250513          	addi	a0,a0,1586 # 800086a8 <etext+0x6a8>
    8000607e:	fd8fa0ef          	jal	80000856 <panic>
    panic("virtio disk has no queue 0");
    80006082:	00002517          	auipc	a0,0x2
    80006086:	64650513          	addi	a0,a0,1606 # 800086c8 <etext+0x6c8>
    8000608a:	fccfa0ef          	jal	80000856 <panic>
    panic("virtio disk max queue too short");
    8000608e:	00002517          	auipc	a0,0x2
    80006092:	65a50513          	addi	a0,a0,1626 # 800086e8 <etext+0x6e8>
    80006096:	fc0fa0ef          	jal	80000856 <panic>
    panic("virtio disk kalloc");
    8000609a:	00002517          	auipc	a0,0x2
    8000609e:	66e50513          	addi	a0,a0,1646 # 80008708 <etext+0x708>
    800060a2:	fb4fa0ef          	jal	80000856 <panic>

00000000800060a6 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800060a6:	711d                	addi	sp,sp,-96
    800060a8:	ec86                	sd	ra,88(sp)
    800060aa:	e8a2                	sd	s0,80(sp)
    800060ac:	e4a6                	sd	s1,72(sp)
    800060ae:	e0ca                	sd	s2,64(sp)
    800060b0:	fc4e                	sd	s3,56(sp)
    800060b2:	f852                	sd	s4,48(sp)
    800060b4:	f456                	sd	s5,40(sp)
    800060b6:	f05a                	sd	s6,32(sp)
    800060b8:	ec5e                	sd	s7,24(sp)
    800060ba:	e862                	sd	s8,16(sp)
    800060bc:	1080                	addi	s0,sp,96
    800060be:	89aa                	mv	s3,a0
    800060c0:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800060c2:	00c52b83          	lw	s7,12(a0)
    800060c6:	001b9b9b          	slliw	s7,s7,0x1
    800060ca:	1b82                	slli	s7,s7,0x20
    800060cc:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    800060d0:	00020517          	auipc	a0,0x20
    800060d4:	fe050513          	addi	a0,a0,-32 # 800260b0 <disk+0x128>
    800060d8:	b73fa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < NUM; i++) {
    800060dc:	44a1                	li	s1,8
      disk.free[i] = 0;
    800060de:	00020a97          	auipc	s5,0x20
    800060e2:	eaaa8a93          	addi	s5,s5,-342 # 80025f88 <disk>
  for (int i = 0; i < 3; i++) {
    800060e6:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    800060e8:	5c7d                	li	s8,-1
    800060ea:	a8a5                	j	80006162 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    800060ec:	00fa8733          	add	a4,s5,a5
    800060f0:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    800060f4:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    800060f6:	0207c563          	bltz	a5,80006120 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    800060fa:	2905                	addiw	s2,s2,1
    800060fc:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    800060fe:	07490663          	beq	s2,s4,8000616a <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    80006102:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80006104:	00020717          	auipc	a4,0x20
    80006108:	e8470713          	addi	a4,a4,-380 # 80025f88 <disk>
    8000610c:	4781                	li	a5,0
    if (disk.free[i]) {
    8000610e:	01874683          	lbu	a3,24(a4)
    80006112:	fee9                	bnez	a3,800060ec <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    80006114:	2785                	addiw	a5,a5,1
    80006116:	0705                	addi	a4,a4,1
    80006118:	fe979be3          	bne	a5,s1,8000610e <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    8000611c:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80006120:	01205d63          	blez	s2,8000613a <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80006124:	fa042503          	lw	a0,-96(s0)
    80006128:	d41ff0ef          	jal	80005e68 <free_desc>
      for (int j = 0; j < i; j++)
    8000612c:	4785                	li	a5,1
    8000612e:	0127d663          	bge	a5,s2,8000613a <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80006132:	fa442503          	lw	a0,-92(s0)
    80006136:	d33ff0ef          	jal	80005e68 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    8000613a:	00020517          	auipc	a0,0x20
    8000613e:	e6650513          	addi	a0,a0,-410 # 80025fa0 <disk+0x18>
    80006142:	eb3fb0ef          	jal	80001ff4 <sleep_prepare>
    release(&disk.vdisk_lock);
    80006146:	00020517          	auipc	a0,0x20
    8000614a:	f6a50513          	addi	a0,a0,-150 # 800260b0 <disk+0x128>
    8000614e:	b85fa0ef          	jal	80000cd2 <release>
    sleep();
    80006152:	edffb0ef          	jal	80002030 <sleep>
    acquire(&disk.vdisk_lock);
    80006156:	00020517          	auipc	a0,0x20
    8000615a:	f5a50513          	addi	a0,a0,-166 # 800260b0 <disk+0x128>
    8000615e:	aedfa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < 3; i++) {
    80006162:	fa040613          	addi	a2,s0,-96
    80006166:	4901                	li	s2,0
    80006168:	bf69                	j	80006102 <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000616a:	fa042503          	lw	a0,-96(s0)
    8000616e:	00451693          	slli	a3,a0,0x4

  if (write)
    80006172:	00020797          	auipc	a5,0x20
    80006176:	e1678793          	addi	a5,a5,-490 # 80025f88 <disk>
    8000617a:	00451713          	slli	a4,a0,0x4
    8000617e:	0a070713          	addi	a4,a4,160
    80006182:	973e                	add	a4,a4,a5
    80006184:	01603633          	snez	a2,s6
    80006188:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    8000618a:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    8000618e:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80006192:	6398                	ld	a4,0(a5)
    80006194:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006196:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    8000619a:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    8000619c:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    8000619e:	6390                	ld	a2,0(a5)
    800061a0:	00d60833          	add	a6,a2,a3
    800061a4:	4741                	li	a4,16
    800061a6:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800061aa:	4585                	li	a1,1
    800061ac:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    800061b0:	fa442703          	lw	a4,-92(s0)
    800061b4:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64)b->data;
    800061b8:	0712                	slli	a4,a4,0x4
    800061ba:	963a                	add	a2,a2,a4
    800061bc:	05898813          	addi	a6,s3,88
    800061c0:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    800061c4:	0007b883          	ld	a7,0(a5)
    800061c8:	9746                	add	a4,a4,a7
    800061ca:	40000613          	li	a2,1024
    800061ce:	c710                	sw	a2,8(a4)
  if (write)
    800061d0:	001b3613          	seqz	a2,s6
    800061d4:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800061d8:	8e4d                	or	a2,a2,a1
    800061da:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    800061de:	fa842603          	lw	a2,-88(s0)
    800061e2:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    800061e6:	00451813          	slli	a6,a0,0x4
    800061ea:	02080813          	addi	a6,a6,32
    800061ee:	983e                	add	a6,a6,a5
    800061f0:	577d                	li	a4,-1
    800061f2:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    800061f6:	0612                	slli	a2,a2,0x4
    800061f8:	98b2                	add	a7,a7,a2
    800061fa:	03068713          	addi	a4,a3,48
    800061fe:	973e                	add	a4,a4,a5
    80006200:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80006204:	6398                	ld	a4,0(a5)
    80006206:	9732                	add	a4,a4,a2
    80006208:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    8000620a:	4689                	li	a3,2
    8000620c:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80006210:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80006214:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80006218:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    8000621c:	6794                	ld	a3,8(a5)
    8000621e:	0026d703          	lhu	a4,2(a3)
    80006222:	8b1d                	andi	a4,a4,7
    80006224:	0706                	slli	a4,a4,0x1
    80006226:	96ba                	add	a3,a3,a4
    80006228:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    8000622c:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80006230:	6798                	ld	a4,8(a5)
    80006232:	00275783          	lhu	a5,2(a4)
    80006236:	2785                	addiw	a5,a5,1
    80006238:	00f71123          	sh	a5,2(a4)
    8000623c:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80006240:	100017b7          	lui	a5,0x10001
    80006244:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80006248:	0049a783          	lw	a5,4(s3)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    8000624c:	00020497          	auipc	s1,0x20
    80006250:	e6448493          	addi	s1,s1,-412 # 800260b0 <disk+0x128>
  while (b->disk == 1) {
    80006254:	892e                	mv	s2,a1
    80006256:	02b79163          	bne	a5,a1,80006278 <virtio_disk_rw+0x1d2>
    sleep_prepare(b);
    8000625a:	854e                	mv	a0,s3
    8000625c:	d99fb0ef          	jal	80001ff4 <sleep_prepare>
    release(&disk.vdisk_lock);
    80006260:	8526                	mv	a0,s1
    80006262:	a71fa0ef          	jal	80000cd2 <release>
    sleep();
    80006266:	dcbfb0ef          	jal	80002030 <sleep>
    acquire(&disk.vdisk_lock);
    8000626a:	8526                	mv	a0,s1
    8000626c:	9dffa0ef          	jal	80000c4a <acquire>
  while (b->disk == 1) {
    80006270:	0049a783          	lw	a5,4(s3)
    80006274:	ff2783e3          	beq	a5,s2,8000625a <virtio_disk_rw+0x1b4>
  }

  disk.info[idx[0]].b = 0;
    80006278:	fa042903          	lw	s2,-96(s0)
    8000627c:	00491713          	slli	a4,s2,0x4
    80006280:	02070713          	addi	a4,a4,32
    80006284:	00020797          	auipc	a5,0x20
    80006288:	d0478793          	addi	a5,a5,-764 # 80025f88 <disk>
    8000628c:	97ba                	add	a5,a5,a4
    8000628e:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80006292:	00020997          	auipc	s3,0x20
    80006296:	cf698993          	addi	s3,s3,-778 # 80025f88 <disk>
    8000629a:	00491713          	slli	a4,s2,0x4
    8000629e:	0009b783          	ld	a5,0(s3)
    800062a2:	97ba                	add	a5,a5,a4
    800062a4:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    800062a8:	854a                	mv	a0,s2
    800062aa:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    800062ae:	bbbff0ef          	jal	80005e68 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    800062b2:	8885                	andi	s1,s1,1
    800062b4:	f0fd                	bnez	s1,8000629a <virtio_disk_rw+0x1f4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    800062b6:	00020517          	auipc	a0,0x20
    800062ba:	dfa50513          	addi	a0,a0,-518 # 800260b0 <disk+0x128>
    800062be:	a15fa0ef          	jal	80000cd2 <release>
}
    800062c2:	60e6                	ld	ra,88(sp)
    800062c4:	6446                	ld	s0,80(sp)
    800062c6:	64a6                	ld	s1,72(sp)
    800062c8:	6906                	ld	s2,64(sp)
    800062ca:	79e2                	ld	s3,56(sp)
    800062cc:	7a42                	ld	s4,48(sp)
    800062ce:	7aa2                	ld	s5,40(sp)
    800062d0:	7b02                	ld	s6,32(sp)
    800062d2:	6be2                	ld	s7,24(sp)
    800062d4:	6c42                	ld	s8,16(sp)
    800062d6:	6125                	addi	sp,sp,96
    800062d8:	8082                	ret

00000000800062da <virtio_disk_intr>:

void
virtio_disk_intr()
{
    800062da:	1101                	addi	sp,sp,-32
    800062dc:	ec06                	sd	ra,24(sp)
    800062de:	e822                	sd	s0,16(sp)
    800062e0:	e426                	sd	s1,8(sp)
    800062e2:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    800062e4:	00020497          	auipc	s1,0x20
    800062e8:	ca448493          	addi	s1,s1,-860 # 80025f88 <disk>
    800062ec:	00020517          	auipc	a0,0x20
    800062f0:	dc450513          	addi	a0,a0,-572 # 800260b0 <disk+0x128>
    800062f4:	957fa0ef          	jal	80000c4a <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    800062f8:	100017b7          	lui	a5,0x10001
    800062fc:	53bc                	lw	a5,96(a5)
    800062fe:	8b8d                	andi	a5,a5,3
    80006300:	10001737          	lui	a4,0x10001
    80006304:	d37c                	sw	a5,100(a4)
    80006306:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    8000630a:	689c                	ld	a5,16(s1)
    8000630c:	0204d703          	lhu	a4,32(s1)
    80006310:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80006314:	04f70863          	beq	a4,a5,80006364 <virtio_disk_intr+0x8a>
    80006318:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    8000631c:	6898                	ld	a4,16(s1)
    8000631e:	0204d783          	lhu	a5,32(s1)
    80006322:	8b9d                	andi	a5,a5,7
    80006324:	078e                	slli	a5,a5,0x3
    80006326:	97ba                	add	a5,a5,a4
    80006328:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    8000632a:	00479713          	slli	a4,a5,0x4
    8000632e:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    80006332:	9726                	add	a4,a4,s1
    80006334:	01074703          	lbu	a4,16(a4)
    80006338:	e329                	bnez	a4,8000637a <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    8000633a:	0792                	slli	a5,a5,0x4
    8000633c:	02078793          	addi	a5,a5,32
    80006340:	97a6                	add	a5,a5,s1
    80006342:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    80006344:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80006348:	d19fb0ef          	jal	80002060 <wakeup>

    disk.used_idx += 1;
    8000634c:	0204d783          	lhu	a5,32(s1)
    80006350:	2785                	addiw	a5,a5,1
    80006352:	17c2                	slli	a5,a5,0x30
    80006354:	93c1                	srli	a5,a5,0x30
    80006356:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    8000635a:	6898                	ld	a4,16(s1)
    8000635c:	00275703          	lhu	a4,2(a4)
    80006360:	faf71ce3          	bne	a4,a5,80006318 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80006364:	00020517          	auipc	a0,0x20
    80006368:	d4c50513          	addi	a0,a0,-692 # 800260b0 <disk+0x128>
    8000636c:	967fa0ef          	jal	80000cd2 <release>
}
    80006370:	60e2                	ld	ra,24(sp)
    80006372:	6442                	ld	s0,16(sp)
    80006374:	64a2                	ld	s1,8(sp)
    80006376:	6105                	addi	sp,sp,32
    80006378:	8082                	ret
      panic("virtio_disk_intr status");
    8000637a:	00002517          	auipc	a0,0x2
    8000637e:	3a650513          	addi	a0,a0,934 # 80008720 <etext+0x720>
    80006382:	cd4fa0ef          	jal	80000856 <panic>

0000000080006386 <shminit>:
  struct shm_segment segments[NSHM];
} shmtab;

void
shminit(void)
{
    80006386:	1141                	addi	sp,sp,-16
    80006388:	e406                	sd	ra,8(sp)
    8000638a:	e022                	sd	s0,0(sp)
    8000638c:	0800                	addi	s0,sp,16
  initlock(&shmtab.lock, "shmtab");
    8000638e:	00002597          	auipc	a1,0x2
    80006392:	3aa58593          	addi	a1,a1,938 # 80008738 <etext+0x738>
    80006396:	00020517          	auipc	a0,0x20
    8000639a:	d3250513          	addi	a0,a0,-718 # 800260c8 <shmtab>
    8000639e:	82dfa0ef          	jal	80000bca <initlock>
  for (int i = 0; i < NSHM; i++) {
    800063a2:	00020797          	auipc	a5,0x20
    800063a6:	d3e78793          	addi	a5,a5,-706 # 800260e0 <shmtab+0x18>
    800063aa:	4701                	li	a4,0
    800063ac:	46c1                	li	a3,16
    shmtab.segments[i].valid = 0;
    800063ae:	0007a023          	sw	zero,0(a5)
    shmtab.segments[i].key = 0;
    800063b2:	0007a223          	sw	zero,4(a5)
    shmtab.segments[i].shmid = i;
    800063b6:	c798                	sw	a4,8(a5)
    shmtab.segments[i].size = 0;
    800063b8:	0007b823          	sd	zero,16(a5)
    shmtab.segments[i].frame = 0;
    800063bc:	0007bc23          	sd	zero,24(a5)
    shmtab.segments[i].refcount = 0;
    800063c0:	0207a023          	sw	zero,32(a5)
  for (int i = 0; i < NSHM; i++) {
    800063c4:	2705                	addiw	a4,a4,1
    800063c6:	02878793          	addi	a5,a5,40
    800063ca:	fed712e3          	bne	a4,a3,800063ae <shminit+0x28>
  }
}
    800063ce:	60a2                	ld	ra,8(sp)
    800063d0:	6402                	ld	s0,0(sp)
    800063d2:	0141                	addi	sp,sp,16
    800063d4:	8082                	ret

00000000800063d6 <kshmget>:

int
kshmget(int key, int size)
{
    800063d6:	7179                	addi	sp,sp,-48
    800063d8:	f406                	sd	ra,40(sp)
    800063da:	f022                	sd	s0,32(sp)
    800063dc:	ec26                	sd	s1,24(sp)
    800063de:	1800                	addi	s0,sp,48
  if (key <= 0 || size <= 0 || size > SHM_MAX_SIZE)
    800063e0:	fff5871b          	addiw	a4,a1,-1
    800063e4:	6785                	lui	a5,0x1
    800063e6:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800063e8:	10e7ea63          	bltu	a5,a4,800064fc <kshmget+0x126>
    800063ec:	e84a                	sd	s2,16(sp)
    800063ee:	892a                	mv	s2,a0
    800063f0:	84ae                	mv	s1,a1
    800063f2:	10a05463          	blez	a0,800064fa <kshmget+0x124>
    return -1;

  acquire(&shmtab.lock);
    800063f6:	00020517          	auipc	a0,0x20
    800063fa:	cd250513          	addi	a0,a0,-814 # 800260c8 <shmtab>
    800063fe:	84dfa0ef          	jal	80000c4a <acquire>

  // Check if segment with key already exists
  for (int i = 0; i < NSHM; i++) {
    80006402:	00020617          	auipc	a2,0x20
    80006406:	cde60613          	addi	a2,a2,-802 # 800260e0 <shmtab+0x18>
  acquire(&shmtab.lock);
    8000640a:	87b2                	mv	a5,a2
  for (int i = 0; i < NSHM; i++) {
    8000640c:	4701                	li	a4,0
    8000640e:	4841                	li	a6,16
    80006410:	a839                	j	8000642e <kshmget+0x58>
      if (size <= shmtab.segments[i].size) {
        int id = shmtab.segments[i].shmid;
        release(&shmtab.lock);
        return id;
      } else {
        release(&shmtab.lock);
    80006412:	00020517          	auipc	a0,0x20
    80006416:	cb650513          	addi	a0,a0,-842 # 800260c8 <shmtab>
    8000641a:	8b9fa0ef          	jal	80000cd2 <release>
        return -1; // Requested size exceeds existing segment size
    8000641e:	54fd                	li	s1,-1
    80006420:	6942                	ld	s2,16(sp)
    80006422:	a865                	j	800064da <kshmget+0x104>
  for (int i = 0; i < NSHM; i++) {
    80006424:	2705                	addiw	a4,a4,1
    80006426:	02878793          	addi	a5,a5,40
    8000642a:	03070e63          	beq	a4,a6,80006466 <kshmget+0x90>
    if (shmtab.segments[i].valid && shmtab.segments[i].key == key) {
    8000642e:	4394                	lw	a3,0(a5)
    80006430:	daf5                	beqz	a3,80006424 <kshmget+0x4e>
    80006432:	43d4                	lw	a3,4(a5)
    80006434:	ff2698e3          	bne	a3,s2,80006424 <kshmget+0x4e>
      if (size <= shmtab.segments[i].size) {
    80006438:	00271793          	slli	a5,a4,0x2
    8000643c:	97ba                	add	a5,a5,a4
    8000643e:	078e                	slli	a5,a5,0x3
    80006440:	00020697          	auipc	a3,0x20
    80006444:	c8868693          	addi	a3,a3,-888 # 800260c8 <shmtab>
    80006448:	97b6                	add	a5,a5,a3
    8000644a:	779c                	ld	a5,40(a5)
    8000644c:	fc97e3e3          	bltu	a5,s1,80006412 <kshmget+0x3c>
        int id = shmtab.segments[i].shmid;
    80006450:	00271793          	slli	a5,a4,0x2
    80006454:	97ba                	add	a5,a5,a4
    80006456:	078e                	slli	a5,a5,0x3
    80006458:	97b6                	add	a5,a5,a3
    8000645a:	5384                	lw	s1,32(a5)
        release(&shmtab.lock);
    8000645c:	8536                	mv	a0,a3
    8000645e:	875fa0ef          	jal	80000cd2 <release>
        return id;
    80006462:	6942                	ld	s2,16(sp)
    80006464:	a89d                	j	800064da <kshmget+0x104>
    }
  }

  // Find a free slot
  int free_idx = -1;
  for (int i = 0; i < NSHM; i++) {
    80006466:	4481                	li	s1,0
    80006468:	4741                	li	a4,16
    if (!shmtab.segments[i].valid) {
    8000646a:	421c                	lw	a5,0(a2)
    8000646c:	cf99                	beqz	a5,8000648a <kshmget+0xb4>
  for (int i = 0; i < NSHM; i++) {
    8000646e:	2485                	addiw	s1,s1,1
    80006470:	02860613          	addi	a2,a2,40
    80006474:	fee49be3          	bne	s1,a4,8000646a <kshmget+0x94>
      break;
    }
  }

  if (free_idx == -1) {
    release(&shmtab.lock);
    80006478:	00020517          	auipc	a0,0x20
    8000647c:	c5050513          	addi	a0,a0,-944 # 800260c8 <shmtab>
    80006480:	853fa0ef          	jal	80000cd2 <release>
    return -1; // Shared memory table full
    80006484:	54fd                	li	s1,-1
    80006486:	6942                	ld	s2,16(sp)
    80006488:	a889                	j	800064da <kshmget+0x104>
  if (free_idx == -1) {
    8000648a:	57fd                	li	a5,-1
    8000648c:	fef486e3          	beq	s1,a5,80006478 <kshmget+0xa2>
    80006490:	e44e                	sd	s3,8(sp)
  }

  // Allocate a physical page frame
  void *frame = kalloc();
    80006492:	edefa0ef          	jal	80000b70 <kalloc>
    80006496:	89aa                	mv	s3,a0
  if (frame == 0) {
    80006498:	c539                	beqz	a0,800064e6 <kshmget+0x110>
    release(&shmtab.lock);
    return -1; // Out of physical memory
  }

  memset(frame, 0, PGSIZE);
    8000649a:	6605                	lui	a2,0x1
    8000649c:	4581                	li	a1,0
    8000649e:	86dfa0ef          	jal	80000d0a <memset>

  shmtab.segments[free_idx].valid = 1;
    800064a2:	00249713          	slli	a4,s1,0x2
    800064a6:	9726                	add	a4,a4,s1
    800064a8:	070e                	slli	a4,a4,0x3
    800064aa:	00020797          	auipc	a5,0x20
    800064ae:	c1e78793          	addi	a5,a5,-994 # 800260c8 <shmtab>
    800064b2:	97ba                	add	a5,a5,a4
    800064b4:	4705                	li	a4,1
    800064b6:	cf98                	sw	a4,24(a5)
  shmtab.segments[free_idx].key = key;
    800064b8:	0127ae23          	sw	s2,28(a5)
  shmtab.segments[free_idx].shmid = free_idx;
    800064bc:	d384                	sw	s1,32(a5)
  shmtab.segments[free_idx].size = PGSIZE;
    800064be:	6705                	lui	a4,0x1
    800064c0:	f798                	sd	a4,40(a5)
  shmtab.segments[free_idx].frame = frame;
    800064c2:	0337b823          	sd	s3,48(a5)
  shmtab.segments[free_idx].refcount = 0;
    800064c6:	0207ac23          	sw	zero,56(a5)

  release(&shmtab.lock);
    800064ca:	00020517          	auipc	a0,0x20
    800064ce:	bfe50513          	addi	a0,a0,-1026 # 800260c8 <shmtab>
    800064d2:	801fa0ef          	jal	80000cd2 <release>
  return free_idx;
    800064d6:	6942                	ld	s2,16(sp)
    800064d8:	69a2                	ld	s3,8(sp)
}
    800064da:	8526                	mv	a0,s1
    800064dc:	70a2                	ld	ra,40(sp)
    800064de:	7402                	ld	s0,32(sp)
    800064e0:	64e2                	ld	s1,24(sp)
    800064e2:	6145                	addi	sp,sp,48
    800064e4:	8082                	ret
    release(&shmtab.lock);
    800064e6:	00020517          	auipc	a0,0x20
    800064ea:	be250513          	addi	a0,a0,-1054 # 800260c8 <shmtab>
    800064ee:	fe4fa0ef          	jal	80000cd2 <release>
    return -1; // Out of physical memory
    800064f2:	54fd                	li	s1,-1
    800064f4:	6942                	ld	s2,16(sp)
    800064f6:	69a2                	ld	s3,8(sp)
    800064f8:	b7cd                	j	800064da <kshmget+0x104>
    800064fa:	6942                	ld	s2,16(sp)
    return -1;
    800064fc:	54fd                	li	s1,-1
    800064fe:	bff1                	j	800064da <kshmget+0x104>

0000000080006500 <kshmat>:

uint64
kshmat(int shmid)
{
    80006500:	7179                	addi	sp,sp,-48
    80006502:	f406                	sd	ra,40(sp)
    80006504:	f022                	sd	s0,32(sp)
    80006506:	e44e                	sd	s3,8(sp)
    80006508:	1800                	addi	s0,sp,48
  if (shmid < 0 || shmid >= NSHM)
    8000650a:	47bd                	li	a5,15
    return (uint64)-1;
    8000650c:	59fd                	li	s3,-1
  if (shmid < 0 || shmid >= NSHM)
    8000650e:	04a7eb63          	bltu	a5,a0,80006564 <kshmat+0x64>
    80006512:	ec26                	sd	s1,24(sp)
    80006514:	e052                	sd	s4,0(sp)
    80006516:	84aa                	mv	s1,a0

  struct proc *p = myproc();
    80006518:	c66fb0ef          	jal	8000197e <myproc>
    8000651c:	8a2a                	mv	s4,a0
  if (p == 0)
    8000651e:	10050663          	beqz	a0,8000662a <kshmat+0x12a>
    80006522:	16850793          	addi	a5,a0,360
    80006526:	1a850693          	addi	a3,a0,424
    8000652a:	a021                	j	80006532 <kshmat+0x32>
    return (uint64)-1;

  // Check if already attached in this process
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000652c:	07c1                	addi	a5,a5,16
    8000652e:	00d78c63          	beq	a5,a3,80006546 <kshmat+0x46>
    if (p->shm[i].shmid == shmid && p->shm[i].va != 0) {
    80006532:	4398                	lw	a4,0(a5)
    80006534:	fe971ce3          	bne	a4,s1,8000652c <kshmat+0x2c>
    80006538:	0087b983          	ld	s3,8(a5)
    8000653c:	fe0988e3          	beqz	s3,8000652c <kshmat+0x2c>
    80006540:	64e2                	ld	s1,24(sp)
    80006542:	6a02                	ld	s4,0(sp)
    80006544:	a005                	j	80006564 <kshmat+0x64>
    80006546:	e84a                	sd	s2,16(sp)
    80006548:	170a0793          	addi	a5,s4,368
    }
  }

  // Find a free slot in process attachments
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000654c:	4901                	li	s2,0
    8000654e:	4691                	li	a3,4
    if (p->shm[i].va == 0) {
    80006550:	6398                	ld	a4,0(a5)
    80006552:	cf19                	beqz	a4,80006570 <kshmat+0x70>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006554:	2905                	addiw	s2,s2,1
    80006556:	07c1                	addi	a5,a5,16
    80006558:	fed91ce3          	bne	s2,a3,80006550 <kshmat+0x50>
      break;
    }
  }

  if (proc_slot == -1)
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    8000655c:	59fd                	li	s3,-1
    8000655e:	64e2                	ld	s1,24(sp)
    80006560:	6942                	ld	s2,16(sp)
    80006562:	6a02                	ld	s4,0(sp)

  release(&shmtab.lock);

  sfence_vma();
  return va;
}
    80006564:	854e                	mv	a0,s3
    80006566:	70a2                	ld	ra,40(sp)
    80006568:	7402                	ld	s0,32(sp)
    8000656a:	69a2                	ld	s3,8(sp)
    8000656c:	6145                	addi	sp,sp,48
    8000656e:	8082                	ret
  if (proc_slot == -1)
    80006570:	57fd                	li	a5,-1
    80006572:	0cf90063          	beq	s2,a5,80006632 <kshmat+0x132>
  acquire(&shmtab.lock);
    80006576:	00020517          	auipc	a0,0x20
    8000657a:	b5250513          	addi	a0,a0,-1198 # 800260c8 <shmtab>
    8000657e:	eccfa0ef          	jal	80000c4a <acquire>
  if (!shmtab.segments[shmid].valid || shmtab.segments[shmid].frame == 0) {
    80006582:	00249793          	slli	a5,s1,0x2
    80006586:	97a6                	add	a5,a5,s1
    80006588:	078e                	slli	a5,a5,0x3
    8000658a:	00020717          	auipc	a4,0x20
    8000658e:	b3e70713          	addi	a4,a4,-1218 # 800260c8 <shmtab>
    80006592:	97ba                	add	a5,a5,a4
    80006594:	4f9c                	lw	a5,24(a5)
    80006596:	c7a5                	beqz	a5,800065fe <kshmat+0xfe>
    80006598:	00249793          	slli	a5,s1,0x2
    8000659c:	97a6                	add	a5,a5,s1
    8000659e:	078e                	slli	a5,a5,0x3
    800065a0:	97ba                	add	a5,a5,a4
    800065a2:	7b94                	ld	a3,48(a5)
    800065a4:	cea9                	beqz	a3,800065fe <kshmat+0xfe>
  uint64 va = SHM_BASE + (uint64)proc_slot * PGSIZE;
    800065a6:	040009b7          	lui	s3,0x4000
    800065aa:	39e1                	addiw	s3,s3,-8 # 3fffff8 <_entry-0x7c000008>
    800065ac:	013909bb          	addw	s3,s2,s3
    800065b0:	09b2                	slli	s3,s3,0xc
  if (mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame,
    800065b2:	4759                	li	a4,22
    800065b4:	6605                	lui	a2,0x1
    800065b6:	85ce                	mv	a1,s3
    800065b8:	050a3503          	ld	a0,80(s4)
    800065bc:	ac5fa0ef          	jal	80001080 <mappages>
    800065c0:	e931                	bnez	a0,80006614 <kshmat+0x114>
  seg->refcount++;
    800065c2:	00249793          	slli	a5,s1,0x2
    800065c6:	97a6                	add	a5,a5,s1
    800065c8:	078e                	slli	a5,a5,0x3
    800065ca:	00020717          	auipc	a4,0x20
    800065ce:	afe70713          	addi	a4,a4,-1282 # 800260c8 <shmtab>
    800065d2:	97ba                	add	a5,a5,a4
    800065d4:	5f98                	lw	a4,56(a5)
    800065d6:	2705                	addiw	a4,a4,1
    800065d8:	df98                	sw	a4,56(a5)
  p->shm[proc_slot].shmid = shmid;
    800065da:	0912                	slli	s2,s2,0x4
    800065dc:	9a4a                	add	s4,s4,s2
    800065de:	169a2423          	sw	s1,360(s4)
  p->shm[proc_slot].va = va;
    800065e2:	173a3823          	sd	s3,368(s4)
  release(&shmtab.lock);
    800065e6:	00020517          	auipc	a0,0x20
    800065ea:	ae250513          	addi	a0,a0,-1310 # 800260c8 <shmtab>
    800065ee:	ee4fa0ef          	jal	80000cd2 <release>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800065f2:	12000073          	sfence.vma
  return va;
    800065f6:	64e2                	ld	s1,24(sp)
    800065f8:	6942                	ld	s2,16(sp)
    800065fa:	6a02                	ld	s4,0(sp)
    800065fc:	b7a5                	j	80006564 <kshmat+0x64>
    release(&shmtab.lock);
    800065fe:	00020517          	auipc	a0,0x20
    80006602:	aca50513          	addi	a0,a0,-1334 # 800260c8 <shmtab>
    80006606:	eccfa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    8000660a:	59fd                	li	s3,-1
    8000660c:	64e2                	ld	s1,24(sp)
    8000660e:	6942                	ld	s2,16(sp)
    80006610:	6a02                	ld	s4,0(sp)
    80006612:	bf89                	j	80006564 <kshmat+0x64>
    release(&shmtab.lock);
    80006614:	00020517          	auipc	a0,0x20
    80006618:	ab450513          	addi	a0,a0,-1356 # 800260c8 <shmtab>
    8000661c:	eb6fa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    80006620:	59fd                	li	s3,-1
    80006622:	64e2                	ld	s1,24(sp)
    80006624:	6942                	ld	s2,16(sp)
    80006626:	6a02                	ld	s4,0(sp)
    80006628:	bf35                	j	80006564 <kshmat+0x64>
    return (uint64)-1;
    8000662a:	59fd                	li	s3,-1
    8000662c:	64e2                	ld	s1,24(sp)
    8000662e:	6a02                	ld	s4,0(sp)
    80006630:	bf15                	j	80006564 <kshmat+0x64>
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    80006632:	59fd                	li	s3,-1
    80006634:	64e2                	ld	s1,24(sp)
    80006636:	6942                	ld	s2,16(sp)
    80006638:	6a02                	ld	s4,0(sp)
    8000663a:	b72d                	j	80006564 <kshmat+0x64>

000000008000663c <kshmdt>:

int
kshmdt(uint64 va)
{
  if ((va % PGSIZE) != 0)
    8000663c:	03451793          	slli	a5,a0,0x34
    80006640:	0e079f63          	bnez	a5,8000673e <kshmdt+0x102>
{
    80006644:	7179                	addi	sp,sp,-48
    80006646:	f406                	sd	ra,40(sp)
    80006648:	f022                	sd	s0,32(sp)
    8000664a:	e84a                	sd	s2,16(sp)
    8000664c:	1800                	addi	s0,sp,48
    8000664e:	892a                	mv	s2,a0
    return -1; // Must be page aligned

  if (va < SHM_BASE || va >= SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)
    80006650:	ff8007b7          	lui	a5,0xff800
    80006654:	0785                	addi	a5,a5,1 # ffffffffff800001 <end+0xffffffff7f7d8c51>
    80006656:	07be                	slli	a5,a5,0xf
    80006658:	97aa                	add	a5,a5,a0
    8000665a:	6711                	lui	a4,0x4
    8000665c:	0ee7f363          	bgeu	a5,a4,80006742 <kshmdt+0x106>
    return -1; // Out of shared memory address range

  struct proc *p = myproc();
    80006660:	b1efb0ef          	jal	8000197e <myproc>
    80006664:	872a                	mv	a4,a0
  if (p == 0)
    80006666:	c165                	beqz	a0,80006746 <kshmdt+0x10a>
    80006668:	17050793          	addi	a5,a0,368
    return -1;

  // Find the attachment in process table
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000666c:	4501                	li	a0,0
    8000666e:	4611                	li	a2,4
    if (p->shm[i].va == va) {
    80006670:	6394                	ld	a3,0(a5)
    80006672:	01268863          	beq	a3,s2,80006682 <kshmdt+0x46>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006676:	2505                	addiw	a0,a0,1
    80006678:	07c1                	addi	a5,a5,16
    8000667a:	fec51be3          	bne	a0,a2,80006670 <kshmdt+0x34>
      break;
    }
  }

  if (proc_slot == -1)
    return -1; // Virtual address not attached
    8000667e:	557d                	li	a0,-1
    80006680:	a8bd                	j	800066fe <kshmdt+0xc2>
  if (proc_slot == -1)
    80006682:	57fd                	li	a5,-1
    80006684:	06f50d63          	beq	a0,a5,800066fe <kshmdt+0xc2>
    80006688:	ec26                	sd	s1,24(sp)
    8000668a:	e44e                	sd	s3,8(sp)

  int shmid = p->shm[proc_slot].shmid;
    8000668c:	00451493          	slli	s1,a0,0x4
    80006690:	94ba                	add	s1,s1,a4
    80006692:	1684a983          	lw	s3,360(s1)
  if (shmid < 0 || shmid >= NSHM)
    80006696:	47bd                	li	a5,15
    80006698:	0b37e963          	bltu	a5,s3,8000674a <kshmdt+0x10e>
    return -1;

  // Unmap the page from the process page table
  // Pass do_free = 0 so uvmunmap does NOT call kfree on the shared physical frame
  uvmunmap(p->pagetable, va, 1, 0);
    8000669c:	4681                	li	a3,0
    8000669e:	4605                	li	a2,1
    800066a0:	85ca                	mv	a1,s2
    800066a2:	6b28                	ld	a0,80(a4)
    800066a4:	bbbfa0ef          	jal	8000125e <uvmunmap>
    800066a8:	12000073          	sfence.vma
  sfence_vma();

  p->shm[proc_slot].shmid = -1;
    800066ac:	57fd                	li	a5,-1
    800066ae:	16f4a423          	sw	a5,360(s1)
  p->shm[proc_slot].va = 0;
    800066b2:	1604b823          	sd	zero,368(s1)

  acquire(&shmtab.lock);
    800066b6:	00020517          	auipc	a0,0x20
    800066ba:	a1250513          	addi	a0,a0,-1518 # 800260c8 <shmtab>
    800066be:	d8cfa0ef          	jal	80000c4a <acquire>

  struct shm_segment *seg = &shmtab.segments[shmid];
  if (seg->valid) {
    800066c2:	00299793          	slli	a5,s3,0x2
    800066c6:	97ce                	add	a5,a5,s3
    800066c8:	078e                	slli	a5,a5,0x3
    800066ca:	00020717          	auipc	a4,0x20
    800066ce:	9fe70713          	addi	a4,a4,-1538 # 800260c8 <shmtab>
    800066d2:	97ba                	add	a5,a5,a4
    800066d4:	4f9c                	lw	a5,24(a5)
    800066d6:	cb99                	beqz	a5,800066ec <kshmdt+0xb0>
    seg->refcount--;
    800066d8:	00299793          	slli	a5,s3,0x2
    800066dc:	97ce                	add	a5,a5,s3
    800066de:	078e                	slli	a5,a5,0x3
    800066e0:	973e                	add	a4,a4,a5
    800066e2:	5f1c                	lw	a5,56(a4)
    800066e4:	37fd                	addiw	a5,a5,-1
    800066e6:	df1c                	sw	a5,56(a4)
    if (seg->refcount <= 0) {
    800066e8:	02f05063          	blez	a5,80006708 <kshmdt+0xcc>
      if (frame)
        kfree(frame);
    }
  }

  release(&shmtab.lock);
    800066ec:	00020517          	auipc	a0,0x20
    800066f0:	9dc50513          	addi	a0,a0,-1572 # 800260c8 <shmtab>
    800066f4:	ddefa0ef          	jal	80000cd2 <release>
  return 0;
    800066f8:	4501                	li	a0,0
    800066fa:	64e2                	ld	s1,24(sp)
    800066fc:	69a2                	ld	s3,8(sp)
}
    800066fe:	70a2                	ld	ra,40(sp)
    80006700:	7402                	ld	s0,32(sp)
    80006702:	6942                	ld	s2,16(sp)
    80006704:	6145                	addi	sp,sp,48
    80006706:	8082                	ret
      void *frame = seg->frame;
    80006708:	00020697          	auipc	a3,0x20
    8000670c:	9c068693          	addi	a3,a3,-1600 # 800260c8 <shmtab>
    80006710:	00299713          	slli	a4,s3,0x2
    80006714:	013707b3          	add	a5,a4,s3
    80006718:	078e                	slli	a5,a5,0x3
    8000671a:	97b6                	add	a5,a5,a3
    8000671c:	7b88                	ld	a0,48(a5)
      seg->valid = 0;
    8000671e:	0007ac23          	sw	zero,24(a5)
      seg->key = 0;
    80006722:	0007ae23          	sw	zero,28(a5)
      seg->shmid = shmid;
    80006726:	0337a023          	sw	s3,32(a5)
      seg->size = 0;
    8000672a:	0207b423          	sd	zero,40(a5)
      seg->frame = 0;
    8000672e:	0207b823          	sd	zero,48(a5)
      seg->refcount = 0;
    80006732:	0207ac23          	sw	zero,56(a5)
      if (frame)
    80006736:	d95d                	beqz	a0,800066ec <kshmdt+0xb0>
        kfree(frame);
    80006738:	b50fa0ef          	jal	80000a88 <kfree>
    8000673c:	bf45                	j	800066ec <kshmdt+0xb0>
    return -1; // Must be page aligned
    8000673e:	557d                	li	a0,-1
}
    80006740:	8082                	ret
    return -1; // Out of shared memory address range
    80006742:	557d                	li	a0,-1
    80006744:	bf6d                	j	800066fe <kshmdt+0xc2>
    return -1;
    80006746:	557d                	li	a0,-1
    80006748:	bf5d                	j	800066fe <kshmdt+0xc2>
    return -1;
    8000674a:	557d                	li	a0,-1
    8000674c:	64e2                	ld	s1,24(sp)
    8000674e:	69a2                	ld	s3,8(sp)
    80006750:	b77d                	j	800066fe <kshmdt+0xc2>

0000000080006752 <kshm_exit>:

void
kshm_exit(struct proc *p)
{
  if (p == 0)
    80006752:	c175                	beqz	a0,80006836 <kshm_exit+0xe4>
{
    80006754:	715d                	addi	sp,sp,-80
    80006756:	e486                	sd	ra,72(sp)
    80006758:	e0a2                	sd	s0,64(sp)
    8000675a:	fc26                	sd	s1,56(sp)
    8000675c:	f84a                	sd	s2,48(sp)
    8000675e:	f44e                	sd	s3,40(sp)
    80006760:	f052                	sd	s4,32(sp)
    80006762:	ec56                	sd	s5,24(sp)
    80006764:	e85a                	sd	s6,16(sp)
    80006766:	e45e                	sd	s7,8(sp)
    80006768:	0880                	addi	s0,sp,80
    8000676a:	892a                	mv	s2,a0
    8000676c:	16850493          	addi	s1,a0,360
    80006770:	1a850a93          	addi	s5,a0,424
      if (p->pagetable) {
        uvmunmap(p->pagetable, va, 1, 0);
        sfence_vma();
      }

      p->shm[i].shmid = -1;
    80006774:	5bfd                	li	s7,-1
      p->shm[i].va = 0;

      if (shmid >= 0 && shmid < NSHM) {
    80006776:	4b3d                	li	s6,15
    80006778:	a811                	j	8000678c <kshm_exit+0x3a>
      p->shm[i].shmid = -1;
    8000677a:	0179a023          	sw	s7,0(s3)
      p->shm[i].va = 0;
    8000677e:	0009b423          	sd	zero,8(s3)
      if (shmid >= 0 && shmid < NSHM) {
    80006782:	034b7463          	bgeu	s6,s4,800067aa <kshm_exit+0x58>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006786:	04c1                	addi	s1,s1,16
    80006788:	09548c63          	beq	s1,s5,80006820 <kshm_exit+0xce>
    if (p->shm[i].va != 0) {
    8000678c:	89a6                	mv	s3,s1
    8000678e:	648c                	ld	a1,8(s1)
    80006790:	d9fd                	beqz	a1,80006786 <kshm_exit+0x34>
      int shmid = p->shm[i].shmid;
    80006792:	0004aa03          	lw	s4,0(s1)
      if (p->pagetable) {
    80006796:	05093503          	ld	a0,80(s2)
    8000679a:	d165                	beqz	a0,8000677a <kshm_exit+0x28>
        uvmunmap(p->pagetable, va, 1, 0);
    8000679c:	4681                	li	a3,0
    8000679e:	4605                	li	a2,1
    800067a0:	abffa0ef          	jal	8000125e <uvmunmap>
    800067a4:	12000073          	sfence.vma
}
    800067a8:	bfc9                	j	8000677a <kshm_exit+0x28>
        acquire(&shmtab.lock);
    800067aa:	00020517          	auipc	a0,0x20
    800067ae:	91e50513          	addi	a0,a0,-1762 # 800260c8 <shmtab>
    800067b2:	c98fa0ef          	jal	80000c4a <acquire>
        struct shm_segment *seg = &shmtab.segments[shmid];
        if (seg->valid) {
    800067b6:	002a1793          	slli	a5,s4,0x2
    800067ba:	97d2                	add	a5,a5,s4
    800067bc:	078e                	slli	a5,a5,0x3
    800067be:	00020717          	auipc	a4,0x20
    800067c2:	90a70713          	addi	a4,a4,-1782 # 800260c8 <shmtab>
    800067c6:	97ba                	add	a5,a5,a4
    800067c8:	4f9c                	lw	a5,24(a5)
    800067ca:	cb99                	beqz	a5,800067e0 <kshm_exit+0x8e>
          seg->refcount--;
    800067cc:	002a1793          	slli	a5,s4,0x2
    800067d0:	97d2                	add	a5,a5,s4
    800067d2:	078e                	slli	a5,a5,0x3
    800067d4:	973e                	add	a4,a4,a5
    800067d6:	5f1c                	lw	a5,56(a4)
    800067d8:	37fd                	addiw	a5,a5,-1
    800067da:	df1c                	sw	a5,56(a4)
          if (seg->refcount <= 0) {
    800067dc:	00f05963          	blez	a5,800067ee <kshm_exit+0x9c>
            seg->refcount = 0;
            if (frame)
              kfree(frame);
          }
        }
        release(&shmtab.lock);
    800067e0:	00020517          	auipc	a0,0x20
    800067e4:	8e850513          	addi	a0,a0,-1816 # 800260c8 <shmtab>
    800067e8:	ceafa0ef          	jal	80000cd2 <release>
    800067ec:	bf69                	j	80006786 <kshm_exit+0x34>
            void *frame = seg->frame;
    800067ee:	00020697          	auipc	a3,0x20
    800067f2:	8da68693          	addi	a3,a3,-1830 # 800260c8 <shmtab>
    800067f6:	002a1713          	slli	a4,s4,0x2
    800067fa:	014707b3          	add	a5,a4,s4
    800067fe:	078e                	slli	a5,a5,0x3
    80006800:	97b6                	add	a5,a5,a3
    80006802:	7b88                	ld	a0,48(a5)
            seg->valid = 0;
    80006804:	0007ac23          	sw	zero,24(a5)
            seg->key = 0;
    80006808:	0007ae23          	sw	zero,28(a5)
            seg->size = 0;
    8000680c:	0207b423          	sd	zero,40(a5)
            seg->frame = 0;
    80006810:	0207b823          	sd	zero,48(a5)
            seg->refcount = 0;
    80006814:	0207ac23          	sw	zero,56(a5)
            if (frame)
    80006818:	d561                	beqz	a0,800067e0 <kshm_exit+0x8e>
              kfree(frame);
    8000681a:	a6efa0ef          	jal	80000a88 <kfree>
    8000681e:	b7c9                	j	800067e0 <kshm_exit+0x8e>
      }
    }
  }
}
    80006820:	60a6                	ld	ra,72(sp)
    80006822:	6406                	ld	s0,64(sp)
    80006824:	74e2                	ld	s1,56(sp)
    80006826:	7942                	ld	s2,48(sp)
    80006828:	79a2                	ld	s3,40(sp)
    8000682a:	7a02                	ld	s4,32(sp)
    8000682c:	6ae2                	ld	s5,24(sp)
    8000682e:	6b42                	ld	s6,16(sp)
    80006830:	6ba2                	ld	s7,8(sp)
    80006832:	6161                	addi	sp,sp,80
    80006834:	8082                	ret
    80006836:	8082                	ret

0000000080006838 <klog_init>:

extern volatile int panicking;

void
klog_init(void)
{
    80006838:	1141                	addi	sp,sp,-16
    8000683a:	e406                	sd	ra,8(sp)
    8000683c:	e022                	sd	s0,0(sp)
    8000683e:	0800                	addi	s0,sp,16
  initlock(&klog_buf.lock, "klog");
    80006840:	00002597          	auipc	a1,0x2
    80006844:	f0058593          	addi	a1,a1,-256 # 80008740 <etext+0x740>
    80006848:	00020517          	auipc	a0,0x20
    8000684c:	33050513          	addi	a0,a0,816 # 80026b78 <klog_buf>
    80006850:	b7afa0ef          	jal	80000bca <initlock>
  initlock(&klog_copy_lock, "klog_copy");
    80006854:	00002597          	auipc	a1,0x2
    80006858:	ef458593          	addi	a1,a1,-268 # 80008748 <etext+0x748>
    8000685c:	00020517          	auipc	a0,0x20
    80006860:	b0450513          	addi	a0,a0,-1276 # 80026360 <klog_copy_lock>
    80006864:	b66fa0ef          	jal	80000bca <initlock>
  klog_buf.head = 0;
    80006868:	00021797          	auipc	a5,0x21
    8000686c:	b207a423          	sw	zero,-1240(a5) # 80027390 <klog_buf+0x818>
  for (int i = 0; i < KLOG_SIZE; i++)
    80006870:	00020797          	auipc	a5,0x20
    80006874:	32078793          	addi	a5,a5,800 # 80026b90 <klog_buf+0x18>
    80006878:	00021717          	auipc	a4,0x21
    8000687c:	b1870713          	addi	a4,a4,-1256 # 80027390 <klog_buf+0x818>
    klog_buf.buf[i] = 0;
    80006880:	00078023          	sb	zero,0(a5)
  for (int i = 0; i < KLOG_SIZE; i++)
    80006884:	0785                	addi	a5,a5,1
    80006886:	fee79de3          	bne	a5,a4,80006880 <klog_init+0x48>
}
    8000688a:	60a2                	ld	ra,8(sp)
    8000688c:	6402                	ld	s0,0(sp)
    8000688e:	0141                	addi	sp,sp,16
    80006890:	8082                	ret

0000000080006892 <klog_putc>:

void
klog_putc(char c)
{
    80006892:	1101                	addi	sp,sp,-32
    80006894:	ec06                	sd	ra,24(sp)
    80006896:	e822                	sd	s0,16(sp)
    80006898:	e426                	sd	s1,8(sp)
    8000689a:	1000                	addi	s0,sp,32
    8000689c:	84aa                	mv	s1,a0
  int need_lock = (panicking == 0);
    8000689e:	00005797          	auipc	a5,0x5
    800068a2:	2f67a783          	lw	a5,758(a5) # 8000bb94 <panicking>

  if (need_lock)
    800068a6:	cb85                	beqz	a5,800068d6 <klog_putc+0x44>
    acquire(&klog_buf.lock);

  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    800068a8:	00021697          	auipc	a3,0x21
    800068ac:	2d068693          	addi	a3,a3,720 # 80027b78 <end+0x7c8>
    800068b0:	8186a783          	lw	a5,-2024(a3)
    800068b4:	7ff7f613          	andi	a2,a5,2047
    800068b8:	00020717          	auipc	a4,0x20
    800068bc:	2c070713          	addi	a4,a4,704 # 80026b78 <klog_buf>
    800068c0:	9732                	add	a4,a4,a2
    800068c2:	00a70c23          	sb	a0,24(a4)
  klog_buf.head++;
    800068c6:	2785                	addiw	a5,a5,1
    800068c8:	80f6ac23          	sw	a5,-2024(a3)

  if (need_lock)
    release(&klog_buf.lock);
}
    800068cc:	60e2                	ld	ra,24(sp)
    800068ce:	6442                	ld	s0,16(sp)
    800068d0:	64a2                	ld	s1,8(sp)
    800068d2:	6105                	addi	sp,sp,32
    800068d4:	8082                	ret
    acquire(&klog_buf.lock);
    800068d6:	00020517          	auipc	a0,0x20
    800068da:	2a250513          	addi	a0,a0,674 # 80026b78 <klog_buf>
    800068de:	b6cfa0ef          	jal	80000c4a <acquire>
  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    800068e2:	00021697          	auipc	a3,0x21
    800068e6:	29668693          	addi	a3,a3,662 # 80027b78 <end+0x7c8>
    800068ea:	8186a783          	lw	a5,-2024(a3)
    800068ee:	7ff7f613          	andi	a2,a5,2047
    800068f2:	00020717          	auipc	a4,0x20
    800068f6:	28670713          	addi	a4,a4,646 # 80026b78 <klog_buf>
    800068fa:	9732                	add	a4,a4,a2
    800068fc:	00970c23          	sb	s1,24(a4)
  klog_buf.head++;
    80006900:	2785                	addiw	a5,a5,1
    80006902:	80f6ac23          	sw	a5,-2024(a3)
    release(&klog_buf.lock);
    80006906:	00020517          	auipc	a0,0x20
    8000690a:	27250513          	addi	a0,a0,626 # 80026b78 <klog_buf>
    8000690e:	bc4fa0ef          	jal	80000cd2 <release>
}
    80006912:	bf6d                	j	800068cc <klog_putc+0x3a>

0000000080006914 <klog_read>:

int
klog_read(char *dst, int max_bytes)
{
  if (dst == 0 || max_bytes <= 0)
    80006914:	c15d                	beqz	a0,800069ba <klog_read+0xa6>
{
    80006916:	1101                	addi	sp,sp,-32
    80006918:	ec06                	sd	ra,24(sp)
    8000691a:	e822                	sd	s0,16(sp)
    8000691c:	e426                	sd	s1,8(sp)
    8000691e:	e04a                	sd	s2,0(sp)
    80006920:	1000                	addi	s0,sp,32
    80006922:	84aa                	mv	s1,a0
    80006924:	892e                	mv	s2,a1
  if (dst == 0 || max_bytes <= 0)
    80006926:	08b05863          	blez	a1,800069b6 <klog_read+0xa2>
    return -1;

  acquire(&klog_buf.lock);
    8000692a:	00020517          	auipc	a0,0x20
    8000692e:	24e50513          	addi	a0,a0,590 # 80026b78 <klog_buf>
    80006932:	b18fa0ef          	jal	80000c4a <acquire>

  uint total = klog_buf.head;
    80006936:	00021697          	auipc	a3,0x21
    8000693a:	a5a6a683          	lw	a3,-1446(a3) # 80027390 <klog_buf+0x818>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;

  if (available == 0) {
    8000693e:	c6a5                	beqz	a3,800069a6 <klog_read+0x92>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;
    80006940:	87b6                	mv	a5,a3
    80006942:	6705                	lui	a4,0x1
    80006944:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80006948:	00d77563          	bgeu	a4,a3,80006952 <klog_read+0x3e>
    8000694c:	6785                	lui	a5,0x1
    8000694e:	8007879b          	addiw	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    release(&klog_buf.lock);
    return 0;
  }

  uint n = (available < (uint)max_bytes) ? available : (uint)max_bytes;
    80006952:	863e                	mv	a2,a5
    80006954:	2781                	sext.w	a5,a5
    80006956:	00f97363          	bgeu	s2,a5,8000695c <klog_read+0x48>
    8000695a:	864a                	mv	a2,s2
    8000695c:	0006091b          	sext.w	s2,a2
  uint start = total - n;
    80006960:	9e91                	subw	a3,a3,a2

  for (uint i = 0; i < n; i++) {
    80006962:	1602                	slli	a2,a2,0x20
    80006964:	9201                	srli	a2,a2,0x20
    80006966:	9626                	add	a2,a2,s1
  uint start = total - n;
    80006968:	8726                	mv	a4,s1
    dst[i] = klog_buf.buf[(start + i) % KLOG_SIZE];
    8000696a:	00020597          	auipc	a1,0x20
    8000696e:	20e58593          	addi	a1,a1,526 # 80026b78 <klog_buf>
    80006972:	9e85                	subw	a3,a3,s1
    80006974:	00e687bb          	addw	a5,a3,a4
    80006978:	7ff7f793          	andi	a5,a5,2047
    8000697c:	97ae                	add	a5,a5,a1
    8000697e:	0187c783          	lbu	a5,24(a5)
    80006982:	00f70023          	sb	a5,0(a4)
  for (uint i = 0; i < n; i++) {
    80006986:	0705                	addi	a4,a4,1
    80006988:	fec716e3          	bne	a4,a2,80006974 <klog_read+0x60>
  }

  release(&klog_buf.lock);
    8000698c:	00020517          	auipc	a0,0x20
    80006990:	1ec50513          	addi	a0,a0,492 # 80026b78 <klog_buf>
    80006994:	b3efa0ef          	jal	80000cd2 <release>
  return n;
    80006998:	854a                	mv	a0,s2
}
    8000699a:	60e2                	ld	ra,24(sp)
    8000699c:	6442                	ld	s0,16(sp)
    8000699e:	64a2                	ld	s1,8(sp)
    800069a0:	6902                	ld	s2,0(sp)
    800069a2:	6105                	addi	sp,sp,32
    800069a4:	8082                	ret
    release(&klog_buf.lock);
    800069a6:	00020517          	auipc	a0,0x20
    800069aa:	1d250513          	addi	a0,a0,466 # 80026b78 <klog_buf>
    800069ae:	b24fa0ef          	jal	80000cd2 <release>
    return 0;
    800069b2:	4501                	li	a0,0
    800069b4:	b7dd                	j	8000699a <klog_read+0x86>
    return -1;
    800069b6:	557d                	li	a0,-1
    800069b8:	b7cd                	j	8000699a <klog_read+0x86>
    800069ba:	557d                	li	a0,-1
}
    800069bc:	8082                	ret

00000000800069be <klog_to_user>:

int
klog_to_user(uint64 ubuf, int max_bytes)
{
    800069be:	1101                	addi	sp,sp,-32
    800069c0:	ec06                	sd	ra,24(sp)
    800069c2:	e822                	sd	s0,16(sp)
    800069c4:	e426                	sd	s1,8(sp)
    800069c6:	1000                	addi	s0,sp,32
  if (ubuf == 0 || ubuf >= MAXVA || max_bytes <= 0)
    800069c8:	fff50713          	addi	a4,a0,-1
    800069cc:	57fd                	li	a5,-1
    800069ce:	83e9                	srli	a5,a5,0x1a
    800069d0:	08f77d63          	bgeu	a4,a5,80006a6a <klog_to_user+0xac>
    800069d4:	e04a                	sd	s2,0(sp)
    800069d6:	892a                	mv	s2,a0
    800069d8:	84ae                	mv	s1,a1
    800069da:	08b05763          	blez	a1,80006a68 <klog_to_user+0xaa>
    return -1;

  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;

  acquire(&klog_copy_lock);
    800069de:	00020517          	auipc	a0,0x20
    800069e2:	98250513          	addi	a0,a0,-1662 # 80026360 <klog_copy_lock>
    800069e6:	a64fa0ef          	jal	80000c4a <acquire>
  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;
    800069ea:	85a6                	mv	a1,s1
    800069ec:	6785                	lui	a5,0x1
    800069ee:	80078793          	addi	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    800069f2:	0097d563          	bge	a5,s1,800069fc <klog_to_user+0x3e>
    800069f6:	6585                	lui	a1,0x1
    800069f8:	8005859b          	addiw	a1,a1,-2048 # 800 <_entry-0x7ffff800>
  int n = klog_read(klog_copy_buf, req);
    800069fc:	2581                	sext.w	a1,a1
    800069fe:	00020517          	auipc	a0,0x20
    80006a02:	97a50513          	addi	a0,a0,-1670 # 80026378 <klog_copy_buf>
    80006a06:	f0fff0ef          	jal	80006914 <klog_read>
    80006a0a:	84aa                	mv	s1,a0
  if (n < 0) {
    80006a0c:	02054c63          	bltz	a0,80006a44 <klog_to_user+0x86>
    release(&klog_copy_lock);
    return -1;
  }

  if (n > 0) {
    80006a10:	00a05d63          	blez	a0,80006a2a <klog_to_user+0x6c>
    if (either_copyout(1, ubuf, klog_copy_buf, n) < 0) {
    80006a14:	86aa                	mv	a3,a0
    80006a16:	00020617          	auipc	a2,0x20
    80006a1a:	96260613          	addi	a2,a2,-1694 # 80026378 <klog_copy_buf>
    80006a1e:	85ca                	mv	a1,s2
    80006a20:	4505                	li	a0,1
    80006a22:	981fb0ef          	jal	800023a2 <either_copyout>
    80006a26:	02054863          	bltz	a0,80006a56 <klog_to_user+0x98>
      release(&klog_copy_lock);
      return -1;
    }
  }

  release(&klog_copy_lock);
    80006a2a:	00020517          	auipc	a0,0x20
    80006a2e:	93650513          	addi	a0,a0,-1738 # 80026360 <klog_copy_lock>
    80006a32:	aa0fa0ef          	jal	80000cd2 <release>
  return n;
    80006a36:	6902                	ld	s2,0(sp)
}
    80006a38:	8526                	mv	a0,s1
    80006a3a:	60e2                	ld	ra,24(sp)
    80006a3c:	6442                	ld	s0,16(sp)
    80006a3e:	64a2                	ld	s1,8(sp)
    80006a40:	6105                	addi	sp,sp,32
    80006a42:	8082                	ret
    release(&klog_copy_lock);
    80006a44:	00020517          	auipc	a0,0x20
    80006a48:	91c50513          	addi	a0,a0,-1764 # 80026360 <klog_copy_lock>
    80006a4c:	a86fa0ef          	jal	80000cd2 <release>
    return -1;
    80006a50:	54fd                	li	s1,-1
    80006a52:	6902                	ld	s2,0(sp)
    80006a54:	b7d5                	j	80006a38 <klog_to_user+0x7a>
      release(&klog_copy_lock);
    80006a56:	00020517          	auipc	a0,0x20
    80006a5a:	90a50513          	addi	a0,a0,-1782 # 80026360 <klog_copy_lock>
    80006a5e:	a74fa0ef          	jal	80000cd2 <release>
      return -1;
    80006a62:	54fd                	li	s1,-1
    80006a64:	6902                	ld	s2,0(sp)
    80006a66:	bfc9                	j	80006a38 <klog_to_user+0x7a>
    80006a68:	6902                	ld	s2,0(sp)
    return -1;
    80006a6a:	54fd                	li	s1,-1
    80006a6c:	b7f1                	j	80006a38 <klog_to_user+0x7a>

0000000080006a6e <epoch_to_rtc>:
}

// Convert Unix epoch seconds (since 1970-01-01 00:00:00 UTC) into struct rtc_time.
void
epoch_to_rtc(uint64 epoch_sec, struct rtc_time *t)
{
    80006a6e:	1141                	addi	sp,sp,-16
    80006a70:	e406                	sd	ra,8(sp)
    80006a72:	e022                	sd	s0,0(sp)
    80006a74:	0800                	addi	s0,sp,16
  uint64 total_minutes = epoch_sec / 60ULL;
    80006a76:	88889737          	lui	a4,0x88889
    80006a7a:	88970713          	addi	a4,a4,-1911 # ffffffff88888889 <end+0xffffffff088614d9>
    80006a7e:	02071793          	slli	a5,a4,0x20
    80006a82:	97ba                	add	a5,a5,a4
    80006a84:	02f53733          	mulhu	a4,a0,a5
    80006a88:	8315                	srli	a4,a4,0x5
  t->second = (int)(epoch_sec % 60ULL);
    80006a8a:	00471693          	slli	a3,a4,0x4
    80006a8e:	8e99                	sub	a3,a3,a4
    80006a90:	068a                	slli	a3,a3,0x2
    80006a92:	8d15                	sub	a0,a0,a3
    80006a94:	c9c8                	sw	a0,20(a1)

  uint64 total_hours = total_minutes / 60ULL;
    80006a96:	02f737b3          	mulhu	a5,a4,a5
    80006a9a:	8395                	srli	a5,a5,0x5
  t->minute = (int)(total_minutes % 60ULL);
    80006a9c:	00479693          	slli	a3,a5,0x4
    80006aa0:	8e9d                	sub	a3,a3,a5
    80006aa2:	068a                	slli	a3,a3,0x2
    80006aa4:	8f15                	sub	a4,a4,a3
    80006aa6:	c998                	sw	a4,16(a1)

  uint64 days = total_hours / 24ULL;
    80006aa8:	aaaab737          	lui	a4,0xaaaab
    80006aac:	aab70713          	addi	a4,a4,-1365 # ffffffffaaaaaaab <end+0xffffffff2aa836fb>
    80006ab0:	02071693          	slli	a3,a4,0x20
    80006ab4:	96ba                	add	a3,a3,a4
    80006ab6:	02d7b6b3          	mulhu	a3,a5,a3
    80006aba:	8291                	srli	a3,a3,0x4
  t->hour = (int)(total_hours % 24ULL);
    80006abc:	00169713          	slli	a4,a3,0x1
    80006ac0:	9736                	add	a4,a4,a3
    80006ac2:	070e                	slli	a4,a4,0x3
    80006ac4:	8f99                	sub	a5,a5,a4
    80006ac6:	c5dc                	sw	a5,12(a1)

  int year = 1970;
    80006ac8:	7b200713          	li	a4,1970
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006acc:	51eb8837          	lui	a6,0x51eb8
    80006ad0:	51f80813          	addi	a6,a6,1311 # 51eb851f <_entry-0x2e147ae1>
    80006ad4:	19000893          	li	a7,400
    80006ad8:	06400e13          	li	t3,100
    80006adc:	4305                	li	t1,1
    80006ade:	a01d                	j	80006b04 <epoch_to_rtc+0x96>
    80006ae0:	030707b3          	mul	a5,a4,a6
    80006ae4:	979d                	srai	a5,a5,0x27
    80006ae6:	41f7561b          	sraiw	a2,a4,0x1f
    80006aea:	9f91                	subw	a5,a5,a2
    80006aec:	02f887bb          	mulw	a5,a7,a5
    80006af0:	40f707bb          	subw	a5,a4,a5
    80006af4:	0017b793          	seqz	a5,a5
  for (;;) {
    uint64 ydays = is_leap_year(year) ? 366ULL : 365ULL;
    80006af8:	16d7879b          	addiw	a5,a5,365
    if (days < ydays)
    80006afc:	02f6e463          	bltu	a3,a5,80006b24 <epoch_to_rtc+0xb6>
      break;
    days -= ydays;
    80006b00:	8e9d                	sub	a3,a3,a5
    year++;
    80006b02:	2705                	addiw	a4,a4,1
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006b04:	00377513          	andi	a0,a4,3
    80006b08:	fd61                	bnez	a0,80006ae0 <epoch_to_rtc+0x72>
    80006b0a:	03070633          	mul	a2,a4,a6
    80006b0e:	9615                	srai	a2,a2,0x25
    80006b10:	41f7579b          	sraiw	a5,a4,0x1f
    80006b14:	9e1d                	subw	a2,a2,a5
    80006b16:	02ce063b          	mulw	a2,t3,a2
    80006b1a:	40c7063b          	subw	a2,a4,a2
    80006b1e:	879a                	mv	a5,t1
    80006b20:	fe61                	bnez	a2,80006af8 <epoch_to_rtc+0x8a>
    80006b22:	bf7d                	j	80006ae0 <epoch_to_rtc+0x72>
  }
  t->year = year;
    80006b24:	c198                	sw	a4,0(a1)
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006b26:	51eb87b7          	lui	a5,0x51eb8
    80006b2a:	51f78793          	addi	a5,a5,1311 # 51eb851f <_entry-0x2e147ae1>
    80006b2e:	02f707b3          	mul	a5,a4,a5
    80006b32:	4257d613          	srai	a2,a5,0x25
    80006b36:	41f7581b          	sraiw	a6,a4,0x1f
    80006b3a:	4106063b          	subw	a2,a2,a6
    80006b3e:	06400e13          	li	t3,100
    80006b42:	02ce0e3b          	mulw	t3,t3,a2
    80006b46:	41c70e3b          	subw	t3,a4,t3
    80006b4a:	979d                	srai	a5,a5,0x27
    80006b4c:	410787bb          	subw	a5,a5,a6
    80006b50:	19000613          	li	a2,400
    80006b54:	02f607bb          	mulw	a5,a2,a5
    80006b58:	9f1d                	subw	a4,a4,a5
    80006b5a:	00002617          	auipc	a2,0x2
    80006b5e:	d9e60613          	addi	a2,a2,-610 # 800088f8 <mdays.1>

  int mon = 0;
    80006b62:	4781                	li	a5,0
  if (month_idx == 1 && is_leap_year(year))
    80006b64:	4885                	li	a7,1
  while (mon < 11) {
    80006b66:	432d                	li	t1,11
    80006b68:	a821                	j	80006b80 <epoch_to_rtc+0x112>
  if (month_idx == 1 && is_leap_year(year))
    80006b6a:	c305                	beqz	a4,80006b8a <epoch_to_rtc+0x11c>
    uint64 md = (uint64)month_days(year, mon);
    80006b6c:	00062803          	lw	a6,0(a2)
    if (days < md)
    80006b70:	0306e463          	bltu	a3,a6,80006b98 <epoch_to_rtc+0x12a>
      break;
    days -= md;
    80006b74:	410686b3          	sub	a3,a3,a6
    mon++;
    80006b78:	2785                	addiw	a5,a5,1
  while (mon < 11) {
    80006b7a:	00678f63          	beq	a5,t1,80006b98 <epoch_to_rtc+0x12a>
    80006b7e:	0611                	addi	a2,a2,4
  if (month_idx == 1 && is_leap_year(year))
    80006b80:	ff1796e3          	bne	a5,a7,80006b6c <epoch_to_rtc+0xfe>
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006b84:	f17d                	bnez	a0,80006b6a <epoch_to_rtc+0xfc>
    80006b86:	fe0e02e3          	beqz	t3,80006b6a <epoch_to_rtc+0xfc>
    if (days < md)
    80006b8a:	4871                	li	a6,28
    80006b8c:	00d87663          	bgeu	a6,a3,80006b98 <epoch_to_rtc+0x12a>
    days -= md;
    80006b90:	168d                	addi	a3,a3,-29
    mon++;
    80006b92:	2785                	addiw	a5,a5,1
  while (mon < 11) {
    80006b94:	0611                	addi	a2,a2,4
    80006b96:	b7ed                	j	80006b80 <epoch_to_rtc+0x112>
  }
  t->month = mon + 1;
    80006b98:	2785                	addiw	a5,a5,1
    80006b9a:	c1dc                	sw	a5,4(a1)
  t->day = (int)days + 1;
    80006b9c:	2685                	addiw	a3,a3,1
    80006b9e:	c594                	sw	a3,8(a1)
}
    80006ba0:	60a2                	ld	ra,8(sp)
    80006ba2:	6402                	ld	s0,0(sp)
    80006ba4:	0141                	addi	sp,sp,16
    80006ba6:	8082                	ret

0000000080006ba8 <rtc_init>:
  }
}

void
rtc_init(void)
{
    80006ba8:	715d                	addi	sp,sp,-80
    80006baa:	e486                	sd	ra,72(sp)
    80006bac:	e0a2                	sd	s0,64(sp)
    80006bae:	fc26                	sd	s1,56(sp)
    80006bb0:	f84a                	sd	s2,48(sp)
    80006bb2:	f44e                	sd	s3,40(sp)
    80006bb4:	0880                	addi	s0,sp,80
  initlock(&rtc_lock, "rtc");
    80006bb6:	00002597          	auipc	a1,0x2
    80006bba:	ba258593          	addi	a1,a1,-1118 # 80008758 <etext+0x758>
    80006bbe:	00020517          	auipc	a0,0x20
    80006bc2:	7da50513          	addi	a0,a0,2010 # 80027398 <rtc_lock>
    80006bc6:	804fa0ef          	jal	80000bca <initlock>
  for (int i = 0; i < (int)(sizeof(vectors) / sizeof(vectors[0])); i++) {
    80006bca:	00002497          	auipc	s1,0x2
    80006bce:	d5e48493          	addi	s1,s1,-674 # 80008928 <vectors.0>
    80006bd2:	00002997          	auipc	s3,0x2
    80006bd6:	eb698993          	addi	s3,s3,-330 # 80008a88 <vectors.0+0x160>
    epoch_to_rtc(vectors[i].epoch, &out);
    80006bda:	fb840913          	addi	s2,s0,-72
    80006bde:	85ca                	mv	a1,s2
    80006be0:	6088                	ld	a0,0(s1)
    80006be2:	e8dff0ef          	jal	80006a6e <epoch_to_rtc>
    if (out.year != vectors[i].year || out.month != vectors[i].month ||
    80006be6:	fb842703          	lw	a4,-72(s0)
    80006bea:	449c                	lw	a5,8(s1)
    80006bec:	04f71663          	bne	a4,a5,80006c38 <rtc_init+0x90>
    80006bf0:	fbc42703          	lw	a4,-68(s0)
    80006bf4:	44dc                	lw	a5,12(s1)
    80006bf6:	04f71163          	bne	a4,a5,80006c38 <rtc_init+0x90>
    80006bfa:	fc042703          	lw	a4,-64(s0)
    80006bfe:	489c                	lw	a5,16(s1)
    80006c00:	02f71c63          	bne	a4,a5,80006c38 <rtc_init+0x90>
        out.day != vectors[i].day || out.hour != vectors[i].hour ||
    80006c04:	fc442703          	lw	a4,-60(s0)
    80006c08:	48dc                	lw	a5,20(s1)
    80006c0a:	02f71763          	bne	a4,a5,80006c38 <rtc_init+0x90>
    80006c0e:	fc842703          	lw	a4,-56(s0)
    80006c12:	4c9c                	lw	a5,24(s1)
    80006c14:	02f71263          	bne	a4,a5,80006c38 <rtc_init+0x90>
        out.minute != vectors[i].minute || out.second != vectors[i].second) {
    80006c18:	fcc42703          	lw	a4,-52(s0)
    80006c1c:	4cdc                	lw	a5,28(s1)
    80006c1e:	00f71d63          	bne	a4,a5,80006c38 <rtc_init+0x90>
  for (int i = 0; i < (int)(sizeof(vectors) / sizeof(vectors[0])); i++) {
    80006c22:	02048493          	addi	s1,s1,32
    80006c26:	fb349ce3          	bne	s1,s3,80006bde <rtc_init+0x36>
  rtc_verify_calendar_vectors();
}
    80006c2a:	60a6                	ld	ra,72(sp)
    80006c2c:	6406                	ld	s0,64(sp)
    80006c2e:	74e2                	ld	s1,56(sp)
    80006c30:	7942                	ld	s2,48(sp)
    80006c32:	79a2                	ld	s3,40(sp)
    80006c34:	6161                	addi	sp,sp,80
    80006c36:	8082                	ret
      panic("rtc_verify_calendar_vectors");
    80006c38:	00002517          	auipc	a0,0x2
    80006c3c:	b2850513          	addi	a0,a0,-1240 # 80008760 <etext+0x760>
    80006c40:	c17f90ef          	jal	80000856 <panic>

0000000080006c44 <rtc_get_time>:

int
rtc_get_time(struct rtc_time *t)
{
  if (t == 0)
    80006c44:	cd3d                	beqz	a0,80006cc2 <rtc_get_time+0x7e>
{
    80006c46:	7179                	addi	sp,sp,-48
    80006c48:	f406                	sd	ra,40(sp)
    80006c4a:	f022                	sd	s0,32(sp)
    80006c4c:	ec26                	sd	s1,24(sp)
    80006c4e:	e84a                	sd	s2,16(sp)
    80006c50:	e44e                	sd	s3,8(sp)
    80006c52:	1800                	addi	s0,sp,48
    80006c54:	892a                	mv	s2,a0
    return -1;

  acquire(&rtc_lock);
    80006c56:	00020517          	auipc	a0,0x20
    80006c5a:	74250513          	addi	a0,a0,1858 # 80027398 <rtc_lock>
    80006c5e:	fedf90ef          	jal	80000c4a <acquire>

  volatile uint32 *base = (volatile uint32 *)RTC_MMIO_BASE;
  // Reading RTC_TIME_LOW (0x00) latches upper 32 bits into RTC_TIME_HIGH (0x04).
  uint32 low = base[0];
    80006c62:	001017b7          	lui	a5,0x101
    80006c66:	439c                	lw	a5,0(a5)
    80006c68:	0007899b          	sext.w	s3,a5
  __sync_synchronize();
    80006c6c:	0330000f          	fence	rw,rw
  uint32 high = base[1];
    80006c70:	001017b7          	lui	a5,0x101
    80006c74:	43c4                	lw	s1,4(a5)
    80006c76:	2481                	sext.w	s1,s1

  release(&rtc_lock);
    80006c78:	00020517          	auipc	a0,0x20
    80006c7c:	72050513          	addi	a0,a0,1824 # 80027398 <rtc_lock>
    80006c80:	852fa0ef          	jal	80000cd2 <release>

  uint64 time_ns = ((uint64)high << 32) | (uint64)low;
    80006c84:	1482                	slli	s1,s1,0x20
    80006c86:	02099793          	slli	a5,s3,0x20
    80006c8a:	9381                	srli	a5,a5,0x20
    80006c8c:	8cdd                	or	s1,s1,a5
  uint64 epoch_sec = time_ns / 1000000000ULL;
    80006c8e:	80a5                	srli	s1,s1,0x9
    80006c90:	0225c7b7          	lui	a5,0x225c
    80006c94:	17d78793          	addi	a5,a5,381 # 225c17d <_entry-0x7dda3e83>
    80006c98:	07c2                	slli	a5,a5,0x10
    80006c9a:	4db78793          	addi	a5,a5,1243
    80006c9e:	07b6                	slli	a5,a5,0xd
    80006ca0:	a5378793          	addi	a5,a5,-1453
    80006ca4:	02f4b4b3          	mulhu	s1,s1,a5

  epoch_to_rtc(epoch_sec, t);
    80006ca8:	85ca                	mv	a1,s2
    80006caa:	00b4d513          	srli	a0,s1,0xb
    80006cae:	dc1ff0ef          	jal	80006a6e <epoch_to_rtc>
  return 0;
    80006cb2:	4501                	li	a0,0
}
    80006cb4:	70a2                	ld	ra,40(sp)
    80006cb6:	7402                	ld	s0,32(sp)
    80006cb8:	64e2                	ld	s1,24(sp)
    80006cba:	6942                	ld	s2,16(sp)
    80006cbc:	69a2                	ld	s3,8(sp)
    80006cbe:	6145                	addi	sp,sp,48
    80006cc0:	8082                	ret
    return -1;
    80006cc2:	557d                	li	a0,-1
}
    80006cc4:	8082                	ret
	...

0000000080007000 <_trampoline>:
    80007000:	14051073          	csrw	sscratch,a0
    80007004:	02000537          	lui	a0,0x2000
    80007008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000700a:	0536                	slli	a0,a0,0xd
    8000700c:	02153423          	sd	ra,40(a0)
    80007010:	02253823          	sd	sp,48(a0)
    80007014:	02353c23          	sd	gp,56(a0)
    80007018:	04453023          	sd	tp,64(a0)
    8000701c:	04553423          	sd	t0,72(a0)
    80007020:	04653823          	sd	t1,80(a0)
    80007024:	04753c23          	sd	t2,88(a0)
    80007028:	f120                	sd	s0,96(a0)
    8000702a:	f524                	sd	s1,104(a0)
    8000702c:	fd2c                	sd	a1,120(a0)
    8000702e:	e150                	sd	a2,128(a0)
    80007030:	e554                	sd	a3,136(a0)
    80007032:	e958                	sd	a4,144(a0)
    80007034:	ed5c                	sd	a5,152(a0)
    80007036:	0b053023          	sd	a6,160(a0)
    8000703a:	0b153423          	sd	a7,168(a0)
    8000703e:	0b253823          	sd	s2,176(a0)
    80007042:	0b353c23          	sd	s3,184(a0)
    80007046:	0d453023          	sd	s4,192(a0)
    8000704a:	0d553423          	sd	s5,200(a0)
    8000704e:	0d653823          	sd	s6,208(a0)
    80007052:	0d753c23          	sd	s7,216(a0)
    80007056:	0f853023          	sd	s8,224(a0)
    8000705a:	0f953423          	sd	s9,232(a0)
    8000705e:	0fa53823          	sd	s10,240(a0)
    80007062:	0fb53c23          	sd	s11,248(a0)
    80007066:	11c53023          	sd	t3,256(a0)
    8000706a:	11d53423          	sd	t4,264(a0)
    8000706e:	11e53823          	sd	t5,272(a0)
    80007072:	11f53c23          	sd	t6,280(a0)
    80007076:	140022f3          	csrr	t0,sscratch
    8000707a:	06553823          	sd	t0,112(a0)
    8000707e:	00853103          	ld	sp,8(a0)
    80007082:	02053203          	ld	tp,32(a0)
    80007086:	01053283          	ld	t0,16(a0)
    8000708a:	00053303          	ld	t1,0(a0)
    8000708e:	12000073          	sfence.vma
    80007092:	18031073          	csrw	satp,t1
    80007096:	12000073          	sfence.vma
    8000709a:	9282                	jalr	t0

000000008000709c <userret>:
    8000709c:	0000100f          	fence.i
    800070a0:	12000073          	sfence.vma
    800070a4:	18051073          	csrw	satp,a0
    800070a8:	12000073          	sfence.vma
    800070ac:	02000537          	lui	a0,0x2000
    800070b0:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800070b2:	0536                	slli	a0,a0,0xd
    800070b4:	02853083          	ld	ra,40(a0)
    800070b8:	03053103          	ld	sp,48(a0)
    800070bc:	03853183          	ld	gp,56(a0)
    800070c0:	04053203          	ld	tp,64(a0)
    800070c4:	04853283          	ld	t0,72(a0)
    800070c8:	05053303          	ld	t1,80(a0)
    800070cc:	05853383          	ld	t2,88(a0)
    800070d0:	7120                	ld	s0,96(a0)
    800070d2:	7524                	ld	s1,104(a0)
    800070d4:	7d2c                	ld	a1,120(a0)
    800070d6:	6150                	ld	a2,128(a0)
    800070d8:	6554                	ld	a3,136(a0)
    800070da:	6958                	ld	a4,144(a0)
    800070dc:	6d5c                	ld	a5,152(a0)
    800070de:	0a053803          	ld	a6,160(a0)
    800070e2:	0a853883          	ld	a7,168(a0)
    800070e6:	0b053903          	ld	s2,176(a0)
    800070ea:	0b853983          	ld	s3,184(a0)
    800070ee:	0c053a03          	ld	s4,192(a0)
    800070f2:	0c853a83          	ld	s5,200(a0)
    800070f6:	0d053b03          	ld	s6,208(a0)
    800070fa:	0d853b83          	ld	s7,216(a0)
    800070fe:	0e053c03          	ld	s8,224(a0)
    80007102:	0e853c83          	ld	s9,232(a0)
    80007106:	0f053d03          	ld	s10,240(a0)
    8000710a:	0f853d83          	ld	s11,248(a0)
    8000710e:	10053e03          	ld	t3,256(a0)
    80007112:	10853e83          	ld	t4,264(a0)
    80007116:	11053f03          	ld	t5,272(a0)
    8000711a:	11853f83          	ld	t6,280(a0)
    8000711e:	7928                	ld	a0,112(a0)
    80007120:	10200073          	sret
	...
