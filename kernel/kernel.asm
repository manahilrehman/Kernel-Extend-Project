
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000b117          	auipc	sp,0xb
    80000004:	6d813103          	ld	sp,1752(sp) # 8000b6d8 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd8b3f>
    8000006a:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    8000006c:	6705                	lui	a4,0x1
    8000006e:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80000072:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    80000074:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    80000078:	00001797          	auipc	a5,0x1
    8000007c:	e2678793          	addi	a5,a5,-474 # 80000e9e <main>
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
    8000011c:	294020ef          	jal	800023b0 <either_copyin>
    80000120:	03850d63          	beq	a0,s8,8000015a <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80000124:	85ce                	mv	a1,s3
    80000126:	8556                	mv	a0,s5
    80000128:	7c2000ef          	jal	800008ea <uartwrite>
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
    80000194:	00013517          	auipc	a0,0x13
    80000198:	58c50513          	addi	a0,a0,1420 # 80013720 <cons>
    8000019c:	28d000ef          	jal	80000c28 <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00013497          	auipc	s1,0x13
    800001a4:	58048493          	addi	s1,s1,1408 # 80013720 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00013917          	auipc	s2,0x13
    800001ac:	61090913          	addi	s2,s2,1552 # 800137b8 <cons+0x98>
  while (n > 0) {
    800001b0:	0d305263          	blez	s3,80000274 <consoleread+0xfc>
    while (cons.r == cons.w) {
    800001b4:	0984a783          	lw	a5,152(s1)
    800001b8:	09c4a703          	lw	a4,156(s1)
    800001bc:	0af71763          	bne	a4,a5,8000026a <consoleread+0xf2>
      if (killed(myproc())) {
    800001c0:	78c010ef          	jal	8000194c <myproc>
    800001c4:	06c020ef          	jal	80002230 <killed>
    800001c8:	e925                	bnez	a0,80000238 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    800001ca:	854a                	mv	a0,s2
    800001cc:	5eb010ef          	jal	80001fb6 <sleep_prepare>
      release(&cons.lock);
    800001d0:	8526                	mv	a0,s1
    800001d2:	2df000ef          	jal	80000cb0 <release>
      sleep();
    800001d6:	61d010ef          	jal	80001ff2 <sleep>
      acquire(&cons.lock);
    800001da:	8526                	mv	a0,s1
    800001dc:	24d000ef          	jal	80000c28 <acquire>
    while (cons.r == cons.w) {
    800001e0:	0984a783          	lw	a5,152(s1)
    800001e4:	09c4a703          	lw	a4,156(s1)
    800001e8:	fcf70ce3          	beq	a4,a5,800001c0 <consoleread+0x48>
    800001ec:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001ee:	00013717          	auipc	a4,0x13
    800001f2:	53270713          	addi	a4,a4,1330 # 80013720 <cons>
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
    80000220:	144020ef          	jal	80002364 <either_copyout>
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
    80000238:	00013517          	auipc	a0,0x13
    8000023c:	4e850513          	addi	a0,a0,1256 # 80013720 <cons>
    80000240:	271000ef          	jal	80000cb0 <release>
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
    8000025e:	00013717          	auipc	a4,0x13
    80000262:	54f72d23          	sw	a5,1370(a4) # 800137b8 <cons+0x98>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00013517          	auipc	a0,0x13
    80000278:	4ac50513          	addi	a0,a0,1196 # 80013720 <cons>
    8000027c:	235000ef          	jal	80000cb0 <release>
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
    8000029a:	6f6000ef          	jal	80000990 <uartputc_sync>
}
    8000029e:	60a2                	ld	ra,8(sp)
    800002a0:	6402                	ld	s0,0(sp)
    800002a2:	0141                	addi	sp,sp,16
    800002a4:	8082                	ret
    uartputc_sync('\b');
    800002a6:	4521                	li	a0,8
    800002a8:	6e8000ef          	jal	80000990 <uartputc_sync>
    uartputc_sync(' ');
    800002ac:	02000513          	li	a0,32
    800002b0:	6e0000ef          	jal	80000990 <uartputc_sync>
    uartputc_sync('\b');
    800002b4:	4521                	li	a0,8
    800002b6:	6da000ef          	jal	80000990 <uartputc_sync>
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
    800002c8:	00013517          	auipc	a0,0x13
    800002cc:	45850513          	addi	a0,a0,1112 # 80013720 <cons>
    800002d0:	159000ef          	jal	80000c28 <acquire>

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
    800002ea:	112020ef          	jal	800023fc <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ee:	00013517          	auipc	a0,0x13
    800002f2:	43250513          	addi	a0,a0,1074 # 80013720 <cons>
    800002f6:	1bb000ef          	jal	80000cb0 <release>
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
    8000030c:	00013717          	auipc	a4,0x13
    80000310:	41470713          	addi	a4,a4,1044 # 80013720 <cons>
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
    80000332:	00013717          	auipc	a4,0x13
    80000336:	3ee70713          	addi	a4,a4,1006 # 80013720 <cons>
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
    8000035c:	00013717          	auipc	a4,0x13
    80000360:	45c72703          	lw	a4,1116(a4) # 800137b8 <cons+0x98>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00013717          	auipc	a4,0x13
    80000376:	3ae70713          	addi	a4,a4,942 # 80013720 <cons>
    8000037a:	0a072783          	lw	a5,160(a4)
    8000037e:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00013497          	auipc	s1,0x13
    80000386:	39e48493          	addi	s1,s1,926 # 80013720 <cons>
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
    800003c8:	35c70713          	addi	a4,a4,860 # 80013720 <cons>
    800003cc:	0a072783          	lw	a5,160(a4)
    800003d0:	09c72703          	lw	a4,156(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00013717          	auipc	a4,0x13
    800003de:	3ef72323          	sw	a5,998(a4) # 800137c0 <cons+0xa0>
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
    800003fc:	32878793          	addi	a5,a5,808 # 80013720 <cons>
    80000400:	0a07a703          	lw	a4,160(a5)
    80000404:	0017069b          	addiw	a3,a4,1
    80000408:	8636                	mv	a2,a3
    8000040a:	0ad7a023          	sw	a3,160(a5)
    8000040e:	07f77713          	andi	a4,a4,127
    80000412:	97ba                	add	a5,a5,a4
    80000414:	4729                	li	a4,10
    80000416:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000041a:	00013797          	auipc	a5,0x13
    8000041e:	3ac7a123          	sw	a2,930(a5) # 800137bc <cons+0x9c>
        wakeup(&cons.r);
    80000422:	00013517          	auipc	a0,0x13
    80000426:	39650513          	addi	a0,a0,918 # 800137b8 <cons+0x98>
    8000042a:	3f9010ef          	jal	80002022 <wakeup>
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
    80000444:	2e050513          	addi	a0,a0,736 # 80013720 <cons>
    80000448:	760000ef          	jal	80000ba8 <initlock>

  uartinit();
    8000044c:	448000ef          	jal	80000894 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00024797          	auipc	a5,0x24
    80000454:	44078793          	addi	a5,a5,1088 # 80024890 <devsw>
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

0000000080000474 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000474:	7139                	addi	sp,sp,-64
    80000476:	fc06                	sd	ra,56(sp)
    80000478:	f822                	sd	s0,48(sp)
    8000047a:	f04a                	sd	s2,32(sp)
    8000047c:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if (sign && (sign = (xx < 0)))
    8000047e:	c219                	beqz	a2,80000484 <printint+0x10>
    80000480:	08054163          	bltz	a0,80000502 <printint+0x8e>
    x = -xx;
  else
    x = xx;
    80000484:	4301                	li	t1,0

  i = 0;
    80000486:	fc840913          	addi	s2,s0,-56
    x = xx;
    8000048a:	86ca                	mv	a3,s2
  i = 0;
    8000048c:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    8000048e:	00008817          	auipc	a6,0x8
    80000492:	2b280813          	addi	a6,a6,690 # 80008740 <digits>
    80000496:	88ba                	mv	a7,a4
    80000498:	0017061b          	addiw	a2,a4,1
    8000049c:	8732                	mv	a4,a2
    8000049e:	02b577b3          	remu	a5,a0,a1
    800004a2:	97c2                	add	a5,a5,a6
    800004a4:	0007c783          	lbu	a5,0(a5)
    800004a8:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    800004ac:	87aa                	mv	a5,a0
    800004ae:	02b55533          	divu	a0,a0,a1
    800004b2:	0685                	addi	a3,a3,1
    800004b4:	feb7f1e3          	bgeu	a5,a1,80000496 <printint+0x22>

  if (sign)
    800004b8:	00030c63          	beqz	t1,800004d0 <printint+0x5c>
    buf[i++] = '-';
    800004bc:	fe060793          	addi	a5,a2,-32
    800004c0:	00878633          	add	a2,a5,s0
    800004c4:	02d00793          	li	a5,45
    800004c8:	fef60423          	sb	a5,-24(a2)
    800004cc:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    800004d0:	02e05463          	blez	a4,800004f8 <printint+0x84>
    800004d4:	f426                	sd	s1,40(sp)
    800004d6:	377d                	addiw	a4,a4,-1
    800004d8:	00e904b3          	add	s1,s2,a4
    800004dc:	197d                	addi	s2,s2,-1
    800004de:	993a                	add	s2,s2,a4
    800004e0:	1702                	slli	a4,a4,0x20
    800004e2:	9301                	srli	a4,a4,0x20
    800004e4:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    800004e8:	0004c503          	lbu	a0,0(s1)
    800004ec:	d9fff0ef          	jal	8000028a <consputc>
  while (--i >= 0)
    800004f0:	14fd                	addi	s1,s1,-1
    800004f2:	ff249be3          	bne	s1,s2,800004e8 <printint+0x74>
    800004f6:	74a2                	ld	s1,40(sp)
}
    800004f8:	70e2                	ld	ra,56(sp)
    800004fa:	7442                	ld	s0,48(sp)
    800004fc:	7902                	ld	s2,32(sp)
    800004fe:	6121                	addi	sp,sp,64
    80000500:	8082                	ret
    x = -xx;
    80000502:	40a00533          	neg	a0,a0
  if (sign && (sign = (xx < 0)))
    80000506:	4305                	li	t1,1
    x = -xx;
    80000508:	bfbd                	j	80000486 <printint+0x12>

000000008000050a <printk>:
}

// Print to the console.
int
printk(char *fmt, ...)
{
    8000050a:	7131                	addi	sp,sp,-192
    8000050c:	fc86                	sd	ra,120(sp)
    8000050e:	f8a2                	sd	s0,112(sp)
    80000510:	f0ca                	sd	s2,96(sp)
    80000512:	0100                	addi	s0,sp,128
    80000514:	892a                	mv	s2,a0
    80000516:	e40c                	sd	a1,8(s0)
    80000518:	e810                	sd	a2,16(s0)
    8000051a:	ec14                	sd	a3,24(s0)
    8000051c:	f018                	sd	a4,32(s0)
    8000051e:	f41c                	sd	a5,40(s0)
    80000520:	03043823          	sd	a6,48(s0)
    80000524:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if (panicking == 0)
    80000528:	0000b797          	auipc	a5,0xb
    8000052c:	1cc7a783          	lw	a5,460(a5) # 8000b6f4 <panicking>
    80000530:	cf9d                	beqz	a5,8000056e <printk+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000532:	00840793          	addi	a5,s0,8
    80000536:	f8f43423          	sd	a5,-120(s0)
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    8000053a:	00094503          	lbu	a0,0(s2)
    8000053e:	22050663          	beqz	a0,8000076a <printk+0x260>
    80000542:	f4a6                	sd	s1,104(sp)
    80000544:	ecce                	sd	s3,88(sp)
    80000546:	e8d2                	sd	s4,80(sp)
    80000548:	e4d6                	sd	s5,72(sp)
    8000054a:	e0da                	sd	s6,64(sp)
    8000054c:	fc5e                	sd	s7,56(sp)
    8000054e:	f862                	sd	s8,48(sp)
    80000550:	f06a                	sd	s10,32(sp)
    80000552:	ec6e                	sd	s11,24(sp)
    80000554:	4a01                	li	s4,0
    if (cx != '%') {
    80000556:	02500993          	li	s3,37
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if (c0 == 'u') {
    8000055a:	07500c13          	li	s8,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if (c0 == 'x') {
    8000055e:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if (c0 == 'p') {
    80000562:	07000d93          	li	s11,112
      printint(va_arg(ap, uint64), 10, 0);
    80000566:	4b29                	li	s6,10
    if (c0 == 'd') {
    80000568:	06400b93          	li	s7,100
    8000056c:	a015                	j	80000590 <printk+0x86>
    acquire(&pr.lock);
    8000056e:	00013517          	auipc	a0,0x13
    80000572:	25a50513          	addi	a0,a0,602 # 800137c8 <pr>
    80000576:	6b2000ef          	jal	80000c28 <acquire>
    8000057a:	bf65                	j	80000532 <printk+0x28>
      consputc(cx);
    8000057c:	d0fff0ef          	jal	8000028a <consputc>
      continue;
    80000580:	84d2                	mv	s1,s4
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    80000582:	2485                	addiw	s1,s1,1
    80000584:	8a26                	mv	s4,s1
    80000586:	94ca                	add	s1,s1,s2
    80000588:	0004c503          	lbu	a0,0(s1)
    8000058c:	1c050663          	beqz	a0,80000758 <printk+0x24e>
    if (cx != '%') {
    80000590:	ff3516e3          	bne	a0,s3,8000057c <printk+0x72>
    i++;
    80000594:	001a079b          	addiw	a5,s4,1
    80000598:	84be                	mv	s1,a5
    c0 = fmt[i + 0] & 0xff;
    8000059a:	00f90733          	add	a4,s2,a5
    8000059e:	00074a83          	lbu	s5,0(a4)
    if (c0)
    800005a2:	200a8963          	beqz	s5,800007b4 <printk+0x2aa>
      c1 = fmt[i + 1] & 0xff;
    800005a6:	00174683          	lbu	a3,1(a4)
    if (c1)
    800005aa:	1e068c63          	beqz	a3,800007a2 <printk+0x298>
    if (c0 == 'd') {
    800005ae:	037a8863          	beq	s5,s7,800005de <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    800005b2:	f94a8713          	addi	a4,s5,-108
    800005b6:	00173713          	seqz	a4,a4
    800005ba:	f9c68613          	addi	a2,a3,-100
    800005be:	ee05                	bnez	a2,800005f6 <printk+0xec>
    800005c0:	cb1d                	beqz	a4,800005f6 <printk+0xec>
      printint(va_arg(ap, uint64), 10, 1);
    800005c2:	f8843783          	ld	a5,-120(s0)
    800005c6:	00878713          	addi	a4,a5,8
    800005ca:	f8e43423          	sd	a4,-120(s0)
    800005ce:	4605                	li	a2,1
    800005d0:	85da                	mv	a1,s6
    800005d2:	6388                	ld	a0,0(a5)
    800005d4:	ea1ff0ef          	jal	80000474 <printint>
      i += 1;
    800005d8:	002a049b          	addiw	s1,s4,2
    800005dc:	b75d                	j	80000582 <printk+0x78>
      printint(va_arg(ap, int), 10, 1);
    800005de:	f8843783          	ld	a5,-120(s0)
    800005e2:	00878713          	addi	a4,a5,8
    800005e6:	f8e43423          	sd	a4,-120(s0)
    800005ea:	4605                	li	a2,1
    800005ec:	85da                	mv	a1,s6
    800005ee:	4388                	lw	a0,0(a5)
    800005f0:	e85ff0ef          	jal	80000474 <printint>
    800005f4:	b779                	j	80000582 <printk+0x78>
      c2 = fmt[i + 2] & 0xff;
    800005f6:	97ca                	add	a5,a5,s2
    800005f8:	8636                	mv	a2,a3
    800005fa:	0027c683          	lbu	a3,2(a5)
    800005fe:	a2c9                	j	800007c0 <printk+0x2b6>
      printint(va_arg(ap, uint64), 10, 1);
    80000600:	f8843783          	ld	a5,-120(s0)
    80000604:	00878713          	addi	a4,a5,8
    80000608:	f8e43423          	sd	a4,-120(s0)
    8000060c:	4605                	li	a2,1
    8000060e:	45a9                	li	a1,10
    80000610:	6388                	ld	a0,0(a5)
    80000612:	e63ff0ef          	jal	80000474 <printint>
      i += 2;
    80000616:	003a049b          	addiw	s1,s4,3
    8000061a:	b7a5                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint32), 10, 0);
    8000061c:	f8843783          	ld	a5,-120(s0)
    80000620:	00878713          	addi	a4,a5,8
    80000624:	f8e43423          	sd	a4,-120(s0)
    80000628:	4601                	li	a2,0
    8000062a:	85da                	mv	a1,s6
    8000062c:	0007e503          	lwu	a0,0(a5)
    80000630:	e45ff0ef          	jal	80000474 <printint>
    80000634:	b7b9                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000636:	f8843783          	ld	a5,-120(s0)
    8000063a:	00878713          	addi	a4,a5,8
    8000063e:	f8e43423          	sd	a4,-120(s0)
    80000642:	4601                	li	a2,0
    80000644:	85da                	mv	a1,s6
    80000646:	6388                	ld	a0,0(a5)
    80000648:	e2dff0ef          	jal	80000474 <printint>
      i += 1;
    8000064c:	002a049b          	addiw	s1,s4,2
    80000650:	bf0d                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000652:	f8843783          	ld	a5,-120(s0)
    80000656:	00878713          	addi	a4,a5,8
    8000065a:	f8e43423          	sd	a4,-120(s0)
    8000065e:	4601                	li	a2,0
    80000660:	45a9                	li	a1,10
    80000662:	6388                	ld	a0,0(a5)
    80000664:	e11ff0ef          	jal	80000474 <printint>
      i += 2;
    80000668:	003a049b          	addiw	s1,s4,3
    8000066c:	bf19                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint32), 16, 0);
    8000066e:	f8843783          	ld	a5,-120(s0)
    80000672:	00878713          	addi	a4,a5,8
    80000676:	f8e43423          	sd	a4,-120(s0)
    8000067a:	4601                	li	a2,0
    8000067c:	45c1                	li	a1,16
    8000067e:	0007e503          	lwu	a0,0(a5)
    80000682:	df3ff0ef          	jal	80000474 <printint>
    80000686:	bdf5                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    80000688:	f8843783          	ld	a5,-120(s0)
    8000068c:	00878713          	addi	a4,a5,8
    80000690:	f8e43423          	sd	a4,-120(s0)
    80000694:	45c1                	li	a1,16
    80000696:	6388                	ld	a0,0(a5)
    80000698:	dddff0ef          	jal	80000474 <printint>
      i += 1;
    8000069c:	002a049b          	addiw	s1,s4,2
    800006a0:	b5cd                	j	80000582 <printk+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    800006a2:	f8843783          	ld	a5,-120(s0)
    800006a6:	00878713          	addi	a4,a5,8
    800006aa:	f8e43423          	sd	a4,-120(s0)
    800006ae:	4601                	li	a2,0
    800006b0:	45c1                	li	a1,16
    800006b2:	6388                	ld	a0,0(a5)
    800006b4:	dc1ff0ef          	jal	80000474 <printint>
      i += 2;
    800006b8:	003a049b          	addiw	s1,s4,3
    800006bc:	b5d9                	j	80000582 <printk+0x78>
    800006be:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    800006c0:	f8843783          	ld	a5,-120(s0)
    800006c4:	00878713          	addi	a4,a5,8
    800006c8:	f8e43423          	sd	a4,-120(s0)
    800006cc:	0007ba83          	ld	s5,0(a5)
  consputc('0');
    800006d0:	03000513          	li	a0,48
    800006d4:	bb7ff0ef          	jal	8000028a <consputc>
  consputc('x');
    800006d8:	07800513          	li	a0,120
    800006dc:	bafff0ef          	jal	8000028a <consputc>
    800006e0:	4a41                	li	s4,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006e2:	00008c97          	auipc	s9,0x8
    800006e6:	05ec8c93          	addi	s9,s9,94 # 80008740 <digits>
    800006ea:	03cad793          	srli	a5,s5,0x3c
    800006ee:	97e6                	add	a5,a5,s9
    800006f0:	0007c503          	lbu	a0,0(a5)
    800006f4:	b97ff0ef          	jal	8000028a <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006f8:	0a92                	slli	s5,s5,0x4
    800006fa:	3a7d                	addiw	s4,s4,-1
    800006fc:	fe0a17e3          	bnez	s4,800006ea <printk+0x1e0>
    80000700:	7ca2                	ld	s9,40(sp)
    80000702:	b541                	j	80000582 <printk+0x78>
    } else if (c0 == 'c') {
      consputc(va_arg(ap, uint));
    80000704:	f8843783          	ld	a5,-120(s0)
    80000708:	00878713          	addi	a4,a5,8
    8000070c:	f8e43423          	sd	a4,-120(s0)
    80000710:	4388                	lw	a0,0(a5)
    80000712:	b79ff0ef          	jal	8000028a <consputc>
    80000716:	b5b5                	j	80000582 <printk+0x78>
    } else if (c0 == 's') {
      if ((s = va_arg(ap, char *)) == 0)
    80000718:	f8843783          	ld	a5,-120(s0)
    8000071c:	00878713          	addi	a4,a5,8
    80000720:	f8e43423          	sd	a4,-120(s0)
    80000724:	0007ba03          	ld	s4,0(a5)
    80000728:	000a0d63          	beqz	s4,80000742 <printk+0x238>
        s = "(null)";
      for (; *s; s++)
    8000072c:	000a4503          	lbu	a0,0(s4)
    80000730:	e40509e3          	beqz	a0,80000582 <printk+0x78>
        consputc(*s);
    80000734:	b57ff0ef          	jal	8000028a <consputc>
      for (; *s; s++)
    80000738:	0a05                	addi	s4,s4,1
    8000073a:	000a4503          	lbu	a0,0(s4)
    8000073e:	f97d                	bnez	a0,80000734 <printk+0x22a>
    80000740:	b589                	j	80000582 <printk+0x78>
        s = "(null)";
    80000742:	00008a17          	auipc	s4,0x8
    80000746:	8c6a0a13          	addi	s4,s4,-1850 # 80008008 <etext+0x8>
      for (; *s; s++)
    8000074a:	02800513          	li	a0,40
    8000074e:	b7dd                	j	80000734 <printk+0x22a>
    } else if (c0 == '%') {
      consputc('%');
    80000750:	8556                	mv	a0,s5
    80000752:	b39ff0ef          	jal	8000028a <consputc>
    80000756:	b535                	j	80000582 <printk+0x78>
    80000758:	74a6                	ld	s1,104(sp)
    8000075a:	69e6                	ld	s3,88(sp)
    8000075c:	6a46                	ld	s4,80(sp)
    8000075e:	6aa6                	ld	s5,72(sp)
    80000760:	6b06                	ld	s6,64(sp)
    80000762:	7be2                	ld	s7,56(sp)
    80000764:	7c42                	ld	s8,48(sp)
    80000766:	7d02                	ld	s10,32(sp)
    80000768:	6de2                	ld	s11,24(sp)
      consputc(c0);
    }
  }
  va_end(ap);

  if (panicking == 0)
    8000076a:	0000b797          	auipc	a5,0xb
    8000076e:	f8a7a783          	lw	a5,-118(a5) # 8000b6f4 <panicking>
    80000772:	c38d                	beqz	a5,80000794 <printk+0x28a>
    release(&pr.lock);

  return 0;
}
    80000774:	4501                	li	a0,0
    80000776:	70e6                	ld	ra,120(sp)
    80000778:	7446                	ld	s0,112(sp)
    8000077a:	7906                	ld	s2,96(sp)
    8000077c:	6129                	addi	sp,sp,192
    8000077e:	8082                	ret
    80000780:	74a6                	ld	s1,104(sp)
    80000782:	69e6                	ld	s3,88(sp)
    80000784:	6a46                	ld	s4,80(sp)
    80000786:	6aa6                	ld	s5,72(sp)
    80000788:	6b06                	ld	s6,64(sp)
    8000078a:	7be2                	ld	s7,56(sp)
    8000078c:	7c42                	ld	s8,48(sp)
    8000078e:	7d02                	ld	s10,32(sp)
    80000790:	6de2                	ld	s11,24(sp)
    80000792:	bfe1                	j	8000076a <printk+0x260>
    release(&pr.lock);
    80000794:	00013517          	auipc	a0,0x13
    80000798:	03450513          	addi	a0,a0,52 # 800137c8 <pr>
    8000079c:	514000ef          	jal	80000cb0 <release>
  return 0;
    800007a0:	bfd1                	j	80000774 <printk+0x26a>
    if (c0 == 'd') {
    800007a2:	e37a8ee3          	beq	s5,s7,800005de <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    800007a6:	f94a8713          	addi	a4,s5,-108
    800007aa:	00173713          	seqz	a4,a4
    800007ae:	8636                	mv	a2,a3
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    800007b0:	4781                	li	a5,0
    800007b2:	a00d                	j	800007d4 <printk+0x2ca>
    } else if (c0 == 'l' && c1 == 'd') {
    800007b4:	f94a8713          	addi	a4,s5,-108
    800007b8:	00173713          	seqz	a4,a4
    c1 = c2 = 0;
    800007bc:	8656                	mv	a2,s5
    800007be:	86d6                	mv	a3,s5
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    800007c0:	f9460793          	addi	a5,a2,-108
    800007c4:	0017b793          	seqz	a5,a5
    800007c8:	8ff9                	and	a5,a5,a4
    800007ca:	f9c68593          	addi	a1,a3,-100
    800007ce:	e199                	bnez	a1,800007d4 <printk+0x2ca>
    800007d0:	e20798e3          	bnez	a5,80000600 <printk+0xf6>
    } else if (c0 == 'u') {
    800007d4:	e58a84e3          	beq	s5,s8,8000061c <printk+0x112>
    } else if (c0 == 'l' && c1 == 'u') {
    800007d8:	f8b60593          	addi	a1,a2,-117
    800007dc:	e199                	bnez	a1,800007e2 <printk+0x2d8>
    800007de:	e4071ce3          	bnez	a4,80000636 <printk+0x12c>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    800007e2:	f8b68593          	addi	a1,a3,-117
    800007e6:	e199                	bnez	a1,800007ec <printk+0x2e2>
    800007e8:	e60795e3          	bnez	a5,80000652 <printk+0x148>
    } else if (c0 == 'x') {
    800007ec:	e9aa81e3          	beq	s5,s10,8000066e <printk+0x164>
    } else if (c0 == 'l' && c1 == 'x') {
    800007f0:	f8860613          	addi	a2,a2,-120
    800007f4:	e219                	bnez	a2,800007fa <printk+0x2f0>
    800007f6:	e80719e3          	bnez	a4,80000688 <printk+0x17e>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    800007fa:	f8868693          	addi	a3,a3,-120
    800007fe:	e299                	bnez	a3,80000804 <printk+0x2fa>
    80000800:	ea0791e3          	bnez	a5,800006a2 <printk+0x198>
    } else if (c0 == 'p') {
    80000804:	ebba8de3          	beq	s5,s11,800006be <printk+0x1b4>
    } else if (c0 == 'c') {
    80000808:	06300793          	li	a5,99
    8000080c:	eefa8ce3          	beq	s5,a5,80000704 <printk+0x1fa>
    } else if (c0 == 's') {
    80000810:	07300793          	li	a5,115
    80000814:	f0fa82e3          	beq	s5,a5,80000718 <printk+0x20e>
    } else if (c0 == '%') {
    80000818:	02500793          	li	a5,37
    8000081c:	f2fa8ae3          	beq	s5,a5,80000750 <printk+0x246>
    } else if (c0 == 0) {
    80000820:	f60a80e3          	beqz	s5,80000780 <printk+0x276>
      consputc('%');
    80000824:	02500513          	li	a0,37
    80000828:	a63ff0ef          	jal	8000028a <consputc>
      consputc(c0);
    8000082c:	8556                	mv	a0,s5
    8000082e:	a5dff0ef          	jal	8000028a <consputc>
    80000832:	bb81                	j	80000582 <printk+0x78>

0000000080000834 <panic>:

void
panic(char *s)
{
    80000834:	1101                	addi	sp,sp,-32
    80000836:	ec06                	sd	ra,24(sp)
    80000838:	e822                	sd	s0,16(sp)
    8000083a:	e426                	sd	s1,8(sp)
    8000083c:	e04a                	sd	s2,0(sp)
    8000083e:	1000                	addi	s0,sp,32
    80000840:	892a                	mv	s2,a0
  panicking = 1;
    80000842:	4485                	li	s1,1
    80000844:	0000b797          	auipc	a5,0xb
    80000848:	ea97a823          	sw	s1,-336(a5) # 8000b6f4 <panicking>
  printk("panic: ");
    8000084c:	00007517          	auipc	a0,0x7
    80000850:	7cc50513          	addi	a0,a0,1996 # 80008018 <etext+0x18>
    80000854:	cb7ff0ef          	jal	8000050a <printk>
  printk("%s\n", s);
    80000858:	85ca                	mv	a1,s2
    8000085a:	00007517          	auipc	a0,0x7
    8000085e:	7c650513          	addi	a0,a0,1990 # 80008020 <etext+0x20>
    80000862:	ca9ff0ef          	jal	8000050a <printk>
  panicked = 1; // freeze uart output from other CPUs
    80000866:	0000b797          	auipc	a5,0xb
    8000086a:	e897a523          	sw	s1,-374(a5) # 8000b6f0 <panicked>
  for (;;)
    8000086e:	a001                	j	8000086e <panic+0x3a>

0000000080000870 <printkinit>:
    ;
}

void
printkinit(void)
{
    80000870:	1141                	addi	sp,sp,-16
    80000872:	e406                	sd	ra,8(sp)
    80000874:	e022                	sd	s0,0(sp)
    80000876:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000878:	00007597          	auipc	a1,0x7
    8000087c:	7b058593          	addi	a1,a1,1968 # 80008028 <etext+0x28>
    80000880:	00013517          	auipc	a0,0x13
    80000884:	f4850513          	addi	a0,a0,-184 # 800137c8 <pr>
    80000888:	320000ef          	jal	80000ba8 <initlock>
}
    8000088c:	60a2                	ld	ra,8(sp)
    8000088e:	6402                	ld	s0,0(sp)
    80000890:	0141                	addi	sp,sp,16
    80000892:	8082                	ret

0000000080000894 <uartinit>:
extern volatile int panicking; // from printk.c
extern volatile int panicked;  // from printk.c

void
uartinit(void)
{
    80000894:	1141                	addi	sp,sp,-16
    80000896:	e406                	sd	ra,8(sp)
    80000898:	e022                	sd	s0,0(sp)
    8000089a:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    8000089c:	100007b7          	lui	a5,0x10000
    800008a0:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800008a4:	10000737          	lui	a4,0x10000
    800008a8:	f8000693          	li	a3,-128
    800008ac:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800008b0:	468d                	li	a3,3
    800008b2:	10000637          	lui	a2,0x10000
    800008b6:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800008ba:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800008be:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800008c2:	8732                	mv	a4,a2
    800008c4:	461d                	li	a2,7
    800008c6:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800008ca:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    800008ce:	00007597          	auipc	a1,0x7
    800008d2:	76258593          	addi	a1,a1,1890 # 80008030 <etext+0x30>
    800008d6:	00013517          	auipc	a0,0x13
    800008da:	f0a50513          	addi	a0,a0,-246 # 800137e0 <tx_lock>
    800008de:	2ca000ef          	jal	80000ba8 <initlock>
}
    800008e2:	60a2                	ld	ra,8(sp)
    800008e4:	6402                	ld	s0,0(sp)
    800008e6:	0141                	addi	sp,sp,16
    800008e8:	8082                	ret

00000000800008ea <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800008ea:	715d                	addi	sp,sp,-80
    800008ec:	e486                	sd	ra,72(sp)
    800008ee:	e0a2                	sd	s0,64(sp)
    800008f0:	fc26                	sd	s1,56(sp)
    800008f2:	ec56                	sd	s5,24(sp)
    800008f4:	0880                	addi	s0,sp,80
    800008f6:	8aaa                	mv	s5,a0
    800008f8:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008fa:	00013517          	auipc	a0,0x13
    800008fe:	ee650513          	addi	a0,a0,-282 # 800137e0 <tx_lock>
    80000902:	326000ef          	jal	80000c28 <acquire>

  int i = 0;
  while (i < n) {
    80000906:	06905963          	blez	s1,80000978 <uartwrite+0x8e>
    8000090a:	f84a                	sd	s2,48(sp)
    8000090c:	f44e                	sd	s3,40(sp)
    8000090e:	f052                	sd	s4,32(sp)
    80000910:	e85a                	sd	s6,16(sp)
    80000912:	e45e                	sd	s7,8(sp)
    80000914:	8a56                	mv	s4,s5
    80000916:	9aa6                	add	s5,s5,s1
    while (tx_busy != 0) {
    80000918:	0000b917          	auipc	s2,0xb
    8000091c:	de490913          	addi	s2,s2,-540 # 8000b6fc <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000920:	0000b997          	auipc	s3,0xb
    80000924:	dd898993          	addi	s3,s3,-552 # 8000b6f8 <tx_chan>
      release(&tx_lock);
    80000928:	00013497          	auipc	s1,0x13
    8000092c:	eb848493          	addi	s1,s1,-328 # 800137e0 <tx_lock>
      sleep();
      acquire(&tx_lock);
    }
    WriteReg(THR, buf[i]);
    80000930:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    80000934:	4b05                	li	s6,1
    80000936:	a805                	j	80000966 <uartwrite+0x7c>
      sleep_prepare(&tx_chan);
    80000938:	854e                	mv	a0,s3
    8000093a:	67c010ef          	jal	80001fb6 <sleep_prepare>
      release(&tx_lock);
    8000093e:	8526                	mv	a0,s1
    80000940:	370000ef          	jal	80000cb0 <release>
      sleep();
    80000944:	6ae010ef          	jal	80001ff2 <sleep>
      acquire(&tx_lock);
    80000948:	8526                	mv	a0,s1
    8000094a:	2de000ef          	jal	80000c28 <acquire>
    while (tx_busy != 0) {
    8000094e:	00092783          	lw	a5,0(s2)
    80000952:	f3fd                	bnez	a5,80000938 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80000954:	000a4783          	lbu	a5,0(s4)
    80000958:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    8000095c:	01692023          	sw	s6,0(s2)
  while (i < n) {
    80000960:	0a05                	addi	s4,s4,1
    80000962:	015a0663          	beq	s4,s5,8000096e <uartwrite+0x84>
    while (tx_busy != 0) {
    80000966:	00092783          	lw	a5,0(s2)
    8000096a:	f7f9                	bnez	a5,80000938 <uartwrite+0x4e>
    8000096c:	b7e5                	j	80000954 <uartwrite+0x6a>
    8000096e:	7942                	ld	s2,48(sp)
    80000970:	79a2                	ld	s3,40(sp)
    80000972:	7a02                	ld	s4,32(sp)
    80000974:	6b42                	ld	s6,16(sp)
    80000976:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000978:	00013517          	auipc	a0,0x13
    8000097c:	e6850513          	addi	a0,a0,-408 # 800137e0 <tx_lock>
    80000980:	330000ef          	jal	80000cb0 <release>
}
    80000984:	60a6                	ld	ra,72(sp)
    80000986:	6406                	ld	s0,64(sp)
    80000988:	74e2                	ld	s1,56(sp)
    8000098a:	6ae2                	ld	s5,24(sp)
    8000098c:	6161                	addi	sp,sp,80
    8000098e:	8082                	ret

0000000080000990 <uartputc_sync>:
// interrupts, for use by kernel printk() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000990:	1101                	addi	sp,sp,-32
    80000992:	ec06                	sd	ra,24(sp)
    80000994:	e822                	sd	s0,16(sp)
    80000996:	e426                	sd	s1,8(sp)
    80000998:	1000                	addi	s0,sp,32
    8000099a:	84aa                	mv	s1,a0
  if (panicking == 0)
    8000099c:	0000b797          	auipc	a5,0xb
    800009a0:	d587a783          	lw	a5,-680(a5) # 8000b6f4 <panicking>
    800009a4:	cf95                	beqz	a5,800009e0 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009a6:	0000b797          	auipc	a5,0xb
    800009aa:	d4a7a783          	lw	a5,-694(a5) # 8000b6f0 <panicked>
    800009ae:	ef85                	bnez	a5,800009e6 <uartputc_sync+0x56>
    for (;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    800009b0:	10000737          	lui	a4,0x10000
    800009b4:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    800009b6:	00074783          	lbu	a5,0(a4)
    800009ba:	0207f793          	andi	a5,a5,32
    800009be:	dfe5                	beqz	a5,800009b6 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    800009c0:	0ff4f513          	zext.b	a0,s1
    800009c4:	100007b7          	lui	a5,0x10000
    800009c8:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if (panicking == 0)
    800009cc:	0000b797          	auipc	a5,0xb
    800009d0:	d287a783          	lw	a5,-728(a5) # 8000b6f4 <panicking>
    800009d4:	cb91                	beqz	a5,800009e8 <uartputc_sync+0x58>
    pop_off();
}
    800009d6:	60e2                	ld	ra,24(sp)
    800009d8:	6442                	ld	s0,16(sp)
    800009da:	64a2                	ld	s1,8(sp)
    800009dc:	6105                	addi	sp,sp,32
    800009de:	8082                	ret
    push_off();
    800009e0:	20e000ef          	jal	80000bee <push_off>
    800009e4:	b7c9                	j	800009a6 <uartputc_sync+0x16>
    for (;;)
    800009e6:	a001                	j	800009e6 <uartputc_sync+0x56>
    pop_off();
    800009e8:	280000ef          	jal	80000c68 <pop_off>
}
    800009ec:	b7ed                	j	800009d6 <uartputc_sync+0x46>

00000000800009ee <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009ee:	1101                	addi	sp,sp,-32
    800009f0:	ec06                	sd	ra,24(sp)
    800009f2:	e822                	sd	s0,16(sp)
    800009f4:	e426                	sd	s1,8(sp)
    800009f6:	e04a                	sd	s2,0(sp)
    800009f8:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009fa:	100007b7          	lui	a5,0x10000
    800009fe:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  acquire(&tx_lock);
    80000a02:	00013517          	auipc	a0,0x13
    80000a06:	dde50513          	addi	a0,a0,-546 # 800137e0 <tx_lock>
    80000a0a:	21e000ef          	jal	80000c28 <acquire>
  if (ReadReg(LSR) & LSR_TX_IDLE) {
    80000a0e:	100007b7          	lui	a5,0x10000
    80000a12:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80000a16:	0207f793          	andi	a5,a5,32
    80000a1a:	e78d                	bnez	a5,80000a44 <uartintr+0x56>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    80000a1c:	00013517          	auipc	a0,0x13
    80000a20:	dc450513          	addi	a0,a0,-572 # 800137e0 <tx_lock>
    80000a24:	28c000ef          	jal	80000cb0 <release>
  if (ReadReg(LSR) & LSR_RX_READY) {
    80000a28:	100004b7          	lui	s1,0x10000
    80000a2c:	0495                	addi	s1,s1,5 # 10000005 <_entry-0x6ffffffb>
    return ReadReg(RHR);
    80000a2e:	10000937          	lui	s2,0x10000
  if (ReadReg(LSR) & LSR_RX_READY) {
    80000a32:	0004c783          	lbu	a5,0(s1)
    80000a36:	8b85                	andi	a5,a5,1
    80000a38:	c38d                	beqz	a5,80000a5a <uartintr+0x6c>
    return ReadReg(RHR);
    80000a3a:	00094503          	lbu	a0,0(s2) # 10000000 <_entry-0x70000000>
  // read and process incoming characters, if any.
  while (1) {
    int c = uartgetc();
    if (c == -1)
      break;
    consoleintr(c);
    80000a3e:	87fff0ef          	jal	800002bc <consoleintr>
  while (1) {
    80000a42:	bfc5                	j	80000a32 <uartintr+0x44>
    tx_busy = 0;
    80000a44:	0000b797          	auipc	a5,0xb
    80000a48:	ca07ac23          	sw	zero,-840(a5) # 8000b6fc <tx_busy>
    wakeup(&tx_chan);
    80000a4c:	0000b517          	auipc	a0,0xb
    80000a50:	cac50513          	addi	a0,a0,-852 # 8000b6f8 <tx_chan>
    80000a54:	5ce010ef          	jal	80002022 <wakeup>
    80000a58:	b7d1                	j	80000a1c <uartintr+0x2e>
  }
}
    80000a5a:	60e2                	ld	ra,24(sp)
    80000a5c:	6442                	ld	s0,16(sp)
    80000a5e:	64a2                	ld	s1,8(sp)
    80000a60:	6902                	ld	s2,0(sp)
    80000a62:	6105                	addi	sp,sp,32
    80000a64:	8082                	ret

0000000080000a66 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a66:	1101                	addi	sp,sp,-32
    80000a68:	ec06                	sd	ra,24(sp)
    80000a6a:	e822                	sd	s0,16(sp)
    80000a6c:	e426                	sd	s1,8(sp)
    80000a6e:	e04a                	sd	s2,0(sp)
    80000a70:	1000                	addi	s0,sp,32
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    80000a72:	00025797          	auipc	a5,0x25
    80000a76:	24e78793          	addi	a5,a5,590 # 80025cc0 <end>
    80000a7a:	00f53733          	sltu	a4,a0,a5
    80000a7e:	47c5                	li	a5,17
    80000a80:	07ee                	slli	a5,a5,0x1b
    80000a82:	17fd                	addi	a5,a5,-1
    80000a84:	00a7b7b3          	sltu	a5,a5,a0
    80000a88:	8fd9                	or	a5,a5,a4
    80000a8a:	ef95                	bnez	a5,80000ac6 <kfree+0x60>
    80000a8c:	84aa                	mv	s1,a0
    80000a8e:	03451793          	slli	a5,a0,0x34
    80000a92:	eb95                	bnez	a5,80000ac6 <kfree+0x60>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a94:	6605                	lui	a2,0x1
    80000a96:	4585                	li	a1,1
    80000a98:	250000ef          	jal	80000ce8 <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000a9c:	00013917          	auipc	s2,0x13
    80000aa0:	d5c90913          	addi	s2,s2,-676 # 800137f8 <kmem>
    80000aa4:	854a                	mv	a0,s2
    80000aa6:	182000ef          	jal	80000c28 <acquire>
  r->next = kmem.freelist;
    80000aaa:	01893783          	ld	a5,24(s2)
    80000aae:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000ab0:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000ab4:	854a                	mv	a0,s2
    80000ab6:	1fa000ef          	jal	80000cb0 <release>
}
    80000aba:	60e2                	ld	ra,24(sp)
    80000abc:	6442                	ld	s0,16(sp)
    80000abe:	64a2                	ld	s1,8(sp)
    80000ac0:	6902                	ld	s2,0(sp)
    80000ac2:	6105                	addi	sp,sp,32
    80000ac4:	8082                	ret
    panic("kfree");
    80000ac6:	00007517          	auipc	a0,0x7
    80000aca:	57250513          	addi	a0,a0,1394 # 80008038 <etext+0x38>
    80000ace:	d67ff0ef          	jal	80000834 <panic>

0000000080000ad2 <freerange>:
{
    80000ad2:	7179                	addi	sp,sp,-48
    80000ad4:	f406                	sd	ra,40(sp)
    80000ad6:	f022                	sd	s0,32(sp)
    80000ad8:	ec26                	sd	s1,24(sp)
    80000ada:	1800                	addi	s0,sp,48
  p = (char *)PGROUNDUP((uint64)pa_start);
    80000adc:	6785                	lui	a5,0x1
    80000ade:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000ae2:	00e504b3          	add	s1,a0,a4
    80000ae6:	777d                	lui	a4,0xfffff
    80000ae8:	8cf9                	and	s1,s1,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000aea:	94be                	add	s1,s1,a5
    80000aec:	0295e263          	bltu	a1,s1,80000b10 <freerange+0x3e>
    80000af0:	e84a                	sd	s2,16(sp)
    80000af2:	e44e                	sd	s3,8(sp)
    80000af4:	e052                	sd	s4,0(sp)
    80000af6:	892e                	mv	s2,a1
    kfree(p);
    80000af8:	8a3a                	mv	s4,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000afa:	89be                	mv	s3,a5
    kfree(p);
    80000afc:	01448533          	add	a0,s1,s4
    80000b00:	f67ff0ef          	jal	80000a66 <kfree>
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000b04:	94ce                	add	s1,s1,s3
    80000b06:	fe997be3          	bgeu	s2,s1,80000afc <freerange+0x2a>
    80000b0a:	6942                	ld	s2,16(sp)
    80000b0c:	69a2                	ld	s3,8(sp)
    80000b0e:	6a02                	ld	s4,0(sp)
}
    80000b10:	70a2                	ld	ra,40(sp)
    80000b12:	7402                	ld	s0,32(sp)
    80000b14:	64e2                	ld	s1,24(sp)
    80000b16:	6145                	addi	sp,sp,48
    80000b18:	8082                	ret

0000000080000b1a <kinit>:
{
    80000b1a:	1141                	addi	sp,sp,-16
    80000b1c:	e406                	sd	ra,8(sp)
    80000b1e:	e022                	sd	s0,0(sp)
    80000b20:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b22:	00007597          	auipc	a1,0x7
    80000b26:	51e58593          	addi	a1,a1,1310 # 80008040 <etext+0x40>
    80000b2a:	00013517          	auipc	a0,0x13
    80000b2e:	cce50513          	addi	a0,a0,-818 # 800137f8 <kmem>
    80000b32:	076000ef          	jal	80000ba8 <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b36:	45c5                	li	a1,17
    80000b38:	05ee                	slli	a1,a1,0x1b
    80000b3a:	00025517          	auipc	a0,0x25
    80000b3e:	18650513          	addi	a0,a0,390 # 80025cc0 <end>
    80000b42:	f91ff0ef          	jal	80000ad2 <freerange>
}
    80000b46:	60a2                	ld	ra,8(sp)
    80000b48:	6402                	ld	s0,0(sp)
    80000b4a:	0141                	addi	sp,sp,16
    80000b4c:	8082                	ret

0000000080000b4e <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b4e:	1101                	addi	sp,sp,-32
    80000b50:	ec06                	sd	ra,24(sp)
    80000b52:	e822                	sd	s0,16(sp)
    80000b54:	e426                	sd	s1,8(sp)
    80000b56:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b58:	00013517          	auipc	a0,0x13
    80000b5c:	ca050513          	addi	a0,a0,-864 # 800137f8 <kmem>
    80000b60:	0c8000ef          	jal	80000c28 <acquire>
  r = kmem.freelist;
    80000b64:	00013497          	auipc	s1,0x13
    80000b68:	cac4b483          	ld	s1,-852(s1) # 80013810 <kmem+0x18>
  if (r)
    80000b6c:	c49d                	beqz	s1,80000b9a <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b6e:	609c                	ld	a5,0(s1)
    80000b70:	00013717          	auipc	a4,0x13
    80000b74:	caf73023          	sd	a5,-864(a4) # 80013810 <kmem+0x18>
  release(&kmem.lock);
    80000b78:	00013517          	auipc	a0,0x13
    80000b7c:	c8050513          	addi	a0,a0,-896 # 800137f8 <kmem>
    80000b80:	130000ef          	jal	80000cb0 <release>

  if (r)
    memset((char *)r, 5, PGSIZE); // fill with junk
    80000b84:	6605                	lui	a2,0x1
    80000b86:	4595                	li	a1,5
    80000b88:	8526                	mv	a0,s1
    80000b8a:	15e000ef          	jal	80000ce8 <memset>
  return (void *)r;
}
    80000b8e:	8526                	mv	a0,s1
    80000b90:	60e2                	ld	ra,24(sp)
    80000b92:	6442                	ld	s0,16(sp)
    80000b94:	64a2                	ld	s1,8(sp)
    80000b96:	6105                	addi	sp,sp,32
    80000b98:	8082                	ret
  release(&kmem.lock);
    80000b9a:	00013517          	auipc	a0,0x13
    80000b9e:	c5e50513          	addi	a0,a0,-930 # 800137f8 <kmem>
    80000ba2:	10e000ef          	jal	80000cb0 <release>
  if (r)
    80000ba6:	b7e5                	j	80000b8e <kalloc+0x40>

0000000080000ba8 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000ba8:	1141                	addi	sp,sp,-16
    80000baa:	e406                	sd	ra,8(sp)
    80000bac:	e022                	sd	s0,0(sp)
    80000bae:	0800                	addi	s0,sp,16
  lk->name = name;
    80000bb0:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000bb2:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bb6:	00053823          	sd	zero,16(a0)
}
    80000bba:	60a2                	ld	ra,8(sp)
    80000bbc:	6402                	ld	s0,0(sp)
    80000bbe:	0141                	addi	sp,sp,16
    80000bc0:	8082                	ret

0000000080000bc2 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000bc2:	411c                	lw	a5,0(a0)
    80000bc4:	e399                	bnez	a5,80000bca <holding+0x8>
    80000bc6:	4501                	li	a0,0
  return r;
}
    80000bc8:	8082                	ret
{
    80000bca:	1101                	addi	sp,sp,-32
    80000bcc:	ec06                	sd	ra,24(sp)
    80000bce:	e822                	sd	s0,16(sp)
    80000bd0:	e426                	sd	s1,8(sp)
    80000bd2:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000bd4:	691c                	ld	a5,16(a0)
    80000bd6:	84be                	mv	s1,a5
    80000bd8:	555000ef          	jal	8000192c <mycpu>
    80000bdc:	40a48533          	sub	a0,s1,a0
    80000be0:	00153513          	seqz	a0,a0
}
    80000be4:	60e2                	ld	ra,24(sp)
    80000be6:	6442                	ld	s0,16(sp)
    80000be8:	64a2                	ld	s1,8(sp)
    80000bea:	6105                	addi	sp,sp,32
    80000bec:	8082                	ret

0000000080000bee <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000bee:	1101                	addi	sp,sp,-32
    80000bf0:	ec06                	sd	ra,24(sp)
    80000bf2:	e822                	sd	s0,16(sp)
    80000bf4:	e426                	sd	s1,8(sp)
    80000bf6:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80000bf8:	100177f3          	csrrci	a5,sstatus,2
    80000bfc:	84be                	mv	s1,a5
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80000bfe:	52f000ef          	jal	8000192c <mycpu>
    80000c02:	5d3c                	lw	a5,120(a0)
    80000c04:	cb99                	beqz	a5,80000c1a <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c06:	527000ef          	jal	8000192c <mycpu>
    80000c0a:	5d3c                	lw	a5,120(a0)
    80000c0c:	2785                	addiw	a5,a5,1
    80000c0e:	dd3c                	sw	a5,120(a0)
}
    80000c10:	60e2                	ld	ra,24(sp)
    80000c12:	6442                	ld	s0,16(sp)
    80000c14:	64a2                	ld	s1,8(sp)
    80000c16:	6105                	addi	sp,sp,32
    80000c18:	8082                	ret
    mycpu()->intena = old;
    80000c1a:	513000ef          	jal	8000192c <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80000c1e:	0014d793          	srli	a5,s1,0x1
    80000c22:	8b85                	andi	a5,a5,1
    mycpu()->intena = old;
    80000c24:	dd7c                	sw	a5,124(a0)
    80000c26:	b7c5                	j	80000c06 <push_off+0x18>

0000000080000c28 <acquire>:
{
    80000c28:	1101                	addi	sp,sp,-32
    80000c2a:	ec06                	sd	ra,24(sp)
    80000c2c:	e822                	sd	s0,16(sp)
    80000c2e:	e426                	sd	s1,8(sp)
    80000c30:	1000                	addi	s0,sp,32
    80000c32:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c34:	fbbff0ef          	jal	80000bee <push_off>
  if (holding(lk))
    80000c38:	8526                	mv	a0,s1
    80000c3a:	f89ff0ef          	jal	80000bc2 <holding>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000c3e:	4705                	li	a4,1
  if (holding(lk))
    80000c40:	ed11                	bnez	a0,80000c5c <acquire+0x34>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000c42:	87ba                	mv	a5,a4
    80000c44:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c48:	2781                	sext.w	a5,a5
    80000c4a:	ffe5                	bnez	a5,80000c42 <acquire+0x1a>
  lk->cpu = mycpu();
    80000c4c:	4e1000ef          	jal	8000192c <mycpu>
    80000c50:	e888                	sd	a0,16(s1)
}
    80000c52:	60e2                	ld	ra,24(sp)
    80000c54:	6442                	ld	s0,16(sp)
    80000c56:	64a2                	ld	s1,8(sp)
    80000c58:	6105                	addi	sp,sp,32
    80000c5a:	8082                	ret
    panic("acquire");
    80000c5c:	00007517          	auipc	a0,0x7
    80000c60:	3ec50513          	addi	a0,a0,1004 # 80008048 <etext+0x48>
    80000c64:	bd1ff0ef          	jal	80000834 <panic>

0000000080000c68 <pop_off>:

void
pop_off(void)
{
    80000c68:	1141                	addi	sp,sp,-16
    80000c6a:	e406                	sd	ra,8(sp)
    80000c6c:	e022                	sd	s0,0(sp)
    80000c6e:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c70:	4bd000ef          	jal	8000192c <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80000c74:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c78:	8b89                	andi	a5,a5,2
  if (intr_get())
    80000c7a:	ef99                	bnez	a5,80000c98 <pop_off+0x30>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80000c7c:	5d3c                	lw	a5,120(a0)
    80000c7e:	02f05363          	blez	a5,80000ca4 <pop_off+0x3c>
    panic("pop_off");
  c->noff -= 1;
    80000c82:	37fd                	addiw	a5,a5,-1
    80000c84:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80000c86:	e789                	bnez	a5,80000c90 <pop_off+0x28>
    80000c88:	5d7c                	lw	a5,124(a0)
    80000c8a:	c399                	beqz	a5,80000c90 <pop_off+0x28>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80000c8c:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80000c90:	60a2                	ld	ra,8(sp)
    80000c92:	6402                	ld	s0,0(sp)
    80000c94:	0141                	addi	sp,sp,16
    80000c96:	8082                	ret
    panic("pop_off - interruptible");
    80000c98:	00007517          	auipc	a0,0x7
    80000c9c:	3b850513          	addi	a0,a0,952 # 80008050 <etext+0x50>
    80000ca0:	b95ff0ef          	jal	80000834 <panic>
    panic("pop_off");
    80000ca4:	00007517          	auipc	a0,0x7
    80000ca8:	3c450513          	addi	a0,a0,964 # 80008068 <etext+0x68>
    80000cac:	b89ff0ef          	jal	80000834 <panic>

0000000080000cb0 <release>:
{
    80000cb0:	1101                	addi	sp,sp,-32
    80000cb2:	ec06                	sd	ra,24(sp)
    80000cb4:	e822                	sd	s0,16(sp)
    80000cb6:	e426                	sd	s1,8(sp)
    80000cb8:	1000                	addi	s0,sp,32
    80000cba:	84aa                	mv	s1,a0
  if (!holding(lk))
    80000cbc:	f07ff0ef          	jal	80000bc2 <holding>
    80000cc0:	cd11                	beqz	a0,80000cdc <release+0x2c>
  lk->cpu = 0;
    80000cc2:	0004b823          	sd	zero,16(s1)
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80000cc6:	0310000f          	fence	rw,w
    80000cca:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000cce:	f9bff0ef          	jal	80000c68 <pop_off>
}
    80000cd2:	60e2                	ld	ra,24(sp)
    80000cd4:	6442                	ld	s0,16(sp)
    80000cd6:	64a2                	ld	s1,8(sp)
    80000cd8:	6105                	addi	sp,sp,32
    80000cda:	8082                	ret
    panic("release");
    80000cdc:	00007517          	auipc	a0,0x7
    80000ce0:	39450513          	addi	a0,a0,916 # 80008070 <etext+0x70>
    80000ce4:	b51ff0ef          	jal	80000834 <panic>

0000000080000ce8 <memset>:
#include "types.h"

void *
memset(void *dst, int c, uint n)
{
    80000ce8:	1141                	addi	sp,sp,-16
    80000cea:	e406                	sd	ra,8(sp)
    80000cec:	e022                	sd	s0,0(sp)
    80000cee:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    80000cf0:	ca19                	beqz	a2,80000d06 <memset+0x1e>
    80000cf2:	87aa                	mv	a5,a0
    80000cf4:	1602                	slli	a2,a2,0x20
    80000cf6:	9201                	srli	a2,a2,0x20
    80000cf8:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000cfc:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    80000d00:	0785                	addi	a5,a5,1
    80000d02:	fee79de3          	bne	a5,a4,80000cfc <memset+0x14>
  }
  return dst;
}
    80000d06:	60a2                	ld	ra,8(sp)
    80000d08:	6402                	ld	s0,0(sp)
    80000d0a:	0141                	addi	sp,sp,16
    80000d0c:	8082                	ret

0000000080000d0e <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d0e:	1141                	addi	sp,sp,-16
    80000d10:	e406                	sd	ra,8(sp)
    80000d12:	e022                	sd	s0,0(sp)
    80000d14:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while (n-- > 0) {
    80000d16:	c61d                	beqz	a2,80000d44 <memcmp+0x36>
    80000d18:	1602                	slli	a2,a2,0x20
    80000d1a:	9201                	srli	a2,a2,0x20
    80000d1c:	00c506b3          	add	a3,a0,a2
    if (*s1 != *s2)
    80000d20:	00054783          	lbu	a5,0(a0)
    80000d24:	0005c703          	lbu	a4,0(a1)
    80000d28:	00e79863          	bne	a5,a4,80000d38 <memcmp+0x2a>
      return *s1 - *s2;
    s1++, s2++;
    80000d2c:	0505                	addi	a0,a0,1
    80000d2e:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    80000d30:	fed518e3          	bne	a0,a3,80000d20 <memcmp+0x12>
  }

  return 0;
    80000d34:	4501                	li	a0,0
    80000d36:	a019                	j	80000d3c <memcmp+0x2e>
      return *s1 - *s2;
    80000d38:	40e7853b          	subw	a0,a5,a4
}
    80000d3c:	60a2                	ld	ra,8(sp)
    80000d3e:	6402                	ld	s0,0(sp)
    80000d40:	0141                	addi	sp,sp,16
    80000d42:	8082                	ret
  return 0;
    80000d44:	4501                	li	a0,0
    80000d46:	bfdd                	j	80000d3c <memcmp+0x2e>

0000000080000d48 <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    80000d48:	1141                	addi	sp,sp,-16
    80000d4a:	e406                	sd	ra,8(sp)
    80000d4c:	e022                	sd	s0,0(sp)
    80000d4e:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    80000d50:	c205                	beqz	a2,80000d70 <memmove+0x28>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    80000d52:	02a5e363          	bltu	a1,a0,80000d78 <memmove+0x30>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    80000d56:	1602                	slli	a2,a2,0x20
    80000d58:	9201                	srli	a2,a2,0x20
    80000d5a:	00c587b3          	add	a5,a1,a2
{
    80000d5e:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d60:	0585                	addi	a1,a1,1
    80000d62:	0705                	addi	a4,a4,1
    80000d64:	fff5c683          	lbu	a3,-1(a1)
    80000d68:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    80000d6c:	feb79ae3          	bne	a5,a1,80000d60 <memmove+0x18>

  return dst;
}
    80000d70:	60a2                	ld	ra,8(sp)
    80000d72:	6402                	ld	s0,0(sp)
    80000d74:	0141                	addi	sp,sp,16
    80000d76:	8082                	ret
  if (s < d && s + n > d) {
    80000d78:	02061693          	slli	a3,a2,0x20
    80000d7c:	9281                	srli	a3,a3,0x20
    80000d7e:	00d58733          	add	a4,a1,a3
    80000d82:	fce57ae3          	bgeu	a0,a4,80000d56 <memmove+0xe>
    d += n;
    80000d86:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    80000d88:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    80000d8c:	1782                	slli	a5,a5,0x20
    80000d8e:	9381                	srli	a5,a5,0x20
    80000d90:	fff7c793          	not	a5,a5
    80000d94:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d96:	177d                	addi	a4,a4,-1
    80000d98:	16fd                	addi	a3,a3,-1
    80000d9a:	00074603          	lbu	a2,0(a4)
    80000d9e:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000da2:	fee79ae3          	bne	a5,a4,80000d96 <memmove+0x4e>
    80000da6:	b7e9                	j	80000d70 <memmove+0x28>

0000000080000da8 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    80000da8:	1141                	addi	sp,sp,-16
    80000daa:	e406                	sd	ra,8(sp)
    80000dac:	e022                	sd	s0,0(sp)
    80000dae:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000db0:	f99ff0ef          	jal	80000d48 <memmove>
}
    80000db4:	60a2                	ld	ra,8(sp)
    80000db6:	6402                	ld	s0,0(sp)
    80000db8:	0141                	addi	sp,sp,16
    80000dba:	8082                	ret

0000000080000dbc <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000dbc:	1141                	addi	sp,sp,-16
    80000dbe:	e406                	sd	ra,8(sp)
    80000dc0:	e022                	sd	s0,0(sp)
    80000dc2:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    80000dc4:	ce11                	beqz	a2,80000de0 <strncmp+0x24>
    80000dc6:	00054783          	lbu	a5,0(a0)
    80000dca:	cf89                	beqz	a5,80000de4 <strncmp+0x28>
    80000dcc:	0005c703          	lbu	a4,0(a1)
    80000dd0:	00f71a63          	bne	a4,a5,80000de4 <strncmp+0x28>
    n--, p++, q++;
    80000dd4:	367d                	addiw	a2,a2,-1
    80000dd6:	0505                	addi	a0,a0,1
    80000dd8:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    80000dda:	f675                	bnez	a2,80000dc6 <strncmp+0xa>
  if (n == 0)
    return 0;
    80000ddc:	4501                	li	a0,0
    80000dde:	a801                	j	80000dee <strncmp+0x32>
    80000de0:	4501                	li	a0,0
    80000de2:	a031                	j	80000dee <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    80000de4:	00054503          	lbu	a0,0(a0)
    80000de8:	0005c783          	lbu	a5,0(a1)
    80000dec:	9d1d                	subw	a0,a0,a5
}
    80000dee:	60a2                	ld	ra,8(sp)
    80000df0:	6402                	ld	s0,0(sp)
    80000df2:	0141                	addi	sp,sp,16
    80000df4:	8082                	ret

0000000080000df6 <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    80000df6:	1141                	addi	sp,sp,-16
    80000df8:	e406                	sd	ra,8(sp)
    80000dfa:	e022                	sd	s0,0(sp)
    80000dfc:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    80000dfe:	87aa                	mv	a5,a0
    80000e00:	a011                	j	80000e04 <strncpy+0xe>
    80000e02:	8636                	mv	a2,a3
    80000e04:	02c05863          	blez	a2,80000e34 <strncpy+0x3e>
    80000e08:	fff6069b          	addiw	a3,a2,-1
    80000e0c:	8836                	mv	a6,a3
    80000e0e:	0785                	addi	a5,a5,1
    80000e10:	0005c703          	lbu	a4,0(a1)
    80000e14:	fee78fa3          	sb	a4,-1(a5)
    80000e18:	0585                	addi	a1,a1,1
    80000e1a:	f765                	bnez	a4,80000e02 <strncpy+0xc>
    ;
  while (n-- > 0)
    80000e1c:	873e                	mv	a4,a5
    80000e1e:	01005b63          	blez	a6,80000e34 <strncpy+0x3e>
    80000e22:	9fb1                	addw	a5,a5,a2
    80000e24:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000e26:	0705                	addi	a4,a4,1
    80000e28:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    80000e2c:	40e786bb          	subw	a3,a5,a4
    80000e30:	fed04be3          	bgtz	a3,80000e26 <strncpy+0x30>
  return os;
}
    80000e34:	60a2                	ld	ra,8(sp)
    80000e36:	6402                	ld	s0,0(sp)
    80000e38:	0141                	addi	sp,sp,16
    80000e3a:	8082                	ret

0000000080000e3c <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    80000e3c:	1141                	addi	sp,sp,-16
    80000e3e:	e406                	sd	ra,8(sp)
    80000e40:	e022                	sd	s0,0(sp)
    80000e42:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    80000e44:	02c05363          	blez	a2,80000e6a <safestrcpy+0x2e>
    80000e48:	fff6069b          	addiw	a3,a2,-1
    80000e4c:	1682                	slli	a3,a3,0x20
    80000e4e:	9281                	srli	a3,a3,0x20
    80000e50:	96ae                	add	a3,a3,a1
    80000e52:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    80000e54:	00d58963          	beq	a1,a3,80000e66 <safestrcpy+0x2a>
    80000e58:	0585                	addi	a1,a1,1
    80000e5a:	0785                	addi	a5,a5,1
    80000e5c:	fff5c703          	lbu	a4,-1(a1)
    80000e60:	fee78fa3          	sb	a4,-1(a5)
    80000e64:	fb65                	bnez	a4,80000e54 <safestrcpy+0x18>
    ;
  *s = 0;
    80000e66:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e6a:	60a2                	ld	ra,8(sp)
    80000e6c:	6402                	ld	s0,0(sp)
    80000e6e:	0141                	addi	sp,sp,16
    80000e70:	8082                	ret

0000000080000e72 <strlen>:

int
strlen(const char *s)
{
    80000e72:	1141                	addi	sp,sp,-16
    80000e74:	e406                	sd	ra,8(sp)
    80000e76:	e022                	sd	s0,0(sp)
    80000e78:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    80000e7a:	00054783          	lbu	a5,0(a0)
    80000e7e:	cf91                	beqz	a5,80000e9a <strlen+0x28>
    80000e80:	00150793          	addi	a5,a0,1
    80000e84:	86be                	mv	a3,a5
    80000e86:	0785                	addi	a5,a5,1
    80000e88:	fff7c703          	lbu	a4,-1(a5)
    80000e8c:	ff65                	bnez	a4,80000e84 <strlen+0x12>
    80000e8e:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    80000e92:	60a2                	ld	ra,8(sp)
    80000e94:	6402                	ld	s0,0(sp)
    80000e96:	0141                	addi	sp,sp,16
    80000e98:	8082                	ret
  for (n = 0; s[n]; n++)
    80000e9a:	4501                	li	a0,0
    80000e9c:	bfdd                	j	80000e92 <strlen+0x20>

0000000080000e9e <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e9e:	1141                	addi	sp,sp,-16
    80000ea0:	e406                	sd	ra,8(sp)
    80000ea2:	e022                	sd	s0,0(sp)
    80000ea4:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80000ea6:	273000ef          	jal	80001918 <cpuid>
    shminit();          // shared memory table
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000eaa:	0000b717          	auipc	a4,0xb
    80000eae:	85670713          	addi	a4,a4,-1962 # 8000b700 <started>
  if (cpuid() == 0) {
    80000eb2:	c51d                	beqz	a0,80000ee0 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000eb4:	431c                	lw	a5,0(a4)
    80000eb6:	0230000f          	fence	r,rw
    80000eba:	2781                	sext.w	a5,a5
    80000ebc:	dfe5                	beqz	a5,80000eb4 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000ebe:	25b000ef          	jal	80001918 <cpuid>
    80000ec2:	85aa                	mv	a1,a0
    80000ec4:	00007517          	auipc	a0,0x7
    80000ec8:	1d450513          	addi	a0,a0,468 # 80008098 <etext+0x98>
    80000ecc:	e3eff0ef          	jal	8000050a <printk>
    kvminithart();  // turn on paging
    80000ed0:	086000ef          	jal	80000f56 <kvminithart>
    trapinithart(); // install kernel trap vector
    80000ed4:	03d010ef          	jal	80002710 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000ed8:	431040ef          	jal	80005b08 <plicinithart>
  }

  scheduler();
    80000edc:	70d000ef          	jal	80001de8 <scheduler>
    consoleinit();
    80000ee0:	d50ff0ef          	jal	80000430 <consoleinit>
    printkinit();
    80000ee4:	98dff0ef          	jal	80000870 <printkinit>
    printk("\n");
    80000ee8:	00007517          	auipc	a0,0x7
    80000eec:	19050513          	addi	a0,a0,400 # 80008078 <etext+0x78>
    80000ef0:	e1aff0ef          	jal	8000050a <printk>
    printk("xv6 kernel is booting\n");
    80000ef4:	00007517          	auipc	a0,0x7
    80000ef8:	18c50513          	addi	a0,a0,396 # 80008080 <etext+0x80>
    80000efc:	e0eff0ef          	jal	8000050a <printk>
    printk("\n");
    80000f00:	00007517          	auipc	a0,0x7
    80000f04:	17850513          	addi	a0,a0,376 # 80008078 <etext+0x78>
    80000f08:	e02ff0ef          	jal	8000050a <printk>
    kinit();            // physical page allocator
    80000f0c:	c0fff0ef          	jal	80000b1a <kinit>
    kvminit();          // create kernel page table
    80000f10:	2d2000ef          	jal	800011e2 <kvminit>
    kvminithart();      // turn on paging
    80000f14:	042000ef          	jal	80000f56 <kvminithart>
    procinit();         // process table
    80000f18:	14b000ef          	jal	80001862 <procinit>
    trapinit();         // trap vectors
    80000f1c:	7d0010ef          	jal	800026ec <trapinit>
    trapinithart();     // install kernel trap vector
    80000f20:	7f0010ef          	jal	80002710 <trapinithart>
    plicinit();         // set up interrupt controller
    80000f24:	3cb040ef          	jal	80005aee <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000f28:	3e1040ef          	jal	80005b08 <plicinithart>
    binit();            // buffer cache
    80000f2c:	74d010ef          	jal	80002e78 <binit>
    iinit();            // inode table
    80000f30:	49e020ef          	jal	800033ce <iinit>
    fileinit();         // file table
    80000f34:	4cc030ef          	jal	80004400 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f38:	4c7040ef          	jal	80005bfe <virtio_disk_init>
    shminit();          // shared memory table
    80000f3c:	16a050ef          	jal	800060a6 <shminit>
    userinit();         // first user process
    80000f40:	4fd000ef          	jal	80001c3c <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000f44:	0000a797          	auipc	a5,0xa
    80000f48:	7bc78793          	addi	a5,a5,1980 # 8000b700 <started>
    80000f4c:	4705                	li	a4,1
    80000f4e:	0310000f          	fence	rw,w
    80000f52:	c398                	sw	a4,0(a5)
    80000f54:	b761                	j	80000edc <main+0x3e>

0000000080000f56 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000f56:	1141                	addi	sp,sp,-16
    80000f58:	e406                	sd	ra,8(sp)
    80000f5a:	e022                	sd	s0,0(sp)
    80000f5c:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f5e:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000f62:	0000a797          	auipc	a5,0xa
    80000f66:	7a67b783          	ld	a5,1958(a5) # 8000b708 <kernel_pagetable>
    80000f6a:	83b1                	srli	a5,a5,0xc
    80000f6c:	577d                	li	a4,-1
    80000f6e:	177e                	slli	a4,a4,0x3f
    80000f70:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    80000f72:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f76:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f7a:	60a2                	ld	ra,8(sp)
    80000f7c:	6402                	ld	s0,0(sp)
    80000f7e:	0141                	addi	sp,sp,16
    80000f80:	8082                	ret

0000000080000f82 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f82:	7139                	addi	sp,sp,-64
    80000f84:	fc06                	sd	ra,56(sp)
    80000f86:	f822                	sd	s0,48(sp)
    80000f88:	f426                	sd	s1,40(sp)
    80000f8a:	f04a                	sd	s2,32(sp)
    80000f8c:	ec4e                	sd	s3,24(sp)
    80000f8e:	e852                	sd	s4,16(sp)
    80000f90:	e456                	sd	s5,8(sp)
    80000f92:	e05a                	sd	s6,0(sp)
    80000f94:	0080                	addi	s0,sp,64
    80000f96:	84aa                	mv	s1,a0
    80000f98:	89ae                	mv	s3,a1
    80000f9a:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    80000f9c:	57fd                	li	a5,-1
    80000f9e:	83e9                	srli	a5,a5,0x1a
    80000fa0:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80000fa2:	4ab1                	li	s5,12
  if (va >= MAXVA)
    80000fa4:	04b7e263          	bltu	a5,a1,80000fe8 <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80000fa8:	0149d933          	srl	s2,s3,s4
    80000fac:	1ff97913          	andi	s2,s2,511
    80000fb0:	090e                	slli	s2,s2,0x3
    80000fb2:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80000fb4:	00093483          	ld	s1,0(s2)
    80000fb8:	0014f793          	andi	a5,s1,1
    80000fbc:	cf85                	beqz	a5,80000ff4 <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000fbe:	80a9                	srli	s1,s1,0xa
    80000fc0:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--) {
    80000fc2:	3a5d                	addiw	s4,s4,-9
    80000fc4:	ff5a12e3          	bne	s4,s5,80000fa8 <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80000fc8:	00c9d513          	srli	a0,s3,0xc
    80000fcc:	1ff57513          	andi	a0,a0,511
    80000fd0:	050e                	slli	a0,a0,0x3
    80000fd2:	9526                	add	a0,a0,s1
}
    80000fd4:	70e2                	ld	ra,56(sp)
    80000fd6:	7442                	ld	s0,48(sp)
    80000fd8:	74a2                	ld	s1,40(sp)
    80000fda:	7902                	ld	s2,32(sp)
    80000fdc:	69e2                	ld	s3,24(sp)
    80000fde:	6a42                	ld	s4,16(sp)
    80000fe0:	6aa2                	ld	s5,8(sp)
    80000fe2:	6b02                	ld	s6,0(sp)
    80000fe4:	6121                	addi	sp,sp,64
    80000fe6:	8082                	ret
    panic("walk");
    80000fe8:	00007517          	auipc	a0,0x7
    80000fec:	0c850513          	addi	a0,a0,200 # 800080b0 <etext+0xb0>
    80000ff0:	845ff0ef          	jal	80000834 <panic>
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    80000ff4:	020b0263          	beqz	s6,80001018 <walk+0x96>
    80000ff8:	b57ff0ef          	jal	80000b4e <kalloc>
    80000ffc:	84aa                	mv	s1,a0
    80000ffe:	d979                	beqz	a0,80000fd4 <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    80001000:	6605                	lui	a2,0x1
    80001002:	4581                	li	a1,0
    80001004:	ce5ff0ef          	jal	80000ce8 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001008:	00c4d793          	srli	a5,s1,0xc
    8000100c:	07aa                	slli	a5,a5,0xa
    8000100e:	0017e793          	ori	a5,a5,1
    80001012:	00f93023          	sd	a5,0(s2)
    80001016:	b775                	j	80000fc2 <walk+0x40>
        return 0;
    80001018:	4501                	li	a0,0
    8000101a:	bf6d                	j	80000fd4 <walk+0x52>

000000008000101c <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    8000101c:	57fd                	li	a5,-1
    8000101e:	83e9                	srli	a5,a5,0x1a
    80001020:	00b7f463          	bgeu	a5,a1,80001028 <walkaddr+0xc>
    return 0;
    80001024:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001026:	8082                	ret
{
    80001028:	1141                	addi	sp,sp,-16
    8000102a:	e406                	sd	ra,8(sp)
    8000102c:	e022                	sd	s0,0(sp)
    8000102e:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80001030:	4601                	li	a2,0
    80001032:	f51ff0ef          	jal	80000f82 <walk>
  if (pte == 0)
    80001036:	c901                	beqz	a0,80001046 <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    80001038:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    8000103a:	0117f693          	andi	a3,a5,17
    8000103e:	4745                	li	a4,17
    return 0;
    80001040:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    80001042:	00e68663          	beq	a3,a4,8000104e <walkaddr+0x32>
}
    80001046:	60a2                	ld	ra,8(sp)
    80001048:	6402                	ld	s0,0(sp)
    8000104a:	0141                	addi	sp,sp,16
    8000104c:	8082                	ret
  pa = PTE2PA(*pte);
    8000104e:	83a9                	srli	a5,a5,0xa
    80001050:	00c79513          	slli	a0,a5,0xc
  return pa;
    80001054:	bfcd                	j	80001046 <walkaddr+0x2a>

0000000080001056 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001056:	715d                	addi	sp,sp,-80
    80001058:	e486                	sd	ra,72(sp)
    8000105a:	e0a2                	sd	s0,64(sp)
    8000105c:	fc26                	sd	s1,56(sp)
    8000105e:	f84a                	sd	s2,48(sp)
    80001060:	f44e                	sd	s3,40(sp)
    80001062:	f052                	sd	s4,32(sp)
    80001064:	ec56                	sd	s5,24(sp)
    80001066:	e85a                	sd	s6,16(sp)
    80001068:	e45e                	sd	s7,8(sp)
    8000106a:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    8000106c:	03459793          	slli	a5,a1,0x34
    80001070:	eba1                	bnez	a5,800010c0 <mappages+0x6a>
    80001072:	8a2a                	mv	s4,a0
    80001074:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    80001076:	03461793          	slli	a5,a2,0x34
    8000107a:	eba9                	bnez	a5,800010cc <mappages+0x76>
    panic("mappages: size not aligned");

  if (size == 0)
    8000107c:	ce31                	beqz	a2,800010d8 <mappages+0x82>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    8000107e:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    80001082:	80060613          	addi	a2,a2,-2048
    80001086:	00b60933          	add	s2,a2,a1
  a = va;
    8000108a:	84ae                	mv	s1,a1
  for (;;) {
    if ((pte = walk(pagetable, a, 1)) == 0)
    8000108c:	4b05                	li	s6,1
    8000108e:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    80001092:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001094:	865a                	mv	a2,s6
    80001096:	85a6                	mv	a1,s1
    80001098:	8552                	mv	a0,s4
    8000109a:	ee9ff0ef          	jal	80000f82 <walk>
    8000109e:	c929                	beqz	a0,800010f0 <mappages+0x9a>
    if (*pte & PTE_V)
    800010a0:	611c                	ld	a5,0(a0)
    800010a2:	8b85                	andi	a5,a5,1
    800010a4:	e3a1                	bnez	a5,800010e4 <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800010a6:	013487b3          	add	a5,s1,s3
    800010aa:	83b1                	srli	a5,a5,0xc
    800010ac:	07aa                	slli	a5,a5,0xa
    800010ae:	0157e7b3          	or	a5,a5,s5
    800010b2:	0017e793          	ori	a5,a5,1
    800010b6:	e11c                	sd	a5,0(a0)
    if (a == last)
    800010b8:	05248863          	beq	s1,s2,80001108 <mappages+0xb2>
    a += PGSIZE;
    800010bc:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010be:	bfd9                	j	80001094 <mappages+0x3e>
    panic("mappages: va not aligned");
    800010c0:	00007517          	auipc	a0,0x7
    800010c4:	ff850513          	addi	a0,a0,-8 # 800080b8 <etext+0xb8>
    800010c8:	f6cff0ef          	jal	80000834 <panic>
    panic("mappages: size not aligned");
    800010cc:	00007517          	auipc	a0,0x7
    800010d0:	00c50513          	addi	a0,a0,12 # 800080d8 <etext+0xd8>
    800010d4:	f60ff0ef          	jal	80000834 <panic>
    panic("mappages: size");
    800010d8:	00007517          	auipc	a0,0x7
    800010dc:	02050513          	addi	a0,a0,32 # 800080f8 <etext+0xf8>
    800010e0:	f54ff0ef          	jal	80000834 <panic>
      panic("mappages: remap");
    800010e4:	00007517          	auipc	a0,0x7
    800010e8:	02450513          	addi	a0,a0,36 # 80008108 <etext+0x108>
    800010ec:	f48ff0ef          	jal	80000834 <panic>
      return -1;
    800010f0:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800010f2:	60a6                	ld	ra,72(sp)
    800010f4:	6406                	ld	s0,64(sp)
    800010f6:	74e2                	ld	s1,56(sp)
    800010f8:	7942                	ld	s2,48(sp)
    800010fa:	79a2                	ld	s3,40(sp)
    800010fc:	7a02                	ld	s4,32(sp)
    800010fe:	6ae2                	ld	s5,24(sp)
    80001100:	6b42                	ld	s6,16(sp)
    80001102:	6ba2                	ld	s7,8(sp)
    80001104:	6161                	addi	sp,sp,80
    80001106:	8082                	ret
  return 0;
    80001108:	4501                	li	a0,0
    8000110a:	b7e5                	j	800010f2 <mappages+0x9c>

000000008000110c <kvmmap>:
{
    8000110c:	1141                	addi	sp,sp,-16
    8000110e:	e406                	sd	ra,8(sp)
    80001110:	e022                	sd	s0,0(sp)
    80001112:	0800                	addi	s0,sp,16
    80001114:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001116:	86b2                	mv	a3,a2
    80001118:	863e                	mv	a2,a5
    8000111a:	f3dff0ef          	jal	80001056 <mappages>
    8000111e:	e509                	bnez	a0,80001128 <kvmmap+0x1c>
}
    80001120:	60a2                	ld	ra,8(sp)
    80001122:	6402                	ld	s0,0(sp)
    80001124:	0141                	addi	sp,sp,16
    80001126:	8082                	ret
    panic("kvmmap");
    80001128:	00007517          	auipc	a0,0x7
    8000112c:	ff050513          	addi	a0,a0,-16 # 80008118 <etext+0x118>
    80001130:	f04ff0ef          	jal	80000834 <panic>

0000000080001134 <kvmmake>:
{
    80001134:	1101                	addi	sp,sp,-32
    80001136:	ec06                	sd	ra,24(sp)
    80001138:	e822                	sd	s0,16(sp)
    8000113a:	e426                	sd	s1,8(sp)
    8000113c:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    8000113e:	a11ff0ef          	jal	80000b4e <kalloc>
    80001142:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    80001144:	6605                	lui	a2,0x1
    80001146:	4581                	li	a1,0
    80001148:	ba1ff0ef          	jal	80000ce8 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    8000114c:	4719                	li	a4,6
    8000114e:	6685                	lui	a3,0x1
    80001150:	10000637          	lui	a2,0x10000
    80001154:	85b2                	mv	a1,a2
    80001156:	8526                	mv	a0,s1
    80001158:	fb5ff0ef          	jal	8000110c <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    8000115c:	4719                	li	a4,6
    8000115e:	6685                	lui	a3,0x1
    80001160:	10001637          	lui	a2,0x10001
    80001164:	85b2                	mv	a1,a2
    80001166:	8526                	mv	a0,s1
    80001168:	fa5ff0ef          	jal	8000110c <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    8000116c:	4719                	li	a4,6
    8000116e:	040006b7          	lui	a3,0x4000
    80001172:	0c000637          	lui	a2,0xc000
    80001176:	85b2                	mv	a1,a2
    80001178:	8526                	mv	a0,s1
    8000117a:	f93ff0ef          	jal	8000110c <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    8000117e:	4729                	li	a4,10
    80001180:	80007697          	auipc	a3,0x80007
    80001184:	e8068693          	addi	a3,a3,-384 # 8000 <_entry-0x7fff8000>
    80001188:	4605                	li	a2,1
    8000118a:	067e                	slli	a2,a2,0x1f
    8000118c:	85b2                	mv	a1,a2
    8000118e:	8526                	mv	a0,s1
    80001190:	f7dff0ef          	jal	8000110c <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    80001194:	4719                	li	a4,6
    80001196:	00007697          	auipc	a3,0x7
    8000119a:	e6a68693          	addi	a3,a3,-406 # 80008000 <etext>
    8000119e:	47c5                	li	a5,17
    800011a0:	07ee                	slli	a5,a5,0x1b
    800011a2:	40d786b3          	sub	a3,a5,a3
    800011a6:	00007617          	auipc	a2,0x7
    800011aa:	e5a60613          	addi	a2,a2,-422 # 80008000 <etext>
    800011ae:	85b2                	mv	a1,a2
    800011b0:	8526                	mv	a0,s1
    800011b2:	f5bff0ef          	jal	8000110c <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800011b6:	4729                	li	a4,10
    800011b8:	6685                	lui	a3,0x1
    800011ba:	00006617          	auipc	a2,0x6
    800011be:	e4660613          	addi	a2,a2,-442 # 80007000 <_trampoline>
    800011c2:	040005b7          	lui	a1,0x4000
    800011c6:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800011c8:	05b2                	slli	a1,a1,0xc
    800011ca:	8526                	mv	a0,s1
    800011cc:	f41ff0ef          	jal	8000110c <kvmmap>
  proc_mapstacks(kpgtbl);
    800011d0:	8526                	mv	a0,s1
    800011d2:	5ec000ef          	jal	800017be <proc_mapstacks>
}
    800011d6:	8526                	mv	a0,s1
    800011d8:	60e2                	ld	ra,24(sp)
    800011da:	6442                	ld	s0,16(sp)
    800011dc:	64a2                	ld	s1,8(sp)
    800011de:	6105                	addi	sp,sp,32
    800011e0:	8082                	ret

00000000800011e2 <kvminit>:
{
    800011e2:	1141                	addi	sp,sp,-16
    800011e4:	e406                	sd	ra,8(sp)
    800011e6:	e022                	sd	s0,0(sp)
    800011e8:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800011ea:	f4bff0ef          	jal	80001134 <kvmmake>
    800011ee:	0000a797          	auipc	a5,0xa
    800011f2:	50a7bd23          	sd	a0,1306(a5) # 8000b708 <kernel_pagetable>
}
    800011f6:	60a2                	ld	ra,8(sp)
    800011f8:	6402                	ld	s0,0(sp)
    800011fa:	0141                	addi	sp,sp,16
    800011fc:	8082                	ret

00000000800011fe <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    800011fe:	1101                	addi	sp,sp,-32
    80001200:	ec06                	sd	ra,24(sp)
    80001202:	e822                	sd	s0,16(sp)
    80001204:	e426                	sd	s1,8(sp)
    80001206:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    80001208:	947ff0ef          	jal	80000b4e <kalloc>
    8000120c:	84aa                	mv	s1,a0
  if (pagetable == 0)
    8000120e:	c509                	beqz	a0,80001218 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80001210:	6605                	lui	a2,0x1
    80001212:	4581                	li	a1,0
    80001214:	ad5ff0ef          	jal	80000ce8 <memset>
  return pagetable;
}
    80001218:	8526                	mv	a0,s1
    8000121a:	60e2                	ld	ra,24(sp)
    8000121c:	6442                	ld	s0,16(sp)
    8000121e:	64a2                	ld	s1,8(sp)
    80001220:	6105                	addi	sp,sp,32
    80001222:	8082                	ret

0000000080001224 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001224:	7139                	addi	sp,sp,-64
    80001226:	fc06                	sd	ra,56(sp)
    80001228:	f822                	sd	s0,48(sp)
    8000122a:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    8000122c:	03459793          	slli	a5,a1,0x34
    80001230:	e38d                	bnez	a5,80001252 <uvmunmap+0x2e>
    80001232:	f04a                	sd	s2,32(sp)
    80001234:	ec4e                	sd	s3,24(sp)
    80001236:	e852                	sd	s4,16(sp)
    80001238:	e456                	sd	s5,8(sp)
    8000123a:	e05a                	sd	s6,0(sp)
    8000123c:	8a2a                	mv	s4,a0
    8000123e:	892e                	mv	s2,a1
    80001240:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    80001242:	0632                	slli	a2,a2,0xc
    80001244:	00b609b3          	add	s3,a2,a1
    80001248:	6b05                	lui	s6,0x1
    8000124a:	0535f963          	bgeu	a1,s3,8000129c <uvmunmap+0x78>
    8000124e:	f426                	sd	s1,40(sp)
    80001250:	a015                	j	80001274 <uvmunmap+0x50>
    80001252:	f426                	sd	s1,40(sp)
    80001254:	f04a                	sd	s2,32(sp)
    80001256:	ec4e                	sd	s3,24(sp)
    80001258:	e852                	sd	s4,16(sp)
    8000125a:	e456                	sd	s5,8(sp)
    8000125c:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    8000125e:	00007517          	auipc	a0,0x7
    80001262:	ec250513          	addi	a0,a0,-318 # 80008120 <etext+0x120>
    80001266:	dceff0ef          	jal	80000834 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    8000126a:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    8000126e:	995a                	add	s2,s2,s6
    80001270:	03397563          	bgeu	s2,s3,8000129a <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    80001274:	4601                	li	a2,0
    80001276:	85ca                	mv	a1,s2
    80001278:	8552                	mv	a0,s4
    8000127a:	d09ff0ef          	jal	80000f82 <walk>
    8000127e:	84aa                	mv	s1,a0
    80001280:	d57d                	beqz	a0,8000126e <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    80001282:	611c                	ld	a5,0(a0)
    80001284:	0017f713          	andi	a4,a5,1
    80001288:	d37d                	beqz	a4,8000126e <uvmunmap+0x4a>
    if (do_free) {
    8000128a:	fe0a80e3          	beqz	s5,8000126a <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    8000128e:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    80001290:	00c79513          	slli	a0,a5,0xc
    80001294:	fd2ff0ef          	jal	80000a66 <kfree>
    80001298:	bfc9                	j	8000126a <uvmunmap+0x46>
    8000129a:	74a2                	ld	s1,40(sp)
    8000129c:	7902                	ld	s2,32(sp)
    8000129e:	69e2                	ld	s3,24(sp)
    800012a0:	6a42                	ld	s4,16(sp)
    800012a2:	6aa2                	ld	s5,8(sp)
    800012a4:	6b02                	ld	s6,0(sp)
  }
}
    800012a6:	70e2                	ld	ra,56(sp)
    800012a8:	7442                	ld	s0,48(sp)
    800012aa:	6121                	addi	sp,sp,64
    800012ac:	8082                	ret

00000000800012ae <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800012ae:	1101                	addi	sp,sp,-32
    800012b0:	ec06                	sd	ra,24(sp)
    800012b2:	e822                	sd	s0,16(sp)
    800012b4:	e426                	sd	s1,8(sp)
    800012b6:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    800012b8:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    800012ba:	00b67d63          	bgeu	a2,a1,800012d4 <uvmdealloc+0x26>
    800012be:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    800012c0:	6785                	lui	a5,0x1
    800012c2:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012c4:	00f60733          	add	a4,a2,a5
    800012c8:	76fd                	lui	a3,0xfffff
    800012ca:	8f75                	and	a4,a4,a3
    800012cc:	97ae                	add	a5,a5,a1
    800012ce:	8ff5                	and	a5,a5,a3
    800012d0:	00f76863          	bltu	a4,a5,800012e0 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800012d4:	8526                	mv	a0,s1
    800012d6:	60e2                	ld	ra,24(sp)
    800012d8:	6442                	ld	s0,16(sp)
    800012da:	64a2                	ld	s1,8(sp)
    800012dc:	6105                	addi	sp,sp,32
    800012de:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800012e0:	8f99                	sub	a5,a5,a4
    800012e2:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800012e4:	4685                	li	a3,1
    800012e6:	0007861b          	sext.w	a2,a5
    800012ea:	85ba                	mv	a1,a4
    800012ec:	f39ff0ef          	jal	80001224 <uvmunmap>
    800012f0:	b7d5                	j	800012d4 <uvmdealloc+0x26>

00000000800012f2 <uvmalloc>:
  if (newsz < oldsz)
    800012f2:	0ab66163          	bltu	a2,a1,80001394 <uvmalloc+0xa2>
{
    800012f6:	715d                	addi	sp,sp,-80
    800012f8:	e486                	sd	ra,72(sp)
    800012fa:	e0a2                	sd	s0,64(sp)
    800012fc:	f84a                	sd	s2,48(sp)
    800012fe:	f052                	sd	s4,32(sp)
    80001300:	ec56                	sd	s5,24(sp)
    80001302:	e45e                	sd	s7,8(sp)
    80001304:	0880                	addi	s0,sp,80
    80001306:	8aaa                	mv	s5,a0
    80001308:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    8000130a:	6785                	lui	a5,0x1
    8000130c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000130e:	95be                	add	a1,a1,a5
    80001310:	77fd                	lui	a5,0xfffff
    80001312:	00f5f933          	and	s2,a1,a5
    80001316:	8bca                	mv	s7,s2
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001318:	08c97063          	bgeu	s2,a2,80001398 <uvmalloc+0xa6>
    8000131c:	fc26                	sd	s1,56(sp)
    8000131e:	f44e                	sd	s3,40(sp)
    80001320:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    80001322:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001324:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80001328:	827ff0ef          	jal	80000b4e <kalloc>
    8000132c:	84aa                	mv	s1,a0
    if (mem == 0) {
    8000132e:	c50d                	beqz	a0,80001358 <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    80001330:	864e                	mv	a2,s3
    80001332:	4581                	li	a1,0
    80001334:	9b5ff0ef          	jal	80000ce8 <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001338:	875a                	mv	a4,s6
    8000133a:	86a6                	mv	a3,s1
    8000133c:	864e                	mv	a2,s3
    8000133e:	85ca                	mv	a1,s2
    80001340:	8556                	mv	a0,s5
    80001342:	d15ff0ef          	jal	80001056 <mappages>
    80001346:	e915                	bnez	a0,8000137a <uvmalloc+0x88>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001348:	994e                	add	s2,s2,s3
    8000134a:	fd496fe3          	bltu	s2,s4,80001328 <uvmalloc+0x36>
  return newsz;
    8000134e:	8552                	mv	a0,s4
    80001350:	74e2                	ld	s1,56(sp)
    80001352:	79a2                	ld	s3,40(sp)
    80001354:	6b42                	ld	s6,16(sp)
    80001356:	a811                	j	8000136a <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    80001358:	865e                	mv	a2,s7
    8000135a:	85ca                	mv	a1,s2
    8000135c:	8556                	mv	a0,s5
    8000135e:	f51ff0ef          	jal	800012ae <uvmdealloc>
      return 0;
    80001362:	4501                	li	a0,0
    80001364:	74e2                	ld	s1,56(sp)
    80001366:	79a2                	ld	s3,40(sp)
    80001368:	6b42                	ld	s6,16(sp)
}
    8000136a:	60a6                	ld	ra,72(sp)
    8000136c:	6406                	ld	s0,64(sp)
    8000136e:	7942                	ld	s2,48(sp)
    80001370:	7a02                	ld	s4,32(sp)
    80001372:	6ae2                	ld	s5,24(sp)
    80001374:	6ba2                	ld	s7,8(sp)
    80001376:	6161                	addi	sp,sp,80
    80001378:	8082                	ret
      kfree(mem);
    8000137a:	8526                	mv	a0,s1
    8000137c:	eeaff0ef          	jal	80000a66 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001380:	865e                	mv	a2,s7
    80001382:	85ca                	mv	a1,s2
    80001384:	8556                	mv	a0,s5
    80001386:	f29ff0ef          	jal	800012ae <uvmdealloc>
      return 0;
    8000138a:	4501                	li	a0,0
    8000138c:	74e2                	ld	s1,56(sp)
    8000138e:	79a2                	ld	s3,40(sp)
    80001390:	6b42                	ld	s6,16(sp)
    80001392:	bfe1                	j	8000136a <uvmalloc+0x78>
    return oldsz;
    80001394:	852e                	mv	a0,a1
}
    80001396:	8082                	ret
  return newsz;
    80001398:	8532                	mv	a0,a2
    8000139a:	bfc1                	j	8000136a <uvmalloc+0x78>

000000008000139c <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    8000139c:	7179                	addi	sp,sp,-48
    8000139e:	f406                	sd	ra,40(sp)
    800013a0:	f022                	sd	s0,32(sp)
    800013a2:	ec26                	sd	s1,24(sp)
    800013a4:	e84a                	sd	s2,16(sp)
    800013a6:	e44e                	sd	s3,8(sp)
    800013a8:	1800                	addi	s0,sp,48
    800013aa:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    800013ac:	84aa                	mv	s1,a0
    800013ae:	6905                	lui	s2,0x1
    800013b0:	992a                	add	s2,s2,a0
    800013b2:	a811                	j	800013c6 <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if (pte & PTE_V) {
      panic("freewalk: leaf");
    800013b4:	00007517          	auipc	a0,0x7
    800013b8:	d8450513          	addi	a0,a0,-636 # 80008138 <etext+0x138>
    800013bc:	c78ff0ef          	jal	80000834 <panic>
  for (int i = 0; i < 512; i++) {
    800013c0:	04a1                	addi	s1,s1,8
    800013c2:	03248163          	beq	s1,s2,800013e4 <freewalk+0x48>
    pte_t pte = pagetable[i];
    800013c6:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    800013c8:	0017f713          	andi	a4,a5,1
    800013cc:	db75                	beqz	a4,800013c0 <freewalk+0x24>
    800013ce:	00e7f713          	andi	a4,a5,14
    800013d2:	f36d                	bnez	a4,800013b4 <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    800013d4:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800013d6:	00c79513          	slli	a0,a5,0xc
    800013da:	fc3ff0ef          	jal	8000139c <freewalk>
      pagetable[i] = 0;
    800013de:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    800013e2:	bff9                	j	800013c0 <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
    800013e4:	854e                	mv	a0,s3
    800013e6:	e80ff0ef          	jal	80000a66 <kfree>
}
    800013ea:	70a2                	ld	ra,40(sp)
    800013ec:	7402                	ld	s0,32(sp)
    800013ee:	64e2                	ld	s1,24(sp)
    800013f0:	6942                	ld	s2,16(sp)
    800013f2:	69a2                	ld	s3,8(sp)
    800013f4:	6145                	addi	sp,sp,48
    800013f6:	8082                	ret

00000000800013f8 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800013f8:	1101                	addi	sp,sp,-32
    800013fa:	ec06                	sd	ra,24(sp)
    800013fc:	e822                	sd	s0,16(sp)
    800013fe:	e426                	sd	s1,8(sp)
    80001400:	1000                	addi	s0,sp,32
    80001402:	84aa                	mv	s1,a0
  if (sz > 0)
    80001404:	e989                	bnez	a1,80001416 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    80001406:	8526                	mv	a0,s1
    80001408:	f95ff0ef          	jal	8000139c <freewalk>
}
    8000140c:	60e2                	ld	ra,24(sp)
    8000140e:	6442                	ld	s0,16(sp)
    80001410:	64a2                	ld	s1,8(sp)
    80001412:	6105                	addi	sp,sp,32
    80001414:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    80001416:	6785                	lui	a5,0x1
    80001418:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000141a:	95be                	add	a1,a1,a5
    8000141c:	4685                	li	a3,1
    8000141e:	00c5d613          	srli	a2,a1,0xc
    80001422:	4581                	li	a1,0
    80001424:	e01ff0ef          	jal	80001224 <uvmunmap>
    80001428:	bff9                	j	80001406 <uvmfree+0xe>

000000008000142a <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    8000142a:	ca59                	beqz	a2,800014c0 <uvmcopy+0x96>
{
    8000142c:	715d                	addi	sp,sp,-80
    8000142e:	e486                	sd	ra,72(sp)
    80001430:	e0a2                	sd	s0,64(sp)
    80001432:	fc26                	sd	s1,56(sp)
    80001434:	f84a                	sd	s2,48(sp)
    80001436:	f44e                	sd	s3,40(sp)
    80001438:	f052                	sd	s4,32(sp)
    8000143a:	ec56                	sd	s5,24(sp)
    8000143c:	e85a                	sd	s6,16(sp)
    8000143e:	e45e                	sd	s7,8(sp)
    80001440:	0880                	addi	s0,sp,80
    80001442:	8b2a                	mv	s6,a0
    80001444:	8bae                	mv	s7,a1
    80001446:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    80001448:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    8000144a:	6a05                	lui	s4,0x1
    8000144c:	a021                	j	80001454 <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    8000144e:	94d2                	add	s1,s1,s4
    80001450:	0554fc63          	bgeu	s1,s5,800014a8 <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    80001454:	4601                	li	a2,0
    80001456:	85a6                	mv	a1,s1
    80001458:	855a                	mv	a0,s6
    8000145a:	b29ff0ef          	jal	80000f82 <walk>
    8000145e:	d965                	beqz	a0,8000144e <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    80001460:	00053983          	ld	s3,0(a0)
    80001464:	0019f793          	andi	a5,s3,1
    80001468:	d3fd                	beqz	a5,8000144e <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    8000146a:	ee4ff0ef          	jal	80000b4e <kalloc>
    8000146e:	892a                	mv	s2,a0
    80001470:	c11d                	beqz	a0,80001496 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    80001472:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    80001476:	8652                	mv	a2,s4
    80001478:	05b2                	slli	a1,a1,0xc
    8000147a:	8cfff0ef          	jal	80000d48 <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    8000147e:	3ff9f713          	andi	a4,s3,1023
    80001482:	86ca                	mv	a3,s2
    80001484:	8652                	mv	a2,s4
    80001486:	85a6                	mv	a1,s1
    80001488:	855e                	mv	a0,s7
    8000148a:	bcdff0ef          	jal	80001056 <mappages>
    8000148e:	d161                	beqz	a0,8000144e <uvmcopy+0x24>
      kfree(mem);
    80001490:	854a                	mv	a0,s2
    80001492:	dd4ff0ef          	jal	80000a66 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001496:	4685                	li	a3,1
    80001498:	00c4d613          	srli	a2,s1,0xc
    8000149c:	4581                	li	a1,0
    8000149e:	855e                	mv	a0,s7
    800014a0:	d85ff0ef          	jal	80001224 <uvmunmap>
  return -1;
    800014a4:	557d                	li	a0,-1
    800014a6:	a011                	j	800014aa <uvmcopy+0x80>
  return 0;
    800014a8:	4501                	li	a0,0
}
    800014aa:	60a6                	ld	ra,72(sp)
    800014ac:	6406                	ld	s0,64(sp)
    800014ae:	74e2                	ld	s1,56(sp)
    800014b0:	7942                	ld	s2,48(sp)
    800014b2:	79a2                	ld	s3,40(sp)
    800014b4:	7a02                	ld	s4,32(sp)
    800014b6:	6ae2                	ld	s5,24(sp)
    800014b8:	6b42                	ld	s6,16(sp)
    800014ba:	6ba2                	ld	s7,8(sp)
    800014bc:	6161                	addi	sp,sp,80
    800014be:	8082                	ret
  return 0;
    800014c0:	4501                	li	a0,0
}
    800014c2:	8082                	ret

00000000800014c4 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800014c4:	1141                	addi	sp,sp,-16
    800014c6:	e406                	sd	ra,8(sp)
    800014c8:	e022                	sd	s0,0(sp)
    800014ca:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    800014cc:	4601                	li	a2,0
    800014ce:	ab5ff0ef          	jal	80000f82 <walk>
  if (pte == 0)
    800014d2:	c901                	beqz	a0,800014e2 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800014d4:	611c                	ld	a5,0(a0)
    800014d6:	9bbd                	andi	a5,a5,-17
    800014d8:	e11c                	sd	a5,0(a0)
}
    800014da:	60a2                	ld	ra,8(sp)
    800014dc:	6402                	ld	s0,0(sp)
    800014de:	0141                	addi	sp,sp,16
    800014e0:	8082                	ret
    panic("uvmclear");
    800014e2:	00007517          	auipc	a0,0x7
    800014e6:	c6650513          	addi	a0,a0,-922 # 80008148 <etext+0x148>
    800014ea:	b4aff0ef          	jal	80000834 <panic>

00000000800014ee <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    800014ee:	1141                	addi	sp,sp,-16
    800014f0:	e406                	sd	ra,8(sp)
    800014f2:	e022                	sd	s0,0(sp)
    800014f4:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    800014f6:	4601                	li	a2,0
    800014f8:	a8bff0ef          	jal	80000f82 <walk>
  if (pte == 0) {
    800014fc:	c119                	beqz	a0,80001502 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V) {
    800014fe:	6108                	ld	a0,0(a0)
    80001500:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80001502:	60a2                	ld	ra,8(sp)
    80001504:	6402                	ld	s0,0(sp)
    80001506:	0141                	addi	sp,sp,16
    80001508:	8082                	ret

000000008000150a <vmfault>:
{
    8000150a:	7179                	addi	sp,sp,-48
    8000150c:	f406                	sd	ra,40(sp)
    8000150e:	f022                	sd	s0,32(sp)
    80001510:	e052                	sd	s4,0(sp)
    80001512:	1800                	addi	s0,sp,48
    return 0;
    80001514:	4a01                	li	s4,0
  if (va >= psz)
    80001516:	00b66863          	bltu	a2,a1,80001526 <vmfault+0x1c>
}
    8000151a:	8552                	mv	a0,s4
    8000151c:	70a2                	ld	ra,40(sp)
    8000151e:	7402                	ld	s0,32(sp)
    80001520:	6a02                	ld	s4,0(sp)
    80001522:	6145                	addi	sp,sp,48
    80001524:	8082                	ret
    80001526:	ec26                	sd	s1,24(sp)
    80001528:	e44e                	sd	s3,8(sp)
    8000152a:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    8000152c:	77fd                	lui	a5,0xfffff
    8000152e:	00f679b3          	and	s3,a2,a5
  if (ismapped(pagetable, va)) {
    80001532:	85ce                	mv	a1,s3
    80001534:	fbbff0ef          	jal	800014ee <ismapped>
    return 0;
    80001538:	4a01                	li	s4,0
  if (ismapped(pagetable, va)) {
    8000153a:	c501                	beqz	a0,80001542 <vmfault+0x38>
    8000153c:	64e2                	ld	s1,24(sp)
    8000153e:	69a2                	ld	s3,8(sp)
    80001540:	bfe9                	j	8000151a <vmfault+0x10>
    80001542:	e84a                	sd	s2,16(sp)
  mem = (uint64)kalloc();
    80001544:	e0aff0ef          	jal	80000b4e <kalloc>
    80001548:	892a                	mv	s2,a0
  if (mem == 0)
    8000154a:	c915                	beqz	a0,8000157e <vmfault+0x74>
  mem = (uint64)kalloc();
    8000154c:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    8000154e:	6605                	lui	a2,0x1
    80001550:	4581                	li	a1,0
    80001552:	f96ff0ef          	jal	80000ce8 <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    80001556:	4759                	li	a4,22
    80001558:	86ca                	mv	a3,s2
    8000155a:	6605                	lui	a2,0x1
    8000155c:	85ce                	mv	a1,s3
    8000155e:	8526                	mv	a0,s1
    80001560:	af7ff0ef          	jal	80001056 <mappages>
    80001564:	e509                	bnez	a0,8000156e <vmfault+0x64>
    80001566:	64e2                	ld	s1,24(sp)
    80001568:	6942                	ld	s2,16(sp)
    8000156a:	69a2                	ld	s3,8(sp)
    8000156c:	b77d                	j	8000151a <vmfault+0x10>
    kfree((void *)mem);
    8000156e:	854a                	mv	a0,s2
    80001570:	cf6ff0ef          	jal	80000a66 <kfree>
    return 0;
    80001574:	4a01                	li	s4,0
    80001576:	64e2                	ld	s1,24(sp)
    80001578:	6942                	ld	s2,16(sp)
    8000157a:	69a2                	ld	s3,8(sp)
    8000157c:	bf79                	j	8000151a <vmfault+0x10>
    8000157e:	64e2                	ld	s1,24(sp)
    80001580:	6942                	ld	s2,16(sp)
    80001582:	69a2                	ld	s3,8(sp)
    80001584:	bf59                	j	8000151a <vmfault+0x10>

0000000080001586 <copyout>:
  while (len > 0) {
    80001586:	cf49                	beqz	a4,80001620 <copyout+0x9a>
{
    80001588:	7159                	addi	sp,sp,-112
    8000158a:	f486                	sd	ra,104(sp)
    8000158c:	f0a2                	sd	s0,96(sp)
    8000158e:	eca6                	sd	s1,88(sp)
    80001590:	e8ca                	sd	s2,80(sp)
    80001592:	e4ce                	sd	s3,72(sp)
    80001594:	e0d2                	sd	s4,64(sp)
    80001596:	fc56                	sd	s5,56(sp)
    80001598:	f85a                	sd	s6,48(sp)
    8000159a:	f45e                	sd	s7,40(sp)
    8000159c:	f062                	sd	s8,32(sp)
    8000159e:	ec66                	sd	s9,24(sp)
    800015a0:	e86a                	sd	s10,16(sp)
    800015a2:	e46e                	sd	s11,8(sp)
    800015a4:	1880                	addi	s0,sp,112
    800015a6:	8baa                	mv	s7,a0
    800015a8:	8dae                	mv	s11,a1
    800015aa:	8a32                	mv	s4,a2
    800015ac:	8b36                	mv	s6,a3
    800015ae:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    800015b0:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    800015b2:	5cfd                	li	s9,-1
    800015b4:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    800015b8:	6c05                	lui	s8,0x1
    800015ba:	a005                	j	800015da <copyout+0x54>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    800015bc:	409a0533          	sub	a0,s4,s1
    800015c0:	0009061b          	sext.w	a2,s2
    800015c4:	85da                	mv	a1,s6
    800015c6:	954e                	add	a0,a0,s3
    800015c8:	f80ff0ef          	jal	80000d48 <memmove>
    len -= n;
    800015cc:	412a8ab3          	sub	s5,s5,s2
    src += n;
    800015d0:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    800015d2:	01848a33          	add	s4,s1,s8
  while (len > 0) {
    800015d6:	040a8363          	beqz	s5,8000161c <copyout+0x96>
    va0 = PGROUNDDOWN(dstva);
    800015da:	01aa74b3          	and	s1,s4,s10
    if (va0 >= MAXVA)
    800015de:	049ce363          	bltu	s9,s1,80001624 <copyout+0x9e>
    pa0 = walkaddr(pagetable, va0);
    800015e2:	85a6                	mv	a1,s1
    800015e4:	855e                	mv	a0,s7
    800015e6:	a37ff0ef          	jal	8000101c <walkaddr>
    800015ea:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    800015ec:	e909                	bnez	a0,800015fe <copyout+0x78>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    800015ee:	4681                	li	a3,0
    800015f0:	8626                	mv	a2,s1
    800015f2:	85ee                	mv	a1,s11
    800015f4:	855e                	mv	a0,s7
    800015f6:	f15ff0ef          	jal	8000150a <vmfault>
    800015fa:	89aa                	mv	s3,a0
    800015fc:	c521                	beqz	a0,80001644 <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    800015fe:	4601                	li	a2,0
    80001600:	85a6                	mv	a1,s1
    80001602:	855e                	mv	a0,s7
    80001604:	97fff0ef          	jal	80000f82 <walk>
    if ((*pte & PTE_W) == 0)
    80001608:	611c                	ld	a5,0(a0)
    8000160a:	8b91                	andi	a5,a5,4
    8000160c:	cf95                	beqz	a5,80001648 <copyout+0xc2>
    n = PGSIZE - (dstva - va0);
    8000160e:	41448933          	sub	s2,s1,s4
    80001612:	9962                	add	s2,s2,s8
    if (n > len)
    80001614:	fb2af4e3          	bgeu	s5,s2,800015bc <copyout+0x36>
    80001618:	8956                	mv	s2,s5
    8000161a:	b74d                	j	800015bc <copyout+0x36>
  return 0;
    8000161c:	4501                	li	a0,0
    8000161e:	a021                	j	80001626 <copyout+0xa0>
    80001620:	4501                	li	a0,0
}
    80001622:	8082                	ret
      return -1;
    80001624:	557d                	li	a0,-1
}
    80001626:	70a6                	ld	ra,104(sp)
    80001628:	7406                	ld	s0,96(sp)
    8000162a:	64e6                	ld	s1,88(sp)
    8000162c:	6946                	ld	s2,80(sp)
    8000162e:	69a6                	ld	s3,72(sp)
    80001630:	6a06                	ld	s4,64(sp)
    80001632:	7ae2                	ld	s5,56(sp)
    80001634:	7b42                	ld	s6,48(sp)
    80001636:	7ba2                	ld	s7,40(sp)
    80001638:	7c02                	ld	s8,32(sp)
    8000163a:	6ce2                	ld	s9,24(sp)
    8000163c:	6d42                	ld	s10,16(sp)
    8000163e:	6da2                	ld	s11,8(sp)
    80001640:	6165                	addi	sp,sp,112
    80001642:	8082                	ret
        return -1;
    80001644:	557d                	li	a0,-1
    80001646:	b7c5                	j	80001626 <copyout+0xa0>
      return -1;
    80001648:	557d                	li	a0,-1
    8000164a:	bff1                	j	80001626 <copyout+0xa0>

000000008000164c <copyin>:
  while (len > 0) {
    8000164c:	cf41                	beqz	a4,800016e4 <copyin+0x98>
{
    8000164e:	711d                	addi	sp,sp,-96
    80001650:	ec86                	sd	ra,88(sp)
    80001652:	e8a2                	sd	s0,80(sp)
    80001654:	e4a6                	sd	s1,72(sp)
    80001656:	e0ca                	sd	s2,64(sp)
    80001658:	fc4e                	sd	s3,56(sp)
    8000165a:	f852                	sd	s4,48(sp)
    8000165c:	f456                	sd	s5,40(sp)
    8000165e:	f05a                	sd	s6,32(sp)
    80001660:	ec5e                	sd	s7,24(sp)
    80001662:	e862                	sd	s8,16(sp)
    80001664:	e466                	sd	s9,8(sp)
    80001666:	e06a                	sd	s10,0(sp)
    80001668:	1080                	addi	s0,sp,96
    8000166a:	8baa                	mv	s7,a0
    8000166c:	8cae                	mv	s9,a1
    8000166e:	8ab2                	mv	s5,a2
    80001670:	8936                	mv	s2,a3
    80001672:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80001674:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001676:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    80001678:	6b05                	lui	s6,0x1
    8000167a:	a035                	j	800016a6 <copyin+0x5a>
    8000167c:	412984b3          	sub	s1,s3,s2
    80001680:	94da                	add	s1,s1,s6
    if (n > len)
    80001682:	009a7363          	bgeu	s4,s1,80001688 <copyin+0x3c>
    80001686:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001688:	413905b3          	sub	a1,s2,s3
    8000168c:	0004861b          	sext.w	a2,s1
    80001690:	95aa                	add	a1,a1,a0
    80001692:	8556                	mv	a0,s5
    80001694:	eb4ff0ef          	jal	80000d48 <memmove>
    len -= n;
    80001698:	409a0a33          	sub	s4,s4,s1
    dst += n;
    8000169c:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    8000169e:	01698933          	add	s2,s3,s6
  while (len > 0) {
    800016a2:	020a0263          	beqz	s4,800016c6 <copyin+0x7a>
    va0 = PGROUNDDOWN(srcva);
    800016a6:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    800016aa:	85ce                	mv	a1,s3
    800016ac:	855e                	mv	a0,s7
    800016ae:	96fff0ef          	jal	8000101c <walkaddr>
    if (pa0 == 0) {
    800016b2:	f569                	bnez	a0,8000167c <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016b4:	86ea                	mv	a3,s10
    800016b6:	864e                	mv	a2,s3
    800016b8:	85e6                	mv	a1,s9
    800016ba:	855e                	mv	a0,s7
    800016bc:	e4fff0ef          	jal	8000150a <vmfault>
    800016c0:	fd55                	bnez	a0,8000167c <copyin+0x30>
        return -1;
    800016c2:	557d                	li	a0,-1
    800016c4:	a011                	j	800016c8 <copyin+0x7c>
  return 0;
    800016c6:	4501                	li	a0,0
}
    800016c8:	60e6                	ld	ra,88(sp)
    800016ca:	6446                	ld	s0,80(sp)
    800016cc:	64a6                	ld	s1,72(sp)
    800016ce:	6906                	ld	s2,64(sp)
    800016d0:	79e2                	ld	s3,56(sp)
    800016d2:	7a42                	ld	s4,48(sp)
    800016d4:	7aa2                	ld	s5,40(sp)
    800016d6:	7b02                	ld	s6,32(sp)
    800016d8:	6be2                	ld	s7,24(sp)
    800016da:	6c42                	ld	s8,16(sp)
    800016dc:	6ca2                	ld	s9,8(sp)
    800016de:	6d02                	ld	s10,0(sp)
    800016e0:	6125                	addi	sp,sp,96
    800016e2:	8082                	ret
  return 0;
    800016e4:	4501                	li	a0,0
}
    800016e6:	8082                	ret

00000000800016e8 <copyinstr>:
  while (got_null == 0 && max > 0) {
    800016e8:	c769                	beqz	a4,800017b2 <copyinstr+0xca>
{
    800016ea:	711d                	addi	sp,sp,-96
    800016ec:	ec86                	sd	ra,88(sp)
    800016ee:	e8a2                	sd	s0,80(sp)
    800016f0:	e4a6                	sd	s1,72(sp)
    800016f2:	e0ca                	sd	s2,64(sp)
    800016f4:	fc4e                	sd	s3,56(sp)
    800016f6:	f852                	sd	s4,48(sp)
    800016f8:	f456                	sd	s5,40(sp)
    800016fa:	f05a                	sd	s6,32(sp)
    800016fc:	ec5e                	sd	s7,24(sp)
    800016fe:	e862                	sd	s8,16(sp)
    80001700:	e466                	sd	s9,8(sp)
    80001702:	1080                	addi	s0,sp,96
    80001704:	8b2a                	mv	s6,a0
    80001706:	8c2e                	mv	s8,a1
    80001708:	89b2                	mv	s3,a2
    8000170a:	84b6                	mv	s1,a3
    8000170c:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    8000170e:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001710:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    80001712:	6a85                	lui	s5,0x1
    80001714:	a881                	j	80001764 <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001716:	86e6                	mv	a3,s9
    80001718:	864a                	mv	a2,s2
    8000171a:	85e2                	mv	a1,s8
    8000171c:	855a                	mv	a0,s6
    8000171e:	dedff0ef          	jal	8000150a <vmfault>
    80001722:	e921                	bnez	a0,80001772 <copyinstr+0x8a>
        return -1;
    80001724:	557d                	li	a0,-1
    80001726:	a801                	j	80001736 <copyinstr+0x4e>
        *dst = '\0';
    80001728:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffd9340>
        got_null = 1;
    8000172c:	4785                	li	a5,1
  if (got_null) {
    8000172e:	0017c793          	xori	a5,a5,1
    80001732:	40f0053b          	negw	a0,a5
}
    80001736:	60e6                	ld	ra,88(sp)
    80001738:	6446                	ld	s0,80(sp)
    8000173a:	64a6                	ld	s1,72(sp)
    8000173c:	6906                	ld	s2,64(sp)
    8000173e:	79e2                	ld	s3,56(sp)
    80001740:	7a42                	ld	s4,48(sp)
    80001742:	7aa2                	ld	s5,40(sp)
    80001744:	7b02                	ld	s6,32(sp)
    80001746:	6be2                	ld	s7,24(sp)
    80001748:	6c42                	ld	s8,16(sp)
    8000174a:	6ca2                	ld	s9,8(sp)
    8000174c:	6125                	addi	sp,sp,96
    8000174e:	8082                	ret
    80001750:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    80001754:	974e                	add	a4,a4,s3
      --max;
    80001756:	40b70a33          	sub	s4,a4,a1
    srcva = va0 + PGSIZE;
    8000175a:	015904b3          	add	s1,s2,s5
  while (got_null == 0 && max > 0) {
    8000175e:	04e58463          	beq	a1,a4,800017a6 <copyinstr+0xbe>
{
    80001762:	89be                	mv	s3,a5
    va0 = PGROUNDDOWN(srcva);
    80001764:	0174f933          	and	s2,s1,s7
    pa0 = walkaddr(pagetable, va0);
    80001768:	85ca                	mv	a1,s2
    8000176a:	855a                	mv	a0,s6
    8000176c:	8b1ff0ef          	jal	8000101c <walkaddr>
    if (pa0 == 0) {
    80001770:	d15d                	beqz	a0,80001716 <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    80001772:	40990633          	sub	a2,s2,s1
    80001776:	9656                	add	a2,a2,s5
    if (n > max)
    80001778:	00ca7363          	bgeu	s4,a2,8000177e <copyinstr+0x96>
    8000177c:	8652                	mv	a2,s4
    while (n > 0) {
    8000177e:	c615                	beqz	a2,800017aa <copyinstr+0xc2>
    char *p = (char *)(pa0 + (srcva - va0));
    80001780:	412484b3          	sub	s1,s1,s2
    80001784:	94aa                	add	s1,s1,a0
    80001786:	87ce                	mv	a5,s3
      if (*p == '\0') {
    80001788:	413484b3          	sub	s1,s1,s3
    while (n > 0) {
    8000178c:	964e                	add	a2,a2,s3
    8000178e:	85be                	mv	a1,a5
      if (*p == '\0') {
    80001790:	00f48733          	add	a4,s1,a5
    80001794:	00074683          	lbu	a3,0(a4)
    80001798:	dac1                	beqz	a3,80001728 <copyinstr+0x40>
        *dst = *p;
    8000179a:	00d78023          	sb	a3,0(a5)
      dst++;
    8000179e:	0785                	addi	a5,a5,1
    while (n > 0) {
    800017a0:	fec797e3          	bne	a5,a2,8000178e <copyinstr+0xa6>
    800017a4:	b775                	j	80001750 <copyinstr+0x68>
    800017a6:	4781                	li	a5,0
    800017a8:	b759                	j	8000172e <copyinstr+0x46>
    srcva = va0 + PGSIZE;
    800017aa:	6485                	lui	s1,0x1
    800017ac:	94ca                	add	s1,s1,s2
    800017ae:	87ce                	mv	a5,s3
    800017b0:	bf4d                	j	80001762 <copyinstr+0x7a>
  int got_null = 0;
    800017b2:	4781                	li	a5,0
  if (got_null) {
    800017b4:	0017c793          	xori	a5,a5,1
    800017b8:	40f0053b          	negw	a0,a5
}
    800017bc:	8082                	ret

00000000800017be <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800017be:	715d                	addi	sp,sp,-80
    800017c0:	e486                	sd	ra,72(sp)
    800017c2:	e0a2                	sd	s0,64(sp)
    800017c4:	fc26                	sd	s1,56(sp)
    800017c6:	f84a                	sd	s2,48(sp)
    800017c8:	f44e                	sd	s3,40(sp)
    800017ca:	f052                	sd	s4,32(sp)
    800017cc:	ec56                	sd	s5,24(sp)
    800017ce:	e85a                	sd	s6,16(sp)
    800017d0:	e45e                	sd	s7,8(sp)
    800017d2:	e062                	sd	s8,0(sp)
    800017d4:	0880                	addi	s0,sp,80
    800017d6:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    800017d8:	00012497          	auipc	s1,0x12
    800017dc:	47048493          	addi	s1,s1,1136 # 80013c48 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    800017e0:	8c26                	mv	s8,s1
    800017e2:	0008c7b7          	lui	a5,0x8c
    800017e6:	13578793          	addi	a5,a5,309 # 8c135 <_entry-0x7ff73ecb>
    800017ea:	07b2                	slli	a5,a5,0xc
    800017ec:	21d78793          	addi	a5,a5,541
    800017f0:	21cfb937          	lui	s2,0x21cfb
    800017f4:	2b790913          	addi	s2,s2,695 # 21cfb2b7 <_entry-0x5e304d49>
    800017f8:	1902                	slli	s2,s2,0x20
    800017fa:	993e                	add	s2,s2,a5
    800017fc:	040009b7          	lui	s3,0x4000
    80001800:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001802:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001804:	4b99                	li	s7,6
    80001806:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    80001808:	00019a97          	auipc	s5,0x19
    8000180c:	e40a8a93          	addi	s5,s5,-448 # 8001a648 <tickslock>
    char *pa = kalloc();
    80001810:	b3eff0ef          	jal	80000b4e <kalloc>
    80001814:	862a                	mv	a2,a0
    if (pa == 0)
    80001816:	c121                	beqz	a0,80001856 <proc_mapstacks+0x98>
    uint64 va = KSTACK((int)(p - proc));
    80001818:	418485b3          	sub	a1,s1,s8
    8000181c:	858d                	srai	a1,a1,0x3
    8000181e:	032585b3          	mul	a1,a1,s2
    80001822:	05b6                	slli	a1,a1,0xd
    80001824:	6789                	lui	a5,0x2
    80001826:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001828:	875e                	mv	a4,s7
    8000182a:	86da                	mv	a3,s6
    8000182c:	40b985b3          	sub	a1,s3,a1
    80001830:	8552                	mv	a0,s4
    80001832:	8dbff0ef          	jal	8000110c <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001836:	1a848493          	addi	s1,s1,424
    8000183a:	fd549be3          	bne	s1,s5,80001810 <proc_mapstacks+0x52>
  }
}
    8000183e:	60a6                	ld	ra,72(sp)
    80001840:	6406                	ld	s0,64(sp)
    80001842:	74e2                	ld	s1,56(sp)
    80001844:	7942                	ld	s2,48(sp)
    80001846:	79a2                	ld	s3,40(sp)
    80001848:	7a02                	ld	s4,32(sp)
    8000184a:	6ae2                	ld	s5,24(sp)
    8000184c:	6b42                	ld	s6,16(sp)
    8000184e:	6ba2                	ld	s7,8(sp)
    80001850:	6c02                	ld	s8,0(sp)
    80001852:	6161                	addi	sp,sp,80
    80001854:	8082                	ret
      panic("kalloc");
    80001856:	00007517          	auipc	a0,0x7
    8000185a:	90250513          	addi	a0,a0,-1790 # 80008158 <etext+0x158>
    8000185e:	fd7fe0ef          	jal	80000834 <panic>

0000000080001862 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001862:	7139                	addi	sp,sp,-64
    80001864:	fc06                	sd	ra,56(sp)
    80001866:	f822                	sd	s0,48(sp)
    80001868:	f426                	sd	s1,40(sp)
    8000186a:	f04a                	sd	s2,32(sp)
    8000186c:	ec4e                	sd	s3,24(sp)
    8000186e:	e852                	sd	s4,16(sp)
    80001870:	e456                	sd	s5,8(sp)
    80001872:	e05a                	sd	s6,0(sp)
    80001874:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    80001876:	00007597          	auipc	a1,0x7
    8000187a:	8ea58593          	addi	a1,a1,-1814 # 80008160 <etext+0x160>
    8000187e:	00012517          	auipc	a0,0x12
    80001882:	f9a50513          	addi	a0,a0,-102 # 80013818 <pid_lock>
    80001886:	b22ff0ef          	jal	80000ba8 <initlock>
  initlock(&wait_lock, "wait_lock");
    8000188a:	00007597          	auipc	a1,0x7
    8000188e:	8de58593          	addi	a1,a1,-1826 # 80008168 <etext+0x168>
    80001892:	00012517          	auipc	a0,0x12
    80001896:	f9e50513          	addi	a0,a0,-98 # 80013830 <wait_lock>
    8000189a:	b0eff0ef          	jal	80000ba8 <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000189e:	00012497          	auipc	s1,0x12
    800018a2:	3aa48493          	addi	s1,s1,938 # 80013c48 <proc>
    initlock(&p->lock, "proc");
    800018a6:	00007b17          	auipc	s6,0x7
    800018aa:	8d2b0b13          	addi	s6,s6,-1838 # 80008178 <etext+0x178>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    800018ae:	8aa6                	mv	s5,s1
    800018b0:	0008c7b7          	lui	a5,0x8c
    800018b4:	13578793          	addi	a5,a5,309 # 8c135 <_entry-0x7ff73ecb>
    800018b8:	07b2                	slli	a5,a5,0xc
    800018ba:	21d78793          	addi	a5,a5,541
    800018be:	21cfb937          	lui	s2,0x21cfb
    800018c2:	2b790913          	addi	s2,s2,695 # 21cfb2b7 <_entry-0x5e304d49>
    800018c6:	1902                	slli	s2,s2,0x20
    800018c8:	993e                	add	s2,s2,a5
    800018ca:	040009b7          	lui	s3,0x4000
    800018ce:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800018d0:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    800018d2:	00019a17          	auipc	s4,0x19
    800018d6:	d76a0a13          	addi	s4,s4,-650 # 8001a648 <tickslock>
    initlock(&p->lock, "proc");
    800018da:	85da                	mv	a1,s6
    800018dc:	8526                	mv	a0,s1
    800018de:	acaff0ef          	jal	80000ba8 <initlock>
    p->state = UNUSED;
    800018e2:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    800018e6:	415487b3          	sub	a5,s1,s5
    800018ea:	878d                	srai	a5,a5,0x3
    800018ec:	032787b3          	mul	a5,a5,s2
    800018f0:	07b6                	slli	a5,a5,0xd
    800018f2:	6709                	lui	a4,0x2
    800018f4:	9fb9                	addw	a5,a5,a4
    800018f6:	40f987b3          	sub	a5,s3,a5
    800018fa:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    800018fc:	1a848493          	addi	s1,s1,424
    80001900:	fd449de3          	bne	s1,s4,800018da <procinit+0x78>
  }
}
    80001904:	70e2                	ld	ra,56(sp)
    80001906:	7442                	ld	s0,48(sp)
    80001908:	74a2                	ld	s1,40(sp)
    8000190a:	7902                	ld	s2,32(sp)
    8000190c:	69e2                	ld	s3,24(sp)
    8000190e:	6a42                	ld	s4,16(sp)
    80001910:	6aa2                	ld	s5,8(sp)
    80001912:	6b02                	ld	s6,0(sp)
    80001914:	6121                	addi	sp,sp,64
    80001916:	8082                	ret

0000000080001918 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001918:	1141                	addi	sp,sp,-16
    8000191a:	e406                	sd	ra,8(sp)
    8000191c:	e022                	sd	s0,0(sp)
    8000191e:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    80001920:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001922:	2501                	sext.w	a0,a0
    80001924:	60a2                	ld	ra,8(sp)
    80001926:	6402                	ld	s0,0(sp)
    80001928:	0141                	addi	sp,sp,16
    8000192a:	8082                	ret

000000008000192c <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    8000192c:	1141                	addi	sp,sp,-16
    8000192e:	e406                	sd	ra,8(sp)
    80001930:	e022                	sd	s0,0(sp)
    80001932:	0800                	addi	s0,sp,16
    80001934:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001936:	2781                	sext.w	a5,a5
    80001938:	079e                	slli	a5,a5,0x7
  return c;
}
    8000193a:	00012517          	auipc	a0,0x12
    8000193e:	f0e50513          	addi	a0,a0,-242 # 80013848 <cpus>
    80001942:	953e                	add	a0,a0,a5
    80001944:	60a2                	ld	ra,8(sp)
    80001946:	6402                	ld	s0,0(sp)
    80001948:	0141                	addi	sp,sp,16
    8000194a:	8082                	ret

000000008000194c <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    8000194c:	1101                	addi	sp,sp,-32
    8000194e:	ec06                	sd	ra,24(sp)
    80001950:	e822                	sd	s0,16(sp)
    80001952:	e426                	sd	s1,8(sp)
    80001954:	1000                	addi	s0,sp,32
  push_off();
    80001956:	a98ff0ef          	jal	80000bee <push_off>
    8000195a:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    8000195c:	2781                	sext.w	a5,a5
    8000195e:	079e                	slli	a5,a5,0x7
    80001960:	00012717          	auipc	a4,0x12
    80001964:	eb870713          	addi	a4,a4,-328 # 80013818 <pid_lock>
    80001968:	97ba                	add	a5,a5,a4
    8000196a:	7b9c                	ld	a5,48(a5)
    8000196c:	84be                	mv	s1,a5
  pop_off();
    8000196e:	afaff0ef          	jal	80000c68 <pop_off>
  return p;
}
    80001972:	8526                	mv	a0,s1
    80001974:	60e2                	ld	ra,24(sp)
    80001976:	6442                	ld	s0,16(sp)
    80001978:	64a2                	ld	s1,8(sp)
    8000197a:	6105                	addi	sp,sp,32
    8000197c:	8082                	ret

000000008000197e <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    8000197e:	7179                	addi	sp,sp,-48
    80001980:	f406                	sd	ra,40(sp)
    80001982:	f022                	sd	s0,32(sp)
    80001984:	ec26                	sd	s1,24(sp)
    80001986:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001988:	fc5ff0ef          	jal	8000194c <myproc>
    8000198c:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    8000198e:	b22ff0ef          	jal	80000cb0 <release>

  if (first) {
    80001992:	0000a797          	auipc	a5,0xa
    80001996:	d2e7a783          	lw	a5,-722(a5) # 8000b6c0 <first.1>
    8000199a:	cf85                	beqz	a5,800019d2 <forkret+0x54>
    first = 0;
    8000199c:	0000a797          	auipc	a5,0xa
    800019a0:	d207a223          	sw	zero,-732(a5) # 8000b6c0 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    800019a4:	4505                	li	a0,1
    800019a6:	72d010ef          	jal	800038d2 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    800019aa:	00006797          	auipc	a5,0x6
    800019ae:	7d678793          	addi	a5,a5,2006 # 80008180 <etext+0x180>
    800019b2:	fcf43823          	sd	a5,-48(s0)
    800019b6:	fc043c23          	sd	zero,-40(s0)
    800019ba:	fd040593          	addi	a1,s0,-48
    800019be:	853e                	mv	a0,a5
    800019c0:	2b8030ef          	jal	80004c78 <kexec>
    800019c4:	6cbc                	ld	a5,88(s1)
    800019c6:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    800019c8:	6cbc                	ld	a5,88(s1)
    800019ca:	7bb8                	ld	a4,112(a5)
    800019cc:	57fd                	li	a5,-1
    800019ce:	02f70d63          	beq	a4,a5,80001a08 <forkret+0x8a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    800019d2:	55b000ef          	jal	8000272c <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800019d6:	68a8                	ld	a0,80(s1)
    800019d8:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    800019da:	04000737          	lui	a4,0x4000
    800019de:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800019e0:	0732                	slli	a4,a4,0xc
    800019e2:	00005797          	auipc	a5,0x5
    800019e6:	6ba78793          	addi	a5,a5,1722 # 8000709c <userret>
    800019ea:	00005697          	auipc	a3,0x5
    800019ee:	61668693          	addi	a3,a3,1558 # 80007000 <_trampoline>
    800019f2:	8f95                	sub	a5,a5,a3
    800019f4:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    800019f6:	577d                	li	a4,-1
    800019f8:	177e                	slli	a4,a4,0x3f
    800019fa:	8d59                	or	a0,a0,a4
    800019fc:	9782                	jalr	a5
}
    800019fe:	70a2                	ld	ra,40(sp)
    80001a00:	7402                	ld	s0,32(sp)
    80001a02:	64e2                	ld	s1,24(sp)
    80001a04:	6145                	addi	sp,sp,48
    80001a06:	8082                	ret
      panic("exec");
    80001a08:	00006517          	auipc	a0,0x6
    80001a0c:	78050513          	addi	a0,a0,1920 # 80008188 <etext+0x188>
    80001a10:	e25fe0ef          	jal	80000834 <panic>

0000000080001a14 <allocpid>:
{
    80001a14:	1101                	addi	sp,sp,-32
    80001a16:	ec06                	sd	ra,24(sp)
    80001a18:	e822                	sd	s0,16(sp)
    80001a1a:	e426                	sd	s1,8(sp)
    80001a1c:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001a1e:	00012517          	auipc	a0,0x12
    80001a22:	dfa50513          	addi	a0,a0,-518 # 80013818 <pid_lock>
    80001a26:	a02ff0ef          	jal	80000c28 <acquire>
  pid = nextpid;
    80001a2a:	0000a797          	auipc	a5,0xa
    80001a2e:	c9a78793          	addi	a5,a5,-870 # 8000b6c4 <nextpid>
    80001a32:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001a34:	0014871b          	addiw	a4,s1,1
    80001a38:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001a3a:	00012517          	auipc	a0,0x12
    80001a3e:	dde50513          	addi	a0,a0,-546 # 80013818 <pid_lock>
    80001a42:	a6eff0ef          	jal	80000cb0 <release>
}
    80001a46:	8526                	mv	a0,s1
    80001a48:	60e2                	ld	ra,24(sp)
    80001a4a:	6442                	ld	s0,16(sp)
    80001a4c:	64a2                	ld	s1,8(sp)
    80001a4e:	6105                	addi	sp,sp,32
    80001a50:	8082                	ret

0000000080001a52 <proc_pagetable>:
{
    80001a52:	1101                	addi	sp,sp,-32
    80001a54:	ec06                	sd	ra,24(sp)
    80001a56:	e822                	sd	s0,16(sp)
    80001a58:	e426                	sd	s1,8(sp)
    80001a5a:	e04a                	sd	s2,0(sp)
    80001a5c:	1000                	addi	s0,sp,32
    80001a5e:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001a60:	f9eff0ef          	jal	800011fe <uvmcreate>
    80001a64:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001a66:	cd05                	beqz	a0,80001a9e <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001a68:	4729                	li	a4,10
    80001a6a:	00005697          	auipc	a3,0x5
    80001a6e:	59668693          	addi	a3,a3,1430 # 80007000 <_trampoline>
    80001a72:	6605                	lui	a2,0x1
    80001a74:	040005b7          	lui	a1,0x4000
    80001a78:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a7a:	05b2                	slli	a1,a1,0xc
    80001a7c:	ddaff0ef          	jal	80001056 <mappages>
    80001a80:	02054663          	bltz	a0,80001aac <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001a84:	4719                	li	a4,6
    80001a86:	05893683          	ld	a3,88(s2)
    80001a8a:	6605                	lui	a2,0x1
    80001a8c:	020005b7          	lui	a1,0x2000
    80001a90:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a92:	05b6                	slli	a1,a1,0xd
    80001a94:	8526                	mv	a0,s1
    80001a96:	dc0ff0ef          	jal	80001056 <mappages>
    80001a9a:	00054f63          	bltz	a0,80001ab8 <proc_pagetable+0x66>
}
    80001a9e:	8526                	mv	a0,s1
    80001aa0:	60e2                	ld	ra,24(sp)
    80001aa2:	6442                	ld	s0,16(sp)
    80001aa4:	64a2                	ld	s1,8(sp)
    80001aa6:	6902                	ld	s2,0(sp)
    80001aa8:	6105                	addi	sp,sp,32
    80001aaa:	8082                	ret
    uvmfree(pagetable, 0);
    80001aac:	4581                	li	a1,0
    80001aae:	8526                	mv	a0,s1
    80001ab0:	949ff0ef          	jal	800013f8 <uvmfree>
    return 0;
    80001ab4:	4481                	li	s1,0
    80001ab6:	b7e5                	j	80001a9e <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001ab8:	4681                	li	a3,0
    80001aba:	4605                	li	a2,1
    80001abc:	040005b7          	lui	a1,0x4000
    80001ac0:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ac2:	05b2                	slli	a1,a1,0xc
    80001ac4:	8526                	mv	a0,s1
    80001ac6:	f5eff0ef          	jal	80001224 <uvmunmap>
    uvmfree(pagetable, 0);
    80001aca:	4581                	li	a1,0
    80001acc:	8526                	mv	a0,s1
    80001ace:	92bff0ef          	jal	800013f8 <uvmfree>
    return 0;
    80001ad2:	4481                	li	s1,0
    80001ad4:	b7e9                	j	80001a9e <proc_pagetable+0x4c>

0000000080001ad6 <proc_freepagetable>:
{
    80001ad6:	1101                	addi	sp,sp,-32
    80001ad8:	ec06                	sd	ra,24(sp)
    80001ada:	e822                	sd	s0,16(sp)
    80001adc:	e426                	sd	s1,8(sp)
    80001ade:	e04a                	sd	s2,0(sp)
    80001ae0:	1000                	addi	s0,sp,32
    80001ae2:	84aa                	mv	s1,a0
    80001ae4:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001ae6:	4681                	li	a3,0
    80001ae8:	4605                	li	a2,1
    80001aea:	040005b7          	lui	a1,0x4000
    80001aee:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001af0:	05b2                	slli	a1,a1,0xc
    80001af2:	f32ff0ef          	jal	80001224 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001af6:	4681                	li	a3,0
    80001af8:	4605                	li	a2,1
    80001afa:	020005b7          	lui	a1,0x2000
    80001afe:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b00:	05b6                	slli	a1,a1,0xd
    80001b02:	8526                	mv	a0,s1
    80001b04:	f20ff0ef          	jal	80001224 <uvmunmap>
  uvmfree(pagetable, sz);
    80001b08:	85ca                	mv	a1,s2
    80001b0a:	8526                	mv	a0,s1
    80001b0c:	8edff0ef          	jal	800013f8 <uvmfree>
}
    80001b10:	60e2                	ld	ra,24(sp)
    80001b12:	6442                	ld	s0,16(sp)
    80001b14:	64a2                	ld	s1,8(sp)
    80001b16:	6902                	ld	s2,0(sp)
    80001b18:	6105                	addi	sp,sp,32
    80001b1a:	8082                	ret

0000000080001b1c <freeproc>:
{
    80001b1c:	1101                	addi	sp,sp,-32
    80001b1e:	ec06                	sd	ra,24(sp)
    80001b20:	e822                	sd	s0,16(sp)
    80001b22:	e426                	sd	s1,8(sp)
    80001b24:	1000                	addi	s0,sp,32
    80001b26:	84aa                	mv	s1,a0
  kshm_exit(p);
    80001b28:	14b040ef          	jal	80006472 <kshm_exit>
  if (p->trapframe)
    80001b2c:	6ca8                	ld	a0,88(s1)
    80001b2e:	c119                	beqz	a0,80001b34 <freeproc+0x18>
    kfree((void *)p->trapframe);
    80001b30:	f37fe0ef          	jal	80000a66 <kfree>
  p->trapframe = 0;
    80001b34:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001b38:	68a8                	ld	a0,80(s1)
    80001b3a:	c501                	beqz	a0,80001b42 <freeproc+0x26>
    proc_freepagetable(p->pagetable, p->sz);
    80001b3c:	64ac                	ld	a1,72(s1)
    80001b3e:	f99ff0ef          	jal	80001ad6 <proc_freepagetable>
  p->pagetable = 0;
    80001b42:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001b46:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001b4a:	0204aa23          	sw	zero,52(s1)
  p->name[0] = 0;
    80001b4e:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001b52:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001b56:	0204a423          	sw	zero,40(s1)
  p->paused = 0;
    80001b5a:	0204a623          	sw	zero,44(s1)
  p->xstate = 0;
    80001b5e:	0204a823          	sw	zero,48(s1)
  p->state = UNUSED;
    80001b62:	0004ac23          	sw	zero,24(s1)
}
    80001b66:	60e2                	ld	ra,24(sp)
    80001b68:	6442                	ld	s0,16(sp)
    80001b6a:	64a2                	ld	s1,8(sp)
    80001b6c:	6105                	addi	sp,sp,32
    80001b6e:	8082                	ret

0000000080001b70 <allocproc>:
{
    80001b70:	1101                	addi	sp,sp,-32
    80001b72:	ec06                	sd	ra,24(sp)
    80001b74:	e822                	sd	s0,16(sp)
    80001b76:	e426                	sd	s1,8(sp)
    80001b78:	e04a                	sd	s2,0(sp)
    80001b7a:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001b7c:	00012497          	auipc	s1,0x12
    80001b80:	0cc48493          	addi	s1,s1,204 # 80013c48 <proc>
    80001b84:	00019917          	auipc	s2,0x19
    80001b88:	ac490913          	addi	s2,s2,-1340 # 8001a648 <tickslock>
    acquire(&p->lock);
    80001b8c:	8526                	mv	a0,s1
    80001b8e:	89aff0ef          	jal	80000c28 <acquire>
    if (p->state == UNUSED) {
    80001b92:	4c9c                	lw	a5,24(s1)
    80001b94:	cb91                	beqz	a5,80001ba8 <allocproc+0x38>
      release(&p->lock);
    80001b96:	8526                	mv	a0,s1
    80001b98:	918ff0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001b9c:	1a848493          	addi	s1,s1,424
    80001ba0:	ff2496e3          	bne	s1,s2,80001b8c <allocproc+0x1c>
  return 0;
    80001ba4:	4481                	li	s1,0
    80001ba6:	a0a5                	j	80001c0e <allocproc+0x9e>
  p->pid = allocpid();
    80001ba8:	e6dff0ef          	jal	80001a14 <allocpid>
    80001bac:	d8c8                	sw	a0,52(s1)
  p->state = USED;
    80001bae:	4785                	li	a5,1
    80001bb0:	cc9c                	sw	a5,24(s1)
  p->paused = 0;
    80001bb2:	0204a623          	sw	zero,44(s1)
    p->shm[i].shmid = -1;
    80001bb6:	57fd                	li	a5,-1
    80001bb8:	16f4a423          	sw	a5,360(s1)
    p->shm[i].va = 0;
    80001bbc:	1604b823          	sd	zero,368(s1)
    p->shm[i].shmid = -1;
    80001bc0:	16f4ac23          	sw	a5,376(s1)
    p->shm[i].va = 0;
    80001bc4:	1804b023          	sd	zero,384(s1)
    p->shm[i].shmid = -1;
    80001bc8:	18f4a423          	sw	a5,392(s1)
    p->shm[i].va = 0;
    80001bcc:	1804b823          	sd	zero,400(s1)
    p->shm[i].shmid = -1;
    80001bd0:	18f4ac23          	sw	a5,408(s1)
    p->shm[i].va = 0;
    80001bd4:	1a04b023          	sd	zero,416(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001bd8:	f77fe0ef          	jal	80000b4e <kalloc>
    80001bdc:	892a                	mv	s2,a0
    80001bde:	eca8                	sd	a0,88(s1)
    80001be0:	cd15                	beqz	a0,80001c1c <allocproc+0xac>
  p->pagetable = proc_pagetable(p);
    80001be2:	8526                	mv	a0,s1
    80001be4:	e6fff0ef          	jal	80001a52 <proc_pagetable>
    80001be8:	892a                	mv	s2,a0
    80001bea:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001bec:	c121                	beqz	a0,80001c2c <allocproc+0xbc>
  memset(&p->context, 0, sizeof(p->context));
    80001bee:	07000613          	li	a2,112
    80001bf2:	4581                	li	a1,0
    80001bf4:	06048513          	addi	a0,s1,96
    80001bf8:	8f0ff0ef          	jal	80000ce8 <memset>
  p->context.ra = (uint64)forkret;
    80001bfc:	00000797          	auipc	a5,0x0
    80001c00:	d8278793          	addi	a5,a5,-638 # 8000197e <forkret>
    80001c04:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001c06:	60bc                	ld	a5,64(s1)
    80001c08:	6705                	lui	a4,0x1
    80001c0a:	97ba                	add	a5,a5,a4
    80001c0c:	f4bc                	sd	a5,104(s1)
}
    80001c0e:	8526                	mv	a0,s1
    80001c10:	60e2                	ld	ra,24(sp)
    80001c12:	6442                	ld	s0,16(sp)
    80001c14:	64a2                	ld	s1,8(sp)
    80001c16:	6902                	ld	s2,0(sp)
    80001c18:	6105                	addi	sp,sp,32
    80001c1a:	8082                	ret
    freeproc(p);
    80001c1c:	8526                	mv	a0,s1
    80001c1e:	effff0ef          	jal	80001b1c <freeproc>
    release(&p->lock);
    80001c22:	8526                	mv	a0,s1
    80001c24:	88cff0ef          	jal	80000cb0 <release>
    return 0;
    80001c28:	84ca                	mv	s1,s2
    80001c2a:	b7d5                	j	80001c0e <allocproc+0x9e>
    freeproc(p);
    80001c2c:	8526                	mv	a0,s1
    80001c2e:	eefff0ef          	jal	80001b1c <freeproc>
    release(&p->lock);
    80001c32:	8526                	mv	a0,s1
    80001c34:	87cff0ef          	jal	80000cb0 <release>
    return 0;
    80001c38:	84ca                	mv	s1,s2
    80001c3a:	bfd1                	j	80001c0e <allocproc+0x9e>

0000000080001c3c <userinit>:
{
    80001c3c:	1101                	addi	sp,sp,-32
    80001c3e:	ec06                	sd	ra,24(sp)
    80001c40:	e822                	sd	s0,16(sp)
    80001c42:	e426                	sd	s1,8(sp)
    80001c44:	1000                	addi	s0,sp,32
  p = allocproc();
    80001c46:	f2bff0ef          	jal	80001b70 <allocproc>
    80001c4a:	84aa                	mv	s1,a0
  initproc = p;
    80001c4c:	0000a797          	auipc	a5,0xa
    80001c50:	aca7b223          	sd	a0,-1340(a5) # 8000b710 <initproc>
  p->cwd = namei("/");
    80001c54:	00006517          	auipc	a0,0x6
    80001c58:	53c50513          	addi	a0,a0,1340 # 80008190 <etext+0x190>
    80001c5c:	1d4020ef          	jal	80003e30 <namei>
    80001c60:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001c64:	478d                	li	a5,3
    80001c66:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001c68:	8526                	mv	a0,s1
    80001c6a:	846ff0ef          	jal	80000cb0 <release>
}
    80001c6e:	60e2                	ld	ra,24(sp)
    80001c70:	6442                	ld	s0,16(sp)
    80001c72:	64a2                	ld	s1,8(sp)
    80001c74:	6105                	addi	sp,sp,32
    80001c76:	8082                	ret

0000000080001c78 <growproc>:
{
    80001c78:	1101                	addi	sp,sp,-32
    80001c7a:	ec06                	sd	ra,24(sp)
    80001c7c:	e822                	sd	s0,16(sp)
    80001c7e:	e426                	sd	s1,8(sp)
    80001c80:	e04a                	sd	s2,0(sp)
    80001c82:	1000                	addi	s0,sp,32
    80001c84:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001c86:	cc7ff0ef          	jal	8000194c <myproc>
    80001c8a:	892a                	mv	s2,a0
  sz = p->sz;
    80001c8c:	652c                	ld	a1,72(a0)
  if (n > 0) {
    80001c8e:	02905963          	blez	s1,80001cc0 <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001c92:	00b48633          	add	a2,s1,a1
    80001c96:	020007b7          	lui	a5,0x2000
    80001c9a:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001c9c:	07b6                	slli	a5,a5,0xd
    80001c9e:	02c7ea63          	bltu	a5,a2,80001cd2 <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001ca2:	4691                	li	a3,4
    80001ca4:	6928                	ld	a0,80(a0)
    80001ca6:	e4cff0ef          	jal	800012f2 <uvmalloc>
    80001caa:	85aa                	mv	a1,a0
    80001cac:	c50d                	beqz	a0,80001cd6 <growproc+0x5e>
  p->sz = sz;
    80001cae:	04b93423          	sd	a1,72(s2)
  return 0;
    80001cb2:	4501                	li	a0,0
}
    80001cb4:	60e2                	ld	ra,24(sp)
    80001cb6:	6442                	ld	s0,16(sp)
    80001cb8:	64a2                	ld	s1,8(sp)
    80001cba:	6902                	ld	s2,0(sp)
    80001cbc:	6105                	addi	sp,sp,32
    80001cbe:	8082                	ret
  } else if (n < 0) {
    80001cc0:	fe04d7e3          	bgez	s1,80001cae <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001cc4:	00b48633          	add	a2,s1,a1
    80001cc8:	6928                	ld	a0,80(a0)
    80001cca:	de4ff0ef          	jal	800012ae <uvmdealloc>
    80001cce:	85aa                	mv	a1,a0
    80001cd0:	bff9                	j	80001cae <growproc+0x36>
      return -1;
    80001cd2:	557d                	li	a0,-1
    80001cd4:	b7c5                	j	80001cb4 <growproc+0x3c>
      return -1;
    80001cd6:	557d                	li	a0,-1
    80001cd8:	bff1                	j	80001cb4 <growproc+0x3c>

0000000080001cda <kfork>:
{
    80001cda:	7139                	addi	sp,sp,-64
    80001cdc:	fc06                	sd	ra,56(sp)
    80001cde:	f822                	sd	s0,48(sp)
    80001ce0:	f426                	sd	s1,40(sp)
    80001ce2:	e456                	sd	s5,8(sp)
    80001ce4:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001ce6:	c67ff0ef          	jal	8000194c <myproc>
    80001cea:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001cec:	e85ff0ef          	jal	80001b70 <allocproc>
    80001cf0:	0e050a63          	beqz	a0,80001de4 <kfork+0x10a>
    80001cf4:	e852                	sd	s4,16(sp)
    80001cf6:	8a2a                	mv	s4,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001cf8:	048ab603          	ld	a2,72(s5)
    80001cfc:	692c                	ld	a1,80(a0)
    80001cfe:	050ab503          	ld	a0,80(s5)
    80001d02:	f28ff0ef          	jal	8000142a <uvmcopy>
    80001d06:	04054863          	bltz	a0,80001d56 <kfork+0x7c>
    80001d0a:	f04a                	sd	s2,32(sp)
    80001d0c:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001d0e:	048ab783          	ld	a5,72(s5)
    80001d12:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001d16:	058ab683          	ld	a3,88(s5)
    80001d1a:	87b6                	mv	a5,a3
    80001d1c:	058a3703          	ld	a4,88(s4)
    80001d20:	12068693          	addi	a3,a3,288
    80001d24:	6388                	ld	a0,0(a5)
    80001d26:	678c                	ld	a1,8(a5)
    80001d28:	6b90                	ld	a2,16(a5)
    80001d2a:	e308                	sd	a0,0(a4)
    80001d2c:	e70c                	sd	a1,8(a4)
    80001d2e:	eb10                	sd	a2,16(a4)
    80001d30:	6f90                	ld	a2,24(a5)
    80001d32:	ef10                	sd	a2,24(a4)
    80001d34:	02078793          	addi	a5,a5,32
    80001d38:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001d3c:	fed794e3          	bne	a5,a3,80001d24 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001d40:	058a3783          	ld	a5,88(s4)
    80001d44:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001d48:	0d0a8493          	addi	s1,s5,208
    80001d4c:	0d0a0913          	addi	s2,s4,208
    80001d50:	150a8993          	addi	s3,s5,336
    80001d54:	a831                	j	80001d70 <kfork+0x96>
    freeproc(np);
    80001d56:	8552                	mv	a0,s4
    80001d58:	dc5ff0ef          	jal	80001b1c <freeproc>
    release(&np->lock);
    80001d5c:	8552                	mv	a0,s4
    80001d5e:	f53fe0ef          	jal	80000cb0 <release>
    return -1;
    80001d62:	54fd                	li	s1,-1
    80001d64:	6a42                	ld	s4,16(sp)
    80001d66:	a885                	j	80001dd6 <kfork+0xfc>
  for (i = 0; i < NOFILE; i++)
    80001d68:	04a1                	addi	s1,s1,8
    80001d6a:	0921                	addi	s2,s2,8
    80001d6c:	01348963          	beq	s1,s3,80001d7e <kfork+0xa4>
    if (p->ofile[i])
    80001d70:	6088                	ld	a0,0(s1)
    80001d72:	d97d                	beqz	a0,80001d68 <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001d74:	70e020ef          	jal	80004482 <filedup>
    80001d78:	00a93023          	sd	a0,0(s2)
    80001d7c:	b7f5                	j	80001d68 <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001d7e:	150ab503          	ld	a0,336(s5)
    80001d82:	7de010ef          	jal	80003560 <idup>
    80001d86:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001d8a:	4641                	li	a2,16
    80001d8c:	158a8593          	addi	a1,s5,344
    80001d90:	158a0513          	addi	a0,s4,344
    80001d94:	8a8ff0ef          	jal	80000e3c <safestrcpy>
  pid = np->pid;
    80001d98:	034a2483          	lw	s1,52(s4)
  release(&np->lock);
    80001d9c:	8552                	mv	a0,s4
    80001d9e:	f13fe0ef          	jal	80000cb0 <release>
  acquire(&wait_lock);
    80001da2:	00012517          	auipc	a0,0x12
    80001da6:	a8e50513          	addi	a0,a0,-1394 # 80013830 <wait_lock>
    80001daa:	e7ffe0ef          	jal	80000c28 <acquire>
  np->parent = p;
    80001dae:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001db2:	00012517          	auipc	a0,0x12
    80001db6:	a7e50513          	addi	a0,a0,-1410 # 80013830 <wait_lock>
    80001dba:	ef7fe0ef          	jal	80000cb0 <release>
  acquire(&np->lock);
    80001dbe:	8552                	mv	a0,s4
    80001dc0:	e69fe0ef          	jal	80000c28 <acquire>
  np->state = RUNNABLE;
    80001dc4:	478d                	li	a5,3
    80001dc6:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001dca:	8552                	mv	a0,s4
    80001dcc:	ee5fe0ef          	jal	80000cb0 <release>
  return pid;
    80001dd0:	7902                	ld	s2,32(sp)
    80001dd2:	69e2                	ld	s3,24(sp)
    80001dd4:	6a42                	ld	s4,16(sp)
}
    80001dd6:	8526                	mv	a0,s1
    80001dd8:	70e2                	ld	ra,56(sp)
    80001dda:	7442                	ld	s0,48(sp)
    80001ddc:	74a2                	ld	s1,40(sp)
    80001dde:	6aa2                	ld	s5,8(sp)
    80001de0:	6121                	addi	sp,sp,64
    80001de2:	8082                	ret
    return -1;
    80001de4:	54fd                	li	s1,-1
    80001de6:	bfc5                	j	80001dd6 <kfork+0xfc>

0000000080001de8 <scheduler>:
{
    80001de8:	711d                	addi	sp,sp,-96
    80001dea:	ec86                	sd	ra,88(sp)
    80001dec:	e8a2                	sd	s0,80(sp)
    80001dee:	e4a6                	sd	s1,72(sp)
    80001df0:	e0ca                	sd	s2,64(sp)
    80001df2:	fc4e                	sd	s3,56(sp)
    80001df4:	f852                	sd	s4,48(sp)
    80001df6:	f456                	sd	s5,40(sp)
    80001df8:	f05a                	sd	s6,32(sp)
    80001dfa:	ec5e                	sd	s7,24(sp)
    80001dfc:	e862                	sd	s8,16(sp)
    80001dfe:	e466                	sd	s9,8(sp)
    80001e00:	1080                	addi	s0,sp,96
    80001e02:	8792                	mv	a5,tp
  int id = r_tp();
    80001e04:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001e06:	00779a93          	slli	s5,a5,0x7
    80001e0a:	00012717          	auipc	a4,0x12
    80001e0e:	a0e70713          	addi	a4,a4,-1522 # 80013818 <pid_lock>
    80001e12:	9756                	add	a4,a4,s5
    80001e14:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001e18:	00012717          	auipc	a4,0x12
    80001e1c:	a3870713          	addi	a4,a4,-1480 # 80013850 <cpus+0x8>
    80001e20:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001e22:	4c11                	li	s8,4
        c->proc = p;
    80001e24:	00012b17          	auipc	s6,0x12
    80001e28:	9f4b0b13          	addi	s6,s6,-1548 # 80013818 <pid_lock>
    80001e2c:	079e                	slli	a5,a5,0x7
    80001e2e:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001e32:	4b85                	li	s7,1
    80001e34:	a0a9                	j	80001e7e <scheduler+0x96>
      release(&p->lock);
    80001e36:	8526                	mv	a0,s1
    80001e38:	e79fe0ef          	jal	80000cb0 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001e3c:	1a848493          	addi	s1,s1,424
    80001e40:	03248b63          	beq	s1,s2,80001e76 <scheduler+0x8e>
      acquire(&p->lock);
    80001e44:	8526                	mv	a0,s1
    80001e46:	de3fe0ef          	jal	80000c28 <acquire>
      if (p->state == RUNNABLE) {
    80001e4a:	4c9c                	lw	a5,24(s1)
    80001e4c:	ff3795e3          	bne	a5,s3,80001e36 <scheduler+0x4e>
        p->state = RUNNING;
    80001e50:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001e54:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001e58:	06048593          	addi	a1,s1,96
    80001e5c:	8556                	mv	a0,s5
    80001e5e:	025000ef          	jal	80002682 <swtch>
    80001e62:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001e64:	2781                	sext.w	a5,a5
    80001e66:	079e                	slli	a5,a5,0x7
    80001e68:	97da                	add	a5,a5,s6
    80001e6a:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    80001e6e:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001e72:	8cde                	mv	s9,s7
    80001e74:	b7c9                	j	80001e36 <scheduler+0x4e>
    if (found == 0) {
    80001e76:	000c9463          	bnez	s9,80001e7e <scheduler+0x96>
      asm volatile("wfi");
    80001e7a:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001e7e:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001e82:	10017073          	csrci	sstatus,2
    int found = 0;
    80001e86:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001e88:	00012497          	auipc	s1,0x12
    80001e8c:	dc048493          	addi	s1,s1,-576 # 80013c48 <proc>
      if (p->state == RUNNABLE) {
    80001e90:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001e92:	00018917          	auipc	s2,0x18
    80001e96:	7b690913          	addi	s2,s2,1974 # 8001a648 <tickslock>
    80001e9a:	b76d                	j	80001e44 <scheduler+0x5c>

0000000080001e9c <sched>:
{
    80001e9c:	7179                	addi	sp,sp,-48
    80001e9e:	f406                	sd	ra,40(sp)
    80001ea0:	f022                	sd	s0,32(sp)
    80001ea2:	ec26                	sd	s1,24(sp)
    80001ea4:	e84a                	sd	s2,16(sp)
    80001ea6:	e44e                	sd	s3,8(sp)
    80001ea8:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001eaa:	aa3ff0ef          	jal	8000194c <myproc>
    80001eae:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001eb0:	d13fe0ef          	jal	80000bc2 <holding>
    80001eb4:	c935                	beqz	a0,80001f28 <sched+0x8c>
  asm volatile("mv %0, tp" : "=r"(x));
    80001eb6:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001eb8:	2781                	sext.w	a5,a5
    80001eba:	079e                	slli	a5,a5,0x7
    80001ebc:	00012717          	auipc	a4,0x12
    80001ec0:	95c70713          	addi	a4,a4,-1700 # 80013818 <pid_lock>
    80001ec4:	97ba                	add	a5,a5,a4
    80001ec6:	0a87a703          	lw	a4,168(a5)
    80001eca:	4785                	li	a5,1
    80001ecc:	06f71463          	bne	a4,a5,80001f34 <sched+0x98>
  if (p->state == RUNNING)
    80001ed0:	4c98                	lw	a4,24(s1)
    80001ed2:	4791                	li	a5,4
    80001ed4:	06f70663          	beq	a4,a5,80001f40 <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001ed8:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001edc:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001ede:	e7bd                	bnez	a5,80001f4c <sched+0xb0>
  asm volatile("mv %0, tp" : "=r"(x));
    80001ee0:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001ee2:	00012917          	auipc	s2,0x12
    80001ee6:	93690913          	addi	s2,s2,-1738 # 80013818 <pid_lock>
    80001eea:	2781                	sext.w	a5,a5
    80001eec:	079e                	slli	a5,a5,0x7
    80001eee:	97ca                	add	a5,a5,s2
    80001ef0:	0ac7a983          	lw	s3,172(a5)
    80001ef4:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001ef6:	2781                	sext.w	a5,a5
    80001ef8:	079e                	slli	a5,a5,0x7
    80001efa:	07a1                	addi	a5,a5,8
    80001efc:	00012597          	auipc	a1,0x12
    80001f00:	94c58593          	addi	a1,a1,-1716 # 80013848 <cpus>
    80001f04:	95be                	add	a1,a1,a5
    80001f06:	06048513          	addi	a0,s1,96
    80001f0a:	778000ef          	jal	80002682 <swtch>
    80001f0e:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001f10:	2781                	sext.w	a5,a5
    80001f12:	079e                	slli	a5,a5,0x7
    80001f14:	993e                	add	s2,s2,a5
    80001f16:	0b392623          	sw	s3,172(s2)
}
    80001f1a:	70a2                	ld	ra,40(sp)
    80001f1c:	7402                	ld	s0,32(sp)
    80001f1e:	64e2                	ld	s1,24(sp)
    80001f20:	6942                	ld	s2,16(sp)
    80001f22:	69a2                	ld	s3,8(sp)
    80001f24:	6145                	addi	sp,sp,48
    80001f26:	8082                	ret
    panic("sched p->lock");
    80001f28:	00006517          	auipc	a0,0x6
    80001f2c:	27050513          	addi	a0,a0,624 # 80008198 <etext+0x198>
    80001f30:	905fe0ef          	jal	80000834 <panic>
    panic("sched locks");
    80001f34:	00006517          	auipc	a0,0x6
    80001f38:	27450513          	addi	a0,a0,628 # 800081a8 <etext+0x1a8>
    80001f3c:	8f9fe0ef          	jal	80000834 <panic>
    panic("sched RUNNING");
    80001f40:	00006517          	auipc	a0,0x6
    80001f44:	27850513          	addi	a0,a0,632 # 800081b8 <etext+0x1b8>
    80001f48:	8edfe0ef          	jal	80000834 <panic>
    panic("sched interruptible");
    80001f4c:	00006517          	auipc	a0,0x6
    80001f50:	27c50513          	addi	a0,a0,636 # 800081c8 <etext+0x1c8>
    80001f54:	8e1fe0ef          	jal	80000834 <panic>

0000000080001f58 <yield>:
{
    80001f58:	1101                	addi	sp,sp,-32
    80001f5a:	ec06                	sd	ra,24(sp)
    80001f5c:	e822                	sd	s0,16(sp)
    80001f5e:	e426                	sd	s1,8(sp)
    80001f60:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f62:	9ebff0ef          	jal	8000194c <myproc>
    80001f66:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001f68:	cc1fe0ef          	jal	80000c28 <acquire>
  p->state = RUNNABLE;
    80001f6c:	478d                	li	a5,3
    80001f6e:	cc9c                	sw	a5,24(s1)
  sched();
    80001f70:	f2dff0ef          	jal	80001e9c <sched>
  release(&p->lock);
    80001f74:	8526                	mv	a0,s1
    80001f76:	d3bfe0ef          	jal	80000cb0 <release>
}
    80001f7a:	60e2                	ld	ra,24(sp)
    80001f7c:	6442                	ld	s0,16(sp)
    80001f7e:	64a2                	ld	s1,8(sp)
    80001f80:	6105                	addi	sp,sp,32
    80001f82:	8082                	ret

0000000080001f84 <pause_yield>:
{
    80001f84:	1101                	addi	sp,sp,-32
    80001f86:	ec06                	sd	ra,24(sp)
    80001f88:	e822                	sd	s0,16(sp)
    80001f8a:	e426                	sd	s1,8(sp)
    80001f8c:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f8e:	9bfff0ef          	jal	8000194c <myproc>
    80001f92:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001f94:	c95fe0ef          	jal	80000c28 <acquire>
  if (p->paused)
    80001f98:	54d8                	lw	a4,44(s1)
    p->state = RUNNABLE;
    80001f9a:	478d                	li	a5,3
  if (p->paused)
    80001f9c:	c311                	beqz	a4,80001fa0 <pause_yield+0x1c>
    p->state = PAUSED;
    80001f9e:	4799                	li	a5,6
    80001fa0:	cc9c                	sw	a5,24(s1)
  sched();
    80001fa2:	efbff0ef          	jal	80001e9c <sched>
  release(&p->lock);
    80001fa6:	8526                	mv	a0,s1
    80001fa8:	d09fe0ef          	jal	80000cb0 <release>
}
    80001fac:	60e2                	ld	ra,24(sp)
    80001fae:	6442                	ld	s0,16(sp)
    80001fb0:	64a2                	ld	s1,8(sp)
    80001fb2:	6105                	addi	sp,sp,32
    80001fb4:	8082                	ret

0000000080001fb6 <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    80001fb6:	1101                	addi	sp,sp,-32
    80001fb8:	ec06                	sd	ra,24(sp)
    80001fba:	e822                	sd	s0,16(sp)
    80001fbc:	e426                	sd	s1,8(sp)
    80001fbe:	e04a                	sd	s2,0(sp)
    80001fc0:	1000                	addi	s0,sp,32
    80001fc2:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001fc4:	989ff0ef          	jal	8000194c <myproc>
    80001fc8:	892a                	mv	s2,a0

  acquire(&p->lock);
    80001fca:	c5ffe0ef          	jal	80000c28 <acquire>
  if (chan == 0)
    80001fce:	cc81                	beqz	s1,80001fe6 <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    80001fd0:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    80001fd4:	854a                	mv	a0,s2
    80001fd6:	cdbfe0ef          	jal	80000cb0 <release>
}
    80001fda:	60e2                	ld	ra,24(sp)
    80001fdc:	6442                	ld	s0,16(sp)
    80001fde:	64a2                	ld	s1,8(sp)
    80001fe0:	6902                	ld	s2,0(sp)
    80001fe2:	6105                	addi	sp,sp,32
    80001fe4:	8082                	ret
    panic("sleep_prepare: zero chan");
    80001fe6:	00006517          	auipc	a0,0x6
    80001fea:	1fa50513          	addi	a0,a0,506 # 800081e0 <etext+0x1e0>
    80001fee:	847fe0ef          	jal	80000834 <panic>

0000000080001ff2 <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    80001ff2:	1101                	addi	sp,sp,-32
    80001ff4:	ec06                	sd	ra,24(sp)
    80001ff6:	e822                	sd	s0,16(sp)
    80001ff8:	e426                	sd	s1,8(sp)
    80001ffa:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001ffc:	951ff0ef          	jal	8000194c <myproc>
    80002000:	84aa                	mv	s1,a0

  acquire(&p->lock);
    80002002:	c27fe0ef          	jal	80000c28 <acquire>
  if (p->chan != 0) {
    80002006:	709c                	ld	a5,32(s1)
    80002008:	c789                	beqz	a5,80002012 <sleep+0x20>
    p->state = SLEEPING;
    8000200a:	4789                	li	a5,2
    8000200c:	cc9c                	sw	a5,24(s1)
    sched();
    8000200e:	e8fff0ef          	jal	80001e9c <sched>
  }
  release(&p->lock);
    80002012:	8526                	mv	a0,s1
    80002014:	c9dfe0ef          	jal	80000cb0 <release>
}
    80002018:	60e2                	ld	ra,24(sp)
    8000201a:	6442                	ld	s0,16(sp)
    8000201c:	64a2                	ld	s1,8(sp)
    8000201e:	6105                	addi	sp,sp,32
    80002020:	8082                	ret

0000000080002022 <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80002022:	7139                	addi	sp,sp,-64
    80002024:	fc06                	sd	ra,56(sp)
    80002026:	f822                	sd	s0,48(sp)
    80002028:	f426                	sd	s1,40(sp)
    8000202a:	f04a                	sd	s2,32(sp)
    8000202c:	ec4e                	sd	s3,24(sp)
    8000202e:	e852                	sd	s4,16(sp)
    80002030:	e456                	sd	s5,8(sp)
    80002032:	0080                	addi	s0,sp,64
    80002034:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002036:	00012497          	auipc	s1,0x12
    8000203a:	c1248493          	addi	s1,s1,-1006 # 80013c48 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    8000203e:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80002040:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80002042:	00018997          	auipc	s3,0x18
    80002046:	60698993          	addi	s3,s3,1542 # 8001a648 <tickslock>
    8000204a:	a801                	j	8000205a <wakeup+0x38>
      }
    }
    release(&p->lock);
    8000204c:	8526                	mv	a0,s1
    8000204e:	c63fe0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002052:	1a848493          	addi	s1,s1,424
    80002056:	03348063          	beq	s1,s3,80002076 <wakeup+0x54>
    acquire(&p->lock);
    8000205a:	8526                	mv	a0,s1
    8000205c:	bcdfe0ef          	jal	80000c28 <acquire>
    if (p->chan == chan) {
    80002060:	709c                	ld	a5,32(s1)
    80002062:	ff2795e3          	bne	a5,s2,8000204c <wakeup+0x2a>
      p->chan = 0;
    80002066:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    8000206a:	4c9c                	lw	a5,24(s1)
    8000206c:	ff4790e3          	bne	a5,s4,8000204c <wakeup+0x2a>
        p->state = RUNNABLE;
    80002070:	0154ac23          	sw	s5,24(s1)
    80002074:	bfe1                	j	8000204c <wakeup+0x2a>
  }
}
    80002076:	70e2                	ld	ra,56(sp)
    80002078:	7442                	ld	s0,48(sp)
    8000207a:	74a2                	ld	s1,40(sp)
    8000207c:	7902                	ld	s2,32(sp)
    8000207e:	69e2                	ld	s3,24(sp)
    80002080:	6a42                	ld	s4,16(sp)
    80002082:	6aa2                	ld	s5,8(sp)
    80002084:	6121                	addi	sp,sp,64
    80002086:	8082                	ret

0000000080002088 <reparent>:
{
    80002088:	7179                	addi	sp,sp,-48
    8000208a:	f406                	sd	ra,40(sp)
    8000208c:	f022                	sd	s0,32(sp)
    8000208e:	ec26                	sd	s1,24(sp)
    80002090:	e84a                	sd	s2,16(sp)
    80002092:	e44e                	sd	s3,8(sp)
    80002094:	e052                	sd	s4,0(sp)
    80002096:	1800                	addi	s0,sp,48
    80002098:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000209a:	00012497          	auipc	s1,0x12
    8000209e:	bae48493          	addi	s1,s1,-1106 # 80013c48 <proc>
      pp->parent = initproc;
    800020a2:	00009a17          	auipc	s4,0x9
    800020a6:	66ea0a13          	addi	s4,s4,1646 # 8000b710 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800020aa:	00018997          	auipc	s3,0x18
    800020ae:	59e98993          	addi	s3,s3,1438 # 8001a648 <tickslock>
    800020b2:	a029                	j	800020bc <reparent+0x34>
    800020b4:	1a848493          	addi	s1,s1,424
    800020b8:	01348b63          	beq	s1,s3,800020ce <reparent+0x46>
    if (pp->parent == p) {
    800020bc:	7c9c                	ld	a5,56(s1)
    800020be:	ff279be3          	bne	a5,s2,800020b4 <reparent+0x2c>
      pp->parent = initproc;
    800020c2:	000a3503          	ld	a0,0(s4)
    800020c6:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800020c8:	f5bff0ef          	jal	80002022 <wakeup>
    800020cc:	b7e5                	j	800020b4 <reparent+0x2c>
}
    800020ce:	70a2                	ld	ra,40(sp)
    800020d0:	7402                	ld	s0,32(sp)
    800020d2:	64e2                	ld	s1,24(sp)
    800020d4:	6942                	ld	s2,16(sp)
    800020d6:	69a2                	ld	s3,8(sp)
    800020d8:	6a02                	ld	s4,0(sp)
    800020da:	6145                	addi	sp,sp,48
    800020dc:	8082                	ret

00000000800020de <kexit>:
{
    800020de:	7179                	addi	sp,sp,-48
    800020e0:	f406                	sd	ra,40(sp)
    800020e2:	f022                	sd	s0,32(sp)
    800020e4:	ec26                	sd	s1,24(sp)
    800020e6:	e84a                	sd	s2,16(sp)
    800020e8:	e44e                	sd	s3,8(sp)
    800020ea:	e052                	sd	s4,0(sp)
    800020ec:	1800                	addi	s0,sp,48
    800020ee:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800020f0:	85dff0ef          	jal	8000194c <myproc>
    800020f4:	89aa                	mv	s3,a0
  if (p == initproc)
    800020f6:	00009797          	auipc	a5,0x9
    800020fa:	61a7b783          	ld	a5,1562(a5) # 8000b710 <initproc>
    800020fe:	0d050493          	addi	s1,a0,208
    80002102:	15050913          	addi	s2,a0,336
    80002106:	00a79b63          	bne	a5,a0,8000211c <kexit+0x3e>
    panic("init exiting");
    8000210a:	00006517          	auipc	a0,0x6
    8000210e:	0f650513          	addi	a0,a0,246 # 80008200 <etext+0x200>
    80002112:	f22fe0ef          	jal	80000834 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    80002116:	04a1                	addi	s1,s1,8
    80002118:	01248963          	beq	s1,s2,8000212a <kexit+0x4c>
    if (p->ofile[fd]) {
    8000211c:	6088                	ld	a0,0(s1)
    8000211e:	dd65                	beqz	a0,80002116 <kexit+0x38>
      fileclose(f);
    80002120:	3a8020ef          	jal	800044c8 <fileclose>
      p->ofile[fd] = 0;
    80002124:	0004b023          	sd	zero,0(s1)
    80002128:	b7fd                	j	80002116 <kexit+0x38>
  kshm_exit(p);
    8000212a:	854e                	mv	a0,s3
    8000212c:	346040ef          	jal	80006472 <kshm_exit>
  begin_op();
    80002130:	6df010ef          	jal	8000400e <begin_op>
  iput(p->cwd);
    80002134:	1509b503          	ld	a0,336(s3)
    80002138:	5e0010ef          	jal	80003718 <iput>
  end_op();
    8000213c:	75f010ef          	jal	8000409a <end_op>
  p->cwd = 0;
    80002140:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80002144:	00011517          	auipc	a0,0x11
    80002148:	6ec50513          	addi	a0,a0,1772 # 80013830 <wait_lock>
    8000214c:	addfe0ef          	jal	80000c28 <acquire>
  reparent(p);
    80002150:	854e                	mv	a0,s3
    80002152:	f37ff0ef          	jal	80002088 <reparent>
  wakeup(p->parent);
    80002156:	0389b503          	ld	a0,56(s3)
    8000215a:	ec9ff0ef          	jal	80002022 <wakeup>
  acquire(&p->lock);
    8000215e:	854e                	mv	a0,s3
    80002160:	ac9fe0ef          	jal	80000c28 <acquire>
  p->xstate = status;
    80002164:	0349a823          	sw	s4,48(s3)
  p->state = ZOMBIE;
    80002168:	4795                	li	a5,5
    8000216a:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    8000216e:	00011517          	auipc	a0,0x11
    80002172:	6c250513          	addi	a0,a0,1730 # 80013830 <wait_lock>
    80002176:	b3bfe0ef          	jal	80000cb0 <release>
  sched();
    8000217a:	d23ff0ef          	jal	80001e9c <sched>
  panic("zombie exit");
    8000217e:	00006517          	auipc	a0,0x6
    80002182:	09250513          	addi	a0,a0,146 # 80008210 <etext+0x210>
    80002186:	eaefe0ef          	jal	80000834 <panic>

000000008000218a <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    8000218a:	c535                	beqz	a0,800021f6 <kkill+0x6c>
{
    8000218c:	7179                	addi	sp,sp,-48
    8000218e:	f406                	sd	ra,40(sp)
    80002190:	f022                	sd	s0,32(sp)
    80002192:	ec26                	sd	s1,24(sp)
    80002194:	e84a                	sd	s2,16(sp)
    80002196:	e44e                	sd	s3,8(sp)
    80002198:	1800                	addi	s0,sp,48
    8000219a:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000219c:	00012497          	auipc	s1,0x12
    800021a0:	aac48493          	addi	s1,s1,-1364 # 80013c48 <proc>
    800021a4:	00018997          	auipc	s3,0x18
    800021a8:	4a498993          	addi	s3,s3,1188 # 8001a648 <tickslock>
    acquire(&p->lock);
    800021ac:	8526                	mv	a0,s1
    800021ae:	a7bfe0ef          	jal	80000c28 <acquire>
    if (p->pid == pid) {
    800021b2:	58dc                	lw	a5,52(s1)
    800021b4:	01278b63          	beq	a5,s2,800021ca <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800021b8:	8526                	mv	a0,s1
    800021ba:	af7fe0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800021be:	1a848493          	addi	s1,s1,424
    800021c2:	ff3495e3          	bne	s1,s3,800021ac <kkill+0x22>
  }
  return -1;
    800021c6:	557d                	li	a0,-1
    800021c8:	a005                	j	800021e8 <kkill+0x5e>
      p->killed = 1;
    800021ca:	4785                	li	a5,1
    800021cc:	d49c                	sw	a5,40(s1)
      p->paused = 0;
    800021ce:	0204a623          	sw	zero,44(s1)
      if (p->state == SLEEPING || p->state == PAUSED) {
    800021d2:	4c9c                	lw	a5,24(s1)
    800021d4:	9bed                	andi	a5,a5,-5
    800021d6:	4709                	li	a4,2
    800021d8:	00e79463          	bne	a5,a4,800021e0 <kkill+0x56>
        p->state = RUNNABLE;
    800021dc:	478d                	li	a5,3
    800021de:	cc9c                	sw	a5,24(s1)
      release(&p->lock);
    800021e0:	8526                	mv	a0,s1
    800021e2:	acffe0ef          	jal	80000cb0 <release>
      return 0;
    800021e6:	4501                	li	a0,0
}
    800021e8:	70a2                	ld	ra,40(sp)
    800021ea:	7402                	ld	s0,32(sp)
    800021ec:	64e2                	ld	s1,24(sp)
    800021ee:	6942                	ld	s2,16(sp)
    800021f0:	69a2                	ld	s3,8(sp)
    800021f2:	6145                	addi	sp,sp,48
    800021f4:	8082                	ret
    return -1;
    800021f6:	557d                	li	a0,-1
}
    800021f8:	8082                	ret

00000000800021fa <setkilled>:

void
setkilled(struct proc *p)
{
    800021fa:	1101                	addi	sp,sp,-32
    800021fc:	ec06                	sd	ra,24(sp)
    800021fe:	e822                	sd	s0,16(sp)
    80002200:	e426                	sd	s1,8(sp)
    80002202:	1000                	addi	s0,sp,32
    80002204:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002206:	a23fe0ef          	jal	80000c28 <acquire>
  p->killed = 1;
    8000220a:	4785                	li	a5,1
    8000220c:	d49c                	sw	a5,40(s1)
  p->paused = 0;
    8000220e:	0204a623          	sw	zero,44(s1)
  if (p->state == PAUSED)
    80002212:	4c98                	lw	a4,24(s1)
    80002214:	4799                	li	a5,6
    80002216:	00f70a63          	beq	a4,a5,8000222a <setkilled+0x30>
    p->state = RUNNABLE;
  release(&p->lock);
    8000221a:	8526                	mv	a0,s1
    8000221c:	a95fe0ef          	jal	80000cb0 <release>
}
    80002220:	60e2                	ld	ra,24(sp)
    80002222:	6442                	ld	s0,16(sp)
    80002224:	64a2                	ld	s1,8(sp)
    80002226:	6105                	addi	sp,sp,32
    80002228:	8082                	ret
    p->state = RUNNABLE;
    8000222a:	478d                	li	a5,3
    8000222c:	cc9c                	sw	a5,24(s1)
    8000222e:	b7f5                	j	8000221a <setkilled+0x20>

0000000080002230 <killed>:

int
killed(struct proc *p)
{
    80002230:	1101                	addi	sp,sp,-32
    80002232:	ec06                	sd	ra,24(sp)
    80002234:	e822                	sd	s0,16(sp)
    80002236:	e426                	sd	s1,8(sp)
    80002238:	e04a                	sd	s2,0(sp)
    8000223a:	1000                	addi	s0,sp,32
    8000223c:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    8000223e:	9ebfe0ef          	jal	80000c28 <acquire>
  k = p->killed;
    80002242:	549c                	lw	a5,40(s1)
    80002244:	893e                	mv	s2,a5
  release(&p->lock);
    80002246:	8526                	mv	a0,s1
    80002248:	a69fe0ef          	jal	80000cb0 <release>
  return k;
}
    8000224c:	854a                	mv	a0,s2
    8000224e:	60e2                	ld	ra,24(sp)
    80002250:	6442                	ld	s0,16(sp)
    80002252:	64a2                	ld	s1,8(sp)
    80002254:	6902                	ld	s2,0(sp)
    80002256:	6105                	addi	sp,sp,32
    80002258:	8082                	ret

000000008000225a <kwait>:
{
    8000225a:	715d                	addi	sp,sp,-80
    8000225c:	e486                	sd	ra,72(sp)
    8000225e:	e0a2                	sd	s0,64(sp)
    80002260:	fc26                	sd	s1,56(sp)
    80002262:	f84a                	sd	s2,48(sp)
    80002264:	f44e                	sd	s3,40(sp)
    80002266:	f052                	sd	s4,32(sp)
    80002268:	ec56                	sd	s5,24(sp)
    8000226a:	e85a                	sd	s6,16(sp)
    8000226c:	e45e                	sd	s7,8(sp)
    8000226e:	0880                	addi	s0,sp,80
    80002270:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    80002272:	edaff0ef          	jal	8000194c <myproc>
    80002276:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80002278:	00011517          	auipc	a0,0x11
    8000227c:	5b850513          	addi	a0,a0,1464 # 80013830 <wait_lock>
    80002280:	9a9fe0ef          	jal	80000c28 <acquire>
        if (pp->state == ZOMBIE) {
    80002284:	4a15                	li	s4,5
        havekids = 1;
    80002286:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002288:	00018997          	auipc	s3,0x18
    8000228c:	3c098993          	addi	s3,s3,960 # 8001a648 <tickslock>
    release(&wait_lock);
    80002290:	00011b17          	auipc	s6,0x11
    80002294:	5a0b0b13          	addi	s6,s6,1440 # 80013830 <wait_lock>
    80002298:	a845                	j	80002348 <kwait+0xee>
          pid = pp->pid;
    8000229a:	0344a983          	lw	s3,52(s1)
          if (addr != 0 &&
    8000229e:	000b8e63          	beqz	s7,800022ba <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    800022a2:	4711                	li	a4,4
    800022a4:	03048693          	addi	a3,s1,48
    800022a8:	865e                	mv	a2,s7
    800022aa:	04893583          	ld	a1,72(s2)
    800022ae:	05093503          	ld	a0,80(s2)
    800022b2:	ad4ff0ef          	jal	80001586 <copyout>
          if (addr != 0 &&
    800022b6:	02054c63          	bltz	a0,800022ee <kwait+0x94>
          pp->parent = 0;
    800022ba:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    800022be:	8526                	mv	a0,s1
    800022c0:	85dff0ef          	jal	80001b1c <freeproc>
          release(&pp->lock);
    800022c4:	8526                	mv	a0,s1
    800022c6:	9ebfe0ef          	jal	80000cb0 <release>
          release(&wait_lock);
    800022ca:	00011517          	auipc	a0,0x11
    800022ce:	56650513          	addi	a0,a0,1382 # 80013830 <wait_lock>
    800022d2:	9dffe0ef          	jal	80000cb0 <release>
}
    800022d6:	854e                	mv	a0,s3
    800022d8:	60a6                	ld	ra,72(sp)
    800022da:	6406                	ld	s0,64(sp)
    800022dc:	74e2                	ld	s1,56(sp)
    800022de:	7942                	ld	s2,48(sp)
    800022e0:	79a2                	ld	s3,40(sp)
    800022e2:	7a02                	ld	s4,32(sp)
    800022e4:	6ae2                	ld	s5,24(sp)
    800022e6:	6b42                	ld	s6,16(sp)
    800022e8:	6ba2                	ld	s7,8(sp)
    800022ea:	6161                	addi	sp,sp,80
    800022ec:	8082                	ret
            release(&pp->lock);
    800022ee:	8526                	mv	a0,s1
    800022f0:	9c1fe0ef          	jal	80000cb0 <release>
            release(&wait_lock);
    800022f4:	00011517          	auipc	a0,0x11
    800022f8:	53c50513          	addi	a0,a0,1340 # 80013830 <wait_lock>
    800022fc:	9b5fe0ef          	jal	80000cb0 <release>
            return -1;
    80002300:	59fd                	li	s3,-1
    80002302:	bfd1                	j	800022d6 <kwait+0x7c>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002304:	1a848493          	addi	s1,s1,424
    80002308:	03348063          	beq	s1,s3,80002328 <kwait+0xce>
      if (pp->parent == p) {
    8000230c:	7c9c                	ld	a5,56(s1)
    8000230e:	ff279be3          	bne	a5,s2,80002304 <kwait+0xaa>
        acquire(&pp->lock);
    80002312:	8526                	mv	a0,s1
    80002314:	915fe0ef          	jal	80000c28 <acquire>
        if (pp->state == ZOMBIE) {
    80002318:	4c9c                	lw	a5,24(s1)
    8000231a:	f94780e3          	beq	a5,s4,8000229a <kwait+0x40>
        release(&pp->lock);
    8000231e:	8526                	mv	a0,s1
    80002320:	991fe0ef          	jal	80000cb0 <release>
        havekids = 1;
    80002324:	8756                	mv	a4,s5
    80002326:	bff9                	j	80002304 <kwait+0xaa>
    if (!havekids || killed(p)) {
    80002328:	c715                	beqz	a4,80002354 <kwait+0xfa>
    8000232a:	854a                	mv	a0,s2
    8000232c:	f05ff0ef          	jal	80002230 <killed>
    80002330:	e115                	bnez	a0,80002354 <kwait+0xfa>
    sleep_prepare(p); //DOC: wait-sleep
    80002332:	854a                	mv	a0,s2
    80002334:	c83ff0ef          	jal	80001fb6 <sleep_prepare>
    release(&wait_lock);
    80002338:	855a                	mv	a0,s6
    8000233a:	977fe0ef          	jal	80000cb0 <release>
    sleep();
    8000233e:	cb5ff0ef          	jal	80001ff2 <sleep>
    acquire(&wait_lock);
    80002342:	855a                	mv	a0,s6
    80002344:	8e5fe0ef          	jal	80000c28 <acquire>
    havekids = 0;
    80002348:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000234a:	00012497          	auipc	s1,0x12
    8000234e:	8fe48493          	addi	s1,s1,-1794 # 80013c48 <proc>
    80002352:	bf6d                	j	8000230c <kwait+0xb2>
      release(&wait_lock);
    80002354:	00011517          	auipc	a0,0x11
    80002358:	4dc50513          	addi	a0,a0,1244 # 80013830 <wait_lock>
    8000235c:	955fe0ef          	jal	80000cb0 <release>
      return -1;
    80002360:	59fd                	li	s3,-1
    80002362:	bf95                	j	800022d6 <kwait+0x7c>

0000000080002364 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002364:	7179                	addi	sp,sp,-48
    80002366:	f406                	sd	ra,40(sp)
    80002368:	f022                	sd	s0,32(sp)
    8000236a:	ec26                	sd	s1,24(sp)
    8000236c:	e84a                	sd	s2,16(sp)
    8000236e:	e44e                	sd	s3,8(sp)
    80002370:	e052                	sd	s4,0(sp)
    80002372:	1800                	addi	s0,sp,48
    80002374:	84aa                	mv	s1,a0
    80002376:	8a2e                	mv	s4,a1
    80002378:	89b2                	mv	s3,a2
    8000237a:	8936                	mv	s2,a3
  struct proc *p = myproc();
    8000237c:	dd0ff0ef          	jal	8000194c <myproc>
  if (user_dst) {
    80002380:	c085                	beqz	s1,800023a0 <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    80002382:	874a                	mv	a4,s2
    80002384:	86ce                	mv	a3,s3
    80002386:	8652                	mv	a2,s4
    80002388:	652c                	ld	a1,72(a0)
    8000238a:	6928                	ld	a0,80(a0)
    8000238c:	9faff0ef          	jal	80001586 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002390:	70a2                	ld	ra,40(sp)
    80002392:	7402                	ld	s0,32(sp)
    80002394:	64e2                	ld	s1,24(sp)
    80002396:	6942                	ld	s2,16(sp)
    80002398:	69a2                	ld	s3,8(sp)
    8000239a:	6a02                	ld	s4,0(sp)
    8000239c:	6145                	addi	sp,sp,48
    8000239e:	8082                	ret
    memmove((char *)dst, src, len);
    800023a0:	0009061b          	sext.w	a2,s2
    800023a4:	85ce                	mv	a1,s3
    800023a6:	8552                	mv	a0,s4
    800023a8:	9a1fe0ef          	jal	80000d48 <memmove>
    return 0;
    800023ac:	8526                	mv	a0,s1
    800023ae:	b7cd                	j	80002390 <either_copyout+0x2c>

00000000800023b0 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800023b0:	7179                	addi	sp,sp,-48
    800023b2:	f406                	sd	ra,40(sp)
    800023b4:	f022                	sd	s0,32(sp)
    800023b6:	ec26                	sd	s1,24(sp)
    800023b8:	e84a                	sd	s2,16(sp)
    800023ba:	e44e                	sd	s3,8(sp)
    800023bc:	e052                	sd	s4,0(sp)
    800023be:	1800                	addi	s0,sp,48
    800023c0:	8a2a                	mv	s4,a0
    800023c2:	84ae                	mv	s1,a1
    800023c4:	89b2                	mv	s3,a2
    800023c6:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800023c8:	d84ff0ef          	jal	8000194c <myproc>
  if (user_src) {
    800023cc:	c085                	beqz	s1,800023ec <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    800023ce:	874a                	mv	a4,s2
    800023d0:	86ce                	mv	a3,s3
    800023d2:	8652                	mv	a2,s4
    800023d4:	652c                	ld	a1,72(a0)
    800023d6:	6928                	ld	a0,80(a0)
    800023d8:	a74ff0ef          	jal	8000164c <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    800023dc:	70a2                	ld	ra,40(sp)
    800023de:	7402                	ld	s0,32(sp)
    800023e0:	64e2                	ld	s1,24(sp)
    800023e2:	6942                	ld	s2,16(sp)
    800023e4:	69a2                	ld	s3,8(sp)
    800023e6:	6a02                	ld	s4,0(sp)
    800023e8:	6145                	addi	sp,sp,48
    800023ea:	8082                	ret
    memmove(dst, (char *)src, len);
    800023ec:	0009061b          	sext.w	a2,s2
    800023f0:	85ce                	mv	a1,s3
    800023f2:	8552                	mv	a0,s4
    800023f4:	955fe0ef          	jal	80000d48 <memmove>
    return 0;
    800023f8:	8526                	mv	a0,s1
    800023fa:	b7cd                	j	800023dc <either_copyin+0x2c>

00000000800023fc <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800023fc:	715d                	addi	sp,sp,-80
    800023fe:	e486                	sd	ra,72(sp)
    80002400:	e0a2                	sd	s0,64(sp)
    80002402:	fc26                	sd	s1,56(sp)
    80002404:	f84a                	sd	s2,48(sp)
    80002406:	f44e                	sd	s3,40(sp)
    80002408:	f052                	sd	s4,32(sp)
    8000240a:	ec56                	sd	s5,24(sp)
    8000240c:	e85a                	sd	s6,16(sp)
    8000240e:	e45e                	sd	s7,8(sp)
    80002410:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    80002412:	00006517          	auipc	a0,0x6
    80002416:	c6650513          	addi	a0,a0,-922 # 80008078 <etext+0x78>
    8000241a:	8f0fe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000241e:	00012497          	auipc	s1,0x12
    80002422:	98248493          	addi	s1,s1,-1662 # 80013da0 <proc+0x158>
    80002426:	00018917          	auipc	s2,0x18
    8000242a:	37a90913          	addi	s2,s2,890 # 8001a7a0 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000242e:	4b19                	li	s6,6
      state = states[p->state];
    else
      state = "???";
    80002430:	00006997          	auipc	s3,0x6
    80002434:	df098993          	addi	s3,s3,-528 # 80008220 <etext+0x220>
    printk("%d %s %s", p->pid, state, p->name);
    80002438:	00006a97          	auipc	s5,0x6
    8000243c:	df0a8a93          	addi	s5,s5,-528 # 80008228 <etext+0x228>
    printk("\n");
    80002440:	00006a17          	auipc	s4,0x6
    80002444:	c38a0a13          	addi	s4,s4,-968 # 80008078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002448:	00006b97          	auipc	s7,0x6
    8000244c:	310b8b93          	addi	s7,s7,784 # 80008758 <states.0>
    80002450:	a829                	j	8000246a <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002452:	edc6a583          	lw	a1,-292(a3)
    80002456:	8556                	mv	a0,s5
    80002458:	8b2fe0ef          	jal	8000050a <printk>
    printk("\n");
    8000245c:	8552                	mv	a0,s4
    8000245e:	8acfe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002462:	1a848493          	addi	s1,s1,424
    80002466:	03248263          	beq	s1,s2,8000248a <procdump+0x8e>
    if (p->state == UNUSED)
    8000246a:	86a6                	mv	a3,s1
    8000246c:	ec04a783          	lw	a5,-320(s1)
    80002470:	dbed                	beqz	a5,80002462 <procdump+0x66>
      state = "???";
    80002472:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002474:	fcfb6fe3          	bltu	s6,a5,80002452 <procdump+0x56>
    80002478:	02079713          	slli	a4,a5,0x20
    8000247c:	01d75793          	srli	a5,a4,0x1d
    80002480:	97de                	add	a5,a5,s7
    80002482:	6390                	ld	a2,0(a5)
    80002484:	f679                	bnez	a2,80002452 <procdump+0x56>
      state = "???";
    80002486:	864e                	mv	a2,s3
    80002488:	b7e9                	j	80002452 <procdump+0x56>
  }
}
    8000248a:	60a6                	ld	ra,72(sp)
    8000248c:	6406                	ld	s0,64(sp)
    8000248e:	74e2                	ld	s1,56(sp)
    80002490:	7942                	ld	s2,48(sp)
    80002492:	79a2                	ld	s3,40(sp)
    80002494:	7a02                	ld	s4,32(sp)
    80002496:	6ae2                	ld	s5,24(sp)
    80002498:	6b42                	ld	s6,16(sp)
    8000249a:	6ba2                	ld	s7,8(sp)
    8000249c:	6161                	addi	sp,sp,80
    8000249e:	8082                	ret

00000000800024a0 <kpause_proc>:

/* MODULE 1: Process Pause/Resume */
int
kpause_proc(int pid)
{
    800024a0:	711d                	addi	sp,sp,-96
    800024a2:	ec86                	sd	ra,88(sp)
    800024a4:	e8a2                	sd	s0,80(sp)
    800024a6:	ec5e                	sd	s7,24(sp)
    800024a8:	1080                	addi	s0,sp,96
  struct proc *p;

  if (pid <= 1)
    800024aa:	4785                	li	a5,1
    800024ac:	14a7de63          	bge	a5,a0,80002608 <kpause_proc+0x168>
    800024b0:	e4a6                	sd	s1,72(sp)
    800024b2:	e0ca                	sd	s2,64(sp)
    800024b4:	fc4e                	sd	s3,56(sp)
    800024b6:	89aa                	mv	s3,a0
    return -1; // Cannot pause initproc (PID 1) or invalid PID

  for (p = proc; p < &proc[NPROC]; p++) {
    800024b8:	00011497          	auipc	s1,0x11
    800024bc:	79048493          	addi	s1,s1,1936 # 80013c48 <proc>
    800024c0:	00018917          	auipc	s2,0x18
    800024c4:	18890913          	addi	s2,s2,392 # 8001a648 <tickslock>
    acquire(&p->lock);
    800024c8:	8526                	mv	a0,s1
    800024ca:	f5efe0ef          	jal	80000c28 <acquire>
    if (p->pid == pid) {
    800024ce:	58dc                	lw	a5,52(s1)
    800024d0:	01378e63          	beq	a5,s3,800024ec <kpause_proc+0x4c>
          release(&p->lock);
          for (volatile int d = 0; d < 1000; d++) ;
        }
      }
    }
    release(&p->lock);
    800024d4:	8526                	mv	a0,s1
    800024d6:	fdafe0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800024da:	1a848493          	addi	s1,s1,424
    800024de:	ff2495e3          	bne	s1,s2,800024c8 <kpause_proc+0x28>
  }
  return -1;
    800024e2:	5bfd                	li	s7,-1
    800024e4:	64a6                	ld	s1,72(sp)
    800024e6:	6906                	ld	s2,64(sp)
    800024e8:	79e2                	ld	s3,56(sp)
    800024ea:	a0dd                	j	800025d0 <kpause_proc+0x130>
      if (p->state != RUNNABLE && p->state != RUNNING && p->state != SLEEPING) {
    800024ec:	4c9c                	lw	a5,24(s1)
    800024ee:	37f9                	addiw	a5,a5,-2
    800024f0:	4709                	li	a4,2
    800024f2:	08f76163          	bltu	a4,a5,80002574 <kpause_proc+0xd4>
      if (p->paused || p->state == PAUSED) {
    800024f6:	02c4ab83          	lw	s7,44(s1)
    800024fa:	080b9563          	bnez	s7,80002584 <kpause_proc+0xe4>
      p->paused = 1;
    800024fe:	4785                	li	a5,1
    80002500:	d4dc                	sw	a5,44(s1)
      if (p == myproc()) {
    80002502:	c4aff0ef          	jal	8000194c <myproc>
    80002506:	08950763          	beq	a0,s1,80002594 <kpause_proc+0xf4>
      } else if (p->state == RUNNABLE) {
    8000250a:	4c98                	lw	a4,24(s1)
    8000250c:	478d                	li	a5,3
    8000250e:	08f70e63          	beq	a4,a5,800025aa <kpause_proc+0x10a>
    80002512:	f852                	sd	s4,48(sp)
    80002514:	f456                	sd	s5,40(sp)
    80002516:	f05a                	sd	s6,32(sp)
        release(&p->lock);
    80002518:	8526                	mv	a0,s1
    8000251a:	f96fe0ef          	jal	80000cb0 <release>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    8000251e:	4a15                	li	s4,5
          if (p->state == PAUSED) {
    80002520:	4a99                	li	s5,6
          if (p->state == RUNNABLE) {
    80002522:	4b0d                	li	s6,3
          for (volatile int d = 0; d < 1000; d++) ;
    80002524:	3e700913          	li	s2,999
          acquire(&p->lock);
    80002528:	8526                	mv	a0,s1
    8000252a:	efefe0ef          	jal	80000c28 <acquire>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    8000252e:	58dc                	lw	a5,52(s1)
    80002530:	09379663          	bne	a5,s3,800025bc <kpause_proc+0x11c>
    80002534:	4c9c                	lw	a5,24(s1)
    80002536:	09478363          	beq	a5,s4,800025bc <kpause_proc+0x11c>
    8000253a:	0284ab83          	lw	s7,40(s1)
    8000253e:	060b9f63          	bnez	s7,800025bc <kpause_proc+0x11c>
          if (p->state == PAUSED) {
    80002542:	09578d63          	beq	a5,s5,800025dc <kpause_proc+0x13c>
          if (p->state == RUNNABLE) {
    80002546:	0b678563          	beq	a5,s6,800025f0 <kpause_proc+0x150>
          release(&p->lock);
    8000254a:	8526                	mv	a0,s1
    8000254c:	f64fe0ef          	jal	80000cb0 <release>
          for (volatile int d = 0; d < 1000; d++) ;
    80002550:	fa042623          	sw	zero,-84(s0)
    80002554:	fac42783          	lw	a5,-84(s0)
    80002558:	2781                	sext.w	a5,a5
    8000255a:	fcf947e3          	blt	s2,a5,80002528 <kpause_proc+0x88>
    8000255e:	fac42783          	lw	a5,-84(s0)
    80002562:	2785                	addiw	a5,a5,1
    80002564:	faf42623          	sw	a5,-84(s0)
    80002568:	fac42783          	lw	a5,-84(s0)
    8000256c:	2781                	sext.w	a5,a5
    8000256e:	fef958e3          	bge	s2,a5,8000255e <kpause_proc+0xbe>
    80002572:	bf5d                	j	80002528 <kpause_proc+0x88>
        release(&p->lock);
    80002574:	8526                	mv	a0,s1
    80002576:	f3afe0ef          	jal	80000cb0 <release>
        return -1; // Cannot pause if not in an active state (e.g. ZOMBIE or UNUSED)
    8000257a:	5bfd                	li	s7,-1
    8000257c:	64a6                	ld	s1,72(sp)
    8000257e:	6906                	ld	s2,64(sp)
    80002580:	79e2                	ld	s3,56(sp)
    80002582:	a0b9                	j	800025d0 <kpause_proc+0x130>
        release(&p->lock);
    80002584:	8526                	mv	a0,s1
    80002586:	f2afe0ef          	jal	80000cb0 <release>
        return -1; // Process is already paused or pause requested
    8000258a:	5bfd                	li	s7,-1
    8000258c:	64a6                	ld	s1,72(sp)
    8000258e:	6906                	ld	s2,64(sp)
    80002590:	79e2                	ld	s3,56(sp)
    80002592:	a83d                	j	800025d0 <kpause_proc+0x130>
        p->state = PAUSED;
    80002594:	4799                	li	a5,6
    80002596:	cc9c                	sw	a5,24(s1)
        sched();
    80002598:	905ff0ef          	jal	80001e9c <sched>
        release(&p->lock);
    8000259c:	8526                	mv	a0,s1
    8000259e:	f12fe0ef          	jal	80000cb0 <release>
        return 0;
    800025a2:	64a6                	ld	s1,72(sp)
    800025a4:	6906                	ld	s2,64(sp)
    800025a6:	79e2                	ld	s3,56(sp)
    800025a8:	a025                	j	800025d0 <kpause_proc+0x130>
        p->state = PAUSED;
    800025aa:	4799                	li	a5,6
    800025ac:	cc9c                	sw	a5,24(s1)
        release(&p->lock);
    800025ae:	8526                	mv	a0,s1
    800025b0:	f00fe0ef          	jal	80000cb0 <release>
        return 0;
    800025b4:	64a6                	ld	s1,72(sp)
    800025b6:	6906                	ld	s2,64(sp)
    800025b8:	79e2                	ld	s3,56(sp)
    800025ba:	a819                	j	800025d0 <kpause_proc+0x130>
            release(&p->lock);
    800025bc:	8526                	mv	a0,s1
    800025be:	ef2fe0ef          	jal	80000cb0 <release>
            return -1;
    800025c2:	5bfd                	li	s7,-1
    800025c4:	64a6                	ld	s1,72(sp)
    800025c6:	6906                	ld	s2,64(sp)
    800025c8:	79e2                	ld	s3,56(sp)
    800025ca:	7a42                	ld	s4,48(sp)
    800025cc:	7aa2                	ld	s5,40(sp)
    800025ce:	7b02                	ld	s6,32(sp)
}
    800025d0:	855e                	mv	a0,s7
    800025d2:	60e6                	ld	ra,88(sp)
    800025d4:	6446                	ld	s0,80(sp)
    800025d6:	6be2                	ld	s7,24(sp)
    800025d8:	6125                	addi	sp,sp,96
    800025da:	8082                	ret
            release(&p->lock);
    800025dc:	8526                	mv	a0,s1
    800025de:	ed2fe0ef          	jal	80000cb0 <release>
            return 0;
    800025e2:	64a6                	ld	s1,72(sp)
    800025e4:	6906                	ld	s2,64(sp)
    800025e6:	79e2                	ld	s3,56(sp)
    800025e8:	7a42                	ld	s4,48(sp)
    800025ea:	7aa2                	ld	s5,40(sp)
    800025ec:	7b02                	ld	s6,32(sp)
    800025ee:	b7cd                	j	800025d0 <kpause_proc+0x130>
            p->state = PAUSED;
    800025f0:	4799                	li	a5,6
    800025f2:	cc9c                	sw	a5,24(s1)
            release(&p->lock);
    800025f4:	8526                	mv	a0,s1
    800025f6:	ebafe0ef          	jal	80000cb0 <release>
            return 0;
    800025fa:	64a6                	ld	s1,72(sp)
    800025fc:	6906                	ld	s2,64(sp)
    800025fe:	79e2                	ld	s3,56(sp)
    80002600:	7a42                	ld	s4,48(sp)
    80002602:	7aa2                	ld	s5,40(sp)
    80002604:	7b02                	ld	s6,32(sp)
    80002606:	b7e9                	j	800025d0 <kpause_proc+0x130>
    return -1; // Cannot pause initproc (PID 1) or invalid PID
    80002608:	5bfd                	li	s7,-1
    8000260a:	b7d9                	j	800025d0 <kpause_proc+0x130>

000000008000260c <kresume_proc>:
int
kresume_proc(int pid)
{
  struct proc *p;

  if (pid <= 0)
    8000260c:	06a05963          	blez	a0,8000267e <kresume_proc+0x72>
{
    80002610:	7179                	addi	sp,sp,-48
    80002612:	f406                	sd	ra,40(sp)
    80002614:	f022                	sd	s0,32(sp)
    80002616:	ec26                	sd	s1,24(sp)
    80002618:	e84a                	sd	s2,16(sp)
    8000261a:	e44e                	sd	s3,8(sp)
    8000261c:	1800                	addi	s0,sp,48
    8000261e:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002620:	00011497          	auipc	s1,0x11
    80002624:	62848493          	addi	s1,s1,1576 # 80013c48 <proc>
    80002628:	00018997          	auipc	s3,0x18
    8000262c:	02098993          	addi	s3,s3,32 # 8001a648 <tickslock>
    acquire(&p->lock);
    80002630:	8526                	mv	a0,s1
    80002632:	df6fe0ef          	jal	80000c28 <acquire>
    if (p->pid == pid) {
    80002636:	58dc                	lw	a5,52(s1)
    80002638:	01278b63          	beq	a5,s2,8000264e <kresume_proc+0x42>
      p->paused = 0;
      p->state = RUNNABLE;
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    8000263c:	8526                	mv	a0,s1
    8000263e:	e72fe0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002642:	1a848493          	addi	s1,s1,424
    80002646:	ff3495e3          	bne	s1,s3,80002630 <kresume_proc+0x24>
  }
  return -1;
    8000264a:	557d                	li	a0,-1
    8000264c:	a829                	j	80002666 <kresume_proc+0x5a>
      if (p->state != PAUSED) {
    8000264e:	4c98                	lw	a4,24(s1)
    80002650:	4799                	li	a5,6
    80002652:	02f71163          	bne	a4,a5,80002674 <kresume_proc+0x68>
      p->paused = 0;
    80002656:	0204a623          	sw	zero,44(s1)
      p->state = RUNNABLE;
    8000265a:	478d                	li	a5,3
    8000265c:	cc9c                	sw	a5,24(s1)
      release(&p->lock);
    8000265e:	8526                	mv	a0,s1
    80002660:	e50fe0ef          	jal	80000cb0 <release>
      return 0;
    80002664:	4501                	li	a0,0
}
    80002666:	70a2                	ld	ra,40(sp)
    80002668:	7402                	ld	s0,32(sp)
    8000266a:	64e2                	ld	s1,24(sp)
    8000266c:	6942                	ld	s2,16(sp)
    8000266e:	69a2                	ld	s3,8(sp)
    80002670:	6145                	addi	sp,sp,48
    80002672:	8082                	ret
        release(&p->lock);
    80002674:	8526                	mv	a0,s1
    80002676:	e3afe0ef          	jal	80000cb0 <release>
        return -1; // Process is not in PAUSED state
    8000267a:	557d                	li	a0,-1
    8000267c:	b7ed                	j	80002666 <kresume_proc+0x5a>
    return -1;
    8000267e:	557d                	li	a0,-1
}
    80002680:	8082                	ret

0000000080002682 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002682:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002686:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    8000268a:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    8000268c:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    8000268e:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002692:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002696:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    8000269a:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    8000269e:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800026a2:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800026a6:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800026aa:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800026ae:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800026b2:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800026b6:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800026ba:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800026be:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800026c0:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800026c2:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800026c6:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800026ca:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800026ce:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800026d2:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800026d6:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800026da:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800026de:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800026e2:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800026e6:	0685bd83          	ld	s11,104(a1)
        
        ret
    800026ea:	8082                	ret

00000000800026ec <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800026ec:	1141                	addi	sp,sp,-16
    800026ee:	e406                	sd	ra,8(sp)
    800026f0:	e022                	sd	s0,0(sp)
    800026f2:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800026f4:	00006597          	auipc	a1,0x6
    800026f8:	b7c58593          	addi	a1,a1,-1156 # 80008270 <etext+0x270>
    800026fc:	00018517          	auipc	a0,0x18
    80002700:	f4c50513          	addi	a0,a0,-180 # 8001a648 <tickslock>
    80002704:	ca4fe0ef          	jal	80000ba8 <initlock>
}
    80002708:	60a2                	ld	ra,8(sp)
    8000270a:	6402                	ld	s0,0(sp)
    8000270c:	0141                	addi	sp,sp,16
    8000270e:	8082                	ret

0000000080002710 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002710:	1141                	addi	sp,sp,-16
    80002712:	e406                	sd	ra,8(sp)
    80002714:	e022                	sd	s0,0(sp)
    80002716:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002718:	00003797          	auipc	a5,0x3
    8000271c:	37878793          	addi	a5,a5,888 # 80005a90 <kernelvec>
    80002720:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002724:	60a2                	ld	ra,8(sp)
    80002726:	6402                	ld	s0,0(sp)
    80002728:	0141                	addi	sp,sp,16
    8000272a:	8082                	ret

000000008000272c <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    8000272c:	1141                	addi	sp,sp,-16
    8000272e:	e406                	sd	ra,8(sp)
    80002730:	e022                	sd	s0,0(sp)
    80002732:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002734:	a18ff0ef          	jal	8000194c <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002738:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000273c:	04000737          	lui	a4,0x4000
    80002740:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80002742:	0732                	slli	a4,a4,0xc
    80002744:	00005797          	auipc	a5,0x5
    80002748:	8bc78793          	addi	a5,a5,-1860 # 80007000 <_trampoline>
    8000274c:	00005697          	auipc	a3,0x5
    80002750:	8b468693          	addi	a3,a3,-1868 # 80007000 <_trampoline>
    80002754:	8f95                	sub	a5,a5,a3
    80002756:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002758:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    8000275c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    8000275e:	18002773          	csrr	a4,satp
    80002762:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002764:	6d38                	ld	a4,88(a0)
    80002766:	613c                	ld	a5,64(a0)
    80002768:	6685                	lui	a3,0x1
    8000276a:	97b6                	add	a5,a5,a3
    8000276c:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000276e:	6d3c                	ld	a5,88(a0)
    80002770:	00000717          	auipc	a4,0x0
    80002774:	0fc70713          	addi	a4,a4,252 # 8000286c <usertrap>
    80002778:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    8000277a:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    8000277c:	8712                	mv	a4,tp
    8000277e:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002780:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002784:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002788:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    8000278c:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002790:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002792:	6f9c                	ld	a5,24(a5)
    80002794:	14179073          	csrw	sepc,a5
}
    80002798:	60a2                	ld	ra,8(sp)
    8000279a:	6402                	ld	s0,0(sp)
    8000279c:	0141                	addi	sp,sp,16
    8000279e:	8082                	ret

00000000800027a0 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800027a0:	1141                	addi	sp,sp,-16
    800027a2:	e406                	sd	ra,8(sp)
    800027a4:	e022                	sd	s0,0(sp)
    800027a6:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    800027a8:	970ff0ef          	jal	80001918 <cpuid>
    800027ac:	cd11                	beqz	a0,800027c8 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    800027ae:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800027b2:	000f4737          	lui	a4,0xf4
    800027b6:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800027ba:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800027bc:	14d79073          	csrw	stimecmp,a5
}
    800027c0:	60a2                	ld	ra,8(sp)
    800027c2:	6402                	ld	s0,0(sp)
    800027c4:	0141                	addi	sp,sp,16
    800027c6:	8082                	ret
    acquire(&tickslock);
    800027c8:	00018517          	auipc	a0,0x18
    800027cc:	e8050513          	addi	a0,a0,-384 # 8001a648 <tickslock>
    800027d0:	c58fe0ef          	jal	80000c28 <acquire>
    ticks++;
    800027d4:	00009717          	auipc	a4,0x9
    800027d8:	f4470713          	addi	a4,a4,-188 # 8000b718 <ticks>
    800027dc:	431c                	lw	a5,0(a4)
    800027de:	2785                	addiw	a5,a5,1
    800027e0:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800027e2:	853a                	mv	a0,a4
    800027e4:	83fff0ef          	jal	80002022 <wakeup>
    release(&tickslock);
    800027e8:	00018517          	auipc	a0,0x18
    800027ec:	e6050513          	addi	a0,a0,-416 # 8001a648 <tickslock>
    800027f0:	cc0fe0ef          	jal	80000cb0 <release>
    800027f4:	bf6d                	j	800027ae <clockintr+0xe>

00000000800027f6 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    800027f6:	1101                	addi	sp,sp,-32
    800027f8:	ec06                	sd	ra,24(sp)
    800027fa:	e822                	sd	s0,16(sp)
    800027fc:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    800027fe:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    80002802:	57fd                	li	a5,-1
    80002804:	17fe                	slli	a5,a5,0x3f
    80002806:	07a5                	addi	a5,a5,9
    80002808:	00f70c63          	beq	a4,a5,80002820 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    8000280c:	57fd                	li	a5,-1
    8000280e:	17fe                	slli	a5,a5,0x3f
    80002810:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80002812:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    80002814:	04f70863          	beq	a4,a5,80002864 <devintr+0x6e>
  }
}
    80002818:	60e2                	ld	ra,24(sp)
    8000281a:	6442                	ld	s0,16(sp)
    8000281c:	6105                	addi	sp,sp,32
    8000281e:	8082                	ret
    80002820:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002822:	31c030ef          	jal	80005b3e <plic_claim>
    80002826:	872a                	mv	a4,a0
    80002828:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    8000282a:	47a9                	li	a5,10
    8000282c:	00f50963          	beq	a0,a5,8000283e <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    80002830:	4785                	li	a5,1
    80002832:	00f50963          	beq	a0,a5,80002844 <devintr+0x4e>
    return 1;
    80002836:	4505                	li	a0,1
    } else if (irq) {
    80002838:	eb09                	bnez	a4,8000284a <devintr+0x54>
    8000283a:	64a2                	ld	s1,8(sp)
    8000283c:	bff1                	j	80002818 <devintr+0x22>
      uartintr();
    8000283e:	9b0fe0ef          	jal	800009ee <uartintr>
    if (irq)
    80002842:	a819                	j	80002858 <devintr+0x62>
      virtio_disk_intr();
    80002844:	7b6030ef          	jal	80005ffa <virtio_disk_intr>
    if (irq)
    80002848:	a801                	j	80002858 <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    8000284a:	85ba                	mv	a1,a4
    8000284c:	00006517          	auipc	a0,0x6
    80002850:	a2c50513          	addi	a0,a0,-1492 # 80008278 <etext+0x278>
    80002854:	cb7fd0ef          	jal	8000050a <printk>
      plic_complete(irq);
    80002858:	8526                	mv	a0,s1
    8000285a:	306030ef          	jal	80005b60 <plic_complete>
    return 1;
    8000285e:	4505                	li	a0,1
    80002860:	64a2                	ld	s1,8(sp)
    80002862:	bf5d                	j	80002818 <devintr+0x22>
    clockintr();
    80002864:	f3dff0ef          	jal	800027a0 <clockintr>
    return 2;
    80002868:	4509                	li	a0,2
    8000286a:	b77d                	j	80002818 <devintr+0x22>

000000008000286c <usertrap>:
{
    8000286c:	1101                	addi	sp,sp,-32
    8000286e:	ec06                	sd	ra,24(sp)
    80002870:	e822                	sd	s0,16(sp)
    80002872:	e426                	sd	s1,8(sp)
    80002874:	e04a                	sd	s2,0(sp)
    80002876:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002878:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    8000287c:	1007f793          	andi	a5,a5,256
    80002880:	eba5                	bnez	a5,800028f0 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002882:	00003797          	auipc	a5,0x3
    80002886:	20e78793          	addi	a5,a5,526 # 80005a90 <kernelvec>
    8000288a:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    8000288e:	8beff0ef          	jal	8000194c <myproc>
    80002892:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002894:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002896:	14102773          	csrr	a4,sepc
    8000289a:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    8000289c:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    800028a0:	47a1                	li	a5,8
    800028a2:	04f70d63          	beq	a4,a5,800028fc <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    800028a6:	f51ff0ef          	jal	800027f6 <devintr>
    800028aa:	892a                	mv	s2,a0
    800028ac:	e525                	bnez	a0,80002914 <usertrap+0xa8>
    800028ae:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800028b2:	47bd                	li	a5,15
    800028b4:	08f70e63          	beq	a4,a5,80002950 <usertrap+0xe4>
    800028b8:	14202773          	csrr	a4,scause
    800028bc:	47b5                	li	a5,13
    800028be:	08f70963          	beq	a4,a5,80002950 <usertrap+0xe4>
    800028c2:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800028c6:	58d0                	lw	a2,52(s1)
    800028c8:	00006517          	auipc	a0,0x6
    800028cc:	9f050513          	addi	a0,a0,-1552 # 800082b8 <etext+0x2b8>
    800028d0:	c3bfd0ef          	jal	8000050a <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028d4:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800028d8:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800028dc:	00006517          	auipc	a0,0x6
    800028e0:	a0c50513          	addi	a0,a0,-1524 # 800082e8 <etext+0x2e8>
    800028e4:	c27fd0ef          	jal	8000050a <printk>
    setkilled(p);
    800028e8:	8526                	mv	a0,s1
    800028ea:	911ff0ef          	jal	800021fa <setkilled>
    800028ee:	a01d                	j	80002914 <usertrap+0xa8>
    panic("usertrap: not from user mode");
    800028f0:	00006517          	auipc	a0,0x6
    800028f4:	9a850513          	addi	a0,a0,-1624 # 80008298 <etext+0x298>
    800028f8:	f3dfd0ef          	jal	80000834 <panic>
    if (killed(p))
    800028fc:	935ff0ef          	jal	80002230 <killed>
    80002900:	e521                	bnez	a0,80002948 <usertrap+0xdc>
    p->trapframe->epc += 4;
    80002902:	6cb8                	ld	a4,88(s1)
    80002904:	6f1c                	ld	a5,24(a4)
    80002906:	0791                	addi	a5,a5,4
    80002908:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    8000290a:	10016073          	csrsi	sstatus,2
    syscall();
    8000290e:	256000ef          	jal	80002b64 <syscall>
  int which_dev = 0;
    80002912:	4901                	li	s2,0
  if (killed(p))
    80002914:	8526                	mv	a0,s1
    80002916:	91bff0ef          	jal	80002230 <killed>
    8000291a:	e921                	bnez	a0,8000296a <usertrap+0xfe>
  if (p->paused)
    8000291c:	54dc                	lw	a5,44(s1)
    8000291e:	ebb1                	bnez	a5,80002972 <usertrap+0x106>
  else if (which_dev == 2)
    80002920:	4789                	li	a5,2
    80002922:	04f90b63          	beq	s2,a5,80002978 <usertrap+0x10c>
  if (killed(p))
    80002926:	8526                	mv	a0,s1
    80002928:	909ff0ef          	jal	80002230 <killed>
    8000292c:	e929                	bnez	a0,8000297e <usertrap+0x112>
  prepare_return();
    8000292e:	dffff0ef          	jal	8000272c <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002932:	68a8                	ld	a0,80(s1)
    80002934:	8131                	srli	a0,a0,0xc
}
    80002936:	57fd                	li	a5,-1
    80002938:	17fe                	slli	a5,a5,0x3f
    8000293a:	8d5d                	or	a0,a0,a5
    8000293c:	60e2                	ld	ra,24(sp)
    8000293e:	6442                	ld	s0,16(sp)
    80002940:	64a2                	ld	s1,8(sp)
    80002942:	6902                	ld	s2,0(sp)
    80002944:	6105                	addi	sp,sp,32
    80002946:	8082                	ret
      kexit(-1);
    80002948:	557d                	li	a0,-1
    8000294a:	f94ff0ef          	jal	800020de <kexit>
    8000294e:	bf55                	j	80002902 <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    80002950:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80002954:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80002958:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    8000295a:	0016b693          	seqz	a3,a3
    8000295e:	64ac                	ld	a1,72(s1)
    80002960:	68a8                	ld	a0,80(s1)
    80002962:	ba9fe0ef          	jal	8000150a <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002966:	f55d                	bnez	a0,80002914 <usertrap+0xa8>
    80002968:	bfa9                	j	800028c2 <usertrap+0x56>
    kexit(-1);
    8000296a:	557d                	li	a0,-1
    8000296c:	f72ff0ef          	jal	800020de <kexit>
    80002970:	b775                	j	8000291c <usertrap+0xb0>
    pause_yield();
    80002972:	e12ff0ef          	jal	80001f84 <pause_yield>
    80002976:	bf45                	j	80002926 <usertrap+0xba>
    yield();
    80002978:	de0ff0ef          	jal	80001f58 <yield>
    8000297c:	b76d                	j	80002926 <usertrap+0xba>
    kexit(-1);
    8000297e:	557d                	li	a0,-1
    80002980:	f5eff0ef          	jal	800020de <kexit>
    80002984:	b76d                	j	8000292e <usertrap+0xc2>

0000000080002986 <kerneltrap>:
{
    80002986:	7179                	addi	sp,sp,-48
    80002988:	f406                	sd	ra,40(sp)
    8000298a:	f022                	sd	s0,32(sp)
    8000298c:	ec26                	sd	s1,24(sp)
    8000298e:	e84a                	sd	s2,16(sp)
    80002990:	e44e                	sd	s3,8(sp)
    80002992:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002994:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002998:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    8000299c:	142027f3          	csrr	a5,scause
    800029a0:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    800029a2:	1004f793          	andi	a5,s1,256
    800029a6:	c795                	beqz	a5,800029d2 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800029a8:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800029ac:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    800029ae:	eb85                	bnez	a5,800029de <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    800029b0:	e47ff0ef          	jal	800027f6 <devintr>
    800029b4:	c91d                	beqz	a0,800029ea <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    800029b6:	4789                	li	a5,2
    800029b8:	04f50a63          	beq	a0,a5,80002a0c <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    800029bc:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800029c0:	10049073          	csrw	sstatus,s1
}
    800029c4:	70a2                	ld	ra,40(sp)
    800029c6:	7402                	ld	s0,32(sp)
    800029c8:	64e2                	ld	s1,24(sp)
    800029ca:	6942                	ld	s2,16(sp)
    800029cc:	69a2                	ld	s3,8(sp)
    800029ce:	6145                	addi	sp,sp,48
    800029d0:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800029d2:	00006517          	auipc	a0,0x6
    800029d6:	93e50513          	addi	a0,a0,-1730 # 80008310 <etext+0x310>
    800029da:	e5bfd0ef          	jal	80000834 <panic>
    panic("kerneltrap: interrupts enabled");
    800029de:	00006517          	auipc	a0,0x6
    800029e2:	95a50513          	addi	a0,a0,-1702 # 80008338 <etext+0x338>
    800029e6:	e4ffd0ef          	jal	80000834 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800029ea:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800029ee:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    800029f2:	85ce                	mv	a1,s3
    800029f4:	00006517          	auipc	a0,0x6
    800029f8:	96450513          	addi	a0,a0,-1692 # 80008358 <etext+0x358>
    800029fc:	b0ffd0ef          	jal	8000050a <printk>
    panic("kerneltrap");
    80002a00:	00006517          	auipc	a0,0x6
    80002a04:	98050513          	addi	a0,a0,-1664 # 80008380 <etext+0x380>
    80002a08:	e2dfd0ef          	jal	80000834 <panic>
  if (which_dev == 2 && myproc() != 0)
    80002a0c:	f41fe0ef          	jal	8000194c <myproc>
    80002a10:	d555                	beqz	a0,800029bc <kerneltrap+0x36>
    yield();
    80002a12:	d46ff0ef          	jal	80001f58 <yield>
    80002a16:	b75d                	j	800029bc <kerneltrap+0x36>

0000000080002a18 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002a18:	1101                	addi	sp,sp,-32
    80002a1a:	ec06                	sd	ra,24(sp)
    80002a1c:	e822                	sd	s0,16(sp)
    80002a1e:	e426                	sd	s1,8(sp)
    80002a20:	1000                	addi	s0,sp,32
    80002a22:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002a24:	f29fe0ef          	jal	8000194c <myproc>
  switch (n) {
    80002a28:	4795                	li	a5,5
    80002a2a:	0497e163          	bltu	a5,s1,80002a6c <argraw+0x54>
    80002a2e:	048a                	slli	s1,s1,0x2
    80002a30:	00006717          	auipc	a4,0x6
    80002a34:	d6070713          	addi	a4,a4,-672 # 80008790 <states.0+0x38>
    80002a38:	94ba                	add	s1,s1,a4
    80002a3a:	409c                	lw	a5,0(s1)
    80002a3c:	97ba                	add	a5,a5,a4
    80002a3e:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002a40:	6d3c                	ld	a5,88(a0)
    80002a42:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002a44:	60e2                	ld	ra,24(sp)
    80002a46:	6442                	ld	s0,16(sp)
    80002a48:	64a2                	ld	s1,8(sp)
    80002a4a:	6105                	addi	sp,sp,32
    80002a4c:	8082                	ret
    return p->trapframe->a1;
    80002a4e:	6d3c                	ld	a5,88(a0)
    80002a50:	7fa8                	ld	a0,120(a5)
    80002a52:	bfcd                	j	80002a44 <argraw+0x2c>
    return p->trapframe->a2;
    80002a54:	6d3c                	ld	a5,88(a0)
    80002a56:	63c8                	ld	a0,128(a5)
    80002a58:	b7f5                	j	80002a44 <argraw+0x2c>
    return p->trapframe->a3;
    80002a5a:	6d3c                	ld	a5,88(a0)
    80002a5c:	67c8                	ld	a0,136(a5)
    80002a5e:	b7dd                	j	80002a44 <argraw+0x2c>
    return p->trapframe->a4;
    80002a60:	6d3c                	ld	a5,88(a0)
    80002a62:	6bc8                	ld	a0,144(a5)
    80002a64:	b7c5                	j	80002a44 <argraw+0x2c>
    return p->trapframe->a5;
    80002a66:	6d3c                	ld	a5,88(a0)
    80002a68:	6fc8                	ld	a0,152(a5)
    80002a6a:	bfe9                	j	80002a44 <argraw+0x2c>
  panic("argraw");
    80002a6c:	00006517          	auipc	a0,0x6
    80002a70:	92450513          	addi	a0,a0,-1756 # 80008390 <etext+0x390>
    80002a74:	dc1fd0ef          	jal	80000834 <panic>

0000000080002a78 <fetchaddr>:
{
    80002a78:	1101                	addi	sp,sp,-32
    80002a7a:	ec06                	sd	ra,24(sp)
    80002a7c:	e822                	sd	s0,16(sp)
    80002a7e:	e426                	sd	s1,8(sp)
    80002a80:	e04a                	sd	s2,0(sp)
    80002a82:	1000                	addi	s0,sp,32
    80002a84:	84aa                	mv	s1,a0
    80002a86:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002a88:	ec5fe0ef          	jal	8000194c <myproc>
  if (addr >= p->sz ||
    80002a8c:	652c                	ld	a1,72(a0)
    80002a8e:	02b4f663          	bgeu	s1,a1,80002aba <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002a92:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80002a96:	02f5e463          	bltu	a1,a5,80002abe <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002a9a:	4721                	li	a4,8
    80002a9c:	86a6                	mv	a3,s1
    80002a9e:	864a                	mv	a2,s2
    80002aa0:	6928                	ld	a0,80(a0)
    80002aa2:	babfe0ef          	jal	8000164c <copyin>
    80002aa6:	00a03533          	snez	a0,a0
    80002aaa:	40a0053b          	negw	a0,a0
}
    80002aae:	60e2                	ld	ra,24(sp)
    80002ab0:	6442                	ld	s0,16(sp)
    80002ab2:	64a2                	ld	s1,8(sp)
    80002ab4:	6902                	ld	s2,0(sp)
    80002ab6:	6105                	addi	sp,sp,32
    80002ab8:	8082                	ret
    return -1;
    80002aba:	557d                	li	a0,-1
    80002abc:	bfcd                	j	80002aae <fetchaddr+0x36>
    80002abe:	557d                	li	a0,-1
    80002ac0:	b7fd                	j	80002aae <fetchaddr+0x36>

0000000080002ac2 <fetchstr>:
{
    80002ac2:	7179                	addi	sp,sp,-48
    80002ac4:	f406                	sd	ra,40(sp)
    80002ac6:	f022                	sd	s0,32(sp)
    80002ac8:	ec26                	sd	s1,24(sp)
    80002aca:	e84a                	sd	s2,16(sp)
    80002acc:	e44e                	sd	s3,8(sp)
    80002ace:	1800                	addi	s0,sp,48
    80002ad0:	89aa                	mv	s3,a0
    80002ad2:	84ae                	mv	s1,a1
    80002ad4:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002ad6:	e77fe0ef          	jal	8000194c <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80002ada:	874a                	mv	a4,s2
    80002adc:	86ce                	mv	a3,s3
    80002ade:	8626                	mv	a2,s1
    80002ae0:	652c                	ld	a1,72(a0)
    80002ae2:	6928                	ld	a0,80(a0)
    80002ae4:	c05fe0ef          	jal	800016e8 <copyinstr>
    80002ae8:	00054c63          	bltz	a0,80002b00 <fetchstr+0x3e>
  return strlen(buf);
    80002aec:	8526                	mv	a0,s1
    80002aee:	b84fe0ef          	jal	80000e72 <strlen>
}
    80002af2:	70a2                	ld	ra,40(sp)
    80002af4:	7402                	ld	s0,32(sp)
    80002af6:	64e2                	ld	s1,24(sp)
    80002af8:	6942                	ld	s2,16(sp)
    80002afa:	69a2                	ld	s3,8(sp)
    80002afc:	6145                	addi	sp,sp,48
    80002afe:	8082                	ret
    return -1;
    80002b00:	557d                	li	a0,-1
    80002b02:	bfc5                	j	80002af2 <fetchstr+0x30>

0000000080002b04 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002b04:	1101                	addi	sp,sp,-32
    80002b06:	ec06                	sd	ra,24(sp)
    80002b08:	e822                	sd	s0,16(sp)
    80002b0a:	e426                	sd	s1,8(sp)
    80002b0c:	1000                	addi	s0,sp,32
    80002b0e:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b10:	f09ff0ef          	jal	80002a18 <argraw>
    80002b14:	c088                	sw	a0,0(s1)
}
    80002b16:	60e2                	ld	ra,24(sp)
    80002b18:	6442                	ld	s0,16(sp)
    80002b1a:	64a2                	ld	s1,8(sp)
    80002b1c:	6105                	addi	sp,sp,32
    80002b1e:	8082                	ret

0000000080002b20 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002b20:	1101                	addi	sp,sp,-32
    80002b22:	ec06                	sd	ra,24(sp)
    80002b24:	e822                	sd	s0,16(sp)
    80002b26:	e426                	sd	s1,8(sp)
    80002b28:	1000                	addi	s0,sp,32
    80002b2a:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b2c:	eedff0ef          	jal	80002a18 <argraw>
    80002b30:	e088                	sd	a0,0(s1)
}
    80002b32:	60e2                	ld	ra,24(sp)
    80002b34:	6442                	ld	s0,16(sp)
    80002b36:	64a2                	ld	s1,8(sp)
    80002b38:	6105                	addi	sp,sp,32
    80002b3a:	8082                	ret

0000000080002b3c <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002b3c:	1101                	addi	sp,sp,-32
    80002b3e:	ec06                	sd	ra,24(sp)
    80002b40:	e822                	sd	s0,16(sp)
    80002b42:	e426                	sd	s1,8(sp)
    80002b44:	e04a                	sd	s2,0(sp)
    80002b46:	1000                	addi	s0,sp,32
    80002b48:	892e                	mv	s2,a1
    80002b4a:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002b4c:	ecdff0ef          	jal	80002a18 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002b50:	8626                	mv	a2,s1
    80002b52:	85ca                	mv	a1,s2
    80002b54:	f6fff0ef          	jal	80002ac2 <fetchstr>
}
    80002b58:	60e2                	ld	ra,24(sp)
    80002b5a:	6442                	ld	s0,16(sp)
    80002b5c:	64a2                	ld	s1,8(sp)
    80002b5e:	6902                	ld	s2,0(sp)
    80002b60:	6105                	addi	sp,sp,32
    80002b62:	8082                	ret

0000000080002b64 <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80002b64:	1101                	addi	sp,sp,-32
    80002b66:	ec06                	sd	ra,24(sp)
    80002b68:	e822                	sd	s0,16(sp)
    80002b6a:	e426                	sd	s1,8(sp)
    80002b6c:	e04a                	sd	s2,0(sp)
    80002b6e:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002b70:	dddfe0ef          	jal	8000194c <myproc>
    80002b74:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002b76:	05853903          	ld	s2,88(a0)
    80002b7a:	0a893783          	ld	a5,168(s2)
    80002b7e:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002b82:	37fd                	addiw	a5,a5,-1
    80002b84:	476d                	li	a4,27
    80002b86:	00f76f63          	bltu	a4,a5,80002ba4 <syscall+0x40>
    80002b8a:	00369713          	slli	a4,a3,0x3
    80002b8e:	00006797          	auipc	a5,0x6
    80002b92:	c1a78793          	addi	a5,a5,-998 # 800087a8 <syscalls>
    80002b96:	97ba                	add	a5,a5,a4
    80002b98:	639c                	ld	a5,0(a5)
    80002b9a:	c789                	beqz	a5,80002ba4 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002b9c:	9782                	jalr	a5
    80002b9e:	06a93823          	sd	a0,112(s2)
    80002ba2:	a829                	j	80002bbc <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80002ba4:	15848613          	addi	a2,s1,344
    80002ba8:	58cc                	lw	a1,52(s1)
    80002baa:	00005517          	auipc	a0,0x5
    80002bae:	7ee50513          	addi	a0,a0,2030 # 80008398 <etext+0x398>
    80002bb2:	959fd0ef          	jal	8000050a <printk>
    p->trapframe->a0 = -1;
    80002bb6:	6cbc                	ld	a5,88(s1)
    80002bb8:	577d                	li	a4,-1
    80002bba:	fbb8                	sd	a4,112(a5)
  }
}
    80002bbc:	60e2                	ld	ra,24(sp)
    80002bbe:	6442                	ld	s0,16(sp)
    80002bc0:	64a2                	ld	s1,8(sp)
    80002bc2:	6902                	ld	s2,0(sp)
    80002bc4:	6105                	addi	sp,sp,32
    80002bc6:	8082                	ret

0000000080002bc8 <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002bc8:	1101                	addi	sp,sp,-32
    80002bca:	ec06                	sd	ra,24(sp)
    80002bcc:	e822                	sd	s0,16(sp)
    80002bce:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002bd0:	fec40593          	addi	a1,s0,-20
    80002bd4:	4501                	li	a0,0
    80002bd6:	f2fff0ef          	jal	80002b04 <argint>
  kexit(n);
    80002bda:	fec42503          	lw	a0,-20(s0)
    80002bde:	d00ff0ef          	jal	800020de <kexit>
  return 0; // not reached
}
    80002be2:	4501                	li	a0,0
    80002be4:	60e2                	ld	ra,24(sp)
    80002be6:	6442                	ld	s0,16(sp)
    80002be8:	6105                	addi	sp,sp,32
    80002bea:	8082                	ret

0000000080002bec <sys_getpid>:

uint64
sys_getpid(void)
{
    80002bec:	1141                	addi	sp,sp,-16
    80002bee:	e406                	sd	ra,8(sp)
    80002bf0:	e022                	sd	s0,0(sp)
    80002bf2:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002bf4:	d59fe0ef          	jal	8000194c <myproc>
}
    80002bf8:	5948                	lw	a0,52(a0)
    80002bfa:	60a2                	ld	ra,8(sp)
    80002bfc:	6402                	ld	s0,0(sp)
    80002bfe:	0141                	addi	sp,sp,16
    80002c00:	8082                	ret

0000000080002c02 <sys_fork>:

uint64
sys_fork(void)
{
    80002c02:	1141                	addi	sp,sp,-16
    80002c04:	e406                	sd	ra,8(sp)
    80002c06:	e022                	sd	s0,0(sp)
    80002c08:	0800                	addi	s0,sp,16
  return kfork();
    80002c0a:	8d0ff0ef          	jal	80001cda <kfork>
}
    80002c0e:	60a2                	ld	ra,8(sp)
    80002c10:	6402                	ld	s0,0(sp)
    80002c12:	0141                	addi	sp,sp,16
    80002c14:	8082                	ret

0000000080002c16 <sys_wait>:

uint64
sys_wait(void)
{
    80002c16:	1101                	addi	sp,sp,-32
    80002c18:	ec06                	sd	ra,24(sp)
    80002c1a:	e822                	sd	s0,16(sp)
    80002c1c:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002c1e:	fe840593          	addi	a1,s0,-24
    80002c22:	4501                	li	a0,0
    80002c24:	efdff0ef          	jal	80002b20 <argaddr>
  return kwait(p);
    80002c28:	fe843503          	ld	a0,-24(s0)
    80002c2c:	e2eff0ef          	jal	8000225a <kwait>
}
    80002c30:	60e2                	ld	ra,24(sp)
    80002c32:	6442                	ld	s0,16(sp)
    80002c34:	6105                	addi	sp,sp,32
    80002c36:	8082                	ret

0000000080002c38 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002c38:	7179                	addi	sp,sp,-48
    80002c3a:	f406                	sd	ra,40(sp)
    80002c3c:	f022                	sd	s0,32(sp)
    80002c3e:	ec26                	sd	s1,24(sp)
    80002c40:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002c42:	fd840593          	addi	a1,s0,-40
    80002c46:	4501                	li	a0,0
    80002c48:	ebdff0ef          	jal	80002b04 <argint>
  argint(1, &t);
    80002c4c:	fdc40593          	addi	a1,s0,-36
    80002c50:	4505                	li	a0,1
    80002c52:	eb3ff0ef          	jal	80002b04 <argint>
  addr = myproc()->sz;
    80002c56:	cf7fe0ef          	jal	8000194c <myproc>
    80002c5a:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002c5c:	fdc42703          	lw	a4,-36(s0)
    80002c60:	4785                	li	a5,1
    80002c62:	02f70763          	beq	a4,a5,80002c90 <sys_sbrk+0x58>
    80002c66:	fd842783          	lw	a5,-40(s0)
    80002c6a:	0207c363          	bltz	a5,80002c90 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002c6e:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80002c70:	02000737          	lui	a4,0x2000
    80002c74:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002c76:	0736                	slli	a4,a4,0xd
    80002c78:	02f76a63          	bltu	a4,a5,80002cac <sys_sbrk+0x74>
    80002c7c:	0297e863          	bltu	a5,s1,80002cac <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002c80:	ccdfe0ef          	jal	8000194c <myproc>
    80002c84:	fd842703          	lw	a4,-40(s0)
    80002c88:	653c                	ld	a5,72(a0)
    80002c8a:	97ba                	add	a5,a5,a4
    80002c8c:	e53c                	sd	a5,72(a0)
    80002c8e:	a039                	j	80002c9c <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80002c90:	fd842503          	lw	a0,-40(s0)
    80002c94:	fe5fe0ef          	jal	80001c78 <growproc>
    80002c98:	00054863          	bltz	a0,80002ca8 <sys_sbrk+0x70>
  }
  return addr;
}
    80002c9c:	8526                	mv	a0,s1
    80002c9e:	70a2                	ld	ra,40(sp)
    80002ca0:	7402                	ld	s0,32(sp)
    80002ca2:	64e2                	ld	s1,24(sp)
    80002ca4:	6145                	addi	sp,sp,48
    80002ca6:	8082                	ret
      return -1;
    80002ca8:	54fd                	li	s1,-1
    80002caa:	bfcd                	j	80002c9c <sys_sbrk+0x64>
      return -1;
    80002cac:	54fd                	li	s1,-1
    80002cae:	b7fd                	j	80002c9c <sys_sbrk+0x64>

0000000080002cb0 <sys_pause>:

uint64
sys_pause(void)
{
    80002cb0:	7139                	addi	sp,sp,-64
    80002cb2:	fc06                	sd	ra,56(sp)
    80002cb4:	f822                	sd	s0,48(sp)
    80002cb6:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002cb8:	fcc40593          	addi	a1,s0,-52
    80002cbc:	4501                	li	a0,0
    80002cbe:	e47ff0ef          	jal	80002b04 <argint>
  if (n < 0)
    80002cc2:	fcc42783          	lw	a5,-52(s0)
    80002cc6:	0807c063          	bltz	a5,80002d46 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002cca:	00018517          	auipc	a0,0x18
    80002cce:	97e50513          	addi	a0,a0,-1666 # 8001a648 <tickslock>
    80002cd2:	f57fd0ef          	jal	80000c28 <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80002cd6:	fcc42783          	lw	a5,-52(s0)
    80002cda:	cbb9                	beqz	a5,80002d30 <sys_pause+0x80>
    80002cdc:	f426                	sd	s1,40(sp)
    80002cde:	f04a                	sd	s2,32(sp)
    80002ce0:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002ce2:	00009997          	auipc	s3,0x9
    80002ce6:	a369a983          	lw	s3,-1482(s3) # 8000b718 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002cea:	00009917          	auipc	s2,0x9
    80002cee:	a2e90913          	addi	s2,s2,-1490 # 8000b718 <ticks>
    release(&tickslock);
    80002cf2:	00018497          	auipc	s1,0x18
    80002cf6:	95648493          	addi	s1,s1,-1706 # 8001a648 <tickslock>
    if (killed(myproc())) {
    80002cfa:	c53fe0ef          	jal	8000194c <myproc>
    80002cfe:	d32ff0ef          	jal	80002230 <killed>
    80002d02:	e529                	bnez	a0,80002d4c <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002d04:	854a                	mv	a0,s2
    80002d06:	ab0ff0ef          	jal	80001fb6 <sleep_prepare>
    release(&tickslock);
    80002d0a:	8526                	mv	a0,s1
    80002d0c:	fa5fd0ef          	jal	80000cb0 <release>
    sleep();
    80002d10:	ae2ff0ef          	jal	80001ff2 <sleep>
    acquire(&tickslock);
    80002d14:	8526                	mv	a0,s1
    80002d16:	f13fd0ef          	jal	80000c28 <acquire>
  while (ticks - ticks0 < n) {
    80002d1a:	00092783          	lw	a5,0(s2)
    80002d1e:	413787bb          	subw	a5,a5,s3
    80002d22:	fcc42703          	lw	a4,-52(s0)
    80002d26:	fce7eae3          	bltu	a5,a4,80002cfa <sys_pause+0x4a>
    80002d2a:	74a2                	ld	s1,40(sp)
    80002d2c:	7902                	ld	s2,32(sp)
    80002d2e:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002d30:	00018517          	auipc	a0,0x18
    80002d34:	91850513          	addi	a0,a0,-1768 # 8001a648 <tickslock>
    80002d38:	f79fd0ef          	jal	80000cb0 <release>
  return 0;
    80002d3c:	4501                	li	a0,0
}
    80002d3e:	70e2                	ld	ra,56(sp)
    80002d40:	7442                	ld	s0,48(sp)
    80002d42:	6121                	addi	sp,sp,64
    80002d44:	8082                	ret
    n = 0;
    80002d46:	fc042623          	sw	zero,-52(s0)
    80002d4a:	b741                	j	80002cca <sys_pause+0x1a>
      release(&tickslock);
    80002d4c:	00018517          	auipc	a0,0x18
    80002d50:	8fc50513          	addi	a0,a0,-1796 # 8001a648 <tickslock>
    80002d54:	f5dfd0ef          	jal	80000cb0 <release>
      return -1;
    80002d58:	557d                	li	a0,-1
    80002d5a:	74a2                	ld	s1,40(sp)
    80002d5c:	7902                	ld	s2,32(sp)
    80002d5e:	69e2                	ld	s3,24(sp)
    80002d60:	bff9                	j	80002d3e <sys_pause+0x8e>

0000000080002d62 <sys_kill>:

uint64
sys_kill(void)
{
    80002d62:	1101                	addi	sp,sp,-32
    80002d64:	ec06                	sd	ra,24(sp)
    80002d66:	e822                	sd	s0,16(sp)
    80002d68:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002d6a:	fec40593          	addi	a1,s0,-20
    80002d6e:	4501                	li	a0,0
    80002d70:	d95ff0ef          	jal	80002b04 <argint>
  return kkill(pid);
    80002d74:	fec42503          	lw	a0,-20(s0)
    80002d78:	c12ff0ef          	jal	8000218a <kkill>
}
    80002d7c:	60e2                	ld	ra,24(sp)
    80002d7e:	6442                	ld	s0,16(sp)
    80002d80:	6105                	addi	sp,sp,32
    80002d82:	8082                	ret

0000000080002d84 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002d84:	1101                	addi	sp,sp,-32
    80002d86:	ec06                	sd	ra,24(sp)
    80002d88:	e822                	sd	s0,16(sp)
    80002d8a:	e426                	sd	s1,8(sp)
    80002d8c:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002d8e:	00018517          	auipc	a0,0x18
    80002d92:	8ba50513          	addi	a0,a0,-1862 # 8001a648 <tickslock>
    80002d96:	e93fd0ef          	jal	80000c28 <acquire>
  xticks = ticks;
    80002d9a:	00009797          	auipc	a5,0x9
    80002d9e:	97e7a783          	lw	a5,-1666(a5) # 8000b718 <ticks>
    80002da2:	84be                	mv	s1,a5
  release(&tickslock);
    80002da4:	00018517          	auipc	a0,0x18
    80002da8:	8a450513          	addi	a0,a0,-1884 # 8001a648 <tickslock>
    80002dac:	f05fd0ef          	jal	80000cb0 <release>
  return xticks;
}
    80002db0:	02049513          	slli	a0,s1,0x20
    80002db4:	9101                	srli	a0,a0,0x20
    80002db6:	60e2                	ld	ra,24(sp)
    80002db8:	6442                	ld	s0,16(sp)
    80002dba:	64a2                	ld	s1,8(sp)
    80002dbc:	6105                	addi	sp,sp,32
    80002dbe:	8082                	ret

0000000080002dc0 <sys_pause_proc>:

/* MODULE 1: Process Pause/Resume */
uint64
sys_pause_proc(void)
{
    80002dc0:	1101                	addi	sp,sp,-32
    80002dc2:	ec06                	sd	ra,24(sp)
    80002dc4:	e822                	sd	s0,16(sp)
    80002dc6:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002dc8:	fec40593          	addi	a1,s0,-20
    80002dcc:	4501                	li	a0,0
    80002dce:	d37ff0ef          	jal	80002b04 <argint>
  return kpause_proc(pid);
    80002dd2:	fec42503          	lw	a0,-20(s0)
    80002dd6:	ecaff0ef          	jal	800024a0 <kpause_proc>
}
    80002dda:	60e2                	ld	ra,24(sp)
    80002ddc:	6442                	ld	s0,16(sp)
    80002dde:	6105                	addi	sp,sp,32
    80002de0:	8082                	ret

0000000080002de2 <sys_resume_proc>:

uint64
sys_resume_proc(void)
{
    80002de2:	1101                	addi	sp,sp,-32
    80002de4:	ec06                	sd	ra,24(sp)
    80002de6:	e822                	sd	s0,16(sp)
    80002de8:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002dea:	fec40593          	addi	a1,s0,-20
    80002dee:	4501                	li	a0,0
    80002df0:	d15ff0ef          	jal	80002b04 <argint>
  return kresume_proc(pid);
    80002df4:	fec42503          	lw	a0,-20(s0)
    80002df8:	815ff0ef          	jal	8000260c <kresume_proc>
}
    80002dfc:	60e2                	ld	ra,24(sp)
    80002dfe:	6442                	ld	s0,16(sp)
    80002e00:	6105                	addi	sp,sp,32
    80002e02:	8082                	ret

0000000080002e04 <sys_shmget>:

/* MODULE 2: Shared Memory */
uint64
sys_shmget(void)
{
    80002e04:	1101                	addi	sp,sp,-32
    80002e06:	ec06                	sd	ra,24(sp)
    80002e08:	e822                	sd	s0,16(sp)
    80002e0a:	1000                	addi	s0,sp,32
  int key, size;
  argint(0, &key);
    80002e0c:	fec40593          	addi	a1,s0,-20
    80002e10:	4501                	li	a0,0
    80002e12:	cf3ff0ef          	jal	80002b04 <argint>
  argint(1, &size);
    80002e16:	fe840593          	addi	a1,s0,-24
    80002e1a:	4505                	li	a0,1
    80002e1c:	ce9ff0ef          	jal	80002b04 <argint>
  return kshmget(key, size);
    80002e20:	fe842583          	lw	a1,-24(s0)
    80002e24:	fec42503          	lw	a0,-20(s0)
    80002e28:	2ce030ef          	jal	800060f6 <kshmget>
}
    80002e2c:	60e2                	ld	ra,24(sp)
    80002e2e:	6442                	ld	s0,16(sp)
    80002e30:	6105                	addi	sp,sp,32
    80002e32:	8082                	ret

0000000080002e34 <sys_shmat>:

uint64
sys_shmat(void)
{
    80002e34:	1101                	addi	sp,sp,-32
    80002e36:	ec06                	sd	ra,24(sp)
    80002e38:	e822                	sd	s0,16(sp)
    80002e3a:	1000                	addi	s0,sp,32
  int shmid;
  argint(0, &shmid);
    80002e3c:	fec40593          	addi	a1,s0,-20
    80002e40:	4501                	li	a0,0
    80002e42:	cc3ff0ef          	jal	80002b04 <argint>
  return kshmat(shmid);
    80002e46:	fec42503          	lw	a0,-20(s0)
    80002e4a:	3d6030ef          	jal	80006220 <kshmat>
}
    80002e4e:	60e2                	ld	ra,24(sp)
    80002e50:	6442                	ld	s0,16(sp)
    80002e52:	6105                	addi	sp,sp,32
    80002e54:	8082                	ret

0000000080002e56 <sys_shmdt>:

uint64
sys_shmdt(void)
{
    80002e56:	1101                	addi	sp,sp,-32
    80002e58:	ec06                	sd	ra,24(sp)
    80002e5a:	e822                	sd	s0,16(sp)
    80002e5c:	1000                	addi	s0,sp,32
  uint64 addr;
  argaddr(0, &addr);
    80002e5e:	fe840593          	addi	a1,s0,-24
    80002e62:	4501                	li	a0,0
    80002e64:	cbdff0ef          	jal	80002b20 <argaddr>
  return kshmdt(addr);
    80002e68:	fe843503          	ld	a0,-24(s0)
    80002e6c:	4f0030ef          	jal	8000635c <kshmdt>
}
    80002e70:	60e2                	ld	ra,24(sp)
    80002e72:	6442                	ld	s0,16(sp)
    80002e74:	6105                	addi	sp,sp,32
    80002e76:	8082                	ret

0000000080002e78 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002e78:	7179                	addi	sp,sp,-48
    80002e7a:	f406                	sd	ra,40(sp)
    80002e7c:	f022                	sd	s0,32(sp)
    80002e7e:	ec26                	sd	s1,24(sp)
    80002e80:	e84a                	sd	s2,16(sp)
    80002e82:	e44e                	sd	s3,8(sp)
    80002e84:	e052                	sd	s4,0(sp)
    80002e86:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002e88:	00005597          	auipc	a1,0x5
    80002e8c:	53058593          	addi	a1,a1,1328 # 800083b8 <etext+0x3b8>
    80002e90:	00017517          	auipc	a0,0x17
    80002e94:	7d050513          	addi	a0,a0,2000 # 8001a660 <bcache>
    80002e98:	d11fd0ef          	jal	80000ba8 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002e9c:	0001f797          	auipc	a5,0x1f
    80002ea0:	7c478793          	addi	a5,a5,1988 # 80022660 <bcache+0x8000>
    80002ea4:	00020717          	auipc	a4,0x20
    80002ea8:	a2470713          	addi	a4,a4,-1500 # 800228c8 <bcache+0x8268>
    80002eac:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002eb0:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002eb4:	00017497          	auipc	s1,0x17
    80002eb8:	7c448493          	addi	s1,s1,1988 # 8001a678 <bcache+0x18>
    b->next = bcache.head.next;
    80002ebc:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002ebe:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002ec0:	00005a17          	auipc	s4,0x5
    80002ec4:	500a0a13          	addi	s4,s4,1280 # 800083c0 <etext+0x3c0>
    b->next = bcache.head.next;
    80002ec8:	2b893783          	ld	a5,696(s2)
    80002ecc:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002ece:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002ed2:	85d2                	mv	a1,s4
    80002ed4:	01048513          	addi	a0,s1,16
    80002ed8:	41c010ef          	jal	800042f4 <initsleeplock>
    bcache.head.next->prev = b;
    80002edc:	2b893783          	ld	a5,696(s2)
    80002ee0:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002ee2:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002ee6:	45848493          	addi	s1,s1,1112
    80002eea:	fd349fe3          	bne	s1,s3,80002ec8 <binit+0x50>
  }
}
    80002eee:	70a2                	ld	ra,40(sp)
    80002ef0:	7402                	ld	s0,32(sp)
    80002ef2:	64e2                	ld	s1,24(sp)
    80002ef4:	6942                	ld	s2,16(sp)
    80002ef6:	69a2                	ld	s3,8(sp)
    80002ef8:	6a02                	ld	s4,0(sp)
    80002efa:	6145                	addi	sp,sp,48
    80002efc:	8082                	ret

0000000080002efe <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002efe:	7179                	addi	sp,sp,-48
    80002f00:	f406                	sd	ra,40(sp)
    80002f02:	f022                	sd	s0,32(sp)
    80002f04:	ec26                	sd	s1,24(sp)
    80002f06:	e84a                	sd	s2,16(sp)
    80002f08:	e44e                	sd	s3,8(sp)
    80002f0a:	1800                	addi	s0,sp,48
    80002f0c:	892a                	mv	s2,a0
    80002f0e:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002f10:	00017517          	auipc	a0,0x17
    80002f14:	75050513          	addi	a0,a0,1872 # 8001a660 <bcache>
    80002f18:	d11fd0ef          	jal	80000c28 <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002f1c:	00020497          	auipc	s1,0x20
    80002f20:	9fc4b483          	ld	s1,-1540(s1) # 80022918 <bcache+0x82b8>
    80002f24:	00020797          	auipc	a5,0x20
    80002f28:	9a478793          	addi	a5,a5,-1628 # 800228c8 <bcache+0x8268>
    80002f2c:	02f48b63          	beq	s1,a5,80002f62 <bread+0x64>
    80002f30:	873e                	mv	a4,a5
    80002f32:	a021                	j	80002f3a <bread+0x3c>
    80002f34:	68a4                	ld	s1,80(s1)
    80002f36:	02e48663          	beq	s1,a4,80002f62 <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80002f3a:	449c                	lw	a5,8(s1)
    80002f3c:	ff279ce3          	bne	a5,s2,80002f34 <bread+0x36>
    80002f40:	44dc                	lw	a5,12(s1)
    80002f42:	ff3799e3          	bne	a5,s3,80002f34 <bread+0x36>
      b->refcnt++;
    80002f46:	40bc                	lw	a5,64(s1)
    80002f48:	2785                	addiw	a5,a5,1
    80002f4a:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002f4c:	00017517          	auipc	a0,0x17
    80002f50:	71450513          	addi	a0,a0,1812 # 8001a660 <bcache>
    80002f54:	d5dfd0ef          	jal	80000cb0 <release>
      acquiresleep(&b->lock);
    80002f58:	01048513          	addi	a0,s1,16
    80002f5c:	3ce010ef          	jal	8000432a <acquiresleep>
      return b;
    80002f60:	a889                	j	80002fb2 <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002f62:	00020497          	auipc	s1,0x20
    80002f66:	9ae4b483          	ld	s1,-1618(s1) # 80022910 <bcache+0x82b0>
    80002f6a:	00020797          	auipc	a5,0x20
    80002f6e:	95e78793          	addi	a5,a5,-1698 # 800228c8 <bcache+0x8268>
    80002f72:	00f48863          	beq	s1,a5,80002f82 <bread+0x84>
    80002f76:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80002f78:	40bc                	lw	a5,64(s1)
    80002f7a:	cb91                	beqz	a5,80002f8e <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002f7c:	64a4                	ld	s1,72(s1)
    80002f7e:	fee49de3          	bne	s1,a4,80002f78 <bread+0x7a>
  panic("bget: no buffers");
    80002f82:	00005517          	auipc	a0,0x5
    80002f86:	44650513          	addi	a0,a0,1094 # 800083c8 <etext+0x3c8>
    80002f8a:	8abfd0ef          	jal	80000834 <panic>
      b->dev = dev;
    80002f8e:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002f92:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002f96:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002f9a:	4785                	li	a5,1
    80002f9c:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002f9e:	00017517          	auipc	a0,0x17
    80002fa2:	6c250513          	addi	a0,a0,1730 # 8001a660 <bcache>
    80002fa6:	d0bfd0ef          	jal	80000cb0 <release>
      acquiresleep(&b->lock);
    80002faa:	01048513          	addi	a0,s1,16
    80002fae:	37c010ef          	jal	8000432a <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80002fb2:	409c                	lw	a5,0(s1)
    80002fb4:	cb89                	beqz	a5,80002fc6 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002fb6:	8526                	mv	a0,s1
    80002fb8:	70a2                	ld	ra,40(sp)
    80002fba:	7402                	ld	s0,32(sp)
    80002fbc:	64e2                	ld	s1,24(sp)
    80002fbe:	6942                	ld	s2,16(sp)
    80002fc0:	69a2                	ld	s3,8(sp)
    80002fc2:	6145                	addi	sp,sp,48
    80002fc4:	8082                	ret
    virtio_disk_rw(b, 0);
    80002fc6:	4581                	li	a1,0
    80002fc8:	8526                	mv	a0,s1
    80002fca:	5fd020ef          	jal	80005dc6 <virtio_disk_rw>
    b->valid = 1;
    80002fce:	4785                	li	a5,1
    80002fd0:	c09c                	sw	a5,0(s1)
  return b;
    80002fd2:	b7d5                	j	80002fb6 <bread+0xb8>

0000000080002fd4 <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    80002fd4:	1101                	addi	sp,sp,-32
    80002fd6:	ec06                	sd	ra,24(sp)
    80002fd8:	e822                	sd	s0,16(sp)
    80002fda:	e426                	sd	s1,8(sp)
    80002fdc:	1000                	addi	s0,sp,32
    80002fde:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002fe0:	0541                	addi	a0,a0,16
    80002fe2:	3d4010ef          	jal	800043b6 <holdingsleep>
    80002fe6:	c911                	beqz	a0,80002ffa <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002fe8:	4585                	li	a1,1
    80002fea:	8526                	mv	a0,s1
    80002fec:	5db020ef          	jal	80005dc6 <virtio_disk_rw>
}
    80002ff0:	60e2                	ld	ra,24(sp)
    80002ff2:	6442                	ld	s0,16(sp)
    80002ff4:	64a2                	ld	s1,8(sp)
    80002ff6:	6105                	addi	sp,sp,32
    80002ff8:	8082                	ret
    panic("bwrite");
    80002ffa:	00005517          	auipc	a0,0x5
    80002ffe:	3e650513          	addi	a0,a0,998 # 800083e0 <etext+0x3e0>
    80003002:	833fd0ef          	jal	80000834 <panic>

0000000080003006 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80003006:	1101                	addi	sp,sp,-32
    80003008:	ec06                	sd	ra,24(sp)
    8000300a:	e822                	sd	s0,16(sp)
    8000300c:	e426                	sd	s1,8(sp)
    8000300e:	e04a                	sd	s2,0(sp)
    80003010:	1000                	addi	s0,sp,32
    80003012:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80003014:	01050913          	addi	s2,a0,16
    80003018:	854a                	mv	a0,s2
    8000301a:	39c010ef          	jal	800043b6 <holdingsleep>
    8000301e:	c125                	beqz	a0,8000307e <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80003020:	854a                	mv	a0,s2
    80003022:	35c010ef          	jal	8000437e <releasesleep>

  acquire(&bcache.lock);
    80003026:	00017517          	auipc	a0,0x17
    8000302a:	63a50513          	addi	a0,a0,1594 # 8001a660 <bcache>
    8000302e:	bfbfd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    80003032:	40bc                	lw	a5,64(s1)
    80003034:	37fd                	addiw	a5,a5,-1
    80003036:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80003038:	e79d                	bnez	a5,80003066 <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    8000303a:	68b8                	ld	a4,80(s1)
    8000303c:	64bc                	ld	a5,72(s1)
    8000303e:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80003040:	68b8                	ld	a4,80(s1)
    80003042:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80003044:	0001f797          	auipc	a5,0x1f
    80003048:	61c78793          	addi	a5,a5,1564 # 80022660 <bcache+0x8000>
    8000304c:	2b87b703          	ld	a4,696(a5)
    80003050:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80003052:	00020717          	auipc	a4,0x20
    80003056:	87670713          	addi	a4,a4,-1930 # 800228c8 <bcache+0x8268>
    8000305a:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    8000305c:	2b87b703          	ld	a4,696(a5)
    80003060:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80003062:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    80003066:	00017517          	auipc	a0,0x17
    8000306a:	5fa50513          	addi	a0,a0,1530 # 8001a660 <bcache>
    8000306e:	c43fd0ef          	jal	80000cb0 <release>
}
    80003072:	60e2                	ld	ra,24(sp)
    80003074:	6442                	ld	s0,16(sp)
    80003076:	64a2                	ld	s1,8(sp)
    80003078:	6902                	ld	s2,0(sp)
    8000307a:	6105                	addi	sp,sp,32
    8000307c:	8082                	ret
    panic("brelse");
    8000307e:	00005517          	auipc	a0,0x5
    80003082:	36a50513          	addi	a0,a0,874 # 800083e8 <etext+0x3e8>
    80003086:	faefd0ef          	jal	80000834 <panic>

000000008000308a <bpin>:

void
bpin(struct buf *b)
{
    8000308a:	1101                	addi	sp,sp,-32
    8000308c:	ec06                	sd	ra,24(sp)
    8000308e:	e822                	sd	s0,16(sp)
    80003090:	e426                	sd	s1,8(sp)
    80003092:	1000                	addi	s0,sp,32
    80003094:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003096:	00017517          	auipc	a0,0x17
    8000309a:	5ca50513          	addi	a0,a0,1482 # 8001a660 <bcache>
    8000309e:	b8bfd0ef          	jal	80000c28 <acquire>
  b->refcnt++;
    800030a2:	40bc                	lw	a5,64(s1)
    800030a4:	2785                	addiw	a5,a5,1
    800030a6:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800030a8:	00017517          	auipc	a0,0x17
    800030ac:	5b850513          	addi	a0,a0,1464 # 8001a660 <bcache>
    800030b0:	c01fd0ef          	jal	80000cb0 <release>
}
    800030b4:	60e2                	ld	ra,24(sp)
    800030b6:	6442                	ld	s0,16(sp)
    800030b8:	64a2                	ld	s1,8(sp)
    800030ba:	6105                	addi	sp,sp,32
    800030bc:	8082                	ret

00000000800030be <bunpin>:

void
bunpin(struct buf *b)
{
    800030be:	1101                	addi	sp,sp,-32
    800030c0:	ec06                	sd	ra,24(sp)
    800030c2:	e822                	sd	s0,16(sp)
    800030c4:	e426                	sd	s1,8(sp)
    800030c6:	1000                	addi	s0,sp,32
    800030c8:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800030ca:	00017517          	auipc	a0,0x17
    800030ce:	59650513          	addi	a0,a0,1430 # 8001a660 <bcache>
    800030d2:	b57fd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    800030d6:	40bc                	lw	a5,64(s1)
    800030d8:	37fd                	addiw	a5,a5,-1
    800030da:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800030dc:	00017517          	auipc	a0,0x17
    800030e0:	58450513          	addi	a0,a0,1412 # 8001a660 <bcache>
    800030e4:	bcdfd0ef          	jal	80000cb0 <release>
}
    800030e8:	60e2                	ld	ra,24(sp)
    800030ea:	6442                	ld	s0,16(sp)
    800030ec:	64a2                	ld	s1,8(sp)
    800030ee:	6105                	addi	sp,sp,32
    800030f0:	8082                	ret

00000000800030f2 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    800030f2:	1101                	addi	sp,sp,-32
    800030f4:	ec06                	sd	ra,24(sp)
    800030f6:	e822                	sd	s0,16(sp)
    800030f8:	e426                	sd	s1,8(sp)
    800030fa:	e04a                	sd	s2,0(sp)
    800030fc:	1000                	addi	s0,sp,32
    800030fe:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003100:	00d5d79b          	srliw	a5,a1,0xd
    80003104:	00020597          	auipc	a1,0x20
    80003108:	c385a583          	lw	a1,-968(a1) # 80022d3c <sb+0x1c>
    8000310c:	9dbd                	addw	a1,a1,a5
    8000310e:	df1ff0ef          	jal	80002efe <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80003112:	0074f713          	andi	a4,s1,7
    80003116:	4785                	li	a5,1
    80003118:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    8000311c:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    8000311e:	90d9                	srli	s1,s1,0x36
    80003120:	00950733          	add	a4,a0,s1
    80003124:	05874703          	lbu	a4,88(a4)
    80003128:	00e7f6b3          	and	a3,a5,a4
    8000312c:	c29d                	beqz	a3,80003152 <bfree+0x60>
    8000312e:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    80003130:	94aa                	add	s1,s1,a0
    80003132:	fff7c793          	not	a5,a5
    80003136:	8f7d                	and	a4,a4,a5
    80003138:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    8000313c:	080010ef          	jal	800041bc <log_write>
  brelse(bp);
    80003140:	854a                	mv	a0,s2
    80003142:	ec5ff0ef          	jal	80003006 <brelse>
}
    80003146:	60e2                	ld	ra,24(sp)
    80003148:	6442                	ld	s0,16(sp)
    8000314a:	64a2                	ld	s1,8(sp)
    8000314c:	6902                	ld	s2,0(sp)
    8000314e:	6105                	addi	sp,sp,32
    80003150:	8082                	ret
    panic("freeing free block");
    80003152:	00005517          	auipc	a0,0x5
    80003156:	29e50513          	addi	a0,a0,670 # 800083f0 <etext+0x3f0>
    8000315a:	edafd0ef          	jal	80000834 <panic>

000000008000315e <balloc>:
{
    8000315e:	715d                	addi	sp,sp,-80
    80003160:	e486                	sd	ra,72(sp)
    80003162:	e0a2                	sd	s0,64(sp)
    80003164:	fc26                	sd	s1,56(sp)
    80003166:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    80003168:	00020797          	auipc	a5,0x20
    8000316c:	bbc7a783          	lw	a5,-1092(a5) # 80022d24 <sb+0x4>
    80003170:	0e078263          	beqz	a5,80003254 <balloc+0xf6>
    80003174:	f84a                	sd	s2,48(sp)
    80003176:	f44e                	sd	s3,40(sp)
    80003178:	f052                	sd	s4,32(sp)
    8000317a:	ec56                	sd	s5,24(sp)
    8000317c:	e85a                	sd	s6,16(sp)
    8000317e:	e45e                	sd	s7,8(sp)
    80003180:	e062                	sd	s8,0(sp)
    80003182:	8baa                	mv	s7,a0
    80003184:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003186:	00020b17          	auipc	s6,0x20
    8000318a:	b9ab0b13          	addi	s6,s6,-1126 # 80022d20 <sb>
      m = 1 << (bi % 8);
    8000318e:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003190:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    80003192:	6c09                	lui	s8,0x2
    80003194:	a09d                	j	800031fa <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    80003196:	97ca                	add	a5,a5,s2
    80003198:	8e55                	or	a2,a2,a3
    8000319a:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    8000319e:	854a                	mv	a0,s2
    800031a0:	01c010ef          	jal	800041bc <log_write>
        brelse(bp);
    800031a4:	854a                	mv	a0,s2
    800031a6:	e61ff0ef          	jal	80003006 <brelse>
  bp = bread(dev, bno);
    800031aa:	85a6                	mv	a1,s1
    800031ac:	855e                	mv	a0,s7
    800031ae:	d51ff0ef          	jal	80002efe <bread>
    800031b2:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800031b4:	40000613          	li	a2,1024
    800031b8:	4581                	li	a1,0
    800031ba:	05850513          	addi	a0,a0,88
    800031be:	b2bfd0ef          	jal	80000ce8 <memset>
  log_write(bp);
    800031c2:	854a                	mv	a0,s2
    800031c4:	7f9000ef          	jal	800041bc <log_write>
  brelse(bp);
    800031c8:	854a                	mv	a0,s2
    800031ca:	e3dff0ef          	jal	80003006 <brelse>
}
    800031ce:	7942                	ld	s2,48(sp)
    800031d0:	79a2                	ld	s3,40(sp)
    800031d2:	7a02                	ld	s4,32(sp)
    800031d4:	6ae2                	ld	s5,24(sp)
    800031d6:	6b42                	ld	s6,16(sp)
    800031d8:	6ba2                	ld	s7,8(sp)
    800031da:	6c02                	ld	s8,0(sp)
}
    800031dc:	8526                	mv	a0,s1
    800031de:	60a6                	ld	ra,72(sp)
    800031e0:	6406                	ld	s0,64(sp)
    800031e2:	74e2                	ld	s1,56(sp)
    800031e4:	6161                	addi	sp,sp,80
    800031e6:	8082                	ret
    brelse(bp);
    800031e8:	854a                	mv	a0,s2
    800031ea:	e1dff0ef          	jal	80003006 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    800031ee:	015c0abb          	addw	s5,s8,s5
    800031f2:	004b2783          	lw	a5,4(s6)
    800031f6:	04faf863          	bgeu	s5,a5,80003246 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    800031fa:	40dad59b          	sraiw	a1,s5,0xd
    800031fe:	01cb2783          	lw	a5,28(s6)
    80003202:	9dbd                	addw	a1,a1,a5
    80003204:	855e                	mv	a0,s7
    80003206:	cf9ff0ef          	jal	80002efe <bread>
    8000320a:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    8000320c:	004b2503          	lw	a0,4(s6)
    80003210:	84d6                	mv	s1,s5
    80003212:	4701                	li	a4,0
    80003214:	fca4fae3          	bgeu	s1,a0,800031e8 <balloc+0x8a>
      m = 1 << (bi % 8);
    80003218:	00777693          	andi	a3,a4,7
    8000321c:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    80003220:	41f7579b          	sraiw	a5,a4,0x1f
    80003224:	01d7d79b          	srliw	a5,a5,0x1d
    80003228:	9fb9                	addw	a5,a5,a4
    8000322a:	4037d79b          	sraiw	a5,a5,0x3
    8000322e:	00f90633          	add	a2,s2,a5
    80003232:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    80003236:	00c6f5b3          	and	a1,a3,a2
    8000323a:	ddb1                	beqz	a1,80003196 <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    8000323c:	2705                	addiw	a4,a4,1
    8000323e:	2485                	addiw	s1,s1,1
    80003240:	fd471ae3          	bne	a4,s4,80003214 <balloc+0xb6>
    80003244:	b755                	j	800031e8 <balloc+0x8a>
    80003246:	7942                	ld	s2,48(sp)
    80003248:	79a2                	ld	s3,40(sp)
    8000324a:	7a02                	ld	s4,32(sp)
    8000324c:	6ae2                	ld	s5,24(sp)
    8000324e:	6b42                	ld	s6,16(sp)
    80003250:	6ba2                	ld	s7,8(sp)
    80003252:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    80003254:	00005517          	auipc	a0,0x5
    80003258:	1b450513          	addi	a0,a0,436 # 80008408 <etext+0x408>
    8000325c:	aaefd0ef          	jal	8000050a <printk>
  return 0;
    80003260:	4481                	li	s1,0
    80003262:	bfad                	j	800031dc <balloc+0x7e>

0000000080003264 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80003264:	7179                	addi	sp,sp,-48
    80003266:	f406                	sd	ra,40(sp)
    80003268:	f022                	sd	s0,32(sp)
    8000326a:	ec26                	sd	s1,24(sp)
    8000326c:	e84a                	sd	s2,16(sp)
    8000326e:	e44e                	sd	s3,8(sp)
    80003270:	1800                	addi	s0,sp,48
    80003272:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    80003274:	47ad                	li	a5,11
    80003276:	02b7e363          	bltu	a5,a1,8000329c <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    8000327a:	02059793          	slli	a5,a1,0x20
    8000327e:	01e7d593          	srli	a1,a5,0x1e
    80003282:	00b509b3          	add	s3,a0,a1
    80003286:	0509a483          	lw	s1,80(s3)
    8000328a:	e0b5                	bnez	s1,800032ee <bmap+0x8a>
      addr = balloc(ip->dev);
    8000328c:	4108                	lw	a0,0(a0)
    8000328e:	ed1ff0ef          	jal	8000315e <balloc>
    80003292:	84aa                	mv	s1,a0
      if (addr == 0)
    80003294:	cd29                	beqz	a0,800032ee <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    80003296:	04a9a823          	sw	a0,80(s3)
    8000329a:	a891                	j	800032ee <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    8000329c:	ff45879b          	addiw	a5,a1,-12
    800032a0:	873e                	mv	a4,a5
    800032a2:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    800032a4:	0ff00793          	li	a5,255
    800032a8:	06e7e763          	bltu	a5,a4,80003316 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    800032ac:	08052483          	lw	s1,128(a0)
    800032b0:	e891                	bnez	s1,800032c4 <bmap+0x60>
      addr = balloc(ip->dev);
    800032b2:	4108                	lw	a0,0(a0)
    800032b4:	eabff0ef          	jal	8000315e <balloc>
    800032b8:	84aa                	mv	s1,a0
      if (addr == 0)
    800032ba:	c915                	beqz	a0,800032ee <bmap+0x8a>
    800032bc:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800032be:	08a92023          	sw	a0,128(s2)
    800032c2:	a011                	j	800032c6 <bmap+0x62>
    800032c4:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800032c6:	85a6                	mv	a1,s1
    800032c8:	00092503          	lw	a0,0(s2)
    800032cc:	c33ff0ef          	jal	80002efe <bread>
    800032d0:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    800032d2:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    800032d6:	02099713          	slli	a4,s3,0x20
    800032da:	01e75593          	srli	a1,a4,0x1e
    800032de:	97ae                	add	a5,a5,a1
    800032e0:	89be                	mv	s3,a5
    800032e2:	4384                	lw	s1,0(a5)
    800032e4:	cc89                	beqz	s1,800032fe <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    800032e6:	8552                	mv	a0,s4
    800032e8:	d1fff0ef          	jal	80003006 <brelse>
    return addr;
    800032ec:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    800032ee:	8526                	mv	a0,s1
    800032f0:	70a2                	ld	ra,40(sp)
    800032f2:	7402                	ld	s0,32(sp)
    800032f4:	64e2                	ld	s1,24(sp)
    800032f6:	6942                	ld	s2,16(sp)
    800032f8:	69a2                	ld	s3,8(sp)
    800032fa:	6145                	addi	sp,sp,48
    800032fc:	8082                	ret
      addr = balloc(ip->dev);
    800032fe:	00092503          	lw	a0,0(s2)
    80003302:	e5dff0ef          	jal	8000315e <balloc>
    80003306:	84aa                	mv	s1,a0
      if (addr) {
    80003308:	dd79                	beqz	a0,800032e6 <bmap+0x82>
        a[bn] = addr;
    8000330a:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    8000330e:	8552                	mv	a0,s4
    80003310:	6ad000ef          	jal	800041bc <log_write>
    80003314:	bfc9                	j	800032e6 <bmap+0x82>
    80003316:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003318:	00005517          	auipc	a0,0x5
    8000331c:	10850513          	addi	a0,a0,264 # 80008420 <etext+0x420>
    80003320:	d14fd0ef          	jal	80000834 <panic>

0000000080003324 <iget>:
{
    80003324:	7179                	addi	sp,sp,-48
    80003326:	f406                	sd	ra,40(sp)
    80003328:	f022                	sd	s0,32(sp)
    8000332a:	ec26                	sd	s1,24(sp)
    8000332c:	e84a                	sd	s2,16(sp)
    8000332e:	e44e                	sd	s3,8(sp)
    80003330:	e052                	sd	s4,0(sp)
    80003332:	1800                	addi	s0,sp,48
    80003334:	892a                	mv	s2,a0
    80003336:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003338:	00020517          	auipc	a0,0x20
    8000333c:	a0850513          	addi	a0,a0,-1528 # 80022d40 <itable>
    80003340:	8e9fd0ef          	jal	80000c28 <acquire>
  empty = 0;
    80003344:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80003346:	00020497          	auipc	s1,0x20
    8000334a:	a1248493          	addi	s1,s1,-1518 # 80022d58 <itable+0x18>
    8000334e:	00021697          	auipc	a3,0x21
    80003352:	49a68693          	addi	a3,a3,1178 # 800247e8 <log>
    80003356:	a809                	j	80003368 <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    80003358:	e781                	bnez	a5,80003360 <iget+0x3c>
    8000335a:	00099363          	bnez	s3,80003360 <iget+0x3c>
      empty = ip;
    8000335e:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80003360:	08848493          	addi	s1,s1,136
    80003364:	02d48563          	beq	s1,a3,8000338e <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80003368:	449c                	lw	a5,8(s1)
    8000336a:	fef057e3          	blez	a5,80003358 <iget+0x34>
    8000336e:	4098                	lw	a4,0(s1)
    80003370:	ff2718e3          	bne	a4,s2,80003360 <iget+0x3c>
    80003374:	40d8                	lw	a4,4(s1)
    80003376:	ff4715e3          	bne	a4,s4,80003360 <iget+0x3c>
      ip->ref++;
    8000337a:	2785                	addiw	a5,a5,1
    8000337c:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    8000337e:	00020517          	auipc	a0,0x20
    80003382:	9c250513          	addi	a0,a0,-1598 # 80022d40 <itable>
    80003386:	92bfd0ef          	jal	80000cb0 <release>
      return ip;
    8000338a:	89a6                	mv	s3,s1
    8000338c:	a015                	j	800033b0 <iget+0x8c>
  if (empty == 0)
    8000338e:	02098a63          	beqz	s3,800033c2 <iget+0x9e>
  ip->dev = dev;
    80003392:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    80003396:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    8000339a:	4785                	li	a5,1
    8000339c:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    800033a0:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    800033a4:	00020517          	auipc	a0,0x20
    800033a8:	99c50513          	addi	a0,a0,-1636 # 80022d40 <itable>
    800033ac:	905fd0ef          	jal	80000cb0 <release>
}
    800033b0:	854e                	mv	a0,s3
    800033b2:	70a2                	ld	ra,40(sp)
    800033b4:	7402                	ld	s0,32(sp)
    800033b6:	64e2                	ld	s1,24(sp)
    800033b8:	6942                	ld	s2,16(sp)
    800033ba:	69a2                	ld	s3,8(sp)
    800033bc:	6a02                	ld	s4,0(sp)
    800033be:	6145                	addi	sp,sp,48
    800033c0:	8082                	ret
    panic("iget: no inodes");
    800033c2:	00005517          	auipc	a0,0x5
    800033c6:	07650513          	addi	a0,a0,118 # 80008438 <etext+0x438>
    800033ca:	c6afd0ef          	jal	80000834 <panic>

00000000800033ce <iinit>:
{
    800033ce:	7179                	addi	sp,sp,-48
    800033d0:	f406                	sd	ra,40(sp)
    800033d2:	f022                	sd	s0,32(sp)
    800033d4:	ec26                	sd	s1,24(sp)
    800033d6:	e84a                	sd	s2,16(sp)
    800033d8:	e44e                	sd	s3,8(sp)
    800033da:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800033dc:	00005597          	auipc	a1,0x5
    800033e0:	06c58593          	addi	a1,a1,108 # 80008448 <etext+0x448>
    800033e4:	00020517          	auipc	a0,0x20
    800033e8:	95c50513          	addi	a0,a0,-1700 # 80022d40 <itable>
    800033ec:	fbcfd0ef          	jal	80000ba8 <initlock>
  for (i = 0; i < NINODE; i++) {
    800033f0:	00020497          	auipc	s1,0x20
    800033f4:	97848493          	addi	s1,s1,-1672 # 80022d68 <itable+0x28>
    800033f8:	00021997          	auipc	s3,0x21
    800033fc:	40098993          	addi	s3,s3,1024 # 800247f8 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003400:	00005917          	auipc	s2,0x5
    80003404:	05090913          	addi	s2,s2,80 # 80008450 <etext+0x450>
    80003408:	85ca                	mv	a1,s2
    8000340a:	8526                	mv	a0,s1
    8000340c:	6e9000ef          	jal	800042f4 <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    80003410:	08848493          	addi	s1,s1,136
    80003414:	ff349ae3          	bne	s1,s3,80003408 <iinit+0x3a>
}
    80003418:	70a2                	ld	ra,40(sp)
    8000341a:	7402                	ld	s0,32(sp)
    8000341c:	64e2                	ld	s1,24(sp)
    8000341e:	6942                	ld	s2,16(sp)
    80003420:	69a2                	ld	s3,8(sp)
    80003422:	6145                	addi	sp,sp,48
    80003424:	8082                	ret

0000000080003426 <ialloc>:
{
    80003426:	7139                	addi	sp,sp,-64
    80003428:	fc06                	sd	ra,56(sp)
    8000342a:	f822                	sd	s0,48(sp)
    8000342c:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    8000342e:	00020717          	auipc	a4,0x20
    80003432:	8fe72703          	lw	a4,-1794(a4) # 80022d2c <sb+0xc>
    80003436:	4785                	li	a5,1
    80003438:	06e7f063          	bgeu	a5,a4,80003498 <ialloc+0x72>
    8000343c:	f426                	sd	s1,40(sp)
    8000343e:	f04a                	sd	s2,32(sp)
    80003440:	ec4e                	sd	s3,24(sp)
    80003442:	e852                	sd	s4,16(sp)
    80003444:	e456                	sd	s5,8(sp)
    80003446:	e05a                	sd	s6,0(sp)
    80003448:	8aaa                	mv	s5,a0
    8000344a:	8b2e                	mv	s6,a1
    8000344c:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    8000344e:	00020a17          	auipc	s4,0x20
    80003452:	8d2a0a13          	addi	s4,s4,-1838 # 80022d20 <sb>
    80003456:	00495593          	srli	a1,s2,0x4
    8000345a:	018a2783          	lw	a5,24(s4)
    8000345e:	9dbd                	addw	a1,a1,a5
    80003460:	8556                	mv	a0,s5
    80003462:	a9dff0ef          	jal	80002efe <bread>
    80003466:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    80003468:	05850993          	addi	s3,a0,88
    8000346c:	00f97793          	andi	a5,s2,15
    80003470:	079a                	slli	a5,a5,0x6
    80003472:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    80003474:	00099783          	lh	a5,0(s3)
    80003478:	cb9d                	beqz	a5,800034ae <ialloc+0x88>
    brelse(bp);
    8000347a:	b8dff0ef          	jal	80003006 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    8000347e:	0905                	addi	s2,s2,1
    80003480:	00ca2703          	lw	a4,12(s4)
    80003484:	0009079b          	sext.w	a5,s2
    80003488:	fce7e7e3          	bltu	a5,a4,80003456 <ialloc+0x30>
    8000348c:	74a2                	ld	s1,40(sp)
    8000348e:	7902                	ld	s2,32(sp)
    80003490:	69e2                	ld	s3,24(sp)
    80003492:	6a42                	ld	s4,16(sp)
    80003494:	6aa2                	ld	s5,8(sp)
    80003496:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    80003498:	00005517          	auipc	a0,0x5
    8000349c:	fc050513          	addi	a0,a0,-64 # 80008458 <etext+0x458>
    800034a0:	86afd0ef          	jal	8000050a <printk>
  return 0;
    800034a4:	4501                	li	a0,0
}
    800034a6:	70e2                	ld	ra,56(sp)
    800034a8:	7442                	ld	s0,48(sp)
    800034aa:	6121                	addi	sp,sp,64
    800034ac:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800034ae:	04000613          	li	a2,64
    800034b2:	4581                	li	a1,0
    800034b4:	854e                	mv	a0,s3
    800034b6:	833fd0ef          	jal	80000ce8 <memset>
      dip->type = type;
    800034ba:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    800034be:	8526                	mv	a0,s1
    800034c0:	4fd000ef          	jal	800041bc <log_write>
      brelse(bp);
    800034c4:	8526                	mv	a0,s1
    800034c6:	b41ff0ef          	jal	80003006 <brelse>
      return iget(dev, inum);
    800034ca:	0009059b          	sext.w	a1,s2
    800034ce:	8556                	mv	a0,s5
    800034d0:	e55ff0ef          	jal	80003324 <iget>
    800034d4:	74a2                	ld	s1,40(sp)
    800034d6:	7902                	ld	s2,32(sp)
    800034d8:	69e2                	ld	s3,24(sp)
    800034da:	6a42                	ld	s4,16(sp)
    800034dc:	6aa2                	ld	s5,8(sp)
    800034de:	6b02                	ld	s6,0(sp)
    800034e0:	b7d9                	j	800034a6 <ialloc+0x80>

00000000800034e2 <iupdate>:
{
    800034e2:	1101                	addi	sp,sp,-32
    800034e4:	ec06                	sd	ra,24(sp)
    800034e6:	e822                	sd	s0,16(sp)
    800034e8:	e426                	sd	s1,8(sp)
    800034ea:	e04a                	sd	s2,0(sp)
    800034ec:	1000                	addi	s0,sp,32
    800034ee:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800034f0:	415c                	lw	a5,4(a0)
    800034f2:	0047d79b          	srliw	a5,a5,0x4
    800034f6:	00020597          	auipc	a1,0x20
    800034fa:	8425a583          	lw	a1,-1982(a1) # 80022d38 <sb+0x18>
    800034fe:	9dbd                	addw	a1,a1,a5
    80003500:	4108                	lw	a0,0(a0)
    80003502:	9fdff0ef          	jal	80002efe <bread>
    80003506:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003508:	05850793          	addi	a5,a0,88
    8000350c:	40d8                	lw	a4,4(s1)
    8000350e:	8b3d                	andi	a4,a4,15
    80003510:	071a                	slli	a4,a4,0x6
    80003512:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003514:	04449703          	lh	a4,68(s1)
    80003518:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    8000351c:	04649703          	lh	a4,70(s1)
    80003520:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003524:	04849703          	lh	a4,72(s1)
    80003528:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    8000352c:	04a49703          	lh	a4,74(s1)
    80003530:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003534:	44f8                	lw	a4,76(s1)
    80003536:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003538:	03400613          	li	a2,52
    8000353c:	05048593          	addi	a1,s1,80
    80003540:	00c78513          	addi	a0,a5,12
    80003544:	805fd0ef          	jal	80000d48 <memmove>
  log_write(bp);
    80003548:	854a                	mv	a0,s2
    8000354a:	473000ef          	jal	800041bc <log_write>
  brelse(bp);
    8000354e:	854a                	mv	a0,s2
    80003550:	ab7ff0ef          	jal	80003006 <brelse>
}
    80003554:	60e2                	ld	ra,24(sp)
    80003556:	6442                	ld	s0,16(sp)
    80003558:	64a2                	ld	s1,8(sp)
    8000355a:	6902                	ld	s2,0(sp)
    8000355c:	6105                	addi	sp,sp,32
    8000355e:	8082                	ret

0000000080003560 <idup>:
{
    80003560:	1101                	addi	sp,sp,-32
    80003562:	ec06                	sd	ra,24(sp)
    80003564:	e822                	sd	s0,16(sp)
    80003566:	e426                	sd	s1,8(sp)
    80003568:	1000                	addi	s0,sp,32
    8000356a:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    8000356c:	0001f517          	auipc	a0,0x1f
    80003570:	7d450513          	addi	a0,a0,2004 # 80022d40 <itable>
    80003574:	eb4fd0ef          	jal	80000c28 <acquire>
  ip->ref++;
    80003578:	449c                	lw	a5,8(s1)
    8000357a:	2785                	addiw	a5,a5,1
    8000357c:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000357e:	0001f517          	auipc	a0,0x1f
    80003582:	7c250513          	addi	a0,a0,1986 # 80022d40 <itable>
    80003586:	f2afd0ef          	jal	80000cb0 <release>
}
    8000358a:	8526                	mv	a0,s1
    8000358c:	60e2                	ld	ra,24(sp)
    8000358e:	6442                	ld	s0,16(sp)
    80003590:	64a2                	ld	s1,8(sp)
    80003592:	6105                	addi	sp,sp,32
    80003594:	8082                	ret

0000000080003596 <ilock>:
{
    80003596:	1101                	addi	sp,sp,-32
    80003598:	ec06                	sd	ra,24(sp)
    8000359a:	e822                	sd	s0,16(sp)
    8000359c:	e426                	sd	s1,8(sp)
    8000359e:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    800035a0:	cd19                	beqz	a0,800035be <ilock+0x28>
    800035a2:	84aa                	mv	s1,a0
    800035a4:	451c                	lw	a5,8(a0)
    800035a6:	00f05c63          	blez	a5,800035be <ilock+0x28>
  acquiresleep(&ip->lock);
    800035aa:	0541                	addi	a0,a0,16
    800035ac:	57f000ef          	jal	8000432a <acquiresleep>
  if (ip->valid == 0) {
    800035b0:	40bc                	lw	a5,64(s1)
    800035b2:	cf89                	beqz	a5,800035cc <ilock+0x36>
}
    800035b4:	60e2                	ld	ra,24(sp)
    800035b6:	6442                	ld	s0,16(sp)
    800035b8:	64a2                	ld	s1,8(sp)
    800035ba:	6105                	addi	sp,sp,32
    800035bc:	8082                	ret
    800035be:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800035c0:	00005517          	auipc	a0,0x5
    800035c4:	eb050513          	addi	a0,a0,-336 # 80008470 <etext+0x470>
    800035c8:	a6cfd0ef          	jal	80000834 <panic>
    800035cc:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800035ce:	40dc                	lw	a5,4(s1)
    800035d0:	0047d79b          	srliw	a5,a5,0x4
    800035d4:	0001f597          	auipc	a1,0x1f
    800035d8:	7645a583          	lw	a1,1892(a1) # 80022d38 <sb+0x18>
    800035dc:	9dbd                	addw	a1,a1,a5
    800035de:	4088                	lw	a0,0(s1)
    800035e0:	91fff0ef          	jal	80002efe <bread>
    800035e4:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    800035e6:	05850593          	addi	a1,a0,88
    800035ea:	40dc                	lw	a5,4(s1)
    800035ec:	8bbd                	andi	a5,a5,15
    800035ee:	079a                	slli	a5,a5,0x6
    800035f0:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800035f2:	00059783          	lh	a5,0(a1)
    800035f6:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800035fa:	00259783          	lh	a5,2(a1)
    800035fe:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003602:	00459783          	lh	a5,4(a1)
    80003606:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    8000360a:	00659783          	lh	a5,6(a1)
    8000360e:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003612:	459c                	lw	a5,8(a1)
    80003614:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003616:	03400613          	li	a2,52
    8000361a:	05b1                	addi	a1,a1,12
    8000361c:	05048513          	addi	a0,s1,80
    80003620:	f28fd0ef          	jal	80000d48 <memmove>
    brelse(bp);
    80003624:	854a                	mv	a0,s2
    80003626:	9e1ff0ef          	jal	80003006 <brelse>
    ip->valid = 1;
    8000362a:	4785                	li	a5,1
    8000362c:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    8000362e:	04449783          	lh	a5,68(s1)
    80003632:	c399                	beqz	a5,80003638 <ilock+0xa2>
    80003634:	6902                	ld	s2,0(sp)
    80003636:	bfbd                	j	800035b4 <ilock+0x1e>
      panic("ilock: no type");
    80003638:	00005517          	auipc	a0,0x5
    8000363c:	e4050513          	addi	a0,a0,-448 # 80008478 <etext+0x478>
    80003640:	9f4fd0ef          	jal	80000834 <panic>

0000000080003644 <iunlock>:
{
    80003644:	1101                	addi	sp,sp,-32
    80003646:	ec06                	sd	ra,24(sp)
    80003648:	e822                	sd	s0,16(sp)
    8000364a:	e426                	sd	s1,8(sp)
    8000364c:	e04a                	sd	s2,0(sp)
    8000364e:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003650:	c505                	beqz	a0,80003678 <iunlock+0x34>
    80003652:	84aa                	mv	s1,a0
    80003654:	01050913          	addi	s2,a0,16
    80003658:	854a                	mv	a0,s2
    8000365a:	55d000ef          	jal	800043b6 <holdingsleep>
    8000365e:	cd09                	beqz	a0,80003678 <iunlock+0x34>
    80003660:	449c                	lw	a5,8(s1)
    80003662:	00f05b63          	blez	a5,80003678 <iunlock+0x34>
  releasesleep(&ip->lock);
    80003666:	854a                	mv	a0,s2
    80003668:	517000ef          	jal	8000437e <releasesleep>
}
    8000366c:	60e2                	ld	ra,24(sp)
    8000366e:	6442                	ld	s0,16(sp)
    80003670:	64a2                	ld	s1,8(sp)
    80003672:	6902                	ld	s2,0(sp)
    80003674:	6105                	addi	sp,sp,32
    80003676:	8082                	ret
    panic("iunlock");
    80003678:	00005517          	auipc	a0,0x5
    8000367c:	e1050513          	addi	a0,a0,-496 # 80008488 <etext+0x488>
    80003680:	9b4fd0ef          	jal	80000834 <panic>

0000000080003684 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003684:	7179                	addi	sp,sp,-48
    80003686:	f406                	sd	ra,40(sp)
    80003688:	f022                	sd	s0,32(sp)
    8000368a:	ec26                	sd	s1,24(sp)
    8000368c:	e84a                	sd	s2,16(sp)
    8000368e:	e44e                	sd	s3,8(sp)
    80003690:	1800                	addi	s0,sp,48
    80003692:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003694:	05050493          	addi	s1,a0,80
    80003698:	08050913          	addi	s2,a0,128
    8000369c:	a021                	j	800036a4 <itrunc+0x20>
    8000369e:	0491                	addi	s1,s1,4
    800036a0:	01248b63          	beq	s1,s2,800036b6 <itrunc+0x32>
    if (ip->addrs[i]) {
    800036a4:	408c                	lw	a1,0(s1)
    800036a6:	dde5                	beqz	a1,8000369e <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800036a8:	0009a503          	lw	a0,0(s3)
    800036ac:	a47ff0ef          	jal	800030f2 <bfree>
      ip->addrs[i] = 0;
    800036b0:	0004a023          	sw	zero,0(s1)
    800036b4:	b7ed                	j	8000369e <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    800036b6:	0809a583          	lw	a1,128(s3)
    800036ba:	ed89                	bnez	a1,800036d4 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800036bc:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    800036c0:	854e                	mv	a0,s3
    800036c2:	e21ff0ef          	jal	800034e2 <iupdate>
}
    800036c6:	70a2                	ld	ra,40(sp)
    800036c8:	7402                	ld	s0,32(sp)
    800036ca:	64e2                	ld	s1,24(sp)
    800036cc:	6942                	ld	s2,16(sp)
    800036ce:	69a2                	ld	s3,8(sp)
    800036d0:	6145                	addi	sp,sp,48
    800036d2:	8082                	ret
    800036d4:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    800036d6:	0009a503          	lw	a0,0(s3)
    800036da:	825ff0ef          	jal	80002efe <bread>
    800036de:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    800036e0:	05850493          	addi	s1,a0,88
    800036e4:	45850913          	addi	s2,a0,1112
    800036e8:	a021                	j	800036f0 <itrunc+0x6c>
    800036ea:	0491                	addi	s1,s1,4
    800036ec:	01248963          	beq	s1,s2,800036fe <itrunc+0x7a>
      if (a[j])
    800036f0:	408c                	lw	a1,0(s1)
    800036f2:	dde5                	beqz	a1,800036ea <itrunc+0x66>
        bfree(ip->dev, a[j]);
    800036f4:	0009a503          	lw	a0,0(s3)
    800036f8:	9fbff0ef          	jal	800030f2 <bfree>
    800036fc:	b7fd                	j	800036ea <itrunc+0x66>
    brelse(bp);
    800036fe:	8552                	mv	a0,s4
    80003700:	907ff0ef          	jal	80003006 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003704:	0809a583          	lw	a1,128(s3)
    80003708:	0009a503          	lw	a0,0(s3)
    8000370c:	9e7ff0ef          	jal	800030f2 <bfree>
    ip->addrs[NDIRECT] = 0;
    80003710:	0809a023          	sw	zero,128(s3)
    80003714:	6a02                	ld	s4,0(sp)
    80003716:	b75d                	j	800036bc <itrunc+0x38>

0000000080003718 <iput>:
{
    80003718:	7179                	addi	sp,sp,-48
    8000371a:	f406                	sd	ra,40(sp)
    8000371c:	f022                	sd	s0,32(sp)
    8000371e:	ec26                	sd	s1,24(sp)
    80003720:	1800                	addi	s0,sp,48
    80003722:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003724:	0001f517          	auipc	a0,0x1f
    80003728:	61c50513          	addi	a0,a0,1564 # 80022d40 <itable>
    8000372c:	cfcfd0ef          	jal	80000c28 <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003730:	449c                	lw	a5,8(s1)
    80003732:	4705                	li	a4,1
    80003734:	00e78f63          	beq	a5,a4,80003752 <iput+0x3a>
  ip->ref--;
    80003738:	37fd                	addiw	a5,a5,-1
    8000373a:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000373c:	0001f517          	auipc	a0,0x1f
    80003740:	60450513          	addi	a0,a0,1540 # 80022d40 <itable>
    80003744:	d6cfd0ef          	jal	80000cb0 <release>
}
    80003748:	70a2                	ld	ra,40(sp)
    8000374a:	7402                	ld	s0,32(sp)
    8000374c:	64e2                	ld	s1,24(sp)
    8000374e:	6145                	addi	sp,sp,48
    80003750:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003752:	40b8                	lw	a4,64(s1)
    80003754:	d375                	beqz	a4,80003738 <iput+0x20>
    80003756:	e84a                	sd	s2,16(sp)
    80003758:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    8000375a:	0004aa03          	lw	s4,0(s1)
    8000375e:	0044a903          	lw	s2,4(s1)
  if (last) {
    80003762:	04a49703          	lh	a4,74(s1)
    80003766:	ef3d                	bnez	a4,800037e4 <iput+0xcc>
    80003768:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    8000376a:	01048793          	addi	a5,s1,16
    8000376e:	89be                	mv	s3,a5
    80003770:	853e                	mv	a0,a5
    80003772:	3b9000ef          	jal	8000432a <acquiresleep>
    release(&itable.lock);
    80003776:	0001f517          	auipc	a0,0x1f
    8000377a:	5ca50513          	addi	a0,a0,1482 # 80022d40 <itable>
    8000377e:	d32fd0ef          	jal	80000cb0 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    80003782:	8526                	mv	a0,s1
    80003784:	f01ff0ef          	jal	80003684 <itrunc>
    ip->valid = 0;
    80003788:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    8000378c:	854e                	mv	a0,s3
    8000378e:	3f1000ef          	jal	8000437e <releasesleep>
    acquire(&itable.lock);
    80003792:	0001f517          	auipc	a0,0x1f
    80003796:	5ae50513          	addi	a0,a0,1454 # 80022d40 <itable>
    8000379a:	c8efd0ef          	jal	80000c28 <acquire>
  ip->ref--;
    8000379e:	449c                	lw	a5,8(s1)
    800037a0:	37fd                	addiw	a5,a5,-1
    800037a2:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800037a4:	0001f517          	auipc	a0,0x1f
    800037a8:	59c50513          	addi	a0,a0,1436 # 80022d40 <itable>
    800037ac:	d04fd0ef          	jal	80000cb0 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800037b0:	0049579b          	srliw	a5,s2,0x4
    800037b4:	0001f597          	auipc	a1,0x1f
    800037b8:	5845a583          	lw	a1,1412(a1) # 80022d38 <sb+0x18>
    800037bc:	9dbd                	addw	a1,a1,a5
    800037be:	8552                	mv	a0,s4
    800037c0:	f3eff0ef          	jal	80002efe <bread>
    800037c4:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800037c6:	00f97793          	andi	a5,s2,15
  dip->type = 0;
    800037ca:	079a                	slli	a5,a5,0x6
    800037cc:	97aa                	add	a5,a5,a0
    800037ce:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    800037d2:	1eb000ef          	jal	800041bc <log_write>
  brelse(bp);
    800037d6:	8526                	mv	a0,s1
    800037d8:	82fff0ef          	jal	80003006 <brelse>
}
    800037dc:	6942                	ld	s2,16(sp)
    800037de:	69a2                	ld	s3,8(sp)
    800037e0:	6a02                	ld	s4,0(sp)
    800037e2:	b79d                	j	80003748 <iput+0x30>
    800037e4:	6942                	ld	s2,16(sp)
    800037e6:	6a02                	ld	s4,0(sp)
    800037e8:	bf81                	j	80003738 <iput+0x20>

00000000800037ea <iunlockput>:
{
    800037ea:	1101                	addi	sp,sp,-32
    800037ec:	ec06                	sd	ra,24(sp)
    800037ee:	e822                	sd	s0,16(sp)
    800037f0:	e426                	sd	s1,8(sp)
    800037f2:	1000                	addi	s0,sp,32
    800037f4:	84aa                	mv	s1,a0
  iunlock(ip);
    800037f6:	e4fff0ef          	jal	80003644 <iunlock>
  iput(ip);
    800037fa:	8526                	mv	a0,s1
    800037fc:	f1dff0ef          	jal	80003718 <iput>
}
    80003800:	60e2                	ld	ra,24(sp)
    80003802:	6442                	ld	s0,16(sp)
    80003804:	64a2                	ld	s1,8(sp)
    80003806:	6105                	addi	sp,sp,32
    80003808:	8082                	ret

000000008000380a <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000380a:	0001f717          	auipc	a4,0x1f
    8000380e:	52272703          	lw	a4,1314(a4) # 80022d2c <sb+0xc>
    80003812:	4785                	li	a5,1
    80003814:	0ae7fe63          	bgeu	a5,a4,800038d0 <ireclaim+0xc6>
{
    80003818:	7139                	addi	sp,sp,-64
    8000381a:	fc06                	sd	ra,56(sp)
    8000381c:	f822                	sd	s0,48(sp)
    8000381e:	f426                	sd	s1,40(sp)
    80003820:	f04a                	sd	s2,32(sp)
    80003822:	ec4e                	sd	s3,24(sp)
    80003824:	e852                	sd	s4,16(sp)
    80003826:	e456                	sd	s5,8(sp)
    80003828:	e05a                	sd	s6,0(sp)
    8000382a:	0080                	addi	s0,sp,64
    8000382c:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000382e:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003830:	0001fa17          	auipc	s4,0x1f
    80003834:	4f0a0a13          	addi	s4,s4,1264 # 80022d20 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    80003838:	00005b17          	auipc	s6,0x5
    8000383c:	c58b0b13          	addi	s6,s6,-936 # 80008490 <etext+0x490>
    80003840:	a099                	j	80003886 <ireclaim+0x7c>
    80003842:	85ce                	mv	a1,s3
    80003844:	855a                	mv	a0,s6
    80003846:	cc5fc0ef          	jal	8000050a <printk>
      ip = iget(dev, inum);
    8000384a:	85ce                	mv	a1,s3
    8000384c:	8556                	mv	a0,s5
    8000384e:	ad7ff0ef          	jal	80003324 <iget>
    80003852:	89aa                	mv	s3,a0
    brelse(bp);
    80003854:	854a                	mv	a0,s2
    80003856:	fb0ff0ef          	jal	80003006 <brelse>
    if (ip) {
    8000385a:	00098f63          	beqz	s3,80003878 <ireclaim+0x6e>
      begin_op();
    8000385e:	7b0000ef          	jal	8000400e <begin_op>
      ilock(ip);
    80003862:	854e                	mv	a0,s3
    80003864:	d33ff0ef          	jal	80003596 <ilock>
      iunlock(ip);
    80003868:	854e                	mv	a0,s3
    8000386a:	ddbff0ef          	jal	80003644 <iunlock>
      iput(ip);
    8000386e:	854e                	mv	a0,s3
    80003870:	ea9ff0ef          	jal	80003718 <iput>
      end_op();
    80003874:	027000ef          	jal	8000409a <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003878:	0485                	addi	s1,s1,1
    8000387a:	00ca2703          	lw	a4,12(s4)
    8000387e:	0004879b          	sext.w	a5,s1
    80003882:	02e7fd63          	bgeu	a5,a4,800038bc <ireclaim+0xb2>
    80003886:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000388a:	0044d593          	srli	a1,s1,0x4
    8000388e:	018a2783          	lw	a5,24(s4)
    80003892:	9dbd                	addw	a1,a1,a5
    80003894:	8556                	mv	a0,s5
    80003896:	e68ff0ef          	jal	80002efe <bread>
    8000389a:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    8000389c:	05850793          	addi	a5,a0,88
    800038a0:	00f9f713          	andi	a4,s3,15
    800038a4:	071a                	slli	a4,a4,0x6
    800038a6:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    800038a8:	00079703          	lh	a4,0(a5)
    800038ac:	c701                	beqz	a4,800038b4 <ireclaim+0xaa>
    800038ae:	00679783          	lh	a5,6(a5)
    800038b2:	dbc1                	beqz	a5,80003842 <ireclaim+0x38>
    brelse(bp);
    800038b4:	854a                	mv	a0,s2
    800038b6:	f50ff0ef          	jal	80003006 <brelse>
    if (ip) {
    800038ba:	bf7d                	j	80003878 <ireclaim+0x6e>
}
    800038bc:	70e2                	ld	ra,56(sp)
    800038be:	7442                	ld	s0,48(sp)
    800038c0:	74a2                	ld	s1,40(sp)
    800038c2:	7902                	ld	s2,32(sp)
    800038c4:	69e2                	ld	s3,24(sp)
    800038c6:	6a42                	ld	s4,16(sp)
    800038c8:	6aa2                	ld	s5,8(sp)
    800038ca:	6b02                	ld	s6,0(sp)
    800038cc:	6121                	addi	sp,sp,64
    800038ce:	8082                	ret
    800038d0:	8082                	ret

00000000800038d2 <fsinit>:
{
    800038d2:	1101                	addi	sp,sp,-32
    800038d4:	ec06                	sd	ra,24(sp)
    800038d6:	e822                	sd	s0,16(sp)
    800038d8:	e426                	sd	s1,8(sp)
    800038da:	e04a                	sd	s2,0(sp)
    800038dc:	1000                	addi	s0,sp,32
    800038de:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    800038e0:	4585                	li	a1,1
    800038e2:	e1cff0ef          	jal	80002efe <bread>
    800038e6:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    800038e8:	02000613          	li	a2,32
    800038ec:	05850593          	addi	a1,a0,88
    800038f0:	0001f517          	auipc	a0,0x1f
    800038f4:	43050513          	addi	a0,a0,1072 # 80022d20 <sb>
    800038f8:	c50fd0ef          	jal	80000d48 <memmove>
  brelse(bp);
    800038fc:	8526                	mv	a0,s1
    800038fe:	f08ff0ef          	jal	80003006 <brelse>
  if (sb.magic != FSMAGIC)
    80003902:	0001f717          	auipc	a4,0x1f
    80003906:	41e72703          	lw	a4,1054(a4) # 80022d20 <sb>
    8000390a:	102037b7          	lui	a5,0x10203
    8000390e:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003912:	02f71263          	bne	a4,a5,80003936 <fsinit+0x64>
  initlog(dev, &sb);
    80003916:	0001f597          	auipc	a1,0x1f
    8000391a:	40a58593          	addi	a1,a1,1034 # 80022d20 <sb>
    8000391e:	854a                	mv	a0,s2
    80003920:	66c000ef          	jal	80003f8c <initlog>
  ireclaim(dev);
    80003924:	854a                	mv	a0,s2
    80003926:	ee5ff0ef          	jal	8000380a <ireclaim>
}
    8000392a:	60e2                	ld	ra,24(sp)
    8000392c:	6442                	ld	s0,16(sp)
    8000392e:	64a2                	ld	s1,8(sp)
    80003930:	6902                	ld	s2,0(sp)
    80003932:	6105                	addi	sp,sp,32
    80003934:	8082                	ret
    panic("invalid file system");
    80003936:	00005517          	auipc	a0,0x5
    8000393a:	b7a50513          	addi	a0,a0,-1158 # 800084b0 <etext+0x4b0>
    8000393e:	ef7fc0ef          	jal	80000834 <panic>

0000000080003942 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003942:	1141                	addi	sp,sp,-16
    80003944:	e406                	sd	ra,8(sp)
    80003946:	e022                	sd	s0,0(sp)
    80003948:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    8000394a:	411c                	lw	a5,0(a0)
    8000394c:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    8000394e:	415c                	lw	a5,4(a0)
    80003950:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003952:	04451783          	lh	a5,68(a0)
    80003956:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    8000395a:	04a51783          	lh	a5,74(a0)
    8000395e:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003962:	04c56783          	lwu	a5,76(a0)
    80003966:	e99c                	sd	a5,16(a1)
}
    80003968:	60a2                	ld	ra,8(sp)
    8000396a:	6402                	ld	s0,0(sp)
    8000396c:	0141                	addi	sp,sp,16
    8000396e:	8082                	ret

0000000080003970 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003970:	457c                	lw	a5,76(a0)
    80003972:	0ed7e663          	bltu	a5,a3,80003a5e <readi+0xee>
{
    80003976:	7159                	addi	sp,sp,-112
    80003978:	f486                	sd	ra,104(sp)
    8000397a:	f0a2                	sd	s0,96(sp)
    8000397c:	eca6                	sd	s1,88(sp)
    8000397e:	e0d2                	sd	s4,64(sp)
    80003980:	fc56                	sd	s5,56(sp)
    80003982:	f85a                	sd	s6,48(sp)
    80003984:	f45e                	sd	s7,40(sp)
    80003986:	1880                	addi	s0,sp,112
    80003988:	8b2a                	mv	s6,a0
    8000398a:	8bae                	mv	s7,a1
    8000398c:	8a32                	mv	s4,a2
    8000398e:	84b6                	mv	s1,a3
    80003990:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003992:	9f35                	addw	a4,a4,a3
    return 0;
    80003994:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003996:	0ad76b63          	bltu	a4,a3,80003a4c <readi+0xdc>
    8000399a:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    8000399c:	00e7f463          	bgeu	a5,a4,800039a4 <readi+0x34>
    n = ip->size - off;
    800039a0:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    800039a4:	080a8b63          	beqz	s5,80003a3a <readi+0xca>
    800039a8:	e8ca                	sd	s2,80(sp)
    800039aa:	f062                	sd	s8,32(sp)
    800039ac:	ec66                	sd	s9,24(sp)
    800039ae:	e86a                	sd	s10,16(sp)
    800039b0:	e46e                	sd	s11,8(sp)
    800039b2:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    800039b4:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800039b8:	5c7d                	li	s8,-1
    800039ba:	a80d                	j	800039ec <readi+0x7c>
    800039bc:	020d1d93          	slli	s11,s10,0x20
    800039c0:	020ddd93          	srli	s11,s11,0x20
    800039c4:	05890613          	addi	a2,s2,88
    800039c8:	86ee                	mv	a3,s11
    800039ca:	963e                	add	a2,a2,a5
    800039cc:	85d2                	mv	a1,s4
    800039ce:	855e                	mv	a0,s7
    800039d0:	995fe0ef          	jal	80002364 <either_copyout>
    800039d4:	05850363          	beq	a0,s8,80003a1a <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800039d8:	854a                	mv	a0,s2
    800039da:	e2cff0ef          	jal	80003006 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    800039de:	013d09bb          	addw	s3,s10,s3
    800039e2:	009d04bb          	addw	s1,s10,s1
    800039e6:	9a6e                	add	s4,s4,s11
    800039e8:	0559f363          	bgeu	s3,s5,80003a2e <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    800039ec:	00a4d59b          	srliw	a1,s1,0xa
    800039f0:	855a                	mv	a0,s6
    800039f2:	873ff0ef          	jal	80003264 <bmap>
    800039f6:	85aa                	mv	a1,a0
    if (addr == 0)
    800039f8:	c139                	beqz	a0,80003a3e <readi+0xce>
    bp = bread(ip->dev, addr);
    800039fa:	000b2503          	lw	a0,0(s6)
    800039fe:	d00ff0ef          	jal	80002efe <bread>
    80003a02:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003a04:	3ff4f793          	andi	a5,s1,1023
    80003a08:	40fc873b          	subw	a4,s9,a5
    80003a0c:	413a86bb          	subw	a3,s5,s3
    80003a10:	8d3a                	mv	s10,a4
    80003a12:	fae6f5e3          	bgeu	a3,a4,800039bc <readi+0x4c>
    80003a16:	8d36                	mv	s10,a3
    80003a18:	b755                	j	800039bc <readi+0x4c>
      brelse(bp);
    80003a1a:	854a                	mv	a0,s2
    80003a1c:	deaff0ef          	jal	80003006 <brelse>
      tot = -1;
    80003a20:	59fd                	li	s3,-1
      break;
    80003a22:	6946                	ld	s2,80(sp)
    80003a24:	7c02                	ld	s8,32(sp)
    80003a26:	6ce2                	ld	s9,24(sp)
    80003a28:	6d42                	ld	s10,16(sp)
    80003a2a:	6da2                	ld	s11,8(sp)
    80003a2c:	a831                	j	80003a48 <readi+0xd8>
    80003a2e:	6946                	ld	s2,80(sp)
    80003a30:	7c02                	ld	s8,32(sp)
    80003a32:	6ce2                	ld	s9,24(sp)
    80003a34:	6d42                	ld	s10,16(sp)
    80003a36:	6da2                	ld	s11,8(sp)
    80003a38:	a801                	j	80003a48 <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003a3a:	89d6                	mv	s3,s5
    80003a3c:	a031                	j	80003a48 <readi+0xd8>
    80003a3e:	6946                	ld	s2,80(sp)
    80003a40:	7c02                	ld	s8,32(sp)
    80003a42:	6ce2                	ld	s9,24(sp)
    80003a44:	6d42                	ld	s10,16(sp)
    80003a46:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003a48:	854e                	mv	a0,s3
    80003a4a:	69a6                	ld	s3,72(sp)
}
    80003a4c:	70a6                	ld	ra,104(sp)
    80003a4e:	7406                	ld	s0,96(sp)
    80003a50:	64e6                	ld	s1,88(sp)
    80003a52:	6a06                	ld	s4,64(sp)
    80003a54:	7ae2                	ld	s5,56(sp)
    80003a56:	7b42                	ld	s6,48(sp)
    80003a58:	7ba2                	ld	s7,40(sp)
    80003a5a:	6165                	addi	sp,sp,112
    80003a5c:	8082                	ret
    return 0;
    80003a5e:	4501                	li	a0,0
}
    80003a60:	8082                	ret

0000000080003a62 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003a62:	457c                	lw	a5,76(a0)
    80003a64:	0ed7ee63          	bltu	a5,a3,80003b60 <writei+0xfe>
{
    80003a68:	7159                	addi	sp,sp,-112
    80003a6a:	f486                	sd	ra,104(sp)
    80003a6c:	f0a2                	sd	s0,96(sp)
    80003a6e:	e8ca                	sd	s2,80(sp)
    80003a70:	e0d2                	sd	s4,64(sp)
    80003a72:	fc56                	sd	s5,56(sp)
    80003a74:	f85a                	sd	s6,48(sp)
    80003a76:	f45e                	sd	s7,40(sp)
    80003a78:	1880                	addi	s0,sp,112
    80003a7a:	8aaa                	mv	s5,a0
    80003a7c:	8bae                	mv	s7,a1
    80003a7e:	8a32                	mv	s4,a2
    80003a80:	8936                	mv	s2,a3
    80003a82:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003a84:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003a88:	00043737          	lui	a4,0x43
    80003a8c:	0cf76c63          	bltu	a4,a5,80003b64 <writei+0x102>
    80003a90:	0cd7ea63          	bltu	a5,a3,80003b64 <writei+0x102>
    80003a94:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003a96:	0a0b0d63          	beqz	s6,80003b50 <writei+0xee>
    80003a9a:	eca6                	sd	s1,88(sp)
    80003a9c:	f062                	sd	s8,32(sp)
    80003a9e:	ec66                	sd	s9,24(sp)
    80003aa0:	e86a                	sd	s10,16(sp)
    80003aa2:	e46e                	sd	s11,8(sp)
    80003aa4:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003aa6:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003aaa:	5c7d                	li	s8,-1
    80003aac:	a825                	j	80003ae4 <writei+0x82>
    80003aae:	020d1d93          	slli	s11,s10,0x20
    80003ab2:	020ddd93          	srli	s11,s11,0x20
    80003ab6:	05848513          	addi	a0,s1,88
    80003aba:	86ee                	mv	a3,s11
    80003abc:	8652                	mv	a2,s4
    80003abe:	85de                	mv	a1,s7
    80003ac0:	953e                	add	a0,a0,a5
    80003ac2:	8effe0ef          	jal	800023b0 <either_copyin>
    80003ac6:	05850663          	beq	a0,s8,80003b12 <writei+0xb0>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003aca:	8526                	mv	a0,s1
    80003acc:	6f0000ef          	jal	800041bc <log_write>
    brelse(bp);
    80003ad0:	8526                	mv	a0,s1
    80003ad2:	d34ff0ef          	jal	80003006 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003ad6:	013d09bb          	addw	s3,s10,s3
    80003ada:	012d093b          	addw	s2,s10,s2
    80003ade:	9a6e                	add	s4,s4,s11
    80003ae0:	0369ff63          	bgeu	s3,s6,80003b1e <writei+0xbc>
    uint addr = bmap(ip, off / BSIZE);
    80003ae4:	00a9559b          	srliw	a1,s2,0xa
    80003ae8:	8556                	mv	a0,s5
    80003aea:	f7aff0ef          	jal	80003264 <bmap>
    80003aee:	85aa                	mv	a1,a0
    if (addr == 0)
    80003af0:	c51d                	beqz	a0,80003b1e <writei+0xbc>
    bp = bread(ip->dev, addr);
    80003af2:	000aa503          	lw	a0,0(s5)
    80003af6:	c08ff0ef          	jal	80002efe <bread>
    80003afa:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003afc:	3ff97793          	andi	a5,s2,1023
    80003b00:	40fc873b          	subw	a4,s9,a5
    80003b04:	413b06bb          	subw	a3,s6,s3
    80003b08:	8d3a                	mv	s10,a4
    80003b0a:	fae6f2e3          	bgeu	a3,a4,80003aae <writei+0x4c>
    80003b0e:	8d36                	mv	s10,a3
    80003b10:	bf79                	j	80003aae <writei+0x4c>
      log_write(bp);
    80003b12:	8526                	mv	a0,s1
    80003b14:	6a8000ef          	jal	800041bc <log_write>
      brelse(bp);
    80003b18:	8526                	mv	a0,s1
    80003b1a:	cecff0ef          	jal	80003006 <brelse>
  }

  if (off > ip->size)
    80003b1e:	04caa783          	lw	a5,76(s5)
    80003b22:	0327f963          	bgeu	a5,s2,80003b54 <writei+0xf2>
    ip->size = off;
    80003b26:	052aa623          	sw	s2,76(s5)
    80003b2a:	64e6                	ld	s1,88(sp)
    80003b2c:	7c02                	ld	s8,32(sp)
    80003b2e:	6ce2                	ld	s9,24(sp)
    80003b30:	6d42                	ld	s10,16(sp)
    80003b32:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003b34:	8556                	mv	a0,s5
    80003b36:	9adff0ef          	jal	800034e2 <iupdate>

  return tot;
    80003b3a:	854e                	mv	a0,s3
    80003b3c:	69a6                	ld	s3,72(sp)
}
    80003b3e:	70a6                	ld	ra,104(sp)
    80003b40:	7406                	ld	s0,96(sp)
    80003b42:	6946                	ld	s2,80(sp)
    80003b44:	6a06                	ld	s4,64(sp)
    80003b46:	7ae2                	ld	s5,56(sp)
    80003b48:	7b42                	ld	s6,48(sp)
    80003b4a:	7ba2                	ld	s7,40(sp)
    80003b4c:	6165                	addi	sp,sp,112
    80003b4e:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003b50:	89da                	mv	s3,s6
    80003b52:	b7cd                	j	80003b34 <writei+0xd2>
    80003b54:	64e6                	ld	s1,88(sp)
    80003b56:	7c02                	ld	s8,32(sp)
    80003b58:	6ce2                	ld	s9,24(sp)
    80003b5a:	6d42                	ld	s10,16(sp)
    80003b5c:	6da2                	ld	s11,8(sp)
    80003b5e:	bfd9                	j	80003b34 <writei+0xd2>
    return -1;
    80003b60:	557d                	li	a0,-1
}
    80003b62:	8082                	ret
    return -1;
    80003b64:	557d                	li	a0,-1
    80003b66:	bfe1                	j	80003b3e <writei+0xdc>

0000000080003b68 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003b68:	1141                	addi	sp,sp,-16
    80003b6a:	e406                	sd	ra,8(sp)
    80003b6c:	e022                	sd	s0,0(sp)
    80003b6e:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003b70:	4639                	li	a2,14
    80003b72:	a4afd0ef          	jal	80000dbc <strncmp>
}
    80003b76:	60a2                	ld	ra,8(sp)
    80003b78:	6402                	ld	s0,0(sp)
    80003b7a:	0141                	addi	sp,sp,16
    80003b7c:	8082                	ret

0000000080003b7e <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003b7e:	711d                	addi	sp,sp,-96
    80003b80:	ec86                	sd	ra,88(sp)
    80003b82:	e8a2                	sd	s0,80(sp)
    80003b84:	e4a6                	sd	s1,72(sp)
    80003b86:	e0ca                	sd	s2,64(sp)
    80003b88:	fc4e                	sd	s3,56(sp)
    80003b8a:	f852                	sd	s4,48(sp)
    80003b8c:	f456                	sd	s5,40(sp)
    80003b8e:	f05a                	sd	s6,32(sp)
    80003b90:	ec5e                	sd	s7,24(sp)
    80003b92:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003b94:	04451703          	lh	a4,68(a0)
    80003b98:	4785                	li	a5,1
    80003b9a:	00f71f63          	bne	a4,a5,80003bb8 <dirlookup+0x3a>
    80003b9e:	892a                	mv	s2,a0
    80003ba0:	8aae                	mv	s5,a1
    80003ba2:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003ba4:	457c                	lw	a5,76(a0)
    80003ba6:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ba8:	fa040a13          	addi	s4,s0,-96
    80003bac:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003bae:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003bb2:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003bb4:	e39d                	bnez	a5,80003bda <dirlookup+0x5c>
    80003bb6:	a8b9                	j	80003c14 <dirlookup+0x96>
    panic("dirlookup not DIR");
    80003bb8:	00005517          	auipc	a0,0x5
    80003bbc:	91050513          	addi	a0,a0,-1776 # 800084c8 <etext+0x4c8>
    80003bc0:	c75fc0ef          	jal	80000834 <panic>
      panic("dirlookup read");
    80003bc4:	00005517          	auipc	a0,0x5
    80003bc8:	91c50513          	addi	a0,a0,-1764 # 800084e0 <etext+0x4e0>
    80003bcc:	c69fc0ef          	jal	80000834 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003bd0:	24c1                	addiw	s1,s1,16
    80003bd2:	04c92783          	lw	a5,76(s2)
    80003bd6:	02f4fe63          	bgeu	s1,a5,80003c12 <dirlookup+0x94>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003bda:	874e                	mv	a4,s3
    80003bdc:	86a6                	mv	a3,s1
    80003bde:	8652                	mv	a2,s4
    80003be0:	4581                	li	a1,0
    80003be2:	854a                	mv	a0,s2
    80003be4:	d8dff0ef          	jal	80003970 <readi>
    80003be8:	fd351ee3          	bne	a0,s3,80003bc4 <dirlookup+0x46>
    if (de.inum == 0)
    80003bec:	fa045783          	lhu	a5,-96(s0)
    80003bf0:	d3e5                	beqz	a5,80003bd0 <dirlookup+0x52>
    if (namecmp(name, de.name) == 0) {
    80003bf2:	85da                	mv	a1,s6
    80003bf4:	8556                	mv	a0,s5
    80003bf6:	f73ff0ef          	jal	80003b68 <namecmp>
    80003bfa:	f979                	bnez	a0,80003bd0 <dirlookup+0x52>
      if (poff)
    80003bfc:	000b8463          	beqz	s7,80003c04 <dirlookup+0x86>
        *poff = off;
    80003c00:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003c04:	fa045583          	lhu	a1,-96(s0)
    80003c08:	00092503          	lw	a0,0(s2)
    80003c0c:	f18ff0ef          	jal	80003324 <iget>
    80003c10:	a011                	j	80003c14 <dirlookup+0x96>
  return 0;
    80003c12:	4501                	li	a0,0
}
    80003c14:	60e6                	ld	ra,88(sp)
    80003c16:	6446                	ld	s0,80(sp)
    80003c18:	64a6                	ld	s1,72(sp)
    80003c1a:	6906                	ld	s2,64(sp)
    80003c1c:	79e2                	ld	s3,56(sp)
    80003c1e:	7a42                	ld	s4,48(sp)
    80003c20:	7aa2                	ld	s5,40(sp)
    80003c22:	7b02                	ld	s6,32(sp)
    80003c24:	6be2                	ld	s7,24(sp)
    80003c26:	6125                	addi	sp,sp,96
    80003c28:	8082                	ret

0000000080003c2a <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80003c2a:	711d                	addi	sp,sp,-96
    80003c2c:	ec86                	sd	ra,88(sp)
    80003c2e:	e8a2                	sd	s0,80(sp)
    80003c30:	e4a6                	sd	s1,72(sp)
    80003c32:	e0ca                	sd	s2,64(sp)
    80003c34:	fc4e                	sd	s3,56(sp)
    80003c36:	f852                	sd	s4,48(sp)
    80003c38:	f456                	sd	s5,40(sp)
    80003c3a:	f05a                	sd	s6,32(sp)
    80003c3c:	ec5e                	sd	s7,24(sp)
    80003c3e:	e862                	sd	s8,16(sp)
    80003c40:	e466                	sd	s9,8(sp)
    80003c42:	e06a                	sd	s10,0(sp)
    80003c44:	1080                	addi	s0,sp,96
    80003c46:	84aa                	mv	s1,a0
    80003c48:	8b2e                	mv	s6,a1
    80003c4a:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80003c4c:	00054703          	lbu	a4,0(a0)
    80003c50:	02f00793          	li	a5,47
    80003c54:	00f70f63          	beq	a4,a5,80003c72 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003c58:	cf5fd0ef          	jal	8000194c <myproc>
    80003c5c:	15053503          	ld	a0,336(a0)
    80003c60:	901ff0ef          	jal	80003560 <idup>
    80003c64:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003c66:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80003c6a:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003c6c:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003c6e:	4b85                	li	s7,1
    80003c70:	a07d                	j	80003d1e <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80003c72:	4585                	li	a1,1
    80003c74:	852e                	mv	a0,a1
    80003c76:	eaeff0ef          	jal	80003324 <iget>
    80003c7a:	8a2a                	mv	s4,a0
    80003c7c:	b7ed                	j	80003c66 <namex+0x3c>
      iunlockput(ip);
    80003c7e:	8552                	mv	a0,s4
    80003c80:	b6bff0ef          	jal	800037ea <iunlockput>
      return 0;
    80003c84:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003c86:	8552                	mv	a0,s4
    80003c88:	60e6                	ld	ra,88(sp)
    80003c8a:	6446                	ld	s0,80(sp)
    80003c8c:	64a6                	ld	s1,72(sp)
    80003c8e:	6906                	ld	s2,64(sp)
    80003c90:	79e2                	ld	s3,56(sp)
    80003c92:	7a42                	ld	s4,48(sp)
    80003c94:	7aa2                	ld	s5,40(sp)
    80003c96:	7b02                	ld	s6,32(sp)
    80003c98:	6be2                	ld	s7,24(sp)
    80003c9a:	6c42                	ld	s8,16(sp)
    80003c9c:	6ca2                	ld	s9,8(sp)
    80003c9e:	6d02                	ld	s10,0(sp)
    80003ca0:	6125                	addi	sp,sp,96
    80003ca2:	8082                	ret
      iunlockput(ip);
    80003ca4:	8552                	mv	a0,s4
    80003ca6:	b45ff0ef          	jal	800037ea <iunlockput>
      return 0;
    80003caa:	4a01                	li	s4,0
    80003cac:	bfe9                	j	80003c86 <namex+0x5c>
      iunlock(ip);
    80003cae:	8552                	mv	a0,s4
    80003cb0:	995ff0ef          	jal	80003644 <iunlock>
      return ip;
    80003cb4:	bfc9                	j	80003c86 <namex+0x5c>
      iunlockput(ip);
    80003cb6:	8552                	mv	a0,s4
    80003cb8:	b33ff0ef          	jal	800037ea <iunlockput>
      return 0;
    80003cbc:	8a4a                	mv	s4,s2
    80003cbe:	b7e1                	j	80003c86 <namex+0x5c>
  while (*path != '/' && *path != 0)
    80003cc0:	8926                	mv	s2,s1
  len = path - s;
    80003cc2:	4d01                	li	s10,0
    80003cc4:	4601                	li	a2,0
    memmove(name, s, len);
    80003cc6:	2601                	sext.w	a2,a2
    80003cc8:	85a6                	mv	a1,s1
    80003cca:	8556                	mv	a0,s5
    80003ccc:	87cfd0ef          	jal	80000d48 <memmove>
    name[len] = 0;
    80003cd0:	9d56                	add	s10,s10,s5
    80003cd2:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffd9340>
  while (*path == '/')
    80003cd6:	00094783          	lbu	a5,0(s2)
    80003cda:	09379b63          	bne	a5,s3,80003d70 <namex+0x146>
    80003cde:	84ca                	mv	s1,s2
    path++;
    80003ce0:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003ce2:	0004c783          	lbu	a5,0(s1)
    80003ce6:	ff378de3          	beq	a5,s3,80003ce0 <namex+0xb6>
    ilock(ip);
    80003cea:	8552                	mv	a0,s4
    80003cec:	8abff0ef          	jal	80003596 <ilock>
    if (ip->type != T_DIR) {
    80003cf0:	044a1783          	lh	a5,68(s4)
    80003cf4:	f97795e3          	bne	a5,s7,80003c7e <namex+0x54>
    if (ip->nlink == 0) {
    80003cf8:	04aa1783          	lh	a5,74(s4)
    80003cfc:	d7c5                	beqz	a5,80003ca4 <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80003cfe:	000b0563          	beqz	s6,80003d08 <namex+0xde>
    80003d02:	0004c783          	lbu	a5,0(s1)
    80003d06:	d7c5                	beqz	a5,80003cae <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003d08:	4601                	li	a2,0
    80003d0a:	85d6                	mv	a1,s5
    80003d0c:	8552                	mv	a0,s4
    80003d0e:	e71ff0ef          	jal	80003b7e <dirlookup>
    80003d12:	892a                	mv	s2,a0
    80003d14:	d14d                	beqz	a0,80003cb6 <namex+0x8c>
    iunlockput(ip);
    80003d16:	8552                	mv	a0,s4
    80003d18:	ad3ff0ef          	jal	800037ea <iunlockput>
    ip = next;
    80003d1c:	8a4a                	mv	s4,s2
  while (*path == '/')
    80003d1e:	0004c783          	lbu	a5,0(s1)
    80003d22:	01379763          	bne	a5,s3,80003d30 <namex+0x106>
    path++;
    80003d26:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003d28:	0004c783          	lbu	a5,0(s1)
    80003d2c:	ff378de3          	beq	a5,s3,80003d26 <namex+0xfc>
  if (*path == 0)
    80003d30:	c7a1                	beqz	a5,80003d78 <namex+0x14e>
  while (*path != '/' && *path != 0)
    80003d32:	0004c783          	lbu	a5,0(s1)
    80003d36:	fd178713          	addi	a4,a5,-47
    80003d3a:	d359                	beqz	a4,80003cc0 <namex+0x96>
    80003d3c:	d3d1                	beqz	a5,80003cc0 <namex+0x96>
    80003d3e:	8926                	mv	s2,s1
    path++;
    80003d40:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80003d42:	00094783          	lbu	a5,0(s2)
    80003d46:	fd178713          	addi	a4,a5,-47
    80003d4a:	c311                	beqz	a4,80003d4e <namex+0x124>
    80003d4c:	fbf5                	bnez	a5,80003d40 <namex+0x116>
  len = path - s;
    80003d4e:	40990633          	sub	a2,s2,s1
    80003d52:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80003d56:	f7ac58e3          	bge	s8,s10,80003cc6 <namex+0x9c>
    memmove(name, s, DIRSIZ);
    80003d5a:	8666                	mv	a2,s9
    80003d5c:	85a6                	mv	a1,s1
    80003d5e:	8556                	mv	a0,s5
    80003d60:	fe9fc0ef          	jal	80000d48 <memmove>
  while (*path == '/')
    80003d64:	00094783          	lbu	a5,0(s2)
    80003d68:	84ca                	mv	s1,s2
    80003d6a:	f7378be3          	beq	a5,s3,80003ce0 <namex+0xb6>
    80003d6e:	bfb5                	j	80003cea <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80003d70:	00090463          	beqz	s2,80003d78 <namex+0x14e>
    80003d74:	84ca                	mv	s1,s2
    80003d76:	bf95                	j	80003cea <namex+0xc0>
  if (nameiparent) {
    80003d78:	f00b07e3          	beqz	s6,80003c86 <namex+0x5c>
    iput(ip);
    80003d7c:	8552                	mv	a0,s4
    80003d7e:	99bff0ef          	jal	80003718 <iput>
    return 0;
    80003d82:	4a01                	li	s4,0
    80003d84:	b709                	j	80003c86 <namex+0x5c>

0000000080003d86 <dirlink>:
{
    80003d86:	715d                	addi	sp,sp,-80
    80003d88:	e486                	sd	ra,72(sp)
    80003d8a:	e0a2                	sd	s0,64(sp)
    80003d8c:	f84a                	sd	s2,48(sp)
    80003d8e:	ec56                	sd	s5,24(sp)
    80003d90:	e85a                	sd	s6,16(sp)
    80003d92:	0880                	addi	s0,sp,80
    80003d94:	892a                	mv	s2,a0
    80003d96:	8aae                	mv	s5,a1
    80003d98:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003d9a:	4601                	li	a2,0
    80003d9c:	de3ff0ef          	jal	80003b7e <dirlookup>
    80003da0:	ed1d                	bnez	a0,80003dde <dirlink+0x58>
    80003da2:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003da4:	04c92483          	lw	s1,76(s2)
    80003da8:	c4b9                	beqz	s1,80003df6 <dirlink+0x70>
    80003daa:	f44e                	sd	s3,40(sp)
    80003dac:	f052                	sd	s4,32(sp)
    80003dae:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003db0:	fb040a13          	addi	s4,s0,-80
    80003db4:	49c1                	li	s3,16
    80003db6:	874e                	mv	a4,s3
    80003db8:	86a6                	mv	a3,s1
    80003dba:	8652                	mv	a2,s4
    80003dbc:	4581                	li	a1,0
    80003dbe:	854a                	mv	a0,s2
    80003dc0:	bb1ff0ef          	jal	80003970 <readi>
    80003dc4:	03351163          	bne	a0,s3,80003de6 <dirlink+0x60>
    if (de.inum == 0)
    80003dc8:	fb045783          	lhu	a5,-80(s0)
    80003dcc:	c39d                	beqz	a5,80003df2 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003dce:	24c1                	addiw	s1,s1,16
    80003dd0:	04c92783          	lw	a5,76(s2)
    80003dd4:	fef4e1e3          	bltu	s1,a5,80003db6 <dirlink+0x30>
    80003dd8:	79a2                	ld	s3,40(sp)
    80003dda:	7a02                	ld	s4,32(sp)
    80003ddc:	a829                	j	80003df6 <dirlink+0x70>
    iput(ip);
    80003dde:	93bff0ef          	jal	80003718 <iput>
    return -1;
    80003de2:	557d                	li	a0,-1
    80003de4:	a83d                	j	80003e22 <dirlink+0x9c>
      panic("dirlink read");
    80003de6:	00004517          	auipc	a0,0x4
    80003dea:	70a50513          	addi	a0,a0,1802 # 800084f0 <etext+0x4f0>
    80003dee:	a47fc0ef          	jal	80000834 <panic>
    80003df2:	79a2                	ld	s3,40(sp)
    80003df4:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003df6:	4639                	li	a2,14
    80003df8:	85d6                	mv	a1,s5
    80003dfa:	fb240513          	addi	a0,s0,-78
    80003dfe:	ff9fc0ef          	jal	80000df6 <strncpy>
  de.inum = inum;
    80003e02:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003e06:	4741                	li	a4,16
    80003e08:	86a6                	mv	a3,s1
    80003e0a:	fb040613          	addi	a2,s0,-80
    80003e0e:	4581                	li	a1,0
    80003e10:	854a                	mv	a0,s2
    80003e12:	c51ff0ef          	jal	80003a62 <writei>
    80003e16:	1541                	addi	a0,a0,-16
    80003e18:	00a03533          	snez	a0,a0
    80003e1c:	40a0053b          	negw	a0,a0
    80003e20:	74e2                	ld	s1,56(sp)
}
    80003e22:	60a6                	ld	ra,72(sp)
    80003e24:	6406                	ld	s0,64(sp)
    80003e26:	7942                	ld	s2,48(sp)
    80003e28:	6ae2                	ld	s5,24(sp)
    80003e2a:	6b42                	ld	s6,16(sp)
    80003e2c:	6161                	addi	sp,sp,80
    80003e2e:	8082                	ret

0000000080003e30 <namei>:

struct inode *
namei(char *path)
{
    80003e30:	1101                	addi	sp,sp,-32
    80003e32:	ec06                	sd	ra,24(sp)
    80003e34:	e822                	sd	s0,16(sp)
    80003e36:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003e38:	fe040613          	addi	a2,s0,-32
    80003e3c:	4581                	li	a1,0
    80003e3e:	dedff0ef          	jal	80003c2a <namex>
}
    80003e42:	60e2                	ld	ra,24(sp)
    80003e44:	6442                	ld	s0,16(sp)
    80003e46:	6105                	addi	sp,sp,32
    80003e48:	8082                	ret

0000000080003e4a <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003e4a:	1141                	addi	sp,sp,-16
    80003e4c:	e406                	sd	ra,8(sp)
    80003e4e:	e022                	sd	s0,0(sp)
    80003e50:	0800                	addi	s0,sp,16
    80003e52:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003e54:	4585                	li	a1,1
    80003e56:	dd5ff0ef          	jal	80003c2a <namex>
}
    80003e5a:	60a2                	ld	ra,8(sp)
    80003e5c:	6402                	ld	s0,0(sp)
    80003e5e:	0141                	addi	sp,sp,16
    80003e60:	8082                	ret

0000000080003e62 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003e62:	1101                	addi	sp,sp,-32
    80003e64:	ec06                	sd	ra,24(sp)
    80003e66:	e822                	sd	s0,16(sp)
    80003e68:	e426                	sd	s1,8(sp)
    80003e6a:	e04a                	sd	s2,0(sp)
    80003e6c:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003e6e:	00021917          	auipc	s2,0x21
    80003e72:	97a90913          	addi	s2,s2,-1670 # 800247e8 <log>
    80003e76:	01892583          	lw	a1,24(s2)
    80003e7a:	02492503          	lw	a0,36(s2)
    80003e7e:	880ff0ef          	jal	80002efe <bread>
    80003e82:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003e84:	02c92603          	lw	a2,44(s2)
    80003e88:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003e8a:	00c05f63          	blez	a2,80003ea8 <write_head+0x46>
    80003e8e:	00021717          	auipc	a4,0x21
    80003e92:	98a70713          	addi	a4,a4,-1654 # 80024818 <log+0x30>
    80003e96:	87aa                	mv	a5,a0
    80003e98:	060a                	slli	a2,a2,0x2
    80003e9a:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003e9c:	4314                	lw	a3,0(a4)
    80003e9e:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003ea0:	0711                	addi	a4,a4,4
    80003ea2:	0791                	addi	a5,a5,4
    80003ea4:	fec79ce3          	bne	a5,a2,80003e9c <write_head+0x3a>
  }
  bwrite(buf);
    80003ea8:	8526                	mv	a0,s1
    80003eaa:	92aff0ef          	jal	80002fd4 <bwrite>
  brelse(buf);
    80003eae:	8526                	mv	a0,s1
    80003eb0:	956ff0ef          	jal	80003006 <brelse>
}
    80003eb4:	60e2                	ld	ra,24(sp)
    80003eb6:	6442                	ld	s0,16(sp)
    80003eb8:	64a2                	ld	s1,8(sp)
    80003eba:	6902                	ld	s2,0(sp)
    80003ebc:	6105                	addi	sp,sp,32
    80003ebe:	8082                	ret

0000000080003ec0 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003ec0:	00021797          	auipc	a5,0x21
    80003ec4:	9547a783          	lw	a5,-1708(a5) # 80024814 <log+0x2c>
    80003ec8:	0cf05163          	blez	a5,80003f8a <install_trans+0xca>
{
    80003ecc:	715d                	addi	sp,sp,-80
    80003ece:	e486                	sd	ra,72(sp)
    80003ed0:	e0a2                	sd	s0,64(sp)
    80003ed2:	fc26                	sd	s1,56(sp)
    80003ed4:	f84a                	sd	s2,48(sp)
    80003ed6:	f44e                	sd	s3,40(sp)
    80003ed8:	f052                	sd	s4,32(sp)
    80003eda:	ec56                	sd	s5,24(sp)
    80003edc:	e85a                	sd	s6,16(sp)
    80003ede:	e45e                	sd	s7,8(sp)
    80003ee0:	e062                	sd	s8,0(sp)
    80003ee2:	0880                	addi	s0,sp,80
    80003ee4:	8b2a                	mv	s6,a0
    80003ee6:	00021a97          	auipc	s5,0x21
    80003eea:	932a8a93          	addi	s5,s5,-1742 # 80024818 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003eee:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003ef0:	00004c17          	auipc	s8,0x4
    80003ef4:	610c0c13          	addi	s8,s8,1552 # 80008500 <etext+0x500>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003ef8:	00021a17          	auipc	s4,0x21
    80003efc:	8f0a0a13          	addi	s4,s4,-1808 # 800247e8 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003f00:	40000b93          	li	s7,1024
    80003f04:	a025                	j	80003f2c <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003f06:	000aa603          	lw	a2,0(s5)
    80003f0a:	85ce                	mv	a1,s3
    80003f0c:	8562                	mv	a0,s8
    80003f0e:	dfcfc0ef          	jal	8000050a <printk>
    80003f12:	a839                	j	80003f30 <install_trans+0x70>
    brelse(lbuf);
    80003f14:	854a                	mv	a0,s2
    80003f16:	8f0ff0ef          	jal	80003006 <brelse>
    brelse(dbuf);
    80003f1a:	8526                	mv	a0,s1
    80003f1c:	8eaff0ef          	jal	80003006 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f20:	2985                	addiw	s3,s3,1
    80003f22:	0a91                	addi	s5,s5,4
    80003f24:	02ca2783          	lw	a5,44(s4)
    80003f28:	04f9d563          	bge	s3,a5,80003f72 <install_trans+0xb2>
    if (recovering) {
    80003f2c:	fc0b1de3          	bnez	s6,80003f06 <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003f30:	018a2583          	lw	a1,24(s4)
    80003f34:	013585bb          	addw	a1,a1,s3
    80003f38:	2585                	addiw	a1,a1,1
    80003f3a:	024a2503          	lw	a0,36(s4)
    80003f3e:	fc1fe0ef          	jal	80002efe <bread>
    80003f42:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80003f44:	000aa583          	lw	a1,0(s5)
    80003f48:	024a2503          	lw	a0,36(s4)
    80003f4c:	fb3fe0ef          	jal	80002efe <bread>
    80003f50:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003f52:	865e                	mv	a2,s7
    80003f54:	05890593          	addi	a1,s2,88
    80003f58:	05850513          	addi	a0,a0,88
    80003f5c:	dedfc0ef          	jal	80000d48 <memmove>
    bwrite(dbuf);                           // write dst to disk
    80003f60:	8526                	mv	a0,s1
    80003f62:	872ff0ef          	jal	80002fd4 <bwrite>
    if (recovering == 0)
    80003f66:	fa0b17e3          	bnez	s6,80003f14 <install_trans+0x54>
      bunpin(dbuf);
    80003f6a:	8526                	mv	a0,s1
    80003f6c:	952ff0ef          	jal	800030be <bunpin>
    80003f70:	b755                	j	80003f14 <install_trans+0x54>
}
    80003f72:	60a6                	ld	ra,72(sp)
    80003f74:	6406                	ld	s0,64(sp)
    80003f76:	74e2                	ld	s1,56(sp)
    80003f78:	7942                	ld	s2,48(sp)
    80003f7a:	79a2                	ld	s3,40(sp)
    80003f7c:	7a02                	ld	s4,32(sp)
    80003f7e:	6ae2                	ld	s5,24(sp)
    80003f80:	6b42                	ld	s6,16(sp)
    80003f82:	6ba2                	ld	s7,8(sp)
    80003f84:	6c02                	ld	s8,0(sp)
    80003f86:	6161                	addi	sp,sp,80
    80003f88:	8082                	ret
    80003f8a:	8082                	ret

0000000080003f8c <initlog>:
{
    80003f8c:	7179                	addi	sp,sp,-48
    80003f8e:	f406                	sd	ra,40(sp)
    80003f90:	f022                	sd	s0,32(sp)
    80003f92:	ec26                	sd	s1,24(sp)
    80003f94:	e84a                	sd	s2,16(sp)
    80003f96:	e44e                	sd	s3,8(sp)
    80003f98:	1800                	addi	s0,sp,48
    80003f9a:	84aa                	mv	s1,a0
    80003f9c:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003f9e:	00021917          	auipc	s2,0x21
    80003fa2:	84a90913          	addi	s2,s2,-1974 # 800247e8 <log>
    80003fa6:	00004597          	auipc	a1,0x4
    80003faa:	57a58593          	addi	a1,a1,1402 # 80008520 <etext+0x520>
    80003fae:	854a                	mv	a0,s2
    80003fb0:	bf9fc0ef          	jal	80000ba8 <initlock>
  log.start = sb->logstart;
    80003fb4:	0149a583          	lw	a1,20(s3)
    80003fb8:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80003fbc:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80003fc0:	8526                	mv	a0,s1
    80003fc2:	f3dfe0ef          	jal	80002efe <bread>
  log.lh.n = lh->n;
    80003fc6:	4d30                	lw	a2,88(a0)
    80003fc8:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    80003fcc:	00c05f63          	blez	a2,80003fea <initlog+0x5e>
    80003fd0:	87aa                	mv	a5,a0
    80003fd2:	00021717          	auipc	a4,0x21
    80003fd6:	84670713          	addi	a4,a4,-1978 # 80024818 <log+0x30>
    80003fda:	060a                	slli	a2,a2,0x2
    80003fdc:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003fde:	4ff4                	lw	a3,92(a5)
    80003fe0:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003fe2:	0791                	addi	a5,a5,4
    80003fe4:	0711                	addi	a4,a4,4
    80003fe6:	fec79ce3          	bne	a5,a2,80003fde <initlog+0x52>
  brelse(buf);
    80003fea:	81cff0ef          	jal	80003006 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003fee:	4505                	li	a0,1
    80003ff0:	ed1ff0ef          	jal	80003ec0 <install_trans>
  log.lh.n = 0;
    80003ff4:	00021797          	auipc	a5,0x21
    80003ff8:	8207a023          	sw	zero,-2016(a5) # 80024814 <log+0x2c>
  write_head(); // clear the log
    80003ffc:	e67ff0ef          	jal	80003e62 <write_head>
}
    80004000:	70a2                	ld	ra,40(sp)
    80004002:	7402                	ld	s0,32(sp)
    80004004:	64e2                	ld	s1,24(sp)
    80004006:	6942                	ld	s2,16(sp)
    80004008:	69a2                	ld	s3,8(sp)
    8000400a:	6145                	addi	sp,sp,48
    8000400c:	8082                	ret

000000008000400e <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    8000400e:	1101                	addi	sp,sp,-32
    80004010:	ec06                	sd	ra,24(sp)
    80004012:	e822                	sd	s0,16(sp)
    80004014:	e426                	sd	s1,8(sp)
    80004016:	e04a                	sd	s2,0(sp)
    80004018:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    8000401a:	00020517          	auipc	a0,0x20
    8000401e:	7ce50513          	addi	a0,a0,1998 # 800247e8 <log>
    80004022:	c07fc0ef          	jal	80000c28 <acquire>
  while (1) {
    if (log.committing) {
    80004026:	00020497          	auipc	s1,0x20
    8000402a:	7c248493          	addi	s1,s1,1986 # 800247e8 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    8000402e:	4979                	li	s2,30
    80004030:	a821                	j	80004048 <begin_op+0x3a>
      sleep_prepare(&log);
    80004032:	8526                	mv	a0,s1
    80004034:	f83fd0ef          	jal	80001fb6 <sleep_prepare>
      release(&log.lock);
    80004038:	8526                	mv	a0,s1
    8000403a:	c77fc0ef          	jal	80000cb0 <release>
      sleep();
    8000403e:	fb5fd0ef          	jal	80001ff2 <sleep>
      acquire(&log.lock);
    80004042:	8526                	mv	a0,s1
    80004044:	be5fc0ef          	jal	80000c28 <acquire>
    if (log.committing) {
    80004048:	509c                	lw	a5,32(s1)
    8000404a:	f7e5                	bnez	a5,80004032 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    8000404c:	4cd8                	lw	a4,28(s1)
    8000404e:	2705                	addiw	a4,a4,1
    80004050:	0027179b          	slliw	a5,a4,0x2
    80004054:	9fb9                	addw	a5,a5,a4
    80004056:	0017979b          	slliw	a5,a5,0x1
    8000405a:	54d4                	lw	a3,44(s1)
    8000405c:	9fb5                	addw	a5,a5,a3
    8000405e:	00f95e63          	bge	s2,a5,8000407a <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    80004062:	8526                	mv	a0,s1
    80004064:	f53fd0ef          	jal	80001fb6 <sleep_prepare>
      release(&log.lock);
    80004068:	8526                	mv	a0,s1
    8000406a:	c47fc0ef          	jal	80000cb0 <release>
      sleep();
    8000406e:	f85fd0ef          	jal	80001ff2 <sleep>
      acquire(&log.lock);
    80004072:	8526                	mv	a0,s1
    80004074:	bb5fc0ef          	jal	80000c28 <acquire>
    80004078:	bfc1                	j	80004048 <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    8000407a:	00020797          	auipc	a5,0x20
    8000407e:	78e7a523          	sw	a4,1930(a5) # 80024804 <log+0x1c>
      release(&log.lock);
    80004082:	00020517          	auipc	a0,0x20
    80004086:	76650513          	addi	a0,a0,1894 # 800247e8 <log>
    8000408a:	c27fc0ef          	jal	80000cb0 <release>
      break;
    }
  }
}
    8000408e:	60e2                	ld	ra,24(sp)
    80004090:	6442                	ld	s0,16(sp)
    80004092:	64a2                	ld	s1,8(sp)
    80004094:	6902                	ld	s2,0(sp)
    80004096:	6105                	addi	sp,sp,32
    80004098:	8082                	ret

000000008000409a <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    8000409a:	7139                	addi	sp,sp,-64
    8000409c:	fc06                	sd	ra,56(sp)
    8000409e:	f822                	sd	s0,48(sp)
    800040a0:	f426                	sd	s1,40(sp)
    800040a2:	f04a                	sd	s2,32(sp)
    800040a4:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    800040a6:	00020497          	auipc	s1,0x20
    800040aa:	74248493          	addi	s1,s1,1858 # 800247e8 <log>
    800040ae:	8526                	mv	a0,s1
    800040b0:	b79fc0ef          	jal	80000c28 <acquire>
  log.outstanding -= 1;
    800040b4:	4cdc                	lw	a5,28(s1)
    800040b6:	37fd                	addiw	a5,a5,-1
    800040b8:	893e                	mv	s2,a5
    800040ba:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    800040bc:	509c                	lw	a5,32(s1)
    800040be:	e3b1                	bnez	a5,80004102 <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    800040c0:	04091a63          	bnez	s2,80004114 <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    800040c4:	00020497          	auipc	s1,0x20
    800040c8:	72448493          	addi	s1,s1,1828 # 800247e8 <log>
    800040cc:	4785                	li	a5,1
    800040ce:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    800040d0:	8526                	mv	a0,s1
    800040d2:	bdffc0ef          	jal	80000cb0 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    800040d6:	54dc                	lw	a5,44(s1)
    800040d8:	06f04063          	bgtz	a5,80004138 <end_op+0x9e>
    acquire(&log.lock);
    800040dc:	00020497          	auipc	s1,0x20
    800040e0:	70c48493          	addi	s1,s1,1804 # 800247e8 <log>
    800040e4:	8526                	mv	a0,s1
    800040e6:	b43fc0ef          	jal	80000c28 <acquire>
    log.committing = 0;
    800040ea:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    800040ee:	549c                	lw	a5,40(s1)
    800040f0:	2785                	addiw	a5,a5,1
    800040f2:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    800040f4:	8526                	mv	a0,s1
    800040f6:	f2dfd0ef          	jal	80002022 <wakeup>
    release(&log.lock);
    800040fa:	8526                	mv	a0,s1
    800040fc:	bb5fc0ef          	jal	80000cb0 <release>
}
    80004100:	a035                	j	8000412c <end_op+0x92>
    80004102:	ec4e                	sd	s3,24(sp)
    80004104:	e852                	sd	s4,16(sp)
    80004106:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80004108:	00004517          	auipc	a0,0x4
    8000410c:	42050513          	addi	a0,a0,1056 # 80008528 <etext+0x528>
    80004110:	f24fc0ef          	jal	80000834 <panic>
    wakeup(&log);
    80004114:	00020517          	auipc	a0,0x20
    80004118:	6d450513          	addi	a0,a0,1748 # 800247e8 <log>
    8000411c:	f07fd0ef          	jal	80002022 <wakeup>
  release(&log.lock);
    80004120:	00020517          	auipc	a0,0x20
    80004124:	6c850513          	addi	a0,a0,1736 # 800247e8 <log>
    80004128:	b89fc0ef          	jal	80000cb0 <release>
}
    8000412c:	70e2                	ld	ra,56(sp)
    8000412e:	7442                	ld	s0,48(sp)
    80004130:	74a2                	ld	s1,40(sp)
    80004132:	7902                	ld	s2,32(sp)
    80004134:	6121                	addi	sp,sp,64
    80004136:	8082                	ret
    80004138:	ec4e                	sd	s3,24(sp)
    8000413a:	e852                	sd	s4,16(sp)
    8000413c:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    8000413e:	00020a97          	auipc	s5,0x20
    80004142:	6daa8a93          	addi	s5,s5,1754 # 80024818 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    80004146:	00020a17          	auipc	s4,0x20
    8000414a:	6a2a0a13          	addi	s4,s4,1698 # 800247e8 <log>
    8000414e:	018a2583          	lw	a1,24(s4)
    80004152:	012585bb          	addw	a1,a1,s2
    80004156:	2585                	addiw	a1,a1,1
    80004158:	024a2503          	lw	a0,36(s4)
    8000415c:	da3fe0ef          	jal	80002efe <bread>
    80004160:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80004162:	000aa583          	lw	a1,0(s5)
    80004166:	024a2503          	lw	a0,36(s4)
    8000416a:	d95fe0ef          	jal	80002efe <bread>
    8000416e:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004170:	40000613          	li	a2,1024
    80004174:	05850593          	addi	a1,a0,88
    80004178:	05848513          	addi	a0,s1,88
    8000417c:	bcdfc0ef          	jal	80000d48 <memmove>
    bwrite(to); // write the log
    80004180:	8526                	mv	a0,s1
    80004182:	e53fe0ef          	jal	80002fd4 <bwrite>
    brelse(from);
    80004186:	854e                	mv	a0,s3
    80004188:	e7ffe0ef          	jal	80003006 <brelse>
    brelse(to);
    8000418c:	8526                	mv	a0,s1
    8000418e:	e79fe0ef          	jal	80003006 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004192:	2905                	addiw	s2,s2,1
    80004194:	0a91                	addi	s5,s5,4
    80004196:	02ca2783          	lw	a5,44(s4)
    8000419a:	faf94ae3          	blt	s2,a5,8000414e <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    8000419e:	cc5ff0ef          	jal	80003e62 <write_head>
    install_trans(0); // Now install writes to home locations
    800041a2:	4501                	li	a0,0
    800041a4:	d1dff0ef          	jal	80003ec0 <install_trans>
    log.lh.n = 0;
    800041a8:	00020797          	auipc	a5,0x20
    800041ac:	6607a623          	sw	zero,1644(a5) # 80024814 <log+0x2c>
    write_head(); // Erase the transaction from the log
    800041b0:	cb3ff0ef          	jal	80003e62 <write_head>
    800041b4:	69e2                	ld	s3,24(sp)
    800041b6:	6a42                	ld	s4,16(sp)
    800041b8:	6aa2                	ld	s5,8(sp)
    800041ba:	b70d                	j	800040dc <end_op+0x42>

00000000800041bc <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    800041bc:	1101                	addi	sp,sp,-32
    800041be:	ec06                	sd	ra,24(sp)
    800041c0:	e822                	sd	s0,16(sp)
    800041c2:	e426                	sd	s1,8(sp)
    800041c4:	1000                	addi	s0,sp,32
    800041c6:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    800041c8:	00020517          	auipc	a0,0x20
    800041cc:	62050513          	addi	a0,a0,1568 # 800247e8 <log>
    800041d0:	a59fc0ef          	jal	80000c28 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    800041d4:	00020617          	auipc	a2,0x20
    800041d8:	64062603          	lw	a2,1600(a2) # 80024814 <log+0x2c>
    800041dc:	47f5                	li	a5,29
    800041de:	04c7cd63          	blt	a5,a2,80004238 <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    800041e2:	00020797          	auipc	a5,0x20
    800041e6:	6227a783          	lw	a5,1570(a5) # 80024804 <log+0x1c>
    800041ea:	04f05d63          	blez	a5,80004244 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800041ee:	4781                	li	a5,0
    800041f0:	06c05063          	blez	a2,80004250 <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    800041f4:	44cc                	lw	a1,12(s1)
    800041f6:	00020717          	auipc	a4,0x20
    800041fa:	62270713          	addi	a4,a4,1570 # 80024818 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    800041fe:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    80004200:	4314                	lw	a3,0(a4)
    80004202:	04b68763          	beq	a3,a1,80004250 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    80004206:	2785                	addiw	a5,a5,1
    80004208:	0711                	addi	a4,a4,4
    8000420a:	fef61be3          	bne	a2,a5,80004200 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    8000420e:	060a                	slli	a2,a2,0x2
    80004210:	02060613          	addi	a2,a2,32
    80004214:	00020797          	auipc	a5,0x20
    80004218:	5d478793          	addi	a5,a5,1492 # 800247e8 <log>
    8000421c:	97b2                	add	a5,a5,a2
    8000421e:	44d8                	lw	a4,12(s1)
    80004220:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80004222:	8526                	mv	a0,s1
    80004224:	e67fe0ef          	jal	8000308a <bpin>
    log.lh.n++;
    80004228:	00020717          	auipc	a4,0x20
    8000422c:	5c070713          	addi	a4,a4,1472 # 800247e8 <log>
    80004230:	575c                	lw	a5,44(a4)
    80004232:	2785                	addiw	a5,a5,1
    80004234:	d75c                	sw	a5,44(a4)
    80004236:	a815                	j	8000426a <log_write+0xae>
    panic("too big a transaction");
    80004238:	00004517          	auipc	a0,0x4
    8000423c:	30050513          	addi	a0,a0,768 # 80008538 <etext+0x538>
    80004240:	df4fc0ef          	jal	80000834 <panic>
    panic("log_write outside of trans");
    80004244:	00004517          	auipc	a0,0x4
    80004248:	30c50513          	addi	a0,a0,780 # 80008550 <etext+0x550>
    8000424c:	de8fc0ef          	jal	80000834 <panic>
  log.lh.block[i] = b->blockno;
    80004250:	00279693          	slli	a3,a5,0x2
    80004254:	02068693          	addi	a3,a3,32
    80004258:	00020717          	auipc	a4,0x20
    8000425c:	59070713          	addi	a4,a4,1424 # 800247e8 <log>
    80004260:	9736                	add	a4,a4,a3
    80004262:	44d4                	lw	a3,12(s1)
    80004264:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    80004266:	faf60ee3          	beq	a2,a5,80004222 <log_write+0x66>
  }
  release(&log.lock);
    8000426a:	00020517          	auipc	a0,0x20
    8000426e:	57e50513          	addi	a0,a0,1406 # 800247e8 <log>
    80004272:	a3ffc0ef          	jal	80000cb0 <release>
}
    80004276:	60e2                	ld	ra,24(sp)
    80004278:	6442                	ld	s0,16(sp)
    8000427a:	64a2                	ld	s1,8(sp)
    8000427c:	6105                	addi	sp,sp,32
    8000427e:	8082                	ret

0000000080004280 <sys_sync>:

uint64
sys_sync(void)
{
    80004280:	1101                	addi	sp,sp,-32
    80004282:	ec06                	sd	ra,24(sp)
    80004284:	e822                	sd	s0,16(sp)
    80004286:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004288:	00020517          	auipc	a0,0x20
    8000428c:	56050513          	addi	a0,a0,1376 # 800247e8 <log>
    80004290:	999fc0ef          	jal	80000c28 <acquire>
  if (log.committing || log.outstanding > 0) {
    80004294:	00020797          	auipc	a5,0x20
    80004298:	5747a783          	lw	a5,1396(a5) # 80024808 <log+0x20>
    8000429c:	e799                	bnez	a5,800042aa <sys_sync+0x2a>
    8000429e:	00020797          	auipc	a5,0x20
    800042a2:	5667a783          	lw	a5,1382(a5) # 80024804 <log+0x1c>
    800042a6:	02f05c63          	blez	a5,800042de <sys_sync+0x5e>
    800042aa:	e426                	sd	s1,8(sp)
    800042ac:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    800042ae:	00020917          	auipc	s2,0x20
    800042b2:	56292903          	lw	s2,1378(s2) # 80024810 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    800042b6:	00020497          	auipc	s1,0x20
    800042ba:	53248493          	addi	s1,s1,1330 # 800247e8 <log>
    800042be:	8526                	mv	a0,s1
    800042c0:	cf7fd0ef          	jal	80001fb6 <sleep_prepare>
      release(&log.lock);
    800042c4:	8526                	mv	a0,s1
    800042c6:	9ebfc0ef          	jal	80000cb0 <release>
      sleep();
    800042ca:	d29fd0ef          	jal	80001ff2 <sleep>
      acquire(&log.lock);
    800042ce:	8526                	mv	a0,s1
    800042d0:	959fc0ef          	jal	80000c28 <acquire>
    while (log.ncommit < n) {
    800042d4:	549c                	lw	a5,40(s1)
    800042d6:	fef954e3          	bge	s2,a5,800042be <sys_sync+0x3e>
    800042da:	64a2                	ld	s1,8(sp)
    800042dc:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    800042de:	00020517          	auipc	a0,0x20
    800042e2:	50a50513          	addi	a0,a0,1290 # 800247e8 <log>
    800042e6:	9cbfc0ef          	jal	80000cb0 <release>
  return 0;
}
    800042ea:	4501                	li	a0,0
    800042ec:	60e2                	ld	ra,24(sp)
    800042ee:	6442                	ld	s0,16(sp)
    800042f0:	6105                	addi	sp,sp,32
    800042f2:	8082                	ret

00000000800042f4 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800042f4:	1101                	addi	sp,sp,-32
    800042f6:	ec06                	sd	ra,24(sp)
    800042f8:	e822                	sd	s0,16(sp)
    800042fa:	e426                	sd	s1,8(sp)
    800042fc:	e04a                	sd	s2,0(sp)
    800042fe:	1000                	addi	s0,sp,32
    80004300:	84aa                	mv	s1,a0
    80004302:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004304:	00004597          	auipc	a1,0x4
    80004308:	26c58593          	addi	a1,a1,620 # 80008570 <etext+0x570>
    8000430c:	0521                	addi	a0,a0,8
    8000430e:	89bfc0ef          	jal	80000ba8 <initlock>
  lk->name = name;
    80004312:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004316:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000431a:	0204a423          	sw	zero,40(s1)
}
    8000431e:	60e2                	ld	ra,24(sp)
    80004320:	6442                	ld	s0,16(sp)
    80004322:	64a2                	ld	s1,8(sp)
    80004324:	6902                	ld	s2,0(sp)
    80004326:	6105                	addi	sp,sp,32
    80004328:	8082                	ret

000000008000432a <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    8000432a:	1101                	addi	sp,sp,-32
    8000432c:	ec06                	sd	ra,24(sp)
    8000432e:	e822                	sd	s0,16(sp)
    80004330:	e426                	sd	s1,8(sp)
    80004332:	e04a                	sd	s2,0(sp)
    80004334:	1000                	addi	s0,sp,32
    80004336:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004338:	00850913          	addi	s2,a0,8
    8000433c:	854a                	mv	a0,s2
    8000433e:	8ebfc0ef          	jal	80000c28 <acquire>
  while (lk->locked) {
    80004342:	409c                	lw	a5,0(s1)
    80004344:	cf91                	beqz	a5,80004360 <acquiresleep+0x36>
    sleep_prepare(lk);
    80004346:	8526                	mv	a0,s1
    80004348:	c6ffd0ef          	jal	80001fb6 <sleep_prepare>
    release(&lk->lk);
    8000434c:	854a                	mv	a0,s2
    8000434e:	963fc0ef          	jal	80000cb0 <release>
    sleep();
    80004352:	ca1fd0ef          	jal	80001ff2 <sleep>
    acquire(&lk->lk);
    80004356:	854a                	mv	a0,s2
    80004358:	8d1fc0ef          	jal	80000c28 <acquire>
  while (lk->locked) {
    8000435c:	409c                	lw	a5,0(s1)
    8000435e:	f7e5                	bnez	a5,80004346 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80004360:	4785                	li	a5,1
    80004362:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004364:	de8fd0ef          	jal	8000194c <myproc>
    80004368:	595c                	lw	a5,52(a0)
    8000436a:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    8000436c:	854a                	mv	a0,s2
    8000436e:	943fc0ef          	jal	80000cb0 <release>
}
    80004372:	60e2                	ld	ra,24(sp)
    80004374:	6442                	ld	s0,16(sp)
    80004376:	64a2                	ld	s1,8(sp)
    80004378:	6902                	ld	s2,0(sp)
    8000437a:	6105                	addi	sp,sp,32
    8000437c:	8082                	ret

000000008000437e <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    8000437e:	1101                	addi	sp,sp,-32
    80004380:	ec06                	sd	ra,24(sp)
    80004382:	e822                	sd	s0,16(sp)
    80004384:	e426                	sd	s1,8(sp)
    80004386:	e04a                	sd	s2,0(sp)
    80004388:	1000                	addi	s0,sp,32
    8000438a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000438c:	00850913          	addi	s2,a0,8
    80004390:	854a                	mv	a0,s2
    80004392:	897fc0ef          	jal	80000c28 <acquire>
  lk->locked = 0;
    80004396:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000439a:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    8000439e:	8526                	mv	a0,s1
    800043a0:	c83fd0ef          	jal	80002022 <wakeup>
  release(&lk->lk);
    800043a4:	854a                	mv	a0,s2
    800043a6:	90bfc0ef          	jal	80000cb0 <release>
}
    800043aa:	60e2                	ld	ra,24(sp)
    800043ac:	6442                	ld	s0,16(sp)
    800043ae:	64a2                	ld	s1,8(sp)
    800043b0:	6902                	ld	s2,0(sp)
    800043b2:	6105                	addi	sp,sp,32
    800043b4:	8082                	ret

00000000800043b6 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800043b6:	7179                	addi	sp,sp,-48
    800043b8:	f406                	sd	ra,40(sp)
    800043ba:	f022                	sd	s0,32(sp)
    800043bc:	ec26                	sd	s1,24(sp)
    800043be:	e84a                	sd	s2,16(sp)
    800043c0:	1800                	addi	s0,sp,48
    800043c2:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    800043c4:	00850913          	addi	s2,a0,8
    800043c8:	854a                	mv	a0,s2
    800043ca:	85ffc0ef          	jal	80000c28 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800043ce:	409c                	lw	a5,0(s1)
    800043d0:	ef81                	bnez	a5,800043e8 <holdingsleep+0x32>
    800043d2:	4481                	li	s1,0
  release(&lk->lk);
    800043d4:	854a                	mv	a0,s2
    800043d6:	8dbfc0ef          	jal	80000cb0 <release>
  return r;
}
    800043da:	8526                	mv	a0,s1
    800043dc:	70a2                	ld	ra,40(sp)
    800043de:	7402                	ld	s0,32(sp)
    800043e0:	64e2                	ld	s1,24(sp)
    800043e2:	6942                	ld	s2,16(sp)
    800043e4:	6145                	addi	sp,sp,48
    800043e6:	8082                	ret
    800043e8:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800043ea:	0284a983          	lw	s3,40(s1)
    800043ee:	d5efd0ef          	jal	8000194c <myproc>
    800043f2:	5944                	lw	s1,52(a0)
    800043f4:	413484b3          	sub	s1,s1,s3
    800043f8:	0014b493          	seqz	s1,s1
    800043fc:	69a2                	ld	s3,8(sp)
    800043fe:	bfd9                	j	800043d4 <holdingsleep+0x1e>

0000000080004400 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004400:	1141                	addi	sp,sp,-16
    80004402:	e406                	sd	ra,8(sp)
    80004404:	e022                	sd	s0,0(sp)
    80004406:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004408:	00004597          	auipc	a1,0x4
    8000440c:	17858593          	addi	a1,a1,376 # 80008580 <etext+0x580>
    80004410:	00020517          	auipc	a0,0x20
    80004414:	52050513          	addi	a0,a0,1312 # 80024930 <ftable>
    80004418:	f90fc0ef          	jal	80000ba8 <initlock>
}
    8000441c:	60a2                	ld	ra,8(sp)
    8000441e:	6402                	ld	s0,0(sp)
    80004420:	0141                	addi	sp,sp,16
    80004422:	8082                	ret

0000000080004424 <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    80004424:	1101                	addi	sp,sp,-32
    80004426:	ec06                	sd	ra,24(sp)
    80004428:	e822                	sd	s0,16(sp)
    8000442a:	e426                	sd	s1,8(sp)
    8000442c:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    8000442e:	00020517          	auipc	a0,0x20
    80004432:	50250513          	addi	a0,a0,1282 # 80024930 <ftable>
    80004436:	ff2fc0ef          	jal	80000c28 <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    8000443a:	00020497          	auipc	s1,0x20
    8000443e:	50e48493          	addi	s1,s1,1294 # 80024948 <ftable+0x18>
    80004442:	00021717          	auipc	a4,0x21
    80004446:	4a670713          	addi	a4,a4,1190 # 800258e8 <disk>
    if (f->ref == 0) {
    8000444a:	40dc                	lw	a5,4(s1)
    8000444c:	cf89                	beqz	a5,80004466 <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    8000444e:	02848493          	addi	s1,s1,40
    80004452:	fee49ce3          	bne	s1,a4,8000444a <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004456:	00020517          	auipc	a0,0x20
    8000445a:	4da50513          	addi	a0,a0,1242 # 80024930 <ftable>
    8000445e:	853fc0ef          	jal	80000cb0 <release>
  return 0;
    80004462:	4481                	li	s1,0
    80004464:	a809                	j	80004476 <filealloc+0x52>
      f->ref = 1;
    80004466:	4785                	li	a5,1
    80004468:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000446a:	00020517          	auipc	a0,0x20
    8000446e:	4c650513          	addi	a0,a0,1222 # 80024930 <ftable>
    80004472:	83ffc0ef          	jal	80000cb0 <release>
}
    80004476:	8526                	mv	a0,s1
    80004478:	60e2                	ld	ra,24(sp)
    8000447a:	6442                	ld	s0,16(sp)
    8000447c:	64a2                	ld	s1,8(sp)
    8000447e:	6105                	addi	sp,sp,32
    80004480:	8082                	ret

0000000080004482 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    80004482:	1101                	addi	sp,sp,-32
    80004484:	ec06                	sd	ra,24(sp)
    80004486:	e822                	sd	s0,16(sp)
    80004488:	e426                	sd	s1,8(sp)
    8000448a:	1000                	addi	s0,sp,32
    8000448c:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    8000448e:	00020517          	auipc	a0,0x20
    80004492:	4a250513          	addi	a0,a0,1186 # 80024930 <ftable>
    80004496:	f92fc0ef          	jal	80000c28 <acquire>
  if (f->ref < 1)
    8000449a:	40dc                	lw	a5,4(s1)
    8000449c:	02f05063          	blez	a5,800044bc <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800044a0:	2785                	addiw	a5,a5,1
    800044a2:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800044a4:	00020517          	auipc	a0,0x20
    800044a8:	48c50513          	addi	a0,a0,1164 # 80024930 <ftable>
    800044ac:	805fc0ef          	jal	80000cb0 <release>
  return f;
}
    800044b0:	8526                	mv	a0,s1
    800044b2:	60e2                	ld	ra,24(sp)
    800044b4:	6442                	ld	s0,16(sp)
    800044b6:	64a2                	ld	s1,8(sp)
    800044b8:	6105                	addi	sp,sp,32
    800044ba:	8082                	ret
    panic("filedup");
    800044bc:	00004517          	auipc	a0,0x4
    800044c0:	0cc50513          	addi	a0,a0,204 # 80008588 <etext+0x588>
    800044c4:	b70fc0ef          	jal	80000834 <panic>

00000000800044c8 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800044c8:	7139                	addi	sp,sp,-64
    800044ca:	fc06                	sd	ra,56(sp)
    800044cc:	f822                	sd	s0,48(sp)
    800044ce:	f426                	sd	s1,40(sp)
    800044d0:	0080                	addi	s0,sp,64
    800044d2:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800044d4:	00020517          	auipc	a0,0x20
    800044d8:	45c50513          	addi	a0,a0,1116 # 80024930 <ftable>
    800044dc:	f4cfc0ef          	jal	80000c28 <acquire>
  if (f->ref < 1)
    800044e0:	40dc                	lw	a5,4(s1)
    800044e2:	04f05a63          	blez	a5,80004536 <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    800044e6:	37fd                	addiw	a5,a5,-1
    800044e8:	c0dc                	sw	a5,4(s1)
    800044ea:	06f04063          	bgtz	a5,8000454a <fileclose+0x82>
    800044ee:	f04a                	sd	s2,32(sp)
    800044f0:	ec4e                	sd	s3,24(sp)
    800044f2:	e852                	sd	s4,16(sp)
    800044f4:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800044f6:	0004a903          	lw	s2,0(s1)
    800044fa:	0094c783          	lbu	a5,9(s1)
    800044fe:	89be                	mv	s3,a5
    80004500:	689c                	ld	a5,16(s1)
    80004502:	8a3e                	mv	s4,a5
    80004504:	6c9c                	ld	a5,24(s1)
    80004506:	8abe                	mv	s5,a5
  f->ref = 0;
    80004508:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000450c:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004510:	00020517          	auipc	a0,0x20
    80004514:	42050513          	addi	a0,a0,1056 # 80024930 <ftable>
    80004518:	f98fc0ef          	jal	80000cb0 <release>

  if (ff.type == FD_PIPE) {
    8000451c:	4785                	li	a5,1
    8000451e:	04f90163          	beq	s2,a5,80004560 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    80004522:	ffe9079b          	addiw	a5,s2,-2
    80004526:	4705                	li	a4,1
    80004528:	04f77563          	bgeu	a4,a5,80004572 <fileclose+0xaa>
    8000452c:	7902                	ld	s2,32(sp)
    8000452e:	69e2                	ld	s3,24(sp)
    80004530:	6a42                	ld	s4,16(sp)
    80004532:	6aa2                	ld	s5,8(sp)
    80004534:	a00d                	j	80004556 <fileclose+0x8e>
    80004536:	f04a                	sd	s2,32(sp)
    80004538:	ec4e                	sd	s3,24(sp)
    8000453a:	e852                	sd	s4,16(sp)
    8000453c:	e456                	sd	s5,8(sp)
    panic("fileclose");
    8000453e:	00004517          	auipc	a0,0x4
    80004542:	05250513          	addi	a0,a0,82 # 80008590 <etext+0x590>
    80004546:	aeefc0ef          	jal	80000834 <panic>
    release(&ftable.lock);
    8000454a:	00020517          	auipc	a0,0x20
    8000454e:	3e650513          	addi	a0,a0,998 # 80024930 <ftable>
    80004552:	f5efc0ef          	jal	80000cb0 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004556:	70e2                	ld	ra,56(sp)
    80004558:	7442                	ld	s0,48(sp)
    8000455a:	74a2                	ld	s1,40(sp)
    8000455c:	6121                	addi	sp,sp,64
    8000455e:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004560:	85ce                	mv	a1,s3
    80004562:	8552                	mv	a0,s4
    80004564:	45c000ef          	jal	800049c0 <pipeclose>
    80004568:	7902                	ld	s2,32(sp)
    8000456a:	69e2                	ld	s3,24(sp)
    8000456c:	6a42                	ld	s4,16(sp)
    8000456e:	6aa2                	ld	s5,8(sp)
    80004570:	b7dd                	j	80004556 <fileclose+0x8e>
    begin_op();
    80004572:	a9dff0ef          	jal	8000400e <begin_op>
    iput(ff.ip);
    80004576:	8556                	mv	a0,s5
    80004578:	9a0ff0ef          	jal	80003718 <iput>
    end_op();
    8000457c:	b1fff0ef          	jal	8000409a <end_op>
    80004580:	7902                	ld	s2,32(sp)
    80004582:	69e2                	ld	s3,24(sp)
    80004584:	6a42                	ld	s4,16(sp)
    80004586:	6aa2                	ld	s5,8(sp)
    80004588:	b7f9                	j	80004556 <fileclose+0x8e>

000000008000458a <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    8000458a:	715d                	addi	sp,sp,-80
    8000458c:	e486                	sd	ra,72(sp)
    8000458e:	e0a2                	sd	s0,64(sp)
    80004590:	fc26                	sd	s1,56(sp)
    80004592:	f052                	sd	s4,32(sp)
    80004594:	0880                	addi	s0,sp,80
    80004596:	84aa                	mv	s1,a0
    80004598:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    8000459a:	bb2fd0ef          	jal	8000194c <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    8000459e:	409c                	lw	a5,0(s1)
    800045a0:	37f9                	addiw	a5,a5,-2
    800045a2:	4705                	li	a4,1
    800045a4:	04f76963          	bltu	a4,a5,800045f6 <filestat+0x6c>
    800045a8:	f84a                	sd	s2,48(sp)
    800045aa:	f44e                	sd	s3,40(sp)
    800045ac:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    800045ae:	fb840993          	addi	s3,s0,-72
    800045b2:	4661                	li	a2,24
    800045b4:	4581                	li	a1,0
    800045b6:	854e                	mv	a0,s3
    800045b8:	f30fc0ef          	jal	80000ce8 <memset>
    ilock(f->ip);
    800045bc:	6c88                	ld	a0,24(s1)
    800045be:	fd9fe0ef          	jal	80003596 <ilock>
    stati(f->ip, &st);
    800045c2:	85ce                	mv	a1,s3
    800045c4:	6c88                	ld	a0,24(s1)
    800045c6:	b7cff0ef          	jal	80003942 <stati>
    iunlock(f->ip);
    800045ca:	6c88                	ld	a0,24(s1)
    800045cc:	878ff0ef          	jal	80003644 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    800045d0:	4761                	li	a4,24
    800045d2:	86ce                	mv	a3,s3
    800045d4:	8652                	mv	a2,s4
    800045d6:	04893583          	ld	a1,72(s2)
    800045da:	05093503          	ld	a0,80(s2)
    800045de:	fa9fc0ef          	jal	80001586 <copyout>
    800045e2:	41f5551b          	sraiw	a0,a0,0x1f
    800045e6:	7942                	ld	s2,48(sp)
    800045e8:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800045ea:	60a6                	ld	ra,72(sp)
    800045ec:	6406                	ld	s0,64(sp)
    800045ee:	74e2                	ld	s1,56(sp)
    800045f0:	7a02                	ld	s4,32(sp)
    800045f2:	6161                	addi	sp,sp,80
    800045f4:	8082                	ret
  return -1;
    800045f6:	557d                	li	a0,-1
    800045f8:	bfcd                	j	800045ea <filestat+0x60>

00000000800045fa <fileinfo>:

/* MODULE 3: File Descriptor Info */
int
fileinfo(struct file *f, uint64 addr)
{
    800045fa:	7139                	addi	sp,sp,-64
    800045fc:	fc06                	sd	ra,56(sp)
    800045fe:	f822                	sd	s0,48(sp)
    80004600:	f426                	sd	s1,40(sp)
    80004602:	f04a                	sd	s2,32(sp)
    80004604:	0080                	addi	s0,sp,64
    80004606:	84aa                	mv	s1,a0
    80004608:	892e                	mv	s2,a1
  struct proc *p = myproc();
    8000460a:	b42fd0ef          	jal	8000194c <myproc>
  struct fd_info kinfo;

  if (f == 0 || p == 0)
    8000460e:	cce9                	beqz	s1,800046e8 <fileinfo+0xee>
    80004610:	cd61                	beqz	a0,800046e8 <fileinfo+0xee>
    return -1;

  memset(&kinfo, 0, sizeof(kinfo));
    80004612:	02000613          	li	a2,32
    80004616:	4581                	li	a1,0
    80004618:	fc040513          	addi	a0,s0,-64
    8000461c:	eccfc0ef          	jal	80000ce8 <memset>

  acquire(&ftable.lock);
    80004620:	00020517          	auipc	a0,0x20
    80004624:	31050513          	addi	a0,a0,784 # 80024930 <ftable>
    80004628:	e00fc0ef          	jal	80000c28 <acquire>
  kinfo.ref = f->ref;
    8000462c:	40dc                	lw	a5,4(s1)
    8000462e:	fcf42223          	sw	a5,-60(s0)
  kinfo.readable = f->readable ? 1 : 0;
    80004632:	0084c783          	lbu	a5,8(s1)
    80004636:	00f037b3          	snez	a5,a5
    8000463a:	fcf42423          	sw	a5,-56(s0)
  kinfo.writable = f->writable ? 1 : 0;
    8000463e:	0094c783          	lbu	a5,9(s1)
    80004642:	00f037b3          	snez	a5,a5
    80004646:	fcf42623          	sw	a5,-52(s0)

  if (f->type == FD_PIPE) {
    8000464a:	409c                	lw	a5,0(s1)
    8000464c:	4705                	li	a4,1
    8000464e:	00e78b63          	beq	a5,a4,80004664 <fileinfo+0x6a>
    kinfo.offset = 0;
    kinfo.size = 0;
    kinfo.inum = 0;
    kinfo.major = 0;
    kinfo.minor = 0;
  } else if (f->type == FD_INODE) {
    80004652:	4709                	li	a4,2
    80004654:	04e78a63          	beq	a5,a4,800046a8 <fileinfo+0xae>
    kinfo.offset = f->off;
    if (f->ip) {
      kinfo.size = f->ip->size;
      kinfo.inum = f->ip->inum;
    }
  } else if (f->type == FD_DEVICE) {
    80004658:	470d                	li	a4,3
    8000465a:	06e78563          	beq	a5,a4,800046c4 <fileinfo+0xca>
    if (f->ip) {
      kinfo.inum = f->ip->inum;
      kinfo.minor = f->ip->minor;
    }
  } else {
    kinfo.type = FD_TYPE_NONE;
    8000465e:	fc042023          	sw	zero,-64(s0)
    80004662:	a829                	j	8000467c <fileinfo+0x82>
    kinfo.type = FD_TYPE_PIPE;
    80004664:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    80004668:	fc042823          	sw	zero,-48(s0)
    kinfo.size = 0;
    8000466c:	fc042a23          	sw	zero,-44(s0)
    kinfo.inum = 0;
    80004670:	fc042c23          	sw	zero,-40(s0)
    kinfo.major = 0;
    80004674:	fc041e23          	sh	zero,-36(s0)
    kinfo.minor = 0;
    80004678:	fc041f23          	sh	zero,-34(s0)
  }
  release(&ftable.lock);
    8000467c:	00020517          	auipc	a0,0x20
    80004680:	2b450513          	addi	a0,a0,692 # 80024930 <ftable>
    80004684:	e2cfc0ef          	jal	80000cb0 <release>

  if (either_copyout(1, addr, &kinfo, sizeof(kinfo)) < 0)
    80004688:	02000693          	li	a3,32
    8000468c:	fc040613          	addi	a2,s0,-64
    80004690:	85ca                	mv	a1,s2
    80004692:	4505                	li	a0,1
    80004694:	cd1fd0ef          	jal	80002364 <either_copyout>
    80004698:	41f5551b          	sraiw	a0,a0,0x1f
    return -1;

  return 0;
}
    8000469c:	70e2                	ld	ra,56(sp)
    8000469e:	7442                	ld	s0,48(sp)
    800046a0:	74a2                	ld	s1,40(sp)
    800046a2:	7902                	ld	s2,32(sp)
    800046a4:	6121                	addi	sp,sp,64
    800046a6:	8082                	ret
    kinfo.type = FD_TYPE_INODE;
    800046a8:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = f->off;
    800046ac:	509c                	lw	a5,32(s1)
    800046ae:	fcf42823          	sw	a5,-48(s0)
    if (f->ip) {
    800046b2:	6c9c                	ld	a5,24(s1)
    800046b4:	d7e1                	beqz	a5,8000467c <fileinfo+0x82>
      kinfo.size = f->ip->size;
    800046b6:	47f8                	lw	a4,76(a5)
    800046b8:	fce42a23          	sw	a4,-44(s0)
      kinfo.inum = f->ip->inum;
    800046bc:	43dc                	lw	a5,4(a5)
    800046be:	fcf42c23          	sw	a5,-40(s0)
    800046c2:	bf6d                	j	8000467c <fileinfo+0x82>
    kinfo.type = FD_TYPE_DEVICE;
    800046c4:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    800046c8:	fc042823          	sw	zero,-48(s0)
    kinfo.major = f->major;
    800046cc:	0244d783          	lhu	a5,36(s1)
    800046d0:	fcf41e23          	sh	a5,-36(s0)
    if (f->ip) {
    800046d4:	6c9c                	ld	a5,24(s1)
    800046d6:	d3dd                	beqz	a5,8000467c <fileinfo+0x82>
      kinfo.inum = f->ip->inum;
    800046d8:	43d8                	lw	a4,4(a5)
    800046da:	fce42c23          	sw	a4,-40(s0)
      kinfo.minor = f->ip->minor;
    800046de:	0487d783          	lhu	a5,72(a5)
    800046e2:	fcf41f23          	sh	a5,-34(s0)
    800046e6:	bf59                	j	8000467c <fileinfo+0x82>
    return -1;
    800046e8:	557d                	li	a0,-1
    800046ea:	bf4d                	j	8000469c <fileinfo+0xa2>

00000000800046ec <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800046ec:	7179                	addi	sp,sp,-48
    800046ee:	f406                	sd	ra,40(sp)
    800046f0:	f022                	sd	s0,32(sp)
    800046f2:	e84a                	sd	s2,16(sp)
    800046f4:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    800046f6:	00854783          	lbu	a5,8(a0)
    800046fa:	c3dd                	beqz	a5,800047a0 <fileread+0xb4>
    800046fc:	ec26                	sd	s1,24(sp)
    800046fe:	e44e                	sd	s3,8(sp)
    80004700:	84aa                	mv	s1,a0
    80004702:	892e                	mv	s2,a1
    80004704:	89b2                	mv	s3,a2
    80004706:	01f6579b          	srliw	a5,a2,0x1f
    8000470a:	ebc9                	bnez	a5,8000479c <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    8000470c:	411c                	lw	a5,0(a0)
    8000470e:	4705                	li	a4,1
    80004710:	04e78363          	beq	a5,a4,80004756 <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004714:	470d                	li	a4,3
    80004716:	04e78763          	beq	a5,a4,80004764 <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    8000471a:	4709                	li	a4,2
    8000471c:	06e79a63          	bne	a5,a4,80004790 <fileread+0xa4>
    ilock(f->ip);
    80004720:	6d08                	ld	a0,24(a0)
    80004722:	e75fe0ef          	jal	80003596 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004726:	874e                	mv	a4,s3
    80004728:	5094                	lw	a3,32(s1)
    8000472a:	864a                	mv	a2,s2
    8000472c:	4585                	li	a1,1
    8000472e:	6c88                	ld	a0,24(s1)
    80004730:	a40ff0ef          	jal	80003970 <readi>
    80004734:	892a                	mv	s2,a0
    80004736:	00a05563          	blez	a0,80004740 <fileread+0x54>
      f->off += r;
    8000473a:	509c                	lw	a5,32(s1)
    8000473c:	9fa9                	addw	a5,a5,a0
    8000473e:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004740:	6c88                	ld	a0,24(s1)
    80004742:	f03fe0ef          	jal	80003644 <iunlock>
    80004746:	64e2                	ld	s1,24(sp)
    80004748:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    8000474a:	854a                	mv	a0,s2
    8000474c:	70a2                	ld	ra,40(sp)
    8000474e:	7402                	ld	s0,32(sp)
    80004750:	6942                	ld	s2,16(sp)
    80004752:	6145                	addi	sp,sp,48
    80004754:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004756:	6908                	ld	a0,16(a0)
    80004758:	3e2000ef          	jal	80004b3a <piperead>
    8000475c:	892a                	mv	s2,a0
    8000475e:	64e2                	ld	s1,24(sp)
    80004760:	69a2                	ld	s3,8(sp)
    80004762:	b7e5                	j	8000474a <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004764:	02451783          	lh	a5,36(a0)
    80004768:	03079693          	slli	a3,a5,0x30
    8000476c:	92c1                	srli	a3,a3,0x30
    8000476e:	4725                	li	a4,9
    80004770:	02d76b63          	bltu	a4,a3,800047a6 <fileread+0xba>
    80004774:	0792                	slli	a5,a5,0x4
    80004776:	00020717          	auipc	a4,0x20
    8000477a:	11a70713          	addi	a4,a4,282 # 80024890 <devsw>
    8000477e:	97ba                	add	a5,a5,a4
    80004780:	639c                	ld	a5,0(a5)
    80004782:	c79d                	beqz	a5,800047b0 <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    80004784:	4505                	li	a0,1
    80004786:	9782                	jalr	a5
    80004788:	892a                	mv	s2,a0
    8000478a:	64e2                	ld	s1,24(sp)
    8000478c:	69a2                	ld	s3,8(sp)
    8000478e:	bf75                	j	8000474a <fileread+0x5e>
    panic("fileread");
    80004790:	00004517          	auipc	a0,0x4
    80004794:	e1050513          	addi	a0,a0,-496 # 800085a0 <etext+0x5a0>
    80004798:	89cfc0ef          	jal	80000834 <panic>
    8000479c:	64e2                	ld	s1,24(sp)
    8000479e:	69a2                	ld	s3,8(sp)
    return -1;
    800047a0:	57fd                	li	a5,-1
    800047a2:	893e                	mv	s2,a5
    800047a4:	b75d                	j	8000474a <fileread+0x5e>
      return -1;
    800047a6:	57fd                	li	a5,-1
    800047a8:	893e                	mv	s2,a5
    800047aa:	64e2                	ld	s1,24(sp)
    800047ac:	69a2                	ld	s3,8(sp)
    800047ae:	bf71                	j	8000474a <fileread+0x5e>
    800047b0:	57fd                	li	a5,-1
    800047b2:	893e                	mv	s2,a5
    800047b4:	64e2                	ld	s1,24(sp)
    800047b6:	69a2                	ld	s3,8(sp)
    800047b8:	bf49                	j	8000474a <fileread+0x5e>

00000000800047ba <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    800047ba:	00954783          	lbu	a5,9(a0)
    800047be:	12078b63          	beqz	a5,800048f4 <filewrite+0x13a>
{
    800047c2:	711d                	addi	sp,sp,-96
    800047c4:	ec86                	sd	ra,88(sp)
    800047c6:	e8a2                	sd	s0,80(sp)
    800047c8:	e0ca                	sd	s2,64(sp)
    800047ca:	f456                	sd	s5,40(sp)
    800047cc:	f05a                	sd	s6,32(sp)
    800047ce:	1080                	addi	s0,sp,96
    800047d0:	892a                	mv	s2,a0
    800047d2:	8b2e                	mv	s6,a1
    800047d4:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    800047d6:	01f6579b          	srliw	a5,a2,0x1f
    800047da:	0e079d63          	bnez	a5,800048d4 <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    800047de:	411c                	lw	a5,0(a0)
    800047e0:	4705                	li	a4,1
    800047e2:	02e78a63          	beq	a5,a4,80004816 <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800047e6:	470d                	li	a4,3
    800047e8:	02e78b63          	beq	a5,a4,8000481e <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    800047ec:	4709                	li	a4,2
    800047ee:	0ce79763          	bne	a5,a4,800048bc <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    800047f2:	0ec05763          	blez	a2,800048e0 <filewrite+0x126>
    800047f6:	e4a6                	sd	s1,72(sp)
    800047f8:	fc4e                	sd	s3,56(sp)
    800047fa:	f852                	sd	s4,48(sp)
    800047fc:	ec5e                	sd	s7,24(sp)
    800047fe:	e862                	sd	s8,16(sp)
    80004800:	e466                	sd	s9,8(sp)
    int i = 0;
    80004802:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    80004804:	6b85                	lui	s7,0x1
    80004806:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    8000480a:	6785                	lui	a5,0x1
    8000480c:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004810:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004812:	4c05                	li	s8,1
    80004814:	a8ad                	j	8000488e <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    80004816:	6908                	ld	a0,16(a0)
    80004818:	206000ef          	jal	80004a1e <pipewrite>
    8000481c:	a849                	j	800048ae <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    8000481e:	02451783          	lh	a5,36(a0)
    80004822:	03079693          	slli	a3,a5,0x30
    80004826:	92c1                	srli	a3,a3,0x30
    80004828:	4725                	li	a4,9
    8000482a:	0ad76763          	bltu	a4,a3,800048d8 <filewrite+0x11e>
    8000482e:	0792                	slli	a5,a5,0x4
    80004830:	00020717          	auipc	a4,0x20
    80004834:	06070713          	addi	a4,a4,96 # 80024890 <devsw>
    80004838:	97ba                	add	a5,a5,a4
    8000483a:	679c                	ld	a5,8(a5)
    8000483c:	c3c5                	beqz	a5,800048dc <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    8000483e:	4505                	li	a0,1
    80004840:	9782                	jalr	a5
    80004842:	a0b5                	j	800048ae <filewrite+0xf4>
      if (n1 > max)
    80004844:	2981                	sext.w	s3,s3
      begin_op();
    80004846:	fc8ff0ef          	jal	8000400e <begin_op>
      ilock(f->ip);
    8000484a:	01893503          	ld	a0,24(s2)
    8000484e:	d49fe0ef          	jal	80003596 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004852:	874e                	mv	a4,s3
    80004854:	02092683          	lw	a3,32(s2)
    80004858:	016a0633          	add	a2,s4,s6
    8000485c:	85e2                	mv	a1,s8
    8000485e:	01893503          	ld	a0,24(s2)
    80004862:	a00ff0ef          	jal	80003a62 <writei>
    80004866:	84aa                	mv	s1,a0
    80004868:	00a05763          	blez	a0,80004876 <filewrite+0xbc>
        f->off += r;
    8000486c:	02092783          	lw	a5,32(s2)
    80004870:	9fa9                	addw	a5,a5,a0
    80004872:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004876:	01893503          	ld	a0,24(s2)
    8000487a:	dcbfe0ef          	jal	80003644 <iunlock>
      end_op();
    8000487e:	81dff0ef          	jal	8000409a <end_op>

      if (r != n1) {
    80004882:	00999d63          	bne	s3,s1,8000489c <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    80004886:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    8000488a:	015a5963          	bge	s4,s5,8000489c <filewrite+0xe2>
      int n1 = n - i;
    8000488e:	414a87bb          	subw	a5,s5,s4
    80004892:	89be                	mv	s3,a5
      if (n1 > max)
    80004894:	fafbd8e3          	bge	s7,a5,80004844 <filewrite+0x8a>
    80004898:	89e6                	mv	s3,s9
    8000489a:	b76d                	j	80004844 <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    8000489c:	054a9463          	bne	s5,s4,800048e4 <filewrite+0x12a>
    800048a0:	8556                	mv	a0,s5
    800048a2:	64a6                	ld	s1,72(sp)
    800048a4:	79e2                	ld	s3,56(sp)
    800048a6:	7a42                	ld	s4,48(sp)
    800048a8:	6be2                	ld	s7,24(sp)
    800048aa:	6c42                	ld	s8,16(sp)
    800048ac:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800048ae:	60e6                	ld	ra,88(sp)
    800048b0:	6446                	ld	s0,80(sp)
    800048b2:	6906                	ld	s2,64(sp)
    800048b4:	7aa2                	ld	s5,40(sp)
    800048b6:	7b02                	ld	s6,32(sp)
    800048b8:	6125                	addi	sp,sp,96
    800048ba:	8082                	ret
    800048bc:	e4a6                	sd	s1,72(sp)
    800048be:	fc4e                	sd	s3,56(sp)
    800048c0:	f852                	sd	s4,48(sp)
    800048c2:	ec5e                	sd	s7,24(sp)
    800048c4:	e862                	sd	s8,16(sp)
    800048c6:	e466                	sd	s9,8(sp)
    panic("filewrite");
    800048c8:	00004517          	auipc	a0,0x4
    800048cc:	ce850513          	addi	a0,a0,-792 # 800085b0 <etext+0x5b0>
    800048d0:	f65fb0ef          	jal	80000834 <panic>
    return -1;
    800048d4:	557d                	li	a0,-1
    800048d6:	bfe1                	j	800048ae <filewrite+0xf4>
      return -1;
    800048d8:	557d                	li	a0,-1
    800048da:	bfd1                	j	800048ae <filewrite+0xf4>
    800048dc:	557d                	li	a0,-1
    800048de:	bfc1                	j	800048ae <filewrite+0xf4>
    ret = (i == n ? n : -1);
    800048e0:	8532                	mv	a0,a2
    800048e2:	b7f1                	j	800048ae <filewrite+0xf4>
    800048e4:	557d                	li	a0,-1
    800048e6:	64a6                	ld	s1,72(sp)
    800048e8:	79e2                	ld	s3,56(sp)
    800048ea:	7a42                	ld	s4,48(sp)
    800048ec:	6be2                	ld	s7,24(sp)
    800048ee:	6c42                	ld	s8,16(sp)
    800048f0:	6ca2                	ld	s9,8(sp)
    800048f2:	bf75                	j	800048ae <filewrite+0xf4>
    return -1;
    800048f4:	557d                	li	a0,-1
}
    800048f6:	8082                	ret

00000000800048f8 <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800048f8:	7179                	addi	sp,sp,-48
    800048fa:	f406                	sd	ra,40(sp)
    800048fc:	f022                	sd	s0,32(sp)
    800048fe:	ec26                	sd	s1,24(sp)
    80004900:	e052                	sd	s4,0(sp)
    80004902:	1800                	addi	s0,sp,48
    80004904:	84aa                	mv	s1,a0
    80004906:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004908:	0005b023          	sd	zero,0(a1)
    8000490c:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004910:	b15ff0ef          	jal	80004424 <filealloc>
    80004914:	e088                	sd	a0,0(s1)
    80004916:	c549                	beqz	a0,800049a0 <pipealloc+0xa8>
    80004918:	b0dff0ef          	jal	80004424 <filealloc>
    8000491c:	00aa3023          	sd	a0,0(s4)
    80004920:	cd25                	beqz	a0,80004998 <pipealloc+0xa0>
    80004922:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004924:	a2afc0ef          	jal	80000b4e <kalloc>
    80004928:	892a                	mv	s2,a0
    8000492a:	c12d                	beqz	a0,8000498c <pipealloc+0x94>
    8000492c:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    8000492e:	4985                	li	s3,1
    80004930:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004934:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004938:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    8000493c:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004940:	00004597          	auipc	a1,0x4
    80004944:	c8058593          	addi	a1,a1,-896 # 800085c0 <etext+0x5c0>
    80004948:	a60fc0ef          	jal	80000ba8 <initlock>
  (*f0)->type = FD_PIPE;
    8000494c:	609c                	ld	a5,0(s1)
    8000494e:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004952:	609c                	ld	a5,0(s1)
    80004954:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004958:	609c                	ld	a5,0(s1)
    8000495a:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    8000495e:	609c                	ld	a5,0(s1)
    80004960:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004964:	000a3783          	ld	a5,0(s4)
    80004968:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    8000496c:	000a3783          	ld	a5,0(s4)
    80004970:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004974:	000a3783          	ld	a5,0(s4)
    80004978:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    8000497c:	000a3783          	ld	a5,0(s4)
    80004980:	0127b823          	sd	s2,16(a5)
  return 0;
    80004984:	4501                	li	a0,0
    80004986:	6942                	ld	s2,16(sp)
    80004988:	69a2                	ld	s3,8(sp)
    8000498a:	a01d                	j	800049b0 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    8000498c:	6088                	ld	a0,0(s1)
    8000498e:	c119                	beqz	a0,80004994 <pipealloc+0x9c>
    80004990:	6942                	ld	s2,16(sp)
    80004992:	a029                	j	8000499c <pipealloc+0xa4>
    80004994:	6942                	ld	s2,16(sp)
    80004996:	a029                	j	800049a0 <pipealloc+0xa8>
    80004998:	6088                	ld	a0,0(s1)
    8000499a:	c10d                	beqz	a0,800049bc <pipealloc+0xc4>
    fileclose(*f0);
    8000499c:	b2dff0ef          	jal	800044c8 <fileclose>
  if (*f1)
    800049a0:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800049a4:	557d                	li	a0,-1
  if (*f1)
    800049a6:	c789                	beqz	a5,800049b0 <pipealloc+0xb8>
    fileclose(*f1);
    800049a8:	853e                	mv	a0,a5
    800049aa:	b1fff0ef          	jal	800044c8 <fileclose>
  return -1;
    800049ae:	557d                	li	a0,-1
}
    800049b0:	70a2                	ld	ra,40(sp)
    800049b2:	7402                	ld	s0,32(sp)
    800049b4:	64e2                	ld	s1,24(sp)
    800049b6:	6a02                	ld	s4,0(sp)
    800049b8:	6145                	addi	sp,sp,48
    800049ba:	8082                	ret
  return -1;
    800049bc:	557d                	li	a0,-1
    800049be:	bfcd                	j	800049b0 <pipealloc+0xb8>

00000000800049c0 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800049c0:	1101                	addi	sp,sp,-32
    800049c2:	ec06                	sd	ra,24(sp)
    800049c4:	e822                	sd	s0,16(sp)
    800049c6:	e426                	sd	s1,8(sp)
    800049c8:	e04a                	sd	s2,0(sp)
    800049ca:	1000                	addi	s0,sp,32
    800049cc:	84aa                	mv	s1,a0
    800049ce:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800049d0:	a58fc0ef          	jal	80000c28 <acquire>
  if (writable) {
    800049d4:	02090763          	beqz	s2,80004a02 <pipeclose+0x42>
    pi->writeopen = 0;
    800049d8:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800049dc:	21848513          	addi	a0,s1,536
    800049e0:	e42fd0ef          	jal	80002022 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    800049e4:	2204a783          	lw	a5,544(s1)
    800049e8:	e781                	bnez	a5,800049f0 <pipeclose+0x30>
    800049ea:	2244a783          	lw	a5,548(s1)
    800049ee:	c38d                	beqz	a5,80004a10 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    800049f0:	8526                	mv	a0,s1
    800049f2:	abefc0ef          	jal	80000cb0 <release>
}
    800049f6:	60e2                	ld	ra,24(sp)
    800049f8:	6442                	ld	s0,16(sp)
    800049fa:	64a2                	ld	s1,8(sp)
    800049fc:	6902                	ld	s2,0(sp)
    800049fe:	6105                	addi	sp,sp,32
    80004a00:	8082                	ret
    pi->readopen = 0;
    80004a02:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004a06:	21c48513          	addi	a0,s1,540
    80004a0a:	e18fd0ef          	jal	80002022 <wakeup>
    80004a0e:	bfd9                	j	800049e4 <pipeclose+0x24>
    release(&pi->lock);
    80004a10:	8526                	mv	a0,s1
    80004a12:	a9efc0ef          	jal	80000cb0 <release>
    kfree((char *)pi);
    80004a16:	8526                	mv	a0,s1
    80004a18:	84efc0ef          	jal	80000a66 <kfree>
    80004a1c:	bfe9                	j	800049f6 <pipeclose+0x36>

0000000080004a1e <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004a1e:	7159                	addi	sp,sp,-112
    80004a20:	f486                	sd	ra,104(sp)
    80004a22:	f0a2                	sd	s0,96(sp)
    80004a24:	eca6                	sd	s1,88(sp)
    80004a26:	e8ca                	sd	s2,80(sp)
    80004a28:	e4ce                	sd	s3,72(sp)
    80004a2a:	e0d2                	sd	s4,64(sp)
    80004a2c:	fc56                	sd	s5,56(sp)
    80004a2e:	1880                	addi	s0,sp,112
    80004a30:	84aa                	mv	s1,a0
    80004a32:	8aae                	mv	s5,a1
    80004a34:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004a36:	f17fc0ef          	jal	8000194c <myproc>
    80004a3a:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004a3c:	8526                	mv	a0,s1
    80004a3e:	9eafc0ef          	jal	80000c28 <acquire>
  while (i < n) {
    80004a42:	0f405a63          	blez	s4,80004b36 <pipewrite+0x118>
    80004a46:	f85a                	sd	s6,48(sp)
    80004a48:	f45e                	sd	s7,40(sp)
    80004a4a:	f062                	sd	s8,32(sp)
    80004a4c:	ec66                	sd	s9,24(sp)
    80004a4e:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004a50:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004a52:	f9f40c13          	addi	s8,s0,-97
    80004a56:	4b85                	li	s7,1
    80004a58:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004a5a:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80004a5e:	21c48c93          	addi	s9,s1,540
    80004a62:	a0a1                	j	80004aaa <pipewrite+0x8c>
      release(&pi->lock);
    80004a64:	8526                	mv	a0,s1
    80004a66:	a4afc0ef          	jal	80000cb0 <release>
      return -1;
    80004a6a:	597d                	li	s2,-1
    80004a6c:	7b42                	ld	s6,48(sp)
    80004a6e:	7ba2                	ld	s7,40(sp)
    80004a70:	7c02                	ld	s8,32(sp)
    80004a72:	6ce2                	ld	s9,24(sp)
    80004a74:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004a76:	854a                	mv	a0,s2
    80004a78:	70a6                	ld	ra,104(sp)
    80004a7a:	7406                	ld	s0,96(sp)
    80004a7c:	64e6                	ld	s1,88(sp)
    80004a7e:	6946                	ld	s2,80(sp)
    80004a80:	69a6                	ld	s3,72(sp)
    80004a82:	6a06                	ld	s4,64(sp)
    80004a84:	7ae2                	ld	s5,56(sp)
    80004a86:	6165                	addi	sp,sp,112
    80004a88:	8082                	ret
      wakeup(&pi->nread);
    80004a8a:	856a                	mv	a0,s10
    80004a8c:	d96fd0ef          	jal	80002022 <wakeup>
      sleep_prepare(&pi->nwrite);
    80004a90:	8566                	mv	a0,s9
    80004a92:	d24fd0ef          	jal	80001fb6 <sleep_prepare>
      release(&pi->lock);
    80004a96:	8526                	mv	a0,s1
    80004a98:	a18fc0ef          	jal	80000cb0 <release>
      sleep();
    80004a9c:	d56fd0ef          	jal	80001ff2 <sleep>
      acquire(&pi->lock);
    80004aa0:	8526                	mv	a0,s1
    80004aa2:	986fc0ef          	jal	80000c28 <acquire>
  while (i < n) {
    80004aa6:	07495b63          	bge	s2,s4,80004b1c <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004aaa:	2204a783          	lw	a5,544(s1)
    80004aae:	dbdd                	beqz	a5,80004a64 <pipewrite+0x46>
    80004ab0:	854e                	mv	a0,s3
    80004ab2:	f7efd0ef          	jal	80002230 <killed>
    80004ab6:	f55d                	bnez	a0,80004a64 <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004ab8:	2184a783          	lw	a5,536(s1)
    80004abc:	21c4a703          	lw	a4,540(s1)
    80004ac0:	2007879b          	addiw	a5,a5,512
    80004ac4:	fcf703e3          	beq	a4,a5,80004a8a <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004ac8:	875e                	mv	a4,s7
    80004aca:	015906b3          	add	a3,s2,s5
    80004ace:	8662                	mv	a2,s8
    80004ad0:	0489b583          	ld	a1,72(s3)
    80004ad4:	0509b503          	ld	a0,80(s3)
    80004ad8:	b75fc0ef          	jal	8000164c <copyin>
    80004adc:	03650163          	beq	a0,s6,80004afe <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004ae0:	21c4a783          	lw	a5,540(s1)
    80004ae4:	0017871b          	addiw	a4,a5,1
    80004ae8:	20e4ae23          	sw	a4,540(s1)
    80004aec:	1ff7f793          	andi	a5,a5,511
    80004af0:	97a6                	add	a5,a5,s1
    80004af2:	f9f44703          	lbu	a4,-97(s0)
    80004af6:	00e78c23          	sb	a4,24(a5)
      i++;
    80004afa:	2905                	addiw	s2,s2,1
    80004afc:	b76d                	j	80004aa6 <pipewrite+0x88>
        if (i == 0)
    80004afe:	00090863          	beqz	s2,80004b0e <pipewrite+0xf0>
    80004b02:	7b42                	ld	s6,48(sp)
    80004b04:	7ba2                	ld	s7,40(sp)
    80004b06:	7c02                	ld	s8,32(sp)
    80004b08:	6ce2                	ld	s9,24(sp)
    80004b0a:	6d42                	ld	s10,16(sp)
    80004b0c:	a829                	j	80004b26 <pipewrite+0x108>
          i = -1;
    80004b0e:	892a                	mv	s2,a0
        break;
    80004b10:	7b42                	ld	s6,48(sp)
    80004b12:	7ba2                	ld	s7,40(sp)
    80004b14:	7c02                	ld	s8,32(sp)
    80004b16:	6ce2                	ld	s9,24(sp)
    80004b18:	6d42                	ld	s10,16(sp)
    80004b1a:	a031                	j	80004b26 <pipewrite+0x108>
    80004b1c:	7b42                	ld	s6,48(sp)
    80004b1e:	7ba2                	ld	s7,40(sp)
    80004b20:	7c02                	ld	s8,32(sp)
    80004b22:	6ce2                	ld	s9,24(sp)
    80004b24:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004b26:	21848513          	addi	a0,s1,536
    80004b2a:	cf8fd0ef          	jal	80002022 <wakeup>
  release(&pi->lock);
    80004b2e:	8526                	mv	a0,s1
    80004b30:	980fc0ef          	jal	80000cb0 <release>
  return i;
    80004b34:	b789                	j	80004a76 <pipewrite+0x58>
  int i = 0;
    80004b36:	4901                	li	s2,0
    80004b38:	b7fd                	j	80004b26 <pipewrite+0x108>

0000000080004b3a <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004b3a:	711d                	addi	sp,sp,-96
    80004b3c:	ec86                	sd	ra,88(sp)
    80004b3e:	e8a2                	sd	s0,80(sp)
    80004b40:	e4a6                	sd	s1,72(sp)
    80004b42:	e0ca                	sd	s2,64(sp)
    80004b44:	fc4e                	sd	s3,56(sp)
    80004b46:	f852                	sd	s4,48(sp)
    80004b48:	f456                	sd	s5,40(sp)
    80004b4a:	1080                	addi	s0,sp,96
    80004b4c:	84aa                	mv	s1,a0
    80004b4e:	89ae                	mv	s3,a1
    80004b50:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004b52:	dfbfc0ef          	jal	8000194c <myproc>
    80004b56:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004b58:	8526                	mv	a0,s1
    80004b5a:	8cefc0ef          	jal	80000c28 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004b5e:	0d505263          	blez	s5,80004c22 <piperead+0xe8>
    80004b62:	2184a703          	lw	a4,536(s1)
    80004b66:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004b6a:	21848a13          	addi	s4,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004b6e:	02f71e63          	bne	a4,a5,80004baa <piperead+0x70>
    80004b72:	2244a783          	lw	a5,548(s1)
    80004b76:	c3b9                	beqz	a5,80004bbc <piperead+0x82>
    if (killed(pr)) {
    80004b78:	854a                	mv	a0,s2
    80004b7a:	eb6fd0ef          	jal	80002230 <killed>
    80004b7e:	e915                	bnez	a0,80004bb2 <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004b80:	8552                	mv	a0,s4
    80004b82:	c34fd0ef          	jal	80001fb6 <sleep_prepare>
    release(&pi->lock);
    80004b86:	8526                	mv	a0,s1
    80004b88:	928fc0ef          	jal	80000cb0 <release>
    sleep();
    80004b8c:	c66fd0ef          	jal	80001ff2 <sleep>
    acquire(&pi->lock);
    80004b90:	8526                	mv	a0,s1
    80004b92:	896fc0ef          	jal	80000c28 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004b96:	2184a703          	lw	a4,536(s1)
    80004b9a:	21c4a783          	lw	a5,540(s1)
    80004b9e:	fcf70ae3          	beq	a4,a5,80004b72 <piperead+0x38>
    80004ba2:	f05a                	sd	s6,32(sp)
    80004ba4:	ec5e                	sd	s7,24(sp)
    80004ba6:	e862                	sd	s8,16(sp)
    80004ba8:	a829                	j	80004bc2 <piperead+0x88>
    80004baa:	f05a                	sd	s6,32(sp)
    80004bac:	ec5e                	sd	s7,24(sp)
    80004bae:	e862                	sd	s8,16(sp)
    80004bb0:	a809                	j	80004bc2 <piperead+0x88>
      release(&pi->lock);
    80004bb2:	8526                	mv	a0,s1
    80004bb4:	8fcfc0ef          	jal	80000cb0 <release>
      return -1;
    80004bb8:	5a7d                	li	s4,-1
    80004bba:	a8a5                	j	80004c32 <piperead+0xf8>
    80004bbc:	f05a                	sd	s6,32(sp)
    80004bbe:	ec5e                	sd	s7,24(sp)
    80004bc0:	e862                	sd	s8,16(sp)
{
    80004bc2:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004bc4:	faf40c13          	addi	s8,s0,-81
    80004bc8:	4b85                	li	s7,1
    80004bca:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80004bcc:	2184a783          	lw	a5,536(s1)
    80004bd0:	21c4a703          	lw	a4,540(s1)
    80004bd4:	06f70e63          	beq	a4,a5,80004c50 <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    80004bd8:	1ff7f793          	andi	a5,a5,511
    80004bdc:	97a6                	add	a5,a5,s1
    80004bde:	0187c783          	lbu	a5,24(a5)
    80004be2:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004be6:	875e                	mv	a4,s7
    80004be8:	86e2                	mv	a3,s8
    80004bea:	864e                	mv	a2,s3
    80004bec:	04893583          	ld	a1,72(s2)
    80004bf0:	05093503          	ld	a0,80(s2)
    80004bf4:	993fc0ef          	jal	80001586 <copyout>
    80004bf8:	01650f63          	beq	a0,s6,80004c16 <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004bfc:	2184a783          	lw	a5,536(s1)
    80004c00:	2785                	addiw	a5,a5,1
    80004c02:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004c06:	2a05                	addiw	s4,s4,1
    80004c08:	0985                	addi	s3,s3,1
    80004c0a:	fd4a91e3          	bne	s5,s4,80004bcc <piperead+0x92>
    80004c0e:	7b02                	ld	s6,32(sp)
    80004c10:	6be2                	ld	s7,24(sp)
    80004c12:	6c42                	ld	s8,16(sp)
    80004c14:	a801                	j	80004c24 <piperead+0xea>
      if (i == 0)
    80004c16:	020a0863          	beqz	s4,80004c46 <piperead+0x10c>
    80004c1a:	7b02                	ld	s6,32(sp)
    80004c1c:	6be2                	ld	s7,24(sp)
    80004c1e:	6c42                	ld	s8,16(sp)
    80004c20:	a011                	j	80004c24 <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004c22:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004c24:	21c48513          	addi	a0,s1,540
    80004c28:	bfafd0ef          	jal	80002022 <wakeup>
  release(&pi->lock);
    80004c2c:	8526                	mv	a0,s1
    80004c2e:	882fc0ef          	jal	80000cb0 <release>
  return i;
}
    80004c32:	8552                	mv	a0,s4
    80004c34:	60e6                	ld	ra,88(sp)
    80004c36:	6446                	ld	s0,80(sp)
    80004c38:	64a6                	ld	s1,72(sp)
    80004c3a:	6906                	ld	s2,64(sp)
    80004c3c:	79e2                	ld	s3,56(sp)
    80004c3e:	7a42                	ld	s4,48(sp)
    80004c40:	7aa2                	ld	s5,40(sp)
    80004c42:	6125                	addi	sp,sp,96
    80004c44:	8082                	ret
        i = -1;
    80004c46:	8a2a                	mv	s4,a0
    80004c48:	7b02                	ld	s6,32(sp)
    80004c4a:	6be2                	ld	s7,24(sp)
    80004c4c:	6c42                	ld	s8,16(sp)
    80004c4e:	bfd9                	j	80004c24 <piperead+0xea>
    80004c50:	7b02                	ld	s6,32(sp)
    80004c52:	6be2                	ld	s7,24(sp)
    80004c54:	6c42                	ld	s8,16(sp)
    80004c56:	b7f9                	j	80004c24 <piperead+0xea>

0000000080004c58 <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004c58:	1141                	addi	sp,sp,-16
    80004c5a:	e406                	sd	ra,8(sp)
    80004c5c:	e022                	sd	s0,0(sp)
    80004c5e:	0800                	addi	s0,sp,16
    80004c60:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80004c62:	0035151b          	slliw	a0,a0,0x3
    80004c66:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80004c68:	8b89                	andi	a5,a5,2
    80004c6a:	c399                	beqz	a5,80004c70 <flags2perm+0x18>
    perm |= PTE_W;
    80004c6c:	00456513          	ori	a0,a0,4
  return perm;
}
    80004c70:	60a2                	ld	ra,8(sp)
    80004c72:	6402                	ld	s0,0(sp)
    80004c74:	0141                	addi	sp,sp,16
    80004c76:	8082                	ret

0000000080004c78 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004c78:	de010113          	addi	sp,sp,-544
    80004c7c:	20113c23          	sd	ra,536(sp)
    80004c80:	20813823          	sd	s0,528(sp)
    80004c84:	20913423          	sd	s1,520(sp)
    80004c88:	21213023          	sd	s2,512(sp)
    80004c8c:	1400                	addi	s0,sp,544
    80004c8e:	892a                	mv	s2,a0
    80004c90:	dea43823          	sd	a0,-528(s0)
    80004c94:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004c98:	cb5fc0ef          	jal	8000194c <myproc>
    80004c9c:	84aa                	mv	s1,a0

  begin_op();
    80004c9e:	b70ff0ef          	jal	8000400e <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004ca2:	854a                	mv	a0,s2
    80004ca4:	98cff0ef          	jal	80003e30 <namei>
    80004ca8:	cd21                	beqz	a0,80004d00 <kexec+0x88>
    80004caa:	fbd2                	sd	s4,496(sp)
    80004cac:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004cae:	8e9fe0ef          	jal	80003596 <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004cb2:	04000713          	li	a4,64
    80004cb6:	4681                	li	a3,0
    80004cb8:	e5040613          	addi	a2,s0,-432
    80004cbc:	4581                	li	a1,0
    80004cbe:	8552                	mv	a0,s4
    80004cc0:	cb1fe0ef          	jal	80003970 <readi>
    80004cc4:	04000793          	li	a5,64
    80004cc8:	00f51a63          	bne	a0,a5,80004cdc <kexec+0x64>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004ccc:	e5042703          	lw	a4,-432(s0)
    80004cd0:	464c47b7          	lui	a5,0x464c4
    80004cd4:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004cd8:	02f70863          	beq	a4,a5,80004d08 <kexec+0x90>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80004cdc:	8552                	mv	a0,s4
    80004cde:	b0dfe0ef          	jal	800037ea <iunlockput>
    end_op();
    80004ce2:	bb8ff0ef          	jal	8000409a <end_op>
  }
  return -1;
    80004ce6:	557d                	li	a0,-1
    80004ce8:	7a5e                	ld	s4,496(sp)
}
    80004cea:	21813083          	ld	ra,536(sp)
    80004cee:	21013403          	ld	s0,528(sp)
    80004cf2:	20813483          	ld	s1,520(sp)
    80004cf6:	20013903          	ld	s2,512(sp)
    80004cfa:	22010113          	addi	sp,sp,544
    80004cfe:	8082                	ret
    end_op();
    80004d00:	b9aff0ef          	jal	8000409a <end_op>
    return -1;
    80004d04:	557d                	li	a0,-1
    80004d06:	b7d5                	j	80004cea <kexec+0x72>
    80004d08:	f3da                	sd	s6,480(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004d0a:	8526                	mv	a0,s1
    80004d0c:	d47fc0ef          	jal	80001a52 <proc_pagetable>
    80004d10:	8b2a                	mv	s6,a0
    80004d12:	26050e63          	beqz	a0,80004f8e <kexec+0x316>
    80004d16:	ffce                	sd	s3,504(sp)
    80004d18:	f7d6                	sd	s5,488(sp)
    80004d1a:	efde                	sd	s7,472(sp)
    80004d1c:	ebe2                	sd	s8,464(sp)
    80004d1e:	e7e6                	sd	s9,456(sp)
    80004d20:	e3ea                	sd	s10,448(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004d22:	e8845783          	lhu	a5,-376(s0)
    80004d26:	14078263          	beqz	a5,80004e6a <kexec+0x1f2>
    80004d2a:	ff6e                	sd	s11,440(sp)
    80004d2c:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004d30:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004d32:	4d01                	li	s10,0
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004d34:	03800d93          	li	s11,56
    if (ph.vaddr % PGSIZE != 0)
    80004d38:	6c85                	lui	s9,0x1
    80004d3a:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004d3e:	def43423          	sd	a5,-536(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80004d42:	6a85                	lui	s5,0x1
    80004d44:	a085                	j	80004da4 <kexec+0x12c>
      panic("loadseg: address should exist");
    80004d46:	00004517          	auipc	a0,0x4
    80004d4a:	88250513          	addi	a0,a0,-1918 # 800085c8 <etext+0x5c8>
    80004d4e:	ae7fb0ef          	jal	80000834 <panic>
    if (sz - i < PGSIZE)
    80004d52:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80004d54:	874a                	mv	a4,s2
    80004d56:	009b86bb          	addw	a3,s7,s1
    80004d5a:	4581                	li	a1,0
    80004d5c:	8552                	mv	a0,s4
    80004d5e:	c13fe0ef          	jal	80003970 <readi>
    80004d62:	22a91a63          	bne	s2,a0,80004f96 <kexec+0x31e>
  for (i = 0; i < sz; i += PGSIZE) {
    80004d66:	009a84bb          	addw	s1,s5,s1
    80004d6a:	0334f263          	bgeu	s1,s3,80004d8e <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80004d6e:	02049593          	slli	a1,s1,0x20
    80004d72:	9181                	srli	a1,a1,0x20
    80004d74:	95e2                	add	a1,a1,s8
    80004d76:	855a                	mv	a0,s6
    80004d78:	aa4fc0ef          	jal	8000101c <walkaddr>
    80004d7c:	862a                	mv	a2,a0
    if (pa == 0)
    80004d7e:	d561                	beqz	a0,80004d46 <kexec+0xce>
    if (sz - i < PGSIZE)
    80004d80:	409987bb          	subw	a5,s3,s1
    80004d84:	893e                	mv	s2,a5
    80004d86:	fcfcf6e3          	bgeu	s9,a5,80004d52 <kexec+0xda>
    80004d8a:	8956                	mv	s2,s5
    80004d8c:	b7d9                	j	80004d52 <kexec+0xda>
    sz = sz1;
    80004d8e:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004d92:	2d05                	addiw	s10,s10,1
    80004d94:	e0843783          	ld	a5,-504(s0)
    80004d98:	0387869b          	addiw	a3,a5,56
    80004d9c:	e8845783          	lhu	a5,-376(s0)
    80004da0:	06fd5d63          	bge	s10,a5,80004e1a <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004da4:	e0d43423          	sd	a3,-504(s0)
    80004da8:	876e                	mv	a4,s11
    80004daa:	e1840613          	addi	a2,s0,-488
    80004dae:	4581                	li	a1,0
    80004db0:	8552                	mv	a0,s4
    80004db2:	bbffe0ef          	jal	80003970 <readi>
    80004db6:	1db51e63          	bne	a0,s11,80004f92 <kexec+0x31a>
    if (ph.type != ELF_PROG_LOAD)
    80004dba:	e1842783          	lw	a5,-488(s0)
    80004dbe:	4705                	li	a4,1
    80004dc0:	fce799e3          	bne	a5,a4,80004d92 <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    80004dc4:	e4043483          	ld	s1,-448(s0)
    80004dc8:	e3843783          	ld	a5,-456(s0)
    80004dcc:	1ef4e363          	bltu	s1,a5,80004fb2 <kexec+0x33a>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80004dd0:	e2843783          	ld	a5,-472(s0)
    80004dd4:	94be                	add	s1,s1,a5
    80004dd6:	1ef4e163          	bltu	s1,a5,80004fb8 <kexec+0x340>
    if (ph.vaddr % PGSIZE != 0)
    80004dda:	de843703          	ld	a4,-536(s0)
    80004dde:	8ff9                	and	a5,a5,a4
    80004de0:	1c079f63          	bnez	a5,80004fbe <kexec+0x346>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80004de4:	e1c42503          	lw	a0,-484(s0)
    80004de8:	e71ff0ef          	jal	80004c58 <flags2perm>
    80004dec:	86aa                	mv	a3,a0
    80004dee:	8626                	mv	a2,s1
    80004df0:	85ca                	mv	a1,s2
    80004df2:	855a                	mv	a0,s6
    80004df4:	cfefc0ef          	jal	800012f2 <uvmalloc>
    80004df8:	dea43c23          	sd	a0,-520(s0)
    80004dfc:	1c050463          	beqz	a0,80004fc4 <kexec+0x34c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004e00:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004e04:	00098863          	beqz	s3,80004e14 <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004e08:	e2843c03          	ld	s8,-472(s0)
    80004e0c:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004e10:	4481                	li	s1,0
    80004e12:	bfb1                	j	80004d6e <kexec+0xf6>
    sz = sz1;
    80004e14:	df843903          	ld	s2,-520(s0)
    80004e18:	bfad                	j	80004d92 <kexec+0x11a>
    80004e1a:	7dfa                	ld	s11,440(sp)
  iunlockput(ip);
    80004e1c:	8552                	mv	a0,s4
    80004e1e:	9cdfe0ef          	jal	800037ea <iunlockput>
  end_op();
    80004e22:	a78ff0ef          	jal	8000409a <end_op>
  p = myproc();
    80004e26:	b27fc0ef          	jal	8000194c <myproc>
    80004e2a:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004e2c:	04853a83          	ld	s5,72(a0)
  sz = PGROUNDUP(sz);
    80004e30:	6c05                	lui	s8,0x1
    80004e32:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    80004e34:	9c4a                	add	s8,s8,s2
    80004e36:	77fd                	lui	a5,0xfffff
    80004e38:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80004e3c:	4691                	li	a3,4
    80004e3e:	6609                	lui	a2,0x2
    80004e40:	9662                	add	a2,a2,s8
    80004e42:	85e2                	mv	a1,s8
    80004e44:	855a                	mv	a0,s6
    80004e46:	cacfc0ef          	jal	800012f2 <uvmalloc>
    80004e4a:	892a                	mv	s2,a0
    80004e4c:	e10d                	bnez	a0,80004e6e <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    80004e4e:	85e2                	mv	a1,s8
    80004e50:	855a                	mv	a0,s6
    80004e52:	c85fc0ef          	jal	80001ad6 <proc_freepagetable>
  return -1;
    80004e56:	557d                	li	a0,-1
    80004e58:	79fe                	ld	s3,504(sp)
    80004e5a:	7a5e                	ld	s4,496(sp)
    80004e5c:	7abe                	ld	s5,488(sp)
    80004e5e:	7b1e                	ld	s6,480(sp)
    80004e60:	6bfe                	ld	s7,472(sp)
    80004e62:	6c5e                	ld	s8,464(sp)
    80004e64:	6cbe                	ld	s9,456(sp)
    80004e66:	6d1e                	ld	s10,448(sp)
    80004e68:	b549                	j	80004cea <kexec+0x72>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004e6a:	4901                	li	s2,0
    80004e6c:	bf45                	j	80004e1c <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80004e6e:	75f9                	lui	a1,0xffffe
    80004e70:	95aa                	add	a1,a1,a0
    80004e72:	855a                	mv	a0,s6
    80004e74:	e50fc0ef          	jal	800014c4 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004e78:	80090a13          	addi	s4,s2,-2048
    80004e7c:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    80004e80:	e0043783          	ld	a5,-512(s0)
    80004e84:	6388                	ld	a0,0(a5)
    80004e86:	c545                	beqz	a0,80004f2e <kexec+0x2b6>
  sp = sz;
    80004e88:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80004e8a:	4481                	li	s1,0
    ustack[argc] = sp;
    80004e8c:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80004e90:	fe3fb0ef          	jal	80000e72 <strlen>
    80004e94:	0015079b          	addiw	a5,a0,1
    80004e98:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004e9c:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80004ea0:	134c6563          	bltu	s8,s4,80004fca <kexec+0x352>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004ea4:	e0043d03          	ld	s10,-512(s0)
    80004ea8:	000d3c83          	ld	s9,0(s10)
    80004eac:	8566                	mv	a0,s9
    80004eae:	fc5fb0ef          	jal	80000e72 <strlen>
    80004eb2:	0015071b          	addiw	a4,a0,1
    80004eb6:	86e6                	mv	a3,s9
    80004eb8:	8662                	mv	a2,s8
    80004eba:	85ca                	mv	a1,s2
    80004ebc:	855a                	mv	a0,s6
    80004ebe:	ec8fc0ef          	jal	80001586 <copyout>
    80004ec2:	10054663          	bltz	a0,80004fce <kexec+0x356>
    ustack[argc] = sp;
    80004ec6:	00349793          	slli	a5,s1,0x3
    80004eca:	97de                	add	a5,a5,s7
    80004ecc:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffd9340>
  for (argc = 0; argv[argc]; argc++) {
    80004ed0:	0485                	addi	s1,s1,1
    80004ed2:	008d0793          	addi	a5,s10,8
    80004ed6:	e0f43023          	sd	a5,-512(s0)
    80004eda:	008d3503          	ld	a0,8(s10)
    80004ede:	f94d                	bnez	a0,80004e90 <kexec+0x218>
  ustack[argc] = 0;
    80004ee0:	00349793          	slli	a5,s1,0x3
    80004ee4:	f9078793          	addi	a5,a5,-112
    80004ee8:	97a2                	add	a5,a5,s0
    80004eea:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80004eee:	00349713          	slli	a4,s1,0x3
    80004ef2:	0721                	addi	a4,a4,8
    80004ef4:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    80004ef8:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    80004efc:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    80004efe:	f54be8e3          	bltu	s7,s4,80004e4e <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80004f02:	e9040693          	addi	a3,s0,-368
    80004f06:	865e                	mv	a2,s7
    80004f08:	85ca                	mv	a1,s2
    80004f0a:	855a                	mv	a0,s6
    80004f0c:	e7afc0ef          	jal	80001586 <copyout>
    80004f10:	f2054fe3          	bltz	a0,80004e4e <kexec+0x1d6>
  p->trapframe->a1 = sp;
    80004f14:	0589b783          	ld	a5,88(s3)
    80004f18:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    80004f1c:	df043783          	ld	a5,-528(s0)
    80004f20:	0007c703          	lbu	a4,0(a5)
    80004f24:	c30d                	beqz	a4,80004f46 <kexec+0x2ce>
    80004f26:	0785                	addi	a5,a5,1
    if (*s == '/')
    80004f28:	02f00693          	li	a3,47
    80004f2c:	a801                	j	80004f3c <kexec+0x2c4>
  sp = sz;
    80004f2e:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80004f30:	4481                	li	s1,0
    80004f32:	b77d                	j	80004ee0 <kexec+0x268>
  for (last = s = path; *s; s++)
    80004f34:	0785                	addi	a5,a5,1
    80004f36:	fff7c703          	lbu	a4,-1(a5)
    80004f3a:	c711                	beqz	a4,80004f46 <kexec+0x2ce>
    if (*s == '/')
    80004f3c:	fed71ce3          	bne	a4,a3,80004f34 <kexec+0x2bc>
      last = s + 1;
    80004f40:	def43823          	sd	a5,-528(s0)
    80004f44:	bfc5                	j	80004f34 <kexec+0x2bc>
  safestrcpy(p->name, last, sizeof(p->name));
    80004f46:	4641                	li	a2,16
    80004f48:	df043583          	ld	a1,-528(s0)
    80004f4c:	15898513          	addi	a0,s3,344
    80004f50:	eedfb0ef          	jal	80000e3c <safestrcpy>
  oldpagetable = p->pagetable;
    80004f54:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80004f58:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80004f5c:	0529b423          	sd	s2,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80004f60:	0589b783          	ld	a5,88(s3)
    80004f64:	e6843703          	ld	a4,-408(s0)
    80004f68:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80004f6a:	0589b783          	ld	a5,88(s3)
    80004f6e:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004f72:	85d6                	mv	a1,s5
    80004f74:	b63fc0ef          	jal	80001ad6 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004f78:	0004851b          	sext.w	a0,s1
    80004f7c:	79fe                	ld	s3,504(sp)
    80004f7e:	7a5e                	ld	s4,496(sp)
    80004f80:	7abe                	ld	s5,488(sp)
    80004f82:	7b1e                	ld	s6,480(sp)
    80004f84:	6bfe                	ld	s7,472(sp)
    80004f86:	6c5e                	ld	s8,464(sp)
    80004f88:	6cbe                	ld	s9,456(sp)
    80004f8a:	6d1e                	ld	s10,448(sp)
    80004f8c:	bbb9                	j	80004cea <kexec+0x72>
    80004f8e:	7b1e                	ld	s6,480(sp)
    80004f90:	b3b1                	j	80004cdc <kexec+0x64>
    80004f92:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    80004f96:	df843583          	ld	a1,-520(s0)
    80004f9a:	855a                	mv	a0,s6
    80004f9c:	b3bfc0ef          	jal	80001ad6 <proc_freepagetable>
  if (ip) {
    80004fa0:	79fe                	ld	s3,504(sp)
    80004fa2:	7abe                	ld	s5,488(sp)
    80004fa4:	7b1e                	ld	s6,480(sp)
    80004fa6:	6bfe                	ld	s7,472(sp)
    80004fa8:	6c5e                	ld	s8,464(sp)
    80004faa:	6cbe                	ld	s9,456(sp)
    80004fac:	6d1e                	ld	s10,448(sp)
    80004fae:	7dfa                	ld	s11,440(sp)
    80004fb0:	b335                	j	80004cdc <kexec+0x64>
    80004fb2:	df243c23          	sd	s2,-520(s0)
    80004fb6:	b7c5                	j	80004f96 <kexec+0x31e>
    80004fb8:	df243c23          	sd	s2,-520(s0)
    80004fbc:	bfe9                	j	80004f96 <kexec+0x31e>
    80004fbe:	df243c23          	sd	s2,-520(s0)
    80004fc2:	bfd1                	j	80004f96 <kexec+0x31e>
    80004fc4:	df243c23          	sd	s2,-520(s0)
    80004fc8:	b7f9                	j	80004f96 <kexec+0x31e>
  sz = sz1;
    80004fca:	8c4a                	mv	s8,s2
    80004fcc:	b549                	j	80004e4e <kexec+0x1d6>
    80004fce:	8c4a                	mv	s8,s2
    80004fd0:	bdbd                	j	80004e4e <kexec+0x1d6>

0000000080004fd2 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004fd2:	7179                	addi	sp,sp,-48
    80004fd4:	f406                	sd	ra,40(sp)
    80004fd6:	f022                	sd	s0,32(sp)
    80004fd8:	ec26                	sd	s1,24(sp)
    80004fda:	e84a                	sd	s2,16(sp)
    80004fdc:	1800                	addi	s0,sp,48
    80004fde:	892e                	mv	s2,a1
    80004fe0:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004fe2:	fdc40593          	addi	a1,s0,-36
    80004fe6:	b1ffd0ef          	jal	80002b04 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80004fea:	fdc42703          	lw	a4,-36(s0)
    80004fee:	47bd                	li	a5,15
    80004ff0:	02e7ea63          	bltu	a5,a4,80005024 <argfd+0x52>
    80004ff4:	959fc0ef          	jal	8000194c <myproc>
    80004ff8:	fdc42703          	lw	a4,-36(s0)
    80004ffc:	00371793          	slli	a5,a4,0x3
    80005000:	0d078793          	addi	a5,a5,208
    80005004:	953e                	add	a0,a0,a5
    80005006:	611c                	ld	a5,0(a0)
    80005008:	c385                	beqz	a5,80005028 <argfd+0x56>
    return -1;
  if (pfd)
    8000500a:	00090463          	beqz	s2,80005012 <argfd+0x40>
    *pfd = fd;
    8000500e:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80005012:	4501                	li	a0,0
  if (pf)
    80005014:	c091                	beqz	s1,80005018 <argfd+0x46>
    *pf = f;
    80005016:	e09c                	sd	a5,0(s1)
}
    80005018:	70a2                	ld	ra,40(sp)
    8000501a:	7402                	ld	s0,32(sp)
    8000501c:	64e2                	ld	s1,24(sp)
    8000501e:	6942                	ld	s2,16(sp)
    80005020:	6145                	addi	sp,sp,48
    80005022:	8082                	ret
    return -1;
    80005024:	557d                	li	a0,-1
    80005026:	bfcd                	j	80005018 <argfd+0x46>
    80005028:	557d                	li	a0,-1
    8000502a:	b7fd                	j	80005018 <argfd+0x46>

000000008000502c <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    8000502c:	1101                	addi	sp,sp,-32
    8000502e:	ec06                	sd	ra,24(sp)
    80005030:	e822                	sd	s0,16(sp)
    80005032:	e426                	sd	s1,8(sp)
    80005034:	1000                	addi	s0,sp,32
    80005036:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80005038:	915fc0ef          	jal	8000194c <myproc>
    8000503c:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    8000503e:	0d050793          	addi	a5,a0,208
    80005042:	4501                	li	a0,0
    80005044:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80005046:	6398                	ld	a4,0(a5)
    80005048:	cb19                	beqz	a4,8000505e <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    8000504a:	2505                	addiw	a0,a0,1
    8000504c:	07a1                	addi	a5,a5,8
    8000504e:	fed51ce3          	bne	a0,a3,80005046 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005052:	557d                	li	a0,-1
}
    80005054:	60e2                	ld	ra,24(sp)
    80005056:	6442                	ld	s0,16(sp)
    80005058:	64a2                	ld	s1,8(sp)
    8000505a:	6105                	addi	sp,sp,32
    8000505c:	8082                	ret
      p->ofile[fd] = f;
    8000505e:	00351793          	slli	a5,a0,0x3
    80005062:	0d078793          	addi	a5,a5,208
    80005066:	963e                	add	a2,a2,a5
    80005068:	e204                	sd	s1,0(a2)
      return fd;
    8000506a:	b7ed                	j	80005054 <fdalloc+0x28>

000000008000506c <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    8000506c:	715d                	addi	sp,sp,-80
    8000506e:	e486                	sd	ra,72(sp)
    80005070:	e0a2                	sd	s0,64(sp)
    80005072:	fc26                	sd	s1,56(sp)
    80005074:	f84a                	sd	s2,48(sp)
    80005076:	f052                	sd	s4,32(sp)
    80005078:	ec56                	sd	s5,24(sp)
    8000507a:	e85a                	sd	s6,16(sp)
    8000507c:	0880                	addi	s0,sp,80
    8000507e:	8a2e                	mv	s4,a1
    80005080:	8ab2                	mv	s5,a2
    80005082:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    80005084:	fb040593          	addi	a1,s0,-80
    80005088:	dc3fe0ef          	jal	80003e4a <nameiparent>
    8000508c:	84aa                	mv	s1,a0
    8000508e:	12050f63          	beqz	a0,800051cc <create+0x160>
    return 0;

  ilock(dp);
    80005092:	d04fe0ef          	jal	80003596 <ilock>

  if (dp->nlink == 0) {
    80005096:	04a49783          	lh	a5,74(s1)
    8000509a:	cbb9                	beqz	a5,800050f0 <create+0x84>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    8000509c:	7761                	lui	a4,0xffff8
    8000509e:	0705                	addi	a4,a4,1 # ffffffffffff8001 <end+0xffffffff7ffd2341>
    800050a0:	97ba                	add	a5,a5,a4
    800050a2:	e781                	bnez	a5,800050aa <create+0x3e>
    800050a4:	fffa0793          	addi	a5,s4,-1
    800050a8:	cba9                	beqz	a5,800050fa <create+0x8e>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    800050aa:	4601                	li	a2,0
    800050ac:	fb040593          	addi	a1,s0,-80
    800050b0:	8526                	mv	a0,s1
    800050b2:	acdfe0ef          	jal	80003b7e <dirlookup>
    800050b6:	892a                	mv	s2,a0
    800050b8:	c939                	beqz	a0,8000510e <create+0xa2>
    iunlockput(dp);
    800050ba:	8526                	mv	a0,s1
    800050bc:	f2efe0ef          	jal	800037ea <iunlockput>
    ilock(ip);
    800050c0:	854a                	mv	a0,s2
    800050c2:	cd4fe0ef          	jal	80003596 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    800050c6:	4789                	li	a5,2
    800050c8:	02fa1e63          	bne	s4,a5,80005104 <create+0x98>
    800050cc:	04495783          	lhu	a5,68(s2)
    800050d0:	37f9                	addiw	a5,a5,-2
    800050d2:	17c2                	slli	a5,a5,0x30
    800050d4:	93c1                	srli	a5,a5,0x30
    800050d6:	4705                	li	a4,1
    800050d8:	02f76663          	bltu	a4,a5,80005104 <create+0x98>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    800050dc:	854a                	mv	a0,s2
    800050de:	60a6                	ld	ra,72(sp)
    800050e0:	6406                	ld	s0,64(sp)
    800050e2:	74e2                	ld	s1,56(sp)
    800050e4:	7942                	ld	s2,48(sp)
    800050e6:	7a02                	ld	s4,32(sp)
    800050e8:	6ae2                	ld	s5,24(sp)
    800050ea:	6b42                	ld	s6,16(sp)
    800050ec:	6161                	addi	sp,sp,80
    800050ee:	8082                	ret
    iunlockput(dp);
    800050f0:	8526                	mv	a0,s1
    800050f2:	ef8fe0ef          	jal	800037ea <iunlockput>
    return 0;
    800050f6:	4901                	li	s2,0
    800050f8:	b7d5                	j	800050dc <create+0x70>
    iunlockput(dp);
    800050fa:	8526                	mv	a0,s1
    800050fc:	eeefe0ef          	jal	800037ea <iunlockput>
    return 0;
    80005100:	4901                	li	s2,0
    80005102:	bfe9                	j	800050dc <create+0x70>
    iunlockput(ip);
    80005104:	854a                	mv	a0,s2
    80005106:	ee4fe0ef          	jal	800037ea <iunlockput>
    return 0;
    8000510a:	4901                	li	s2,0
    8000510c:	bfc1                	j	800050dc <create+0x70>
    8000510e:	f44e                	sd	s3,40(sp)
  if ((ip = ialloc(dp->dev, type)) == 0) {
    80005110:	85d2                	mv	a1,s4
    80005112:	4088                	lw	a0,0(s1)
    80005114:	b12fe0ef          	jal	80003426 <ialloc>
    80005118:	89aa                	mv	s3,a0
    8000511a:	cd1d                	beqz	a0,80005158 <create+0xec>
  ilock(ip);
    8000511c:	c7afe0ef          	jal	80003596 <ilock>
  ip->major = major;
    80005120:	05599323          	sh	s5,70(s3)
  ip->minor = minor;
    80005124:	05699423          	sh	s6,72(s3)
  ip->nlink = 1;
    80005128:	4705                	li	a4,1
    8000512a:	04e99523          	sh	a4,74(s3)
  iupdate(ip);
    8000512e:	854e                	mv	a0,s3
    80005130:	bb2fe0ef          	jal	800034e2 <iupdate>
  if (type == T_DIR) { // Create . and .. entries.
    80005134:	4705                	li	a4,1
    80005136:	02ea0763          	beq	s4,a4,80005164 <create+0xf8>
  if (dirlink(dp, name, ip->inum) < 0)
    8000513a:	0049a603          	lw	a2,4(s3)
    8000513e:	fb040593          	addi	a1,s0,-80
    80005142:	8526                	mv	a0,s1
    80005144:	c43fe0ef          	jal	80003d86 <dirlink>
    80005148:	06054563          	bltz	a0,800051b2 <create+0x146>
  iunlockput(dp);
    8000514c:	8526                	mv	a0,s1
    8000514e:	e9cfe0ef          	jal	800037ea <iunlockput>
  return ip;
    80005152:	894e                	mv	s2,s3
    80005154:	79a2                	ld	s3,40(sp)
    80005156:	b759                	j	800050dc <create+0x70>
    iunlockput(dp);
    80005158:	8526                	mv	a0,s1
    8000515a:	e90fe0ef          	jal	800037ea <iunlockput>
    return 0;
    8000515e:	894e                	mv	s2,s3
    80005160:	79a2                	ld	s3,40(sp)
    80005162:	bfad                	j	800050dc <create+0x70>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80005164:	0049a603          	lw	a2,4(s3)
    80005168:	00003597          	auipc	a1,0x3
    8000516c:	48058593          	addi	a1,a1,1152 # 800085e8 <etext+0x5e8>
    80005170:	854e                	mv	a0,s3
    80005172:	c15fe0ef          	jal	80003d86 <dirlink>
    80005176:	02054e63          	bltz	a0,800051b2 <create+0x146>
    8000517a:	40d0                	lw	a2,4(s1)
    8000517c:	00003597          	auipc	a1,0x3
    80005180:	47458593          	addi	a1,a1,1140 # 800085f0 <etext+0x5f0>
    80005184:	854e                	mv	a0,s3
    80005186:	c01fe0ef          	jal	80003d86 <dirlink>
    8000518a:	02054463          	bltz	a0,800051b2 <create+0x146>
  if (dirlink(dp, name, ip->inum) < 0)
    8000518e:	0049a603          	lw	a2,4(s3)
    80005192:	fb040593          	addi	a1,s0,-80
    80005196:	8526                	mv	a0,s1
    80005198:	beffe0ef          	jal	80003d86 <dirlink>
    8000519c:	00054b63          	bltz	a0,800051b2 <create+0x146>
    dp->nlink++; // for ".."
    800051a0:	04a4d783          	lhu	a5,74(s1)
    800051a4:	2785                	addiw	a5,a5,1
    800051a6:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800051aa:	8526                	mv	a0,s1
    800051ac:	b36fe0ef          	jal	800034e2 <iupdate>
    800051b0:	bf71                	j	8000514c <create+0xe0>
  ip->nlink = 0;
    800051b2:	04099523          	sh	zero,74(s3)
  iupdate(ip);
    800051b6:	854e                	mv	a0,s3
    800051b8:	b2afe0ef          	jal	800034e2 <iupdate>
  iunlockput(ip);
    800051bc:	854e                	mv	a0,s3
    800051be:	e2cfe0ef          	jal	800037ea <iunlockput>
  iunlockput(dp);
    800051c2:	8526                	mv	a0,s1
    800051c4:	e26fe0ef          	jal	800037ea <iunlockput>
  return 0;
    800051c8:	79a2                	ld	s3,40(sp)
    800051ca:	bf09                	j	800050dc <create+0x70>
    return 0;
    800051cc:	892a                	mv	s2,a0
    800051ce:	b739                	j	800050dc <create+0x70>

00000000800051d0 <sys_dup>:
{
    800051d0:	7179                	addi	sp,sp,-48
    800051d2:	f406                	sd	ra,40(sp)
    800051d4:	f022                	sd	s0,32(sp)
    800051d6:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    800051d8:	fd840613          	addi	a2,s0,-40
    800051dc:	4581                	li	a1,0
    800051de:	4501                	li	a0,0
    800051e0:	df3ff0ef          	jal	80004fd2 <argfd>
    return -1;
    800051e4:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    800051e6:	02054363          	bltz	a0,8000520c <sys_dup+0x3c>
    800051ea:	ec26                	sd	s1,24(sp)
    800051ec:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    800051ee:	fd843483          	ld	s1,-40(s0)
    800051f2:	8526                	mv	a0,s1
    800051f4:	e39ff0ef          	jal	8000502c <fdalloc>
    800051f8:	892a                	mv	s2,a0
    return -1;
    800051fa:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    800051fc:	00054d63          	bltz	a0,80005216 <sys_dup+0x46>
  filedup(f);
    80005200:	8526                	mv	a0,s1
    80005202:	a80ff0ef          	jal	80004482 <filedup>
  return fd;
    80005206:	87ca                	mv	a5,s2
    80005208:	64e2                	ld	s1,24(sp)
    8000520a:	6942                	ld	s2,16(sp)
}
    8000520c:	853e                	mv	a0,a5
    8000520e:	70a2                	ld	ra,40(sp)
    80005210:	7402                	ld	s0,32(sp)
    80005212:	6145                	addi	sp,sp,48
    80005214:	8082                	ret
    80005216:	64e2                	ld	s1,24(sp)
    80005218:	6942                	ld	s2,16(sp)
    8000521a:	bfcd                	j	8000520c <sys_dup+0x3c>

000000008000521c <sys_read>:
{
    8000521c:	7179                	addi	sp,sp,-48
    8000521e:	f406                	sd	ra,40(sp)
    80005220:	f022                	sd	s0,32(sp)
    80005222:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005224:	fd840593          	addi	a1,s0,-40
    80005228:	4505                	li	a0,1
    8000522a:	8f7fd0ef          	jal	80002b20 <argaddr>
  argint(2, &n);
    8000522e:	fe440593          	addi	a1,s0,-28
    80005232:	4509                	li	a0,2
    80005234:	8d1fd0ef          	jal	80002b04 <argint>
  if (argfd(0, 0, &f) < 0)
    80005238:	fe840613          	addi	a2,s0,-24
    8000523c:	4581                	li	a1,0
    8000523e:	4501                	li	a0,0
    80005240:	d93ff0ef          	jal	80004fd2 <argfd>
    80005244:	87aa                	mv	a5,a0
    return -1;
    80005246:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005248:	0007ca63          	bltz	a5,8000525c <sys_read+0x40>
  return fileread(f, p, n);
    8000524c:	fe442603          	lw	a2,-28(s0)
    80005250:	fd843583          	ld	a1,-40(s0)
    80005254:	fe843503          	ld	a0,-24(s0)
    80005258:	c94ff0ef          	jal	800046ec <fileread>
}
    8000525c:	70a2                	ld	ra,40(sp)
    8000525e:	7402                	ld	s0,32(sp)
    80005260:	6145                	addi	sp,sp,48
    80005262:	8082                	ret

0000000080005264 <sys_write>:
{
    80005264:	7179                	addi	sp,sp,-48
    80005266:	f406                	sd	ra,40(sp)
    80005268:	f022                	sd	s0,32(sp)
    8000526a:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000526c:	fd840593          	addi	a1,s0,-40
    80005270:	4505                	li	a0,1
    80005272:	8affd0ef          	jal	80002b20 <argaddr>
  argint(2, &n);
    80005276:	fe440593          	addi	a1,s0,-28
    8000527a:	4509                	li	a0,2
    8000527c:	889fd0ef          	jal	80002b04 <argint>
  if (argfd(0, 0, &f) < 0)
    80005280:	fe840613          	addi	a2,s0,-24
    80005284:	4581                	li	a1,0
    80005286:	4501                	li	a0,0
    80005288:	d4bff0ef          	jal	80004fd2 <argfd>
    8000528c:	87aa                	mv	a5,a0
    return -1;
    8000528e:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005290:	0007ca63          	bltz	a5,800052a4 <sys_write+0x40>
  return filewrite(f, p, n);
    80005294:	fe442603          	lw	a2,-28(s0)
    80005298:	fd843583          	ld	a1,-40(s0)
    8000529c:	fe843503          	ld	a0,-24(s0)
    800052a0:	d1aff0ef          	jal	800047ba <filewrite>
}
    800052a4:	70a2                	ld	ra,40(sp)
    800052a6:	7402                	ld	s0,32(sp)
    800052a8:	6145                	addi	sp,sp,48
    800052aa:	8082                	ret

00000000800052ac <sys_close>:
{
    800052ac:	1101                	addi	sp,sp,-32
    800052ae:	ec06                	sd	ra,24(sp)
    800052b0:	e822                	sd	s0,16(sp)
    800052b2:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    800052b4:	fe040613          	addi	a2,s0,-32
    800052b8:	fec40593          	addi	a1,s0,-20
    800052bc:	4501                	li	a0,0
    800052be:	d15ff0ef          	jal	80004fd2 <argfd>
    return -1;
    800052c2:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    800052c4:	02054163          	bltz	a0,800052e6 <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    800052c8:	e84fc0ef          	jal	8000194c <myproc>
    800052cc:	fec42783          	lw	a5,-20(s0)
    800052d0:	078e                	slli	a5,a5,0x3
    800052d2:	0d078793          	addi	a5,a5,208
    800052d6:	953e                	add	a0,a0,a5
    800052d8:	00053023          	sd	zero,0(a0)
  fileclose(f);
    800052dc:	fe043503          	ld	a0,-32(s0)
    800052e0:	9e8ff0ef          	jal	800044c8 <fileclose>
  return 0;
    800052e4:	4781                	li	a5,0
}
    800052e6:	853e                	mv	a0,a5
    800052e8:	60e2                	ld	ra,24(sp)
    800052ea:	6442                	ld	s0,16(sp)
    800052ec:	6105                	addi	sp,sp,32
    800052ee:	8082                	ret

00000000800052f0 <sys_fstat>:
{
    800052f0:	1101                	addi	sp,sp,-32
    800052f2:	ec06                	sd	ra,24(sp)
    800052f4:	e822                	sd	s0,16(sp)
    800052f6:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    800052f8:	fe040593          	addi	a1,s0,-32
    800052fc:	4505                	li	a0,1
    800052fe:	823fd0ef          	jal	80002b20 <argaddr>
  if (argfd(0, 0, &f) < 0)
    80005302:	fe840613          	addi	a2,s0,-24
    80005306:	4581                	li	a1,0
    80005308:	4501                	li	a0,0
    8000530a:	cc9ff0ef          	jal	80004fd2 <argfd>
    8000530e:	87aa                	mv	a5,a0
    return -1;
    80005310:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005312:	0007c863          	bltz	a5,80005322 <sys_fstat+0x32>
  return filestat(f, st);
    80005316:	fe043583          	ld	a1,-32(s0)
    8000531a:	fe843503          	ld	a0,-24(s0)
    8000531e:	a6cff0ef          	jal	8000458a <filestat>
}
    80005322:	60e2                	ld	ra,24(sp)
    80005324:	6442                	ld	s0,16(sp)
    80005326:	6105                	addi	sp,sp,32
    80005328:	8082                	ret

000000008000532a <sys_link>:
{
    8000532a:	7169                	addi	sp,sp,-304
    8000532c:	f606                	sd	ra,296(sp)
    8000532e:	f222                	sd	s0,288(sp)
    80005330:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005332:	08000613          	li	a2,128
    80005336:	ed040593          	addi	a1,s0,-304
    8000533a:	4501                	li	a0,0
    8000533c:	801fd0ef          	jal	80002b3c <argstr>
    return -1;
    80005340:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005342:	10054163          	bltz	a0,80005444 <sys_link+0x11a>
    80005346:	08000613          	li	a2,128
    8000534a:	f5040593          	addi	a1,s0,-176
    8000534e:	4505                	li	a0,1
    80005350:	fecfd0ef          	jal	80002b3c <argstr>
    return -1;
    80005354:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005356:	0e054763          	bltz	a0,80005444 <sys_link+0x11a>
    8000535a:	ee26                	sd	s1,280(sp)
  begin_op();
    8000535c:	cb3fe0ef          	jal	8000400e <begin_op>
  if ((ip = namei(old)) == 0) {
    80005360:	ed040513          	addi	a0,s0,-304
    80005364:	acdfe0ef          	jal	80003e30 <namei>
    80005368:	84aa                	mv	s1,a0
    8000536a:	cd35                	beqz	a0,800053e6 <sys_link+0xbc>
  ilock(ip);
    8000536c:	a2afe0ef          	jal	80003596 <ilock>
  if (ip->type == T_DIR) {
    80005370:	04449703          	lh	a4,68(s1)
    80005374:	4785                	li	a5,1
    80005376:	06f70d63          	beq	a4,a5,800053f0 <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    8000537a:	04a49783          	lh	a5,74(s1)
    8000537e:	6721                	lui	a4,0x8
    80005380:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80005382:	06e78f63          	beq	a5,a4,80005400 <sys_link+0xd6>
    80005386:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005388:	2785                	addiw	a5,a5,1
    8000538a:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000538e:	8526                	mv	a0,s1
    80005390:	952fe0ef          	jal	800034e2 <iupdate>
  iunlock(ip);
    80005394:	8526                	mv	a0,s1
    80005396:	aaefe0ef          	jal	80003644 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    8000539a:	fd040593          	addi	a1,s0,-48
    8000539e:	f5040513          	addi	a0,s0,-176
    800053a2:	aa9fe0ef          	jal	80003e4a <nameiparent>
    800053a6:	892a                	mv	s2,a0
    800053a8:	c93d                	beqz	a0,8000541e <sys_link+0xf4>
  ilock(dp);
    800053aa:	9ecfe0ef          	jal	80003596 <ilock>
  if (dp->nlink == 0) {
    800053ae:	04a91783          	lh	a5,74(s2)
    800053b2:	cfb9                	beqz	a5,80005410 <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    800053b4:	854a                	mv	a0,s2
    800053b6:	00092703          	lw	a4,0(s2)
    800053ba:	409c                	lw	a5,0(s1)
    800053bc:	04f71e63          	bne	a4,a5,80005418 <sys_link+0xee>
    800053c0:	40d0                	lw	a2,4(s1)
    800053c2:	fd040593          	addi	a1,s0,-48
    800053c6:	9c1fe0ef          	jal	80003d86 <dirlink>
    800053ca:	04054763          	bltz	a0,80005418 <sys_link+0xee>
  iunlockput(dp);
    800053ce:	854a                	mv	a0,s2
    800053d0:	c1afe0ef          	jal	800037ea <iunlockput>
  iput(ip);
    800053d4:	8526                	mv	a0,s1
    800053d6:	b42fe0ef          	jal	80003718 <iput>
  end_op();
    800053da:	cc1fe0ef          	jal	8000409a <end_op>
  return 0;
    800053de:	4781                	li	a5,0
    800053e0:	64f2                	ld	s1,280(sp)
    800053e2:	6952                	ld	s2,272(sp)
    800053e4:	a085                	j	80005444 <sys_link+0x11a>
    end_op();
    800053e6:	cb5fe0ef          	jal	8000409a <end_op>
    return -1;
    800053ea:	57fd                	li	a5,-1
    800053ec:	64f2                	ld	s1,280(sp)
    800053ee:	a899                	j	80005444 <sys_link+0x11a>
    iunlockput(ip);
    800053f0:	8526                	mv	a0,s1
    800053f2:	bf8fe0ef          	jal	800037ea <iunlockput>
    end_op();
    800053f6:	ca5fe0ef          	jal	8000409a <end_op>
    return -1;
    800053fa:	57fd                	li	a5,-1
    800053fc:	64f2                	ld	s1,280(sp)
    800053fe:	a099                	j	80005444 <sys_link+0x11a>
    iunlockput(ip);
    80005400:	8526                	mv	a0,s1
    80005402:	be8fe0ef          	jal	800037ea <iunlockput>
    end_op();
    80005406:	c95fe0ef          	jal	8000409a <end_op>
    return -1;
    8000540a:	57fd                	li	a5,-1
    8000540c:	64f2                	ld	s1,280(sp)
    8000540e:	a81d                	j	80005444 <sys_link+0x11a>
    iunlockput(dp);
    80005410:	854a                	mv	a0,s2
    80005412:	bd8fe0ef          	jal	800037ea <iunlockput>
    goto bad;
    80005416:	a021                	j	8000541e <sys_link+0xf4>
    iunlockput(dp);
    80005418:	854a                	mv	a0,s2
    8000541a:	bd0fe0ef          	jal	800037ea <iunlockput>
  ilock(ip);
    8000541e:	8526                	mv	a0,s1
    80005420:	976fe0ef          	jal	80003596 <ilock>
  ip->nlink--;
    80005424:	04a4d783          	lhu	a5,74(s1)
    80005428:	37fd                	addiw	a5,a5,-1
    8000542a:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000542e:	8526                	mv	a0,s1
    80005430:	8b2fe0ef          	jal	800034e2 <iupdate>
  iunlockput(ip);
    80005434:	8526                	mv	a0,s1
    80005436:	bb4fe0ef          	jal	800037ea <iunlockput>
  end_op();
    8000543a:	c61fe0ef          	jal	8000409a <end_op>
  return -1;
    8000543e:	57fd                	li	a5,-1
    80005440:	64f2                	ld	s1,280(sp)
    80005442:	6952                	ld	s2,272(sp)
}
    80005444:	853e                	mv	a0,a5
    80005446:	70b2                	ld	ra,296(sp)
    80005448:	7412                	ld	s0,288(sp)
    8000544a:	6155                	addi	sp,sp,304
    8000544c:	8082                	ret

000000008000544e <sys_unlink>:
{
    8000544e:	7151                	addi	sp,sp,-240
    80005450:	f586                	sd	ra,232(sp)
    80005452:	f1a2                	sd	s0,224(sp)
    80005454:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80005456:	08000613          	li	a2,128
    8000545a:	f3040593          	addi	a1,s0,-208
    8000545e:	4501                	li	a0,0
    80005460:	edcfd0ef          	jal	80002b3c <argstr>
    80005464:	14054d63          	bltz	a0,800055be <sys_unlink+0x170>
    80005468:	eda6                	sd	s1,216(sp)
  begin_op();
    8000546a:	ba5fe0ef          	jal	8000400e <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    8000546e:	fb040593          	addi	a1,s0,-80
    80005472:	f3040513          	addi	a0,s0,-208
    80005476:	9d5fe0ef          	jal	80003e4a <nameiparent>
    8000547a:	84aa                	mv	s1,a0
    8000547c:	c955                	beqz	a0,80005530 <sys_unlink+0xe2>
  ilock(dp);
    8000547e:	918fe0ef          	jal	80003596 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005482:	00003597          	auipc	a1,0x3
    80005486:	16658593          	addi	a1,a1,358 # 800085e8 <etext+0x5e8>
    8000548a:	fb040513          	addi	a0,s0,-80
    8000548e:	edafe0ef          	jal	80003b68 <namecmp>
    80005492:	10050b63          	beqz	a0,800055a8 <sys_unlink+0x15a>
    80005496:	00003597          	auipc	a1,0x3
    8000549a:	15a58593          	addi	a1,a1,346 # 800085f0 <etext+0x5f0>
    8000549e:	fb040513          	addi	a0,s0,-80
    800054a2:	ec6fe0ef          	jal	80003b68 <namecmp>
    800054a6:	10050163          	beqz	a0,800055a8 <sys_unlink+0x15a>
    800054aa:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    800054ac:	f2c40613          	addi	a2,s0,-212
    800054b0:	fb040593          	addi	a1,s0,-80
    800054b4:	8526                	mv	a0,s1
    800054b6:	ec8fe0ef          	jal	80003b7e <dirlookup>
    800054ba:	892a                	mv	s2,a0
    800054bc:	0e050563          	beqz	a0,800055a6 <sys_unlink+0x158>
    800054c0:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800054c2:	8d4fe0ef          	jal	80003596 <ilock>
  if (ip->nlink < 1)
    800054c6:	04a91783          	lh	a5,74(s2)
    800054ca:	06f05863          	blez	a5,8000553a <sys_unlink+0xec>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    800054ce:	04491703          	lh	a4,68(s2)
    800054d2:	4785                	li	a5,1
    800054d4:	06f70963          	beq	a4,a5,80005546 <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    800054d8:	fc040993          	addi	s3,s0,-64
    800054dc:	4641                	li	a2,16
    800054de:	4581                	li	a1,0
    800054e0:	854e                	mv	a0,s3
    800054e2:	807fb0ef          	jal	80000ce8 <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800054e6:	4741                	li	a4,16
    800054e8:	f2c42683          	lw	a3,-212(s0)
    800054ec:	864e                	mv	a2,s3
    800054ee:	4581                	li	a1,0
    800054f0:	8526                	mv	a0,s1
    800054f2:	d70fe0ef          	jal	80003a62 <writei>
    800054f6:	47c1                	li	a5,16
    800054f8:	08f51863          	bne	a0,a5,80005588 <sys_unlink+0x13a>
  if (ip->type == T_DIR) {
    800054fc:	04491703          	lh	a4,68(s2)
    80005500:	4785                	li	a5,1
    80005502:	08f70963          	beq	a4,a5,80005594 <sys_unlink+0x146>
  iunlockput(dp);
    80005506:	8526                	mv	a0,s1
    80005508:	ae2fe0ef          	jal	800037ea <iunlockput>
  ip->nlink--;
    8000550c:	04a95783          	lhu	a5,74(s2)
    80005510:	37fd                	addiw	a5,a5,-1
    80005512:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005516:	854a                	mv	a0,s2
    80005518:	fcbfd0ef          	jal	800034e2 <iupdate>
  iunlockput(ip);
    8000551c:	854a                	mv	a0,s2
    8000551e:	accfe0ef          	jal	800037ea <iunlockput>
  end_op();
    80005522:	b79fe0ef          	jal	8000409a <end_op>
  return 0;
    80005526:	4501                	li	a0,0
    80005528:	64ee                	ld	s1,216(sp)
    8000552a:	694e                	ld	s2,208(sp)
    8000552c:	69ae                	ld	s3,200(sp)
    8000552e:	a061                	j	800055b6 <sys_unlink+0x168>
    end_op();
    80005530:	b6bfe0ef          	jal	8000409a <end_op>
    return -1;
    80005534:	557d                	li	a0,-1
    80005536:	64ee                	ld	s1,216(sp)
    80005538:	a8bd                	j	800055b6 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    8000553a:	00003517          	auipc	a0,0x3
    8000553e:	0be50513          	addi	a0,a0,190 # 800085f8 <etext+0x5f8>
    80005542:	af2fb0ef          	jal	80000834 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005546:	04c92703          	lw	a4,76(s2)
    8000554a:	02000793          	li	a5,32
    8000554e:	f8e7f5e3          	bgeu	a5,a4,800054d8 <sys_unlink+0x8a>
    80005552:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005554:	4741                	li	a4,16
    80005556:	86ce                	mv	a3,s3
    80005558:	f1840613          	addi	a2,s0,-232
    8000555c:	4581                	li	a1,0
    8000555e:	854a                	mv	a0,s2
    80005560:	c10fe0ef          	jal	80003970 <readi>
    80005564:	47c1                	li	a5,16
    80005566:	00f51b63          	bne	a0,a5,8000557c <sys_unlink+0x12e>
    if (de.inum != 0)
    8000556a:	f1845783          	lhu	a5,-232(s0)
    8000556e:	ebb1                	bnez	a5,800055c2 <sys_unlink+0x174>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005570:	29c1                	addiw	s3,s3,16
    80005572:	04c92783          	lw	a5,76(s2)
    80005576:	fcf9efe3          	bltu	s3,a5,80005554 <sys_unlink+0x106>
    8000557a:	bfb9                	j	800054d8 <sys_unlink+0x8a>
      panic("isdirempty: readi");
    8000557c:	00003517          	auipc	a0,0x3
    80005580:	09450513          	addi	a0,a0,148 # 80008610 <etext+0x610>
    80005584:	ab0fb0ef          	jal	80000834 <panic>
    panic("unlink: writei");
    80005588:	00003517          	auipc	a0,0x3
    8000558c:	0a050513          	addi	a0,a0,160 # 80008628 <etext+0x628>
    80005590:	aa4fb0ef          	jal	80000834 <panic>
    dp->nlink--;
    80005594:	04a4d783          	lhu	a5,74(s1)
    80005598:	37fd                	addiw	a5,a5,-1
    8000559a:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000559e:	8526                	mv	a0,s1
    800055a0:	f43fd0ef          	jal	800034e2 <iupdate>
    800055a4:	b78d                	j	80005506 <sys_unlink+0xb8>
    800055a6:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800055a8:	8526                	mv	a0,s1
    800055aa:	a40fe0ef          	jal	800037ea <iunlockput>
  end_op();
    800055ae:	aedfe0ef          	jal	8000409a <end_op>
  return -1;
    800055b2:	557d                	li	a0,-1
    800055b4:	64ee                	ld	s1,216(sp)
}
    800055b6:	70ae                	ld	ra,232(sp)
    800055b8:	740e                	ld	s0,224(sp)
    800055ba:	616d                	addi	sp,sp,240
    800055bc:	8082                	ret
    return -1;
    800055be:	557d                	li	a0,-1
    800055c0:	bfdd                	j	800055b6 <sys_unlink+0x168>
    iunlockput(ip);
    800055c2:	854a                	mv	a0,s2
    800055c4:	a26fe0ef          	jal	800037ea <iunlockput>
    goto bad;
    800055c8:	694e                	ld	s2,208(sp)
    800055ca:	69ae                	ld	s3,200(sp)
    800055cc:	bff1                	j	800055a8 <sys_unlink+0x15a>

00000000800055ce <sys_open>:

uint64
sys_open(void)
{
    800055ce:	7131                	addi	sp,sp,-192
    800055d0:	fd06                	sd	ra,184(sp)
    800055d2:	f922                	sd	s0,176(sp)
    800055d4:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800055d6:	f4c40593          	addi	a1,s0,-180
    800055da:	4505                	li	a0,1
    800055dc:	d28fd0ef          	jal	80002b04 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800055e0:	08000613          	li	a2,128
    800055e4:	f5040593          	addi	a1,s0,-176
    800055e8:	4501                	li	a0,0
    800055ea:	d52fd0ef          	jal	80002b3c <argstr>
    800055ee:	87aa                	mv	a5,a0
    return -1;
    800055f0:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800055f2:	0a07c363          	bltz	a5,80005698 <sys_open+0xca>
    800055f6:	f526                	sd	s1,168(sp)

  begin_op();
    800055f8:	a17fe0ef          	jal	8000400e <begin_op>

  if (omode & O_CREATE) {
    800055fc:	f4c42783          	lw	a5,-180(s0)
    80005600:	2007f793          	andi	a5,a5,512
    80005604:	c3dd                	beqz	a5,800056aa <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    80005606:	4681                	li	a3,0
    80005608:	4601                	li	a2,0
    8000560a:	4589                	li	a1,2
    8000560c:	f5040513          	addi	a0,s0,-176
    80005610:	a5dff0ef          	jal	8000506c <create>
    80005614:	84aa                	mv	s1,a0
    if (ip == 0) {
    80005616:	c549                	beqz	a0,800056a0 <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    80005618:	04449703          	lh	a4,68(s1)
    8000561c:	478d                	li	a5,3
    8000561e:	00f71763          	bne	a4,a5,8000562c <sys_open+0x5e>
    80005622:	0464d703          	lhu	a4,70(s1)
    80005626:	47a5                	li	a5,9
    80005628:	0ae7ee63          	bltu	a5,a4,800056e4 <sys_open+0x116>
    8000562c:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    8000562e:	df7fe0ef          	jal	80004424 <filealloc>
    80005632:	892a                	mv	s2,a0
    80005634:	c561                	beqz	a0,800056fc <sys_open+0x12e>
    80005636:	ed4e                	sd	s3,152(sp)
    80005638:	9f5ff0ef          	jal	8000502c <fdalloc>
    8000563c:	89aa                	mv	s3,a0
    8000563e:	0a054b63          	bltz	a0,800056f4 <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80005642:	04449703          	lh	a4,68(s1)
    80005646:	478d                	li	a5,3
    80005648:	0cf70363          	beq	a4,a5,8000570e <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000564c:	4789                	li	a5,2
    8000564e:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005652:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005656:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    8000565a:	f4c42783          	lw	a5,-180(s0)
    8000565e:	0017f713          	andi	a4,a5,1
    80005662:	00174713          	xori	a4,a4,1
    80005666:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    8000566a:	0037f713          	andi	a4,a5,3
    8000566e:	00e03733          	snez	a4,a4
    80005672:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    80005676:	4007f793          	andi	a5,a5,1024
    8000567a:	c791                	beqz	a5,80005686 <sys_open+0xb8>
    8000567c:	04449703          	lh	a4,68(s1)
    80005680:	4789                	li	a5,2
    80005682:	08f70d63          	beq	a4,a5,8000571c <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    80005686:	8526                	mv	a0,s1
    80005688:	fbdfd0ef          	jal	80003644 <iunlock>
  end_op();
    8000568c:	a0ffe0ef          	jal	8000409a <end_op>

  return fd;
    80005690:	854e                	mv	a0,s3
    80005692:	74aa                	ld	s1,168(sp)
    80005694:	790a                	ld	s2,160(sp)
    80005696:	69ea                	ld	s3,152(sp)
}
    80005698:	70ea                	ld	ra,184(sp)
    8000569a:	744a                	ld	s0,176(sp)
    8000569c:	6129                	addi	sp,sp,192
    8000569e:	8082                	ret
      end_op();
    800056a0:	9fbfe0ef          	jal	8000409a <end_op>
      return -1;
    800056a4:	557d                	li	a0,-1
    800056a6:	74aa                	ld	s1,168(sp)
    800056a8:	bfc5                	j	80005698 <sys_open+0xca>
    if ((ip = namei(path)) == 0) {
    800056aa:	f5040513          	addi	a0,s0,-176
    800056ae:	f82fe0ef          	jal	80003e30 <namei>
    800056b2:	84aa                	mv	s1,a0
    800056b4:	c11d                	beqz	a0,800056da <sys_open+0x10c>
    ilock(ip);
    800056b6:	ee1fd0ef          	jal	80003596 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800056ba:	04449703          	lh	a4,68(s1)
    800056be:	4785                	li	a5,1
    800056c0:	f4f71ce3          	bne	a4,a5,80005618 <sys_open+0x4a>
    800056c4:	f4c42783          	lw	a5,-180(s0)
    800056c8:	d3b5                	beqz	a5,8000562c <sys_open+0x5e>
      iunlockput(ip);
    800056ca:	8526                	mv	a0,s1
    800056cc:	91efe0ef          	jal	800037ea <iunlockput>
      end_op();
    800056d0:	9cbfe0ef          	jal	8000409a <end_op>
      return -1;
    800056d4:	557d                	li	a0,-1
    800056d6:	74aa                	ld	s1,168(sp)
    800056d8:	b7c1                	j	80005698 <sys_open+0xca>
      end_op();
    800056da:	9c1fe0ef          	jal	8000409a <end_op>
      return -1;
    800056de:	557d                	li	a0,-1
    800056e0:	74aa                	ld	s1,168(sp)
    800056e2:	bf5d                	j	80005698 <sys_open+0xca>
    iunlockput(ip);
    800056e4:	8526                	mv	a0,s1
    800056e6:	904fe0ef          	jal	800037ea <iunlockput>
    end_op();
    800056ea:	9b1fe0ef          	jal	8000409a <end_op>
    return -1;
    800056ee:	557d                	li	a0,-1
    800056f0:	74aa                	ld	s1,168(sp)
    800056f2:	b75d                	j	80005698 <sys_open+0xca>
      fileclose(f);
    800056f4:	854a                	mv	a0,s2
    800056f6:	dd3fe0ef          	jal	800044c8 <fileclose>
    800056fa:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    800056fc:	8526                	mv	a0,s1
    800056fe:	8ecfe0ef          	jal	800037ea <iunlockput>
    end_op();
    80005702:	999fe0ef          	jal	8000409a <end_op>
    return -1;
    80005706:	557d                	li	a0,-1
    80005708:	74aa                	ld	s1,168(sp)
    8000570a:	790a                	ld	s2,160(sp)
    8000570c:	b771                	j	80005698 <sys_open+0xca>
    f->type = FD_DEVICE;
    8000570e:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005712:	04649783          	lh	a5,70(s1)
    80005716:	02f91223          	sh	a5,36(s2)
    8000571a:	bf35                	j	80005656 <sys_open+0x88>
    itrunc(ip);
    8000571c:	8526                	mv	a0,s1
    8000571e:	f67fd0ef          	jal	80003684 <itrunc>
    80005722:	b795                	j	80005686 <sys_open+0xb8>

0000000080005724 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005724:	7175                	addi	sp,sp,-144
    80005726:	e506                	sd	ra,136(sp)
    80005728:	e122                	sd	s0,128(sp)
    8000572a:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000572c:	8e3fe0ef          	jal	8000400e <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    80005730:	08000613          	li	a2,128
    80005734:	f7040593          	addi	a1,s0,-144
    80005738:	4501                	li	a0,0
    8000573a:	c02fd0ef          	jal	80002b3c <argstr>
    8000573e:	02054363          	bltz	a0,80005764 <sys_mkdir+0x40>
    80005742:	4681                	li	a3,0
    80005744:	4601                	li	a2,0
    80005746:	4585                	li	a1,1
    80005748:	f7040513          	addi	a0,s0,-144
    8000574c:	921ff0ef          	jal	8000506c <create>
    80005750:	c911                	beqz	a0,80005764 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005752:	898fe0ef          	jal	800037ea <iunlockput>
  end_op();
    80005756:	945fe0ef          	jal	8000409a <end_op>
  return 0;
    8000575a:	4501                	li	a0,0
}
    8000575c:	60aa                	ld	ra,136(sp)
    8000575e:	640a                	ld	s0,128(sp)
    80005760:	6149                	addi	sp,sp,144
    80005762:	8082                	ret
    end_op();
    80005764:	937fe0ef          	jal	8000409a <end_op>
    return -1;
    80005768:	557d                	li	a0,-1
    8000576a:	bfcd                	j	8000575c <sys_mkdir+0x38>

000000008000576c <sys_mknod>:

uint64
sys_mknod(void)
{
    8000576c:	7135                	addi	sp,sp,-160
    8000576e:	ed06                	sd	ra,152(sp)
    80005770:	e922                	sd	s0,144(sp)
    80005772:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005774:	89bfe0ef          	jal	8000400e <begin_op>
  argint(1, &major);
    80005778:	f6c40593          	addi	a1,s0,-148
    8000577c:	4505                	li	a0,1
    8000577e:	b86fd0ef          	jal	80002b04 <argint>
  argint(2, &minor);
    80005782:	f6840593          	addi	a1,s0,-152
    80005786:	4509                	li	a0,2
    80005788:	b7cfd0ef          	jal	80002b04 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    8000578c:	08000613          	li	a2,128
    80005790:	f7040593          	addi	a1,s0,-144
    80005794:	4501                	li	a0,0
    80005796:	ba6fd0ef          	jal	80002b3c <argstr>
    8000579a:	02054563          	bltz	a0,800057c4 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    8000579e:	f6841683          	lh	a3,-152(s0)
    800057a2:	f6c41603          	lh	a2,-148(s0)
    800057a6:	458d                	li	a1,3
    800057a8:	f7040513          	addi	a0,s0,-144
    800057ac:	8c1ff0ef          	jal	8000506c <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800057b0:	c911                	beqz	a0,800057c4 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800057b2:	838fe0ef          	jal	800037ea <iunlockput>
  end_op();
    800057b6:	8e5fe0ef          	jal	8000409a <end_op>
  return 0;
    800057ba:	4501                	li	a0,0
}
    800057bc:	60ea                	ld	ra,152(sp)
    800057be:	644a                	ld	s0,144(sp)
    800057c0:	610d                	addi	sp,sp,160
    800057c2:	8082                	ret
    end_op();
    800057c4:	8d7fe0ef          	jal	8000409a <end_op>
    return -1;
    800057c8:	557d                	li	a0,-1
    800057ca:	bfcd                	j	800057bc <sys_mknod+0x50>

00000000800057cc <sys_chdir>:

uint64
sys_chdir(void)
{
    800057cc:	7135                	addi	sp,sp,-160
    800057ce:	ed06                	sd	ra,152(sp)
    800057d0:	e922                	sd	s0,144(sp)
    800057d2:	e14a                	sd	s2,128(sp)
    800057d4:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800057d6:	976fc0ef          	jal	8000194c <myproc>
    800057da:	892a                	mv	s2,a0

  begin_op();
    800057dc:	833fe0ef          	jal	8000400e <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    800057e0:	08000613          	li	a2,128
    800057e4:	f6040593          	addi	a1,s0,-160
    800057e8:	4501                	li	a0,0
    800057ea:	b52fd0ef          	jal	80002b3c <argstr>
    800057ee:	04054363          	bltz	a0,80005834 <sys_chdir+0x68>
    800057f2:	e526                	sd	s1,136(sp)
    800057f4:	f6040513          	addi	a0,s0,-160
    800057f8:	e38fe0ef          	jal	80003e30 <namei>
    800057fc:	84aa                	mv	s1,a0
    800057fe:	c915                	beqz	a0,80005832 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005800:	d97fd0ef          	jal	80003596 <ilock>
  if (ip->type != T_DIR) {
    80005804:	04449703          	lh	a4,68(s1)
    80005808:	4785                	li	a5,1
    8000580a:	02f71963          	bne	a4,a5,8000583c <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    8000580e:	8526                	mv	a0,s1
    80005810:	e35fd0ef          	jal	80003644 <iunlock>
  iput(p->cwd);
    80005814:	15093503          	ld	a0,336(s2)
    80005818:	f01fd0ef          	jal	80003718 <iput>
  end_op();
    8000581c:	87ffe0ef          	jal	8000409a <end_op>
  p->cwd = ip;
    80005820:	14993823          	sd	s1,336(s2)
  return 0;
    80005824:	4501                	li	a0,0
    80005826:	64aa                	ld	s1,136(sp)
}
    80005828:	60ea                	ld	ra,152(sp)
    8000582a:	644a                	ld	s0,144(sp)
    8000582c:	690a                	ld	s2,128(sp)
    8000582e:	610d                	addi	sp,sp,160
    80005830:	8082                	ret
    80005832:	64aa                	ld	s1,136(sp)
    end_op();
    80005834:	867fe0ef          	jal	8000409a <end_op>
    return -1;
    80005838:	557d                	li	a0,-1
    8000583a:	b7fd                	j	80005828 <sys_chdir+0x5c>
    iunlockput(ip);
    8000583c:	8526                	mv	a0,s1
    8000583e:	fadfd0ef          	jal	800037ea <iunlockput>
    end_op();
    80005842:	859fe0ef          	jal	8000409a <end_op>
    return -1;
    80005846:	557d                	li	a0,-1
    80005848:	64aa                	ld	s1,136(sp)
    8000584a:	bff9                	j	80005828 <sys_chdir+0x5c>

000000008000584c <sys_exec>:

uint64
sys_exec(void)
{
    8000584c:	7105                	addi	sp,sp,-480
    8000584e:	ef86                	sd	ra,472(sp)
    80005850:	eba2                	sd	s0,464(sp)
    80005852:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005854:	e2840593          	addi	a1,s0,-472
    80005858:	4505                	li	a0,1
    8000585a:	ac6fd0ef          	jal	80002b20 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    8000585e:	08000613          	li	a2,128
    80005862:	f3040593          	addi	a1,s0,-208
    80005866:	4501                	li	a0,0
    80005868:	ad4fd0ef          	jal	80002b3c <argstr>
    8000586c:	87aa                	mv	a5,a0
    return -1;
    8000586e:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005870:	0e07c063          	bltz	a5,80005950 <sys_exec+0x104>
    80005874:	e7a6                	sd	s1,456(sp)
    80005876:	e3ca                	sd	s2,448(sp)
    80005878:	ff4e                	sd	s3,440(sp)
    8000587a:	fb52                	sd	s4,432(sp)
    8000587c:	f756                	sd	s5,424(sp)
    8000587e:	f35a                	sd	s6,416(sp)
    80005880:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005882:	e3040a13          	addi	s4,s0,-464
    80005886:	10000613          	li	a2,256
    8000588a:	4581                	li	a1,0
    8000588c:	8552                	mv	a0,s4
    8000588e:	c5afb0ef          	jal	80000ce8 <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    80005892:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005894:	89d2                	mv	s3,s4
    80005896:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005898:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000589c:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    8000589e:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    800058a2:	00391513          	slli	a0,s2,0x3
    800058a6:	85d6                	mv	a1,s5
    800058a8:	e2843783          	ld	a5,-472(s0)
    800058ac:	953e                	add	a0,a0,a5
    800058ae:	9cafd0ef          	jal	80002a78 <fetchaddr>
    800058b2:	02054663          	bltz	a0,800058de <sys_exec+0x92>
    if (uarg == 0) {
    800058b6:	e2043783          	ld	a5,-480(s0)
    800058ba:	c7a1                	beqz	a5,80005902 <sys_exec+0xb6>
    argv[i] = kalloc();
    800058bc:	a92fb0ef          	jal	80000b4e <kalloc>
    800058c0:	85aa                	mv	a1,a0
    800058c2:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    800058c6:	cd01                	beqz	a0,800058de <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    800058c8:	865a                	mv	a2,s6
    800058ca:	e2043503          	ld	a0,-480(s0)
    800058ce:	9f4fd0ef          	jal	80002ac2 <fetchstr>
    800058d2:	00054663          	bltz	a0,800058de <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    800058d6:	0905                	addi	s2,s2,1
    800058d8:	09a1                	addi	s3,s3,8
    800058da:	fd7914e3          	bne	s2,s7,800058a2 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800058de:	100a0a13          	addi	s4,s4,256
    800058e2:	6088                	ld	a0,0(s1)
    800058e4:	cd31                	beqz	a0,80005940 <sys_exec+0xf4>
    kfree(argv[i]);
    800058e6:	980fb0ef          	jal	80000a66 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800058ea:	04a1                	addi	s1,s1,8
    800058ec:	ff449be3          	bne	s1,s4,800058e2 <sys_exec+0x96>
  return -1;
    800058f0:	557d                	li	a0,-1
    800058f2:	64be                	ld	s1,456(sp)
    800058f4:	691e                	ld	s2,448(sp)
    800058f6:	79fa                	ld	s3,440(sp)
    800058f8:	7a5a                	ld	s4,432(sp)
    800058fa:	7aba                	ld	s5,424(sp)
    800058fc:	7b1a                	ld	s6,416(sp)
    800058fe:	6bfa                	ld	s7,408(sp)
    80005900:	a881                	j	80005950 <sys_exec+0x104>
      argv[i] = 0;
    80005902:	0009079b          	sext.w	a5,s2
    80005906:	e3040593          	addi	a1,s0,-464
    8000590a:	078e                	slli	a5,a5,0x3
    8000590c:	97ae                	add	a5,a5,a1
    8000590e:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005912:	f3040513          	addi	a0,s0,-208
    80005916:	b62ff0ef          	jal	80004c78 <kexec>
    8000591a:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000591c:	100a0a13          	addi	s4,s4,256
    80005920:	6088                	ld	a0,0(s1)
    80005922:	c511                	beqz	a0,8000592e <sys_exec+0xe2>
    kfree(argv[i]);
    80005924:	942fb0ef          	jal	80000a66 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005928:	04a1                	addi	s1,s1,8
    8000592a:	ff449be3          	bne	s1,s4,80005920 <sys_exec+0xd4>
  return ret;
    8000592e:	854a                	mv	a0,s2
    80005930:	64be                	ld	s1,456(sp)
    80005932:	691e                	ld	s2,448(sp)
    80005934:	79fa                	ld	s3,440(sp)
    80005936:	7a5a                	ld	s4,432(sp)
    80005938:	7aba                	ld	s5,424(sp)
    8000593a:	7b1a                	ld	s6,416(sp)
    8000593c:	6bfa                	ld	s7,408(sp)
    8000593e:	a809                	j	80005950 <sys_exec+0x104>
  return -1;
    80005940:	557d                	li	a0,-1
    80005942:	64be                	ld	s1,456(sp)
    80005944:	691e                	ld	s2,448(sp)
    80005946:	79fa                	ld	s3,440(sp)
    80005948:	7a5a                	ld	s4,432(sp)
    8000594a:	7aba                	ld	s5,424(sp)
    8000594c:	7b1a                	ld	s6,416(sp)
    8000594e:	6bfa                	ld	s7,408(sp)
}
    80005950:	60fe                	ld	ra,472(sp)
    80005952:	645e                	ld	s0,464(sp)
    80005954:	613d                	addi	sp,sp,480
    80005956:	8082                	ret

0000000080005958 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005958:	7139                	addi	sp,sp,-64
    8000595a:	fc06                	sd	ra,56(sp)
    8000595c:	f822                	sd	s0,48(sp)
    8000595e:	f426                	sd	s1,40(sp)
    80005960:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005962:	febfb0ef          	jal	8000194c <myproc>
    80005966:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005968:	fd840593          	addi	a1,s0,-40
    8000596c:	4501                	li	a0,0
    8000596e:	9b2fd0ef          	jal	80002b20 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005972:	fc840593          	addi	a1,s0,-56
    80005976:	fd040513          	addi	a0,s0,-48
    8000597a:	f7ffe0ef          	jal	800048f8 <pipealloc>
    return -1;
    8000597e:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005980:	0a054963          	bltz	a0,80005a32 <sys_pipe+0xda>
  fd0 = -1;
    80005984:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005988:	fd043503          	ld	a0,-48(s0)
    8000598c:	ea0ff0ef          	jal	8000502c <fdalloc>
    80005990:	fca42223          	sw	a0,-60(s0)
    80005994:	08054663          	bltz	a0,80005a20 <sys_pipe+0xc8>
    80005998:	fc843503          	ld	a0,-56(s0)
    8000599c:	e90ff0ef          	jal	8000502c <fdalloc>
    800059a0:	fca42023          	sw	a0,-64(s0)
    800059a4:	06054463          	bltz	a0,80005a0c <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    800059a8:	4711                	li	a4,4
    800059aa:	fc440693          	addi	a3,s0,-60
    800059ae:	fd843603          	ld	a2,-40(s0)
    800059b2:	64ac                	ld	a1,72(s1)
    800059b4:	68a8                	ld	a0,80(s1)
    800059b6:	bd1fb0ef          	jal	80001586 <copyout>
    800059ba:	00054f63          	bltz	a0,800059d8 <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    800059be:	4711                	li	a4,4
    800059c0:	fc040693          	addi	a3,s0,-64
    800059c4:	fd843603          	ld	a2,-40(s0)
    800059c8:	963a                	add	a2,a2,a4
    800059ca:	64ac                	ld	a1,72(s1)
    800059cc:	68a8                	ld	a0,80(s1)
    800059ce:	bb9fb0ef          	jal	80001586 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800059d2:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    800059d4:	04055f63          	bgez	a0,80005a32 <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    800059d8:	fc442783          	lw	a5,-60(s0)
    800059dc:	078e                	slli	a5,a5,0x3
    800059de:	0d078793          	addi	a5,a5,208
    800059e2:	97a6                	add	a5,a5,s1
    800059e4:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800059e8:	fc042783          	lw	a5,-64(s0)
    800059ec:	078e                	slli	a5,a5,0x3
    800059ee:	0d078793          	addi	a5,a5,208
    800059f2:	94be                	add	s1,s1,a5
    800059f4:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    800059f8:	fd043503          	ld	a0,-48(s0)
    800059fc:	acdfe0ef          	jal	800044c8 <fileclose>
    fileclose(wf);
    80005a00:	fc843503          	ld	a0,-56(s0)
    80005a04:	ac5fe0ef          	jal	800044c8 <fileclose>
    return -1;
    80005a08:	57fd                	li	a5,-1
    80005a0a:	a025                	j	80005a32 <sys_pipe+0xda>
    if (fd0 >= 0)
    80005a0c:	fc442783          	lw	a5,-60(s0)
    80005a10:	0007c863          	bltz	a5,80005a20 <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80005a14:	078e                	slli	a5,a5,0x3
    80005a16:	0d078793          	addi	a5,a5,208
    80005a1a:	97a6                	add	a5,a5,s1
    80005a1c:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005a20:	fd043503          	ld	a0,-48(s0)
    80005a24:	aa5fe0ef          	jal	800044c8 <fileclose>
    fileclose(wf);
    80005a28:	fc843503          	ld	a0,-56(s0)
    80005a2c:	a9dfe0ef          	jal	800044c8 <fileclose>
    return -1;
    80005a30:	57fd                	li	a5,-1
}
    80005a32:	853e                	mv	a0,a5
    80005a34:	70e2                	ld	ra,56(sp)
    80005a36:	7442                	ld	s0,48(sp)
    80005a38:	74a2                	ld	s1,40(sp)
    80005a3a:	6121                	addi	sp,sp,64
    80005a3c:	8082                	ret

0000000080005a3e <sys_fdinfo>:

/* MODULE 3: File Descriptor Info */
uint64
sys_fdinfo(void)
{
    80005a3e:	7179                	addi	sp,sp,-48
    80005a40:	f406                	sd	ra,40(sp)
    80005a42:	f022                	sd	s0,32(sp)
    80005a44:	1800                	addi	s0,sp,48
  int fd;
  struct file *f;
  uint64 info_addr;

  argaddr(1, &info_addr);
    80005a46:	fd840593          	addi	a1,s0,-40
    80005a4a:	4505                	li	a0,1
    80005a4c:	8d4fd0ef          	jal	80002b20 <argaddr>
  if (info_addr == 0 || info_addr >= MAXVA)
    80005a50:	fd843703          	ld	a4,-40(s0)
    80005a54:	177d                	addi	a4,a4,-1
    80005a56:	f80007b7          	lui	a5,0xf8000
    80005a5a:	83e9                	srli	a5,a5,0x1a
    return -1;
    80005a5c:	557d                	li	a0,-1
  if (info_addr == 0 || info_addr >= MAXVA)
    80005a5e:	02e7e363          	bltu	a5,a4,80005a84 <sys_fdinfo+0x46>

  if (argfd(0, &fd, &f) < 0)
    80005a62:	fe040613          	addi	a2,s0,-32
    80005a66:	fec40593          	addi	a1,s0,-20
    80005a6a:	4501                	li	a0,0
    80005a6c:	d66ff0ef          	jal	80004fd2 <argfd>
    80005a70:	87aa                	mv	a5,a0
    return -1;
    80005a72:	557d                	li	a0,-1
  if (argfd(0, &fd, &f) < 0)
    80005a74:	0007c863          	bltz	a5,80005a84 <sys_fdinfo+0x46>

  return fileinfo(f, info_addr);
    80005a78:	fd843583          	ld	a1,-40(s0)
    80005a7c:	fe043503          	ld	a0,-32(s0)
    80005a80:	b7bfe0ef          	jal	800045fa <fileinfo>
}
    80005a84:	70a2                	ld	ra,40(sp)
    80005a86:	7402                	ld	s0,32(sp)
    80005a88:	6145                	addi	sp,sp,48
    80005a8a:	8082                	ret
    80005a8c:	0000                	unimp
	...

0000000080005a90 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005a90:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005a92:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005a94:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005a96:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005a98:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80005a9a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80005a9c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005a9e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005aa0:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005aa2:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005aa4:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005aa6:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005aa8:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80005aaa:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80005aac:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005aae:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005ab0:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005ab2:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005ab4:	ed3fc0ef          	jal	80002986 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005ab8:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80005aba:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80005abc:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005abe:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005ac0:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005ac2:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005ac4:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005ac6:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005ac8:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80005aca:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80005acc:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005ace:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005ad0:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005ad2:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005ad4:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005ad6:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005ad8:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80005ada:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80005adc:	10200073          	sret
    80005ae0:	0001                	nop
    80005ae2:	00000013          	nop
    80005ae6:	00000013          	nop
    80005aea:	00000013          	nop

0000000080005aee <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005aee:	1141                	addi	sp,sp,-16
    80005af0:	e406                	sd	ra,8(sp)
    80005af2:	e022                	sd	s0,0(sp)
    80005af4:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005af6:	0c000737          	lui	a4,0xc000
    80005afa:	4785                	li	a5,1
    80005afc:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80005afe:	c35c                	sw	a5,4(a4)
}
    80005b00:	60a2                	ld	ra,8(sp)
    80005b02:	6402                	ld	s0,0(sp)
    80005b04:	0141                	addi	sp,sp,16
    80005b06:	8082                	ret

0000000080005b08 <plicinithart>:

void
plicinithart(void)
{
    80005b08:	1141                	addi	sp,sp,-16
    80005b0a:	e406                	sd	ra,8(sp)
    80005b0c:	e022                	sd	s0,0(sp)
    80005b0e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005b10:	e09fb0ef          	jal	80001918 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80005b14:	0085179b          	slliw	a5,a0,0x8
    80005b18:	0c002737          	lui	a4,0xc002
    80005b1c:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005b20:	97ba                	add	a5,a5,a4
    80005b22:	40200713          	li	a4,1026
    80005b26:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005b28:	00d5151b          	slliw	a0,a0,0xd
    80005b2c:	0c2017b7          	lui	a5,0xc201
    80005b30:	953e                	add	a0,a0,a5
    80005b32:	00052023          	sw	zero,0(a0)
}
    80005b36:	60a2                	ld	ra,8(sp)
    80005b38:	6402                	ld	s0,0(sp)
    80005b3a:	0141                	addi	sp,sp,16
    80005b3c:	8082                	ret

0000000080005b3e <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005b3e:	1141                	addi	sp,sp,-16
    80005b40:	e406                	sd	ra,8(sp)
    80005b42:	e022                	sd	s0,0(sp)
    80005b44:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005b46:	dd3fb0ef          	jal	80001918 <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    80005b4a:	00d5151b          	slliw	a0,a0,0xd
    80005b4e:	0c2017b7          	lui	a5,0xc201
    80005b52:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005b54:	953e                	add	a0,a0,a5
    80005b56:	4108                	lw	a0,0(a0)
  return irq;
}
    80005b58:	60a2                	ld	ra,8(sp)
    80005b5a:	6402                	ld	s0,0(sp)
    80005b5c:	0141                	addi	sp,sp,16
    80005b5e:	8082                	ret

0000000080005b60 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005b60:	1101                	addi	sp,sp,-32
    80005b62:	ec06                	sd	ra,24(sp)
    80005b64:	e822                	sd	s0,16(sp)
    80005b66:	e426                	sd	s1,8(sp)
    80005b68:	1000                	addi	s0,sp,32
    80005b6a:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005b6c:	dadfb0ef          	jal	80001918 <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005b70:	00d5179b          	slliw	a5,a0,0xd
    80005b74:	0c201737          	lui	a4,0xc201
    80005b78:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    80005b7a:	97ba                	add	a5,a5,a4
    80005b7c:	c384                	sw	s1,0(a5)
}
    80005b7e:	60e2                	ld	ra,24(sp)
    80005b80:	6442                	ld	s0,16(sp)
    80005b82:	64a2                	ld	s1,8(sp)
    80005b84:	6105                	addi	sp,sp,32
    80005b86:	8082                	ret

0000000080005b88 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005b88:	1141                	addi	sp,sp,-16
    80005b8a:	e406                	sd	ra,8(sp)
    80005b8c:	e022                	sd	s0,0(sp)
    80005b8e:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005b90:	479d                	li	a5,7
    80005b92:	04a7ca63          	blt	a5,a0,80005be6 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005b96:	00020797          	auipc	a5,0x20
    80005b9a:	d5278793          	addi	a5,a5,-686 # 800258e8 <disk>
    80005b9e:	97aa                	add	a5,a5,a0
    80005ba0:	0187c783          	lbu	a5,24(a5)
    80005ba4:	e7b9                	bnez	a5,80005bf2 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005ba6:	00451693          	slli	a3,a0,0x4
    80005baa:	00020797          	auipc	a5,0x20
    80005bae:	d3e78793          	addi	a5,a5,-706 # 800258e8 <disk>
    80005bb2:	6398                	ld	a4,0(a5)
    80005bb4:	9736                	add	a4,a4,a3
    80005bb6:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005bba:	6398                	ld	a4,0(a5)
    80005bbc:	9736                	add	a4,a4,a3
    80005bbe:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005bc2:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005bc6:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005bca:	97aa                	add	a5,a5,a0
    80005bcc:	4705                	li	a4,1
    80005bce:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005bd2:	00020517          	auipc	a0,0x20
    80005bd6:	d2e50513          	addi	a0,a0,-722 # 80025900 <disk+0x18>
    80005bda:	c48fc0ef          	jal	80002022 <wakeup>
}
    80005bde:	60a2                	ld	ra,8(sp)
    80005be0:	6402                	ld	s0,0(sp)
    80005be2:	0141                	addi	sp,sp,16
    80005be4:	8082                	ret
    panic("free_desc 1");
    80005be6:	00003517          	auipc	a0,0x3
    80005bea:	a5250513          	addi	a0,a0,-1454 # 80008638 <etext+0x638>
    80005bee:	c47fa0ef          	jal	80000834 <panic>
    panic("free_desc 2");
    80005bf2:	00003517          	auipc	a0,0x3
    80005bf6:	a5650513          	addi	a0,a0,-1450 # 80008648 <etext+0x648>
    80005bfa:	c3bfa0ef          	jal	80000834 <panic>

0000000080005bfe <virtio_disk_init>:
{
    80005bfe:	1101                	addi	sp,sp,-32
    80005c00:	ec06                	sd	ra,24(sp)
    80005c02:	e822                	sd	s0,16(sp)
    80005c04:	e426                	sd	s1,8(sp)
    80005c06:	e04a                	sd	s2,0(sp)
    80005c08:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005c0a:	00003597          	auipc	a1,0x3
    80005c0e:	a4e58593          	addi	a1,a1,-1458 # 80008658 <etext+0x658>
    80005c12:	00020517          	auipc	a0,0x20
    80005c16:	dfe50513          	addi	a0,a0,-514 # 80025a10 <disk+0x128>
    80005c1a:	f8ffa0ef          	jal	80000ba8 <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005c1e:	100017b7          	lui	a5,0x10001
    80005c22:	4398                	lw	a4,0(a5)
    80005c24:	2701                	sext.w	a4,a4
    80005c26:	747277b7          	lui	a5,0x74727
    80005c2a:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005c2e:	14f71863          	bne	a4,a5,80005d7e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005c32:	100017b7          	lui	a5,0x10001
    80005c36:	43dc                	lw	a5,4(a5)
    80005c38:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005c3a:	4709                	li	a4,2
    80005c3c:	14e79163          	bne	a5,a4,80005d7e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005c40:	100017b7          	lui	a5,0x10001
    80005c44:	479c                	lw	a5,8(a5)
    80005c46:	2781                	sext.w	a5,a5
    80005c48:	12e79b63          	bne	a5,a4,80005d7e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005c4c:	100017b7          	lui	a5,0x10001
    80005c50:	47d8                	lw	a4,12(a5)
    80005c52:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005c54:	554d47b7          	lui	a5,0x554d4
    80005c58:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005c5c:	12f71163          	bne	a4,a5,80005d7e <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005c60:	100017b7          	lui	a5,0x10001
    80005c64:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005c68:	4705                	li	a4,1
    80005c6a:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005c6c:	470d                	li	a4,3
    80005c6e:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005c70:	10001737          	lui	a4,0x10001
    80005c74:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005c76:	c7ffe6b7          	lui	a3,0xc7ffe
    80005c7a:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fd889f>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005c7e:	8f75                	and	a4,a4,a3
    80005c80:	100016b7          	lui	a3,0x10001
    80005c84:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005c86:	472d                	li	a4,11
    80005c88:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005c8a:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005c8e:	439c                	lw	a5,0(a5)
    80005c90:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005c94:	8ba1                	andi	a5,a5,8
    80005c96:	0e078a63          	beqz	a5,80005d8a <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005c9a:	100017b7          	lui	a5,0x10001
    80005c9e:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005ca2:	43fc                	lw	a5,68(a5)
    80005ca4:	2781                	sext.w	a5,a5
    80005ca6:	0e079863          	bnez	a5,80005d96 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005caa:	100017b7          	lui	a5,0x10001
    80005cae:	5bdc                	lw	a5,52(a5)
    80005cb0:	2781                	sext.w	a5,a5
  if (max == 0)
    80005cb2:	0e078863          	beqz	a5,80005da2 <virtio_disk_init+0x1a4>
  if (max < NUM)
    80005cb6:	471d                	li	a4,7
    80005cb8:	0ef77b63          	bgeu	a4,a5,80005dae <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80005cbc:	e93fa0ef          	jal	80000b4e <kalloc>
    80005cc0:	00020497          	auipc	s1,0x20
    80005cc4:	c2848493          	addi	s1,s1,-984 # 800258e8 <disk>
    80005cc8:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005cca:	e85fa0ef          	jal	80000b4e <kalloc>
    80005cce:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80005cd0:	e7ffa0ef          	jal	80000b4e <kalloc>
    80005cd4:	87aa                	mv	a5,a0
    80005cd6:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80005cd8:	6088                	ld	a0,0(s1)
    80005cda:	0e050063          	beqz	a0,80005dba <virtio_disk_init+0x1bc>
    80005cde:	00020717          	auipc	a4,0x20
    80005ce2:	c1273703          	ld	a4,-1006(a4) # 800258f0 <disk+0x8>
    80005ce6:	cb71                	beqz	a4,80005dba <virtio_disk_init+0x1bc>
    80005ce8:	cbe9                	beqz	a5,80005dba <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80005cea:	6605                	lui	a2,0x1
    80005cec:	4581                	li	a1,0
    80005cee:	ffbfa0ef          	jal	80000ce8 <memset>
  memset(disk.avail, 0, PGSIZE);
    80005cf2:	00020497          	auipc	s1,0x20
    80005cf6:	bf648493          	addi	s1,s1,-1034 # 800258e8 <disk>
    80005cfa:	6605                	lui	a2,0x1
    80005cfc:	4581                	li	a1,0
    80005cfe:	6488                	ld	a0,8(s1)
    80005d00:	fe9fa0ef          	jal	80000ce8 <memset>
  memset(disk.used, 0, PGSIZE);
    80005d04:	6605                	lui	a2,0x1
    80005d06:	4581                	li	a1,0
    80005d08:	6888                	ld	a0,16(s1)
    80005d0a:	fdffa0ef          	jal	80000ce8 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005d0e:	100017b7          	lui	a5,0x10001
    80005d12:	4721                	li	a4,8
    80005d14:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005d16:	4098                	lw	a4,0(s1)
    80005d18:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005d1c:	40d8                	lw	a4,4(s1)
    80005d1e:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005d22:	649c                	ld	a5,8(s1)
    80005d24:	0007869b          	sext.w	a3,a5
    80005d28:	10001737          	lui	a4,0x10001
    80005d2c:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005d30:	9781                	srai	a5,a5,0x20
    80005d32:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005d36:	689c                	ld	a5,16(s1)
    80005d38:	0007869b          	sext.w	a3,a5
    80005d3c:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005d40:	9781                	srai	a5,a5,0x20
    80005d42:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005d46:	4785                	li	a5,1
    80005d48:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005d4a:	00f48c23          	sb	a5,24(s1)
    80005d4e:	00f48ca3          	sb	a5,25(s1)
    80005d52:	00f48d23          	sb	a5,26(s1)
    80005d56:	00f48da3          	sb	a5,27(s1)
    80005d5a:	00f48e23          	sb	a5,28(s1)
    80005d5e:	00f48ea3          	sb	a5,29(s1)
    80005d62:	00f48f23          	sb	a5,30(s1)
    80005d66:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005d6a:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005d6e:	07272823          	sw	s2,112(a4)
}
    80005d72:	60e2                	ld	ra,24(sp)
    80005d74:	6442                	ld	s0,16(sp)
    80005d76:	64a2                	ld	s1,8(sp)
    80005d78:	6902                	ld	s2,0(sp)
    80005d7a:	6105                	addi	sp,sp,32
    80005d7c:	8082                	ret
    panic("could not find virtio disk");
    80005d7e:	00003517          	auipc	a0,0x3
    80005d82:	8ea50513          	addi	a0,a0,-1814 # 80008668 <etext+0x668>
    80005d86:	aaffa0ef          	jal	80000834 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005d8a:	00003517          	auipc	a0,0x3
    80005d8e:	8fe50513          	addi	a0,a0,-1794 # 80008688 <etext+0x688>
    80005d92:	aa3fa0ef          	jal	80000834 <panic>
    panic("virtio disk should not be ready");
    80005d96:	00003517          	auipc	a0,0x3
    80005d9a:	91250513          	addi	a0,a0,-1774 # 800086a8 <etext+0x6a8>
    80005d9e:	a97fa0ef          	jal	80000834 <panic>
    panic("virtio disk has no queue 0");
    80005da2:	00003517          	auipc	a0,0x3
    80005da6:	92650513          	addi	a0,a0,-1754 # 800086c8 <etext+0x6c8>
    80005daa:	a8bfa0ef          	jal	80000834 <panic>
    panic("virtio disk max queue too short");
    80005dae:	00003517          	auipc	a0,0x3
    80005db2:	93a50513          	addi	a0,a0,-1734 # 800086e8 <etext+0x6e8>
    80005db6:	a7ffa0ef          	jal	80000834 <panic>
    panic("virtio disk kalloc");
    80005dba:	00003517          	auipc	a0,0x3
    80005dbe:	94e50513          	addi	a0,a0,-1714 # 80008708 <etext+0x708>
    80005dc2:	a73fa0ef          	jal	80000834 <panic>

0000000080005dc6 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005dc6:	711d                	addi	sp,sp,-96
    80005dc8:	ec86                	sd	ra,88(sp)
    80005dca:	e8a2                	sd	s0,80(sp)
    80005dcc:	e4a6                	sd	s1,72(sp)
    80005dce:	e0ca                	sd	s2,64(sp)
    80005dd0:	fc4e                	sd	s3,56(sp)
    80005dd2:	f852                	sd	s4,48(sp)
    80005dd4:	f456                	sd	s5,40(sp)
    80005dd6:	f05a                	sd	s6,32(sp)
    80005dd8:	ec5e                	sd	s7,24(sp)
    80005dda:	e862                	sd	s8,16(sp)
    80005ddc:	1080                	addi	s0,sp,96
    80005dde:	89aa                	mv	s3,a0
    80005de0:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80005de2:	00c52b83          	lw	s7,12(a0)
    80005de6:	001b9b9b          	slliw	s7,s7,0x1
    80005dea:	1b82                	slli	s7,s7,0x20
    80005dec:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80005df0:	00020517          	auipc	a0,0x20
    80005df4:	c2050513          	addi	a0,a0,-992 # 80025a10 <disk+0x128>
    80005df8:	e31fa0ef          	jal	80000c28 <acquire>
  for (int i = 0; i < NUM; i++) {
    80005dfc:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005dfe:	00020a97          	auipc	s5,0x20
    80005e02:	aeaa8a93          	addi	s5,s5,-1302 # 800258e8 <disk>
  for (int i = 0; i < 3; i++) {
    80005e06:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80005e08:	5c7d                	li	s8,-1
    80005e0a:	a8a5                	j	80005e82 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    80005e0c:	00fa8733          	add	a4,s5,a5
    80005e10:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80005e14:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80005e16:	0207c563          	bltz	a5,80005e40 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    80005e1a:	2905                	addiw	s2,s2,1
    80005e1c:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005e1e:	07490663          	beq	s2,s4,80005e8a <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    80005e22:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80005e24:	00020717          	auipc	a4,0x20
    80005e28:	ac470713          	addi	a4,a4,-1340 # 800258e8 <disk>
    80005e2c:	4781                	li	a5,0
    if (disk.free[i]) {
    80005e2e:	01874683          	lbu	a3,24(a4)
    80005e32:	fee9                	bnez	a3,80005e0c <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    80005e34:	2785                	addiw	a5,a5,1
    80005e36:	0705                	addi	a4,a4,1
    80005e38:	fe979be3          	bne	a5,s1,80005e2e <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80005e3c:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80005e40:	01205d63          	blez	s2,80005e5a <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005e44:	fa042503          	lw	a0,-96(s0)
    80005e48:	d41ff0ef          	jal	80005b88 <free_desc>
      for (int j = 0; j < i; j++)
    80005e4c:	4785                	li	a5,1
    80005e4e:	0127d663          	bge	a5,s2,80005e5a <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005e52:	fa442503          	lw	a0,-92(s0)
    80005e56:	d33ff0ef          	jal	80005b88 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    80005e5a:	00020517          	auipc	a0,0x20
    80005e5e:	aa650513          	addi	a0,a0,-1370 # 80025900 <disk+0x18>
    80005e62:	954fc0ef          	jal	80001fb6 <sleep_prepare>
    release(&disk.vdisk_lock);
    80005e66:	00020517          	auipc	a0,0x20
    80005e6a:	baa50513          	addi	a0,a0,-1110 # 80025a10 <disk+0x128>
    80005e6e:	e43fa0ef          	jal	80000cb0 <release>
    sleep();
    80005e72:	980fc0ef          	jal	80001ff2 <sleep>
    acquire(&disk.vdisk_lock);
    80005e76:	00020517          	auipc	a0,0x20
    80005e7a:	b9a50513          	addi	a0,a0,-1126 # 80025a10 <disk+0x128>
    80005e7e:	dabfa0ef          	jal	80000c28 <acquire>
  for (int i = 0; i < 3; i++) {
    80005e82:	fa040613          	addi	a2,s0,-96
    80005e86:	4901                	li	s2,0
    80005e88:	bf69                	j	80005e22 <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005e8a:	fa042503          	lw	a0,-96(s0)
    80005e8e:	00451693          	slli	a3,a0,0x4

  if (write)
    80005e92:	00020797          	auipc	a5,0x20
    80005e96:	a5678793          	addi	a5,a5,-1450 # 800258e8 <disk>
    80005e9a:	00451713          	slli	a4,a0,0x4
    80005e9e:	0a070713          	addi	a4,a4,160
    80005ea2:	973e                	add	a4,a4,a5
    80005ea4:	01603633          	snez	a2,s6
    80005ea8:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005eaa:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005eae:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80005eb2:	6398                	ld	a4,0(a5)
    80005eb4:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005eb6:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80005eba:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    80005ebc:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005ebe:	6390                	ld	a2,0(a5)
    80005ec0:	00d60833          	add	a6,a2,a3
    80005ec4:	4741                	li	a4,16
    80005ec6:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005eca:	4585                	li	a1,1
    80005ecc:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80005ed0:	fa442703          	lw	a4,-92(s0)
    80005ed4:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80005ed8:	0712                	slli	a4,a4,0x4
    80005eda:	963a                	add	a2,a2,a4
    80005edc:	05898813          	addi	a6,s3,88
    80005ee0:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005ee4:	0007b883          	ld	a7,0(a5)
    80005ee8:	9746                	add	a4,a4,a7
    80005eea:	40000613          	li	a2,1024
    80005eee:	c710                	sw	a2,8(a4)
  if (write)
    80005ef0:	001b3613          	seqz	a2,s6
    80005ef4:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005ef8:	8e4d                	or	a2,a2,a1
    80005efa:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005efe:	fa842603          	lw	a2,-88(s0)
    80005f02:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005f06:	00451813          	slli	a6,a0,0x4
    80005f0a:	02080813          	addi	a6,a6,32
    80005f0e:	983e                	add	a6,a6,a5
    80005f10:	577d                	li	a4,-1
    80005f12:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80005f16:	0612                	slli	a2,a2,0x4
    80005f18:	98b2                	add	a7,a7,a2
    80005f1a:	03068713          	addi	a4,a3,48
    80005f1e:	973e                	add	a4,a4,a5
    80005f20:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005f24:	6398                	ld	a4,0(a5)
    80005f26:	9732                	add	a4,a4,a2
    80005f28:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005f2a:	4689                	li	a3,2
    80005f2c:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005f30:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005f34:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80005f38:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005f3c:	6794                	ld	a3,8(a5)
    80005f3e:	0026d703          	lhu	a4,2(a3)
    80005f42:	8b1d                	andi	a4,a4,7
    80005f44:	0706                	slli	a4,a4,0x1
    80005f46:	96ba                	add	a3,a3,a4
    80005f48:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80005f4c:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005f50:	6798                	ld	a4,8(a5)
    80005f52:	00275783          	lhu	a5,2(a4)
    80005f56:	2785                	addiw	a5,a5,1
    80005f58:	00f71123          	sh	a5,2(a4)
    80005f5c:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005f60:	100017b7          	lui	a5,0x10001
    80005f64:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80005f68:	0049a783          	lw	a5,4(s3)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    80005f6c:	00020497          	auipc	s1,0x20
    80005f70:	aa448493          	addi	s1,s1,-1372 # 80025a10 <disk+0x128>
  while (b->disk == 1) {
    80005f74:	892e                	mv	s2,a1
    80005f76:	02b79163          	bne	a5,a1,80005f98 <virtio_disk_rw+0x1d2>
    sleep_prepare(b);
    80005f7a:	854e                	mv	a0,s3
    80005f7c:	83afc0ef          	jal	80001fb6 <sleep_prepare>
    release(&disk.vdisk_lock);
    80005f80:	8526                	mv	a0,s1
    80005f82:	d2ffa0ef          	jal	80000cb0 <release>
    sleep();
    80005f86:	86cfc0ef          	jal	80001ff2 <sleep>
    acquire(&disk.vdisk_lock);
    80005f8a:	8526                	mv	a0,s1
    80005f8c:	c9dfa0ef          	jal	80000c28 <acquire>
  while (b->disk == 1) {
    80005f90:	0049a783          	lw	a5,4(s3)
    80005f94:	ff2783e3          	beq	a5,s2,80005f7a <virtio_disk_rw+0x1b4>
  }

  disk.info[idx[0]].b = 0;
    80005f98:	fa042903          	lw	s2,-96(s0)
    80005f9c:	00491713          	slli	a4,s2,0x4
    80005fa0:	02070713          	addi	a4,a4,32
    80005fa4:	00020797          	auipc	a5,0x20
    80005fa8:	94478793          	addi	a5,a5,-1724 # 800258e8 <disk>
    80005fac:	97ba                	add	a5,a5,a4
    80005fae:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005fb2:	00020997          	auipc	s3,0x20
    80005fb6:	93698993          	addi	s3,s3,-1738 # 800258e8 <disk>
    80005fba:	00491713          	slli	a4,s2,0x4
    80005fbe:	0009b783          	ld	a5,0(s3)
    80005fc2:	97ba                	add	a5,a5,a4
    80005fc4:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005fc8:	854a                	mv	a0,s2
    80005fca:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005fce:	bbbff0ef          	jal	80005b88 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80005fd2:	8885                	andi	s1,s1,1
    80005fd4:	f0fd                	bnez	s1,80005fba <virtio_disk_rw+0x1f4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005fd6:	00020517          	auipc	a0,0x20
    80005fda:	a3a50513          	addi	a0,a0,-1478 # 80025a10 <disk+0x128>
    80005fde:	cd3fa0ef          	jal	80000cb0 <release>
}
    80005fe2:	60e6                	ld	ra,88(sp)
    80005fe4:	6446                	ld	s0,80(sp)
    80005fe6:	64a6                	ld	s1,72(sp)
    80005fe8:	6906                	ld	s2,64(sp)
    80005fea:	79e2                	ld	s3,56(sp)
    80005fec:	7a42                	ld	s4,48(sp)
    80005fee:	7aa2                	ld	s5,40(sp)
    80005ff0:	7b02                	ld	s6,32(sp)
    80005ff2:	6be2                	ld	s7,24(sp)
    80005ff4:	6c42                	ld	s8,16(sp)
    80005ff6:	6125                	addi	sp,sp,96
    80005ff8:	8082                	ret

0000000080005ffa <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005ffa:	1101                	addi	sp,sp,-32
    80005ffc:	ec06                	sd	ra,24(sp)
    80005ffe:	e822                	sd	s0,16(sp)
    80006000:	e426                	sd	s1,8(sp)
    80006002:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006004:	00020497          	auipc	s1,0x20
    80006008:	8e448493          	addi	s1,s1,-1820 # 800258e8 <disk>
    8000600c:	00020517          	auipc	a0,0x20
    80006010:	a0450513          	addi	a0,a0,-1532 # 80025a10 <disk+0x128>
    80006014:	c15fa0ef          	jal	80000c28 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006018:	100017b7          	lui	a5,0x10001
    8000601c:	53bc                	lw	a5,96(a5)
    8000601e:	8b8d                	andi	a5,a5,3
    80006020:	10001737          	lui	a4,0x10001
    80006024:	d37c                	sw	a5,100(a4)
    80006026:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    8000602a:	689c                	ld	a5,16(s1)
    8000602c:	0204d703          	lhu	a4,32(s1)
    80006030:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80006034:	04f70863          	beq	a4,a5,80006084 <virtio_disk_intr+0x8a>
    80006038:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    8000603c:	6898                	ld	a4,16(s1)
    8000603e:	0204d783          	lhu	a5,32(s1)
    80006042:	8b9d                	andi	a5,a5,7
    80006044:	078e                	slli	a5,a5,0x3
    80006046:	97ba                	add	a5,a5,a4
    80006048:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    8000604a:	00479713          	slli	a4,a5,0x4
    8000604e:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    80006052:	9726                	add	a4,a4,s1
    80006054:	01074703          	lbu	a4,16(a4)
    80006058:	e329                	bnez	a4,8000609a <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    8000605a:	0792                	slli	a5,a5,0x4
    8000605c:	02078793          	addi	a5,a5,32
    80006060:	97a6                	add	a5,a5,s1
    80006062:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    80006064:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80006068:	fbbfb0ef          	jal	80002022 <wakeup>

    disk.used_idx += 1;
    8000606c:	0204d783          	lhu	a5,32(s1)
    80006070:	2785                	addiw	a5,a5,1
    80006072:	17c2                	slli	a5,a5,0x30
    80006074:	93c1                	srli	a5,a5,0x30
    80006076:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    8000607a:	6898                	ld	a4,16(s1)
    8000607c:	00275703          	lhu	a4,2(a4)
    80006080:	faf71ce3          	bne	a4,a5,80006038 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80006084:	00020517          	auipc	a0,0x20
    80006088:	98c50513          	addi	a0,a0,-1652 # 80025a10 <disk+0x128>
    8000608c:	c25fa0ef          	jal	80000cb0 <release>
}
    80006090:	60e2                	ld	ra,24(sp)
    80006092:	6442                	ld	s0,16(sp)
    80006094:	64a2                	ld	s1,8(sp)
    80006096:	6105                	addi	sp,sp,32
    80006098:	8082                	ret
      panic("virtio_disk_intr status");
    8000609a:	00002517          	auipc	a0,0x2
    8000609e:	68650513          	addi	a0,a0,1670 # 80008720 <etext+0x720>
    800060a2:	f92fa0ef          	jal	80000834 <panic>

00000000800060a6 <shminit>:
  struct shm_segment segments[NSHM];
} shmtab;

void
shminit(void)
{
    800060a6:	1141                	addi	sp,sp,-16
    800060a8:	e406                	sd	ra,8(sp)
    800060aa:	e022                	sd	s0,0(sp)
    800060ac:	0800                	addi	s0,sp,16
  initlock(&shmtab.lock, "shmtab");
    800060ae:	00002597          	auipc	a1,0x2
    800060b2:	68a58593          	addi	a1,a1,1674 # 80008738 <etext+0x738>
    800060b6:	00020517          	auipc	a0,0x20
    800060ba:	97250513          	addi	a0,a0,-1678 # 80025a28 <shmtab>
    800060be:	aebfa0ef          	jal	80000ba8 <initlock>
  for (int i = 0; i < NSHM; i++) {
    800060c2:	00020797          	auipc	a5,0x20
    800060c6:	97e78793          	addi	a5,a5,-1666 # 80025a40 <shmtab+0x18>
    800060ca:	4701                	li	a4,0
    800060cc:	46c1                	li	a3,16
    shmtab.segments[i].valid = 0;
    800060ce:	0007a023          	sw	zero,0(a5)
    shmtab.segments[i].key = 0;
    800060d2:	0007a223          	sw	zero,4(a5)
    shmtab.segments[i].shmid = i;
    800060d6:	c798                	sw	a4,8(a5)
    shmtab.segments[i].size = 0;
    800060d8:	0007b823          	sd	zero,16(a5)
    shmtab.segments[i].frame = 0;
    800060dc:	0007bc23          	sd	zero,24(a5)
    shmtab.segments[i].refcount = 0;
    800060e0:	0207a023          	sw	zero,32(a5)
  for (int i = 0; i < NSHM; i++) {
    800060e4:	2705                	addiw	a4,a4,1
    800060e6:	02878793          	addi	a5,a5,40
    800060ea:	fed712e3          	bne	a4,a3,800060ce <shminit+0x28>
  }
}
    800060ee:	60a2                	ld	ra,8(sp)
    800060f0:	6402                	ld	s0,0(sp)
    800060f2:	0141                	addi	sp,sp,16
    800060f4:	8082                	ret

00000000800060f6 <kshmget>:

int
kshmget(int key, int size)
{
    800060f6:	7179                	addi	sp,sp,-48
    800060f8:	f406                	sd	ra,40(sp)
    800060fa:	f022                	sd	s0,32(sp)
    800060fc:	ec26                	sd	s1,24(sp)
    800060fe:	1800                	addi	s0,sp,48
  if (key <= 0 || size <= 0 || size > SHM_MAX_SIZE)
    80006100:	fff5871b          	addiw	a4,a1,-1
    80006104:	6785                	lui	a5,0x1
    80006106:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80006108:	10e7ea63          	bltu	a5,a4,8000621c <kshmget+0x126>
    8000610c:	e84a                	sd	s2,16(sp)
    8000610e:	892a                	mv	s2,a0
    80006110:	84ae                	mv	s1,a1
    80006112:	10a05463          	blez	a0,8000621a <kshmget+0x124>
    return -1;

  acquire(&shmtab.lock);
    80006116:	00020517          	auipc	a0,0x20
    8000611a:	91250513          	addi	a0,a0,-1774 # 80025a28 <shmtab>
    8000611e:	b0bfa0ef          	jal	80000c28 <acquire>

  // Check if segment with key already exists
  for (int i = 0; i < NSHM; i++) {
    80006122:	00020617          	auipc	a2,0x20
    80006126:	91e60613          	addi	a2,a2,-1762 # 80025a40 <shmtab+0x18>
  acquire(&shmtab.lock);
    8000612a:	87b2                	mv	a5,a2
  for (int i = 0; i < NSHM; i++) {
    8000612c:	4701                	li	a4,0
    8000612e:	4841                	li	a6,16
    80006130:	a839                	j	8000614e <kshmget+0x58>
      if (size <= shmtab.segments[i].size) {
        int id = shmtab.segments[i].shmid;
        release(&shmtab.lock);
        return id;
      } else {
        release(&shmtab.lock);
    80006132:	00020517          	auipc	a0,0x20
    80006136:	8f650513          	addi	a0,a0,-1802 # 80025a28 <shmtab>
    8000613a:	b77fa0ef          	jal	80000cb0 <release>
        return -1; // Requested size exceeds existing segment size
    8000613e:	54fd                	li	s1,-1
    80006140:	6942                	ld	s2,16(sp)
    80006142:	a865                	j	800061fa <kshmget+0x104>
  for (int i = 0; i < NSHM; i++) {
    80006144:	2705                	addiw	a4,a4,1
    80006146:	02878793          	addi	a5,a5,40
    8000614a:	03070e63          	beq	a4,a6,80006186 <kshmget+0x90>
    if (shmtab.segments[i].valid && shmtab.segments[i].key == key) {
    8000614e:	4394                	lw	a3,0(a5)
    80006150:	daf5                	beqz	a3,80006144 <kshmget+0x4e>
    80006152:	43d4                	lw	a3,4(a5)
    80006154:	ff2698e3          	bne	a3,s2,80006144 <kshmget+0x4e>
      if (size <= shmtab.segments[i].size) {
    80006158:	00271793          	slli	a5,a4,0x2
    8000615c:	97ba                	add	a5,a5,a4
    8000615e:	078e                	slli	a5,a5,0x3
    80006160:	00020697          	auipc	a3,0x20
    80006164:	8c868693          	addi	a3,a3,-1848 # 80025a28 <shmtab>
    80006168:	97b6                	add	a5,a5,a3
    8000616a:	779c                	ld	a5,40(a5)
    8000616c:	fc97e3e3          	bltu	a5,s1,80006132 <kshmget+0x3c>
        int id = shmtab.segments[i].shmid;
    80006170:	00271793          	slli	a5,a4,0x2
    80006174:	97ba                	add	a5,a5,a4
    80006176:	078e                	slli	a5,a5,0x3
    80006178:	97b6                	add	a5,a5,a3
    8000617a:	5384                	lw	s1,32(a5)
        release(&shmtab.lock);
    8000617c:	8536                	mv	a0,a3
    8000617e:	b33fa0ef          	jal	80000cb0 <release>
        return id;
    80006182:	6942                	ld	s2,16(sp)
    80006184:	a89d                	j	800061fa <kshmget+0x104>
    }
  }

  // Find a free slot
  int free_idx = -1;
  for (int i = 0; i < NSHM; i++) {
    80006186:	4481                	li	s1,0
    80006188:	4741                	li	a4,16
    if (!shmtab.segments[i].valid) {
    8000618a:	421c                	lw	a5,0(a2)
    8000618c:	cf99                	beqz	a5,800061aa <kshmget+0xb4>
  for (int i = 0; i < NSHM; i++) {
    8000618e:	2485                	addiw	s1,s1,1
    80006190:	02860613          	addi	a2,a2,40
    80006194:	fee49be3          	bne	s1,a4,8000618a <kshmget+0x94>
      break;
    }
  }

  if (free_idx == -1) {
    release(&shmtab.lock);
    80006198:	00020517          	auipc	a0,0x20
    8000619c:	89050513          	addi	a0,a0,-1904 # 80025a28 <shmtab>
    800061a0:	b11fa0ef          	jal	80000cb0 <release>
    return -1; // Shared memory table full
    800061a4:	54fd                	li	s1,-1
    800061a6:	6942                	ld	s2,16(sp)
    800061a8:	a889                	j	800061fa <kshmget+0x104>
  if (free_idx == -1) {
    800061aa:	57fd                	li	a5,-1
    800061ac:	fef486e3          	beq	s1,a5,80006198 <kshmget+0xa2>
    800061b0:	e44e                	sd	s3,8(sp)
  }

  // Allocate a physical page frame
  void *frame = kalloc();
    800061b2:	99dfa0ef          	jal	80000b4e <kalloc>
    800061b6:	89aa                	mv	s3,a0
  if (frame == 0) {
    800061b8:	c539                	beqz	a0,80006206 <kshmget+0x110>
    release(&shmtab.lock);
    return -1; // Out of physical memory
  }

  memset(frame, 0, PGSIZE);
    800061ba:	6605                	lui	a2,0x1
    800061bc:	4581                	li	a1,0
    800061be:	b2bfa0ef          	jal	80000ce8 <memset>

  shmtab.segments[free_idx].valid = 1;
    800061c2:	00249713          	slli	a4,s1,0x2
    800061c6:	9726                	add	a4,a4,s1
    800061c8:	070e                	slli	a4,a4,0x3
    800061ca:	00020797          	auipc	a5,0x20
    800061ce:	85e78793          	addi	a5,a5,-1954 # 80025a28 <shmtab>
    800061d2:	97ba                	add	a5,a5,a4
    800061d4:	4705                	li	a4,1
    800061d6:	cf98                	sw	a4,24(a5)
  shmtab.segments[free_idx].key = key;
    800061d8:	0127ae23          	sw	s2,28(a5)
  shmtab.segments[free_idx].shmid = free_idx;
    800061dc:	d384                	sw	s1,32(a5)
  shmtab.segments[free_idx].size = PGSIZE;
    800061de:	6705                	lui	a4,0x1
    800061e0:	f798                	sd	a4,40(a5)
  shmtab.segments[free_idx].frame = frame;
    800061e2:	0337b823          	sd	s3,48(a5)
  shmtab.segments[free_idx].refcount = 0;
    800061e6:	0207ac23          	sw	zero,56(a5)

  release(&shmtab.lock);
    800061ea:	00020517          	auipc	a0,0x20
    800061ee:	83e50513          	addi	a0,a0,-1986 # 80025a28 <shmtab>
    800061f2:	abffa0ef          	jal	80000cb0 <release>
  return free_idx;
    800061f6:	6942                	ld	s2,16(sp)
    800061f8:	69a2                	ld	s3,8(sp)
}
    800061fa:	8526                	mv	a0,s1
    800061fc:	70a2                	ld	ra,40(sp)
    800061fe:	7402                	ld	s0,32(sp)
    80006200:	64e2                	ld	s1,24(sp)
    80006202:	6145                	addi	sp,sp,48
    80006204:	8082                	ret
    release(&shmtab.lock);
    80006206:	00020517          	auipc	a0,0x20
    8000620a:	82250513          	addi	a0,a0,-2014 # 80025a28 <shmtab>
    8000620e:	aa3fa0ef          	jal	80000cb0 <release>
    return -1; // Out of physical memory
    80006212:	54fd                	li	s1,-1
    80006214:	6942                	ld	s2,16(sp)
    80006216:	69a2                	ld	s3,8(sp)
    80006218:	b7cd                	j	800061fa <kshmget+0x104>
    8000621a:	6942                	ld	s2,16(sp)
    return -1;
    8000621c:	54fd                	li	s1,-1
    8000621e:	bff1                	j	800061fa <kshmget+0x104>

0000000080006220 <kshmat>:

uint64
kshmat(int shmid)
{
    80006220:	7179                	addi	sp,sp,-48
    80006222:	f406                	sd	ra,40(sp)
    80006224:	f022                	sd	s0,32(sp)
    80006226:	e44e                	sd	s3,8(sp)
    80006228:	1800                	addi	s0,sp,48
  if (shmid < 0 || shmid >= NSHM)
    8000622a:	47bd                	li	a5,15
    return (uint64)-1;
    8000622c:	59fd                	li	s3,-1
  if (shmid < 0 || shmid >= NSHM)
    8000622e:	04a7eb63          	bltu	a5,a0,80006284 <kshmat+0x64>
    80006232:	ec26                	sd	s1,24(sp)
    80006234:	e052                	sd	s4,0(sp)
    80006236:	84aa                	mv	s1,a0

  struct proc *p = myproc();
    80006238:	f14fb0ef          	jal	8000194c <myproc>
    8000623c:	8a2a                	mv	s4,a0
  if (p == 0)
    8000623e:	10050663          	beqz	a0,8000634a <kshmat+0x12a>
    80006242:	16850793          	addi	a5,a0,360
    80006246:	1a850693          	addi	a3,a0,424
    8000624a:	a021                	j	80006252 <kshmat+0x32>
    return (uint64)-1;

  // Check if already attached in this process
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000624c:	07c1                	addi	a5,a5,16
    8000624e:	00d78c63          	beq	a5,a3,80006266 <kshmat+0x46>
    if (p->shm[i].shmid == shmid && p->shm[i].va != 0) {
    80006252:	4398                	lw	a4,0(a5)
    80006254:	fe971ce3          	bne	a4,s1,8000624c <kshmat+0x2c>
    80006258:	0087b983          	ld	s3,8(a5)
    8000625c:	fe0988e3          	beqz	s3,8000624c <kshmat+0x2c>
    80006260:	64e2                	ld	s1,24(sp)
    80006262:	6a02                	ld	s4,0(sp)
    80006264:	a005                	j	80006284 <kshmat+0x64>
    80006266:	e84a                	sd	s2,16(sp)
    80006268:	170a0793          	addi	a5,s4,368
    }
  }

  // Find a free slot in process attachments
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000626c:	4901                	li	s2,0
    8000626e:	4691                	li	a3,4
    if (p->shm[i].va == 0) {
    80006270:	6398                	ld	a4,0(a5)
    80006272:	cf19                	beqz	a4,80006290 <kshmat+0x70>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006274:	2905                	addiw	s2,s2,1
    80006276:	07c1                	addi	a5,a5,16
    80006278:	fed91ce3          	bne	s2,a3,80006270 <kshmat+0x50>
      break;
    }
  }

  if (proc_slot == -1)
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    8000627c:	59fd                	li	s3,-1
    8000627e:	64e2                	ld	s1,24(sp)
    80006280:	6942                	ld	s2,16(sp)
    80006282:	6a02                	ld	s4,0(sp)

  release(&shmtab.lock);

  sfence_vma();
  return va;
}
    80006284:	854e                	mv	a0,s3
    80006286:	70a2                	ld	ra,40(sp)
    80006288:	7402                	ld	s0,32(sp)
    8000628a:	69a2                	ld	s3,8(sp)
    8000628c:	6145                	addi	sp,sp,48
    8000628e:	8082                	ret
  if (proc_slot == -1)
    80006290:	57fd                	li	a5,-1
    80006292:	0cf90063          	beq	s2,a5,80006352 <kshmat+0x132>
  acquire(&shmtab.lock);
    80006296:	0001f517          	auipc	a0,0x1f
    8000629a:	79250513          	addi	a0,a0,1938 # 80025a28 <shmtab>
    8000629e:	98bfa0ef          	jal	80000c28 <acquire>
  if (!shmtab.segments[shmid].valid || shmtab.segments[shmid].frame == 0) {
    800062a2:	00249793          	slli	a5,s1,0x2
    800062a6:	97a6                	add	a5,a5,s1
    800062a8:	078e                	slli	a5,a5,0x3
    800062aa:	0001f717          	auipc	a4,0x1f
    800062ae:	77e70713          	addi	a4,a4,1918 # 80025a28 <shmtab>
    800062b2:	97ba                	add	a5,a5,a4
    800062b4:	4f9c                	lw	a5,24(a5)
    800062b6:	c7a5                	beqz	a5,8000631e <kshmat+0xfe>
    800062b8:	00249793          	slli	a5,s1,0x2
    800062bc:	97a6                	add	a5,a5,s1
    800062be:	078e                	slli	a5,a5,0x3
    800062c0:	97ba                	add	a5,a5,a4
    800062c2:	7b94                	ld	a3,48(a5)
    800062c4:	cea9                	beqz	a3,8000631e <kshmat+0xfe>
  uint64 va = SHM_BASE + (uint64)proc_slot * PGSIZE;
    800062c6:	040009b7          	lui	s3,0x4000
    800062ca:	39e1                	addiw	s3,s3,-8 # 3fffff8 <_entry-0x7c000008>
    800062cc:	013909bb          	addw	s3,s2,s3
    800062d0:	09b2                	slli	s3,s3,0xc
  if (mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame,
    800062d2:	4759                	li	a4,22
    800062d4:	6605                	lui	a2,0x1
    800062d6:	85ce                	mv	a1,s3
    800062d8:	050a3503          	ld	a0,80(s4)
    800062dc:	d7bfa0ef          	jal	80001056 <mappages>
    800062e0:	e931                	bnez	a0,80006334 <kshmat+0x114>
  seg->refcount++;
    800062e2:	00249793          	slli	a5,s1,0x2
    800062e6:	97a6                	add	a5,a5,s1
    800062e8:	078e                	slli	a5,a5,0x3
    800062ea:	0001f717          	auipc	a4,0x1f
    800062ee:	73e70713          	addi	a4,a4,1854 # 80025a28 <shmtab>
    800062f2:	97ba                	add	a5,a5,a4
    800062f4:	5f98                	lw	a4,56(a5)
    800062f6:	2705                	addiw	a4,a4,1
    800062f8:	df98                	sw	a4,56(a5)
  p->shm[proc_slot].shmid = shmid;
    800062fa:	0912                	slli	s2,s2,0x4
    800062fc:	9a4a                	add	s4,s4,s2
    800062fe:	169a2423          	sw	s1,360(s4)
  p->shm[proc_slot].va = va;
    80006302:	173a3823          	sd	s3,368(s4)
  release(&shmtab.lock);
    80006306:	0001f517          	auipc	a0,0x1f
    8000630a:	72250513          	addi	a0,a0,1826 # 80025a28 <shmtab>
    8000630e:	9a3fa0ef          	jal	80000cb0 <release>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80006312:	12000073          	sfence.vma
  return va;
    80006316:	64e2                	ld	s1,24(sp)
    80006318:	6942                	ld	s2,16(sp)
    8000631a:	6a02                	ld	s4,0(sp)
    8000631c:	b7a5                	j	80006284 <kshmat+0x64>
    release(&shmtab.lock);
    8000631e:	0001f517          	auipc	a0,0x1f
    80006322:	70a50513          	addi	a0,a0,1802 # 80025a28 <shmtab>
    80006326:	98bfa0ef          	jal	80000cb0 <release>
    return (uint64)-1;
    8000632a:	59fd                	li	s3,-1
    8000632c:	64e2                	ld	s1,24(sp)
    8000632e:	6942                	ld	s2,16(sp)
    80006330:	6a02                	ld	s4,0(sp)
    80006332:	bf89                	j	80006284 <kshmat+0x64>
    release(&shmtab.lock);
    80006334:	0001f517          	auipc	a0,0x1f
    80006338:	6f450513          	addi	a0,a0,1780 # 80025a28 <shmtab>
    8000633c:	975fa0ef          	jal	80000cb0 <release>
    return (uint64)-1;
    80006340:	59fd                	li	s3,-1
    80006342:	64e2                	ld	s1,24(sp)
    80006344:	6942                	ld	s2,16(sp)
    80006346:	6a02                	ld	s4,0(sp)
    80006348:	bf35                	j	80006284 <kshmat+0x64>
    return (uint64)-1;
    8000634a:	59fd                	li	s3,-1
    8000634c:	64e2                	ld	s1,24(sp)
    8000634e:	6a02                	ld	s4,0(sp)
    80006350:	bf15                	j	80006284 <kshmat+0x64>
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    80006352:	59fd                	li	s3,-1
    80006354:	64e2                	ld	s1,24(sp)
    80006356:	6942                	ld	s2,16(sp)
    80006358:	6a02                	ld	s4,0(sp)
    8000635a:	b72d                	j	80006284 <kshmat+0x64>

000000008000635c <kshmdt>:

int
kshmdt(uint64 va)
{
  if ((va % PGSIZE) != 0)
    8000635c:	03451793          	slli	a5,a0,0x34
    80006360:	0e079f63          	bnez	a5,8000645e <kshmdt+0x102>
{
    80006364:	7179                	addi	sp,sp,-48
    80006366:	f406                	sd	ra,40(sp)
    80006368:	f022                	sd	s0,32(sp)
    8000636a:	e84a                	sd	s2,16(sp)
    8000636c:	1800                	addi	s0,sp,48
    8000636e:	892a                	mv	s2,a0
    return -1; // Must be page aligned

  if (va < SHM_BASE || va >= SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)
    80006370:	ff8007b7          	lui	a5,0xff800
    80006374:	0785                	addi	a5,a5,1 # ffffffffff800001 <end+0xffffffff7f7da341>
    80006376:	07be                	slli	a5,a5,0xf
    80006378:	97aa                	add	a5,a5,a0
    8000637a:	6711                	lui	a4,0x4
    8000637c:	0ee7f363          	bgeu	a5,a4,80006462 <kshmdt+0x106>
    return -1; // Out of shared memory address range

  struct proc *p = myproc();
    80006380:	dccfb0ef          	jal	8000194c <myproc>
    80006384:	872a                	mv	a4,a0
  if (p == 0)
    80006386:	c165                	beqz	a0,80006466 <kshmdt+0x10a>
    80006388:	17050793          	addi	a5,a0,368
    return -1;

  // Find the attachment in process table
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000638c:	4501                	li	a0,0
    8000638e:	4611                	li	a2,4
    if (p->shm[i].va == va) {
    80006390:	6394                	ld	a3,0(a5)
    80006392:	01268863          	beq	a3,s2,800063a2 <kshmdt+0x46>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006396:	2505                	addiw	a0,a0,1
    80006398:	07c1                	addi	a5,a5,16
    8000639a:	fec51be3          	bne	a0,a2,80006390 <kshmdt+0x34>
      break;
    }
  }

  if (proc_slot == -1)
    return -1; // Virtual address not attached
    8000639e:	557d                	li	a0,-1
    800063a0:	a8bd                	j	8000641e <kshmdt+0xc2>
  if (proc_slot == -1)
    800063a2:	57fd                	li	a5,-1
    800063a4:	06f50d63          	beq	a0,a5,8000641e <kshmdt+0xc2>
    800063a8:	ec26                	sd	s1,24(sp)
    800063aa:	e44e                	sd	s3,8(sp)

  int shmid = p->shm[proc_slot].shmid;
    800063ac:	00451493          	slli	s1,a0,0x4
    800063b0:	94ba                	add	s1,s1,a4
    800063b2:	1684a983          	lw	s3,360(s1)
  if (shmid < 0 || shmid >= NSHM)
    800063b6:	47bd                	li	a5,15
    800063b8:	0b37e963          	bltu	a5,s3,8000646a <kshmdt+0x10e>
    return -1;

  // Unmap the page from the process page table
  // Pass do_free = 0 so uvmunmap does NOT call kfree on the shared physical frame
  uvmunmap(p->pagetable, va, 1, 0);
    800063bc:	4681                	li	a3,0
    800063be:	4605                	li	a2,1
    800063c0:	85ca                	mv	a1,s2
    800063c2:	6b28                	ld	a0,80(a4)
    800063c4:	e61fa0ef          	jal	80001224 <uvmunmap>
    800063c8:	12000073          	sfence.vma
  sfence_vma();

  p->shm[proc_slot].shmid = -1;
    800063cc:	57fd                	li	a5,-1
    800063ce:	16f4a423          	sw	a5,360(s1)
  p->shm[proc_slot].va = 0;
    800063d2:	1604b823          	sd	zero,368(s1)

  acquire(&shmtab.lock);
    800063d6:	0001f517          	auipc	a0,0x1f
    800063da:	65250513          	addi	a0,a0,1618 # 80025a28 <shmtab>
    800063de:	84bfa0ef          	jal	80000c28 <acquire>

  struct shm_segment *seg = &shmtab.segments[shmid];
  if (seg->valid) {
    800063e2:	00299793          	slli	a5,s3,0x2
    800063e6:	97ce                	add	a5,a5,s3
    800063e8:	078e                	slli	a5,a5,0x3
    800063ea:	0001f717          	auipc	a4,0x1f
    800063ee:	63e70713          	addi	a4,a4,1598 # 80025a28 <shmtab>
    800063f2:	97ba                	add	a5,a5,a4
    800063f4:	4f9c                	lw	a5,24(a5)
    800063f6:	cb99                	beqz	a5,8000640c <kshmdt+0xb0>
    seg->refcount--;
    800063f8:	00299793          	slli	a5,s3,0x2
    800063fc:	97ce                	add	a5,a5,s3
    800063fe:	078e                	slli	a5,a5,0x3
    80006400:	973e                	add	a4,a4,a5
    80006402:	5f1c                	lw	a5,56(a4)
    80006404:	37fd                	addiw	a5,a5,-1
    80006406:	df1c                	sw	a5,56(a4)
    if (seg->refcount <= 0) {
    80006408:	02f05063          	blez	a5,80006428 <kshmdt+0xcc>
      if (frame)
        kfree(frame);
    }
  }

  release(&shmtab.lock);
    8000640c:	0001f517          	auipc	a0,0x1f
    80006410:	61c50513          	addi	a0,a0,1564 # 80025a28 <shmtab>
    80006414:	89dfa0ef          	jal	80000cb0 <release>
  return 0;
    80006418:	4501                	li	a0,0
    8000641a:	64e2                	ld	s1,24(sp)
    8000641c:	69a2                	ld	s3,8(sp)
}
    8000641e:	70a2                	ld	ra,40(sp)
    80006420:	7402                	ld	s0,32(sp)
    80006422:	6942                	ld	s2,16(sp)
    80006424:	6145                	addi	sp,sp,48
    80006426:	8082                	ret
      void *frame = seg->frame;
    80006428:	0001f697          	auipc	a3,0x1f
    8000642c:	60068693          	addi	a3,a3,1536 # 80025a28 <shmtab>
    80006430:	00299713          	slli	a4,s3,0x2
    80006434:	013707b3          	add	a5,a4,s3
    80006438:	078e                	slli	a5,a5,0x3
    8000643a:	97b6                	add	a5,a5,a3
    8000643c:	7b88                	ld	a0,48(a5)
      seg->valid = 0;
    8000643e:	0007ac23          	sw	zero,24(a5)
      seg->key = 0;
    80006442:	0007ae23          	sw	zero,28(a5)
      seg->shmid = shmid;
    80006446:	0337a023          	sw	s3,32(a5)
      seg->size = 0;
    8000644a:	0207b423          	sd	zero,40(a5)
      seg->frame = 0;
    8000644e:	0207b823          	sd	zero,48(a5)
      seg->refcount = 0;
    80006452:	0207ac23          	sw	zero,56(a5)
      if (frame)
    80006456:	d95d                	beqz	a0,8000640c <kshmdt+0xb0>
        kfree(frame);
    80006458:	e0efa0ef          	jal	80000a66 <kfree>
    8000645c:	bf45                	j	8000640c <kshmdt+0xb0>
    return -1; // Must be page aligned
    8000645e:	557d                	li	a0,-1
}
    80006460:	8082                	ret
    return -1; // Out of shared memory address range
    80006462:	557d                	li	a0,-1
    80006464:	bf6d                	j	8000641e <kshmdt+0xc2>
    return -1;
    80006466:	557d                	li	a0,-1
    80006468:	bf5d                	j	8000641e <kshmdt+0xc2>
    return -1;
    8000646a:	557d                	li	a0,-1
    8000646c:	64e2                	ld	s1,24(sp)
    8000646e:	69a2                	ld	s3,8(sp)
    80006470:	b77d                	j	8000641e <kshmdt+0xc2>

0000000080006472 <kshm_exit>:

void
kshm_exit(struct proc *p)
{
  if (p == 0)
    80006472:	c175                	beqz	a0,80006556 <kshm_exit+0xe4>
{
    80006474:	715d                	addi	sp,sp,-80
    80006476:	e486                	sd	ra,72(sp)
    80006478:	e0a2                	sd	s0,64(sp)
    8000647a:	fc26                	sd	s1,56(sp)
    8000647c:	f84a                	sd	s2,48(sp)
    8000647e:	f44e                	sd	s3,40(sp)
    80006480:	f052                	sd	s4,32(sp)
    80006482:	ec56                	sd	s5,24(sp)
    80006484:	e85a                	sd	s6,16(sp)
    80006486:	e45e                	sd	s7,8(sp)
    80006488:	0880                	addi	s0,sp,80
    8000648a:	892a                	mv	s2,a0
    8000648c:	16850493          	addi	s1,a0,360
    80006490:	1a850a93          	addi	s5,a0,424
      if (p->pagetable) {
        uvmunmap(p->pagetable, va, 1, 0);
        sfence_vma();
      }

      p->shm[i].shmid = -1;
    80006494:	5bfd                	li	s7,-1
      p->shm[i].va = 0;

      if (shmid >= 0 && shmid < NSHM) {
    80006496:	4b3d                	li	s6,15
    80006498:	a811                	j	800064ac <kshm_exit+0x3a>
      p->shm[i].shmid = -1;
    8000649a:	0179a023          	sw	s7,0(s3)
      p->shm[i].va = 0;
    8000649e:	0009b423          	sd	zero,8(s3)
      if (shmid >= 0 && shmid < NSHM) {
    800064a2:	034b7463          	bgeu	s6,s4,800064ca <kshm_exit+0x58>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800064a6:	04c1                	addi	s1,s1,16
    800064a8:	09548c63          	beq	s1,s5,80006540 <kshm_exit+0xce>
    if (p->shm[i].va != 0) {
    800064ac:	89a6                	mv	s3,s1
    800064ae:	648c                	ld	a1,8(s1)
    800064b0:	d9fd                	beqz	a1,800064a6 <kshm_exit+0x34>
      int shmid = p->shm[i].shmid;
    800064b2:	0004aa03          	lw	s4,0(s1)
      if (p->pagetable) {
    800064b6:	05093503          	ld	a0,80(s2)
    800064ba:	d165                	beqz	a0,8000649a <kshm_exit+0x28>
        uvmunmap(p->pagetable, va, 1, 0);
    800064bc:	4681                	li	a3,0
    800064be:	4605                	li	a2,1
    800064c0:	d65fa0ef          	jal	80001224 <uvmunmap>
    800064c4:	12000073          	sfence.vma
}
    800064c8:	bfc9                	j	8000649a <kshm_exit+0x28>
        acquire(&shmtab.lock);
    800064ca:	0001f517          	auipc	a0,0x1f
    800064ce:	55e50513          	addi	a0,a0,1374 # 80025a28 <shmtab>
    800064d2:	f56fa0ef          	jal	80000c28 <acquire>
        struct shm_segment *seg = &shmtab.segments[shmid];
        if (seg->valid) {
    800064d6:	002a1793          	slli	a5,s4,0x2
    800064da:	97d2                	add	a5,a5,s4
    800064dc:	078e                	slli	a5,a5,0x3
    800064de:	0001f717          	auipc	a4,0x1f
    800064e2:	54a70713          	addi	a4,a4,1354 # 80025a28 <shmtab>
    800064e6:	97ba                	add	a5,a5,a4
    800064e8:	4f9c                	lw	a5,24(a5)
    800064ea:	cb99                	beqz	a5,80006500 <kshm_exit+0x8e>
          seg->refcount--;
    800064ec:	002a1793          	slli	a5,s4,0x2
    800064f0:	97d2                	add	a5,a5,s4
    800064f2:	078e                	slli	a5,a5,0x3
    800064f4:	973e                	add	a4,a4,a5
    800064f6:	5f1c                	lw	a5,56(a4)
    800064f8:	37fd                	addiw	a5,a5,-1
    800064fa:	df1c                	sw	a5,56(a4)
          if (seg->refcount <= 0) {
    800064fc:	00f05963          	blez	a5,8000650e <kshm_exit+0x9c>
            seg->refcount = 0;
            if (frame)
              kfree(frame);
          }
        }
        release(&shmtab.lock);
    80006500:	0001f517          	auipc	a0,0x1f
    80006504:	52850513          	addi	a0,a0,1320 # 80025a28 <shmtab>
    80006508:	fa8fa0ef          	jal	80000cb0 <release>
    8000650c:	bf69                	j	800064a6 <kshm_exit+0x34>
            void *frame = seg->frame;
    8000650e:	0001f697          	auipc	a3,0x1f
    80006512:	51a68693          	addi	a3,a3,1306 # 80025a28 <shmtab>
    80006516:	002a1713          	slli	a4,s4,0x2
    8000651a:	014707b3          	add	a5,a4,s4
    8000651e:	078e                	slli	a5,a5,0x3
    80006520:	97b6                	add	a5,a5,a3
    80006522:	7b88                	ld	a0,48(a5)
            seg->valid = 0;
    80006524:	0007ac23          	sw	zero,24(a5)
            seg->key = 0;
    80006528:	0007ae23          	sw	zero,28(a5)
            seg->size = 0;
    8000652c:	0207b423          	sd	zero,40(a5)
            seg->frame = 0;
    80006530:	0207b823          	sd	zero,48(a5)
            seg->refcount = 0;
    80006534:	0207ac23          	sw	zero,56(a5)
            if (frame)
    80006538:	d561                	beqz	a0,80006500 <kshm_exit+0x8e>
              kfree(frame);
    8000653a:	d2cfa0ef          	jal	80000a66 <kfree>
    8000653e:	b7c9                	j	80006500 <kshm_exit+0x8e>
      }
    }
  }
}
    80006540:	60a6                	ld	ra,72(sp)
    80006542:	6406                	ld	s0,64(sp)
    80006544:	74e2                	ld	s1,56(sp)
    80006546:	7942                	ld	s2,48(sp)
    80006548:	79a2                	ld	s3,40(sp)
    8000654a:	7a02                	ld	s4,32(sp)
    8000654c:	6ae2                	ld	s5,24(sp)
    8000654e:	6b42                	ld	s6,16(sp)
    80006550:	6ba2                	ld	s7,8(sp)
    80006552:	6161                	addi	sp,sp,80
    80006554:	8082                	ret
    80006556:	8082                	ret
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
