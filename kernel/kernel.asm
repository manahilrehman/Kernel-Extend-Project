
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
    80000004:	91813103          	ld	sp,-1768(sp) # 8000b918 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd76c7>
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
    80000198:	7cc50513          	addi	a0,a0,1996 # 80013960 <cons>
    8000019c:	2af000ef          	jal	80000c4a <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00013497          	auipc	s1,0x13
    800001a4:	7c048493          	addi	s1,s1,1984 # 80013960 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00014917          	auipc	s2,0x14
    800001ac:	85090913          	addi	s2,s2,-1968 # 800139f8 <cons+0x98>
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
    800001f2:	77270713          	addi	a4,a4,1906 # 80013960 <cons>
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
    8000023c:	72850513          	addi	a0,a0,1832 # 80013960 <cons>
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
    80000262:	78f72d23          	sw	a5,1946(a4) # 800139f8 <cons+0x98>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00013517          	auipc	a0,0x13
    80000278:	6ec50513          	addi	a0,a0,1772 # 80013960 <cons>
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
    800002cc:	69850513          	addi	a0,a0,1688 # 80013960 <cons>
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
    800002f2:	67250513          	addi	a0,a0,1650 # 80013960 <cons>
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
    80000310:	65470713          	addi	a4,a4,1620 # 80013960 <cons>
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
    80000336:	62e70713          	addi	a4,a4,1582 # 80013960 <cons>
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
    80000360:	69c72703          	lw	a4,1692(a4) # 800139f8 <cons+0x98>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00013717          	auipc	a4,0x13
    80000376:	5ee70713          	addi	a4,a4,1518 # 80013960 <cons>
    8000037a:	0a072783          	lw	a5,160(a4)
    8000037e:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00013497          	auipc	s1,0x13
    80000386:	5de48493          	addi	s1,s1,1502 # 80013960 <cons>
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
    800003c8:	59c70713          	addi	a4,a4,1436 # 80013960 <cons>
    800003cc:	0a072783          	lw	a5,160(a4)
    800003d0:	09c72703          	lw	a4,156(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00013717          	auipc	a4,0x13
    800003de:	62f72323          	sw	a5,1574(a4) # 80013a00 <cons+0xa0>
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
    800003fc:	56878793          	addi	a5,a5,1384 # 80013960 <cons>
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
    8000041e:	5ec7a123          	sw	a2,1506(a5) # 800139fc <cons+0x9c>
        wakeup(&cons.r);
    80000422:	00013517          	auipc	a0,0x13
    80000426:	5d650513          	addi	a0,a0,1494 # 800139f8 <cons+0x98>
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
    80000444:	52050513          	addi	a0,a0,1312 # 80013960 <cons>
    80000448:	782000ef          	jal	80000bca <initlock>

  uartinit();
    8000044c:	46a000ef          	jal	800008b6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00025797          	auipc	a5,0x25
    80000454:	88078793          	addi	a5,a5,-1920 # 80024cd0 <devsw>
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
    80000488:	3da060ef          	jal	80006862 <klog_putc>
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
    8000054e:	3ea7a783          	lw	a5,1002(a5) # 8000b934 <panicking>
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
    80000594:	47850513          	addi	a0,a0,1144 # 80013a08 <pr>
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
    80000790:	1a87a783          	lw	a5,424(a5) # 8000b934 <panicking>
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
    800007ba:	25250513          	addi	a0,a0,594 # 80013a08 <pr>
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
    8000086a:	0c97a723          	sw	s1,206(a5) # 8000b934 <panicking>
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
    8000088c:	0a97a423          	sw	s1,168(a5) # 8000b930 <panicked>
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
    800008a6:	16650513          	addi	a0,a0,358 # 80013a08 <pr>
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
    800008fc:	12850513          	addi	a0,a0,296 # 80013a20 <tx_lock>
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
    80000920:	10450513          	addi	a0,a0,260 # 80013a20 <tx_lock>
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
    8000093e:	00290913          	addi	s2,s2,2 # 8000b93c <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000942:	0000b997          	auipc	s3,0xb
    80000946:	ff698993          	addi	s3,s3,-10 # 8000b938 <tx_chan>
      release(&tx_lock);
    8000094a:	00013497          	auipc	s1,0x13
    8000094e:	0d648493          	addi	s1,s1,214 # 80013a20 <tx_lock>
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
    8000099e:	08650513          	addi	a0,a0,134 # 80013a20 <tx_lock>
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
    800009c2:	f767a783          	lw	a5,-138(a5) # 8000b934 <panicking>
    800009c6:	cf95                	beqz	a5,80000a02 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009c8:	0000b797          	auipc	a5,0xb
    800009cc:	f687a783          	lw	a5,-152(a5) # 8000b930 <panicked>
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
    800009f2:	f467a783          	lw	a5,-186(a5) # 8000b934 <panicking>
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
    80000a28:	ffc50513          	addi	a0,a0,-4 # 80013a20 <tx_lock>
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
    80000a42:	fe250513          	addi	a0,a0,-30 # 80013a20 <tx_lock>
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
    80000a6a:	ec07ab23          	sw	zero,-298(a5) # 8000b93c <tx_busy>
    wakeup(&tx_chan);
    80000a6e:	0000b517          	auipc	a0,0xb
    80000a72:	eca50513          	addi	a0,a0,-310 # 8000b938 <tx_chan>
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
    80000a98:	6a478793          	addi	a5,a5,1700 # 80027138 <end>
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
    80000ac2:	f7a90913          	addi	s2,s2,-134 # 80013a38 <kmem>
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
    80000b50:	eec50513          	addi	a0,a0,-276 # 80013a38 <kmem>
    80000b54:	076000ef          	jal	80000bca <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b58:	45c5                	li	a1,17
    80000b5a:	05ee                	slli	a1,a1,0x1b
    80000b5c:	00026517          	auipc	a0,0x26
    80000b60:	5dc50513          	addi	a0,a0,1500 # 80027138 <end>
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
    80000b7e:	ebe50513          	addi	a0,a0,-322 # 80013a38 <kmem>
    80000b82:	0c8000ef          	jal	80000c4a <acquire>
  r = kmem.freelist;
    80000b86:	00013497          	auipc	s1,0x13
    80000b8a:	eca4b483          	ld	s1,-310(s1) # 80013a50 <kmem+0x18>
  if (r)
    80000b8e:	c49d                	beqz	s1,80000bbc <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b90:	609c                	ld	a5,0(s1)
    80000b92:	00013717          	auipc	a4,0x13
    80000b96:	eaf73f23          	sd	a5,-322(a4) # 80013a50 <kmem+0x18>
  release(&kmem.lock);
    80000b9a:	00013517          	auipc	a0,0x13
    80000b9e:	e9e50513          	addi	a0,a0,-354 # 80013a38 <kmem>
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
    80000bc0:	e7c50513          	addi	a0,a0,-388 # 80013a38 <kmem>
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
    80000ed0:	a7470713          	addi	a4,a4,-1420 # 8000b940 <started>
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
    80000ef6:	045010ef          	jal	8000273a <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000efa:	6bf040ef          	jal	80005db8 <plicinithart>
  }

  scheduler();
    80000efe:	715000ef          	jal	80001e12 <scheduler>
    consoleinit();
    80000f02:	d2eff0ef          	jal	80000430 <consoleinit>
    klog_init();
    80000f06:	103050ef          	jal	80006808 <klog_init>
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
    80000f42:	7d4010ef          	jal	80002716 <trapinit>
    trapinithart();     // install kernel trap vector
    80000f46:	7f4010ef          	jal	8000273a <trapinithart>
    plicinit();         // set up interrupt controller
    80000f4a:	655040ef          	jal	80005d9e <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000f4e:	66b040ef          	jal	80005db8 <plicinithart>
    binit();            // buffer cache
    80000f52:	7e1010ef          	jal	80002f32 <binit>
    iinit();            // inode table
    80000f56:	532020ef          	jal	80003488 <iinit>
    fileinit();         // file table
    80000f5a:	5e8030ef          	jal	80004542 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f5e:	751040ef          	jal	80005eae <virtio_disk_init>
    shminit();          // shared memory table
    80000f62:	3f4050ef          	jal	80006356 <shminit>
    userinit();         // first user process
    80000f66:	4f9000ef          	jal	80001c5e <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000f6a:	0000b797          	auipc	a5,0xb
    80000f6e:	9d678793          	addi	a5,a5,-1578 # 8000b940 <started>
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
    80000f8c:	9c07b783          	ld	a5,-1600(a5) # 8000b948 <kernel_pagetable>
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
    80001218:	72a7ba23          	sd	a0,1844(a5) # 8000b948 <kernel_pagetable>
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
    8000174e:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffd7ec8>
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
    80001802:	68a48493          	addi	s1,s1,1674 # 80013e88 <proc>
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
    8000182e:	25ea8a93          	addi	s5,s5,606 # 8001aa88 <tickslock>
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
    800018a4:	1b850513          	addi	a0,a0,440 # 80013a58 <pid_lock>
    800018a8:	b22ff0ef          	jal	80000bca <initlock>
  initlock(&wait_lock, "wait_lock");
    800018ac:	00007597          	auipc	a1,0x7
    800018b0:	8bc58593          	addi	a1,a1,-1860 # 80008168 <etext+0x168>
    800018b4:	00012517          	auipc	a0,0x12
    800018b8:	1bc50513          	addi	a0,a0,444 # 80013a70 <wait_lock>
    800018bc:	b0eff0ef          	jal	80000bca <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    800018c0:	00012497          	auipc	s1,0x12
    800018c4:	5c848493          	addi	s1,s1,1480 # 80013e88 <proc>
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
    800018f4:	198a0a13          	addi	s4,s4,408 # 8001aa88 <tickslock>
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
    8000195c:	13050513          	addi	a0,a0,304 # 80013a88 <cpus>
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
    80001982:	0da70713          	addi	a4,a4,218 # 80013a58 <pid_lock>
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
    800019b4:	f507a783          	lw	a5,-176(a5) # 8000b900 <first.1>
    800019b8:	cf85                	beqz	a5,800019f0 <forkret+0x54>
    first = 0;
    800019ba:	0000a797          	auipc	a5,0xa
    800019be:	f407a323          	sw	zero,-186(a5) # 8000b900 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    800019c2:	4505                	li	a0,1
    800019c4:	050020ef          	jal	80003a14 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    800019c8:	00006797          	auipc	a5,0x6
    800019cc:	7b878793          	addi	a5,a5,1976 # 80008180 <etext+0x180>
    800019d0:	fcf43823          	sd	a5,-48(s0)
    800019d4:	fc043c23          	sd	zero,-40(s0)
    800019d8:	fd040593          	addi	a1,s0,-48
    800019dc:	853e                	mv	a0,a5
    800019de:	3dc030ef          	jal	80004dba <kexec>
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
    800019f0:	567000ef          	jal	80002756 <prepare_return>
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
    80001a40:	01c50513          	addi	a0,a0,28 # 80013a58 <pid_lock>
    80001a44:	a06ff0ef          	jal	80000c4a <acquire>
  pid = nextpid;
    80001a48:	0000a797          	auipc	a5,0xa
    80001a4c:	ebc78793          	addi	a5,a5,-324 # 8000b904 <nextpid>
    80001a50:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001a52:	0014871b          	addiw	a4,s1,1
    80001a56:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001a58:	00012517          	auipc	a0,0x12
    80001a5c:	00050513          	mv	a0,a0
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
    80001b46:	3dd040ef          	jal	80006722 <kshm_exit>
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
    80001b9e:	2ee48493          	addi	s1,s1,750 # 80013e88 <proc>
    80001ba2:	00019917          	auipc	s2,0x19
    80001ba6:	ee690913          	addi	s2,s2,-282 # 8001aa88 <tickslock>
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
    80001c72:	cea7b123          	sd	a0,-798(a5) # 8000b950 <initproc>
  p->cwd = namei("/");
    80001c76:	00006517          	auipc	a0,0x6
    80001c7a:	51a50513          	addi	a0,a0,1306 # 80008190 <etext+0x190>
    80001c7e:	2f4020ef          	jal	80003f72 <namei>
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
    80001d96:	02f020ef          	jal	800045c4 <filedup>
    80001d9a:	00a93023          	sd	a0,0(s2)
    80001d9e:	b7f5                	j	80001d8a <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001da0:	150ab503          	ld	a0,336(s5)
    80001da4:	087010ef          	jal	8000362a <idup>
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
    80001dd0:	ca450513          	addi	a0,a0,-860 # 80013a70 <wait_lock>
    80001dd4:	e77fe0ef          	jal	80000c4a <acquire>
  np->parent = p;
    80001dd8:	0359bc23          	sd	s5,56(s3)
  release(&wait_lock);
    80001ddc:	00012517          	auipc	a0,0x12
    80001de0:	c9450513          	addi	a0,a0,-876 # 80013a70 <wait_lock>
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
    80001e38:	c2470713          	addi	a4,a4,-988 # 80013a58 <pid_lock>
    80001e3c:	9756                	add	a4,a4,s5
    80001e3e:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001e42:	00012717          	auipc	a4,0x12
    80001e46:	c4e70713          	addi	a4,a4,-946 # 80013a90 <cpus+0x8>
    80001e4a:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001e4c:	4c11                	li	s8,4
        c->proc = p;
    80001e4e:	00012b17          	auipc	s6,0x12
    80001e52:	c0ab0b13          	addi	s6,s6,-1014 # 80013a58 <pid_lock>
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
    80001e88:	025000ef          	jal	800026ac <swtch>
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
    80001eb6:	fd648493          	addi	s1,s1,-42 # 80013e88 <proc>
      if (p->state == RUNNABLE) {
    80001eba:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001ebc:	00019917          	auipc	s2,0x19
    80001ec0:	bcc90913          	addi	s2,s2,-1076 # 8001aa88 <tickslock>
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
    80001eea:	b7270713          	addi	a4,a4,-1166 # 80013a58 <pid_lock>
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
    80001f10:	b4c90913          	addi	s2,s2,-1204 # 80013a58 <pid_lock>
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
    80001f2a:	b6258593          	addi	a1,a1,-1182 # 80013a88 <cpus>
    80001f2e:	95be                	add	a1,a1,a5
    80001f30:	06048513          	addi	a0,s1,96
    80001f34:	778000ef          	jal	800026ac <swtch>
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
    80002064:	e2848493          	addi	s1,s1,-472 # 80013e88 <proc>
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
    80002070:	a1c98993          	addi	s3,s3,-1508 # 8001aa88 <tickslock>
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
    800020c8:	dc448493          	addi	s1,s1,-572 # 80013e88 <proc>
      pp->parent = initproc;
    800020cc:	0000aa17          	auipc	s4,0xa
    800020d0:	884a0a13          	addi	s4,s4,-1916 # 8000b950 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800020d4:	00019997          	auipc	s3,0x19
    800020d8:	9b498993          	addi	s3,s3,-1612 # 8001aa88 <tickslock>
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
    80002124:	8307b783          	ld	a5,-2000(a5) # 8000b950 <initproc>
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
    8000214a:	4c0020ef          	jal	8000460a <fileclose>
      p->ofile[fd] = 0;
    8000214e:	0004b023          	sd	zero,0(s1)
    80002152:	b7fd                	j	80002140 <kexit+0x38>
  kshm_exit(p);
    80002154:	854e                	mv	a0,s3
    80002156:	5cc040ef          	jal	80006722 <kshm_exit>
  begin_op();
    8000215a:	7f7010ef          	jal	80004150 <begin_op>
  iput(p->cwd);
    8000215e:	1509b503          	ld	a0,336(s3)
    80002162:	6f8010ef          	jal	8000385a <iput>
  end_op();
    80002166:	076020ef          	jal	800041dc <end_op>
  p->cwd = 0;
    8000216a:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    8000216e:	00012517          	auipc	a0,0x12
    80002172:	90250513          	addi	a0,a0,-1790 # 80013a70 <wait_lock>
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
    8000219c:	8d850513          	addi	a0,a0,-1832 # 80013a70 <wait_lock>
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
    800021ca:	cc248493          	addi	s1,s1,-830 # 80013e88 <proc>
    800021ce:	00019997          	auipc	s3,0x19
    800021d2:	8ba98993          	addi	s3,s3,-1862 # 8001aa88 <tickslock>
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
    800022a6:	7ce50513          	addi	a0,a0,1998 # 80013a70 <wait_lock>
    800022aa:	9a1fe0ef          	jal	80000c4a <acquire>
        if (pp->state == ZOMBIE) {
    800022ae:	4a15                	li	s4,5
        havekids = 1;
    800022b0:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800022b2:	00018997          	auipc	s3,0x18
    800022b6:	7d698993          	addi	s3,s3,2006 # 8001aa88 <tickslock>
    release(&wait_lock);
    800022ba:	00011b17          	auipc	s6,0x11
    800022be:	7b6b0b13          	addi	s6,s6,1974 # 80013a70 <wait_lock>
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
    800022f8:	77c50513          	addi	a0,a0,1916 # 80013a70 <wait_lock>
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
    80002322:	75250513          	addi	a0,a0,1874 # 80013a70 <wait_lock>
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
    80002378:	b1448493          	addi	s1,s1,-1260 # 80013e88 <proc>
    8000237c:	bf6d                	j	80002336 <kwait+0xb2>
      release(&wait_lock);
    8000237e:	00011517          	auipc	a0,0x11
    80002382:	6f250513          	addi	a0,a0,1778 # 80013a70 <wait_lock>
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
    8000244c:	b9848493          	addi	s1,s1,-1128 # 80013fe0 <proc+0x158>
    80002450:	00018917          	auipc	s2,0x18
    80002454:	79090913          	addi	s2,s2,1936 # 8001abe0 <bcache+0x140>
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
    800024ca:	711d                	addi	sp,sp,-96
    800024cc:	ec86                	sd	ra,88(sp)
    800024ce:	e8a2                	sd	s0,80(sp)
    800024d0:	ec5e                	sd	s7,24(sp)
    800024d2:	1080                	addi	s0,sp,96
  struct proc *p;

  if (pid <= 1)
    800024d4:	4785                	li	a5,1
    800024d6:	14a7de63          	bge	a5,a0,80002632 <kpause_proc+0x168>
    800024da:	e4a6                	sd	s1,72(sp)
    800024dc:	e0ca                	sd	s2,64(sp)
    800024de:	fc4e                	sd	s3,56(sp)
    800024e0:	89aa                	mv	s3,a0
    return -1; // Cannot pause initproc (PID 1) or invalid PID

  for (p = proc; p < &proc[NPROC]; p++) {
    800024e2:	00012497          	auipc	s1,0x12
    800024e6:	9a648493          	addi	s1,s1,-1626 # 80013e88 <proc>
    800024ea:	00018917          	auipc	s2,0x18
    800024ee:	59e90913          	addi	s2,s2,1438 # 8001aa88 <tickslock>
    acquire(&p->lock);
    800024f2:	8526                	mv	a0,s1
    800024f4:	f56fe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    800024f8:	58dc                	lw	a5,52(s1)
    800024fa:	01378e63          	beq	a5,s3,80002516 <kpause_proc+0x4c>
          release(&p->lock);
          for (volatile int d = 0; d < 1000; d++) ;
        }
      }
    }
    release(&p->lock);
    800024fe:	8526                	mv	a0,s1
    80002500:	fd2fe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002504:	1b048493          	addi	s1,s1,432
    80002508:	ff2495e3          	bne	s1,s2,800024f2 <kpause_proc+0x28>
  }
  return -1;
    8000250c:	5bfd                	li	s7,-1
    8000250e:	64a6                	ld	s1,72(sp)
    80002510:	6906                	ld	s2,64(sp)
    80002512:	79e2                	ld	s3,56(sp)
    80002514:	a0dd                	j	800025fa <kpause_proc+0x130>
      if (p->state != RUNNABLE && p->state != RUNNING && p->state != SLEEPING) {
    80002516:	4c9c                	lw	a5,24(s1)
    80002518:	37f9                	addiw	a5,a5,-2
    8000251a:	4709                	li	a4,2
    8000251c:	08f76163          	bltu	a4,a5,8000259e <kpause_proc+0xd4>
      if (p->paused || p->state == PAUSED) {
    80002520:	02c4ab83          	lw	s7,44(s1)
    80002524:	080b9563          	bnez	s7,800025ae <kpause_proc+0xe4>
      p->paused = 1;
    80002528:	4785                	li	a5,1
    8000252a:	d4dc                	sw	a5,44(s1)
      if (p == myproc()) {
    8000252c:	c3eff0ef          	jal	8000196a <myproc>
    80002530:	08950763          	beq	a0,s1,800025be <kpause_proc+0xf4>
      } else if (p->state == RUNNABLE) {
    80002534:	4c98                	lw	a4,24(s1)
    80002536:	478d                	li	a5,3
    80002538:	08f70e63          	beq	a4,a5,800025d4 <kpause_proc+0x10a>
    8000253c:	f852                	sd	s4,48(sp)
    8000253e:	f456                	sd	s5,40(sp)
    80002540:	f05a                	sd	s6,32(sp)
        release(&p->lock);
    80002542:	8526                	mv	a0,s1
    80002544:	f8efe0ef          	jal	80000cd2 <release>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    80002548:	4a15                	li	s4,5
          if (p->state == PAUSED) {
    8000254a:	4a99                	li	s5,6
          if (p->state == RUNNABLE) {
    8000254c:	4b0d                	li	s6,3
          for (volatile int d = 0; d < 1000; d++) ;
    8000254e:	3e700913          	li	s2,999
          acquire(&p->lock);
    80002552:	8526                	mv	a0,s1
    80002554:	ef6fe0ef          	jal	80000c4a <acquire>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    80002558:	58dc                	lw	a5,52(s1)
    8000255a:	09379663          	bne	a5,s3,800025e6 <kpause_proc+0x11c>
    8000255e:	4c9c                	lw	a5,24(s1)
    80002560:	09478363          	beq	a5,s4,800025e6 <kpause_proc+0x11c>
    80002564:	0284ab83          	lw	s7,40(s1)
    80002568:	060b9f63          	bnez	s7,800025e6 <kpause_proc+0x11c>
          if (p->state == PAUSED) {
    8000256c:	09578d63          	beq	a5,s5,80002606 <kpause_proc+0x13c>
          if (p->state == RUNNABLE) {
    80002570:	0b678563          	beq	a5,s6,8000261a <kpause_proc+0x150>
          release(&p->lock);
    80002574:	8526                	mv	a0,s1
    80002576:	f5cfe0ef          	jal	80000cd2 <release>
          for (volatile int d = 0; d < 1000; d++) ;
    8000257a:	fa042623          	sw	zero,-84(s0)
    8000257e:	fac42783          	lw	a5,-84(s0)
    80002582:	2781                	sext.w	a5,a5
    80002584:	fcf947e3          	blt	s2,a5,80002552 <kpause_proc+0x88>
    80002588:	fac42783          	lw	a5,-84(s0)
    8000258c:	2785                	addiw	a5,a5,1
    8000258e:	faf42623          	sw	a5,-84(s0)
    80002592:	fac42783          	lw	a5,-84(s0)
    80002596:	2781                	sext.w	a5,a5
    80002598:	fef958e3          	bge	s2,a5,80002588 <kpause_proc+0xbe>
    8000259c:	bf5d                	j	80002552 <kpause_proc+0x88>
        release(&p->lock);
    8000259e:	8526                	mv	a0,s1
    800025a0:	f32fe0ef          	jal	80000cd2 <release>
        return -1; // Cannot pause if not in an active state (e.g. ZOMBIE or UNUSED)
    800025a4:	5bfd                	li	s7,-1
    800025a6:	64a6                	ld	s1,72(sp)
    800025a8:	6906                	ld	s2,64(sp)
    800025aa:	79e2                	ld	s3,56(sp)
    800025ac:	a0b9                	j	800025fa <kpause_proc+0x130>
        release(&p->lock);
    800025ae:	8526                	mv	a0,s1
    800025b0:	f22fe0ef          	jal	80000cd2 <release>
        return -1; // Process is already paused or pause requested
    800025b4:	5bfd                	li	s7,-1
    800025b6:	64a6                	ld	s1,72(sp)
    800025b8:	6906                	ld	s2,64(sp)
    800025ba:	79e2                	ld	s3,56(sp)
    800025bc:	a83d                	j	800025fa <kpause_proc+0x130>
        p->state = PAUSED;
    800025be:	4799                	li	a5,6
    800025c0:	cc9c                	sw	a5,24(s1)
        sched();
    800025c2:	905ff0ef          	jal	80001ec6 <sched>
        release(&p->lock);
    800025c6:	8526                	mv	a0,s1
    800025c8:	f0afe0ef          	jal	80000cd2 <release>
        return 0;
    800025cc:	64a6                	ld	s1,72(sp)
    800025ce:	6906                	ld	s2,64(sp)
    800025d0:	79e2                	ld	s3,56(sp)
    800025d2:	a025                	j	800025fa <kpause_proc+0x130>
        p->state = PAUSED;
    800025d4:	4799                	li	a5,6
    800025d6:	cc9c                	sw	a5,24(s1)
        release(&p->lock);
    800025d8:	8526                	mv	a0,s1
    800025da:	ef8fe0ef          	jal	80000cd2 <release>
        return 0;
    800025de:	64a6                	ld	s1,72(sp)
    800025e0:	6906                	ld	s2,64(sp)
    800025e2:	79e2                	ld	s3,56(sp)
    800025e4:	a819                	j	800025fa <kpause_proc+0x130>
            release(&p->lock);
    800025e6:	8526                	mv	a0,s1
    800025e8:	eeafe0ef          	jal	80000cd2 <release>
            return -1;
    800025ec:	5bfd                	li	s7,-1
    800025ee:	64a6                	ld	s1,72(sp)
    800025f0:	6906                	ld	s2,64(sp)
    800025f2:	79e2                	ld	s3,56(sp)
    800025f4:	7a42                	ld	s4,48(sp)
    800025f6:	7aa2                	ld	s5,40(sp)
    800025f8:	7b02                	ld	s6,32(sp)
}
    800025fa:	855e                	mv	a0,s7
    800025fc:	60e6                	ld	ra,88(sp)
    800025fe:	6446                	ld	s0,80(sp)
    80002600:	6be2                	ld	s7,24(sp)
    80002602:	6125                	addi	sp,sp,96
    80002604:	8082                	ret
            release(&p->lock);
    80002606:	8526                	mv	a0,s1
    80002608:	ecafe0ef          	jal	80000cd2 <release>
            return 0;
    8000260c:	64a6                	ld	s1,72(sp)
    8000260e:	6906                	ld	s2,64(sp)
    80002610:	79e2                	ld	s3,56(sp)
    80002612:	7a42                	ld	s4,48(sp)
    80002614:	7aa2                	ld	s5,40(sp)
    80002616:	7b02                	ld	s6,32(sp)
    80002618:	b7cd                	j	800025fa <kpause_proc+0x130>
            p->state = PAUSED;
    8000261a:	4799                	li	a5,6
    8000261c:	cc9c                	sw	a5,24(s1)
            release(&p->lock);
    8000261e:	8526                	mv	a0,s1
    80002620:	eb2fe0ef          	jal	80000cd2 <release>
            return 0;
    80002624:	64a6                	ld	s1,72(sp)
    80002626:	6906                	ld	s2,64(sp)
    80002628:	79e2                	ld	s3,56(sp)
    8000262a:	7a42                	ld	s4,48(sp)
    8000262c:	7aa2                	ld	s5,40(sp)
    8000262e:	7b02                	ld	s6,32(sp)
    80002630:	b7e9                	j	800025fa <kpause_proc+0x130>
    return -1; // Cannot pause initproc (PID 1) or invalid PID
    80002632:	5bfd                	li	s7,-1
    80002634:	b7d9                	j	800025fa <kpause_proc+0x130>

0000000080002636 <kresume_proc>:
int
kresume_proc(int pid)
{
  struct proc *p;

  if (pid <= 0)
    80002636:	06a05963          	blez	a0,800026a8 <kresume_proc+0x72>
{
    8000263a:	7179                	addi	sp,sp,-48
    8000263c:	f406                	sd	ra,40(sp)
    8000263e:	f022                	sd	s0,32(sp)
    80002640:	ec26                	sd	s1,24(sp)
    80002642:	e84a                	sd	s2,16(sp)
    80002644:	e44e                	sd	s3,8(sp)
    80002646:	1800                	addi	s0,sp,48
    80002648:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000264a:	00012497          	auipc	s1,0x12
    8000264e:	83e48493          	addi	s1,s1,-1986 # 80013e88 <proc>
    80002652:	00018997          	auipc	s3,0x18
    80002656:	43698993          	addi	s3,s3,1078 # 8001aa88 <tickslock>
    acquire(&p->lock);
    8000265a:	8526                	mv	a0,s1
    8000265c:	deefe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    80002660:	58dc                	lw	a5,52(s1)
    80002662:	01278b63          	beq	a5,s2,80002678 <kresume_proc+0x42>
      p->paused = 0;
      p->state = RUNNABLE;
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002666:	8526                	mv	a0,s1
    80002668:	e6afe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000266c:	1b048493          	addi	s1,s1,432
    80002670:	ff3495e3          	bne	s1,s3,8000265a <kresume_proc+0x24>
  }
  return -1;
    80002674:	557d                	li	a0,-1
    80002676:	a829                	j	80002690 <kresume_proc+0x5a>
      if (p->state != PAUSED) {
    80002678:	4c98                	lw	a4,24(s1)
    8000267a:	4799                	li	a5,6
    8000267c:	02f71163          	bne	a4,a5,8000269e <kresume_proc+0x68>
      p->paused = 0;
    80002680:	0204a623          	sw	zero,44(s1)
      p->state = RUNNABLE;
    80002684:	478d                	li	a5,3
    80002686:	cc9c                	sw	a5,24(s1)
      release(&p->lock);
    80002688:	8526                	mv	a0,s1
    8000268a:	e48fe0ef          	jal	80000cd2 <release>
      return 0;
    8000268e:	4501                	li	a0,0
}
    80002690:	70a2                	ld	ra,40(sp)
    80002692:	7402                	ld	s0,32(sp)
    80002694:	64e2                	ld	s1,24(sp)
    80002696:	6942                	ld	s2,16(sp)
    80002698:	69a2                	ld	s3,8(sp)
    8000269a:	6145                	addi	sp,sp,48
    8000269c:	8082                	ret
        release(&p->lock);
    8000269e:	8526                	mv	a0,s1
    800026a0:	e32fe0ef          	jal	80000cd2 <release>
        return -1; // Process is not in PAUSED state
    800026a4:	557d                	li	a0,-1
    800026a6:	b7ed                	j	80002690 <kresume_proc+0x5a>
    return -1;
    800026a8:	557d                	li	a0,-1
}
    800026aa:	8082                	ret

00000000800026ac <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    800026ac:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    800026b0:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    800026b4:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    800026b6:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    800026b8:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    800026bc:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800026c0:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800026c4:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800026c8:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800026cc:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800026d0:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800026d4:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800026d8:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800026dc:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800026e0:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800026e4:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800026e8:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800026ea:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800026ec:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800026f0:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800026f4:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800026f8:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800026fc:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002700:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    80002704:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    80002708:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    8000270c:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002710:	0685bd83          	ld	s11,104(a1)
        
        ret
    80002714:	8082                	ret

0000000080002716 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002716:	1141                	addi	sp,sp,-16
    80002718:	e406                	sd	ra,8(sp)
    8000271a:	e022                	sd	s0,0(sp)
    8000271c:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    8000271e:	00006597          	auipc	a1,0x6
    80002722:	b5258593          	addi	a1,a1,-1198 # 80008270 <etext+0x270>
    80002726:	00018517          	auipc	a0,0x18
    8000272a:	36250513          	addi	a0,a0,866 # 8001aa88 <tickslock>
    8000272e:	c9cfe0ef          	jal	80000bca <initlock>
}
    80002732:	60a2                	ld	ra,8(sp)
    80002734:	6402                	ld	s0,0(sp)
    80002736:	0141                	addi	sp,sp,16
    80002738:	8082                	ret

000000008000273a <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000273a:	1141                	addi	sp,sp,-16
    8000273c:	e406                	sd	ra,8(sp)
    8000273e:	e022                	sd	s0,0(sp)
    80002740:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002742:	00003797          	auipc	a5,0x3
    80002746:	5fe78793          	addi	a5,a5,1534 # 80005d40 <kernelvec>
    8000274a:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    8000274e:	60a2                	ld	ra,8(sp)
    80002750:	6402                	ld	s0,0(sp)
    80002752:	0141                	addi	sp,sp,16
    80002754:	8082                	ret

0000000080002756 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002756:	1141                	addi	sp,sp,-16
    80002758:	e406                	sd	ra,8(sp)
    8000275a:	e022                	sd	s0,0(sp)
    8000275c:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000275e:	a0cff0ef          	jal	8000196a <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002762:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002766:	04000737          	lui	a4,0x4000
    8000276a:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000276c:	0732                	slli	a4,a4,0xc
    8000276e:	00005797          	auipc	a5,0x5
    80002772:	89278793          	addi	a5,a5,-1902 # 80007000 <_trampoline>
    80002776:	00005697          	auipc	a3,0x5
    8000277a:	88a68693          	addi	a3,a3,-1910 # 80007000 <_trampoline>
    8000277e:	8f95                	sub	a5,a5,a3
    80002780:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002782:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002786:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    80002788:	18002773          	csrr	a4,satp
    8000278c:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    8000278e:	6d38                	ld	a4,88(a0)
    80002790:	613c                	ld	a5,64(a0)
    80002792:	6685                	lui	a3,0x1
    80002794:	97b6                	add	a5,a5,a3
    80002796:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002798:	6d3c                	ld	a5,88(a0)
    8000279a:	00000717          	auipc	a4,0x0
    8000279e:	0fc70713          	addi	a4,a4,252 # 80002896 <usertrap>
    800027a2:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    800027a4:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    800027a6:	8712                	mv	a4,tp
    800027a8:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800027aa:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800027ae:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800027b2:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800027b6:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800027ba:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    800027bc:	6f9c                	ld	a5,24(a5)
    800027be:	14179073          	csrw	sepc,a5
}
    800027c2:	60a2                	ld	ra,8(sp)
    800027c4:	6402                	ld	s0,0(sp)
    800027c6:	0141                	addi	sp,sp,16
    800027c8:	8082                	ret

00000000800027ca <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800027ca:	1141                	addi	sp,sp,-16
    800027cc:	e406                	sd	ra,8(sp)
    800027ce:	e022                	sd	s0,0(sp)
    800027d0:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    800027d2:	964ff0ef          	jal	80001936 <cpuid>
    800027d6:	cd11                	beqz	a0,800027f2 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    800027d8:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800027dc:	000f4737          	lui	a4,0xf4
    800027e0:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800027e4:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800027e6:	14d79073          	csrw	stimecmp,a5
}
    800027ea:	60a2                	ld	ra,8(sp)
    800027ec:	6402                	ld	s0,0(sp)
    800027ee:	0141                	addi	sp,sp,16
    800027f0:	8082                	ret
    acquire(&tickslock);
    800027f2:	00018517          	auipc	a0,0x18
    800027f6:	29650513          	addi	a0,a0,662 # 8001aa88 <tickslock>
    800027fa:	c50fe0ef          	jal	80000c4a <acquire>
    ticks++;
    800027fe:	00009717          	auipc	a4,0x9
    80002802:	15a70713          	addi	a4,a4,346 # 8000b958 <ticks>
    80002806:	431c                	lw	a5,0(a4)
    80002808:	2785                	addiw	a5,a5,1
    8000280a:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    8000280c:	853a                	mv	a0,a4
    8000280e:	83fff0ef          	jal	8000204c <wakeup>
    release(&tickslock);
    80002812:	00018517          	auipc	a0,0x18
    80002816:	27650513          	addi	a0,a0,630 # 8001aa88 <tickslock>
    8000281a:	cb8fe0ef          	jal	80000cd2 <release>
    8000281e:	bf6d                	j	800027d8 <clockintr+0xe>

0000000080002820 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002820:	1101                	addi	sp,sp,-32
    80002822:	ec06                	sd	ra,24(sp)
    80002824:	e822                	sd	s0,16(sp)
    80002826:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    80002828:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    8000282c:	57fd                	li	a5,-1
    8000282e:	17fe                	slli	a5,a5,0x3f
    80002830:	07a5                	addi	a5,a5,9
    80002832:	00f70c63          	beq	a4,a5,8000284a <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    80002836:	57fd                	li	a5,-1
    80002838:	17fe                	slli	a5,a5,0x3f
    8000283a:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    8000283c:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    8000283e:	04f70863          	beq	a4,a5,8000288e <devintr+0x6e>
  }
}
    80002842:	60e2                	ld	ra,24(sp)
    80002844:	6442                	ld	s0,16(sp)
    80002846:	6105                	addi	sp,sp,32
    80002848:	8082                	ret
    8000284a:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    8000284c:	5a2030ef          	jal	80005dee <plic_claim>
    80002850:	872a                	mv	a4,a0
    80002852:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80002854:	47a9                	li	a5,10
    80002856:	00f50963          	beq	a0,a5,80002868 <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    8000285a:	4785                	li	a5,1
    8000285c:	00f50963          	beq	a0,a5,8000286e <devintr+0x4e>
    return 1;
    80002860:	4505                	li	a0,1
    } else if (irq) {
    80002862:	eb09                	bnez	a4,80002874 <devintr+0x54>
    80002864:	64a2                	ld	s1,8(sp)
    80002866:	bff1                	j	80002842 <devintr+0x22>
      uartintr();
    80002868:	9a8fe0ef          	jal	80000a10 <uartintr>
    if (irq)
    8000286c:	a819                	j	80002882 <devintr+0x62>
      virtio_disk_intr();
    8000286e:	23d030ef          	jal	800062aa <virtio_disk_intr>
    if (irq)
    80002872:	a801                	j	80002882 <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    80002874:	85ba                	mv	a1,a4
    80002876:	00006517          	auipc	a0,0x6
    8000287a:	a0250513          	addi	a0,a0,-1534 # 80008278 <etext+0x278>
    8000287e:	caffd0ef          	jal	8000052c <printk>
      plic_complete(irq);
    80002882:	8526                	mv	a0,s1
    80002884:	58c030ef          	jal	80005e10 <plic_complete>
    return 1;
    80002888:	4505                	li	a0,1
    8000288a:	64a2                	ld	s1,8(sp)
    8000288c:	bf5d                	j	80002842 <devintr+0x22>
    clockintr();
    8000288e:	f3dff0ef          	jal	800027ca <clockintr>
    return 2;
    80002892:	4509                	li	a0,2
    80002894:	b77d                	j	80002842 <devintr+0x22>

0000000080002896 <usertrap>:
{
    80002896:	1101                	addi	sp,sp,-32
    80002898:	ec06                	sd	ra,24(sp)
    8000289a:	e822                	sd	s0,16(sp)
    8000289c:	e426                	sd	s1,8(sp)
    8000289e:	e04a                	sd	s2,0(sp)
    800028a0:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800028a2:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    800028a6:	1007f793          	andi	a5,a5,256
    800028aa:	eba5                	bnez	a5,8000291a <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    800028ac:	00003797          	auipc	a5,0x3
    800028b0:	49478793          	addi	a5,a5,1172 # 80005d40 <kernelvec>
    800028b4:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800028b8:	8b2ff0ef          	jal	8000196a <myproc>
    800028bc:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800028be:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028c0:	14102773          	csrr	a4,sepc
    800028c4:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    800028c6:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    800028ca:	47a1                	li	a5,8
    800028cc:	04f70d63          	beq	a4,a5,80002926 <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    800028d0:	f51ff0ef          	jal	80002820 <devintr>
    800028d4:	892a                	mv	s2,a0
    800028d6:	e525                	bnez	a0,8000293e <usertrap+0xa8>
    800028d8:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800028dc:	47bd                	li	a5,15
    800028de:	08f70e63          	beq	a4,a5,8000297a <usertrap+0xe4>
    800028e2:	14202773          	csrr	a4,scause
    800028e6:	47b5                	li	a5,13
    800028e8:	08f70963          	beq	a4,a5,8000297a <usertrap+0xe4>
    800028ec:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800028f0:	58d0                	lw	a2,52(s1)
    800028f2:	00006517          	auipc	a0,0x6
    800028f6:	9c650513          	addi	a0,a0,-1594 # 800082b8 <etext+0x2b8>
    800028fa:	c33fd0ef          	jal	8000052c <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028fe:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002902:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80002906:	00006517          	auipc	a0,0x6
    8000290a:	9e250513          	addi	a0,a0,-1566 # 800082e8 <etext+0x2e8>
    8000290e:	c1ffd0ef          	jal	8000052c <printk>
    setkilled(p);
    80002912:	8526                	mv	a0,s1
    80002914:	911ff0ef          	jal	80002224 <setkilled>
    80002918:	a01d                	j	8000293e <usertrap+0xa8>
    panic("usertrap: not from user mode");
    8000291a:	00006517          	auipc	a0,0x6
    8000291e:	97e50513          	addi	a0,a0,-1666 # 80008298 <etext+0x298>
    80002922:	f35fd0ef          	jal	80000856 <panic>
    if (killed(p))
    80002926:	935ff0ef          	jal	8000225a <killed>
    8000292a:	e521                	bnez	a0,80002972 <usertrap+0xdc>
    p->trapframe->epc += 4;
    8000292c:	6cb8                	ld	a4,88(s1)
    8000292e:	6f1c                	ld	a5,24(a4)
    80002930:	0791                	addi	a5,a5,4
    80002932:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80002934:	10016073          	csrsi	sstatus,2
    syscall();
    80002938:	256000ef          	jal	80002b8e <syscall>
  int which_dev = 0;
    8000293c:	4901                	li	s2,0
  if (killed(p))
    8000293e:	8526                	mv	a0,s1
    80002940:	91bff0ef          	jal	8000225a <killed>
    80002944:	e921                	bnez	a0,80002994 <usertrap+0xfe>
  if (p->paused)
    80002946:	54dc                	lw	a5,44(s1)
    80002948:	ebb1                	bnez	a5,8000299c <usertrap+0x106>
  else if (which_dev == 2)
    8000294a:	4789                	li	a5,2
    8000294c:	04f90b63          	beq	s2,a5,800029a2 <usertrap+0x10c>
  if (killed(p))
    80002950:	8526                	mv	a0,s1
    80002952:	909ff0ef          	jal	8000225a <killed>
    80002956:	e929                	bnez	a0,800029a8 <usertrap+0x112>
  prepare_return();
    80002958:	dffff0ef          	jal	80002756 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    8000295c:	68a8                	ld	a0,80(s1)
    8000295e:	8131                	srli	a0,a0,0xc
}
    80002960:	57fd                	li	a5,-1
    80002962:	17fe                	slli	a5,a5,0x3f
    80002964:	8d5d                	or	a0,a0,a5
    80002966:	60e2                	ld	ra,24(sp)
    80002968:	6442                	ld	s0,16(sp)
    8000296a:	64a2                	ld	s1,8(sp)
    8000296c:	6902                	ld	s2,0(sp)
    8000296e:	6105                	addi	sp,sp,32
    80002970:	8082                	ret
      kexit(-1);
    80002972:	557d                	li	a0,-1
    80002974:	f94ff0ef          	jal	80002108 <kexit>
    80002978:	bf55                	j	8000292c <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    8000297a:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    8000297e:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80002982:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80002984:	0016b693          	seqz	a3,a3
    80002988:	64ac                	ld	a1,72(s1)
    8000298a:	68a8                	ld	a0,80(s1)
    8000298c:	ba5fe0ef          	jal	80001530 <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002990:	f55d                	bnez	a0,8000293e <usertrap+0xa8>
    80002992:	bfa9                	j	800028ec <usertrap+0x56>
    kexit(-1);
    80002994:	557d                	li	a0,-1
    80002996:	f72ff0ef          	jal	80002108 <kexit>
    8000299a:	b775                	j	80002946 <usertrap+0xb0>
    pause_yield();
    8000299c:	e12ff0ef          	jal	80001fae <pause_yield>
    800029a0:	bf45                	j	80002950 <usertrap+0xba>
    yield();
    800029a2:	de0ff0ef          	jal	80001f82 <yield>
    800029a6:	b76d                	j	80002950 <usertrap+0xba>
    kexit(-1);
    800029a8:	557d                	li	a0,-1
    800029aa:	f5eff0ef          	jal	80002108 <kexit>
    800029ae:	b76d                	j	80002958 <usertrap+0xc2>

00000000800029b0 <kerneltrap>:
{
    800029b0:	7179                	addi	sp,sp,-48
    800029b2:	f406                	sd	ra,40(sp)
    800029b4:	f022                	sd	s0,32(sp)
    800029b6:	ec26                	sd	s1,24(sp)
    800029b8:	e84a                	sd	s2,16(sp)
    800029ba:	e44e                	sd	s3,8(sp)
    800029bc:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    800029be:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800029c2:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    800029c6:	142027f3          	csrr	a5,scause
    800029ca:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    800029cc:	1004f793          	andi	a5,s1,256
    800029d0:	c795                	beqz	a5,800029fc <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800029d2:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800029d6:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    800029d8:	eb85                	bnez	a5,80002a08 <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    800029da:	e47ff0ef          	jal	80002820 <devintr>
    800029de:	c91d                	beqz	a0,80002a14 <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    800029e0:	4789                	li	a5,2
    800029e2:	04f50a63          	beq	a0,a5,80002a36 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    800029e6:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800029ea:	10049073          	csrw	sstatus,s1
}
    800029ee:	70a2                	ld	ra,40(sp)
    800029f0:	7402                	ld	s0,32(sp)
    800029f2:	64e2                	ld	s1,24(sp)
    800029f4:	6942                	ld	s2,16(sp)
    800029f6:	69a2                	ld	s3,8(sp)
    800029f8:	6145                	addi	sp,sp,48
    800029fa:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800029fc:	00006517          	auipc	a0,0x6
    80002a00:	91450513          	addi	a0,a0,-1772 # 80008310 <etext+0x310>
    80002a04:	e53fd0ef          	jal	80000856 <panic>
    panic("kerneltrap: interrupts enabled");
    80002a08:	00006517          	auipc	a0,0x6
    80002a0c:	93050513          	addi	a0,a0,-1744 # 80008338 <etext+0x338>
    80002a10:	e47fd0ef          	jal	80000856 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002a14:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002a18:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80002a1c:	85ce                	mv	a1,s3
    80002a1e:	00006517          	auipc	a0,0x6
    80002a22:	93a50513          	addi	a0,a0,-1734 # 80008358 <etext+0x358>
    80002a26:	b07fd0ef          	jal	8000052c <printk>
    panic("kerneltrap");
    80002a2a:	00006517          	auipc	a0,0x6
    80002a2e:	95650513          	addi	a0,a0,-1706 # 80008380 <etext+0x380>
    80002a32:	e25fd0ef          	jal	80000856 <panic>
  if (which_dev == 2 && myproc() != 0)
    80002a36:	f35fe0ef          	jal	8000196a <myproc>
    80002a3a:	d555                	beqz	a0,800029e6 <kerneltrap+0x36>
    yield();
    80002a3c:	d46ff0ef          	jal	80001f82 <yield>
    80002a40:	b75d                	j	800029e6 <kerneltrap+0x36>

0000000080002a42 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002a42:	1101                	addi	sp,sp,-32
    80002a44:	ec06                	sd	ra,24(sp)
    80002a46:	e822                	sd	s0,16(sp)
    80002a48:	e426                	sd	s1,8(sp)
    80002a4a:	1000                	addi	s0,sp,32
    80002a4c:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002a4e:	f1dfe0ef          	jal	8000196a <myproc>
  switch (n) {
    80002a52:	4795                	li	a5,5
    80002a54:	0497e163          	bltu	a5,s1,80002a96 <argraw+0x54>
    80002a58:	048a                	slli	s1,s1,0x2
    80002a5a:	00006717          	auipc	a4,0x6
    80002a5e:	d4e70713          	addi	a4,a4,-690 # 800087a8 <states.0+0x38>
    80002a62:	94ba                	add	s1,s1,a4
    80002a64:	409c                	lw	a5,0(s1)
    80002a66:	97ba                	add	a5,a5,a4
    80002a68:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002a6a:	6d3c                	ld	a5,88(a0)
    80002a6c:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002a6e:	60e2                	ld	ra,24(sp)
    80002a70:	6442                	ld	s0,16(sp)
    80002a72:	64a2                	ld	s1,8(sp)
    80002a74:	6105                	addi	sp,sp,32
    80002a76:	8082                	ret
    return p->trapframe->a1;
    80002a78:	6d3c                	ld	a5,88(a0)
    80002a7a:	7fa8                	ld	a0,120(a5)
    80002a7c:	bfcd                	j	80002a6e <argraw+0x2c>
    return p->trapframe->a2;
    80002a7e:	6d3c                	ld	a5,88(a0)
    80002a80:	63c8                	ld	a0,128(a5)
    80002a82:	b7f5                	j	80002a6e <argraw+0x2c>
    return p->trapframe->a3;
    80002a84:	6d3c                	ld	a5,88(a0)
    80002a86:	67c8                	ld	a0,136(a5)
    80002a88:	b7dd                	j	80002a6e <argraw+0x2c>
    return p->trapframe->a4;
    80002a8a:	6d3c                	ld	a5,88(a0)
    80002a8c:	6bc8                	ld	a0,144(a5)
    80002a8e:	b7c5                	j	80002a6e <argraw+0x2c>
    return p->trapframe->a5;
    80002a90:	6d3c                	ld	a5,88(a0)
    80002a92:	6fc8                	ld	a0,152(a5)
    80002a94:	bfe9                	j	80002a6e <argraw+0x2c>
  panic("argraw");
    80002a96:	00006517          	auipc	a0,0x6
    80002a9a:	8fa50513          	addi	a0,a0,-1798 # 80008390 <etext+0x390>
    80002a9e:	db9fd0ef          	jal	80000856 <panic>

0000000080002aa2 <fetchaddr>:
{
    80002aa2:	1101                	addi	sp,sp,-32
    80002aa4:	ec06                	sd	ra,24(sp)
    80002aa6:	e822                	sd	s0,16(sp)
    80002aa8:	e426                	sd	s1,8(sp)
    80002aaa:	e04a                	sd	s2,0(sp)
    80002aac:	1000                	addi	s0,sp,32
    80002aae:	84aa                	mv	s1,a0
    80002ab0:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002ab2:	eb9fe0ef          	jal	8000196a <myproc>
  if (addr >= p->sz ||
    80002ab6:	652c                	ld	a1,72(a0)
    80002ab8:	02b4f663          	bgeu	s1,a1,80002ae4 <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002abc:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80002ac0:	02f5e463          	bltu	a1,a5,80002ae8 <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002ac4:	4721                	li	a4,8
    80002ac6:	86a6                	mv	a3,s1
    80002ac8:	864a                	mv	a2,s2
    80002aca:	6928                	ld	a0,80(a0)
    80002acc:	ba7fe0ef          	jal	80001672 <copyin>
    80002ad0:	00a03533          	snez	a0,a0
    80002ad4:	40a0053b          	negw	a0,a0
}
    80002ad8:	60e2                	ld	ra,24(sp)
    80002ada:	6442                	ld	s0,16(sp)
    80002adc:	64a2                	ld	s1,8(sp)
    80002ade:	6902                	ld	s2,0(sp)
    80002ae0:	6105                	addi	sp,sp,32
    80002ae2:	8082                	ret
    return -1;
    80002ae4:	557d                	li	a0,-1
    80002ae6:	bfcd                	j	80002ad8 <fetchaddr+0x36>
    80002ae8:	557d                	li	a0,-1
    80002aea:	b7fd                	j	80002ad8 <fetchaddr+0x36>

0000000080002aec <fetchstr>:
{
    80002aec:	7179                	addi	sp,sp,-48
    80002aee:	f406                	sd	ra,40(sp)
    80002af0:	f022                	sd	s0,32(sp)
    80002af2:	ec26                	sd	s1,24(sp)
    80002af4:	e84a                	sd	s2,16(sp)
    80002af6:	e44e                	sd	s3,8(sp)
    80002af8:	1800                	addi	s0,sp,48
    80002afa:	89aa                	mv	s3,a0
    80002afc:	84ae                	mv	s1,a1
    80002afe:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002b00:	e6bfe0ef          	jal	8000196a <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80002b04:	874a                	mv	a4,s2
    80002b06:	86ce                	mv	a3,s3
    80002b08:	8626                	mv	a2,s1
    80002b0a:	652c                	ld	a1,72(a0)
    80002b0c:	6928                	ld	a0,80(a0)
    80002b0e:	c01fe0ef          	jal	8000170e <copyinstr>
    80002b12:	00054c63          	bltz	a0,80002b2a <fetchstr+0x3e>
  return strlen(buf);
    80002b16:	8526                	mv	a0,s1
    80002b18:	b7cfe0ef          	jal	80000e94 <strlen>
}
    80002b1c:	70a2                	ld	ra,40(sp)
    80002b1e:	7402                	ld	s0,32(sp)
    80002b20:	64e2                	ld	s1,24(sp)
    80002b22:	6942                	ld	s2,16(sp)
    80002b24:	69a2                	ld	s3,8(sp)
    80002b26:	6145                	addi	sp,sp,48
    80002b28:	8082                	ret
    return -1;
    80002b2a:	557d                	li	a0,-1
    80002b2c:	bfc5                	j	80002b1c <fetchstr+0x30>

0000000080002b2e <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002b2e:	1101                	addi	sp,sp,-32
    80002b30:	ec06                	sd	ra,24(sp)
    80002b32:	e822                	sd	s0,16(sp)
    80002b34:	e426                	sd	s1,8(sp)
    80002b36:	1000                	addi	s0,sp,32
    80002b38:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b3a:	f09ff0ef          	jal	80002a42 <argraw>
    80002b3e:	c088                	sw	a0,0(s1)
}
    80002b40:	60e2                	ld	ra,24(sp)
    80002b42:	6442                	ld	s0,16(sp)
    80002b44:	64a2                	ld	s1,8(sp)
    80002b46:	6105                	addi	sp,sp,32
    80002b48:	8082                	ret

0000000080002b4a <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002b4a:	1101                	addi	sp,sp,-32
    80002b4c:	ec06                	sd	ra,24(sp)
    80002b4e:	e822                	sd	s0,16(sp)
    80002b50:	e426                	sd	s1,8(sp)
    80002b52:	1000                	addi	s0,sp,32
    80002b54:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b56:	eedff0ef          	jal	80002a42 <argraw>
    80002b5a:	e088                	sd	a0,0(s1)
}
    80002b5c:	60e2                	ld	ra,24(sp)
    80002b5e:	6442                	ld	s0,16(sp)
    80002b60:	64a2                	ld	s1,8(sp)
    80002b62:	6105                	addi	sp,sp,32
    80002b64:	8082                	ret

0000000080002b66 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002b66:	1101                	addi	sp,sp,-32
    80002b68:	ec06                	sd	ra,24(sp)
    80002b6a:	e822                	sd	s0,16(sp)
    80002b6c:	e426                	sd	s1,8(sp)
    80002b6e:	e04a                	sd	s2,0(sp)
    80002b70:	1000                	addi	s0,sp,32
    80002b72:	892e                	mv	s2,a1
    80002b74:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002b76:	ecdff0ef          	jal	80002a42 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002b7a:	8626                	mv	a2,s1
    80002b7c:	85ca                	mv	a1,s2
    80002b7e:	f6fff0ef          	jal	80002aec <fetchstr>
}
    80002b82:	60e2                	ld	ra,24(sp)
    80002b84:	6442                	ld	s0,16(sp)
    80002b86:	64a2                	ld	s1,8(sp)
    80002b88:	6902                	ld	s2,0(sp)
    80002b8a:	6105                	addi	sp,sp,32
    80002b8c:	8082                	ret

0000000080002b8e <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80002b8e:	1101                	addi	sp,sp,-32
    80002b90:	ec06                	sd	ra,24(sp)
    80002b92:	e822                	sd	s0,16(sp)
    80002b94:	e426                	sd	s1,8(sp)
    80002b96:	e04a                	sd	s2,0(sp)
    80002b98:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002b9a:	dd1fe0ef          	jal	8000196a <myproc>
    80002b9e:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002ba0:	05853903          	ld	s2,88(a0)
    80002ba4:	0a893783          	ld	a5,168(s2)
    80002ba8:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002bac:	37fd                	addiw	a5,a5,-1
    80002bae:	477d                	li	a4,31
    80002bb0:	00f76f63          	bltu	a4,a5,80002bce <syscall+0x40>
    80002bb4:	00369713          	slli	a4,a3,0x3
    80002bb8:	00006797          	auipc	a5,0x6
    80002bbc:	c0878793          	addi	a5,a5,-1016 # 800087c0 <syscalls>
    80002bc0:	97ba                	add	a5,a5,a4
    80002bc2:	639c                	ld	a5,0(a5)
    80002bc4:	c789                	beqz	a5,80002bce <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002bc6:	9782                	jalr	a5
    80002bc8:	06a93823          	sd	a0,112(s2)
    80002bcc:	a829                	j	80002be6 <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80002bce:	15848613          	addi	a2,s1,344
    80002bd2:	58cc                	lw	a1,52(s1)
    80002bd4:	00005517          	auipc	a0,0x5
    80002bd8:	7c450513          	addi	a0,a0,1988 # 80008398 <etext+0x398>
    80002bdc:	951fd0ef          	jal	8000052c <printk>
    p->trapframe->a0 = -1;
    80002be0:	6cbc                	ld	a5,88(s1)
    80002be2:	577d                	li	a4,-1
    80002be4:	fbb8                	sd	a4,112(a5)
  }
}
    80002be6:	60e2                	ld	ra,24(sp)
    80002be8:	6442                	ld	s0,16(sp)
    80002bea:	64a2                	ld	s1,8(sp)
    80002bec:	6902                	ld	s2,0(sp)
    80002bee:	6105                	addi	sp,sp,32
    80002bf0:	8082                	ret

0000000080002bf2 <sys_exit>:
#include "klog.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002bf2:	1101                	addi	sp,sp,-32
    80002bf4:	ec06                	sd	ra,24(sp)
    80002bf6:	e822                	sd	s0,16(sp)
    80002bf8:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002bfa:	fec40593          	addi	a1,s0,-20
    80002bfe:	4501                	li	a0,0
    80002c00:	f2fff0ef          	jal	80002b2e <argint>
  kexit(n);
    80002c04:	fec42503          	lw	a0,-20(s0)
    80002c08:	d00ff0ef          	jal	80002108 <kexit>
  return 0; // not reached
}
    80002c0c:	4501                	li	a0,0
    80002c0e:	60e2                	ld	ra,24(sp)
    80002c10:	6442                	ld	s0,16(sp)
    80002c12:	6105                	addi	sp,sp,32
    80002c14:	8082                	ret

0000000080002c16 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002c16:	1141                	addi	sp,sp,-16
    80002c18:	e406                	sd	ra,8(sp)
    80002c1a:	e022                	sd	s0,0(sp)
    80002c1c:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002c1e:	d4dfe0ef          	jal	8000196a <myproc>
}
    80002c22:	5948                	lw	a0,52(a0)
    80002c24:	60a2                	ld	ra,8(sp)
    80002c26:	6402                	ld	s0,0(sp)
    80002c28:	0141                	addi	sp,sp,16
    80002c2a:	8082                	ret

0000000080002c2c <sys_fork>:

uint64
sys_fork(void)
{
    80002c2c:	1141                	addi	sp,sp,-16
    80002c2e:	e406                	sd	ra,8(sp)
    80002c30:	e022                	sd	s0,0(sp)
    80002c32:	0800                	addi	s0,sp,16
  return kfork();
    80002c34:	8c8ff0ef          	jal	80001cfc <kfork>
}
    80002c38:	60a2                	ld	ra,8(sp)
    80002c3a:	6402                	ld	s0,0(sp)
    80002c3c:	0141                	addi	sp,sp,16
    80002c3e:	8082                	ret

0000000080002c40 <sys_wait>:

uint64
sys_wait(void)
{
    80002c40:	1101                	addi	sp,sp,-32
    80002c42:	ec06                	sd	ra,24(sp)
    80002c44:	e822                	sd	s0,16(sp)
    80002c46:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002c48:	fe840593          	addi	a1,s0,-24
    80002c4c:	4501                	li	a0,0
    80002c4e:	efdff0ef          	jal	80002b4a <argaddr>
  return kwait(p);
    80002c52:	fe843503          	ld	a0,-24(s0)
    80002c56:	e2eff0ef          	jal	80002284 <kwait>
}
    80002c5a:	60e2                	ld	ra,24(sp)
    80002c5c:	6442                	ld	s0,16(sp)
    80002c5e:	6105                	addi	sp,sp,32
    80002c60:	8082                	ret

0000000080002c62 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002c62:	7179                	addi	sp,sp,-48
    80002c64:	f406                	sd	ra,40(sp)
    80002c66:	f022                	sd	s0,32(sp)
    80002c68:	ec26                	sd	s1,24(sp)
    80002c6a:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002c6c:	fd840593          	addi	a1,s0,-40
    80002c70:	4501                	li	a0,0
    80002c72:	ebdff0ef          	jal	80002b2e <argint>
  argint(1, &t);
    80002c76:	fdc40593          	addi	a1,s0,-36
    80002c7a:	4505                	li	a0,1
    80002c7c:	eb3ff0ef          	jal	80002b2e <argint>
  addr = myproc()->sz;
    80002c80:	cebfe0ef          	jal	8000196a <myproc>
    80002c84:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002c86:	fdc42703          	lw	a4,-36(s0)
    80002c8a:	4785                	li	a5,1
    80002c8c:	02f70763          	beq	a4,a5,80002cba <sys_sbrk+0x58>
    80002c90:	fd842783          	lw	a5,-40(s0)
    80002c94:	0207c363          	bltz	a5,80002cba <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002c98:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80002c9a:	02000737          	lui	a4,0x2000
    80002c9e:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002ca0:	0736                	slli	a4,a4,0xd
    80002ca2:	02f76a63          	bltu	a4,a5,80002cd6 <sys_sbrk+0x74>
    80002ca6:	0297e863          	bltu	a5,s1,80002cd6 <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002caa:	cc1fe0ef          	jal	8000196a <myproc>
    80002cae:	fd842703          	lw	a4,-40(s0)
    80002cb2:	653c                	ld	a5,72(a0)
    80002cb4:	97ba                	add	a5,a5,a4
    80002cb6:	e53c                	sd	a5,72(a0)
    80002cb8:	a039                	j	80002cc6 <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80002cba:	fd842503          	lw	a0,-40(s0)
    80002cbe:	fddfe0ef          	jal	80001c9a <growproc>
    80002cc2:	00054863          	bltz	a0,80002cd2 <sys_sbrk+0x70>
  }
  return addr;
}
    80002cc6:	8526                	mv	a0,s1
    80002cc8:	70a2                	ld	ra,40(sp)
    80002cca:	7402                	ld	s0,32(sp)
    80002ccc:	64e2                	ld	s1,24(sp)
    80002cce:	6145                	addi	sp,sp,48
    80002cd0:	8082                	ret
      return -1;
    80002cd2:	54fd                	li	s1,-1
    80002cd4:	bfcd                	j	80002cc6 <sys_sbrk+0x64>
      return -1;
    80002cd6:	54fd                	li	s1,-1
    80002cd8:	b7fd                	j	80002cc6 <sys_sbrk+0x64>

0000000080002cda <sys_pause>:

uint64
sys_pause(void)
{
    80002cda:	7139                	addi	sp,sp,-64
    80002cdc:	fc06                	sd	ra,56(sp)
    80002cde:	f822                	sd	s0,48(sp)
    80002ce0:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002ce2:	fcc40593          	addi	a1,s0,-52
    80002ce6:	4501                	li	a0,0
    80002ce8:	e47ff0ef          	jal	80002b2e <argint>
  if (n < 0)
    80002cec:	fcc42783          	lw	a5,-52(s0)
    80002cf0:	0807c063          	bltz	a5,80002d70 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002cf4:	00018517          	auipc	a0,0x18
    80002cf8:	d9450513          	addi	a0,a0,-620 # 8001aa88 <tickslock>
    80002cfc:	f4ffd0ef          	jal	80000c4a <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80002d00:	fcc42783          	lw	a5,-52(s0)
    80002d04:	cbb9                	beqz	a5,80002d5a <sys_pause+0x80>
    80002d06:	f426                	sd	s1,40(sp)
    80002d08:	f04a                	sd	s2,32(sp)
    80002d0a:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002d0c:	00009997          	auipc	s3,0x9
    80002d10:	c4c9a983          	lw	s3,-948(s3) # 8000b958 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002d14:	00009917          	auipc	s2,0x9
    80002d18:	c4490913          	addi	s2,s2,-956 # 8000b958 <ticks>
    release(&tickslock);
    80002d1c:	00018497          	auipc	s1,0x18
    80002d20:	d6c48493          	addi	s1,s1,-660 # 8001aa88 <tickslock>
    if (killed(myproc())) {
    80002d24:	c47fe0ef          	jal	8000196a <myproc>
    80002d28:	d32ff0ef          	jal	8000225a <killed>
    80002d2c:	e529                	bnez	a0,80002d76 <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002d2e:	854a                	mv	a0,s2
    80002d30:	ab0ff0ef          	jal	80001fe0 <sleep_prepare>
    release(&tickslock);
    80002d34:	8526                	mv	a0,s1
    80002d36:	f9dfd0ef          	jal	80000cd2 <release>
    sleep();
    80002d3a:	ae2ff0ef          	jal	8000201c <sleep>
    acquire(&tickslock);
    80002d3e:	8526                	mv	a0,s1
    80002d40:	f0bfd0ef          	jal	80000c4a <acquire>
  while (ticks - ticks0 < n) {
    80002d44:	00092783          	lw	a5,0(s2)
    80002d48:	413787bb          	subw	a5,a5,s3
    80002d4c:	fcc42703          	lw	a4,-52(s0)
    80002d50:	fce7eae3          	bltu	a5,a4,80002d24 <sys_pause+0x4a>
    80002d54:	74a2                	ld	s1,40(sp)
    80002d56:	7902                	ld	s2,32(sp)
    80002d58:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002d5a:	00018517          	auipc	a0,0x18
    80002d5e:	d2e50513          	addi	a0,a0,-722 # 8001aa88 <tickslock>
    80002d62:	f71fd0ef          	jal	80000cd2 <release>
  return 0;
    80002d66:	4501                	li	a0,0
}
    80002d68:	70e2                	ld	ra,56(sp)
    80002d6a:	7442                	ld	s0,48(sp)
    80002d6c:	6121                	addi	sp,sp,64
    80002d6e:	8082                	ret
    n = 0;
    80002d70:	fc042623          	sw	zero,-52(s0)
    80002d74:	b741                	j	80002cf4 <sys_pause+0x1a>
      release(&tickslock);
    80002d76:	00018517          	auipc	a0,0x18
    80002d7a:	d1250513          	addi	a0,a0,-750 # 8001aa88 <tickslock>
    80002d7e:	f55fd0ef          	jal	80000cd2 <release>
      return -1;
    80002d82:	557d                	li	a0,-1
    80002d84:	74a2                	ld	s1,40(sp)
    80002d86:	7902                	ld	s2,32(sp)
    80002d88:	69e2                	ld	s3,24(sp)
    80002d8a:	bff9                	j	80002d68 <sys_pause+0x8e>

0000000080002d8c <sys_kill>:

uint64
sys_kill(void)
{
    80002d8c:	1101                	addi	sp,sp,-32
    80002d8e:	ec06                	sd	ra,24(sp)
    80002d90:	e822                	sd	s0,16(sp)
    80002d92:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002d94:	fec40593          	addi	a1,s0,-20
    80002d98:	4501                	li	a0,0
    80002d9a:	d95ff0ef          	jal	80002b2e <argint>
  return kkill(pid);
    80002d9e:	fec42503          	lw	a0,-20(s0)
    80002da2:	c12ff0ef          	jal	800021b4 <kkill>
}
    80002da6:	60e2                	ld	ra,24(sp)
    80002da8:	6442                	ld	s0,16(sp)
    80002daa:	6105                	addi	sp,sp,32
    80002dac:	8082                	ret

0000000080002dae <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002dae:	1101                	addi	sp,sp,-32
    80002db0:	ec06                	sd	ra,24(sp)
    80002db2:	e822                	sd	s0,16(sp)
    80002db4:	e426                	sd	s1,8(sp)
    80002db6:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002db8:	00018517          	auipc	a0,0x18
    80002dbc:	cd050513          	addi	a0,a0,-816 # 8001aa88 <tickslock>
    80002dc0:	e8bfd0ef          	jal	80000c4a <acquire>
  xticks = ticks;
    80002dc4:	00009797          	auipc	a5,0x9
    80002dc8:	b947a783          	lw	a5,-1132(a5) # 8000b958 <ticks>
    80002dcc:	84be                	mv	s1,a5
  release(&tickslock);
    80002dce:	00018517          	auipc	a0,0x18
    80002dd2:	cba50513          	addi	a0,a0,-838 # 8001aa88 <tickslock>
    80002dd6:	efdfd0ef          	jal	80000cd2 <release>
  return xticks;
}
    80002dda:	02049513          	slli	a0,s1,0x20
    80002dde:	9101                	srli	a0,a0,0x20
    80002de0:	60e2                	ld	ra,24(sp)
    80002de2:	6442                	ld	s0,16(sp)
    80002de4:	64a2                	ld	s1,8(sp)
    80002de6:	6105                	addi	sp,sp,32
    80002de8:	8082                	ret

0000000080002dea <sys_pause_proc>:

/* MODULE 1: Process Pause/Resume */
uint64
sys_pause_proc(void)
{
    80002dea:	1101                	addi	sp,sp,-32
    80002dec:	ec06                	sd	ra,24(sp)
    80002dee:	e822                	sd	s0,16(sp)
    80002df0:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002df2:	fec40593          	addi	a1,s0,-20
    80002df6:	4501                	li	a0,0
    80002df8:	d37ff0ef          	jal	80002b2e <argint>
  return kpause_proc(pid);
    80002dfc:	fec42503          	lw	a0,-20(s0)
    80002e00:	ecaff0ef          	jal	800024ca <kpause_proc>
}
    80002e04:	60e2                	ld	ra,24(sp)
    80002e06:	6442                	ld	s0,16(sp)
    80002e08:	6105                	addi	sp,sp,32
    80002e0a:	8082                	ret

0000000080002e0c <sys_resume_proc>:

uint64
sys_resume_proc(void)
{
    80002e0c:	1101                	addi	sp,sp,-32
    80002e0e:	ec06                	sd	ra,24(sp)
    80002e10:	e822                	sd	s0,16(sp)
    80002e12:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002e14:	fec40593          	addi	a1,s0,-20
    80002e18:	4501                	li	a0,0
    80002e1a:	d15ff0ef          	jal	80002b2e <argint>
  return kresume_proc(pid);
    80002e1e:	fec42503          	lw	a0,-20(s0)
    80002e22:	815ff0ef          	jal	80002636 <kresume_proc>
}
    80002e26:	60e2                	ld	ra,24(sp)
    80002e28:	6442                	ld	s0,16(sp)
    80002e2a:	6105                	addi	sp,sp,32
    80002e2c:	8082                	ret

0000000080002e2e <sys_shmget>:

/* MODULE 2: Shared Memory */
uint64
sys_shmget(void)
{
    80002e2e:	1101                	addi	sp,sp,-32
    80002e30:	ec06                	sd	ra,24(sp)
    80002e32:	e822                	sd	s0,16(sp)
    80002e34:	1000                	addi	s0,sp,32
  int key, size;
  argint(0, &key);
    80002e36:	fec40593          	addi	a1,s0,-20
    80002e3a:	4501                	li	a0,0
    80002e3c:	cf3ff0ef          	jal	80002b2e <argint>
  argint(1, &size);
    80002e40:	fe840593          	addi	a1,s0,-24
    80002e44:	4505                	li	a0,1
    80002e46:	ce9ff0ef          	jal	80002b2e <argint>
  return kshmget(key, size);
    80002e4a:	fe842583          	lw	a1,-24(s0)
    80002e4e:	fec42503          	lw	a0,-20(s0)
    80002e52:	554030ef          	jal	800063a6 <kshmget>
}
    80002e56:	60e2                	ld	ra,24(sp)
    80002e58:	6442                	ld	s0,16(sp)
    80002e5a:	6105                	addi	sp,sp,32
    80002e5c:	8082                	ret

0000000080002e5e <sys_shmat>:

uint64
sys_shmat(void)
{
    80002e5e:	1101                	addi	sp,sp,-32
    80002e60:	ec06                	sd	ra,24(sp)
    80002e62:	e822                	sd	s0,16(sp)
    80002e64:	1000                	addi	s0,sp,32
  int shmid;
  argint(0, &shmid);
    80002e66:	fec40593          	addi	a1,s0,-20
    80002e6a:	4501                	li	a0,0
    80002e6c:	cc3ff0ef          	jal	80002b2e <argint>
  return kshmat(shmid);
    80002e70:	fec42503          	lw	a0,-20(s0)
    80002e74:	65c030ef          	jal	800064d0 <kshmat>
}
    80002e78:	60e2                	ld	ra,24(sp)
    80002e7a:	6442                	ld	s0,16(sp)
    80002e7c:	6105                	addi	sp,sp,32
    80002e7e:	8082                	ret

0000000080002e80 <sys_shmdt>:

uint64
sys_shmdt(void)
{
    80002e80:	1101                	addi	sp,sp,-32
    80002e82:	ec06                	sd	ra,24(sp)
    80002e84:	e822                	sd	s0,16(sp)
    80002e86:	1000                	addi	s0,sp,32
  uint64 addr;
  argaddr(0, &addr);
    80002e88:	fe840593          	addi	a1,s0,-24
    80002e8c:	4501                	li	a0,0
    80002e8e:	cbdff0ef          	jal	80002b4a <argaddr>
  return kshmdt(addr);
    80002e92:	fe843503          	ld	a0,-24(s0)
    80002e96:	776030ef          	jal	8000660c <kshmdt>
}
    80002e9a:	60e2                	ld	ra,24(sp)
    80002e9c:	6442                	ld	s0,16(sp)
    80002e9e:	6105                	addi	sp,sp,32
    80002ea0:	8082                	ret

0000000080002ea2 <sys_klog>:

/* MODULE 4: Kernel Log Buffer (dmesg) */
uint64
sys_klog(void)
{
    80002ea2:	1101                	addi	sp,sp,-32
    80002ea4:	ec06                	sd	ra,24(sp)
    80002ea6:	e822                	sd	s0,16(sp)
    80002ea8:	1000                	addi	s0,sp,32
  uint64 ubuf;
  int size;

  argaddr(0, &ubuf);
    80002eaa:	fe840593          	addi	a1,s0,-24
    80002eae:	4501                	li	a0,0
    80002eb0:	c9bff0ef          	jal	80002b4a <argaddr>
  argint(1, &size);
    80002eb4:	fe440593          	addi	a1,s0,-28
    80002eb8:	4505                	li	a0,1
    80002eba:	c75ff0ef          	jal	80002b2e <argint>

  return klog_to_user(ubuf, size);
    80002ebe:	fe442583          	lw	a1,-28(s0)
    80002ec2:	fe843503          	ld	a0,-24(s0)
    80002ec6:	2c9030ef          	jal	8000698e <klog_to_user>
}
    80002eca:	60e2                	ld	ra,24(sp)
    80002ecc:	6442                	ld	s0,16(sp)
    80002ece:	6105                	addi	sp,sp,32
    80002ed0:	8082                	ret

0000000080002ed2 <sys_getuid>:

/* MODULE 5: User IDs and File Permissions */
uint64
sys_getuid(void)
{
    80002ed2:	1141                	addi	sp,sp,-16
    80002ed4:	e406                	sd	ra,8(sp)
    80002ed6:	e022                	sd	s0,0(sp)
    80002ed8:	0800                	addi	s0,sp,16
  return myproc()->uid;
    80002eda:	a91fe0ef          	jal	8000196a <myproc>
}
    80002ede:	1a852503          	lw	a0,424(a0)
    80002ee2:	60a2                	ld	ra,8(sp)
    80002ee4:	6402                	ld	s0,0(sp)
    80002ee6:	0141                	addi	sp,sp,16
    80002ee8:	8082                	ret

0000000080002eea <sys_setuid>:

uint64
sys_setuid(void)
{
    80002eea:	1101                	addi	sp,sp,-32
    80002eec:	ec06                	sd	ra,24(sp)
    80002eee:	e822                	sd	s0,16(sp)
    80002ef0:	1000                	addi	s0,sp,32
  int uid;
  argint(0, &uid);
    80002ef2:	fec40593          	addi	a1,s0,-20
    80002ef6:	4501                	li	a0,0
    80002ef8:	c37ff0ef          	jal	80002b2e <argint>

  if (uid < 0)
    80002efc:	fec42783          	lw	a5,-20(s0)
    return -1;
    80002f00:	557d                	li	a0,-1
  if (uid < 0)
    80002f02:	0007ce63          	bltz	a5,80002f1e <sys_setuid+0x34>

  struct proc *p = myproc();
    80002f06:	a65fe0ef          	jal	8000196a <myproc>

  // Root (UID 0) can change to any valid non-negative UID
  if (p->uid == 0) {
    80002f0a:	1a852783          	lw	a5,424(a0)
    80002f0e:	cf81                	beqz	a5,80002f26 <sys_setuid+0x3c>
    p->uid = uid;
    return 0;
  }

  // Non-root can only set to current UID (no-op success)
  if (p->uid == uid)
    80002f10:	fec42503          	lw	a0,-20(s0)
    80002f14:	8d1d                	sub	a0,a0,a5
    80002f16:	00a03533          	snez	a0,a0
    80002f1a:	40a00533          	neg	a0,a0
    return 0;

  // Non-root denied assuming another UID
  return -1;
}
    80002f1e:	60e2                	ld	ra,24(sp)
    80002f20:	6442                	ld	s0,16(sp)
    80002f22:	6105                	addi	sp,sp,32
    80002f24:	8082                	ret
    p->uid = uid;
    80002f26:	fec42783          	lw	a5,-20(s0)
    80002f2a:	1af52423          	sw	a5,424(a0)
    return 0;
    80002f2e:	4501                	li	a0,0
    80002f30:	b7fd                	j	80002f1e <sys_setuid+0x34>

0000000080002f32 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002f32:	7179                	addi	sp,sp,-48
    80002f34:	f406                	sd	ra,40(sp)
    80002f36:	f022                	sd	s0,32(sp)
    80002f38:	ec26                	sd	s1,24(sp)
    80002f3a:	e84a                	sd	s2,16(sp)
    80002f3c:	e44e                	sd	s3,8(sp)
    80002f3e:	e052                	sd	s4,0(sp)
    80002f40:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002f42:	00005597          	auipc	a1,0x5
    80002f46:	47658593          	addi	a1,a1,1142 # 800083b8 <etext+0x3b8>
    80002f4a:	00018517          	auipc	a0,0x18
    80002f4e:	b5650513          	addi	a0,a0,-1194 # 8001aaa0 <bcache>
    80002f52:	c79fd0ef          	jal	80000bca <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002f56:	00020797          	auipc	a5,0x20
    80002f5a:	b4a78793          	addi	a5,a5,-1206 # 80022aa0 <bcache+0x8000>
    80002f5e:	00020717          	auipc	a4,0x20
    80002f62:	daa70713          	addi	a4,a4,-598 # 80022d08 <bcache+0x8268>
    80002f66:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002f6a:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002f6e:	00018497          	auipc	s1,0x18
    80002f72:	b4a48493          	addi	s1,s1,-1206 # 8001aab8 <bcache+0x18>
    b->next = bcache.head.next;
    80002f76:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002f78:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002f7a:	00005a17          	auipc	s4,0x5
    80002f7e:	446a0a13          	addi	s4,s4,1094 # 800083c0 <etext+0x3c0>
    b->next = bcache.head.next;
    80002f82:	2b893783          	ld	a5,696(s2)
    80002f86:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002f88:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002f8c:	85d2                	mv	a1,s4
    80002f8e:	01048513          	addi	a0,s1,16
    80002f92:	4a4010ef          	jal	80004436 <initsleeplock>
    bcache.head.next->prev = b;
    80002f96:	2b893783          	ld	a5,696(s2)
    80002f9a:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002f9c:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002fa0:	45848493          	addi	s1,s1,1112
    80002fa4:	fd349fe3          	bne	s1,s3,80002f82 <binit+0x50>
  }
}
    80002fa8:	70a2                	ld	ra,40(sp)
    80002faa:	7402                	ld	s0,32(sp)
    80002fac:	64e2                	ld	s1,24(sp)
    80002fae:	6942                	ld	s2,16(sp)
    80002fb0:	69a2                	ld	s3,8(sp)
    80002fb2:	6a02                	ld	s4,0(sp)
    80002fb4:	6145                	addi	sp,sp,48
    80002fb6:	8082                	ret

0000000080002fb8 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002fb8:	7179                	addi	sp,sp,-48
    80002fba:	f406                	sd	ra,40(sp)
    80002fbc:	f022                	sd	s0,32(sp)
    80002fbe:	ec26                	sd	s1,24(sp)
    80002fc0:	e84a                	sd	s2,16(sp)
    80002fc2:	e44e                	sd	s3,8(sp)
    80002fc4:	1800                	addi	s0,sp,48
    80002fc6:	892a                	mv	s2,a0
    80002fc8:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002fca:	00018517          	auipc	a0,0x18
    80002fce:	ad650513          	addi	a0,a0,-1322 # 8001aaa0 <bcache>
    80002fd2:	c79fd0ef          	jal	80000c4a <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002fd6:	00020497          	auipc	s1,0x20
    80002fda:	d824b483          	ld	s1,-638(s1) # 80022d58 <bcache+0x82b8>
    80002fde:	00020797          	auipc	a5,0x20
    80002fe2:	d2a78793          	addi	a5,a5,-726 # 80022d08 <bcache+0x8268>
    80002fe6:	02f48b63          	beq	s1,a5,8000301c <bread+0x64>
    80002fea:	873e                	mv	a4,a5
    80002fec:	a021                	j	80002ff4 <bread+0x3c>
    80002fee:	68a4                	ld	s1,80(s1)
    80002ff0:	02e48663          	beq	s1,a4,8000301c <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80002ff4:	449c                	lw	a5,8(s1)
    80002ff6:	ff279ce3          	bne	a5,s2,80002fee <bread+0x36>
    80002ffa:	44dc                	lw	a5,12(s1)
    80002ffc:	ff3799e3          	bne	a5,s3,80002fee <bread+0x36>
      b->refcnt++;
    80003000:	40bc                	lw	a5,64(s1)
    80003002:	2785                	addiw	a5,a5,1
    80003004:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003006:	00018517          	auipc	a0,0x18
    8000300a:	a9a50513          	addi	a0,a0,-1382 # 8001aaa0 <bcache>
    8000300e:	cc5fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    80003012:	01048513          	addi	a0,s1,16
    80003016:	456010ef          	jal	8000446c <acquiresleep>
      return b;
    8000301a:	a889                	j	8000306c <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    8000301c:	00020497          	auipc	s1,0x20
    80003020:	d344b483          	ld	s1,-716(s1) # 80022d50 <bcache+0x82b0>
    80003024:	00020797          	auipc	a5,0x20
    80003028:	ce478793          	addi	a5,a5,-796 # 80022d08 <bcache+0x8268>
    8000302c:	00f48863          	beq	s1,a5,8000303c <bread+0x84>
    80003030:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80003032:	40bc                	lw	a5,64(s1)
    80003034:	cb91                	beqz	a5,80003048 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80003036:	64a4                	ld	s1,72(s1)
    80003038:	fee49de3          	bne	s1,a4,80003032 <bread+0x7a>
  panic("bget: no buffers");
    8000303c:	00005517          	auipc	a0,0x5
    80003040:	38c50513          	addi	a0,a0,908 # 800083c8 <etext+0x3c8>
    80003044:	813fd0ef          	jal	80000856 <panic>
      b->dev = dev;
    80003048:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    8000304c:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80003050:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80003054:	4785                	li	a5,1
    80003056:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003058:	00018517          	auipc	a0,0x18
    8000305c:	a4850513          	addi	a0,a0,-1464 # 8001aaa0 <bcache>
    80003060:	c73fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    80003064:	01048513          	addi	a0,s1,16
    80003068:	404010ef          	jal	8000446c <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    8000306c:	409c                	lw	a5,0(s1)
    8000306e:	cb89                	beqz	a5,80003080 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80003070:	8526                	mv	a0,s1
    80003072:	70a2                	ld	ra,40(sp)
    80003074:	7402                	ld	s0,32(sp)
    80003076:	64e2                	ld	s1,24(sp)
    80003078:	6942                	ld	s2,16(sp)
    8000307a:	69a2                	ld	s3,8(sp)
    8000307c:	6145                	addi	sp,sp,48
    8000307e:	8082                	ret
    virtio_disk_rw(b, 0);
    80003080:	4581                	li	a1,0
    80003082:	8526                	mv	a0,s1
    80003084:	7f3020ef          	jal	80006076 <virtio_disk_rw>
    b->valid = 1;
    80003088:	4785                	li	a5,1
    8000308a:	c09c                	sw	a5,0(s1)
  return b;
    8000308c:	b7d5                	j	80003070 <bread+0xb8>

000000008000308e <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    8000308e:	1101                	addi	sp,sp,-32
    80003090:	ec06                	sd	ra,24(sp)
    80003092:	e822                	sd	s0,16(sp)
    80003094:	e426                	sd	s1,8(sp)
    80003096:	1000                	addi	s0,sp,32
    80003098:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    8000309a:	0541                	addi	a0,a0,16
    8000309c:	45c010ef          	jal	800044f8 <holdingsleep>
    800030a0:	c911                	beqz	a0,800030b4 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    800030a2:	4585                	li	a1,1
    800030a4:	8526                	mv	a0,s1
    800030a6:	7d1020ef          	jal	80006076 <virtio_disk_rw>
}
    800030aa:	60e2                	ld	ra,24(sp)
    800030ac:	6442                	ld	s0,16(sp)
    800030ae:	64a2                	ld	s1,8(sp)
    800030b0:	6105                	addi	sp,sp,32
    800030b2:	8082                	ret
    panic("bwrite");
    800030b4:	00005517          	auipc	a0,0x5
    800030b8:	32c50513          	addi	a0,a0,812 # 800083e0 <etext+0x3e0>
    800030bc:	f9afd0ef          	jal	80000856 <panic>

00000000800030c0 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    800030c0:	1101                	addi	sp,sp,-32
    800030c2:	ec06                	sd	ra,24(sp)
    800030c4:	e822                	sd	s0,16(sp)
    800030c6:	e426                	sd	s1,8(sp)
    800030c8:	e04a                	sd	s2,0(sp)
    800030ca:	1000                	addi	s0,sp,32
    800030cc:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    800030ce:	01050913          	addi	s2,a0,16
    800030d2:	854a                	mv	a0,s2
    800030d4:	424010ef          	jal	800044f8 <holdingsleep>
    800030d8:	c125                	beqz	a0,80003138 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    800030da:	854a                	mv	a0,s2
    800030dc:	3e4010ef          	jal	800044c0 <releasesleep>

  acquire(&bcache.lock);
    800030e0:	00018517          	auipc	a0,0x18
    800030e4:	9c050513          	addi	a0,a0,-1600 # 8001aaa0 <bcache>
    800030e8:	b63fd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    800030ec:	40bc                	lw	a5,64(s1)
    800030ee:	37fd                	addiw	a5,a5,-1
    800030f0:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    800030f2:	e79d                	bnez	a5,80003120 <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    800030f4:	68b8                	ld	a4,80(s1)
    800030f6:	64bc                	ld	a5,72(s1)
    800030f8:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    800030fa:	68b8                	ld	a4,80(s1)
    800030fc:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    800030fe:	00020797          	auipc	a5,0x20
    80003102:	9a278793          	addi	a5,a5,-1630 # 80022aa0 <bcache+0x8000>
    80003106:	2b87b703          	ld	a4,696(a5)
    8000310a:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    8000310c:	00020717          	auipc	a4,0x20
    80003110:	bfc70713          	addi	a4,a4,-1028 # 80022d08 <bcache+0x8268>
    80003114:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003116:	2b87b703          	ld	a4,696(a5)
    8000311a:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    8000311c:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    80003120:	00018517          	auipc	a0,0x18
    80003124:	98050513          	addi	a0,a0,-1664 # 8001aaa0 <bcache>
    80003128:	babfd0ef          	jal	80000cd2 <release>
}
    8000312c:	60e2                	ld	ra,24(sp)
    8000312e:	6442                	ld	s0,16(sp)
    80003130:	64a2                	ld	s1,8(sp)
    80003132:	6902                	ld	s2,0(sp)
    80003134:	6105                	addi	sp,sp,32
    80003136:	8082                	ret
    panic("brelse");
    80003138:	00005517          	auipc	a0,0x5
    8000313c:	2b050513          	addi	a0,a0,688 # 800083e8 <etext+0x3e8>
    80003140:	f16fd0ef          	jal	80000856 <panic>

0000000080003144 <bpin>:

void
bpin(struct buf *b)
{
    80003144:	1101                	addi	sp,sp,-32
    80003146:	ec06                	sd	ra,24(sp)
    80003148:	e822                	sd	s0,16(sp)
    8000314a:	e426                	sd	s1,8(sp)
    8000314c:	1000                	addi	s0,sp,32
    8000314e:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003150:	00018517          	auipc	a0,0x18
    80003154:	95050513          	addi	a0,a0,-1712 # 8001aaa0 <bcache>
    80003158:	af3fd0ef          	jal	80000c4a <acquire>
  b->refcnt++;
    8000315c:	40bc                	lw	a5,64(s1)
    8000315e:	2785                	addiw	a5,a5,1
    80003160:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003162:	00018517          	auipc	a0,0x18
    80003166:	93e50513          	addi	a0,a0,-1730 # 8001aaa0 <bcache>
    8000316a:	b69fd0ef          	jal	80000cd2 <release>
}
    8000316e:	60e2                	ld	ra,24(sp)
    80003170:	6442                	ld	s0,16(sp)
    80003172:	64a2                	ld	s1,8(sp)
    80003174:	6105                	addi	sp,sp,32
    80003176:	8082                	ret

0000000080003178 <bunpin>:

void
bunpin(struct buf *b)
{
    80003178:	1101                	addi	sp,sp,-32
    8000317a:	ec06                	sd	ra,24(sp)
    8000317c:	e822                	sd	s0,16(sp)
    8000317e:	e426                	sd	s1,8(sp)
    80003180:	1000                	addi	s0,sp,32
    80003182:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003184:	00018517          	auipc	a0,0x18
    80003188:	91c50513          	addi	a0,a0,-1764 # 8001aaa0 <bcache>
    8000318c:	abffd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    80003190:	40bc                	lw	a5,64(s1)
    80003192:	37fd                	addiw	a5,a5,-1
    80003194:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003196:	00018517          	auipc	a0,0x18
    8000319a:	90a50513          	addi	a0,a0,-1782 # 8001aaa0 <bcache>
    8000319e:	b35fd0ef          	jal	80000cd2 <release>
}
    800031a2:	60e2                	ld	ra,24(sp)
    800031a4:	6442                	ld	s0,16(sp)
    800031a6:	64a2                	ld	s1,8(sp)
    800031a8:	6105                	addi	sp,sp,32
    800031aa:	8082                	ret

00000000800031ac <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    800031ac:	1101                	addi	sp,sp,-32
    800031ae:	ec06                	sd	ra,24(sp)
    800031b0:	e822                	sd	s0,16(sp)
    800031b2:	e426                	sd	s1,8(sp)
    800031b4:	e04a                	sd	s2,0(sp)
    800031b6:	1000                	addi	s0,sp,32
    800031b8:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    800031ba:	00d5d79b          	srliw	a5,a1,0xd
    800031be:	00020597          	auipc	a1,0x20
    800031c2:	fbe5a583          	lw	a1,-66(a1) # 8002317c <sb+0x1c>
    800031c6:	9dbd                	addw	a1,a1,a5
    800031c8:	df1ff0ef          	jal	80002fb8 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800031cc:	0074f713          	andi	a4,s1,7
    800031d0:	4785                	li	a5,1
    800031d2:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    800031d6:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    800031d8:	90d9                	srli	s1,s1,0x36
    800031da:	00950733          	add	a4,a0,s1
    800031de:	05874703          	lbu	a4,88(a4)
    800031e2:	00e7f6b3          	and	a3,a5,a4
    800031e6:	c29d                	beqz	a3,8000320c <bfree+0x60>
    800031e8:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    800031ea:	94aa                	add	s1,s1,a0
    800031ec:	fff7c793          	not	a5,a5
    800031f0:	8f7d                	and	a4,a4,a5
    800031f2:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    800031f6:	108010ef          	jal	800042fe <log_write>
  brelse(bp);
    800031fa:	854a                	mv	a0,s2
    800031fc:	ec5ff0ef          	jal	800030c0 <brelse>
}
    80003200:	60e2                	ld	ra,24(sp)
    80003202:	6442                	ld	s0,16(sp)
    80003204:	64a2                	ld	s1,8(sp)
    80003206:	6902                	ld	s2,0(sp)
    80003208:	6105                	addi	sp,sp,32
    8000320a:	8082                	ret
    panic("freeing free block");
    8000320c:	00005517          	auipc	a0,0x5
    80003210:	1e450513          	addi	a0,a0,484 # 800083f0 <etext+0x3f0>
    80003214:	e42fd0ef          	jal	80000856 <panic>

0000000080003218 <balloc>:
{
    80003218:	715d                	addi	sp,sp,-80
    8000321a:	e486                	sd	ra,72(sp)
    8000321c:	e0a2                	sd	s0,64(sp)
    8000321e:	fc26                	sd	s1,56(sp)
    80003220:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    80003222:	00020797          	auipc	a5,0x20
    80003226:	f427a783          	lw	a5,-190(a5) # 80023164 <sb+0x4>
    8000322a:	0e078263          	beqz	a5,8000330e <balloc+0xf6>
    8000322e:	f84a                	sd	s2,48(sp)
    80003230:	f44e                	sd	s3,40(sp)
    80003232:	f052                	sd	s4,32(sp)
    80003234:	ec56                	sd	s5,24(sp)
    80003236:	e85a                	sd	s6,16(sp)
    80003238:	e45e                	sd	s7,8(sp)
    8000323a:	e062                	sd	s8,0(sp)
    8000323c:	8baa                	mv	s7,a0
    8000323e:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003240:	00020b17          	auipc	s6,0x20
    80003244:	f20b0b13          	addi	s6,s6,-224 # 80023160 <sb>
      m = 1 << (bi % 8);
    80003248:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    8000324a:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    8000324c:	6c09                	lui	s8,0x2
    8000324e:	a09d                	j	800032b4 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    80003250:	97ca                	add	a5,a5,s2
    80003252:	8e55                	or	a2,a2,a3
    80003254:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80003258:	854a                	mv	a0,s2
    8000325a:	0a4010ef          	jal	800042fe <log_write>
        brelse(bp);
    8000325e:	854a                	mv	a0,s2
    80003260:	e61ff0ef          	jal	800030c0 <brelse>
  bp = bread(dev, bno);
    80003264:	85a6                	mv	a1,s1
    80003266:	855e                	mv	a0,s7
    80003268:	d51ff0ef          	jal	80002fb8 <bread>
    8000326c:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000326e:	40000613          	li	a2,1024
    80003272:	4581                	li	a1,0
    80003274:	05850513          	addi	a0,a0,88
    80003278:	a93fd0ef          	jal	80000d0a <memset>
  log_write(bp);
    8000327c:	854a                	mv	a0,s2
    8000327e:	080010ef          	jal	800042fe <log_write>
  brelse(bp);
    80003282:	854a                	mv	a0,s2
    80003284:	e3dff0ef          	jal	800030c0 <brelse>
}
    80003288:	7942                	ld	s2,48(sp)
    8000328a:	79a2                	ld	s3,40(sp)
    8000328c:	7a02                	ld	s4,32(sp)
    8000328e:	6ae2                	ld	s5,24(sp)
    80003290:	6b42                	ld	s6,16(sp)
    80003292:	6ba2                	ld	s7,8(sp)
    80003294:	6c02                	ld	s8,0(sp)
}
    80003296:	8526                	mv	a0,s1
    80003298:	60a6                	ld	ra,72(sp)
    8000329a:	6406                	ld	s0,64(sp)
    8000329c:	74e2                	ld	s1,56(sp)
    8000329e:	6161                	addi	sp,sp,80
    800032a0:	8082                	ret
    brelse(bp);
    800032a2:	854a                	mv	a0,s2
    800032a4:	e1dff0ef          	jal	800030c0 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    800032a8:	015c0abb          	addw	s5,s8,s5
    800032ac:	004b2783          	lw	a5,4(s6)
    800032b0:	04faf863          	bgeu	s5,a5,80003300 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    800032b4:	40dad59b          	sraiw	a1,s5,0xd
    800032b8:	01cb2783          	lw	a5,28(s6)
    800032bc:	9dbd                	addw	a1,a1,a5
    800032be:	855e                	mv	a0,s7
    800032c0:	cf9ff0ef          	jal	80002fb8 <bread>
    800032c4:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800032c6:	004b2503          	lw	a0,4(s6)
    800032ca:	84d6                	mv	s1,s5
    800032cc:	4701                	li	a4,0
    800032ce:	fca4fae3          	bgeu	s1,a0,800032a2 <balloc+0x8a>
      m = 1 << (bi % 8);
    800032d2:	00777693          	andi	a3,a4,7
    800032d6:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    800032da:	41f7579b          	sraiw	a5,a4,0x1f
    800032de:	01d7d79b          	srliw	a5,a5,0x1d
    800032e2:	9fb9                	addw	a5,a5,a4
    800032e4:	4037d79b          	sraiw	a5,a5,0x3
    800032e8:	00f90633          	add	a2,s2,a5
    800032ec:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    800032f0:	00c6f5b3          	and	a1,a3,a2
    800032f4:	ddb1                	beqz	a1,80003250 <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800032f6:	2705                	addiw	a4,a4,1
    800032f8:	2485                	addiw	s1,s1,1
    800032fa:	fd471ae3          	bne	a4,s4,800032ce <balloc+0xb6>
    800032fe:	b755                	j	800032a2 <balloc+0x8a>
    80003300:	7942                	ld	s2,48(sp)
    80003302:	79a2                	ld	s3,40(sp)
    80003304:	7a02                	ld	s4,32(sp)
    80003306:	6ae2                	ld	s5,24(sp)
    80003308:	6b42                	ld	s6,16(sp)
    8000330a:	6ba2                	ld	s7,8(sp)
    8000330c:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    8000330e:	00005517          	auipc	a0,0x5
    80003312:	0fa50513          	addi	a0,a0,250 # 80008408 <etext+0x408>
    80003316:	a16fd0ef          	jal	8000052c <printk>
  return 0;
    8000331a:	4481                	li	s1,0
    8000331c:	bfad                	j	80003296 <balloc+0x7e>

000000008000331e <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    8000331e:	7179                	addi	sp,sp,-48
    80003320:	f406                	sd	ra,40(sp)
    80003322:	f022                	sd	s0,32(sp)
    80003324:	ec26                	sd	s1,24(sp)
    80003326:	e84a                	sd	s2,16(sp)
    80003328:	e44e                	sd	s3,8(sp)
    8000332a:	1800                	addi	s0,sp,48
    8000332c:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    8000332e:	47ad                	li	a5,11
    80003330:	02b7e363          	bltu	a5,a1,80003356 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    80003334:	02059793          	slli	a5,a1,0x20
    80003338:	01e7d593          	srli	a1,a5,0x1e
    8000333c:	00b509b3          	add	s3,a0,a1
    80003340:	0549a483          	lw	s1,84(s3)
    80003344:	e0b5                	bnez	s1,800033a8 <bmap+0x8a>
      addr = balloc(ip->dev);
    80003346:	4108                	lw	a0,0(a0)
    80003348:	ed1ff0ef          	jal	80003218 <balloc>
    8000334c:	84aa                	mv	s1,a0
      if (addr == 0)
    8000334e:	cd29                	beqz	a0,800033a8 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    80003350:	04a9aa23          	sw	a0,84(s3)
    80003354:	a891                	j	800033a8 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003356:	ff45879b          	addiw	a5,a1,-12
    8000335a:	873e                	mv	a4,a5
    8000335c:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    8000335e:	0ff00793          	li	a5,255
    80003362:	06e7e763          	bltu	a5,a4,800033d0 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80003366:	08452483          	lw	s1,132(a0)
    8000336a:	e891                	bnez	s1,8000337e <bmap+0x60>
      addr = balloc(ip->dev);
    8000336c:	4108                	lw	a0,0(a0)
    8000336e:	eabff0ef          	jal	80003218 <balloc>
    80003372:	84aa                	mv	s1,a0
      if (addr == 0)
    80003374:	c915                	beqz	a0,800033a8 <bmap+0x8a>
    80003376:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003378:	08a92223          	sw	a0,132(s2)
    8000337c:	a011                	j	80003380 <bmap+0x62>
    8000337e:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80003380:	85a6                	mv	a1,s1
    80003382:	00092503          	lw	a0,0(s2)
    80003386:	c33ff0ef          	jal	80002fb8 <bread>
    8000338a:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    8000338c:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    80003390:	02099713          	slli	a4,s3,0x20
    80003394:	01e75593          	srli	a1,a4,0x1e
    80003398:	97ae                	add	a5,a5,a1
    8000339a:	89be                	mv	s3,a5
    8000339c:	4384                	lw	s1,0(a5)
    8000339e:	cc89                	beqz	s1,800033b8 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    800033a0:	8552                	mv	a0,s4
    800033a2:	d1fff0ef          	jal	800030c0 <brelse>
    return addr;
    800033a6:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    800033a8:	8526                	mv	a0,s1
    800033aa:	70a2                	ld	ra,40(sp)
    800033ac:	7402                	ld	s0,32(sp)
    800033ae:	64e2                	ld	s1,24(sp)
    800033b0:	6942                	ld	s2,16(sp)
    800033b2:	69a2                	ld	s3,8(sp)
    800033b4:	6145                	addi	sp,sp,48
    800033b6:	8082                	ret
      addr = balloc(ip->dev);
    800033b8:	00092503          	lw	a0,0(s2)
    800033bc:	e5dff0ef          	jal	80003218 <balloc>
    800033c0:	84aa                	mv	s1,a0
      if (addr) {
    800033c2:	dd79                	beqz	a0,800033a0 <bmap+0x82>
        a[bn] = addr;
    800033c4:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    800033c8:	8552                	mv	a0,s4
    800033ca:	735000ef          	jal	800042fe <log_write>
    800033ce:	bfc9                	j	800033a0 <bmap+0x82>
    800033d0:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    800033d2:	00005517          	auipc	a0,0x5
    800033d6:	04e50513          	addi	a0,a0,78 # 80008420 <etext+0x420>
    800033da:	c7cfd0ef          	jal	80000856 <panic>

00000000800033de <iget>:
{
    800033de:	7179                	addi	sp,sp,-48
    800033e0:	f406                	sd	ra,40(sp)
    800033e2:	f022                	sd	s0,32(sp)
    800033e4:	ec26                	sd	s1,24(sp)
    800033e6:	e84a                	sd	s2,16(sp)
    800033e8:	e44e                	sd	s3,8(sp)
    800033ea:	e052                	sd	s4,0(sp)
    800033ec:	1800                	addi	s0,sp,48
    800033ee:	892a                	mv	s2,a0
    800033f0:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800033f2:	00020517          	auipc	a0,0x20
    800033f6:	d8e50513          	addi	a0,a0,-626 # 80023180 <itable>
    800033fa:	851fd0ef          	jal	80000c4a <acquire>
  empty = 0;
    800033fe:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80003400:	00020497          	auipc	s1,0x20
    80003404:	d9848493          	addi	s1,s1,-616 # 80023198 <itable+0x18>
    80003408:	00022697          	auipc	a3,0x22
    8000340c:	82068693          	addi	a3,a3,-2016 # 80024c28 <log>
    80003410:	a809                	j	80003422 <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    80003412:	e781                	bnez	a5,8000341a <iget+0x3c>
    80003414:	00099363          	bnez	s3,8000341a <iget+0x3c>
      empty = ip;
    80003418:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    8000341a:	08848493          	addi	s1,s1,136
    8000341e:	02d48563          	beq	s1,a3,80003448 <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80003422:	449c                	lw	a5,8(s1)
    80003424:	fef057e3          	blez	a5,80003412 <iget+0x34>
    80003428:	4098                	lw	a4,0(s1)
    8000342a:	ff2718e3          	bne	a4,s2,8000341a <iget+0x3c>
    8000342e:	40d8                	lw	a4,4(s1)
    80003430:	ff4715e3          	bne	a4,s4,8000341a <iget+0x3c>
      ip->ref++;
    80003434:	2785                	addiw	a5,a5,1
    80003436:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003438:	00020517          	auipc	a0,0x20
    8000343c:	d4850513          	addi	a0,a0,-696 # 80023180 <itable>
    80003440:	893fd0ef          	jal	80000cd2 <release>
      return ip;
    80003444:	89a6                	mv	s3,s1
    80003446:	a015                	j	8000346a <iget+0x8c>
  if (empty == 0)
    80003448:	02098a63          	beqz	s3,8000347c <iget+0x9e>
  ip->dev = dev;
    8000344c:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    80003450:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    80003454:	4785                	li	a5,1
    80003456:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    8000345a:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    8000345e:	00020517          	auipc	a0,0x20
    80003462:	d2250513          	addi	a0,a0,-734 # 80023180 <itable>
    80003466:	86dfd0ef          	jal	80000cd2 <release>
}
    8000346a:	854e                	mv	a0,s3
    8000346c:	70a2                	ld	ra,40(sp)
    8000346e:	7402                	ld	s0,32(sp)
    80003470:	64e2                	ld	s1,24(sp)
    80003472:	6942                	ld	s2,16(sp)
    80003474:	69a2                	ld	s3,8(sp)
    80003476:	6a02                	ld	s4,0(sp)
    80003478:	6145                	addi	sp,sp,48
    8000347a:	8082                	ret
    panic("iget: no inodes");
    8000347c:	00005517          	auipc	a0,0x5
    80003480:	fbc50513          	addi	a0,a0,-68 # 80008438 <etext+0x438>
    80003484:	bd2fd0ef          	jal	80000856 <panic>

0000000080003488 <iinit>:
{
    80003488:	7179                	addi	sp,sp,-48
    8000348a:	f406                	sd	ra,40(sp)
    8000348c:	f022                	sd	s0,32(sp)
    8000348e:	ec26                	sd	s1,24(sp)
    80003490:	e84a                	sd	s2,16(sp)
    80003492:	e44e                	sd	s3,8(sp)
    80003494:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003496:	00005597          	auipc	a1,0x5
    8000349a:	fb258593          	addi	a1,a1,-78 # 80008448 <etext+0x448>
    8000349e:	00020517          	auipc	a0,0x20
    800034a2:	ce250513          	addi	a0,a0,-798 # 80023180 <itable>
    800034a6:	f24fd0ef          	jal	80000bca <initlock>
  for (i = 0; i < NINODE; i++) {
    800034aa:	00020497          	auipc	s1,0x20
    800034ae:	cfe48493          	addi	s1,s1,-770 # 800231a8 <itable+0x28>
    800034b2:	00021997          	auipc	s3,0x21
    800034b6:	78698993          	addi	s3,s3,1926 # 80024c38 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800034ba:	00005917          	auipc	s2,0x5
    800034be:	f9690913          	addi	s2,s2,-106 # 80008450 <etext+0x450>
    800034c2:	85ca                	mv	a1,s2
    800034c4:	8526                	mv	a0,s1
    800034c6:	771000ef          	jal	80004436 <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    800034ca:	08848493          	addi	s1,s1,136
    800034ce:	ff349ae3          	bne	s1,s3,800034c2 <iinit+0x3a>
}
    800034d2:	70a2                	ld	ra,40(sp)
    800034d4:	7402                	ld	s0,32(sp)
    800034d6:	64e2                	ld	s1,24(sp)
    800034d8:	6942                	ld	s2,16(sp)
    800034da:	69a2                	ld	s3,8(sp)
    800034dc:	6145                	addi	sp,sp,48
    800034de:	8082                	ret

00000000800034e0 <ialloc>:
{
    800034e0:	7139                	addi	sp,sp,-64
    800034e2:	fc06                	sd	ra,56(sp)
    800034e4:	f822                	sd	s0,48(sp)
    800034e6:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    800034e8:	00020717          	auipc	a4,0x20
    800034ec:	c8472703          	lw	a4,-892(a4) # 8002316c <sb+0xc>
    800034f0:	4785                	li	a5,1
    800034f2:	06e7f063          	bgeu	a5,a4,80003552 <ialloc+0x72>
    800034f6:	f426                	sd	s1,40(sp)
    800034f8:	f04a                	sd	s2,32(sp)
    800034fa:	ec4e                	sd	s3,24(sp)
    800034fc:	e852                	sd	s4,16(sp)
    800034fe:	e456                	sd	s5,8(sp)
    80003500:	e05a                	sd	s6,0(sp)
    80003502:	8aaa                	mv	s5,a0
    80003504:	8b2e                	mv	s6,a1
    80003506:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    80003508:	00020a17          	auipc	s4,0x20
    8000350c:	c58a0a13          	addi	s4,s4,-936 # 80023160 <sb>
    80003510:	00395593          	srli	a1,s2,0x3
    80003514:	018a2783          	lw	a5,24(s4)
    80003518:	9dbd                	addw	a1,a1,a5
    8000351a:	8556                	mv	a0,s5
    8000351c:	a9dff0ef          	jal	80002fb8 <bread>
    80003520:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    80003522:	05850993          	addi	s3,a0,88
    80003526:	00797793          	andi	a5,s2,7
    8000352a:	079e                	slli	a5,a5,0x7
    8000352c:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    8000352e:	00099783          	lh	a5,0(s3)
    80003532:	cb9d                	beqz	a5,80003568 <ialloc+0x88>
    brelse(bp);
    80003534:	b8dff0ef          	jal	800030c0 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003538:	0905                	addi	s2,s2,1
    8000353a:	00ca2703          	lw	a4,12(s4)
    8000353e:	0009079b          	sext.w	a5,s2
    80003542:	fce7e7e3          	bltu	a5,a4,80003510 <ialloc+0x30>
    80003546:	74a2                	ld	s1,40(sp)
    80003548:	7902                	ld	s2,32(sp)
    8000354a:	69e2                	ld	s3,24(sp)
    8000354c:	6a42                	ld	s4,16(sp)
    8000354e:	6aa2                	ld	s5,8(sp)
    80003550:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    80003552:	00005517          	auipc	a0,0x5
    80003556:	f0650513          	addi	a0,a0,-250 # 80008458 <etext+0x458>
    8000355a:	fd3fc0ef          	jal	8000052c <printk>
  return 0;
    8000355e:	4501                	li	a0,0
}
    80003560:	70e2                	ld	ra,56(sp)
    80003562:	7442                	ld	s0,48(sp)
    80003564:	6121                	addi	sp,sp,64
    80003566:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003568:	08000613          	li	a2,128
    8000356c:	4581                	li	a1,0
    8000356e:	854e                	mv	a0,s3
    80003570:	f9afd0ef          	jal	80000d0a <memset>
      dip->type = type;
    80003574:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80003578:	8526                	mv	a0,s1
    8000357a:	585000ef          	jal	800042fe <log_write>
      brelse(bp);
    8000357e:	8526                	mv	a0,s1
    80003580:	b41ff0ef          	jal	800030c0 <brelse>
      return iget(dev, inum);
    80003584:	0009059b          	sext.w	a1,s2
    80003588:	8556                	mv	a0,s5
    8000358a:	e55ff0ef          	jal	800033de <iget>
    8000358e:	74a2                	ld	s1,40(sp)
    80003590:	7902                	ld	s2,32(sp)
    80003592:	69e2                	ld	s3,24(sp)
    80003594:	6a42                	ld	s4,16(sp)
    80003596:	6aa2                	ld	s5,8(sp)
    80003598:	6b02                	ld	s6,0(sp)
    8000359a:	b7d9                	j	80003560 <ialloc+0x80>

000000008000359c <iupdate>:
{
    8000359c:	1101                	addi	sp,sp,-32
    8000359e:	ec06                	sd	ra,24(sp)
    800035a0:	e822                	sd	s0,16(sp)
    800035a2:	e426                	sd	s1,8(sp)
    800035a4:	e04a                	sd	s2,0(sp)
    800035a6:	1000                	addi	s0,sp,32
    800035a8:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800035aa:	415c                	lw	a5,4(a0)
    800035ac:	0037d79b          	srliw	a5,a5,0x3
    800035b0:	00020597          	auipc	a1,0x20
    800035b4:	bc85a583          	lw	a1,-1080(a1) # 80023178 <sb+0x18>
    800035b8:	9dbd                	addw	a1,a1,a5
    800035ba:	4108                	lw	a0,0(a0)
    800035bc:	9fdff0ef          	jal	80002fb8 <bread>
    800035c0:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    800035c2:	05850793          	addi	a5,a0,88
    800035c6:	40d8                	lw	a4,4(s1)
    800035c8:	8b1d                	andi	a4,a4,7
    800035ca:	071e                	slli	a4,a4,0x7
    800035cc:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800035ce:	04449703          	lh	a4,68(s1)
    800035d2:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800035d6:	04649703          	lh	a4,70(s1)
    800035da:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800035de:	04849703          	lh	a4,72(s1)
    800035e2:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800035e6:	04a49703          	lh	a4,74(s1)
    800035ea:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800035ee:	44f8                	lw	a4,76(s1)
    800035f0:	c798                	sw	a4,8(a5)
  dip->uid = ip->uid;
    800035f2:	05049703          	lh	a4,80(s1)
    800035f6:	00e79623          	sh	a4,12(a5)
  dip->mode = ip->mode;
    800035fa:	05249703          	lh	a4,82(s1)
    800035fe:	00e79723          	sh	a4,14(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003602:	03400613          	li	a2,52
    80003606:	05448593          	addi	a1,s1,84
    8000360a:	01078513          	addi	a0,a5,16
    8000360e:	f5cfd0ef          	jal	80000d6a <memmove>
  log_write(bp);
    80003612:	854a                	mv	a0,s2
    80003614:	4eb000ef          	jal	800042fe <log_write>
  brelse(bp);
    80003618:	854a                	mv	a0,s2
    8000361a:	aa7ff0ef          	jal	800030c0 <brelse>
}
    8000361e:	60e2                	ld	ra,24(sp)
    80003620:	6442                	ld	s0,16(sp)
    80003622:	64a2                	ld	s1,8(sp)
    80003624:	6902                	ld	s2,0(sp)
    80003626:	6105                	addi	sp,sp,32
    80003628:	8082                	ret

000000008000362a <idup>:
{
    8000362a:	1101                	addi	sp,sp,-32
    8000362c:	ec06                	sd	ra,24(sp)
    8000362e:	e822                	sd	s0,16(sp)
    80003630:	e426                	sd	s1,8(sp)
    80003632:	1000                	addi	s0,sp,32
    80003634:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003636:	00020517          	auipc	a0,0x20
    8000363a:	b4a50513          	addi	a0,a0,-1206 # 80023180 <itable>
    8000363e:	e0cfd0ef          	jal	80000c4a <acquire>
  ip->ref++;
    80003642:	449c                	lw	a5,8(s1)
    80003644:	2785                	addiw	a5,a5,1
    80003646:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003648:	00020517          	auipc	a0,0x20
    8000364c:	b3850513          	addi	a0,a0,-1224 # 80023180 <itable>
    80003650:	e82fd0ef          	jal	80000cd2 <release>
}
    80003654:	8526                	mv	a0,s1
    80003656:	60e2                	ld	ra,24(sp)
    80003658:	6442                	ld	s0,16(sp)
    8000365a:	64a2                	ld	s1,8(sp)
    8000365c:	6105                	addi	sp,sp,32
    8000365e:	8082                	ret

0000000080003660 <ilock>:
{
    80003660:	1101                	addi	sp,sp,-32
    80003662:	ec06                	sd	ra,24(sp)
    80003664:	e822                	sd	s0,16(sp)
    80003666:	e426                	sd	s1,8(sp)
    80003668:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    8000366a:	cd19                	beqz	a0,80003688 <ilock+0x28>
    8000366c:	84aa                	mv	s1,a0
    8000366e:	451c                	lw	a5,8(a0)
    80003670:	00f05c63          	blez	a5,80003688 <ilock+0x28>
  acquiresleep(&ip->lock);
    80003674:	0541                	addi	a0,a0,16
    80003676:	5f7000ef          	jal	8000446c <acquiresleep>
  if (ip->valid == 0) {
    8000367a:	40bc                	lw	a5,64(s1)
    8000367c:	cf89                	beqz	a5,80003696 <ilock+0x36>
}
    8000367e:	60e2                	ld	ra,24(sp)
    80003680:	6442                	ld	s0,16(sp)
    80003682:	64a2                	ld	s1,8(sp)
    80003684:	6105                	addi	sp,sp,32
    80003686:	8082                	ret
    80003688:	e04a                	sd	s2,0(sp)
    panic("ilock");
    8000368a:	00005517          	auipc	a0,0x5
    8000368e:	de650513          	addi	a0,a0,-538 # 80008470 <etext+0x470>
    80003692:	9c4fd0ef          	jal	80000856 <panic>
    80003696:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003698:	40dc                	lw	a5,4(s1)
    8000369a:	0037d79b          	srliw	a5,a5,0x3
    8000369e:	00020597          	auipc	a1,0x20
    800036a2:	ada5a583          	lw	a1,-1318(a1) # 80023178 <sb+0x18>
    800036a6:	9dbd                	addw	a1,a1,a5
    800036a8:	4088                	lw	a0,0(s1)
    800036aa:	90fff0ef          	jal	80002fb8 <bread>
    800036ae:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    800036b0:	05850593          	addi	a1,a0,88
    800036b4:	40dc                	lw	a5,4(s1)
    800036b6:	8b9d                	andi	a5,a5,7
    800036b8:	079e                	slli	a5,a5,0x7
    800036ba:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800036bc:	00059783          	lh	a5,0(a1)
    800036c0:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800036c4:	00259783          	lh	a5,2(a1)
    800036c8:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800036cc:	00459783          	lh	a5,4(a1)
    800036d0:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800036d4:	00659783          	lh	a5,6(a1)
    800036d8:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800036dc:	459c                	lw	a5,8(a1)
    800036de:	c4fc                	sw	a5,76(s1)
    ip->uid = dip->uid;
    800036e0:	00c59783          	lh	a5,12(a1)
    800036e4:	04f49823          	sh	a5,80(s1)
    ip->mode = dip->mode;
    800036e8:	00e59783          	lh	a5,14(a1)
    800036ec:	04f49923          	sh	a5,82(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800036f0:	03400613          	li	a2,52
    800036f4:	05c1                	addi	a1,a1,16
    800036f6:	05448513          	addi	a0,s1,84
    800036fa:	e70fd0ef          	jal	80000d6a <memmove>
    brelse(bp);
    800036fe:	854a                	mv	a0,s2
    80003700:	9c1ff0ef          	jal	800030c0 <brelse>
    ip->valid = 1;
    80003704:	4785                	li	a5,1
    80003706:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    80003708:	04449783          	lh	a5,68(s1)
    8000370c:	c399                	beqz	a5,80003712 <ilock+0xb2>
    8000370e:	6902                	ld	s2,0(sp)
    80003710:	b7bd                	j	8000367e <ilock+0x1e>
      panic("ilock: no type");
    80003712:	00005517          	auipc	a0,0x5
    80003716:	d6650513          	addi	a0,a0,-666 # 80008478 <etext+0x478>
    8000371a:	93cfd0ef          	jal	80000856 <panic>

000000008000371e <iunlock>:
{
    8000371e:	1101                	addi	sp,sp,-32
    80003720:	ec06                	sd	ra,24(sp)
    80003722:	e822                	sd	s0,16(sp)
    80003724:	e426                	sd	s1,8(sp)
    80003726:	e04a                	sd	s2,0(sp)
    80003728:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    8000372a:	c505                	beqz	a0,80003752 <iunlock+0x34>
    8000372c:	84aa                	mv	s1,a0
    8000372e:	01050913          	addi	s2,a0,16
    80003732:	854a                	mv	a0,s2
    80003734:	5c5000ef          	jal	800044f8 <holdingsleep>
    80003738:	cd09                	beqz	a0,80003752 <iunlock+0x34>
    8000373a:	449c                	lw	a5,8(s1)
    8000373c:	00f05b63          	blez	a5,80003752 <iunlock+0x34>
  releasesleep(&ip->lock);
    80003740:	854a                	mv	a0,s2
    80003742:	57f000ef          	jal	800044c0 <releasesleep>
}
    80003746:	60e2                	ld	ra,24(sp)
    80003748:	6442                	ld	s0,16(sp)
    8000374a:	64a2                	ld	s1,8(sp)
    8000374c:	6902                	ld	s2,0(sp)
    8000374e:	6105                	addi	sp,sp,32
    80003750:	8082                	ret
    panic("iunlock");
    80003752:	00005517          	auipc	a0,0x5
    80003756:	d3650513          	addi	a0,a0,-714 # 80008488 <etext+0x488>
    8000375a:	8fcfd0ef          	jal	80000856 <panic>

000000008000375e <check_perm>:
{
    8000375e:	1101                	addi	sp,sp,-32
    80003760:	ec06                	sd	ra,24(sp)
    80003762:	e822                	sd	s0,16(sp)
    80003764:	e426                	sd	s1,8(sp)
    80003766:	e04a                	sd	s2,0(sp)
    80003768:	1000                	addi	s0,sp,32
    8000376a:	892a                	mv	s2,a0
    8000376c:	84ae                	mv	s1,a1
  struct proc *p = myproc();
    8000376e:	9fcfe0ef          	jal	8000196a <myproc>
  if (p == 0)
    80003772:	cd0d                	beqz	a0,800037ac <check_perm+0x4e>
  if (p->uid == 0) {
    80003774:	1a852783          	lw	a5,424(a0)
    80003778:	ef89                	bnez	a5,80003792 <check_perm+0x34>
    if (mask & PERM_EXEC) {
    8000377a:	0014f513          	andi	a0,s1,1
    8000377e:	c51d                	beqz	a0,800037ac <check_perm+0x4e>
      if ((ip->mode & 0111) == 0)
    80003780:	05295503          	lhu	a0,82(s2)
    80003784:	04957513          	andi	a0,a0,73
    80003788:	00153513          	seqz	a0,a0
    8000378c:	40a0053b          	negw	a0,a0
    80003790:	a831                	j	800037ac <check_perm+0x4e>
  if (p->uid == ip->uid) {
    80003792:	05091703          	lh	a4,80(s2)
    80003796:	02f70163          	beq	a4,a5,800037b8 <check_perm+0x5a>
    effective_bits = ip->mode & 07;
    8000379a:	05295503          	lhu	a0,82(s2)
    8000379e:	891d                	andi	a0,a0,7
  if ((effective_bits & mask) == mask)
    800037a0:	8d65                	and	a0,a0,s1
    800037a2:	8d05                	sub	a0,a0,s1
    800037a4:	00a03533          	snez	a0,a0
    800037a8:	40a0053b          	negw	a0,a0
}
    800037ac:	60e2                	ld	ra,24(sp)
    800037ae:	6442                	ld	s0,16(sp)
    800037b0:	64a2                	ld	s1,8(sp)
    800037b2:	6902                	ld	s2,0(sp)
    800037b4:	6105                	addi	sp,sp,32
    800037b6:	8082                	ret
    effective_bits = (ip->mode >> 6) & 07;
    800037b8:	05291503          	lh	a0,82(s2)
    800037bc:	03751793          	slli	a5,a0,0x37
    800037c0:	03d7d513          	srli	a0,a5,0x3d
    800037c4:	bff1                	j	800037a0 <check_perm+0x42>

00000000800037c6 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800037c6:	7179                	addi	sp,sp,-48
    800037c8:	f406                	sd	ra,40(sp)
    800037ca:	f022                	sd	s0,32(sp)
    800037cc:	ec26                	sd	s1,24(sp)
    800037ce:	e84a                	sd	s2,16(sp)
    800037d0:	e44e                	sd	s3,8(sp)
    800037d2:	1800                	addi	s0,sp,48
    800037d4:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    800037d6:	05450493          	addi	s1,a0,84
    800037da:	08450913          	addi	s2,a0,132
    800037de:	a021                	j	800037e6 <itrunc+0x20>
    800037e0:	0491                	addi	s1,s1,4
    800037e2:	01248b63          	beq	s1,s2,800037f8 <itrunc+0x32>
    if (ip->addrs[i]) {
    800037e6:	408c                	lw	a1,0(s1)
    800037e8:	dde5                	beqz	a1,800037e0 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800037ea:	0009a503          	lw	a0,0(s3)
    800037ee:	9bfff0ef          	jal	800031ac <bfree>
      ip->addrs[i] = 0;
    800037f2:	0004a023          	sw	zero,0(s1)
    800037f6:	b7ed                	j	800037e0 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    800037f8:	0849a583          	lw	a1,132(s3)
    800037fc:	ed89                	bnez	a1,80003816 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800037fe:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003802:	854e                	mv	a0,s3
    80003804:	d99ff0ef          	jal	8000359c <iupdate>
}
    80003808:	70a2                	ld	ra,40(sp)
    8000380a:	7402                	ld	s0,32(sp)
    8000380c:	64e2                	ld	s1,24(sp)
    8000380e:	6942                	ld	s2,16(sp)
    80003810:	69a2                	ld	s3,8(sp)
    80003812:	6145                	addi	sp,sp,48
    80003814:	8082                	ret
    80003816:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003818:	0009a503          	lw	a0,0(s3)
    8000381c:	f9cff0ef          	jal	80002fb8 <bread>
    80003820:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    80003822:	05850493          	addi	s1,a0,88
    80003826:	45850913          	addi	s2,a0,1112
    8000382a:	a021                	j	80003832 <itrunc+0x6c>
    8000382c:	0491                	addi	s1,s1,4
    8000382e:	01248963          	beq	s1,s2,80003840 <itrunc+0x7a>
      if (a[j])
    80003832:	408c                	lw	a1,0(s1)
    80003834:	dde5                	beqz	a1,8000382c <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003836:	0009a503          	lw	a0,0(s3)
    8000383a:	973ff0ef          	jal	800031ac <bfree>
    8000383e:	b7fd                	j	8000382c <itrunc+0x66>
    brelse(bp);
    80003840:	8552                	mv	a0,s4
    80003842:	87fff0ef          	jal	800030c0 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003846:	0849a583          	lw	a1,132(s3)
    8000384a:	0009a503          	lw	a0,0(s3)
    8000384e:	95fff0ef          	jal	800031ac <bfree>
    ip->addrs[NDIRECT] = 0;
    80003852:	0809a223          	sw	zero,132(s3)
    80003856:	6a02                	ld	s4,0(sp)
    80003858:	b75d                	j	800037fe <itrunc+0x38>

000000008000385a <iput>:
{
    8000385a:	7179                	addi	sp,sp,-48
    8000385c:	f406                	sd	ra,40(sp)
    8000385e:	f022                	sd	s0,32(sp)
    80003860:	ec26                	sd	s1,24(sp)
    80003862:	1800                	addi	s0,sp,48
    80003864:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003866:	00020517          	auipc	a0,0x20
    8000386a:	91a50513          	addi	a0,a0,-1766 # 80023180 <itable>
    8000386e:	bdcfd0ef          	jal	80000c4a <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003872:	449c                	lw	a5,8(s1)
    80003874:	4705                	li	a4,1
    80003876:	00e78f63          	beq	a5,a4,80003894 <iput+0x3a>
  ip->ref--;
    8000387a:	37fd                	addiw	a5,a5,-1
    8000387c:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000387e:	00020517          	auipc	a0,0x20
    80003882:	90250513          	addi	a0,a0,-1790 # 80023180 <itable>
    80003886:	c4cfd0ef          	jal	80000cd2 <release>
}
    8000388a:	70a2                	ld	ra,40(sp)
    8000388c:	7402                	ld	s0,32(sp)
    8000388e:	64e2                	ld	s1,24(sp)
    80003890:	6145                	addi	sp,sp,48
    80003892:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003894:	40b8                	lw	a4,64(s1)
    80003896:	d375                	beqz	a4,8000387a <iput+0x20>
    80003898:	e84a                	sd	s2,16(sp)
    8000389a:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    8000389c:	0004aa03          	lw	s4,0(s1)
    800038a0:	0044a903          	lw	s2,4(s1)
  if (last) {
    800038a4:	04a49703          	lh	a4,74(s1)
    800038a8:	ef3d                	bnez	a4,80003926 <iput+0xcc>
    800038aa:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    800038ac:	01048793          	addi	a5,s1,16
    800038b0:	89be                	mv	s3,a5
    800038b2:	853e                	mv	a0,a5
    800038b4:	3b9000ef          	jal	8000446c <acquiresleep>
    release(&itable.lock);
    800038b8:	00020517          	auipc	a0,0x20
    800038bc:	8c850513          	addi	a0,a0,-1848 # 80023180 <itable>
    800038c0:	c12fd0ef          	jal	80000cd2 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    800038c4:	8526                	mv	a0,s1
    800038c6:	f01ff0ef          	jal	800037c6 <itrunc>
    ip->valid = 0;
    800038ca:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800038ce:	854e                	mv	a0,s3
    800038d0:	3f1000ef          	jal	800044c0 <releasesleep>
    acquire(&itable.lock);
    800038d4:	00020517          	auipc	a0,0x20
    800038d8:	8ac50513          	addi	a0,a0,-1876 # 80023180 <itable>
    800038dc:	b6efd0ef          	jal	80000c4a <acquire>
  ip->ref--;
    800038e0:	449c                	lw	a5,8(s1)
    800038e2:	37fd                	addiw	a5,a5,-1
    800038e4:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800038e6:	00020517          	auipc	a0,0x20
    800038ea:	89a50513          	addi	a0,a0,-1894 # 80023180 <itable>
    800038ee:	be4fd0ef          	jal	80000cd2 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800038f2:	0039579b          	srliw	a5,s2,0x3
    800038f6:	00020597          	auipc	a1,0x20
    800038fa:	8825a583          	lw	a1,-1918(a1) # 80023178 <sb+0x18>
    800038fe:	9dbd                	addw	a1,a1,a5
    80003900:	8552                	mv	a0,s4
    80003902:	eb6ff0ef          	jal	80002fb8 <bread>
    80003906:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003908:	00797793          	andi	a5,s2,7
  dip->type = 0;
    8000390c:	079e                	slli	a5,a5,0x7
    8000390e:	97aa                	add	a5,a5,a0
    80003910:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    80003914:	1eb000ef          	jal	800042fe <log_write>
  brelse(bp);
    80003918:	8526                	mv	a0,s1
    8000391a:	fa6ff0ef          	jal	800030c0 <brelse>
}
    8000391e:	6942                	ld	s2,16(sp)
    80003920:	69a2                	ld	s3,8(sp)
    80003922:	6a02                	ld	s4,0(sp)
    80003924:	b79d                	j	8000388a <iput+0x30>
    80003926:	6942                	ld	s2,16(sp)
    80003928:	6a02                	ld	s4,0(sp)
    8000392a:	bf81                	j	8000387a <iput+0x20>

000000008000392c <iunlockput>:
{
    8000392c:	1101                	addi	sp,sp,-32
    8000392e:	ec06                	sd	ra,24(sp)
    80003930:	e822                	sd	s0,16(sp)
    80003932:	e426                	sd	s1,8(sp)
    80003934:	1000                	addi	s0,sp,32
    80003936:	84aa                	mv	s1,a0
  iunlock(ip);
    80003938:	de7ff0ef          	jal	8000371e <iunlock>
  iput(ip);
    8000393c:	8526                	mv	a0,s1
    8000393e:	f1dff0ef          	jal	8000385a <iput>
}
    80003942:	60e2                	ld	ra,24(sp)
    80003944:	6442                	ld	s0,16(sp)
    80003946:	64a2                	ld	s1,8(sp)
    80003948:	6105                	addi	sp,sp,32
    8000394a:	8082                	ret

000000008000394c <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000394c:	00020717          	auipc	a4,0x20
    80003950:	82072703          	lw	a4,-2016(a4) # 8002316c <sb+0xc>
    80003954:	4785                	li	a5,1
    80003956:	0ae7fe63          	bgeu	a5,a4,80003a12 <ireclaim+0xc6>
{
    8000395a:	7139                	addi	sp,sp,-64
    8000395c:	fc06                	sd	ra,56(sp)
    8000395e:	f822                	sd	s0,48(sp)
    80003960:	f426                	sd	s1,40(sp)
    80003962:	f04a                	sd	s2,32(sp)
    80003964:	ec4e                	sd	s3,24(sp)
    80003966:	e852                	sd	s4,16(sp)
    80003968:	e456                	sd	s5,8(sp)
    8000396a:	e05a                	sd	s6,0(sp)
    8000396c:	0080                	addi	s0,sp,64
    8000396e:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003970:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003972:	0001fa17          	auipc	s4,0x1f
    80003976:	7eea0a13          	addi	s4,s4,2030 # 80023160 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    8000397a:	00005b17          	auipc	s6,0x5
    8000397e:	b16b0b13          	addi	s6,s6,-1258 # 80008490 <etext+0x490>
    80003982:	a099                	j	800039c8 <ireclaim+0x7c>
    80003984:	85ce                	mv	a1,s3
    80003986:	855a                	mv	a0,s6
    80003988:	ba5fc0ef          	jal	8000052c <printk>
      ip = iget(dev, inum);
    8000398c:	85ce                	mv	a1,s3
    8000398e:	8556                	mv	a0,s5
    80003990:	a4fff0ef          	jal	800033de <iget>
    80003994:	89aa                	mv	s3,a0
    brelse(bp);
    80003996:	854a                	mv	a0,s2
    80003998:	f28ff0ef          	jal	800030c0 <brelse>
    if (ip) {
    8000399c:	00098f63          	beqz	s3,800039ba <ireclaim+0x6e>
      begin_op();
    800039a0:	7b0000ef          	jal	80004150 <begin_op>
      ilock(ip);
    800039a4:	854e                	mv	a0,s3
    800039a6:	cbbff0ef          	jal	80003660 <ilock>
      iunlock(ip);
    800039aa:	854e                	mv	a0,s3
    800039ac:	d73ff0ef          	jal	8000371e <iunlock>
      iput(ip);
    800039b0:	854e                	mv	a0,s3
    800039b2:	ea9ff0ef          	jal	8000385a <iput>
      end_op();
    800039b6:	027000ef          	jal	800041dc <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800039ba:	0485                	addi	s1,s1,1
    800039bc:	00ca2703          	lw	a4,12(s4)
    800039c0:	0004879b          	sext.w	a5,s1
    800039c4:	02e7fd63          	bgeu	a5,a4,800039fe <ireclaim+0xb2>
    800039c8:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800039cc:	0034d593          	srli	a1,s1,0x3
    800039d0:	018a2783          	lw	a5,24(s4)
    800039d4:	9dbd                	addw	a1,a1,a5
    800039d6:	8556                	mv	a0,s5
    800039d8:	de0ff0ef          	jal	80002fb8 <bread>
    800039dc:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800039de:	05850793          	addi	a5,a0,88
    800039e2:	0079f713          	andi	a4,s3,7
    800039e6:	071e                	slli	a4,a4,0x7
    800039e8:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    800039ea:	00079703          	lh	a4,0(a5)
    800039ee:	c701                	beqz	a4,800039f6 <ireclaim+0xaa>
    800039f0:	00679783          	lh	a5,6(a5)
    800039f4:	dbc1                	beqz	a5,80003984 <ireclaim+0x38>
    brelse(bp);
    800039f6:	854a                	mv	a0,s2
    800039f8:	ec8ff0ef          	jal	800030c0 <brelse>
    if (ip) {
    800039fc:	bf7d                	j	800039ba <ireclaim+0x6e>
}
    800039fe:	70e2                	ld	ra,56(sp)
    80003a00:	7442                	ld	s0,48(sp)
    80003a02:	74a2                	ld	s1,40(sp)
    80003a04:	7902                	ld	s2,32(sp)
    80003a06:	69e2                	ld	s3,24(sp)
    80003a08:	6a42                	ld	s4,16(sp)
    80003a0a:	6aa2                	ld	s5,8(sp)
    80003a0c:	6b02                	ld	s6,0(sp)
    80003a0e:	6121                	addi	sp,sp,64
    80003a10:	8082                	ret
    80003a12:	8082                	ret

0000000080003a14 <fsinit>:
{
    80003a14:	1101                	addi	sp,sp,-32
    80003a16:	ec06                	sd	ra,24(sp)
    80003a18:	e822                	sd	s0,16(sp)
    80003a1a:	e426                	sd	s1,8(sp)
    80003a1c:	e04a                	sd	s2,0(sp)
    80003a1e:	1000                	addi	s0,sp,32
    80003a20:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003a22:	4585                	li	a1,1
    80003a24:	d94ff0ef          	jal	80002fb8 <bread>
    80003a28:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003a2a:	02000613          	li	a2,32
    80003a2e:	05850593          	addi	a1,a0,88
    80003a32:	0001f517          	auipc	a0,0x1f
    80003a36:	72e50513          	addi	a0,a0,1838 # 80023160 <sb>
    80003a3a:	b30fd0ef          	jal	80000d6a <memmove>
  brelse(bp);
    80003a3e:	8526                	mv	a0,s1
    80003a40:	e80ff0ef          	jal	800030c0 <brelse>
  if (sb.magic != FSMAGIC)
    80003a44:	0001f717          	auipc	a4,0x1f
    80003a48:	71c72703          	lw	a4,1820(a4) # 80023160 <sb>
    80003a4c:	102037b7          	lui	a5,0x10203
    80003a50:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003a54:	02f71263          	bne	a4,a5,80003a78 <fsinit+0x64>
  initlog(dev, &sb);
    80003a58:	0001f597          	auipc	a1,0x1f
    80003a5c:	70858593          	addi	a1,a1,1800 # 80023160 <sb>
    80003a60:	854a                	mv	a0,s2
    80003a62:	66c000ef          	jal	800040ce <initlog>
  ireclaim(dev);
    80003a66:	854a                	mv	a0,s2
    80003a68:	ee5ff0ef          	jal	8000394c <ireclaim>
}
    80003a6c:	60e2                	ld	ra,24(sp)
    80003a6e:	6442                	ld	s0,16(sp)
    80003a70:	64a2                	ld	s1,8(sp)
    80003a72:	6902                	ld	s2,0(sp)
    80003a74:	6105                	addi	sp,sp,32
    80003a76:	8082                	ret
    panic("invalid file system");
    80003a78:	00005517          	auipc	a0,0x5
    80003a7c:	a3850513          	addi	a0,a0,-1480 # 800084b0 <etext+0x4b0>
    80003a80:	dd7fc0ef          	jal	80000856 <panic>

0000000080003a84 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003a84:	1141                	addi	sp,sp,-16
    80003a86:	e406                	sd	ra,8(sp)
    80003a88:	e022                	sd	s0,0(sp)
    80003a8a:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003a8c:	411c                	lw	a5,0(a0)
    80003a8e:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003a90:	415c                	lw	a5,4(a0)
    80003a92:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003a94:	04451783          	lh	a5,68(a0)
    80003a98:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003a9c:	04a51783          	lh	a5,74(a0)
    80003aa0:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003aa4:	04c56783          	lwu	a5,76(a0)
    80003aa8:	e99c                	sd	a5,16(a1)
}
    80003aaa:	60a2                	ld	ra,8(sp)
    80003aac:	6402                	ld	s0,0(sp)
    80003aae:	0141                	addi	sp,sp,16
    80003ab0:	8082                	ret

0000000080003ab2 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003ab2:	457c                	lw	a5,76(a0)
    80003ab4:	0ed7e663          	bltu	a5,a3,80003ba0 <readi+0xee>
{
    80003ab8:	7159                	addi	sp,sp,-112
    80003aba:	f486                	sd	ra,104(sp)
    80003abc:	f0a2                	sd	s0,96(sp)
    80003abe:	eca6                	sd	s1,88(sp)
    80003ac0:	e0d2                	sd	s4,64(sp)
    80003ac2:	fc56                	sd	s5,56(sp)
    80003ac4:	f85a                	sd	s6,48(sp)
    80003ac6:	f45e                	sd	s7,40(sp)
    80003ac8:	1880                	addi	s0,sp,112
    80003aca:	8b2a                	mv	s6,a0
    80003acc:	8bae                	mv	s7,a1
    80003ace:	8a32                	mv	s4,a2
    80003ad0:	84b6                	mv	s1,a3
    80003ad2:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003ad4:	9f35                	addw	a4,a4,a3
    return 0;
    80003ad6:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003ad8:	0ad76b63          	bltu	a4,a3,80003b8e <readi+0xdc>
    80003adc:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80003ade:	00e7f463          	bgeu	a5,a4,80003ae6 <readi+0x34>
    n = ip->size - off;
    80003ae2:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003ae6:	080a8b63          	beqz	s5,80003b7c <readi+0xca>
    80003aea:	e8ca                	sd	s2,80(sp)
    80003aec:	f062                	sd	s8,32(sp)
    80003aee:	ec66                	sd	s9,24(sp)
    80003af0:	e86a                	sd	s10,16(sp)
    80003af2:	e46e                	sd	s11,8(sp)
    80003af4:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003af6:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003afa:	5c7d                	li	s8,-1
    80003afc:	a80d                	j	80003b2e <readi+0x7c>
    80003afe:	020d1d93          	slli	s11,s10,0x20
    80003b02:	020ddd93          	srli	s11,s11,0x20
    80003b06:	05890613          	addi	a2,s2,88
    80003b0a:	86ee                	mv	a3,s11
    80003b0c:	963e                	add	a2,a2,a5
    80003b0e:	85d2                	mv	a1,s4
    80003b10:	855e                	mv	a0,s7
    80003b12:	87dfe0ef          	jal	8000238e <either_copyout>
    80003b16:	05850363          	beq	a0,s8,80003b5c <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003b1a:	854a                	mv	a0,s2
    80003b1c:	da4ff0ef          	jal	800030c0 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003b20:	013d09bb          	addw	s3,s10,s3
    80003b24:	009d04bb          	addw	s1,s10,s1
    80003b28:	9a6e                	add	s4,s4,s11
    80003b2a:	0559f363          	bgeu	s3,s5,80003b70 <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80003b2e:	00a4d59b          	srliw	a1,s1,0xa
    80003b32:	855a                	mv	a0,s6
    80003b34:	feaff0ef          	jal	8000331e <bmap>
    80003b38:	85aa                	mv	a1,a0
    if (addr == 0)
    80003b3a:	c139                	beqz	a0,80003b80 <readi+0xce>
    bp = bread(ip->dev, addr);
    80003b3c:	000b2503          	lw	a0,0(s6)
    80003b40:	c78ff0ef          	jal	80002fb8 <bread>
    80003b44:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003b46:	3ff4f793          	andi	a5,s1,1023
    80003b4a:	40fc873b          	subw	a4,s9,a5
    80003b4e:	413a86bb          	subw	a3,s5,s3
    80003b52:	8d3a                	mv	s10,a4
    80003b54:	fae6f5e3          	bgeu	a3,a4,80003afe <readi+0x4c>
    80003b58:	8d36                	mv	s10,a3
    80003b5a:	b755                	j	80003afe <readi+0x4c>
      brelse(bp);
    80003b5c:	854a                	mv	a0,s2
    80003b5e:	d62ff0ef          	jal	800030c0 <brelse>
      tot = -1;
    80003b62:	59fd                	li	s3,-1
      break;
    80003b64:	6946                	ld	s2,80(sp)
    80003b66:	7c02                	ld	s8,32(sp)
    80003b68:	6ce2                	ld	s9,24(sp)
    80003b6a:	6d42                	ld	s10,16(sp)
    80003b6c:	6da2                	ld	s11,8(sp)
    80003b6e:	a831                	j	80003b8a <readi+0xd8>
    80003b70:	6946                	ld	s2,80(sp)
    80003b72:	7c02                	ld	s8,32(sp)
    80003b74:	6ce2                	ld	s9,24(sp)
    80003b76:	6d42                	ld	s10,16(sp)
    80003b78:	6da2                	ld	s11,8(sp)
    80003b7a:	a801                	j	80003b8a <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003b7c:	89d6                	mv	s3,s5
    80003b7e:	a031                	j	80003b8a <readi+0xd8>
    80003b80:	6946                	ld	s2,80(sp)
    80003b82:	7c02                	ld	s8,32(sp)
    80003b84:	6ce2                	ld	s9,24(sp)
    80003b86:	6d42                	ld	s10,16(sp)
    80003b88:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003b8a:	854e                	mv	a0,s3
    80003b8c:	69a6                	ld	s3,72(sp)
}
    80003b8e:	70a6                	ld	ra,104(sp)
    80003b90:	7406                	ld	s0,96(sp)
    80003b92:	64e6                	ld	s1,88(sp)
    80003b94:	6a06                	ld	s4,64(sp)
    80003b96:	7ae2                	ld	s5,56(sp)
    80003b98:	7b42                	ld	s6,48(sp)
    80003b9a:	7ba2                	ld	s7,40(sp)
    80003b9c:	6165                	addi	sp,sp,112
    80003b9e:	8082                	ret
    return 0;
    80003ba0:	4501                	li	a0,0
}
    80003ba2:	8082                	ret

0000000080003ba4 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003ba4:	457c                	lw	a5,76(a0)
    80003ba6:	0ed7ee63          	bltu	a5,a3,80003ca2 <writei+0xfe>
{
    80003baa:	7159                	addi	sp,sp,-112
    80003bac:	f486                	sd	ra,104(sp)
    80003bae:	f0a2                	sd	s0,96(sp)
    80003bb0:	e8ca                	sd	s2,80(sp)
    80003bb2:	e0d2                	sd	s4,64(sp)
    80003bb4:	fc56                	sd	s5,56(sp)
    80003bb6:	f85a                	sd	s6,48(sp)
    80003bb8:	f45e                	sd	s7,40(sp)
    80003bba:	1880                	addi	s0,sp,112
    80003bbc:	8aaa                	mv	s5,a0
    80003bbe:	8bae                	mv	s7,a1
    80003bc0:	8a32                	mv	s4,a2
    80003bc2:	8936                	mv	s2,a3
    80003bc4:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003bc6:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003bca:	00043737          	lui	a4,0x43
    80003bce:	0cf76c63          	bltu	a4,a5,80003ca6 <writei+0x102>
    80003bd2:	0cd7ea63          	bltu	a5,a3,80003ca6 <writei+0x102>
    80003bd6:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003bd8:	0a0b0d63          	beqz	s6,80003c92 <writei+0xee>
    80003bdc:	eca6                	sd	s1,88(sp)
    80003bde:	f062                	sd	s8,32(sp)
    80003be0:	ec66                	sd	s9,24(sp)
    80003be2:	e86a                	sd	s10,16(sp)
    80003be4:	e46e                	sd	s11,8(sp)
    80003be6:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003be8:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003bec:	5c7d                	li	s8,-1
    80003bee:	a825                	j	80003c26 <writei+0x82>
    80003bf0:	020d1d93          	slli	s11,s10,0x20
    80003bf4:	020ddd93          	srli	s11,s11,0x20
    80003bf8:	05848513          	addi	a0,s1,88
    80003bfc:	86ee                	mv	a3,s11
    80003bfe:	8652                	mv	a2,s4
    80003c00:	85de                	mv	a1,s7
    80003c02:	953e                	add	a0,a0,a5
    80003c04:	fd6fe0ef          	jal	800023da <either_copyin>
    80003c08:	05850663          	beq	a0,s8,80003c54 <writei+0xb0>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003c0c:	8526                	mv	a0,s1
    80003c0e:	6f0000ef          	jal	800042fe <log_write>
    brelse(bp);
    80003c12:	8526                	mv	a0,s1
    80003c14:	cacff0ef          	jal	800030c0 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003c18:	013d09bb          	addw	s3,s10,s3
    80003c1c:	012d093b          	addw	s2,s10,s2
    80003c20:	9a6e                	add	s4,s4,s11
    80003c22:	0369ff63          	bgeu	s3,s6,80003c60 <writei+0xbc>
    uint addr = bmap(ip, off / BSIZE);
    80003c26:	00a9559b          	srliw	a1,s2,0xa
    80003c2a:	8556                	mv	a0,s5
    80003c2c:	ef2ff0ef          	jal	8000331e <bmap>
    80003c30:	85aa                	mv	a1,a0
    if (addr == 0)
    80003c32:	c51d                	beqz	a0,80003c60 <writei+0xbc>
    bp = bread(ip->dev, addr);
    80003c34:	000aa503          	lw	a0,0(s5)
    80003c38:	b80ff0ef          	jal	80002fb8 <bread>
    80003c3c:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003c3e:	3ff97793          	andi	a5,s2,1023
    80003c42:	40fc873b          	subw	a4,s9,a5
    80003c46:	413b06bb          	subw	a3,s6,s3
    80003c4a:	8d3a                	mv	s10,a4
    80003c4c:	fae6f2e3          	bgeu	a3,a4,80003bf0 <writei+0x4c>
    80003c50:	8d36                	mv	s10,a3
    80003c52:	bf79                	j	80003bf0 <writei+0x4c>
      log_write(bp);
    80003c54:	8526                	mv	a0,s1
    80003c56:	6a8000ef          	jal	800042fe <log_write>
      brelse(bp);
    80003c5a:	8526                	mv	a0,s1
    80003c5c:	c64ff0ef          	jal	800030c0 <brelse>
  }

  if (off > ip->size)
    80003c60:	04caa783          	lw	a5,76(s5)
    80003c64:	0327f963          	bgeu	a5,s2,80003c96 <writei+0xf2>
    ip->size = off;
    80003c68:	052aa623          	sw	s2,76(s5)
    80003c6c:	64e6                	ld	s1,88(sp)
    80003c6e:	7c02                	ld	s8,32(sp)
    80003c70:	6ce2                	ld	s9,24(sp)
    80003c72:	6d42                	ld	s10,16(sp)
    80003c74:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003c76:	8556                	mv	a0,s5
    80003c78:	925ff0ef          	jal	8000359c <iupdate>

  return tot;
    80003c7c:	854e                	mv	a0,s3
    80003c7e:	69a6                	ld	s3,72(sp)
}
    80003c80:	70a6                	ld	ra,104(sp)
    80003c82:	7406                	ld	s0,96(sp)
    80003c84:	6946                	ld	s2,80(sp)
    80003c86:	6a06                	ld	s4,64(sp)
    80003c88:	7ae2                	ld	s5,56(sp)
    80003c8a:	7b42                	ld	s6,48(sp)
    80003c8c:	7ba2                	ld	s7,40(sp)
    80003c8e:	6165                	addi	sp,sp,112
    80003c90:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003c92:	89da                	mv	s3,s6
    80003c94:	b7cd                	j	80003c76 <writei+0xd2>
    80003c96:	64e6                	ld	s1,88(sp)
    80003c98:	7c02                	ld	s8,32(sp)
    80003c9a:	6ce2                	ld	s9,24(sp)
    80003c9c:	6d42                	ld	s10,16(sp)
    80003c9e:	6da2                	ld	s11,8(sp)
    80003ca0:	bfd9                	j	80003c76 <writei+0xd2>
    return -1;
    80003ca2:	557d                	li	a0,-1
}
    80003ca4:	8082                	ret
    return -1;
    80003ca6:	557d                	li	a0,-1
    80003ca8:	bfe1                	j	80003c80 <writei+0xdc>

0000000080003caa <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003caa:	1141                	addi	sp,sp,-16
    80003cac:	e406                	sd	ra,8(sp)
    80003cae:	e022                	sd	s0,0(sp)
    80003cb0:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003cb2:	4639                	li	a2,14
    80003cb4:	92afd0ef          	jal	80000dde <strncmp>
}
    80003cb8:	60a2                	ld	ra,8(sp)
    80003cba:	6402                	ld	s0,0(sp)
    80003cbc:	0141                	addi	sp,sp,16
    80003cbe:	8082                	ret

0000000080003cc0 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003cc0:	711d                	addi	sp,sp,-96
    80003cc2:	ec86                	sd	ra,88(sp)
    80003cc4:	e8a2                	sd	s0,80(sp)
    80003cc6:	e4a6                	sd	s1,72(sp)
    80003cc8:	e0ca                	sd	s2,64(sp)
    80003cca:	fc4e                	sd	s3,56(sp)
    80003ccc:	f852                	sd	s4,48(sp)
    80003cce:	f456                	sd	s5,40(sp)
    80003cd0:	f05a                	sd	s6,32(sp)
    80003cd2:	ec5e                	sd	s7,24(sp)
    80003cd4:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003cd6:	04451703          	lh	a4,68(a0)
    80003cda:	4785                	li	a5,1
    80003cdc:	00f71f63          	bne	a4,a5,80003cfa <dirlookup+0x3a>
    80003ce0:	892a                	mv	s2,a0
    80003ce2:	8aae                	mv	s5,a1
    80003ce4:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003ce6:	457c                	lw	a5,76(a0)
    80003ce8:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003cea:	fa040a13          	addi	s4,s0,-96
    80003cee:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003cf0:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003cf4:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003cf6:	e39d                	bnez	a5,80003d1c <dirlookup+0x5c>
    80003cf8:	a8b9                	j	80003d56 <dirlookup+0x96>
    panic("dirlookup not DIR");
    80003cfa:	00004517          	auipc	a0,0x4
    80003cfe:	7ce50513          	addi	a0,a0,1998 # 800084c8 <etext+0x4c8>
    80003d02:	b55fc0ef          	jal	80000856 <panic>
      panic("dirlookup read");
    80003d06:	00004517          	auipc	a0,0x4
    80003d0a:	7da50513          	addi	a0,a0,2010 # 800084e0 <etext+0x4e0>
    80003d0e:	b49fc0ef          	jal	80000856 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003d12:	24c1                	addiw	s1,s1,16
    80003d14:	04c92783          	lw	a5,76(s2)
    80003d18:	02f4fe63          	bgeu	s1,a5,80003d54 <dirlookup+0x94>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d1c:	874e                	mv	a4,s3
    80003d1e:	86a6                	mv	a3,s1
    80003d20:	8652                	mv	a2,s4
    80003d22:	4581                	li	a1,0
    80003d24:	854a                	mv	a0,s2
    80003d26:	d8dff0ef          	jal	80003ab2 <readi>
    80003d2a:	fd351ee3          	bne	a0,s3,80003d06 <dirlookup+0x46>
    if (de.inum == 0)
    80003d2e:	fa045783          	lhu	a5,-96(s0)
    80003d32:	d3e5                	beqz	a5,80003d12 <dirlookup+0x52>
    if (namecmp(name, de.name) == 0) {
    80003d34:	85da                	mv	a1,s6
    80003d36:	8556                	mv	a0,s5
    80003d38:	f73ff0ef          	jal	80003caa <namecmp>
    80003d3c:	f979                	bnez	a0,80003d12 <dirlookup+0x52>
      if (poff)
    80003d3e:	000b8463          	beqz	s7,80003d46 <dirlookup+0x86>
        *poff = off;
    80003d42:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003d46:	fa045583          	lhu	a1,-96(s0)
    80003d4a:	00092503          	lw	a0,0(s2)
    80003d4e:	e90ff0ef          	jal	800033de <iget>
    80003d52:	a011                	j	80003d56 <dirlookup+0x96>
  return 0;
    80003d54:	4501                	li	a0,0
}
    80003d56:	60e6                	ld	ra,88(sp)
    80003d58:	6446                	ld	s0,80(sp)
    80003d5a:	64a6                	ld	s1,72(sp)
    80003d5c:	6906                	ld	s2,64(sp)
    80003d5e:	79e2                	ld	s3,56(sp)
    80003d60:	7a42                	ld	s4,48(sp)
    80003d62:	7aa2                	ld	s5,40(sp)
    80003d64:	7b02                	ld	s6,32(sp)
    80003d66:	6be2                	ld	s7,24(sp)
    80003d68:	6125                	addi	sp,sp,96
    80003d6a:	8082                	ret

0000000080003d6c <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80003d6c:	711d                	addi	sp,sp,-96
    80003d6e:	ec86                	sd	ra,88(sp)
    80003d70:	e8a2                	sd	s0,80(sp)
    80003d72:	e4a6                	sd	s1,72(sp)
    80003d74:	e0ca                	sd	s2,64(sp)
    80003d76:	fc4e                	sd	s3,56(sp)
    80003d78:	f852                	sd	s4,48(sp)
    80003d7a:	f456                	sd	s5,40(sp)
    80003d7c:	f05a                	sd	s6,32(sp)
    80003d7e:	ec5e                	sd	s7,24(sp)
    80003d80:	e862                	sd	s8,16(sp)
    80003d82:	e466                	sd	s9,8(sp)
    80003d84:	e06a                	sd	s10,0(sp)
    80003d86:	1080                	addi	s0,sp,96
    80003d88:	84aa                	mv	s1,a0
    80003d8a:	8b2e                	mv	s6,a1
    80003d8c:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80003d8e:	00054703          	lbu	a4,0(a0)
    80003d92:	02f00793          	li	a5,47
    80003d96:	00f70f63          	beq	a4,a5,80003db4 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003d9a:	bd1fd0ef          	jal	8000196a <myproc>
    80003d9e:	15053503          	ld	a0,336(a0)
    80003da2:	889ff0ef          	jal	8000362a <idup>
    80003da6:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003da8:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80003dac:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003dae:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003db0:	4b85                	li	s7,1
    80003db2:	a07d                	j	80003e60 <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80003db4:	4585                	li	a1,1
    80003db6:	852e                	mv	a0,a1
    80003db8:	e26ff0ef          	jal	800033de <iget>
    80003dbc:	8a2a                	mv	s4,a0
    80003dbe:	b7ed                	j	80003da8 <namex+0x3c>
      iunlockput(ip);
    80003dc0:	8552                	mv	a0,s4
    80003dc2:	b6bff0ef          	jal	8000392c <iunlockput>
      return 0;
    80003dc6:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003dc8:	8552                	mv	a0,s4
    80003dca:	60e6                	ld	ra,88(sp)
    80003dcc:	6446                	ld	s0,80(sp)
    80003dce:	64a6                	ld	s1,72(sp)
    80003dd0:	6906                	ld	s2,64(sp)
    80003dd2:	79e2                	ld	s3,56(sp)
    80003dd4:	7a42                	ld	s4,48(sp)
    80003dd6:	7aa2                	ld	s5,40(sp)
    80003dd8:	7b02                	ld	s6,32(sp)
    80003dda:	6be2                	ld	s7,24(sp)
    80003ddc:	6c42                	ld	s8,16(sp)
    80003dde:	6ca2                	ld	s9,8(sp)
    80003de0:	6d02                	ld	s10,0(sp)
    80003de2:	6125                	addi	sp,sp,96
    80003de4:	8082                	ret
      iunlockput(ip);
    80003de6:	8552                	mv	a0,s4
    80003de8:	b45ff0ef          	jal	8000392c <iunlockput>
      return 0;
    80003dec:	4a01                	li	s4,0
    80003dee:	bfe9                	j	80003dc8 <namex+0x5c>
      iunlock(ip);
    80003df0:	8552                	mv	a0,s4
    80003df2:	92dff0ef          	jal	8000371e <iunlock>
      return ip;
    80003df6:	bfc9                	j	80003dc8 <namex+0x5c>
      iunlockput(ip);
    80003df8:	8552                	mv	a0,s4
    80003dfa:	b33ff0ef          	jal	8000392c <iunlockput>
      return 0;
    80003dfe:	8a4a                	mv	s4,s2
    80003e00:	b7e1                	j	80003dc8 <namex+0x5c>
  while (*path != '/' && *path != 0)
    80003e02:	8926                	mv	s2,s1
  len = path - s;
    80003e04:	4d01                	li	s10,0
    80003e06:	4601                	li	a2,0
    memmove(name, s, len);
    80003e08:	2601                	sext.w	a2,a2
    80003e0a:	85a6                	mv	a1,s1
    80003e0c:	8556                	mv	a0,s5
    80003e0e:	f5dfc0ef          	jal	80000d6a <memmove>
    name[len] = 0;
    80003e12:	9d56                	add	s10,s10,s5
    80003e14:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffd7ec8>
  while (*path == '/')
    80003e18:	00094783          	lbu	a5,0(s2)
    80003e1c:	09379b63          	bne	a5,s3,80003eb2 <namex+0x146>
    80003e20:	84ca                	mv	s1,s2
    path++;
    80003e22:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003e24:	0004c783          	lbu	a5,0(s1)
    80003e28:	ff378de3          	beq	a5,s3,80003e22 <namex+0xb6>
    ilock(ip);
    80003e2c:	8552                	mv	a0,s4
    80003e2e:	833ff0ef          	jal	80003660 <ilock>
    if (ip->type != T_DIR) {
    80003e32:	044a1783          	lh	a5,68(s4)
    80003e36:	f97795e3          	bne	a5,s7,80003dc0 <namex+0x54>
    if (ip->nlink == 0) {
    80003e3a:	04aa1783          	lh	a5,74(s4)
    80003e3e:	d7c5                	beqz	a5,80003de6 <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80003e40:	000b0563          	beqz	s6,80003e4a <namex+0xde>
    80003e44:	0004c783          	lbu	a5,0(s1)
    80003e48:	d7c5                	beqz	a5,80003df0 <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003e4a:	4601                	li	a2,0
    80003e4c:	85d6                	mv	a1,s5
    80003e4e:	8552                	mv	a0,s4
    80003e50:	e71ff0ef          	jal	80003cc0 <dirlookup>
    80003e54:	892a                	mv	s2,a0
    80003e56:	d14d                	beqz	a0,80003df8 <namex+0x8c>
    iunlockput(ip);
    80003e58:	8552                	mv	a0,s4
    80003e5a:	ad3ff0ef          	jal	8000392c <iunlockput>
    ip = next;
    80003e5e:	8a4a                	mv	s4,s2
  while (*path == '/')
    80003e60:	0004c783          	lbu	a5,0(s1)
    80003e64:	01379763          	bne	a5,s3,80003e72 <namex+0x106>
    path++;
    80003e68:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003e6a:	0004c783          	lbu	a5,0(s1)
    80003e6e:	ff378de3          	beq	a5,s3,80003e68 <namex+0xfc>
  if (*path == 0)
    80003e72:	c7a1                	beqz	a5,80003eba <namex+0x14e>
  while (*path != '/' && *path != 0)
    80003e74:	0004c783          	lbu	a5,0(s1)
    80003e78:	fd178713          	addi	a4,a5,-47
    80003e7c:	d359                	beqz	a4,80003e02 <namex+0x96>
    80003e7e:	d3d1                	beqz	a5,80003e02 <namex+0x96>
    80003e80:	8926                	mv	s2,s1
    path++;
    80003e82:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80003e84:	00094783          	lbu	a5,0(s2)
    80003e88:	fd178713          	addi	a4,a5,-47
    80003e8c:	c311                	beqz	a4,80003e90 <namex+0x124>
    80003e8e:	fbf5                	bnez	a5,80003e82 <namex+0x116>
  len = path - s;
    80003e90:	40990633          	sub	a2,s2,s1
    80003e94:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80003e98:	f7ac58e3          	bge	s8,s10,80003e08 <namex+0x9c>
    memmove(name, s, DIRSIZ);
    80003e9c:	8666                	mv	a2,s9
    80003e9e:	85a6                	mv	a1,s1
    80003ea0:	8556                	mv	a0,s5
    80003ea2:	ec9fc0ef          	jal	80000d6a <memmove>
  while (*path == '/')
    80003ea6:	00094783          	lbu	a5,0(s2)
    80003eaa:	84ca                	mv	s1,s2
    80003eac:	f7378be3          	beq	a5,s3,80003e22 <namex+0xb6>
    80003eb0:	bfb5                	j	80003e2c <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80003eb2:	00090463          	beqz	s2,80003eba <namex+0x14e>
    80003eb6:	84ca                	mv	s1,s2
    80003eb8:	bf95                	j	80003e2c <namex+0xc0>
  if (nameiparent) {
    80003eba:	f00b07e3          	beqz	s6,80003dc8 <namex+0x5c>
    iput(ip);
    80003ebe:	8552                	mv	a0,s4
    80003ec0:	99bff0ef          	jal	8000385a <iput>
    return 0;
    80003ec4:	4a01                	li	s4,0
    80003ec6:	b709                	j	80003dc8 <namex+0x5c>

0000000080003ec8 <dirlink>:
{
    80003ec8:	715d                	addi	sp,sp,-80
    80003eca:	e486                	sd	ra,72(sp)
    80003ecc:	e0a2                	sd	s0,64(sp)
    80003ece:	f84a                	sd	s2,48(sp)
    80003ed0:	ec56                	sd	s5,24(sp)
    80003ed2:	e85a                	sd	s6,16(sp)
    80003ed4:	0880                	addi	s0,sp,80
    80003ed6:	892a                	mv	s2,a0
    80003ed8:	8aae                	mv	s5,a1
    80003eda:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003edc:	4601                	li	a2,0
    80003ede:	de3ff0ef          	jal	80003cc0 <dirlookup>
    80003ee2:	ed1d                	bnez	a0,80003f20 <dirlink+0x58>
    80003ee4:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003ee6:	04c92483          	lw	s1,76(s2)
    80003eea:	c4b9                	beqz	s1,80003f38 <dirlink+0x70>
    80003eec:	f44e                	sd	s3,40(sp)
    80003eee:	f052                	sd	s4,32(sp)
    80003ef0:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ef2:	fb040a13          	addi	s4,s0,-80
    80003ef6:	49c1                	li	s3,16
    80003ef8:	874e                	mv	a4,s3
    80003efa:	86a6                	mv	a3,s1
    80003efc:	8652                	mv	a2,s4
    80003efe:	4581                	li	a1,0
    80003f00:	854a                	mv	a0,s2
    80003f02:	bb1ff0ef          	jal	80003ab2 <readi>
    80003f06:	03351163          	bne	a0,s3,80003f28 <dirlink+0x60>
    if (de.inum == 0)
    80003f0a:	fb045783          	lhu	a5,-80(s0)
    80003f0e:	c39d                	beqz	a5,80003f34 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003f10:	24c1                	addiw	s1,s1,16
    80003f12:	04c92783          	lw	a5,76(s2)
    80003f16:	fef4e1e3          	bltu	s1,a5,80003ef8 <dirlink+0x30>
    80003f1a:	79a2                	ld	s3,40(sp)
    80003f1c:	7a02                	ld	s4,32(sp)
    80003f1e:	a829                	j	80003f38 <dirlink+0x70>
    iput(ip);
    80003f20:	93bff0ef          	jal	8000385a <iput>
    return -1;
    80003f24:	557d                	li	a0,-1
    80003f26:	a83d                	j	80003f64 <dirlink+0x9c>
      panic("dirlink read");
    80003f28:	00004517          	auipc	a0,0x4
    80003f2c:	5c850513          	addi	a0,a0,1480 # 800084f0 <etext+0x4f0>
    80003f30:	927fc0ef          	jal	80000856 <panic>
    80003f34:	79a2                	ld	s3,40(sp)
    80003f36:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003f38:	4639                	li	a2,14
    80003f3a:	85d6                	mv	a1,s5
    80003f3c:	fb240513          	addi	a0,s0,-78
    80003f40:	ed9fc0ef          	jal	80000e18 <strncpy>
  de.inum = inum;
    80003f44:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003f48:	4741                	li	a4,16
    80003f4a:	86a6                	mv	a3,s1
    80003f4c:	fb040613          	addi	a2,s0,-80
    80003f50:	4581                	li	a1,0
    80003f52:	854a                	mv	a0,s2
    80003f54:	c51ff0ef          	jal	80003ba4 <writei>
    80003f58:	1541                	addi	a0,a0,-16
    80003f5a:	00a03533          	snez	a0,a0
    80003f5e:	40a0053b          	negw	a0,a0
    80003f62:	74e2                	ld	s1,56(sp)
}
    80003f64:	60a6                	ld	ra,72(sp)
    80003f66:	6406                	ld	s0,64(sp)
    80003f68:	7942                	ld	s2,48(sp)
    80003f6a:	6ae2                	ld	s5,24(sp)
    80003f6c:	6b42                	ld	s6,16(sp)
    80003f6e:	6161                	addi	sp,sp,80
    80003f70:	8082                	ret

0000000080003f72 <namei>:

struct inode *
namei(char *path)
{
    80003f72:	1101                	addi	sp,sp,-32
    80003f74:	ec06                	sd	ra,24(sp)
    80003f76:	e822                	sd	s0,16(sp)
    80003f78:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003f7a:	fe040613          	addi	a2,s0,-32
    80003f7e:	4581                	li	a1,0
    80003f80:	dedff0ef          	jal	80003d6c <namex>
}
    80003f84:	60e2                	ld	ra,24(sp)
    80003f86:	6442                	ld	s0,16(sp)
    80003f88:	6105                	addi	sp,sp,32
    80003f8a:	8082                	ret

0000000080003f8c <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003f8c:	1141                	addi	sp,sp,-16
    80003f8e:	e406                	sd	ra,8(sp)
    80003f90:	e022                	sd	s0,0(sp)
    80003f92:	0800                	addi	s0,sp,16
    80003f94:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003f96:	4585                	li	a1,1
    80003f98:	dd5ff0ef          	jal	80003d6c <namex>
}
    80003f9c:	60a2                	ld	ra,8(sp)
    80003f9e:	6402                	ld	s0,0(sp)
    80003fa0:	0141                	addi	sp,sp,16
    80003fa2:	8082                	ret

0000000080003fa4 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003fa4:	1101                	addi	sp,sp,-32
    80003fa6:	ec06                	sd	ra,24(sp)
    80003fa8:	e822                	sd	s0,16(sp)
    80003faa:	e426                	sd	s1,8(sp)
    80003fac:	e04a                	sd	s2,0(sp)
    80003fae:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003fb0:	00021917          	auipc	s2,0x21
    80003fb4:	c7890913          	addi	s2,s2,-904 # 80024c28 <log>
    80003fb8:	01892583          	lw	a1,24(s2)
    80003fbc:	02492503          	lw	a0,36(s2)
    80003fc0:	ff9fe0ef          	jal	80002fb8 <bread>
    80003fc4:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003fc6:	02c92603          	lw	a2,44(s2)
    80003fca:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003fcc:	00c05f63          	blez	a2,80003fea <write_head+0x46>
    80003fd0:	00021717          	auipc	a4,0x21
    80003fd4:	c8870713          	addi	a4,a4,-888 # 80024c58 <log+0x30>
    80003fd8:	87aa                	mv	a5,a0
    80003fda:	060a                	slli	a2,a2,0x2
    80003fdc:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003fde:	4314                	lw	a3,0(a4)
    80003fe0:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003fe2:	0711                	addi	a4,a4,4
    80003fe4:	0791                	addi	a5,a5,4
    80003fe6:	fec79ce3          	bne	a5,a2,80003fde <write_head+0x3a>
  }
  bwrite(buf);
    80003fea:	8526                	mv	a0,s1
    80003fec:	8a2ff0ef          	jal	8000308e <bwrite>
  brelse(buf);
    80003ff0:	8526                	mv	a0,s1
    80003ff2:	8ceff0ef          	jal	800030c0 <brelse>
}
    80003ff6:	60e2                	ld	ra,24(sp)
    80003ff8:	6442                	ld	s0,16(sp)
    80003ffa:	64a2                	ld	s1,8(sp)
    80003ffc:	6902                	ld	s2,0(sp)
    80003ffe:	6105                	addi	sp,sp,32
    80004000:	8082                	ret

0000000080004002 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004002:	00021797          	auipc	a5,0x21
    80004006:	c527a783          	lw	a5,-942(a5) # 80024c54 <log+0x2c>
    8000400a:	0cf05163          	blez	a5,800040cc <install_trans+0xca>
{
    8000400e:	715d                	addi	sp,sp,-80
    80004010:	e486                	sd	ra,72(sp)
    80004012:	e0a2                	sd	s0,64(sp)
    80004014:	fc26                	sd	s1,56(sp)
    80004016:	f84a                	sd	s2,48(sp)
    80004018:	f44e                	sd	s3,40(sp)
    8000401a:	f052                	sd	s4,32(sp)
    8000401c:	ec56                	sd	s5,24(sp)
    8000401e:	e85a                	sd	s6,16(sp)
    80004020:	e45e                	sd	s7,8(sp)
    80004022:	e062                	sd	s8,0(sp)
    80004024:	0880                	addi	s0,sp,80
    80004026:	8b2a                	mv	s6,a0
    80004028:	00021a97          	auipc	s5,0x21
    8000402c:	c30a8a93          	addi	s5,s5,-976 # 80024c58 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004030:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004032:	00004c17          	auipc	s8,0x4
    80004036:	4cec0c13          	addi	s8,s8,1230 # 80008500 <etext+0x500>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    8000403a:	00021a17          	auipc	s4,0x21
    8000403e:	beea0a13          	addi	s4,s4,-1042 # 80024c28 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80004042:	40000b93          	li	s7,1024
    80004046:	a025                	j	8000406e <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004048:	000aa603          	lw	a2,0(s5)
    8000404c:	85ce                	mv	a1,s3
    8000404e:	8562                	mv	a0,s8
    80004050:	cdcfc0ef          	jal	8000052c <printk>
    80004054:	a839                	j	80004072 <install_trans+0x70>
    brelse(lbuf);
    80004056:	854a                	mv	a0,s2
    80004058:	868ff0ef          	jal	800030c0 <brelse>
    brelse(dbuf);
    8000405c:	8526                	mv	a0,s1
    8000405e:	862ff0ef          	jal	800030c0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004062:	2985                	addiw	s3,s3,1
    80004064:	0a91                	addi	s5,s5,4
    80004066:	02ca2783          	lw	a5,44(s4)
    8000406a:	04f9d563          	bge	s3,a5,800040b4 <install_trans+0xb2>
    if (recovering) {
    8000406e:	fc0b1de3          	bnez	s6,80004048 <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80004072:	018a2583          	lw	a1,24(s4)
    80004076:	013585bb          	addw	a1,a1,s3
    8000407a:	2585                	addiw	a1,a1,1
    8000407c:	024a2503          	lw	a0,36(s4)
    80004080:	f39fe0ef          	jal	80002fb8 <bread>
    80004084:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80004086:	000aa583          	lw	a1,0(s5)
    8000408a:	024a2503          	lw	a0,36(s4)
    8000408e:	f2bfe0ef          	jal	80002fb8 <bread>
    80004092:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80004094:	865e                	mv	a2,s7
    80004096:	05890593          	addi	a1,s2,88
    8000409a:	05850513          	addi	a0,a0,88
    8000409e:	ccdfc0ef          	jal	80000d6a <memmove>
    bwrite(dbuf);                           // write dst to disk
    800040a2:	8526                	mv	a0,s1
    800040a4:	febfe0ef          	jal	8000308e <bwrite>
    if (recovering == 0)
    800040a8:	fa0b17e3          	bnez	s6,80004056 <install_trans+0x54>
      bunpin(dbuf);
    800040ac:	8526                	mv	a0,s1
    800040ae:	8caff0ef          	jal	80003178 <bunpin>
    800040b2:	b755                	j	80004056 <install_trans+0x54>
}
    800040b4:	60a6                	ld	ra,72(sp)
    800040b6:	6406                	ld	s0,64(sp)
    800040b8:	74e2                	ld	s1,56(sp)
    800040ba:	7942                	ld	s2,48(sp)
    800040bc:	79a2                	ld	s3,40(sp)
    800040be:	7a02                	ld	s4,32(sp)
    800040c0:	6ae2                	ld	s5,24(sp)
    800040c2:	6b42                	ld	s6,16(sp)
    800040c4:	6ba2                	ld	s7,8(sp)
    800040c6:	6c02                	ld	s8,0(sp)
    800040c8:	6161                	addi	sp,sp,80
    800040ca:	8082                	ret
    800040cc:	8082                	ret

00000000800040ce <initlog>:
{
    800040ce:	7179                	addi	sp,sp,-48
    800040d0:	f406                	sd	ra,40(sp)
    800040d2:	f022                	sd	s0,32(sp)
    800040d4:	ec26                	sd	s1,24(sp)
    800040d6:	e84a                	sd	s2,16(sp)
    800040d8:	e44e                	sd	s3,8(sp)
    800040da:	1800                	addi	s0,sp,48
    800040dc:	84aa                	mv	s1,a0
    800040de:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800040e0:	00021917          	auipc	s2,0x21
    800040e4:	b4890913          	addi	s2,s2,-1208 # 80024c28 <log>
    800040e8:	00004597          	auipc	a1,0x4
    800040ec:	43858593          	addi	a1,a1,1080 # 80008520 <etext+0x520>
    800040f0:	854a                	mv	a0,s2
    800040f2:	ad9fc0ef          	jal	80000bca <initlock>
  log.start = sb->logstart;
    800040f6:	0149a583          	lw	a1,20(s3)
    800040fa:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    800040fe:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80004102:	8526                	mv	a0,s1
    80004104:	eb5fe0ef          	jal	80002fb8 <bread>
  log.lh.n = lh->n;
    80004108:	4d30                	lw	a2,88(a0)
    8000410a:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    8000410e:	00c05f63          	blez	a2,8000412c <initlog+0x5e>
    80004112:	87aa                	mv	a5,a0
    80004114:	00021717          	auipc	a4,0x21
    80004118:	b4470713          	addi	a4,a4,-1212 # 80024c58 <log+0x30>
    8000411c:	060a                	slli	a2,a2,0x2
    8000411e:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004120:	4ff4                	lw	a3,92(a5)
    80004122:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80004124:	0791                	addi	a5,a5,4
    80004126:	0711                	addi	a4,a4,4
    80004128:	fec79ce3          	bne	a5,a2,80004120 <initlog+0x52>
  brelse(buf);
    8000412c:	f95fe0ef          	jal	800030c0 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80004130:	4505                	li	a0,1
    80004132:	ed1ff0ef          	jal	80004002 <install_trans>
  log.lh.n = 0;
    80004136:	00021797          	auipc	a5,0x21
    8000413a:	b007af23          	sw	zero,-1250(a5) # 80024c54 <log+0x2c>
  write_head(); // clear the log
    8000413e:	e67ff0ef          	jal	80003fa4 <write_head>
}
    80004142:	70a2                	ld	ra,40(sp)
    80004144:	7402                	ld	s0,32(sp)
    80004146:	64e2                	ld	s1,24(sp)
    80004148:	6942                	ld	s2,16(sp)
    8000414a:	69a2                	ld	s3,8(sp)
    8000414c:	6145                	addi	sp,sp,48
    8000414e:	8082                	ret

0000000080004150 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80004150:	1101                	addi	sp,sp,-32
    80004152:	ec06                	sd	ra,24(sp)
    80004154:	e822                	sd	s0,16(sp)
    80004156:	e426                	sd	s1,8(sp)
    80004158:	e04a                	sd	s2,0(sp)
    8000415a:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    8000415c:	00021517          	auipc	a0,0x21
    80004160:	acc50513          	addi	a0,a0,-1332 # 80024c28 <log>
    80004164:	ae7fc0ef          	jal	80000c4a <acquire>
  while (1) {
    if (log.committing) {
    80004168:	00021497          	auipc	s1,0x21
    8000416c:	ac048493          	addi	s1,s1,-1344 # 80024c28 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80004170:	4979                	li	s2,30
    80004172:	a821                	j	8000418a <begin_op+0x3a>
      sleep_prepare(&log);
    80004174:	8526                	mv	a0,s1
    80004176:	e6bfd0ef          	jal	80001fe0 <sleep_prepare>
      release(&log.lock);
    8000417a:	8526                	mv	a0,s1
    8000417c:	b57fc0ef          	jal	80000cd2 <release>
      sleep();
    80004180:	e9dfd0ef          	jal	8000201c <sleep>
      acquire(&log.lock);
    80004184:	8526                	mv	a0,s1
    80004186:	ac5fc0ef          	jal	80000c4a <acquire>
    if (log.committing) {
    8000418a:	509c                	lw	a5,32(s1)
    8000418c:	f7e5                	bnez	a5,80004174 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    8000418e:	4cd8                	lw	a4,28(s1)
    80004190:	2705                	addiw	a4,a4,1
    80004192:	0027179b          	slliw	a5,a4,0x2
    80004196:	9fb9                	addw	a5,a5,a4
    80004198:	0017979b          	slliw	a5,a5,0x1
    8000419c:	54d4                	lw	a3,44(s1)
    8000419e:	9fb5                	addw	a5,a5,a3
    800041a0:	00f95e63          	bge	s2,a5,800041bc <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    800041a4:	8526                	mv	a0,s1
    800041a6:	e3bfd0ef          	jal	80001fe0 <sleep_prepare>
      release(&log.lock);
    800041aa:	8526                	mv	a0,s1
    800041ac:	b27fc0ef          	jal	80000cd2 <release>
      sleep();
    800041b0:	e6dfd0ef          	jal	8000201c <sleep>
      acquire(&log.lock);
    800041b4:	8526                	mv	a0,s1
    800041b6:	a95fc0ef          	jal	80000c4a <acquire>
    800041ba:	bfc1                	j	8000418a <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    800041bc:	00021797          	auipc	a5,0x21
    800041c0:	a8e7a423          	sw	a4,-1400(a5) # 80024c44 <log+0x1c>
      release(&log.lock);
    800041c4:	00021517          	auipc	a0,0x21
    800041c8:	a6450513          	addi	a0,a0,-1436 # 80024c28 <log>
    800041cc:	b07fc0ef          	jal	80000cd2 <release>
      break;
    }
  }
}
    800041d0:	60e2                	ld	ra,24(sp)
    800041d2:	6442                	ld	s0,16(sp)
    800041d4:	64a2                	ld	s1,8(sp)
    800041d6:	6902                	ld	s2,0(sp)
    800041d8:	6105                	addi	sp,sp,32
    800041da:	8082                	ret

00000000800041dc <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    800041dc:	7139                	addi	sp,sp,-64
    800041de:	fc06                	sd	ra,56(sp)
    800041e0:	f822                	sd	s0,48(sp)
    800041e2:	f426                	sd	s1,40(sp)
    800041e4:	f04a                	sd	s2,32(sp)
    800041e6:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    800041e8:	00021497          	auipc	s1,0x21
    800041ec:	a4048493          	addi	s1,s1,-1472 # 80024c28 <log>
    800041f0:	8526                	mv	a0,s1
    800041f2:	a59fc0ef          	jal	80000c4a <acquire>
  log.outstanding -= 1;
    800041f6:	4cdc                	lw	a5,28(s1)
    800041f8:	37fd                	addiw	a5,a5,-1
    800041fa:	893e                	mv	s2,a5
    800041fc:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    800041fe:	509c                	lw	a5,32(s1)
    80004200:	e3b1                	bnez	a5,80004244 <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    80004202:	04091a63          	bnez	s2,80004256 <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    80004206:	00021497          	auipc	s1,0x21
    8000420a:	a2248493          	addi	s1,s1,-1502 # 80024c28 <log>
    8000420e:	4785                	li	a5,1
    80004210:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004212:	8526                	mv	a0,s1
    80004214:	abffc0ef          	jal	80000cd2 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80004218:	54dc                	lw	a5,44(s1)
    8000421a:	06f04063          	bgtz	a5,8000427a <end_op+0x9e>
    acquire(&log.lock);
    8000421e:	00021497          	auipc	s1,0x21
    80004222:	a0a48493          	addi	s1,s1,-1526 # 80024c28 <log>
    80004226:	8526                	mv	a0,s1
    80004228:	a23fc0ef          	jal	80000c4a <acquire>
    log.committing = 0;
    8000422c:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    80004230:	549c                	lw	a5,40(s1)
    80004232:	2785                	addiw	a5,a5,1
    80004234:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    80004236:	8526                	mv	a0,s1
    80004238:	e15fd0ef          	jal	8000204c <wakeup>
    release(&log.lock);
    8000423c:	8526                	mv	a0,s1
    8000423e:	a95fc0ef          	jal	80000cd2 <release>
}
    80004242:	a035                	j	8000426e <end_op+0x92>
    80004244:	ec4e                	sd	s3,24(sp)
    80004246:	e852                	sd	s4,16(sp)
    80004248:	e456                	sd	s5,8(sp)
    panic("log.committing");
    8000424a:	00004517          	auipc	a0,0x4
    8000424e:	2de50513          	addi	a0,a0,734 # 80008528 <etext+0x528>
    80004252:	e04fc0ef          	jal	80000856 <panic>
    wakeup(&log);
    80004256:	00021517          	auipc	a0,0x21
    8000425a:	9d250513          	addi	a0,a0,-1582 # 80024c28 <log>
    8000425e:	deffd0ef          	jal	8000204c <wakeup>
  release(&log.lock);
    80004262:	00021517          	auipc	a0,0x21
    80004266:	9c650513          	addi	a0,a0,-1594 # 80024c28 <log>
    8000426a:	a69fc0ef          	jal	80000cd2 <release>
}
    8000426e:	70e2                	ld	ra,56(sp)
    80004270:	7442                	ld	s0,48(sp)
    80004272:	74a2                	ld	s1,40(sp)
    80004274:	7902                	ld	s2,32(sp)
    80004276:	6121                	addi	sp,sp,64
    80004278:	8082                	ret
    8000427a:	ec4e                	sd	s3,24(sp)
    8000427c:	e852                	sd	s4,16(sp)
    8000427e:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80004280:	00021a97          	auipc	s5,0x21
    80004284:	9d8a8a93          	addi	s5,s5,-1576 # 80024c58 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    80004288:	00021a17          	auipc	s4,0x21
    8000428c:	9a0a0a13          	addi	s4,s4,-1632 # 80024c28 <log>
    80004290:	018a2583          	lw	a1,24(s4)
    80004294:	012585bb          	addw	a1,a1,s2
    80004298:	2585                	addiw	a1,a1,1
    8000429a:	024a2503          	lw	a0,36(s4)
    8000429e:	d1bfe0ef          	jal	80002fb8 <bread>
    800042a2:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800042a4:	000aa583          	lw	a1,0(s5)
    800042a8:	024a2503          	lw	a0,36(s4)
    800042ac:	d0dfe0ef          	jal	80002fb8 <bread>
    800042b0:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800042b2:	40000613          	li	a2,1024
    800042b6:	05850593          	addi	a1,a0,88
    800042ba:	05848513          	addi	a0,s1,88
    800042be:	aadfc0ef          	jal	80000d6a <memmove>
    bwrite(to); // write the log
    800042c2:	8526                	mv	a0,s1
    800042c4:	dcbfe0ef          	jal	8000308e <bwrite>
    brelse(from);
    800042c8:	854e                	mv	a0,s3
    800042ca:	df7fe0ef          	jal	800030c0 <brelse>
    brelse(to);
    800042ce:	8526                	mv	a0,s1
    800042d0:	df1fe0ef          	jal	800030c0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800042d4:	2905                	addiw	s2,s2,1
    800042d6:	0a91                	addi	s5,s5,4
    800042d8:	02ca2783          	lw	a5,44(s4)
    800042dc:	faf94ae3          	blt	s2,a5,80004290 <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    800042e0:	cc5ff0ef          	jal	80003fa4 <write_head>
    install_trans(0); // Now install writes to home locations
    800042e4:	4501                	li	a0,0
    800042e6:	d1dff0ef          	jal	80004002 <install_trans>
    log.lh.n = 0;
    800042ea:	00021797          	auipc	a5,0x21
    800042ee:	9607a523          	sw	zero,-1686(a5) # 80024c54 <log+0x2c>
    write_head(); // Erase the transaction from the log
    800042f2:	cb3ff0ef          	jal	80003fa4 <write_head>
    800042f6:	69e2                	ld	s3,24(sp)
    800042f8:	6a42                	ld	s4,16(sp)
    800042fa:	6aa2                	ld	s5,8(sp)
    800042fc:	b70d                	j	8000421e <end_op+0x42>

00000000800042fe <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    800042fe:	1101                	addi	sp,sp,-32
    80004300:	ec06                	sd	ra,24(sp)
    80004302:	e822                	sd	s0,16(sp)
    80004304:	e426                	sd	s1,8(sp)
    80004306:	1000                	addi	s0,sp,32
    80004308:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    8000430a:	00021517          	auipc	a0,0x21
    8000430e:	91e50513          	addi	a0,a0,-1762 # 80024c28 <log>
    80004312:	939fc0ef          	jal	80000c4a <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80004316:	00021617          	auipc	a2,0x21
    8000431a:	93e62603          	lw	a2,-1730(a2) # 80024c54 <log+0x2c>
    8000431e:	47f5                	li	a5,29
    80004320:	04c7cd63          	blt	a5,a2,8000437a <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004324:	00021797          	auipc	a5,0x21
    80004328:	9207a783          	lw	a5,-1760(a5) # 80024c44 <log+0x1c>
    8000432c:	04f05d63          	blez	a5,80004386 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004330:	4781                	li	a5,0
    80004332:	06c05063          	blez	a2,80004392 <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    80004336:	44cc                	lw	a1,12(s1)
    80004338:	00021717          	auipc	a4,0x21
    8000433c:	92070713          	addi	a4,a4,-1760 # 80024c58 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80004340:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    80004342:	4314                	lw	a3,0(a4)
    80004344:	04b68763          	beq	a3,a1,80004392 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    80004348:	2785                	addiw	a5,a5,1
    8000434a:	0711                	addi	a4,a4,4
    8000434c:	fef61be3          	bne	a2,a5,80004342 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004350:	060a                	slli	a2,a2,0x2
    80004352:	02060613          	addi	a2,a2,32
    80004356:	00021797          	auipc	a5,0x21
    8000435a:	8d278793          	addi	a5,a5,-1838 # 80024c28 <log>
    8000435e:	97b2                	add	a5,a5,a2
    80004360:	44d8                	lw	a4,12(s1)
    80004362:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80004364:	8526                	mv	a0,s1
    80004366:	ddffe0ef          	jal	80003144 <bpin>
    log.lh.n++;
    8000436a:	00021717          	auipc	a4,0x21
    8000436e:	8be70713          	addi	a4,a4,-1858 # 80024c28 <log>
    80004372:	575c                	lw	a5,44(a4)
    80004374:	2785                	addiw	a5,a5,1
    80004376:	d75c                	sw	a5,44(a4)
    80004378:	a815                	j	800043ac <log_write+0xae>
    panic("too big a transaction");
    8000437a:	00004517          	auipc	a0,0x4
    8000437e:	1be50513          	addi	a0,a0,446 # 80008538 <etext+0x538>
    80004382:	cd4fc0ef          	jal	80000856 <panic>
    panic("log_write outside of trans");
    80004386:	00004517          	auipc	a0,0x4
    8000438a:	1ca50513          	addi	a0,a0,458 # 80008550 <etext+0x550>
    8000438e:	cc8fc0ef          	jal	80000856 <panic>
  log.lh.block[i] = b->blockno;
    80004392:	00279693          	slli	a3,a5,0x2
    80004396:	02068693          	addi	a3,a3,32
    8000439a:	00021717          	auipc	a4,0x21
    8000439e:	88e70713          	addi	a4,a4,-1906 # 80024c28 <log>
    800043a2:	9736                	add	a4,a4,a3
    800043a4:	44d4                	lw	a3,12(s1)
    800043a6:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    800043a8:	faf60ee3          	beq	a2,a5,80004364 <log_write+0x66>
  }
  release(&log.lock);
    800043ac:	00021517          	auipc	a0,0x21
    800043b0:	87c50513          	addi	a0,a0,-1924 # 80024c28 <log>
    800043b4:	91ffc0ef          	jal	80000cd2 <release>
}
    800043b8:	60e2                	ld	ra,24(sp)
    800043ba:	6442                	ld	s0,16(sp)
    800043bc:	64a2                	ld	s1,8(sp)
    800043be:	6105                	addi	sp,sp,32
    800043c0:	8082                	ret

00000000800043c2 <sys_sync>:

uint64
sys_sync(void)
{
    800043c2:	1101                	addi	sp,sp,-32
    800043c4:	ec06                	sd	ra,24(sp)
    800043c6:	e822                	sd	s0,16(sp)
    800043c8:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800043ca:	00021517          	auipc	a0,0x21
    800043ce:	85e50513          	addi	a0,a0,-1954 # 80024c28 <log>
    800043d2:	879fc0ef          	jal	80000c4a <acquire>
  if (log.committing || log.outstanding > 0) {
    800043d6:	00021797          	auipc	a5,0x21
    800043da:	8727a783          	lw	a5,-1934(a5) # 80024c48 <log+0x20>
    800043de:	e799                	bnez	a5,800043ec <sys_sync+0x2a>
    800043e0:	00021797          	auipc	a5,0x21
    800043e4:	8647a783          	lw	a5,-1948(a5) # 80024c44 <log+0x1c>
    800043e8:	02f05c63          	blez	a5,80004420 <sys_sync+0x5e>
    800043ec:	e426                	sd	s1,8(sp)
    800043ee:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    800043f0:	00021917          	auipc	s2,0x21
    800043f4:	86092903          	lw	s2,-1952(s2) # 80024c50 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    800043f8:	00021497          	auipc	s1,0x21
    800043fc:	83048493          	addi	s1,s1,-2000 # 80024c28 <log>
    80004400:	8526                	mv	a0,s1
    80004402:	bdffd0ef          	jal	80001fe0 <sleep_prepare>
      release(&log.lock);
    80004406:	8526                	mv	a0,s1
    80004408:	8cbfc0ef          	jal	80000cd2 <release>
      sleep();
    8000440c:	c11fd0ef          	jal	8000201c <sleep>
      acquire(&log.lock);
    80004410:	8526                	mv	a0,s1
    80004412:	839fc0ef          	jal	80000c4a <acquire>
    while (log.ncommit < n) {
    80004416:	549c                	lw	a5,40(s1)
    80004418:	fef954e3          	bge	s2,a5,80004400 <sys_sync+0x3e>
    8000441c:	64a2                	ld	s1,8(sp)
    8000441e:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    80004420:	00021517          	auipc	a0,0x21
    80004424:	80850513          	addi	a0,a0,-2040 # 80024c28 <log>
    80004428:	8abfc0ef          	jal	80000cd2 <release>
  return 0;
}
    8000442c:	4501                	li	a0,0
    8000442e:	60e2                	ld	ra,24(sp)
    80004430:	6442                	ld	s0,16(sp)
    80004432:	6105                	addi	sp,sp,32
    80004434:	8082                	ret

0000000080004436 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004436:	1101                	addi	sp,sp,-32
    80004438:	ec06                	sd	ra,24(sp)
    8000443a:	e822                	sd	s0,16(sp)
    8000443c:	e426                	sd	s1,8(sp)
    8000443e:	e04a                	sd	s2,0(sp)
    80004440:	1000                	addi	s0,sp,32
    80004442:	84aa                	mv	s1,a0
    80004444:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004446:	00004597          	auipc	a1,0x4
    8000444a:	12a58593          	addi	a1,a1,298 # 80008570 <etext+0x570>
    8000444e:	0521                	addi	a0,a0,8
    80004450:	f7afc0ef          	jal	80000bca <initlock>
  lk->name = name;
    80004454:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004458:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000445c:	0204a423          	sw	zero,40(s1)
}
    80004460:	60e2                	ld	ra,24(sp)
    80004462:	6442                	ld	s0,16(sp)
    80004464:	64a2                	ld	s1,8(sp)
    80004466:	6902                	ld	s2,0(sp)
    80004468:	6105                	addi	sp,sp,32
    8000446a:	8082                	ret

000000008000446c <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    8000446c:	1101                	addi	sp,sp,-32
    8000446e:	ec06                	sd	ra,24(sp)
    80004470:	e822                	sd	s0,16(sp)
    80004472:	e426                	sd	s1,8(sp)
    80004474:	e04a                	sd	s2,0(sp)
    80004476:	1000                	addi	s0,sp,32
    80004478:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000447a:	00850913          	addi	s2,a0,8
    8000447e:	854a                	mv	a0,s2
    80004480:	fcafc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    80004484:	409c                	lw	a5,0(s1)
    80004486:	cf91                	beqz	a5,800044a2 <acquiresleep+0x36>
    sleep_prepare(lk);
    80004488:	8526                	mv	a0,s1
    8000448a:	b57fd0ef          	jal	80001fe0 <sleep_prepare>
    release(&lk->lk);
    8000448e:	854a                	mv	a0,s2
    80004490:	843fc0ef          	jal	80000cd2 <release>
    sleep();
    80004494:	b89fd0ef          	jal	8000201c <sleep>
    acquire(&lk->lk);
    80004498:	854a                	mv	a0,s2
    8000449a:	fb0fc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    8000449e:	409c                	lw	a5,0(s1)
    800044a0:	f7e5                	bnez	a5,80004488 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    800044a2:	4785                	li	a5,1
    800044a4:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800044a6:	cc4fd0ef          	jal	8000196a <myproc>
    800044aa:	595c                	lw	a5,52(a0)
    800044ac:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800044ae:	854a                	mv	a0,s2
    800044b0:	823fc0ef          	jal	80000cd2 <release>
}
    800044b4:	60e2                	ld	ra,24(sp)
    800044b6:	6442                	ld	s0,16(sp)
    800044b8:	64a2                	ld	s1,8(sp)
    800044ba:	6902                	ld	s2,0(sp)
    800044bc:	6105                	addi	sp,sp,32
    800044be:	8082                	ret

00000000800044c0 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800044c0:	1101                	addi	sp,sp,-32
    800044c2:	ec06                	sd	ra,24(sp)
    800044c4:	e822                	sd	s0,16(sp)
    800044c6:	e426                	sd	s1,8(sp)
    800044c8:	e04a                	sd	s2,0(sp)
    800044ca:	1000                	addi	s0,sp,32
    800044cc:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800044ce:	00850913          	addi	s2,a0,8
    800044d2:	854a                	mv	a0,s2
    800044d4:	f76fc0ef          	jal	80000c4a <acquire>
  lk->locked = 0;
    800044d8:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800044dc:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800044e0:	8526                	mv	a0,s1
    800044e2:	b6bfd0ef          	jal	8000204c <wakeup>
  release(&lk->lk);
    800044e6:	854a                	mv	a0,s2
    800044e8:	feafc0ef          	jal	80000cd2 <release>
}
    800044ec:	60e2                	ld	ra,24(sp)
    800044ee:	6442                	ld	s0,16(sp)
    800044f0:	64a2                	ld	s1,8(sp)
    800044f2:	6902                	ld	s2,0(sp)
    800044f4:	6105                	addi	sp,sp,32
    800044f6:	8082                	ret

00000000800044f8 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800044f8:	7179                	addi	sp,sp,-48
    800044fa:	f406                	sd	ra,40(sp)
    800044fc:	f022                	sd	s0,32(sp)
    800044fe:	ec26                	sd	s1,24(sp)
    80004500:	e84a                	sd	s2,16(sp)
    80004502:	1800                	addi	s0,sp,48
    80004504:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    80004506:	00850913          	addi	s2,a0,8
    8000450a:	854a                	mv	a0,s2
    8000450c:	f3efc0ef          	jal	80000c4a <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004510:	409c                	lw	a5,0(s1)
    80004512:	ef81                	bnez	a5,8000452a <holdingsleep+0x32>
    80004514:	4481                	li	s1,0
  release(&lk->lk);
    80004516:	854a                	mv	a0,s2
    80004518:	fbafc0ef          	jal	80000cd2 <release>
  return r;
}
    8000451c:	8526                	mv	a0,s1
    8000451e:	70a2                	ld	ra,40(sp)
    80004520:	7402                	ld	s0,32(sp)
    80004522:	64e2                	ld	s1,24(sp)
    80004524:	6942                	ld	s2,16(sp)
    80004526:	6145                	addi	sp,sp,48
    80004528:	8082                	ret
    8000452a:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    8000452c:	0284a983          	lw	s3,40(s1)
    80004530:	c3afd0ef          	jal	8000196a <myproc>
    80004534:	5944                	lw	s1,52(a0)
    80004536:	413484b3          	sub	s1,s1,s3
    8000453a:	0014b493          	seqz	s1,s1
    8000453e:	69a2                	ld	s3,8(sp)
    80004540:	bfd9                	j	80004516 <holdingsleep+0x1e>

0000000080004542 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004542:	1141                	addi	sp,sp,-16
    80004544:	e406                	sd	ra,8(sp)
    80004546:	e022                	sd	s0,0(sp)
    80004548:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000454a:	00004597          	auipc	a1,0x4
    8000454e:	03658593          	addi	a1,a1,54 # 80008580 <etext+0x580>
    80004552:	00021517          	auipc	a0,0x21
    80004556:	81e50513          	addi	a0,a0,-2018 # 80024d70 <ftable>
    8000455a:	e70fc0ef          	jal	80000bca <initlock>
}
    8000455e:	60a2                	ld	ra,8(sp)
    80004560:	6402                	ld	s0,0(sp)
    80004562:	0141                	addi	sp,sp,16
    80004564:	8082                	ret

0000000080004566 <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    80004566:	1101                	addi	sp,sp,-32
    80004568:	ec06                	sd	ra,24(sp)
    8000456a:	e822                	sd	s0,16(sp)
    8000456c:	e426                	sd	s1,8(sp)
    8000456e:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004570:	00021517          	auipc	a0,0x21
    80004574:	80050513          	addi	a0,a0,-2048 # 80024d70 <ftable>
    80004578:	ed2fc0ef          	jal	80000c4a <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    8000457c:	00021497          	auipc	s1,0x21
    80004580:	80c48493          	addi	s1,s1,-2036 # 80024d88 <ftable+0x18>
    80004584:	00021717          	auipc	a4,0x21
    80004588:	7a470713          	addi	a4,a4,1956 # 80025d28 <disk>
    if (f->ref == 0) {
    8000458c:	40dc                	lw	a5,4(s1)
    8000458e:	cf89                	beqz	a5,800045a8 <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004590:	02848493          	addi	s1,s1,40
    80004594:	fee49ce3          	bne	s1,a4,8000458c <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004598:	00020517          	auipc	a0,0x20
    8000459c:	7d850513          	addi	a0,a0,2008 # 80024d70 <ftable>
    800045a0:	f32fc0ef          	jal	80000cd2 <release>
  return 0;
    800045a4:	4481                	li	s1,0
    800045a6:	a809                	j	800045b8 <filealloc+0x52>
      f->ref = 1;
    800045a8:	4785                	li	a5,1
    800045aa:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800045ac:	00020517          	auipc	a0,0x20
    800045b0:	7c450513          	addi	a0,a0,1988 # 80024d70 <ftable>
    800045b4:	f1efc0ef          	jal	80000cd2 <release>
}
    800045b8:	8526                	mv	a0,s1
    800045ba:	60e2                	ld	ra,24(sp)
    800045bc:	6442                	ld	s0,16(sp)
    800045be:	64a2                	ld	s1,8(sp)
    800045c0:	6105                	addi	sp,sp,32
    800045c2:	8082                	ret

00000000800045c4 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    800045c4:	1101                	addi	sp,sp,-32
    800045c6:	ec06                	sd	ra,24(sp)
    800045c8:	e822                	sd	s0,16(sp)
    800045ca:	e426                	sd	s1,8(sp)
    800045cc:	1000                	addi	s0,sp,32
    800045ce:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800045d0:	00020517          	auipc	a0,0x20
    800045d4:	7a050513          	addi	a0,a0,1952 # 80024d70 <ftable>
    800045d8:	e72fc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    800045dc:	40dc                	lw	a5,4(s1)
    800045de:	02f05063          	blez	a5,800045fe <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800045e2:	2785                	addiw	a5,a5,1
    800045e4:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800045e6:	00020517          	auipc	a0,0x20
    800045ea:	78a50513          	addi	a0,a0,1930 # 80024d70 <ftable>
    800045ee:	ee4fc0ef          	jal	80000cd2 <release>
  return f;
}
    800045f2:	8526                	mv	a0,s1
    800045f4:	60e2                	ld	ra,24(sp)
    800045f6:	6442                	ld	s0,16(sp)
    800045f8:	64a2                	ld	s1,8(sp)
    800045fa:	6105                	addi	sp,sp,32
    800045fc:	8082                	ret
    panic("filedup");
    800045fe:	00004517          	auipc	a0,0x4
    80004602:	f8a50513          	addi	a0,a0,-118 # 80008588 <etext+0x588>
    80004606:	a50fc0ef          	jal	80000856 <panic>

000000008000460a <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    8000460a:	7139                	addi	sp,sp,-64
    8000460c:	fc06                	sd	ra,56(sp)
    8000460e:	f822                	sd	s0,48(sp)
    80004610:	f426                	sd	s1,40(sp)
    80004612:	0080                	addi	s0,sp,64
    80004614:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004616:	00020517          	auipc	a0,0x20
    8000461a:	75a50513          	addi	a0,a0,1882 # 80024d70 <ftable>
    8000461e:	e2cfc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    80004622:	40dc                	lw	a5,4(s1)
    80004624:	04f05a63          	blez	a5,80004678 <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    80004628:	37fd                	addiw	a5,a5,-1
    8000462a:	c0dc                	sw	a5,4(s1)
    8000462c:	06f04063          	bgtz	a5,8000468c <fileclose+0x82>
    80004630:	f04a                	sd	s2,32(sp)
    80004632:	ec4e                	sd	s3,24(sp)
    80004634:	e852                	sd	s4,16(sp)
    80004636:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004638:	0004a903          	lw	s2,0(s1)
    8000463c:	0094c783          	lbu	a5,9(s1)
    80004640:	89be                	mv	s3,a5
    80004642:	689c                	ld	a5,16(s1)
    80004644:	8a3e                	mv	s4,a5
    80004646:	6c9c                	ld	a5,24(s1)
    80004648:	8abe                	mv	s5,a5
  f->ref = 0;
    8000464a:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000464e:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004652:	00020517          	auipc	a0,0x20
    80004656:	71e50513          	addi	a0,a0,1822 # 80024d70 <ftable>
    8000465a:	e78fc0ef          	jal	80000cd2 <release>

  if (ff.type == FD_PIPE) {
    8000465e:	4785                	li	a5,1
    80004660:	04f90163          	beq	s2,a5,800046a2 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    80004664:	ffe9079b          	addiw	a5,s2,-2
    80004668:	4705                	li	a4,1
    8000466a:	04f77563          	bgeu	a4,a5,800046b4 <fileclose+0xaa>
    8000466e:	7902                	ld	s2,32(sp)
    80004670:	69e2                	ld	s3,24(sp)
    80004672:	6a42                	ld	s4,16(sp)
    80004674:	6aa2                	ld	s5,8(sp)
    80004676:	a00d                	j	80004698 <fileclose+0x8e>
    80004678:	f04a                	sd	s2,32(sp)
    8000467a:	ec4e                	sd	s3,24(sp)
    8000467c:	e852                	sd	s4,16(sp)
    8000467e:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004680:	00004517          	auipc	a0,0x4
    80004684:	f1050513          	addi	a0,a0,-240 # 80008590 <etext+0x590>
    80004688:	9cefc0ef          	jal	80000856 <panic>
    release(&ftable.lock);
    8000468c:	00020517          	auipc	a0,0x20
    80004690:	6e450513          	addi	a0,a0,1764 # 80024d70 <ftable>
    80004694:	e3efc0ef          	jal	80000cd2 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004698:	70e2                	ld	ra,56(sp)
    8000469a:	7442                	ld	s0,48(sp)
    8000469c:	74a2                	ld	s1,40(sp)
    8000469e:	6121                	addi	sp,sp,64
    800046a0:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800046a2:	85ce                	mv	a1,s3
    800046a4:	8552                	mv	a0,s4
    800046a6:	45c000ef          	jal	80004b02 <pipeclose>
    800046aa:	7902                	ld	s2,32(sp)
    800046ac:	69e2                	ld	s3,24(sp)
    800046ae:	6a42                	ld	s4,16(sp)
    800046b0:	6aa2                	ld	s5,8(sp)
    800046b2:	b7dd                	j	80004698 <fileclose+0x8e>
    begin_op();
    800046b4:	a9dff0ef          	jal	80004150 <begin_op>
    iput(ff.ip);
    800046b8:	8556                	mv	a0,s5
    800046ba:	9a0ff0ef          	jal	8000385a <iput>
    end_op();
    800046be:	b1fff0ef          	jal	800041dc <end_op>
    800046c2:	7902                	ld	s2,32(sp)
    800046c4:	69e2                	ld	s3,24(sp)
    800046c6:	6a42                	ld	s4,16(sp)
    800046c8:	6aa2                	ld	s5,8(sp)
    800046ca:	b7f9                	j	80004698 <fileclose+0x8e>

00000000800046cc <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800046cc:	715d                	addi	sp,sp,-80
    800046ce:	e486                	sd	ra,72(sp)
    800046d0:	e0a2                	sd	s0,64(sp)
    800046d2:	fc26                	sd	s1,56(sp)
    800046d4:	f052                	sd	s4,32(sp)
    800046d6:	0880                	addi	s0,sp,80
    800046d8:	84aa                	mv	s1,a0
    800046da:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    800046dc:	a8efd0ef          	jal	8000196a <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    800046e0:	409c                	lw	a5,0(s1)
    800046e2:	37f9                	addiw	a5,a5,-2
    800046e4:	4705                	li	a4,1
    800046e6:	04f76963          	bltu	a4,a5,80004738 <filestat+0x6c>
    800046ea:	f84a                	sd	s2,48(sp)
    800046ec:	f44e                	sd	s3,40(sp)
    800046ee:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    800046f0:	fb840993          	addi	s3,s0,-72
    800046f4:	4661                	li	a2,24
    800046f6:	4581                	li	a1,0
    800046f8:	854e                	mv	a0,s3
    800046fa:	e10fc0ef          	jal	80000d0a <memset>
    ilock(f->ip);
    800046fe:	6c88                	ld	a0,24(s1)
    80004700:	f61fe0ef          	jal	80003660 <ilock>
    stati(f->ip, &st);
    80004704:	85ce                	mv	a1,s3
    80004706:	6c88                	ld	a0,24(s1)
    80004708:	b7cff0ef          	jal	80003a84 <stati>
    iunlock(f->ip);
    8000470c:	6c88                	ld	a0,24(s1)
    8000470e:	810ff0ef          	jal	8000371e <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004712:	4761                	li	a4,24
    80004714:	86ce                	mv	a3,s3
    80004716:	8652                	mv	a2,s4
    80004718:	04893583          	ld	a1,72(s2)
    8000471c:	05093503          	ld	a0,80(s2)
    80004720:	e8dfc0ef          	jal	800015ac <copyout>
    80004724:	41f5551b          	sraiw	a0,a0,0x1f
    80004728:	7942                	ld	s2,48(sp)
    8000472a:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    8000472c:	60a6                	ld	ra,72(sp)
    8000472e:	6406                	ld	s0,64(sp)
    80004730:	74e2                	ld	s1,56(sp)
    80004732:	7a02                	ld	s4,32(sp)
    80004734:	6161                	addi	sp,sp,80
    80004736:	8082                	ret
  return -1;
    80004738:	557d                	li	a0,-1
    8000473a:	bfcd                	j	8000472c <filestat+0x60>

000000008000473c <fileinfo>:

/* MODULE 3: File Descriptor Info */
int
fileinfo(struct file *f, uint64 addr)
{
    8000473c:	7139                	addi	sp,sp,-64
    8000473e:	fc06                	sd	ra,56(sp)
    80004740:	f822                	sd	s0,48(sp)
    80004742:	f426                	sd	s1,40(sp)
    80004744:	f04a                	sd	s2,32(sp)
    80004746:	0080                	addi	s0,sp,64
    80004748:	84aa                	mv	s1,a0
    8000474a:	892e                	mv	s2,a1
  struct proc *p = myproc();
    8000474c:	a1efd0ef          	jal	8000196a <myproc>
  struct fd_info kinfo;

  if (f == 0 || p == 0)
    80004750:	cce9                	beqz	s1,8000482a <fileinfo+0xee>
    80004752:	cd61                	beqz	a0,8000482a <fileinfo+0xee>
    return -1;

  memset(&kinfo, 0, sizeof(kinfo));
    80004754:	02000613          	li	a2,32
    80004758:	4581                	li	a1,0
    8000475a:	fc040513          	addi	a0,s0,-64
    8000475e:	dacfc0ef          	jal	80000d0a <memset>

  acquire(&ftable.lock);
    80004762:	00020517          	auipc	a0,0x20
    80004766:	60e50513          	addi	a0,a0,1550 # 80024d70 <ftable>
    8000476a:	ce0fc0ef          	jal	80000c4a <acquire>
  kinfo.ref = f->ref;
    8000476e:	40dc                	lw	a5,4(s1)
    80004770:	fcf42223          	sw	a5,-60(s0)
  kinfo.readable = f->readable ? 1 : 0;
    80004774:	0084c783          	lbu	a5,8(s1)
    80004778:	00f037b3          	snez	a5,a5
    8000477c:	fcf42423          	sw	a5,-56(s0)
  kinfo.writable = f->writable ? 1 : 0;
    80004780:	0094c783          	lbu	a5,9(s1)
    80004784:	00f037b3          	snez	a5,a5
    80004788:	fcf42623          	sw	a5,-52(s0)

  if (f->type == FD_PIPE) {
    8000478c:	409c                	lw	a5,0(s1)
    8000478e:	4705                	li	a4,1
    80004790:	00e78b63          	beq	a5,a4,800047a6 <fileinfo+0x6a>
    kinfo.offset = 0;
    kinfo.size = 0;
    kinfo.inum = 0;
    kinfo.major = 0;
    kinfo.minor = 0;
  } else if (f->type == FD_INODE) {
    80004794:	4709                	li	a4,2
    80004796:	04e78a63          	beq	a5,a4,800047ea <fileinfo+0xae>
    kinfo.offset = f->off;
    if (f->ip) {
      kinfo.size = f->ip->size;
      kinfo.inum = f->ip->inum;
    }
  } else if (f->type == FD_DEVICE) {
    8000479a:	470d                	li	a4,3
    8000479c:	06e78563          	beq	a5,a4,80004806 <fileinfo+0xca>
    if (f->ip) {
      kinfo.inum = f->ip->inum;
      kinfo.minor = f->ip->minor;
    }
  } else {
    kinfo.type = FD_TYPE_NONE;
    800047a0:	fc042023          	sw	zero,-64(s0)
    800047a4:	a829                	j	800047be <fileinfo+0x82>
    kinfo.type = FD_TYPE_PIPE;
    800047a6:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    800047aa:	fc042823          	sw	zero,-48(s0)
    kinfo.size = 0;
    800047ae:	fc042a23          	sw	zero,-44(s0)
    kinfo.inum = 0;
    800047b2:	fc042c23          	sw	zero,-40(s0)
    kinfo.major = 0;
    800047b6:	fc041e23          	sh	zero,-36(s0)
    kinfo.minor = 0;
    800047ba:	fc041f23          	sh	zero,-34(s0)
  }
  release(&ftable.lock);
    800047be:	00020517          	auipc	a0,0x20
    800047c2:	5b250513          	addi	a0,a0,1458 # 80024d70 <ftable>
    800047c6:	d0cfc0ef          	jal	80000cd2 <release>

  if (either_copyout(1, addr, &kinfo, sizeof(kinfo)) < 0)
    800047ca:	02000693          	li	a3,32
    800047ce:	fc040613          	addi	a2,s0,-64
    800047d2:	85ca                	mv	a1,s2
    800047d4:	4505                	li	a0,1
    800047d6:	bb9fd0ef          	jal	8000238e <either_copyout>
    800047da:	41f5551b          	sraiw	a0,a0,0x1f
    return -1;

  return 0;
}
    800047de:	70e2                	ld	ra,56(sp)
    800047e0:	7442                	ld	s0,48(sp)
    800047e2:	74a2                	ld	s1,40(sp)
    800047e4:	7902                	ld	s2,32(sp)
    800047e6:	6121                	addi	sp,sp,64
    800047e8:	8082                	ret
    kinfo.type = FD_TYPE_INODE;
    800047ea:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = f->off;
    800047ee:	509c                	lw	a5,32(s1)
    800047f0:	fcf42823          	sw	a5,-48(s0)
    if (f->ip) {
    800047f4:	6c9c                	ld	a5,24(s1)
    800047f6:	d7e1                	beqz	a5,800047be <fileinfo+0x82>
      kinfo.size = f->ip->size;
    800047f8:	47f8                	lw	a4,76(a5)
    800047fa:	fce42a23          	sw	a4,-44(s0)
      kinfo.inum = f->ip->inum;
    800047fe:	43dc                	lw	a5,4(a5)
    80004800:	fcf42c23          	sw	a5,-40(s0)
    80004804:	bf6d                	j	800047be <fileinfo+0x82>
    kinfo.type = FD_TYPE_DEVICE;
    80004806:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    8000480a:	fc042823          	sw	zero,-48(s0)
    kinfo.major = f->major;
    8000480e:	0244d783          	lhu	a5,36(s1)
    80004812:	fcf41e23          	sh	a5,-36(s0)
    if (f->ip) {
    80004816:	6c9c                	ld	a5,24(s1)
    80004818:	d3dd                	beqz	a5,800047be <fileinfo+0x82>
      kinfo.inum = f->ip->inum;
    8000481a:	43d8                	lw	a4,4(a5)
    8000481c:	fce42c23          	sw	a4,-40(s0)
      kinfo.minor = f->ip->minor;
    80004820:	0487d783          	lhu	a5,72(a5)
    80004824:	fcf41f23          	sh	a5,-34(s0)
    80004828:	bf59                	j	800047be <fileinfo+0x82>
    return -1;
    8000482a:	557d                	li	a0,-1
    8000482c:	bf4d                	j	800047de <fileinfo+0xa2>

000000008000482e <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    8000482e:	7179                	addi	sp,sp,-48
    80004830:	f406                	sd	ra,40(sp)
    80004832:	f022                	sd	s0,32(sp)
    80004834:	e84a                	sd	s2,16(sp)
    80004836:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    80004838:	00854783          	lbu	a5,8(a0)
    8000483c:	c3dd                	beqz	a5,800048e2 <fileread+0xb4>
    8000483e:	ec26                	sd	s1,24(sp)
    80004840:	e44e                	sd	s3,8(sp)
    80004842:	84aa                	mv	s1,a0
    80004844:	892e                	mv	s2,a1
    80004846:	89b2                	mv	s3,a2
    80004848:	01f6579b          	srliw	a5,a2,0x1f
    8000484c:	ebc9                	bnez	a5,800048de <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    8000484e:	411c                	lw	a5,0(a0)
    80004850:	4705                	li	a4,1
    80004852:	04e78363          	beq	a5,a4,80004898 <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004856:	470d                	li	a4,3
    80004858:	04e78763          	beq	a5,a4,800048a6 <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    8000485c:	4709                	li	a4,2
    8000485e:	06e79a63          	bne	a5,a4,800048d2 <fileread+0xa4>
    ilock(f->ip);
    80004862:	6d08                	ld	a0,24(a0)
    80004864:	dfdfe0ef          	jal	80003660 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004868:	874e                	mv	a4,s3
    8000486a:	5094                	lw	a3,32(s1)
    8000486c:	864a                	mv	a2,s2
    8000486e:	4585                	li	a1,1
    80004870:	6c88                	ld	a0,24(s1)
    80004872:	a40ff0ef          	jal	80003ab2 <readi>
    80004876:	892a                	mv	s2,a0
    80004878:	00a05563          	blez	a0,80004882 <fileread+0x54>
      f->off += r;
    8000487c:	509c                	lw	a5,32(s1)
    8000487e:	9fa9                	addw	a5,a5,a0
    80004880:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004882:	6c88                	ld	a0,24(s1)
    80004884:	e9bfe0ef          	jal	8000371e <iunlock>
    80004888:	64e2                	ld	s1,24(sp)
    8000488a:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    8000488c:	854a                	mv	a0,s2
    8000488e:	70a2                	ld	ra,40(sp)
    80004890:	7402                	ld	s0,32(sp)
    80004892:	6942                	ld	s2,16(sp)
    80004894:	6145                	addi	sp,sp,48
    80004896:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004898:	6908                	ld	a0,16(a0)
    8000489a:	3e2000ef          	jal	80004c7c <piperead>
    8000489e:	892a                	mv	s2,a0
    800048a0:	64e2                	ld	s1,24(sp)
    800048a2:	69a2                	ld	s3,8(sp)
    800048a4:	b7e5                	j	8000488c <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800048a6:	02451783          	lh	a5,36(a0)
    800048aa:	03079693          	slli	a3,a5,0x30
    800048ae:	92c1                	srli	a3,a3,0x30
    800048b0:	4725                	li	a4,9
    800048b2:	02d76b63          	bltu	a4,a3,800048e8 <fileread+0xba>
    800048b6:	0792                	slli	a5,a5,0x4
    800048b8:	00020717          	auipc	a4,0x20
    800048bc:	41870713          	addi	a4,a4,1048 # 80024cd0 <devsw>
    800048c0:	97ba                	add	a5,a5,a4
    800048c2:	639c                	ld	a5,0(a5)
    800048c4:	c79d                	beqz	a5,800048f2 <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    800048c6:	4505                	li	a0,1
    800048c8:	9782                	jalr	a5
    800048ca:	892a                	mv	s2,a0
    800048cc:	64e2                	ld	s1,24(sp)
    800048ce:	69a2                	ld	s3,8(sp)
    800048d0:	bf75                	j	8000488c <fileread+0x5e>
    panic("fileread");
    800048d2:	00004517          	auipc	a0,0x4
    800048d6:	cce50513          	addi	a0,a0,-818 # 800085a0 <etext+0x5a0>
    800048da:	f7dfb0ef          	jal	80000856 <panic>
    800048de:	64e2                	ld	s1,24(sp)
    800048e0:	69a2                	ld	s3,8(sp)
    return -1;
    800048e2:	57fd                	li	a5,-1
    800048e4:	893e                	mv	s2,a5
    800048e6:	b75d                	j	8000488c <fileread+0x5e>
      return -1;
    800048e8:	57fd                	li	a5,-1
    800048ea:	893e                	mv	s2,a5
    800048ec:	64e2                	ld	s1,24(sp)
    800048ee:	69a2                	ld	s3,8(sp)
    800048f0:	bf71                	j	8000488c <fileread+0x5e>
    800048f2:	57fd                	li	a5,-1
    800048f4:	893e                	mv	s2,a5
    800048f6:	64e2                	ld	s1,24(sp)
    800048f8:	69a2                	ld	s3,8(sp)
    800048fa:	bf49                	j	8000488c <fileread+0x5e>

00000000800048fc <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    800048fc:	00954783          	lbu	a5,9(a0)
    80004900:	12078b63          	beqz	a5,80004a36 <filewrite+0x13a>
{
    80004904:	711d                	addi	sp,sp,-96
    80004906:	ec86                	sd	ra,88(sp)
    80004908:	e8a2                	sd	s0,80(sp)
    8000490a:	e0ca                	sd	s2,64(sp)
    8000490c:	f456                	sd	s5,40(sp)
    8000490e:	f05a                	sd	s6,32(sp)
    80004910:	1080                	addi	s0,sp,96
    80004912:	892a                	mv	s2,a0
    80004914:	8b2e                	mv	s6,a1
    80004916:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    80004918:	01f6579b          	srliw	a5,a2,0x1f
    8000491c:	0e079d63          	bnez	a5,80004a16 <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    80004920:	411c                	lw	a5,0(a0)
    80004922:	4705                	li	a4,1
    80004924:	02e78a63          	beq	a5,a4,80004958 <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004928:	470d                	li	a4,3
    8000492a:	02e78b63          	beq	a5,a4,80004960 <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    8000492e:	4709                	li	a4,2
    80004930:	0ce79763          	bne	a5,a4,800049fe <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    80004934:	0ec05763          	blez	a2,80004a22 <filewrite+0x126>
    80004938:	e4a6                	sd	s1,72(sp)
    8000493a:	fc4e                	sd	s3,56(sp)
    8000493c:	f852                	sd	s4,48(sp)
    8000493e:	ec5e                	sd	s7,24(sp)
    80004940:	e862                	sd	s8,16(sp)
    80004942:	e466                	sd	s9,8(sp)
    int i = 0;
    80004944:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    80004946:	6b85                	lui	s7,0x1
    80004948:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    8000494c:	6785                	lui	a5,0x1
    8000494e:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004952:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004954:	4c05                	li	s8,1
    80004956:	a8ad                	j	800049d0 <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    80004958:	6908                	ld	a0,16(a0)
    8000495a:	206000ef          	jal	80004b60 <pipewrite>
    8000495e:	a849                	j	800049f0 <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004960:	02451783          	lh	a5,36(a0)
    80004964:	03079693          	slli	a3,a5,0x30
    80004968:	92c1                	srli	a3,a3,0x30
    8000496a:	4725                	li	a4,9
    8000496c:	0ad76763          	bltu	a4,a3,80004a1a <filewrite+0x11e>
    80004970:	0792                	slli	a5,a5,0x4
    80004972:	00020717          	auipc	a4,0x20
    80004976:	35e70713          	addi	a4,a4,862 # 80024cd0 <devsw>
    8000497a:	97ba                	add	a5,a5,a4
    8000497c:	679c                	ld	a5,8(a5)
    8000497e:	c3c5                	beqz	a5,80004a1e <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004980:	4505                	li	a0,1
    80004982:	9782                	jalr	a5
    80004984:	a0b5                	j	800049f0 <filewrite+0xf4>
      if (n1 > max)
    80004986:	2981                	sext.w	s3,s3
      begin_op();
    80004988:	fc8ff0ef          	jal	80004150 <begin_op>
      ilock(f->ip);
    8000498c:	01893503          	ld	a0,24(s2)
    80004990:	cd1fe0ef          	jal	80003660 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004994:	874e                	mv	a4,s3
    80004996:	02092683          	lw	a3,32(s2)
    8000499a:	016a0633          	add	a2,s4,s6
    8000499e:	85e2                	mv	a1,s8
    800049a0:	01893503          	ld	a0,24(s2)
    800049a4:	a00ff0ef          	jal	80003ba4 <writei>
    800049a8:	84aa                	mv	s1,a0
    800049aa:	00a05763          	blez	a0,800049b8 <filewrite+0xbc>
        f->off += r;
    800049ae:	02092783          	lw	a5,32(s2)
    800049b2:	9fa9                	addw	a5,a5,a0
    800049b4:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800049b8:	01893503          	ld	a0,24(s2)
    800049bc:	d63fe0ef          	jal	8000371e <iunlock>
      end_op();
    800049c0:	81dff0ef          	jal	800041dc <end_op>

      if (r != n1) {
    800049c4:	00999d63          	bne	s3,s1,800049de <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    800049c8:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    800049cc:	015a5963          	bge	s4,s5,800049de <filewrite+0xe2>
      int n1 = n - i;
    800049d0:	414a87bb          	subw	a5,s5,s4
    800049d4:	89be                	mv	s3,a5
      if (n1 > max)
    800049d6:	fafbd8e3          	bge	s7,a5,80004986 <filewrite+0x8a>
    800049da:	89e6                	mv	s3,s9
    800049dc:	b76d                	j	80004986 <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    800049de:	054a9463          	bne	s5,s4,80004a26 <filewrite+0x12a>
    800049e2:	8556                	mv	a0,s5
    800049e4:	64a6                	ld	s1,72(sp)
    800049e6:	79e2                	ld	s3,56(sp)
    800049e8:	7a42                	ld	s4,48(sp)
    800049ea:	6be2                	ld	s7,24(sp)
    800049ec:	6c42                	ld	s8,16(sp)
    800049ee:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800049f0:	60e6                	ld	ra,88(sp)
    800049f2:	6446                	ld	s0,80(sp)
    800049f4:	6906                	ld	s2,64(sp)
    800049f6:	7aa2                	ld	s5,40(sp)
    800049f8:	7b02                	ld	s6,32(sp)
    800049fa:	6125                	addi	sp,sp,96
    800049fc:	8082                	ret
    800049fe:	e4a6                	sd	s1,72(sp)
    80004a00:	fc4e                	sd	s3,56(sp)
    80004a02:	f852                	sd	s4,48(sp)
    80004a04:	ec5e                	sd	s7,24(sp)
    80004a06:	e862                	sd	s8,16(sp)
    80004a08:	e466                	sd	s9,8(sp)
    panic("filewrite");
    80004a0a:	00004517          	auipc	a0,0x4
    80004a0e:	ba650513          	addi	a0,a0,-1114 # 800085b0 <etext+0x5b0>
    80004a12:	e45fb0ef          	jal	80000856 <panic>
    return -1;
    80004a16:	557d                	li	a0,-1
    80004a18:	bfe1                	j	800049f0 <filewrite+0xf4>
      return -1;
    80004a1a:	557d                	li	a0,-1
    80004a1c:	bfd1                	j	800049f0 <filewrite+0xf4>
    80004a1e:	557d                	li	a0,-1
    80004a20:	bfc1                	j	800049f0 <filewrite+0xf4>
    ret = (i == n ? n : -1);
    80004a22:	8532                	mv	a0,a2
    80004a24:	b7f1                	j	800049f0 <filewrite+0xf4>
    80004a26:	557d                	li	a0,-1
    80004a28:	64a6                	ld	s1,72(sp)
    80004a2a:	79e2                	ld	s3,56(sp)
    80004a2c:	7a42                	ld	s4,48(sp)
    80004a2e:	6be2                	ld	s7,24(sp)
    80004a30:	6c42                	ld	s8,16(sp)
    80004a32:	6ca2                	ld	s9,8(sp)
    80004a34:	bf75                	j	800049f0 <filewrite+0xf4>
    return -1;
    80004a36:	557d                	li	a0,-1
}
    80004a38:	8082                	ret

0000000080004a3a <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004a3a:	7179                	addi	sp,sp,-48
    80004a3c:	f406                	sd	ra,40(sp)
    80004a3e:	f022                	sd	s0,32(sp)
    80004a40:	ec26                	sd	s1,24(sp)
    80004a42:	e052                	sd	s4,0(sp)
    80004a44:	1800                	addi	s0,sp,48
    80004a46:	84aa                	mv	s1,a0
    80004a48:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004a4a:	0005b023          	sd	zero,0(a1)
    80004a4e:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004a52:	b15ff0ef          	jal	80004566 <filealloc>
    80004a56:	e088                	sd	a0,0(s1)
    80004a58:	c549                	beqz	a0,80004ae2 <pipealloc+0xa8>
    80004a5a:	b0dff0ef          	jal	80004566 <filealloc>
    80004a5e:	00aa3023          	sd	a0,0(s4)
    80004a62:	cd25                	beqz	a0,80004ada <pipealloc+0xa0>
    80004a64:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004a66:	90afc0ef          	jal	80000b70 <kalloc>
    80004a6a:	892a                	mv	s2,a0
    80004a6c:	c12d                	beqz	a0,80004ace <pipealloc+0x94>
    80004a6e:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004a70:	4985                	li	s3,1
    80004a72:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004a76:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004a7a:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004a7e:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004a82:	00004597          	auipc	a1,0x4
    80004a86:	b3e58593          	addi	a1,a1,-1218 # 800085c0 <etext+0x5c0>
    80004a8a:	940fc0ef          	jal	80000bca <initlock>
  (*f0)->type = FD_PIPE;
    80004a8e:	609c                	ld	a5,0(s1)
    80004a90:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004a94:	609c                	ld	a5,0(s1)
    80004a96:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004a9a:	609c                	ld	a5,0(s1)
    80004a9c:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004aa0:	609c                	ld	a5,0(s1)
    80004aa2:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004aa6:	000a3783          	ld	a5,0(s4)
    80004aaa:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004aae:	000a3783          	ld	a5,0(s4)
    80004ab2:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004ab6:	000a3783          	ld	a5,0(s4)
    80004aba:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004abe:	000a3783          	ld	a5,0(s4)
    80004ac2:	0127b823          	sd	s2,16(a5)
  return 0;
    80004ac6:	4501                	li	a0,0
    80004ac8:	6942                	ld	s2,16(sp)
    80004aca:	69a2                	ld	s3,8(sp)
    80004acc:	a01d                	j	80004af2 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    80004ace:	6088                	ld	a0,0(s1)
    80004ad0:	c119                	beqz	a0,80004ad6 <pipealloc+0x9c>
    80004ad2:	6942                	ld	s2,16(sp)
    80004ad4:	a029                	j	80004ade <pipealloc+0xa4>
    80004ad6:	6942                	ld	s2,16(sp)
    80004ad8:	a029                	j	80004ae2 <pipealloc+0xa8>
    80004ada:	6088                	ld	a0,0(s1)
    80004adc:	c10d                	beqz	a0,80004afe <pipealloc+0xc4>
    fileclose(*f0);
    80004ade:	b2dff0ef          	jal	8000460a <fileclose>
  if (*f1)
    80004ae2:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004ae6:	557d                	li	a0,-1
  if (*f1)
    80004ae8:	c789                	beqz	a5,80004af2 <pipealloc+0xb8>
    fileclose(*f1);
    80004aea:	853e                	mv	a0,a5
    80004aec:	b1fff0ef          	jal	8000460a <fileclose>
  return -1;
    80004af0:	557d                	li	a0,-1
}
    80004af2:	70a2                	ld	ra,40(sp)
    80004af4:	7402                	ld	s0,32(sp)
    80004af6:	64e2                	ld	s1,24(sp)
    80004af8:	6a02                	ld	s4,0(sp)
    80004afa:	6145                	addi	sp,sp,48
    80004afc:	8082                	ret
  return -1;
    80004afe:	557d                	li	a0,-1
    80004b00:	bfcd                	j	80004af2 <pipealloc+0xb8>

0000000080004b02 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004b02:	1101                	addi	sp,sp,-32
    80004b04:	ec06                	sd	ra,24(sp)
    80004b06:	e822                	sd	s0,16(sp)
    80004b08:	e426                	sd	s1,8(sp)
    80004b0a:	e04a                	sd	s2,0(sp)
    80004b0c:	1000                	addi	s0,sp,32
    80004b0e:	84aa                	mv	s1,a0
    80004b10:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004b12:	938fc0ef          	jal	80000c4a <acquire>
  if (writable) {
    80004b16:	02090763          	beqz	s2,80004b44 <pipeclose+0x42>
    pi->writeopen = 0;
    80004b1a:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004b1e:	21848513          	addi	a0,s1,536
    80004b22:	d2afd0ef          	jal	8000204c <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004b26:	2204a783          	lw	a5,544(s1)
    80004b2a:	e781                	bnez	a5,80004b32 <pipeclose+0x30>
    80004b2c:	2244a783          	lw	a5,548(s1)
    80004b30:	c38d                	beqz	a5,80004b52 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80004b32:	8526                	mv	a0,s1
    80004b34:	99efc0ef          	jal	80000cd2 <release>
}
    80004b38:	60e2                	ld	ra,24(sp)
    80004b3a:	6442                	ld	s0,16(sp)
    80004b3c:	64a2                	ld	s1,8(sp)
    80004b3e:	6902                	ld	s2,0(sp)
    80004b40:	6105                	addi	sp,sp,32
    80004b42:	8082                	ret
    pi->readopen = 0;
    80004b44:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004b48:	21c48513          	addi	a0,s1,540
    80004b4c:	d00fd0ef          	jal	8000204c <wakeup>
    80004b50:	bfd9                	j	80004b26 <pipeclose+0x24>
    release(&pi->lock);
    80004b52:	8526                	mv	a0,s1
    80004b54:	97efc0ef          	jal	80000cd2 <release>
    kfree((char *)pi);
    80004b58:	8526                	mv	a0,s1
    80004b5a:	f2ffb0ef          	jal	80000a88 <kfree>
    80004b5e:	bfe9                	j	80004b38 <pipeclose+0x36>

0000000080004b60 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004b60:	7159                	addi	sp,sp,-112
    80004b62:	f486                	sd	ra,104(sp)
    80004b64:	f0a2                	sd	s0,96(sp)
    80004b66:	eca6                	sd	s1,88(sp)
    80004b68:	e8ca                	sd	s2,80(sp)
    80004b6a:	e4ce                	sd	s3,72(sp)
    80004b6c:	e0d2                	sd	s4,64(sp)
    80004b6e:	fc56                	sd	s5,56(sp)
    80004b70:	1880                	addi	s0,sp,112
    80004b72:	84aa                	mv	s1,a0
    80004b74:	8aae                	mv	s5,a1
    80004b76:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004b78:	df3fc0ef          	jal	8000196a <myproc>
    80004b7c:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004b7e:	8526                	mv	a0,s1
    80004b80:	8cafc0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004b84:	0f405a63          	blez	s4,80004c78 <pipewrite+0x118>
    80004b88:	f85a                	sd	s6,48(sp)
    80004b8a:	f45e                	sd	s7,40(sp)
    80004b8c:	f062                	sd	s8,32(sp)
    80004b8e:	ec66                	sd	s9,24(sp)
    80004b90:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004b92:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004b94:	f9f40c13          	addi	s8,s0,-97
    80004b98:	4b85                	li	s7,1
    80004b9a:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004b9c:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80004ba0:	21c48c93          	addi	s9,s1,540
    80004ba4:	a0a1                	j	80004bec <pipewrite+0x8c>
      release(&pi->lock);
    80004ba6:	8526                	mv	a0,s1
    80004ba8:	92afc0ef          	jal	80000cd2 <release>
      return -1;
    80004bac:	597d                	li	s2,-1
    80004bae:	7b42                	ld	s6,48(sp)
    80004bb0:	7ba2                	ld	s7,40(sp)
    80004bb2:	7c02                	ld	s8,32(sp)
    80004bb4:	6ce2                	ld	s9,24(sp)
    80004bb6:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004bb8:	854a                	mv	a0,s2
    80004bba:	70a6                	ld	ra,104(sp)
    80004bbc:	7406                	ld	s0,96(sp)
    80004bbe:	64e6                	ld	s1,88(sp)
    80004bc0:	6946                	ld	s2,80(sp)
    80004bc2:	69a6                	ld	s3,72(sp)
    80004bc4:	6a06                	ld	s4,64(sp)
    80004bc6:	7ae2                	ld	s5,56(sp)
    80004bc8:	6165                	addi	sp,sp,112
    80004bca:	8082                	ret
      wakeup(&pi->nread);
    80004bcc:	856a                	mv	a0,s10
    80004bce:	c7efd0ef          	jal	8000204c <wakeup>
      sleep_prepare(&pi->nwrite);
    80004bd2:	8566                	mv	a0,s9
    80004bd4:	c0cfd0ef          	jal	80001fe0 <sleep_prepare>
      release(&pi->lock);
    80004bd8:	8526                	mv	a0,s1
    80004bda:	8f8fc0ef          	jal	80000cd2 <release>
      sleep();
    80004bde:	c3efd0ef          	jal	8000201c <sleep>
      acquire(&pi->lock);
    80004be2:	8526                	mv	a0,s1
    80004be4:	866fc0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004be8:	07495b63          	bge	s2,s4,80004c5e <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004bec:	2204a783          	lw	a5,544(s1)
    80004bf0:	dbdd                	beqz	a5,80004ba6 <pipewrite+0x46>
    80004bf2:	854e                	mv	a0,s3
    80004bf4:	e66fd0ef          	jal	8000225a <killed>
    80004bf8:	f55d                	bnez	a0,80004ba6 <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004bfa:	2184a783          	lw	a5,536(s1)
    80004bfe:	21c4a703          	lw	a4,540(s1)
    80004c02:	2007879b          	addiw	a5,a5,512
    80004c06:	fcf703e3          	beq	a4,a5,80004bcc <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004c0a:	875e                	mv	a4,s7
    80004c0c:	015906b3          	add	a3,s2,s5
    80004c10:	8662                	mv	a2,s8
    80004c12:	0489b583          	ld	a1,72(s3)
    80004c16:	0509b503          	ld	a0,80(s3)
    80004c1a:	a59fc0ef          	jal	80001672 <copyin>
    80004c1e:	03650163          	beq	a0,s6,80004c40 <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004c22:	21c4a783          	lw	a5,540(s1)
    80004c26:	0017871b          	addiw	a4,a5,1
    80004c2a:	20e4ae23          	sw	a4,540(s1)
    80004c2e:	1ff7f793          	andi	a5,a5,511
    80004c32:	97a6                	add	a5,a5,s1
    80004c34:	f9f44703          	lbu	a4,-97(s0)
    80004c38:	00e78c23          	sb	a4,24(a5)
      i++;
    80004c3c:	2905                	addiw	s2,s2,1
    80004c3e:	b76d                	j	80004be8 <pipewrite+0x88>
        if (i == 0)
    80004c40:	00090863          	beqz	s2,80004c50 <pipewrite+0xf0>
    80004c44:	7b42                	ld	s6,48(sp)
    80004c46:	7ba2                	ld	s7,40(sp)
    80004c48:	7c02                	ld	s8,32(sp)
    80004c4a:	6ce2                	ld	s9,24(sp)
    80004c4c:	6d42                	ld	s10,16(sp)
    80004c4e:	a829                	j	80004c68 <pipewrite+0x108>
          i = -1;
    80004c50:	892a                	mv	s2,a0
        break;
    80004c52:	7b42                	ld	s6,48(sp)
    80004c54:	7ba2                	ld	s7,40(sp)
    80004c56:	7c02                	ld	s8,32(sp)
    80004c58:	6ce2                	ld	s9,24(sp)
    80004c5a:	6d42                	ld	s10,16(sp)
    80004c5c:	a031                	j	80004c68 <pipewrite+0x108>
    80004c5e:	7b42                	ld	s6,48(sp)
    80004c60:	7ba2                	ld	s7,40(sp)
    80004c62:	7c02                	ld	s8,32(sp)
    80004c64:	6ce2                	ld	s9,24(sp)
    80004c66:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004c68:	21848513          	addi	a0,s1,536
    80004c6c:	be0fd0ef          	jal	8000204c <wakeup>
  release(&pi->lock);
    80004c70:	8526                	mv	a0,s1
    80004c72:	860fc0ef          	jal	80000cd2 <release>
  return i;
    80004c76:	b789                	j	80004bb8 <pipewrite+0x58>
  int i = 0;
    80004c78:	4901                	li	s2,0
    80004c7a:	b7fd                	j	80004c68 <pipewrite+0x108>

0000000080004c7c <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004c7c:	711d                	addi	sp,sp,-96
    80004c7e:	ec86                	sd	ra,88(sp)
    80004c80:	e8a2                	sd	s0,80(sp)
    80004c82:	e4a6                	sd	s1,72(sp)
    80004c84:	e0ca                	sd	s2,64(sp)
    80004c86:	fc4e                	sd	s3,56(sp)
    80004c88:	f852                	sd	s4,48(sp)
    80004c8a:	f456                	sd	s5,40(sp)
    80004c8c:	1080                	addi	s0,sp,96
    80004c8e:	84aa                	mv	s1,a0
    80004c90:	89ae                	mv	s3,a1
    80004c92:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004c94:	cd7fc0ef          	jal	8000196a <myproc>
    80004c98:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004c9a:	8526                	mv	a0,s1
    80004c9c:	faffb0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004ca0:	0d505263          	blez	s5,80004d64 <piperead+0xe8>
    80004ca4:	2184a703          	lw	a4,536(s1)
    80004ca8:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004cac:	21848a13          	addi	s4,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004cb0:	02f71e63          	bne	a4,a5,80004cec <piperead+0x70>
    80004cb4:	2244a783          	lw	a5,548(s1)
    80004cb8:	c3b9                	beqz	a5,80004cfe <piperead+0x82>
    if (killed(pr)) {
    80004cba:	854a                	mv	a0,s2
    80004cbc:	d9efd0ef          	jal	8000225a <killed>
    80004cc0:	e915                	bnez	a0,80004cf4 <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004cc2:	8552                	mv	a0,s4
    80004cc4:	b1cfd0ef          	jal	80001fe0 <sleep_prepare>
    release(&pi->lock);
    80004cc8:	8526                	mv	a0,s1
    80004cca:	808fc0ef          	jal	80000cd2 <release>
    sleep();
    80004cce:	b4efd0ef          	jal	8000201c <sleep>
    acquire(&pi->lock);
    80004cd2:	8526                	mv	a0,s1
    80004cd4:	f77fb0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004cd8:	2184a703          	lw	a4,536(s1)
    80004cdc:	21c4a783          	lw	a5,540(s1)
    80004ce0:	fcf70ae3          	beq	a4,a5,80004cb4 <piperead+0x38>
    80004ce4:	f05a                	sd	s6,32(sp)
    80004ce6:	ec5e                	sd	s7,24(sp)
    80004ce8:	e862                	sd	s8,16(sp)
    80004cea:	a829                	j	80004d04 <piperead+0x88>
    80004cec:	f05a                	sd	s6,32(sp)
    80004cee:	ec5e                	sd	s7,24(sp)
    80004cf0:	e862                	sd	s8,16(sp)
    80004cf2:	a809                	j	80004d04 <piperead+0x88>
      release(&pi->lock);
    80004cf4:	8526                	mv	a0,s1
    80004cf6:	fddfb0ef          	jal	80000cd2 <release>
      return -1;
    80004cfa:	5a7d                	li	s4,-1
    80004cfc:	a8a5                	j	80004d74 <piperead+0xf8>
    80004cfe:	f05a                	sd	s6,32(sp)
    80004d00:	ec5e                	sd	s7,24(sp)
    80004d02:	e862                	sd	s8,16(sp)
{
    80004d04:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004d06:	faf40c13          	addi	s8,s0,-81
    80004d0a:	4b85                	li	s7,1
    80004d0c:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80004d0e:	2184a783          	lw	a5,536(s1)
    80004d12:	21c4a703          	lw	a4,540(s1)
    80004d16:	06f70e63          	beq	a4,a5,80004d92 <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    80004d1a:	1ff7f793          	andi	a5,a5,511
    80004d1e:	97a6                	add	a5,a5,s1
    80004d20:	0187c783          	lbu	a5,24(a5)
    80004d24:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004d28:	875e                	mv	a4,s7
    80004d2a:	86e2                	mv	a3,s8
    80004d2c:	864e                	mv	a2,s3
    80004d2e:	04893583          	ld	a1,72(s2)
    80004d32:	05093503          	ld	a0,80(s2)
    80004d36:	877fc0ef          	jal	800015ac <copyout>
    80004d3a:	01650f63          	beq	a0,s6,80004d58 <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004d3e:	2184a783          	lw	a5,536(s1)
    80004d42:	2785                	addiw	a5,a5,1
    80004d44:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004d48:	2a05                	addiw	s4,s4,1
    80004d4a:	0985                	addi	s3,s3,1
    80004d4c:	fd4a91e3          	bne	s5,s4,80004d0e <piperead+0x92>
    80004d50:	7b02                	ld	s6,32(sp)
    80004d52:	6be2                	ld	s7,24(sp)
    80004d54:	6c42                	ld	s8,16(sp)
    80004d56:	a801                	j	80004d66 <piperead+0xea>
      if (i == 0)
    80004d58:	020a0863          	beqz	s4,80004d88 <piperead+0x10c>
    80004d5c:	7b02                	ld	s6,32(sp)
    80004d5e:	6be2                	ld	s7,24(sp)
    80004d60:	6c42                	ld	s8,16(sp)
    80004d62:	a011                	j	80004d66 <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004d64:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004d66:	21c48513          	addi	a0,s1,540
    80004d6a:	ae2fd0ef          	jal	8000204c <wakeup>
  release(&pi->lock);
    80004d6e:	8526                	mv	a0,s1
    80004d70:	f63fb0ef          	jal	80000cd2 <release>
  return i;
}
    80004d74:	8552                	mv	a0,s4
    80004d76:	60e6                	ld	ra,88(sp)
    80004d78:	6446                	ld	s0,80(sp)
    80004d7a:	64a6                	ld	s1,72(sp)
    80004d7c:	6906                	ld	s2,64(sp)
    80004d7e:	79e2                	ld	s3,56(sp)
    80004d80:	7a42                	ld	s4,48(sp)
    80004d82:	7aa2                	ld	s5,40(sp)
    80004d84:	6125                	addi	sp,sp,96
    80004d86:	8082                	ret
        i = -1;
    80004d88:	8a2a                	mv	s4,a0
    80004d8a:	7b02                	ld	s6,32(sp)
    80004d8c:	6be2                	ld	s7,24(sp)
    80004d8e:	6c42                	ld	s8,16(sp)
    80004d90:	bfd9                	j	80004d66 <piperead+0xea>
    80004d92:	7b02                	ld	s6,32(sp)
    80004d94:	6be2                	ld	s7,24(sp)
    80004d96:	6c42                	ld	s8,16(sp)
    80004d98:	b7f9                	j	80004d66 <piperead+0xea>

0000000080004d9a <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004d9a:	1141                	addi	sp,sp,-16
    80004d9c:	e406                	sd	ra,8(sp)
    80004d9e:	e022                	sd	s0,0(sp)
    80004da0:	0800                	addi	s0,sp,16
    80004da2:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80004da4:	0035151b          	slliw	a0,a0,0x3
    80004da8:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80004daa:	8b89                	andi	a5,a5,2
    80004dac:	c399                	beqz	a5,80004db2 <flags2perm+0x18>
    perm |= PTE_W;
    80004dae:	00456513          	ori	a0,a0,4
  return perm;
}
    80004db2:	60a2                	ld	ra,8(sp)
    80004db4:	6402                	ld	s0,0(sp)
    80004db6:	0141                	addi	sp,sp,16
    80004db8:	8082                	ret

0000000080004dba <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004dba:	df010113          	addi	sp,sp,-528
    80004dbe:	20113423          	sd	ra,520(sp)
    80004dc2:	20813023          	sd	s0,512(sp)
    80004dc6:	ffa6                	sd	s1,504(sp)
    80004dc8:	fbca                	sd	s2,496(sp)
    80004dca:	0c00                	addi	s0,sp,528
    80004dcc:	892a                	mv	s2,a0
    80004dce:	e0a43023          	sd	a0,-512(s0)
    80004dd2:	e0b43423          	sd	a1,-504(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004dd6:	b95fc0ef          	jal	8000196a <myproc>
    80004dda:	84aa                	mv	s1,a0

  begin_op();
    80004ddc:	b74ff0ef          	jal	80004150 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004de0:	854a                	mv	a0,s2
    80004de2:	990ff0ef          	jal	80003f72 <namei>
    80004de6:	c125                	beqz	a0,80004e46 <kexec+0x8c>
    80004de8:	f7ce                	sd	s3,488(sp)
    80004dea:	89aa                	mv	s3,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004dec:	875fe0ef          	jal	80003660 <ilock>

  // MODULE 5: Enforce execute permission
  if (check_perm(ip, PERM_EXEC) < 0)
    80004df0:	4585                	li	a1,1
    80004df2:	854e                	mv	a0,s3
    80004df4:	96bfe0ef          	jal	8000375e <check_perm>
    80004df8:	02054763          	bltz	a0,80004e26 <kexec+0x6c>
    goto bad;

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004dfc:	04000713          	li	a4,64
    80004e00:	4681                	li	a3,0
    80004e02:	e5040613          	addi	a2,s0,-432
    80004e06:	4581                	li	a1,0
    80004e08:	854e                	mv	a0,s3
    80004e0a:	ca9fe0ef          	jal	80003ab2 <readi>
    80004e0e:	04000793          	li	a5,64
    80004e12:	00f51a63          	bne	a0,a5,80004e26 <kexec+0x6c>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004e16:	e5042703          	lw	a4,-432(s0)
    80004e1a:	464c47b7          	lui	a5,0x464c4
    80004e1e:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004e22:	02f70663          	beq	a4,a5,80004e4e <kexec+0x94>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80004e26:	854e                	mv	a0,s3
    80004e28:	b05fe0ef          	jal	8000392c <iunlockput>
    end_op();
    80004e2c:	bb0ff0ef          	jal	800041dc <end_op>
  }
  return -1;
    80004e30:	557d                	li	a0,-1
    80004e32:	79be                	ld	s3,488(sp)
}
    80004e34:	20813083          	ld	ra,520(sp)
    80004e38:	20013403          	ld	s0,512(sp)
    80004e3c:	74fe                	ld	s1,504(sp)
    80004e3e:	795e                	ld	s2,496(sp)
    80004e40:	21010113          	addi	sp,sp,528
    80004e44:	8082                	ret
    end_op();
    80004e46:	b96ff0ef          	jal	800041dc <end_op>
    return -1;
    80004e4a:	557d                	li	a0,-1
    80004e4c:	b7e5                	j	80004e34 <kexec+0x7a>
    80004e4e:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004e50:	8526                	mv	a0,s1
    80004e52:	c1ffc0ef          	jal	80001a70 <proc_pagetable>
    80004e56:	8b2a                	mv	s6,a0
    80004e58:	26050e63          	beqz	a0,800050d4 <kexec+0x31a>
    80004e5c:	f3d2                	sd	s4,480(sp)
    80004e5e:	efd6                	sd	s5,472(sp)
    80004e60:	e7de                	sd	s7,456(sp)
    80004e62:	e3e2                	sd	s8,448(sp)
    80004e64:	ff66                	sd	s9,440(sp)
    80004e66:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004e68:	e8845783          	lhu	a5,-376(s0)
    80004e6c:	14078063          	beqz	a5,80004fac <kexec+0x1f2>
    80004e70:	f76e                	sd	s11,424(sp)
    80004e72:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004e76:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004e78:	4d01                	li	s10,0
    if (ph.vaddr % PGSIZE != 0)
    80004e7a:	6c85                	lui	s9,0x1
    80004e7c:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004e80:	def43823          	sd	a5,-528(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80004e84:	6a85                	lui	s5,0x1
    80004e86:	a8b1                	j	80004ee2 <kexec+0x128>
      panic("loadseg: address should exist");
    80004e88:	00003517          	auipc	a0,0x3
    80004e8c:	74050513          	addi	a0,a0,1856 # 800085c8 <etext+0x5c8>
    80004e90:	9c7fb0ef          	jal	80000856 <panic>
    if (sz - i < PGSIZE)
    80004e94:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80004e96:	874a                	mv	a4,s2
    80004e98:	009b86bb          	addw	a3,s7,s1
    80004e9c:	4581                	li	a1,0
    80004e9e:	854e                	mv	a0,s3
    80004ea0:	c13fe0ef          	jal	80003ab2 <readi>
    80004ea4:	22a91c63          	bne	s2,a0,800050dc <kexec+0x322>
  for (i = 0; i < sz; i += PGSIZE) {
    80004ea8:	009a84bb          	addw	s1,s5,s1
    80004eac:	0344f263          	bgeu	s1,s4,80004ed0 <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80004eb0:	02049593          	slli	a1,s1,0x20
    80004eb4:	9181                	srli	a1,a1,0x20
    80004eb6:	95e2                	add	a1,a1,s8
    80004eb8:	855a                	mv	a0,s6
    80004eba:	988fc0ef          	jal	80001042 <walkaddr>
    80004ebe:	862a                	mv	a2,a0
    if (pa == 0)
    80004ec0:	d561                	beqz	a0,80004e88 <kexec+0xce>
    if (sz - i < PGSIZE)
    80004ec2:	409a07bb          	subw	a5,s4,s1
    80004ec6:	893e                	mv	s2,a5
    80004ec8:	fcfcf6e3          	bgeu	s9,a5,80004e94 <kexec+0xda>
    80004ecc:	8956                	mv	s2,s5
    80004ece:	b7d9                	j	80004e94 <kexec+0xda>
    sz = sz1;
    80004ed0:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004ed4:	2d05                	addiw	s10,s10,1
    80004ed6:	038d869b          	addiw	a3,s11,56
    80004eda:	e8845783          	lhu	a5,-376(s0)
    80004ede:	06fd5f63          	bge	s10,a5,80004f5c <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004ee2:	8db6                	mv	s11,a3
    80004ee4:	03800713          	li	a4,56
    80004ee8:	e1840613          	addi	a2,s0,-488
    80004eec:	4581                	li	a1,0
    80004eee:	854e                	mv	a0,s3
    80004ef0:	bc3fe0ef          	jal	80003ab2 <readi>
    80004ef4:	03800793          	li	a5,56
    80004ef8:	1ef51063          	bne	a0,a5,800050d8 <kexec+0x31e>
    if (ph.type != ELF_PROG_LOAD)
    80004efc:	e1842783          	lw	a5,-488(s0)
    80004f00:	4705                	li	a4,1
    80004f02:	fce799e3          	bne	a5,a4,80004ed4 <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    80004f06:	e4043483          	ld	s1,-448(s0)
    80004f0a:	e3843783          	ld	a5,-456(s0)
    80004f0e:	1ef4e563          	bltu	s1,a5,800050f8 <kexec+0x33e>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80004f12:	e2843783          	ld	a5,-472(s0)
    80004f16:	94be                	add	s1,s1,a5
    80004f18:	1ef4e363          	bltu	s1,a5,800050fe <kexec+0x344>
    if (ph.vaddr % PGSIZE != 0)
    80004f1c:	df043703          	ld	a4,-528(s0)
    80004f20:	8ff9                	and	a5,a5,a4
    80004f22:	1e079163          	bnez	a5,80005104 <kexec+0x34a>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80004f26:	e1c42503          	lw	a0,-484(s0)
    80004f2a:	e71ff0ef          	jal	80004d9a <flags2perm>
    80004f2e:	86aa                	mv	a3,a0
    80004f30:	8626                	mv	a2,s1
    80004f32:	85ca                	mv	a1,s2
    80004f34:	855a                	mv	a0,s6
    80004f36:	be2fc0ef          	jal	80001318 <uvmalloc>
    80004f3a:	dea43c23          	sd	a0,-520(s0)
    80004f3e:	1c050663          	beqz	a0,8000510a <kexec+0x350>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004f42:	e3842a03          	lw	s4,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004f46:	000a0863          	beqz	s4,80004f56 <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004f4a:	e2843c03          	ld	s8,-472(s0)
    80004f4e:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004f52:	4481                	li	s1,0
    80004f54:	bfb1                	j	80004eb0 <kexec+0xf6>
    sz = sz1;
    80004f56:	df843903          	ld	s2,-520(s0)
    80004f5a:	bfad                	j	80004ed4 <kexec+0x11a>
    80004f5c:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004f5e:	854e                	mv	a0,s3
    80004f60:	9cdfe0ef          	jal	8000392c <iunlockput>
  end_op();
    80004f64:	a78ff0ef          	jal	800041dc <end_op>
  p = myproc();
    80004f68:	a03fc0ef          	jal	8000196a <myproc>
    80004f6c:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004f6e:	04853a83          	ld	s5,72(a0)
  sz = PGROUNDUP(sz);
    80004f72:	6c05                	lui	s8,0x1
    80004f74:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    80004f76:	9c4a                	add	s8,s8,s2
    80004f78:	77fd                	lui	a5,0xfffff
    80004f7a:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80004f7e:	4691                	li	a3,4
    80004f80:	6609                	lui	a2,0x2
    80004f82:	9662                	add	a2,a2,s8
    80004f84:	85e2                	mv	a1,s8
    80004f86:	855a                	mv	a0,s6
    80004f88:	b90fc0ef          	jal	80001318 <uvmalloc>
    80004f8c:	892a                	mv	s2,a0
    80004f8e:	e10d                	bnez	a0,80004fb0 <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    80004f90:	85e2                	mv	a1,s8
    80004f92:	855a                	mv	a0,s6
    80004f94:	b61fc0ef          	jal	80001af4 <proc_freepagetable>
  return -1;
    80004f98:	557d                	li	a0,-1
    80004f9a:	79be                	ld	s3,488(sp)
    80004f9c:	7a1e                	ld	s4,480(sp)
    80004f9e:	6afe                	ld	s5,472(sp)
    80004fa0:	6b5e                	ld	s6,464(sp)
    80004fa2:	6bbe                	ld	s7,456(sp)
    80004fa4:	6c1e                	ld	s8,448(sp)
    80004fa6:	7cfa                	ld	s9,440(sp)
    80004fa8:	7d5a                	ld	s10,432(sp)
    80004faa:	b569                	j	80004e34 <kexec+0x7a>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004fac:	4901                	li	s2,0
    80004fae:	bf45                	j	80004f5e <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80004fb0:	75f9                	lui	a1,0xffffe
    80004fb2:	95aa                	add	a1,a1,a0
    80004fb4:	855a                	mv	a0,s6
    80004fb6:	d34fc0ef          	jal	800014ea <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004fba:	80090a13          	addi	s4,s2,-2048
    80004fbe:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    80004fc2:	e0843783          	ld	a5,-504(s0)
    80004fc6:	6388                	ld	a0,0(a5)
    80004fc8:	c555                	beqz	a0,80005074 <kexec+0x2ba>
  sp = sz;
    80004fca:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80004fcc:	4481                	li	s1,0
    ustack[argc] = sp;
    80004fce:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80004fd2:	ec3fb0ef          	jal	80000e94 <strlen>
    80004fd6:	0015079b          	addiw	a5,a0,1
    80004fda:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004fde:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80004fe2:	134c6763          	bltu	s8,s4,80005110 <kexec+0x356>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004fe6:	e0843d03          	ld	s10,-504(s0)
    80004fea:	000d3c83          	ld	s9,0(s10)
    80004fee:	8566                	mv	a0,s9
    80004ff0:	ea5fb0ef          	jal	80000e94 <strlen>
    80004ff4:	0015071b          	addiw	a4,a0,1
    80004ff8:	86e6                	mv	a3,s9
    80004ffa:	8662                	mv	a2,s8
    80004ffc:	85ca                	mv	a1,s2
    80004ffe:	855a                	mv	a0,s6
    80005000:	dacfc0ef          	jal	800015ac <copyout>
    80005004:	10054863          	bltz	a0,80005114 <kexec+0x35a>
    ustack[argc] = sp;
    80005008:	00349793          	slli	a5,s1,0x3
    8000500c:	97de                	add	a5,a5,s7
    8000500e:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffd7ec8>
  for (argc = 0; argv[argc]; argc++) {
    80005012:	0485                	addi	s1,s1,1
    80005014:	008d0793          	addi	a5,s10,8
    80005018:	e0f43423          	sd	a5,-504(s0)
    8000501c:	008d3503          	ld	a0,8(s10)
    80005020:	f94d                	bnez	a0,80004fd2 <kexec+0x218>
  ustack[argc] = 0;
    80005022:	00349793          	slli	a5,s1,0x3
    80005026:	fa078793          	addi	a5,a5,-96
    8000502a:	ff040713          	addi	a4,s0,-16
    8000502e:	97ba                	add	a5,a5,a4
    80005030:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80005034:	00349713          	slli	a4,s1,0x3
    80005038:	0721                	addi	a4,a4,8
    8000503a:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    8000503e:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    80005042:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    80005044:	f54be6e3          	bltu	s7,s4,80004f90 <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80005048:	e9040693          	addi	a3,s0,-368
    8000504c:	865e                	mv	a2,s7
    8000504e:	85ca                	mv	a1,s2
    80005050:	855a                	mv	a0,s6
    80005052:	d5afc0ef          	jal	800015ac <copyout>
    80005056:	f2054de3          	bltz	a0,80004f90 <kexec+0x1d6>
  p->trapframe->a1 = sp;
    8000505a:	0589b783          	ld	a5,88(s3)
    8000505e:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    80005062:	e0043783          	ld	a5,-512(s0)
    80005066:	0007c703          	lbu	a4,0(a5)
    8000506a:	c30d                	beqz	a4,8000508c <kexec+0x2d2>
    8000506c:	0785                	addi	a5,a5,1
    if (*s == '/')
    8000506e:	02f00693          	li	a3,47
    80005072:	a801                	j	80005082 <kexec+0x2c8>
  sp = sz;
    80005074:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80005076:	4481                	li	s1,0
    80005078:	b76d                	j	80005022 <kexec+0x268>
  for (last = s = path; *s; s++)
    8000507a:	0785                	addi	a5,a5,1
    8000507c:	fff7c703          	lbu	a4,-1(a5)
    80005080:	c711                	beqz	a4,8000508c <kexec+0x2d2>
    if (*s == '/')
    80005082:	fed71ce3          	bne	a4,a3,8000507a <kexec+0x2c0>
      last = s + 1;
    80005086:	e0f43023          	sd	a5,-512(s0)
    8000508a:	bfc5                	j	8000507a <kexec+0x2c0>
  safestrcpy(p->name, last, sizeof(p->name));
    8000508c:	4641                	li	a2,16
    8000508e:	e0043583          	ld	a1,-512(s0)
    80005092:	15898513          	addi	a0,s3,344
    80005096:	dc9fb0ef          	jal	80000e5e <safestrcpy>
  oldpagetable = p->pagetable;
    8000509a:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    8000509e:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    800050a2:	0529b423          	sd	s2,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    800050a6:	0589b783          	ld	a5,88(s3)
    800050aa:	e6843703          	ld	a4,-408(s0)
    800050ae:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    800050b0:	0589b783          	ld	a5,88(s3)
    800050b4:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    800050b8:	85d6                	mv	a1,s5
    800050ba:	a3bfc0ef          	jal	80001af4 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    800050be:	0004851b          	sext.w	a0,s1
    800050c2:	79be                	ld	s3,488(sp)
    800050c4:	7a1e                	ld	s4,480(sp)
    800050c6:	6afe                	ld	s5,472(sp)
    800050c8:	6b5e                	ld	s6,464(sp)
    800050ca:	6bbe                	ld	s7,456(sp)
    800050cc:	6c1e                	ld	s8,448(sp)
    800050ce:	7cfa                	ld	s9,440(sp)
    800050d0:	7d5a                	ld	s10,432(sp)
    800050d2:	b38d                	j	80004e34 <kexec+0x7a>
    800050d4:	6b5e                	ld	s6,464(sp)
    800050d6:	bb81                	j	80004e26 <kexec+0x6c>
    800050d8:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    800050dc:	df843583          	ld	a1,-520(s0)
    800050e0:	855a                	mv	a0,s6
    800050e2:	a13fc0ef          	jal	80001af4 <proc_freepagetable>
  if (ip) {
    800050e6:	7a1e                	ld	s4,480(sp)
    800050e8:	6afe                	ld	s5,472(sp)
    800050ea:	6b5e                	ld	s6,464(sp)
    800050ec:	6bbe                	ld	s7,456(sp)
    800050ee:	6c1e                	ld	s8,448(sp)
    800050f0:	7cfa                	ld	s9,440(sp)
    800050f2:	7d5a                	ld	s10,432(sp)
    800050f4:	7dba                	ld	s11,424(sp)
    800050f6:	bb05                	j	80004e26 <kexec+0x6c>
    800050f8:	df243c23          	sd	s2,-520(s0)
    800050fc:	b7c5                	j	800050dc <kexec+0x322>
    800050fe:	df243c23          	sd	s2,-520(s0)
    80005102:	bfe9                	j	800050dc <kexec+0x322>
    80005104:	df243c23          	sd	s2,-520(s0)
    80005108:	bfd1                	j	800050dc <kexec+0x322>
    8000510a:	df243c23          	sd	s2,-520(s0)
    8000510e:	b7f9                	j	800050dc <kexec+0x322>
  sz = sz1;
    80005110:	8c4a                	mv	s8,s2
    80005112:	bdbd                	j	80004f90 <kexec+0x1d6>
    80005114:	8c4a                	mv	s8,s2
    80005116:	bdad                	j	80004f90 <kexec+0x1d6>

0000000080005118 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005118:	7179                	addi	sp,sp,-48
    8000511a:	f406                	sd	ra,40(sp)
    8000511c:	f022                	sd	s0,32(sp)
    8000511e:	ec26                	sd	s1,24(sp)
    80005120:	e84a                	sd	s2,16(sp)
    80005122:	1800                	addi	s0,sp,48
    80005124:	892e                	mv	s2,a1
    80005126:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80005128:	fdc40593          	addi	a1,s0,-36
    8000512c:	a03fd0ef          	jal	80002b2e <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80005130:	fdc42703          	lw	a4,-36(s0)
    80005134:	47bd                	li	a5,15
    80005136:	02e7ea63          	bltu	a5,a4,8000516a <argfd+0x52>
    8000513a:	831fc0ef          	jal	8000196a <myproc>
    8000513e:	fdc42703          	lw	a4,-36(s0)
    80005142:	00371793          	slli	a5,a4,0x3
    80005146:	0d078793          	addi	a5,a5,208
    8000514a:	953e                	add	a0,a0,a5
    8000514c:	611c                	ld	a5,0(a0)
    8000514e:	c385                	beqz	a5,8000516e <argfd+0x56>
    return -1;
  if (pfd)
    80005150:	00090463          	beqz	s2,80005158 <argfd+0x40>
    *pfd = fd;
    80005154:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80005158:	4501                	li	a0,0
  if (pf)
    8000515a:	c091                	beqz	s1,8000515e <argfd+0x46>
    *pf = f;
    8000515c:	e09c                	sd	a5,0(s1)
}
    8000515e:	70a2                	ld	ra,40(sp)
    80005160:	7402                	ld	s0,32(sp)
    80005162:	64e2                	ld	s1,24(sp)
    80005164:	6942                	ld	s2,16(sp)
    80005166:	6145                	addi	sp,sp,48
    80005168:	8082                	ret
    return -1;
    8000516a:	557d                	li	a0,-1
    8000516c:	bfcd                	j	8000515e <argfd+0x46>
    8000516e:	557d                	li	a0,-1
    80005170:	b7fd                	j	8000515e <argfd+0x46>

0000000080005172 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80005172:	1101                	addi	sp,sp,-32
    80005174:	ec06                	sd	ra,24(sp)
    80005176:	e822                	sd	s0,16(sp)
    80005178:	e426                	sd	s1,8(sp)
    8000517a:	1000                	addi	s0,sp,32
    8000517c:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    8000517e:	fecfc0ef          	jal	8000196a <myproc>
    80005182:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80005184:	0d050793          	addi	a5,a0,208
    80005188:	4501                	li	a0,0
    8000518a:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    8000518c:	6398                	ld	a4,0(a5)
    8000518e:	cb19                	beqz	a4,800051a4 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    80005190:	2505                	addiw	a0,a0,1
    80005192:	07a1                	addi	a5,a5,8
    80005194:	fed51ce3          	bne	a0,a3,8000518c <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005198:	557d                	li	a0,-1
}
    8000519a:	60e2                	ld	ra,24(sp)
    8000519c:	6442                	ld	s0,16(sp)
    8000519e:	64a2                	ld	s1,8(sp)
    800051a0:	6105                	addi	sp,sp,32
    800051a2:	8082                	ret
      p->ofile[fd] = f;
    800051a4:	00351793          	slli	a5,a0,0x3
    800051a8:	0d078793          	addi	a5,a5,208
    800051ac:	963e                	add	a2,a2,a5
    800051ae:	e204                	sd	s1,0(a2)
      return fd;
    800051b0:	b7ed                	j	8000519a <fdalloc+0x28>

00000000800051b2 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    800051b2:	715d                	addi	sp,sp,-80
    800051b4:	e486                	sd	ra,72(sp)
    800051b6:	e0a2                	sd	s0,64(sp)
    800051b8:	fc26                	sd	s1,56(sp)
    800051ba:	f84a                	sd	s2,48(sp)
    800051bc:	f44e                	sd	s3,40(sp)
    800051be:	f052                	sd	s4,32(sp)
    800051c0:	ec56                	sd	s5,24(sp)
    800051c2:	0880                	addi	s0,sp,80
    800051c4:	89ae                	mv	s3,a1
    800051c6:	8a32                	mv	s4,a2
    800051c8:	8ab6                	mv	s5,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    800051ca:	fb040593          	addi	a1,s0,-80
    800051ce:	dbffe0ef          	jal	80003f8c <nameiparent>
    800051d2:	84aa                	mv	s1,a0
    800051d4:	12050163          	beqz	a0,800052f6 <create+0x144>
    return 0;

  ilock(dp);
    800051d8:	c88fe0ef          	jal	80003660 <ilock>

  if (dp->nlink == 0) {
    800051dc:	04a49783          	lh	a5,74(s1)
    800051e0:	c7d9                	beqz	a5,8000526e <create+0xbc>
    iunlockput(dp);
    return 0;
  }

  // MODULE 5: Check write permission on parent directory dp
  if (check_perm(dp, PERM_WRITE) < 0) {
    800051e2:	4589                	li	a1,2
    800051e4:	8526                	mv	a0,s1
    800051e6:	d78fe0ef          	jal	8000375e <check_perm>
    800051ea:	08054763          	bltz	a0,80005278 <create+0xc6>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    800051ee:	4785                	li	a5,1
    800051f0:	08f99e63          	bne	s3,a5,8000528c <create+0xda>
    800051f4:	04a49703          	lh	a4,74(s1)
    800051f8:	67a1                	lui	a5,0x8
    800051fa:	17fd                	addi	a5,a5,-1 # 7fff <_entry-0x7fff8001>
    800051fc:	08f70363          	beq	a4,a5,80005282 <create+0xd0>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80005200:	4601                	li	a2,0
    80005202:	fb040593          	addi	a1,s0,-80
    80005206:	8526                	mv	a0,s1
    80005208:	ab9fe0ef          	jal	80003cc0 <dirlookup>
    8000520c:	892a                	mv	s2,a0
    8000520e:	14051463          	bnez	a0,80005356 <create+0x1a4>
    }
    iunlockput(ip);
    return 0;
  }

  if ((ip = ialloc(dp->dev, type)) == 0) {
    80005212:	85ce                	mv	a1,s3
    80005214:	4088                	lw	a0,0(s1)
    80005216:	acafe0ef          	jal	800034e0 <ialloc>
    8000521a:	892a                	mv	s2,a0
    8000521c:	cd45                	beqz	a0,800052d4 <create+0x122>
    iunlockput(dp);
    return 0;
  }

  ilock(ip);
    8000521e:	c42fe0ef          	jal	80003660 <ilock>
  ip->major = major;
    80005222:	05491323          	sh	s4,70(s2)
  ip->minor = minor;
    80005226:	05591423          	sh	s5,72(s2)
  ip->nlink = 1;
    8000522a:	4785                	li	a5,1
    8000522c:	04f91523          	sh	a5,74(s2)

  // MODULE 5: Initialize ownership and permissions
  struct proc *p = myproc();
    80005230:	f3afc0ef          	jal	8000196a <myproc>
  ip->uid = p ? p->uid : 0;
    80005234:	4781                	li	a5,0
    80005236:	c119                	beqz	a0,8000523c <create+0x8a>
    80005238:	1a851783          	lh	a5,424(a0)
    8000523c:	04f91823          	sh	a5,80(s2)
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    80005240:	4785                	li	a5,1
    80005242:	0af98c63          	beq	s3,a5,800052fa <create+0x148>
    80005246:	1a400793          	li	a5,420
    8000524a:	04f91923          	sh	a5,82(s2)

  iupdate(ip);
    8000524e:	854a                	mv	a0,s2
    80005250:	b4cfe0ef          	jal	8000359c <iupdate>
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
      goto fail;
  }

  if (dirlink(dp, name, ip->inum) < 0)
    80005254:	00492603          	lw	a2,4(s2)
    80005258:	fb040593          	addi	a1,s0,-80
    8000525c:	8526                	mv	a0,s1
    8000525e:	c6bfe0ef          	jal	80003ec8 <dirlink>
    80005262:	06054d63          	bltz	a0,800052dc <create+0x12a>
    // now that success is guaranteed:
    dp->nlink++; // for ".."
    iupdate(dp);
  }

  iunlockput(dp);
    80005266:	8526                	mv	a0,s1
    80005268:	ec4fe0ef          	jal	8000392c <iunlockput>

  return ip;
    8000526c:	a8fd                	j	8000536a <create+0x1b8>
    iunlockput(dp);
    8000526e:	8526                	mv	a0,s1
    80005270:	ebcfe0ef          	jal	8000392c <iunlockput>
    return 0;
    80005274:	4901                	li	s2,0
    80005276:	a8d5                	j	8000536a <create+0x1b8>
    iunlockput(dp);
    80005278:	8526                	mv	a0,s1
    8000527a:	eb2fe0ef          	jal	8000392c <iunlockput>
    return 0;
    8000527e:	4901                	li	s2,0
    80005280:	a0ed                	j	8000536a <create+0x1b8>
    iunlockput(dp);
    80005282:	8526                	mv	a0,s1
    80005284:	ea8fe0ef          	jal	8000392c <iunlockput>
    return 0;
    80005288:	4901                	li	s2,0
    8000528a:	a0c5                	j	8000536a <create+0x1b8>
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    8000528c:	4601                	li	a2,0
    8000528e:	fb040593          	addi	a1,s0,-80
    80005292:	8526                	mv	a0,s1
    80005294:	a2dfe0ef          	jal	80003cc0 <dirlookup>
    80005298:	892a                	mv	s2,a0
    8000529a:	dd25                	beqz	a0,80005212 <create+0x60>
    iunlockput(dp);
    8000529c:	8526                	mv	a0,s1
    8000529e:	e8efe0ef          	jal	8000392c <iunlockput>
    ilock(ip);
    800052a2:	854a                	mv	a0,s2
    800052a4:	bbcfe0ef          	jal	80003660 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE)) {
    800052a8:	4789                	li	a5,2
    800052aa:	0af99c63          	bne	s3,a5,80005362 <create+0x1b0>
    800052ae:	04495783          	lhu	a5,68(s2)
    800052b2:	37f9                	addiw	a5,a5,-2
    800052b4:	17c2                	slli	a5,a5,0x30
    800052b6:	93c1                	srli	a5,a5,0x30
    800052b8:	4705                	li	a4,1
    800052ba:	0af76463          	bltu	a4,a5,80005362 <create+0x1b0>
      if (check_perm(ip, PERM_WRITE) < 0) {
    800052be:	4589                	li	a1,2
    800052c0:	854a                	mv	a0,s2
    800052c2:	c9cfe0ef          	jal	8000375e <check_perm>
    800052c6:	0a055263          	bgez	a0,8000536a <create+0x1b8>
        iunlockput(ip);
    800052ca:	854a                	mv	a0,s2
    800052cc:	e60fe0ef          	jal	8000392c <iunlockput>
        return 0;
    800052d0:	4901                	li	s2,0
    800052d2:	a861                	j	8000536a <create+0x1b8>
    iunlockput(dp);
    800052d4:	8526                	mv	a0,s1
    800052d6:	e56fe0ef          	jal	8000392c <iunlockput>
    return 0;
    800052da:	a841                	j	8000536a <create+0x1b8>

fail:
  // something went wrong. de-allocate ip.
  ip->nlink = 0;
    800052dc:	04091523          	sh	zero,74(s2)
  iupdate(ip);
    800052e0:	854a                	mv	a0,s2
    800052e2:	abafe0ef          	jal	8000359c <iupdate>
  iunlockput(ip);
    800052e6:	854a                	mv	a0,s2
    800052e8:	e44fe0ef          	jal	8000392c <iunlockput>
  iunlockput(dp);
    800052ec:	8526                	mv	a0,s1
    800052ee:	e3efe0ef          	jal	8000392c <iunlockput>
  return 0;
    800052f2:	4901                	li	s2,0
    800052f4:	a89d                	j	8000536a <create+0x1b8>
    return 0;
    800052f6:	892a                	mv	s2,a0
    800052f8:	a88d                	j	8000536a <create+0x1b8>
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    800052fa:	1ed00793          	li	a5,493
    800052fe:	04f91923          	sh	a5,82(s2)
  iupdate(ip);
    80005302:	854a                	mv	a0,s2
    80005304:	a98fe0ef          	jal	8000359c <iupdate>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80005308:	00492603          	lw	a2,4(s2)
    8000530c:	00003597          	auipc	a1,0x3
    80005310:	2e458593          	addi	a1,a1,740 # 800085f0 <etext+0x5f0>
    80005314:	854a                	mv	a0,s2
    80005316:	bb3fe0ef          	jal	80003ec8 <dirlink>
    8000531a:	fc0541e3          	bltz	a0,800052dc <create+0x12a>
    8000531e:	40d0                	lw	a2,4(s1)
    80005320:	00003597          	auipc	a1,0x3
    80005324:	2c858593          	addi	a1,a1,712 # 800085e8 <etext+0x5e8>
    80005328:	854a                	mv	a0,s2
    8000532a:	b9ffe0ef          	jal	80003ec8 <dirlink>
    8000532e:	fa0547e3          	bltz	a0,800052dc <create+0x12a>
  if (dirlink(dp, name, ip->inum) < 0)
    80005332:	00492603          	lw	a2,4(s2)
    80005336:	fb040593          	addi	a1,s0,-80
    8000533a:	8526                	mv	a0,s1
    8000533c:	b8dfe0ef          	jal	80003ec8 <dirlink>
    80005340:	f8054ee3          	bltz	a0,800052dc <create+0x12a>
    dp->nlink++; // for ".."
    80005344:	04a4d783          	lhu	a5,74(s1)
    80005348:	2785                	addiw	a5,a5,1
    8000534a:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000534e:	8526                	mv	a0,s1
    80005350:	a4cfe0ef          	jal	8000359c <iupdate>
    80005354:	bf09                	j	80005266 <create+0xb4>
    iunlockput(dp);
    80005356:	8526                	mv	a0,s1
    80005358:	dd4fe0ef          	jal	8000392c <iunlockput>
    ilock(ip);
    8000535c:	854a                	mv	a0,s2
    8000535e:	b02fe0ef          	jal	80003660 <ilock>
    iunlockput(ip);
    80005362:	854a                	mv	a0,s2
    80005364:	dc8fe0ef          	jal	8000392c <iunlockput>
    return 0;
    80005368:	4901                	li	s2,0
}
    8000536a:	854a                	mv	a0,s2
    8000536c:	60a6                	ld	ra,72(sp)
    8000536e:	6406                	ld	s0,64(sp)
    80005370:	74e2                	ld	s1,56(sp)
    80005372:	7942                	ld	s2,48(sp)
    80005374:	79a2                	ld	s3,40(sp)
    80005376:	7a02                	ld	s4,32(sp)
    80005378:	6ae2                	ld	s5,24(sp)
    8000537a:	6161                	addi	sp,sp,80
    8000537c:	8082                	ret

000000008000537e <sys_dup>:
{
    8000537e:	7179                	addi	sp,sp,-48
    80005380:	f406                	sd	ra,40(sp)
    80005382:	f022                	sd	s0,32(sp)
    80005384:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80005386:	fd840613          	addi	a2,s0,-40
    8000538a:	4581                	li	a1,0
    8000538c:	4501                	li	a0,0
    8000538e:	d8bff0ef          	jal	80005118 <argfd>
    return -1;
    80005392:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    80005394:	02054363          	bltz	a0,800053ba <sys_dup+0x3c>
    80005398:	ec26                	sd	s1,24(sp)
    8000539a:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    8000539c:	fd843483          	ld	s1,-40(s0)
    800053a0:	8526                	mv	a0,s1
    800053a2:	dd1ff0ef          	jal	80005172 <fdalloc>
    800053a6:	892a                	mv	s2,a0
    return -1;
    800053a8:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    800053aa:	00054d63          	bltz	a0,800053c4 <sys_dup+0x46>
  filedup(f);
    800053ae:	8526                	mv	a0,s1
    800053b0:	a14ff0ef          	jal	800045c4 <filedup>
  return fd;
    800053b4:	87ca                	mv	a5,s2
    800053b6:	64e2                	ld	s1,24(sp)
    800053b8:	6942                	ld	s2,16(sp)
}
    800053ba:	853e                	mv	a0,a5
    800053bc:	70a2                	ld	ra,40(sp)
    800053be:	7402                	ld	s0,32(sp)
    800053c0:	6145                	addi	sp,sp,48
    800053c2:	8082                	ret
    800053c4:	64e2                	ld	s1,24(sp)
    800053c6:	6942                	ld	s2,16(sp)
    800053c8:	bfcd                	j	800053ba <sys_dup+0x3c>

00000000800053ca <sys_read>:
{
    800053ca:	7179                	addi	sp,sp,-48
    800053cc:	f406                	sd	ra,40(sp)
    800053ce:	f022                	sd	s0,32(sp)
    800053d0:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    800053d2:	fd840593          	addi	a1,s0,-40
    800053d6:	4505                	li	a0,1
    800053d8:	f72fd0ef          	jal	80002b4a <argaddr>
  argint(2, &n);
    800053dc:	fe440593          	addi	a1,s0,-28
    800053e0:	4509                	li	a0,2
    800053e2:	f4cfd0ef          	jal	80002b2e <argint>
  if (argfd(0, 0, &f) < 0)
    800053e6:	fe840613          	addi	a2,s0,-24
    800053ea:	4581                	li	a1,0
    800053ec:	4501                	li	a0,0
    800053ee:	d2bff0ef          	jal	80005118 <argfd>
    800053f2:	87aa                	mv	a5,a0
    return -1;
    800053f4:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800053f6:	0007ca63          	bltz	a5,8000540a <sys_read+0x40>
  return fileread(f, p, n);
    800053fa:	fe442603          	lw	a2,-28(s0)
    800053fe:	fd843583          	ld	a1,-40(s0)
    80005402:	fe843503          	ld	a0,-24(s0)
    80005406:	c28ff0ef          	jal	8000482e <fileread>
}
    8000540a:	70a2                	ld	ra,40(sp)
    8000540c:	7402                	ld	s0,32(sp)
    8000540e:	6145                	addi	sp,sp,48
    80005410:	8082                	ret

0000000080005412 <sys_write>:
{
    80005412:	7179                	addi	sp,sp,-48
    80005414:	f406                	sd	ra,40(sp)
    80005416:	f022                	sd	s0,32(sp)
    80005418:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000541a:	fd840593          	addi	a1,s0,-40
    8000541e:	4505                	li	a0,1
    80005420:	f2afd0ef          	jal	80002b4a <argaddr>
  argint(2, &n);
    80005424:	fe440593          	addi	a1,s0,-28
    80005428:	4509                	li	a0,2
    8000542a:	f04fd0ef          	jal	80002b2e <argint>
  if (argfd(0, 0, &f) < 0)
    8000542e:	fe840613          	addi	a2,s0,-24
    80005432:	4581                	li	a1,0
    80005434:	4501                	li	a0,0
    80005436:	ce3ff0ef          	jal	80005118 <argfd>
    8000543a:	87aa                	mv	a5,a0
    return -1;
    8000543c:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000543e:	0007ca63          	bltz	a5,80005452 <sys_write+0x40>
  return filewrite(f, p, n);
    80005442:	fe442603          	lw	a2,-28(s0)
    80005446:	fd843583          	ld	a1,-40(s0)
    8000544a:	fe843503          	ld	a0,-24(s0)
    8000544e:	caeff0ef          	jal	800048fc <filewrite>
}
    80005452:	70a2                	ld	ra,40(sp)
    80005454:	7402                	ld	s0,32(sp)
    80005456:	6145                	addi	sp,sp,48
    80005458:	8082                	ret

000000008000545a <sys_close>:
{
    8000545a:	1101                	addi	sp,sp,-32
    8000545c:	ec06                	sd	ra,24(sp)
    8000545e:	e822                	sd	s0,16(sp)
    80005460:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    80005462:	fe040613          	addi	a2,s0,-32
    80005466:	fec40593          	addi	a1,s0,-20
    8000546a:	4501                	li	a0,0
    8000546c:	cadff0ef          	jal	80005118 <argfd>
    return -1;
    80005470:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    80005472:	02054163          	bltz	a0,80005494 <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    80005476:	cf4fc0ef          	jal	8000196a <myproc>
    8000547a:	fec42783          	lw	a5,-20(s0)
    8000547e:	078e                	slli	a5,a5,0x3
    80005480:	0d078793          	addi	a5,a5,208
    80005484:	953e                	add	a0,a0,a5
    80005486:	00053023          	sd	zero,0(a0)
  fileclose(f);
    8000548a:	fe043503          	ld	a0,-32(s0)
    8000548e:	97cff0ef          	jal	8000460a <fileclose>
  return 0;
    80005492:	4781                	li	a5,0
}
    80005494:	853e                	mv	a0,a5
    80005496:	60e2                	ld	ra,24(sp)
    80005498:	6442                	ld	s0,16(sp)
    8000549a:	6105                	addi	sp,sp,32
    8000549c:	8082                	ret

000000008000549e <sys_fstat>:
{
    8000549e:	1101                	addi	sp,sp,-32
    800054a0:	ec06                	sd	ra,24(sp)
    800054a2:	e822                	sd	s0,16(sp)
    800054a4:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    800054a6:	fe040593          	addi	a1,s0,-32
    800054aa:	4505                	li	a0,1
    800054ac:	e9efd0ef          	jal	80002b4a <argaddr>
  if (argfd(0, 0, &f) < 0)
    800054b0:	fe840613          	addi	a2,s0,-24
    800054b4:	4581                	li	a1,0
    800054b6:	4501                	li	a0,0
    800054b8:	c61ff0ef          	jal	80005118 <argfd>
    800054bc:	87aa                	mv	a5,a0
    return -1;
    800054be:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800054c0:	0007c863          	bltz	a5,800054d0 <sys_fstat+0x32>
  return filestat(f, st);
    800054c4:	fe043583          	ld	a1,-32(s0)
    800054c8:	fe843503          	ld	a0,-24(s0)
    800054cc:	a00ff0ef          	jal	800046cc <filestat>
}
    800054d0:	60e2                	ld	ra,24(sp)
    800054d2:	6442                	ld	s0,16(sp)
    800054d4:	6105                	addi	sp,sp,32
    800054d6:	8082                	ret

00000000800054d8 <sys_link>:
{
    800054d8:	7169                	addi	sp,sp,-304
    800054da:	f606                	sd	ra,296(sp)
    800054dc:	f222                	sd	s0,288(sp)
    800054de:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800054e0:	08000613          	li	a2,128
    800054e4:	ed040593          	addi	a1,s0,-304
    800054e8:	4501                	li	a0,0
    800054ea:	e7cfd0ef          	jal	80002b66 <argstr>
    return -1;
    800054ee:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800054f0:	10054163          	bltz	a0,800055f2 <sys_link+0x11a>
    800054f4:	08000613          	li	a2,128
    800054f8:	f5040593          	addi	a1,s0,-176
    800054fc:	4505                	li	a0,1
    800054fe:	e68fd0ef          	jal	80002b66 <argstr>
    return -1;
    80005502:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005504:	0e054763          	bltz	a0,800055f2 <sys_link+0x11a>
    80005508:	ee26                	sd	s1,280(sp)
  begin_op();
    8000550a:	c47fe0ef          	jal	80004150 <begin_op>
  if ((ip = namei(old)) == 0) {
    8000550e:	ed040513          	addi	a0,s0,-304
    80005512:	a61fe0ef          	jal	80003f72 <namei>
    80005516:	84aa                	mv	s1,a0
    80005518:	cd35                	beqz	a0,80005594 <sys_link+0xbc>
  ilock(ip);
    8000551a:	946fe0ef          	jal	80003660 <ilock>
  if (ip->type == T_DIR) {
    8000551e:	04449703          	lh	a4,68(s1)
    80005522:	4785                	li	a5,1
    80005524:	06f70d63          	beq	a4,a5,8000559e <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    80005528:	04a49783          	lh	a5,74(s1)
    8000552c:	6721                	lui	a4,0x8
    8000552e:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80005530:	06e78f63          	beq	a5,a4,800055ae <sys_link+0xd6>
    80005534:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005536:	2785                	addiw	a5,a5,1
    80005538:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000553c:	8526                	mv	a0,s1
    8000553e:	85efe0ef          	jal	8000359c <iupdate>
  iunlock(ip);
    80005542:	8526                	mv	a0,s1
    80005544:	9dafe0ef          	jal	8000371e <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80005548:	fd040593          	addi	a1,s0,-48
    8000554c:	f5040513          	addi	a0,s0,-176
    80005550:	a3dfe0ef          	jal	80003f8c <nameiparent>
    80005554:	892a                	mv	s2,a0
    80005556:	c93d                	beqz	a0,800055cc <sys_link+0xf4>
  ilock(dp);
    80005558:	908fe0ef          	jal	80003660 <ilock>
  if (dp->nlink == 0) {
    8000555c:	04a91783          	lh	a5,74(s2)
    80005560:	cfb9                	beqz	a5,800055be <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    80005562:	854a                	mv	a0,s2
    80005564:	00092703          	lw	a4,0(s2)
    80005568:	409c                	lw	a5,0(s1)
    8000556a:	04f71e63          	bne	a4,a5,800055c6 <sys_link+0xee>
    8000556e:	40d0                	lw	a2,4(s1)
    80005570:	fd040593          	addi	a1,s0,-48
    80005574:	955fe0ef          	jal	80003ec8 <dirlink>
    80005578:	04054763          	bltz	a0,800055c6 <sys_link+0xee>
  iunlockput(dp);
    8000557c:	854a                	mv	a0,s2
    8000557e:	baefe0ef          	jal	8000392c <iunlockput>
  iput(ip);
    80005582:	8526                	mv	a0,s1
    80005584:	ad6fe0ef          	jal	8000385a <iput>
  end_op();
    80005588:	c55fe0ef          	jal	800041dc <end_op>
  return 0;
    8000558c:	4781                	li	a5,0
    8000558e:	64f2                	ld	s1,280(sp)
    80005590:	6952                	ld	s2,272(sp)
    80005592:	a085                	j	800055f2 <sys_link+0x11a>
    end_op();
    80005594:	c49fe0ef          	jal	800041dc <end_op>
    return -1;
    80005598:	57fd                	li	a5,-1
    8000559a:	64f2                	ld	s1,280(sp)
    8000559c:	a899                	j	800055f2 <sys_link+0x11a>
    iunlockput(ip);
    8000559e:	8526                	mv	a0,s1
    800055a0:	b8cfe0ef          	jal	8000392c <iunlockput>
    end_op();
    800055a4:	c39fe0ef          	jal	800041dc <end_op>
    return -1;
    800055a8:	57fd                	li	a5,-1
    800055aa:	64f2                	ld	s1,280(sp)
    800055ac:	a099                	j	800055f2 <sys_link+0x11a>
    iunlockput(ip);
    800055ae:	8526                	mv	a0,s1
    800055b0:	b7cfe0ef          	jal	8000392c <iunlockput>
    end_op();
    800055b4:	c29fe0ef          	jal	800041dc <end_op>
    return -1;
    800055b8:	57fd                	li	a5,-1
    800055ba:	64f2                	ld	s1,280(sp)
    800055bc:	a81d                	j	800055f2 <sys_link+0x11a>
    iunlockput(dp);
    800055be:	854a                	mv	a0,s2
    800055c0:	b6cfe0ef          	jal	8000392c <iunlockput>
    goto bad;
    800055c4:	a021                	j	800055cc <sys_link+0xf4>
    iunlockput(dp);
    800055c6:	854a                	mv	a0,s2
    800055c8:	b64fe0ef          	jal	8000392c <iunlockput>
  ilock(ip);
    800055cc:	8526                	mv	a0,s1
    800055ce:	892fe0ef          	jal	80003660 <ilock>
  ip->nlink--;
    800055d2:	04a4d783          	lhu	a5,74(s1)
    800055d6:	37fd                	addiw	a5,a5,-1
    800055d8:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800055dc:	8526                	mv	a0,s1
    800055de:	fbffd0ef          	jal	8000359c <iupdate>
  iunlockput(ip);
    800055e2:	8526                	mv	a0,s1
    800055e4:	b48fe0ef          	jal	8000392c <iunlockput>
  end_op();
    800055e8:	bf5fe0ef          	jal	800041dc <end_op>
  return -1;
    800055ec:	57fd                	li	a5,-1
    800055ee:	64f2                	ld	s1,280(sp)
    800055f0:	6952                	ld	s2,272(sp)
}
    800055f2:	853e                	mv	a0,a5
    800055f4:	70b2                	ld	ra,296(sp)
    800055f6:	7412                	ld	s0,288(sp)
    800055f8:	6155                	addi	sp,sp,304
    800055fa:	8082                	ret

00000000800055fc <sys_unlink>:
{
    800055fc:	7151                	addi	sp,sp,-240
    800055fe:	f586                	sd	ra,232(sp)
    80005600:	f1a2                	sd	s0,224(sp)
    80005602:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80005604:	08000613          	li	a2,128
    80005608:	f3040593          	addi	a1,s0,-208
    8000560c:	4501                	li	a0,0
    8000560e:	d58fd0ef          	jal	80002b66 <argstr>
    80005612:	16054363          	bltz	a0,80005778 <sys_unlink+0x17c>
    80005616:	eda6                	sd	s1,216(sp)
  begin_op();
    80005618:	b39fe0ef          	jal	80004150 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    8000561c:	fb040593          	addi	a1,s0,-80
    80005620:	f3040513          	addi	a0,s0,-208
    80005624:	969fe0ef          	jal	80003f8c <nameiparent>
    80005628:	84aa                	mv	s1,a0
    8000562a:	c161                	beqz	a0,800056ea <sys_unlink+0xee>
  ilock(dp);
    8000562c:	834fe0ef          	jal	80003660 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005630:	00003597          	auipc	a1,0x3
    80005634:	fc058593          	addi	a1,a1,-64 # 800085f0 <etext+0x5f0>
    80005638:	fb040513          	addi	a0,s0,-80
    8000563c:	e6efe0ef          	jal	80003caa <namecmp>
    80005640:	12050163          	beqz	a0,80005762 <sys_unlink+0x166>
    80005644:	00003597          	auipc	a1,0x3
    80005648:	fa458593          	addi	a1,a1,-92 # 800085e8 <etext+0x5e8>
    8000564c:	fb040513          	addi	a0,s0,-80
    80005650:	e5afe0ef          	jal	80003caa <namecmp>
    80005654:	10050763          	beqz	a0,80005762 <sys_unlink+0x166>
  if (check_perm(dp, PERM_WRITE) < 0)
    80005658:	4589                	li	a1,2
    8000565a:	8526                	mv	a0,s1
    8000565c:	902fe0ef          	jal	8000375e <check_perm>
    80005660:	10054163          	bltz	a0,80005762 <sys_unlink+0x166>
    80005664:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    80005666:	f2c40613          	addi	a2,s0,-212
    8000566a:	fb040593          	addi	a1,s0,-80
    8000566e:	8526                	mv	a0,s1
    80005670:	e50fe0ef          	jal	80003cc0 <dirlookup>
    80005674:	892a                	mv	s2,a0
    80005676:	0e050563          	beqz	a0,80005760 <sys_unlink+0x164>
    8000567a:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    8000567c:	fe5fd0ef          	jal	80003660 <ilock>
  if (ip->nlink < 1)
    80005680:	04a91783          	lh	a5,74(s2)
    80005684:	06f05863          	blez	a5,800056f4 <sys_unlink+0xf8>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    80005688:	04491703          	lh	a4,68(s2)
    8000568c:	4785                	li	a5,1
    8000568e:	06f70963          	beq	a4,a5,80005700 <sys_unlink+0x104>
  memset(&de, 0, sizeof(de));
    80005692:	fc040993          	addi	s3,s0,-64
    80005696:	4641                	li	a2,16
    80005698:	4581                	li	a1,0
    8000569a:	854e                	mv	a0,s3
    8000569c:	e6efb0ef          	jal	80000d0a <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800056a0:	4741                	li	a4,16
    800056a2:	f2c42683          	lw	a3,-212(s0)
    800056a6:	864e                	mv	a2,s3
    800056a8:	4581                	li	a1,0
    800056aa:	8526                	mv	a0,s1
    800056ac:	cf8fe0ef          	jal	80003ba4 <writei>
    800056b0:	47c1                	li	a5,16
    800056b2:	08f51863          	bne	a0,a5,80005742 <sys_unlink+0x146>
  if (ip->type == T_DIR) {
    800056b6:	04491703          	lh	a4,68(s2)
    800056ba:	4785                	li	a5,1
    800056bc:	08f70963          	beq	a4,a5,8000574e <sys_unlink+0x152>
  iunlockput(dp);
    800056c0:	8526                	mv	a0,s1
    800056c2:	a6afe0ef          	jal	8000392c <iunlockput>
  ip->nlink--;
    800056c6:	04a95783          	lhu	a5,74(s2)
    800056ca:	37fd                	addiw	a5,a5,-1
    800056cc:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    800056d0:	854a                	mv	a0,s2
    800056d2:	ecbfd0ef          	jal	8000359c <iupdate>
  iunlockput(ip);
    800056d6:	854a                	mv	a0,s2
    800056d8:	a54fe0ef          	jal	8000392c <iunlockput>
  end_op();
    800056dc:	b01fe0ef          	jal	800041dc <end_op>
  return 0;
    800056e0:	4501                	li	a0,0
    800056e2:	64ee                	ld	s1,216(sp)
    800056e4:	694e                	ld	s2,208(sp)
    800056e6:	69ae                	ld	s3,200(sp)
    800056e8:	a061                	j	80005770 <sys_unlink+0x174>
    end_op();
    800056ea:	af3fe0ef          	jal	800041dc <end_op>
    return -1;
    800056ee:	557d                	li	a0,-1
    800056f0:	64ee                	ld	s1,216(sp)
    800056f2:	a8bd                	j	80005770 <sys_unlink+0x174>
    panic("unlink: nlink < 1");
    800056f4:	00003517          	auipc	a0,0x3
    800056f8:	f0450513          	addi	a0,a0,-252 # 800085f8 <etext+0x5f8>
    800056fc:	95afb0ef          	jal	80000856 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005700:	04c92703          	lw	a4,76(s2)
    80005704:	02000793          	li	a5,32
    80005708:	f8e7f5e3          	bgeu	a5,a4,80005692 <sys_unlink+0x96>
    8000570c:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000570e:	4741                	li	a4,16
    80005710:	86ce                	mv	a3,s3
    80005712:	f1840613          	addi	a2,s0,-232
    80005716:	4581                	li	a1,0
    80005718:	854a                	mv	a0,s2
    8000571a:	b98fe0ef          	jal	80003ab2 <readi>
    8000571e:	47c1                	li	a5,16
    80005720:	00f51b63          	bne	a0,a5,80005736 <sys_unlink+0x13a>
    if (de.inum != 0)
    80005724:	f1845783          	lhu	a5,-232(s0)
    80005728:	ebb1                	bnez	a5,8000577c <sys_unlink+0x180>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    8000572a:	29c1                	addiw	s3,s3,16
    8000572c:	04c92783          	lw	a5,76(s2)
    80005730:	fcf9efe3          	bltu	s3,a5,8000570e <sys_unlink+0x112>
    80005734:	bfb9                	j	80005692 <sys_unlink+0x96>
      panic("isdirempty: readi");
    80005736:	00003517          	auipc	a0,0x3
    8000573a:	eda50513          	addi	a0,a0,-294 # 80008610 <etext+0x610>
    8000573e:	918fb0ef          	jal	80000856 <panic>
    panic("unlink: writei");
    80005742:	00003517          	auipc	a0,0x3
    80005746:	ee650513          	addi	a0,a0,-282 # 80008628 <etext+0x628>
    8000574a:	90cfb0ef          	jal	80000856 <panic>
    dp->nlink--;
    8000574e:	04a4d783          	lhu	a5,74(s1)
    80005752:	37fd                	addiw	a5,a5,-1
    80005754:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005758:	8526                	mv	a0,s1
    8000575a:	e43fd0ef          	jal	8000359c <iupdate>
    8000575e:	b78d                	j	800056c0 <sys_unlink+0xc4>
    80005760:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005762:	8526                	mv	a0,s1
    80005764:	9c8fe0ef          	jal	8000392c <iunlockput>
  end_op();
    80005768:	a75fe0ef          	jal	800041dc <end_op>
  return -1;
    8000576c:	557d                	li	a0,-1
    8000576e:	64ee                	ld	s1,216(sp)
}
    80005770:	70ae                	ld	ra,232(sp)
    80005772:	740e                	ld	s0,224(sp)
    80005774:	616d                	addi	sp,sp,240
    80005776:	8082                	ret
    return -1;
    80005778:	557d                	li	a0,-1
    8000577a:	bfdd                	j	80005770 <sys_unlink+0x174>
    iunlockput(ip);
    8000577c:	854a                	mv	a0,s2
    8000577e:	9aefe0ef          	jal	8000392c <iunlockput>
    goto bad;
    80005782:	694e                	ld	s2,208(sp)
    80005784:	69ae                	ld	s3,200(sp)
    80005786:	bff1                	j	80005762 <sys_unlink+0x166>

0000000080005788 <sys_open>:

uint64
sys_open(void)
{
    80005788:	7131                	addi	sp,sp,-192
    8000578a:	fd06                	sd	ra,184(sp)
    8000578c:	f922                	sd	s0,176(sp)
    8000578e:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005790:	f4c40593          	addi	a1,s0,-180
    80005794:	4505                	li	a0,1
    80005796:	b98fd0ef          	jal	80002b2e <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    8000579a:	08000613          	li	a2,128
    8000579e:	f5040593          	addi	a1,s0,-176
    800057a2:	4501                	li	a0,0
    800057a4:	bc2fd0ef          	jal	80002b66 <argstr>
    800057a8:	87aa                	mv	a5,a0
    return -1;
    800057aa:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800057ac:	0a07c563          	bltz	a5,80005856 <sys_open+0xce>
    800057b0:	f526                	sd	s1,168(sp)
    800057b2:	f14a                	sd	s2,160(sp)

  begin_op();
    800057b4:	99dfe0ef          	jal	80004150 <begin_op>

  if (omode & O_CREATE) {
    800057b8:	f4c42903          	lw	s2,-180(s0)
    800057bc:	20097913          	andi	s2,s2,512
    800057c0:	0a090563          	beqz	s2,8000586a <sys_open+0xe2>
    ip = create(path, T_FILE, 0, 0);
    800057c4:	4681                	li	a3,0
    800057c6:	4601                	li	a2,0
    800057c8:	4589                	li	a1,2
    800057ca:	f5040513          	addi	a0,s0,-176
    800057ce:	9e5ff0ef          	jal	800051b2 <create>
    800057d2:	84aa                	mv	s1,a0
    if (ip == 0) {
    800057d4:	c549                	beqz	a0,8000585e <sys_open+0xd6>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    800057d6:	04449703          	lh	a4,68(s1)
    800057da:	478d                	li	a5,3
    800057dc:	00f71763          	bne	a4,a5,800057ea <sys_open+0x62>
    800057e0:	0464d703          	lhu	a4,70(s1)
    800057e4:	47a5                	li	a5,9
    800057e6:	10e7e763          	bltu	a5,a4,800058f4 <sys_open+0x16c>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    800057ea:	d7dfe0ef          	jal	80004566 <filealloc>
    800057ee:	892a                	mv	s2,a0
    800057f0:	10050f63          	beqz	a0,8000590e <sys_open+0x186>
    800057f4:	ed4e                	sd	s3,152(sp)
    800057f6:	97dff0ef          	jal	80005172 <fdalloc>
    800057fa:	89aa                	mv	s3,a0
    800057fc:	10054563          	bltz	a0,80005906 <sys_open+0x17e>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80005800:	04449703          	lh	a4,68(s1)
    80005804:	478d                	li	a5,3
    80005806:	10f70d63          	beq	a4,a5,80005920 <sys_open+0x198>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000580a:	4789                	li	a5,2
    8000580c:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005810:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005814:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005818:	f4c42783          	lw	a5,-180(s0)
    8000581c:	0017f713          	andi	a4,a5,1
    80005820:	00174713          	xori	a4,a4,1
    80005824:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005828:	0037f713          	andi	a4,a5,3
    8000582c:	00e03733          	snez	a4,a4
    80005830:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    80005834:	4007f793          	andi	a5,a5,1024
    80005838:	c791                	beqz	a5,80005844 <sys_open+0xbc>
    8000583a:	04449703          	lh	a4,68(s1)
    8000583e:	4789                	li	a5,2
    80005840:	0ef70763          	beq	a4,a5,8000592e <sys_open+0x1a6>
    itrunc(ip);
  }

  iunlock(ip);
    80005844:	8526                	mv	a0,s1
    80005846:	ed9fd0ef          	jal	8000371e <iunlock>
  end_op();
    8000584a:	993fe0ef          	jal	800041dc <end_op>

  return fd;
    8000584e:	854e                	mv	a0,s3
    80005850:	74aa                	ld	s1,168(sp)
    80005852:	790a                	ld	s2,160(sp)
    80005854:	69ea                	ld	s3,152(sp)
}
    80005856:	70ea                	ld	ra,184(sp)
    80005858:	744a                	ld	s0,176(sp)
    8000585a:	6129                	addi	sp,sp,192
    8000585c:	8082                	ret
      end_op();
    8000585e:	97ffe0ef          	jal	800041dc <end_op>
      return -1;
    80005862:	557d                	li	a0,-1
    80005864:	74aa                	ld	s1,168(sp)
    80005866:	790a                	ld	s2,160(sp)
    80005868:	b7fd                	j	80005856 <sys_open+0xce>
    if ((ip = namei(path)) == 0) {
    8000586a:	f5040513          	addi	a0,s0,-176
    8000586e:	f04fe0ef          	jal	80003f72 <namei>
    80005872:	84aa                	mv	s1,a0
    80005874:	c539                	beqz	a0,800058c2 <sys_open+0x13a>
    ilock(ip);
    80005876:	debfd0ef          	jal	80003660 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    8000587a:	04449703          	lh	a4,68(s1)
    8000587e:	4785                	li	a5,1
    80005880:	04f70763          	beq	a4,a5,800058ce <sys_open+0x146>
    if ((omode & 3) == O_RDONLY)
    80005884:	f4c42783          	lw	a5,-180(s0)
    80005888:	0037f713          	andi	a4,a5,3
    8000588c:	cf31                	beqz	a4,800058e8 <sys_open+0x160>
    else if ((omode & 3) == O_WRONLY)
    8000588e:	4685                	li	a3,1
    80005890:	04d70e63          	beq	a4,a3,800058ec <sys_open+0x164>
    else if ((omode & 3) == O_RDWR)
    80005894:	4689                	li	a3,2
    80005896:	04d70d63          	beq	a4,a3,800058f0 <sys_open+0x168>
    if (omode & O_TRUNC)
    8000589a:	4007f793          	andi	a5,a5,1024
    8000589e:	c399                	beqz	a5,800058a4 <sys_open+0x11c>
      mask |= PERM_WRITE;
    800058a0:	00296913          	ori	s2,s2,2
    if (check_perm(ip, mask) < 0) {
    800058a4:	85ca                	mv	a1,s2
    800058a6:	8526                	mv	a0,s1
    800058a8:	eb7fd0ef          	jal	8000375e <check_perm>
    800058ac:	f20555e3          	bgez	a0,800057d6 <sys_open+0x4e>
      iunlockput(ip);
    800058b0:	8526                	mv	a0,s1
    800058b2:	87afe0ef          	jal	8000392c <iunlockput>
      end_op();
    800058b6:	927fe0ef          	jal	800041dc <end_op>
      return -1;
    800058ba:	557d                	li	a0,-1
    800058bc:	74aa                	ld	s1,168(sp)
    800058be:	790a                	ld	s2,160(sp)
    800058c0:	bf59                	j	80005856 <sys_open+0xce>
      end_op();
    800058c2:	91bfe0ef          	jal	800041dc <end_op>
      return -1;
    800058c6:	557d                	li	a0,-1
    800058c8:	74aa                	ld	s1,168(sp)
    800058ca:	790a                	ld	s2,160(sp)
    800058cc:	b769                	j	80005856 <sys_open+0xce>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800058ce:	f4c42783          	lw	a5,-180(s0)
      mask |= PERM_READ;
    800058d2:	4911                	li	s2,4
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800058d4:	dbe1                	beqz	a5,800058a4 <sys_open+0x11c>
      iunlockput(ip);
    800058d6:	8526                	mv	a0,s1
    800058d8:	854fe0ef          	jal	8000392c <iunlockput>
      end_op();
    800058dc:	901fe0ef          	jal	800041dc <end_op>
      return -1;
    800058e0:	557d                	li	a0,-1
    800058e2:	74aa                	ld	s1,168(sp)
    800058e4:	790a                	ld	s2,160(sp)
    800058e6:	bf85                	j	80005856 <sys_open+0xce>
      mask |= PERM_READ;
    800058e8:	4911                	li	s2,4
    800058ea:	bf45                	j	8000589a <sys_open+0x112>
      mask |= PERM_WRITE;
    800058ec:	4909                	li	s2,2
    800058ee:	b775                	j	8000589a <sys_open+0x112>
      mask |= (PERM_READ | PERM_WRITE);
    800058f0:	4919                	li	s2,6
    800058f2:	b765                	j	8000589a <sys_open+0x112>
    iunlockput(ip);
    800058f4:	8526                	mv	a0,s1
    800058f6:	836fe0ef          	jal	8000392c <iunlockput>
    end_op();
    800058fa:	8e3fe0ef          	jal	800041dc <end_op>
    return -1;
    800058fe:	557d                	li	a0,-1
    80005900:	74aa                	ld	s1,168(sp)
    80005902:	790a                	ld	s2,160(sp)
    80005904:	bf89                	j	80005856 <sys_open+0xce>
      fileclose(f);
    80005906:	854a                	mv	a0,s2
    80005908:	d03fe0ef          	jal	8000460a <fileclose>
    8000590c:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000590e:	8526                	mv	a0,s1
    80005910:	81cfe0ef          	jal	8000392c <iunlockput>
    end_op();
    80005914:	8c9fe0ef          	jal	800041dc <end_op>
    return -1;
    80005918:	557d                	li	a0,-1
    8000591a:	74aa                	ld	s1,168(sp)
    8000591c:	790a                	ld	s2,160(sp)
    8000591e:	bf25                	j	80005856 <sys_open+0xce>
    f->type = FD_DEVICE;
    80005920:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005924:	04649783          	lh	a5,70(s1)
    80005928:	02f91223          	sh	a5,36(s2)
    8000592c:	b5e5                	j	80005814 <sys_open+0x8c>
    itrunc(ip);
    8000592e:	8526                	mv	a0,s1
    80005930:	e97fd0ef          	jal	800037c6 <itrunc>
    80005934:	bf01                	j	80005844 <sys_open+0xbc>

0000000080005936 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005936:	7175                	addi	sp,sp,-144
    80005938:	e506                	sd	ra,136(sp)
    8000593a:	e122                	sd	s0,128(sp)
    8000593c:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000593e:	813fe0ef          	jal	80004150 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    80005942:	08000613          	li	a2,128
    80005946:	f7040593          	addi	a1,s0,-144
    8000594a:	4501                	li	a0,0
    8000594c:	a1afd0ef          	jal	80002b66 <argstr>
    80005950:	02054363          	bltz	a0,80005976 <sys_mkdir+0x40>
    80005954:	4681                	li	a3,0
    80005956:	4601                	li	a2,0
    80005958:	4585                	li	a1,1
    8000595a:	f7040513          	addi	a0,s0,-144
    8000595e:	855ff0ef          	jal	800051b2 <create>
    80005962:	c911                	beqz	a0,80005976 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005964:	fc9fd0ef          	jal	8000392c <iunlockput>
  end_op();
    80005968:	875fe0ef          	jal	800041dc <end_op>
  return 0;
    8000596c:	4501                	li	a0,0
}
    8000596e:	60aa                	ld	ra,136(sp)
    80005970:	640a                	ld	s0,128(sp)
    80005972:	6149                	addi	sp,sp,144
    80005974:	8082                	ret
    end_op();
    80005976:	867fe0ef          	jal	800041dc <end_op>
    return -1;
    8000597a:	557d                	li	a0,-1
    8000597c:	bfcd                	j	8000596e <sys_mkdir+0x38>

000000008000597e <sys_mknod>:

uint64
sys_mknod(void)
{
    8000597e:	7135                	addi	sp,sp,-160
    80005980:	ed06                	sd	ra,152(sp)
    80005982:	e922                	sd	s0,144(sp)
    80005984:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005986:	fcafe0ef          	jal	80004150 <begin_op>
  argint(1, &major);
    8000598a:	f6c40593          	addi	a1,s0,-148
    8000598e:	4505                	li	a0,1
    80005990:	99efd0ef          	jal	80002b2e <argint>
  argint(2, &minor);
    80005994:	f6840593          	addi	a1,s0,-152
    80005998:	4509                	li	a0,2
    8000599a:	994fd0ef          	jal	80002b2e <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    8000599e:	08000613          	li	a2,128
    800059a2:	f7040593          	addi	a1,s0,-144
    800059a6:	4501                	li	a0,0
    800059a8:	9befd0ef          	jal	80002b66 <argstr>
    800059ac:	02054563          	bltz	a0,800059d6 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    800059b0:	f6841683          	lh	a3,-152(s0)
    800059b4:	f6c41603          	lh	a2,-148(s0)
    800059b8:	458d                	li	a1,3
    800059ba:	f7040513          	addi	a0,s0,-144
    800059be:	ff4ff0ef          	jal	800051b2 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800059c2:	c911                	beqz	a0,800059d6 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800059c4:	f69fd0ef          	jal	8000392c <iunlockput>
  end_op();
    800059c8:	815fe0ef          	jal	800041dc <end_op>
  return 0;
    800059cc:	4501                	li	a0,0
}
    800059ce:	60ea                	ld	ra,152(sp)
    800059d0:	644a                	ld	s0,144(sp)
    800059d2:	610d                	addi	sp,sp,160
    800059d4:	8082                	ret
    end_op();
    800059d6:	807fe0ef          	jal	800041dc <end_op>
    return -1;
    800059da:	557d                	li	a0,-1
    800059dc:	bfcd                	j	800059ce <sys_mknod+0x50>

00000000800059de <sys_chdir>:

uint64
sys_chdir(void)
{
    800059de:	7135                	addi	sp,sp,-160
    800059e0:	ed06                	sd	ra,152(sp)
    800059e2:	e922                	sd	s0,144(sp)
    800059e4:	e14a                	sd	s2,128(sp)
    800059e6:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800059e8:	f83fb0ef          	jal	8000196a <myproc>
    800059ec:	892a                	mv	s2,a0

  begin_op();
    800059ee:	f62fe0ef          	jal	80004150 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    800059f2:	08000613          	li	a2,128
    800059f6:	f6040593          	addi	a1,s0,-160
    800059fa:	4501                	li	a0,0
    800059fc:	96afd0ef          	jal	80002b66 <argstr>
    80005a00:	04054363          	bltz	a0,80005a46 <sys_chdir+0x68>
    80005a04:	e526                	sd	s1,136(sp)
    80005a06:	f6040513          	addi	a0,s0,-160
    80005a0a:	d68fe0ef          	jal	80003f72 <namei>
    80005a0e:	84aa                	mv	s1,a0
    80005a10:	c915                	beqz	a0,80005a44 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005a12:	c4ffd0ef          	jal	80003660 <ilock>
  if (ip->type != T_DIR) {
    80005a16:	04449703          	lh	a4,68(s1)
    80005a1a:	4785                	li	a5,1
    80005a1c:	02f71963          	bne	a4,a5,80005a4e <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005a20:	8526                	mv	a0,s1
    80005a22:	cfdfd0ef          	jal	8000371e <iunlock>
  iput(p->cwd);
    80005a26:	15093503          	ld	a0,336(s2)
    80005a2a:	e31fd0ef          	jal	8000385a <iput>
  end_op();
    80005a2e:	faefe0ef          	jal	800041dc <end_op>
  p->cwd = ip;
    80005a32:	14993823          	sd	s1,336(s2)
  return 0;
    80005a36:	4501                	li	a0,0
    80005a38:	64aa                	ld	s1,136(sp)
}
    80005a3a:	60ea                	ld	ra,152(sp)
    80005a3c:	644a                	ld	s0,144(sp)
    80005a3e:	690a                	ld	s2,128(sp)
    80005a40:	610d                	addi	sp,sp,160
    80005a42:	8082                	ret
    80005a44:	64aa                	ld	s1,136(sp)
    end_op();
    80005a46:	f96fe0ef          	jal	800041dc <end_op>
    return -1;
    80005a4a:	557d                	li	a0,-1
    80005a4c:	b7fd                	j	80005a3a <sys_chdir+0x5c>
    iunlockput(ip);
    80005a4e:	8526                	mv	a0,s1
    80005a50:	eddfd0ef          	jal	8000392c <iunlockput>
    end_op();
    80005a54:	f88fe0ef          	jal	800041dc <end_op>
    return -1;
    80005a58:	557d                	li	a0,-1
    80005a5a:	64aa                	ld	s1,136(sp)
    80005a5c:	bff9                	j	80005a3a <sys_chdir+0x5c>

0000000080005a5e <sys_exec>:

uint64
sys_exec(void)
{
    80005a5e:	7105                	addi	sp,sp,-480
    80005a60:	ef86                	sd	ra,472(sp)
    80005a62:	eba2                	sd	s0,464(sp)
    80005a64:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005a66:	e2840593          	addi	a1,s0,-472
    80005a6a:	4505                	li	a0,1
    80005a6c:	8defd0ef          	jal	80002b4a <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    80005a70:	08000613          	li	a2,128
    80005a74:	f3040593          	addi	a1,s0,-208
    80005a78:	4501                	li	a0,0
    80005a7a:	8ecfd0ef          	jal	80002b66 <argstr>
    80005a7e:	87aa                	mv	a5,a0
    return -1;
    80005a80:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005a82:	0e07c063          	bltz	a5,80005b62 <sys_exec+0x104>
    80005a86:	e7a6                	sd	s1,456(sp)
    80005a88:	e3ca                	sd	s2,448(sp)
    80005a8a:	ff4e                	sd	s3,440(sp)
    80005a8c:	fb52                	sd	s4,432(sp)
    80005a8e:	f756                	sd	s5,424(sp)
    80005a90:	f35a                	sd	s6,416(sp)
    80005a92:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005a94:	e3040a13          	addi	s4,s0,-464
    80005a98:	10000613          	li	a2,256
    80005a9c:	4581                	li	a1,0
    80005a9e:	8552                	mv	a0,s4
    80005aa0:	a6afb0ef          	jal	80000d0a <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    80005aa4:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005aa6:	89d2                	mv	s3,s4
    80005aa8:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005aaa:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005aae:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    80005ab0:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005ab4:	00391513          	slli	a0,s2,0x3
    80005ab8:	85d6                	mv	a1,s5
    80005aba:	e2843783          	ld	a5,-472(s0)
    80005abe:	953e                	add	a0,a0,a5
    80005ac0:	fe3fc0ef          	jal	80002aa2 <fetchaddr>
    80005ac4:	02054663          	bltz	a0,80005af0 <sys_exec+0x92>
    if (uarg == 0) {
    80005ac8:	e2043783          	ld	a5,-480(s0)
    80005acc:	c7a1                	beqz	a5,80005b14 <sys_exec+0xb6>
    argv[i] = kalloc();
    80005ace:	8a2fb0ef          	jal	80000b70 <kalloc>
    80005ad2:	85aa                	mv	a1,a0
    80005ad4:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    80005ad8:	cd01                	beqz	a0,80005af0 <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005ada:	865a                	mv	a2,s6
    80005adc:	e2043503          	ld	a0,-480(s0)
    80005ae0:	80cfd0ef          	jal	80002aec <fetchstr>
    80005ae4:	00054663          	bltz	a0,80005af0 <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    80005ae8:	0905                	addi	s2,s2,1
    80005aea:	09a1                	addi	s3,s3,8
    80005aec:	fd7914e3          	bne	s2,s7,80005ab4 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005af0:	100a0a13          	addi	s4,s4,256
    80005af4:	6088                	ld	a0,0(s1)
    80005af6:	cd31                	beqz	a0,80005b52 <sys_exec+0xf4>
    kfree(argv[i]);
    80005af8:	f91fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005afc:	04a1                	addi	s1,s1,8
    80005afe:	ff449be3          	bne	s1,s4,80005af4 <sys_exec+0x96>
  return -1;
    80005b02:	557d                	li	a0,-1
    80005b04:	64be                	ld	s1,456(sp)
    80005b06:	691e                	ld	s2,448(sp)
    80005b08:	79fa                	ld	s3,440(sp)
    80005b0a:	7a5a                	ld	s4,432(sp)
    80005b0c:	7aba                	ld	s5,424(sp)
    80005b0e:	7b1a                	ld	s6,416(sp)
    80005b10:	6bfa                	ld	s7,408(sp)
    80005b12:	a881                	j	80005b62 <sys_exec+0x104>
      argv[i] = 0;
    80005b14:	0009079b          	sext.w	a5,s2
    80005b18:	e3040593          	addi	a1,s0,-464
    80005b1c:	078e                	slli	a5,a5,0x3
    80005b1e:	97ae                	add	a5,a5,a1
    80005b20:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005b24:	f3040513          	addi	a0,s0,-208
    80005b28:	a92ff0ef          	jal	80004dba <kexec>
    80005b2c:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b2e:	100a0a13          	addi	s4,s4,256
    80005b32:	6088                	ld	a0,0(s1)
    80005b34:	c511                	beqz	a0,80005b40 <sys_exec+0xe2>
    kfree(argv[i]);
    80005b36:	f53fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b3a:	04a1                	addi	s1,s1,8
    80005b3c:	ff449be3          	bne	s1,s4,80005b32 <sys_exec+0xd4>
  return ret;
    80005b40:	854a                	mv	a0,s2
    80005b42:	64be                	ld	s1,456(sp)
    80005b44:	691e                	ld	s2,448(sp)
    80005b46:	79fa                	ld	s3,440(sp)
    80005b48:	7a5a                	ld	s4,432(sp)
    80005b4a:	7aba                	ld	s5,424(sp)
    80005b4c:	7b1a                	ld	s6,416(sp)
    80005b4e:	6bfa                	ld	s7,408(sp)
    80005b50:	a809                	j	80005b62 <sys_exec+0x104>
  return -1;
    80005b52:	557d                	li	a0,-1
    80005b54:	64be                	ld	s1,456(sp)
    80005b56:	691e                	ld	s2,448(sp)
    80005b58:	79fa                	ld	s3,440(sp)
    80005b5a:	7a5a                	ld	s4,432(sp)
    80005b5c:	7aba                	ld	s5,424(sp)
    80005b5e:	7b1a                	ld	s6,416(sp)
    80005b60:	6bfa                	ld	s7,408(sp)
}
    80005b62:	60fe                	ld	ra,472(sp)
    80005b64:	645e                	ld	s0,464(sp)
    80005b66:	613d                	addi	sp,sp,480
    80005b68:	8082                	ret

0000000080005b6a <sys_pipe>:

uint64
sys_pipe(void)
{
    80005b6a:	7139                	addi	sp,sp,-64
    80005b6c:	fc06                	sd	ra,56(sp)
    80005b6e:	f822                	sd	s0,48(sp)
    80005b70:	f426                	sd	s1,40(sp)
    80005b72:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005b74:	df7fb0ef          	jal	8000196a <myproc>
    80005b78:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005b7a:	fd840593          	addi	a1,s0,-40
    80005b7e:	4501                	li	a0,0
    80005b80:	fcbfc0ef          	jal	80002b4a <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005b84:	fc840593          	addi	a1,s0,-56
    80005b88:	fd040513          	addi	a0,s0,-48
    80005b8c:	eaffe0ef          	jal	80004a3a <pipealloc>
    return -1;
    80005b90:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005b92:	0a054963          	bltz	a0,80005c44 <sys_pipe+0xda>
  fd0 = -1;
    80005b96:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005b9a:	fd043503          	ld	a0,-48(s0)
    80005b9e:	dd4ff0ef          	jal	80005172 <fdalloc>
    80005ba2:	fca42223          	sw	a0,-60(s0)
    80005ba6:	08054663          	bltz	a0,80005c32 <sys_pipe+0xc8>
    80005baa:	fc843503          	ld	a0,-56(s0)
    80005bae:	dc4ff0ef          	jal	80005172 <fdalloc>
    80005bb2:	fca42023          	sw	a0,-64(s0)
    80005bb6:	06054463          	bltz	a0,80005c1e <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005bba:	4711                	li	a4,4
    80005bbc:	fc440693          	addi	a3,s0,-60
    80005bc0:	fd843603          	ld	a2,-40(s0)
    80005bc4:	64ac                	ld	a1,72(s1)
    80005bc6:	68a8                	ld	a0,80(s1)
    80005bc8:	9e5fb0ef          	jal	800015ac <copyout>
    80005bcc:	00054f63          	bltz	a0,80005bea <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80005bd0:	4711                	li	a4,4
    80005bd2:	fc040693          	addi	a3,s0,-64
    80005bd6:	fd843603          	ld	a2,-40(s0)
    80005bda:	963a                	add	a2,a2,a4
    80005bdc:	64ac                	ld	a1,72(s1)
    80005bde:	68a8                	ld	a0,80(s1)
    80005be0:	9cdfb0ef          	jal	800015ac <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005be4:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005be6:	04055f63          	bgez	a0,80005c44 <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    80005bea:	fc442783          	lw	a5,-60(s0)
    80005bee:	078e                	slli	a5,a5,0x3
    80005bf0:	0d078793          	addi	a5,a5,208
    80005bf4:	97a6                	add	a5,a5,s1
    80005bf6:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005bfa:	fc042783          	lw	a5,-64(s0)
    80005bfe:	078e                	slli	a5,a5,0x3
    80005c00:	0d078793          	addi	a5,a5,208
    80005c04:	94be                	add	s1,s1,a5
    80005c06:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005c0a:	fd043503          	ld	a0,-48(s0)
    80005c0e:	9fdfe0ef          	jal	8000460a <fileclose>
    fileclose(wf);
    80005c12:	fc843503          	ld	a0,-56(s0)
    80005c16:	9f5fe0ef          	jal	8000460a <fileclose>
    return -1;
    80005c1a:	57fd                	li	a5,-1
    80005c1c:	a025                	j	80005c44 <sys_pipe+0xda>
    if (fd0 >= 0)
    80005c1e:	fc442783          	lw	a5,-60(s0)
    80005c22:	0007c863          	bltz	a5,80005c32 <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80005c26:	078e                	slli	a5,a5,0x3
    80005c28:	0d078793          	addi	a5,a5,208
    80005c2c:	97a6                	add	a5,a5,s1
    80005c2e:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005c32:	fd043503          	ld	a0,-48(s0)
    80005c36:	9d5fe0ef          	jal	8000460a <fileclose>
    fileclose(wf);
    80005c3a:	fc843503          	ld	a0,-56(s0)
    80005c3e:	9cdfe0ef          	jal	8000460a <fileclose>
    return -1;
    80005c42:	57fd                	li	a5,-1
}
    80005c44:	853e                	mv	a0,a5
    80005c46:	70e2                	ld	ra,56(sp)
    80005c48:	7442                	ld	s0,48(sp)
    80005c4a:	74a2                	ld	s1,40(sp)
    80005c4c:	6121                	addi	sp,sp,64
    80005c4e:	8082                	ret

0000000080005c50 <sys_fdinfo>:

/* MODULE 3: File Descriptor Info */
uint64
sys_fdinfo(void)
{
    80005c50:	7179                	addi	sp,sp,-48
    80005c52:	f406                	sd	ra,40(sp)
    80005c54:	f022                	sd	s0,32(sp)
    80005c56:	1800                	addi	s0,sp,48
  int fd;
  struct file *f;
  uint64 info_addr;

  argaddr(1, &info_addr);
    80005c58:	fd840593          	addi	a1,s0,-40
    80005c5c:	4505                	li	a0,1
    80005c5e:	eedfc0ef          	jal	80002b4a <argaddr>
  if (info_addr == 0 || info_addr >= MAXVA)
    80005c62:	fd843703          	ld	a4,-40(s0)
    80005c66:	177d                	addi	a4,a4,-1
    80005c68:	f80007b7          	lui	a5,0xf8000
    80005c6c:	83e9                	srli	a5,a5,0x1a
    return -1;
    80005c6e:	557d                	li	a0,-1
  if (info_addr == 0 || info_addr >= MAXVA)
    80005c70:	02e7e363          	bltu	a5,a4,80005c96 <sys_fdinfo+0x46>

  if (argfd(0, &fd, &f) < 0)
    80005c74:	fe040613          	addi	a2,s0,-32
    80005c78:	fec40593          	addi	a1,s0,-20
    80005c7c:	4501                	li	a0,0
    80005c7e:	c9aff0ef          	jal	80005118 <argfd>
    80005c82:	87aa                	mv	a5,a0
    return -1;
    80005c84:	557d                	li	a0,-1
  if (argfd(0, &fd, &f) < 0)
    80005c86:	0007c863          	bltz	a5,80005c96 <sys_fdinfo+0x46>

  return fileinfo(f, info_addr);
    80005c8a:	fd843583          	ld	a1,-40(s0)
    80005c8e:	fe043503          	ld	a0,-32(s0)
    80005c92:	aabfe0ef          	jal	8000473c <fileinfo>
}
    80005c96:	70a2                	ld	ra,40(sp)
    80005c98:	7402                	ld	s0,32(sp)
    80005c9a:	6145                	addi	sp,sp,48
    80005c9c:	8082                	ret

0000000080005c9e <sys_chmod>:

/* MODULE 5: User IDs and File Permissions - chmod */
uint64
sys_chmod(void)
{
    80005c9e:	7171                	addi	sp,sp,-176
    80005ca0:	f506                	sd	ra,168(sp)
    80005ca2:	f122                	sd	s0,160(sp)
    80005ca4:	e94a                	sd	s2,144(sp)
    80005ca6:	1900                	addi	s0,sp,176
  char path[MAXPATH];
  int mode;
  struct inode *ip;
  struct proc *p = myproc();
    80005ca8:	cc3fb0ef          	jal	8000196a <myproc>
    80005cac:	892a                	mv	s2,a0

  if (argstr(0, path, MAXPATH) < 0)
    80005cae:	08000613          	li	a2,128
    80005cb2:	f6040593          	addi	a1,s0,-160
    80005cb6:	4501                	li	a0,0
    80005cb8:	eaffc0ef          	jal	80002b66 <argstr>
    return -1;
    80005cbc:	57fd                	li	a5,-1
  if (argstr(0, path, MAXPATH) < 0)
    80005cbe:	04054963          	bltz	a0,80005d10 <sys_chmod+0x72>
    80005cc2:	ed26                	sd	s1,152(sp)
  argint(1, &mode);
    80005cc4:	f5c40593          	addi	a1,s0,-164
    80005cc8:	4505                	li	a0,1
    80005cca:	e65fc0ef          	jal	80002b2e <argint>

  begin_op();
    80005cce:	c82fe0ef          	jal	80004150 <begin_op>
  if ((ip = namei(path)) == 0) {
    80005cd2:	f6040513          	addi	a0,s0,-160
    80005cd6:	a9cfe0ef          	jal	80003f72 <namei>
    80005cda:	84aa                	mv	s1,a0
    80005cdc:	c121                	beqz	a0,80005d1c <sys_chmod+0x7e>
    end_op();
    return -1;
  }

  ilock(ip);
    80005cde:	983fd0ef          	jal	80003660 <ilock>

  // Only the owner of the file or root (UID 0) may change its permissions
  if (p->uid != 0 && p->uid != ip->uid) {
    80005ce2:	1a892783          	lw	a5,424(s2)
    80005ce6:	c789                	beqz	a5,80005cf0 <sys_chmod+0x52>
    80005ce8:	05049703          	lh	a4,80(s1)
    80005cec:	02f71d63          	bne	a4,a5,80005d26 <sys_chmod+0x88>
    iunlockput(ip);
    end_op();
    return -1;
  }

  ip->mode = (mode & 0777);
    80005cf0:	f5c42783          	lw	a5,-164(s0)
    80005cf4:	1ff7f793          	andi	a5,a5,511
    80005cf8:	04f49923          	sh	a5,82(s1)
  iupdate(ip);
    80005cfc:	8526                	mv	a0,s1
    80005cfe:	89ffd0ef          	jal	8000359c <iupdate>

  iunlockput(ip);
    80005d02:	8526                	mv	a0,s1
    80005d04:	c29fd0ef          	jal	8000392c <iunlockput>
  end_op();
    80005d08:	cd4fe0ef          	jal	800041dc <end_op>
  return 0;
    80005d0c:	4781                	li	a5,0
    80005d0e:	64ea                	ld	s1,152(sp)
}
    80005d10:	853e                	mv	a0,a5
    80005d12:	70aa                	ld	ra,168(sp)
    80005d14:	740a                	ld	s0,160(sp)
    80005d16:	694a                	ld	s2,144(sp)
    80005d18:	614d                	addi	sp,sp,176
    80005d1a:	8082                	ret
    end_op();
    80005d1c:	cc0fe0ef          	jal	800041dc <end_op>
    return -1;
    80005d20:	57fd                	li	a5,-1
    80005d22:	64ea                	ld	s1,152(sp)
    80005d24:	b7f5                	j	80005d10 <sys_chmod+0x72>
    iunlockput(ip);
    80005d26:	8526                	mv	a0,s1
    80005d28:	c05fd0ef          	jal	8000392c <iunlockput>
    end_op();
    80005d2c:	cb0fe0ef          	jal	800041dc <end_op>
    return -1;
    80005d30:	57fd                	li	a5,-1
    80005d32:	64ea                	ld	s1,152(sp)
    80005d34:	bff1                	j	80005d10 <sys_chmod+0x72>
	...

0000000080005d40 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005d40:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005d42:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005d44:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005d46:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005d48:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80005d4a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80005d4c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005d4e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005d50:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005d52:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005d54:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005d56:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005d58:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80005d5a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80005d5c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005d5e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005d60:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005d62:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005d64:	c4dfc0ef          	jal	800029b0 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005d68:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80005d6a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80005d6c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005d6e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005d70:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005d72:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005d74:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005d76:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005d78:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80005d7a:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80005d7c:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005d7e:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005d80:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005d82:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005d84:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005d86:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005d88:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80005d8a:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80005d8c:	10200073          	sret
    80005d90:	0001                	nop
    80005d92:	00000013          	nop
    80005d96:	00000013          	nop
    80005d9a:	00000013          	nop

0000000080005d9e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005d9e:	1141                	addi	sp,sp,-16
    80005da0:	e406                	sd	ra,8(sp)
    80005da2:	e022                	sd	s0,0(sp)
    80005da4:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005da6:	0c000737          	lui	a4,0xc000
    80005daa:	4785                	li	a5,1
    80005dac:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80005dae:	c35c                	sw	a5,4(a4)
}
    80005db0:	60a2                	ld	ra,8(sp)
    80005db2:	6402                	ld	s0,0(sp)
    80005db4:	0141                	addi	sp,sp,16
    80005db6:	8082                	ret

0000000080005db8 <plicinithart>:

void
plicinithart(void)
{
    80005db8:	1141                	addi	sp,sp,-16
    80005dba:	e406                	sd	ra,8(sp)
    80005dbc:	e022                	sd	s0,0(sp)
    80005dbe:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005dc0:	b77fb0ef          	jal	80001936 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80005dc4:	0085179b          	slliw	a5,a0,0x8
    80005dc8:	0c002737          	lui	a4,0xc002
    80005dcc:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005dd0:	97ba                	add	a5,a5,a4
    80005dd2:	40200713          	li	a4,1026
    80005dd6:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005dd8:	00d5151b          	slliw	a0,a0,0xd
    80005ddc:	0c2017b7          	lui	a5,0xc201
    80005de0:	953e                	add	a0,a0,a5
    80005de2:	00052023          	sw	zero,0(a0)
}
    80005de6:	60a2                	ld	ra,8(sp)
    80005de8:	6402                	ld	s0,0(sp)
    80005dea:	0141                	addi	sp,sp,16
    80005dec:	8082                	ret

0000000080005dee <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005dee:	1141                	addi	sp,sp,-16
    80005df0:	e406                	sd	ra,8(sp)
    80005df2:	e022                	sd	s0,0(sp)
    80005df4:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005df6:	b41fb0ef          	jal	80001936 <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    80005dfa:	00d5151b          	slliw	a0,a0,0xd
    80005dfe:	0c2017b7          	lui	a5,0xc201
    80005e02:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005e04:	953e                	add	a0,a0,a5
    80005e06:	4108                	lw	a0,0(a0)
  return irq;
}
    80005e08:	60a2                	ld	ra,8(sp)
    80005e0a:	6402                	ld	s0,0(sp)
    80005e0c:	0141                	addi	sp,sp,16
    80005e0e:	8082                	ret

0000000080005e10 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005e10:	1101                	addi	sp,sp,-32
    80005e12:	ec06                	sd	ra,24(sp)
    80005e14:	e822                	sd	s0,16(sp)
    80005e16:	e426                	sd	s1,8(sp)
    80005e18:	1000                	addi	s0,sp,32
    80005e1a:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005e1c:	b1bfb0ef          	jal	80001936 <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005e20:	00d5179b          	slliw	a5,a0,0xd
    80005e24:	0c201737          	lui	a4,0xc201
    80005e28:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    80005e2a:	97ba                	add	a5,a5,a4
    80005e2c:	c384                	sw	s1,0(a5)
}
    80005e2e:	60e2                	ld	ra,24(sp)
    80005e30:	6442                	ld	s0,16(sp)
    80005e32:	64a2                	ld	s1,8(sp)
    80005e34:	6105                	addi	sp,sp,32
    80005e36:	8082                	ret

0000000080005e38 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005e38:	1141                	addi	sp,sp,-16
    80005e3a:	e406                	sd	ra,8(sp)
    80005e3c:	e022                	sd	s0,0(sp)
    80005e3e:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005e40:	479d                	li	a5,7
    80005e42:	04a7ca63          	blt	a5,a0,80005e96 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005e46:	00020797          	auipc	a5,0x20
    80005e4a:	ee278793          	addi	a5,a5,-286 # 80025d28 <disk>
    80005e4e:	97aa                	add	a5,a5,a0
    80005e50:	0187c783          	lbu	a5,24(a5)
    80005e54:	e7b9                	bnez	a5,80005ea2 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005e56:	00451693          	slli	a3,a0,0x4
    80005e5a:	00020797          	auipc	a5,0x20
    80005e5e:	ece78793          	addi	a5,a5,-306 # 80025d28 <disk>
    80005e62:	6398                	ld	a4,0(a5)
    80005e64:	9736                	add	a4,a4,a3
    80005e66:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005e6a:	6398                	ld	a4,0(a5)
    80005e6c:	9736                	add	a4,a4,a3
    80005e6e:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005e72:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005e76:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005e7a:	97aa                	add	a5,a5,a0
    80005e7c:	4705                	li	a4,1
    80005e7e:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005e82:	00020517          	auipc	a0,0x20
    80005e86:	ebe50513          	addi	a0,a0,-322 # 80025d40 <disk+0x18>
    80005e8a:	9c2fc0ef          	jal	8000204c <wakeup>
}
    80005e8e:	60a2                	ld	ra,8(sp)
    80005e90:	6402                	ld	s0,0(sp)
    80005e92:	0141                	addi	sp,sp,16
    80005e94:	8082                	ret
    panic("free_desc 1");
    80005e96:	00002517          	auipc	a0,0x2
    80005e9a:	7a250513          	addi	a0,a0,1954 # 80008638 <etext+0x638>
    80005e9e:	9b9fa0ef          	jal	80000856 <panic>
    panic("free_desc 2");
    80005ea2:	00002517          	auipc	a0,0x2
    80005ea6:	7a650513          	addi	a0,a0,1958 # 80008648 <etext+0x648>
    80005eaa:	9adfa0ef          	jal	80000856 <panic>

0000000080005eae <virtio_disk_init>:
{
    80005eae:	1101                	addi	sp,sp,-32
    80005eb0:	ec06                	sd	ra,24(sp)
    80005eb2:	e822                	sd	s0,16(sp)
    80005eb4:	e426                	sd	s1,8(sp)
    80005eb6:	e04a                	sd	s2,0(sp)
    80005eb8:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005eba:	00002597          	auipc	a1,0x2
    80005ebe:	79e58593          	addi	a1,a1,1950 # 80008658 <etext+0x658>
    80005ec2:	00020517          	auipc	a0,0x20
    80005ec6:	f8e50513          	addi	a0,a0,-114 # 80025e50 <disk+0x128>
    80005eca:	d01fa0ef          	jal	80000bca <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005ece:	100017b7          	lui	a5,0x10001
    80005ed2:	4398                	lw	a4,0(a5)
    80005ed4:	2701                	sext.w	a4,a4
    80005ed6:	747277b7          	lui	a5,0x74727
    80005eda:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005ede:	14f71863          	bne	a4,a5,8000602e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005ee2:	100017b7          	lui	a5,0x10001
    80005ee6:	43dc                	lw	a5,4(a5)
    80005ee8:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005eea:	4709                	li	a4,2
    80005eec:	14e79163          	bne	a5,a4,8000602e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005ef0:	100017b7          	lui	a5,0x10001
    80005ef4:	479c                	lw	a5,8(a5)
    80005ef6:	2781                	sext.w	a5,a5
    80005ef8:	12e79b63          	bne	a5,a4,8000602e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005efc:	100017b7          	lui	a5,0x10001
    80005f00:	47d8                	lw	a4,12(a5)
    80005f02:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f04:	554d47b7          	lui	a5,0x554d4
    80005f08:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005f0c:	12f71163          	bne	a4,a5,8000602e <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f10:	100017b7          	lui	a5,0x10001
    80005f14:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f18:	4705                	li	a4,1
    80005f1a:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f1c:	470d                	li	a4,3
    80005f1e:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005f20:	10001737          	lui	a4,0x10001
    80005f24:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005f26:	c7ffe6b7          	lui	a3,0xc7ffe
    80005f2a:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fd7427>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005f2e:	8f75                	and	a4,a4,a3
    80005f30:	100016b7          	lui	a3,0x10001
    80005f34:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f36:	472d                	li	a4,11
    80005f38:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f3a:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005f3e:	439c                	lw	a5,0(a5)
    80005f40:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005f44:	8ba1                	andi	a5,a5,8
    80005f46:	0e078a63          	beqz	a5,8000603a <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005f4a:	100017b7          	lui	a5,0x10001
    80005f4e:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005f52:	43fc                	lw	a5,68(a5)
    80005f54:	2781                	sext.w	a5,a5
    80005f56:	0e079863          	bnez	a5,80006046 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005f5a:	100017b7          	lui	a5,0x10001
    80005f5e:	5bdc                	lw	a5,52(a5)
    80005f60:	2781                	sext.w	a5,a5
  if (max == 0)
    80005f62:	0e078863          	beqz	a5,80006052 <virtio_disk_init+0x1a4>
  if (max < NUM)
    80005f66:	471d                	li	a4,7
    80005f68:	0ef77b63          	bgeu	a4,a5,8000605e <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80005f6c:	c05fa0ef          	jal	80000b70 <kalloc>
    80005f70:	00020497          	auipc	s1,0x20
    80005f74:	db848493          	addi	s1,s1,-584 # 80025d28 <disk>
    80005f78:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005f7a:	bf7fa0ef          	jal	80000b70 <kalloc>
    80005f7e:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80005f80:	bf1fa0ef          	jal	80000b70 <kalloc>
    80005f84:	87aa                	mv	a5,a0
    80005f86:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80005f88:	6088                	ld	a0,0(s1)
    80005f8a:	0e050063          	beqz	a0,8000606a <virtio_disk_init+0x1bc>
    80005f8e:	00020717          	auipc	a4,0x20
    80005f92:	da273703          	ld	a4,-606(a4) # 80025d30 <disk+0x8>
    80005f96:	cb71                	beqz	a4,8000606a <virtio_disk_init+0x1bc>
    80005f98:	cbe9                	beqz	a5,8000606a <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80005f9a:	6605                	lui	a2,0x1
    80005f9c:	4581                	li	a1,0
    80005f9e:	d6dfa0ef          	jal	80000d0a <memset>
  memset(disk.avail, 0, PGSIZE);
    80005fa2:	00020497          	auipc	s1,0x20
    80005fa6:	d8648493          	addi	s1,s1,-634 # 80025d28 <disk>
    80005faa:	6605                	lui	a2,0x1
    80005fac:	4581                	li	a1,0
    80005fae:	6488                	ld	a0,8(s1)
    80005fb0:	d5bfa0ef          	jal	80000d0a <memset>
  memset(disk.used, 0, PGSIZE);
    80005fb4:	6605                	lui	a2,0x1
    80005fb6:	4581                	li	a1,0
    80005fb8:	6888                	ld	a0,16(s1)
    80005fba:	d51fa0ef          	jal	80000d0a <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005fbe:	100017b7          	lui	a5,0x10001
    80005fc2:	4721                	li	a4,8
    80005fc4:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005fc6:	4098                	lw	a4,0(s1)
    80005fc8:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005fcc:	40d8                	lw	a4,4(s1)
    80005fce:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005fd2:	649c                	ld	a5,8(s1)
    80005fd4:	0007869b          	sext.w	a3,a5
    80005fd8:	10001737          	lui	a4,0x10001
    80005fdc:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005fe0:	9781                	srai	a5,a5,0x20
    80005fe2:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005fe6:	689c                	ld	a5,16(s1)
    80005fe8:	0007869b          	sext.w	a3,a5
    80005fec:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005ff0:	9781                	srai	a5,a5,0x20
    80005ff2:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005ff6:	4785                	li	a5,1
    80005ff8:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005ffa:	00f48c23          	sb	a5,24(s1)
    80005ffe:	00f48ca3          	sb	a5,25(s1)
    80006002:	00f48d23          	sb	a5,26(s1)
    80006006:	00f48da3          	sb	a5,27(s1)
    8000600a:	00f48e23          	sb	a5,28(s1)
    8000600e:	00f48ea3          	sb	a5,29(s1)
    80006012:	00f48f23          	sb	a5,30(s1)
    80006016:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    8000601a:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    8000601e:	07272823          	sw	s2,112(a4)
}
    80006022:	60e2                	ld	ra,24(sp)
    80006024:	6442                	ld	s0,16(sp)
    80006026:	64a2                	ld	s1,8(sp)
    80006028:	6902                	ld	s2,0(sp)
    8000602a:	6105                	addi	sp,sp,32
    8000602c:	8082                	ret
    panic("could not find virtio disk");
    8000602e:	00002517          	auipc	a0,0x2
    80006032:	63a50513          	addi	a0,a0,1594 # 80008668 <etext+0x668>
    80006036:	821fa0ef          	jal	80000856 <panic>
    panic("virtio disk FEATURES_OK unset");
    8000603a:	00002517          	auipc	a0,0x2
    8000603e:	64e50513          	addi	a0,a0,1614 # 80008688 <etext+0x688>
    80006042:	815fa0ef          	jal	80000856 <panic>
    panic("virtio disk should not be ready");
    80006046:	00002517          	auipc	a0,0x2
    8000604a:	66250513          	addi	a0,a0,1634 # 800086a8 <etext+0x6a8>
    8000604e:	809fa0ef          	jal	80000856 <panic>
    panic("virtio disk has no queue 0");
    80006052:	00002517          	auipc	a0,0x2
    80006056:	67650513          	addi	a0,a0,1654 # 800086c8 <etext+0x6c8>
    8000605a:	ffcfa0ef          	jal	80000856 <panic>
    panic("virtio disk max queue too short");
    8000605e:	00002517          	auipc	a0,0x2
    80006062:	68a50513          	addi	a0,a0,1674 # 800086e8 <etext+0x6e8>
    80006066:	ff0fa0ef          	jal	80000856 <panic>
    panic("virtio disk kalloc");
    8000606a:	00002517          	auipc	a0,0x2
    8000606e:	69e50513          	addi	a0,a0,1694 # 80008708 <etext+0x708>
    80006072:	fe4fa0ef          	jal	80000856 <panic>

0000000080006076 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80006076:	711d                	addi	sp,sp,-96
    80006078:	ec86                	sd	ra,88(sp)
    8000607a:	e8a2                	sd	s0,80(sp)
    8000607c:	e4a6                	sd	s1,72(sp)
    8000607e:	e0ca                	sd	s2,64(sp)
    80006080:	fc4e                	sd	s3,56(sp)
    80006082:	f852                	sd	s4,48(sp)
    80006084:	f456                	sd	s5,40(sp)
    80006086:	f05a                	sd	s6,32(sp)
    80006088:	ec5e                	sd	s7,24(sp)
    8000608a:	e862                	sd	s8,16(sp)
    8000608c:	1080                	addi	s0,sp,96
    8000608e:	89aa                	mv	s3,a0
    80006090:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80006092:	00c52b83          	lw	s7,12(a0)
    80006096:	001b9b9b          	slliw	s7,s7,0x1
    8000609a:	1b82                	slli	s7,s7,0x20
    8000609c:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    800060a0:	00020517          	auipc	a0,0x20
    800060a4:	db050513          	addi	a0,a0,-592 # 80025e50 <disk+0x128>
    800060a8:	ba3fa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < NUM; i++) {
    800060ac:	44a1                	li	s1,8
      disk.free[i] = 0;
    800060ae:	00020a97          	auipc	s5,0x20
    800060b2:	c7aa8a93          	addi	s5,s5,-902 # 80025d28 <disk>
  for (int i = 0; i < 3; i++) {
    800060b6:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    800060b8:	5c7d                	li	s8,-1
    800060ba:	a8a5                	j	80006132 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    800060bc:	00fa8733          	add	a4,s5,a5
    800060c0:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    800060c4:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    800060c6:	0207c563          	bltz	a5,800060f0 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    800060ca:	2905                	addiw	s2,s2,1
    800060cc:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    800060ce:	07490663          	beq	s2,s4,8000613a <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    800060d2:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    800060d4:	00020717          	auipc	a4,0x20
    800060d8:	c5470713          	addi	a4,a4,-940 # 80025d28 <disk>
    800060dc:	4781                	li	a5,0
    if (disk.free[i]) {
    800060de:	01874683          	lbu	a3,24(a4)
    800060e2:	fee9                	bnez	a3,800060bc <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    800060e4:	2785                	addiw	a5,a5,1
    800060e6:	0705                	addi	a4,a4,1
    800060e8:	fe979be3          	bne	a5,s1,800060de <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    800060ec:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    800060f0:	01205d63          	blez	s2,8000610a <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    800060f4:	fa042503          	lw	a0,-96(s0)
    800060f8:	d41ff0ef          	jal	80005e38 <free_desc>
      for (int j = 0; j < i; j++)
    800060fc:	4785                	li	a5,1
    800060fe:	0127d663          	bge	a5,s2,8000610a <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80006102:	fa442503          	lw	a0,-92(s0)
    80006106:	d33ff0ef          	jal	80005e38 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    8000610a:	00020517          	auipc	a0,0x20
    8000610e:	c3650513          	addi	a0,a0,-970 # 80025d40 <disk+0x18>
    80006112:	ecffb0ef          	jal	80001fe0 <sleep_prepare>
    release(&disk.vdisk_lock);
    80006116:	00020517          	auipc	a0,0x20
    8000611a:	d3a50513          	addi	a0,a0,-710 # 80025e50 <disk+0x128>
    8000611e:	bb5fa0ef          	jal	80000cd2 <release>
    sleep();
    80006122:	efbfb0ef          	jal	8000201c <sleep>
    acquire(&disk.vdisk_lock);
    80006126:	00020517          	auipc	a0,0x20
    8000612a:	d2a50513          	addi	a0,a0,-726 # 80025e50 <disk+0x128>
    8000612e:	b1dfa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < 3; i++) {
    80006132:	fa040613          	addi	a2,s0,-96
    80006136:	4901                	li	s2,0
    80006138:	bf69                	j	800060d2 <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000613a:	fa042503          	lw	a0,-96(s0)
    8000613e:	00451693          	slli	a3,a0,0x4

  if (write)
    80006142:	00020797          	auipc	a5,0x20
    80006146:	be678793          	addi	a5,a5,-1050 # 80025d28 <disk>
    8000614a:	00451713          	slli	a4,a0,0x4
    8000614e:	0a070713          	addi	a4,a4,160
    80006152:	973e                	add	a4,a4,a5
    80006154:	01603633          	snez	a2,s6
    80006158:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    8000615a:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    8000615e:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80006162:	6398                	ld	a4,0(a5)
    80006164:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006166:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    8000616a:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    8000616c:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    8000616e:	6390                	ld	a2,0(a5)
    80006170:	00d60833          	add	a6,a2,a3
    80006174:	4741                	li	a4,16
    80006176:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    8000617a:	4585                	li	a1,1
    8000617c:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80006180:	fa442703          	lw	a4,-92(s0)
    80006184:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80006188:	0712                	slli	a4,a4,0x4
    8000618a:	963a                	add	a2,a2,a4
    8000618c:	05898813          	addi	a6,s3,88
    80006190:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80006194:	0007b883          	ld	a7,0(a5)
    80006198:	9746                	add	a4,a4,a7
    8000619a:	40000613          	li	a2,1024
    8000619e:	c710                	sw	a2,8(a4)
  if (write)
    800061a0:	001b3613          	seqz	a2,s6
    800061a4:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800061a8:	8e4d                	or	a2,a2,a1
    800061aa:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    800061ae:	fa842603          	lw	a2,-88(s0)
    800061b2:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    800061b6:	00451813          	slli	a6,a0,0x4
    800061ba:	02080813          	addi	a6,a6,32
    800061be:	983e                	add	a6,a6,a5
    800061c0:	577d                	li	a4,-1
    800061c2:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    800061c6:	0612                	slli	a2,a2,0x4
    800061c8:	98b2                	add	a7,a7,a2
    800061ca:	03068713          	addi	a4,a3,48
    800061ce:	973e                	add	a4,a4,a5
    800061d0:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    800061d4:	6398                	ld	a4,0(a5)
    800061d6:	9732                	add	a4,a4,a2
    800061d8:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    800061da:	4689                	li	a3,2
    800061dc:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    800061e0:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    800061e4:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    800061e8:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    800061ec:	6794                	ld	a3,8(a5)
    800061ee:	0026d703          	lhu	a4,2(a3)
    800061f2:	8b1d                	andi	a4,a4,7
    800061f4:	0706                	slli	a4,a4,0x1
    800061f6:	96ba                	add	a3,a3,a4
    800061f8:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    800061fc:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80006200:	6798                	ld	a4,8(a5)
    80006202:	00275783          	lhu	a5,2(a4)
    80006206:	2785                	addiw	a5,a5,1
    80006208:	00f71123          	sh	a5,2(a4)
    8000620c:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80006210:	100017b7          	lui	a5,0x10001
    80006214:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80006218:	0049a783          	lw	a5,4(s3)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    8000621c:	00020497          	auipc	s1,0x20
    80006220:	c3448493          	addi	s1,s1,-972 # 80025e50 <disk+0x128>
  while (b->disk == 1) {
    80006224:	892e                	mv	s2,a1
    80006226:	02b79163          	bne	a5,a1,80006248 <virtio_disk_rw+0x1d2>
    sleep_prepare(b);
    8000622a:	854e                	mv	a0,s3
    8000622c:	db5fb0ef          	jal	80001fe0 <sleep_prepare>
    release(&disk.vdisk_lock);
    80006230:	8526                	mv	a0,s1
    80006232:	aa1fa0ef          	jal	80000cd2 <release>
    sleep();
    80006236:	de7fb0ef          	jal	8000201c <sleep>
    acquire(&disk.vdisk_lock);
    8000623a:	8526                	mv	a0,s1
    8000623c:	a0ffa0ef          	jal	80000c4a <acquire>
  while (b->disk == 1) {
    80006240:	0049a783          	lw	a5,4(s3)
    80006244:	ff2783e3          	beq	a5,s2,8000622a <virtio_disk_rw+0x1b4>
  }

  disk.info[idx[0]].b = 0;
    80006248:	fa042903          	lw	s2,-96(s0)
    8000624c:	00491713          	slli	a4,s2,0x4
    80006250:	02070713          	addi	a4,a4,32
    80006254:	00020797          	auipc	a5,0x20
    80006258:	ad478793          	addi	a5,a5,-1324 # 80025d28 <disk>
    8000625c:	97ba                	add	a5,a5,a4
    8000625e:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80006262:	00020997          	auipc	s3,0x20
    80006266:	ac698993          	addi	s3,s3,-1338 # 80025d28 <disk>
    8000626a:	00491713          	slli	a4,s2,0x4
    8000626e:	0009b783          	ld	a5,0(s3)
    80006272:	97ba                	add	a5,a5,a4
    80006274:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80006278:	854a                	mv	a0,s2
    8000627a:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    8000627e:	bbbff0ef          	jal	80005e38 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80006282:	8885                	andi	s1,s1,1
    80006284:	f0fd                	bnez	s1,8000626a <virtio_disk_rw+0x1f4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80006286:	00020517          	auipc	a0,0x20
    8000628a:	bca50513          	addi	a0,a0,-1078 # 80025e50 <disk+0x128>
    8000628e:	a45fa0ef          	jal	80000cd2 <release>
}
    80006292:	60e6                	ld	ra,88(sp)
    80006294:	6446                	ld	s0,80(sp)
    80006296:	64a6                	ld	s1,72(sp)
    80006298:	6906                	ld	s2,64(sp)
    8000629a:	79e2                	ld	s3,56(sp)
    8000629c:	7a42                	ld	s4,48(sp)
    8000629e:	7aa2                	ld	s5,40(sp)
    800062a0:	7b02                	ld	s6,32(sp)
    800062a2:	6be2                	ld	s7,24(sp)
    800062a4:	6c42                	ld	s8,16(sp)
    800062a6:	6125                	addi	sp,sp,96
    800062a8:	8082                	ret

00000000800062aa <virtio_disk_intr>:

void
virtio_disk_intr()
{
    800062aa:	1101                	addi	sp,sp,-32
    800062ac:	ec06                	sd	ra,24(sp)
    800062ae:	e822                	sd	s0,16(sp)
    800062b0:	e426                	sd	s1,8(sp)
    800062b2:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    800062b4:	00020497          	auipc	s1,0x20
    800062b8:	a7448493          	addi	s1,s1,-1420 # 80025d28 <disk>
    800062bc:	00020517          	auipc	a0,0x20
    800062c0:	b9450513          	addi	a0,a0,-1132 # 80025e50 <disk+0x128>
    800062c4:	987fa0ef          	jal	80000c4a <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    800062c8:	100017b7          	lui	a5,0x10001
    800062cc:	53bc                	lw	a5,96(a5)
    800062ce:	8b8d                	andi	a5,a5,3
    800062d0:	10001737          	lui	a4,0x10001
    800062d4:	d37c                	sw	a5,100(a4)
    800062d6:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    800062da:	689c                	ld	a5,16(s1)
    800062dc:	0204d703          	lhu	a4,32(s1)
    800062e0:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    800062e4:	04f70863          	beq	a4,a5,80006334 <virtio_disk_intr+0x8a>
    800062e8:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    800062ec:	6898                	ld	a4,16(s1)
    800062ee:	0204d783          	lhu	a5,32(s1)
    800062f2:	8b9d                	andi	a5,a5,7
    800062f4:	078e                	slli	a5,a5,0x3
    800062f6:	97ba                	add	a5,a5,a4
    800062f8:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    800062fa:	00479713          	slli	a4,a5,0x4
    800062fe:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    80006302:	9726                	add	a4,a4,s1
    80006304:	01074703          	lbu	a4,16(a4)
    80006308:	e329                	bnez	a4,8000634a <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    8000630a:	0792                	slli	a5,a5,0x4
    8000630c:	02078793          	addi	a5,a5,32
    80006310:	97a6                	add	a5,a5,s1
    80006312:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    80006314:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80006318:	d35fb0ef          	jal	8000204c <wakeup>

    disk.used_idx += 1;
    8000631c:	0204d783          	lhu	a5,32(s1)
    80006320:	2785                	addiw	a5,a5,1
    80006322:	17c2                	slli	a5,a5,0x30
    80006324:	93c1                	srli	a5,a5,0x30
    80006326:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    8000632a:	6898                	ld	a4,16(s1)
    8000632c:	00275703          	lhu	a4,2(a4)
    80006330:	faf71ce3          	bne	a4,a5,800062e8 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80006334:	00020517          	auipc	a0,0x20
    80006338:	b1c50513          	addi	a0,a0,-1252 # 80025e50 <disk+0x128>
    8000633c:	997fa0ef          	jal	80000cd2 <release>
}
    80006340:	60e2                	ld	ra,24(sp)
    80006342:	6442                	ld	s0,16(sp)
    80006344:	64a2                	ld	s1,8(sp)
    80006346:	6105                	addi	sp,sp,32
    80006348:	8082                	ret
      panic("virtio_disk_intr status");
    8000634a:	00002517          	auipc	a0,0x2
    8000634e:	3d650513          	addi	a0,a0,982 # 80008720 <etext+0x720>
    80006352:	d04fa0ef          	jal	80000856 <panic>

0000000080006356 <shminit>:
  struct shm_segment segments[NSHM];
} shmtab;

void
shminit(void)
{
    80006356:	1141                	addi	sp,sp,-16
    80006358:	e406                	sd	ra,8(sp)
    8000635a:	e022                	sd	s0,0(sp)
    8000635c:	0800                	addi	s0,sp,16
  initlock(&shmtab.lock, "shmtab");
    8000635e:	00002597          	auipc	a1,0x2
    80006362:	3da58593          	addi	a1,a1,986 # 80008738 <etext+0x738>
    80006366:	00020517          	auipc	a0,0x20
    8000636a:	b0250513          	addi	a0,a0,-1278 # 80025e68 <shmtab>
    8000636e:	85dfa0ef          	jal	80000bca <initlock>
  for (int i = 0; i < NSHM; i++) {
    80006372:	00020797          	auipc	a5,0x20
    80006376:	b0e78793          	addi	a5,a5,-1266 # 80025e80 <shmtab+0x18>
    8000637a:	4701                	li	a4,0
    8000637c:	46c1                	li	a3,16
    shmtab.segments[i].valid = 0;
    8000637e:	0007a023          	sw	zero,0(a5)
    shmtab.segments[i].key = 0;
    80006382:	0007a223          	sw	zero,4(a5)
    shmtab.segments[i].shmid = i;
    80006386:	c798                	sw	a4,8(a5)
    shmtab.segments[i].size = 0;
    80006388:	0007b823          	sd	zero,16(a5)
    shmtab.segments[i].frame = 0;
    8000638c:	0007bc23          	sd	zero,24(a5)
    shmtab.segments[i].refcount = 0;
    80006390:	0207a023          	sw	zero,32(a5)
  for (int i = 0; i < NSHM; i++) {
    80006394:	2705                	addiw	a4,a4,1
    80006396:	02878793          	addi	a5,a5,40
    8000639a:	fed712e3          	bne	a4,a3,8000637e <shminit+0x28>
  }
}
    8000639e:	60a2                	ld	ra,8(sp)
    800063a0:	6402                	ld	s0,0(sp)
    800063a2:	0141                	addi	sp,sp,16
    800063a4:	8082                	ret

00000000800063a6 <kshmget>:

int
kshmget(int key, int size)
{
    800063a6:	7179                	addi	sp,sp,-48
    800063a8:	f406                	sd	ra,40(sp)
    800063aa:	f022                	sd	s0,32(sp)
    800063ac:	ec26                	sd	s1,24(sp)
    800063ae:	1800                	addi	s0,sp,48
  if (key <= 0 || size <= 0 || size > SHM_MAX_SIZE)
    800063b0:	fff5871b          	addiw	a4,a1,-1
    800063b4:	6785                	lui	a5,0x1
    800063b6:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800063b8:	10e7ea63          	bltu	a5,a4,800064cc <kshmget+0x126>
    800063bc:	e84a                	sd	s2,16(sp)
    800063be:	892a                	mv	s2,a0
    800063c0:	84ae                	mv	s1,a1
    800063c2:	10a05463          	blez	a0,800064ca <kshmget+0x124>
    return -1;

  acquire(&shmtab.lock);
    800063c6:	00020517          	auipc	a0,0x20
    800063ca:	aa250513          	addi	a0,a0,-1374 # 80025e68 <shmtab>
    800063ce:	87dfa0ef          	jal	80000c4a <acquire>

  // Check if segment with key already exists
  for (int i = 0; i < NSHM; i++) {
    800063d2:	00020617          	auipc	a2,0x20
    800063d6:	aae60613          	addi	a2,a2,-1362 # 80025e80 <shmtab+0x18>
  acquire(&shmtab.lock);
    800063da:	87b2                	mv	a5,a2
  for (int i = 0; i < NSHM; i++) {
    800063dc:	4701                	li	a4,0
    800063de:	4841                	li	a6,16
    800063e0:	a839                	j	800063fe <kshmget+0x58>
      if (size <= shmtab.segments[i].size) {
        int id = shmtab.segments[i].shmid;
        release(&shmtab.lock);
        return id;
      } else {
        release(&shmtab.lock);
    800063e2:	00020517          	auipc	a0,0x20
    800063e6:	a8650513          	addi	a0,a0,-1402 # 80025e68 <shmtab>
    800063ea:	8e9fa0ef          	jal	80000cd2 <release>
        return -1; // Requested size exceeds existing segment size
    800063ee:	54fd                	li	s1,-1
    800063f0:	6942                	ld	s2,16(sp)
    800063f2:	a865                	j	800064aa <kshmget+0x104>
  for (int i = 0; i < NSHM; i++) {
    800063f4:	2705                	addiw	a4,a4,1
    800063f6:	02878793          	addi	a5,a5,40
    800063fa:	03070e63          	beq	a4,a6,80006436 <kshmget+0x90>
    if (shmtab.segments[i].valid && shmtab.segments[i].key == key) {
    800063fe:	4394                	lw	a3,0(a5)
    80006400:	daf5                	beqz	a3,800063f4 <kshmget+0x4e>
    80006402:	43d4                	lw	a3,4(a5)
    80006404:	ff2698e3          	bne	a3,s2,800063f4 <kshmget+0x4e>
      if (size <= shmtab.segments[i].size) {
    80006408:	00271793          	slli	a5,a4,0x2
    8000640c:	97ba                	add	a5,a5,a4
    8000640e:	078e                	slli	a5,a5,0x3
    80006410:	00020697          	auipc	a3,0x20
    80006414:	a5868693          	addi	a3,a3,-1448 # 80025e68 <shmtab>
    80006418:	97b6                	add	a5,a5,a3
    8000641a:	779c                	ld	a5,40(a5)
    8000641c:	fc97e3e3          	bltu	a5,s1,800063e2 <kshmget+0x3c>
        int id = shmtab.segments[i].shmid;
    80006420:	00271793          	slli	a5,a4,0x2
    80006424:	97ba                	add	a5,a5,a4
    80006426:	078e                	slli	a5,a5,0x3
    80006428:	97b6                	add	a5,a5,a3
    8000642a:	5384                	lw	s1,32(a5)
        release(&shmtab.lock);
    8000642c:	8536                	mv	a0,a3
    8000642e:	8a5fa0ef          	jal	80000cd2 <release>
        return id;
    80006432:	6942                	ld	s2,16(sp)
    80006434:	a89d                	j	800064aa <kshmget+0x104>
    }
  }

  // Find a free slot
  int free_idx = -1;
  for (int i = 0; i < NSHM; i++) {
    80006436:	4481                	li	s1,0
    80006438:	4741                	li	a4,16
    if (!shmtab.segments[i].valid) {
    8000643a:	421c                	lw	a5,0(a2)
    8000643c:	cf99                	beqz	a5,8000645a <kshmget+0xb4>
  for (int i = 0; i < NSHM; i++) {
    8000643e:	2485                	addiw	s1,s1,1
    80006440:	02860613          	addi	a2,a2,40
    80006444:	fee49be3          	bne	s1,a4,8000643a <kshmget+0x94>
      break;
    }
  }

  if (free_idx == -1) {
    release(&shmtab.lock);
    80006448:	00020517          	auipc	a0,0x20
    8000644c:	a2050513          	addi	a0,a0,-1504 # 80025e68 <shmtab>
    80006450:	883fa0ef          	jal	80000cd2 <release>
    return -1; // Shared memory table full
    80006454:	54fd                	li	s1,-1
    80006456:	6942                	ld	s2,16(sp)
    80006458:	a889                	j	800064aa <kshmget+0x104>
  if (free_idx == -1) {
    8000645a:	57fd                	li	a5,-1
    8000645c:	fef486e3          	beq	s1,a5,80006448 <kshmget+0xa2>
    80006460:	e44e                	sd	s3,8(sp)
  }

  // Allocate a physical page frame
  void *frame = kalloc();
    80006462:	f0efa0ef          	jal	80000b70 <kalloc>
    80006466:	89aa                	mv	s3,a0
  if (frame == 0) {
    80006468:	c539                	beqz	a0,800064b6 <kshmget+0x110>
    release(&shmtab.lock);
    return -1; // Out of physical memory
  }

  memset(frame, 0, PGSIZE);
    8000646a:	6605                	lui	a2,0x1
    8000646c:	4581                	li	a1,0
    8000646e:	89dfa0ef          	jal	80000d0a <memset>

  shmtab.segments[free_idx].valid = 1;
    80006472:	00249713          	slli	a4,s1,0x2
    80006476:	9726                	add	a4,a4,s1
    80006478:	070e                	slli	a4,a4,0x3
    8000647a:	00020797          	auipc	a5,0x20
    8000647e:	9ee78793          	addi	a5,a5,-1554 # 80025e68 <shmtab>
    80006482:	97ba                	add	a5,a5,a4
    80006484:	4705                	li	a4,1
    80006486:	cf98                	sw	a4,24(a5)
  shmtab.segments[free_idx].key = key;
    80006488:	0127ae23          	sw	s2,28(a5)
  shmtab.segments[free_idx].shmid = free_idx;
    8000648c:	d384                	sw	s1,32(a5)
  shmtab.segments[free_idx].size = PGSIZE;
    8000648e:	6705                	lui	a4,0x1
    80006490:	f798                	sd	a4,40(a5)
  shmtab.segments[free_idx].frame = frame;
    80006492:	0337b823          	sd	s3,48(a5)
  shmtab.segments[free_idx].refcount = 0;
    80006496:	0207ac23          	sw	zero,56(a5)

  release(&shmtab.lock);
    8000649a:	00020517          	auipc	a0,0x20
    8000649e:	9ce50513          	addi	a0,a0,-1586 # 80025e68 <shmtab>
    800064a2:	831fa0ef          	jal	80000cd2 <release>
  return free_idx;
    800064a6:	6942                	ld	s2,16(sp)
    800064a8:	69a2                	ld	s3,8(sp)
}
    800064aa:	8526                	mv	a0,s1
    800064ac:	70a2                	ld	ra,40(sp)
    800064ae:	7402                	ld	s0,32(sp)
    800064b0:	64e2                	ld	s1,24(sp)
    800064b2:	6145                	addi	sp,sp,48
    800064b4:	8082                	ret
    release(&shmtab.lock);
    800064b6:	00020517          	auipc	a0,0x20
    800064ba:	9b250513          	addi	a0,a0,-1614 # 80025e68 <shmtab>
    800064be:	815fa0ef          	jal	80000cd2 <release>
    return -1; // Out of physical memory
    800064c2:	54fd                	li	s1,-1
    800064c4:	6942                	ld	s2,16(sp)
    800064c6:	69a2                	ld	s3,8(sp)
    800064c8:	b7cd                	j	800064aa <kshmget+0x104>
    800064ca:	6942                	ld	s2,16(sp)
    return -1;
    800064cc:	54fd                	li	s1,-1
    800064ce:	bff1                	j	800064aa <kshmget+0x104>

00000000800064d0 <kshmat>:

uint64
kshmat(int shmid)
{
    800064d0:	7179                	addi	sp,sp,-48
    800064d2:	f406                	sd	ra,40(sp)
    800064d4:	f022                	sd	s0,32(sp)
    800064d6:	e44e                	sd	s3,8(sp)
    800064d8:	1800                	addi	s0,sp,48
  if (shmid < 0 || shmid >= NSHM)
    800064da:	47bd                	li	a5,15
    return (uint64)-1;
    800064dc:	59fd                	li	s3,-1
  if (shmid < 0 || shmid >= NSHM)
    800064de:	04a7eb63          	bltu	a5,a0,80006534 <kshmat+0x64>
    800064e2:	ec26                	sd	s1,24(sp)
    800064e4:	e052                	sd	s4,0(sp)
    800064e6:	84aa                	mv	s1,a0

  struct proc *p = myproc();
    800064e8:	c82fb0ef          	jal	8000196a <myproc>
    800064ec:	8a2a                	mv	s4,a0
  if (p == 0)
    800064ee:	10050663          	beqz	a0,800065fa <kshmat+0x12a>
    800064f2:	16850793          	addi	a5,a0,360
    800064f6:	1a850693          	addi	a3,a0,424
    800064fa:	a021                	j	80006502 <kshmat+0x32>
    return (uint64)-1;

  // Check if already attached in this process
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800064fc:	07c1                	addi	a5,a5,16
    800064fe:	00d78c63          	beq	a5,a3,80006516 <kshmat+0x46>
    if (p->shm[i].shmid == shmid && p->shm[i].va != 0) {
    80006502:	4398                	lw	a4,0(a5)
    80006504:	fe971ce3          	bne	a4,s1,800064fc <kshmat+0x2c>
    80006508:	0087b983          	ld	s3,8(a5)
    8000650c:	fe0988e3          	beqz	s3,800064fc <kshmat+0x2c>
    80006510:	64e2                	ld	s1,24(sp)
    80006512:	6a02                	ld	s4,0(sp)
    80006514:	a005                	j	80006534 <kshmat+0x64>
    80006516:	e84a                	sd	s2,16(sp)
    80006518:	170a0793          	addi	a5,s4,368
    }
  }

  // Find a free slot in process attachments
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000651c:	4901                	li	s2,0
    8000651e:	4691                	li	a3,4
    if (p->shm[i].va == 0) {
    80006520:	6398                	ld	a4,0(a5)
    80006522:	cf19                	beqz	a4,80006540 <kshmat+0x70>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006524:	2905                	addiw	s2,s2,1
    80006526:	07c1                	addi	a5,a5,16
    80006528:	fed91ce3          	bne	s2,a3,80006520 <kshmat+0x50>
      break;
    }
  }

  if (proc_slot == -1)
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    8000652c:	59fd                	li	s3,-1
    8000652e:	64e2                	ld	s1,24(sp)
    80006530:	6942                	ld	s2,16(sp)
    80006532:	6a02                	ld	s4,0(sp)

  release(&shmtab.lock);

  sfence_vma();
  return va;
}
    80006534:	854e                	mv	a0,s3
    80006536:	70a2                	ld	ra,40(sp)
    80006538:	7402                	ld	s0,32(sp)
    8000653a:	69a2                	ld	s3,8(sp)
    8000653c:	6145                	addi	sp,sp,48
    8000653e:	8082                	ret
  if (proc_slot == -1)
    80006540:	57fd                	li	a5,-1
    80006542:	0cf90063          	beq	s2,a5,80006602 <kshmat+0x132>
  acquire(&shmtab.lock);
    80006546:	00020517          	auipc	a0,0x20
    8000654a:	92250513          	addi	a0,a0,-1758 # 80025e68 <shmtab>
    8000654e:	efcfa0ef          	jal	80000c4a <acquire>
  if (!shmtab.segments[shmid].valid || shmtab.segments[shmid].frame == 0) {
    80006552:	00249793          	slli	a5,s1,0x2
    80006556:	97a6                	add	a5,a5,s1
    80006558:	078e                	slli	a5,a5,0x3
    8000655a:	00020717          	auipc	a4,0x20
    8000655e:	90e70713          	addi	a4,a4,-1778 # 80025e68 <shmtab>
    80006562:	97ba                	add	a5,a5,a4
    80006564:	4f9c                	lw	a5,24(a5)
    80006566:	c7a5                	beqz	a5,800065ce <kshmat+0xfe>
    80006568:	00249793          	slli	a5,s1,0x2
    8000656c:	97a6                	add	a5,a5,s1
    8000656e:	078e                	slli	a5,a5,0x3
    80006570:	97ba                	add	a5,a5,a4
    80006572:	7b94                	ld	a3,48(a5)
    80006574:	cea9                	beqz	a3,800065ce <kshmat+0xfe>
  uint64 va = SHM_BASE + (uint64)proc_slot * PGSIZE;
    80006576:	040009b7          	lui	s3,0x4000
    8000657a:	39e1                	addiw	s3,s3,-8 # 3fffff8 <_entry-0x7c000008>
    8000657c:	013909bb          	addw	s3,s2,s3
    80006580:	09b2                	slli	s3,s3,0xc
  if (mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame,
    80006582:	4759                	li	a4,22
    80006584:	6605                	lui	a2,0x1
    80006586:	85ce                	mv	a1,s3
    80006588:	050a3503          	ld	a0,80(s4)
    8000658c:	af1fa0ef          	jal	8000107c <mappages>
    80006590:	e931                	bnez	a0,800065e4 <kshmat+0x114>
  seg->refcount++;
    80006592:	00249793          	slli	a5,s1,0x2
    80006596:	97a6                	add	a5,a5,s1
    80006598:	078e                	slli	a5,a5,0x3
    8000659a:	00020717          	auipc	a4,0x20
    8000659e:	8ce70713          	addi	a4,a4,-1842 # 80025e68 <shmtab>
    800065a2:	97ba                	add	a5,a5,a4
    800065a4:	5f98                	lw	a4,56(a5)
    800065a6:	2705                	addiw	a4,a4,1
    800065a8:	df98                	sw	a4,56(a5)
  p->shm[proc_slot].shmid = shmid;
    800065aa:	0912                	slli	s2,s2,0x4
    800065ac:	9a4a                	add	s4,s4,s2
    800065ae:	169a2423          	sw	s1,360(s4)
  p->shm[proc_slot].va = va;
    800065b2:	173a3823          	sd	s3,368(s4)
  release(&shmtab.lock);
    800065b6:	00020517          	auipc	a0,0x20
    800065ba:	8b250513          	addi	a0,a0,-1870 # 80025e68 <shmtab>
    800065be:	f14fa0ef          	jal	80000cd2 <release>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800065c2:	12000073          	sfence.vma
  return va;
    800065c6:	64e2                	ld	s1,24(sp)
    800065c8:	6942                	ld	s2,16(sp)
    800065ca:	6a02                	ld	s4,0(sp)
    800065cc:	b7a5                	j	80006534 <kshmat+0x64>
    release(&shmtab.lock);
    800065ce:	00020517          	auipc	a0,0x20
    800065d2:	89a50513          	addi	a0,a0,-1894 # 80025e68 <shmtab>
    800065d6:	efcfa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    800065da:	59fd                	li	s3,-1
    800065dc:	64e2                	ld	s1,24(sp)
    800065de:	6942                	ld	s2,16(sp)
    800065e0:	6a02                	ld	s4,0(sp)
    800065e2:	bf89                	j	80006534 <kshmat+0x64>
    release(&shmtab.lock);
    800065e4:	00020517          	auipc	a0,0x20
    800065e8:	88450513          	addi	a0,a0,-1916 # 80025e68 <shmtab>
    800065ec:	ee6fa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    800065f0:	59fd                	li	s3,-1
    800065f2:	64e2                	ld	s1,24(sp)
    800065f4:	6942                	ld	s2,16(sp)
    800065f6:	6a02                	ld	s4,0(sp)
    800065f8:	bf35                	j	80006534 <kshmat+0x64>
    return (uint64)-1;
    800065fa:	59fd                	li	s3,-1
    800065fc:	64e2                	ld	s1,24(sp)
    800065fe:	6a02                	ld	s4,0(sp)
    80006600:	bf15                	j	80006534 <kshmat+0x64>
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    80006602:	59fd                	li	s3,-1
    80006604:	64e2                	ld	s1,24(sp)
    80006606:	6942                	ld	s2,16(sp)
    80006608:	6a02                	ld	s4,0(sp)
    8000660a:	b72d                	j	80006534 <kshmat+0x64>

000000008000660c <kshmdt>:

int
kshmdt(uint64 va)
{
  if ((va % PGSIZE) != 0)
    8000660c:	03451793          	slli	a5,a0,0x34
    80006610:	0e079f63          	bnez	a5,8000670e <kshmdt+0x102>
{
    80006614:	7179                	addi	sp,sp,-48
    80006616:	f406                	sd	ra,40(sp)
    80006618:	f022                	sd	s0,32(sp)
    8000661a:	e84a                	sd	s2,16(sp)
    8000661c:	1800                	addi	s0,sp,48
    8000661e:	892a                	mv	s2,a0
    return -1; // Must be page aligned

  if (va < SHM_BASE || va >= SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)
    80006620:	ff8007b7          	lui	a5,0xff800
    80006624:	0785                	addi	a5,a5,1 # ffffffffff800001 <end+0xffffffff7f7d8ec9>
    80006626:	07be                	slli	a5,a5,0xf
    80006628:	97aa                	add	a5,a5,a0
    8000662a:	6711                	lui	a4,0x4
    8000662c:	0ee7f363          	bgeu	a5,a4,80006712 <kshmdt+0x106>
    return -1; // Out of shared memory address range

  struct proc *p = myproc();
    80006630:	b3afb0ef          	jal	8000196a <myproc>
    80006634:	872a                	mv	a4,a0
  if (p == 0)
    80006636:	c165                	beqz	a0,80006716 <kshmdt+0x10a>
    80006638:	17050793          	addi	a5,a0,368
    return -1;

  // Find the attachment in process table
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000663c:	4501                	li	a0,0
    8000663e:	4611                	li	a2,4
    if (p->shm[i].va == va) {
    80006640:	6394                	ld	a3,0(a5)
    80006642:	01268863          	beq	a3,s2,80006652 <kshmdt+0x46>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006646:	2505                	addiw	a0,a0,1
    80006648:	07c1                	addi	a5,a5,16
    8000664a:	fec51be3          	bne	a0,a2,80006640 <kshmdt+0x34>
      break;
    }
  }

  if (proc_slot == -1)
    return -1; // Virtual address not attached
    8000664e:	557d                	li	a0,-1
    80006650:	a8bd                	j	800066ce <kshmdt+0xc2>
  if (proc_slot == -1)
    80006652:	57fd                	li	a5,-1
    80006654:	06f50d63          	beq	a0,a5,800066ce <kshmdt+0xc2>
    80006658:	ec26                	sd	s1,24(sp)
    8000665a:	e44e                	sd	s3,8(sp)

  int shmid = p->shm[proc_slot].shmid;
    8000665c:	00451493          	slli	s1,a0,0x4
    80006660:	94ba                	add	s1,s1,a4
    80006662:	1684a983          	lw	s3,360(s1)
  if (shmid < 0 || shmid >= NSHM)
    80006666:	47bd                	li	a5,15
    80006668:	0b37e963          	bltu	a5,s3,8000671a <kshmdt+0x10e>
    return -1;

  // Unmap the page from the process page table
  // Pass do_free = 0 so uvmunmap does NOT call kfree on the shared physical frame
  uvmunmap(p->pagetable, va, 1, 0);
    8000666c:	4681                	li	a3,0
    8000666e:	4605                	li	a2,1
    80006670:	85ca                	mv	a1,s2
    80006672:	6b28                	ld	a0,80(a4)
    80006674:	bd7fa0ef          	jal	8000124a <uvmunmap>
    80006678:	12000073          	sfence.vma
  sfence_vma();

  p->shm[proc_slot].shmid = -1;
    8000667c:	57fd                	li	a5,-1
    8000667e:	16f4a423          	sw	a5,360(s1)
  p->shm[proc_slot].va = 0;
    80006682:	1604b823          	sd	zero,368(s1)

  acquire(&shmtab.lock);
    80006686:	0001f517          	auipc	a0,0x1f
    8000668a:	7e250513          	addi	a0,a0,2018 # 80025e68 <shmtab>
    8000668e:	dbcfa0ef          	jal	80000c4a <acquire>

  struct shm_segment *seg = &shmtab.segments[shmid];
  if (seg->valid) {
    80006692:	00299793          	slli	a5,s3,0x2
    80006696:	97ce                	add	a5,a5,s3
    80006698:	078e                	slli	a5,a5,0x3
    8000669a:	0001f717          	auipc	a4,0x1f
    8000669e:	7ce70713          	addi	a4,a4,1998 # 80025e68 <shmtab>
    800066a2:	97ba                	add	a5,a5,a4
    800066a4:	4f9c                	lw	a5,24(a5)
    800066a6:	cb99                	beqz	a5,800066bc <kshmdt+0xb0>
    seg->refcount--;
    800066a8:	00299793          	slli	a5,s3,0x2
    800066ac:	97ce                	add	a5,a5,s3
    800066ae:	078e                	slli	a5,a5,0x3
    800066b0:	973e                	add	a4,a4,a5
    800066b2:	5f1c                	lw	a5,56(a4)
    800066b4:	37fd                	addiw	a5,a5,-1
    800066b6:	df1c                	sw	a5,56(a4)
    if (seg->refcount <= 0) {
    800066b8:	02f05063          	blez	a5,800066d8 <kshmdt+0xcc>
      if (frame)
        kfree(frame);
    }
  }

  release(&shmtab.lock);
    800066bc:	0001f517          	auipc	a0,0x1f
    800066c0:	7ac50513          	addi	a0,a0,1964 # 80025e68 <shmtab>
    800066c4:	e0efa0ef          	jal	80000cd2 <release>
  return 0;
    800066c8:	4501                	li	a0,0
    800066ca:	64e2                	ld	s1,24(sp)
    800066cc:	69a2                	ld	s3,8(sp)
}
    800066ce:	70a2                	ld	ra,40(sp)
    800066d0:	7402                	ld	s0,32(sp)
    800066d2:	6942                	ld	s2,16(sp)
    800066d4:	6145                	addi	sp,sp,48
    800066d6:	8082                	ret
      void *frame = seg->frame;
    800066d8:	0001f697          	auipc	a3,0x1f
    800066dc:	79068693          	addi	a3,a3,1936 # 80025e68 <shmtab>
    800066e0:	00299713          	slli	a4,s3,0x2
    800066e4:	013707b3          	add	a5,a4,s3
    800066e8:	078e                	slli	a5,a5,0x3
    800066ea:	97b6                	add	a5,a5,a3
    800066ec:	7b88                	ld	a0,48(a5)
      seg->valid = 0;
    800066ee:	0007ac23          	sw	zero,24(a5)
      seg->key = 0;
    800066f2:	0007ae23          	sw	zero,28(a5)
      seg->shmid = shmid;
    800066f6:	0337a023          	sw	s3,32(a5)
      seg->size = 0;
    800066fa:	0207b423          	sd	zero,40(a5)
      seg->frame = 0;
    800066fe:	0207b823          	sd	zero,48(a5)
      seg->refcount = 0;
    80006702:	0207ac23          	sw	zero,56(a5)
      if (frame)
    80006706:	d95d                	beqz	a0,800066bc <kshmdt+0xb0>
        kfree(frame);
    80006708:	b80fa0ef          	jal	80000a88 <kfree>
    8000670c:	bf45                	j	800066bc <kshmdt+0xb0>
    return -1; // Must be page aligned
    8000670e:	557d                	li	a0,-1
}
    80006710:	8082                	ret
    return -1; // Out of shared memory address range
    80006712:	557d                	li	a0,-1
    80006714:	bf6d                	j	800066ce <kshmdt+0xc2>
    return -1;
    80006716:	557d                	li	a0,-1
    80006718:	bf5d                	j	800066ce <kshmdt+0xc2>
    return -1;
    8000671a:	557d                	li	a0,-1
    8000671c:	64e2                	ld	s1,24(sp)
    8000671e:	69a2                	ld	s3,8(sp)
    80006720:	b77d                	j	800066ce <kshmdt+0xc2>

0000000080006722 <kshm_exit>:

void
kshm_exit(struct proc *p)
{
  if (p == 0)
    80006722:	c175                	beqz	a0,80006806 <kshm_exit+0xe4>
{
    80006724:	715d                	addi	sp,sp,-80
    80006726:	e486                	sd	ra,72(sp)
    80006728:	e0a2                	sd	s0,64(sp)
    8000672a:	fc26                	sd	s1,56(sp)
    8000672c:	f84a                	sd	s2,48(sp)
    8000672e:	f44e                	sd	s3,40(sp)
    80006730:	f052                	sd	s4,32(sp)
    80006732:	ec56                	sd	s5,24(sp)
    80006734:	e85a                	sd	s6,16(sp)
    80006736:	e45e                	sd	s7,8(sp)
    80006738:	0880                	addi	s0,sp,80
    8000673a:	892a                	mv	s2,a0
    8000673c:	16850493          	addi	s1,a0,360
    80006740:	1a850a93          	addi	s5,a0,424
      if (p->pagetable) {
        uvmunmap(p->pagetable, va, 1, 0);
        sfence_vma();
      }

      p->shm[i].shmid = -1;
    80006744:	5bfd                	li	s7,-1
      p->shm[i].va = 0;

      if (shmid >= 0 && shmid < NSHM) {
    80006746:	4b3d                	li	s6,15
    80006748:	a811                	j	8000675c <kshm_exit+0x3a>
      p->shm[i].shmid = -1;
    8000674a:	0179a023          	sw	s7,0(s3)
      p->shm[i].va = 0;
    8000674e:	0009b423          	sd	zero,8(s3)
      if (shmid >= 0 && shmid < NSHM) {
    80006752:	034b7463          	bgeu	s6,s4,8000677a <kshm_exit+0x58>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006756:	04c1                	addi	s1,s1,16
    80006758:	09548c63          	beq	s1,s5,800067f0 <kshm_exit+0xce>
    if (p->shm[i].va != 0) {
    8000675c:	89a6                	mv	s3,s1
    8000675e:	648c                	ld	a1,8(s1)
    80006760:	d9fd                	beqz	a1,80006756 <kshm_exit+0x34>
      int shmid = p->shm[i].shmid;
    80006762:	0004aa03          	lw	s4,0(s1)
      if (p->pagetable) {
    80006766:	05093503          	ld	a0,80(s2)
    8000676a:	d165                	beqz	a0,8000674a <kshm_exit+0x28>
        uvmunmap(p->pagetable, va, 1, 0);
    8000676c:	4681                	li	a3,0
    8000676e:	4605                	li	a2,1
    80006770:	adbfa0ef          	jal	8000124a <uvmunmap>
    80006774:	12000073          	sfence.vma
}
    80006778:	bfc9                	j	8000674a <kshm_exit+0x28>
        acquire(&shmtab.lock);
    8000677a:	0001f517          	auipc	a0,0x1f
    8000677e:	6ee50513          	addi	a0,a0,1774 # 80025e68 <shmtab>
    80006782:	cc8fa0ef          	jal	80000c4a <acquire>
        struct shm_segment *seg = &shmtab.segments[shmid];
        if (seg->valid) {
    80006786:	002a1793          	slli	a5,s4,0x2
    8000678a:	97d2                	add	a5,a5,s4
    8000678c:	078e                	slli	a5,a5,0x3
    8000678e:	0001f717          	auipc	a4,0x1f
    80006792:	6da70713          	addi	a4,a4,1754 # 80025e68 <shmtab>
    80006796:	97ba                	add	a5,a5,a4
    80006798:	4f9c                	lw	a5,24(a5)
    8000679a:	cb99                	beqz	a5,800067b0 <kshm_exit+0x8e>
          seg->refcount--;
    8000679c:	002a1793          	slli	a5,s4,0x2
    800067a0:	97d2                	add	a5,a5,s4
    800067a2:	078e                	slli	a5,a5,0x3
    800067a4:	973e                	add	a4,a4,a5
    800067a6:	5f1c                	lw	a5,56(a4)
    800067a8:	37fd                	addiw	a5,a5,-1
    800067aa:	df1c                	sw	a5,56(a4)
          if (seg->refcount <= 0) {
    800067ac:	00f05963          	blez	a5,800067be <kshm_exit+0x9c>
            seg->refcount = 0;
            if (frame)
              kfree(frame);
          }
        }
        release(&shmtab.lock);
    800067b0:	0001f517          	auipc	a0,0x1f
    800067b4:	6b850513          	addi	a0,a0,1720 # 80025e68 <shmtab>
    800067b8:	d1afa0ef          	jal	80000cd2 <release>
    800067bc:	bf69                	j	80006756 <kshm_exit+0x34>
            void *frame = seg->frame;
    800067be:	0001f697          	auipc	a3,0x1f
    800067c2:	6aa68693          	addi	a3,a3,1706 # 80025e68 <shmtab>
    800067c6:	002a1713          	slli	a4,s4,0x2
    800067ca:	014707b3          	add	a5,a4,s4
    800067ce:	078e                	slli	a5,a5,0x3
    800067d0:	97b6                	add	a5,a5,a3
    800067d2:	7b88                	ld	a0,48(a5)
            seg->valid = 0;
    800067d4:	0007ac23          	sw	zero,24(a5)
            seg->key = 0;
    800067d8:	0007ae23          	sw	zero,28(a5)
            seg->size = 0;
    800067dc:	0207b423          	sd	zero,40(a5)
            seg->frame = 0;
    800067e0:	0207b823          	sd	zero,48(a5)
            seg->refcount = 0;
    800067e4:	0207ac23          	sw	zero,56(a5)
            if (frame)
    800067e8:	d561                	beqz	a0,800067b0 <kshm_exit+0x8e>
              kfree(frame);
    800067ea:	a9efa0ef          	jal	80000a88 <kfree>
    800067ee:	b7c9                	j	800067b0 <kshm_exit+0x8e>
      }
    }
  }
}
    800067f0:	60a6                	ld	ra,72(sp)
    800067f2:	6406                	ld	s0,64(sp)
    800067f4:	74e2                	ld	s1,56(sp)
    800067f6:	7942                	ld	s2,48(sp)
    800067f8:	79a2                	ld	s3,40(sp)
    800067fa:	7a02                	ld	s4,32(sp)
    800067fc:	6ae2                	ld	s5,24(sp)
    800067fe:	6b42                	ld	s6,16(sp)
    80006800:	6ba2                	ld	s7,8(sp)
    80006802:	6161                	addi	sp,sp,80
    80006804:	8082                	ret
    80006806:	8082                	ret

0000000080006808 <klog_init>:

extern volatile int panicking;

void
klog_init(void)
{
    80006808:	1141                	addi	sp,sp,-16
    8000680a:	e406                	sd	ra,8(sp)
    8000680c:	e022                	sd	s0,0(sp)
    8000680e:	0800                	addi	s0,sp,16
  initlock(&klog_buf.lock, "klog");
    80006810:	00002597          	auipc	a1,0x2
    80006814:	f3058593          	addi	a1,a1,-208 # 80008740 <etext+0x740>
    80006818:	00020517          	auipc	a0,0x20
    8000681c:	10050513          	addi	a0,a0,256 # 80026918 <klog_buf>
    80006820:	baafa0ef          	jal	80000bca <initlock>
  initlock(&klog_copy_lock, "klog_copy");
    80006824:	00002597          	auipc	a1,0x2
    80006828:	f2458593          	addi	a1,a1,-220 # 80008748 <etext+0x748>
    8000682c:	00020517          	auipc	a0,0x20
    80006830:	8d450513          	addi	a0,a0,-1836 # 80026100 <klog_copy_lock>
    80006834:	b96fa0ef          	jal	80000bca <initlock>
  klog_buf.head = 0;
    80006838:	00021797          	auipc	a5,0x21
    8000683c:	8e07ac23          	sw	zero,-1800(a5) # 80027130 <klog_buf+0x818>
  for (int i = 0; i < KLOG_SIZE; i++)
    80006840:	00020797          	auipc	a5,0x20
    80006844:	0f078793          	addi	a5,a5,240 # 80026930 <klog_buf+0x18>
    80006848:	00021717          	auipc	a4,0x21
    8000684c:	8e870713          	addi	a4,a4,-1816 # 80027130 <klog_buf+0x818>
    klog_buf.buf[i] = 0;
    80006850:	00078023          	sb	zero,0(a5)
  for (int i = 0; i < KLOG_SIZE; i++)
    80006854:	0785                	addi	a5,a5,1
    80006856:	fee79de3          	bne	a5,a4,80006850 <klog_init+0x48>
}
    8000685a:	60a2                	ld	ra,8(sp)
    8000685c:	6402                	ld	s0,0(sp)
    8000685e:	0141                	addi	sp,sp,16
    80006860:	8082                	ret

0000000080006862 <klog_putc>:

void
klog_putc(char c)
{
    80006862:	1101                	addi	sp,sp,-32
    80006864:	ec06                	sd	ra,24(sp)
    80006866:	e822                	sd	s0,16(sp)
    80006868:	e426                	sd	s1,8(sp)
    8000686a:	1000                	addi	s0,sp,32
    8000686c:	84aa                	mv	s1,a0
  int need_lock = (panicking == 0);
    8000686e:	00005797          	auipc	a5,0x5
    80006872:	0c67a783          	lw	a5,198(a5) # 8000b934 <panicking>

  if (need_lock)
    80006876:	cb85                	beqz	a5,800068a6 <klog_putc+0x44>
    acquire(&klog_buf.lock);

  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006878:	00021697          	auipc	a3,0x21
    8000687c:	0a068693          	addi	a3,a3,160 # 80027918 <end+0x7e0>
    80006880:	8186a783          	lw	a5,-2024(a3)
    80006884:	7ff7f613          	andi	a2,a5,2047
    80006888:	00020717          	auipc	a4,0x20
    8000688c:	09070713          	addi	a4,a4,144 # 80026918 <klog_buf>
    80006890:	9732                	add	a4,a4,a2
    80006892:	00a70c23          	sb	a0,24(a4)
  klog_buf.head++;
    80006896:	2785                	addiw	a5,a5,1
    80006898:	80f6ac23          	sw	a5,-2024(a3)

  if (need_lock)
    release(&klog_buf.lock);
}
    8000689c:	60e2                	ld	ra,24(sp)
    8000689e:	6442                	ld	s0,16(sp)
    800068a0:	64a2                	ld	s1,8(sp)
    800068a2:	6105                	addi	sp,sp,32
    800068a4:	8082                	ret
    acquire(&klog_buf.lock);
    800068a6:	00020517          	auipc	a0,0x20
    800068aa:	07250513          	addi	a0,a0,114 # 80026918 <klog_buf>
    800068ae:	b9cfa0ef          	jal	80000c4a <acquire>
  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    800068b2:	00021697          	auipc	a3,0x21
    800068b6:	06668693          	addi	a3,a3,102 # 80027918 <end+0x7e0>
    800068ba:	8186a783          	lw	a5,-2024(a3)
    800068be:	7ff7f613          	andi	a2,a5,2047
    800068c2:	00020717          	auipc	a4,0x20
    800068c6:	05670713          	addi	a4,a4,86 # 80026918 <klog_buf>
    800068ca:	9732                	add	a4,a4,a2
    800068cc:	00970c23          	sb	s1,24(a4)
  klog_buf.head++;
    800068d0:	2785                	addiw	a5,a5,1
    800068d2:	80f6ac23          	sw	a5,-2024(a3)
    release(&klog_buf.lock);
    800068d6:	00020517          	auipc	a0,0x20
    800068da:	04250513          	addi	a0,a0,66 # 80026918 <klog_buf>
    800068de:	bf4fa0ef          	jal	80000cd2 <release>
}
    800068e2:	bf6d                	j	8000689c <klog_putc+0x3a>

00000000800068e4 <klog_read>:

int
klog_read(char *dst, int max_bytes)
{
  if (dst == 0 || max_bytes <= 0)
    800068e4:	c15d                	beqz	a0,8000698a <klog_read+0xa6>
{
    800068e6:	1101                	addi	sp,sp,-32
    800068e8:	ec06                	sd	ra,24(sp)
    800068ea:	e822                	sd	s0,16(sp)
    800068ec:	e426                	sd	s1,8(sp)
    800068ee:	e04a                	sd	s2,0(sp)
    800068f0:	1000                	addi	s0,sp,32
    800068f2:	84aa                	mv	s1,a0
    800068f4:	892e                	mv	s2,a1
  if (dst == 0 || max_bytes <= 0)
    800068f6:	08b05863          	blez	a1,80006986 <klog_read+0xa2>
    return -1;

  acquire(&klog_buf.lock);
    800068fa:	00020517          	auipc	a0,0x20
    800068fe:	01e50513          	addi	a0,a0,30 # 80026918 <klog_buf>
    80006902:	b48fa0ef          	jal	80000c4a <acquire>

  uint total = klog_buf.head;
    80006906:	00021697          	auipc	a3,0x21
    8000690a:	82a6a683          	lw	a3,-2006(a3) # 80027130 <klog_buf+0x818>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;

  if (available == 0) {
    8000690e:	c6a5                	beqz	a3,80006976 <klog_read+0x92>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;
    80006910:	87b6                	mv	a5,a3
    80006912:	6705                	lui	a4,0x1
    80006914:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80006918:	00d77563          	bgeu	a4,a3,80006922 <klog_read+0x3e>
    8000691c:	6785                	lui	a5,0x1
    8000691e:	8007879b          	addiw	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    release(&klog_buf.lock);
    return 0;
  }

  uint n = (available < (uint)max_bytes) ? available : (uint)max_bytes;
    80006922:	863e                	mv	a2,a5
    80006924:	2781                	sext.w	a5,a5
    80006926:	00f97363          	bgeu	s2,a5,8000692c <klog_read+0x48>
    8000692a:	864a                	mv	a2,s2
    8000692c:	0006091b          	sext.w	s2,a2
  uint start = total - n;
    80006930:	9e91                	subw	a3,a3,a2

  for (uint i = 0; i < n; i++) {
    80006932:	1602                	slli	a2,a2,0x20
    80006934:	9201                	srli	a2,a2,0x20
    80006936:	9626                	add	a2,a2,s1
  uint start = total - n;
    80006938:	8726                	mv	a4,s1
    dst[i] = klog_buf.buf[(start + i) % KLOG_SIZE];
    8000693a:	00020597          	auipc	a1,0x20
    8000693e:	fde58593          	addi	a1,a1,-34 # 80026918 <klog_buf>
    80006942:	9e85                	subw	a3,a3,s1
    80006944:	00e687bb          	addw	a5,a3,a4
    80006948:	7ff7f793          	andi	a5,a5,2047
    8000694c:	97ae                	add	a5,a5,a1
    8000694e:	0187c783          	lbu	a5,24(a5)
    80006952:	00f70023          	sb	a5,0(a4)
  for (uint i = 0; i < n; i++) {
    80006956:	0705                	addi	a4,a4,1
    80006958:	fec716e3          	bne	a4,a2,80006944 <klog_read+0x60>
  }

  release(&klog_buf.lock);
    8000695c:	00020517          	auipc	a0,0x20
    80006960:	fbc50513          	addi	a0,a0,-68 # 80026918 <klog_buf>
    80006964:	b6efa0ef          	jal	80000cd2 <release>
  return n;
    80006968:	854a                	mv	a0,s2
}
    8000696a:	60e2                	ld	ra,24(sp)
    8000696c:	6442                	ld	s0,16(sp)
    8000696e:	64a2                	ld	s1,8(sp)
    80006970:	6902                	ld	s2,0(sp)
    80006972:	6105                	addi	sp,sp,32
    80006974:	8082                	ret
    release(&klog_buf.lock);
    80006976:	00020517          	auipc	a0,0x20
    8000697a:	fa250513          	addi	a0,a0,-94 # 80026918 <klog_buf>
    8000697e:	b54fa0ef          	jal	80000cd2 <release>
    return 0;
    80006982:	4501                	li	a0,0
    80006984:	b7dd                	j	8000696a <klog_read+0x86>
    return -1;
    80006986:	557d                	li	a0,-1
    80006988:	b7cd                	j	8000696a <klog_read+0x86>
    8000698a:	557d                	li	a0,-1
}
    8000698c:	8082                	ret

000000008000698e <klog_to_user>:

int
klog_to_user(uint64 ubuf, int max_bytes)
{
    8000698e:	1101                	addi	sp,sp,-32
    80006990:	ec06                	sd	ra,24(sp)
    80006992:	e822                	sd	s0,16(sp)
    80006994:	e426                	sd	s1,8(sp)
    80006996:	1000                	addi	s0,sp,32
  if (ubuf == 0 || ubuf >= MAXVA || max_bytes <= 0)
    80006998:	fff50713          	addi	a4,a0,-1
    8000699c:	57fd                	li	a5,-1
    8000699e:	83e9                	srli	a5,a5,0x1a
    800069a0:	08f77d63          	bgeu	a4,a5,80006a3a <klog_to_user+0xac>
    800069a4:	e04a                	sd	s2,0(sp)
    800069a6:	892a                	mv	s2,a0
    800069a8:	84ae                	mv	s1,a1
    800069aa:	08b05763          	blez	a1,80006a38 <klog_to_user+0xaa>
    return -1;

  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;

  acquire(&klog_copy_lock);
    800069ae:	0001f517          	auipc	a0,0x1f
    800069b2:	75250513          	addi	a0,a0,1874 # 80026100 <klog_copy_lock>
    800069b6:	a94fa0ef          	jal	80000c4a <acquire>
  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;
    800069ba:	85a6                	mv	a1,s1
    800069bc:	6785                	lui	a5,0x1
    800069be:	80078793          	addi	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    800069c2:	0097d563          	bge	a5,s1,800069cc <klog_to_user+0x3e>
    800069c6:	6585                	lui	a1,0x1
    800069c8:	8005859b          	addiw	a1,a1,-2048 # 800 <_entry-0x7ffff800>
  int n = klog_read(klog_copy_buf, req);
    800069cc:	2581                	sext.w	a1,a1
    800069ce:	0001f517          	auipc	a0,0x1f
    800069d2:	74a50513          	addi	a0,a0,1866 # 80026118 <klog_copy_buf>
    800069d6:	f0fff0ef          	jal	800068e4 <klog_read>
    800069da:	84aa                	mv	s1,a0
  if (n < 0) {
    800069dc:	02054c63          	bltz	a0,80006a14 <klog_to_user+0x86>
    release(&klog_copy_lock);
    return -1;
  }

  if (n > 0) {
    800069e0:	00a05d63          	blez	a0,800069fa <klog_to_user+0x6c>
    if (either_copyout(1, ubuf, klog_copy_buf, n) < 0) {
    800069e4:	86aa                	mv	a3,a0
    800069e6:	0001f617          	auipc	a2,0x1f
    800069ea:	73260613          	addi	a2,a2,1842 # 80026118 <klog_copy_buf>
    800069ee:	85ca                	mv	a1,s2
    800069f0:	4505                	li	a0,1
    800069f2:	99dfb0ef          	jal	8000238e <either_copyout>
    800069f6:	02054863          	bltz	a0,80006a26 <klog_to_user+0x98>
      release(&klog_copy_lock);
      return -1;
    }
  }

  release(&klog_copy_lock);
    800069fa:	0001f517          	auipc	a0,0x1f
    800069fe:	70650513          	addi	a0,a0,1798 # 80026100 <klog_copy_lock>
    80006a02:	ad0fa0ef          	jal	80000cd2 <release>
  return n;
    80006a06:	6902                	ld	s2,0(sp)
}
    80006a08:	8526                	mv	a0,s1
    80006a0a:	60e2                	ld	ra,24(sp)
    80006a0c:	6442                	ld	s0,16(sp)
    80006a0e:	64a2                	ld	s1,8(sp)
    80006a10:	6105                	addi	sp,sp,32
    80006a12:	8082                	ret
    release(&klog_copy_lock);
    80006a14:	0001f517          	auipc	a0,0x1f
    80006a18:	6ec50513          	addi	a0,a0,1772 # 80026100 <klog_copy_lock>
    80006a1c:	ab6fa0ef          	jal	80000cd2 <release>
    return -1;
    80006a20:	54fd                	li	s1,-1
    80006a22:	6902                	ld	s2,0(sp)
    80006a24:	b7d5                	j	80006a08 <klog_to_user+0x7a>
      release(&klog_copy_lock);
    80006a26:	0001f517          	auipc	a0,0x1f
    80006a2a:	6da50513          	addi	a0,a0,1754 # 80026100 <klog_copy_lock>
    80006a2e:	aa4fa0ef          	jal	80000cd2 <release>
      return -1;
    80006a32:	54fd                	li	s1,-1
    80006a34:	6902                	ld	s2,0(sp)
    80006a36:	bfc9                	j	80006a08 <klog_to_user+0x7a>
    80006a38:	6902                	ld	s2,0(sp)
    return -1;
    80006a3a:	54fd                	li	s1,-1
    80006a3c:	b7f1                	j	80006a08 <klog_to_user+0x7a>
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
