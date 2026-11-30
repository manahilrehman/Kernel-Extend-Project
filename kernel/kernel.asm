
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
    80000004:	8f813103          	ld	sp,-1800(sp) # 8000b8f8 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd76e7>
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
    8000011c:	2be020ef          	jal	800023da <either_copyin>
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
    80000194:	00013517          	auipc	a0,0x13
    80000198:	7ac50513          	addi	a0,a0,1964 # 80013940 <cons>
    8000019c:	2af000ef          	jal	80000c4a <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00013497          	auipc	s1,0x13
    800001a4:	7a048493          	addi	s1,s1,1952 # 80013940 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00014917          	auipc	s2,0x14
    800001ac:	83090913          	addi	s2,s2,-2000 # 800139d8 <cons+0x98>
  while (n > 0) {
    800001b0:	0d305263          	blez	s3,80000274 <consoleread+0xfc>
    while (cons.r == cons.w) {
    800001b4:	0984a783          	lw	a5,152(s1)
    800001b8:	09c4a703          	lw	a4,156(s1)
    800001bc:	0af71763          	bne	a4,a5,8000026a <consoleread+0xf2>
      if (killed(myproc())) {
    800001c0:	7aa010ef          	jal	8000196a <myproc>
    800001c4:	096020ef          	jal	8000225a <killed>
    800001c8:	e925                	bnez	a0,80000238 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    800001ca:	854a                	mv	a0,s2
    800001cc:	615010ef          	jal	80001fe0 <sleep_prepare>
      release(&cons.lock);
    800001d0:	8526                	mv	a0,s1
    800001d2:	301000ef          	jal	80000cd2 <release>
      sleep();
    800001d6:	647010ef          	jal	8000201c <sleep>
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
    800001ee:	00013717          	auipc	a4,0x13
    800001f2:	75270713          	addi	a4,a4,1874 # 80013940 <cons>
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
    80000220:	16e020ef          	jal	8000238e <either_copyout>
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
    8000023c:	70850513          	addi	a0,a0,1800 # 80013940 <cons>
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
    8000025e:	00013717          	auipc	a4,0x13
    80000262:	76f72d23          	sw	a5,1914(a4) # 800139d8 <cons+0x98>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00013517          	auipc	a0,0x13
    80000278:	6cc50513          	addi	a0,a0,1740 # 80013940 <cons>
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
    800002c8:	00013517          	auipc	a0,0x13
    800002cc:	67850513          	addi	a0,a0,1656 # 80013940 <cons>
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
    800002ea:	13c020ef          	jal	80002426 <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ee:	00013517          	auipc	a0,0x13
    800002f2:	65250513          	addi	a0,a0,1618 # 80013940 <cons>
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
    8000030c:	00013717          	auipc	a4,0x13
    80000310:	63470713          	addi	a4,a4,1588 # 80013940 <cons>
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
    80000336:	60e70713          	addi	a4,a4,1550 # 80013940 <cons>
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
    80000360:	67c72703          	lw	a4,1660(a4) # 800139d8 <cons+0x98>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00013717          	auipc	a4,0x13
    80000376:	5ce70713          	addi	a4,a4,1486 # 80013940 <cons>
    8000037a:	0a072783          	lw	a5,160(a4)
    8000037e:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00013497          	auipc	s1,0x13
    80000386:	5be48493          	addi	s1,s1,1470 # 80013940 <cons>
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
    800003c8:	57c70713          	addi	a4,a4,1404 # 80013940 <cons>
    800003cc:	0a072783          	lw	a5,160(a4)
    800003d0:	09c72703          	lw	a4,156(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00013717          	auipc	a4,0x13
    800003de:	60f72323          	sw	a5,1542(a4) # 800139e0 <cons+0xa0>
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
    800003fc:	54878793          	addi	a5,a5,1352 # 80013940 <cons>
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
    8000041e:	5cc7a123          	sw	a2,1474(a5) # 800139dc <cons+0x9c>
        wakeup(&cons.r);
    80000422:	00013517          	auipc	a0,0x13
    80000426:	5b650513          	addi	a0,a0,1462 # 800139d8 <cons+0x98>
    8000042a:	423010ef          	jal	8000204c <wakeup>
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
    80000444:	50050513          	addi	a0,a0,1280 # 80013940 <cons>
    80000448:	782000ef          	jal	80000bca <initlock>

  uartinit();
    8000044c:	46a000ef          	jal	800008b6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00025797          	auipc	a5,0x25
    80000454:	86078793          	addi	a5,a5,-1952 # 80024cb0 <devsw>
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
    80000488:	3aa060ef          	jal	80006832 <klog_putc>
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
    800004b4:	2a880813          	addi	a6,a6,680 # 80008758 <digits>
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
    8000054e:	3ca7a783          	lw	a5,970(a5) # 8000b914 <panicking>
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
    80000594:	45850513          	addi	a0,a0,1112 # 800139e8 <pr>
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
    80000708:	054c8c93          	addi	s9,s9,84 # 80008758 <digits>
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
    80000790:	1887a783          	lw	a5,392(a5) # 8000b914 <panicking>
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
    800007ba:	23250513          	addi	a0,a0,562 # 800139e8 <pr>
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
    8000086a:	0a97a723          	sw	s1,174(a5) # 8000b914 <panicking>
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
    8000088c:	0897a423          	sw	s1,136(a5) # 8000b910 <panicked>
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
    800008a6:	14650513          	addi	a0,a0,326 # 800139e8 <pr>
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
    800008fc:	10850513          	addi	a0,a0,264 # 80013a00 <tx_lock>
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
    80000920:	0e450513          	addi	a0,a0,228 # 80013a00 <tx_lock>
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
    8000093e:	fe290913          	addi	s2,s2,-30 # 8000b91c <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000942:	0000b997          	auipc	s3,0xb
    80000946:	fd698993          	addi	s3,s3,-42 # 8000b918 <tx_chan>
      release(&tx_lock);
    8000094a:	00013497          	auipc	s1,0x13
    8000094e:	0b648493          	addi	s1,s1,182 # 80013a00 <tx_lock>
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
    8000095c:	684010ef          	jal	80001fe0 <sleep_prepare>
      release(&tx_lock);
    80000960:	8526                	mv	a0,s1
    80000962:	370000ef          	jal	80000cd2 <release>
      sleep();
    80000966:	6b6010ef          	jal	8000201c <sleep>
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
    8000099e:	06650513          	addi	a0,a0,102 # 80013a00 <tx_lock>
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
    800009c2:	f567a783          	lw	a5,-170(a5) # 8000b914 <panicking>
    800009c6:	cf95                	beqz	a5,80000a02 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009c8:	0000b797          	auipc	a5,0xb
    800009cc:	f487a783          	lw	a5,-184(a5) # 8000b910 <panicked>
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
    800009f2:	f267a783          	lw	a5,-218(a5) # 8000b914 <panicking>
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
    80000a28:	fdc50513          	addi	a0,a0,-36 # 80013a00 <tx_lock>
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
    80000a42:	fc250513          	addi	a0,a0,-62 # 80013a00 <tx_lock>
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
    80000a6a:	ea07ab23          	sw	zero,-330(a5) # 8000b91c <tx_busy>
    wakeup(&tx_chan);
    80000a6e:	0000b517          	auipc	a0,0xb
    80000a72:	eaa50513          	addi	a0,a0,-342 # 8000b918 <tx_chan>
    80000a76:	5d6010ef          	jal	8000204c <wakeup>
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
    80000a94:	00026797          	auipc	a5,0x26
    80000a98:	68478793          	addi	a5,a5,1668 # 80027118 <end>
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
    80000ac2:	f5a90913          	addi	s2,s2,-166 # 80013a18 <kmem>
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
    80000b50:	ecc50513          	addi	a0,a0,-308 # 80013a18 <kmem>
    80000b54:	076000ef          	jal	80000bca <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b58:	45c5                	li	a1,17
    80000b5a:	05ee                	slli	a1,a1,0x1b
    80000b5c:	00026517          	auipc	a0,0x26
    80000b60:	5bc50513          	addi	a0,a0,1468 # 80027118 <end>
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
    80000b7e:	e9e50513          	addi	a0,a0,-354 # 80013a18 <kmem>
    80000b82:	0c8000ef          	jal	80000c4a <acquire>
  r = kmem.freelist;
    80000b86:	00013497          	auipc	s1,0x13
    80000b8a:	eaa4b483          	ld	s1,-342(s1) # 80013a30 <kmem+0x18>
  if (r)
    80000b8e:	c49d                	beqz	s1,80000bbc <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b90:	609c                	ld	a5,0(s1)
    80000b92:	00013717          	auipc	a4,0x13
    80000b96:	e8f73f23          	sd	a5,-354(a4) # 80013a30 <kmem+0x18>
  release(&kmem.lock);
    80000b9a:	00013517          	auipc	a0,0x13
    80000b9e:	e7e50513          	addi	a0,a0,-386 # 80013a18 <kmem>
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
    80000bc0:	e5c50513          	addi	a0,a0,-420 # 80013a18 <kmem>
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
    80000bfa:	551000ef          	jal	8000194a <mycpu>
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
    80000c20:	52b000ef          	jal	8000194a <mycpu>
    80000c24:	5d3c                	lw	a5,120(a0)
    80000c26:	cb99                	beqz	a5,80000c3c <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c28:	523000ef          	jal	8000194a <mycpu>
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
    80000c3c:	50f000ef          	jal	8000194a <mycpu>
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
    80000c6e:	4dd000ef          	jal	8000194a <mycpu>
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
    80000c92:	4b9000ef          	jal	8000194a <mycpu>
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
    80000ec8:	26f000ef          	jal	80001936 <cpuid>
    shminit();          // shared memory table
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000ecc:	0000b717          	auipc	a4,0xb
    80000ed0:	a5470713          	addi	a4,a4,-1452 # 8000b920 <started>
  if (cpuid() == 0) {
    80000ed4:	c51d                	beqz	a0,80000f02 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000ed6:	431c                	lw	a5,0(a4)
    80000ed8:	0230000f          	fence	r,rw
    80000edc:	2781                	sext.w	a5,a5
    80000ede:	dfe5                	beqz	a5,80000ed6 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000ee0:	257000ef          	jal	80001936 <cpuid>
    80000ee4:	85aa                	mv	a1,a0
    80000ee6:	00007517          	auipc	a0,0x7
    80000eea:	1b250513          	addi	a0,a0,434 # 80008098 <etext+0x98>
    80000eee:	e3eff0ef          	jal	8000052c <printk>
    kvminithart();  // turn on paging
    80000ef2:	08a000ef          	jal	80000f7c <kvminithart>
    trapinithart(); // install kernel trap vector
    80000ef6:	011010ef          	jal	80002706 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000efa:	68f040ef          	jal	80005d88 <plicinithart>
  }

  scheduler();
    80000efe:	715000ef          	jal	80001e12 <scheduler>
    consoleinit();
    80000f02:	d2eff0ef          	jal	80000430 <consoleinit>
    klog_init();
    80000f06:	0d3050ef          	jal	800067d8 <klog_init>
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
    80000f36:	2d2000ef          	jal	80001208 <kvminit>
    kvminithart();      // turn on paging
    80000f3a:	042000ef          	jal	80000f7c <kvminithart>
    procinit();         // process table
    80000f3e:	147000ef          	jal	80001884 <procinit>
    trapinit();         // trap vectors
    80000f42:	7a0010ef          	jal	800026e2 <trapinit>
    trapinithart();     // install kernel trap vector
    80000f46:	7c0010ef          	jal	80002706 <trapinithart>
    plicinit();         // set up interrupt controller
    80000f4a:	625040ef          	jal	80005d6e <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000f4e:	63b040ef          	jal	80005d88 <plicinithart>
    binit();            // buffer cache
    80000f52:	7ad010ef          	jal	80002efe <binit>
    iinit();            // inode table
    80000f56:	4fe020ef          	jal	80003454 <iinit>
    fileinit();         // file table
    80000f5a:	5b4030ef          	jal	8000450e <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f5e:	721040ef          	jal	80005e7e <virtio_disk_init>
    shminit();          // shared memory table
    80000f62:	3c4050ef          	jal	80006326 <shminit>
    userinit();         // first user process
    80000f66:	4f9000ef          	jal	80001c5e <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000f6a:	0000b797          	auipc	a5,0xb
    80000f6e:	9b678793          	addi	a5,a5,-1610 # 8000b920 <started>
    80000f72:	4705                	li	a4,1
    80000f74:	0310000f          	fence	rw,w
    80000f78:	c398                	sw	a4,0(a5)
    80000f7a:	b751                	j	80000efe <main+0x3e>

0000000080000f7c <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000f7c:	1141                	addi	sp,sp,-16
    80000f7e:	e406                	sd	ra,8(sp)
    80000f80:	e022                	sd	s0,0(sp)
    80000f82:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f84:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000f88:	0000b797          	auipc	a5,0xb
    80000f8c:	9a07b783          	ld	a5,-1632(a5) # 8000b928 <kernel_pagetable>
    80000f90:	83b1                	srli	a5,a5,0xc
    80000f92:	577d                	li	a4,-1
    80000f94:	177e                	slli	a4,a4,0x3f
    80000f96:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    80000f98:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f9c:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000fa0:	60a2                	ld	ra,8(sp)
    80000fa2:	6402                	ld	s0,0(sp)
    80000fa4:	0141                	addi	sp,sp,16
    80000fa6:	8082                	ret

0000000080000fa8 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000fa8:	7139                	addi	sp,sp,-64
    80000faa:	fc06                	sd	ra,56(sp)
    80000fac:	f822                	sd	s0,48(sp)
    80000fae:	f426                	sd	s1,40(sp)
    80000fb0:	f04a                	sd	s2,32(sp)
    80000fb2:	ec4e                	sd	s3,24(sp)
    80000fb4:	e852                	sd	s4,16(sp)
    80000fb6:	e456                	sd	s5,8(sp)
    80000fb8:	e05a                	sd	s6,0(sp)
    80000fba:	0080                	addi	s0,sp,64
    80000fbc:	84aa                	mv	s1,a0
    80000fbe:	89ae                	mv	s3,a1
    80000fc0:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    80000fc2:	57fd                	li	a5,-1
    80000fc4:	83e9                	srli	a5,a5,0x1a
    80000fc6:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80000fc8:	4ab1                	li	s5,12
  if (va >= MAXVA)
    80000fca:	04b7e263          	bltu	a5,a1,8000100e <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80000fce:	0149d933          	srl	s2,s3,s4
    80000fd2:	1ff97913          	andi	s2,s2,511
    80000fd6:	090e                	slli	s2,s2,0x3
    80000fd8:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80000fda:	00093483          	ld	s1,0(s2)
    80000fde:	0014f793          	andi	a5,s1,1
    80000fe2:	cf85                	beqz	a5,8000101a <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000fe4:	80a9                	srli	s1,s1,0xa
    80000fe6:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--) {
    80000fe8:	3a5d                	addiw	s4,s4,-9
    80000fea:	ff5a12e3          	bne	s4,s5,80000fce <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80000fee:	00c9d513          	srli	a0,s3,0xc
    80000ff2:	1ff57513          	andi	a0,a0,511
    80000ff6:	050e                	slli	a0,a0,0x3
    80000ff8:	9526                	add	a0,a0,s1
}
    80000ffa:	70e2                	ld	ra,56(sp)
    80000ffc:	7442                	ld	s0,48(sp)
    80000ffe:	74a2                	ld	s1,40(sp)
    80001000:	7902                	ld	s2,32(sp)
    80001002:	69e2                	ld	s3,24(sp)
    80001004:	6a42                	ld	s4,16(sp)
    80001006:	6aa2                	ld	s5,8(sp)
    80001008:	6b02                	ld	s6,0(sp)
    8000100a:	6121                	addi	sp,sp,64
    8000100c:	8082                	ret
    panic("walk");
    8000100e:	00007517          	auipc	a0,0x7
    80001012:	0a250513          	addi	a0,a0,162 # 800080b0 <etext+0xb0>
    80001016:	841ff0ef          	jal	80000856 <panic>
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    8000101a:	020b0263          	beqz	s6,8000103e <walk+0x96>
    8000101e:	b53ff0ef          	jal	80000b70 <kalloc>
    80001022:	84aa                	mv	s1,a0
    80001024:	d979                	beqz	a0,80000ffa <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    80001026:	6605                	lui	a2,0x1
    80001028:	4581                	li	a1,0
    8000102a:	ce1ff0ef          	jal	80000d0a <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    8000102e:	00c4d793          	srli	a5,s1,0xc
    80001032:	07aa                	slli	a5,a5,0xa
    80001034:	0017e793          	ori	a5,a5,1
    80001038:	00f93023          	sd	a5,0(s2)
    8000103c:	b775                	j	80000fe8 <walk+0x40>
        return 0;
    8000103e:	4501                	li	a0,0
    80001040:	bf6d                	j	80000ffa <walk+0x52>

0000000080001042 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    80001042:	57fd                	li	a5,-1
    80001044:	83e9                	srli	a5,a5,0x1a
    80001046:	00b7f463          	bgeu	a5,a1,8000104e <walkaddr+0xc>
    return 0;
    8000104a:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    8000104c:	8082                	ret
{
    8000104e:	1141                	addi	sp,sp,-16
    80001050:	e406                	sd	ra,8(sp)
    80001052:	e022                	sd	s0,0(sp)
    80001054:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80001056:	4601                	li	a2,0
    80001058:	f51ff0ef          	jal	80000fa8 <walk>
  if (pte == 0)
    8000105c:	c901                	beqz	a0,8000106c <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    8000105e:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    80001060:	0117f693          	andi	a3,a5,17
    80001064:	4745                	li	a4,17
    return 0;
    80001066:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    80001068:	00e68663          	beq	a3,a4,80001074 <walkaddr+0x32>
}
    8000106c:	60a2                	ld	ra,8(sp)
    8000106e:	6402                	ld	s0,0(sp)
    80001070:	0141                	addi	sp,sp,16
    80001072:	8082                	ret
  pa = PTE2PA(*pte);
    80001074:	83a9                	srli	a5,a5,0xa
    80001076:	00c79513          	slli	a0,a5,0xc
  return pa;
    8000107a:	bfcd                	j	8000106c <walkaddr+0x2a>

000000008000107c <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    8000107c:	715d                	addi	sp,sp,-80
    8000107e:	e486                	sd	ra,72(sp)
    80001080:	e0a2                	sd	s0,64(sp)
    80001082:	fc26                	sd	s1,56(sp)
    80001084:	f84a                	sd	s2,48(sp)
    80001086:	f44e                	sd	s3,40(sp)
    80001088:	f052                	sd	s4,32(sp)
    8000108a:	ec56                	sd	s5,24(sp)
    8000108c:	e85a                	sd	s6,16(sp)
    8000108e:	e45e                	sd	s7,8(sp)
    80001090:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80001092:	03459793          	slli	a5,a1,0x34
    80001096:	eba1                	bnez	a5,800010e6 <mappages+0x6a>
    80001098:	8a2a                	mv	s4,a0
    8000109a:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    8000109c:	03461793          	slli	a5,a2,0x34
    800010a0:	eba9                	bnez	a5,800010f2 <mappages+0x76>
    panic("mappages: size not aligned");

  if (size == 0)
    800010a2:	ce31                	beqz	a2,800010fe <mappages+0x82>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    800010a4:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    800010a8:	80060613          	addi	a2,a2,-2048
    800010ac:	00b60933          	add	s2,a2,a1
  a = va;
    800010b0:	84ae                	mv	s1,a1
  for (;;) {
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010b2:	4b05                	li	s6,1
    800010b4:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    800010b8:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010ba:	865a                	mv	a2,s6
    800010bc:	85a6                	mv	a1,s1
    800010be:	8552                	mv	a0,s4
    800010c0:	ee9ff0ef          	jal	80000fa8 <walk>
    800010c4:	c929                	beqz	a0,80001116 <mappages+0x9a>
    if (*pte & PTE_V)
    800010c6:	611c                	ld	a5,0(a0)
    800010c8:	8b85                	andi	a5,a5,1
    800010ca:	e3a1                	bnez	a5,8000110a <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800010cc:	013487b3          	add	a5,s1,s3
    800010d0:	83b1                	srli	a5,a5,0xc
    800010d2:	07aa                	slli	a5,a5,0xa
    800010d4:	0157e7b3          	or	a5,a5,s5
    800010d8:	0017e793          	ori	a5,a5,1
    800010dc:	e11c                	sd	a5,0(a0)
    if (a == last)
    800010de:	05248863          	beq	s1,s2,8000112e <mappages+0xb2>
    a += PGSIZE;
    800010e2:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010e4:	bfd9                	j	800010ba <mappages+0x3e>
    panic("mappages: va not aligned");
    800010e6:	00007517          	auipc	a0,0x7
    800010ea:	fd250513          	addi	a0,a0,-46 # 800080b8 <etext+0xb8>
    800010ee:	f68ff0ef          	jal	80000856 <panic>
    panic("mappages: size not aligned");
    800010f2:	00007517          	auipc	a0,0x7
    800010f6:	fe650513          	addi	a0,a0,-26 # 800080d8 <etext+0xd8>
    800010fa:	f5cff0ef          	jal	80000856 <panic>
    panic("mappages: size");
    800010fe:	00007517          	auipc	a0,0x7
    80001102:	ffa50513          	addi	a0,a0,-6 # 800080f8 <etext+0xf8>
    80001106:	f50ff0ef          	jal	80000856 <panic>
      panic("mappages: remap");
    8000110a:	00007517          	auipc	a0,0x7
    8000110e:	ffe50513          	addi	a0,a0,-2 # 80008108 <etext+0x108>
    80001112:	f44ff0ef          	jal	80000856 <panic>
      return -1;
    80001116:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001118:	60a6                	ld	ra,72(sp)
    8000111a:	6406                	ld	s0,64(sp)
    8000111c:	74e2                	ld	s1,56(sp)
    8000111e:	7942                	ld	s2,48(sp)
    80001120:	79a2                	ld	s3,40(sp)
    80001122:	7a02                	ld	s4,32(sp)
    80001124:	6ae2                	ld	s5,24(sp)
    80001126:	6b42                	ld	s6,16(sp)
    80001128:	6ba2                	ld	s7,8(sp)
    8000112a:	6161                	addi	sp,sp,80
    8000112c:	8082                	ret
  return 0;
    8000112e:	4501                	li	a0,0
    80001130:	b7e5                	j	80001118 <mappages+0x9c>

0000000080001132 <kvmmap>:
{
    80001132:	1141                	addi	sp,sp,-16
    80001134:	e406                	sd	ra,8(sp)
    80001136:	e022                	sd	s0,0(sp)
    80001138:	0800                	addi	s0,sp,16
    8000113a:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    8000113c:	86b2                	mv	a3,a2
    8000113e:	863e                	mv	a2,a5
    80001140:	f3dff0ef          	jal	8000107c <mappages>
    80001144:	e509                	bnez	a0,8000114e <kvmmap+0x1c>
}
    80001146:	60a2                	ld	ra,8(sp)
    80001148:	6402                	ld	s0,0(sp)
    8000114a:	0141                	addi	sp,sp,16
    8000114c:	8082                	ret
    panic("kvmmap");
    8000114e:	00007517          	auipc	a0,0x7
    80001152:	fca50513          	addi	a0,a0,-54 # 80008118 <etext+0x118>
    80001156:	f00ff0ef          	jal	80000856 <panic>

000000008000115a <kvmmake>:
{
    8000115a:	1101                	addi	sp,sp,-32
    8000115c:	ec06                	sd	ra,24(sp)
    8000115e:	e822                	sd	s0,16(sp)
    80001160:	e426                	sd	s1,8(sp)
    80001162:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    80001164:	a0dff0ef          	jal	80000b70 <kalloc>
    80001168:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    8000116a:	6605                	lui	a2,0x1
    8000116c:	4581                	li	a1,0
    8000116e:	b9dff0ef          	jal	80000d0a <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001172:	4719                	li	a4,6
    80001174:	6685                	lui	a3,0x1
    80001176:	10000637          	lui	a2,0x10000
    8000117a:	85b2                	mv	a1,a2
    8000117c:	8526                	mv	a0,s1
    8000117e:	fb5ff0ef          	jal	80001132 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001182:	4719                	li	a4,6
    80001184:	6685                	lui	a3,0x1
    80001186:	10001637          	lui	a2,0x10001
    8000118a:	85b2                	mv	a1,a2
    8000118c:	8526                	mv	a0,s1
    8000118e:	fa5ff0ef          	jal	80001132 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001192:	4719                	li	a4,6
    80001194:	040006b7          	lui	a3,0x4000
    80001198:	0c000637          	lui	a2,0xc000
    8000119c:	85b2                	mv	a1,a2
    8000119e:	8526                	mv	a0,s1
    800011a0:	f93ff0ef          	jal	80001132 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    800011a4:	4729                	li	a4,10
    800011a6:	80007697          	auipc	a3,0x80007
    800011aa:	e5a68693          	addi	a3,a3,-422 # 8000 <_entry-0x7fff8000>
    800011ae:	4605                	li	a2,1
    800011b0:	067e                	slli	a2,a2,0x1f
    800011b2:	85b2                	mv	a1,a2
    800011b4:	8526                	mv	a0,s1
    800011b6:	f7dff0ef          	jal	80001132 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    800011ba:	4719                	li	a4,6
    800011bc:	00007697          	auipc	a3,0x7
    800011c0:	e4468693          	addi	a3,a3,-444 # 80008000 <etext>
    800011c4:	47c5                	li	a5,17
    800011c6:	07ee                	slli	a5,a5,0x1b
    800011c8:	40d786b3          	sub	a3,a5,a3
    800011cc:	00007617          	auipc	a2,0x7
    800011d0:	e3460613          	addi	a2,a2,-460 # 80008000 <etext>
    800011d4:	85b2                	mv	a1,a2
    800011d6:	8526                	mv	a0,s1
    800011d8:	f5bff0ef          	jal	80001132 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800011dc:	4729                	li	a4,10
    800011de:	6685                	lui	a3,0x1
    800011e0:	00006617          	auipc	a2,0x6
    800011e4:	e2060613          	addi	a2,a2,-480 # 80007000 <_trampoline>
    800011e8:	040005b7          	lui	a1,0x4000
    800011ec:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800011ee:	05b2                	slli	a1,a1,0xc
    800011f0:	8526                	mv	a0,s1
    800011f2:	f41ff0ef          	jal	80001132 <kvmmap>
  proc_mapstacks(kpgtbl);
    800011f6:	8526                	mv	a0,s1
    800011f8:	5ec000ef          	jal	800017e4 <proc_mapstacks>
}
    800011fc:	8526                	mv	a0,s1
    800011fe:	60e2                	ld	ra,24(sp)
    80001200:	6442                	ld	s0,16(sp)
    80001202:	64a2                	ld	s1,8(sp)
    80001204:	6105                	addi	sp,sp,32
    80001206:	8082                	ret

0000000080001208 <kvminit>:
{
    80001208:	1141                	addi	sp,sp,-16
    8000120a:	e406                	sd	ra,8(sp)
    8000120c:	e022                	sd	s0,0(sp)
    8000120e:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80001210:	f4bff0ef          	jal	8000115a <kvmmake>
    80001214:	0000a797          	auipc	a5,0xa
    80001218:	70a7ba23          	sd	a0,1812(a5) # 8000b928 <kernel_pagetable>
}
    8000121c:	60a2                	ld	ra,8(sp)
    8000121e:	6402                	ld	s0,0(sp)
    80001220:	0141                	addi	sp,sp,16
    80001222:	8082                	ret

0000000080001224 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001224:	1101                	addi	sp,sp,-32
    80001226:	ec06                	sd	ra,24(sp)
    80001228:	e822                	sd	s0,16(sp)
    8000122a:	e426                	sd	s1,8(sp)
    8000122c:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    8000122e:	943ff0ef          	jal	80000b70 <kalloc>
    80001232:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001234:	c509                	beqz	a0,8000123e <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80001236:	6605                	lui	a2,0x1
    80001238:	4581                	li	a1,0
    8000123a:	ad1ff0ef          	jal	80000d0a <memset>
  return pagetable;
}
    8000123e:	8526                	mv	a0,s1
    80001240:	60e2                	ld	ra,24(sp)
    80001242:	6442                	ld	s0,16(sp)
    80001244:	64a2                	ld	s1,8(sp)
    80001246:	6105                	addi	sp,sp,32
    80001248:	8082                	ret

000000008000124a <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    8000124a:	7139                	addi	sp,sp,-64
    8000124c:	fc06                	sd	ra,56(sp)
    8000124e:	f822                	sd	s0,48(sp)
    80001250:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80001252:	03459793          	slli	a5,a1,0x34
    80001256:	e38d                	bnez	a5,80001278 <uvmunmap+0x2e>
    80001258:	f04a                	sd	s2,32(sp)
    8000125a:	ec4e                	sd	s3,24(sp)
    8000125c:	e852                	sd	s4,16(sp)
    8000125e:	e456                	sd	s5,8(sp)
    80001260:	e05a                	sd	s6,0(sp)
    80001262:	8a2a                	mv	s4,a0
    80001264:	892e                	mv	s2,a1
    80001266:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    80001268:	0632                	slli	a2,a2,0xc
    8000126a:	00b609b3          	add	s3,a2,a1
    8000126e:	6b05                	lui	s6,0x1
    80001270:	0535f963          	bgeu	a1,s3,800012c2 <uvmunmap+0x78>
    80001274:	f426                	sd	s1,40(sp)
    80001276:	a015                	j	8000129a <uvmunmap+0x50>
    80001278:	f426                	sd	s1,40(sp)
    8000127a:	f04a                	sd	s2,32(sp)
    8000127c:	ec4e                	sd	s3,24(sp)
    8000127e:	e852                	sd	s4,16(sp)
    80001280:	e456                	sd	s5,8(sp)
    80001282:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    80001284:	00007517          	auipc	a0,0x7
    80001288:	e9c50513          	addi	a0,a0,-356 # 80008120 <etext+0x120>
    8000128c:	dcaff0ef          	jal	80000856 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    80001290:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    80001294:	995a                	add	s2,s2,s6
    80001296:	03397563          	bgeu	s2,s3,800012c0 <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    8000129a:	4601                	li	a2,0
    8000129c:	85ca                	mv	a1,s2
    8000129e:	8552                	mv	a0,s4
    800012a0:	d09ff0ef          	jal	80000fa8 <walk>
    800012a4:	84aa                	mv	s1,a0
    800012a6:	d57d                	beqz	a0,80001294 <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    800012a8:	611c                	ld	a5,0(a0)
    800012aa:	0017f713          	andi	a4,a5,1
    800012ae:	d37d                	beqz	a4,80001294 <uvmunmap+0x4a>
    if (do_free) {
    800012b0:	fe0a80e3          	beqz	s5,80001290 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    800012b4:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    800012b6:	00c79513          	slli	a0,a5,0xc
    800012ba:	fceff0ef          	jal	80000a88 <kfree>
    800012be:	bfc9                	j	80001290 <uvmunmap+0x46>
    800012c0:	74a2                	ld	s1,40(sp)
    800012c2:	7902                	ld	s2,32(sp)
    800012c4:	69e2                	ld	s3,24(sp)
    800012c6:	6a42                	ld	s4,16(sp)
    800012c8:	6aa2                	ld	s5,8(sp)
    800012ca:	6b02                	ld	s6,0(sp)
  }
}
    800012cc:	70e2                	ld	ra,56(sp)
    800012ce:	7442                	ld	s0,48(sp)
    800012d0:	6121                	addi	sp,sp,64
    800012d2:	8082                	ret

00000000800012d4 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800012d4:	1101                	addi	sp,sp,-32
    800012d6:	ec06                	sd	ra,24(sp)
    800012d8:	e822                	sd	s0,16(sp)
    800012da:	e426                	sd	s1,8(sp)
    800012dc:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    800012de:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    800012e0:	00b67d63          	bgeu	a2,a1,800012fa <uvmdealloc+0x26>
    800012e4:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    800012e6:	6785                	lui	a5,0x1
    800012e8:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012ea:	00f60733          	add	a4,a2,a5
    800012ee:	76fd                	lui	a3,0xfffff
    800012f0:	8f75                	and	a4,a4,a3
    800012f2:	97ae                	add	a5,a5,a1
    800012f4:	8ff5                	and	a5,a5,a3
    800012f6:	00f76863          	bltu	a4,a5,80001306 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800012fa:	8526                	mv	a0,s1
    800012fc:	60e2                	ld	ra,24(sp)
    800012fe:	6442                	ld	s0,16(sp)
    80001300:	64a2                	ld	s1,8(sp)
    80001302:	6105                	addi	sp,sp,32
    80001304:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001306:	8f99                	sub	a5,a5,a4
    80001308:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000130a:	4685                	li	a3,1
    8000130c:	0007861b          	sext.w	a2,a5
    80001310:	85ba                	mv	a1,a4
    80001312:	f39ff0ef          	jal	8000124a <uvmunmap>
    80001316:	b7d5                	j	800012fa <uvmdealloc+0x26>

0000000080001318 <uvmalloc>:
  if (newsz < oldsz)
    80001318:	0ab66163          	bltu	a2,a1,800013ba <uvmalloc+0xa2>
{
    8000131c:	715d                	addi	sp,sp,-80
    8000131e:	e486                	sd	ra,72(sp)
    80001320:	e0a2                	sd	s0,64(sp)
    80001322:	f84a                	sd	s2,48(sp)
    80001324:	f052                	sd	s4,32(sp)
    80001326:	ec56                	sd	s5,24(sp)
    80001328:	e45e                	sd	s7,8(sp)
    8000132a:	0880                	addi	s0,sp,80
    8000132c:	8aaa                	mv	s5,a0
    8000132e:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001330:	6785                	lui	a5,0x1
    80001332:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001334:	95be                	add	a1,a1,a5
    80001336:	77fd                	lui	a5,0xfffff
    80001338:	00f5f933          	and	s2,a1,a5
    8000133c:	8bca                	mv	s7,s2
  for (a = oldsz; a < newsz; a += PGSIZE) {
    8000133e:	08c97063          	bgeu	s2,a2,800013be <uvmalloc+0xa6>
    80001342:	fc26                	sd	s1,56(sp)
    80001344:	f44e                	sd	s3,40(sp)
    80001346:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    80001348:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    8000134a:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    8000134e:	823ff0ef          	jal	80000b70 <kalloc>
    80001352:	84aa                	mv	s1,a0
    if (mem == 0) {
    80001354:	c50d                	beqz	a0,8000137e <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    80001356:	864e                	mv	a2,s3
    80001358:	4581                	li	a1,0
    8000135a:	9b1ff0ef          	jal	80000d0a <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    8000135e:	875a                	mv	a4,s6
    80001360:	86a6                	mv	a3,s1
    80001362:	864e                	mv	a2,s3
    80001364:	85ca                	mv	a1,s2
    80001366:	8556                	mv	a0,s5
    80001368:	d15ff0ef          	jal	8000107c <mappages>
    8000136c:	e915                	bnez	a0,800013a0 <uvmalloc+0x88>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    8000136e:	994e                	add	s2,s2,s3
    80001370:	fd496fe3          	bltu	s2,s4,8000134e <uvmalloc+0x36>
  return newsz;
    80001374:	8552                	mv	a0,s4
    80001376:	74e2                	ld	s1,56(sp)
    80001378:	79a2                	ld	s3,40(sp)
    8000137a:	6b42                	ld	s6,16(sp)
    8000137c:	a811                	j	80001390 <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    8000137e:	865e                	mv	a2,s7
    80001380:	85ca                	mv	a1,s2
    80001382:	8556                	mv	a0,s5
    80001384:	f51ff0ef          	jal	800012d4 <uvmdealloc>
      return 0;
    80001388:	4501                	li	a0,0
    8000138a:	74e2                	ld	s1,56(sp)
    8000138c:	79a2                	ld	s3,40(sp)
    8000138e:	6b42                	ld	s6,16(sp)
}
    80001390:	60a6                	ld	ra,72(sp)
    80001392:	6406                	ld	s0,64(sp)
    80001394:	7942                	ld	s2,48(sp)
    80001396:	7a02                	ld	s4,32(sp)
    80001398:	6ae2                	ld	s5,24(sp)
    8000139a:	6ba2                	ld	s7,8(sp)
    8000139c:	6161                	addi	sp,sp,80
    8000139e:	8082                	ret
      kfree(mem);
    800013a0:	8526                	mv	a0,s1
    800013a2:	ee6ff0ef          	jal	80000a88 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800013a6:	865e                	mv	a2,s7
    800013a8:	85ca                	mv	a1,s2
    800013aa:	8556                	mv	a0,s5
    800013ac:	f29ff0ef          	jal	800012d4 <uvmdealloc>
      return 0;
    800013b0:	4501                	li	a0,0
    800013b2:	74e2                	ld	s1,56(sp)
    800013b4:	79a2                	ld	s3,40(sp)
    800013b6:	6b42                	ld	s6,16(sp)
    800013b8:	bfe1                	j	80001390 <uvmalloc+0x78>
    return oldsz;
    800013ba:	852e                	mv	a0,a1
}
    800013bc:	8082                	ret
  return newsz;
    800013be:	8532                	mv	a0,a2
    800013c0:	bfc1                	j	80001390 <uvmalloc+0x78>

00000000800013c2 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800013c2:	7179                	addi	sp,sp,-48
    800013c4:	f406                	sd	ra,40(sp)
    800013c6:	f022                	sd	s0,32(sp)
    800013c8:	ec26                	sd	s1,24(sp)
    800013ca:	e84a                	sd	s2,16(sp)
    800013cc:	e44e                	sd	s3,8(sp)
    800013ce:	1800                	addi	s0,sp,48
    800013d0:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    800013d2:	84aa                	mv	s1,a0
    800013d4:	6905                	lui	s2,0x1
    800013d6:	992a                	add	s2,s2,a0
    800013d8:	a811                	j	800013ec <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if (pte & PTE_V) {
      panic("freewalk: leaf");
    800013da:	00007517          	auipc	a0,0x7
    800013de:	d5e50513          	addi	a0,a0,-674 # 80008138 <etext+0x138>
    800013e2:	c74ff0ef          	jal	80000856 <panic>
  for (int i = 0; i < 512; i++) {
    800013e6:	04a1                	addi	s1,s1,8
    800013e8:	03248163          	beq	s1,s2,8000140a <freewalk+0x48>
    pte_t pte = pagetable[i];
    800013ec:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    800013ee:	0017f713          	andi	a4,a5,1
    800013f2:	db75                	beqz	a4,800013e6 <freewalk+0x24>
    800013f4:	00e7f713          	andi	a4,a5,14
    800013f8:	f36d                	bnez	a4,800013da <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    800013fa:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800013fc:	00c79513          	slli	a0,a5,0xc
    80001400:	fc3ff0ef          	jal	800013c2 <freewalk>
      pagetable[i] = 0;
    80001404:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001408:	bff9                	j	800013e6 <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
    8000140a:	854e                	mv	a0,s3
    8000140c:	e7cff0ef          	jal	80000a88 <kfree>
}
    80001410:	70a2                	ld	ra,40(sp)
    80001412:	7402                	ld	s0,32(sp)
    80001414:	64e2                	ld	s1,24(sp)
    80001416:	6942                	ld	s2,16(sp)
    80001418:	69a2                	ld	s3,8(sp)
    8000141a:	6145                	addi	sp,sp,48
    8000141c:	8082                	ret

000000008000141e <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    8000141e:	1101                	addi	sp,sp,-32
    80001420:	ec06                	sd	ra,24(sp)
    80001422:	e822                	sd	s0,16(sp)
    80001424:	e426                	sd	s1,8(sp)
    80001426:	1000                	addi	s0,sp,32
    80001428:	84aa                	mv	s1,a0
  if (sz > 0)
    8000142a:	e989                	bnez	a1,8000143c <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    8000142c:	8526                	mv	a0,s1
    8000142e:	f95ff0ef          	jal	800013c2 <freewalk>
}
    80001432:	60e2                	ld	ra,24(sp)
    80001434:	6442                	ld	s0,16(sp)
    80001436:	64a2                	ld	s1,8(sp)
    80001438:	6105                	addi	sp,sp,32
    8000143a:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    8000143c:	6785                	lui	a5,0x1
    8000143e:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001440:	95be                	add	a1,a1,a5
    80001442:	4685                	li	a3,1
    80001444:	00c5d613          	srli	a2,a1,0xc
    80001448:	4581                	li	a1,0
    8000144a:	e01ff0ef          	jal	8000124a <uvmunmap>
    8000144e:	bff9                	j	8000142c <uvmfree+0xe>

0000000080001450 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    80001450:	ca59                	beqz	a2,800014e6 <uvmcopy+0x96>
{
    80001452:	715d                	addi	sp,sp,-80
    80001454:	e486                	sd	ra,72(sp)
    80001456:	e0a2                	sd	s0,64(sp)
    80001458:	fc26                	sd	s1,56(sp)
    8000145a:	f84a                	sd	s2,48(sp)
    8000145c:	f44e                	sd	s3,40(sp)
    8000145e:	f052                	sd	s4,32(sp)
    80001460:	ec56                	sd	s5,24(sp)
    80001462:	e85a                	sd	s6,16(sp)
    80001464:	e45e                	sd	s7,8(sp)
    80001466:	0880                	addi	s0,sp,80
    80001468:	8b2a                	mv	s6,a0
    8000146a:	8bae                	mv	s7,a1
    8000146c:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    8000146e:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    80001470:	6a05                	lui	s4,0x1
    80001472:	a021                	j	8000147a <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    80001474:	94d2                	add	s1,s1,s4
    80001476:	0554fc63          	bgeu	s1,s5,800014ce <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    8000147a:	4601                	li	a2,0
    8000147c:	85a6                	mv	a1,s1
    8000147e:	855a                	mv	a0,s6
    80001480:	b29ff0ef          	jal	80000fa8 <walk>
    80001484:	d965                	beqz	a0,80001474 <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    80001486:	00053983          	ld	s3,0(a0)
    8000148a:	0019f793          	andi	a5,s3,1
    8000148e:	d3fd                	beqz	a5,80001474 <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    80001490:	ee0ff0ef          	jal	80000b70 <kalloc>
    80001494:	892a                	mv	s2,a0
    80001496:	c11d                	beqz	a0,800014bc <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    80001498:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    8000149c:	8652                	mv	a2,s4
    8000149e:	05b2                	slli	a1,a1,0xc
    800014a0:	8cbff0ef          	jal	80000d6a <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    800014a4:	3ff9f713          	andi	a4,s3,1023
    800014a8:	86ca                	mv	a3,s2
    800014aa:	8652                	mv	a2,s4
    800014ac:	85a6                	mv	a1,s1
    800014ae:	855e                	mv	a0,s7
    800014b0:	bcdff0ef          	jal	8000107c <mappages>
    800014b4:	d161                	beqz	a0,80001474 <uvmcopy+0x24>
      kfree(mem);
    800014b6:	854a                	mv	a0,s2
    800014b8:	dd0ff0ef          	jal	80000a88 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800014bc:	4685                	li	a3,1
    800014be:	00c4d613          	srli	a2,s1,0xc
    800014c2:	4581                	li	a1,0
    800014c4:	855e                	mv	a0,s7
    800014c6:	d85ff0ef          	jal	8000124a <uvmunmap>
  return -1;
    800014ca:	557d                	li	a0,-1
    800014cc:	a011                	j	800014d0 <uvmcopy+0x80>
  return 0;
    800014ce:	4501                	li	a0,0
}
    800014d0:	60a6                	ld	ra,72(sp)
    800014d2:	6406                	ld	s0,64(sp)
    800014d4:	74e2                	ld	s1,56(sp)
    800014d6:	7942                	ld	s2,48(sp)
    800014d8:	79a2                	ld	s3,40(sp)
    800014da:	7a02                	ld	s4,32(sp)
    800014dc:	6ae2                	ld	s5,24(sp)
    800014de:	6b42                	ld	s6,16(sp)
    800014e0:	6ba2                	ld	s7,8(sp)
    800014e2:	6161                	addi	sp,sp,80
    800014e4:	8082                	ret
  return 0;
    800014e6:	4501                	li	a0,0
}
    800014e8:	8082                	ret

00000000800014ea <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800014ea:	1141                	addi	sp,sp,-16
    800014ec:	e406                	sd	ra,8(sp)
    800014ee:	e022                	sd	s0,0(sp)
    800014f0:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    800014f2:	4601                	li	a2,0
    800014f4:	ab5ff0ef          	jal	80000fa8 <walk>
  if (pte == 0)
    800014f8:	c901                	beqz	a0,80001508 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800014fa:	611c                	ld	a5,0(a0)
    800014fc:	9bbd                	andi	a5,a5,-17
    800014fe:	e11c                	sd	a5,0(a0)
}
    80001500:	60a2                	ld	ra,8(sp)
    80001502:	6402                	ld	s0,0(sp)
    80001504:	0141                	addi	sp,sp,16
    80001506:	8082                	ret
    panic("uvmclear");
    80001508:	00007517          	auipc	a0,0x7
    8000150c:	c4050513          	addi	a0,a0,-960 # 80008148 <etext+0x148>
    80001510:	b46ff0ef          	jal	80000856 <panic>

0000000080001514 <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    80001514:	1141                	addi	sp,sp,-16
    80001516:	e406                	sd	ra,8(sp)
    80001518:	e022                	sd	s0,0(sp)
    8000151a:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    8000151c:	4601                	li	a2,0
    8000151e:	a8bff0ef          	jal	80000fa8 <walk>
  if (pte == 0) {
    80001522:	c119                	beqz	a0,80001528 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V) {
    80001524:	6108                	ld	a0,0(a0)
    80001526:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80001528:	60a2                	ld	ra,8(sp)
    8000152a:	6402                	ld	s0,0(sp)
    8000152c:	0141                	addi	sp,sp,16
    8000152e:	8082                	ret

0000000080001530 <vmfault>:
{
    80001530:	7179                	addi	sp,sp,-48
    80001532:	f406                	sd	ra,40(sp)
    80001534:	f022                	sd	s0,32(sp)
    80001536:	e052                	sd	s4,0(sp)
    80001538:	1800                	addi	s0,sp,48
    return 0;
    8000153a:	4a01                	li	s4,0
  if (va >= psz)
    8000153c:	00b66863          	bltu	a2,a1,8000154c <vmfault+0x1c>
}
    80001540:	8552                	mv	a0,s4
    80001542:	70a2                	ld	ra,40(sp)
    80001544:	7402                	ld	s0,32(sp)
    80001546:	6a02                	ld	s4,0(sp)
    80001548:	6145                	addi	sp,sp,48
    8000154a:	8082                	ret
    8000154c:	ec26                	sd	s1,24(sp)
    8000154e:	e44e                	sd	s3,8(sp)
    80001550:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    80001552:	77fd                	lui	a5,0xfffff
    80001554:	00f679b3          	and	s3,a2,a5
  if (ismapped(pagetable, va)) {
    80001558:	85ce                	mv	a1,s3
    8000155a:	fbbff0ef          	jal	80001514 <ismapped>
    return 0;
    8000155e:	4a01                	li	s4,0
  if (ismapped(pagetable, va)) {
    80001560:	c501                	beqz	a0,80001568 <vmfault+0x38>
    80001562:	64e2                	ld	s1,24(sp)
    80001564:	69a2                	ld	s3,8(sp)
    80001566:	bfe9                	j	80001540 <vmfault+0x10>
    80001568:	e84a                	sd	s2,16(sp)
  mem = (uint64)kalloc();
    8000156a:	e06ff0ef          	jal	80000b70 <kalloc>
    8000156e:	892a                	mv	s2,a0
  if (mem == 0)
    80001570:	c915                	beqz	a0,800015a4 <vmfault+0x74>
  mem = (uint64)kalloc();
    80001572:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    80001574:	6605                	lui	a2,0x1
    80001576:	4581                	li	a1,0
    80001578:	f92ff0ef          	jal	80000d0a <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    8000157c:	4759                	li	a4,22
    8000157e:	86ca                	mv	a3,s2
    80001580:	6605                	lui	a2,0x1
    80001582:	85ce                	mv	a1,s3
    80001584:	8526                	mv	a0,s1
    80001586:	af7ff0ef          	jal	8000107c <mappages>
    8000158a:	e509                	bnez	a0,80001594 <vmfault+0x64>
    8000158c:	64e2                	ld	s1,24(sp)
    8000158e:	6942                	ld	s2,16(sp)
    80001590:	69a2                	ld	s3,8(sp)
    80001592:	b77d                	j	80001540 <vmfault+0x10>
    kfree((void *)mem);
    80001594:	854a                	mv	a0,s2
    80001596:	cf2ff0ef          	jal	80000a88 <kfree>
    return 0;
    8000159a:	4a01                	li	s4,0
    8000159c:	64e2                	ld	s1,24(sp)
    8000159e:	6942                	ld	s2,16(sp)
    800015a0:	69a2                	ld	s3,8(sp)
    800015a2:	bf79                	j	80001540 <vmfault+0x10>
    800015a4:	64e2                	ld	s1,24(sp)
    800015a6:	6942                	ld	s2,16(sp)
    800015a8:	69a2                	ld	s3,8(sp)
    800015aa:	bf59                	j	80001540 <vmfault+0x10>

00000000800015ac <copyout>:
  while (len > 0) {
    800015ac:	cf49                	beqz	a4,80001646 <copyout+0x9a>
{
    800015ae:	7159                	addi	sp,sp,-112
    800015b0:	f486                	sd	ra,104(sp)
    800015b2:	f0a2                	sd	s0,96(sp)
    800015b4:	eca6                	sd	s1,88(sp)
    800015b6:	e8ca                	sd	s2,80(sp)
    800015b8:	e4ce                	sd	s3,72(sp)
    800015ba:	e0d2                	sd	s4,64(sp)
    800015bc:	fc56                	sd	s5,56(sp)
    800015be:	f85a                	sd	s6,48(sp)
    800015c0:	f45e                	sd	s7,40(sp)
    800015c2:	f062                	sd	s8,32(sp)
    800015c4:	ec66                	sd	s9,24(sp)
    800015c6:	e86a                	sd	s10,16(sp)
    800015c8:	e46e                	sd	s11,8(sp)
    800015ca:	1880                	addi	s0,sp,112
    800015cc:	8baa                	mv	s7,a0
    800015ce:	8dae                	mv	s11,a1
    800015d0:	8a32                	mv	s4,a2
    800015d2:	8b36                	mv	s6,a3
    800015d4:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    800015d6:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    800015d8:	5cfd                	li	s9,-1
    800015da:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    800015de:	6c05                	lui	s8,0x1
    800015e0:	a005                	j	80001600 <copyout+0x54>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    800015e2:	409a0533          	sub	a0,s4,s1
    800015e6:	0009061b          	sext.w	a2,s2
    800015ea:	85da                	mv	a1,s6
    800015ec:	954e                	add	a0,a0,s3
    800015ee:	f7cff0ef          	jal	80000d6a <memmove>
    len -= n;
    800015f2:	412a8ab3          	sub	s5,s5,s2
    src += n;
    800015f6:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    800015f8:	01848a33          	add	s4,s1,s8
  while (len > 0) {
    800015fc:	040a8363          	beqz	s5,80001642 <copyout+0x96>
    va0 = PGROUNDDOWN(dstva);
    80001600:	01aa74b3          	and	s1,s4,s10
    if (va0 >= MAXVA)
    80001604:	049ce363          	bltu	s9,s1,8000164a <copyout+0x9e>
    pa0 = walkaddr(pagetable, va0);
    80001608:	85a6                	mv	a1,s1
    8000160a:	855e                	mv	a0,s7
    8000160c:	a37ff0ef          	jal	80001042 <walkaddr>
    80001610:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    80001612:	e909                	bnez	a0,80001624 <copyout+0x78>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    80001614:	4681                	li	a3,0
    80001616:	8626                	mv	a2,s1
    80001618:	85ee                	mv	a1,s11
    8000161a:	855e                	mv	a0,s7
    8000161c:	f15ff0ef          	jal	80001530 <vmfault>
    80001620:	89aa                	mv	s3,a0
    80001622:	c521                	beqz	a0,8000166a <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    80001624:	4601                	li	a2,0
    80001626:	85a6                	mv	a1,s1
    80001628:	855e                	mv	a0,s7
    8000162a:	97fff0ef          	jal	80000fa8 <walk>
    if ((*pte & PTE_W) == 0)
    8000162e:	611c                	ld	a5,0(a0)
    80001630:	8b91                	andi	a5,a5,4
    80001632:	cf95                	beqz	a5,8000166e <copyout+0xc2>
    n = PGSIZE - (dstva - va0);
    80001634:	41448933          	sub	s2,s1,s4
    80001638:	9962                	add	s2,s2,s8
    if (n > len)
    8000163a:	fb2af4e3          	bgeu	s5,s2,800015e2 <copyout+0x36>
    8000163e:	8956                	mv	s2,s5
    80001640:	b74d                	j	800015e2 <copyout+0x36>
  return 0;
    80001642:	4501                	li	a0,0
    80001644:	a021                	j	8000164c <copyout+0xa0>
    80001646:	4501                	li	a0,0
}
    80001648:	8082                	ret
      return -1;
    8000164a:	557d                	li	a0,-1
}
    8000164c:	70a6                	ld	ra,104(sp)
    8000164e:	7406                	ld	s0,96(sp)
    80001650:	64e6                	ld	s1,88(sp)
    80001652:	6946                	ld	s2,80(sp)
    80001654:	69a6                	ld	s3,72(sp)
    80001656:	6a06                	ld	s4,64(sp)
    80001658:	7ae2                	ld	s5,56(sp)
    8000165a:	7b42                	ld	s6,48(sp)
    8000165c:	7ba2                	ld	s7,40(sp)
    8000165e:	7c02                	ld	s8,32(sp)
    80001660:	6ce2                	ld	s9,24(sp)
    80001662:	6d42                	ld	s10,16(sp)
    80001664:	6da2                	ld	s11,8(sp)
    80001666:	6165                	addi	sp,sp,112
    80001668:	8082                	ret
        return -1;
    8000166a:	557d                	li	a0,-1
    8000166c:	b7c5                	j	8000164c <copyout+0xa0>
      return -1;
    8000166e:	557d                	li	a0,-1
    80001670:	bff1                	j	8000164c <copyout+0xa0>

0000000080001672 <copyin>:
  while (len > 0) {
    80001672:	cf41                	beqz	a4,8000170a <copyin+0x98>
{
    80001674:	711d                	addi	sp,sp,-96
    80001676:	ec86                	sd	ra,88(sp)
    80001678:	e8a2                	sd	s0,80(sp)
    8000167a:	e4a6                	sd	s1,72(sp)
    8000167c:	e0ca                	sd	s2,64(sp)
    8000167e:	fc4e                	sd	s3,56(sp)
    80001680:	f852                	sd	s4,48(sp)
    80001682:	f456                	sd	s5,40(sp)
    80001684:	f05a                	sd	s6,32(sp)
    80001686:	ec5e                	sd	s7,24(sp)
    80001688:	e862                	sd	s8,16(sp)
    8000168a:	e466                	sd	s9,8(sp)
    8000168c:	e06a                	sd	s10,0(sp)
    8000168e:	1080                	addi	s0,sp,96
    80001690:	8baa                	mv	s7,a0
    80001692:	8cae                	mv	s9,a1
    80001694:	8ab2                	mv	s5,a2
    80001696:	8936                	mv	s2,a3
    80001698:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    8000169a:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    8000169c:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    8000169e:	6b05                	lui	s6,0x1
    800016a0:	a035                	j	800016cc <copyin+0x5a>
    800016a2:	412984b3          	sub	s1,s3,s2
    800016a6:	94da                	add	s1,s1,s6
    if (n > len)
    800016a8:	009a7363          	bgeu	s4,s1,800016ae <copyin+0x3c>
    800016ac:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800016ae:	413905b3          	sub	a1,s2,s3
    800016b2:	0004861b          	sext.w	a2,s1
    800016b6:	95aa                	add	a1,a1,a0
    800016b8:	8556                	mv	a0,s5
    800016ba:	eb0ff0ef          	jal	80000d6a <memmove>
    len -= n;
    800016be:	409a0a33          	sub	s4,s4,s1
    dst += n;
    800016c2:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    800016c4:	01698933          	add	s2,s3,s6
  while (len > 0) {
    800016c8:	020a0263          	beqz	s4,800016ec <copyin+0x7a>
    va0 = PGROUNDDOWN(srcva);
    800016cc:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    800016d0:	85ce                	mv	a1,s3
    800016d2:	855e                	mv	a0,s7
    800016d4:	96fff0ef          	jal	80001042 <walkaddr>
    if (pa0 == 0) {
    800016d8:	f569                	bnez	a0,800016a2 <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016da:	86ea                	mv	a3,s10
    800016dc:	864e                	mv	a2,s3
    800016de:	85e6                	mv	a1,s9
    800016e0:	855e                	mv	a0,s7
    800016e2:	e4fff0ef          	jal	80001530 <vmfault>
    800016e6:	fd55                	bnez	a0,800016a2 <copyin+0x30>
        return -1;
    800016e8:	557d                	li	a0,-1
    800016ea:	a011                	j	800016ee <copyin+0x7c>
  return 0;
    800016ec:	4501                	li	a0,0
}
    800016ee:	60e6                	ld	ra,88(sp)
    800016f0:	6446                	ld	s0,80(sp)
    800016f2:	64a6                	ld	s1,72(sp)
    800016f4:	6906                	ld	s2,64(sp)
    800016f6:	79e2                	ld	s3,56(sp)
    800016f8:	7a42                	ld	s4,48(sp)
    800016fa:	7aa2                	ld	s5,40(sp)
    800016fc:	7b02                	ld	s6,32(sp)
    800016fe:	6be2                	ld	s7,24(sp)
    80001700:	6c42                	ld	s8,16(sp)
    80001702:	6ca2                	ld	s9,8(sp)
    80001704:	6d02                	ld	s10,0(sp)
    80001706:	6125                	addi	sp,sp,96
    80001708:	8082                	ret
  return 0;
    8000170a:	4501                	li	a0,0
}
    8000170c:	8082                	ret

000000008000170e <copyinstr>:
  while (got_null == 0 && max > 0) {
    8000170e:	c769                	beqz	a4,800017d8 <copyinstr+0xca>
{
    80001710:	711d                	addi	sp,sp,-96
    80001712:	ec86                	sd	ra,88(sp)
    80001714:	e8a2                	sd	s0,80(sp)
    80001716:	e4a6                	sd	s1,72(sp)
    80001718:	e0ca                	sd	s2,64(sp)
    8000171a:	fc4e                	sd	s3,56(sp)
    8000171c:	f852                	sd	s4,48(sp)
    8000171e:	f456                	sd	s5,40(sp)
    80001720:	f05a                	sd	s6,32(sp)
    80001722:	ec5e                	sd	s7,24(sp)
    80001724:	e862                	sd	s8,16(sp)
    80001726:	e466                	sd	s9,8(sp)
    80001728:	1080                	addi	s0,sp,96
    8000172a:	8b2a                	mv	s6,a0
    8000172c:	8c2e                	mv	s8,a1
    8000172e:	89b2                	mv	s3,a2
    80001730:	84b6                	mv	s1,a3
    80001732:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80001734:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001736:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    80001738:	6a85                	lui	s5,0x1
    8000173a:	a881                	j	8000178a <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    8000173c:	86e6                	mv	a3,s9
    8000173e:	864a                	mv	a2,s2
    80001740:	85e2                	mv	a1,s8
    80001742:	855a                	mv	a0,s6
    80001744:	dedff0ef          	jal	80001530 <vmfault>
    80001748:	e921                	bnez	a0,80001798 <copyinstr+0x8a>
        return -1;
    8000174a:	557d                	li	a0,-1
    8000174c:	a801                	j	8000175c <copyinstr+0x4e>
        *dst = '\0';
    8000174e:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffd7ee8>
        got_null = 1;
    80001752:	4785                	li	a5,1
  if (got_null) {
    80001754:	0017c793          	xori	a5,a5,1
    80001758:	40f0053b          	negw	a0,a5
}
    8000175c:	60e6                	ld	ra,88(sp)
    8000175e:	6446                	ld	s0,80(sp)
    80001760:	64a6                	ld	s1,72(sp)
    80001762:	6906                	ld	s2,64(sp)
    80001764:	79e2                	ld	s3,56(sp)
    80001766:	7a42                	ld	s4,48(sp)
    80001768:	7aa2                	ld	s5,40(sp)
    8000176a:	7b02                	ld	s6,32(sp)
    8000176c:	6be2                	ld	s7,24(sp)
    8000176e:	6c42                	ld	s8,16(sp)
    80001770:	6ca2                	ld	s9,8(sp)
    80001772:	6125                	addi	sp,sp,96
    80001774:	8082                	ret
    80001776:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    8000177a:	974e                	add	a4,a4,s3
      --max;
    8000177c:	40b70a33          	sub	s4,a4,a1
    srcva = va0 + PGSIZE;
    80001780:	015904b3          	add	s1,s2,s5
  while (got_null == 0 && max > 0) {
    80001784:	04e58463          	beq	a1,a4,800017cc <copyinstr+0xbe>
{
    80001788:	89be                	mv	s3,a5
    va0 = PGROUNDDOWN(srcva);
    8000178a:	0174f933          	and	s2,s1,s7
    pa0 = walkaddr(pagetable, va0);
    8000178e:	85ca                	mv	a1,s2
    80001790:	855a                	mv	a0,s6
    80001792:	8b1ff0ef          	jal	80001042 <walkaddr>
    if (pa0 == 0) {
    80001796:	d15d                	beqz	a0,8000173c <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    80001798:	40990633          	sub	a2,s2,s1
    8000179c:	9656                	add	a2,a2,s5
    if (n > max)
    8000179e:	00ca7363          	bgeu	s4,a2,800017a4 <copyinstr+0x96>
    800017a2:	8652                	mv	a2,s4
    while (n > 0) {
    800017a4:	c615                	beqz	a2,800017d0 <copyinstr+0xc2>
    char *p = (char *)(pa0 + (srcva - va0));
    800017a6:	412484b3          	sub	s1,s1,s2
    800017aa:	94aa                	add	s1,s1,a0
    800017ac:	87ce                	mv	a5,s3
      if (*p == '\0') {
    800017ae:	413484b3          	sub	s1,s1,s3
    while (n > 0) {
    800017b2:	964e                	add	a2,a2,s3
    800017b4:	85be                	mv	a1,a5
      if (*p == '\0') {
    800017b6:	00f48733          	add	a4,s1,a5
    800017ba:	00074683          	lbu	a3,0(a4)
    800017be:	dac1                	beqz	a3,8000174e <copyinstr+0x40>
        *dst = *p;
    800017c0:	00d78023          	sb	a3,0(a5)
      dst++;
    800017c4:	0785                	addi	a5,a5,1
    while (n > 0) {
    800017c6:	fec797e3          	bne	a5,a2,800017b4 <copyinstr+0xa6>
    800017ca:	b775                	j	80001776 <copyinstr+0x68>
    800017cc:	4781                	li	a5,0
    800017ce:	b759                	j	80001754 <copyinstr+0x46>
    srcva = va0 + PGSIZE;
    800017d0:	6485                	lui	s1,0x1
    800017d2:	94ca                	add	s1,s1,s2
    800017d4:	87ce                	mv	a5,s3
    800017d6:	bf4d                	j	80001788 <copyinstr+0x7a>
  int got_null = 0;
    800017d8:	4781                	li	a5,0
  if (got_null) {
    800017da:	0017c793          	xori	a5,a5,1
    800017de:	40f0053b          	negw	a0,a5
}
    800017e2:	8082                	ret

00000000800017e4 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800017e4:	715d                	addi	sp,sp,-80
    800017e6:	e486                	sd	ra,72(sp)
    800017e8:	e0a2                	sd	s0,64(sp)
    800017ea:	fc26                	sd	s1,56(sp)
    800017ec:	f84a                	sd	s2,48(sp)
    800017ee:	f44e                	sd	s3,40(sp)
    800017f0:	f052                	sd	s4,32(sp)
    800017f2:	ec56                	sd	s5,24(sp)
    800017f4:	e85a                	sd	s6,16(sp)
    800017f6:	e45e                	sd	s7,8(sp)
    800017f8:	e062                	sd	s8,0(sp)
    800017fa:	0880                	addi	s0,sp,80
    800017fc:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    800017fe:	00012497          	auipc	s1,0x12
    80001802:	66a48493          	addi	s1,s1,1642 # 80013e68 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80001806:	8c26                	mv	s8,s1
    80001808:	684be7b7          	lui	a5,0x684be
    8000180c:	a1378793          	addi	a5,a5,-1517 # 684bda13 <_entry-0x17b425ed>
    80001810:	425ed937          	lui	s2,0x425ed
    80001814:	0906                	slli	s2,s2,0x1
    80001816:	12f90913          	addi	s2,s2,303 # 425ed12f <_entry-0x3da12ed1>
    8000181a:	1902                	slli	s2,s2,0x20
    8000181c:	993e                	add	s2,s2,a5
    8000181e:	040009b7          	lui	s3,0x4000
    80001822:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001824:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001826:	4b99                	li	s7,6
    80001828:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    8000182a:	00019a97          	auipc	s5,0x19
    8000182e:	23ea8a93          	addi	s5,s5,574 # 8001aa68 <tickslock>
    char *pa = kalloc();
    80001832:	b3eff0ef          	jal	80000b70 <kalloc>
    80001836:	862a                	mv	a2,a0
    if (pa == 0)
    80001838:	c121                	beqz	a0,80001878 <proc_mapstacks+0x94>
    uint64 va = KSTACK((int)(p - proc));
    8000183a:	418485b3          	sub	a1,s1,s8
    8000183e:	8591                	srai	a1,a1,0x4
    80001840:	032585b3          	mul	a1,a1,s2
    80001844:	05b6                	slli	a1,a1,0xd
    80001846:	6789                	lui	a5,0x2
    80001848:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000184a:	875e                	mv	a4,s7
    8000184c:	86da                	mv	a3,s6
    8000184e:	40b985b3          	sub	a1,s3,a1
    80001852:	8552                	mv	a0,s4
    80001854:	8dfff0ef          	jal	80001132 <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001858:	1b048493          	addi	s1,s1,432
    8000185c:	fd549be3          	bne	s1,s5,80001832 <proc_mapstacks+0x4e>
  }
}
    80001860:	60a6                	ld	ra,72(sp)
    80001862:	6406                	ld	s0,64(sp)
    80001864:	74e2                	ld	s1,56(sp)
    80001866:	7942                	ld	s2,48(sp)
    80001868:	79a2                	ld	s3,40(sp)
    8000186a:	7a02                	ld	s4,32(sp)
    8000186c:	6ae2                	ld	s5,24(sp)
    8000186e:	6b42                	ld	s6,16(sp)
    80001870:	6ba2                	ld	s7,8(sp)
    80001872:	6c02                	ld	s8,0(sp)
    80001874:	6161                	addi	sp,sp,80
    80001876:	8082                	ret
      panic("kalloc");
    80001878:	00007517          	auipc	a0,0x7
    8000187c:	8e050513          	addi	a0,a0,-1824 # 80008158 <etext+0x158>
    80001880:	fd7fe0ef          	jal	80000856 <panic>

0000000080001884 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001884:	7139                	addi	sp,sp,-64
    80001886:	fc06                	sd	ra,56(sp)
    80001888:	f822                	sd	s0,48(sp)
    8000188a:	f426                	sd	s1,40(sp)
    8000188c:	f04a                	sd	s2,32(sp)
    8000188e:	ec4e                	sd	s3,24(sp)
    80001890:	e852                	sd	s4,16(sp)
    80001892:	e456                	sd	s5,8(sp)
    80001894:	e05a                	sd	s6,0(sp)
    80001896:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    80001898:	00007597          	auipc	a1,0x7
    8000189c:	8c858593          	addi	a1,a1,-1848 # 80008160 <etext+0x160>
    800018a0:	00012517          	auipc	a0,0x12
    800018a4:	19850513          	addi	a0,a0,408 # 80013a38 <pid_lock>
    800018a8:	b22ff0ef          	jal	80000bca <initlock>
  initlock(&wait_lock, "wait_lock");
    800018ac:	00007597          	auipc	a1,0x7
    800018b0:	8bc58593          	addi	a1,a1,-1860 # 80008168 <etext+0x168>
    800018b4:	00012517          	auipc	a0,0x12
    800018b8:	19c50513          	addi	a0,a0,412 # 80013a50 <wait_lock>
    800018bc:	b0eff0ef          	jal	80000bca <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    800018c0:	00012497          	auipc	s1,0x12
    800018c4:	5a848493          	addi	s1,s1,1448 # 80013e68 <proc>
    initlock(&p->lock, "proc");
    800018c8:	00007b17          	auipc	s6,0x7
    800018cc:	8b0b0b13          	addi	s6,s6,-1872 # 80008178 <etext+0x178>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    800018d0:	8aa6                	mv	s5,s1
    800018d2:	684be7b7          	lui	a5,0x684be
    800018d6:	a1378793          	addi	a5,a5,-1517 # 684bda13 <_entry-0x17b425ed>
    800018da:	425ed937          	lui	s2,0x425ed
    800018de:	0906                	slli	s2,s2,0x1
    800018e0:	12f90913          	addi	s2,s2,303 # 425ed12f <_entry-0x3da12ed1>
    800018e4:	1902                	slli	s2,s2,0x20
    800018e6:	993e                	add	s2,s2,a5
    800018e8:	040009b7          	lui	s3,0x4000
    800018ec:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800018ee:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    800018f0:	00019a17          	auipc	s4,0x19
    800018f4:	178a0a13          	addi	s4,s4,376 # 8001aa68 <tickslock>
    initlock(&p->lock, "proc");
    800018f8:	85da                	mv	a1,s6
    800018fa:	8526                	mv	a0,s1
    800018fc:	aceff0ef          	jal	80000bca <initlock>
    p->state = UNUSED;
    80001900:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    80001904:	415487b3          	sub	a5,s1,s5
    80001908:	8791                	srai	a5,a5,0x4
    8000190a:	032787b3          	mul	a5,a5,s2
    8000190e:	07b6                	slli	a5,a5,0xd
    80001910:	6709                	lui	a4,0x2
    80001912:	9fb9                	addw	a5,a5,a4
    80001914:	40f987b3          	sub	a5,s3,a5
    80001918:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    8000191a:	1b048493          	addi	s1,s1,432
    8000191e:	fd449de3          	bne	s1,s4,800018f8 <procinit+0x74>
  }
}
    80001922:	70e2                	ld	ra,56(sp)
    80001924:	7442                	ld	s0,48(sp)
    80001926:	74a2                	ld	s1,40(sp)
    80001928:	7902                	ld	s2,32(sp)
    8000192a:	69e2                	ld	s3,24(sp)
    8000192c:	6a42                	ld	s4,16(sp)
    8000192e:	6aa2                	ld	s5,8(sp)
    80001930:	6b02                	ld	s6,0(sp)
    80001932:	6121                	addi	sp,sp,64
    80001934:	8082                	ret

0000000080001936 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001936:	1141                	addi	sp,sp,-16
    80001938:	e406                	sd	ra,8(sp)
    8000193a:	e022                	sd	s0,0(sp)
    8000193c:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    8000193e:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001940:	2501                	sext.w	a0,a0
    80001942:	60a2                	ld	ra,8(sp)
    80001944:	6402                	ld	s0,0(sp)
    80001946:	0141                	addi	sp,sp,16
    80001948:	8082                	ret

000000008000194a <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    8000194a:	1141                	addi	sp,sp,-16
    8000194c:	e406                	sd	ra,8(sp)
    8000194e:	e022                	sd	s0,0(sp)
    80001950:	0800                	addi	s0,sp,16
    80001952:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001954:	2781                	sext.w	a5,a5
    80001956:	079e                	slli	a5,a5,0x7
  return c;
}
    80001958:	00012517          	auipc	a0,0x12
    8000195c:	11050513          	addi	a0,a0,272 # 80013a68 <cpus>
    80001960:	953e                	add	a0,a0,a5
    80001962:	60a2                	ld	ra,8(sp)
    80001964:	6402                	ld	s0,0(sp)
    80001966:	0141                	addi	sp,sp,16
    80001968:	8082                	ret

000000008000196a <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    8000196a:	1101                	addi	sp,sp,-32
    8000196c:	ec06                	sd	ra,24(sp)
    8000196e:	e822                	sd	s0,16(sp)
    80001970:	e426                	sd	s1,8(sp)
    80001972:	1000                	addi	s0,sp,32
  push_off();
    80001974:	a9cff0ef          	jal	80000c10 <push_off>
    80001978:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    8000197a:	2781                	sext.w	a5,a5
    8000197c:	079e                	slli	a5,a5,0x7
    8000197e:	00012717          	auipc	a4,0x12
    80001982:	0ba70713          	addi	a4,a4,186 # 80013a38 <pid_lock>
    80001986:	97ba                	add	a5,a5,a4
    80001988:	7b9c                	ld	a5,48(a5)
    8000198a:	84be                	mv	s1,a5
  pop_off();
    8000198c:	afeff0ef          	jal	80000c8a <pop_off>
  return p;
}
    80001990:	8526                	mv	a0,s1
    80001992:	60e2                	ld	ra,24(sp)
    80001994:	6442                	ld	s0,16(sp)
    80001996:	64a2                	ld	s1,8(sp)
    80001998:	6105                	addi	sp,sp,32
    8000199a:	8082                	ret

000000008000199c <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    8000199c:	7179                	addi	sp,sp,-48
    8000199e:	f406                	sd	ra,40(sp)
    800019a0:	f022                	sd	s0,32(sp)
    800019a2:	ec26                	sd	s1,24(sp)
    800019a4:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    800019a6:	fc5ff0ef          	jal	8000196a <myproc>
    800019aa:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    800019ac:	b26ff0ef          	jal	80000cd2 <release>

  if (first) {
    800019b0:	0000a797          	auipc	a5,0xa
    800019b4:	f307a783          	lw	a5,-208(a5) # 8000b8e0 <first.1>
    800019b8:	cf85                	beqz	a5,800019f0 <forkret+0x54>
    first = 0;
    800019ba:	0000a797          	auipc	a5,0xa
    800019be:	f207a323          	sw	zero,-218(a5) # 8000b8e0 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    800019c2:	4505                	li	a0,1
    800019c4:	01c020ef          	jal	800039e0 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    800019c8:	00006797          	auipc	a5,0x6
    800019cc:	7b878793          	addi	a5,a5,1976 # 80008180 <etext+0x180>
    800019d0:	fcf43823          	sd	a5,-48(s0)
    800019d4:	fc043c23          	sd	zero,-40(s0)
    800019d8:	fd040593          	addi	a1,s0,-48
    800019dc:	853e                	mv	a0,a5
    800019de:	3a8030ef          	jal	80004d86 <kexec>
    800019e2:	6cbc                	ld	a5,88(s1)
    800019e4:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    800019e6:	6cbc                	ld	a5,88(s1)
    800019e8:	7bb8                	ld	a4,112(a5)
    800019ea:	57fd                	li	a5,-1
    800019ec:	02f70d63          	beq	a4,a5,80001a26 <forkret+0x8a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    800019f0:	533000ef          	jal	80002722 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800019f4:	68a8                	ld	a0,80(s1)
    800019f6:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    800019f8:	04000737          	lui	a4,0x4000
    800019fc:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800019fe:	0732                	slli	a4,a4,0xc
    80001a00:	00005797          	auipc	a5,0x5
    80001a04:	69c78793          	addi	a5,a5,1692 # 8000709c <userret>
    80001a08:	00005697          	auipc	a3,0x5
    80001a0c:	5f868693          	addi	a3,a3,1528 # 80007000 <_trampoline>
    80001a10:	8f95                	sub	a5,a5,a3
    80001a12:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001a14:	577d                	li	a4,-1
    80001a16:	177e                	slli	a4,a4,0x3f
    80001a18:	8d59                	or	a0,a0,a4
    80001a1a:	9782                	jalr	a5
}
    80001a1c:	70a2                	ld	ra,40(sp)
    80001a1e:	7402                	ld	s0,32(sp)
    80001a20:	64e2                	ld	s1,24(sp)
    80001a22:	6145                	addi	sp,sp,48
    80001a24:	8082                	ret
      panic("exec");
    80001a26:	00006517          	auipc	a0,0x6
    80001a2a:	76250513          	addi	a0,a0,1890 # 80008188 <etext+0x188>
    80001a2e:	e29fe0ef          	jal	80000856 <panic>

0000000080001a32 <allocpid>:
{
    80001a32:	1101                	addi	sp,sp,-32
    80001a34:	ec06                	sd	ra,24(sp)
    80001a36:	e822                	sd	s0,16(sp)
    80001a38:	e426                	sd	s1,8(sp)
    80001a3a:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001a3c:	00012517          	auipc	a0,0x12
    80001a40:	ffc50513          	addi	a0,a0,-4 # 80013a38 <pid_lock>
    80001a44:	a06ff0ef          	jal	80000c4a <acquire>
  pid = nextpid;
    80001a48:	0000a797          	auipc	a5,0xa
    80001a4c:	e9c78793          	addi	a5,a5,-356 # 8000b8e4 <nextpid>
    80001a50:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001a52:	0014871b          	addiw	a4,s1,1
    80001a56:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001a58:	00012517          	auipc	a0,0x12
    80001a5c:	fe050513          	addi	a0,a0,-32 # 80013a38 <pid_lock>
    80001a60:	a72ff0ef          	jal	80000cd2 <release>
}
    80001a64:	8526                	mv	a0,s1
    80001a66:	60e2                	ld	ra,24(sp)
    80001a68:	6442                	ld	s0,16(sp)
    80001a6a:	64a2                	ld	s1,8(sp)
    80001a6c:	6105                	addi	sp,sp,32
    80001a6e:	8082                	ret

0000000080001a70 <proc_pagetable>:
{
    80001a70:	1101                	addi	sp,sp,-32
    80001a72:	ec06                	sd	ra,24(sp)
    80001a74:	e822                	sd	s0,16(sp)
    80001a76:	e426                	sd	s1,8(sp)
    80001a78:	e04a                	sd	s2,0(sp)
    80001a7a:	1000                	addi	s0,sp,32
    80001a7c:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001a7e:	fa6ff0ef          	jal	80001224 <uvmcreate>
    80001a82:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001a84:	cd05                	beqz	a0,80001abc <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001a86:	4729                	li	a4,10
    80001a88:	00005697          	auipc	a3,0x5
    80001a8c:	57868693          	addi	a3,a3,1400 # 80007000 <_trampoline>
    80001a90:	6605                	lui	a2,0x1
    80001a92:	040005b7          	lui	a1,0x4000
    80001a96:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a98:	05b2                	slli	a1,a1,0xc
    80001a9a:	de2ff0ef          	jal	8000107c <mappages>
    80001a9e:	02054663          	bltz	a0,80001aca <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001aa2:	4719                	li	a4,6
    80001aa4:	05893683          	ld	a3,88(s2)
    80001aa8:	6605                	lui	a2,0x1
    80001aaa:	020005b7          	lui	a1,0x2000
    80001aae:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001ab0:	05b6                	slli	a1,a1,0xd
    80001ab2:	8526                	mv	a0,s1
    80001ab4:	dc8ff0ef          	jal	8000107c <mappages>
    80001ab8:	00054f63          	bltz	a0,80001ad6 <proc_pagetable+0x66>
}
    80001abc:	8526                	mv	a0,s1
    80001abe:	60e2                	ld	ra,24(sp)
    80001ac0:	6442                	ld	s0,16(sp)
    80001ac2:	64a2                	ld	s1,8(sp)
    80001ac4:	6902                	ld	s2,0(sp)
    80001ac6:	6105                	addi	sp,sp,32
    80001ac8:	8082                	ret
    uvmfree(pagetable, 0);
    80001aca:	4581                	li	a1,0
    80001acc:	8526                	mv	a0,s1
    80001ace:	951ff0ef          	jal	8000141e <uvmfree>
    return 0;
    80001ad2:	4481                	li	s1,0
    80001ad4:	b7e5                	j	80001abc <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001ad6:	4681                	li	a3,0
    80001ad8:	4605                	li	a2,1
    80001ada:	040005b7          	lui	a1,0x4000
    80001ade:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ae0:	05b2                	slli	a1,a1,0xc
    80001ae2:	8526                	mv	a0,s1
    80001ae4:	f66ff0ef          	jal	8000124a <uvmunmap>
    uvmfree(pagetable, 0);
    80001ae8:	4581                	li	a1,0
    80001aea:	8526                	mv	a0,s1
    80001aec:	933ff0ef          	jal	8000141e <uvmfree>
    return 0;
    80001af0:	4481                	li	s1,0
    80001af2:	b7e9                	j	80001abc <proc_pagetable+0x4c>

0000000080001af4 <proc_freepagetable>:
{
    80001af4:	1101                	addi	sp,sp,-32
    80001af6:	ec06                	sd	ra,24(sp)
    80001af8:	e822                	sd	s0,16(sp)
    80001afa:	e426                	sd	s1,8(sp)
    80001afc:	e04a                	sd	s2,0(sp)
    80001afe:	1000                	addi	s0,sp,32
    80001b00:	84aa                	mv	s1,a0
    80001b02:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b04:	4681                	li	a3,0
    80001b06:	4605                	li	a2,1
    80001b08:	040005b7          	lui	a1,0x4000
    80001b0c:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b0e:	05b2                	slli	a1,a1,0xc
    80001b10:	f3aff0ef          	jal	8000124a <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001b14:	4681                	li	a3,0
    80001b16:	4605                	li	a2,1
    80001b18:	020005b7          	lui	a1,0x2000
    80001b1c:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b1e:	05b6                	slli	a1,a1,0xd
    80001b20:	8526                	mv	a0,s1
    80001b22:	f28ff0ef          	jal	8000124a <uvmunmap>
  uvmfree(pagetable, sz);
    80001b26:	85ca                	mv	a1,s2
    80001b28:	8526                	mv	a0,s1
    80001b2a:	8f5ff0ef          	jal	8000141e <uvmfree>
}
    80001b2e:	60e2                	ld	ra,24(sp)
    80001b30:	6442                	ld	s0,16(sp)
    80001b32:	64a2                	ld	s1,8(sp)
    80001b34:	6902                	ld	s2,0(sp)
    80001b36:	6105                	addi	sp,sp,32
    80001b38:	8082                	ret

0000000080001b3a <freeproc>:
{
    80001b3a:	1101                	addi	sp,sp,-32
    80001b3c:	ec06                	sd	ra,24(sp)
    80001b3e:	e822                	sd	s0,16(sp)
    80001b40:	e426                	sd	s1,8(sp)
    80001b42:	1000                	addi	s0,sp,32
    80001b44:	84aa                	mv	s1,a0
  kshm_exit(p);
    80001b46:	3ad040ef          	jal	800066f2 <kshm_exit>
  if (p->trapframe)
    80001b4a:	6ca8                	ld	a0,88(s1)
    80001b4c:	c119                	beqz	a0,80001b52 <freeproc+0x18>
    kfree((void *)p->trapframe);
    80001b4e:	f3bfe0ef          	jal	80000a88 <kfree>
  p->trapframe = 0;
    80001b52:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001b56:	68a8                	ld	a0,80(s1)
    80001b58:	c501                	beqz	a0,80001b60 <freeproc+0x26>
    proc_freepagetable(p->pagetable, p->sz);
    80001b5a:	64ac                	ld	a1,72(s1)
    80001b5c:	f99ff0ef          	jal	80001af4 <proc_freepagetable>
  p->pagetable = 0;
    80001b60:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001b64:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001b68:	0204aa23          	sw	zero,52(s1)
  p->name[0] = 0;
    80001b6c:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001b70:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001b74:	0204a423          	sw	zero,40(s1)
  p->paused = 0;
    80001b78:	0204a623          	sw	zero,44(s1)
  p->xstate = 0;
    80001b7c:	0204a823          	sw	zero,48(s1)
  p->state = UNUSED;
    80001b80:	0004ac23          	sw	zero,24(s1)
}
    80001b84:	60e2                	ld	ra,24(sp)
    80001b86:	6442                	ld	s0,16(sp)
    80001b88:	64a2                	ld	s1,8(sp)
    80001b8a:	6105                	addi	sp,sp,32
    80001b8c:	8082                	ret

0000000080001b8e <allocproc>:
{
    80001b8e:	1101                	addi	sp,sp,-32
    80001b90:	ec06                	sd	ra,24(sp)
    80001b92:	e822                	sd	s0,16(sp)
    80001b94:	e426                	sd	s1,8(sp)
    80001b96:	e04a                	sd	s2,0(sp)
    80001b98:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001b9a:	00012497          	auipc	s1,0x12
    80001b9e:	2ce48493          	addi	s1,s1,718 # 80013e68 <proc>
    80001ba2:	00019917          	auipc	s2,0x19
    80001ba6:	ec690913          	addi	s2,s2,-314 # 8001aa68 <tickslock>
    acquire(&p->lock);
    80001baa:	8526                	mv	a0,s1
    80001bac:	89eff0ef          	jal	80000c4a <acquire>
    if (p->state == UNUSED) {
    80001bb0:	4c9c                	lw	a5,24(s1)
    80001bb2:	cb91                	beqz	a5,80001bc6 <allocproc+0x38>
      release(&p->lock);
    80001bb4:	8526                	mv	a0,s1
    80001bb6:	91cff0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001bba:	1b048493          	addi	s1,s1,432
    80001bbe:	ff2496e3          	bne	s1,s2,80001baa <allocproc+0x1c>
  return 0;
    80001bc2:	4481                	li	s1,0
    80001bc4:	a0b5                	j	80001c30 <allocproc+0xa2>
  p->pid = allocpid();
    80001bc6:	e6dff0ef          	jal	80001a32 <allocpid>
    80001bca:	d8c8                	sw	a0,52(s1)
  p->state = USED;
    80001bcc:	4785                	li	a5,1
    80001bce:	cc9c                	sw	a5,24(s1)
  p->paused = 0;
    80001bd0:	0204a623          	sw	zero,44(s1)
  p->uid = 0; // Default root identity
    80001bd4:	1a04a423          	sw	zero,424(s1)
    p->shm[i].shmid = -1;
    80001bd8:	57fd                	li	a5,-1
    80001bda:	16f4a423          	sw	a5,360(s1)
    p->shm[i].va = 0;
    80001bde:	1604b823          	sd	zero,368(s1)
    p->shm[i].shmid = -1;
    80001be2:	16f4ac23          	sw	a5,376(s1)
    p->shm[i].va = 0;
    80001be6:	1804b023          	sd	zero,384(s1)
    p->shm[i].shmid = -1;
    80001bea:	18f4a423          	sw	a5,392(s1)
    p->shm[i].va = 0;
    80001bee:	1804b823          	sd	zero,400(s1)
    p->shm[i].shmid = -1;
    80001bf2:	18f4ac23          	sw	a5,408(s1)
    p->shm[i].va = 0;
    80001bf6:	1a04b023          	sd	zero,416(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001bfa:	f77fe0ef          	jal	80000b70 <kalloc>
    80001bfe:	892a                	mv	s2,a0
    80001c00:	eca8                	sd	a0,88(s1)
    80001c02:	cd15                	beqz	a0,80001c3e <allocproc+0xb0>
  p->pagetable = proc_pagetable(p);
    80001c04:	8526                	mv	a0,s1
    80001c06:	e6bff0ef          	jal	80001a70 <proc_pagetable>
    80001c0a:	892a                	mv	s2,a0
    80001c0c:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001c0e:	c121                	beqz	a0,80001c4e <allocproc+0xc0>
  memset(&p->context, 0, sizeof(p->context));
    80001c10:	07000613          	li	a2,112
    80001c14:	4581                	li	a1,0
    80001c16:	06048513          	addi	a0,s1,96
    80001c1a:	8f0ff0ef          	jal	80000d0a <memset>
  p->context.ra = (uint64)forkret;
    80001c1e:	00000797          	auipc	a5,0x0
    80001c22:	d7e78793          	addi	a5,a5,-642 # 8000199c <forkret>
    80001c26:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001c28:	60bc                	ld	a5,64(s1)
    80001c2a:	6705                	lui	a4,0x1
    80001c2c:	97ba                	add	a5,a5,a4
    80001c2e:	f4bc                	sd	a5,104(s1)
}
    80001c30:	8526                	mv	a0,s1
    80001c32:	60e2                	ld	ra,24(sp)
    80001c34:	6442                	ld	s0,16(sp)
    80001c36:	64a2                	ld	s1,8(sp)
    80001c38:	6902                	ld	s2,0(sp)
    80001c3a:	6105                	addi	sp,sp,32
    80001c3c:	8082                	ret
    freeproc(p);
    80001c3e:	8526                	mv	a0,s1
    80001c40:	efbff0ef          	jal	80001b3a <freeproc>
    release(&p->lock);
    80001c44:	8526                	mv	a0,s1
    80001c46:	88cff0ef          	jal	80000cd2 <release>
    return 0;
    80001c4a:	84ca                	mv	s1,s2
    80001c4c:	b7d5                	j	80001c30 <allocproc+0xa2>
    freeproc(p);
    80001c4e:	8526                	mv	a0,s1
    80001c50:	eebff0ef          	jal	80001b3a <freeproc>
    release(&p->lock);
    80001c54:	8526                	mv	a0,s1
    80001c56:	87cff0ef          	jal	80000cd2 <release>
    return 0;
    80001c5a:	84ca                	mv	s1,s2
    80001c5c:	bfd1                	j	80001c30 <allocproc+0xa2>

0000000080001c5e <userinit>:
{
    80001c5e:	1101                	addi	sp,sp,-32
    80001c60:	ec06                	sd	ra,24(sp)
    80001c62:	e822                	sd	s0,16(sp)
    80001c64:	e426                	sd	s1,8(sp)
    80001c66:	1000                	addi	s0,sp,32
  p = allocproc();
    80001c68:	f27ff0ef          	jal	80001b8e <allocproc>
    80001c6c:	84aa                	mv	s1,a0
  initproc = p;
    80001c6e:	0000a797          	auipc	a5,0xa
    80001c72:	cca7b123          	sd	a0,-830(a5) # 8000b930 <initproc>
  p->cwd = namei("/");
    80001c76:	00006517          	auipc	a0,0x6
    80001c7a:	51a50513          	addi	a0,a0,1306 # 80008190 <etext+0x190>
    80001c7e:	2c0020ef          	jal	80003f3e <namei>
    80001c82:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001c86:	478d                	li	a5,3
    80001c88:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001c8a:	8526                	mv	a0,s1
    80001c8c:	846ff0ef          	jal	80000cd2 <release>
}
    80001c90:	60e2                	ld	ra,24(sp)
    80001c92:	6442                	ld	s0,16(sp)
    80001c94:	64a2                	ld	s1,8(sp)
    80001c96:	6105                	addi	sp,sp,32
    80001c98:	8082                	ret

0000000080001c9a <growproc>:
{
    80001c9a:	1101                	addi	sp,sp,-32
    80001c9c:	ec06                	sd	ra,24(sp)
    80001c9e:	e822                	sd	s0,16(sp)
    80001ca0:	e426                	sd	s1,8(sp)
    80001ca2:	e04a                	sd	s2,0(sp)
    80001ca4:	1000                	addi	s0,sp,32
    80001ca6:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001ca8:	cc3ff0ef          	jal	8000196a <myproc>
    80001cac:	892a                	mv	s2,a0
  sz = p->sz;
    80001cae:	652c                	ld	a1,72(a0)
  if (n > 0) {
    80001cb0:	02905963          	blez	s1,80001ce2 <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001cb4:	00b48633          	add	a2,s1,a1
    80001cb8:	020007b7          	lui	a5,0x2000
    80001cbc:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001cbe:	07b6                	slli	a5,a5,0xd
    80001cc0:	02c7ea63          	bltu	a5,a2,80001cf4 <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001cc4:	4691                	li	a3,4
    80001cc6:	6928                	ld	a0,80(a0)
    80001cc8:	e50ff0ef          	jal	80001318 <uvmalloc>
    80001ccc:	85aa                	mv	a1,a0
    80001cce:	c50d                	beqz	a0,80001cf8 <growproc+0x5e>
  p->sz = sz;
    80001cd0:	04b93423          	sd	a1,72(s2)
  return 0;
    80001cd4:	4501                	li	a0,0
}
    80001cd6:	60e2                	ld	ra,24(sp)
    80001cd8:	6442                	ld	s0,16(sp)
    80001cda:	64a2                	ld	s1,8(sp)
    80001cdc:	6902                	ld	s2,0(sp)
    80001cde:	6105                	addi	sp,sp,32
    80001ce0:	8082                	ret
  } else if (n < 0) {
    80001ce2:	fe04d7e3          	bgez	s1,80001cd0 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001ce6:	00b48633          	add	a2,s1,a1
    80001cea:	6928                	ld	a0,80(a0)
    80001cec:	de8ff0ef          	jal	800012d4 <uvmdealloc>
    80001cf0:	85aa                	mv	a1,a0
    80001cf2:	bff9                	j	80001cd0 <growproc+0x36>
      return -1;
    80001cf4:	557d                	li	a0,-1
    80001cf6:	b7c5                	j	80001cd6 <growproc+0x3c>
      return -1;
    80001cf8:	557d                	li	a0,-1
    80001cfa:	bff1                	j	80001cd6 <growproc+0x3c>

0000000080001cfc <kfork>:
{
    80001cfc:	7139                	addi	sp,sp,-64
    80001cfe:	fc06                	sd	ra,56(sp)
    80001d00:	f822                	sd	s0,48(sp)
    80001d02:	f426                	sd	s1,40(sp)
    80001d04:	e456                	sd	s5,8(sp)
    80001d06:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001d08:	c63ff0ef          	jal	8000196a <myproc>
    80001d0c:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001d0e:	e81ff0ef          	jal	80001b8e <allocproc>
    80001d12:	0e050e63          	beqz	a0,80001e0e <kfork+0x112>
    80001d16:	ec4e                	sd	s3,24(sp)
    80001d18:	89aa                	mv	s3,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001d1a:	048ab603          	ld	a2,72(s5)
    80001d1e:	692c                	ld	a1,80(a0)
    80001d20:	050ab503          	ld	a0,80(s5)
    80001d24:	f2cff0ef          	jal	80001450 <uvmcopy>
    80001d28:	04054863          	bltz	a0,80001d78 <kfork+0x7c>
    80001d2c:	f04a                	sd	s2,32(sp)
    80001d2e:	e852                	sd	s4,16(sp)
  np->sz = p->sz;
    80001d30:	048ab783          	ld	a5,72(s5)
    80001d34:	04f9b423          	sd	a5,72(s3)
  *(np->trapframe) = *(p->trapframe);
    80001d38:	058ab683          	ld	a3,88(s5)
    80001d3c:	87b6                	mv	a5,a3
    80001d3e:	0589b703          	ld	a4,88(s3)
    80001d42:	12068693          	addi	a3,a3,288
    80001d46:	6388                	ld	a0,0(a5)
    80001d48:	678c                	ld	a1,8(a5)
    80001d4a:	6b90                	ld	a2,16(a5)
    80001d4c:	e308                	sd	a0,0(a4)
    80001d4e:	e70c                	sd	a1,8(a4)
    80001d50:	eb10                	sd	a2,16(a4)
    80001d52:	6f90                	ld	a2,24(a5)
    80001d54:	ef10                	sd	a2,24(a4)
    80001d56:	02078793          	addi	a5,a5,32
    80001d5a:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001d5e:	fed794e3          	bne	a5,a3,80001d46 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001d62:	0589b783          	ld	a5,88(s3)
    80001d66:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001d6a:	0d0a8493          	addi	s1,s5,208
    80001d6e:	0d098913          	addi	s2,s3,208
    80001d72:	150a8a13          	addi	s4,s5,336
    80001d76:	a831                	j	80001d92 <kfork+0x96>
    freeproc(np);
    80001d78:	854e                	mv	a0,s3
    80001d7a:	dc1ff0ef          	jal	80001b3a <freeproc>
    release(&np->lock);
    80001d7e:	854e                	mv	a0,s3
    80001d80:	f53fe0ef          	jal	80000cd2 <release>
    return -1;
    80001d84:	54fd                	li	s1,-1
    80001d86:	69e2                	ld	s3,24(sp)
    80001d88:	a8a5                	j	80001e00 <kfork+0x104>
  for (i = 0; i < NOFILE; i++)
    80001d8a:	04a1                	addi	s1,s1,8
    80001d8c:	0921                	addi	s2,s2,8
    80001d8e:	01448963          	beq	s1,s4,80001da0 <kfork+0xa4>
    if (p->ofile[i])
    80001d92:	6088                	ld	a0,0(s1)
    80001d94:	d97d                	beqz	a0,80001d8a <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001d96:	7fa020ef          	jal	80004590 <filedup>
    80001d9a:	00a93023          	sd	a0,0(s2)
    80001d9e:	b7f5                	j	80001d8a <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001da0:	150ab503          	ld	a0,336(s5)
    80001da4:	053010ef          	jal	800035f6 <idup>
    80001da8:	14a9b823          	sd	a0,336(s3)
  np->uid = p->uid; // Child inherits parent's UID across fork()
    80001dac:	1a8aa783          	lw	a5,424(s5)
    80001db0:	1af9a423          	sw	a5,424(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001db4:	4641                	li	a2,16
    80001db6:	158a8593          	addi	a1,s5,344
    80001dba:	15898513          	addi	a0,s3,344
    80001dbe:	8a0ff0ef          	jal	80000e5e <safestrcpy>
  pid = np->pid;
    80001dc2:	0349a483          	lw	s1,52(s3)
  release(&np->lock);
    80001dc6:	854e                	mv	a0,s3
    80001dc8:	f0bfe0ef          	jal	80000cd2 <release>
  acquire(&wait_lock);
    80001dcc:	00012517          	auipc	a0,0x12
    80001dd0:	c8450513          	addi	a0,a0,-892 # 80013a50 <wait_lock>
    80001dd4:	e77fe0ef          	jal	80000c4a <acquire>
  np->parent = p;
    80001dd8:	0359bc23          	sd	s5,56(s3)
  release(&wait_lock);
    80001ddc:	00012517          	auipc	a0,0x12
    80001de0:	c7450513          	addi	a0,a0,-908 # 80013a50 <wait_lock>
    80001de4:	eeffe0ef          	jal	80000cd2 <release>
  acquire(&np->lock);
    80001de8:	854e                	mv	a0,s3
    80001dea:	e61fe0ef          	jal	80000c4a <acquire>
  np->state = RUNNABLE;
    80001dee:	478d                	li	a5,3
    80001df0:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    80001df4:	854e                	mv	a0,s3
    80001df6:	eddfe0ef          	jal	80000cd2 <release>
  return pid;
    80001dfa:	7902                	ld	s2,32(sp)
    80001dfc:	69e2                	ld	s3,24(sp)
    80001dfe:	6a42                	ld	s4,16(sp)
}
    80001e00:	8526                	mv	a0,s1
    80001e02:	70e2                	ld	ra,56(sp)
    80001e04:	7442                	ld	s0,48(sp)
    80001e06:	74a2                	ld	s1,40(sp)
    80001e08:	6aa2                	ld	s5,8(sp)
    80001e0a:	6121                	addi	sp,sp,64
    80001e0c:	8082                	ret
    return -1;
    80001e0e:	54fd                	li	s1,-1
    80001e10:	bfc5                	j	80001e00 <kfork+0x104>

0000000080001e12 <scheduler>:
{
    80001e12:	711d                	addi	sp,sp,-96
    80001e14:	ec86                	sd	ra,88(sp)
    80001e16:	e8a2                	sd	s0,80(sp)
    80001e18:	e4a6                	sd	s1,72(sp)
    80001e1a:	e0ca                	sd	s2,64(sp)
    80001e1c:	fc4e                	sd	s3,56(sp)
    80001e1e:	f852                	sd	s4,48(sp)
    80001e20:	f456                	sd	s5,40(sp)
    80001e22:	f05a                	sd	s6,32(sp)
    80001e24:	ec5e                	sd	s7,24(sp)
    80001e26:	e862                	sd	s8,16(sp)
    80001e28:	e466                	sd	s9,8(sp)
    80001e2a:	1080                	addi	s0,sp,96
    80001e2c:	8792                	mv	a5,tp
  int id = r_tp();
    80001e2e:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001e30:	00779a93          	slli	s5,a5,0x7
    80001e34:	00012717          	auipc	a4,0x12
    80001e38:	c0470713          	addi	a4,a4,-1020 # 80013a38 <pid_lock>
    80001e3c:	9756                	add	a4,a4,s5
    80001e3e:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001e42:	00012717          	auipc	a4,0x12
    80001e46:	c2e70713          	addi	a4,a4,-978 # 80013a70 <cpus+0x8>
    80001e4a:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001e4c:	4c11                	li	s8,4
        c->proc = p;
    80001e4e:	00012b17          	auipc	s6,0x12
    80001e52:	beab0b13          	addi	s6,s6,-1046 # 80013a38 <pid_lock>
    80001e56:	079e                	slli	a5,a5,0x7
    80001e58:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001e5c:	4b85                	li	s7,1
    80001e5e:	a0a9                	j	80001ea8 <scheduler+0x96>
      release(&p->lock);
    80001e60:	8526                	mv	a0,s1
    80001e62:	e71fe0ef          	jal	80000cd2 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001e66:	1b048493          	addi	s1,s1,432
    80001e6a:	03248b63          	beq	s1,s2,80001ea0 <scheduler+0x8e>
      acquire(&p->lock);
    80001e6e:	8526                	mv	a0,s1
    80001e70:	ddbfe0ef          	jal	80000c4a <acquire>
      if (p->state == RUNNABLE) {
    80001e74:	4c9c                	lw	a5,24(s1)
    80001e76:	ff3795e3          	bne	a5,s3,80001e60 <scheduler+0x4e>
        p->state = RUNNING;
    80001e7a:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001e7e:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001e82:	06048593          	addi	a1,s1,96
    80001e86:	8556                	mv	a0,s5
    80001e88:	7f0000ef          	jal	80002678 <swtch>
    80001e8c:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001e8e:	2781                	sext.w	a5,a5
    80001e90:	079e                	slli	a5,a5,0x7
    80001e92:	97da                	add	a5,a5,s6
    80001e94:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    80001e98:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001e9c:	8cde                	mv	s9,s7
    80001e9e:	b7c9                	j	80001e60 <scheduler+0x4e>
    if (found == 0) {
    80001ea0:	000c9463          	bnez	s9,80001ea8 <scheduler+0x96>
      asm volatile("wfi");
    80001ea4:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001ea8:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001eac:	10017073          	csrci	sstatus,2
    int found = 0;
    80001eb0:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001eb2:	00012497          	auipc	s1,0x12
    80001eb6:	fb648493          	addi	s1,s1,-74 # 80013e68 <proc>
      if (p->state == RUNNABLE) {
    80001eba:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001ebc:	00019917          	auipc	s2,0x19
    80001ec0:	bac90913          	addi	s2,s2,-1108 # 8001aa68 <tickslock>
    80001ec4:	b76d                	j	80001e6e <scheduler+0x5c>

0000000080001ec6 <sched>:
{
    80001ec6:	7179                	addi	sp,sp,-48
    80001ec8:	f406                	sd	ra,40(sp)
    80001eca:	f022                	sd	s0,32(sp)
    80001ecc:	ec26                	sd	s1,24(sp)
    80001ece:	e84a                	sd	s2,16(sp)
    80001ed0:	e44e                	sd	s3,8(sp)
    80001ed2:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001ed4:	a97ff0ef          	jal	8000196a <myproc>
    80001ed8:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001eda:	d0bfe0ef          	jal	80000be4 <holding>
    80001ede:	c935                	beqz	a0,80001f52 <sched+0x8c>
  asm volatile("mv %0, tp" : "=r"(x));
    80001ee0:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001ee2:	2781                	sext.w	a5,a5
    80001ee4:	079e                	slli	a5,a5,0x7
    80001ee6:	00012717          	auipc	a4,0x12
    80001eea:	b5270713          	addi	a4,a4,-1198 # 80013a38 <pid_lock>
    80001eee:	97ba                	add	a5,a5,a4
    80001ef0:	0a87a703          	lw	a4,168(a5)
    80001ef4:	4785                	li	a5,1
    80001ef6:	06f71463          	bne	a4,a5,80001f5e <sched+0x98>
  if (p->state == RUNNING)
    80001efa:	4c98                	lw	a4,24(s1)
    80001efc:	4791                	li	a5,4
    80001efe:	06f70663          	beq	a4,a5,80001f6a <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001f02:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001f06:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001f08:	e7bd                	bnez	a5,80001f76 <sched+0xb0>
  asm volatile("mv %0, tp" : "=r"(x));
    80001f0a:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001f0c:	00012917          	auipc	s2,0x12
    80001f10:	b2c90913          	addi	s2,s2,-1236 # 80013a38 <pid_lock>
    80001f14:	2781                	sext.w	a5,a5
    80001f16:	079e                	slli	a5,a5,0x7
    80001f18:	97ca                	add	a5,a5,s2
    80001f1a:	0ac7a983          	lw	s3,172(a5)
    80001f1e:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001f20:	2781                	sext.w	a5,a5
    80001f22:	079e                	slli	a5,a5,0x7
    80001f24:	07a1                	addi	a5,a5,8
    80001f26:	00012597          	auipc	a1,0x12
    80001f2a:	b4258593          	addi	a1,a1,-1214 # 80013a68 <cpus>
    80001f2e:	95be                	add	a1,a1,a5
    80001f30:	06048513          	addi	a0,s1,96
    80001f34:	744000ef          	jal	80002678 <swtch>
    80001f38:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001f3a:	2781                	sext.w	a5,a5
    80001f3c:	079e                	slli	a5,a5,0x7
    80001f3e:	993e                	add	s2,s2,a5
    80001f40:	0b392623          	sw	s3,172(s2)
}
    80001f44:	70a2                	ld	ra,40(sp)
    80001f46:	7402                	ld	s0,32(sp)
    80001f48:	64e2                	ld	s1,24(sp)
    80001f4a:	6942                	ld	s2,16(sp)
    80001f4c:	69a2                	ld	s3,8(sp)
    80001f4e:	6145                	addi	sp,sp,48
    80001f50:	8082                	ret
    panic("sched p->lock");
    80001f52:	00006517          	auipc	a0,0x6
    80001f56:	24650513          	addi	a0,a0,582 # 80008198 <etext+0x198>
    80001f5a:	8fdfe0ef          	jal	80000856 <panic>
    panic("sched locks");
    80001f5e:	00006517          	auipc	a0,0x6
    80001f62:	24a50513          	addi	a0,a0,586 # 800081a8 <etext+0x1a8>
    80001f66:	8f1fe0ef          	jal	80000856 <panic>
    panic("sched RUNNING");
    80001f6a:	00006517          	auipc	a0,0x6
    80001f6e:	24e50513          	addi	a0,a0,590 # 800081b8 <etext+0x1b8>
    80001f72:	8e5fe0ef          	jal	80000856 <panic>
    panic("sched interruptible");
    80001f76:	00006517          	auipc	a0,0x6
    80001f7a:	25250513          	addi	a0,a0,594 # 800081c8 <etext+0x1c8>
    80001f7e:	8d9fe0ef          	jal	80000856 <panic>

0000000080001f82 <yield>:
{
    80001f82:	1101                	addi	sp,sp,-32
    80001f84:	ec06                	sd	ra,24(sp)
    80001f86:	e822                	sd	s0,16(sp)
    80001f88:	e426                	sd	s1,8(sp)
    80001f8a:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f8c:	9dfff0ef          	jal	8000196a <myproc>
    80001f90:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001f92:	cb9fe0ef          	jal	80000c4a <acquire>
  p->state = RUNNABLE;
    80001f96:	478d                	li	a5,3
    80001f98:	cc9c                	sw	a5,24(s1)
  sched();
    80001f9a:	f2dff0ef          	jal	80001ec6 <sched>
  release(&p->lock);
    80001f9e:	8526                	mv	a0,s1
    80001fa0:	d33fe0ef          	jal	80000cd2 <release>
}
    80001fa4:	60e2                	ld	ra,24(sp)
    80001fa6:	6442                	ld	s0,16(sp)
    80001fa8:	64a2                	ld	s1,8(sp)
    80001faa:	6105                	addi	sp,sp,32
    80001fac:	8082                	ret

0000000080001fae <pause_yield>:
{
    80001fae:	1101                	addi	sp,sp,-32
    80001fb0:	ec06                	sd	ra,24(sp)
    80001fb2:	e822                	sd	s0,16(sp)
    80001fb4:	e426                	sd	s1,8(sp)
    80001fb6:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001fb8:	9b3ff0ef          	jal	8000196a <myproc>
    80001fbc:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001fbe:	c8dfe0ef          	jal	80000c4a <acquire>
  if (p->paused)
    80001fc2:	54d8                	lw	a4,44(s1)
    p->state = RUNNABLE;
    80001fc4:	478d                	li	a5,3
  if (p->paused)
    80001fc6:	c311                	beqz	a4,80001fca <pause_yield+0x1c>
    p->state = PAUSED;
    80001fc8:	4799                	li	a5,6
    80001fca:	cc9c                	sw	a5,24(s1)
  sched();
    80001fcc:	efbff0ef          	jal	80001ec6 <sched>
  release(&p->lock);
    80001fd0:	8526                	mv	a0,s1
    80001fd2:	d01fe0ef          	jal	80000cd2 <release>
}
    80001fd6:	60e2                	ld	ra,24(sp)
    80001fd8:	6442                	ld	s0,16(sp)
    80001fda:	64a2                	ld	s1,8(sp)
    80001fdc:	6105                	addi	sp,sp,32
    80001fde:	8082                	ret

0000000080001fe0 <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    80001fe0:	1101                	addi	sp,sp,-32
    80001fe2:	ec06                	sd	ra,24(sp)
    80001fe4:	e822                	sd	s0,16(sp)
    80001fe6:	e426                	sd	s1,8(sp)
    80001fe8:	e04a                	sd	s2,0(sp)
    80001fea:	1000                	addi	s0,sp,32
    80001fec:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001fee:	97dff0ef          	jal	8000196a <myproc>
    80001ff2:	892a                	mv	s2,a0

  acquire(&p->lock);
    80001ff4:	c57fe0ef          	jal	80000c4a <acquire>
  if (chan == 0)
    80001ff8:	cc81                	beqz	s1,80002010 <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    80001ffa:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    80001ffe:	854a                	mv	a0,s2
    80002000:	cd3fe0ef          	jal	80000cd2 <release>
}
    80002004:	60e2                	ld	ra,24(sp)
    80002006:	6442                	ld	s0,16(sp)
    80002008:	64a2                	ld	s1,8(sp)
    8000200a:	6902                	ld	s2,0(sp)
    8000200c:	6105                	addi	sp,sp,32
    8000200e:	8082                	ret
    panic("sleep_prepare: zero chan");
    80002010:	00006517          	auipc	a0,0x6
    80002014:	1d050513          	addi	a0,a0,464 # 800081e0 <etext+0x1e0>
    80002018:	83ffe0ef          	jal	80000856 <panic>

000000008000201c <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    8000201c:	1101                	addi	sp,sp,-32
    8000201e:	ec06                	sd	ra,24(sp)
    80002020:	e822                	sd	s0,16(sp)
    80002022:	e426                	sd	s1,8(sp)
    80002024:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002026:	945ff0ef          	jal	8000196a <myproc>
    8000202a:	84aa                	mv	s1,a0

  acquire(&p->lock);
    8000202c:	c1ffe0ef          	jal	80000c4a <acquire>
  if (p->chan != 0) {
    80002030:	709c                	ld	a5,32(s1)
    80002032:	c789                	beqz	a5,8000203c <sleep+0x20>
    p->state = SLEEPING;
    80002034:	4789                	li	a5,2
    80002036:	cc9c                	sw	a5,24(s1)
    sched();
    80002038:	e8fff0ef          	jal	80001ec6 <sched>
  }
  release(&p->lock);
    8000203c:	8526                	mv	a0,s1
    8000203e:	c95fe0ef          	jal	80000cd2 <release>
}
    80002042:	60e2                	ld	ra,24(sp)
    80002044:	6442                	ld	s0,16(sp)
    80002046:	64a2                	ld	s1,8(sp)
    80002048:	6105                	addi	sp,sp,32
    8000204a:	8082                	ret

000000008000204c <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    8000204c:	7139                	addi	sp,sp,-64
    8000204e:	fc06                	sd	ra,56(sp)
    80002050:	f822                	sd	s0,48(sp)
    80002052:	f426                	sd	s1,40(sp)
    80002054:	f04a                	sd	s2,32(sp)
    80002056:	ec4e                	sd	s3,24(sp)
    80002058:	e852                	sd	s4,16(sp)
    8000205a:	e456                	sd	s5,8(sp)
    8000205c:	0080                	addi	s0,sp,64
    8000205e:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002060:	00012497          	auipc	s1,0x12
    80002064:	e0848493          	addi	s1,s1,-504 # 80013e68 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    80002068:	4a09                	li	s4,2
        p->state = RUNNABLE;
    8000206a:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    8000206c:	00019997          	auipc	s3,0x19
    80002070:	9fc98993          	addi	s3,s3,-1540 # 8001aa68 <tickslock>
    80002074:	a801                	j	80002084 <wakeup+0x38>
      }
    }
    release(&p->lock);
    80002076:	8526                	mv	a0,s1
    80002078:	c5bfe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000207c:	1b048493          	addi	s1,s1,432
    80002080:	03348063          	beq	s1,s3,800020a0 <wakeup+0x54>
    acquire(&p->lock);
    80002084:	8526                	mv	a0,s1
    80002086:	bc5fe0ef          	jal	80000c4a <acquire>
    if (p->chan == chan) {
    8000208a:	709c                	ld	a5,32(s1)
    8000208c:	ff2795e3          	bne	a5,s2,80002076 <wakeup+0x2a>
      p->chan = 0;
    80002090:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    80002094:	4c9c                	lw	a5,24(s1)
    80002096:	ff4790e3          	bne	a5,s4,80002076 <wakeup+0x2a>
        p->state = RUNNABLE;
    8000209a:	0154ac23          	sw	s5,24(s1)
    8000209e:	bfe1                	j	80002076 <wakeup+0x2a>
  }
}
    800020a0:	70e2                	ld	ra,56(sp)
    800020a2:	7442                	ld	s0,48(sp)
    800020a4:	74a2                	ld	s1,40(sp)
    800020a6:	7902                	ld	s2,32(sp)
    800020a8:	69e2                	ld	s3,24(sp)
    800020aa:	6a42                	ld	s4,16(sp)
    800020ac:	6aa2                	ld	s5,8(sp)
    800020ae:	6121                	addi	sp,sp,64
    800020b0:	8082                	ret

00000000800020b2 <reparent>:
{
    800020b2:	7179                	addi	sp,sp,-48
    800020b4:	f406                	sd	ra,40(sp)
    800020b6:	f022                	sd	s0,32(sp)
    800020b8:	ec26                	sd	s1,24(sp)
    800020ba:	e84a                	sd	s2,16(sp)
    800020bc:	e44e                	sd	s3,8(sp)
    800020be:	e052                	sd	s4,0(sp)
    800020c0:	1800                	addi	s0,sp,48
    800020c2:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800020c4:	00012497          	auipc	s1,0x12
    800020c8:	da448493          	addi	s1,s1,-604 # 80013e68 <proc>
      pp->parent = initproc;
    800020cc:	0000aa17          	auipc	s4,0xa
    800020d0:	864a0a13          	addi	s4,s4,-1948 # 8000b930 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800020d4:	00019997          	auipc	s3,0x19
    800020d8:	99498993          	addi	s3,s3,-1644 # 8001aa68 <tickslock>
    800020dc:	a029                	j	800020e6 <reparent+0x34>
    800020de:	1b048493          	addi	s1,s1,432
    800020e2:	01348b63          	beq	s1,s3,800020f8 <reparent+0x46>
    if (pp->parent == p) {
    800020e6:	7c9c                	ld	a5,56(s1)
    800020e8:	ff279be3          	bne	a5,s2,800020de <reparent+0x2c>
      pp->parent = initproc;
    800020ec:	000a3503          	ld	a0,0(s4)
    800020f0:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800020f2:	f5bff0ef          	jal	8000204c <wakeup>
    800020f6:	b7e5                	j	800020de <reparent+0x2c>
}
    800020f8:	70a2                	ld	ra,40(sp)
    800020fa:	7402                	ld	s0,32(sp)
    800020fc:	64e2                	ld	s1,24(sp)
    800020fe:	6942                	ld	s2,16(sp)
    80002100:	69a2                	ld	s3,8(sp)
    80002102:	6a02                	ld	s4,0(sp)
    80002104:	6145                	addi	sp,sp,48
    80002106:	8082                	ret

0000000080002108 <kexit>:
{
    80002108:	7179                	addi	sp,sp,-48
    8000210a:	f406                	sd	ra,40(sp)
    8000210c:	f022                	sd	s0,32(sp)
    8000210e:	ec26                	sd	s1,24(sp)
    80002110:	e84a                	sd	s2,16(sp)
    80002112:	e44e                	sd	s3,8(sp)
    80002114:	e052                	sd	s4,0(sp)
    80002116:	1800                	addi	s0,sp,48
    80002118:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    8000211a:	851ff0ef          	jal	8000196a <myproc>
    8000211e:	89aa                	mv	s3,a0
  if (p == initproc)
    80002120:	0000a797          	auipc	a5,0xa
    80002124:	8107b783          	ld	a5,-2032(a5) # 8000b930 <initproc>
    80002128:	0d050493          	addi	s1,a0,208
    8000212c:	15050913          	addi	s2,a0,336
    80002130:	00a79b63          	bne	a5,a0,80002146 <kexit+0x3e>
    panic("init exiting");
    80002134:	00006517          	auipc	a0,0x6
    80002138:	0cc50513          	addi	a0,a0,204 # 80008200 <etext+0x200>
    8000213c:	f1afe0ef          	jal	80000856 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    80002140:	04a1                	addi	s1,s1,8
    80002142:	01248963          	beq	s1,s2,80002154 <kexit+0x4c>
    if (p->ofile[fd]) {
    80002146:	6088                	ld	a0,0(s1)
    80002148:	dd65                	beqz	a0,80002140 <kexit+0x38>
      fileclose(f);
    8000214a:	48c020ef          	jal	800045d6 <fileclose>
      p->ofile[fd] = 0;
    8000214e:	0004b023          	sd	zero,0(s1)
    80002152:	b7fd                	j	80002140 <kexit+0x38>
  kshm_exit(p);
    80002154:	854e                	mv	a0,s3
    80002156:	59c040ef          	jal	800066f2 <kshm_exit>
  begin_op();
    8000215a:	7c3010ef          	jal	8000411c <begin_op>
  iput(p->cwd);
    8000215e:	1509b503          	ld	a0,336(s3)
    80002162:	6c4010ef          	jal	80003826 <iput>
  end_op();
    80002166:	042020ef          	jal	800041a8 <end_op>
  p->cwd = 0;
    8000216a:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    8000216e:	00012517          	auipc	a0,0x12
    80002172:	8e250513          	addi	a0,a0,-1822 # 80013a50 <wait_lock>
    80002176:	ad5fe0ef          	jal	80000c4a <acquire>
  reparent(p);
    8000217a:	854e                	mv	a0,s3
    8000217c:	f37ff0ef          	jal	800020b2 <reparent>
  wakeup(p->parent);
    80002180:	0389b503          	ld	a0,56(s3)
    80002184:	ec9ff0ef          	jal	8000204c <wakeup>
  acquire(&p->lock);
    80002188:	854e                	mv	a0,s3
    8000218a:	ac1fe0ef          	jal	80000c4a <acquire>
  p->xstate = status;
    8000218e:	0349a823          	sw	s4,48(s3)
  p->state = ZOMBIE;
    80002192:	4795                	li	a5,5
    80002194:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80002198:	00012517          	auipc	a0,0x12
    8000219c:	8b850513          	addi	a0,a0,-1864 # 80013a50 <wait_lock>
    800021a0:	b33fe0ef          	jal	80000cd2 <release>
  sched();
    800021a4:	d23ff0ef          	jal	80001ec6 <sched>
  panic("zombie exit");
    800021a8:	00006517          	auipc	a0,0x6
    800021ac:	06850513          	addi	a0,a0,104 # 80008210 <etext+0x210>
    800021b0:	ea6fe0ef          	jal	80000856 <panic>

00000000800021b4 <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    800021b4:	c535                	beqz	a0,80002220 <kkill+0x6c>
{
    800021b6:	7179                	addi	sp,sp,-48
    800021b8:	f406                	sd	ra,40(sp)
    800021ba:	f022                	sd	s0,32(sp)
    800021bc:	ec26                	sd	s1,24(sp)
    800021be:	e84a                	sd	s2,16(sp)
    800021c0:	e44e                	sd	s3,8(sp)
    800021c2:	1800                	addi	s0,sp,48
    800021c4:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    800021c6:	00012497          	auipc	s1,0x12
    800021ca:	ca248493          	addi	s1,s1,-862 # 80013e68 <proc>
    800021ce:	00019997          	auipc	s3,0x19
    800021d2:	89a98993          	addi	s3,s3,-1894 # 8001aa68 <tickslock>
    acquire(&p->lock);
    800021d6:	8526                	mv	a0,s1
    800021d8:	a73fe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    800021dc:	58dc                	lw	a5,52(s1)
    800021de:	01278b63          	beq	a5,s2,800021f4 <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800021e2:	8526                	mv	a0,s1
    800021e4:	aeffe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800021e8:	1b048493          	addi	s1,s1,432
    800021ec:	ff3495e3          	bne	s1,s3,800021d6 <kkill+0x22>
  }
  return -1;
    800021f0:	557d                	li	a0,-1
    800021f2:	a005                	j	80002212 <kkill+0x5e>
      p->killed = 1;
    800021f4:	4785                	li	a5,1
    800021f6:	d49c                	sw	a5,40(s1)
      p->paused = 0;
    800021f8:	0204a623          	sw	zero,44(s1)
      if (p->state == SLEEPING || p->state == PAUSED) {
    800021fc:	4c9c                	lw	a5,24(s1)
    800021fe:	9bed                	andi	a5,a5,-5
    80002200:	4709                	li	a4,2
    80002202:	00e79463          	bne	a5,a4,8000220a <kkill+0x56>
        p->state = RUNNABLE;
    80002206:	478d                	li	a5,3
    80002208:	cc9c                	sw	a5,24(s1)
      release(&p->lock);
    8000220a:	8526                	mv	a0,s1
    8000220c:	ac7fe0ef          	jal	80000cd2 <release>
      return 0;
    80002210:	4501                	li	a0,0
}
    80002212:	70a2                	ld	ra,40(sp)
    80002214:	7402                	ld	s0,32(sp)
    80002216:	64e2                	ld	s1,24(sp)
    80002218:	6942                	ld	s2,16(sp)
    8000221a:	69a2                	ld	s3,8(sp)
    8000221c:	6145                	addi	sp,sp,48
    8000221e:	8082                	ret
    return -1;
    80002220:	557d                	li	a0,-1
}
    80002222:	8082                	ret

0000000080002224 <setkilled>:

void
setkilled(struct proc *p)
{
    80002224:	1101                	addi	sp,sp,-32
    80002226:	ec06                	sd	ra,24(sp)
    80002228:	e822                	sd	s0,16(sp)
    8000222a:	e426                	sd	s1,8(sp)
    8000222c:	1000                	addi	s0,sp,32
    8000222e:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002230:	a1bfe0ef          	jal	80000c4a <acquire>
  p->killed = 1;
    80002234:	4785                	li	a5,1
    80002236:	d49c                	sw	a5,40(s1)
  p->paused = 0;
    80002238:	0204a623          	sw	zero,44(s1)
  if (p->state == PAUSED)
    8000223c:	4c98                	lw	a4,24(s1)
    8000223e:	4799                	li	a5,6
    80002240:	00f70a63          	beq	a4,a5,80002254 <setkilled+0x30>
    p->state = RUNNABLE;
  release(&p->lock);
    80002244:	8526                	mv	a0,s1
    80002246:	a8dfe0ef          	jal	80000cd2 <release>
}
    8000224a:	60e2                	ld	ra,24(sp)
    8000224c:	6442                	ld	s0,16(sp)
    8000224e:	64a2                	ld	s1,8(sp)
    80002250:	6105                	addi	sp,sp,32
    80002252:	8082                	ret
    p->state = RUNNABLE;
    80002254:	478d                	li	a5,3
    80002256:	cc9c                	sw	a5,24(s1)
    80002258:	b7f5                	j	80002244 <setkilled+0x20>

000000008000225a <killed>:

int
killed(struct proc *p)
{
    8000225a:	1101                	addi	sp,sp,-32
    8000225c:	ec06                	sd	ra,24(sp)
    8000225e:	e822                	sd	s0,16(sp)
    80002260:	e426                	sd	s1,8(sp)
    80002262:	e04a                	sd	s2,0(sp)
    80002264:	1000                	addi	s0,sp,32
    80002266:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    80002268:	9e3fe0ef          	jal	80000c4a <acquire>
  k = p->killed;
    8000226c:	549c                	lw	a5,40(s1)
    8000226e:	893e                	mv	s2,a5
  release(&p->lock);
    80002270:	8526                	mv	a0,s1
    80002272:	a61fe0ef          	jal	80000cd2 <release>
  return k;
}
    80002276:	854a                	mv	a0,s2
    80002278:	60e2                	ld	ra,24(sp)
    8000227a:	6442                	ld	s0,16(sp)
    8000227c:	64a2                	ld	s1,8(sp)
    8000227e:	6902                	ld	s2,0(sp)
    80002280:	6105                	addi	sp,sp,32
    80002282:	8082                	ret

0000000080002284 <kwait>:
{
    80002284:	715d                	addi	sp,sp,-80
    80002286:	e486                	sd	ra,72(sp)
    80002288:	e0a2                	sd	s0,64(sp)
    8000228a:	fc26                	sd	s1,56(sp)
    8000228c:	f84a                	sd	s2,48(sp)
    8000228e:	f44e                	sd	s3,40(sp)
    80002290:	f052                	sd	s4,32(sp)
    80002292:	ec56                	sd	s5,24(sp)
    80002294:	e85a                	sd	s6,16(sp)
    80002296:	e45e                	sd	s7,8(sp)
    80002298:	0880                	addi	s0,sp,80
    8000229a:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    8000229c:	eceff0ef          	jal	8000196a <myproc>
    800022a0:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800022a2:	00011517          	auipc	a0,0x11
    800022a6:	7ae50513          	addi	a0,a0,1966 # 80013a50 <wait_lock>
    800022aa:	9a1fe0ef          	jal	80000c4a <acquire>
        if (pp->state == ZOMBIE) {
    800022ae:	4a15                	li	s4,5
        havekids = 1;
    800022b0:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800022b2:	00018997          	auipc	s3,0x18
    800022b6:	7b698993          	addi	s3,s3,1974 # 8001aa68 <tickslock>
    release(&wait_lock);
    800022ba:	00011b17          	auipc	s6,0x11
    800022be:	796b0b13          	addi	s6,s6,1942 # 80013a50 <wait_lock>
    800022c2:	a845                	j	80002372 <kwait+0xee>
          pid = pp->pid;
    800022c4:	0344a983          	lw	s3,52(s1)
          if (addr != 0 &&
    800022c8:	000b8e63          	beqz	s7,800022e4 <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    800022cc:	4711                	li	a4,4
    800022ce:	03048693          	addi	a3,s1,48
    800022d2:	865e                	mv	a2,s7
    800022d4:	04893583          	ld	a1,72(s2)
    800022d8:	05093503          	ld	a0,80(s2)
    800022dc:	ad0ff0ef          	jal	800015ac <copyout>
          if (addr != 0 &&
    800022e0:	02054c63          	bltz	a0,80002318 <kwait+0x94>
          pp->parent = 0;
    800022e4:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    800022e8:	8526                	mv	a0,s1
    800022ea:	851ff0ef          	jal	80001b3a <freeproc>
          release(&pp->lock);
    800022ee:	8526                	mv	a0,s1
    800022f0:	9e3fe0ef          	jal	80000cd2 <release>
          release(&wait_lock);
    800022f4:	00011517          	auipc	a0,0x11
    800022f8:	75c50513          	addi	a0,a0,1884 # 80013a50 <wait_lock>
    800022fc:	9d7fe0ef          	jal	80000cd2 <release>
}
    80002300:	854e                	mv	a0,s3
    80002302:	60a6                	ld	ra,72(sp)
    80002304:	6406                	ld	s0,64(sp)
    80002306:	74e2                	ld	s1,56(sp)
    80002308:	7942                	ld	s2,48(sp)
    8000230a:	79a2                	ld	s3,40(sp)
    8000230c:	7a02                	ld	s4,32(sp)
    8000230e:	6ae2                	ld	s5,24(sp)
    80002310:	6b42                	ld	s6,16(sp)
    80002312:	6ba2                	ld	s7,8(sp)
    80002314:	6161                	addi	sp,sp,80
    80002316:	8082                	ret
            release(&pp->lock);
    80002318:	8526                	mv	a0,s1
    8000231a:	9b9fe0ef          	jal	80000cd2 <release>
            release(&wait_lock);
    8000231e:	00011517          	auipc	a0,0x11
    80002322:	73250513          	addi	a0,a0,1842 # 80013a50 <wait_lock>
    80002326:	9adfe0ef          	jal	80000cd2 <release>
            return -1;
    8000232a:	59fd                	li	s3,-1
    8000232c:	bfd1                	j	80002300 <kwait+0x7c>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000232e:	1b048493          	addi	s1,s1,432
    80002332:	03348063          	beq	s1,s3,80002352 <kwait+0xce>
      if (pp->parent == p) {
    80002336:	7c9c                	ld	a5,56(s1)
    80002338:	ff279be3          	bne	a5,s2,8000232e <kwait+0xaa>
        acquire(&pp->lock);
    8000233c:	8526                	mv	a0,s1
    8000233e:	90dfe0ef          	jal	80000c4a <acquire>
        if (pp->state == ZOMBIE) {
    80002342:	4c9c                	lw	a5,24(s1)
    80002344:	f94780e3          	beq	a5,s4,800022c4 <kwait+0x40>
        release(&pp->lock);
    80002348:	8526                	mv	a0,s1
    8000234a:	989fe0ef          	jal	80000cd2 <release>
        havekids = 1;
    8000234e:	8756                	mv	a4,s5
    80002350:	bff9                	j	8000232e <kwait+0xaa>
    if (!havekids || killed(p)) {
    80002352:	c715                	beqz	a4,8000237e <kwait+0xfa>
    80002354:	854a                	mv	a0,s2
    80002356:	f05ff0ef          	jal	8000225a <killed>
    8000235a:	e115                	bnez	a0,8000237e <kwait+0xfa>
    sleep_prepare(p); //DOC: wait-sleep
    8000235c:	854a                	mv	a0,s2
    8000235e:	c83ff0ef          	jal	80001fe0 <sleep_prepare>
    release(&wait_lock);
    80002362:	855a                	mv	a0,s6
    80002364:	96ffe0ef          	jal	80000cd2 <release>
    sleep();
    80002368:	cb5ff0ef          	jal	8000201c <sleep>
    acquire(&wait_lock);
    8000236c:	855a                	mv	a0,s6
    8000236e:	8ddfe0ef          	jal	80000c4a <acquire>
    havekids = 0;
    80002372:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002374:	00012497          	auipc	s1,0x12
    80002378:	af448493          	addi	s1,s1,-1292 # 80013e68 <proc>
    8000237c:	bf6d                	j	80002336 <kwait+0xb2>
      release(&wait_lock);
    8000237e:	00011517          	auipc	a0,0x11
    80002382:	6d250513          	addi	a0,a0,1746 # 80013a50 <wait_lock>
    80002386:	94dfe0ef          	jal	80000cd2 <release>
      return -1;
    8000238a:	59fd                	li	s3,-1
    8000238c:	bf95                	j	80002300 <kwait+0x7c>

000000008000238e <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    8000238e:	7179                	addi	sp,sp,-48
    80002390:	f406                	sd	ra,40(sp)
    80002392:	f022                	sd	s0,32(sp)
    80002394:	ec26                	sd	s1,24(sp)
    80002396:	e84a                	sd	s2,16(sp)
    80002398:	e44e                	sd	s3,8(sp)
    8000239a:	e052                	sd	s4,0(sp)
    8000239c:	1800                	addi	s0,sp,48
    8000239e:	84aa                	mv	s1,a0
    800023a0:	8a2e                	mv	s4,a1
    800023a2:	89b2                	mv	s3,a2
    800023a4:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800023a6:	dc4ff0ef          	jal	8000196a <myproc>
  if (user_dst) {
    800023aa:	c085                	beqz	s1,800023ca <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    800023ac:	874a                	mv	a4,s2
    800023ae:	86ce                	mv	a3,s3
    800023b0:	8652                	mv	a2,s4
    800023b2:	652c                	ld	a1,72(a0)
    800023b4:	6928                	ld	a0,80(a0)
    800023b6:	9f6ff0ef          	jal	800015ac <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800023ba:	70a2                	ld	ra,40(sp)
    800023bc:	7402                	ld	s0,32(sp)
    800023be:	64e2                	ld	s1,24(sp)
    800023c0:	6942                	ld	s2,16(sp)
    800023c2:	69a2                	ld	s3,8(sp)
    800023c4:	6a02                	ld	s4,0(sp)
    800023c6:	6145                	addi	sp,sp,48
    800023c8:	8082                	ret
    memmove((char *)dst, src, len);
    800023ca:	0009061b          	sext.w	a2,s2
    800023ce:	85ce                	mv	a1,s3
    800023d0:	8552                	mv	a0,s4
    800023d2:	999fe0ef          	jal	80000d6a <memmove>
    return 0;
    800023d6:	8526                	mv	a0,s1
    800023d8:	b7cd                	j	800023ba <either_copyout+0x2c>

00000000800023da <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800023da:	7179                	addi	sp,sp,-48
    800023dc:	f406                	sd	ra,40(sp)
    800023de:	f022                	sd	s0,32(sp)
    800023e0:	ec26                	sd	s1,24(sp)
    800023e2:	e84a                	sd	s2,16(sp)
    800023e4:	e44e                	sd	s3,8(sp)
    800023e6:	e052                	sd	s4,0(sp)
    800023e8:	1800                	addi	s0,sp,48
    800023ea:	8a2a                	mv	s4,a0
    800023ec:	84ae                	mv	s1,a1
    800023ee:	89b2                	mv	s3,a2
    800023f0:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800023f2:	d78ff0ef          	jal	8000196a <myproc>
  if (user_src) {
    800023f6:	c085                	beqz	s1,80002416 <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    800023f8:	874a                	mv	a4,s2
    800023fa:	86ce                	mv	a3,s3
    800023fc:	8652                	mv	a2,s4
    800023fe:	652c                	ld	a1,72(a0)
    80002400:	6928                	ld	a0,80(a0)
    80002402:	a70ff0ef          	jal	80001672 <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    80002406:	70a2                	ld	ra,40(sp)
    80002408:	7402                	ld	s0,32(sp)
    8000240a:	64e2                	ld	s1,24(sp)
    8000240c:	6942                	ld	s2,16(sp)
    8000240e:	69a2                	ld	s3,8(sp)
    80002410:	6a02                	ld	s4,0(sp)
    80002412:	6145                	addi	sp,sp,48
    80002414:	8082                	ret
    memmove(dst, (char *)src, len);
    80002416:	0009061b          	sext.w	a2,s2
    8000241a:	85ce                	mv	a1,s3
    8000241c:	8552                	mv	a0,s4
    8000241e:	94dfe0ef          	jal	80000d6a <memmove>
    return 0;
    80002422:	8526                	mv	a0,s1
    80002424:	b7cd                	j	80002406 <either_copyin+0x2c>

0000000080002426 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002426:	715d                	addi	sp,sp,-80
    80002428:	e486                	sd	ra,72(sp)
    8000242a:	e0a2                	sd	s0,64(sp)
    8000242c:	fc26                	sd	s1,56(sp)
    8000242e:	f84a                	sd	s2,48(sp)
    80002430:	f44e                	sd	s3,40(sp)
    80002432:	f052                	sd	s4,32(sp)
    80002434:	ec56                	sd	s5,24(sp)
    80002436:	e85a                	sd	s6,16(sp)
    80002438:	e45e                	sd	s7,8(sp)
    8000243a:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    8000243c:	00006517          	auipc	a0,0x6
    80002440:	c3c50513          	addi	a0,a0,-964 # 80008078 <etext+0x78>
    80002444:	8e8fe0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002448:	00012497          	auipc	s1,0x12
    8000244c:	b7848493          	addi	s1,s1,-1160 # 80013fc0 <proc+0x158>
    80002450:	00018917          	auipc	s2,0x18
    80002454:	77090913          	addi	s2,s2,1904 # 8001abc0 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002458:	4b19                	li	s6,6
      state = states[p->state];
    else
      state = "???";
    8000245a:	00006997          	auipc	s3,0x6
    8000245e:	dc698993          	addi	s3,s3,-570 # 80008220 <etext+0x220>
    printk("%d %s %s", p->pid, state, p->name);
    80002462:	00006a97          	auipc	s5,0x6
    80002466:	dc6a8a93          	addi	s5,s5,-570 # 80008228 <etext+0x228>
    printk("\n");
    8000246a:	00006a17          	auipc	s4,0x6
    8000246e:	c0ea0a13          	addi	s4,s4,-1010 # 80008078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002472:	00006b97          	auipc	s7,0x6
    80002476:	2feb8b93          	addi	s7,s7,766 # 80008770 <states.0>
    8000247a:	a829                	j	80002494 <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    8000247c:	edc6a583          	lw	a1,-292(a3)
    80002480:	8556                	mv	a0,s5
    80002482:	8aafe0ef          	jal	8000052c <printk>
    printk("\n");
    80002486:	8552                	mv	a0,s4
    80002488:	8a4fe0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000248c:	1b048493          	addi	s1,s1,432
    80002490:	03248263          	beq	s1,s2,800024b4 <procdump+0x8e>
    if (p->state == UNUSED)
    80002494:	86a6                	mv	a3,s1
    80002496:	ec04a783          	lw	a5,-320(s1)
    8000249a:	dbed                	beqz	a5,8000248c <procdump+0x66>
      state = "???";
    8000249c:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000249e:	fcfb6fe3          	bltu	s6,a5,8000247c <procdump+0x56>
    800024a2:	02079713          	slli	a4,a5,0x20
    800024a6:	01d75793          	srli	a5,a4,0x1d
    800024aa:	97de                	add	a5,a5,s7
    800024ac:	6390                	ld	a2,0(a5)
    800024ae:	f679                	bnez	a2,8000247c <procdump+0x56>
      state = "???";
    800024b0:	864e                	mv	a2,s3
    800024b2:	b7e9                	j	8000247c <procdump+0x56>
  }
}
    800024b4:	60a6                	ld	ra,72(sp)
    800024b6:	6406                	ld	s0,64(sp)
    800024b8:	74e2                	ld	s1,56(sp)
    800024ba:	7942                	ld	s2,48(sp)
    800024bc:	79a2                	ld	s3,40(sp)
    800024be:	7a02                	ld	s4,32(sp)
    800024c0:	6ae2                	ld	s5,24(sp)
    800024c2:	6b42                	ld	s6,16(sp)
    800024c4:	6ba2                	ld	s7,8(sp)
    800024c6:	6161                	addi	sp,sp,80
    800024c8:	8082                	ret

00000000800024ca <kpause_proc>:

/* MODULE 1: Process Pause/Resume */
int
kpause_proc(int pid)
{
    800024ca:	7139                	addi	sp,sp,-64
    800024cc:	fc06                	sd	ra,56(sp)
    800024ce:	f822                	sd	s0,48(sp)
    800024d0:	ec4e                	sd	s3,24(sp)
    800024d2:	0080                	addi	s0,sp,64
  struct proc *p;

  if (pid <= 1)
    800024d4:	4785                	li	a5,1
    800024d6:	12a7d463          	bge	a5,a0,800025fe <kpause_proc+0x134>
    800024da:	f426                	sd	s1,40(sp)
    800024dc:	f04a                	sd	s2,32(sp)
    800024de:	892a                	mv	s2,a0
    return -1; // Cannot pause initproc (PID 1) or invalid PID

  for (p = proc; p < &proc[NPROC]; p++) {
    800024e0:	00012497          	auipc	s1,0x12
    800024e4:	98848493          	addi	s1,s1,-1656 # 80013e68 <proc>
    800024e8:	00018997          	auipc	s3,0x18
    800024ec:	58098993          	addi	s3,s3,1408 # 8001aa68 <tickslock>
    acquire(&p->lock);
    800024f0:	8526                	mv	a0,s1
    800024f2:	f58fe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    800024f6:	58dc                	lw	a5,52(s1)
    800024f8:	01278d63          	beq	a5,s2,80002512 <kpause_proc+0x48>
          release(&p->lock);
          yield();
        }
      }
    }
    release(&p->lock);
    800024fc:	8526                	mv	a0,s1
    800024fe:	fd4fe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002502:	1b048493          	addi	s1,s1,432
    80002506:	ff3495e3          	bne	s1,s3,800024f0 <kpause_proc+0x26>
  }
  return -1;
    8000250a:	59fd                	li	s3,-1
    8000250c:	74a2                	ld	s1,40(sp)
    8000250e:	7902                	ld	s2,32(sp)
    80002510:	a86d                	j	800025ca <kpause_proc+0x100>
      if (p->state != RUNNABLE && p->state != RUNNING && p->state != SLEEPING) {
    80002512:	4c9c                	lw	a5,24(s1)
    80002514:	37f9                	addiw	a5,a5,-2
    80002516:	4709                	li	a4,2
    80002518:	06f76063          	bltu	a4,a5,80002578 <kpause_proc+0xae>
      if (p->paused || p->state == PAUSED) {
    8000251c:	02c4a983          	lw	s3,44(s1)
    80002520:	06099363          	bnez	s3,80002586 <kpause_proc+0xbc>
      p->paused = 1;
    80002524:	4785                	li	a5,1
    80002526:	d4dc                	sw	a5,44(s1)
      if (p == myproc()) {
    80002528:	c42ff0ef          	jal	8000196a <myproc>
    8000252c:	06950463          	beq	a0,s1,80002594 <kpause_proc+0xca>
      } else if (p->state == RUNNABLE) {
    80002530:	4c98                	lw	a4,24(s1)
    80002532:	478d                	li	a5,3
    80002534:	06f70a63          	beq	a4,a5,800025a8 <kpause_proc+0xde>
    80002538:	e852                	sd	s4,16(sp)
    8000253a:	e456                	sd	s5,8(sp)
    8000253c:	e05a                	sd	s6,0(sp)
        release(&p->lock);
    8000253e:	8526                	mv	a0,s1
    80002540:	f92fe0ef          	jal	80000cd2 <release>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    80002544:	4a15                	li	s4,5
          if (p->state == PAUSED) {
    80002546:	4a99                	li	s5,6
          if (p->state == RUNNABLE) {
    80002548:	4b0d                	li	s6,3
          acquire(&p->lock);
    8000254a:	8526                	mv	a0,s1
    8000254c:	efefe0ef          	jal	80000c4a <acquire>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    80002550:	58dc                	lw	a5,52(s1)
    80002552:	07279363          	bne	a5,s2,800025b8 <kpause_proc+0xee>
    80002556:	4c9c                	lw	a5,24(s1)
    80002558:	07478063          	beq	a5,s4,800025b8 <kpause_proc+0xee>
    8000255c:	0284a983          	lw	s3,40(s1)
    80002560:	04099c63          	bnez	s3,800025b8 <kpause_proc+0xee>
          if (p->state == PAUSED) {
    80002564:	07578963          	beq	a5,s5,800025d6 <kpause_proc+0x10c>
          if (p->state == RUNNABLE) {
    80002568:	09678063          	beq	a5,s6,800025e8 <kpause_proc+0x11e>
          release(&p->lock);
    8000256c:	8526                	mv	a0,s1
    8000256e:	f64fe0ef          	jal	80000cd2 <release>
          yield();
    80002572:	a11ff0ef          	jal	80001f82 <yield>
          acquire(&p->lock);
    80002576:	bfd1                	j	8000254a <kpause_proc+0x80>
        release(&p->lock);
    80002578:	8526                	mv	a0,s1
    8000257a:	f58fe0ef          	jal	80000cd2 <release>
        return -1; // Cannot pause if not in an active state (e.g. ZOMBIE or UNUSED)
    8000257e:	59fd                	li	s3,-1
    80002580:	74a2                	ld	s1,40(sp)
    80002582:	7902                	ld	s2,32(sp)
    80002584:	a099                	j	800025ca <kpause_proc+0x100>
        release(&p->lock);
    80002586:	8526                	mv	a0,s1
    80002588:	f4afe0ef          	jal	80000cd2 <release>
        return -1; // Process is already paused or pause requested
    8000258c:	59fd                	li	s3,-1
    8000258e:	74a2                	ld	s1,40(sp)
    80002590:	7902                	ld	s2,32(sp)
    80002592:	a825                	j	800025ca <kpause_proc+0x100>
        p->state = PAUSED;
    80002594:	4799                	li	a5,6
    80002596:	cc9c                	sw	a5,24(s1)
        sched();
    80002598:	92fff0ef          	jal	80001ec6 <sched>
        release(&p->lock);
    8000259c:	8526                	mv	a0,s1
    8000259e:	f34fe0ef          	jal	80000cd2 <release>
        return 0;
    800025a2:	74a2                	ld	s1,40(sp)
    800025a4:	7902                	ld	s2,32(sp)
    800025a6:	a015                	j	800025ca <kpause_proc+0x100>
        p->state = PAUSED;
    800025a8:	4799                	li	a5,6
    800025aa:	cc9c                	sw	a5,24(s1)
        release(&p->lock);
    800025ac:	8526                	mv	a0,s1
    800025ae:	f24fe0ef          	jal	80000cd2 <release>
        return 0;
    800025b2:	74a2                	ld	s1,40(sp)
    800025b4:	7902                	ld	s2,32(sp)
    800025b6:	a811                	j	800025ca <kpause_proc+0x100>
            release(&p->lock);
    800025b8:	8526                	mv	a0,s1
    800025ba:	f18fe0ef          	jal	80000cd2 <release>
            return -1;
    800025be:	59fd                	li	s3,-1
    800025c0:	74a2                	ld	s1,40(sp)
    800025c2:	7902                	ld	s2,32(sp)
    800025c4:	6a42                	ld	s4,16(sp)
    800025c6:	6aa2                	ld	s5,8(sp)
    800025c8:	6b02                	ld	s6,0(sp)
}
    800025ca:	854e                	mv	a0,s3
    800025cc:	70e2                	ld	ra,56(sp)
    800025ce:	7442                	ld	s0,48(sp)
    800025d0:	69e2                	ld	s3,24(sp)
    800025d2:	6121                	addi	sp,sp,64
    800025d4:	8082                	ret
            release(&p->lock);
    800025d6:	8526                	mv	a0,s1
    800025d8:	efafe0ef          	jal	80000cd2 <release>
            return 0;
    800025dc:	74a2                	ld	s1,40(sp)
    800025de:	7902                	ld	s2,32(sp)
    800025e0:	6a42                	ld	s4,16(sp)
    800025e2:	6aa2                	ld	s5,8(sp)
    800025e4:	6b02                	ld	s6,0(sp)
    800025e6:	b7d5                	j	800025ca <kpause_proc+0x100>
            p->state = PAUSED;
    800025e8:	4799                	li	a5,6
    800025ea:	cc9c                	sw	a5,24(s1)
            release(&p->lock);
    800025ec:	8526                	mv	a0,s1
    800025ee:	ee4fe0ef          	jal	80000cd2 <release>
            return 0;
    800025f2:	74a2                	ld	s1,40(sp)
    800025f4:	7902                	ld	s2,32(sp)
    800025f6:	6a42                	ld	s4,16(sp)
    800025f8:	6aa2                	ld	s5,8(sp)
    800025fa:	6b02                	ld	s6,0(sp)
    800025fc:	b7f9                	j	800025ca <kpause_proc+0x100>
    return -1; // Cannot pause initproc (PID 1) or invalid PID
    800025fe:	59fd                	li	s3,-1
    80002600:	b7e9                	j	800025ca <kpause_proc+0x100>

0000000080002602 <kresume_proc>:
int
kresume_proc(int pid)
{
  struct proc *p;

  if (pid <= 0)
    80002602:	06a05963          	blez	a0,80002674 <kresume_proc+0x72>
{
    80002606:	7179                	addi	sp,sp,-48
    80002608:	f406                	sd	ra,40(sp)
    8000260a:	f022                	sd	s0,32(sp)
    8000260c:	ec26                	sd	s1,24(sp)
    8000260e:	e84a                	sd	s2,16(sp)
    80002610:	e44e                	sd	s3,8(sp)
    80002612:	1800                	addi	s0,sp,48
    80002614:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002616:	00012497          	auipc	s1,0x12
    8000261a:	85248493          	addi	s1,s1,-1966 # 80013e68 <proc>
    8000261e:	00018997          	auipc	s3,0x18
    80002622:	44a98993          	addi	s3,s3,1098 # 8001aa68 <tickslock>
    acquire(&p->lock);
    80002626:	8526                	mv	a0,s1
    80002628:	e22fe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    8000262c:	58dc                	lw	a5,52(s1)
    8000262e:	01278b63          	beq	a5,s2,80002644 <kresume_proc+0x42>
      p->paused = 0;
      p->state = RUNNABLE;
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002632:	8526                	mv	a0,s1
    80002634:	e9efe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002638:	1b048493          	addi	s1,s1,432
    8000263c:	ff3495e3          	bne	s1,s3,80002626 <kresume_proc+0x24>
  }
  return -1;
    80002640:	557d                	li	a0,-1
    80002642:	a829                	j	8000265c <kresume_proc+0x5a>
      if (p->state != PAUSED) {
    80002644:	4c98                	lw	a4,24(s1)
    80002646:	4799                	li	a5,6
    80002648:	02f71163          	bne	a4,a5,8000266a <kresume_proc+0x68>
      p->paused = 0;
    8000264c:	0204a623          	sw	zero,44(s1)
      p->state = RUNNABLE;
    80002650:	478d                	li	a5,3
    80002652:	cc9c                	sw	a5,24(s1)
      release(&p->lock);
    80002654:	8526                	mv	a0,s1
    80002656:	e7cfe0ef          	jal	80000cd2 <release>
      return 0;
    8000265a:	4501                	li	a0,0
}
    8000265c:	70a2                	ld	ra,40(sp)
    8000265e:	7402                	ld	s0,32(sp)
    80002660:	64e2                	ld	s1,24(sp)
    80002662:	6942                	ld	s2,16(sp)
    80002664:	69a2                	ld	s3,8(sp)
    80002666:	6145                	addi	sp,sp,48
    80002668:	8082                	ret
        release(&p->lock);
    8000266a:	8526                	mv	a0,s1
    8000266c:	e66fe0ef          	jal	80000cd2 <release>
        return -1; // Process is not in PAUSED state
    80002670:	557d                	li	a0,-1
    80002672:	b7ed                	j	8000265c <kresume_proc+0x5a>
    return -1;
    80002674:	557d                	li	a0,-1
}
    80002676:	8082                	ret

0000000080002678 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002678:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    8000267c:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    80002680:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80002682:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80002684:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002688:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    8000268c:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    80002690:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80002694:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80002698:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    8000269c:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800026a0:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800026a4:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800026a8:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800026ac:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800026b0:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800026b4:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800026b6:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800026b8:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800026bc:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800026c0:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800026c4:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800026c8:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800026cc:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800026d0:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800026d4:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800026d8:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800026dc:	0685bd83          	ld	s11,104(a1)
        
        ret
    800026e0:	8082                	ret

00000000800026e2 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800026e2:	1141                	addi	sp,sp,-16
    800026e4:	e406                	sd	ra,8(sp)
    800026e6:	e022                	sd	s0,0(sp)
    800026e8:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800026ea:	00006597          	auipc	a1,0x6
    800026ee:	b8658593          	addi	a1,a1,-1146 # 80008270 <etext+0x270>
    800026f2:	00018517          	auipc	a0,0x18
    800026f6:	37650513          	addi	a0,a0,886 # 8001aa68 <tickslock>
    800026fa:	cd0fe0ef          	jal	80000bca <initlock>
}
    800026fe:	60a2                	ld	ra,8(sp)
    80002700:	6402                	ld	s0,0(sp)
    80002702:	0141                	addi	sp,sp,16
    80002704:	8082                	ret

0000000080002706 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002706:	1141                	addi	sp,sp,-16
    80002708:	e406                	sd	ra,8(sp)
    8000270a:	e022                	sd	s0,0(sp)
    8000270c:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    8000270e:	00003797          	auipc	a5,0x3
    80002712:	60278793          	addi	a5,a5,1538 # 80005d10 <kernelvec>
    80002716:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    8000271a:	60a2                	ld	ra,8(sp)
    8000271c:	6402                	ld	s0,0(sp)
    8000271e:	0141                	addi	sp,sp,16
    80002720:	8082                	ret

0000000080002722 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002722:	1141                	addi	sp,sp,-16
    80002724:	e406                	sd	ra,8(sp)
    80002726:	e022                	sd	s0,0(sp)
    80002728:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000272a:	a40ff0ef          	jal	8000196a <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    8000272e:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002732:	04000737          	lui	a4,0x4000
    80002736:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80002738:	0732                	slli	a4,a4,0xc
    8000273a:	00005797          	auipc	a5,0x5
    8000273e:	8c678793          	addi	a5,a5,-1850 # 80007000 <_trampoline>
    80002742:	00005697          	auipc	a3,0x5
    80002746:	8be68693          	addi	a3,a3,-1858 # 80007000 <_trampoline>
    8000274a:	8f95                	sub	a5,a5,a3
    8000274c:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    8000274e:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002752:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    80002754:	18002773          	csrr	a4,satp
    80002758:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    8000275a:	6d38                	ld	a4,88(a0)
    8000275c:	613c                	ld	a5,64(a0)
    8000275e:	6685                	lui	a3,0x1
    80002760:	97b6                	add	a5,a5,a3
    80002762:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002764:	6d3c                	ld	a5,88(a0)
    80002766:	00000717          	auipc	a4,0x0
    8000276a:	0fc70713          	addi	a4,a4,252 # 80002862 <usertrap>
    8000276e:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    80002770:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    80002772:	8712                	mv	a4,tp
    80002774:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002776:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    8000277a:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    8000277e:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80002782:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002786:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002788:	6f9c                	ld	a5,24(a5)
    8000278a:	14179073          	csrw	sepc,a5
}
    8000278e:	60a2                	ld	ra,8(sp)
    80002790:	6402                	ld	s0,0(sp)
    80002792:	0141                	addi	sp,sp,16
    80002794:	8082                	ret

0000000080002796 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002796:	1141                	addi	sp,sp,-16
    80002798:	e406                	sd	ra,8(sp)
    8000279a:	e022                	sd	s0,0(sp)
    8000279c:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    8000279e:	998ff0ef          	jal	80001936 <cpuid>
    800027a2:	cd11                	beqz	a0,800027be <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    800027a4:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800027a8:	000f4737          	lui	a4,0xf4
    800027ac:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800027b0:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800027b2:	14d79073          	csrw	stimecmp,a5
}
    800027b6:	60a2                	ld	ra,8(sp)
    800027b8:	6402                	ld	s0,0(sp)
    800027ba:	0141                	addi	sp,sp,16
    800027bc:	8082                	ret
    acquire(&tickslock);
    800027be:	00018517          	auipc	a0,0x18
    800027c2:	2aa50513          	addi	a0,a0,682 # 8001aa68 <tickslock>
    800027c6:	c84fe0ef          	jal	80000c4a <acquire>
    ticks++;
    800027ca:	00009717          	auipc	a4,0x9
    800027ce:	16e70713          	addi	a4,a4,366 # 8000b938 <ticks>
    800027d2:	431c                	lw	a5,0(a4)
    800027d4:	2785                	addiw	a5,a5,1
    800027d6:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800027d8:	853a                	mv	a0,a4
    800027da:	873ff0ef          	jal	8000204c <wakeup>
    release(&tickslock);
    800027de:	00018517          	auipc	a0,0x18
    800027e2:	28a50513          	addi	a0,a0,650 # 8001aa68 <tickslock>
    800027e6:	cecfe0ef          	jal	80000cd2 <release>
    800027ea:	bf6d                	j	800027a4 <clockintr+0xe>

00000000800027ec <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    800027ec:	1101                	addi	sp,sp,-32
    800027ee:	ec06                	sd	ra,24(sp)
    800027f0:	e822                	sd	s0,16(sp)
    800027f2:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    800027f4:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    800027f8:	57fd                	li	a5,-1
    800027fa:	17fe                	slli	a5,a5,0x3f
    800027fc:	07a5                	addi	a5,a5,9
    800027fe:	00f70c63          	beq	a4,a5,80002816 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    80002802:	57fd                	li	a5,-1
    80002804:	17fe                	slli	a5,a5,0x3f
    80002806:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80002808:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    8000280a:	04f70863          	beq	a4,a5,8000285a <devintr+0x6e>
  }
}
    8000280e:	60e2                	ld	ra,24(sp)
    80002810:	6442                	ld	s0,16(sp)
    80002812:	6105                	addi	sp,sp,32
    80002814:	8082                	ret
    80002816:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002818:	5a6030ef          	jal	80005dbe <plic_claim>
    8000281c:	872a                	mv	a4,a0
    8000281e:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80002820:	47a9                	li	a5,10
    80002822:	00f50963          	beq	a0,a5,80002834 <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    80002826:	4785                	li	a5,1
    80002828:	00f50963          	beq	a0,a5,8000283a <devintr+0x4e>
    return 1;
    8000282c:	4505                	li	a0,1
    } else if (irq) {
    8000282e:	eb09                	bnez	a4,80002840 <devintr+0x54>
    80002830:	64a2                	ld	s1,8(sp)
    80002832:	bff1                	j	8000280e <devintr+0x22>
      uartintr();
    80002834:	9dcfe0ef          	jal	80000a10 <uartintr>
    if (irq)
    80002838:	a819                	j	8000284e <devintr+0x62>
      virtio_disk_intr();
    8000283a:	241030ef          	jal	8000627a <virtio_disk_intr>
    if (irq)
    8000283e:	a801                	j	8000284e <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    80002840:	85ba                	mv	a1,a4
    80002842:	00006517          	auipc	a0,0x6
    80002846:	a3650513          	addi	a0,a0,-1482 # 80008278 <etext+0x278>
    8000284a:	ce3fd0ef          	jal	8000052c <printk>
      plic_complete(irq);
    8000284e:	8526                	mv	a0,s1
    80002850:	590030ef          	jal	80005de0 <plic_complete>
    return 1;
    80002854:	4505                	li	a0,1
    80002856:	64a2                	ld	s1,8(sp)
    80002858:	bf5d                	j	8000280e <devintr+0x22>
    clockintr();
    8000285a:	f3dff0ef          	jal	80002796 <clockintr>
    return 2;
    8000285e:	4509                	li	a0,2
    80002860:	b77d                	j	8000280e <devintr+0x22>

0000000080002862 <usertrap>:
{
    80002862:	1101                	addi	sp,sp,-32
    80002864:	ec06                	sd	ra,24(sp)
    80002866:	e822                	sd	s0,16(sp)
    80002868:	e426                	sd	s1,8(sp)
    8000286a:	e04a                	sd	s2,0(sp)
    8000286c:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    8000286e:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    80002872:	1007f793          	andi	a5,a5,256
    80002876:	eba5                	bnez	a5,800028e6 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002878:	00003797          	auipc	a5,0x3
    8000287c:	49878793          	addi	a5,a5,1176 # 80005d10 <kernelvec>
    80002880:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002884:	8e6ff0ef          	jal	8000196a <myproc>
    80002888:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    8000288a:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    8000288c:	14102773          	csrr	a4,sepc
    80002890:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    80002892:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    80002896:	47a1                	li	a5,8
    80002898:	04f70d63          	beq	a4,a5,800028f2 <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    8000289c:	f51ff0ef          	jal	800027ec <devintr>
    800028a0:	892a                	mv	s2,a0
    800028a2:	e525                	bnez	a0,8000290a <usertrap+0xa8>
    800028a4:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800028a8:	47bd                	li	a5,15
    800028aa:	08f70e63          	beq	a4,a5,80002946 <usertrap+0xe4>
    800028ae:	14202773          	csrr	a4,scause
    800028b2:	47b5                	li	a5,13
    800028b4:	08f70963          	beq	a4,a5,80002946 <usertrap+0xe4>
    800028b8:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800028bc:	58d0                	lw	a2,52(s1)
    800028be:	00006517          	auipc	a0,0x6
    800028c2:	9fa50513          	addi	a0,a0,-1542 # 800082b8 <etext+0x2b8>
    800028c6:	c67fd0ef          	jal	8000052c <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028ca:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800028ce:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800028d2:	00006517          	auipc	a0,0x6
    800028d6:	a1650513          	addi	a0,a0,-1514 # 800082e8 <etext+0x2e8>
    800028da:	c53fd0ef          	jal	8000052c <printk>
    setkilled(p);
    800028de:	8526                	mv	a0,s1
    800028e0:	945ff0ef          	jal	80002224 <setkilled>
    800028e4:	a01d                	j	8000290a <usertrap+0xa8>
    panic("usertrap: not from user mode");
    800028e6:	00006517          	auipc	a0,0x6
    800028ea:	9b250513          	addi	a0,a0,-1614 # 80008298 <etext+0x298>
    800028ee:	f69fd0ef          	jal	80000856 <panic>
    if (killed(p))
    800028f2:	969ff0ef          	jal	8000225a <killed>
    800028f6:	e521                	bnez	a0,8000293e <usertrap+0xdc>
    p->trapframe->epc += 4;
    800028f8:	6cb8                	ld	a4,88(s1)
    800028fa:	6f1c                	ld	a5,24(a4)
    800028fc:	0791                	addi	a5,a5,4
    800028fe:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80002900:	10016073          	csrsi	sstatus,2
    syscall();
    80002904:	256000ef          	jal	80002b5a <syscall>
  int which_dev = 0;
    80002908:	4901                	li	s2,0
  if (killed(p))
    8000290a:	8526                	mv	a0,s1
    8000290c:	94fff0ef          	jal	8000225a <killed>
    80002910:	e921                	bnez	a0,80002960 <usertrap+0xfe>
  if (p->paused)
    80002912:	54dc                	lw	a5,44(s1)
    80002914:	ebb1                	bnez	a5,80002968 <usertrap+0x106>
  else if (which_dev == 2)
    80002916:	4789                	li	a5,2
    80002918:	04f90b63          	beq	s2,a5,8000296e <usertrap+0x10c>
  if (killed(p))
    8000291c:	8526                	mv	a0,s1
    8000291e:	93dff0ef          	jal	8000225a <killed>
    80002922:	e929                	bnez	a0,80002974 <usertrap+0x112>
  prepare_return();
    80002924:	dffff0ef          	jal	80002722 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002928:	68a8                	ld	a0,80(s1)
    8000292a:	8131                	srli	a0,a0,0xc
}
    8000292c:	57fd                	li	a5,-1
    8000292e:	17fe                	slli	a5,a5,0x3f
    80002930:	8d5d                	or	a0,a0,a5
    80002932:	60e2                	ld	ra,24(sp)
    80002934:	6442                	ld	s0,16(sp)
    80002936:	64a2                	ld	s1,8(sp)
    80002938:	6902                	ld	s2,0(sp)
    8000293a:	6105                	addi	sp,sp,32
    8000293c:	8082                	ret
      kexit(-1);
    8000293e:	557d                	li	a0,-1
    80002940:	fc8ff0ef          	jal	80002108 <kexit>
    80002944:	bf55                	j	800028f8 <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    80002946:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    8000294a:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    8000294e:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80002950:	0016b693          	seqz	a3,a3
    80002954:	64ac                	ld	a1,72(s1)
    80002956:	68a8                	ld	a0,80(s1)
    80002958:	bd9fe0ef          	jal	80001530 <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    8000295c:	f55d                	bnez	a0,8000290a <usertrap+0xa8>
    8000295e:	bfa9                	j	800028b8 <usertrap+0x56>
    kexit(-1);
    80002960:	557d                	li	a0,-1
    80002962:	fa6ff0ef          	jal	80002108 <kexit>
    80002966:	b775                	j	80002912 <usertrap+0xb0>
    pause_yield();
    80002968:	e46ff0ef          	jal	80001fae <pause_yield>
    8000296c:	bf45                	j	8000291c <usertrap+0xba>
    yield();
    8000296e:	e14ff0ef          	jal	80001f82 <yield>
    80002972:	b76d                	j	8000291c <usertrap+0xba>
    kexit(-1);
    80002974:	557d                	li	a0,-1
    80002976:	f92ff0ef          	jal	80002108 <kexit>
    8000297a:	b76d                	j	80002924 <usertrap+0xc2>

000000008000297c <kerneltrap>:
{
    8000297c:	7179                	addi	sp,sp,-48
    8000297e:	f406                	sd	ra,40(sp)
    80002980:	f022                	sd	s0,32(sp)
    80002982:	ec26                	sd	s1,24(sp)
    80002984:	e84a                	sd	s2,16(sp)
    80002986:	e44e                	sd	s3,8(sp)
    80002988:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    8000298a:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    8000298e:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    80002992:	142027f3          	csrr	a5,scause
    80002996:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    80002998:	1004f793          	andi	a5,s1,256
    8000299c:	c795                	beqz	a5,800029c8 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    8000299e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800029a2:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    800029a4:	eb85                	bnez	a5,800029d4 <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    800029a6:	e47ff0ef          	jal	800027ec <devintr>
    800029aa:	c91d                	beqz	a0,800029e0 <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    800029ac:	4789                	li	a5,2
    800029ae:	04f50a63          	beq	a0,a5,80002a02 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    800029b2:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800029b6:	10049073          	csrw	sstatus,s1
}
    800029ba:	70a2                	ld	ra,40(sp)
    800029bc:	7402                	ld	s0,32(sp)
    800029be:	64e2                	ld	s1,24(sp)
    800029c0:	6942                	ld	s2,16(sp)
    800029c2:	69a2                	ld	s3,8(sp)
    800029c4:	6145                	addi	sp,sp,48
    800029c6:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800029c8:	00006517          	auipc	a0,0x6
    800029cc:	94850513          	addi	a0,a0,-1720 # 80008310 <etext+0x310>
    800029d0:	e87fd0ef          	jal	80000856 <panic>
    panic("kerneltrap: interrupts enabled");
    800029d4:	00006517          	auipc	a0,0x6
    800029d8:	96450513          	addi	a0,a0,-1692 # 80008338 <etext+0x338>
    800029dc:	e7bfd0ef          	jal	80000856 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800029e0:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800029e4:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    800029e8:	85ce                	mv	a1,s3
    800029ea:	00006517          	auipc	a0,0x6
    800029ee:	96e50513          	addi	a0,a0,-1682 # 80008358 <etext+0x358>
    800029f2:	b3bfd0ef          	jal	8000052c <printk>
    panic("kerneltrap");
    800029f6:	00006517          	auipc	a0,0x6
    800029fa:	98a50513          	addi	a0,a0,-1654 # 80008380 <etext+0x380>
    800029fe:	e59fd0ef          	jal	80000856 <panic>
  if (which_dev == 2 && myproc() != 0)
    80002a02:	f69fe0ef          	jal	8000196a <myproc>
    80002a06:	d555                	beqz	a0,800029b2 <kerneltrap+0x36>
    yield();
    80002a08:	d7aff0ef          	jal	80001f82 <yield>
    80002a0c:	b75d                	j	800029b2 <kerneltrap+0x36>

0000000080002a0e <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002a0e:	1101                	addi	sp,sp,-32
    80002a10:	ec06                	sd	ra,24(sp)
    80002a12:	e822                	sd	s0,16(sp)
    80002a14:	e426                	sd	s1,8(sp)
    80002a16:	1000                	addi	s0,sp,32
    80002a18:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002a1a:	f51fe0ef          	jal	8000196a <myproc>
  switch (n) {
    80002a1e:	4795                	li	a5,5
    80002a20:	0497e163          	bltu	a5,s1,80002a62 <argraw+0x54>
    80002a24:	048a                	slli	s1,s1,0x2
    80002a26:	00006717          	auipc	a4,0x6
    80002a2a:	d8270713          	addi	a4,a4,-638 # 800087a8 <states.0+0x38>
    80002a2e:	94ba                	add	s1,s1,a4
    80002a30:	409c                	lw	a5,0(s1)
    80002a32:	97ba                	add	a5,a5,a4
    80002a34:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002a36:	6d3c                	ld	a5,88(a0)
    80002a38:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002a3a:	60e2                	ld	ra,24(sp)
    80002a3c:	6442                	ld	s0,16(sp)
    80002a3e:	64a2                	ld	s1,8(sp)
    80002a40:	6105                	addi	sp,sp,32
    80002a42:	8082                	ret
    return p->trapframe->a1;
    80002a44:	6d3c                	ld	a5,88(a0)
    80002a46:	7fa8                	ld	a0,120(a5)
    80002a48:	bfcd                	j	80002a3a <argraw+0x2c>
    return p->trapframe->a2;
    80002a4a:	6d3c                	ld	a5,88(a0)
    80002a4c:	63c8                	ld	a0,128(a5)
    80002a4e:	b7f5                	j	80002a3a <argraw+0x2c>
    return p->trapframe->a3;
    80002a50:	6d3c                	ld	a5,88(a0)
    80002a52:	67c8                	ld	a0,136(a5)
    80002a54:	b7dd                	j	80002a3a <argraw+0x2c>
    return p->trapframe->a4;
    80002a56:	6d3c                	ld	a5,88(a0)
    80002a58:	6bc8                	ld	a0,144(a5)
    80002a5a:	b7c5                	j	80002a3a <argraw+0x2c>
    return p->trapframe->a5;
    80002a5c:	6d3c                	ld	a5,88(a0)
    80002a5e:	6fc8                	ld	a0,152(a5)
    80002a60:	bfe9                	j	80002a3a <argraw+0x2c>
  panic("argraw");
    80002a62:	00006517          	auipc	a0,0x6
    80002a66:	92e50513          	addi	a0,a0,-1746 # 80008390 <etext+0x390>
    80002a6a:	dedfd0ef          	jal	80000856 <panic>

0000000080002a6e <fetchaddr>:
{
    80002a6e:	1101                	addi	sp,sp,-32
    80002a70:	ec06                	sd	ra,24(sp)
    80002a72:	e822                	sd	s0,16(sp)
    80002a74:	e426                	sd	s1,8(sp)
    80002a76:	e04a                	sd	s2,0(sp)
    80002a78:	1000                	addi	s0,sp,32
    80002a7a:	84aa                	mv	s1,a0
    80002a7c:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002a7e:	eedfe0ef          	jal	8000196a <myproc>
  if (addr >= p->sz ||
    80002a82:	652c                	ld	a1,72(a0)
    80002a84:	02b4f663          	bgeu	s1,a1,80002ab0 <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002a88:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80002a8c:	02f5e463          	bltu	a1,a5,80002ab4 <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002a90:	4721                	li	a4,8
    80002a92:	86a6                	mv	a3,s1
    80002a94:	864a                	mv	a2,s2
    80002a96:	6928                	ld	a0,80(a0)
    80002a98:	bdbfe0ef          	jal	80001672 <copyin>
    80002a9c:	00a03533          	snez	a0,a0
    80002aa0:	40a0053b          	negw	a0,a0
}
    80002aa4:	60e2                	ld	ra,24(sp)
    80002aa6:	6442                	ld	s0,16(sp)
    80002aa8:	64a2                	ld	s1,8(sp)
    80002aaa:	6902                	ld	s2,0(sp)
    80002aac:	6105                	addi	sp,sp,32
    80002aae:	8082                	ret
    return -1;
    80002ab0:	557d                	li	a0,-1
    80002ab2:	bfcd                	j	80002aa4 <fetchaddr+0x36>
    80002ab4:	557d                	li	a0,-1
    80002ab6:	b7fd                	j	80002aa4 <fetchaddr+0x36>

0000000080002ab8 <fetchstr>:
{
    80002ab8:	7179                	addi	sp,sp,-48
    80002aba:	f406                	sd	ra,40(sp)
    80002abc:	f022                	sd	s0,32(sp)
    80002abe:	ec26                	sd	s1,24(sp)
    80002ac0:	e84a                	sd	s2,16(sp)
    80002ac2:	e44e                	sd	s3,8(sp)
    80002ac4:	1800                	addi	s0,sp,48
    80002ac6:	89aa                	mv	s3,a0
    80002ac8:	84ae                	mv	s1,a1
    80002aca:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002acc:	e9ffe0ef          	jal	8000196a <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80002ad0:	874a                	mv	a4,s2
    80002ad2:	86ce                	mv	a3,s3
    80002ad4:	8626                	mv	a2,s1
    80002ad6:	652c                	ld	a1,72(a0)
    80002ad8:	6928                	ld	a0,80(a0)
    80002ada:	c35fe0ef          	jal	8000170e <copyinstr>
    80002ade:	00054c63          	bltz	a0,80002af6 <fetchstr+0x3e>
  return strlen(buf);
    80002ae2:	8526                	mv	a0,s1
    80002ae4:	bb0fe0ef          	jal	80000e94 <strlen>
}
    80002ae8:	70a2                	ld	ra,40(sp)
    80002aea:	7402                	ld	s0,32(sp)
    80002aec:	64e2                	ld	s1,24(sp)
    80002aee:	6942                	ld	s2,16(sp)
    80002af0:	69a2                	ld	s3,8(sp)
    80002af2:	6145                	addi	sp,sp,48
    80002af4:	8082                	ret
    return -1;
    80002af6:	557d                	li	a0,-1
    80002af8:	bfc5                	j	80002ae8 <fetchstr+0x30>

0000000080002afa <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002afa:	1101                	addi	sp,sp,-32
    80002afc:	ec06                	sd	ra,24(sp)
    80002afe:	e822                	sd	s0,16(sp)
    80002b00:	e426                	sd	s1,8(sp)
    80002b02:	1000                	addi	s0,sp,32
    80002b04:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b06:	f09ff0ef          	jal	80002a0e <argraw>
    80002b0a:	c088                	sw	a0,0(s1)
}
    80002b0c:	60e2                	ld	ra,24(sp)
    80002b0e:	6442                	ld	s0,16(sp)
    80002b10:	64a2                	ld	s1,8(sp)
    80002b12:	6105                	addi	sp,sp,32
    80002b14:	8082                	ret

0000000080002b16 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002b16:	1101                	addi	sp,sp,-32
    80002b18:	ec06                	sd	ra,24(sp)
    80002b1a:	e822                	sd	s0,16(sp)
    80002b1c:	e426                	sd	s1,8(sp)
    80002b1e:	1000                	addi	s0,sp,32
    80002b20:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b22:	eedff0ef          	jal	80002a0e <argraw>
    80002b26:	e088                	sd	a0,0(s1)
}
    80002b28:	60e2                	ld	ra,24(sp)
    80002b2a:	6442                	ld	s0,16(sp)
    80002b2c:	64a2                	ld	s1,8(sp)
    80002b2e:	6105                	addi	sp,sp,32
    80002b30:	8082                	ret

0000000080002b32 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002b32:	1101                	addi	sp,sp,-32
    80002b34:	ec06                	sd	ra,24(sp)
    80002b36:	e822                	sd	s0,16(sp)
    80002b38:	e426                	sd	s1,8(sp)
    80002b3a:	e04a                	sd	s2,0(sp)
    80002b3c:	1000                	addi	s0,sp,32
    80002b3e:	892e                	mv	s2,a1
    80002b40:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002b42:	ecdff0ef          	jal	80002a0e <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002b46:	8626                	mv	a2,s1
    80002b48:	85ca                	mv	a1,s2
    80002b4a:	f6fff0ef          	jal	80002ab8 <fetchstr>
}
    80002b4e:	60e2                	ld	ra,24(sp)
    80002b50:	6442                	ld	s0,16(sp)
    80002b52:	64a2                	ld	s1,8(sp)
    80002b54:	6902                	ld	s2,0(sp)
    80002b56:	6105                	addi	sp,sp,32
    80002b58:	8082                	ret

0000000080002b5a <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80002b5a:	1101                	addi	sp,sp,-32
    80002b5c:	ec06                	sd	ra,24(sp)
    80002b5e:	e822                	sd	s0,16(sp)
    80002b60:	e426                	sd	s1,8(sp)
    80002b62:	e04a                	sd	s2,0(sp)
    80002b64:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002b66:	e05fe0ef          	jal	8000196a <myproc>
    80002b6a:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002b6c:	05853903          	ld	s2,88(a0)
    80002b70:	0a893783          	ld	a5,168(s2)
    80002b74:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002b78:	37fd                	addiw	a5,a5,-1
    80002b7a:	477d                	li	a4,31
    80002b7c:	00f76f63          	bltu	a4,a5,80002b9a <syscall+0x40>
    80002b80:	00369713          	slli	a4,a3,0x3
    80002b84:	00006797          	auipc	a5,0x6
    80002b88:	c3c78793          	addi	a5,a5,-964 # 800087c0 <syscalls>
    80002b8c:	97ba                	add	a5,a5,a4
    80002b8e:	639c                	ld	a5,0(a5)
    80002b90:	c789                	beqz	a5,80002b9a <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002b92:	9782                	jalr	a5
    80002b94:	06a93823          	sd	a0,112(s2)
    80002b98:	a829                	j	80002bb2 <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80002b9a:	15848613          	addi	a2,s1,344
    80002b9e:	58cc                	lw	a1,52(s1)
    80002ba0:	00005517          	auipc	a0,0x5
    80002ba4:	7f850513          	addi	a0,a0,2040 # 80008398 <etext+0x398>
    80002ba8:	985fd0ef          	jal	8000052c <printk>
    p->trapframe->a0 = -1;
    80002bac:	6cbc                	ld	a5,88(s1)
    80002bae:	577d                	li	a4,-1
    80002bb0:	fbb8                	sd	a4,112(a5)
  }
}
    80002bb2:	60e2                	ld	ra,24(sp)
    80002bb4:	6442                	ld	s0,16(sp)
    80002bb6:	64a2                	ld	s1,8(sp)
    80002bb8:	6902                	ld	s2,0(sp)
    80002bba:	6105                	addi	sp,sp,32
    80002bbc:	8082                	ret

0000000080002bbe <sys_exit>:
#include "klog.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002bbe:	1101                	addi	sp,sp,-32
    80002bc0:	ec06                	sd	ra,24(sp)
    80002bc2:	e822                	sd	s0,16(sp)
    80002bc4:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002bc6:	fec40593          	addi	a1,s0,-20
    80002bca:	4501                	li	a0,0
    80002bcc:	f2fff0ef          	jal	80002afa <argint>
  kexit(n);
    80002bd0:	fec42503          	lw	a0,-20(s0)
    80002bd4:	d34ff0ef          	jal	80002108 <kexit>
  return 0; // not reached
}
    80002bd8:	4501                	li	a0,0
    80002bda:	60e2                	ld	ra,24(sp)
    80002bdc:	6442                	ld	s0,16(sp)
    80002bde:	6105                	addi	sp,sp,32
    80002be0:	8082                	ret

0000000080002be2 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002be2:	1141                	addi	sp,sp,-16
    80002be4:	e406                	sd	ra,8(sp)
    80002be6:	e022                	sd	s0,0(sp)
    80002be8:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002bea:	d81fe0ef          	jal	8000196a <myproc>
}
    80002bee:	5948                	lw	a0,52(a0)
    80002bf0:	60a2                	ld	ra,8(sp)
    80002bf2:	6402                	ld	s0,0(sp)
    80002bf4:	0141                	addi	sp,sp,16
    80002bf6:	8082                	ret

0000000080002bf8 <sys_fork>:

uint64
sys_fork(void)
{
    80002bf8:	1141                	addi	sp,sp,-16
    80002bfa:	e406                	sd	ra,8(sp)
    80002bfc:	e022                	sd	s0,0(sp)
    80002bfe:	0800                	addi	s0,sp,16
  return kfork();
    80002c00:	8fcff0ef          	jal	80001cfc <kfork>
}
    80002c04:	60a2                	ld	ra,8(sp)
    80002c06:	6402                	ld	s0,0(sp)
    80002c08:	0141                	addi	sp,sp,16
    80002c0a:	8082                	ret

0000000080002c0c <sys_wait>:

uint64
sys_wait(void)
{
    80002c0c:	1101                	addi	sp,sp,-32
    80002c0e:	ec06                	sd	ra,24(sp)
    80002c10:	e822                	sd	s0,16(sp)
    80002c12:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002c14:	fe840593          	addi	a1,s0,-24
    80002c18:	4501                	li	a0,0
    80002c1a:	efdff0ef          	jal	80002b16 <argaddr>
  return kwait(p);
    80002c1e:	fe843503          	ld	a0,-24(s0)
    80002c22:	e62ff0ef          	jal	80002284 <kwait>
}
    80002c26:	60e2                	ld	ra,24(sp)
    80002c28:	6442                	ld	s0,16(sp)
    80002c2a:	6105                	addi	sp,sp,32
    80002c2c:	8082                	ret

0000000080002c2e <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002c2e:	7179                	addi	sp,sp,-48
    80002c30:	f406                	sd	ra,40(sp)
    80002c32:	f022                	sd	s0,32(sp)
    80002c34:	ec26                	sd	s1,24(sp)
    80002c36:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002c38:	fd840593          	addi	a1,s0,-40
    80002c3c:	4501                	li	a0,0
    80002c3e:	ebdff0ef          	jal	80002afa <argint>
  argint(1, &t);
    80002c42:	fdc40593          	addi	a1,s0,-36
    80002c46:	4505                	li	a0,1
    80002c48:	eb3ff0ef          	jal	80002afa <argint>
  addr = myproc()->sz;
    80002c4c:	d1ffe0ef          	jal	8000196a <myproc>
    80002c50:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002c52:	fdc42703          	lw	a4,-36(s0)
    80002c56:	4785                	li	a5,1
    80002c58:	02f70763          	beq	a4,a5,80002c86 <sys_sbrk+0x58>
    80002c5c:	fd842783          	lw	a5,-40(s0)
    80002c60:	0207c363          	bltz	a5,80002c86 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002c64:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80002c66:	02000737          	lui	a4,0x2000
    80002c6a:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002c6c:	0736                	slli	a4,a4,0xd
    80002c6e:	02f76a63          	bltu	a4,a5,80002ca2 <sys_sbrk+0x74>
    80002c72:	0297e863          	bltu	a5,s1,80002ca2 <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002c76:	cf5fe0ef          	jal	8000196a <myproc>
    80002c7a:	fd842703          	lw	a4,-40(s0)
    80002c7e:	653c                	ld	a5,72(a0)
    80002c80:	97ba                	add	a5,a5,a4
    80002c82:	e53c                	sd	a5,72(a0)
    80002c84:	a039                	j	80002c92 <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80002c86:	fd842503          	lw	a0,-40(s0)
    80002c8a:	810ff0ef          	jal	80001c9a <growproc>
    80002c8e:	00054863          	bltz	a0,80002c9e <sys_sbrk+0x70>
  }
  return addr;
}
    80002c92:	8526                	mv	a0,s1
    80002c94:	70a2                	ld	ra,40(sp)
    80002c96:	7402                	ld	s0,32(sp)
    80002c98:	64e2                	ld	s1,24(sp)
    80002c9a:	6145                	addi	sp,sp,48
    80002c9c:	8082                	ret
      return -1;
    80002c9e:	54fd                	li	s1,-1
    80002ca0:	bfcd                	j	80002c92 <sys_sbrk+0x64>
      return -1;
    80002ca2:	54fd                	li	s1,-1
    80002ca4:	b7fd                	j	80002c92 <sys_sbrk+0x64>

0000000080002ca6 <sys_pause>:

uint64
sys_pause(void)
{
    80002ca6:	7139                	addi	sp,sp,-64
    80002ca8:	fc06                	sd	ra,56(sp)
    80002caa:	f822                	sd	s0,48(sp)
    80002cac:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002cae:	fcc40593          	addi	a1,s0,-52
    80002cb2:	4501                	li	a0,0
    80002cb4:	e47ff0ef          	jal	80002afa <argint>
  if (n < 0)
    80002cb8:	fcc42783          	lw	a5,-52(s0)
    80002cbc:	0807c063          	bltz	a5,80002d3c <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002cc0:	00018517          	auipc	a0,0x18
    80002cc4:	da850513          	addi	a0,a0,-600 # 8001aa68 <tickslock>
    80002cc8:	f83fd0ef          	jal	80000c4a <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80002ccc:	fcc42783          	lw	a5,-52(s0)
    80002cd0:	cbb9                	beqz	a5,80002d26 <sys_pause+0x80>
    80002cd2:	f426                	sd	s1,40(sp)
    80002cd4:	f04a                	sd	s2,32(sp)
    80002cd6:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002cd8:	00009997          	auipc	s3,0x9
    80002cdc:	c609a983          	lw	s3,-928(s3) # 8000b938 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002ce0:	00009917          	auipc	s2,0x9
    80002ce4:	c5890913          	addi	s2,s2,-936 # 8000b938 <ticks>
    release(&tickslock);
    80002ce8:	00018497          	auipc	s1,0x18
    80002cec:	d8048493          	addi	s1,s1,-640 # 8001aa68 <tickslock>
    if (killed(myproc())) {
    80002cf0:	c7bfe0ef          	jal	8000196a <myproc>
    80002cf4:	d66ff0ef          	jal	8000225a <killed>
    80002cf8:	e529                	bnez	a0,80002d42 <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002cfa:	854a                	mv	a0,s2
    80002cfc:	ae4ff0ef          	jal	80001fe0 <sleep_prepare>
    release(&tickslock);
    80002d00:	8526                	mv	a0,s1
    80002d02:	fd1fd0ef          	jal	80000cd2 <release>
    sleep();
    80002d06:	b16ff0ef          	jal	8000201c <sleep>
    acquire(&tickslock);
    80002d0a:	8526                	mv	a0,s1
    80002d0c:	f3ffd0ef          	jal	80000c4a <acquire>
  while (ticks - ticks0 < n) {
    80002d10:	00092783          	lw	a5,0(s2)
    80002d14:	413787bb          	subw	a5,a5,s3
    80002d18:	fcc42703          	lw	a4,-52(s0)
    80002d1c:	fce7eae3          	bltu	a5,a4,80002cf0 <sys_pause+0x4a>
    80002d20:	74a2                	ld	s1,40(sp)
    80002d22:	7902                	ld	s2,32(sp)
    80002d24:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002d26:	00018517          	auipc	a0,0x18
    80002d2a:	d4250513          	addi	a0,a0,-702 # 8001aa68 <tickslock>
    80002d2e:	fa5fd0ef          	jal	80000cd2 <release>
  return 0;
    80002d32:	4501                	li	a0,0
}
    80002d34:	70e2                	ld	ra,56(sp)
    80002d36:	7442                	ld	s0,48(sp)
    80002d38:	6121                	addi	sp,sp,64
    80002d3a:	8082                	ret
    n = 0;
    80002d3c:	fc042623          	sw	zero,-52(s0)
    80002d40:	b741                	j	80002cc0 <sys_pause+0x1a>
      release(&tickslock);
    80002d42:	00018517          	auipc	a0,0x18
    80002d46:	d2650513          	addi	a0,a0,-730 # 8001aa68 <tickslock>
    80002d4a:	f89fd0ef          	jal	80000cd2 <release>
      return -1;
    80002d4e:	557d                	li	a0,-1
    80002d50:	74a2                	ld	s1,40(sp)
    80002d52:	7902                	ld	s2,32(sp)
    80002d54:	69e2                	ld	s3,24(sp)
    80002d56:	bff9                	j	80002d34 <sys_pause+0x8e>

0000000080002d58 <sys_kill>:

uint64
sys_kill(void)
{
    80002d58:	1101                	addi	sp,sp,-32
    80002d5a:	ec06                	sd	ra,24(sp)
    80002d5c:	e822                	sd	s0,16(sp)
    80002d5e:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002d60:	fec40593          	addi	a1,s0,-20
    80002d64:	4501                	li	a0,0
    80002d66:	d95ff0ef          	jal	80002afa <argint>
  return kkill(pid);
    80002d6a:	fec42503          	lw	a0,-20(s0)
    80002d6e:	c46ff0ef          	jal	800021b4 <kkill>
}
    80002d72:	60e2                	ld	ra,24(sp)
    80002d74:	6442                	ld	s0,16(sp)
    80002d76:	6105                	addi	sp,sp,32
    80002d78:	8082                	ret

0000000080002d7a <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002d7a:	1101                	addi	sp,sp,-32
    80002d7c:	ec06                	sd	ra,24(sp)
    80002d7e:	e822                	sd	s0,16(sp)
    80002d80:	e426                	sd	s1,8(sp)
    80002d82:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002d84:	00018517          	auipc	a0,0x18
    80002d88:	ce450513          	addi	a0,a0,-796 # 8001aa68 <tickslock>
    80002d8c:	ebffd0ef          	jal	80000c4a <acquire>
  xticks = ticks;
    80002d90:	00009797          	auipc	a5,0x9
    80002d94:	ba87a783          	lw	a5,-1112(a5) # 8000b938 <ticks>
    80002d98:	84be                	mv	s1,a5
  release(&tickslock);
    80002d9a:	00018517          	auipc	a0,0x18
    80002d9e:	cce50513          	addi	a0,a0,-818 # 8001aa68 <tickslock>
    80002da2:	f31fd0ef          	jal	80000cd2 <release>
  return xticks;
}
    80002da6:	02049513          	slli	a0,s1,0x20
    80002daa:	9101                	srli	a0,a0,0x20
    80002dac:	60e2                	ld	ra,24(sp)
    80002dae:	6442                	ld	s0,16(sp)
    80002db0:	64a2                	ld	s1,8(sp)
    80002db2:	6105                	addi	sp,sp,32
    80002db4:	8082                	ret

0000000080002db6 <sys_pause_proc>:

/* MODULE 1: Process Pause/Resume */
uint64
sys_pause_proc(void)
{
    80002db6:	1101                	addi	sp,sp,-32
    80002db8:	ec06                	sd	ra,24(sp)
    80002dba:	e822                	sd	s0,16(sp)
    80002dbc:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002dbe:	fec40593          	addi	a1,s0,-20
    80002dc2:	4501                	li	a0,0
    80002dc4:	d37ff0ef          	jal	80002afa <argint>
  return kpause_proc(pid);
    80002dc8:	fec42503          	lw	a0,-20(s0)
    80002dcc:	efeff0ef          	jal	800024ca <kpause_proc>
}
    80002dd0:	60e2                	ld	ra,24(sp)
    80002dd2:	6442                	ld	s0,16(sp)
    80002dd4:	6105                	addi	sp,sp,32
    80002dd6:	8082                	ret

0000000080002dd8 <sys_resume_proc>:

uint64
sys_resume_proc(void)
{
    80002dd8:	1101                	addi	sp,sp,-32
    80002dda:	ec06                	sd	ra,24(sp)
    80002ddc:	e822                	sd	s0,16(sp)
    80002dde:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002de0:	fec40593          	addi	a1,s0,-20
    80002de4:	4501                	li	a0,0
    80002de6:	d15ff0ef          	jal	80002afa <argint>
  return kresume_proc(pid);
    80002dea:	fec42503          	lw	a0,-20(s0)
    80002dee:	815ff0ef          	jal	80002602 <kresume_proc>
}
    80002df2:	60e2                	ld	ra,24(sp)
    80002df4:	6442                	ld	s0,16(sp)
    80002df6:	6105                	addi	sp,sp,32
    80002df8:	8082                	ret

0000000080002dfa <sys_shmget>:

/* MODULE 2: Shared Memory */
uint64
sys_shmget(void)
{
    80002dfa:	1101                	addi	sp,sp,-32
    80002dfc:	ec06                	sd	ra,24(sp)
    80002dfe:	e822                	sd	s0,16(sp)
    80002e00:	1000                	addi	s0,sp,32
  int key, size;
  argint(0, &key);
    80002e02:	fec40593          	addi	a1,s0,-20
    80002e06:	4501                	li	a0,0
    80002e08:	cf3ff0ef          	jal	80002afa <argint>
  argint(1, &size);
    80002e0c:	fe840593          	addi	a1,s0,-24
    80002e10:	4505                	li	a0,1
    80002e12:	ce9ff0ef          	jal	80002afa <argint>
  return kshmget(key, size);
    80002e16:	fe842583          	lw	a1,-24(s0)
    80002e1a:	fec42503          	lw	a0,-20(s0)
    80002e1e:	558030ef          	jal	80006376 <kshmget>
}
    80002e22:	60e2                	ld	ra,24(sp)
    80002e24:	6442                	ld	s0,16(sp)
    80002e26:	6105                	addi	sp,sp,32
    80002e28:	8082                	ret

0000000080002e2a <sys_shmat>:

uint64
sys_shmat(void)
{
    80002e2a:	1101                	addi	sp,sp,-32
    80002e2c:	ec06                	sd	ra,24(sp)
    80002e2e:	e822                	sd	s0,16(sp)
    80002e30:	1000                	addi	s0,sp,32
  int shmid;
  argint(0, &shmid);
    80002e32:	fec40593          	addi	a1,s0,-20
    80002e36:	4501                	li	a0,0
    80002e38:	cc3ff0ef          	jal	80002afa <argint>
  return kshmat(shmid);
    80002e3c:	fec42503          	lw	a0,-20(s0)
    80002e40:	660030ef          	jal	800064a0 <kshmat>
}
    80002e44:	60e2                	ld	ra,24(sp)
    80002e46:	6442                	ld	s0,16(sp)
    80002e48:	6105                	addi	sp,sp,32
    80002e4a:	8082                	ret

0000000080002e4c <sys_shmdt>:

uint64
sys_shmdt(void)
{
    80002e4c:	1101                	addi	sp,sp,-32
    80002e4e:	ec06                	sd	ra,24(sp)
    80002e50:	e822                	sd	s0,16(sp)
    80002e52:	1000                	addi	s0,sp,32
  uint64 addr;
  argaddr(0, &addr);
    80002e54:	fe840593          	addi	a1,s0,-24
    80002e58:	4501                	li	a0,0
    80002e5a:	cbdff0ef          	jal	80002b16 <argaddr>
  return kshmdt(addr);
    80002e5e:	fe843503          	ld	a0,-24(s0)
    80002e62:	77a030ef          	jal	800065dc <kshmdt>
}
    80002e66:	60e2                	ld	ra,24(sp)
    80002e68:	6442                	ld	s0,16(sp)
    80002e6a:	6105                	addi	sp,sp,32
    80002e6c:	8082                	ret

0000000080002e6e <sys_klog>:

/* MODULE 4: Kernel Log Buffer (dmesg) */
uint64
sys_klog(void)
{
    80002e6e:	1101                	addi	sp,sp,-32
    80002e70:	ec06                	sd	ra,24(sp)
    80002e72:	e822                	sd	s0,16(sp)
    80002e74:	1000                	addi	s0,sp,32
  uint64 ubuf;
  int size;

  argaddr(0, &ubuf);
    80002e76:	fe840593          	addi	a1,s0,-24
    80002e7a:	4501                	li	a0,0
    80002e7c:	c9bff0ef          	jal	80002b16 <argaddr>
  argint(1, &size);
    80002e80:	fe440593          	addi	a1,s0,-28
    80002e84:	4505                	li	a0,1
    80002e86:	c75ff0ef          	jal	80002afa <argint>

  return klog_to_user(ubuf, size);
    80002e8a:	fe442583          	lw	a1,-28(s0)
    80002e8e:	fe843503          	ld	a0,-24(s0)
    80002e92:	2cd030ef          	jal	8000695e <klog_to_user>
}
    80002e96:	60e2                	ld	ra,24(sp)
    80002e98:	6442                	ld	s0,16(sp)
    80002e9a:	6105                	addi	sp,sp,32
    80002e9c:	8082                	ret

0000000080002e9e <sys_getuid>:

/* MODULE 5: User IDs and File Permissions */
uint64
sys_getuid(void)
{
    80002e9e:	1141                	addi	sp,sp,-16
    80002ea0:	e406                	sd	ra,8(sp)
    80002ea2:	e022                	sd	s0,0(sp)
    80002ea4:	0800                	addi	s0,sp,16
  return myproc()->uid;
    80002ea6:	ac5fe0ef          	jal	8000196a <myproc>
}
    80002eaa:	1a852503          	lw	a0,424(a0)
    80002eae:	60a2                	ld	ra,8(sp)
    80002eb0:	6402                	ld	s0,0(sp)
    80002eb2:	0141                	addi	sp,sp,16
    80002eb4:	8082                	ret

0000000080002eb6 <sys_setuid>:

uint64
sys_setuid(void)
{
    80002eb6:	1101                	addi	sp,sp,-32
    80002eb8:	ec06                	sd	ra,24(sp)
    80002eba:	e822                	sd	s0,16(sp)
    80002ebc:	1000                	addi	s0,sp,32
  int uid;
  argint(0, &uid);
    80002ebe:	fec40593          	addi	a1,s0,-20
    80002ec2:	4501                	li	a0,0
    80002ec4:	c37ff0ef          	jal	80002afa <argint>

  if (uid < 0)
    80002ec8:	fec42783          	lw	a5,-20(s0)
    return -1;
    80002ecc:	557d                	li	a0,-1
  if (uid < 0)
    80002ece:	0007ce63          	bltz	a5,80002eea <sys_setuid+0x34>

  struct proc *p = myproc();
    80002ed2:	a99fe0ef          	jal	8000196a <myproc>

  // Root (UID 0) can change to any valid non-negative UID
  if (p->uid == 0) {
    80002ed6:	1a852783          	lw	a5,424(a0)
    80002eda:	cf81                	beqz	a5,80002ef2 <sys_setuid+0x3c>
    p->uid = uid;
    return 0;
  }

  // Non-root can only set to current UID (no-op success)
  if (p->uid == uid)
    80002edc:	fec42503          	lw	a0,-20(s0)
    80002ee0:	8d1d                	sub	a0,a0,a5
    80002ee2:	00a03533          	snez	a0,a0
    80002ee6:	40a00533          	neg	a0,a0
    return 0;

  // Non-root denied assuming another UID
  return -1;
}
    80002eea:	60e2                	ld	ra,24(sp)
    80002eec:	6442                	ld	s0,16(sp)
    80002eee:	6105                	addi	sp,sp,32
    80002ef0:	8082                	ret
    p->uid = uid;
    80002ef2:	fec42783          	lw	a5,-20(s0)
    80002ef6:	1af52423          	sw	a5,424(a0)
    return 0;
    80002efa:	4501                	li	a0,0
    80002efc:	b7fd                	j	80002eea <sys_setuid+0x34>

0000000080002efe <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002efe:	7179                	addi	sp,sp,-48
    80002f00:	f406                	sd	ra,40(sp)
    80002f02:	f022                	sd	s0,32(sp)
    80002f04:	ec26                	sd	s1,24(sp)
    80002f06:	e84a                	sd	s2,16(sp)
    80002f08:	e44e                	sd	s3,8(sp)
    80002f0a:	e052                	sd	s4,0(sp)
    80002f0c:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002f0e:	00005597          	auipc	a1,0x5
    80002f12:	4aa58593          	addi	a1,a1,1194 # 800083b8 <etext+0x3b8>
    80002f16:	00018517          	auipc	a0,0x18
    80002f1a:	b6a50513          	addi	a0,a0,-1174 # 8001aa80 <bcache>
    80002f1e:	cadfd0ef          	jal	80000bca <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002f22:	00020797          	auipc	a5,0x20
    80002f26:	b5e78793          	addi	a5,a5,-1186 # 80022a80 <bcache+0x8000>
    80002f2a:	00020717          	auipc	a4,0x20
    80002f2e:	dbe70713          	addi	a4,a4,-578 # 80022ce8 <bcache+0x8268>
    80002f32:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002f36:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002f3a:	00018497          	auipc	s1,0x18
    80002f3e:	b5e48493          	addi	s1,s1,-1186 # 8001aa98 <bcache+0x18>
    b->next = bcache.head.next;
    80002f42:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002f44:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002f46:	00005a17          	auipc	s4,0x5
    80002f4a:	47aa0a13          	addi	s4,s4,1146 # 800083c0 <etext+0x3c0>
    b->next = bcache.head.next;
    80002f4e:	2b893783          	ld	a5,696(s2)
    80002f52:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002f54:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002f58:	85d2                	mv	a1,s4
    80002f5a:	01048513          	addi	a0,s1,16
    80002f5e:	4a4010ef          	jal	80004402 <initsleeplock>
    bcache.head.next->prev = b;
    80002f62:	2b893783          	ld	a5,696(s2)
    80002f66:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002f68:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002f6c:	45848493          	addi	s1,s1,1112
    80002f70:	fd349fe3          	bne	s1,s3,80002f4e <binit+0x50>
  }
}
    80002f74:	70a2                	ld	ra,40(sp)
    80002f76:	7402                	ld	s0,32(sp)
    80002f78:	64e2                	ld	s1,24(sp)
    80002f7a:	6942                	ld	s2,16(sp)
    80002f7c:	69a2                	ld	s3,8(sp)
    80002f7e:	6a02                	ld	s4,0(sp)
    80002f80:	6145                	addi	sp,sp,48
    80002f82:	8082                	ret

0000000080002f84 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002f84:	7179                	addi	sp,sp,-48
    80002f86:	f406                	sd	ra,40(sp)
    80002f88:	f022                	sd	s0,32(sp)
    80002f8a:	ec26                	sd	s1,24(sp)
    80002f8c:	e84a                	sd	s2,16(sp)
    80002f8e:	e44e                	sd	s3,8(sp)
    80002f90:	1800                	addi	s0,sp,48
    80002f92:	892a                	mv	s2,a0
    80002f94:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002f96:	00018517          	auipc	a0,0x18
    80002f9a:	aea50513          	addi	a0,a0,-1302 # 8001aa80 <bcache>
    80002f9e:	cadfd0ef          	jal	80000c4a <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002fa2:	00020497          	auipc	s1,0x20
    80002fa6:	d964b483          	ld	s1,-618(s1) # 80022d38 <bcache+0x82b8>
    80002faa:	00020797          	auipc	a5,0x20
    80002fae:	d3e78793          	addi	a5,a5,-706 # 80022ce8 <bcache+0x8268>
    80002fb2:	02f48b63          	beq	s1,a5,80002fe8 <bread+0x64>
    80002fb6:	873e                	mv	a4,a5
    80002fb8:	a021                	j	80002fc0 <bread+0x3c>
    80002fba:	68a4                	ld	s1,80(s1)
    80002fbc:	02e48663          	beq	s1,a4,80002fe8 <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80002fc0:	449c                	lw	a5,8(s1)
    80002fc2:	ff279ce3          	bne	a5,s2,80002fba <bread+0x36>
    80002fc6:	44dc                	lw	a5,12(s1)
    80002fc8:	ff3799e3          	bne	a5,s3,80002fba <bread+0x36>
      b->refcnt++;
    80002fcc:	40bc                	lw	a5,64(s1)
    80002fce:	2785                	addiw	a5,a5,1
    80002fd0:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002fd2:	00018517          	auipc	a0,0x18
    80002fd6:	aae50513          	addi	a0,a0,-1362 # 8001aa80 <bcache>
    80002fda:	cf9fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    80002fde:	01048513          	addi	a0,s1,16
    80002fe2:	456010ef          	jal	80004438 <acquiresleep>
      return b;
    80002fe6:	a889                	j	80003038 <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002fe8:	00020497          	auipc	s1,0x20
    80002fec:	d484b483          	ld	s1,-696(s1) # 80022d30 <bcache+0x82b0>
    80002ff0:	00020797          	auipc	a5,0x20
    80002ff4:	cf878793          	addi	a5,a5,-776 # 80022ce8 <bcache+0x8268>
    80002ff8:	00f48863          	beq	s1,a5,80003008 <bread+0x84>
    80002ffc:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80002ffe:	40bc                	lw	a5,64(s1)
    80003000:	cb91                	beqz	a5,80003014 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80003002:	64a4                	ld	s1,72(s1)
    80003004:	fee49de3          	bne	s1,a4,80002ffe <bread+0x7a>
  panic("bget: no buffers");
    80003008:	00005517          	auipc	a0,0x5
    8000300c:	3c050513          	addi	a0,a0,960 # 800083c8 <etext+0x3c8>
    80003010:	847fd0ef          	jal	80000856 <panic>
      b->dev = dev;
    80003014:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80003018:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    8000301c:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80003020:	4785                	li	a5,1
    80003022:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003024:	00018517          	auipc	a0,0x18
    80003028:	a5c50513          	addi	a0,a0,-1444 # 8001aa80 <bcache>
    8000302c:	ca7fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    80003030:	01048513          	addi	a0,s1,16
    80003034:	404010ef          	jal	80004438 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80003038:	409c                	lw	a5,0(s1)
    8000303a:	cb89                	beqz	a5,8000304c <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    8000303c:	8526                	mv	a0,s1
    8000303e:	70a2                	ld	ra,40(sp)
    80003040:	7402                	ld	s0,32(sp)
    80003042:	64e2                	ld	s1,24(sp)
    80003044:	6942                	ld	s2,16(sp)
    80003046:	69a2                	ld	s3,8(sp)
    80003048:	6145                	addi	sp,sp,48
    8000304a:	8082                	ret
    virtio_disk_rw(b, 0);
    8000304c:	4581                	li	a1,0
    8000304e:	8526                	mv	a0,s1
    80003050:	7f7020ef          	jal	80006046 <virtio_disk_rw>
    b->valid = 1;
    80003054:	4785                	li	a5,1
    80003056:	c09c                	sw	a5,0(s1)
  return b;
    80003058:	b7d5                	j	8000303c <bread+0xb8>

000000008000305a <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    8000305a:	1101                	addi	sp,sp,-32
    8000305c:	ec06                	sd	ra,24(sp)
    8000305e:	e822                	sd	s0,16(sp)
    80003060:	e426                	sd	s1,8(sp)
    80003062:	1000                	addi	s0,sp,32
    80003064:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80003066:	0541                	addi	a0,a0,16
    80003068:	45c010ef          	jal	800044c4 <holdingsleep>
    8000306c:	c911                	beqz	a0,80003080 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    8000306e:	4585                	li	a1,1
    80003070:	8526                	mv	a0,s1
    80003072:	7d5020ef          	jal	80006046 <virtio_disk_rw>
}
    80003076:	60e2                	ld	ra,24(sp)
    80003078:	6442                	ld	s0,16(sp)
    8000307a:	64a2                	ld	s1,8(sp)
    8000307c:	6105                	addi	sp,sp,32
    8000307e:	8082                	ret
    panic("bwrite");
    80003080:	00005517          	auipc	a0,0x5
    80003084:	36050513          	addi	a0,a0,864 # 800083e0 <etext+0x3e0>
    80003088:	fcefd0ef          	jal	80000856 <panic>

000000008000308c <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    8000308c:	1101                	addi	sp,sp,-32
    8000308e:	ec06                	sd	ra,24(sp)
    80003090:	e822                	sd	s0,16(sp)
    80003092:	e426                	sd	s1,8(sp)
    80003094:	e04a                	sd	s2,0(sp)
    80003096:	1000                	addi	s0,sp,32
    80003098:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    8000309a:	01050913          	addi	s2,a0,16
    8000309e:	854a                	mv	a0,s2
    800030a0:	424010ef          	jal	800044c4 <holdingsleep>
    800030a4:	c125                	beqz	a0,80003104 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    800030a6:	854a                	mv	a0,s2
    800030a8:	3e4010ef          	jal	8000448c <releasesleep>

  acquire(&bcache.lock);
    800030ac:	00018517          	auipc	a0,0x18
    800030b0:	9d450513          	addi	a0,a0,-1580 # 8001aa80 <bcache>
    800030b4:	b97fd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    800030b8:	40bc                	lw	a5,64(s1)
    800030ba:	37fd                	addiw	a5,a5,-1
    800030bc:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    800030be:	e79d                	bnez	a5,800030ec <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    800030c0:	68b8                	ld	a4,80(s1)
    800030c2:	64bc                	ld	a5,72(s1)
    800030c4:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    800030c6:	68b8                	ld	a4,80(s1)
    800030c8:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    800030ca:	00020797          	auipc	a5,0x20
    800030ce:	9b678793          	addi	a5,a5,-1610 # 80022a80 <bcache+0x8000>
    800030d2:	2b87b703          	ld	a4,696(a5)
    800030d6:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    800030d8:	00020717          	auipc	a4,0x20
    800030dc:	c1070713          	addi	a4,a4,-1008 # 80022ce8 <bcache+0x8268>
    800030e0:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    800030e2:	2b87b703          	ld	a4,696(a5)
    800030e6:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    800030e8:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    800030ec:	00018517          	auipc	a0,0x18
    800030f0:	99450513          	addi	a0,a0,-1644 # 8001aa80 <bcache>
    800030f4:	bdffd0ef          	jal	80000cd2 <release>
}
    800030f8:	60e2                	ld	ra,24(sp)
    800030fa:	6442                	ld	s0,16(sp)
    800030fc:	64a2                	ld	s1,8(sp)
    800030fe:	6902                	ld	s2,0(sp)
    80003100:	6105                	addi	sp,sp,32
    80003102:	8082                	ret
    panic("brelse");
    80003104:	00005517          	auipc	a0,0x5
    80003108:	2e450513          	addi	a0,a0,740 # 800083e8 <etext+0x3e8>
    8000310c:	f4afd0ef          	jal	80000856 <panic>

0000000080003110 <bpin>:

void
bpin(struct buf *b)
{
    80003110:	1101                	addi	sp,sp,-32
    80003112:	ec06                	sd	ra,24(sp)
    80003114:	e822                	sd	s0,16(sp)
    80003116:	e426                	sd	s1,8(sp)
    80003118:	1000                	addi	s0,sp,32
    8000311a:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000311c:	00018517          	auipc	a0,0x18
    80003120:	96450513          	addi	a0,a0,-1692 # 8001aa80 <bcache>
    80003124:	b27fd0ef          	jal	80000c4a <acquire>
  b->refcnt++;
    80003128:	40bc                	lw	a5,64(s1)
    8000312a:	2785                	addiw	a5,a5,1
    8000312c:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    8000312e:	00018517          	auipc	a0,0x18
    80003132:	95250513          	addi	a0,a0,-1710 # 8001aa80 <bcache>
    80003136:	b9dfd0ef          	jal	80000cd2 <release>
}
    8000313a:	60e2                	ld	ra,24(sp)
    8000313c:	6442                	ld	s0,16(sp)
    8000313e:	64a2                	ld	s1,8(sp)
    80003140:	6105                	addi	sp,sp,32
    80003142:	8082                	ret

0000000080003144 <bunpin>:

void
bunpin(struct buf *b)
{
    80003144:	1101                	addi	sp,sp,-32
    80003146:	ec06                	sd	ra,24(sp)
    80003148:	e822                	sd	s0,16(sp)
    8000314a:	e426                	sd	s1,8(sp)
    8000314c:	1000                	addi	s0,sp,32
    8000314e:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003150:	00018517          	auipc	a0,0x18
    80003154:	93050513          	addi	a0,a0,-1744 # 8001aa80 <bcache>
    80003158:	af3fd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    8000315c:	40bc                	lw	a5,64(s1)
    8000315e:	37fd                	addiw	a5,a5,-1
    80003160:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003162:	00018517          	auipc	a0,0x18
    80003166:	91e50513          	addi	a0,a0,-1762 # 8001aa80 <bcache>
    8000316a:	b69fd0ef          	jal	80000cd2 <release>
}
    8000316e:	60e2                	ld	ra,24(sp)
    80003170:	6442                	ld	s0,16(sp)
    80003172:	64a2                	ld	s1,8(sp)
    80003174:	6105                	addi	sp,sp,32
    80003176:	8082                	ret

0000000080003178 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80003178:	1101                	addi	sp,sp,-32
    8000317a:	ec06                	sd	ra,24(sp)
    8000317c:	e822                	sd	s0,16(sp)
    8000317e:	e426                	sd	s1,8(sp)
    80003180:	e04a                	sd	s2,0(sp)
    80003182:	1000                	addi	s0,sp,32
    80003184:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003186:	00d5d79b          	srliw	a5,a1,0xd
    8000318a:	00020597          	auipc	a1,0x20
    8000318e:	fd25a583          	lw	a1,-46(a1) # 8002315c <sb+0x1c>
    80003192:	9dbd                	addw	a1,a1,a5
    80003194:	df1ff0ef          	jal	80002f84 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80003198:	0074f713          	andi	a4,s1,7
    8000319c:	4785                	li	a5,1
    8000319e:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    800031a2:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    800031a4:	90d9                	srli	s1,s1,0x36
    800031a6:	00950733          	add	a4,a0,s1
    800031aa:	05874703          	lbu	a4,88(a4)
    800031ae:	00e7f6b3          	and	a3,a5,a4
    800031b2:	c29d                	beqz	a3,800031d8 <bfree+0x60>
    800031b4:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    800031b6:	94aa                	add	s1,s1,a0
    800031b8:	fff7c793          	not	a5,a5
    800031bc:	8f7d                	and	a4,a4,a5
    800031be:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    800031c2:	108010ef          	jal	800042ca <log_write>
  brelse(bp);
    800031c6:	854a                	mv	a0,s2
    800031c8:	ec5ff0ef          	jal	8000308c <brelse>
}
    800031cc:	60e2                	ld	ra,24(sp)
    800031ce:	6442                	ld	s0,16(sp)
    800031d0:	64a2                	ld	s1,8(sp)
    800031d2:	6902                	ld	s2,0(sp)
    800031d4:	6105                	addi	sp,sp,32
    800031d6:	8082                	ret
    panic("freeing free block");
    800031d8:	00005517          	auipc	a0,0x5
    800031dc:	21850513          	addi	a0,a0,536 # 800083f0 <etext+0x3f0>
    800031e0:	e76fd0ef          	jal	80000856 <panic>

00000000800031e4 <balloc>:
{
    800031e4:	715d                	addi	sp,sp,-80
    800031e6:	e486                	sd	ra,72(sp)
    800031e8:	e0a2                	sd	s0,64(sp)
    800031ea:	fc26                	sd	s1,56(sp)
    800031ec:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    800031ee:	00020797          	auipc	a5,0x20
    800031f2:	f567a783          	lw	a5,-170(a5) # 80023144 <sb+0x4>
    800031f6:	0e078263          	beqz	a5,800032da <balloc+0xf6>
    800031fa:	f84a                	sd	s2,48(sp)
    800031fc:	f44e                	sd	s3,40(sp)
    800031fe:	f052                	sd	s4,32(sp)
    80003200:	ec56                	sd	s5,24(sp)
    80003202:	e85a                	sd	s6,16(sp)
    80003204:	e45e                	sd	s7,8(sp)
    80003206:	e062                	sd	s8,0(sp)
    80003208:	8baa                	mv	s7,a0
    8000320a:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    8000320c:	00020b17          	auipc	s6,0x20
    80003210:	f34b0b13          	addi	s6,s6,-204 # 80023140 <sb>
      m = 1 << (bi % 8);
    80003214:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003216:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    80003218:	6c09                	lui	s8,0x2
    8000321a:	a09d                	j	80003280 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    8000321c:	97ca                	add	a5,a5,s2
    8000321e:	8e55                	or	a2,a2,a3
    80003220:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80003224:	854a                	mv	a0,s2
    80003226:	0a4010ef          	jal	800042ca <log_write>
        brelse(bp);
    8000322a:	854a                	mv	a0,s2
    8000322c:	e61ff0ef          	jal	8000308c <brelse>
  bp = bread(dev, bno);
    80003230:	85a6                	mv	a1,s1
    80003232:	855e                	mv	a0,s7
    80003234:	d51ff0ef          	jal	80002f84 <bread>
    80003238:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000323a:	40000613          	li	a2,1024
    8000323e:	4581                	li	a1,0
    80003240:	05850513          	addi	a0,a0,88
    80003244:	ac7fd0ef          	jal	80000d0a <memset>
  log_write(bp);
    80003248:	854a                	mv	a0,s2
    8000324a:	080010ef          	jal	800042ca <log_write>
  brelse(bp);
    8000324e:	854a                	mv	a0,s2
    80003250:	e3dff0ef          	jal	8000308c <brelse>
}
    80003254:	7942                	ld	s2,48(sp)
    80003256:	79a2                	ld	s3,40(sp)
    80003258:	7a02                	ld	s4,32(sp)
    8000325a:	6ae2                	ld	s5,24(sp)
    8000325c:	6b42                	ld	s6,16(sp)
    8000325e:	6ba2                	ld	s7,8(sp)
    80003260:	6c02                	ld	s8,0(sp)
}
    80003262:	8526                	mv	a0,s1
    80003264:	60a6                	ld	ra,72(sp)
    80003266:	6406                	ld	s0,64(sp)
    80003268:	74e2                	ld	s1,56(sp)
    8000326a:	6161                	addi	sp,sp,80
    8000326c:	8082                	ret
    brelse(bp);
    8000326e:	854a                	mv	a0,s2
    80003270:	e1dff0ef          	jal	8000308c <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    80003274:	015c0abb          	addw	s5,s8,s5
    80003278:	004b2783          	lw	a5,4(s6)
    8000327c:	04faf863          	bgeu	s5,a5,800032cc <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    80003280:	40dad59b          	sraiw	a1,s5,0xd
    80003284:	01cb2783          	lw	a5,28(s6)
    80003288:	9dbd                	addw	a1,a1,a5
    8000328a:	855e                	mv	a0,s7
    8000328c:	cf9ff0ef          	jal	80002f84 <bread>
    80003290:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003292:	004b2503          	lw	a0,4(s6)
    80003296:	84d6                	mv	s1,s5
    80003298:	4701                	li	a4,0
    8000329a:	fca4fae3          	bgeu	s1,a0,8000326e <balloc+0x8a>
      m = 1 << (bi % 8);
    8000329e:	00777693          	andi	a3,a4,7
    800032a2:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    800032a6:	41f7579b          	sraiw	a5,a4,0x1f
    800032aa:	01d7d79b          	srliw	a5,a5,0x1d
    800032ae:	9fb9                	addw	a5,a5,a4
    800032b0:	4037d79b          	sraiw	a5,a5,0x3
    800032b4:	00f90633          	add	a2,s2,a5
    800032b8:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    800032bc:	00c6f5b3          	and	a1,a3,a2
    800032c0:	ddb1                	beqz	a1,8000321c <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800032c2:	2705                	addiw	a4,a4,1
    800032c4:	2485                	addiw	s1,s1,1
    800032c6:	fd471ae3          	bne	a4,s4,8000329a <balloc+0xb6>
    800032ca:	b755                	j	8000326e <balloc+0x8a>
    800032cc:	7942                	ld	s2,48(sp)
    800032ce:	79a2                	ld	s3,40(sp)
    800032d0:	7a02                	ld	s4,32(sp)
    800032d2:	6ae2                	ld	s5,24(sp)
    800032d4:	6b42                	ld	s6,16(sp)
    800032d6:	6ba2                	ld	s7,8(sp)
    800032d8:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    800032da:	00005517          	auipc	a0,0x5
    800032de:	12e50513          	addi	a0,a0,302 # 80008408 <etext+0x408>
    800032e2:	a4afd0ef          	jal	8000052c <printk>
  return 0;
    800032e6:	4481                	li	s1,0
    800032e8:	bfad                	j	80003262 <balloc+0x7e>

00000000800032ea <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800032ea:	7179                	addi	sp,sp,-48
    800032ec:	f406                	sd	ra,40(sp)
    800032ee:	f022                	sd	s0,32(sp)
    800032f0:	ec26                	sd	s1,24(sp)
    800032f2:	e84a                	sd	s2,16(sp)
    800032f4:	e44e                	sd	s3,8(sp)
    800032f6:	1800                	addi	s0,sp,48
    800032f8:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    800032fa:	47ad                	li	a5,11
    800032fc:	02b7e363          	bltu	a5,a1,80003322 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    80003300:	02059793          	slli	a5,a1,0x20
    80003304:	01e7d593          	srli	a1,a5,0x1e
    80003308:	00b509b3          	add	s3,a0,a1
    8000330c:	0549a483          	lw	s1,84(s3)
    80003310:	e0b5                	bnez	s1,80003374 <bmap+0x8a>
      addr = balloc(ip->dev);
    80003312:	4108                	lw	a0,0(a0)
    80003314:	ed1ff0ef          	jal	800031e4 <balloc>
    80003318:	84aa                	mv	s1,a0
      if (addr == 0)
    8000331a:	cd29                	beqz	a0,80003374 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    8000331c:	04a9aa23          	sw	a0,84(s3)
    80003320:	a891                	j	80003374 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003322:	ff45879b          	addiw	a5,a1,-12
    80003326:	873e                	mv	a4,a5
    80003328:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    8000332a:	0ff00793          	li	a5,255
    8000332e:	06e7e763          	bltu	a5,a4,8000339c <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80003332:	08452483          	lw	s1,132(a0)
    80003336:	e891                	bnez	s1,8000334a <bmap+0x60>
      addr = balloc(ip->dev);
    80003338:	4108                	lw	a0,0(a0)
    8000333a:	eabff0ef          	jal	800031e4 <balloc>
    8000333e:	84aa                	mv	s1,a0
      if (addr == 0)
    80003340:	c915                	beqz	a0,80003374 <bmap+0x8a>
    80003342:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003344:	08a92223          	sw	a0,132(s2)
    80003348:	a011                	j	8000334c <bmap+0x62>
    8000334a:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    8000334c:	85a6                	mv	a1,s1
    8000334e:	00092503          	lw	a0,0(s2)
    80003352:	c33ff0ef          	jal	80002f84 <bread>
    80003356:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    80003358:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    8000335c:	02099713          	slli	a4,s3,0x20
    80003360:	01e75593          	srli	a1,a4,0x1e
    80003364:	97ae                	add	a5,a5,a1
    80003366:	89be                	mv	s3,a5
    80003368:	4384                	lw	s1,0(a5)
    8000336a:	cc89                	beqz	s1,80003384 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    8000336c:	8552                	mv	a0,s4
    8000336e:	d1fff0ef          	jal	8000308c <brelse>
    return addr;
    80003372:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003374:	8526                	mv	a0,s1
    80003376:	70a2                	ld	ra,40(sp)
    80003378:	7402                	ld	s0,32(sp)
    8000337a:	64e2                	ld	s1,24(sp)
    8000337c:	6942                	ld	s2,16(sp)
    8000337e:	69a2                	ld	s3,8(sp)
    80003380:	6145                	addi	sp,sp,48
    80003382:	8082                	ret
      addr = balloc(ip->dev);
    80003384:	00092503          	lw	a0,0(s2)
    80003388:	e5dff0ef          	jal	800031e4 <balloc>
    8000338c:	84aa                	mv	s1,a0
      if (addr) {
    8000338e:	dd79                	beqz	a0,8000336c <bmap+0x82>
        a[bn] = addr;
    80003390:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    80003394:	8552                	mv	a0,s4
    80003396:	735000ef          	jal	800042ca <log_write>
    8000339a:	bfc9                	j	8000336c <bmap+0x82>
    8000339c:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    8000339e:	00005517          	auipc	a0,0x5
    800033a2:	08250513          	addi	a0,a0,130 # 80008420 <etext+0x420>
    800033a6:	cb0fd0ef          	jal	80000856 <panic>

00000000800033aa <iget>:
{
    800033aa:	7179                	addi	sp,sp,-48
    800033ac:	f406                	sd	ra,40(sp)
    800033ae:	f022                	sd	s0,32(sp)
    800033b0:	ec26                	sd	s1,24(sp)
    800033b2:	e84a                	sd	s2,16(sp)
    800033b4:	e44e                	sd	s3,8(sp)
    800033b6:	e052                	sd	s4,0(sp)
    800033b8:	1800                	addi	s0,sp,48
    800033ba:	892a                	mv	s2,a0
    800033bc:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800033be:	00020517          	auipc	a0,0x20
    800033c2:	da250513          	addi	a0,a0,-606 # 80023160 <itable>
    800033c6:	885fd0ef          	jal	80000c4a <acquire>
  empty = 0;
    800033ca:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800033cc:	00020497          	auipc	s1,0x20
    800033d0:	dac48493          	addi	s1,s1,-596 # 80023178 <itable+0x18>
    800033d4:	00022697          	auipc	a3,0x22
    800033d8:	83468693          	addi	a3,a3,-1996 # 80024c08 <log>
    800033dc:	a809                	j	800033ee <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    800033de:	e781                	bnez	a5,800033e6 <iget+0x3c>
    800033e0:	00099363          	bnez	s3,800033e6 <iget+0x3c>
      empty = ip;
    800033e4:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800033e6:	08848493          	addi	s1,s1,136
    800033ea:	02d48563          	beq	s1,a3,80003414 <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    800033ee:	449c                	lw	a5,8(s1)
    800033f0:	fef057e3          	blez	a5,800033de <iget+0x34>
    800033f4:	4098                	lw	a4,0(s1)
    800033f6:	ff2718e3          	bne	a4,s2,800033e6 <iget+0x3c>
    800033fa:	40d8                	lw	a4,4(s1)
    800033fc:	ff4715e3          	bne	a4,s4,800033e6 <iget+0x3c>
      ip->ref++;
    80003400:	2785                	addiw	a5,a5,1
    80003402:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003404:	00020517          	auipc	a0,0x20
    80003408:	d5c50513          	addi	a0,a0,-676 # 80023160 <itable>
    8000340c:	8c7fd0ef          	jal	80000cd2 <release>
      return ip;
    80003410:	89a6                	mv	s3,s1
    80003412:	a015                	j	80003436 <iget+0x8c>
  if (empty == 0)
    80003414:	02098a63          	beqz	s3,80003448 <iget+0x9e>
  ip->dev = dev;
    80003418:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    8000341c:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    80003420:	4785                	li	a5,1
    80003422:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    80003426:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    8000342a:	00020517          	auipc	a0,0x20
    8000342e:	d3650513          	addi	a0,a0,-714 # 80023160 <itable>
    80003432:	8a1fd0ef          	jal	80000cd2 <release>
}
    80003436:	854e                	mv	a0,s3
    80003438:	70a2                	ld	ra,40(sp)
    8000343a:	7402                	ld	s0,32(sp)
    8000343c:	64e2                	ld	s1,24(sp)
    8000343e:	6942                	ld	s2,16(sp)
    80003440:	69a2                	ld	s3,8(sp)
    80003442:	6a02                	ld	s4,0(sp)
    80003444:	6145                	addi	sp,sp,48
    80003446:	8082                	ret
    panic("iget: no inodes");
    80003448:	00005517          	auipc	a0,0x5
    8000344c:	ff050513          	addi	a0,a0,-16 # 80008438 <etext+0x438>
    80003450:	c06fd0ef          	jal	80000856 <panic>

0000000080003454 <iinit>:
{
    80003454:	7179                	addi	sp,sp,-48
    80003456:	f406                	sd	ra,40(sp)
    80003458:	f022                	sd	s0,32(sp)
    8000345a:	ec26                	sd	s1,24(sp)
    8000345c:	e84a                	sd	s2,16(sp)
    8000345e:	e44e                	sd	s3,8(sp)
    80003460:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003462:	00005597          	auipc	a1,0x5
    80003466:	fe658593          	addi	a1,a1,-26 # 80008448 <etext+0x448>
    8000346a:	00020517          	auipc	a0,0x20
    8000346e:	cf650513          	addi	a0,a0,-778 # 80023160 <itable>
    80003472:	f58fd0ef          	jal	80000bca <initlock>
  for (i = 0; i < NINODE; i++) {
    80003476:	00020497          	auipc	s1,0x20
    8000347a:	d1248493          	addi	s1,s1,-750 # 80023188 <itable+0x28>
    8000347e:	00021997          	auipc	s3,0x21
    80003482:	79a98993          	addi	s3,s3,1946 # 80024c18 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003486:	00005917          	auipc	s2,0x5
    8000348a:	fca90913          	addi	s2,s2,-54 # 80008450 <etext+0x450>
    8000348e:	85ca                	mv	a1,s2
    80003490:	8526                	mv	a0,s1
    80003492:	771000ef          	jal	80004402 <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    80003496:	08848493          	addi	s1,s1,136
    8000349a:	ff349ae3          	bne	s1,s3,8000348e <iinit+0x3a>
}
    8000349e:	70a2                	ld	ra,40(sp)
    800034a0:	7402                	ld	s0,32(sp)
    800034a2:	64e2                	ld	s1,24(sp)
    800034a4:	6942                	ld	s2,16(sp)
    800034a6:	69a2                	ld	s3,8(sp)
    800034a8:	6145                	addi	sp,sp,48
    800034aa:	8082                	ret

00000000800034ac <ialloc>:
{
    800034ac:	7139                	addi	sp,sp,-64
    800034ae:	fc06                	sd	ra,56(sp)
    800034b0:	f822                	sd	s0,48(sp)
    800034b2:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    800034b4:	00020717          	auipc	a4,0x20
    800034b8:	c9872703          	lw	a4,-872(a4) # 8002314c <sb+0xc>
    800034bc:	4785                	li	a5,1
    800034be:	06e7f063          	bgeu	a5,a4,8000351e <ialloc+0x72>
    800034c2:	f426                	sd	s1,40(sp)
    800034c4:	f04a                	sd	s2,32(sp)
    800034c6:	ec4e                	sd	s3,24(sp)
    800034c8:	e852                	sd	s4,16(sp)
    800034ca:	e456                	sd	s5,8(sp)
    800034cc:	e05a                	sd	s6,0(sp)
    800034ce:	8aaa                	mv	s5,a0
    800034d0:	8b2e                	mv	s6,a1
    800034d2:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    800034d4:	00020a17          	auipc	s4,0x20
    800034d8:	c6ca0a13          	addi	s4,s4,-916 # 80023140 <sb>
    800034dc:	00395593          	srli	a1,s2,0x3
    800034e0:	018a2783          	lw	a5,24(s4)
    800034e4:	9dbd                	addw	a1,a1,a5
    800034e6:	8556                	mv	a0,s5
    800034e8:	a9dff0ef          	jal	80002f84 <bread>
    800034ec:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    800034ee:	05850993          	addi	s3,a0,88
    800034f2:	00797793          	andi	a5,s2,7
    800034f6:	079e                	slli	a5,a5,0x7
    800034f8:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    800034fa:	00099783          	lh	a5,0(s3)
    800034fe:	cb9d                	beqz	a5,80003534 <ialloc+0x88>
    brelse(bp);
    80003500:	b8dff0ef          	jal	8000308c <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003504:	0905                	addi	s2,s2,1
    80003506:	00ca2703          	lw	a4,12(s4)
    8000350a:	0009079b          	sext.w	a5,s2
    8000350e:	fce7e7e3          	bltu	a5,a4,800034dc <ialloc+0x30>
    80003512:	74a2                	ld	s1,40(sp)
    80003514:	7902                	ld	s2,32(sp)
    80003516:	69e2                	ld	s3,24(sp)
    80003518:	6a42                	ld	s4,16(sp)
    8000351a:	6aa2                	ld	s5,8(sp)
    8000351c:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    8000351e:	00005517          	auipc	a0,0x5
    80003522:	f3a50513          	addi	a0,a0,-198 # 80008458 <etext+0x458>
    80003526:	806fd0ef          	jal	8000052c <printk>
  return 0;
    8000352a:	4501                	li	a0,0
}
    8000352c:	70e2                	ld	ra,56(sp)
    8000352e:	7442                	ld	s0,48(sp)
    80003530:	6121                	addi	sp,sp,64
    80003532:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003534:	08000613          	li	a2,128
    80003538:	4581                	li	a1,0
    8000353a:	854e                	mv	a0,s3
    8000353c:	fcefd0ef          	jal	80000d0a <memset>
      dip->type = type;
    80003540:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80003544:	8526                	mv	a0,s1
    80003546:	585000ef          	jal	800042ca <log_write>
      brelse(bp);
    8000354a:	8526                	mv	a0,s1
    8000354c:	b41ff0ef          	jal	8000308c <brelse>
      return iget(dev, inum);
    80003550:	0009059b          	sext.w	a1,s2
    80003554:	8556                	mv	a0,s5
    80003556:	e55ff0ef          	jal	800033aa <iget>
    8000355a:	74a2                	ld	s1,40(sp)
    8000355c:	7902                	ld	s2,32(sp)
    8000355e:	69e2                	ld	s3,24(sp)
    80003560:	6a42                	ld	s4,16(sp)
    80003562:	6aa2                	ld	s5,8(sp)
    80003564:	6b02                	ld	s6,0(sp)
    80003566:	b7d9                	j	8000352c <ialloc+0x80>

0000000080003568 <iupdate>:
{
    80003568:	1101                	addi	sp,sp,-32
    8000356a:	ec06                	sd	ra,24(sp)
    8000356c:	e822                	sd	s0,16(sp)
    8000356e:	e426                	sd	s1,8(sp)
    80003570:	e04a                	sd	s2,0(sp)
    80003572:	1000                	addi	s0,sp,32
    80003574:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003576:	415c                	lw	a5,4(a0)
    80003578:	0037d79b          	srliw	a5,a5,0x3
    8000357c:	00020597          	auipc	a1,0x20
    80003580:	bdc5a583          	lw	a1,-1060(a1) # 80023158 <sb+0x18>
    80003584:	9dbd                	addw	a1,a1,a5
    80003586:	4108                	lw	a0,0(a0)
    80003588:	9fdff0ef          	jal	80002f84 <bread>
    8000358c:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000358e:	05850793          	addi	a5,a0,88
    80003592:	40d8                	lw	a4,4(s1)
    80003594:	8b1d                	andi	a4,a4,7
    80003596:	071e                	slli	a4,a4,0x7
    80003598:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    8000359a:	04449703          	lh	a4,68(s1)
    8000359e:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800035a2:	04649703          	lh	a4,70(s1)
    800035a6:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800035aa:	04849703          	lh	a4,72(s1)
    800035ae:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800035b2:	04a49703          	lh	a4,74(s1)
    800035b6:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800035ba:	44f8                	lw	a4,76(s1)
    800035bc:	c798                	sw	a4,8(a5)
  dip->uid = ip->uid;
    800035be:	05049703          	lh	a4,80(s1)
    800035c2:	00e79623          	sh	a4,12(a5)
  dip->mode = ip->mode;
    800035c6:	05249703          	lh	a4,82(s1)
    800035ca:	00e79723          	sh	a4,14(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800035ce:	03400613          	li	a2,52
    800035d2:	05448593          	addi	a1,s1,84
    800035d6:	01078513          	addi	a0,a5,16
    800035da:	f90fd0ef          	jal	80000d6a <memmove>
  log_write(bp);
    800035de:	854a                	mv	a0,s2
    800035e0:	4eb000ef          	jal	800042ca <log_write>
  brelse(bp);
    800035e4:	854a                	mv	a0,s2
    800035e6:	aa7ff0ef          	jal	8000308c <brelse>
}
    800035ea:	60e2                	ld	ra,24(sp)
    800035ec:	6442                	ld	s0,16(sp)
    800035ee:	64a2                	ld	s1,8(sp)
    800035f0:	6902                	ld	s2,0(sp)
    800035f2:	6105                	addi	sp,sp,32
    800035f4:	8082                	ret

00000000800035f6 <idup>:
{
    800035f6:	1101                	addi	sp,sp,-32
    800035f8:	ec06                	sd	ra,24(sp)
    800035fa:	e822                	sd	s0,16(sp)
    800035fc:	e426                	sd	s1,8(sp)
    800035fe:	1000                	addi	s0,sp,32
    80003600:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003602:	00020517          	auipc	a0,0x20
    80003606:	b5e50513          	addi	a0,a0,-1186 # 80023160 <itable>
    8000360a:	e40fd0ef          	jal	80000c4a <acquire>
  ip->ref++;
    8000360e:	449c                	lw	a5,8(s1)
    80003610:	2785                	addiw	a5,a5,1
    80003612:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003614:	00020517          	auipc	a0,0x20
    80003618:	b4c50513          	addi	a0,a0,-1204 # 80023160 <itable>
    8000361c:	eb6fd0ef          	jal	80000cd2 <release>
}
    80003620:	8526                	mv	a0,s1
    80003622:	60e2                	ld	ra,24(sp)
    80003624:	6442                	ld	s0,16(sp)
    80003626:	64a2                	ld	s1,8(sp)
    80003628:	6105                	addi	sp,sp,32
    8000362a:	8082                	ret

000000008000362c <ilock>:
{
    8000362c:	1101                	addi	sp,sp,-32
    8000362e:	ec06                	sd	ra,24(sp)
    80003630:	e822                	sd	s0,16(sp)
    80003632:	e426                	sd	s1,8(sp)
    80003634:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    80003636:	cd19                	beqz	a0,80003654 <ilock+0x28>
    80003638:	84aa                	mv	s1,a0
    8000363a:	451c                	lw	a5,8(a0)
    8000363c:	00f05c63          	blez	a5,80003654 <ilock+0x28>
  acquiresleep(&ip->lock);
    80003640:	0541                	addi	a0,a0,16
    80003642:	5f7000ef          	jal	80004438 <acquiresleep>
  if (ip->valid == 0) {
    80003646:	40bc                	lw	a5,64(s1)
    80003648:	cf89                	beqz	a5,80003662 <ilock+0x36>
}
    8000364a:	60e2                	ld	ra,24(sp)
    8000364c:	6442                	ld	s0,16(sp)
    8000364e:	64a2                	ld	s1,8(sp)
    80003650:	6105                	addi	sp,sp,32
    80003652:	8082                	ret
    80003654:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003656:	00005517          	auipc	a0,0x5
    8000365a:	e1a50513          	addi	a0,a0,-486 # 80008470 <etext+0x470>
    8000365e:	9f8fd0ef          	jal	80000856 <panic>
    80003662:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003664:	40dc                	lw	a5,4(s1)
    80003666:	0037d79b          	srliw	a5,a5,0x3
    8000366a:	00020597          	auipc	a1,0x20
    8000366e:	aee5a583          	lw	a1,-1298(a1) # 80023158 <sb+0x18>
    80003672:	9dbd                	addw	a1,a1,a5
    80003674:	4088                	lw	a0,0(s1)
    80003676:	90fff0ef          	jal	80002f84 <bread>
    8000367a:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000367c:	05850593          	addi	a1,a0,88
    80003680:	40dc                	lw	a5,4(s1)
    80003682:	8b9d                	andi	a5,a5,7
    80003684:	079e                	slli	a5,a5,0x7
    80003686:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003688:	00059783          	lh	a5,0(a1)
    8000368c:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003690:	00259783          	lh	a5,2(a1)
    80003694:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003698:	00459783          	lh	a5,4(a1)
    8000369c:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800036a0:	00659783          	lh	a5,6(a1)
    800036a4:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800036a8:	459c                	lw	a5,8(a1)
    800036aa:	c4fc                	sw	a5,76(s1)
    ip->uid = dip->uid;
    800036ac:	00c59783          	lh	a5,12(a1)
    800036b0:	04f49823          	sh	a5,80(s1)
    ip->mode = dip->mode;
    800036b4:	00e59783          	lh	a5,14(a1)
    800036b8:	04f49923          	sh	a5,82(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800036bc:	03400613          	li	a2,52
    800036c0:	05c1                	addi	a1,a1,16
    800036c2:	05448513          	addi	a0,s1,84
    800036c6:	ea4fd0ef          	jal	80000d6a <memmove>
    brelse(bp);
    800036ca:	854a                	mv	a0,s2
    800036cc:	9c1ff0ef          	jal	8000308c <brelse>
    ip->valid = 1;
    800036d0:	4785                	li	a5,1
    800036d2:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    800036d4:	04449783          	lh	a5,68(s1)
    800036d8:	c399                	beqz	a5,800036de <ilock+0xb2>
    800036da:	6902                	ld	s2,0(sp)
    800036dc:	b7bd                	j	8000364a <ilock+0x1e>
      panic("ilock: no type");
    800036de:	00005517          	auipc	a0,0x5
    800036e2:	d9a50513          	addi	a0,a0,-614 # 80008478 <etext+0x478>
    800036e6:	970fd0ef          	jal	80000856 <panic>

00000000800036ea <iunlock>:
{
    800036ea:	1101                	addi	sp,sp,-32
    800036ec:	ec06                	sd	ra,24(sp)
    800036ee:	e822                	sd	s0,16(sp)
    800036f0:	e426                	sd	s1,8(sp)
    800036f2:	e04a                	sd	s2,0(sp)
    800036f4:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800036f6:	c505                	beqz	a0,8000371e <iunlock+0x34>
    800036f8:	84aa                	mv	s1,a0
    800036fa:	01050913          	addi	s2,a0,16
    800036fe:	854a                	mv	a0,s2
    80003700:	5c5000ef          	jal	800044c4 <holdingsleep>
    80003704:	cd09                	beqz	a0,8000371e <iunlock+0x34>
    80003706:	449c                	lw	a5,8(s1)
    80003708:	00f05b63          	blez	a5,8000371e <iunlock+0x34>
  releasesleep(&ip->lock);
    8000370c:	854a                	mv	a0,s2
    8000370e:	57f000ef          	jal	8000448c <releasesleep>
}
    80003712:	60e2                	ld	ra,24(sp)
    80003714:	6442                	ld	s0,16(sp)
    80003716:	64a2                	ld	s1,8(sp)
    80003718:	6902                	ld	s2,0(sp)
    8000371a:	6105                	addi	sp,sp,32
    8000371c:	8082                	ret
    panic("iunlock");
    8000371e:	00005517          	auipc	a0,0x5
    80003722:	d6a50513          	addi	a0,a0,-662 # 80008488 <etext+0x488>
    80003726:	930fd0ef          	jal	80000856 <panic>

000000008000372a <check_perm>:
{
    8000372a:	1101                	addi	sp,sp,-32
    8000372c:	ec06                	sd	ra,24(sp)
    8000372e:	e822                	sd	s0,16(sp)
    80003730:	e426                	sd	s1,8(sp)
    80003732:	e04a                	sd	s2,0(sp)
    80003734:	1000                	addi	s0,sp,32
    80003736:	892a                	mv	s2,a0
    80003738:	84ae                	mv	s1,a1
  struct proc *p = myproc();
    8000373a:	a30fe0ef          	jal	8000196a <myproc>
  if (p == 0)
    8000373e:	cd0d                	beqz	a0,80003778 <check_perm+0x4e>
  if (p->uid == 0) {
    80003740:	1a852783          	lw	a5,424(a0)
    80003744:	ef89                	bnez	a5,8000375e <check_perm+0x34>
    if (mask & PERM_EXEC) {
    80003746:	0014f513          	andi	a0,s1,1
    8000374a:	c51d                	beqz	a0,80003778 <check_perm+0x4e>
      if ((ip->mode & 0111) == 0)
    8000374c:	05295503          	lhu	a0,82(s2)
    80003750:	04957513          	andi	a0,a0,73
    80003754:	00153513          	seqz	a0,a0
    80003758:	40a0053b          	negw	a0,a0
    8000375c:	a831                	j	80003778 <check_perm+0x4e>
  if (p->uid == ip->uid) {
    8000375e:	05091703          	lh	a4,80(s2)
    80003762:	02f70163          	beq	a4,a5,80003784 <check_perm+0x5a>
    effective_bits = ip->mode & 07;
    80003766:	05295503          	lhu	a0,82(s2)
    8000376a:	891d                	andi	a0,a0,7
  if ((effective_bits & mask) == mask)
    8000376c:	8d65                	and	a0,a0,s1
    8000376e:	8d05                	sub	a0,a0,s1
    80003770:	00a03533          	snez	a0,a0
    80003774:	40a0053b          	negw	a0,a0
}
    80003778:	60e2                	ld	ra,24(sp)
    8000377a:	6442                	ld	s0,16(sp)
    8000377c:	64a2                	ld	s1,8(sp)
    8000377e:	6902                	ld	s2,0(sp)
    80003780:	6105                	addi	sp,sp,32
    80003782:	8082                	ret
    effective_bits = (ip->mode >> 6) & 07;
    80003784:	05291503          	lh	a0,82(s2)
    80003788:	03751793          	slli	a5,a0,0x37
    8000378c:	03d7d513          	srli	a0,a5,0x3d
    80003790:	bff1                	j	8000376c <check_perm+0x42>

0000000080003792 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003792:	7179                	addi	sp,sp,-48
    80003794:	f406                	sd	ra,40(sp)
    80003796:	f022                	sd	s0,32(sp)
    80003798:	ec26                	sd	s1,24(sp)
    8000379a:	e84a                	sd	s2,16(sp)
    8000379c:	e44e                	sd	s3,8(sp)
    8000379e:	1800                	addi	s0,sp,48
    800037a0:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    800037a2:	05450493          	addi	s1,a0,84
    800037a6:	08450913          	addi	s2,a0,132
    800037aa:	a021                	j	800037b2 <itrunc+0x20>
    800037ac:	0491                	addi	s1,s1,4
    800037ae:	01248b63          	beq	s1,s2,800037c4 <itrunc+0x32>
    if (ip->addrs[i]) {
    800037b2:	408c                	lw	a1,0(s1)
    800037b4:	dde5                	beqz	a1,800037ac <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800037b6:	0009a503          	lw	a0,0(s3)
    800037ba:	9bfff0ef          	jal	80003178 <bfree>
      ip->addrs[i] = 0;
    800037be:	0004a023          	sw	zero,0(s1)
    800037c2:	b7ed                	j	800037ac <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    800037c4:	0849a583          	lw	a1,132(s3)
    800037c8:	ed89                	bnez	a1,800037e2 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800037ca:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    800037ce:	854e                	mv	a0,s3
    800037d0:	d99ff0ef          	jal	80003568 <iupdate>
}
    800037d4:	70a2                	ld	ra,40(sp)
    800037d6:	7402                	ld	s0,32(sp)
    800037d8:	64e2                	ld	s1,24(sp)
    800037da:	6942                	ld	s2,16(sp)
    800037dc:	69a2                	ld	s3,8(sp)
    800037de:	6145                	addi	sp,sp,48
    800037e0:	8082                	ret
    800037e2:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    800037e4:	0009a503          	lw	a0,0(s3)
    800037e8:	f9cff0ef          	jal	80002f84 <bread>
    800037ec:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    800037ee:	05850493          	addi	s1,a0,88
    800037f2:	45850913          	addi	s2,a0,1112
    800037f6:	a021                	j	800037fe <itrunc+0x6c>
    800037f8:	0491                	addi	s1,s1,4
    800037fa:	01248963          	beq	s1,s2,8000380c <itrunc+0x7a>
      if (a[j])
    800037fe:	408c                	lw	a1,0(s1)
    80003800:	dde5                	beqz	a1,800037f8 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003802:	0009a503          	lw	a0,0(s3)
    80003806:	973ff0ef          	jal	80003178 <bfree>
    8000380a:	b7fd                	j	800037f8 <itrunc+0x66>
    brelse(bp);
    8000380c:	8552                	mv	a0,s4
    8000380e:	87fff0ef          	jal	8000308c <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003812:	0849a583          	lw	a1,132(s3)
    80003816:	0009a503          	lw	a0,0(s3)
    8000381a:	95fff0ef          	jal	80003178 <bfree>
    ip->addrs[NDIRECT] = 0;
    8000381e:	0809a223          	sw	zero,132(s3)
    80003822:	6a02                	ld	s4,0(sp)
    80003824:	b75d                	j	800037ca <itrunc+0x38>

0000000080003826 <iput>:
{
    80003826:	7179                	addi	sp,sp,-48
    80003828:	f406                	sd	ra,40(sp)
    8000382a:	f022                	sd	s0,32(sp)
    8000382c:	ec26                	sd	s1,24(sp)
    8000382e:	1800                	addi	s0,sp,48
    80003830:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003832:	00020517          	auipc	a0,0x20
    80003836:	92e50513          	addi	a0,a0,-1746 # 80023160 <itable>
    8000383a:	c10fd0ef          	jal	80000c4a <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    8000383e:	449c                	lw	a5,8(s1)
    80003840:	4705                	li	a4,1
    80003842:	00e78f63          	beq	a5,a4,80003860 <iput+0x3a>
  ip->ref--;
    80003846:	37fd                	addiw	a5,a5,-1
    80003848:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000384a:	00020517          	auipc	a0,0x20
    8000384e:	91650513          	addi	a0,a0,-1770 # 80023160 <itable>
    80003852:	c80fd0ef          	jal	80000cd2 <release>
}
    80003856:	70a2                	ld	ra,40(sp)
    80003858:	7402                	ld	s0,32(sp)
    8000385a:	64e2                	ld	s1,24(sp)
    8000385c:	6145                	addi	sp,sp,48
    8000385e:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003860:	40b8                	lw	a4,64(s1)
    80003862:	d375                	beqz	a4,80003846 <iput+0x20>
    80003864:	e84a                	sd	s2,16(sp)
    80003866:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    80003868:	0004aa03          	lw	s4,0(s1)
    8000386c:	0044a903          	lw	s2,4(s1)
  if (last) {
    80003870:	04a49703          	lh	a4,74(s1)
    80003874:	ef3d                	bnez	a4,800038f2 <iput+0xcc>
    80003876:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    80003878:	01048793          	addi	a5,s1,16
    8000387c:	89be                	mv	s3,a5
    8000387e:	853e                	mv	a0,a5
    80003880:	3b9000ef          	jal	80004438 <acquiresleep>
    release(&itable.lock);
    80003884:	00020517          	auipc	a0,0x20
    80003888:	8dc50513          	addi	a0,a0,-1828 # 80023160 <itable>
    8000388c:	c46fd0ef          	jal	80000cd2 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    80003890:	8526                	mv	a0,s1
    80003892:	f01ff0ef          	jal	80003792 <itrunc>
    ip->valid = 0;
    80003896:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    8000389a:	854e                	mv	a0,s3
    8000389c:	3f1000ef          	jal	8000448c <releasesleep>
    acquire(&itable.lock);
    800038a0:	00020517          	auipc	a0,0x20
    800038a4:	8c050513          	addi	a0,a0,-1856 # 80023160 <itable>
    800038a8:	ba2fd0ef          	jal	80000c4a <acquire>
  ip->ref--;
    800038ac:	449c                	lw	a5,8(s1)
    800038ae:	37fd                	addiw	a5,a5,-1
    800038b0:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800038b2:	00020517          	auipc	a0,0x20
    800038b6:	8ae50513          	addi	a0,a0,-1874 # 80023160 <itable>
    800038ba:	c18fd0ef          	jal	80000cd2 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800038be:	0039579b          	srliw	a5,s2,0x3
    800038c2:	00020597          	auipc	a1,0x20
    800038c6:	8965a583          	lw	a1,-1898(a1) # 80023158 <sb+0x18>
    800038ca:	9dbd                	addw	a1,a1,a5
    800038cc:	8552                	mv	a0,s4
    800038ce:	eb6ff0ef          	jal	80002f84 <bread>
    800038d2:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800038d4:	00797793          	andi	a5,s2,7
  dip->type = 0;
    800038d8:	079e                	slli	a5,a5,0x7
    800038da:	97aa                	add	a5,a5,a0
    800038dc:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    800038e0:	1eb000ef          	jal	800042ca <log_write>
  brelse(bp);
    800038e4:	8526                	mv	a0,s1
    800038e6:	fa6ff0ef          	jal	8000308c <brelse>
}
    800038ea:	6942                	ld	s2,16(sp)
    800038ec:	69a2                	ld	s3,8(sp)
    800038ee:	6a02                	ld	s4,0(sp)
    800038f0:	b79d                	j	80003856 <iput+0x30>
    800038f2:	6942                	ld	s2,16(sp)
    800038f4:	6a02                	ld	s4,0(sp)
    800038f6:	bf81                	j	80003846 <iput+0x20>

00000000800038f8 <iunlockput>:
{
    800038f8:	1101                	addi	sp,sp,-32
    800038fa:	ec06                	sd	ra,24(sp)
    800038fc:	e822                	sd	s0,16(sp)
    800038fe:	e426                	sd	s1,8(sp)
    80003900:	1000                	addi	s0,sp,32
    80003902:	84aa                	mv	s1,a0
  iunlock(ip);
    80003904:	de7ff0ef          	jal	800036ea <iunlock>
  iput(ip);
    80003908:	8526                	mv	a0,s1
    8000390a:	f1dff0ef          	jal	80003826 <iput>
}
    8000390e:	60e2                	ld	ra,24(sp)
    80003910:	6442                	ld	s0,16(sp)
    80003912:	64a2                	ld	s1,8(sp)
    80003914:	6105                	addi	sp,sp,32
    80003916:	8082                	ret

0000000080003918 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003918:	00020717          	auipc	a4,0x20
    8000391c:	83472703          	lw	a4,-1996(a4) # 8002314c <sb+0xc>
    80003920:	4785                	li	a5,1
    80003922:	0ae7fe63          	bgeu	a5,a4,800039de <ireclaim+0xc6>
{
    80003926:	7139                	addi	sp,sp,-64
    80003928:	fc06                	sd	ra,56(sp)
    8000392a:	f822                	sd	s0,48(sp)
    8000392c:	f426                	sd	s1,40(sp)
    8000392e:	f04a                	sd	s2,32(sp)
    80003930:	ec4e                	sd	s3,24(sp)
    80003932:	e852                	sd	s4,16(sp)
    80003934:	e456                	sd	s5,8(sp)
    80003936:	e05a                	sd	s6,0(sp)
    80003938:	0080                	addi	s0,sp,64
    8000393a:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000393c:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000393e:	00020a17          	auipc	s4,0x20
    80003942:	802a0a13          	addi	s4,s4,-2046 # 80023140 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    80003946:	00005b17          	auipc	s6,0x5
    8000394a:	b4ab0b13          	addi	s6,s6,-1206 # 80008490 <etext+0x490>
    8000394e:	a099                	j	80003994 <ireclaim+0x7c>
    80003950:	85ce                	mv	a1,s3
    80003952:	855a                	mv	a0,s6
    80003954:	bd9fc0ef          	jal	8000052c <printk>
      ip = iget(dev, inum);
    80003958:	85ce                	mv	a1,s3
    8000395a:	8556                	mv	a0,s5
    8000395c:	a4fff0ef          	jal	800033aa <iget>
    80003960:	89aa                	mv	s3,a0
    brelse(bp);
    80003962:	854a                	mv	a0,s2
    80003964:	f28ff0ef          	jal	8000308c <brelse>
    if (ip) {
    80003968:	00098f63          	beqz	s3,80003986 <ireclaim+0x6e>
      begin_op();
    8000396c:	7b0000ef          	jal	8000411c <begin_op>
      ilock(ip);
    80003970:	854e                	mv	a0,s3
    80003972:	cbbff0ef          	jal	8000362c <ilock>
      iunlock(ip);
    80003976:	854e                	mv	a0,s3
    80003978:	d73ff0ef          	jal	800036ea <iunlock>
      iput(ip);
    8000397c:	854e                	mv	a0,s3
    8000397e:	ea9ff0ef          	jal	80003826 <iput>
      end_op();
    80003982:	027000ef          	jal	800041a8 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003986:	0485                	addi	s1,s1,1
    80003988:	00ca2703          	lw	a4,12(s4)
    8000398c:	0004879b          	sext.w	a5,s1
    80003990:	02e7fd63          	bgeu	a5,a4,800039ca <ireclaim+0xb2>
    80003994:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003998:	0034d593          	srli	a1,s1,0x3
    8000399c:	018a2783          	lw	a5,24(s4)
    800039a0:	9dbd                	addw	a1,a1,a5
    800039a2:	8556                	mv	a0,s5
    800039a4:	de0ff0ef          	jal	80002f84 <bread>
    800039a8:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800039aa:	05850793          	addi	a5,a0,88
    800039ae:	0079f713          	andi	a4,s3,7
    800039b2:	071e                	slli	a4,a4,0x7
    800039b4:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    800039b6:	00079703          	lh	a4,0(a5)
    800039ba:	c701                	beqz	a4,800039c2 <ireclaim+0xaa>
    800039bc:	00679783          	lh	a5,6(a5)
    800039c0:	dbc1                	beqz	a5,80003950 <ireclaim+0x38>
    brelse(bp);
    800039c2:	854a                	mv	a0,s2
    800039c4:	ec8ff0ef          	jal	8000308c <brelse>
    if (ip) {
    800039c8:	bf7d                	j	80003986 <ireclaim+0x6e>
}
    800039ca:	70e2                	ld	ra,56(sp)
    800039cc:	7442                	ld	s0,48(sp)
    800039ce:	74a2                	ld	s1,40(sp)
    800039d0:	7902                	ld	s2,32(sp)
    800039d2:	69e2                	ld	s3,24(sp)
    800039d4:	6a42                	ld	s4,16(sp)
    800039d6:	6aa2                	ld	s5,8(sp)
    800039d8:	6b02                	ld	s6,0(sp)
    800039da:	6121                	addi	sp,sp,64
    800039dc:	8082                	ret
    800039de:	8082                	ret

00000000800039e0 <fsinit>:
{
    800039e0:	1101                	addi	sp,sp,-32
    800039e2:	ec06                	sd	ra,24(sp)
    800039e4:	e822                	sd	s0,16(sp)
    800039e6:	e426                	sd	s1,8(sp)
    800039e8:	e04a                	sd	s2,0(sp)
    800039ea:	1000                	addi	s0,sp,32
    800039ec:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    800039ee:	4585                	li	a1,1
    800039f0:	d94ff0ef          	jal	80002f84 <bread>
    800039f4:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    800039f6:	02000613          	li	a2,32
    800039fa:	05850593          	addi	a1,a0,88
    800039fe:	0001f517          	auipc	a0,0x1f
    80003a02:	74250513          	addi	a0,a0,1858 # 80023140 <sb>
    80003a06:	b64fd0ef          	jal	80000d6a <memmove>
  brelse(bp);
    80003a0a:	8526                	mv	a0,s1
    80003a0c:	e80ff0ef          	jal	8000308c <brelse>
  if (sb.magic != FSMAGIC)
    80003a10:	0001f717          	auipc	a4,0x1f
    80003a14:	73072703          	lw	a4,1840(a4) # 80023140 <sb>
    80003a18:	102037b7          	lui	a5,0x10203
    80003a1c:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003a20:	02f71263          	bne	a4,a5,80003a44 <fsinit+0x64>
  initlog(dev, &sb);
    80003a24:	0001f597          	auipc	a1,0x1f
    80003a28:	71c58593          	addi	a1,a1,1820 # 80023140 <sb>
    80003a2c:	854a                	mv	a0,s2
    80003a2e:	66c000ef          	jal	8000409a <initlog>
  ireclaim(dev);
    80003a32:	854a                	mv	a0,s2
    80003a34:	ee5ff0ef          	jal	80003918 <ireclaim>
}
    80003a38:	60e2                	ld	ra,24(sp)
    80003a3a:	6442                	ld	s0,16(sp)
    80003a3c:	64a2                	ld	s1,8(sp)
    80003a3e:	6902                	ld	s2,0(sp)
    80003a40:	6105                	addi	sp,sp,32
    80003a42:	8082                	ret
    panic("invalid file system");
    80003a44:	00005517          	auipc	a0,0x5
    80003a48:	a6c50513          	addi	a0,a0,-1428 # 800084b0 <etext+0x4b0>
    80003a4c:	e0bfc0ef          	jal	80000856 <panic>

0000000080003a50 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003a50:	1141                	addi	sp,sp,-16
    80003a52:	e406                	sd	ra,8(sp)
    80003a54:	e022                	sd	s0,0(sp)
    80003a56:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003a58:	411c                	lw	a5,0(a0)
    80003a5a:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003a5c:	415c                	lw	a5,4(a0)
    80003a5e:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003a60:	04451783          	lh	a5,68(a0)
    80003a64:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003a68:	04a51783          	lh	a5,74(a0)
    80003a6c:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003a70:	04c56783          	lwu	a5,76(a0)
    80003a74:	e99c                	sd	a5,16(a1)
}
    80003a76:	60a2                	ld	ra,8(sp)
    80003a78:	6402                	ld	s0,0(sp)
    80003a7a:	0141                	addi	sp,sp,16
    80003a7c:	8082                	ret

0000000080003a7e <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003a7e:	457c                	lw	a5,76(a0)
    80003a80:	0ed7e663          	bltu	a5,a3,80003b6c <readi+0xee>
{
    80003a84:	7159                	addi	sp,sp,-112
    80003a86:	f486                	sd	ra,104(sp)
    80003a88:	f0a2                	sd	s0,96(sp)
    80003a8a:	eca6                	sd	s1,88(sp)
    80003a8c:	e0d2                	sd	s4,64(sp)
    80003a8e:	fc56                	sd	s5,56(sp)
    80003a90:	f85a                	sd	s6,48(sp)
    80003a92:	f45e                	sd	s7,40(sp)
    80003a94:	1880                	addi	s0,sp,112
    80003a96:	8b2a                	mv	s6,a0
    80003a98:	8bae                	mv	s7,a1
    80003a9a:	8a32                	mv	s4,a2
    80003a9c:	84b6                	mv	s1,a3
    80003a9e:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003aa0:	9f35                	addw	a4,a4,a3
    return 0;
    80003aa2:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003aa4:	0ad76b63          	bltu	a4,a3,80003b5a <readi+0xdc>
    80003aa8:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80003aaa:	00e7f463          	bgeu	a5,a4,80003ab2 <readi+0x34>
    n = ip->size - off;
    80003aae:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003ab2:	080a8b63          	beqz	s5,80003b48 <readi+0xca>
    80003ab6:	e8ca                	sd	s2,80(sp)
    80003ab8:	f062                	sd	s8,32(sp)
    80003aba:	ec66                	sd	s9,24(sp)
    80003abc:	e86a                	sd	s10,16(sp)
    80003abe:	e46e                	sd	s11,8(sp)
    80003ac0:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003ac2:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003ac6:	5c7d                	li	s8,-1
    80003ac8:	a80d                	j	80003afa <readi+0x7c>
    80003aca:	020d1d93          	slli	s11,s10,0x20
    80003ace:	020ddd93          	srli	s11,s11,0x20
    80003ad2:	05890613          	addi	a2,s2,88
    80003ad6:	86ee                	mv	a3,s11
    80003ad8:	963e                	add	a2,a2,a5
    80003ada:	85d2                	mv	a1,s4
    80003adc:	855e                	mv	a0,s7
    80003ade:	8b1fe0ef          	jal	8000238e <either_copyout>
    80003ae2:	05850363          	beq	a0,s8,80003b28 <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003ae6:	854a                	mv	a0,s2
    80003ae8:	da4ff0ef          	jal	8000308c <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003aec:	013d09bb          	addw	s3,s10,s3
    80003af0:	009d04bb          	addw	s1,s10,s1
    80003af4:	9a6e                	add	s4,s4,s11
    80003af6:	0559f363          	bgeu	s3,s5,80003b3c <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80003afa:	00a4d59b          	srliw	a1,s1,0xa
    80003afe:	855a                	mv	a0,s6
    80003b00:	feaff0ef          	jal	800032ea <bmap>
    80003b04:	85aa                	mv	a1,a0
    if (addr == 0)
    80003b06:	c139                	beqz	a0,80003b4c <readi+0xce>
    bp = bread(ip->dev, addr);
    80003b08:	000b2503          	lw	a0,0(s6)
    80003b0c:	c78ff0ef          	jal	80002f84 <bread>
    80003b10:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003b12:	3ff4f793          	andi	a5,s1,1023
    80003b16:	40fc873b          	subw	a4,s9,a5
    80003b1a:	413a86bb          	subw	a3,s5,s3
    80003b1e:	8d3a                	mv	s10,a4
    80003b20:	fae6f5e3          	bgeu	a3,a4,80003aca <readi+0x4c>
    80003b24:	8d36                	mv	s10,a3
    80003b26:	b755                	j	80003aca <readi+0x4c>
      brelse(bp);
    80003b28:	854a                	mv	a0,s2
    80003b2a:	d62ff0ef          	jal	8000308c <brelse>
      tot = -1;
    80003b2e:	59fd                	li	s3,-1
      break;
    80003b30:	6946                	ld	s2,80(sp)
    80003b32:	7c02                	ld	s8,32(sp)
    80003b34:	6ce2                	ld	s9,24(sp)
    80003b36:	6d42                	ld	s10,16(sp)
    80003b38:	6da2                	ld	s11,8(sp)
    80003b3a:	a831                	j	80003b56 <readi+0xd8>
    80003b3c:	6946                	ld	s2,80(sp)
    80003b3e:	7c02                	ld	s8,32(sp)
    80003b40:	6ce2                	ld	s9,24(sp)
    80003b42:	6d42                	ld	s10,16(sp)
    80003b44:	6da2                	ld	s11,8(sp)
    80003b46:	a801                	j	80003b56 <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003b48:	89d6                	mv	s3,s5
    80003b4a:	a031                	j	80003b56 <readi+0xd8>
    80003b4c:	6946                	ld	s2,80(sp)
    80003b4e:	7c02                	ld	s8,32(sp)
    80003b50:	6ce2                	ld	s9,24(sp)
    80003b52:	6d42                	ld	s10,16(sp)
    80003b54:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003b56:	854e                	mv	a0,s3
    80003b58:	69a6                	ld	s3,72(sp)
}
    80003b5a:	70a6                	ld	ra,104(sp)
    80003b5c:	7406                	ld	s0,96(sp)
    80003b5e:	64e6                	ld	s1,88(sp)
    80003b60:	6a06                	ld	s4,64(sp)
    80003b62:	7ae2                	ld	s5,56(sp)
    80003b64:	7b42                	ld	s6,48(sp)
    80003b66:	7ba2                	ld	s7,40(sp)
    80003b68:	6165                	addi	sp,sp,112
    80003b6a:	8082                	ret
    return 0;
    80003b6c:	4501                	li	a0,0
}
    80003b6e:	8082                	ret

0000000080003b70 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003b70:	457c                	lw	a5,76(a0)
    80003b72:	0ed7ee63          	bltu	a5,a3,80003c6e <writei+0xfe>
{
    80003b76:	7159                	addi	sp,sp,-112
    80003b78:	f486                	sd	ra,104(sp)
    80003b7a:	f0a2                	sd	s0,96(sp)
    80003b7c:	e8ca                	sd	s2,80(sp)
    80003b7e:	e0d2                	sd	s4,64(sp)
    80003b80:	fc56                	sd	s5,56(sp)
    80003b82:	f85a                	sd	s6,48(sp)
    80003b84:	f45e                	sd	s7,40(sp)
    80003b86:	1880                	addi	s0,sp,112
    80003b88:	8aaa                	mv	s5,a0
    80003b8a:	8bae                	mv	s7,a1
    80003b8c:	8a32                	mv	s4,a2
    80003b8e:	8936                	mv	s2,a3
    80003b90:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003b92:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003b96:	00043737          	lui	a4,0x43
    80003b9a:	0cf76c63          	bltu	a4,a5,80003c72 <writei+0x102>
    80003b9e:	0cd7ea63          	bltu	a5,a3,80003c72 <writei+0x102>
    80003ba2:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003ba4:	0a0b0d63          	beqz	s6,80003c5e <writei+0xee>
    80003ba8:	eca6                	sd	s1,88(sp)
    80003baa:	f062                	sd	s8,32(sp)
    80003bac:	ec66                	sd	s9,24(sp)
    80003bae:	e86a                	sd	s10,16(sp)
    80003bb0:	e46e                	sd	s11,8(sp)
    80003bb2:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003bb4:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003bb8:	5c7d                	li	s8,-1
    80003bba:	a825                	j	80003bf2 <writei+0x82>
    80003bbc:	020d1d93          	slli	s11,s10,0x20
    80003bc0:	020ddd93          	srli	s11,s11,0x20
    80003bc4:	05848513          	addi	a0,s1,88
    80003bc8:	86ee                	mv	a3,s11
    80003bca:	8652                	mv	a2,s4
    80003bcc:	85de                	mv	a1,s7
    80003bce:	953e                	add	a0,a0,a5
    80003bd0:	80bfe0ef          	jal	800023da <either_copyin>
    80003bd4:	05850663          	beq	a0,s8,80003c20 <writei+0xb0>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003bd8:	8526                	mv	a0,s1
    80003bda:	6f0000ef          	jal	800042ca <log_write>
    brelse(bp);
    80003bde:	8526                	mv	a0,s1
    80003be0:	cacff0ef          	jal	8000308c <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003be4:	013d09bb          	addw	s3,s10,s3
    80003be8:	012d093b          	addw	s2,s10,s2
    80003bec:	9a6e                	add	s4,s4,s11
    80003bee:	0369ff63          	bgeu	s3,s6,80003c2c <writei+0xbc>
    uint addr = bmap(ip, off / BSIZE);
    80003bf2:	00a9559b          	srliw	a1,s2,0xa
    80003bf6:	8556                	mv	a0,s5
    80003bf8:	ef2ff0ef          	jal	800032ea <bmap>
    80003bfc:	85aa                	mv	a1,a0
    if (addr == 0)
    80003bfe:	c51d                	beqz	a0,80003c2c <writei+0xbc>
    bp = bread(ip->dev, addr);
    80003c00:	000aa503          	lw	a0,0(s5)
    80003c04:	b80ff0ef          	jal	80002f84 <bread>
    80003c08:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003c0a:	3ff97793          	andi	a5,s2,1023
    80003c0e:	40fc873b          	subw	a4,s9,a5
    80003c12:	413b06bb          	subw	a3,s6,s3
    80003c16:	8d3a                	mv	s10,a4
    80003c18:	fae6f2e3          	bgeu	a3,a4,80003bbc <writei+0x4c>
    80003c1c:	8d36                	mv	s10,a3
    80003c1e:	bf79                	j	80003bbc <writei+0x4c>
      log_write(bp);
    80003c20:	8526                	mv	a0,s1
    80003c22:	6a8000ef          	jal	800042ca <log_write>
      brelse(bp);
    80003c26:	8526                	mv	a0,s1
    80003c28:	c64ff0ef          	jal	8000308c <brelse>
  }

  if (off > ip->size)
    80003c2c:	04caa783          	lw	a5,76(s5)
    80003c30:	0327f963          	bgeu	a5,s2,80003c62 <writei+0xf2>
    ip->size = off;
    80003c34:	052aa623          	sw	s2,76(s5)
    80003c38:	64e6                	ld	s1,88(sp)
    80003c3a:	7c02                	ld	s8,32(sp)
    80003c3c:	6ce2                	ld	s9,24(sp)
    80003c3e:	6d42                	ld	s10,16(sp)
    80003c40:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003c42:	8556                	mv	a0,s5
    80003c44:	925ff0ef          	jal	80003568 <iupdate>

  return tot;
    80003c48:	854e                	mv	a0,s3
    80003c4a:	69a6                	ld	s3,72(sp)
}
    80003c4c:	70a6                	ld	ra,104(sp)
    80003c4e:	7406                	ld	s0,96(sp)
    80003c50:	6946                	ld	s2,80(sp)
    80003c52:	6a06                	ld	s4,64(sp)
    80003c54:	7ae2                	ld	s5,56(sp)
    80003c56:	7b42                	ld	s6,48(sp)
    80003c58:	7ba2                	ld	s7,40(sp)
    80003c5a:	6165                	addi	sp,sp,112
    80003c5c:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003c5e:	89da                	mv	s3,s6
    80003c60:	b7cd                	j	80003c42 <writei+0xd2>
    80003c62:	64e6                	ld	s1,88(sp)
    80003c64:	7c02                	ld	s8,32(sp)
    80003c66:	6ce2                	ld	s9,24(sp)
    80003c68:	6d42                	ld	s10,16(sp)
    80003c6a:	6da2                	ld	s11,8(sp)
    80003c6c:	bfd9                	j	80003c42 <writei+0xd2>
    return -1;
    80003c6e:	557d                	li	a0,-1
}
    80003c70:	8082                	ret
    return -1;
    80003c72:	557d                	li	a0,-1
    80003c74:	bfe1                	j	80003c4c <writei+0xdc>

0000000080003c76 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003c76:	1141                	addi	sp,sp,-16
    80003c78:	e406                	sd	ra,8(sp)
    80003c7a:	e022                	sd	s0,0(sp)
    80003c7c:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003c7e:	4639                	li	a2,14
    80003c80:	95efd0ef          	jal	80000dde <strncmp>
}
    80003c84:	60a2                	ld	ra,8(sp)
    80003c86:	6402                	ld	s0,0(sp)
    80003c88:	0141                	addi	sp,sp,16
    80003c8a:	8082                	ret

0000000080003c8c <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003c8c:	711d                	addi	sp,sp,-96
    80003c8e:	ec86                	sd	ra,88(sp)
    80003c90:	e8a2                	sd	s0,80(sp)
    80003c92:	e4a6                	sd	s1,72(sp)
    80003c94:	e0ca                	sd	s2,64(sp)
    80003c96:	fc4e                	sd	s3,56(sp)
    80003c98:	f852                	sd	s4,48(sp)
    80003c9a:	f456                	sd	s5,40(sp)
    80003c9c:	f05a                	sd	s6,32(sp)
    80003c9e:	ec5e                	sd	s7,24(sp)
    80003ca0:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003ca2:	04451703          	lh	a4,68(a0)
    80003ca6:	4785                	li	a5,1
    80003ca8:	00f71f63          	bne	a4,a5,80003cc6 <dirlookup+0x3a>
    80003cac:	892a                	mv	s2,a0
    80003cae:	8aae                	mv	s5,a1
    80003cb0:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003cb2:	457c                	lw	a5,76(a0)
    80003cb4:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003cb6:	fa040a13          	addi	s4,s0,-96
    80003cba:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003cbc:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003cc0:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003cc2:	e39d                	bnez	a5,80003ce8 <dirlookup+0x5c>
    80003cc4:	a8b9                	j	80003d22 <dirlookup+0x96>
    panic("dirlookup not DIR");
    80003cc6:	00005517          	auipc	a0,0x5
    80003cca:	80250513          	addi	a0,a0,-2046 # 800084c8 <etext+0x4c8>
    80003cce:	b89fc0ef          	jal	80000856 <panic>
      panic("dirlookup read");
    80003cd2:	00005517          	auipc	a0,0x5
    80003cd6:	80e50513          	addi	a0,a0,-2034 # 800084e0 <etext+0x4e0>
    80003cda:	b7dfc0ef          	jal	80000856 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003cde:	24c1                	addiw	s1,s1,16
    80003ce0:	04c92783          	lw	a5,76(s2)
    80003ce4:	02f4fe63          	bgeu	s1,a5,80003d20 <dirlookup+0x94>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ce8:	874e                	mv	a4,s3
    80003cea:	86a6                	mv	a3,s1
    80003cec:	8652                	mv	a2,s4
    80003cee:	4581                	li	a1,0
    80003cf0:	854a                	mv	a0,s2
    80003cf2:	d8dff0ef          	jal	80003a7e <readi>
    80003cf6:	fd351ee3          	bne	a0,s3,80003cd2 <dirlookup+0x46>
    if (de.inum == 0)
    80003cfa:	fa045783          	lhu	a5,-96(s0)
    80003cfe:	d3e5                	beqz	a5,80003cde <dirlookup+0x52>
    if (namecmp(name, de.name) == 0) {
    80003d00:	85da                	mv	a1,s6
    80003d02:	8556                	mv	a0,s5
    80003d04:	f73ff0ef          	jal	80003c76 <namecmp>
    80003d08:	f979                	bnez	a0,80003cde <dirlookup+0x52>
      if (poff)
    80003d0a:	000b8463          	beqz	s7,80003d12 <dirlookup+0x86>
        *poff = off;
    80003d0e:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003d12:	fa045583          	lhu	a1,-96(s0)
    80003d16:	00092503          	lw	a0,0(s2)
    80003d1a:	e90ff0ef          	jal	800033aa <iget>
    80003d1e:	a011                	j	80003d22 <dirlookup+0x96>
  return 0;
    80003d20:	4501                	li	a0,0
}
    80003d22:	60e6                	ld	ra,88(sp)
    80003d24:	6446                	ld	s0,80(sp)
    80003d26:	64a6                	ld	s1,72(sp)
    80003d28:	6906                	ld	s2,64(sp)
    80003d2a:	79e2                	ld	s3,56(sp)
    80003d2c:	7a42                	ld	s4,48(sp)
    80003d2e:	7aa2                	ld	s5,40(sp)
    80003d30:	7b02                	ld	s6,32(sp)
    80003d32:	6be2                	ld	s7,24(sp)
    80003d34:	6125                	addi	sp,sp,96
    80003d36:	8082                	ret

0000000080003d38 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80003d38:	711d                	addi	sp,sp,-96
    80003d3a:	ec86                	sd	ra,88(sp)
    80003d3c:	e8a2                	sd	s0,80(sp)
    80003d3e:	e4a6                	sd	s1,72(sp)
    80003d40:	e0ca                	sd	s2,64(sp)
    80003d42:	fc4e                	sd	s3,56(sp)
    80003d44:	f852                	sd	s4,48(sp)
    80003d46:	f456                	sd	s5,40(sp)
    80003d48:	f05a                	sd	s6,32(sp)
    80003d4a:	ec5e                	sd	s7,24(sp)
    80003d4c:	e862                	sd	s8,16(sp)
    80003d4e:	e466                	sd	s9,8(sp)
    80003d50:	e06a                	sd	s10,0(sp)
    80003d52:	1080                	addi	s0,sp,96
    80003d54:	84aa                	mv	s1,a0
    80003d56:	8b2e                	mv	s6,a1
    80003d58:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80003d5a:	00054703          	lbu	a4,0(a0)
    80003d5e:	02f00793          	li	a5,47
    80003d62:	00f70f63          	beq	a4,a5,80003d80 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003d66:	c05fd0ef          	jal	8000196a <myproc>
    80003d6a:	15053503          	ld	a0,336(a0)
    80003d6e:	889ff0ef          	jal	800035f6 <idup>
    80003d72:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003d74:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80003d78:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003d7a:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003d7c:	4b85                	li	s7,1
    80003d7e:	a07d                	j	80003e2c <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80003d80:	4585                	li	a1,1
    80003d82:	852e                	mv	a0,a1
    80003d84:	e26ff0ef          	jal	800033aa <iget>
    80003d88:	8a2a                	mv	s4,a0
    80003d8a:	b7ed                	j	80003d74 <namex+0x3c>
      iunlockput(ip);
    80003d8c:	8552                	mv	a0,s4
    80003d8e:	b6bff0ef          	jal	800038f8 <iunlockput>
      return 0;
    80003d92:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003d94:	8552                	mv	a0,s4
    80003d96:	60e6                	ld	ra,88(sp)
    80003d98:	6446                	ld	s0,80(sp)
    80003d9a:	64a6                	ld	s1,72(sp)
    80003d9c:	6906                	ld	s2,64(sp)
    80003d9e:	79e2                	ld	s3,56(sp)
    80003da0:	7a42                	ld	s4,48(sp)
    80003da2:	7aa2                	ld	s5,40(sp)
    80003da4:	7b02                	ld	s6,32(sp)
    80003da6:	6be2                	ld	s7,24(sp)
    80003da8:	6c42                	ld	s8,16(sp)
    80003daa:	6ca2                	ld	s9,8(sp)
    80003dac:	6d02                	ld	s10,0(sp)
    80003dae:	6125                	addi	sp,sp,96
    80003db0:	8082                	ret
      iunlockput(ip);
    80003db2:	8552                	mv	a0,s4
    80003db4:	b45ff0ef          	jal	800038f8 <iunlockput>
      return 0;
    80003db8:	4a01                	li	s4,0
    80003dba:	bfe9                	j	80003d94 <namex+0x5c>
      iunlock(ip);
    80003dbc:	8552                	mv	a0,s4
    80003dbe:	92dff0ef          	jal	800036ea <iunlock>
      return ip;
    80003dc2:	bfc9                	j	80003d94 <namex+0x5c>
      iunlockput(ip);
    80003dc4:	8552                	mv	a0,s4
    80003dc6:	b33ff0ef          	jal	800038f8 <iunlockput>
      return 0;
    80003dca:	8a4a                	mv	s4,s2
    80003dcc:	b7e1                	j	80003d94 <namex+0x5c>
  while (*path != '/' && *path != 0)
    80003dce:	8926                	mv	s2,s1
  len = path - s;
    80003dd0:	4d01                	li	s10,0
    80003dd2:	4601                	li	a2,0
    memmove(name, s, len);
    80003dd4:	2601                	sext.w	a2,a2
    80003dd6:	85a6                	mv	a1,s1
    80003dd8:	8556                	mv	a0,s5
    80003dda:	f91fc0ef          	jal	80000d6a <memmove>
    name[len] = 0;
    80003dde:	9d56                	add	s10,s10,s5
    80003de0:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffd7ee8>
  while (*path == '/')
    80003de4:	00094783          	lbu	a5,0(s2)
    80003de8:	09379b63          	bne	a5,s3,80003e7e <namex+0x146>
    80003dec:	84ca                	mv	s1,s2
    path++;
    80003dee:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003df0:	0004c783          	lbu	a5,0(s1)
    80003df4:	ff378de3          	beq	a5,s3,80003dee <namex+0xb6>
    ilock(ip);
    80003df8:	8552                	mv	a0,s4
    80003dfa:	833ff0ef          	jal	8000362c <ilock>
    if (ip->type != T_DIR) {
    80003dfe:	044a1783          	lh	a5,68(s4)
    80003e02:	f97795e3          	bne	a5,s7,80003d8c <namex+0x54>
    if (ip->nlink == 0) {
    80003e06:	04aa1783          	lh	a5,74(s4)
    80003e0a:	d7c5                	beqz	a5,80003db2 <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80003e0c:	000b0563          	beqz	s6,80003e16 <namex+0xde>
    80003e10:	0004c783          	lbu	a5,0(s1)
    80003e14:	d7c5                	beqz	a5,80003dbc <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003e16:	4601                	li	a2,0
    80003e18:	85d6                	mv	a1,s5
    80003e1a:	8552                	mv	a0,s4
    80003e1c:	e71ff0ef          	jal	80003c8c <dirlookup>
    80003e20:	892a                	mv	s2,a0
    80003e22:	d14d                	beqz	a0,80003dc4 <namex+0x8c>
    iunlockput(ip);
    80003e24:	8552                	mv	a0,s4
    80003e26:	ad3ff0ef          	jal	800038f8 <iunlockput>
    ip = next;
    80003e2a:	8a4a                	mv	s4,s2
  while (*path == '/')
    80003e2c:	0004c783          	lbu	a5,0(s1)
    80003e30:	01379763          	bne	a5,s3,80003e3e <namex+0x106>
    path++;
    80003e34:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003e36:	0004c783          	lbu	a5,0(s1)
    80003e3a:	ff378de3          	beq	a5,s3,80003e34 <namex+0xfc>
  if (*path == 0)
    80003e3e:	c7a1                	beqz	a5,80003e86 <namex+0x14e>
  while (*path != '/' && *path != 0)
    80003e40:	0004c783          	lbu	a5,0(s1)
    80003e44:	fd178713          	addi	a4,a5,-47
    80003e48:	d359                	beqz	a4,80003dce <namex+0x96>
    80003e4a:	d3d1                	beqz	a5,80003dce <namex+0x96>
    80003e4c:	8926                	mv	s2,s1
    path++;
    80003e4e:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80003e50:	00094783          	lbu	a5,0(s2)
    80003e54:	fd178713          	addi	a4,a5,-47
    80003e58:	c311                	beqz	a4,80003e5c <namex+0x124>
    80003e5a:	fbf5                	bnez	a5,80003e4e <namex+0x116>
  len = path - s;
    80003e5c:	40990633          	sub	a2,s2,s1
    80003e60:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80003e64:	f7ac58e3          	bge	s8,s10,80003dd4 <namex+0x9c>
    memmove(name, s, DIRSIZ);
    80003e68:	8666                	mv	a2,s9
    80003e6a:	85a6                	mv	a1,s1
    80003e6c:	8556                	mv	a0,s5
    80003e6e:	efdfc0ef          	jal	80000d6a <memmove>
  while (*path == '/')
    80003e72:	00094783          	lbu	a5,0(s2)
    80003e76:	84ca                	mv	s1,s2
    80003e78:	f7378be3          	beq	a5,s3,80003dee <namex+0xb6>
    80003e7c:	bfb5                	j	80003df8 <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80003e7e:	00090463          	beqz	s2,80003e86 <namex+0x14e>
    80003e82:	84ca                	mv	s1,s2
    80003e84:	bf95                	j	80003df8 <namex+0xc0>
  if (nameiparent) {
    80003e86:	f00b07e3          	beqz	s6,80003d94 <namex+0x5c>
    iput(ip);
    80003e8a:	8552                	mv	a0,s4
    80003e8c:	99bff0ef          	jal	80003826 <iput>
    return 0;
    80003e90:	4a01                	li	s4,0
    80003e92:	b709                	j	80003d94 <namex+0x5c>

0000000080003e94 <dirlink>:
{
    80003e94:	715d                	addi	sp,sp,-80
    80003e96:	e486                	sd	ra,72(sp)
    80003e98:	e0a2                	sd	s0,64(sp)
    80003e9a:	f84a                	sd	s2,48(sp)
    80003e9c:	ec56                	sd	s5,24(sp)
    80003e9e:	e85a                	sd	s6,16(sp)
    80003ea0:	0880                	addi	s0,sp,80
    80003ea2:	892a                	mv	s2,a0
    80003ea4:	8aae                	mv	s5,a1
    80003ea6:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003ea8:	4601                	li	a2,0
    80003eaa:	de3ff0ef          	jal	80003c8c <dirlookup>
    80003eae:	ed1d                	bnez	a0,80003eec <dirlink+0x58>
    80003eb0:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003eb2:	04c92483          	lw	s1,76(s2)
    80003eb6:	c4b9                	beqz	s1,80003f04 <dirlink+0x70>
    80003eb8:	f44e                	sd	s3,40(sp)
    80003eba:	f052                	sd	s4,32(sp)
    80003ebc:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ebe:	fb040a13          	addi	s4,s0,-80
    80003ec2:	49c1                	li	s3,16
    80003ec4:	874e                	mv	a4,s3
    80003ec6:	86a6                	mv	a3,s1
    80003ec8:	8652                	mv	a2,s4
    80003eca:	4581                	li	a1,0
    80003ecc:	854a                	mv	a0,s2
    80003ece:	bb1ff0ef          	jal	80003a7e <readi>
    80003ed2:	03351163          	bne	a0,s3,80003ef4 <dirlink+0x60>
    if (de.inum == 0)
    80003ed6:	fb045783          	lhu	a5,-80(s0)
    80003eda:	c39d                	beqz	a5,80003f00 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003edc:	24c1                	addiw	s1,s1,16
    80003ede:	04c92783          	lw	a5,76(s2)
    80003ee2:	fef4e1e3          	bltu	s1,a5,80003ec4 <dirlink+0x30>
    80003ee6:	79a2                	ld	s3,40(sp)
    80003ee8:	7a02                	ld	s4,32(sp)
    80003eea:	a829                	j	80003f04 <dirlink+0x70>
    iput(ip);
    80003eec:	93bff0ef          	jal	80003826 <iput>
    return -1;
    80003ef0:	557d                	li	a0,-1
    80003ef2:	a83d                	j	80003f30 <dirlink+0x9c>
      panic("dirlink read");
    80003ef4:	00004517          	auipc	a0,0x4
    80003ef8:	5fc50513          	addi	a0,a0,1532 # 800084f0 <etext+0x4f0>
    80003efc:	95bfc0ef          	jal	80000856 <panic>
    80003f00:	79a2                	ld	s3,40(sp)
    80003f02:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003f04:	4639                	li	a2,14
    80003f06:	85d6                	mv	a1,s5
    80003f08:	fb240513          	addi	a0,s0,-78
    80003f0c:	f0dfc0ef          	jal	80000e18 <strncpy>
  de.inum = inum;
    80003f10:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003f14:	4741                	li	a4,16
    80003f16:	86a6                	mv	a3,s1
    80003f18:	fb040613          	addi	a2,s0,-80
    80003f1c:	4581                	li	a1,0
    80003f1e:	854a                	mv	a0,s2
    80003f20:	c51ff0ef          	jal	80003b70 <writei>
    80003f24:	1541                	addi	a0,a0,-16
    80003f26:	00a03533          	snez	a0,a0
    80003f2a:	40a0053b          	negw	a0,a0
    80003f2e:	74e2                	ld	s1,56(sp)
}
    80003f30:	60a6                	ld	ra,72(sp)
    80003f32:	6406                	ld	s0,64(sp)
    80003f34:	7942                	ld	s2,48(sp)
    80003f36:	6ae2                	ld	s5,24(sp)
    80003f38:	6b42                	ld	s6,16(sp)
    80003f3a:	6161                	addi	sp,sp,80
    80003f3c:	8082                	ret

0000000080003f3e <namei>:

struct inode *
namei(char *path)
{
    80003f3e:	1101                	addi	sp,sp,-32
    80003f40:	ec06                	sd	ra,24(sp)
    80003f42:	e822                	sd	s0,16(sp)
    80003f44:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003f46:	fe040613          	addi	a2,s0,-32
    80003f4a:	4581                	li	a1,0
    80003f4c:	dedff0ef          	jal	80003d38 <namex>
}
    80003f50:	60e2                	ld	ra,24(sp)
    80003f52:	6442                	ld	s0,16(sp)
    80003f54:	6105                	addi	sp,sp,32
    80003f56:	8082                	ret

0000000080003f58 <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003f58:	1141                	addi	sp,sp,-16
    80003f5a:	e406                	sd	ra,8(sp)
    80003f5c:	e022                	sd	s0,0(sp)
    80003f5e:	0800                	addi	s0,sp,16
    80003f60:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003f62:	4585                	li	a1,1
    80003f64:	dd5ff0ef          	jal	80003d38 <namex>
}
    80003f68:	60a2                	ld	ra,8(sp)
    80003f6a:	6402                	ld	s0,0(sp)
    80003f6c:	0141                	addi	sp,sp,16
    80003f6e:	8082                	ret

0000000080003f70 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003f70:	1101                	addi	sp,sp,-32
    80003f72:	ec06                	sd	ra,24(sp)
    80003f74:	e822                	sd	s0,16(sp)
    80003f76:	e426                	sd	s1,8(sp)
    80003f78:	e04a                	sd	s2,0(sp)
    80003f7a:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003f7c:	00021917          	auipc	s2,0x21
    80003f80:	c8c90913          	addi	s2,s2,-884 # 80024c08 <log>
    80003f84:	01892583          	lw	a1,24(s2)
    80003f88:	02492503          	lw	a0,36(s2)
    80003f8c:	ff9fe0ef          	jal	80002f84 <bread>
    80003f90:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003f92:	02c92603          	lw	a2,44(s2)
    80003f96:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003f98:	00c05f63          	blez	a2,80003fb6 <write_head+0x46>
    80003f9c:	00021717          	auipc	a4,0x21
    80003fa0:	c9c70713          	addi	a4,a4,-868 # 80024c38 <log+0x30>
    80003fa4:	87aa                	mv	a5,a0
    80003fa6:	060a                	slli	a2,a2,0x2
    80003fa8:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003faa:	4314                	lw	a3,0(a4)
    80003fac:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003fae:	0711                	addi	a4,a4,4
    80003fb0:	0791                	addi	a5,a5,4
    80003fb2:	fec79ce3          	bne	a5,a2,80003faa <write_head+0x3a>
  }
  bwrite(buf);
    80003fb6:	8526                	mv	a0,s1
    80003fb8:	8a2ff0ef          	jal	8000305a <bwrite>
  brelse(buf);
    80003fbc:	8526                	mv	a0,s1
    80003fbe:	8ceff0ef          	jal	8000308c <brelse>
}
    80003fc2:	60e2                	ld	ra,24(sp)
    80003fc4:	6442                	ld	s0,16(sp)
    80003fc6:	64a2                	ld	s1,8(sp)
    80003fc8:	6902                	ld	s2,0(sp)
    80003fca:	6105                	addi	sp,sp,32
    80003fcc:	8082                	ret

0000000080003fce <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003fce:	00021797          	auipc	a5,0x21
    80003fd2:	c667a783          	lw	a5,-922(a5) # 80024c34 <log+0x2c>
    80003fd6:	0cf05163          	blez	a5,80004098 <install_trans+0xca>
{
    80003fda:	715d                	addi	sp,sp,-80
    80003fdc:	e486                	sd	ra,72(sp)
    80003fde:	e0a2                	sd	s0,64(sp)
    80003fe0:	fc26                	sd	s1,56(sp)
    80003fe2:	f84a                	sd	s2,48(sp)
    80003fe4:	f44e                	sd	s3,40(sp)
    80003fe6:	f052                	sd	s4,32(sp)
    80003fe8:	ec56                	sd	s5,24(sp)
    80003fea:	e85a                	sd	s6,16(sp)
    80003fec:	e45e                	sd	s7,8(sp)
    80003fee:	e062                	sd	s8,0(sp)
    80003ff0:	0880                	addi	s0,sp,80
    80003ff2:	8b2a                	mv	s6,a0
    80003ff4:	00021a97          	auipc	s5,0x21
    80003ff8:	c44a8a93          	addi	s5,s5,-956 # 80024c38 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003ffc:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003ffe:	00004c17          	auipc	s8,0x4
    80004002:	502c0c13          	addi	s8,s8,1282 # 80008500 <etext+0x500>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80004006:	00021a17          	auipc	s4,0x21
    8000400a:	c02a0a13          	addi	s4,s4,-1022 # 80024c08 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    8000400e:	40000b93          	li	s7,1024
    80004012:	a025                	j	8000403a <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004014:	000aa603          	lw	a2,0(s5)
    80004018:	85ce                	mv	a1,s3
    8000401a:	8562                	mv	a0,s8
    8000401c:	d10fc0ef          	jal	8000052c <printk>
    80004020:	a839                	j	8000403e <install_trans+0x70>
    brelse(lbuf);
    80004022:	854a                	mv	a0,s2
    80004024:	868ff0ef          	jal	8000308c <brelse>
    brelse(dbuf);
    80004028:	8526                	mv	a0,s1
    8000402a:	862ff0ef          	jal	8000308c <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000402e:	2985                	addiw	s3,s3,1
    80004030:	0a91                	addi	s5,s5,4
    80004032:	02ca2783          	lw	a5,44(s4)
    80004036:	04f9d563          	bge	s3,a5,80004080 <install_trans+0xb2>
    if (recovering) {
    8000403a:	fc0b1de3          	bnez	s6,80004014 <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    8000403e:	018a2583          	lw	a1,24(s4)
    80004042:	013585bb          	addw	a1,a1,s3
    80004046:	2585                	addiw	a1,a1,1
    80004048:	024a2503          	lw	a0,36(s4)
    8000404c:	f39fe0ef          	jal	80002f84 <bread>
    80004050:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80004052:	000aa583          	lw	a1,0(s5)
    80004056:	024a2503          	lw	a0,36(s4)
    8000405a:	f2bfe0ef          	jal	80002f84 <bread>
    8000405e:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80004060:	865e                	mv	a2,s7
    80004062:	05890593          	addi	a1,s2,88
    80004066:	05850513          	addi	a0,a0,88
    8000406a:	d01fc0ef          	jal	80000d6a <memmove>
    bwrite(dbuf);                           // write dst to disk
    8000406e:	8526                	mv	a0,s1
    80004070:	febfe0ef          	jal	8000305a <bwrite>
    if (recovering == 0)
    80004074:	fa0b17e3          	bnez	s6,80004022 <install_trans+0x54>
      bunpin(dbuf);
    80004078:	8526                	mv	a0,s1
    8000407a:	8caff0ef          	jal	80003144 <bunpin>
    8000407e:	b755                	j	80004022 <install_trans+0x54>
}
    80004080:	60a6                	ld	ra,72(sp)
    80004082:	6406                	ld	s0,64(sp)
    80004084:	74e2                	ld	s1,56(sp)
    80004086:	7942                	ld	s2,48(sp)
    80004088:	79a2                	ld	s3,40(sp)
    8000408a:	7a02                	ld	s4,32(sp)
    8000408c:	6ae2                	ld	s5,24(sp)
    8000408e:	6b42                	ld	s6,16(sp)
    80004090:	6ba2                	ld	s7,8(sp)
    80004092:	6c02                	ld	s8,0(sp)
    80004094:	6161                	addi	sp,sp,80
    80004096:	8082                	ret
    80004098:	8082                	ret

000000008000409a <initlog>:
{
    8000409a:	7179                	addi	sp,sp,-48
    8000409c:	f406                	sd	ra,40(sp)
    8000409e:	f022                	sd	s0,32(sp)
    800040a0:	ec26                	sd	s1,24(sp)
    800040a2:	e84a                	sd	s2,16(sp)
    800040a4:	e44e                	sd	s3,8(sp)
    800040a6:	1800                	addi	s0,sp,48
    800040a8:	84aa                	mv	s1,a0
    800040aa:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800040ac:	00021917          	auipc	s2,0x21
    800040b0:	b5c90913          	addi	s2,s2,-1188 # 80024c08 <log>
    800040b4:	00004597          	auipc	a1,0x4
    800040b8:	46c58593          	addi	a1,a1,1132 # 80008520 <etext+0x520>
    800040bc:	854a                	mv	a0,s2
    800040be:	b0dfc0ef          	jal	80000bca <initlock>
  log.start = sb->logstart;
    800040c2:	0149a583          	lw	a1,20(s3)
    800040c6:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    800040ca:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    800040ce:	8526                	mv	a0,s1
    800040d0:	eb5fe0ef          	jal	80002f84 <bread>
  log.lh.n = lh->n;
    800040d4:	4d30                	lw	a2,88(a0)
    800040d6:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    800040da:	00c05f63          	blez	a2,800040f8 <initlog+0x5e>
    800040de:	87aa                	mv	a5,a0
    800040e0:	00021717          	auipc	a4,0x21
    800040e4:	b5870713          	addi	a4,a4,-1192 # 80024c38 <log+0x30>
    800040e8:	060a                	slli	a2,a2,0x2
    800040ea:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    800040ec:	4ff4                	lw	a3,92(a5)
    800040ee:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    800040f0:	0791                	addi	a5,a5,4
    800040f2:	0711                	addi	a4,a4,4
    800040f4:	fec79ce3          	bne	a5,a2,800040ec <initlog+0x52>
  brelse(buf);
    800040f8:	f95fe0ef          	jal	8000308c <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    800040fc:	4505                	li	a0,1
    800040fe:	ed1ff0ef          	jal	80003fce <install_trans>
  log.lh.n = 0;
    80004102:	00021797          	auipc	a5,0x21
    80004106:	b207a923          	sw	zero,-1230(a5) # 80024c34 <log+0x2c>
  write_head(); // clear the log
    8000410a:	e67ff0ef          	jal	80003f70 <write_head>
}
    8000410e:	70a2                	ld	ra,40(sp)
    80004110:	7402                	ld	s0,32(sp)
    80004112:	64e2                	ld	s1,24(sp)
    80004114:	6942                	ld	s2,16(sp)
    80004116:	69a2                	ld	s3,8(sp)
    80004118:	6145                	addi	sp,sp,48
    8000411a:	8082                	ret

000000008000411c <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    8000411c:	1101                	addi	sp,sp,-32
    8000411e:	ec06                	sd	ra,24(sp)
    80004120:	e822                	sd	s0,16(sp)
    80004122:	e426                	sd	s1,8(sp)
    80004124:	e04a                	sd	s2,0(sp)
    80004126:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004128:	00021517          	auipc	a0,0x21
    8000412c:	ae050513          	addi	a0,a0,-1312 # 80024c08 <log>
    80004130:	b1bfc0ef          	jal	80000c4a <acquire>
  while (1) {
    if (log.committing) {
    80004134:	00021497          	auipc	s1,0x21
    80004138:	ad448493          	addi	s1,s1,-1324 # 80024c08 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    8000413c:	4979                	li	s2,30
    8000413e:	a821                	j	80004156 <begin_op+0x3a>
      sleep_prepare(&log);
    80004140:	8526                	mv	a0,s1
    80004142:	e9ffd0ef          	jal	80001fe0 <sleep_prepare>
      release(&log.lock);
    80004146:	8526                	mv	a0,s1
    80004148:	b8bfc0ef          	jal	80000cd2 <release>
      sleep();
    8000414c:	ed1fd0ef          	jal	8000201c <sleep>
      acquire(&log.lock);
    80004150:	8526                	mv	a0,s1
    80004152:	af9fc0ef          	jal	80000c4a <acquire>
    if (log.committing) {
    80004156:	509c                	lw	a5,32(s1)
    80004158:	f7e5                	bnez	a5,80004140 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    8000415a:	4cd8                	lw	a4,28(s1)
    8000415c:	2705                	addiw	a4,a4,1
    8000415e:	0027179b          	slliw	a5,a4,0x2
    80004162:	9fb9                	addw	a5,a5,a4
    80004164:	0017979b          	slliw	a5,a5,0x1
    80004168:	54d4                	lw	a3,44(s1)
    8000416a:	9fb5                	addw	a5,a5,a3
    8000416c:	00f95e63          	bge	s2,a5,80004188 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    80004170:	8526                	mv	a0,s1
    80004172:	e6ffd0ef          	jal	80001fe0 <sleep_prepare>
      release(&log.lock);
    80004176:	8526                	mv	a0,s1
    80004178:	b5bfc0ef          	jal	80000cd2 <release>
      sleep();
    8000417c:	ea1fd0ef          	jal	8000201c <sleep>
      acquire(&log.lock);
    80004180:	8526                	mv	a0,s1
    80004182:	ac9fc0ef          	jal	80000c4a <acquire>
    80004186:	bfc1                	j	80004156 <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80004188:	00021797          	auipc	a5,0x21
    8000418c:	a8e7ae23          	sw	a4,-1380(a5) # 80024c24 <log+0x1c>
      release(&log.lock);
    80004190:	00021517          	auipc	a0,0x21
    80004194:	a7850513          	addi	a0,a0,-1416 # 80024c08 <log>
    80004198:	b3bfc0ef          	jal	80000cd2 <release>
      break;
    }
  }
}
    8000419c:	60e2                	ld	ra,24(sp)
    8000419e:	6442                	ld	s0,16(sp)
    800041a0:	64a2                	ld	s1,8(sp)
    800041a2:	6902                	ld	s2,0(sp)
    800041a4:	6105                	addi	sp,sp,32
    800041a6:	8082                	ret

00000000800041a8 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    800041a8:	7139                	addi	sp,sp,-64
    800041aa:	fc06                	sd	ra,56(sp)
    800041ac:	f822                	sd	s0,48(sp)
    800041ae:	f426                	sd	s1,40(sp)
    800041b0:	f04a                	sd	s2,32(sp)
    800041b2:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    800041b4:	00021497          	auipc	s1,0x21
    800041b8:	a5448493          	addi	s1,s1,-1452 # 80024c08 <log>
    800041bc:	8526                	mv	a0,s1
    800041be:	a8dfc0ef          	jal	80000c4a <acquire>
  log.outstanding -= 1;
    800041c2:	4cdc                	lw	a5,28(s1)
    800041c4:	37fd                	addiw	a5,a5,-1
    800041c6:	893e                	mv	s2,a5
    800041c8:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    800041ca:	509c                	lw	a5,32(s1)
    800041cc:	e3b1                	bnez	a5,80004210 <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    800041ce:	04091a63          	bnez	s2,80004222 <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    800041d2:	00021497          	auipc	s1,0x21
    800041d6:	a3648493          	addi	s1,s1,-1482 # 80024c08 <log>
    800041da:	4785                	li	a5,1
    800041dc:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    800041de:	8526                	mv	a0,s1
    800041e0:	af3fc0ef          	jal	80000cd2 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    800041e4:	54dc                	lw	a5,44(s1)
    800041e6:	06f04063          	bgtz	a5,80004246 <end_op+0x9e>
    acquire(&log.lock);
    800041ea:	00021497          	auipc	s1,0x21
    800041ee:	a1e48493          	addi	s1,s1,-1506 # 80024c08 <log>
    800041f2:	8526                	mv	a0,s1
    800041f4:	a57fc0ef          	jal	80000c4a <acquire>
    log.committing = 0;
    800041f8:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    800041fc:	549c                	lw	a5,40(s1)
    800041fe:	2785                	addiw	a5,a5,1
    80004200:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    80004202:	8526                	mv	a0,s1
    80004204:	e49fd0ef          	jal	8000204c <wakeup>
    release(&log.lock);
    80004208:	8526                	mv	a0,s1
    8000420a:	ac9fc0ef          	jal	80000cd2 <release>
}
    8000420e:	a035                	j	8000423a <end_op+0x92>
    80004210:	ec4e                	sd	s3,24(sp)
    80004212:	e852                	sd	s4,16(sp)
    80004214:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80004216:	00004517          	auipc	a0,0x4
    8000421a:	31250513          	addi	a0,a0,786 # 80008528 <etext+0x528>
    8000421e:	e38fc0ef          	jal	80000856 <panic>
    wakeup(&log);
    80004222:	00021517          	auipc	a0,0x21
    80004226:	9e650513          	addi	a0,a0,-1562 # 80024c08 <log>
    8000422a:	e23fd0ef          	jal	8000204c <wakeup>
  release(&log.lock);
    8000422e:	00021517          	auipc	a0,0x21
    80004232:	9da50513          	addi	a0,a0,-1574 # 80024c08 <log>
    80004236:	a9dfc0ef          	jal	80000cd2 <release>
}
    8000423a:	70e2                	ld	ra,56(sp)
    8000423c:	7442                	ld	s0,48(sp)
    8000423e:	74a2                	ld	s1,40(sp)
    80004240:	7902                	ld	s2,32(sp)
    80004242:	6121                	addi	sp,sp,64
    80004244:	8082                	ret
    80004246:	ec4e                	sd	s3,24(sp)
    80004248:	e852                	sd	s4,16(sp)
    8000424a:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    8000424c:	00021a97          	auipc	s5,0x21
    80004250:	9eca8a93          	addi	s5,s5,-1556 # 80024c38 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    80004254:	00021a17          	auipc	s4,0x21
    80004258:	9b4a0a13          	addi	s4,s4,-1612 # 80024c08 <log>
    8000425c:	018a2583          	lw	a1,24(s4)
    80004260:	012585bb          	addw	a1,a1,s2
    80004264:	2585                	addiw	a1,a1,1
    80004266:	024a2503          	lw	a0,36(s4)
    8000426a:	d1bfe0ef          	jal	80002f84 <bread>
    8000426e:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80004270:	000aa583          	lw	a1,0(s5)
    80004274:	024a2503          	lw	a0,36(s4)
    80004278:	d0dfe0ef          	jal	80002f84 <bread>
    8000427c:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    8000427e:	40000613          	li	a2,1024
    80004282:	05850593          	addi	a1,a0,88
    80004286:	05848513          	addi	a0,s1,88
    8000428a:	ae1fc0ef          	jal	80000d6a <memmove>
    bwrite(to); // write the log
    8000428e:	8526                	mv	a0,s1
    80004290:	dcbfe0ef          	jal	8000305a <bwrite>
    brelse(from);
    80004294:	854e                	mv	a0,s3
    80004296:	df7fe0ef          	jal	8000308c <brelse>
    brelse(to);
    8000429a:	8526                	mv	a0,s1
    8000429c:	df1fe0ef          	jal	8000308c <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800042a0:	2905                	addiw	s2,s2,1
    800042a2:	0a91                	addi	s5,s5,4
    800042a4:	02ca2783          	lw	a5,44(s4)
    800042a8:	faf94ae3          	blt	s2,a5,8000425c <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    800042ac:	cc5ff0ef          	jal	80003f70 <write_head>
    install_trans(0); // Now install writes to home locations
    800042b0:	4501                	li	a0,0
    800042b2:	d1dff0ef          	jal	80003fce <install_trans>
    log.lh.n = 0;
    800042b6:	00021797          	auipc	a5,0x21
    800042ba:	9607af23          	sw	zero,-1666(a5) # 80024c34 <log+0x2c>
    write_head(); // Erase the transaction from the log
    800042be:	cb3ff0ef          	jal	80003f70 <write_head>
    800042c2:	69e2                	ld	s3,24(sp)
    800042c4:	6a42                	ld	s4,16(sp)
    800042c6:	6aa2                	ld	s5,8(sp)
    800042c8:	b70d                	j	800041ea <end_op+0x42>

00000000800042ca <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    800042ca:	1101                	addi	sp,sp,-32
    800042cc:	ec06                	sd	ra,24(sp)
    800042ce:	e822                	sd	s0,16(sp)
    800042d0:	e426                	sd	s1,8(sp)
    800042d2:	1000                	addi	s0,sp,32
    800042d4:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    800042d6:	00021517          	auipc	a0,0x21
    800042da:	93250513          	addi	a0,a0,-1742 # 80024c08 <log>
    800042de:	96dfc0ef          	jal	80000c4a <acquire>
  if (log.lh.n >= LOGBLOCKS)
    800042e2:	00021617          	auipc	a2,0x21
    800042e6:	95262603          	lw	a2,-1710(a2) # 80024c34 <log+0x2c>
    800042ea:	47f5                	li	a5,29
    800042ec:	04c7cd63          	blt	a5,a2,80004346 <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    800042f0:	00021797          	auipc	a5,0x21
    800042f4:	9347a783          	lw	a5,-1740(a5) # 80024c24 <log+0x1c>
    800042f8:	04f05d63          	blez	a5,80004352 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800042fc:	4781                	li	a5,0
    800042fe:	06c05063          	blez	a2,8000435e <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    80004302:	44cc                	lw	a1,12(s1)
    80004304:	00021717          	auipc	a4,0x21
    80004308:	93470713          	addi	a4,a4,-1740 # 80024c38 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    8000430c:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    8000430e:	4314                	lw	a3,0(a4)
    80004310:	04b68763          	beq	a3,a1,8000435e <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    80004314:	2785                	addiw	a5,a5,1
    80004316:	0711                	addi	a4,a4,4
    80004318:	fef61be3          	bne	a2,a5,8000430e <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    8000431c:	060a                	slli	a2,a2,0x2
    8000431e:	02060613          	addi	a2,a2,32
    80004322:	00021797          	auipc	a5,0x21
    80004326:	8e678793          	addi	a5,a5,-1818 # 80024c08 <log>
    8000432a:	97b2                	add	a5,a5,a2
    8000432c:	44d8                	lw	a4,12(s1)
    8000432e:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80004330:	8526                	mv	a0,s1
    80004332:	ddffe0ef          	jal	80003110 <bpin>
    log.lh.n++;
    80004336:	00021717          	auipc	a4,0x21
    8000433a:	8d270713          	addi	a4,a4,-1838 # 80024c08 <log>
    8000433e:	575c                	lw	a5,44(a4)
    80004340:	2785                	addiw	a5,a5,1
    80004342:	d75c                	sw	a5,44(a4)
    80004344:	a815                	j	80004378 <log_write+0xae>
    panic("too big a transaction");
    80004346:	00004517          	auipc	a0,0x4
    8000434a:	1f250513          	addi	a0,a0,498 # 80008538 <etext+0x538>
    8000434e:	d08fc0ef          	jal	80000856 <panic>
    panic("log_write outside of trans");
    80004352:	00004517          	auipc	a0,0x4
    80004356:	1fe50513          	addi	a0,a0,510 # 80008550 <etext+0x550>
    8000435a:	cfcfc0ef          	jal	80000856 <panic>
  log.lh.block[i] = b->blockno;
    8000435e:	00279693          	slli	a3,a5,0x2
    80004362:	02068693          	addi	a3,a3,32
    80004366:	00021717          	auipc	a4,0x21
    8000436a:	8a270713          	addi	a4,a4,-1886 # 80024c08 <log>
    8000436e:	9736                	add	a4,a4,a3
    80004370:	44d4                	lw	a3,12(s1)
    80004372:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    80004374:	faf60ee3          	beq	a2,a5,80004330 <log_write+0x66>
  }
  release(&log.lock);
    80004378:	00021517          	auipc	a0,0x21
    8000437c:	89050513          	addi	a0,a0,-1904 # 80024c08 <log>
    80004380:	953fc0ef          	jal	80000cd2 <release>
}
    80004384:	60e2                	ld	ra,24(sp)
    80004386:	6442                	ld	s0,16(sp)
    80004388:	64a2                	ld	s1,8(sp)
    8000438a:	6105                	addi	sp,sp,32
    8000438c:	8082                	ret

000000008000438e <sys_sync>:

uint64
sys_sync(void)
{
    8000438e:	1101                	addi	sp,sp,-32
    80004390:	ec06                	sd	ra,24(sp)
    80004392:	e822                	sd	s0,16(sp)
    80004394:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004396:	00021517          	auipc	a0,0x21
    8000439a:	87250513          	addi	a0,a0,-1934 # 80024c08 <log>
    8000439e:	8adfc0ef          	jal	80000c4a <acquire>
  if (log.committing || log.outstanding > 0) {
    800043a2:	00021797          	auipc	a5,0x21
    800043a6:	8867a783          	lw	a5,-1914(a5) # 80024c28 <log+0x20>
    800043aa:	e799                	bnez	a5,800043b8 <sys_sync+0x2a>
    800043ac:	00021797          	auipc	a5,0x21
    800043b0:	8787a783          	lw	a5,-1928(a5) # 80024c24 <log+0x1c>
    800043b4:	02f05c63          	blez	a5,800043ec <sys_sync+0x5e>
    800043b8:	e426                	sd	s1,8(sp)
    800043ba:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    800043bc:	00021917          	auipc	s2,0x21
    800043c0:	87492903          	lw	s2,-1932(s2) # 80024c30 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    800043c4:	00021497          	auipc	s1,0x21
    800043c8:	84448493          	addi	s1,s1,-1980 # 80024c08 <log>
    800043cc:	8526                	mv	a0,s1
    800043ce:	c13fd0ef          	jal	80001fe0 <sleep_prepare>
      release(&log.lock);
    800043d2:	8526                	mv	a0,s1
    800043d4:	8fffc0ef          	jal	80000cd2 <release>
      sleep();
    800043d8:	c45fd0ef          	jal	8000201c <sleep>
      acquire(&log.lock);
    800043dc:	8526                	mv	a0,s1
    800043de:	86dfc0ef          	jal	80000c4a <acquire>
    while (log.ncommit < n) {
    800043e2:	549c                	lw	a5,40(s1)
    800043e4:	fef954e3          	bge	s2,a5,800043cc <sys_sync+0x3e>
    800043e8:	64a2                	ld	s1,8(sp)
    800043ea:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    800043ec:	00021517          	auipc	a0,0x21
    800043f0:	81c50513          	addi	a0,a0,-2020 # 80024c08 <log>
    800043f4:	8dffc0ef          	jal	80000cd2 <release>
  return 0;
}
    800043f8:	4501                	li	a0,0
    800043fa:	60e2                	ld	ra,24(sp)
    800043fc:	6442                	ld	s0,16(sp)
    800043fe:	6105                	addi	sp,sp,32
    80004400:	8082                	ret

0000000080004402 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004402:	1101                	addi	sp,sp,-32
    80004404:	ec06                	sd	ra,24(sp)
    80004406:	e822                	sd	s0,16(sp)
    80004408:	e426                	sd	s1,8(sp)
    8000440a:	e04a                	sd	s2,0(sp)
    8000440c:	1000                	addi	s0,sp,32
    8000440e:	84aa                	mv	s1,a0
    80004410:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004412:	00004597          	auipc	a1,0x4
    80004416:	15e58593          	addi	a1,a1,350 # 80008570 <etext+0x570>
    8000441a:	0521                	addi	a0,a0,8
    8000441c:	faefc0ef          	jal	80000bca <initlock>
  lk->name = name;
    80004420:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004424:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004428:	0204a423          	sw	zero,40(s1)
}
    8000442c:	60e2                	ld	ra,24(sp)
    8000442e:	6442                	ld	s0,16(sp)
    80004430:	64a2                	ld	s1,8(sp)
    80004432:	6902                	ld	s2,0(sp)
    80004434:	6105                	addi	sp,sp,32
    80004436:	8082                	ret

0000000080004438 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004438:	1101                	addi	sp,sp,-32
    8000443a:	ec06                	sd	ra,24(sp)
    8000443c:	e822                	sd	s0,16(sp)
    8000443e:	e426                	sd	s1,8(sp)
    80004440:	e04a                	sd	s2,0(sp)
    80004442:	1000                	addi	s0,sp,32
    80004444:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004446:	00850913          	addi	s2,a0,8
    8000444a:	854a                	mv	a0,s2
    8000444c:	ffefc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    80004450:	409c                	lw	a5,0(s1)
    80004452:	cf91                	beqz	a5,8000446e <acquiresleep+0x36>
    sleep_prepare(lk);
    80004454:	8526                	mv	a0,s1
    80004456:	b8bfd0ef          	jal	80001fe0 <sleep_prepare>
    release(&lk->lk);
    8000445a:	854a                	mv	a0,s2
    8000445c:	877fc0ef          	jal	80000cd2 <release>
    sleep();
    80004460:	bbdfd0ef          	jal	8000201c <sleep>
    acquire(&lk->lk);
    80004464:	854a                	mv	a0,s2
    80004466:	fe4fc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    8000446a:	409c                	lw	a5,0(s1)
    8000446c:	f7e5                	bnez	a5,80004454 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    8000446e:	4785                	li	a5,1
    80004470:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004472:	cf8fd0ef          	jal	8000196a <myproc>
    80004476:	595c                	lw	a5,52(a0)
    80004478:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    8000447a:	854a                	mv	a0,s2
    8000447c:	857fc0ef          	jal	80000cd2 <release>
}
    80004480:	60e2                	ld	ra,24(sp)
    80004482:	6442                	ld	s0,16(sp)
    80004484:	64a2                	ld	s1,8(sp)
    80004486:	6902                	ld	s2,0(sp)
    80004488:	6105                	addi	sp,sp,32
    8000448a:	8082                	ret

000000008000448c <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    8000448c:	1101                	addi	sp,sp,-32
    8000448e:	ec06                	sd	ra,24(sp)
    80004490:	e822                	sd	s0,16(sp)
    80004492:	e426                	sd	s1,8(sp)
    80004494:	e04a                	sd	s2,0(sp)
    80004496:	1000                	addi	s0,sp,32
    80004498:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000449a:	00850913          	addi	s2,a0,8
    8000449e:	854a                	mv	a0,s2
    800044a0:	faafc0ef          	jal	80000c4a <acquire>
  lk->locked = 0;
    800044a4:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800044a8:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800044ac:	8526                	mv	a0,s1
    800044ae:	b9ffd0ef          	jal	8000204c <wakeup>
  release(&lk->lk);
    800044b2:	854a                	mv	a0,s2
    800044b4:	81ffc0ef          	jal	80000cd2 <release>
}
    800044b8:	60e2                	ld	ra,24(sp)
    800044ba:	6442                	ld	s0,16(sp)
    800044bc:	64a2                	ld	s1,8(sp)
    800044be:	6902                	ld	s2,0(sp)
    800044c0:	6105                	addi	sp,sp,32
    800044c2:	8082                	ret

00000000800044c4 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800044c4:	7179                	addi	sp,sp,-48
    800044c6:	f406                	sd	ra,40(sp)
    800044c8:	f022                	sd	s0,32(sp)
    800044ca:	ec26                	sd	s1,24(sp)
    800044cc:	e84a                	sd	s2,16(sp)
    800044ce:	1800                	addi	s0,sp,48
    800044d0:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    800044d2:	00850913          	addi	s2,a0,8
    800044d6:	854a                	mv	a0,s2
    800044d8:	f72fc0ef          	jal	80000c4a <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800044dc:	409c                	lw	a5,0(s1)
    800044de:	ef81                	bnez	a5,800044f6 <holdingsleep+0x32>
    800044e0:	4481                	li	s1,0
  release(&lk->lk);
    800044e2:	854a                	mv	a0,s2
    800044e4:	feefc0ef          	jal	80000cd2 <release>
  return r;
}
    800044e8:	8526                	mv	a0,s1
    800044ea:	70a2                	ld	ra,40(sp)
    800044ec:	7402                	ld	s0,32(sp)
    800044ee:	64e2                	ld	s1,24(sp)
    800044f0:	6942                	ld	s2,16(sp)
    800044f2:	6145                	addi	sp,sp,48
    800044f4:	8082                	ret
    800044f6:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800044f8:	0284a983          	lw	s3,40(s1)
    800044fc:	c6efd0ef          	jal	8000196a <myproc>
    80004500:	5944                	lw	s1,52(a0)
    80004502:	413484b3          	sub	s1,s1,s3
    80004506:	0014b493          	seqz	s1,s1
    8000450a:	69a2                	ld	s3,8(sp)
    8000450c:	bfd9                	j	800044e2 <holdingsleep+0x1e>

000000008000450e <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    8000450e:	1141                	addi	sp,sp,-16
    80004510:	e406                	sd	ra,8(sp)
    80004512:	e022                	sd	s0,0(sp)
    80004514:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004516:	00004597          	auipc	a1,0x4
    8000451a:	06a58593          	addi	a1,a1,106 # 80008580 <etext+0x580>
    8000451e:	00021517          	auipc	a0,0x21
    80004522:	83250513          	addi	a0,a0,-1998 # 80024d50 <ftable>
    80004526:	ea4fc0ef          	jal	80000bca <initlock>
}
    8000452a:	60a2                	ld	ra,8(sp)
    8000452c:	6402                	ld	s0,0(sp)
    8000452e:	0141                	addi	sp,sp,16
    80004530:	8082                	ret

0000000080004532 <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    80004532:	1101                	addi	sp,sp,-32
    80004534:	ec06                	sd	ra,24(sp)
    80004536:	e822                	sd	s0,16(sp)
    80004538:	e426                	sd	s1,8(sp)
    8000453a:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    8000453c:	00021517          	auipc	a0,0x21
    80004540:	81450513          	addi	a0,a0,-2028 # 80024d50 <ftable>
    80004544:	f06fc0ef          	jal	80000c4a <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004548:	00021497          	auipc	s1,0x21
    8000454c:	82048493          	addi	s1,s1,-2016 # 80024d68 <ftable+0x18>
    80004550:	00021717          	auipc	a4,0x21
    80004554:	7b870713          	addi	a4,a4,1976 # 80025d08 <disk>
    if (f->ref == 0) {
    80004558:	40dc                	lw	a5,4(s1)
    8000455a:	cf89                	beqz	a5,80004574 <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    8000455c:	02848493          	addi	s1,s1,40
    80004560:	fee49ce3          	bne	s1,a4,80004558 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004564:	00020517          	auipc	a0,0x20
    80004568:	7ec50513          	addi	a0,a0,2028 # 80024d50 <ftable>
    8000456c:	f66fc0ef          	jal	80000cd2 <release>
  return 0;
    80004570:	4481                	li	s1,0
    80004572:	a809                	j	80004584 <filealloc+0x52>
      f->ref = 1;
    80004574:	4785                	li	a5,1
    80004576:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004578:	00020517          	auipc	a0,0x20
    8000457c:	7d850513          	addi	a0,a0,2008 # 80024d50 <ftable>
    80004580:	f52fc0ef          	jal	80000cd2 <release>
}
    80004584:	8526                	mv	a0,s1
    80004586:	60e2                	ld	ra,24(sp)
    80004588:	6442                	ld	s0,16(sp)
    8000458a:	64a2                	ld	s1,8(sp)
    8000458c:	6105                	addi	sp,sp,32
    8000458e:	8082                	ret

0000000080004590 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    80004590:	1101                	addi	sp,sp,-32
    80004592:	ec06                	sd	ra,24(sp)
    80004594:	e822                	sd	s0,16(sp)
    80004596:	e426                	sd	s1,8(sp)
    80004598:	1000                	addi	s0,sp,32
    8000459a:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    8000459c:	00020517          	auipc	a0,0x20
    800045a0:	7b450513          	addi	a0,a0,1972 # 80024d50 <ftable>
    800045a4:	ea6fc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    800045a8:	40dc                	lw	a5,4(s1)
    800045aa:	02f05063          	blez	a5,800045ca <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800045ae:	2785                	addiw	a5,a5,1
    800045b0:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800045b2:	00020517          	auipc	a0,0x20
    800045b6:	79e50513          	addi	a0,a0,1950 # 80024d50 <ftable>
    800045ba:	f18fc0ef          	jal	80000cd2 <release>
  return f;
}
    800045be:	8526                	mv	a0,s1
    800045c0:	60e2                	ld	ra,24(sp)
    800045c2:	6442                	ld	s0,16(sp)
    800045c4:	64a2                	ld	s1,8(sp)
    800045c6:	6105                	addi	sp,sp,32
    800045c8:	8082                	ret
    panic("filedup");
    800045ca:	00004517          	auipc	a0,0x4
    800045ce:	fbe50513          	addi	a0,a0,-66 # 80008588 <etext+0x588>
    800045d2:	a84fc0ef          	jal	80000856 <panic>

00000000800045d6 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800045d6:	7139                	addi	sp,sp,-64
    800045d8:	fc06                	sd	ra,56(sp)
    800045da:	f822                	sd	s0,48(sp)
    800045dc:	f426                	sd	s1,40(sp)
    800045de:	0080                	addi	s0,sp,64
    800045e0:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800045e2:	00020517          	auipc	a0,0x20
    800045e6:	76e50513          	addi	a0,a0,1902 # 80024d50 <ftable>
    800045ea:	e60fc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    800045ee:	40dc                	lw	a5,4(s1)
    800045f0:	04f05a63          	blez	a5,80004644 <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    800045f4:	37fd                	addiw	a5,a5,-1
    800045f6:	c0dc                	sw	a5,4(s1)
    800045f8:	06f04063          	bgtz	a5,80004658 <fileclose+0x82>
    800045fc:	f04a                	sd	s2,32(sp)
    800045fe:	ec4e                	sd	s3,24(sp)
    80004600:	e852                	sd	s4,16(sp)
    80004602:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004604:	0004a903          	lw	s2,0(s1)
    80004608:	0094c783          	lbu	a5,9(s1)
    8000460c:	89be                	mv	s3,a5
    8000460e:	689c                	ld	a5,16(s1)
    80004610:	8a3e                	mv	s4,a5
    80004612:	6c9c                	ld	a5,24(s1)
    80004614:	8abe                	mv	s5,a5
  f->ref = 0;
    80004616:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000461a:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    8000461e:	00020517          	auipc	a0,0x20
    80004622:	73250513          	addi	a0,a0,1842 # 80024d50 <ftable>
    80004626:	eacfc0ef          	jal	80000cd2 <release>

  if (ff.type == FD_PIPE) {
    8000462a:	4785                	li	a5,1
    8000462c:	04f90163          	beq	s2,a5,8000466e <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    80004630:	ffe9079b          	addiw	a5,s2,-2
    80004634:	4705                	li	a4,1
    80004636:	04f77563          	bgeu	a4,a5,80004680 <fileclose+0xaa>
    8000463a:	7902                	ld	s2,32(sp)
    8000463c:	69e2                	ld	s3,24(sp)
    8000463e:	6a42                	ld	s4,16(sp)
    80004640:	6aa2                	ld	s5,8(sp)
    80004642:	a00d                	j	80004664 <fileclose+0x8e>
    80004644:	f04a                	sd	s2,32(sp)
    80004646:	ec4e                	sd	s3,24(sp)
    80004648:	e852                	sd	s4,16(sp)
    8000464a:	e456                	sd	s5,8(sp)
    panic("fileclose");
    8000464c:	00004517          	auipc	a0,0x4
    80004650:	f4450513          	addi	a0,a0,-188 # 80008590 <etext+0x590>
    80004654:	a02fc0ef          	jal	80000856 <panic>
    release(&ftable.lock);
    80004658:	00020517          	auipc	a0,0x20
    8000465c:	6f850513          	addi	a0,a0,1784 # 80024d50 <ftable>
    80004660:	e72fc0ef          	jal	80000cd2 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004664:	70e2                	ld	ra,56(sp)
    80004666:	7442                	ld	s0,48(sp)
    80004668:	74a2                	ld	s1,40(sp)
    8000466a:	6121                	addi	sp,sp,64
    8000466c:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    8000466e:	85ce                	mv	a1,s3
    80004670:	8552                	mv	a0,s4
    80004672:	45c000ef          	jal	80004ace <pipeclose>
    80004676:	7902                	ld	s2,32(sp)
    80004678:	69e2                	ld	s3,24(sp)
    8000467a:	6a42                	ld	s4,16(sp)
    8000467c:	6aa2                	ld	s5,8(sp)
    8000467e:	b7dd                	j	80004664 <fileclose+0x8e>
    begin_op();
    80004680:	a9dff0ef          	jal	8000411c <begin_op>
    iput(ff.ip);
    80004684:	8556                	mv	a0,s5
    80004686:	9a0ff0ef          	jal	80003826 <iput>
    end_op();
    8000468a:	b1fff0ef          	jal	800041a8 <end_op>
    8000468e:	7902                	ld	s2,32(sp)
    80004690:	69e2                	ld	s3,24(sp)
    80004692:	6a42                	ld	s4,16(sp)
    80004694:	6aa2                	ld	s5,8(sp)
    80004696:	b7f9                	j	80004664 <fileclose+0x8e>

0000000080004698 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004698:	715d                	addi	sp,sp,-80
    8000469a:	e486                	sd	ra,72(sp)
    8000469c:	e0a2                	sd	s0,64(sp)
    8000469e:	fc26                	sd	s1,56(sp)
    800046a0:	f052                	sd	s4,32(sp)
    800046a2:	0880                	addi	s0,sp,80
    800046a4:	84aa                	mv	s1,a0
    800046a6:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    800046a8:	ac2fd0ef          	jal	8000196a <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    800046ac:	409c                	lw	a5,0(s1)
    800046ae:	37f9                	addiw	a5,a5,-2
    800046b0:	4705                	li	a4,1
    800046b2:	04f76963          	bltu	a4,a5,80004704 <filestat+0x6c>
    800046b6:	f84a                	sd	s2,48(sp)
    800046b8:	f44e                	sd	s3,40(sp)
    800046ba:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    800046bc:	fb840993          	addi	s3,s0,-72
    800046c0:	4661                	li	a2,24
    800046c2:	4581                	li	a1,0
    800046c4:	854e                	mv	a0,s3
    800046c6:	e44fc0ef          	jal	80000d0a <memset>
    ilock(f->ip);
    800046ca:	6c88                	ld	a0,24(s1)
    800046cc:	f61fe0ef          	jal	8000362c <ilock>
    stati(f->ip, &st);
    800046d0:	85ce                	mv	a1,s3
    800046d2:	6c88                	ld	a0,24(s1)
    800046d4:	b7cff0ef          	jal	80003a50 <stati>
    iunlock(f->ip);
    800046d8:	6c88                	ld	a0,24(s1)
    800046da:	810ff0ef          	jal	800036ea <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    800046de:	4761                	li	a4,24
    800046e0:	86ce                	mv	a3,s3
    800046e2:	8652                	mv	a2,s4
    800046e4:	04893583          	ld	a1,72(s2)
    800046e8:	05093503          	ld	a0,80(s2)
    800046ec:	ec1fc0ef          	jal	800015ac <copyout>
    800046f0:	41f5551b          	sraiw	a0,a0,0x1f
    800046f4:	7942                	ld	s2,48(sp)
    800046f6:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800046f8:	60a6                	ld	ra,72(sp)
    800046fa:	6406                	ld	s0,64(sp)
    800046fc:	74e2                	ld	s1,56(sp)
    800046fe:	7a02                	ld	s4,32(sp)
    80004700:	6161                	addi	sp,sp,80
    80004702:	8082                	ret
  return -1;
    80004704:	557d                	li	a0,-1
    80004706:	bfcd                	j	800046f8 <filestat+0x60>

0000000080004708 <fileinfo>:

/* MODULE 3: File Descriptor Info */
int
fileinfo(struct file *f, uint64 addr)
{
    80004708:	7139                	addi	sp,sp,-64
    8000470a:	fc06                	sd	ra,56(sp)
    8000470c:	f822                	sd	s0,48(sp)
    8000470e:	f426                	sd	s1,40(sp)
    80004710:	f04a                	sd	s2,32(sp)
    80004712:	0080                	addi	s0,sp,64
    80004714:	84aa                	mv	s1,a0
    80004716:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80004718:	a52fd0ef          	jal	8000196a <myproc>
  struct fd_info kinfo;

  if (f == 0 || p == 0)
    8000471c:	cce9                	beqz	s1,800047f6 <fileinfo+0xee>
    8000471e:	cd61                	beqz	a0,800047f6 <fileinfo+0xee>
    return -1;

  memset(&kinfo, 0, sizeof(kinfo));
    80004720:	02000613          	li	a2,32
    80004724:	4581                	li	a1,0
    80004726:	fc040513          	addi	a0,s0,-64
    8000472a:	de0fc0ef          	jal	80000d0a <memset>

  acquire(&ftable.lock);
    8000472e:	00020517          	auipc	a0,0x20
    80004732:	62250513          	addi	a0,a0,1570 # 80024d50 <ftable>
    80004736:	d14fc0ef          	jal	80000c4a <acquire>
  kinfo.ref = f->ref;
    8000473a:	40dc                	lw	a5,4(s1)
    8000473c:	fcf42223          	sw	a5,-60(s0)
  kinfo.readable = f->readable ? 1 : 0;
    80004740:	0084c783          	lbu	a5,8(s1)
    80004744:	00f037b3          	snez	a5,a5
    80004748:	fcf42423          	sw	a5,-56(s0)
  kinfo.writable = f->writable ? 1 : 0;
    8000474c:	0094c783          	lbu	a5,9(s1)
    80004750:	00f037b3          	snez	a5,a5
    80004754:	fcf42623          	sw	a5,-52(s0)

  if (f->type == FD_PIPE) {
    80004758:	409c                	lw	a5,0(s1)
    8000475a:	4705                	li	a4,1
    8000475c:	00e78b63          	beq	a5,a4,80004772 <fileinfo+0x6a>
    kinfo.offset = 0;
    kinfo.size = 0;
    kinfo.inum = 0;
    kinfo.major = 0;
    kinfo.minor = 0;
  } else if (f->type == FD_INODE) {
    80004760:	4709                	li	a4,2
    80004762:	04e78a63          	beq	a5,a4,800047b6 <fileinfo+0xae>
    kinfo.offset = f->off;
    if (f->ip) {
      kinfo.size = f->ip->size;
      kinfo.inum = f->ip->inum;
    }
  } else if (f->type == FD_DEVICE) {
    80004766:	470d                	li	a4,3
    80004768:	06e78563          	beq	a5,a4,800047d2 <fileinfo+0xca>
    if (f->ip) {
      kinfo.inum = f->ip->inum;
      kinfo.minor = f->ip->minor;
    }
  } else {
    kinfo.type = FD_TYPE_NONE;
    8000476c:	fc042023          	sw	zero,-64(s0)
    80004770:	a829                	j	8000478a <fileinfo+0x82>
    kinfo.type = FD_TYPE_PIPE;
    80004772:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    80004776:	fc042823          	sw	zero,-48(s0)
    kinfo.size = 0;
    8000477a:	fc042a23          	sw	zero,-44(s0)
    kinfo.inum = 0;
    8000477e:	fc042c23          	sw	zero,-40(s0)
    kinfo.major = 0;
    80004782:	fc041e23          	sh	zero,-36(s0)
    kinfo.minor = 0;
    80004786:	fc041f23          	sh	zero,-34(s0)
  }
  release(&ftable.lock);
    8000478a:	00020517          	auipc	a0,0x20
    8000478e:	5c650513          	addi	a0,a0,1478 # 80024d50 <ftable>
    80004792:	d40fc0ef          	jal	80000cd2 <release>

  if (either_copyout(1, addr, &kinfo, sizeof(kinfo)) < 0)
    80004796:	02000693          	li	a3,32
    8000479a:	fc040613          	addi	a2,s0,-64
    8000479e:	85ca                	mv	a1,s2
    800047a0:	4505                	li	a0,1
    800047a2:	bedfd0ef          	jal	8000238e <either_copyout>
    800047a6:	41f5551b          	sraiw	a0,a0,0x1f
    return -1;

  return 0;
}
    800047aa:	70e2                	ld	ra,56(sp)
    800047ac:	7442                	ld	s0,48(sp)
    800047ae:	74a2                	ld	s1,40(sp)
    800047b0:	7902                	ld	s2,32(sp)
    800047b2:	6121                	addi	sp,sp,64
    800047b4:	8082                	ret
    kinfo.type = FD_TYPE_INODE;
    800047b6:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = f->off;
    800047ba:	509c                	lw	a5,32(s1)
    800047bc:	fcf42823          	sw	a5,-48(s0)
    if (f->ip) {
    800047c0:	6c9c                	ld	a5,24(s1)
    800047c2:	d7e1                	beqz	a5,8000478a <fileinfo+0x82>
      kinfo.size = f->ip->size;
    800047c4:	47f8                	lw	a4,76(a5)
    800047c6:	fce42a23          	sw	a4,-44(s0)
      kinfo.inum = f->ip->inum;
    800047ca:	43dc                	lw	a5,4(a5)
    800047cc:	fcf42c23          	sw	a5,-40(s0)
    800047d0:	bf6d                	j	8000478a <fileinfo+0x82>
    kinfo.type = FD_TYPE_DEVICE;
    800047d2:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    800047d6:	fc042823          	sw	zero,-48(s0)
    kinfo.major = f->major;
    800047da:	0244d783          	lhu	a5,36(s1)
    800047de:	fcf41e23          	sh	a5,-36(s0)
    if (f->ip) {
    800047e2:	6c9c                	ld	a5,24(s1)
    800047e4:	d3dd                	beqz	a5,8000478a <fileinfo+0x82>
      kinfo.inum = f->ip->inum;
    800047e6:	43d8                	lw	a4,4(a5)
    800047e8:	fce42c23          	sw	a4,-40(s0)
      kinfo.minor = f->ip->minor;
    800047ec:	0487d783          	lhu	a5,72(a5)
    800047f0:	fcf41f23          	sh	a5,-34(s0)
    800047f4:	bf59                	j	8000478a <fileinfo+0x82>
    return -1;
    800047f6:	557d                	li	a0,-1
    800047f8:	bf4d                	j	800047aa <fileinfo+0xa2>

00000000800047fa <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800047fa:	7179                	addi	sp,sp,-48
    800047fc:	f406                	sd	ra,40(sp)
    800047fe:	f022                	sd	s0,32(sp)
    80004800:	e84a                	sd	s2,16(sp)
    80004802:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    80004804:	00854783          	lbu	a5,8(a0)
    80004808:	c3dd                	beqz	a5,800048ae <fileread+0xb4>
    8000480a:	ec26                	sd	s1,24(sp)
    8000480c:	e44e                	sd	s3,8(sp)
    8000480e:	84aa                	mv	s1,a0
    80004810:	892e                	mv	s2,a1
    80004812:	89b2                	mv	s3,a2
    80004814:	01f6579b          	srliw	a5,a2,0x1f
    80004818:	ebc9                	bnez	a5,800048aa <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    8000481a:	411c                	lw	a5,0(a0)
    8000481c:	4705                	li	a4,1
    8000481e:	04e78363          	beq	a5,a4,80004864 <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004822:	470d                	li	a4,3
    80004824:	04e78763          	beq	a5,a4,80004872 <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004828:	4709                	li	a4,2
    8000482a:	06e79a63          	bne	a5,a4,8000489e <fileread+0xa4>
    ilock(f->ip);
    8000482e:	6d08                	ld	a0,24(a0)
    80004830:	dfdfe0ef          	jal	8000362c <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004834:	874e                	mv	a4,s3
    80004836:	5094                	lw	a3,32(s1)
    80004838:	864a                	mv	a2,s2
    8000483a:	4585                	li	a1,1
    8000483c:	6c88                	ld	a0,24(s1)
    8000483e:	a40ff0ef          	jal	80003a7e <readi>
    80004842:	892a                	mv	s2,a0
    80004844:	00a05563          	blez	a0,8000484e <fileread+0x54>
      f->off += r;
    80004848:	509c                	lw	a5,32(s1)
    8000484a:	9fa9                	addw	a5,a5,a0
    8000484c:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    8000484e:	6c88                	ld	a0,24(s1)
    80004850:	e9bfe0ef          	jal	800036ea <iunlock>
    80004854:	64e2                	ld	s1,24(sp)
    80004856:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004858:	854a                	mv	a0,s2
    8000485a:	70a2                	ld	ra,40(sp)
    8000485c:	7402                	ld	s0,32(sp)
    8000485e:	6942                	ld	s2,16(sp)
    80004860:	6145                	addi	sp,sp,48
    80004862:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004864:	6908                	ld	a0,16(a0)
    80004866:	3e2000ef          	jal	80004c48 <piperead>
    8000486a:	892a                	mv	s2,a0
    8000486c:	64e2                	ld	s1,24(sp)
    8000486e:	69a2                	ld	s3,8(sp)
    80004870:	b7e5                	j	80004858 <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004872:	02451783          	lh	a5,36(a0)
    80004876:	03079693          	slli	a3,a5,0x30
    8000487a:	92c1                	srli	a3,a3,0x30
    8000487c:	4725                	li	a4,9
    8000487e:	02d76b63          	bltu	a4,a3,800048b4 <fileread+0xba>
    80004882:	0792                	slli	a5,a5,0x4
    80004884:	00020717          	auipc	a4,0x20
    80004888:	42c70713          	addi	a4,a4,1068 # 80024cb0 <devsw>
    8000488c:	97ba                	add	a5,a5,a4
    8000488e:	639c                	ld	a5,0(a5)
    80004890:	c79d                	beqz	a5,800048be <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    80004892:	4505                	li	a0,1
    80004894:	9782                	jalr	a5
    80004896:	892a                	mv	s2,a0
    80004898:	64e2                	ld	s1,24(sp)
    8000489a:	69a2                	ld	s3,8(sp)
    8000489c:	bf75                	j	80004858 <fileread+0x5e>
    panic("fileread");
    8000489e:	00004517          	auipc	a0,0x4
    800048a2:	d0250513          	addi	a0,a0,-766 # 800085a0 <etext+0x5a0>
    800048a6:	fb1fb0ef          	jal	80000856 <panic>
    800048aa:	64e2                	ld	s1,24(sp)
    800048ac:	69a2                	ld	s3,8(sp)
    return -1;
    800048ae:	57fd                	li	a5,-1
    800048b0:	893e                	mv	s2,a5
    800048b2:	b75d                	j	80004858 <fileread+0x5e>
      return -1;
    800048b4:	57fd                	li	a5,-1
    800048b6:	893e                	mv	s2,a5
    800048b8:	64e2                	ld	s1,24(sp)
    800048ba:	69a2                	ld	s3,8(sp)
    800048bc:	bf71                	j	80004858 <fileread+0x5e>
    800048be:	57fd                	li	a5,-1
    800048c0:	893e                	mv	s2,a5
    800048c2:	64e2                	ld	s1,24(sp)
    800048c4:	69a2                	ld	s3,8(sp)
    800048c6:	bf49                	j	80004858 <fileread+0x5e>

00000000800048c8 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    800048c8:	00954783          	lbu	a5,9(a0)
    800048cc:	12078b63          	beqz	a5,80004a02 <filewrite+0x13a>
{
    800048d0:	711d                	addi	sp,sp,-96
    800048d2:	ec86                	sd	ra,88(sp)
    800048d4:	e8a2                	sd	s0,80(sp)
    800048d6:	e0ca                	sd	s2,64(sp)
    800048d8:	f456                	sd	s5,40(sp)
    800048da:	f05a                	sd	s6,32(sp)
    800048dc:	1080                	addi	s0,sp,96
    800048de:	892a                	mv	s2,a0
    800048e0:	8b2e                	mv	s6,a1
    800048e2:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    800048e4:	01f6579b          	srliw	a5,a2,0x1f
    800048e8:	0e079d63          	bnez	a5,800049e2 <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    800048ec:	411c                	lw	a5,0(a0)
    800048ee:	4705                	li	a4,1
    800048f0:	02e78a63          	beq	a5,a4,80004924 <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800048f4:	470d                	li	a4,3
    800048f6:	02e78b63          	beq	a5,a4,8000492c <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    800048fa:	4709                	li	a4,2
    800048fc:	0ce79763          	bne	a5,a4,800049ca <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    80004900:	0ec05763          	blez	a2,800049ee <filewrite+0x126>
    80004904:	e4a6                	sd	s1,72(sp)
    80004906:	fc4e                	sd	s3,56(sp)
    80004908:	f852                	sd	s4,48(sp)
    8000490a:	ec5e                	sd	s7,24(sp)
    8000490c:	e862                	sd	s8,16(sp)
    8000490e:	e466                	sd	s9,8(sp)
    int i = 0;
    80004910:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    80004912:	6b85                	lui	s7,0x1
    80004914:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004918:	6785                	lui	a5,0x1
    8000491a:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    8000491e:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004920:	4c05                	li	s8,1
    80004922:	a8ad                	j	8000499c <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    80004924:	6908                	ld	a0,16(a0)
    80004926:	206000ef          	jal	80004b2c <pipewrite>
    8000492a:	a849                	j	800049bc <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    8000492c:	02451783          	lh	a5,36(a0)
    80004930:	03079693          	slli	a3,a5,0x30
    80004934:	92c1                	srli	a3,a3,0x30
    80004936:	4725                	li	a4,9
    80004938:	0ad76763          	bltu	a4,a3,800049e6 <filewrite+0x11e>
    8000493c:	0792                	slli	a5,a5,0x4
    8000493e:	00020717          	auipc	a4,0x20
    80004942:	37270713          	addi	a4,a4,882 # 80024cb0 <devsw>
    80004946:	97ba                	add	a5,a5,a4
    80004948:	679c                	ld	a5,8(a5)
    8000494a:	c3c5                	beqz	a5,800049ea <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    8000494c:	4505                	li	a0,1
    8000494e:	9782                	jalr	a5
    80004950:	a0b5                	j	800049bc <filewrite+0xf4>
      if (n1 > max)
    80004952:	2981                	sext.w	s3,s3
      begin_op();
    80004954:	fc8ff0ef          	jal	8000411c <begin_op>
      ilock(f->ip);
    80004958:	01893503          	ld	a0,24(s2)
    8000495c:	cd1fe0ef          	jal	8000362c <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004960:	874e                	mv	a4,s3
    80004962:	02092683          	lw	a3,32(s2)
    80004966:	016a0633          	add	a2,s4,s6
    8000496a:	85e2                	mv	a1,s8
    8000496c:	01893503          	ld	a0,24(s2)
    80004970:	a00ff0ef          	jal	80003b70 <writei>
    80004974:	84aa                	mv	s1,a0
    80004976:	00a05763          	blez	a0,80004984 <filewrite+0xbc>
        f->off += r;
    8000497a:	02092783          	lw	a5,32(s2)
    8000497e:	9fa9                	addw	a5,a5,a0
    80004980:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004984:	01893503          	ld	a0,24(s2)
    80004988:	d63fe0ef          	jal	800036ea <iunlock>
      end_op();
    8000498c:	81dff0ef          	jal	800041a8 <end_op>

      if (r != n1) {
    80004990:	00999d63          	bne	s3,s1,800049aa <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    80004994:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    80004998:	015a5963          	bge	s4,s5,800049aa <filewrite+0xe2>
      int n1 = n - i;
    8000499c:	414a87bb          	subw	a5,s5,s4
    800049a0:	89be                	mv	s3,a5
      if (n1 > max)
    800049a2:	fafbd8e3          	bge	s7,a5,80004952 <filewrite+0x8a>
    800049a6:	89e6                	mv	s3,s9
    800049a8:	b76d                	j	80004952 <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    800049aa:	054a9463          	bne	s5,s4,800049f2 <filewrite+0x12a>
    800049ae:	8556                	mv	a0,s5
    800049b0:	64a6                	ld	s1,72(sp)
    800049b2:	79e2                	ld	s3,56(sp)
    800049b4:	7a42                	ld	s4,48(sp)
    800049b6:	6be2                	ld	s7,24(sp)
    800049b8:	6c42                	ld	s8,16(sp)
    800049ba:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800049bc:	60e6                	ld	ra,88(sp)
    800049be:	6446                	ld	s0,80(sp)
    800049c0:	6906                	ld	s2,64(sp)
    800049c2:	7aa2                	ld	s5,40(sp)
    800049c4:	7b02                	ld	s6,32(sp)
    800049c6:	6125                	addi	sp,sp,96
    800049c8:	8082                	ret
    800049ca:	e4a6                	sd	s1,72(sp)
    800049cc:	fc4e                	sd	s3,56(sp)
    800049ce:	f852                	sd	s4,48(sp)
    800049d0:	ec5e                	sd	s7,24(sp)
    800049d2:	e862                	sd	s8,16(sp)
    800049d4:	e466                	sd	s9,8(sp)
    panic("filewrite");
    800049d6:	00004517          	auipc	a0,0x4
    800049da:	bda50513          	addi	a0,a0,-1062 # 800085b0 <etext+0x5b0>
    800049de:	e79fb0ef          	jal	80000856 <panic>
    return -1;
    800049e2:	557d                	li	a0,-1
    800049e4:	bfe1                	j	800049bc <filewrite+0xf4>
      return -1;
    800049e6:	557d                	li	a0,-1
    800049e8:	bfd1                	j	800049bc <filewrite+0xf4>
    800049ea:	557d                	li	a0,-1
    800049ec:	bfc1                	j	800049bc <filewrite+0xf4>
    ret = (i == n ? n : -1);
    800049ee:	8532                	mv	a0,a2
    800049f0:	b7f1                	j	800049bc <filewrite+0xf4>
    800049f2:	557d                	li	a0,-1
    800049f4:	64a6                	ld	s1,72(sp)
    800049f6:	79e2                	ld	s3,56(sp)
    800049f8:	7a42                	ld	s4,48(sp)
    800049fa:	6be2                	ld	s7,24(sp)
    800049fc:	6c42                	ld	s8,16(sp)
    800049fe:	6ca2                	ld	s9,8(sp)
    80004a00:	bf75                	j	800049bc <filewrite+0xf4>
    return -1;
    80004a02:	557d                	li	a0,-1
}
    80004a04:	8082                	ret

0000000080004a06 <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004a06:	7179                	addi	sp,sp,-48
    80004a08:	f406                	sd	ra,40(sp)
    80004a0a:	f022                	sd	s0,32(sp)
    80004a0c:	ec26                	sd	s1,24(sp)
    80004a0e:	e052                	sd	s4,0(sp)
    80004a10:	1800                	addi	s0,sp,48
    80004a12:	84aa                	mv	s1,a0
    80004a14:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004a16:	0005b023          	sd	zero,0(a1)
    80004a1a:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004a1e:	b15ff0ef          	jal	80004532 <filealloc>
    80004a22:	e088                	sd	a0,0(s1)
    80004a24:	c549                	beqz	a0,80004aae <pipealloc+0xa8>
    80004a26:	b0dff0ef          	jal	80004532 <filealloc>
    80004a2a:	00aa3023          	sd	a0,0(s4)
    80004a2e:	cd25                	beqz	a0,80004aa6 <pipealloc+0xa0>
    80004a30:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004a32:	93efc0ef          	jal	80000b70 <kalloc>
    80004a36:	892a                	mv	s2,a0
    80004a38:	c12d                	beqz	a0,80004a9a <pipealloc+0x94>
    80004a3a:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004a3c:	4985                	li	s3,1
    80004a3e:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004a42:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004a46:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004a4a:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004a4e:	00004597          	auipc	a1,0x4
    80004a52:	b7258593          	addi	a1,a1,-1166 # 800085c0 <etext+0x5c0>
    80004a56:	974fc0ef          	jal	80000bca <initlock>
  (*f0)->type = FD_PIPE;
    80004a5a:	609c                	ld	a5,0(s1)
    80004a5c:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004a60:	609c                	ld	a5,0(s1)
    80004a62:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004a66:	609c                	ld	a5,0(s1)
    80004a68:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004a6c:	609c                	ld	a5,0(s1)
    80004a6e:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004a72:	000a3783          	ld	a5,0(s4)
    80004a76:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004a7a:	000a3783          	ld	a5,0(s4)
    80004a7e:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004a82:	000a3783          	ld	a5,0(s4)
    80004a86:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004a8a:	000a3783          	ld	a5,0(s4)
    80004a8e:	0127b823          	sd	s2,16(a5)
  return 0;
    80004a92:	4501                	li	a0,0
    80004a94:	6942                	ld	s2,16(sp)
    80004a96:	69a2                	ld	s3,8(sp)
    80004a98:	a01d                	j	80004abe <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    80004a9a:	6088                	ld	a0,0(s1)
    80004a9c:	c119                	beqz	a0,80004aa2 <pipealloc+0x9c>
    80004a9e:	6942                	ld	s2,16(sp)
    80004aa0:	a029                	j	80004aaa <pipealloc+0xa4>
    80004aa2:	6942                	ld	s2,16(sp)
    80004aa4:	a029                	j	80004aae <pipealloc+0xa8>
    80004aa6:	6088                	ld	a0,0(s1)
    80004aa8:	c10d                	beqz	a0,80004aca <pipealloc+0xc4>
    fileclose(*f0);
    80004aaa:	b2dff0ef          	jal	800045d6 <fileclose>
  if (*f1)
    80004aae:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004ab2:	557d                	li	a0,-1
  if (*f1)
    80004ab4:	c789                	beqz	a5,80004abe <pipealloc+0xb8>
    fileclose(*f1);
    80004ab6:	853e                	mv	a0,a5
    80004ab8:	b1fff0ef          	jal	800045d6 <fileclose>
  return -1;
    80004abc:	557d                	li	a0,-1
}
    80004abe:	70a2                	ld	ra,40(sp)
    80004ac0:	7402                	ld	s0,32(sp)
    80004ac2:	64e2                	ld	s1,24(sp)
    80004ac4:	6a02                	ld	s4,0(sp)
    80004ac6:	6145                	addi	sp,sp,48
    80004ac8:	8082                	ret
  return -1;
    80004aca:	557d                	li	a0,-1
    80004acc:	bfcd                	j	80004abe <pipealloc+0xb8>

0000000080004ace <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004ace:	1101                	addi	sp,sp,-32
    80004ad0:	ec06                	sd	ra,24(sp)
    80004ad2:	e822                	sd	s0,16(sp)
    80004ad4:	e426                	sd	s1,8(sp)
    80004ad6:	e04a                	sd	s2,0(sp)
    80004ad8:	1000                	addi	s0,sp,32
    80004ada:	84aa                	mv	s1,a0
    80004adc:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004ade:	96cfc0ef          	jal	80000c4a <acquire>
  if (writable) {
    80004ae2:	02090763          	beqz	s2,80004b10 <pipeclose+0x42>
    pi->writeopen = 0;
    80004ae6:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004aea:	21848513          	addi	a0,s1,536
    80004aee:	d5efd0ef          	jal	8000204c <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004af2:	2204a783          	lw	a5,544(s1)
    80004af6:	e781                	bnez	a5,80004afe <pipeclose+0x30>
    80004af8:	2244a783          	lw	a5,548(s1)
    80004afc:	c38d                	beqz	a5,80004b1e <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80004afe:	8526                	mv	a0,s1
    80004b00:	9d2fc0ef          	jal	80000cd2 <release>
}
    80004b04:	60e2                	ld	ra,24(sp)
    80004b06:	6442                	ld	s0,16(sp)
    80004b08:	64a2                	ld	s1,8(sp)
    80004b0a:	6902                	ld	s2,0(sp)
    80004b0c:	6105                	addi	sp,sp,32
    80004b0e:	8082                	ret
    pi->readopen = 0;
    80004b10:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004b14:	21c48513          	addi	a0,s1,540
    80004b18:	d34fd0ef          	jal	8000204c <wakeup>
    80004b1c:	bfd9                	j	80004af2 <pipeclose+0x24>
    release(&pi->lock);
    80004b1e:	8526                	mv	a0,s1
    80004b20:	9b2fc0ef          	jal	80000cd2 <release>
    kfree((char *)pi);
    80004b24:	8526                	mv	a0,s1
    80004b26:	f63fb0ef          	jal	80000a88 <kfree>
    80004b2a:	bfe9                	j	80004b04 <pipeclose+0x36>

0000000080004b2c <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004b2c:	7159                	addi	sp,sp,-112
    80004b2e:	f486                	sd	ra,104(sp)
    80004b30:	f0a2                	sd	s0,96(sp)
    80004b32:	eca6                	sd	s1,88(sp)
    80004b34:	e8ca                	sd	s2,80(sp)
    80004b36:	e4ce                	sd	s3,72(sp)
    80004b38:	e0d2                	sd	s4,64(sp)
    80004b3a:	fc56                	sd	s5,56(sp)
    80004b3c:	1880                	addi	s0,sp,112
    80004b3e:	84aa                	mv	s1,a0
    80004b40:	8aae                	mv	s5,a1
    80004b42:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004b44:	e27fc0ef          	jal	8000196a <myproc>
    80004b48:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004b4a:	8526                	mv	a0,s1
    80004b4c:	8fefc0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004b50:	0f405a63          	blez	s4,80004c44 <pipewrite+0x118>
    80004b54:	f85a                	sd	s6,48(sp)
    80004b56:	f45e                	sd	s7,40(sp)
    80004b58:	f062                	sd	s8,32(sp)
    80004b5a:	ec66                	sd	s9,24(sp)
    80004b5c:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004b5e:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004b60:	f9f40c13          	addi	s8,s0,-97
    80004b64:	4b85                	li	s7,1
    80004b66:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004b68:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80004b6c:	21c48c93          	addi	s9,s1,540
    80004b70:	a0a1                	j	80004bb8 <pipewrite+0x8c>
      release(&pi->lock);
    80004b72:	8526                	mv	a0,s1
    80004b74:	95efc0ef          	jal	80000cd2 <release>
      return -1;
    80004b78:	597d                	li	s2,-1
    80004b7a:	7b42                	ld	s6,48(sp)
    80004b7c:	7ba2                	ld	s7,40(sp)
    80004b7e:	7c02                	ld	s8,32(sp)
    80004b80:	6ce2                	ld	s9,24(sp)
    80004b82:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004b84:	854a                	mv	a0,s2
    80004b86:	70a6                	ld	ra,104(sp)
    80004b88:	7406                	ld	s0,96(sp)
    80004b8a:	64e6                	ld	s1,88(sp)
    80004b8c:	6946                	ld	s2,80(sp)
    80004b8e:	69a6                	ld	s3,72(sp)
    80004b90:	6a06                	ld	s4,64(sp)
    80004b92:	7ae2                	ld	s5,56(sp)
    80004b94:	6165                	addi	sp,sp,112
    80004b96:	8082                	ret
      wakeup(&pi->nread);
    80004b98:	856a                	mv	a0,s10
    80004b9a:	cb2fd0ef          	jal	8000204c <wakeup>
      sleep_prepare(&pi->nwrite);
    80004b9e:	8566                	mv	a0,s9
    80004ba0:	c40fd0ef          	jal	80001fe0 <sleep_prepare>
      release(&pi->lock);
    80004ba4:	8526                	mv	a0,s1
    80004ba6:	92cfc0ef          	jal	80000cd2 <release>
      sleep();
    80004baa:	c72fd0ef          	jal	8000201c <sleep>
      acquire(&pi->lock);
    80004bae:	8526                	mv	a0,s1
    80004bb0:	89afc0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004bb4:	07495b63          	bge	s2,s4,80004c2a <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004bb8:	2204a783          	lw	a5,544(s1)
    80004bbc:	dbdd                	beqz	a5,80004b72 <pipewrite+0x46>
    80004bbe:	854e                	mv	a0,s3
    80004bc0:	e9afd0ef          	jal	8000225a <killed>
    80004bc4:	f55d                	bnez	a0,80004b72 <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004bc6:	2184a783          	lw	a5,536(s1)
    80004bca:	21c4a703          	lw	a4,540(s1)
    80004bce:	2007879b          	addiw	a5,a5,512
    80004bd2:	fcf703e3          	beq	a4,a5,80004b98 <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004bd6:	875e                	mv	a4,s7
    80004bd8:	015906b3          	add	a3,s2,s5
    80004bdc:	8662                	mv	a2,s8
    80004bde:	0489b583          	ld	a1,72(s3)
    80004be2:	0509b503          	ld	a0,80(s3)
    80004be6:	a8dfc0ef          	jal	80001672 <copyin>
    80004bea:	03650163          	beq	a0,s6,80004c0c <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004bee:	21c4a783          	lw	a5,540(s1)
    80004bf2:	0017871b          	addiw	a4,a5,1
    80004bf6:	20e4ae23          	sw	a4,540(s1)
    80004bfa:	1ff7f793          	andi	a5,a5,511
    80004bfe:	97a6                	add	a5,a5,s1
    80004c00:	f9f44703          	lbu	a4,-97(s0)
    80004c04:	00e78c23          	sb	a4,24(a5)
      i++;
    80004c08:	2905                	addiw	s2,s2,1
    80004c0a:	b76d                	j	80004bb4 <pipewrite+0x88>
        if (i == 0)
    80004c0c:	00090863          	beqz	s2,80004c1c <pipewrite+0xf0>
    80004c10:	7b42                	ld	s6,48(sp)
    80004c12:	7ba2                	ld	s7,40(sp)
    80004c14:	7c02                	ld	s8,32(sp)
    80004c16:	6ce2                	ld	s9,24(sp)
    80004c18:	6d42                	ld	s10,16(sp)
    80004c1a:	a829                	j	80004c34 <pipewrite+0x108>
          i = -1;
    80004c1c:	892a                	mv	s2,a0
        break;
    80004c1e:	7b42                	ld	s6,48(sp)
    80004c20:	7ba2                	ld	s7,40(sp)
    80004c22:	7c02                	ld	s8,32(sp)
    80004c24:	6ce2                	ld	s9,24(sp)
    80004c26:	6d42                	ld	s10,16(sp)
    80004c28:	a031                	j	80004c34 <pipewrite+0x108>
    80004c2a:	7b42                	ld	s6,48(sp)
    80004c2c:	7ba2                	ld	s7,40(sp)
    80004c2e:	7c02                	ld	s8,32(sp)
    80004c30:	6ce2                	ld	s9,24(sp)
    80004c32:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004c34:	21848513          	addi	a0,s1,536
    80004c38:	c14fd0ef          	jal	8000204c <wakeup>
  release(&pi->lock);
    80004c3c:	8526                	mv	a0,s1
    80004c3e:	894fc0ef          	jal	80000cd2 <release>
  return i;
    80004c42:	b789                	j	80004b84 <pipewrite+0x58>
  int i = 0;
    80004c44:	4901                	li	s2,0
    80004c46:	b7fd                	j	80004c34 <pipewrite+0x108>

0000000080004c48 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004c48:	711d                	addi	sp,sp,-96
    80004c4a:	ec86                	sd	ra,88(sp)
    80004c4c:	e8a2                	sd	s0,80(sp)
    80004c4e:	e4a6                	sd	s1,72(sp)
    80004c50:	e0ca                	sd	s2,64(sp)
    80004c52:	fc4e                	sd	s3,56(sp)
    80004c54:	f852                	sd	s4,48(sp)
    80004c56:	f456                	sd	s5,40(sp)
    80004c58:	1080                	addi	s0,sp,96
    80004c5a:	84aa                	mv	s1,a0
    80004c5c:	89ae                	mv	s3,a1
    80004c5e:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004c60:	d0bfc0ef          	jal	8000196a <myproc>
    80004c64:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004c66:	8526                	mv	a0,s1
    80004c68:	fe3fb0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004c6c:	0d505263          	blez	s5,80004d30 <piperead+0xe8>
    80004c70:	2184a703          	lw	a4,536(s1)
    80004c74:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004c78:	21848a13          	addi	s4,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004c7c:	02f71e63          	bne	a4,a5,80004cb8 <piperead+0x70>
    80004c80:	2244a783          	lw	a5,548(s1)
    80004c84:	c3b9                	beqz	a5,80004cca <piperead+0x82>
    if (killed(pr)) {
    80004c86:	854a                	mv	a0,s2
    80004c88:	dd2fd0ef          	jal	8000225a <killed>
    80004c8c:	e915                	bnez	a0,80004cc0 <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004c8e:	8552                	mv	a0,s4
    80004c90:	b50fd0ef          	jal	80001fe0 <sleep_prepare>
    release(&pi->lock);
    80004c94:	8526                	mv	a0,s1
    80004c96:	83cfc0ef          	jal	80000cd2 <release>
    sleep();
    80004c9a:	b82fd0ef          	jal	8000201c <sleep>
    acquire(&pi->lock);
    80004c9e:	8526                	mv	a0,s1
    80004ca0:	fabfb0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004ca4:	2184a703          	lw	a4,536(s1)
    80004ca8:	21c4a783          	lw	a5,540(s1)
    80004cac:	fcf70ae3          	beq	a4,a5,80004c80 <piperead+0x38>
    80004cb0:	f05a                	sd	s6,32(sp)
    80004cb2:	ec5e                	sd	s7,24(sp)
    80004cb4:	e862                	sd	s8,16(sp)
    80004cb6:	a829                	j	80004cd0 <piperead+0x88>
    80004cb8:	f05a                	sd	s6,32(sp)
    80004cba:	ec5e                	sd	s7,24(sp)
    80004cbc:	e862                	sd	s8,16(sp)
    80004cbe:	a809                	j	80004cd0 <piperead+0x88>
      release(&pi->lock);
    80004cc0:	8526                	mv	a0,s1
    80004cc2:	810fc0ef          	jal	80000cd2 <release>
      return -1;
    80004cc6:	5a7d                	li	s4,-1
    80004cc8:	a8a5                	j	80004d40 <piperead+0xf8>
    80004cca:	f05a                	sd	s6,32(sp)
    80004ccc:	ec5e                	sd	s7,24(sp)
    80004cce:	e862                	sd	s8,16(sp)
{
    80004cd0:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004cd2:	faf40c13          	addi	s8,s0,-81
    80004cd6:	4b85                	li	s7,1
    80004cd8:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80004cda:	2184a783          	lw	a5,536(s1)
    80004cde:	21c4a703          	lw	a4,540(s1)
    80004ce2:	06f70e63          	beq	a4,a5,80004d5e <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    80004ce6:	1ff7f793          	andi	a5,a5,511
    80004cea:	97a6                	add	a5,a5,s1
    80004cec:	0187c783          	lbu	a5,24(a5)
    80004cf0:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004cf4:	875e                	mv	a4,s7
    80004cf6:	86e2                	mv	a3,s8
    80004cf8:	864e                	mv	a2,s3
    80004cfa:	04893583          	ld	a1,72(s2)
    80004cfe:	05093503          	ld	a0,80(s2)
    80004d02:	8abfc0ef          	jal	800015ac <copyout>
    80004d06:	01650f63          	beq	a0,s6,80004d24 <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004d0a:	2184a783          	lw	a5,536(s1)
    80004d0e:	2785                	addiw	a5,a5,1
    80004d10:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004d14:	2a05                	addiw	s4,s4,1
    80004d16:	0985                	addi	s3,s3,1
    80004d18:	fd4a91e3          	bne	s5,s4,80004cda <piperead+0x92>
    80004d1c:	7b02                	ld	s6,32(sp)
    80004d1e:	6be2                	ld	s7,24(sp)
    80004d20:	6c42                	ld	s8,16(sp)
    80004d22:	a801                	j	80004d32 <piperead+0xea>
      if (i == 0)
    80004d24:	020a0863          	beqz	s4,80004d54 <piperead+0x10c>
    80004d28:	7b02                	ld	s6,32(sp)
    80004d2a:	6be2                	ld	s7,24(sp)
    80004d2c:	6c42                	ld	s8,16(sp)
    80004d2e:	a011                	j	80004d32 <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004d30:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004d32:	21c48513          	addi	a0,s1,540
    80004d36:	b16fd0ef          	jal	8000204c <wakeup>
  release(&pi->lock);
    80004d3a:	8526                	mv	a0,s1
    80004d3c:	f97fb0ef          	jal	80000cd2 <release>
  return i;
}
    80004d40:	8552                	mv	a0,s4
    80004d42:	60e6                	ld	ra,88(sp)
    80004d44:	6446                	ld	s0,80(sp)
    80004d46:	64a6                	ld	s1,72(sp)
    80004d48:	6906                	ld	s2,64(sp)
    80004d4a:	79e2                	ld	s3,56(sp)
    80004d4c:	7a42                	ld	s4,48(sp)
    80004d4e:	7aa2                	ld	s5,40(sp)
    80004d50:	6125                	addi	sp,sp,96
    80004d52:	8082                	ret
        i = -1;
    80004d54:	8a2a                	mv	s4,a0
    80004d56:	7b02                	ld	s6,32(sp)
    80004d58:	6be2                	ld	s7,24(sp)
    80004d5a:	6c42                	ld	s8,16(sp)
    80004d5c:	bfd9                	j	80004d32 <piperead+0xea>
    80004d5e:	7b02                	ld	s6,32(sp)
    80004d60:	6be2                	ld	s7,24(sp)
    80004d62:	6c42                	ld	s8,16(sp)
    80004d64:	b7f9                	j	80004d32 <piperead+0xea>

0000000080004d66 <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004d66:	1141                	addi	sp,sp,-16
    80004d68:	e406                	sd	ra,8(sp)
    80004d6a:	e022                	sd	s0,0(sp)
    80004d6c:	0800                	addi	s0,sp,16
    80004d6e:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80004d70:	0035151b          	slliw	a0,a0,0x3
    80004d74:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80004d76:	8b89                	andi	a5,a5,2
    80004d78:	c399                	beqz	a5,80004d7e <flags2perm+0x18>
    perm |= PTE_W;
    80004d7a:	00456513          	ori	a0,a0,4
  return perm;
}
    80004d7e:	60a2                	ld	ra,8(sp)
    80004d80:	6402                	ld	s0,0(sp)
    80004d82:	0141                	addi	sp,sp,16
    80004d84:	8082                	ret

0000000080004d86 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004d86:	df010113          	addi	sp,sp,-528
    80004d8a:	20113423          	sd	ra,520(sp)
    80004d8e:	20813023          	sd	s0,512(sp)
    80004d92:	ffa6                	sd	s1,504(sp)
    80004d94:	fbca                	sd	s2,496(sp)
    80004d96:	0c00                	addi	s0,sp,528
    80004d98:	892a                	mv	s2,a0
    80004d9a:	e0a43023          	sd	a0,-512(s0)
    80004d9e:	e0b43423          	sd	a1,-504(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004da2:	bc9fc0ef          	jal	8000196a <myproc>
    80004da6:	84aa                	mv	s1,a0

  begin_op();
    80004da8:	b74ff0ef          	jal	8000411c <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004dac:	854a                	mv	a0,s2
    80004dae:	990ff0ef          	jal	80003f3e <namei>
    80004db2:	c125                	beqz	a0,80004e12 <kexec+0x8c>
    80004db4:	f7ce                	sd	s3,488(sp)
    80004db6:	89aa                	mv	s3,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004db8:	875fe0ef          	jal	8000362c <ilock>

  // MODULE 5: Enforce execute permission
  if (check_perm(ip, PERM_EXEC) < 0)
    80004dbc:	4585                	li	a1,1
    80004dbe:	854e                	mv	a0,s3
    80004dc0:	96bfe0ef          	jal	8000372a <check_perm>
    80004dc4:	02054763          	bltz	a0,80004df2 <kexec+0x6c>
    goto bad;

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004dc8:	04000713          	li	a4,64
    80004dcc:	4681                	li	a3,0
    80004dce:	e5040613          	addi	a2,s0,-432
    80004dd2:	4581                	li	a1,0
    80004dd4:	854e                	mv	a0,s3
    80004dd6:	ca9fe0ef          	jal	80003a7e <readi>
    80004dda:	04000793          	li	a5,64
    80004dde:	00f51a63          	bne	a0,a5,80004df2 <kexec+0x6c>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004de2:	e5042703          	lw	a4,-432(s0)
    80004de6:	464c47b7          	lui	a5,0x464c4
    80004dea:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004dee:	02f70663          	beq	a4,a5,80004e1a <kexec+0x94>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80004df2:	854e                	mv	a0,s3
    80004df4:	b05fe0ef          	jal	800038f8 <iunlockput>
    end_op();
    80004df8:	bb0ff0ef          	jal	800041a8 <end_op>
  }
  return -1;
    80004dfc:	557d                	li	a0,-1
    80004dfe:	79be                	ld	s3,488(sp)
}
    80004e00:	20813083          	ld	ra,520(sp)
    80004e04:	20013403          	ld	s0,512(sp)
    80004e08:	74fe                	ld	s1,504(sp)
    80004e0a:	795e                	ld	s2,496(sp)
    80004e0c:	21010113          	addi	sp,sp,528
    80004e10:	8082                	ret
    end_op();
    80004e12:	b96ff0ef          	jal	800041a8 <end_op>
    return -1;
    80004e16:	557d                	li	a0,-1
    80004e18:	b7e5                	j	80004e00 <kexec+0x7a>
    80004e1a:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004e1c:	8526                	mv	a0,s1
    80004e1e:	c53fc0ef          	jal	80001a70 <proc_pagetable>
    80004e22:	8b2a                	mv	s6,a0
    80004e24:	26050e63          	beqz	a0,800050a0 <kexec+0x31a>
    80004e28:	f3d2                	sd	s4,480(sp)
    80004e2a:	efd6                	sd	s5,472(sp)
    80004e2c:	e7de                	sd	s7,456(sp)
    80004e2e:	e3e2                	sd	s8,448(sp)
    80004e30:	ff66                	sd	s9,440(sp)
    80004e32:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004e34:	e8845783          	lhu	a5,-376(s0)
    80004e38:	14078063          	beqz	a5,80004f78 <kexec+0x1f2>
    80004e3c:	f76e                	sd	s11,424(sp)
    80004e3e:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004e42:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004e44:	4d01                	li	s10,0
    if (ph.vaddr % PGSIZE != 0)
    80004e46:	6c85                	lui	s9,0x1
    80004e48:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004e4c:	def43823          	sd	a5,-528(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80004e50:	6a85                	lui	s5,0x1
    80004e52:	a8b1                	j	80004eae <kexec+0x128>
      panic("loadseg: address should exist");
    80004e54:	00003517          	auipc	a0,0x3
    80004e58:	77450513          	addi	a0,a0,1908 # 800085c8 <etext+0x5c8>
    80004e5c:	9fbfb0ef          	jal	80000856 <panic>
    if (sz - i < PGSIZE)
    80004e60:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80004e62:	874a                	mv	a4,s2
    80004e64:	009b86bb          	addw	a3,s7,s1
    80004e68:	4581                	li	a1,0
    80004e6a:	854e                	mv	a0,s3
    80004e6c:	c13fe0ef          	jal	80003a7e <readi>
    80004e70:	22a91c63          	bne	s2,a0,800050a8 <kexec+0x322>
  for (i = 0; i < sz; i += PGSIZE) {
    80004e74:	009a84bb          	addw	s1,s5,s1
    80004e78:	0344f263          	bgeu	s1,s4,80004e9c <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80004e7c:	02049593          	slli	a1,s1,0x20
    80004e80:	9181                	srli	a1,a1,0x20
    80004e82:	95e2                	add	a1,a1,s8
    80004e84:	855a                	mv	a0,s6
    80004e86:	9bcfc0ef          	jal	80001042 <walkaddr>
    80004e8a:	862a                	mv	a2,a0
    if (pa == 0)
    80004e8c:	d561                	beqz	a0,80004e54 <kexec+0xce>
    if (sz - i < PGSIZE)
    80004e8e:	409a07bb          	subw	a5,s4,s1
    80004e92:	893e                	mv	s2,a5
    80004e94:	fcfcf6e3          	bgeu	s9,a5,80004e60 <kexec+0xda>
    80004e98:	8956                	mv	s2,s5
    80004e9a:	b7d9                	j	80004e60 <kexec+0xda>
    sz = sz1;
    80004e9c:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004ea0:	2d05                	addiw	s10,s10,1
    80004ea2:	038d869b          	addiw	a3,s11,56
    80004ea6:	e8845783          	lhu	a5,-376(s0)
    80004eaa:	06fd5f63          	bge	s10,a5,80004f28 <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004eae:	8db6                	mv	s11,a3
    80004eb0:	03800713          	li	a4,56
    80004eb4:	e1840613          	addi	a2,s0,-488
    80004eb8:	4581                	li	a1,0
    80004eba:	854e                	mv	a0,s3
    80004ebc:	bc3fe0ef          	jal	80003a7e <readi>
    80004ec0:	03800793          	li	a5,56
    80004ec4:	1ef51063          	bne	a0,a5,800050a4 <kexec+0x31e>
    if (ph.type != ELF_PROG_LOAD)
    80004ec8:	e1842783          	lw	a5,-488(s0)
    80004ecc:	4705                	li	a4,1
    80004ece:	fce799e3          	bne	a5,a4,80004ea0 <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    80004ed2:	e4043483          	ld	s1,-448(s0)
    80004ed6:	e3843783          	ld	a5,-456(s0)
    80004eda:	1ef4e563          	bltu	s1,a5,800050c4 <kexec+0x33e>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80004ede:	e2843783          	ld	a5,-472(s0)
    80004ee2:	94be                	add	s1,s1,a5
    80004ee4:	1ef4e363          	bltu	s1,a5,800050ca <kexec+0x344>
    if (ph.vaddr % PGSIZE != 0)
    80004ee8:	df043703          	ld	a4,-528(s0)
    80004eec:	8ff9                	and	a5,a5,a4
    80004eee:	1e079163          	bnez	a5,800050d0 <kexec+0x34a>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80004ef2:	e1c42503          	lw	a0,-484(s0)
    80004ef6:	e71ff0ef          	jal	80004d66 <flags2perm>
    80004efa:	86aa                	mv	a3,a0
    80004efc:	8626                	mv	a2,s1
    80004efe:	85ca                	mv	a1,s2
    80004f00:	855a                	mv	a0,s6
    80004f02:	c16fc0ef          	jal	80001318 <uvmalloc>
    80004f06:	dea43c23          	sd	a0,-520(s0)
    80004f0a:	1c050663          	beqz	a0,800050d6 <kexec+0x350>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004f0e:	e3842a03          	lw	s4,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004f12:	000a0863          	beqz	s4,80004f22 <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004f16:	e2843c03          	ld	s8,-472(s0)
    80004f1a:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004f1e:	4481                	li	s1,0
    80004f20:	bfb1                	j	80004e7c <kexec+0xf6>
    sz = sz1;
    80004f22:	df843903          	ld	s2,-520(s0)
    80004f26:	bfad                	j	80004ea0 <kexec+0x11a>
    80004f28:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004f2a:	854e                	mv	a0,s3
    80004f2c:	9cdfe0ef          	jal	800038f8 <iunlockput>
  end_op();
    80004f30:	a78ff0ef          	jal	800041a8 <end_op>
  p = myproc();
    80004f34:	a37fc0ef          	jal	8000196a <myproc>
    80004f38:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004f3a:	04853a83          	ld	s5,72(a0)
  sz = PGROUNDUP(sz);
    80004f3e:	6c05                	lui	s8,0x1
    80004f40:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    80004f42:	9c4a                	add	s8,s8,s2
    80004f44:	77fd                	lui	a5,0xfffff
    80004f46:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80004f4a:	4691                	li	a3,4
    80004f4c:	6609                	lui	a2,0x2
    80004f4e:	9662                	add	a2,a2,s8
    80004f50:	85e2                	mv	a1,s8
    80004f52:	855a                	mv	a0,s6
    80004f54:	bc4fc0ef          	jal	80001318 <uvmalloc>
    80004f58:	892a                	mv	s2,a0
    80004f5a:	e10d                	bnez	a0,80004f7c <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    80004f5c:	85e2                	mv	a1,s8
    80004f5e:	855a                	mv	a0,s6
    80004f60:	b95fc0ef          	jal	80001af4 <proc_freepagetable>
  return -1;
    80004f64:	557d                	li	a0,-1
    80004f66:	79be                	ld	s3,488(sp)
    80004f68:	7a1e                	ld	s4,480(sp)
    80004f6a:	6afe                	ld	s5,472(sp)
    80004f6c:	6b5e                	ld	s6,464(sp)
    80004f6e:	6bbe                	ld	s7,456(sp)
    80004f70:	6c1e                	ld	s8,448(sp)
    80004f72:	7cfa                	ld	s9,440(sp)
    80004f74:	7d5a                	ld	s10,432(sp)
    80004f76:	b569                	j	80004e00 <kexec+0x7a>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004f78:	4901                	li	s2,0
    80004f7a:	bf45                	j	80004f2a <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80004f7c:	75f9                	lui	a1,0xffffe
    80004f7e:	95aa                	add	a1,a1,a0
    80004f80:	855a                	mv	a0,s6
    80004f82:	d68fc0ef          	jal	800014ea <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004f86:	80090a13          	addi	s4,s2,-2048
    80004f8a:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    80004f8e:	e0843783          	ld	a5,-504(s0)
    80004f92:	6388                	ld	a0,0(a5)
    80004f94:	c555                	beqz	a0,80005040 <kexec+0x2ba>
  sp = sz;
    80004f96:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80004f98:	4481                	li	s1,0
    ustack[argc] = sp;
    80004f9a:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80004f9e:	ef7fb0ef          	jal	80000e94 <strlen>
    80004fa2:	0015079b          	addiw	a5,a0,1
    80004fa6:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004faa:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80004fae:	134c6763          	bltu	s8,s4,800050dc <kexec+0x356>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004fb2:	e0843d03          	ld	s10,-504(s0)
    80004fb6:	000d3c83          	ld	s9,0(s10)
    80004fba:	8566                	mv	a0,s9
    80004fbc:	ed9fb0ef          	jal	80000e94 <strlen>
    80004fc0:	0015071b          	addiw	a4,a0,1
    80004fc4:	86e6                	mv	a3,s9
    80004fc6:	8662                	mv	a2,s8
    80004fc8:	85ca                	mv	a1,s2
    80004fca:	855a                	mv	a0,s6
    80004fcc:	de0fc0ef          	jal	800015ac <copyout>
    80004fd0:	10054863          	bltz	a0,800050e0 <kexec+0x35a>
    ustack[argc] = sp;
    80004fd4:	00349793          	slli	a5,s1,0x3
    80004fd8:	97de                	add	a5,a5,s7
    80004fda:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffd7ee8>
  for (argc = 0; argv[argc]; argc++) {
    80004fde:	0485                	addi	s1,s1,1
    80004fe0:	008d0793          	addi	a5,s10,8
    80004fe4:	e0f43423          	sd	a5,-504(s0)
    80004fe8:	008d3503          	ld	a0,8(s10)
    80004fec:	f94d                	bnez	a0,80004f9e <kexec+0x218>
  ustack[argc] = 0;
    80004fee:	00349793          	slli	a5,s1,0x3
    80004ff2:	fa078793          	addi	a5,a5,-96
    80004ff6:	ff040713          	addi	a4,s0,-16
    80004ffa:	97ba                	add	a5,a5,a4
    80004ffc:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80005000:	00349713          	slli	a4,s1,0x3
    80005004:	0721                	addi	a4,a4,8
    80005006:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    8000500a:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    8000500e:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    80005010:	f54be6e3          	bltu	s7,s4,80004f5c <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80005014:	e9040693          	addi	a3,s0,-368
    80005018:	865e                	mv	a2,s7
    8000501a:	85ca                	mv	a1,s2
    8000501c:	855a                	mv	a0,s6
    8000501e:	d8efc0ef          	jal	800015ac <copyout>
    80005022:	f2054de3          	bltz	a0,80004f5c <kexec+0x1d6>
  p->trapframe->a1 = sp;
    80005026:	0589b783          	ld	a5,88(s3)
    8000502a:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    8000502e:	e0043783          	ld	a5,-512(s0)
    80005032:	0007c703          	lbu	a4,0(a5)
    80005036:	c30d                	beqz	a4,80005058 <kexec+0x2d2>
    80005038:	0785                	addi	a5,a5,1
    if (*s == '/')
    8000503a:	02f00693          	li	a3,47
    8000503e:	a801                	j	8000504e <kexec+0x2c8>
  sp = sz;
    80005040:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80005042:	4481                	li	s1,0
    80005044:	b76d                	j	80004fee <kexec+0x268>
  for (last = s = path; *s; s++)
    80005046:	0785                	addi	a5,a5,1
    80005048:	fff7c703          	lbu	a4,-1(a5)
    8000504c:	c711                	beqz	a4,80005058 <kexec+0x2d2>
    if (*s == '/')
    8000504e:	fed71ce3          	bne	a4,a3,80005046 <kexec+0x2c0>
      last = s + 1;
    80005052:	e0f43023          	sd	a5,-512(s0)
    80005056:	bfc5                	j	80005046 <kexec+0x2c0>
  safestrcpy(p->name, last, sizeof(p->name));
    80005058:	4641                	li	a2,16
    8000505a:	e0043583          	ld	a1,-512(s0)
    8000505e:	15898513          	addi	a0,s3,344
    80005062:	dfdfb0ef          	jal	80000e5e <safestrcpy>
  oldpagetable = p->pagetable;
    80005066:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    8000506a:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    8000506e:	0529b423          	sd	s2,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80005072:	0589b783          	ld	a5,88(s3)
    80005076:	e6843703          	ld	a4,-408(s0)
    8000507a:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    8000507c:	0589b783          	ld	a5,88(s3)
    80005080:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80005084:	85d6                	mv	a1,s5
    80005086:	a6ffc0ef          	jal	80001af4 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    8000508a:	0004851b          	sext.w	a0,s1
    8000508e:	79be                	ld	s3,488(sp)
    80005090:	7a1e                	ld	s4,480(sp)
    80005092:	6afe                	ld	s5,472(sp)
    80005094:	6b5e                	ld	s6,464(sp)
    80005096:	6bbe                	ld	s7,456(sp)
    80005098:	6c1e                	ld	s8,448(sp)
    8000509a:	7cfa                	ld	s9,440(sp)
    8000509c:	7d5a                	ld	s10,432(sp)
    8000509e:	b38d                	j	80004e00 <kexec+0x7a>
    800050a0:	6b5e                	ld	s6,464(sp)
    800050a2:	bb81                	j	80004df2 <kexec+0x6c>
    800050a4:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    800050a8:	df843583          	ld	a1,-520(s0)
    800050ac:	855a                	mv	a0,s6
    800050ae:	a47fc0ef          	jal	80001af4 <proc_freepagetable>
  if (ip) {
    800050b2:	7a1e                	ld	s4,480(sp)
    800050b4:	6afe                	ld	s5,472(sp)
    800050b6:	6b5e                	ld	s6,464(sp)
    800050b8:	6bbe                	ld	s7,456(sp)
    800050ba:	6c1e                	ld	s8,448(sp)
    800050bc:	7cfa                	ld	s9,440(sp)
    800050be:	7d5a                	ld	s10,432(sp)
    800050c0:	7dba                	ld	s11,424(sp)
    800050c2:	bb05                	j	80004df2 <kexec+0x6c>
    800050c4:	df243c23          	sd	s2,-520(s0)
    800050c8:	b7c5                	j	800050a8 <kexec+0x322>
    800050ca:	df243c23          	sd	s2,-520(s0)
    800050ce:	bfe9                	j	800050a8 <kexec+0x322>
    800050d0:	df243c23          	sd	s2,-520(s0)
    800050d4:	bfd1                	j	800050a8 <kexec+0x322>
    800050d6:	df243c23          	sd	s2,-520(s0)
    800050da:	b7f9                	j	800050a8 <kexec+0x322>
  sz = sz1;
    800050dc:	8c4a                	mv	s8,s2
    800050de:	bdbd                	j	80004f5c <kexec+0x1d6>
    800050e0:	8c4a                	mv	s8,s2
    800050e2:	bdad                	j	80004f5c <kexec+0x1d6>

00000000800050e4 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    800050e4:	7179                	addi	sp,sp,-48
    800050e6:	f406                	sd	ra,40(sp)
    800050e8:	f022                	sd	s0,32(sp)
    800050ea:	ec26                	sd	s1,24(sp)
    800050ec:	e84a                	sd	s2,16(sp)
    800050ee:	1800                	addi	s0,sp,48
    800050f0:	892e                	mv	s2,a1
    800050f2:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    800050f4:	fdc40593          	addi	a1,s0,-36
    800050f8:	a03fd0ef          	jal	80002afa <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    800050fc:	fdc42703          	lw	a4,-36(s0)
    80005100:	47bd                	li	a5,15
    80005102:	02e7ea63          	bltu	a5,a4,80005136 <argfd+0x52>
    80005106:	865fc0ef          	jal	8000196a <myproc>
    8000510a:	fdc42703          	lw	a4,-36(s0)
    8000510e:	00371793          	slli	a5,a4,0x3
    80005112:	0d078793          	addi	a5,a5,208
    80005116:	953e                	add	a0,a0,a5
    80005118:	611c                	ld	a5,0(a0)
    8000511a:	c385                	beqz	a5,8000513a <argfd+0x56>
    return -1;
  if (pfd)
    8000511c:	00090463          	beqz	s2,80005124 <argfd+0x40>
    *pfd = fd;
    80005120:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80005124:	4501                	li	a0,0
  if (pf)
    80005126:	c091                	beqz	s1,8000512a <argfd+0x46>
    *pf = f;
    80005128:	e09c                	sd	a5,0(s1)
}
    8000512a:	70a2                	ld	ra,40(sp)
    8000512c:	7402                	ld	s0,32(sp)
    8000512e:	64e2                	ld	s1,24(sp)
    80005130:	6942                	ld	s2,16(sp)
    80005132:	6145                	addi	sp,sp,48
    80005134:	8082                	ret
    return -1;
    80005136:	557d                	li	a0,-1
    80005138:	bfcd                	j	8000512a <argfd+0x46>
    8000513a:	557d                	li	a0,-1
    8000513c:	b7fd                	j	8000512a <argfd+0x46>

000000008000513e <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    8000513e:	1101                	addi	sp,sp,-32
    80005140:	ec06                	sd	ra,24(sp)
    80005142:	e822                	sd	s0,16(sp)
    80005144:	e426                	sd	s1,8(sp)
    80005146:	1000                	addi	s0,sp,32
    80005148:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    8000514a:	821fc0ef          	jal	8000196a <myproc>
    8000514e:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80005150:	0d050793          	addi	a5,a0,208
    80005154:	4501                	li	a0,0
    80005156:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80005158:	6398                	ld	a4,0(a5)
    8000515a:	cb19                	beqz	a4,80005170 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    8000515c:	2505                	addiw	a0,a0,1
    8000515e:	07a1                	addi	a5,a5,8
    80005160:	fed51ce3          	bne	a0,a3,80005158 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005164:	557d                	li	a0,-1
}
    80005166:	60e2                	ld	ra,24(sp)
    80005168:	6442                	ld	s0,16(sp)
    8000516a:	64a2                	ld	s1,8(sp)
    8000516c:	6105                	addi	sp,sp,32
    8000516e:	8082                	ret
      p->ofile[fd] = f;
    80005170:	00351793          	slli	a5,a0,0x3
    80005174:	0d078793          	addi	a5,a5,208
    80005178:	963e                	add	a2,a2,a5
    8000517a:	e204                	sd	s1,0(a2)
      return fd;
    8000517c:	b7ed                	j	80005166 <fdalloc+0x28>

000000008000517e <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    8000517e:	715d                	addi	sp,sp,-80
    80005180:	e486                	sd	ra,72(sp)
    80005182:	e0a2                	sd	s0,64(sp)
    80005184:	fc26                	sd	s1,56(sp)
    80005186:	f84a                	sd	s2,48(sp)
    80005188:	f44e                	sd	s3,40(sp)
    8000518a:	f052                	sd	s4,32(sp)
    8000518c:	ec56                	sd	s5,24(sp)
    8000518e:	0880                	addi	s0,sp,80
    80005190:	89ae                	mv	s3,a1
    80005192:	8a32                	mv	s4,a2
    80005194:	8ab6                	mv	s5,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    80005196:	fb040593          	addi	a1,s0,-80
    8000519a:	dbffe0ef          	jal	80003f58 <nameiparent>
    8000519e:	84aa                	mv	s1,a0
    800051a0:	12050163          	beqz	a0,800052c2 <create+0x144>
    return 0;

  ilock(dp);
    800051a4:	c88fe0ef          	jal	8000362c <ilock>

  if (dp->nlink == 0) {
    800051a8:	04a49783          	lh	a5,74(s1)
    800051ac:	c7d9                	beqz	a5,8000523a <create+0xbc>
    iunlockput(dp);
    return 0;
  }

  // MODULE 5: Check write permission on parent directory dp
  if (check_perm(dp, PERM_WRITE) < 0) {
    800051ae:	4589                	li	a1,2
    800051b0:	8526                	mv	a0,s1
    800051b2:	d78fe0ef          	jal	8000372a <check_perm>
    800051b6:	08054763          	bltz	a0,80005244 <create+0xc6>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    800051ba:	4785                	li	a5,1
    800051bc:	08f99e63          	bne	s3,a5,80005258 <create+0xda>
    800051c0:	04a49703          	lh	a4,74(s1)
    800051c4:	67a1                	lui	a5,0x8
    800051c6:	17fd                	addi	a5,a5,-1 # 7fff <_entry-0x7fff8001>
    800051c8:	08f70363          	beq	a4,a5,8000524e <create+0xd0>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    800051cc:	4601                	li	a2,0
    800051ce:	fb040593          	addi	a1,s0,-80
    800051d2:	8526                	mv	a0,s1
    800051d4:	ab9fe0ef          	jal	80003c8c <dirlookup>
    800051d8:	892a                	mv	s2,a0
    800051da:	14051463          	bnez	a0,80005322 <create+0x1a4>
    }
    iunlockput(ip);
    return 0;
  }

  if ((ip = ialloc(dp->dev, type)) == 0) {
    800051de:	85ce                	mv	a1,s3
    800051e0:	4088                	lw	a0,0(s1)
    800051e2:	acafe0ef          	jal	800034ac <ialloc>
    800051e6:	892a                	mv	s2,a0
    800051e8:	cd45                	beqz	a0,800052a0 <create+0x122>
    iunlockput(dp);
    return 0;
  }

  ilock(ip);
    800051ea:	c42fe0ef          	jal	8000362c <ilock>
  ip->major = major;
    800051ee:	05491323          	sh	s4,70(s2)
  ip->minor = minor;
    800051f2:	05591423          	sh	s5,72(s2)
  ip->nlink = 1;
    800051f6:	4785                	li	a5,1
    800051f8:	04f91523          	sh	a5,74(s2)

  // MODULE 5: Initialize ownership and permissions
  struct proc *p = myproc();
    800051fc:	f6efc0ef          	jal	8000196a <myproc>
  ip->uid = p ? p->uid : 0;
    80005200:	4781                	li	a5,0
    80005202:	c119                	beqz	a0,80005208 <create+0x8a>
    80005204:	1a851783          	lh	a5,424(a0)
    80005208:	04f91823          	sh	a5,80(s2)
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    8000520c:	4785                	li	a5,1
    8000520e:	0af98c63          	beq	s3,a5,800052c6 <create+0x148>
    80005212:	1a400793          	li	a5,420
    80005216:	04f91923          	sh	a5,82(s2)

  iupdate(ip);
    8000521a:	854a                	mv	a0,s2
    8000521c:	b4cfe0ef          	jal	80003568 <iupdate>
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
      goto fail;
  }

  if (dirlink(dp, name, ip->inum) < 0)
    80005220:	00492603          	lw	a2,4(s2)
    80005224:	fb040593          	addi	a1,s0,-80
    80005228:	8526                	mv	a0,s1
    8000522a:	c6bfe0ef          	jal	80003e94 <dirlink>
    8000522e:	06054d63          	bltz	a0,800052a8 <create+0x12a>
    // now that success is guaranteed:
    dp->nlink++; // for ".."
    iupdate(dp);
  }

  iunlockput(dp);
    80005232:	8526                	mv	a0,s1
    80005234:	ec4fe0ef          	jal	800038f8 <iunlockput>

  return ip;
    80005238:	a8fd                	j	80005336 <create+0x1b8>
    iunlockput(dp);
    8000523a:	8526                	mv	a0,s1
    8000523c:	ebcfe0ef          	jal	800038f8 <iunlockput>
    return 0;
    80005240:	4901                	li	s2,0
    80005242:	a8d5                	j	80005336 <create+0x1b8>
    iunlockput(dp);
    80005244:	8526                	mv	a0,s1
    80005246:	eb2fe0ef          	jal	800038f8 <iunlockput>
    return 0;
    8000524a:	4901                	li	s2,0
    8000524c:	a0ed                	j	80005336 <create+0x1b8>
    iunlockput(dp);
    8000524e:	8526                	mv	a0,s1
    80005250:	ea8fe0ef          	jal	800038f8 <iunlockput>
    return 0;
    80005254:	4901                	li	s2,0
    80005256:	a0c5                	j	80005336 <create+0x1b8>
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80005258:	4601                	li	a2,0
    8000525a:	fb040593          	addi	a1,s0,-80
    8000525e:	8526                	mv	a0,s1
    80005260:	a2dfe0ef          	jal	80003c8c <dirlookup>
    80005264:	892a                	mv	s2,a0
    80005266:	dd25                	beqz	a0,800051de <create+0x60>
    iunlockput(dp);
    80005268:	8526                	mv	a0,s1
    8000526a:	e8efe0ef          	jal	800038f8 <iunlockput>
    ilock(ip);
    8000526e:	854a                	mv	a0,s2
    80005270:	bbcfe0ef          	jal	8000362c <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE)) {
    80005274:	4789                	li	a5,2
    80005276:	0af99c63          	bne	s3,a5,8000532e <create+0x1b0>
    8000527a:	04495783          	lhu	a5,68(s2)
    8000527e:	37f9                	addiw	a5,a5,-2
    80005280:	17c2                	slli	a5,a5,0x30
    80005282:	93c1                	srli	a5,a5,0x30
    80005284:	4705                	li	a4,1
    80005286:	0af76463          	bltu	a4,a5,8000532e <create+0x1b0>
      if (check_perm(ip, PERM_WRITE) < 0) {
    8000528a:	4589                	li	a1,2
    8000528c:	854a                	mv	a0,s2
    8000528e:	c9cfe0ef          	jal	8000372a <check_perm>
    80005292:	0a055263          	bgez	a0,80005336 <create+0x1b8>
        iunlockput(ip);
    80005296:	854a                	mv	a0,s2
    80005298:	e60fe0ef          	jal	800038f8 <iunlockput>
        return 0;
    8000529c:	4901                	li	s2,0
    8000529e:	a861                	j	80005336 <create+0x1b8>
    iunlockput(dp);
    800052a0:	8526                	mv	a0,s1
    800052a2:	e56fe0ef          	jal	800038f8 <iunlockput>
    return 0;
    800052a6:	a841                	j	80005336 <create+0x1b8>

fail:
  // something went wrong. de-allocate ip.
  ip->nlink = 0;
    800052a8:	04091523          	sh	zero,74(s2)
  iupdate(ip);
    800052ac:	854a                	mv	a0,s2
    800052ae:	abafe0ef          	jal	80003568 <iupdate>
  iunlockput(ip);
    800052b2:	854a                	mv	a0,s2
    800052b4:	e44fe0ef          	jal	800038f8 <iunlockput>
  iunlockput(dp);
    800052b8:	8526                	mv	a0,s1
    800052ba:	e3efe0ef          	jal	800038f8 <iunlockput>
  return 0;
    800052be:	4901                	li	s2,0
    800052c0:	a89d                	j	80005336 <create+0x1b8>
    return 0;
    800052c2:	892a                	mv	s2,a0
    800052c4:	a88d                	j	80005336 <create+0x1b8>
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    800052c6:	1ed00793          	li	a5,493
    800052ca:	04f91923          	sh	a5,82(s2)
  iupdate(ip);
    800052ce:	854a                	mv	a0,s2
    800052d0:	a98fe0ef          	jal	80003568 <iupdate>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    800052d4:	00492603          	lw	a2,4(s2)
    800052d8:	00003597          	auipc	a1,0x3
    800052dc:	31858593          	addi	a1,a1,792 # 800085f0 <etext+0x5f0>
    800052e0:	854a                	mv	a0,s2
    800052e2:	bb3fe0ef          	jal	80003e94 <dirlink>
    800052e6:	fc0541e3          	bltz	a0,800052a8 <create+0x12a>
    800052ea:	40d0                	lw	a2,4(s1)
    800052ec:	00003597          	auipc	a1,0x3
    800052f0:	2fc58593          	addi	a1,a1,764 # 800085e8 <etext+0x5e8>
    800052f4:	854a                	mv	a0,s2
    800052f6:	b9ffe0ef          	jal	80003e94 <dirlink>
    800052fa:	fa0547e3          	bltz	a0,800052a8 <create+0x12a>
  if (dirlink(dp, name, ip->inum) < 0)
    800052fe:	00492603          	lw	a2,4(s2)
    80005302:	fb040593          	addi	a1,s0,-80
    80005306:	8526                	mv	a0,s1
    80005308:	b8dfe0ef          	jal	80003e94 <dirlink>
    8000530c:	f8054ee3          	bltz	a0,800052a8 <create+0x12a>
    dp->nlink++; // for ".."
    80005310:	04a4d783          	lhu	a5,74(s1)
    80005314:	2785                	addiw	a5,a5,1
    80005316:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000531a:	8526                	mv	a0,s1
    8000531c:	a4cfe0ef          	jal	80003568 <iupdate>
    80005320:	bf09                	j	80005232 <create+0xb4>
    iunlockput(dp);
    80005322:	8526                	mv	a0,s1
    80005324:	dd4fe0ef          	jal	800038f8 <iunlockput>
    ilock(ip);
    80005328:	854a                	mv	a0,s2
    8000532a:	b02fe0ef          	jal	8000362c <ilock>
    iunlockput(ip);
    8000532e:	854a                	mv	a0,s2
    80005330:	dc8fe0ef          	jal	800038f8 <iunlockput>
    return 0;
    80005334:	4901                	li	s2,0
}
    80005336:	854a                	mv	a0,s2
    80005338:	60a6                	ld	ra,72(sp)
    8000533a:	6406                	ld	s0,64(sp)
    8000533c:	74e2                	ld	s1,56(sp)
    8000533e:	7942                	ld	s2,48(sp)
    80005340:	79a2                	ld	s3,40(sp)
    80005342:	7a02                	ld	s4,32(sp)
    80005344:	6ae2                	ld	s5,24(sp)
    80005346:	6161                	addi	sp,sp,80
    80005348:	8082                	ret

000000008000534a <sys_dup>:
{
    8000534a:	7179                	addi	sp,sp,-48
    8000534c:	f406                	sd	ra,40(sp)
    8000534e:	f022                	sd	s0,32(sp)
    80005350:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80005352:	fd840613          	addi	a2,s0,-40
    80005356:	4581                	li	a1,0
    80005358:	4501                	li	a0,0
    8000535a:	d8bff0ef          	jal	800050e4 <argfd>
    return -1;
    8000535e:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    80005360:	02054363          	bltz	a0,80005386 <sys_dup+0x3c>
    80005364:	ec26                	sd	s1,24(sp)
    80005366:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    80005368:	fd843483          	ld	s1,-40(s0)
    8000536c:	8526                	mv	a0,s1
    8000536e:	dd1ff0ef          	jal	8000513e <fdalloc>
    80005372:	892a                	mv	s2,a0
    return -1;
    80005374:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    80005376:	00054d63          	bltz	a0,80005390 <sys_dup+0x46>
  filedup(f);
    8000537a:	8526                	mv	a0,s1
    8000537c:	a14ff0ef          	jal	80004590 <filedup>
  return fd;
    80005380:	87ca                	mv	a5,s2
    80005382:	64e2                	ld	s1,24(sp)
    80005384:	6942                	ld	s2,16(sp)
}
    80005386:	853e                	mv	a0,a5
    80005388:	70a2                	ld	ra,40(sp)
    8000538a:	7402                	ld	s0,32(sp)
    8000538c:	6145                	addi	sp,sp,48
    8000538e:	8082                	ret
    80005390:	64e2                	ld	s1,24(sp)
    80005392:	6942                	ld	s2,16(sp)
    80005394:	bfcd                	j	80005386 <sys_dup+0x3c>

0000000080005396 <sys_read>:
{
    80005396:	7179                	addi	sp,sp,-48
    80005398:	f406                	sd	ra,40(sp)
    8000539a:	f022                	sd	s0,32(sp)
    8000539c:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000539e:	fd840593          	addi	a1,s0,-40
    800053a2:	4505                	li	a0,1
    800053a4:	f72fd0ef          	jal	80002b16 <argaddr>
  argint(2, &n);
    800053a8:	fe440593          	addi	a1,s0,-28
    800053ac:	4509                	li	a0,2
    800053ae:	f4cfd0ef          	jal	80002afa <argint>
  if (argfd(0, 0, &f) < 0)
    800053b2:	fe840613          	addi	a2,s0,-24
    800053b6:	4581                	li	a1,0
    800053b8:	4501                	li	a0,0
    800053ba:	d2bff0ef          	jal	800050e4 <argfd>
    800053be:	87aa                	mv	a5,a0
    return -1;
    800053c0:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800053c2:	0007ca63          	bltz	a5,800053d6 <sys_read+0x40>
  return fileread(f, p, n);
    800053c6:	fe442603          	lw	a2,-28(s0)
    800053ca:	fd843583          	ld	a1,-40(s0)
    800053ce:	fe843503          	ld	a0,-24(s0)
    800053d2:	c28ff0ef          	jal	800047fa <fileread>
}
    800053d6:	70a2                	ld	ra,40(sp)
    800053d8:	7402                	ld	s0,32(sp)
    800053da:	6145                	addi	sp,sp,48
    800053dc:	8082                	ret

00000000800053de <sys_write>:
{
    800053de:	7179                	addi	sp,sp,-48
    800053e0:	f406                	sd	ra,40(sp)
    800053e2:	f022                	sd	s0,32(sp)
    800053e4:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    800053e6:	fd840593          	addi	a1,s0,-40
    800053ea:	4505                	li	a0,1
    800053ec:	f2afd0ef          	jal	80002b16 <argaddr>
  argint(2, &n);
    800053f0:	fe440593          	addi	a1,s0,-28
    800053f4:	4509                	li	a0,2
    800053f6:	f04fd0ef          	jal	80002afa <argint>
  if (argfd(0, 0, &f) < 0)
    800053fa:	fe840613          	addi	a2,s0,-24
    800053fe:	4581                	li	a1,0
    80005400:	4501                	li	a0,0
    80005402:	ce3ff0ef          	jal	800050e4 <argfd>
    80005406:	87aa                	mv	a5,a0
    return -1;
    80005408:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000540a:	0007ca63          	bltz	a5,8000541e <sys_write+0x40>
  return filewrite(f, p, n);
    8000540e:	fe442603          	lw	a2,-28(s0)
    80005412:	fd843583          	ld	a1,-40(s0)
    80005416:	fe843503          	ld	a0,-24(s0)
    8000541a:	caeff0ef          	jal	800048c8 <filewrite>
}
    8000541e:	70a2                	ld	ra,40(sp)
    80005420:	7402                	ld	s0,32(sp)
    80005422:	6145                	addi	sp,sp,48
    80005424:	8082                	ret

0000000080005426 <sys_close>:
{
    80005426:	1101                	addi	sp,sp,-32
    80005428:	ec06                	sd	ra,24(sp)
    8000542a:	e822                	sd	s0,16(sp)
    8000542c:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    8000542e:	fe040613          	addi	a2,s0,-32
    80005432:	fec40593          	addi	a1,s0,-20
    80005436:	4501                	li	a0,0
    80005438:	cadff0ef          	jal	800050e4 <argfd>
    return -1;
    8000543c:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    8000543e:	02054163          	bltz	a0,80005460 <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    80005442:	d28fc0ef          	jal	8000196a <myproc>
    80005446:	fec42783          	lw	a5,-20(s0)
    8000544a:	078e                	slli	a5,a5,0x3
    8000544c:	0d078793          	addi	a5,a5,208
    80005450:	953e                	add	a0,a0,a5
    80005452:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80005456:	fe043503          	ld	a0,-32(s0)
    8000545a:	97cff0ef          	jal	800045d6 <fileclose>
  return 0;
    8000545e:	4781                	li	a5,0
}
    80005460:	853e                	mv	a0,a5
    80005462:	60e2                	ld	ra,24(sp)
    80005464:	6442                	ld	s0,16(sp)
    80005466:	6105                	addi	sp,sp,32
    80005468:	8082                	ret

000000008000546a <sys_fstat>:
{
    8000546a:	1101                	addi	sp,sp,-32
    8000546c:	ec06                	sd	ra,24(sp)
    8000546e:	e822                	sd	s0,16(sp)
    80005470:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80005472:	fe040593          	addi	a1,s0,-32
    80005476:	4505                	li	a0,1
    80005478:	e9efd0ef          	jal	80002b16 <argaddr>
  if (argfd(0, 0, &f) < 0)
    8000547c:	fe840613          	addi	a2,s0,-24
    80005480:	4581                	li	a1,0
    80005482:	4501                	li	a0,0
    80005484:	c61ff0ef          	jal	800050e4 <argfd>
    80005488:	87aa                	mv	a5,a0
    return -1;
    8000548a:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000548c:	0007c863          	bltz	a5,8000549c <sys_fstat+0x32>
  return filestat(f, st);
    80005490:	fe043583          	ld	a1,-32(s0)
    80005494:	fe843503          	ld	a0,-24(s0)
    80005498:	a00ff0ef          	jal	80004698 <filestat>
}
    8000549c:	60e2                	ld	ra,24(sp)
    8000549e:	6442                	ld	s0,16(sp)
    800054a0:	6105                	addi	sp,sp,32
    800054a2:	8082                	ret

00000000800054a4 <sys_link>:
{
    800054a4:	7169                	addi	sp,sp,-304
    800054a6:	f606                	sd	ra,296(sp)
    800054a8:	f222                	sd	s0,288(sp)
    800054aa:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800054ac:	08000613          	li	a2,128
    800054b0:	ed040593          	addi	a1,s0,-304
    800054b4:	4501                	li	a0,0
    800054b6:	e7cfd0ef          	jal	80002b32 <argstr>
    return -1;
    800054ba:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800054bc:	10054163          	bltz	a0,800055be <sys_link+0x11a>
    800054c0:	08000613          	li	a2,128
    800054c4:	f5040593          	addi	a1,s0,-176
    800054c8:	4505                	li	a0,1
    800054ca:	e68fd0ef          	jal	80002b32 <argstr>
    return -1;
    800054ce:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800054d0:	0e054763          	bltz	a0,800055be <sys_link+0x11a>
    800054d4:	ee26                	sd	s1,280(sp)
  begin_op();
    800054d6:	c47fe0ef          	jal	8000411c <begin_op>
  if ((ip = namei(old)) == 0) {
    800054da:	ed040513          	addi	a0,s0,-304
    800054de:	a61fe0ef          	jal	80003f3e <namei>
    800054e2:	84aa                	mv	s1,a0
    800054e4:	cd35                	beqz	a0,80005560 <sys_link+0xbc>
  ilock(ip);
    800054e6:	946fe0ef          	jal	8000362c <ilock>
  if (ip->type == T_DIR) {
    800054ea:	04449703          	lh	a4,68(s1)
    800054ee:	4785                	li	a5,1
    800054f0:	06f70d63          	beq	a4,a5,8000556a <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    800054f4:	04a49783          	lh	a5,74(s1)
    800054f8:	6721                	lui	a4,0x8
    800054fa:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    800054fc:	06e78f63          	beq	a5,a4,8000557a <sys_link+0xd6>
    80005500:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005502:	2785                	addiw	a5,a5,1
    80005504:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005508:	8526                	mv	a0,s1
    8000550a:	85efe0ef          	jal	80003568 <iupdate>
  iunlock(ip);
    8000550e:	8526                	mv	a0,s1
    80005510:	9dafe0ef          	jal	800036ea <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80005514:	fd040593          	addi	a1,s0,-48
    80005518:	f5040513          	addi	a0,s0,-176
    8000551c:	a3dfe0ef          	jal	80003f58 <nameiparent>
    80005520:	892a                	mv	s2,a0
    80005522:	c93d                	beqz	a0,80005598 <sys_link+0xf4>
  ilock(dp);
    80005524:	908fe0ef          	jal	8000362c <ilock>
  if (dp->nlink == 0) {
    80005528:	04a91783          	lh	a5,74(s2)
    8000552c:	cfb9                	beqz	a5,8000558a <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    8000552e:	854a                	mv	a0,s2
    80005530:	00092703          	lw	a4,0(s2)
    80005534:	409c                	lw	a5,0(s1)
    80005536:	04f71e63          	bne	a4,a5,80005592 <sys_link+0xee>
    8000553a:	40d0                	lw	a2,4(s1)
    8000553c:	fd040593          	addi	a1,s0,-48
    80005540:	955fe0ef          	jal	80003e94 <dirlink>
    80005544:	04054763          	bltz	a0,80005592 <sys_link+0xee>
  iunlockput(dp);
    80005548:	854a                	mv	a0,s2
    8000554a:	baefe0ef          	jal	800038f8 <iunlockput>
  iput(ip);
    8000554e:	8526                	mv	a0,s1
    80005550:	ad6fe0ef          	jal	80003826 <iput>
  end_op();
    80005554:	c55fe0ef          	jal	800041a8 <end_op>
  return 0;
    80005558:	4781                	li	a5,0
    8000555a:	64f2                	ld	s1,280(sp)
    8000555c:	6952                	ld	s2,272(sp)
    8000555e:	a085                	j	800055be <sys_link+0x11a>
    end_op();
    80005560:	c49fe0ef          	jal	800041a8 <end_op>
    return -1;
    80005564:	57fd                	li	a5,-1
    80005566:	64f2                	ld	s1,280(sp)
    80005568:	a899                	j	800055be <sys_link+0x11a>
    iunlockput(ip);
    8000556a:	8526                	mv	a0,s1
    8000556c:	b8cfe0ef          	jal	800038f8 <iunlockput>
    end_op();
    80005570:	c39fe0ef          	jal	800041a8 <end_op>
    return -1;
    80005574:	57fd                	li	a5,-1
    80005576:	64f2                	ld	s1,280(sp)
    80005578:	a099                	j	800055be <sys_link+0x11a>
    iunlockput(ip);
    8000557a:	8526                	mv	a0,s1
    8000557c:	b7cfe0ef          	jal	800038f8 <iunlockput>
    end_op();
    80005580:	c29fe0ef          	jal	800041a8 <end_op>
    return -1;
    80005584:	57fd                	li	a5,-1
    80005586:	64f2                	ld	s1,280(sp)
    80005588:	a81d                	j	800055be <sys_link+0x11a>
    iunlockput(dp);
    8000558a:	854a                	mv	a0,s2
    8000558c:	b6cfe0ef          	jal	800038f8 <iunlockput>
    goto bad;
    80005590:	a021                	j	80005598 <sys_link+0xf4>
    iunlockput(dp);
    80005592:	854a                	mv	a0,s2
    80005594:	b64fe0ef          	jal	800038f8 <iunlockput>
  ilock(ip);
    80005598:	8526                	mv	a0,s1
    8000559a:	892fe0ef          	jal	8000362c <ilock>
  ip->nlink--;
    8000559e:	04a4d783          	lhu	a5,74(s1)
    800055a2:	37fd                	addiw	a5,a5,-1
    800055a4:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800055a8:	8526                	mv	a0,s1
    800055aa:	fbffd0ef          	jal	80003568 <iupdate>
  iunlockput(ip);
    800055ae:	8526                	mv	a0,s1
    800055b0:	b48fe0ef          	jal	800038f8 <iunlockput>
  end_op();
    800055b4:	bf5fe0ef          	jal	800041a8 <end_op>
  return -1;
    800055b8:	57fd                	li	a5,-1
    800055ba:	64f2                	ld	s1,280(sp)
    800055bc:	6952                	ld	s2,272(sp)
}
    800055be:	853e                	mv	a0,a5
    800055c0:	70b2                	ld	ra,296(sp)
    800055c2:	7412                	ld	s0,288(sp)
    800055c4:	6155                	addi	sp,sp,304
    800055c6:	8082                	ret

00000000800055c8 <sys_unlink>:
{
    800055c8:	7151                	addi	sp,sp,-240
    800055ca:	f586                	sd	ra,232(sp)
    800055cc:	f1a2                	sd	s0,224(sp)
    800055ce:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    800055d0:	08000613          	li	a2,128
    800055d4:	f3040593          	addi	a1,s0,-208
    800055d8:	4501                	li	a0,0
    800055da:	d58fd0ef          	jal	80002b32 <argstr>
    800055de:	16054363          	bltz	a0,80005744 <sys_unlink+0x17c>
    800055e2:	eda6                	sd	s1,216(sp)
  begin_op();
    800055e4:	b39fe0ef          	jal	8000411c <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    800055e8:	fb040593          	addi	a1,s0,-80
    800055ec:	f3040513          	addi	a0,s0,-208
    800055f0:	969fe0ef          	jal	80003f58 <nameiparent>
    800055f4:	84aa                	mv	s1,a0
    800055f6:	c161                	beqz	a0,800056b6 <sys_unlink+0xee>
  ilock(dp);
    800055f8:	834fe0ef          	jal	8000362c <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800055fc:	00003597          	auipc	a1,0x3
    80005600:	ff458593          	addi	a1,a1,-12 # 800085f0 <etext+0x5f0>
    80005604:	fb040513          	addi	a0,s0,-80
    80005608:	e6efe0ef          	jal	80003c76 <namecmp>
    8000560c:	12050163          	beqz	a0,8000572e <sys_unlink+0x166>
    80005610:	00003597          	auipc	a1,0x3
    80005614:	fd858593          	addi	a1,a1,-40 # 800085e8 <etext+0x5e8>
    80005618:	fb040513          	addi	a0,s0,-80
    8000561c:	e5afe0ef          	jal	80003c76 <namecmp>
    80005620:	10050763          	beqz	a0,8000572e <sys_unlink+0x166>
  if (check_perm(dp, PERM_WRITE) < 0)
    80005624:	4589                	li	a1,2
    80005626:	8526                	mv	a0,s1
    80005628:	902fe0ef          	jal	8000372a <check_perm>
    8000562c:	10054163          	bltz	a0,8000572e <sys_unlink+0x166>
    80005630:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    80005632:	f2c40613          	addi	a2,s0,-212
    80005636:	fb040593          	addi	a1,s0,-80
    8000563a:	8526                	mv	a0,s1
    8000563c:	e50fe0ef          	jal	80003c8c <dirlookup>
    80005640:	892a                	mv	s2,a0
    80005642:	0e050563          	beqz	a0,8000572c <sys_unlink+0x164>
    80005646:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    80005648:	fe5fd0ef          	jal	8000362c <ilock>
  if (ip->nlink < 1)
    8000564c:	04a91783          	lh	a5,74(s2)
    80005650:	06f05863          	blez	a5,800056c0 <sys_unlink+0xf8>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    80005654:	04491703          	lh	a4,68(s2)
    80005658:	4785                	li	a5,1
    8000565a:	06f70963          	beq	a4,a5,800056cc <sys_unlink+0x104>
  memset(&de, 0, sizeof(de));
    8000565e:	fc040993          	addi	s3,s0,-64
    80005662:	4641                	li	a2,16
    80005664:	4581                	li	a1,0
    80005666:	854e                	mv	a0,s3
    80005668:	ea2fb0ef          	jal	80000d0a <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000566c:	4741                	li	a4,16
    8000566e:	f2c42683          	lw	a3,-212(s0)
    80005672:	864e                	mv	a2,s3
    80005674:	4581                	li	a1,0
    80005676:	8526                	mv	a0,s1
    80005678:	cf8fe0ef          	jal	80003b70 <writei>
    8000567c:	47c1                	li	a5,16
    8000567e:	08f51863          	bne	a0,a5,8000570e <sys_unlink+0x146>
  if (ip->type == T_DIR) {
    80005682:	04491703          	lh	a4,68(s2)
    80005686:	4785                	li	a5,1
    80005688:	08f70963          	beq	a4,a5,8000571a <sys_unlink+0x152>
  iunlockput(dp);
    8000568c:	8526                	mv	a0,s1
    8000568e:	a6afe0ef          	jal	800038f8 <iunlockput>
  ip->nlink--;
    80005692:	04a95783          	lhu	a5,74(s2)
    80005696:	37fd                	addiw	a5,a5,-1
    80005698:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    8000569c:	854a                	mv	a0,s2
    8000569e:	ecbfd0ef          	jal	80003568 <iupdate>
  iunlockput(ip);
    800056a2:	854a                	mv	a0,s2
    800056a4:	a54fe0ef          	jal	800038f8 <iunlockput>
  end_op();
    800056a8:	b01fe0ef          	jal	800041a8 <end_op>
  return 0;
    800056ac:	4501                	li	a0,0
    800056ae:	64ee                	ld	s1,216(sp)
    800056b0:	694e                	ld	s2,208(sp)
    800056b2:	69ae                	ld	s3,200(sp)
    800056b4:	a061                	j	8000573c <sys_unlink+0x174>
    end_op();
    800056b6:	af3fe0ef          	jal	800041a8 <end_op>
    return -1;
    800056ba:	557d                	li	a0,-1
    800056bc:	64ee                	ld	s1,216(sp)
    800056be:	a8bd                	j	8000573c <sys_unlink+0x174>
    panic("unlink: nlink < 1");
    800056c0:	00003517          	auipc	a0,0x3
    800056c4:	f3850513          	addi	a0,a0,-200 # 800085f8 <etext+0x5f8>
    800056c8:	98efb0ef          	jal	80000856 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800056cc:	04c92703          	lw	a4,76(s2)
    800056d0:	02000793          	li	a5,32
    800056d4:	f8e7f5e3          	bgeu	a5,a4,8000565e <sys_unlink+0x96>
    800056d8:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800056da:	4741                	li	a4,16
    800056dc:	86ce                	mv	a3,s3
    800056de:	f1840613          	addi	a2,s0,-232
    800056e2:	4581                	li	a1,0
    800056e4:	854a                	mv	a0,s2
    800056e6:	b98fe0ef          	jal	80003a7e <readi>
    800056ea:	47c1                	li	a5,16
    800056ec:	00f51b63          	bne	a0,a5,80005702 <sys_unlink+0x13a>
    if (de.inum != 0)
    800056f0:	f1845783          	lhu	a5,-232(s0)
    800056f4:	ebb1                	bnez	a5,80005748 <sys_unlink+0x180>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800056f6:	29c1                	addiw	s3,s3,16
    800056f8:	04c92783          	lw	a5,76(s2)
    800056fc:	fcf9efe3          	bltu	s3,a5,800056da <sys_unlink+0x112>
    80005700:	bfb9                	j	8000565e <sys_unlink+0x96>
      panic("isdirempty: readi");
    80005702:	00003517          	auipc	a0,0x3
    80005706:	f0e50513          	addi	a0,a0,-242 # 80008610 <etext+0x610>
    8000570a:	94cfb0ef          	jal	80000856 <panic>
    panic("unlink: writei");
    8000570e:	00003517          	auipc	a0,0x3
    80005712:	f1a50513          	addi	a0,a0,-230 # 80008628 <etext+0x628>
    80005716:	940fb0ef          	jal	80000856 <panic>
    dp->nlink--;
    8000571a:	04a4d783          	lhu	a5,74(s1)
    8000571e:	37fd                	addiw	a5,a5,-1
    80005720:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005724:	8526                	mv	a0,s1
    80005726:	e43fd0ef          	jal	80003568 <iupdate>
    8000572a:	b78d                	j	8000568c <sys_unlink+0xc4>
    8000572c:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    8000572e:	8526                	mv	a0,s1
    80005730:	9c8fe0ef          	jal	800038f8 <iunlockput>
  end_op();
    80005734:	a75fe0ef          	jal	800041a8 <end_op>
  return -1;
    80005738:	557d                	li	a0,-1
    8000573a:	64ee                	ld	s1,216(sp)
}
    8000573c:	70ae                	ld	ra,232(sp)
    8000573e:	740e                	ld	s0,224(sp)
    80005740:	616d                	addi	sp,sp,240
    80005742:	8082                	ret
    return -1;
    80005744:	557d                	li	a0,-1
    80005746:	bfdd                	j	8000573c <sys_unlink+0x174>
    iunlockput(ip);
    80005748:	854a                	mv	a0,s2
    8000574a:	9aefe0ef          	jal	800038f8 <iunlockput>
    goto bad;
    8000574e:	694e                	ld	s2,208(sp)
    80005750:	69ae                	ld	s3,200(sp)
    80005752:	bff1                	j	8000572e <sys_unlink+0x166>

0000000080005754 <sys_open>:

uint64
sys_open(void)
{
    80005754:	7131                	addi	sp,sp,-192
    80005756:	fd06                	sd	ra,184(sp)
    80005758:	f922                	sd	s0,176(sp)
    8000575a:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    8000575c:	f4c40593          	addi	a1,s0,-180
    80005760:	4505                	li	a0,1
    80005762:	b98fd0ef          	jal	80002afa <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005766:	08000613          	li	a2,128
    8000576a:	f5040593          	addi	a1,s0,-176
    8000576e:	4501                	li	a0,0
    80005770:	bc2fd0ef          	jal	80002b32 <argstr>
    80005774:	87aa                	mv	a5,a0
    return -1;
    80005776:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005778:	0a07c563          	bltz	a5,80005822 <sys_open+0xce>
    8000577c:	f526                	sd	s1,168(sp)
    8000577e:	f14a                	sd	s2,160(sp)

  begin_op();
    80005780:	99dfe0ef          	jal	8000411c <begin_op>

  if (omode & O_CREATE) {
    80005784:	f4c42903          	lw	s2,-180(s0)
    80005788:	20097913          	andi	s2,s2,512
    8000578c:	0a090563          	beqz	s2,80005836 <sys_open+0xe2>
    ip = create(path, T_FILE, 0, 0);
    80005790:	4681                	li	a3,0
    80005792:	4601                	li	a2,0
    80005794:	4589                	li	a1,2
    80005796:	f5040513          	addi	a0,s0,-176
    8000579a:	9e5ff0ef          	jal	8000517e <create>
    8000579e:	84aa                	mv	s1,a0
    if (ip == 0) {
    800057a0:	c549                	beqz	a0,8000582a <sys_open+0xd6>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    800057a2:	04449703          	lh	a4,68(s1)
    800057a6:	478d                	li	a5,3
    800057a8:	00f71763          	bne	a4,a5,800057b6 <sys_open+0x62>
    800057ac:	0464d703          	lhu	a4,70(s1)
    800057b0:	47a5                	li	a5,9
    800057b2:	10e7e763          	bltu	a5,a4,800058c0 <sys_open+0x16c>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    800057b6:	d7dfe0ef          	jal	80004532 <filealloc>
    800057ba:	892a                	mv	s2,a0
    800057bc:	10050f63          	beqz	a0,800058da <sys_open+0x186>
    800057c0:	ed4e                	sd	s3,152(sp)
    800057c2:	97dff0ef          	jal	8000513e <fdalloc>
    800057c6:	89aa                	mv	s3,a0
    800057c8:	10054563          	bltz	a0,800058d2 <sys_open+0x17e>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    800057cc:	04449703          	lh	a4,68(s1)
    800057d0:	478d                	li	a5,3
    800057d2:	10f70d63          	beq	a4,a5,800058ec <sys_open+0x198>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    800057d6:	4789                	li	a5,2
    800057d8:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    800057dc:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    800057e0:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    800057e4:	f4c42783          	lw	a5,-180(s0)
    800057e8:	0017f713          	andi	a4,a5,1
    800057ec:	00174713          	xori	a4,a4,1
    800057f0:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800057f4:	0037f713          	andi	a4,a5,3
    800057f8:	00e03733          	snez	a4,a4
    800057fc:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    80005800:	4007f793          	andi	a5,a5,1024
    80005804:	c791                	beqz	a5,80005810 <sys_open+0xbc>
    80005806:	04449703          	lh	a4,68(s1)
    8000580a:	4789                	li	a5,2
    8000580c:	0ef70763          	beq	a4,a5,800058fa <sys_open+0x1a6>
    itrunc(ip);
  }

  iunlock(ip);
    80005810:	8526                	mv	a0,s1
    80005812:	ed9fd0ef          	jal	800036ea <iunlock>
  end_op();
    80005816:	993fe0ef          	jal	800041a8 <end_op>

  return fd;
    8000581a:	854e                	mv	a0,s3
    8000581c:	74aa                	ld	s1,168(sp)
    8000581e:	790a                	ld	s2,160(sp)
    80005820:	69ea                	ld	s3,152(sp)
}
    80005822:	70ea                	ld	ra,184(sp)
    80005824:	744a                	ld	s0,176(sp)
    80005826:	6129                	addi	sp,sp,192
    80005828:	8082                	ret
      end_op();
    8000582a:	97ffe0ef          	jal	800041a8 <end_op>
      return -1;
    8000582e:	557d                	li	a0,-1
    80005830:	74aa                	ld	s1,168(sp)
    80005832:	790a                	ld	s2,160(sp)
    80005834:	b7fd                	j	80005822 <sys_open+0xce>
    if ((ip = namei(path)) == 0) {
    80005836:	f5040513          	addi	a0,s0,-176
    8000583a:	f04fe0ef          	jal	80003f3e <namei>
    8000583e:	84aa                	mv	s1,a0
    80005840:	c539                	beqz	a0,8000588e <sys_open+0x13a>
    ilock(ip);
    80005842:	debfd0ef          	jal	8000362c <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005846:	04449703          	lh	a4,68(s1)
    8000584a:	4785                	li	a5,1
    8000584c:	04f70763          	beq	a4,a5,8000589a <sys_open+0x146>
    if ((omode & 3) == O_RDONLY)
    80005850:	f4c42783          	lw	a5,-180(s0)
    80005854:	0037f713          	andi	a4,a5,3
    80005858:	cf31                	beqz	a4,800058b4 <sys_open+0x160>
    else if ((omode & 3) == O_WRONLY)
    8000585a:	4685                	li	a3,1
    8000585c:	04d70e63          	beq	a4,a3,800058b8 <sys_open+0x164>
    else if ((omode & 3) == O_RDWR)
    80005860:	4689                	li	a3,2
    80005862:	04d70d63          	beq	a4,a3,800058bc <sys_open+0x168>
    if (omode & O_TRUNC)
    80005866:	4007f793          	andi	a5,a5,1024
    8000586a:	c399                	beqz	a5,80005870 <sys_open+0x11c>
      mask |= PERM_WRITE;
    8000586c:	00296913          	ori	s2,s2,2
    if (check_perm(ip, mask) < 0) {
    80005870:	85ca                	mv	a1,s2
    80005872:	8526                	mv	a0,s1
    80005874:	eb7fd0ef          	jal	8000372a <check_perm>
    80005878:	f20555e3          	bgez	a0,800057a2 <sys_open+0x4e>
      iunlockput(ip);
    8000587c:	8526                	mv	a0,s1
    8000587e:	87afe0ef          	jal	800038f8 <iunlockput>
      end_op();
    80005882:	927fe0ef          	jal	800041a8 <end_op>
      return -1;
    80005886:	557d                	li	a0,-1
    80005888:	74aa                	ld	s1,168(sp)
    8000588a:	790a                	ld	s2,160(sp)
    8000588c:	bf59                	j	80005822 <sys_open+0xce>
      end_op();
    8000588e:	91bfe0ef          	jal	800041a8 <end_op>
      return -1;
    80005892:	557d                	li	a0,-1
    80005894:	74aa                	ld	s1,168(sp)
    80005896:	790a                	ld	s2,160(sp)
    80005898:	b769                	j	80005822 <sys_open+0xce>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    8000589a:	f4c42783          	lw	a5,-180(s0)
      mask |= PERM_READ;
    8000589e:	4911                	li	s2,4
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800058a0:	dbe1                	beqz	a5,80005870 <sys_open+0x11c>
      iunlockput(ip);
    800058a2:	8526                	mv	a0,s1
    800058a4:	854fe0ef          	jal	800038f8 <iunlockput>
      end_op();
    800058a8:	901fe0ef          	jal	800041a8 <end_op>
      return -1;
    800058ac:	557d                	li	a0,-1
    800058ae:	74aa                	ld	s1,168(sp)
    800058b0:	790a                	ld	s2,160(sp)
    800058b2:	bf85                	j	80005822 <sys_open+0xce>
      mask |= PERM_READ;
    800058b4:	4911                	li	s2,4
    800058b6:	bf45                	j	80005866 <sys_open+0x112>
      mask |= PERM_WRITE;
    800058b8:	4909                	li	s2,2
    800058ba:	b775                	j	80005866 <sys_open+0x112>
      mask |= (PERM_READ | PERM_WRITE);
    800058bc:	4919                	li	s2,6
    800058be:	b765                	j	80005866 <sys_open+0x112>
    iunlockput(ip);
    800058c0:	8526                	mv	a0,s1
    800058c2:	836fe0ef          	jal	800038f8 <iunlockput>
    end_op();
    800058c6:	8e3fe0ef          	jal	800041a8 <end_op>
    return -1;
    800058ca:	557d                	li	a0,-1
    800058cc:	74aa                	ld	s1,168(sp)
    800058ce:	790a                	ld	s2,160(sp)
    800058d0:	bf89                	j	80005822 <sys_open+0xce>
      fileclose(f);
    800058d2:	854a                	mv	a0,s2
    800058d4:	d03fe0ef          	jal	800045d6 <fileclose>
    800058d8:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    800058da:	8526                	mv	a0,s1
    800058dc:	81cfe0ef          	jal	800038f8 <iunlockput>
    end_op();
    800058e0:	8c9fe0ef          	jal	800041a8 <end_op>
    return -1;
    800058e4:	557d                	li	a0,-1
    800058e6:	74aa                	ld	s1,168(sp)
    800058e8:	790a                	ld	s2,160(sp)
    800058ea:	bf25                	j	80005822 <sys_open+0xce>
    f->type = FD_DEVICE;
    800058ec:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    800058f0:	04649783          	lh	a5,70(s1)
    800058f4:	02f91223          	sh	a5,36(s2)
    800058f8:	b5e5                	j	800057e0 <sys_open+0x8c>
    itrunc(ip);
    800058fa:	8526                	mv	a0,s1
    800058fc:	e97fd0ef          	jal	80003792 <itrunc>
    80005900:	bf01                	j	80005810 <sys_open+0xbc>

0000000080005902 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005902:	7175                	addi	sp,sp,-144
    80005904:	e506                	sd	ra,136(sp)
    80005906:	e122                	sd	s0,128(sp)
    80005908:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000590a:	813fe0ef          	jal	8000411c <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    8000590e:	08000613          	li	a2,128
    80005912:	f7040593          	addi	a1,s0,-144
    80005916:	4501                	li	a0,0
    80005918:	a1afd0ef          	jal	80002b32 <argstr>
    8000591c:	02054363          	bltz	a0,80005942 <sys_mkdir+0x40>
    80005920:	4681                	li	a3,0
    80005922:	4601                	li	a2,0
    80005924:	4585                	li	a1,1
    80005926:	f7040513          	addi	a0,s0,-144
    8000592a:	855ff0ef          	jal	8000517e <create>
    8000592e:	c911                	beqz	a0,80005942 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005930:	fc9fd0ef          	jal	800038f8 <iunlockput>
  end_op();
    80005934:	875fe0ef          	jal	800041a8 <end_op>
  return 0;
    80005938:	4501                	li	a0,0
}
    8000593a:	60aa                	ld	ra,136(sp)
    8000593c:	640a                	ld	s0,128(sp)
    8000593e:	6149                	addi	sp,sp,144
    80005940:	8082                	ret
    end_op();
    80005942:	867fe0ef          	jal	800041a8 <end_op>
    return -1;
    80005946:	557d                	li	a0,-1
    80005948:	bfcd                	j	8000593a <sys_mkdir+0x38>

000000008000594a <sys_mknod>:

uint64
sys_mknod(void)
{
    8000594a:	7135                	addi	sp,sp,-160
    8000594c:	ed06                	sd	ra,152(sp)
    8000594e:	e922                	sd	s0,144(sp)
    80005950:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005952:	fcafe0ef          	jal	8000411c <begin_op>
  argint(1, &major);
    80005956:	f6c40593          	addi	a1,s0,-148
    8000595a:	4505                	li	a0,1
    8000595c:	99efd0ef          	jal	80002afa <argint>
  argint(2, &minor);
    80005960:	f6840593          	addi	a1,s0,-152
    80005964:	4509                	li	a0,2
    80005966:	994fd0ef          	jal	80002afa <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    8000596a:	08000613          	li	a2,128
    8000596e:	f7040593          	addi	a1,s0,-144
    80005972:	4501                	li	a0,0
    80005974:	9befd0ef          	jal	80002b32 <argstr>
    80005978:	02054563          	bltz	a0,800059a2 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    8000597c:	f6841683          	lh	a3,-152(s0)
    80005980:	f6c41603          	lh	a2,-148(s0)
    80005984:	458d                	li	a1,3
    80005986:	f7040513          	addi	a0,s0,-144
    8000598a:	ff4ff0ef          	jal	8000517e <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    8000598e:	c911                	beqz	a0,800059a2 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005990:	f69fd0ef          	jal	800038f8 <iunlockput>
  end_op();
    80005994:	815fe0ef          	jal	800041a8 <end_op>
  return 0;
    80005998:	4501                	li	a0,0
}
    8000599a:	60ea                	ld	ra,152(sp)
    8000599c:	644a                	ld	s0,144(sp)
    8000599e:	610d                	addi	sp,sp,160
    800059a0:	8082                	ret
    end_op();
    800059a2:	807fe0ef          	jal	800041a8 <end_op>
    return -1;
    800059a6:	557d                	li	a0,-1
    800059a8:	bfcd                	j	8000599a <sys_mknod+0x50>

00000000800059aa <sys_chdir>:

uint64
sys_chdir(void)
{
    800059aa:	7135                	addi	sp,sp,-160
    800059ac:	ed06                	sd	ra,152(sp)
    800059ae:	e922                	sd	s0,144(sp)
    800059b0:	e14a                	sd	s2,128(sp)
    800059b2:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800059b4:	fb7fb0ef          	jal	8000196a <myproc>
    800059b8:	892a                	mv	s2,a0

  begin_op();
    800059ba:	f62fe0ef          	jal	8000411c <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    800059be:	08000613          	li	a2,128
    800059c2:	f6040593          	addi	a1,s0,-160
    800059c6:	4501                	li	a0,0
    800059c8:	96afd0ef          	jal	80002b32 <argstr>
    800059cc:	04054363          	bltz	a0,80005a12 <sys_chdir+0x68>
    800059d0:	e526                	sd	s1,136(sp)
    800059d2:	f6040513          	addi	a0,s0,-160
    800059d6:	d68fe0ef          	jal	80003f3e <namei>
    800059da:	84aa                	mv	s1,a0
    800059dc:	c915                	beqz	a0,80005a10 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    800059de:	c4ffd0ef          	jal	8000362c <ilock>
  if (ip->type != T_DIR) {
    800059e2:	04449703          	lh	a4,68(s1)
    800059e6:	4785                	li	a5,1
    800059e8:	02f71963          	bne	a4,a5,80005a1a <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    800059ec:	8526                	mv	a0,s1
    800059ee:	cfdfd0ef          	jal	800036ea <iunlock>
  iput(p->cwd);
    800059f2:	15093503          	ld	a0,336(s2)
    800059f6:	e31fd0ef          	jal	80003826 <iput>
  end_op();
    800059fa:	faefe0ef          	jal	800041a8 <end_op>
  p->cwd = ip;
    800059fe:	14993823          	sd	s1,336(s2)
  return 0;
    80005a02:	4501                	li	a0,0
    80005a04:	64aa                	ld	s1,136(sp)
}
    80005a06:	60ea                	ld	ra,152(sp)
    80005a08:	644a                	ld	s0,144(sp)
    80005a0a:	690a                	ld	s2,128(sp)
    80005a0c:	610d                	addi	sp,sp,160
    80005a0e:	8082                	ret
    80005a10:	64aa                	ld	s1,136(sp)
    end_op();
    80005a12:	f96fe0ef          	jal	800041a8 <end_op>
    return -1;
    80005a16:	557d                	li	a0,-1
    80005a18:	b7fd                	j	80005a06 <sys_chdir+0x5c>
    iunlockput(ip);
    80005a1a:	8526                	mv	a0,s1
    80005a1c:	eddfd0ef          	jal	800038f8 <iunlockput>
    end_op();
    80005a20:	f88fe0ef          	jal	800041a8 <end_op>
    return -1;
    80005a24:	557d                	li	a0,-1
    80005a26:	64aa                	ld	s1,136(sp)
    80005a28:	bff9                	j	80005a06 <sys_chdir+0x5c>

0000000080005a2a <sys_exec>:

uint64
sys_exec(void)
{
    80005a2a:	7105                	addi	sp,sp,-480
    80005a2c:	ef86                	sd	ra,472(sp)
    80005a2e:	eba2                	sd	s0,464(sp)
    80005a30:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005a32:	e2840593          	addi	a1,s0,-472
    80005a36:	4505                	li	a0,1
    80005a38:	8defd0ef          	jal	80002b16 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    80005a3c:	08000613          	li	a2,128
    80005a40:	f3040593          	addi	a1,s0,-208
    80005a44:	4501                	li	a0,0
    80005a46:	8ecfd0ef          	jal	80002b32 <argstr>
    80005a4a:	87aa                	mv	a5,a0
    return -1;
    80005a4c:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005a4e:	0e07c063          	bltz	a5,80005b2e <sys_exec+0x104>
    80005a52:	e7a6                	sd	s1,456(sp)
    80005a54:	e3ca                	sd	s2,448(sp)
    80005a56:	ff4e                	sd	s3,440(sp)
    80005a58:	fb52                	sd	s4,432(sp)
    80005a5a:	f756                	sd	s5,424(sp)
    80005a5c:	f35a                	sd	s6,416(sp)
    80005a5e:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005a60:	e3040a13          	addi	s4,s0,-464
    80005a64:	10000613          	li	a2,256
    80005a68:	4581                	li	a1,0
    80005a6a:	8552                	mv	a0,s4
    80005a6c:	a9efb0ef          	jal	80000d0a <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    80005a70:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005a72:	89d2                	mv	s3,s4
    80005a74:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005a76:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005a7a:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    80005a7c:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005a80:	00391513          	slli	a0,s2,0x3
    80005a84:	85d6                	mv	a1,s5
    80005a86:	e2843783          	ld	a5,-472(s0)
    80005a8a:	953e                	add	a0,a0,a5
    80005a8c:	fe3fc0ef          	jal	80002a6e <fetchaddr>
    80005a90:	02054663          	bltz	a0,80005abc <sys_exec+0x92>
    if (uarg == 0) {
    80005a94:	e2043783          	ld	a5,-480(s0)
    80005a98:	c7a1                	beqz	a5,80005ae0 <sys_exec+0xb6>
    argv[i] = kalloc();
    80005a9a:	8d6fb0ef          	jal	80000b70 <kalloc>
    80005a9e:	85aa                	mv	a1,a0
    80005aa0:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    80005aa4:	cd01                	beqz	a0,80005abc <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005aa6:	865a                	mv	a2,s6
    80005aa8:	e2043503          	ld	a0,-480(s0)
    80005aac:	80cfd0ef          	jal	80002ab8 <fetchstr>
    80005ab0:	00054663          	bltz	a0,80005abc <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    80005ab4:	0905                	addi	s2,s2,1
    80005ab6:	09a1                	addi	s3,s3,8
    80005ab8:	fd7914e3          	bne	s2,s7,80005a80 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005abc:	100a0a13          	addi	s4,s4,256
    80005ac0:	6088                	ld	a0,0(s1)
    80005ac2:	cd31                	beqz	a0,80005b1e <sys_exec+0xf4>
    kfree(argv[i]);
    80005ac4:	fc5fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005ac8:	04a1                	addi	s1,s1,8
    80005aca:	ff449be3          	bne	s1,s4,80005ac0 <sys_exec+0x96>
  return -1;
    80005ace:	557d                	li	a0,-1
    80005ad0:	64be                	ld	s1,456(sp)
    80005ad2:	691e                	ld	s2,448(sp)
    80005ad4:	79fa                	ld	s3,440(sp)
    80005ad6:	7a5a                	ld	s4,432(sp)
    80005ad8:	7aba                	ld	s5,424(sp)
    80005ada:	7b1a                	ld	s6,416(sp)
    80005adc:	6bfa                	ld	s7,408(sp)
    80005ade:	a881                	j	80005b2e <sys_exec+0x104>
      argv[i] = 0;
    80005ae0:	0009079b          	sext.w	a5,s2
    80005ae4:	e3040593          	addi	a1,s0,-464
    80005ae8:	078e                	slli	a5,a5,0x3
    80005aea:	97ae                	add	a5,a5,a1
    80005aec:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005af0:	f3040513          	addi	a0,s0,-208
    80005af4:	a92ff0ef          	jal	80004d86 <kexec>
    80005af8:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005afa:	100a0a13          	addi	s4,s4,256
    80005afe:	6088                	ld	a0,0(s1)
    80005b00:	c511                	beqz	a0,80005b0c <sys_exec+0xe2>
    kfree(argv[i]);
    80005b02:	f87fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b06:	04a1                	addi	s1,s1,8
    80005b08:	ff449be3          	bne	s1,s4,80005afe <sys_exec+0xd4>
  return ret;
    80005b0c:	854a                	mv	a0,s2
    80005b0e:	64be                	ld	s1,456(sp)
    80005b10:	691e                	ld	s2,448(sp)
    80005b12:	79fa                	ld	s3,440(sp)
    80005b14:	7a5a                	ld	s4,432(sp)
    80005b16:	7aba                	ld	s5,424(sp)
    80005b18:	7b1a                	ld	s6,416(sp)
    80005b1a:	6bfa                	ld	s7,408(sp)
    80005b1c:	a809                	j	80005b2e <sys_exec+0x104>
  return -1;
    80005b1e:	557d                	li	a0,-1
    80005b20:	64be                	ld	s1,456(sp)
    80005b22:	691e                	ld	s2,448(sp)
    80005b24:	79fa                	ld	s3,440(sp)
    80005b26:	7a5a                	ld	s4,432(sp)
    80005b28:	7aba                	ld	s5,424(sp)
    80005b2a:	7b1a                	ld	s6,416(sp)
    80005b2c:	6bfa                	ld	s7,408(sp)
}
    80005b2e:	60fe                	ld	ra,472(sp)
    80005b30:	645e                	ld	s0,464(sp)
    80005b32:	613d                	addi	sp,sp,480
    80005b34:	8082                	ret

0000000080005b36 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005b36:	7139                	addi	sp,sp,-64
    80005b38:	fc06                	sd	ra,56(sp)
    80005b3a:	f822                	sd	s0,48(sp)
    80005b3c:	f426                	sd	s1,40(sp)
    80005b3e:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005b40:	e2bfb0ef          	jal	8000196a <myproc>
    80005b44:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005b46:	fd840593          	addi	a1,s0,-40
    80005b4a:	4501                	li	a0,0
    80005b4c:	fcbfc0ef          	jal	80002b16 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005b50:	fc840593          	addi	a1,s0,-56
    80005b54:	fd040513          	addi	a0,s0,-48
    80005b58:	eaffe0ef          	jal	80004a06 <pipealloc>
    return -1;
    80005b5c:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005b5e:	0a054963          	bltz	a0,80005c10 <sys_pipe+0xda>
  fd0 = -1;
    80005b62:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005b66:	fd043503          	ld	a0,-48(s0)
    80005b6a:	dd4ff0ef          	jal	8000513e <fdalloc>
    80005b6e:	fca42223          	sw	a0,-60(s0)
    80005b72:	08054663          	bltz	a0,80005bfe <sys_pipe+0xc8>
    80005b76:	fc843503          	ld	a0,-56(s0)
    80005b7a:	dc4ff0ef          	jal	8000513e <fdalloc>
    80005b7e:	fca42023          	sw	a0,-64(s0)
    80005b82:	06054463          	bltz	a0,80005bea <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005b86:	4711                	li	a4,4
    80005b88:	fc440693          	addi	a3,s0,-60
    80005b8c:	fd843603          	ld	a2,-40(s0)
    80005b90:	64ac                	ld	a1,72(s1)
    80005b92:	68a8                	ld	a0,80(s1)
    80005b94:	a19fb0ef          	jal	800015ac <copyout>
    80005b98:	00054f63          	bltz	a0,80005bb6 <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80005b9c:	4711                	li	a4,4
    80005b9e:	fc040693          	addi	a3,s0,-64
    80005ba2:	fd843603          	ld	a2,-40(s0)
    80005ba6:	963a                	add	a2,a2,a4
    80005ba8:	64ac                	ld	a1,72(s1)
    80005baa:	68a8                	ld	a0,80(s1)
    80005bac:	a01fb0ef          	jal	800015ac <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005bb0:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005bb2:	04055f63          	bgez	a0,80005c10 <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    80005bb6:	fc442783          	lw	a5,-60(s0)
    80005bba:	078e                	slli	a5,a5,0x3
    80005bbc:	0d078793          	addi	a5,a5,208
    80005bc0:	97a6                	add	a5,a5,s1
    80005bc2:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005bc6:	fc042783          	lw	a5,-64(s0)
    80005bca:	078e                	slli	a5,a5,0x3
    80005bcc:	0d078793          	addi	a5,a5,208
    80005bd0:	94be                	add	s1,s1,a5
    80005bd2:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005bd6:	fd043503          	ld	a0,-48(s0)
    80005bda:	9fdfe0ef          	jal	800045d6 <fileclose>
    fileclose(wf);
    80005bde:	fc843503          	ld	a0,-56(s0)
    80005be2:	9f5fe0ef          	jal	800045d6 <fileclose>
    return -1;
    80005be6:	57fd                	li	a5,-1
    80005be8:	a025                	j	80005c10 <sys_pipe+0xda>
    if (fd0 >= 0)
    80005bea:	fc442783          	lw	a5,-60(s0)
    80005bee:	0007c863          	bltz	a5,80005bfe <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80005bf2:	078e                	slli	a5,a5,0x3
    80005bf4:	0d078793          	addi	a5,a5,208
    80005bf8:	97a6                	add	a5,a5,s1
    80005bfa:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005bfe:	fd043503          	ld	a0,-48(s0)
    80005c02:	9d5fe0ef          	jal	800045d6 <fileclose>
    fileclose(wf);
    80005c06:	fc843503          	ld	a0,-56(s0)
    80005c0a:	9cdfe0ef          	jal	800045d6 <fileclose>
    return -1;
    80005c0e:	57fd                	li	a5,-1
}
    80005c10:	853e                	mv	a0,a5
    80005c12:	70e2                	ld	ra,56(sp)
    80005c14:	7442                	ld	s0,48(sp)
    80005c16:	74a2                	ld	s1,40(sp)
    80005c18:	6121                	addi	sp,sp,64
    80005c1a:	8082                	ret

0000000080005c1c <sys_fdinfo>:

/* MODULE 3: File Descriptor Info */
uint64
sys_fdinfo(void)
{
    80005c1c:	7179                	addi	sp,sp,-48
    80005c1e:	f406                	sd	ra,40(sp)
    80005c20:	f022                	sd	s0,32(sp)
    80005c22:	1800                	addi	s0,sp,48
  int fd;
  struct file *f;
  uint64 info_addr;

  argaddr(1, &info_addr);
    80005c24:	fd840593          	addi	a1,s0,-40
    80005c28:	4505                	li	a0,1
    80005c2a:	eedfc0ef          	jal	80002b16 <argaddr>
  if (info_addr == 0 || info_addr >= MAXVA)
    80005c2e:	fd843703          	ld	a4,-40(s0)
    80005c32:	177d                	addi	a4,a4,-1
    80005c34:	f80007b7          	lui	a5,0xf8000
    80005c38:	83e9                	srli	a5,a5,0x1a
    return -1;
    80005c3a:	557d                	li	a0,-1
  if (info_addr == 0 || info_addr >= MAXVA)
    80005c3c:	02e7e363          	bltu	a5,a4,80005c62 <sys_fdinfo+0x46>

  if (argfd(0, &fd, &f) < 0)
    80005c40:	fe040613          	addi	a2,s0,-32
    80005c44:	fec40593          	addi	a1,s0,-20
    80005c48:	4501                	li	a0,0
    80005c4a:	c9aff0ef          	jal	800050e4 <argfd>
    80005c4e:	87aa                	mv	a5,a0
    return -1;
    80005c50:	557d                	li	a0,-1
  if (argfd(0, &fd, &f) < 0)
    80005c52:	0007c863          	bltz	a5,80005c62 <sys_fdinfo+0x46>

  return fileinfo(f, info_addr);
    80005c56:	fd843583          	ld	a1,-40(s0)
    80005c5a:	fe043503          	ld	a0,-32(s0)
    80005c5e:	aabfe0ef          	jal	80004708 <fileinfo>
}
    80005c62:	70a2                	ld	ra,40(sp)
    80005c64:	7402                	ld	s0,32(sp)
    80005c66:	6145                	addi	sp,sp,48
    80005c68:	8082                	ret

0000000080005c6a <sys_chmod>:

/* MODULE 5: User IDs and File Permissions - chmod */
uint64
sys_chmod(void)
{
    80005c6a:	7171                	addi	sp,sp,-176
    80005c6c:	f506                	sd	ra,168(sp)
    80005c6e:	f122                	sd	s0,160(sp)
    80005c70:	e94a                	sd	s2,144(sp)
    80005c72:	1900                	addi	s0,sp,176
  char path[MAXPATH];
  int mode;
  struct inode *ip;
  struct proc *p = myproc();
    80005c74:	cf7fb0ef          	jal	8000196a <myproc>
    80005c78:	892a                	mv	s2,a0

  if (argstr(0, path, MAXPATH) < 0)
    80005c7a:	08000613          	li	a2,128
    80005c7e:	f6040593          	addi	a1,s0,-160
    80005c82:	4501                	li	a0,0
    80005c84:	eaffc0ef          	jal	80002b32 <argstr>
    return -1;
    80005c88:	57fd                	li	a5,-1
  if (argstr(0, path, MAXPATH) < 0)
    80005c8a:	04054963          	bltz	a0,80005cdc <sys_chmod+0x72>
    80005c8e:	ed26                	sd	s1,152(sp)
  argint(1, &mode);
    80005c90:	f5c40593          	addi	a1,s0,-164
    80005c94:	4505                	li	a0,1
    80005c96:	e65fc0ef          	jal	80002afa <argint>

  begin_op();
    80005c9a:	c82fe0ef          	jal	8000411c <begin_op>
  if ((ip = namei(path)) == 0) {
    80005c9e:	f6040513          	addi	a0,s0,-160
    80005ca2:	a9cfe0ef          	jal	80003f3e <namei>
    80005ca6:	84aa                	mv	s1,a0
    80005ca8:	c121                	beqz	a0,80005ce8 <sys_chmod+0x7e>
    end_op();
    return -1;
  }

  ilock(ip);
    80005caa:	983fd0ef          	jal	8000362c <ilock>

  // Only the owner of the file or root (UID 0) may change its permissions
  if (p->uid != 0 && p->uid != ip->uid) {
    80005cae:	1a892783          	lw	a5,424(s2)
    80005cb2:	c789                	beqz	a5,80005cbc <sys_chmod+0x52>
    80005cb4:	05049703          	lh	a4,80(s1)
    80005cb8:	02f71d63          	bne	a4,a5,80005cf2 <sys_chmod+0x88>
    iunlockput(ip);
    end_op();
    return -1;
  }

  ip->mode = (mode & 0777);
    80005cbc:	f5c42783          	lw	a5,-164(s0)
    80005cc0:	1ff7f793          	andi	a5,a5,511
    80005cc4:	04f49923          	sh	a5,82(s1)
  iupdate(ip);
    80005cc8:	8526                	mv	a0,s1
    80005cca:	89ffd0ef          	jal	80003568 <iupdate>

  iunlockput(ip);
    80005cce:	8526                	mv	a0,s1
    80005cd0:	c29fd0ef          	jal	800038f8 <iunlockput>
  end_op();
    80005cd4:	cd4fe0ef          	jal	800041a8 <end_op>
  return 0;
    80005cd8:	4781                	li	a5,0
    80005cda:	64ea                	ld	s1,152(sp)
}
    80005cdc:	853e                	mv	a0,a5
    80005cde:	70aa                	ld	ra,168(sp)
    80005ce0:	740a                	ld	s0,160(sp)
    80005ce2:	694a                	ld	s2,144(sp)
    80005ce4:	614d                	addi	sp,sp,176
    80005ce6:	8082                	ret
    end_op();
    80005ce8:	cc0fe0ef          	jal	800041a8 <end_op>
    return -1;
    80005cec:	57fd                	li	a5,-1
    80005cee:	64ea                	ld	s1,152(sp)
    80005cf0:	b7f5                	j	80005cdc <sys_chmod+0x72>
    iunlockput(ip);
    80005cf2:	8526                	mv	a0,s1
    80005cf4:	c05fd0ef          	jal	800038f8 <iunlockput>
    end_op();
    80005cf8:	cb0fe0ef          	jal	800041a8 <end_op>
    return -1;
    80005cfc:	57fd                	li	a5,-1
    80005cfe:	64ea                	ld	s1,152(sp)
    80005d00:	bff1                	j	80005cdc <sys_chmod+0x72>
	...

0000000080005d10 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005d10:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005d12:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005d14:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005d16:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005d18:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80005d1a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80005d1c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005d1e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005d20:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005d22:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005d24:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005d26:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005d28:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80005d2a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80005d2c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005d2e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005d30:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005d32:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005d34:	c49fc0ef          	jal	8000297c <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005d38:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80005d3a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80005d3c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005d3e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005d40:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005d42:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005d44:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005d46:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005d48:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80005d4a:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80005d4c:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005d4e:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005d50:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005d52:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005d54:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005d56:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005d58:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80005d5a:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80005d5c:	10200073          	sret
    80005d60:	0001                	nop
    80005d62:	00000013          	nop
    80005d66:	00000013          	nop
    80005d6a:	00000013          	nop

0000000080005d6e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005d6e:	1141                	addi	sp,sp,-16
    80005d70:	e406                	sd	ra,8(sp)
    80005d72:	e022                	sd	s0,0(sp)
    80005d74:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005d76:	0c000737          	lui	a4,0xc000
    80005d7a:	4785                	li	a5,1
    80005d7c:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80005d7e:	c35c                	sw	a5,4(a4)
}
    80005d80:	60a2                	ld	ra,8(sp)
    80005d82:	6402                	ld	s0,0(sp)
    80005d84:	0141                	addi	sp,sp,16
    80005d86:	8082                	ret

0000000080005d88 <plicinithart>:

void
plicinithart(void)
{
    80005d88:	1141                	addi	sp,sp,-16
    80005d8a:	e406                	sd	ra,8(sp)
    80005d8c:	e022                	sd	s0,0(sp)
    80005d8e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005d90:	ba7fb0ef          	jal	80001936 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80005d94:	0085179b          	slliw	a5,a0,0x8
    80005d98:	0c002737          	lui	a4,0xc002
    80005d9c:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005da0:	97ba                	add	a5,a5,a4
    80005da2:	40200713          	li	a4,1026
    80005da6:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005da8:	00d5151b          	slliw	a0,a0,0xd
    80005dac:	0c2017b7          	lui	a5,0xc201
    80005db0:	953e                	add	a0,a0,a5
    80005db2:	00052023          	sw	zero,0(a0)
}
    80005db6:	60a2                	ld	ra,8(sp)
    80005db8:	6402                	ld	s0,0(sp)
    80005dba:	0141                	addi	sp,sp,16
    80005dbc:	8082                	ret

0000000080005dbe <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005dbe:	1141                	addi	sp,sp,-16
    80005dc0:	e406                	sd	ra,8(sp)
    80005dc2:	e022                	sd	s0,0(sp)
    80005dc4:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005dc6:	b71fb0ef          	jal	80001936 <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    80005dca:	00d5151b          	slliw	a0,a0,0xd
    80005dce:	0c2017b7          	lui	a5,0xc201
    80005dd2:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005dd4:	953e                	add	a0,a0,a5
    80005dd6:	4108                	lw	a0,0(a0)
  return irq;
}
    80005dd8:	60a2                	ld	ra,8(sp)
    80005dda:	6402                	ld	s0,0(sp)
    80005ddc:	0141                	addi	sp,sp,16
    80005dde:	8082                	ret

0000000080005de0 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005de0:	1101                	addi	sp,sp,-32
    80005de2:	ec06                	sd	ra,24(sp)
    80005de4:	e822                	sd	s0,16(sp)
    80005de6:	e426                	sd	s1,8(sp)
    80005de8:	1000                	addi	s0,sp,32
    80005dea:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005dec:	b4bfb0ef          	jal	80001936 <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005df0:	00d5179b          	slliw	a5,a0,0xd
    80005df4:	0c201737          	lui	a4,0xc201
    80005df8:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    80005dfa:	97ba                	add	a5,a5,a4
    80005dfc:	c384                	sw	s1,0(a5)
}
    80005dfe:	60e2                	ld	ra,24(sp)
    80005e00:	6442                	ld	s0,16(sp)
    80005e02:	64a2                	ld	s1,8(sp)
    80005e04:	6105                	addi	sp,sp,32
    80005e06:	8082                	ret

0000000080005e08 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005e08:	1141                	addi	sp,sp,-16
    80005e0a:	e406                	sd	ra,8(sp)
    80005e0c:	e022                	sd	s0,0(sp)
    80005e0e:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005e10:	479d                	li	a5,7
    80005e12:	04a7ca63          	blt	a5,a0,80005e66 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005e16:	00020797          	auipc	a5,0x20
    80005e1a:	ef278793          	addi	a5,a5,-270 # 80025d08 <disk>
    80005e1e:	97aa                	add	a5,a5,a0
    80005e20:	0187c783          	lbu	a5,24(a5)
    80005e24:	e7b9                	bnez	a5,80005e72 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005e26:	00451693          	slli	a3,a0,0x4
    80005e2a:	00020797          	auipc	a5,0x20
    80005e2e:	ede78793          	addi	a5,a5,-290 # 80025d08 <disk>
    80005e32:	6398                	ld	a4,0(a5)
    80005e34:	9736                	add	a4,a4,a3
    80005e36:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005e3a:	6398                	ld	a4,0(a5)
    80005e3c:	9736                	add	a4,a4,a3
    80005e3e:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005e42:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005e46:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005e4a:	97aa                	add	a5,a5,a0
    80005e4c:	4705                	li	a4,1
    80005e4e:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005e52:	00020517          	auipc	a0,0x20
    80005e56:	ece50513          	addi	a0,a0,-306 # 80025d20 <disk+0x18>
    80005e5a:	9f2fc0ef          	jal	8000204c <wakeup>
}
    80005e5e:	60a2                	ld	ra,8(sp)
    80005e60:	6402                	ld	s0,0(sp)
    80005e62:	0141                	addi	sp,sp,16
    80005e64:	8082                	ret
    panic("free_desc 1");
    80005e66:	00002517          	auipc	a0,0x2
    80005e6a:	7d250513          	addi	a0,a0,2002 # 80008638 <etext+0x638>
    80005e6e:	9e9fa0ef          	jal	80000856 <panic>
    panic("free_desc 2");
    80005e72:	00002517          	auipc	a0,0x2
    80005e76:	7d650513          	addi	a0,a0,2006 # 80008648 <etext+0x648>
    80005e7a:	9ddfa0ef          	jal	80000856 <panic>

0000000080005e7e <virtio_disk_init>:
{
    80005e7e:	1101                	addi	sp,sp,-32
    80005e80:	ec06                	sd	ra,24(sp)
    80005e82:	e822                	sd	s0,16(sp)
    80005e84:	e426                	sd	s1,8(sp)
    80005e86:	e04a                	sd	s2,0(sp)
    80005e88:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005e8a:	00002597          	auipc	a1,0x2
    80005e8e:	7ce58593          	addi	a1,a1,1998 # 80008658 <etext+0x658>
    80005e92:	00020517          	auipc	a0,0x20
    80005e96:	f9e50513          	addi	a0,a0,-98 # 80025e30 <disk+0x128>
    80005e9a:	d31fa0ef          	jal	80000bca <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005e9e:	100017b7          	lui	a5,0x10001
    80005ea2:	4398                	lw	a4,0(a5)
    80005ea4:	2701                	sext.w	a4,a4
    80005ea6:	747277b7          	lui	a5,0x74727
    80005eaa:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005eae:	14f71863          	bne	a4,a5,80005ffe <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005eb2:	100017b7          	lui	a5,0x10001
    80005eb6:	43dc                	lw	a5,4(a5)
    80005eb8:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005eba:	4709                	li	a4,2
    80005ebc:	14e79163          	bne	a5,a4,80005ffe <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005ec0:	100017b7          	lui	a5,0x10001
    80005ec4:	479c                	lw	a5,8(a5)
    80005ec6:	2781                	sext.w	a5,a5
    80005ec8:	12e79b63          	bne	a5,a4,80005ffe <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005ecc:	100017b7          	lui	a5,0x10001
    80005ed0:	47d8                	lw	a4,12(a5)
    80005ed2:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005ed4:	554d47b7          	lui	a5,0x554d4
    80005ed8:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005edc:	12f71163          	bne	a4,a5,80005ffe <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005ee0:	100017b7          	lui	a5,0x10001
    80005ee4:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005ee8:	4705                	li	a4,1
    80005eea:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005eec:	470d                	li	a4,3
    80005eee:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005ef0:	10001737          	lui	a4,0x10001
    80005ef4:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005ef6:	c7ffe6b7          	lui	a3,0xc7ffe
    80005efa:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fd7447>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005efe:	8f75                	and	a4,a4,a3
    80005f00:	100016b7          	lui	a3,0x10001
    80005f04:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f06:	472d                	li	a4,11
    80005f08:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f0a:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005f0e:	439c                	lw	a5,0(a5)
    80005f10:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005f14:	8ba1                	andi	a5,a5,8
    80005f16:	0e078a63          	beqz	a5,8000600a <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005f1a:	100017b7          	lui	a5,0x10001
    80005f1e:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005f22:	43fc                	lw	a5,68(a5)
    80005f24:	2781                	sext.w	a5,a5
    80005f26:	0e079863          	bnez	a5,80006016 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005f2a:	100017b7          	lui	a5,0x10001
    80005f2e:	5bdc                	lw	a5,52(a5)
    80005f30:	2781                	sext.w	a5,a5
  if (max == 0)
    80005f32:	0e078863          	beqz	a5,80006022 <virtio_disk_init+0x1a4>
  if (max < NUM)
    80005f36:	471d                	li	a4,7
    80005f38:	0ef77b63          	bgeu	a4,a5,8000602e <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80005f3c:	c35fa0ef          	jal	80000b70 <kalloc>
    80005f40:	00020497          	auipc	s1,0x20
    80005f44:	dc848493          	addi	s1,s1,-568 # 80025d08 <disk>
    80005f48:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005f4a:	c27fa0ef          	jal	80000b70 <kalloc>
    80005f4e:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80005f50:	c21fa0ef          	jal	80000b70 <kalloc>
    80005f54:	87aa                	mv	a5,a0
    80005f56:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80005f58:	6088                	ld	a0,0(s1)
    80005f5a:	0e050063          	beqz	a0,8000603a <virtio_disk_init+0x1bc>
    80005f5e:	00020717          	auipc	a4,0x20
    80005f62:	db273703          	ld	a4,-590(a4) # 80025d10 <disk+0x8>
    80005f66:	cb71                	beqz	a4,8000603a <virtio_disk_init+0x1bc>
    80005f68:	cbe9                	beqz	a5,8000603a <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80005f6a:	6605                	lui	a2,0x1
    80005f6c:	4581                	li	a1,0
    80005f6e:	d9dfa0ef          	jal	80000d0a <memset>
  memset(disk.avail, 0, PGSIZE);
    80005f72:	00020497          	auipc	s1,0x20
    80005f76:	d9648493          	addi	s1,s1,-618 # 80025d08 <disk>
    80005f7a:	6605                	lui	a2,0x1
    80005f7c:	4581                	li	a1,0
    80005f7e:	6488                	ld	a0,8(s1)
    80005f80:	d8bfa0ef          	jal	80000d0a <memset>
  memset(disk.used, 0, PGSIZE);
    80005f84:	6605                	lui	a2,0x1
    80005f86:	4581                	li	a1,0
    80005f88:	6888                	ld	a0,16(s1)
    80005f8a:	d81fa0ef          	jal	80000d0a <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005f8e:	100017b7          	lui	a5,0x10001
    80005f92:	4721                	li	a4,8
    80005f94:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005f96:	4098                	lw	a4,0(s1)
    80005f98:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005f9c:	40d8                	lw	a4,4(s1)
    80005f9e:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005fa2:	649c                	ld	a5,8(s1)
    80005fa4:	0007869b          	sext.w	a3,a5
    80005fa8:	10001737          	lui	a4,0x10001
    80005fac:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005fb0:	9781                	srai	a5,a5,0x20
    80005fb2:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005fb6:	689c                	ld	a5,16(s1)
    80005fb8:	0007869b          	sext.w	a3,a5
    80005fbc:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005fc0:	9781                	srai	a5,a5,0x20
    80005fc2:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005fc6:	4785                	li	a5,1
    80005fc8:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005fca:	00f48c23          	sb	a5,24(s1)
    80005fce:	00f48ca3          	sb	a5,25(s1)
    80005fd2:	00f48d23          	sb	a5,26(s1)
    80005fd6:	00f48da3          	sb	a5,27(s1)
    80005fda:	00f48e23          	sb	a5,28(s1)
    80005fde:	00f48ea3          	sb	a5,29(s1)
    80005fe2:	00f48f23          	sb	a5,30(s1)
    80005fe6:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005fea:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005fee:	07272823          	sw	s2,112(a4)
}
    80005ff2:	60e2                	ld	ra,24(sp)
    80005ff4:	6442                	ld	s0,16(sp)
    80005ff6:	64a2                	ld	s1,8(sp)
    80005ff8:	6902                	ld	s2,0(sp)
    80005ffa:	6105                	addi	sp,sp,32
    80005ffc:	8082                	ret
    panic("could not find virtio disk");
    80005ffe:	00002517          	auipc	a0,0x2
    80006002:	66a50513          	addi	a0,a0,1642 # 80008668 <etext+0x668>
    80006006:	851fa0ef          	jal	80000856 <panic>
    panic("virtio disk FEATURES_OK unset");
    8000600a:	00002517          	auipc	a0,0x2
    8000600e:	67e50513          	addi	a0,a0,1662 # 80008688 <etext+0x688>
    80006012:	845fa0ef          	jal	80000856 <panic>
    panic("virtio disk should not be ready");
    80006016:	00002517          	auipc	a0,0x2
    8000601a:	69250513          	addi	a0,a0,1682 # 800086a8 <etext+0x6a8>
    8000601e:	839fa0ef          	jal	80000856 <panic>
    panic("virtio disk has no queue 0");
    80006022:	00002517          	auipc	a0,0x2
    80006026:	6a650513          	addi	a0,a0,1702 # 800086c8 <etext+0x6c8>
    8000602a:	82dfa0ef          	jal	80000856 <panic>
    panic("virtio disk max queue too short");
    8000602e:	00002517          	auipc	a0,0x2
    80006032:	6ba50513          	addi	a0,a0,1722 # 800086e8 <etext+0x6e8>
    80006036:	821fa0ef          	jal	80000856 <panic>
    panic("virtio disk kalloc");
    8000603a:	00002517          	auipc	a0,0x2
    8000603e:	6ce50513          	addi	a0,a0,1742 # 80008708 <etext+0x708>
    80006042:	815fa0ef          	jal	80000856 <panic>

0000000080006046 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80006046:	711d                	addi	sp,sp,-96
    80006048:	ec86                	sd	ra,88(sp)
    8000604a:	e8a2                	sd	s0,80(sp)
    8000604c:	e4a6                	sd	s1,72(sp)
    8000604e:	e0ca                	sd	s2,64(sp)
    80006050:	fc4e                	sd	s3,56(sp)
    80006052:	f852                	sd	s4,48(sp)
    80006054:	f456                	sd	s5,40(sp)
    80006056:	f05a                	sd	s6,32(sp)
    80006058:	ec5e                	sd	s7,24(sp)
    8000605a:	e862                	sd	s8,16(sp)
    8000605c:	1080                	addi	s0,sp,96
    8000605e:	89aa                	mv	s3,a0
    80006060:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80006062:	00c52b83          	lw	s7,12(a0)
    80006066:	001b9b9b          	slliw	s7,s7,0x1
    8000606a:	1b82                	slli	s7,s7,0x20
    8000606c:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80006070:	00020517          	auipc	a0,0x20
    80006074:	dc050513          	addi	a0,a0,-576 # 80025e30 <disk+0x128>
    80006078:	bd3fa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < NUM; i++) {
    8000607c:	44a1                	li	s1,8
      disk.free[i] = 0;
    8000607e:	00020a97          	auipc	s5,0x20
    80006082:	c8aa8a93          	addi	s5,s5,-886 # 80025d08 <disk>
  for (int i = 0; i < 3; i++) {
    80006086:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80006088:	5c7d                	li	s8,-1
    8000608a:	a8a5                	j	80006102 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    8000608c:	00fa8733          	add	a4,s5,a5
    80006090:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80006094:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80006096:	0207c563          	bltz	a5,800060c0 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    8000609a:	2905                	addiw	s2,s2,1
    8000609c:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    8000609e:	07490663          	beq	s2,s4,8000610a <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    800060a2:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    800060a4:	00020717          	auipc	a4,0x20
    800060a8:	c6470713          	addi	a4,a4,-924 # 80025d08 <disk>
    800060ac:	4781                	li	a5,0
    if (disk.free[i]) {
    800060ae:	01874683          	lbu	a3,24(a4)
    800060b2:	fee9                	bnez	a3,8000608c <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    800060b4:	2785                	addiw	a5,a5,1
    800060b6:	0705                	addi	a4,a4,1
    800060b8:	fe979be3          	bne	a5,s1,800060ae <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    800060bc:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    800060c0:	01205d63          	blez	s2,800060da <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    800060c4:	fa042503          	lw	a0,-96(s0)
    800060c8:	d41ff0ef          	jal	80005e08 <free_desc>
      for (int j = 0; j < i; j++)
    800060cc:	4785                	li	a5,1
    800060ce:	0127d663          	bge	a5,s2,800060da <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    800060d2:	fa442503          	lw	a0,-92(s0)
    800060d6:	d33ff0ef          	jal	80005e08 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    800060da:	00020517          	auipc	a0,0x20
    800060de:	c4650513          	addi	a0,a0,-954 # 80025d20 <disk+0x18>
    800060e2:	efffb0ef          	jal	80001fe0 <sleep_prepare>
    release(&disk.vdisk_lock);
    800060e6:	00020517          	auipc	a0,0x20
    800060ea:	d4a50513          	addi	a0,a0,-694 # 80025e30 <disk+0x128>
    800060ee:	be5fa0ef          	jal	80000cd2 <release>
    sleep();
    800060f2:	f2bfb0ef          	jal	8000201c <sleep>
    acquire(&disk.vdisk_lock);
    800060f6:	00020517          	auipc	a0,0x20
    800060fa:	d3a50513          	addi	a0,a0,-710 # 80025e30 <disk+0x128>
    800060fe:	b4dfa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < 3; i++) {
    80006102:	fa040613          	addi	a2,s0,-96
    80006106:	4901                	li	s2,0
    80006108:	bf69                	j	800060a2 <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000610a:	fa042503          	lw	a0,-96(s0)
    8000610e:	00451693          	slli	a3,a0,0x4

  if (write)
    80006112:	00020797          	auipc	a5,0x20
    80006116:	bf678793          	addi	a5,a5,-1034 # 80025d08 <disk>
    8000611a:	00451713          	slli	a4,a0,0x4
    8000611e:	0a070713          	addi	a4,a4,160
    80006122:	973e                	add	a4,a4,a5
    80006124:	01603633          	snez	a2,s6
    80006128:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    8000612a:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    8000612e:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80006132:	6398                	ld	a4,0(a5)
    80006134:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006136:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    8000613a:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    8000613c:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    8000613e:	6390                	ld	a2,0(a5)
    80006140:	00d60833          	add	a6,a2,a3
    80006144:	4741                	li	a4,16
    80006146:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    8000614a:	4585                	li	a1,1
    8000614c:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80006150:	fa442703          	lw	a4,-92(s0)
    80006154:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80006158:	0712                	slli	a4,a4,0x4
    8000615a:	963a                	add	a2,a2,a4
    8000615c:	05898813          	addi	a6,s3,88
    80006160:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80006164:	0007b883          	ld	a7,0(a5)
    80006168:	9746                	add	a4,a4,a7
    8000616a:	40000613          	li	a2,1024
    8000616e:	c710                	sw	a2,8(a4)
  if (write)
    80006170:	001b3613          	seqz	a2,s6
    80006174:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80006178:	8e4d                	or	a2,a2,a1
    8000617a:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    8000617e:	fa842603          	lw	a2,-88(s0)
    80006182:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80006186:	00451813          	slli	a6,a0,0x4
    8000618a:	02080813          	addi	a6,a6,32
    8000618e:	983e                	add	a6,a6,a5
    80006190:	577d                	li	a4,-1
    80006192:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80006196:	0612                	slli	a2,a2,0x4
    80006198:	98b2                	add	a7,a7,a2
    8000619a:	03068713          	addi	a4,a3,48
    8000619e:	973e                	add	a4,a4,a5
    800061a0:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    800061a4:	6398                	ld	a4,0(a5)
    800061a6:	9732                	add	a4,a4,a2
    800061a8:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    800061aa:	4689                	li	a3,2
    800061ac:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    800061b0:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    800061b4:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    800061b8:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    800061bc:	6794                	ld	a3,8(a5)
    800061be:	0026d703          	lhu	a4,2(a3)
    800061c2:	8b1d                	andi	a4,a4,7
    800061c4:	0706                	slli	a4,a4,0x1
    800061c6:	96ba                	add	a3,a3,a4
    800061c8:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    800061cc:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    800061d0:	6798                	ld	a4,8(a5)
    800061d2:	00275783          	lhu	a5,2(a4)
    800061d6:	2785                	addiw	a5,a5,1
    800061d8:	00f71123          	sh	a5,2(a4)
    800061dc:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800061e0:	100017b7          	lui	a5,0x10001
    800061e4:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    800061e8:	0049a783          	lw	a5,4(s3)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    800061ec:	00020497          	auipc	s1,0x20
    800061f0:	c4448493          	addi	s1,s1,-956 # 80025e30 <disk+0x128>
  while (b->disk == 1) {
    800061f4:	892e                	mv	s2,a1
    800061f6:	02b79163          	bne	a5,a1,80006218 <virtio_disk_rw+0x1d2>
    sleep_prepare(b);
    800061fa:	854e                	mv	a0,s3
    800061fc:	de5fb0ef          	jal	80001fe0 <sleep_prepare>
    release(&disk.vdisk_lock);
    80006200:	8526                	mv	a0,s1
    80006202:	ad1fa0ef          	jal	80000cd2 <release>
    sleep();
    80006206:	e17fb0ef          	jal	8000201c <sleep>
    acquire(&disk.vdisk_lock);
    8000620a:	8526                	mv	a0,s1
    8000620c:	a3ffa0ef          	jal	80000c4a <acquire>
  while (b->disk == 1) {
    80006210:	0049a783          	lw	a5,4(s3)
    80006214:	ff2783e3          	beq	a5,s2,800061fa <virtio_disk_rw+0x1b4>
  }

  disk.info[idx[0]].b = 0;
    80006218:	fa042903          	lw	s2,-96(s0)
    8000621c:	00491713          	slli	a4,s2,0x4
    80006220:	02070713          	addi	a4,a4,32
    80006224:	00020797          	auipc	a5,0x20
    80006228:	ae478793          	addi	a5,a5,-1308 # 80025d08 <disk>
    8000622c:	97ba                	add	a5,a5,a4
    8000622e:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80006232:	00020997          	auipc	s3,0x20
    80006236:	ad698993          	addi	s3,s3,-1322 # 80025d08 <disk>
    8000623a:	00491713          	slli	a4,s2,0x4
    8000623e:	0009b783          	ld	a5,0(s3)
    80006242:	97ba                	add	a5,a5,a4
    80006244:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80006248:	854a                	mv	a0,s2
    8000624a:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    8000624e:	bbbff0ef          	jal	80005e08 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80006252:	8885                	andi	s1,s1,1
    80006254:	f0fd                	bnez	s1,8000623a <virtio_disk_rw+0x1f4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80006256:	00020517          	auipc	a0,0x20
    8000625a:	bda50513          	addi	a0,a0,-1062 # 80025e30 <disk+0x128>
    8000625e:	a75fa0ef          	jal	80000cd2 <release>
}
    80006262:	60e6                	ld	ra,88(sp)
    80006264:	6446                	ld	s0,80(sp)
    80006266:	64a6                	ld	s1,72(sp)
    80006268:	6906                	ld	s2,64(sp)
    8000626a:	79e2                	ld	s3,56(sp)
    8000626c:	7a42                	ld	s4,48(sp)
    8000626e:	7aa2                	ld	s5,40(sp)
    80006270:	7b02                	ld	s6,32(sp)
    80006272:	6be2                	ld	s7,24(sp)
    80006274:	6c42                	ld	s8,16(sp)
    80006276:	6125                	addi	sp,sp,96
    80006278:	8082                	ret

000000008000627a <virtio_disk_intr>:

void
virtio_disk_intr()
{
    8000627a:	1101                	addi	sp,sp,-32
    8000627c:	ec06                	sd	ra,24(sp)
    8000627e:	e822                	sd	s0,16(sp)
    80006280:	e426                	sd	s1,8(sp)
    80006282:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006284:	00020497          	auipc	s1,0x20
    80006288:	a8448493          	addi	s1,s1,-1404 # 80025d08 <disk>
    8000628c:	00020517          	auipc	a0,0x20
    80006290:	ba450513          	addi	a0,a0,-1116 # 80025e30 <disk+0x128>
    80006294:	9b7fa0ef          	jal	80000c4a <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006298:	100017b7          	lui	a5,0x10001
    8000629c:	53bc                	lw	a5,96(a5)
    8000629e:	8b8d                	andi	a5,a5,3
    800062a0:	10001737          	lui	a4,0x10001
    800062a4:	d37c                	sw	a5,100(a4)
    800062a6:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    800062aa:	689c                	ld	a5,16(s1)
    800062ac:	0204d703          	lhu	a4,32(s1)
    800062b0:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    800062b4:	04f70863          	beq	a4,a5,80006304 <virtio_disk_intr+0x8a>
    800062b8:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    800062bc:	6898                	ld	a4,16(s1)
    800062be:	0204d783          	lhu	a5,32(s1)
    800062c2:	8b9d                	andi	a5,a5,7
    800062c4:	078e                	slli	a5,a5,0x3
    800062c6:	97ba                	add	a5,a5,a4
    800062c8:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    800062ca:	00479713          	slli	a4,a5,0x4
    800062ce:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    800062d2:	9726                	add	a4,a4,s1
    800062d4:	01074703          	lbu	a4,16(a4)
    800062d8:	e329                	bnez	a4,8000631a <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    800062da:	0792                	slli	a5,a5,0x4
    800062dc:	02078793          	addi	a5,a5,32
    800062e0:	97a6                	add	a5,a5,s1
    800062e2:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    800062e4:	00052223          	sw	zero,4(a0)
    wakeup(b);
    800062e8:	d65fb0ef          	jal	8000204c <wakeup>

    disk.used_idx += 1;
    800062ec:	0204d783          	lhu	a5,32(s1)
    800062f0:	2785                	addiw	a5,a5,1
    800062f2:	17c2                	slli	a5,a5,0x30
    800062f4:	93c1                	srli	a5,a5,0x30
    800062f6:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    800062fa:	6898                	ld	a4,16(s1)
    800062fc:	00275703          	lhu	a4,2(a4)
    80006300:	faf71ce3          	bne	a4,a5,800062b8 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80006304:	00020517          	auipc	a0,0x20
    80006308:	b2c50513          	addi	a0,a0,-1236 # 80025e30 <disk+0x128>
    8000630c:	9c7fa0ef          	jal	80000cd2 <release>
}
    80006310:	60e2                	ld	ra,24(sp)
    80006312:	6442                	ld	s0,16(sp)
    80006314:	64a2                	ld	s1,8(sp)
    80006316:	6105                	addi	sp,sp,32
    80006318:	8082                	ret
      panic("virtio_disk_intr status");
    8000631a:	00002517          	auipc	a0,0x2
    8000631e:	40650513          	addi	a0,a0,1030 # 80008720 <etext+0x720>
    80006322:	d34fa0ef          	jal	80000856 <panic>

0000000080006326 <shminit>:
  struct shm_segment segments[NSHM];
} shmtab;

void
shminit(void)
{
    80006326:	1141                	addi	sp,sp,-16
    80006328:	e406                	sd	ra,8(sp)
    8000632a:	e022                	sd	s0,0(sp)
    8000632c:	0800                	addi	s0,sp,16
  initlock(&shmtab.lock, "shmtab");
    8000632e:	00002597          	auipc	a1,0x2
    80006332:	40a58593          	addi	a1,a1,1034 # 80008738 <etext+0x738>
    80006336:	00020517          	auipc	a0,0x20
    8000633a:	b1250513          	addi	a0,a0,-1262 # 80025e48 <shmtab>
    8000633e:	88dfa0ef          	jal	80000bca <initlock>
  for (int i = 0; i < NSHM; i++) {
    80006342:	00020797          	auipc	a5,0x20
    80006346:	b1e78793          	addi	a5,a5,-1250 # 80025e60 <shmtab+0x18>
    8000634a:	4701                	li	a4,0
    8000634c:	46c1                	li	a3,16
    shmtab.segments[i].valid = 0;
    8000634e:	0007a023          	sw	zero,0(a5)
    shmtab.segments[i].key = 0;
    80006352:	0007a223          	sw	zero,4(a5)
    shmtab.segments[i].shmid = i;
    80006356:	c798                	sw	a4,8(a5)
    shmtab.segments[i].size = 0;
    80006358:	0007b823          	sd	zero,16(a5)
    shmtab.segments[i].frame = 0;
    8000635c:	0007bc23          	sd	zero,24(a5)
    shmtab.segments[i].refcount = 0;
    80006360:	0207a023          	sw	zero,32(a5)
  for (int i = 0; i < NSHM; i++) {
    80006364:	2705                	addiw	a4,a4,1
    80006366:	02878793          	addi	a5,a5,40
    8000636a:	fed712e3          	bne	a4,a3,8000634e <shminit+0x28>
  }
}
    8000636e:	60a2                	ld	ra,8(sp)
    80006370:	6402                	ld	s0,0(sp)
    80006372:	0141                	addi	sp,sp,16
    80006374:	8082                	ret

0000000080006376 <kshmget>:

int
kshmget(int key, int size)
{
    80006376:	7179                	addi	sp,sp,-48
    80006378:	f406                	sd	ra,40(sp)
    8000637a:	f022                	sd	s0,32(sp)
    8000637c:	ec26                	sd	s1,24(sp)
    8000637e:	1800                	addi	s0,sp,48
  if (key <= 0 || size <= 0 || size > SHM_MAX_SIZE)
    80006380:	fff5871b          	addiw	a4,a1,-1
    80006384:	6785                	lui	a5,0x1
    80006386:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80006388:	10e7ea63          	bltu	a5,a4,8000649c <kshmget+0x126>
    8000638c:	e84a                	sd	s2,16(sp)
    8000638e:	892a                	mv	s2,a0
    80006390:	84ae                	mv	s1,a1
    80006392:	10a05463          	blez	a0,8000649a <kshmget+0x124>
    return -1;

  acquire(&shmtab.lock);
    80006396:	00020517          	auipc	a0,0x20
    8000639a:	ab250513          	addi	a0,a0,-1358 # 80025e48 <shmtab>
    8000639e:	8adfa0ef          	jal	80000c4a <acquire>

  // Check if segment with key already exists
  for (int i = 0; i < NSHM; i++) {
    800063a2:	00020617          	auipc	a2,0x20
    800063a6:	abe60613          	addi	a2,a2,-1346 # 80025e60 <shmtab+0x18>
  acquire(&shmtab.lock);
    800063aa:	87b2                	mv	a5,a2
  for (int i = 0; i < NSHM; i++) {
    800063ac:	4701                	li	a4,0
    800063ae:	4841                	li	a6,16
    800063b0:	a839                	j	800063ce <kshmget+0x58>
      if (size <= shmtab.segments[i].size) {
        int id = shmtab.segments[i].shmid;
        release(&shmtab.lock);
        return id;
      } else {
        release(&shmtab.lock);
    800063b2:	00020517          	auipc	a0,0x20
    800063b6:	a9650513          	addi	a0,a0,-1386 # 80025e48 <shmtab>
    800063ba:	919fa0ef          	jal	80000cd2 <release>
        return -1; // Requested size exceeds existing segment size
    800063be:	54fd                	li	s1,-1
    800063c0:	6942                	ld	s2,16(sp)
    800063c2:	a865                	j	8000647a <kshmget+0x104>
  for (int i = 0; i < NSHM; i++) {
    800063c4:	2705                	addiw	a4,a4,1
    800063c6:	02878793          	addi	a5,a5,40
    800063ca:	03070e63          	beq	a4,a6,80006406 <kshmget+0x90>
    if (shmtab.segments[i].valid && shmtab.segments[i].key == key) {
    800063ce:	4394                	lw	a3,0(a5)
    800063d0:	daf5                	beqz	a3,800063c4 <kshmget+0x4e>
    800063d2:	43d4                	lw	a3,4(a5)
    800063d4:	ff2698e3          	bne	a3,s2,800063c4 <kshmget+0x4e>
      if (size <= shmtab.segments[i].size) {
    800063d8:	00271793          	slli	a5,a4,0x2
    800063dc:	97ba                	add	a5,a5,a4
    800063de:	078e                	slli	a5,a5,0x3
    800063e0:	00020697          	auipc	a3,0x20
    800063e4:	a6868693          	addi	a3,a3,-1432 # 80025e48 <shmtab>
    800063e8:	97b6                	add	a5,a5,a3
    800063ea:	779c                	ld	a5,40(a5)
    800063ec:	fc97e3e3          	bltu	a5,s1,800063b2 <kshmget+0x3c>
        int id = shmtab.segments[i].shmid;
    800063f0:	00271793          	slli	a5,a4,0x2
    800063f4:	97ba                	add	a5,a5,a4
    800063f6:	078e                	slli	a5,a5,0x3
    800063f8:	97b6                	add	a5,a5,a3
    800063fa:	5384                	lw	s1,32(a5)
        release(&shmtab.lock);
    800063fc:	8536                	mv	a0,a3
    800063fe:	8d5fa0ef          	jal	80000cd2 <release>
        return id;
    80006402:	6942                	ld	s2,16(sp)
    80006404:	a89d                	j	8000647a <kshmget+0x104>
    }
  }

  // Find a free slot
  int free_idx = -1;
  for (int i = 0; i < NSHM; i++) {
    80006406:	4481                	li	s1,0
    80006408:	4741                	li	a4,16
    if (!shmtab.segments[i].valid) {
    8000640a:	421c                	lw	a5,0(a2)
    8000640c:	cf99                	beqz	a5,8000642a <kshmget+0xb4>
  for (int i = 0; i < NSHM; i++) {
    8000640e:	2485                	addiw	s1,s1,1
    80006410:	02860613          	addi	a2,a2,40
    80006414:	fee49be3          	bne	s1,a4,8000640a <kshmget+0x94>
      break;
    }
  }

  if (free_idx == -1) {
    release(&shmtab.lock);
    80006418:	00020517          	auipc	a0,0x20
    8000641c:	a3050513          	addi	a0,a0,-1488 # 80025e48 <shmtab>
    80006420:	8b3fa0ef          	jal	80000cd2 <release>
    return -1; // Shared memory table full
    80006424:	54fd                	li	s1,-1
    80006426:	6942                	ld	s2,16(sp)
    80006428:	a889                	j	8000647a <kshmget+0x104>
  if (free_idx == -1) {
    8000642a:	57fd                	li	a5,-1
    8000642c:	fef486e3          	beq	s1,a5,80006418 <kshmget+0xa2>
    80006430:	e44e                	sd	s3,8(sp)
  }

  // Allocate a physical page frame
  void *frame = kalloc();
    80006432:	f3efa0ef          	jal	80000b70 <kalloc>
    80006436:	89aa                	mv	s3,a0
  if (frame == 0) {
    80006438:	c539                	beqz	a0,80006486 <kshmget+0x110>
    release(&shmtab.lock);
    return -1; // Out of physical memory
  }

  memset(frame, 0, PGSIZE);
    8000643a:	6605                	lui	a2,0x1
    8000643c:	4581                	li	a1,0
    8000643e:	8cdfa0ef          	jal	80000d0a <memset>

  shmtab.segments[free_idx].valid = 1;
    80006442:	00249713          	slli	a4,s1,0x2
    80006446:	9726                	add	a4,a4,s1
    80006448:	070e                	slli	a4,a4,0x3
    8000644a:	00020797          	auipc	a5,0x20
    8000644e:	9fe78793          	addi	a5,a5,-1538 # 80025e48 <shmtab>
    80006452:	97ba                	add	a5,a5,a4
    80006454:	4705                	li	a4,1
    80006456:	cf98                	sw	a4,24(a5)
  shmtab.segments[free_idx].key = key;
    80006458:	0127ae23          	sw	s2,28(a5)
  shmtab.segments[free_idx].shmid = free_idx;
    8000645c:	d384                	sw	s1,32(a5)
  shmtab.segments[free_idx].size = PGSIZE;
    8000645e:	6705                	lui	a4,0x1
    80006460:	f798                	sd	a4,40(a5)
  shmtab.segments[free_idx].frame = frame;
    80006462:	0337b823          	sd	s3,48(a5)
  shmtab.segments[free_idx].refcount = 0;
    80006466:	0207ac23          	sw	zero,56(a5)

  release(&shmtab.lock);
    8000646a:	00020517          	auipc	a0,0x20
    8000646e:	9de50513          	addi	a0,a0,-1570 # 80025e48 <shmtab>
    80006472:	861fa0ef          	jal	80000cd2 <release>
  return free_idx;
    80006476:	6942                	ld	s2,16(sp)
    80006478:	69a2                	ld	s3,8(sp)
}
    8000647a:	8526                	mv	a0,s1
    8000647c:	70a2                	ld	ra,40(sp)
    8000647e:	7402                	ld	s0,32(sp)
    80006480:	64e2                	ld	s1,24(sp)
    80006482:	6145                	addi	sp,sp,48
    80006484:	8082                	ret
    release(&shmtab.lock);
    80006486:	00020517          	auipc	a0,0x20
    8000648a:	9c250513          	addi	a0,a0,-1598 # 80025e48 <shmtab>
    8000648e:	845fa0ef          	jal	80000cd2 <release>
    return -1; // Out of physical memory
    80006492:	54fd                	li	s1,-1
    80006494:	6942                	ld	s2,16(sp)
    80006496:	69a2                	ld	s3,8(sp)
    80006498:	b7cd                	j	8000647a <kshmget+0x104>
    8000649a:	6942                	ld	s2,16(sp)
    return -1;
    8000649c:	54fd                	li	s1,-1
    8000649e:	bff1                	j	8000647a <kshmget+0x104>

00000000800064a0 <kshmat>:

uint64
kshmat(int shmid)
{
    800064a0:	7179                	addi	sp,sp,-48
    800064a2:	f406                	sd	ra,40(sp)
    800064a4:	f022                	sd	s0,32(sp)
    800064a6:	e44e                	sd	s3,8(sp)
    800064a8:	1800                	addi	s0,sp,48
  if (shmid < 0 || shmid >= NSHM)
    800064aa:	47bd                	li	a5,15
    return (uint64)-1;
    800064ac:	59fd                	li	s3,-1
  if (shmid < 0 || shmid >= NSHM)
    800064ae:	04a7eb63          	bltu	a5,a0,80006504 <kshmat+0x64>
    800064b2:	ec26                	sd	s1,24(sp)
    800064b4:	e052                	sd	s4,0(sp)
    800064b6:	84aa                	mv	s1,a0

  struct proc *p = myproc();
    800064b8:	cb2fb0ef          	jal	8000196a <myproc>
    800064bc:	8a2a                	mv	s4,a0
  if (p == 0)
    800064be:	10050663          	beqz	a0,800065ca <kshmat+0x12a>
    800064c2:	16850793          	addi	a5,a0,360
    800064c6:	1a850693          	addi	a3,a0,424
    800064ca:	a021                	j	800064d2 <kshmat+0x32>
    return (uint64)-1;

  // Check if already attached in this process
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800064cc:	07c1                	addi	a5,a5,16
    800064ce:	00d78c63          	beq	a5,a3,800064e6 <kshmat+0x46>
    if (p->shm[i].shmid == shmid && p->shm[i].va != 0) {
    800064d2:	4398                	lw	a4,0(a5)
    800064d4:	fe971ce3          	bne	a4,s1,800064cc <kshmat+0x2c>
    800064d8:	0087b983          	ld	s3,8(a5)
    800064dc:	fe0988e3          	beqz	s3,800064cc <kshmat+0x2c>
    800064e0:	64e2                	ld	s1,24(sp)
    800064e2:	6a02                	ld	s4,0(sp)
    800064e4:	a005                	j	80006504 <kshmat+0x64>
    800064e6:	e84a                	sd	s2,16(sp)
    800064e8:	170a0793          	addi	a5,s4,368
    }
  }

  // Find a free slot in process attachments
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800064ec:	4901                	li	s2,0
    800064ee:	4691                	li	a3,4
    if (p->shm[i].va == 0) {
    800064f0:	6398                	ld	a4,0(a5)
    800064f2:	cf19                	beqz	a4,80006510 <kshmat+0x70>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800064f4:	2905                	addiw	s2,s2,1
    800064f6:	07c1                	addi	a5,a5,16
    800064f8:	fed91ce3          	bne	s2,a3,800064f0 <kshmat+0x50>
      break;
    }
  }

  if (proc_slot == -1)
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    800064fc:	59fd                	li	s3,-1
    800064fe:	64e2                	ld	s1,24(sp)
    80006500:	6942                	ld	s2,16(sp)
    80006502:	6a02                	ld	s4,0(sp)

  release(&shmtab.lock);

  sfence_vma();
  return va;
}
    80006504:	854e                	mv	a0,s3
    80006506:	70a2                	ld	ra,40(sp)
    80006508:	7402                	ld	s0,32(sp)
    8000650a:	69a2                	ld	s3,8(sp)
    8000650c:	6145                	addi	sp,sp,48
    8000650e:	8082                	ret
  if (proc_slot == -1)
    80006510:	57fd                	li	a5,-1
    80006512:	0cf90063          	beq	s2,a5,800065d2 <kshmat+0x132>
  acquire(&shmtab.lock);
    80006516:	00020517          	auipc	a0,0x20
    8000651a:	93250513          	addi	a0,a0,-1742 # 80025e48 <shmtab>
    8000651e:	f2cfa0ef          	jal	80000c4a <acquire>
  if (!shmtab.segments[shmid].valid || shmtab.segments[shmid].frame == 0) {
    80006522:	00249793          	slli	a5,s1,0x2
    80006526:	97a6                	add	a5,a5,s1
    80006528:	078e                	slli	a5,a5,0x3
    8000652a:	00020717          	auipc	a4,0x20
    8000652e:	91e70713          	addi	a4,a4,-1762 # 80025e48 <shmtab>
    80006532:	97ba                	add	a5,a5,a4
    80006534:	4f9c                	lw	a5,24(a5)
    80006536:	c7a5                	beqz	a5,8000659e <kshmat+0xfe>
    80006538:	00249793          	slli	a5,s1,0x2
    8000653c:	97a6                	add	a5,a5,s1
    8000653e:	078e                	slli	a5,a5,0x3
    80006540:	97ba                	add	a5,a5,a4
    80006542:	7b94                	ld	a3,48(a5)
    80006544:	cea9                	beqz	a3,8000659e <kshmat+0xfe>
  uint64 va = SHM_BASE + (uint64)proc_slot * PGSIZE;
    80006546:	040009b7          	lui	s3,0x4000
    8000654a:	39e1                	addiw	s3,s3,-8 # 3fffff8 <_entry-0x7c000008>
    8000654c:	013909bb          	addw	s3,s2,s3
    80006550:	09b2                	slli	s3,s3,0xc
  if (mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame,
    80006552:	4759                	li	a4,22
    80006554:	6605                	lui	a2,0x1
    80006556:	85ce                	mv	a1,s3
    80006558:	050a3503          	ld	a0,80(s4)
    8000655c:	b21fa0ef          	jal	8000107c <mappages>
    80006560:	e931                	bnez	a0,800065b4 <kshmat+0x114>
  seg->refcount++;
    80006562:	00249793          	slli	a5,s1,0x2
    80006566:	97a6                	add	a5,a5,s1
    80006568:	078e                	slli	a5,a5,0x3
    8000656a:	00020717          	auipc	a4,0x20
    8000656e:	8de70713          	addi	a4,a4,-1826 # 80025e48 <shmtab>
    80006572:	97ba                	add	a5,a5,a4
    80006574:	5f98                	lw	a4,56(a5)
    80006576:	2705                	addiw	a4,a4,1
    80006578:	df98                	sw	a4,56(a5)
  p->shm[proc_slot].shmid = shmid;
    8000657a:	0912                	slli	s2,s2,0x4
    8000657c:	9a4a                	add	s4,s4,s2
    8000657e:	169a2423          	sw	s1,360(s4)
  p->shm[proc_slot].va = va;
    80006582:	173a3823          	sd	s3,368(s4)
  release(&shmtab.lock);
    80006586:	00020517          	auipc	a0,0x20
    8000658a:	8c250513          	addi	a0,a0,-1854 # 80025e48 <shmtab>
    8000658e:	f44fa0ef          	jal	80000cd2 <release>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80006592:	12000073          	sfence.vma
  return va;
    80006596:	64e2                	ld	s1,24(sp)
    80006598:	6942                	ld	s2,16(sp)
    8000659a:	6a02                	ld	s4,0(sp)
    8000659c:	b7a5                	j	80006504 <kshmat+0x64>
    release(&shmtab.lock);
    8000659e:	00020517          	auipc	a0,0x20
    800065a2:	8aa50513          	addi	a0,a0,-1878 # 80025e48 <shmtab>
    800065a6:	f2cfa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    800065aa:	59fd                	li	s3,-1
    800065ac:	64e2                	ld	s1,24(sp)
    800065ae:	6942                	ld	s2,16(sp)
    800065b0:	6a02                	ld	s4,0(sp)
    800065b2:	bf89                	j	80006504 <kshmat+0x64>
    release(&shmtab.lock);
    800065b4:	00020517          	auipc	a0,0x20
    800065b8:	89450513          	addi	a0,a0,-1900 # 80025e48 <shmtab>
    800065bc:	f16fa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    800065c0:	59fd                	li	s3,-1
    800065c2:	64e2                	ld	s1,24(sp)
    800065c4:	6942                	ld	s2,16(sp)
    800065c6:	6a02                	ld	s4,0(sp)
    800065c8:	bf35                	j	80006504 <kshmat+0x64>
    return (uint64)-1;
    800065ca:	59fd                	li	s3,-1
    800065cc:	64e2                	ld	s1,24(sp)
    800065ce:	6a02                	ld	s4,0(sp)
    800065d0:	bf15                	j	80006504 <kshmat+0x64>
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    800065d2:	59fd                	li	s3,-1
    800065d4:	64e2                	ld	s1,24(sp)
    800065d6:	6942                	ld	s2,16(sp)
    800065d8:	6a02                	ld	s4,0(sp)
    800065da:	b72d                	j	80006504 <kshmat+0x64>

00000000800065dc <kshmdt>:

int
kshmdt(uint64 va)
{
  if ((va % PGSIZE) != 0)
    800065dc:	03451793          	slli	a5,a0,0x34
    800065e0:	0e079f63          	bnez	a5,800066de <kshmdt+0x102>
{
    800065e4:	7179                	addi	sp,sp,-48
    800065e6:	f406                	sd	ra,40(sp)
    800065e8:	f022                	sd	s0,32(sp)
    800065ea:	e84a                	sd	s2,16(sp)
    800065ec:	1800                	addi	s0,sp,48
    800065ee:	892a                	mv	s2,a0
    return -1; // Must be page aligned

  if (va < SHM_BASE || va >= SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)
    800065f0:	ff8007b7          	lui	a5,0xff800
    800065f4:	0785                	addi	a5,a5,1 # ffffffffff800001 <end+0xffffffff7f7d8ee9>
    800065f6:	07be                	slli	a5,a5,0xf
    800065f8:	97aa                	add	a5,a5,a0
    800065fa:	6711                	lui	a4,0x4
    800065fc:	0ee7f363          	bgeu	a5,a4,800066e2 <kshmdt+0x106>
    return -1; // Out of shared memory address range

  struct proc *p = myproc();
    80006600:	b6afb0ef          	jal	8000196a <myproc>
    80006604:	872a                	mv	a4,a0
  if (p == 0)
    80006606:	c165                	beqz	a0,800066e6 <kshmdt+0x10a>
    80006608:	17050793          	addi	a5,a0,368
    return -1;

  // Find the attachment in process table
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000660c:	4501                	li	a0,0
    8000660e:	4611                	li	a2,4
    if (p->shm[i].va == va) {
    80006610:	6394                	ld	a3,0(a5)
    80006612:	01268863          	beq	a3,s2,80006622 <kshmdt+0x46>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006616:	2505                	addiw	a0,a0,1
    80006618:	07c1                	addi	a5,a5,16
    8000661a:	fec51be3          	bne	a0,a2,80006610 <kshmdt+0x34>
      break;
    }
  }

  if (proc_slot == -1)
    return -1; // Virtual address not attached
    8000661e:	557d                	li	a0,-1
    80006620:	a8bd                	j	8000669e <kshmdt+0xc2>
  if (proc_slot == -1)
    80006622:	57fd                	li	a5,-1
    80006624:	06f50d63          	beq	a0,a5,8000669e <kshmdt+0xc2>
    80006628:	ec26                	sd	s1,24(sp)
    8000662a:	e44e                	sd	s3,8(sp)

  int shmid = p->shm[proc_slot].shmid;
    8000662c:	00451493          	slli	s1,a0,0x4
    80006630:	94ba                	add	s1,s1,a4
    80006632:	1684a983          	lw	s3,360(s1)
  if (shmid < 0 || shmid >= NSHM)
    80006636:	47bd                	li	a5,15
    80006638:	0b37e963          	bltu	a5,s3,800066ea <kshmdt+0x10e>
    return -1;

  // Unmap the page from the process page table
  // Pass do_free = 0 so uvmunmap does NOT call kfree on the shared physical frame
  uvmunmap(p->pagetable, va, 1, 0);
    8000663c:	4681                	li	a3,0
    8000663e:	4605                	li	a2,1
    80006640:	85ca                	mv	a1,s2
    80006642:	6b28                	ld	a0,80(a4)
    80006644:	c07fa0ef          	jal	8000124a <uvmunmap>
    80006648:	12000073          	sfence.vma
  sfence_vma();

  p->shm[proc_slot].shmid = -1;
    8000664c:	57fd                	li	a5,-1
    8000664e:	16f4a423          	sw	a5,360(s1)
  p->shm[proc_slot].va = 0;
    80006652:	1604b823          	sd	zero,368(s1)

  acquire(&shmtab.lock);
    80006656:	0001f517          	auipc	a0,0x1f
    8000665a:	7f250513          	addi	a0,a0,2034 # 80025e48 <shmtab>
    8000665e:	decfa0ef          	jal	80000c4a <acquire>

  struct shm_segment *seg = &shmtab.segments[shmid];
  if (seg->valid) {
    80006662:	00299793          	slli	a5,s3,0x2
    80006666:	97ce                	add	a5,a5,s3
    80006668:	078e                	slli	a5,a5,0x3
    8000666a:	0001f717          	auipc	a4,0x1f
    8000666e:	7de70713          	addi	a4,a4,2014 # 80025e48 <shmtab>
    80006672:	97ba                	add	a5,a5,a4
    80006674:	4f9c                	lw	a5,24(a5)
    80006676:	cb99                	beqz	a5,8000668c <kshmdt+0xb0>
    seg->refcount--;
    80006678:	00299793          	slli	a5,s3,0x2
    8000667c:	97ce                	add	a5,a5,s3
    8000667e:	078e                	slli	a5,a5,0x3
    80006680:	973e                	add	a4,a4,a5
    80006682:	5f1c                	lw	a5,56(a4)
    80006684:	37fd                	addiw	a5,a5,-1
    80006686:	df1c                	sw	a5,56(a4)
    if (seg->refcount <= 0) {
    80006688:	02f05063          	blez	a5,800066a8 <kshmdt+0xcc>
      if (frame)
        kfree(frame);
    }
  }

  release(&shmtab.lock);
    8000668c:	0001f517          	auipc	a0,0x1f
    80006690:	7bc50513          	addi	a0,a0,1980 # 80025e48 <shmtab>
    80006694:	e3efa0ef          	jal	80000cd2 <release>
  return 0;
    80006698:	4501                	li	a0,0
    8000669a:	64e2                	ld	s1,24(sp)
    8000669c:	69a2                	ld	s3,8(sp)
}
    8000669e:	70a2                	ld	ra,40(sp)
    800066a0:	7402                	ld	s0,32(sp)
    800066a2:	6942                	ld	s2,16(sp)
    800066a4:	6145                	addi	sp,sp,48
    800066a6:	8082                	ret
      void *frame = seg->frame;
    800066a8:	0001f697          	auipc	a3,0x1f
    800066ac:	7a068693          	addi	a3,a3,1952 # 80025e48 <shmtab>
    800066b0:	00299713          	slli	a4,s3,0x2
    800066b4:	013707b3          	add	a5,a4,s3
    800066b8:	078e                	slli	a5,a5,0x3
    800066ba:	97b6                	add	a5,a5,a3
    800066bc:	7b88                	ld	a0,48(a5)
      seg->valid = 0;
    800066be:	0007ac23          	sw	zero,24(a5)
      seg->key = 0;
    800066c2:	0007ae23          	sw	zero,28(a5)
      seg->shmid = shmid;
    800066c6:	0337a023          	sw	s3,32(a5)
      seg->size = 0;
    800066ca:	0207b423          	sd	zero,40(a5)
      seg->frame = 0;
    800066ce:	0207b823          	sd	zero,48(a5)
      seg->refcount = 0;
    800066d2:	0207ac23          	sw	zero,56(a5)
      if (frame)
    800066d6:	d95d                	beqz	a0,8000668c <kshmdt+0xb0>
        kfree(frame);
    800066d8:	bb0fa0ef          	jal	80000a88 <kfree>
    800066dc:	bf45                	j	8000668c <kshmdt+0xb0>
    return -1; // Must be page aligned
    800066de:	557d                	li	a0,-1
}
    800066e0:	8082                	ret
    return -1; // Out of shared memory address range
    800066e2:	557d                	li	a0,-1
    800066e4:	bf6d                	j	8000669e <kshmdt+0xc2>
    return -1;
    800066e6:	557d                	li	a0,-1
    800066e8:	bf5d                	j	8000669e <kshmdt+0xc2>
    return -1;
    800066ea:	557d                	li	a0,-1
    800066ec:	64e2                	ld	s1,24(sp)
    800066ee:	69a2                	ld	s3,8(sp)
    800066f0:	b77d                	j	8000669e <kshmdt+0xc2>

00000000800066f2 <kshm_exit>:

void
kshm_exit(struct proc *p)
{
  if (p == 0)
    800066f2:	c175                	beqz	a0,800067d6 <kshm_exit+0xe4>
{
    800066f4:	715d                	addi	sp,sp,-80
    800066f6:	e486                	sd	ra,72(sp)
    800066f8:	e0a2                	sd	s0,64(sp)
    800066fa:	fc26                	sd	s1,56(sp)
    800066fc:	f84a                	sd	s2,48(sp)
    800066fe:	f44e                	sd	s3,40(sp)
    80006700:	f052                	sd	s4,32(sp)
    80006702:	ec56                	sd	s5,24(sp)
    80006704:	e85a                	sd	s6,16(sp)
    80006706:	e45e                	sd	s7,8(sp)
    80006708:	0880                	addi	s0,sp,80
    8000670a:	892a                	mv	s2,a0
    8000670c:	16850493          	addi	s1,a0,360
    80006710:	1a850a93          	addi	s5,a0,424
      if (p->pagetable) {
        uvmunmap(p->pagetable, va, 1, 0);
        sfence_vma();
      }

      p->shm[i].shmid = -1;
    80006714:	5bfd                	li	s7,-1
      p->shm[i].va = 0;

      if (shmid >= 0 && shmid < NSHM) {
    80006716:	4b3d                	li	s6,15
    80006718:	a811                	j	8000672c <kshm_exit+0x3a>
      p->shm[i].shmid = -1;
    8000671a:	0179a023          	sw	s7,0(s3)
      p->shm[i].va = 0;
    8000671e:	0009b423          	sd	zero,8(s3)
      if (shmid >= 0 && shmid < NSHM) {
    80006722:	034b7463          	bgeu	s6,s4,8000674a <kshm_exit+0x58>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006726:	04c1                	addi	s1,s1,16
    80006728:	09548c63          	beq	s1,s5,800067c0 <kshm_exit+0xce>
    if (p->shm[i].va != 0) {
    8000672c:	89a6                	mv	s3,s1
    8000672e:	648c                	ld	a1,8(s1)
    80006730:	d9fd                	beqz	a1,80006726 <kshm_exit+0x34>
      int shmid = p->shm[i].shmid;
    80006732:	0004aa03          	lw	s4,0(s1)
      if (p->pagetable) {
    80006736:	05093503          	ld	a0,80(s2)
    8000673a:	d165                	beqz	a0,8000671a <kshm_exit+0x28>
        uvmunmap(p->pagetable, va, 1, 0);
    8000673c:	4681                	li	a3,0
    8000673e:	4605                	li	a2,1
    80006740:	b0bfa0ef          	jal	8000124a <uvmunmap>
    80006744:	12000073          	sfence.vma
}
    80006748:	bfc9                	j	8000671a <kshm_exit+0x28>
        acquire(&shmtab.lock);
    8000674a:	0001f517          	auipc	a0,0x1f
    8000674e:	6fe50513          	addi	a0,a0,1790 # 80025e48 <shmtab>
    80006752:	cf8fa0ef          	jal	80000c4a <acquire>
        struct shm_segment *seg = &shmtab.segments[shmid];
        if (seg->valid) {
    80006756:	002a1793          	slli	a5,s4,0x2
    8000675a:	97d2                	add	a5,a5,s4
    8000675c:	078e                	slli	a5,a5,0x3
    8000675e:	0001f717          	auipc	a4,0x1f
    80006762:	6ea70713          	addi	a4,a4,1770 # 80025e48 <shmtab>
    80006766:	97ba                	add	a5,a5,a4
    80006768:	4f9c                	lw	a5,24(a5)
    8000676a:	cb99                	beqz	a5,80006780 <kshm_exit+0x8e>
          seg->refcount--;
    8000676c:	002a1793          	slli	a5,s4,0x2
    80006770:	97d2                	add	a5,a5,s4
    80006772:	078e                	slli	a5,a5,0x3
    80006774:	973e                	add	a4,a4,a5
    80006776:	5f1c                	lw	a5,56(a4)
    80006778:	37fd                	addiw	a5,a5,-1
    8000677a:	df1c                	sw	a5,56(a4)
          if (seg->refcount <= 0) {
    8000677c:	00f05963          	blez	a5,8000678e <kshm_exit+0x9c>
            seg->refcount = 0;
            if (frame)
              kfree(frame);
          }
        }
        release(&shmtab.lock);
    80006780:	0001f517          	auipc	a0,0x1f
    80006784:	6c850513          	addi	a0,a0,1736 # 80025e48 <shmtab>
    80006788:	d4afa0ef          	jal	80000cd2 <release>
    8000678c:	bf69                	j	80006726 <kshm_exit+0x34>
            void *frame = seg->frame;
    8000678e:	0001f697          	auipc	a3,0x1f
    80006792:	6ba68693          	addi	a3,a3,1722 # 80025e48 <shmtab>
    80006796:	002a1713          	slli	a4,s4,0x2
    8000679a:	014707b3          	add	a5,a4,s4
    8000679e:	078e                	slli	a5,a5,0x3
    800067a0:	97b6                	add	a5,a5,a3
    800067a2:	7b88                	ld	a0,48(a5)
            seg->valid = 0;
    800067a4:	0007ac23          	sw	zero,24(a5)
            seg->key = 0;
    800067a8:	0007ae23          	sw	zero,28(a5)
            seg->size = 0;
    800067ac:	0207b423          	sd	zero,40(a5)
            seg->frame = 0;
    800067b0:	0207b823          	sd	zero,48(a5)
            seg->refcount = 0;
    800067b4:	0207ac23          	sw	zero,56(a5)
            if (frame)
    800067b8:	d561                	beqz	a0,80006780 <kshm_exit+0x8e>
              kfree(frame);
    800067ba:	acefa0ef          	jal	80000a88 <kfree>
    800067be:	b7c9                	j	80006780 <kshm_exit+0x8e>
      }
    }
  }
}
    800067c0:	60a6                	ld	ra,72(sp)
    800067c2:	6406                	ld	s0,64(sp)
    800067c4:	74e2                	ld	s1,56(sp)
    800067c6:	7942                	ld	s2,48(sp)
    800067c8:	79a2                	ld	s3,40(sp)
    800067ca:	7a02                	ld	s4,32(sp)
    800067cc:	6ae2                	ld	s5,24(sp)
    800067ce:	6b42                	ld	s6,16(sp)
    800067d0:	6ba2                	ld	s7,8(sp)
    800067d2:	6161                	addi	sp,sp,80
    800067d4:	8082                	ret
    800067d6:	8082                	ret

00000000800067d8 <klog_init>:

extern volatile int panicking;

void
klog_init(void)
{
    800067d8:	1141                	addi	sp,sp,-16
    800067da:	e406                	sd	ra,8(sp)
    800067dc:	e022                	sd	s0,0(sp)
    800067de:	0800                	addi	s0,sp,16
  initlock(&klog_buf.lock, "klog");
    800067e0:	00002597          	auipc	a1,0x2
    800067e4:	f6058593          	addi	a1,a1,-160 # 80008740 <etext+0x740>
    800067e8:	00020517          	auipc	a0,0x20
    800067ec:	11050513          	addi	a0,a0,272 # 800268f8 <klog_buf>
    800067f0:	bdafa0ef          	jal	80000bca <initlock>
  initlock(&klog_copy_lock, "klog_copy");
    800067f4:	00002597          	auipc	a1,0x2
    800067f8:	f5458593          	addi	a1,a1,-172 # 80008748 <etext+0x748>
    800067fc:	00020517          	auipc	a0,0x20
    80006800:	8e450513          	addi	a0,a0,-1820 # 800260e0 <klog_copy_lock>
    80006804:	bc6fa0ef          	jal	80000bca <initlock>
  klog_buf.head = 0;
    80006808:	00021797          	auipc	a5,0x21
    8000680c:	9007a423          	sw	zero,-1784(a5) # 80027110 <klog_buf+0x818>
  for (int i = 0; i < KLOG_SIZE; i++)
    80006810:	00020797          	auipc	a5,0x20
    80006814:	10078793          	addi	a5,a5,256 # 80026910 <klog_buf+0x18>
    80006818:	00021717          	auipc	a4,0x21
    8000681c:	8f870713          	addi	a4,a4,-1800 # 80027110 <klog_buf+0x818>
    klog_buf.buf[i] = 0;
    80006820:	00078023          	sb	zero,0(a5)
  for (int i = 0; i < KLOG_SIZE; i++)
    80006824:	0785                	addi	a5,a5,1
    80006826:	fee79de3          	bne	a5,a4,80006820 <klog_init+0x48>
}
    8000682a:	60a2                	ld	ra,8(sp)
    8000682c:	6402                	ld	s0,0(sp)
    8000682e:	0141                	addi	sp,sp,16
    80006830:	8082                	ret

0000000080006832 <klog_putc>:

void
klog_putc(char c)
{
    80006832:	1101                	addi	sp,sp,-32
    80006834:	ec06                	sd	ra,24(sp)
    80006836:	e822                	sd	s0,16(sp)
    80006838:	e426                	sd	s1,8(sp)
    8000683a:	1000                	addi	s0,sp,32
    8000683c:	84aa                	mv	s1,a0
  int need_lock = (panicking == 0);
    8000683e:	00005797          	auipc	a5,0x5
    80006842:	0d67a783          	lw	a5,214(a5) # 8000b914 <panicking>

  if (need_lock)
    80006846:	cb85                	beqz	a5,80006876 <klog_putc+0x44>
    acquire(&klog_buf.lock);

  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006848:	00021697          	auipc	a3,0x21
    8000684c:	0b068693          	addi	a3,a3,176 # 800278f8 <end+0x7e0>
    80006850:	8186a783          	lw	a5,-2024(a3)
    80006854:	7ff7f613          	andi	a2,a5,2047
    80006858:	00020717          	auipc	a4,0x20
    8000685c:	0a070713          	addi	a4,a4,160 # 800268f8 <klog_buf>
    80006860:	9732                	add	a4,a4,a2
    80006862:	00a70c23          	sb	a0,24(a4)
  klog_buf.head++;
    80006866:	2785                	addiw	a5,a5,1
    80006868:	80f6ac23          	sw	a5,-2024(a3)

  if (need_lock)
    release(&klog_buf.lock);
}
    8000686c:	60e2                	ld	ra,24(sp)
    8000686e:	6442                	ld	s0,16(sp)
    80006870:	64a2                	ld	s1,8(sp)
    80006872:	6105                	addi	sp,sp,32
    80006874:	8082                	ret
    acquire(&klog_buf.lock);
    80006876:	00020517          	auipc	a0,0x20
    8000687a:	08250513          	addi	a0,a0,130 # 800268f8 <klog_buf>
    8000687e:	bccfa0ef          	jal	80000c4a <acquire>
  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006882:	00021697          	auipc	a3,0x21
    80006886:	07668693          	addi	a3,a3,118 # 800278f8 <end+0x7e0>
    8000688a:	8186a783          	lw	a5,-2024(a3)
    8000688e:	7ff7f613          	andi	a2,a5,2047
    80006892:	00020717          	auipc	a4,0x20
    80006896:	06670713          	addi	a4,a4,102 # 800268f8 <klog_buf>
    8000689a:	9732                	add	a4,a4,a2
    8000689c:	00970c23          	sb	s1,24(a4)
  klog_buf.head++;
    800068a0:	2785                	addiw	a5,a5,1
    800068a2:	80f6ac23          	sw	a5,-2024(a3)
    release(&klog_buf.lock);
    800068a6:	00020517          	auipc	a0,0x20
    800068aa:	05250513          	addi	a0,a0,82 # 800268f8 <klog_buf>
    800068ae:	c24fa0ef          	jal	80000cd2 <release>
}
    800068b2:	bf6d                	j	8000686c <klog_putc+0x3a>

00000000800068b4 <klog_read>:

int
klog_read(char *dst, int max_bytes)
{
  if (dst == 0 || max_bytes <= 0)
    800068b4:	c15d                	beqz	a0,8000695a <klog_read+0xa6>
{
    800068b6:	1101                	addi	sp,sp,-32
    800068b8:	ec06                	sd	ra,24(sp)
    800068ba:	e822                	sd	s0,16(sp)
    800068bc:	e426                	sd	s1,8(sp)
    800068be:	e04a                	sd	s2,0(sp)
    800068c0:	1000                	addi	s0,sp,32
    800068c2:	84aa                	mv	s1,a0
    800068c4:	892e                	mv	s2,a1
  if (dst == 0 || max_bytes <= 0)
    800068c6:	08b05863          	blez	a1,80006956 <klog_read+0xa2>
    return -1;

  acquire(&klog_buf.lock);
    800068ca:	00020517          	auipc	a0,0x20
    800068ce:	02e50513          	addi	a0,a0,46 # 800268f8 <klog_buf>
    800068d2:	b78fa0ef          	jal	80000c4a <acquire>

  uint total = klog_buf.head;
    800068d6:	00021697          	auipc	a3,0x21
    800068da:	83a6a683          	lw	a3,-1990(a3) # 80027110 <klog_buf+0x818>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;

  if (available == 0) {
    800068de:	c6a5                	beqz	a3,80006946 <klog_read+0x92>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;
    800068e0:	87b6                	mv	a5,a3
    800068e2:	6705                	lui	a4,0x1
    800068e4:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800068e8:	00d77563          	bgeu	a4,a3,800068f2 <klog_read+0x3e>
    800068ec:	6785                	lui	a5,0x1
    800068ee:	8007879b          	addiw	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    release(&klog_buf.lock);
    return 0;
  }

  uint n = (available < (uint)max_bytes) ? available : (uint)max_bytes;
    800068f2:	863e                	mv	a2,a5
    800068f4:	2781                	sext.w	a5,a5
    800068f6:	00f97363          	bgeu	s2,a5,800068fc <klog_read+0x48>
    800068fa:	864a                	mv	a2,s2
    800068fc:	0006091b          	sext.w	s2,a2
  uint start = total - n;
    80006900:	9e91                	subw	a3,a3,a2

  for (uint i = 0; i < n; i++) {
    80006902:	1602                	slli	a2,a2,0x20
    80006904:	9201                	srli	a2,a2,0x20
    80006906:	9626                	add	a2,a2,s1
  uint start = total - n;
    80006908:	8726                	mv	a4,s1
    dst[i] = klog_buf.buf[(start + i) % KLOG_SIZE];
    8000690a:	00020597          	auipc	a1,0x20
    8000690e:	fee58593          	addi	a1,a1,-18 # 800268f8 <klog_buf>
    80006912:	9e85                	subw	a3,a3,s1
    80006914:	00e687bb          	addw	a5,a3,a4
    80006918:	7ff7f793          	andi	a5,a5,2047
    8000691c:	97ae                	add	a5,a5,a1
    8000691e:	0187c783          	lbu	a5,24(a5)
    80006922:	00f70023          	sb	a5,0(a4)
  for (uint i = 0; i < n; i++) {
    80006926:	0705                	addi	a4,a4,1
    80006928:	fec716e3          	bne	a4,a2,80006914 <klog_read+0x60>
  }

  release(&klog_buf.lock);
    8000692c:	00020517          	auipc	a0,0x20
    80006930:	fcc50513          	addi	a0,a0,-52 # 800268f8 <klog_buf>
    80006934:	b9efa0ef          	jal	80000cd2 <release>
  return n;
    80006938:	854a                	mv	a0,s2
}
    8000693a:	60e2                	ld	ra,24(sp)
    8000693c:	6442                	ld	s0,16(sp)
    8000693e:	64a2                	ld	s1,8(sp)
    80006940:	6902                	ld	s2,0(sp)
    80006942:	6105                	addi	sp,sp,32
    80006944:	8082                	ret
    release(&klog_buf.lock);
    80006946:	00020517          	auipc	a0,0x20
    8000694a:	fb250513          	addi	a0,a0,-78 # 800268f8 <klog_buf>
    8000694e:	b84fa0ef          	jal	80000cd2 <release>
    return 0;
    80006952:	4501                	li	a0,0
    80006954:	b7dd                	j	8000693a <klog_read+0x86>
    return -1;
    80006956:	557d                	li	a0,-1
    80006958:	b7cd                	j	8000693a <klog_read+0x86>
    8000695a:	557d                	li	a0,-1
}
    8000695c:	8082                	ret

000000008000695e <klog_to_user>:

int
klog_to_user(uint64 ubuf, int max_bytes)
{
    8000695e:	1101                	addi	sp,sp,-32
    80006960:	ec06                	sd	ra,24(sp)
    80006962:	e822                	sd	s0,16(sp)
    80006964:	e426                	sd	s1,8(sp)
    80006966:	1000                	addi	s0,sp,32
  if (ubuf == 0 || ubuf >= MAXVA || max_bytes <= 0)
    80006968:	fff50713          	addi	a4,a0,-1
    8000696c:	57fd                	li	a5,-1
    8000696e:	83e9                	srli	a5,a5,0x1a
    80006970:	08f77d63          	bgeu	a4,a5,80006a0a <klog_to_user+0xac>
    80006974:	e04a                	sd	s2,0(sp)
    80006976:	892a                	mv	s2,a0
    80006978:	84ae                	mv	s1,a1
    8000697a:	08b05763          	blez	a1,80006a08 <klog_to_user+0xaa>
    return -1;

  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;

  acquire(&klog_copy_lock);
    8000697e:	0001f517          	auipc	a0,0x1f
    80006982:	76250513          	addi	a0,a0,1890 # 800260e0 <klog_copy_lock>
    80006986:	ac4fa0ef          	jal	80000c4a <acquire>
  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;
    8000698a:	85a6                	mv	a1,s1
    8000698c:	6785                	lui	a5,0x1
    8000698e:	80078793          	addi	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    80006992:	0097d563          	bge	a5,s1,8000699c <klog_to_user+0x3e>
    80006996:	6585                	lui	a1,0x1
    80006998:	8005859b          	addiw	a1,a1,-2048 # 800 <_entry-0x7ffff800>
  int n = klog_read(klog_copy_buf, req);
    8000699c:	2581                	sext.w	a1,a1
    8000699e:	0001f517          	auipc	a0,0x1f
    800069a2:	75a50513          	addi	a0,a0,1882 # 800260f8 <klog_copy_buf>
    800069a6:	f0fff0ef          	jal	800068b4 <klog_read>
    800069aa:	84aa                	mv	s1,a0
  if (n < 0) {
    800069ac:	02054c63          	bltz	a0,800069e4 <klog_to_user+0x86>
    release(&klog_copy_lock);
    return -1;
  }

  if (n > 0) {
    800069b0:	00a05d63          	blez	a0,800069ca <klog_to_user+0x6c>
    if (either_copyout(1, ubuf, klog_copy_buf, n) < 0) {
    800069b4:	86aa                	mv	a3,a0
    800069b6:	0001f617          	auipc	a2,0x1f
    800069ba:	74260613          	addi	a2,a2,1858 # 800260f8 <klog_copy_buf>
    800069be:	85ca                	mv	a1,s2
    800069c0:	4505                	li	a0,1
    800069c2:	9cdfb0ef          	jal	8000238e <either_copyout>
    800069c6:	02054863          	bltz	a0,800069f6 <klog_to_user+0x98>
      release(&klog_copy_lock);
      return -1;
    }
  }

  release(&klog_copy_lock);
    800069ca:	0001f517          	auipc	a0,0x1f
    800069ce:	71650513          	addi	a0,a0,1814 # 800260e0 <klog_copy_lock>
    800069d2:	b00fa0ef          	jal	80000cd2 <release>
  return n;
    800069d6:	6902                	ld	s2,0(sp)
}
    800069d8:	8526                	mv	a0,s1
    800069da:	60e2                	ld	ra,24(sp)
    800069dc:	6442                	ld	s0,16(sp)
    800069de:	64a2                	ld	s1,8(sp)
    800069e0:	6105                	addi	sp,sp,32
    800069e2:	8082                	ret
    release(&klog_copy_lock);
    800069e4:	0001f517          	auipc	a0,0x1f
    800069e8:	6fc50513          	addi	a0,a0,1788 # 800260e0 <klog_copy_lock>
    800069ec:	ae6fa0ef          	jal	80000cd2 <release>
    return -1;
    800069f0:	54fd                	li	s1,-1
    800069f2:	6902                	ld	s2,0(sp)
    800069f4:	b7d5                	j	800069d8 <klog_to_user+0x7a>
      release(&klog_copy_lock);
    800069f6:	0001f517          	auipc	a0,0x1f
    800069fa:	6ea50513          	addi	a0,a0,1770 # 800260e0 <klog_copy_lock>
    800069fe:	ad4fa0ef          	jal	80000cd2 <release>
      return -1;
    80006a02:	54fd                	li	s1,-1
    80006a04:	6902                	ld	s2,0(sp)
    80006a06:	bfc9                	j	800069d8 <klog_to_user+0x7a>
    80006a08:	6902                	ld	s2,0(sp)
    return -1;
    80006a0a:	54fd                	li	s1,-1
    80006a0c:	b7f1                	j	800069d8 <klog_to_user+0x7a>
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
