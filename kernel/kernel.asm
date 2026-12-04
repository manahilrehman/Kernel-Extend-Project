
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
    80000004:	bd813103          	ld	sp,-1064(sp) # 8000bbd8 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd73b7>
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
    80000198:	a8c50513          	addi	a0,a0,-1396 # 80013c20 <cons>
    8000019c:	2af000ef          	jal	80000c4a <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00014497          	auipc	s1,0x14
    800001a4:	a8048493          	addi	s1,s1,-1408 # 80013c20 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00014917          	auipc	s2,0x14
    800001ac:	b1090913          	addi	s2,s2,-1264 # 80013cb8 <cons+0x98>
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
    800001f2:	a3270713          	addi	a4,a4,-1486 # 80013c20 <cons>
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
    8000023c:	9e850513          	addi	a0,a0,-1560 # 80013c20 <cons>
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
    80000262:	a4f72d23          	sw	a5,-1446(a4) # 80013cb8 <cons+0x98>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00014517          	auipc	a0,0x14
    80000278:	9ac50513          	addi	a0,a0,-1620 # 80013c20 <cons>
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
    800002cc:	95850513          	addi	a0,a0,-1704 # 80013c20 <cons>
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
    800002f2:	93250513          	addi	a0,a0,-1742 # 80013c20 <cons>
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
    80000310:	91470713          	addi	a4,a4,-1772 # 80013c20 <cons>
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
    80000336:	8ee70713          	addi	a4,a4,-1810 # 80013c20 <cons>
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
    80000360:	95c72703          	lw	a4,-1700(a4) # 80013cb8 <cons+0x98>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00014717          	auipc	a4,0x14
    80000376:	8ae70713          	addi	a4,a4,-1874 # 80013c20 <cons>
    8000037a:	0a072783          	lw	a5,160(a4)
    8000037e:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00014497          	auipc	s1,0x14
    80000386:	89e48493          	addi	s1,s1,-1890 # 80013c20 <cons>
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
    800003c4:	00014717          	auipc	a4,0x14
    800003c8:	85c70713          	addi	a4,a4,-1956 # 80013c20 <cons>
    800003cc:	0a072783          	lw	a5,160(a4)
    800003d0:	09c72703          	lw	a4,156(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00014717          	auipc	a4,0x14
    800003de:	8ef72323          	sw	a5,-1818(a4) # 80013cc0 <cons+0xa0>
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
    800003f8:	00014797          	auipc	a5,0x14
    800003fc:	82878793          	addi	a5,a5,-2008 # 80013c20 <cons>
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
    8000041e:	8ac7a123          	sw	a2,-1886(a5) # 80013cbc <cons+0x9c>
        wakeup(&cons.r);
    80000422:	00014517          	auipc	a0,0x14
    80000426:	89650513          	addi	a0,a0,-1898 # 80013cb8 <cons+0x98>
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
    80000444:	7e050513          	addi	a0,a0,2016 # 80013c20 <cons>
    80000448:	782000ef          	jal	80000bca <initlock>

  uartinit();
    8000044c:	46a000ef          	jal	800008b6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00025797          	auipc	a5,0x25
    80000454:	b4078793          	addi	a5,a5,-1216 # 80024f90 <devsw>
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
    80000488:	540060ef          	jal	800069c8 <klog_putc>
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
    8000054e:	6aa7a783          	lw	a5,1706(a5) # 8000bbf4 <panicking>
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
    80000594:	73850513          	addi	a0,a0,1848 # 80013cc8 <pr>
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
    80000790:	4687a783          	lw	a5,1128(a5) # 8000bbf4 <panicking>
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
    800007ba:	51250513          	addi	a0,a0,1298 # 80013cc8 <pr>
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
    8000086a:	3897a723          	sw	s1,910(a5) # 8000bbf4 <panicking>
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
    8000088c:	3697a423          	sw	s1,872(a5) # 8000bbf0 <panicked>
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
    800008a6:	42650513          	addi	a0,a0,1062 # 80013cc8 <pr>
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
    800008fc:	3e850513          	addi	a0,a0,1000 # 80013ce0 <tx_lock>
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
    80000920:	3c450513          	addi	a0,a0,964 # 80013ce0 <tx_lock>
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
    8000093e:	2c290913          	addi	s2,s2,706 # 8000bbfc <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000942:	0000b997          	auipc	s3,0xb
    80000946:	2b698993          	addi	s3,s3,694 # 8000bbf8 <tx_chan>
      release(&tx_lock);
    8000094a:	00013497          	auipc	s1,0x13
    8000094e:	39648493          	addi	s1,s1,918 # 80013ce0 <tx_lock>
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
    8000099e:	34650513          	addi	a0,a0,838 # 80013ce0 <tx_lock>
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
    800009c2:	2367a783          	lw	a5,566(a5) # 8000bbf4 <panicking>
    800009c6:	cf95                	beqz	a5,80000a02 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009c8:	0000b797          	auipc	a5,0xb
    800009cc:	2287a783          	lw	a5,552(a5) # 8000bbf0 <panicked>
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
    800009f2:	2067a783          	lw	a5,518(a5) # 8000bbf4 <panicking>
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
    80000a28:	2bc50513          	addi	a0,a0,700 # 80013ce0 <tx_lock>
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
    80000a42:	2a250513          	addi	a0,a0,674 # 80013ce0 <tx_lock>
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
    80000a6a:	1807ab23          	sw	zero,406(a5) # 8000bbfc <tx_busy>
    wakeup(&tx_chan);
    80000a6e:	0000b517          	auipc	a0,0xb
    80000a72:	18a50513          	addi	a0,a0,394 # 8000bbf8 <tx_chan>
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
    80000a98:	9b478793          	addi	a5,a5,-1612 # 80027448 <end>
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
    80000ac2:	23a90913          	addi	s2,s2,570 # 80013cf8 <kmem>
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
    80000b50:	1ac50513          	addi	a0,a0,428 # 80013cf8 <kmem>
    80000b54:	076000ef          	jal	80000bca <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b58:	45c5                	li	a1,17
    80000b5a:	05ee                	slli	a1,a1,0x1b
    80000b5c:	00027517          	auipc	a0,0x27
    80000b60:	8ec50513          	addi	a0,a0,-1812 # 80027448 <end>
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
    80000b7e:	17e50513          	addi	a0,a0,382 # 80013cf8 <kmem>
    80000b82:	0c8000ef          	jal	80000c4a <acquire>
  r = kmem.freelist;
    80000b86:	00013497          	auipc	s1,0x13
    80000b8a:	18a4b483          	ld	s1,394(s1) # 80013d10 <kmem+0x18>
  if (r)
    80000b8e:	c49d                	beqz	s1,80000bbc <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b90:	609c                	ld	a5,0(s1)
    80000b92:	00013717          	auipc	a4,0x13
    80000b96:	16f73f23          	sd	a5,382(a4) # 80013d10 <kmem+0x18>
  release(&kmem.lock);
    80000b9a:	00013517          	auipc	a0,0x13
    80000b9e:	15e50513          	addi	a0,a0,350 # 80013cf8 <kmem>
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
    80000bc0:	13c50513          	addi	a0,a0,316 # 80013cf8 <kmem>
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
    80000ed0:	d3470713          	addi	a4,a4,-716 # 8000bc00 <started>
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
    80000efa:	73f040ef          	jal	80005e38 <plicinithart>
  }

  scheduler();
    80000efe:	729000ef          	jal	80001e26 <scheduler>
    consoleinit();
    80000f02:	d2eff0ef          	jal	80000430 <consoleinit>
    klog_init();
    80000f06:	269050ef          	jal	8000696e <klog_init>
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
    80000f4a:	6d5040ef          	jal	80005e1e <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000f4e:	6eb040ef          	jal	80005e38 <plicinithart>
    binit();            // buffer cache
    80000f52:	062020ef          	jal	80002fb4 <binit>
    iinit();            // inode table
    80000f56:	5b4020ef          	jal	8000350a <iinit>
    fileinit();         // file table
    80000f5a:	66a030ef          	jal	800045c4 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f5e:	7d1040ef          	jal	80005f2e <virtio_disk_init>
    shminit();          // shared memory table
    80000f62:	55a050ef          	jal	800064bc <shminit>
    rtc_init();         // real-time clock driver (Module 6)
    80000f66:	579050ef          	jal	80006cde <rtc_init>
    userinit();         // first user process
    80000f6a:	509000ef          	jal	80001c72 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000f6e:	0000b797          	auipc	a5,0xb
    80000f72:	c9278793          	addi	a5,a5,-878 # 8000bc00 <started>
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
    80000f90:	c7c7b783          	ld	a5,-900(a5) # 8000bc08 <kernel_pagetable>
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
    8000122c:	9ea7b023          	sd	a0,-1568(a5) # 8000bc08 <kernel_pagetable>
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
    80001762:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffd7bb8>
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
    80001816:	93648493          	addi	s1,s1,-1738 # 80014148 <proc>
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
    80001842:	50aa8a93          	addi	s5,s5,1290 # 8001ad48 <tickslock>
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
    800018b8:	46450513          	addi	a0,a0,1124 # 80013d18 <pid_lock>
    800018bc:	b0eff0ef          	jal	80000bca <initlock>
  initlock(&wait_lock, "wait_lock");
    800018c0:	00007597          	auipc	a1,0x7
    800018c4:	8a858593          	addi	a1,a1,-1880 # 80008168 <etext+0x168>
    800018c8:	00012517          	auipc	a0,0x12
    800018cc:	46850513          	addi	a0,a0,1128 # 80013d30 <wait_lock>
    800018d0:	afaff0ef          	jal	80000bca <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    800018d4:	00013497          	auipc	s1,0x13
    800018d8:	87448493          	addi	s1,s1,-1932 # 80014148 <proc>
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
    80001908:	444a0a13          	addi	s4,s4,1092 # 8001ad48 <tickslock>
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
    80001970:	3dc50513          	addi	a0,a0,988 # 80013d48 <cpus>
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
    80001996:	38670713          	addi	a4,a4,902 # 80013d18 <pid_lock>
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
    800019c8:	1fc7a783          	lw	a5,508(a5) # 8000bbc0 <first.1>
    800019cc:	cf85                	beqz	a5,80001a04 <forkret+0x54>
    first = 0;
    800019ce:	0000a797          	auipc	a5,0xa
    800019d2:	1e07a923          	sw	zero,498(a5) # 8000bbc0 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    800019d6:	4505                	li	a0,1
    800019d8:	0be020ef          	jal	80003a96 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    800019dc:	00006797          	auipc	a5,0x6
    800019e0:	7a478793          	addi	a5,a5,1956 # 80008180 <etext+0x180>
    800019e4:	fcf43823          	sd	a5,-48(s0)
    800019e8:	fc043c23          	sd	zero,-40(s0)
    800019ec:	fd040593          	addi	a1,s0,-48
    800019f0:	853e                	mv	a0,a5
    800019f2:	44a030ef          	jal	80004e3c <kexec>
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
    80001a54:	2c850513          	addi	a0,a0,712 # 80013d18 <pid_lock>
    80001a58:	9f2ff0ef          	jal	80000c4a <acquire>
  pid = nextpid;
    80001a5c:	0000a797          	auipc	a5,0xa
    80001a60:	16878793          	addi	a5,a5,360 # 8000bbc4 <nextpid>
    80001a64:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001a66:	0014871b          	addiw	a4,s1,1
    80001a6a:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001a6c:	00012517          	auipc	a0,0x12
    80001a70:	2ac50513          	addi	a0,a0,684 # 80013d18 <pid_lock>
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
    80001b5a:	52f040ef          	jal	80006888 <kshm_exit>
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
    80001bb2:	59a48493          	addi	s1,s1,1434 # 80014148 <proc>
    80001bb6:	00019917          	auipc	s2,0x19
    80001bba:	19290913          	addi	s2,s2,402 # 8001ad48 <tickslock>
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
    80001c86:	f8a7b723          	sd	a0,-114(a5) # 8000bc10 <initproc>
  p->cwd = namei("/");
    80001c8a:	00006517          	auipc	a0,0x6
    80001c8e:	50650513          	addi	a0,a0,1286 # 80008190 <etext+0x190>
    80001c92:	362020ef          	jal	80003ff4 <namei>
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
    80001daa:	09d020ef          	jal	80004646 <filedup>
    80001dae:	00a93023          	sd	a0,0(s2)
    80001db2:	b7f5                	j	80001d9e <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001db4:	150ab503          	ld	a0,336(s5)
    80001db8:	0f5010ef          	jal	800036ac <idup>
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
    80001de4:	f5050513          	addi	a0,a0,-176 # 80013d30 <wait_lock>
    80001de8:	e63fe0ef          	jal	80000c4a <acquire>
  np->parent = p;
    80001dec:	0359bc23          	sd	s5,56(s3)
  release(&wait_lock);
    80001df0:	00012517          	auipc	a0,0x12
    80001df4:	f4050513          	addi	a0,a0,-192 # 80013d30 <wait_lock>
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
    80001e4c:	ed070713          	addi	a4,a4,-304 # 80013d18 <pid_lock>
    80001e50:	9756                	add	a4,a4,s5
    80001e52:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001e56:	00012717          	auipc	a4,0x12
    80001e5a:	efa70713          	addi	a4,a4,-262 # 80013d50 <cpus+0x8>
    80001e5e:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001e60:	4c11                	li	s8,4
        c->proc = p;
    80001e62:	00012b17          	auipc	s6,0x12
    80001e66:	eb6b0b13          	addi	s6,s6,-330 # 80013d18 <pid_lock>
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
    80001eca:	28248493          	addi	s1,s1,642 # 80014148 <proc>
      if (p->state == RUNNABLE) {
    80001ece:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    80001ed0:	00019917          	auipc	s2,0x19
    80001ed4:	e7890913          	addi	s2,s2,-392 # 8001ad48 <tickslock>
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
    80001efe:	e1e70713          	addi	a4,a4,-482 # 80013d18 <pid_lock>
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
    80001f24:	df890913          	addi	s2,s2,-520 # 80013d18 <pid_lock>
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
    80001f3e:	e0e58593          	addi	a1,a1,-498 # 80013d48 <cpus>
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
    80002078:	0d448493          	addi	s1,s1,212 # 80014148 <proc>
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
    80002084:	cc898993          	addi	s3,s3,-824 # 8001ad48 <tickslock>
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
    800020dc:	07048493          	addi	s1,s1,112 # 80014148 <proc>
      pp->parent = initproc;
    800020e0:	0000aa17          	auipc	s4,0xa
    800020e4:	b30a0a13          	addi	s4,s4,-1232 # 8000bc10 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800020e8:	00019997          	auipc	s3,0x19
    800020ec:	c6098993          	addi	s3,s3,-928 # 8001ad48 <tickslock>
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
    80002138:	adc7b783          	ld	a5,-1316(a5) # 8000bc10 <initproc>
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
    8000215e:	52e020ef          	jal	8000468c <fileclose>
      p->ofile[fd] = 0;
    80002162:	0004b023          	sd	zero,0(s1)
    80002166:	b7fd                	j	80002154 <kexit+0x38>
  kshm_exit(p);
    80002168:	854e                	mv	a0,s3
    8000216a:	71e040ef          	jal	80006888 <kshm_exit>
  begin_op();
    8000216e:	064020ef          	jal	800041d2 <begin_op>
  iput(p->cwd);
    80002172:	1509b503          	ld	a0,336(s3)
    80002176:	766010ef          	jal	800038dc <iput>
  end_op();
    8000217a:	0e4020ef          	jal	8000425e <end_op>
  p->cwd = 0;
    8000217e:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80002182:	00012517          	auipc	a0,0x12
    80002186:	bae50513          	addi	a0,a0,-1106 # 80013d30 <wait_lock>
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
    800021b0:	b8450513          	addi	a0,a0,-1148 # 80013d30 <wait_lock>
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
    800021de:	f6e48493          	addi	s1,s1,-146 # 80014148 <proc>
    800021e2:	00019997          	auipc	s3,0x19
    800021e6:	b6698993          	addi	s3,s3,-1178 # 8001ad48 <tickslock>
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
    800022ba:	a7a50513          	addi	a0,a0,-1414 # 80013d30 <wait_lock>
    800022be:	98dfe0ef          	jal	80000c4a <acquire>
        if (pp->state == ZOMBIE) {
    800022c2:	4a15                	li	s4,5
        havekids = 1;
    800022c4:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800022c6:	00019997          	auipc	s3,0x19
    800022ca:	a8298993          	addi	s3,s3,-1406 # 8001ad48 <tickslock>
    release(&wait_lock);
    800022ce:	00012b17          	auipc	s6,0x12
    800022d2:	a62b0b13          	addi	s6,s6,-1438 # 80013d30 <wait_lock>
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
    8000230c:	a2850513          	addi	a0,a0,-1496 # 80013d30 <wait_lock>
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
    80002336:	9fe50513          	addi	a0,a0,-1538 # 80013d30 <wait_lock>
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
    8000238c:	dc048493          	addi	s1,s1,-576 # 80014148 <proc>
    80002390:	bf6d                	j	8000234a <kwait+0xb2>
      release(&wait_lock);
    80002392:	00012517          	auipc	a0,0x12
    80002396:	99e50513          	addi	a0,a0,-1634 # 80013d30 <wait_lock>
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
    80002460:	e4448493          	addi	s1,s1,-444 # 800142a0 <proc+0x158>
    80002464:	00019917          	auipc	s2,0x19
    80002468:	a3c90913          	addi	s2,s2,-1476 # 8001aea0 <bcache+0x140>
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
    800024f8:	c5448493          	addi	s1,s1,-940 # 80014148 <proc>
    800024fc:	00019997          	auipc	s3,0x19
    80002500:	84c98993          	addi	s3,s3,-1972 # 8001ad48 <tickslock>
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
    8000262e:	b1e48493          	addi	s1,s1,-1250 # 80014148 <proc>
    80002632:	00018997          	auipc	s3,0x18
    80002636:	71698993          	addi	s3,s3,1814 # 8001ad48 <tickslock>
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
    8000270a:	64250513          	addi	a0,a0,1602 # 8001ad48 <tickslock>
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
    80002726:	69e78793          	addi	a5,a5,1694 # 80005dc0 <kernelvec>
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
    800027d6:	57650513          	addi	a0,a0,1398 # 8001ad48 <tickslock>
    800027da:	c70fe0ef          	jal	80000c4a <acquire>
    ticks++;
    800027de:	00009717          	auipc	a4,0x9
    800027e2:	43a70713          	addi	a4,a4,1082 # 8000bc18 <ticks>
    800027e6:	431c                	lw	a5,0(a4)
    800027e8:	2785                	addiw	a5,a5,1
    800027ea:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800027ec:	853a                	mv	a0,a4
    800027ee:	873ff0ef          	jal	80002060 <wakeup>
    release(&tickslock);
    800027f2:	00018517          	auipc	a0,0x18
    800027f6:	55650513          	addi	a0,a0,1366 # 8001ad48 <tickslock>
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
    8000282c:	642030ef          	jal	80005e6e <plic_claim>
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
    8000284e:	345030ef          	jal	80006392 <virtio_disk_intr>
    if (irq)
    80002852:	a801                	j	80002862 <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    80002854:	85ba                	mv	a1,a4
    80002856:	00006517          	auipc	a0,0x6
    8000285a:	a2250513          	addi	a0,a0,-1502 # 80008278 <etext+0x278>
    8000285e:	ccffd0ef          	jal	8000052c <printk>
      plic_complete(irq);
    80002862:	8526                	mv	a0,s1
    80002864:	62c030ef          	jal	80005e90 <plic_complete>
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
    80002890:	53478793          	addi	a5,a5,1332 # 80005dc0 <kernelvec>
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
    80002b8e:	02100713          	li	a4,33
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
    80002cda:	07250513          	addi	a0,a0,114 # 8001ad48 <tickslock>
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
    80002cf2:	f2a9a983          	lw	s3,-214(s3) # 8000bc18 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002cf6:	00009917          	auipc	s2,0x9
    80002cfa:	f2290913          	addi	s2,s2,-222 # 8000bc18 <ticks>
    release(&tickslock);
    80002cfe:	00018497          	auipc	s1,0x18
    80002d02:	04a48493          	addi	s1,s1,74 # 8001ad48 <tickslock>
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
    80002d40:	00c50513          	addi	a0,a0,12 # 8001ad48 <tickslock>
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
    80002d5c:	ff050513          	addi	a0,a0,-16 # 8001ad48 <tickslock>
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
    80002d9e:	fae50513          	addi	a0,a0,-82 # 8001ad48 <tickslock>
    80002da2:	ea9fd0ef          	jal	80000c4a <acquire>
  xticks = ticks;
    80002da6:	00009797          	auipc	a5,0x9
    80002daa:	e727a783          	lw	a5,-398(a5) # 8000bc18 <ticks>
    80002dae:	84be                	mv	s1,a5
  release(&tickslock);
    80002db0:	00018517          	auipc	a0,0x18
    80002db4:	f9850513          	addi	a0,a0,-104 # 8001ad48 <tickslock>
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
    80002e34:	6d8030ef          	jal	8000650c <kshmget>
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
    80002e56:	7e0030ef          	jal	80006636 <kshmat>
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
    80002e78:	0fb030ef          	jal	80006772 <kshmdt>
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
    80002ea8:	44d030ef          	jal	80006af4 <klog_to_user>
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
    80002f3c:	63f030ef          	jal	80006d7a <rtc_get_time>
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

0000000080002f62 <sys_diskstat>:

/* MODULE 7: Virtio Disk Statistics */
uint64
sys_diskstat(void)
{
    80002f62:	715d                	addi	sp,sp,-80
    80002f64:	e486                	sd	ra,72(sp)
    80002f66:	e0a2                	sd	s0,64(sp)
    80002f68:	0880                	addi	s0,sp,80
  uint64 uaddr;
  struct disk_stats kst;

  argaddr(0, &uaddr);
    80002f6a:	fe840593          	addi	a1,s0,-24
    80002f6e:	4501                	li	a0,0
    80002f70:	bbbff0ef          	jal	80002b2a <argaddr>

  // Validate user-space pointer bounds against NULL, MAXVA, and uint64 wraparound.
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct disk_stats))
    80002f74:	fe843703          	ld	a4,-24(s0)
    80002f78:	177d                	addi	a4,a4,-1
    80002f7a:	4785                	li	a5,1
    80002f7c:	179a                	slli	a5,a5,0x26
    80002f7e:	fc778793          	addi	a5,a5,-57 # ffffffff9bffffc7 <end+0xffffffff1bfd8b7f>
    return -1;
    80002f82:	557d                	li	a0,-1
  if (uaddr == 0 || uaddr >= MAXVA || uaddr > MAXVA - sizeof(struct disk_stats))
    80002f84:	02e7e463          	bltu	a5,a4,80002fac <sys_diskstat+0x4a>

  if (virtio_disk_stats(&kst) < 0)
    80002f88:	fb040513          	addi	a0,s0,-80
    80002f8c:	4c4030ef          	jal	80006450 <virtio_disk_stats>
    80002f90:	87aa                	mv	a5,a0
    return -1;
    80002f92:	557d                	li	a0,-1
  if (virtio_disk_stats(&kst) < 0)
    80002f94:	0007cc63          	bltz	a5,80002fac <sys_diskstat+0x4a>

  if (either_copyout(1, uaddr, &kst, sizeof(kst)) < 0)
    80002f98:	03800693          	li	a3,56
    80002f9c:	fb040613          	addi	a2,s0,-80
    80002fa0:	fe843583          	ld	a1,-24(s0)
    80002fa4:	4505                	li	a0,1
    80002fa6:	bfcff0ef          	jal	800023a2 <either_copyout>
    80002faa:	957d                	srai	a0,a0,0x3f
    return -1;

  return 0;
}
    80002fac:	60a6                	ld	ra,72(sp)
    80002fae:	6406                	ld	s0,64(sp)
    80002fb0:	6161                	addi	sp,sp,80
    80002fb2:	8082                	ret

0000000080002fb4 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002fb4:	7179                	addi	sp,sp,-48
    80002fb6:	f406                	sd	ra,40(sp)
    80002fb8:	f022                	sd	s0,32(sp)
    80002fba:	ec26                	sd	s1,24(sp)
    80002fbc:	e84a                	sd	s2,16(sp)
    80002fbe:	e44e                	sd	s3,8(sp)
    80002fc0:	e052                	sd	s4,0(sp)
    80002fc2:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002fc4:	00005597          	auipc	a1,0x5
    80002fc8:	3f458593          	addi	a1,a1,1012 # 800083b8 <etext+0x3b8>
    80002fcc:	00018517          	auipc	a0,0x18
    80002fd0:	d9450513          	addi	a0,a0,-620 # 8001ad60 <bcache>
    80002fd4:	bf7fd0ef          	jal	80000bca <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002fd8:	00020797          	auipc	a5,0x20
    80002fdc:	d8878793          	addi	a5,a5,-632 # 80022d60 <bcache+0x8000>
    80002fe0:	00020717          	auipc	a4,0x20
    80002fe4:	fe870713          	addi	a4,a4,-24 # 80022fc8 <bcache+0x8268>
    80002fe8:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002fec:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002ff0:	00018497          	auipc	s1,0x18
    80002ff4:	d8848493          	addi	s1,s1,-632 # 8001ad78 <bcache+0x18>
    b->next = bcache.head.next;
    80002ff8:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002ffa:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002ffc:	00005a17          	auipc	s4,0x5
    80003000:	3c4a0a13          	addi	s4,s4,964 # 800083c0 <etext+0x3c0>
    b->next = bcache.head.next;
    80003004:	2b893783          	ld	a5,696(s2)
    80003008:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    8000300a:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    8000300e:	85d2                	mv	a1,s4
    80003010:	01048513          	addi	a0,s1,16
    80003014:	4a4010ef          	jal	800044b8 <initsleeplock>
    bcache.head.next->prev = b;
    80003018:	2b893783          	ld	a5,696(s2)
    8000301c:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    8000301e:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80003022:	45848493          	addi	s1,s1,1112
    80003026:	fd349fe3          	bne	s1,s3,80003004 <binit+0x50>
  }
}
    8000302a:	70a2                	ld	ra,40(sp)
    8000302c:	7402                	ld	s0,32(sp)
    8000302e:	64e2                	ld	s1,24(sp)
    80003030:	6942                	ld	s2,16(sp)
    80003032:	69a2                	ld	s3,8(sp)
    80003034:	6a02                	ld	s4,0(sp)
    80003036:	6145                	addi	sp,sp,48
    80003038:	8082                	ret

000000008000303a <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    8000303a:	7179                	addi	sp,sp,-48
    8000303c:	f406                	sd	ra,40(sp)
    8000303e:	f022                	sd	s0,32(sp)
    80003040:	ec26                	sd	s1,24(sp)
    80003042:	e84a                	sd	s2,16(sp)
    80003044:	e44e                	sd	s3,8(sp)
    80003046:	1800                	addi	s0,sp,48
    80003048:	892a                	mv	s2,a0
    8000304a:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    8000304c:	00018517          	auipc	a0,0x18
    80003050:	d1450513          	addi	a0,a0,-748 # 8001ad60 <bcache>
    80003054:	bf7fd0ef          	jal	80000c4a <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80003058:	00020497          	auipc	s1,0x20
    8000305c:	fc04b483          	ld	s1,-64(s1) # 80023018 <bcache+0x82b8>
    80003060:	00020797          	auipc	a5,0x20
    80003064:	f6878793          	addi	a5,a5,-152 # 80022fc8 <bcache+0x8268>
    80003068:	02f48b63          	beq	s1,a5,8000309e <bread+0x64>
    8000306c:	873e                	mv	a4,a5
    8000306e:	a021                	j	80003076 <bread+0x3c>
    80003070:	68a4                	ld	s1,80(s1)
    80003072:	02e48663          	beq	s1,a4,8000309e <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80003076:	449c                	lw	a5,8(s1)
    80003078:	ff279ce3          	bne	a5,s2,80003070 <bread+0x36>
    8000307c:	44dc                	lw	a5,12(s1)
    8000307e:	ff3799e3          	bne	a5,s3,80003070 <bread+0x36>
      b->refcnt++;
    80003082:	40bc                	lw	a5,64(s1)
    80003084:	2785                	addiw	a5,a5,1
    80003086:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003088:	00018517          	auipc	a0,0x18
    8000308c:	cd850513          	addi	a0,a0,-808 # 8001ad60 <bcache>
    80003090:	c43fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    80003094:	01048513          	addi	a0,s1,16
    80003098:	456010ef          	jal	800044ee <acquiresleep>
      return b;
    8000309c:	a889                	j	800030ee <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    8000309e:	00020497          	auipc	s1,0x20
    800030a2:	f724b483          	ld	s1,-142(s1) # 80023010 <bcache+0x82b0>
    800030a6:	00020797          	auipc	a5,0x20
    800030aa:	f2278793          	addi	a5,a5,-222 # 80022fc8 <bcache+0x8268>
    800030ae:	00f48863          	beq	s1,a5,800030be <bread+0x84>
    800030b2:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    800030b4:	40bc                	lw	a5,64(s1)
    800030b6:	cb91                	beqz	a5,800030ca <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    800030b8:	64a4                	ld	s1,72(s1)
    800030ba:	fee49de3          	bne	s1,a4,800030b4 <bread+0x7a>
  panic("bget: no buffers");
    800030be:	00005517          	auipc	a0,0x5
    800030c2:	30a50513          	addi	a0,a0,778 # 800083c8 <etext+0x3c8>
    800030c6:	f90fd0ef          	jal	80000856 <panic>
      b->dev = dev;
    800030ca:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    800030ce:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    800030d2:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    800030d6:	4785                	li	a5,1
    800030d8:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800030da:	00018517          	auipc	a0,0x18
    800030de:	c8650513          	addi	a0,a0,-890 # 8001ad60 <bcache>
    800030e2:	bf1fd0ef          	jal	80000cd2 <release>
      acquiresleep(&b->lock);
    800030e6:	01048513          	addi	a0,s1,16
    800030ea:	404010ef          	jal	800044ee <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    800030ee:	409c                	lw	a5,0(s1)
    800030f0:	cb89                	beqz	a5,80003102 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    800030f2:	8526                	mv	a0,s1
    800030f4:	70a2                	ld	ra,40(sp)
    800030f6:	7402                	ld	s0,32(sp)
    800030f8:	64e2                	ld	s1,24(sp)
    800030fa:	6942                	ld	s2,16(sp)
    800030fc:	69a2                	ld	s3,8(sp)
    800030fe:	6145                	addi	sp,sp,48
    80003100:	8082                	ret
    virtio_disk_rw(b, 0);
    80003102:	4581                	li	a1,0
    80003104:	8526                	mv	a0,s1
    80003106:	002030ef          	jal	80006108 <virtio_disk_rw>
    b->valid = 1;
    8000310a:	4785                	li	a5,1
    8000310c:	c09c                	sw	a5,0(s1)
  return b;
    8000310e:	b7d5                	j	800030f2 <bread+0xb8>

0000000080003110 <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    80003110:	1101                	addi	sp,sp,-32
    80003112:	ec06                	sd	ra,24(sp)
    80003114:	e822                	sd	s0,16(sp)
    80003116:	e426                	sd	s1,8(sp)
    80003118:	1000                	addi	s0,sp,32
    8000311a:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    8000311c:	0541                	addi	a0,a0,16
    8000311e:	45c010ef          	jal	8000457a <holdingsleep>
    80003122:	c911                	beqz	a0,80003136 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80003124:	4585                	li	a1,1
    80003126:	8526                	mv	a0,s1
    80003128:	7e1020ef          	jal	80006108 <virtio_disk_rw>
}
    8000312c:	60e2                	ld	ra,24(sp)
    8000312e:	6442                	ld	s0,16(sp)
    80003130:	64a2                	ld	s1,8(sp)
    80003132:	6105                	addi	sp,sp,32
    80003134:	8082                	ret
    panic("bwrite");
    80003136:	00005517          	auipc	a0,0x5
    8000313a:	2aa50513          	addi	a0,a0,682 # 800083e0 <etext+0x3e0>
    8000313e:	f18fd0ef          	jal	80000856 <panic>

0000000080003142 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80003142:	1101                	addi	sp,sp,-32
    80003144:	ec06                	sd	ra,24(sp)
    80003146:	e822                	sd	s0,16(sp)
    80003148:	e426                	sd	s1,8(sp)
    8000314a:	e04a                	sd	s2,0(sp)
    8000314c:	1000                	addi	s0,sp,32
    8000314e:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80003150:	01050913          	addi	s2,a0,16
    80003154:	854a                	mv	a0,s2
    80003156:	424010ef          	jal	8000457a <holdingsleep>
    8000315a:	c125                	beqz	a0,800031ba <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    8000315c:	854a                	mv	a0,s2
    8000315e:	3e4010ef          	jal	80004542 <releasesleep>

  acquire(&bcache.lock);
    80003162:	00018517          	auipc	a0,0x18
    80003166:	bfe50513          	addi	a0,a0,-1026 # 8001ad60 <bcache>
    8000316a:	ae1fd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    8000316e:	40bc                	lw	a5,64(s1)
    80003170:	37fd                	addiw	a5,a5,-1
    80003172:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80003174:	e79d                	bnez	a5,800031a2 <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80003176:	68b8                	ld	a4,80(s1)
    80003178:	64bc                	ld	a5,72(s1)
    8000317a:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    8000317c:	68b8                	ld	a4,80(s1)
    8000317e:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80003180:	00020797          	auipc	a5,0x20
    80003184:	be078793          	addi	a5,a5,-1056 # 80022d60 <bcache+0x8000>
    80003188:	2b87b703          	ld	a4,696(a5)
    8000318c:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    8000318e:	00020717          	auipc	a4,0x20
    80003192:	e3a70713          	addi	a4,a4,-454 # 80022fc8 <bcache+0x8268>
    80003196:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003198:	2b87b703          	ld	a4,696(a5)
    8000319c:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    8000319e:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    800031a2:	00018517          	auipc	a0,0x18
    800031a6:	bbe50513          	addi	a0,a0,-1090 # 8001ad60 <bcache>
    800031aa:	b29fd0ef          	jal	80000cd2 <release>
}
    800031ae:	60e2                	ld	ra,24(sp)
    800031b0:	6442                	ld	s0,16(sp)
    800031b2:	64a2                	ld	s1,8(sp)
    800031b4:	6902                	ld	s2,0(sp)
    800031b6:	6105                	addi	sp,sp,32
    800031b8:	8082                	ret
    panic("brelse");
    800031ba:	00005517          	auipc	a0,0x5
    800031be:	22e50513          	addi	a0,a0,558 # 800083e8 <etext+0x3e8>
    800031c2:	e94fd0ef          	jal	80000856 <panic>

00000000800031c6 <bpin>:

void
bpin(struct buf *b)
{
    800031c6:	1101                	addi	sp,sp,-32
    800031c8:	ec06                	sd	ra,24(sp)
    800031ca:	e822                	sd	s0,16(sp)
    800031cc:	e426                	sd	s1,8(sp)
    800031ce:	1000                	addi	s0,sp,32
    800031d0:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800031d2:	00018517          	auipc	a0,0x18
    800031d6:	b8e50513          	addi	a0,a0,-1138 # 8001ad60 <bcache>
    800031da:	a71fd0ef          	jal	80000c4a <acquire>
  b->refcnt++;
    800031de:	40bc                	lw	a5,64(s1)
    800031e0:	2785                	addiw	a5,a5,1
    800031e2:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800031e4:	00018517          	auipc	a0,0x18
    800031e8:	b7c50513          	addi	a0,a0,-1156 # 8001ad60 <bcache>
    800031ec:	ae7fd0ef          	jal	80000cd2 <release>
}
    800031f0:	60e2                	ld	ra,24(sp)
    800031f2:	6442                	ld	s0,16(sp)
    800031f4:	64a2                	ld	s1,8(sp)
    800031f6:	6105                	addi	sp,sp,32
    800031f8:	8082                	ret

00000000800031fa <bunpin>:

void
bunpin(struct buf *b)
{
    800031fa:	1101                	addi	sp,sp,-32
    800031fc:	ec06                	sd	ra,24(sp)
    800031fe:	e822                	sd	s0,16(sp)
    80003200:	e426                	sd	s1,8(sp)
    80003202:	1000                	addi	s0,sp,32
    80003204:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003206:	00018517          	auipc	a0,0x18
    8000320a:	b5a50513          	addi	a0,a0,-1190 # 8001ad60 <bcache>
    8000320e:	a3dfd0ef          	jal	80000c4a <acquire>
  b->refcnt--;
    80003212:	40bc                	lw	a5,64(s1)
    80003214:	37fd                	addiw	a5,a5,-1
    80003216:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003218:	00018517          	auipc	a0,0x18
    8000321c:	b4850513          	addi	a0,a0,-1208 # 8001ad60 <bcache>
    80003220:	ab3fd0ef          	jal	80000cd2 <release>
}
    80003224:	60e2                	ld	ra,24(sp)
    80003226:	6442                	ld	s0,16(sp)
    80003228:	64a2                	ld	s1,8(sp)
    8000322a:	6105                	addi	sp,sp,32
    8000322c:	8082                	ret

000000008000322e <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    8000322e:	1101                	addi	sp,sp,-32
    80003230:	ec06                	sd	ra,24(sp)
    80003232:	e822                	sd	s0,16(sp)
    80003234:	e426                	sd	s1,8(sp)
    80003236:	e04a                	sd	s2,0(sp)
    80003238:	1000                	addi	s0,sp,32
    8000323a:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    8000323c:	00d5d79b          	srliw	a5,a1,0xd
    80003240:	00020597          	auipc	a1,0x20
    80003244:	1fc5a583          	lw	a1,508(a1) # 8002343c <sb+0x1c>
    80003248:	9dbd                	addw	a1,a1,a5
    8000324a:	df1ff0ef          	jal	8000303a <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    8000324e:	0074f713          	andi	a4,s1,7
    80003252:	4785                	li	a5,1
    80003254:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80003258:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    8000325a:	90d9                	srli	s1,s1,0x36
    8000325c:	00950733          	add	a4,a0,s1
    80003260:	05874703          	lbu	a4,88(a4)
    80003264:	00e7f6b3          	and	a3,a5,a4
    80003268:	c29d                	beqz	a3,8000328e <bfree+0x60>
    8000326a:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    8000326c:	94aa                	add	s1,s1,a0
    8000326e:	fff7c793          	not	a5,a5
    80003272:	8f7d                	and	a4,a4,a5
    80003274:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003278:	108010ef          	jal	80004380 <log_write>
  brelse(bp);
    8000327c:	854a                	mv	a0,s2
    8000327e:	ec5ff0ef          	jal	80003142 <brelse>
}
    80003282:	60e2                	ld	ra,24(sp)
    80003284:	6442                	ld	s0,16(sp)
    80003286:	64a2                	ld	s1,8(sp)
    80003288:	6902                	ld	s2,0(sp)
    8000328a:	6105                	addi	sp,sp,32
    8000328c:	8082                	ret
    panic("freeing free block");
    8000328e:	00005517          	auipc	a0,0x5
    80003292:	16250513          	addi	a0,a0,354 # 800083f0 <etext+0x3f0>
    80003296:	dc0fd0ef          	jal	80000856 <panic>

000000008000329a <balloc>:
{
    8000329a:	715d                	addi	sp,sp,-80
    8000329c:	e486                	sd	ra,72(sp)
    8000329e:	e0a2                	sd	s0,64(sp)
    800032a0:	fc26                	sd	s1,56(sp)
    800032a2:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    800032a4:	00020797          	auipc	a5,0x20
    800032a8:	1807a783          	lw	a5,384(a5) # 80023424 <sb+0x4>
    800032ac:	0e078263          	beqz	a5,80003390 <balloc+0xf6>
    800032b0:	f84a                	sd	s2,48(sp)
    800032b2:	f44e                	sd	s3,40(sp)
    800032b4:	f052                	sd	s4,32(sp)
    800032b6:	ec56                	sd	s5,24(sp)
    800032b8:	e85a                	sd	s6,16(sp)
    800032ba:	e45e                	sd	s7,8(sp)
    800032bc:	e062                	sd	s8,0(sp)
    800032be:	8baa                	mv	s7,a0
    800032c0:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800032c2:	00020b17          	auipc	s6,0x20
    800032c6:	15eb0b13          	addi	s6,s6,350 # 80023420 <sb>
      m = 1 << (bi % 8);
    800032ca:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800032cc:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    800032ce:	6c09                	lui	s8,0x2
    800032d0:	a09d                	j	80003336 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    800032d2:	97ca                	add	a5,a5,s2
    800032d4:	8e55                	or	a2,a2,a3
    800032d6:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    800032da:	854a                	mv	a0,s2
    800032dc:	0a4010ef          	jal	80004380 <log_write>
        brelse(bp);
    800032e0:	854a                	mv	a0,s2
    800032e2:	e61ff0ef          	jal	80003142 <brelse>
  bp = bread(dev, bno);
    800032e6:	85a6                	mv	a1,s1
    800032e8:	855e                	mv	a0,s7
    800032ea:	d51ff0ef          	jal	8000303a <bread>
    800032ee:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800032f0:	40000613          	li	a2,1024
    800032f4:	4581                	li	a1,0
    800032f6:	05850513          	addi	a0,a0,88
    800032fa:	a11fd0ef          	jal	80000d0a <memset>
  log_write(bp);
    800032fe:	854a                	mv	a0,s2
    80003300:	080010ef          	jal	80004380 <log_write>
  brelse(bp);
    80003304:	854a                	mv	a0,s2
    80003306:	e3dff0ef          	jal	80003142 <brelse>
}
    8000330a:	7942                	ld	s2,48(sp)
    8000330c:	79a2                	ld	s3,40(sp)
    8000330e:	7a02                	ld	s4,32(sp)
    80003310:	6ae2                	ld	s5,24(sp)
    80003312:	6b42                	ld	s6,16(sp)
    80003314:	6ba2                	ld	s7,8(sp)
    80003316:	6c02                	ld	s8,0(sp)
}
    80003318:	8526                	mv	a0,s1
    8000331a:	60a6                	ld	ra,72(sp)
    8000331c:	6406                	ld	s0,64(sp)
    8000331e:	74e2                	ld	s1,56(sp)
    80003320:	6161                	addi	sp,sp,80
    80003322:	8082                	ret
    brelse(bp);
    80003324:	854a                	mv	a0,s2
    80003326:	e1dff0ef          	jal	80003142 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    8000332a:	015c0abb          	addw	s5,s8,s5
    8000332e:	004b2783          	lw	a5,4(s6)
    80003332:	04faf863          	bgeu	s5,a5,80003382 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    80003336:	40dad59b          	sraiw	a1,s5,0xd
    8000333a:	01cb2783          	lw	a5,28(s6)
    8000333e:	9dbd                	addw	a1,a1,a5
    80003340:	855e                	mv	a0,s7
    80003342:	cf9ff0ef          	jal	8000303a <bread>
    80003346:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003348:	004b2503          	lw	a0,4(s6)
    8000334c:	84d6                	mv	s1,s5
    8000334e:	4701                	li	a4,0
    80003350:	fca4fae3          	bgeu	s1,a0,80003324 <balloc+0x8a>
      m = 1 << (bi % 8);
    80003354:	00777693          	andi	a3,a4,7
    80003358:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    8000335c:	41f7579b          	sraiw	a5,a4,0x1f
    80003360:	01d7d79b          	srliw	a5,a5,0x1d
    80003364:	9fb9                	addw	a5,a5,a4
    80003366:	4037d79b          	sraiw	a5,a5,0x3
    8000336a:	00f90633          	add	a2,s2,a5
    8000336e:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    80003372:	00c6f5b3          	and	a1,a3,a2
    80003376:	ddb1                	beqz	a1,800032d2 <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003378:	2705                	addiw	a4,a4,1
    8000337a:	2485                	addiw	s1,s1,1
    8000337c:	fd471ae3          	bne	a4,s4,80003350 <balloc+0xb6>
    80003380:	b755                	j	80003324 <balloc+0x8a>
    80003382:	7942                	ld	s2,48(sp)
    80003384:	79a2                	ld	s3,40(sp)
    80003386:	7a02                	ld	s4,32(sp)
    80003388:	6ae2                	ld	s5,24(sp)
    8000338a:	6b42                	ld	s6,16(sp)
    8000338c:	6ba2                	ld	s7,8(sp)
    8000338e:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    80003390:	00005517          	auipc	a0,0x5
    80003394:	07850513          	addi	a0,a0,120 # 80008408 <etext+0x408>
    80003398:	994fd0ef          	jal	8000052c <printk>
  return 0;
    8000339c:	4481                	li	s1,0
    8000339e:	bfad                	j	80003318 <balloc+0x7e>

00000000800033a0 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800033a0:	7179                	addi	sp,sp,-48
    800033a2:	f406                	sd	ra,40(sp)
    800033a4:	f022                	sd	s0,32(sp)
    800033a6:	ec26                	sd	s1,24(sp)
    800033a8:	e84a                	sd	s2,16(sp)
    800033aa:	e44e                	sd	s3,8(sp)
    800033ac:	1800                	addi	s0,sp,48
    800033ae:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    800033b0:	47ad                	li	a5,11
    800033b2:	02b7e363          	bltu	a5,a1,800033d8 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    800033b6:	02059793          	slli	a5,a1,0x20
    800033ba:	01e7d593          	srli	a1,a5,0x1e
    800033be:	00b509b3          	add	s3,a0,a1
    800033c2:	0549a483          	lw	s1,84(s3)
    800033c6:	e0b5                	bnez	s1,8000342a <bmap+0x8a>
      addr = balloc(ip->dev);
    800033c8:	4108                	lw	a0,0(a0)
    800033ca:	ed1ff0ef          	jal	8000329a <balloc>
    800033ce:	84aa                	mv	s1,a0
      if (addr == 0)
    800033d0:	cd29                	beqz	a0,8000342a <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    800033d2:	04a9aa23          	sw	a0,84(s3)
    800033d6:	a891                	j	8000342a <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800033d8:	ff45879b          	addiw	a5,a1,-12
    800033dc:	873e                	mv	a4,a5
    800033de:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    800033e0:	0ff00793          	li	a5,255
    800033e4:	06e7e763          	bltu	a5,a4,80003452 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    800033e8:	08452483          	lw	s1,132(a0)
    800033ec:	e891                	bnez	s1,80003400 <bmap+0x60>
      addr = balloc(ip->dev);
    800033ee:	4108                	lw	a0,0(a0)
    800033f0:	eabff0ef          	jal	8000329a <balloc>
    800033f4:	84aa                	mv	s1,a0
      if (addr == 0)
    800033f6:	c915                	beqz	a0,8000342a <bmap+0x8a>
    800033f8:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800033fa:	08a92223          	sw	a0,132(s2)
    800033fe:	a011                	j	80003402 <bmap+0x62>
    80003400:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80003402:	85a6                	mv	a1,s1
    80003404:	00092503          	lw	a0,0(s2)
    80003408:	c33ff0ef          	jal	8000303a <bread>
    8000340c:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    8000340e:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    80003412:	02099713          	slli	a4,s3,0x20
    80003416:	01e75593          	srli	a1,a4,0x1e
    8000341a:	97ae                	add	a5,a5,a1
    8000341c:	89be                	mv	s3,a5
    8000341e:	4384                	lw	s1,0(a5)
    80003420:	cc89                	beqz	s1,8000343a <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80003422:	8552                	mv	a0,s4
    80003424:	d1fff0ef          	jal	80003142 <brelse>
    return addr;
    80003428:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    8000342a:	8526                	mv	a0,s1
    8000342c:	70a2                	ld	ra,40(sp)
    8000342e:	7402                	ld	s0,32(sp)
    80003430:	64e2                	ld	s1,24(sp)
    80003432:	6942                	ld	s2,16(sp)
    80003434:	69a2                	ld	s3,8(sp)
    80003436:	6145                	addi	sp,sp,48
    80003438:	8082                	ret
      addr = balloc(ip->dev);
    8000343a:	00092503          	lw	a0,0(s2)
    8000343e:	e5dff0ef          	jal	8000329a <balloc>
    80003442:	84aa                	mv	s1,a0
      if (addr) {
    80003444:	dd79                	beqz	a0,80003422 <bmap+0x82>
        a[bn] = addr;
    80003446:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    8000344a:	8552                	mv	a0,s4
    8000344c:	735000ef          	jal	80004380 <log_write>
    80003450:	bfc9                	j	80003422 <bmap+0x82>
    80003452:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003454:	00005517          	auipc	a0,0x5
    80003458:	fcc50513          	addi	a0,a0,-52 # 80008420 <etext+0x420>
    8000345c:	bfafd0ef          	jal	80000856 <panic>

0000000080003460 <iget>:
{
    80003460:	7179                	addi	sp,sp,-48
    80003462:	f406                	sd	ra,40(sp)
    80003464:	f022                	sd	s0,32(sp)
    80003466:	ec26                	sd	s1,24(sp)
    80003468:	e84a                	sd	s2,16(sp)
    8000346a:	e44e                	sd	s3,8(sp)
    8000346c:	e052                	sd	s4,0(sp)
    8000346e:	1800                	addi	s0,sp,48
    80003470:	892a                	mv	s2,a0
    80003472:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003474:	00020517          	auipc	a0,0x20
    80003478:	fcc50513          	addi	a0,a0,-52 # 80023440 <itable>
    8000347c:	fcefd0ef          	jal	80000c4a <acquire>
  empty = 0;
    80003480:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80003482:	00020497          	auipc	s1,0x20
    80003486:	fd648493          	addi	s1,s1,-42 # 80023458 <itable+0x18>
    8000348a:	00022697          	auipc	a3,0x22
    8000348e:	a5e68693          	addi	a3,a3,-1442 # 80024ee8 <log>
    80003492:	a809                	j	800034a4 <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    80003494:	e781                	bnez	a5,8000349c <iget+0x3c>
    80003496:	00099363          	bnez	s3,8000349c <iget+0x3c>
      empty = ip;
    8000349a:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    8000349c:	08848493          	addi	s1,s1,136
    800034a0:	02d48563          	beq	s1,a3,800034ca <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    800034a4:	449c                	lw	a5,8(s1)
    800034a6:	fef057e3          	blez	a5,80003494 <iget+0x34>
    800034aa:	4098                	lw	a4,0(s1)
    800034ac:	ff2718e3          	bne	a4,s2,8000349c <iget+0x3c>
    800034b0:	40d8                	lw	a4,4(s1)
    800034b2:	ff4715e3          	bne	a4,s4,8000349c <iget+0x3c>
      ip->ref++;
    800034b6:	2785                	addiw	a5,a5,1
    800034b8:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800034ba:	00020517          	auipc	a0,0x20
    800034be:	f8650513          	addi	a0,a0,-122 # 80023440 <itable>
    800034c2:	811fd0ef          	jal	80000cd2 <release>
      return ip;
    800034c6:	89a6                	mv	s3,s1
    800034c8:	a015                	j	800034ec <iget+0x8c>
  if (empty == 0)
    800034ca:	02098a63          	beqz	s3,800034fe <iget+0x9e>
  ip->dev = dev;
    800034ce:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    800034d2:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    800034d6:	4785                	li	a5,1
    800034d8:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    800034dc:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    800034e0:	00020517          	auipc	a0,0x20
    800034e4:	f6050513          	addi	a0,a0,-160 # 80023440 <itable>
    800034e8:	feafd0ef          	jal	80000cd2 <release>
}
    800034ec:	854e                	mv	a0,s3
    800034ee:	70a2                	ld	ra,40(sp)
    800034f0:	7402                	ld	s0,32(sp)
    800034f2:	64e2                	ld	s1,24(sp)
    800034f4:	6942                	ld	s2,16(sp)
    800034f6:	69a2                	ld	s3,8(sp)
    800034f8:	6a02                	ld	s4,0(sp)
    800034fa:	6145                	addi	sp,sp,48
    800034fc:	8082                	ret
    panic("iget: no inodes");
    800034fe:	00005517          	auipc	a0,0x5
    80003502:	f3a50513          	addi	a0,a0,-198 # 80008438 <etext+0x438>
    80003506:	b50fd0ef          	jal	80000856 <panic>

000000008000350a <iinit>:
{
    8000350a:	7179                	addi	sp,sp,-48
    8000350c:	f406                	sd	ra,40(sp)
    8000350e:	f022                	sd	s0,32(sp)
    80003510:	ec26                	sd	s1,24(sp)
    80003512:	e84a                	sd	s2,16(sp)
    80003514:	e44e                	sd	s3,8(sp)
    80003516:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003518:	00005597          	auipc	a1,0x5
    8000351c:	f3058593          	addi	a1,a1,-208 # 80008448 <etext+0x448>
    80003520:	00020517          	auipc	a0,0x20
    80003524:	f2050513          	addi	a0,a0,-224 # 80023440 <itable>
    80003528:	ea2fd0ef          	jal	80000bca <initlock>
  for (i = 0; i < NINODE; i++) {
    8000352c:	00020497          	auipc	s1,0x20
    80003530:	f3c48493          	addi	s1,s1,-196 # 80023468 <itable+0x28>
    80003534:	00022997          	auipc	s3,0x22
    80003538:	9c498993          	addi	s3,s3,-1596 # 80024ef8 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    8000353c:	00005917          	auipc	s2,0x5
    80003540:	f1490913          	addi	s2,s2,-236 # 80008450 <etext+0x450>
    80003544:	85ca                	mv	a1,s2
    80003546:	8526                	mv	a0,s1
    80003548:	771000ef          	jal	800044b8 <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    8000354c:	08848493          	addi	s1,s1,136
    80003550:	ff349ae3          	bne	s1,s3,80003544 <iinit+0x3a>
}
    80003554:	70a2                	ld	ra,40(sp)
    80003556:	7402                	ld	s0,32(sp)
    80003558:	64e2                	ld	s1,24(sp)
    8000355a:	6942                	ld	s2,16(sp)
    8000355c:	69a2                	ld	s3,8(sp)
    8000355e:	6145                	addi	sp,sp,48
    80003560:	8082                	ret

0000000080003562 <ialloc>:
{
    80003562:	7139                	addi	sp,sp,-64
    80003564:	fc06                	sd	ra,56(sp)
    80003566:	f822                	sd	s0,48(sp)
    80003568:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    8000356a:	00020717          	auipc	a4,0x20
    8000356e:	ec272703          	lw	a4,-318(a4) # 8002342c <sb+0xc>
    80003572:	4785                	li	a5,1
    80003574:	06e7f063          	bgeu	a5,a4,800035d4 <ialloc+0x72>
    80003578:	f426                	sd	s1,40(sp)
    8000357a:	f04a                	sd	s2,32(sp)
    8000357c:	ec4e                	sd	s3,24(sp)
    8000357e:	e852                	sd	s4,16(sp)
    80003580:	e456                	sd	s5,8(sp)
    80003582:	e05a                	sd	s6,0(sp)
    80003584:	8aaa                	mv	s5,a0
    80003586:	8b2e                	mv	s6,a1
    80003588:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    8000358a:	00020a17          	auipc	s4,0x20
    8000358e:	e96a0a13          	addi	s4,s4,-362 # 80023420 <sb>
    80003592:	00395593          	srli	a1,s2,0x3
    80003596:	018a2783          	lw	a5,24(s4)
    8000359a:	9dbd                	addw	a1,a1,a5
    8000359c:	8556                	mv	a0,s5
    8000359e:	a9dff0ef          	jal	8000303a <bread>
    800035a2:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    800035a4:	05850993          	addi	s3,a0,88
    800035a8:	00797793          	andi	a5,s2,7
    800035ac:	079e                	slli	a5,a5,0x7
    800035ae:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    800035b0:	00099783          	lh	a5,0(s3)
    800035b4:	cb9d                	beqz	a5,800035ea <ialloc+0x88>
    brelse(bp);
    800035b6:	b8dff0ef          	jal	80003142 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    800035ba:	0905                	addi	s2,s2,1
    800035bc:	00ca2703          	lw	a4,12(s4)
    800035c0:	0009079b          	sext.w	a5,s2
    800035c4:	fce7e7e3          	bltu	a5,a4,80003592 <ialloc+0x30>
    800035c8:	74a2                	ld	s1,40(sp)
    800035ca:	7902                	ld	s2,32(sp)
    800035cc:	69e2                	ld	s3,24(sp)
    800035ce:	6a42                	ld	s4,16(sp)
    800035d0:	6aa2                	ld	s5,8(sp)
    800035d2:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    800035d4:	00005517          	auipc	a0,0x5
    800035d8:	e8450513          	addi	a0,a0,-380 # 80008458 <etext+0x458>
    800035dc:	f51fc0ef          	jal	8000052c <printk>
  return 0;
    800035e0:	4501                	li	a0,0
}
    800035e2:	70e2                	ld	ra,56(sp)
    800035e4:	7442                	ld	s0,48(sp)
    800035e6:	6121                	addi	sp,sp,64
    800035e8:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800035ea:	08000613          	li	a2,128
    800035ee:	4581                	li	a1,0
    800035f0:	854e                	mv	a0,s3
    800035f2:	f18fd0ef          	jal	80000d0a <memset>
      dip->type = type;
    800035f6:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    800035fa:	8526                	mv	a0,s1
    800035fc:	585000ef          	jal	80004380 <log_write>
      brelse(bp);
    80003600:	8526                	mv	a0,s1
    80003602:	b41ff0ef          	jal	80003142 <brelse>
      return iget(dev, inum);
    80003606:	0009059b          	sext.w	a1,s2
    8000360a:	8556                	mv	a0,s5
    8000360c:	e55ff0ef          	jal	80003460 <iget>
    80003610:	74a2                	ld	s1,40(sp)
    80003612:	7902                	ld	s2,32(sp)
    80003614:	69e2                	ld	s3,24(sp)
    80003616:	6a42                	ld	s4,16(sp)
    80003618:	6aa2                	ld	s5,8(sp)
    8000361a:	6b02                	ld	s6,0(sp)
    8000361c:	b7d9                	j	800035e2 <ialloc+0x80>

000000008000361e <iupdate>:
{
    8000361e:	1101                	addi	sp,sp,-32
    80003620:	ec06                	sd	ra,24(sp)
    80003622:	e822                	sd	s0,16(sp)
    80003624:	e426                	sd	s1,8(sp)
    80003626:	e04a                	sd	s2,0(sp)
    80003628:	1000                	addi	s0,sp,32
    8000362a:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000362c:	415c                	lw	a5,4(a0)
    8000362e:	0037d79b          	srliw	a5,a5,0x3
    80003632:	00020597          	auipc	a1,0x20
    80003636:	e065a583          	lw	a1,-506(a1) # 80023438 <sb+0x18>
    8000363a:	9dbd                	addw	a1,a1,a5
    8000363c:	4108                	lw	a0,0(a0)
    8000363e:	9fdff0ef          	jal	8000303a <bread>
    80003642:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003644:	05850793          	addi	a5,a0,88
    80003648:	40d8                	lw	a4,4(s1)
    8000364a:	8b1d                	andi	a4,a4,7
    8000364c:	071e                	slli	a4,a4,0x7
    8000364e:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003650:	04449703          	lh	a4,68(s1)
    80003654:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003658:	04649703          	lh	a4,70(s1)
    8000365c:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003660:	04849703          	lh	a4,72(s1)
    80003664:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003668:	04a49703          	lh	a4,74(s1)
    8000366c:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003670:	44f8                	lw	a4,76(s1)
    80003672:	c798                	sw	a4,8(a5)
  dip->uid = ip->uid;
    80003674:	05049703          	lh	a4,80(s1)
    80003678:	00e79623          	sh	a4,12(a5)
  dip->mode = ip->mode;
    8000367c:	05249703          	lh	a4,82(s1)
    80003680:	00e79723          	sh	a4,14(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003684:	03400613          	li	a2,52
    80003688:	05448593          	addi	a1,s1,84
    8000368c:	01078513          	addi	a0,a5,16
    80003690:	edafd0ef          	jal	80000d6a <memmove>
  log_write(bp);
    80003694:	854a                	mv	a0,s2
    80003696:	4eb000ef          	jal	80004380 <log_write>
  brelse(bp);
    8000369a:	854a                	mv	a0,s2
    8000369c:	aa7ff0ef          	jal	80003142 <brelse>
}
    800036a0:	60e2                	ld	ra,24(sp)
    800036a2:	6442                	ld	s0,16(sp)
    800036a4:	64a2                	ld	s1,8(sp)
    800036a6:	6902                	ld	s2,0(sp)
    800036a8:	6105                	addi	sp,sp,32
    800036aa:	8082                	ret

00000000800036ac <idup>:
{
    800036ac:	1101                	addi	sp,sp,-32
    800036ae:	ec06                	sd	ra,24(sp)
    800036b0:	e822                	sd	s0,16(sp)
    800036b2:	e426                	sd	s1,8(sp)
    800036b4:	1000                	addi	s0,sp,32
    800036b6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800036b8:	00020517          	auipc	a0,0x20
    800036bc:	d8850513          	addi	a0,a0,-632 # 80023440 <itable>
    800036c0:	d8afd0ef          	jal	80000c4a <acquire>
  ip->ref++;
    800036c4:	449c                	lw	a5,8(s1)
    800036c6:	2785                	addiw	a5,a5,1
    800036c8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800036ca:	00020517          	auipc	a0,0x20
    800036ce:	d7650513          	addi	a0,a0,-650 # 80023440 <itable>
    800036d2:	e00fd0ef          	jal	80000cd2 <release>
}
    800036d6:	8526                	mv	a0,s1
    800036d8:	60e2                	ld	ra,24(sp)
    800036da:	6442                	ld	s0,16(sp)
    800036dc:	64a2                	ld	s1,8(sp)
    800036de:	6105                	addi	sp,sp,32
    800036e0:	8082                	ret

00000000800036e2 <ilock>:
{
    800036e2:	1101                	addi	sp,sp,-32
    800036e4:	ec06                	sd	ra,24(sp)
    800036e6:	e822                	sd	s0,16(sp)
    800036e8:	e426                	sd	s1,8(sp)
    800036ea:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    800036ec:	cd19                	beqz	a0,8000370a <ilock+0x28>
    800036ee:	84aa                	mv	s1,a0
    800036f0:	451c                	lw	a5,8(a0)
    800036f2:	00f05c63          	blez	a5,8000370a <ilock+0x28>
  acquiresleep(&ip->lock);
    800036f6:	0541                	addi	a0,a0,16
    800036f8:	5f7000ef          	jal	800044ee <acquiresleep>
  if (ip->valid == 0) {
    800036fc:	40bc                	lw	a5,64(s1)
    800036fe:	cf89                	beqz	a5,80003718 <ilock+0x36>
}
    80003700:	60e2                	ld	ra,24(sp)
    80003702:	6442                	ld	s0,16(sp)
    80003704:	64a2                	ld	s1,8(sp)
    80003706:	6105                	addi	sp,sp,32
    80003708:	8082                	ret
    8000370a:	e04a                	sd	s2,0(sp)
    panic("ilock");
    8000370c:	00005517          	auipc	a0,0x5
    80003710:	d6450513          	addi	a0,a0,-668 # 80008470 <etext+0x470>
    80003714:	942fd0ef          	jal	80000856 <panic>
    80003718:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000371a:	40dc                	lw	a5,4(s1)
    8000371c:	0037d79b          	srliw	a5,a5,0x3
    80003720:	00020597          	auipc	a1,0x20
    80003724:	d185a583          	lw	a1,-744(a1) # 80023438 <sb+0x18>
    80003728:	9dbd                	addw	a1,a1,a5
    8000372a:	4088                	lw	a0,0(s1)
    8000372c:	90fff0ef          	jal	8000303a <bread>
    80003730:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003732:	05850593          	addi	a1,a0,88
    80003736:	40dc                	lw	a5,4(s1)
    80003738:	8b9d                	andi	a5,a5,7
    8000373a:	079e                	slli	a5,a5,0x7
    8000373c:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000373e:	00059783          	lh	a5,0(a1)
    80003742:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003746:	00259783          	lh	a5,2(a1)
    8000374a:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000374e:	00459783          	lh	a5,4(a1)
    80003752:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003756:	00659783          	lh	a5,6(a1)
    8000375a:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000375e:	459c                	lw	a5,8(a1)
    80003760:	c4fc                	sw	a5,76(s1)
    ip->uid = dip->uid;
    80003762:	00c59783          	lh	a5,12(a1)
    80003766:	04f49823          	sh	a5,80(s1)
    ip->mode = dip->mode;
    8000376a:	00e59783          	lh	a5,14(a1)
    8000376e:	04f49923          	sh	a5,82(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003772:	03400613          	li	a2,52
    80003776:	05c1                	addi	a1,a1,16
    80003778:	05448513          	addi	a0,s1,84
    8000377c:	deefd0ef          	jal	80000d6a <memmove>
    brelse(bp);
    80003780:	854a                	mv	a0,s2
    80003782:	9c1ff0ef          	jal	80003142 <brelse>
    ip->valid = 1;
    80003786:	4785                	li	a5,1
    80003788:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    8000378a:	04449783          	lh	a5,68(s1)
    8000378e:	c399                	beqz	a5,80003794 <ilock+0xb2>
    80003790:	6902                	ld	s2,0(sp)
    80003792:	b7bd                	j	80003700 <ilock+0x1e>
      panic("ilock: no type");
    80003794:	00005517          	auipc	a0,0x5
    80003798:	ce450513          	addi	a0,a0,-796 # 80008478 <etext+0x478>
    8000379c:	8bafd0ef          	jal	80000856 <panic>

00000000800037a0 <iunlock>:
{
    800037a0:	1101                	addi	sp,sp,-32
    800037a2:	ec06                	sd	ra,24(sp)
    800037a4:	e822                	sd	s0,16(sp)
    800037a6:	e426                	sd	s1,8(sp)
    800037a8:	e04a                	sd	s2,0(sp)
    800037aa:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800037ac:	c505                	beqz	a0,800037d4 <iunlock+0x34>
    800037ae:	84aa                	mv	s1,a0
    800037b0:	01050913          	addi	s2,a0,16
    800037b4:	854a                	mv	a0,s2
    800037b6:	5c5000ef          	jal	8000457a <holdingsleep>
    800037ba:	cd09                	beqz	a0,800037d4 <iunlock+0x34>
    800037bc:	449c                	lw	a5,8(s1)
    800037be:	00f05b63          	blez	a5,800037d4 <iunlock+0x34>
  releasesleep(&ip->lock);
    800037c2:	854a                	mv	a0,s2
    800037c4:	57f000ef          	jal	80004542 <releasesleep>
}
    800037c8:	60e2                	ld	ra,24(sp)
    800037ca:	6442                	ld	s0,16(sp)
    800037cc:	64a2                	ld	s1,8(sp)
    800037ce:	6902                	ld	s2,0(sp)
    800037d0:	6105                	addi	sp,sp,32
    800037d2:	8082                	ret
    panic("iunlock");
    800037d4:	00005517          	auipc	a0,0x5
    800037d8:	cb450513          	addi	a0,a0,-844 # 80008488 <etext+0x488>
    800037dc:	87afd0ef          	jal	80000856 <panic>

00000000800037e0 <check_perm>:
{
    800037e0:	1101                	addi	sp,sp,-32
    800037e2:	ec06                	sd	ra,24(sp)
    800037e4:	e822                	sd	s0,16(sp)
    800037e6:	e426                	sd	s1,8(sp)
    800037e8:	e04a                	sd	s2,0(sp)
    800037ea:	1000                	addi	s0,sp,32
    800037ec:	892a                	mv	s2,a0
    800037ee:	84ae                	mv	s1,a1
  struct proc *p = myproc();
    800037f0:	98efe0ef          	jal	8000197e <myproc>
  if (p == 0)
    800037f4:	cd0d                	beqz	a0,8000382e <check_perm+0x4e>
  if (p->uid == 0) {
    800037f6:	1a852783          	lw	a5,424(a0)
    800037fa:	ef89                	bnez	a5,80003814 <check_perm+0x34>
    if (mask & PERM_EXEC) {
    800037fc:	0014f513          	andi	a0,s1,1
    80003800:	c51d                	beqz	a0,8000382e <check_perm+0x4e>
      if ((ip->mode & 0111) == 0)
    80003802:	05295503          	lhu	a0,82(s2)
    80003806:	04957513          	andi	a0,a0,73
    8000380a:	00153513          	seqz	a0,a0
    8000380e:	40a0053b          	negw	a0,a0
    80003812:	a831                	j	8000382e <check_perm+0x4e>
  if (p->uid == ip->uid) {
    80003814:	05091703          	lh	a4,80(s2)
    80003818:	02f70163          	beq	a4,a5,8000383a <check_perm+0x5a>
    effective_bits = ip->mode & 07;
    8000381c:	05295503          	lhu	a0,82(s2)
    80003820:	891d                	andi	a0,a0,7
  if ((effective_bits & mask) == mask)
    80003822:	8d65                	and	a0,a0,s1
    80003824:	8d05                	sub	a0,a0,s1
    80003826:	00a03533          	snez	a0,a0
    8000382a:	40a0053b          	negw	a0,a0
}
    8000382e:	60e2                	ld	ra,24(sp)
    80003830:	6442                	ld	s0,16(sp)
    80003832:	64a2                	ld	s1,8(sp)
    80003834:	6902                	ld	s2,0(sp)
    80003836:	6105                	addi	sp,sp,32
    80003838:	8082                	ret
    effective_bits = (ip->mode >> 6) & 07;
    8000383a:	05291503          	lh	a0,82(s2)
    8000383e:	03751793          	slli	a5,a0,0x37
    80003842:	03d7d513          	srli	a0,a5,0x3d
    80003846:	bff1                	j	80003822 <check_perm+0x42>

0000000080003848 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003848:	7179                	addi	sp,sp,-48
    8000384a:	f406                	sd	ra,40(sp)
    8000384c:	f022                	sd	s0,32(sp)
    8000384e:	ec26                	sd	s1,24(sp)
    80003850:	e84a                	sd	s2,16(sp)
    80003852:	e44e                	sd	s3,8(sp)
    80003854:	1800                	addi	s0,sp,48
    80003856:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003858:	05450493          	addi	s1,a0,84
    8000385c:	08450913          	addi	s2,a0,132
    80003860:	a021                	j	80003868 <itrunc+0x20>
    80003862:	0491                	addi	s1,s1,4
    80003864:	01248b63          	beq	s1,s2,8000387a <itrunc+0x32>
    if (ip->addrs[i]) {
    80003868:	408c                	lw	a1,0(s1)
    8000386a:	dde5                	beqz	a1,80003862 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    8000386c:	0009a503          	lw	a0,0(s3)
    80003870:	9bfff0ef          	jal	8000322e <bfree>
      ip->addrs[i] = 0;
    80003874:	0004a023          	sw	zero,0(s1)
    80003878:	b7ed                	j	80003862 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    8000387a:	0849a583          	lw	a1,132(s3)
    8000387e:	ed89                	bnez	a1,80003898 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003880:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003884:	854e                	mv	a0,s3
    80003886:	d99ff0ef          	jal	8000361e <iupdate>
}
    8000388a:	70a2                	ld	ra,40(sp)
    8000388c:	7402                	ld	s0,32(sp)
    8000388e:	64e2                	ld	s1,24(sp)
    80003890:	6942                	ld	s2,16(sp)
    80003892:	69a2                	ld	s3,8(sp)
    80003894:	6145                	addi	sp,sp,48
    80003896:	8082                	ret
    80003898:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000389a:	0009a503          	lw	a0,0(s3)
    8000389e:	f9cff0ef          	jal	8000303a <bread>
    800038a2:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    800038a4:	05850493          	addi	s1,a0,88
    800038a8:	45850913          	addi	s2,a0,1112
    800038ac:	a021                	j	800038b4 <itrunc+0x6c>
    800038ae:	0491                	addi	s1,s1,4
    800038b0:	01248963          	beq	s1,s2,800038c2 <itrunc+0x7a>
      if (a[j])
    800038b4:	408c                	lw	a1,0(s1)
    800038b6:	dde5                	beqz	a1,800038ae <itrunc+0x66>
        bfree(ip->dev, a[j]);
    800038b8:	0009a503          	lw	a0,0(s3)
    800038bc:	973ff0ef          	jal	8000322e <bfree>
    800038c0:	b7fd                	j	800038ae <itrunc+0x66>
    brelse(bp);
    800038c2:	8552                	mv	a0,s4
    800038c4:	87fff0ef          	jal	80003142 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    800038c8:	0849a583          	lw	a1,132(s3)
    800038cc:	0009a503          	lw	a0,0(s3)
    800038d0:	95fff0ef          	jal	8000322e <bfree>
    ip->addrs[NDIRECT] = 0;
    800038d4:	0809a223          	sw	zero,132(s3)
    800038d8:	6a02                	ld	s4,0(sp)
    800038da:	b75d                	j	80003880 <itrunc+0x38>

00000000800038dc <iput>:
{
    800038dc:	7179                	addi	sp,sp,-48
    800038de:	f406                	sd	ra,40(sp)
    800038e0:	f022                	sd	s0,32(sp)
    800038e2:	ec26                	sd	s1,24(sp)
    800038e4:	1800                	addi	s0,sp,48
    800038e6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800038e8:	00020517          	auipc	a0,0x20
    800038ec:	b5850513          	addi	a0,a0,-1192 # 80023440 <itable>
    800038f0:	b5afd0ef          	jal	80000c4a <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800038f4:	449c                	lw	a5,8(s1)
    800038f6:	4705                	li	a4,1
    800038f8:	00e78f63          	beq	a5,a4,80003916 <iput+0x3a>
  ip->ref--;
    800038fc:	37fd                	addiw	a5,a5,-1
    800038fe:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003900:	00020517          	auipc	a0,0x20
    80003904:	b4050513          	addi	a0,a0,-1216 # 80023440 <itable>
    80003908:	bcafd0ef          	jal	80000cd2 <release>
}
    8000390c:	70a2                	ld	ra,40(sp)
    8000390e:	7402                	ld	s0,32(sp)
    80003910:	64e2                	ld	s1,24(sp)
    80003912:	6145                	addi	sp,sp,48
    80003914:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003916:	40b8                	lw	a4,64(s1)
    80003918:	d375                	beqz	a4,800038fc <iput+0x20>
    8000391a:	e84a                	sd	s2,16(sp)
    8000391c:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    8000391e:	0004aa03          	lw	s4,0(s1)
    80003922:	0044a903          	lw	s2,4(s1)
  if (last) {
    80003926:	04a49703          	lh	a4,74(s1)
    8000392a:	ef3d                	bnez	a4,800039a8 <iput+0xcc>
    8000392c:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    8000392e:	01048793          	addi	a5,s1,16
    80003932:	89be                	mv	s3,a5
    80003934:	853e                	mv	a0,a5
    80003936:	3b9000ef          	jal	800044ee <acquiresleep>
    release(&itable.lock);
    8000393a:	00020517          	auipc	a0,0x20
    8000393e:	b0650513          	addi	a0,a0,-1274 # 80023440 <itable>
    80003942:	b90fd0ef          	jal	80000cd2 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    80003946:	8526                	mv	a0,s1
    80003948:	f01ff0ef          	jal	80003848 <itrunc>
    ip->valid = 0;
    8000394c:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003950:	854e                	mv	a0,s3
    80003952:	3f1000ef          	jal	80004542 <releasesleep>
    acquire(&itable.lock);
    80003956:	00020517          	auipc	a0,0x20
    8000395a:	aea50513          	addi	a0,a0,-1302 # 80023440 <itable>
    8000395e:	aecfd0ef          	jal	80000c4a <acquire>
  ip->ref--;
    80003962:	449c                	lw	a5,8(s1)
    80003964:	37fd                	addiw	a5,a5,-1
    80003966:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003968:	00020517          	auipc	a0,0x20
    8000396c:	ad850513          	addi	a0,a0,-1320 # 80023440 <itable>
    80003970:	b62fd0ef          	jal	80000cd2 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003974:	0039579b          	srliw	a5,s2,0x3
    80003978:	00020597          	auipc	a1,0x20
    8000397c:	ac05a583          	lw	a1,-1344(a1) # 80023438 <sb+0x18>
    80003980:	9dbd                	addw	a1,a1,a5
    80003982:	8552                	mv	a0,s4
    80003984:	eb6ff0ef          	jal	8000303a <bread>
    80003988:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    8000398a:	00797793          	andi	a5,s2,7
  dip->type = 0;
    8000398e:	079e                	slli	a5,a5,0x7
    80003990:	97aa                	add	a5,a5,a0
    80003992:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    80003996:	1eb000ef          	jal	80004380 <log_write>
  brelse(bp);
    8000399a:	8526                	mv	a0,s1
    8000399c:	fa6ff0ef          	jal	80003142 <brelse>
}
    800039a0:	6942                	ld	s2,16(sp)
    800039a2:	69a2                	ld	s3,8(sp)
    800039a4:	6a02                	ld	s4,0(sp)
    800039a6:	b79d                	j	8000390c <iput+0x30>
    800039a8:	6942                	ld	s2,16(sp)
    800039aa:	6a02                	ld	s4,0(sp)
    800039ac:	bf81                	j	800038fc <iput+0x20>

00000000800039ae <iunlockput>:
{
    800039ae:	1101                	addi	sp,sp,-32
    800039b0:	ec06                	sd	ra,24(sp)
    800039b2:	e822                	sd	s0,16(sp)
    800039b4:	e426                	sd	s1,8(sp)
    800039b6:	1000                	addi	s0,sp,32
    800039b8:	84aa                	mv	s1,a0
  iunlock(ip);
    800039ba:	de7ff0ef          	jal	800037a0 <iunlock>
  iput(ip);
    800039be:	8526                	mv	a0,s1
    800039c0:	f1dff0ef          	jal	800038dc <iput>
}
    800039c4:	60e2                	ld	ra,24(sp)
    800039c6:	6442                	ld	s0,16(sp)
    800039c8:	64a2                	ld	s1,8(sp)
    800039ca:	6105                	addi	sp,sp,32
    800039cc:	8082                	ret

00000000800039ce <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800039ce:	00020717          	auipc	a4,0x20
    800039d2:	a5e72703          	lw	a4,-1442(a4) # 8002342c <sb+0xc>
    800039d6:	4785                	li	a5,1
    800039d8:	0ae7fe63          	bgeu	a5,a4,80003a94 <ireclaim+0xc6>
{
    800039dc:	7139                	addi	sp,sp,-64
    800039de:	fc06                	sd	ra,56(sp)
    800039e0:	f822                	sd	s0,48(sp)
    800039e2:	f426                	sd	s1,40(sp)
    800039e4:	f04a                	sd	s2,32(sp)
    800039e6:	ec4e                	sd	s3,24(sp)
    800039e8:	e852                	sd	s4,16(sp)
    800039ea:	e456                	sd	s5,8(sp)
    800039ec:	e05a                	sd	s6,0(sp)
    800039ee:	0080                	addi	s0,sp,64
    800039f0:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800039f2:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800039f4:	00020a17          	auipc	s4,0x20
    800039f8:	a2ca0a13          	addi	s4,s4,-1492 # 80023420 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    800039fc:	00005b17          	auipc	s6,0x5
    80003a00:	a94b0b13          	addi	s6,s6,-1388 # 80008490 <etext+0x490>
    80003a04:	a099                	j	80003a4a <ireclaim+0x7c>
    80003a06:	85ce                	mv	a1,s3
    80003a08:	855a                	mv	a0,s6
    80003a0a:	b23fc0ef          	jal	8000052c <printk>
      ip = iget(dev, inum);
    80003a0e:	85ce                	mv	a1,s3
    80003a10:	8556                	mv	a0,s5
    80003a12:	a4fff0ef          	jal	80003460 <iget>
    80003a16:	89aa                	mv	s3,a0
    brelse(bp);
    80003a18:	854a                	mv	a0,s2
    80003a1a:	f28ff0ef          	jal	80003142 <brelse>
    if (ip) {
    80003a1e:	00098f63          	beqz	s3,80003a3c <ireclaim+0x6e>
      begin_op();
    80003a22:	7b0000ef          	jal	800041d2 <begin_op>
      ilock(ip);
    80003a26:	854e                	mv	a0,s3
    80003a28:	cbbff0ef          	jal	800036e2 <ilock>
      iunlock(ip);
    80003a2c:	854e                	mv	a0,s3
    80003a2e:	d73ff0ef          	jal	800037a0 <iunlock>
      iput(ip);
    80003a32:	854e                	mv	a0,s3
    80003a34:	ea9ff0ef          	jal	800038dc <iput>
      end_op();
    80003a38:	027000ef          	jal	8000425e <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003a3c:	0485                	addi	s1,s1,1
    80003a3e:	00ca2703          	lw	a4,12(s4)
    80003a42:	0004879b          	sext.w	a5,s1
    80003a46:	02e7fd63          	bgeu	a5,a4,80003a80 <ireclaim+0xb2>
    80003a4a:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003a4e:	0034d593          	srli	a1,s1,0x3
    80003a52:	018a2783          	lw	a5,24(s4)
    80003a56:	9dbd                	addw	a1,a1,a5
    80003a58:	8556                	mv	a0,s5
    80003a5a:	de0ff0ef          	jal	8000303a <bread>
    80003a5e:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003a60:	05850793          	addi	a5,a0,88
    80003a64:	0079f713          	andi	a4,s3,7
    80003a68:	071e                	slli	a4,a4,0x7
    80003a6a:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    80003a6c:	00079703          	lh	a4,0(a5)
    80003a70:	c701                	beqz	a4,80003a78 <ireclaim+0xaa>
    80003a72:	00679783          	lh	a5,6(a5)
    80003a76:	dbc1                	beqz	a5,80003a06 <ireclaim+0x38>
    brelse(bp);
    80003a78:	854a                	mv	a0,s2
    80003a7a:	ec8ff0ef          	jal	80003142 <brelse>
    if (ip) {
    80003a7e:	bf7d                	j	80003a3c <ireclaim+0x6e>
}
    80003a80:	70e2                	ld	ra,56(sp)
    80003a82:	7442                	ld	s0,48(sp)
    80003a84:	74a2                	ld	s1,40(sp)
    80003a86:	7902                	ld	s2,32(sp)
    80003a88:	69e2                	ld	s3,24(sp)
    80003a8a:	6a42                	ld	s4,16(sp)
    80003a8c:	6aa2                	ld	s5,8(sp)
    80003a8e:	6b02                	ld	s6,0(sp)
    80003a90:	6121                	addi	sp,sp,64
    80003a92:	8082                	ret
    80003a94:	8082                	ret

0000000080003a96 <fsinit>:
{
    80003a96:	1101                	addi	sp,sp,-32
    80003a98:	ec06                	sd	ra,24(sp)
    80003a9a:	e822                	sd	s0,16(sp)
    80003a9c:	e426                	sd	s1,8(sp)
    80003a9e:	e04a                	sd	s2,0(sp)
    80003aa0:	1000                	addi	s0,sp,32
    80003aa2:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003aa4:	4585                	li	a1,1
    80003aa6:	d94ff0ef          	jal	8000303a <bread>
    80003aaa:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003aac:	02000613          	li	a2,32
    80003ab0:	05850593          	addi	a1,a0,88
    80003ab4:	00020517          	auipc	a0,0x20
    80003ab8:	96c50513          	addi	a0,a0,-1684 # 80023420 <sb>
    80003abc:	aaefd0ef          	jal	80000d6a <memmove>
  brelse(bp);
    80003ac0:	8526                	mv	a0,s1
    80003ac2:	e80ff0ef          	jal	80003142 <brelse>
  if (sb.magic != FSMAGIC)
    80003ac6:	00020717          	auipc	a4,0x20
    80003aca:	95a72703          	lw	a4,-1702(a4) # 80023420 <sb>
    80003ace:	102037b7          	lui	a5,0x10203
    80003ad2:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003ad6:	02f71263          	bne	a4,a5,80003afa <fsinit+0x64>
  initlog(dev, &sb);
    80003ada:	00020597          	auipc	a1,0x20
    80003ade:	94658593          	addi	a1,a1,-1722 # 80023420 <sb>
    80003ae2:	854a                	mv	a0,s2
    80003ae4:	66c000ef          	jal	80004150 <initlog>
  ireclaim(dev);
    80003ae8:	854a                	mv	a0,s2
    80003aea:	ee5ff0ef          	jal	800039ce <ireclaim>
}
    80003aee:	60e2                	ld	ra,24(sp)
    80003af0:	6442                	ld	s0,16(sp)
    80003af2:	64a2                	ld	s1,8(sp)
    80003af4:	6902                	ld	s2,0(sp)
    80003af6:	6105                	addi	sp,sp,32
    80003af8:	8082                	ret
    panic("invalid file system");
    80003afa:	00005517          	auipc	a0,0x5
    80003afe:	9b650513          	addi	a0,a0,-1610 # 800084b0 <etext+0x4b0>
    80003b02:	d55fc0ef          	jal	80000856 <panic>

0000000080003b06 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003b06:	1141                	addi	sp,sp,-16
    80003b08:	e406                	sd	ra,8(sp)
    80003b0a:	e022                	sd	s0,0(sp)
    80003b0c:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003b0e:	411c                	lw	a5,0(a0)
    80003b10:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003b12:	415c                	lw	a5,4(a0)
    80003b14:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003b16:	04451783          	lh	a5,68(a0)
    80003b1a:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003b1e:	04a51783          	lh	a5,74(a0)
    80003b22:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003b26:	04c56783          	lwu	a5,76(a0)
    80003b2a:	e99c                	sd	a5,16(a1)
}
    80003b2c:	60a2                	ld	ra,8(sp)
    80003b2e:	6402                	ld	s0,0(sp)
    80003b30:	0141                	addi	sp,sp,16
    80003b32:	8082                	ret

0000000080003b34 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003b34:	457c                	lw	a5,76(a0)
    80003b36:	0ed7e663          	bltu	a5,a3,80003c22 <readi+0xee>
{
    80003b3a:	7159                	addi	sp,sp,-112
    80003b3c:	f486                	sd	ra,104(sp)
    80003b3e:	f0a2                	sd	s0,96(sp)
    80003b40:	eca6                	sd	s1,88(sp)
    80003b42:	e0d2                	sd	s4,64(sp)
    80003b44:	fc56                	sd	s5,56(sp)
    80003b46:	f85a                	sd	s6,48(sp)
    80003b48:	f45e                	sd	s7,40(sp)
    80003b4a:	1880                	addi	s0,sp,112
    80003b4c:	8b2a                	mv	s6,a0
    80003b4e:	8bae                	mv	s7,a1
    80003b50:	8a32                	mv	s4,a2
    80003b52:	84b6                	mv	s1,a3
    80003b54:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003b56:	9f35                	addw	a4,a4,a3
    return 0;
    80003b58:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003b5a:	0ad76b63          	bltu	a4,a3,80003c10 <readi+0xdc>
    80003b5e:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80003b60:	00e7f463          	bgeu	a5,a4,80003b68 <readi+0x34>
    n = ip->size - off;
    80003b64:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003b68:	080a8b63          	beqz	s5,80003bfe <readi+0xca>
    80003b6c:	e8ca                	sd	s2,80(sp)
    80003b6e:	f062                	sd	s8,32(sp)
    80003b70:	ec66                	sd	s9,24(sp)
    80003b72:	e86a                	sd	s10,16(sp)
    80003b74:	e46e                	sd	s11,8(sp)
    80003b76:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003b78:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003b7c:	5c7d                	li	s8,-1
    80003b7e:	a80d                	j	80003bb0 <readi+0x7c>
    80003b80:	020d1d93          	slli	s11,s10,0x20
    80003b84:	020ddd93          	srli	s11,s11,0x20
    80003b88:	05890613          	addi	a2,s2,88
    80003b8c:	86ee                	mv	a3,s11
    80003b8e:	963e                	add	a2,a2,a5
    80003b90:	85d2                	mv	a1,s4
    80003b92:	855e                	mv	a0,s7
    80003b94:	80ffe0ef          	jal	800023a2 <either_copyout>
    80003b98:	05850363          	beq	a0,s8,80003bde <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003b9c:	854a                	mv	a0,s2
    80003b9e:	da4ff0ef          	jal	80003142 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003ba2:	013d09bb          	addw	s3,s10,s3
    80003ba6:	009d04bb          	addw	s1,s10,s1
    80003baa:	9a6e                	add	s4,s4,s11
    80003bac:	0559f363          	bgeu	s3,s5,80003bf2 <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80003bb0:	00a4d59b          	srliw	a1,s1,0xa
    80003bb4:	855a                	mv	a0,s6
    80003bb6:	feaff0ef          	jal	800033a0 <bmap>
    80003bba:	85aa                	mv	a1,a0
    if (addr == 0)
    80003bbc:	c139                	beqz	a0,80003c02 <readi+0xce>
    bp = bread(ip->dev, addr);
    80003bbe:	000b2503          	lw	a0,0(s6)
    80003bc2:	c78ff0ef          	jal	8000303a <bread>
    80003bc6:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003bc8:	3ff4f793          	andi	a5,s1,1023
    80003bcc:	40fc873b          	subw	a4,s9,a5
    80003bd0:	413a86bb          	subw	a3,s5,s3
    80003bd4:	8d3a                	mv	s10,a4
    80003bd6:	fae6f5e3          	bgeu	a3,a4,80003b80 <readi+0x4c>
    80003bda:	8d36                	mv	s10,a3
    80003bdc:	b755                	j	80003b80 <readi+0x4c>
      brelse(bp);
    80003bde:	854a                	mv	a0,s2
    80003be0:	d62ff0ef          	jal	80003142 <brelse>
      tot = -1;
    80003be4:	59fd                	li	s3,-1
      break;
    80003be6:	6946                	ld	s2,80(sp)
    80003be8:	7c02                	ld	s8,32(sp)
    80003bea:	6ce2                	ld	s9,24(sp)
    80003bec:	6d42                	ld	s10,16(sp)
    80003bee:	6da2                	ld	s11,8(sp)
    80003bf0:	a831                	j	80003c0c <readi+0xd8>
    80003bf2:	6946                	ld	s2,80(sp)
    80003bf4:	7c02                	ld	s8,32(sp)
    80003bf6:	6ce2                	ld	s9,24(sp)
    80003bf8:	6d42                	ld	s10,16(sp)
    80003bfa:	6da2                	ld	s11,8(sp)
    80003bfc:	a801                	j	80003c0c <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003bfe:	89d6                	mv	s3,s5
    80003c00:	a031                	j	80003c0c <readi+0xd8>
    80003c02:	6946                	ld	s2,80(sp)
    80003c04:	7c02                	ld	s8,32(sp)
    80003c06:	6ce2                	ld	s9,24(sp)
    80003c08:	6d42                	ld	s10,16(sp)
    80003c0a:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003c0c:	854e                	mv	a0,s3
    80003c0e:	69a6                	ld	s3,72(sp)
}
    80003c10:	70a6                	ld	ra,104(sp)
    80003c12:	7406                	ld	s0,96(sp)
    80003c14:	64e6                	ld	s1,88(sp)
    80003c16:	6a06                	ld	s4,64(sp)
    80003c18:	7ae2                	ld	s5,56(sp)
    80003c1a:	7b42                	ld	s6,48(sp)
    80003c1c:	7ba2                	ld	s7,40(sp)
    80003c1e:	6165                	addi	sp,sp,112
    80003c20:	8082                	ret
    return 0;
    80003c22:	4501                	li	a0,0
}
    80003c24:	8082                	ret

0000000080003c26 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003c26:	457c                	lw	a5,76(a0)
    80003c28:	0ed7ee63          	bltu	a5,a3,80003d24 <writei+0xfe>
{
    80003c2c:	7159                	addi	sp,sp,-112
    80003c2e:	f486                	sd	ra,104(sp)
    80003c30:	f0a2                	sd	s0,96(sp)
    80003c32:	e8ca                	sd	s2,80(sp)
    80003c34:	e0d2                	sd	s4,64(sp)
    80003c36:	fc56                	sd	s5,56(sp)
    80003c38:	f85a                	sd	s6,48(sp)
    80003c3a:	f45e                	sd	s7,40(sp)
    80003c3c:	1880                	addi	s0,sp,112
    80003c3e:	8aaa                	mv	s5,a0
    80003c40:	8bae                	mv	s7,a1
    80003c42:	8a32                	mv	s4,a2
    80003c44:	8936                	mv	s2,a3
    80003c46:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003c48:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003c4c:	00043737          	lui	a4,0x43
    80003c50:	0cf76c63          	bltu	a4,a5,80003d28 <writei+0x102>
    80003c54:	0cd7ea63          	bltu	a5,a3,80003d28 <writei+0x102>
    80003c58:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003c5a:	0a0b0d63          	beqz	s6,80003d14 <writei+0xee>
    80003c5e:	eca6                	sd	s1,88(sp)
    80003c60:	f062                	sd	s8,32(sp)
    80003c62:	ec66                	sd	s9,24(sp)
    80003c64:	e86a                	sd	s10,16(sp)
    80003c66:	e46e                	sd	s11,8(sp)
    80003c68:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003c6a:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003c6e:	5c7d                	li	s8,-1
    80003c70:	a825                	j	80003ca8 <writei+0x82>
    80003c72:	020d1d93          	slli	s11,s10,0x20
    80003c76:	020ddd93          	srli	s11,s11,0x20
    80003c7a:	05848513          	addi	a0,s1,88
    80003c7e:	86ee                	mv	a3,s11
    80003c80:	8652                	mv	a2,s4
    80003c82:	85de                	mv	a1,s7
    80003c84:	953e                	add	a0,a0,a5
    80003c86:	f68fe0ef          	jal	800023ee <either_copyin>
    80003c8a:	05850663          	beq	a0,s8,80003cd6 <writei+0xb0>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003c8e:	8526                	mv	a0,s1
    80003c90:	6f0000ef          	jal	80004380 <log_write>
    brelse(bp);
    80003c94:	8526                	mv	a0,s1
    80003c96:	cacff0ef          	jal	80003142 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003c9a:	013d09bb          	addw	s3,s10,s3
    80003c9e:	012d093b          	addw	s2,s10,s2
    80003ca2:	9a6e                	add	s4,s4,s11
    80003ca4:	0369ff63          	bgeu	s3,s6,80003ce2 <writei+0xbc>
    uint addr = bmap(ip, off / BSIZE);
    80003ca8:	00a9559b          	srliw	a1,s2,0xa
    80003cac:	8556                	mv	a0,s5
    80003cae:	ef2ff0ef          	jal	800033a0 <bmap>
    80003cb2:	85aa                	mv	a1,a0
    if (addr == 0)
    80003cb4:	c51d                	beqz	a0,80003ce2 <writei+0xbc>
    bp = bread(ip->dev, addr);
    80003cb6:	000aa503          	lw	a0,0(s5)
    80003cba:	b80ff0ef          	jal	8000303a <bread>
    80003cbe:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003cc0:	3ff97793          	andi	a5,s2,1023
    80003cc4:	40fc873b          	subw	a4,s9,a5
    80003cc8:	413b06bb          	subw	a3,s6,s3
    80003ccc:	8d3a                	mv	s10,a4
    80003cce:	fae6f2e3          	bgeu	a3,a4,80003c72 <writei+0x4c>
    80003cd2:	8d36                	mv	s10,a3
    80003cd4:	bf79                	j	80003c72 <writei+0x4c>
      log_write(bp);
    80003cd6:	8526                	mv	a0,s1
    80003cd8:	6a8000ef          	jal	80004380 <log_write>
      brelse(bp);
    80003cdc:	8526                	mv	a0,s1
    80003cde:	c64ff0ef          	jal	80003142 <brelse>
  }

  if (off > ip->size)
    80003ce2:	04caa783          	lw	a5,76(s5)
    80003ce6:	0327f963          	bgeu	a5,s2,80003d18 <writei+0xf2>
    ip->size = off;
    80003cea:	052aa623          	sw	s2,76(s5)
    80003cee:	64e6                	ld	s1,88(sp)
    80003cf0:	7c02                	ld	s8,32(sp)
    80003cf2:	6ce2                	ld	s9,24(sp)
    80003cf4:	6d42                	ld	s10,16(sp)
    80003cf6:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003cf8:	8556                	mv	a0,s5
    80003cfa:	925ff0ef          	jal	8000361e <iupdate>

  return tot;
    80003cfe:	854e                	mv	a0,s3
    80003d00:	69a6                	ld	s3,72(sp)
}
    80003d02:	70a6                	ld	ra,104(sp)
    80003d04:	7406                	ld	s0,96(sp)
    80003d06:	6946                	ld	s2,80(sp)
    80003d08:	6a06                	ld	s4,64(sp)
    80003d0a:	7ae2                	ld	s5,56(sp)
    80003d0c:	7b42                	ld	s6,48(sp)
    80003d0e:	7ba2                	ld	s7,40(sp)
    80003d10:	6165                	addi	sp,sp,112
    80003d12:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003d14:	89da                	mv	s3,s6
    80003d16:	b7cd                	j	80003cf8 <writei+0xd2>
    80003d18:	64e6                	ld	s1,88(sp)
    80003d1a:	7c02                	ld	s8,32(sp)
    80003d1c:	6ce2                	ld	s9,24(sp)
    80003d1e:	6d42                	ld	s10,16(sp)
    80003d20:	6da2                	ld	s11,8(sp)
    80003d22:	bfd9                	j	80003cf8 <writei+0xd2>
    return -1;
    80003d24:	557d                	li	a0,-1
}
    80003d26:	8082                	ret
    return -1;
    80003d28:	557d                	li	a0,-1
    80003d2a:	bfe1                	j	80003d02 <writei+0xdc>

0000000080003d2c <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003d2c:	1141                	addi	sp,sp,-16
    80003d2e:	e406                	sd	ra,8(sp)
    80003d30:	e022                	sd	s0,0(sp)
    80003d32:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003d34:	4639                	li	a2,14
    80003d36:	8a8fd0ef          	jal	80000dde <strncmp>
}
    80003d3a:	60a2                	ld	ra,8(sp)
    80003d3c:	6402                	ld	s0,0(sp)
    80003d3e:	0141                	addi	sp,sp,16
    80003d40:	8082                	ret

0000000080003d42 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003d42:	711d                	addi	sp,sp,-96
    80003d44:	ec86                	sd	ra,88(sp)
    80003d46:	e8a2                	sd	s0,80(sp)
    80003d48:	e4a6                	sd	s1,72(sp)
    80003d4a:	e0ca                	sd	s2,64(sp)
    80003d4c:	fc4e                	sd	s3,56(sp)
    80003d4e:	f852                	sd	s4,48(sp)
    80003d50:	f456                	sd	s5,40(sp)
    80003d52:	f05a                	sd	s6,32(sp)
    80003d54:	ec5e                	sd	s7,24(sp)
    80003d56:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80003d58:	04451703          	lh	a4,68(a0)
    80003d5c:	4785                	li	a5,1
    80003d5e:	00f71f63          	bne	a4,a5,80003d7c <dirlookup+0x3a>
    80003d62:	892a                	mv	s2,a0
    80003d64:	8aae                	mv	s5,a1
    80003d66:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003d68:	457c                	lw	a5,76(a0)
    80003d6a:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d6c:	fa040a13          	addi	s4,s0,-96
    80003d70:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80003d72:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003d76:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003d78:	e39d                	bnez	a5,80003d9e <dirlookup+0x5c>
    80003d7a:	a8b9                	j	80003dd8 <dirlookup+0x96>
    panic("dirlookup not DIR");
    80003d7c:	00004517          	auipc	a0,0x4
    80003d80:	74c50513          	addi	a0,a0,1868 # 800084c8 <etext+0x4c8>
    80003d84:	ad3fc0ef          	jal	80000856 <panic>
      panic("dirlookup read");
    80003d88:	00004517          	auipc	a0,0x4
    80003d8c:	75850513          	addi	a0,a0,1880 # 800084e0 <etext+0x4e0>
    80003d90:	ac7fc0ef          	jal	80000856 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003d94:	24c1                	addiw	s1,s1,16
    80003d96:	04c92783          	lw	a5,76(s2)
    80003d9a:	02f4fe63          	bgeu	s1,a5,80003dd6 <dirlookup+0x94>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d9e:	874e                	mv	a4,s3
    80003da0:	86a6                	mv	a3,s1
    80003da2:	8652                	mv	a2,s4
    80003da4:	4581                	li	a1,0
    80003da6:	854a                	mv	a0,s2
    80003da8:	d8dff0ef          	jal	80003b34 <readi>
    80003dac:	fd351ee3          	bne	a0,s3,80003d88 <dirlookup+0x46>
    if (de.inum == 0)
    80003db0:	fa045783          	lhu	a5,-96(s0)
    80003db4:	d3e5                	beqz	a5,80003d94 <dirlookup+0x52>
    if (namecmp(name, de.name) == 0) {
    80003db6:	85da                	mv	a1,s6
    80003db8:	8556                	mv	a0,s5
    80003dba:	f73ff0ef          	jal	80003d2c <namecmp>
    80003dbe:	f979                	bnez	a0,80003d94 <dirlookup+0x52>
      if (poff)
    80003dc0:	000b8463          	beqz	s7,80003dc8 <dirlookup+0x86>
        *poff = off;
    80003dc4:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003dc8:	fa045583          	lhu	a1,-96(s0)
    80003dcc:	00092503          	lw	a0,0(s2)
    80003dd0:	e90ff0ef          	jal	80003460 <iget>
    80003dd4:	a011                	j	80003dd8 <dirlookup+0x96>
  return 0;
    80003dd6:	4501                	li	a0,0
}
    80003dd8:	60e6                	ld	ra,88(sp)
    80003dda:	6446                	ld	s0,80(sp)
    80003ddc:	64a6                	ld	s1,72(sp)
    80003dde:	6906                	ld	s2,64(sp)
    80003de0:	79e2                	ld	s3,56(sp)
    80003de2:	7a42                	ld	s4,48(sp)
    80003de4:	7aa2                	ld	s5,40(sp)
    80003de6:	7b02                	ld	s6,32(sp)
    80003de8:	6be2                	ld	s7,24(sp)
    80003dea:	6125                	addi	sp,sp,96
    80003dec:	8082                	ret

0000000080003dee <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80003dee:	711d                	addi	sp,sp,-96
    80003df0:	ec86                	sd	ra,88(sp)
    80003df2:	e8a2                	sd	s0,80(sp)
    80003df4:	e4a6                	sd	s1,72(sp)
    80003df6:	e0ca                	sd	s2,64(sp)
    80003df8:	fc4e                	sd	s3,56(sp)
    80003dfa:	f852                	sd	s4,48(sp)
    80003dfc:	f456                	sd	s5,40(sp)
    80003dfe:	f05a                	sd	s6,32(sp)
    80003e00:	ec5e                	sd	s7,24(sp)
    80003e02:	e862                	sd	s8,16(sp)
    80003e04:	e466                	sd	s9,8(sp)
    80003e06:	e06a                	sd	s10,0(sp)
    80003e08:	1080                	addi	s0,sp,96
    80003e0a:	84aa                	mv	s1,a0
    80003e0c:	8b2e                	mv	s6,a1
    80003e0e:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80003e10:	00054703          	lbu	a4,0(a0)
    80003e14:	02f00793          	li	a5,47
    80003e18:	00f70f63          	beq	a4,a5,80003e36 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003e1c:	b63fd0ef          	jal	8000197e <myproc>
    80003e20:	15053503          	ld	a0,336(a0)
    80003e24:	889ff0ef          	jal	800036ac <idup>
    80003e28:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003e2a:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80003e2e:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003e30:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80003e32:	4b85                	li	s7,1
    80003e34:	a07d                	j	80003ee2 <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80003e36:	4585                	li	a1,1
    80003e38:	852e                	mv	a0,a1
    80003e3a:	e26ff0ef          	jal	80003460 <iget>
    80003e3e:	8a2a                	mv	s4,a0
    80003e40:	b7ed                	j	80003e2a <namex+0x3c>
      iunlockput(ip);
    80003e42:	8552                	mv	a0,s4
    80003e44:	b6bff0ef          	jal	800039ae <iunlockput>
      return 0;
    80003e48:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003e4a:	8552                	mv	a0,s4
    80003e4c:	60e6                	ld	ra,88(sp)
    80003e4e:	6446                	ld	s0,80(sp)
    80003e50:	64a6                	ld	s1,72(sp)
    80003e52:	6906                	ld	s2,64(sp)
    80003e54:	79e2                	ld	s3,56(sp)
    80003e56:	7a42                	ld	s4,48(sp)
    80003e58:	7aa2                	ld	s5,40(sp)
    80003e5a:	7b02                	ld	s6,32(sp)
    80003e5c:	6be2                	ld	s7,24(sp)
    80003e5e:	6c42                	ld	s8,16(sp)
    80003e60:	6ca2                	ld	s9,8(sp)
    80003e62:	6d02                	ld	s10,0(sp)
    80003e64:	6125                	addi	sp,sp,96
    80003e66:	8082                	ret
      iunlockput(ip);
    80003e68:	8552                	mv	a0,s4
    80003e6a:	b45ff0ef          	jal	800039ae <iunlockput>
      return 0;
    80003e6e:	4a01                	li	s4,0
    80003e70:	bfe9                	j	80003e4a <namex+0x5c>
      iunlock(ip);
    80003e72:	8552                	mv	a0,s4
    80003e74:	92dff0ef          	jal	800037a0 <iunlock>
      return ip;
    80003e78:	bfc9                	j	80003e4a <namex+0x5c>
      iunlockput(ip);
    80003e7a:	8552                	mv	a0,s4
    80003e7c:	b33ff0ef          	jal	800039ae <iunlockput>
      return 0;
    80003e80:	8a4a                	mv	s4,s2
    80003e82:	b7e1                	j	80003e4a <namex+0x5c>
  while (*path != '/' && *path != 0)
    80003e84:	8926                	mv	s2,s1
  len = path - s;
    80003e86:	4d01                	li	s10,0
    80003e88:	4601                	li	a2,0
    memmove(name, s, len);
    80003e8a:	2601                	sext.w	a2,a2
    80003e8c:	85a6                	mv	a1,s1
    80003e8e:	8556                	mv	a0,s5
    80003e90:	edbfc0ef          	jal	80000d6a <memmove>
    name[len] = 0;
    80003e94:	9d56                	add	s10,s10,s5
    80003e96:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffd7bb8>
  while (*path == '/')
    80003e9a:	00094783          	lbu	a5,0(s2)
    80003e9e:	09379b63          	bne	a5,s3,80003f34 <namex+0x146>
    80003ea2:	84ca                	mv	s1,s2
    path++;
    80003ea4:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003ea6:	0004c783          	lbu	a5,0(s1)
    80003eaa:	ff378de3          	beq	a5,s3,80003ea4 <namex+0xb6>
    ilock(ip);
    80003eae:	8552                	mv	a0,s4
    80003eb0:	833ff0ef          	jal	800036e2 <ilock>
    if (ip->type != T_DIR) {
    80003eb4:	044a1783          	lh	a5,68(s4)
    80003eb8:	f97795e3          	bne	a5,s7,80003e42 <namex+0x54>
    if (ip->nlink == 0) {
    80003ebc:	04aa1783          	lh	a5,74(s4)
    80003ec0:	d7c5                	beqz	a5,80003e68 <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80003ec2:	000b0563          	beqz	s6,80003ecc <namex+0xde>
    80003ec6:	0004c783          	lbu	a5,0(s1)
    80003eca:	d7c5                	beqz	a5,80003e72 <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003ecc:	4601                	li	a2,0
    80003ece:	85d6                	mv	a1,s5
    80003ed0:	8552                	mv	a0,s4
    80003ed2:	e71ff0ef          	jal	80003d42 <dirlookup>
    80003ed6:	892a                	mv	s2,a0
    80003ed8:	d14d                	beqz	a0,80003e7a <namex+0x8c>
    iunlockput(ip);
    80003eda:	8552                	mv	a0,s4
    80003edc:	ad3ff0ef          	jal	800039ae <iunlockput>
    ip = next;
    80003ee0:	8a4a                	mv	s4,s2
  while (*path == '/')
    80003ee2:	0004c783          	lbu	a5,0(s1)
    80003ee6:	01379763          	bne	a5,s3,80003ef4 <namex+0x106>
    path++;
    80003eea:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003eec:	0004c783          	lbu	a5,0(s1)
    80003ef0:	ff378de3          	beq	a5,s3,80003eea <namex+0xfc>
  if (*path == 0)
    80003ef4:	c7a1                	beqz	a5,80003f3c <namex+0x14e>
  while (*path != '/' && *path != 0)
    80003ef6:	0004c783          	lbu	a5,0(s1)
    80003efa:	fd178713          	addi	a4,a5,-47
    80003efe:	d359                	beqz	a4,80003e84 <namex+0x96>
    80003f00:	d3d1                	beqz	a5,80003e84 <namex+0x96>
    80003f02:	8926                	mv	s2,s1
    path++;
    80003f04:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80003f06:	00094783          	lbu	a5,0(s2)
    80003f0a:	fd178713          	addi	a4,a5,-47
    80003f0e:	c311                	beqz	a4,80003f12 <namex+0x124>
    80003f10:	fbf5                	bnez	a5,80003f04 <namex+0x116>
  len = path - s;
    80003f12:	40990633          	sub	a2,s2,s1
    80003f16:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80003f1a:	f7ac58e3          	bge	s8,s10,80003e8a <namex+0x9c>
    memmove(name, s, DIRSIZ);
    80003f1e:	8666                	mv	a2,s9
    80003f20:	85a6                	mv	a1,s1
    80003f22:	8556                	mv	a0,s5
    80003f24:	e47fc0ef          	jal	80000d6a <memmove>
  while (*path == '/')
    80003f28:	00094783          	lbu	a5,0(s2)
    80003f2c:	84ca                	mv	s1,s2
    80003f2e:	f7378be3          	beq	a5,s3,80003ea4 <namex+0xb6>
    80003f32:	bfb5                	j	80003eae <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80003f34:	00090463          	beqz	s2,80003f3c <namex+0x14e>
    80003f38:	84ca                	mv	s1,s2
    80003f3a:	bf95                	j	80003eae <namex+0xc0>
  if (nameiparent) {
    80003f3c:	f00b07e3          	beqz	s6,80003e4a <namex+0x5c>
    iput(ip);
    80003f40:	8552                	mv	a0,s4
    80003f42:	99bff0ef          	jal	800038dc <iput>
    return 0;
    80003f46:	4a01                	li	s4,0
    80003f48:	b709                	j	80003e4a <namex+0x5c>

0000000080003f4a <dirlink>:
{
    80003f4a:	715d                	addi	sp,sp,-80
    80003f4c:	e486                	sd	ra,72(sp)
    80003f4e:	e0a2                	sd	s0,64(sp)
    80003f50:	f84a                	sd	s2,48(sp)
    80003f52:	ec56                	sd	s5,24(sp)
    80003f54:	e85a                	sd	s6,16(sp)
    80003f56:	0880                	addi	s0,sp,80
    80003f58:	892a                	mv	s2,a0
    80003f5a:	8aae                	mv	s5,a1
    80003f5c:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003f5e:	4601                	li	a2,0
    80003f60:	de3ff0ef          	jal	80003d42 <dirlookup>
    80003f64:	ed1d                	bnez	a0,80003fa2 <dirlink+0x58>
    80003f66:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003f68:	04c92483          	lw	s1,76(s2)
    80003f6c:	c4b9                	beqz	s1,80003fba <dirlink+0x70>
    80003f6e:	f44e                	sd	s3,40(sp)
    80003f70:	f052                	sd	s4,32(sp)
    80003f72:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003f74:	fb040a13          	addi	s4,s0,-80
    80003f78:	49c1                	li	s3,16
    80003f7a:	874e                	mv	a4,s3
    80003f7c:	86a6                	mv	a3,s1
    80003f7e:	8652                	mv	a2,s4
    80003f80:	4581                	li	a1,0
    80003f82:	854a                	mv	a0,s2
    80003f84:	bb1ff0ef          	jal	80003b34 <readi>
    80003f88:	03351163          	bne	a0,s3,80003faa <dirlink+0x60>
    if (de.inum == 0)
    80003f8c:	fb045783          	lhu	a5,-80(s0)
    80003f90:	c39d                	beqz	a5,80003fb6 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003f92:	24c1                	addiw	s1,s1,16
    80003f94:	04c92783          	lw	a5,76(s2)
    80003f98:	fef4e1e3          	bltu	s1,a5,80003f7a <dirlink+0x30>
    80003f9c:	79a2                	ld	s3,40(sp)
    80003f9e:	7a02                	ld	s4,32(sp)
    80003fa0:	a829                	j	80003fba <dirlink+0x70>
    iput(ip);
    80003fa2:	93bff0ef          	jal	800038dc <iput>
    return -1;
    80003fa6:	557d                	li	a0,-1
    80003fa8:	a83d                	j	80003fe6 <dirlink+0x9c>
      panic("dirlink read");
    80003faa:	00004517          	auipc	a0,0x4
    80003fae:	54650513          	addi	a0,a0,1350 # 800084f0 <etext+0x4f0>
    80003fb2:	8a5fc0ef          	jal	80000856 <panic>
    80003fb6:	79a2                	ld	s3,40(sp)
    80003fb8:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003fba:	4639                	li	a2,14
    80003fbc:	85d6                	mv	a1,s5
    80003fbe:	fb240513          	addi	a0,s0,-78
    80003fc2:	e57fc0ef          	jal	80000e18 <strncpy>
  de.inum = inum;
    80003fc6:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003fca:	4741                	li	a4,16
    80003fcc:	86a6                	mv	a3,s1
    80003fce:	fb040613          	addi	a2,s0,-80
    80003fd2:	4581                	li	a1,0
    80003fd4:	854a                	mv	a0,s2
    80003fd6:	c51ff0ef          	jal	80003c26 <writei>
    80003fda:	1541                	addi	a0,a0,-16
    80003fdc:	00a03533          	snez	a0,a0
    80003fe0:	40a0053b          	negw	a0,a0
    80003fe4:	74e2                	ld	s1,56(sp)
}
    80003fe6:	60a6                	ld	ra,72(sp)
    80003fe8:	6406                	ld	s0,64(sp)
    80003fea:	7942                	ld	s2,48(sp)
    80003fec:	6ae2                	ld	s5,24(sp)
    80003fee:	6b42                	ld	s6,16(sp)
    80003ff0:	6161                	addi	sp,sp,80
    80003ff2:	8082                	ret

0000000080003ff4 <namei>:

struct inode *
namei(char *path)
{
    80003ff4:	1101                	addi	sp,sp,-32
    80003ff6:	ec06                	sd	ra,24(sp)
    80003ff8:	e822                	sd	s0,16(sp)
    80003ffa:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003ffc:	fe040613          	addi	a2,s0,-32
    80004000:	4581                	li	a1,0
    80004002:	dedff0ef          	jal	80003dee <namex>
}
    80004006:	60e2                	ld	ra,24(sp)
    80004008:	6442                	ld	s0,16(sp)
    8000400a:	6105                	addi	sp,sp,32
    8000400c:	8082                	ret

000000008000400e <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    8000400e:	1141                	addi	sp,sp,-16
    80004010:	e406                	sd	ra,8(sp)
    80004012:	e022                	sd	s0,0(sp)
    80004014:	0800                	addi	s0,sp,16
    80004016:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80004018:	4585                	li	a1,1
    8000401a:	dd5ff0ef          	jal	80003dee <namex>
}
    8000401e:	60a2                	ld	ra,8(sp)
    80004020:	6402                	ld	s0,0(sp)
    80004022:	0141                	addi	sp,sp,16
    80004024:	8082                	ret

0000000080004026 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80004026:	1101                	addi	sp,sp,-32
    80004028:	ec06                	sd	ra,24(sp)
    8000402a:	e822                	sd	s0,16(sp)
    8000402c:	e426                	sd	s1,8(sp)
    8000402e:	e04a                	sd	s2,0(sp)
    80004030:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80004032:	00021917          	auipc	s2,0x21
    80004036:	eb690913          	addi	s2,s2,-330 # 80024ee8 <log>
    8000403a:	01892583          	lw	a1,24(s2)
    8000403e:	02492503          	lw	a0,36(s2)
    80004042:	ff9fe0ef          	jal	8000303a <bread>
    80004046:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80004048:	02c92603          	lw	a2,44(s2)
    8000404c:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    8000404e:	00c05f63          	blez	a2,8000406c <write_head+0x46>
    80004052:	00021717          	auipc	a4,0x21
    80004056:	ec670713          	addi	a4,a4,-314 # 80024f18 <log+0x30>
    8000405a:	87aa                	mv	a5,a0
    8000405c:	060a                	slli	a2,a2,0x2
    8000405e:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80004060:	4314                	lw	a3,0(a4)
    80004062:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80004064:	0711                	addi	a4,a4,4
    80004066:	0791                	addi	a5,a5,4
    80004068:	fec79ce3          	bne	a5,a2,80004060 <write_head+0x3a>
  }
  bwrite(buf);
    8000406c:	8526                	mv	a0,s1
    8000406e:	8a2ff0ef          	jal	80003110 <bwrite>
  brelse(buf);
    80004072:	8526                	mv	a0,s1
    80004074:	8ceff0ef          	jal	80003142 <brelse>
}
    80004078:	60e2                	ld	ra,24(sp)
    8000407a:	6442                	ld	s0,16(sp)
    8000407c:	64a2                	ld	s1,8(sp)
    8000407e:	6902                	ld	s2,0(sp)
    80004080:	6105                	addi	sp,sp,32
    80004082:	8082                	ret

0000000080004084 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004084:	00021797          	auipc	a5,0x21
    80004088:	e907a783          	lw	a5,-368(a5) # 80024f14 <log+0x2c>
    8000408c:	0cf05163          	blez	a5,8000414e <install_trans+0xca>
{
    80004090:	715d                	addi	sp,sp,-80
    80004092:	e486                	sd	ra,72(sp)
    80004094:	e0a2                	sd	s0,64(sp)
    80004096:	fc26                	sd	s1,56(sp)
    80004098:	f84a                	sd	s2,48(sp)
    8000409a:	f44e                	sd	s3,40(sp)
    8000409c:	f052                	sd	s4,32(sp)
    8000409e:	ec56                	sd	s5,24(sp)
    800040a0:	e85a                	sd	s6,16(sp)
    800040a2:	e45e                	sd	s7,8(sp)
    800040a4:	e062                	sd	s8,0(sp)
    800040a6:	0880                	addi	s0,sp,80
    800040a8:	8b2a                	mv	s6,a0
    800040aa:	00021a97          	auipc	s5,0x21
    800040ae:	e6ea8a93          	addi	s5,s5,-402 # 80024f18 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    800040b2:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800040b4:	00004c17          	auipc	s8,0x4
    800040b8:	44cc0c13          	addi	s8,s8,1100 # 80008500 <etext+0x500>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    800040bc:	00021a17          	auipc	s4,0x21
    800040c0:	e2ca0a13          	addi	s4,s4,-468 # 80024ee8 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    800040c4:	40000b93          	li	s7,1024
    800040c8:	a025                	j	800040f0 <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800040ca:	000aa603          	lw	a2,0(s5)
    800040ce:	85ce                	mv	a1,s3
    800040d0:	8562                	mv	a0,s8
    800040d2:	c5afc0ef          	jal	8000052c <printk>
    800040d6:	a839                	j	800040f4 <install_trans+0x70>
    brelse(lbuf);
    800040d8:	854a                	mv	a0,s2
    800040da:	868ff0ef          	jal	80003142 <brelse>
    brelse(dbuf);
    800040de:	8526                	mv	a0,s1
    800040e0:	862ff0ef          	jal	80003142 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800040e4:	2985                	addiw	s3,s3,1
    800040e6:	0a91                	addi	s5,s5,4
    800040e8:	02ca2783          	lw	a5,44(s4)
    800040ec:	04f9d563          	bge	s3,a5,80004136 <install_trans+0xb2>
    if (recovering) {
    800040f0:	fc0b1de3          	bnez	s6,800040ca <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    800040f4:	018a2583          	lw	a1,24(s4)
    800040f8:	013585bb          	addw	a1,a1,s3
    800040fc:	2585                	addiw	a1,a1,1
    800040fe:	024a2503          	lw	a0,36(s4)
    80004102:	f39fe0ef          	jal	8000303a <bread>
    80004106:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80004108:	000aa583          	lw	a1,0(s5)
    8000410c:	024a2503          	lw	a0,36(s4)
    80004110:	f2bfe0ef          	jal	8000303a <bread>
    80004114:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80004116:	865e                	mv	a2,s7
    80004118:	05890593          	addi	a1,s2,88
    8000411c:	05850513          	addi	a0,a0,88
    80004120:	c4bfc0ef          	jal	80000d6a <memmove>
    bwrite(dbuf);                           // write dst to disk
    80004124:	8526                	mv	a0,s1
    80004126:	febfe0ef          	jal	80003110 <bwrite>
    if (recovering == 0)
    8000412a:	fa0b17e3          	bnez	s6,800040d8 <install_trans+0x54>
      bunpin(dbuf);
    8000412e:	8526                	mv	a0,s1
    80004130:	8caff0ef          	jal	800031fa <bunpin>
    80004134:	b755                	j	800040d8 <install_trans+0x54>
}
    80004136:	60a6                	ld	ra,72(sp)
    80004138:	6406                	ld	s0,64(sp)
    8000413a:	74e2                	ld	s1,56(sp)
    8000413c:	7942                	ld	s2,48(sp)
    8000413e:	79a2                	ld	s3,40(sp)
    80004140:	7a02                	ld	s4,32(sp)
    80004142:	6ae2                	ld	s5,24(sp)
    80004144:	6b42                	ld	s6,16(sp)
    80004146:	6ba2                	ld	s7,8(sp)
    80004148:	6c02                	ld	s8,0(sp)
    8000414a:	6161                	addi	sp,sp,80
    8000414c:	8082                	ret
    8000414e:	8082                	ret

0000000080004150 <initlog>:
{
    80004150:	7179                	addi	sp,sp,-48
    80004152:	f406                	sd	ra,40(sp)
    80004154:	f022                	sd	s0,32(sp)
    80004156:	ec26                	sd	s1,24(sp)
    80004158:	e84a                	sd	s2,16(sp)
    8000415a:	e44e                	sd	s3,8(sp)
    8000415c:	1800                	addi	s0,sp,48
    8000415e:	84aa                	mv	s1,a0
    80004160:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80004162:	00021917          	auipc	s2,0x21
    80004166:	d8690913          	addi	s2,s2,-634 # 80024ee8 <log>
    8000416a:	00004597          	auipc	a1,0x4
    8000416e:	3b658593          	addi	a1,a1,950 # 80008520 <etext+0x520>
    80004172:	854a                	mv	a0,s2
    80004174:	a57fc0ef          	jal	80000bca <initlock>
  log.start = sb->logstart;
    80004178:	0149a583          	lw	a1,20(s3)
    8000417c:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80004180:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80004184:	8526                	mv	a0,s1
    80004186:	eb5fe0ef          	jal	8000303a <bread>
  log.lh.n = lh->n;
    8000418a:	4d30                	lw	a2,88(a0)
    8000418c:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    80004190:	00c05f63          	blez	a2,800041ae <initlog+0x5e>
    80004194:	87aa                	mv	a5,a0
    80004196:	00021717          	auipc	a4,0x21
    8000419a:	d8270713          	addi	a4,a4,-638 # 80024f18 <log+0x30>
    8000419e:	060a                	slli	a2,a2,0x2
    800041a0:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    800041a2:	4ff4                	lw	a3,92(a5)
    800041a4:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    800041a6:	0791                	addi	a5,a5,4
    800041a8:	0711                	addi	a4,a4,4
    800041aa:	fec79ce3          	bne	a5,a2,800041a2 <initlog+0x52>
  brelse(buf);
    800041ae:	f95fe0ef          	jal	80003142 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    800041b2:	4505                	li	a0,1
    800041b4:	ed1ff0ef          	jal	80004084 <install_trans>
  log.lh.n = 0;
    800041b8:	00021797          	auipc	a5,0x21
    800041bc:	d407ae23          	sw	zero,-676(a5) # 80024f14 <log+0x2c>
  write_head(); // clear the log
    800041c0:	e67ff0ef          	jal	80004026 <write_head>
}
    800041c4:	70a2                	ld	ra,40(sp)
    800041c6:	7402                	ld	s0,32(sp)
    800041c8:	64e2                	ld	s1,24(sp)
    800041ca:	6942                	ld	s2,16(sp)
    800041cc:	69a2                	ld	s3,8(sp)
    800041ce:	6145                	addi	sp,sp,48
    800041d0:	8082                	ret

00000000800041d2 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    800041d2:	1101                	addi	sp,sp,-32
    800041d4:	ec06                	sd	ra,24(sp)
    800041d6:	e822                	sd	s0,16(sp)
    800041d8:	e426                	sd	s1,8(sp)
    800041da:	e04a                	sd	s2,0(sp)
    800041dc:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800041de:	00021517          	auipc	a0,0x21
    800041e2:	d0a50513          	addi	a0,a0,-758 # 80024ee8 <log>
    800041e6:	a65fc0ef          	jal	80000c4a <acquire>
  while (1) {
    if (log.committing) {
    800041ea:	00021497          	auipc	s1,0x21
    800041ee:	cfe48493          	addi	s1,s1,-770 # 80024ee8 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    800041f2:	4979                	li	s2,30
    800041f4:	a821                	j	8000420c <begin_op+0x3a>
      sleep_prepare(&log);
    800041f6:	8526                	mv	a0,s1
    800041f8:	dfdfd0ef          	jal	80001ff4 <sleep_prepare>
      release(&log.lock);
    800041fc:	8526                	mv	a0,s1
    800041fe:	ad5fc0ef          	jal	80000cd2 <release>
      sleep();
    80004202:	e2ffd0ef          	jal	80002030 <sleep>
      acquire(&log.lock);
    80004206:	8526                	mv	a0,s1
    80004208:	a43fc0ef          	jal	80000c4a <acquire>
    if (log.committing) {
    8000420c:	509c                	lw	a5,32(s1)
    8000420e:	f7e5                	bnez	a5,800041f6 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80004210:	4cd8                	lw	a4,28(s1)
    80004212:	2705                	addiw	a4,a4,1
    80004214:	0027179b          	slliw	a5,a4,0x2
    80004218:	9fb9                	addw	a5,a5,a4
    8000421a:	0017979b          	slliw	a5,a5,0x1
    8000421e:	54d4                	lw	a3,44(s1)
    80004220:	9fb5                	addw	a5,a5,a3
    80004222:	00f95e63          	bge	s2,a5,8000423e <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    80004226:	8526                	mv	a0,s1
    80004228:	dcdfd0ef          	jal	80001ff4 <sleep_prepare>
      release(&log.lock);
    8000422c:	8526                	mv	a0,s1
    8000422e:	aa5fc0ef          	jal	80000cd2 <release>
      sleep();
    80004232:	dfffd0ef          	jal	80002030 <sleep>
      acquire(&log.lock);
    80004236:	8526                	mv	a0,s1
    80004238:	a13fc0ef          	jal	80000c4a <acquire>
    8000423c:	bfc1                	j	8000420c <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    8000423e:	00021797          	auipc	a5,0x21
    80004242:	cce7a323          	sw	a4,-826(a5) # 80024f04 <log+0x1c>
      release(&log.lock);
    80004246:	00021517          	auipc	a0,0x21
    8000424a:	ca250513          	addi	a0,a0,-862 # 80024ee8 <log>
    8000424e:	a85fc0ef          	jal	80000cd2 <release>
      break;
    }
  }
}
    80004252:	60e2                	ld	ra,24(sp)
    80004254:	6442                	ld	s0,16(sp)
    80004256:	64a2                	ld	s1,8(sp)
    80004258:	6902                	ld	s2,0(sp)
    8000425a:	6105                	addi	sp,sp,32
    8000425c:	8082                	ret

000000008000425e <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    8000425e:	7139                	addi	sp,sp,-64
    80004260:	fc06                	sd	ra,56(sp)
    80004262:	f822                	sd	s0,48(sp)
    80004264:	f426                	sd	s1,40(sp)
    80004266:	f04a                	sd	s2,32(sp)
    80004268:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    8000426a:	00021497          	auipc	s1,0x21
    8000426e:	c7e48493          	addi	s1,s1,-898 # 80024ee8 <log>
    80004272:	8526                	mv	a0,s1
    80004274:	9d7fc0ef          	jal	80000c4a <acquire>
  log.outstanding -= 1;
    80004278:	4cdc                	lw	a5,28(s1)
    8000427a:	37fd                	addiw	a5,a5,-1
    8000427c:	893e                	mv	s2,a5
    8000427e:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    80004280:	509c                	lw	a5,32(s1)
    80004282:	e3b1                	bnez	a5,800042c6 <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    80004284:	04091a63          	bnez	s2,800042d8 <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    80004288:	00021497          	auipc	s1,0x21
    8000428c:	c6048493          	addi	s1,s1,-928 # 80024ee8 <log>
    80004290:	4785                	li	a5,1
    80004292:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004294:	8526                	mv	a0,s1
    80004296:	a3dfc0ef          	jal	80000cd2 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    8000429a:	54dc                	lw	a5,44(s1)
    8000429c:	06f04063          	bgtz	a5,800042fc <end_op+0x9e>
    acquire(&log.lock);
    800042a0:	00021497          	auipc	s1,0x21
    800042a4:	c4848493          	addi	s1,s1,-952 # 80024ee8 <log>
    800042a8:	8526                	mv	a0,s1
    800042aa:	9a1fc0ef          	jal	80000c4a <acquire>
    log.committing = 0;
    800042ae:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    800042b2:	549c                	lw	a5,40(s1)
    800042b4:	2785                	addiw	a5,a5,1
    800042b6:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    800042b8:	8526                	mv	a0,s1
    800042ba:	da7fd0ef          	jal	80002060 <wakeup>
    release(&log.lock);
    800042be:	8526                	mv	a0,s1
    800042c0:	a13fc0ef          	jal	80000cd2 <release>
}
    800042c4:	a035                	j	800042f0 <end_op+0x92>
    800042c6:	ec4e                	sd	s3,24(sp)
    800042c8:	e852                	sd	s4,16(sp)
    800042ca:	e456                	sd	s5,8(sp)
    panic("log.committing");
    800042cc:	00004517          	auipc	a0,0x4
    800042d0:	25c50513          	addi	a0,a0,604 # 80008528 <etext+0x528>
    800042d4:	d82fc0ef          	jal	80000856 <panic>
    wakeup(&log);
    800042d8:	00021517          	auipc	a0,0x21
    800042dc:	c1050513          	addi	a0,a0,-1008 # 80024ee8 <log>
    800042e0:	d81fd0ef          	jal	80002060 <wakeup>
  release(&log.lock);
    800042e4:	00021517          	auipc	a0,0x21
    800042e8:	c0450513          	addi	a0,a0,-1020 # 80024ee8 <log>
    800042ec:	9e7fc0ef          	jal	80000cd2 <release>
}
    800042f0:	70e2                	ld	ra,56(sp)
    800042f2:	7442                	ld	s0,48(sp)
    800042f4:	74a2                	ld	s1,40(sp)
    800042f6:	7902                	ld	s2,32(sp)
    800042f8:	6121                	addi	sp,sp,64
    800042fa:	8082                	ret
    800042fc:	ec4e                	sd	s3,24(sp)
    800042fe:	e852                	sd	s4,16(sp)
    80004300:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80004302:	00021a97          	auipc	s5,0x21
    80004306:	c16a8a93          	addi	s5,s5,-1002 # 80024f18 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    8000430a:	00021a17          	auipc	s4,0x21
    8000430e:	bdea0a13          	addi	s4,s4,-1058 # 80024ee8 <log>
    80004312:	018a2583          	lw	a1,24(s4)
    80004316:	012585bb          	addw	a1,a1,s2
    8000431a:	2585                	addiw	a1,a1,1
    8000431c:	024a2503          	lw	a0,36(s4)
    80004320:	d1bfe0ef          	jal	8000303a <bread>
    80004324:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80004326:	000aa583          	lw	a1,0(s5)
    8000432a:	024a2503          	lw	a0,36(s4)
    8000432e:	d0dfe0ef          	jal	8000303a <bread>
    80004332:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004334:	40000613          	li	a2,1024
    80004338:	05850593          	addi	a1,a0,88
    8000433c:	05848513          	addi	a0,s1,88
    80004340:	a2bfc0ef          	jal	80000d6a <memmove>
    bwrite(to); // write the log
    80004344:	8526                	mv	a0,s1
    80004346:	dcbfe0ef          	jal	80003110 <bwrite>
    brelse(from);
    8000434a:	854e                	mv	a0,s3
    8000434c:	df7fe0ef          	jal	80003142 <brelse>
    brelse(to);
    80004350:	8526                	mv	a0,s1
    80004352:	df1fe0ef          	jal	80003142 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004356:	2905                	addiw	s2,s2,1
    80004358:	0a91                	addi	s5,s5,4
    8000435a:	02ca2783          	lw	a5,44(s4)
    8000435e:	faf94ae3          	blt	s2,a5,80004312 <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    80004362:	cc5ff0ef          	jal	80004026 <write_head>
    install_trans(0); // Now install writes to home locations
    80004366:	4501                	li	a0,0
    80004368:	d1dff0ef          	jal	80004084 <install_trans>
    log.lh.n = 0;
    8000436c:	00021797          	auipc	a5,0x21
    80004370:	ba07a423          	sw	zero,-1112(a5) # 80024f14 <log+0x2c>
    write_head(); // Erase the transaction from the log
    80004374:	cb3ff0ef          	jal	80004026 <write_head>
    80004378:	69e2                	ld	s3,24(sp)
    8000437a:	6a42                	ld	s4,16(sp)
    8000437c:	6aa2                	ld	s5,8(sp)
    8000437e:	b70d                	j	800042a0 <end_op+0x42>

0000000080004380 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004380:	1101                	addi	sp,sp,-32
    80004382:	ec06                	sd	ra,24(sp)
    80004384:	e822                	sd	s0,16(sp)
    80004386:	e426                	sd	s1,8(sp)
    80004388:	1000                	addi	s0,sp,32
    8000438a:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    8000438c:	00021517          	auipc	a0,0x21
    80004390:	b5c50513          	addi	a0,a0,-1188 # 80024ee8 <log>
    80004394:	8b7fc0ef          	jal	80000c4a <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80004398:	00021617          	auipc	a2,0x21
    8000439c:	b7c62603          	lw	a2,-1156(a2) # 80024f14 <log+0x2c>
    800043a0:	47f5                	li	a5,29
    800043a2:	04c7cd63          	blt	a5,a2,800043fc <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    800043a6:	00021797          	auipc	a5,0x21
    800043aa:	b5e7a783          	lw	a5,-1186(a5) # 80024f04 <log+0x1c>
    800043ae:	04f05d63          	blez	a5,80004408 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800043b2:	4781                	li	a5,0
    800043b4:	06c05063          	blez	a2,80004414 <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    800043b8:	44cc                	lw	a1,12(s1)
    800043ba:	00021717          	auipc	a4,0x21
    800043be:	b5e70713          	addi	a4,a4,-1186 # 80024f18 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    800043c2:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    800043c4:	4314                	lw	a3,0(a4)
    800043c6:	04b68763          	beq	a3,a1,80004414 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    800043ca:	2785                	addiw	a5,a5,1
    800043cc:	0711                	addi	a4,a4,4
    800043ce:	fef61be3          	bne	a2,a5,800043c4 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    800043d2:	060a                	slli	a2,a2,0x2
    800043d4:	02060613          	addi	a2,a2,32
    800043d8:	00021797          	auipc	a5,0x21
    800043dc:	b1078793          	addi	a5,a5,-1264 # 80024ee8 <log>
    800043e0:	97b2                	add	a5,a5,a2
    800043e2:	44d8                	lw	a4,12(s1)
    800043e4:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    800043e6:	8526                	mv	a0,s1
    800043e8:	ddffe0ef          	jal	800031c6 <bpin>
    log.lh.n++;
    800043ec:	00021717          	auipc	a4,0x21
    800043f0:	afc70713          	addi	a4,a4,-1284 # 80024ee8 <log>
    800043f4:	575c                	lw	a5,44(a4)
    800043f6:	2785                	addiw	a5,a5,1
    800043f8:	d75c                	sw	a5,44(a4)
    800043fa:	a815                	j	8000442e <log_write+0xae>
    panic("too big a transaction");
    800043fc:	00004517          	auipc	a0,0x4
    80004400:	13c50513          	addi	a0,a0,316 # 80008538 <etext+0x538>
    80004404:	c52fc0ef          	jal	80000856 <panic>
    panic("log_write outside of trans");
    80004408:	00004517          	auipc	a0,0x4
    8000440c:	14850513          	addi	a0,a0,328 # 80008550 <etext+0x550>
    80004410:	c46fc0ef          	jal	80000856 <panic>
  log.lh.block[i] = b->blockno;
    80004414:	00279693          	slli	a3,a5,0x2
    80004418:	02068693          	addi	a3,a3,32
    8000441c:	00021717          	auipc	a4,0x21
    80004420:	acc70713          	addi	a4,a4,-1332 # 80024ee8 <log>
    80004424:	9736                	add	a4,a4,a3
    80004426:	44d4                	lw	a3,12(s1)
    80004428:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    8000442a:	faf60ee3          	beq	a2,a5,800043e6 <log_write+0x66>
  }
  release(&log.lock);
    8000442e:	00021517          	auipc	a0,0x21
    80004432:	aba50513          	addi	a0,a0,-1350 # 80024ee8 <log>
    80004436:	89dfc0ef          	jal	80000cd2 <release>
}
    8000443a:	60e2                	ld	ra,24(sp)
    8000443c:	6442                	ld	s0,16(sp)
    8000443e:	64a2                	ld	s1,8(sp)
    80004440:	6105                	addi	sp,sp,32
    80004442:	8082                	ret

0000000080004444 <sys_sync>:

uint64
sys_sync(void)
{
    80004444:	1101                	addi	sp,sp,-32
    80004446:	ec06                	sd	ra,24(sp)
    80004448:	e822                	sd	s0,16(sp)
    8000444a:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    8000444c:	00021517          	auipc	a0,0x21
    80004450:	a9c50513          	addi	a0,a0,-1380 # 80024ee8 <log>
    80004454:	ff6fc0ef          	jal	80000c4a <acquire>
  if (log.committing || log.outstanding > 0) {
    80004458:	00021797          	auipc	a5,0x21
    8000445c:	ab07a783          	lw	a5,-1360(a5) # 80024f08 <log+0x20>
    80004460:	e799                	bnez	a5,8000446e <sys_sync+0x2a>
    80004462:	00021797          	auipc	a5,0x21
    80004466:	aa27a783          	lw	a5,-1374(a5) # 80024f04 <log+0x1c>
    8000446a:	02f05c63          	blez	a5,800044a2 <sys_sync+0x5e>
    8000446e:	e426                	sd	s1,8(sp)
    80004470:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80004472:	00021917          	auipc	s2,0x21
    80004476:	a9e92903          	lw	s2,-1378(s2) # 80024f10 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    8000447a:	00021497          	auipc	s1,0x21
    8000447e:	a6e48493          	addi	s1,s1,-1426 # 80024ee8 <log>
    80004482:	8526                	mv	a0,s1
    80004484:	b71fd0ef          	jal	80001ff4 <sleep_prepare>
      release(&log.lock);
    80004488:	8526                	mv	a0,s1
    8000448a:	849fc0ef          	jal	80000cd2 <release>
      sleep();
    8000448e:	ba3fd0ef          	jal	80002030 <sleep>
      acquire(&log.lock);
    80004492:	8526                	mv	a0,s1
    80004494:	fb6fc0ef          	jal	80000c4a <acquire>
    while (log.ncommit < n) {
    80004498:	549c                	lw	a5,40(s1)
    8000449a:	fef954e3          	bge	s2,a5,80004482 <sys_sync+0x3e>
    8000449e:	64a2                	ld	s1,8(sp)
    800044a0:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    800044a2:	00021517          	auipc	a0,0x21
    800044a6:	a4650513          	addi	a0,a0,-1466 # 80024ee8 <log>
    800044aa:	829fc0ef          	jal	80000cd2 <release>
  return 0;
}
    800044ae:	4501                	li	a0,0
    800044b0:	60e2                	ld	ra,24(sp)
    800044b2:	6442                	ld	s0,16(sp)
    800044b4:	6105                	addi	sp,sp,32
    800044b6:	8082                	ret

00000000800044b8 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800044b8:	1101                	addi	sp,sp,-32
    800044ba:	ec06                	sd	ra,24(sp)
    800044bc:	e822                	sd	s0,16(sp)
    800044be:	e426                	sd	s1,8(sp)
    800044c0:	e04a                	sd	s2,0(sp)
    800044c2:	1000                	addi	s0,sp,32
    800044c4:	84aa                	mv	s1,a0
    800044c6:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800044c8:	00004597          	auipc	a1,0x4
    800044cc:	0a858593          	addi	a1,a1,168 # 80008570 <etext+0x570>
    800044d0:	0521                	addi	a0,a0,8
    800044d2:	ef8fc0ef          	jal	80000bca <initlock>
  lk->name = name;
    800044d6:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    800044da:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800044de:	0204a423          	sw	zero,40(s1)
}
    800044e2:	60e2                	ld	ra,24(sp)
    800044e4:	6442                	ld	s0,16(sp)
    800044e6:	64a2                	ld	s1,8(sp)
    800044e8:	6902                	ld	s2,0(sp)
    800044ea:	6105                	addi	sp,sp,32
    800044ec:	8082                	ret

00000000800044ee <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    800044ee:	1101                	addi	sp,sp,-32
    800044f0:	ec06                	sd	ra,24(sp)
    800044f2:	e822                	sd	s0,16(sp)
    800044f4:	e426                	sd	s1,8(sp)
    800044f6:	e04a                	sd	s2,0(sp)
    800044f8:	1000                	addi	s0,sp,32
    800044fa:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800044fc:	00850913          	addi	s2,a0,8
    80004500:	854a                	mv	a0,s2
    80004502:	f48fc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    80004506:	409c                	lw	a5,0(s1)
    80004508:	cf91                	beqz	a5,80004524 <acquiresleep+0x36>
    sleep_prepare(lk);
    8000450a:	8526                	mv	a0,s1
    8000450c:	ae9fd0ef          	jal	80001ff4 <sleep_prepare>
    release(&lk->lk);
    80004510:	854a                	mv	a0,s2
    80004512:	fc0fc0ef          	jal	80000cd2 <release>
    sleep();
    80004516:	b1bfd0ef          	jal	80002030 <sleep>
    acquire(&lk->lk);
    8000451a:	854a                	mv	a0,s2
    8000451c:	f2efc0ef          	jal	80000c4a <acquire>
  while (lk->locked) {
    80004520:	409c                	lw	a5,0(s1)
    80004522:	f7e5                	bnez	a5,8000450a <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80004524:	4785                	li	a5,1
    80004526:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004528:	c56fd0ef          	jal	8000197e <myproc>
    8000452c:	595c                	lw	a5,52(a0)
    8000452e:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004530:	854a                	mv	a0,s2
    80004532:	fa0fc0ef          	jal	80000cd2 <release>
}
    80004536:	60e2                	ld	ra,24(sp)
    80004538:	6442                	ld	s0,16(sp)
    8000453a:	64a2                	ld	s1,8(sp)
    8000453c:	6902                	ld	s2,0(sp)
    8000453e:	6105                	addi	sp,sp,32
    80004540:	8082                	ret

0000000080004542 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004542:	1101                	addi	sp,sp,-32
    80004544:	ec06                	sd	ra,24(sp)
    80004546:	e822                	sd	s0,16(sp)
    80004548:	e426                	sd	s1,8(sp)
    8000454a:	e04a                	sd	s2,0(sp)
    8000454c:	1000                	addi	s0,sp,32
    8000454e:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004550:	00850913          	addi	s2,a0,8
    80004554:	854a                	mv	a0,s2
    80004556:	ef4fc0ef          	jal	80000c4a <acquire>
  lk->locked = 0;
    8000455a:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000455e:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004562:	8526                	mv	a0,s1
    80004564:	afdfd0ef          	jal	80002060 <wakeup>
  release(&lk->lk);
    80004568:	854a                	mv	a0,s2
    8000456a:	f68fc0ef          	jal	80000cd2 <release>
}
    8000456e:	60e2                	ld	ra,24(sp)
    80004570:	6442                	ld	s0,16(sp)
    80004572:	64a2                	ld	s1,8(sp)
    80004574:	6902                	ld	s2,0(sp)
    80004576:	6105                	addi	sp,sp,32
    80004578:	8082                	ret

000000008000457a <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000457a:	7179                	addi	sp,sp,-48
    8000457c:	f406                	sd	ra,40(sp)
    8000457e:	f022                	sd	s0,32(sp)
    80004580:	ec26                	sd	s1,24(sp)
    80004582:	e84a                	sd	s2,16(sp)
    80004584:	1800                	addi	s0,sp,48
    80004586:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    80004588:	00850913          	addi	s2,a0,8
    8000458c:	854a                	mv	a0,s2
    8000458e:	ebcfc0ef          	jal	80000c4a <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004592:	409c                	lw	a5,0(s1)
    80004594:	ef81                	bnez	a5,800045ac <holdingsleep+0x32>
    80004596:	4481                	li	s1,0
  release(&lk->lk);
    80004598:	854a                	mv	a0,s2
    8000459a:	f38fc0ef          	jal	80000cd2 <release>
  return r;
}
    8000459e:	8526                	mv	a0,s1
    800045a0:	70a2                	ld	ra,40(sp)
    800045a2:	7402                	ld	s0,32(sp)
    800045a4:	64e2                	ld	s1,24(sp)
    800045a6:	6942                	ld	s2,16(sp)
    800045a8:	6145                	addi	sp,sp,48
    800045aa:	8082                	ret
    800045ac:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800045ae:	0284a983          	lw	s3,40(s1)
    800045b2:	bccfd0ef          	jal	8000197e <myproc>
    800045b6:	5944                	lw	s1,52(a0)
    800045b8:	413484b3          	sub	s1,s1,s3
    800045bc:	0014b493          	seqz	s1,s1
    800045c0:	69a2                	ld	s3,8(sp)
    800045c2:	bfd9                	j	80004598 <holdingsleep+0x1e>

00000000800045c4 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800045c4:	1141                	addi	sp,sp,-16
    800045c6:	e406                	sd	ra,8(sp)
    800045c8:	e022                	sd	s0,0(sp)
    800045ca:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800045cc:	00004597          	auipc	a1,0x4
    800045d0:	fb458593          	addi	a1,a1,-76 # 80008580 <etext+0x580>
    800045d4:	00021517          	auipc	a0,0x21
    800045d8:	a5c50513          	addi	a0,a0,-1444 # 80025030 <ftable>
    800045dc:	deefc0ef          	jal	80000bca <initlock>
}
    800045e0:	60a2                	ld	ra,8(sp)
    800045e2:	6402                	ld	s0,0(sp)
    800045e4:	0141                	addi	sp,sp,16
    800045e6:	8082                	ret

00000000800045e8 <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    800045e8:	1101                	addi	sp,sp,-32
    800045ea:	ec06                	sd	ra,24(sp)
    800045ec:	e822                	sd	s0,16(sp)
    800045ee:	e426                	sd	s1,8(sp)
    800045f0:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800045f2:	00021517          	auipc	a0,0x21
    800045f6:	a3e50513          	addi	a0,a0,-1474 # 80025030 <ftable>
    800045fa:	e50fc0ef          	jal	80000c4a <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800045fe:	00021497          	auipc	s1,0x21
    80004602:	a4a48493          	addi	s1,s1,-1462 # 80025048 <ftable+0x18>
    80004606:	00022717          	auipc	a4,0x22
    8000460a:	9e270713          	addi	a4,a4,-1566 # 80025fe8 <disk>
    if (f->ref == 0) {
    8000460e:	40dc                	lw	a5,4(s1)
    80004610:	cf89                	beqz	a5,8000462a <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004612:	02848493          	addi	s1,s1,40
    80004616:	fee49ce3          	bne	s1,a4,8000460e <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    8000461a:	00021517          	auipc	a0,0x21
    8000461e:	a1650513          	addi	a0,a0,-1514 # 80025030 <ftable>
    80004622:	eb0fc0ef          	jal	80000cd2 <release>
  return 0;
    80004626:	4481                	li	s1,0
    80004628:	a809                	j	8000463a <filealloc+0x52>
      f->ref = 1;
    8000462a:	4785                	li	a5,1
    8000462c:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000462e:	00021517          	auipc	a0,0x21
    80004632:	a0250513          	addi	a0,a0,-1534 # 80025030 <ftable>
    80004636:	e9cfc0ef          	jal	80000cd2 <release>
}
    8000463a:	8526                	mv	a0,s1
    8000463c:	60e2                	ld	ra,24(sp)
    8000463e:	6442                	ld	s0,16(sp)
    80004640:	64a2                	ld	s1,8(sp)
    80004642:	6105                	addi	sp,sp,32
    80004644:	8082                	ret

0000000080004646 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    80004646:	1101                	addi	sp,sp,-32
    80004648:	ec06                	sd	ra,24(sp)
    8000464a:	e822                	sd	s0,16(sp)
    8000464c:	e426                	sd	s1,8(sp)
    8000464e:	1000                	addi	s0,sp,32
    80004650:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004652:	00021517          	auipc	a0,0x21
    80004656:	9de50513          	addi	a0,a0,-1570 # 80025030 <ftable>
    8000465a:	df0fc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    8000465e:	40dc                	lw	a5,4(s1)
    80004660:	02f05063          	blez	a5,80004680 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80004664:	2785                	addiw	a5,a5,1
    80004666:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004668:	00021517          	auipc	a0,0x21
    8000466c:	9c850513          	addi	a0,a0,-1592 # 80025030 <ftable>
    80004670:	e62fc0ef          	jal	80000cd2 <release>
  return f;
}
    80004674:	8526                	mv	a0,s1
    80004676:	60e2                	ld	ra,24(sp)
    80004678:	6442                	ld	s0,16(sp)
    8000467a:	64a2                	ld	s1,8(sp)
    8000467c:	6105                	addi	sp,sp,32
    8000467e:	8082                	ret
    panic("filedup");
    80004680:	00004517          	auipc	a0,0x4
    80004684:	f0850513          	addi	a0,a0,-248 # 80008588 <etext+0x588>
    80004688:	9cefc0ef          	jal	80000856 <panic>

000000008000468c <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    8000468c:	7139                	addi	sp,sp,-64
    8000468e:	fc06                	sd	ra,56(sp)
    80004690:	f822                	sd	s0,48(sp)
    80004692:	f426                	sd	s1,40(sp)
    80004694:	0080                	addi	s0,sp,64
    80004696:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004698:	00021517          	auipc	a0,0x21
    8000469c:	99850513          	addi	a0,a0,-1640 # 80025030 <ftable>
    800046a0:	daafc0ef          	jal	80000c4a <acquire>
  if (f->ref < 1)
    800046a4:	40dc                	lw	a5,4(s1)
    800046a6:	04f05a63          	blez	a5,800046fa <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    800046aa:	37fd                	addiw	a5,a5,-1
    800046ac:	c0dc                	sw	a5,4(s1)
    800046ae:	06f04063          	bgtz	a5,8000470e <fileclose+0x82>
    800046b2:	f04a                	sd	s2,32(sp)
    800046b4:	ec4e                	sd	s3,24(sp)
    800046b6:	e852                	sd	s4,16(sp)
    800046b8:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800046ba:	0004a903          	lw	s2,0(s1)
    800046be:	0094c783          	lbu	a5,9(s1)
    800046c2:	89be                	mv	s3,a5
    800046c4:	689c                	ld	a5,16(s1)
    800046c6:	8a3e                	mv	s4,a5
    800046c8:	6c9c                	ld	a5,24(s1)
    800046ca:	8abe                	mv	s5,a5
  f->ref = 0;
    800046cc:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800046d0:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800046d4:	00021517          	auipc	a0,0x21
    800046d8:	95c50513          	addi	a0,a0,-1700 # 80025030 <ftable>
    800046dc:	df6fc0ef          	jal	80000cd2 <release>

  if (ff.type == FD_PIPE) {
    800046e0:	4785                	li	a5,1
    800046e2:	04f90163          	beq	s2,a5,80004724 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    800046e6:	ffe9079b          	addiw	a5,s2,-2
    800046ea:	4705                	li	a4,1
    800046ec:	04f77563          	bgeu	a4,a5,80004736 <fileclose+0xaa>
    800046f0:	7902                	ld	s2,32(sp)
    800046f2:	69e2                	ld	s3,24(sp)
    800046f4:	6a42                	ld	s4,16(sp)
    800046f6:	6aa2                	ld	s5,8(sp)
    800046f8:	a00d                	j	8000471a <fileclose+0x8e>
    800046fa:	f04a                	sd	s2,32(sp)
    800046fc:	ec4e                	sd	s3,24(sp)
    800046fe:	e852                	sd	s4,16(sp)
    80004700:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004702:	00004517          	auipc	a0,0x4
    80004706:	e8e50513          	addi	a0,a0,-370 # 80008590 <etext+0x590>
    8000470a:	94cfc0ef          	jal	80000856 <panic>
    release(&ftable.lock);
    8000470e:	00021517          	auipc	a0,0x21
    80004712:	92250513          	addi	a0,a0,-1758 # 80025030 <ftable>
    80004716:	dbcfc0ef          	jal	80000cd2 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    8000471a:	70e2                	ld	ra,56(sp)
    8000471c:	7442                	ld	s0,48(sp)
    8000471e:	74a2                	ld	s1,40(sp)
    80004720:	6121                	addi	sp,sp,64
    80004722:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004724:	85ce                	mv	a1,s3
    80004726:	8552                	mv	a0,s4
    80004728:	45c000ef          	jal	80004b84 <pipeclose>
    8000472c:	7902                	ld	s2,32(sp)
    8000472e:	69e2                	ld	s3,24(sp)
    80004730:	6a42                	ld	s4,16(sp)
    80004732:	6aa2                	ld	s5,8(sp)
    80004734:	b7dd                	j	8000471a <fileclose+0x8e>
    begin_op();
    80004736:	a9dff0ef          	jal	800041d2 <begin_op>
    iput(ff.ip);
    8000473a:	8556                	mv	a0,s5
    8000473c:	9a0ff0ef          	jal	800038dc <iput>
    end_op();
    80004740:	b1fff0ef          	jal	8000425e <end_op>
    80004744:	7902                	ld	s2,32(sp)
    80004746:	69e2                	ld	s3,24(sp)
    80004748:	6a42                	ld	s4,16(sp)
    8000474a:	6aa2                	ld	s5,8(sp)
    8000474c:	b7f9                	j	8000471a <fileclose+0x8e>

000000008000474e <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    8000474e:	715d                	addi	sp,sp,-80
    80004750:	e486                	sd	ra,72(sp)
    80004752:	e0a2                	sd	s0,64(sp)
    80004754:	fc26                	sd	s1,56(sp)
    80004756:	f052                	sd	s4,32(sp)
    80004758:	0880                	addi	s0,sp,80
    8000475a:	84aa                	mv	s1,a0
    8000475c:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    8000475e:	a20fd0ef          	jal	8000197e <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    80004762:	409c                	lw	a5,0(s1)
    80004764:	37f9                	addiw	a5,a5,-2
    80004766:	4705                	li	a4,1
    80004768:	04f76963          	bltu	a4,a5,800047ba <filestat+0x6c>
    8000476c:	f84a                	sd	s2,48(sp)
    8000476e:	f44e                	sd	s3,40(sp)
    80004770:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    80004772:	fb840993          	addi	s3,s0,-72
    80004776:	4661                	li	a2,24
    80004778:	4581                	li	a1,0
    8000477a:	854e                	mv	a0,s3
    8000477c:	d8efc0ef          	jal	80000d0a <memset>
    ilock(f->ip);
    80004780:	6c88                	ld	a0,24(s1)
    80004782:	f61fe0ef          	jal	800036e2 <ilock>
    stati(f->ip, &st);
    80004786:	85ce                	mv	a1,s3
    80004788:	6c88                	ld	a0,24(s1)
    8000478a:	b7cff0ef          	jal	80003b06 <stati>
    iunlock(f->ip);
    8000478e:	6c88                	ld	a0,24(s1)
    80004790:	810ff0ef          	jal	800037a0 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004794:	4761                	li	a4,24
    80004796:	86ce                	mv	a3,s3
    80004798:	8652                	mv	a2,s4
    8000479a:	04893583          	ld	a1,72(s2)
    8000479e:	05093503          	ld	a0,80(s2)
    800047a2:	e1ffc0ef          	jal	800015c0 <copyout>
    800047a6:	41f5551b          	sraiw	a0,a0,0x1f
    800047aa:	7942                	ld	s2,48(sp)
    800047ac:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800047ae:	60a6                	ld	ra,72(sp)
    800047b0:	6406                	ld	s0,64(sp)
    800047b2:	74e2                	ld	s1,56(sp)
    800047b4:	7a02                	ld	s4,32(sp)
    800047b6:	6161                	addi	sp,sp,80
    800047b8:	8082                	ret
  return -1;
    800047ba:	557d                	li	a0,-1
    800047bc:	bfcd                	j	800047ae <filestat+0x60>

00000000800047be <fileinfo>:

/* MODULE 3: File Descriptor Info */
int
fileinfo(struct file *f, uint64 addr)
{
    800047be:	7139                	addi	sp,sp,-64
    800047c0:	fc06                	sd	ra,56(sp)
    800047c2:	f822                	sd	s0,48(sp)
    800047c4:	f426                	sd	s1,40(sp)
    800047c6:	f04a                	sd	s2,32(sp)
    800047c8:	0080                	addi	s0,sp,64
    800047ca:	84aa                	mv	s1,a0
    800047cc:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800047ce:	9b0fd0ef          	jal	8000197e <myproc>
  struct fd_info kinfo;

  if (f == 0 || p == 0)
    800047d2:	cce9                	beqz	s1,800048ac <fileinfo+0xee>
    800047d4:	cd61                	beqz	a0,800048ac <fileinfo+0xee>
    return -1;

  memset(&kinfo, 0, sizeof(kinfo));
    800047d6:	02000613          	li	a2,32
    800047da:	4581                	li	a1,0
    800047dc:	fc040513          	addi	a0,s0,-64
    800047e0:	d2afc0ef          	jal	80000d0a <memset>

  acquire(&ftable.lock);
    800047e4:	00021517          	auipc	a0,0x21
    800047e8:	84c50513          	addi	a0,a0,-1972 # 80025030 <ftable>
    800047ec:	c5efc0ef          	jal	80000c4a <acquire>
  kinfo.ref = f->ref;
    800047f0:	40dc                	lw	a5,4(s1)
    800047f2:	fcf42223          	sw	a5,-60(s0)
  kinfo.readable = f->readable ? 1 : 0;
    800047f6:	0084c783          	lbu	a5,8(s1)
    800047fa:	00f037b3          	snez	a5,a5
    800047fe:	fcf42423          	sw	a5,-56(s0)
  kinfo.writable = f->writable ? 1 : 0;
    80004802:	0094c783          	lbu	a5,9(s1)
    80004806:	00f037b3          	snez	a5,a5
    8000480a:	fcf42623          	sw	a5,-52(s0)

  if (f->type == FD_PIPE) {
    8000480e:	409c                	lw	a5,0(s1)
    80004810:	4705                	li	a4,1
    80004812:	00e78b63          	beq	a5,a4,80004828 <fileinfo+0x6a>
    kinfo.offset = 0;
    kinfo.size = 0;
    kinfo.inum = 0;
    kinfo.major = 0;
    kinfo.minor = 0;
  } else if (f->type == FD_INODE) {
    80004816:	4709                	li	a4,2
    80004818:	04e78a63          	beq	a5,a4,8000486c <fileinfo+0xae>
    kinfo.offset = f->off;
    if (f->ip) {
      kinfo.size = f->ip->size;
      kinfo.inum = f->ip->inum;
    }
  } else if (f->type == FD_DEVICE) {
    8000481c:	470d                	li	a4,3
    8000481e:	06e78563          	beq	a5,a4,80004888 <fileinfo+0xca>
    if (f->ip) {
      kinfo.inum = f->ip->inum;
      kinfo.minor = f->ip->minor;
    }
  } else {
    kinfo.type = FD_TYPE_NONE;
    80004822:	fc042023          	sw	zero,-64(s0)
    80004826:	a829                	j	80004840 <fileinfo+0x82>
    kinfo.type = FD_TYPE_PIPE;
    80004828:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    8000482c:	fc042823          	sw	zero,-48(s0)
    kinfo.size = 0;
    80004830:	fc042a23          	sw	zero,-44(s0)
    kinfo.inum = 0;
    80004834:	fc042c23          	sw	zero,-40(s0)
    kinfo.major = 0;
    80004838:	fc041e23          	sh	zero,-36(s0)
    kinfo.minor = 0;
    8000483c:	fc041f23          	sh	zero,-34(s0)
  }
  release(&ftable.lock);
    80004840:	00020517          	auipc	a0,0x20
    80004844:	7f050513          	addi	a0,a0,2032 # 80025030 <ftable>
    80004848:	c8afc0ef          	jal	80000cd2 <release>

  if (either_copyout(1, addr, &kinfo, sizeof(kinfo)) < 0)
    8000484c:	02000693          	li	a3,32
    80004850:	fc040613          	addi	a2,s0,-64
    80004854:	85ca                	mv	a1,s2
    80004856:	4505                	li	a0,1
    80004858:	b4bfd0ef          	jal	800023a2 <either_copyout>
    8000485c:	41f5551b          	sraiw	a0,a0,0x1f
    return -1;

  return 0;
}
    80004860:	70e2                	ld	ra,56(sp)
    80004862:	7442                	ld	s0,48(sp)
    80004864:	74a2                	ld	s1,40(sp)
    80004866:	7902                	ld	s2,32(sp)
    80004868:	6121                	addi	sp,sp,64
    8000486a:	8082                	ret
    kinfo.type = FD_TYPE_INODE;
    8000486c:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = f->off;
    80004870:	509c                	lw	a5,32(s1)
    80004872:	fcf42823          	sw	a5,-48(s0)
    if (f->ip) {
    80004876:	6c9c                	ld	a5,24(s1)
    80004878:	d7e1                	beqz	a5,80004840 <fileinfo+0x82>
      kinfo.size = f->ip->size;
    8000487a:	47f8                	lw	a4,76(a5)
    8000487c:	fce42a23          	sw	a4,-44(s0)
      kinfo.inum = f->ip->inum;
    80004880:	43dc                	lw	a5,4(a5)
    80004882:	fcf42c23          	sw	a5,-40(s0)
    80004886:	bf6d                	j	80004840 <fileinfo+0x82>
    kinfo.type = FD_TYPE_DEVICE;
    80004888:	fcf42023          	sw	a5,-64(s0)
    kinfo.offset = 0;
    8000488c:	fc042823          	sw	zero,-48(s0)
    kinfo.major = f->major;
    80004890:	0244d783          	lhu	a5,36(s1)
    80004894:	fcf41e23          	sh	a5,-36(s0)
    if (f->ip) {
    80004898:	6c9c                	ld	a5,24(s1)
    8000489a:	d3dd                	beqz	a5,80004840 <fileinfo+0x82>
      kinfo.inum = f->ip->inum;
    8000489c:	43d8                	lw	a4,4(a5)
    8000489e:	fce42c23          	sw	a4,-40(s0)
      kinfo.minor = f->ip->minor;
    800048a2:	0487d783          	lhu	a5,72(a5)
    800048a6:	fcf41f23          	sh	a5,-34(s0)
    800048aa:	bf59                	j	80004840 <fileinfo+0x82>
    return -1;
    800048ac:	557d                	li	a0,-1
    800048ae:	bf4d                	j	80004860 <fileinfo+0xa2>

00000000800048b0 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800048b0:	7179                	addi	sp,sp,-48
    800048b2:	f406                	sd	ra,40(sp)
    800048b4:	f022                	sd	s0,32(sp)
    800048b6:	e84a                	sd	s2,16(sp)
    800048b8:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    800048ba:	00854783          	lbu	a5,8(a0)
    800048be:	c3dd                	beqz	a5,80004964 <fileread+0xb4>
    800048c0:	ec26                	sd	s1,24(sp)
    800048c2:	e44e                	sd	s3,8(sp)
    800048c4:	84aa                	mv	s1,a0
    800048c6:	892e                	mv	s2,a1
    800048c8:	89b2                	mv	s3,a2
    800048ca:	01f6579b          	srliw	a5,a2,0x1f
    800048ce:	ebc9                	bnez	a5,80004960 <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    800048d0:	411c                	lw	a5,0(a0)
    800048d2:	4705                	li	a4,1
    800048d4:	04e78363          	beq	a5,a4,8000491a <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800048d8:	470d                	li	a4,3
    800048da:	04e78763          	beq	a5,a4,80004928 <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    800048de:	4709                	li	a4,2
    800048e0:	06e79a63          	bne	a5,a4,80004954 <fileread+0xa4>
    ilock(f->ip);
    800048e4:	6d08                	ld	a0,24(a0)
    800048e6:	dfdfe0ef          	jal	800036e2 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    800048ea:	874e                	mv	a4,s3
    800048ec:	5094                	lw	a3,32(s1)
    800048ee:	864a                	mv	a2,s2
    800048f0:	4585                	li	a1,1
    800048f2:	6c88                	ld	a0,24(s1)
    800048f4:	a40ff0ef          	jal	80003b34 <readi>
    800048f8:	892a                	mv	s2,a0
    800048fa:	00a05563          	blez	a0,80004904 <fileread+0x54>
      f->off += r;
    800048fe:	509c                	lw	a5,32(s1)
    80004900:	9fa9                	addw	a5,a5,a0
    80004902:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004904:	6c88                	ld	a0,24(s1)
    80004906:	e9bfe0ef          	jal	800037a0 <iunlock>
    8000490a:	64e2                	ld	s1,24(sp)
    8000490c:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    8000490e:	854a                	mv	a0,s2
    80004910:	70a2                	ld	ra,40(sp)
    80004912:	7402                	ld	s0,32(sp)
    80004914:	6942                	ld	s2,16(sp)
    80004916:	6145                	addi	sp,sp,48
    80004918:	8082                	ret
    r = piperead(f->pipe, addr, n);
    8000491a:	6908                	ld	a0,16(a0)
    8000491c:	3e2000ef          	jal	80004cfe <piperead>
    80004920:	892a                	mv	s2,a0
    80004922:	64e2                	ld	s1,24(sp)
    80004924:	69a2                	ld	s3,8(sp)
    80004926:	b7e5                	j	8000490e <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004928:	02451783          	lh	a5,36(a0)
    8000492c:	03079693          	slli	a3,a5,0x30
    80004930:	92c1                	srli	a3,a3,0x30
    80004932:	4725                	li	a4,9
    80004934:	02d76b63          	bltu	a4,a3,8000496a <fileread+0xba>
    80004938:	0792                	slli	a5,a5,0x4
    8000493a:	00020717          	auipc	a4,0x20
    8000493e:	65670713          	addi	a4,a4,1622 # 80024f90 <devsw>
    80004942:	97ba                	add	a5,a5,a4
    80004944:	639c                	ld	a5,0(a5)
    80004946:	c79d                	beqz	a5,80004974 <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    80004948:	4505                	li	a0,1
    8000494a:	9782                	jalr	a5
    8000494c:	892a                	mv	s2,a0
    8000494e:	64e2                	ld	s1,24(sp)
    80004950:	69a2                	ld	s3,8(sp)
    80004952:	bf75                	j	8000490e <fileread+0x5e>
    panic("fileread");
    80004954:	00004517          	auipc	a0,0x4
    80004958:	c4c50513          	addi	a0,a0,-948 # 800085a0 <etext+0x5a0>
    8000495c:	efbfb0ef          	jal	80000856 <panic>
    80004960:	64e2                	ld	s1,24(sp)
    80004962:	69a2                	ld	s3,8(sp)
    return -1;
    80004964:	57fd                	li	a5,-1
    80004966:	893e                	mv	s2,a5
    80004968:	b75d                	j	8000490e <fileread+0x5e>
      return -1;
    8000496a:	57fd                	li	a5,-1
    8000496c:	893e                	mv	s2,a5
    8000496e:	64e2                	ld	s1,24(sp)
    80004970:	69a2                	ld	s3,8(sp)
    80004972:	bf71                	j	8000490e <fileread+0x5e>
    80004974:	57fd                	li	a5,-1
    80004976:	893e                	mv	s2,a5
    80004978:	64e2                	ld	s1,24(sp)
    8000497a:	69a2                	ld	s3,8(sp)
    8000497c:	bf49                	j	8000490e <fileread+0x5e>

000000008000497e <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    8000497e:	00954783          	lbu	a5,9(a0)
    80004982:	12078b63          	beqz	a5,80004ab8 <filewrite+0x13a>
{
    80004986:	711d                	addi	sp,sp,-96
    80004988:	ec86                	sd	ra,88(sp)
    8000498a:	e8a2                	sd	s0,80(sp)
    8000498c:	e0ca                	sd	s2,64(sp)
    8000498e:	f456                	sd	s5,40(sp)
    80004990:	f05a                	sd	s6,32(sp)
    80004992:	1080                	addi	s0,sp,96
    80004994:	892a                	mv	s2,a0
    80004996:	8b2e                	mv	s6,a1
    80004998:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    8000499a:	01f6579b          	srliw	a5,a2,0x1f
    8000499e:	0e079d63          	bnez	a5,80004a98 <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    800049a2:	411c                	lw	a5,0(a0)
    800049a4:	4705                	li	a4,1
    800049a6:	02e78a63          	beq	a5,a4,800049da <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800049aa:	470d                	li	a4,3
    800049ac:	02e78b63          	beq	a5,a4,800049e2 <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    800049b0:	4709                	li	a4,2
    800049b2:	0ce79763          	bne	a5,a4,80004a80 <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    800049b6:	0ec05763          	blez	a2,80004aa4 <filewrite+0x126>
    800049ba:	e4a6                	sd	s1,72(sp)
    800049bc:	fc4e                	sd	s3,56(sp)
    800049be:	f852                	sd	s4,48(sp)
    800049c0:	ec5e                	sd	s7,24(sp)
    800049c2:	e862                	sd	s8,16(sp)
    800049c4:	e466                	sd	s9,8(sp)
    int i = 0;
    800049c6:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    800049c8:	6b85                	lui	s7,0x1
    800049ca:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800049ce:	6785                	lui	a5,0x1
    800049d0:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    800049d4:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800049d6:	4c05                	li	s8,1
    800049d8:	a8ad                	j	80004a52 <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    800049da:	6908                	ld	a0,16(a0)
    800049dc:	206000ef          	jal	80004be2 <pipewrite>
    800049e0:	a849                	j	80004a72 <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    800049e2:	02451783          	lh	a5,36(a0)
    800049e6:	03079693          	slli	a3,a5,0x30
    800049ea:	92c1                	srli	a3,a3,0x30
    800049ec:	4725                	li	a4,9
    800049ee:	0ad76763          	bltu	a4,a3,80004a9c <filewrite+0x11e>
    800049f2:	0792                	slli	a5,a5,0x4
    800049f4:	00020717          	auipc	a4,0x20
    800049f8:	59c70713          	addi	a4,a4,1436 # 80024f90 <devsw>
    800049fc:	97ba                	add	a5,a5,a4
    800049fe:	679c                	ld	a5,8(a5)
    80004a00:	c3c5                	beqz	a5,80004aa0 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004a02:	4505                	li	a0,1
    80004a04:	9782                	jalr	a5
    80004a06:	a0b5                	j	80004a72 <filewrite+0xf4>
      if (n1 > max)
    80004a08:	2981                	sext.w	s3,s3
      begin_op();
    80004a0a:	fc8ff0ef          	jal	800041d2 <begin_op>
      ilock(f->ip);
    80004a0e:	01893503          	ld	a0,24(s2)
    80004a12:	cd1fe0ef          	jal	800036e2 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004a16:	874e                	mv	a4,s3
    80004a18:	02092683          	lw	a3,32(s2)
    80004a1c:	016a0633          	add	a2,s4,s6
    80004a20:	85e2                	mv	a1,s8
    80004a22:	01893503          	ld	a0,24(s2)
    80004a26:	a00ff0ef          	jal	80003c26 <writei>
    80004a2a:	84aa                	mv	s1,a0
    80004a2c:	00a05763          	blez	a0,80004a3a <filewrite+0xbc>
        f->off += r;
    80004a30:	02092783          	lw	a5,32(s2)
    80004a34:	9fa9                	addw	a5,a5,a0
    80004a36:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004a3a:	01893503          	ld	a0,24(s2)
    80004a3e:	d63fe0ef          	jal	800037a0 <iunlock>
      end_op();
    80004a42:	81dff0ef          	jal	8000425e <end_op>

      if (r != n1) {
    80004a46:	00999d63          	bne	s3,s1,80004a60 <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    80004a4a:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    80004a4e:	015a5963          	bge	s4,s5,80004a60 <filewrite+0xe2>
      int n1 = n - i;
    80004a52:	414a87bb          	subw	a5,s5,s4
    80004a56:	89be                	mv	s3,a5
      if (n1 > max)
    80004a58:	fafbd8e3          	bge	s7,a5,80004a08 <filewrite+0x8a>
    80004a5c:	89e6                	mv	s3,s9
    80004a5e:	b76d                	j	80004a08 <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    80004a60:	054a9463          	bne	s5,s4,80004aa8 <filewrite+0x12a>
    80004a64:	8556                	mv	a0,s5
    80004a66:	64a6                	ld	s1,72(sp)
    80004a68:	79e2                	ld	s3,56(sp)
    80004a6a:	7a42                	ld	s4,48(sp)
    80004a6c:	6be2                	ld	s7,24(sp)
    80004a6e:	6c42                	ld	s8,16(sp)
    80004a70:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004a72:	60e6                	ld	ra,88(sp)
    80004a74:	6446                	ld	s0,80(sp)
    80004a76:	6906                	ld	s2,64(sp)
    80004a78:	7aa2                	ld	s5,40(sp)
    80004a7a:	7b02                	ld	s6,32(sp)
    80004a7c:	6125                	addi	sp,sp,96
    80004a7e:	8082                	ret
    80004a80:	e4a6                	sd	s1,72(sp)
    80004a82:	fc4e                	sd	s3,56(sp)
    80004a84:	f852                	sd	s4,48(sp)
    80004a86:	ec5e                	sd	s7,24(sp)
    80004a88:	e862                	sd	s8,16(sp)
    80004a8a:	e466                	sd	s9,8(sp)
    panic("filewrite");
    80004a8c:	00004517          	auipc	a0,0x4
    80004a90:	b2450513          	addi	a0,a0,-1244 # 800085b0 <etext+0x5b0>
    80004a94:	dc3fb0ef          	jal	80000856 <panic>
    return -1;
    80004a98:	557d                	li	a0,-1
    80004a9a:	bfe1                	j	80004a72 <filewrite+0xf4>
      return -1;
    80004a9c:	557d                	li	a0,-1
    80004a9e:	bfd1                	j	80004a72 <filewrite+0xf4>
    80004aa0:	557d                	li	a0,-1
    80004aa2:	bfc1                	j	80004a72 <filewrite+0xf4>
    ret = (i == n ? n : -1);
    80004aa4:	8532                	mv	a0,a2
    80004aa6:	b7f1                	j	80004a72 <filewrite+0xf4>
    80004aa8:	557d                	li	a0,-1
    80004aaa:	64a6                	ld	s1,72(sp)
    80004aac:	79e2                	ld	s3,56(sp)
    80004aae:	7a42                	ld	s4,48(sp)
    80004ab0:	6be2                	ld	s7,24(sp)
    80004ab2:	6c42                	ld	s8,16(sp)
    80004ab4:	6ca2                	ld	s9,8(sp)
    80004ab6:	bf75                	j	80004a72 <filewrite+0xf4>
    return -1;
    80004ab8:	557d                	li	a0,-1
}
    80004aba:	8082                	ret

0000000080004abc <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004abc:	7179                	addi	sp,sp,-48
    80004abe:	f406                	sd	ra,40(sp)
    80004ac0:	f022                	sd	s0,32(sp)
    80004ac2:	ec26                	sd	s1,24(sp)
    80004ac4:	e052                	sd	s4,0(sp)
    80004ac6:	1800                	addi	s0,sp,48
    80004ac8:	84aa                	mv	s1,a0
    80004aca:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004acc:	0005b023          	sd	zero,0(a1)
    80004ad0:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004ad4:	b15ff0ef          	jal	800045e8 <filealloc>
    80004ad8:	e088                	sd	a0,0(s1)
    80004ada:	c549                	beqz	a0,80004b64 <pipealloc+0xa8>
    80004adc:	b0dff0ef          	jal	800045e8 <filealloc>
    80004ae0:	00aa3023          	sd	a0,0(s4)
    80004ae4:	cd25                	beqz	a0,80004b5c <pipealloc+0xa0>
    80004ae6:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004ae8:	888fc0ef          	jal	80000b70 <kalloc>
    80004aec:	892a                	mv	s2,a0
    80004aee:	c12d                	beqz	a0,80004b50 <pipealloc+0x94>
    80004af0:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004af2:	4985                	li	s3,1
    80004af4:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004af8:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004afc:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004b00:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004b04:	00004597          	auipc	a1,0x4
    80004b08:	abc58593          	addi	a1,a1,-1348 # 800085c0 <etext+0x5c0>
    80004b0c:	8befc0ef          	jal	80000bca <initlock>
  (*f0)->type = FD_PIPE;
    80004b10:	609c                	ld	a5,0(s1)
    80004b12:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004b16:	609c                	ld	a5,0(s1)
    80004b18:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004b1c:	609c                	ld	a5,0(s1)
    80004b1e:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004b22:	609c                	ld	a5,0(s1)
    80004b24:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004b28:	000a3783          	ld	a5,0(s4)
    80004b2c:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004b30:	000a3783          	ld	a5,0(s4)
    80004b34:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004b38:	000a3783          	ld	a5,0(s4)
    80004b3c:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004b40:	000a3783          	ld	a5,0(s4)
    80004b44:	0127b823          	sd	s2,16(a5)
  return 0;
    80004b48:	4501                	li	a0,0
    80004b4a:	6942                	ld	s2,16(sp)
    80004b4c:	69a2                	ld	s3,8(sp)
    80004b4e:	a01d                	j	80004b74 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    80004b50:	6088                	ld	a0,0(s1)
    80004b52:	c119                	beqz	a0,80004b58 <pipealloc+0x9c>
    80004b54:	6942                	ld	s2,16(sp)
    80004b56:	a029                	j	80004b60 <pipealloc+0xa4>
    80004b58:	6942                	ld	s2,16(sp)
    80004b5a:	a029                	j	80004b64 <pipealloc+0xa8>
    80004b5c:	6088                	ld	a0,0(s1)
    80004b5e:	c10d                	beqz	a0,80004b80 <pipealloc+0xc4>
    fileclose(*f0);
    80004b60:	b2dff0ef          	jal	8000468c <fileclose>
  if (*f1)
    80004b64:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004b68:	557d                	li	a0,-1
  if (*f1)
    80004b6a:	c789                	beqz	a5,80004b74 <pipealloc+0xb8>
    fileclose(*f1);
    80004b6c:	853e                	mv	a0,a5
    80004b6e:	b1fff0ef          	jal	8000468c <fileclose>
  return -1;
    80004b72:	557d                	li	a0,-1
}
    80004b74:	70a2                	ld	ra,40(sp)
    80004b76:	7402                	ld	s0,32(sp)
    80004b78:	64e2                	ld	s1,24(sp)
    80004b7a:	6a02                	ld	s4,0(sp)
    80004b7c:	6145                	addi	sp,sp,48
    80004b7e:	8082                	ret
  return -1;
    80004b80:	557d                	li	a0,-1
    80004b82:	bfcd                	j	80004b74 <pipealloc+0xb8>

0000000080004b84 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004b84:	1101                	addi	sp,sp,-32
    80004b86:	ec06                	sd	ra,24(sp)
    80004b88:	e822                	sd	s0,16(sp)
    80004b8a:	e426                	sd	s1,8(sp)
    80004b8c:	e04a                	sd	s2,0(sp)
    80004b8e:	1000                	addi	s0,sp,32
    80004b90:	84aa                	mv	s1,a0
    80004b92:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004b94:	8b6fc0ef          	jal	80000c4a <acquire>
  if (writable) {
    80004b98:	02090763          	beqz	s2,80004bc6 <pipeclose+0x42>
    pi->writeopen = 0;
    80004b9c:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004ba0:	21848513          	addi	a0,s1,536
    80004ba4:	cbcfd0ef          	jal	80002060 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004ba8:	2204a783          	lw	a5,544(s1)
    80004bac:	e781                	bnez	a5,80004bb4 <pipeclose+0x30>
    80004bae:	2244a783          	lw	a5,548(s1)
    80004bb2:	c38d                	beqz	a5,80004bd4 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80004bb4:	8526                	mv	a0,s1
    80004bb6:	91cfc0ef          	jal	80000cd2 <release>
}
    80004bba:	60e2                	ld	ra,24(sp)
    80004bbc:	6442                	ld	s0,16(sp)
    80004bbe:	64a2                	ld	s1,8(sp)
    80004bc0:	6902                	ld	s2,0(sp)
    80004bc2:	6105                	addi	sp,sp,32
    80004bc4:	8082                	ret
    pi->readopen = 0;
    80004bc6:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004bca:	21c48513          	addi	a0,s1,540
    80004bce:	c92fd0ef          	jal	80002060 <wakeup>
    80004bd2:	bfd9                	j	80004ba8 <pipeclose+0x24>
    release(&pi->lock);
    80004bd4:	8526                	mv	a0,s1
    80004bd6:	8fcfc0ef          	jal	80000cd2 <release>
    kfree((char *)pi);
    80004bda:	8526                	mv	a0,s1
    80004bdc:	eadfb0ef          	jal	80000a88 <kfree>
    80004be0:	bfe9                	j	80004bba <pipeclose+0x36>

0000000080004be2 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004be2:	7159                	addi	sp,sp,-112
    80004be4:	f486                	sd	ra,104(sp)
    80004be6:	f0a2                	sd	s0,96(sp)
    80004be8:	eca6                	sd	s1,88(sp)
    80004bea:	e8ca                	sd	s2,80(sp)
    80004bec:	e4ce                	sd	s3,72(sp)
    80004bee:	e0d2                	sd	s4,64(sp)
    80004bf0:	fc56                	sd	s5,56(sp)
    80004bf2:	1880                	addi	s0,sp,112
    80004bf4:	84aa                	mv	s1,a0
    80004bf6:	8aae                	mv	s5,a1
    80004bf8:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004bfa:	d85fc0ef          	jal	8000197e <myproc>
    80004bfe:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004c00:	8526                	mv	a0,s1
    80004c02:	848fc0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004c06:	0f405a63          	blez	s4,80004cfa <pipewrite+0x118>
    80004c0a:	f85a                	sd	s6,48(sp)
    80004c0c:	f45e                	sd	s7,40(sp)
    80004c0e:	f062                	sd	s8,32(sp)
    80004c10:	ec66                	sd	s9,24(sp)
    80004c12:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004c14:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004c16:	f9f40c13          	addi	s8,s0,-97
    80004c1a:	4b85                	li	s7,1
    80004c1c:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004c1e:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80004c22:	21c48c93          	addi	s9,s1,540
    80004c26:	a0a1                	j	80004c6e <pipewrite+0x8c>
      release(&pi->lock);
    80004c28:	8526                	mv	a0,s1
    80004c2a:	8a8fc0ef          	jal	80000cd2 <release>
      return -1;
    80004c2e:	597d                	li	s2,-1
    80004c30:	7b42                	ld	s6,48(sp)
    80004c32:	7ba2                	ld	s7,40(sp)
    80004c34:	7c02                	ld	s8,32(sp)
    80004c36:	6ce2                	ld	s9,24(sp)
    80004c38:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004c3a:	854a                	mv	a0,s2
    80004c3c:	70a6                	ld	ra,104(sp)
    80004c3e:	7406                	ld	s0,96(sp)
    80004c40:	64e6                	ld	s1,88(sp)
    80004c42:	6946                	ld	s2,80(sp)
    80004c44:	69a6                	ld	s3,72(sp)
    80004c46:	6a06                	ld	s4,64(sp)
    80004c48:	7ae2                	ld	s5,56(sp)
    80004c4a:	6165                	addi	sp,sp,112
    80004c4c:	8082                	ret
      wakeup(&pi->nread);
    80004c4e:	856a                	mv	a0,s10
    80004c50:	c10fd0ef          	jal	80002060 <wakeup>
      sleep_prepare(&pi->nwrite);
    80004c54:	8566                	mv	a0,s9
    80004c56:	b9efd0ef          	jal	80001ff4 <sleep_prepare>
      release(&pi->lock);
    80004c5a:	8526                	mv	a0,s1
    80004c5c:	876fc0ef          	jal	80000cd2 <release>
      sleep();
    80004c60:	bd0fd0ef          	jal	80002030 <sleep>
      acquire(&pi->lock);
    80004c64:	8526                	mv	a0,s1
    80004c66:	fe5fb0ef          	jal	80000c4a <acquire>
  while (i < n) {
    80004c6a:	07495b63          	bge	s2,s4,80004ce0 <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004c6e:	2204a783          	lw	a5,544(s1)
    80004c72:	dbdd                	beqz	a5,80004c28 <pipewrite+0x46>
    80004c74:	854e                	mv	a0,s3
    80004c76:	df8fd0ef          	jal	8000226e <killed>
    80004c7a:	f55d                	bnez	a0,80004c28 <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004c7c:	2184a783          	lw	a5,536(s1)
    80004c80:	21c4a703          	lw	a4,540(s1)
    80004c84:	2007879b          	addiw	a5,a5,512
    80004c88:	fcf703e3          	beq	a4,a5,80004c4e <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004c8c:	875e                	mv	a4,s7
    80004c8e:	015906b3          	add	a3,s2,s5
    80004c92:	8662                	mv	a2,s8
    80004c94:	0489b583          	ld	a1,72(s3)
    80004c98:	0509b503          	ld	a0,80(s3)
    80004c9c:	9ebfc0ef          	jal	80001686 <copyin>
    80004ca0:	03650163          	beq	a0,s6,80004cc2 <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004ca4:	21c4a783          	lw	a5,540(s1)
    80004ca8:	0017871b          	addiw	a4,a5,1
    80004cac:	20e4ae23          	sw	a4,540(s1)
    80004cb0:	1ff7f793          	andi	a5,a5,511
    80004cb4:	97a6                	add	a5,a5,s1
    80004cb6:	f9f44703          	lbu	a4,-97(s0)
    80004cba:	00e78c23          	sb	a4,24(a5)
      i++;
    80004cbe:	2905                	addiw	s2,s2,1
    80004cc0:	b76d                	j	80004c6a <pipewrite+0x88>
        if (i == 0)
    80004cc2:	00090863          	beqz	s2,80004cd2 <pipewrite+0xf0>
    80004cc6:	7b42                	ld	s6,48(sp)
    80004cc8:	7ba2                	ld	s7,40(sp)
    80004cca:	7c02                	ld	s8,32(sp)
    80004ccc:	6ce2                	ld	s9,24(sp)
    80004cce:	6d42                	ld	s10,16(sp)
    80004cd0:	a829                	j	80004cea <pipewrite+0x108>
          i = -1;
    80004cd2:	892a                	mv	s2,a0
        break;
    80004cd4:	7b42                	ld	s6,48(sp)
    80004cd6:	7ba2                	ld	s7,40(sp)
    80004cd8:	7c02                	ld	s8,32(sp)
    80004cda:	6ce2                	ld	s9,24(sp)
    80004cdc:	6d42                	ld	s10,16(sp)
    80004cde:	a031                	j	80004cea <pipewrite+0x108>
    80004ce0:	7b42                	ld	s6,48(sp)
    80004ce2:	7ba2                	ld	s7,40(sp)
    80004ce4:	7c02                	ld	s8,32(sp)
    80004ce6:	6ce2                	ld	s9,24(sp)
    80004ce8:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004cea:	21848513          	addi	a0,s1,536
    80004cee:	b72fd0ef          	jal	80002060 <wakeup>
  release(&pi->lock);
    80004cf2:	8526                	mv	a0,s1
    80004cf4:	fdffb0ef          	jal	80000cd2 <release>
  return i;
    80004cf8:	b789                	j	80004c3a <pipewrite+0x58>
  int i = 0;
    80004cfa:	4901                	li	s2,0
    80004cfc:	b7fd                	j	80004cea <pipewrite+0x108>

0000000080004cfe <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004cfe:	711d                	addi	sp,sp,-96
    80004d00:	ec86                	sd	ra,88(sp)
    80004d02:	e8a2                	sd	s0,80(sp)
    80004d04:	e4a6                	sd	s1,72(sp)
    80004d06:	e0ca                	sd	s2,64(sp)
    80004d08:	fc4e                	sd	s3,56(sp)
    80004d0a:	f852                	sd	s4,48(sp)
    80004d0c:	f456                	sd	s5,40(sp)
    80004d0e:	1080                	addi	s0,sp,96
    80004d10:	84aa                	mv	s1,a0
    80004d12:	89ae                	mv	s3,a1
    80004d14:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004d16:	c69fc0ef          	jal	8000197e <myproc>
    80004d1a:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004d1c:	8526                	mv	a0,s1
    80004d1e:	f2dfb0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004d22:	0d505263          	blez	s5,80004de6 <piperead+0xe8>
    80004d26:	2184a703          	lw	a4,536(s1)
    80004d2a:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004d2e:	21848a13          	addi	s4,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004d32:	02f71e63          	bne	a4,a5,80004d6e <piperead+0x70>
    80004d36:	2244a783          	lw	a5,548(s1)
    80004d3a:	c3b9                	beqz	a5,80004d80 <piperead+0x82>
    if (killed(pr)) {
    80004d3c:	854a                	mv	a0,s2
    80004d3e:	d30fd0ef          	jal	8000226e <killed>
    80004d42:	e915                	bnez	a0,80004d76 <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004d44:	8552                	mv	a0,s4
    80004d46:	aaefd0ef          	jal	80001ff4 <sleep_prepare>
    release(&pi->lock);
    80004d4a:	8526                	mv	a0,s1
    80004d4c:	f87fb0ef          	jal	80000cd2 <release>
    sleep();
    80004d50:	ae0fd0ef          	jal	80002030 <sleep>
    acquire(&pi->lock);
    80004d54:	8526                	mv	a0,s1
    80004d56:	ef5fb0ef          	jal	80000c4a <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004d5a:	2184a703          	lw	a4,536(s1)
    80004d5e:	21c4a783          	lw	a5,540(s1)
    80004d62:	fcf70ae3          	beq	a4,a5,80004d36 <piperead+0x38>
    80004d66:	f05a                	sd	s6,32(sp)
    80004d68:	ec5e                	sd	s7,24(sp)
    80004d6a:	e862                	sd	s8,16(sp)
    80004d6c:	a829                	j	80004d86 <piperead+0x88>
    80004d6e:	f05a                	sd	s6,32(sp)
    80004d70:	ec5e                	sd	s7,24(sp)
    80004d72:	e862                	sd	s8,16(sp)
    80004d74:	a809                	j	80004d86 <piperead+0x88>
      release(&pi->lock);
    80004d76:	8526                	mv	a0,s1
    80004d78:	f5bfb0ef          	jal	80000cd2 <release>
      return -1;
    80004d7c:	5a7d                	li	s4,-1
    80004d7e:	a8a5                	j	80004df6 <piperead+0xf8>
    80004d80:	f05a                	sd	s6,32(sp)
    80004d82:	ec5e                	sd	s7,24(sp)
    80004d84:	e862                	sd	s8,16(sp)
{
    80004d86:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004d88:	faf40c13          	addi	s8,s0,-81
    80004d8c:	4b85                	li	s7,1
    80004d8e:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80004d90:	2184a783          	lw	a5,536(s1)
    80004d94:	21c4a703          	lw	a4,540(s1)
    80004d98:	06f70e63          	beq	a4,a5,80004e14 <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    80004d9c:	1ff7f793          	andi	a5,a5,511
    80004da0:	97a6                	add	a5,a5,s1
    80004da2:	0187c783          	lbu	a5,24(a5)
    80004da6:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004daa:	875e                	mv	a4,s7
    80004dac:	86e2                	mv	a3,s8
    80004dae:	864e                	mv	a2,s3
    80004db0:	04893583          	ld	a1,72(s2)
    80004db4:	05093503          	ld	a0,80(s2)
    80004db8:	809fc0ef          	jal	800015c0 <copyout>
    80004dbc:	01650f63          	beq	a0,s6,80004dda <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004dc0:	2184a783          	lw	a5,536(s1)
    80004dc4:	2785                	addiw	a5,a5,1
    80004dc6:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004dca:	2a05                	addiw	s4,s4,1
    80004dcc:	0985                	addi	s3,s3,1
    80004dce:	fd4a91e3          	bne	s5,s4,80004d90 <piperead+0x92>
    80004dd2:	7b02                	ld	s6,32(sp)
    80004dd4:	6be2                	ld	s7,24(sp)
    80004dd6:	6c42                	ld	s8,16(sp)
    80004dd8:	a801                	j	80004de8 <piperead+0xea>
      if (i == 0)
    80004dda:	020a0863          	beqz	s4,80004e0a <piperead+0x10c>
    80004dde:	7b02                	ld	s6,32(sp)
    80004de0:	6be2                	ld	s7,24(sp)
    80004de2:	6c42                	ld	s8,16(sp)
    80004de4:	a011                	j	80004de8 <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004de6:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004de8:	21c48513          	addi	a0,s1,540
    80004dec:	a74fd0ef          	jal	80002060 <wakeup>
  release(&pi->lock);
    80004df0:	8526                	mv	a0,s1
    80004df2:	ee1fb0ef          	jal	80000cd2 <release>
  return i;
}
    80004df6:	8552                	mv	a0,s4
    80004df8:	60e6                	ld	ra,88(sp)
    80004dfa:	6446                	ld	s0,80(sp)
    80004dfc:	64a6                	ld	s1,72(sp)
    80004dfe:	6906                	ld	s2,64(sp)
    80004e00:	79e2                	ld	s3,56(sp)
    80004e02:	7a42                	ld	s4,48(sp)
    80004e04:	7aa2                	ld	s5,40(sp)
    80004e06:	6125                	addi	sp,sp,96
    80004e08:	8082                	ret
        i = -1;
    80004e0a:	8a2a                	mv	s4,a0
    80004e0c:	7b02                	ld	s6,32(sp)
    80004e0e:	6be2                	ld	s7,24(sp)
    80004e10:	6c42                	ld	s8,16(sp)
    80004e12:	bfd9                	j	80004de8 <piperead+0xea>
    80004e14:	7b02                	ld	s6,32(sp)
    80004e16:	6be2                	ld	s7,24(sp)
    80004e18:	6c42                	ld	s8,16(sp)
    80004e1a:	b7f9                	j	80004de8 <piperead+0xea>

0000000080004e1c <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004e1c:	1141                	addi	sp,sp,-16
    80004e1e:	e406                	sd	ra,8(sp)
    80004e20:	e022                	sd	s0,0(sp)
    80004e22:	0800                	addi	s0,sp,16
    80004e24:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80004e26:	0035151b          	slliw	a0,a0,0x3
    80004e2a:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80004e2c:	8b89                	andi	a5,a5,2
    80004e2e:	c399                	beqz	a5,80004e34 <flags2perm+0x18>
    perm |= PTE_W;
    80004e30:	00456513          	ori	a0,a0,4
  return perm;
}
    80004e34:	60a2                	ld	ra,8(sp)
    80004e36:	6402                	ld	s0,0(sp)
    80004e38:	0141                	addi	sp,sp,16
    80004e3a:	8082                	ret

0000000080004e3c <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004e3c:	df010113          	addi	sp,sp,-528
    80004e40:	20113423          	sd	ra,520(sp)
    80004e44:	20813023          	sd	s0,512(sp)
    80004e48:	ffa6                	sd	s1,504(sp)
    80004e4a:	fbca                	sd	s2,496(sp)
    80004e4c:	0c00                	addi	s0,sp,528
    80004e4e:	892a                	mv	s2,a0
    80004e50:	e0a43023          	sd	a0,-512(s0)
    80004e54:	e0b43423          	sd	a1,-504(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004e58:	b27fc0ef          	jal	8000197e <myproc>
    80004e5c:	84aa                	mv	s1,a0

  begin_op();
    80004e5e:	b74ff0ef          	jal	800041d2 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80004e62:	854a                	mv	a0,s2
    80004e64:	990ff0ef          	jal	80003ff4 <namei>
    80004e68:	c125                	beqz	a0,80004ec8 <kexec+0x8c>
    80004e6a:	f7ce                	sd	s3,488(sp)
    80004e6c:	89aa                	mv	s3,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004e6e:	875fe0ef          	jal	800036e2 <ilock>

  // MODULE 5: Enforce execute permission
  if (check_perm(ip, PERM_EXEC) < 0)
    80004e72:	4585                	li	a1,1
    80004e74:	854e                	mv	a0,s3
    80004e76:	96bfe0ef          	jal	800037e0 <check_perm>
    80004e7a:	02054763          	bltz	a0,80004ea8 <kexec+0x6c>
    goto bad;

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004e7e:	04000713          	li	a4,64
    80004e82:	4681                	li	a3,0
    80004e84:	e5040613          	addi	a2,s0,-432
    80004e88:	4581                	li	a1,0
    80004e8a:	854e                	mv	a0,s3
    80004e8c:	ca9fe0ef          	jal	80003b34 <readi>
    80004e90:	04000793          	li	a5,64
    80004e94:	00f51a63          	bne	a0,a5,80004ea8 <kexec+0x6c>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004e98:	e5042703          	lw	a4,-432(s0)
    80004e9c:	464c47b7          	lui	a5,0x464c4
    80004ea0:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004ea4:	02f70663          	beq	a4,a5,80004ed0 <kexec+0x94>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80004ea8:	854e                	mv	a0,s3
    80004eaa:	b05fe0ef          	jal	800039ae <iunlockput>
    end_op();
    80004eae:	bb0ff0ef          	jal	8000425e <end_op>
  }
  return -1;
    80004eb2:	557d                	li	a0,-1
    80004eb4:	79be                	ld	s3,488(sp)
}
    80004eb6:	20813083          	ld	ra,520(sp)
    80004eba:	20013403          	ld	s0,512(sp)
    80004ebe:	74fe                	ld	s1,504(sp)
    80004ec0:	795e                	ld	s2,496(sp)
    80004ec2:	21010113          	addi	sp,sp,528
    80004ec6:	8082                	ret
    end_op();
    80004ec8:	b96ff0ef          	jal	8000425e <end_op>
    return -1;
    80004ecc:	557d                	li	a0,-1
    80004ece:	b7e5                	j	80004eb6 <kexec+0x7a>
    80004ed0:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004ed2:	8526                	mv	a0,s1
    80004ed4:	bb1fc0ef          	jal	80001a84 <proc_pagetable>
    80004ed8:	8b2a                	mv	s6,a0
    80004eda:	26050e63          	beqz	a0,80005156 <kexec+0x31a>
    80004ede:	f3d2                	sd	s4,480(sp)
    80004ee0:	efd6                	sd	s5,472(sp)
    80004ee2:	e7de                	sd	s7,456(sp)
    80004ee4:	e3e2                	sd	s8,448(sp)
    80004ee6:	ff66                	sd	s9,440(sp)
    80004ee8:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004eea:	e8845783          	lhu	a5,-376(s0)
    80004eee:	14078063          	beqz	a5,8000502e <kexec+0x1f2>
    80004ef2:	f76e                	sd	s11,424(sp)
    80004ef4:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004ef8:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004efa:	4d01                	li	s10,0
    if (ph.vaddr % PGSIZE != 0)
    80004efc:	6c85                	lui	s9,0x1
    80004efe:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004f02:	def43823          	sd	a5,-528(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80004f06:	6a85                	lui	s5,0x1
    80004f08:	a8b1                	j	80004f64 <kexec+0x128>
      panic("loadseg: address should exist");
    80004f0a:	00003517          	auipc	a0,0x3
    80004f0e:	6be50513          	addi	a0,a0,1726 # 800085c8 <etext+0x5c8>
    80004f12:	945fb0ef          	jal	80000856 <panic>
    if (sz - i < PGSIZE)
    80004f16:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80004f18:	874a                	mv	a4,s2
    80004f1a:	009b86bb          	addw	a3,s7,s1
    80004f1e:	4581                	li	a1,0
    80004f20:	854e                	mv	a0,s3
    80004f22:	c13fe0ef          	jal	80003b34 <readi>
    80004f26:	22a91c63          	bne	s2,a0,8000515e <kexec+0x322>
  for (i = 0; i < sz; i += PGSIZE) {
    80004f2a:	009a84bb          	addw	s1,s5,s1
    80004f2e:	0344f263          	bgeu	s1,s4,80004f52 <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80004f32:	02049593          	slli	a1,s1,0x20
    80004f36:	9181                	srli	a1,a1,0x20
    80004f38:	95e2                	add	a1,a1,s8
    80004f3a:	855a                	mv	a0,s6
    80004f3c:	90afc0ef          	jal	80001046 <walkaddr>
    80004f40:	862a                	mv	a2,a0
    if (pa == 0)
    80004f42:	d561                	beqz	a0,80004f0a <kexec+0xce>
    if (sz - i < PGSIZE)
    80004f44:	409a07bb          	subw	a5,s4,s1
    80004f48:	893e                	mv	s2,a5
    80004f4a:	fcfcf6e3          	bgeu	s9,a5,80004f16 <kexec+0xda>
    80004f4e:	8956                	mv	s2,s5
    80004f50:	b7d9                	j	80004f16 <kexec+0xda>
    sz = sz1;
    80004f52:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80004f56:	2d05                	addiw	s10,s10,1
    80004f58:	038d869b          	addiw	a3,s11,56
    80004f5c:	e8845783          	lhu	a5,-376(s0)
    80004f60:	06fd5f63          	bge	s10,a5,80004fde <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004f64:	8db6                	mv	s11,a3
    80004f66:	03800713          	li	a4,56
    80004f6a:	e1840613          	addi	a2,s0,-488
    80004f6e:	4581                	li	a1,0
    80004f70:	854e                	mv	a0,s3
    80004f72:	bc3fe0ef          	jal	80003b34 <readi>
    80004f76:	03800793          	li	a5,56
    80004f7a:	1ef51063          	bne	a0,a5,8000515a <kexec+0x31e>
    if (ph.type != ELF_PROG_LOAD)
    80004f7e:	e1842783          	lw	a5,-488(s0)
    80004f82:	4705                	li	a4,1
    80004f84:	fce799e3          	bne	a5,a4,80004f56 <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    80004f88:	e4043483          	ld	s1,-448(s0)
    80004f8c:	e3843783          	ld	a5,-456(s0)
    80004f90:	1ef4e563          	bltu	s1,a5,8000517a <kexec+0x33e>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80004f94:	e2843783          	ld	a5,-472(s0)
    80004f98:	94be                	add	s1,s1,a5
    80004f9a:	1ef4e363          	bltu	s1,a5,80005180 <kexec+0x344>
    if (ph.vaddr % PGSIZE != 0)
    80004f9e:	df043703          	ld	a4,-528(s0)
    80004fa2:	8ff9                	and	a5,a5,a4
    80004fa4:	1e079163          	bnez	a5,80005186 <kexec+0x34a>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80004fa8:	e1c42503          	lw	a0,-484(s0)
    80004fac:	e71ff0ef          	jal	80004e1c <flags2perm>
    80004fb0:	86aa                	mv	a3,a0
    80004fb2:	8626                	mv	a2,s1
    80004fb4:	85ca                	mv	a1,s2
    80004fb6:	855a                	mv	a0,s6
    80004fb8:	b74fc0ef          	jal	8000132c <uvmalloc>
    80004fbc:	dea43c23          	sd	a0,-520(s0)
    80004fc0:	1c050663          	beqz	a0,8000518c <kexec+0x350>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004fc4:	e3842a03          	lw	s4,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004fc8:	000a0863          	beqz	s4,80004fd8 <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004fcc:	e2843c03          	ld	s8,-472(s0)
    80004fd0:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004fd4:	4481                	li	s1,0
    80004fd6:	bfb1                	j	80004f32 <kexec+0xf6>
    sz = sz1;
    80004fd8:	df843903          	ld	s2,-520(s0)
    80004fdc:	bfad                	j	80004f56 <kexec+0x11a>
    80004fde:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004fe0:	854e                	mv	a0,s3
    80004fe2:	9cdfe0ef          	jal	800039ae <iunlockput>
  end_op();
    80004fe6:	a78ff0ef          	jal	8000425e <end_op>
  p = myproc();
    80004fea:	995fc0ef          	jal	8000197e <myproc>
    80004fee:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004ff0:	04853a83          	ld	s5,72(a0)
  sz = PGROUNDUP(sz);
    80004ff4:	6c05                	lui	s8,0x1
    80004ff6:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    80004ff8:	9c4a                	add	s8,s8,s2
    80004ffa:	77fd                	lui	a5,0xfffff
    80004ffc:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80005000:	4691                	li	a3,4
    80005002:	6609                	lui	a2,0x2
    80005004:	9662                	add	a2,a2,s8
    80005006:	85e2                	mv	a1,s8
    80005008:	855a                	mv	a0,s6
    8000500a:	b22fc0ef          	jal	8000132c <uvmalloc>
    8000500e:	892a                	mv	s2,a0
    80005010:	e10d                	bnez	a0,80005032 <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    80005012:	85e2                	mv	a1,s8
    80005014:	855a                	mv	a0,s6
    80005016:	af3fc0ef          	jal	80001b08 <proc_freepagetable>
  return -1;
    8000501a:	557d                	li	a0,-1
    8000501c:	79be                	ld	s3,488(sp)
    8000501e:	7a1e                	ld	s4,480(sp)
    80005020:	6afe                	ld	s5,472(sp)
    80005022:	6b5e                	ld	s6,464(sp)
    80005024:	6bbe                	ld	s7,456(sp)
    80005026:	6c1e                	ld	s8,448(sp)
    80005028:	7cfa                	ld	s9,440(sp)
    8000502a:	7d5a                	ld	s10,432(sp)
    8000502c:	b569                	j	80004eb6 <kexec+0x7a>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    8000502e:	4901                	li	s2,0
    80005030:	bf45                	j	80004fe0 <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80005032:	75f9                	lui	a1,0xffffe
    80005034:	95aa                	add	a1,a1,a0
    80005036:	855a                	mv	a0,s6
    80005038:	cc6fc0ef          	jal	800014fe <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    8000503c:	80090a13          	addi	s4,s2,-2048
    80005040:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    80005044:	e0843783          	ld	a5,-504(s0)
    80005048:	6388                	ld	a0,0(a5)
    8000504a:	c555                	beqz	a0,800050f6 <kexec+0x2ba>
  sp = sz;
    8000504c:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    8000504e:	4481                	li	s1,0
    ustack[argc] = sp;
    80005050:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80005054:	e41fb0ef          	jal	80000e94 <strlen>
    80005058:	0015079b          	addiw	a5,a0,1
    8000505c:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80005060:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80005064:	134c6763          	bltu	s8,s4,80005192 <kexec+0x356>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80005068:	e0843d03          	ld	s10,-504(s0)
    8000506c:	000d3c83          	ld	s9,0(s10)
    80005070:	8566                	mv	a0,s9
    80005072:	e23fb0ef          	jal	80000e94 <strlen>
    80005076:	0015071b          	addiw	a4,a0,1
    8000507a:	86e6                	mv	a3,s9
    8000507c:	8662                	mv	a2,s8
    8000507e:	85ca                	mv	a1,s2
    80005080:	855a                	mv	a0,s6
    80005082:	d3efc0ef          	jal	800015c0 <copyout>
    80005086:	10054863          	bltz	a0,80005196 <kexec+0x35a>
    ustack[argc] = sp;
    8000508a:	00349793          	slli	a5,s1,0x3
    8000508e:	97de                	add	a5,a5,s7
    80005090:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffd7bb8>
  for (argc = 0; argv[argc]; argc++) {
    80005094:	0485                	addi	s1,s1,1
    80005096:	008d0793          	addi	a5,s10,8
    8000509a:	e0f43423          	sd	a5,-504(s0)
    8000509e:	008d3503          	ld	a0,8(s10)
    800050a2:	f94d                	bnez	a0,80005054 <kexec+0x218>
  ustack[argc] = 0;
    800050a4:	00349793          	slli	a5,s1,0x3
    800050a8:	fa078793          	addi	a5,a5,-96
    800050ac:	ff040713          	addi	a4,s0,-16
    800050b0:	97ba                	add	a5,a5,a4
    800050b2:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    800050b6:	00349713          	slli	a4,s1,0x3
    800050ba:	0721                	addi	a4,a4,8
    800050bc:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    800050c0:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    800050c4:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    800050c6:	f54be6e3          	bltu	s7,s4,80005012 <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    800050ca:	e9040693          	addi	a3,s0,-368
    800050ce:	865e                	mv	a2,s7
    800050d0:	85ca                	mv	a1,s2
    800050d2:	855a                	mv	a0,s6
    800050d4:	cecfc0ef          	jal	800015c0 <copyout>
    800050d8:	f2054de3          	bltz	a0,80005012 <kexec+0x1d6>
  p->trapframe->a1 = sp;
    800050dc:	0589b783          	ld	a5,88(s3)
    800050e0:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    800050e4:	e0043783          	ld	a5,-512(s0)
    800050e8:	0007c703          	lbu	a4,0(a5)
    800050ec:	c30d                	beqz	a4,8000510e <kexec+0x2d2>
    800050ee:	0785                	addi	a5,a5,1
    if (*s == '/')
    800050f0:	02f00693          	li	a3,47
    800050f4:	a801                	j	80005104 <kexec+0x2c8>
  sp = sz;
    800050f6:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    800050f8:	4481                	li	s1,0
    800050fa:	b76d                	j	800050a4 <kexec+0x268>
  for (last = s = path; *s; s++)
    800050fc:	0785                	addi	a5,a5,1
    800050fe:	fff7c703          	lbu	a4,-1(a5)
    80005102:	c711                	beqz	a4,8000510e <kexec+0x2d2>
    if (*s == '/')
    80005104:	fed71ce3          	bne	a4,a3,800050fc <kexec+0x2c0>
      last = s + 1;
    80005108:	e0f43023          	sd	a5,-512(s0)
    8000510c:	bfc5                	j	800050fc <kexec+0x2c0>
  safestrcpy(p->name, last, sizeof(p->name));
    8000510e:	4641                	li	a2,16
    80005110:	e0043583          	ld	a1,-512(s0)
    80005114:	15898513          	addi	a0,s3,344
    80005118:	d47fb0ef          	jal	80000e5e <safestrcpy>
  oldpagetable = p->pagetable;
    8000511c:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80005120:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80005124:	0529b423          	sd	s2,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80005128:	0589b783          	ld	a5,88(s3)
    8000512c:	e6843703          	ld	a4,-408(s0)
    80005130:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80005132:	0589b783          	ld	a5,88(s3)
    80005136:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    8000513a:	85d6                	mv	a1,s5
    8000513c:	9cdfc0ef          	jal	80001b08 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80005140:	0004851b          	sext.w	a0,s1
    80005144:	79be                	ld	s3,488(sp)
    80005146:	7a1e                	ld	s4,480(sp)
    80005148:	6afe                	ld	s5,472(sp)
    8000514a:	6b5e                	ld	s6,464(sp)
    8000514c:	6bbe                	ld	s7,456(sp)
    8000514e:	6c1e                	ld	s8,448(sp)
    80005150:	7cfa                	ld	s9,440(sp)
    80005152:	7d5a                	ld	s10,432(sp)
    80005154:	b38d                	j	80004eb6 <kexec+0x7a>
    80005156:	6b5e                	ld	s6,464(sp)
    80005158:	bb81                	j	80004ea8 <kexec+0x6c>
    8000515a:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    8000515e:	df843583          	ld	a1,-520(s0)
    80005162:	855a                	mv	a0,s6
    80005164:	9a5fc0ef          	jal	80001b08 <proc_freepagetable>
  if (ip) {
    80005168:	7a1e                	ld	s4,480(sp)
    8000516a:	6afe                	ld	s5,472(sp)
    8000516c:	6b5e                	ld	s6,464(sp)
    8000516e:	6bbe                	ld	s7,456(sp)
    80005170:	6c1e                	ld	s8,448(sp)
    80005172:	7cfa                	ld	s9,440(sp)
    80005174:	7d5a                	ld	s10,432(sp)
    80005176:	7dba                	ld	s11,424(sp)
    80005178:	bb05                	j	80004ea8 <kexec+0x6c>
    8000517a:	df243c23          	sd	s2,-520(s0)
    8000517e:	b7c5                	j	8000515e <kexec+0x322>
    80005180:	df243c23          	sd	s2,-520(s0)
    80005184:	bfe9                	j	8000515e <kexec+0x322>
    80005186:	df243c23          	sd	s2,-520(s0)
    8000518a:	bfd1                	j	8000515e <kexec+0x322>
    8000518c:	df243c23          	sd	s2,-520(s0)
    80005190:	b7f9                	j	8000515e <kexec+0x322>
  sz = sz1;
    80005192:	8c4a                	mv	s8,s2
    80005194:	bdbd                	j	80005012 <kexec+0x1d6>
    80005196:	8c4a                	mv	s8,s2
    80005198:	bdad                	j	80005012 <kexec+0x1d6>

000000008000519a <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    8000519a:	7179                	addi	sp,sp,-48
    8000519c:	f406                	sd	ra,40(sp)
    8000519e:	f022                	sd	s0,32(sp)
    800051a0:	ec26                	sd	s1,24(sp)
    800051a2:	e84a                	sd	s2,16(sp)
    800051a4:	1800                	addi	s0,sp,48
    800051a6:	892e                	mv	s2,a1
    800051a8:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    800051aa:	fdc40593          	addi	a1,s0,-36
    800051ae:	961fd0ef          	jal	80002b0e <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    800051b2:	fdc42703          	lw	a4,-36(s0)
    800051b6:	47bd                	li	a5,15
    800051b8:	02e7ea63          	bltu	a5,a4,800051ec <argfd+0x52>
    800051bc:	fc2fc0ef          	jal	8000197e <myproc>
    800051c0:	fdc42703          	lw	a4,-36(s0)
    800051c4:	00371793          	slli	a5,a4,0x3
    800051c8:	0d078793          	addi	a5,a5,208
    800051cc:	953e                	add	a0,a0,a5
    800051ce:	611c                	ld	a5,0(a0)
    800051d0:	c385                	beqz	a5,800051f0 <argfd+0x56>
    return -1;
  if (pfd)
    800051d2:	00090463          	beqz	s2,800051da <argfd+0x40>
    *pfd = fd;
    800051d6:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    800051da:	4501                	li	a0,0
  if (pf)
    800051dc:	c091                	beqz	s1,800051e0 <argfd+0x46>
    *pf = f;
    800051de:	e09c                	sd	a5,0(s1)
}
    800051e0:	70a2                	ld	ra,40(sp)
    800051e2:	7402                	ld	s0,32(sp)
    800051e4:	64e2                	ld	s1,24(sp)
    800051e6:	6942                	ld	s2,16(sp)
    800051e8:	6145                	addi	sp,sp,48
    800051ea:	8082                	ret
    return -1;
    800051ec:	557d                	li	a0,-1
    800051ee:	bfcd                	j	800051e0 <argfd+0x46>
    800051f0:	557d                	li	a0,-1
    800051f2:	b7fd                	j	800051e0 <argfd+0x46>

00000000800051f4 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800051f4:	1101                	addi	sp,sp,-32
    800051f6:	ec06                	sd	ra,24(sp)
    800051f8:	e822                	sd	s0,16(sp)
    800051fa:	e426                	sd	s1,8(sp)
    800051fc:	1000                	addi	s0,sp,32
    800051fe:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80005200:	f7efc0ef          	jal	8000197e <myproc>
    80005204:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80005206:	0d050793          	addi	a5,a0,208
    8000520a:	4501                	li	a0,0
    8000520c:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    8000520e:	6398                	ld	a4,0(a5)
    80005210:	cb19                	beqz	a4,80005226 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    80005212:	2505                	addiw	a0,a0,1
    80005214:	07a1                	addi	a5,a5,8
    80005216:	fed51ce3          	bne	a0,a3,8000520e <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    8000521a:	557d                	li	a0,-1
}
    8000521c:	60e2                	ld	ra,24(sp)
    8000521e:	6442                	ld	s0,16(sp)
    80005220:	64a2                	ld	s1,8(sp)
    80005222:	6105                	addi	sp,sp,32
    80005224:	8082                	ret
      p->ofile[fd] = f;
    80005226:	00351793          	slli	a5,a0,0x3
    8000522a:	0d078793          	addi	a5,a5,208
    8000522e:	963e                	add	a2,a2,a5
    80005230:	e204                	sd	s1,0(a2)
      return fd;
    80005232:	b7ed                	j	8000521c <fdalloc+0x28>

0000000080005234 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    80005234:	715d                	addi	sp,sp,-80
    80005236:	e486                	sd	ra,72(sp)
    80005238:	e0a2                	sd	s0,64(sp)
    8000523a:	fc26                	sd	s1,56(sp)
    8000523c:	f84a                	sd	s2,48(sp)
    8000523e:	f44e                	sd	s3,40(sp)
    80005240:	f052                	sd	s4,32(sp)
    80005242:	ec56                	sd	s5,24(sp)
    80005244:	0880                	addi	s0,sp,80
    80005246:	89ae                	mv	s3,a1
    80005248:	8a32                	mv	s4,a2
    8000524a:	8ab6                	mv	s5,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    8000524c:	fb040593          	addi	a1,s0,-80
    80005250:	dbffe0ef          	jal	8000400e <nameiparent>
    80005254:	84aa                	mv	s1,a0
    80005256:	12050163          	beqz	a0,80005378 <create+0x144>
    return 0;

  ilock(dp);
    8000525a:	c88fe0ef          	jal	800036e2 <ilock>

  if (dp->nlink == 0) {
    8000525e:	04a49783          	lh	a5,74(s1)
    80005262:	c7d9                	beqz	a5,800052f0 <create+0xbc>
    iunlockput(dp);
    return 0;
  }

  // MODULE 5: Check write permission on parent directory dp
  if (check_perm(dp, PERM_WRITE) < 0) {
    80005264:	4589                	li	a1,2
    80005266:	8526                	mv	a0,s1
    80005268:	d78fe0ef          	jal	800037e0 <check_perm>
    8000526c:	08054763          	bltz	a0,800052fa <create+0xc6>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    80005270:	4785                	li	a5,1
    80005272:	08f99e63          	bne	s3,a5,8000530e <create+0xda>
    80005276:	04a49703          	lh	a4,74(s1)
    8000527a:	67a1                	lui	a5,0x8
    8000527c:	17fd                	addi	a5,a5,-1 # 7fff <_entry-0x7fff8001>
    8000527e:	08f70363          	beq	a4,a5,80005304 <create+0xd0>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80005282:	4601                	li	a2,0
    80005284:	fb040593          	addi	a1,s0,-80
    80005288:	8526                	mv	a0,s1
    8000528a:	ab9fe0ef          	jal	80003d42 <dirlookup>
    8000528e:	892a                	mv	s2,a0
    80005290:	14051463          	bnez	a0,800053d8 <create+0x1a4>
    }
    iunlockput(ip);
    return 0;
  }

  if ((ip = ialloc(dp->dev, type)) == 0) {
    80005294:	85ce                	mv	a1,s3
    80005296:	4088                	lw	a0,0(s1)
    80005298:	acafe0ef          	jal	80003562 <ialloc>
    8000529c:	892a                	mv	s2,a0
    8000529e:	cd45                	beqz	a0,80005356 <create+0x122>
    iunlockput(dp);
    return 0;
  }

  ilock(ip);
    800052a0:	c42fe0ef          	jal	800036e2 <ilock>
  ip->major = major;
    800052a4:	05491323          	sh	s4,70(s2)
  ip->minor = minor;
    800052a8:	05591423          	sh	s5,72(s2)
  ip->nlink = 1;
    800052ac:	4785                	li	a5,1
    800052ae:	04f91523          	sh	a5,74(s2)

  // MODULE 5: Initialize ownership and permissions
  struct proc *p = myproc();
    800052b2:	eccfc0ef          	jal	8000197e <myproc>
  ip->uid = p ? p->uid : 0;
    800052b6:	4781                	li	a5,0
    800052b8:	c119                	beqz	a0,800052be <create+0x8a>
    800052ba:	1a851783          	lh	a5,424(a0)
    800052be:	04f91823          	sh	a5,80(s2)
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    800052c2:	4785                	li	a5,1
    800052c4:	0af98c63          	beq	s3,a5,8000537c <create+0x148>
    800052c8:	1a400793          	li	a5,420
    800052cc:	04f91923          	sh	a5,82(s2)

  iupdate(ip);
    800052d0:	854a                	mv	a0,s2
    800052d2:	b4cfe0ef          	jal	8000361e <iupdate>
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
      goto fail;
  }

  if (dirlink(dp, name, ip->inum) < 0)
    800052d6:	00492603          	lw	a2,4(s2)
    800052da:	fb040593          	addi	a1,s0,-80
    800052de:	8526                	mv	a0,s1
    800052e0:	c6bfe0ef          	jal	80003f4a <dirlink>
    800052e4:	06054d63          	bltz	a0,8000535e <create+0x12a>
    // now that success is guaranteed:
    dp->nlink++; // for ".."
    iupdate(dp);
  }

  iunlockput(dp);
    800052e8:	8526                	mv	a0,s1
    800052ea:	ec4fe0ef          	jal	800039ae <iunlockput>

  return ip;
    800052ee:	a8fd                	j	800053ec <create+0x1b8>
    iunlockput(dp);
    800052f0:	8526                	mv	a0,s1
    800052f2:	ebcfe0ef          	jal	800039ae <iunlockput>
    return 0;
    800052f6:	4901                	li	s2,0
    800052f8:	a8d5                	j	800053ec <create+0x1b8>
    iunlockput(dp);
    800052fa:	8526                	mv	a0,s1
    800052fc:	eb2fe0ef          	jal	800039ae <iunlockput>
    return 0;
    80005300:	4901                	li	s2,0
    80005302:	a0ed                	j	800053ec <create+0x1b8>
    iunlockput(dp);
    80005304:	8526                	mv	a0,s1
    80005306:	ea8fe0ef          	jal	800039ae <iunlockput>
    return 0;
    8000530a:	4901                	li	s2,0
    8000530c:	a0c5                	j	800053ec <create+0x1b8>
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    8000530e:	4601                	li	a2,0
    80005310:	fb040593          	addi	a1,s0,-80
    80005314:	8526                	mv	a0,s1
    80005316:	a2dfe0ef          	jal	80003d42 <dirlookup>
    8000531a:	892a                	mv	s2,a0
    8000531c:	dd25                	beqz	a0,80005294 <create+0x60>
    iunlockput(dp);
    8000531e:	8526                	mv	a0,s1
    80005320:	e8efe0ef          	jal	800039ae <iunlockput>
    ilock(ip);
    80005324:	854a                	mv	a0,s2
    80005326:	bbcfe0ef          	jal	800036e2 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE)) {
    8000532a:	4789                	li	a5,2
    8000532c:	0af99c63          	bne	s3,a5,800053e4 <create+0x1b0>
    80005330:	04495783          	lhu	a5,68(s2)
    80005334:	37f9                	addiw	a5,a5,-2
    80005336:	17c2                	slli	a5,a5,0x30
    80005338:	93c1                	srli	a5,a5,0x30
    8000533a:	4705                	li	a4,1
    8000533c:	0af76463          	bltu	a4,a5,800053e4 <create+0x1b0>
      if (check_perm(ip, PERM_WRITE) < 0) {
    80005340:	4589                	li	a1,2
    80005342:	854a                	mv	a0,s2
    80005344:	c9cfe0ef          	jal	800037e0 <check_perm>
    80005348:	0a055263          	bgez	a0,800053ec <create+0x1b8>
        iunlockput(ip);
    8000534c:	854a                	mv	a0,s2
    8000534e:	e60fe0ef          	jal	800039ae <iunlockput>
        return 0;
    80005352:	4901                	li	s2,0
    80005354:	a861                	j	800053ec <create+0x1b8>
    iunlockput(dp);
    80005356:	8526                	mv	a0,s1
    80005358:	e56fe0ef          	jal	800039ae <iunlockput>
    return 0;
    8000535c:	a841                	j	800053ec <create+0x1b8>

fail:
  // something went wrong. de-allocate ip.
  ip->nlink = 0;
    8000535e:	04091523          	sh	zero,74(s2)
  iupdate(ip);
    80005362:	854a                	mv	a0,s2
    80005364:	abafe0ef          	jal	8000361e <iupdate>
  iunlockput(ip);
    80005368:	854a                	mv	a0,s2
    8000536a:	e44fe0ef          	jal	800039ae <iunlockput>
  iunlockput(dp);
    8000536e:	8526                	mv	a0,s1
    80005370:	e3efe0ef          	jal	800039ae <iunlockput>
  return 0;
    80005374:	4901                	li	s2,0
    80005376:	a89d                	j	800053ec <create+0x1b8>
    return 0;
    80005378:	892a                	mv	s2,a0
    8000537a:	a88d                	j	800053ec <create+0x1b8>
  ip->mode = (type == T_DIR) ? 0755 : 0644;
    8000537c:	1ed00793          	li	a5,493
    80005380:	04f91923          	sh	a5,82(s2)
  iupdate(ip);
    80005384:	854a                	mv	a0,s2
    80005386:	a98fe0ef          	jal	8000361e <iupdate>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    8000538a:	00492603          	lw	a2,4(s2)
    8000538e:	00003597          	auipc	a1,0x3
    80005392:	26258593          	addi	a1,a1,610 # 800085f0 <etext+0x5f0>
    80005396:	854a                	mv	a0,s2
    80005398:	bb3fe0ef          	jal	80003f4a <dirlink>
    8000539c:	fc0541e3          	bltz	a0,8000535e <create+0x12a>
    800053a0:	40d0                	lw	a2,4(s1)
    800053a2:	00003597          	auipc	a1,0x3
    800053a6:	24658593          	addi	a1,a1,582 # 800085e8 <etext+0x5e8>
    800053aa:	854a                	mv	a0,s2
    800053ac:	b9ffe0ef          	jal	80003f4a <dirlink>
    800053b0:	fa0547e3          	bltz	a0,8000535e <create+0x12a>
  if (dirlink(dp, name, ip->inum) < 0)
    800053b4:	00492603          	lw	a2,4(s2)
    800053b8:	fb040593          	addi	a1,s0,-80
    800053bc:	8526                	mv	a0,s1
    800053be:	b8dfe0ef          	jal	80003f4a <dirlink>
    800053c2:	f8054ee3          	bltz	a0,8000535e <create+0x12a>
    dp->nlink++; // for ".."
    800053c6:	04a4d783          	lhu	a5,74(s1)
    800053ca:	2785                	addiw	a5,a5,1
    800053cc:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800053d0:	8526                	mv	a0,s1
    800053d2:	a4cfe0ef          	jal	8000361e <iupdate>
    800053d6:	bf09                	j	800052e8 <create+0xb4>
    iunlockput(dp);
    800053d8:	8526                	mv	a0,s1
    800053da:	dd4fe0ef          	jal	800039ae <iunlockput>
    ilock(ip);
    800053de:	854a                	mv	a0,s2
    800053e0:	b02fe0ef          	jal	800036e2 <ilock>
    iunlockput(ip);
    800053e4:	854a                	mv	a0,s2
    800053e6:	dc8fe0ef          	jal	800039ae <iunlockput>
    return 0;
    800053ea:	4901                	li	s2,0
}
    800053ec:	854a                	mv	a0,s2
    800053ee:	60a6                	ld	ra,72(sp)
    800053f0:	6406                	ld	s0,64(sp)
    800053f2:	74e2                	ld	s1,56(sp)
    800053f4:	7942                	ld	s2,48(sp)
    800053f6:	79a2                	ld	s3,40(sp)
    800053f8:	7a02                	ld	s4,32(sp)
    800053fa:	6ae2                	ld	s5,24(sp)
    800053fc:	6161                	addi	sp,sp,80
    800053fe:	8082                	ret

0000000080005400 <sys_dup>:
{
    80005400:	7179                	addi	sp,sp,-48
    80005402:	f406                	sd	ra,40(sp)
    80005404:	f022                	sd	s0,32(sp)
    80005406:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80005408:	fd840613          	addi	a2,s0,-40
    8000540c:	4581                	li	a1,0
    8000540e:	4501                	li	a0,0
    80005410:	d8bff0ef          	jal	8000519a <argfd>
    return -1;
    80005414:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    80005416:	02054363          	bltz	a0,8000543c <sys_dup+0x3c>
    8000541a:	ec26                	sd	s1,24(sp)
    8000541c:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    8000541e:	fd843483          	ld	s1,-40(s0)
    80005422:	8526                	mv	a0,s1
    80005424:	dd1ff0ef          	jal	800051f4 <fdalloc>
    80005428:	892a                	mv	s2,a0
    return -1;
    8000542a:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    8000542c:	00054d63          	bltz	a0,80005446 <sys_dup+0x46>
  filedup(f);
    80005430:	8526                	mv	a0,s1
    80005432:	a14ff0ef          	jal	80004646 <filedup>
  return fd;
    80005436:	87ca                	mv	a5,s2
    80005438:	64e2                	ld	s1,24(sp)
    8000543a:	6942                	ld	s2,16(sp)
}
    8000543c:	853e                	mv	a0,a5
    8000543e:	70a2                	ld	ra,40(sp)
    80005440:	7402                	ld	s0,32(sp)
    80005442:	6145                	addi	sp,sp,48
    80005444:	8082                	ret
    80005446:	64e2                	ld	s1,24(sp)
    80005448:	6942                	ld	s2,16(sp)
    8000544a:	bfcd                	j	8000543c <sys_dup+0x3c>

000000008000544c <sys_read>:
{
    8000544c:	7179                	addi	sp,sp,-48
    8000544e:	f406                	sd	ra,40(sp)
    80005450:	f022                	sd	s0,32(sp)
    80005452:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005454:	fd840593          	addi	a1,s0,-40
    80005458:	4505                	li	a0,1
    8000545a:	ed0fd0ef          	jal	80002b2a <argaddr>
  argint(2, &n);
    8000545e:	fe440593          	addi	a1,s0,-28
    80005462:	4509                	li	a0,2
    80005464:	eaafd0ef          	jal	80002b0e <argint>
  if (argfd(0, 0, &f) < 0)
    80005468:	fe840613          	addi	a2,s0,-24
    8000546c:	4581                	li	a1,0
    8000546e:	4501                	li	a0,0
    80005470:	d2bff0ef          	jal	8000519a <argfd>
    80005474:	87aa                	mv	a5,a0
    return -1;
    80005476:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005478:	0007ca63          	bltz	a5,8000548c <sys_read+0x40>
  return fileread(f, p, n);
    8000547c:	fe442603          	lw	a2,-28(s0)
    80005480:	fd843583          	ld	a1,-40(s0)
    80005484:	fe843503          	ld	a0,-24(s0)
    80005488:	c28ff0ef          	jal	800048b0 <fileread>
}
    8000548c:	70a2                	ld	ra,40(sp)
    8000548e:	7402                	ld	s0,32(sp)
    80005490:	6145                	addi	sp,sp,48
    80005492:	8082                	ret

0000000080005494 <sys_write>:
{
    80005494:	7179                	addi	sp,sp,-48
    80005496:	f406                	sd	ra,40(sp)
    80005498:	f022                	sd	s0,32(sp)
    8000549a:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000549c:	fd840593          	addi	a1,s0,-40
    800054a0:	4505                	li	a0,1
    800054a2:	e88fd0ef          	jal	80002b2a <argaddr>
  argint(2, &n);
    800054a6:	fe440593          	addi	a1,s0,-28
    800054aa:	4509                	li	a0,2
    800054ac:	e62fd0ef          	jal	80002b0e <argint>
  if (argfd(0, 0, &f) < 0)
    800054b0:	fe840613          	addi	a2,s0,-24
    800054b4:	4581                	li	a1,0
    800054b6:	4501                	li	a0,0
    800054b8:	ce3ff0ef          	jal	8000519a <argfd>
    800054bc:	87aa                	mv	a5,a0
    return -1;
    800054be:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800054c0:	0007ca63          	bltz	a5,800054d4 <sys_write+0x40>
  return filewrite(f, p, n);
    800054c4:	fe442603          	lw	a2,-28(s0)
    800054c8:	fd843583          	ld	a1,-40(s0)
    800054cc:	fe843503          	ld	a0,-24(s0)
    800054d0:	caeff0ef          	jal	8000497e <filewrite>
}
    800054d4:	70a2                	ld	ra,40(sp)
    800054d6:	7402                	ld	s0,32(sp)
    800054d8:	6145                	addi	sp,sp,48
    800054da:	8082                	ret

00000000800054dc <sys_close>:
{
    800054dc:	1101                	addi	sp,sp,-32
    800054de:	ec06                	sd	ra,24(sp)
    800054e0:	e822                	sd	s0,16(sp)
    800054e2:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    800054e4:	fe040613          	addi	a2,s0,-32
    800054e8:	fec40593          	addi	a1,s0,-20
    800054ec:	4501                	li	a0,0
    800054ee:	cadff0ef          	jal	8000519a <argfd>
    return -1;
    800054f2:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    800054f4:	02054163          	bltz	a0,80005516 <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    800054f8:	c86fc0ef          	jal	8000197e <myproc>
    800054fc:	fec42783          	lw	a5,-20(s0)
    80005500:	078e                	slli	a5,a5,0x3
    80005502:	0d078793          	addi	a5,a5,208
    80005506:	953e                	add	a0,a0,a5
    80005508:	00053023          	sd	zero,0(a0)
  fileclose(f);
    8000550c:	fe043503          	ld	a0,-32(s0)
    80005510:	97cff0ef          	jal	8000468c <fileclose>
  return 0;
    80005514:	4781                	li	a5,0
}
    80005516:	853e                	mv	a0,a5
    80005518:	60e2                	ld	ra,24(sp)
    8000551a:	6442                	ld	s0,16(sp)
    8000551c:	6105                	addi	sp,sp,32
    8000551e:	8082                	ret

0000000080005520 <sys_fstat>:
{
    80005520:	1101                	addi	sp,sp,-32
    80005522:	ec06                	sd	ra,24(sp)
    80005524:	e822                	sd	s0,16(sp)
    80005526:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80005528:	fe040593          	addi	a1,s0,-32
    8000552c:	4505                	li	a0,1
    8000552e:	dfcfd0ef          	jal	80002b2a <argaddr>
  if (argfd(0, 0, &f) < 0)
    80005532:	fe840613          	addi	a2,s0,-24
    80005536:	4581                	li	a1,0
    80005538:	4501                	li	a0,0
    8000553a:	c61ff0ef          	jal	8000519a <argfd>
    8000553e:	87aa                	mv	a5,a0
    return -1;
    80005540:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005542:	0007c863          	bltz	a5,80005552 <sys_fstat+0x32>
  return filestat(f, st);
    80005546:	fe043583          	ld	a1,-32(s0)
    8000554a:	fe843503          	ld	a0,-24(s0)
    8000554e:	a00ff0ef          	jal	8000474e <filestat>
}
    80005552:	60e2                	ld	ra,24(sp)
    80005554:	6442                	ld	s0,16(sp)
    80005556:	6105                	addi	sp,sp,32
    80005558:	8082                	ret

000000008000555a <sys_link>:
{
    8000555a:	7169                	addi	sp,sp,-304
    8000555c:	f606                	sd	ra,296(sp)
    8000555e:	f222                	sd	s0,288(sp)
    80005560:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005562:	08000613          	li	a2,128
    80005566:	ed040593          	addi	a1,s0,-304
    8000556a:	4501                	li	a0,0
    8000556c:	ddafd0ef          	jal	80002b46 <argstr>
    return -1;
    80005570:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005572:	10054163          	bltz	a0,80005674 <sys_link+0x11a>
    80005576:	08000613          	li	a2,128
    8000557a:	f5040593          	addi	a1,s0,-176
    8000557e:	4505                	li	a0,1
    80005580:	dc6fd0ef          	jal	80002b46 <argstr>
    return -1;
    80005584:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005586:	0e054763          	bltz	a0,80005674 <sys_link+0x11a>
    8000558a:	ee26                	sd	s1,280(sp)
  begin_op();
    8000558c:	c47fe0ef          	jal	800041d2 <begin_op>
  if ((ip = namei(old)) == 0) {
    80005590:	ed040513          	addi	a0,s0,-304
    80005594:	a61fe0ef          	jal	80003ff4 <namei>
    80005598:	84aa                	mv	s1,a0
    8000559a:	cd35                	beqz	a0,80005616 <sys_link+0xbc>
  ilock(ip);
    8000559c:	946fe0ef          	jal	800036e2 <ilock>
  if (ip->type == T_DIR) {
    800055a0:	04449703          	lh	a4,68(s1)
    800055a4:	4785                	li	a5,1
    800055a6:	06f70d63          	beq	a4,a5,80005620 <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    800055aa:	04a49783          	lh	a5,74(s1)
    800055ae:	6721                	lui	a4,0x8
    800055b0:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    800055b2:	06e78f63          	beq	a5,a4,80005630 <sys_link+0xd6>
    800055b6:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    800055b8:	2785                	addiw	a5,a5,1
    800055ba:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800055be:	8526                	mv	a0,s1
    800055c0:	85efe0ef          	jal	8000361e <iupdate>
  iunlock(ip);
    800055c4:	8526                	mv	a0,s1
    800055c6:	9dafe0ef          	jal	800037a0 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    800055ca:	fd040593          	addi	a1,s0,-48
    800055ce:	f5040513          	addi	a0,s0,-176
    800055d2:	a3dfe0ef          	jal	8000400e <nameiparent>
    800055d6:	892a                	mv	s2,a0
    800055d8:	c93d                	beqz	a0,8000564e <sys_link+0xf4>
  ilock(dp);
    800055da:	908fe0ef          	jal	800036e2 <ilock>
  if (dp->nlink == 0) {
    800055de:	04a91783          	lh	a5,74(s2)
    800055e2:	cfb9                	beqz	a5,80005640 <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    800055e4:	854a                	mv	a0,s2
    800055e6:	00092703          	lw	a4,0(s2)
    800055ea:	409c                	lw	a5,0(s1)
    800055ec:	04f71e63          	bne	a4,a5,80005648 <sys_link+0xee>
    800055f0:	40d0                	lw	a2,4(s1)
    800055f2:	fd040593          	addi	a1,s0,-48
    800055f6:	955fe0ef          	jal	80003f4a <dirlink>
    800055fa:	04054763          	bltz	a0,80005648 <sys_link+0xee>
  iunlockput(dp);
    800055fe:	854a                	mv	a0,s2
    80005600:	baefe0ef          	jal	800039ae <iunlockput>
  iput(ip);
    80005604:	8526                	mv	a0,s1
    80005606:	ad6fe0ef          	jal	800038dc <iput>
  end_op();
    8000560a:	c55fe0ef          	jal	8000425e <end_op>
  return 0;
    8000560e:	4781                	li	a5,0
    80005610:	64f2                	ld	s1,280(sp)
    80005612:	6952                	ld	s2,272(sp)
    80005614:	a085                	j	80005674 <sys_link+0x11a>
    end_op();
    80005616:	c49fe0ef          	jal	8000425e <end_op>
    return -1;
    8000561a:	57fd                	li	a5,-1
    8000561c:	64f2                	ld	s1,280(sp)
    8000561e:	a899                	j	80005674 <sys_link+0x11a>
    iunlockput(ip);
    80005620:	8526                	mv	a0,s1
    80005622:	b8cfe0ef          	jal	800039ae <iunlockput>
    end_op();
    80005626:	c39fe0ef          	jal	8000425e <end_op>
    return -1;
    8000562a:	57fd                	li	a5,-1
    8000562c:	64f2                	ld	s1,280(sp)
    8000562e:	a099                	j	80005674 <sys_link+0x11a>
    iunlockput(ip);
    80005630:	8526                	mv	a0,s1
    80005632:	b7cfe0ef          	jal	800039ae <iunlockput>
    end_op();
    80005636:	c29fe0ef          	jal	8000425e <end_op>
    return -1;
    8000563a:	57fd                	li	a5,-1
    8000563c:	64f2                	ld	s1,280(sp)
    8000563e:	a81d                	j	80005674 <sys_link+0x11a>
    iunlockput(dp);
    80005640:	854a                	mv	a0,s2
    80005642:	b6cfe0ef          	jal	800039ae <iunlockput>
    goto bad;
    80005646:	a021                	j	8000564e <sys_link+0xf4>
    iunlockput(dp);
    80005648:	854a                	mv	a0,s2
    8000564a:	b64fe0ef          	jal	800039ae <iunlockput>
  ilock(ip);
    8000564e:	8526                	mv	a0,s1
    80005650:	892fe0ef          	jal	800036e2 <ilock>
  ip->nlink--;
    80005654:	04a4d783          	lhu	a5,74(s1)
    80005658:	37fd                	addiw	a5,a5,-1
    8000565a:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000565e:	8526                	mv	a0,s1
    80005660:	fbffd0ef          	jal	8000361e <iupdate>
  iunlockput(ip);
    80005664:	8526                	mv	a0,s1
    80005666:	b48fe0ef          	jal	800039ae <iunlockput>
  end_op();
    8000566a:	bf5fe0ef          	jal	8000425e <end_op>
  return -1;
    8000566e:	57fd                	li	a5,-1
    80005670:	64f2                	ld	s1,280(sp)
    80005672:	6952                	ld	s2,272(sp)
}
    80005674:	853e                	mv	a0,a5
    80005676:	70b2                	ld	ra,296(sp)
    80005678:	7412                	ld	s0,288(sp)
    8000567a:	6155                	addi	sp,sp,304
    8000567c:	8082                	ret

000000008000567e <sys_unlink>:
{
    8000567e:	7151                	addi	sp,sp,-240
    80005680:	f586                	sd	ra,232(sp)
    80005682:	f1a2                	sd	s0,224(sp)
    80005684:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80005686:	08000613          	li	a2,128
    8000568a:	f3040593          	addi	a1,s0,-208
    8000568e:	4501                	li	a0,0
    80005690:	cb6fd0ef          	jal	80002b46 <argstr>
    80005694:	16054363          	bltz	a0,800057fa <sys_unlink+0x17c>
    80005698:	eda6                	sd	s1,216(sp)
  begin_op();
    8000569a:	b39fe0ef          	jal	800041d2 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    8000569e:	fb040593          	addi	a1,s0,-80
    800056a2:	f3040513          	addi	a0,s0,-208
    800056a6:	969fe0ef          	jal	8000400e <nameiparent>
    800056aa:	84aa                	mv	s1,a0
    800056ac:	c161                	beqz	a0,8000576c <sys_unlink+0xee>
  ilock(dp);
    800056ae:	834fe0ef          	jal	800036e2 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800056b2:	00003597          	auipc	a1,0x3
    800056b6:	f3e58593          	addi	a1,a1,-194 # 800085f0 <etext+0x5f0>
    800056ba:	fb040513          	addi	a0,s0,-80
    800056be:	e6efe0ef          	jal	80003d2c <namecmp>
    800056c2:	12050163          	beqz	a0,800057e4 <sys_unlink+0x166>
    800056c6:	00003597          	auipc	a1,0x3
    800056ca:	f2258593          	addi	a1,a1,-222 # 800085e8 <etext+0x5e8>
    800056ce:	fb040513          	addi	a0,s0,-80
    800056d2:	e5afe0ef          	jal	80003d2c <namecmp>
    800056d6:	10050763          	beqz	a0,800057e4 <sys_unlink+0x166>
  if (check_perm(dp, PERM_WRITE) < 0)
    800056da:	4589                	li	a1,2
    800056dc:	8526                	mv	a0,s1
    800056de:	902fe0ef          	jal	800037e0 <check_perm>
    800056e2:	10054163          	bltz	a0,800057e4 <sys_unlink+0x166>
    800056e6:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    800056e8:	f2c40613          	addi	a2,s0,-212
    800056ec:	fb040593          	addi	a1,s0,-80
    800056f0:	8526                	mv	a0,s1
    800056f2:	e50fe0ef          	jal	80003d42 <dirlookup>
    800056f6:	892a                	mv	s2,a0
    800056f8:	0e050563          	beqz	a0,800057e2 <sys_unlink+0x164>
    800056fc:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800056fe:	fe5fd0ef          	jal	800036e2 <ilock>
  if (ip->nlink < 1)
    80005702:	04a91783          	lh	a5,74(s2)
    80005706:	06f05863          	blez	a5,80005776 <sys_unlink+0xf8>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    8000570a:	04491703          	lh	a4,68(s2)
    8000570e:	4785                	li	a5,1
    80005710:	06f70963          	beq	a4,a5,80005782 <sys_unlink+0x104>
  memset(&de, 0, sizeof(de));
    80005714:	fc040993          	addi	s3,s0,-64
    80005718:	4641                	li	a2,16
    8000571a:	4581                	li	a1,0
    8000571c:	854e                	mv	a0,s3
    8000571e:	decfb0ef          	jal	80000d0a <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005722:	4741                	li	a4,16
    80005724:	f2c42683          	lw	a3,-212(s0)
    80005728:	864e                	mv	a2,s3
    8000572a:	4581                	li	a1,0
    8000572c:	8526                	mv	a0,s1
    8000572e:	cf8fe0ef          	jal	80003c26 <writei>
    80005732:	47c1                	li	a5,16
    80005734:	08f51863          	bne	a0,a5,800057c4 <sys_unlink+0x146>
  if (ip->type == T_DIR) {
    80005738:	04491703          	lh	a4,68(s2)
    8000573c:	4785                	li	a5,1
    8000573e:	08f70963          	beq	a4,a5,800057d0 <sys_unlink+0x152>
  iunlockput(dp);
    80005742:	8526                	mv	a0,s1
    80005744:	a6afe0ef          	jal	800039ae <iunlockput>
  ip->nlink--;
    80005748:	04a95783          	lhu	a5,74(s2)
    8000574c:	37fd                	addiw	a5,a5,-1
    8000574e:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005752:	854a                	mv	a0,s2
    80005754:	ecbfd0ef          	jal	8000361e <iupdate>
  iunlockput(ip);
    80005758:	854a                	mv	a0,s2
    8000575a:	a54fe0ef          	jal	800039ae <iunlockput>
  end_op();
    8000575e:	b01fe0ef          	jal	8000425e <end_op>
  return 0;
    80005762:	4501                	li	a0,0
    80005764:	64ee                	ld	s1,216(sp)
    80005766:	694e                	ld	s2,208(sp)
    80005768:	69ae                	ld	s3,200(sp)
    8000576a:	a061                	j	800057f2 <sys_unlink+0x174>
    end_op();
    8000576c:	af3fe0ef          	jal	8000425e <end_op>
    return -1;
    80005770:	557d                	li	a0,-1
    80005772:	64ee                	ld	s1,216(sp)
    80005774:	a8bd                	j	800057f2 <sys_unlink+0x174>
    panic("unlink: nlink < 1");
    80005776:	00003517          	auipc	a0,0x3
    8000577a:	e8250513          	addi	a0,a0,-382 # 800085f8 <etext+0x5f8>
    8000577e:	8d8fb0ef          	jal	80000856 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005782:	04c92703          	lw	a4,76(s2)
    80005786:	02000793          	li	a5,32
    8000578a:	f8e7f5e3          	bgeu	a5,a4,80005714 <sys_unlink+0x96>
    8000578e:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005790:	4741                	li	a4,16
    80005792:	86ce                	mv	a3,s3
    80005794:	f1840613          	addi	a2,s0,-232
    80005798:	4581                	li	a1,0
    8000579a:	854a                	mv	a0,s2
    8000579c:	b98fe0ef          	jal	80003b34 <readi>
    800057a0:	47c1                	li	a5,16
    800057a2:	00f51b63          	bne	a0,a5,800057b8 <sys_unlink+0x13a>
    if (de.inum != 0)
    800057a6:	f1845783          	lhu	a5,-232(s0)
    800057aa:	ebb1                	bnez	a5,800057fe <sys_unlink+0x180>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800057ac:	29c1                	addiw	s3,s3,16
    800057ae:	04c92783          	lw	a5,76(s2)
    800057b2:	fcf9efe3          	bltu	s3,a5,80005790 <sys_unlink+0x112>
    800057b6:	bfb9                	j	80005714 <sys_unlink+0x96>
      panic("isdirempty: readi");
    800057b8:	00003517          	auipc	a0,0x3
    800057bc:	e5850513          	addi	a0,a0,-424 # 80008610 <etext+0x610>
    800057c0:	896fb0ef          	jal	80000856 <panic>
    panic("unlink: writei");
    800057c4:	00003517          	auipc	a0,0x3
    800057c8:	e6450513          	addi	a0,a0,-412 # 80008628 <etext+0x628>
    800057cc:	88afb0ef          	jal	80000856 <panic>
    dp->nlink--;
    800057d0:	04a4d783          	lhu	a5,74(s1)
    800057d4:	37fd                	addiw	a5,a5,-1
    800057d6:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800057da:	8526                	mv	a0,s1
    800057dc:	e43fd0ef          	jal	8000361e <iupdate>
    800057e0:	b78d                	j	80005742 <sys_unlink+0xc4>
    800057e2:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800057e4:	8526                	mv	a0,s1
    800057e6:	9c8fe0ef          	jal	800039ae <iunlockput>
  end_op();
    800057ea:	a75fe0ef          	jal	8000425e <end_op>
  return -1;
    800057ee:	557d                	li	a0,-1
    800057f0:	64ee                	ld	s1,216(sp)
}
    800057f2:	70ae                	ld	ra,232(sp)
    800057f4:	740e                	ld	s0,224(sp)
    800057f6:	616d                	addi	sp,sp,240
    800057f8:	8082                	ret
    return -1;
    800057fa:	557d                	li	a0,-1
    800057fc:	bfdd                	j	800057f2 <sys_unlink+0x174>
    iunlockput(ip);
    800057fe:	854a                	mv	a0,s2
    80005800:	9aefe0ef          	jal	800039ae <iunlockput>
    goto bad;
    80005804:	694e                	ld	s2,208(sp)
    80005806:	69ae                	ld	s3,200(sp)
    80005808:	bff1                	j	800057e4 <sys_unlink+0x166>

000000008000580a <sys_open>:

uint64
sys_open(void)
{
    8000580a:	7131                	addi	sp,sp,-192
    8000580c:	fd06                	sd	ra,184(sp)
    8000580e:	f922                	sd	s0,176(sp)
    80005810:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005812:	f4c40593          	addi	a1,s0,-180
    80005816:	4505                	li	a0,1
    80005818:	af6fd0ef          	jal	80002b0e <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    8000581c:	08000613          	li	a2,128
    80005820:	f5040593          	addi	a1,s0,-176
    80005824:	4501                	li	a0,0
    80005826:	b20fd0ef          	jal	80002b46 <argstr>
    8000582a:	87aa                	mv	a5,a0
    return -1;
    8000582c:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    8000582e:	0a07c563          	bltz	a5,800058d8 <sys_open+0xce>
    80005832:	f526                	sd	s1,168(sp)
    80005834:	f14a                	sd	s2,160(sp)

  begin_op();
    80005836:	99dfe0ef          	jal	800041d2 <begin_op>

  if (omode & O_CREATE) {
    8000583a:	f4c42903          	lw	s2,-180(s0)
    8000583e:	20097913          	andi	s2,s2,512
    80005842:	0a090563          	beqz	s2,800058ec <sys_open+0xe2>
    ip = create(path, T_FILE, 0, 0);
    80005846:	4681                	li	a3,0
    80005848:	4601                	li	a2,0
    8000584a:	4589                	li	a1,2
    8000584c:	f5040513          	addi	a0,s0,-176
    80005850:	9e5ff0ef          	jal	80005234 <create>
    80005854:	84aa                	mv	s1,a0
    if (ip == 0) {
    80005856:	c549                	beqz	a0,800058e0 <sys_open+0xd6>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    80005858:	04449703          	lh	a4,68(s1)
    8000585c:	478d                	li	a5,3
    8000585e:	00f71763          	bne	a4,a5,8000586c <sys_open+0x62>
    80005862:	0464d703          	lhu	a4,70(s1)
    80005866:	47a5                	li	a5,9
    80005868:	10e7e763          	bltu	a5,a4,80005976 <sys_open+0x16c>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    8000586c:	d7dfe0ef          	jal	800045e8 <filealloc>
    80005870:	892a                	mv	s2,a0
    80005872:	10050f63          	beqz	a0,80005990 <sys_open+0x186>
    80005876:	ed4e                	sd	s3,152(sp)
    80005878:	97dff0ef          	jal	800051f4 <fdalloc>
    8000587c:	89aa                	mv	s3,a0
    8000587e:	10054563          	bltz	a0,80005988 <sys_open+0x17e>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80005882:	04449703          	lh	a4,68(s1)
    80005886:	478d                	li	a5,3
    80005888:	10f70d63          	beq	a4,a5,800059a2 <sys_open+0x198>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000588c:	4789                	li	a5,2
    8000588e:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005892:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005896:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    8000589a:	f4c42783          	lw	a5,-180(s0)
    8000589e:	0017f713          	andi	a4,a5,1
    800058a2:	00174713          	xori	a4,a4,1
    800058a6:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800058aa:	0037f713          	andi	a4,a5,3
    800058ae:	00e03733          	snez	a4,a4
    800058b2:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    800058b6:	4007f793          	andi	a5,a5,1024
    800058ba:	c791                	beqz	a5,800058c6 <sys_open+0xbc>
    800058bc:	04449703          	lh	a4,68(s1)
    800058c0:	4789                	li	a5,2
    800058c2:	0ef70763          	beq	a4,a5,800059b0 <sys_open+0x1a6>
    itrunc(ip);
  }

  iunlock(ip);
    800058c6:	8526                	mv	a0,s1
    800058c8:	ed9fd0ef          	jal	800037a0 <iunlock>
  end_op();
    800058cc:	993fe0ef          	jal	8000425e <end_op>

  return fd;
    800058d0:	854e                	mv	a0,s3
    800058d2:	74aa                	ld	s1,168(sp)
    800058d4:	790a                	ld	s2,160(sp)
    800058d6:	69ea                	ld	s3,152(sp)
}
    800058d8:	70ea                	ld	ra,184(sp)
    800058da:	744a                	ld	s0,176(sp)
    800058dc:	6129                	addi	sp,sp,192
    800058de:	8082                	ret
      end_op();
    800058e0:	97ffe0ef          	jal	8000425e <end_op>
      return -1;
    800058e4:	557d                	li	a0,-1
    800058e6:	74aa                	ld	s1,168(sp)
    800058e8:	790a                	ld	s2,160(sp)
    800058ea:	b7fd                	j	800058d8 <sys_open+0xce>
    if ((ip = namei(path)) == 0) {
    800058ec:	f5040513          	addi	a0,s0,-176
    800058f0:	f04fe0ef          	jal	80003ff4 <namei>
    800058f4:	84aa                	mv	s1,a0
    800058f6:	c539                	beqz	a0,80005944 <sys_open+0x13a>
    ilock(ip);
    800058f8:	debfd0ef          	jal	800036e2 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800058fc:	04449703          	lh	a4,68(s1)
    80005900:	4785                	li	a5,1
    80005902:	04f70763          	beq	a4,a5,80005950 <sys_open+0x146>
    if ((omode & 3) == O_RDONLY)
    80005906:	f4c42783          	lw	a5,-180(s0)
    8000590a:	0037f713          	andi	a4,a5,3
    8000590e:	cf31                	beqz	a4,8000596a <sys_open+0x160>
    else if ((omode & 3) == O_WRONLY)
    80005910:	4685                	li	a3,1
    80005912:	04d70e63          	beq	a4,a3,8000596e <sys_open+0x164>
    else if ((omode & 3) == O_RDWR)
    80005916:	4689                	li	a3,2
    80005918:	04d70d63          	beq	a4,a3,80005972 <sys_open+0x168>
    if (omode & O_TRUNC)
    8000591c:	4007f793          	andi	a5,a5,1024
    80005920:	c399                	beqz	a5,80005926 <sys_open+0x11c>
      mask |= PERM_WRITE;
    80005922:	00296913          	ori	s2,s2,2
    if (check_perm(ip, mask) < 0) {
    80005926:	85ca                	mv	a1,s2
    80005928:	8526                	mv	a0,s1
    8000592a:	eb7fd0ef          	jal	800037e0 <check_perm>
    8000592e:	f20555e3          	bgez	a0,80005858 <sys_open+0x4e>
      iunlockput(ip);
    80005932:	8526                	mv	a0,s1
    80005934:	87afe0ef          	jal	800039ae <iunlockput>
      end_op();
    80005938:	927fe0ef          	jal	8000425e <end_op>
      return -1;
    8000593c:	557d                	li	a0,-1
    8000593e:	74aa                	ld	s1,168(sp)
    80005940:	790a                	ld	s2,160(sp)
    80005942:	bf59                	j	800058d8 <sys_open+0xce>
      end_op();
    80005944:	91bfe0ef          	jal	8000425e <end_op>
      return -1;
    80005948:	557d                	li	a0,-1
    8000594a:	74aa                	ld	s1,168(sp)
    8000594c:	790a                	ld	s2,160(sp)
    8000594e:	b769                	j	800058d8 <sys_open+0xce>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005950:	f4c42783          	lw	a5,-180(s0)
      mask |= PERM_READ;
    80005954:	4911                	li	s2,4
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005956:	dbe1                	beqz	a5,80005926 <sys_open+0x11c>
      iunlockput(ip);
    80005958:	8526                	mv	a0,s1
    8000595a:	854fe0ef          	jal	800039ae <iunlockput>
      end_op();
    8000595e:	901fe0ef          	jal	8000425e <end_op>
      return -1;
    80005962:	557d                	li	a0,-1
    80005964:	74aa                	ld	s1,168(sp)
    80005966:	790a                	ld	s2,160(sp)
    80005968:	bf85                	j	800058d8 <sys_open+0xce>
      mask |= PERM_READ;
    8000596a:	4911                	li	s2,4
    8000596c:	bf45                	j	8000591c <sys_open+0x112>
      mask |= PERM_WRITE;
    8000596e:	4909                	li	s2,2
    80005970:	b775                	j	8000591c <sys_open+0x112>
      mask |= (PERM_READ | PERM_WRITE);
    80005972:	4919                	li	s2,6
    80005974:	b765                	j	8000591c <sys_open+0x112>
    iunlockput(ip);
    80005976:	8526                	mv	a0,s1
    80005978:	836fe0ef          	jal	800039ae <iunlockput>
    end_op();
    8000597c:	8e3fe0ef          	jal	8000425e <end_op>
    return -1;
    80005980:	557d                	li	a0,-1
    80005982:	74aa                	ld	s1,168(sp)
    80005984:	790a                	ld	s2,160(sp)
    80005986:	bf89                	j	800058d8 <sys_open+0xce>
      fileclose(f);
    80005988:	854a                	mv	a0,s2
    8000598a:	d03fe0ef          	jal	8000468c <fileclose>
    8000598e:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80005990:	8526                	mv	a0,s1
    80005992:	81cfe0ef          	jal	800039ae <iunlockput>
    end_op();
    80005996:	8c9fe0ef          	jal	8000425e <end_op>
    return -1;
    8000599a:	557d                	li	a0,-1
    8000599c:	74aa                	ld	s1,168(sp)
    8000599e:	790a                	ld	s2,160(sp)
    800059a0:	bf25                	j	800058d8 <sys_open+0xce>
    f->type = FD_DEVICE;
    800059a2:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    800059a6:	04649783          	lh	a5,70(s1)
    800059aa:	02f91223          	sh	a5,36(s2)
    800059ae:	b5e5                	j	80005896 <sys_open+0x8c>
    itrunc(ip);
    800059b0:	8526                	mv	a0,s1
    800059b2:	e97fd0ef          	jal	80003848 <itrunc>
    800059b6:	bf01                	j	800058c6 <sys_open+0xbc>

00000000800059b8 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    800059b8:	7175                	addi	sp,sp,-144
    800059ba:	e506                	sd	ra,136(sp)
    800059bc:	e122                	sd	s0,128(sp)
    800059be:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    800059c0:	813fe0ef          	jal	800041d2 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    800059c4:	08000613          	li	a2,128
    800059c8:	f7040593          	addi	a1,s0,-144
    800059cc:	4501                	li	a0,0
    800059ce:	978fd0ef          	jal	80002b46 <argstr>
    800059d2:	02054363          	bltz	a0,800059f8 <sys_mkdir+0x40>
    800059d6:	4681                	li	a3,0
    800059d8:	4601                	li	a2,0
    800059da:	4585                	li	a1,1
    800059dc:	f7040513          	addi	a0,s0,-144
    800059e0:	855ff0ef          	jal	80005234 <create>
    800059e4:	c911                	beqz	a0,800059f8 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800059e6:	fc9fd0ef          	jal	800039ae <iunlockput>
  end_op();
    800059ea:	875fe0ef          	jal	8000425e <end_op>
  return 0;
    800059ee:	4501                	li	a0,0
}
    800059f0:	60aa                	ld	ra,136(sp)
    800059f2:	640a                	ld	s0,128(sp)
    800059f4:	6149                	addi	sp,sp,144
    800059f6:	8082                	ret
    end_op();
    800059f8:	867fe0ef          	jal	8000425e <end_op>
    return -1;
    800059fc:	557d                	li	a0,-1
    800059fe:	bfcd                	j	800059f0 <sys_mkdir+0x38>

0000000080005a00 <sys_mknod>:

uint64
sys_mknod(void)
{
    80005a00:	7135                	addi	sp,sp,-160
    80005a02:	ed06                	sd	ra,152(sp)
    80005a04:	e922                	sd	s0,144(sp)
    80005a06:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005a08:	fcafe0ef          	jal	800041d2 <begin_op>
  argint(1, &major);
    80005a0c:	f6c40593          	addi	a1,s0,-148
    80005a10:	4505                	li	a0,1
    80005a12:	8fcfd0ef          	jal	80002b0e <argint>
  argint(2, &minor);
    80005a16:	f6840593          	addi	a1,s0,-152
    80005a1a:	4509                	li	a0,2
    80005a1c:	8f2fd0ef          	jal	80002b0e <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005a20:	08000613          	li	a2,128
    80005a24:	f7040593          	addi	a1,s0,-144
    80005a28:	4501                	li	a0,0
    80005a2a:	91cfd0ef          	jal	80002b46 <argstr>
    80005a2e:	02054563          	bltz	a0,80005a58 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    80005a32:	f6841683          	lh	a3,-152(s0)
    80005a36:	f6c41603          	lh	a2,-148(s0)
    80005a3a:	458d                	li	a1,3
    80005a3c:	f7040513          	addi	a0,s0,-144
    80005a40:	ff4ff0ef          	jal	80005234 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005a44:	c911                	beqz	a0,80005a58 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005a46:	f69fd0ef          	jal	800039ae <iunlockput>
  end_op();
    80005a4a:	815fe0ef          	jal	8000425e <end_op>
  return 0;
    80005a4e:	4501                	li	a0,0
}
    80005a50:	60ea                	ld	ra,152(sp)
    80005a52:	644a                	ld	s0,144(sp)
    80005a54:	610d                	addi	sp,sp,160
    80005a56:	8082                	ret
    end_op();
    80005a58:	807fe0ef          	jal	8000425e <end_op>
    return -1;
    80005a5c:	557d                	li	a0,-1
    80005a5e:	bfcd                	j	80005a50 <sys_mknod+0x50>

0000000080005a60 <sys_chdir>:

uint64
sys_chdir(void)
{
    80005a60:	7135                	addi	sp,sp,-160
    80005a62:	ed06                	sd	ra,152(sp)
    80005a64:	e922                	sd	s0,144(sp)
    80005a66:	e14a                	sd	s2,128(sp)
    80005a68:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005a6a:	f15fb0ef          	jal	8000197e <myproc>
    80005a6e:	892a                	mv	s2,a0

  begin_op();
    80005a70:	f62fe0ef          	jal	800041d2 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    80005a74:	08000613          	li	a2,128
    80005a78:	f6040593          	addi	a1,s0,-160
    80005a7c:	4501                	li	a0,0
    80005a7e:	8c8fd0ef          	jal	80002b46 <argstr>
    80005a82:	04054363          	bltz	a0,80005ac8 <sys_chdir+0x68>
    80005a86:	e526                	sd	s1,136(sp)
    80005a88:	f6040513          	addi	a0,s0,-160
    80005a8c:	d68fe0ef          	jal	80003ff4 <namei>
    80005a90:	84aa                	mv	s1,a0
    80005a92:	c915                	beqz	a0,80005ac6 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005a94:	c4ffd0ef          	jal	800036e2 <ilock>
  if (ip->type != T_DIR) {
    80005a98:	04449703          	lh	a4,68(s1)
    80005a9c:	4785                	li	a5,1
    80005a9e:	02f71963          	bne	a4,a5,80005ad0 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005aa2:	8526                	mv	a0,s1
    80005aa4:	cfdfd0ef          	jal	800037a0 <iunlock>
  iput(p->cwd);
    80005aa8:	15093503          	ld	a0,336(s2)
    80005aac:	e31fd0ef          	jal	800038dc <iput>
  end_op();
    80005ab0:	faefe0ef          	jal	8000425e <end_op>
  p->cwd = ip;
    80005ab4:	14993823          	sd	s1,336(s2)
  return 0;
    80005ab8:	4501                	li	a0,0
    80005aba:	64aa                	ld	s1,136(sp)
}
    80005abc:	60ea                	ld	ra,152(sp)
    80005abe:	644a                	ld	s0,144(sp)
    80005ac0:	690a                	ld	s2,128(sp)
    80005ac2:	610d                	addi	sp,sp,160
    80005ac4:	8082                	ret
    80005ac6:	64aa                	ld	s1,136(sp)
    end_op();
    80005ac8:	f96fe0ef          	jal	8000425e <end_op>
    return -1;
    80005acc:	557d                	li	a0,-1
    80005ace:	b7fd                	j	80005abc <sys_chdir+0x5c>
    iunlockput(ip);
    80005ad0:	8526                	mv	a0,s1
    80005ad2:	eddfd0ef          	jal	800039ae <iunlockput>
    end_op();
    80005ad6:	f88fe0ef          	jal	8000425e <end_op>
    return -1;
    80005ada:	557d                	li	a0,-1
    80005adc:	64aa                	ld	s1,136(sp)
    80005ade:	bff9                	j	80005abc <sys_chdir+0x5c>

0000000080005ae0 <sys_exec>:

uint64
sys_exec(void)
{
    80005ae0:	7105                	addi	sp,sp,-480
    80005ae2:	ef86                	sd	ra,472(sp)
    80005ae4:	eba2                	sd	s0,464(sp)
    80005ae6:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005ae8:	e2840593          	addi	a1,s0,-472
    80005aec:	4505                	li	a0,1
    80005aee:	83cfd0ef          	jal	80002b2a <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    80005af2:	08000613          	li	a2,128
    80005af6:	f3040593          	addi	a1,s0,-208
    80005afa:	4501                	li	a0,0
    80005afc:	84afd0ef          	jal	80002b46 <argstr>
    80005b00:	87aa                	mv	a5,a0
    return -1;
    80005b02:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005b04:	0e07c063          	bltz	a5,80005be4 <sys_exec+0x104>
    80005b08:	e7a6                	sd	s1,456(sp)
    80005b0a:	e3ca                	sd	s2,448(sp)
    80005b0c:	ff4e                	sd	s3,440(sp)
    80005b0e:	fb52                	sd	s4,432(sp)
    80005b10:	f756                	sd	s5,424(sp)
    80005b12:	f35a                	sd	s6,416(sp)
    80005b14:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005b16:	e3040a13          	addi	s4,s0,-464
    80005b1a:	10000613          	li	a2,256
    80005b1e:	4581                	li	a1,0
    80005b20:	8552                	mv	a0,s4
    80005b22:	9e8fb0ef          	jal	80000d0a <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    80005b26:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005b28:	89d2                	mv	s3,s4
    80005b2a:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005b2c:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005b30:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    80005b32:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005b36:	00391513          	slli	a0,s2,0x3
    80005b3a:	85d6                	mv	a1,s5
    80005b3c:	e2843783          	ld	a5,-472(s0)
    80005b40:	953e                	add	a0,a0,a5
    80005b42:	f41fc0ef          	jal	80002a82 <fetchaddr>
    80005b46:	02054663          	bltz	a0,80005b72 <sys_exec+0x92>
    if (uarg == 0) {
    80005b4a:	e2043783          	ld	a5,-480(s0)
    80005b4e:	c7a1                	beqz	a5,80005b96 <sys_exec+0xb6>
    argv[i] = kalloc();
    80005b50:	820fb0ef          	jal	80000b70 <kalloc>
    80005b54:	85aa                	mv	a1,a0
    80005b56:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    80005b5a:	cd01                	beqz	a0,80005b72 <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005b5c:	865a                	mv	a2,s6
    80005b5e:	e2043503          	ld	a0,-480(s0)
    80005b62:	f6bfc0ef          	jal	80002acc <fetchstr>
    80005b66:	00054663          	bltz	a0,80005b72 <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    80005b6a:	0905                	addi	s2,s2,1
    80005b6c:	09a1                	addi	s3,s3,8
    80005b6e:	fd7914e3          	bne	s2,s7,80005b36 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b72:	100a0a13          	addi	s4,s4,256
    80005b76:	6088                	ld	a0,0(s1)
    80005b78:	cd31                	beqz	a0,80005bd4 <sys_exec+0xf4>
    kfree(argv[i]);
    80005b7a:	f0ffa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005b7e:	04a1                	addi	s1,s1,8
    80005b80:	ff449be3          	bne	s1,s4,80005b76 <sys_exec+0x96>
  return -1;
    80005b84:	557d                	li	a0,-1
    80005b86:	64be                	ld	s1,456(sp)
    80005b88:	691e                	ld	s2,448(sp)
    80005b8a:	79fa                	ld	s3,440(sp)
    80005b8c:	7a5a                	ld	s4,432(sp)
    80005b8e:	7aba                	ld	s5,424(sp)
    80005b90:	7b1a                	ld	s6,416(sp)
    80005b92:	6bfa                	ld	s7,408(sp)
    80005b94:	a881                	j	80005be4 <sys_exec+0x104>
      argv[i] = 0;
    80005b96:	0009079b          	sext.w	a5,s2
    80005b9a:	e3040593          	addi	a1,s0,-464
    80005b9e:	078e                	slli	a5,a5,0x3
    80005ba0:	97ae                	add	a5,a5,a1
    80005ba2:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005ba6:	f3040513          	addi	a0,s0,-208
    80005baa:	a92ff0ef          	jal	80004e3c <kexec>
    80005bae:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005bb0:	100a0a13          	addi	s4,s4,256
    80005bb4:	6088                	ld	a0,0(s1)
    80005bb6:	c511                	beqz	a0,80005bc2 <sys_exec+0xe2>
    kfree(argv[i]);
    80005bb8:	ed1fa0ef          	jal	80000a88 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005bbc:	04a1                	addi	s1,s1,8
    80005bbe:	ff449be3          	bne	s1,s4,80005bb4 <sys_exec+0xd4>
  return ret;
    80005bc2:	854a                	mv	a0,s2
    80005bc4:	64be                	ld	s1,456(sp)
    80005bc6:	691e                	ld	s2,448(sp)
    80005bc8:	79fa                	ld	s3,440(sp)
    80005bca:	7a5a                	ld	s4,432(sp)
    80005bcc:	7aba                	ld	s5,424(sp)
    80005bce:	7b1a                	ld	s6,416(sp)
    80005bd0:	6bfa                	ld	s7,408(sp)
    80005bd2:	a809                	j	80005be4 <sys_exec+0x104>
  return -1;
    80005bd4:	557d                	li	a0,-1
    80005bd6:	64be                	ld	s1,456(sp)
    80005bd8:	691e                	ld	s2,448(sp)
    80005bda:	79fa                	ld	s3,440(sp)
    80005bdc:	7a5a                	ld	s4,432(sp)
    80005bde:	7aba                	ld	s5,424(sp)
    80005be0:	7b1a                	ld	s6,416(sp)
    80005be2:	6bfa                	ld	s7,408(sp)
}
    80005be4:	60fe                	ld	ra,472(sp)
    80005be6:	645e                	ld	s0,464(sp)
    80005be8:	613d                	addi	sp,sp,480
    80005bea:	8082                	ret

0000000080005bec <sys_pipe>:

uint64
sys_pipe(void)
{
    80005bec:	7139                	addi	sp,sp,-64
    80005bee:	fc06                	sd	ra,56(sp)
    80005bf0:	f822                	sd	s0,48(sp)
    80005bf2:	f426                	sd	s1,40(sp)
    80005bf4:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005bf6:	d89fb0ef          	jal	8000197e <myproc>
    80005bfa:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005bfc:	fd840593          	addi	a1,s0,-40
    80005c00:	4501                	li	a0,0
    80005c02:	f29fc0ef          	jal	80002b2a <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005c06:	fc840593          	addi	a1,s0,-56
    80005c0a:	fd040513          	addi	a0,s0,-48
    80005c0e:	eaffe0ef          	jal	80004abc <pipealloc>
    return -1;
    80005c12:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005c14:	0a054963          	bltz	a0,80005cc6 <sys_pipe+0xda>
  fd0 = -1;
    80005c18:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005c1c:	fd043503          	ld	a0,-48(s0)
    80005c20:	dd4ff0ef          	jal	800051f4 <fdalloc>
    80005c24:	fca42223          	sw	a0,-60(s0)
    80005c28:	08054663          	bltz	a0,80005cb4 <sys_pipe+0xc8>
    80005c2c:	fc843503          	ld	a0,-56(s0)
    80005c30:	dc4ff0ef          	jal	800051f4 <fdalloc>
    80005c34:	fca42023          	sw	a0,-64(s0)
    80005c38:	06054463          	bltz	a0,80005ca0 <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005c3c:	4711                	li	a4,4
    80005c3e:	fc440693          	addi	a3,s0,-60
    80005c42:	fd843603          	ld	a2,-40(s0)
    80005c46:	64ac                	ld	a1,72(s1)
    80005c48:	68a8                	ld	a0,80(s1)
    80005c4a:	977fb0ef          	jal	800015c0 <copyout>
    80005c4e:	00054f63          	bltz	a0,80005c6c <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80005c52:	4711                	li	a4,4
    80005c54:	fc040693          	addi	a3,s0,-64
    80005c58:	fd843603          	ld	a2,-40(s0)
    80005c5c:	963a                	add	a2,a2,a4
    80005c5e:	64ac                	ld	a1,72(s1)
    80005c60:	68a8                	ld	a0,80(s1)
    80005c62:	95ffb0ef          	jal	800015c0 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005c66:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005c68:	04055f63          	bgez	a0,80005cc6 <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    80005c6c:	fc442783          	lw	a5,-60(s0)
    80005c70:	078e                	slli	a5,a5,0x3
    80005c72:	0d078793          	addi	a5,a5,208
    80005c76:	97a6                	add	a5,a5,s1
    80005c78:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005c7c:	fc042783          	lw	a5,-64(s0)
    80005c80:	078e                	slli	a5,a5,0x3
    80005c82:	0d078793          	addi	a5,a5,208
    80005c86:	94be                	add	s1,s1,a5
    80005c88:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005c8c:	fd043503          	ld	a0,-48(s0)
    80005c90:	9fdfe0ef          	jal	8000468c <fileclose>
    fileclose(wf);
    80005c94:	fc843503          	ld	a0,-56(s0)
    80005c98:	9f5fe0ef          	jal	8000468c <fileclose>
    return -1;
    80005c9c:	57fd                	li	a5,-1
    80005c9e:	a025                	j	80005cc6 <sys_pipe+0xda>
    if (fd0 >= 0)
    80005ca0:	fc442783          	lw	a5,-60(s0)
    80005ca4:	0007c863          	bltz	a5,80005cb4 <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80005ca8:	078e                	slli	a5,a5,0x3
    80005caa:	0d078793          	addi	a5,a5,208
    80005cae:	97a6                	add	a5,a5,s1
    80005cb0:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005cb4:	fd043503          	ld	a0,-48(s0)
    80005cb8:	9d5fe0ef          	jal	8000468c <fileclose>
    fileclose(wf);
    80005cbc:	fc843503          	ld	a0,-56(s0)
    80005cc0:	9cdfe0ef          	jal	8000468c <fileclose>
    return -1;
    80005cc4:	57fd                	li	a5,-1
}
    80005cc6:	853e                	mv	a0,a5
    80005cc8:	70e2                	ld	ra,56(sp)
    80005cca:	7442                	ld	s0,48(sp)
    80005ccc:	74a2                	ld	s1,40(sp)
    80005cce:	6121                	addi	sp,sp,64
    80005cd0:	8082                	ret

0000000080005cd2 <sys_fdinfo>:

/* MODULE 3: File Descriptor Info */
uint64
sys_fdinfo(void)
{
    80005cd2:	7179                	addi	sp,sp,-48
    80005cd4:	f406                	sd	ra,40(sp)
    80005cd6:	f022                	sd	s0,32(sp)
    80005cd8:	1800                	addi	s0,sp,48
  int fd;
  struct file *f;
  uint64 info_addr;

  argaddr(1, &info_addr);
    80005cda:	fd840593          	addi	a1,s0,-40
    80005cde:	4505                	li	a0,1
    80005ce0:	e4bfc0ef          	jal	80002b2a <argaddr>
  if (info_addr == 0 || info_addr >= MAXVA)
    80005ce4:	fd843703          	ld	a4,-40(s0)
    80005ce8:	177d                	addi	a4,a4,-1
    80005cea:	f80007b7          	lui	a5,0xf8000
    80005cee:	83e9                	srli	a5,a5,0x1a
    return -1;
    80005cf0:	557d                	li	a0,-1
  if (info_addr == 0 || info_addr >= MAXVA)
    80005cf2:	02e7e363          	bltu	a5,a4,80005d18 <sys_fdinfo+0x46>

  if (argfd(0, &fd, &f) < 0)
    80005cf6:	fe040613          	addi	a2,s0,-32
    80005cfa:	fec40593          	addi	a1,s0,-20
    80005cfe:	4501                	li	a0,0
    80005d00:	c9aff0ef          	jal	8000519a <argfd>
    80005d04:	87aa                	mv	a5,a0
    return -1;
    80005d06:	557d                	li	a0,-1
  if (argfd(0, &fd, &f) < 0)
    80005d08:	0007c863          	bltz	a5,80005d18 <sys_fdinfo+0x46>

  return fileinfo(f, info_addr);
    80005d0c:	fd843583          	ld	a1,-40(s0)
    80005d10:	fe043503          	ld	a0,-32(s0)
    80005d14:	aabfe0ef          	jal	800047be <fileinfo>
}
    80005d18:	70a2                	ld	ra,40(sp)
    80005d1a:	7402                	ld	s0,32(sp)
    80005d1c:	6145                	addi	sp,sp,48
    80005d1e:	8082                	ret

0000000080005d20 <sys_chmod>:

/* MODULE 5: User IDs and File Permissions - chmod */
uint64
sys_chmod(void)
{
    80005d20:	7171                	addi	sp,sp,-176
    80005d22:	f506                	sd	ra,168(sp)
    80005d24:	f122                	sd	s0,160(sp)
    80005d26:	e94a                	sd	s2,144(sp)
    80005d28:	1900                	addi	s0,sp,176
  char path[MAXPATH];
  int mode;
  struct inode *ip;
  struct proc *p = myproc();
    80005d2a:	c55fb0ef          	jal	8000197e <myproc>
    80005d2e:	892a                	mv	s2,a0

  if (argstr(0, path, MAXPATH) < 0)
    80005d30:	08000613          	li	a2,128
    80005d34:	f6040593          	addi	a1,s0,-160
    80005d38:	4501                	li	a0,0
    80005d3a:	e0dfc0ef          	jal	80002b46 <argstr>
    return -1;
    80005d3e:	57fd                	li	a5,-1
  if (argstr(0, path, MAXPATH) < 0)
    80005d40:	04054963          	bltz	a0,80005d92 <sys_chmod+0x72>
    80005d44:	ed26                	sd	s1,152(sp)
  argint(1, &mode);
    80005d46:	f5c40593          	addi	a1,s0,-164
    80005d4a:	4505                	li	a0,1
    80005d4c:	dc3fc0ef          	jal	80002b0e <argint>

  begin_op();
    80005d50:	c82fe0ef          	jal	800041d2 <begin_op>
  if ((ip = namei(path)) == 0) {
    80005d54:	f6040513          	addi	a0,s0,-160
    80005d58:	a9cfe0ef          	jal	80003ff4 <namei>
    80005d5c:	84aa                	mv	s1,a0
    80005d5e:	c121                	beqz	a0,80005d9e <sys_chmod+0x7e>
    end_op();
    return -1;
  }

  ilock(ip);
    80005d60:	983fd0ef          	jal	800036e2 <ilock>

  // Only the owner of the file or root (UID 0) may change its permissions
  if (p->uid != 0 && p->uid != ip->uid) {
    80005d64:	1a892783          	lw	a5,424(s2)
    80005d68:	c789                	beqz	a5,80005d72 <sys_chmod+0x52>
    80005d6a:	05049703          	lh	a4,80(s1)
    80005d6e:	02f71d63          	bne	a4,a5,80005da8 <sys_chmod+0x88>
    iunlockput(ip);
    end_op();
    return -1;
  }

  ip->mode = (mode & 0777);
    80005d72:	f5c42783          	lw	a5,-164(s0)
    80005d76:	1ff7f793          	andi	a5,a5,511
    80005d7a:	04f49923          	sh	a5,82(s1)
  iupdate(ip);
    80005d7e:	8526                	mv	a0,s1
    80005d80:	89ffd0ef          	jal	8000361e <iupdate>

  iunlockput(ip);
    80005d84:	8526                	mv	a0,s1
    80005d86:	c29fd0ef          	jal	800039ae <iunlockput>
  end_op();
    80005d8a:	cd4fe0ef          	jal	8000425e <end_op>
  return 0;
    80005d8e:	4781                	li	a5,0
    80005d90:	64ea                	ld	s1,152(sp)
}
    80005d92:	853e                	mv	a0,a5
    80005d94:	70aa                	ld	ra,168(sp)
    80005d96:	740a                	ld	s0,160(sp)
    80005d98:	694a                	ld	s2,144(sp)
    80005d9a:	614d                	addi	sp,sp,176
    80005d9c:	8082                	ret
    end_op();
    80005d9e:	cc0fe0ef          	jal	8000425e <end_op>
    return -1;
    80005da2:	57fd                	li	a5,-1
    80005da4:	64ea                	ld	s1,152(sp)
    80005da6:	b7f5                	j	80005d92 <sys_chmod+0x72>
    iunlockput(ip);
    80005da8:	8526                	mv	a0,s1
    80005daa:	c05fd0ef          	jal	800039ae <iunlockput>
    end_op();
    80005dae:	cb0fe0ef          	jal	8000425e <end_op>
    return -1;
    80005db2:	57fd                	li	a5,-1
    80005db4:	64ea                	ld	s1,152(sp)
    80005db6:	bff1                	j	80005d92 <sys_chmod+0x72>
	...

0000000080005dc0 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005dc0:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005dc2:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005dc4:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005dc6:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005dc8:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80005dca:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80005dcc:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005dce:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005dd0:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005dd2:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005dd4:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005dd6:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005dd8:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80005dda:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80005ddc:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005dde:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005de0:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005de2:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005de4:	badfc0ef          	jal	80002990 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005de8:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80005dea:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80005dec:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005dee:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005df0:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005df2:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005df4:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005df6:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005df8:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80005dfa:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80005dfc:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005dfe:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005e00:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005e02:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005e04:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005e06:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005e08:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80005e0a:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80005e0c:	10200073          	sret
    80005e10:	0001                	nop
    80005e12:	00000013          	nop
    80005e16:	00000013          	nop
    80005e1a:	00000013          	nop

0000000080005e1e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005e1e:	1141                	addi	sp,sp,-16
    80005e20:	e406                	sd	ra,8(sp)
    80005e22:	e022                	sd	s0,0(sp)
    80005e24:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005e26:	0c000737          	lui	a4,0xc000
    80005e2a:	4785                	li	a5,1
    80005e2c:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80005e2e:	c35c                	sw	a5,4(a4)
}
    80005e30:	60a2                	ld	ra,8(sp)
    80005e32:	6402                	ld	s0,0(sp)
    80005e34:	0141                	addi	sp,sp,16
    80005e36:	8082                	ret

0000000080005e38 <plicinithart>:

void
plicinithart(void)
{
    80005e38:	1141                	addi	sp,sp,-16
    80005e3a:	e406                	sd	ra,8(sp)
    80005e3c:	e022                	sd	s0,0(sp)
    80005e3e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005e40:	b0bfb0ef          	jal	8000194a <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80005e44:	0085179b          	slliw	a5,a0,0x8
    80005e48:	0c002737          	lui	a4,0xc002
    80005e4c:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005e50:	97ba                	add	a5,a5,a4
    80005e52:	40200713          	li	a4,1026
    80005e56:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005e58:	00d5151b          	slliw	a0,a0,0xd
    80005e5c:	0c2017b7          	lui	a5,0xc201
    80005e60:	953e                	add	a0,a0,a5
    80005e62:	00052023          	sw	zero,0(a0)
}
    80005e66:	60a2                	ld	ra,8(sp)
    80005e68:	6402                	ld	s0,0(sp)
    80005e6a:	0141                	addi	sp,sp,16
    80005e6c:	8082                	ret

0000000080005e6e <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005e6e:	1141                	addi	sp,sp,-16
    80005e70:	e406                	sd	ra,8(sp)
    80005e72:	e022                	sd	s0,0(sp)
    80005e74:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005e76:	ad5fb0ef          	jal	8000194a <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    80005e7a:	00d5151b          	slliw	a0,a0,0xd
    80005e7e:	0c2017b7          	lui	a5,0xc201
    80005e82:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005e84:	953e                	add	a0,a0,a5
    80005e86:	4108                	lw	a0,0(a0)
  return irq;
}
    80005e88:	60a2                	ld	ra,8(sp)
    80005e8a:	6402                	ld	s0,0(sp)
    80005e8c:	0141                	addi	sp,sp,16
    80005e8e:	8082                	ret

0000000080005e90 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005e90:	1101                	addi	sp,sp,-32
    80005e92:	ec06                	sd	ra,24(sp)
    80005e94:	e822                	sd	s0,16(sp)
    80005e96:	e426                	sd	s1,8(sp)
    80005e98:	1000                	addi	s0,sp,32
    80005e9a:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005e9c:	aaffb0ef          	jal	8000194a <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005ea0:	00d5179b          	slliw	a5,a0,0xd
    80005ea4:	0c201737          	lui	a4,0xc201
    80005ea8:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    80005eaa:	97ba                	add	a5,a5,a4
    80005eac:	c384                	sw	s1,0(a5)
}
    80005eae:	60e2                	ld	ra,24(sp)
    80005eb0:	6442                	ld	s0,16(sp)
    80005eb2:	64a2                	ld	s1,8(sp)
    80005eb4:	6105                	addi	sp,sp,32
    80005eb6:	8082                	ret

0000000080005eb8 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005eb8:	1141                	addi	sp,sp,-16
    80005eba:	e406                	sd	ra,8(sp)
    80005ebc:	e022                	sd	s0,0(sp)
    80005ebe:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005ec0:	479d                	li	a5,7
    80005ec2:	04a7ca63          	blt	a5,a0,80005f16 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005ec6:	00020797          	auipc	a5,0x20
    80005eca:	12278793          	addi	a5,a5,290 # 80025fe8 <disk>
    80005ece:	97aa                	add	a5,a5,a0
    80005ed0:	0187c783          	lbu	a5,24(a5)
    80005ed4:	e7b9                	bnez	a5,80005f22 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005ed6:	00451693          	slli	a3,a0,0x4
    80005eda:	00020797          	auipc	a5,0x20
    80005ede:	10e78793          	addi	a5,a5,270 # 80025fe8 <disk>
    80005ee2:	6398                	ld	a4,0(a5)
    80005ee4:	9736                	add	a4,a4,a3
    80005ee6:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005eea:	6398                	ld	a4,0(a5)
    80005eec:	9736                	add	a4,a4,a3
    80005eee:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005ef2:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005ef6:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005efa:	97aa                	add	a5,a5,a0
    80005efc:	4705                	li	a4,1
    80005efe:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005f02:	00020517          	auipc	a0,0x20
    80005f06:	0fe50513          	addi	a0,a0,254 # 80026000 <disk+0x18>
    80005f0a:	956fc0ef          	jal	80002060 <wakeup>
}
    80005f0e:	60a2                	ld	ra,8(sp)
    80005f10:	6402                	ld	s0,0(sp)
    80005f12:	0141                	addi	sp,sp,16
    80005f14:	8082                	ret
    panic("free_desc 1");
    80005f16:	00002517          	auipc	a0,0x2
    80005f1a:	72250513          	addi	a0,a0,1826 # 80008638 <etext+0x638>
    80005f1e:	939fa0ef          	jal	80000856 <panic>
    panic("free_desc 2");
    80005f22:	00002517          	auipc	a0,0x2
    80005f26:	72650513          	addi	a0,a0,1830 # 80008648 <etext+0x648>
    80005f2a:	92dfa0ef          	jal	80000856 <panic>

0000000080005f2e <virtio_disk_init>:
{
    80005f2e:	1101                	addi	sp,sp,-32
    80005f30:	ec06                	sd	ra,24(sp)
    80005f32:	e822                	sd	s0,16(sp)
    80005f34:	e426                	sd	s1,8(sp)
    80005f36:	e04a                	sd	s2,0(sp)
    80005f38:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005f3a:	00002597          	auipc	a1,0x2
    80005f3e:	71e58593          	addi	a1,a1,1822 # 80008658 <etext+0x658>
    80005f42:	00020517          	auipc	a0,0x20
    80005f46:	1ce50513          	addi	a0,a0,462 # 80026110 <disk+0x128>
    80005f4a:	c81fa0ef          	jal	80000bca <initlock>
  memset(&disk.stats, 0, sizeof(disk.stats));
    80005f4e:	03800613          	li	a2,56
    80005f52:	4581                	li	a1,0
    80005f54:	00020517          	auipc	a0,0x20
    80005f58:	1d450513          	addi	a0,a0,468 # 80026128 <disk+0x140>
    80005f5c:	daffa0ef          	jal	80000d0a <memset>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005f60:	100017b7          	lui	a5,0x10001
    80005f64:	4398                	lw	a4,0(a5)
    80005f66:	2701                	sext.w	a4,a4
    80005f68:	747277b7          	lui	a5,0x74727
    80005f6c:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005f70:	14f71863          	bne	a4,a5,800060c0 <virtio_disk_init+0x192>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f74:	100017b7          	lui	a5,0x10001
    80005f78:	43dc                	lw	a5,4(a5)
    80005f7a:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005f7c:	4709                	li	a4,2
    80005f7e:	14e79163          	bne	a5,a4,800060c0 <virtio_disk_init+0x192>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f82:	100017b7          	lui	a5,0x10001
    80005f86:	479c                	lw	a5,8(a5)
    80005f88:	2781                	sext.w	a5,a5
    80005f8a:	12e79b63          	bne	a5,a4,800060c0 <virtio_disk_init+0x192>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005f8e:	100017b7          	lui	a5,0x10001
    80005f92:	47d8                	lw	a4,12(a5)
    80005f94:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f96:	554d47b7          	lui	a5,0x554d4
    80005f9a:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005f9e:	12f71163          	bne	a4,a5,800060c0 <virtio_disk_init+0x192>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005fa2:	100017b7          	lui	a5,0x10001
    80005fa6:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005faa:	4705                	li	a4,1
    80005fac:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005fae:	470d                	li	a4,3
    80005fb0:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005fb2:	10001737          	lui	a4,0x10001
    80005fb6:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005fb8:	c7ffe6b7          	lui	a3,0xc7ffe
    80005fbc:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fd7117>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005fc0:	8f75                	and	a4,a4,a3
    80005fc2:	100016b7          	lui	a3,0x10001
    80005fc6:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005fc8:	472d                	li	a4,11
    80005fca:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005fcc:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005fd0:	439c                	lw	a5,0(a5)
    80005fd2:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005fd6:	8ba1                	andi	a5,a5,8
    80005fd8:	0e078a63          	beqz	a5,800060cc <virtio_disk_init+0x19e>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005fdc:	100017b7          	lui	a5,0x10001
    80005fe0:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80005fe4:	43fc                	lw	a5,68(a5)
    80005fe6:	2781                	sext.w	a5,a5
    80005fe8:	0e079863          	bnez	a5,800060d8 <virtio_disk_init+0x1aa>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005fec:	100017b7          	lui	a5,0x10001
    80005ff0:	5bdc                	lw	a5,52(a5)
    80005ff2:	2781                	sext.w	a5,a5
  if (max == 0)
    80005ff4:	0e078863          	beqz	a5,800060e4 <virtio_disk_init+0x1b6>
  if (max < NUM)
    80005ff8:	471d                	li	a4,7
    80005ffa:	0ef77b63          	bgeu	a4,a5,800060f0 <virtio_disk_init+0x1c2>
  disk.desc = kalloc();
    80005ffe:	b73fa0ef          	jal	80000b70 <kalloc>
    80006002:	00020497          	auipc	s1,0x20
    80006006:	fe648493          	addi	s1,s1,-26 # 80025fe8 <disk>
    8000600a:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    8000600c:	b65fa0ef          	jal	80000b70 <kalloc>
    80006010:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80006012:	b5ffa0ef          	jal	80000b70 <kalloc>
    80006016:	87aa                	mv	a5,a0
    80006018:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    8000601a:	6088                	ld	a0,0(s1)
    8000601c:	0e050063          	beqz	a0,800060fc <virtio_disk_init+0x1ce>
    80006020:	00020717          	auipc	a4,0x20
    80006024:	fd073703          	ld	a4,-48(a4) # 80025ff0 <disk+0x8>
    80006028:	cb71                	beqz	a4,800060fc <virtio_disk_init+0x1ce>
    8000602a:	cbe9                	beqz	a5,800060fc <virtio_disk_init+0x1ce>
  memset(disk.desc, 0, PGSIZE);
    8000602c:	6605                	lui	a2,0x1
    8000602e:	4581                	li	a1,0
    80006030:	cdbfa0ef          	jal	80000d0a <memset>
  memset(disk.avail, 0, PGSIZE);
    80006034:	00020497          	auipc	s1,0x20
    80006038:	fb448493          	addi	s1,s1,-76 # 80025fe8 <disk>
    8000603c:	6605                	lui	a2,0x1
    8000603e:	4581                	li	a1,0
    80006040:	6488                	ld	a0,8(s1)
    80006042:	cc9fa0ef          	jal	80000d0a <memset>
  memset(disk.used, 0, PGSIZE);
    80006046:	6605                	lui	a2,0x1
    80006048:	4581                	li	a1,0
    8000604a:	6888                	ld	a0,16(s1)
    8000604c:	cbffa0ef          	jal	80000d0a <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80006050:	100017b7          	lui	a5,0x10001
    80006054:	4721                	li	a4,8
    80006056:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80006058:	4098                	lw	a4,0(s1)
    8000605a:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    8000605e:	40d8                	lw	a4,4(s1)
    80006060:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80006064:	649c                	ld	a5,8(s1)
    80006066:	0007869b          	sext.w	a3,a5
    8000606a:	10001737          	lui	a4,0x10001
    8000606e:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80006072:	9781                	srai	a5,a5,0x20
    80006074:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80006078:	689c                	ld	a5,16(s1)
    8000607a:	0007869b          	sext.w	a3,a5
    8000607e:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80006082:	9781                	srai	a5,a5,0x20
    80006084:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80006088:	4785                	li	a5,1
    8000608a:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    8000608c:	00f48c23          	sb	a5,24(s1)
    80006090:	00f48ca3          	sb	a5,25(s1)
    80006094:	00f48d23          	sb	a5,26(s1)
    80006098:	00f48da3          	sb	a5,27(s1)
    8000609c:	00f48e23          	sb	a5,28(s1)
    800060a0:	00f48ea3          	sb	a5,29(s1)
    800060a4:	00f48f23          	sb	a5,30(s1)
    800060a8:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    800060ac:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    800060b0:	07272823          	sw	s2,112(a4)
}
    800060b4:	60e2                	ld	ra,24(sp)
    800060b6:	6442                	ld	s0,16(sp)
    800060b8:	64a2                	ld	s1,8(sp)
    800060ba:	6902                	ld	s2,0(sp)
    800060bc:	6105                	addi	sp,sp,32
    800060be:	8082                	ret
    panic("could not find virtio disk");
    800060c0:	00002517          	auipc	a0,0x2
    800060c4:	5a850513          	addi	a0,a0,1448 # 80008668 <etext+0x668>
    800060c8:	f8efa0ef          	jal	80000856 <panic>
    panic("virtio disk FEATURES_OK unset");
    800060cc:	00002517          	auipc	a0,0x2
    800060d0:	5bc50513          	addi	a0,a0,1468 # 80008688 <etext+0x688>
    800060d4:	f82fa0ef          	jal	80000856 <panic>
    panic("virtio disk should not be ready");
    800060d8:	00002517          	auipc	a0,0x2
    800060dc:	5d050513          	addi	a0,a0,1488 # 800086a8 <etext+0x6a8>
    800060e0:	f76fa0ef          	jal	80000856 <panic>
    panic("virtio disk has no queue 0");
    800060e4:	00002517          	auipc	a0,0x2
    800060e8:	5e450513          	addi	a0,a0,1508 # 800086c8 <etext+0x6c8>
    800060ec:	f6afa0ef          	jal	80000856 <panic>
    panic("virtio disk max queue too short");
    800060f0:	00002517          	auipc	a0,0x2
    800060f4:	5f850513          	addi	a0,a0,1528 # 800086e8 <etext+0x6e8>
    800060f8:	f5efa0ef          	jal	80000856 <panic>
    panic("virtio disk kalloc");
    800060fc:	00002517          	auipc	a0,0x2
    80006100:	60c50513          	addi	a0,a0,1548 # 80008708 <etext+0x708>
    80006104:	f52fa0ef          	jal	80000856 <panic>

0000000080006108 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80006108:	711d                	addi	sp,sp,-96
    8000610a:	ec86                	sd	ra,88(sp)
    8000610c:	e8a2                	sd	s0,80(sp)
    8000610e:	e4a6                	sd	s1,72(sp)
    80006110:	e0ca                	sd	s2,64(sp)
    80006112:	fc4e                	sd	s3,56(sp)
    80006114:	f852                	sd	s4,48(sp)
    80006116:	f456                	sd	s5,40(sp)
    80006118:	f05a                	sd	s6,32(sp)
    8000611a:	ec5e                	sd	s7,24(sp)
    8000611c:	e862                	sd	s8,16(sp)
    8000611e:	1080                	addi	s0,sp,96
    80006120:	89aa                	mv	s3,a0
    80006122:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80006124:	00c52b83          	lw	s7,12(a0)
    80006128:	001b9b9b          	slliw	s7,s7,0x1
    8000612c:	1b82                	slli	s7,s7,0x20
    8000612e:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80006132:	00020517          	auipc	a0,0x20
    80006136:	fde50513          	addi	a0,a0,-34 # 80026110 <disk+0x128>
    8000613a:	b11fa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < NUM; i++) {
    8000613e:	44a1                	li	s1,8
      disk.free[i] = 0;
    80006140:	00020a97          	auipc	s5,0x20
    80006144:	ea8a8a93          	addi	s5,s5,-344 # 80025fe8 <disk>
  for (int i = 0; i < 3; i++) {
    80006148:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    8000614a:	5c7d                	li	s8,-1
    8000614c:	a8a5                	j	800061c4 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    8000614e:	00fa8733          	add	a4,s5,a5
    80006152:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80006156:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80006158:	0207c563          	bltz	a5,80006182 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    8000615c:	2905                	addiw	s2,s2,1
    8000615e:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80006160:	09490b63          	beq	s2,s4,800061f6 <virtio_disk_rw+0xee>
    idx[i] = alloc_desc();
    80006164:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80006166:	00020717          	auipc	a4,0x20
    8000616a:	e8270713          	addi	a4,a4,-382 # 80025fe8 <disk>
    8000616e:	4781                	li	a5,0
    if (disk.free[i]) {
    80006170:	01874683          	lbu	a3,24(a4)
    80006174:	fee9                	bnez	a3,8000614e <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    80006176:	2785                	addiw	a5,a5,1
    80006178:	0705                	addi	a4,a4,1
    8000617a:	fe979be3          	bne	a5,s1,80006170 <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    8000617e:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80006182:	01205d63          	blez	s2,8000619c <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80006186:	fa042503          	lw	a0,-96(s0)
    8000618a:	d2fff0ef          	jal	80005eb8 <free_desc>
      for (int j = 0; j < i; j++)
    8000618e:	4785                	li	a5,1
    80006190:	0127d663          	bge	a5,s2,8000619c <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80006194:	fa442503          	lw	a0,-92(s0)
    80006198:	d21ff0ef          	jal	80005eb8 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    8000619c:	00020517          	auipc	a0,0x20
    800061a0:	e6450513          	addi	a0,a0,-412 # 80026000 <disk+0x18>
    800061a4:	e51fb0ef          	jal	80001ff4 <sleep_prepare>
    release(&disk.vdisk_lock);
    800061a8:	00020517          	auipc	a0,0x20
    800061ac:	f6850513          	addi	a0,a0,-152 # 80026110 <disk+0x128>
    800061b0:	b23fa0ef          	jal	80000cd2 <release>
    sleep();
    800061b4:	e7dfb0ef          	jal	80002030 <sleep>
    acquire(&disk.vdisk_lock);
    800061b8:	00020517          	auipc	a0,0x20
    800061bc:	f5850513          	addi	a0,a0,-168 # 80026110 <disk+0x128>
    800061c0:	a8bfa0ef          	jal	80000c4a <acquire>
  for (int i = 0; i < 3; i++) {
    800061c4:	fa040613          	addi	a2,s0,-96
    800061c8:	4901                	li	s2,0
    800061ca:	bf69                	j	80006164 <virtio_disk_rw+0x5c>
  if (write) {
    disk.stats.write_ops++;
    disk.stats.sectors_written += nsectors;
    disk.stats.bytes_written += BSIZE;
  } else {
    disk.stats.read_ops++;
    800061cc:	00020797          	auipc	a5,0x20
    800061d0:	e1c78793          	addi	a5,a5,-484 # 80025fe8 <disk>
    800061d4:	1407b703          	ld	a4,320(a5)
    800061d8:	0705                	addi	a4,a4,1
    800061da:	14e7b023          	sd	a4,320(a5)
    disk.stats.sectors_read += nsectors;
    800061de:	1507b703          	ld	a4,336(a5)
    800061e2:	0709                	addi	a4,a4,2
    800061e4:	14e7b823          	sd	a4,336(a5)
    disk.stats.bytes_read += BSIZE;
    800061e8:	1607b703          	ld	a4,352(a5)
    800061ec:	40070713          	addi	a4,a4,1024
    800061f0:	16e7b023          	sd	a4,352(a5)
    800061f4:	aaad                	j	8000636e <virtio_disk_rw+0x266>
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800061f6:	fa042503          	lw	a0,-96(s0)
    800061fa:	00451693          	slli	a3,a0,0x4
  if (write)
    800061fe:	00020797          	auipc	a5,0x20
    80006202:	dea78793          	addi	a5,a5,-534 # 80025fe8 <disk>
    80006206:	00451713          	slli	a4,a0,0x4
    8000620a:	0a070713          	addi	a4,a4,160
    8000620e:	973e                	add	a4,a4,a5
    80006210:	01603633          	snez	a2,s6
    80006214:	c710                	sw	a2,8(a4)
  buf0->reserved = 0;
    80006216:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    8000621a:	01773823          	sd	s7,16(a4)
  disk.desc[idx[0]].addr = (uint64)buf0;
    8000621e:	6398                	ld	a4,0(a5)
    80006220:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006222:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80006226:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    80006228:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    8000622a:	6390                	ld	a2,0(a5)
    8000622c:	00d60833          	add	a6,a2,a3
    80006230:	4741                	li	a4,16
    80006232:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80006236:	4585                	li	a1,1
    80006238:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    8000623c:	fa442703          	lw	a4,-92(s0)
    80006240:	00e81723          	sh	a4,14(a6)
  disk.desc[idx[1]].addr = (uint64)b->data;
    80006244:	0712                	slli	a4,a4,0x4
    80006246:	963a                	add	a2,a2,a4
    80006248:	05898813          	addi	a6,s3,88
    8000624c:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80006250:	0007b883          	ld	a7,0(a5)
    80006254:	9746                	add	a4,a4,a7
    80006256:	40000613          	li	a2,1024
    8000625a:	c710                	sw	a2,8(a4)
  if (write)
    8000625c:	001b3613          	seqz	a2,s6
    80006260:	0016161b          	slliw	a2,a2,0x1
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80006264:	8e4d                	or	a2,a2,a1
    80006266:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    8000626a:	fa842603          	lw	a2,-88(s0)
    8000626e:	00c71723          	sh	a2,14(a4)
  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80006272:	00451813          	slli	a6,a0,0x4
    80006276:	02080813          	addi	a6,a6,32
    8000627a:	983e                	add	a6,a6,a5
    8000627c:	577d                	li	a4,-1
    8000627e:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80006282:	0612                	slli	a2,a2,0x4
    80006284:	98b2                	add	a7,a7,a2
    80006286:	03068713          	addi	a4,a3,48
    8000628a:	973e                	add	a4,a4,a5
    8000628c:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80006290:	6398                	ld	a4,0(a5)
    80006292:	9732                	add	a4,a4,a2
    80006294:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80006296:	4689                	li	a3,2
    80006298:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    8000629c:	00071723          	sh	zero,14(a4)
  b->disk = 1;
    800062a0:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    800062a4:	01383423          	sd	s3,8(a6)
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    800062a8:	6794                	ld	a3,8(a5)
    800062aa:	0026d703          	lhu	a4,2(a3)
    800062ae:	8b1d                	andi	a4,a4,7
    800062b0:	0706                	slli	a4,a4,0x1
    800062b2:	96ba                	add	a3,a3,a4
    800062b4:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    800062b8:	0ff0000f          	fence
  disk.avail->idx += 1; // not % NUM ...
    800062bc:	6798                	ld	a4,8(a5)
    800062be:	00275783          	lhu	a5,2(a4)
    800062c2:	2785                	addiw	a5,a5,1
    800062c4:	00f71123          	sh	a5,2(a4)
    800062c8:	0ff0000f          	fence
  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800062cc:	100017b7          	lui	a5,0x10001
    800062d0:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>
  while (b->disk == 1) {
    800062d4:	0049a783          	lw	a5,4(s3)
    release(&disk.vdisk_lock);
    800062d8:	00020497          	auipc	s1,0x20
    800062dc:	e3848493          	addi	s1,s1,-456 # 80026110 <disk+0x128>
  while (b->disk == 1) {
    800062e0:	892e                	mv	s2,a1
    800062e2:	02b79163          	bne	a5,a1,80006304 <virtio_disk_rw+0x1fc>
    sleep_prepare(b);
    800062e6:	854e                	mv	a0,s3
    800062e8:	d0dfb0ef          	jal	80001ff4 <sleep_prepare>
    release(&disk.vdisk_lock);
    800062ec:	8526                	mv	a0,s1
    800062ee:	9e5fa0ef          	jal	80000cd2 <release>
    sleep();
    800062f2:	d3ffb0ef          	jal	80002030 <sleep>
    acquire(&disk.vdisk_lock);
    800062f6:	8526                	mv	a0,s1
    800062f8:	953fa0ef          	jal	80000c4a <acquire>
  while (b->disk == 1) {
    800062fc:	0049a783          	lw	a5,4(s3)
    80006300:	ff2783e3          	beq	a5,s2,800062e6 <virtio_disk_rw+0x1de>
  disk.info[idx[0]].b = 0;
    80006304:	fa042903          	lw	s2,-96(s0)
    80006308:	00491713          	slli	a4,s2,0x4
    8000630c:	02070713          	addi	a4,a4,32
    80006310:	00020797          	auipc	a5,0x20
    80006314:	cd878793          	addi	a5,a5,-808 # 80025fe8 <disk>
    80006318:	97ba                	add	a5,a5,a4
    8000631a:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    8000631e:	00020997          	auipc	s3,0x20
    80006322:	cca98993          	addi	s3,s3,-822 # 80025fe8 <disk>
    80006326:	00491713          	slli	a4,s2,0x4
    8000632a:	0009b783          	ld	a5,0(s3)
    8000632e:	97ba                	add	a5,a5,a4
    80006330:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80006334:	854a                	mv	a0,s2
    80006336:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    8000633a:	b7fff0ef          	jal	80005eb8 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    8000633e:	8885                	andi	s1,s1,1
    80006340:	f0fd                	bnez	s1,80006326 <virtio_disk_rw+0x21e>
  if (write) {
    80006342:	e80b05e3          	beqz	s6,800061cc <virtio_disk_rw+0xc4>
    disk.stats.write_ops++;
    80006346:	00020797          	auipc	a5,0x20
    8000634a:	ca278793          	addi	a5,a5,-862 # 80025fe8 <disk>
    8000634e:	1487b703          	ld	a4,328(a5)
    80006352:	0705                	addi	a4,a4,1
    80006354:	14e7b423          	sd	a4,328(a5)
    disk.stats.sectors_written += nsectors;
    80006358:	1587b703          	ld	a4,344(a5)
    8000635c:	0709                	addi	a4,a4,2
    8000635e:	14e7bc23          	sd	a4,344(a5)
    disk.stats.bytes_written += BSIZE;
    80006362:	1687b703          	ld	a4,360(a5)
    80006366:	40070713          	addi	a4,a4,1024
    8000636a:	16e7b423          	sd	a4,360(a5)
  }

  release(&disk.vdisk_lock);
    8000636e:	00020517          	auipc	a0,0x20
    80006372:	da250513          	addi	a0,a0,-606 # 80026110 <disk+0x128>
    80006376:	95dfa0ef          	jal	80000cd2 <release>
}
    8000637a:	60e6                	ld	ra,88(sp)
    8000637c:	6446                	ld	s0,80(sp)
    8000637e:	64a6                	ld	s1,72(sp)
    80006380:	6906                	ld	s2,64(sp)
    80006382:	79e2                	ld	s3,56(sp)
    80006384:	7a42                	ld	s4,48(sp)
    80006386:	7aa2                	ld	s5,40(sp)
    80006388:	7b02                	ld	s6,32(sp)
    8000638a:	6be2                	ld	s7,24(sp)
    8000638c:	6c42                	ld	s8,16(sp)
    8000638e:	6125                	addi	sp,sp,96
    80006390:	8082                	ret

0000000080006392 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006392:	1101                	addi	sp,sp,-32
    80006394:	ec06                	sd	ra,24(sp)
    80006396:	e822                	sd	s0,16(sp)
    80006398:	e426                	sd	s1,8(sp)
    8000639a:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    8000639c:	00020497          	auipc	s1,0x20
    800063a0:	c4c48493          	addi	s1,s1,-948 # 80025fe8 <disk>
    800063a4:	00020517          	auipc	a0,0x20
    800063a8:	d6c50513          	addi	a0,a0,-660 # 80026110 <disk+0x128>
    800063ac:	89ffa0ef          	jal	80000c4a <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    800063b0:	100017b7          	lui	a5,0x10001
    800063b4:	53bc                	lw	a5,96(a5)
    800063b6:	8b8d                	andi	a5,a5,3
    800063b8:	10001737          	lui	a4,0x10001
    800063bc:	d37c                	sw	a5,100(a4)
    800063be:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    800063c2:	689c                	ld	a5,16(s1)
    800063c4:	0204d703          	lhu	a4,32(s1)
    800063c8:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    800063cc:	04f70863          	beq	a4,a5,8000641c <virtio_disk_intr+0x8a>
    800063d0:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    800063d4:	6898                	ld	a4,16(s1)
    800063d6:	0204d783          	lhu	a5,32(s1)
    800063da:	8b9d                	andi	a5,a5,7
    800063dc:	078e                	slli	a5,a5,0x3
    800063de:	97ba                	add	a5,a5,a4
    800063e0:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0) {
    800063e2:	00479713          	slli	a4,a5,0x4
    800063e6:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    800063ea:	9726                	add	a4,a4,s1
    800063ec:	01074703          	lbu	a4,16(a4)
    800063f0:	e329                	bnez	a4,80006432 <virtio_disk_intr+0xa0>
      /* MODULE 7: Virtio Disk Statistics */
      disk.stats.io_errors++;
      panic("virtio_disk_intr status");
    }

    struct buf *b = disk.info[id].b;
    800063f2:	0792                	slli	a5,a5,0x4
    800063f4:	02078793          	addi	a5,a5,32
    800063f8:	97a6                	add	a5,a5,s1
    800063fa:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    800063fc:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80006400:	c61fb0ef          	jal	80002060 <wakeup>

    disk.used_idx += 1;
    80006404:	0204d783          	lhu	a5,32(s1)
    80006408:	2785                	addiw	a5,a5,1
    8000640a:	17c2                	slli	a5,a5,0x30
    8000640c:	93c1                	srli	a5,a5,0x30
    8000640e:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    80006412:	6898                	ld	a4,16(s1)
    80006414:	00275703          	lhu	a4,2(a4)
    80006418:	faf71ce3          	bne	a4,a5,800063d0 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    8000641c:	00020517          	auipc	a0,0x20
    80006420:	cf450513          	addi	a0,a0,-780 # 80026110 <disk+0x128>
    80006424:	8affa0ef          	jal	80000cd2 <release>
}
    80006428:	60e2                	ld	ra,24(sp)
    8000642a:	6442                	ld	s0,16(sp)
    8000642c:	64a2                	ld	s1,8(sp)
    8000642e:	6105                	addi	sp,sp,32
    80006430:	8082                	ret
      disk.stats.io_errors++;
    80006432:	00020717          	auipc	a4,0x20
    80006436:	bb670713          	addi	a4,a4,-1098 # 80025fe8 <disk>
    8000643a:	17073783          	ld	a5,368(a4)
    8000643e:	0785                	addi	a5,a5,1
    80006440:	16f73823          	sd	a5,368(a4)
      panic("virtio_disk_intr status");
    80006444:	00002517          	auipc	a0,0x2
    80006448:	2dc50513          	addi	a0,a0,732 # 80008720 <etext+0x720>
    8000644c:	c0afa0ef          	jal	80000856 <panic>

0000000080006450 <virtio_disk_stats>:

/* MODULE 7: Virtio Disk Statistics */
int
virtio_disk_stats(struct disk_stats *st)
{
  if (st == 0)
    80006450:	c525                	beqz	a0,800064b8 <virtio_disk_stats+0x68>
{
    80006452:	1101                	addi	sp,sp,-32
    80006454:	ec06                	sd	ra,24(sp)
    80006456:	e822                	sd	s0,16(sp)
    80006458:	e426                	sd	s1,8(sp)
    8000645a:	e04a                	sd	s2,0(sp)
    8000645c:	1000                	addi	s0,sp,32
    8000645e:	84aa                	mv	s1,a0
    return -1;

  acquire(&disk.vdisk_lock);
    80006460:	00020917          	auipc	s2,0x20
    80006464:	b8890913          	addi	s2,s2,-1144 # 80025fe8 <disk>
    80006468:	00020517          	auipc	a0,0x20
    8000646c:	ca850513          	addi	a0,a0,-856 # 80026110 <disk+0x128>
    80006470:	fdafa0ef          	jal	80000c4a <acquire>
  *st = disk.stats;
    80006474:	14093503          	ld	a0,320(s2)
    80006478:	14893583          	ld	a1,328(s2)
    8000647c:	15093603          	ld	a2,336(s2)
    80006480:	15893683          	ld	a3,344(s2)
    80006484:	16093703          	ld	a4,352(s2)
    80006488:	16893783          	ld	a5,360(s2)
    8000648c:	e088                	sd	a0,0(s1)
    8000648e:	e48c                	sd	a1,8(s1)
    80006490:	e890                	sd	a2,16(s1)
    80006492:	ec94                	sd	a3,24(s1)
    80006494:	f098                	sd	a4,32(s1)
    80006496:	f49c                	sd	a5,40(s1)
    80006498:	17093783          	ld	a5,368(s2)
    8000649c:	f89c                	sd	a5,48(s1)
  release(&disk.vdisk_lock);
    8000649e:	00020517          	auipc	a0,0x20
    800064a2:	c7250513          	addi	a0,a0,-910 # 80026110 <disk+0x128>
    800064a6:	82dfa0ef          	jal	80000cd2 <release>
  return 0;
    800064aa:	4501                	li	a0,0
}
    800064ac:	60e2                	ld	ra,24(sp)
    800064ae:	6442                	ld	s0,16(sp)
    800064b0:	64a2                	ld	s1,8(sp)
    800064b2:	6902                	ld	s2,0(sp)
    800064b4:	6105                	addi	sp,sp,32
    800064b6:	8082                	ret
    return -1;
    800064b8:	557d                	li	a0,-1
}
    800064ba:	8082                	ret

00000000800064bc <shminit>:
  struct shm_segment segments[NSHM];
} shmtab;

void
shminit(void)
{
    800064bc:	1141                	addi	sp,sp,-16
    800064be:	e406                	sd	ra,8(sp)
    800064c0:	e022                	sd	s0,0(sp)
    800064c2:	0800                	addi	s0,sp,16
  initlock(&shmtab.lock, "shmtab");
    800064c4:	00002597          	auipc	a1,0x2
    800064c8:	27458593          	addi	a1,a1,628 # 80008738 <etext+0x738>
    800064cc:	00020517          	auipc	a0,0x20
    800064d0:	c9450513          	addi	a0,a0,-876 # 80026160 <shmtab>
    800064d4:	ef6fa0ef          	jal	80000bca <initlock>
  for (int i = 0; i < NSHM; i++) {
    800064d8:	00020797          	auipc	a5,0x20
    800064dc:	ca078793          	addi	a5,a5,-864 # 80026178 <shmtab+0x18>
    800064e0:	4701                	li	a4,0
    800064e2:	46c1                	li	a3,16
    shmtab.segments[i].valid = 0;
    800064e4:	0007a023          	sw	zero,0(a5)
    shmtab.segments[i].key = 0;
    800064e8:	0007a223          	sw	zero,4(a5)
    shmtab.segments[i].shmid = i;
    800064ec:	c798                	sw	a4,8(a5)
    shmtab.segments[i].size = 0;
    800064ee:	0007b823          	sd	zero,16(a5)
    shmtab.segments[i].frame = 0;
    800064f2:	0007bc23          	sd	zero,24(a5)
    shmtab.segments[i].refcount = 0;
    800064f6:	0207a023          	sw	zero,32(a5)
  for (int i = 0; i < NSHM; i++) {
    800064fa:	2705                	addiw	a4,a4,1
    800064fc:	02878793          	addi	a5,a5,40
    80006500:	fed712e3          	bne	a4,a3,800064e4 <shminit+0x28>
  }
}
    80006504:	60a2                	ld	ra,8(sp)
    80006506:	6402                	ld	s0,0(sp)
    80006508:	0141                	addi	sp,sp,16
    8000650a:	8082                	ret

000000008000650c <kshmget>:

int
kshmget(int key, int size)
{
    8000650c:	7179                	addi	sp,sp,-48
    8000650e:	f406                	sd	ra,40(sp)
    80006510:	f022                	sd	s0,32(sp)
    80006512:	ec26                	sd	s1,24(sp)
    80006514:	1800                	addi	s0,sp,48
  if (key <= 0 || size <= 0 || size > SHM_MAX_SIZE)
    80006516:	fff5871b          	addiw	a4,a1,-1
    8000651a:	6785                	lui	a5,0x1
    8000651c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000651e:	10e7ea63          	bltu	a5,a4,80006632 <kshmget+0x126>
    80006522:	e84a                	sd	s2,16(sp)
    80006524:	892a                	mv	s2,a0
    80006526:	84ae                	mv	s1,a1
    80006528:	10a05463          	blez	a0,80006630 <kshmget+0x124>
    return -1;

  acquire(&shmtab.lock);
    8000652c:	00020517          	auipc	a0,0x20
    80006530:	c3450513          	addi	a0,a0,-972 # 80026160 <shmtab>
    80006534:	f16fa0ef          	jal	80000c4a <acquire>

  // Check if segment with key already exists
  for (int i = 0; i < NSHM; i++) {
    80006538:	00020617          	auipc	a2,0x20
    8000653c:	c4060613          	addi	a2,a2,-960 # 80026178 <shmtab+0x18>
  acquire(&shmtab.lock);
    80006540:	87b2                	mv	a5,a2
  for (int i = 0; i < NSHM; i++) {
    80006542:	4701                	li	a4,0
    80006544:	4841                	li	a6,16
    80006546:	a839                	j	80006564 <kshmget+0x58>
      if (size <= shmtab.segments[i].size) {
        int id = shmtab.segments[i].shmid;
        release(&shmtab.lock);
        return id;
      } else {
        release(&shmtab.lock);
    80006548:	00020517          	auipc	a0,0x20
    8000654c:	c1850513          	addi	a0,a0,-1000 # 80026160 <shmtab>
    80006550:	f82fa0ef          	jal	80000cd2 <release>
        return -1; // Requested size exceeds existing segment size
    80006554:	54fd                	li	s1,-1
    80006556:	6942                	ld	s2,16(sp)
    80006558:	a865                	j	80006610 <kshmget+0x104>
  for (int i = 0; i < NSHM; i++) {
    8000655a:	2705                	addiw	a4,a4,1
    8000655c:	02878793          	addi	a5,a5,40
    80006560:	03070e63          	beq	a4,a6,8000659c <kshmget+0x90>
    if (shmtab.segments[i].valid && shmtab.segments[i].key == key) {
    80006564:	4394                	lw	a3,0(a5)
    80006566:	daf5                	beqz	a3,8000655a <kshmget+0x4e>
    80006568:	43d4                	lw	a3,4(a5)
    8000656a:	ff2698e3          	bne	a3,s2,8000655a <kshmget+0x4e>
      if (size <= shmtab.segments[i].size) {
    8000656e:	00271793          	slli	a5,a4,0x2
    80006572:	97ba                	add	a5,a5,a4
    80006574:	078e                	slli	a5,a5,0x3
    80006576:	00020697          	auipc	a3,0x20
    8000657a:	bea68693          	addi	a3,a3,-1046 # 80026160 <shmtab>
    8000657e:	97b6                	add	a5,a5,a3
    80006580:	779c                	ld	a5,40(a5)
    80006582:	fc97e3e3          	bltu	a5,s1,80006548 <kshmget+0x3c>
        int id = shmtab.segments[i].shmid;
    80006586:	00271793          	slli	a5,a4,0x2
    8000658a:	97ba                	add	a5,a5,a4
    8000658c:	078e                	slli	a5,a5,0x3
    8000658e:	97b6                	add	a5,a5,a3
    80006590:	5384                	lw	s1,32(a5)
        release(&shmtab.lock);
    80006592:	8536                	mv	a0,a3
    80006594:	f3efa0ef          	jal	80000cd2 <release>
        return id;
    80006598:	6942                	ld	s2,16(sp)
    8000659a:	a89d                	j	80006610 <kshmget+0x104>
    }
  }

  // Find a free slot
  int free_idx = -1;
  for (int i = 0; i < NSHM; i++) {
    8000659c:	4481                	li	s1,0
    8000659e:	4741                	li	a4,16
    if (!shmtab.segments[i].valid) {
    800065a0:	421c                	lw	a5,0(a2)
    800065a2:	cf99                	beqz	a5,800065c0 <kshmget+0xb4>
  for (int i = 0; i < NSHM; i++) {
    800065a4:	2485                	addiw	s1,s1,1
    800065a6:	02860613          	addi	a2,a2,40
    800065aa:	fee49be3          	bne	s1,a4,800065a0 <kshmget+0x94>
      break;
    }
  }

  if (free_idx == -1) {
    release(&shmtab.lock);
    800065ae:	00020517          	auipc	a0,0x20
    800065b2:	bb250513          	addi	a0,a0,-1102 # 80026160 <shmtab>
    800065b6:	f1cfa0ef          	jal	80000cd2 <release>
    return -1; // Shared memory table full
    800065ba:	54fd                	li	s1,-1
    800065bc:	6942                	ld	s2,16(sp)
    800065be:	a889                	j	80006610 <kshmget+0x104>
  if (free_idx == -1) {
    800065c0:	57fd                	li	a5,-1
    800065c2:	fef486e3          	beq	s1,a5,800065ae <kshmget+0xa2>
    800065c6:	e44e                	sd	s3,8(sp)
  }

  // Allocate a physical page frame
  void *frame = kalloc();
    800065c8:	da8fa0ef          	jal	80000b70 <kalloc>
    800065cc:	89aa                	mv	s3,a0
  if (frame == 0) {
    800065ce:	c539                	beqz	a0,8000661c <kshmget+0x110>
    release(&shmtab.lock);
    return -1; // Out of physical memory
  }

  memset(frame, 0, PGSIZE);
    800065d0:	6605                	lui	a2,0x1
    800065d2:	4581                	li	a1,0
    800065d4:	f36fa0ef          	jal	80000d0a <memset>

  shmtab.segments[free_idx].valid = 1;
    800065d8:	00249713          	slli	a4,s1,0x2
    800065dc:	9726                	add	a4,a4,s1
    800065de:	070e                	slli	a4,a4,0x3
    800065e0:	00020797          	auipc	a5,0x20
    800065e4:	b8078793          	addi	a5,a5,-1152 # 80026160 <shmtab>
    800065e8:	97ba                	add	a5,a5,a4
    800065ea:	4705                	li	a4,1
    800065ec:	cf98                	sw	a4,24(a5)
  shmtab.segments[free_idx].key = key;
    800065ee:	0127ae23          	sw	s2,28(a5)
  shmtab.segments[free_idx].shmid = free_idx;
    800065f2:	d384                	sw	s1,32(a5)
  shmtab.segments[free_idx].size = PGSIZE;
    800065f4:	6705                	lui	a4,0x1
    800065f6:	f798                	sd	a4,40(a5)
  shmtab.segments[free_idx].frame = frame;
    800065f8:	0337b823          	sd	s3,48(a5)
  shmtab.segments[free_idx].refcount = 0;
    800065fc:	0207ac23          	sw	zero,56(a5)

  release(&shmtab.lock);
    80006600:	00020517          	auipc	a0,0x20
    80006604:	b6050513          	addi	a0,a0,-1184 # 80026160 <shmtab>
    80006608:	ecafa0ef          	jal	80000cd2 <release>
  return free_idx;
    8000660c:	6942                	ld	s2,16(sp)
    8000660e:	69a2                	ld	s3,8(sp)
}
    80006610:	8526                	mv	a0,s1
    80006612:	70a2                	ld	ra,40(sp)
    80006614:	7402                	ld	s0,32(sp)
    80006616:	64e2                	ld	s1,24(sp)
    80006618:	6145                	addi	sp,sp,48
    8000661a:	8082                	ret
    release(&shmtab.lock);
    8000661c:	00020517          	auipc	a0,0x20
    80006620:	b4450513          	addi	a0,a0,-1212 # 80026160 <shmtab>
    80006624:	eaefa0ef          	jal	80000cd2 <release>
    return -1; // Out of physical memory
    80006628:	54fd                	li	s1,-1
    8000662a:	6942                	ld	s2,16(sp)
    8000662c:	69a2                	ld	s3,8(sp)
    8000662e:	b7cd                	j	80006610 <kshmget+0x104>
    80006630:	6942                	ld	s2,16(sp)
    return -1;
    80006632:	54fd                	li	s1,-1
    80006634:	bff1                	j	80006610 <kshmget+0x104>

0000000080006636 <kshmat>:

uint64
kshmat(int shmid)
{
    80006636:	7179                	addi	sp,sp,-48
    80006638:	f406                	sd	ra,40(sp)
    8000663a:	f022                	sd	s0,32(sp)
    8000663c:	e44e                	sd	s3,8(sp)
    8000663e:	1800                	addi	s0,sp,48
  if (shmid < 0 || shmid >= NSHM)
    80006640:	47bd                	li	a5,15
    return (uint64)-1;
    80006642:	59fd                	li	s3,-1
  if (shmid < 0 || shmid >= NSHM)
    80006644:	04a7eb63          	bltu	a5,a0,8000669a <kshmat+0x64>
    80006648:	ec26                	sd	s1,24(sp)
    8000664a:	e052                	sd	s4,0(sp)
    8000664c:	84aa                	mv	s1,a0

  struct proc *p = myproc();
    8000664e:	b30fb0ef          	jal	8000197e <myproc>
    80006652:	8a2a                	mv	s4,a0
  if (p == 0)
    80006654:	10050663          	beqz	a0,80006760 <kshmat+0x12a>
    80006658:	16850793          	addi	a5,a0,360
    8000665c:	1a850693          	addi	a3,a0,424
    80006660:	a021                	j	80006668 <kshmat+0x32>
    return (uint64)-1;

  // Check if already attached in this process
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006662:	07c1                	addi	a5,a5,16
    80006664:	00d78c63          	beq	a5,a3,8000667c <kshmat+0x46>
    if (p->shm[i].shmid == shmid && p->shm[i].va != 0) {
    80006668:	4398                	lw	a4,0(a5)
    8000666a:	fe971ce3          	bne	a4,s1,80006662 <kshmat+0x2c>
    8000666e:	0087b983          	ld	s3,8(a5)
    80006672:	fe0988e3          	beqz	s3,80006662 <kshmat+0x2c>
    80006676:	64e2                	ld	s1,24(sp)
    80006678:	6a02                	ld	s4,0(sp)
    8000667a:	a005                	j	8000669a <kshmat+0x64>
    8000667c:	e84a                	sd	s2,16(sp)
    8000667e:	170a0793          	addi	a5,s4,368
    }
  }

  // Find a free slot in process attachments
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    80006682:	4901                	li	s2,0
    80006684:	4691                	li	a3,4
    if (p->shm[i].va == 0) {
    80006686:	6398                	ld	a4,0(a5)
    80006688:	cf19                	beqz	a4,800066a6 <kshmat+0x70>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    8000668a:	2905                	addiw	s2,s2,1
    8000668c:	07c1                	addi	a5,a5,16
    8000668e:	fed91ce3          	bne	s2,a3,80006686 <kshmat+0x50>
      break;
    }
  }

  if (proc_slot == -1)
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    80006692:	59fd                	li	s3,-1
    80006694:	64e2                	ld	s1,24(sp)
    80006696:	6942                	ld	s2,16(sp)
    80006698:	6a02                	ld	s4,0(sp)

  release(&shmtab.lock);

  sfence_vma();
  return va;
}
    8000669a:	854e                	mv	a0,s3
    8000669c:	70a2                	ld	ra,40(sp)
    8000669e:	7402                	ld	s0,32(sp)
    800066a0:	69a2                	ld	s3,8(sp)
    800066a2:	6145                	addi	sp,sp,48
    800066a4:	8082                	ret
  if (proc_slot == -1)
    800066a6:	57fd                	li	a5,-1
    800066a8:	0cf90063          	beq	s2,a5,80006768 <kshmat+0x132>
  acquire(&shmtab.lock);
    800066ac:	00020517          	auipc	a0,0x20
    800066b0:	ab450513          	addi	a0,a0,-1356 # 80026160 <shmtab>
    800066b4:	d96fa0ef          	jal	80000c4a <acquire>
  if (!shmtab.segments[shmid].valid || shmtab.segments[shmid].frame == 0) {
    800066b8:	00249793          	slli	a5,s1,0x2
    800066bc:	97a6                	add	a5,a5,s1
    800066be:	078e                	slli	a5,a5,0x3
    800066c0:	00020717          	auipc	a4,0x20
    800066c4:	aa070713          	addi	a4,a4,-1376 # 80026160 <shmtab>
    800066c8:	97ba                	add	a5,a5,a4
    800066ca:	4f9c                	lw	a5,24(a5)
    800066cc:	c7a5                	beqz	a5,80006734 <kshmat+0xfe>
    800066ce:	00249793          	slli	a5,s1,0x2
    800066d2:	97a6                	add	a5,a5,s1
    800066d4:	078e                	slli	a5,a5,0x3
    800066d6:	97ba                	add	a5,a5,a4
    800066d8:	7b94                	ld	a3,48(a5)
    800066da:	cea9                	beqz	a3,80006734 <kshmat+0xfe>
  uint64 va = SHM_BASE + (uint64)proc_slot * PGSIZE;
    800066dc:	040009b7          	lui	s3,0x4000
    800066e0:	39e1                	addiw	s3,s3,-8 # 3fffff8 <_entry-0x7c000008>
    800066e2:	013909bb          	addw	s3,s2,s3
    800066e6:	09b2                	slli	s3,s3,0xc
  if (mappages(p->pagetable, va, PGSIZE, (uint64)seg->frame,
    800066e8:	4759                	li	a4,22
    800066ea:	6605                	lui	a2,0x1
    800066ec:	85ce                	mv	a1,s3
    800066ee:	050a3503          	ld	a0,80(s4)
    800066f2:	98ffa0ef          	jal	80001080 <mappages>
    800066f6:	e931                	bnez	a0,8000674a <kshmat+0x114>
  seg->refcount++;
    800066f8:	00249793          	slli	a5,s1,0x2
    800066fc:	97a6                	add	a5,a5,s1
    800066fe:	078e                	slli	a5,a5,0x3
    80006700:	00020717          	auipc	a4,0x20
    80006704:	a6070713          	addi	a4,a4,-1440 # 80026160 <shmtab>
    80006708:	97ba                	add	a5,a5,a4
    8000670a:	5f98                	lw	a4,56(a5)
    8000670c:	2705                	addiw	a4,a4,1
    8000670e:	df98                	sw	a4,56(a5)
  p->shm[proc_slot].shmid = shmid;
    80006710:	0912                	slli	s2,s2,0x4
    80006712:	9a4a                	add	s4,s4,s2
    80006714:	169a2423          	sw	s1,360(s4)
  p->shm[proc_slot].va = va;
    80006718:	173a3823          	sd	s3,368(s4)
  release(&shmtab.lock);
    8000671c:	00020517          	auipc	a0,0x20
    80006720:	a4450513          	addi	a0,a0,-1468 # 80026160 <shmtab>
    80006724:	daefa0ef          	jal	80000cd2 <release>
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80006728:	12000073          	sfence.vma
  return va;
    8000672c:	64e2                	ld	s1,24(sp)
    8000672e:	6942                	ld	s2,16(sp)
    80006730:	6a02                	ld	s4,0(sp)
    80006732:	b7a5                	j	8000669a <kshmat+0x64>
    release(&shmtab.lock);
    80006734:	00020517          	auipc	a0,0x20
    80006738:	a2c50513          	addi	a0,a0,-1492 # 80026160 <shmtab>
    8000673c:	d96fa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    80006740:	59fd                	li	s3,-1
    80006742:	64e2                	ld	s1,24(sp)
    80006744:	6942                	ld	s2,16(sp)
    80006746:	6a02                	ld	s4,0(sp)
    80006748:	bf89                	j	8000669a <kshmat+0x64>
    release(&shmtab.lock);
    8000674a:	00020517          	auipc	a0,0x20
    8000674e:	a1650513          	addi	a0,a0,-1514 # 80026160 <shmtab>
    80006752:	d80fa0ef          	jal	80000cd2 <release>
    return (uint64)-1;
    80006756:	59fd                	li	s3,-1
    80006758:	64e2                	ld	s1,24(sp)
    8000675a:	6942                	ld	s2,16(sp)
    8000675c:	6a02                	ld	s4,0(sp)
    8000675e:	bf35                	j	8000669a <kshmat+0x64>
    return (uint64)-1;
    80006760:	59fd                	li	s3,-1
    80006762:	64e2                	ld	s1,24(sp)
    80006764:	6a02                	ld	s4,0(sp)
    80006766:	bf15                	j	8000669a <kshmat+0x64>
    return (uint64)-1; // Process reached MAX_SHM_PER_PROC
    80006768:	59fd                	li	s3,-1
    8000676a:	64e2                	ld	s1,24(sp)
    8000676c:	6942                	ld	s2,16(sp)
    8000676e:	6a02                	ld	s4,0(sp)
    80006770:	b72d                	j	8000669a <kshmat+0x64>

0000000080006772 <kshmdt>:

int
kshmdt(uint64 va)
{
  if ((va % PGSIZE) != 0)
    80006772:	03451793          	slli	a5,a0,0x34
    80006776:	0e079f63          	bnez	a5,80006874 <kshmdt+0x102>
{
    8000677a:	7179                	addi	sp,sp,-48
    8000677c:	f406                	sd	ra,40(sp)
    8000677e:	f022                	sd	s0,32(sp)
    80006780:	e84a                	sd	s2,16(sp)
    80006782:	1800                	addi	s0,sp,48
    80006784:	892a                	mv	s2,a0
    return -1; // Must be page aligned

  if (va < SHM_BASE || va >= SHM_BASE + MAX_SHM_PER_PROC * PGSIZE)
    80006786:	ff8007b7          	lui	a5,0xff800
    8000678a:	0785                	addi	a5,a5,1 # ffffffffff800001 <end+0xffffffff7f7d8bb9>
    8000678c:	07be                	slli	a5,a5,0xf
    8000678e:	97aa                	add	a5,a5,a0
    80006790:	6711                	lui	a4,0x4
    80006792:	0ee7f363          	bgeu	a5,a4,80006878 <kshmdt+0x106>
    return -1; // Out of shared memory address range

  struct proc *p = myproc();
    80006796:	9e8fb0ef          	jal	8000197e <myproc>
    8000679a:	872a                	mv	a4,a0
  if (p == 0)
    8000679c:	c165                	beqz	a0,8000687c <kshmdt+0x10a>
    8000679e:	17050793          	addi	a5,a0,368
    return -1;

  // Find the attachment in process table
  int proc_slot = -1;
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800067a2:	4501                	li	a0,0
    800067a4:	4611                	li	a2,4
    if (p->shm[i].va == va) {
    800067a6:	6394                	ld	a3,0(a5)
    800067a8:	01268863          	beq	a3,s2,800067b8 <kshmdt+0x46>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800067ac:	2505                	addiw	a0,a0,1
    800067ae:	07c1                	addi	a5,a5,16
    800067b0:	fec51be3          	bne	a0,a2,800067a6 <kshmdt+0x34>
      break;
    }
  }

  if (proc_slot == -1)
    return -1; // Virtual address not attached
    800067b4:	557d                	li	a0,-1
    800067b6:	a8bd                	j	80006834 <kshmdt+0xc2>
  if (proc_slot == -1)
    800067b8:	57fd                	li	a5,-1
    800067ba:	06f50d63          	beq	a0,a5,80006834 <kshmdt+0xc2>
    800067be:	ec26                	sd	s1,24(sp)
    800067c0:	e44e                	sd	s3,8(sp)

  int shmid = p->shm[proc_slot].shmid;
    800067c2:	00451493          	slli	s1,a0,0x4
    800067c6:	94ba                	add	s1,s1,a4
    800067c8:	1684a983          	lw	s3,360(s1)
  if (shmid < 0 || shmid >= NSHM)
    800067cc:	47bd                	li	a5,15
    800067ce:	0b37e963          	bltu	a5,s3,80006880 <kshmdt+0x10e>
    return -1;

  // Unmap the page from the process page table
  // Pass do_free = 0 so uvmunmap does NOT call kfree on the shared physical frame
  uvmunmap(p->pagetable, va, 1, 0);
    800067d2:	4681                	li	a3,0
    800067d4:	4605                	li	a2,1
    800067d6:	85ca                	mv	a1,s2
    800067d8:	6b28                	ld	a0,80(a4)
    800067da:	a85fa0ef          	jal	8000125e <uvmunmap>
    800067de:	12000073          	sfence.vma
  sfence_vma();

  p->shm[proc_slot].shmid = -1;
    800067e2:	57fd                	li	a5,-1
    800067e4:	16f4a423          	sw	a5,360(s1)
  p->shm[proc_slot].va = 0;
    800067e8:	1604b823          	sd	zero,368(s1)

  acquire(&shmtab.lock);
    800067ec:	00020517          	auipc	a0,0x20
    800067f0:	97450513          	addi	a0,a0,-1676 # 80026160 <shmtab>
    800067f4:	c56fa0ef          	jal	80000c4a <acquire>

  struct shm_segment *seg = &shmtab.segments[shmid];
  if (seg->valid) {
    800067f8:	00299793          	slli	a5,s3,0x2
    800067fc:	97ce                	add	a5,a5,s3
    800067fe:	078e                	slli	a5,a5,0x3
    80006800:	00020717          	auipc	a4,0x20
    80006804:	96070713          	addi	a4,a4,-1696 # 80026160 <shmtab>
    80006808:	97ba                	add	a5,a5,a4
    8000680a:	4f9c                	lw	a5,24(a5)
    8000680c:	cb99                	beqz	a5,80006822 <kshmdt+0xb0>
    seg->refcount--;
    8000680e:	00299793          	slli	a5,s3,0x2
    80006812:	97ce                	add	a5,a5,s3
    80006814:	078e                	slli	a5,a5,0x3
    80006816:	973e                	add	a4,a4,a5
    80006818:	5f1c                	lw	a5,56(a4)
    8000681a:	37fd                	addiw	a5,a5,-1
    8000681c:	df1c                	sw	a5,56(a4)
    if (seg->refcount <= 0) {
    8000681e:	02f05063          	blez	a5,8000683e <kshmdt+0xcc>
      if (frame)
        kfree(frame);
    }
  }

  release(&shmtab.lock);
    80006822:	00020517          	auipc	a0,0x20
    80006826:	93e50513          	addi	a0,a0,-1730 # 80026160 <shmtab>
    8000682a:	ca8fa0ef          	jal	80000cd2 <release>
  return 0;
    8000682e:	4501                	li	a0,0
    80006830:	64e2                	ld	s1,24(sp)
    80006832:	69a2                	ld	s3,8(sp)
}
    80006834:	70a2                	ld	ra,40(sp)
    80006836:	7402                	ld	s0,32(sp)
    80006838:	6942                	ld	s2,16(sp)
    8000683a:	6145                	addi	sp,sp,48
    8000683c:	8082                	ret
      void *frame = seg->frame;
    8000683e:	00020697          	auipc	a3,0x20
    80006842:	92268693          	addi	a3,a3,-1758 # 80026160 <shmtab>
    80006846:	00299713          	slli	a4,s3,0x2
    8000684a:	013707b3          	add	a5,a4,s3
    8000684e:	078e                	slli	a5,a5,0x3
    80006850:	97b6                	add	a5,a5,a3
    80006852:	7b88                	ld	a0,48(a5)
      seg->valid = 0;
    80006854:	0007ac23          	sw	zero,24(a5)
      seg->key = 0;
    80006858:	0007ae23          	sw	zero,28(a5)
      seg->shmid = shmid;
    8000685c:	0337a023          	sw	s3,32(a5)
      seg->size = 0;
    80006860:	0207b423          	sd	zero,40(a5)
      seg->frame = 0;
    80006864:	0207b823          	sd	zero,48(a5)
      seg->refcount = 0;
    80006868:	0207ac23          	sw	zero,56(a5)
      if (frame)
    8000686c:	d95d                	beqz	a0,80006822 <kshmdt+0xb0>
        kfree(frame);
    8000686e:	a1afa0ef          	jal	80000a88 <kfree>
    80006872:	bf45                	j	80006822 <kshmdt+0xb0>
    return -1; // Must be page aligned
    80006874:	557d                	li	a0,-1
}
    80006876:	8082                	ret
    return -1; // Out of shared memory address range
    80006878:	557d                	li	a0,-1
    8000687a:	bf6d                	j	80006834 <kshmdt+0xc2>
    return -1;
    8000687c:	557d                	li	a0,-1
    8000687e:	bf5d                	j	80006834 <kshmdt+0xc2>
    return -1;
    80006880:	557d                	li	a0,-1
    80006882:	64e2                	ld	s1,24(sp)
    80006884:	69a2                	ld	s3,8(sp)
    80006886:	b77d                	j	80006834 <kshmdt+0xc2>

0000000080006888 <kshm_exit>:

void
kshm_exit(struct proc *p)
{
  if (p == 0)
    80006888:	c175                	beqz	a0,8000696c <kshm_exit+0xe4>
{
    8000688a:	715d                	addi	sp,sp,-80
    8000688c:	e486                	sd	ra,72(sp)
    8000688e:	e0a2                	sd	s0,64(sp)
    80006890:	fc26                	sd	s1,56(sp)
    80006892:	f84a                	sd	s2,48(sp)
    80006894:	f44e                	sd	s3,40(sp)
    80006896:	f052                	sd	s4,32(sp)
    80006898:	ec56                	sd	s5,24(sp)
    8000689a:	e85a                	sd	s6,16(sp)
    8000689c:	e45e                	sd	s7,8(sp)
    8000689e:	0880                	addi	s0,sp,80
    800068a0:	892a                	mv	s2,a0
    800068a2:	16850493          	addi	s1,a0,360
    800068a6:	1a850a93          	addi	s5,a0,424
      if (p->pagetable) {
        uvmunmap(p->pagetable, va, 1, 0);
        sfence_vma();
      }

      p->shm[i].shmid = -1;
    800068aa:	5bfd                	li	s7,-1
      p->shm[i].va = 0;

      if (shmid >= 0 && shmid < NSHM) {
    800068ac:	4b3d                	li	s6,15
    800068ae:	a811                	j	800068c2 <kshm_exit+0x3a>
      p->shm[i].shmid = -1;
    800068b0:	0179a023          	sw	s7,0(s3)
      p->shm[i].va = 0;
    800068b4:	0009b423          	sd	zero,8(s3)
      if (shmid >= 0 && shmid < NSHM) {
    800068b8:	034b7463          	bgeu	s6,s4,800068e0 <kshm_exit+0x58>
  for (int i = 0; i < MAX_SHM_PER_PROC; i++) {
    800068bc:	04c1                	addi	s1,s1,16
    800068be:	09548c63          	beq	s1,s5,80006956 <kshm_exit+0xce>
    if (p->shm[i].va != 0) {
    800068c2:	89a6                	mv	s3,s1
    800068c4:	648c                	ld	a1,8(s1)
    800068c6:	d9fd                	beqz	a1,800068bc <kshm_exit+0x34>
      int shmid = p->shm[i].shmid;
    800068c8:	0004aa03          	lw	s4,0(s1)
      if (p->pagetable) {
    800068cc:	05093503          	ld	a0,80(s2)
    800068d0:	d165                	beqz	a0,800068b0 <kshm_exit+0x28>
        uvmunmap(p->pagetable, va, 1, 0);
    800068d2:	4681                	li	a3,0
    800068d4:	4605                	li	a2,1
    800068d6:	989fa0ef          	jal	8000125e <uvmunmap>
    800068da:	12000073          	sfence.vma
}
    800068de:	bfc9                	j	800068b0 <kshm_exit+0x28>
        acquire(&shmtab.lock);
    800068e0:	00020517          	auipc	a0,0x20
    800068e4:	88050513          	addi	a0,a0,-1920 # 80026160 <shmtab>
    800068e8:	b62fa0ef          	jal	80000c4a <acquire>
        struct shm_segment *seg = &shmtab.segments[shmid];
        if (seg->valid) {
    800068ec:	002a1793          	slli	a5,s4,0x2
    800068f0:	97d2                	add	a5,a5,s4
    800068f2:	078e                	slli	a5,a5,0x3
    800068f4:	00020717          	auipc	a4,0x20
    800068f8:	86c70713          	addi	a4,a4,-1940 # 80026160 <shmtab>
    800068fc:	97ba                	add	a5,a5,a4
    800068fe:	4f9c                	lw	a5,24(a5)
    80006900:	cb99                	beqz	a5,80006916 <kshm_exit+0x8e>
          seg->refcount--;
    80006902:	002a1793          	slli	a5,s4,0x2
    80006906:	97d2                	add	a5,a5,s4
    80006908:	078e                	slli	a5,a5,0x3
    8000690a:	973e                	add	a4,a4,a5
    8000690c:	5f1c                	lw	a5,56(a4)
    8000690e:	37fd                	addiw	a5,a5,-1
    80006910:	df1c                	sw	a5,56(a4)
          if (seg->refcount <= 0) {
    80006912:	00f05963          	blez	a5,80006924 <kshm_exit+0x9c>
            seg->refcount = 0;
            if (frame)
              kfree(frame);
          }
        }
        release(&shmtab.lock);
    80006916:	00020517          	auipc	a0,0x20
    8000691a:	84a50513          	addi	a0,a0,-1974 # 80026160 <shmtab>
    8000691e:	bb4fa0ef          	jal	80000cd2 <release>
    80006922:	bf69                	j	800068bc <kshm_exit+0x34>
            void *frame = seg->frame;
    80006924:	00020697          	auipc	a3,0x20
    80006928:	83c68693          	addi	a3,a3,-1988 # 80026160 <shmtab>
    8000692c:	002a1713          	slli	a4,s4,0x2
    80006930:	014707b3          	add	a5,a4,s4
    80006934:	078e                	slli	a5,a5,0x3
    80006936:	97b6                	add	a5,a5,a3
    80006938:	7b88                	ld	a0,48(a5)
            seg->valid = 0;
    8000693a:	0007ac23          	sw	zero,24(a5)
            seg->key = 0;
    8000693e:	0007ae23          	sw	zero,28(a5)
            seg->size = 0;
    80006942:	0207b423          	sd	zero,40(a5)
            seg->frame = 0;
    80006946:	0207b823          	sd	zero,48(a5)
            seg->refcount = 0;
    8000694a:	0207ac23          	sw	zero,56(a5)
            if (frame)
    8000694e:	d561                	beqz	a0,80006916 <kshm_exit+0x8e>
              kfree(frame);
    80006950:	938fa0ef          	jal	80000a88 <kfree>
    80006954:	b7c9                	j	80006916 <kshm_exit+0x8e>
      }
    }
  }
}
    80006956:	60a6                	ld	ra,72(sp)
    80006958:	6406                	ld	s0,64(sp)
    8000695a:	74e2                	ld	s1,56(sp)
    8000695c:	7942                	ld	s2,48(sp)
    8000695e:	79a2                	ld	s3,40(sp)
    80006960:	7a02                	ld	s4,32(sp)
    80006962:	6ae2                	ld	s5,24(sp)
    80006964:	6b42                	ld	s6,16(sp)
    80006966:	6ba2                	ld	s7,8(sp)
    80006968:	6161                	addi	sp,sp,80
    8000696a:	8082                	ret
    8000696c:	8082                	ret

000000008000696e <klog_init>:

extern volatile int panicking;

void
klog_init(void)
{
    8000696e:	1141                	addi	sp,sp,-16
    80006970:	e406                	sd	ra,8(sp)
    80006972:	e022                	sd	s0,0(sp)
    80006974:	0800                	addi	s0,sp,16
  initlock(&klog_buf.lock, "klog");
    80006976:	00002597          	auipc	a1,0x2
    8000697a:	dca58593          	addi	a1,a1,-566 # 80008740 <etext+0x740>
    8000697e:	00020517          	auipc	a0,0x20
    80006982:	29250513          	addi	a0,a0,658 # 80026c10 <klog_buf>
    80006986:	a44fa0ef          	jal	80000bca <initlock>
  initlock(&klog_copy_lock, "klog_copy");
    8000698a:	00002597          	auipc	a1,0x2
    8000698e:	dbe58593          	addi	a1,a1,-578 # 80008748 <etext+0x748>
    80006992:	00020517          	auipc	a0,0x20
    80006996:	a6650513          	addi	a0,a0,-1434 # 800263f8 <klog_copy_lock>
    8000699a:	a30fa0ef          	jal	80000bca <initlock>
  klog_buf.head = 0;
    8000699e:	00021797          	auipc	a5,0x21
    800069a2:	a807a523          	sw	zero,-1398(a5) # 80027428 <klog_buf+0x818>
  for (int i = 0; i < KLOG_SIZE; i++)
    800069a6:	00020797          	auipc	a5,0x20
    800069aa:	28278793          	addi	a5,a5,642 # 80026c28 <klog_buf+0x18>
    800069ae:	00021717          	auipc	a4,0x21
    800069b2:	a7a70713          	addi	a4,a4,-1414 # 80027428 <klog_buf+0x818>
    klog_buf.buf[i] = 0;
    800069b6:	00078023          	sb	zero,0(a5)
  for (int i = 0; i < KLOG_SIZE; i++)
    800069ba:	0785                	addi	a5,a5,1
    800069bc:	fee79de3          	bne	a5,a4,800069b6 <klog_init+0x48>
}
    800069c0:	60a2                	ld	ra,8(sp)
    800069c2:	6402                	ld	s0,0(sp)
    800069c4:	0141                	addi	sp,sp,16
    800069c6:	8082                	ret

00000000800069c8 <klog_putc>:

void
klog_putc(char c)
{
    800069c8:	1101                	addi	sp,sp,-32
    800069ca:	ec06                	sd	ra,24(sp)
    800069cc:	e822                	sd	s0,16(sp)
    800069ce:	e426                	sd	s1,8(sp)
    800069d0:	1000                	addi	s0,sp,32
    800069d2:	84aa                	mv	s1,a0
  int need_lock = (panicking == 0);
    800069d4:	00005797          	auipc	a5,0x5
    800069d8:	2207a783          	lw	a5,544(a5) # 8000bbf4 <panicking>

  if (need_lock)
    800069dc:	cb85                	beqz	a5,80006a0c <klog_putc+0x44>
    acquire(&klog_buf.lock);

  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    800069de:	00021697          	auipc	a3,0x21
    800069e2:	23268693          	addi	a3,a3,562 # 80027c10 <end+0x7c8>
    800069e6:	8186a783          	lw	a5,-2024(a3)
    800069ea:	7ff7f613          	andi	a2,a5,2047
    800069ee:	00020717          	auipc	a4,0x20
    800069f2:	22270713          	addi	a4,a4,546 # 80026c10 <klog_buf>
    800069f6:	9732                	add	a4,a4,a2
    800069f8:	00a70c23          	sb	a0,24(a4)
  klog_buf.head++;
    800069fc:	2785                	addiw	a5,a5,1
    800069fe:	80f6ac23          	sw	a5,-2024(a3)

  if (need_lock)
    release(&klog_buf.lock);
}
    80006a02:	60e2                	ld	ra,24(sp)
    80006a04:	6442                	ld	s0,16(sp)
    80006a06:	64a2                	ld	s1,8(sp)
    80006a08:	6105                	addi	sp,sp,32
    80006a0a:	8082                	ret
    acquire(&klog_buf.lock);
    80006a0c:	00020517          	auipc	a0,0x20
    80006a10:	20450513          	addi	a0,a0,516 # 80026c10 <klog_buf>
    80006a14:	a36fa0ef          	jal	80000c4a <acquire>
  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
    80006a18:	00021697          	auipc	a3,0x21
    80006a1c:	1f868693          	addi	a3,a3,504 # 80027c10 <end+0x7c8>
    80006a20:	8186a783          	lw	a5,-2024(a3)
    80006a24:	7ff7f613          	andi	a2,a5,2047
    80006a28:	00020717          	auipc	a4,0x20
    80006a2c:	1e870713          	addi	a4,a4,488 # 80026c10 <klog_buf>
    80006a30:	9732                	add	a4,a4,a2
    80006a32:	00970c23          	sb	s1,24(a4)
  klog_buf.head++;
    80006a36:	2785                	addiw	a5,a5,1
    80006a38:	80f6ac23          	sw	a5,-2024(a3)
    release(&klog_buf.lock);
    80006a3c:	00020517          	auipc	a0,0x20
    80006a40:	1d450513          	addi	a0,a0,468 # 80026c10 <klog_buf>
    80006a44:	a8efa0ef          	jal	80000cd2 <release>
}
    80006a48:	bf6d                	j	80006a02 <klog_putc+0x3a>

0000000080006a4a <klog_read>:

int
klog_read(char *dst, int max_bytes)
{
  if (dst == 0 || max_bytes <= 0)
    80006a4a:	c15d                	beqz	a0,80006af0 <klog_read+0xa6>
{
    80006a4c:	1101                	addi	sp,sp,-32
    80006a4e:	ec06                	sd	ra,24(sp)
    80006a50:	e822                	sd	s0,16(sp)
    80006a52:	e426                	sd	s1,8(sp)
    80006a54:	e04a                	sd	s2,0(sp)
    80006a56:	1000                	addi	s0,sp,32
    80006a58:	84aa                	mv	s1,a0
    80006a5a:	892e                	mv	s2,a1
  if (dst == 0 || max_bytes <= 0)
    80006a5c:	08b05863          	blez	a1,80006aec <klog_read+0xa2>
    return -1;

  acquire(&klog_buf.lock);
    80006a60:	00020517          	auipc	a0,0x20
    80006a64:	1b050513          	addi	a0,a0,432 # 80026c10 <klog_buf>
    80006a68:	9e2fa0ef          	jal	80000c4a <acquire>

  uint total = klog_buf.head;
    80006a6c:	00021697          	auipc	a3,0x21
    80006a70:	9bc6a683          	lw	a3,-1604(a3) # 80027428 <klog_buf+0x818>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;

  if (available == 0) {
    80006a74:	c6a5                	beqz	a3,80006adc <klog_read+0x92>
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;
    80006a76:	87b6                	mv	a5,a3
    80006a78:	6705                	lui	a4,0x1
    80006a7a:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80006a7e:	00d77563          	bgeu	a4,a3,80006a88 <klog_read+0x3e>
    80006a82:	6785                	lui	a5,0x1
    80006a84:	8007879b          	addiw	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    release(&klog_buf.lock);
    return 0;
  }

  uint n = (available < (uint)max_bytes) ? available : (uint)max_bytes;
    80006a88:	863e                	mv	a2,a5
    80006a8a:	2781                	sext.w	a5,a5
    80006a8c:	00f97363          	bgeu	s2,a5,80006a92 <klog_read+0x48>
    80006a90:	864a                	mv	a2,s2
    80006a92:	0006091b          	sext.w	s2,a2
  uint start = total - n;
    80006a96:	9e91                	subw	a3,a3,a2

  for (uint i = 0; i < n; i++) {
    80006a98:	1602                	slli	a2,a2,0x20
    80006a9a:	9201                	srli	a2,a2,0x20
    80006a9c:	9626                	add	a2,a2,s1
  uint start = total - n;
    80006a9e:	8726                	mv	a4,s1
    dst[i] = klog_buf.buf[(start + i) % KLOG_SIZE];
    80006aa0:	00020597          	auipc	a1,0x20
    80006aa4:	17058593          	addi	a1,a1,368 # 80026c10 <klog_buf>
    80006aa8:	9e85                	subw	a3,a3,s1
    80006aaa:	00e687bb          	addw	a5,a3,a4
    80006aae:	7ff7f793          	andi	a5,a5,2047
    80006ab2:	97ae                	add	a5,a5,a1
    80006ab4:	0187c783          	lbu	a5,24(a5)
    80006ab8:	00f70023          	sb	a5,0(a4)
  for (uint i = 0; i < n; i++) {
    80006abc:	0705                	addi	a4,a4,1
    80006abe:	fec716e3          	bne	a4,a2,80006aaa <klog_read+0x60>
  }

  release(&klog_buf.lock);
    80006ac2:	00020517          	auipc	a0,0x20
    80006ac6:	14e50513          	addi	a0,a0,334 # 80026c10 <klog_buf>
    80006aca:	a08fa0ef          	jal	80000cd2 <release>
  return n;
    80006ace:	854a                	mv	a0,s2
}
    80006ad0:	60e2                	ld	ra,24(sp)
    80006ad2:	6442                	ld	s0,16(sp)
    80006ad4:	64a2                	ld	s1,8(sp)
    80006ad6:	6902                	ld	s2,0(sp)
    80006ad8:	6105                	addi	sp,sp,32
    80006ada:	8082                	ret
    release(&klog_buf.lock);
    80006adc:	00020517          	auipc	a0,0x20
    80006ae0:	13450513          	addi	a0,a0,308 # 80026c10 <klog_buf>
    80006ae4:	9eefa0ef          	jal	80000cd2 <release>
    return 0;
    80006ae8:	4501                	li	a0,0
    80006aea:	b7dd                	j	80006ad0 <klog_read+0x86>
    return -1;
    80006aec:	557d                	li	a0,-1
    80006aee:	b7cd                	j	80006ad0 <klog_read+0x86>
    80006af0:	557d                	li	a0,-1
}
    80006af2:	8082                	ret

0000000080006af4 <klog_to_user>:

int
klog_to_user(uint64 ubuf, int max_bytes)
{
    80006af4:	1101                	addi	sp,sp,-32
    80006af6:	ec06                	sd	ra,24(sp)
    80006af8:	e822                	sd	s0,16(sp)
    80006afa:	e426                	sd	s1,8(sp)
    80006afc:	1000                	addi	s0,sp,32
  if (ubuf == 0 || ubuf >= MAXVA || max_bytes <= 0)
    80006afe:	fff50713          	addi	a4,a0,-1
    80006b02:	57fd                	li	a5,-1
    80006b04:	83e9                	srli	a5,a5,0x1a
    80006b06:	08f77d63          	bgeu	a4,a5,80006ba0 <klog_to_user+0xac>
    80006b0a:	e04a                	sd	s2,0(sp)
    80006b0c:	892a                	mv	s2,a0
    80006b0e:	84ae                	mv	s1,a1
    80006b10:	08b05763          	blez	a1,80006b9e <klog_to_user+0xaa>
    return -1;

  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;

  acquire(&klog_copy_lock);
    80006b14:	00020517          	auipc	a0,0x20
    80006b18:	8e450513          	addi	a0,a0,-1820 # 800263f8 <klog_copy_lock>
    80006b1c:	92efa0ef          	jal	80000c4a <acquire>
  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;
    80006b20:	85a6                	mv	a1,s1
    80006b22:	6785                	lui	a5,0x1
    80006b24:	80078793          	addi	a5,a5,-2048 # 800 <_entry-0x7ffff800>
    80006b28:	0097d563          	bge	a5,s1,80006b32 <klog_to_user+0x3e>
    80006b2c:	6585                	lui	a1,0x1
    80006b2e:	8005859b          	addiw	a1,a1,-2048 # 800 <_entry-0x7ffff800>
  int n = klog_read(klog_copy_buf, req);
    80006b32:	2581                	sext.w	a1,a1
    80006b34:	00020517          	auipc	a0,0x20
    80006b38:	8dc50513          	addi	a0,a0,-1828 # 80026410 <klog_copy_buf>
    80006b3c:	f0fff0ef          	jal	80006a4a <klog_read>
    80006b40:	84aa                	mv	s1,a0
  if (n < 0) {
    80006b42:	02054c63          	bltz	a0,80006b7a <klog_to_user+0x86>
    release(&klog_copy_lock);
    return -1;
  }

  if (n > 0) {
    80006b46:	00a05d63          	blez	a0,80006b60 <klog_to_user+0x6c>
    if (either_copyout(1, ubuf, klog_copy_buf, n) < 0) {
    80006b4a:	86aa                	mv	a3,a0
    80006b4c:	00020617          	auipc	a2,0x20
    80006b50:	8c460613          	addi	a2,a2,-1852 # 80026410 <klog_copy_buf>
    80006b54:	85ca                	mv	a1,s2
    80006b56:	4505                	li	a0,1
    80006b58:	84bfb0ef          	jal	800023a2 <either_copyout>
    80006b5c:	02054863          	bltz	a0,80006b8c <klog_to_user+0x98>
      release(&klog_copy_lock);
      return -1;
    }
  }

  release(&klog_copy_lock);
    80006b60:	00020517          	auipc	a0,0x20
    80006b64:	89850513          	addi	a0,a0,-1896 # 800263f8 <klog_copy_lock>
    80006b68:	96afa0ef          	jal	80000cd2 <release>
  return n;
    80006b6c:	6902                	ld	s2,0(sp)
}
    80006b6e:	8526                	mv	a0,s1
    80006b70:	60e2                	ld	ra,24(sp)
    80006b72:	6442                	ld	s0,16(sp)
    80006b74:	64a2                	ld	s1,8(sp)
    80006b76:	6105                	addi	sp,sp,32
    80006b78:	8082                	ret
    release(&klog_copy_lock);
    80006b7a:	00020517          	auipc	a0,0x20
    80006b7e:	87e50513          	addi	a0,a0,-1922 # 800263f8 <klog_copy_lock>
    80006b82:	950fa0ef          	jal	80000cd2 <release>
    return -1;
    80006b86:	54fd                	li	s1,-1
    80006b88:	6902                	ld	s2,0(sp)
    80006b8a:	b7d5                	j	80006b6e <klog_to_user+0x7a>
      release(&klog_copy_lock);
    80006b8c:	00020517          	auipc	a0,0x20
    80006b90:	86c50513          	addi	a0,a0,-1940 # 800263f8 <klog_copy_lock>
    80006b94:	93efa0ef          	jal	80000cd2 <release>
      return -1;
    80006b98:	54fd                	li	s1,-1
    80006b9a:	6902                	ld	s2,0(sp)
    80006b9c:	bfc9                	j	80006b6e <klog_to_user+0x7a>
    80006b9e:	6902                	ld	s2,0(sp)
    return -1;
    80006ba0:	54fd                	li	s1,-1
    80006ba2:	b7f1                	j	80006b6e <klog_to_user+0x7a>

0000000080006ba4 <epoch_to_rtc>:
}

// Convert Unix epoch seconds (since 1970-01-01 00:00:00 UTC) into struct rtc_time.
void
epoch_to_rtc(uint64 epoch_sec, struct rtc_time *t)
{
    80006ba4:	1141                	addi	sp,sp,-16
    80006ba6:	e406                	sd	ra,8(sp)
    80006ba8:	e022                	sd	s0,0(sp)
    80006baa:	0800                	addi	s0,sp,16
  uint64 total_minutes = epoch_sec / 60ULL;
    80006bac:	88889737          	lui	a4,0x88889
    80006bb0:	88970713          	addi	a4,a4,-1911 # ffffffff88888889 <end+0xffffffff08861441>
    80006bb4:	02071793          	slli	a5,a4,0x20
    80006bb8:	97ba                	add	a5,a5,a4
    80006bba:	02f53733          	mulhu	a4,a0,a5
    80006bbe:	8315                	srli	a4,a4,0x5
  t->second = (int)(epoch_sec % 60ULL);
    80006bc0:	00471693          	slli	a3,a4,0x4
    80006bc4:	8e99                	sub	a3,a3,a4
    80006bc6:	068a                	slli	a3,a3,0x2
    80006bc8:	8d15                	sub	a0,a0,a3
    80006bca:	c9c8                	sw	a0,20(a1)

  uint64 total_hours = total_minutes / 60ULL;
    80006bcc:	02f737b3          	mulhu	a5,a4,a5
    80006bd0:	8395                	srli	a5,a5,0x5
  t->minute = (int)(total_minutes % 60ULL);
    80006bd2:	00479693          	slli	a3,a5,0x4
    80006bd6:	8e9d                	sub	a3,a3,a5
    80006bd8:	068a                	slli	a3,a3,0x2
    80006bda:	8f15                	sub	a4,a4,a3
    80006bdc:	c998                	sw	a4,16(a1)

  uint64 days = total_hours / 24ULL;
    80006bde:	aaaab737          	lui	a4,0xaaaab
    80006be2:	aab70713          	addi	a4,a4,-1365 # ffffffffaaaaaaab <end+0xffffffff2aa83663>
    80006be6:	02071693          	slli	a3,a4,0x20
    80006bea:	96ba                	add	a3,a3,a4
    80006bec:	02d7b6b3          	mulhu	a3,a5,a3
    80006bf0:	8291                	srli	a3,a3,0x4
  t->hour = (int)(total_hours % 24ULL);
    80006bf2:	00169713          	slli	a4,a3,0x1
    80006bf6:	9736                	add	a4,a4,a3
    80006bf8:	070e                	slli	a4,a4,0x3
    80006bfa:	8f99                	sub	a5,a5,a4
    80006bfc:	c5dc                	sw	a5,12(a1)

  int year = 1970;
    80006bfe:	7b200713          	li	a4,1970
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006c02:	51eb8837          	lui	a6,0x51eb8
    80006c06:	51f80813          	addi	a6,a6,1311 # 51eb851f <_entry-0x2e147ae1>
    80006c0a:	19000893          	li	a7,400
    80006c0e:	06400e13          	li	t3,100
    80006c12:	4305                	li	t1,1
    80006c14:	a01d                	j	80006c3a <epoch_to_rtc+0x96>
    80006c16:	030707b3          	mul	a5,a4,a6
    80006c1a:	979d                	srai	a5,a5,0x27
    80006c1c:	41f7561b          	sraiw	a2,a4,0x1f
    80006c20:	9f91                	subw	a5,a5,a2
    80006c22:	02f887bb          	mulw	a5,a7,a5
    80006c26:	40f707bb          	subw	a5,a4,a5
    80006c2a:	0017b793          	seqz	a5,a5
  for (;;) {
    uint64 ydays = is_leap_year(year) ? 366ULL : 365ULL;
    80006c2e:	16d7879b          	addiw	a5,a5,365
    if (days < ydays)
    80006c32:	02f6e463          	bltu	a3,a5,80006c5a <epoch_to_rtc+0xb6>
      break;
    days -= ydays;
    80006c36:	8e9d                	sub	a3,a3,a5
    year++;
    80006c38:	2705                	addiw	a4,a4,1
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006c3a:	00377513          	andi	a0,a4,3
    80006c3e:	fd61                	bnez	a0,80006c16 <epoch_to_rtc+0x72>
    80006c40:	03070633          	mul	a2,a4,a6
    80006c44:	9615                	srai	a2,a2,0x25
    80006c46:	41f7579b          	sraiw	a5,a4,0x1f
    80006c4a:	9e1d                	subw	a2,a2,a5
    80006c4c:	02ce063b          	mulw	a2,t3,a2
    80006c50:	40c7063b          	subw	a2,a4,a2
    80006c54:	879a                	mv	a5,t1
    80006c56:	fe61                	bnez	a2,80006c2e <epoch_to_rtc+0x8a>
    80006c58:	bf7d                	j	80006c16 <epoch_to_rtc+0x72>
  }
  t->year = year;
    80006c5a:	c198                	sw	a4,0(a1)
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006c5c:	51eb87b7          	lui	a5,0x51eb8
    80006c60:	51f78793          	addi	a5,a5,1311 # 51eb851f <_entry-0x2e147ae1>
    80006c64:	02f707b3          	mul	a5,a4,a5
    80006c68:	4257d613          	srai	a2,a5,0x25
    80006c6c:	41f7581b          	sraiw	a6,a4,0x1f
    80006c70:	4106063b          	subw	a2,a2,a6
    80006c74:	06400e13          	li	t3,100
    80006c78:	02ce0e3b          	mulw	t3,t3,a2
    80006c7c:	41c70e3b          	subw	t3,a4,t3
    80006c80:	979d                	srai	a5,a5,0x27
    80006c82:	410787bb          	subw	a5,a5,a6
    80006c86:	19000613          	li	a2,400
    80006c8a:	02f607bb          	mulw	a5,a2,a5
    80006c8e:	9f1d                	subw	a4,a4,a5
    80006c90:	00002617          	auipc	a2,0x2
    80006c94:	c7060613          	addi	a2,a2,-912 # 80008900 <mdays.1>

  int mon = 0;
    80006c98:	4781                	li	a5,0
  if (month_idx == 1 && is_leap_year(year))
    80006c9a:	4885                	li	a7,1
  while (mon < 11) {
    80006c9c:	432d                	li	t1,11
    80006c9e:	a821                	j	80006cb6 <epoch_to_rtc+0x112>
  if (month_idx == 1 && is_leap_year(year))
    80006ca0:	c305                	beqz	a4,80006cc0 <epoch_to_rtc+0x11c>
    uint64 md = (uint64)month_days(year, mon);
    80006ca2:	00062803          	lw	a6,0(a2)
    if (days < md)
    80006ca6:	0306e463          	bltu	a3,a6,80006cce <epoch_to_rtc+0x12a>
      break;
    days -= md;
    80006caa:	410686b3          	sub	a3,a3,a6
    mon++;
    80006cae:	2785                	addiw	a5,a5,1
  while (mon < 11) {
    80006cb0:	00678f63          	beq	a5,t1,80006cce <epoch_to_rtc+0x12a>
    80006cb4:	0611                	addi	a2,a2,4
  if (month_idx == 1 && is_leap_year(year))
    80006cb6:	ff1796e3          	bne	a5,a7,80006ca2 <epoch_to_rtc+0xfe>
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    80006cba:	f17d                	bnez	a0,80006ca0 <epoch_to_rtc+0xfc>
    80006cbc:	fe0e02e3          	beqz	t3,80006ca0 <epoch_to_rtc+0xfc>
    if (days < md)
    80006cc0:	4871                	li	a6,28
    80006cc2:	00d87663          	bgeu	a6,a3,80006cce <epoch_to_rtc+0x12a>
    days -= md;
    80006cc6:	168d                	addi	a3,a3,-29
    mon++;
    80006cc8:	2785                	addiw	a5,a5,1
  while (mon < 11) {
    80006cca:	0611                	addi	a2,a2,4
    80006ccc:	b7ed                	j	80006cb6 <epoch_to_rtc+0x112>
  }
  t->month = mon + 1;
    80006cce:	2785                	addiw	a5,a5,1
    80006cd0:	c1dc                	sw	a5,4(a1)
  t->day = (int)days + 1;
    80006cd2:	2685                	addiw	a3,a3,1
    80006cd4:	c594                	sw	a3,8(a1)
}
    80006cd6:	60a2                	ld	ra,8(sp)
    80006cd8:	6402                	ld	s0,0(sp)
    80006cda:	0141                	addi	sp,sp,16
    80006cdc:	8082                	ret

0000000080006cde <rtc_init>:
  }
}

void
rtc_init(void)
{
    80006cde:	715d                	addi	sp,sp,-80
    80006ce0:	e486                	sd	ra,72(sp)
    80006ce2:	e0a2                	sd	s0,64(sp)
    80006ce4:	fc26                	sd	s1,56(sp)
    80006ce6:	f84a                	sd	s2,48(sp)
    80006ce8:	f44e                	sd	s3,40(sp)
    80006cea:	0880                	addi	s0,sp,80
  initlock(&rtc_lock, "rtc");
    80006cec:	00002597          	auipc	a1,0x2
    80006cf0:	a6c58593          	addi	a1,a1,-1428 # 80008758 <etext+0x758>
    80006cf4:	00020517          	auipc	a0,0x20
    80006cf8:	73c50513          	addi	a0,a0,1852 # 80027430 <rtc_lock>
    80006cfc:	ecff90ef          	jal	80000bca <initlock>
  for (int i = 0; i < (int)(sizeof(vectors) / sizeof(vectors[0])); i++) {
    80006d00:	00002497          	auipc	s1,0x2
    80006d04:	c3048493          	addi	s1,s1,-976 # 80008930 <vectors.0>
    80006d08:	00002997          	auipc	s3,0x2
    80006d0c:	d8898993          	addi	s3,s3,-632 # 80008a90 <vectors.0+0x160>
    epoch_to_rtc(vectors[i].epoch, &out);
    80006d10:	fb840913          	addi	s2,s0,-72
    80006d14:	85ca                	mv	a1,s2
    80006d16:	6088                	ld	a0,0(s1)
    80006d18:	e8dff0ef          	jal	80006ba4 <epoch_to_rtc>
    if (out.year != vectors[i].year || out.month != vectors[i].month ||
    80006d1c:	fb842703          	lw	a4,-72(s0)
    80006d20:	449c                	lw	a5,8(s1)
    80006d22:	04f71663          	bne	a4,a5,80006d6e <rtc_init+0x90>
    80006d26:	fbc42703          	lw	a4,-68(s0)
    80006d2a:	44dc                	lw	a5,12(s1)
    80006d2c:	04f71163          	bne	a4,a5,80006d6e <rtc_init+0x90>
    80006d30:	fc042703          	lw	a4,-64(s0)
    80006d34:	489c                	lw	a5,16(s1)
    80006d36:	02f71c63          	bne	a4,a5,80006d6e <rtc_init+0x90>
        out.day != vectors[i].day || out.hour != vectors[i].hour ||
    80006d3a:	fc442703          	lw	a4,-60(s0)
    80006d3e:	48dc                	lw	a5,20(s1)
    80006d40:	02f71763          	bne	a4,a5,80006d6e <rtc_init+0x90>
    80006d44:	fc842703          	lw	a4,-56(s0)
    80006d48:	4c9c                	lw	a5,24(s1)
    80006d4a:	02f71263          	bne	a4,a5,80006d6e <rtc_init+0x90>
        out.minute != vectors[i].minute || out.second != vectors[i].second) {
    80006d4e:	fcc42703          	lw	a4,-52(s0)
    80006d52:	4cdc                	lw	a5,28(s1)
    80006d54:	00f71d63          	bne	a4,a5,80006d6e <rtc_init+0x90>
  for (int i = 0; i < (int)(sizeof(vectors) / sizeof(vectors[0])); i++) {
    80006d58:	02048493          	addi	s1,s1,32
    80006d5c:	fb349ce3          	bne	s1,s3,80006d14 <rtc_init+0x36>
  rtc_verify_calendar_vectors();
}
    80006d60:	60a6                	ld	ra,72(sp)
    80006d62:	6406                	ld	s0,64(sp)
    80006d64:	74e2                	ld	s1,56(sp)
    80006d66:	7942                	ld	s2,48(sp)
    80006d68:	79a2                	ld	s3,40(sp)
    80006d6a:	6161                	addi	sp,sp,80
    80006d6c:	8082                	ret
      panic("rtc_verify_calendar_vectors");
    80006d6e:	00002517          	auipc	a0,0x2
    80006d72:	9f250513          	addi	a0,a0,-1550 # 80008760 <etext+0x760>
    80006d76:	ae1f90ef          	jal	80000856 <panic>

0000000080006d7a <rtc_get_time>:

int
rtc_get_time(struct rtc_time *t)
{
  if (t == 0)
    80006d7a:	cd3d                	beqz	a0,80006df8 <rtc_get_time+0x7e>
{
    80006d7c:	7179                	addi	sp,sp,-48
    80006d7e:	f406                	sd	ra,40(sp)
    80006d80:	f022                	sd	s0,32(sp)
    80006d82:	ec26                	sd	s1,24(sp)
    80006d84:	e84a                	sd	s2,16(sp)
    80006d86:	e44e                	sd	s3,8(sp)
    80006d88:	1800                	addi	s0,sp,48
    80006d8a:	892a                	mv	s2,a0
    return -1;

  acquire(&rtc_lock);
    80006d8c:	00020517          	auipc	a0,0x20
    80006d90:	6a450513          	addi	a0,a0,1700 # 80027430 <rtc_lock>
    80006d94:	eb7f90ef          	jal	80000c4a <acquire>

  volatile uint32 *base = (volatile uint32 *)RTC_MMIO_BASE;
  // Reading RTC_TIME_LOW (0x00) latches upper 32 bits into RTC_TIME_HIGH (0x04).
  uint32 low = base[0];
    80006d98:	001017b7          	lui	a5,0x101
    80006d9c:	439c                	lw	a5,0(a5)
    80006d9e:	0007899b          	sext.w	s3,a5
  __sync_synchronize();
    80006da2:	0330000f          	fence	rw,rw
  uint32 high = base[1];
    80006da6:	001017b7          	lui	a5,0x101
    80006daa:	43c4                	lw	s1,4(a5)
    80006dac:	2481                	sext.w	s1,s1

  release(&rtc_lock);
    80006dae:	00020517          	auipc	a0,0x20
    80006db2:	68250513          	addi	a0,a0,1666 # 80027430 <rtc_lock>
    80006db6:	f1df90ef          	jal	80000cd2 <release>

  uint64 time_ns = ((uint64)high << 32) | (uint64)low;
    80006dba:	1482                	slli	s1,s1,0x20
    80006dbc:	02099793          	slli	a5,s3,0x20
    80006dc0:	9381                	srli	a5,a5,0x20
    80006dc2:	8cdd                	or	s1,s1,a5
  uint64 epoch_sec = time_ns / 1000000000ULL;
    80006dc4:	80a5                	srli	s1,s1,0x9
    80006dc6:	0225c7b7          	lui	a5,0x225c
    80006dca:	17d78793          	addi	a5,a5,381 # 225c17d <_entry-0x7dda3e83>
    80006dce:	07c2                	slli	a5,a5,0x10
    80006dd0:	4db78793          	addi	a5,a5,1243
    80006dd4:	07b6                	slli	a5,a5,0xd
    80006dd6:	a5378793          	addi	a5,a5,-1453
    80006dda:	02f4b4b3          	mulhu	s1,s1,a5

  epoch_to_rtc(epoch_sec, t);
    80006dde:	85ca                	mv	a1,s2
    80006de0:	00b4d513          	srli	a0,s1,0xb
    80006de4:	dc1ff0ef          	jal	80006ba4 <epoch_to_rtc>
  return 0;
    80006de8:	4501                	li	a0,0
}
    80006dea:	70a2                	ld	ra,40(sp)
    80006dec:	7402                	ld	s0,32(sp)
    80006dee:	64e2                	ld	s1,24(sp)
    80006df0:	6942                	ld	s2,16(sp)
    80006df2:	69a2                	ld	s3,8(sp)
    80006df4:	6145                	addi	sp,sp,48
    80006df6:	8082                	ret
    return -1;
    80006df8:	557d                	li	a0,-1
}
    80006dfa:	8082                	ret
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
