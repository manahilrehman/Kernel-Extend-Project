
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
    80000004:	82813103          	ld	sp,-2008(sp) # 8000b828 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd79b7>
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
    8000011c:	2ba020ef          	jal	800023d6 <either_copyin>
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
    80000198:	6dc50513          	addi	a0,a0,1756 # 80013870 <cons>
    8000019c:	2af000ef          	jal	80000c4a <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00013497          	auipc	s1,0x13
    800001a4:	6d048493          	addi	s1,s1,1744 # 80013870 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00013917          	auipc	s2,0x13
    800001ac:	76090913          	addi	s2,s2,1888 # 80013908 <cons+0x98>
  while (n > 0) {
    800001b0:	0d305263          	blez	s3,80000274 <consoleread+0xfc>
    while (cons.r == cons.w) {
    800001b4:	0984a783          	lw	a5,152(s1)
    800001b8:	09c4a703          	lw	a4,156(s1)
    800001bc:	0af71763          	bne	a4,a5,8000026a <consoleread+0xf2>
      if (killed(myproc())) {
    800001c0:	7b2010ef          	jal	80001972 <myproc>
    800001c4:	092020ef          	jal	80002256 <killed>
    800001c8:	e925                	bnez	a0,80000238 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    800001ca:	854a                	mv	a0,s2
    800001cc:	611010ef          	jal	80001fdc <sleep_prepare>
      release(&cons.lock);
    800001d0:	8526                	mv	a0,s1
    800001d2:	301000ef          	jal	80000cd2 <release>
      sleep();
    800001d6:	643010ef          	jal	80002018 <sleep>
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
    800001f2:	68270713          	addi	a4,a4,1666 # 80013870 <cons>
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
    80000220:	16a020ef          	jal	8000238a <either_copyout>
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
    8000023c:	63850513          	addi	a0,a0,1592 # 80013870 <cons>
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
    80000262:	6af72523          	sw	a5,1706(a4) # 80013908 <cons+0x98>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00013517          	auipc	a0,0x13
    80000278:	5fc50513          	addi	a0,a0,1532 # 80013870 <cons>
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
    800002cc:	5a850513          	addi	a0,a0,1448 # 80013870 <cons>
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
    800002ea:	138020ef          	jal	80002422 <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ee:	00013517          	auipc	a0,0x13
    800002f2:	58250513          	addi	a0,a0,1410 # 80013870 <cons>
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
    80000310:	56470713          	addi	a4,a4,1380 # 80013870 <cons>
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
    80000336:	53e70713          	addi	a4,a4,1342 # 80013870 <cons>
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
    80000360:	5ac72703          	lw	a4,1452(a4) # 80013908 <cons+0x98>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00013717          	auipc	a4,0x13
    80000376:	4fe70713          	addi	a4,a4,1278 # 80013870 <cons>
    8000037a:	0a072783          	lw	a5,160(a4)
    8000037e:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00013497          	auipc	s1,0x13
    80000386:	4ee48493          	addi	s1,s1,1262 # 80013870 <cons>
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
    800003c8:	4ac70713          	addi	a4,a4,1196 # 80013870 <cons>
    800003cc:	0a072783          	lw	a5,160(a4)
    800003d0:	09c72703          	lw	a4,156(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00013717          	auipc	a4,0x13
    800003de:	52f72b23          	sw	a5,1334(a4) # 80013910 <cons+0xa0>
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
    800003fc:	47878793          	addi	a5,a5,1144 # 80013870 <cons>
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
    8000041e:	4ec7a923          	sw	a2,1266(a5) # 8001390c <cons+0x9c>
        wakeup(&cons.r);
    80000422:	00013517          	auipc	a0,0x13
    80000426:	4e650513          	addi	a0,a0,1254 # 80013908 <cons+0x98>
    8000042a:	41f010ef          	jal	80002048 <wakeup>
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
    80000444:	43050513          	addi	a0,a0,1072 # 80013870 <cons>
    80000448:	782000ef          	jal	80000bca <initlock>

  uartinit();
    8000044c:	46a000ef          	jal	800008b6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00024797          	auipc	a5,0x24
    80000454:	59078793          	addi	a5,a5,1424 # 800249e0 <devsw>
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
    80000488:	18a060ef          	jal	80006612 <klog_putc>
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
    8000054e:	2fa7a783          	lw	a5,762(a5) # 8000b844 <panicking>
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
    80000594:	38850513          	addi	a0,a0,904 # 80013918 <pr>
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
    80000790:	0b87a783          	lw	a5,184(a5) # 8000b844 <panicking>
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
    800007ba:	16250513          	addi	a0,a0,354 # 80013918 <pr>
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
    8000086a:	fc97af23          	sw	s1,-34(a5) # 8000b844 <panicking>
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
    8000088c:	fa97ac23          	sw	s1,-72(a5) # 8000b840 <panicked>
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
    800008a6:	07650513          	addi	a0,a0,118 # 80013918 <pr>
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
    800008fc:	03850513          	addi	a0,a0,56 # 80013930 <tx_lock>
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
    80000920:	01450513          	addi	a0,a0,20 # 80013930 <tx_lock>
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
    8000093e:	f1290913          	addi	s2,s2,-238 # 8000b84c <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000942:	0000b997          	auipc	s3,0xb
    80000946:	f0698993          	addi	s3,s3,-250 # 8000b848 <tx_chan>
      release(&tx_lock);
    8000094a:	00013497          	auipc	s1,0x13
    8000094e:	fe648493          	addi	s1,s1,-26 # 80013930 <tx_lock>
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
    8000095c:	680010ef          	jal	80001fdc <sleep_prepare>
      release(&tx_lock);
    80000960:	8526                	mv	a0,s1
    80000962:	370000ef          	jal	80000cd2 <release>
      sleep();
    80000966:	6b2010ef          	jal	80002018 <sleep>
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
    8000099e:	f9650513          	addi	a0,a0,-106 # 80013930 <tx_lock>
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
    800009c2:	e867a783          	lw	a5,-378(a5) # 8000b844 <panicking>
    800009c6:	cf95                	beqz	a5,80000a02 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009c8:	0000b797          	auipc	a5,0xb
    800009cc:	e787a783          	lw	a5,-392(a5) # 8000b840 <panicked>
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
    800009f2:	e567a783          	lw	a5,-426(a5) # 8000b844 <panicking>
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
    80000a28:	f0c50513          	addi	a0,a0,-244 # 80013930 <tx_lock>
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
    80000a42:	ef250513          	addi	a0,a0,-270 # 80013930 <tx_lock>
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
    80000a6a:	de07a323          	sw	zero,-538(a5) # 8000b84c <tx_busy>
    wakeup(&tx_chan);
    80000a6e:	0000b517          	auipc	a0,0xb
    80000a72:	dda50513          	addi	a0,a0,-550 # 8000b848 <tx_chan>
    80000a76:	5d2010ef          	jal	80002048 <wakeup>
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
    80000a98:	3b478793          	addi	a5,a5,948 # 80026e48 <end>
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
    80000ac2:	e8a90913          	addi	s2,s2,-374 # 80013948 <kmem>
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
    80000b50:	dfc50513          	addi	a0,a0,-516 # 80013948 <kmem>
    80000b54:	076000ef          	jal	80000bca <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b58:	45c5                	li	a1,17
    80000b5a:	05ee                	slli	a1,a1,0x1b
    80000b5c:	00026517          	auipc	a0,0x26
    80000b60:	2ec50513          	addi	a0,a0,748 # 80026e48 <end>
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
    80000b7e:	dce50513          	addi	a0,a0,-562 # 80013948 <kmem>
    80000b82:	0c8000ef          	jal	80000c4a <acquire>
  r = kmem.freelist;
    80000b86:	00013497          	auipc	s1,0x13
    80000b8a:	dda4b483          	ld	s1,-550(s1) # 80013960 <kmem+0x18>
  if (r)
    80000b8e:	c49d                	beqz	s1,80000bbc <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b90:	609c                	ld	a5,0(s1)
    80000b92:	00013717          	auipc	a4,0x13
    80000b96:	dcf73723          	sd	a5,-562(a4) # 80013960 <kmem+0x18>
  release(&kmem.lock);
    80000b9a:	00013517          	auipc	a0,0x13
    80000b9e:	dae50513          	addi	a0,a0,-594 # 80013948 <kmem>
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
    80000bc0:	d8c50513          	addi	a0,a0,-628 # 80013948 <kmem>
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
    80000bfa:	559000ef          	jal	80001952 <mycpu>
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
    80000c20:	533000ef          	jal	80001952 <mycpu>
    80000c24:	5d3c                	lw	a5,120(a0)
    80000c26:	cb99                	beqz	a5,80000c3c <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c28:	52b000ef          	jal	80001952 <mycpu>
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
    80000c3c:	517000ef          	jal	80001952 <mycpu>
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
    80000c6e:	4e5000ef          	jal	80001952 <mycpu>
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
    80000c92:	4c1000ef          	jal	80001952 <mycpu>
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
    80000ec8:	277000ef          	jal	8000193e <cpuid>
    shminit();          // shared memory table
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000ecc:	0000b717          	auipc	a4,0xb
    80000ed0:	98470713          	addi	a4,a4,-1660 # 8000b850 <started>
  if (cpuid() == 0) {
    80000ed4:	c51d                	beqz	a0,80000f02 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000ed6:	431c                	lw	a5,0(a4)
    80000ed8:	0230000f          	fence	r,rw
    80000edc:	2781                	sext.w	a5,a5
    80000ede:	dfe5                	beqz	a5,80000ed6 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000ee0:	25f000ef          	jal	8000193e <cpuid>
    80000ee4:	85aa                	mv	a1,a0
    80000ee6:	00007517          	auipc	a0,0x7
    80000eea:	1b250513          	addi	a0,a0,434 # 80008098 <etext+0x98>
    80000eee:	e3eff0ef          	jal	8000052c <printk>
    kvminithart();  // turn on paging
    80000ef2:	08a000ef          	jal	80000f7c <kvminithart>
    trapinithart(); // install kernel trap vector
    80000ef6:	041010ef          	jal	80002736 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000efa:	46f040ef          	jal	80005b68 <plicinithart>
  }

  scheduler();
    80000efe:	711000ef          	jal	80001e0e <scheduler>
    consoleinit();
    80000f02:	d2eff0ef          	jal	80000430 <consoleinit>
    klog_init();
    80000f06:	6b2050ef          	jal	800065b8 <klog_init>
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
    80000f3e:	14b000ef          	jal	80001888 <procinit>
    trapinit();         // trap vectors
    80000f42:	7d0010ef          	jal	80002712 <trapinit>
    trapinithart();     // install kernel trap vector
    80000f46:	7f0010ef          	jal	80002736 <trapinithart>
    plicinit();         // set up interrupt controller
    80000f4a:	405040ef          	jal	80005b4e <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000f4e:	41b040ef          	jal	80005b68 <plicinithart>
    binit();            // buffer cache
    80000f52:	77d010ef          	jal	80002ece <binit>
    iinit();            // inode table
    80000f56:	4ce020ef          	jal	80003424 <iinit>
    fileinit();         // file table
    80000f5a:	4fc030ef          	jal	80004456 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f5e:	501040ef          	jal	80005c5e <virtio_disk_init>
    shminit();          // shared memory table
    80000f62:	1a4050ef          	jal	80006106 <shminit>
    userinit();         // first user process
    80000f66:	4fd000ef          	jal	80001c62 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000f6a:	0000b797          	auipc	a5,0xb
    80000f6e:	8e678793          	addi	a5,a5,-1818 # 8000b850 <started>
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
    80000f8c:	8d07b783          	ld	a5,-1840(a5) # 8000b858 <kernel_pagetable>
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
    80001218:	64a7b223          	sd	a0,1604(a5) # 8000b858 <kernel_pagetable>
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
    8000174e:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffd81b8>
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
    80001802:	59a48493          	addi	s1,s1,1434 # 80013d98 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80001806:	8c26                	mv	s8,s1
    80001808:	0008c7b7          	lui	a5,0x8c
    8000180c:	13578793          	addi	a5,a5,309 # 8c135 <_entry-0x7ff73ecb>
    80001810:	07b2                	slli	a5,a5,0xc
    80001812:	21d78793          	addi	a5,a5,541
    80001816:	21cfb937          	lui	s2,0x21cfb
    8000181a:	2b790913          	addi	s2,s2,695 # 21cfb2b7 <_entry-0x5e304d49>
    8000181e:	1902                	slli	s2,s2,0x20
    80001820:	993e                	add	s2,s2,a5
    80001822:	040009b7          	lui	s3,0x4000
    80001826:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001828:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000182a:	4b99                	li	s7,6
    8000182c:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    8000182e:	00019a97          	auipc	s5,0x19
    80001832:	f6aa8a93          	addi	s5,s5,-150 # 8001a798 <tickslock>
    char *pa = kalloc();
    80001836:	b3aff0ef          	jal	80000b70 <kalloc>
    8000183a:	862a                	mv	a2,a0
    if (pa == 0)
    8000183c:	c121                	beqz	a0,8000187c <proc_mapstacks+0x98>
    uint64 va = KSTACK((int)(p - proc));
    8000183e:	418485b3          	sub	a1,s1,s8
    80001842:	858d                	srai	a1,a1,0x3
    80001844:	032585b3          	mul	a1,a1,s2
    80001848:	05b6                	slli	a1,a1,0xd
    8000184a:	6789                	lui	a5,0x2
    8000184c:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000184e:	875e                	mv	a4,s7
    80001850:	86da                	mv	a3,s6
    80001852:	40b985b3          	sub	a1,s3,a1
    80001856:	8552                	mv	a0,s4
    80001858:	8dbff0ef          	jal	80001132 <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000185c:	1a848493          	addi	s1,s1,424
    80001860:	fd549be3          	bne	s1,s5,80001836 <proc_mapstacks+0x52>
  }
}
    80001864:	60a6                	ld	ra,72(sp)
    80001866:	6406                	ld	s0,64(sp)
    80001868:	74e2                	ld	s1,56(sp)
    8000186a:	7942                	ld	s2,48(sp)
    8000186c:	79a2                	ld	s3,40(sp)
    8000186e:	7a02                	ld	s4,32(sp)
    80001870:	6ae2                	ld	s5,24(sp)
    80001872:	6b42                	ld	s6,16(sp)
    80001874:	6ba2                	ld	s7,8(sp)
    80001876:	6c02                	ld	s8,0(sp)
    80001878:	6161                	addi	sp,sp,80
    8000187a:	8082                	ret
      panic("kalloc");
    8000187c:	00007517          	auipc	a0,0x7
    80001880:	8dc50513          	addi	a0,a0,-1828 # 80008158 <etext+0x158>
    80001884:	fd3fe0ef          	jal	80000856 <panic>

0000000080001888 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001888:	7139                	addi	sp,sp,-64
    8000188a:	fc06                	sd	ra,56(sp)
    8000188c:	f822                	sd	s0,48(sp)
    8000188e:	f426                	sd	s1,40(sp)
    80001890:	f04a                	sd	s2,32(sp)
    80001892:	ec4e                	sd	s3,24(sp)
    80001894:	e852                	sd	s4,16(sp)
    80001896:	e456                	sd	s5,8(sp)
    80001898:	e05a                	sd	s6,0(sp)
    8000189a:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    8000189c:	00007597          	auipc	a1,0x7
    800018a0:	8c458593          	addi	a1,a1,-1852 # 80008160 <etext+0x160>
    800018a4:	00012517          	auipc	a0,0x12
    800018a8:	0c450513          	addi	a0,a0,196 # 80013968 <pid_lock>
    800018ac:	b1eff0ef          	jal	80000bca <initlock>
  initlock(&wait_lock, "wait_lock");
    800018b0:	00007597          	auipc	a1,0x7
    800018b4:	8b858593          	addi	a1,a1,-1864 # 80008168 <etext+0x168>
    800018b8:	00012517          	auipc	a0,0x12
    800018bc:	0c850513          	addi	a0,a0,200 # 80013980 <wait_lock>
    800018c0:	b0aff0ef          	jal	80000bca <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    800018c4:	00012497          	auipc	s1,0x12
    800018c8:	4d448493          	addi	s1,s1,1236 # 80013d98 <proc>
    initlock(&p->lock, "proc");
    800018cc:	00007b17          	auipc	s6,0x7
    800018d0:	8acb0b13          	addi	s6,s6,-1876 # 80008178 <etext+0x178>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    800018d4:	8aa6                	mv	s5,s1
    800018d6:	0008c7b7          	lui	a5,0x8c
    800018da:	13578793          	addi	a5,a5,309 # 8c135 <_entry-0x7ff73ecb>
    800018de:	07b2                	slli	a5,a5,0xc
    800018e0:	21d78793          	addi	a5,a5,541
    800018e4:	21cfb937          	lui	s2,0x21cfb
    800018e8:	2b790913          	addi	s2,s2,695 # 21cfb2b7 <_entry-0x5e304d49>
    800018ec:	1902                	slli	s2,s2,0x20
    800018ee:	993e                	add	s2,s2,a5
    800018f0:	040009b7          	lui	s3,0x4000
    800018f4:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800018f6:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    800018f8:	00019a17          	auipc	s4,0x19
    800018fc:	ea0a0a13          	addi	s4,s4,-352 # 8001a798 <tickslock>
    initlock(&p->lock, "proc");
    80001900:	85da                	mv	a1,s6
    80001902:	8526                	mv	a0,s1
    80001904:	ac6ff0ef          	jal	80000bca <initlock>
    p->state = UNUSED;
    80001908:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    8000190c:	415487b3          	sub	a5,s1,s5
    80001910:	878d                	srai	a5,a5,0x3
    80001912:	032787b3          	mul	a5,a5,s2
    80001916:	07b6                	slli	a5,a5,0xd
    80001918:	6709                	lui	a4,0x2
    8000191a:	9fb9                	addw	a5,a5,a4
    8000191c:	40f987b3          	sub	a5,s3,a5
    80001920:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    80001922:	1a848493          	addi	s1,s1,424
    80001926:	fd449de3          	bne	s1,s4,80001900 <procinit+0x78>
  }
}
    8000192a:	70e2                	ld	ra,56(sp)
    8000192c:	7442                	ld	s0,48(sp)
    8000192e:	74a2                	ld	s1,40(sp)
    80001930:	7902                	ld	s2,32(sp)
    80001932:	69e2                	ld	s3,24(sp)
    80001934:	6a42                	ld	s4,16(sp)
    80001936:	6aa2                	ld	s5,8(sp)
    80001938:	6b02                	ld	s6,0(sp)
    8000193a:	6121                	addi	sp,sp,64
    8000193c:	8082                	ret

000000008000193e <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    8000193e:	1141                	addi	sp,sp,-16
    80001940:	e406                	sd	ra,8(sp)
    80001942:	e022                	sd	s0,0(sp)
    80001944:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    80001946:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001948:	2501                	sext.w	a0,a0
    8000194a:	60a2                	ld	ra,8(sp)
    8000194c:	6402                	ld	s0,0(sp)
    8000194e:	0141                	addi	sp,sp,16
    80001950:	8082                	ret

0000000080001952 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    80001952:	1141                	addi	sp,sp,-16
    80001954:	e406                	sd	ra,8(sp)
    80001956:	e022                	sd	s0,0(sp)
    80001958:	0800                	addi	s0,sp,16
    8000195a:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    8000195c:	2781                	sext.w	a5,a5
    8000195e:	079e                	slli	a5,a5,0x7
  return c;
}
    80001960:	00012517          	auipc	a0,0x12
    80001964:	03850513          	addi	a0,a0,56 # 80013998 <cpus>
    80001968:	953e                	add	a0,a0,a5
    8000196a:	60a2                	ld	ra,8(sp)
    8000196c:	6402                	ld	s0,0(sp)
    8000196e:	0141                	addi	sp,sp,16
    80001970:	8082                	ret

0000000080001972 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    80001972:	1101                	addi	sp,sp,-32
    80001974:	ec06                	sd	ra,24(sp)
    80001976:	e822                	sd	s0,16(sp)
    80001978:	e426                	sd	s1,8(sp)
    8000197a:	1000                	addi	s0,sp,32
  push_off();
    8000197c:	a94ff0ef          	jal	80000c10 <push_off>
    80001980:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001982:	2781                	sext.w	a5,a5
    80001984:	079e                	slli	a5,a5,0x7
    80001986:	00012717          	auipc	a4,0x12
    8000198a:	fe270713          	addi	a4,a4,-30 # 80013968 <pid_lock>
    8000198e:	97ba                	add	a5,a5,a4
    80001990:	7b9c                	ld	a5,48(a5)
    80001992:	84be                	mv	s1,a5
  pop_off();
    80001994:	af6ff0ef          	jal	80000c8a <pop_off>
  return p;
}
    80001998:	8526                	mv	a0,s1
    8000199a:	60e2                	ld	ra,24(sp)
    8000199c:	6442                	ld	s0,16(sp)
    8000199e:	64a2                	ld	s1,8(sp)
    800019a0:	6105                	addi	sp,sp,32
    800019a2:	8082                	ret

00000000800019a4 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    800019a4:	7179                	addi	sp,sp,-48
    800019a6:	f406                	sd	ra,40(sp)
    800019a8:	f022                	sd	s0,32(sp)
    800019aa:	ec26                	sd	s1,24(sp)
    800019ac:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    800019ae:	fc5ff0ef          	jal	80001972 <myproc>
    800019b2:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    800019b4:	b1eff0ef          	jal	80000cd2 <release>

  if (first) {
    800019b8:	0000a797          	auipc	a5,0xa
    800019bc:	e587a783          	lw	a5,-424(a5) # 8000b810 <first.1>
    800019c0:	cf85                	beqz	a5,800019f8 <forkret+0x54>
    first = 0;
    800019c2:	0000a797          	auipc	a5,0xa
    800019c6:	e407a723          	sw	zero,-434(a5) # 8000b810 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    800019ca:	4505                	li	a0,1
    800019cc:	75d010ef          	jal	80003928 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    800019d0:	00006797          	auipc	a5,0x6
    800019d4:	7b078793          	addi	a5,a5,1968 # 80008180 <etext+0x180>
    800019d8:	fcf43823          	sd	a5,-48(s0)
    800019dc:	fc043c23          	sd	zero,-40(s0)
    800019e0:	fd040593          	addi	a1,s0,-48
    800019e4:	853e                	mv	a0,a5
    800019e6:	2e8030ef          	jal	80004cce <kexec>
    800019ea:	6cbc                	ld	a5,88(s1)
    800019ec:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    800019ee:	6cbc                	ld	a5,88(s1)
    800019f0:	7bb8                	ld	a4,112(a5)
    800019f2:	57fd                	li	a5,-1
    800019f4:	02f70d63          	beq	a4,a5,80001a2e <forkret+0x8a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    800019f8:	55b000ef          	jal	80002752 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800019fc:	68a8                	ld	a0,80(s1)
    800019fe:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001a00:	04000737          	lui	a4,0x4000
    80001a04:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001a06:	0732                	slli	a4,a4,0xc
    80001a08:	00005797          	auipc	a5,0x5
    80001a0c:	69478793          	addi	a5,a5,1684 # 8000709c <userret>
    80001a10:	00005697          	auipc	a3,0x5
    80001a14:	5f068693          	addi	a3,a3,1520 # 80007000 <_trampoline>
    80001a18:	8f95                	sub	a5,a5,a3
    80001a1a:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001a1c:	577d                	li	a4,-1
    80001a1e:	177e                	slli	a4,a4,0x3f
    80001a20:	8d59                	or	a0,a0,a4
    80001a22:	9782                	jalr	a5
}
    80001a24:	70a2                	ld	ra,40(sp)
    80001a26:	7402                	ld	s0,32(sp)
    80001a28:	64e2                	ld	s1,24(sp)
    80001a2a:	6145                	addi	sp,sp,48
    80001a2c:	8082                	ret
      panic("exec");
    80001a2e:	00006517          	auipc	a0,0x6
    80001a32:	75a50513          	addi	a0,a0,1882 # 80008188 <etext+0x188>
    80001a36:	e21fe0ef          	jal	80000856 <panic>

0000000080001a3a <allocpid>:
{
    80001a3a:	1101                	addi	sp,sp,-32
    80001a3c:	ec06                	sd	ra,24(sp)
    80001a3e:	e822                	sd	s0,16(sp)
    80001a40:	e426                	sd	s1,8(sp)
    80001a42:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001a44:	00012517          	auipc	a0,0x12
    80001a48:	f2450513          	addi	a0,a0,-220 # 80013968 <pid_lock>
    80001a4c:	9feff0ef          	jal	80000c4a <acquire>
  pid = nextpid;
    80001a50:	0000a797          	auipc	a5,0xa
    80001a54:	dc478793          	addi	a5,a5,-572 # 8000b814 <nextpid>
    80001a58:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001a5a:	0014871b          	addiw	a4,s1,1
    80001a5e:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001a60:	00012517          	auipc	a0,0x12
    80001a64:	f0850513          	addi	a0,a0,-248 # 80013968 <pid_lock>
    80001a68:	a6aff0ef          	jal	80000cd2 <release>
}
    80001a6c:	8526                	mv	a0,s1
    80001a6e:	60e2                	ld	ra,24(sp)
    80001a70:	6442                	ld	s0,16(sp)
    80001a72:	64a2                	ld	s1,8(sp)
    80001a74:	6105                	addi	sp,sp,32
    80001a76:	8082                	ret

0000000080001a78 <proc_pagetable>:
{
    80001a78:	1101                	addi	sp,sp,-32
    80001a7a:	ec06                	sd	ra,24(sp)
    80001a7c:	e822                	sd	s0,16(sp)
    80001a7e:	e426                	sd	s1,8(sp)
    80001a80:	e04a                	sd	s2,0(sp)
    80001a82:	1000                	addi	s0,sp,32
    80001a84:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001a86:	f9eff0ef          	jal	80001224 <uvmcreate>
    80001a8a:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001a8c:	cd05                	beqz	a0,80001ac4 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001a8e:	4729                	li	a4,10
    80001a90:	00005697          	auipc	a3,0x5
    80001a94:	57068693          	addi	a3,a3,1392 # 80007000 <_trampoline>
    80001a98:	6605                	lui	a2,0x1
    80001a9a:	040005b7          	lui	a1,0x4000
    80001a9e:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001aa0:	05b2                	slli	a1,a1,0xc
    80001aa2:	ddaff0ef          	jal	8000107c <mappages>
    80001aa6:	02054663          	bltz	a0,80001ad2 <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001aaa:	4719                	li	a4,6
    80001aac:	05893683          	ld	a3,88(s2)
    80001ab0:	6605                	lui	a2,0x1
    80001ab2:	020005b7          	lui	a1,0x2000
    80001ab6:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001ab8:	05b6                	slli	a1,a1,0xd
    80001aba:	8526                	mv	a0,s1
    80001abc:	dc0ff0ef          	jal	8000107c <mappages>
    80001ac0:	00054f63          	bltz	a0,80001ade <proc_pagetable+0x66>
}
    80001ac4:	8526                	mv	a0,s1
    80001ac6:	60e2                	ld	ra,24(sp)
    80001ac8:	6442                	ld	s0,16(sp)
    80001aca:	64a2                	ld	s1,8(sp)
    80001acc:	6902                	ld	s2,0(sp)
    80001ace:	6105                	addi	sp,sp,32
    80001ad0:	8082                	ret
    uvmfree(pagetable, 0);
    80001ad2:	4581                	li	a1,0
    80001ad4:	8526                	mv	a0,s1
    80001ad6:	949ff0ef          	jal	8000141e <uvmfree>
    return 0;
    80001ada:	4481                	li	s1,0
    80001adc:	b7e5                	j	80001ac4 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001ade:	4681                	li	a3,0
    80001ae0:	4605                	li	a2,1
    80001ae2:	040005b7          	lui	a1,0x4000
    80001ae6:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ae8:	05b2                	slli	a1,a1,0xc
    80001aea:	8526                	mv	a0,s1
    80001aec:	f5eff0ef          	jal	8000124a <uvmunmap>
    uvmfree(pagetable, 0);
    80001af0:	4581                	li	a1,0
    80001af2:	8526                	mv	a0,s1
    80001af4:	92bff0ef          	jal	8000141e <uvmfree>
    return 0;
    80001af8:	4481                	li	s1,0
    80001afa:	b7e9                	j	80001ac4 <proc_pagetable+0x4c>

0000000080001afc <proc_freepagetable>:
{
    80001afc:	1101                	addi	sp,sp,-32
    80001afe:	ec06                	sd	ra,24(sp)
    80001b00:	e822                	sd	s0,16(sp)
    80001b02:	e426                	sd	s1,8(sp)
    80001b04:	e04a                	sd	s2,0(sp)
    80001b06:	1000                	addi	s0,sp,32
    80001b08:	84aa                	mv	s1,a0
    80001b0a:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b0c:	4681                	li	a3,0
    80001b0e:	4605                	li	a2,1
    80001b10:	040005b7          	lui	a1,0x4000
    80001b14:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b16:	05b2                	slli	a1,a1,0xc
    80001b18:	f32ff0ef          	jal	8000124a <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001b1c:	4681                	li	a3,0
    80001b1e:	4605                	li	a2,1
    80001b20:	020005b7          	lui	a1,0x2000
    80001b24:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b26:	05b6                	slli	a1,a1,0xd
    80001b28:	8526                	mv	a0,s1
    80001b2a:	f20ff0ef          	jal	8000124a <uvmunmap>
  uvmfree(pagetable, sz);
    80001b2e:	85ca                	mv	a1,s2
    80001b30:	8526                	mv	a0,s1
    80001b32:	8edff0ef          	jal	8000141e <uvmfree>
}
    80001b36:	60e2                	ld	ra,24(sp)
    80001b38:	6442                	ld	s0,16(sp)
    80001b3a:	64a2                	ld	s1,8(sp)
    80001b3c:	6902                	ld	s2,0(sp)
    80001b3e:	6105                	addi	sp,sp,32
    80001b40:	8082                	ret

0000000080001b42 <freeproc>:
{
    80001b42:	1101                	addi	sp,sp,-32
    80001b44:	ec06                	sd	ra,24(sp)
    80001b46:	e822                	sd	s0,16(sp)
    80001b48:	e426                	sd	s1,8(sp)
    80001b4a:	1000                	addi	s0,sp,32
    80001b4c:	84aa                	mv	s1,a0
  kshm_exit(p);
    80001b4e:	185040ef          	jal	800064d2 <kshm_exit>
  if (p->trapframe)
    80001b52:	6ca8                	ld	a0,88(s1)
    80001b54:	c119                	beqz	a0,80001b5a <freeproc+0x18>
    kfree((void *)p->trapframe);
    80001b56:	f33fe0ef          	jal	80000a88 <kfree>
  p->trapframe = 0;
    80001b5a:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001b5e:	68a8                	ld	a0,80(s1)
    80001b60:	c501                	beqz	a0,80001b68 <freeproc+0x26>
    proc_freepagetable(p->pagetable, p->sz);
    80001b62:	64ac                	ld	a1,72(s1)
    80001b64:	f99ff0ef          	jal	80001afc <proc_freepagetable>
  p->pagetable = 0;
    80001b68:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001b6c:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001b70:	0204aa23          	sw	zero,52(s1)
  p->name[0] = 0;
    80001b74:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001b78:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001b7c:	0204a423          	sw	zero,40(s1)
  p->paused = 0;
    80001b80:	0204a623          	sw	zero,44(s1)
  p->xstate = 0;
    80001b84:	0204a823          	sw	zero,48(s1)
  p->state = UNUSED;
    80001b88:	0004ac23          	sw	zero,24(s1)
}
    80001b8c:	60e2                	ld	ra,24(sp)
    80001b8e:	6442                	ld	s0,16(sp)
    80001b90:	64a2                	ld	s1,8(sp)
    80001b92:	6105                	addi	sp,sp,32
    80001b94:	8082                	ret

0000000080001b96 <allocproc>:
{
    80001b96:	1101                	addi	sp,sp,-32
    80001b98:	ec06                	sd	ra,24(sp)
    80001b9a:	e822                	sd	s0,16(sp)
    80001b9c:	e426                	sd	s1,8(sp)
    80001b9e:	e04a                	sd	s2,0(sp)
    80001ba0:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001ba2:	00012497          	auipc	s1,0x12
    80001ba6:	1f648493          	addi	s1,s1,502 # 80013d98 <proc>
    80001baa:	00019917          	auipc	s2,0x19
    80001bae:	bee90913          	addi	s2,s2,-1042 # 8001a798 <tickslock>
    acquire(&p->lock);
    80001bb2:	8526                	mv	a0,s1
    80001bb4:	896ff0ef          	jal	80000c4a <acquire>
    if (p->state == UNUSED) {
    80001bb8:	4c9c                	lw	a5,24(s1)
    80001bba:	cb91                	beqz	a5,80001bce <allocproc+0x38>
      release(&p->lock);
    80001bbc:	8526                	mv	a0,s1
    80001bbe:	914ff0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001bc2:	1a848493          	addi	s1,s1,424
    80001bc6:	ff2496e3          	bne	s1,s2,80001bb2 <allocproc+0x1c>
  return 0;
    80001bca:	4481                	li	s1,0
    80001bcc:	a0a5                	j	80001c34 <allocproc+0x9e>
  p->pid = allocpid();
    80001bce:	e6dff0ef          	jal	80001a3a <allocpid>
    80001bd2:	d8c8                	sw	a0,52(s1)
  p->state = USED;
    80001bd4:	4785                	li	a5,1
    80001bd6:	cc9c                	sw	a5,24(s1)
  p->paused = 0;
    80001bd8:	0204a623          	sw	zero,44(s1)
    p->shm[i].shmid = -1;
    80001bdc:	57fd                	li	a5,-1
    80001bde:	16f4a423          	sw	a5,360(s1)
    p->shm[i].va = 0;
    80001be2:	1604b823          	sd	zero,368(s1)
    p->shm[i].shmid = -1;
    80001be6:	16f4ac23          	sw	a5,376(s1)
    p->shm[i].va = 0;
    80001bea:	1804b023          	sd	zero,384(s1)
    p->shm[i].shmid = -1;
    80001bee:	18f4a423          	sw	a5,392(s1)
    p->shm[i].va = 0;
    80001bf2:	1804b823          	sd	zero,400(s1)
    p->shm[i].shmid = -1;
    80001bf6:	18f4ac23          	sw	a5,408(s1)
    p->shm[i].va = 0;
    80001bfa:	1a04b023          	sd	zero,416(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001bfe:	f73fe0ef          	jal	80000b70 <kalloc>
    80001c02:	892a                	mv	s2,a0
    80001c04:	eca8                	sd	a0,88(s1)
    80001c06:	cd15                	beqz	a0,80001c42 <allocproc+0xac>
  p->pagetable = proc_pagetable(p);
    80001c08:	8526                	mv	a0,s1
    80001c0a:	e6fff0ef          	jal	80001a78 <proc_pagetable>
    80001c0e:	892a                	mv	s2,a0
    80001c10:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001c12:	c121                	beqz	a0,80001c52 <allocproc+0xbc>
  memset(&p->context, 0, sizeof(p->context));
    80001c14:	07000613          	li	a2,112
    80001c18:	4581                	li	a1,0
    80001c1a:	06048513          	addi	a0,s1,96
    80001c1e:	8ecff0ef          	jal	80000d0a <memset>
  p->context.ra = (uint64)forkret;
    80001c22:	00000797          	auipc	a5,0x0
    80001c26:	d8278793          	addi	a5,a5,-638 # 800019a4 <forkret>
    80001c2a:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001c2c:	60bc                	ld	a5,64(s1)
    80001c2e:	6705                	lui	a4,0x1
    80001c30:	97ba                	add	a5,a5,a4
    80001c32:	f4bc                	sd	a5,104(s1)
}
    80001c34:	8526                	mv	a0,s1
    80001c36:	60e2                	ld	ra,24(sp)
    80001c38:	6442                	ld	s0,16(sp)
    80001c3a:	64a2                	ld	s1,8(sp)
    80001c3c:	6902                	ld	s2,0(sp)
    80001c3e:	6105                	addi	sp,sp,32
    80001c40:	8082                	ret
    freeproc(p);
    80001c42:	8526                	mv	a0,s1
    80001c44:	effff0ef          	jal	80001b42 <freeproc>
    release(&p->lock);
    80001c48:	8526                	mv	a0,s1
    80001c4a:	888ff0ef          	jal	80000cd2 <release>
    return 0;
    80001c4e:	84ca                	mv	s1,s2
    80001c50:	b7d5                	j	80001c34 <allocproc+0x9e>
    freeproc(p);
    80001c52:	8526                	mv	a0,s1
    80001c54:	eefff0ef          	jal	80001b42 <freeproc>
    release(&p->lock);
    80001c58:	8526                	mv	a0,s1
    80001c5a:	878ff0ef          	jal	80000cd2 <release>
    return 0;
    80001c5e:	84ca                	mv	s1,s2
    80001c60:	bfd1                	j	80001c34 <allocproc+0x9e>

0000000080001c62 <userinit>:
{
    80001c62:	1101                	addi	sp,sp,-32
    80001c64:	ec06                	sd	ra,24(sp)
    80001c66:	e822                	sd	s0,16(sp)
    80001c68:	e426                	sd	s1,8(sp)
    80001c6a:	1000                	addi	s0,sp,32
  p = allocproc();
    80001c6c:	f2bff0ef          	jal	80001b96 <allocproc>
    80001c70:	84aa                	mv	s1,a0
  initproc = p;
    80001c72:	0000a797          	auipc	a5,0xa
    80001c76:	bea7b723          	sd	a0,-1042(a5) # 8000b860 <initproc>
  p->cwd = namei("/");
    80001c7a:	00006517          	auipc	a0,0x6
    80001c7e:	51650513          	addi	a0,a0,1302 # 80008190 <etext+0x190>
    80001c82:	204020ef          	jal	80003e86 <namei>
    80001c86:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001c8a:	478d                	li	a5,3
    80001c8c:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001c8e:	8526                	mv	a0,s1
    80001c90:	842ff0ef          	jal	80000cd2 <release>
}
    80001c94:	60e2                	ld	ra,24(sp)
    80001c96:	6442                	ld	s0,16(sp)
    80001c98:	64a2                	ld	s1,8(sp)
    80001c9a:	6105                	addi	sp,sp,32
    80001c9c:	8082                	ret

0000000080001c9e <growproc>:
{
    80001c9e:	1101                	addi	sp,sp,-32
    80001ca0:	ec06                	sd	ra,24(sp)
    80001ca2:	e822                	sd	s0,16(sp)
    80001ca4:	e426                	sd	s1,8(sp)
    80001ca6:	e04a                	sd	s2,0(sp)
    80001ca8:	1000                	addi	s0,sp,32
    80001caa:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001cac:	cc7ff0ef          	jal	80001972 <myproc>
    80001cb0:	892a                	mv	s2,a0
  sz = p->sz;
    80001cb2:	652c                	ld	a1,72(a0)
  if (n > 0) {
    80001cb4:	02905963          	blez	s1,80001ce6 <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001cb8:	00b48633          	add	a2,s1,a1
    80001cbc:	020007b7          	lui	a5,0x2000
    80001cc0:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001cc2:	07b6                	slli	a5,a5,0xd
    80001cc4:	02c7ea63          	bltu	a5,a2,80001cf8 <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001cc8:	4691                	li	a3,4
    80001cca:	6928                	ld	a0,80(a0)
    80001ccc:	e4cff0ef          	jal	80001318 <uvmalloc>
    80001cd0:	85aa                	mv	a1,a0
    80001cd2:	c50d                	beqz	a0,80001cfc <growproc+0x5e>
  p->sz = sz;
    80001cd4:	04b93423          	sd	a1,72(s2)
  return 0;
    80001cd8:	4501                	li	a0,0
}
    80001cda:	60e2                	ld	ra,24(sp)
    80001cdc:	6442                	ld	s0,16(sp)
    80001cde:	64a2                	ld	s1,8(sp)
    80001ce0:	6902                	ld	s2,0(sp)
    80001ce2:	6105                	addi	sp,sp,32
    80001ce4:	8082                	ret
  } else if (n < 0) {
    80001ce6:	fe04d7e3          	bgez	s1,80001cd4 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001cea:	00b48633          	add	a2,s1,a1
    80001cee:	6928                	ld	a0,80(a0)
    80001cf0:	de4ff0ef          	jal	800012d4 <uvmdealloc>
    80001cf4:	85aa                	mv	a1,a0
    80001cf6:	bff9                	j	80001cd4 <growproc+0x36>
      return -1;
    80001cf8:	557d                	li	a0,-1
    80001cfa:	b7c5                	j	80001cda <growproc+0x3c>
      return -1;
    80001cfc:	557d                	li	a0,-1
    80001cfe:	bff1                	j	80001cda <growproc+0x3c>

0000000080001d00 <kfork>:
{
    80001d00:	7139                	addi	sp,sp,-64
    80001d02:	fc06                	sd	ra,56(sp)
    80001d04:	f822                	sd	s0,48(sp)
    80001d06:	f426                	sd	s1,40(sp)
    80001d08:	e456                	sd	s5,8(sp)
    80001d0a:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001d0c:	c67ff0ef          	jal	80001972 <myproc>
    80001d10:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001d12:	e85ff0ef          	jal	80001b96 <allocproc>
    80001d16:	0e050a63          	beqz	a0,80001e0a <kfork+0x10a>
    80001d1a:	e852                	sd	s4,16(sp)
    80001d1c:	8a2a                	mv	s4,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001d1e:	048ab603          	ld	a2,72(s5)
    80001d22:	692c                	ld	a1,80(a0)
    80001d24:	050ab503          	ld	a0,80(s5)
    80001d28:	f28ff0ef          	jal	80001450 <uvmcopy>
    80001d2c:	04054863          	bltz	a0,80001d7c <kfork+0x7c>
    80001d30:	f04a                	sd	s2,32(sp)
    80001d32:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001d34:	048ab783          	ld	a5,72(s5)
    80001d38:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001d3c:	058ab683          	ld	a3,88(s5)
    80001d40:	87b6                	mv	a5,a3
    80001d42:	058a3703          	ld	a4,88(s4)
    80001d46:	12068693          	addi	a3,a3,288
    80001d4a:	6388                	ld	a0,0(a5)
    80001d4c:	678c                	ld	a1,8(a5)
    80001d4e:	6b90                	ld	a2,16(a5)
    80001d50:	e308                	sd	a0,0(a4)
    80001d52:	e70c                	sd	a1,8(a4)
    80001d54:	eb10                	sd	a2,16(a4)
    80001d56:	6f90                	ld	a2,24(a5)
    80001d58:	ef10                	sd	a2,24(a4)
    80001d5a:	02078793          	addi	a5,a5,32
    80001d5e:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001d62:	fed794e3          	bne	a5,a3,80001d4a <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001d66:	058a3783          	ld	a5,88(s4)
    80001d6a:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001d6e:	0d0a8493          	addi	s1,s5,208
    80001d72:	0d0a0913          	addi	s2,s4,208
    80001d76:	150a8993          	addi	s3,s5,336
    80001d7a:	a831                	j	80001d96 <kfork+0x96>
    freeproc(np);
    80001d7c:	8552                	mv	a0,s4
    80001d7e:	dc5ff0ef          	jal	80001b42 <freeproc>
    release(&np->lock);
    80001d82:	8552                	mv	a0,s4
    80001d84:	f4ffe0ef          	jal	80000cd2 <release>
    return -1;
    80001d88:	54fd                	li	s1,-1
    80001d8a:	6a42                	ld	s4,16(sp)
    80001d8c:	a885                	j	80001dfc <kfork+0xfc>
  for (i = 0; i < NOFILE; i++)
    80001d8e:	04a1                	addi	s1,s1,8
    80001d90:	0921                	addi	s2,s2,8
    80001d92:	01348963          	beq	s1,s3,80001da4 <kfork+0xa4>
    if (p->ofile[i])
    80001d96:	6088                	ld	a0,0(s1)
    80001d98:	d97d                	beqz	a0,80001d8e <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001d9a:	73e020ef          	jal	800044d8 <filedup>
    80001d9e:	00a93023          	sd	a0,0(s2)
    80001da2:	b7f5                	j	80001d8e <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001da4:	150ab503          	ld	a0,336(s5)
    80001da8:	00f010ef          	jal	800035b6 <idup>
    80001dac:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001db0:	4641                	li	a2,16
    80001db2:	158a8593          	addi	a1,s5,344
    80001db6:	158a0513          	addi	a0,s4,344
    80001dba:	8a4ff0ef          	jal	80000e5e <safestrcpy>
  pid = np->pid;
    80001dbe:	034a2483          	lw	s1,52(s4)
  release(&np->lock);
    80001dc2:	8552                	mv	a0,s4
    80001dc4:	f0ffe0ef          	jal	80000cd2 <release>
  acquire(&wait_lock);
    80001dc8:	00012517          	auipc	a0,0x12
    80001dcc:	bb850513          	addi	a0,a0,-1096 # 80013980 <wait_lock>
    80001dd0:	e7bfe0ef          	jal	80000c4a <acquire>
  np->parent = p;
    80001dd4:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001dd8:	00012517          	auipc	a0,0x12
    80001ddc:	ba850513          	addi	a0,a0,-1112 # 80013980 <wait_lock>
    80001de0:	ef3fe0ef          	jal	80000cd2 <release>
  acquire(&np->lock);
    80001de4:	8552                	mv	a0,s4
    80001de6:	e65fe0ef          	jal	80000c4a <acquire>
  np->state = RUNNABLE;
    80001dea:	478d                	li	a5,3
    80001dec:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001df0:	8552                	mv	a0,s4
    80001df2:	ee1fe0ef          	jal	80000cd2 <release>
  return pid;
    80001df6:	7902                	ld	s2,32(sp)
    80001df8:	69e2                	ld	s3,24(sp)
    80001dfa:	6a42                	ld	s4,16(sp)
}
    80001dfc:	8526                	mv	a0,s1
    80001dfe:	70e2                	ld	ra,56(sp)
    80001e00:	7442                	ld	s0,48(sp)
    80001e02:	74a2                	ld	s1,40(sp)
    80001e04:	6aa2                	ld	s5,8(sp)
    80001e06:	6121                	addi	sp,sp,64
    80001e08:	8082                	ret
    return -1;
    80001e0a:	54fd                	li	s1,-1
    80001e0c:	bfc5                	j	80001dfc <kfork+0xfc>

0000000080001e0e <scheduler>:
{
    80001e0e:	711d                	addi	sp,sp,-96
    80001e10:	ec86                	sd	ra,88(sp)
    80001e12:	e8a2                	sd	s0,80(sp)
    80001e14:	e4a6                	sd	s1,72(sp)
    80001e16:	e0ca                	sd	s2,64(sp)
    80001e18:	fc4e                	sd	s3,56(sp)
    80001e1a:	f852                	sd	s4,48(sp)
    80001e1c:	f456                	sd	s5,40(sp)
    80001e1e:	f05a                	sd	s6,32(sp)
    80001e20:	ec5e                	sd	s7,24(sp)
    80001e22:	e862                	sd	s8,16(sp)
    80001e24:	e466                	sd	s9,8(sp)
    80001e26:	1080                	addi	s0,sp,96
    80001e28:	8792                	mv	a5,tp
  int id = r_tp();
    80001e2a:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001e2c:	00779a93          	slli	s5,a5,0x7
    80001e30:	00012717          	auipc	a4,0x12
    80001e34:	b3870713          	addi	a4,a4,-1224 # 80013968 <pid_lock>
    80001e38:	9756                	add	a4,a4,s5
    80001e3a:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001e3e:	00012717          	auipc	a4,0x12
    80001e42:	b6270713          	addi	a4,a4,-1182 # 800139a0 <cpus+0x8>
    80001e46:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001e48:	4c11                	li	s8,4
        c->proc = p;
    80001e4a:	00012b17          	auipc	s6,0x12
    80001e4e:	b1eb0b13          	addi	s6,s6,-1250 # 80013968 <pid_lock>
    80001e52:	079e                	slli	a5,a5,0x7
    80001e54:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001e58:	4b85                	li	s7,1
    80001e5a:	a0a9                	j	80001ea4 <scheduler+0x96>
      release(&p->lock);
    80001e5c:	8526                	mv	a0,s1
    80001e5e:	e75fe0ef          	jal	80000cd2 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001e62:	1a848493          	addi	s1,s1,424
    80001e66:	03248b63          	beq	s1,s2,80001e9c <scheduler+0x8e>
      acquire(&p->lock);
    80001e6a:	8526                	mv	a0,s1
    80001e6c:	ddffe0ef          	jal	80000c4a <acquire>
      if (p->state == RUNNABLE) {
    80001e70:	4c9c                	lw	a5,24(s1)
    80001e72:	ff3795e3          	bne	a5,s3,80001e5c <scheduler+0x4e>
        p->state = RUNNING;
    80001e76:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001e7a:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001e7e:	06048593          	addi	a1,s1,96
    80001e82:	8556                	mv	a0,s5
    80001e84:	025000ef          	jal	800026a8 <swtch>
    80001e88:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001e8a:	2781                	sext.w	a5,a5
    80001e8c:	079e                	slli	a5,a5,0x7
    80001e8e:	97da                	add	a5,a5,s6
    80001e90:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    80001e94:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001e98:	8cde                	mv	s9,s7
    80001e9a:	b7c9                	j	80001e5c <scheduler+0x4e>
    if (found == 0) {
    80001e9c:	000c9463          	bnez	s9,80001ea4 <scheduler+0x96>
      asm volatile("wfi");
    80001ea0:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001ea4:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001ea8:	10017073          	csrci	sstatus,2
    int found = 0;
    80001eac:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001eae:	00012497          	auipc	s1,0x12
    80001eb2:	eea48493          	addi	s1,s1,-278 # 80013d98 <proc>
      if (p->state == RUNNABLE) {
    80001eb6:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001eb8:	00019917          	auipc	s2,0x19
    80001ebc:	8e090913          	addi	s2,s2,-1824 # 8001a798 <tickslock>
    80001ec0:	b76d                	j	80001e6a <scheduler+0x5c>

0000000080001ec2 <sched>:
{
    80001ec2:	7179                	addi	sp,sp,-48
    80001ec4:	f406                	sd	ra,40(sp)
    80001ec6:	f022                	sd	s0,32(sp)
    80001ec8:	ec26                	sd	s1,24(sp)
    80001eca:	e84a                	sd	s2,16(sp)
    80001ecc:	e44e                	sd	s3,8(sp)
    80001ece:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001ed0:	aa3ff0ef          	jal	80001972 <myproc>
    80001ed4:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001ed6:	d0ffe0ef          	jal	80000be4 <holding>
    80001eda:	c935                	beqz	a0,80001f4e <sched+0x8c>
  asm volatile("mv %0, tp" : "=r"(x));
    80001edc:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001ede:	2781                	sext.w	a5,a5
    80001ee0:	079e                	slli	a5,a5,0x7
    80001ee2:	00012717          	auipc	a4,0x12
    80001ee6:	a8670713          	addi	a4,a4,-1402 # 80013968 <pid_lock>
    80001eea:	97ba                	add	a5,a5,a4
    80001eec:	0a87a703          	lw	a4,168(a5)
    80001ef0:	4785                	li	a5,1
    80001ef2:	06f71463          	bne	a4,a5,80001f5a <sched+0x98>
  if (p->state == RUNNING)
    80001ef6:	4c98                	lw	a4,24(s1)
    80001ef8:	4791                	li	a5,4
    80001efa:	06f70663          	beq	a4,a5,80001f66 <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001efe:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001f02:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001f04:	e7bd                	bnez	a5,80001f72 <sched+0xb0>
  asm volatile("mv %0, tp" : "=r"(x));
    80001f06:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001f08:	00012917          	auipc	s2,0x12
    80001f0c:	a6090913          	addi	s2,s2,-1440 # 80013968 <pid_lock>
    80001f10:	2781                	sext.w	a5,a5
    80001f12:	079e                	slli	a5,a5,0x7
    80001f14:	97ca                	add	a5,a5,s2
    80001f16:	0ac7a983          	lw	s3,172(a5)
    80001f1a:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001f1c:	2781                	sext.w	a5,a5
    80001f1e:	079e                	slli	a5,a5,0x7
    80001f20:	07a1                	addi	a5,a5,8
    80001f22:	00012597          	auipc	a1,0x12
    80001f26:	a7658593          	addi	a1,a1,-1418 # 80013998 <cpus>
    80001f2a:	95be                	add	a1,a1,a5
    80001f2c:	06048513          	addi	a0,s1,96
    80001f30:	778000ef          	jal	800026a8 <swtch>
    80001f34:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001f36:	2781                	sext.w	a5,a5
    80001f38:	079e                	slli	a5,a5,0x7
    80001f3a:	993e                	add	s2,s2,a5
    80001f3c:	0b392623          	sw	s3,172(s2)
}
    80001f40:	70a2                	ld	ra,40(sp)
    80001f42:	7402                	ld	s0,32(sp)
    80001f44:	64e2                	ld	s1,24(sp)
    80001f46:	6942                	ld	s2,16(sp)
    80001f48:	69a2                	ld	s3,8(sp)
    80001f4a:	6145                	addi	sp,sp,48
    80001f4c:	8082                	ret
    panic("sched p->lock");
    80001f4e:	00006517          	auipc	a0,0x6
    80001f52:	24a50513          	addi	a0,a0,586 # 80008198 <etext+0x198>
    80001f56:	901fe0ef          	jal	80000856 <panic>
    panic("sched locks");
    80001f5a:	00006517          	auipc	a0,0x6
    80001f5e:	24e50513          	addi	a0,a0,590 # 800081a8 <etext+0x1a8>
    80001f62:	8f5fe0ef          	jal	80000856 <panic>
    panic("sched RUNNING");
    80001f66:	00006517          	auipc	a0,0x6
    80001f6a:	25250513          	addi	a0,a0,594 # 800081b8 <etext+0x1b8>
    80001f6e:	8e9fe0ef          	jal	80000856 <panic>
    panic("sched interruptible");
    80001f72:	00006517          	auipc	a0,0x6
    80001f76:	25650513          	addi	a0,a0,598 # 800081c8 <etext+0x1c8>
    80001f7a:	8ddfe0ef          	jal	80000856 <panic>

0000000080001f7e <yield>:
{
    80001f7e:	1101                	addi	sp,sp,-32
    80001f80:	ec06                	sd	ra,24(sp)
    80001f82:	e822                	sd	s0,16(sp)
    80001f84:	e426                	sd	s1,8(sp)
    80001f86:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f88:	9ebff0ef          	jal	80001972 <myproc>
    80001f8c:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001f8e:	cbdfe0ef          	jal	80000c4a <acquire>
  p->state = RUNNABLE;
    80001f92:	478d                	li	a5,3
    80001f94:	cc9c                	sw	a5,24(s1)
  sched();
    80001f96:	f2dff0ef          	jal	80001ec2 <sched>
  release(&p->lock);
    80001f9a:	8526                	mv	a0,s1
    80001f9c:	d37fe0ef          	jal	80000cd2 <release>
}
    80001fa0:	60e2                	ld	ra,24(sp)
    80001fa2:	6442                	ld	s0,16(sp)
    80001fa4:	64a2                	ld	s1,8(sp)
    80001fa6:	6105                	addi	sp,sp,32
    80001fa8:	8082                	ret

0000000080001faa <pause_yield>:
{
    80001faa:	1101                	addi	sp,sp,-32
    80001fac:	ec06                	sd	ra,24(sp)
    80001fae:	e822                	sd	s0,16(sp)
    80001fb0:	e426                	sd	s1,8(sp)
    80001fb2:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001fb4:	9bfff0ef          	jal	80001972 <myproc>
    80001fb8:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001fba:	c91fe0ef          	jal	80000c4a <acquire>
  if (p->paused)
    80001fbe:	54d8                	lw	a4,44(s1)
    p->state = RUNNABLE;
    80001fc0:	478d                	li	a5,3
  if (p->paused)
    80001fc2:	c311                	beqz	a4,80001fc6 <pause_yield+0x1c>
    p->state = PAUSED;
    80001fc4:	4799                	li	a5,6
    80001fc6:	cc9c                	sw	a5,24(s1)
  sched();
    80001fc8:	efbff0ef          	jal	80001ec2 <sched>
  release(&p->lock);
    80001fcc:	8526                	mv	a0,s1
    80001fce:	d05fe0ef          	jal	80000cd2 <release>
}
    80001fd2:	60e2                	ld	ra,24(sp)
    80001fd4:	6442                	ld	s0,16(sp)
    80001fd6:	64a2                	ld	s1,8(sp)
    80001fd8:	6105                	addi	sp,sp,32
    80001fda:	8082                	ret

0000000080001fdc <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    80001fdc:	1101                	addi	sp,sp,-32
    80001fde:	ec06                	sd	ra,24(sp)
    80001fe0:	e822                	sd	s0,16(sp)
    80001fe2:	e426                	sd	s1,8(sp)
    80001fe4:	e04a                	sd	s2,0(sp)
    80001fe6:	1000                	addi	s0,sp,32
    80001fe8:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001fea:	989ff0ef          	jal	80001972 <myproc>
    80001fee:	892a                	mv	s2,a0

  acquire(&p->lock);
    80001ff0:	c5bfe0ef          	jal	80000c4a <acquire>
  if (chan == 0)
    80001ff4:	cc81                	beqz	s1,8000200c <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    80001ff6:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    80001ffa:	854a                	mv	a0,s2
    80001ffc:	cd7fe0ef          	jal	80000cd2 <release>
}
    80002000:	60e2                	ld	ra,24(sp)
    80002002:	6442                	ld	s0,16(sp)
    80002004:	64a2                	ld	s1,8(sp)
    80002006:	6902                	ld	s2,0(sp)
    80002008:	6105                	addi	sp,sp,32
    8000200a:	8082                	ret
    panic("sleep_prepare: zero chan");
    8000200c:	00006517          	auipc	a0,0x6
    80002010:	1d450513          	addi	a0,a0,468 # 800081e0 <etext+0x1e0>
    80002014:	843fe0ef          	jal	80000856 <panic>

0000000080002018 <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    80002018:	1101                	addi	sp,sp,-32
    8000201a:	ec06                	sd	ra,24(sp)
    8000201c:	e822                	sd	s0,16(sp)
    8000201e:	e426                	sd	s1,8(sp)
    80002020:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002022:	951ff0ef          	jal	80001972 <myproc>
    80002026:	84aa                	mv	s1,a0

  acquire(&p->lock);
    80002028:	c23fe0ef          	jal	80000c4a <acquire>
  if (p->chan != 0) {
    8000202c:	709c                	ld	a5,32(s1)
    8000202e:	c789                	beqz	a5,80002038 <sleep+0x20>
    p->state = SLEEPING;
    80002030:	4789                	li	a5,2
    80002032:	cc9c                	sw	a5,24(s1)
    sched();
    80002034:	e8fff0ef          	jal	80001ec2 <sched>
  }
  release(&p->lock);
    80002038:	8526                	mv	a0,s1
    8000203a:	c99fe0ef          	jal	80000cd2 <release>
}
    8000203e:	60e2                	ld	ra,24(sp)
    80002040:	6442                	ld	s0,16(sp)
    80002042:	64a2                	ld	s1,8(sp)
    80002044:	6105                	addi	sp,sp,32
    80002046:	8082                	ret

0000000080002048 <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80002048:	7139                	addi	sp,sp,-64
    8000204a:	fc06                	sd	ra,56(sp)
    8000204c:	f822                	sd	s0,48(sp)
    8000204e:	f426                	sd	s1,40(sp)
    80002050:	f04a                	sd	s2,32(sp)
    80002052:	ec4e                	sd	s3,24(sp)
    80002054:	e852                	sd	s4,16(sp)
    80002056:	e456                	sd	s5,8(sp)
    80002058:	0080                	addi	s0,sp,64
    8000205a:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000205c:	00012497          	auipc	s1,0x12
    80002060:	d3c48493          	addi	s1,s1,-708 # 80013d98 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    80002064:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80002066:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80002068:	00018997          	auipc	s3,0x18
    8000206c:	73098993          	addi	s3,s3,1840 # 8001a798 <tickslock>
    80002070:	a801                	j	80002080 <wakeup+0x38>
      }
    }
    release(&p->lock);
    80002072:	8526                	mv	a0,s1
    80002074:	c5ffe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002078:	1a848493          	addi	s1,s1,424
    8000207c:	03348063          	beq	s1,s3,8000209c <wakeup+0x54>
    acquire(&p->lock);
    80002080:	8526                	mv	a0,s1
    80002082:	bc9fe0ef          	jal	80000c4a <acquire>
    if (p->chan == chan) {
    80002086:	709c                	ld	a5,32(s1)
    80002088:	ff2795e3          	bne	a5,s2,80002072 <wakeup+0x2a>
      p->chan = 0;
    8000208c:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    80002090:	4c9c                	lw	a5,24(s1)
    80002092:	ff4790e3          	bne	a5,s4,80002072 <wakeup+0x2a>
        p->state = RUNNABLE;
    80002096:	0154ac23          	sw	s5,24(s1)
    8000209a:	bfe1                	j	80002072 <wakeup+0x2a>
  }
}
    8000209c:	70e2                	ld	ra,56(sp)
    8000209e:	7442                	ld	s0,48(sp)
    800020a0:	74a2                	ld	s1,40(sp)
    800020a2:	7902                	ld	s2,32(sp)
    800020a4:	69e2                	ld	s3,24(sp)
    800020a6:	6a42                	ld	s4,16(sp)
    800020a8:	6aa2                	ld	s5,8(sp)
    800020aa:	6121                	addi	sp,sp,64
    800020ac:	8082                	ret

00000000800020ae <reparent>:
{
    800020ae:	7179                	addi	sp,sp,-48
    800020b0:	f406                	sd	ra,40(sp)
    800020b2:	f022                	sd	s0,32(sp)
    800020b4:	ec26                	sd	s1,24(sp)
    800020b6:	e84a                	sd	s2,16(sp)
    800020b8:	e44e                	sd	s3,8(sp)
    800020ba:	e052                	sd	s4,0(sp)
    800020bc:	1800                	addi	s0,sp,48
    800020be:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800020c0:	00012497          	auipc	s1,0x12
    800020c4:	cd848493          	addi	s1,s1,-808 # 80013d98 <proc>
      pp->parent = initproc;
    800020c8:	00009a17          	auipc	s4,0x9
    800020cc:	798a0a13          	addi	s4,s4,1944 # 8000b860 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800020d0:	00018997          	auipc	s3,0x18
    800020d4:	6c898993          	addi	s3,s3,1736 # 8001a798 <tickslock>
    800020d8:	a029                	j	800020e2 <reparent+0x34>
    800020da:	1a848493          	addi	s1,s1,424
    800020de:	01348b63          	beq	s1,s3,800020f4 <reparent+0x46>
    if (pp->parent == p) {
    800020e2:	7c9c                	ld	a5,56(s1)
    800020e4:	ff279be3          	bne	a5,s2,800020da <reparent+0x2c>
      pp->parent = initproc;
    800020e8:	000a3503          	ld	a0,0(s4)
    800020ec:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800020ee:	f5bff0ef          	jal	80002048 <wakeup>
    800020f2:	b7e5                	j	800020da <reparent+0x2c>
}
    800020f4:	70a2                	ld	ra,40(sp)
    800020f6:	7402                	ld	s0,32(sp)
    800020f8:	64e2                	ld	s1,24(sp)
    800020fa:	6942                	ld	s2,16(sp)
    800020fc:	69a2                	ld	s3,8(sp)
    800020fe:	6a02                	ld	s4,0(sp)
    80002100:	6145                	addi	sp,sp,48
    80002102:	8082                	ret

0000000080002104 <kexit>:
{
    80002104:	7179                	addi	sp,sp,-48
    80002106:	f406                	sd	ra,40(sp)
    80002108:	f022                	sd	s0,32(sp)
    8000210a:	ec26                	sd	s1,24(sp)
    8000210c:	e84a                	sd	s2,16(sp)
    8000210e:	e44e                	sd	s3,8(sp)
    80002110:	e052                	sd	s4,0(sp)
    80002112:	1800                	addi	s0,sp,48
    80002114:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002116:	85dff0ef          	jal	80001972 <myproc>
    8000211a:	89aa                	mv	s3,a0
  if (p == initproc)
    8000211c:	00009797          	auipc	a5,0x9
    80002120:	7447b783          	ld	a5,1860(a5) # 8000b860 <initproc>
    80002124:	0d050493          	addi	s1,a0,208
    80002128:	15050913          	addi	s2,a0,336
    8000212c:	00a79b63          	bne	a5,a0,80002142 <kexit+0x3e>
    panic("init exiting");
    80002130:	00006517          	auipc	a0,0x6
    80002134:	0d050513          	addi	a0,a0,208 # 80008200 <etext+0x200>
    80002138:	f1efe0ef          	jal	80000856 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    8000213c:	04a1                	addi	s1,s1,8
    8000213e:	01248963          	beq	s1,s2,80002150 <kexit+0x4c>
    if (p->ofile[fd]) {
    80002142:	6088                	ld	a0,0(s1)
    80002144:	dd65                	beqz	a0,8000213c <kexit+0x38>
      fileclose(f);
    80002146:	3d8020ef          	jal	8000451e <fileclose>
      p->ofile[fd] = 0;
    8000214a:	0004b023          	sd	zero,0(s1)
    8000214e:	b7fd                	j	8000213c <kexit+0x38>
  kshm_exit(p);
    80002150:	854e                	mv	a0,s3
    80002152:	380040ef          	jal	800064d2 <kshm_exit>
  begin_op();
    80002156:	70f010ef          	jal	80004064 <begin_op>
  iput(p->cwd);
    8000215a:	1509b503          	ld	a0,336(s3)
    8000215e:	610010ef          	jal	8000376e <iput>
  end_op();
    80002162:	78f010ef          	jal	800040f0 <end_op>
  p->cwd = 0;
    80002166:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    8000216a:	00012517          	auipc	a0,0x12
    8000216e:	81650513          	addi	a0,a0,-2026 # 80013980 <wait_lock>
    80002172:	ad9fe0ef          	jal	80000c4a <acquire>
  reparent(p);
    80002176:	854e                	mv	a0,s3
    80002178:	f37ff0ef          	jal	800020ae <reparent>
  wakeup(p->parent);
    8000217c:	0389b503          	ld	a0,56(s3)
    80002180:	ec9ff0ef          	jal	80002048 <wakeup>
  acquire(&p->lock);
    80002184:	854e                	mv	a0,s3
    80002186:	ac5fe0ef          	jal	80000c4a <acquire>
  p->xstate = status;
    8000218a:	0349a823          	sw	s4,48(s3)
  p->state = ZOMBIE;
    8000218e:	4795                	li	a5,5
    80002190:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80002194:	00011517          	auipc	a0,0x11
    80002198:	7ec50513          	addi	a0,a0,2028 # 80013980 <wait_lock>
    8000219c:	b37fe0ef          	jal	80000cd2 <release>
  sched();
    800021a0:	d23ff0ef          	jal	80001ec2 <sched>
  panic("zombie exit");
    800021a4:	00006517          	auipc	a0,0x6
    800021a8:	06c50513          	addi	a0,a0,108 # 80008210 <etext+0x210>
    800021ac:	eaafe0ef          	jal	80000856 <panic>

00000000800021b0 <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    800021b0:	c535                	beqz	a0,8000221c <kkill+0x6c>
{
    800021b2:	7179                	addi	sp,sp,-48
    800021b4:	f406                	sd	ra,40(sp)
    800021b6:	f022                	sd	s0,32(sp)
    800021b8:	ec26                	sd	s1,24(sp)
    800021ba:	e84a                	sd	s2,16(sp)
    800021bc:	e44e                	sd	s3,8(sp)
    800021be:	1800                	addi	s0,sp,48
    800021c0:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    800021c2:	00012497          	auipc	s1,0x12
    800021c6:	bd648493          	addi	s1,s1,-1066 # 80013d98 <proc>
    800021ca:	00018997          	auipc	s3,0x18
    800021ce:	5ce98993          	addi	s3,s3,1486 # 8001a798 <tickslock>
    acquire(&p->lock);
    800021d2:	8526                	mv	a0,s1
    800021d4:	a77fe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    800021d8:	58dc                	lw	a5,52(s1)
    800021da:	01278b63          	beq	a5,s2,800021f0 <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800021de:	8526                	mv	a0,s1
    800021e0:	af3fe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800021e4:	1a848493          	addi	s1,s1,424
    800021e8:	ff3495e3          	bne	s1,s3,800021d2 <kkill+0x22>
  }
  return -1;
    800021ec:	557d                	li	a0,-1
    800021ee:	a005                	j	8000220e <kkill+0x5e>
      p->killed = 1;
    800021f0:	4785                	li	a5,1
    800021f2:	d49c                	sw	a5,40(s1)
      p->paused = 0;
    800021f4:	0204a623          	sw	zero,44(s1)
      if (p->state == SLEEPING || p->state == PAUSED) {
    800021f8:	4c9c                	lw	a5,24(s1)
    800021fa:	9bed                	andi	a5,a5,-5
    800021fc:	4709                	li	a4,2
    800021fe:	00e79463          	bne	a5,a4,80002206 <kkill+0x56>
        p->state = RUNNABLE;
    80002202:	478d                	li	a5,3
    80002204:	cc9c                	sw	a5,24(s1)
      release(&p->lock);
    80002206:	8526                	mv	a0,s1
    80002208:	acbfe0ef          	jal	80000cd2 <release>
      return 0;
    8000220c:	4501                	li	a0,0
}
    8000220e:	70a2                	ld	ra,40(sp)
    80002210:	7402                	ld	s0,32(sp)
    80002212:	64e2                	ld	s1,24(sp)
    80002214:	6942                	ld	s2,16(sp)
    80002216:	69a2                	ld	s3,8(sp)
    80002218:	6145                	addi	sp,sp,48
    8000221a:	8082                	ret
    return -1;
    8000221c:	557d                	li	a0,-1
}
    8000221e:	8082                	ret

0000000080002220 <setkilled>:

void
setkilled(struct proc *p)
{
    80002220:	1101                	addi	sp,sp,-32
    80002222:	ec06                	sd	ra,24(sp)
    80002224:	e822                	sd	s0,16(sp)
    80002226:	e426                	sd	s1,8(sp)
    80002228:	1000                	addi	s0,sp,32
    8000222a:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000222c:	a1ffe0ef          	jal	80000c4a <acquire>
  p->killed = 1;
    80002230:	4785                	li	a5,1
    80002232:	d49c                	sw	a5,40(s1)
  p->paused = 0;
    80002234:	0204a623          	sw	zero,44(s1)
  if (p->state == PAUSED)
    80002238:	4c98                	lw	a4,24(s1)
    8000223a:	4799                	li	a5,6
    8000223c:	00f70a63          	beq	a4,a5,80002250 <setkilled+0x30>
    p->state = RUNNABLE;
  release(&p->lock);
    80002240:	8526                	mv	a0,s1
    80002242:	a91fe0ef          	jal	80000cd2 <release>
}
    80002246:	60e2                	ld	ra,24(sp)
    80002248:	6442                	ld	s0,16(sp)
    8000224a:	64a2                	ld	s1,8(sp)
    8000224c:	6105                	addi	sp,sp,32
    8000224e:	8082                	ret
    p->state = RUNNABLE;
    80002250:	478d                	li	a5,3
    80002252:	cc9c                	sw	a5,24(s1)
    80002254:	b7f5                	j	80002240 <setkilled+0x20>

0000000080002256 <killed>:

int
killed(struct proc *p)
{
    80002256:	1101                	addi	sp,sp,-32
    80002258:	ec06                	sd	ra,24(sp)
    8000225a:	e822                	sd	s0,16(sp)
    8000225c:	e426                	sd	s1,8(sp)
    8000225e:	e04a                	sd	s2,0(sp)
    80002260:	1000                	addi	s0,sp,32
    80002262:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    80002264:	9e7fe0ef          	jal	80000c4a <acquire>
  k = p->killed;
    80002268:	549c                	lw	a5,40(s1)
    8000226a:	893e                	mv	s2,a5
  release(&p->lock);
    8000226c:	8526                	mv	a0,s1
    8000226e:	a65fe0ef          	jal	80000cd2 <release>
  return k;
}
    80002272:	854a                	mv	a0,s2
    80002274:	60e2                	ld	ra,24(sp)
    80002276:	6442                	ld	s0,16(sp)
    80002278:	64a2                	ld	s1,8(sp)
    8000227a:	6902                	ld	s2,0(sp)
    8000227c:	6105                	addi	sp,sp,32
    8000227e:	8082                	ret

0000000080002280 <kwait>:
{
    80002280:	715d                	addi	sp,sp,-80
    80002282:	e486                	sd	ra,72(sp)
    80002284:	e0a2                	sd	s0,64(sp)
    80002286:	fc26                	sd	s1,56(sp)
    80002288:	f84a                	sd	s2,48(sp)
    8000228a:	f44e                	sd	s3,40(sp)
    8000228c:	f052                	sd	s4,32(sp)
    8000228e:	ec56                	sd	s5,24(sp)
    80002290:	e85a                	sd	s6,16(sp)
    80002292:	e45e                	sd	s7,8(sp)
    80002294:	0880                	addi	s0,sp,80
    80002296:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    80002298:	edaff0ef          	jal	80001972 <myproc>
    8000229c:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000229e:	00011517          	auipc	a0,0x11
    800022a2:	6e250513          	addi	a0,a0,1762 # 80013980 <wait_lock>
    800022a6:	9a5fe0ef          	jal	80000c4a <acquire>
        if (pp->state == ZOMBIE) {
    800022aa:	4a15                	li	s4,5
        havekids = 1;
    800022ac:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800022ae:	00018997          	auipc	s3,0x18
    800022b2:	4ea98993          	addi	s3,s3,1258 # 8001a798 <tickslock>
    release(&wait_lock);
    800022b6:	00011b17          	auipc	s6,0x11
    800022ba:	6cab0b13          	addi	s6,s6,1738 # 80013980 <wait_lock>
    800022be:	a845                	j	8000236e <kwait+0xee>
          pid = pp->pid;
    800022c0:	0344a983          	lw	s3,52(s1)
          if (addr != 0 &&
    800022c4:	000b8e63          	beqz	s7,800022e0 <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    800022c8:	4711                	li	a4,4
    800022ca:	03048693          	addi	a3,s1,48
    800022ce:	865e                	mv	a2,s7
    800022d0:	04893583          	ld	a1,72(s2)
    800022d4:	05093503          	ld	a0,80(s2)
    800022d8:	ad4ff0ef          	jal	800015ac <copyout>
          if (addr != 0 &&
    800022dc:	02054c63          	bltz	a0,80002314 <kwait+0x94>
          pp->parent = 0;
    800022e0:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    800022e4:	8526                	mv	a0,s1
    800022e6:	85dff0ef          	jal	80001b42 <freeproc>
          release(&pp->lock);
    800022ea:	8526                	mv	a0,s1
    800022ec:	9e7fe0ef          	jal	80000cd2 <release>
          release(&wait_lock);
    800022f0:	00011517          	auipc	a0,0x11
    800022f4:	69050513          	addi	a0,a0,1680 # 80013980 <wait_lock>
    800022f8:	9dbfe0ef          	jal	80000cd2 <release>
}
    800022fc:	854e                	mv	a0,s3
    800022fe:	60a6                	ld	ra,72(sp)
    80002300:	6406                	ld	s0,64(sp)
    80002302:	74e2                	ld	s1,56(sp)
    80002304:	7942                	ld	s2,48(sp)
    80002306:	79a2                	ld	s3,40(sp)
    80002308:	7a02                	ld	s4,32(sp)
    8000230a:	6ae2                	ld	s5,24(sp)
    8000230c:	6b42                	ld	s6,16(sp)
    8000230e:	6ba2                	ld	s7,8(sp)
    80002310:	6161                	addi	sp,sp,80
    80002312:	8082                	ret
            release(&pp->lock);
    80002314:	8526                	mv	a0,s1
    80002316:	9bdfe0ef          	jal	80000cd2 <release>
            release(&wait_lock);
    8000231a:	00011517          	auipc	a0,0x11
    8000231e:	66650513          	addi	a0,a0,1638 # 80013980 <wait_lock>
    80002322:	9b1fe0ef          	jal	80000cd2 <release>
            return -1;
    80002326:	59fd                	li	s3,-1
    80002328:	bfd1                	j	800022fc <kwait+0x7c>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000232a:	1a848493          	addi	s1,s1,424
    8000232e:	03348063          	beq	s1,s3,8000234e <kwait+0xce>
      if (pp->parent == p) {
    80002332:	7c9c                	ld	a5,56(s1)
    80002334:	ff279be3          	bne	a5,s2,8000232a <kwait+0xaa>
        acquire(&pp->lock);
    80002338:	8526                	mv	a0,s1
    8000233a:	911fe0ef          	jal	80000c4a <acquire>
        if (pp->state == ZOMBIE) {
    8000233e:	4c9c                	lw	a5,24(s1)
    80002340:	f94780e3          	beq	a5,s4,800022c0 <kwait+0x40>
        release(&pp->lock);
    80002344:	8526                	mv	a0,s1
    80002346:	98dfe0ef          	jal	80000cd2 <release>
        havekids = 1;
    8000234a:	8756                	mv	a4,s5
    8000234c:	bff9                	j	8000232a <kwait+0xaa>
    if (!havekids || killed(p)) {
    8000234e:	c715                	beqz	a4,8000237a <kwait+0xfa>
    80002350:	854a                	mv	a0,s2
    80002352:	f05ff0ef          	jal	80002256 <killed>
    80002356:	e115                	bnez	a0,8000237a <kwait+0xfa>
    sleep_prepare(p); //DOC: wait-sleep
    80002358:	854a                	mv	a0,s2
    8000235a:	c83ff0ef          	jal	80001fdc <sleep_prepare>
    release(&wait_lock);
    8000235e:	855a                	mv	a0,s6
    80002360:	973fe0ef          	jal	80000cd2 <release>
    sleep();
    80002364:	cb5ff0ef          	jal	80002018 <sleep>
    acquire(&wait_lock);
    80002368:	855a                	mv	a0,s6
    8000236a:	8e1fe0ef          	jal	80000c4a <acquire>
    havekids = 0;
    8000236e:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002370:	00012497          	auipc	s1,0x12
    80002374:	a2848493          	addi	s1,s1,-1496 # 80013d98 <proc>
    80002378:	bf6d                	j	80002332 <kwait+0xb2>
      release(&wait_lock);
    8000237a:	00011517          	auipc	a0,0x11
    8000237e:	60650513          	addi	a0,a0,1542 # 80013980 <wait_lock>
    80002382:	951fe0ef          	jal	80000cd2 <release>
      return -1;
    80002386:	59fd                	li	s3,-1
    80002388:	bf95                	j	800022fc <kwait+0x7c>

000000008000238a <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    8000238a:	7179                	addi	sp,sp,-48
    8000238c:	f406                	sd	ra,40(sp)
    8000238e:	f022                	sd	s0,32(sp)
    80002390:	ec26                	sd	s1,24(sp)
    80002392:	e84a                	sd	s2,16(sp)
    80002394:	e44e                	sd	s3,8(sp)
    80002396:	e052                	sd	s4,0(sp)
    80002398:	1800                	addi	s0,sp,48
    8000239a:	84aa                	mv	s1,a0
    8000239c:	8a2e                	mv	s4,a1
    8000239e:	89b2                	mv	s3,a2
    800023a0:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800023a2:	dd0ff0ef          	jal	80001972 <myproc>
  if (user_dst) {
    800023a6:	c085                	beqz	s1,800023c6 <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    800023a8:	874a                	mv	a4,s2
    800023aa:	86ce                	mv	a3,s3
    800023ac:	8652                	mv	a2,s4
    800023ae:	652c                	ld	a1,72(a0)
    800023b0:	6928                	ld	a0,80(a0)
    800023b2:	9faff0ef          	jal	800015ac <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800023b6:	70a2                	ld	ra,40(sp)
    800023b8:	7402                	ld	s0,32(sp)
    800023ba:	64e2                	ld	s1,24(sp)
    800023bc:	6942                	ld	s2,16(sp)
    800023be:	69a2                	ld	s3,8(sp)
    800023c0:	6a02                	ld	s4,0(sp)
    800023c2:	6145                	addi	sp,sp,48
    800023c4:	8082                	ret
    memmove((char *)dst, src, len);
    800023c6:	0009061b          	sext.w	a2,s2
    800023ca:	85ce                	mv	a1,s3
    800023cc:	8552                	mv	a0,s4
    800023ce:	99dfe0ef          	jal	80000d6a <memmove>
    return 0;
    800023d2:	8526                	mv	a0,s1
    800023d4:	b7cd                	j	800023b6 <either_copyout+0x2c>

00000000800023d6 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800023d6:	7179                	addi	sp,sp,-48
    800023d8:	f406                	sd	ra,40(sp)
    800023da:	f022                	sd	s0,32(sp)
    800023dc:	ec26                	sd	s1,24(sp)
    800023de:	e84a                	sd	s2,16(sp)
    800023e0:	e44e                	sd	s3,8(sp)
    800023e2:	e052                	sd	s4,0(sp)
    800023e4:	1800                	addi	s0,sp,48
    800023e6:	8a2a                	mv	s4,a0
    800023e8:	84ae                	mv	s1,a1
    800023ea:	89b2                	mv	s3,a2
    800023ec:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800023ee:	d84ff0ef          	jal	80001972 <myproc>
  if (user_src) {
    800023f2:	c085                	beqz	s1,80002412 <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    800023f4:	874a                	mv	a4,s2
    800023f6:	86ce                	mv	a3,s3
    800023f8:	8652                	mv	a2,s4
    800023fa:	652c                	ld	a1,72(a0)
    800023fc:	6928                	ld	a0,80(a0)
    800023fe:	a74ff0ef          	jal	80001672 <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    80002402:	70a2                	ld	ra,40(sp)
    80002404:	7402                	ld	s0,32(sp)
    80002406:	64e2                	ld	s1,24(sp)
    80002408:	6942                	ld	s2,16(sp)
    8000240a:	69a2                	ld	s3,8(sp)
    8000240c:	6a02                	ld	s4,0(sp)
    8000240e:	6145                	addi	sp,sp,48
    80002410:	8082                	ret
    memmove(dst, (char *)src, len);
    80002412:	0009061b          	sext.w	a2,s2
    80002416:	85ce                	mv	a1,s3
    80002418:	8552                	mv	a0,s4
    8000241a:	951fe0ef          	jal	80000d6a <memmove>
    return 0;
    8000241e:	8526                	mv	a0,s1
    80002420:	b7cd                	j	80002402 <either_copyin+0x2c>

0000000080002422 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002422:	715d                	addi	sp,sp,-80
    80002424:	e486                	sd	ra,72(sp)
    80002426:	e0a2                	sd	s0,64(sp)
    80002428:	fc26                	sd	s1,56(sp)
    8000242a:	f84a                	sd	s2,48(sp)
    8000242c:	f44e                	sd	s3,40(sp)
    8000242e:	f052                	sd	s4,32(sp)
    80002430:	ec56                	sd	s5,24(sp)
    80002432:	e85a                	sd	s6,16(sp)
    80002434:	e45e                	sd	s7,8(sp)
    80002436:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    80002438:	00006517          	auipc	a0,0x6
    8000243c:	c4050513          	addi	a0,a0,-960 # 80008078 <etext+0x78>
    80002440:	8ecfe0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002444:	00012497          	auipc	s1,0x12
    80002448:	aac48493          	addi	s1,s1,-1364 # 80013ef0 <proc+0x158>
    8000244c:	00018917          	auipc	s2,0x18
    80002450:	4a490913          	addi	s2,s2,1188 # 8001a8f0 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002454:	4b19                	li	s6,6
      state = states[p->state];
    else
      state = "???";
    80002456:	00006997          	auipc	s3,0x6
    8000245a:	dca98993          	addi	s3,s3,-566 # 80008220 <etext+0x220>
    printk("%d %s %s", p->pid, state, p->name);
    8000245e:	00006a97          	auipc	s5,0x6
    80002462:	dcaa8a93          	addi	s5,s5,-566 # 80008228 <etext+0x228>
    printk("\n");
    80002466:	00006a17          	auipc	s4,0x6
    8000246a:	c12a0a13          	addi	s4,s4,-1006 # 80008078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000246e:	00006b97          	auipc	s7,0x6
    80002472:	302b8b93          	addi	s7,s7,770 # 80008770 <states.0>
    80002476:	a829                	j	80002490 <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002478:	edc6a583          	lw	a1,-292(a3)
    8000247c:	8556                	mv	a0,s5
    8000247e:	8aefe0ef          	jal	8000052c <printk>
    printk("\n");
    80002482:	8552                	mv	a0,s4
    80002484:	8a8fe0ef          	jal	8000052c <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002488:	1a848493          	addi	s1,s1,424
    8000248c:	03248263          	beq	s1,s2,800024b0 <procdump+0x8e>
    if (p->state == UNUSED)
    80002490:	86a6                	mv	a3,s1
    80002492:	ec04a783          	lw	a5,-320(s1)
    80002496:	dbed                	beqz	a5,80002488 <procdump+0x66>
      state = "???";
    80002498:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000249a:	fcfb6fe3          	bltu	s6,a5,80002478 <procdump+0x56>
    8000249e:	02079713          	slli	a4,a5,0x20
    800024a2:	01d75793          	srli	a5,a4,0x1d
    800024a6:	97de                	add	a5,a5,s7
    800024a8:	6390                	ld	a2,0(a5)
    800024aa:	f679                	bnez	a2,80002478 <procdump+0x56>
      state = "???";
    800024ac:	864e                	mv	a2,s3
    800024ae:	b7e9                	j	80002478 <procdump+0x56>
  }
}
    800024b0:	60a6                	ld	ra,72(sp)
    800024b2:	6406                	ld	s0,64(sp)
    800024b4:	74e2                	ld	s1,56(sp)
    800024b6:	7942                	ld	s2,48(sp)
    800024b8:	79a2                	ld	s3,40(sp)
    800024ba:	7a02                	ld	s4,32(sp)
    800024bc:	6ae2                	ld	s5,24(sp)
    800024be:	6b42                	ld	s6,16(sp)
    800024c0:	6ba2                	ld	s7,8(sp)
    800024c2:	6161                	addi	sp,sp,80
    800024c4:	8082                	ret

00000000800024c6 <kpause_proc>:

/* MODULE 1: Process Pause/Resume */
int
kpause_proc(int pid)
{
    800024c6:	711d                	addi	sp,sp,-96
    800024c8:	ec86                	sd	ra,88(sp)
    800024ca:	e8a2                	sd	s0,80(sp)
    800024cc:	ec5e                	sd	s7,24(sp)
    800024ce:	1080                	addi	s0,sp,96
  struct proc *p;

  if (pid <= 1)
    800024d0:	4785                	li	a5,1
    800024d2:	14a7de63          	bge	a5,a0,8000262e <kpause_proc+0x168>
    800024d6:	e4a6                	sd	s1,72(sp)
    800024d8:	e0ca                	sd	s2,64(sp)
    800024da:	fc4e                	sd	s3,56(sp)
    800024dc:	89aa                	mv	s3,a0
    return -1; // Cannot pause initproc (PID 1) or invalid PID

  for (p = proc; p < &proc[NPROC]; p++) {
    800024de:	00012497          	auipc	s1,0x12
    800024e2:	8ba48493          	addi	s1,s1,-1862 # 80013d98 <proc>
    800024e6:	00018917          	auipc	s2,0x18
    800024ea:	2b290913          	addi	s2,s2,690 # 8001a798 <tickslock>
    acquire(&p->lock);
    800024ee:	8526                	mv	a0,s1
    800024f0:	f5afe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    800024f4:	58dc                	lw	a5,52(s1)
    800024f6:	01378e63          	beq	a5,s3,80002512 <kpause_proc+0x4c>
          release(&p->lock);
          for (volatile int d = 0; d < 1000; d++) ;
        }
      }
    }
    release(&p->lock);
    800024fa:	8526                	mv	a0,s1
    800024fc:	fd6fe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002500:	1a848493          	addi	s1,s1,424
    80002504:	ff2495e3          	bne	s1,s2,800024ee <kpause_proc+0x28>
  }
  return -1;
    80002508:	5bfd                	li	s7,-1
    8000250a:	64a6                	ld	s1,72(sp)
    8000250c:	6906                	ld	s2,64(sp)
    8000250e:	79e2                	ld	s3,56(sp)
    80002510:	a0dd                	j	800025f6 <kpause_proc+0x130>
      if (p->state != RUNNABLE && p->state != RUNNING && p->state != SLEEPING) {
    80002512:	4c9c                	lw	a5,24(s1)
    80002514:	37f9                	addiw	a5,a5,-2
    80002516:	4709                	li	a4,2
    80002518:	08f76163          	bltu	a4,a5,8000259a <kpause_proc+0xd4>
      if (p->paused || p->state == PAUSED) {
    8000251c:	02c4ab83          	lw	s7,44(s1)
    80002520:	080b9563          	bnez	s7,800025aa <kpause_proc+0xe4>
      p->paused = 1;
    80002524:	4785                	li	a5,1
    80002526:	d4dc                	sw	a5,44(s1)
      if (p == myproc()) {
    80002528:	c4aff0ef          	jal	80001972 <myproc>
    8000252c:	08950763          	beq	a0,s1,800025ba <kpause_proc+0xf4>
      } else if (p->state == RUNNABLE) {
    80002530:	4c98                	lw	a4,24(s1)
    80002532:	478d                	li	a5,3
    80002534:	08f70e63          	beq	a4,a5,800025d0 <kpause_proc+0x10a>
    80002538:	f852                	sd	s4,48(sp)
    8000253a:	f456                	sd	s5,40(sp)
    8000253c:	f05a                	sd	s6,32(sp)
        release(&p->lock);
    8000253e:	8526                	mv	a0,s1
    80002540:	f92fe0ef          	jal	80000cd2 <release>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    80002544:	4a15                	li	s4,5
          if (p->state == PAUSED) {
    80002546:	4a99                	li	s5,6
          if (p->state == RUNNABLE) {
    80002548:	4b0d                	li	s6,3
          for (volatile int d = 0; d < 1000; d++) ;
    8000254a:	3e700913          	li	s2,999
          acquire(&p->lock);
    8000254e:	8526                	mv	a0,s1
    80002550:	efafe0ef          	jal	80000c4a <acquire>
          if (p->pid != pid || p->state == ZOMBIE || p->killed) {
    80002554:	58dc                	lw	a5,52(s1)
    80002556:	09379663          	bne	a5,s3,800025e2 <kpause_proc+0x11c>
    8000255a:	4c9c                	lw	a5,24(s1)
    8000255c:	09478363          	beq	a5,s4,800025e2 <kpause_proc+0x11c>
    80002560:	0284ab83          	lw	s7,40(s1)
    80002564:	060b9f63          	bnez	s7,800025e2 <kpause_proc+0x11c>
          if (p->state == PAUSED) {
    80002568:	09578d63          	beq	a5,s5,80002602 <kpause_proc+0x13c>
          if (p->state == RUNNABLE) {
    8000256c:	0b678563          	beq	a5,s6,80002616 <kpause_proc+0x150>
          release(&p->lock);
    80002570:	8526                	mv	a0,s1
    80002572:	f60fe0ef          	jal	80000cd2 <release>
          for (volatile int d = 0; d < 1000; d++) ;
    80002576:	fa042623          	sw	zero,-84(s0)
    8000257a:	fac42783          	lw	a5,-84(s0)
    8000257e:	2781                	sext.w	a5,a5
    80002580:	fcf947e3          	blt	s2,a5,8000254e <kpause_proc+0x88>
    80002584:	fac42783          	lw	a5,-84(s0)
    80002588:	2785                	addiw	a5,a5,1
    8000258a:	faf42623          	sw	a5,-84(s0)
    8000258e:	fac42783          	lw	a5,-84(s0)
    80002592:	2781                	sext.w	a5,a5
    80002594:	fef958e3          	bge	s2,a5,80002584 <kpause_proc+0xbe>
    80002598:	bf5d                	j	8000254e <kpause_proc+0x88>
        release(&p->lock);
    8000259a:	8526                	mv	a0,s1
    8000259c:	f36fe0ef          	jal	80000cd2 <release>
        return -1; // Cannot pause if not in an active state (e.g. ZOMBIE or UNUSED)
    800025a0:	5bfd                	li	s7,-1
    800025a2:	64a6                	ld	s1,72(sp)
    800025a4:	6906                	ld	s2,64(sp)
    800025a6:	79e2                	ld	s3,56(sp)
    800025a8:	a0b9                	j	800025f6 <kpause_proc+0x130>
        release(&p->lock);
    800025aa:	8526                	mv	a0,s1
    800025ac:	f26fe0ef          	jal	80000cd2 <release>
        return -1; // Process is already paused or pause requested
    800025b0:	5bfd                	li	s7,-1
    800025b2:	64a6                	ld	s1,72(sp)
    800025b4:	6906                	ld	s2,64(sp)
    800025b6:	79e2                	ld	s3,56(sp)
    800025b8:	a83d                	j	800025f6 <kpause_proc+0x130>
        p->state = PAUSED;
    800025ba:	4799                	li	a5,6
    800025bc:	cc9c                	sw	a5,24(s1)
        sched();
    800025be:	905ff0ef          	jal	80001ec2 <sched>
        release(&p->lock);
    800025c2:	8526                	mv	a0,s1
    800025c4:	f0efe0ef          	jal	80000cd2 <release>
        return 0;
    800025c8:	64a6                	ld	s1,72(sp)
    800025ca:	6906                	ld	s2,64(sp)
    800025cc:	79e2                	ld	s3,56(sp)
    800025ce:	a025                	j	800025f6 <kpause_proc+0x130>
        p->state = PAUSED;
    800025d0:	4799                	li	a5,6
    800025d2:	cc9c                	sw	a5,24(s1)
        release(&p->lock);
    800025d4:	8526                	mv	a0,s1
    800025d6:	efcfe0ef          	jal	80000cd2 <release>
        return 0;
    800025da:	64a6                	ld	s1,72(sp)
    800025dc:	6906                	ld	s2,64(sp)
    800025de:	79e2                	ld	s3,56(sp)
    800025e0:	a819                	j	800025f6 <kpause_proc+0x130>
            release(&p->lock);
    800025e2:	8526                	mv	a0,s1
    800025e4:	eeefe0ef          	jal	80000cd2 <release>
            return -1;
    800025e8:	5bfd                	li	s7,-1
    800025ea:	64a6                	ld	s1,72(sp)
    800025ec:	6906                	ld	s2,64(sp)
    800025ee:	79e2                	ld	s3,56(sp)
    800025f0:	7a42                	ld	s4,48(sp)
    800025f2:	7aa2                	ld	s5,40(sp)
    800025f4:	7b02                	ld	s6,32(sp)
}
    800025f6:	855e                	mv	a0,s7
    800025f8:	60e6                	ld	ra,88(sp)
    800025fa:	6446                	ld	s0,80(sp)
    800025fc:	6be2                	ld	s7,24(sp)
    800025fe:	6125                	addi	sp,sp,96
    80002600:	8082                	ret
            release(&p->lock);
    80002602:	8526                	mv	a0,s1
    80002604:	ecefe0ef          	jal	80000cd2 <release>
            return 0;
    80002608:	64a6                	ld	s1,72(sp)
    8000260a:	6906                	ld	s2,64(sp)
    8000260c:	79e2                	ld	s3,56(sp)
    8000260e:	7a42                	ld	s4,48(sp)
    80002610:	7aa2                	ld	s5,40(sp)
    80002612:	7b02                	ld	s6,32(sp)
    80002614:	b7cd                	j	800025f6 <kpause_proc+0x130>
            p->state = PAUSED;
    80002616:	4799                	li	a5,6
    80002618:	cc9c                	sw	a5,24(s1)
            release(&p->lock);
    8000261a:	8526                	mv	a0,s1
    8000261c:	eb6fe0ef          	jal	80000cd2 <release>
            return 0;
    80002620:	64a6                	ld	s1,72(sp)
    80002622:	6906                	ld	s2,64(sp)
    80002624:	79e2                	ld	s3,56(sp)
    80002626:	7a42                	ld	s4,48(sp)
    80002628:	7aa2                	ld	s5,40(sp)
    8000262a:	7b02                	ld	s6,32(sp)
    8000262c:	b7e9                	j	800025f6 <kpause_proc+0x130>
    return -1; // Cannot pause initproc (PID 1) or invalid PID
    8000262e:	5bfd                	li	s7,-1
    80002630:	b7d9                	j	800025f6 <kpause_proc+0x130>

0000000080002632 <kresume_proc>:
int
kresume_proc(int pid)
{
  struct proc *p;

  if (pid <= 0)
    80002632:	06a05963          	blez	a0,800026a4 <kresume_proc+0x72>
{
    80002636:	7179                	addi	sp,sp,-48
    80002638:	f406                	sd	ra,40(sp)
    8000263a:	f022                	sd	s0,32(sp)
    8000263c:	ec26                	sd	s1,24(sp)
    8000263e:	e84a                	sd	s2,16(sp)
    80002640:	e44e                	sd	s3,8(sp)
    80002642:	1800                	addi	s0,sp,48
    80002644:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002646:	00011497          	auipc	s1,0x11
    8000264a:	75248493          	addi	s1,s1,1874 # 80013d98 <proc>
    8000264e:	00018997          	auipc	s3,0x18
    80002652:	14a98993          	addi	s3,s3,330 # 8001a798 <tickslock>
    acquire(&p->lock);
    80002656:	8526                	mv	a0,s1
    80002658:	df2fe0ef          	jal	80000c4a <acquire>
    if (p->pid == pid) {
    8000265c:	58dc                	lw	a5,52(s1)
    8000265e:	01278b63          	beq	a5,s2,80002674 <kresume_proc+0x42>
      p->paused = 0;
      p->state = RUNNABLE;
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002662:	8526                	mv	a0,s1
    80002664:	e6efe0ef          	jal	80000cd2 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002668:	1a848493          	addi	s1,s1,424
    8000266c:	ff3495e3          	bne	s1,s3,80002656 <kresume_proc+0x24>
  }
  return -1;
    80002670:	557d                	li	a0,-1
    80002672:	a829                	j	8000268c <kresume_proc+0x5a>
      if (p->state != PAUSED) {
    80002674:	4c98                	lw	a4,24(s1)
    80002676:	4799                	li	a5,6
    80002678:	02f71163          	bne	a4,a5,8000269a <kresume_proc+0x68>
      p->paused = 0;
    8000267c:	0204a623          	sw	zero,44(s1)
      p->state = RUNNABLE;
    80002680:	478d                	li	a5,3
    80002682:	cc9c                	sw	a5,24(s1)
      release(&p->lock);
    80002684:	8526                	mv	a0,s1
    80002686:	e4cfe0ef          	jal	80000cd2 <release>
      return 0;
    8000268a:	4501                	li	a0,0
}
    8000268c:	70a2                	ld	ra,40(sp)
    8000268e:	7402                	ld	s0,32(sp)
    80002690:	64e2                	ld	s1,24(sp)
    80002692:	6942                	ld	s2,16(sp)
    80002694:	69a2                	ld	s3,8(sp)
    80002696:	6145                	addi	sp,sp,48
    80002698:	8082                	ret
        release(&p->lock);
    8000269a:	8526                	mv	a0,s1
    8000269c:	e36fe0ef          	jal	80000cd2 <release>
        return -1; // Process is not in PAUSED state
    800026a0:	557d                	li	a0,-1
    800026a2:	b7ed                	j	8000268c <kresume_proc+0x5a>
    return -1;
    800026a4:	557d                	li	a0,-1
}
    800026a6:	8082                	ret

00000000800026a8 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    800026a8:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    800026ac:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    800026b0:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    800026b2:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    800026b4:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    800026b8:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800026bc:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800026c0:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800026c4:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800026c8:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800026cc:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800026d0:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800026d4:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800026d8:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800026dc:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800026e0:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800026e4:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800026e6:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800026e8:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800026ec:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800026f0:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800026f4:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800026f8:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800026fc:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    80002700:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    80002704:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80002708:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    8000270c:	0685bd83          	ld	s11,104(a1)
        
        ret
    80002710:	8082                	ret

0000000080002712 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002712:	1141                	addi	sp,sp,-16
    80002714:	e406                	sd	ra,8(sp)
    80002716:	e022                	sd	s0,0(sp)
    80002718:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    8000271a:	00006597          	auipc	a1,0x6
    8000271e:	b5658593          	addi	a1,a1,-1194 # 80008270 <etext+0x270>
    80002722:	00018517          	auipc	a0,0x18
    80002726:	07650513          	addi	a0,a0,118 # 8001a798 <tickslock>
    8000272a:	ca0fe0ef          	jal	80000bca <initlock>
}
    8000272e:	60a2                	ld	ra,8(sp)
    80002730:	6402                	ld	s0,0(sp)
    80002732:	0141                	addi	sp,sp,16
    80002734:	8082                	ret

0000000080002736 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002736:	1141                	addi	sp,sp,-16
    80002738:	e406                	sd	ra,8(sp)
    8000273a:	e022                	sd	s0,0(sp)
    8000273c:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    8000273e:	00003797          	auipc	a5,0x3
    80002742:	3b278793          	addi	a5,a5,946 # 80005af0 <kernelvec>
    80002746:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    8000274a:	60a2                	ld	ra,8(sp)
    8000274c:	6402                	ld	s0,0(sp)
    8000274e:	0141                	addi	sp,sp,16
    80002750:	8082                	ret

0000000080002752 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002752:	1141                	addi	sp,sp,-16
    80002754:	e406                	sd	ra,8(sp)
    80002756:	e022                	sd	s0,0(sp)
    80002758:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000275a:	a18ff0ef          	jal	80001972 <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    8000275e:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002762:	04000737          	lui	a4,0x4000
    80002766:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80002768:	0732                	slli	a4,a4,0xc
    8000276a:	00005797          	auipc	a5,0x5
    8000276e:	89678793          	addi	a5,a5,-1898 # 80007000 <_trampoline>
    80002772:	00005697          	auipc	a3,0x5
    80002776:	88e68693          	addi	a3,a3,-1906 # 80007000 <_trampoline>
    8000277a:	8f95                	sub	a5,a5,a3
    8000277c:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    8000277e:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002782:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    80002784:	18002773          	csrr	a4,satp
    80002788:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    8000278a:	6d38                	ld	a4,88(a0)
    8000278c:	613c                	ld	a5,64(a0)
    8000278e:	6685                	lui	a3,0x1
    80002790:	97b6                	add	a5,a5,a3
    80002792:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002794:	6d3c                	ld	a5,88(a0)
    80002796:	00000717          	auipc	a4,0x0
    8000279a:	0fc70713          	addi	a4,a4,252 # 80002892 <usertrap>
    8000279e:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    800027a0:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    800027a2:	8712                	mv	a4,tp
    800027a4:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800027a6:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800027aa:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800027ae:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800027b2:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800027b6:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    800027b8:	6f9c                	ld	a5,24(a5)
    800027ba:	14179073          	csrw	sepc,a5
}
    800027be:	60a2                	ld	ra,8(sp)
    800027c0:	6402                	ld	s0,0(sp)
    800027c2:	0141                	addi	sp,sp,16
    800027c4:	8082                	ret

00000000800027c6 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800027c6:	1141                	addi	sp,sp,-16
    800027c8:	e406                	sd	ra,8(sp)
    800027ca:	e022                	sd	s0,0(sp)
    800027cc:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    800027ce:	970ff0ef          	jal	8000193e <cpuid>
    800027d2:	cd11                	beqz	a0,800027ee <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    800027d4:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800027d8:	000f4737          	lui	a4,0xf4
    800027dc:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800027e0:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800027e2:	14d79073          	csrw	stimecmp,a5
}
    800027e6:	60a2                	ld	ra,8(sp)
    800027e8:	6402                	ld	s0,0(sp)
    800027ea:	0141                	addi	sp,sp,16
    800027ec:	8082                	ret
    acquire(&tickslock);
    800027ee:	00018517          	auipc	a0,0x18
    800027f2:	faa50513          	addi	a0,a0,-86 # 8001a798 <tickslock>
    800027f6:	c54fe0ef          	jal	80000c4a <acquire>
    ticks++;
    800027fa:	00009717          	auipc	a4,0x9
    800027fe:	06e70713          	addi	a4,a4,110 # 8000b868 <ticks>
    80002802:	431c                	lw	a5,0(a4)
    80002804:	2785                	addiw	a5,a5,1
    80002806:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    80002808:	853a                	mv	a0,a4
    8000280a:	83fff0ef          	jal	80002048 <wakeup>
    release(&tickslock);
    8000280e:	00018517          	auipc	a0,0x18
    80002812:	f8a50513          	addi	a0,a0,-118 # 8001a798 <tickslock>
    80002816:	cbcfe0ef          	jal	80000cd2 <release>
    8000281a:	bf6d                	j	800027d4 <clockintr+0xe>

000000008000281c <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000281c:	1101                	addi	sp,sp,-32
    8000281e:	ec06                	sd	ra,24(sp)
    80002820:	e822                	sd	s0,16(sp)
    80002822:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    80002824:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    80002828:	57fd                	li	a5,-1
    8000282a:	17fe                	slli	a5,a5,0x3f
    8000282c:	07a5                	addi	a5,a5,9
    8000282e:	00f70c63          	beq	a4,a5,80002846 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    80002832:	57fd                	li	a5,-1
    80002834:	17fe                	slli	a5,a5,0x3f
    80002836:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80002838:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    8000283a:	04f70863          	beq	a4,a5,8000288a <devintr+0x6e>
  }
}
    8000283e:	60e2                	ld	ra,24(sp)
    80002840:	6442                	ld	s0,16(sp)
    80002842:	6105                	addi	sp,sp,32
    80002844:	8082                	ret
    80002846:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002848:	356030ef          	jal	80005b9e <plic_claim>
    8000284c:	872a                	mv	a4,a0
    8000284e:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80002850:	47a9                	li	a5,10
    80002852:	00f50963          	beq	a0,a5,80002864 <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    80002856:	4785                	li	a5,1
    80002858:	00f50963          	beq	a0,a5,8000286a <devintr+0x4e>
    return 1;
    8000285c:	4505                	li	a0,1
    } else if (irq) {
    8000285e:	eb09                	bnez	a4,80002870 <devintr+0x54>
    80002860:	64a2                	ld	s1,8(sp)
    80002862:	bff1                	j	8000283e <devintr+0x22>
      uartintr();
    80002864:	9acfe0ef          	jal	80000a10 <uartintr>
    if (irq)
    80002868:	a819                	j	8000287e <devintr+0x62>
      virtio_disk_intr();
    8000286a:	7f0030ef          	jal	8000605a <virtio_disk_intr>
    if (irq)
    8000286e:	a801                	j	8000287e <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    80002870:	85ba                	mv	a1,a4
    80002872:	00006517          	auipc	a0,0x6
    80002876:	a0650513          	addi	a0,a0,-1530 # 80008278 <etext+0x278>
    8000287a:	cb3fd0ef          	jal	8000052c <printk>
      plic_complete(irq);
    8000287e:	8526                	mv	a0,s1
    80002880:	340030ef          	jal	80005bc0 <plic_complete>
    return 1;
    80002884:	4505                	li	a0,1
    80002886:	64a2                	ld	s1,8(sp)
    80002888:	bf5d                	j	8000283e <devintr+0x22>
    clockintr();
    8000288a:	f3dff0ef          	jal	800027c6 <clockintr>
    return 2;
    8000288e:	4509                	li	a0,2
    80002890:	b77d                	j	8000283e <devintr+0x22>

0000000080002892 <usertrap>:
{
    80002892:	1101                	addi	sp,sp,-32
    80002894:	ec06                	sd	ra,24(sp)
    80002896:	e822                	sd	s0,16(sp)
    80002898:	e426                	sd	s1,8(sp)
    8000289a:	e04a                	sd	s2,0(sp)
    8000289c:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    8000289e:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    800028a2:	1007f793          	andi	a5,a5,256
    800028a6:	eba5                	bnez	a5,80002916 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    800028a8:	00003797          	auipc	a5,0x3
    800028ac:	24878793          	addi	a5,a5,584 # 80005af0 <kernelvec>
    800028b0:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800028b4:	8beff0ef          	jal	80001972 <myproc>
    800028b8:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800028ba:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028bc:	14102773          	csrr	a4,sepc
    800028c0:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    800028c2:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    800028c6:	47a1                	li	a5,8
    800028c8:	04f70d63          	beq	a4,a5,80002922 <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    800028cc:	f51ff0ef          	jal	8000281c <devintr>
    800028d0:	892a                	mv	s2,a0
    800028d2:	e525                	bnez	a0,8000293a <usertrap+0xa8>
    800028d4:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800028d8:	47bd                	li	a5,15
    800028da:	08f70e63          	beq	a4,a5,80002976 <usertrap+0xe4>
    800028de:	14202773          	csrr	a4,scause
    800028e2:	47b5                	li	a5,13
    800028e4:	08f70963          	beq	a4,a5,80002976 <usertrap+0xe4>
    800028e8:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800028ec:	58d0                	lw	a2,52(s1)
    800028ee:	00006517          	auipc	a0,0x6
    800028f2:	9ca50513          	addi	a0,a0,-1590 # 800082b8 <etext+0x2b8>
    800028f6:	c37fd0ef          	jal	8000052c <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    800028fa:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    800028fe:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80002902:	00006517          	auipc	a0,0x6
    80002906:	9e650513          	addi	a0,a0,-1562 # 800082e8 <etext+0x2e8>
    8000290a:	c23fd0ef          	jal	8000052c <printk>
    setkilled(p);
    8000290e:	8526                	mv	a0,s1
    80002910:	911ff0ef          	jal	80002220 <setkilled>
    80002914:	a01d                	j	8000293a <usertrap+0xa8>
    panic("usertrap: not from user mode");
    80002916:	00006517          	auipc	a0,0x6
    8000291a:	98250513          	addi	a0,a0,-1662 # 80008298 <etext+0x298>
    8000291e:	f39fd0ef          	jal	80000856 <panic>
    if (killed(p))
    80002922:	935ff0ef          	jal	80002256 <killed>
    80002926:	e521                	bnez	a0,8000296e <usertrap+0xdc>
    p->trapframe->epc += 4;
    80002928:	6cb8                	ld	a4,88(s1)
    8000292a:	6f1c                	ld	a5,24(a4)
    8000292c:	0791                	addi	a5,a5,4
    8000292e:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80002930:	10016073          	csrsi	sstatus,2
    syscall();
    80002934:	256000ef          	jal	80002b8a <syscall>
  int which_dev = 0;
    80002938:	4901                	li	s2,0
  if (killed(p))
    8000293a:	8526                	mv	a0,s1
    8000293c:	91bff0ef          	jal	80002256 <killed>
    80002940:	e921                	bnez	a0,80002990 <usertrap+0xfe>
  if (p->paused)
    80002942:	54dc                	lw	a5,44(s1)
    80002944:	ebb1                	bnez	a5,80002998 <usertrap+0x106>
  else if (which_dev == 2)
    80002946:	4789                	li	a5,2
    80002948:	04f90b63          	beq	s2,a5,8000299e <usertrap+0x10c>
  if (killed(p))
    8000294c:	8526                	mv	a0,s1
    8000294e:	909ff0ef          	jal	80002256 <killed>
    80002952:	e929                	bnez	a0,800029a4 <usertrap+0x112>
  prepare_return();
    80002954:	dffff0ef          	jal	80002752 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002958:	68a8                	ld	a0,80(s1)
    8000295a:	8131                	srli	a0,a0,0xc
}
    8000295c:	57fd                	li	a5,-1
    8000295e:	17fe                	slli	a5,a5,0x3f
    80002960:	8d5d                	or	a0,a0,a5
    80002962:	60e2                	ld	ra,24(sp)
    80002964:	6442                	ld	s0,16(sp)
    80002966:	64a2                	ld	s1,8(sp)
    80002968:	6902                	ld	s2,0(sp)
    8000296a:	6105                	addi	sp,sp,32
    8000296c:	8082                	ret
      kexit(-1);
    8000296e:	557d                	li	a0,-1
    80002970:	f94ff0ef          	jal	80002104 <kexit>
    80002974:	bf55                	j	80002928 <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    80002976:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    8000297a:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    8000297e:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80002980:	0016b693          	seqz	a3,a3
    80002984:	64ac                	ld	a1,72(s1)
    80002986:	68a8                	ld	a0,80(s1)
    80002988:	ba9fe0ef          	jal	80001530 <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    8000298c:	f55d                	bnez	a0,8000293a <usertrap+0xa8>
    8000298e:	bfa9                	j	800028e8 <usertrap+0x56>
    kexit(-1);
    80002990:	557d                	li	a0,-1
    80002992:	f72ff0ef          	jal	80002104 <kexit>
    80002996:	b775                	j	80002942 <usertrap+0xb0>
    pause_yield();
    80002998:	e12ff0ef          	jal	80001faa <pause_yield>
    8000299c:	bf45                	j	8000294c <usertrap+0xba>
    yield();
    8000299e:	de0ff0ef          	jal	80001f7e <yield>
    800029a2:	b76d                	j	8000294c <usertrap+0xba>
    kexit(-1);
    800029a4:	557d                	li	a0,-1
    800029a6:	f5eff0ef          	jal	80002104 <kexit>
    800029aa:	b76d                	j	80002954 <usertrap+0xc2>

00000000800029ac <kerneltrap>:
{
    800029ac:	7179                	addi	sp,sp,-48
    800029ae:	f406                	sd	ra,40(sp)
    800029b0:	f022                	sd	s0,32(sp)
    800029b2:	ec26                	sd	s1,24(sp)
    800029b4:	e84a                	sd	s2,16(sp)
    800029b6:	e44e                	sd	s3,8(sp)
    800029b8:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    800029ba:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800029be:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    800029c2:	142027f3          	csrr	a5,scause
    800029c6:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    800029c8:	1004f793          	andi	a5,s1,256
    800029cc:	c795                	beqz	a5,800029f8 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800029ce:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800029d2:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    800029d4:	eb85                	bnez	a5,80002a04 <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    800029d6:	e47ff0ef          	jal	8000281c <devintr>
    800029da:	c91d                	beqz	a0,80002a10 <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    800029dc:	4789                	li	a5,2
    800029de:	04f50a63          	beq	a0,a5,80002a32 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    800029e2:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800029e6:	10049073          	csrw	sstatus,s1
}
    800029ea:	70a2                	ld	ra,40(sp)
    800029ec:	7402                	ld	s0,32(sp)
    800029ee:	64e2                	ld	s1,24(sp)
    800029f0:	6942                	ld	s2,16(sp)
    800029f2:	69a2                	ld	s3,8(sp)
    800029f4:	6145                	addi	sp,sp,48
    800029f6:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800029f8:	00006517          	auipc	a0,0x6
    800029fc:	91850513          	addi	a0,a0,-1768 # 80008310 <etext+0x310>
    80002a00:	e57fd0ef          	jal	80000856 <panic>
    panic("kerneltrap: interrupts enabled");
    80002a04:	00006517          	auipc	a0,0x6
    80002a08:	93450513          	addi	a0,a0,-1740 # 80008338 <etext+0x338>
    80002a0c:	e4bfd0ef          	jal	80000856 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002a10:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002a14:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80002a18:	85ce                	mv	a1,s3
    80002a1a:	00006517          	auipc	a0,0x6
    80002a1e:	93e50513          	addi	a0,a0,-1730 # 80008358 <etext+0x358>
    80002a22:	b0bfd0ef          	jal	8000052c <printk>
    panic("kerneltrap");
    80002a26:	00006517          	auipc	a0,0x6
    80002a2a:	95a50513          	addi	a0,a0,-1702 # 80008380 <etext+0x380>
    80002a2e:	e29fd0ef          	jal	80000856 <panic>
  if (which_dev == 2 && myproc() != 0)
    80002a32:	f41fe0ef          	jal	80001972 <myproc>
    80002a36:	d555                	beqz	a0,800029e2 <kerneltrap+0x36>
    yield();
    80002a38:	d46ff0ef          	jal	80001f7e <yield>
    80002a3c:	b75d                	j	800029e2 <kerneltrap+0x36>

0000000080002a3e <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002a3e:	1101                	addi	sp,sp,-32
    80002a40:	ec06                	sd	ra,24(sp)
    80002a42:	e822                	sd	s0,16(sp)
    80002a44:	e426                	sd	s1,8(sp)
    80002a46:	1000                	addi	s0,sp,32
    80002a48:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002a4a:	f29fe0ef          	jal	80001972 <myproc>
  switch (n) {
    80002a4e:	4795                	li	a5,5
    80002a50:	0497e163          	bltu	a5,s1,80002a92 <argraw+0x54>
    80002a54:	048a                	slli	s1,s1,0x2
    80002a56:	00006717          	auipc	a4,0x6
    80002a5a:	d5270713          	addi	a4,a4,-686 # 800087a8 <states.0+0x38>
    80002a5e:	94ba                	add	s1,s1,a4
    80002a60:	409c                	lw	a5,0(s1)
    80002a62:	97ba                	add	a5,a5,a4
    80002a64:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002a66:	6d3c                	ld	a5,88(a0)
    80002a68:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002a6a:	60e2                	ld	ra,24(sp)
    80002a6c:	6442                	ld	s0,16(sp)
    80002a6e:	64a2                	ld	s1,8(sp)
    80002a70:	6105                	addi	sp,sp,32
    80002a72:	8082                	ret
    return p->trapframe->a1;
    80002a74:	6d3c                	ld	a5,88(a0)
    80002a76:	7fa8                	ld	a0,120(a5)
    80002a78:	bfcd                	j	80002a6a <argraw+0x2c>
    return p->trapframe->a2;
    80002a7a:	6d3c                	ld	a5,88(a0)
    80002a7c:	63c8                	ld	a0,128(a5)
    80002a7e:	b7f5                	j	80002a6a <argraw+0x2c>
    return p->trapframe->a3;
    80002a80:	6d3c                	ld	a5,88(a0)
    80002a82:	67c8                	ld	a0,136(a5)
    80002a84:	b7dd                	j	80002a6a <argraw+0x2c>
    return p->trapframe->a4;
    80002a86:	6d3c                	ld	a5,88(a0)
    80002a88:	6bc8                	ld	a0,144(a5)
    80002a8a:	b7c5                	j	80002a6a <argraw+0x2c>
    return p->trapframe->a5;
    80002a8c:	6d3c                	ld	a5,88(a0)
    80002a8e:	6fc8                	ld	a0,152(a5)
    80002a90:	bfe9                	j	80002a6a <argraw+0x2c>
  panic("argraw");
    80002a92:	00006517          	auipc	a0,0x6
    80002a96:	8fe50513          	addi	a0,a0,-1794 # 80008390 <etext+0x390>
    80002a9a:	dbdfd0ef          	jal	80000856 <panic>

0000000080002a9e <fetchaddr>:
{
    80002a9e:	1101                	addi	sp,sp,-32
    80002aa0:	ec06                	sd	ra,24(sp)
    80002aa2:	e822                	sd	s0,16(sp)
    80002aa4:	e426                	sd	s1,8(sp)
    80002aa6:	e04a                	sd	s2,0(sp)
    80002aa8:	1000                	addi	s0,sp,32
    80002aaa:	84aa                	mv	s1,a0
    80002aac:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002aae:	ec5fe0ef          	jal	80001972 <myproc>
  if (addr >= p->sz ||
    80002ab2:	652c                	ld	a1,72(a0)
    80002ab4:	02b4f663          	bgeu	s1,a1,80002ae0 <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002ab8:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80002abc:	02f5e463          	bltu	a1,a5,80002ae4 <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002ac0:	4721                	li	a4,8
    80002ac2:	86a6                	mv	a3,s1
    80002ac4:	864a                	mv	a2,s2
    80002ac6:	6928                	ld	a0,80(a0)
    80002ac8:	babfe0ef          	jal	80001672 <copyin>
    80002acc:	00a03533          	snez	a0,a0
    80002ad0:	40a0053b          	negw	a0,a0
}
    80002ad4:	60e2                	ld	ra,24(sp)
    80002ad6:	6442                	ld	s0,16(sp)
    80002ad8:	64a2                	ld	s1,8(sp)
    80002ada:	6902                	ld	s2,0(sp)
    80002adc:	6105                	addi	sp,sp,32
    80002ade:	8082                	ret
    return -1;
    80002ae0:	557d                	li	a0,-1
    80002ae2:	bfcd                	j	80002ad4 <fetchaddr+0x36>
    80002ae4:	557d                	li	a0,-1
    80002ae6:	b7fd                	j	80002ad4 <fetchaddr+0x36>

0000000080002ae8 <fetchstr>:
{
    80002ae8:	7179                	addi	sp,sp,-48
    80002aea:	f406                	sd	ra,40(sp)
    80002aec:	f022                	sd	s0,32(sp)
    80002aee:	ec26                	sd	s1,24(sp)
    80002af0:	e84a                	sd	s2,16(sp)
    80002af2:	e44e                	sd	s3,8(sp)
    80002af4:	1800                	addi	s0,sp,48
    80002af6:	89aa                	mv	s3,a0
    80002af8:	84ae                	mv	s1,a1
    80002afa:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002afc:	e77fe0ef          	jal	80001972 <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80002b00:	874a                	mv	a4,s2
    80002b02:	86ce                	mv	a3,s3
    80002b04:	8626                	mv	a2,s1
    80002b06:	652c                	ld	a1,72(a0)
    80002b08:	6928                	ld	a0,80(a0)
    80002b0a:	c05fe0ef          	jal	8000170e <copyinstr>
    80002b0e:	00054c63          	bltz	a0,80002b26 <fetchstr+0x3e>
  return strlen(buf);
    80002b12:	8526                	mv	a0,s1
    80002b14:	b80fe0ef          	jal	80000e94 <strlen>
}
    80002b18:	70a2                	ld	ra,40(sp)
    80002b1a:	7402                	ld	s0,32(sp)
    80002b1c:	64e2                	ld	s1,24(sp)
    80002b1e:	6942                	ld	s2,16(sp)
    80002b20:	69a2                	ld	s3,8(sp)
    80002b22:	6145                	addi	sp,sp,48
    80002b24:	8082                	ret
    return -1;
    80002b26:	557d                	li	a0,-1
    80002b28:	bfc5                	j	80002b18 <fetchstr+0x30>

0000000080002b2a <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002b2a:	1101                	addi	sp,sp,-32
    80002b2c:	ec06                	sd	ra,24(sp)
    80002b2e:	e822                	sd	s0,16(sp)
    80002b30:	e426                	sd	s1,8(sp)
    80002b32:	1000                	addi	s0,sp,32
    80002b34:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b36:	f09ff0ef          	jal	80002a3e <argraw>
    80002b3a:	c088                	sw	a0,0(s1)
}
    80002b3c:	60e2                	ld	ra,24(sp)
    80002b3e:	6442                	ld	s0,16(sp)
    80002b40:	64a2                	ld	s1,8(sp)
    80002b42:	6105                	addi	sp,sp,32
    80002b44:	8082                	ret

0000000080002b46 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002b46:	1101                	addi	sp,sp,-32
    80002b48:	ec06                	sd	ra,24(sp)
    80002b4a:	e822                	sd	s0,16(sp)
    80002b4c:	e426                	sd	s1,8(sp)
    80002b4e:	1000                	addi	s0,sp,32
    80002b50:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b52:	eedff0ef          	jal	80002a3e <argraw>
    80002b56:	e088                	sd	a0,0(s1)
}
    80002b58:	60e2                	ld	ra,24(sp)
    80002b5a:	6442                	ld	s0,16(sp)
    80002b5c:	64a2                	ld	s1,8(sp)
    80002b5e:	6105                	addi	sp,sp,32
    80002b60:	8082                	ret

0000000080002b62 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002b62:	1101                	addi	sp,sp,-32
    80002b64:	ec06                	sd	ra,24(sp)
    80002b66:	e822                	sd	s0,16(sp)
    80002b68:	e426                	sd	s1,8(sp)
    80002b6a:	e04a                	sd	s2,0(sp)
    80002b6c:	1000                	addi	s0,sp,32
    80002b6e:	892e                	mv	s2,a1
    80002b70:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002b72:	ecdff0ef          	jal	80002a3e <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002b76:	8626                	mv	a2,s1
    80002b78:	85ca                	mv	a1,s2
    80002b7a:	f6fff0ef          	jal	80002ae8 <fetchstr>
}
    80002b7e:	60e2                	ld	ra,24(sp)
    80002b80:	6442                	ld	s0,16(sp)
    80002b82:	64a2                	ld	s1,8(sp)
    80002b84:	6902                	ld	s2,0(sp)
    80002b86:	6105                	addi	sp,sp,32
    80002b88:	8082                	ret

0000000080002b8a <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80002b8a:	1101                	addi	sp,sp,-32
    80002b8c:	ec06                	sd	ra,24(sp)
    80002b8e:	e822                	sd	s0,16(sp)
    80002b90:	e426                	sd	s1,8(sp)
    80002b92:	e04a                	sd	s2,0(sp)
    80002b94:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002b96:	dddfe0ef          	jal	80001972 <myproc>
    80002b9a:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002b9c:	05853903          	ld	s2,88(a0)
    80002ba0:	0a893783          	ld	a5,168(s2)
    80002ba4:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002ba8:	37fd                	addiw	a5,a5,-1
    80002baa:	4771                	li	a4,28
    80002bac:	00f76f63          	bltu	a4,a5,80002bca <syscall+0x40>
    80002bb0:	00369713          	slli	a4,a3,0x3
    80002bb4:	00006797          	auipc	a5,0x6
    80002bb8:	c0c78793          	addi	a5,a5,-1012 # 800087c0 <syscalls>
    80002bbc:	97ba                	add	a5,a5,a4
    80002bbe:	639c                	ld	a5,0(a5)
    80002bc0:	c789                	beqz	a5,80002bca <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002bc2:	9782                	jalr	a5
    80002bc4:	06a93823          	sd	a0,112(s2)
    80002bc8:	a829                	j	80002be2 <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80002bca:	15848613          	addi	a2,s1,344
    80002bce:	58cc                	lw	a1,52(s1)
    80002bd0:	00005517          	auipc	a0,0x5
    80002bd4:	7c850513          	addi	a0,a0,1992 # 80008398 <etext+0x398>
    80002bd8:	955fd0ef          	jal	8000052c <printk>
    p->trapframe->a0 = -1;
    80002bdc:	6cbc                	ld	a5,88(s1)
    80002bde:	577d                	li	a4,-1
    80002be0:	fbb8                	sd	a4,112(a5)
  }
}
    80002be2:	60e2                	ld	ra,24(sp)
    80002be4:	6442                	ld	s0,16(sp)
    80002be6:	64a2                	ld	s1,8(sp)
    80002be8:	6902                	ld	s2,0(sp)
    80002bea:	6105                	addi	sp,sp,32
    80002bec:	8082                	ret

0000000080002bee <sys_exit>:
#include "klog.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002bee:	1101                	addi	sp,sp,-32
    80002bf0:	ec06                	sd	ra,24(sp)
    80002bf2:	e822                	sd	s0,16(sp)
    80002bf4:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002bf6:	fec40593          	addi	a1,s0,-20
    80002bfa:	4501                	li	a0,0
    80002bfc:	f2fff0ef          	jal	80002b2a <argint>
  kexit(n);
    80002c00:	fec42503          	lw	a0,-20(s0)
    80002c04:	d00ff0ef          	jal	80002104 <kexit>
  return 0; // not reached
}
    80002c08:	4501                	li	a0,0
    80002c0a:	60e2                	ld	ra,24(sp)
    80002c0c:	6442                	ld	s0,16(sp)
    80002c0e:	6105                	addi	sp,sp,32
    80002c10:	8082                	ret

0000000080002c12 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002c12:	1141                	addi	sp,sp,-16
    80002c14:	e406                	sd	ra,8(sp)
    80002c16:	e022                	sd	s0,0(sp)
    80002c18:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002c1a:	d59fe0ef          	jal	80001972 <myproc>
}
    80002c1e:	5948                	lw	a0,52(a0)
    80002c20:	60a2                	ld	ra,8(sp)
    80002c22:	6402                	ld	s0,0(sp)
    80002c24:	0141                	addi	sp,sp,16
    80002c26:	8082                	ret

0000000080002c28 <sys_fork>:

uint64
sys_fork(void)
{
    80002c28:	1141                	addi	sp,sp,-16
    80002c2a:	e406                	sd	ra,8(sp)
    80002c2c:	e022                	sd	s0,0(sp)
    80002c2e:	0800                	addi	s0,sp,16
  return kfork();
    80002c30:	8d0ff0ef          	jal	80001d00 <kfork>
}
    80002c34:	60a2                	ld	ra,8(sp)
    80002c36:	6402                	ld	s0,0(sp)
    80002c38:	0141                	addi	sp,sp,16
    80002c3a:	8082                	ret

0000000080002c3c <sys_wait>:

uint64
sys_wait(void)
{
    80002c3c:	1101                	addi	sp,sp,-32
    80002c3e:	ec06                	sd	ra,24(sp)
    80002c40:	e822                	sd	s0,16(sp)
    80002c42:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002c44:	fe840593          	addi	a1,s0,-24
    80002c48:	4501                	li	a0,0
    80002c4a:	efdff0ef          	jal	80002b46 <argaddr>
  return kwait(p);
    80002c4e:	fe843503          	ld	a0,-24(s0)
    80002c52:	e2eff0ef          	jal	80002280 <kwait>
}
    80002c56:	60e2                	ld	ra,24(sp)
    80002c58:	6442                	ld	s0,16(sp)
    80002c5a:	6105                	addi	sp,sp,32
    80002c5c:	8082                	ret

0000000080002c5e <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002c5e:	7179                	addi	sp,sp,-48
    80002c60:	f406                	sd	ra,40(sp)
    80002c62:	f022                	sd	s0,32(sp)
    80002c64:	ec26                	sd	s1,24(sp)
    80002c66:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002c68:	fd840593          	addi	a1,s0,-40
    80002c6c:	4501                	li	a0,0
    80002c6e:	ebdff0ef          	jal	80002b2a <argint>
  argint(1, &t);
    80002c72:	fdc40593          	addi	a1,s0,-36
    80002c76:	4505                	li	a0,1
    80002c78:	eb3ff0ef          	jal	80002b2a <argint>
  addr = myproc()->sz;
    80002c7c:	cf7fe0ef          	jal	80001972 <myproc>
    80002c80:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80002c82:	fdc42703          	lw	a4,-36(s0)
    80002c86:	4785                	li	a5,1
    80002c88:	02f70763          	beq	a4,a5,80002cb6 <sys_sbrk+0x58>
    80002c8c:	fd842783          	lw	a5,-40(s0)
    80002c90:	0207c363          	bltz	a5,80002cb6 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80002c94:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80002c96:	02000737          	lui	a4,0x2000
    80002c9a:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002c9c:	0736                	slli	a4,a4,0xd
    80002c9e:	02f76a63          	bltu	a4,a5,80002cd2 <sys_sbrk+0x74>
    80002ca2:	0297e863          	bltu	a5,s1,80002cd2 <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002ca6:	ccdfe0ef          	jal	80001972 <myproc>
    80002caa:	fd842703          	lw	a4,-40(s0)
    80002cae:	653c                	ld	a5,72(a0)
    80002cb0:	97ba                	add	a5,a5,a4
    80002cb2:	e53c                	sd	a5,72(a0)
    80002cb4:	a039                	j	80002cc2 <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80002cb6:	fd842503          	lw	a0,-40(s0)
    80002cba:	fe5fe0ef          	jal	80001c9e <growproc>
    80002cbe:	00054863          	bltz	a0,80002cce <sys_sbrk+0x70>
  }
  return addr;
}
    80002cc2:	8526                	mv	a0,s1
    80002cc4:	70a2                	ld	ra,40(sp)
    80002cc6:	7402                	ld	s0,32(sp)
    80002cc8:	64e2                	ld	s1,24(sp)
    80002cca:	6145                	addi	sp,sp,48
    80002ccc:	8082                	ret
      return -1;
    80002cce:	54fd                	li	s1,-1
    80002cd0:	bfcd                	j	80002cc2 <sys_sbrk+0x64>
      return -1;
    80002cd2:	54fd                	li	s1,-1
    80002cd4:	b7fd                	j	80002cc2 <sys_sbrk+0x64>

0000000080002cd6 <sys_pause>:

uint64
sys_pause(void)
{
    80002cd6:	7139                	addi	sp,sp,-64
    80002cd8:	fc06                	sd	ra,56(sp)
    80002cda:	f822                	sd	s0,48(sp)
    80002cdc:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002cde:	fcc40593          	addi	a1,s0,-52
    80002ce2:	4501                	li	a0,0
    80002ce4:	e47ff0ef          	jal	80002b2a <argint>
  if (n < 0)
    80002ce8:	fcc42783          	lw	a5,-52(s0)
    80002cec:	0807c063          	bltz	a5,80002d6c <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002cf0:	00018517          	auipc	a0,0x18
    80002cf4:	aa850513          	addi	a0,a0,-1368 # 8001a798 <tickslock>
    80002cf8:	f53fd0ef          	jal	80000c4a <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80002cfc:	fcc42783          	lw	a5,-52(s0)
    80002d00:	cbb9                	beqz	a5,80002d56 <sys_pause+0x80>
    80002d02:	f426                	sd	s1,40(sp)
    80002d04:	f04a                	sd	s2,32(sp)
    80002d06:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002d08:	00009997          	auipc	s3,0x9
    80002d0c:	b609a983          	lw	s3,-1184(s3) # 8000b868 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002d10:	00009917          	auipc	s2,0x9
    80002d14:	b5890913          	addi	s2,s2,-1192 # 8000b868 <ticks>
    release(&tickslock);
    80002d18:	00018497          	auipc	s1,0x18
    80002d1c:	a8048493          	addi	s1,s1,-1408 # 8001a798 <tickslock>
    if (killed(myproc())) {
    80002d20:	c53fe0ef          	jal	80001972 <myproc>
    80002d24:	d32ff0ef          	jal	80002256 <killed>
    80002d28:	e529                	bnez	a0,80002d72 <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002d2a:	854a                	mv	a0,s2
    80002d2c:	ab0ff0ef          	jal	80001fdc <sleep_prepare>
    release(&tickslock);
    80002d30:	8526                	mv	a0,s1
    80002d32:	fa1fd0ef          	jal	80000cd2 <release>
    sleep();
    80002d36:	ae2ff0ef          	jal	80002018 <sleep>
    acquire(&tickslock);
    80002d3a:	8526                	mv	a0,s1
    80002d3c:	f0ffd0ef          	jal	80000c4a <acquire>
  while (ticks - ticks0 < n) {
    80002d40:	00092783          	lw	a5,0(s2)
    80002d44:	413787bb          	subw	a5,a5,s3
    80002d48:	fcc42703          	lw	a4,-52(s0)
    80002d4c:	fce7eae3          	bltu	a5,a4,80002d20 <sys_pause+0x4a>
    80002d50:	74a2                	ld	s1,40(sp)
    80002d52:	7902                	ld	s2,32(sp)
    80002d54:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002d56:	00018517          	auipc	a0,0x18
    80002d5a:	a4250513          	addi	a0,a0,-1470 # 8001a798 <tickslock>
    80002d5e:	f75fd0ef          	jal	80000cd2 <release>
  return 0;
    80002d62:	4501                	li	a0,0
}
    80002d64:	70e2                	ld	ra,56(sp)
    80002d66:	7442                	ld	s0,48(sp)
    80002d68:	6121                	addi	sp,sp,64
    80002d6a:	8082                	ret
    n = 0;
    80002d6c:	fc042623          	sw	zero,-52(s0)
    80002d70:	b741                	j	80002cf0 <sys_pause+0x1a>
      release(&tickslock);
    80002d72:	00018517          	auipc	a0,0x18
    80002d76:	a2650513          	addi	a0,a0,-1498 # 8001a798 <tickslock>
    80002d7a:	f59fd0ef          	jal	80000cd2 <release>
      return -1;
    80002d7e:	557d                	li	a0,-1
    80002d80:	74a2                	ld	s1,40(sp)
    80002d82:	7902                	ld	s2,32(sp)
    80002d84:	69e2                	ld	s3,24(sp)
    80002d86:	bff9                	j	80002d64 <sys_pause+0x8e>

0000000080002d88 <sys_kill>:

uint64
sys_kill(void)
{
    80002d88:	1101                	addi	sp,sp,-32
    80002d8a:	ec06                	sd	ra,24(sp)
    80002d8c:	e822                	sd	s0,16(sp)
    80002d8e:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002d90:	fec40593          	addi	a1,s0,-20
    80002d94:	4501                	li	a0,0
    80002d96:	d95ff0ef          	jal	80002b2a <argint>
  return kkill(pid);
    80002d9a:	fec42503          	lw	a0,-20(s0)
    80002d9e:	c12ff0ef          	jal	800021b0 <kkill>
}
    80002da2:	60e2                	ld	ra,24(sp)
    80002da4:	6442                	ld	s0,16(sp)
    80002da6:	6105                	addi	sp,sp,32
    80002da8:	8082                	ret

0000000080002daa <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002daa:	1101                	addi	sp,sp,-32
    80002dac:	ec06                	sd	ra,24(sp)
    80002dae:	e822                	sd	s0,16(sp)
    80002db0:	e426                	sd	s1,8(sp)
    80002db2:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002db4:	00018517          	auipc	a0,0x18
    80002db8:	9e450513          	addi	a0,a0,-1564 # 8001a798 <tickslock>
    80002dbc:	e8ffd0ef          	jal	80000c4a <acquire>
  xticks = ticks;
    80002dc0:	00009797          	auipc	a5,0x9
    80002dc4:	aa87a783          	lw	a5,-1368(a5) # 8000b868 <ticks>
    80002dc8:	84be                	mv	s1,a5
  release(&tickslock);
    80002dca:	00018517          	auipc	a0,0x18
    80002dce:	9ce50513          	addi	a0,a0,-1586 # 8001a798 <tickslock>
    80002dd2:	f01fd0ef          	jal	80000cd2 <release>
  return xticks;
}
    80002dd6:	02049513          	slli	a0,s1,0x20
    80002dda:	9101                	srli	a0,a0,0x20
    80002ddc:	60e2                	ld	ra,24(sp)
    80002dde:	6442                	ld	s0,16(sp)
    80002de0:	64a2                	ld	s1,8(sp)
    80002de2:	6105                	addi	sp,sp,32
    80002de4:	8082                	ret

0000000080002de6 <sys_pause_proc>:

/* MODULE 1: Process Pause/Resume */
uint64
sys_pause_proc(void)
{
    80002de6:	1101                	addi	sp,sp,-32
    80002de8:	ec06                	sd	ra,24(sp)
    80002dea:	e822                	sd	s0,16(sp)
    80002dec:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002dee:	fec40593          	addi	a1,s0,-20
    80002df2:	4501                	li	a0,0
    80002df4:	d37ff0ef          	jal	80002b2a <argint>
  return kpause_proc(pid);
    80002df8:	fec42503          	lw	a0,-20(s0)
    80002dfc:	ecaff0ef          	jal	800024c6 <kpause_proc>
}
    80002e00:	60e2                	ld	ra,24(sp)
    80002e02:	6442                	ld	s0,16(sp)
    80002e04:	6105                	addi	sp,sp,32
    80002e06:	8082                	ret

0000000080002e08 <sys_resume_proc>:

uint64
sys_resume_proc(void)
{
    80002e08:	1101                	addi	sp,sp,-32
    80002e0a:	ec06                	sd	ra,24(sp)
    80002e0c:	e822                	sd	s0,16(sp)
    80002e0e:	1000                	addi	s0,sp,32
  int pid;
  argint(0, &pid);
    80002e10:	fec40593          	addi	a1,s0,-20
    80002e14:	4501                	li	a0,0
    80002e16:	d15ff0ef          	jal	80002b2a <argint>
  return kresume_proc(pid);
    80002e1a:	fec42503          	lw	a0,-20(s0)
    80002e1e:	815ff0ef          	jal	80002632 <kresume_proc>
}
    80002e22:	60e2                	ld	ra,24(sp)
    80002e24:	6442                	ld	s0,16(sp)
    80002e26:	6105                	addi	sp,sp,32
    80002e28:	8082                	ret

0000000080002e2a <sys_shmget>:

/* MODULE 2: Shared Memory */
uint64
sys_shmget(void)
{
    80002e2a:	1101                	addi	sp,sp,-32
    80002e2c:	ec06                	sd	ra,24(sp)
    80002e2e:	e822                	sd	s0,16(sp)
    80002e30:	1000                	addi	s0,sp,32
  int key, size;
  argint(0, &key);
    80002e32:	fec40593          	addi	a1,s0,-20
    80002e36:	4501                	li	a0,0
    80002e38:	cf3ff0ef          	jal	80002b2a <argint>
  argint(1, &size);
    80002e3c:	fe840593          	addi	a1,s0,-24
    80002e40:	4505                	li	a0,1
    80002e42:	ce9ff0ef          	jal	80002b2a <argint>
  return kshmget(key, size);
    80002e46:	fe842583          	lw	a1,-24(s0)
    80002e4a:	fec42503          	lw	a0,-20(s0)
    80002e4e:	308030ef          	jal	80006156 <kshmget>
}
    80002e52:	60e2                	ld	ra,24(sp)
    80002e54:	6442                	ld	s0,16(sp)
    80002e56:	6105                	addi	sp,sp,32
    80002e58:	8082                	ret

0000000080002e5a <sys_shmat>:

uint64
sys_shmat(void)
{
    80002e5a:	1101                	addi	sp,sp,-32
    80002e5c:	ec06                	sd	ra,24(sp)
    80002e5e:	e822                	sd	s0,16(sp)
    80002e60:	1000                	addi	s0,sp,32
  int shmid;
  argint(0, &shmid);
    80002e62:	fec40593          	addi	a1,s0,-20
    80002e66:	4501                	li	a0,0
    80002e68:	cc3ff0ef          	jal	80002b2a <argint>
  return kshmat(shmid);
    80002e6c:	fec42503          	lw	a0,-20(s0)
    80002e70:	410030ef          	jal	80006280 <kshmat>
}
    80002e74:	60e2                	ld	ra,24(sp)
    80002e76:	6442                	ld	s0,16(sp)
    80002e78:	6105                	addi	sp,sp,32
    80002e7a:	8082                	ret

0000000080002e7c <sys_shmdt>:

uint64
sys_shmdt(void)
{
    80002e7c:	1101                	addi	sp,sp,-32
    80002e7e:	ec06                	sd	ra,24(sp)
    80002e80:	e822                	sd	s0,16(sp)
    80002e82:	1000                	addi	s0,sp,32
  uint64 addr;
  argaddr(0, &addr);
    80002e84:	fe840593          	addi	a1,s0,-24
    80002e88:	4501                	li	a0,0
    80002e8a:	cbdff0ef          	jal	80002b46 <argaddr>
  return kshmdt(addr);
    80002e8e:	fe843503          	ld	a0,-24(s0)
    80002e92:	52a030ef          	jal	800063bc <kshmdt>
}
    80002e96:	60e2                	ld	ra,24(sp)
    80002e98:	6442                	ld	s0,16(sp)
    80002e9a:	6105                	addi	sp,sp,32
    80002e9c:	8082                	ret

0000000080002e9e <sys_klog>:

/* MODULE 4: Kernel Log Buffer (dmesg) */
uint64
sys_klog(void)
{
    80002e9e:	1101                	addi	sp,sp,-32
    80002ea0:	ec06                	sd	ra,24(sp)
    80002ea2:	e822                	sd	s0,16(sp)
    80002ea4:	1000                	addi	s0,sp,32
  uint64 ubuf;
  int size;

  argaddr(0, &ubuf);
    80002ea6:	fe840593          	addi	a1,s0,-24
    80002eaa:	4501                	li	a0,0
    80002eac:	c9bff0ef          	jal	80002b46 <argaddr>
  argint(1, &size);
    80002eb0:	fe440593          	addi	a1,s0,-28
    80002eb4:	4505                	li	a0,1
    80002eb6:	c75ff0ef          	jal	80002b2a <argint>

  return klog_to_user(ubuf, size);
    80002eba:	fe442583          	lw	a1,-28(s0)
    80002ebe:	fe843503          	ld	a0,-24(s0)
    80002ec2:	07d030ef          	jal	8000673e <klog_to_user>
}
    80002ec6:	60e2                	ld	ra,24(sp)
    80002ec8:	6442                	ld	s0,16(sp)
    80002eca:	6105                	addi	sp,sp,32
    80002ecc:	8082                	ret

0000000080002ece <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002ece:	7179                	addi	sp,sp,-48
    80002ed0:	f406                	sd	ra,40(sp)
    80002ed2:	f022                	sd	s0,32(sp)
    80002ed4:	ec26                	sd	s1,24(sp)
    80002ed6:	e84a                	sd	s2,16(sp)
    80002ed8:	e44e                	sd	s3,8(sp)
    80002eda:	e052                	sd	s4,0(sp)
    80002edc:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002ede:	00005597          	auipc	a1,0x5
    80002ee2:	4da58593          	addi	a1,a1,1242 # 800083b8 <etext+0x3b8>
    80002ee6:	00018517          	auipc	a0,0x18
    80002eea:	8ca50513          	addi	a0,a0,-1846 # 8001a7b0 <bcache>
    80002eee:	cddfd0ef          	jal	80000bca <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002ef2:	00020797          	auipc	a5,0x20
    80002ef6:	8be78793          	addi	a5,a5,-1858 # 800227b0 <bcache+0x8000>
    80002efa:	00020717          	auipc	a4,0x20
    80002efe:	b1e70713          	addi	a4,a4,-1250 # 80022a18 <bcache+0x8268>
    80002f02:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002f06:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002f0a:	00018497          	auipc	s1,0x18
    80002f0e:	8be48493          	addi	s1,s1,-1858 # 8001a7c8 <bcache+0x18>
    b->next = bcache.head.next;
    80002f12:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002f14:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002f16:	00005a17          	auipc	s4,0x5
    80002f1a:	4aaa0a13          	addi	s4,s4,1194 # 800083c0 <etext+0x3c0>
    b->next = bcache.head.next;
    80002f1e:	2b893783          	ld	a5,696(s2)
    80002f22:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002f24:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002f28:	85d2                	mv	a1,s4
    80002f2a:	01048513          	addi	a0,s1,16
    80002f2e:	41c010ef          	jal	8000434a <initsleeplock>
    bcache.head.next->prev = b;
    80002f32:	2b893783          	ld	a5,696(s2)
    80002f36:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002f38:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002f3c:	45848493          	addi	s1,s1,1112
    80002f40:	fd349fe3          	bne	s1,s3,80002f1e <binit+0x50>
  }
}
    80002f44:	70a2                	ld	ra,40(sp)
    80002f46:	7402                	ld	s0,32(sp)
    80002f48:	64e2                	ld	s1,24(sp)
    80002f4a:	6942                	ld	s2,16(sp)
    80002f4c:	69a2                	ld	s3,8(sp)
    80002f4e:	6a02                	ld	s4,0(sp)
    80002f50:	6145                	addi	sp,sp,48
    80002f52:	8082                	ret

0000000080002f54 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002f54:	7179                	addi	sp,sp,-48
    80002f56:	f406                	sd	ra,40(sp)
    80002f58:	f022                	sd	s0,32(sp)
    80002f5a:	ec26                	sd	s1,24(sp)
    80002f5c:	e84a                	sd	s2,16(sp)
    80002f5e:	e44e                	sd	s3,8(sp)
    80002f60:	1800                	addi	s0,sp,48
    80002f62:	892a                	mv	s2,a0
    80002f64:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002f66:	00018517          	auipc	a0,0x18
    80002f6a:	84a50513          	addi	a0,a0,-1974 # 8001a7b0 <bcache>
    80002f6e:	cddfd0ef          	jal	80000c4a <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002f72:	00020497          	auipc	s1,0x20
    80002f76:	af64b483          	ld	s1,-1290(s1) # 80022a68 <bcache+0x82b8>
    80002f7a:	00020797          	auipc	a5,0x20
    80002f7e:	a9e78793          	addi	a5,a5,-1378 # 80022a18 <bcache+0x8268>
    80002f82:	02f48b63          	beq	s1,a5,80002fb8 <bread+0x64>
    80002f86:	873e                	mv	a4,a5
    80002f88:	a021                	j	80002f90 <bread+0x3c>
    80002f8a:	68a4                	ld	s1,80(s1)
    80002f8c:	02e48663          	beq	s1,a4,80002fb8 <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80002f90:	449c                	lw	a5,8(s1)
    80002f92:	ff279ce3          	bne	a5,s2,80002f8a <bread+0x36>
    80002f96:	44dc                	lw	a5,12(s1)
    80002f98:	ff3799e3          	bne	a5,s3,80002f8a <bread+0x36>
      b->refcnt++;
    80002f9c:	40bc                	lw	a5,64(s1)
    80002f9e:	2785                	addiw	a5,a5,1
    80002fa0:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002fa2:	00018517          	auipc	a0,0x18
    80002fa6:	80e50513          	addi	a0,a0,-2034 # 8001a7b0 <bcache>
    80002faa:	d29fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    80002fae:	01048513          	addi	a0,s1,16
    80002fb2:	3ce010ef          	jal	80004380 <acquiresleep>
      return b;
    80002fb6:	a889                	j	80003008 <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002fb8:	00020497          	auipc	s1,0x20
    80002fbc:	aa84b483          	ld	s1,-1368(s1) # 80022a60 <bcache+0x82b0>
    80002fc0:	00020797          	auipc	a5,0x20
    80002fc4:	a5878793          	addi	a5,a5,-1448 # 80022a18 <bcache+0x8268>
    80002fc8:	00f48863          	beq	s1,a5,80002fd8 <bread+0x84>
    80002fcc:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80002fce:	40bc                	lw	a5,64(s1)
    80002fd0:	cb91                	beqz	a5,80002fe4 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002fd2:	64a4                	ld	s1,72(s1)
    80002fd4:	fee49de3          	bne	s1,a4,80002fce <bread+0x7a>
  panic("bget: no buffers");
    80002fd8:	00005517          	auipc	a0,0x5
    80002fdc:	3f050513          	addi	a0,a0,1008 # 800083c8 <etext+0x3c8>
    80002fe0:	877fd0ef          	jal	80000856 <panic>
      b->dev = dev;
    80002fe4:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002fe8:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002fec:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002ff0:	4785                	li	a5,1
    80002ff2:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002ff4:	00017517          	auipc	a0,0x17
    80002ff8:	7bc50513          	addi	a0,a0,1980 # 8001a7b0 <bcache>
    80002ffc:	cd7fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    80003000:	01048513          	addi	a0,s1,16
    80003004:	37c010ef          	jal	80004380 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80003008:	409c                	lw	a5,0(s1)
    8000300a:	cb89                	beqz	a5,8000301c <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    8000300c:	8526                	mv	a0,s1
    8000300e:	70a2                	ld	ra,40(sp)
    80003010:	7402                	ld	s0,32(sp)
    80003012:	64e2                	ld	s1,24(sp)
    80003014:	6942                	ld	s2,16(sp)
    80003016:	69a2                	ld	s3,8(sp)
    80003018:	6145                	addi	sp,sp,48
    8000301a:	8082                	ret
    virtio_disk_rw(b, 0);
    8000301c:	4581                	li	a1,0
    8000301e:	8526                	mv	a0,s1
    80003020:	607020ef          	jal	80005e26 <virtio_disk_rw>
    b->valid = 1;
    80003024:	4785                	li	a5,1
    80003026:	c09c                	sw	a5,0(s1)
  return b;
    80003028:	b7d5                	j	8000300c <bread+0xb8>

000000008000302a <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    8000302a:	1101                	addi	sp,sp,-32
    8000302c:	ec06                	sd	ra,24(sp)
    8000302e:	e822                	sd	s0,16(sp)
    80003030:	e426                	sd	s1,8(sp)
    80003032:	1000                	addi	s0,sp,32
    80003034:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80003036:	0541                	addi	a0,a0,16
    80003038:	3d4010ef          	jal	8000440c <holdingsleep>
    8000303c:	c911                	beqz	a0,80003050 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    8000303e:	4585                	li	a1,1
    80003040:	8526                	mv	a0,s1
    80003042:	5e5020ef          	jal	80005e26 <virtio_disk_rw>
}
    80003046:	60e2                	ld	ra,24(sp)
    80003048:	6442                	ld	s0,16(sp)
    8000304a:	64a2                	ld	s1,8(sp)
    8000304c:	6105                	addi	sp,sp,32
    8000304e:	8082                	ret
    panic("bwrite");
    80003050:	00005517          	auipc	a0,0x5
    80003054:	39050513          	addi	a0,a0,912 # 800083e0 <etext+0x3e0>
    80003058:	ffefd0ef          	jal	80000856 <panic>

000000008000305c <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    8000305c:	1101                	addi	sp,sp,-32
    8000305e:	ec06                	sd	ra,24(sp)
    80003060:	e822                	sd	s0,16(sp)
    80003062:	e426                	sd	s1,8(sp)
    80003064:	e04a                	sd	s2,0(sp)
    80003066:	1000                	addi	s0,sp,32
    80003068:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    8000306a:	01050913          	addi	s2,a0,16
    8000306e:	854a                	mv	a0,s2
    80003070:	39c010ef          	jal	8000440c <holdingsleep>
    80003074:	c125                	beqz	a0,800030d4 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80003076:	854a                	mv	a0,s2
    80003078:	35c010ef          	jal	800043d4 <releasesleep>

  acquire(&bcache.lock);
    8000307c:	00017517          	auipc	a0,0x17
    80003080:	73450513          	addi	a0,a0,1844 # 8001a7b0 <bcache>
    80003084:	bc7fd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    80003088:	40bc                	lw	a5,64(s1)
    8000308a:	37fd                	addiw	a5,a5,-1
    8000308c:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    8000308e:	e79d                	bnez	a5,800030bc <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80003090:	68b8                	ld	a4,80(s1)
    80003092:	64bc                	ld	a5,72(s1)
    80003094:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80003096:	68b8                	ld	a4,80(s1)
    80003098:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    8000309a:	0001f797          	auipc	a5,0x1f
    8000309e:	71678793          	addi	a5,a5,1814 # 800227b0 <bcache+0x8000>
    800030a2:	2b87b703          	ld	a4,696(a5)
    800030a6:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    800030a8:	00020717          	auipc	a4,0x20
    800030ac:	97070713          	addi	a4,a4,-1680 # 80022a18 <bcache+0x8268>
    800030b0:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    800030b2:	2b87b703          	ld	a4,696(a5)
    800030b6:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    800030b8:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    800030bc:	00017517          	auipc	a0,0x17
    800030c0:	6f450513          	addi	a0,a0,1780 # 8001a7b0 <bcache>
    800030c4:	c0ffd0ef          	jal	80000cd2 <release>
}
    800030c8:	60e2                	ld	ra,24(sp)
    800030ca:	6442                	ld	s0,16(sp)
    800030cc:	64a2                	ld	s1,8(sp)
    800030ce:	6902                	ld	s2,0(sp)
    800030d0:	6105                	addi	sp,sp,32
    800030d2:	8082                	ret
    panic("brelse");
    800030d4:	00005517          	auipc	a0,0x5
    800030d8:	31450513          	addi	a0,a0,788 # 800083e8 <etext+0x3e8>
    800030dc:	f7afd0ef          	jal	80000856 <panic>

00000000800030e0 <bpin>:

void
bpin(struct buf *b)
{
    800030e0:	1101                	addi	sp,sp,-32
    800030e2:	ec06                	sd	ra,24(sp)
    800030e4:	e822                	sd	s0,16(sp)
    800030e6:	e426                	sd	s1,8(sp)
    800030e8:	1000                	addi	s0,sp,32
    800030ea:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800030ec:	00017517          	auipc	a0,0x17
    800030f0:	6c450513          	addi	a0,a0,1732 # 8001a7b0 <bcache>
    800030f4:	b57fd0ef          	jal	80000c4a <acquire>
  b->refcnt++;
    800030f8:	40bc                	lw	a5,64(s1)
    800030fa:	2785                	addiw	a5,a5,1
    800030fc:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800030fe:	00017517          	auipc	a0,0x17
    80003102:	6b250513          	addi	a0,a0,1714 # 8001a7b0 <bcache>
    80003106:	bcdfd0ef          	jal	80000cd2 <release>
}
    8000310a:	60e2                	ld	ra,24(sp)
    8000310c:	6442                	ld	s0,16(sp)
    8000310e:	64a2                	ld	s1,8(sp)
    80003110:	6105                	addi	sp,sp,32
    80003112:	8082                	ret

0000000080003114 <bunpin>:

void
bunpin(struct buf *b)
{
    80003114:	1101                	addi	sp,sp,-32
    80003116:	ec06                	sd	ra,24(sp)
    80003118:	e822                	sd	s0,16(sp)
    8000311a:	e426                	sd	s1,8(sp)
    8000311c:	1000                	addi	s0,sp,32
    8000311e:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003120:	00017517          	auipc	a0,0x17
    80003124:	69050513          	addi	a0,a0,1680 # 8001a7b0 <bcache>
    80003128:	b23fd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    8000312c:	40bc                	lw	a5,64(s1)
    8000312e:	37fd                	addiw	a5,a5,-1
    80003130:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003132:	00017517          	auipc	a0,0x17
    80003136:	67e50513          	addi	a0,a0,1662 # 8001a7b0 <bcache>
    8000313a:	b99fd0ef          	jal	80000cd2 <release>
}
    8000313e:	60e2                	ld	ra,24(sp)
    80003140:	6442                	ld	s0,16(sp)
    80003142:	64a2                	ld	s1,8(sp)
    80003144:	6105                	addi	sp,sp,32
    80003146:	8082                	ret

0000000080003148 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80003148:	1101                	addi	sp,sp,-32
    8000314a:	ec06                	sd	ra,24(sp)
    8000314c:	e822                	sd	s0,16(sp)
    8000314e:	e426                	sd	s1,8(sp)
    80003150:	e04a                	sd	s2,0(sp)
    80003152:	1000                	addi	s0,sp,32
    80003154:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003156:	00d5d79b          	srliw	a5,a1,0xd
    8000315a:	00020597          	auipc	a1,0x20
    8000315e:	d325a583          	lw	a1,-718(a1) # 80022e8c <sb+0x1c>
    80003162:	9dbd                	addw	a1,a1,a5
    80003164:	df1ff0ef          	jal	80002f54 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80003168:	0074f713          	andi	a4,s1,7
    8000316c:	4785                	li	a5,1
    8000316e:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80003172:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    80003174:	90d9                	srli	s1,s1,0x36
    80003176:	00950733          	add	a4,a0,s1
    8000317a:	05874703          	lbu	a4,88(a4)
    8000317e:	00e7f6b3          	and	a3,a5,a4
    80003182:	c29d                	beqz	a3,800031a8 <bfree+0x60>
    80003184:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    80003186:	94aa                	add	s1,s1,a0
    80003188:	fff7c793          	not	a5,a5
    8000318c:	8f7d                	and	a4,a4,a5
    8000318e:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003192:	080010ef          	jal	80004212 <log_write>
  brelse(bp);
    80003196:	854a                	mv	a0,s2
    80003198:	ec5ff0ef          	jal	8000305c <brelse>
}
    8000319c:	60e2                	ld	ra,24(sp)
    8000319e:	6442                	ld	s0,16(sp)
    800031a0:	64a2                	ld	s1,8(sp)
    800031a2:	6902                	ld	s2,0(sp)
    800031a4:	6105                	addi	sp,sp,32
    800031a6:	8082                	ret
    panic("freeing free block");
    800031a8:	00005517          	auipc	a0,0x5
    800031ac:	24850513          	addi	a0,a0,584 # 800083f0 <etext+0x3f0>
    800031b0:	ea6fd0ef          	jal	80000856 <panic>

00000000800031b4 <balloc>:
{
    800031b4:	715d                	addi	sp,sp,-80
    800031b6:	e486                	sd	ra,72(sp)
    800031b8:	e0a2                	sd	s0,64(sp)
    800031ba:	fc26                	sd	s1,56(sp)
    800031bc:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    800031be:	00020797          	auipc	a5,0x20
    800031c2:	cb67a783          	lw	a5,-842(a5) # 80022e74 <sb+0x4>
    800031c6:	0e078263          	beqz	a5,800032aa <balloc+0xf6>
    800031ca:	f84a                	sd	s2,48(sp)
    800031cc:	f44e                	sd	s3,40(sp)
    800031ce:	f052                	sd	s4,32(sp)
    800031d0:	ec56                	sd	s5,24(sp)
    800031d2:	e85a                	sd	s6,16(sp)
    800031d4:	e45e                	sd	s7,8(sp)
    800031d6:	e062                	sd	s8,0(sp)
    800031d8:	8baa                	mv	s7,a0
    800031da:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800031dc:	00020b17          	auipc	s6,0x20
    800031e0:	c94b0b13          	addi	s6,s6,-876 # 80022e70 <sb>
      m = 1 << (bi % 8);
    800031e4:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800031e6:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    800031e8:	6c09                	lui	s8,0x2
    800031ea:	a09d                	j	80003250 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    800031ec:	97ca                	add	a5,a5,s2
    800031ee:	8e55                	or	a2,a2,a3
    800031f0:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    800031f4:	854a                	mv	a0,s2
    800031f6:	01c010ef          	jal	80004212 <log_write>
        brelse(bp);
    800031fa:	854a                	mv	a0,s2
    800031fc:	e61ff0ef          	jal	8000305c <brelse>
  bp = bread(dev, bno);
    80003200:	85a6                	mv	a1,s1
    80003202:	855e                	mv	a0,s7
    80003204:	d51ff0ef          	jal	80002f54 <bread>
    80003208:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000320a:	40000613          	li	a2,1024
    8000320e:	4581                	li	a1,0
    80003210:	05850513          	addi	a0,a0,88
    80003214:	af7fd0ef          	jal	80000d0a <memset>
  log_write(bp);
    80003218:	854a                	mv	a0,s2
    8000321a:	7f9000ef          	jal	80004212 <log_write>
  brelse(bp);
    8000321e:	854a                	mv	a0,s2
    80003220:	e3dff0ef          	jal	8000305c <brelse>
}
    80003224:	7942                	ld	s2,48(sp)
    80003226:	79a2                	ld	s3,40(sp)
    80003228:	7a02                	ld	s4,32(sp)
    8000322a:	6ae2                	ld	s5,24(sp)
    8000322c:	6b42                	ld	s6,16(sp)
    8000322e:	6ba2                	ld	s7,8(sp)
    80003230:	6c02                	ld	s8,0(sp)
}
    80003232:	8526                	mv	a0,s1
    80003234:	60a6                	ld	ra,72(sp)
    80003236:	6406                	ld	s0,64(sp)
    80003238:	74e2                	ld	s1,56(sp)
    8000323a:	6161                	addi	sp,sp,80
    8000323c:	8082                	ret
    brelse(bp);
    8000323e:	854a                	mv	a0,s2
    80003240:	e1dff0ef          	jal	8000305c <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    80003244:	015c0abb          	addw	s5,s8,s5
    80003248:	004b2783          	lw	a5,4(s6)
    8000324c:	04faf863          	bgeu	s5,a5,8000329c <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    80003250:	40dad59b          	sraiw	a1,s5,0xd
    80003254:	01cb2783          	lw	a5,28(s6)
    80003258:	9dbd                	addw	a1,a1,a5
    8000325a:	855e                	mv	a0,s7
    8000325c:	cf9ff0ef          	jal	80002f54 <bread>
    80003260:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003262:	004b2503          	lw	a0,4(s6)
    80003266:	84d6                	mv	s1,s5
    80003268:	4701                	li	a4,0
    8000326a:	fca4fae3          	bgeu	s1,a0,8000323e <balloc+0x8a>
      m = 1 << (bi % 8);
    8000326e:	00777693          	andi	a3,a4,7
    80003272:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    80003276:	41f7579b          	sraiw	a5,a4,0x1f
    8000327a:	01d7d79b          	srliw	a5,a5,0x1d
    8000327e:	9fb9                	addw	a5,a5,a4
    80003280:	4037d79b          	sraiw	a5,a5,0x3
    80003284:	00f90633          	add	a2,s2,a5
    80003288:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    8000328c:	00c6f5b3          	and	a1,a3,a2
    80003290:	ddb1                	beqz	a1,800031ec <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003292:	2705                	addiw	a4,a4,1
    80003294:	2485                	addiw	s1,s1,1
    80003296:	fd471ae3          	bne	a4,s4,8000326a <balloc+0xb6>
    8000329a:	b755                	j	8000323e <balloc+0x8a>
    8000329c:	7942                	ld	s2,48(sp)
    8000329e:	79a2                	ld	s3,40(sp)
    800032a0:	7a02                	ld	s4,32(sp)
    800032a2:	6ae2                	ld	s5,24(sp)
    800032a4:	6b42                	ld	s6,16(sp)
    800032a6:	6ba2                	ld	s7,8(sp)
    800032a8:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    800032aa:	00005517          	auipc	a0,0x5
    800032ae:	15e50513          	addi	a0,a0,350 # 80008408 <etext+0x408>
    800032b2:	a7afd0ef          	jal	8000052c <printk>
  return 0;
    800032b6:	4481                	li	s1,0
    800032b8:	bfad                	j	80003232 <balloc+0x7e>

00000000800032ba <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800032ba:	7179                	addi	sp,sp,-48
    800032bc:	f406                	sd	ra,40(sp)
    800032be:	f022                	sd	s0,32(sp)
    800032c0:	ec26                	sd	s1,24(sp)
    800032c2:	e84a                	sd	s2,16(sp)
    800032c4:	e44e                	sd	s3,8(sp)
    800032c6:	1800                	addi	s0,sp,48
    800032c8:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    800032ca:	47ad                	li	a5,11
    800032cc:	02b7e363          	bltu	a5,a1,800032f2 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    800032d0:	02059793          	slli	a5,a1,0x20
    800032d4:	01e7d593          	srli	a1,a5,0x1e
    800032d8:	00b509b3          	add	s3,a0,a1
    800032dc:	0509a483          	lw	s1,80(s3)
    800032e0:	e0b5                	bnez	s1,80003344 <bmap+0x8a>
      addr = balloc(ip->dev);
    800032e2:	4108                	lw	a0,0(a0)
    800032e4:	ed1ff0ef          	jal	800031b4 <balloc>
    800032e8:	84aa                	mv	s1,a0
      if (addr == 0)
    800032ea:	cd29                	beqz	a0,80003344 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    800032ec:	04a9a823          	sw	a0,80(s3)
    800032f0:	a891                	j	80003344 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800032f2:	ff45879b          	addiw	a5,a1,-12
    800032f6:	873e                	mv	a4,a5
    800032f8:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    800032fa:	0ff00793          	li	a5,255
    800032fe:	06e7e763          	bltu	a5,a4,8000336c <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80003302:	08052483          	lw	s1,128(a0)
    80003306:	e891                	bnez	s1,8000331a <bmap+0x60>
      addr = balloc(ip->dev);
    80003308:	4108                	lw	a0,0(a0)
    8000330a:	eabff0ef          	jal	800031b4 <balloc>
    8000330e:	84aa                	mv	s1,a0
      if (addr == 0)
    80003310:	c915                	beqz	a0,80003344 <bmap+0x8a>
    80003312:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003314:	08a92023          	sw	a0,128(s2)
    80003318:	a011                	j	8000331c <bmap+0x62>
    8000331a:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    8000331c:	85a6                	mv	a1,s1
    8000331e:	00092503          	lw	a0,0(s2)
    80003322:	c33ff0ef          	jal	80002f54 <bread>
    80003326:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    80003328:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    8000332c:	02099713          	slli	a4,s3,0x20
    80003330:	01e75593          	srli	a1,a4,0x1e
    80003334:	97ae                	add	a5,a5,a1
    80003336:	89be                	mv	s3,a5
    80003338:	4384                	lw	s1,0(a5)
    8000333a:	cc89                	beqz	s1,80003354 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    8000333c:	8552                	mv	a0,s4
    8000333e:	d1fff0ef          	jal	8000305c <brelse>
    return addr;
    80003342:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003344:	8526                	mv	a0,s1
    80003346:	70a2                	ld	ra,40(sp)
    80003348:	7402                	ld	s0,32(sp)
    8000334a:	64e2                	ld	s1,24(sp)
    8000334c:	6942                	ld	s2,16(sp)
    8000334e:	69a2                	ld	s3,8(sp)
    80003350:	6145                	addi	sp,sp,48
    80003352:	8082                	ret
      addr = balloc(ip->dev);
    80003354:	00092503          	lw	a0,0(s2)
    80003358:	e5dff0ef          	jal	800031b4 <balloc>
    8000335c:	84aa                	mv	s1,a0
      if (addr) {
    8000335e:	dd79                	beqz	a0,8000333c <bmap+0x82>
        a[bn] = addr;
    80003360:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    80003364:	8552                	mv	a0,s4
    80003366:	6ad000ef          	jal	80004212 <log_write>
    8000336a:	bfc9                	j	8000333c <bmap+0x82>
    8000336c:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    8000336e:	00005517          	auipc	a0,0x5
    80003372:	0b250513          	addi	a0,a0,178 # 80008420 <etext+0x420>
    80003376:	ce0fd0ef          	jal	80000856 <panic>

000000008000337a <iget>:
{
    8000337a:	7179                	addi	sp,sp,-48
    8000337c:	f406                	sd	ra,40(sp)
    8000337e:	f022                	sd	s0,32(sp)
    80003380:	ec26                	sd	s1,24(sp)
    80003382:	e84a                	sd	s2,16(sp)
    80003384:	e44e                	sd	s3,8(sp)
    80003386:	e052                	sd	s4,0(sp)
    80003388:	1800                	addi	s0,sp,48
    8000338a:	892a                	mv	s2,a0
    8000338c:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    8000338e:	00020517          	auipc	a0,0x20
    80003392:	b0250513          	addi	a0,a0,-1278 # 80022e90 <itable>
    80003396:	8b5fd0ef          	jal	80000c4a <acquire>
  empty = 0;
    8000339a:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    8000339c:	00020497          	auipc	s1,0x20
    800033a0:	b0c48493          	addi	s1,s1,-1268 # 80022ea8 <itable+0x18>
    800033a4:	00021697          	auipc	a3,0x21
    800033a8:	59468693          	addi	a3,a3,1428 # 80024938 <log>
    800033ac:	a809                	j	800033be <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    800033ae:	e781                	bnez	a5,800033b6 <iget+0x3c>
    800033b0:	00099363          	bnez	s3,800033b6 <iget+0x3c>
      empty = ip;
    800033b4:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800033b6:	08848493          	addi	s1,s1,136
    800033ba:	02d48563          	beq	s1,a3,800033e4 <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    800033be:	449c                	lw	a5,8(s1)
    800033c0:	fef057e3          	blez	a5,800033ae <iget+0x34>
    800033c4:	4098                	lw	a4,0(s1)
    800033c6:	ff2718e3          	bne	a4,s2,800033b6 <iget+0x3c>
    800033ca:	40d8                	lw	a4,4(s1)
    800033cc:	ff4715e3          	bne	a4,s4,800033b6 <iget+0x3c>
      ip->ref++;
    800033d0:	2785                	addiw	a5,a5,1
    800033d2:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800033d4:	00020517          	auipc	a0,0x20
    800033d8:	abc50513          	addi	a0,a0,-1348 # 80022e90 <itable>
    800033dc:	8f7fd0ef          	jal	80000cd2 <release>
      return ip;
    800033e0:	89a6                	mv	s3,s1
    800033e2:	a015                	j	80003406 <iget+0x8c>
  if (empty == 0)
    800033e4:	02098a63          	beqz	s3,80003418 <iget+0x9e>
  ip->dev = dev;
    800033e8:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    800033ec:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    800033f0:	4785                	li	a5,1
    800033f2:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    800033f6:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    800033fa:	00020517          	auipc	a0,0x20
    800033fe:	a9650513          	addi	a0,a0,-1386 # 80022e90 <itable>
    80003402:	8d1fd0ef          	jal	80000cd2 <release>
}
    80003406:	854e                	mv	a0,s3
    80003408:	70a2                	ld	ra,40(sp)
    8000340a:	7402                	ld	s0,32(sp)
    8000340c:	64e2                	ld	s1,24(sp)
    8000340e:	6942                	ld	s2,16(sp)
    80003410:	69a2                	ld	s3,8(sp)
    80003412:	6a02                	ld	s4,0(sp)
    80003414:	6145                	addi	sp,sp,48
    80003416:	8082                	ret
    panic("iget: no inodes");
    80003418:	00005517          	auipc	a0,0x5
    8000341c:	02050513          	addi	a0,a0,32 # 80008438 <etext+0x438>
    80003420:	c36fd0ef          	jal	80000856 <panic>

0000000080003424 <iinit>:
{
    80003424:	7179                	addi	sp,sp,-48
    80003426:	f406                	sd	ra,40(sp)
    80003428:	f022                	sd	s0,32(sp)
    8000342a:	ec26                	sd	s1,24(sp)
    8000342c:	e84a                	sd	s2,16(sp)
    8000342e:	e44e                	sd	s3,8(sp)
    80003430:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003432:	00005597          	auipc	a1,0x5
    80003436:	01658593          	addi	a1,a1,22 # 80008448 <etext+0x448>
    8000343a:	00020517          	auipc	a0,0x20
    8000343e:	a5650513          	addi	a0,a0,-1450 # 80022e90 <itable>
    80003442:	f88fd0ef          	jal	80000bca <initlock>
  for (i = 0; i < NINODE; i++) {
    80003446:	00020497          	auipc	s1,0x20
    8000344a:	a7248493          	addi	s1,s1,-1422 # 80022eb8 <itable+0x28>
    8000344e:	00021997          	auipc	s3,0x21
    80003452:	4fa98993          	addi	s3,s3,1274 # 80024948 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003456:	00005917          	auipc	s2,0x5
    8000345a:	ffa90913          	addi	s2,s2,-6 # 80008450 <etext+0x450>
    8000345e:	85ca                	mv	a1,s2
    80003460:	8526                	mv	a0,s1
    80003462:	6e9000ef          	jal	8000434a <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    80003466:	08848493          	addi	s1,s1,136
    8000346a:	ff349ae3          	bne	s1,s3,8000345e <iinit+0x3a>
}
    8000346e:	70a2                	ld	ra,40(sp)
    80003470:	7402                	ld	s0,32(sp)
    80003472:	64e2                	ld	s1,24(sp)
    80003474:	6942                	ld	s2,16(sp)
    80003476:	69a2                	ld	s3,8(sp)
    80003478:	6145                	addi	sp,sp,48
    8000347a:	8082                	ret

000000008000347c <ialloc>:
{
    8000347c:	7139                	addi	sp,sp,-64
    8000347e:	fc06                	sd	ra,56(sp)
    80003480:	f822                	sd	s0,48(sp)
    80003482:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003484:	00020717          	auipc	a4,0x20
    80003488:	9f872703          	lw	a4,-1544(a4) # 80022e7c <sb+0xc>
    8000348c:	4785                	li	a5,1
    8000348e:	06e7f063          	bgeu	a5,a4,800034ee <ialloc+0x72>
    80003492:	f426                	sd	s1,40(sp)
    80003494:	f04a                	sd	s2,32(sp)
    80003496:	ec4e                	sd	s3,24(sp)
    80003498:	e852                	sd	s4,16(sp)
    8000349a:	e456                	sd	s5,8(sp)
    8000349c:	e05a                	sd	s6,0(sp)
    8000349e:	8aaa                	mv	s5,a0
    800034a0:	8b2e                	mv	s6,a1
    800034a2:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    800034a4:	00020a17          	auipc	s4,0x20
    800034a8:	9cca0a13          	addi	s4,s4,-1588 # 80022e70 <sb>
    800034ac:	00495593          	srli	a1,s2,0x4
    800034b0:	018a2783          	lw	a5,24(s4)
    800034b4:	9dbd                	addw	a1,a1,a5
    800034b6:	8556                	mv	a0,s5
    800034b8:	a9dff0ef          	jal	80002f54 <bread>
    800034bc:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    800034be:	05850993          	addi	s3,a0,88
    800034c2:	00f97793          	andi	a5,s2,15
    800034c6:	079a                	slli	a5,a5,0x6
    800034c8:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    800034ca:	00099783          	lh	a5,0(s3)
    800034ce:	cb9d                	beqz	a5,80003504 <ialloc+0x88>
    brelse(bp);
    800034d0:	b8dff0ef          	jal	8000305c <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    800034d4:	0905                	addi	s2,s2,1
    800034d6:	00ca2703          	lw	a4,12(s4)
    800034da:	0009079b          	sext.w	a5,s2
    800034de:	fce7e7e3          	bltu	a5,a4,800034ac <ialloc+0x30>
    800034e2:	74a2                	ld	s1,40(sp)
    800034e4:	7902                	ld	s2,32(sp)
    800034e6:	69e2                	ld	s3,24(sp)
    800034e8:	6a42                	ld	s4,16(sp)
    800034ea:	6aa2                	ld	s5,8(sp)
    800034ec:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    800034ee:	00005517          	auipc	a0,0x5
    800034f2:	f6a50513          	addi	a0,a0,-150 # 80008458 <etext+0x458>
    800034f6:	836fd0ef          	jal	8000052c <printk>
  return 0;
    800034fa:	4501                	li	a0,0
}
    800034fc:	70e2                	ld	ra,56(sp)
    800034fe:	7442                	ld	s0,48(sp)
    80003500:	6121                	addi	sp,sp,64
    80003502:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003504:	04000613          	li	a2,64
    80003508:	4581                	li	a1,0
    8000350a:	854e                	mv	a0,s3
    8000350c:	ffefd0ef          	jal	80000d0a <memset>
      dip->type = type;
    80003510:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80003514:	8526                	mv	a0,s1
    80003516:	4fd000ef          	jal	80004212 <log_write>
      brelse(bp);
    8000351a:	8526                	mv	a0,s1
    8000351c:	b41ff0ef          	jal	8000305c <brelse>
      return iget(dev, inum);
    80003520:	0009059b          	sext.w	a1,s2
    80003524:	8556                	mv	a0,s5
    80003526:	e55ff0ef          	jal	8000337a <iget>
    8000352a:	74a2                	ld	s1,40(sp)
    8000352c:	7902                	ld	s2,32(sp)
    8000352e:	69e2                	ld	s3,24(sp)
    80003530:	6a42                	ld	s4,16(sp)
    80003532:	6aa2                	ld	s5,8(sp)
    80003534:	6b02                	ld	s6,0(sp)
    80003536:	b7d9                	j	800034fc <ialloc+0x80>

0000000080003538 <iupdate>:
{
    80003538:	1101                	addi	sp,sp,-32
    8000353a:	ec06                	sd	ra,24(sp)
    8000353c:	e822                	sd	s0,16(sp)
    8000353e:	e426                	sd	s1,8(sp)
    80003540:	e04a                	sd	s2,0(sp)
    80003542:	1000                	addi	s0,sp,32
    80003544:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003546:	415c                	lw	a5,4(a0)
    80003548:	0047d79b          	srliw	a5,a5,0x4
    8000354c:	00020597          	auipc	a1,0x20
    80003550:	93c5a583          	lw	a1,-1732(a1) # 80022e88 <sb+0x18>
    80003554:	9dbd                	addw	a1,a1,a5
    80003556:	4108                	lw	a0,0(a0)
    80003558:	9fdff0ef          	jal	80002f54 <bread>
    8000355c:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000355e:	05850793          	addi	a5,a0,88
    80003562:	40d8                	lw	a4,4(s1)
    80003564:	8b3d                	andi	a4,a4,15
    80003566:	071a                	slli	a4,a4,0x6
    80003568:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    8000356a:	04449703          	lh	a4,68(s1)
    8000356e:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003572:	04649703          	lh	a4,70(s1)
    80003576:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    8000357a:	04849703          	lh	a4,72(s1)
    8000357e:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003582:	04a49703          	lh	a4,74(s1)
    80003586:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    8000358a:	44f8                	lw	a4,76(s1)
    8000358c:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    8000358e:	03400613          	li	a2,52
    80003592:	05048593          	addi	a1,s1,80
    80003596:	00c78513          	addi	a0,a5,12
    8000359a:	fd0fd0ef          	jal	80000d6a <memmove>
  log_write(bp);
    8000359e:	854a                	mv	a0,s2
    800035a0:	473000ef          	jal	80004212 <log_write>
  brelse(bp);
    800035a4:	854a                	mv	a0,s2
    800035a6:	ab7ff0ef          	jal	8000305c <brelse>
}
    800035aa:	60e2                	ld	ra,24(sp)
    800035ac:	6442                	ld	s0,16(sp)
    800035ae:	64a2                	ld	s1,8(sp)
    800035b0:	6902                	ld	s2,0(sp)
    800035b2:	6105                	addi	sp,sp,32
    800035b4:	8082                	ret

00000000800035b6 <idup>:
{
    800035b6:	1101                	addi	sp,sp,-32
    800035b8:	ec06                	sd	ra,24(sp)
    800035ba:	e822                	sd	s0,16(sp)
    800035bc:	e426                	sd	s1,8(sp)
    800035be:	1000                	addi	s0,sp,32
    800035c0:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800035c2:	00020517          	auipc	a0,0x20
    800035c6:	8ce50513          	addi	a0,a0,-1842 # 80022e90 <itable>
    800035ca:	e80fd0ef          	jal	80000c4a <acquire>
  ip->ref++;
    800035ce:	449c                	lw	a5,8(s1)
    800035d0:	2785                	addiw	a5,a5,1
    800035d2:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800035d4:	00020517          	auipc	a0,0x20
    800035d8:	8bc50513          	addi	a0,a0,-1860 # 80022e90 <itable>
    800035dc:	ef6fd0ef          	jal	80000cd2 <release>
}
    800035e0:	8526                	mv	a0,s1
    800035e2:	60e2                	ld	ra,24(sp)
    800035e4:	6442                	ld	s0,16(sp)
    800035e6:	64a2                	ld	s1,8(sp)
    800035e8:	6105                	addi	sp,sp,32
    800035ea:	8082                	ret

00000000800035ec <ilock>:
{
    800035ec:	1101                	addi	sp,sp,-32
    800035ee:	ec06                	sd	ra,24(sp)
    800035f0:	e822                	sd	s0,16(sp)
    800035f2:	e426                	sd	s1,8(sp)
    800035f4:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    800035f6:	cd19                	beqz	a0,80003614 <ilock+0x28>
    800035f8:	84aa                	mv	s1,a0
    800035fa:	451c                	lw	a5,8(a0)
    800035fc:	00f05c63          	blez	a5,80003614 <ilock+0x28>
  acquiresleep(&ip->lock);
    80003600:	0541                	addi	a0,a0,16
    80003602:	57f000ef          	jal	80004380 <acquiresleep>
  if (ip->valid == 0) {
    80003606:	40bc                	lw	a5,64(s1)
    80003608:	cf89                	beqz	a5,80003622 <ilock+0x36>
}
    8000360a:	60e2                	ld	ra,24(sp)
    8000360c:	6442                	ld	s0,16(sp)
    8000360e:	64a2                	ld	s1,8(sp)
    80003610:	6105                	addi	sp,sp,32
    80003612:	8082                	ret
    80003614:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003616:	00005517          	auipc	a0,0x5
    8000361a:	e5a50513          	addi	a0,a0,-422 # 80008470 <etext+0x470>
    8000361e:	a38fd0ef          	jal	80000856 <panic>
    80003622:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003624:	40dc                	lw	a5,4(s1)
    80003626:	0047d79b          	srliw	a5,a5,0x4
    8000362a:	00020597          	auipc	a1,0x20
    8000362e:	85e5a583          	lw	a1,-1954(a1) # 80022e88 <sb+0x18>
    80003632:	9dbd                	addw	a1,a1,a5
    80003634:	4088                	lw	a0,0(s1)
    80003636:	91fff0ef          	jal	80002f54 <bread>
    8000363a:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000363c:	05850593          	addi	a1,a0,88
    80003640:	40dc                	lw	a5,4(s1)
    80003642:	8bbd                	andi	a5,a5,15
    80003644:	079a                	slli	a5,a5,0x6
    80003646:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003648:	00059783          	lh	a5,0(a1)
    8000364c:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003650:	00259783          	lh	a5,2(a1)
    80003654:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003658:	00459783          	lh	a5,4(a1)
    8000365c:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003660:	00659783          	lh	a5,6(a1)
    80003664:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003668:	459c                	lw	a5,8(a1)
    8000366a:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    8000366c:	03400613          	li	a2,52
    80003670:	05b1                	addi	a1,a1,12
    80003672:	05048513          	addi	a0,s1,80
    80003676:	ef4fd0ef          	jal	80000d6a <memmove>
    brelse(bp);
    8000367a:	854a                	mv	a0,s2
    8000367c:	9e1ff0ef          	jal	8000305c <brelse>
    ip->valid = 1;
    80003680:	4785                	li	a5,1
    80003682:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    80003684:	04449783          	lh	a5,68(s1)
    80003688:	c399                	beqz	a5,8000368e <ilock+0xa2>
    8000368a:	6902                	ld	s2,0(sp)
    8000368c:	bfbd                	j	8000360a <ilock+0x1e>
      panic("ilock: no type");
    8000368e:	00005517          	auipc	a0,0x5
    80003692:	dea50513          	addi	a0,a0,-534 # 80008478 <etext+0x478>
    80003696:	9c0fd0ef          	jal	80000856 <panic>

000000008000369a <iunlock>:
{
    8000369a:	1101                	addi	sp,sp,-32
    8000369c:	ec06                	sd	ra,24(sp)
    8000369e:	e822                	sd	s0,16(sp)
    800036a0:	e426                	sd	s1,8(sp)
    800036a2:	e04a                	sd	s2,0(sp)
    800036a4:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800036a6:	c505                	beqz	a0,800036ce <iunlock+0x34>
    800036a8:	84aa                	mv	s1,a0
    800036aa:	01050913          	addi	s2,a0,16
    800036ae:	854a                	mv	a0,s2
    800036b0:	55d000ef          	jal	8000440c <holdingsleep>
    800036b4:	cd09                	beqz	a0,800036ce <iunlock+0x34>
    800036b6:	449c                	lw	a5,8(s1)
    800036b8:	00f05b63          	blez	a5,800036ce <iunlock+0x34>
  releasesleep(&ip->lock);
    800036bc:	854a                	mv	a0,s2
    800036be:	517000ef          	jal	800043d4 <releasesleep>
}
    800036c2:	60e2                	ld	ra,24(sp)
    800036c4:	6442                	ld	s0,16(sp)
    800036c6:	64a2                	ld	s1,8(sp)
    800036c8:	6902                	ld	s2,0(sp)
    800036ca:	6105                	addi	sp,sp,32
    800036cc:	8082                	ret
    panic("iunlock");
    800036ce:	00005517          	auipc	a0,0x5
    800036d2:	dba50513          	addi	a0,a0,-582 # 80008488 <etext+0x488>
    800036d6:	980fd0ef          	jal	80000856 <panic>

00000000800036da <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800036da:	7179                	addi	sp,sp,-48
    800036dc:	f406                	sd	ra,40(sp)
    800036de:	f022                	sd	s0,32(sp)
    800036e0:	ec26                	sd	s1,24(sp)
    800036e2:	e84a                	sd	s2,16(sp)
    800036e4:	e44e                	sd	s3,8(sp)
    800036e6:	1800                	addi	s0,sp,48
    800036e8:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    800036ea:	05050493          	addi	s1,a0,80
    800036ee:	08050913          	addi	s2,a0,128
    800036f2:	a021                	j	800036fa <itrunc+0x20>
    800036f4:	0491                	addi	s1,s1,4
    800036f6:	01248b63          	beq	s1,s2,8000370c <itrunc+0x32>
    if (ip->addrs[i]) {
    800036fa:	408c                	lw	a1,0(s1)
    800036fc:	dde5                	beqz	a1,800036f4 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800036fe:	0009a503          	lw	a0,0(s3)
    80003702:	a47ff0ef          	jal	80003148 <bfree>
      ip->addrs[i] = 0;
    80003706:	0004a023          	sw	zero,0(s1)
    8000370a:	b7ed                	j	800036f4 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    8000370c:	0809a583          	lw	a1,128(s3)
    80003710:	ed89                	bnez	a1,8000372a <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003712:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003716:	854e                	mv	a0,s3
    80003718:	e21ff0ef          	jal	80003538 <iupdate>
}
    8000371c:	70a2                	ld	ra,40(sp)
    8000371e:	7402                	ld	s0,32(sp)
    80003720:	64e2                	ld	s1,24(sp)
    80003722:	6942                	ld	s2,16(sp)
    80003724:	69a2                	ld	s3,8(sp)
    80003726:	6145                	addi	sp,sp,48
    80003728:	8082                	ret
    8000372a:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000372c:	0009a503          	lw	a0,0(s3)
    80003730:	825ff0ef          	jal	80002f54 <bread>
    80003734:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    80003736:	05850493          	addi	s1,a0,88
    8000373a:	45850913          	addi	s2,a0,1112
    8000373e:	a021                	j	80003746 <itrunc+0x6c>
    80003740:	0491                	addi	s1,s1,4
    80003742:	01248963          	beq	s1,s2,80003754 <itrunc+0x7a>
      if (a[j])
    80003746:	408c                	lw	a1,0(s1)
    80003748:	dde5                	beqz	a1,80003740 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    8000374a:	0009a503          	lw	a0,0(s3)
    8000374e:	9fbff0ef          	jal	80003148 <bfree>
    80003752:	b7fd                	j	80003740 <itrunc+0x66>
    brelse(bp);
    80003754:	8552                	mv	a0,s4
    80003756:	907ff0ef          	jal	8000305c <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    8000375a:	0809a583          	lw	a1,128(s3)
    8000375e:	0009a503          	lw	a0,0(s3)
    80003762:	9e7ff0ef          	jal	80003148 <bfree>
    ip->addrs[NDIRECT] = 0;
    80003766:	0809a023          	sw	zero,128(s3)
    8000376a:	6a02                	ld	s4,0(sp)
    8000376c:	b75d                	j	80003712 <itrunc+0x38>

000000008000376e <iput>:
{
    8000376e:	7179                	addi	sp,sp,-48
    80003770:	f406                	sd	ra,40(sp)
    80003772:	f022                	sd	s0,32(sp)
    80003774:	ec26                	sd	s1,24(sp)
    80003776:	1800                	addi	s0,sp,48
    80003778:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    8000377a:	0001f517          	auipc	a0,0x1f
    8000377e:	71650513          	addi	a0,a0,1814 # 80022e90 <itable>
    80003782:	cc8fd0ef          	jal	80000c4a <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003786:	449c                	lw	a5,8(s1)
    80003788:	4705                	li	a4,1
    8000378a:	00e78f63          	beq	a5,a4,800037a8 <iput+0x3a>
  ip->ref--;
    8000378e:	37fd                	addiw	a5,a5,-1
    80003790:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003792:	0001f517          	auipc	a0,0x1f
    80003796:	6fe50513          	addi	a0,a0,1790 # 80022e90 <itable>
    8000379a:	d38fd0ef          	jal	80000cd2 <release>
}
    8000379e:	70a2                	ld	ra,40(sp)
    800037a0:	7402                	ld	s0,32(sp)
    800037a2:	64e2                	ld	s1,24(sp)
    800037a4:	6145                	addi	sp,sp,48
    800037a6:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800037a8:	40b8                	lw	a4,64(s1)
    800037aa:	d375                	beqz	a4,8000378e <iput+0x20>
    800037ac:	e84a                	sd	s2,16(sp)
    800037ae:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    800037b0:	0004aa03          	lw	s4,0(s1)
    800037b4:	0044a903          	lw	s2,4(s1)
  if (last) {
    800037b8:	04a49703          	lh	a4,74(s1)
    800037bc:	ef3d                	bnez	a4,8000383a <iput+0xcc>
    800037be:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    800037c0:	01048793          	addi	a5,s1,16
    800037c4:	89be                	mv	s3,a5
    800037c6:	853e                	mv	a0,a5
    800037c8:	3b9000ef          	jal	80004380 <acquiresleep>
    release(&itable.lock);
    800037cc:	0001f517          	auipc	a0,0x1f
    800037d0:	6c450513          	addi	a0,a0,1732 # 80022e90 <itable>
    800037d4:	cfefd0ef          	jal	80000cd2 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    800037d8:	8526                	mv	a0,s1
    800037da:	f01ff0ef          	jal	800036da <itrunc>
    ip->valid = 0;
    800037de:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800037e2:	854e                	mv	a0,s3
    800037e4:	3f1000ef          	jal	800043d4 <releasesleep>
    acquire(&itable.lock);
    800037e8:	0001f517          	auipc	a0,0x1f
    800037ec:	6a850513          	addi	a0,a0,1704 # 80022e90 <itable>
    800037f0:	c5afd0ef          	jal	80000c4a <acquire>
  ip->ref--;
    800037f4:	449c                	lw	a5,8(s1)
    800037f6:	37fd                	addiw	a5,a5,-1
    800037f8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800037fa:	0001f517          	auipc	a0,0x1f
    800037fe:	69650513          	addi	a0,a0,1686 # 80022e90 <itable>
    80003802:	cd0fd0ef          	jal	80000cd2 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003806:	0049579b          	srliw	a5,s2,0x4
    8000380a:	0001f597          	auipc	a1,0x1f
    8000380e:	67e5a583          	lw	a1,1662(a1) # 80022e88 <sb+0x18>
    80003812:	9dbd                	addw	a1,a1,a5
    80003814:	8552                	mv	a0,s4
    80003816:	f3eff0ef          	jal	80002f54 <bread>
    8000381a:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    8000381c:	00f97793          	andi	a5,s2,15
  dip->type = 0;
    80003820:	079a                	slli	a5,a5,0x6
    80003822:	97aa                	add	a5,a5,a0
    80003824:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    80003828:	1eb000ef          	jal	80004212 <log_write>
  brelse(bp);
    8000382c:	8526                	mv	a0,s1
    8000382e:	82fff0ef          	jal	8000305c <brelse>
}
    80003832:	6942                	ld	s2,16(sp)
    80003834:	69a2                	ld	s3,8(sp)
    80003836:	6a02                	ld	s4,0(sp)
    80003838:	b79d                	j	8000379e <iput+0x30>
    8000383a:	6942                	ld	s2,16(sp)
    8000383c:	6a02                	ld	s4,0(sp)
    8000383e:	bf81                	j	8000378e <iput+0x20>

0000000080003840 <iunlockput>:
{
    80003840:	1101                	addi	sp,sp,-32
    80003842:	ec06                	sd	ra,24(sp)
    80003844:	e822                	sd	s0,16(sp)
    80003846:	e426                	sd	s1,8(sp)
    80003848:	1000                	addi	s0,sp,32
    8000384a:	84aa                	mv	s1,a0
  iunlock(ip);
    8000384c:	e4fff0ef          	jal	8000369a <iunlock>
  iput(ip);
    80003850:	8526                	mv	a0,s1
    80003852:	f1dff0ef          	jal	8000376e <iput>
}
    80003856:	60e2                	ld	ra,24(sp)
    80003858:	6442                	ld	s0,16(sp)
    8000385a:	64a2                	ld	s1,8(sp)
    8000385c:	6105                	addi	sp,sp,32
    8000385e:	8082                	ret

0000000080003860 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003860:	0001f717          	auipc	a4,0x1f
    80003864:	61c72703          	lw	a4,1564(a4) # 80022e7c <sb+0xc>
    80003868:	4785                	li	a5,1
    8000386a:	0ae7fe63          	bgeu	a5,a4,80003926 <ireclaim+0xc6>
{
    8000386e:	7139                	addi	sp,sp,-64
    80003870:	fc06                	sd	ra,56(sp)
    80003872:	f822                	sd	s0,48(sp)
    80003874:	f426                	sd	s1,40(sp)
    80003876:	f04a                	sd	s2,32(sp)
    80003878:	ec4e                	sd	s3,24(sp)
    8000387a:	e852                	sd	s4,16(sp)
    8000387c:	e456                	sd	s5,8(sp)
    8000387e:	e05a                	sd	s6,0(sp)
    80003880:	0080                	addi	s0,sp,64
    80003882:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003884:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003886:	0001fa17          	auipc	s4,0x1f
    8000388a:	5eaa0a13          	addi	s4,s4,1514 # 80022e70 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    8000388e:	00005b17          	auipc	s6,0x5
    80003892:	c02b0b13          	addi	s6,s6,-1022 # 80008490 <etext+0x490>
    80003896:	a099                	j	800038dc <ireclaim+0x7c>
    80003898:	85ce                	mv	a1,s3
    8000389a:	855a                	mv	a0,s6
    8000389c:	c91fc0ef          	jal	8000052c <printk>
      ip = iget(dev, inum);
    800038a0:	85ce                	mv	a1,s3
    800038a2:	8556                	mv	a0,s5
    800038a4:	ad7ff0ef          	jal	8000337a <iget>
    800038a8:	89aa                	mv	s3,a0
    brelse(bp);
    800038aa:	854a                	mv	a0,s2
    800038ac:	fb0ff0ef          	jal	8000305c <brelse>
    if (ip) {
    800038b0:	00098f63          	beqz	s3,800038ce <ireclaim+0x6e>
      begin_op();
    800038b4:	7b0000ef          	jal	80004064 <begin_op>
      ilock(ip);
    800038b8:	854e                	mv	a0,s3
    800038ba:	d33ff0ef          	jal	800035ec <ilock>
      iunlock(ip);
    800038be:	854e                	mv	a0,s3
    800038c0:	ddbff0ef          	jal	8000369a <iunlock>
      iput(ip);
    800038c4:	854e                	mv	a0,s3
    800038c6:	ea9ff0ef          	jal	8000376e <iput>
      end_op();
    800038ca:	027000ef          	jal	800040f0 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800038ce:	0485                	addi	s1,s1,1
    800038d0:	00ca2703          	lw	a4,12(s4)
    800038d4:	0004879b          	sext.w	a5,s1
    800038d8:	02e7fd63          	bgeu	a5,a4,80003912 <ireclaim+0xb2>
    800038dc:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800038e0:	0044d593          	srli	a1,s1,0x4
    800038e4:	018a2783          	lw	a5,24(s4)
    800038e8:	9dbd                	addw	a1,a1,a5
    800038ea:	8556                	mv	a0,s5
    800038ec:	e68ff0ef          	jal	80002f54 <bread>
    800038f0:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800038f2:	05850793          	addi	a5,a0,88
    800038f6:	00f9f713          	andi	a4,s3,15
    800038fa:	071a                	slli	a4,a4,0x6
    800038fc:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    800038fe:	00079703          	lh	a4,0(a5)
    80003902:	c701                	beqz	a4,8000390a <ireclaim+0xaa>
    80003904:	00679783          	lh	a5,6(a5)
    80003908:	dbc1                	beqz	a5,80003898 <ireclaim+0x38>
    brelse(bp);
    8000390a:	854a                	mv	a0,s2
    8000390c:	f50ff0ef          	jal	8000305c <brelse>
    if (ip) {
    80003910:	bf7d                	j	800038ce <ireclaim+0x6e>
}
    80003912:	70e2                	ld	ra,56(sp)
    80003914:	7442                	ld	s0,48(sp)
    80003916:	74a2                	ld	s1,40(sp)
    80003918:	7902                	ld	s2,32(sp)
    8000391a:	69e2                	ld	s3,24(sp)
    8000391c:	6a42                	ld	s4,16(sp)
    8000391e:	6aa2                	ld	s5,8(sp)
    80003920:	6b02                	ld	s6,0(sp)
    80003922:	6121                	addi	sp,sp,64
    80003924:	8082                	ret
    80003926:	8082                	ret

0000000080003928 <fsinit>:
{
    80003928:	1101                	addi	sp,sp,-32
    8000392a:	ec06                	sd	ra,24(sp)
    8000392c:	e822                	sd	s0,16(sp)
    8000392e:	e426                	sd	s1,8(sp)
    80003930:	e04a                	sd	s2,0(sp)
    80003932:	1000                	addi	s0,sp,32
    80003934:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003936:	4585                	li	a1,1
    80003938:	e1cff0ef          	jal	80002f54 <bread>
    8000393c:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000393e:	02000613          	li	a2,32
    80003942:	05850593          	addi	a1,a0,88
    80003946:	0001f517          	auipc	a0,0x1f
    8000394a:	52a50513          	addi	a0,a0,1322 # 80022e70 <sb>
    8000394e:	c1cfd0ef          	jal	80000d6a <memmove>
  brelse(bp);
    80003952:	8526                	mv	a0,s1
    80003954:	f08ff0ef          	jal	8000305c <brelse>
  if (sb.magic != FSMAGIC)
    80003958:	0001f717          	auipc	a4,0x1f
    8000395c:	51872703          	lw	a4,1304(a4) # 80022e70 <sb>
    80003960:	102037b7          	lui	a5,0x10203
    80003964:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003968:	02f71263          	bne	a4,a5,8000398c <fsinit+0x64>
  initlog(dev, &sb);
    8000396c:	0001f597          	auipc	a1,0x1f
    80003970:	50458593          	addi	a1,a1,1284 # 80022e70 <sb>
    80003974:	854a                	mv	a0,s2
    80003976:	66c000ef          	jal	80003fe2 <initlog>
  ireclaim(dev);
    8000397a:	854a                	mv	a0,s2
    8000397c:	ee5ff0ef          	jal	80003860 <ireclaim>
}
    80003980:	60e2                	ld	ra,24(sp)
    80003982:	6442                	ld	s0,16(sp)
    80003984:	64a2                	ld	s1,8(sp)
    80003986:	6902                	ld	s2,0(sp)
    80003988:	6105                	addi	sp,sp,32
    8000398a:	8082                	ret
    panic("invalid file system");
    8000398c:	00005517          	auipc	a0,0x5
    80003990:	b2450513          	addi	a0,a0,-1244 # 800084b0 <etext+0x4b0>
    80003994:	ec3fc0ef          	jal	80000856 <panic>

0000000080003998 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003998:	1141                	addi	sp,sp,-16
    8000399a:	e406                	sd	ra,8(sp)
    8000399c:	e022                	sd	s0,0(sp)
    8000399e:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    800039a0:	411c                	lw	a5,0(a0)
    800039a2:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    800039a4:	415c                	lw	a5,4(a0)
    800039a6:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    800039a8:	04451783          	lh	a5,68(a0)
    800039ac:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    800039b0:	04a51783          	lh	a5,74(a0)
    800039b4:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    800039b8:	04c56783          	lwu	a5,76(a0)
    800039bc:	e99c                	sd	a5,16(a1)
}
    800039be:	60a2                	ld	ra,8(sp)
    800039c0:	6402                	ld	s0,0(sp)
    800039c2:	0141                	addi	sp,sp,16
    800039c4:	8082                	ret

00000000800039c6 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    800039c6:	457c                	lw	a5,76(a0)
    800039c8:	0ed7e663          	bltu	a5,a3,80003ab4 <readi+0xee>
{
    800039cc:	7159                	addi	sp,sp,-112
    800039ce:	f486                	sd	ra,104(sp)
    800039d0:	f0a2                	sd	s0,96(sp)
    800039d2:	eca6                	sd	s1,88(sp)
    800039d4:	e0d2                	sd	s4,64(sp)
    800039d6:	fc56                	sd	s5,56(sp)
    800039d8:	f85a                	sd	s6,48(sp)
    800039da:	f45e                	sd	s7,40(sp)
    800039dc:	1880                	addi	s0,sp,112
    800039de:	8b2a                	mv	s6,a0
    800039e0:	8bae                	mv	s7,a1
    800039e2:	8a32                	mv	s4,a2
    800039e4:	84b6                	mv	s1,a3
    800039e6:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    800039e8:	9f35                	addw	a4,a4,a3
    return 0;
    800039ea:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    800039ec:	0ad76b63          	bltu	a4,a3,80003aa2 <readi+0xdc>
    800039f0:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    800039f2:	00e7f463          	bgeu	a5,a4,800039fa <readi+0x34>
    n = ip->size - off;
    800039f6:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    800039fa:	080a8b63          	beqz	s5,80003a90 <readi+0xca>
    800039fe:	e8ca                	sd	s2,80(sp)
    80003a00:	f062                	sd	s8,32(sp)
    80003a02:	ec66                	sd	s9,24(sp)
    80003a04:	e86a                	sd	s10,16(sp)
    80003a06:	e46e                	sd	s11,8(sp)
    80003a08:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003a0a:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003a0e:	5c7d                	li	s8,-1
    80003a10:	a80d                	j	80003a42 <readi+0x7c>
    80003a12:	020d1d93          	slli	s11,s10,0x20
    80003a16:	020ddd93          	srli	s11,s11,0x20
    80003a1a:	05890613          	addi	a2,s2,88
    80003a1e:	86ee                	mv	a3,s11
    80003a20:	963e                	add	a2,a2,a5
    80003a22:	85d2                	mv	a1,s4
    80003a24:	855e                	mv	a0,s7
    80003a26:	965fe0ef          	jal	8000238a <either_copyout>
    80003a2a:	05850363          	beq	a0,s8,80003a70 <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003a2e:	854a                	mv	a0,s2
    80003a30:	e2cff0ef          	jal	8000305c <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003a34:	013d09bb          	addw	s3,s10,s3
    80003a38:	009d04bb          	addw	s1,s10,s1
    80003a3c:	9a6e                	add	s4,s4,s11
    80003a3e:	0559f363          	bgeu	s3,s5,80003a84 <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80003a42:	00a4d59b          	srliw	a1,s1,0xa
    80003a46:	855a                	mv	a0,s6
    80003a48:	873ff0ef          	jal	800032ba <bmap>
    80003a4c:	85aa                	mv	a1,a0
    if (addr == 0)
    80003a4e:	c139                	beqz	a0,80003a94 <readi+0xce>
    bp = bread(ip->dev, addr);
    80003a50:	000b2503          	lw	a0,0(s6)
    80003a54:	d00ff0ef          	jal	80002f54 <bread>
    80003a58:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003a5a:	3ff4f793          	andi	a5,s1,1023
    80003a5e:	40fc873b          	subw	a4,s9,a5
    80003a62:	413a86bb          	subw	a3,s5,s3
    80003a66:	8d3a                	mv	s10,a4
    80003a68:	fae6f5e3          	bgeu	a3,a4,80003a12 <readi+0x4c>
    80003a6c:	8d36                	mv	s10,a3
    80003a6e:	b755                	j	80003a12 <readi+0x4c>
      brelse(bp);
    80003a70:	854a                	mv	a0,s2
    80003a72:	deaff0ef          	jal	8000305c <brelse>
      tot = -1;
    80003a76:	59fd                	li	s3,-1
      break;
    80003a78:	6946                	ld	s2,80(sp)
    80003a7a:	7c02                	ld	s8,32(sp)
    80003a7c:	6ce2                	ld	s9,24(sp)
    80003a7e:	6d42                	ld	s10,16(sp)
    80003a80:	6da2                	ld	s11,8(sp)
    80003a82:	a831                	j	80003a9e <readi+0xd8>
    80003a84:	6946                	ld	s2,80(sp)
    80003a86:	7c02                	ld	s8,32(sp)
    80003a88:	6ce2                	ld	s9,24(sp)
    80003a8a:	6d42                	ld	s10,16(sp)
    80003a8c:	6da2                	ld	s11,8(sp)
    80003a8e:	a801                	j	80003a9e <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003a90:	89d6                	mv	s3,s5
    80003a92:	a031                	j	80003a9e <readi+0xd8>
    80003a94:	6946                	ld	s2,80(sp)
    80003a96:	7c02                	ld	s8,32(sp)
    80003a98:	6ce2                	ld	s9,24(sp)
    80003a9a:	6d42                	ld	s10,16(sp)
    80003a9c:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003a9e:	854e                	mv	a0,s3
    80003aa0:	69a6                	ld	s3,72(sp)
}
    80003aa2:	70a6                	ld	ra,104(sp)
    80003aa4:	7406                	ld	s0,96(sp)
    80003aa6:	64e6                	ld	s1,88(sp)
    80003aa8:	6a06                	ld	s4,64(sp)
    80003aaa:	7ae2                	ld	s5,56(sp)
    80003aac:	7b42                	ld	s6,48(sp)
    80003aae:	7ba2                	ld	s7,40(sp)
    80003ab0:	6165                	addi	sp,sp,112
    80003ab2:	8082                	ret
    return 0;
    80003ab4:	4501                	li	a0,0
}
    80003ab6:	8082                	ret

0000000080003ab8 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003ab8:	457c                	lw	a5,76(a0)
    80003aba:	0ed7ee63          	bltu	a5,a3,80003bb6 <writei+0xfe>
{
    80003abe:	7159                	addi	sp,sp,-112
    80003ac0:	f486                	sd	ra,104(sp)
    80003ac2:	f0a2                	sd	s0,96(sp)
    80003ac4:	e8ca                	sd	s2,80(sp)
    80003ac6:	e0d2                	sd	s4,64(sp)
    80003ac8:	fc56                	sd	s5,56(sp)
    80003aca:	f85a                	sd	s6,48(sp)
    80003acc:	f45e                	sd	s7,40(sp)
    80003ace:	1880                	addi	s0,sp,112
    80003ad0:	8aaa                	mv	s5,a0
    80003ad2:	8bae                	mv	s7,a1
    80003ad4:	8a32                	mv	s4,a2
    80003ad6:	8936                	mv	s2,a3
    80003ad8:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003ada:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003ade:	00043737          	lui	a4,0x43
    80003ae2:	0cf76c63          	bltu	a4,a5,80003bba <writei+0x102>
    80003ae6:	0cd7ea63          	bltu	a5,a3,80003bba <writei+0x102>
    80003aea:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003aec:	0a0b0d63          	beqz	s6,80003ba6 <writei+0xee>
    80003af0:	eca6                	sd	s1,88(sp)
    80003af2:	f062                	sd	s8,32(sp)
    80003af4:	ec66                	sd	s9,24(sp)
    80003af6:	e86a                	sd	s10,16(sp)
    80003af8:	e46e                	sd	s11,8(sp)
    80003afa:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003afc:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003b00:	5c7d                	li	s8,-1
    80003b02:	a825                	j	80003b3a <writei+0x82>
    80003b04:	020d1d93          	slli	s11,s10,0x20
    80003b08:	020ddd93          	srli	s11,s11,0x20
    80003b0c:	05848513          	addi	a0,s1,88
    80003b10:	86ee                	mv	a3,s11
    80003b12:	8652                	mv	a2,s4
    80003b14:	85de                	mv	a1,s7
    80003b16:	953e                	add	a0,a0,a5
    80003b18:	8bffe0ef          	jal	800023d6 <either_copyin>
    80003b1c:	05850663          	beq	a0,s8,80003b68 <writei+0xb0>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003b20:	8526                	mv	a0,s1
    80003b22:	6f0000ef          	jal	80004212 <log_write>
    brelse(bp);
    80003b26:	8526                	mv	a0,s1
    80003b28:	d34ff0ef          	jal	8000305c <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003b2c:	013d09bb          	addw	s3,s10,s3
    80003b30:	012d093b          	addw	s2,s10,s2
    80003b34:	9a6e                	add	s4,s4,s11
    80003b36:	0369ff63          	bgeu	s3,s6,80003b74 <writei+0xbc>
    uint addr = bmap(ip, off / BSIZE);
    80003b3a:	00a9559b          	srliw	a1,s2,0xa
    80003b3e:	8556                	mv	a0,s5
    80003b40:	f7aff0ef          	jal	800032ba <bmap>
    80003b44:	85aa                	mv	a1,a0
    if (addr == 0)
    80003b46:	c51d                	beqz	a0,80003b74 <writei+0xbc>
    bp = bread(ip->dev, addr);
    80003b48:	000aa503          	lw	a0,0(s5)
    80003b4c:	c08ff0ef          	jal	80002f54 <bread>
    80003b50:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003b52:	3ff97793          	andi	a5,s2,1023
    80003b56:	40fc873b          	subw	a4,s9,a5
    80003b5a:	413b06bb          	subw	a3,s6,s3
    80003b5e:	8d3a                	mv	s10,a4
    80003b60:	fae6f2e3          	bgeu	a3,a4,80003b04 <writei+0x4c>
    80003b64:	8d36                	mv	s10,a3
    80003b66:	bf79                	j	80003b04 <writei+0x4c>
      log_write(bp);
    80003b68:	8526                	mv	a0,s1
    80003b6a:	6a8000ef          	jal	80004212 <log_write>
      brelse(bp);
    80003b6e:	8526                	mv	a0,s1
    80003b70:	cecff0ef          	jal	8000305c <brelse>
  }

  if (off > ip->size)
    80003b74:	04caa783          	lw	a5,76(s5)
    80003b78:	0327f963          	bgeu	a5,s2,80003baa <writei+0xf2>
    ip->size = off;
    80003b7c:	052aa623          	sw	s2,76(s5)
    80003b80:	64e6                	ld	s1,88(sp)
    80003b82:	7c02                	ld	s8,32(sp)
    80003b84:	6ce2                	ld	s9,24(sp)
    80003b86:	6d42                	ld	s10,16(sp)
    80003b88:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003b8a:	8556                	mv	a0,s5
    80003b8c:	9adff0ef          	jal	80003538 <iupdate>

  return tot;
    80003b90:	854e                	mv	a0,s3
    80003b92:	69a6                	ld	s3,72(sp)
}
    80003b94:	70a6                	ld	ra,104(sp)
    80003b96:	7406                	ld	s0,96(sp)
    80003b98:	6946                	ld	s2,80(sp)
    80003b9a:	6a06                	ld	s4,64(sp)
    80003b9c:	7ae2                	ld	s5,56(sp)
    80003b9e:	7b42                	ld	s6,48(sp)
    80003ba0:	7ba2                	ld	s7,40(sp)
    80003ba2:	6165                	addi	sp,sp,112
    80003ba4:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003ba6:	89da                	mv	s3,s6
    80003ba8:	b7cd                	j	80003b8a <writei+0xd2>
    80003baa:	64e6                	ld	s1,88(sp)
    80003bac:	7c02                	ld	s8,32(sp)
    80003bae:	6ce2                	ld	s9,24(sp)
    80003bb0:	6d42                	ld	s10,16(sp)
    80003bb2:	6da2                	ld	s11,8(sp)
    80003bb4:	bfd9                	j	80003b8a <writei+0xd2>
    return -1;
    80003bb6:	557d                	li	a0,-1
}
    80003bb8:	8082                	ret
    return -1;
    80003bba:	557d                	li	a0,-1
    80003bbc:	bfe1                	j	80003b94 <writei+0xdc>

0000000080003bbe <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003bbe:	1141                	addi	sp,sp,-16
    80003bc0:	e406                	sd	ra,8(sp)
    80003bc2:	e022                	sd	s0,0(sp)
    80003bc4:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003bc6:	4639                	li	a2,14
    80003bc8:	a16fd0ef          	jal	80000dde <strncmp>
}
    80003bcc:	60a2                	ld	ra,8(sp)
    80003bce:	6402                	ld	s0,0(sp)
    80003bd0:	0141                	addi	sp,sp,16
    80003bd2:	8082                	ret

0000000080003bd4 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003bd4:	711d                	addi	sp,sp,-96
    80003bd6:	ec86                	sd	ra,88(sp)
    80003bd8:	e8a2                	sd	s0,80(sp)
    80003bda:	e4a6                	sd	s1,72(sp)
    80003bdc:	e0ca                	sd	s2,64(sp)
    80003bde:	fc4e                	sd	s3,56(sp)
    80003be0:	f852                	sd	s4,48(sp)
    80003be2:	f456                	sd	s5,40(sp)
    80003be4:	f05a                	sd	s6,32(sp)
    80003be6:	ec5e                	sd	s7,24(sp)
    80003be8:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003bea:	04451703          	lh	a4,68(a0)
    80003bee:	4785                	li	a5,1
    80003bf0:	00f71f63          	bne	a4,a5,80003c0e <dirlookup+0x3a>
    80003bf4:	892a                	mv	s2,a0
    80003bf6:	8aae                	mv	s5,a1
    80003bf8:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003bfa:	457c                	lw	a5,76(a0)
    80003bfc:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003bfe:	fa040a13          	addi	s4,s0,-96
    80003c02:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003c04:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003c08:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003c0a:	e39d                	bnez	a5,80003c30 <dirlookup+0x5c>
    80003c0c:	a8b9                	j	80003c6a <dirlookup+0x96>
    panic("dirlookup not DIR");
    80003c0e:	00005517          	auipc	a0,0x5
    80003c12:	8ba50513          	addi	a0,a0,-1862 # 800084c8 <etext+0x4c8>
    80003c16:	c41fc0ef          	jal	80000856 <panic>
      panic("dirlookup read");
    80003c1a:	00005517          	auipc	a0,0x5
    80003c1e:	8c650513          	addi	a0,a0,-1850 # 800084e0 <etext+0x4e0>
    80003c22:	c35fc0ef          	jal	80000856 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003c26:	24c1                	addiw	s1,s1,16
    80003c28:	04c92783          	lw	a5,76(s2)
    80003c2c:	02f4fe63          	bgeu	s1,a5,80003c68 <dirlookup+0x94>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c30:	874e                	mv	a4,s3
    80003c32:	86a6                	mv	a3,s1
    80003c34:	8652                	mv	a2,s4
    80003c36:	4581                	li	a1,0
    80003c38:	854a                	mv	a0,s2
    80003c3a:	d8dff0ef          	jal	800039c6 <readi>
    80003c3e:	fd351ee3          	bne	a0,s3,80003c1a <dirlookup+0x46>
    if (de.inum == 0)
    80003c42:	fa045783          	lhu	a5,-96(s0)
    80003c46:	d3e5                	beqz	a5,80003c26 <dirlookup+0x52>
    if (namecmp(name, de.name) == 0) {
    80003c48:	85da                	mv	a1,s6
    80003c4a:	8556                	mv	a0,s5
    80003c4c:	f73ff0ef          	jal	80003bbe <namecmp>
    80003c50:	f979                	bnez	a0,80003c26 <dirlookup+0x52>
      if (poff)
    80003c52:	000b8463          	beqz	s7,80003c5a <dirlookup+0x86>
        *poff = off;
    80003c56:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003c5a:	fa045583          	lhu	a1,-96(s0)
    80003c5e:	00092503          	lw	a0,0(s2)
    80003c62:	f18ff0ef          	jal	8000337a <iget>
    80003c66:	a011                	j	80003c6a <dirlookup+0x96>
  return 0;
    80003c68:	4501                	li	a0,0
}
    80003c6a:	60e6                	ld	ra,88(sp)
    80003c6c:	6446                	ld	s0,80(sp)
    80003c6e:	64a6                	ld	s1,72(sp)
    80003c70:	6906                	ld	s2,64(sp)
    80003c72:	79e2                	ld	s3,56(sp)
    80003c74:	7a42                	ld	s4,48(sp)
    80003c76:	7aa2                	ld	s5,40(sp)
    80003c78:	7b02                	ld	s6,32(sp)
    80003c7a:	6be2                	ld	s7,24(sp)
    80003c7c:	6125                	addi	sp,sp,96
    80003c7e:	8082                	ret

0000000080003c80 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80003c80:	711d                	addi	sp,sp,-96
    80003c82:	ec86                	sd	ra,88(sp)
    80003c84:	e8a2                	sd	s0,80(sp)
    80003c86:	e4a6                	sd	s1,72(sp)
    80003c88:	e0ca                	sd	s2,64(sp)
    80003c8a:	fc4e                	sd	s3,56(sp)
    80003c8c:	f852                	sd	s4,48(sp)
    80003c8e:	f456                	sd	s5,40(sp)
    80003c90:	f05a                	sd	s6,32(sp)
    80003c92:	ec5e                	sd	s7,24(sp)
    80003c94:	e862                	sd	s8,16(sp)
    80003c96:	e466                	sd	s9,8(sp)
    80003c98:	e06a                	sd	s10,0(sp)
    80003c9a:	1080                	addi	s0,sp,96
    80003c9c:	84aa                	mv	s1,a0
    80003c9e:	8b2e                	mv	s6,a1
    80003ca0:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80003ca2:	00054703          	lbu	a4,0(a0)
    80003ca6:	02f00793          	li	a5,47
    80003caa:	00f70f63          	beq	a4,a5,80003cc8 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003cae:	cc5fd0ef          	jal	80001972 <myproc>
    80003cb2:	15053503          	ld	a0,336(a0)
    80003cb6:	901ff0ef          	jal	800035b6 <idup>
    80003cba:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003cbc:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80003cc0:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003cc2:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003cc4:	4b85                	li	s7,1
    80003cc6:	a07d                	j	80003d74 <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80003cc8:	4585                	li	a1,1
    80003cca:	852e                	mv	a0,a1
    80003ccc:	eaeff0ef          	jal	8000337a <iget>
    80003cd0:	8a2a                	mv	s4,a0
    80003cd2:	b7ed                	j	80003cbc <namex+0x3c>
      iunlockput(ip);
    80003cd4:	8552                	mv	a0,s4
    80003cd6:	b6bff0ef          	jal	80003840 <iunlockput>
      return 0;
    80003cda:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003cdc:	8552                	mv	a0,s4
    80003cde:	60e6                	ld	ra,88(sp)
    80003ce0:	6446                	ld	s0,80(sp)
    80003ce2:	64a6                	ld	s1,72(sp)
    80003ce4:	6906                	ld	s2,64(sp)
    80003ce6:	79e2                	ld	s3,56(sp)
    80003ce8:	7a42                	ld	s4,48(sp)
    80003cea:	7aa2                	ld	s5,40(sp)
    80003cec:	7b02                	ld	s6,32(sp)
    80003cee:	6be2                	ld	s7,24(sp)
    80003cf0:	6c42                	ld	s8,16(sp)
    80003cf2:	6ca2                	ld	s9,8(sp)
    80003cf4:	6d02                	ld	s10,0(sp)
    80003cf6:	6125                	addi	sp,sp,96
    80003cf8:	8082                	ret
      iunlockput(ip);
    80003cfa:	8552                	mv	a0,s4
    80003cfc:	b45ff0ef          	jal	80003840 <iunlockput>
      return 0;
    80003d00:	4a01                	li	s4,0
    80003d02:	bfe9                	j	80003cdc <namex+0x5c>
      iunlock(ip);
    80003d04:	8552                	mv	a0,s4
    80003d06:	995ff0ef          	jal	8000369a <iunlock>
      return ip;
    80003d0a:	bfc9                	j	80003cdc <namex+0x5c>
      iunlockput(ip);
    80003d0c:	8552                	mv	a0,s4
    80003d0e:	b33ff0ef          	jal	80003840 <iunlockput>
      return 0;
    80003d12:	8a4a                	mv	s4,s2
    80003d14:	b7e1                	j	80003cdc <namex+0x5c>
  while (*path != '/' && *path != 0)
    80003d16:	8926                	mv	s2,s1
  len = path - s;
    80003d18:	4d01                	li	s10,0
    80003d1a:	4601                	li	a2,0
    memmove(name, s, len);
    80003d1c:	2601                	sext.w	a2,a2
    80003d1e:	85a6                	mv	a1,s1
    80003d20:	8556                	mv	a0,s5
    80003d22:	848fd0ef          	jal	80000d6a <memmove>
    name[len] = 0;
    80003d26:	9d56                	add	s10,s10,s5
    80003d28:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffd81b8>
  while (*path == '/')
    80003d2c:	00094783          	lbu	a5,0(s2)
    80003d30:	09379b63          	bne	a5,s3,80003dc6 <namex+0x146>
    80003d34:	84ca                	mv	s1,s2
    path++;
    80003d36:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003d38:	0004c783          	lbu	a5,0(s1)
    80003d3c:	ff378de3          	beq	a5,s3,80003d36 <namex+0xb6>
    ilock(ip);
    80003d40:	8552                	mv	a0,s4
    80003d42:	8abff0ef          	jal	800035ec <ilock>
    if (ip->type != T_DIR) {
    80003d46:	044a1783          	lh	a5,68(s4)
    80003d4a:	f97795e3          	bne	a5,s7,80003cd4 <namex+0x54>
    if (ip->nlink == 0) {
    80003d4e:	04aa1783          	lh	a5,74(s4)
    80003d52:	d7c5                	beqz	a5,80003cfa <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80003d54:	000b0563          	beqz	s6,80003d5e <namex+0xde>
    80003d58:	0004c783          	lbu	a5,0(s1)
    80003d5c:	d7c5                	beqz	a5,80003d04 <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003d5e:	4601                	li	a2,0
    80003d60:	85d6                	mv	a1,s5
    80003d62:	8552                	mv	a0,s4
    80003d64:	e71ff0ef          	jal	80003bd4 <dirlookup>
    80003d68:	892a                	mv	s2,a0
    80003d6a:	d14d                	beqz	a0,80003d0c <namex+0x8c>
    iunlockput(ip);
    80003d6c:	8552                	mv	a0,s4
    80003d6e:	ad3ff0ef          	jal	80003840 <iunlockput>
    ip = next;
    80003d72:	8a4a                	mv	s4,s2
  while (*path == '/')
    80003d74:	0004c783          	lbu	a5,0(s1)
    80003d78:	01379763          	bne	a5,s3,80003d86 <namex+0x106>
    path++;
    80003d7c:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003d7e:	0004c783          	lbu	a5,0(s1)
    80003d82:	ff378de3          	beq	a5,s3,80003d7c <namex+0xfc>
  if (*path == 0)
    80003d86:	c7a1                	beqz	a5,80003dce <namex+0x14e>
  while (*path != '/' && *path != 0)
    80003d88:	0004c783          	lbu	a5,0(s1)
    80003d8c:	fd178713          	addi	a4,a5,-47
    80003d90:	d359                	beqz	a4,80003d16 <namex+0x96>
    80003d92:	d3d1                	beqz	a5,80003d16 <namex+0x96>
    80003d94:	8926                	mv	s2,s1
    path++;
    80003d96:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80003d98:	00094783          	lbu	a5,0(s2)
    80003d9c:	fd178713          	addi	a4,a5,-47
    80003da0:	c311                	beqz	a4,80003da4 <namex+0x124>
    80003da2:	fbf5                	bnez	a5,80003d96 <namex+0x116>
  len = path - s;
    80003da4:	40990633          	sub	a2,s2,s1
    80003da8:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80003dac:	f7ac58e3          	bge	s8,s10,80003d1c <namex+0x9c>
    memmove(name, s, DIRSIZ);
    80003db0:	8666                	mv	a2,s9
    80003db2:	85a6                	mv	a1,s1
    80003db4:	8556                	mv	a0,s5
    80003db6:	fb5fc0ef          	jal	80000d6a <memmove>
  while (*path == '/')
    80003dba:	00094783          	lbu	a5,0(s2)
    80003dbe:	84ca                	mv	s1,s2
    80003dc0:	f7378be3          	beq	a5,s3,80003d36 <namex+0xb6>
    80003dc4:	bfb5                	j	80003d40 <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80003dc6:	00090463          	beqz	s2,80003dce <namex+0x14e>
    80003dca:	84ca                	mv	s1,s2
    80003dcc:	bf95                	j	80003d40 <namex+0xc0>
  if (nameiparent) {
    80003dce:	f00b07e3          	beqz	s6,80003cdc <namex+0x5c>
    iput(ip);
    80003dd2:	8552                	mv	a0,s4
    80003dd4:	99bff0ef          	jal	8000376e <iput>
    return 0;
    80003dd8:	4a01                	li	s4,0
    80003dda:	b709                	j	80003cdc <namex+0x5c>

0000000080003ddc <dirlink>:
{
    80003ddc:	715d                	addi	sp,sp,-80
    80003dde:	e486                	sd	ra,72(sp)
    80003de0:	e0a2                	sd	s0,64(sp)
    80003de2:	f84a                	sd	s2,48(sp)
    80003de4:	ec56                	sd	s5,24(sp)
    80003de6:	e85a                	sd	s6,16(sp)
    80003de8:	0880                	addi	s0,sp,80
    80003dea:	892a                	mv	s2,a0
    80003dec:	8aae                	mv	s5,a1
    80003dee:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003df0:	4601                	li	a2,0
    80003df2:	de3ff0ef          	jal	80003bd4 <dirlookup>
    80003df6:	ed1d                	bnez	a0,80003e34 <dirlink+0x58>
    80003df8:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003dfa:	04c92483          	lw	s1,76(s2)
    80003dfe:	c4b9                	beqz	s1,80003e4c <dirlink+0x70>
    80003e00:	f44e                	sd	s3,40(sp)
    80003e02:	f052                	sd	s4,32(sp)
    80003e04:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003e06:	fb040a13          	addi	s4,s0,-80
    80003e0a:	49c1                	li	s3,16
    80003e0c:	874e                	mv	a4,s3
    80003e0e:	86a6                	mv	a3,s1
    80003e10:	8652                	mv	a2,s4
    80003e12:	4581                	li	a1,0
    80003e14:	854a                	mv	a0,s2
    80003e16:	bb1ff0ef          	jal	800039c6 <readi>
    80003e1a:	03351163          	bne	a0,s3,80003e3c <dirlink+0x60>
    if (de.inum == 0)
    80003e1e:	fb045783          	lhu	a5,-80(s0)
    80003e22:	c39d                	beqz	a5,80003e48 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003e24:	24c1                	addiw	s1,s1,16
    80003e26:	04c92783          	lw	a5,76(s2)
    80003e2a:	fef4e1e3          	bltu	s1,a5,80003e0c <dirlink+0x30>
    80003e2e:	79a2                	ld	s3,40(sp)
    80003e30:	7a02                	ld	s4,32(sp)
    80003e32:	a829                	j	80003e4c <dirlink+0x70>
    iput(ip);
    80003e34:	93bff0ef          	jal	8000376e <iput>
    return -1;
    80003e38:	557d                	li	a0,-1
    80003e3a:	a83d                	j	80003e78 <dirlink+0x9c>
      panic("dirlink read");
    80003e3c:	00004517          	auipc	a0,0x4
    80003e40:	6b450513          	addi	a0,a0,1716 # 800084f0 <etext+0x4f0>
    80003e44:	a13fc0ef          	jal	80000856 <panic>
    80003e48:	79a2                	ld	s3,40(sp)
    80003e4a:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003e4c:	4639                	li	a2,14
    80003e4e:	85d6                	mv	a1,s5
    80003e50:	fb240513          	addi	a0,s0,-78
    80003e54:	fc5fc0ef          	jal	80000e18 <strncpy>
  de.inum = inum;
    80003e58:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003e5c:	4741                	li	a4,16
    80003e5e:	86a6                	mv	a3,s1
    80003e60:	fb040613          	addi	a2,s0,-80
    80003e64:	4581                	li	a1,0
    80003e66:	854a                	mv	a0,s2
    80003e68:	c51ff0ef          	jal	80003ab8 <writei>
    80003e6c:	1541                	addi	a0,a0,-16
    80003e6e:	00a03533          	snez	a0,a0
    80003e72:	40a0053b          	negw	a0,a0
    80003e76:	74e2                	ld	s1,56(sp)
}
    80003e78:	60a6                	ld	ra,72(sp)
    80003e7a:	6406                	ld	s0,64(sp)
    80003e7c:	7942                	ld	s2,48(sp)
    80003e7e:	6ae2                	ld	s5,24(sp)
    80003e80:	6b42                	ld	s6,16(sp)
    80003e82:	6161                	addi	sp,sp,80
    80003e84:	8082                	ret

0000000080003e86 <namei>:

struct inode *
namei(char *path)
{
    80003e86:	1101                	addi	sp,sp,-32
    80003e88:	ec06                	sd	ra,24(sp)
    80003e8a:	e822                	sd	s0,16(sp)
    80003e8c:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003e8e:	fe040613          	addi	a2,s0,-32
    80003e92:	4581                	li	a1,0
    80003e94:	dedff0ef          	jal	80003c80 <namex>
}
    80003e98:	60e2                	ld	ra,24(sp)
    80003e9a:	6442                	ld	s0,16(sp)
    80003e9c:	6105                	addi	sp,sp,32
    80003e9e:	8082                	ret

0000000080003ea0 <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003ea0:	1141                	addi	sp,sp,-16
    80003ea2:	e406                	sd	ra,8(sp)
    80003ea4:	e022                	sd	s0,0(sp)
    80003ea6:	0800                	addi	s0,sp,16
    80003ea8:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003eaa:	4585                	li	a1,1
    80003eac:	dd5ff0ef          	jal	80003c80 <namex>
}
    80003eb0:	60a2                	ld	ra,8(sp)
    80003eb2:	6402                	ld	s0,0(sp)
    80003eb4:	0141                	addi	sp,sp,16
    80003eb6:	8082                	ret

0000000080003eb8 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003eb8:	1101                	addi	sp,sp,-32
    80003eba:	ec06                	sd	ra,24(sp)
    80003ebc:	e822                	sd	s0,16(sp)
    80003ebe:	e426                	sd	s1,8(sp)
    80003ec0:	e04a                	sd	s2,0(sp)
    80003ec2:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003ec4:	00021917          	auipc	s2,0x21
    80003ec8:	a7490913          	addi	s2,s2,-1420 # 80024938 <log>
    80003ecc:	01892583          	lw	a1,24(s2)
    80003ed0:	02492503          	lw	a0,36(s2)
    80003ed4:	880ff0ef          	jal	80002f54 <bread>
    80003ed8:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003eda:	02c92603          	lw	a2,44(s2)
    80003ede:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003ee0:	00c05f63          	blez	a2,80003efe <write_head+0x46>
    80003ee4:	00021717          	auipc	a4,0x21
    80003ee8:	a8470713          	addi	a4,a4,-1404 # 80024968 <log+0x30>
    80003eec:	87aa                	mv	a5,a0
    80003eee:	060a                	slli	a2,a2,0x2
    80003ef0:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003ef2:	4314                	lw	a3,0(a4)
    80003ef4:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003ef6:	0711                	addi	a4,a4,4
    80003ef8:	0791                	addi	a5,a5,4
    80003efa:	fec79ce3          	bne	a5,a2,80003ef2 <write_head+0x3a>
  }
  bwrite(buf);
    80003efe:	8526                	mv	a0,s1
    80003f00:	92aff0ef          	jal	8000302a <bwrite>
  brelse(buf);
    80003f04:	8526                	mv	a0,s1
    80003f06:	956ff0ef          	jal	8000305c <brelse>
}
    80003f0a:	60e2                	ld	ra,24(sp)
    80003f0c:	6442                	ld	s0,16(sp)
    80003f0e:	64a2                	ld	s1,8(sp)
    80003f10:	6902                	ld	s2,0(sp)
    80003f12:	6105                	addi	sp,sp,32
    80003f14:	8082                	ret

0000000080003f16 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f16:	00021797          	auipc	a5,0x21
    80003f1a:	a4e7a783          	lw	a5,-1458(a5) # 80024964 <log+0x2c>
    80003f1e:	0cf05163          	blez	a5,80003fe0 <install_trans+0xca>
{
    80003f22:	715d                	addi	sp,sp,-80
    80003f24:	e486                	sd	ra,72(sp)
    80003f26:	e0a2                	sd	s0,64(sp)
    80003f28:	fc26                	sd	s1,56(sp)
    80003f2a:	f84a                	sd	s2,48(sp)
    80003f2c:	f44e                	sd	s3,40(sp)
    80003f2e:	f052                	sd	s4,32(sp)
    80003f30:	ec56                	sd	s5,24(sp)
    80003f32:	e85a                	sd	s6,16(sp)
    80003f34:	e45e                	sd	s7,8(sp)
    80003f36:	e062                	sd	s8,0(sp)
    80003f38:	0880                	addi	s0,sp,80
    80003f3a:	8b2a                	mv	s6,a0
    80003f3c:	00021a97          	auipc	s5,0x21
    80003f40:	a2ca8a93          	addi	s5,s5,-1492 # 80024968 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f44:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003f46:	00004c17          	auipc	s8,0x4
    80003f4a:	5bac0c13          	addi	s8,s8,1466 # 80008500 <etext+0x500>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003f4e:	00021a17          	auipc	s4,0x21
    80003f52:	9eaa0a13          	addi	s4,s4,-1558 # 80024938 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003f56:	40000b93          	li	s7,1024
    80003f5a:	a025                	j	80003f82 <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003f5c:	000aa603          	lw	a2,0(s5)
    80003f60:	85ce                	mv	a1,s3
    80003f62:	8562                	mv	a0,s8
    80003f64:	dc8fc0ef          	jal	8000052c <printk>
    80003f68:	a839                	j	80003f86 <install_trans+0x70>
    brelse(lbuf);
    80003f6a:	854a                	mv	a0,s2
    80003f6c:	8f0ff0ef          	jal	8000305c <brelse>
    brelse(dbuf);
    80003f70:	8526                	mv	a0,s1
    80003f72:	8eaff0ef          	jal	8000305c <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f76:	2985                	addiw	s3,s3,1
    80003f78:	0a91                	addi	s5,s5,4
    80003f7a:	02ca2783          	lw	a5,44(s4)
    80003f7e:	04f9d563          	bge	s3,a5,80003fc8 <install_trans+0xb2>
    if (recovering) {
    80003f82:	fc0b1de3          	bnez	s6,80003f5c <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003f86:	018a2583          	lw	a1,24(s4)
    80003f8a:	013585bb          	addw	a1,a1,s3
    80003f8e:	2585                	addiw	a1,a1,1
    80003f90:	024a2503          	lw	a0,36(s4)
    80003f94:	fc1fe0ef          	jal	80002f54 <bread>
    80003f98:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80003f9a:	000aa583          	lw	a1,0(s5)
    80003f9e:	024a2503          	lw	a0,36(s4)
    80003fa2:	fb3fe0ef          	jal	80002f54 <bread>
    80003fa6:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003fa8:	865e                	mv	a2,s7
    80003faa:	05890593          	addi	a1,s2,88
    80003fae:	05850513          	addi	a0,a0,88
    80003fb2:	db9fc0ef          	jal	80000d6a <memmove>
    bwrite(dbuf);                           // write dst to disk
    80003fb6:	8526                	mv	a0,s1
    80003fb8:	872ff0ef          	jal	8000302a <bwrite>
    if (recovering == 0)
    80003fbc:	fa0b17e3          	bnez	s6,80003f6a <install_trans+0x54>
      bunpin(dbuf);
    80003fc0:	8526                	mv	a0,s1
    80003fc2:	952ff0ef          	jal	80003114 <bunpin>
    80003fc6:	b755                	j	80003f6a <install_trans+0x54>
}
    80003fc8:	60a6                	ld	ra,72(sp)
    80003fca:	6406                	ld	s0,64(sp)
    80003fcc:	74e2                	ld	s1,56(sp)
    80003fce:	7942                	ld	s2,48(sp)
    80003fd0:	79a2                	ld	s3,40(sp)
    80003fd2:	7a02                	ld	s4,32(sp)
    80003fd4:	6ae2                	ld	s5,24(sp)
    80003fd6:	6b42                	ld	s6,16(sp)
    80003fd8:	6ba2                	ld	s7,8(sp)
    80003fda:	6c02                	ld	s8,0(sp)
    80003fdc:	6161                	addi	sp,sp,80
    80003fde:	8082                	ret
    80003fe0:	8082                	ret

0000000080003fe2 <initlog>:
{
    80003fe2:	7179                	addi	sp,sp,-48
    80003fe4:	f406                	sd	ra,40(sp)
    80003fe6:	f022                	sd	s0,32(sp)
    80003fe8:	ec26                	sd	s1,24(sp)
    80003fea:	e84a                	sd	s2,16(sp)
    80003fec:	e44e                	sd	s3,8(sp)
    80003fee:	1800                	addi	s0,sp,48
    80003ff0:	84aa                	mv	s1,a0
    80003ff2:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003ff4:	00021917          	auipc	s2,0x21
    80003ff8:	94490913          	addi	s2,s2,-1724 # 80024938 <log>
    80003ffc:	00004597          	auipc	a1,0x4
    80004000:	52458593          	addi	a1,a1,1316 # 80008520 <etext+0x520>
    80004004:	854a                	mv	a0,s2
    80004006:	bc5fc0ef          	jal	80000bca <initlock>
  log.start = sb->logstart;
    8000400a:	0149a583          	lw	a1,20(s3)
    8000400e:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80004012:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80004016:	8526                	mv	a0,s1
    80004018:	f3dfe0ef          	jal	80002f54 <bread>
  log.lh.n = lh->n;
    8000401c:	4d30                	lw	a2,88(a0)
    8000401e:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    80004022:	00c05f63          	blez	a2,80004040 <initlog+0x5e>
    80004026:	87aa                	mv	a5,a0
    80004028:	00021717          	auipc	a4,0x21
    8000402c:	94070713          	addi	a4,a4,-1728 # 80024968 <log+0x30>
    80004030:	060a                	slli	a2,a2,0x2
    80004032:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004034:	4ff4                	lw	a3,92(a5)
    80004036:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80004038:	0791                	addi	a5,a5,4
    8000403a:	0711                	addi	a4,a4,4
    8000403c:	fec79ce3          	bne	a5,a2,80004034 <initlog+0x52>
  brelse(buf);
    80004040:	81cff0ef          	jal	8000305c <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80004044:	4505                	li	a0,1
    80004046:	ed1ff0ef          	jal	80003f16 <install_trans>
  log.lh.n = 0;
    8000404a:	00021797          	auipc	a5,0x21
    8000404e:	9007ad23          	sw	zero,-1766(a5) # 80024964 <log+0x2c>
  write_head(); // clear the log
    80004052:	e67ff0ef          	jal	80003eb8 <write_head>
}
    80004056:	70a2                	ld	ra,40(sp)
    80004058:	7402                	ld	s0,32(sp)
    8000405a:	64e2                	ld	s1,24(sp)
    8000405c:	6942                	ld	s2,16(sp)
    8000405e:	69a2                	ld	s3,8(sp)
    80004060:	6145                	addi	sp,sp,48
    80004062:	8082                	ret

0000000080004064 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80004064:	1101                	addi	sp,sp,-32
    80004066:	ec06                	sd	ra,24(sp)
    80004068:	e822                	sd	s0,16(sp)
    8000406a:	e426                	sd	s1,8(sp)
    8000406c:	e04a                	sd	s2,0(sp)
    8000406e:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004070:	00021517          	auipc	a0,0x21
    80004074:	8c850513          	addi	a0,a0,-1848 # 80024938 <log>
    80004078:	bd3fc0ef          	jal	80000c4a <acquire>
  while (1) {
    if (log.committing) {
    8000407c:	00021497          	auipc	s1,0x21
    80004080:	8bc48493          	addi	s1,s1,-1860 # 80024938 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80004084:	4979                	li	s2,30
    80004086:	a821                	j	8000409e <begin_op+0x3a>
      sleep_prepare(&log);
    80004088:	8526                	mv	a0,s1
    8000408a:	f53fd0ef          	jal	80001fdc <sleep_prepare>
      release(&log.lock);
    8000408e:	8526                	mv	a0,s1
    80004090:	c43fc0ef          	jal	80000cd2 <release>
      sleep();
    80004094:	f85fd0ef          	jal	80002018 <sleep>
      acquire(&log.lock);
    80004098:	8526                	mv	a0,s1
    8000409a:	bb1fc0ef          	jal	80000c4a <acquire>
    if (log.committing) {
    8000409e:	509c                	lw	a5,32(s1)
    800040a0:	f7e5                	bnez	a5,80004088 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    800040a2:	4cd8                	lw	a4,28(s1)
    800040a4:	2705                	addiw	a4,a4,1
    800040a6:	0027179b          	slliw	a5,a4,0x2
    800040aa:	9fb9                	addw	a5,a5,a4
    800040ac:	0017979b          	slliw	a5,a5,0x1
    800040b0:	54d4                	lw	a3,44(s1)
    800040b2:	9fb5                	addw	a5,a5,a3
    800040b4:	00f95e63          	bge	s2,a5,800040d0 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    800040b8:	8526                	mv	a0,s1
    800040ba:	f23fd0ef          	jal	80001fdc <sleep_prepare>
      release(&log.lock);
    800040be:	8526                	mv	a0,s1
    800040c0:	c13fc0ef          	jal	80000cd2 <release>
      sleep();
    800040c4:	f55fd0ef          	jal	80002018 <sleep>
      acquire(&log.lock);
    800040c8:	8526                	mv	a0,s1
    800040ca:	b81fc0ef          	jal	80000c4a <acquire>
    800040ce:	bfc1                	j	8000409e <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    800040d0:	00021797          	auipc	a5,0x21
    800040d4:	88e7a223          	sw	a4,-1916(a5) # 80024954 <log+0x1c>
      release(&log.lock);
    800040d8:	00021517          	auipc	a0,0x21
    800040dc:	86050513          	addi	a0,a0,-1952 # 80024938 <log>
    800040e0:	bf3fc0ef          	jal	80000cd2 <release>
      break;
    }
  }
}
    800040e4:	60e2                	ld	ra,24(sp)
    800040e6:	6442                	ld	s0,16(sp)
    800040e8:	64a2                	ld	s1,8(sp)
    800040ea:	6902                	ld	s2,0(sp)
    800040ec:	6105                	addi	sp,sp,32
    800040ee:	8082                	ret

00000000800040f0 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    800040f0:	7139                	addi	sp,sp,-64
    800040f2:	fc06                	sd	ra,56(sp)
    800040f4:	f822                	sd	s0,48(sp)
    800040f6:	f426                	sd	s1,40(sp)
    800040f8:	f04a                	sd	s2,32(sp)
    800040fa:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    800040fc:	00021497          	auipc	s1,0x21
    80004100:	83c48493          	addi	s1,s1,-1988 # 80024938 <log>
    80004104:	8526                	mv	a0,s1
    80004106:	b45fc0ef          	jal	80000c4a <acquire>
  log.outstanding -= 1;
    8000410a:	4cdc                	lw	a5,28(s1)
    8000410c:	37fd                	addiw	a5,a5,-1
    8000410e:	893e                	mv	s2,a5
    80004110:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    80004112:	509c                	lw	a5,32(s1)
    80004114:	e3b1                	bnez	a5,80004158 <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    80004116:	04091a63          	bnez	s2,8000416a <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    8000411a:	00021497          	auipc	s1,0x21
    8000411e:	81e48493          	addi	s1,s1,-2018 # 80024938 <log>
    80004122:	4785                	li	a5,1
    80004124:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004126:	8526                	mv	a0,s1
    80004128:	babfc0ef          	jal	80000cd2 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    8000412c:	54dc                	lw	a5,44(s1)
    8000412e:	06f04063          	bgtz	a5,8000418e <end_op+0x9e>
    acquire(&log.lock);
    80004132:	00021497          	auipc	s1,0x21
    80004136:	80648493          	addi	s1,s1,-2042 # 80024938 <log>
    8000413a:	8526                	mv	a0,s1
    8000413c:	b0ffc0ef          	jal	80000c4a <acquire>
    log.committing = 0;
    80004140:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    80004144:	549c                	lw	a5,40(s1)
    80004146:	2785                	addiw	a5,a5,1
    80004148:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    8000414a:	8526                	mv	a0,s1
    8000414c:	efdfd0ef          	jal	80002048 <wakeup>
    release(&log.lock);
    80004150:	8526                	mv	a0,s1
    80004152:	b81fc0ef          	jal	80000cd2 <release>
}
    80004156:	a035                	j	80004182 <end_op+0x92>
    80004158:	ec4e                	sd	s3,24(sp)
    8000415a:	e852                	sd	s4,16(sp)
    8000415c:	e456                	sd	s5,8(sp)
    panic("log.committing");
    8000415e:	00004517          	auipc	a0,0x4
    80004162:	3ca50513          	addi	a0,a0,970 # 80008528 <etext+0x528>
    80004166:	ef0fc0ef          	jal	80000856 <panic>
    wakeup(&log);
    8000416a:	00020517          	auipc	a0,0x20
    8000416e:	7ce50513          	addi	a0,a0,1998 # 80024938 <log>
    80004172:	ed7fd0ef          	jal	80002048 <wakeup>
  release(&log.lock);
    80004176:	00020517          	auipc	a0,0x20
    8000417a:	7c250513          	addi	a0,a0,1986 # 80024938 <log>
    8000417e:	b55fc0ef          	jal	80000cd2 <release>
}
    80004182:	70e2                	ld	ra,56(sp)
    80004184:	7442                	ld	s0,48(sp)
    80004186:	74a2                	ld	s1,40(sp)
    80004188:	7902                	ld	s2,32(sp)
    8000418a:	6121                	addi	sp,sp,64
    8000418c:	8082                	ret
    8000418e:	ec4e                	sd	s3,24(sp)
    80004190:	e852                	sd	s4,16(sp)
    80004192:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80004194:	00020a97          	auipc	s5,0x20
    80004198:	7d4a8a93          	addi	s5,s5,2004 # 80024968 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    8000419c:	00020a17          	auipc	s4,0x20
    800041a0:	79ca0a13          	addi	s4,s4,1948 # 80024938 <log>
    800041a4:	018a2583          	lw	a1,24(s4)
    800041a8:	012585bb          	addw	a1,a1,s2
    800041ac:	2585                	addiw	a1,a1,1
    800041ae:	024a2503          	lw	a0,36(s4)
    800041b2:	da3fe0ef          	jal	80002f54 <bread>
    800041b6:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800041b8:	000aa583          	lw	a1,0(s5)
    800041bc:	024a2503          	lw	a0,36(s4)
    800041c0:	d95fe0ef          	jal	80002f54 <bread>
    800041c4:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800041c6:	40000613          	li	a2,1024
    800041ca:	05850593          	addi	a1,a0,88
    800041ce:	05848513          	addi	a0,s1,88
    800041d2:	b99fc0ef          	jal	80000d6a <memmove>
    bwrite(to); // write the log
    800041d6:	8526                	mv	a0,s1
    800041d8:	e53fe0ef          	jal	8000302a <bwrite>
    brelse(from);
    800041dc:	854e                	mv	a0,s3
    800041de:	e7ffe0ef          	jal	8000305c <brelse>
    brelse(to);
    800041e2:	8526                	mv	a0,s1
    800041e4:	e79fe0ef          	jal	8000305c <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800041e8:	2905                	addiw	s2,s2,1
    800041ea:	0a91                	addi	s5,s5,4
    800041ec:	02ca2783          	lw	a5,44(s4)
    800041f0:	faf94ae3          	blt	s2,a5,800041a4 <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    800041f4:	cc5ff0ef          	jal	80003eb8 <write_head>
    install_trans(0); // Now install writes to home locations
    800041f8:	4501                	li	a0,0
    800041fa:	d1dff0ef          	jal	80003f16 <install_trans>
    log.lh.n = 0;
    800041fe:	00020797          	auipc	a5,0x20
    80004202:	7607a323          	sw	zero,1894(a5) # 80024964 <log+0x2c>
    write_head(); // Erase the transaction from the log
    80004206:	cb3ff0ef          	jal	80003eb8 <write_head>
    8000420a:	69e2                	ld	s3,24(sp)
    8000420c:	6a42                	ld	s4,16(sp)
    8000420e:	6aa2                	ld	s5,8(sp)
    80004210:	b70d                	j	80004132 <end_op+0x42>

0000000080004212 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004212:	1101                	addi	sp,sp,-32
    80004214:	ec06                	sd	ra,24(sp)
    80004216:	e822                	sd	s0,16(sp)
    80004218:	e426                	sd	s1,8(sp)
    8000421a:	1000                	addi	s0,sp,32
    8000421c:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    8000421e:	00020517          	auipc	a0,0x20
    80004222:	71a50513          	addi	a0,a0,1818 # 80024938 <log>
    80004226:	a25fc0ef          	jal	80000c4a <acquire>
  if (log.lh.n >= LOGBLOCKS)
    8000422a:	00020617          	auipc	a2,0x20
    8000422e:	73a62603          	lw	a2,1850(a2) # 80024964 <log+0x2c>
    80004232:	47f5                	li	a5,29
    80004234:	04c7cd63          	blt	a5,a2,8000428e <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004238:	00020797          	auipc	a5,0x20
    8000423c:	71c7a783          	lw	a5,1820(a5) # 80024954 <log+0x1c>
    80004240:	04f05d63          	blez	a5,8000429a <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004244:	4781                	li	a5,0
    80004246:	06c05063          	blez	a2,800042a6 <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    8000424a:	44cc                	lw	a1,12(s1)
    8000424c:	00020717          	auipc	a4,0x20
    80004250:	71c70713          	addi	a4,a4,1820 # 80024968 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80004254:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    80004256:	4314                	lw	a3,0(a4)
    80004258:	04b68763          	beq	a3,a1,800042a6 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    8000425c:	2785                	addiw	a5,a5,1
    8000425e:	0711                	addi	a4,a4,4
    80004260:	fef61be3          	bne	a2,a5,80004256 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004264:	060a                	slli	a2,a2,0x2
    80004266:	02060613          	addi	a2,a2,32
    8000426a:	00020797          	auipc	a5,0x20
    8000426e:	6ce78793          	addi	a5,a5,1742 # 80024938 <log>
    80004272:	97b2                	add	a5,a5,a2
    80004274:	44d8                	lw	a4,12(s1)
    80004276:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80004278:	8526                	mv	a0,s1
    8000427a:	e67fe0ef          	jal	800030e0 <bpin>
    log.lh.n++;
    8000427e:	00020717          	auipc	a4,0x20
    80004282:	6ba70713          	addi	a4,a4,1722 # 80024938 <log>
    80004286:	575c                	lw	a5,44(a4)
    80004288:	2785                	addiw	a5,a5,1
    8000428a:	d75c                	sw	a5,44(a4)
    8000428c:	a815                	j	800042c0 <log_write+0xae>
    panic("too big a transaction");
    8000428e:	00004517          	auipc	a0,0x4
    80004292:	2aa50513          	addi	a0,a0,682 # 80008538 <etext+0x538>
    80004296:	dc0fc0ef          	jal	80000856 <panic>
    panic("log_write outside of trans");
    8000429a:	00004517          	auipc	a0,0x4
    8000429e:	2b650513          	addi	a0,a0,694 # 80008550 <etext+0x550>
    800042a2:	db4fc0ef          	jal	80000856 <panic>
  log.lh.block[i] = b->blockno;
    800042a6:	00279693          	slli	a3,a5,0x2
    800042aa:	02068693          	addi	a3,a3,32
    800042ae:	00020717          	auipc	a4,0x20
    800042b2:	68a70713          	addi	a4,a4,1674 # 80024938 <log>
    800042b6:	9736                	add	a4,a4,a3
    800042b8:	44d4                	lw	a3,12(s1)
    800042ba:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    800042bc:	faf60ee3          	beq	a2,a5,80004278 <log_write+0x66>
  }
  release(&log.lock);
    800042c0:	00020517          	auipc	a0,0x20
    800042c4:	67850513          	addi	a0,a0,1656 # 80024938 <log>
    800042c8:	a0bfc0ef          	jal	80000cd2 <release>
}
    800042cc:	60e2                	ld	ra,24(sp)
    800042ce:	6442                	ld	s0,16(sp)
    800042d0:	64a2                	ld	s1,8(sp)
    800042d2:	6105                	addi	sp,sp,32
    800042d4:	8082                	ret

00000000800042d6 <sys_sync>:

uint64
sys_sync(void)
{
    800042d6:	1101                	addi	sp,sp,-32
    800042d8:	ec06                	sd	ra,24(sp)
    800042da:	e822                	sd	s0,16(sp)
    800042dc:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800042de:	00020517          	auipc	a0,0x20
    800042e2:	65a50513          	addi	a0,a0,1626 # 80024938 <log>
    800042e6:	965fc0ef          	jal	80000c4a <acquire>
  if (log.committing || log.outstanding > 0) {
    800042ea:	00020797          	auipc	a5,0x20
    800042ee:	66e7a783          	lw	a5,1646(a5) # 80024958 <log+0x20>
    800042f2:	e799                	bnez	a5,80004300 <sys_sync+0x2a>
    800042f4:	00020797          	auipc	a5,0x20
    800042f8:	6607a783          	lw	a5,1632(a5) # 80024954 <log+0x1c>
    800042fc:	02f05c63          	blez	a5,80004334 <sys_sync+0x5e>
    80004300:	e426                	sd	s1,8(sp)
    80004302:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80004304:	00020917          	auipc	s2,0x20
    80004308:	65c92903          	lw	s2,1628(s2) # 80024960 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    8000430c:	00020497          	auipc	s1,0x20
    80004310:	62c48493          	addi	s1,s1,1580 # 80024938 <log>
    80004314:	8526                	mv	a0,s1
    80004316:	cc7fd0ef          	jal	80001fdc <sleep_prepare>
      release(&log.lock);
    8000431a:	8526                	mv	a0,s1
    8000431c:	9b7fc0ef          	jal	80000cd2 <release>
      sleep();
    80004320:	cf9fd0ef          	jal	80002018 <sleep>
      acquire(&log.lock);
    80004324:	8526                	mv	a0,s1
    80004326:	925fc0ef          	jal	80000c4a <acquire>
    while (log.ncommit < n) {
    8000432a:	549c                	lw	a5,40(s1)
    8000432c:	fef954e3          	bge	s2,a5,80004314 <sys_sync+0x3e>
    80004330:	64a2                	ld	s1,8(sp)
    80004332:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    80004334:	00020517          	auipc	a0,0x20
    80004338:	60450513          	addi	a0,a0,1540 # 80024938 <log>
    8000433c:	997fc0ef          	jal	80000cd2 <release>
  return 0;
}
    80004340:	4501                	li	a0,0
    80004342:	60e2                	ld	ra,24(sp)
    80004344:	6442                	ld	s0,16(sp)
    80004346:	6105                	addi	sp,sp,32
    80004348:	8082                	ret

000000008000434a <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    8000434a:	1101                	addi	sp,sp,-32
    8000434c:	ec06                	sd	ra,24(sp)
    8000434e:	e822                	sd	s0,16(sp)
    80004350:	e426                	sd	s1,8(sp)
    80004352:	e04a                	sd	s2,0(sp)
    80004354:	1000                	addi	s0,sp,32
    80004356:	84aa                	mv	s1,a0
    80004358:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    8000435a:	00004597          	auipc	a1,0x4
    8000435e:	21658593          	addi	a1,a1,534 # 80008570 <etext+0x570>
    80004362:	0521                	addi	a0,a0,8
    80004364:	867fc0ef          	jal	80000bca <initlock>
  lk->name = name;
    80004368:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000436c:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004370:	0204a423          	sw	zero,40(s1)
}
    80004374:	60e2                	ld	ra,24(sp)
    80004376:	6442                	ld	s0,16(sp)
    80004378:	64a2                	ld	s1,8(sp)
    8000437a:	6902                	ld	s2,0(sp)
    8000437c:	6105                	addi	sp,sp,32
    8000437e:	8082                	ret

0000000080004380 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004380:	1101                	addi	sp,sp,-32
    80004382:	ec06                	sd	ra,24(sp)
    80004384:	e822                	sd	s0,16(sp)
    80004386:	e426                	sd	s1,8(sp)
    80004388:	e04a                	sd	s2,0(sp)
    8000438a:	1000                	addi	s0,sp,32
    8000438c:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000438e:	00850913          	addi	s2,a0,8
    80004392:	854a                	mv	a0,s2
    80004394:	8b7fc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    80004398:	409c                	lw	a5,0(s1)
    8000439a:	cf91                	beqz	a5,800043b6 <acquiresleep+0x36>
    sleep_prepare(lk);
    8000439c:	8526                	mv	a0,s1
    8000439e:	c3ffd0ef          	jal	80001fdc <sleep_prepare>
    release(&lk->lk);
    800043a2:	854a                	mv	a0,s2
    800043a4:	92ffc0ef          	jal	80000cd2 <release>
    sleep();
    800043a8:	c71fd0ef          	jal	80002018 <sleep>
    acquire(&lk->lk);
    800043ac:	854a                	mv	a0,s2
    800043ae:	89dfc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    800043b2:	409c                	lw	a5,0(s1)
    800043b4:	f7e5                	bnez	a5,8000439c <acquiresleep+0x1c>
  }
  lk->locked = 1;
    800043b6:	4785                	li	a5,1
    800043b8:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800043ba:	db8fd0ef          	jal	80001972 <myproc>
    800043be:	595c                	lw	a5,52(a0)
    800043c0:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800043c2:	854a                	mv	a0,s2
    800043c4:	90ffc0ef          	jal	80000cd2 <release>
}
    800043c8:	60e2                	ld	ra,24(sp)
    800043ca:	6442                	ld	s0,16(sp)
    800043cc:	64a2                	ld	s1,8(sp)
    800043ce:	6902                	ld	s2,0(sp)
    800043d0:	6105                	addi	sp,sp,32
    800043d2:	8082                	ret

00000000800043d4 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800043d4:	1101                	addi	sp,sp,-32
    800043d6:	ec06                	sd	ra,24(sp)
    800043d8:	e822                	sd	s0,16(sp)
    800043da:	e426                	sd	s1,8(sp)
    800043dc:	e04a                	sd	s2,0(sp)
    800043de:	1000                	addi	s0,sp,32
    800043e0:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800043e2:	00850913          	addi	s2,a0,8
    800043e6:	854a                	mv	a0,s2
    800043e8:	863fc0ef          	jal	80000c4a <acquire>
  lk->locked = 0;
    800043ec:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800043f0:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800043f4:	8526                	mv	a0,s1
    800043f6:	c53fd0ef          	jal	80002048 <wakeup>
  release(&lk->lk);
    800043fa:	854a                	mv	a0,s2
    800043fc:	8d7fc0ef          	jal	80000cd2 <release>
}
    80004400:	60e2                	ld	ra,24(sp)
    80004402:	6442                	ld	s0,16(sp)
    80004404:	64a2                	ld	s1,8(sp)
    80004406:	6902                	ld	s2,0(sp)
    80004408:	6105                	addi	sp,sp,32
    8000440a:	8082                	ret

000000008000440c <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000440c:	7179                	addi	sp,sp,-48
    8000440e:	f406                	sd	ra,40(sp)
    80004410:	f022                	sd	s0,32(sp)
    80004412:	ec26                	sd	s1,24(sp)
    80004414:	e84a                	sd	s2,16(sp)
    80004416:	1800                	addi	s0,sp,48
    80004418:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    8000441a:	00850913          	addi	s2,a0,8
    8000441e:	854a                	mv	a0,s2
    80004420:	82bfc0ef          	jal	80000c4a <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004424:	409c                	lw	a5,0(s1)
    80004426:	ef81                	bnez	a5,8000443e <holdingsleep+0x32>
    80004428:	4481                	li	s1,0
  release(&lk->lk);
    8000442a:	854a                	mv	a0,s2
    8000442c:	8a7fc0ef          	jal	80000cd2 <release>
  return r;
}
    80004430:	8526                	mv	a0,s1
    80004432:	70a2                	ld	ra,40(sp)
    80004434:	7402                	ld	s0,32(sp)
    80004436:	64e2                	ld	s1,24(sp)
    80004438:	6942                	ld	s2,16(sp)
    8000443a:	6145                	addi	sp,sp,48
    8000443c:	8082                	ret
    8000443e:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004440:	0284a983          	lw	s3,40(s1)
    80004444:	d2efd0ef          	jal	80001972 <myproc>
    80004448:	5944                	lw	s1,52(a0)
    8000444a:	413484b3          	sub	s1,s1,s3
    8000444e:	0014b493          	seqz	s1,s1
    80004452:	69a2                	ld	s3,8(sp)
    80004454:	bfd9                	j	8000442a <holdingsleep+0x1e>

0000000080004456 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004456:	1141                	addi	sp,sp,-16
    80004458:	e406                	sd	ra,8(sp)
    8000445a:	e022                	sd	s0,0(sp)
    8000445c:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000445e:	00004597          	auipc	a1,0x4
    80004462:	12258593          	addi	a1,a1,290 # 80008580 <etext+0x580>
    80004466:	00020517          	auipc	a0,0x20
    8000446a:	61a50513          	addi	a0,a0,1562 # 80024a80 <ftable>
    8000446e:	f5cfc0ef          	jal	80000bca <initlock>
}
    80004472:	60a2                	ld	ra,8(sp)
    80004474:	6402                	ld	s0,0(sp)
    80004476:	0141                	addi	sp,sp,16
    80004478:	8082                	ret

000000008000447a <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    8000447a:	1101                	addi	sp,sp,-32
    8000447c:	ec06                	sd	ra,24(sp)
    8000447e:	e822                	sd	s0,16(sp)
    80004480:	e426                	sd	s1,8(sp)
    80004482:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004484:	00020517          	auipc	a0,0x20
    80004488:	5fc50513          	addi	a0,a0,1532 # 80024a80 <ftable>
    8000448c:	fbefc0ef          	jal	80000c4a <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004490:	00020497          	auipc	s1,0x20
    80004494:	60848493          	addi	s1,s1,1544 # 80024a98 <ftable+0x18>
    80004498:	00021717          	auipc	a4,0x21
    8000449c:	5a070713          	addi	a4,a4,1440 # 80025a38 <disk>
    if (f->ref == 0) {
    800044a0:	40dc                	lw	a5,4(s1)
    800044a2:	cf89                	beqz	a5,800044bc <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800044a4:	02848493          	addi	s1,s1,40
    800044a8:	fee49ce3          	bne	s1,a4,800044a0 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800044ac:	00020517          	auipc	a0,0x20
    800044b0:	5d450513          	addi	a0,a0,1492 # 80024a80 <ftable>
    800044b4:	81ffc0ef          	jal	80000cd2 <release>
  return 0;
    800044b8:	4481                	li	s1,0
    800044ba:	a809                	j	800044cc <filealloc+0x52>
      f->ref = 1;
    800044bc:	4785                	li	a5,1
    800044be:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800044c0:	00020517          	auipc	a0,0x20
    800044c4:	5c050513          	addi	a0,a0,1472 # 80024a80 <ftable>
    800044c8:	80bfc0ef          	jal	80000cd2 <release>
}
    800044cc:	8526                	mv	a0,s1
    800044ce:	60e2                	ld	ra,24(sp)
    800044d0:	6442                	ld	s0,16(sp)
    800044d2:	64a2                	ld	s1,8(sp)
    800044d4:	6105                	addi	sp,sp,32
    800044d6:	8082                	ret

00000000800044d8 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    800044d8:	1101                	addi	sp,sp,-32
    800044da:	ec06                	sd	ra,24(sp)
    800044dc:	e822                	sd	s0,16(sp)
    800044de:	e426                	sd	s1,8(sp)
    800044e0:	1000                	addi	s0,sp,32
    800044e2:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800044e4:	00020517          	auipc	a0,0x20
    800044e8:	59c50513          	addi	a0,a0,1436 # 80024a80 <ftable>
    800044ec:	f5efc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    800044f0:	40dc                	lw	a5,4(s1)
    800044f2:	02f05063          	blez	a5,80004512 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800044f6:	2785                	addiw	a5,a5,1
    800044f8:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800044fa:	00020517          	auipc	a0,0x20
    800044fe:	58650513          	addi	a0,a0,1414 # 80024a80 <ftable>
    80004502:	fd0fc0ef          	jal	80000cd2 <release>
  return f;
}
    80004506:	8526                	mv	a0,s1
    80004508:	60e2                	ld	ra,24(sp)
    8000450a:	6442                	ld	s0,16(sp)
    8000450c:	64a2                	ld	s1,8(sp)
    8000450e:	6105                	addi	sp,sp,32
    80004510:	8082                	ret
    panic("filedup");
    80004512:	00004517          	auipc	a0,0x4
    80004516:	07650513          	addi	a0,a0,118 # 80008588 <etext+0x588>
    8000451a:	b3cfc0ef          	jal	80000856 <panic>

000000008000451e <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    8000451e:	7139                	addi	sp,sp,-64
    80004520:	fc06                	sd	ra,56(sp)
    80004522:	f822                	sd	s0,48(sp)
    80004524:	f426                	sd	s1,40(sp)
    80004526:	0080                	addi	s0,sp,64
    80004528:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    8000452a:	00020517          	auipc	a0,0x20
    8000452e:	55650513          	addi	a0,a0,1366 # 80024a80 <ftable>
    80004532:	f18fc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    80004536:	40dc                	lw	a5,4(s1)
    80004538:	04f05a63          	blez	a5,8000458c <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    8000453c:	37fd                	addiw	a5,a5,-1
    8000453e:	c0dc                	sw	a5,4(s1)
    80004540:	06f04063          	bgtz	a5,800045a0 <fileclose+0x82>
    80004544:	f04a                	sd	s2,32(sp)
    80004546:	ec4e                	sd	s3,24(sp)
    80004548:	e852                	sd	s4,16(sp)
    8000454a:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000454c:	0004a903          	lw	s2,0(s1)
    80004550:	0094c783          	lbu	a5,9(s1)
    80004554:	89be                	mv	s3,a5
    80004556:	689c                	ld	a5,16(s1)
    80004558:	8a3e                	mv	s4,a5
    8000455a:	6c9c                	ld	a5,24(s1)
    8000455c:	8abe                	mv	s5,a5
  f->ref = 0;
    8000455e:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004562:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004566:	00020517          	auipc	a0,0x20
    8000456a:	51a50513          	addi	a0,a0,1306 # 80024a80 <ftable>
    8000456e:	f64fc0ef          	jal	80000cd2 <release>

  if (ff.type == FD_PIPE) {
    80004572:	4785                	li	a5,1
    80004574:	04f90163          	beq	s2,a5,800045b6 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    80004578:	ffe9079b          	addiw	a5,s2,-2
    8000457c:	4705                	li	a4,1
    8000457e:	04f77563          	bgeu	a4,a5,800045c8 <fileclose+0xaa>
    80004582:	7902                	ld	s2,32(sp)
    80004584:	69e2                	ld	s3,24(sp)
    80004586:	6a42                	ld	s4,16(sp)
    80004588:	6aa2                	ld	s5,8(sp)
    8000458a:	a00d                	j	800045ac <fileclose+0x8e>
    8000458c:	f04a                	sd	s2,32(sp)
    8000458e:	ec4e                	sd	s3,24(sp)
    80004590:	e852                	sd	s4,16(sp)
    80004592:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004594:	00004517          	auipc	a0,0x4
    80004598:	ffc50513          	addi	a0,a0,-4 # 80008590 <etext+0x590>
    8000459c:	abafc0ef          	jal	80000856 <panic>
    release(&ftable.lock);
    800045a0:	00020517          	auipc	a0,0x20
    800045a4:	4e050513          	addi	a0,a0,1248 # 80024a80 <ftable>
    800045a8:	f2afc0ef          	jal	80000cd2 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800045ac:	70e2                	ld	ra,56(sp)
    800045ae:	7442                	ld	s0,48(sp)
    800045b0:	74a2                	ld	s1,40(sp)
    800045b2:	6121                	addi	sp,sp,64
    800045b4:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800045b6:	85ce                	mv	a1,s3
    800045b8:	8552                	mv	a0,s4
    800045ba:	45c000ef          	jal	80004a16 <pipeclose>
    800045be:	7902                	ld	s2,32(sp)
    800045c0:	69e2                	ld	s3,24(sp)
    800045c2:	6a42                	ld	s4,16(sp)
    800045c4:	6aa2                	ld	s5,8(sp)
    800045c6:	b7dd                	j	800045ac <fileclose+0x8e>
    begin_op();
    800045c8:	a9dff0ef          	jal	80004064 <begin_op>
    iput(ff.ip);
    800045cc:	8556                	mv	a0,s5
    800045ce:	9a0ff0ef          	jal	8000376e <iput>
    end_op();
    800045d2:	b1fff0ef          	jal	800040f0 <end_op>
    800045d6:	7902                	ld	s2,32(sp)
    800045d8:	69e2                	ld	s3,24(sp)
    800045da:	6a42                	ld	s4,16(sp)
    800045dc:	6aa2                	ld	s5,8(sp)
    800045de:	b7f9                	j	800045ac <fileclose+0x8e>

00000000800045e0 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800045e0:	715d                	addi	sp,sp,-80
    800045e2:	e486                	sd	ra,72(sp)
    800045e4:	e0a2                	sd	s0,64(sp)
    800045e6:	fc26                	sd	s1,56(sp)
    800045e8:	f052                	sd	s4,32(sp)
    800045ea:	0880                	addi	s0,sp,80
    800045ec:	84aa                	mv	s1,a0
    800045ee:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    800045f0:	b82fd0ef          	jal	80001972 <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    800045f4:	409c                	lw	a5,0(s1)
    800045f6:	37f9                	addiw	a5,a5,-2
    800045f8:	4705                	li	a4,1
    800045fa:	04f76963          	bltu	a4,a5,8000464c <filestat+0x6c>
    800045fe:	f84a                	sd	s2,48(sp)
    80004600:	f44e                	sd	s3,40(sp)
    80004602:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    80004604:	fb840993          	addi	s3,s0,-72
    80004608:	4661                	li	a2,24
    8000460a:	4581                	li	a1,0
    8000460c:	854e                	mv	a0,s3
    8000460e:	efcfc0ef          	jal	80000d0a <memset>
    ilock(f->ip);
    80004612:	6c88                	ld	a0,24(s1)
    80004614:	fd9fe0ef          	jal	800035ec <ilock>
    stati(f->ip, &st);
    80004618:	85ce                	mv	a1,s3
    8000461a:	6c88                	ld	a0,24(s1)
    8000461c:	b7cff0ef          	jal	80003998 <stati>
    iunlock(f->ip);
    80004620:	6c88                	ld	a0,24(s1)
    80004622:	878ff0ef          	jal	8000369a <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004626:	4761                	li	a4,24
    80004628:	86ce                	mv	a3,s3
    8000462a:	8652                	mv	a2,s4
    8000462c:	04893583          	ld	a1,72(s2)
    80004630:	05093503          	ld	a0,80(s2)
    80004634:	f79fc0ef          	jal	800015ac <copyout>
    80004638:	41f5551b          	sraiw	a0,a0,0x1f
    8000463c:	7942                	ld	s2,48(sp)
    8000463e:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004640:	60a6                	ld	ra,72(sp)
    80004642:	6406                	ld	s0,64(sp)
    80004644:	74e2                	ld	s1,56(sp)
    80004646:	7a02                	ld	s4,32(sp)
    80004648:	6161                	addi	sp,sp,80
    8000464a:	8082                	ret
  return -1;
    8000464c:	557d                	li	a0,-1
    8000464e:	bfcd                	j	80004640 <filestat+0x60>

0000000080004650 <fileinfo>:

/* MODULE 3: File Descriptor Info */
int
fileinfo(struct file *f, uint64 addr)
{
    80004650:	7139                	addi	sp,sp,-64
    80004652:	fc06                	sd	ra,56(sp)
    80004654:	f822                	sd	s0,48(sp)
    80004656:	f426                	sd	s1,40(sp)
    80004658:	f04a                	sd	s2,32(sp)
    8000465a:	0080                	addi	s0,sp,64
    8000465c:	84aa                	mv	s1,a0
    8000465e:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80004660:	b12fd0ef          	jal	80001972 <myproc>
  struct fd_info kinfo;

  if (f == 0 || p == 0)
    80004664:	cce9                	beqz	s1,8000473e <fileinfo+0xee>
    80004666:	cd61                	beqz	a0,8000473e <fileinfo+0xee>
    return -1;

  memset(&kinfo, 0, sizeof(kinfo));
    80004668:	02000613          	li	a2,32
    8000466c:	4581                	li	a1,0
    8000466e:	fc040513          	addi	a0,s0,-64
    80004672:	e98fc0ef          	jal	80000d0a <memset>

  acquire(&ftable.lock);
    80004676:	00020517          	auipc	a0,0x20
    8000467a:	40a50513          	addi	a0,a0,1034 # 80024a80 <ftable>
    8000467e:	dccfc0ef          	jal	80000c4a <acquire>
  kinfo.ref = f->ref;
    80004682:	40dc                	lw	a5,4(s1)
    80004684:	fcf42223          	sw	a5,-60(s0)
  kinfo.readable = f->readable ? 1 : 0;
    80004688:	0084c783          	lbu	a5,8(s1)
    8000468c:	00f037b3          	snez	a5,a5
    80004690:	fcf42423          	sw	a5,-56(s0)
  kinfo.writable = f->writable ? 1 : 0;
    80004694:	0094c783          	lbu	a5,9(s1)
    80004698:	00f037b3          	snez	a5,a5
    8000469c:	fcf42623          	sw	a5,-52(s0)

  if (f->type == FD_PIPE) {
    800046a0:	409c                	lw	a5,0(s1)
    800046a2:	4705                	li	a4,1
    800046a4:	00e78b63          	beq	a5,a4,800046ba <fileinfo+0x6a>
    kinfo.offset = 0;
    kinfo.size = 0;
    kinfo.inum = 0;
    kinfo.major = 0;
    kinfo.minor = 0;
  } else if (f->type == FD_INODE) {
    800046a8:	4709                	li	a4,2
    800046aa:	04e78a63          	beq	a5,a4,800046fe <fileinfo+0xae>
    kinfo.offset = f->off;
    if (f->ip) {
      kinfo.size = f->ip->size;
      kinfo.inum = f->ip->inum;
    }
  } else if (f->type == FD_DEVICE) {
    800046ae:	470d                	li	a4,3
    800046b0:	06e78563          	beq	a5,a4,8000471a <fileinfo+0xca>
    if (f->ip) {
      kinfo.inum = f->ip->inum;
      kinfo.minor = f->ip->minor;
    }
  } else {
    kinfo.type = FD_TYPE_NONE;
    800046b4:	fc042023          	sw	zero,-64(s0)
    800046b8:	a829                	j	800046d2 <fileinfo+0x82>
    kinfo.type = FD_TYPE_PIPE;
    800046ba:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    800046be:	fc042823          	sw	zero,-48(s0)
    kinfo.size = 0;
    800046c2:	fc042a23          	sw	zero,-44(s0)
    kinfo.inum = 0;
    800046c6:	fc042c23          	sw	zero,-40(s0)
    kinfo.major = 0;
    800046ca:	fc041e23          	sh	zero,-36(s0)
    kinfo.minor = 0;
    800046ce:	fc041f23          	sh	zero,-34(s0)
  }
  release(&ftable.lock);
    800046d2:	00020517          	auipc	a0,0x20
    800046d6:	3ae50513          	addi	a0,a0,942 # 80024a80 <ftable>
    800046da:	df8fc0ef          	jal	80000cd2 <release>

  if (either_copyout(1, addr, &kinfo, sizeof(kinfo)) < 0)
    800046de:	02000693          	li	a3,32
    800046e2:	fc040613          	addi	a2,s0,-64
    800046e6:	85ca                	mv	a1,s2
    800046e8:	4505                	li	a0,1
    800046ea:	ca1fd0ef          	jal	8000238a <either_copyout>
    800046ee:	41f5551b          	sraiw	a0,a0,0x1f
    return -1;

  return 0;
}
    800046f2:	70e2                	ld	ra,56(sp)
    800046f4:	7442                	ld	s0,48(sp)
    800046f6:	74a2                	ld	s1,40(sp)
    800046f8:	7902                	ld	s2,32(sp)
    800046fa:	6121                	addi	sp,sp,64
    800046fc:	8082                	ret
    kinfo.type = FD_TYPE_INODE;
    800046fe:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = f->off;
    80004702:	509c                	lw	a5,32(s1)
    80004704:	fcf42823          	sw	a5,-48(s0)
    if (f->ip) {
    80004708:	6c9c                	ld	a5,24(s1)
    8000470a:	d7e1                	beqz	a5,800046d2 <fileinfo+0x82>
      kinfo.size = f->ip->size;
    8000470c:	47f8                	lw	a4,76(a5)
    8000470e:	fce42a23          	sw	a4,-44(s0)
      kinfo.inum = f->ip->inum;
    80004712:	43dc                	lw	a5,4(a5)
    80004714:	fcf42c23          	sw	a5,-40(s0)
    80004718:	bf6d                	j	800046d2 <fileinfo+0x82>
    kinfo.type = FD_TYPE_DEVICE;
    8000471a:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    8000471e:	fc042823          	sw	zero,-48(s0)
    kinfo.major = f->major;
    80004722:	0244d783          	lhu	a5,36(s1)
    80004726:	fcf41e23          	sh	a5,-36(s0)
    if (f->ip) {
    8000472a:	6c9c                	ld	a5,24(s1)
    8000472c:	d3dd                	beqz	a5,800046d2 <fileinfo+0x82>
      kinfo.inum = f->ip->inum;
    8000472e:	43d8                	lw	a4,4(a5)
    80004730:	fce42c23          	sw	a4,-40(s0)
      kinfo.minor = f->ip->minor;
    80004734:	0487d783          	lhu	a5,72(a5)
    80004738:	fcf41f23          	sh	a5,-34(s0)
    8000473c:	bf59                	j	800046d2 <fileinfo+0x82>
    return -1;
    8000473e:	557d                	li	a0,-1
    80004740:	bf4d                	j	800046f2 <fileinfo+0xa2>

0000000080004742 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004742:	7179                	addi	sp,sp,-48
    80004744:	f406                	sd	ra,40(sp)
    80004746:	f022                	sd	s0,32(sp)
    80004748:	e84a                	sd	s2,16(sp)
    8000474a:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    8000474c:	00854783          	lbu	a5,8(a0)
    80004750:	c3dd                	beqz	a5,800047f6 <fileread+0xb4>
    80004752:	ec26                	sd	s1,24(sp)
    80004754:	e44e                	sd	s3,8(sp)
    80004756:	84aa                	mv	s1,a0
    80004758:	892e                	mv	s2,a1
    8000475a:	89b2                	mv	s3,a2
    8000475c:	01f6579b          	srliw	a5,a2,0x1f
    80004760:	ebc9                	bnez	a5,800047f2 <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    80004762:	411c                	lw	a5,0(a0)
    80004764:	4705                	li	a4,1
    80004766:	04e78363          	beq	a5,a4,800047ac <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    8000476a:	470d                	li	a4,3
    8000476c:	04e78763          	beq	a5,a4,800047ba <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004770:	4709                	li	a4,2
    80004772:	06e79a63          	bne	a5,a4,800047e6 <fileread+0xa4>
    ilock(f->ip);
    80004776:	6d08                	ld	a0,24(a0)
    80004778:	e75fe0ef          	jal	800035ec <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    8000477c:	874e                	mv	a4,s3
    8000477e:	5094                	lw	a3,32(s1)
    80004780:	864a                	mv	a2,s2
    80004782:	4585                	li	a1,1
    80004784:	6c88                	ld	a0,24(s1)
    80004786:	a40ff0ef          	jal	800039c6 <readi>
    8000478a:	892a                	mv	s2,a0
    8000478c:	00a05563          	blez	a0,80004796 <fileread+0x54>
      f->off += r;
    80004790:	509c                	lw	a5,32(s1)
    80004792:	9fa9                	addw	a5,a5,a0
    80004794:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004796:	6c88                	ld	a0,24(s1)
    80004798:	f03fe0ef          	jal	8000369a <iunlock>
    8000479c:	64e2                	ld	s1,24(sp)
    8000479e:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    800047a0:	854a                	mv	a0,s2
    800047a2:	70a2                	ld	ra,40(sp)
    800047a4:	7402                	ld	s0,32(sp)
    800047a6:	6942                	ld	s2,16(sp)
    800047a8:	6145                	addi	sp,sp,48
    800047aa:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800047ac:	6908                	ld	a0,16(a0)
    800047ae:	3e2000ef          	jal	80004b90 <piperead>
    800047b2:	892a                	mv	s2,a0
    800047b4:	64e2                	ld	s1,24(sp)
    800047b6:	69a2                	ld	s3,8(sp)
    800047b8:	b7e5                	j	800047a0 <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800047ba:	02451783          	lh	a5,36(a0)
    800047be:	03079693          	slli	a3,a5,0x30
    800047c2:	92c1                	srli	a3,a3,0x30
    800047c4:	4725                	li	a4,9
    800047c6:	02d76b63          	bltu	a4,a3,800047fc <fileread+0xba>
    800047ca:	0792                	slli	a5,a5,0x4
    800047cc:	00020717          	auipc	a4,0x20
    800047d0:	21470713          	addi	a4,a4,532 # 800249e0 <devsw>
    800047d4:	97ba                	add	a5,a5,a4
    800047d6:	639c                	ld	a5,0(a5)
    800047d8:	c79d                	beqz	a5,80004806 <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    800047da:	4505                	li	a0,1
    800047dc:	9782                	jalr	a5
    800047de:	892a                	mv	s2,a0
    800047e0:	64e2                	ld	s1,24(sp)
    800047e2:	69a2                	ld	s3,8(sp)
    800047e4:	bf75                	j	800047a0 <fileread+0x5e>
    panic("fileread");
    800047e6:	00004517          	auipc	a0,0x4
    800047ea:	dba50513          	addi	a0,a0,-582 # 800085a0 <etext+0x5a0>
    800047ee:	868fc0ef          	jal	80000856 <panic>
    800047f2:	64e2                	ld	s1,24(sp)
    800047f4:	69a2                	ld	s3,8(sp)
    return -1;
    800047f6:	57fd                	li	a5,-1
    800047f8:	893e                	mv	s2,a5
    800047fa:	b75d                	j	800047a0 <fileread+0x5e>
      return -1;
    800047fc:	57fd                	li	a5,-1
    800047fe:	893e                	mv	s2,a5
    80004800:	64e2                	ld	s1,24(sp)
    80004802:	69a2                	ld	s3,8(sp)
    80004804:	bf71                	j	800047a0 <fileread+0x5e>
    80004806:	57fd                	li	a5,-1
    80004808:	893e                	mv	s2,a5
    8000480a:	64e2                	ld	s1,24(sp)
    8000480c:	69a2                	ld	s3,8(sp)
    8000480e:	bf49                	j	800047a0 <fileread+0x5e>

0000000080004810 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    80004810:	00954783          	lbu	a5,9(a0)
    80004814:	12078b63          	beqz	a5,8000494a <filewrite+0x13a>
{
    80004818:	711d                	addi	sp,sp,-96
    8000481a:	ec86                	sd	ra,88(sp)
    8000481c:	e8a2                	sd	s0,80(sp)
    8000481e:	e0ca                	sd	s2,64(sp)
    80004820:	f456                	sd	s5,40(sp)
    80004822:	f05a                	sd	s6,32(sp)
    80004824:	1080                	addi	s0,sp,96
    80004826:	892a                	mv	s2,a0
    80004828:	8b2e                	mv	s6,a1
    8000482a:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    8000482c:	01f6579b          	srliw	a5,a2,0x1f
    80004830:	0e079d63          	bnez	a5,8000492a <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    80004834:	411c                	lw	a5,0(a0)
    80004836:	4705                	li	a4,1
    80004838:	02e78a63          	beq	a5,a4,8000486c <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    8000483c:	470d                	li	a4,3
    8000483e:	02e78b63          	beq	a5,a4,80004874 <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004842:	4709                	li	a4,2
    80004844:	0ce79763          	bne	a5,a4,80004912 <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    80004848:	0ec05763          	blez	a2,80004936 <filewrite+0x126>
    8000484c:	e4a6                	sd	s1,72(sp)
    8000484e:	fc4e                	sd	s3,56(sp)
    80004850:	f852                	sd	s4,48(sp)
    80004852:	ec5e                	sd	s7,24(sp)
    80004854:	e862                	sd	s8,16(sp)
    80004856:	e466                	sd	s9,8(sp)
    int i = 0;
    80004858:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    8000485a:	6b85                	lui	s7,0x1
    8000485c:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004860:	6785                	lui	a5,0x1
    80004862:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004866:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004868:	4c05                	li	s8,1
    8000486a:	a8ad                	j	800048e4 <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    8000486c:	6908                	ld	a0,16(a0)
    8000486e:	206000ef          	jal	80004a74 <pipewrite>
    80004872:	a849                	j	80004904 <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004874:	02451783          	lh	a5,36(a0)
    80004878:	03079693          	slli	a3,a5,0x30
    8000487c:	92c1                	srli	a3,a3,0x30
    8000487e:	4725                	li	a4,9
    80004880:	0ad76763          	bltu	a4,a3,8000492e <filewrite+0x11e>
    80004884:	0792                	slli	a5,a5,0x4
    80004886:	00020717          	auipc	a4,0x20
    8000488a:	15a70713          	addi	a4,a4,346 # 800249e0 <devsw>
    8000488e:	97ba                	add	a5,a5,a4
    80004890:	679c                	ld	a5,8(a5)
    80004892:	c3c5                	beqz	a5,80004932 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004894:	4505                	li	a0,1
    80004896:	9782                	jalr	a5
    80004898:	a0b5                	j	80004904 <filewrite+0xf4>
      if (n1 > max)
    8000489a:	2981                	sext.w	s3,s3
      begin_op();
    8000489c:	fc8ff0ef          	jal	80004064 <begin_op>
      ilock(f->ip);
    800048a0:	01893503          	ld	a0,24(s2)
    800048a4:	d49fe0ef          	jal	800035ec <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800048a8:	874e                	mv	a4,s3
    800048aa:	02092683          	lw	a3,32(s2)
    800048ae:	016a0633          	add	a2,s4,s6
    800048b2:	85e2                	mv	a1,s8
    800048b4:	01893503          	ld	a0,24(s2)
    800048b8:	a00ff0ef          	jal	80003ab8 <writei>
    800048bc:	84aa                	mv	s1,a0
    800048be:	00a05763          	blez	a0,800048cc <filewrite+0xbc>
        f->off += r;
    800048c2:	02092783          	lw	a5,32(s2)
    800048c6:	9fa9                	addw	a5,a5,a0
    800048c8:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800048cc:	01893503          	ld	a0,24(s2)
    800048d0:	dcbfe0ef          	jal	8000369a <iunlock>
      end_op();
    800048d4:	81dff0ef          	jal	800040f0 <end_op>

      if (r != n1) {
    800048d8:	00999d63          	bne	s3,s1,800048f2 <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    800048dc:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    800048e0:	015a5963          	bge	s4,s5,800048f2 <filewrite+0xe2>
      int n1 = n - i;
    800048e4:	414a87bb          	subw	a5,s5,s4
    800048e8:	89be                	mv	s3,a5
      if (n1 > max)
    800048ea:	fafbd8e3          	bge	s7,a5,8000489a <filewrite+0x8a>
    800048ee:	89e6                	mv	s3,s9
    800048f0:	b76d                	j	8000489a <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    800048f2:	054a9463          	bne	s5,s4,8000493a <filewrite+0x12a>
    800048f6:	8556                	mv	a0,s5
    800048f8:	64a6                	ld	s1,72(sp)
    800048fa:	79e2                	ld	s3,56(sp)
    800048fc:	7a42                	ld	s4,48(sp)
    800048fe:	6be2                	ld	s7,24(sp)
    80004900:	6c42                	ld	s8,16(sp)
    80004902:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004904:	60e6                	ld	ra,88(sp)
    80004906:	6446                	ld	s0,80(sp)
    80004908:	6906                	ld	s2,64(sp)
    8000490a:	7aa2                	ld	s5,40(sp)
    8000490c:	7b02                	ld	s6,32(sp)
    8000490e:	6125                	addi	sp,sp,96
    80004910:	8082                	ret
    80004912:	e4a6                	sd	s1,72(sp)
    80004914:	fc4e                	sd	s3,56(sp)
    80004916:	f852                	sd	s4,48(sp)
    80004918:	ec5e                	sd	s7,24(sp)
    8000491a:	e862                	sd	s8,16(sp)
    8000491c:	e466                	sd	s9,8(sp)
    panic("filewrite");
    8000491e:	00004517          	auipc	a0,0x4
    80004922:	c9250513          	addi	a0,a0,-878 # 800085b0 <etext+0x5b0>
    80004926:	f31fb0ef          	jal	80000856 <panic>
    return -1;
    8000492a:	557d                	li	a0,-1
    8000492c:	bfe1                	j	80004904 <filewrite+0xf4>
      return -1;
    8000492e:	557d                	li	a0,-1
    80004930:	bfd1                	j	80004904 <filewrite+0xf4>
    80004932:	557d                	li	a0,-1
    80004934:	bfc1                	j	80004904 <filewrite+0xf4>
    ret = (i == n ? n : -1);
    80004936:	8532                	mv	a0,a2
    80004938:	b7f1                	j	80004904 <filewrite+0xf4>
    8000493a:	557d                	li	a0,-1
    8000493c:	64a6                	ld	s1,72(sp)
    8000493e:	79e2                	ld	s3,56(sp)
    80004940:	7a42                	ld	s4,48(sp)
    80004942:	6be2                	ld	s7,24(sp)
    80004944:	6c42                	ld	s8,16(sp)
    80004946:	6ca2                	ld	s9,8(sp)
    80004948:	bf75                	j	80004904 <filewrite+0xf4>
    return -1;
    8000494a:	557d                	li	a0,-1
}
    8000494c:	8082                	ret

000000008000494e <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    8000494e:	7179                	addi	sp,sp,-48
    80004950:	f406                	sd	ra,40(sp)
    80004952:	f022                	sd	s0,32(sp)
    80004954:	ec26                	sd	s1,24(sp)
    80004956:	e052                	sd	s4,0(sp)
    80004958:	1800                	addi	s0,sp,48
    8000495a:	84aa                	mv	s1,a0
    8000495c:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    8000495e:	0005b023          	sd	zero,0(a1)
    80004962:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004966:	b15ff0ef          	jal	8000447a <filealloc>
    8000496a:	e088                	sd	a0,0(s1)
    8000496c:	c549                	beqz	a0,800049f6 <pipealloc+0xa8>
    8000496e:	b0dff0ef          	jal	8000447a <filealloc>
    80004972:	00aa3023          	sd	a0,0(s4)
    80004976:	cd25                	beqz	a0,800049ee <pipealloc+0xa0>
    80004978:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    8000497a:	9f6fc0ef          	jal	80000b70 <kalloc>
    8000497e:	892a                	mv	s2,a0
    80004980:	c12d                	beqz	a0,800049e2 <pipealloc+0x94>
    80004982:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004984:	4985                	li	s3,1
    80004986:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    8000498a:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000498e:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004992:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004996:	00004597          	auipc	a1,0x4
    8000499a:	c2a58593          	addi	a1,a1,-982 # 800085c0 <etext+0x5c0>
    8000499e:	a2cfc0ef          	jal	80000bca <initlock>
  (*f0)->type = FD_PIPE;
    800049a2:	609c                	ld	a5,0(s1)
    800049a4:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    800049a8:	609c                	ld	a5,0(s1)
    800049aa:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800049ae:	609c                	ld	a5,0(s1)
    800049b0:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800049b4:	609c                	ld	a5,0(s1)
    800049b6:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    800049ba:	000a3783          	ld	a5,0(s4)
    800049be:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    800049c2:	000a3783          	ld	a5,0(s4)
    800049c6:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    800049ca:	000a3783          	ld	a5,0(s4)
    800049ce:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800049d2:	000a3783          	ld	a5,0(s4)
    800049d6:	0127b823          	sd	s2,16(a5)
  return 0;
    800049da:	4501                	li	a0,0
    800049dc:	6942                	ld	s2,16(sp)
    800049de:	69a2                	ld	s3,8(sp)
    800049e0:	a01d                	j	80004a06 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    800049e2:	6088                	ld	a0,0(s1)
    800049e4:	c119                	beqz	a0,800049ea <pipealloc+0x9c>
    800049e6:	6942                	ld	s2,16(sp)
    800049e8:	a029                	j	800049f2 <pipealloc+0xa4>
    800049ea:	6942                	ld	s2,16(sp)
    800049ec:	a029                	j	800049f6 <pipealloc+0xa8>
    800049ee:	6088                	ld	a0,0(s1)
    800049f0:	c10d                	beqz	a0,80004a12 <pipealloc+0xc4>
    fileclose(*f0);
    800049f2:	b2dff0ef          	jal	8000451e <fileclose>
  if (*f1)
    800049f6:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800049fa:	557d                	li	a0,-1
  if (*f1)
    800049fc:	c789                	beqz	a5,80004a06 <pipealloc+0xb8>
    fileclose(*f1);
    800049fe:	853e                	mv	a0,a5
    80004a00:	b1fff0ef          	jal	8000451e <fileclose>
  return -1;
    80004a04:	557d                	li	a0,-1
}
    80004a06:	70a2                	ld	ra,40(sp)
    80004a08:	7402                	ld	s0,32(sp)
    80004a0a:	64e2                	ld	s1,24(sp)
    80004a0c:	6a02                	ld	s4,0(sp)
    80004a0e:	6145                	addi	sp,sp,48
    80004a10:	8082                	ret
  return -1;
    80004a12:	557d                	li	a0,-1
    80004a14:	bfcd                	j	80004a06 <pipealloc+0xb8>

0000000080004a16 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004a16:	1101                	addi	sp,sp,-32
    80004a18:	ec06                	sd	ra,24(sp)
    80004a1a:	e822                	sd	s0,16(sp)
    80004a1c:	e426                	sd	s1,8(sp)
    80004a1e:	e04a                	sd	s2,0(sp)
    80004a20:	1000                	addi	s0,sp,32
    80004a22:	84aa                	mv	s1,a0
    80004a24:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004a26:	a24fc0ef          	jal	80000c4a <acquire>
  if (writable) {
    80004a2a:	02090763          	beqz	s2,80004a58 <pipeclose+0x42>
    pi->writeopen = 0;
    80004a2e:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004a32:	21848513          	addi	a0,s1,536
    80004a36:	e12fd0ef          	jal	80002048 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004a3a:	2204a783          	lw	a5,544(s1)
    80004a3e:	e781                	bnez	a5,80004a46 <pipeclose+0x30>
    80004a40:	2244a783          	lw	a5,548(s1)
    80004a44:	c38d                	beqz	a5,80004a66 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80004a46:	8526                	mv	a0,s1
    80004a48:	a8afc0ef          	jal	80000cd2 <release>
}
    80004a4c:	60e2                	ld	ra,24(sp)
    80004a4e:	6442                	ld	s0,16(sp)
    80004a50:	64a2                	ld	s1,8(sp)
    80004a52:	6902                	ld	s2,0(sp)
    80004a54:	6105                	addi	sp,sp,32
    80004a56:	8082                	ret
    pi->readopen = 0;
    80004a58:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004a5c:	21c48513          	addi	a0,s1,540
    80004a60:	de8fd0ef          	jal	80002048 <wakeup>
    80004a64:	bfd9                	j	80004a3a <pipeclose+0x24>
    release(&pi->lock);
    80004a66:	8526                	mv	a0,s1
    80004a68:	a6afc0ef          	jal	80000cd2 <release>
    kfree((char *)pi);
    80004a6c:	8526                	mv	a0,s1
    80004a6e:	81afc0ef          	jal	80000a88 <kfree>
    80004a72:	bfe9                	j	80004a4c <pipeclose+0x36>

0000000080004a74 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004a74:	7159                	addi	sp,sp,-112
    80004a76:	f486                	sd	ra,104(sp)
    80004a78:	f0a2                	sd	s0,96(sp)
    80004a7a:	eca6                	sd	s1,88(sp)
    80004a7c:	e8ca                	sd	s2,80(sp)
    80004a7e:	e4ce                	sd	s3,72(sp)
    80004a80:	e0d2                	sd	s4,64(sp)
    80004a82:	fc56                	sd	s5,56(sp)
    80004a84:	1880                	addi	s0,sp,112
    80004a86:	84aa                	mv	s1,a0
    80004a88:	8aae                	mv	s5,a1
    80004a8a:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004a8c:	ee7fc0ef          	jal	80001972 <myproc>
    80004a90:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004a92:	8526                	mv	a0,s1
    80004a94:	9b6fc0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004a98:	0f405a63          	blez	s4,80004b8c <pipewrite+0x118>
    80004a9c:	f85a                	sd	s6,48(sp)
    80004a9e:	f45e                	sd	s7,40(sp)
    80004aa0:	f062                	sd	s8,32(sp)
    80004aa2:	ec66                	sd	s9,24(sp)
    80004aa4:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004aa6:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004aa8:	f9f40c13          	addi	s8,s0,-97
    80004aac:	4b85                	li	s7,1
    80004aae:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004ab0:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80004ab4:	21c48c93          	addi	s9,s1,540
    80004ab8:	a0a1                	j	80004b00 <pipewrite+0x8c>
      release(&pi->lock);
    80004aba:	8526                	mv	a0,s1
    80004abc:	a16fc0ef          	jal	80000cd2 <release>
      return -1;
    80004ac0:	597d                	li	s2,-1
    80004ac2:	7b42                	ld	s6,48(sp)
    80004ac4:	7ba2                	ld	s7,40(sp)
    80004ac6:	7c02                	ld	s8,32(sp)
    80004ac8:	6ce2                	ld	s9,24(sp)
    80004aca:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004acc:	854a                	mv	a0,s2
    80004ace:	70a6                	ld	ra,104(sp)
    80004ad0:	7406                	ld	s0,96(sp)
    80004ad2:	64e6                	ld	s1,88(sp)
    80004ad4:	6946                	ld	s2,80(sp)
    80004ad6:	69a6                	ld	s3,72(sp)
    80004ad8:	6a06                	ld	s4,64(sp)
    80004ada:	7ae2                	ld	s5,56(sp)
    80004adc:	6165                	addi	sp,sp,112
    80004ade:	8082                	ret
      wakeup(&pi->nread);
    80004ae0:	856a                	mv	a0,s10
    80004ae2:	d66fd0ef          	jal	80002048 <wakeup>
      sleep_prepare(&pi->nwrite);
    80004ae6:	8566                	mv	a0,s9
    80004ae8:	cf4fd0ef          	jal	80001fdc <sleep_prepare>
      release(&pi->lock);
    80004aec:	8526                	mv	a0,s1
    80004aee:	9e4fc0ef          	jal	80000cd2 <release>
      sleep();
    80004af2:	d26fd0ef          	jal	80002018 <sleep>
      acquire(&pi->lock);
    80004af6:	8526                	mv	a0,s1
    80004af8:	952fc0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004afc:	07495b63          	bge	s2,s4,80004b72 <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004b00:	2204a783          	lw	a5,544(s1)
    80004b04:	dbdd                	beqz	a5,80004aba <pipewrite+0x46>
    80004b06:	854e                	mv	a0,s3
    80004b08:	f4efd0ef          	jal	80002256 <killed>
    80004b0c:	f55d                	bnez	a0,80004aba <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004b0e:	2184a783          	lw	a5,536(s1)
    80004b12:	21c4a703          	lw	a4,540(s1)
    80004b16:	2007879b          	addiw	a5,a5,512
    80004b1a:	fcf703e3          	beq	a4,a5,80004ae0 <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004b1e:	875e                	mv	a4,s7
    80004b20:	015906b3          	add	a3,s2,s5
    80004b24:	8662                	mv	a2,s8
    80004b26:	0489b583          	ld	a1,72(s3)
    80004b2a:	0509b503          	ld	a0,80(s3)
    80004b2e:	b45fc0ef          	jal	80001672 <copyin>
    80004b32:	03650163          	beq	a0,s6,80004b54 <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004b36:	21c4a783          	lw	a5,540(s1)
    80004b3a:	0017871b          	addiw	a4,a5,1
    80004b3e:	20e4ae23          	sw	a4,540(s1)
    80004b42:	1ff7f793          	andi	a5,a5,511
    80004b46:	97a6                	add	a5,a5,s1
    80004b48:	f9f44703          	lbu	a4,-97(s0)
    80004b4c:	00e78c23          	sb	a4,24(a5)
      i++;
    80004b50:	2905                	addiw	s2,s2,1
    80004b52:	b76d                	j	80004afc <pipewrite+0x88>
        if (i == 0)
    80004b54:	00090863          	beqz	s2,80004b64 <pipewrite+0xf0>
    80004b58:	7b42                	ld	s6,48(sp)
    80004b5a:	7ba2                	ld	s7,40(sp)
    80004b5c:	7c02                	ld	s8,32(sp)
    80004b5e:	6ce2                	ld	s9,24(sp)
    80004b60:	6d42                	ld	s10,16(sp)
    80004b62:	a829                	j	80004b7c <pipewrite+0x108>
          i = -1;
    80004b64:	892a                	mv	s2,a0
        break;
    80004b66:	7b42                	ld	s6,48(sp)
    80004b68:	7ba2                	ld	s7,40(sp)
    80004b6a:	7c02                	ld	s8,32(sp)
    80004b6c:	6ce2                	ld	s9,24(sp)
    80004b6e:	6d42                	ld	s10,16(sp)
    80004b70:	a031                	j	80004b7c <pipewrite+0x108>
    80004b72:	7b42                	ld	s6,48(sp)
    80004b74:	7ba2                	ld	s7,40(sp)
    80004b76:	7c02                	ld	s8,32(sp)
    80004b78:	6ce2                	ld	s9,24(sp)
    80004b7a:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004b7c:	21848513          	addi	a0,s1,536
    80004b80:	cc8fd0ef          	jal	80002048 <wakeup>
  release(&pi->lock);
    80004b84:	8526                	mv	a0,s1
    80004b86:	94cfc0ef          	jal	80000cd2 <release>
  return i;
    80004b8a:	b789                	j	80004acc <pipewrite+0x58>
  int i = 0;
    80004b8c:	4901                	li	s2,0
    80004b8e:	b7fd                	j	80004b7c <pipewrite+0x108>

0000000080004b90 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004b90:	711d                	addi	sp,sp,-96
    80004b92:	ec86                	sd	ra,88(sp)
    80004b94:	e8a2                	sd	s0,80(sp)
    80004b96:	e4a6                	sd	s1,72(sp)
    80004b98:	e0ca                	sd	s2,64(sp)
    80004b9a:	fc4e                	sd	s3,56(sp)
    80004b9c:	f852                	sd	s4,48(sp)
    80004b9e:	f456                	sd	s5,40(sp)
    80004ba0:	1080                	addi	s0,sp,96
    80004ba2:	84aa                	mv	s1,a0
    80004ba4:	89ae                	mv	s3,a1
    80004ba6:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004ba8:	dcbfc0ef          	jal	80001972 <myproc>
    80004bac:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004bae:	8526                	mv	a0,s1
    80004bb0:	89afc0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004bb4:	0d505263          	blez	s5,80004c78 <piperead+0xe8>
    80004bb8:	2184a703          	lw	a4,536(s1)
    80004bbc:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004bc0:	21848a13          	addi	s4,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004bc4:	02f71e63          	bne	a4,a5,80004c00 <piperead+0x70>
    80004bc8:	2244a783          	lw	a5,548(s1)
    80004bcc:	c3b9                	beqz	a5,80004c12 <piperead+0x82>
    if (killed(pr)) {
    80004bce:	854a                	mv	a0,s2
    80004bd0:	e86fd0ef          	jal	80002256 <killed>
    80004bd4:	e915                	bnez	a0,80004c08 <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004bd6:	8552                	mv	a0,s4
    80004bd8:	c04fd0ef          	jal	80001fdc <sleep_prepare>
    release(&pi->lock);
    80004bdc:	8526                	mv	a0,s1
    80004bde:	8f4fc0ef          	jal	80000cd2 <release>
    sleep();
    80004be2:	c36fd0ef          	jal	80002018 <sleep>
    acquire(&pi->lock);
    80004be6:	8526                	mv	a0,s1
    80004be8:	862fc0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004bec:	2184a703          	lw	a4,536(s1)
    80004bf0:	21c4a783          	lw	a5,540(s1)
    80004bf4:	fcf70ae3          	beq	a4,a5,80004bc8 <piperead+0x38>
    80004bf8:	f05a                	sd	s6,32(sp)
    80004bfa:	ec5e                	sd	s7,24(sp)
    80004bfc:	e862                	sd	s8,16(sp)
    80004bfe:	a829                	j	80004c18 <piperead+0x88>
    80004c00:	f05a                	sd	s6,32(sp)
    80004c02:	ec5e                	sd	s7,24(sp)
    80004c04:	e862                	sd	s8,16(sp)
    80004c06:	a809                	j	80004c18 <piperead+0x88>
      release(&pi->lock);
    80004c08:	8526                	mv	a0,s1
    80004c0a:	8c8fc0ef          	jal	80000cd2 <release>
      return -1;
    80004c0e:	5a7d                	li	s4,-1
    80004c10:	a8a5                	j	80004c88 <piperead+0xf8>
    80004c12:	f05a                	sd	s6,32(sp)
    80004c14:	ec5e                	sd	s7,24(sp)
    80004c16:	e862                	sd	s8,16(sp)
{
    80004c18:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004c1a:	faf40c13          	addi	s8,s0,-81
    80004c1e:	4b85                	li	s7,1
    80004c20:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80004c22:	2184a783          	lw	a5,536(s1)
    80004c26:	21c4a703          	lw	a4,540(s1)
    80004c2a:	06f70e63          	beq	a4,a5,80004ca6 <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    80004c2e:	1ff7f793          	andi	a5,a5,511
    80004c32:	97a6                	add	a5,a5,s1
    80004c34:	0187c783          	lbu	a5,24(a5)
    80004c38:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004c3c:	875e                	mv	a4,s7
    80004c3e:	86e2                	mv	a3,s8
    80004c40:	864e                	mv	a2,s3
    80004c42:	04893583          	ld	a1,72(s2)
    80004c46:	05093503          	ld	a0,80(s2)
    80004c4a:	963fc0ef          	jal	800015ac <copyout>
    80004c4e:	01650f63          	beq	a0,s6,80004c6c <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004c52:	2184a783          	lw	a5,536(s1)
    80004c56:	2785                	addiw	a5,a5,1
    80004c58:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004c5c:	2a05                	addiw	s4,s4,1
    80004c5e:	0985                	addi	s3,s3,1
    80004c60:	fd4a91e3          	bne	s5,s4,80004c22 <piperead+0x92>
    80004c64:	7b02                	ld	s6,32(sp)
    80004c66:	6be2                	ld	s7,24(sp)
    80004c68:	6c42                	ld	s8,16(sp)
    80004c6a:	a801                	j	80004c7a <piperead+0xea>
      if (i == 0)
    80004c6c:	020a0863          	beqz	s4,80004c9c <piperead+0x10c>
    80004c70:	7b02                	ld	s6,32(sp)
    80004c72:	6be2                	ld	s7,24(sp)
    80004c74:	6c42                	ld	s8,16(sp)
    80004c76:	a011                	j	80004c7a <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004c78:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004c7a:	21c48513          	addi	a0,s1,540
    80004c7e:	bcafd0ef          	jal	80002048 <wakeup>
  release(&pi->lock);
    80004c82:	8526                	mv	a0,s1
    80004c84:	84efc0ef          	jal	80000cd2 <release>
  return i;
}
    80004c88:	8552                	mv	a0,s4
    80004c8a:	60e6                	ld	ra,88(sp)
    80004c8c:	6446                	ld	s0,80(sp)
    80004c8e:	64a6                	ld	s1,72(sp)
    80004c90:	6906                	ld	s2,64(sp)
    80004c92:	79e2                	ld	s3,56(sp)
    80004c94:	7a42                	ld	s4,48(sp)
    80004c96:	7aa2                	ld	s5,40(sp)
    80004c98:	6125                	addi	sp,sp,96
    80004c9a:	8082                	ret
        i = -1;
    80004c9c:	8a2a                	mv	s4,a0
    80004c9e:	7b02                	ld	s6,32(sp)
    80004ca0:	6be2                	ld	s7,24(sp)
    80004ca2:	6c42                	ld	s8,16(sp)
    80004ca4:	bfd9                	j	80004c7a <piperead+0xea>
    80004ca6:	7b02                	ld	s6,32(sp)
    80004ca8:	6be2                	ld	s7,24(sp)
    80004caa:	6c42                	ld	s8,16(sp)
    80004cac:	b7f9                	j	80004c7a <piperead+0xea>

0000000080004cae <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004cae:	1141                	addi	sp,sp,-16
    80004cb0:	e406                	sd	ra,8(sp)
    80004cb2:	e022                	sd	s0,0(sp)
    80004cb4:	0800                	addi	s0,sp,16
    80004cb6:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80004cb8:	0035151b          	slliw	a0,a0,0x3
    80004cbc:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80004cbe:	8b89                	andi	a5,a5,2
    80004cc0:	c399                	beqz	a5,80004cc6 <flags2perm+0x18>
    perm |= PTE_W;
    80004cc2:	00456513          	ori	a0,a0,4
  return perm;
}
    80004cc6:	60a2                	ld	ra,8(sp)
    80004cc8:	6402                	ld	s0,0(sp)
    80004cca:	0141                	addi	sp,sp,16
    80004ccc:	8082                	ret

0000000080004cce <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004cce:	de010113          	addi	sp,sp,-544
    80004cd2:	20113c23          	sd	ra,536(sp)
    80004cd6:	20813823          	sd	s0,528(sp)
    80004cda:	20913423          	sd	s1,520(sp)
    80004cde:	21213023          	sd	s2,512(sp)
    80004ce2:	1400                	addi	s0,sp,544
    80004ce4:	892a                	mv	s2,a0
    80004ce6:	dea43823          	sd	a0,-528(s0)
    80004cea:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004cee:	c85fc0ef          	jal	80001972 <myproc>
    80004cf2:	84aa                	mv	s1,a0

  begin_op();
    80004cf4:	b70ff0ef          	jal	80004064 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004cf8:	854a                	mv	a0,s2
    80004cfa:	98cff0ef          	jal	80003e86 <namei>
    80004cfe:	cd21                	beqz	a0,80004d56 <kexec+0x88>
    80004d00:	fbd2                	sd	s4,496(sp)
    80004d02:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004d04:	8e9fe0ef          	jal	800035ec <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004d08:	04000713          	li	a4,64
    80004d0c:	4681                	li	a3,0
    80004d0e:	e5040613          	addi	a2,s0,-432
    80004d12:	4581                	li	a1,0
    80004d14:	8552                	mv	a0,s4
    80004d16:	cb1fe0ef          	jal	800039c6 <readi>
    80004d1a:	04000793          	li	a5,64
    80004d1e:	00f51a63          	bne	a0,a5,80004d32 <kexec+0x64>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004d22:	e5042703          	lw	a4,-432(s0)
    80004d26:	464c47b7          	lui	a5,0x464c4
    80004d2a:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004d2e:	02f70863          	beq	a4,a5,80004d5e <kexec+0x90>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80004d32:	8552                	mv	a0,s4
    80004d34:	b0dfe0ef          	jal	80003840 <iunlockput>
    end_op();
    80004d38:	bb8ff0ef          	jal	800040f0 <end_op>
  }
  return -1;
    80004d3c:	557d                	li	a0,-1
    80004d3e:	7a5e                	ld	s4,496(sp)
}
    80004d40:	21813083          	ld	ra,536(sp)
    80004d44:	21013403          	ld	s0,528(sp)
    80004d48:	20813483          	ld	s1,520(sp)
    80004d4c:	20013903          	ld	s2,512(sp)
    80004d50:	22010113          	addi	sp,sp,544
    80004d54:	8082                	ret
    end_op();
    80004d56:	b9aff0ef          	jal	800040f0 <end_op>
    return -1;
    80004d5a:	557d                	li	a0,-1
    80004d5c:	b7d5                	j	80004d40 <kexec+0x72>
    80004d5e:	f3da                	sd	s6,480(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004d60:	8526                	mv	a0,s1
    80004d62:	d17fc0ef          	jal	80001a78 <proc_pagetable>
    80004d66:	8b2a                	mv	s6,a0
    80004d68:	26050e63          	beqz	a0,80004fe4 <kexec+0x316>
    80004d6c:	ffce                	sd	s3,504(sp)
    80004d6e:	f7d6                	sd	s5,488(sp)
    80004d70:	efde                	sd	s7,472(sp)
    80004d72:	ebe2                	sd	s8,464(sp)
    80004d74:	e7e6                	sd	s9,456(sp)
    80004d76:	e3ea                	sd	s10,448(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004d78:	e8845783          	lhu	a5,-376(s0)
    80004d7c:	14078263          	beqz	a5,80004ec0 <kexec+0x1f2>
    80004d80:	ff6e                	sd	s11,440(sp)
    80004d82:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004d86:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004d88:	4d01                	li	s10,0
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004d8a:	03800d93          	li	s11,56
    if (ph.vaddr % PGSIZE != 0)
    80004d8e:	6c85                	lui	s9,0x1
    80004d90:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004d94:	def43423          	sd	a5,-536(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80004d98:	6a85                	lui	s5,0x1
    80004d9a:	a085                	j	80004dfa <kexec+0x12c>
      panic("loadseg: address should exist");
    80004d9c:	00004517          	auipc	a0,0x4
    80004da0:	82c50513          	addi	a0,a0,-2004 # 800085c8 <etext+0x5c8>
    80004da4:	ab3fb0ef          	jal	80000856 <panic>
    if (sz - i < PGSIZE)
    80004da8:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80004daa:	874a                	mv	a4,s2
    80004dac:	009b86bb          	addw	a3,s7,s1
    80004db0:	4581                	li	a1,0
    80004db2:	8552                	mv	a0,s4
    80004db4:	c13fe0ef          	jal	800039c6 <readi>
    80004db8:	22a91a63          	bne	s2,a0,80004fec <kexec+0x31e>
  for (i = 0; i < sz; i += PGSIZE) {
    80004dbc:	009a84bb          	addw	s1,s5,s1
    80004dc0:	0334f263          	bgeu	s1,s3,80004de4 <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80004dc4:	02049593          	slli	a1,s1,0x20
    80004dc8:	9181                	srli	a1,a1,0x20
    80004dca:	95e2                	add	a1,a1,s8
    80004dcc:	855a                	mv	a0,s6
    80004dce:	a74fc0ef          	jal	80001042 <walkaddr>
    80004dd2:	862a                	mv	a2,a0
    if (pa == 0)
    80004dd4:	d561                	beqz	a0,80004d9c <kexec+0xce>
    if (sz - i < PGSIZE)
    80004dd6:	409987bb          	subw	a5,s3,s1
    80004dda:	893e                	mv	s2,a5
    80004ddc:	fcfcf6e3          	bgeu	s9,a5,80004da8 <kexec+0xda>
    80004de0:	8956                	mv	s2,s5
    80004de2:	b7d9                	j	80004da8 <kexec+0xda>
    sz = sz1;
    80004de4:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004de8:	2d05                	addiw	s10,s10,1
    80004dea:	e0843783          	ld	a5,-504(s0)
    80004dee:	0387869b          	addiw	a3,a5,56
    80004df2:	e8845783          	lhu	a5,-376(s0)
    80004df6:	06fd5d63          	bge	s10,a5,80004e70 <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004dfa:	e0d43423          	sd	a3,-504(s0)
    80004dfe:	876e                	mv	a4,s11
    80004e00:	e1840613          	addi	a2,s0,-488
    80004e04:	4581                	li	a1,0
    80004e06:	8552                	mv	a0,s4
    80004e08:	bbffe0ef          	jal	800039c6 <readi>
    80004e0c:	1db51e63          	bne	a0,s11,80004fe8 <kexec+0x31a>
    if (ph.type != ELF_PROG_LOAD)
    80004e10:	e1842783          	lw	a5,-488(s0)
    80004e14:	4705                	li	a4,1
    80004e16:	fce799e3          	bne	a5,a4,80004de8 <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    80004e1a:	e4043483          	ld	s1,-448(s0)
    80004e1e:	e3843783          	ld	a5,-456(s0)
    80004e22:	1ef4e363          	bltu	s1,a5,80005008 <kexec+0x33a>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80004e26:	e2843783          	ld	a5,-472(s0)
    80004e2a:	94be                	add	s1,s1,a5
    80004e2c:	1ef4e163          	bltu	s1,a5,8000500e <kexec+0x340>
    if (ph.vaddr % PGSIZE != 0)
    80004e30:	de843703          	ld	a4,-536(s0)
    80004e34:	8ff9                	and	a5,a5,a4
    80004e36:	1c079f63          	bnez	a5,80005014 <kexec+0x346>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80004e3a:	e1c42503          	lw	a0,-484(s0)
    80004e3e:	e71ff0ef          	jal	80004cae <flags2perm>
    80004e42:	86aa                	mv	a3,a0
    80004e44:	8626                	mv	a2,s1
    80004e46:	85ca                	mv	a1,s2
    80004e48:	855a                	mv	a0,s6
    80004e4a:	ccefc0ef          	jal	80001318 <uvmalloc>
    80004e4e:	dea43c23          	sd	a0,-520(s0)
    80004e52:	1c050463          	beqz	a0,8000501a <kexec+0x34c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004e56:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004e5a:	00098863          	beqz	s3,80004e6a <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004e5e:	e2843c03          	ld	s8,-472(s0)
    80004e62:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004e66:	4481                	li	s1,0
    80004e68:	bfb1                	j	80004dc4 <kexec+0xf6>
    sz = sz1;
    80004e6a:	df843903          	ld	s2,-520(s0)
    80004e6e:	bfad                	j	80004de8 <kexec+0x11a>
    80004e70:	7dfa                	ld	s11,440(sp)
  iunlockput(ip);
    80004e72:	8552                	mv	a0,s4
    80004e74:	9cdfe0ef          	jal	80003840 <iunlockput>
  end_op();
    80004e78:	a78ff0ef          	jal	800040f0 <end_op>
  p = myproc();
    80004e7c:	af7fc0ef          	jal	80001972 <myproc>
    80004e80:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004e82:	04853a83          	ld	s5,72(a0)
  sz = PGROUNDUP(sz);
    80004e86:	6c05                	lui	s8,0x1
    80004e88:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    80004e8a:	9c4a                	add	s8,s8,s2
    80004e8c:	77fd                	lui	a5,0xfffff
    80004e8e:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80004e92:	4691                	li	a3,4
    80004e94:	6609                	lui	a2,0x2
    80004e96:	9662                	add	a2,a2,s8
    80004e98:	85e2                	mv	a1,s8
    80004e9a:	855a                	mv	a0,s6
    80004e9c:	c7cfc0ef          	jal	80001318 <uvmalloc>
    80004ea0:	892a                	mv	s2,a0
    80004ea2:	e10d                	bnez	a0,80004ec4 <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    80004ea4:	85e2                	mv	a1,s8
    80004ea6:	855a                	mv	a0,s6
    80004ea8:	c55fc0ef          	jal	80001afc <proc_freepagetable>
  return -1;
    80004eac:	557d                	li	a0,-1
    80004eae:	79fe                	ld	s3,504(sp)
    80004eb0:	7a5e                	ld	s4,496(sp)
    80004eb2:	7abe                	ld	s5,488(sp)
    80004eb4:	7b1e                	ld	s6,480(sp)
    80004eb6:	6bfe                	ld	s7,472(sp)
    80004eb8:	6c5e                	ld	s8,464(sp)
    80004eba:	6cbe                	ld	s9,456(sp)
    80004ebc:	6d1e                	ld	s10,448(sp)
    80004ebe:	b549                	j	80004d40 <kexec+0x72>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004ec0:	4901                	li	s2,0
    80004ec2:	bf45                	j	80004e72 <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80004ec4:	75f9                	lui	a1,0xffffe
    80004ec6:	95aa                	add	a1,a1,a0
    80004ec8:	855a                	mv	a0,s6
    80004eca:	e20fc0ef          	jal	800014ea <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004ece:	80090a13          	addi	s4,s2,-2048
    80004ed2:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    80004ed6:	e0043783          	ld	a5,-512(s0)
    80004eda:	6388                	ld	a0,0(a5)
    80004edc:	c545                	beqz	a0,80004f84 <kexec+0x2b6>
  sp = sz;
    80004ede:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80004ee0:	4481                	li	s1,0
    ustack[argc] = sp;
    80004ee2:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80004ee6:	faffb0ef          	jal	80000e94 <strlen>
    80004eea:	0015079b          	addiw	a5,a0,1
    80004eee:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004ef2:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80004ef6:	134c6563          	bltu	s8,s4,80005020 <kexec+0x352>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004efa:	e0043d03          	ld	s10,-512(s0)
    80004efe:	000d3c83          	ld	s9,0(s10)
    80004f02:	8566                	mv	a0,s9
    80004f04:	f91fb0ef          	jal	80000e94 <strlen>
    80004f08:	0015071b          	addiw	a4,a0,1
    80004f0c:	86e6                	mv	a3,s9
    80004f0e:	8662                	mv	a2,s8
    80004f10:	85ca                	mv	a1,s2
    80004f12:	855a                	mv	a0,s6
    80004f14:	e98fc0ef          	jal	800015ac <copyout>
    80004f18:	10054663          	bltz	a0,80005024 <kexec+0x356>
    ustack[argc] = sp;
    80004f1c:	00349793          	slli	a5,s1,0x3
    80004f20:	97de                	add	a5,a5,s7
    80004f22:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffd81b8>
  for (argc = 0; argv[argc]; argc++) {
    80004f26:	0485                	addi	s1,s1,1
    80004f28:	008d0793          	addi	a5,s10,8
    80004f2c:	e0f43023          	sd	a5,-512(s0)
    80004f30:	008d3503          	ld	a0,8(s10)
    80004f34:	f94d                	bnez	a0,80004ee6 <kexec+0x218>
  ustack[argc] = 0;
    80004f36:	00349793          	slli	a5,s1,0x3
    80004f3a:	f9078793          	addi	a5,a5,-112
    80004f3e:	97a2                	add	a5,a5,s0
    80004f40:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80004f44:	00349713          	slli	a4,s1,0x3
    80004f48:	0721                	addi	a4,a4,8
    80004f4a:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    80004f4e:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    80004f52:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    80004f54:	f54be8e3          	bltu	s7,s4,80004ea4 <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80004f58:	e9040693          	addi	a3,s0,-368
    80004f5c:	865e                	mv	a2,s7
    80004f5e:	85ca                	mv	a1,s2
    80004f60:	855a                	mv	a0,s6
    80004f62:	e4afc0ef          	jal	800015ac <copyout>
    80004f66:	f2054fe3          	bltz	a0,80004ea4 <kexec+0x1d6>
  p->trapframe->a1 = sp;
    80004f6a:	0589b783          	ld	a5,88(s3)
    80004f6e:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    80004f72:	df043783          	ld	a5,-528(s0)
    80004f76:	0007c703          	lbu	a4,0(a5)
    80004f7a:	c30d                	beqz	a4,80004f9c <kexec+0x2ce>
    80004f7c:	0785                	addi	a5,a5,1
    if (*s == '/')
    80004f7e:	02f00693          	li	a3,47
    80004f82:	a801                	j	80004f92 <kexec+0x2c4>
  sp = sz;
    80004f84:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80004f86:	4481                	li	s1,0
    80004f88:	b77d                	j	80004f36 <kexec+0x268>
  for (last = s = path; *s; s++)
    80004f8a:	0785                	addi	a5,a5,1
    80004f8c:	fff7c703          	lbu	a4,-1(a5)
    80004f90:	c711                	beqz	a4,80004f9c <kexec+0x2ce>
    if (*s == '/')
    80004f92:	fed71ce3          	bne	a4,a3,80004f8a <kexec+0x2bc>
      last = s + 1;
    80004f96:	def43823          	sd	a5,-528(s0)
    80004f9a:	bfc5                	j	80004f8a <kexec+0x2bc>
  safestrcpy(p->name, last, sizeof(p->name));
    80004f9c:	4641                	li	a2,16
    80004f9e:	df043583          	ld	a1,-528(s0)
    80004fa2:	15898513          	addi	a0,s3,344
    80004fa6:	eb9fb0ef          	jal	80000e5e <safestrcpy>
  oldpagetable = p->pagetable;
    80004faa:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80004fae:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80004fb2:	0529b423          	sd	s2,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80004fb6:	0589b783          	ld	a5,88(s3)
    80004fba:	e6843703          	ld	a4,-408(s0)
    80004fbe:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80004fc0:	0589b783          	ld	a5,88(s3)
    80004fc4:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004fc8:	85d6                	mv	a1,s5
    80004fca:	b33fc0ef          	jal	80001afc <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004fce:	0004851b          	sext.w	a0,s1
    80004fd2:	79fe                	ld	s3,504(sp)
    80004fd4:	7a5e                	ld	s4,496(sp)
    80004fd6:	7abe                	ld	s5,488(sp)
    80004fd8:	7b1e                	ld	s6,480(sp)
    80004fda:	6bfe                	ld	s7,472(sp)
    80004fdc:	6c5e                	ld	s8,464(sp)
    80004fde:	6cbe                	ld	s9,456(sp)
    80004fe0:	6d1e                	ld	s10,448(sp)
    80004fe2:	bbb9                	j	80004d40 <kexec+0x72>
    80004fe4:	7b1e                	ld	s6,480(sp)
    80004fe6:	b3b1                	j	80004d32 <kexec+0x64>
    80004fe8:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    80004fec:	df843583          	ld	a1,-520(s0)
    80004ff0:	855a                	mv	a0,s6
    80004ff2:	b0bfc0ef          	jal	80001afc <proc_freepagetable>
  if (ip) {
    80004ff6:	79fe                	ld	s3,504(sp)
    80004ff8:	7abe                	ld	s5,488(sp)
    80004ffa:	7b1e                	ld	s6,480(sp)
    80004ffc:	6bfe                	ld	s7,472(sp)
    80004ffe:	6c5e                	ld	s8,464(sp)
    80005000:	6cbe                	ld	s9,456(sp)
    80005002:	6d1e                	ld	s10,448(sp)
    80005004:	7dfa                	ld	s11,440(sp)
    80005006:	b335                	j	80004d32 <kexec+0x64>
    80005008:	df243c23          	sd	s2,-520(s0)
    8000500c:	b7c5                	j	80004fec <kexec+0x31e>
    8000500e:	df243c23          	sd	s2,-520(s0)
    80005012:	bfe9                	j	80004fec <kexec+0x31e>
    80005014:	df243c23          	sd	s2,-520(s0)
    80005018:	bfd1                	j	80004fec <kexec+0x31e>
    8000501a:	df243c23          	sd	s2,-520(s0)
    8000501e:	b7f9                	j	80004fec <kexec+0x31e>
  sz = sz1;
    80005020:	8c4a                	mv	s8,s2
    80005022:	b549                	j	80004ea4 <kexec+0x1d6>
    80005024:	8c4a                	mv	s8,s2
    80005026:	bdbd                	j	80004ea4 <kexec+0x1d6>

0000000080005028 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005028:	7179                	addi	sp,sp,-48
    8000502a:	f406                	sd	ra,40(sp)
    8000502c:	f022                	sd	s0,32(sp)
    8000502e:	ec26                	sd	s1,24(sp)
    80005030:	e84a                	sd	s2,16(sp)
    80005032:	1800                	addi	s0,sp,48
    80005034:	892e                	mv	s2,a1
    80005036:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80005038:	fdc40593          	addi	a1,s0,-36
    8000503c:	aeffd0ef          	jal	80002b2a <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80005040:	fdc42703          	lw	a4,-36(s0)
    80005044:	47bd                	li	a5,15
    80005046:	02e7ea63          	bltu	a5,a4,8000507a <argfd+0x52>
    8000504a:	929fc0ef          	jal	80001972 <myproc>
    8000504e:	fdc42703          	lw	a4,-36(s0)
    80005052:	00371793          	slli	a5,a4,0x3
    80005056:	0d078793          	addi	a5,a5,208
    8000505a:	953e                	add	a0,a0,a5
    8000505c:	611c                	ld	a5,0(a0)
    8000505e:	c385                	beqz	a5,8000507e <argfd+0x56>
    return -1;
  if (pfd)
    80005060:	00090463          	beqz	s2,80005068 <argfd+0x40>
    *pfd = fd;
    80005064:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80005068:	4501                	li	a0,0
  if (pf)
    8000506a:	c091                	beqz	s1,8000506e <argfd+0x46>
    *pf = f;
    8000506c:	e09c                	sd	a5,0(s1)
}
    8000506e:	70a2                	ld	ra,40(sp)
    80005070:	7402                	ld	s0,32(sp)
    80005072:	64e2                	ld	s1,24(sp)
    80005074:	6942                	ld	s2,16(sp)
    80005076:	6145                	addi	sp,sp,48
    80005078:	8082                	ret
    return -1;
    8000507a:	557d                	li	a0,-1
    8000507c:	bfcd                	j	8000506e <argfd+0x46>
    8000507e:	557d                	li	a0,-1
    80005080:	b7fd                	j	8000506e <argfd+0x46>

0000000080005082 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80005082:	1101                	addi	sp,sp,-32
    80005084:	ec06                	sd	ra,24(sp)
    80005086:	e822                	sd	s0,16(sp)
    80005088:	e426                	sd	s1,8(sp)
    8000508a:	1000                	addi	s0,sp,32
    8000508c:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    8000508e:	8e5fc0ef          	jal	80001972 <myproc>
    80005092:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80005094:	0d050793          	addi	a5,a0,208
    80005098:	4501                	li	a0,0
    8000509a:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    8000509c:	6398                	ld	a4,0(a5)
    8000509e:	cb19                	beqz	a4,800050b4 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    800050a0:	2505                	addiw	a0,a0,1
    800050a2:	07a1                	addi	a5,a5,8
    800050a4:	fed51ce3          	bne	a0,a3,8000509c <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    800050a8:	557d                	li	a0,-1
}
    800050aa:	60e2                	ld	ra,24(sp)
    800050ac:	6442                	ld	s0,16(sp)
    800050ae:	64a2                	ld	s1,8(sp)
    800050b0:	6105                	addi	sp,sp,32
    800050b2:	8082                	ret
      p->ofile[fd] = f;
    800050b4:	00351793          	slli	a5,a0,0x3
    800050b8:	0d078793          	addi	a5,a5,208
    800050bc:	963e                	add	a2,a2,a5
    800050be:	e204                	sd	s1,0(a2)
      return fd;
    800050c0:	b7ed                	j	800050aa <fdalloc+0x28>

00000000800050c2 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    800050c2:	715d                	addi	sp,sp,-80
    800050c4:	e486                	sd	ra,72(sp)
    800050c6:	e0a2                	sd	s0,64(sp)
    800050c8:	fc26                	sd	s1,56(sp)
    800050ca:	f84a                	sd	s2,48(sp)
    800050cc:	f052                	sd	s4,32(sp)
    800050ce:	ec56                	sd	s5,24(sp)
    800050d0:	e85a                	sd	s6,16(sp)
    800050d2:	0880                	addi	s0,sp,80
    800050d4:	8a2e                	mv	s4,a1
    800050d6:	8ab2                	mv	s5,a2
    800050d8:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    800050da:	fb040593          	addi	a1,s0,-80
    800050de:	dc3fe0ef          	jal	80003ea0 <nameiparent>
    800050e2:	84aa                	mv	s1,a0
    800050e4:	12050f63          	beqz	a0,80005222 <create+0x160>
    return 0;

  ilock(dp);
    800050e8:	d04fe0ef          	jal	800035ec <ilock>

  if (dp->nlink == 0) {
    800050ec:	04a49783          	lh	a5,74(s1)
    800050f0:	cbb9                	beqz	a5,80005146 <create+0x84>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    800050f2:	7761                	lui	a4,0xffff8
    800050f4:	0705                	addi	a4,a4,1 # ffffffffffff8001 <end+0xffffffff7ffd11b9>
    800050f6:	97ba                	add	a5,a5,a4
    800050f8:	e781                	bnez	a5,80005100 <create+0x3e>
    800050fa:	fffa0793          	addi	a5,s4,-1
    800050fe:	cba9                	beqz	a5,80005150 <create+0x8e>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80005100:	4601                	li	a2,0
    80005102:	fb040593          	addi	a1,s0,-80
    80005106:	8526                	mv	a0,s1
    80005108:	acdfe0ef          	jal	80003bd4 <dirlookup>
    8000510c:	892a                	mv	s2,a0
    8000510e:	c939                	beqz	a0,80005164 <create+0xa2>
    iunlockput(dp);
    80005110:	8526                	mv	a0,s1
    80005112:	f2efe0ef          	jal	80003840 <iunlockput>
    ilock(ip);
    80005116:	854a                	mv	a0,s2
    80005118:	cd4fe0ef          	jal	800035ec <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    8000511c:	4789                	li	a5,2
    8000511e:	02fa1e63          	bne	s4,a5,8000515a <create+0x98>
    80005122:	04495783          	lhu	a5,68(s2)
    80005126:	37f9                	addiw	a5,a5,-2
    80005128:	17c2                	slli	a5,a5,0x30
    8000512a:	93c1                	srli	a5,a5,0x30
    8000512c:	4705                	li	a4,1
    8000512e:	02f76663          	bltu	a4,a5,8000515a <create+0x98>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80005132:	854a                	mv	a0,s2
    80005134:	60a6                	ld	ra,72(sp)
    80005136:	6406                	ld	s0,64(sp)
    80005138:	74e2                	ld	s1,56(sp)
    8000513a:	7942                	ld	s2,48(sp)
    8000513c:	7a02                	ld	s4,32(sp)
    8000513e:	6ae2                	ld	s5,24(sp)
    80005140:	6b42                	ld	s6,16(sp)
    80005142:	6161                	addi	sp,sp,80
    80005144:	8082                	ret
    iunlockput(dp);
    80005146:	8526                	mv	a0,s1
    80005148:	ef8fe0ef          	jal	80003840 <iunlockput>
    return 0;
    8000514c:	4901                	li	s2,0
    8000514e:	b7d5                	j	80005132 <create+0x70>
    iunlockput(dp);
    80005150:	8526                	mv	a0,s1
    80005152:	eeefe0ef          	jal	80003840 <iunlockput>
    return 0;
    80005156:	4901                	li	s2,0
    80005158:	bfe9                	j	80005132 <create+0x70>
    iunlockput(ip);
    8000515a:	854a                	mv	a0,s2
    8000515c:	ee4fe0ef          	jal	80003840 <iunlockput>
    return 0;
    80005160:	4901                	li	s2,0
    80005162:	bfc1                	j	80005132 <create+0x70>
    80005164:	f44e                	sd	s3,40(sp)
  if ((ip = ialloc(dp->dev, type)) == 0) {
    80005166:	85d2                	mv	a1,s4
    80005168:	4088                	lw	a0,0(s1)
    8000516a:	b12fe0ef          	jal	8000347c <ialloc>
    8000516e:	89aa                	mv	s3,a0
    80005170:	cd1d                	beqz	a0,800051ae <create+0xec>
  ilock(ip);
    80005172:	c7afe0ef          	jal	800035ec <ilock>
  ip->major = major;
    80005176:	05599323          	sh	s5,70(s3)
  ip->minor = minor;
    8000517a:	05699423          	sh	s6,72(s3)
  ip->nlink = 1;
    8000517e:	4705                	li	a4,1
    80005180:	04e99523          	sh	a4,74(s3)
  iupdate(ip);
    80005184:	854e                	mv	a0,s3
    80005186:	bb2fe0ef          	jal	80003538 <iupdate>
  if (type == T_DIR) { // Create . and .. entries.
    8000518a:	4705                	li	a4,1
    8000518c:	02ea0763          	beq	s4,a4,800051ba <create+0xf8>
  if (dirlink(dp, name, ip->inum) < 0)
    80005190:	0049a603          	lw	a2,4(s3)
    80005194:	fb040593          	addi	a1,s0,-80
    80005198:	8526                	mv	a0,s1
    8000519a:	c43fe0ef          	jal	80003ddc <dirlink>
    8000519e:	06054563          	bltz	a0,80005208 <create+0x146>
  iunlockput(dp);
    800051a2:	8526                	mv	a0,s1
    800051a4:	e9cfe0ef          	jal	80003840 <iunlockput>
  return ip;
    800051a8:	894e                	mv	s2,s3
    800051aa:	79a2                	ld	s3,40(sp)
    800051ac:	b759                	j	80005132 <create+0x70>
    iunlockput(dp);
    800051ae:	8526                	mv	a0,s1
    800051b0:	e90fe0ef          	jal	80003840 <iunlockput>
    return 0;
    800051b4:	894e                	mv	s2,s3
    800051b6:	79a2                	ld	s3,40(sp)
    800051b8:	bfad                	j	80005132 <create+0x70>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    800051ba:	0049a603          	lw	a2,4(s3)
    800051be:	00003597          	auipc	a1,0x3
    800051c2:	42a58593          	addi	a1,a1,1066 # 800085e8 <etext+0x5e8>
    800051c6:	854e                	mv	a0,s3
    800051c8:	c15fe0ef          	jal	80003ddc <dirlink>
    800051cc:	02054e63          	bltz	a0,80005208 <create+0x146>
    800051d0:	40d0                	lw	a2,4(s1)
    800051d2:	00003597          	auipc	a1,0x3
    800051d6:	41e58593          	addi	a1,a1,1054 # 800085f0 <etext+0x5f0>
    800051da:	854e                	mv	a0,s3
    800051dc:	c01fe0ef          	jal	80003ddc <dirlink>
    800051e0:	02054463          	bltz	a0,80005208 <create+0x146>
  if (dirlink(dp, name, ip->inum) < 0)
    800051e4:	0049a603          	lw	a2,4(s3)
    800051e8:	fb040593          	addi	a1,s0,-80
    800051ec:	8526                	mv	a0,s1
    800051ee:	beffe0ef          	jal	80003ddc <dirlink>
    800051f2:	00054b63          	bltz	a0,80005208 <create+0x146>
    dp->nlink++; // for ".."
    800051f6:	04a4d783          	lhu	a5,74(s1)
    800051fa:	2785                	addiw	a5,a5,1
    800051fc:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005200:	8526                	mv	a0,s1
    80005202:	b36fe0ef          	jal	80003538 <iupdate>
    80005206:	bf71                	j	800051a2 <create+0xe0>
  ip->nlink = 0;
    80005208:	04099523          	sh	zero,74(s3)
  iupdate(ip);
    8000520c:	854e                	mv	a0,s3
    8000520e:	b2afe0ef          	jal	80003538 <iupdate>
  iunlockput(ip);
    80005212:	854e                	mv	a0,s3
    80005214:	e2cfe0ef          	jal	80003840 <iunlockput>
  iunlockput(dp);
    80005218:	8526                	mv	a0,s1
    8000521a:	e26fe0ef          	jal	80003840 <iunlockput>
  return 0;
    8000521e:	79a2                	ld	s3,40(sp)
    80005220:	bf09                	j	80005132 <create+0x70>
    return 0;
    80005222:	892a                	mv	s2,a0
    80005224:	b739                	j	80005132 <create+0x70>

0000000080005226 <sys_dup>:
{
    80005226:	7179                	addi	sp,sp,-48
    80005228:	f406                	sd	ra,40(sp)
    8000522a:	f022                	sd	s0,32(sp)
    8000522c:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    8000522e:	fd840613          	addi	a2,s0,-40
    80005232:	4581                	li	a1,0
    80005234:	4501                	li	a0,0
    80005236:	df3ff0ef          	jal	80005028 <argfd>
    return -1;
    8000523a:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    8000523c:	02054363          	bltz	a0,80005262 <sys_dup+0x3c>
    80005240:	ec26                	sd	s1,24(sp)
    80005242:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    80005244:	fd843483          	ld	s1,-40(s0)
    80005248:	8526                	mv	a0,s1
    8000524a:	e39ff0ef          	jal	80005082 <fdalloc>
    8000524e:	892a                	mv	s2,a0
    return -1;
    80005250:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    80005252:	00054d63          	bltz	a0,8000526c <sys_dup+0x46>
  filedup(f);
    80005256:	8526                	mv	a0,s1
    80005258:	a80ff0ef          	jal	800044d8 <filedup>
  return fd;
    8000525c:	87ca                	mv	a5,s2
    8000525e:	64e2                	ld	s1,24(sp)
    80005260:	6942                	ld	s2,16(sp)
}
    80005262:	853e                	mv	a0,a5
    80005264:	70a2                	ld	ra,40(sp)
    80005266:	7402                	ld	s0,32(sp)
    80005268:	6145                	addi	sp,sp,48
    8000526a:	8082                	ret
    8000526c:	64e2                	ld	s1,24(sp)
    8000526e:	6942                	ld	s2,16(sp)
    80005270:	bfcd                	j	80005262 <sys_dup+0x3c>

0000000080005272 <sys_read>:
{
    80005272:	7179                	addi	sp,sp,-48
    80005274:	f406                	sd	ra,40(sp)
    80005276:	f022                	sd	s0,32(sp)
    80005278:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000527a:	fd840593          	addi	a1,s0,-40
    8000527e:	4505                	li	a0,1
    80005280:	8c7fd0ef          	jal	80002b46 <argaddr>
  argint(2, &n);
    80005284:	fe440593          	addi	a1,s0,-28
    80005288:	4509                	li	a0,2
    8000528a:	8a1fd0ef          	jal	80002b2a <argint>
  if (argfd(0, 0, &f) < 0)
    8000528e:	fe840613          	addi	a2,s0,-24
    80005292:	4581                	li	a1,0
    80005294:	4501                	li	a0,0
    80005296:	d93ff0ef          	jal	80005028 <argfd>
    8000529a:	87aa                	mv	a5,a0
    return -1;
    8000529c:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000529e:	0007ca63          	bltz	a5,800052b2 <sys_read+0x40>
  return fileread(f, p, n);
    800052a2:	fe442603          	lw	a2,-28(s0)
    800052a6:	fd843583          	ld	a1,-40(s0)
    800052aa:	fe843503          	ld	a0,-24(s0)
    800052ae:	c94ff0ef          	jal	80004742 <fileread>
}
    800052b2:	70a2                	ld	ra,40(sp)
    800052b4:	7402                	ld	s0,32(sp)
    800052b6:	6145                	addi	sp,sp,48
    800052b8:	8082                	ret

00000000800052ba <sys_write>:
{
    800052ba:	7179                	addi	sp,sp,-48
    800052bc:	f406                	sd	ra,40(sp)
    800052be:	f022                	sd	s0,32(sp)
    800052c0:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    800052c2:	fd840593          	addi	a1,s0,-40
    800052c6:	4505                	li	a0,1
    800052c8:	87ffd0ef          	jal	80002b46 <argaddr>
  argint(2, &n);
    800052cc:	fe440593          	addi	a1,s0,-28
    800052d0:	4509                	li	a0,2
    800052d2:	859fd0ef          	jal	80002b2a <argint>
  if (argfd(0, 0, &f) < 0)
    800052d6:	fe840613          	addi	a2,s0,-24
    800052da:	4581                	li	a1,0
    800052dc:	4501                	li	a0,0
    800052de:	d4bff0ef          	jal	80005028 <argfd>
    800052e2:	87aa                	mv	a5,a0
    return -1;
    800052e4:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800052e6:	0007ca63          	bltz	a5,800052fa <sys_write+0x40>
  return filewrite(f, p, n);
    800052ea:	fe442603          	lw	a2,-28(s0)
    800052ee:	fd843583          	ld	a1,-40(s0)
    800052f2:	fe843503          	ld	a0,-24(s0)
    800052f6:	d1aff0ef          	jal	80004810 <filewrite>
}
    800052fa:	70a2                	ld	ra,40(sp)
    800052fc:	7402                	ld	s0,32(sp)
    800052fe:	6145                	addi	sp,sp,48
    80005300:	8082                	ret

0000000080005302 <sys_close>:
{
    80005302:	1101                	addi	sp,sp,-32
    80005304:	ec06                	sd	ra,24(sp)
    80005306:	e822                	sd	s0,16(sp)
    80005308:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    8000530a:	fe040613          	addi	a2,s0,-32
    8000530e:	fec40593          	addi	a1,s0,-20
    80005312:	4501                	li	a0,0
    80005314:	d15ff0ef          	jal	80005028 <argfd>
    return -1;
    80005318:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    8000531a:	02054163          	bltz	a0,8000533c <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    8000531e:	e54fc0ef          	jal	80001972 <myproc>
    80005322:	fec42783          	lw	a5,-20(s0)
    80005326:	078e                	slli	a5,a5,0x3
    80005328:	0d078793          	addi	a5,a5,208
    8000532c:	953e                	add	a0,a0,a5
    8000532e:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80005332:	fe043503          	ld	a0,-32(s0)
    80005336:	9e8ff0ef          	jal	8000451e <fileclose>
  return 0;
    8000533a:	4781                	li	a5,0
}
    8000533c:	853e                	mv	a0,a5
    8000533e:	60e2                	ld	ra,24(sp)
    80005340:	6442                	ld	s0,16(sp)
    80005342:	6105                	addi	sp,sp,32
    80005344:	8082                	ret

0000000080005346 <sys_fstat>:
{
    80005346:	1101                	addi	sp,sp,-32
    80005348:	ec06                	sd	ra,24(sp)
    8000534a:	e822                	sd	s0,16(sp)
    8000534c:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    8000534e:	fe040593          	addi	a1,s0,-32
    80005352:	4505                	li	a0,1
    80005354:	ff2fd0ef          	jal	80002b46 <argaddr>
  if (argfd(0, 0, &f) < 0)
    80005358:	fe840613          	addi	a2,s0,-24
    8000535c:	4581                	li	a1,0
    8000535e:	4501                	li	a0,0
    80005360:	cc9ff0ef          	jal	80005028 <argfd>
    80005364:	87aa                	mv	a5,a0
    return -1;
    80005366:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005368:	0007c863          	bltz	a5,80005378 <sys_fstat+0x32>
  return filestat(f, st);
    8000536c:	fe043583          	ld	a1,-32(s0)
    80005370:	fe843503          	ld	a0,-24(s0)
    80005374:	a6cff0ef          	jal	800045e0 <filestat>
}
    80005378:	60e2                	ld	ra,24(sp)
    8000537a:	6442                	ld	s0,16(sp)
    8000537c:	6105                	addi	sp,sp,32
    8000537e:	8082                	ret

0000000080005380 <sys_link>:
{
    80005380:	7169                	addi	sp,sp,-304
    80005382:	f606                	sd	ra,296(sp)
    80005384:	f222                	sd	s0,288(sp)
    80005386:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005388:	08000613          	li	a2,128
    8000538c:	ed040593          	addi	a1,s0,-304
    80005390:	4501                	li	a0,0
    80005392:	fd0fd0ef          	jal	80002b62 <argstr>
    return -1;
    80005396:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005398:	10054163          	bltz	a0,8000549a <sys_link+0x11a>
    8000539c:	08000613          	li	a2,128
    800053a0:	f5040593          	addi	a1,s0,-176
    800053a4:	4505                	li	a0,1
    800053a6:	fbcfd0ef          	jal	80002b62 <argstr>
    return -1;
    800053aa:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800053ac:	0e054763          	bltz	a0,8000549a <sys_link+0x11a>
    800053b0:	ee26                	sd	s1,280(sp)
  begin_op();
    800053b2:	cb3fe0ef          	jal	80004064 <begin_op>
  if ((ip = namei(old)) == 0) {
    800053b6:	ed040513          	addi	a0,s0,-304
    800053ba:	acdfe0ef          	jal	80003e86 <namei>
    800053be:	84aa                	mv	s1,a0
    800053c0:	cd35                	beqz	a0,8000543c <sys_link+0xbc>
  ilock(ip);
    800053c2:	a2afe0ef          	jal	800035ec <ilock>
  if (ip->type == T_DIR) {
    800053c6:	04449703          	lh	a4,68(s1)
    800053ca:	4785                	li	a5,1
    800053cc:	06f70d63          	beq	a4,a5,80005446 <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    800053d0:	04a49783          	lh	a5,74(s1)
    800053d4:	6721                	lui	a4,0x8
    800053d6:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    800053d8:	06e78f63          	beq	a5,a4,80005456 <sys_link+0xd6>
    800053dc:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    800053de:	2785                	addiw	a5,a5,1
    800053e0:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800053e4:	8526                	mv	a0,s1
    800053e6:	952fe0ef          	jal	80003538 <iupdate>
  iunlock(ip);
    800053ea:	8526                	mv	a0,s1
    800053ec:	aaefe0ef          	jal	8000369a <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    800053f0:	fd040593          	addi	a1,s0,-48
    800053f4:	f5040513          	addi	a0,s0,-176
    800053f8:	aa9fe0ef          	jal	80003ea0 <nameiparent>
    800053fc:	892a                	mv	s2,a0
    800053fe:	c93d                	beqz	a0,80005474 <sys_link+0xf4>
  ilock(dp);
    80005400:	9ecfe0ef          	jal	800035ec <ilock>
  if (dp->nlink == 0) {
    80005404:	04a91783          	lh	a5,74(s2)
    80005408:	cfb9                	beqz	a5,80005466 <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    8000540a:	854a                	mv	a0,s2
    8000540c:	00092703          	lw	a4,0(s2)
    80005410:	409c                	lw	a5,0(s1)
    80005412:	04f71e63          	bne	a4,a5,8000546e <sys_link+0xee>
    80005416:	40d0                	lw	a2,4(s1)
    80005418:	fd040593          	addi	a1,s0,-48
    8000541c:	9c1fe0ef          	jal	80003ddc <dirlink>
    80005420:	04054763          	bltz	a0,8000546e <sys_link+0xee>
  iunlockput(dp);
    80005424:	854a                	mv	a0,s2
    80005426:	c1afe0ef          	jal	80003840 <iunlockput>
  iput(ip);
    8000542a:	8526                	mv	a0,s1
    8000542c:	b42fe0ef          	jal	8000376e <iput>
  end_op();
    80005430:	cc1fe0ef          	jal	800040f0 <end_op>
  return 0;
    80005434:	4781                	li	a5,0
    80005436:	64f2                	ld	s1,280(sp)
    80005438:	6952                	ld	s2,272(sp)
    8000543a:	a085                	j	8000549a <sys_link+0x11a>
    end_op();
    8000543c:	cb5fe0ef          	jal	800040f0 <end_op>
    return -1;
    80005440:	57fd                	li	a5,-1
    80005442:	64f2                	ld	s1,280(sp)
    80005444:	a899                	j	8000549a <sys_link+0x11a>
    iunlockput(ip);
    80005446:	8526                	mv	a0,s1
    80005448:	bf8fe0ef          	jal	80003840 <iunlockput>
    end_op();
    8000544c:	ca5fe0ef          	jal	800040f0 <end_op>
    return -1;
    80005450:	57fd                	li	a5,-1
    80005452:	64f2                	ld	s1,280(sp)
    80005454:	a099                	j	8000549a <sys_link+0x11a>
    iunlockput(ip);
    80005456:	8526                	mv	a0,s1
    80005458:	be8fe0ef          	jal	80003840 <iunlockput>
    end_op();
    8000545c:	c95fe0ef          	jal	800040f0 <end_op>
    return -1;
    80005460:	57fd                	li	a5,-1
    80005462:	64f2                	ld	s1,280(sp)
    80005464:	a81d                	j	8000549a <sys_link+0x11a>
    iunlockput(dp);
    80005466:	854a                	mv	a0,s2
    80005468:	bd8fe0ef          	jal	80003840 <iunlockput>
    goto bad;
    8000546c:	a021                	j	80005474 <sys_link+0xf4>
    iunlockput(dp);
    8000546e:	854a                	mv	a0,s2
    80005470:	bd0fe0ef          	jal	80003840 <iunlockput>
  ilock(ip);
    80005474:	8526                	mv	a0,s1
    80005476:	976fe0ef          	jal	800035ec <ilock>
  ip->nlink--;
    8000547a:	04a4d783          	lhu	a5,74(s1)
    8000547e:	37fd                	addiw	a5,a5,-1
    80005480:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005484:	8526                	mv	a0,s1
    80005486:	8b2fe0ef          	jal	80003538 <iupdate>
  iunlockput(ip);
    8000548a:	8526                	mv	a0,s1
    8000548c:	bb4fe0ef          	jal	80003840 <iunlockput>
  end_op();
    80005490:	c61fe0ef          	jal	800040f0 <end_op>
  return -1;
    80005494:	57fd                	li	a5,-1
    80005496:	64f2                	ld	s1,280(sp)
    80005498:	6952                	ld	s2,272(sp)
}
    8000549a:	853e                	mv	a0,a5
    8000549c:	70b2                	ld	ra,296(sp)
    8000549e:	7412                	ld	s0,288(sp)
    800054a0:	6155                	addi	sp,sp,304
    800054a2:	8082                	ret

00000000800054a4 <sys_unlink>:
{
    800054a4:	7151                	addi	sp,sp,-240
    800054a6:	f586                	sd	ra,232(sp)
    800054a8:	f1a2                	sd	s0,224(sp)
    800054aa:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    800054ac:	08000613          	li	a2,128
    800054b0:	f3040593          	addi	a1,s0,-208
    800054b4:	4501                	li	a0,0
    800054b6:	eacfd0ef          	jal	80002b62 <argstr>
    800054ba:	14054d63          	bltz	a0,80005614 <sys_unlink+0x170>
    800054be:	eda6                	sd	s1,216(sp)
  begin_op();
    800054c0:	ba5fe0ef          	jal	80004064 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    800054c4:	fb040593          	addi	a1,s0,-80
    800054c8:	f3040513          	addi	a0,s0,-208
    800054cc:	9d5fe0ef          	jal	80003ea0 <nameiparent>
    800054d0:	84aa                	mv	s1,a0
    800054d2:	c955                	beqz	a0,80005586 <sys_unlink+0xe2>
  ilock(dp);
    800054d4:	918fe0ef          	jal	800035ec <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800054d8:	00003597          	auipc	a1,0x3
    800054dc:	11058593          	addi	a1,a1,272 # 800085e8 <etext+0x5e8>
    800054e0:	fb040513          	addi	a0,s0,-80
    800054e4:	edafe0ef          	jal	80003bbe <namecmp>
    800054e8:	10050b63          	beqz	a0,800055fe <sys_unlink+0x15a>
    800054ec:	00003597          	auipc	a1,0x3
    800054f0:	10458593          	addi	a1,a1,260 # 800085f0 <etext+0x5f0>
    800054f4:	fb040513          	addi	a0,s0,-80
    800054f8:	ec6fe0ef          	jal	80003bbe <namecmp>
    800054fc:	10050163          	beqz	a0,800055fe <sys_unlink+0x15a>
    80005500:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    80005502:	f2c40613          	addi	a2,s0,-212
    80005506:	fb040593          	addi	a1,s0,-80
    8000550a:	8526                	mv	a0,s1
    8000550c:	ec8fe0ef          	jal	80003bd4 <dirlookup>
    80005510:	892a                	mv	s2,a0
    80005512:	0e050563          	beqz	a0,800055fc <sys_unlink+0x158>
    80005516:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    80005518:	8d4fe0ef          	jal	800035ec <ilock>
  if (ip->nlink < 1)
    8000551c:	04a91783          	lh	a5,74(s2)
    80005520:	06f05863          	blez	a5,80005590 <sys_unlink+0xec>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    80005524:	04491703          	lh	a4,68(s2)
    80005528:	4785                	li	a5,1
    8000552a:	06f70963          	beq	a4,a5,8000559c <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    8000552e:	fc040993          	addi	s3,s0,-64
    80005532:	4641                	li	a2,16
    80005534:	4581                	li	a1,0
    80005536:	854e                	mv	a0,s3
    80005538:	fd2fb0ef          	jal	80000d0a <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000553c:	4741                	li	a4,16
    8000553e:	f2c42683          	lw	a3,-212(s0)
    80005542:	864e                	mv	a2,s3
    80005544:	4581                	li	a1,0
    80005546:	8526                	mv	a0,s1
    80005548:	d70fe0ef          	jal	80003ab8 <writei>
    8000554c:	47c1                	li	a5,16
    8000554e:	08f51863          	bne	a0,a5,800055de <sys_unlink+0x13a>
  if (ip->type == T_DIR) {
    80005552:	04491703          	lh	a4,68(s2)
    80005556:	4785                	li	a5,1
    80005558:	08f70963          	beq	a4,a5,800055ea <sys_unlink+0x146>
  iunlockput(dp);
    8000555c:	8526                	mv	a0,s1
    8000555e:	ae2fe0ef          	jal	80003840 <iunlockput>
  ip->nlink--;
    80005562:	04a95783          	lhu	a5,74(s2)
    80005566:	37fd                	addiw	a5,a5,-1
    80005568:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    8000556c:	854a                	mv	a0,s2
    8000556e:	fcbfd0ef          	jal	80003538 <iupdate>
  iunlockput(ip);
    80005572:	854a                	mv	a0,s2
    80005574:	accfe0ef          	jal	80003840 <iunlockput>
  end_op();
    80005578:	b79fe0ef          	jal	800040f0 <end_op>
  return 0;
    8000557c:	4501                	li	a0,0
    8000557e:	64ee                	ld	s1,216(sp)
    80005580:	694e                	ld	s2,208(sp)
    80005582:	69ae                	ld	s3,200(sp)
    80005584:	a061                	j	8000560c <sys_unlink+0x168>
    end_op();
    80005586:	b6bfe0ef          	jal	800040f0 <end_op>
    return -1;
    8000558a:	557d                	li	a0,-1
    8000558c:	64ee                	ld	s1,216(sp)
    8000558e:	a8bd                	j	8000560c <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    80005590:	00003517          	auipc	a0,0x3
    80005594:	06850513          	addi	a0,a0,104 # 800085f8 <etext+0x5f8>
    80005598:	abefb0ef          	jal	80000856 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    8000559c:	04c92703          	lw	a4,76(s2)
    800055a0:	02000793          	li	a5,32
    800055a4:	f8e7f5e3          	bgeu	a5,a4,8000552e <sys_unlink+0x8a>
    800055a8:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800055aa:	4741                	li	a4,16
    800055ac:	86ce                	mv	a3,s3
    800055ae:	f1840613          	addi	a2,s0,-232
    800055b2:	4581                	li	a1,0
    800055b4:	854a                	mv	a0,s2
    800055b6:	c10fe0ef          	jal	800039c6 <readi>
    800055ba:	47c1                	li	a5,16
    800055bc:	00f51b63          	bne	a0,a5,800055d2 <sys_unlink+0x12e>
    if (de.inum != 0)
    800055c0:	f1845783          	lhu	a5,-232(s0)
    800055c4:	ebb1                	bnez	a5,80005618 <sys_unlink+0x174>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800055c6:	29c1                	addiw	s3,s3,16
    800055c8:	04c92783          	lw	a5,76(s2)
    800055cc:	fcf9efe3          	bltu	s3,a5,800055aa <sys_unlink+0x106>
    800055d0:	bfb9                	j	8000552e <sys_unlink+0x8a>
      panic("isdirempty: readi");
    800055d2:	00003517          	auipc	a0,0x3
    800055d6:	03e50513          	addi	a0,a0,62 # 80008610 <etext+0x610>
    800055da:	a7cfb0ef          	jal	80000856 <panic>
    panic("unlink: writei");
    800055de:	00003517          	auipc	a0,0x3
    800055e2:	04a50513          	addi	a0,a0,74 # 80008628 <etext+0x628>
    800055e6:	a70fb0ef          	jal	80000856 <panic>
    dp->nlink--;
    800055ea:	04a4d783          	lhu	a5,74(s1)
    800055ee:	37fd                	addiw	a5,a5,-1
    800055f0:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800055f4:	8526                	mv	a0,s1
    800055f6:	f43fd0ef          	jal	80003538 <iupdate>
    800055fa:	b78d                	j	8000555c <sys_unlink+0xb8>
    800055fc:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800055fe:	8526                	mv	a0,s1
    80005600:	a40fe0ef          	jal	80003840 <iunlockput>
  end_op();
    80005604:	aedfe0ef          	jal	800040f0 <end_op>
  return -1;
    80005608:	557d                	li	a0,-1
    8000560a:	64ee                	ld	s1,216(sp)
}
    8000560c:	70ae                	ld	ra,232(sp)
    8000560e:	740e                	ld	s0,224(sp)
    80005610:	616d                	addi	sp,sp,240
    80005612:	8082                	ret
    return -1;
    80005614:	557d                	li	a0,-1
    80005616:	bfdd                	j	8000560c <sys_unlink+0x168>
    iunlockput(ip);
    80005618:	854a                	mv	a0,s2
    8000561a:	a26fe0ef          	jal	80003840 <iunlockput>
    goto bad;
    8000561e:	694e                	ld	s2,208(sp)
    80005620:	69ae                	ld	s3,200(sp)
    80005622:	bff1                	j	800055fe <sys_unlink+0x15a>

0000000080005624 <sys_open>:

uint64
sys_open(void)
{
    80005624:	7131                	addi	sp,sp,-192
    80005626:	fd06                	sd	ra,184(sp)
    80005628:	f922                	sd	s0,176(sp)
    8000562a:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    8000562c:	f4c40593          	addi	a1,s0,-180
    80005630:	4505                	li	a0,1
    80005632:	cf8fd0ef          	jal	80002b2a <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005636:	08000613          	li	a2,128
    8000563a:	f5040593          	addi	a1,s0,-176
    8000563e:	4501                	li	a0,0
    80005640:	d22fd0ef          	jal	80002b62 <argstr>
    80005644:	87aa                	mv	a5,a0
    return -1;
    80005646:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80005648:	0a07c363          	bltz	a5,800056ee <sys_open+0xca>
    8000564c:	f526                	sd	s1,168(sp)

  begin_op();
    8000564e:	a17fe0ef          	jal	80004064 <begin_op>

  if (omode & O_CREATE) {
    80005652:	f4c42783          	lw	a5,-180(s0)
    80005656:	2007f793          	andi	a5,a5,512
    8000565a:	c3dd                	beqz	a5,80005700 <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    8000565c:	4681                	li	a3,0
    8000565e:	4601                	li	a2,0
    80005660:	4589                	li	a1,2
    80005662:	f5040513          	addi	a0,s0,-176
    80005666:	a5dff0ef          	jal	800050c2 <create>
    8000566a:	84aa                	mv	s1,a0
    if (ip == 0) {
    8000566c:	c549                	beqz	a0,800056f6 <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    8000566e:	04449703          	lh	a4,68(s1)
    80005672:	478d                	li	a5,3
    80005674:	00f71763          	bne	a4,a5,80005682 <sys_open+0x5e>
    80005678:	0464d703          	lhu	a4,70(s1)
    8000567c:	47a5                	li	a5,9
    8000567e:	0ae7ee63          	bltu	a5,a4,8000573a <sys_open+0x116>
    80005682:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    80005684:	df7fe0ef          	jal	8000447a <filealloc>
    80005688:	892a                	mv	s2,a0
    8000568a:	c561                	beqz	a0,80005752 <sys_open+0x12e>
    8000568c:	ed4e                	sd	s3,152(sp)
    8000568e:	9f5ff0ef          	jal	80005082 <fdalloc>
    80005692:	89aa                	mv	s3,a0
    80005694:	0a054b63          	bltz	a0,8000574a <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80005698:	04449703          	lh	a4,68(s1)
    8000569c:	478d                	li	a5,3
    8000569e:	0cf70363          	beq	a4,a5,80005764 <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    800056a2:	4789                	li	a5,2
    800056a4:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    800056a8:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    800056ac:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    800056b0:	f4c42783          	lw	a5,-180(s0)
    800056b4:	0017f713          	andi	a4,a5,1
    800056b8:	00174713          	xori	a4,a4,1
    800056bc:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800056c0:	0037f713          	andi	a4,a5,3
    800056c4:	00e03733          	snez	a4,a4
    800056c8:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    800056cc:	4007f793          	andi	a5,a5,1024
    800056d0:	c791                	beqz	a5,800056dc <sys_open+0xb8>
    800056d2:	04449703          	lh	a4,68(s1)
    800056d6:	4789                	li	a5,2
    800056d8:	08f70d63          	beq	a4,a5,80005772 <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    800056dc:	8526                	mv	a0,s1
    800056de:	fbdfd0ef          	jal	8000369a <iunlock>
  end_op();
    800056e2:	a0ffe0ef          	jal	800040f0 <end_op>

  return fd;
    800056e6:	854e                	mv	a0,s3
    800056e8:	74aa                	ld	s1,168(sp)
    800056ea:	790a                	ld	s2,160(sp)
    800056ec:	69ea                	ld	s3,152(sp)
}
    800056ee:	70ea                	ld	ra,184(sp)
    800056f0:	744a                	ld	s0,176(sp)
    800056f2:	6129                	addi	sp,sp,192
    800056f4:	8082                	ret
      end_op();
    800056f6:	9fbfe0ef          	jal	800040f0 <end_op>
      return -1;
    800056fa:	557d                	li	a0,-1
    800056fc:	74aa                	ld	s1,168(sp)
    800056fe:	bfc5                	j	800056ee <sys_open+0xca>
    if ((ip = namei(path)) == 0) {
    80005700:	f5040513          	addi	a0,s0,-176
    80005704:	f82fe0ef          	jal	80003e86 <namei>
    80005708:	84aa                	mv	s1,a0
    8000570a:	c11d                	beqz	a0,80005730 <sys_open+0x10c>
    ilock(ip);
    8000570c:	ee1fd0ef          	jal	800035ec <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005710:	04449703          	lh	a4,68(s1)
    80005714:	4785                	li	a5,1
    80005716:	f4f71ce3          	bne	a4,a5,8000566e <sys_open+0x4a>
    8000571a:	f4c42783          	lw	a5,-180(s0)
    8000571e:	d3b5                	beqz	a5,80005682 <sys_open+0x5e>
      iunlockput(ip);
    80005720:	8526                	mv	a0,s1
    80005722:	91efe0ef          	jal	80003840 <iunlockput>
      end_op();
    80005726:	9cbfe0ef          	jal	800040f0 <end_op>
      return -1;
    8000572a:	557d                	li	a0,-1
    8000572c:	74aa                	ld	s1,168(sp)
    8000572e:	b7c1                	j	800056ee <sys_open+0xca>
      end_op();
    80005730:	9c1fe0ef          	jal	800040f0 <end_op>
      return -1;
    80005734:	557d                	li	a0,-1
    80005736:	74aa                	ld	s1,168(sp)
    80005738:	bf5d                	j	800056ee <sys_open+0xca>
    iunlockput(ip);
    8000573a:	8526                	mv	a0,s1
    8000573c:	904fe0ef          	jal	80003840 <iunlockput>
    end_op();
    80005740:	9b1fe0ef          	jal	800040f0 <end_op>
    return -1;
    80005744:	557d                	li	a0,-1
    80005746:	74aa                	ld	s1,168(sp)
    80005748:	b75d                	j	800056ee <sys_open+0xca>
      fileclose(f);
    8000574a:	854a                	mv	a0,s2
    8000574c:	dd3fe0ef          	jal	8000451e <fileclose>
    80005750:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80005752:	8526                	mv	a0,s1
    80005754:	8ecfe0ef          	jal	80003840 <iunlockput>
    end_op();
    80005758:	999fe0ef          	jal	800040f0 <end_op>
    return -1;
    8000575c:	557d                	li	a0,-1
    8000575e:	74aa                	ld	s1,168(sp)
    80005760:	790a                	ld	s2,160(sp)
    80005762:	b771                	j	800056ee <sys_open+0xca>
    f->type = FD_DEVICE;
    80005764:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005768:	04649783          	lh	a5,70(s1)
    8000576c:	02f91223          	sh	a5,36(s2)
    80005770:	bf35                	j	800056ac <sys_open+0x88>
    itrunc(ip);
    80005772:	8526                	mv	a0,s1
    80005774:	f67fd0ef          	jal	800036da <itrunc>
    80005778:	b795                	j	800056dc <sys_open+0xb8>

000000008000577a <sys_mkdir>:

uint64
sys_mkdir(void)
{
    8000577a:	7175                	addi	sp,sp,-144
    8000577c:	e506                	sd	ra,136(sp)
    8000577e:	e122                	sd	s0,128(sp)
    80005780:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005782:	8e3fe0ef          	jal	80004064 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    80005786:	08000613          	li	a2,128
    8000578a:	f7040593          	addi	a1,s0,-144
    8000578e:	4501                	li	a0,0
    80005790:	bd2fd0ef          	jal	80002b62 <argstr>
    80005794:	02054363          	bltz	a0,800057ba <sys_mkdir+0x40>
    80005798:	4681                	li	a3,0
    8000579a:	4601                	li	a2,0
    8000579c:	4585                	li	a1,1
    8000579e:	f7040513          	addi	a0,s0,-144
    800057a2:	921ff0ef          	jal	800050c2 <create>
    800057a6:	c911                	beqz	a0,800057ba <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800057a8:	898fe0ef          	jal	80003840 <iunlockput>
  end_op();
    800057ac:	945fe0ef          	jal	800040f0 <end_op>
  return 0;
    800057b0:	4501                	li	a0,0
}
    800057b2:	60aa                	ld	ra,136(sp)
    800057b4:	640a                	ld	s0,128(sp)
    800057b6:	6149                	addi	sp,sp,144
    800057b8:	8082                	ret
    end_op();
    800057ba:	937fe0ef          	jal	800040f0 <end_op>
    return -1;
    800057be:	557d                	li	a0,-1
    800057c0:	bfcd                	j	800057b2 <sys_mkdir+0x38>

00000000800057c2 <sys_mknod>:

uint64
sys_mknod(void)
{
    800057c2:	7135                	addi	sp,sp,-160
    800057c4:	ed06                	sd	ra,152(sp)
    800057c6:	e922                	sd	s0,144(sp)
    800057c8:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800057ca:	89bfe0ef          	jal	80004064 <begin_op>
  argint(1, &major);
    800057ce:	f6c40593          	addi	a1,s0,-148
    800057d2:	4505                	li	a0,1
    800057d4:	b56fd0ef          	jal	80002b2a <argint>
  argint(2, &minor);
    800057d8:	f6840593          	addi	a1,s0,-152
    800057dc:	4509                	li	a0,2
    800057de:	b4cfd0ef          	jal	80002b2a <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800057e2:	08000613          	li	a2,128
    800057e6:	f7040593          	addi	a1,s0,-144
    800057ea:	4501                	li	a0,0
    800057ec:	b76fd0ef          	jal	80002b62 <argstr>
    800057f0:	02054563          	bltz	a0,8000581a <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    800057f4:	f6841683          	lh	a3,-152(s0)
    800057f8:	f6c41603          	lh	a2,-148(s0)
    800057fc:	458d                	li	a1,3
    800057fe:	f7040513          	addi	a0,s0,-144
    80005802:	8c1ff0ef          	jal	800050c2 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005806:	c911                	beqz	a0,8000581a <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005808:	838fe0ef          	jal	80003840 <iunlockput>
  end_op();
    8000580c:	8e5fe0ef          	jal	800040f0 <end_op>
  return 0;
    80005810:	4501                	li	a0,0
}
    80005812:	60ea                	ld	ra,152(sp)
    80005814:	644a                	ld	s0,144(sp)
    80005816:	610d                	addi	sp,sp,160
    80005818:	8082                	ret
    end_op();
    8000581a:	8d7fe0ef          	jal	800040f0 <end_op>
    return -1;
    8000581e:	557d                	li	a0,-1
    80005820:	bfcd                	j	80005812 <sys_mknod+0x50>

0000000080005822 <sys_chdir>:

uint64
sys_chdir(void)
{
    80005822:	7135                	addi	sp,sp,-160
    80005824:	ed06                	sd	ra,152(sp)
    80005826:	e922                	sd	s0,144(sp)
    80005828:	e14a                	sd	s2,128(sp)
    8000582a:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    8000582c:	946fc0ef          	jal	80001972 <myproc>
    80005830:	892a                	mv	s2,a0

  begin_op();
    80005832:	833fe0ef          	jal	80004064 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    80005836:	08000613          	li	a2,128
    8000583a:	f6040593          	addi	a1,s0,-160
    8000583e:	4501                	li	a0,0
    80005840:	b22fd0ef          	jal	80002b62 <argstr>
    80005844:	04054363          	bltz	a0,8000588a <sys_chdir+0x68>
    80005848:	e526                	sd	s1,136(sp)
    8000584a:	f6040513          	addi	a0,s0,-160
    8000584e:	e38fe0ef          	jal	80003e86 <namei>
    80005852:	84aa                	mv	s1,a0
    80005854:	c915                	beqz	a0,80005888 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005856:	d97fd0ef          	jal	800035ec <ilock>
  if (ip->type != T_DIR) {
    8000585a:	04449703          	lh	a4,68(s1)
    8000585e:	4785                	li	a5,1
    80005860:	02f71963          	bne	a4,a5,80005892 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005864:	8526                	mv	a0,s1
    80005866:	e35fd0ef          	jal	8000369a <iunlock>
  iput(p->cwd);
    8000586a:	15093503          	ld	a0,336(s2)
    8000586e:	f01fd0ef          	jal	8000376e <iput>
  end_op();
    80005872:	87ffe0ef          	jal	800040f0 <end_op>
  p->cwd = ip;
    80005876:	14993823          	sd	s1,336(s2)
  return 0;
    8000587a:	4501                	li	a0,0
    8000587c:	64aa                	ld	s1,136(sp)
}
    8000587e:	60ea                	ld	ra,152(sp)
    80005880:	644a                	ld	s0,144(sp)
    80005882:	690a                	ld	s2,128(sp)
    80005884:	610d                	addi	sp,sp,160
    80005886:	8082                	ret
    80005888:	64aa                	ld	s1,136(sp)
    end_op();
    8000588a:	867fe0ef          	jal	800040f0 <end_op>
    return -1;
    8000588e:	557d                	li	a0,-1
    80005890:	b7fd                	j	8000587e <sys_chdir+0x5c>
    iunlockput(ip);
    80005892:	8526                	mv	a0,s1
    80005894:	fadfd0ef          	jal	80003840 <iunlockput>
    end_op();
    80005898:	859fe0ef          	jal	800040f0 <end_op>
    return -1;
    8000589c:	557d                	li	a0,-1
    8000589e:	64aa                	ld	s1,136(sp)
    800058a0:	bff9                	j	8000587e <sys_chdir+0x5c>

00000000800058a2 <sys_exec>:

uint64
sys_exec(void)
{
    800058a2:	7105                	addi	sp,sp,-480
    800058a4:	ef86                	sd	ra,472(sp)
    800058a6:	eba2                	sd	s0,464(sp)
    800058a8:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    800058aa:	e2840593          	addi	a1,s0,-472
    800058ae:	4505                	li	a0,1
    800058b0:	a96fd0ef          	jal	80002b46 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    800058b4:	08000613          	li	a2,128
    800058b8:	f3040593          	addi	a1,s0,-208
    800058bc:	4501                	li	a0,0
    800058be:	aa4fd0ef          	jal	80002b62 <argstr>
    800058c2:	87aa                	mv	a5,a0
    return -1;
    800058c4:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    800058c6:	0e07c063          	bltz	a5,800059a6 <sys_exec+0x104>
    800058ca:	e7a6                	sd	s1,456(sp)
    800058cc:	e3ca                	sd	s2,448(sp)
    800058ce:	ff4e                	sd	s3,440(sp)
    800058d0:	fb52                	sd	s4,432(sp)
    800058d2:	f756                	sd	s5,424(sp)
    800058d4:	f35a                	sd	s6,416(sp)
    800058d6:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    800058d8:	e3040a13          	addi	s4,s0,-464
    800058dc:	10000613          	li	a2,256
    800058e0:	4581                	li	a1,0
    800058e2:	8552                	mv	a0,s4
    800058e4:	c26fb0ef          	jal	80000d0a <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    800058e8:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    800058ea:	89d2                	mv	s3,s4
    800058ec:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    800058ee:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    800058f2:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    800058f4:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    800058f8:	00391513          	slli	a0,s2,0x3
    800058fc:	85d6                	mv	a1,s5
    800058fe:	e2843783          	ld	a5,-472(s0)
    80005902:	953e                	add	a0,a0,a5
    80005904:	99afd0ef          	jal	80002a9e <fetchaddr>
    80005908:	02054663          	bltz	a0,80005934 <sys_exec+0x92>
    if (uarg == 0) {
    8000590c:	e2043783          	ld	a5,-480(s0)
    80005910:	c7a1                	beqz	a5,80005958 <sys_exec+0xb6>
    argv[i] = kalloc();
    80005912:	a5efb0ef          	jal	80000b70 <kalloc>
    80005916:	85aa                	mv	a1,a0
    80005918:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    8000591c:	cd01                	beqz	a0,80005934 <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000591e:	865a                	mv	a2,s6
    80005920:	e2043503          	ld	a0,-480(s0)
    80005924:	9c4fd0ef          	jal	80002ae8 <fetchstr>
    80005928:	00054663          	bltz	a0,80005934 <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    8000592c:	0905                	addi	s2,s2,1
    8000592e:	09a1                	addi	s3,s3,8
    80005930:	fd7914e3          	bne	s2,s7,800058f8 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005934:	100a0a13          	addi	s4,s4,256
    80005938:	6088                	ld	a0,0(s1)
    8000593a:	cd31                	beqz	a0,80005996 <sys_exec+0xf4>
    kfree(argv[i]);
    8000593c:	94cfb0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005940:	04a1                	addi	s1,s1,8
    80005942:	ff449be3          	bne	s1,s4,80005938 <sys_exec+0x96>
  return -1;
    80005946:	557d                	li	a0,-1
    80005948:	64be                	ld	s1,456(sp)
    8000594a:	691e                	ld	s2,448(sp)
    8000594c:	79fa                	ld	s3,440(sp)
    8000594e:	7a5a                	ld	s4,432(sp)
    80005950:	7aba                	ld	s5,424(sp)
    80005952:	7b1a                	ld	s6,416(sp)
    80005954:	6bfa                	ld	s7,408(sp)
    80005956:	a881                	j	800059a6 <sys_exec+0x104>
      argv[i] = 0;
    80005958:	0009079b          	sext.w	a5,s2
    8000595c:	e3040593          	addi	a1,s0,-464
    80005960:	078e                	slli	a5,a5,0x3
    80005962:	97ae                	add	a5,a5,a1
    80005964:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005968:	f3040513          	addi	a0,s0,-208
    8000596c:	b62ff0ef          	jal	80004cce <kexec>
    80005970:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005972:	100a0a13          	addi	s4,s4,256
    80005976:	6088                	ld	a0,0(s1)
    80005978:	c511                	beqz	a0,80005984 <sys_exec+0xe2>
    kfree(argv[i]);
    8000597a:	90efb0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000597e:	04a1                	addi	s1,s1,8
    80005980:	ff449be3          	bne	s1,s4,80005976 <sys_exec+0xd4>
  return ret;
    80005984:	854a                	mv	a0,s2
    80005986:	64be                	ld	s1,456(sp)
    80005988:	691e                	ld	s2,448(sp)
    8000598a:	79fa                	ld	s3,440(sp)
    8000598c:	7a5a                	ld	s4,432(sp)
    8000598e:	7aba                	ld	s5,424(sp)
    80005990:	7b1a                	ld	s6,416(sp)
    80005992:	6bfa                	ld	s7,408(sp)
    80005994:	a809                	j	800059a6 <sys_exec+0x104>
  return -1;
    80005996:	557d                	li	a0,-1
    80005998:	64be                	ld	s1,456(sp)
    8000599a:	691e                	ld	s2,448(sp)
    8000599c:	79fa                	ld	s3,440(sp)
    8000599e:	7a5a                	ld	s4,432(sp)
    800059a0:	7aba                	ld	s5,424(sp)
    800059a2:	7b1a                	ld	s6,416(sp)
    800059a4:	6bfa                	ld	s7,408(sp)
}
    800059a6:	60fe                	ld	ra,472(sp)
    800059a8:	645e                	ld	s0,464(sp)
    800059aa:	613d                	addi	sp,sp,480
    800059ac:	8082                	ret

00000000800059ae <sys_pipe>:

uint64
sys_pipe(void)
{
    800059ae:	7139                	addi	sp,sp,-64
    800059b0:	fc06                	sd	ra,56(sp)
    800059b2:	f822                	sd	s0,48(sp)
    800059b4:	f426                	sd	s1,40(sp)
    800059b6:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    800059b8:	fbbfb0ef          	jal	80001972 <myproc>
    800059bc:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    800059be:	fd840593          	addi	a1,s0,-40
    800059c2:	4501                	li	a0,0
    800059c4:	982fd0ef          	jal	80002b46 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    800059c8:	fc840593          	addi	a1,s0,-56
    800059cc:	fd040513          	addi	a0,s0,-48
    800059d0:	f7ffe0ef          	jal	8000494e <pipealloc>
    return -1;
    800059d4:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    800059d6:	0a054963          	bltz	a0,80005a88 <sys_pipe+0xda>
  fd0 = -1;
    800059da:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    800059de:	fd043503          	ld	a0,-48(s0)
    800059e2:	ea0ff0ef          	jal	80005082 <fdalloc>
    800059e6:	fca42223          	sw	a0,-60(s0)
    800059ea:	08054663          	bltz	a0,80005a76 <sys_pipe+0xc8>
    800059ee:	fc843503          	ld	a0,-56(s0)
    800059f2:	e90ff0ef          	jal	80005082 <fdalloc>
    800059f6:	fca42023          	sw	a0,-64(s0)
    800059fa:	06054463          	bltz	a0,80005a62 <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    800059fe:	4711                	li	a4,4
    80005a00:	fc440693          	addi	a3,s0,-60
    80005a04:	fd843603          	ld	a2,-40(s0)
    80005a08:	64ac                	ld	a1,72(s1)
    80005a0a:	68a8                	ld	a0,80(s1)
    80005a0c:	ba1fb0ef          	jal	800015ac <copyout>
    80005a10:	00054f63          	bltz	a0,80005a2e <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80005a14:	4711                	li	a4,4
    80005a16:	fc040693          	addi	a3,s0,-64
    80005a1a:	fd843603          	ld	a2,-40(s0)
    80005a1e:	963a                	add	a2,a2,a4
    80005a20:	64ac                	ld	a1,72(s1)
    80005a22:	68a8                	ld	a0,80(s1)
    80005a24:	b89fb0ef          	jal	800015ac <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005a28:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005a2a:	04055f63          	bgez	a0,80005a88 <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    80005a2e:	fc442783          	lw	a5,-60(s0)
    80005a32:	078e                	slli	a5,a5,0x3
    80005a34:	0d078793          	addi	a5,a5,208
    80005a38:	97a6                	add	a5,a5,s1
    80005a3a:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005a3e:	fc042783          	lw	a5,-64(s0)
    80005a42:	078e                	slli	a5,a5,0x3
    80005a44:	0d078793          	addi	a5,a5,208
    80005a48:	94be                	add	s1,s1,a5
    80005a4a:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005a4e:	fd043503          	ld	a0,-48(s0)
    80005a52:	acdfe0ef          	jal	8000451e <fileclose>
    fileclose(wf);
    80005a56:	fc843503          	ld	a0,-56(s0)
    80005a5a:	ac5fe0ef          	jal	8000451e <fileclose>
    return -1;
    80005a5e:	57fd                	li	a5,-1
    80005a60:	a025                	j	80005a88 <sys_pipe+0xda>
    if (fd0 >= 0)
    80005a62:	fc442783          	lw	a5,-60(s0)
    80005a66:	0007c863          	bltz	a5,80005a76 <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80005a6a:	078e                	slli	a5,a5,0x3
    80005a6c:	0d078793          	addi	a5,a5,208
    80005a70:	97a6                	add	a5,a5,s1
    80005a72:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005a76:	fd043503          	ld	a0,-48(s0)
    80005a7a:	aa5fe0ef          	jal	8000451e <fileclose>
    fileclose(wf);
    80005a7e:	fc843503          	ld	a0,-56(s0)
    80005a82:	a9dfe0ef          	jal	8000451e <fileclose>
    return -1;
    80005a86:	57fd                	li	a5,-1
}
    80005a88:	853e                	mv	a0,a5
    80005a8a:	70e2                	ld	ra,56(sp)
    80005a8c:	7442                	ld	s0,48(sp)
    80005a8e:	74a2                	ld	s1,40(sp)
    80005a90:	6121                	addi	sp,sp,64
    80005a92:	8082                	ret

0000000080005a94 <sys_fdinfo>:

/* MODULE 3: File Descriptor Info */
uint64
sys_fdinfo(void)
{
    80005a94:	7179                	addi	sp,sp,-48
    80005a96:	f406                	sd	ra,40(sp)
    80005a98:	f022                	sd	s0,32(sp)
    80005a9a:	1800                	addi	s0,sp,48
  int fd;
  struct file *f;
  uint64 info_addr;

  argaddr(1, &info_addr);
    80005a9c:	fd840593          	addi	a1,s0,-40
    80005aa0:	4505                	li	a0,1
    80005aa2:	8a4fd0ef          	jal	80002b46 <argaddr>
  if (info_addr == 0 || info_addr >= MAXVA)
    80005aa6:	fd843703          	ld	a4,-40(s0)
    80005aaa:	177d                	addi	a4,a4,-1
    80005aac:	f80007b7          	lui	a5,0xf8000
    80005ab0:	83e9                	srli	a5,a5,0x1a
    return -1;
    80005ab2:	557d                	li	a0,-1
  if (info_addr == 0 || info_addr >= MAXVA)
    80005ab4:	02e7e363          	bltu	a5,a4,80005ada <sys_fdinfo+0x46>

  if (argfd(0, &fd, &f) < 0)
    80005ab8:	fe040613          	addi	a2,s0,-32
    80005abc:	fec40593          	addi	a1,s0,-20
    80005ac0:	4501                	li	a0,0
    80005ac2:	d66ff0ef          	jal	80005028 <argfd>
    80005ac6:	87aa                	mv	a5,a0
    return -1;
    80005ac8:	557d                	li	a0,-1
  if (argfd(0, &fd, &f) < 0)
    80005aca:	0007c863          	bltz	a5,80005ada <sys_fdinfo+0x46>

  return fileinfo(f, info_addr);
    80005ace:	fd843583          	ld	a1,-40(s0)
    80005ad2:	fe043503          	ld	a0,-32(s0)
    80005ad6:	b7bfe0ef          	jal	80004650 <fileinfo>
}
    80005ada:	70a2                	ld	ra,40(sp)
    80005adc:	7402                	ld	s0,32(sp)
    80005ade:	6145                	addi	sp,sp,48
    80005ae0:	8082                	ret
	...

0000000080005af0 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005af0:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005af2:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005af4:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005af6:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005af8:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80005afa:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80005afc:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005afe:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005b00:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005b02:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005b04:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005b06:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005b08:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80005b0a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80005b0c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005b0e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005b10:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005b12:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005b14:	e99fc0ef          	jal	800029ac <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005b18:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80005b1a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80005b1c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005b1e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005b20:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005b22:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005b24:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005b26:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005b28:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80005b2a:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80005b2c:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005b2e:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005b30:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005b32:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005b34:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005b36:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005b38:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80005b3a:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80005b3c:	10200073          	sret
    80005b40:	0001                	nop
    80005b42:	00000013          	nop
    80005b46:	00000013          	nop
    80005b4a:	00000013          	nop

0000000080005b4e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005b4e:	1141                	addi	sp,sp,-16
    80005b50:	e406                	sd	ra,8(sp)
    80005b52:	e022                	sd	s0,0(sp)
    80005b54:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005b56:	0c000737          	lui	a4,0xc000
    80005b5a:	4785                	li	a5,1
    80005b5c:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80005b5e:	c35c                	sw	a5,4(a4)
}
    80005b60:	60a2                	ld	ra,8(sp)
    80005b62:	6402                	ld	s0,0(sp)
    80005b64:	0141                	addi	sp,sp,16
    80005b66:	8082                	ret

0000000080005b68 <plicinithart>:

void
plicinithart(void)
{
    80005b68:	1141                	addi	sp,sp,-16
    80005b6a:	e406                	sd	ra,8(sp)
    80005b6c:	e022                	sd	s0,0(sp)
    80005b6e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005b70:	dcffb0ef          	jal	8000193e <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80005b74:	0085179b          	slliw	a5,a0,0x8
    80005b78:	0c002737          	lui	a4,0xc002
    80005b7c:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005b80:	97ba                	add	a5,a5,a4
    80005b82:	40200713          	li	a4,1026
    80005b86:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005b88:	00d5151b          	slliw	a0,a0,0xd
    80005b8c:	0c2017b7          	lui	a5,0xc201
    80005b90:	953e                	add	a0,a0,a5
    80005b92:	00052023          	sw	zero,0(a0)
}
    80005b96:	60a2                	ld	ra,8(sp)
    80005b98:	6402                	ld	s0,0(sp)
    80005b9a:	0141                	addi	sp,sp,16
    80005b9c:	8082                	ret

0000000080005b9e <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005b9e:	1141                	addi	sp,sp,-16
    80005ba0:	e406                	sd	ra,8(sp)
    80005ba2:	e022                	sd	s0,0(sp)
    80005ba4:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005ba6:	d99fb0ef          	jal	8000193e <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    80005baa:	00d5151b          	slliw	a0,a0,0xd
    80005bae:	0c2017b7          	lui	a5,0xc201
    80005bb2:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005bb4:	953e                	add	a0,a0,a5
    80005bb6:	4108                	lw	a0,0(a0)
  return irq;
}
    80005bb8:	60a2                	ld	ra,8(sp)
    80005bba:	6402                	ld	s0,0(sp)
    80005bbc:	0141                	addi	sp,sp,16
    80005bbe:	8082                	ret

0000000080005bc0 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005bc0:	1101                	addi	sp,sp,-32
    80005bc2:	ec06                	sd	ra,24(sp)
    80005bc4:	e822                	sd	s0,16(sp)
    80005bc6:	e426                	sd	s1,8(sp)
    80005bc8:	1000                	addi	s0,sp,32
    80005bca:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005bcc:	d73fb0ef          	jal	8000193e <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005bd0:	00d5179b          	slliw	a5,a0,0xd
    80005bd4:	0c201737          	lui	a4,0xc201
    80005bd8:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    80005bda:	97ba                	add	a5,a5,a4
    80005bdc:	c384                	sw	s1,0(a5)
}
    80005bde:	60e2                	ld	ra,24(sp)
    80005be0:	6442                	ld	s0,16(sp)
    80005be2:	64a2                	ld	s1,8(sp)
    80005be4:	6105                	addi	sp,sp,32
    80005be6:	8082                	ret

0000000080005be8 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005be8:	1141                	addi	sp,sp,-16
    80005bea:	e406                	sd	ra,8(sp)
    80005bec:	e022                	sd	s0,0(sp)
    80005bee:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005bf0:	479d                	li	a5,7
    80005bf2:	04a7ca63          	blt	a5,a0,80005c46 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005bf6:	00020797          	auipc	a5,0x20
    80005bfa:	e4278793          	addi	a5,a5,-446 # 80025a38 <disk>
    80005bfe:	97aa                	add	a5,a5,a0
    80005c00:	0187c783          	lbu	a5,24(a5)
    80005c04:	e7b9                	bnez	a5,80005c52 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005c06:	00451693          	slli	a3,a0,0x4
    80005c0a:	00020797          	auipc	a5,0x20
    80005c0e:	e2e78793          	addi	a5,a5,-466 # 80025a38 <disk>
    80005c12:	6398                	ld	a4,0(a5)
    80005c14:	9736                	add	a4,a4,a3
    80005c16:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005c1a:	6398                	ld	a4,0(a5)
    80005c1c:	9736                	add	a4,a4,a3
    80005c1e:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005c22:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005c26:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005c2a:	97aa                	add	a5,a5,a0
    80005c2c:	4705                	li	a4,1
    80005c2e:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005c32:	00020517          	auipc	a0,0x20
    80005c36:	e1e50513          	addi	a0,a0,-482 # 80025a50 <disk+0x18>
    80005c3a:	c0efc0ef          	jal	80002048 <wakeup>
}
    80005c3e:	60a2                	ld	ra,8(sp)
    80005c40:	6402                	ld	s0,0(sp)
    80005c42:	0141                	addi	sp,sp,16
    80005c44:	8082                	ret
    panic("free_desc 1");
    80005c46:	00003517          	auipc	a0,0x3
    80005c4a:	9f250513          	addi	a0,a0,-1550 # 80008638 <etext+0x638>
    80005c4e:	c09fa0ef          	jal	80000856 <panic>
    panic("free_desc 2");
    80005c52:	00003517          	auipc	a0,0x3
    80005c56:	9f650513          	addi	a0,a0,-1546 # 80008648 <etext+0x648>
    80005c5a:	bfdfa0ef          	jal	80000856 <panic>

0000000080005c5e <virtio_disk_init>:
{
    80005c5e:	1101                	addi	sp,sp,-32
    80005c60:	ec06                	sd	ra,24(sp)
    80005c62:	e822                	sd	s0,16(sp)
    80005c64:	e426                	sd	s1,8(sp)
    80005c66:	e04a                	sd	s2,0(sp)
    80005c68:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005c6a:	00003597          	auipc	a1,0x3
    80005c6e:	9ee58593          	addi	a1,a1,-1554 # 80008658 <etext+0x658>
    80005c72:	00020517          	auipc	a0,0x20
    80005c76:	eee50513          	addi	a0,a0,-274 # 80025b60 <disk+0x128>
    80005c7a:	f51fa0ef          	jal	80000bca <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005c7e:	100017b7          	lui	a5,0x10001
    80005c82:	4398                	lw	a4,0(a5)
    80005c84:	2701                	sext.w	a4,a4
    80005c86:	747277b7          	lui	a5,0x74727
    80005c8a:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005c8e:	14f71863          	bne	a4,a5,80005dde <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005c92:	100017b7          	lui	a5,0x10001
    80005c96:	43dc                	lw	a5,4(a5)
    80005c98:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005c9a:	4709                	li	a4,2
    80005c9c:	14e79163          	bne	a5,a4,80005dde <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005ca0:	100017b7          	lui	a5,0x10001
    80005ca4:	479c                	lw	a5,8(a5)
    80005ca6:	2781                	sext.w	a5,a5
    80005ca8:	12e79b63          	bne	a5,a4,80005dde <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005cac:	100017b7          	lui	a5,0x10001
    80005cb0:	47d8                	lw	a4,12(a5)
    80005cb2:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005cb4:	554d47b7          	lui	a5,0x554d4
    80005cb8:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005cbc:	12f71163          	bne	a4,a5,80005dde <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005cc0:	100017b7          	lui	a5,0x10001
    80005cc4:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005cc8:	4705                	li	a4,1
    80005cca:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005ccc:	470d                	li	a4,3
    80005cce:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005cd0:	10001737          	lui	a4,0x10001
    80005cd4:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005cd6:	c7ffe6b7          	lui	a3,0xc7ffe
    80005cda:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fd7717>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005cde:	8f75                	and	a4,a4,a3
    80005ce0:	100016b7          	lui	a3,0x10001
    80005ce4:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005ce6:	472d                	li	a4,11
    80005ce8:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005cea:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005cee:	439c                	lw	a5,0(a5)
    80005cf0:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005cf4:	8ba1                	andi	a5,a5,8
    80005cf6:	0e078a63          	beqz	a5,80005dea <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005cfa:	100017b7          	lui	a5,0x10001
    80005cfe:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005d02:	43fc                	lw	a5,68(a5)
    80005d04:	2781                	sext.w	a5,a5
    80005d06:	0e079863          	bnez	a5,80005df6 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005d0a:	100017b7          	lui	a5,0x10001
    80005d0e:	5bdc                	lw	a5,52(a5)
    80005d10:	2781                	sext.w	a5,a5
  if (max == 0)
    80005d12:	0e078863          	beqz	a5,80005e02 <virtio_disk_init+0x1a4>
  if (max < NUM)
    80005d16:	471d                	li	a4,7
    80005d18:	0ef77b63          	bgeu	a4,a5,80005e0e <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80005d1c:	e55fa0ef          	jal	80000b70 <kalloc>
    80005d20:	00020497          	auipc	s1,0x20
    80005d24:	d1848493          	addi	s1,s1,-744 # 80025a38 <disk>
    80005d28:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005d2a:	e47fa0ef          	jal	80000b70 <kalloc>
    80005d2e:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80005d30:	e41fa0ef          	jal	80000b70 <kalloc>
    80005d34:	87aa                	mv	a5,a0
    80005d36:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80005d38:	6088                	ld	a0,0(s1)
    80005d3a:	0e050063          	beqz	a0,80005e1a <virtio_disk_init+0x1bc>
    80005d3e:	00020717          	auipc	a4,0x20
    80005d42:	d0273703          	ld	a4,-766(a4) # 80025a40 <disk+0x8>
    80005d46:	cb71                	beqz	a4,80005e1a <virtio_disk_init+0x1bc>
    80005d48:	cbe9                	beqz	a5,80005e1a <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80005d4a:	6605                	lui	a2,0x1
    80005d4c:	4581                	li	a1,0
    80005d4e:	fbdfa0ef          	jal	80000d0a <memset>
  memset(disk.avail, 0, PGSIZE);
    80005d52:	00020497          	auipc	s1,0x20
    80005d56:	ce648493          	addi	s1,s1,-794 # 80025a38 <disk>
    80005d5a:	6605                	lui	a2,0x1
    80005d5c:	4581                	li	a1,0
    80005d5e:	6488                	ld	a0,8(s1)
    80005d60:	fabfa0ef          	jal	80000d0a <memset>
  memset(disk.used, 0, PGSIZE);
    80005d64:	6605                	lui	a2,0x1
    80005d66:	4581                	li	a1,0
    80005d68:	6888                	ld	a0,16(s1)
    80005d6a:	fa1fa0ef          	jal	80000d0a <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005d6e:	100017b7          	lui	a5,0x10001
    80005d72:	4721                	li	a4,8
    80005d74:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005d76:	4098                	lw	a4,0(s1)
    80005d78:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005d7c:	40d8                	lw	a4,4(s1)
    80005d7e:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005d82:	649c                	ld	a5,8(s1)
    80005d84:	0007869b          	sext.w	a3,a5
    80005d88:	10001737          	lui	a4,0x10001
    80005d8c:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005d90:	9781                	srai	a5,a5,0x20
    80005d92:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005d96:	689c                	ld	a5,16(s1)
    80005d98:	0007869b          	sext.w	a3,a5
    80005d9c:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80005da0:	9781                	srai	a5,a5,0x20
    80005da2:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005da6:	4785                	li	a5,1
    80005da8:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005daa:	00f48c23          	sb	a5,24(s1)
    80005dae:	00f48ca3          	sb	a5,25(s1)
    80005db2:	00f48d23          	sb	a5,26(s1)
    80005db6:	00f48da3          	sb	a5,27(s1)
    80005dba:	00f48e23          	sb	a5,28(s1)
    80005dbe:	00f48ea3          	sb	a5,29(s1)
    80005dc2:	00f48f23          	sb	a5,30(s1)
    80005dc6:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005dca:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005dce:	07272823          	sw	s2,112(a4)
}
    80005dd2:	60e2                	ld	ra,24(sp)
    80005dd4:	6442                	ld	s0,16(sp)
    80005dd6:	64a2                	ld	s1,8(sp)
    80005dd8:	6902                	ld	s2,0(sp)
    80005dda:	6105                	addi	sp,sp,32
    80005ddc:	8082                	ret
    panic("could not find virtio disk");
    80005dde:	00003517          	auipc	a0,0x3
    80005de2:	88a50513          	addi	a0,a0,-1910 # 80008668 <etext+0x668>
    80005de6:	a71fa0ef          	jal	80000856 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005dea:	00003517          	auipc	a0,0x3
    80005dee:	89e50513          	addi	a0,a0,-1890 # 80008688 <etext+0x688>
    80005df2:	a65fa0ef          	jal	80000856 <panic>
    panic("virtio disk should not be ready");
    80005df6:	00003517          	auipc	a0,0x3
    80005dfa:	8b250513          	addi	a0,a0,-1870 # 800086a8 <etext+0x6a8>
    80005dfe:	a59fa0ef          	jal	80000856 <panic>
    panic("virtio disk has no queue 0");
    80005e02:	00003517          	auipc	a0,0x3
    80005e06:	8c650513          	addi	a0,a0,-1850 # 800086c8 <etext+0x6c8>
    80005e0a:	a4dfa0ef          	jal	80000856 <panic>
    panic("virtio disk max queue too short");
    80005e0e:	00003517          	auipc	a0,0x3
    80005e12:	8da50513          	addi	a0,a0,-1830 # 800086e8 <etext+0x6e8>
    80005e16:	a41fa0ef          	jal	80000856 <panic>
    panic("virtio disk kalloc");
    80005e1a:	00003517          	auipc	a0,0x3
    80005e1e:	8ee50513          	addi	a0,a0,-1810 # 80008708 <etext+0x708>
    80005e22:	a35fa0ef          	jal	80000856 <panic>

0000000080005e26 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005e26:	711d                	addi	sp,sp,-96
    80005e28:	ec86                	sd	ra,88(sp)
    80005e2a:	e8a2                	sd	s0,80(sp)
    80005e2c:	e4a6                	sd	s1,72(sp)
    80005e2e:	e0ca                	sd	s2,64(sp)
    80005e30:	fc4e                	sd	s3,56(sp)
    80005e32:	f852                	sd	s4,48(sp)
    80005e34:	f456                	sd	s5,40(sp)
    80005e36:	f05a                	sd	s6,32(sp)
    80005e38:	ec5e                	sd	s7,24(sp)
    80005e3a:	e862                	sd	s8,16(sp)
    80005e3c:	1080                	addi	s0,sp,96
    80005e3e:	89aa                	mv	s3,a0
    80005e40:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80005e42:	00c52b83          	lw	s7,12(a0)
    80005e46:	001b9b9b          	slliw	s7,s7,0x1
    80005e4a:	1b82                	slli	s7,s7,0x20
    80005e4c:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80005e50:	00020517          	auipc	a0,0x20
    80005e54:	d1050513          	addi	a0,a0,-752 # 80025b60 <disk+0x128>
    80005e58:	df3fa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < NUM; i++) {
    80005e5c:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005e5e:	00020a97          	auipc	s5,0x20
    80005e62:	bdaa8a93          	addi	s5,s5,-1062 # 80025a38 <disk>
  for (int i = 0; i < 3; i++) {
    80005e66:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80005e68:	5c7d                	li	s8,-1
    80005e6a:	a8a5                	j	80005ee2 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    80005e6c:	00fa8733          	add	a4,s5,a5
    80005e70:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80005e74:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80005e76:	0207c563          	bltz	a5,80005ea0 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    80005e7a:	2905                	addiw	s2,s2,1
    80005e7c:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005e7e:	07490663          	beq	s2,s4,80005eea <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    80005e82:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80005e84:	00020717          	auipc	a4,0x20
    80005e88:	bb470713          	addi	a4,a4,-1100 # 80025a38 <disk>
    80005e8c:	4781                	li	a5,0
    if (disk.free[i]) {
    80005e8e:	01874683          	lbu	a3,24(a4)
    80005e92:	fee9                	bnez	a3,80005e6c <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    80005e94:	2785                	addiw	a5,a5,1
    80005e96:	0705                	addi	a4,a4,1
    80005e98:	fe979be3          	bne	a5,s1,80005e8e <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80005e9c:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80005ea0:	01205d63          	blez	s2,80005eba <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005ea4:	fa042503          	lw	a0,-96(s0)
    80005ea8:	d41ff0ef          	jal	80005be8 <free_desc>
      for (int j = 0; j < i; j++)
    80005eac:	4785                	li	a5,1
    80005eae:	0127d663          	bge	a5,s2,80005eba <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005eb2:	fa442503          	lw	a0,-92(s0)
    80005eb6:	d33ff0ef          	jal	80005be8 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    80005eba:	00020517          	auipc	a0,0x20
    80005ebe:	b9650513          	addi	a0,a0,-1130 # 80025a50 <disk+0x18>
    80005ec2:	91afc0ef          	jal	80001fdc <sleep_prepare>
    release(&disk.vdisk_lock);
    80005ec6:	00020517          	auipc	a0,0x20
    80005eca:	c9a50513          	addi	a0,a0,-870 # 80025b60 <disk+0x128>
    80005ece:	e05fa0ef          	jal	80000cd2 <release>
    sleep();
    80005ed2:	946fc0ef          	jal	80002018 <sleep>
    acquire(&disk.vdisk_lock);
    80005ed6:	00020517          	auipc	a0,0x20
    80005eda:	c8a50513          	addi	a0,a0,-886 # 80025b60 <disk+0x128>
    80005ede:	d6dfa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < 3; i++) {
    80005ee2:	fa040613          	addi	a2,s0,-96
    80005ee6:	4901                	li	s2,0
    80005ee8:	bf69                	j	80005e82 <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005eea:	fa042503          	lw	a0,-96(s0)
    80005eee:	00451693          	slli	a3,a0,0x4

  if (write)
    80005ef2:	00020797          	auipc	a5,0x20
    80005ef6:	b4678793          	addi	a5,a5,-1210 # 80025a38 <disk>
    80005efa:	00451713          	slli	a4,a0,0x4
    80005efe:	0a070713          	addi	a4,a4,160
    80005f02:	973e                	add	a4,a4,a5
    80005f04:	01603633          	snez	a2,s6
    80005f08:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005f0a:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005f0e:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80005f12:	6398                	ld	a4,0(a5)
    80005f14:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005f16:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80005f1a:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    80005f1c:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005f1e:	6390                	ld	a2,0(a5)
    80005f20:	00d60833          	add	a6,a2,a3
    80005f24:	4741                	li	a4,16
    80005f26:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005f2a:	4585                	li	a1,1
    80005f2c:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80005f30:	fa442703          	lw	a4,-92(s0)
    80005f34:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80005f38:	0712                	slli	a4,a4,0x4
    80005f3a:	963a                	add	a2,a2,a4
    80005f3c:	05898813          	addi	a6,s3,88
    80005f40:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005f44:	0007b883          	ld	a7,0(a5)
    80005f48:	9746                	add	a4,a4,a7
    80005f4a:	40000613          	li	a2,1024
    80005f4e:	c710                	sw	a2,8(a4)
  if (write)
    80005f50:	001b3613          	seqz	a2,s6
    80005f54:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005f58:	8e4d                	or	a2,a2,a1
    80005f5a:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005f5e:	fa842603          	lw	a2,-88(s0)
    80005f62:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005f66:	00451813          	slli	a6,a0,0x4
    80005f6a:	02080813          	addi	a6,a6,32
    80005f6e:	983e                	add	a6,a6,a5
    80005f70:	577d                	li	a4,-1
    80005f72:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80005f76:	0612                	slli	a2,a2,0x4
    80005f78:	98b2                	add	a7,a7,a2
    80005f7a:	03068713          	addi	a4,a3,48
    80005f7e:	973e                	add	a4,a4,a5
    80005f80:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005f84:	6398                	ld	a4,0(a5)
    80005f86:	9732                	add	a4,a4,a2
    80005f88:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005f8a:	4689                	li	a3,2
    80005f8c:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005f90:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005f94:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80005f98:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005f9c:	6794                	ld	a3,8(a5)
    80005f9e:	0026d703          	lhu	a4,2(a3)
    80005fa2:	8b1d                	andi	a4,a4,7
    80005fa4:	0706                	slli	a4,a4,0x1
    80005fa6:	96ba                	add	a3,a3,a4
    80005fa8:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80005fac:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005fb0:	6798                	ld	a4,8(a5)
    80005fb2:	00275783          	lhu	a5,2(a4)
    80005fb6:	2785                	addiw	a5,a5,1
    80005fb8:	00f71123          	sh	a5,2(a4)
    80005fbc:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005fc0:	100017b7          	lui	a5,0x10001
    80005fc4:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80005fc8:	0049a783          	lw	a5,4(s3)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    80005fcc:	00020497          	auipc	s1,0x20
    80005fd0:	b9448493          	addi	s1,s1,-1132 # 80025b60 <disk+0x128>
  while (b->disk == 1) {
    80005fd4:	892e                	mv	s2,a1
    80005fd6:	02b79163          	bne	a5,a1,80005ff8 <virtio_disk_rw+0x1d2>
    sleep_prepare(b);
    80005fda:	854e                	mv	a0,s3
    80005fdc:	800fc0ef          	jal	80001fdc <sleep_prepare>
    release(&disk.vdisk_lock);
    80005fe0:	8526                	mv	a0,s1
    80005fe2:	cf1fa0ef          	jal	80000cd2 <release>
    sleep();
    80005fe6:	832fc0ef          	jal	80002018 <sleep>
    acquire(&disk.vdisk_lock);
    80005fea:	8526                	mv	a0,s1
    80005fec:	c5ffa0ef          	jal	80000c4a <acquire>
  while (b->disk == 1) {
    80005ff0:	0049a783          	lw	a5,4(s3)
    80005ff4:	ff2783e3          	beq	a5,s2,80005fda <virtio_disk_rw+0x1b4>
  }

  disk.info[idx[0]].b = 0;
    80005ff8:	fa042903          	lw	s2,-96(s0)
    80005ffc:	00491713          	slli	a4,s2,0x4
    80006000:	02070713          	addi	a4,a4,32
    80006004:	00020797          	auipc	a5,0x20
    80006008:	a3478793          	addi	a5,a5,-1484 # 80025a38 <disk>
    8000600c:	97ba                	add	a5,a5,a4
    8000600e:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80006012:	00020997          	auipc	s3,0x20
    80006016:	a2698993          	addi	s3,s3,-1498 # 80025a38 <disk>
    8000601a:	00491713          	slli	a4,s2,0x4
    8000601e:	0009b783          	ld	a5,0(s3)
    80006022:	97ba                	add	a5,a5,a4
    80006024:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80006028:	854a                	mv	a0,s2
    8000602a:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    8000602e:	bbbff0ef          	jal	80005be8 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80006032:	8885                	andi	s1,s1,1
    80006034:	f0fd                	bnez	s1,8000601a <virtio_disk_rw+0x1f4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80006036:	00020517          	auipc	a0,0x20
    8000603a:	b2a50513          	addi	a0,a0,-1238 # 80025b60 <disk+0x128>
    8000603e:	c95fa0ef          	jal	80000cd2 <release>
}
    80006042:	60e6                	ld	ra,88(sp)
    80006044:	6446                	ld	s0,80(sp)
    80006046:	64a6                	ld	s1,72(sp)
    80006048:	6906                	ld	s2,64(sp)
    8000604a:	79e2                	ld	s3,56(sp)
    8000604c:	7a42                	ld	s4,48(sp)
    8000604e:	7aa2                	ld	s5,40(sp)
    80006050:	7b02                	ld	s6,32(sp)
    80006052:	6be2                	ld	s7,24(sp)
    80006054:	6c42                	ld	s8,16(sp)
    80006056:	6125                	addi	sp,sp,96
    80006058:	8082                	ret

000000008000605a <virtio_disk_intr>:

void
virtio_disk_intr()
{
    8000605a:	1101                	addi	sp,sp,-32
    8000605c:	ec06                	sd	ra,24(sp)
    8000605e:	e822                	sd	s0,16(sp)
    80006060:	e426                	sd	s1,8(sp)
    80006062:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006064:	00020497          	auipc	s1,0x20
    80006068:	9d448493          	addi	s1,s1,-1580 # 80025a38 <disk>
    8000606c:	00020517          	auipc	a0,0x20
    80006070:	af450513          	addi	a0,a0,-1292 # 80025b60 <disk+0x128>
    80006074:	bd7fa0ef          	jal	80000c4a <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006078:	100017b7          	lui	a5,0x10001
    8000607c:	53bc                	lw	a5,96(a5)
    8000607e:	8b8d                	andi	a5,a5,3
    80006080:	10001737          	lui	a4,0x10001
    80006084:	d37c                	sw	a5,100(a4)
    80006086:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    8000608a:	689c                	ld	a5,16(s1)
    8000608c:	0204d703          	lhu	a4,32(s1)
    80006090:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80006094:	04f70863          	beq	a4,a5,800060e4 <virtio_disk_intr+0x8a>
    80006098:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    8000609c:	6898                	ld	a4,16(s1)
    8000609e:	0204d783          	lhu	a5,32(s1)
    800060a2:	8b9d                	andi	a5,a5,7
    800060a4:	078e                	slli	a5,a5,0x3
    800060a6:	97ba                	add	a5,a5,a4
    800060a8:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    800060aa:	00479713          	slli	a4,a5,0x4
    800060ae:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    800060b2:	9726                	add	a4,a4,s1
    800060b4:	01074703          	lbu	a4,16(a4)
    800060b8:	e329                	bnez	a4,800060fa <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    800060ba:	0792                	slli	a5,a5,0x4
    800060bc:	02078793          	addi	a5,a5,32
    800060c0:	97a6                	add	a5,a5,s1
    800060c2:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    800060c4:	00052223          	sw	zero,4(a0)
    wakeup(b);
    800060c8:	f81fb0ef          	jal	80002048 <wakeup>

    disk.used_idx += 1;
    800060cc:	0204d783          	lhu	a5,32(s1)
    800060d0:	2785                	addiw	a5,a5,1
    800060d2:	17c2                	slli	a5,a5,0x30
    800060d4:	93c1                	srli	a5,a5,0x30
    800060d6:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    800060da:	6898                	ld	a4,16(s1)
    800060dc:	00275703          	lhu	a4,2(a4)
    800060e0:	faf71ce3          	bne	a4,a5,80006098 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    800060e4:	00020517          	auipc	a0,0x20
    800060e8:	a7c50513          	addi	a0,a0,-1412 # 80025b60 <disk+0x128>
    800060ec:	be7fa0ef          	jal	80000cd2 <release>
}
    800060f0:	60e2                	ld	ra,24(sp)
    800060f2:	6442                	ld	s0,16(sp)
    800060f4:	64a2                	ld	s1,8(sp)
    800060f6:	6105                	addi	sp,sp,32
    800060f8:	8082                	ret
      panic("virtio_disk_intr status");
    800060fa:	00002517          	auipc	a0,0x2
    800060fe:	62650513          	addi	a0,a0,1574 # 80008720 <etext+0x720>
    80006102:	f54fa0ef          	jal	80000856 <panic>

0000000080006106 <shminit>:
  struct shm_segment segments[NSHM];
} shmtab;

void
shminit(void)
{
    80006106:	1141                	addi	sp,sp,-16
    80006108:	e406                	sd	ra,8(sp)
    8000610a:	e022                	sd	s0,0(sp)
    8000610c:	0800                	addi	s0,sp,16
  initlock(&shmtab.lock, "shmtab");
    8000610e:	00002597          	auipc	a1,0x2
    80006112:	62a58593          	addi	a1,a1,1578 # 80008738 <etext+0x738>
    80006116:	00020517          	auipc	a0,0x20
    8000611a:	a6250513          	addi	a0,a0,-1438 # 80025b78 <shmtab>
    8000611e:	aadfa0ef          	jal	80000bca <initlock>
  for (int i = 0; i < NSHM; i++) {
    80006122:	00020797          	auipc	a5,0x20
    80006126:	a6e78793          	addi	a5,a5,-1426 # 80025b90 <shmtab+0x18>
    8000612a:	4701                	li	a4,0
    8000612c:	46c1                	li	a3,16
    shmtab.segments[i].valid = 0;
    8000612e:	0007a023          	sw	zero,0(a5)
    shmtab.segments[i].key = 0;
    80006132:	0007a223          	sw	zero,4(a5)
    shmtab.segments[i].shmid = i;
    80006136:	c798                	sw	a4,8(a5)
    shmtab.segments[i].size = 0;
    80006138:	0007b823          	sd	zero,16(a5)
    shmtab.segments[i].frame = 0;
    8000613c:	0007bc23          	sd	zero,24(a5)
    shmtab.segments[i].refcount = 0;
    80006140:	0207a023          	sw	zero,32(a5)
  for (int i = 0; i < NSHM; i++) {
    80006144:	2705                	addiw	a4,a4,1
    80006146:	02878793          	addi	a5,a5,40
    8000614a:	fed712e3          	bne	a4,a3,8000612e <shminit+0x28>
  }
}
    8000614e:	60a2                	ld	ra,8(sp)
    80006150:	6402                	ld	s0,0(sp)
    80006152:	0141                	addi	sp,sp,16
    80006154:	8082                	ret

0000000080006156 <kshmget>:

int
kshmget(int key, int size)
{
    80006156:	7179                	addi	sp,sp,-48
    80006158:	f406                	sd	ra,40(sp)
    8000615a:	f022                	sd	s0,32(sp)
    8000615c:	ec26                	sd	s1,24(sp)
    8000615e:	1800                	addi	s0,sp,48
  if (key <= 0 || size <= 0 || size > SHM_MAX_SIZE)
    80006160:	fff5871b          	addiw	a4,a1,-1
    80006164:	6785                	lui	a5,0x1
    80006166:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80006168:	10e7ea63          	bltu	a5,a4,8000627c <kshmget+0x126>
    8000616c:	e84a                	sd	s2,16(sp)
    8000616e:	892a                	mv	s2,a0
    80006170:	84ae                	mv	s1,a1
    80006172:	10a05463          	blez	a0,8000627a <kshmget+0x124>
    return -1;

  acquire(&shmtab.lock);
    80006176:	00020517          	auipc	a0,0x20
    8000617a:	a0250513          	addi	a0,a0,-1534 # 80025b78 <shmtab>
    8000617e:	acdfa0ef          	jal	80000c4a <acquire>

  // Check if segment with key already exists
  for (int i = 0; i < NSHM; i++) {
    80006182:	00020617          	auipc	a2,0x20
    80006186:	a0e60613          	addi	a2,a2,-1522 # 80025b90 <shmtab+0x18>
  acquire(&shmtab.lock);
    8000618a:	87b2                	mv	a5,a2
  for (int i = 0; i < NSHM; i++) {
    8000618c:	4701                	li	a4,0
    8000618e:	4841                	li	a6,16
    80006190:	a839                	j	800061ae <kshmget+0x58>
      if (size <= shmtab.segments[i].size) {
        int id = shmtab.segments[i].shmid;
        release(&shmtab.lock);
        return id;
      } else {
        release(&shmtab.lock);
    80006192:	00020517          	auipc	a0,0x20
    80006196:	9e650513          	addi	a0,a0,-1562 # 80025b78 <shmtab>
    8000619a:	b39fa0ef          	jal	80000cd2 <release>
        return -1; // Requested size exceeds existing segment size
    8000619e:	54fd                	li	s1,-1
    800061a0:	6942                	ld	s2,16(sp)
    800061a2:	a865                	j	8000625a <kshmget+0x104>
  for (int i = 0; i < NSHM; i++) {
    800061a4:	2705                	addiw	a4,a4,1
    800061a6:	02878793          	addi	a5,a5,40
    800061aa:	03070e63          	beq	a4,a6,800061e6 <kshmget+0x90>
    if (shmtab.segments[i].valid && shmtab.segments[i].key == key) {
    800061ae:	4394                	lw	a3,0(a5)
    800061b0:	daf5                	beqz	a3,800061a4 <kshmget+0x4e>
    800061b2:	43d4                	lw	a3,4(a5)
    800061b4:	ff2698e3          	bne	a3,s2,800061a4 <kshmget+0x4e>
      if (size <= shmtab.segments[i].size) {
    800061b8:	00271793          	slli	a5,a4,0x2
    800061bc:	97ba                	add	a5,a5,a4
    800061be:	078e                	slli	a5,a5,0x3
    800061c0:	00020697          	auipc	a3,0x20
    800061c4:	9b868693          	addi	a3,a3,-1608 # 80025b78 <shmtab>
    800061c8:	97b6                	add	a5,a5,a3
    800061ca:	779c                	ld	a5,40(a5)
    800061cc:	fc97e3e3          	bltu	a5,s1,80006192 <kshmget+0x3c>
        int id = shmtab.segments[i].shmid;
    800061d0:	00271793          	slli	a5,a4,0x2
    800061d4:	97ba                	add	a5,a5,a4
    800061d6:	078e                	slli	a5,a5,0x3
    800061d8:	97b6                	add	a5,a5,a3
    800061da:	5384                	lw	s1,32(a5)
        release(&shmtab.lock);
    800061dc:	8536                	mv	a0,a3
    800061de:	af5fa0ef          	jal	80000cd2 <release>
        return id;
    800061e2:	6942                	ld	s2,16(sp)
    800061e4:	a89d                	j	8000625a <kshmget+0x104>
    }
  }

  // Find a free slot
  int free_idx = -1;
  for (int i = 0; i < NSHM; i++) {
    800061e6:	4481                	li	s1,0
    800061e8:	4741                	li	a4,16
    if (!shmtab.segments[i].valid) {
    800061ea:	421c                	lw	a5,0(a2)
    800061ec:	cf99                	beqz	a5,8000620a <kshmget+0xb4>
  for (int i = 0; i < NSHM; i++) {
    800061ee:	2485                	addiw	s1,s1,1
    800061f0:	02860613          	addi	a2,a2,40
    800061f4:	fee49be3          	bne	s1,a4,800061ea <kshmget+0x94>
      break;
    }
  }

  if (free_idx == -1) {
    release(&shmtab.lock);
    800061f8:	00020517          	auipc	a0,0x20
    800061fc:	98050513          	addi	a0,a0,-1664 # 80025b78 <shmtab>
    80006200:	ad3fa0ef          	jal	80000cd2 <release>
    return -1; // Shared memory table full
    80006204:	54fd                	li	s1,-1
    80006206:	6942                	ld	s2,16(sp)
    80006208:	a889                	j	8000625a <kshmget+0x104>
  if (free_idx == -1) {
    8000620a:	57fd                	li	a5,-1
    8000620c:	fef486e3          	beq	s1,a5,800061f8 <kshmget+0xa2>
    80006210:	e44e                	sd	s3,8(sp)
  }

  // Allocate a physical page frame
  void *frame = kalloc();
    80006212:	95ffa0ef          	jal	80000b70 <kalloc>
    80006216:	89aa                	mv	s3,a0
  if (frame == 0) {
    80006218:	c539                	beqz	a0,80006266 <kshmget+0x110>
    release(&shmtab.lock);
    return -1; // Out of physical memory
  }

  memset(frame, 0, PGSIZE);
    8000621a:	6605                	lui	a2,0x1
    8000621c:	4581                	li	a1,0
    8000621e:	aedfa0ef          	jal	80000d0a <memset>

  shmtab.segments[free_idx].valid = 1;
    80006222:	00249713          	slli	a4,s1,0x2
    80006226:	9726                	add	a4,a4,s1
    80006228:	070e                	slli	a4,a4,0x3
    8000622a:	00020797          	auipc	a5,0x20
    8000622e:	94e78793          	addi	a5,a5,-1714 # 80025b78 <shmtab>
    80006232:	97ba                	add	a5,a5,a4
    80006234:	4705                	li	a4,1
    80006236:	cf98                	sw	a4,24(a5)
  shmtab.segments[free_idx].key = key;
    80006238:	0127ae23          	sw	s2,28(a5)
  shmtab.segments[free_idx].shmid = free_idx;
    8000623c:	d384                	sw	s1,32(a5)
  shmtab.segments[free_idx].size = PGSIZE;
    8000623e:	6705                	lui	a4,0x1
    80006240:	f798                	sd	a4,40(a5)
  shmtab.segments[free_idx].frame = frame;
    80006242:	0337b823          	sd	s3,48(a5)
  shmtab.segments[free_idx].refcount = 0;
    80006246:	0207ac23          	sw	zero,56(a5)

  release(&shmtab.lock);
    8000624a:	00020517          	auipc	a0,0x20
    8000624e:	92e50513          	addi	a0,a0,-1746 # 80025b78 <shmtab>
    80006252:	a81fa0ef          	jal	80000cd2 <release>
  return free_idx;
    80006256:	6942                	ld	s2,16(sp)
    80006258:	69a2                	ld	s3,8(sp)
}
    8000625a:	8526                	mv	a0,s1
    8000625c:	70a2                	ld	ra,40(sp)
    8000625e:	7402                	ld	s0,32(sp)
    80006260:	64e2                	ld	s1,24(sp)
    80006262:	6145                	addi	sp,sp,48
    80006264:	8082                	ret
    release(&shmtab.lock);
    80006266:	00020517          	auipc	a0,0x20
    8000626a:	91250513          	addi	a0,a0,-1774 # 80025b78 <shmtab>
    8000626e:	a65fa0ef          	jal	80000cd2 <release>
    return -1; // Out of physical memory
    80006272:	54fd                	li	s1,-1
    80006274:	6942                	ld	s2,16(sp)
    80006276:	69a2                	ld	s3,8(sp)
    80006278:	b7cd                	j	8000625a <kshmget+0x104>
    8000627a:	6942                	ld	s2,16(sp)
    return -1;
    8000627c:	54fd                	li	s1,-1
    8000627e:	bff1                	j	8000625a <kshmget+0x104>

0000000080006280 <kshmat>:

uint64
kshmat(int shmid)
{
    80006280:	7179                	addi	sp,sp,-48
    80006282:	f406                	sd	ra,40(sp)
    80006284:	f022                	sd	s0,32(sp)
    80006286:	e44e                	sd	s3,8(sp)
    80006288:	1800                	addi	s0,sp,48
  if (shmid < 0 || shmid >= NSHM)
    8000628a:	47bd                	li	a5,15
    return (uint64)-1;
    8000628c:	59fd                	li	s3,-1
  if (shmid < 0 || shmid >= NSHM)
    8000628e:	04a7eb63          	bltu	a5,a0,800062e4 <kshmat+0x64>
    80006292:	ec26                	sd	s1,24(sp)
    80006294:	e052                	sd	s4,0(sp)
    80006296:	84aa                	mv	s1,a0

  struct proc *p = myproc();
    80006298:	edafb0ef          	jal	80001972 <myproc>
    8000629c:	8a2a                	mv	s4,a0
  if (p == 0)
    8000629e:	10050663          	beqz	a0,800063aa <kshmat+0x12a>
    800062a2:	16850793          	addi	a5,a0,360
    800062a6:	1a850693          	addi	a3,a0,424
    800062aa:	a021                	j	800062b2 <kshmat+0x32>
    return (uint64)-1;

  // Check if already attached in this process
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800062ac:	07c1                	addi	a5,a5,16
    800062ae:	00d78c63          	beq	a5,a3,800062c6 <kshmat+0x46>
    if (p->shm[i].shmid == shmid && p->shm[i].va != 0) {
    800062b2:	4398                	lw	a4,0(a5)
    800062b4:	fe971ce3          	bne	a4,s1,800062ac <kshmat+0x2c>
    800062b8:	0087b983          	ld	s3,8(a5)
    800062bc:	fe0988e3          	beqz	s3,800062ac <kshmat+0x2c>
    800062c0:	64e2                	ld	s1,24(sp)
    800062c2:	6a02                	ld	s4,0(sp)
    800062c4:	a005                	j	800062e4 <kshmat+0x64>
    800062c6:	e84a                	sd	s2,16(sp)
    800062c8:	170a0793          	addi	a5,s4,368
    }
  }

  // Find a free slot in process attachments
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800062cc:	4901                	li	s2,0
    800062ce:	4691                	li	a3,4
    if (p->shm[i].va == 0) {
    800062d0:	6398                	ld	a4,0(a5)
    800062d2:	cf19                	beqz	a4,800062f0 <kshmat+0x70>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800062d4:	2905                	addiw	s2,s2,1
    800062d6:	07c1                	addi	a5,a5,16
    800062d8:	fed91ce3          	bne	s2,a3,800062d0 <kshmat+0x50>
      break;
    }
  }

  if (proc_slot == -1)
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    800062dc:	59fd                	li	s3,-1
    800062de:	64e2                	ld	s1,24(sp)
    800062e0:	6942                	ld	s2,16(sp)
    800062e2:	6a02                	ld	s4,0(sp)

  release(&shmtab.lock);

  sfence_vma();
  return va;
}
    800062e4:	854e                	mv	a0,s3
    800062e6:	70a2                	ld	ra,40(sp)
    800062e8:	7402                	ld	s0,32(sp)
    800062ea:	69a2                	ld	s3,8(sp)
    800062ec:	6145                	addi	sp,sp,48
    800062ee:	8082                	ret
  if (proc_slot == -1)
    800062f0:	57fd                	li	a5,-1
    800062f2:	0cf90063          	beq	s2,a5,800063b2 <kshmat+0x132>
  acquire(&shmtab.lock);
    800062f6:	00020517          	auipc	a0,0x20
    800062fa:	88250513          	addi	a0,a0,-1918 # 80025b78 <shmtab>
    800062fe:	94dfa0ef          	jal	80000c4a <acquire>
  if (!shmtab.segments[shmid].valid || shmtab.segments[shmid].frame == 0) {
    80006302:	00249793          	slli	a5,s1,0x2
    80006306:	97a6                	add	a5,a5,s1
    80006308:	078e                	slli	a5,a5,0x3
    8000630a:	00020717          	auipc	a4,0x20
    8000630e:	86e70713          	addi	a4,a4,-1938 # 80025b78 <shmtab>
    80006312:	97ba                	add	a5,a5,a4
    80006314:	4f9c                	lw	a5,24(a5)
    80006316:	c7a5                	beqz	a5,8000637e <kshmat+0xfe>
    80006318:	00249793          	slli	a5,s1,0x2
    8000631c:	97a6                	add	a5,a5,s1
    8000631e:	078e                	slli	a5,a5,0x3
    80006320:	97ba                	add	a5,a5,a4
    80006322:	7b94                	ld	a3,48(a5)
    80006324:	cea9                	beqz	a3,8000637e <kshmat+0xfe>
  uint64 va = SHM_BASE + (uint64)proc_slot * PGSIZE;
    80006326:	040009b7          	lui	s3,0x4000
    8000632a:	39e1                	addiw	s3,s3,-8 # 3fffff8 <_entry-0x7c000008>
    8000632c:	013909bb          	addw	s3,s2,s3
    80006330:	09b2                	slli	s3,s3,0xc
  if (mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame,
    80006332:	4759                	li	a4,22
    80006334:	6605                	lui	a2,0x1
    80006336:	85ce                	mv	a1,s3
    80006338:	050a3503          	ld	a0,80(s4)
    8000633c:	d41fa0ef          	jal	8000107c <mappages>
    80006340:	e931                	bnez	a0,80006394 <kshmat+0x114>
  seg->refcount++;
    80006342:	00249793          	slli	a5,s1,0x2
    80006346:	97a6                	add	a5,a5,s1
    80006348:	078e                	slli	a5,a5,0x3
    8000634a:	00020717          	auipc	a4,0x20
    8000634e:	82e70713          	addi	a4,a4,-2002 # 80025b78 <shmtab>
    80006352:	97ba                	add	a5,a5,a4
    80006354:	5f98                	lw	a4,56(a5)
    80006356:	2705                	addiw	a4,a4,1
    80006358:	df98                	sw	a4,56(a5)
  p->shm[proc_slot].shmid = shmid;
    8000635a:	0912                	slli	s2,s2,0x4
    8000635c:	9a4a                	add	s4,s4,s2
    8000635e:	169a2423          	sw	s1,360(s4)
  p->shm[proc_slot].va = va;
    80006362:	173a3823          	sd	s3,368(s4)
  release(&shmtab.lock);
    80006366:	00020517          	auipc	a0,0x20
    8000636a:	81250513          	addi	a0,a0,-2030 # 80025b78 <shmtab>
    8000636e:	965fa0ef          	jal	80000cd2 <release>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80006372:	12000073          	sfence.vma
  return va;
    80006376:	64e2                	ld	s1,24(sp)
    80006378:	6942                	ld	s2,16(sp)
    8000637a:	6a02                	ld	s4,0(sp)
    8000637c:	b7a5                	j	800062e4 <kshmat+0x64>
    release(&shmtab.lock);
    8000637e:	0001f517          	auipc	a0,0x1f
    80006382:	7fa50513          	addi	a0,a0,2042 # 80025b78 <shmtab>
    80006386:	94dfa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    8000638a:	59fd                	li	s3,-1
    8000638c:	64e2                	ld	s1,24(sp)
    8000638e:	6942                	ld	s2,16(sp)
    80006390:	6a02                	ld	s4,0(sp)
    80006392:	bf89                	j	800062e4 <kshmat+0x64>
    release(&shmtab.lock);
    80006394:	0001f517          	auipc	a0,0x1f
    80006398:	7e450513          	addi	a0,a0,2020 # 80025b78 <shmtab>
    8000639c:	937fa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    800063a0:	59fd                	li	s3,-1
    800063a2:	64e2                	ld	s1,24(sp)
    800063a4:	6942                	ld	s2,16(sp)
    800063a6:	6a02                	ld	s4,0(sp)
    800063a8:	bf35                	j	800062e4 <kshmat+0x64>
    return (uint64)-1;
    800063aa:	59fd                	li	s3,-1
    800063ac:	64e2                	ld	s1,24(sp)
    800063ae:	6a02                	ld	s4,0(sp)
    800063b0:	bf15                	j	800062e4 <kshmat+0x64>
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    800063b2:	59fd                	li	s3,-1
    800063b4:	64e2                	ld	s1,24(sp)
    800063b6:	6942                	ld	s2,16(sp)
    800063b8:	6a02                	ld	s4,0(sp)
    800063ba:	b72d                	j	800062e4 <kshmat+0x64>

00000000800063bc <kshmdt>:

int
kshmdt(uint64 va)
{
  if ((va % PGSIZE) != 0)
    800063bc:	03451793          	slli	a5,a0,0x34
    800063c0:	0e079f63          	bnez	a5,800064be <kshmdt+0x102>
{
    800063c4:	7179                	addi	sp,sp,-48
    800063c6:	f406                	sd	ra,40(sp)
    800063c8:	f022                	sd	s0,32(sp)
    800063ca:	e84a                	sd	s2,16(sp)
    800063cc:	1800                	addi	s0,sp,48
    800063ce:	892a                	mv	s2,a0
    return -1; // Must be page aligned

  if (va < SHM_BASE || va >= SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)
    800063d0:	ff8007b7          	lui	a5,0xff800
    800063d4:	0785                	addi	a5,a5,1 # ffffffffff800001 <end+0xffffffff7f7d91b9>
    800063d6:	07be                	slli	a5,a5,0xf
    800063d8:	97aa                	add	a5,a5,a0
    800063da:	6711                	lui	a4,0x4
    800063dc:	0ee7f363          	bgeu	a5,a4,800064c2 <kshmdt+0x106>
    return -1; // Out of shared memory address range

  struct proc *p = myproc();
    800063e0:	d92fb0ef          	jal	80001972 <myproc>
    800063e4:	872a                	mv	a4,a0
  if (p == 0)
    800063e6:	c165                	beqz	a0,800064c6 <kshmdt+0x10a>
    800063e8:	17050793          	addi	a5,a0,368
    return -1;

  // Find the attachment in process table
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800063ec:	4501                	li	a0,0
    800063ee:	4611                	li	a2,4
    if (p->shm[i].va == va) {
    800063f0:	6394                	ld	a3,0(a5)
    800063f2:	01268863          	beq	a3,s2,80006402 <kshmdt+0x46>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800063f6:	2505                	addiw	a0,a0,1
    800063f8:	07c1                	addi	a5,a5,16
    800063fa:	fec51be3          	bne	a0,a2,800063f0 <kshmdt+0x34>
      break;
    }
  }

  if (proc_slot == -1)
    return -1; // Virtual address not attached
    800063fe:	557d                	li	a0,-1
    80006400:	a8bd                	j	8000647e <kshmdt+0xc2>
  if (proc_slot == -1)
    80006402:	57fd                	li	a5,-1
    80006404:	06f50d63          	beq	a0,a5,8000647e <kshmdt+0xc2>
    80006408:	ec26                	sd	s1,24(sp)
    8000640a:	e44e                	sd	s3,8(sp)

  int shmid = p->shm[proc_slot].shmid;
    8000640c:	00451493          	slli	s1,a0,0x4
    80006410:	94ba                	add	s1,s1,a4
    80006412:	1684a983          	lw	s3,360(s1)
  if (shmid < 0 || shmid >= NSHM)
    80006416:	47bd                	li	a5,15
    80006418:	0b37e963          	bltu	a5,s3,800064ca <kshmdt+0x10e>
    return -1;

  // Unmap the page from the process page table
  // Pass do_free = 0 so uvmunmap does NOT call kfree on the shared physical frame
  uvmunmap(p->pagetable, va, 1, 0);
    8000641c:	4681                	li	a3,0
    8000641e:	4605                	li	a2,1
    80006420:	85ca                	mv	a1,s2
    80006422:	6b28                	ld	a0,80(a4)
    80006424:	e27fa0ef          	jal	8000124a <uvmunmap>
    80006428:	12000073          	sfence.vma
  sfence_vma();

  p->shm[proc_slot].shmid = -1;
    8000642c:	57fd                	li	a5,-1
    8000642e:	16f4a423          	sw	a5,360(s1)
  p->shm[proc_slot].va = 0;
    80006432:	1604b823          	sd	zero,368(s1)

  acquire(&shmtab.lock);
    80006436:	0001f517          	auipc	a0,0x1f
    8000643a:	74250513          	addi	a0,a0,1858 # 80025b78 <shmtab>
    8000643e:	80dfa0ef          	jal	80000c4a <acquire>

  struct shm_segment *seg = &shmtab.segments[shmid];
  if (seg->valid) {
    80006442:	00299793          	slli	a5,s3,0x2
    80006446:	97ce                	add	a5,a5,s3
    80006448:	078e                	slli	a5,a5,0x3
    8000644a:	0001f717          	auipc	a4,0x1f
    8000644e:	72e70713          	addi	a4,a4,1838 # 80025b78 <shmtab>
    80006452:	97ba                	add	a5,a5,a4
    80006454:	4f9c                	lw	a5,24(a5)
    80006456:	cb99                	beqz	a5,8000646c <kshmdt+0xb0>
    seg->refcount--;
    80006458:	00299793          	slli	a5,s3,0x2
    8000645c:	97ce                	add	a5,a5,s3
    8000645e:	078e                	slli	a5,a5,0x3
    80006460:	973e                	add	a4,a4,a5
    80006462:	5f1c                	lw	a5,56(a4)
    80006464:	37fd                	addiw	a5,a5,-1
    80006466:	df1c                	sw	a5,56(a4)
    if (seg->refcount <= 0) {
    80006468:	02f05063          	blez	a5,80006488 <kshmdt+0xcc>
      if (frame)
        kfree(frame);
    }
  }

  release(&shmtab.lock);
    8000646c:	0001f517          	auipc	a0,0x1f
    80006470:	70c50513          	addi	a0,a0,1804 # 80025b78 <shmtab>
    80006474:	85ffa0ef          	jal	80000cd2 <release>
  return 0;
    80006478:	4501                	li	a0,0
    8000647a:	64e2                	ld	s1,24(sp)
    8000647c:	69a2                	ld	s3,8(sp)
}
    8000647e:	70a2                	ld	ra,40(sp)
    80006480:	7402                	ld	s0,32(sp)
    80006482:	6942                	ld	s2,16(sp)
    80006484:	6145                	addi	sp,sp,48
    80006486:	8082                	ret
      void *frame = seg->frame;
    80006488:	0001f697          	auipc	a3,0x1f
    8000648c:	6f068693          	addi	a3,a3,1776 # 80025b78 <shmtab>
    80006490:	00299713          	slli	a4,s3,0x2
    80006494:	013707b3          	add	a5,a4,s3
    80006498:	078e                	slli	a5,a5,0x3
    8000649a:	97b6                	add	a5,a5,a3
    8000649c:	7b88                	ld	a0,48(a5)
      seg->valid = 0;
    8000649e:	0007ac23          	sw	zero,24(a5)
      seg->key = 0;
    800064a2:	0007ae23          	sw	zero,28(a5)
      seg->shmid = shmid;
    800064a6:	0337a023          	sw	s3,32(a5)
      seg->size = 0;
    800064aa:	0207b423          	sd	zero,40(a5)
      seg->frame = 0;
    800064ae:	0207b823          	sd	zero,48(a5)
      seg->refcount = 0;
    800064b2:	0207ac23          	sw	zero,56(a5)
      if (frame)
    800064b6:	d95d                	beqz	a0,8000646c <kshmdt+0xb0>
        kfree(frame);
    800064b8:	dd0fa0ef          	jal	80000a88 <kfree>
    800064bc:	bf45                	j	8000646c <kshmdt+0xb0>
    return -1; // Must be page aligned
    800064be:	557d                	li	a0,-1
}
    800064c0:	8082                	ret
    return -1; // Out of shared memory address range
    800064c2:	557d                	li	a0,-1
    800064c4:	bf6d                	j	8000647e <kshmdt+0xc2>
    return -1;
    800064c6:	557d                	li	a0,-1
    800064c8:	bf5d                	j	8000647e <kshmdt+0xc2>
    return -1;
    800064ca:	557d                	li	a0,-1
    800064cc:	64e2                	ld	s1,24(sp)
    800064ce:	69a2                	ld	s3,8(sp)
    800064d0:	b77d                	j	8000647e <kshmdt+0xc2>

00000000800064d2 <kshm_exit>:

void
kshm_exit(struct proc *p)
{
  if (p == 0)
    800064d2:	c175                	beqz	a0,800065b6 <kshm_exit+0xe4>
{
    800064d4:	715d                	addi	sp,sp,-80
    800064d6:	e486                	sd	ra,72(sp)
    800064d8:	e0a2                	sd	s0,64(sp)
    800064da:	fc26                	sd	s1,56(sp)
    800064dc:	f84a                	sd	s2,48(sp)
    800064de:	f44e                	sd	s3,40(sp)
    800064e0:	f052                	sd	s4,32(sp)
    800064e2:	ec56                	sd	s5,24(sp)
    800064e4:	e85a                	sd	s6,16(sp)
    800064e6:	e45e                	sd	s7,8(sp)
    800064e8:	0880                	addi	s0,sp,80
    800064ea:	892a                	mv	s2,a0
    800064ec:	16850493          	addi	s1,a0,360
    800064f0:	1a850a93          	addi	s5,a0,424
      if (p->pagetable) {
        uvmunmap(p->pagetable, va, 1, 0);
        sfence_vma();
      }

      p->shm[i].shmid = -1;
    800064f4:	5bfd                	li	s7,-1
      p->shm[i].va = 0;

      if (shmid >= 0 && shmid < NSHM) {
    800064f6:	4b3d                	li	s6,15
    800064f8:	a811                	j	8000650c <kshm_exit+0x3a>
      p->shm[i].shmid = -1;
    800064fa:	0179a023          	sw	s7,0(s3)
      p->shm[i].va = 0;
    800064fe:	0009b423          	sd	zero,8(s3)
      if (shmid >= 0 && shmid < NSHM) {
    80006502:	034b7463          	bgeu	s6,s4,8000652a <kshm_exit+0x58>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006506:	04c1                	addi	s1,s1,16
    80006508:	09548c63          	beq	s1,s5,800065a0 <kshm_exit+0xce>
    if (p->shm[i].va != 0) {
    8000650c:	89a6                	mv	s3,s1
    8000650e:	648c                	ld	a1,8(s1)
    80006510:	d9fd                	beqz	a1,80006506 <kshm_exit+0x34>
      int shmid = p->shm[i].shmid;
    80006512:	0004aa03          	lw	s4,0(s1)
      if (p->pagetable) {
    80006516:	05093503          	ld	a0,80(s2)
    8000651a:	d165                	beqz	a0,800064fa <kshm_exit+0x28>
        uvmunmap(p->pagetable, va, 1, 0);
    8000651c:	4681                	li	a3,0
    8000651e:	4605                	li	a2,1
    80006520:	d2bfa0ef          	jal	8000124a <uvmunmap>
    80006524:	12000073          	sfence.vma
}
    80006528:	bfc9                	j	800064fa <kshm_exit+0x28>
        acquire(&shmtab.lock);
    8000652a:	0001f517          	auipc	a0,0x1f
    8000652e:	64e50513          	addi	a0,a0,1614 # 80025b78 <shmtab>
    80006532:	f18fa0ef          	jal	80000c4a <acquire>
        struct shm_segment *seg = &shmtab.segments[shmid];
        if (seg->valid) {
    80006536:	002a1793          	slli	a5,s4,0x2
    8000653a:	97d2                	add	a5,a5,s4
    8000653c:	078e                	slli	a5,a5,0x3
    8000653e:	0001f717          	auipc	a4,0x1f
    80006542:	63a70713          	addi	a4,a4,1594 # 80025b78 <shmtab>
    80006546:	97ba                	add	a5,a5,a4
    80006548:	4f9c                	lw	a5,24(a5)
    8000654a:	cb99                	beqz	a5,80006560 <kshm_exit+0x8e>
          seg->refcount--;
    8000654c:	002a1793          	slli	a5,s4,0x2
    80006550:	97d2                	add	a5,a5,s4
    80006552:	078e                	slli	a5,a5,0x3
    80006554:	973e                	add	a4,a4,a5
    80006556:	5f1c                	lw	a5,56(a4)
    80006558:	37fd                	addiw	a5,a5,-1
    8000655a:	df1c                	sw	a5,56(a4)
          if (seg->refcount <= 0) {
    8000655c:	00f05963          	blez	a5,8000656e <kshm_exit+0x9c>
            seg->refcount = 0;
            if (frame)
              kfree(frame);
          }
        }
        release(&shmtab.lock);
    80006560:	0001f517          	auipc	a0,0x1f
    80006564:	61850513          	addi	a0,a0,1560 # 80025b78 <shmtab>
    80006568:	f6afa0ef          	jal	80000cd2 <release>
    8000656c:	bf69                	j	80006506 <kshm_exit+0x34>
            void *frame = seg->frame;
    8000656e:	0001f697          	auipc	a3,0x1f
    80006572:	60a68693          	addi	a3,a3,1546 # 80025b78 <shmtab>
    80006576:	002a1713          	slli	a4,s4,0x2
    8000657a:	014707b3          	add	a5,a4,s4
    8000657e:	078e                	slli	a5,a5,0x3
    80006580:	97b6                	add	a5,a5,a3
    80006582:	7b88                	ld	a0,48(a5)
            seg->valid = 0;
    80006584:	0007ac23          	sw	zero,24(a5)
            seg->key = 0;
    80006588:	0007ae23          	sw	zero,28(a5)
            seg->size = 0;
    8000658c:	0207b423          	sd	zero,40(a5)
            seg->frame = 0;
    80006590:	0207b823          	sd	zero,48(a5)
            seg->refcount = 0;
    80006594:	0207ac23          	sw	zero,56(a5)
            if (frame)
    80006598:	d561                	beqz	a0,80006560 <kshm_exit+0x8e>
              kfree(frame);
    8000659a:	ceefa0ef          	jal	80000a88 <kfree>
    8000659e:	b7c9                	j	80006560 <kshm_exit+0x8e>
      }
    }
  }
}
    800065a0:	60a6                	ld	ra,72(sp)
    800065a2:	6406                	ld	s0,64(sp)
    800065a4:	74e2                	ld	s1,56(sp)
    800065a6:	7942                	ld	s2,48(sp)
    800065a8:	79a2                	ld	s3,40(sp)
    800065aa:	7a02                	ld	s4,32(sp)
    800065ac:	6ae2                	ld	s5,24(sp)
    800065ae:	6b42                	ld	s6,16(sp)
    800065b0:	6ba2                	ld	s7,8(sp)
    800065b2:	6161                	addi	sp,sp,80
    800065b4:	8082                	ret
    800065b6:	8082                	ret

00000000800065b8 <klog_init>:

extern volatile int panicking;

void
klog_init(void)
{
    800065b8:	1141                	addi	sp,sp,-16
    800065ba:	e406                	sd	ra,8(sp)
    800065bc:	e022                	sd	s0,0(sp)
    800065be:	0800                	addi	s0,sp,16
  initlock(&klog_buf.lock, "klog");
    800065c0:	00002597          	auipc	a1,0x2
    800065c4:	18058593          	addi	a1,a1,384 # 80008740 <etext+0x740>
    800065c8:	00020517          	auipc	a0,0x20
    800065cc:	06050513          	addi	a0,a0,96 # 80026628 <klog_buf>
    800065d0:	dfafa0ef          	jal	80000bca <initlock>
  initlock(&klog_copy_lock, "klog_copy");
    800065d4:	00002597          	auipc	a1,0x2
    800065d8:	17458593          	addi	a1,a1,372 # 80008748 <etext+0x748>
    800065dc:	00020517          	auipc	a0,0x20
    800065e0:	83450513          	addi	a0,a0,-1996 # 80025e10 <klog_copy_lock>
    800065e4:	de6fa0ef          	jal	80000bca <initlock>
  klog_buf.head = 0;
    800065e8:	00021797          	auipc	a5,0x21
    800065ec:	8407ac23          	sw	zero,-1960(a5) # 80026e40 <klog_buf+0x818>
  for (int i = 0; i < KLOG_SIZE; i++)
    800065f0:	00020797          	auipc	a5,0x20
    800065f4:	05078793          	addi	a5,a5,80 # 80026640 <klog_buf+0x18>
    800065f8:	00021717          	auipc	a4,0x21
    800065fc:	84870713          	addi	a4,a4,-1976 # 80026e40 <klog_buf+0x818>
    klog_buf.buf[i] = 0;
    80006600:	00078023          	sb	zero,0(a5)
  for (int i = 0; i < KLOG_SIZE; i++)
    80006604:	0785                	addi	a5,a5,1
    80006606:	fee79de3          	bne	a5,a4,80006600 <klog_init+0x48>
}
    8000660a:	60a2                	ld	ra,8(sp)
    8000660c:	6402                	ld	s0,0(sp)
    8000660e:	0141                	addi	sp,sp,16
    80006610:	8082                	ret

0000000080006612 <klog_putc>:

void
klog_putc(char c)
{
    80006612:	1101                	addi	sp,sp,-32
    80006614:	ec06                	sd	ra,24(sp)
    80006616:	e822                	sd	s0,16(sp)
    80006618:	e426                	sd	s1,8(sp)
    8000661a:	1000                	addi	s0,sp,32
    8000661c:	84aa                	mv	s1,a0
  int need_lock = (panicking == 0);
    8000661e:	00005797          	auipc	a5,0x5
    80006622:	2267a783          	lw	a5,550(a5) # 8000b844 <panicking>

  if (need_lock)
    80006626:	cb85                	beqz	a5,80006656 <klog_putc+0x44>
    acquire(&klog_buf.lock);

  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006628:	00021697          	auipc	a3,0x21
    8000662c:	00068693          	mv	a3,a3
    80006630:	8186a783          	lw	a5,-2024(a3) # 80026e40 <klog_buf+0x818>
    80006634:	7ff7f613          	andi	a2,a5,2047
    80006638:	00020717          	auipc	a4,0x20
    8000663c:	ff070713          	addi	a4,a4,-16 # 80026628 <klog_buf>
    80006640:	9732                	add	a4,a4,a2
    80006642:	00a70c23          	sb	a0,24(a4)
  klog_buf.head++;
    80006646:	2785                	addiw	a5,a5,1
    80006648:	80f6ac23          	sw	a5,-2024(a3)

  if (need_lock)
    release(&klog_buf.lock);
}
    8000664c:	60e2                	ld	ra,24(sp)
    8000664e:	6442                	ld	s0,16(sp)
    80006650:	64a2                	ld	s1,8(sp)
    80006652:	6105                	addi	sp,sp,32
    80006654:	8082                	ret
    acquire(&klog_buf.lock);
    80006656:	00020517          	auipc	a0,0x20
    8000665a:	fd250513          	addi	a0,a0,-46 # 80026628 <klog_buf>
    8000665e:	decfa0ef          	jal	80000c4a <acquire>
  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006662:	00021697          	auipc	a3,0x21
    80006666:	fc668693          	addi	a3,a3,-58 # 80027628 <end+0x7e0>
    8000666a:	8186a783          	lw	a5,-2024(a3)
    8000666e:	7ff7f613          	andi	a2,a5,2047
    80006672:	00020717          	auipc	a4,0x20
    80006676:	fb670713          	addi	a4,a4,-74 # 80026628 <klog_buf>
    8000667a:	9732                	add	a4,a4,a2
    8000667c:	00970c23          	sb	s1,24(a4)
  klog_buf.head++;
    80006680:	2785                	addiw	a5,a5,1
    80006682:	80f6ac23          	sw	a5,-2024(a3)
    release(&klog_buf.lock);
    80006686:	00020517          	auipc	a0,0x20
    8000668a:	fa250513          	addi	a0,a0,-94 # 80026628 <klog_buf>
    8000668e:	e44fa0ef          	jal	80000cd2 <release>
}
    80006692:	bf6d                	j	8000664c <klog_putc+0x3a>

0000000080006694 <klog_read>:

int
klog_read(char *dst, int max_bytes)
{
  if (dst == 0 || max_bytes <= 0)
    80006694:	c15d                	beqz	a0,8000673a <klog_read+0xa6>
{
    80006696:	1101                	addi	sp,sp,-32
    80006698:	ec06                	sd	ra,24(sp)
    8000669a:	e822                	sd	s0,16(sp)
    8000669c:	e426                	sd	s1,8(sp)
    8000669e:	e04a                	sd	s2,0(sp)
    800066a0:	1000                	addi	s0,sp,32
    800066a2:	84aa                	mv	s1,a0
    800066a4:	892e                	mv	s2,a1
  if (dst == 0 || max_bytes <= 0)
    800066a6:	08b05863          	blez	a1,80006736 <klog_read+0xa2>
    return -1;

  acquire(&klog_buf.lock);
    800066aa:	00020517          	auipc	a0,0x20
    800066ae:	f7e50513          	addi	a0,a0,-130 # 80026628 <klog_buf>
    800066b2:	d98fa0ef          	jal	80000c4a <acquire>

  uint total = klog_buf.head;
    800066b6:	00020697          	auipc	a3,0x20
    800066ba:	78a6a683          	lw	a3,1930(a3) # 80026e40 <klog_buf+0x818>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;

  if (available == 0) {
    800066be:	c6a5                	beqz	a3,80006726 <klog_read+0x92>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;
    800066c0:	87b6                	mv	a5,a3
    800066c2:	6705                	lui	a4,0x1
    800066c4:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800066c8:	00d77563          	bgeu	a4,a3,800066d2 <klog_read+0x3e>
    800066cc:	6785                	lui	a5,0x1
    800066ce:	8007879b          	addiw	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    release(&klog_buf.lock);
    return 0;
  }

  uint n = (available < (uint)max_bytes) ? available : (uint)max_bytes;
    800066d2:	863e                	mv	a2,a5
    800066d4:	2781                	sext.w	a5,a5
    800066d6:	00f97363          	bgeu	s2,a5,800066dc <klog_read+0x48>
    800066da:	864a                	mv	a2,s2
    800066dc:	0006091b          	sext.w	s2,a2
  uint start = total - n;
    800066e0:	9e91                	subw	a3,a3,a2

  for (uint i = 0; i < n; i++) {
    800066e2:	1602                	slli	a2,a2,0x20
    800066e4:	9201                	srli	a2,a2,0x20
    800066e6:	9626                	add	a2,a2,s1
  uint start = total - n;
    800066e8:	8726                	mv	a4,s1
    dst[i] = klog_buf.buf[(start + i) % KLOG_SIZE];
    800066ea:	00020597          	auipc	a1,0x20
    800066ee:	f3e58593          	addi	a1,a1,-194 # 80026628 <klog_buf>
    800066f2:	9e85                	subw	a3,a3,s1
    800066f4:	00e687bb          	addw	a5,a3,a4
    800066f8:	7ff7f793          	andi	a5,a5,2047
    800066fc:	97ae                	add	a5,a5,a1
    800066fe:	0187c783          	lbu	a5,24(a5)
    80006702:	00f70023          	sb	a5,0(a4)
  for (uint i = 0; i < n; i++) {
    80006706:	0705                	addi	a4,a4,1
    80006708:	fec716e3          	bne	a4,a2,800066f4 <klog_read+0x60>
  }

  release(&klog_buf.lock);
    8000670c:	00020517          	auipc	a0,0x20
    80006710:	f1c50513          	addi	a0,a0,-228 # 80026628 <klog_buf>
    80006714:	dbefa0ef          	jal	80000cd2 <release>
  return n;
    80006718:	854a                	mv	a0,s2
}
    8000671a:	60e2                	ld	ra,24(sp)
    8000671c:	6442                	ld	s0,16(sp)
    8000671e:	64a2                	ld	s1,8(sp)
    80006720:	6902                	ld	s2,0(sp)
    80006722:	6105                	addi	sp,sp,32
    80006724:	8082                	ret
    release(&klog_buf.lock);
    80006726:	00020517          	auipc	a0,0x20
    8000672a:	f0250513          	addi	a0,a0,-254 # 80026628 <klog_buf>
    8000672e:	da4fa0ef          	jal	80000cd2 <release>
    return 0;
    80006732:	4501                	li	a0,0
    80006734:	b7dd                	j	8000671a <klog_read+0x86>
    return -1;
    80006736:	557d                	li	a0,-1
    80006738:	b7cd                	j	8000671a <klog_read+0x86>
    8000673a:	557d                	li	a0,-1
}
    8000673c:	8082                	ret

000000008000673e <klog_to_user>:

int
klog_to_user(uint64 ubuf, int max_bytes)
{
    8000673e:	1101                	addi	sp,sp,-32
    80006740:	ec06                	sd	ra,24(sp)
    80006742:	e822                	sd	s0,16(sp)
    80006744:	e426                	sd	s1,8(sp)
    80006746:	1000                	addi	s0,sp,32
  if (ubuf == 0 || ubuf >= MAXVA || max_bytes <= 0)
    80006748:	fff50713          	addi	a4,a0,-1
    8000674c:	57fd                	li	a5,-1
    8000674e:	83e9                	srli	a5,a5,0x1a
    80006750:	08f77d63          	bgeu	a4,a5,800067ea <klog_to_user+0xac>
    80006754:	e04a                	sd	s2,0(sp)
    80006756:	892a                	mv	s2,a0
    80006758:	84ae                	mv	s1,a1
    8000675a:	08b05763          	blez	a1,800067e8 <klog_to_user+0xaa>
    return -1;

  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;

  acquire(&klog_copy_lock);
    8000675e:	0001f517          	auipc	a0,0x1f
    80006762:	6b250513          	addi	a0,a0,1714 # 80025e10 <klog_copy_lock>
    80006766:	ce4fa0ef          	jal	80000c4a <acquire>
  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;
    8000676a:	85a6                	mv	a1,s1
    8000676c:	6785                	lui	a5,0x1
    8000676e:	80078793          	addi	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    80006772:	0097d563          	bge	a5,s1,8000677c <klog_to_user+0x3e>
    80006776:	6585                	lui	a1,0x1
    80006778:	8005859b          	addiw	a1,a1,-2048 # 800 <_entry-0x7ffff800>
  int n = klog_read(klog_copy_buf, req);
    8000677c:	2581                	sext.w	a1,a1
    8000677e:	0001f517          	auipc	a0,0x1f
    80006782:	6aa50513          	addi	a0,a0,1706 # 80025e28 <klog_copy_buf>
    80006786:	f0fff0ef          	jal	80006694 <klog_read>
    8000678a:	84aa                	mv	s1,a0
  if (n < 0) {
    8000678c:	02054c63          	bltz	a0,800067c4 <klog_to_user+0x86>
    release(&klog_copy_lock);
    return -1;
  }

  if (n > 0) {
    80006790:	00a05d63          	blez	a0,800067aa <klog_to_user+0x6c>
    if (either_copyout(1, ubuf, klog_copy_buf, n) < 0) {
    80006794:	86aa                	mv	a3,a0
    80006796:	0001f617          	auipc	a2,0x1f
    8000679a:	69260613          	addi	a2,a2,1682 # 80025e28 <klog_copy_buf>
    8000679e:	85ca                	mv	a1,s2
    800067a0:	4505                	li	a0,1
    800067a2:	be9fb0ef          	jal	8000238a <either_copyout>
    800067a6:	02054863          	bltz	a0,800067d6 <klog_to_user+0x98>
      release(&klog_copy_lock);
      return -1;
    }
  }

  release(&klog_copy_lock);
    800067aa:	0001f517          	auipc	a0,0x1f
    800067ae:	66650513          	addi	a0,a0,1638 # 80025e10 <klog_copy_lock>
    800067b2:	d20fa0ef          	jal	80000cd2 <release>
  return n;
    800067b6:	6902                	ld	s2,0(sp)
}
    800067b8:	8526                	mv	a0,s1
    800067ba:	60e2                	ld	ra,24(sp)
    800067bc:	6442                	ld	s0,16(sp)
    800067be:	64a2                	ld	s1,8(sp)
    800067c0:	6105                	addi	sp,sp,32
    800067c2:	8082                	ret
    release(&klog_copy_lock);
    800067c4:	0001f517          	auipc	a0,0x1f
    800067c8:	64c50513          	addi	a0,a0,1612 # 80025e10 <klog_copy_lock>
    800067cc:	d06fa0ef          	jal	80000cd2 <release>
    return -1;
    800067d0:	54fd                	li	s1,-1
    800067d2:	6902                	ld	s2,0(sp)
    800067d4:	b7d5                	j	800067b8 <klog_to_user+0x7a>
      release(&klog_copy_lock);
    800067d6:	0001f517          	auipc	a0,0x1f
    800067da:	63a50513          	addi	a0,a0,1594 # 80025e10 <klog_copy_lock>
    800067de:	cf4fa0ef          	jal	80000cd2 <release>
      return -1;
    800067e2:	54fd                	li	s1,-1
    800067e4:	6902                	ld	s2,0(sp)
    800067e6:	bfc9                	j	800067b8 <klog_to_user+0x7a>
    800067e8:	6902                	ld	s2,0(sp)
    return -1;
    800067ea:	54fd                	li	s1,-1
    800067ec:	b7f1                	j	800067b8 <klog_to_user+0x7a>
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
