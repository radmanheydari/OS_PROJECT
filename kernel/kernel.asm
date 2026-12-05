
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
    80000004:	52813103          	ld	sp,1320(sp) # 8000b528 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    80000066:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd994f>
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
    8000011c:	021020ef          	jal	8000293c <either_copyin>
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
    80000198:	3dc50513          	addi	a0,a0,988 # 80013570 <cons>
    8000019c:	28d000ef          	jal	80000c28 <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800001a0:	00013497          	auipc	s1,0x13
    800001a4:	3d048493          	addi	s1,s1,976 # 80013570 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a8:	00013917          	auipc	s2,0x13
    800001ac:	46090913          	addi	s2,s2,1120 # 80013608 <cons+0x98>
  while (n > 0) {
    800001b0:	0d305263          	blez	s3,80000274 <consoleread+0xfc>
    while (cons.r == cons.w) {
    800001b4:	0984a783          	lw	a5,152(s1)
    800001b8:	09c4a703          	lw	a4,156(s1)
    800001bc:	0af71763          	bne	a4,a5,8000026a <consoleread+0xf2>
      if (killed(myproc())) {
    800001c0:	7f4010ef          	jal	800019b4 <myproc>
    800001c4:	5ec020ef          	jal	800027b0 <killed>
    800001c8:	e925                	bnez	a0,80000238 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    800001ca:	854a                	mv	a0,s2
    800001cc:	328020ef          	jal	800024f4 <sleep_prepare>
      release(&cons.lock);
    800001d0:	8526                	mv	a0,s1
    800001d2:	2df000ef          	jal	80000cb0 <release>
      sleep();
    800001d6:	366020ef          	jal	8000253c <sleep>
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
    800001f2:	38270713          	addi	a4,a4,898 # 80013570 <cons>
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
    80000220:	6d0020ef          	jal	800028f0 <either_copyout>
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
    8000023c:	33850513          	addi	a0,a0,824 # 80013570 <cons>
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
    80000262:	3af72523          	sw	a5,938(a4) # 80013608 <cons+0x98>
    80000266:	7aa2                	ld	s5,40(sp)
    80000268:	a031                	j	80000274 <consoleread+0xfc>
    8000026a:	f456                	sd	s5,40(sp)
    8000026c:	b749                	j	800001ee <consoleread+0x76>
    8000026e:	7aa2                	ld	s5,40(sp)
    80000270:	a011                	j	80000274 <consoleread+0xfc>
    80000272:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000274:	00013517          	auipc	a0,0x13
    80000278:	2fc50513          	addi	a0,a0,764 # 80013570 <cons>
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
    800002cc:	2a850513          	addi	a0,a0,680 # 80013570 <cons>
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
    800002ea:	69e020ef          	jal	80002988 <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ee:	00013517          	auipc	a0,0x13
    800002f2:	28250513          	addi	a0,a0,642 # 80013570 <cons>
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
    80000310:	26470713          	addi	a4,a4,612 # 80013570 <cons>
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
    80000336:	23e70713          	addi	a4,a4,574 # 80013570 <cons>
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
    80000360:	2ac72703          	lw	a4,684(a4) # 80013608 <cons+0x98>
    80000364:	9f99                	subw	a5,a5,a4
    80000366:	08000713          	li	a4,128
    8000036a:	f8e792e3          	bne	a5,a4,800002ee <consoleintr+0x32>
    8000036e:	a075                	j	8000041a <consoleintr+0x15e>
    80000370:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000372:	00013717          	auipc	a4,0x13
    80000376:	1fe70713          	addi	a4,a4,510 # 80013570 <cons>
    8000037a:	0a072783          	lw	a5,160(a4)
    8000037e:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000382:	00013497          	auipc	s1,0x13
    80000386:	1ee48493          	addi	s1,s1,494 # 80013570 <cons>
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
    800003c8:	1ac70713          	addi	a4,a4,428 # 80013570 <cons>
    800003cc:	0a072783          	lw	a5,160(a4)
    800003d0:	09c72703          	lw	a4,156(a4)
    800003d4:	f0f70de3          	beq	a4,a5,800002ee <consoleintr+0x32>
      cons.e--;
    800003d8:	37fd                	addiw	a5,a5,-1
    800003da:	00013717          	auipc	a4,0x13
    800003de:	22f72b23          	sw	a5,566(a4) # 80013610 <cons+0xa0>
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
    800003fc:	17878793          	addi	a5,a5,376 # 80013570 <cons>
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
    8000041e:	1ec7a923          	sw	a2,498(a5) # 8001360c <cons+0x9c>
        wakeup(&cons.r);
    80000422:	00013517          	auipc	a0,0x13
    80000426:	1e650513          	addi	a0,a0,486 # 80013608 <cons+0x98>
    8000042a:	14c020ef          	jal	80002576 <wakeup>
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
    80000444:	13050513          	addi	a0,a0,304 # 80013570 <cons>
    80000448:	760000ef          	jal	80000ba8 <initlock>

  uartinit();
    8000044c:	448000ef          	jal	80000894 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000450:	00024797          	auipc	a5,0x24
    80000454:	8c878793          	addi	a5,a5,-1848 # 80023d18 <devsw>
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
    8000052c:	01c7a783          	lw	a5,28(a5) # 8000b544 <panicking>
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
    80000572:	0aa50513          	addi	a0,a0,170 # 80013618 <pr>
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
    8000076e:	dda7a783          	lw	a5,-550(a5) # 8000b544 <panicking>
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
    80000798:	e8450513          	addi	a0,a0,-380 # 80013618 <pr>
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
    80000848:	d097a023          	sw	s1,-768(a5) # 8000b544 <panicking>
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
    8000086a:	cc97ad23          	sw	s1,-806(a5) # 8000b540 <panicked>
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
    80000884:	d9850513          	addi	a0,a0,-616 # 80013618 <pr>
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
    800008da:	d5a50513          	addi	a0,a0,-678 # 80013630 <tx_lock>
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
    800008fe:	d3650513          	addi	a0,a0,-714 # 80013630 <tx_lock>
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
    8000091c:	c3490913          	addi	s2,s2,-972 # 8000b54c <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    80000920:	0000b997          	auipc	s3,0xb
    80000924:	c2898993          	addi	s3,s3,-984 # 8000b548 <tx_chan>
      release(&tx_lock);
    80000928:	00013497          	auipc	s1,0x13
    8000092c:	d0848493          	addi	s1,s1,-760 # 80013630 <tx_lock>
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
    8000093a:	3bb010ef          	jal	800024f4 <sleep_prepare>
      release(&tx_lock);
    8000093e:	8526                	mv	a0,s1
    80000940:	370000ef          	jal	80000cb0 <release>
      sleep();
    80000944:	3f9010ef          	jal	8000253c <sleep>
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
    8000097c:	cb850513          	addi	a0,a0,-840 # 80013630 <tx_lock>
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
    800009a0:	ba87a783          	lw	a5,-1112(a5) # 8000b544 <panicking>
    800009a4:	cf95                	beqz	a5,800009e0 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800009a6:	0000b797          	auipc	a5,0xb
    800009aa:	b9a7a783          	lw	a5,-1126(a5) # 8000b540 <panicked>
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
    800009d0:	b787a783          	lw	a5,-1160(a5) # 8000b544 <panicking>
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
    80000a06:	c2e50513          	addi	a0,a0,-978 # 80013630 <tx_lock>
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
    80000a20:	c1450513          	addi	a0,a0,-1004 # 80013630 <tx_lock>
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
    80000a48:	b007a423          	sw	zero,-1272(a5) # 8000b54c <tx_busy>
    wakeup(&tx_chan);
    80000a4c:	0000b517          	auipc	a0,0xb
    80000a50:	afc50513          	addi	a0,a0,-1284 # 8000b548 <tx_chan>
    80000a54:	323010ef          	jal	80002576 <wakeup>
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
    80000a72:	00024797          	auipc	a5,0x24
    80000a76:	43e78793          	addi	a5,a5,1086 # 80024eb0 <end>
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
    80000aa0:	bac90913          	addi	s2,s2,-1108 # 80013648 <kmem>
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
    80000b2e:	b1e50513          	addi	a0,a0,-1250 # 80013648 <kmem>
    80000b32:	076000ef          	jal	80000ba8 <initlock>
  freerange(end, (void *)PHYSTOP);
    80000b36:	45c5                	li	a1,17
    80000b38:	05ee                	slli	a1,a1,0x1b
    80000b3a:	00024517          	auipc	a0,0x24
    80000b3e:	37650513          	addi	a0,a0,886 # 80024eb0 <end>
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
    80000b5c:	af050513          	addi	a0,a0,-1296 # 80013648 <kmem>
    80000b60:	0c8000ef          	jal	80000c28 <acquire>
  r = kmem.freelist;
    80000b64:	00013497          	auipc	s1,0x13
    80000b68:	afc4b483          	ld	s1,-1284(s1) # 80013660 <kmem+0x18>
  if (r)
    80000b6c:	c49d                	beqz	s1,80000b9a <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b6e:	609c                	ld	a5,0(s1)
    80000b70:	00013717          	auipc	a4,0x13
    80000b74:	aef73823          	sd	a5,-1296(a4) # 80013660 <kmem+0x18>
  release(&kmem.lock);
    80000b78:	00013517          	auipc	a0,0x13
    80000b7c:	ad050513          	addi	a0,a0,-1328 # 80013648 <kmem>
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
    80000b9e:	aae50513          	addi	a0,a0,-1362 # 80013648 <kmem>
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
    80000bd8:	5bd000ef          	jal	80001994 <mycpu>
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
    80000bfe:	597000ef          	jal	80001994 <mycpu>
    80000c02:	5d3c                	lw	a5,120(a0)
    80000c04:	cb99                	beqz	a5,80000c1a <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c06:	58f000ef          	jal	80001994 <mycpu>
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
    80000c1a:	57b000ef          	jal	80001994 <mycpu>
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
    80000c4c:	549000ef          	jal	80001994 <mycpu>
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
    80000c70:	525000ef          	jal	80001994 <mycpu>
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
    80000ea6:	2db000ef          	jal	80001980 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000eaa:	0000a717          	auipc	a4,0xa
    80000eae:	6a670713          	addi	a4,a4,1702 # 8000b550 <started>
  if (cpuid() == 0) {
    80000eb2:	c51d                	beqz	a0,80000ee0 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000eb4:	431c                	lw	a5,0(a4)
    80000eb6:	0230000f          	fence	r,rw
    80000eba:	2781                	sext.w	a5,a5
    80000ebc:	dfe5                	beqz	a5,80000eb4 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000ebe:	2c3000ef          	jal	80001980 <cpuid>
    80000ec2:	85aa                	mv	a1,a0
    80000ec4:	00007517          	auipc	a0,0x7
    80000ec8:	1d450513          	addi	a0,a0,468 # 80008098 <etext+0x98>
    80000ecc:	e3eff0ef          	jal	8000050a <printk>
    kvminithart();  // turn on paging
    80000ed0:	082000ef          	jal	80000f52 <kvminithart>
    trapinithart(); // install kernel trap vector
    80000ed4:	521010ef          	jal	80002bf4 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000ed8:	7c1040ef          	jal	80005e98 <plicinithart>
  }

  scheduler();
    80000edc:	1a6010ef          	jal	80002082 <scheduler>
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
    80000f10:	2ce000ef          	jal	800011de <kvminit>
    kvminithart();      // turn on paging
    80000f14:	03e000ef          	jal	80000f52 <kvminithart>
    procinit();         // process table
    80000f18:	1a9000ef          	jal	800018c0 <procinit>
    trapinit();         // trap vectors
    80000f1c:	4b5010ef          	jal	80002bd0 <trapinit>
    trapinithart();     // install kernel trap vector
    80000f20:	4d5010ef          	jal	80002bf4 <trapinithart>
    plicinit();         // set up interrupt controller
    80000f24:	75b040ef          	jal	80005e7e <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000f28:	771040ef          	jal	80005e98 <plicinithart>
    binit();            // buffer cache
    80000f2c:	3e4020ef          	jal	80003310 <binit>
    iinit();            // inode table
    80000f30:	137020ef          	jal	80003866 <iinit>
    fileinit();         // file table
    80000f34:	165030ef          	jal	80004898 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f38:	056050ef          	jal	80005f8e <virtio_disk_init>
    userinit();         // first user process
    80000f3c:	765000ef          	jal	80001ea0 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000f40:	0000a797          	auipc	a5,0xa
    80000f44:	61078793          	addi	a5,a5,1552 # 8000b550 <started>
    80000f48:	4705                	li	a4,1
    80000f4a:	0310000f          	fence	rw,w
    80000f4e:	c398                	sw	a4,0(a5)
    80000f50:	b771                	j	80000edc <main+0x3e>

0000000080000f52 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000f52:	1141                	addi	sp,sp,-16
    80000f54:	e406                	sd	ra,8(sp)
    80000f56:	e022                	sd	s0,0(sp)
    80000f58:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f5a:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000f5e:	0000a797          	auipc	a5,0xa
    80000f62:	5fa7b783          	ld	a5,1530(a5) # 8000b558 <kernel_pagetable>
    80000f66:	83b1                	srli	a5,a5,0xc
    80000f68:	577d                	li	a4,-1
    80000f6a:	177e                	slli	a4,a4,0x3f
    80000f6c:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    80000f6e:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f72:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f76:	60a2                	ld	ra,8(sp)
    80000f78:	6402                	ld	s0,0(sp)
    80000f7a:	0141                	addi	sp,sp,16
    80000f7c:	8082                	ret

0000000080000f7e <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f7e:	7139                	addi	sp,sp,-64
    80000f80:	fc06                	sd	ra,56(sp)
    80000f82:	f822                	sd	s0,48(sp)
    80000f84:	f426                	sd	s1,40(sp)
    80000f86:	f04a                	sd	s2,32(sp)
    80000f88:	ec4e                	sd	s3,24(sp)
    80000f8a:	e852                	sd	s4,16(sp)
    80000f8c:	e456                	sd	s5,8(sp)
    80000f8e:	e05a                	sd	s6,0(sp)
    80000f90:	0080                	addi	s0,sp,64
    80000f92:	84aa                	mv	s1,a0
    80000f94:	89ae                	mv	s3,a1
    80000f96:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    80000f98:	57fd                	li	a5,-1
    80000f9a:	83e9                	srli	a5,a5,0x1a
    80000f9c:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80000f9e:	4ab1                	li	s5,12
  if (va >= MAXVA)
    80000fa0:	04b7e263          	bltu	a5,a1,80000fe4 <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80000fa4:	0149d933          	srl	s2,s3,s4
    80000fa8:	1ff97913          	andi	s2,s2,511
    80000fac:	090e                	slli	s2,s2,0x3
    80000fae:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80000fb0:	00093483          	ld	s1,0(s2)
    80000fb4:	0014f793          	andi	a5,s1,1
    80000fb8:	cf85                	beqz	a5,80000ff0 <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000fba:	80a9                	srli	s1,s1,0xa
    80000fbc:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--) {
    80000fbe:	3a5d                	addiw	s4,s4,-9
    80000fc0:	ff5a12e3          	bne	s4,s5,80000fa4 <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80000fc4:	00c9d513          	srli	a0,s3,0xc
    80000fc8:	1ff57513          	andi	a0,a0,511
    80000fcc:	050e                	slli	a0,a0,0x3
    80000fce:	9526                	add	a0,a0,s1
}
    80000fd0:	70e2                	ld	ra,56(sp)
    80000fd2:	7442                	ld	s0,48(sp)
    80000fd4:	74a2                	ld	s1,40(sp)
    80000fd6:	7902                	ld	s2,32(sp)
    80000fd8:	69e2                	ld	s3,24(sp)
    80000fda:	6a42                	ld	s4,16(sp)
    80000fdc:	6aa2                	ld	s5,8(sp)
    80000fde:	6b02                	ld	s6,0(sp)
    80000fe0:	6121                	addi	sp,sp,64
    80000fe2:	8082                	ret
    panic("walk");
    80000fe4:	00007517          	auipc	a0,0x7
    80000fe8:	0cc50513          	addi	a0,a0,204 # 800080b0 <etext+0xb0>
    80000fec:	849ff0ef          	jal	80000834 <panic>
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    80000ff0:	020b0263          	beqz	s6,80001014 <walk+0x96>
    80000ff4:	b5bff0ef          	jal	80000b4e <kalloc>
    80000ff8:	84aa                	mv	s1,a0
    80000ffa:	d979                	beqz	a0,80000fd0 <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    80000ffc:	6605                	lui	a2,0x1
    80000ffe:	4581                	li	a1,0
    80001000:	ce9ff0ef          	jal	80000ce8 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001004:	00c4d793          	srli	a5,s1,0xc
    80001008:	07aa                	slli	a5,a5,0xa
    8000100a:	0017e793          	ori	a5,a5,1
    8000100e:	00f93023          	sd	a5,0(s2)
    80001012:	b775                	j	80000fbe <walk+0x40>
        return 0;
    80001014:	4501                	li	a0,0
    80001016:	bf6d                	j	80000fd0 <walk+0x52>

0000000080001018 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    80001018:	57fd                	li	a5,-1
    8000101a:	83e9                	srli	a5,a5,0x1a
    8000101c:	00b7f463          	bgeu	a5,a1,80001024 <walkaddr+0xc>
    return 0;
    80001020:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001022:	8082                	ret
{
    80001024:	1141                	addi	sp,sp,-16
    80001026:	e406                	sd	ra,8(sp)
    80001028:	e022                	sd	s0,0(sp)
    8000102a:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    8000102c:	4601                	li	a2,0
    8000102e:	f51ff0ef          	jal	80000f7e <walk>
  if (pte == 0)
    80001032:	c901                	beqz	a0,80001042 <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    80001034:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    80001036:	0117f693          	andi	a3,a5,17
    8000103a:	4745                	li	a4,17
    return 0;
    8000103c:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    8000103e:	00e68663          	beq	a3,a4,8000104a <walkaddr+0x32>
}
    80001042:	60a2                	ld	ra,8(sp)
    80001044:	6402                	ld	s0,0(sp)
    80001046:	0141                	addi	sp,sp,16
    80001048:	8082                	ret
  pa = PTE2PA(*pte);
    8000104a:	83a9                	srli	a5,a5,0xa
    8000104c:	00c79513          	slli	a0,a5,0xc
  return pa;
    80001050:	bfcd                	j	80001042 <walkaddr+0x2a>

0000000080001052 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001052:	715d                	addi	sp,sp,-80
    80001054:	e486                	sd	ra,72(sp)
    80001056:	e0a2                	sd	s0,64(sp)
    80001058:	fc26                	sd	s1,56(sp)
    8000105a:	f84a                	sd	s2,48(sp)
    8000105c:	f44e                	sd	s3,40(sp)
    8000105e:	f052                	sd	s4,32(sp)
    80001060:	ec56                	sd	s5,24(sp)
    80001062:	e85a                	sd	s6,16(sp)
    80001064:	e45e                	sd	s7,8(sp)
    80001066:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80001068:	03459793          	slli	a5,a1,0x34
    8000106c:	eba1                	bnez	a5,800010bc <mappages+0x6a>
    8000106e:	8a2a                	mv	s4,a0
    80001070:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    80001072:	03461793          	slli	a5,a2,0x34
    80001076:	eba9                	bnez	a5,800010c8 <mappages+0x76>
    panic("mappages: size not aligned");

  if (size == 0)
    80001078:	ce31                	beqz	a2,800010d4 <mappages+0x82>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    8000107a:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    8000107e:	80060613          	addi	a2,a2,-2048
    80001082:	00b60933          	add	s2,a2,a1
  a = va;
    80001086:	84ae                	mv	s1,a1
  for (;;) {
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001088:	4b05                	li	s6,1
    8000108a:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    8000108e:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001090:	865a                	mv	a2,s6
    80001092:	85a6                	mv	a1,s1
    80001094:	8552                	mv	a0,s4
    80001096:	ee9ff0ef          	jal	80000f7e <walk>
    8000109a:	c929                	beqz	a0,800010ec <mappages+0x9a>
    if (*pte & PTE_V)
    8000109c:	611c                	ld	a5,0(a0)
    8000109e:	8b85                	andi	a5,a5,1
    800010a0:	e3a1                	bnez	a5,800010e0 <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800010a2:	013487b3          	add	a5,s1,s3
    800010a6:	83b1                	srli	a5,a5,0xc
    800010a8:	07aa                	slli	a5,a5,0xa
    800010aa:	0157e7b3          	or	a5,a5,s5
    800010ae:	0017e793          	ori	a5,a5,1
    800010b2:	e11c                	sd	a5,0(a0)
    if (a == last)
    800010b4:	05248863          	beq	s1,s2,80001104 <mappages+0xb2>
    a += PGSIZE;
    800010b8:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    800010ba:	bfd9                	j	80001090 <mappages+0x3e>
    panic("mappages: va not aligned");
    800010bc:	00007517          	auipc	a0,0x7
    800010c0:	ffc50513          	addi	a0,a0,-4 # 800080b8 <etext+0xb8>
    800010c4:	f70ff0ef          	jal	80000834 <panic>
    panic("mappages: size not aligned");
    800010c8:	00007517          	auipc	a0,0x7
    800010cc:	01050513          	addi	a0,a0,16 # 800080d8 <etext+0xd8>
    800010d0:	f64ff0ef          	jal	80000834 <panic>
    panic("mappages: size");
    800010d4:	00007517          	auipc	a0,0x7
    800010d8:	02450513          	addi	a0,a0,36 # 800080f8 <etext+0xf8>
    800010dc:	f58ff0ef          	jal	80000834 <panic>
      panic("mappages: remap");
    800010e0:	00007517          	auipc	a0,0x7
    800010e4:	02850513          	addi	a0,a0,40 # 80008108 <etext+0x108>
    800010e8:	f4cff0ef          	jal	80000834 <panic>
      return -1;
    800010ec:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800010ee:	60a6                	ld	ra,72(sp)
    800010f0:	6406                	ld	s0,64(sp)
    800010f2:	74e2                	ld	s1,56(sp)
    800010f4:	7942                	ld	s2,48(sp)
    800010f6:	79a2                	ld	s3,40(sp)
    800010f8:	7a02                	ld	s4,32(sp)
    800010fa:	6ae2                	ld	s5,24(sp)
    800010fc:	6b42                	ld	s6,16(sp)
    800010fe:	6ba2                	ld	s7,8(sp)
    80001100:	6161                	addi	sp,sp,80
    80001102:	8082                	ret
  return 0;
    80001104:	4501                	li	a0,0
    80001106:	b7e5                	j	800010ee <mappages+0x9c>

0000000080001108 <kvmmap>:
{
    80001108:	1141                	addi	sp,sp,-16
    8000110a:	e406                	sd	ra,8(sp)
    8000110c:	e022                	sd	s0,0(sp)
    8000110e:	0800                	addi	s0,sp,16
    80001110:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001112:	86b2                	mv	a3,a2
    80001114:	863e                	mv	a2,a5
    80001116:	f3dff0ef          	jal	80001052 <mappages>
    8000111a:	e509                	bnez	a0,80001124 <kvmmap+0x1c>
}
    8000111c:	60a2                	ld	ra,8(sp)
    8000111e:	6402                	ld	s0,0(sp)
    80001120:	0141                	addi	sp,sp,16
    80001122:	8082                	ret
    panic("kvmmap");
    80001124:	00007517          	auipc	a0,0x7
    80001128:	ff450513          	addi	a0,a0,-12 # 80008118 <etext+0x118>
    8000112c:	f08ff0ef          	jal	80000834 <panic>

0000000080001130 <kvmmake>:
{
    80001130:	1101                	addi	sp,sp,-32
    80001132:	ec06                	sd	ra,24(sp)
    80001134:	e822                	sd	s0,16(sp)
    80001136:	e426                	sd	s1,8(sp)
    80001138:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    8000113a:	a15ff0ef          	jal	80000b4e <kalloc>
    8000113e:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    80001140:	6605                	lui	a2,0x1
    80001142:	4581                	li	a1,0
    80001144:	ba5ff0ef          	jal	80000ce8 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001148:	4719                	li	a4,6
    8000114a:	6685                	lui	a3,0x1
    8000114c:	10000637          	lui	a2,0x10000
    80001150:	85b2                	mv	a1,a2
    80001152:	8526                	mv	a0,s1
    80001154:	fb5ff0ef          	jal	80001108 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001158:	4719                	li	a4,6
    8000115a:	6685                	lui	a3,0x1
    8000115c:	10001637          	lui	a2,0x10001
    80001160:	85b2                	mv	a1,a2
    80001162:	8526                	mv	a0,s1
    80001164:	fa5ff0ef          	jal	80001108 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001168:	4719                	li	a4,6
    8000116a:	040006b7          	lui	a3,0x4000
    8000116e:	0c000637          	lui	a2,0xc000
    80001172:	85b2                	mv	a1,a2
    80001174:	8526                	mv	a0,s1
    80001176:	f93ff0ef          	jal	80001108 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    8000117a:	4729                	li	a4,10
    8000117c:	80007697          	auipc	a3,0x80007
    80001180:	e8468693          	addi	a3,a3,-380 # 8000 <_entry-0x7fff8000>
    80001184:	4605                	li	a2,1
    80001186:	067e                	slli	a2,a2,0x1f
    80001188:	85b2                	mv	a1,a2
    8000118a:	8526                	mv	a0,s1
    8000118c:	f7dff0ef          	jal	80001108 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    80001190:	4719                	li	a4,6
    80001192:	00007697          	auipc	a3,0x7
    80001196:	e6e68693          	addi	a3,a3,-402 # 80008000 <etext>
    8000119a:	47c5                	li	a5,17
    8000119c:	07ee                	slli	a5,a5,0x1b
    8000119e:	40d786b3          	sub	a3,a5,a3
    800011a2:	00007617          	auipc	a2,0x7
    800011a6:	e5e60613          	addi	a2,a2,-418 # 80008000 <etext>
    800011aa:	85b2                	mv	a1,a2
    800011ac:	8526                	mv	a0,s1
    800011ae:	f5bff0ef          	jal	80001108 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800011b2:	4729                	li	a4,10
    800011b4:	6685                	lui	a3,0x1
    800011b6:	00006617          	auipc	a2,0x6
    800011ba:	e4a60613          	addi	a2,a2,-438 # 80007000 <_trampoline>
    800011be:	040005b7          	lui	a1,0x4000
    800011c2:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800011c4:	05b2                	slli	a1,a1,0xc
    800011c6:	8526                	mv	a0,s1
    800011c8:	f41ff0ef          	jal	80001108 <kvmmap>
  proc_mapstacks(kpgtbl);
    800011cc:	8526                	mv	a0,s1
    800011ce:	65a000ef          	jal	80001828 <proc_mapstacks>
}
    800011d2:	8526                	mv	a0,s1
    800011d4:	60e2                	ld	ra,24(sp)
    800011d6:	6442                	ld	s0,16(sp)
    800011d8:	64a2                	ld	s1,8(sp)
    800011da:	6105                	addi	sp,sp,32
    800011dc:	8082                	ret

00000000800011de <kvminit>:
{
    800011de:	1141                	addi	sp,sp,-16
    800011e0:	e406                	sd	ra,8(sp)
    800011e2:	e022                	sd	s0,0(sp)
    800011e4:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800011e6:	f4bff0ef          	jal	80001130 <kvmmake>
    800011ea:	0000a797          	auipc	a5,0xa
    800011ee:	36a7b723          	sd	a0,878(a5) # 8000b558 <kernel_pagetable>
}
    800011f2:	60a2                	ld	ra,8(sp)
    800011f4:	6402                	ld	s0,0(sp)
    800011f6:	0141                	addi	sp,sp,16
    800011f8:	8082                	ret

00000000800011fa <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    800011fa:	1101                	addi	sp,sp,-32
    800011fc:	ec06                	sd	ra,24(sp)
    800011fe:	e822                	sd	s0,16(sp)
    80001200:	e426                	sd	s1,8(sp)
    80001202:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    80001204:	94bff0ef          	jal	80000b4e <kalloc>
    80001208:	84aa                	mv	s1,a0
  if (pagetable == 0)
    8000120a:	c509                	beqz	a0,80001214 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000120c:	6605                	lui	a2,0x1
    8000120e:	4581                	li	a1,0
    80001210:	ad9ff0ef          	jal	80000ce8 <memset>
  return pagetable;
}
    80001214:	8526                	mv	a0,s1
    80001216:	60e2                	ld	ra,24(sp)
    80001218:	6442                	ld	s0,16(sp)
    8000121a:	64a2                	ld	s1,8(sp)
    8000121c:	6105                	addi	sp,sp,32
    8000121e:	8082                	ret

0000000080001220 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001220:	7139                	addi	sp,sp,-64
    80001222:	fc06                	sd	ra,56(sp)
    80001224:	f822                	sd	s0,48(sp)
    80001226:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80001228:	03459793          	slli	a5,a1,0x34
    8000122c:	e38d                	bnez	a5,8000124e <uvmunmap+0x2e>
    8000122e:	f04a                	sd	s2,32(sp)
    80001230:	ec4e                	sd	s3,24(sp)
    80001232:	e852                	sd	s4,16(sp)
    80001234:	e456                	sd	s5,8(sp)
    80001236:	e05a                	sd	s6,0(sp)
    80001238:	8a2a                	mv	s4,a0
    8000123a:	892e                	mv	s2,a1
    8000123c:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    8000123e:	0632                	slli	a2,a2,0xc
    80001240:	00b609b3          	add	s3,a2,a1
    80001244:	6b05                	lui	s6,0x1
    80001246:	0535f963          	bgeu	a1,s3,80001298 <uvmunmap+0x78>
    8000124a:	f426                	sd	s1,40(sp)
    8000124c:	a015                	j	80001270 <uvmunmap+0x50>
    8000124e:	f426                	sd	s1,40(sp)
    80001250:	f04a                	sd	s2,32(sp)
    80001252:	ec4e                	sd	s3,24(sp)
    80001254:	e852                	sd	s4,16(sp)
    80001256:	e456                	sd	s5,8(sp)
    80001258:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    8000125a:	00007517          	auipc	a0,0x7
    8000125e:	ec650513          	addi	a0,a0,-314 # 80008120 <etext+0x120>
    80001262:	dd2ff0ef          	jal	80000834 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    80001266:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    8000126a:	995a                	add	s2,s2,s6
    8000126c:	03397563          	bgeu	s2,s3,80001296 <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    80001270:	4601                	li	a2,0
    80001272:	85ca                	mv	a1,s2
    80001274:	8552                	mv	a0,s4
    80001276:	d09ff0ef          	jal	80000f7e <walk>
    8000127a:	84aa                	mv	s1,a0
    8000127c:	d57d                	beqz	a0,8000126a <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    8000127e:	611c                	ld	a5,0(a0)
    80001280:	0017f713          	andi	a4,a5,1
    80001284:	d37d                	beqz	a4,8000126a <uvmunmap+0x4a>
    if (do_free) {
    80001286:	fe0a80e3          	beqz	s5,80001266 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    8000128a:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    8000128c:	00c79513          	slli	a0,a5,0xc
    80001290:	fd6ff0ef          	jal	80000a66 <kfree>
    80001294:	bfc9                	j	80001266 <uvmunmap+0x46>
    80001296:	74a2                	ld	s1,40(sp)
    80001298:	7902                	ld	s2,32(sp)
    8000129a:	69e2                	ld	s3,24(sp)
    8000129c:	6a42                	ld	s4,16(sp)
    8000129e:	6aa2                	ld	s5,8(sp)
    800012a0:	6b02                	ld	s6,0(sp)
  }
}
    800012a2:	70e2                	ld	ra,56(sp)
    800012a4:	7442                	ld	s0,48(sp)
    800012a6:	6121                	addi	sp,sp,64
    800012a8:	8082                	ret

00000000800012aa <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800012aa:	1101                	addi	sp,sp,-32
    800012ac:	ec06                	sd	ra,24(sp)
    800012ae:	e822                	sd	s0,16(sp)
    800012b0:	e426                	sd	s1,8(sp)
    800012b2:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    800012b4:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    800012b6:	00b67d63          	bgeu	a2,a1,800012d0 <uvmdealloc+0x26>
    800012ba:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    800012bc:	6785                	lui	a5,0x1
    800012be:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012c0:	00f60733          	add	a4,a2,a5
    800012c4:	76fd                	lui	a3,0xfffff
    800012c6:	8f75                	and	a4,a4,a3
    800012c8:	97ae                	add	a5,a5,a1
    800012ca:	8ff5                	and	a5,a5,a3
    800012cc:	00f76863          	bltu	a4,a5,800012dc <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800012d0:	8526                	mv	a0,s1
    800012d2:	60e2                	ld	ra,24(sp)
    800012d4:	6442                	ld	s0,16(sp)
    800012d6:	64a2                	ld	s1,8(sp)
    800012d8:	6105                	addi	sp,sp,32
    800012da:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800012dc:	8f99                	sub	a5,a5,a4
    800012de:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800012e0:	4685                	li	a3,1
    800012e2:	0007861b          	sext.w	a2,a5
    800012e6:	85ba                	mv	a1,a4
    800012e8:	f39ff0ef          	jal	80001220 <uvmunmap>
    800012ec:	b7d5                	j	800012d0 <uvmdealloc+0x26>

00000000800012ee <uvmalloc>:
  if (newsz < oldsz)
    800012ee:	0ab66163          	bltu	a2,a1,80001390 <uvmalloc+0xa2>
{
    800012f2:	715d                	addi	sp,sp,-80
    800012f4:	e486                	sd	ra,72(sp)
    800012f6:	e0a2                	sd	s0,64(sp)
    800012f8:	f84a                	sd	s2,48(sp)
    800012fa:	f052                	sd	s4,32(sp)
    800012fc:	ec56                	sd	s5,24(sp)
    800012fe:	e45e                	sd	s7,8(sp)
    80001300:	0880                	addi	s0,sp,80
    80001302:	8aaa                	mv	s5,a0
    80001304:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001306:	6785                	lui	a5,0x1
    80001308:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000130a:	95be                	add	a1,a1,a5
    8000130c:	77fd                	lui	a5,0xfffff
    8000130e:	00f5f933          	and	s2,a1,a5
    80001312:	8bca                	mv	s7,s2
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001314:	08c97063          	bgeu	s2,a2,80001394 <uvmalloc+0xa6>
    80001318:	fc26                	sd	s1,56(sp)
    8000131a:	f44e                	sd	s3,40(sp)
    8000131c:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    8000131e:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001320:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80001324:	82bff0ef          	jal	80000b4e <kalloc>
    80001328:	84aa                	mv	s1,a0
    if (mem == 0) {
    8000132a:	c50d                	beqz	a0,80001354 <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    8000132c:	864e                	mv	a2,s3
    8000132e:	4581                	li	a1,0
    80001330:	9b9ff0ef          	jal	80000ce8 <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80001334:	875a                	mv	a4,s6
    80001336:	86a6                	mv	a3,s1
    80001338:	864e                	mv	a2,s3
    8000133a:	85ca                	mv	a1,s2
    8000133c:	8556                	mv	a0,s5
    8000133e:	d15ff0ef          	jal	80001052 <mappages>
    80001342:	e915                	bnez	a0,80001376 <uvmalloc+0x88>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80001344:	994e                	add	s2,s2,s3
    80001346:	fd496fe3          	bltu	s2,s4,80001324 <uvmalloc+0x36>
  return newsz;
    8000134a:	8552                	mv	a0,s4
    8000134c:	74e2                	ld	s1,56(sp)
    8000134e:	79a2                	ld	s3,40(sp)
    80001350:	6b42                	ld	s6,16(sp)
    80001352:	a811                	j	80001366 <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    80001354:	865e                	mv	a2,s7
    80001356:	85ca                	mv	a1,s2
    80001358:	8556                	mv	a0,s5
    8000135a:	f51ff0ef          	jal	800012aa <uvmdealloc>
      return 0;
    8000135e:	4501                	li	a0,0
    80001360:	74e2                	ld	s1,56(sp)
    80001362:	79a2                	ld	s3,40(sp)
    80001364:	6b42                	ld	s6,16(sp)
}
    80001366:	60a6                	ld	ra,72(sp)
    80001368:	6406                	ld	s0,64(sp)
    8000136a:	7942                	ld	s2,48(sp)
    8000136c:	7a02                	ld	s4,32(sp)
    8000136e:	6ae2                	ld	s5,24(sp)
    80001370:	6ba2                	ld	s7,8(sp)
    80001372:	6161                	addi	sp,sp,80
    80001374:	8082                	ret
      kfree(mem);
    80001376:	8526                	mv	a0,s1
    80001378:	eeeff0ef          	jal	80000a66 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    8000137c:	865e                	mv	a2,s7
    8000137e:	85ca                	mv	a1,s2
    80001380:	8556                	mv	a0,s5
    80001382:	f29ff0ef          	jal	800012aa <uvmdealloc>
      return 0;
    80001386:	4501                	li	a0,0
    80001388:	74e2                	ld	s1,56(sp)
    8000138a:	79a2                	ld	s3,40(sp)
    8000138c:	6b42                	ld	s6,16(sp)
    8000138e:	bfe1                	j	80001366 <uvmalloc+0x78>
    return oldsz;
    80001390:	852e                	mv	a0,a1
}
    80001392:	8082                	ret
  return newsz;
    80001394:	8532                	mv	a0,a2
    80001396:	bfc1                	j	80001366 <uvmalloc+0x78>

0000000080001398 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    80001398:	7179                	addi	sp,sp,-48
    8000139a:	f406                	sd	ra,40(sp)
    8000139c:	f022                	sd	s0,32(sp)
    8000139e:	ec26                	sd	s1,24(sp)
    800013a0:	e84a                	sd	s2,16(sp)
    800013a2:	e44e                	sd	s3,8(sp)
    800013a4:	1800                	addi	s0,sp,48
    800013a6:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    800013a8:	84aa                	mv	s1,a0
    800013aa:	6905                	lui	s2,0x1
    800013ac:	992a                	add	s2,s2,a0
    800013ae:	a811                	j	800013c2 <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if (pte & PTE_V) {
      panic("freewalk: leaf");
    800013b0:	00007517          	auipc	a0,0x7
    800013b4:	d8850513          	addi	a0,a0,-632 # 80008138 <etext+0x138>
    800013b8:	c7cff0ef          	jal	80000834 <panic>
  for (int i = 0; i < 512; i++) {
    800013bc:	04a1                	addi	s1,s1,8
    800013be:	03248163          	beq	s1,s2,800013e0 <freewalk+0x48>
    pte_t pte = pagetable[i];
    800013c2:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    800013c4:	0017f713          	andi	a4,a5,1
    800013c8:	db75                	beqz	a4,800013bc <freewalk+0x24>
    800013ca:	00e7f713          	andi	a4,a5,14
    800013ce:	f36d                	bnez	a4,800013b0 <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    800013d0:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800013d2:	00c79513          	slli	a0,a5,0xc
    800013d6:	fc3ff0ef          	jal	80001398 <freewalk>
      pagetable[i] = 0;
    800013da:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    800013de:	bff9                	j	800013bc <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
    800013e0:	854e                	mv	a0,s3
    800013e2:	e84ff0ef          	jal	80000a66 <kfree>
}
    800013e6:	70a2                	ld	ra,40(sp)
    800013e8:	7402                	ld	s0,32(sp)
    800013ea:	64e2                	ld	s1,24(sp)
    800013ec:	6942                	ld	s2,16(sp)
    800013ee:	69a2                	ld	s3,8(sp)
    800013f0:	6145                	addi	sp,sp,48
    800013f2:	8082                	ret

00000000800013f4 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800013f4:	1101                	addi	sp,sp,-32
    800013f6:	ec06                	sd	ra,24(sp)
    800013f8:	e822                	sd	s0,16(sp)
    800013fa:	e426                	sd	s1,8(sp)
    800013fc:	1000                	addi	s0,sp,32
    800013fe:	84aa                	mv	s1,a0
  if (sz > 0)
    80001400:	e989                	bnez	a1,80001412 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    80001402:	8526                	mv	a0,s1
    80001404:	f95ff0ef          	jal	80001398 <freewalk>
}
    80001408:	60e2                	ld	ra,24(sp)
    8000140a:	6442                	ld	s0,16(sp)
    8000140c:	64a2                	ld	s1,8(sp)
    8000140e:	6105                	addi	sp,sp,32
    80001410:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    80001412:	6785                	lui	a5,0x1
    80001414:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001416:	95be                	add	a1,a1,a5
    80001418:	4685                	li	a3,1
    8000141a:	00c5d613          	srli	a2,a1,0xc
    8000141e:	4581                	li	a1,0
    80001420:	e01ff0ef          	jal	80001220 <uvmunmap>
    80001424:	bff9                	j	80001402 <uvmfree+0xe>

0000000080001426 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    80001426:	ca59                	beqz	a2,800014bc <uvmcopy+0x96>
{
    80001428:	715d                	addi	sp,sp,-80
    8000142a:	e486                	sd	ra,72(sp)
    8000142c:	e0a2                	sd	s0,64(sp)
    8000142e:	fc26                	sd	s1,56(sp)
    80001430:	f84a                	sd	s2,48(sp)
    80001432:	f44e                	sd	s3,40(sp)
    80001434:	f052                	sd	s4,32(sp)
    80001436:	ec56                	sd	s5,24(sp)
    80001438:	e85a                	sd	s6,16(sp)
    8000143a:	e45e                	sd	s7,8(sp)
    8000143c:	0880                	addi	s0,sp,80
    8000143e:	8b2a                	mv	s6,a0
    80001440:	8bae                	mv	s7,a1
    80001442:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    80001444:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    80001446:	6a05                	lui	s4,0x1
    80001448:	a021                	j	80001450 <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    8000144a:	94d2                	add	s1,s1,s4
    8000144c:	0554fc63          	bgeu	s1,s5,800014a4 <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    80001450:	4601                	li	a2,0
    80001452:	85a6                	mv	a1,s1
    80001454:	855a                	mv	a0,s6
    80001456:	b29ff0ef          	jal	80000f7e <walk>
    8000145a:	d965                	beqz	a0,8000144a <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    8000145c:	00053983          	ld	s3,0(a0)
    80001460:	0019f793          	andi	a5,s3,1
    80001464:	d3fd                	beqz	a5,8000144a <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    80001466:	ee8ff0ef          	jal	80000b4e <kalloc>
    8000146a:	892a                	mv	s2,a0
    8000146c:	c11d                	beqz	a0,80001492 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    8000146e:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    80001472:	8652                	mv	a2,s4
    80001474:	05b2                	slli	a1,a1,0xc
    80001476:	8d3ff0ef          	jal	80000d48 <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    8000147a:	3ff9f713          	andi	a4,s3,1023
    8000147e:	86ca                	mv	a3,s2
    80001480:	8652                	mv	a2,s4
    80001482:	85a6                	mv	a1,s1
    80001484:	855e                	mv	a0,s7
    80001486:	bcdff0ef          	jal	80001052 <mappages>
    8000148a:	d161                	beqz	a0,8000144a <uvmcopy+0x24>
      kfree(mem);
    8000148c:	854a                	mv	a0,s2
    8000148e:	dd8ff0ef          	jal	80000a66 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001492:	4685                	li	a3,1
    80001494:	00c4d613          	srli	a2,s1,0xc
    80001498:	4581                	li	a1,0
    8000149a:	855e                	mv	a0,s7
    8000149c:	d85ff0ef          	jal	80001220 <uvmunmap>
  return -1;
    800014a0:	557d                	li	a0,-1
    800014a2:	a011                	j	800014a6 <uvmcopy+0x80>
  return 0;
    800014a4:	4501                	li	a0,0
}
    800014a6:	60a6                	ld	ra,72(sp)
    800014a8:	6406                	ld	s0,64(sp)
    800014aa:	74e2                	ld	s1,56(sp)
    800014ac:	7942                	ld	s2,48(sp)
    800014ae:	79a2                	ld	s3,40(sp)
    800014b0:	7a02                	ld	s4,32(sp)
    800014b2:	6ae2                	ld	s5,24(sp)
    800014b4:	6b42                	ld	s6,16(sp)
    800014b6:	6ba2                	ld	s7,8(sp)
    800014b8:	6161                	addi	sp,sp,80
    800014ba:	8082                	ret
  return 0;
    800014bc:	4501                	li	a0,0
}
    800014be:	8082                	ret

00000000800014c0 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800014c0:	1141                	addi	sp,sp,-16
    800014c2:	e406                	sd	ra,8(sp)
    800014c4:	e022                	sd	s0,0(sp)
    800014c6:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    800014c8:	4601                	li	a2,0
    800014ca:	ab5ff0ef          	jal	80000f7e <walk>
  if (pte == 0)
    800014ce:	c901                	beqz	a0,800014de <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800014d0:	611c                	ld	a5,0(a0)
    800014d2:	9bbd                	andi	a5,a5,-17
    800014d4:	e11c                	sd	a5,0(a0)
}
    800014d6:	60a2                	ld	ra,8(sp)
    800014d8:	6402                	ld	s0,0(sp)
    800014da:	0141                	addi	sp,sp,16
    800014dc:	8082                	ret
    panic("uvmclear");
    800014de:	00007517          	auipc	a0,0x7
    800014e2:	c6a50513          	addi	a0,a0,-918 # 80008148 <etext+0x148>
    800014e6:	b4eff0ef          	jal	80000834 <panic>

00000000800014ea <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    800014ea:	1141                	addi	sp,sp,-16
    800014ec:	e406                	sd	ra,8(sp)
    800014ee:	e022                	sd	s0,0(sp)
    800014f0:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    800014f2:	4601                	li	a2,0
    800014f4:	a8bff0ef          	jal	80000f7e <walk>
  if (pte == 0) {
    800014f8:	c119                	beqz	a0,800014fe <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V) {
    800014fa:	6108                	ld	a0,0(a0)
    800014fc:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    800014fe:	60a2                	ld	ra,8(sp)
    80001500:	6402                	ld	s0,0(sp)
    80001502:	0141                	addi	sp,sp,16
    80001504:	8082                	ret

0000000080001506 <vmfault>:
{
    80001506:	7179                	addi	sp,sp,-48
    80001508:	f406                	sd	ra,40(sp)
    8000150a:	f022                	sd	s0,32(sp)
    8000150c:	e052                	sd	s4,0(sp)
    8000150e:	1800                	addi	s0,sp,48
    return 0;
    80001510:	4a01                	li	s4,0
  if (va >= psz)
    80001512:	00b66863          	bltu	a2,a1,80001522 <vmfault+0x1c>
}
    80001516:	8552                	mv	a0,s4
    80001518:	70a2                	ld	ra,40(sp)
    8000151a:	7402                	ld	s0,32(sp)
    8000151c:	6a02                	ld	s4,0(sp)
    8000151e:	6145                	addi	sp,sp,48
    80001520:	8082                	ret
    80001522:	ec26                	sd	s1,24(sp)
    80001524:	e44e                	sd	s3,8(sp)
    80001526:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    80001528:	77fd                	lui	a5,0xfffff
    8000152a:	00f679b3          	and	s3,a2,a5
  if (ismapped(pagetable, va)) {
    8000152e:	85ce                	mv	a1,s3
    80001530:	fbbff0ef          	jal	800014ea <ismapped>
    return 0;
    80001534:	4a01                	li	s4,0
  if (ismapped(pagetable, va)) {
    80001536:	c501                	beqz	a0,8000153e <vmfault+0x38>
    80001538:	64e2                	ld	s1,24(sp)
    8000153a:	69a2                	ld	s3,8(sp)
    8000153c:	bfe9                	j	80001516 <vmfault+0x10>
    8000153e:	e84a                	sd	s2,16(sp)
  mem = (uint64)kalloc();
    80001540:	e0eff0ef          	jal	80000b4e <kalloc>
    80001544:	892a                	mv	s2,a0
  if (mem == 0)
    80001546:	c915                	beqz	a0,8000157a <vmfault+0x74>
  mem = (uint64)kalloc();
    80001548:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    8000154a:	6605                	lui	a2,0x1
    8000154c:	4581                	li	a1,0
    8000154e:	f9aff0ef          	jal	80000ce8 <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    80001552:	4759                	li	a4,22
    80001554:	86ca                	mv	a3,s2
    80001556:	6605                	lui	a2,0x1
    80001558:	85ce                	mv	a1,s3
    8000155a:	8526                	mv	a0,s1
    8000155c:	af7ff0ef          	jal	80001052 <mappages>
    80001560:	e509                	bnez	a0,8000156a <vmfault+0x64>
    80001562:	64e2                	ld	s1,24(sp)
    80001564:	6942                	ld	s2,16(sp)
    80001566:	69a2                	ld	s3,8(sp)
    80001568:	b77d                	j	80001516 <vmfault+0x10>
    kfree((void *)mem);
    8000156a:	854a                	mv	a0,s2
    8000156c:	cfaff0ef          	jal	80000a66 <kfree>
    return 0;
    80001570:	4a01                	li	s4,0
    80001572:	64e2                	ld	s1,24(sp)
    80001574:	6942                	ld	s2,16(sp)
    80001576:	69a2                	ld	s3,8(sp)
    80001578:	bf79                	j	80001516 <vmfault+0x10>
    8000157a:	64e2                	ld	s1,24(sp)
    8000157c:	6942                	ld	s2,16(sp)
    8000157e:	69a2                	ld	s3,8(sp)
    80001580:	bf59                	j	80001516 <vmfault+0x10>

0000000080001582 <copyout>:
  while (len > 0) {
    80001582:	cf49                	beqz	a4,8000161c <copyout+0x9a>
{
    80001584:	7159                	addi	sp,sp,-112
    80001586:	f486                	sd	ra,104(sp)
    80001588:	f0a2                	sd	s0,96(sp)
    8000158a:	eca6                	sd	s1,88(sp)
    8000158c:	e8ca                	sd	s2,80(sp)
    8000158e:	e4ce                	sd	s3,72(sp)
    80001590:	e0d2                	sd	s4,64(sp)
    80001592:	fc56                	sd	s5,56(sp)
    80001594:	f85a                	sd	s6,48(sp)
    80001596:	f45e                	sd	s7,40(sp)
    80001598:	f062                	sd	s8,32(sp)
    8000159a:	ec66                	sd	s9,24(sp)
    8000159c:	e86a                	sd	s10,16(sp)
    8000159e:	e46e                	sd	s11,8(sp)
    800015a0:	1880                	addi	s0,sp,112
    800015a2:	8baa                	mv	s7,a0
    800015a4:	8dae                	mv	s11,a1
    800015a6:	8a32                	mv	s4,a2
    800015a8:	8b36                	mv	s6,a3
    800015aa:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    800015ac:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    800015ae:	5cfd                	li	s9,-1
    800015b0:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    800015b4:	6c05                	lui	s8,0x1
    800015b6:	a005                	j	800015d6 <copyout+0x54>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    800015b8:	409a0533          	sub	a0,s4,s1
    800015bc:	0009061b          	sext.w	a2,s2
    800015c0:	85da                	mv	a1,s6
    800015c2:	954e                	add	a0,a0,s3
    800015c4:	f84ff0ef          	jal	80000d48 <memmove>
    len -= n;
    800015c8:	412a8ab3          	sub	s5,s5,s2
    src += n;
    800015cc:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    800015ce:	01848a33          	add	s4,s1,s8
  while (len > 0) {
    800015d2:	040a8363          	beqz	s5,80001618 <copyout+0x96>
    va0 = PGROUNDDOWN(dstva);
    800015d6:	01aa74b3          	and	s1,s4,s10
    if (va0 >= MAXVA)
    800015da:	049ce363          	bltu	s9,s1,80001620 <copyout+0x9e>
    pa0 = walkaddr(pagetable, va0);
    800015de:	85a6                	mv	a1,s1
    800015e0:	855e                	mv	a0,s7
    800015e2:	a37ff0ef          	jal	80001018 <walkaddr>
    800015e6:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    800015e8:	e909                	bnez	a0,800015fa <copyout+0x78>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    800015ea:	4681                	li	a3,0
    800015ec:	8626                	mv	a2,s1
    800015ee:	85ee                	mv	a1,s11
    800015f0:	855e                	mv	a0,s7
    800015f2:	f15ff0ef          	jal	80001506 <vmfault>
    800015f6:	89aa                	mv	s3,a0
    800015f8:	c521                	beqz	a0,80001640 <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    800015fa:	4601                	li	a2,0
    800015fc:	85a6                	mv	a1,s1
    800015fe:	855e                	mv	a0,s7
    80001600:	97fff0ef          	jal	80000f7e <walk>
    if ((*pte & PTE_W) == 0)
    80001604:	611c                	ld	a5,0(a0)
    80001606:	8b91                	andi	a5,a5,4
    80001608:	cf95                	beqz	a5,80001644 <copyout+0xc2>
    n = PGSIZE - (dstva - va0);
    8000160a:	41448933          	sub	s2,s1,s4
    8000160e:	9962                	add	s2,s2,s8
    if (n > len)
    80001610:	fb2af4e3          	bgeu	s5,s2,800015b8 <copyout+0x36>
    80001614:	8956                	mv	s2,s5
    80001616:	b74d                	j	800015b8 <copyout+0x36>
  return 0;
    80001618:	4501                	li	a0,0
    8000161a:	a021                	j	80001622 <copyout+0xa0>
    8000161c:	4501                	li	a0,0
}
    8000161e:	8082                	ret
      return -1;
    80001620:	557d                	li	a0,-1
}
    80001622:	70a6                	ld	ra,104(sp)
    80001624:	7406                	ld	s0,96(sp)
    80001626:	64e6                	ld	s1,88(sp)
    80001628:	6946                	ld	s2,80(sp)
    8000162a:	69a6                	ld	s3,72(sp)
    8000162c:	6a06                	ld	s4,64(sp)
    8000162e:	7ae2                	ld	s5,56(sp)
    80001630:	7b42                	ld	s6,48(sp)
    80001632:	7ba2                	ld	s7,40(sp)
    80001634:	7c02                	ld	s8,32(sp)
    80001636:	6ce2                	ld	s9,24(sp)
    80001638:	6d42                	ld	s10,16(sp)
    8000163a:	6da2                	ld	s11,8(sp)
    8000163c:	6165                	addi	sp,sp,112
    8000163e:	8082                	ret
        return -1;
    80001640:	557d                	li	a0,-1
    80001642:	b7c5                	j	80001622 <copyout+0xa0>
      return -1;
    80001644:	557d                	li	a0,-1
    80001646:	bff1                	j	80001622 <copyout+0xa0>

0000000080001648 <copyin>:
  while (len > 0) {
    80001648:	cf41                	beqz	a4,800016e0 <copyin+0x98>
{
    8000164a:	711d                	addi	sp,sp,-96
    8000164c:	ec86                	sd	ra,88(sp)
    8000164e:	e8a2                	sd	s0,80(sp)
    80001650:	e4a6                	sd	s1,72(sp)
    80001652:	e0ca                	sd	s2,64(sp)
    80001654:	fc4e                	sd	s3,56(sp)
    80001656:	f852                	sd	s4,48(sp)
    80001658:	f456                	sd	s5,40(sp)
    8000165a:	f05a                	sd	s6,32(sp)
    8000165c:	ec5e                	sd	s7,24(sp)
    8000165e:	e862                	sd	s8,16(sp)
    80001660:	e466                	sd	s9,8(sp)
    80001662:	e06a                	sd	s10,0(sp)
    80001664:	1080                	addi	s0,sp,96
    80001666:	8baa                	mv	s7,a0
    80001668:	8cae                	mv	s9,a1
    8000166a:	8ab2                	mv	s5,a2
    8000166c:	8936                	mv	s2,a3
    8000166e:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80001670:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001672:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    80001674:	6b05                	lui	s6,0x1
    80001676:	a035                	j	800016a2 <copyin+0x5a>
    80001678:	412984b3          	sub	s1,s3,s2
    8000167c:	94da                	add	s1,s1,s6
    if (n > len)
    8000167e:	009a7363          	bgeu	s4,s1,80001684 <copyin+0x3c>
    80001682:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001684:	413905b3          	sub	a1,s2,s3
    80001688:	0004861b          	sext.w	a2,s1
    8000168c:	95aa                	add	a1,a1,a0
    8000168e:	8556                	mv	a0,s5
    80001690:	eb8ff0ef          	jal	80000d48 <memmove>
    len -= n;
    80001694:	409a0a33          	sub	s4,s4,s1
    dst += n;
    80001698:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    8000169a:	01698933          	add	s2,s3,s6
  while (len > 0) {
    8000169e:	020a0263          	beqz	s4,800016c2 <copyin+0x7a>
    va0 = PGROUNDDOWN(srcva);
    800016a2:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    800016a6:	85ce                	mv	a1,s3
    800016a8:	855e                	mv	a0,s7
    800016aa:	96fff0ef          	jal	80001018 <walkaddr>
    if (pa0 == 0) {
    800016ae:	f569                	bnez	a0,80001678 <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016b0:	86ea                	mv	a3,s10
    800016b2:	864e                	mv	a2,s3
    800016b4:	85e6                	mv	a1,s9
    800016b6:	855e                	mv	a0,s7
    800016b8:	e4fff0ef          	jal	80001506 <vmfault>
    800016bc:	fd55                	bnez	a0,80001678 <copyin+0x30>
        return -1;
    800016be:	557d                	li	a0,-1
    800016c0:	a011                	j	800016c4 <copyin+0x7c>
  return 0;
    800016c2:	4501                	li	a0,0
}
    800016c4:	60e6                	ld	ra,88(sp)
    800016c6:	6446                	ld	s0,80(sp)
    800016c8:	64a6                	ld	s1,72(sp)
    800016ca:	6906                	ld	s2,64(sp)
    800016cc:	79e2                	ld	s3,56(sp)
    800016ce:	7a42                	ld	s4,48(sp)
    800016d0:	7aa2                	ld	s5,40(sp)
    800016d2:	7b02                	ld	s6,32(sp)
    800016d4:	6be2                	ld	s7,24(sp)
    800016d6:	6c42                	ld	s8,16(sp)
    800016d8:	6ca2                	ld	s9,8(sp)
    800016da:	6d02                	ld	s10,0(sp)
    800016dc:	6125                	addi	sp,sp,96
    800016de:	8082                	ret
  return 0;
    800016e0:	4501                	li	a0,0
}
    800016e2:	8082                	ret

00000000800016e4 <copyinstr>:
  while (got_null == 0 && max > 0) {
    800016e4:	c769                	beqz	a4,800017ae <copyinstr+0xca>
{
    800016e6:	711d                	addi	sp,sp,-96
    800016e8:	ec86                	sd	ra,88(sp)
    800016ea:	e8a2                	sd	s0,80(sp)
    800016ec:	e4a6                	sd	s1,72(sp)
    800016ee:	e0ca                	sd	s2,64(sp)
    800016f0:	fc4e                	sd	s3,56(sp)
    800016f2:	f852                	sd	s4,48(sp)
    800016f4:	f456                	sd	s5,40(sp)
    800016f6:	f05a                	sd	s6,32(sp)
    800016f8:	ec5e                	sd	s7,24(sp)
    800016fa:	e862                	sd	s8,16(sp)
    800016fc:	e466                	sd	s9,8(sp)
    800016fe:	1080                	addi	s0,sp,96
    80001700:	8b2a                	mv	s6,a0
    80001702:	8c2e                	mv	s8,a1
    80001704:	89b2                	mv	s3,a2
    80001706:	84b6                	mv	s1,a3
    80001708:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    8000170a:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    8000170c:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    8000170e:	6a85                	lui	s5,0x1
    80001710:	a881                	j	80001760 <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001712:	86e6                	mv	a3,s9
    80001714:	864a                	mv	a2,s2
    80001716:	85e2                	mv	a1,s8
    80001718:	855a                	mv	a0,s6
    8000171a:	dedff0ef          	jal	80001506 <vmfault>
    8000171e:	e921                	bnez	a0,8000176e <copyinstr+0x8a>
        return -1;
    80001720:	557d                	li	a0,-1
    80001722:	a801                	j	80001732 <copyinstr+0x4e>
        *dst = '\0';
    80001724:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffda150>
        got_null = 1;
    80001728:	4785                	li	a5,1
  if (got_null) {
    8000172a:	0017c793          	xori	a5,a5,1
    8000172e:	40f0053b          	negw	a0,a5
}
    80001732:	60e6                	ld	ra,88(sp)
    80001734:	6446                	ld	s0,80(sp)
    80001736:	64a6                	ld	s1,72(sp)
    80001738:	6906                	ld	s2,64(sp)
    8000173a:	79e2                	ld	s3,56(sp)
    8000173c:	7a42                	ld	s4,48(sp)
    8000173e:	7aa2                	ld	s5,40(sp)
    80001740:	7b02                	ld	s6,32(sp)
    80001742:	6be2                	ld	s7,24(sp)
    80001744:	6c42                	ld	s8,16(sp)
    80001746:	6ca2                	ld	s9,8(sp)
    80001748:	6125                	addi	sp,sp,96
    8000174a:	8082                	ret
    8000174c:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    80001750:	974e                	add	a4,a4,s3
      --max;
    80001752:	40b70a33          	sub	s4,a4,a1
    srcva = va0 + PGSIZE;
    80001756:	015904b3          	add	s1,s2,s5
  while (got_null == 0 && max > 0) {
    8000175a:	04e58463          	beq	a1,a4,800017a2 <copyinstr+0xbe>
{
    8000175e:	89be                	mv	s3,a5
    va0 = PGROUNDDOWN(srcva);
    80001760:	0174f933          	and	s2,s1,s7
    pa0 = walkaddr(pagetable, va0);
    80001764:	85ca                	mv	a1,s2
    80001766:	855a                	mv	a0,s6
    80001768:	8b1ff0ef          	jal	80001018 <walkaddr>
    if (pa0 == 0) {
    8000176c:	d15d                	beqz	a0,80001712 <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    8000176e:	40990633          	sub	a2,s2,s1
    80001772:	9656                	add	a2,a2,s5
    if (n > max)
    80001774:	00ca7363          	bgeu	s4,a2,8000177a <copyinstr+0x96>
    80001778:	8652                	mv	a2,s4
    while (n > 0) {
    8000177a:	c615                	beqz	a2,800017a6 <copyinstr+0xc2>
    char *p = (char *)(pa0 + (srcva - va0));
    8000177c:	412484b3          	sub	s1,s1,s2
    80001780:	94aa                	add	s1,s1,a0
    80001782:	87ce                	mv	a5,s3
      if (*p == '\0') {
    80001784:	413484b3          	sub	s1,s1,s3
    while (n > 0) {
    80001788:	964e                	add	a2,a2,s3
    8000178a:	85be                	mv	a1,a5
      if (*p == '\0') {
    8000178c:	00f48733          	add	a4,s1,a5
    80001790:	00074683          	lbu	a3,0(a4)
    80001794:	dac1                	beqz	a3,80001724 <copyinstr+0x40>
        *dst = *p;
    80001796:	00d78023          	sb	a3,0(a5)
      dst++;
    8000179a:	0785                	addi	a5,a5,1
    while (n > 0) {
    8000179c:	fec797e3          	bne	a5,a2,8000178a <copyinstr+0xa6>
    800017a0:	b775                	j	8000174c <copyinstr+0x68>
    800017a2:	4781                	li	a5,0
    800017a4:	b759                	j	8000172a <copyinstr+0x46>
    srcva = va0 + PGSIZE;
    800017a6:	6485                	lui	s1,0x1
    800017a8:	94ca                	add	s1,s1,s2
    800017aa:	87ce                	mv	a5,s3
    800017ac:	bf4d                	j	8000175e <copyinstr+0x7a>
  int got_null = 0;
    800017ae:	4781                	li	a5,0
  if (got_null) {
    800017b0:	0017c793          	xori	a5,a5,1
    800017b4:	40f0053b          	negw	a0,a5
}
    800017b8:	8082                	ret

00000000800017ba <random_100>:
// with a=1664525, c=1013904223, and m=2^32 (uint overflow).
// The increment is odd and a is 1 modulo 4, satisfying the full-period
// conditions for a power-of-two modulus.
uint
random_100(void)
{
    800017ba:	1101                	addi	sp,sp,-32
    800017bc:	ec06                	sd	ra,24(sp)
    800017be:	e822                	sd	s0,16(sp)
    800017c0:	e426                	sd	s1,8(sp)
    800017c2:	1000                	addi	s0,sp,32
  uint result;

  acquire(&random_lock);
    800017c4:	00012517          	auipc	a0,0x12
    800017c8:	ea450513          	addi	a0,a0,-348 # 80013668 <random_lock>
    800017cc:	c5cff0ef          	jal	80000c28 <acquire>

  random_seed = 1664525U * random_seed + 1013904223U;
    800017d0:	0000a717          	auipc	a4,0xa
    800017d4:	d4870713          	addi	a4,a4,-696 # 8000b518 <random_seed>
    800017d8:	4314                	lw	a3,0(a4)
    800017da:	001967b7          	lui	a5,0x196
    800017de:	60d7879b          	addiw	a5,a5,1549 # 19660d <_entry-0x7fe699f3>
    800017e2:	02d787bb          	mulw	a5,a5,a3
    800017e6:	3c6ef4b7          	lui	s1,0x3c6ef
    800017ea:	35f4849b          	addiw	s1,s1,863 # 3c6ef35f <_entry-0x43910ca1>
    800017ee:	9cbd                	addw	s1,s1,a5
    800017f0:	c304                	sw	s1,0(a4)

  result = random_seed % 100;

  release(&random_lock);
    800017f2:	00012517          	auipc	a0,0x12
    800017f6:	e7650513          	addi	a0,a0,-394 # 80013668 <random_lock>
    800017fa:	cb6ff0ef          	jal	80000cb0 <release>
  result = random_seed % 100;
    800017fe:	02049793          	slli	a5,s1,0x20
    80001802:	9381                	srli	a5,a5,0x20
    80001804:	51eb8737          	lui	a4,0x51eb8
    80001808:	51f70713          	addi	a4,a4,1311 # 51eb851f <_entry-0x2e147ae1>
    8000180c:	02e787b3          	mul	a5,a5,a4
    80001810:	9395                	srli	a5,a5,0x25
    80001812:	06400513          	li	a0,100
    80001816:	02f5053b          	mulw	a0,a0,a5

  return result;
}
    8000181a:	40a4853b          	subw	a0,s1,a0
    8000181e:	60e2                	ld	ra,24(sp)
    80001820:	6442                	ld	s0,16(sp)
    80001822:	64a2                	ld	s1,8(sp)
    80001824:	6105                	addi	sp,sp,32
    80001826:	8082                	ret

0000000080001828 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80001828:	715d                	addi	sp,sp,-80
    8000182a:	e486                	sd	ra,72(sp)
    8000182c:	e0a2                	sd	s0,64(sp)
    8000182e:	fc26                	sd	s1,56(sp)
    80001830:	f84a                	sd	s2,48(sp)
    80001832:	f44e                	sd	s3,40(sp)
    80001834:	f052                	sd	s4,32(sp)
    80001836:	ec56                	sd	s5,24(sp)
    80001838:	e85a                	sd	s6,16(sp)
    8000183a:	e45e                	sd	s7,8(sp)
    8000183c:	e062                	sd	s8,0(sp)
    8000183e:	0880                	addi	s0,sp,80
    80001840:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80001842:	00012497          	auipc	s1,0x12
    80001846:	28e48493          	addi	s1,s1,654 # 80013ad0 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    8000184a:	8c26                	mv	s8,s1
    8000184c:	aaaab7b7          	lui	a5,0xaaaab
    80001850:	aab78793          	addi	a5,a5,-1365 # ffffffffaaaaaaab <end+0xffffffff2aa85bfb>
    80001854:	02079993          	slli	s3,a5,0x20
    80001858:	99be                	add	s3,s3,a5
    8000185a:	04000937          	lui	s2,0x4000
    8000185e:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001860:	0932                	slli	s2,s2,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001862:	4b99                	li	s7,6
    80001864:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    80001866:	00018a97          	auipc	s5,0x18
    8000186a:	26aa8a93          	addi	s5,s5,618 # 80019ad0 <tickslock>
    char *pa = kalloc();
    8000186e:	ae0ff0ef          	jal	80000b4e <kalloc>
    80001872:	862a                	mv	a2,a0
    if (pa == 0)
    80001874:	c121                	beqz	a0,800018b4 <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int)(p - proc));
    80001876:	418485b3          	sub	a1,s1,s8
    8000187a:	859d                	srai	a1,a1,0x7
    8000187c:	033585b3          	mul	a1,a1,s3
    80001880:	05b6                	slli	a1,a1,0xd
    80001882:	6789                	lui	a5,0x2
    80001884:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001886:	875e                	mv	a4,s7
    80001888:	86da                	mv	a3,s6
    8000188a:	40b905b3          	sub	a1,s2,a1
    8000188e:	8552                	mv	a0,s4
    80001890:	879ff0ef          	jal	80001108 <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001894:	18048493          	addi	s1,s1,384
    80001898:	fd549be3          	bne	s1,s5,8000186e <proc_mapstacks+0x46>
  }
}
    8000189c:	60a6                	ld	ra,72(sp)
    8000189e:	6406                	ld	s0,64(sp)
    800018a0:	74e2                	ld	s1,56(sp)
    800018a2:	7942                	ld	s2,48(sp)
    800018a4:	79a2                	ld	s3,40(sp)
    800018a6:	7a02                	ld	s4,32(sp)
    800018a8:	6ae2                	ld	s5,24(sp)
    800018aa:	6b42                	ld	s6,16(sp)
    800018ac:	6ba2                	ld	s7,8(sp)
    800018ae:	6c02                	ld	s8,0(sp)
    800018b0:	6161                	addi	sp,sp,80
    800018b2:	8082                	ret
      panic("kalloc");
    800018b4:	00007517          	auipc	a0,0x7
    800018b8:	8a450513          	addi	a0,a0,-1884 # 80008158 <etext+0x158>
    800018bc:	f79fe0ef          	jal	80000834 <panic>

00000000800018c0 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    800018c0:	7139                	addi	sp,sp,-64
    800018c2:	fc06                	sd	ra,56(sp)
    800018c4:	f822                	sd	s0,48(sp)
    800018c6:	f426                	sd	s1,40(sp)
    800018c8:	f04a                	sd	s2,32(sp)
    800018ca:	ec4e                	sd	s3,24(sp)
    800018cc:	e852                	sd	s4,16(sp)
    800018ce:	e456                	sd	s5,8(sp)
    800018d0:	e05a                	sd	s6,0(sp)
    800018d2:	0080                	addi	s0,sp,64
  initlock(&random_lock, "random");
    800018d4:	00007597          	auipc	a1,0x7
    800018d8:	88c58593          	addi	a1,a1,-1908 # 80008160 <etext+0x160>
    800018dc:	00012517          	auipc	a0,0x12
    800018e0:	d8c50513          	addi	a0,a0,-628 # 80013668 <random_lock>
    800018e4:	ac4ff0ef          	jal	80000ba8 <initlock>

  random_init();

  struct proc *p;

  initlock(&pid_lock, "nextpid");
    800018e8:	00007597          	auipc	a1,0x7
    800018ec:	88058593          	addi	a1,a1,-1920 # 80008168 <etext+0x168>
    800018f0:	00012517          	auipc	a0,0x12
    800018f4:	d9050513          	addi	a0,a0,-624 # 80013680 <pid_lock>
    800018f8:	ab0ff0ef          	jal	80000ba8 <initlock>
  initlock(&wait_lock, "wait_lock");
    800018fc:	00007597          	auipc	a1,0x7
    80001900:	87458593          	addi	a1,a1,-1932 # 80008170 <etext+0x170>
    80001904:	00012517          	auipc	a0,0x12
    80001908:	d9450513          	addi	a0,a0,-620 # 80013698 <wait_lock>
    8000190c:	a9cff0ef          	jal	80000ba8 <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001910:	00012497          	auipc	s1,0x12
    80001914:	1c048493          	addi	s1,s1,448 # 80013ad0 <proc>
    initlock(&p->lock, "proc");
    80001918:	00007b17          	auipc	s6,0x7
    8000191c:	868b0b13          	addi	s6,s6,-1944 # 80008180 <etext+0x180>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    80001920:	8aa6                	mv	s5,s1
    80001922:	aaaab7b7          	lui	a5,0xaaaab
    80001926:	aab78793          	addi	a5,a5,-1365 # ffffffffaaaaaaab <end+0xffffffff2aa85bfb>
    8000192a:	02079993          	slli	s3,a5,0x20
    8000192e:	99be                	add	s3,s3,a5
    80001930:	04000937          	lui	s2,0x4000
    80001934:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001936:	0932                	slli	s2,s2,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    80001938:	00018a17          	auipc	s4,0x18
    8000193c:	198a0a13          	addi	s4,s4,408 # 80019ad0 <tickslock>
    initlock(&p->lock, "proc");
    80001940:	85da                	mv	a1,s6
    80001942:	01848513          	addi	a0,s1,24
    80001946:	a62ff0ef          	jal	80000ba8 <initlock>
    p->state = UNUSED;
    8000194a:	0204a823          	sw	zero,48(s1)
    p->kstack = KSTACK((int)(p - proc));
    8000194e:	415487b3          	sub	a5,s1,s5
    80001952:	879d                	srai	a5,a5,0x7
    80001954:	033787b3          	mul	a5,a5,s3
    80001958:	07b6                	slli	a5,a5,0xd
    8000195a:	6709                	lui	a4,0x2
    8000195c:	9fb9                	addw	a5,a5,a4
    8000195e:	40f907b3          	sub	a5,s2,a5
    80001962:	ecbc                	sd	a5,88(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    80001964:	18048493          	addi	s1,s1,384
    80001968:	fd449ce3          	bne	s1,s4,80001940 <procinit+0x80>
  }
}
    8000196c:	70e2                	ld	ra,56(sp)
    8000196e:	7442                	ld	s0,48(sp)
    80001970:	74a2                	ld	s1,40(sp)
    80001972:	7902                	ld	s2,32(sp)
    80001974:	69e2                	ld	s3,24(sp)
    80001976:	6a42                	ld	s4,16(sp)
    80001978:	6aa2                	ld	s5,8(sp)
    8000197a:	6b02                	ld	s6,0(sp)
    8000197c:	6121                	addi	sp,sp,64
    8000197e:	8082                	ret

0000000080001980 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001980:	1141                	addi	sp,sp,-16
    80001982:	e406                	sd	ra,8(sp)
    80001984:	e022                	sd	s0,0(sp)
    80001986:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    80001988:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    8000198a:	2501                	sext.w	a0,a0
    8000198c:	60a2                	ld	ra,8(sp)
    8000198e:	6402                	ld	s0,0(sp)
    80001990:	0141                	addi	sp,sp,16
    80001992:	8082                	ret

0000000080001994 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    80001994:	1141                	addi	sp,sp,-16
    80001996:	e406                	sd	ra,8(sp)
    80001998:	e022                	sd	s0,0(sp)
    8000199a:	0800                	addi	s0,sp,16
    8000199c:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    8000199e:	2781                	sext.w	a5,a5
    800019a0:	079e                	slli	a5,a5,0x7
  return c;
}
    800019a2:	00012517          	auipc	a0,0x12
    800019a6:	d0e50513          	addi	a0,a0,-754 # 800136b0 <cpus>
    800019aa:	953e                	add	a0,a0,a5
    800019ac:	60a2                	ld	ra,8(sp)
    800019ae:	6402                	ld	s0,0(sp)
    800019b0:	0141                	addi	sp,sp,16
    800019b2:	8082                	ret

00000000800019b4 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    800019b4:	1101                	addi	sp,sp,-32
    800019b6:	ec06                	sd	ra,24(sp)
    800019b8:	e822                	sd	s0,16(sp)
    800019ba:	e426                	sd	s1,8(sp)
    800019bc:	1000                	addi	s0,sp,32
  push_off();
    800019be:	a30ff0ef          	jal	80000bee <push_off>
    800019c2:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    800019c4:	2781                	sext.w	a5,a5
    800019c6:	079e                	slli	a5,a5,0x7
    800019c8:	00012717          	auipc	a4,0x12
    800019cc:	ca070713          	addi	a4,a4,-864 # 80013668 <random_lock>
    800019d0:	97ba                	add	a5,a5,a4
    800019d2:	67bc                	ld	a5,72(a5)
    800019d4:	84be                	mv	s1,a5
  pop_off();
    800019d6:	a92ff0ef          	jal	80000c68 <pop_off>
  return p;
}
    800019da:	8526                	mv	a0,s1
    800019dc:	60e2                	ld	ra,24(sp)
    800019de:	6442                	ld	s0,16(sp)
    800019e0:	64a2                	ld	s1,8(sp)
    800019e2:	6105                	addi	sp,sp,32
    800019e4:	8082                	ret

00000000800019e6 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    800019e6:	7179                	addi	sp,sp,-48
    800019e8:	f406                	sd	ra,40(sp)
    800019ea:	f022                	sd	s0,32(sp)
    800019ec:	ec26                	sd	s1,24(sp)
    800019ee:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    800019f0:	fc5ff0ef          	jal	800019b4 <myproc>
    800019f4:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    800019f6:	0561                	addi	a0,a0,24
    800019f8:	ab8ff0ef          	jal	80000cb0 <release>

  if (first) {
    800019fc:	0000a797          	auipc	a5,0xa
    80001a00:	b147a783          	lw	a5,-1260(a5) # 8000b510 <first.1>
    80001a04:	cf85                	beqz	a5,80001a3c <forkret+0x56>
    first = 0;
    80001a06:	0000a797          	auipc	a5,0xa
    80001a0a:	b007a523          	sw	zero,-1270(a5) # 8000b510 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001a0e:	4505                	li	a0,1
    80001a10:	35a020ef          	jal	80003d6a <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    80001a14:	00006797          	auipc	a5,0x6
    80001a18:	77478793          	addi	a5,a5,1908 # 80008188 <etext+0x188>
    80001a1c:	fcf43823          	sd	a5,-48(s0)
    80001a20:	fc043c23          	sd	zero,-40(s0)
    80001a24:	fd040593          	addi	a1,s0,-48
    80001a28:	853e                	mv	a0,a5
    80001a2a:	5f4030ef          	jal	8000501e <kexec>
    80001a2e:	78bc                	ld	a5,112(s1)
    80001a30:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80001a32:	78bc                	ld	a5,112(s1)
    80001a34:	7bb8                	ld	a4,112(a5)
    80001a36:	57fd                	li	a5,-1
    80001a38:	02f70d63          	beq	a4,a5,80001a72 <forkret+0x8c>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001a3c:	1d4010ef          	jal	80002c10 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001a40:	74a8                	ld	a0,104(s1)
    80001a42:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001a44:	04000737          	lui	a4,0x4000
    80001a48:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001a4a:	0732                	slli	a4,a4,0xc
    80001a4c:	00005797          	auipc	a5,0x5
    80001a50:	65078793          	addi	a5,a5,1616 # 8000709c <userret>
    80001a54:	00005697          	auipc	a3,0x5
    80001a58:	5ac68693          	addi	a3,a3,1452 # 80007000 <_trampoline>
    80001a5c:	8f95                	sub	a5,a5,a3
    80001a5e:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001a60:	577d                	li	a4,-1
    80001a62:	177e                	slli	a4,a4,0x3f
    80001a64:	8d59                	or	a0,a0,a4
    80001a66:	9782                	jalr	a5
}
    80001a68:	70a2                	ld	ra,40(sp)
    80001a6a:	7402                	ld	s0,32(sp)
    80001a6c:	64e2                	ld	s1,24(sp)
    80001a6e:	6145                	addi	sp,sp,48
    80001a70:	8082                	ret
      panic("exec");
    80001a72:	00006517          	auipc	a0,0x6
    80001a76:	71e50513          	addi	a0,a0,1822 # 80008190 <etext+0x190>
    80001a7a:	dbbfe0ef          	jal	80000834 <panic>

0000000080001a7e <allocpid>:
{
    80001a7e:	1101                	addi	sp,sp,-32
    80001a80:	ec06                	sd	ra,24(sp)
    80001a82:	e822                	sd	s0,16(sp)
    80001a84:	e426                	sd	s1,8(sp)
    80001a86:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001a88:	00012517          	auipc	a0,0x12
    80001a8c:	bf850513          	addi	a0,a0,-1032 # 80013680 <pid_lock>
    80001a90:	998ff0ef          	jal	80000c28 <acquire>
  pid = nextpid;
    80001a94:	0000a797          	auipc	a5,0xa
    80001a98:	a8078793          	addi	a5,a5,-1408 # 8000b514 <nextpid>
    80001a9c:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001a9e:	0014871b          	addiw	a4,s1,1
    80001aa2:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001aa4:	00012517          	auipc	a0,0x12
    80001aa8:	bdc50513          	addi	a0,a0,-1060 # 80013680 <pid_lock>
    80001aac:	a04ff0ef          	jal	80000cb0 <release>
}
    80001ab0:	8526                	mv	a0,s1
    80001ab2:	60e2                	ld	ra,24(sp)
    80001ab4:	6442                	ld	s0,16(sp)
    80001ab6:	64a2                	ld	s1,8(sp)
    80001ab8:	6105                	addi	sp,sp,32
    80001aba:	8082                	ret

0000000080001abc <proc_pagetable>:
{
    80001abc:	1101                	addi	sp,sp,-32
    80001abe:	ec06                	sd	ra,24(sp)
    80001ac0:	e822                	sd	s0,16(sp)
    80001ac2:	e426                	sd	s1,8(sp)
    80001ac4:	e04a                	sd	s2,0(sp)
    80001ac6:	1000                	addi	s0,sp,32
    80001ac8:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001aca:	f30ff0ef          	jal	800011fa <uvmcreate>
    80001ace:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001ad0:	cd05                	beqz	a0,80001b08 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80001ad2:	4729                	li	a4,10
    80001ad4:	00005697          	auipc	a3,0x5
    80001ad8:	52c68693          	addi	a3,a3,1324 # 80007000 <_trampoline>
    80001adc:	6605                	lui	a2,0x1
    80001ade:	040005b7          	lui	a1,0x4000
    80001ae2:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ae4:	05b2                	slli	a1,a1,0xc
    80001ae6:	d6cff0ef          	jal	80001052 <mappages>
    80001aea:	02054663          	bltz	a0,80001b16 <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001aee:	4719                	li	a4,6
    80001af0:	07093683          	ld	a3,112(s2)
    80001af4:	6605                	lui	a2,0x1
    80001af6:	020005b7          	lui	a1,0x2000
    80001afa:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001afc:	05b6                	slli	a1,a1,0xd
    80001afe:	8526                	mv	a0,s1
    80001b00:	d52ff0ef          	jal	80001052 <mappages>
    80001b04:	00054f63          	bltz	a0,80001b22 <proc_pagetable+0x66>
}
    80001b08:	8526                	mv	a0,s1
    80001b0a:	60e2                	ld	ra,24(sp)
    80001b0c:	6442                	ld	s0,16(sp)
    80001b0e:	64a2                	ld	s1,8(sp)
    80001b10:	6902                	ld	s2,0(sp)
    80001b12:	6105                	addi	sp,sp,32
    80001b14:	8082                	ret
    uvmfree(pagetable, 0);
    80001b16:	4581                	li	a1,0
    80001b18:	8526                	mv	a0,s1
    80001b1a:	8dbff0ef          	jal	800013f4 <uvmfree>
    return 0;
    80001b1e:	4481                	li	s1,0
    80001b20:	b7e5                	j	80001b08 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b22:	4681                	li	a3,0
    80001b24:	4605                	li	a2,1
    80001b26:	040005b7          	lui	a1,0x4000
    80001b2a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b2c:	05b2                	slli	a1,a1,0xc
    80001b2e:	8526                	mv	a0,s1
    80001b30:	ef0ff0ef          	jal	80001220 <uvmunmap>
    uvmfree(pagetable, 0);
    80001b34:	4581                	li	a1,0
    80001b36:	8526                	mv	a0,s1
    80001b38:	8bdff0ef          	jal	800013f4 <uvmfree>
    return 0;
    80001b3c:	4481                	li	s1,0
    80001b3e:	b7e9                	j	80001b08 <proc_pagetable+0x4c>

0000000080001b40 <proc_freepagetable>:
{
    80001b40:	1101                	addi	sp,sp,-32
    80001b42:	ec06                	sd	ra,24(sp)
    80001b44:	e822                	sd	s0,16(sp)
    80001b46:	e426                	sd	s1,8(sp)
    80001b48:	e04a                	sd	s2,0(sp)
    80001b4a:	1000                	addi	s0,sp,32
    80001b4c:	84aa                	mv	s1,a0
    80001b4e:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b50:	4681                	li	a3,0
    80001b52:	4605                	li	a2,1
    80001b54:	040005b7          	lui	a1,0x4000
    80001b58:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b5a:	05b2                	slli	a1,a1,0xc
    80001b5c:	ec4ff0ef          	jal	80001220 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001b60:	4681                	li	a3,0
    80001b62:	4605                	li	a2,1
    80001b64:	020005b7          	lui	a1,0x2000
    80001b68:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b6a:	05b6                	slli	a1,a1,0xd
    80001b6c:	8526                	mv	a0,s1
    80001b6e:	eb2ff0ef          	jal	80001220 <uvmunmap>
  uvmfree(pagetable, sz);
    80001b72:	85ca                	mv	a1,s2
    80001b74:	8526                	mv	a0,s1
    80001b76:	87fff0ef          	jal	800013f4 <uvmfree>
}
    80001b7a:	60e2                	ld	ra,24(sp)
    80001b7c:	6442                	ld	s0,16(sp)
    80001b7e:	64a2                	ld	s1,8(sp)
    80001b80:	6902                	ld	s2,0(sp)
    80001b82:	6105                	addi	sp,sp,32
    80001b84:	8082                	ret

0000000080001b86 <freeproc>:
{
    80001b86:	1101                	addi	sp,sp,-32
    80001b88:	ec06                	sd	ra,24(sp)
    80001b8a:	e822                	sd	s0,16(sp)
    80001b8c:	e426                	sd	s1,8(sp)
    80001b8e:	1000                	addi	s0,sp,32
    80001b90:	84aa                	mv	s1,a0
  if (p->trapframe)
    80001b92:	7928                	ld	a0,112(a0)
    80001b94:	c119                	beqz	a0,80001b9a <freeproc+0x14>
    kfree((void *)p->trapframe);
    80001b96:	ed1fe0ef          	jal	80000a66 <kfree>
  p->trapframe = 0;
    80001b9a:	0604b823          	sd	zero,112(s1)
  if (p->pagetable)
    80001b9e:	74a8                	ld	a0,104(s1)
    80001ba0:	c501                	beqz	a0,80001ba8 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001ba2:	70ac                	ld	a1,96(s1)
    80001ba4:	f9dff0ef          	jal	80001b40 <proc_freepagetable>
  p->pagetable = 0;
    80001ba8:	0604b423          	sd	zero,104(s1)
  p->sz = 0;
    80001bac:	0604b023          	sd	zero,96(s1)
  p->pid = 0;
    80001bb0:	0404a423          	sw	zero,72(s1)
  p->name[0] = 0;
    80001bb4:	16048823          	sb	zero,368(s1)
  p->chan = 0;
    80001bb8:	0204bc23          	sd	zero,56(s1)
  p->killed = 0;
    80001bbc:	0404a023          	sw	zero,64(s1)
  p->xstate = 0;
    80001bc0:	0404a223          	sw	zero,68(s1)
  p->state = UNUSED;
    80001bc4:	0204a823          	sw	zero,48(s1)
  p->queue_level = 3;
    80001bc8:	478d                	li	a5,3
    80001bca:	c09c                	sw	a5,0(s1)
  p->queue_entry_time = 0;
    80001bcc:	0004a223          	sw	zero,4(s1)
  p->waiting_time = 0;
    80001bd0:	0004a423          	sw	zero,8(s1)
  p->burst_time = 2;
    80001bd4:	4789                	li	a5,2
    80001bd6:	c4dc                	sw	a5,12(s1)
  p->confidence = 50;
    80001bd8:	03200793          	li	a5,50
    80001bdc:	c89c                	sw	a5,16(s1)
  p->quantum_ticks = 0;
    80001bde:	0004aa23          	sw	zero,20(s1)
}
    80001be2:	60e2                	ld	ra,24(sp)
    80001be4:	6442                	ld	s0,16(sp)
    80001be6:	64a2                	ld	s1,8(sp)
    80001be8:	6105                	addi	sp,sp,32
    80001bea:	8082                	ret

0000000080001bec <allocproc>:
{
    80001bec:	7179                	addi	sp,sp,-48
    80001bee:	f406                	sd	ra,40(sp)
    80001bf0:	f022                	sd	s0,32(sp)
    80001bf2:	ec26                	sd	s1,24(sp)
    80001bf4:	e84a                	sd	s2,16(sp)
    80001bf6:	e44e                	sd	s3,8(sp)
    80001bf8:	1800                	addi	s0,sp,48
  for (p = proc; p < &proc[NPROC]; p++) {
    80001bfa:	00012497          	auipc	s1,0x12
    80001bfe:	ed648493          	addi	s1,s1,-298 # 80013ad0 <proc>
    80001c02:	00018997          	auipc	s3,0x18
    80001c06:	ece98993          	addi	s3,s3,-306 # 80019ad0 <tickslock>
    acquire(&p->lock);
    80001c0a:	01848913          	addi	s2,s1,24
    80001c0e:	854a                	mv	a0,s2
    80001c10:	818ff0ef          	jal	80000c28 <acquire>
    if (p->state == UNUSED) {
    80001c14:	589c                	lw	a5,48(s1)
    80001c16:	cb91                	beqz	a5,80001c2a <allocproc+0x3e>
      release(&p->lock);
    80001c18:	854a                	mv	a0,s2
    80001c1a:	896ff0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001c1e:	18048493          	addi	s1,s1,384
    80001c22:	ff3494e3          	bne	s1,s3,80001c0a <allocproc+0x1e>
  return 0;
    80001c26:	4481                	li	s1,0
    80001c28:	a8b1                	j	80001c84 <allocproc+0x98>
  p->pid = allocpid();
    80001c2a:	e55ff0ef          	jal	80001a7e <allocpid>
    80001c2e:	c4a8                	sw	a0,72(s1)
  p->state = USED;
    80001c30:	4785                	li	a5,1
    80001c32:	d89c                	sw	a5,48(s1)
    p->burst_time = 2;
    80001c34:	4789                	li	a5,2
    80001c36:	c4dc                	sw	a5,12(s1)
    p->confidence = 50;
    80001c38:	03200793          	li	a5,50
    80001c3c:	c89c                	sw	a5,16(s1)
    p->queue_level = 3;
    80001c3e:	478d                	li	a5,3
    80001c40:	c09c                	sw	a5,0(s1)
    p->queue_entry_time = 0;
    80001c42:	0004a223          	sw	zero,4(s1)
    p->waiting_time = 0;
    80001c46:	0004a423          	sw	zero,8(s1)
    p->quantum_ticks = 0;
    80001c4a:	0004aa23          	sw	zero,20(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001c4e:	f01fe0ef          	jal	80000b4e <kalloc>
    80001c52:	89aa                	mv	s3,a0
    80001c54:	f8a8                	sd	a0,112(s1)
    80001c56:	cd1d                	beqz	a0,80001c94 <allocproc+0xa8>
  p->pagetable = proc_pagetable(p);
    80001c58:	8526                	mv	a0,s1
    80001c5a:	e63ff0ef          	jal	80001abc <proc_pagetable>
    80001c5e:	89aa                	mv	s3,a0
    80001c60:	f4a8                	sd	a0,104(s1)
  if (p->pagetable == 0) {
    80001c62:	c129                	beqz	a0,80001ca4 <allocproc+0xb8>
  memset(&p->context, 0, sizeof(p->context));
    80001c64:	07000613          	li	a2,112
    80001c68:	4581                	li	a1,0
    80001c6a:	07848513          	addi	a0,s1,120
    80001c6e:	87aff0ef          	jal	80000ce8 <memset>
  p->context.ra = (uint64)forkret;
    80001c72:	00000797          	auipc	a5,0x0
    80001c76:	d7478793          	addi	a5,a5,-652 # 800019e6 <forkret>
    80001c7a:	fcbc                	sd	a5,120(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001c7c:	6cbc                	ld	a5,88(s1)
    80001c7e:	6705                	lui	a4,0x1
    80001c80:	97ba                	add	a5,a5,a4
    80001c82:	e0dc                	sd	a5,128(s1)
}
    80001c84:	8526                	mv	a0,s1
    80001c86:	70a2                	ld	ra,40(sp)
    80001c88:	7402                	ld	s0,32(sp)
    80001c8a:	64e2                	ld	s1,24(sp)
    80001c8c:	6942                	ld	s2,16(sp)
    80001c8e:	69a2                	ld	s3,8(sp)
    80001c90:	6145                	addi	sp,sp,48
    80001c92:	8082                	ret
    freeproc(p);
    80001c94:	8526                	mv	a0,s1
    80001c96:	ef1ff0ef          	jal	80001b86 <freeproc>
    release(&p->lock);
    80001c9a:	854a                	mv	a0,s2
    80001c9c:	814ff0ef          	jal	80000cb0 <release>
    return 0;
    80001ca0:	84ce                	mv	s1,s3
    80001ca2:	b7cd                	j	80001c84 <allocproc+0x98>
    freeproc(p);
    80001ca4:	8526                	mv	a0,s1
    80001ca6:	ee1ff0ef          	jal	80001b86 <freeproc>
    release(&p->lock);
    80001caa:	854a                	mv	a0,s2
    80001cac:	804ff0ef          	jal	80000cb0 <release>
    return 0;
    80001cb0:	84ce                	mv	s1,s3
    80001cb2:	bfc9                	j	80001c84 <allocproc+0x98>

0000000080001cb4 <get_ticks>:
{
    80001cb4:	1141                	addi	sp,sp,-16
    80001cb6:	e406                	sd	ra,8(sp)
    80001cb8:	e022                	sd	s0,0(sp)
    80001cba:	0800                	addi	s0,sp,16
}
    80001cbc:	0000a517          	auipc	a0,0xa
    80001cc0:	8ac52503          	lw	a0,-1876(a0) # 8000b568 <ticks>
    80001cc4:	60a2                	ld	ra,8(sp)
    80001cc6:	6402                	ld	s0,0(sp)
    80001cc8:	0141                	addi	sp,sp,16
    80001cca:	8082                	ret

0000000080001ccc <ksetmlfq>:
{
    80001ccc:	715d                	addi	sp,sp,-80
    80001cce:	e486                	sd	ra,72(sp)
    80001cd0:	e0a2                	sd	s0,64(sp)
    80001cd2:	fc26                	sd	s1,56(sp)
    80001cd4:	f84a                	sd	s2,48(sp)
    80001cd6:	f052                	sd	s4,32(sp)
    80001cd8:	e85a                	sd	s6,16(sp)
    80001cda:	e45e                	sd	s7,8(sp)
    80001cdc:	0880                	addi	s0,sp,80
    80001cde:	8a2a                	mv	s4,a0
    80001ce0:	84ae                	mv	s1,a1
    80001ce2:	8b2e                	mv	s6,a1
    80001ce4:	8932                	mv	s2,a2
    80001ce6:	8bb2                	mv	s7,a2
  struct proc *caller = myproc();
    80001ce8:	ccdff0ef          	jal	800019b4 <myproc>
  if (pid <= 0 || burst_time <= 0 || confidence < 0 || confidence > 100)
    80001cec:	0014a793          	slti	a5,s1,1
    80001cf0:	06400713          	li	a4,100
    80001cf4:	01273733          	sltu	a4,a4,s2
    80001cf8:	8fd9                	or	a5,a5,a4
    80001cfa:	e3cd                	bnez	a5,80001d9c <ksetmlfq+0xd0>
    80001cfc:	ec56                	sd	s5,24(sp)
    80001cfe:	8aaa                	mv	s5,a0
    80001d00:	09405d63          	blez	s4,80001d9a <ksetmlfq+0xce>
    80001d04:	f44e                	sd	s3,40(sp)
  acquire(&wait_lock);
    80001d06:	00012517          	auipc	a0,0x12
    80001d0a:	99250513          	addi	a0,a0,-1646 # 80013698 <wait_lock>
    80001d0e:	f1bfe0ef          	jal	80000c28 <acquire>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001d12:	00012497          	auipc	s1,0x12
    80001d16:	dbe48493          	addi	s1,s1,-578 # 80013ad0 <proc>
    80001d1a:	00018997          	auipc	s3,0x18
    80001d1e:	db698993          	addi	s3,s3,-586 # 80019ad0 <tickslock>
    80001d22:	a801                	j	80001d32 <ksetmlfq+0x66>
    release(&p->lock);
    80001d24:	854a                	mv	a0,s2
    80001d26:	f8bfe0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001d2a:	18048493          	addi	s1,s1,384
    80001d2e:	05348c63          	beq	s1,s3,80001d86 <ksetmlfq+0xba>
    acquire(&p->lock);
    80001d32:	01848913          	addi	s2,s1,24
    80001d36:	854a                	mv	a0,s2
    80001d38:	ef1fe0ef          	jal	80000c28 <acquire>
    if (p->state != UNUSED && p->state != ZOMBIE && p->pid == pid &&
    80001d3c:	589c                	lw	a5,48(s1)
    80001d3e:	d3fd                	beqz	a5,80001d24 <ksetmlfq+0x58>
    80001d40:	17ed                	addi	a5,a5,-5
    80001d42:	d3ed                	beqz	a5,80001d24 <ksetmlfq+0x58>
    80001d44:	44bc                	lw	a5,72(s1)
    80001d46:	fd479fe3          	bne	a5,s4,80001d24 <ksetmlfq+0x58>
    80001d4a:	009a8563          	beq	s5,s1,80001d54 <ksetmlfq+0x88>
        (p == caller || p->parent == caller)) {
    80001d4e:	68bc                	ld	a5,80(s1)
    80001d50:	fd579ae3          	bne	a5,s5,80001d24 <ksetmlfq+0x58>
      p->burst_time = burst_time;
    80001d54:	0164a623          	sw	s6,12(s1)
      p->confidence = confidence;
    80001d58:	0174a823          	sw	s7,16(s1)
      release(&p->lock);
    80001d5c:	854a                	mv	a0,s2
    80001d5e:	f53fe0ef          	jal	80000cb0 <release>
      release(&wait_lock);
    80001d62:	00012517          	auipc	a0,0x12
    80001d66:	93650513          	addi	a0,a0,-1738 # 80013698 <wait_lock>
    80001d6a:	f47fe0ef          	jal	80000cb0 <release>
      return 0;
    80001d6e:	4501                	li	a0,0
    80001d70:	79a2                	ld	s3,40(sp)
    80001d72:	6ae2                	ld	s5,24(sp)
}
    80001d74:	60a6                	ld	ra,72(sp)
    80001d76:	6406                	ld	s0,64(sp)
    80001d78:	74e2                	ld	s1,56(sp)
    80001d7a:	7942                	ld	s2,48(sp)
    80001d7c:	7a02                	ld	s4,32(sp)
    80001d7e:	6b42                	ld	s6,16(sp)
    80001d80:	6ba2                	ld	s7,8(sp)
    80001d82:	6161                	addi	sp,sp,80
    80001d84:	8082                	ret
  release(&wait_lock);
    80001d86:	00012517          	auipc	a0,0x12
    80001d8a:	91250513          	addi	a0,a0,-1774 # 80013698 <wait_lock>
    80001d8e:	f23fe0ef          	jal	80000cb0 <release>
  return -1;
    80001d92:	557d                	li	a0,-1
    80001d94:	79a2                	ld	s3,40(sp)
    80001d96:	6ae2                	ld	s5,24(sp)
    80001d98:	bff1                	j	80001d74 <ksetmlfq+0xa8>
    80001d9a:	6ae2                	ld	s5,24(sp)
    return -1;
    80001d9c:	557d                	li	a0,-1
    80001d9e:	bfd9                	j	80001d74 <ksetmlfq+0xa8>

0000000080001da0 <mlfq_age_processes>:
{
    80001da0:	715d                	addi	sp,sp,-80
    80001da2:	e486                	sd	ra,72(sp)
    80001da4:	e0a2                	sd	s0,64(sp)
    80001da6:	fc26                	sd	s1,56(sp)
    80001da8:	f84a                	sd	s2,48(sp)
    80001daa:	f44e                	sd	s3,40(sp)
    80001dac:	f052                	sd	s4,32(sp)
    80001dae:	ec56                	sd	s5,24(sp)
    80001db0:	e85a                	sd	s6,16(sp)
    80001db2:	e45e                	sd	s7,8(sp)
    80001db4:	e062                	sd	s8,0(sp)
    80001db6:	0880                	addi	s0,sp,80
  for (p = proc; p < &proc[NPROC]; p++) {
    80001db8:	00012497          	auipc	s1,0x12
    80001dbc:	d3048493          	addi	s1,s1,-720 # 80013ae8 <proc+0x18>
    80001dc0:	00018a17          	auipc	s4,0x18
    80001dc4:	d28a0a13          	addi	s4,s4,-728 # 80019ae8 <bcache>
    if (p->state == RUNNABLE) {
    80001dc8:	498d                	li	s3,3
      if (p->waiting_time >= AGING_THRESHOLD) {
    80001dca:	31f00a93          	li	s5,799
  return ticks;
    80001dce:	00009b17          	auipc	s6,0x9
    80001dd2:	79ab0b13          	addi	s6,s6,1946 # 8000b568 <ticks>
        else if (p->queue_level == QUEUE_MID) {
    80001dd6:	4b89                	li	s7,2
          p->queue_level = QUEUE_HIGH;
    80001dd8:	4c05                	li	s8,1
    80001dda:	a005                	j	80001dfa <mlfq_age_processes+0x5a>
          p->queue_level = QUEUE_MID;
    80001ddc:	ff74a423          	sw	s7,-24(s1)
        p->waiting_time = 0;
    80001de0:	fe092823          	sw	zero,-16(s2)
        p->queue_entry_time = get_ticks();
    80001de4:	000b2783          	lw	a5,0(s6)
    80001de8:	fef92623          	sw	a5,-20(s2)
    release(&p->lock);
    80001dec:	854a                	mv	a0,s2
    80001dee:	ec3fe0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001df2:	18048493          	addi	s1,s1,384
    80001df6:	03448963          	beq	s1,s4,80001e28 <mlfq_age_processes+0x88>
    acquire(&p->lock);
    80001dfa:	8926                	mv	s2,s1
    80001dfc:	8526                	mv	a0,s1
    80001dfe:	e2bfe0ef          	jal	80000c28 <acquire>
    if (p->state == RUNNABLE) {
    80001e02:	4c9c                	lw	a5,24(s1)
    80001e04:	ff3794e3          	bne	a5,s3,80001dec <mlfq_age_processes+0x4c>
      p->waiting_time++;
    80001e08:	ff04a783          	lw	a5,-16(s1)
    80001e0c:	2785                	addiw	a5,a5,1
    80001e0e:	fef4a823          	sw	a5,-16(s1)
      if (p->waiting_time >= AGING_THRESHOLD) {
    80001e12:	fcfafde3          	bgeu	s5,a5,80001dec <mlfq_age_processes+0x4c>
        if (p->queue_level == QUEUE_LOW) {
    80001e16:	fe84a783          	lw	a5,-24(s1)
    80001e1a:	fd3781e3          	beq	a5,s3,80001ddc <mlfq_age_processes+0x3c>
        else if (p->queue_level == QUEUE_MID) {
    80001e1e:	fd7791e3          	bne	a5,s7,80001de0 <mlfq_age_processes+0x40>
          p->queue_level = QUEUE_HIGH;
    80001e22:	ff84a423          	sw	s8,-24(s1)
    80001e26:	bf6d                	j	80001de0 <mlfq_age_processes+0x40>
}
    80001e28:	60a6                	ld	ra,72(sp)
    80001e2a:	6406                	ld	s0,64(sp)
    80001e2c:	74e2                	ld	s1,56(sp)
    80001e2e:	7942                	ld	s2,48(sp)
    80001e30:	79a2                	ld	s3,40(sp)
    80001e32:	7a02                	ld	s4,32(sp)
    80001e34:	6ae2                	ld	s5,24(sp)
    80001e36:	6b42                	ld	s6,16(sp)
    80001e38:	6ba2                	ld	s7,8(sp)
    80001e3a:	6c02                	ld	s8,0(sp)
    80001e3c:	6161                	addi	sp,sp,80
    80001e3e:	8082                	ret

0000000080001e40 <mlfq_timer_should_yield>:
{
    80001e40:	7179                	addi	sp,sp,-48
    80001e42:	f406                	sd	ra,40(sp)
    80001e44:	f022                	sd	s0,32(sp)
    80001e46:	ec26                	sd	s1,24(sp)
    80001e48:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001e4a:	b6bff0ef          	jal	800019b4 <myproc>
    return 1;
    80001e4e:	4485                	li	s1,1
  if (p == 0)
    80001e50:	c90d                	beqz	a0,80001e82 <mlfq_timer_should_yield+0x42>
    80001e52:	e84a                	sd	s2,16(sp)
    80001e54:	e44e                	sd	s3,8(sp)
    80001e56:	892a                	mv	s2,a0
  acquire(&p->lock);
    80001e58:	01850793          	addi	a5,a0,24
    80001e5c:	89be                	mv	s3,a5
    80001e5e:	853e                	mv	a0,a5
    80001e60:	dc9fe0ef          	jal	80000c28 <acquire>
  if (p->queue_level == QUEUE_HIGH) {
    80001e64:	00092783          	lw	a5,0(s2)
    80001e68:	8726                	mv	a4,s1
  else if (p->queue_level == QUEUE_LOW) {
    80001e6a:	ffd78493          	addi	s1,a5,-3
    80001e6e:	009034b3          	snez	s1,s1
  if (p->queue_level == QUEUE_HIGH) {
    80001e72:	00e78e63          	beq	a5,a4,80001e8e <mlfq_timer_should_yield+0x4e>
    80001e76:	2481                	sext.w	s1,s1
  release(&p->lock);
    80001e78:	854e                	mv	a0,s3
    80001e7a:	e37fe0ef          	jal	80000cb0 <release>
    80001e7e:	6942                	ld	s2,16(sp)
    80001e80:	69a2                	ld	s3,8(sp)
}
    80001e82:	8526                	mv	a0,s1
    80001e84:	70a2                	ld	ra,40(sp)
    80001e86:	7402                	ld	s0,32(sp)
    80001e88:	64e2                	ld	s1,24(sp)
    80001e8a:	6145                	addi	sp,sp,48
    80001e8c:	8082                	ret
    p->quantum_ticks++;
    80001e8e:	01492483          	lw	s1,20(s2)
    80001e92:	2485                	addiw	s1,s1,1
    80001e94:	00992a23          	sw	s1,20(s2)
    if (p->quantum_ticks < RR_QUANTUM)
    80001e98:	4791                	li	a5,4
    80001e9a:	0097a4b3          	slt	s1,a5,s1
    80001e9e:	bfe1                	j	80001e76 <mlfq_timer_should_yield+0x36>

0000000080001ea0 <userinit>:
{
    80001ea0:	1101                	addi	sp,sp,-32
    80001ea2:	ec06                	sd	ra,24(sp)
    80001ea4:	e822                	sd	s0,16(sp)
    80001ea6:	e426                	sd	s1,8(sp)
    80001ea8:	1000                	addi	s0,sp,32
  p = allocproc();
    80001eaa:	d43ff0ef          	jal	80001bec <allocproc>
    80001eae:	84aa                	mv	s1,a0
  initproc = p;
    80001eb0:	00009797          	auipc	a5,0x9
    80001eb4:	6aa7b823          	sd	a0,1712(a5) # 8000b560 <initproc>
  p->cwd = namei("/");
    80001eb8:	00006517          	auipc	a0,0x6
    80001ebc:	2e050513          	addi	a0,a0,736 # 80008198 <etext+0x198>
    80001ec0:	408020ef          	jal	800042c8 <namei>
    80001ec4:	16a4b423          	sd	a0,360(s1)
  p->queue_level = 1;
    80001ec8:	4785                	li	a5,1
    80001eca:	c09c                	sw	a5,0(s1)
  p->queue_entry_time = get_ticks();
    80001ecc:	00009797          	auipc	a5,0x9
    80001ed0:	69c7a783          	lw	a5,1692(a5) # 8000b568 <ticks>
    80001ed4:	c0dc                	sw	a5,4(s1)
  p->waiting_time = 0;
    80001ed6:	0004a423          	sw	zero,8(s1)
  p->quantum_ticks = 0;
    80001eda:	0004aa23          	sw	zero,20(s1)
  p->state = RUNNABLE;
    80001ede:	478d                	li	a5,3
    80001ee0:	d89c                	sw	a5,48(s1)
  release(&p->lock);
    80001ee2:	01848513          	addi	a0,s1,24
    80001ee6:	dcbfe0ef          	jal	80000cb0 <release>
}
    80001eea:	60e2                	ld	ra,24(sp)
    80001eec:	6442                	ld	s0,16(sp)
    80001eee:	64a2                	ld	s1,8(sp)
    80001ef0:	6105                	addi	sp,sp,32
    80001ef2:	8082                	ret

0000000080001ef4 <growproc>:
{
    80001ef4:	1101                	addi	sp,sp,-32
    80001ef6:	ec06                	sd	ra,24(sp)
    80001ef8:	e822                	sd	s0,16(sp)
    80001efa:	e426                	sd	s1,8(sp)
    80001efc:	e04a                	sd	s2,0(sp)
    80001efe:	1000                	addi	s0,sp,32
    80001f00:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001f02:	ab3ff0ef          	jal	800019b4 <myproc>
    80001f06:	892a                	mv	s2,a0
  sz = p->sz;
    80001f08:	712c                	ld	a1,96(a0)
  if (n > 0) {
    80001f0a:	02905963          	blez	s1,80001f3c <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001f0e:	00b48633          	add	a2,s1,a1
    80001f12:	020007b7          	lui	a5,0x2000
    80001f16:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001f18:	07b6                	slli	a5,a5,0xd
    80001f1a:	02c7ea63          	bltu	a5,a2,80001f4e <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001f1e:	4691                	li	a3,4
    80001f20:	7528                	ld	a0,104(a0)
    80001f22:	bccff0ef          	jal	800012ee <uvmalloc>
    80001f26:	85aa                	mv	a1,a0
    80001f28:	c50d                	beqz	a0,80001f52 <growproc+0x5e>
  p->sz = sz;
    80001f2a:	06b93023          	sd	a1,96(s2)
  return 0;
    80001f2e:	4501                	li	a0,0
}
    80001f30:	60e2                	ld	ra,24(sp)
    80001f32:	6442                	ld	s0,16(sp)
    80001f34:	64a2                	ld	s1,8(sp)
    80001f36:	6902                	ld	s2,0(sp)
    80001f38:	6105                	addi	sp,sp,32
    80001f3a:	8082                	ret
  } else if (n < 0) {
    80001f3c:	fe04d7e3          	bgez	s1,80001f2a <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001f40:	00b48633          	add	a2,s1,a1
    80001f44:	7528                	ld	a0,104(a0)
    80001f46:	b64ff0ef          	jal	800012aa <uvmdealloc>
    80001f4a:	85aa                	mv	a1,a0
    80001f4c:	bff9                	j	80001f2a <growproc+0x36>
      return -1;
    80001f4e:	557d                	li	a0,-1
    80001f50:	b7c5                	j	80001f30 <growproc+0x3c>
      return -1;
    80001f52:	557d                	li	a0,-1
    80001f54:	bff1                	j	80001f30 <growproc+0x3c>

0000000080001f56 <kfork>:
{
    80001f56:	7139                	addi	sp,sp,-64
    80001f58:	fc06                	sd	ra,56(sp)
    80001f5a:	f822                	sd	s0,48(sp)
    80001f5c:	f04a                	sd	s2,32(sp)
    80001f5e:	e456                	sd	s5,8(sp)
    80001f60:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001f62:	a53ff0ef          	jal	800019b4 <myproc>
    80001f66:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001f68:	c85ff0ef          	jal	80001bec <allocproc>
    80001f6c:	10050963          	beqz	a0,8000207e <kfork+0x128>
    80001f70:	ec4e                	sd	s3,24(sp)
    80001f72:	89aa                	mv	s3,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001f74:	060ab603          	ld	a2,96(s5)
    80001f78:	752c                	ld	a1,104(a0)
    80001f7a:	068ab503          	ld	a0,104(s5)
    80001f7e:	ca8ff0ef          	jal	80001426 <uvmcopy>
    80001f82:	04054863          	bltz	a0,80001fd2 <kfork+0x7c>
    80001f86:	f426                	sd	s1,40(sp)
    80001f88:	e852                	sd	s4,16(sp)
  np->sz = p->sz;
    80001f8a:	060ab783          	ld	a5,96(s5)
    80001f8e:	06f9b023          	sd	a5,96(s3)
  *(np->trapframe) = *(p->trapframe);
    80001f92:	070ab683          	ld	a3,112(s5)
    80001f96:	87b6                	mv	a5,a3
    80001f98:	0709b703          	ld	a4,112(s3)
    80001f9c:	12068693          	addi	a3,a3,288
    80001fa0:	6388                	ld	a0,0(a5)
    80001fa2:	678c                	ld	a1,8(a5)
    80001fa4:	6b90                	ld	a2,16(a5)
    80001fa6:	e308                	sd	a0,0(a4)
    80001fa8:	e70c                	sd	a1,8(a4)
    80001faa:	eb10                	sd	a2,16(a4)
    80001fac:	6f90                	ld	a2,24(a5)
    80001fae:	ef10                	sd	a2,24(a4)
    80001fb0:	02078793          	addi	a5,a5,32
    80001fb4:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001fb8:	fed794e3          	bne	a5,a3,80001fa0 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001fbc:	0709b783          	ld	a5,112(s3)
    80001fc0:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001fc4:	0e8a8493          	addi	s1,s5,232
    80001fc8:	0e898913          	addi	s2,s3,232
    80001fcc:	168a8a13          	addi	s4,s5,360
    80001fd0:	a839                	j	80001fee <kfork+0x98>
    freeproc(np);
    80001fd2:	854e                	mv	a0,s3
    80001fd4:	bb3ff0ef          	jal	80001b86 <freeproc>
    release(&np->lock);
    80001fd8:	01898513          	addi	a0,s3,24
    80001fdc:	cd5fe0ef          	jal	80000cb0 <release>
    return -1;
    80001fe0:	597d                	li	s2,-1
    80001fe2:	69e2                	ld	s3,24(sp)
    80001fe4:	a071                	j	80002070 <kfork+0x11a>
  for (i = 0; i < NOFILE; i++)
    80001fe6:	04a1                	addi	s1,s1,8
    80001fe8:	0921                	addi	s2,s2,8
    80001fea:	01448963          	beq	s1,s4,80001ffc <kfork+0xa6>
    if (p->ofile[i])
    80001fee:	6088                	ld	a0,0(s1)
    80001ff0:	d97d                	beqz	a0,80001fe6 <kfork+0x90>
      np->ofile[i] = filedup(p->ofile[i]);
    80001ff2:	129020ef          	jal	8000491a <filedup>
    80001ff6:	00a93023          	sd	a0,0(s2)
    80001ffa:	b7f5                	j	80001fe6 <kfork+0x90>
  np->cwd = idup(p->cwd);
    80001ffc:	168ab503          	ld	a0,360(s5)
    80002000:	1f9010ef          	jal	800039f8 <idup>
    80002004:	16a9b423          	sd	a0,360(s3)
  pid = np->pid;
    80002008:	0489a903          	lw	s2,72(s3)
  release(&np->lock);
    8000200c:	01898493          	addi	s1,s3,24
    80002010:	8526                	mv	a0,s1
    80002012:	c9ffe0ef          	jal	80000cb0 <release>
  acquire(&wait_lock);
    80002016:	00011517          	auipc	a0,0x11
    8000201a:	68250513          	addi	a0,a0,1666 # 80013698 <wait_lock>
    8000201e:	c0bfe0ef          	jal	80000c28 <acquire>
  np->parent = p;
    80002022:	0559b823          	sd	s5,80(s3)
  release(&wait_lock);
    80002026:	00011517          	auipc	a0,0x11
    8000202a:	67250513          	addi	a0,a0,1650 # 80013698 <wait_lock>
    8000202e:	c83fe0ef          	jal	80000cb0 <release>
  acquire(&np->lock);
    80002032:	8526                	mv	a0,s1
    80002034:	bf5fe0ef          	jal	80000c28 <acquire>
  safestrcpy(np->name, p->name, sizeof(p->name));
    80002038:	4641                	li	a2,16
    8000203a:	170a8593          	addi	a1,s5,368
    8000203e:	17098513          	addi	a0,s3,368
    80002042:	dfbfe0ef          	jal	80000e3c <safestrcpy>
  np->queue_level = 3;
    80002046:	478d                	li	a5,3
    80002048:	00f9a023          	sw	a5,0(s3)
  np->queue_entry_time = get_ticks();
    8000204c:	00009717          	auipc	a4,0x9
    80002050:	51c72703          	lw	a4,1308(a4) # 8000b568 <ticks>
    80002054:	00e9a223          	sw	a4,4(s3)
  np->waiting_time = 0;
    80002058:	0009a423          	sw	zero,8(s3)
  np->quantum_ticks = 0;
    8000205c:	0009aa23          	sw	zero,20(s3)
  np->state = RUNNABLE;
    80002060:	02f9a823          	sw	a5,48(s3)
  release(&np->lock);
    80002064:	8526                	mv	a0,s1
    80002066:	c4bfe0ef          	jal	80000cb0 <release>
  return pid;
    8000206a:	74a2                	ld	s1,40(sp)
    8000206c:	69e2                	ld	s3,24(sp)
    8000206e:	6a42                	ld	s4,16(sp)
}
    80002070:	854a                	mv	a0,s2
    80002072:	70e2                	ld	ra,56(sp)
    80002074:	7442                	ld	s0,48(sp)
    80002076:	7902                	ld	s2,32(sp)
    80002078:	6aa2                	ld	s5,8(sp)
    8000207a:	6121                	addi	sp,sp,64
    8000207c:	8082                	ret
    return -1;
    8000207e:	597d                	li	s2,-1
    80002080:	bfc5                	j	80002070 <kfork+0x11a>

0000000080002082 <scheduler>:
{
    80002082:	c8010113          	addi	sp,sp,-896
    80002086:	36113c23          	sd	ra,888(sp)
    8000208a:	36813823          	sd	s0,880(sp)
    8000208e:	36913423          	sd	s1,872(sp)
    80002092:	37213023          	sd	s2,864(sp)
    80002096:	35313c23          	sd	s3,856(sp)
    8000209a:	35413823          	sd	s4,848(sp)
    8000209e:	35513423          	sd	s5,840(sp)
    800020a2:	35613023          	sd	s6,832(sp)
    800020a6:	33713c23          	sd	s7,824(sp)
    800020aa:	33813823          	sd	s8,816(sp)
    800020ae:	33913423          	sd	s9,808(sp)
    800020b2:	33a13023          	sd	s10,800(sp)
    800020b6:	31b13c23          	sd	s11,792(sp)
    800020ba:	0700                	addi	s0,sp,896
    800020bc:	8792                	mv	a5,tp
  int id = r_tp();
    800020be:	2781                	sext.w	a5,a5
  c->proc = 0;
    800020c0:	00779693          	slli	a3,a5,0x7
    800020c4:	00011717          	auipc	a4,0x11
    800020c8:	5a470713          	addi	a4,a4,1444 # 80013668 <random_lock>
    800020cc:	9736                	add	a4,a4,a3
    800020ce:	04073423          	sd	zero,72(a4)
      swtch(&c->context, &p->context);
    800020d2:	00011717          	auipc	a4,0x11
    800020d6:	5e670713          	addi	a4,a4,1510 # 800136b8 <cpus+0x8>
    800020da:	9736                	add	a4,a4,a3
    800020dc:	c8e43423          	sd	a4,-888(s0)
      if (p->state == RUNNABLE &&
    800020e0:	448d                	li	s1,3
          int i = (rr_last[cpuid()] + offset + NPROC) % NPROC;
    800020e2:	00011b17          	auipc	s6,0x11
    800020e6:	586b0b13          	addi	s6,s6,1414 # 80013668 <random_lock>
        for (int offset = 1; offset <= NPROC; offset++) {
    800020ea:	04100b93          	li	s7,65
      c->proc = p;
    800020ee:	00db0c33          	add	s8,s6,a3
    800020f2:	a0b1                	j	8000213e <scheduler+0xbc>
      if (p->state == RUNNABLE &&
    800020f4:	00070a9b          	sext.w	s5,a4
      release(&p->lock);
    800020f8:	854e                	mv	a0,s3
    800020fa:	bb7fe0ef          	jal	80000cb0 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    800020fe:	18090913          	addi	s2,s2,384
    80002102:	03490263          	beq	s2,s4,80002126 <scheduler+0xa4>
      acquire(&p->lock);
    80002106:	89ca                	mv	s3,s2
    80002108:	854a                	mv	a0,s2
    8000210a:	b1ffe0ef          	jal	80000c28 <acquire>
      if (p->state == RUNNABLE &&
    8000210e:	01892783          	lw	a5,24(s2)
    80002112:	fe9793e3          	bne	a5,s1,800020f8 <scheduler+0x76>
    80002116:	fe892783          	lw	a5,-24(s2)
    8000211a:	873e                	mv	a4,a5
    8000211c:	2781                	sext.w	a5,a5
    8000211e:	fcfadbe3          	bge	s5,a5,800020f4 <scheduler+0x72>
    80002122:	8756                	mv	a4,s5
    80002124:	bfc1                	j	800020f4 <scheduler+0x72>
    if (highest_queue <= QUEUE_LOW) {
    80002126:	0154ca63          	blt	s1,s5,8000213a <scheduler+0xb8>
      if (highest_queue == QUEUE_HIGH) {
    8000212a:	4785                	li	a5,1
    8000212c:	02fa8763          	beq	s5,a5,8000215a <scheduler+0xd8>
      } else if (highest_queue == QUEUE_MID) {
    80002130:	4789                	li	a5,2
    80002132:	0afa8463          	beq	s5,a5,800021da <scheduler+0x158>
      } else if (highest_queue == QUEUE_LOW) {
    80002136:	229a8263          	beq	s5,s1,8000235a <scheduler+0x2d8>
      asm volatile("wfi");
    8000213a:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    8000213e:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002142:	10017073          	csrci	sstatus,2
    for (p = proc; p < &proc[NPROC]; p++) {
    80002146:	00012917          	auipc	s2,0x12
    8000214a:	9a290913          	addi	s2,s2,-1630 # 80013ae8 <proc+0x18>
    8000214e:	00018a17          	auipc	s4,0x18
    80002152:	99aa0a13          	addi	s4,s4,-1638 # 80019ae8 <bcache>
    int highest_queue = QUEUE_LOW + 1;
    80002156:	4a91                	li	s5,4
    80002158:	b77d                	j	80002106 <scheduler+0x84>
          acquire(&p->lock);
    8000215a:	00012917          	auipc	s2,0x12
    8000215e:	97690913          	addi	s2,s2,-1674 # 80013ad0 <proc>
          if (p->state == RUNNABLE &&
    80002162:	8a56                	mv	s4,s5
    80002164:	a039                	j	80002172 <scheduler+0xf0>
          release(&p->lock);
    80002166:	856a                	mv	a0,s10
    80002168:	b49fe0ef          	jal	80000cb0 <release>
        for (int offset = 1; offset <= NPROC; offset++) {
    8000216c:	2a85                	addiw	s5,s5,1
    8000216e:	fd7a86e3          	beq	s5,s7,8000213a <scheduler+0xb8>
  asm volatile("mv %0, tp" : "=r"(x));
    80002172:	8792                	mv	a5,tp
          int i = (rr_last[cpuid()] + offset + NPROC) % NPROC;
    80002174:	2781                	sext.w	a5,a5
    80002176:	078a                	slli	a5,a5,0x2
    80002178:	97da                	add	a5,a5,s6
    8000217a:	4487a783          	lw	a5,1096(a5)
    8000217e:	015787bb          	addw	a5,a5,s5
    80002182:	0407879b          	addiw	a5,a5,64
    80002186:	41f7d71b          	sraiw	a4,a5,0x1f
    8000218a:	01a7571b          	srliw	a4,a4,0x1a
    8000218e:	00f709bb          	addw	s3,a4,a5
    80002192:	03f9f993          	andi	s3,s3,63
    80002196:	40e989bb          	subw	s3,s3,a4
          acquire(&p->lock);
    8000219a:	00199c93          	slli	s9,s3,0x1
    8000219e:	9cce                	add	s9,s9,s3
    800021a0:	0c9e                	slli	s9,s9,0x7
    800021a2:	018c8d13          	addi	s10,s9,24
    800021a6:	9d4a                	add	s10,s10,s2
    800021a8:	856a                	mv	a0,s10
    800021aa:	a7ffe0ef          	jal	80000c28 <acquire>
          if (p->state == RUNNABLE &&
    800021ae:	019907b3          	add	a5,s2,s9
    800021b2:	5b9c                	lw	a5,48(a5)
    800021b4:	fa9799e3          	bne	a5,s1,80002166 <scheduler+0xe4>
              p->queue_level == QUEUE_HIGH) {
    800021b8:	019907b3          	add	a5,s2,s9
          if (p->state == RUNNABLE &&
    800021bc:	439c                	lw	a5,0(a5)
    800021be:	fb4794e3          	bne	a5,s4,80002166 <scheduler+0xe4>
          p = &proc[i];
    800021c2:	00012917          	auipc	s2,0x12
    800021c6:	90e90913          	addi	s2,s2,-1778 # 80013ad0 <proc>
    800021ca:	9966                	add	s2,s2,s9
    800021cc:	8792                	mv	a5,tp
            rr_last[cpuid()] = i;
    800021ce:	2781                	sext.w	a5,a5
    800021d0:	078a                	slli	a5,a5,0x2
    800021d2:	97da                	add	a5,a5,s6
    800021d4:	4537a423          	sw	s3,1096(a5)
    if (selected != 0) {
    800021d8:	a291                	j	8000231c <scheduler+0x29a>
      int n = 0;
    800021da:	4a81                	li	s5,0
      for (p = proc; p < &proc[NPROC]; p++) {
    800021dc:	00012917          	auipc	s2,0x12
    800021e0:	8f490913          	addi	s2,s2,-1804 # 80013ad0 <proc>
        if (p->state == RUNNABLE &&
    800021e4:	8cbe                	mv	s9,a5
          candidates[n] = p;
    800021e6:	d9040d93          	addi	s11,s0,-624
          bursts[n] = p->burst_time;
    800021ea:	c9040d13          	addi	s10,s0,-880
      for (p = proc; p < &proc[NPROC]; p++) {
    800021ee:	00018a17          	auipc	s4,0x18
    800021f2:	8e2a0a13          	addi	s4,s4,-1822 # 80019ad0 <tickslock>
    800021f6:	a801                	j	80002206 <scheduler+0x184>
        release(&p->lock);
    800021f8:	854e                	mv	a0,s3
    800021fa:	ab7fe0ef          	jal	80000cb0 <release>
      for (p = proc; p < &proc[NPROC]; p++) {
    800021fe:	18090913          	addi	s2,s2,384
    80002202:	03490c63          	beq	s2,s4,8000223a <scheduler+0x1b8>
        acquire(&p->lock);
    80002206:	01890993          	addi	s3,s2,24
    8000220a:	854e                	mv	a0,s3
    8000220c:	a1dfe0ef          	jal	80000c28 <acquire>
        if (p->state == RUNNABLE &&
    80002210:	03092783          	lw	a5,48(s2)
    80002214:	fe9792e3          	bne	a5,s1,800021f8 <scheduler+0x176>
    80002218:	00092783          	lw	a5,0(s2)
    8000221c:	fd979ee3          	bne	a5,s9,800021f8 <scheduler+0x176>
          candidates[n] = p;
    80002220:	003a9793          	slli	a5,s5,0x3
    80002224:	97ee                	add	a5,a5,s11
    80002226:	0127b023          	sd	s2,0(a5)
          bursts[n] = p->burst_time;
    8000222a:	002a9793          	slli	a5,s5,0x2
    8000222e:	97ea                	add	a5,a5,s10
    80002230:	00c92703          	lw	a4,12(s2)
    80002234:	c398                	sw	a4,0(a5)
          n++;
    80002236:	2a85                	addiw	s5,s5,1
    80002238:	b7c1                	j	800021f8 <scheduler+0x176>
      for (int i = 1; i < n; i++) {
    8000223a:	4785                	li	a5,1
    8000223c:	0957d163          	bge	a5,s5,800022be <scheduler+0x23c>
    80002240:	d9040293          	addi	t0,s0,-624
    80002244:	c9040f93          	addi	t6,s0,-880
    80002248:	fffa8a1b          	addiw	s4,s5,-1
    8000224c:	4e11                	li	t3,4
    8000224e:	4301                	li	t1,0
    80002250:	48a1                	li	a7,8
    80002252:	4801                	li	a6,0
    80002254:	4f01                	li	t5,0
        while (j >= 0 && bursts[j] > temp_burst) {
    80002256:	5efd                	li	t4,-1
        candidates[j + 1] = temp_proc;
    80002258:	8996                	mv	s3,t0
        bursts[j + 1] = temp_burst;
    8000225a:	897e                	mv	s2,t6
    8000225c:	a025                	j	80002284 <scheduler+0x202>
        candidates[j + 1] = temp_proc;
    8000225e:	2605                	addiw	a2,a2,1 # 1001 <_entry-0x7fffefff>
    80002260:	00361793          	slli	a5,a2,0x3
    80002264:	97ce                	add	a5,a5,s3
    80002266:	0077b023          	sd	t2,0(a5)
        bursts[j + 1] = temp_burst;
    8000226a:	060a                	slli	a2,a2,0x2
    8000226c:	012607b3          	add	a5,a2,s2
    80002270:	c388                	sw	a0,0(a5)
      for (int i = 1; i < n; i++) {
    80002272:	2f05                	addiw	t5,t5,1
    80002274:	054f0863          	beq	t5,s4,800022c4 <scheduler+0x242>
    80002278:	02a1                	addi	t0,t0,8
    8000227a:	0f91                	addi	t6,t6,4
    8000227c:	1861                	addi	a6,a6,-8
    8000227e:	08a1                	addi	a7,a7,8
    80002280:	1371                	addi	t1,t1,-4
    80002282:	0e11                	addi	t3,t3,4
        struct proc *temp_proc = candidates[i];
    80002284:	0082b383          	ld	t2,8(t0)
        int temp_burst = bursts[i];
    80002288:	004fa503          	lw	a0,4(t6)
        int j = i - 1;
    8000228c:	867a                	mv	a2,t5
        while (j >= 0 && bursts[j] > temp_burst) {
    8000228e:	8716                	mv	a4,t0
    80002290:	87fe                	mv	a5,t6
    80002292:	120f4963          	bltz	t5,800023c4 <scheduler+0x342>
    80002296:	438c                	lw	a1,0(a5)
    80002298:	fcb553e3          	bge	a0,a1,8000225e <scheduler+0x1dc>
          candidates[j + 1] = candidates[j];
    8000229c:	00073c83          	ld	s9,0(a4)
    800022a0:	010706b3          	add	a3,a4,a6
    800022a4:	96c6                	add	a3,a3,a7
    800022a6:	0196b023          	sd	s9,0(a3)
          bursts[j + 1] = bursts[j];
    800022aa:	006786b3          	add	a3,a5,t1
    800022ae:	96f2                	add	a3,a3,t3
    800022b0:	c28c                	sw	a1,0(a3)
          j--;
    800022b2:	367d                	addiw	a2,a2,-1
        while (j >= 0 && bursts[j] > temp_burst) {
    800022b4:	17f1                	addi	a5,a5,-4
    800022b6:	1761                	addi	a4,a4,-8
    800022b8:	fdd61fe3          	bne	a2,t4,80002296 <scheduler+0x214>
    800022bc:	b74d                	j	8000225e <scheduler+0x1dc>
    struct proc *selected = 0;
    800022be:	4901                	li	s2,0
      for (int i = 0; i < n; i++) {
    800022c0:	05505c63          	blez	s5,80002318 <scheduler+0x296>
    800022c4:	d9040a13          	addi	s4,s0,-624
    800022c8:	4981                	li	s3,0
        if (p->state != RUNNABLE ||
    800022ca:	4d09                	li	s10,2
        if (i == n - 1 || random_100() <= p->confidence) {
    800022cc:	fffa8d9b          	addiw	s11,s5,-1
    800022d0:	a801                	j	800022e0 <scheduler+0x25e>
          release(&p->lock);
    800022d2:	8566                	mv	a0,s9
    800022d4:	9ddfe0ef          	jal	80000cb0 <release>
      for (int i = 0; i < n; i++) {
    800022d8:	2985                	addiw	s3,s3,1
    800022da:	0a21                	addi	s4,s4,8
    800022dc:	033a8d63          	beq	s5,s3,80002316 <scheduler+0x294>
        p = candidates[i];
    800022e0:	000a3903          	ld	s2,0(s4)
        acquire(&p->lock);
    800022e4:	01890c93          	addi	s9,s2,24
    800022e8:	8566                	mv	a0,s9
    800022ea:	93ffe0ef          	jal	80000c28 <acquire>
        if (p->state != RUNNABLE ||
    800022ee:	03092783          	lw	a5,48(s2)
    800022f2:	fe9790e3          	bne	a5,s1,800022d2 <scheduler+0x250>
    800022f6:	00092783          	lw	a5,0(s2)
    800022fa:	fda79ce3          	bne	a5,s10,800022d2 <scheduler+0x250>
        if (i == n - 1 || random_100() <= p->confidence) {
    800022fe:	013d8d63          	beq	s11,s3,80002318 <scheduler+0x296>
    80002302:	cb8ff0ef          	jal	800017ba <random_100>
    80002306:	01092783          	lw	a5,16(s2)
    8000230a:	00a7f763          	bgeu	a5,a0,80002318 <scheduler+0x296>
        release(&p->lock);
    8000230e:	8566                	mv	a0,s9
    80002310:	9a1fe0ef          	jal	80000cb0 <release>
    80002314:	b7d1                	j	800022d8 <scheduler+0x256>
    struct proc *selected = 0;
    80002316:	4901                	li	s2,0
    if (selected != 0) {
    80002318:	e20901e3          	beqz	s2,8000213a <scheduler+0xb8>
      p->waiting_time = 0;
    8000231c:	00092423          	sw	zero,8(s2)
      if (p->queue_level == QUEUE_HIGH)
    80002320:	00092703          	lw	a4,0(s2)
    80002324:	4785                	li	a5,1
    80002326:	08f70c63          	beq	a4,a5,800023be <scheduler+0x33c>
      p->state = RUNNING;
    8000232a:	4791                	li	a5,4
    8000232c:	02f92823          	sw	a5,48(s2)
      c->proc = p;
    80002330:	052c3423          	sd	s2,72(s8) # fffffffffffff048 <end+0xffffffff7ffda198>
      swtch(&c->context, &p->context);
    80002334:	07890593          	addi	a1,s2,120
    80002338:	c8843503          	ld	a0,-888(s0)
    8000233c:	02b000ef          	jal	80002b66 <swtch>
    80002340:	8792                	mv	a5,tp
      mycpu()->intena = 0;
    80002342:	2781                	sext.w	a5,a5
    80002344:	079e                	slli	a5,a5,0x7
    80002346:	97da                	add	a5,a5,s6
    80002348:	0c07a223          	sw	zero,196(a5)
      c->proc = 0;
    8000234c:	040c3423          	sd	zero,72(s8)
      release(&p->lock);
    80002350:	01890513          	addi	a0,s2,24
    80002354:	95dfe0ef          	jal	80000cb0 <release>
    80002358:	b3dd                	j	8000213e <scheduler+0xbc>
        int found = 0;
    8000235a:	4c81                	li	s9,0
        uint earliest_time = 0;
    8000235c:	4d01                	li	s10,0
    struct proc *selected = 0;
    8000235e:	4901                	li	s2,0
        for (p = proc; p < &proc[NPROC]; p++) {
    80002360:	00011997          	auipc	s3,0x11
    80002364:	77098993          	addi	s3,s3,1904 # 80013ad0 <proc>
              found = 1;
    80002368:	4d85                	li	s11,1
        for (p = proc; p < &proc[NPROC]; p++) {
    8000236a:	00017a97          	auipc	s5,0x17
    8000236e:	766a8a93          	addi	s5,s5,1894 # 80019ad0 <tickslock>
    80002372:	a801                	j	80002382 <scheduler+0x300>
          release(&p->lock);
    80002374:	8552                	mv	a0,s4
    80002376:	93bfe0ef          	jal	80000cb0 <release>
        for (p = proc; p < &proc[NPROC]; p++) {
    8000237a:	18098993          	addi	s3,s3,384
    8000237e:	f9598de3          	beq	s3,s5,80002318 <scheduler+0x296>
          acquire(&p->lock);
    80002382:	01898a13          	addi	s4,s3,24
    80002386:	8552                	mv	a0,s4
    80002388:	8a1fe0ef          	jal	80000c28 <acquire>
          if (p->state == RUNNABLE &&
    8000238c:	0309a783          	lw	a5,48(s3)
    80002390:	fe9792e3          	bne	a5,s1,80002374 <scheduler+0x2f2>
    80002394:	0009a783          	lw	a5,0(s3)
    80002398:	fc979ee3          	bne	a5,s1,80002374 <scheduler+0x2f2>
            if (!found || p->queue_entry_time < earliest_time) {
    8000239c:	000c8663          	beqz	s9,800023a8 <scheduler+0x326>
    800023a0:	0049a783          	lw	a5,4(s3)
    800023a4:	fda7f8e3          	bgeu	a5,s10,80002374 <scheduler+0x2f2>
              if (selected != 0)
    800023a8:	00090663          	beqz	s2,800023b4 <scheduler+0x332>
                release(&selected->lock);
    800023ac:	01890513          	addi	a0,s2,24
    800023b0:	901fe0ef          	jal	80000cb0 <release>
              earliest_time = p->queue_entry_time;
    800023b4:	0049ad03          	lw	s10,4(s3)
              selected = p;
    800023b8:	894e                	mv	s2,s3
              found = 1;
    800023ba:	8cee                	mv	s9,s11
              continue;
    800023bc:	bf7d                	j	8000237a <scheduler+0x2f8>
        p->quantum_ticks = 0;
    800023be:	00092a23          	sw	zero,20(s2)
    800023c2:	b7a5                	j	8000232a <scheduler+0x2a8>
        candidates[j + 1] = temp_proc;
    800023c4:	001f079b          	addiw	a5,t5,1
    800023c8:	00379713          	slli	a4,a5,0x3
    800023cc:	f9070713          	addi	a4,a4,-112
    800023d0:	9722                	add	a4,a4,s0
    800023d2:	e0773023          	sd	t2,-512(a4)
        bursts[j + 1] = temp_burst;
    800023d6:	078a                	slli	a5,a5,0x2
    800023d8:	f9078793          	addi	a5,a5,-112
    800023dc:	97a2                	add	a5,a5,s0
    800023de:	d0a7a023          	sw	a0,-768(a5)
      for (int i = 1; i < n; i++) {
    800023e2:	2f05                	addiw	t5,t5,1
    800023e4:	02a1                	addi	t0,t0,8
    800023e6:	0f91                	addi	t6,t6,4
    800023e8:	1861                	addi	a6,a6,-8
    800023ea:	08a1                	addi	a7,a7,8
    800023ec:	1371                	addi	t1,t1,-4
    800023ee:	0e11                	addi	t3,t3,4
    800023f0:	bd51                	j	80002284 <scheduler+0x202>

00000000800023f2 <sched>:
{
    800023f2:	7179                	addi	sp,sp,-48
    800023f4:	f406                	sd	ra,40(sp)
    800023f6:	f022                	sd	s0,32(sp)
    800023f8:	ec26                	sd	s1,24(sp)
    800023fa:	e84a                	sd	s2,16(sp)
    800023fc:	e44e                	sd	s3,8(sp)
    800023fe:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80002400:	db4ff0ef          	jal	800019b4 <myproc>
    80002404:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80002406:	0561                	addi	a0,a0,24
    80002408:	fbafe0ef          	jal	80000bc2 <holding>
    8000240c:	c935                	beqz	a0,80002480 <sched+0x8e>
    8000240e:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80002410:	2781                	sext.w	a5,a5
    80002412:	079e                	slli	a5,a5,0x7
    80002414:	00011717          	auipc	a4,0x11
    80002418:	25470713          	addi	a4,a4,596 # 80013668 <random_lock>
    8000241c:	97ba                	add	a5,a5,a4
    8000241e:	0c07a703          	lw	a4,192(a5)
    80002422:	4785                	li	a5,1
    80002424:	06f71463          	bne	a4,a5,8000248c <sched+0x9a>
  if (p->state == RUNNING)
    80002428:	5898                	lw	a4,48(s1)
    8000242a:	4791                	li	a5,4
    8000242c:	06f70663          	beq	a4,a5,80002498 <sched+0xa6>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002430:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002434:	8b89                	andi	a5,a5,2
  if (intr_get())
    80002436:	e7bd                	bnez	a5,800024a4 <sched+0xb2>
  asm volatile("mv %0, tp" : "=r"(x));
    80002438:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    8000243a:	00011917          	auipc	s2,0x11
    8000243e:	22e90913          	addi	s2,s2,558 # 80013668 <random_lock>
    80002442:	2781                	sext.w	a5,a5
    80002444:	079e                	slli	a5,a5,0x7
    80002446:	97ca                	add	a5,a5,s2
    80002448:	0c47a983          	lw	s3,196(a5)
    8000244c:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    8000244e:	2781                	sext.w	a5,a5
    80002450:	079e                	slli	a5,a5,0x7
    80002452:	07a1                	addi	a5,a5,8
    80002454:	00011597          	auipc	a1,0x11
    80002458:	25c58593          	addi	a1,a1,604 # 800136b0 <cpus>
    8000245c:	95be                	add	a1,a1,a5
    8000245e:	07848513          	addi	a0,s1,120
    80002462:	704000ef          	jal	80002b66 <swtch>
    80002466:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80002468:	2781                	sext.w	a5,a5
    8000246a:	079e                	slli	a5,a5,0x7
    8000246c:	993e                	add	s2,s2,a5
    8000246e:	0d392223          	sw	s3,196(s2)
}
    80002472:	70a2                	ld	ra,40(sp)
    80002474:	7402                	ld	s0,32(sp)
    80002476:	64e2                	ld	s1,24(sp)
    80002478:	6942                	ld	s2,16(sp)
    8000247a:	69a2                	ld	s3,8(sp)
    8000247c:	6145                	addi	sp,sp,48
    8000247e:	8082                	ret
    panic("sched p->lock");
    80002480:	00006517          	auipc	a0,0x6
    80002484:	d2050513          	addi	a0,a0,-736 # 800081a0 <etext+0x1a0>
    80002488:	bacfe0ef          	jal	80000834 <panic>
    panic("sched locks");
    8000248c:	00006517          	auipc	a0,0x6
    80002490:	d2450513          	addi	a0,a0,-732 # 800081b0 <etext+0x1b0>
    80002494:	ba0fe0ef          	jal	80000834 <panic>
    panic("sched RUNNING");
    80002498:	00006517          	auipc	a0,0x6
    8000249c:	d2850513          	addi	a0,a0,-728 # 800081c0 <etext+0x1c0>
    800024a0:	b94fe0ef          	jal	80000834 <panic>
    panic("sched interruptible");
    800024a4:	00006517          	auipc	a0,0x6
    800024a8:	d2c50513          	addi	a0,a0,-724 # 800081d0 <etext+0x1d0>
    800024ac:	b88fe0ef          	jal	80000834 <panic>

00000000800024b0 <yield>:
{
    800024b0:	1101                	addi	sp,sp,-32
    800024b2:	ec06                	sd	ra,24(sp)
    800024b4:	e822                	sd	s0,16(sp)
    800024b6:	e426                	sd	s1,8(sp)
    800024b8:	e04a                	sd	s2,0(sp)
    800024ba:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800024bc:	cf8ff0ef          	jal	800019b4 <myproc>
    800024c0:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800024c2:	01850913          	addi	s2,a0,24
    800024c6:	854a                	mv	a0,s2
    800024c8:	f60fe0ef          	jal	80000c28 <acquire>
  p->waiting_time = 0;
    800024cc:	0004a423          	sw	zero,8(s1)
  p->queue_entry_time = get_ticks();
    800024d0:	00009797          	auipc	a5,0x9
    800024d4:	0987a783          	lw	a5,152(a5) # 8000b568 <ticks>
    800024d8:	c0dc                	sw	a5,4(s1)
  p->state = RUNNABLE;
    800024da:	478d                	li	a5,3
    800024dc:	d89c                	sw	a5,48(s1)
  sched();
    800024de:	f15ff0ef          	jal	800023f2 <sched>
  release(&p->lock);
    800024e2:	854a                	mv	a0,s2
    800024e4:	fccfe0ef          	jal	80000cb0 <release>
}
    800024e8:	60e2                	ld	ra,24(sp)
    800024ea:	6442                	ld	s0,16(sp)
    800024ec:	64a2                	ld	s1,8(sp)
    800024ee:	6902                	ld	s2,0(sp)
    800024f0:	6105                	addi	sp,sp,32
    800024f2:	8082                	ret

00000000800024f4 <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    800024f4:	7179                	addi	sp,sp,-48
    800024f6:	f406                	sd	ra,40(sp)
    800024f8:	f022                	sd	s0,32(sp)
    800024fa:	ec26                	sd	s1,24(sp)
    800024fc:	e84a                	sd	s2,16(sp)
    800024fe:	e44e                	sd	s3,8(sp)
    80002500:	1800                	addi	s0,sp,48
    80002502:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80002504:	cb0ff0ef          	jal	800019b4 <myproc>
    80002508:	84aa                	mv	s1,a0

  acquire(&p->lock);
    8000250a:	01850993          	addi	s3,a0,24
    8000250e:	854e                	mv	a0,s3
    80002510:	f18fe0ef          	jal	80000c28 <acquire>
  if (chan == 0)
    80002514:	00090e63          	beqz	s2,80002530 <sleep_prepare+0x3c>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    80002518:	0324bc23          	sd	s2,56(s1)
  release(&p->lock);
    8000251c:	854e                	mv	a0,s3
    8000251e:	f92fe0ef          	jal	80000cb0 <release>
}
    80002522:	70a2                	ld	ra,40(sp)
    80002524:	7402                	ld	s0,32(sp)
    80002526:	64e2                	ld	s1,24(sp)
    80002528:	6942                	ld	s2,16(sp)
    8000252a:	69a2                	ld	s3,8(sp)
    8000252c:	6145                	addi	sp,sp,48
    8000252e:	8082                	ret
    panic("sleep_prepare: zero chan");
    80002530:	00006517          	auipc	a0,0x6
    80002534:	cb850513          	addi	a0,a0,-840 # 800081e8 <etext+0x1e8>
    80002538:	afcfe0ef          	jal	80000834 <panic>

000000008000253c <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    8000253c:	1101                	addi	sp,sp,-32
    8000253e:	ec06                	sd	ra,24(sp)
    80002540:	e822                	sd	s0,16(sp)
    80002542:	e426                	sd	s1,8(sp)
    80002544:	e04a                	sd	s2,0(sp)
    80002546:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002548:	c6cff0ef          	jal	800019b4 <myproc>
    8000254c:	84aa                	mv	s1,a0

  acquire(&p->lock);
    8000254e:	01850913          	addi	s2,a0,24
    80002552:	854a                	mv	a0,s2
    80002554:	ed4fe0ef          	jal	80000c28 <acquire>
  if (p->chan != 0) {
    80002558:	7c9c                	ld	a5,56(s1)
    8000255a:	c789                	beqz	a5,80002564 <sleep+0x28>
    p->state = SLEEPING;
    8000255c:	4789                	li	a5,2
    8000255e:	d89c                	sw	a5,48(s1)
    sched();
    80002560:	e93ff0ef          	jal	800023f2 <sched>
  }
  release(&p->lock);
    80002564:	854a                	mv	a0,s2
    80002566:	f4afe0ef          	jal	80000cb0 <release>
}
    8000256a:	60e2                	ld	ra,24(sp)
    8000256c:	6442                	ld	s0,16(sp)
    8000256e:	64a2                	ld	s1,8(sp)
    80002570:	6902                	ld	s2,0(sp)
    80002572:	6105                	addi	sp,sp,32
    80002574:	8082                	ret

0000000080002576 <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80002576:	715d                	addi	sp,sp,-80
    80002578:	e486                	sd	ra,72(sp)
    8000257a:	e0a2                	sd	s0,64(sp)
    8000257c:	fc26                	sd	s1,56(sp)
    8000257e:	f84a                	sd	s2,48(sp)
    80002580:	f44e                	sd	s3,40(sp)
    80002582:	f052                	sd	s4,32(sp)
    80002584:	ec56                	sd	s5,24(sp)
    80002586:	e85a                	sd	s6,16(sp)
    80002588:	e45e                	sd	s7,8(sp)
    8000258a:	0880                	addi	s0,sp,80
    8000258c:	89aa                	mv	s3,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000258e:	00011497          	auipc	s1,0x11
    80002592:	55a48493          	addi	s1,s1,1370 # 80013ae8 <proc+0x18>
    80002596:	00017a17          	auipc	s4,0x17
    8000259a:	552a0a13          	addi	s4,s4,1362 # 80019ae8 <bcache>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    8000259e:	4a89                	li	s5,2
        p->state = RUNNABLE;
    800025a0:	4b8d                	li	s7,3
  return ticks;
    800025a2:	00009b17          	auipc	s6,0x9
    800025a6:	fc6b0b13          	addi	s6,s6,-58 # 8000b568 <ticks>
    800025aa:	a801                	j	800025ba <wakeup+0x44>
        p->queue_entry_time = get_ticks();
        p->waiting_time = 0;
        p->quantum_ticks = 0;
      }
    }
    release(&p->lock);
    800025ac:	854a                	mv	a0,s2
    800025ae:	f02fe0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800025b2:	18048493          	addi	s1,s1,384
    800025b6:	03448963          	beq	s1,s4,800025e8 <wakeup+0x72>
    acquire(&p->lock);
    800025ba:	8926                	mv	s2,s1
    800025bc:	8526                	mv	a0,s1
    800025be:	e6afe0ef          	jal	80000c28 <acquire>
    if (p->chan == chan) {
    800025c2:	709c                	ld	a5,32(s1)
    800025c4:	ff3794e3          	bne	a5,s3,800025ac <wakeup+0x36>
      p->chan = 0;
    800025c8:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    800025cc:	4c9c                	lw	a5,24(s1)
    800025ce:	fd579fe3          	bne	a5,s5,800025ac <wakeup+0x36>
        p->state = RUNNABLE;
    800025d2:	0174ac23          	sw	s7,24(s1)
        p->queue_entry_time = get_ticks();
    800025d6:	000b2783          	lw	a5,0(s6)
    800025da:	fef4a623          	sw	a5,-20(s1)
        p->waiting_time = 0;
    800025de:	fe04a823          	sw	zero,-16(s1)
        p->quantum_ticks = 0;
    800025e2:	fe04ae23          	sw	zero,-4(s1)
    800025e6:	b7d9                	j	800025ac <wakeup+0x36>
  }
}
    800025e8:	60a6                	ld	ra,72(sp)
    800025ea:	6406                	ld	s0,64(sp)
    800025ec:	74e2                	ld	s1,56(sp)
    800025ee:	7942                	ld	s2,48(sp)
    800025f0:	79a2                	ld	s3,40(sp)
    800025f2:	7a02                	ld	s4,32(sp)
    800025f4:	6ae2                	ld	s5,24(sp)
    800025f6:	6b42                	ld	s6,16(sp)
    800025f8:	6ba2                	ld	s7,8(sp)
    800025fa:	6161                	addi	sp,sp,80
    800025fc:	8082                	ret

00000000800025fe <reparent>:
{
    800025fe:	7179                	addi	sp,sp,-48
    80002600:	f406                	sd	ra,40(sp)
    80002602:	f022                	sd	s0,32(sp)
    80002604:	ec26                	sd	s1,24(sp)
    80002606:	e84a                	sd	s2,16(sp)
    80002608:	e44e                	sd	s3,8(sp)
    8000260a:	e052                	sd	s4,0(sp)
    8000260c:	1800                	addi	s0,sp,48
    8000260e:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002610:	00011497          	auipc	s1,0x11
    80002614:	4c048493          	addi	s1,s1,1216 # 80013ad0 <proc>
      pp->parent = initproc;
    80002618:	00009a17          	auipc	s4,0x9
    8000261c:	f48a0a13          	addi	s4,s4,-184 # 8000b560 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002620:	00017997          	auipc	s3,0x17
    80002624:	4b098993          	addi	s3,s3,1200 # 80019ad0 <tickslock>
    80002628:	a029                	j	80002632 <reparent+0x34>
    8000262a:	18048493          	addi	s1,s1,384
    8000262e:	01348b63          	beq	s1,s3,80002644 <reparent+0x46>
    if (pp->parent == p) {
    80002632:	68bc                	ld	a5,80(s1)
    80002634:	ff279be3          	bne	a5,s2,8000262a <reparent+0x2c>
      pp->parent = initproc;
    80002638:	000a3503          	ld	a0,0(s4)
    8000263c:	e8a8                	sd	a0,80(s1)
      wakeup(initproc);
    8000263e:	f39ff0ef          	jal	80002576 <wakeup>
    80002642:	b7e5                	j	8000262a <reparent+0x2c>
}
    80002644:	70a2                	ld	ra,40(sp)
    80002646:	7402                	ld	s0,32(sp)
    80002648:	64e2                	ld	s1,24(sp)
    8000264a:	6942                	ld	s2,16(sp)
    8000264c:	69a2                	ld	s3,8(sp)
    8000264e:	6a02                	ld	s4,0(sp)
    80002650:	6145                	addi	sp,sp,48
    80002652:	8082                	ret

0000000080002654 <kexit>:
{
    80002654:	7179                	addi	sp,sp,-48
    80002656:	f406                	sd	ra,40(sp)
    80002658:	f022                	sd	s0,32(sp)
    8000265a:	ec26                	sd	s1,24(sp)
    8000265c:	e84a                	sd	s2,16(sp)
    8000265e:	e44e                	sd	s3,8(sp)
    80002660:	e052                	sd	s4,0(sp)
    80002662:	1800                	addi	s0,sp,48
    80002664:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002666:	b4eff0ef          	jal	800019b4 <myproc>
    8000266a:	89aa                	mv	s3,a0
  if (p == initproc)
    8000266c:	00009797          	auipc	a5,0x9
    80002670:	ef47b783          	ld	a5,-268(a5) # 8000b560 <initproc>
    80002674:	0e850493          	addi	s1,a0,232
    80002678:	16850913          	addi	s2,a0,360
    8000267c:	00a79b63          	bne	a5,a0,80002692 <kexit+0x3e>
    panic("init exiting");
    80002680:	00006517          	auipc	a0,0x6
    80002684:	b8850513          	addi	a0,a0,-1144 # 80008208 <etext+0x208>
    80002688:	9acfe0ef          	jal	80000834 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    8000268c:	04a1                	addi	s1,s1,8
    8000268e:	01248963          	beq	s1,s2,800026a0 <kexit+0x4c>
    if (p->ofile[fd]) {
    80002692:	6088                	ld	a0,0(s1)
    80002694:	dd65                	beqz	a0,8000268c <kexit+0x38>
      fileclose(f);
    80002696:	2ca020ef          	jal	80004960 <fileclose>
      p->ofile[fd] = 0;
    8000269a:	0004b023          	sd	zero,0(s1)
    8000269e:	b7fd                	j	8000268c <kexit+0x38>
  begin_op();
    800026a0:	607010ef          	jal	800044a6 <begin_op>
  iput(p->cwd);
    800026a4:	1689b503          	ld	a0,360(s3)
    800026a8:	508010ef          	jal	80003bb0 <iput>
  end_op();
    800026ac:	687010ef          	jal	80004532 <end_op>
  p->cwd = 0;
    800026b0:	1609b423          	sd	zero,360(s3)
  acquire(&wait_lock);
    800026b4:	00011517          	auipc	a0,0x11
    800026b8:	fe450513          	addi	a0,a0,-28 # 80013698 <wait_lock>
    800026bc:	d6cfe0ef          	jal	80000c28 <acquire>
  reparent(p);
    800026c0:	854e                	mv	a0,s3
    800026c2:	f3dff0ef          	jal	800025fe <reparent>
  wakeup(p->parent);
    800026c6:	0509b503          	ld	a0,80(s3)
    800026ca:	eadff0ef          	jal	80002576 <wakeup>
  acquire(&p->lock);
    800026ce:	01898513          	addi	a0,s3,24
    800026d2:	d56fe0ef          	jal	80000c28 <acquire>
  p->xstate = status;
    800026d6:	0549a223          	sw	s4,68(s3)
  p->state = ZOMBIE;
    800026da:	4795                	li	a5,5
    800026dc:	02f9a823          	sw	a5,48(s3)
  release(&wait_lock);
    800026e0:	00011517          	auipc	a0,0x11
    800026e4:	fb850513          	addi	a0,a0,-72 # 80013698 <wait_lock>
    800026e8:	dc8fe0ef          	jal	80000cb0 <release>
  sched();
    800026ec:	d07ff0ef          	jal	800023f2 <sched>
  panic("zombie exit");
    800026f0:	00006517          	auipc	a0,0x6
    800026f4:	b2850513          	addi	a0,a0,-1240 # 80008218 <etext+0x218>
    800026f8:	93cfe0ef          	jal	80000834 <panic>

00000000800026fc <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    800026fc:	c149                	beqz	a0,8000277e <kkill+0x82>
{
    800026fe:	7179                	addi	sp,sp,-48
    80002700:	f406                	sd	ra,40(sp)
    80002702:	f022                	sd	s0,32(sp)
    80002704:	ec26                	sd	s1,24(sp)
    80002706:	e84a                	sd	s2,16(sp)
    80002708:	e44e                	sd	s3,8(sp)
    8000270a:	e052                	sd	s4,0(sp)
    8000270c:	1800                	addi	s0,sp,48
    8000270e:	89aa                	mv	s3,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    80002710:	00011497          	auipc	s1,0x11
    80002714:	3c048493          	addi	s1,s1,960 # 80013ad0 <proc>
    80002718:	00017a17          	auipc	s4,0x17
    8000271c:	3b8a0a13          	addi	s4,s4,952 # 80019ad0 <tickslock>
    acquire(&p->lock);
    80002720:	01848913          	addi	s2,s1,24
    80002724:	854a                	mv	a0,s2
    80002726:	d02fe0ef          	jal	80000c28 <acquire>
    if (p->pid == pid) {
    8000272a:	44bc                	lw	a5,72(s1)
    8000272c:	01378b63          	beq	a5,s3,80002742 <kkill+0x46>
          p->quantum_ticks = 0;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002730:	854a                	mv	a0,s2
    80002732:	d7efe0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002736:	18048493          	addi	s1,s1,384
    8000273a:	ff4493e3          	bne	s1,s4,80002720 <kkill+0x24>
  }
  return -1;
    8000273e:	557d                	li	a0,-1
    80002740:	a819                	j	80002756 <kkill+0x5a>
      p->killed = 1;
    80002742:	4785                	li	a5,1
    80002744:	c0bc                	sw	a5,64(s1)
      if (p->state == SLEEPING) {
    80002746:	5898                	lw	a4,48(s1)
    80002748:	4789                	li	a5,2
    8000274a:	00f70e63          	beq	a4,a5,80002766 <kkill+0x6a>
      release(&p->lock);
    8000274e:	854a                	mv	a0,s2
    80002750:	d60fe0ef          	jal	80000cb0 <release>
      return 0;
    80002754:	4501                	li	a0,0
}
    80002756:	70a2                	ld	ra,40(sp)
    80002758:	7402                	ld	s0,32(sp)
    8000275a:	64e2                	ld	s1,24(sp)
    8000275c:	6942                	ld	s2,16(sp)
    8000275e:	69a2                	ld	s3,8(sp)
    80002760:	6a02                	ld	s4,0(sp)
    80002762:	6145                	addi	sp,sp,48
    80002764:	8082                	ret
          p->state = RUNNABLE;
    80002766:	478d                	li	a5,3
    80002768:	d89c                	sw	a5,48(s1)
          p->queue_entry_time = get_ticks();
    8000276a:	00009797          	auipc	a5,0x9
    8000276e:	dfe7a783          	lw	a5,-514(a5) # 8000b568 <ticks>
    80002772:	c0dc                	sw	a5,4(s1)
          p->waiting_time = 0;
    80002774:	0004a423          	sw	zero,8(s1)
          p->quantum_ticks = 0;
    80002778:	0004aa23          	sw	zero,20(s1)
    8000277c:	bfc9                	j	8000274e <kkill+0x52>
    return -1;
    8000277e:	557d                	li	a0,-1
}
    80002780:	8082                	ret

0000000080002782 <setkilled>:

void
setkilled(struct proc *p)
{
    80002782:	1101                	addi	sp,sp,-32
    80002784:	ec06                	sd	ra,24(sp)
    80002786:	e822                	sd	s0,16(sp)
    80002788:	e426                	sd	s1,8(sp)
    8000278a:	e04a                	sd	s2,0(sp)
    8000278c:	1000                	addi	s0,sp,32
    8000278e:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002790:	01850913          	addi	s2,a0,24
    80002794:	854a                	mv	a0,s2
    80002796:	c92fe0ef          	jal	80000c28 <acquire>
  p->killed = 1;
    8000279a:	4785                	li	a5,1
    8000279c:	c0bc                	sw	a5,64(s1)
  release(&p->lock);
    8000279e:	854a                	mv	a0,s2
    800027a0:	d10fe0ef          	jal	80000cb0 <release>
}
    800027a4:	60e2                	ld	ra,24(sp)
    800027a6:	6442                	ld	s0,16(sp)
    800027a8:	64a2                	ld	s1,8(sp)
    800027aa:	6902                	ld	s2,0(sp)
    800027ac:	6105                	addi	sp,sp,32
    800027ae:	8082                	ret

00000000800027b0 <killed>:

int
killed(struct proc *p)
{
    800027b0:	1101                	addi	sp,sp,-32
    800027b2:	ec06                	sd	ra,24(sp)
    800027b4:	e822                	sd	s0,16(sp)
    800027b6:	e426                	sd	s1,8(sp)
    800027b8:	e04a                	sd	s2,0(sp)
    800027ba:	1000                	addi	s0,sp,32
    800027bc:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    800027be:	01850913          	addi	s2,a0,24
    800027c2:	854a                	mv	a0,s2
    800027c4:	c64fe0ef          	jal	80000c28 <acquire>
  k = p->killed;
    800027c8:	40a4                	lw	s1,64(s1)
  release(&p->lock);
    800027ca:	854a                	mv	a0,s2
    800027cc:	ce4fe0ef          	jal	80000cb0 <release>
  return k;
}
    800027d0:	8526                	mv	a0,s1
    800027d2:	60e2                	ld	ra,24(sp)
    800027d4:	6442                	ld	s0,16(sp)
    800027d6:	64a2                	ld	s1,8(sp)
    800027d8:	6902                	ld	s2,0(sp)
    800027da:	6105                	addi	sp,sp,32
    800027dc:	8082                	ret

00000000800027de <kwait>:
{
    800027de:	715d                	addi	sp,sp,-80
    800027e0:	e486                	sd	ra,72(sp)
    800027e2:	e0a2                	sd	s0,64(sp)
    800027e4:	fc26                	sd	s1,56(sp)
    800027e6:	f84a                	sd	s2,48(sp)
    800027e8:	f44e                	sd	s3,40(sp)
    800027ea:	f052                	sd	s4,32(sp)
    800027ec:	ec56                	sd	s5,24(sp)
    800027ee:	e85a                	sd	s6,16(sp)
    800027f0:	e45e                	sd	s7,8(sp)
    800027f2:	e062                	sd	s8,0(sp)
    800027f4:	0880                	addi	s0,sp,80
    800027f6:	8c2a                	mv	s8,a0
  struct proc *p = myproc();
    800027f8:	9bcff0ef          	jal	800019b4 <myproc>
    800027fc:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800027fe:	00011517          	auipc	a0,0x11
    80002802:	e9a50513          	addi	a0,a0,-358 # 80013698 <wait_lock>
    80002806:	c22fe0ef          	jal	80000c28 <acquire>
        if (pp->state == ZOMBIE) {
    8000280a:	4a95                	li	s5,5
        havekids = 1;
    8000280c:	4b05                	li	s6,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000280e:	00017997          	auipc	s3,0x17
    80002812:	2c298993          	addi	s3,s3,706 # 80019ad0 <tickslock>
    release(&wait_lock);
    80002816:	00011b97          	auipc	s7,0x11
    8000281a:	e82b8b93          	addi	s7,s7,-382 # 80013698 <wait_lock>
    8000281e:	a85d                	j	800028d4 <kwait+0xf6>
          pid = pp->pid;
    80002820:	0484a983          	lw	s3,72(s1)
          if (addr != 0 &&
    80002824:	000c0e63          	beqz	s8,80002840 <kwait+0x62>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    80002828:	4711                	li	a4,4
    8000282a:	04448693          	addi	a3,s1,68
    8000282e:	8662                	mv	a2,s8
    80002830:	06093583          	ld	a1,96(s2)
    80002834:	06893503          	ld	a0,104(s2)
    80002838:	d4bfe0ef          	jal	80001582 <copyout>
          if (addr != 0 &&
    8000283c:	02054d63          	bltz	a0,80002876 <kwait+0x98>
          pp->parent = 0;
    80002840:	0404b823          	sd	zero,80(s1)
          freeproc(pp);
    80002844:	8526                	mv	a0,s1
    80002846:	b40ff0ef          	jal	80001b86 <freeproc>
          release(&pp->lock);
    8000284a:	8552                	mv	a0,s4
    8000284c:	c64fe0ef          	jal	80000cb0 <release>
          release(&wait_lock);
    80002850:	00011517          	auipc	a0,0x11
    80002854:	e4850513          	addi	a0,a0,-440 # 80013698 <wait_lock>
    80002858:	c58fe0ef          	jal	80000cb0 <release>
}
    8000285c:	854e                	mv	a0,s3
    8000285e:	60a6                	ld	ra,72(sp)
    80002860:	6406                	ld	s0,64(sp)
    80002862:	74e2                	ld	s1,56(sp)
    80002864:	7942                	ld	s2,48(sp)
    80002866:	79a2                	ld	s3,40(sp)
    80002868:	7a02                	ld	s4,32(sp)
    8000286a:	6ae2                	ld	s5,24(sp)
    8000286c:	6b42                	ld	s6,16(sp)
    8000286e:	6ba2                	ld	s7,8(sp)
    80002870:	6c02                	ld	s8,0(sp)
    80002872:	6161                	addi	sp,sp,80
    80002874:	8082                	ret
            release(&pp->lock);
    80002876:	8552                	mv	a0,s4
    80002878:	c38fe0ef          	jal	80000cb0 <release>
            release(&wait_lock);
    8000287c:	00011517          	auipc	a0,0x11
    80002880:	e1c50513          	addi	a0,a0,-484 # 80013698 <wait_lock>
    80002884:	c2cfe0ef          	jal	80000cb0 <release>
            return -1;
    80002888:	59fd                	li	s3,-1
    8000288a:	bfc9                	j	8000285c <kwait+0x7e>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000288c:	18048493          	addi	s1,s1,384
    80002890:	03348263          	beq	s1,s3,800028b4 <kwait+0xd6>
      if (pp->parent == p) {
    80002894:	68bc                	ld	a5,80(s1)
    80002896:	ff279be3          	bne	a5,s2,8000288c <kwait+0xae>
        acquire(&pp->lock);
    8000289a:	01848a13          	addi	s4,s1,24
    8000289e:	8552                	mv	a0,s4
    800028a0:	b88fe0ef          	jal	80000c28 <acquire>
        if (pp->state == ZOMBIE) {
    800028a4:	589c                	lw	a5,48(s1)
    800028a6:	f7578de3          	beq	a5,s5,80002820 <kwait+0x42>
        release(&pp->lock);
    800028aa:	8552                	mv	a0,s4
    800028ac:	c04fe0ef          	jal	80000cb0 <release>
        havekids = 1;
    800028b0:	875a                	mv	a4,s6
    800028b2:	bfe9                	j	8000288c <kwait+0xae>
    if (!havekids || killed(p)) {
    800028b4:	c715                	beqz	a4,800028e0 <kwait+0x102>
    800028b6:	854a                	mv	a0,s2
    800028b8:	ef9ff0ef          	jal	800027b0 <killed>
    800028bc:	e115                	bnez	a0,800028e0 <kwait+0x102>
    sleep_prepare(p); //DOC: wait-sleep
    800028be:	854a                	mv	a0,s2
    800028c0:	c35ff0ef          	jal	800024f4 <sleep_prepare>
    release(&wait_lock);
    800028c4:	855e                	mv	a0,s7
    800028c6:	beafe0ef          	jal	80000cb0 <release>
    sleep();
    800028ca:	c73ff0ef          	jal	8000253c <sleep>
    acquire(&wait_lock);
    800028ce:	855e                	mv	a0,s7
    800028d0:	b58fe0ef          	jal	80000c28 <acquire>
    havekids = 0;
    800028d4:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800028d6:	00011497          	auipc	s1,0x11
    800028da:	1fa48493          	addi	s1,s1,506 # 80013ad0 <proc>
    800028de:	bf5d                	j	80002894 <kwait+0xb6>
      release(&wait_lock);
    800028e0:	00011517          	auipc	a0,0x11
    800028e4:	db850513          	addi	a0,a0,-584 # 80013698 <wait_lock>
    800028e8:	bc8fe0ef          	jal	80000cb0 <release>
      return -1;
    800028ec:	59fd                	li	s3,-1
    800028ee:	b7bd                	j	8000285c <kwait+0x7e>

00000000800028f0 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800028f0:	7179                	addi	sp,sp,-48
    800028f2:	f406                	sd	ra,40(sp)
    800028f4:	f022                	sd	s0,32(sp)
    800028f6:	ec26                	sd	s1,24(sp)
    800028f8:	e84a                	sd	s2,16(sp)
    800028fa:	e44e                	sd	s3,8(sp)
    800028fc:	e052                	sd	s4,0(sp)
    800028fe:	1800                	addi	s0,sp,48
    80002900:	84aa                	mv	s1,a0
    80002902:	8a2e                	mv	s4,a1
    80002904:	89b2                	mv	s3,a2
    80002906:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80002908:	8acff0ef          	jal	800019b4 <myproc>
  if (user_dst) {
    8000290c:	c085                	beqz	s1,8000292c <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    8000290e:	874a                	mv	a4,s2
    80002910:	86ce                	mv	a3,s3
    80002912:	8652                	mv	a2,s4
    80002914:	712c                	ld	a1,96(a0)
    80002916:	7528                	ld	a0,104(a0)
    80002918:	c6bfe0ef          	jal	80001582 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    8000291c:	70a2                	ld	ra,40(sp)
    8000291e:	7402                	ld	s0,32(sp)
    80002920:	64e2                	ld	s1,24(sp)
    80002922:	6942                	ld	s2,16(sp)
    80002924:	69a2                	ld	s3,8(sp)
    80002926:	6a02                	ld	s4,0(sp)
    80002928:	6145                	addi	sp,sp,48
    8000292a:	8082                	ret
    memmove((char *)dst, src, len);
    8000292c:	0009061b          	sext.w	a2,s2
    80002930:	85ce                	mv	a1,s3
    80002932:	8552                	mv	a0,s4
    80002934:	c14fe0ef          	jal	80000d48 <memmove>
    return 0;
    80002938:	8526                	mv	a0,s1
    8000293a:	b7cd                	j	8000291c <either_copyout+0x2c>

000000008000293c <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    8000293c:	7179                	addi	sp,sp,-48
    8000293e:	f406                	sd	ra,40(sp)
    80002940:	f022                	sd	s0,32(sp)
    80002942:	ec26                	sd	s1,24(sp)
    80002944:	e84a                	sd	s2,16(sp)
    80002946:	e44e                	sd	s3,8(sp)
    80002948:	e052                	sd	s4,0(sp)
    8000294a:	1800                	addi	s0,sp,48
    8000294c:	8a2a                	mv	s4,a0
    8000294e:	84ae                	mv	s1,a1
    80002950:	89b2                	mv	s3,a2
    80002952:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80002954:	860ff0ef          	jal	800019b4 <myproc>
  if (user_src) {
    80002958:	c085                	beqz	s1,80002978 <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    8000295a:	874a                	mv	a4,s2
    8000295c:	86ce                	mv	a3,s3
    8000295e:	8652                	mv	a2,s4
    80002960:	712c                	ld	a1,96(a0)
    80002962:	7528                	ld	a0,104(a0)
    80002964:	ce5fe0ef          	jal	80001648 <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    80002968:	70a2                	ld	ra,40(sp)
    8000296a:	7402                	ld	s0,32(sp)
    8000296c:	64e2                	ld	s1,24(sp)
    8000296e:	6942                	ld	s2,16(sp)
    80002970:	69a2                	ld	s3,8(sp)
    80002972:	6a02                	ld	s4,0(sp)
    80002974:	6145                	addi	sp,sp,48
    80002976:	8082                	ret
    memmove(dst, (char *)src, len);
    80002978:	0009061b          	sext.w	a2,s2
    8000297c:	85ce                	mv	a1,s3
    8000297e:	8552                	mv	a0,s4
    80002980:	bc8fe0ef          	jal	80000d48 <memmove>
    return 0;
    80002984:	8526                	mv	a0,s1
    80002986:	b7cd                	j	80002968 <either_copyin+0x2c>

0000000080002988 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002988:	715d                	addi	sp,sp,-80
    8000298a:	e486                	sd	ra,72(sp)
    8000298c:	e0a2                	sd	s0,64(sp)
    8000298e:	fc26                	sd	s1,56(sp)
    80002990:	f84a                	sd	s2,48(sp)
    80002992:	f44e                	sd	s3,40(sp)
    80002994:	f052                	sd	s4,32(sp)
    80002996:	ec56                	sd	s5,24(sp)
    80002998:	e85a                	sd	s6,16(sp)
    8000299a:	e45e                	sd	s7,8(sp)
    8000299c:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    8000299e:	00005517          	auipc	a0,0x5
    800029a2:	6da50513          	addi	a0,a0,1754 # 80008078 <etext+0x78>
    800029a6:	b65fd0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    800029aa:	00011497          	auipc	s1,0x11
    800029ae:	29648493          	addi	s1,s1,662 # 80013c40 <proc+0x170>
    800029b2:	00017917          	auipc	s2,0x17
    800029b6:	28e90913          	addi	s2,s2,654 # 80019c40 <bcache+0x158>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800029ba:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    800029bc:	00006997          	auipc	s3,0x6
    800029c0:	86c98993          	addi	s3,s3,-1940 # 80008228 <etext+0x228>
    printk("%d %s %s", p->pid, state, p->name);
    800029c4:	00006a97          	auipc	s5,0x6
    800029c8:	86ca8a93          	addi	s5,s5,-1940 # 80008230 <etext+0x230>
    printk("\n");
    800029cc:	00005a17          	auipc	s4,0x5
    800029d0:	6aca0a13          	addi	s4,s4,1708 # 80008078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800029d4:	00006b97          	auipc	s7,0x6
    800029d8:	d84b8b93          	addi	s7,s7,-636 # 80008758 <states.0>
    800029dc:	a829                	j	800029f6 <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    800029de:	ed86a583          	lw	a1,-296(a3)
    800029e2:	8556                	mv	a0,s5
    800029e4:	b27fd0ef          	jal	8000050a <printk>
    printk("\n");
    800029e8:	8552                	mv	a0,s4
    800029ea:	b21fd0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    800029ee:	18048493          	addi	s1,s1,384
    800029f2:	03248263          	beq	s1,s2,80002a16 <procdump+0x8e>
    if (p->state == UNUSED)
    800029f6:	86a6                	mv	a3,s1
    800029f8:	ec04a783          	lw	a5,-320(s1)
    800029fc:	dbed                	beqz	a5,800029ee <procdump+0x66>
      state = "???";
    800029fe:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002a00:	fcfb6fe3          	bltu	s6,a5,800029de <procdump+0x56>
    80002a04:	02079713          	slli	a4,a5,0x20
    80002a08:	01d75793          	srli	a5,a4,0x1d
    80002a0c:	97de                	add	a5,a5,s7
    80002a0e:	6390                	ld	a2,0(a5)
    80002a10:	f679                	bnez	a2,800029de <procdump+0x56>
      state = "???";
    80002a12:	864e                	mv	a2,s3
    80002a14:	b7e9                	j	800029de <procdump+0x56>
  }
}
    80002a16:	60a6                	ld	ra,72(sp)
    80002a18:	6406                	ld	s0,64(sp)
    80002a1a:	74e2                	ld	s1,56(sp)
    80002a1c:	7942                	ld	s2,48(sp)
    80002a1e:	79a2                	ld	s3,40(sp)
    80002a20:	7a02                	ld	s4,32(sp)
    80002a22:	6ae2                	ld	s5,24(sp)
    80002a24:	6b42                	ld	s6,16(sp)
    80002a26:	6ba2                	ld	s7,8(sp)
    80002a28:	6161                	addi	sp,sp,80
    80002a2a:	8082                	ret

0000000080002a2c <kgetprocs>:

// Copy info about up to max in-use processes to the user array at uaddr.
// Returns the number of entries written, or -1 on error.
int
kgetprocs(uint64 uaddr, int max)
{
    80002a2c:	7159                	addi	sp,sp,-112
    80002a2e:	f486                	sd	ra,104(sp)
    80002a30:	f0a2                	sd	s0,96(sp)
    80002a32:	eca6                	sd	s1,88(sp)
    80002a34:	e4ce                	sd	s3,72(sp)
    80002a36:	f85a                	sd	s6,48(sp)
    80002a38:	e46e                	sd	s11,8(sp)
    80002a3a:	1880                	addi	s0,sp,112
    80002a3c:	84aa                	mv	s1,a0
    80002a3e:	8daa                	mv	s11,a0
    80002a40:	8b2e                	mv	s6,a1
  struct proc *p, *cp = myproc();
    80002a42:	f73fe0ef          	jal	800019b4 <myproc>
  struct pinfo *tmp;
  int n = 0;

  if (max <= 0 || uaddr == 0)
    80002a46:	11605a63          	blez	s6,80002b5a <kgetprocs+0x12e>
    80002a4a:	e86a                	sd	s10,16(sp)
    80002a4c:	8d2a                	mv	s10,a0
    80002a4e:	10048563          	beqz	s1,80002b58 <kgetprocs+0x12c>
    80002a52:	f062                	sd	s8,32(sp)
    return -1;

  // A page-sized buffer: NPROC * sizeof(struct pinfo) is too big for
  // the small kernel stack, so take a page from the allocator.
  tmp = kalloc();
    80002a54:	8fafe0ef          	jal	80000b4e <kalloc>
    80002a58:	8c2a                	mv	s8,a0
  if (tmp == 0)
    80002a5a:	10050263          	beqz	a0,80002b5e <kgetprocs+0x132>
    80002a5e:	e8ca                	sd	s2,80(sp)
    80002a60:	e0d2                	sd	s4,64(sp)
    80002a62:	fc56                	sd	s5,56(sp)
    80002a64:	f45e                	sd	s7,40(sp)
    80002a66:	ec66                	sd	s9,24(sp)
    return -1;

  acquire(&wait_lock); // protects p->parent; taken before p->lock, like kwait
    80002a68:	00011517          	auipc	a0,0x11
    80002a6c:	c3050513          	addi	a0,a0,-976 # 80013698 <wait_lock>
    80002a70:	9b8fe0ef          	jal	80000c28 <acquire>
  int n = 0;
    80002a74:	4981                	li	s3,0
  for (p = proc; p < &proc[NPROC] && n < max; p++) {
    80002a76:	00011497          	auipc	s1,0x11
    80002a7a:	05a48493          	addi	s1,s1,90 # 80013ad0 <proc>
    if (p->state != UNUSED) {
      tmp[n].pid = p->pid;
      tmp[n].ppid = p->parent ? p->parent->pid : 0; // init has no parent
      tmp[n].state = p->state;
      tmp[n].sz = p->sz;
      safestrcpy(tmp[n].name, p->name, sizeof(tmp[n].name));
    80002a7e:	4cc1                	li	s9,16
  for (p = proc; p < &proc[NPROC] && n < max; p++) {
    80002a80:	00017b97          	auipc	s7,0x17
    80002a84:	050b8b93          	addi	s7,s7,80 # 80019ad0 <tickslock>
    80002a88:	a0b9                	j	80002ad6 <kgetprocs+0xaa>
      tmp[n].ppid = p->parent ? p->parent->pid : 0; // init has no parent
    80002a8a:	473c                	lw	a5,72(a4)
    80002a8c:	00f92223          	sw	a5,4(s2)
      tmp[n].state = p->state;
    80002a90:	589c                	lw	a5,48(s1)
    80002a92:	00f92423          	sw	a5,8(s2)
      tmp[n].sz = p->sz;
    80002a96:	70bc                	ld	a5,96(s1)
    80002a98:	00f93823          	sd	a5,16(s2)
      safestrcpy(tmp[n].name, p->name, sizeof(tmp[n].name));
    80002a9c:	8666                	mv	a2,s9
    80002a9e:	170a8593          	addi	a1,s5,368
    80002aa2:	01890513          	addi	a0,s2,24
    80002aa6:	b96fe0ef          	jal	80000e3c <safestrcpy>
      tmp[n].queue_level = p->queue_level;
    80002aaa:	409c                	lw	a5,0(s1)
    80002aac:	02f92423          	sw	a5,40(s2)
      tmp[n].waiting_time = p->waiting_time;
    80002ab0:	449c                	lw	a5,8(s1)
    80002ab2:	02f92623          	sw	a5,44(s2)
      tmp[n].burst_time = p->burst_time;
    80002ab6:	44dc                	lw	a5,12(s1)
    80002ab8:	02f92823          	sw	a5,48(s2)
      tmp[n].confidence = p->confidence;
    80002abc:	489c                	lw	a5,16(s1)
    80002abe:	02f92a23          	sw	a5,52(s2)
      n++;
    80002ac2:	2985                	addiw	s3,s3,1
    }
    release(&p->lock);
    80002ac4:	8552                	mv	a0,s4
    80002ac6:	9eafe0ef          	jal	80000cb0 <release>
  for (p = proc; p < &proc[NPROC] && n < max; p++) {
    80002aca:	18048493          	addi	s1,s1,384
    80002ace:	0369d963          	bge	s3,s6,80002b00 <kgetprocs+0xd4>
    80002ad2:	0374f763          	bgeu	s1,s7,80002b00 <kgetprocs+0xd4>
    acquire(&p->lock);
    80002ad6:	8aa6                	mv	s5,s1
    80002ad8:	01848a13          	addi	s4,s1,24
    80002adc:	8552                	mv	a0,s4
    80002ade:	94afe0ef          	jal	80000c28 <acquire>
    if (p->state != UNUSED) {
    80002ae2:	589c                	lw	a5,48(s1)
    80002ae4:	d3e5                	beqz	a5,80002ac4 <kgetprocs+0x98>
      tmp[n].pid = p->pid;
    80002ae6:	00399913          	slli	s2,s3,0x3
    80002aea:	41390933          	sub	s2,s2,s3
    80002aee:	090e                	slli	s2,s2,0x3
    80002af0:	9962                	add	s2,s2,s8
    80002af2:	44bc                	lw	a5,72(s1)
    80002af4:	00f92023          	sw	a5,0(s2)
      tmp[n].ppid = p->parent ? p->parent->pid : 0; // init has no parent
    80002af8:	68b8                	ld	a4,80(s1)
    80002afa:	4781                	li	a5,0
    80002afc:	f759                	bnez	a4,80002a8a <kgetprocs+0x5e>
    80002afe:	b779                	j	80002a8c <kgetprocs+0x60>
  }
  release(&wait_lock);
    80002b00:	00011517          	auipc	a0,0x11
    80002b04:	b9850513          	addi	a0,a0,-1128 # 80013698 <wait_lock>
    80002b08:	9a8fe0ef          	jal	80000cb0 <release>

  // copyout may block, so do it with no locks held.
  if (n > 0 && copyout(cp->pagetable, cp->sz, uaddr, (char *)tmp,
    80002b0c:	03304563          	bgtz	s3,80002b36 <kgetprocs+0x10a>
                       n * sizeof(struct pinfo)) < 0)
    n = -1;

  kfree(tmp);
    80002b10:	8562                	mv	a0,s8
    80002b12:	f55fd0ef          	jal	80000a66 <kfree>
  return n;
    80002b16:	6946                	ld	s2,80(sp)
    80002b18:	6a06                	ld	s4,64(sp)
    80002b1a:	7ae2                	ld	s5,56(sp)
    80002b1c:	7ba2                	ld	s7,40(sp)
    80002b1e:	7c02                	ld	s8,32(sp)
    80002b20:	6ce2                	ld	s9,24(sp)
    80002b22:	6d42                	ld	s10,16(sp)
}
    80002b24:	854e                	mv	a0,s3
    80002b26:	70a6                	ld	ra,104(sp)
    80002b28:	7406                	ld	s0,96(sp)
    80002b2a:	64e6                	ld	s1,88(sp)
    80002b2c:	69a6                	ld	s3,72(sp)
    80002b2e:	7b42                	ld	s6,48(sp)
    80002b30:	6da2                	ld	s11,8(sp)
    80002b32:	6165                	addi	sp,sp,112
    80002b34:	8082                	ret
                       n * sizeof(struct pinfo)) < 0)
    80002b36:	00399713          	slli	a4,s3,0x3
    80002b3a:	41370733          	sub	a4,a4,s3
  if (n > 0 && copyout(cp->pagetable, cp->sz, uaddr, (char *)tmp,
    80002b3e:	070e                	slli	a4,a4,0x3
    80002b40:	86e2                	mv	a3,s8
    80002b42:	866e                	mv	a2,s11
    80002b44:	060d3583          	ld	a1,96(s10) # fffffffffffff060 <end+0xffffffff7ffda1b0>
    80002b48:	068d3503          	ld	a0,104(s10)
    80002b4c:	a37fe0ef          	jal	80001582 <copyout>
    80002b50:	fc0550e3          	bgez	a0,80002b10 <kgetprocs+0xe4>
    n = -1;
    80002b54:	59fd                	li	s3,-1
    80002b56:	bf6d                	j	80002b10 <kgetprocs+0xe4>
    80002b58:	6d42                	ld	s10,16(sp)
    return -1;
    80002b5a:	59fd                	li	s3,-1
    80002b5c:	b7e1                	j	80002b24 <kgetprocs+0xf8>
    return -1;
    80002b5e:	59fd                	li	s3,-1
    80002b60:	7c02                	ld	s8,32(sp)
    80002b62:	6d42                	ld	s10,16(sp)
    80002b64:	b7c1                	j	80002b24 <kgetprocs+0xf8>

0000000080002b66 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002b66:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002b6a:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    80002b6e:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80002b70:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80002b72:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002b76:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002b7a:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    80002b7e:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80002b82:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80002b86:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002b8a:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    80002b8e:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80002b92:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80002b96:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002b9a:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    80002b9e:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80002ba2:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80002ba4:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80002ba6:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002baa:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    80002bae:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    80002bb2:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80002bb6:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002bba:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    80002bbe:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    80002bc2:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80002bc6:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002bca:	0685bd83          	ld	s11,104(a1)
        
        ret
    80002bce:	8082                	ret

0000000080002bd0 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002bd0:	1141                	addi	sp,sp,-16
    80002bd2:	e406                	sd	ra,8(sp)
    80002bd4:	e022                	sd	s0,0(sp)
    80002bd6:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002bd8:	00005597          	auipc	a1,0x5
    80002bdc:	69858593          	addi	a1,a1,1688 # 80008270 <etext+0x270>
    80002be0:	00017517          	auipc	a0,0x17
    80002be4:	ef050513          	addi	a0,a0,-272 # 80019ad0 <tickslock>
    80002be8:	fc1fd0ef          	jal	80000ba8 <initlock>
}
    80002bec:	60a2                	ld	ra,8(sp)
    80002bee:	6402                	ld	s0,0(sp)
    80002bf0:	0141                	addi	sp,sp,16
    80002bf2:	8082                	ret

0000000080002bf4 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002bf4:	1141                	addi	sp,sp,-16
    80002bf6:	e406                	sd	ra,8(sp)
    80002bf8:	e022                	sd	s0,0(sp)
    80002bfa:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002bfc:	00003797          	auipc	a5,0x3
    80002c00:	22478793          	addi	a5,a5,548 # 80005e20 <kernelvec>
    80002c04:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002c08:	60a2                	ld	ra,8(sp)
    80002c0a:	6402                	ld	s0,0(sp)
    80002c0c:	0141                	addi	sp,sp,16
    80002c0e:	8082                	ret

0000000080002c10 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002c10:	1141                	addi	sp,sp,-16
    80002c12:	e406                	sd	ra,8(sp)
    80002c14:	e022                	sd	s0,0(sp)
    80002c16:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002c18:	d9dfe0ef          	jal	800019b4 <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002c1c:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002c20:	04000737          	lui	a4,0x4000
    80002c24:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80002c26:	0732                	slli	a4,a4,0xc
    80002c28:	00004797          	auipc	a5,0x4
    80002c2c:	3d878793          	addi	a5,a5,984 # 80007000 <_trampoline>
    80002c30:	00004697          	auipc	a3,0x4
    80002c34:	3d068693          	addi	a3,a3,976 # 80007000 <_trampoline>
    80002c38:	8f95                	sub	a5,a5,a3
    80002c3a:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002c3c:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002c40:	793c                	ld	a5,112(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    80002c42:	18002773          	csrr	a4,satp
    80002c46:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002c48:	7938                	ld	a4,112(a0)
    80002c4a:	6d3c                	ld	a5,88(a0)
    80002c4c:	6685                	lui	a3,0x1
    80002c4e:	97b6                	add	a5,a5,a3
    80002c50:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002c52:	793c                	ld	a5,112(a0)
    80002c54:	00000717          	auipc	a4,0x0
    80002c58:	10070713          	addi	a4,a4,256 # 80002d54 <usertrap>
    80002c5c:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    80002c5e:	793c                	ld	a5,112(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    80002c60:	8712                	mv	a4,tp
    80002c62:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002c64:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002c68:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002c6c:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80002c70:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002c74:	793c                	ld	a5,112(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002c76:	6f9c                	ld	a5,24(a5)
    80002c78:	14179073          	csrw	sepc,a5
}
    80002c7c:	60a2                	ld	ra,8(sp)
    80002c7e:	6402                	ld	s0,0(sp)
    80002c80:	0141                	addi	sp,sp,16
    80002c82:	8082                	ret

0000000080002c84 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002c84:	1141                	addi	sp,sp,-16
    80002c86:	e406                	sd	ra,8(sp)
    80002c88:	e022                	sd	s0,0(sp)
    80002c8a:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80002c8c:	cf5fe0ef          	jal	80001980 <cpuid>
    80002c90:	cd11                	beqz	a0,80002cac <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    80002c92:	c01027f3          	rdtime	a5
    #ifdef SCHEDULER_MLFQ
      mlfq_age_processes();
    #endif
  }

  w_stimecmp(r_time() + 1000000);
    80002c96:	000f4737          	lui	a4,0xf4
    80002c9a:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80002c9e:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    80002ca0:	14d79073          	csrw	stimecmp,a5
}
    80002ca4:	60a2                	ld	ra,8(sp)
    80002ca6:	6402                	ld	s0,0(sp)
    80002ca8:	0141                	addi	sp,sp,16
    80002caa:	8082                	ret
    acquire(&tickslock);
    80002cac:	00017517          	auipc	a0,0x17
    80002cb0:	e2450513          	addi	a0,a0,-476 # 80019ad0 <tickslock>
    80002cb4:	f75fd0ef          	jal	80000c28 <acquire>
    ticks++;
    80002cb8:	00009717          	auipc	a4,0x9
    80002cbc:	8b070713          	addi	a4,a4,-1872 # 8000b568 <ticks>
    80002cc0:	431c                	lw	a5,0(a4)
    80002cc2:	2785                	addiw	a5,a5,1
    80002cc4:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    80002cc6:	853a                	mv	a0,a4
    80002cc8:	8afff0ef          	jal	80002576 <wakeup>
    release(&tickslock);
    80002ccc:	00017517          	auipc	a0,0x17
    80002cd0:	e0450513          	addi	a0,a0,-508 # 80019ad0 <tickslock>
    80002cd4:	fddfd0ef          	jal	80000cb0 <release>
      mlfq_age_processes();
    80002cd8:	8c8ff0ef          	jal	80001da0 <mlfq_age_processes>
    80002cdc:	bf5d                	j	80002c92 <clockintr+0xe>

0000000080002cde <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002cde:	1101                	addi	sp,sp,-32
    80002ce0:	ec06                	sd	ra,24(sp)
    80002ce2:	e822                	sd	s0,16(sp)
    80002ce4:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    80002ce6:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    80002cea:	57fd                	li	a5,-1
    80002cec:	17fe                	slli	a5,a5,0x3f
    80002cee:	07a5                	addi	a5,a5,9
    80002cf0:	00f70c63          	beq	a4,a5,80002d08 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    80002cf4:	57fd                	li	a5,-1
    80002cf6:	17fe                	slli	a5,a5,0x3f
    80002cf8:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80002cfa:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    80002cfc:	04f70863          	beq	a4,a5,80002d4c <devintr+0x6e>
  }
}
    80002d00:	60e2                	ld	ra,24(sp)
    80002d02:	6442                	ld	s0,16(sp)
    80002d04:	6105                	addi	sp,sp,32
    80002d06:	8082                	ret
    80002d08:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002d0a:	1c4030ef          	jal	80005ece <plic_claim>
    80002d0e:	872a                	mv	a4,a0
    80002d10:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80002d12:	47a9                	li	a5,10
    80002d14:	00f50963          	beq	a0,a5,80002d26 <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    80002d18:	4785                	li	a5,1
    80002d1a:	00f50963          	beq	a0,a5,80002d2c <devintr+0x4e>
    return 1;
    80002d1e:	4505                	li	a0,1
    } else if (irq) {
    80002d20:	eb09                	bnez	a4,80002d32 <devintr+0x54>
    80002d22:	64a2                	ld	s1,8(sp)
    80002d24:	bff1                	j	80002d00 <devintr+0x22>
      uartintr();
    80002d26:	cc9fd0ef          	jal	800009ee <uartintr>
    if (irq)
    80002d2a:	a819                	j	80002d40 <devintr+0x62>
      virtio_disk_intr();
    80002d2c:	65e030ef          	jal	8000638a <virtio_disk_intr>
    if (irq)
    80002d30:	a801                	j	80002d40 <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    80002d32:	85ba                	mv	a1,a4
    80002d34:	00005517          	auipc	a0,0x5
    80002d38:	54450513          	addi	a0,a0,1348 # 80008278 <etext+0x278>
    80002d3c:	fcefd0ef          	jal	8000050a <printk>
      plic_complete(irq);
    80002d40:	8526                	mv	a0,s1
    80002d42:	1ae030ef          	jal	80005ef0 <plic_complete>
    return 1;
    80002d46:	4505                	li	a0,1
    80002d48:	64a2                	ld	s1,8(sp)
    80002d4a:	bf5d                	j	80002d00 <devintr+0x22>
    clockintr();
    80002d4c:	f39ff0ef          	jal	80002c84 <clockintr>
    return 2;
    80002d50:	4509                	li	a0,2
    80002d52:	b77d                	j	80002d00 <devintr+0x22>

0000000080002d54 <usertrap>:
{
    80002d54:	1101                	addi	sp,sp,-32
    80002d56:	ec06                	sd	ra,24(sp)
    80002d58:	e822                	sd	s0,16(sp)
    80002d5a:	e426                	sd	s1,8(sp)
    80002d5c:	e04a                	sd	s2,0(sp)
    80002d5e:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002d60:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    80002d64:	1007f793          	andi	a5,a5,256
    80002d68:	eba5                	bnez	a5,80002dd8 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002d6a:	00003797          	auipc	a5,0x3
    80002d6e:	0b678793          	addi	a5,a5,182 # 80005e20 <kernelvec>
    80002d72:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002d76:	c3ffe0ef          	jal	800019b4 <myproc>
    80002d7a:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002d7c:	793c                	ld	a5,112(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002d7e:	14102773          	csrr	a4,sepc
    80002d82:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    80002d84:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    80002d88:	47a1                	li	a5,8
    80002d8a:	04f70d63          	beq	a4,a5,80002de4 <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    80002d8e:	f51ff0ef          	jal	80002cde <devintr>
    80002d92:	892a                	mv	s2,a0
    80002d94:	e54d                	bnez	a0,80002e3e <usertrap+0xea>
    80002d96:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002d9a:	47bd                	li	a5,15
    80002d9c:	08f70463          	beq	a4,a5,80002e24 <usertrap+0xd0>
    80002da0:	14202773          	csrr	a4,scause
    80002da4:	47b5                	li	a5,13
    80002da6:	06f70f63          	beq	a4,a5,80002e24 <usertrap+0xd0>
    80002daa:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80002dae:	44b0                	lw	a2,72(s1)
    80002db0:	00005517          	auipc	a0,0x5
    80002db4:	50850513          	addi	a0,a0,1288 # 800082b8 <etext+0x2b8>
    80002db8:	f52fd0ef          	jal	8000050a <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002dbc:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002dc0:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80002dc4:	00005517          	auipc	a0,0x5
    80002dc8:	52450513          	addi	a0,a0,1316 # 800082e8 <etext+0x2e8>
    80002dcc:	f3efd0ef          	jal	8000050a <printk>
    setkilled(p);
    80002dd0:	8526                	mv	a0,s1
    80002dd2:	9b1ff0ef          	jal	80002782 <setkilled>
    80002dd6:	a015                	j	80002dfa <usertrap+0xa6>
    panic("usertrap: not from user mode");
    80002dd8:	00005517          	auipc	a0,0x5
    80002ddc:	4c050513          	addi	a0,a0,1216 # 80008298 <etext+0x298>
    80002de0:	a55fd0ef          	jal	80000834 <panic>
    if (killed(p))
    80002de4:	9cdff0ef          	jal	800027b0 <killed>
    80002de8:	e915                	bnez	a0,80002e1c <usertrap+0xc8>
    p->trapframe->epc += 4;
    80002dea:	78b8                	ld	a4,112(s1)
    80002dec:	6f1c                	ld	a5,24(a4)
    80002dee:	0791                	addi	a5,a5,4
    80002df0:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80002df2:	10016073          	csrsi	sstatus,2
    syscall();
    80002df6:	250000ef          	jal	80003046 <syscall>
  if (killed(p))
    80002dfa:	8526                	mv	a0,s1
    80002dfc:	9b5ff0ef          	jal	800027b0 <killed>
    80002e00:	e521                	bnez	a0,80002e48 <usertrap+0xf4>
  prepare_return();
    80002e02:	e0fff0ef          	jal	80002c10 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002e06:	74a8                	ld	a0,104(s1)
    80002e08:	8131                	srli	a0,a0,0xc
    80002e0a:	57fd                	li	a5,-1
    80002e0c:	17fe                	slli	a5,a5,0x3f
    80002e0e:	8d5d                	or	a0,a0,a5
}
    80002e10:	60e2                	ld	ra,24(sp)
    80002e12:	6442                	ld	s0,16(sp)
    80002e14:	64a2                	ld	s1,8(sp)
    80002e16:	6902                	ld	s2,0(sp)
    80002e18:	6105                	addi	sp,sp,32
    80002e1a:	8082                	ret
      kexit(-1);
    80002e1c:	557d                	li	a0,-1
    80002e1e:	837ff0ef          	jal	80002654 <kexit>
    80002e22:	b7e1                	j	80002dea <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    80002e24:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80002e28:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80002e2c:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80002e2e:	0016b693          	seqz	a3,a3
    80002e32:	70ac                	ld	a1,96(s1)
    80002e34:	74a8                	ld	a0,104(s1)
    80002e36:	ed0fe0ef          	jal	80001506 <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80002e3a:	f161                	bnez	a0,80002dfa <usertrap+0xa6>
    80002e3c:	b7bd                	j	80002daa <usertrap+0x56>
  if (killed(p))
    80002e3e:	8526                	mv	a0,s1
    80002e40:	971ff0ef          	jal	800027b0 <killed>
    80002e44:	c511                	beqz	a0,80002e50 <usertrap+0xfc>
    80002e46:	a011                	j	80002e4a <usertrap+0xf6>
    80002e48:	4901                	li	s2,0
    kexit(-1);
    80002e4a:	557d                	li	a0,-1
    80002e4c:	809ff0ef          	jal	80002654 <kexit>
    if (which_dev == 2 && mlfq_timer_should_yield())
    80002e50:	4789                	li	a5,2
    80002e52:	faf918e3          	bne	s2,a5,80002e02 <usertrap+0xae>
    80002e56:	febfe0ef          	jal	80001e40 <mlfq_timer_should_yield>
    80002e5a:	d545                	beqz	a0,80002e02 <usertrap+0xae>
      yield();
    80002e5c:	e54ff0ef          	jal	800024b0 <yield>
    80002e60:	b74d                	j	80002e02 <usertrap+0xae>

0000000080002e62 <kerneltrap>:
{
    80002e62:	7179                	addi	sp,sp,-48
    80002e64:	f406                	sd	ra,40(sp)
    80002e66:	f022                	sd	s0,32(sp)
    80002e68:	ec26                	sd	s1,24(sp)
    80002e6a:	e84a                	sd	s2,16(sp)
    80002e6c:	e44e                	sd	s3,8(sp)
    80002e6e:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002e70:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002e74:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    80002e78:	142027f3          	csrr	a5,scause
    80002e7c:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    80002e7e:	1004f793          	andi	a5,s1,256
    80002e82:	c795                	beqz	a5,80002eae <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80002e84:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002e88:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    80002e8a:	eb85                	bnez	a5,80002eba <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    80002e8c:	e53ff0ef          	jal	80002cde <devintr>
    80002e90:	c91d                	beqz	a0,80002ec6 <kerneltrap+0x64>
    if (which_dev == 2 && myproc() != 0 &&
    80002e92:	4789                	li	a5,2
    80002e94:	04f50a63          	beq	a0,a5,80002ee8 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    80002e98:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80002e9c:	10049073          	csrw	sstatus,s1
}
    80002ea0:	70a2                	ld	ra,40(sp)
    80002ea2:	7402                	ld	s0,32(sp)
    80002ea4:	64e2                	ld	s1,24(sp)
    80002ea6:	6942                	ld	s2,16(sp)
    80002ea8:	69a2                	ld	s3,8(sp)
    80002eaa:	6145                	addi	sp,sp,48
    80002eac:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002eae:	00005517          	auipc	a0,0x5
    80002eb2:	46250513          	addi	a0,a0,1122 # 80008310 <etext+0x310>
    80002eb6:	97ffd0ef          	jal	80000834 <panic>
    panic("kerneltrap: interrupts enabled");
    80002eba:	00005517          	auipc	a0,0x5
    80002ebe:	47e50513          	addi	a0,a0,1150 # 80008338 <etext+0x338>
    80002ec2:	973fd0ef          	jal	80000834 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80002ec6:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002eca:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80002ece:	85ce                	mv	a1,s3
    80002ed0:	00005517          	auipc	a0,0x5
    80002ed4:	48850513          	addi	a0,a0,1160 # 80008358 <etext+0x358>
    80002ed8:	e32fd0ef          	jal	8000050a <printk>
    panic("kerneltrap");
    80002edc:	00005517          	auipc	a0,0x5
    80002ee0:	4a450513          	addi	a0,a0,1188 # 80008380 <etext+0x380>
    80002ee4:	951fd0ef          	jal	80000834 <panic>
    if (which_dev == 2 && myproc() != 0 &&
    80002ee8:	acdfe0ef          	jal	800019b4 <myproc>
    80002eec:	d555                	beqz	a0,80002e98 <kerneltrap+0x36>
        mlfq_timer_should_yield())
    80002eee:	f53fe0ef          	jal	80001e40 <mlfq_timer_should_yield>
    if (which_dev == 2 && myproc() != 0 &&
    80002ef2:	d15d                	beqz	a0,80002e98 <kerneltrap+0x36>
      yield();
    80002ef4:	dbcff0ef          	jal	800024b0 <yield>
    80002ef8:	b745                	j	80002e98 <kerneltrap+0x36>

0000000080002efa <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002efa:	1101                	addi	sp,sp,-32
    80002efc:	ec06                	sd	ra,24(sp)
    80002efe:	e822                	sd	s0,16(sp)
    80002f00:	e426                	sd	s1,8(sp)
    80002f02:	1000                	addi	s0,sp,32
    80002f04:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002f06:	aaffe0ef          	jal	800019b4 <myproc>
  switch (n) {
    80002f0a:	4795                	li	a5,5
    80002f0c:	0497e163          	bltu	a5,s1,80002f4e <argraw+0x54>
    80002f10:	048a                	slli	s1,s1,0x2
    80002f12:	00006717          	auipc	a4,0x6
    80002f16:	87670713          	addi	a4,a4,-1930 # 80008788 <states.0+0x30>
    80002f1a:	94ba                	add	s1,s1,a4
    80002f1c:	409c                	lw	a5,0(s1)
    80002f1e:	97ba                	add	a5,a5,a4
    80002f20:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002f22:	793c                	ld	a5,112(a0)
    80002f24:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002f26:	60e2                	ld	ra,24(sp)
    80002f28:	6442                	ld	s0,16(sp)
    80002f2a:	64a2                	ld	s1,8(sp)
    80002f2c:	6105                	addi	sp,sp,32
    80002f2e:	8082                	ret
    return p->trapframe->a1;
    80002f30:	793c                	ld	a5,112(a0)
    80002f32:	7fa8                	ld	a0,120(a5)
    80002f34:	bfcd                	j	80002f26 <argraw+0x2c>
    return p->trapframe->a2;
    80002f36:	793c                	ld	a5,112(a0)
    80002f38:	63c8                	ld	a0,128(a5)
    80002f3a:	b7f5                	j	80002f26 <argraw+0x2c>
    return p->trapframe->a3;
    80002f3c:	793c                	ld	a5,112(a0)
    80002f3e:	67c8                	ld	a0,136(a5)
    80002f40:	b7dd                	j	80002f26 <argraw+0x2c>
    return p->trapframe->a4;
    80002f42:	793c                	ld	a5,112(a0)
    80002f44:	6bc8                	ld	a0,144(a5)
    80002f46:	b7c5                	j	80002f26 <argraw+0x2c>
    return p->trapframe->a5;
    80002f48:	793c                	ld	a5,112(a0)
    80002f4a:	6fc8                	ld	a0,152(a5)
    80002f4c:	bfe9                	j	80002f26 <argraw+0x2c>
  panic("argraw");
    80002f4e:	00005517          	auipc	a0,0x5
    80002f52:	44250513          	addi	a0,a0,1090 # 80008390 <etext+0x390>
    80002f56:	8dffd0ef          	jal	80000834 <panic>

0000000080002f5a <fetchaddr>:
{
    80002f5a:	1101                	addi	sp,sp,-32
    80002f5c:	ec06                	sd	ra,24(sp)
    80002f5e:	e822                	sd	s0,16(sp)
    80002f60:	e426                	sd	s1,8(sp)
    80002f62:	e04a                	sd	s2,0(sp)
    80002f64:	1000                	addi	s0,sp,32
    80002f66:	84aa                	mv	s1,a0
    80002f68:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002f6a:	a4bfe0ef          	jal	800019b4 <myproc>
  if (addr >= p->sz ||
    80002f6e:	712c                	ld	a1,96(a0)
    80002f70:	02b4f663          	bgeu	s1,a1,80002f9c <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002f74:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80002f78:	02f5e463          	bltu	a1,a5,80002fa0 <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80002f7c:	4721                	li	a4,8
    80002f7e:	86a6                	mv	a3,s1
    80002f80:	864a                	mv	a2,s2
    80002f82:	7528                	ld	a0,104(a0)
    80002f84:	ec4fe0ef          	jal	80001648 <copyin>
    80002f88:	00a03533          	snez	a0,a0
    80002f8c:	40a0053b          	negw	a0,a0
}
    80002f90:	60e2                	ld	ra,24(sp)
    80002f92:	6442                	ld	s0,16(sp)
    80002f94:	64a2                	ld	s1,8(sp)
    80002f96:	6902                	ld	s2,0(sp)
    80002f98:	6105                	addi	sp,sp,32
    80002f9a:	8082                	ret
    return -1;
    80002f9c:	557d                	li	a0,-1
    80002f9e:	bfcd                	j	80002f90 <fetchaddr+0x36>
    80002fa0:	557d                	li	a0,-1
    80002fa2:	b7fd                	j	80002f90 <fetchaddr+0x36>

0000000080002fa4 <fetchstr>:
{
    80002fa4:	7179                	addi	sp,sp,-48
    80002fa6:	f406                	sd	ra,40(sp)
    80002fa8:	f022                	sd	s0,32(sp)
    80002faa:	ec26                	sd	s1,24(sp)
    80002fac:	e84a                	sd	s2,16(sp)
    80002fae:	e44e                	sd	s3,8(sp)
    80002fb0:	1800                	addi	s0,sp,48
    80002fb2:	89aa                	mv	s3,a0
    80002fb4:	84ae                	mv	s1,a1
    80002fb6:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002fb8:	9fdfe0ef          	jal	800019b4 <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80002fbc:	874a                	mv	a4,s2
    80002fbe:	86ce                	mv	a3,s3
    80002fc0:	8626                	mv	a2,s1
    80002fc2:	712c                	ld	a1,96(a0)
    80002fc4:	7528                	ld	a0,104(a0)
    80002fc6:	f1efe0ef          	jal	800016e4 <copyinstr>
    80002fca:	00054c63          	bltz	a0,80002fe2 <fetchstr+0x3e>
  return strlen(buf);
    80002fce:	8526                	mv	a0,s1
    80002fd0:	ea3fd0ef          	jal	80000e72 <strlen>
}
    80002fd4:	70a2                	ld	ra,40(sp)
    80002fd6:	7402                	ld	s0,32(sp)
    80002fd8:	64e2                	ld	s1,24(sp)
    80002fda:	6942                	ld	s2,16(sp)
    80002fdc:	69a2                	ld	s3,8(sp)
    80002fde:	6145                	addi	sp,sp,48
    80002fe0:	8082                	ret
    return -1;
    80002fe2:	557d                	li	a0,-1
    80002fe4:	bfc5                	j	80002fd4 <fetchstr+0x30>

0000000080002fe6 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002fe6:	1101                	addi	sp,sp,-32
    80002fe8:	ec06                	sd	ra,24(sp)
    80002fea:	e822                	sd	s0,16(sp)
    80002fec:	e426                	sd	s1,8(sp)
    80002fee:	1000                	addi	s0,sp,32
    80002ff0:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002ff2:	f09ff0ef          	jal	80002efa <argraw>
    80002ff6:	c088                	sw	a0,0(s1)
}
    80002ff8:	60e2                	ld	ra,24(sp)
    80002ffa:	6442                	ld	s0,16(sp)
    80002ffc:	64a2                	ld	s1,8(sp)
    80002ffe:	6105                	addi	sp,sp,32
    80003000:	8082                	ret

0000000080003002 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80003002:	1101                	addi	sp,sp,-32
    80003004:	ec06                	sd	ra,24(sp)
    80003006:	e822                	sd	s0,16(sp)
    80003008:	e426                	sd	s1,8(sp)
    8000300a:	1000                	addi	s0,sp,32
    8000300c:	84ae                	mv	s1,a1
  *ip = argraw(n);
    8000300e:	eedff0ef          	jal	80002efa <argraw>
    80003012:	e088                	sd	a0,0(s1)
}
    80003014:	60e2                	ld	ra,24(sp)
    80003016:	6442                	ld	s0,16(sp)
    80003018:	64a2                	ld	s1,8(sp)
    8000301a:	6105                	addi	sp,sp,32
    8000301c:	8082                	ret

000000008000301e <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    8000301e:	1101                	addi	sp,sp,-32
    80003020:	ec06                	sd	ra,24(sp)
    80003022:	e822                	sd	s0,16(sp)
    80003024:	e426                	sd	s1,8(sp)
    80003026:	e04a                	sd	s2,0(sp)
    80003028:	1000                	addi	s0,sp,32
    8000302a:	892e                	mv	s2,a1
    8000302c:	84b2                	mv	s1,a2
  *ip = argraw(n);
    8000302e:	ecdff0ef          	jal	80002efa <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80003032:	8626                	mv	a2,s1
    80003034:	85ca                	mv	a1,s2
    80003036:	f6fff0ef          	jal	80002fa4 <fetchstr>
}
    8000303a:	60e2                	ld	ra,24(sp)
    8000303c:	6442                	ld	s0,16(sp)
    8000303e:	64a2                	ld	s1,8(sp)
    80003040:	6902                	ld	s2,0(sp)
    80003042:	6105                	addi	sp,sp,32
    80003044:	8082                	ret

0000000080003046 <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80003046:	1101                	addi	sp,sp,-32
    80003048:	ec06                	sd	ra,24(sp)
    8000304a:	e822                	sd	s0,16(sp)
    8000304c:	e426                	sd	s1,8(sp)
    8000304e:	e04a                	sd	s2,0(sp)
    80003050:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80003052:	963fe0ef          	jal	800019b4 <myproc>
    80003056:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80003058:	07053903          	ld	s2,112(a0)
    8000305c:	0a893783          	ld	a5,168(s2)
    80003060:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80003064:	37fd                	addiw	a5,a5,-1
    80003066:	475d                	li	a4,23
    80003068:	00f76f63          	bltu	a4,a5,80003086 <syscall+0x40>
    8000306c:	00369713          	slli	a4,a3,0x3
    80003070:	00005797          	auipc	a5,0x5
    80003074:	73078793          	addi	a5,a5,1840 # 800087a0 <syscalls>
    80003078:	97ba                	add	a5,a5,a4
    8000307a:	639c                	ld	a5,0(a5)
    8000307c:	c789                	beqz	a5,80003086 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    8000307e:	9782                	jalr	a5
    80003080:	06a93823          	sd	a0,112(s2)
    80003084:	a829                	j	8000309e <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80003086:	17048613          	addi	a2,s1,368
    8000308a:	44ac                	lw	a1,72(s1)
    8000308c:	00005517          	auipc	a0,0x5
    80003090:	30c50513          	addi	a0,a0,780 # 80008398 <etext+0x398>
    80003094:	c76fd0ef          	jal	8000050a <printk>
    p->trapframe->a0 = -1;
    80003098:	78bc                	ld	a5,112(s1)
    8000309a:	577d                	li	a4,-1
    8000309c:	fbb8                	sd	a4,112(a5)
  }
}
    8000309e:	60e2                	ld	ra,24(sp)
    800030a0:	6442                	ld	s0,16(sp)
    800030a2:	64a2                	ld	s1,8(sp)
    800030a4:	6902                	ld	s2,0(sp)
    800030a6:	6105                	addi	sp,sp,32
    800030a8:	8082                	ret

00000000800030aa <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    800030aa:	1101                	addi	sp,sp,-32
    800030ac:	ec06                	sd	ra,24(sp)
    800030ae:	e822                	sd	s0,16(sp)
    800030b0:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    800030b2:	fec40593          	addi	a1,s0,-20
    800030b6:	4501                	li	a0,0
    800030b8:	f2fff0ef          	jal	80002fe6 <argint>
  kexit(n);
    800030bc:	fec42503          	lw	a0,-20(s0)
    800030c0:	d94ff0ef          	jal	80002654 <kexit>
  return 0; // not reached
}
    800030c4:	4501                	li	a0,0
    800030c6:	60e2                	ld	ra,24(sp)
    800030c8:	6442                	ld	s0,16(sp)
    800030ca:	6105                	addi	sp,sp,32
    800030cc:	8082                	ret

00000000800030ce <sys_getpid>:

uint64
sys_getpid(void)
{
    800030ce:	1141                	addi	sp,sp,-16
    800030d0:	e406                	sd	ra,8(sp)
    800030d2:	e022                	sd	s0,0(sp)
    800030d4:	0800                	addi	s0,sp,16
  return myproc()->pid;
    800030d6:	8dffe0ef          	jal	800019b4 <myproc>
}
    800030da:	4528                	lw	a0,72(a0)
    800030dc:	60a2                	ld	ra,8(sp)
    800030de:	6402                	ld	s0,0(sp)
    800030e0:	0141                	addi	sp,sp,16
    800030e2:	8082                	ret

00000000800030e4 <sys_fork>:

uint64
sys_fork(void)
{
    800030e4:	1141                	addi	sp,sp,-16
    800030e6:	e406                	sd	ra,8(sp)
    800030e8:	e022                	sd	s0,0(sp)
    800030ea:	0800                	addi	s0,sp,16
  return kfork();
    800030ec:	e6bfe0ef          	jal	80001f56 <kfork>
}
    800030f0:	60a2                	ld	ra,8(sp)
    800030f2:	6402                	ld	s0,0(sp)
    800030f4:	0141                	addi	sp,sp,16
    800030f6:	8082                	ret

00000000800030f8 <sys_wait>:

uint64
sys_wait(void)
{
    800030f8:	1101                	addi	sp,sp,-32
    800030fa:	ec06                	sd	ra,24(sp)
    800030fc:	e822                	sd	s0,16(sp)
    800030fe:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80003100:	fe840593          	addi	a1,s0,-24
    80003104:	4501                	li	a0,0
    80003106:	efdff0ef          	jal	80003002 <argaddr>
  return kwait(p);
    8000310a:	fe843503          	ld	a0,-24(s0)
    8000310e:	ed0ff0ef          	jal	800027de <kwait>
}
    80003112:	60e2                	ld	ra,24(sp)
    80003114:	6442                	ld	s0,16(sp)
    80003116:	6105                	addi	sp,sp,32
    80003118:	8082                	ret

000000008000311a <sys_sbrk>:

uint64
sys_sbrk(void)
{
    8000311a:	7179                	addi	sp,sp,-48
    8000311c:	f406                	sd	ra,40(sp)
    8000311e:	f022                	sd	s0,32(sp)
    80003120:	ec26                	sd	s1,24(sp)
    80003122:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80003124:	fd840593          	addi	a1,s0,-40
    80003128:	4501                	li	a0,0
    8000312a:	ebdff0ef          	jal	80002fe6 <argint>
  argint(1, &t);
    8000312e:	fdc40593          	addi	a1,s0,-36
    80003132:	4505                	li	a0,1
    80003134:	eb3ff0ef          	jal	80002fe6 <argint>
  addr = myproc()->sz;
    80003138:	87dfe0ef          	jal	800019b4 <myproc>
    8000313c:	7124                	ld	s1,96(a0)

  if (t == SBRK_EAGER || n < 0) {
    8000313e:	fdc42703          	lw	a4,-36(s0)
    80003142:	4785                	li	a5,1
    80003144:	02f70763          	beq	a4,a5,80003172 <sys_sbrk+0x58>
    80003148:	fd842783          	lw	a5,-40(s0)
    8000314c:	0207c363          	bltz	a5,80003172 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80003150:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80003152:	02000737          	lui	a4,0x2000
    80003156:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80003158:	0736                	slli	a4,a4,0xd
    8000315a:	02f76a63          	bltu	a4,a5,8000318e <sys_sbrk+0x74>
    8000315e:	0297e863          	bltu	a5,s1,8000318e <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80003162:	853fe0ef          	jal	800019b4 <myproc>
    80003166:	fd842703          	lw	a4,-40(s0)
    8000316a:	713c                	ld	a5,96(a0)
    8000316c:	97ba                	add	a5,a5,a4
    8000316e:	f13c                	sd	a5,96(a0)
    80003170:	a039                	j	8000317e <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80003172:	fd842503          	lw	a0,-40(s0)
    80003176:	d7ffe0ef          	jal	80001ef4 <growproc>
    8000317a:	00054863          	bltz	a0,8000318a <sys_sbrk+0x70>
  }
  return addr;
}
    8000317e:	8526                	mv	a0,s1
    80003180:	70a2                	ld	ra,40(sp)
    80003182:	7402                	ld	s0,32(sp)
    80003184:	64e2                	ld	s1,24(sp)
    80003186:	6145                	addi	sp,sp,48
    80003188:	8082                	ret
      return -1;
    8000318a:	54fd                	li	s1,-1
    8000318c:	bfcd                	j	8000317e <sys_sbrk+0x64>
      return -1;
    8000318e:	54fd                	li	s1,-1
    80003190:	b7fd                	j	8000317e <sys_sbrk+0x64>

0000000080003192 <sys_pause>:

uint64
sys_pause(void)
{
    80003192:	7139                	addi	sp,sp,-64
    80003194:	fc06                	sd	ra,56(sp)
    80003196:	f822                	sd	s0,48(sp)
    80003198:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    8000319a:	fcc40593          	addi	a1,s0,-52
    8000319e:	4501                	li	a0,0
    800031a0:	e47ff0ef          	jal	80002fe6 <argint>
  if (n < 0)
    800031a4:	fcc42783          	lw	a5,-52(s0)
    800031a8:	0807c063          	bltz	a5,80003228 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    800031ac:	00017517          	auipc	a0,0x17
    800031b0:	92450513          	addi	a0,a0,-1756 # 80019ad0 <tickslock>
    800031b4:	a75fd0ef          	jal	80000c28 <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    800031b8:	fcc42783          	lw	a5,-52(s0)
    800031bc:	cbb9                	beqz	a5,80003212 <sys_pause+0x80>
    800031be:	f426                	sd	s1,40(sp)
    800031c0:	f04a                	sd	s2,32(sp)
    800031c2:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    800031c4:	00008997          	auipc	s3,0x8
    800031c8:	3a49a983          	lw	s3,932(s3) # 8000b568 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    800031cc:	00008917          	auipc	s2,0x8
    800031d0:	39c90913          	addi	s2,s2,924 # 8000b568 <ticks>
    release(&tickslock);
    800031d4:	00017497          	auipc	s1,0x17
    800031d8:	8fc48493          	addi	s1,s1,-1796 # 80019ad0 <tickslock>
    if (killed(myproc())) {
    800031dc:	fd8fe0ef          	jal	800019b4 <myproc>
    800031e0:	dd0ff0ef          	jal	800027b0 <killed>
    800031e4:	e529                	bnez	a0,8000322e <sys_pause+0x9c>
    sleep_prepare(&ticks);
    800031e6:	854a                	mv	a0,s2
    800031e8:	b0cff0ef          	jal	800024f4 <sleep_prepare>
    release(&tickslock);
    800031ec:	8526                	mv	a0,s1
    800031ee:	ac3fd0ef          	jal	80000cb0 <release>
    sleep();
    800031f2:	b4aff0ef          	jal	8000253c <sleep>
    acquire(&tickslock);
    800031f6:	8526                	mv	a0,s1
    800031f8:	a31fd0ef          	jal	80000c28 <acquire>
  while (ticks - ticks0 < n) {
    800031fc:	00092783          	lw	a5,0(s2)
    80003200:	413787bb          	subw	a5,a5,s3
    80003204:	fcc42703          	lw	a4,-52(s0)
    80003208:	fce7eae3          	bltu	a5,a4,800031dc <sys_pause+0x4a>
    8000320c:	74a2                	ld	s1,40(sp)
    8000320e:	7902                	ld	s2,32(sp)
    80003210:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80003212:	00017517          	auipc	a0,0x17
    80003216:	8be50513          	addi	a0,a0,-1858 # 80019ad0 <tickslock>
    8000321a:	a97fd0ef          	jal	80000cb0 <release>
  return 0;
    8000321e:	4501                	li	a0,0
}
    80003220:	70e2                	ld	ra,56(sp)
    80003222:	7442                	ld	s0,48(sp)
    80003224:	6121                	addi	sp,sp,64
    80003226:	8082                	ret
    n = 0;
    80003228:	fc042623          	sw	zero,-52(s0)
    8000322c:	b741                	j	800031ac <sys_pause+0x1a>
      release(&tickslock);
    8000322e:	00017517          	auipc	a0,0x17
    80003232:	8a250513          	addi	a0,a0,-1886 # 80019ad0 <tickslock>
    80003236:	a7bfd0ef          	jal	80000cb0 <release>
      return -1;
    8000323a:	557d                	li	a0,-1
    8000323c:	74a2                	ld	s1,40(sp)
    8000323e:	7902                	ld	s2,32(sp)
    80003240:	69e2                	ld	s3,24(sp)
    80003242:	bff9                	j	80003220 <sys_pause+0x8e>

0000000080003244 <sys_kill>:

uint64
sys_kill(void)
{
    80003244:	1101                	addi	sp,sp,-32
    80003246:	ec06                	sd	ra,24(sp)
    80003248:	e822                	sd	s0,16(sp)
    8000324a:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    8000324c:	fec40593          	addi	a1,s0,-20
    80003250:	4501                	li	a0,0
    80003252:	d95ff0ef          	jal	80002fe6 <argint>
  return kkill(pid);
    80003256:	fec42503          	lw	a0,-20(s0)
    8000325a:	ca2ff0ef          	jal	800026fc <kkill>
}
    8000325e:	60e2                	ld	ra,24(sp)
    80003260:	6442                	ld	s0,16(sp)
    80003262:	6105                	addi	sp,sp,32
    80003264:	8082                	ret

0000000080003266 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80003266:	1101                	addi	sp,sp,-32
    80003268:	ec06                	sd	ra,24(sp)
    8000326a:	e822                	sd	s0,16(sp)
    8000326c:	e426                	sd	s1,8(sp)
    8000326e:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80003270:	00017517          	auipc	a0,0x17
    80003274:	86050513          	addi	a0,a0,-1952 # 80019ad0 <tickslock>
    80003278:	9b1fd0ef          	jal	80000c28 <acquire>
  xticks = ticks;
    8000327c:	00008797          	auipc	a5,0x8
    80003280:	2ec7a783          	lw	a5,748(a5) # 8000b568 <ticks>
    80003284:	84be                	mv	s1,a5
  release(&tickslock);
    80003286:	00017517          	auipc	a0,0x17
    8000328a:	84a50513          	addi	a0,a0,-1974 # 80019ad0 <tickslock>
    8000328e:	a23fd0ef          	jal	80000cb0 <release>
  return xticks;
}
    80003292:	02049513          	slli	a0,s1,0x20
    80003296:	9101                	srli	a0,a0,0x20
    80003298:	60e2                	ld	ra,24(sp)
    8000329a:	6442                	ld	s0,16(sp)
    8000329c:	64a2                	ld	s1,8(sp)
    8000329e:	6105                	addi	sp,sp,32
    800032a0:	8082                	ret

00000000800032a2 <sys_getprocs>:


uint64
sys_getprocs(void)
{
    800032a2:	1101                	addi	sp,sp,-32
    800032a4:	ec06                	sd	ra,24(sp)
    800032a6:	e822                	sd	s0,16(sp)
    800032a8:	1000                	addi	s0,sp,32
  uint64 addr;
  int max;

  argaddr(0, &addr);
    800032aa:	fe840593          	addi	a1,s0,-24
    800032ae:	4501                	li	a0,0
    800032b0:	d53ff0ef          	jal	80003002 <argaddr>
  argint(1, &max);
    800032b4:	fe440593          	addi	a1,s0,-28
    800032b8:	4505                	li	a0,1
    800032ba:	d2dff0ef          	jal	80002fe6 <argint>
  return kgetprocs(addr, max);
    800032be:	fe442583          	lw	a1,-28(s0)
    800032c2:	fe843503          	ld	a0,-24(s0)
    800032c6:	f66ff0ef          	jal	80002a2c <kgetprocs>
}
    800032ca:	60e2                	ld	ra,24(sp)
    800032cc:	6442                	ld	s0,16(sp)
    800032ce:	6105                	addi	sp,sp,32
    800032d0:	8082                	ret

00000000800032d2 <sys_setmlfq>:

// Set a process's Burst Time and Confidence scheduling hints.
// A process may configure itself or one of its children.
uint64
sys_setmlfq(void)
{
    800032d2:	1101                	addi	sp,sp,-32
    800032d4:	ec06                	sd	ra,24(sp)
    800032d6:	e822                	sd	s0,16(sp)
    800032d8:	1000                	addi	s0,sp,32
  int pid, burst_time, confidence;

  argint(0, &pid);
    800032da:	fec40593          	addi	a1,s0,-20
    800032de:	4501                	li	a0,0
    800032e0:	d07ff0ef          	jal	80002fe6 <argint>
  argint(1, &burst_time);
    800032e4:	fe840593          	addi	a1,s0,-24
    800032e8:	4505                	li	a0,1
    800032ea:	cfdff0ef          	jal	80002fe6 <argint>
  argint(2, &confidence);
    800032ee:	fe440593          	addi	a1,s0,-28
    800032f2:	4509                	li	a0,2
    800032f4:	cf3ff0ef          	jal	80002fe6 <argint>
  return ksetmlfq(pid, burst_time, confidence);
    800032f8:	fe442603          	lw	a2,-28(s0)
    800032fc:	fe842583          	lw	a1,-24(s0)
    80003300:	fec42503          	lw	a0,-20(s0)
    80003304:	9c9fe0ef          	jal	80001ccc <ksetmlfq>
}
    80003308:	60e2                	ld	ra,24(sp)
    8000330a:	6442                	ld	s0,16(sp)
    8000330c:	6105                	addi	sp,sp,32
    8000330e:	8082                	ret

0000000080003310 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80003310:	7179                	addi	sp,sp,-48
    80003312:	f406                	sd	ra,40(sp)
    80003314:	f022                	sd	s0,32(sp)
    80003316:	ec26                	sd	s1,24(sp)
    80003318:	e84a                	sd	s2,16(sp)
    8000331a:	e44e                	sd	s3,8(sp)
    8000331c:	e052                	sd	s4,0(sp)
    8000331e:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80003320:	00005597          	auipc	a1,0x5
    80003324:	09858593          	addi	a1,a1,152 # 800083b8 <etext+0x3b8>
    80003328:	00016517          	auipc	a0,0x16
    8000332c:	7c050513          	addi	a0,a0,1984 # 80019ae8 <bcache>
    80003330:	879fd0ef          	jal	80000ba8 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80003334:	0001e797          	auipc	a5,0x1e
    80003338:	7b478793          	addi	a5,a5,1972 # 80021ae8 <bcache+0x8000>
    8000333c:	0001f717          	auipc	a4,0x1f
    80003340:	a1470713          	addi	a4,a4,-1516 # 80021d50 <bcache+0x8268>
    80003344:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80003348:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    8000334c:	00016497          	auipc	s1,0x16
    80003350:	7b448493          	addi	s1,s1,1972 # 80019b00 <bcache+0x18>
    b->next = bcache.head.next;
    80003354:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80003356:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80003358:	00005a17          	auipc	s4,0x5
    8000335c:	068a0a13          	addi	s4,s4,104 # 800083c0 <etext+0x3c0>
    b->next = bcache.head.next;
    80003360:	2b893783          	ld	a5,696(s2)
    80003364:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80003366:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    8000336a:	85d2                	mv	a1,s4
    8000336c:	01048513          	addi	a0,s1,16
    80003370:	41c010ef          	jal	8000478c <initsleeplock>
    bcache.head.next->prev = b;
    80003374:	2b893783          	ld	a5,696(s2)
    80003378:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    8000337a:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    8000337e:	45848493          	addi	s1,s1,1112
    80003382:	fd349fe3          	bne	s1,s3,80003360 <binit+0x50>
  }
}
    80003386:	70a2                	ld	ra,40(sp)
    80003388:	7402                	ld	s0,32(sp)
    8000338a:	64e2                	ld	s1,24(sp)
    8000338c:	6942                	ld	s2,16(sp)
    8000338e:	69a2                	ld	s3,8(sp)
    80003390:	6a02                	ld	s4,0(sp)
    80003392:	6145                	addi	sp,sp,48
    80003394:	8082                	ret

0000000080003396 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80003396:	7179                	addi	sp,sp,-48
    80003398:	f406                	sd	ra,40(sp)
    8000339a:	f022                	sd	s0,32(sp)
    8000339c:	ec26                	sd	s1,24(sp)
    8000339e:	e84a                	sd	s2,16(sp)
    800033a0:	e44e                	sd	s3,8(sp)
    800033a2:	1800                	addi	s0,sp,48
    800033a4:	892a                	mv	s2,a0
    800033a6:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    800033a8:	00016517          	auipc	a0,0x16
    800033ac:	74050513          	addi	a0,a0,1856 # 80019ae8 <bcache>
    800033b0:	879fd0ef          	jal	80000c28 <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    800033b4:	0001f497          	auipc	s1,0x1f
    800033b8:	9ec4b483          	ld	s1,-1556(s1) # 80021da0 <bcache+0x82b8>
    800033bc:	0001f797          	auipc	a5,0x1f
    800033c0:	99478793          	addi	a5,a5,-1644 # 80021d50 <bcache+0x8268>
    800033c4:	02f48b63          	beq	s1,a5,800033fa <bread+0x64>
    800033c8:	873e                	mv	a4,a5
    800033ca:	a021                	j	800033d2 <bread+0x3c>
    800033cc:	68a4                	ld	s1,80(s1)
    800033ce:	02e48663          	beq	s1,a4,800033fa <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    800033d2:	449c                	lw	a5,8(s1)
    800033d4:	ff279ce3          	bne	a5,s2,800033cc <bread+0x36>
    800033d8:	44dc                	lw	a5,12(s1)
    800033da:	ff3799e3          	bne	a5,s3,800033cc <bread+0x36>
      b->refcnt++;
    800033de:	40bc                	lw	a5,64(s1)
    800033e0:	2785                	addiw	a5,a5,1
    800033e2:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800033e4:	00016517          	auipc	a0,0x16
    800033e8:	70450513          	addi	a0,a0,1796 # 80019ae8 <bcache>
    800033ec:	8c5fd0ef          	jal	80000cb0 <release>
      acquiresleep(&b->lock);
    800033f0:	01048513          	addi	a0,s1,16
    800033f4:	3ce010ef          	jal	800047c2 <acquiresleep>
      return b;
    800033f8:	a889                	j	8000344a <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    800033fa:	0001f497          	auipc	s1,0x1f
    800033fe:	99e4b483          	ld	s1,-1634(s1) # 80021d98 <bcache+0x82b0>
    80003402:	0001f797          	auipc	a5,0x1f
    80003406:	94e78793          	addi	a5,a5,-1714 # 80021d50 <bcache+0x8268>
    8000340a:	00f48863          	beq	s1,a5,8000341a <bread+0x84>
    8000340e:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80003410:	40bc                	lw	a5,64(s1)
    80003412:	cb91                	beqz	a5,80003426 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80003414:	64a4                	ld	s1,72(s1)
    80003416:	fee49de3          	bne	s1,a4,80003410 <bread+0x7a>
  panic("bget: no buffers");
    8000341a:	00005517          	auipc	a0,0x5
    8000341e:	fae50513          	addi	a0,a0,-82 # 800083c8 <etext+0x3c8>
    80003422:	c12fd0ef          	jal	80000834 <panic>
      b->dev = dev;
    80003426:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    8000342a:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    8000342e:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80003432:	4785                	li	a5,1
    80003434:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003436:	00016517          	auipc	a0,0x16
    8000343a:	6b250513          	addi	a0,a0,1714 # 80019ae8 <bcache>
    8000343e:	873fd0ef          	jal	80000cb0 <release>
      acquiresleep(&b->lock);
    80003442:	01048513          	addi	a0,s1,16
    80003446:	37c010ef          	jal	800047c2 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    8000344a:	409c                	lw	a5,0(s1)
    8000344c:	cb89                	beqz	a5,8000345e <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    8000344e:	8526                	mv	a0,s1
    80003450:	70a2                	ld	ra,40(sp)
    80003452:	7402                	ld	s0,32(sp)
    80003454:	64e2                	ld	s1,24(sp)
    80003456:	6942                	ld	s2,16(sp)
    80003458:	69a2                	ld	s3,8(sp)
    8000345a:	6145                	addi	sp,sp,48
    8000345c:	8082                	ret
    virtio_disk_rw(b, 0);
    8000345e:	4581                	li	a1,0
    80003460:	8526                	mv	a0,s1
    80003462:	4f5020ef          	jal	80006156 <virtio_disk_rw>
    b->valid = 1;
    80003466:	4785                	li	a5,1
    80003468:	c09c                	sw	a5,0(s1)
  return b;
    8000346a:	b7d5                	j	8000344e <bread+0xb8>

000000008000346c <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    8000346c:	1101                	addi	sp,sp,-32
    8000346e:	ec06                	sd	ra,24(sp)
    80003470:	e822                	sd	s0,16(sp)
    80003472:	e426                	sd	s1,8(sp)
    80003474:	1000                	addi	s0,sp,32
    80003476:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80003478:	0541                	addi	a0,a0,16
    8000347a:	3d4010ef          	jal	8000484e <holdingsleep>
    8000347e:	c911                	beqz	a0,80003492 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80003480:	4585                	li	a1,1
    80003482:	8526                	mv	a0,s1
    80003484:	4d3020ef          	jal	80006156 <virtio_disk_rw>
}
    80003488:	60e2                	ld	ra,24(sp)
    8000348a:	6442                	ld	s0,16(sp)
    8000348c:	64a2                	ld	s1,8(sp)
    8000348e:	6105                	addi	sp,sp,32
    80003490:	8082                	ret
    panic("bwrite");
    80003492:	00005517          	auipc	a0,0x5
    80003496:	f4e50513          	addi	a0,a0,-178 # 800083e0 <etext+0x3e0>
    8000349a:	b9afd0ef          	jal	80000834 <panic>

000000008000349e <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    8000349e:	1101                	addi	sp,sp,-32
    800034a0:	ec06                	sd	ra,24(sp)
    800034a2:	e822                	sd	s0,16(sp)
    800034a4:	e426                	sd	s1,8(sp)
    800034a6:	e04a                	sd	s2,0(sp)
    800034a8:	1000                	addi	s0,sp,32
    800034aa:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    800034ac:	01050913          	addi	s2,a0,16
    800034b0:	854a                	mv	a0,s2
    800034b2:	39c010ef          	jal	8000484e <holdingsleep>
    800034b6:	c125                	beqz	a0,80003516 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    800034b8:	854a                	mv	a0,s2
    800034ba:	35c010ef          	jal	80004816 <releasesleep>

  acquire(&bcache.lock);
    800034be:	00016517          	auipc	a0,0x16
    800034c2:	62a50513          	addi	a0,a0,1578 # 80019ae8 <bcache>
    800034c6:	f62fd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    800034ca:	40bc                	lw	a5,64(s1)
    800034cc:	37fd                	addiw	a5,a5,-1
    800034ce:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    800034d0:	e79d                	bnez	a5,800034fe <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    800034d2:	68b8                	ld	a4,80(s1)
    800034d4:	64bc                	ld	a5,72(s1)
    800034d6:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    800034d8:	68b8                	ld	a4,80(s1)
    800034da:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    800034dc:	0001e797          	auipc	a5,0x1e
    800034e0:	60c78793          	addi	a5,a5,1548 # 80021ae8 <bcache+0x8000>
    800034e4:	2b87b703          	ld	a4,696(a5)
    800034e8:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    800034ea:	0001f717          	auipc	a4,0x1f
    800034ee:	86670713          	addi	a4,a4,-1946 # 80021d50 <bcache+0x8268>
    800034f2:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    800034f4:	2b87b703          	ld	a4,696(a5)
    800034f8:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    800034fa:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    800034fe:	00016517          	auipc	a0,0x16
    80003502:	5ea50513          	addi	a0,a0,1514 # 80019ae8 <bcache>
    80003506:	faafd0ef          	jal	80000cb0 <release>
}
    8000350a:	60e2                	ld	ra,24(sp)
    8000350c:	6442                	ld	s0,16(sp)
    8000350e:	64a2                	ld	s1,8(sp)
    80003510:	6902                	ld	s2,0(sp)
    80003512:	6105                	addi	sp,sp,32
    80003514:	8082                	ret
    panic("brelse");
    80003516:	00005517          	auipc	a0,0x5
    8000351a:	ed250513          	addi	a0,a0,-302 # 800083e8 <etext+0x3e8>
    8000351e:	b16fd0ef          	jal	80000834 <panic>

0000000080003522 <bpin>:

void
bpin(struct buf *b)
{
    80003522:	1101                	addi	sp,sp,-32
    80003524:	ec06                	sd	ra,24(sp)
    80003526:	e822                	sd	s0,16(sp)
    80003528:	e426                	sd	s1,8(sp)
    8000352a:	1000                	addi	s0,sp,32
    8000352c:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000352e:	00016517          	auipc	a0,0x16
    80003532:	5ba50513          	addi	a0,a0,1466 # 80019ae8 <bcache>
    80003536:	ef2fd0ef          	jal	80000c28 <acquire>
  b->refcnt++;
    8000353a:	40bc                	lw	a5,64(s1)
    8000353c:	2785                	addiw	a5,a5,1
    8000353e:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003540:	00016517          	auipc	a0,0x16
    80003544:	5a850513          	addi	a0,a0,1448 # 80019ae8 <bcache>
    80003548:	f68fd0ef          	jal	80000cb0 <release>
}
    8000354c:	60e2                	ld	ra,24(sp)
    8000354e:	6442                	ld	s0,16(sp)
    80003550:	64a2                	ld	s1,8(sp)
    80003552:	6105                	addi	sp,sp,32
    80003554:	8082                	ret

0000000080003556 <bunpin>:

void
bunpin(struct buf *b)
{
    80003556:	1101                	addi	sp,sp,-32
    80003558:	ec06                	sd	ra,24(sp)
    8000355a:	e822                	sd	s0,16(sp)
    8000355c:	e426                	sd	s1,8(sp)
    8000355e:	1000                	addi	s0,sp,32
    80003560:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003562:	00016517          	auipc	a0,0x16
    80003566:	58650513          	addi	a0,a0,1414 # 80019ae8 <bcache>
    8000356a:	ebefd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    8000356e:	40bc                	lw	a5,64(s1)
    80003570:	37fd                	addiw	a5,a5,-1
    80003572:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003574:	00016517          	auipc	a0,0x16
    80003578:	57450513          	addi	a0,a0,1396 # 80019ae8 <bcache>
    8000357c:	f34fd0ef          	jal	80000cb0 <release>
}
    80003580:	60e2                	ld	ra,24(sp)
    80003582:	6442                	ld	s0,16(sp)
    80003584:	64a2                	ld	s1,8(sp)
    80003586:	6105                	addi	sp,sp,32
    80003588:	8082                	ret

000000008000358a <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    8000358a:	1101                	addi	sp,sp,-32
    8000358c:	ec06                	sd	ra,24(sp)
    8000358e:	e822                	sd	s0,16(sp)
    80003590:	e426                	sd	s1,8(sp)
    80003592:	e04a                	sd	s2,0(sp)
    80003594:	1000                	addi	s0,sp,32
    80003596:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003598:	00d5d79b          	srliw	a5,a1,0xd
    8000359c:	0001f597          	auipc	a1,0x1f
    800035a0:	c285a583          	lw	a1,-984(a1) # 800221c4 <sb+0x1c>
    800035a4:	9dbd                	addw	a1,a1,a5
    800035a6:	df1ff0ef          	jal	80003396 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800035aa:	0074f713          	andi	a4,s1,7
    800035ae:	4785                	li	a5,1
    800035b0:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    800035b4:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    800035b6:	90d9                	srli	s1,s1,0x36
    800035b8:	00950733          	add	a4,a0,s1
    800035bc:	05874703          	lbu	a4,88(a4)
    800035c0:	00e7f6b3          	and	a3,a5,a4
    800035c4:	c29d                	beqz	a3,800035ea <bfree+0x60>
    800035c6:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    800035c8:	94aa                	add	s1,s1,a0
    800035ca:	fff7c793          	not	a5,a5
    800035ce:	8f7d                	and	a4,a4,a5
    800035d0:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    800035d4:	080010ef          	jal	80004654 <log_write>
  brelse(bp);
    800035d8:	854a                	mv	a0,s2
    800035da:	ec5ff0ef          	jal	8000349e <brelse>
}
    800035de:	60e2                	ld	ra,24(sp)
    800035e0:	6442                	ld	s0,16(sp)
    800035e2:	64a2                	ld	s1,8(sp)
    800035e4:	6902                	ld	s2,0(sp)
    800035e6:	6105                	addi	sp,sp,32
    800035e8:	8082                	ret
    panic("freeing free block");
    800035ea:	00005517          	auipc	a0,0x5
    800035ee:	e0650513          	addi	a0,a0,-506 # 800083f0 <etext+0x3f0>
    800035f2:	a42fd0ef          	jal	80000834 <panic>

00000000800035f6 <balloc>:
{
    800035f6:	715d                	addi	sp,sp,-80
    800035f8:	e486                	sd	ra,72(sp)
    800035fa:	e0a2                	sd	s0,64(sp)
    800035fc:	fc26                	sd	s1,56(sp)
    800035fe:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    80003600:	0001f797          	auipc	a5,0x1f
    80003604:	bac7a783          	lw	a5,-1108(a5) # 800221ac <sb+0x4>
    80003608:	0e078263          	beqz	a5,800036ec <balloc+0xf6>
    8000360c:	f84a                	sd	s2,48(sp)
    8000360e:	f44e                	sd	s3,40(sp)
    80003610:	f052                	sd	s4,32(sp)
    80003612:	ec56                	sd	s5,24(sp)
    80003614:	e85a                	sd	s6,16(sp)
    80003616:	e45e                	sd	s7,8(sp)
    80003618:	e062                	sd	s8,0(sp)
    8000361a:	8baa                	mv	s7,a0
    8000361c:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    8000361e:	0001fb17          	auipc	s6,0x1f
    80003622:	b8ab0b13          	addi	s6,s6,-1142 # 800221a8 <sb>
      m = 1 << (bi % 8);
    80003626:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80003628:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    8000362a:	6c09                	lui	s8,0x2
    8000362c:	a09d                	j	80003692 <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    8000362e:	97ca                	add	a5,a5,s2
    80003630:	8e55                	or	a2,a2,a3
    80003632:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80003636:	854a                	mv	a0,s2
    80003638:	01c010ef          	jal	80004654 <log_write>
        brelse(bp);
    8000363c:	854a                	mv	a0,s2
    8000363e:	e61ff0ef          	jal	8000349e <brelse>
  bp = bread(dev, bno);
    80003642:	85a6                	mv	a1,s1
    80003644:	855e                	mv	a0,s7
    80003646:	d51ff0ef          	jal	80003396 <bread>
    8000364a:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000364c:	40000613          	li	a2,1024
    80003650:	4581                	li	a1,0
    80003652:	05850513          	addi	a0,a0,88
    80003656:	e92fd0ef          	jal	80000ce8 <memset>
  log_write(bp);
    8000365a:	854a                	mv	a0,s2
    8000365c:	7f9000ef          	jal	80004654 <log_write>
  brelse(bp);
    80003660:	854a                	mv	a0,s2
    80003662:	e3dff0ef          	jal	8000349e <brelse>
}
    80003666:	7942                	ld	s2,48(sp)
    80003668:	79a2                	ld	s3,40(sp)
    8000366a:	7a02                	ld	s4,32(sp)
    8000366c:	6ae2                	ld	s5,24(sp)
    8000366e:	6b42                	ld	s6,16(sp)
    80003670:	6ba2                	ld	s7,8(sp)
    80003672:	6c02                	ld	s8,0(sp)
}
    80003674:	8526                	mv	a0,s1
    80003676:	60a6                	ld	ra,72(sp)
    80003678:	6406                	ld	s0,64(sp)
    8000367a:	74e2                	ld	s1,56(sp)
    8000367c:	6161                	addi	sp,sp,80
    8000367e:	8082                	ret
    brelse(bp);
    80003680:	854a                	mv	a0,s2
    80003682:	e1dff0ef          	jal	8000349e <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    80003686:	015c0abb          	addw	s5,s8,s5
    8000368a:	004b2783          	lw	a5,4(s6)
    8000368e:	04faf863          	bgeu	s5,a5,800036de <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    80003692:	40dad59b          	sraiw	a1,s5,0xd
    80003696:	01cb2783          	lw	a5,28(s6)
    8000369a:	9dbd                	addw	a1,a1,a5
    8000369c:	855e                	mv	a0,s7
    8000369e:	cf9ff0ef          	jal	80003396 <bread>
    800036a2:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800036a4:	004b2503          	lw	a0,4(s6)
    800036a8:	84d6                	mv	s1,s5
    800036aa:	4701                	li	a4,0
    800036ac:	fca4fae3          	bgeu	s1,a0,80003680 <balloc+0x8a>
      m = 1 << (bi % 8);
    800036b0:	00777693          	andi	a3,a4,7
    800036b4:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    800036b8:	41f7579b          	sraiw	a5,a4,0x1f
    800036bc:	01d7d79b          	srliw	a5,a5,0x1d
    800036c0:	9fb9                	addw	a5,a5,a4
    800036c2:	4037d79b          	sraiw	a5,a5,0x3
    800036c6:	00f90633          	add	a2,s2,a5
    800036ca:	05864603          	lbu	a2,88(a2)
    800036ce:	00c6f5b3          	and	a1,a3,a2
    800036d2:	ddb1                	beqz	a1,8000362e <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800036d4:	2705                	addiw	a4,a4,1
    800036d6:	2485                	addiw	s1,s1,1
    800036d8:	fd471ae3          	bne	a4,s4,800036ac <balloc+0xb6>
    800036dc:	b755                	j	80003680 <balloc+0x8a>
    800036de:	7942                	ld	s2,48(sp)
    800036e0:	79a2                	ld	s3,40(sp)
    800036e2:	7a02                	ld	s4,32(sp)
    800036e4:	6ae2                	ld	s5,24(sp)
    800036e6:	6b42                	ld	s6,16(sp)
    800036e8:	6ba2                	ld	s7,8(sp)
    800036ea:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    800036ec:	00005517          	auipc	a0,0x5
    800036f0:	d1c50513          	addi	a0,a0,-740 # 80008408 <etext+0x408>
    800036f4:	e17fc0ef          	jal	8000050a <printk>
  return 0;
    800036f8:	4481                	li	s1,0
    800036fa:	bfad                	j	80003674 <balloc+0x7e>

00000000800036fc <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800036fc:	7179                	addi	sp,sp,-48
    800036fe:	f406                	sd	ra,40(sp)
    80003700:	f022                	sd	s0,32(sp)
    80003702:	ec26                	sd	s1,24(sp)
    80003704:	e84a                	sd	s2,16(sp)
    80003706:	e44e                	sd	s3,8(sp)
    80003708:	1800                	addi	s0,sp,48
    8000370a:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    8000370c:	47ad                	li	a5,11
    8000370e:	02b7e363          	bltu	a5,a1,80003734 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    80003712:	02059793          	slli	a5,a1,0x20
    80003716:	01e7d593          	srli	a1,a5,0x1e
    8000371a:	00b509b3          	add	s3,a0,a1
    8000371e:	0509a483          	lw	s1,80(s3)
    80003722:	e0b5                	bnez	s1,80003786 <bmap+0x8a>
      addr = balloc(ip->dev);
    80003724:	4108                	lw	a0,0(a0)
    80003726:	ed1ff0ef          	jal	800035f6 <balloc>
    8000372a:	84aa                	mv	s1,a0
      if (addr == 0)
    8000372c:	cd29                	beqz	a0,80003786 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    8000372e:	04a9a823          	sw	a0,80(s3)
    80003732:	a891                	j	80003786 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003734:	ff45879b          	addiw	a5,a1,-12
    80003738:	873e                	mv	a4,a5
    8000373a:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    8000373c:	0ff00793          	li	a5,255
    80003740:	06e7e763          	bltu	a5,a4,800037ae <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80003744:	08052483          	lw	s1,128(a0)
    80003748:	e891                	bnez	s1,8000375c <bmap+0x60>
      addr = balloc(ip->dev);
    8000374a:	4108                	lw	a0,0(a0)
    8000374c:	eabff0ef          	jal	800035f6 <balloc>
    80003750:	84aa                	mv	s1,a0
      if (addr == 0)
    80003752:	c915                	beqz	a0,80003786 <bmap+0x8a>
    80003754:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003756:	08a92023          	sw	a0,128(s2)
    8000375a:	a011                	j	8000375e <bmap+0x62>
    8000375c:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    8000375e:	85a6                	mv	a1,s1
    80003760:	00092503          	lw	a0,0(s2)
    80003764:	c33ff0ef          	jal	80003396 <bread>
    80003768:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    8000376a:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    8000376e:	02099713          	slli	a4,s3,0x20
    80003772:	01e75593          	srli	a1,a4,0x1e
    80003776:	97ae                	add	a5,a5,a1
    80003778:	89be                	mv	s3,a5
    8000377a:	4384                	lw	s1,0(a5)
    8000377c:	cc89                	beqz	s1,80003796 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    8000377e:	8552                	mv	a0,s4
    80003780:	d1fff0ef          	jal	8000349e <brelse>
    return addr;
    80003784:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003786:	8526                	mv	a0,s1
    80003788:	70a2                	ld	ra,40(sp)
    8000378a:	7402                	ld	s0,32(sp)
    8000378c:	64e2                	ld	s1,24(sp)
    8000378e:	6942                	ld	s2,16(sp)
    80003790:	69a2                	ld	s3,8(sp)
    80003792:	6145                	addi	sp,sp,48
    80003794:	8082                	ret
      addr = balloc(ip->dev);
    80003796:	00092503          	lw	a0,0(s2)
    8000379a:	e5dff0ef          	jal	800035f6 <balloc>
    8000379e:	84aa                	mv	s1,a0
      if (addr) {
    800037a0:	dd79                	beqz	a0,8000377e <bmap+0x82>
        a[bn] = addr;
    800037a2:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    800037a6:	8552                	mv	a0,s4
    800037a8:	6ad000ef          	jal	80004654 <log_write>
    800037ac:	bfc9                	j	8000377e <bmap+0x82>
    800037ae:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    800037b0:	00005517          	auipc	a0,0x5
    800037b4:	c7050513          	addi	a0,a0,-912 # 80008420 <etext+0x420>
    800037b8:	87cfd0ef          	jal	80000834 <panic>

00000000800037bc <iget>:
{
    800037bc:	7179                	addi	sp,sp,-48
    800037be:	f406                	sd	ra,40(sp)
    800037c0:	f022                	sd	s0,32(sp)
    800037c2:	ec26                	sd	s1,24(sp)
    800037c4:	e84a                	sd	s2,16(sp)
    800037c6:	e44e                	sd	s3,8(sp)
    800037c8:	e052                	sd	s4,0(sp)
    800037ca:	1800                	addi	s0,sp,48
    800037cc:	892a                	mv	s2,a0
    800037ce:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800037d0:	0001f517          	auipc	a0,0x1f
    800037d4:	9f850513          	addi	a0,a0,-1544 # 800221c8 <itable>
    800037d8:	c50fd0ef          	jal	80000c28 <acquire>
  empty = 0;
    800037dc:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800037de:	0001f497          	auipc	s1,0x1f
    800037e2:	a0248493          	addi	s1,s1,-1534 # 800221e0 <itable+0x18>
    800037e6:	00020697          	auipc	a3,0x20
    800037ea:	48a68693          	addi	a3,a3,1162 # 80023c70 <log>
    800037ee:	a809                	j	80003800 <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    800037f0:	e781                	bnez	a5,800037f8 <iget+0x3c>
    800037f2:	00099363          	bnez	s3,800037f8 <iget+0x3c>
      empty = ip;
    800037f6:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800037f8:	08848493          	addi	s1,s1,136
    800037fc:	02d48563          	beq	s1,a3,80003826 <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80003800:	449c                	lw	a5,8(s1)
    80003802:	fef057e3          	blez	a5,800037f0 <iget+0x34>
    80003806:	4098                	lw	a4,0(s1)
    80003808:	ff2718e3          	bne	a4,s2,800037f8 <iget+0x3c>
    8000380c:	40d8                	lw	a4,4(s1)
    8000380e:	ff4715e3          	bne	a4,s4,800037f8 <iget+0x3c>
      ip->ref++;
    80003812:	2785                	addiw	a5,a5,1
    80003814:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003816:	0001f517          	auipc	a0,0x1f
    8000381a:	9b250513          	addi	a0,a0,-1614 # 800221c8 <itable>
    8000381e:	c92fd0ef          	jal	80000cb0 <release>
      return ip;
    80003822:	89a6                	mv	s3,s1
    80003824:	a015                	j	80003848 <iget+0x8c>
  if (empty == 0)
    80003826:	02098a63          	beqz	s3,8000385a <iget+0x9e>
  ip->dev = dev;
    8000382a:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    8000382e:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    80003832:	4785                	li	a5,1
    80003834:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    80003838:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    8000383c:	0001f517          	auipc	a0,0x1f
    80003840:	98c50513          	addi	a0,a0,-1652 # 800221c8 <itable>
    80003844:	c6cfd0ef          	jal	80000cb0 <release>
}
    80003848:	854e                	mv	a0,s3
    8000384a:	70a2                	ld	ra,40(sp)
    8000384c:	7402                	ld	s0,32(sp)
    8000384e:	64e2                	ld	s1,24(sp)
    80003850:	6942                	ld	s2,16(sp)
    80003852:	69a2                	ld	s3,8(sp)
    80003854:	6a02                	ld	s4,0(sp)
    80003856:	6145                	addi	sp,sp,48
    80003858:	8082                	ret
    panic("iget: no inodes");
    8000385a:	00005517          	auipc	a0,0x5
    8000385e:	bde50513          	addi	a0,a0,-1058 # 80008438 <etext+0x438>
    80003862:	fd3fc0ef          	jal	80000834 <panic>

0000000080003866 <iinit>:
{
    80003866:	7179                	addi	sp,sp,-48
    80003868:	f406                	sd	ra,40(sp)
    8000386a:	f022                	sd	s0,32(sp)
    8000386c:	ec26                	sd	s1,24(sp)
    8000386e:	e84a                	sd	s2,16(sp)
    80003870:	e44e                	sd	s3,8(sp)
    80003872:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003874:	00005597          	auipc	a1,0x5
    80003878:	bd458593          	addi	a1,a1,-1068 # 80008448 <etext+0x448>
    8000387c:	0001f517          	auipc	a0,0x1f
    80003880:	94c50513          	addi	a0,a0,-1716 # 800221c8 <itable>
    80003884:	b24fd0ef          	jal	80000ba8 <initlock>
  for (i = 0; i < NINODE; i++) {
    80003888:	0001f497          	auipc	s1,0x1f
    8000388c:	96848493          	addi	s1,s1,-1688 # 800221f0 <itable+0x28>
    80003890:	00020997          	auipc	s3,0x20
    80003894:	3f098993          	addi	s3,s3,1008 # 80023c80 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003898:	00005917          	auipc	s2,0x5
    8000389c:	bb890913          	addi	s2,s2,-1096 # 80008450 <etext+0x450>
    800038a0:	85ca                	mv	a1,s2
    800038a2:	8526                	mv	a0,s1
    800038a4:	6e9000ef          	jal	8000478c <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    800038a8:	08848493          	addi	s1,s1,136
    800038ac:	ff349ae3          	bne	s1,s3,800038a0 <iinit+0x3a>
}
    800038b0:	70a2                	ld	ra,40(sp)
    800038b2:	7402                	ld	s0,32(sp)
    800038b4:	64e2                	ld	s1,24(sp)
    800038b6:	6942                	ld	s2,16(sp)
    800038b8:	69a2                	ld	s3,8(sp)
    800038ba:	6145                	addi	sp,sp,48
    800038bc:	8082                	ret

00000000800038be <ialloc>:
{
    800038be:	7139                	addi	sp,sp,-64
    800038c0:	fc06                	sd	ra,56(sp)
    800038c2:	f822                	sd	s0,48(sp)
    800038c4:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    800038c6:	0001f717          	auipc	a4,0x1f
    800038ca:	8ee72703          	lw	a4,-1810(a4) # 800221b4 <sb+0xc>
    800038ce:	4785                	li	a5,1
    800038d0:	06e7f063          	bgeu	a5,a4,80003930 <ialloc+0x72>
    800038d4:	f426                	sd	s1,40(sp)
    800038d6:	f04a                	sd	s2,32(sp)
    800038d8:	ec4e                	sd	s3,24(sp)
    800038da:	e852                	sd	s4,16(sp)
    800038dc:	e456                	sd	s5,8(sp)
    800038de:	e05a                	sd	s6,0(sp)
    800038e0:	8aaa                	mv	s5,a0
    800038e2:	8b2e                	mv	s6,a1
    800038e4:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    800038e6:	0001fa17          	auipc	s4,0x1f
    800038ea:	8c2a0a13          	addi	s4,s4,-1854 # 800221a8 <sb>
    800038ee:	00495593          	srli	a1,s2,0x4
    800038f2:	018a2783          	lw	a5,24(s4)
    800038f6:	9dbd                	addw	a1,a1,a5
    800038f8:	8556                	mv	a0,s5
    800038fa:	a9dff0ef          	jal	80003396 <bread>
    800038fe:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    80003900:	05850993          	addi	s3,a0,88
    80003904:	00f97793          	andi	a5,s2,15
    80003908:	079a                	slli	a5,a5,0x6
    8000390a:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    8000390c:	00099783          	lh	a5,0(s3)
    80003910:	cb9d                	beqz	a5,80003946 <ialloc+0x88>
    brelse(bp);
    80003912:	b8dff0ef          	jal	8000349e <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    80003916:	0905                	addi	s2,s2,1
    80003918:	00ca2703          	lw	a4,12(s4)
    8000391c:	0009079b          	sext.w	a5,s2
    80003920:	fce7e7e3          	bltu	a5,a4,800038ee <ialloc+0x30>
    80003924:	74a2                	ld	s1,40(sp)
    80003926:	7902                	ld	s2,32(sp)
    80003928:	69e2                	ld	s3,24(sp)
    8000392a:	6a42                	ld	s4,16(sp)
    8000392c:	6aa2                	ld	s5,8(sp)
    8000392e:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    80003930:	00005517          	auipc	a0,0x5
    80003934:	b2850513          	addi	a0,a0,-1240 # 80008458 <etext+0x458>
    80003938:	bd3fc0ef          	jal	8000050a <printk>
  return 0;
    8000393c:	4501                	li	a0,0
}
    8000393e:	70e2                	ld	ra,56(sp)
    80003940:	7442                	ld	s0,48(sp)
    80003942:	6121                	addi	sp,sp,64
    80003944:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003946:	04000613          	li	a2,64
    8000394a:	4581                	li	a1,0
    8000394c:	854e                	mv	a0,s3
    8000394e:	b9afd0ef          	jal	80000ce8 <memset>
      dip->type = type;
    80003952:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80003956:	8526                	mv	a0,s1
    80003958:	4fd000ef          	jal	80004654 <log_write>
      brelse(bp);
    8000395c:	8526                	mv	a0,s1
    8000395e:	b41ff0ef          	jal	8000349e <brelse>
      return iget(dev, inum);
    80003962:	0009059b          	sext.w	a1,s2
    80003966:	8556                	mv	a0,s5
    80003968:	e55ff0ef          	jal	800037bc <iget>
    8000396c:	74a2                	ld	s1,40(sp)
    8000396e:	7902                	ld	s2,32(sp)
    80003970:	69e2                	ld	s3,24(sp)
    80003972:	6a42                	ld	s4,16(sp)
    80003974:	6aa2                	ld	s5,8(sp)
    80003976:	6b02                	ld	s6,0(sp)
    80003978:	b7d9                	j	8000393e <ialloc+0x80>

000000008000397a <iupdate>:
{
    8000397a:	1101                	addi	sp,sp,-32
    8000397c:	ec06                	sd	ra,24(sp)
    8000397e:	e822                	sd	s0,16(sp)
    80003980:	e426                	sd	s1,8(sp)
    80003982:	e04a                	sd	s2,0(sp)
    80003984:	1000                	addi	s0,sp,32
    80003986:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003988:	415c                	lw	a5,4(a0)
    8000398a:	0047d79b          	srliw	a5,a5,0x4
    8000398e:	0001f597          	auipc	a1,0x1f
    80003992:	8325a583          	lw	a1,-1998(a1) # 800221c0 <sb+0x18>
    80003996:	9dbd                	addw	a1,a1,a5
    80003998:	4108                	lw	a0,0(a0)
    8000399a:	9fdff0ef          	jal	80003396 <bread>
    8000399e:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    800039a0:	05850793          	addi	a5,a0,88
    800039a4:	40d8                	lw	a4,4(s1)
    800039a6:	8b3d                	andi	a4,a4,15
    800039a8:	071a                	slli	a4,a4,0x6
    800039aa:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800039ac:	04449703          	lh	a4,68(s1)
    800039b0:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800039b4:	04649703          	lh	a4,70(s1)
    800039b8:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800039bc:	04849703          	lh	a4,72(s1)
    800039c0:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800039c4:	04a49703          	lh	a4,74(s1)
    800039c8:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800039cc:	44f8                	lw	a4,76(s1)
    800039ce:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800039d0:	03400613          	li	a2,52
    800039d4:	05048593          	addi	a1,s1,80
    800039d8:	00c78513          	addi	a0,a5,12
    800039dc:	b6cfd0ef          	jal	80000d48 <memmove>
  log_write(bp);
    800039e0:	854a                	mv	a0,s2
    800039e2:	473000ef          	jal	80004654 <log_write>
  brelse(bp);
    800039e6:	854a                	mv	a0,s2
    800039e8:	ab7ff0ef          	jal	8000349e <brelse>
}
    800039ec:	60e2                	ld	ra,24(sp)
    800039ee:	6442                	ld	s0,16(sp)
    800039f0:	64a2                	ld	s1,8(sp)
    800039f2:	6902                	ld	s2,0(sp)
    800039f4:	6105                	addi	sp,sp,32
    800039f6:	8082                	ret

00000000800039f8 <idup>:
{
    800039f8:	1101                	addi	sp,sp,-32
    800039fa:	ec06                	sd	ra,24(sp)
    800039fc:	e822                	sd	s0,16(sp)
    800039fe:	e426                	sd	s1,8(sp)
    80003a00:	1000                	addi	s0,sp,32
    80003a02:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003a04:	0001e517          	auipc	a0,0x1e
    80003a08:	7c450513          	addi	a0,a0,1988 # 800221c8 <itable>
    80003a0c:	a1cfd0ef          	jal	80000c28 <acquire>
  ip->ref++;
    80003a10:	449c                	lw	a5,8(s1)
    80003a12:	2785                	addiw	a5,a5,1
    80003a14:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003a16:	0001e517          	auipc	a0,0x1e
    80003a1a:	7b250513          	addi	a0,a0,1970 # 800221c8 <itable>
    80003a1e:	a92fd0ef          	jal	80000cb0 <release>
}
    80003a22:	8526                	mv	a0,s1
    80003a24:	60e2                	ld	ra,24(sp)
    80003a26:	6442                	ld	s0,16(sp)
    80003a28:	64a2                	ld	s1,8(sp)
    80003a2a:	6105                	addi	sp,sp,32
    80003a2c:	8082                	ret

0000000080003a2e <ilock>:
{
    80003a2e:	1101                	addi	sp,sp,-32
    80003a30:	ec06                	sd	ra,24(sp)
    80003a32:	e822                	sd	s0,16(sp)
    80003a34:	e426                	sd	s1,8(sp)
    80003a36:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    80003a38:	cd19                	beqz	a0,80003a56 <ilock+0x28>
    80003a3a:	84aa                	mv	s1,a0
    80003a3c:	451c                	lw	a5,8(a0)
    80003a3e:	00f05c63          	blez	a5,80003a56 <ilock+0x28>
  acquiresleep(&ip->lock);
    80003a42:	0541                	addi	a0,a0,16
    80003a44:	57f000ef          	jal	800047c2 <acquiresleep>
  if (ip->valid == 0) {
    80003a48:	40bc                	lw	a5,64(s1)
    80003a4a:	cf89                	beqz	a5,80003a64 <ilock+0x36>
}
    80003a4c:	60e2                	ld	ra,24(sp)
    80003a4e:	6442                	ld	s0,16(sp)
    80003a50:	64a2                	ld	s1,8(sp)
    80003a52:	6105                	addi	sp,sp,32
    80003a54:	8082                	ret
    80003a56:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003a58:	00005517          	auipc	a0,0x5
    80003a5c:	a1850513          	addi	a0,a0,-1512 # 80008470 <etext+0x470>
    80003a60:	dd5fc0ef          	jal	80000834 <panic>
    80003a64:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003a66:	40dc                	lw	a5,4(s1)
    80003a68:	0047d79b          	srliw	a5,a5,0x4
    80003a6c:	0001e597          	auipc	a1,0x1e
    80003a70:	7545a583          	lw	a1,1876(a1) # 800221c0 <sb+0x18>
    80003a74:	9dbd                	addw	a1,a1,a5
    80003a76:	4088                	lw	a0,0(s1)
    80003a78:	91fff0ef          	jal	80003396 <bread>
    80003a7c:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003a7e:	05850593          	addi	a1,a0,88
    80003a82:	40dc                	lw	a5,4(s1)
    80003a84:	8bbd                	andi	a5,a5,15
    80003a86:	079a                	slli	a5,a5,0x6
    80003a88:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003a8a:	00059783          	lh	a5,0(a1)
    80003a8e:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003a92:	00259783          	lh	a5,2(a1)
    80003a96:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003a9a:	00459783          	lh	a5,4(a1)
    80003a9e:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003aa2:	00659783          	lh	a5,6(a1)
    80003aa6:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003aaa:	459c                	lw	a5,8(a1)
    80003aac:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003aae:	03400613          	li	a2,52
    80003ab2:	05b1                	addi	a1,a1,12
    80003ab4:	05048513          	addi	a0,s1,80
    80003ab8:	a90fd0ef          	jal	80000d48 <memmove>
    brelse(bp);
    80003abc:	854a                	mv	a0,s2
    80003abe:	9e1ff0ef          	jal	8000349e <brelse>
    ip->valid = 1;
    80003ac2:	4785                	li	a5,1
    80003ac4:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    80003ac6:	04449783          	lh	a5,68(s1)
    80003aca:	c399                	beqz	a5,80003ad0 <ilock+0xa2>
    80003acc:	6902                	ld	s2,0(sp)
    80003ace:	bfbd                	j	80003a4c <ilock+0x1e>
      panic("ilock: no type");
    80003ad0:	00005517          	auipc	a0,0x5
    80003ad4:	9a850513          	addi	a0,a0,-1624 # 80008478 <etext+0x478>
    80003ad8:	d5dfc0ef          	jal	80000834 <panic>

0000000080003adc <iunlock>:
{
    80003adc:	1101                	addi	sp,sp,-32
    80003ade:	ec06                	sd	ra,24(sp)
    80003ae0:	e822                	sd	s0,16(sp)
    80003ae2:	e426                	sd	s1,8(sp)
    80003ae4:	e04a                	sd	s2,0(sp)
    80003ae6:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003ae8:	c505                	beqz	a0,80003b10 <iunlock+0x34>
    80003aea:	84aa                	mv	s1,a0
    80003aec:	01050913          	addi	s2,a0,16
    80003af0:	854a                	mv	a0,s2
    80003af2:	55d000ef          	jal	8000484e <holdingsleep>
    80003af6:	cd09                	beqz	a0,80003b10 <iunlock+0x34>
    80003af8:	449c                	lw	a5,8(s1)
    80003afa:	00f05b63          	blez	a5,80003b10 <iunlock+0x34>
  releasesleep(&ip->lock);
    80003afe:	854a                	mv	a0,s2
    80003b00:	517000ef          	jal	80004816 <releasesleep>
}
    80003b04:	60e2                	ld	ra,24(sp)
    80003b06:	6442                	ld	s0,16(sp)
    80003b08:	64a2                	ld	s1,8(sp)
    80003b0a:	6902                	ld	s2,0(sp)
    80003b0c:	6105                	addi	sp,sp,32
    80003b0e:	8082                	ret
    panic("iunlock");
    80003b10:	00005517          	auipc	a0,0x5
    80003b14:	97850513          	addi	a0,a0,-1672 # 80008488 <etext+0x488>
    80003b18:	d1dfc0ef          	jal	80000834 <panic>

0000000080003b1c <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003b1c:	7179                	addi	sp,sp,-48
    80003b1e:	f406                	sd	ra,40(sp)
    80003b20:	f022                	sd	s0,32(sp)
    80003b22:	ec26                	sd	s1,24(sp)
    80003b24:	e84a                	sd	s2,16(sp)
    80003b26:	e44e                	sd	s3,8(sp)
    80003b28:	1800                	addi	s0,sp,48
    80003b2a:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003b2c:	05050493          	addi	s1,a0,80
    80003b30:	08050913          	addi	s2,a0,128
    80003b34:	a021                	j	80003b3c <itrunc+0x20>
    80003b36:	0491                	addi	s1,s1,4
    80003b38:	01248b63          	beq	s1,s2,80003b4e <itrunc+0x32>
    if (ip->addrs[i]) {
    80003b3c:	408c                	lw	a1,0(s1)
    80003b3e:	dde5                	beqz	a1,80003b36 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003b40:	0009a503          	lw	a0,0(s3)
    80003b44:	a47ff0ef          	jal	8000358a <bfree>
      ip->addrs[i] = 0;
    80003b48:	0004a023          	sw	zero,0(s1)
    80003b4c:	b7ed                	j	80003b36 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    80003b4e:	0809a583          	lw	a1,128(s3)
    80003b52:	ed89                	bnez	a1,80003b6c <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003b54:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003b58:	854e                	mv	a0,s3
    80003b5a:	e21ff0ef          	jal	8000397a <iupdate>
}
    80003b5e:	70a2                	ld	ra,40(sp)
    80003b60:	7402                	ld	s0,32(sp)
    80003b62:	64e2                	ld	s1,24(sp)
    80003b64:	6942                	ld	s2,16(sp)
    80003b66:	69a2                	ld	s3,8(sp)
    80003b68:	6145                	addi	sp,sp,48
    80003b6a:	8082                	ret
    80003b6c:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003b6e:	0009a503          	lw	a0,0(s3)
    80003b72:	825ff0ef          	jal	80003396 <bread>
    80003b76:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    80003b78:	05850493          	addi	s1,a0,88
    80003b7c:	45850913          	addi	s2,a0,1112
    80003b80:	a021                	j	80003b88 <itrunc+0x6c>
    80003b82:	0491                	addi	s1,s1,4
    80003b84:	01248963          	beq	s1,s2,80003b96 <itrunc+0x7a>
      if (a[j])
    80003b88:	408c                	lw	a1,0(s1)
    80003b8a:	dde5                	beqz	a1,80003b82 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003b8c:	0009a503          	lw	a0,0(s3)
    80003b90:	9fbff0ef          	jal	8000358a <bfree>
    80003b94:	b7fd                	j	80003b82 <itrunc+0x66>
    brelse(bp);
    80003b96:	8552                	mv	a0,s4
    80003b98:	907ff0ef          	jal	8000349e <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003b9c:	0809a583          	lw	a1,128(s3)
    80003ba0:	0009a503          	lw	a0,0(s3)
    80003ba4:	9e7ff0ef          	jal	8000358a <bfree>
    ip->addrs[NDIRECT] = 0;
    80003ba8:	0809a023          	sw	zero,128(s3)
    80003bac:	6a02                	ld	s4,0(sp)
    80003bae:	b75d                	j	80003b54 <itrunc+0x38>

0000000080003bb0 <iput>:
{
    80003bb0:	7179                	addi	sp,sp,-48
    80003bb2:	f406                	sd	ra,40(sp)
    80003bb4:	f022                	sd	s0,32(sp)
    80003bb6:	ec26                	sd	s1,24(sp)
    80003bb8:	1800                	addi	s0,sp,48
    80003bba:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003bbc:	0001e517          	auipc	a0,0x1e
    80003bc0:	60c50513          	addi	a0,a0,1548 # 800221c8 <itable>
    80003bc4:	864fd0ef          	jal	80000c28 <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003bc8:	449c                	lw	a5,8(s1)
    80003bca:	4705                	li	a4,1
    80003bcc:	00e78f63          	beq	a5,a4,80003bea <iput+0x3a>
  ip->ref--;
    80003bd0:	37fd                	addiw	a5,a5,-1
    80003bd2:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003bd4:	0001e517          	auipc	a0,0x1e
    80003bd8:	5f450513          	addi	a0,a0,1524 # 800221c8 <itable>
    80003bdc:	8d4fd0ef          	jal	80000cb0 <release>
}
    80003be0:	70a2                	ld	ra,40(sp)
    80003be2:	7402                	ld	s0,32(sp)
    80003be4:	64e2                	ld	s1,24(sp)
    80003be6:	6145                	addi	sp,sp,48
    80003be8:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003bea:	40b8                	lw	a4,64(s1)
    80003bec:	d375                	beqz	a4,80003bd0 <iput+0x20>
    80003bee:	e84a                	sd	s2,16(sp)
    80003bf0:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    80003bf2:	0004aa03          	lw	s4,0(s1)
    80003bf6:	0044a903          	lw	s2,4(s1)
  if (last) {
    80003bfa:	04a49703          	lh	a4,74(s1)
    80003bfe:	ef3d                	bnez	a4,80003c7c <iput+0xcc>
    80003c00:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    80003c02:	01048793          	addi	a5,s1,16
    80003c06:	89be                	mv	s3,a5
    80003c08:	853e                	mv	a0,a5
    80003c0a:	3b9000ef          	jal	800047c2 <acquiresleep>
    release(&itable.lock);
    80003c0e:	0001e517          	auipc	a0,0x1e
    80003c12:	5ba50513          	addi	a0,a0,1466 # 800221c8 <itable>
    80003c16:	89afd0ef          	jal	80000cb0 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    80003c1a:	8526                	mv	a0,s1
    80003c1c:	f01ff0ef          	jal	80003b1c <itrunc>
    ip->valid = 0;
    80003c20:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003c24:	854e                	mv	a0,s3
    80003c26:	3f1000ef          	jal	80004816 <releasesleep>
    acquire(&itable.lock);
    80003c2a:	0001e517          	auipc	a0,0x1e
    80003c2e:	59e50513          	addi	a0,a0,1438 # 800221c8 <itable>
    80003c32:	ff7fc0ef          	jal	80000c28 <acquire>
  ip->ref--;
    80003c36:	449c                	lw	a5,8(s1)
    80003c38:	37fd                	addiw	a5,a5,-1
    80003c3a:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003c3c:	0001e517          	auipc	a0,0x1e
    80003c40:	58c50513          	addi	a0,a0,1420 # 800221c8 <itable>
    80003c44:	86cfd0ef          	jal	80000cb0 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003c48:	0049579b          	srliw	a5,s2,0x4
    80003c4c:	0001e597          	auipc	a1,0x1e
    80003c50:	5745a583          	lw	a1,1396(a1) # 800221c0 <sb+0x18>
    80003c54:	9dbd                	addw	a1,a1,a5
    80003c56:	8552                	mv	a0,s4
    80003c58:	f3eff0ef          	jal	80003396 <bread>
    80003c5c:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003c5e:	00f97793          	andi	a5,s2,15
  dip->type = 0;
    80003c62:	079a                	slli	a5,a5,0x6
    80003c64:	97aa                	add	a5,a5,a0
    80003c66:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    80003c6a:	1eb000ef          	jal	80004654 <log_write>
  brelse(bp);
    80003c6e:	8526                	mv	a0,s1
    80003c70:	82fff0ef          	jal	8000349e <brelse>
}
    80003c74:	6942                	ld	s2,16(sp)
    80003c76:	69a2                	ld	s3,8(sp)
    80003c78:	6a02                	ld	s4,0(sp)
    80003c7a:	b79d                	j	80003be0 <iput+0x30>
    80003c7c:	6942                	ld	s2,16(sp)
    80003c7e:	6a02                	ld	s4,0(sp)
    80003c80:	bf81                	j	80003bd0 <iput+0x20>

0000000080003c82 <iunlockput>:
{
    80003c82:	1101                	addi	sp,sp,-32
    80003c84:	ec06                	sd	ra,24(sp)
    80003c86:	e822                	sd	s0,16(sp)
    80003c88:	e426                	sd	s1,8(sp)
    80003c8a:	1000                	addi	s0,sp,32
    80003c8c:	84aa                	mv	s1,a0
  iunlock(ip);
    80003c8e:	e4fff0ef          	jal	80003adc <iunlock>
  iput(ip);
    80003c92:	8526                	mv	a0,s1
    80003c94:	f1dff0ef          	jal	80003bb0 <iput>
}
    80003c98:	60e2                	ld	ra,24(sp)
    80003c9a:	6442                	ld	s0,16(sp)
    80003c9c:	64a2                	ld	s1,8(sp)
    80003c9e:	6105                	addi	sp,sp,32
    80003ca0:	8082                	ret

0000000080003ca2 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003ca2:	0001e717          	auipc	a4,0x1e
    80003ca6:	51272703          	lw	a4,1298(a4) # 800221b4 <sb+0xc>
    80003caa:	4785                	li	a5,1
    80003cac:	0ae7fe63          	bgeu	a5,a4,80003d68 <ireclaim+0xc6>
{
    80003cb0:	7139                	addi	sp,sp,-64
    80003cb2:	fc06                	sd	ra,56(sp)
    80003cb4:	f822                	sd	s0,48(sp)
    80003cb6:	f426                	sd	s1,40(sp)
    80003cb8:	f04a                	sd	s2,32(sp)
    80003cba:	ec4e                	sd	s3,24(sp)
    80003cbc:	e852                	sd	s4,16(sp)
    80003cbe:	e456                	sd	s5,8(sp)
    80003cc0:	e05a                	sd	s6,0(sp)
    80003cc2:	0080                	addi	s0,sp,64
    80003cc4:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003cc6:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003cc8:	0001ea17          	auipc	s4,0x1e
    80003ccc:	4e0a0a13          	addi	s4,s4,1248 # 800221a8 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    80003cd0:	00004b17          	auipc	s6,0x4
    80003cd4:	7c0b0b13          	addi	s6,s6,1984 # 80008490 <etext+0x490>
    80003cd8:	a099                	j	80003d1e <ireclaim+0x7c>
    80003cda:	85ce                	mv	a1,s3
    80003cdc:	855a                	mv	a0,s6
    80003cde:	82dfc0ef          	jal	8000050a <printk>
      ip = iget(dev, inum);
    80003ce2:	85ce                	mv	a1,s3
    80003ce4:	8556                	mv	a0,s5
    80003ce6:	ad7ff0ef          	jal	800037bc <iget>
    80003cea:	89aa                	mv	s3,a0
    brelse(bp);
    80003cec:	854a                	mv	a0,s2
    80003cee:	fb0ff0ef          	jal	8000349e <brelse>
    if (ip) {
    80003cf2:	00098f63          	beqz	s3,80003d10 <ireclaim+0x6e>
      begin_op();
    80003cf6:	7b0000ef          	jal	800044a6 <begin_op>
      ilock(ip);
    80003cfa:	854e                	mv	a0,s3
    80003cfc:	d33ff0ef          	jal	80003a2e <ilock>
      iunlock(ip);
    80003d00:	854e                	mv	a0,s3
    80003d02:	ddbff0ef          	jal	80003adc <iunlock>
      iput(ip);
    80003d06:	854e                	mv	a0,s3
    80003d08:	ea9ff0ef          	jal	80003bb0 <iput>
      end_op();
    80003d0c:	027000ef          	jal	80004532 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003d10:	0485                	addi	s1,s1,1
    80003d12:	00ca2703          	lw	a4,12(s4)
    80003d16:	0004879b          	sext.w	a5,s1
    80003d1a:	02e7fd63          	bgeu	a5,a4,80003d54 <ireclaim+0xb2>
    80003d1e:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003d22:	0044d593          	srli	a1,s1,0x4
    80003d26:	018a2783          	lw	a5,24(s4)
    80003d2a:	9dbd                	addw	a1,a1,a5
    80003d2c:	8556                	mv	a0,s5
    80003d2e:	e68ff0ef          	jal	80003396 <bread>
    80003d32:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003d34:	05850793          	addi	a5,a0,88
    80003d38:	00f9f713          	andi	a4,s3,15
    80003d3c:	071a                	slli	a4,a4,0x6
    80003d3e:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    80003d40:	00079703          	lh	a4,0(a5)
    80003d44:	c701                	beqz	a4,80003d4c <ireclaim+0xaa>
    80003d46:	00679783          	lh	a5,6(a5)
    80003d4a:	dbc1                	beqz	a5,80003cda <ireclaim+0x38>
    brelse(bp);
    80003d4c:	854a                	mv	a0,s2
    80003d4e:	f50ff0ef          	jal	8000349e <brelse>
    if (ip) {
    80003d52:	bf7d                	j	80003d10 <ireclaim+0x6e>
}
    80003d54:	70e2                	ld	ra,56(sp)
    80003d56:	7442                	ld	s0,48(sp)
    80003d58:	74a2                	ld	s1,40(sp)
    80003d5a:	7902                	ld	s2,32(sp)
    80003d5c:	69e2                	ld	s3,24(sp)
    80003d5e:	6a42                	ld	s4,16(sp)
    80003d60:	6aa2                	ld	s5,8(sp)
    80003d62:	6b02                	ld	s6,0(sp)
    80003d64:	6121                	addi	sp,sp,64
    80003d66:	8082                	ret
    80003d68:	8082                	ret

0000000080003d6a <fsinit>:
{
    80003d6a:	1101                	addi	sp,sp,-32
    80003d6c:	ec06                	sd	ra,24(sp)
    80003d6e:	e822                	sd	s0,16(sp)
    80003d70:	e426                	sd	s1,8(sp)
    80003d72:	e04a                	sd	s2,0(sp)
    80003d74:	1000                	addi	s0,sp,32
    80003d76:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003d78:	4585                	li	a1,1
    80003d7a:	e1cff0ef          	jal	80003396 <bread>
    80003d7e:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003d80:	02000613          	li	a2,32
    80003d84:	05850593          	addi	a1,a0,88
    80003d88:	0001e517          	auipc	a0,0x1e
    80003d8c:	42050513          	addi	a0,a0,1056 # 800221a8 <sb>
    80003d90:	fb9fc0ef          	jal	80000d48 <memmove>
  brelse(bp);
    80003d94:	8526                	mv	a0,s1
    80003d96:	f08ff0ef          	jal	8000349e <brelse>
  if (sb.magic != FSMAGIC)
    80003d9a:	0001e717          	auipc	a4,0x1e
    80003d9e:	40e72703          	lw	a4,1038(a4) # 800221a8 <sb>
    80003da2:	102037b7          	lui	a5,0x10203
    80003da6:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003daa:	02f71263          	bne	a4,a5,80003dce <fsinit+0x64>
  initlog(dev, &sb);
    80003dae:	0001e597          	auipc	a1,0x1e
    80003db2:	3fa58593          	addi	a1,a1,1018 # 800221a8 <sb>
    80003db6:	854a                	mv	a0,s2
    80003db8:	66c000ef          	jal	80004424 <initlog>
  ireclaim(dev);
    80003dbc:	854a                	mv	a0,s2
    80003dbe:	ee5ff0ef          	jal	80003ca2 <ireclaim>
}
    80003dc2:	60e2                	ld	ra,24(sp)
    80003dc4:	6442                	ld	s0,16(sp)
    80003dc6:	64a2                	ld	s1,8(sp)
    80003dc8:	6902                	ld	s2,0(sp)
    80003dca:	6105                	addi	sp,sp,32
    80003dcc:	8082                	ret
    panic("invalid file system");
    80003dce:	00004517          	auipc	a0,0x4
    80003dd2:	6e250513          	addi	a0,a0,1762 # 800084b0 <etext+0x4b0>
    80003dd6:	a5ffc0ef          	jal	80000834 <panic>

0000000080003dda <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003dda:	1141                	addi	sp,sp,-16
    80003ddc:	e406                	sd	ra,8(sp)
    80003dde:	e022                	sd	s0,0(sp)
    80003de0:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003de2:	411c                	lw	a5,0(a0)
    80003de4:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003de6:	415c                	lw	a5,4(a0)
    80003de8:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003dea:	04451783          	lh	a5,68(a0)
    80003dee:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003df2:	04a51783          	lh	a5,74(a0)
    80003df6:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003dfa:	04c56783          	lwu	a5,76(a0)
    80003dfe:	e99c                	sd	a5,16(a1)
}
    80003e00:	60a2                	ld	ra,8(sp)
    80003e02:	6402                	ld	s0,0(sp)
    80003e04:	0141                	addi	sp,sp,16
    80003e06:	8082                	ret

0000000080003e08 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003e08:	457c                	lw	a5,76(a0)
    80003e0a:	0ed7e663          	bltu	a5,a3,80003ef6 <readi+0xee>
{
    80003e0e:	7159                	addi	sp,sp,-112
    80003e10:	f486                	sd	ra,104(sp)
    80003e12:	f0a2                	sd	s0,96(sp)
    80003e14:	eca6                	sd	s1,88(sp)
    80003e16:	e0d2                	sd	s4,64(sp)
    80003e18:	fc56                	sd	s5,56(sp)
    80003e1a:	f85a                	sd	s6,48(sp)
    80003e1c:	f45e                	sd	s7,40(sp)
    80003e1e:	1880                	addi	s0,sp,112
    80003e20:	8b2a                	mv	s6,a0
    80003e22:	8bae                	mv	s7,a1
    80003e24:	8a32                	mv	s4,a2
    80003e26:	84b6                	mv	s1,a3
    80003e28:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80003e2a:	9f35                	addw	a4,a4,a3
    return 0;
    80003e2c:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003e2e:	0ad76b63          	bltu	a4,a3,80003ee4 <readi+0xdc>
    80003e32:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80003e34:	00e7f463          	bgeu	a5,a4,80003e3c <readi+0x34>
    n = ip->size - off;
    80003e38:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003e3c:	080a8b63          	beqz	s5,80003ed2 <readi+0xca>
    80003e40:	e8ca                	sd	s2,80(sp)
    80003e42:	f062                	sd	s8,32(sp)
    80003e44:	ec66                	sd	s9,24(sp)
    80003e46:	e86a                	sd	s10,16(sp)
    80003e48:	e46e                	sd	s11,8(sp)
    80003e4a:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003e4c:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003e50:	5c7d                	li	s8,-1
    80003e52:	a80d                	j	80003e84 <readi+0x7c>
    80003e54:	020d1d93          	slli	s11,s10,0x20
    80003e58:	020ddd93          	srli	s11,s11,0x20
    80003e5c:	05890613          	addi	a2,s2,88
    80003e60:	86ee                	mv	a3,s11
    80003e62:	963e                	add	a2,a2,a5
    80003e64:	85d2                	mv	a1,s4
    80003e66:	855e                	mv	a0,s7
    80003e68:	a89fe0ef          	jal	800028f0 <either_copyout>
    80003e6c:	05850363          	beq	a0,s8,80003eb2 <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003e70:	854a                	mv	a0,s2
    80003e72:	e2cff0ef          	jal	8000349e <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003e76:	013d09bb          	addw	s3,s10,s3
    80003e7a:	009d04bb          	addw	s1,s10,s1
    80003e7e:	9a6e                	add	s4,s4,s11
    80003e80:	0559f363          	bgeu	s3,s5,80003ec6 <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80003e84:	00a4d59b          	srliw	a1,s1,0xa
    80003e88:	855a                	mv	a0,s6
    80003e8a:	873ff0ef          	jal	800036fc <bmap>
    80003e8e:	85aa                	mv	a1,a0
    if (addr == 0)
    80003e90:	c139                	beqz	a0,80003ed6 <readi+0xce>
    bp = bread(ip->dev, addr);
    80003e92:	000b2503          	lw	a0,0(s6)
    80003e96:	d00ff0ef          	jal	80003396 <bread>
    80003e9a:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003e9c:	3ff4f793          	andi	a5,s1,1023
    80003ea0:	40fc873b          	subw	a4,s9,a5
    80003ea4:	413a86bb          	subw	a3,s5,s3
    80003ea8:	8d3a                	mv	s10,a4
    80003eaa:	fae6f5e3          	bgeu	a3,a4,80003e54 <readi+0x4c>
    80003eae:	8d36                	mv	s10,a3
    80003eb0:	b755                	j	80003e54 <readi+0x4c>
      brelse(bp);
    80003eb2:	854a                	mv	a0,s2
    80003eb4:	deaff0ef          	jal	8000349e <brelse>
      tot = -1;
    80003eb8:	59fd                	li	s3,-1
      break;
    80003eba:	6946                	ld	s2,80(sp)
    80003ebc:	7c02                	ld	s8,32(sp)
    80003ebe:	6ce2                	ld	s9,24(sp)
    80003ec0:	6d42                	ld	s10,16(sp)
    80003ec2:	6da2                	ld	s11,8(sp)
    80003ec4:	a831                	j	80003ee0 <readi+0xd8>
    80003ec6:	6946                	ld	s2,80(sp)
    80003ec8:	7c02                	ld	s8,32(sp)
    80003eca:	6ce2                	ld	s9,24(sp)
    80003ecc:	6d42                	ld	s10,16(sp)
    80003ece:	6da2                	ld	s11,8(sp)
    80003ed0:	a801                	j	80003ee0 <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80003ed2:	89d6                	mv	s3,s5
    80003ed4:	a031                	j	80003ee0 <readi+0xd8>
    80003ed6:	6946                	ld	s2,80(sp)
    80003ed8:	7c02                	ld	s8,32(sp)
    80003eda:	6ce2                	ld	s9,24(sp)
    80003edc:	6d42                	ld	s10,16(sp)
    80003ede:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003ee0:	854e                	mv	a0,s3
    80003ee2:	69a6                	ld	s3,72(sp)
}
    80003ee4:	70a6                	ld	ra,104(sp)
    80003ee6:	7406                	ld	s0,96(sp)
    80003ee8:	64e6                	ld	s1,88(sp)
    80003eea:	6a06                	ld	s4,64(sp)
    80003eec:	7ae2                	ld	s5,56(sp)
    80003eee:	7b42                	ld	s6,48(sp)
    80003ef0:	7ba2                	ld	s7,40(sp)
    80003ef2:	6165                	addi	sp,sp,112
    80003ef4:	8082                	ret
    return 0;
    80003ef6:	4501                	li	a0,0
}
    80003ef8:	8082                	ret

0000000080003efa <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003efa:	457c                	lw	a5,76(a0)
    80003efc:	0ed7ee63          	bltu	a5,a3,80003ff8 <writei+0xfe>
{
    80003f00:	7159                	addi	sp,sp,-112
    80003f02:	f486                	sd	ra,104(sp)
    80003f04:	f0a2                	sd	s0,96(sp)
    80003f06:	e8ca                	sd	s2,80(sp)
    80003f08:	e0d2                	sd	s4,64(sp)
    80003f0a:	fc56                	sd	s5,56(sp)
    80003f0c:	f85a                	sd	s6,48(sp)
    80003f0e:	f45e                	sd	s7,40(sp)
    80003f10:	1880                	addi	s0,sp,112
    80003f12:	8aaa                	mv	s5,a0
    80003f14:	8bae                	mv	s7,a1
    80003f16:	8a32                	mv	s4,a2
    80003f18:	8936                	mv	s2,a3
    80003f1a:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80003f1c:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003f20:	00043737          	lui	a4,0x43
    80003f24:	0cf76c63          	bltu	a4,a5,80003ffc <writei+0x102>
    80003f28:	0cd7ea63          	bltu	a5,a3,80003ffc <writei+0x102>
    80003f2c:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003f2e:	0a0b0d63          	beqz	s6,80003fe8 <writei+0xee>
    80003f32:	eca6                	sd	s1,88(sp)
    80003f34:	f062                	sd	s8,32(sp)
    80003f36:	ec66                	sd	s9,24(sp)
    80003f38:	e86a                	sd	s10,16(sp)
    80003f3a:	e46e                	sd	s11,8(sp)
    80003f3c:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80003f3e:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003f42:	5c7d                	li	s8,-1
    80003f44:	a825                	j	80003f7c <writei+0x82>
    80003f46:	020d1d93          	slli	s11,s10,0x20
    80003f4a:	020ddd93          	srli	s11,s11,0x20
    80003f4e:	05848513          	addi	a0,s1,88
    80003f52:	86ee                	mv	a3,s11
    80003f54:	8652                	mv	a2,s4
    80003f56:	85de                	mv	a1,s7
    80003f58:	953e                	add	a0,a0,a5
    80003f5a:	9e3fe0ef          	jal	8000293c <either_copyin>
    80003f5e:	05850663          	beq	a0,s8,80003faa <writei+0xb0>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80003f62:	8526                	mv	a0,s1
    80003f64:	6f0000ef          	jal	80004654 <log_write>
    brelse(bp);
    80003f68:	8526                	mv	a0,s1
    80003f6a:	d34ff0ef          	jal	8000349e <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003f6e:	013d09bb          	addw	s3,s10,s3
    80003f72:	012d093b          	addw	s2,s10,s2
    80003f76:	9a6e                	add	s4,s4,s11
    80003f78:	0369ff63          	bgeu	s3,s6,80003fb6 <writei+0xbc>
    uint addr = bmap(ip, off / BSIZE);
    80003f7c:	00a9559b          	srliw	a1,s2,0xa
    80003f80:	8556                	mv	a0,s5
    80003f82:	f7aff0ef          	jal	800036fc <bmap>
    80003f86:	85aa                	mv	a1,a0
    if (addr == 0)
    80003f88:	c51d                	beqz	a0,80003fb6 <writei+0xbc>
    bp = bread(ip->dev, addr);
    80003f8a:	000aa503          	lw	a0,0(s5)
    80003f8e:	c08ff0ef          	jal	80003396 <bread>
    80003f92:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003f94:	3ff97793          	andi	a5,s2,1023
    80003f98:	40fc873b          	subw	a4,s9,a5
    80003f9c:	413b06bb          	subw	a3,s6,s3
    80003fa0:	8d3a                	mv	s10,a4
    80003fa2:	fae6f2e3          	bgeu	a3,a4,80003f46 <writei+0x4c>
    80003fa6:	8d36                	mv	s10,a3
    80003fa8:	bf79                	j	80003f46 <writei+0x4c>
      log_write(bp);
    80003faa:	8526                	mv	a0,s1
    80003fac:	6a8000ef          	jal	80004654 <log_write>
      brelse(bp);
    80003fb0:	8526                	mv	a0,s1
    80003fb2:	cecff0ef          	jal	8000349e <brelse>
  }

  if (off > ip->size)
    80003fb6:	04caa783          	lw	a5,76(s5)
    80003fba:	0327f963          	bgeu	a5,s2,80003fec <writei+0xf2>
    ip->size = off;
    80003fbe:	052aa623          	sw	s2,76(s5)
    80003fc2:	64e6                	ld	s1,88(sp)
    80003fc4:	7c02                	ld	s8,32(sp)
    80003fc6:	6ce2                	ld	s9,24(sp)
    80003fc8:	6d42                	ld	s10,16(sp)
    80003fca:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003fcc:	8556                	mv	a0,s5
    80003fce:	9adff0ef          	jal	8000397a <iupdate>

  return tot;
    80003fd2:	854e                	mv	a0,s3
    80003fd4:	69a6                	ld	s3,72(sp)
}
    80003fd6:	70a6                	ld	ra,104(sp)
    80003fd8:	7406                	ld	s0,96(sp)
    80003fda:	6946                	ld	s2,80(sp)
    80003fdc:	6a06                	ld	s4,64(sp)
    80003fde:	7ae2                	ld	s5,56(sp)
    80003fe0:	7b42                	ld	s6,48(sp)
    80003fe2:	7ba2                	ld	s7,40(sp)
    80003fe4:	6165                	addi	sp,sp,112
    80003fe6:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003fe8:	89da                	mv	s3,s6
    80003fea:	b7cd                	j	80003fcc <writei+0xd2>
    80003fec:	64e6                	ld	s1,88(sp)
    80003fee:	7c02                	ld	s8,32(sp)
    80003ff0:	6ce2                	ld	s9,24(sp)
    80003ff2:	6d42                	ld	s10,16(sp)
    80003ff4:	6da2                	ld	s11,8(sp)
    80003ff6:	bfd9                	j	80003fcc <writei+0xd2>
    return -1;
    80003ff8:	557d                	li	a0,-1
}
    80003ffa:	8082                	ret
    return -1;
    80003ffc:	557d                	li	a0,-1
    80003ffe:	bfe1                	j	80003fd6 <writei+0xdc>

0000000080004000 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80004000:	1141                	addi	sp,sp,-16
    80004002:	e406                	sd	ra,8(sp)
    80004004:	e022                	sd	s0,0(sp)
    80004006:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80004008:	4639                	li	a2,14
    8000400a:	db3fc0ef          	jal	80000dbc <strncmp>
}
    8000400e:	60a2                	ld	ra,8(sp)
    80004010:	6402                	ld	s0,0(sp)
    80004012:	0141                	addi	sp,sp,16
    80004014:	8082                	ret

0000000080004016 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80004016:	711d                	addi	sp,sp,-96
    80004018:	ec86                	sd	ra,88(sp)
    8000401a:	e8a2                	sd	s0,80(sp)
    8000401c:	e4a6                	sd	s1,72(sp)
    8000401e:	e0ca                	sd	s2,64(sp)
    80004020:	fc4e                	sd	s3,56(sp)
    80004022:	f852                	sd	s4,48(sp)
    80004024:	f456                	sd	s5,40(sp)
    80004026:	f05a                	sd	s6,32(sp)
    80004028:	ec5e                	sd	s7,24(sp)
    8000402a:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    8000402c:	04451703          	lh	a4,68(a0)
    80004030:	4785                	li	a5,1
    80004032:	00f71f63          	bne	a4,a5,80004050 <dirlookup+0x3a>
    80004036:	892a                	mv	s2,a0
    80004038:	8aae                	mv	s5,a1
    8000403a:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    8000403c:	457c                	lw	a5,76(a0)
    8000403e:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004040:	fa040a13          	addi	s4,s0,-96
    80004044:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80004046:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    8000404a:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    8000404c:	e39d                	bnez	a5,80004072 <dirlookup+0x5c>
    8000404e:	a8b9                	j	800040ac <dirlookup+0x96>
    panic("dirlookup not DIR");
    80004050:	00004517          	auipc	a0,0x4
    80004054:	47850513          	addi	a0,a0,1144 # 800084c8 <etext+0x4c8>
    80004058:	fdcfc0ef          	jal	80000834 <panic>
      panic("dirlookup read");
    8000405c:	00004517          	auipc	a0,0x4
    80004060:	48450513          	addi	a0,a0,1156 # 800084e0 <etext+0x4e0>
    80004064:	fd0fc0ef          	jal	80000834 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80004068:	24c1                	addiw	s1,s1,16
    8000406a:	04c92783          	lw	a5,76(s2)
    8000406e:	02f4fe63          	bgeu	s1,a5,800040aa <dirlookup+0x94>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004072:	874e                	mv	a4,s3
    80004074:	86a6                	mv	a3,s1
    80004076:	8652                	mv	a2,s4
    80004078:	4581                	li	a1,0
    8000407a:	854a                	mv	a0,s2
    8000407c:	d8dff0ef          	jal	80003e08 <readi>
    80004080:	fd351ee3          	bne	a0,s3,8000405c <dirlookup+0x46>
    if (de.inum == 0)
    80004084:	fa045783          	lhu	a5,-96(s0)
    80004088:	d3e5                	beqz	a5,80004068 <dirlookup+0x52>
    if (namecmp(name, de.name) == 0) {
    8000408a:	85da                	mv	a1,s6
    8000408c:	8556                	mv	a0,s5
    8000408e:	f73ff0ef          	jal	80004000 <namecmp>
    80004092:	f979                	bnez	a0,80004068 <dirlookup+0x52>
      if (poff)
    80004094:	000b8463          	beqz	s7,8000409c <dirlookup+0x86>
        *poff = off;
    80004098:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    8000409c:	fa045583          	lhu	a1,-96(s0)
    800040a0:	00092503          	lw	a0,0(s2)
    800040a4:	f18ff0ef          	jal	800037bc <iget>
    800040a8:	a011                	j	800040ac <dirlookup+0x96>
  return 0;
    800040aa:	4501                	li	a0,0
}
    800040ac:	60e6                	ld	ra,88(sp)
    800040ae:	6446                	ld	s0,80(sp)
    800040b0:	64a6                	ld	s1,72(sp)
    800040b2:	6906                	ld	s2,64(sp)
    800040b4:	79e2                	ld	s3,56(sp)
    800040b6:	7a42                	ld	s4,48(sp)
    800040b8:	7aa2                	ld	s5,40(sp)
    800040ba:	7b02                	ld	s6,32(sp)
    800040bc:	6be2                	ld	s7,24(sp)
    800040be:	6125                	addi	sp,sp,96
    800040c0:	8082                	ret

00000000800040c2 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    800040c2:	711d                	addi	sp,sp,-96
    800040c4:	ec86                	sd	ra,88(sp)
    800040c6:	e8a2                	sd	s0,80(sp)
    800040c8:	e4a6                	sd	s1,72(sp)
    800040ca:	e0ca                	sd	s2,64(sp)
    800040cc:	fc4e                	sd	s3,56(sp)
    800040ce:	f852                	sd	s4,48(sp)
    800040d0:	f456                	sd	s5,40(sp)
    800040d2:	f05a                	sd	s6,32(sp)
    800040d4:	ec5e                	sd	s7,24(sp)
    800040d6:	e862                	sd	s8,16(sp)
    800040d8:	e466                	sd	s9,8(sp)
    800040da:	e06a                	sd	s10,0(sp)
    800040dc:	1080                	addi	s0,sp,96
    800040de:	84aa                	mv	s1,a0
    800040e0:	8b2e                	mv	s6,a1
    800040e2:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    800040e4:	00054703          	lbu	a4,0(a0)
    800040e8:	02f00793          	li	a5,47
    800040ec:	00f70f63          	beq	a4,a5,8000410a <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    800040f0:	8c5fd0ef          	jal	800019b4 <myproc>
    800040f4:	16853503          	ld	a0,360(a0)
    800040f8:	901ff0ef          	jal	800039f8 <idup>
    800040fc:	8a2a                	mv	s4,a0
  while (*path == '/')
    800040fe:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80004102:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80004104:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80004106:	4b85                	li	s7,1
    80004108:	a07d                	j	800041b6 <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    8000410a:	4585                	li	a1,1
    8000410c:	852e                	mv	a0,a1
    8000410e:	eaeff0ef          	jal	800037bc <iget>
    80004112:	8a2a                	mv	s4,a0
    80004114:	b7ed                	j	800040fe <namex+0x3c>
      iunlockput(ip);
    80004116:	8552                	mv	a0,s4
    80004118:	b6bff0ef          	jal	80003c82 <iunlockput>
      return 0;
    8000411c:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    8000411e:	8552                	mv	a0,s4
    80004120:	60e6                	ld	ra,88(sp)
    80004122:	6446                	ld	s0,80(sp)
    80004124:	64a6                	ld	s1,72(sp)
    80004126:	6906                	ld	s2,64(sp)
    80004128:	79e2                	ld	s3,56(sp)
    8000412a:	7a42                	ld	s4,48(sp)
    8000412c:	7aa2                	ld	s5,40(sp)
    8000412e:	7b02                	ld	s6,32(sp)
    80004130:	6be2                	ld	s7,24(sp)
    80004132:	6c42                	ld	s8,16(sp)
    80004134:	6ca2                	ld	s9,8(sp)
    80004136:	6d02                	ld	s10,0(sp)
    80004138:	6125                	addi	sp,sp,96
    8000413a:	8082                	ret
      iunlockput(ip);
    8000413c:	8552                	mv	a0,s4
    8000413e:	b45ff0ef          	jal	80003c82 <iunlockput>
      return 0;
    80004142:	4a01                	li	s4,0
    80004144:	bfe9                	j	8000411e <namex+0x5c>
      iunlock(ip);
    80004146:	8552                	mv	a0,s4
    80004148:	995ff0ef          	jal	80003adc <iunlock>
      return ip;
    8000414c:	bfc9                	j	8000411e <namex+0x5c>
      iunlockput(ip);
    8000414e:	8552                	mv	a0,s4
    80004150:	b33ff0ef          	jal	80003c82 <iunlockput>
      return 0;
    80004154:	8a4a                	mv	s4,s2
    80004156:	b7e1                	j	8000411e <namex+0x5c>
  while (*path != '/' && *path != 0)
    80004158:	8926                	mv	s2,s1
  len = path - s;
    8000415a:	4d01                	li	s10,0
    8000415c:	4601                	li	a2,0
    memmove(name, s, len);
    8000415e:	2601                	sext.w	a2,a2
    80004160:	85a6                	mv	a1,s1
    80004162:	8556                	mv	a0,s5
    80004164:	be5fc0ef          	jal	80000d48 <memmove>
    name[len] = 0;
    80004168:	9d56                	add	s10,s10,s5
    8000416a:	000d0023          	sb	zero,0(s10)
  while (*path == '/')
    8000416e:	00094783          	lbu	a5,0(s2)
    80004172:	09379b63          	bne	a5,s3,80004208 <namex+0x146>
    80004176:	84ca                	mv	s1,s2
    path++;
    80004178:	0485                	addi	s1,s1,1
  while (*path == '/')
    8000417a:	0004c783          	lbu	a5,0(s1)
    8000417e:	ff378de3          	beq	a5,s3,80004178 <namex+0xb6>
    ilock(ip);
    80004182:	8552                	mv	a0,s4
    80004184:	8abff0ef          	jal	80003a2e <ilock>
    if (ip->type != T_DIR) {
    80004188:	044a1783          	lh	a5,68(s4)
    8000418c:	f97795e3          	bne	a5,s7,80004116 <namex+0x54>
    if (ip->nlink == 0) {
    80004190:	04aa1783          	lh	a5,74(s4)
    80004194:	d7c5                	beqz	a5,8000413c <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80004196:	000b0563          	beqz	s6,800041a0 <namex+0xde>
    8000419a:	0004c783          	lbu	a5,0(s1)
    8000419e:	d7c5                	beqz	a5,80004146 <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    800041a0:	4601                	li	a2,0
    800041a2:	85d6                	mv	a1,s5
    800041a4:	8552                	mv	a0,s4
    800041a6:	e71ff0ef          	jal	80004016 <dirlookup>
    800041aa:	892a                	mv	s2,a0
    800041ac:	d14d                	beqz	a0,8000414e <namex+0x8c>
    iunlockput(ip);
    800041ae:	8552                	mv	a0,s4
    800041b0:	ad3ff0ef          	jal	80003c82 <iunlockput>
    ip = next;
    800041b4:	8a4a                	mv	s4,s2
  while (*path == '/')
    800041b6:	0004c783          	lbu	a5,0(s1)
    800041ba:	01379763          	bne	a5,s3,800041c8 <namex+0x106>
    path++;
    800041be:	0485                	addi	s1,s1,1
  while (*path == '/')
    800041c0:	0004c783          	lbu	a5,0(s1)
    800041c4:	ff378de3          	beq	a5,s3,800041be <namex+0xfc>
  if (*path == 0)
    800041c8:	c7a1                	beqz	a5,80004210 <namex+0x14e>
  while (*path != '/' && *path != 0)
    800041ca:	0004c783          	lbu	a5,0(s1)
    800041ce:	fd178713          	addi	a4,a5,-47
    800041d2:	d359                	beqz	a4,80004158 <namex+0x96>
    800041d4:	d3d1                	beqz	a5,80004158 <namex+0x96>
    800041d6:	8926                	mv	s2,s1
    path++;
    800041d8:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    800041da:	00094783          	lbu	a5,0(s2)
    800041de:	fd178713          	addi	a4,a5,-47
    800041e2:	c311                	beqz	a4,800041e6 <namex+0x124>
    800041e4:	fbf5                	bnez	a5,800041d8 <namex+0x116>
  len = path - s;
    800041e6:	40990633          	sub	a2,s2,s1
    800041ea:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    800041ee:	f7ac58e3          	bge	s8,s10,8000415e <namex+0x9c>
    memmove(name, s, DIRSIZ);
    800041f2:	8666                	mv	a2,s9
    800041f4:	85a6                	mv	a1,s1
    800041f6:	8556                	mv	a0,s5
    800041f8:	b51fc0ef          	jal	80000d48 <memmove>
  while (*path == '/')
    800041fc:	00094783          	lbu	a5,0(s2)
    80004200:	84ca                	mv	s1,s2
    80004202:	f7378be3          	beq	a5,s3,80004178 <namex+0xb6>
    80004206:	bfb5                	j	80004182 <namex+0xc0>
  while ((path = skipelem(path, name)) != 0) {
    80004208:	00090463          	beqz	s2,80004210 <namex+0x14e>
    8000420c:	84ca                	mv	s1,s2
    8000420e:	bf95                	j	80004182 <namex+0xc0>
  if (nameiparent) {
    80004210:	f00b07e3          	beqz	s6,8000411e <namex+0x5c>
    iput(ip);
    80004214:	8552                	mv	a0,s4
    80004216:	99bff0ef          	jal	80003bb0 <iput>
    return 0;
    8000421a:	4a01                	li	s4,0
    8000421c:	b709                	j	8000411e <namex+0x5c>

000000008000421e <dirlink>:
{
    8000421e:	715d                	addi	sp,sp,-80
    80004220:	e486                	sd	ra,72(sp)
    80004222:	e0a2                	sd	s0,64(sp)
    80004224:	f84a                	sd	s2,48(sp)
    80004226:	ec56                	sd	s5,24(sp)
    80004228:	e85a                	sd	s6,16(sp)
    8000422a:	0880                	addi	s0,sp,80
    8000422c:	892a                	mv	s2,a0
    8000422e:	8aae                	mv	s5,a1
    80004230:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004232:	4601                	li	a2,0
    80004234:	de3ff0ef          	jal	80004016 <dirlookup>
    80004238:	ed1d                	bnez	a0,80004276 <dirlink+0x58>
    8000423a:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    8000423c:	04c92483          	lw	s1,76(s2)
    80004240:	c4b9                	beqz	s1,8000428e <dirlink+0x70>
    80004242:	f44e                	sd	s3,40(sp)
    80004244:	f052                	sd	s4,32(sp)
    80004246:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004248:	fb040a13          	addi	s4,s0,-80
    8000424c:	49c1                	li	s3,16
    8000424e:	874e                	mv	a4,s3
    80004250:	86a6                	mv	a3,s1
    80004252:	8652                	mv	a2,s4
    80004254:	4581                	li	a1,0
    80004256:	854a                	mv	a0,s2
    80004258:	bb1ff0ef          	jal	80003e08 <readi>
    8000425c:	03351163          	bne	a0,s3,8000427e <dirlink+0x60>
    if (de.inum == 0)
    80004260:	fb045783          	lhu	a5,-80(s0)
    80004264:	c39d                	beqz	a5,8000428a <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80004266:	24c1                	addiw	s1,s1,16
    80004268:	04c92783          	lw	a5,76(s2)
    8000426c:	fef4e1e3          	bltu	s1,a5,8000424e <dirlink+0x30>
    80004270:	79a2                	ld	s3,40(sp)
    80004272:	7a02                	ld	s4,32(sp)
    80004274:	a829                	j	8000428e <dirlink+0x70>
    iput(ip);
    80004276:	93bff0ef          	jal	80003bb0 <iput>
    return -1;
    8000427a:	557d                	li	a0,-1
    8000427c:	a83d                	j	800042ba <dirlink+0x9c>
      panic("dirlink read");
    8000427e:	00004517          	auipc	a0,0x4
    80004282:	27250513          	addi	a0,a0,626 # 800084f0 <etext+0x4f0>
    80004286:	daefc0ef          	jal	80000834 <panic>
    8000428a:	79a2                	ld	s3,40(sp)
    8000428c:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    8000428e:	4639                	li	a2,14
    80004290:	85d6                	mv	a1,s5
    80004292:	fb240513          	addi	a0,s0,-78
    80004296:	b61fc0ef          	jal	80000df6 <strncpy>
  de.inum = inum;
    8000429a:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000429e:	4741                	li	a4,16
    800042a0:	86a6                	mv	a3,s1
    800042a2:	fb040613          	addi	a2,s0,-80
    800042a6:	4581                	li	a1,0
    800042a8:	854a                	mv	a0,s2
    800042aa:	c51ff0ef          	jal	80003efa <writei>
    800042ae:	1541                	addi	a0,a0,-16
    800042b0:	00a03533          	snez	a0,a0
    800042b4:	40a0053b          	negw	a0,a0
    800042b8:	74e2                	ld	s1,56(sp)
}
    800042ba:	60a6                	ld	ra,72(sp)
    800042bc:	6406                	ld	s0,64(sp)
    800042be:	7942                	ld	s2,48(sp)
    800042c0:	6ae2                	ld	s5,24(sp)
    800042c2:	6b42                	ld	s6,16(sp)
    800042c4:	6161                	addi	sp,sp,80
    800042c6:	8082                	ret

00000000800042c8 <namei>:

struct inode *
namei(char *path)
{
    800042c8:	1101                	addi	sp,sp,-32
    800042ca:	ec06                	sd	ra,24(sp)
    800042cc:	e822                	sd	s0,16(sp)
    800042ce:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    800042d0:	fe040613          	addi	a2,s0,-32
    800042d4:	4581                	li	a1,0
    800042d6:	dedff0ef          	jal	800040c2 <namex>
}
    800042da:	60e2                	ld	ra,24(sp)
    800042dc:	6442                	ld	s0,16(sp)
    800042de:	6105                	addi	sp,sp,32
    800042e0:	8082                	ret

00000000800042e2 <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    800042e2:	1141                	addi	sp,sp,-16
    800042e4:	e406                	sd	ra,8(sp)
    800042e6:	e022                	sd	s0,0(sp)
    800042e8:	0800                	addi	s0,sp,16
    800042ea:	862e                	mv	a2,a1
  return namex(path, 1, name);
    800042ec:	4585                	li	a1,1
    800042ee:	dd5ff0ef          	jal	800040c2 <namex>
}
    800042f2:	60a2                	ld	ra,8(sp)
    800042f4:	6402                	ld	s0,0(sp)
    800042f6:	0141                	addi	sp,sp,16
    800042f8:	8082                	ret

00000000800042fa <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    800042fa:	1101                	addi	sp,sp,-32
    800042fc:	ec06                	sd	ra,24(sp)
    800042fe:	e822                	sd	s0,16(sp)
    80004300:	e426                	sd	s1,8(sp)
    80004302:	e04a                	sd	s2,0(sp)
    80004304:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80004306:	00020917          	auipc	s2,0x20
    8000430a:	96a90913          	addi	s2,s2,-1686 # 80023c70 <log>
    8000430e:	01892583          	lw	a1,24(s2)
    80004312:	02492503          	lw	a0,36(s2)
    80004316:	880ff0ef          	jal	80003396 <bread>
    8000431a:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    8000431c:	02c92603          	lw	a2,44(s2)
    80004320:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80004322:	00c05f63          	blez	a2,80004340 <write_head+0x46>
    80004326:	00020717          	auipc	a4,0x20
    8000432a:	97a70713          	addi	a4,a4,-1670 # 80023ca0 <log+0x30>
    8000432e:	87aa                	mv	a5,a0
    80004330:	060a                	slli	a2,a2,0x2
    80004332:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80004334:	4314                	lw	a3,0(a4)
    80004336:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80004338:	0711                	addi	a4,a4,4
    8000433a:	0791                	addi	a5,a5,4
    8000433c:	fec79ce3          	bne	a5,a2,80004334 <write_head+0x3a>
  }
  bwrite(buf);
    80004340:	8526                	mv	a0,s1
    80004342:	92aff0ef          	jal	8000346c <bwrite>
  brelse(buf);
    80004346:	8526                	mv	a0,s1
    80004348:	956ff0ef          	jal	8000349e <brelse>
}
    8000434c:	60e2                	ld	ra,24(sp)
    8000434e:	6442                	ld	s0,16(sp)
    80004350:	64a2                	ld	s1,8(sp)
    80004352:	6902                	ld	s2,0(sp)
    80004354:	6105                	addi	sp,sp,32
    80004356:	8082                	ret

0000000080004358 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004358:	00020797          	auipc	a5,0x20
    8000435c:	9447a783          	lw	a5,-1724(a5) # 80023c9c <log+0x2c>
    80004360:	0cf05163          	blez	a5,80004422 <install_trans+0xca>
{
    80004364:	715d                	addi	sp,sp,-80
    80004366:	e486                	sd	ra,72(sp)
    80004368:	e0a2                	sd	s0,64(sp)
    8000436a:	fc26                	sd	s1,56(sp)
    8000436c:	f84a                	sd	s2,48(sp)
    8000436e:	f44e                	sd	s3,40(sp)
    80004370:	f052                	sd	s4,32(sp)
    80004372:	ec56                	sd	s5,24(sp)
    80004374:	e85a                	sd	s6,16(sp)
    80004376:	e45e                	sd	s7,8(sp)
    80004378:	e062                	sd	s8,0(sp)
    8000437a:	0880                	addi	s0,sp,80
    8000437c:	8b2a                	mv	s6,a0
    8000437e:	00020a97          	auipc	s5,0x20
    80004382:	922a8a93          	addi	s5,s5,-1758 # 80023ca0 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004386:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004388:	00004c17          	auipc	s8,0x4
    8000438c:	178c0c13          	addi	s8,s8,376 # 80008500 <etext+0x500>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80004390:	00020a17          	auipc	s4,0x20
    80004394:	8e0a0a13          	addi	s4,s4,-1824 # 80023c70 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80004398:	40000b93          	li	s7,1024
    8000439c:	a025                	j	800043c4 <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    8000439e:	000aa603          	lw	a2,0(s5)
    800043a2:	85ce                	mv	a1,s3
    800043a4:	8562                	mv	a0,s8
    800043a6:	964fc0ef          	jal	8000050a <printk>
    800043aa:	a839                	j	800043c8 <install_trans+0x70>
    brelse(lbuf);
    800043ac:	854a                	mv	a0,s2
    800043ae:	8f0ff0ef          	jal	8000349e <brelse>
    brelse(dbuf);
    800043b2:	8526                	mv	a0,s1
    800043b4:	8eaff0ef          	jal	8000349e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800043b8:	2985                	addiw	s3,s3,1
    800043ba:	0a91                	addi	s5,s5,4
    800043bc:	02ca2783          	lw	a5,44(s4)
    800043c0:	04f9d563          	bge	s3,a5,8000440a <install_trans+0xb2>
    if (recovering) {
    800043c4:	fc0b1de3          	bnez	s6,8000439e <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    800043c8:	018a2583          	lw	a1,24(s4)
    800043cc:	013585bb          	addw	a1,a1,s3
    800043d0:	2585                	addiw	a1,a1,1
    800043d2:	024a2503          	lw	a0,36(s4)
    800043d6:	fc1fe0ef          	jal	80003396 <bread>
    800043da:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    800043dc:	000aa583          	lw	a1,0(s5)
    800043e0:	024a2503          	lw	a0,36(s4)
    800043e4:	fb3fe0ef          	jal	80003396 <bread>
    800043e8:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    800043ea:	865e                	mv	a2,s7
    800043ec:	05890593          	addi	a1,s2,88
    800043f0:	05850513          	addi	a0,a0,88
    800043f4:	955fc0ef          	jal	80000d48 <memmove>
    bwrite(dbuf);                           // write dst to disk
    800043f8:	8526                	mv	a0,s1
    800043fa:	872ff0ef          	jal	8000346c <bwrite>
    if (recovering == 0)
    800043fe:	fa0b17e3          	bnez	s6,800043ac <install_trans+0x54>
      bunpin(dbuf);
    80004402:	8526                	mv	a0,s1
    80004404:	952ff0ef          	jal	80003556 <bunpin>
    80004408:	b755                	j	800043ac <install_trans+0x54>
}
    8000440a:	60a6                	ld	ra,72(sp)
    8000440c:	6406                	ld	s0,64(sp)
    8000440e:	74e2                	ld	s1,56(sp)
    80004410:	7942                	ld	s2,48(sp)
    80004412:	79a2                	ld	s3,40(sp)
    80004414:	7a02                	ld	s4,32(sp)
    80004416:	6ae2                	ld	s5,24(sp)
    80004418:	6b42                	ld	s6,16(sp)
    8000441a:	6ba2                	ld	s7,8(sp)
    8000441c:	6c02                	ld	s8,0(sp)
    8000441e:	6161                	addi	sp,sp,80
    80004420:	8082                	ret
    80004422:	8082                	ret

0000000080004424 <initlog>:
{
    80004424:	7179                	addi	sp,sp,-48
    80004426:	f406                	sd	ra,40(sp)
    80004428:	f022                	sd	s0,32(sp)
    8000442a:	ec26                	sd	s1,24(sp)
    8000442c:	e84a                	sd	s2,16(sp)
    8000442e:	e44e                	sd	s3,8(sp)
    80004430:	1800                	addi	s0,sp,48
    80004432:	84aa                	mv	s1,a0
    80004434:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80004436:	00020917          	auipc	s2,0x20
    8000443a:	83a90913          	addi	s2,s2,-1990 # 80023c70 <log>
    8000443e:	00004597          	auipc	a1,0x4
    80004442:	0e258593          	addi	a1,a1,226 # 80008520 <etext+0x520>
    80004446:	854a                	mv	a0,s2
    80004448:	f60fc0ef          	jal	80000ba8 <initlock>
  log.start = sb->logstart;
    8000444c:	0149a583          	lw	a1,20(s3)
    80004450:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80004454:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80004458:	8526                	mv	a0,s1
    8000445a:	f3dfe0ef          	jal	80003396 <bread>
  log.lh.n = lh->n;
    8000445e:	4d30                	lw	a2,88(a0)
    80004460:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    80004464:	00c05f63          	blez	a2,80004482 <initlog+0x5e>
    80004468:	87aa                	mv	a5,a0
    8000446a:	00020717          	auipc	a4,0x20
    8000446e:	83670713          	addi	a4,a4,-1994 # 80023ca0 <log+0x30>
    80004472:	060a                	slli	a2,a2,0x2
    80004474:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004476:	4ff4                	lw	a3,92(a5)
    80004478:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    8000447a:	0791                	addi	a5,a5,4
    8000447c:	0711                	addi	a4,a4,4
    8000447e:	fec79ce3          	bne	a5,a2,80004476 <initlog+0x52>
  brelse(buf);
    80004482:	81cff0ef          	jal	8000349e <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80004486:	4505                	li	a0,1
    80004488:	ed1ff0ef          	jal	80004358 <install_trans>
  log.lh.n = 0;
    8000448c:	00020797          	auipc	a5,0x20
    80004490:	8007a823          	sw	zero,-2032(a5) # 80023c9c <log+0x2c>
  write_head(); // clear the log
    80004494:	e67ff0ef          	jal	800042fa <write_head>
}
    80004498:	70a2                	ld	ra,40(sp)
    8000449a:	7402                	ld	s0,32(sp)
    8000449c:	64e2                	ld	s1,24(sp)
    8000449e:	6942                	ld	s2,16(sp)
    800044a0:	69a2                	ld	s3,8(sp)
    800044a2:	6145                	addi	sp,sp,48
    800044a4:	8082                	ret

00000000800044a6 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    800044a6:	1101                	addi	sp,sp,-32
    800044a8:	ec06                	sd	ra,24(sp)
    800044aa:	e822                	sd	s0,16(sp)
    800044ac:	e426                	sd	s1,8(sp)
    800044ae:	e04a                	sd	s2,0(sp)
    800044b0:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800044b2:	0001f517          	auipc	a0,0x1f
    800044b6:	7be50513          	addi	a0,a0,1982 # 80023c70 <log>
    800044ba:	f6efc0ef          	jal	80000c28 <acquire>
  while (1) {
    if (log.committing) {
    800044be:	0001f497          	auipc	s1,0x1f
    800044c2:	7b248493          	addi	s1,s1,1970 # 80023c70 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    800044c6:	4979                	li	s2,30
    800044c8:	a821                	j	800044e0 <begin_op+0x3a>
      sleep_prepare(&log);
    800044ca:	8526                	mv	a0,s1
    800044cc:	828fe0ef          	jal	800024f4 <sleep_prepare>
      release(&log.lock);
    800044d0:	8526                	mv	a0,s1
    800044d2:	fdefc0ef          	jal	80000cb0 <release>
      sleep();
    800044d6:	866fe0ef          	jal	8000253c <sleep>
      acquire(&log.lock);
    800044da:	8526                	mv	a0,s1
    800044dc:	f4cfc0ef          	jal	80000c28 <acquire>
    if (log.committing) {
    800044e0:	509c                	lw	a5,32(s1)
    800044e2:	f7e5                	bnez	a5,800044ca <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    800044e4:	4cd8                	lw	a4,28(s1)
    800044e6:	2705                	addiw	a4,a4,1
    800044e8:	0027179b          	slliw	a5,a4,0x2
    800044ec:	9fb9                	addw	a5,a5,a4
    800044ee:	0017979b          	slliw	a5,a5,0x1
    800044f2:	54d4                	lw	a3,44(s1)
    800044f4:	9fb5                	addw	a5,a5,a3
    800044f6:	00f95e63          	bge	s2,a5,80004512 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    800044fa:	8526                	mv	a0,s1
    800044fc:	ff9fd0ef          	jal	800024f4 <sleep_prepare>
      release(&log.lock);
    80004500:	8526                	mv	a0,s1
    80004502:	faefc0ef          	jal	80000cb0 <release>
      sleep();
    80004506:	836fe0ef          	jal	8000253c <sleep>
      acquire(&log.lock);
    8000450a:	8526                	mv	a0,s1
    8000450c:	f1cfc0ef          	jal	80000c28 <acquire>
    80004510:	bfc1                	j	800044e0 <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80004512:	0001f797          	auipc	a5,0x1f
    80004516:	76e7ad23          	sw	a4,1914(a5) # 80023c8c <log+0x1c>
      release(&log.lock);
    8000451a:	0001f517          	auipc	a0,0x1f
    8000451e:	75650513          	addi	a0,a0,1878 # 80023c70 <log>
    80004522:	f8efc0ef          	jal	80000cb0 <release>
      break;
    }
  }
}
    80004526:	60e2                	ld	ra,24(sp)
    80004528:	6442                	ld	s0,16(sp)
    8000452a:	64a2                	ld	s1,8(sp)
    8000452c:	6902                	ld	s2,0(sp)
    8000452e:	6105                	addi	sp,sp,32
    80004530:	8082                	ret

0000000080004532 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80004532:	7139                	addi	sp,sp,-64
    80004534:	fc06                	sd	ra,56(sp)
    80004536:	f822                	sd	s0,48(sp)
    80004538:	f426                	sd	s1,40(sp)
    8000453a:	f04a                	sd	s2,32(sp)
    8000453c:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    8000453e:	0001f497          	auipc	s1,0x1f
    80004542:	73248493          	addi	s1,s1,1842 # 80023c70 <log>
    80004546:	8526                	mv	a0,s1
    80004548:	ee0fc0ef          	jal	80000c28 <acquire>
  log.outstanding -= 1;
    8000454c:	4cdc                	lw	a5,28(s1)
    8000454e:	37fd                	addiw	a5,a5,-1
    80004550:	893e                	mv	s2,a5
    80004552:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    80004554:	509c                	lw	a5,32(s1)
    80004556:	e3b1                	bnez	a5,8000459a <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    80004558:	04091a63          	bnez	s2,800045ac <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    8000455c:	0001f497          	auipc	s1,0x1f
    80004560:	71448493          	addi	s1,s1,1812 # 80023c70 <log>
    80004564:	4785                	li	a5,1
    80004566:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004568:	8526                	mv	a0,s1
    8000456a:	f46fc0ef          	jal	80000cb0 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    8000456e:	54dc                	lw	a5,44(s1)
    80004570:	06f04063          	bgtz	a5,800045d0 <end_op+0x9e>
    acquire(&log.lock);
    80004574:	0001f497          	auipc	s1,0x1f
    80004578:	6fc48493          	addi	s1,s1,1788 # 80023c70 <log>
    8000457c:	8526                	mv	a0,s1
    8000457e:	eaafc0ef          	jal	80000c28 <acquire>
    log.committing = 0;
    80004582:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    80004586:	549c                	lw	a5,40(s1)
    80004588:	2785                	addiw	a5,a5,1
    8000458a:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    8000458c:	8526                	mv	a0,s1
    8000458e:	fe9fd0ef          	jal	80002576 <wakeup>
    release(&log.lock);
    80004592:	8526                	mv	a0,s1
    80004594:	f1cfc0ef          	jal	80000cb0 <release>
}
    80004598:	a035                	j	800045c4 <end_op+0x92>
    8000459a:	ec4e                	sd	s3,24(sp)
    8000459c:	e852                	sd	s4,16(sp)
    8000459e:	e456                	sd	s5,8(sp)
    panic("log.committing");
    800045a0:	00004517          	auipc	a0,0x4
    800045a4:	f8850513          	addi	a0,a0,-120 # 80008528 <etext+0x528>
    800045a8:	a8cfc0ef          	jal	80000834 <panic>
    wakeup(&log);
    800045ac:	0001f517          	auipc	a0,0x1f
    800045b0:	6c450513          	addi	a0,a0,1732 # 80023c70 <log>
    800045b4:	fc3fd0ef          	jal	80002576 <wakeup>
  release(&log.lock);
    800045b8:	0001f517          	auipc	a0,0x1f
    800045bc:	6b850513          	addi	a0,a0,1720 # 80023c70 <log>
    800045c0:	ef0fc0ef          	jal	80000cb0 <release>
}
    800045c4:	70e2                	ld	ra,56(sp)
    800045c6:	7442                	ld	s0,48(sp)
    800045c8:	74a2                	ld	s1,40(sp)
    800045ca:	7902                	ld	s2,32(sp)
    800045cc:	6121                	addi	sp,sp,64
    800045ce:	8082                	ret
    800045d0:	ec4e                	sd	s3,24(sp)
    800045d2:	e852                	sd	s4,16(sp)
    800045d4:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    800045d6:	0001fa97          	auipc	s5,0x1f
    800045da:	6caa8a93          	addi	s5,s5,1738 # 80023ca0 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    800045de:	0001fa17          	auipc	s4,0x1f
    800045e2:	692a0a13          	addi	s4,s4,1682 # 80023c70 <log>
    800045e6:	018a2583          	lw	a1,24(s4)
    800045ea:	012585bb          	addw	a1,a1,s2
    800045ee:	2585                	addiw	a1,a1,1
    800045f0:	024a2503          	lw	a0,36(s4)
    800045f4:	da3fe0ef          	jal	80003396 <bread>
    800045f8:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800045fa:	000aa583          	lw	a1,0(s5)
    800045fe:	024a2503          	lw	a0,36(s4)
    80004602:	d95fe0ef          	jal	80003396 <bread>
    80004606:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004608:	40000613          	li	a2,1024
    8000460c:	05850593          	addi	a1,a0,88
    80004610:	05848513          	addi	a0,s1,88
    80004614:	f34fc0ef          	jal	80000d48 <memmove>
    bwrite(to); // write the log
    80004618:	8526                	mv	a0,s1
    8000461a:	e53fe0ef          	jal	8000346c <bwrite>
    brelse(from);
    8000461e:	854e                	mv	a0,s3
    80004620:	e7ffe0ef          	jal	8000349e <brelse>
    brelse(to);
    80004624:	8526                	mv	a0,s1
    80004626:	e79fe0ef          	jal	8000349e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000462a:	2905                	addiw	s2,s2,1
    8000462c:	0a91                	addi	s5,s5,4
    8000462e:	02ca2783          	lw	a5,44(s4)
    80004632:	faf94ae3          	blt	s2,a5,800045e6 <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    80004636:	cc5ff0ef          	jal	800042fa <write_head>
    install_trans(0); // Now install writes to home locations
    8000463a:	4501                	li	a0,0
    8000463c:	d1dff0ef          	jal	80004358 <install_trans>
    log.lh.n = 0;
    80004640:	0001f797          	auipc	a5,0x1f
    80004644:	6407ae23          	sw	zero,1628(a5) # 80023c9c <log+0x2c>
    write_head(); // Erase the transaction from the log
    80004648:	cb3ff0ef          	jal	800042fa <write_head>
    8000464c:	69e2                	ld	s3,24(sp)
    8000464e:	6a42                	ld	s4,16(sp)
    80004650:	6aa2                	ld	s5,8(sp)
    80004652:	b70d                	j	80004574 <end_op+0x42>

0000000080004654 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004654:	1101                	addi	sp,sp,-32
    80004656:	ec06                	sd	ra,24(sp)
    80004658:	e822                	sd	s0,16(sp)
    8000465a:	e426                	sd	s1,8(sp)
    8000465c:	1000                	addi	s0,sp,32
    8000465e:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004660:	0001f517          	auipc	a0,0x1f
    80004664:	61050513          	addi	a0,a0,1552 # 80023c70 <log>
    80004668:	dc0fc0ef          	jal	80000c28 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    8000466c:	0001f617          	auipc	a2,0x1f
    80004670:	63062603          	lw	a2,1584(a2) # 80023c9c <log+0x2c>
    80004674:	47f5                	li	a5,29
    80004676:	04c7cd63          	blt	a5,a2,800046d0 <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    8000467a:	0001f797          	auipc	a5,0x1f
    8000467e:	6127a783          	lw	a5,1554(a5) # 80023c8c <log+0x1c>
    80004682:	04f05d63          	blez	a5,800046dc <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004686:	4781                	li	a5,0
    80004688:	06c05063          	blez	a2,800046e8 <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    8000468c:	44cc                	lw	a1,12(s1)
    8000468e:	0001f717          	auipc	a4,0x1f
    80004692:	61270713          	addi	a4,a4,1554 # 80023ca0 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80004696:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    80004698:	4314                	lw	a3,0(a4)
    8000469a:	04b68763          	beq	a3,a1,800046e8 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    8000469e:	2785                	addiw	a5,a5,1
    800046a0:	0711                	addi	a4,a4,4
    800046a2:	fef61be3          	bne	a2,a5,80004698 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    800046a6:	060a                	slli	a2,a2,0x2
    800046a8:	02060613          	addi	a2,a2,32
    800046ac:	0001f797          	auipc	a5,0x1f
    800046b0:	5c478793          	addi	a5,a5,1476 # 80023c70 <log>
    800046b4:	97b2                	add	a5,a5,a2
    800046b6:	44d8                	lw	a4,12(s1)
    800046b8:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    800046ba:	8526                	mv	a0,s1
    800046bc:	e67fe0ef          	jal	80003522 <bpin>
    log.lh.n++;
    800046c0:	0001f717          	auipc	a4,0x1f
    800046c4:	5b070713          	addi	a4,a4,1456 # 80023c70 <log>
    800046c8:	575c                	lw	a5,44(a4)
    800046ca:	2785                	addiw	a5,a5,1
    800046cc:	d75c                	sw	a5,44(a4)
    800046ce:	a815                	j	80004702 <log_write+0xae>
    panic("too big a transaction");
    800046d0:	00004517          	auipc	a0,0x4
    800046d4:	e6850513          	addi	a0,a0,-408 # 80008538 <etext+0x538>
    800046d8:	95cfc0ef          	jal	80000834 <panic>
    panic("log_write outside of trans");
    800046dc:	00004517          	auipc	a0,0x4
    800046e0:	e7450513          	addi	a0,a0,-396 # 80008550 <etext+0x550>
    800046e4:	950fc0ef          	jal	80000834 <panic>
  log.lh.block[i] = b->blockno;
    800046e8:	00279693          	slli	a3,a5,0x2
    800046ec:	02068693          	addi	a3,a3,32
    800046f0:	0001f717          	auipc	a4,0x1f
    800046f4:	58070713          	addi	a4,a4,1408 # 80023c70 <log>
    800046f8:	9736                	add	a4,a4,a3
    800046fa:	44d4                	lw	a3,12(s1)
    800046fc:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    800046fe:	faf60ee3          	beq	a2,a5,800046ba <log_write+0x66>
  }
  release(&log.lock);
    80004702:	0001f517          	auipc	a0,0x1f
    80004706:	56e50513          	addi	a0,a0,1390 # 80023c70 <log>
    8000470a:	da6fc0ef          	jal	80000cb0 <release>
}
    8000470e:	60e2                	ld	ra,24(sp)
    80004710:	6442                	ld	s0,16(sp)
    80004712:	64a2                	ld	s1,8(sp)
    80004714:	6105                	addi	sp,sp,32
    80004716:	8082                	ret

0000000080004718 <sys_sync>:

uint64
sys_sync(void)
{
    80004718:	1101                	addi	sp,sp,-32
    8000471a:	ec06                	sd	ra,24(sp)
    8000471c:	e822                	sd	s0,16(sp)
    8000471e:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004720:	0001f517          	auipc	a0,0x1f
    80004724:	55050513          	addi	a0,a0,1360 # 80023c70 <log>
    80004728:	d00fc0ef          	jal	80000c28 <acquire>
  if (log.committing || log.outstanding > 0) {
    8000472c:	0001f797          	auipc	a5,0x1f
    80004730:	5647a783          	lw	a5,1380(a5) # 80023c90 <log+0x20>
    80004734:	e799                	bnez	a5,80004742 <sys_sync+0x2a>
    80004736:	0001f797          	auipc	a5,0x1f
    8000473a:	5567a783          	lw	a5,1366(a5) # 80023c8c <log+0x1c>
    8000473e:	02f05c63          	blez	a5,80004776 <sys_sync+0x5e>
    80004742:	e426                	sd	s1,8(sp)
    80004744:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80004746:	0001f917          	auipc	s2,0x1f
    8000474a:	55292903          	lw	s2,1362(s2) # 80023c98 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    8000474e:	0001f497          	auipc	s1,0x1f
    80004752:	52248493          	addi	s1,s1,1314 # 80023c70 <log>
    80004756:	8526                	mv	a0,s1
    80004758:	d9dfd0ef          	jal	800024f4 <sleep_prepare>
      release(&log.lock);
    8000475c:	8526                	mv	a0,s1
    8000475e:	d52fc0ef          	jal	80000cb0 <release>
      sleep();
    80004762:	ddbfd0ef          	jal	8000253c <sleep>
      acquire(&log.lock);
    80004766:	8526                	mv	a0,s1
    80004768:	cc0fc0ef          	jal	80000c28 <acquire>
    while (log.ncommit < n) {
    8000476c:	549c                	lw	a5,40(s1)
    8000476e:	fef954e3          	bge	s2,a5,80004756 <sys_sync+0x3e>
    80004772:	64a2                	ld	s1,8(sp)
    80004774:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    80004776:	0001f517          	auipc	a0,0x1f
    8000477a:	4fa50513          	addi	a0,a0,1274 # 80023c70 <log>
    8000477e:	d32fc0ef          	jal	80000cb0 <release>
  return 0;
}
    80004782:	4501                	li	a0,0
    80004784:	60e2                	ld	ra,24(sp)
    80004786:	6442                	ld	s0,16(sp)
    80004788:	6105                	addi	sp,sp,32
    8000478a:	8082                	ret

000000008000478c <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    8000478c:	1101                	addi	sp,sp,-32
    8000478e:	ec06                	sd	ra,24(sp)
    80004790:	e822                	sd	s0,16(sp)
    80004792:	e426                	sd	s1,8(sp)
    80004794:	e04a                	sd	s2,0(sp)
    80004796:	1000                	addi	s0,sp,32
    80004798:	84aa                	mv	s1,a0
    8000479a:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    8000479c:	00004597          	auipc	a1,0x4
    800047a0:	dd458593          	addi	a1,a1,-556 # 80008570 <etext+0x570>
    800047a4:	0521                	addi	a0,a0,8
    800047a6:	c02fc0ef          	jal	80000ba8 <initlock>
  lk->name = name;
    800047aa:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    800047ae:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800047b2:	0204a423          	sw	zero,40(s1)
}
    800047b6:	60e2                	ld	ra,24(sp)
    800047b8:	6442                	ld	s0,16(sp)
    800047ba:	64a2                	ld	s1,8(sp)
    800047bc:	6902                	ld	s2,0(sp)
    800047be:	6105                	addi	sp,sp,32
    800047c0:	8082                	ret

00000000800047c2 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    800047c2:	1101                	addi	sp,sp,-32
    800047c4:	ec06                	sd	ra,24(sp)
    800047c6:	e822                	sd	s0,16(sp)
    800047c8:	e426                	sd	s1,8(sp)
    800047ca:	e04a                	sd	s2,0(sp)
    800047cc:	1000                	addi	s0,sp,32
    800047ce:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800047d0:	00850913          	addi	s2,a0,8
    800047d4:	854a                	mv	a0,s2
    800047d6:	c52fc0ef          	jal	80000c28 <acquire>
  while (lk->locked) {
    800047da:	409c                	lw	a5,0(s1)
    800047dc:	cf91                	beqz	a5,800047f8 <acquiresleep+0x36>
    sleep_prepare(lk);
    800047de:	8526                	mv	a0,s1
    800047e0:	d15fd0ef          	jal	800024f4 <sleep_prepare>
    release(&lk->lk);
    800047e4:	854a                	mv	a0,s2
    800047e6:	ccafc0ef          	jal	80000cb0 <release>
    sleep();
    800047ea:	d53fd0ef          	jal	8000253c <sleep>
    acquire(&lk->lk);
    800047ee:	854a                	mv	a0,s2
    800047f0:	c38fc0ef          	jal	80000c28 <acquire>
  while (lk->locked) {
    800047f4:	409c                	lw	a5,0(s1)
    800047f6:	f7e5                	bnez	a5,800047de <acquiresleep+0x1c>
  }
  lk->locked = 1;
    800047f8:	4785                	li	a5,1
    800047fa:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800047fc:	9b8fd0ef          	jal	800019b4 <myproc>
    80004800:	453c                	lw	a5,72(a0)
    80004802:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004804:	854a                	mv	a0,s2
    80004806:	caafc0ef          	jal	80000cb0 <release>
}
    8000480a:	60e2                	ld	ra,24(sp)
    8000480c:	6442                	ld	s0,16(sp)
    8000480e:	64a2                	ld	s1,8(sp)
    80004810:	6902                	ld	s2,0(sp)
    80004812:	6105                	addi	sp,sp,32
    80004814:	8082                	ret

0000000080004816 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004816:	1101                	addi	sp,sp,-32
    80004818:	ec06                	sd	ra,24(sp)
    8000481a:	e822                	sd	s0,16(sp)
    8000481c:	e426                	sd	s1,8(sp)
    8000481e:	e04a                	sd	s2,0(sp)
    80004820:	1000                	addi	s0,sp,32
    80004822:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004824:	00850913          	addi	s2,a0,8
    80004828:	854a                	mv	a0,s2
    8000482a:	bfefc0ef          	jal	80000c28 <acquire>
  lk->locked = 0;
    8000482e:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004832:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004836:	8526                	mv	a0,s1
    80004838:	d3ffd0ef          	jal	80002576 <wakeup>
  release(&lk->lk);
    8000483c:	854a                	mv	a0,s2
    8000483e:	c72fc0ef          	jal	80000cb0 <release>
}
    80004842:	60e2                	ld	ra,24(sp)
    80004844:	6442                	ld	s0,16(sp)
    80004846:	64a2                	ld	s1,8(sp)
    80004848:	6902                	ld	s2,0(sp)
    8000484a:	6105                	addi	sp,sp,32
    8000484c:	8082                	ret

000000008000484e <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000484e:	7179                	addi	sp,sp,-48
    80004850:	f406                	sd	ra,40(sp)
    80004852:	f022                	sd	s0,32(sp)
    80004854:	ec26                	sd	s1,24(sp)
    80004856:	e84a                	sd	s2,16(sp)
    80004858:	1800                	addi	s0,sp,48
    8000485a:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    8000485c:	00850913          	addi	s2,a0,8
    80004860:	854a                	mv	a0,s2
    80004862:	bc6fc0ef          	jal	80000c28 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004866:	409c                	lw	a5,0(s1)
    80004868:	ef81                	bnez	a5,80004880 <holdingsleep+0x32>
    8000486a:	4481                	li	s1,0
  release(&lk->lk);
    8000486c:	854a                	mv	a0,s2
    8000486e:	c42fc0ef          	jal	80000cb0 <release>
  return r;
}
    80004872:	8526                	mv	a0,s1
    80004874:	70a2                	ld	ra,40(sp)
    80004876:	7402                	ld	s0,32(sp)
    80004878:	64e2                	ld	s1,24(sp)
    8000487a:	6942                	ld	s2,16(sp)
    8000487c:	6145                	addi	sp,sp,48
    8000487e:	8082                	ret
    80004880:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004882:	0284a983          	lw	s3,40(s1)
    80004886:	92efd0ef          	jal	800019b4 <myproc>
    8000488a:	4524                	lw	s1,72(a0)
    8000488c:	413484b3          	sub	s1,s1,s3
    80004890:	0014b493          	seqz	s1,s1
    80004894:	69a2                	ld	s3,8(sp)
    80004896:	bfd9                	j	8000486c <holdingsleep+0x1e>

0000000080004898 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004898:	1141                	addi	sp,sp,-16
    8000489a:	e406                	sd	ra,8(sp)
    8000489c:	e022                	sd	s0,0(sp)
    8000489e:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800048a0:	00004597          	auipc	a1,0x4
    800048a4:	ce058593          	addi	a1,a1,-800 # 80008580 <etext+0x580>
    800048a8:	0001f517          	auipc	a0,0x1f
    800048ac:	51050513          	addi	a0,a0,1296 # 80023db8 <ftable>
    800048b0:	af8fc0ef          	jal	80000ba8 <initlock>
}
    800048b4:	60a2                	ld	ra,8(sp)
    800048b6:	6402                	ld	s0,0(sp)
    800048b8:	0141                	addi	sp,sp,16
    800048ba:	8082                	ret

00000000800048bc <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    800048bc:	1101                	addi	sp,sp,-32
    800048be:	ec06                	sd	ra,24(sp)
    800048c0:	e822                	sd	s0,16(sp)
    800048c2:	e426                	sd	s1,8(sp)
    800048c4:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800048c6:	0001f517          	auipc	a0,0x1f
    800048ca:	4f250513          	addi	a0,a0,1266 # 80023db8 <ftable>
    800048ce:	b5afc0ef          	jal	80000c28 <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800048d2:	0001f497          	auipc	s1,0x1f
    800048d6:	4fe48493          	addi	s1,s1,1278 # 80023dd0 <ftable+0x18>
    800048da:	00020717          	auipc	a4,0x20
    800048de:	49670713          	addi	a4,a4,1174 # 80024d70 <disk>
    if (f->ref == 0) {
    800048e2:	40dc                	lw	a5,4(s1)
    800048e4:	cf89                	beqz	a5,800048fe <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800048e6:	02848493          	addi	s1,s1,40
    800048ea:	fee49ce3          	bne	s1,a4,800048e2 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800048ee:	0001f517          	auipc	a0,0x1f
    800048f2:	4ca50513          	addi	a0,a0,1226 # 80023db8 <ftable>
    800048f6:	bbafc0ef          	jal	80000cb0 <release>
  return 0;
    800048fa:	4481                	li	s1,0
    800048fc:	a809                	j	8000490e <filealloc+0x52>
      f->ref = 1;
    800048fe:	4785                	li	a5,1
    80004900:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004902:	0001f517          	auipc	a0,0x1f
    80004906:	4b650513          	addi	a0,a0,1206 # 80023db8 <ftable>
    8000490a:	ba6fc0ef          	jal	80000cb0 <release>
}
    8000490e:	8526                	mv	a0,s1
    80004910:	60e2                	ld	ra,24(sp)
    80004912:	6442                	ld	s0,16(sp)
    80004914:	64a2                	ld	s1,8(sp)
    80004916:	6105                	addi	sp,sp,32
    80004918:	8082                	ret

000000008000491a <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    8000491a:	1101                	addi	sp,sp,-32
    8000491c:	ec06                	sd	ra,24(sp)
    8000491e:	e822                	sd	s0,16(sp)
    80004920:	e426                	sd	s1,8(sp)
    80004922:	1000                	addi	s0,sp,32
    80004924:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004926:	0001f517          	auipc	a0,0x1f
    8000492a:	49250513          	addi	a0,a0,1170 # 80023db8 <ftable>
    8000492e:	afafc0ef          	jal	80000c28 <acquire>
  if (f->ref < 1)
    80004932:	40dc                	lw	a5,4(s1)
    80004934:	02f05063          	blez	a5,80004954 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80004938:	2785                	addiw	a5,a5,1
    8000493a:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    8000493c:	0001f517          	auipc	a0,0x1f
    80004940:	47c50513          	addi	a0,a0,1148 # 80023db8 <ftable>
    80004944:	b6cfc0ef          	jal	80000cb0 <release>
  return f;
}
    80004948:	8526                	mv	a0,s1
    8000494a:	60e2                	ld	ra,24(sp)
    8000494c:	6442                	ld	s0,16(sp)
    8000494e:	64a2                	ld	s1,8(sp)
    80004950:	6105                	addi	sp,sp,32
    80004952:	8082                	ret
    panic("filedup");
    80004954:	00004517          	auipc	a0,0x4
    80004958:	c3450513          	addi	a0,a0,-972 # 80008588 <etext+0x588>
    8000495c:	ed9fb0ef          	jal	80000834 <panic>

0000000080004960 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004960:	7139                	addi	sp,sp,-64
    80004962:	fc06                	sd	ra,56(sp)
    80004964:	f822                	sd	s0,48(sp)
    80004966:	f426                	sd	s1,40(sp)
    80004968:	0080                	addi	s0,sp,64
    8000496a:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    8000496c:	0001f517          	auipc	a0,0x1f
    80004970:	44c50513          	addi	a0,a0,1100 # 80023db8 <ftable>
    80004974:	ab4fc0ef          	jal	80000c28 <acquire>
  if (f->ref < 1)
    80004978:	40dc                	lw	a5,4(s1)
    8000497a:	04f05a63          	blez	a5,800049ce <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    8000497e:	37fd                	addiw	a5,a5,-1
    80004980:	c0dc                	sw	a5,4(s1)
    80004982:	06f04063          	bgtz	a5,800049e2 <fileclose+0x82>
    80004986:	f04a                	sd	s2,32(sp)
    80004988:	ec4e                	sd	s3,24(sp)
    8000498a:	e852                	sd	s4,16(sp)
    8000498c:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000498e:	0004a903          	lw	s2,0(s1)
    80004992:	0094c783          	lbu	a5,9(s1)
    80004996:	89be                	mv	s3,a5
    80004998:	689c                	ld	a5,16(s1)
    8000499a:	8a3e                	mv	s4,a5
    8000499c:	6c9c                	ld	a5,24(s1)
    8000499e:	8abe                	mv	s5,a5
  f->ref = 0;
    800049a0:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800049a4:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800049a8:	0001f517          	auipc	a0,0x1f
    800049ac:	41050513          	addi	a0,a0,1040 # 80023db8 <ftable>
    800049b0:	b00fc0ef          	jal	80000cb0 <release>

  if (ff.type == FD_PIPE) {
    800049b4:	4785                	li	a5,1
    800049b6:	04f90163          	beq	s2,a5,800049f8 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    800049ba:	ffe9079b          	addiw	a5,s2,-2
    800049be:	4705                	li	a4,1
    800049c0:	04f77563          	bgeu	a4,a5,80004a0a <fileclose+0xaa>
    800049c4:	7902                	ld	s2,32(sp)
    800049c6:	69e2                	ld	s3,24(sp)
    800049c8:	6a42                	ld	s4,16(sp)
    800049ca:	6aa2                	ld	s5,8(sp)
    800049cc:	a00d                	j	800049ee <fileclose+0x8e>
    800049ce:	f04a                	sd	s2,32(sp)
    800049d0:	ec4e                	sd	s3,24(sp)
    800049d2:	e852                	sd	s4,16(sp)
    800049d4:	e456                	sd	s5,8(sp)
    panic("fileclose");
    800049d6:	00004517          	auipc	a0,0x4
    800049da:	bba50513          	addi	a0,a0,-1094 # 80008590 <etext+0x590>
    800049de:	e57fb0ef          	jal	80000834 <panic>
    release(&ftable.lock);
    800049e2:	0001f517          	auipc	a0,0x1f
    800049e6:	3d650513          	addi	a0,a0,982 # 80023db8 <ftable>
    800049ea:	ac6fc0ef          	jal	80000cb0 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800049ee:	70e2                	ld	ra,56(sp)
    800049f0:	7442                	ld	s0,48(sp)
    800049f2:	74a2                	ld	s1,40(sp)
    800049f4:	6121                	addi	sp,sp,64
    800049f6:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800049f8:	85ce                	mv	a1,s3
    800049fa:	8552                	mv	a0,s4
    800049fc:	36a000ef          	jal	80004d66 <pipeclose>
    80004a00:	7902                	ld	s2,32(sp)
    80004a02:	69e2                	ld	s3,24(sp)
    80004a04:	6a42                	ld	s4,16(sp)
    80004a06:	6aa2                	ld	s5,8(sp)
    80004a08:	b7dd                	j	800049ee <fileclose+0x8e>
    begin_op();
    80004a0a:	a9dff0ef          	jal	800044a6 <begin_op>
    iput(ff.ip);
    80004a0e:	8556                	mv	a0,s5
    80004a10:	9a0ff0ef          	jal	80003bb0 <iput>
    end_op();
    80004a14:	b1fff0ef          	jal	80004532 <end_op>
    80004a18:	7902                	ld	s2,32(sp)
    80004a1a:	69e2                	ld	s3,24(sp)
    80004a1c:	6a42                	ld	s4,16(sp)
    80004a1e:	6aa2                	ld	s5,8(sp)
    80004a20:	b7f9                	j	800049ee <fileclose+0x8e>

0000000080004a22 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004a22:	715d                	addi	sp,sp,-80
    80004a24:	e486                	sd	ra,72(sp)
    80004a26:	e0a2                	sd	s0,64(sp)
    80004a28:	fc26                	sd	s1,56(sp)
    80004a2a:	f052                	sd	s4,32(sp)
    80004a2c:	0880                	addi	s0,sp,80
    80004a2e:	84aa                	mv	s1,a0
    80004a30:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    80004a32:	f83fc0ef          	jal	800019b4 <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    80004a36:	409c                	lw	a5,0(s1)
    80004a38:	37f9                	addiw	a5,a5,-2
    80004a3a:	4705                	li	a4,1
    80004a3c:	04f76963          	bltu	a4,a5,80004a8e <filestat+0x6c>
    80004a40:	f84a                	sd	s2,48(sp)
    80004a42:	f44e                	sd	s3,40(sp)
    80004a44:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    80004a46:	fb840993          	addi	s3,s0,-72
    80004a4a:	4661                	li	a2,24
    80004a4c:	4581                	li	a1,0
    80004a4e:	854e                	mv	a0,s3
    80004a50:	a98fc0ef          	jal	80000ce8 <memset>
    ilock(f->ip);
    80004a54:	6c88                	ld	a0,24(s1)
    80004a56:	fd9fe0ef          	jal	80003a2e <ilock>
    stati(f->ip, &st);
    80004a5a:	85ce                	mv	a1,s3
    80004a5c:	6c88                	ld	a0,24(s1)
    80004a5e:	b7cff0ef          	jal	80003dda <stati>
    iunlock(f->ip);
    80004a62:	6c88                	ld	a0,24(s1)
    80004a64:	878ff0ef          	jal	80003adc <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004a68:	4761                	li	a4,24
    80004a6a:	86ce                	mv	a3,s3
    80004a6c:	8652                	mv	a2,s4
    80004a6e:	06093583          	ld	a1,96(s2)
    80004a72:	06893503          	ld	a0,104(s2)
    80004a76:	b0dfc0ef          	jal	80001582 <copyout>
    80004a7a:	41f5551b          	sraiw	a0,a0,0x1f
    80004a7e:	7942                	ld	s2,48(sp)
    80004a80:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004a82:	60a6                	ld	ra,72(sp)
    80004a84:	6406                	ld	s0,64(sp)
    80004a86:	74e2                	ld	s1,56(sp)
    80004a88:	7a02                	ld	s4,32(sp)
    80004a8a:	6161                	addi	sp,sp,80
    80004a8c:	8082                	ret
  return -1;
    80004a8e:	557d                	li	a0,-1
    80004a90:	bfcd                	j	80004a82 <filestat+0x60>

0000000080004a92 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004a92:	7179                	addi	sp,sp,-48
    80004a94:	f406                	sd	ra,40(sp)
    80004a96:	f022                	sd	s0,32(sp)
    80004a98:	e84a                	sd	s2,16(sp)
    80004a9a:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    80004a9c:	00854783          	lbu	a5,8(a0)
    80004aa0:	c3dd                	beqz	a5,80004b46 <fileread+0xb4>
    80004aa2:	ec26                	sd	s1,24(sp)
    80004aa4:	e44e                	sd	s3,8(sp)
    80004aa6:	84aa                	mv	s1,a0
    80004aa8:	892e                	mv	s2,a1
    80004aaa:	89b2                	mv	s3,a2
    80004aac:	01f6579b          	srliw	a5,a2,0x1f
    80004ab0:	ebc9                	bnez	a5,80004b42 <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    80004ab2:	411c                	lw	a5,0(a0)
    80004ab4:	4705                	li	a4,1
    80004ab6:	04e78363          	beq	a5,a4,80004afc <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004aba:	470d                	li	a4,3
    80004abc:	04e78763          	beq	a5,a4,80004b0a <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004ac0:	4709                	li	a4,2
    80004ac2:	06e79a63          	bne	a5,a4,80004b36 <fileread+0xa4>
    ilock(f->ip);
    80004ac6:	6d08                	ld	a0,24(a0)
    80004ac8:	f67fe0ef          	jal	80003a2e <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004acc:	874e                	mv	a4,s3
    80004ace:	5094                	lw	a3,32(s1)
    80004ad0:	864a                	mv	a2,s2
    80004ad2:	4585                	li	a1,1
    80004ad4:	6c88                	ld	a0,24(s1)
    80004ad6:	b32ff0ef          	jal	80003e08 <readi>
    80004ada:	892a                	mv	s2,a0
    80004adc:	00a05563          	blez	a0,80004ae6 <fileread+0x54>
      f->off += r;
    80004ae0:	509c                	lw	a5,32(s1)
    80004ae2:	9fa9                	addw	a5,a5,a0
    80004ae4:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004ae6:	6c88                	ld	a0,24(s1)
    80004ae8:	ff5fe0ef          	jal	80003adc <iunlock>
    80004aec:	64e2                	ld	s1,24(sp)
    80004aee:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004af0:	854a                	mv	a0,s2
    80004af2:	70a2                	ld	ra,40(sp)
    80004af4:	7402                	ld	s0,32(sp)
    80004af6:	6942                	ld	s2,16(sp)
    80004af8:	6145                	addi	sp,sp,48
    80004afa:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004afc:	6908                	ld	a0,16(a0)
    80004afe:	3e2000ef          	jal	80004ee0 <piperead>
    80004b02:	892a                	mv	s2,a0
    80004b04:	64e2                	ld	s1,24(sp)
    80004b06:	69a2                	ld	s3,8(sp)
    80004b08:	b7e5                	j	80004af0 <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004b0a:	02451783          	lh	a5,36(a0)
    80004b0e:	03079693          	slli	a3,a5,0x30
    80004b12:	92c1                	srli	a3,a3,0x30
    80004b14:	4725                	li	a4,9
    80004b16:	02d76b63          	bltu	a4,a3,80004b4c <fileread+0xba>
    80004b1a:	0792                	slli	a5,a5,0x4
    80004b1c:	0001f717          	auipc	a4,0x1f
    80004b20:	1fc70713          	addi	a4,a4,508 # 80023d18 <devsw>
    80004b24:	97ba                	add	a5,a5,a4
    80004b26:	639c                	ld	a5,0(a5)
    80004b28:	c79d                	beqz	a5,80004b56 <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    80004b2a:	4505                	li	a0,1
    80004b2c:	9782                	jalr	a5
    80004b2e:	892a                	mv	s2,a0
    80004b30:	64e2                	ld	s1,24(sp)
    80004b32:	69a2                	ld	s3,8(sp)
    80004b34:	bf75                	j	80004af0 <fileread+0x5e>
    panic("fileread");
    80004b36:	00004517          	auipc	a0,0x4
    80004b3a:	a6a50513          	addi	a0,a0,-1430 # 800085a0 <etext+0x5a0>
    80004b3e:	cf7fb0ef          	jal	80000834 <panic>
    80004b42:	64e2                	ld	s1,24(sp)
    80004b44:	69a2                	ld	s3,8(sp)
    return -1;
    80004b46:	57fd                	li	a5,-1
    80004b48:	893e                	mv	s2,a5
    80004b4a:	b75d                	j	80004af0 <fileread+0x5e>
      return -1;
    80004b4c:	57fd                	li	a5,-1
    80004b4e:	893e                	mv	s2,a5
    80004b50:	64e2                	ld	s1,24(sp)
    80004b52:	69a2                	ld	s3,8(sp)
    80004b54:	bf71                	j	80004af0 <fileread+0x5e>
    80004b56:	57fd                	li	a5,-1
    80004b58:	893e                	mv	s2,a5
    80004b5a:	64e2                	ld	s1,24(sp)
    80004b5c:	69a2                	ld	s3,8(sp)
    80004b5e:	bf49                	j	80004af0 <fileread+0x5e>

0000000080004b60 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    80004b60:	00954783          	lbu	a5,9(a0)
    80004b64:	12078b63          	beqz	a5,80004c9a <filewrite+0x13a>
{
    80004b68:	711d                	addi	sp,sp,-96
    80004b6a:	ec86                	sd	ra,88(sp)
    80004b6c:	e8a2                	sd	s0,80(sp)
    80004b6e:	e0ca                	sd	s2,64(sp)
    80004b70:	f456                	sd	s5,40(sp)
    80004b72:	f05a                	sd	s6,32(sp)
    80004b74:	1080                	addi	s0,sp,96
    80004b76:	892a                	mv	s2,a0
    80004b78:	8b2e                	mv	s6,a1
    80004b7a:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    80004b7c:	01f6579b          	srliw	a5,a2,0x1f
    80004b80:	0e079d63          	bnez	a5,80004c7a <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    80004b84:	411c                	lw	a5,0(a0)
    80004b86:	4705                	li	a4,1
    80004b88:	02e78a63          	beq	a5,a4,80004bbc <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80004b8c:	470d                	li	a4,3
    80004b8e:	02e78b63          	beq	a5,a4,80004bc4 <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    80004b92:	4709                	li	a4,2
    80004b94:	0ce79763          	bne	a5,a4,80004c62 <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    80004b98:	0ec05763          	blez	a2,80004c86 <filewrite+0x126>
    80004b9c:	e4a6                	sd	s1,72(sp)
    80004b9e:	fc4e                	sd	s3,56(sp)
    80004ba0:	f852                	sd	s4,48(sp)
    80004ba2:	ec5e                	sd	s7,24(sp)
    80004ba4:	e862                	sd	s8,16(sp)
    80004ba6:	e466                	sd	s9,8(sp)
    int i = 0;
    80004ba8:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    80004baa:	6b85                	lui	s7,0x1
    80004bac:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004bb0:	6785                	lui	a5,0x1
    80004bb2:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004bb6:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004bb8:	4c05                	li	s8,1
    80004bba:	a8ad                	j	80004c34 <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    80004bbc:	6908                	ld	a0,16(a0)
    80004bbe:	206000ef          	jal	80004dc4 <pipewrite>
    80004bc2:	a849                	j	80004c54 <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004bc4:	02451783          	lh	a5,36(a0)
    80004bc8:	03079693          	slli	a3,a5,0x30
    80004bcc:	92c1                	srli	a3,a3,0x30
    80004bce:	4725                	li	a4,9
    80004bd0:	0ad76763          	bltu	a4,a3,80004c7e <filewrite+0x11e>
    80004bd4:	0792                	slli	a5,a5,0x4
    80004bd6:	0001f717          	auipc	a4,0x1f
    80004bda:	14270713          	addi	a4,a4,322 # 80023d18 <devsw>
    80004bde:	97ba                	add	a5,a5,a4
    80004be0:	679c                	ld	a5,8(a5)
    80004be2:	c3c5                	beqz	a5,80004c82 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004be4:	4505                	li	a0,1
    80004be6:	9782                	jalr	a5
    80004be8:	a0b5                	j	80004c54 <filewrite+0xf4>
      if (n1 > max)
    80004bea:	2981                	sext.w	s3,s3
      begin_op();
    80004bec:	8bbff0ef          	jal	800044a6 <begin_op>
      ilock(f->ip);
    80004bf0:	01893503          	ld	a0,24(s2)
    80004bf4:	e3bfe0ef          	jal	80003a2e <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004bf8:	874e                	mv	a4,s3
    80004bfa:	02092683          	lw	a3,32(s2)
    80004bfe:	016a0633          	add	a2,s4,s6
    80004c02:	85e2                	mv	a1,s8
    80004c04:	01893503          	ld	a0,24(s2)
    80004c08:	af2ff0ef          	jal	80003efa <writei>
    80004c0c:	84aa                	mv	s1,a0
    80004c0e:	00a05763          	blez	a0,80004c1c <filewrite+0xbc>
        f->off += r;
    80004c12:	02092783          	lw	a5,32(s2)
    80004c16:	9fa9                	addw	a5,a5,a0
    80004c18:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004c1c:	01893503          	ld	a0,24(s2)
    80004c20:	ebdfe0ef          	jal	80003adc <iunlock>
      end_op();
    80004c24:	90fff0ef          	jal	80004532 <end_op>

      if (r != n1) {
    80004c28:	00999d63          	bne	s3,s1,80004c42 <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    80004c2c:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    80004c30:	015a5963          	bge	s4,s5,80004c42 <filewrite+0xe2>
      int n1 = n - i;
    80004c34:	414a87bb          	subw	a5,s5,s4
    80004c38:	89be                	mv	s3,a5
      if (n1 > max)
    80004c3a:	fafbd8e3          	bge	s7,a5,80004bea <filewrite+0x8a>
    80004c3e:	89e6                	mv	s3,s9
    80004c40:	b76d                	j	80004bea <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    80004c42:	054a9463          	bne	s5,s4,80004c8a <filewrite+0x12a>
    80004c46:	8556                	mv	a0,s5
    80004c48:	64a6                	ld	s1,72(sp)
    80004c4a:	79e2                	ld	s3,56(sp)
    80004c4c:	7a42                	ld	s4,48(sp)
    80004c4e:	6be2                	ld	s7,24(sp)
    80004c50:	6c42                	ld	s8,16(sp)
    80004c52:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004c54:	60e6                	ld	ra,88(sp)
    80004c56:	6446                	ld	s0,80(sp)
    80004c58:	6906                	ld	s2,64(sp)
    80004c5a:	7aa2                	ld	s5,40(sp)
    80004c5c:	7b02                	ld	s6,32(sp)
    80004c5e:	6125                	addi	sp,sp,96
    80004c60:	8082                	ret
    80004c62:	e4a6                	sd	s1,72(sp)
    80004c64:	fc4e                	sd	s3,56(sp)
    80004c66:	f852                	sd	s4,48(sp)
    80004c68:	ec5e                	sd	s7,24(sp)
    80004c6a:	e862                	sd	s8,16(sp)
    80004c6c:	e466                	sd	s9,8(sp)
    panic("filewrite");
    80004c6e:	00004517          	auipc	a0,0x4
    80004c72:	94250513          	addi	a0,a0,-1726 # 800085b0 <etext+0x5b0>
    80004c76:	bbffb0ef          	jal	80000834 <panic>
    return -1;
    80004c7a:	557d                	li	a0,-1
    80004c7c:	bfe1                	j	80004c54 <filewrite+0xf4>
      return -1;
    80004c7e:	557d                	li	a0,-1
    80004c80:	bfd1                	j	80004c54 <filewrite+0xf4>
    80004c82:	557d                	li	a0,-1
    80004c84:	bfc1                	j	80004c54 <filewrite+0xf4>
    ret = (i == n ? n : -1);
    80004c86:	8532                	mv	a0,a2
    80004c88:	b7f1                	j	80004c54 <filewrite+0xf4>
    80004c8a:	557d                	li	a0,-1
    80004c8c:	64a6                	ld	s1,72(sp)
    80004c8e:	79e2                	ld	s3,56(sp)
    80004c90:	7a42                	ld	s4,48(sp)
    80004c92:	6be2                	ld	s7,24(sp)
    80004c94:	6c42                	ld	s8,16(sp)
    80004c96:	6ca2                	ld	s9,8(sp)
    80004c98:	bf75                	j	80004c54 <filewrite+0xf4>
    return -1;
    80004c9a:	557d                	li	a0,-1
}
    80004c9c:	8082                	ret

0000000080004c9e <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004c9e:	7179                	addi	sp,sp,-48
    80004ca0:	f406                	sd	ra,40(sp)
    80004ca2:	f022                	sd	s0,32(sp)
    80004ca4:	ec26                	sd	s1,24(sp)
    80004ca6:	e052                	sd	s4,0(sp)
    80004ca8:	1800                	addi	s0,sp,48
    80004caa:	84aa                	mv	s1,a0
    80004cac:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004cae:	0005b023          	sd	zero,0(a1)
    80004cb2:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004cb6:	c07ff0ef          	jal	800048bc <filealloc>
    80004cba:	e088                	sd	a0,0(s1)
    80004cbc:	c549                	beqz	a0,80004d46 <pipealloc+0xa8>
    80004cbe:	bffff0ef          	jal	800048bc <filealloc>
    80004cc2:	00aa3023          	sd	a0,0(s4)
    80004cc6:	cd25                	beqz	a0,80004d3e <pipealloc+0xa0>
    80004cc8:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    80004cca:	e85fb0ef          	jal	80000b4e <kalloc>
    80004cce:	892a                	mv	s2,a0
    80004cd0:	c12d                	beqz	a0,80004d32 <pipealloc+0x94>
    80004cd2:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004cd4:	4985                	li	s3,1
    80004cd6:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004cda:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004cde:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004ce2:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004ce6:	00004597          	auipc	a1,0x4
    80004cea:	8da58593          	addi	a1,a1,-1830 # 800085c0 <etext+0x5c0>
    80004cee:	ebbfb0ef          	jal	80000ba8 <initlock>
  (*f0)->type = FD_PIPE;
    80004cf2:	609c                	ld	a5,0(s1)
    80004cf4:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004cf8:	609c                	ld	a5,0(s1)
    80004cfa:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004cfe:	609c                	ld	a5,0(s1)
    80004d00:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004d04:	609c                	ld	a5,0(s1)
    80004d06:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004d0a:	000a3783          	ld	a5,0(s4)
    80004d0e:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004d12:	000a3783          	ld	a5,0(s4)
    80004d16:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004d1a:	000a3783          	ld	a5,0(s4)
    80004d1e:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004d22:	000a3783          	ld	a5,0(s4)
    80004d26:	0127b823          	sd	s2,16(a5)
  return 0;
    80004d2a:	4501                	li	a0,0
    80004d2c:	6942                	ld	s2,16(sp)
    80004d2e:	69a2                	ld	s3,8(sp)
    80004d30:	a01d                	j	80004d56 <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    80004d32:	6088                	ld	a0,0(s1)
    80004d34:	c119                	beqz	a0,80004d3a <pipealloc+0x9c>
    80004d36:	6942                	ld	s2,16(sp)
    80004d38:	a029                	j	80004d42 <pipealloc+0xa4>
    80004d3a:	6942                	ld	s2,16(sp)
    80004d3c:	a029                	j	80004d46 <pipealloc+0xa8>
    80004d3e:	6088                	ld	a0,0(s1)
    80004d40:	c10d                	beqz	a0,80004d62 <pipealloc+0xc4>
    fileclose(*f0);
    80004d42:	c1fff0ef          	jal	80004960 <fileclose>
  if (*f1)
    80004d46:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004d4a:	557d                	li	a0,-1
  if (*f1)
    80004d4c:	c789                	beqz	a5,80004d56 <pipealloc+0xb8>
    fileclose(*f1);
    80004d4e:	853e                	mv	a0,a5
    80004d50:	c11ff0ef          	jal	80004960 <fileclose>
  return -1;
    80004d54:	557d                	li	a0,-1
}
    80004d56:	70a2                	ld	ra,40(sp)
    80004d58:	7402                	ld	s0,32(sp)
    80004d5a:	64e2                	ld	s1,24(sp)
    80004d5c:	6a02                	ld	s4,0(sp)
    80004d5e:	6145                	addi	sp,sp,48
    80004d60:	8082                	ret
  return -1;
    80004d62:	557d                	li	a0,-1
    80004d64:	bfcd                	j	80004d56 <pipealloc+0xb8>

0000000080004d66 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004d66:	1101                	addi	sp,sp,-32
    80004d68:	ec06                	sd	ra,24(sp)
    80004d6a:	e822                	sd	s0,16(sp)
    80004d6c:	e426                	sd	s1,8(sp)
    80004d6e:	e04a                	sd	s2,0(sp)
    80004d70:	1000                	addi	s0,sp,32
    80004d72:	84aa                	mv	s1,a0
    80004d74:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004d76:	eb3fb0ef          	jal	80000c28 <acquire>
  if (writable) {
    80004d7a:	02090763          	beqz	s2,80004da8 <pipeclose+0x42>
    pi->writeopen = 0;
    80004d7e:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004d82:	21848513          	addi	a0,s1,536
    80004d86:	ff0fd0ef          	jal	80002576 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80004d8a:	2204a783          	lw	a5,544(s1)
    80004d8e:	e781                	bnez	a5,80004d96 <pipeclose+0x30>
    80004d90:	2244a783          	lw	a5,548(s1)
    80004d94:	c38d                	beqz	a5,80004db6 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80004d96:	8526                	mv	a0,s1
    80004d98:	f19fb0ef          	jal	80000cb0 <release>
}
    80004d9c:	60e2                	ld	ra,24(sp)
    80004d9e:	6442                	ld	s0,16(sp)
    80004da0:	64a2                	ld	s1,8(sp)
    80004da2:	6902                	ld	s2,0(sp)
    80004da4:	6105                	addi	sp,sp,32
    80004da6:	8082                	ret
    pi->readopen = 0;
    80004da8:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004dac:	21c48513          	addi	a0,s1,540
    80004db0:	fc6fd0ef          	jal	80002576 <wakeup>
    80004db4:	bfd9                	j	80004d8a <pipeclose+0x24>
    release(&pi->lock);
    80004db6:	8526                	mv	a0,s1
    80004db8:	ef9fb0ef          	jal	80000cb0 <release>
    kfree((char *)pi);
    80004dbc:	8526                	mv	a0,s1
    80004dbe:	ca9fb0ef          	jal	80000a66 <kfree>
    80004dc2:	bfe9                	j	80004d9c <pipeclose+0x36>

0000000080004dc4 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004dc4:	7159                	addi	sp,sp,-112
    80004dc6:	f486                	sd	ra,104(sp)
    80004dc8:	f0a2                	sd	s0,96(sp)
    80004dca:	eca6                	sd	s1,88(sp)
    80004dcc:	e8ca                	sd	s2,80(sp)
    80004dce:	e4ce                	sd	s3,72(sp)
    80004dd0:	e0d2                	sd	s4,64(sp)
    80004dd2:	fc56                	sd	s5,56(sp)
    80004dd4:	1880                	addi	s0,sp,112
    80004dd6:	84aa                	mv	s1,a0
    80004dd8:	8aae                	mv	s5,a1
    80004dda:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004ddc:	bd9fc0ef          	jal	800019b4 <myproc>
    80004de0:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004de2:	8526                	mv	a0,s1
    80004de4:	e45fb0ef          	jal	80000c28 <acquire>
  while (i < n) {
    80004de8:	0f405a63          	blez	s4,80004edc <pipewrite+0x118>
    80004dec:	f85a                	sd	s6,48(sp)
    80004dee:	f45e                	sd	s7,40(sp)
    80004df0:	f062                	sd	s8,32(sp)
    80004df2:	ec66                	sd	s9,24(sp)
    80004df4:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004df6:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004df8:	f9f40c13          	addi	s8,s0,-97
    80004dfc:	4b85                	li	s7,1
    80004dfe:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004e00:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80004e04:	21c48c93          	addi	s9,s1,540
    80004e08:	a0a1                	j	80004e50 <pipewrite+0x8c>
      release(&pi->lock);
    80004e0a:	8526                	mv	a0,s1
    80004e0c:	ea5fb0ef          	jal	80000cb0 <release>
      return -1;
    80004e10:	597d                	li	s2,-1
    80004e12:	7b42                	ld	s6,48(sp)
    80004e14:	7ba2                	ld	s7,40(sp)
    80004e16:	7c02                	ld	s8,32(sp)
    80004e18:	6ce2                	ld	s9,24(sp)
    80004e1a:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004e1c:	854a                	mv	a0,s2
    80004e1e:	70a6                	ld	ra,104(sp)
    80004e20:	7406                	ld	s0,96(sp)
    80004e22:	64e6                	ld	s1,88(sp)
    80004e24:	6946                	ld	s2,80(sp)
    80004e26:	69a6                	ld	s3,72(sp)
    80004e28:	6a06                	ld	s4,64(sp)
    80004e2a:	7ae2                	ld	s5,56(sp)
    80004e2c:	6165                	addi	sp,sp,112
    80004e2e:	8082                	ret
      wakeup(&pi->nread);
    80004e30:	856a                	mv	a0,s10
    80004e32:	f44fd0ef          	jal	80002576 <wakeup>
      sleep_prepare(&pi->nwrite);
    80004e36:	8566                	mv	a0,s9
    80004e38:	ebcfd0ef          	jal	800024f4 <sleep_prepare>
      release(&pi->lock);
    80004e3c:	8526                	mv	a0,s1
    80004e3e:	e73fb0ef          	jal	80000cb0 <release>
      sleep();
    80004e42:	efafd0ef          	jal	8000253c <sleep>
      acquire(&pi->lock);
    80004e46:	8526                	mv	a0,s1
    80004e48:	de1fb0ef          	jal	80000c28 <acquire>
  while (i < n) {
    80004e4c:	07495b63          	bge	s2,s4,80004ec2 <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80004e50:	2204a783          	lw	a5,544(s1)
    80004e54:	dbdd                	beqz	a5,80004e0a <pipewrite+0x46>
    80004e56:	854e                	mv	a0,s3
    80004e58:	959fd0ef          	jal	800027b0 <killed>
    80004e5c:	f55d                	bnez	a0,80004e0a <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004e5e:	2184a783          	lw	a5,536(s1)
    80004e62:	21c4a703          	lw	a4,540(s1)
    80004e66:	2007879b          	addiw	a5,a5,512
    80004e6a:	fcf703e3          	beq	a4,a5,80004e30 <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004e6e:	875e                	mv	a4,s7
    80004e70:	015906b3          	add	a3,s2,s5
    80004e74:	8662                	mv	a2,s8
    80004e76:	0609b583          	ld	a1,96(s3)
    80004e7a:	0689b503          	ld	a0,104(s3)
    80004e7e:	fcafc0ef          	jal	80001648 <copyin>
    80004e82:	03650163          	beq	a0,s6,80004ea4 <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004e86:	21c4a783          	lw	a5,540(s1)
    80004e8a:	0017871b          	addiw	a4,a5,1
    80004e8e:	20e4ae23          	sw	a4,540(s1)
    80004e92:	1ff7f793          	andi	a5,a5,511
    80004e96:	97a6                	add	a5,a5,s1
    80004e98:	f9f44703          	lbu	a4,-97(s0)
    80004e9c:	00e78c23          	sb	a4,24(a5)
      i++;
    80004ea0:	2905                	addiw	s2,s2,1
    80004ea2:	b76d                	j	80004e4c <pipewrite+0x88>
        if (i == 0)
    80004ea4:	00090863          	beqz	s2,80004eb4 <pipewrite+0xf0>
    80004ea8:	7b42                	ld	s6,48(sp)
    80004eaa:	7ba2                	ld	s7,40(sp)
    80004eac:	7c02                	ld	s8,32(sp)
    80004eae:	6ce2                	ld	s9,24(sp)
    80004eb0:	6d42                	ld	s10,16(sp)
    80004eb2:	a829                	j	80004ecc <pipewrite+0x108>
          i = -1;
    80004eb4:	892a                	mv	s2,a0
        break;
    80004eb6:	7b42                	ld	s6,48(sp)
    80004eb8:	7ba2                	ld	s7,40(sp)
    80004eba:	7c02                	ld	s8,32(sp)
    80004ebc:	6ce2                	ld	s9,24(sp)
    80004ebe:	6d42                	ld	s10,16(sp)
    80004ec0:	a031                	j	80004ecc <pipewrite+0x108>
    80004ec2:	7b42                	ld	s6,48(sp)
    80004ec4:	7ba2                	ld	s7,40(sp)
    80004ec6:	7c02                	ld	s8,32(sp)
    80004ec8:	6ce2                	ld	s9,24(sp)
    80004eca:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80004ecc:	21848513          	addi	a0,s1,536
    80004ed0:	ea6fd0ef          	jal	80002576 <wakeup>
  release(&pi->lock);
    80004ed4:	8526                	mv	a0,s1
    80004ed6:	ddbfb0ef          	jal	80000cb0 <release>
  return i;
    80004eda:	b789                	j	80004e1c <pipewrite+0x58>
  int i = 0;
    80004edc:	4901                	li	s2,0
    80004ede:	b7fd                	j	80004ecc <pipewrite+0x108>

0000000080004ee0 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004ee0:	711d                	addi	sp,sp,-96
    80004ee2:	ec86                	sd	ra,88(sp)
    80004ee4:	e8a2                	sd	s0,80(sp)
    80004ee6:	e4a6                	sd	s1,72(sp)
    80004ee8:	e0ca                	sd	s2,64(sp)
    80004eea:	fc4e                	sd	s3,56(sp)
    80004eec:	f852                	sd	s4,48(sp)
    80004eee:	f456                	sd	s5,40(sp)
    80004ef0:	1080                	addi	s0,sp,96
    80004ef2:	84aa                	mv	s1,a0
    80004ef4:	89ae                	mv	s3,a1
    80004ef6:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004ef8:	abdfc0ef          	jal	800019b4 <myproc>
    80004efc:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80004efe:	8526                	mv	a0,s1
    80004f00:	d29fb0ef          	jal	80000c28 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004f04:	0d505263          	blez	s5,80004fc8 <piperead+0xe8>
    80004f08:	2184a703          	lw	a4,536(s1)
    80004f0c:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004f10:	21848a13          	addi	s4,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004f14:	02f71e63          	bne	a4,a5,80004f50 <piperead+0x70>
    80004f18:	2244a783          	lw	a5,548(s1)
    80004f1c:	c3b9                	beqz	a5,80004f62 <piperead+0x82>
    if (killed(pr)) {
    80004f1e:	854a                	mv	a0,s2
    80004f20:	891fd0ef          	jal	800027b0 <killed>
    80004f24:	e915                	bnez	a0,80004f58 <piperead+0x78>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004f26:	8552                	mv	a0,s4
    80004f28:	dccfd0ef          	jal	800024f4 <sleep_prepare>
    release(&pi->lock);
    80004f2c:	8526                	mv	a0,s1
    80004f2e:	d83fb0ef          	jal	80000cb0 <release>
    sleep();
    80004f32:	e0afd0ef          	jal	8000253c <sleep>
    acquire(&pi->lock);
    80004f36:	8526                	mv	a0,s1
    80004f38:	cf1fb0ef          	jal	80000c28 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004f3c:	2184a703          	lw	a4,536(s1)
    80004f40:	21c4a783          	lw	a5,540(s1)
    80004f44:	fcf70ae3          	beq	a4,a5,80004f18 <piperead+0x38>
    80004f48:	f05a                	sd	s6,32(sp)
    80004f4a:	ec5e                	sd	s7,24(sp)
    80004f4c:	e862                	sd	s8,16(sp)
    80004f4e:	a829                	j	80004f68 <piperead+0x88>
    80004f50:	f05a                	sd	s6,32(sp)
    80004f52:	ec5e                	sd	s7,24(sp)
    80004f54:	e862                	sd	s8,16(sp)
    80004f56:	a809                	j	80004f68 <piperead+0x88>
      release(&pi->lock);
    80004f58:	8526                	mv	a0,s1
    80004f5a:	d57fb0ef          	jal	80000cb0 <release>
      return -1;
    80004f5e:	5a7d                	li	s4,-1
    80004f60:	a8a5                	j	80004fd8 <piperead+0xf8>
    80004f62:	f05a                	sd	s6,32(sp)
    80004f64:	ec5e                	sd	s7,24(sp)
    80004f66:	e862                	sd	s8,16(sp)
{
    80004f68:	4a01                	li	s4,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004f6a:	faf40c13          	addi	s8,s0,-81
    80004f6e:	4b85                	li	s7,1
    80004f70:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80004f72:	2184a783          	lw	a5,536(s1)
    80004f76:	21c4a703          	lw	a4,540(s1)
    80004f7a:	06f70e63          	beq	a4,a5,80004ff6 <piperead+0x116>
    ch = pi->data[pi->nread % PIPESIZE];
    80004f7e:	1ff7f793          	andi	a5,a5,511
    80004f82:	97a6                	add	a5,a5,s1
    80004f84:	0187c783          	lbu	a5,24(a5)
    80004f88:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004f8c:	875e                	mv	a4,s7
    80004f8e:	86e2                	mv	a3,s8
    80004f90:	864e                	mv	a2,s3
    80004f92:	06093583          	ld	a1,96(s2)
    80004f96:	06893503          	ld	a0,104(s2)
    80004f9a:	de8fc0ef          	jal	80001582 <copyout>
    80004f9e:	01650f63          	beq	a0,s6,80004fbc <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80004fa2:	2184a783          	lw	a5,536(s1)
    80004fa6:	2785                	addiw	a5,a5,1
    80004fa8:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004fac:	2a05                	addiw	s4,s4,1
    80004fae:	0985                	addi	s3,s3,1
    80004fb0:	fd4a91e3          	bne	s5,s4,80004f72 <piperead+0x92>
    80004fb4:	7b02                	ld	s6,32(sp)
    80004fb6:	6be2                	ld	s7,24(sp)
    80004fb8:	6c42                	ld	s8,16(sp)
    80004fba:	a801                	j	80004fca <piperead+0xea>
      if (i == 0)
    80004fbc:	020a0863          	beqz	s4,80004fec <piperead+0x10c>
    80004fc0:	7b02                	ld	s6,32(sp)
    80004fc2:	6be2                	ld	s7,24(sp)
    80004fc4:	6c42                	ld	s8,16(sp)
    80004fc6:	a011                	j	80004fca <piperead+0xea>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004fc8:	4a01                	li	s4,0
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004fca:	21c48513          	addi	a0,s1,540
    80004fce:	da8fd0ef          	jal	80002576 <wakeup>
  release(&pi->lock);
    80004fd2:	8526                	mv	a0,s1
    80004fd4:	cddfb0ef          	jal	80000cb0 <release>
  return i;
}
    80004fd8:	8552                	mv	a0,s4
    80004fda:	60e6                	ld	ra,88(sp)
    80004fdc:	6446                	ld	s0,80(sp)
    80004fde:	64a6                	ld	s1,72(sp)
    80004fe0:	6906                	ld	s2,64(sp)
    80004fe2:	79e2                	ld	s3,56(sp)
    80004fe4:	7a42                	ld	s4,48(sp)
    80004fe6:	7aa2                	ld	s5,40(sp)
    80004fe8:	6125                	addi	sp,sp,96
    80004fea:	8082                	ret
        i = -1;
    80004fec:	8a2a                	mv	s4,a0
    80004fee:	7b02                	ld	s6,32(sp)
    80004ff0:	6be2                	ld	s7,24(sp)
    80004ff2:	6c42                	ld	s8,16(sp)
    80004ff4:	bfd9                	j	80004fca <piperead+0xea>
    80004ff6:	7b02                	ld	s6,32(sp)
    80004ff8:	6be2                	ld	s7,24(sp)
    80004ffa:	6c42                	ld	s8,16(sp)
    80004ffc:	b7f9                	j	80004fca <piperead+0xea>

0000000080004ffe <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80004ffe:	1141                	addi	sp,sp,-16
    80005000:	e406                	sd	ra,8(sp)
    80005002:	e022                	sd	s0,0(sp)
    80005004:	0800                	addi	s0,sp,16
    80005006:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80005008:	0035151b          	slliw	a0,a0,0x3
    8000500c:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    8000500e:	8b89                	andi	a5,a5,2
    80005010:	c399                	beqz	a5,80005016 <flags2perm+0x18>
    perm |= PTE_W;
    80005012:	00456513          	ori	a0,a0,4
  return perm;
}
    80005016:	60a2                	ld	ra,8(sp)
    80005018:	6402                	ld	s0,0(sp)
    8000501a:	0141                	addi	sp,sp,16
    8000501c:	8082                	ret

000000008000501e <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    8000501e:	de010113          	addi	sp,sp,-544
    80005022:	20113c23          	sd	ra,536(sp)
    80005026:	20813823          	sd	s0,528(sp)
    8000502a:	20913423          	sd	s1,520(sp)
    8000502e:	21213023          	sd	s2,512(sp)
    80005032:	1400                	addi	s0,sp,544
    80005034:	892a                	mv	s2,a0
    80005036:	dea43823          	sd	a0,-528(s0)
    8000503a:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    8000503e:	977fc0ef          	jal	800019b4 <myproc>
    80005042:	84aa                	mv	s1,a0

  begin_op();
    80005044:	c62ff0ef          	jal	800044a6 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80005048:	854a                	mv	a0,s2
    8000504a:	a7eff0ef          	jal	800042c8 <namei>
    8000504e:	cd21                	beqz	a0,800050a6 <kexec+0x88>
    80005050:	fbd2                	sd	s4,496(sp)
    80005052:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80005054:	9dbfe0ef          	jal	80003a2e <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80005058:	04000713          	li	a4,64
    8000505c:	4681                	li	a3,0
    8000505e:	e5040613          	addi	a2,s0,-432
    80005062:	4581                	li	a1,0
    80005064:	8552                	mv	a0,s4
    80005066:	da3fe0ef          	jal	80003e08 <readi>
    8000506a:	04000793          	li	a5,64
    8000506e:	00f51a63          	bne	a0,a5,80005082 <kexec+0x64>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80005072:	e5042703          	lw	a4,-432(s0)
    80005076:	464c47b7          	lui	a5,0x464c4
    8000507a:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000507e:	02f70863          	beq	a4,a5,800050ae <kexec+0x90>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80005082:	8552                	mv	a0,s4
    80005084:	bfffe0ef          	jal	80003c82 <iunlockput>
    end_op();
    80005088:	caaff0ef          	jal	80004532 <end_op>
  }
  return -1;
    8000508c:	557d                	li	a0,-1
    8000508e:	7a5e                	ld	s4,496(sp)
}
    80005090:	21813083          	ld	ra,536(sp)
    80005094:	21013403          	ld	s0,528(sp)
    80005098:	20813483          	ld	s1,520(sp)
    8000509c:	20013903          	ld	s2,512(sp)
    800050a0:	22010113          	addi	sp,sp,544
    800050a4:	8082                	ret
    end_op();
    800050a6:	c8cff0ef          	jal	80004532 <end_op>
    return -1;
    800050aa:	557d                	li	a0,-1
    800050ac:	b7d5                	j	80005090 <kexec+0x72>
    800050ae:	f3da                	sd	s6,480(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    800050b0:	8526                	mv	a0,s1
    800050b2:	a0bfc0ef          	jal	80001abc <proc_pagetable>
    800050b6:	8b2a                	mv	s6,a0
    800050b8:	2a050c63          	beqz	a0,80005370 <kexec+0x352>
    800050bc:	ffce                	sd	s3,504(sp)
    800050be:	f7d6                	sd	s5,488(sp)
    800050c0:	efde                	sd	s7,472(sp)
    800050c2:	ebe2                	sd	s8,464(sp)
    800050c4:	e7e6                	sd	s9,456(sp)
    800050c6:	e3ea                	sd	s10,448(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    800050c8:	e8845783          	lhu	a5,-376(s0)
    800050cc:	14078263          	beqz	a5,80005210 <kexec+0x1f2>
    800050d0:	ff6e                	sd	s11,440(sp)
    800050d2:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800050d6:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    800050d8:	4d01                	li	s10,0
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800050da:	03800d93          	li	s11,56
    if (ph.vaddr % PGSIZE != 0)
    800050de:	6c85                	lui	s9,0x1
    800050e0:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    800050e4:	def43423          	sd	a5,-536(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    800050e8:	6a85                	lui	s5,0x1
    800050ea:	a085                	j	8000514a <kexec+0x12c>
      panic("loadseg: address should exist");
    800050ec:	00003517          	auipc	a0,0x3
    800050f0:	4dc50513          	addi	a0,a0,1244 # 800085c8 <etext+0x5c8>
    800050f4:	f40fb0ef          	jal	80000834 <panic>
    if (sz - i < PGSIZE)
    800050f8:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    800050fa:	874a                	mv	a4,s2
    800050fc:	009b86bb          	addw	a3,s7,s1
    80005100:	4581                	li	a1,0
    80005102:	8552                	mv	a0,s4
    80005104:	d05fe0ef          	jal	80003e08 <readi>
    80005108:	26a91863          	bne	s2,a0,80005378 <kexec+0x35a>
  for (i = 0; i < sz; i += PGSIZE) {
    8000510c:	009a84bb          	addw	s1,s5,s1
    80005110:	0334f263          	bgeu	s1,s3,80005134 <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80005114:	02049593          	slli	a1,s1,0x20
    80005118:	9181                	srli	a1,a1,0x20
    8000511a:	95e2                	add	a1,a1,s8
    8000511c:	855a                	mv	a0,s6
    8000511e:	efbfb0ef          	jal	80001018 <walkaddr>
    80005122:	862a                	mv	a2,a0
    if (pa == 0)
    80005124:	d561                	beqz	a0,800050ec <kexec+0xce>
    if (sz - i < PGSIZE)
    80005126:	409987bb          	subw	a5,s3,s1
    8000512a:	893e                	mv	s2,a5
    8000512c:	fcfcf6e3          	bgeu	s9,a5,800050f8 <kexec+0xda>
    80005130:	8956                	mv	s2,s5
    80005132:	b7d9                	j	800050f8 <kexec+0xda>
    sz = sz1;
    80005134:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80005138:	2d05                	addiw	s10,s10,1
    8000513a:	e0843783          	ld	a5,-504(s0)
    8000513e:	0387869b          	addiw	a3,a5,56
    80005142:	e8845783          	lhu	a5,-376(s0)
    80005146:	06fd5d63          	bge	s10,a5,800051c0 <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    8000514a:	e0d43423          	sd	a3,-504(s0)
    8000514e:	876e                	mv	a4,s11
    80005150:	e1840613          	addi	a2,s0,-488
    80005154:	4581                	li	a1,0
    80005156:	8552                	mv	a0,s4
    80005158:	cb1fe0ef          	jal	80003e08 <readi>
    8000515c:	21b51c63          	bne	a0,s11,80005374 <kexec+0x356>
    if (ph.type != ELF_PROG_LOAD)
    80005160:	e1842783          	lw	a5,-488(s0)
    80005164:	4705                	li	a4,1
    80005166:	fce799e3          	bne	a5,a4,80005138 <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    8000516a:	e4043483          	ld	s1,-448(s0)
    8000516e:	e3843783          	ld	a5,-456(s0)
    80005172:	22f4e163          	bltu	s1,a5,80005394 <kexec+0x376>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80005176:	e2843783          	ld	a5,-472(s0)
    8000517a:	94be                	add	s1,s1,a5
    8000517c:	20f4ef63          	bltu	s1,a5,8000539a <kexec+0x37c>
    if (ph.vaddr % PGSIZE != 0)
    80005180:	de843703          	ld	a4,-536(s0)
    80005184:	8ff9                	and	a5,a5,a4
    80005186:	20079d63          	bnez	a5,800053a0 <kexec+0x382>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    8000518a:	e1c42503          	lw	a0,-484(s0)
    8000518e:	e71ff0ef          	jal	80004ffe <flags2perm>
    80005192:	86aa                	mv	a3,a0
    80005194:	8626                	mv	a2,s1
    80005196:	85ca                	mv	a1,s2
    80005198:	855a                	mv	a0,s6
    8000519a:	954fc0ef          	jal	800012ee <uvmalloc>
    8000519e:	dea43c23          	sd	a0,-520(s0)
    800051a2:	20050263          	beqz	a0,800053a6 <kexec+0x388>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    800051a6:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    800051aa:	00098863          	beqz	s3,800051ba <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    800051ae:	e2843c03          	ld	s8,-472(s0)
    800051b2:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    800051b6:	4481                	li	s1,0
    800051b8:	bfb1                	j	80005114 <kexec+0xf6>
    sz = sz1;
    800051ba:	df843903          	ld	s2,-520(s0)
    800051be:	bfad                	j	80005138 <kexec+0x11a>
    800051c0:	7dfa                	ld	s11,440(sp)
  iunlockput(ip);
    800051c2:	8552                	mv	a0,s4
    800051c4:	abffe0ef          	jal	80003c82 <iunlockput>
  end_op();
    800051c8:	b6aff0ef          	jal	80004532 <end_op>
  p = myproc();
    800051cc:	fe8fc0ef          	jal	800019b4 <myproc>
    800051d0:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    800051d2:	06053a83          	ld	s5,96(a0)
  sz = PGROUNDUP(sz);
    800051d6:	6c05                	lui	s8,0x1
    800051d8:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    800051da:	9c4a                	add	s8,s8,s2
    800051dc:	77fd                	lui	a5,0xfffff
    800051de:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    800051e2:	4691                	li	a3,4
    800051e4:	6609                	lui	a2,0x2
    800051e6:	9662                	add	a2,a2,s8
    800051e8:	85e2                	mv	a1,s8
    800051ea:	855a                	mv	a0,s6
    800051ec:	902fc0ef          	jal	800012ee <uvmalloc>
    800051f0:	892a                	mv	s2,a0
    800051f2:	e10d                	bnez	a0,80005214 <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    800051f4:	85e2                	mv	a1,s8
    800051f6:	855a                	mv	a0,s6
    800051f8:	949fc0ef          	jal	80001b40 <proc_freepagetable>
  return -1;
    800051fc:	557d                	li	a0,-1
    800051fe:	79fe                	ld	s3,504(sp)
    80005200:	7a5e                	ld	s4,496(sp)
    80005202:	7abe                	ld	s5,488(sp)
    80005204:	7b1e                	ld	s6,480(sp)
    80005206:	6bfe                	ld	s7,472(sp)
    80005208:	6c5e                	ld	s8,464(sp)
    8000520a:	6cbe                	ld	s9,456(sp)
    8000520c:	6d1e                	ld	s10,448(sp)
    8000520e:	b549                	j	80005090 <kexec+0x72>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80005210:	4901                	li	s2,0
    80005212:	bf45                	j	800051c2 <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80005214:	75f9                	lui	a1,0xffffe
    80005216:	95aa                	add	a1,a1,a0
    80005218:	855a                	mv	a0,s6
    8000521a:	aa6fc0ef          	jal	800014c0 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    8000521e:	80090a13          	addi	s4,s2,-2048
    80005222:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++) {
    80005226:	e0043783          	ld	a5,-512(s0)
    8000522a:	6388                	ld	a0,0(a5)
    8000522c:	c545                	beqz	a0,800052d4 <kexec+0x2b6>
  sp = sz;
    8000522e:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80005230:	4481                	li	s1,0
    ustack[argc] = sp;
    80005232:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80005236:	c3dfb0ef          	jal	80000e72 <strlen>
    8000523a:	0015079b          	addiw	a5,a0,1
    8000523e:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80005242:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80005246:	174c6363          	bltu	s8,s4,800053ac <kexec+0x38e>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    8000524a:	e0043d03          	ld	s10,-512(s0)
    8000524e:	000d3c83          	ld	s9,0(s10)
    80005252:	8566                	mv	a0,s9
    80005254:	c1ffb0ef          	jal	80000e72 <strlen>
    80005258:	0015071b          	addiw	a4,a0,1
    8000525c:	86e6                	mv	a3,s9
    8000525e:	8662                	mv	a2,s8
    80005260:	85ca                	mv	a1,s2
    80005262:	855a                	mv	a0,s6
    80005264:	b1efc0ef          	jal	80001582 <copyout>
    80005268:	14054463          	bltz	a0,800053b0 <kexec+0x392>
    ustack[argc] = sp;
    8000526c:	00349793          	slli	a5,s1,0x3
    80005270:	97de                	add	a5,a5,s7
    80005272:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffda150>
  for (argc = 0; argv[argc]; argc++) {
    80005276:	0485                	addi	s1,s1,1
    80005278:	008d0793          	addi	a5,s10,8
    8000527c:	e0f43023          	sd	a5,-512(s0)
    80005280:	008d3503          	ld	a0,8(s10)
    80005284:	f94d                	bnez	a0,80005236 <kexec+0x218>
  ustack[argc] = 0;
    80005286:	00349793          	slli	a5,s1,0x3
    8000528a:	f9078793          	addi	a5,a5,-112
    8000528e:	97a2                	add	a5,a5,s0
    80005290:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80005294:	00349713          	slli	a4,s1,0x3
    80005298:	0721                	addi	a4,a4,8
    8000529a:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    8000529e:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    800052a2:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    800052a4:	f54be8e3          	bltu	s7,s4,800051f4 <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    800052a8:	e9040693          	addi	a3,s0,-368
    800052ac:	865e                	mv	a2,s7
    800052ae:	85ca                	mv	a1,s2
    800052b0:	855a                	mv	a0,s6
    800052b2:	ad0fc0ef          	jal	80001582 <copyout>
    800052b6:	f2054fe3          	bltz	a0,800051f4 <kexec+0x1d6>
  p->trapframe->a1 = sp;
    800052ba:	0709b783          	ld	a5,112(s3)
    800052be:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    800052c2:	df043783          	ld	a5,-528(s0)
    800052c6:	0007c703          	lbu	a4,0(a5)
    800052ca:	c30d                	beqz	a4,800052ec <kexec+0x2ce>
    800052cc:	0785                	addi	a5,a5,1
    if (*s == '/')
    800052ce:	02f00693          	li	a3,47
    800052d2:	a801                	j	800052e2 <kexec+0x2c4>
  sp = sz;
    800052d4:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    800052d6:	4481                	li	s1,0
    800052d8:	b77d                	j	80005286 <kexec+0x268>
  for (last = s = path; *s; s++)
    800052da:	0785                	addi	a5,a5,1
    800052dc:	fff7c703          	lbu	a4,-1(a5)
    800052e0:	c711                	beqz	a4,800052ec <kexec+0x2ce>
    if (*s == '/')
    800052e2:	fed71ce3          	bne	a4,a3,800052da <kexec+0x2bc>
      last = s + 1;
    800052e6:	def43823          	sd	a5,-528(s0)
    800052ea:	bfc5                	j	800052da <kexec+0x2bc>
  acquire(&p->lock);
    800052ec:	01898c13          	addi	s8,s3,24
    800052f0:	8562                	mv	a0,s8
    800052f2:	937fb0ef          	jal	80000c28 <acquire>
  safestrcpy(p->name, last, sizeof(p->name));
    800052f6:	17098a13          	addi	s4,s3,368
    800052fa:	4641                	li	a2,16
    800052fc:	df043583          	ld	a1,-528(s0)
    80005300:	8552                	mv	a0,s4
    80005302:	b3bfb0ef          	jal	80000e3c <safestrcpy>
  if (strncmp(p->name, "sh", 3) == 0) {
    80005306:	460d                	li	a2,3
    80005308:	00003597          	auipc	a1,0x3
    8000530c:	2e058593          	addi	a1,a1,736 # 800085e8 <etext+0x5e8>
    80005310:	8552                	mv	a0,s4
    80005312:	aabfb0ef          	jal	80000dbc <strncmp>
    80005316:	c129                	beqz	a0,80005358 <kexec+0x33a>
  release(&p->lock);
    80005318:	8562                	mv	a0,s8
    8000531a:	997fb0ef          	jal	80000cb0 <release>
  oldpagetable = p->pagetable;
    8000531e:	0689b503          	ld	a0,104(s3)
  p->pagetable = pagetable;
    80005322:	0769b423          	sd	s6,104(s3)
  p->sz = sz;
    80005326:	0729b023          	sd	s2,96(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    8000532a:	0709b783          	ld	a5,112(s3)
    8000532e:	e6843703          	ld	a4,-408(s0)
    80005332:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80005334:	0709b783          	ld	a5,112(s3)
    80005338:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    8000533c:	85d6                	mv	a1,s5
    8000533e:	803fc0ef          	jal	80001b40 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80005342:	0004851b          	sext.w	a0,s1
    80005346:	79fe                	ld	s3,504(sp)
    80005348:	7a5e                	ld	s4,496(sp)
    8000534a:	7abe                	ld	s5,488(sp)
    8000534c:	7b1e                	ld	s6,480(sp)
    8000534e:	6bfe                	ld	s7,472(sp)
    80005350:	6c5e                	ld	s8,464(sp)
    80005352:	6cbe                	ld	s9,456(sp)
    80005354:	6d1e                	ld	s10,448(sp)
    80005356:	bb2d                	j	80005090 <kexec+0x72>
    p->queue_level = QUEUE_HIGH;
    80005358:	4785                	li	a5,1
    8000535a:	00f9a023          	sw	a5,0(s3)
    p->queue_entry_time = get_ticks();
    8000535e:	957fc0ef          	jal	80001cb4 <get_ticks>
    80005362:	00a9a223          	sw	a0,4(s3)
    p->waiting_time = 0;
    80005366:	0009a423          	sw	zero,8(s3)
    p->quantum_ticks = 0;
    8000536a:	0009aa23          	sw	zero,20(s3)
    8000536e:	b76d                	j	80005318 <kexec+0x2fa>
    80005370:	7b1e                	ld	s6,480(sp)
    80005372:	bb01                	j	80005082 <kexec+0x64>
    80005374:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    80005378:	df843583          	ld	a1,-520(s0)
    8000537c:	855a                	mv	a0,s6
    8000537e:	fc2fc0ef          	jal	80001b40 <proc_freepagetable>
  if (ip) {
    80005382:	79fe                	ld	s3,504(sp)
    80005384:	7abe                	ld	s5,488(sp)
    80005386:	7b1e                	ld	s6,480(sp)
    80005388:	6bfe                	ld	s7,472(sp)
    8000538a:	6c5e                	ld	s8,464(sp)
    8000538c:	6cbe                	ld	s9,456(sp)
    8000538e:	6d1e                	ld	s10,448(sp)
    80005390:	7dfa                	ld	s11,440(sp)
    80005392:	b9c5                	j	80005082 <kexec+0x64>
    80005394:	df243c23          	sd	s2,-520(s0)
    80005398:	b7c5                	j	80005378 <kexec+0x35a>
    8000539a:	df243c23          	sd	s2,-520(s0)
    8000539e:	bfe9                	j	80005378 <kexec+0x35a>
    800053a0:	df243c23          	sd	s2,-520(s0)
    800053a4:	bfd1                	j	80005378 <kexec+0x35a>
    800053a6:	df243c23          	sd	s2,-520(s0)
    800053aa:	b7f9                	j	80005378 <kexec+0x35a>
  sz = sz1;
    800053ac:	8c4a                	mv	s8,s2
    800053ae:	b599                	j	800051f4 <kexec+0x1d6>
    800053b0:	8c4a                	mv	s8,s2
    800053b2:	b589                	j	800051f4 <kexec+0x1d6>

00000000800053b4 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    800053b4:	7179                	addi	sp,sp,-48
    800053b6:	f406                	sd	ra,40(sp)
    800053b8:	f022                	sd	s0,32(sp)
    800053ba:	ec26                	sd	s1,24(sp)
    800053bc:	e84a                	sd	s2,16(sp)
    800053be:	1800                	addi	s0,sp,48
    800053c0:	892e                	mv	s2,a1
    800053c2:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    800053c4:	fdc40593          	addi	a1,s0,-36
    800053c8:	c1ffd0ef          	jal	80002fe6 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    800053cc:	fdc42703          	lw	a4,-36(s0)
    800053d0:	47bd                	li	a5,15
    800053d2:	02e7ea63          	bltu	a5,a4,80005406 <argfd+0x52>
    800053d6:	ddefc0ef          	jal	800019b4 <myproc>
    800053da:	fdc42703          	lw	a4,-36(s0)
    800053de:	00371793          	slli	a5,a4,0x3
    800053e2:	0e078793          	addi	a5,a5,224
    800053e6:	953e                	add	a0,a0,a5
    800053e8:	651c                	ld	a5,8(a0)
    800053ea:	c385                	beqz	a5,8000540a <argfd+0x56>
    return -1;
  if (pfd)
    800053ec:	00090463          	beqz	s2,800053f4 <argfd+0x40>
    *pfd = fd;
    800053f0:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    800053f4:	4501                	li	a0,0
  if (pf)
    800053f6:	c091                	beqz	s1,800053fa <argfd+0x46>
    *pf = f;
    800053f8:	e09c                	sd	a5,0(s1)
}
    800053fa:	70a2                	ld	ra,40(sp)
    800053fc:	7402                	ld	s0,32(sp)
    800053fe:	64e2                	ld	s1,24(sp)
    80005400:	6942                	ld	s2,16(sp)
    80005402:	6145                	addi	sp,sp,48
    80005404:	8082                	ret
    return -1;
    80005406:	557d                	li	a0,-1
    80005408:	bfcd                	j	800053fa <argfd+0x46>
    8000540a:	557d                	li	a0,-1
    8000540c:	b7fd                	j	800053fa <argfd+0x46>

000000008000540e <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    8000540e:	1101                	addi	sp,sp,-32
    80005410:	ec06                	sd	ra,24(sp)
    80005412:	e822                	sd	s0,16(sp)
    80005414:	e426                	sd	s1,8(sp)
    80005416:	1000                	addi	s0,sp,32
    80005418:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    8000541a:	d9afc0ef          	jal	800019b4 <myproc>
    8000541e:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80005420:	0e850793          	addi	a5,a0,232
    80005424:	4501                	li	a0,0
    80005426:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80005428:	6398                	ld	a4,0(a5)
    8000542a:	cb19                	beqz	a4,80005440 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    8000542c:	2505                	addiw	a0,a0,1
    8000542e:	07a1                	addi	a5,a5,8
    80005430:	fed51ce3          	bne	a0,a3,80005428 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005434:	557d                	li	a0,-1
}
    80005436:	60e2                	ld	ra,24(sp)
    80005438:	6442                	ld	s0,16(sp)
    8000543a:	64a2                	ld	s1,8(sp)
    8000543c:	6105                	addi	sp,sp,32
    8000543e:	8082                	ret
      p->ofile[fd] = f;
    80005440:	00351793          	slli	a5,a0,0x3
    80005444:	0e078793          	addi	a5,a5,224
    80005448:	963e                	add	a2,a2,a5
    8000544a:	e604                	sd	s1,8(a2)
      return fd;
    8000544c:	b7ed                	j	80005436 <fdalloc+0x28>

000000008000544e <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    8000544e:	715d                	addi	sp,sp,-80
    80005450:	e486                	sd	ra,72(sp)
    80005452:	e0a2                	sd	s0,64(sp)
    80005454:	fc26                	sd	s1,56(sp)
    80005456:	f84a                	sd	s2,48(sp)
    80005458:	f052                	sd	s4,32(sp)
    8000545a:	ec56                	sd	s5,24(sp)
    8000545c:	e85a                	sd	s6,16(sp)
    8000545e:	0880                	addi	s0,sp,80
    80005460:	8a2e                	mv	s4,a1
    80005462:	8ab2                	mv	s5,a2
    80005464:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    80005466:	fb040593          	addi	a1,s0,-80
    8000546a:	e79fe0ef          	jal	800042e2 <nameiparent>
    8000546e:	84aa                	mv	s1,a0
    80005470:	12050f63          	beqz	a0,800055ae <create+0x160>
    return 0;

  ilock(dp);
    80005474:	dbafe0ef          	jal	80003a2e <ilock>

  if (dp->nlink == 0) {
    80005478:	04a49783          	lh	a5,74(s1)
    8000547c:	cbb9                	beqz	a5,800054d2 <create+0x84>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    8000547e:	7761                	lui	a4,0xffff8
    80005480:	0705                	addi	a4,a4,1 # ffffffffffff8001 <end+0xffffffff7ffd3151>
    80005482:	97ba                	add	a5,a5,a4
    80005484:	e781                	bnez	a5,8000548c <create+0x3e>
    80005486:	fffa0793          	addi	a5,s4,-1
    8000548a:	cba9                	beqz	a5,800054dc <create+0x8e>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    8000548c:	4601                	li	a2,0
    8000548e:	fb040593          	addi	a1,s0,-80
    80005492:	8526                	mv	a0,s1
    80005494:	b83fe0ef          	jal	80004016 <dirlookup>
    80005498:	892a                	mv	s2,a0
    8000549a:	c939                	beqz	a0,800054f0 <create+0xa2>
    iunlockput(dp);
    8000549c:	8526                	mv	a0,s1
    8000549e:	fe4fe0ef          	jal	80003c82 <iunlockput>
    ilock(ip);
    800054a2:	854a                	mv	a0,s2
    800054a4:	d8afe0ef          	jal	80003a2e <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    800054a8:	4789                	li	a5,2
    800054aa:	02fa1e63          	bne	s4,a5,800054e6 <create+0x98>
    800054ae:	04495783          	lhu	a5,68(s2)
    800054b2:	37f9                	addiw	a5,a5,-2
    800054b4:	17c2                	slli	a5,a5,0x30
    800054b6:	93c1                	srli	a5,a5,0x30
    800054b8:	4705                	li	a4,1
    800054ba:	02f76663          	bltu	a4,a5,800054e6 <create+0x98>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    800054be:	854a                	mv	a0,s2
    800054c0:	60a6                	ld	ra,72(sp)
    800054c2:	6406                	ld	s0,64(sp)
    800054c4:	74e2                	ld	s1,56(sp)
    800054c6:	7942                	ld	s2,48(sp)
    800054c8:	7a02                	ld	s4,32(sp)
    800054ca:	6ae2                	ld	s5,24(sp)
    800054cc:	6b42                	ld	s6,16(sp)
    800054ce:	6161                	addi	sp,sp,80
    800054d0:	8082                	ret
    iunlockput(dp);
    800054d2:	8526                	mv	a0,s1
    800054d4:	faefe0ef          	jal	80003c82 <iunlockput>
    return 0;
    800054d8:	4901                	li	s2,0
    800054da:	b7d5                	j	800054be <create+0x70>
    iunlockput(dp);
    800054dc:	8526                	mv	a0,s1
    800054de:	fa4fe0ef          	jal	80003c82 <iunlockput>
    return 0;
    800054e2:	4901                	li	s2,0
    800054e4:	bfe9                	j	800054be <create+0x70>
    iunlockput(ip);
    800054e6:	854a                	mv	a0,s2
    800054e8:	f9afe0ef          	jal	80003c82 <iunlockput>
    return 0;
    800054ec:	4901                	li	s2,0
    800054ee:	bfc1                	j	800054be <create+0x70>
    800054f0:	f44e                	sd	s3,40(sp)
  if ((ip = ialloc(dp->dev, type)) == 0) {
    800054f2:	85d2                	mv	a1,s4
    800054f4:	4088                	lw	a0,0(s1)
    800054f6:	bc8fe0ef          	jal	800038be <ialloc>
    800054fa:	89aa                	mv	s3,a0
    800054fc:	cd1d                	beqz	a0,8000553a <create+0xec>
  ilock(ip);
    800054fe:	d30fe0ef          	jal	80003a2e <ilock>
  ip->major = major;
    80005502:	05599323          	sh	s5,70(s3)
  ip->minor = minor;
    80005506:	05699423          	sh	s6,72(s3)
  ip->nlink = 1;
    8000550a:	4705                	li	a4,1
    8000550c:	04e99523          	sh	a4,74(s3)
  iupdate(ip);
    80005510:	854e                	mv	a0,s3
    80005512:	c68fe0ef          	jal	8000397a <iupdate>
  if (type == T_DIR) { // Create . and .. entries.
    80005516:	4705                	li	a4,1
    80005518:	02ea0763          	beq	s4,a4,80005546 <create+0xf8>
  if (dirlink(dp, name, ip->inum) < 0)
    8000551c:	0049a603          	lw	a2,4(s3)
    80005520:	fb040593          	addi	a1,s0,-80
    80005524:	8526                	mv	a0,s1
    80005526:	cf9fe0ef          	jal	8000421e <dirlink>
    8000552a:	06054563          	bltz	a0,80005594 <create+0x146>
  iunlockput(dp);
    8000552e:	8526                	mv	a0,s1
    80005530:	f52fe0ef          	jal	80003c82 <iunlockput>
  return ip;
    80005534:	894e                	mv	s2,s3
    80005536:	79a2                	ld	s3,40(sp)
    80005538:	b759                	j	800054be <create+0x70>
    iunlockput(dp);
    8000553a:	8526                	mv	a0,s1
    8000553c:	f46fe0ef          	jal	80003c82 <iunlockput>
    return 0;
    80005540:	894e                	mv	s2,s3
    80005542:	79a2                	ld	s3,40(sp)
    80005544:	bfad                	j	800054be <create+0x70>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80005546:	0049a603          	lw	a2,4(s3)
    8000554a:	00003597          	auipc	a1,0x3
    8000554e:	0a658593          	addi	a1,a1,166 # 800085f0 <etext+0x5f0>
    80005552:	854e                	mv	a0,s3
    80005554:	ccbfe0ef          	jal	8000421e <dirlink>
    80005558:	02054e63          	bltz	a0,80005594 <create+0x146>
    8000555c:	40d0                	lw	a2,4(s1)
    8000555e:	00003597          	auipc	a1,0x3
    80005562:	09a58593          	addi	a1,a1,154 # 800085f8 <etext+0x5f8>
    80005566:	854e                	mv	a0,s3
    80005568:	cb7fe0ef          	jal	8000421e <dirlink>
    8000556c:	02054463          	bltz	a0,80005594 <create+0x146>
  if (dirlink(dp, name, ip->inum) < 0)
    80005570:	0049a603          	lw	a2,4(s3)
    80005574:	fb040593          	addi	a1,s0,-80
    80005578:	8526                	mv	a0,s1
    8000557a:	ca5fe0ef          	jal	8000421e <dirlink>
    8000557e:	00054b63          	bltz	a0,80005594 <create+0x146>
    dp->nlink++; // for ".."
    80005582:	04a4d783          	lhu	a5,74(s1)
    80005586:	2785                	addiw	a5,a5,1
    80005588:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000558c:	8526                	mv	a0,s1
    8000558e:	becfe0ef          	jal	8000397a <iupdate>
    80005592:	bf71                	j	8000552e <create+0xe0>
  ip->nlink = 0;
    80005594:	04099523          	sh	zero,74(s3)
  iupdate(ip);
    80005598:	854e                	mv	a0,s3
    8000559a:	be0fe0ef          	jal	8000397a <iupdate>
  iunlockput(ip);
    8000559e:	854e                	mv	a0,s3
    800055a0:	ee2fe0ef          	jal	80003c82 <iunlockput>
  iunlockput(dp);
    800055a4:	8526                	mv	a0,s1
    800055a6:	edcfe0ef          	jal	80003c82 <iunlockput>
  return 0;
    800055aa:	79a2                	ld	s3,40(sp)
    800055ac:	bf09                	j	800054be <create+0x70>
    return 0;
    800055ae:	892a                	mv	s2,a0
    800055b0:	b739                	j	800054be <create+0x70>

00000000800055b2 <sys_dup>:
{
    800055b2:	7179                	addi	sp,sp,-48
    800055b4:	f406                	sd	ra,40(sp)
    800055b6:	f022                	sd	s0,32(sp)
    800055b8:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    800055ba:	fd840613          	addi	a2,s0,-40
    800055be:	4581                	li	a1,0
    800055c0:	4501                	li	a0,0
    800055c2:	df3ff0ef          	jal	800053b4 <argfd>
    return -1;
    800055c6:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    800055c8:	02054363          	bltz	a0,800055ee <sys_dup+0x3c>
    800055cc:	ec26                	sd	s1,24(sp)
    800055ce:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    800055d0:	fd843483          	ld	s1,-40(s0)
    800055d4:	8526                	mv	a0,s1
    800055d6:	e39ff0ef          	jal	8000540e <fdalloc>
    800055da:	892a                	mv	s2,a0
    return -1;
    800055dc:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    800055de:	00054d63          	bltz	a0,800055f8 <sys_dup+0x46>
  filedup(f);
    800055e2:	8526                	mv	a0,s1
    800055e4:	b36ff0ef          	jal	8000491a <filedup>
  return fd;
    800055e8:	87ca                	mv	a5,s2
    800055ea:	64e2                	ld	s1,24(sp)
    800055ec:	6942                	ld	s2,16(sp)
}
    800055ee:	853e                	mv	a0,a5
    800055f0:	70a2                	ld	ra,40(sp)
    800055f2:	7402                	ld	s0,32(sp)
    800055f4:	6145                	addi	sp,sp,48
    800055f6:	8082                	ret
    800055f8:	64e2                	ld	s1,24(sp)
    800055fa:	6942                	ld	s2,16(sp)
    800055fc:	bfcd                	j	800055ee <sys_dup+0x3c>

00000000800055fe <sys_read>:
{
    800055fe:	7179                	addi	sp,sp,-48
    80005600:	f406                	sd	ra,40(sp)
    80005602:	f022                	sd	s0,32(sp)
    80005604:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005606:	fd840593          	addi	a1,s0,-40
    8000560a:	4505                	li	a0,1
    8000560c:	9f7fd0ef          	jal	80003002 <argaddr>
  argint(2, &n);
    80005610:	fe440593          	addi	a1,s0,-28
    80005614:	4509                	li	a0,2
    80005616:	9d1fd0ef          	jal	80002fe6 <argint>
  if (argfd(0, 0, &f) < 0)
    8000561a:	fe840613          	addi	a2,s0,-24
    8000561e:	4581                	li	a1,0
    80005620:	4501                	li	a0,0
    80005622:	d93ff0ef          	jal	800053b4 <argfd>
    80005626:	87aa                	mv	a5,a0
    return -1;
    80005628:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000562a:	0007ca63          	bltz	a5,8000563e <sys_read+0x40>
  return fileread(f, p, n);
    8000562e:	fe442603          	lw	a2,-28(s0)
    80005632:	fd843583          	ld	a1,-40(s0)
    80005636:	fe843503          	ld	a0,-24(s0)
    8000563a:	c58ff0ef          	jal	80004a92 <fileread>
}
    8000563e:	70a2                	ld	ra,40(sp)
    80005640:	7402                	ld	s0,32(sp)
    80005642:	6145                	addi	sp,sp,48
    80005644:	8082                	ret

0000000080005646 <sys_write>:
{
    80005646:	7179                	addi	sp,sp,-48
    80005648:	f406                	sd	ra,40(sp)
    8000564a:	f022                	sd	s0,32(sp)
    8000564c:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000564e:	fd840593          	addi	a1,s0,-40
    80005652:	4505                	li	a0,1
    80005654:	9affd0ef          	jal	80003002 <argaddr>
  argint(2, &n);
    80005658:	fe440593          	addi	a1,s0,-28
    8000565c:	4509                	li	a0,2
    8000565e:	989fd0ef          	jal	80002fe6 <argint>
  if (argfd(0, 0, &f) < 0)
    80005662:	fe840613          	addi	a2,s0,-24
    80005666:	4581                	li	a1,0
    80005668:	4501                	li	a0,0
    8000566a:	d4bff0ef          	jal	800053b4 <argfd>
    8000566e:	87aa                	mv	a5,a0
    return -1;
    80005670:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80005672:	0007ca63          	bltz	a5,80005686 <sys_write+0x40>
  return filewrite(f, p, n);
    80005676:	fe442603          	lw	a2,-28(s0)
    8000567a:	fd843583          	ld	a1,-40(s0)
    8000567e:	fe843503          	ld	a0,-24(s0)
    80005682:	cdeff0ef          	jal	80004b60 <filewrite>
}
    80005686:	70a2                	ld	ra,40(sp)
    80005688:	7402                	ld	s0,32(sp)
    8000568a:	6145                	addi	sp,sp,48
    8000568c:	8082                	ret

000000008000568e <sys_close>:
{
    8000568e:	1101                	addi	sp,sp,-32
    80005690:	ec06                	sd	ra,24(sp)
    80005692:	e822                	sd	s0,16(sp)
    80005694:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    80005696:	fe040613          	addi	a2,s0,-32
    8000569a:	fec40593          	addi	a1,s0,-20
    8000569e:	4501                	li	a0,0
    800056a0:	d15ff0ef          	jal	800053b4 <argfd>
    return -1;
    800056a4:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    800056a6:	02054163          	bltz	a0,800056c8 <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    800056aa:	b0afc0ef          	jal	800019b4 <myproc>
    800056ae:	fec42783          	lw	a5,-20(s0)
    800056b2:	078e                	slli	a5,a5,0x3
    800056b4:	0e078793          	addi	a5,a5,224
    800056b8:	953e                	add	a0,a0,a5
    800056ba:	00053423          	sd	zero,8(a0)
  fileclose(f);
    800056be:	fe043503          	ld	a0,-32(s0)
    800056c2:	a9eff0ef          	jal	80004960 <fileclose>
  return 0;
    800056c6:	4781                	li	a5,0
}
    800056c8:	853e                	mv	a0,a5
    800056ca:	60e2                	ld	ra,24(sp)
    800056cc:	6442                	ld	s0,16(sp)
    800056ce:	6105                	addi	sp,sp,32
    800056d0:	8082                	ret

00000000800056d2 <sys_fstat>:
{
    800056d2:	1101                	addi	sp,sp,-32
    800056d4:	ec06                	sd	ra,24(sp)
    800056d6:	e822                	sd	s0,16(sp)
    800056d8:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    800056da:	fe040593          	addi	a1,s0,-32
    800056de:	4505                	li	a0,1
    800056e0:	923fd0ef          	jal	80003002 <argaddr>
  if (argfd(0, 0, &f) < 0)
    800056e4:	fe840613          	addi	a2,s0,-24
    800056e8:	4581                	li	a1,0
    800056ea:	4501                	li	a0,0
    800056ec:	cc9ff0ef          	jal	800053b4 <argfd>
    800056f0:	87aa                	mv	a5,a0
    return -1;
    800056f2:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800056f4:	0007c863          	bltz	a5,80005704 <sys_fstat+0x32>
  return filestat(f, st);
    800056f8:	fe043583          	ld	a1,-32(s0)
    800056fc:	fe843503          	ld	a0,-24(s0)
    80005700:	b22ff0ef          	jal	80004a22 <filestat>
}
    80005704:	60e2                	ld	ra,24(sp)
    80005706:	6442                	ld	s0,16(sp)
    80005708:	6105                	addi	sp,sp,32
    8000570a:	8082                	ret

000000008000570c <sys_link>:
{
    8000570c:	7169                	addi	sp,sp,-304
    8000570e:	f606                	sd	ra,296(sp)
    80005710:	f222                	sd	s0,288(sp)
    80005712:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005714:	08000613          	li	a2,128
    80005718:	ed040593          	addi	a1,s0,-304
    8000571c:	4501                	li	a0,0
    8000571e:	901fd0ef          	jal	8000301e <argstr>
    return -1;
    80005722:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005724:	10054163          	bltz	a0,80005826 <sys_link+0x11a>
    80005728:	08000613          	li	a2,128
    8000572c:	f5040593          	addi	a1,s0,-176
    80005730:	4505                	li	a0,1
    80005732:	8edfd0ef          	jal	8000301e <argstr>
    return -1;
    80005736:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005738:	0e054763          	bltz	a0,80005826 <sys_link+0x11a>
    8000573c:	ee26                	sd	s1,280(sp)
  begin_op();
    8000573e:	d69fe0ef          	jal	800044a6 <begin_op>
  if ((ip = namei(old)) == 0) {
    80005742:	ed040513          	addi	a0,s0,-304
    80005746:	b83fe0ef          	jal	800042c8 <namei>
    8000574a:	84aa                	mv	s1,a0
    8000574c:	cd35                	beqz	a0,800057c8 <sys_link+0xbc>
  ilock(ip);
    8000574e:	ae0fe0ef          	jal	80003a2e <ilock>
  if (ip->type == T_DIR) {
    80005752:	04449703          	lh	a4,68(s1)
    80005756:	4785                	li	a5,1
    80005758:	06f70d63          	beq	a4,a5,800057d2 <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    8000575c:	04a49783          	lh	a5,74(s1)
    80005760:	6721                	lui	a4,0x8
    80005762:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80005764:	06e78f63          	beq	a5,a4,800057e2 <sys_link+0xd6>
    80005768:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    8000576a:	2785                	addiw	a5,a5,1
    8000576c:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005770:	8526                	mv	a0,s1
    80005772:	a08fe0ef          	jal	8000397a <iupdate>
  iunlock(ip);
    80005776:	8526                	mv	a0,s1
    80005778:	b64fe0ef          	jal	80003adc <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    8000577c:	fd040593          	addi	a1,s0,-48
    80005780:	f5040513          	addi	a0,s0,-176
    80005784:	b5ffe0ef          	jal	800042e2 <nameiparent>
    80005788:	892a                	mv	s2,a0
    8000578a:	c93d                	beqz	a0,80005800 <sys_link+0xf4>
  ilock(dp);
    8000578c:	aa2fe0ef          	jal	80003a2e <ilock>
  if (dp->nlink == 0) {
    80005790:	04a91783          	lh	a5,74(s2)
    80005794:	cfb9                	beqz	a5,800057f2 <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    80005796:	854a                	mv	a0,s2
    80005798:	00092703          	lw	a4,0(s2)
    8000579c:	409c                	lw	a5,0(s1)
    8000579e:	04f71e63          	bne	a4,a5,800057fa <sys_link+0xee>
    800057a2:	40d0                	lw	a2,4(s1)
    800057a4:	fd040593          	addi	a1,s0,-48
    800057a8:	a77fe0ef          	jal	8000421e <dirlink>
    800057ac:	04054763          	bltz	a0,800057fa <sys_link+0xee>
  iunlockput(dp);
    800057b0:	854a                	mv	a0,s2
    800057b2:	cd0fe0ef          	jal	80003c82 <iunlockput>
  iput(ip);
    800057b6:	8526                	mv	a0,s1
    800057b8:	bf8fe0ef          	jal	80003bb0 <iput>
  end_op();
    800057bc:	d77fe0ef          	jal	80004532 <end_op>
  return 0;
    800057c0:	4781                	li	a5,0
    800057c2:	64f2                	ld	s1,280(sp)
    800057c4:	6952                	ld	s2,272(sp)
    800057c6:	a085                	j	80005826 <sys_link+0x11a>
    end_op();
    800057c8:	d6bfe0ef          	jal	80004532 <end_op>
    return -1;
    800057cc:	57fd                	li	a5,-1
    800057ce:	64f2                	ld	s1,280(sp)
    800057d0:	a899                	j	80005826 <sys_link+0x11a>
    iunlockput(ip);
    800057d2:	8526                	mv	a0,s1
    800057d4:	caefe0ef          	jal	80003c82 <iunlockput>
    end_op();
    800057d8:	d5bfe0ef          	jal	80004532 <end_op>
    return -1;
    800057dc:	57fd                	li	a5,-1
    800057de:	64f2                	ld	s1,280(sp)
    800057e0:	a099                	j	80005826 <sys_link+0x11a>
    iunlockput(ip);
    800057e2:	8526                	mv	a0,s1
    800057e4:	c9efe0ef          	jal	80003c82 <iunlockput>
    end_op();
    800057e8:	d4bfe0ef          	jal	80004532 <end_op>
    return -1;
    800057ec:	57fd                	li	a5,-1
    800057ee:	64f2                	ld	s1,280(sp)
    800057f0:	a81d                	j	80005826 <sys_link+0x11a>
    iunlockput(dp);
    800057f2:	854a                	mv	a0,s2
    800057f4:	c8efe0ef          	jal	80003c82 <iunlockput>
    goto bad;
    800057f8:	a021                	j	80005800 <sys_link+0xf4>
    iunlockput(dp);
    800057fa:	854a                	mv	a0,s2
    800057fc:	c86fe0ef          	jal	80003c82 <iunlockput>
  ilock(ip);
    80005800:	8526                	mv	a0,s1
    80005802:	a2cfe0ef          	jal	80003a2e <ilock>
  ip->nlink--;
    80005806:	04a4d783          	lhu	a5,74(s1)
    8000580a:	37fd                	addiw	a5,a5,-1
    8000580c:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005810:	8526                	mv	a0,s1
    80005812:	968fe0ef          	jal	8000397a <iupdate>
  iunlockput(ip);
    80005816:	8526                	mv	a0,s1
    80005818:	c6afe0ef          	jal	80003c82 <iunlockput>
  end_op();
    8000581c:	d17fe0ef          	jal	80004532 <end_op>
  return -1;
    80005820:	57fd                	li	a5,-1
    80005822:	64f2                	ld	s1,280(sp)
    80005824:	6952                	ld	s2,272(sp)
}
    80005826:	853e                	mv	a0,a5
    80005828:	70b2                	ld	ra,296(sp)
    8000582a:	7412                	ld	s0,288(sp)
    8000582c:	6155                	addi	sp,sp,304
    8000582e:	8082                	ret

0000000080005830 <sys_unlink>:
{
    80005830:	7151                	addi	sp,sp,-240
    80005832:	f586                	sd	ra,232(sp)
    80005834:	f1a2                	sd	s0,224(sp)
    80005836:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80005838:	08000613          	li	a2,128
    8000583c:	f3040593          	addi	a1,s0,-208
    80005840:	4501                	li	a0,0
    80005842:	fdcfd0ef          	jal	8000301e <argstr>
    80005846:	14054d63          	bltz	a0,800059a0 <sys_unlink+0x170>
    8000584a:	eda6                	sd	s1,216(sp)
  begin_op();
    8000584c:	c5bfe0ef          	jal	800044a6 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    80005850:	fb040593          	addi	a1,s0,-80
    80005854:	f3040513          	addi	a0,s0,-208
    80005858:	a8bfe0ef          	jal	800042e2 <nameiparent>
    8000585c:	84aa                	mv	s1,a0
    8000585e:	c955                	beqz	a0,80005912 <sys_unlink+0xe2>
  ilock(dp);
    80005860:	9cefe0ef          	jal	80003a2e <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005864:	00003597          	auipc	a1,0x3
    80005868:	d8c58593          	addi	a1,a1,-628 # 800085f0 <etext+0x5f0>
    8000586c:	fb040513          	addi	a0,s0,-80
    80005870:	f90fe0ef          	jal	80004000 <namecmp>
    80005874:	10050b63          	beqz	a0,8000598a <sys_unlink+0x15a>
    80005878:	00003597          	auipc	a1,0x3
    8000587c:	d8058593          	addi	a1,a1,-640 # 800085f8 <etext+0x5f8>
    80005880:	fb040513          	addi	a0,s0,-80
    80005884:	f7cfe0ef          	jal	80004000 <namecmp>
    80005888:	10050163          	beqz	a0,8000598a <sys_unlink+0x15a>
    8000588c:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    8000588e:	f2c40613          	addi	a2,s0,-212
    80005892:	fb040593          	addi	a1,s0,-80
    80005896:	8526                	mv	a0,s1
    80005898:	f7efe0ef          	jal	80004016 <dirlookup>
    8000589c:	892a                	mv	s2,a0
    8000589e:	0e050563          	beqz	a0,80005988 <sys_unlink+0x158>
    800058a2:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800058a4:	98afe0ef          	jal	80003a2e <ilock>
  if (ip->nlink < 1)
    800058a8:	04a91783          	lh	a5,74(s2)
    800058ac:	06f05863          	blez	a5,8000591c <sys_unlink+0xec>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    800058b0:	04491703          	lh	a4,68(s2)
    800058b4:	4785                	li	a5,1
    800058b6:	06f70963          	beq	a4,a5,80005928 <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    800058ba:	fc040993          	addi	s3,s0,-64
    800058be:	4641                	li	a2,16
    800058c0:	4581                	li	a1,0
    800058c2:	854e                	mv	a0,s3
    800058c4:	c24fb0ef          	jal	80000ce8 <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800058c8:	4741                	li	a4,16
    800058ca:	f2c42683          	lw	a3,-212(s0)
    800058ce:	864e                	mv	a2,s3
    800058d0:	4581                	li	a1,0
    800058d2:	8526                	mv	a0,s1
    800058d4:	e26fe0ef          	jal	80003efa <writei>
    800058d8:	47c1                	li	a5,16
    800058da:	08f51863          	bne	a0,a5,8000596a <sys_unlink+0x13a>
  if (ip->type == T_DIR) {
    800058de:	04491703          	lh	a4,68(s2)
    800058e2:	4785                	li	a5,1
    800058e4:	08f70963          	beq	a4,a5,80005976 <sys_unlink+0x146>
  iunlockput(dp);
    800058e8:	8526                	mv	a0,s1
    800058ea:	b98fe0ef          	jal	80003c82 <iunlockput>
  ip->nlink--;
    800058ee:	04a95783          	lhu	a5,74(s2)
    800058f2:	37fd                	addiw	a5,a5,-1
    800058f4:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    800058f8:	854a                	mv	a0,s2
    800058fa:	880fe0ef          	jal	8000397a <iupdate>
  iunlockput(ip);
    800058fe:	854a                	mv	a0,s2
    80005900:	b82fe0ef          	jal	80003c82 <iunlockput>
  end_op();
    80005904:	c2ffe0ef          	jal	80004532 <end_op>
  return 0;
    80005908:	4501                	li	a0,0
    8000590a:	64ee                	ld	s1,216(sp)
    8000590c:	694e                	ld	s2,208(sp)
    8000590e:	69ae                	ld	s3,200(sp)
    80005910:	a061                	j	80005998 <sys_unlink+0x168>
    end_op();
    80005912:	c21fe0ef          	jal	80004532 <end_op>
    return -1;
    80005916:	557d                	li	a0,-1
    80005918:	64ee                	ld	s1,216(sp)
    8000591a:	a8bd                	j	80005998 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    8000591c:	00003517          	auipc	a0,0x3
    80005920:	ce450513          	addi	a0,a0,-796 # 80008600 <etext+0x600>
    80005924:	f11fa0ef          	jal	80000834 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005928:	04c92703          	lw	a4,76(s2)
    8000592c:	02000793          	li	a5,32
    80005930:	f8e7f5e3          	bgeu	a5,a4,800058ba <sys_unlink+0x8a>
    80005934:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005936:	4741                	li	a4,16
    80005938:	86ce                	mv	a3,s3
    8000593a:	f1840613          	addi	a2,s0,-232
    8000593e:	4581                	li	a1,0
    80005940:	854a                	mv	a0,s2
    80005942:	cc6fe0ef          	jal	80003e08 <readi>
    80005946:	47c1                	li	a5,16
    80005948:	00f51b63          	bne	a0,a5,8000595e <sys_unlink+0x12e>
    if (de.inum != 0)
    8000594c:	f1845783          	lhu	a5,-232(s0)
    80005950:	ebb1                	bnez	a5,800059a4 <sys_unlink+0x174>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005952:	29c1                	addiw	s3,s3,16
    80005954:	04c92783          	lw	a5,76(s2)
    80005958:	fcf9efe3          	bltu	s3,a5,80005936 <sys_unlink+0x106>
    8000595c:	bfb9                	j	800058ba <sys_unlink+0x8a>
      panic("isdirempty: readi");
    8000595e:	00003517          	auipc	a0,0x3
    80005962:	cba50513          	addi	a0,a0,-838 # 80008618 <etext+0x618>
    80005966:	ecffa0ef          	jal	80000834 <panic>
    panic("unlink: writei");
    8000596a:	00003517          	auipc	a0,0x3
    8000596e:	cc650513          	addi	a0,a0,-826 # 80008630 <etext+0x630>
    80005972:	ec3fa0ef          	jal	80000834 <panic>
    dp->nlink--;
    80005976:	04a4d783          	lhu	a5,74(s1)
    8000597a:	37fd                	addiw	a5,a5,-1
    8000597c:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005980:	8526                	mv	a0,s1
    80005982:	ff9fd0ef          	jal	8000397a <iupdate>
    80005986:	b78d                	j	800058e8 <sys_unlink+0xb8>
    80005988:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    8000598a:	8526                	mv	a0,s1
    8000598c:	af6fe0ef          	jal	80003c82 <iunlockput>
  end_op();
    80005990:	ba3fe0ef          	jal	80004532 <end_op>
  return -1;
    80005994:	557d                	li	a0,-1
    80005996:	64ee                	ld	s1,216(sp)
}
    80005998:	70ae                	ld	ra,232(sp)
    8000599a:	740e                	ld	s0,224(sp)
    8000599c:	616d                	addi	sp,sp,240
    8000599e:	8082                	ret
    return -1;
    800059a0:	557d                	li	a0,-1
    800059a2:	bfdd                	j	80005998 <sys_unlink+0x168>
    iunlockput(ip);
    800059a4:	854a                	mv	a0,s2
    800059a6:	adcfe0ef          	jal	80003c82 <iunlockput>
    goto bad;
    800059aa:	694e                	ld	s2,208(sp)
    800059ac:	69ae                	ld	s3,200(sp)
    800059ae:	bff1                	j	8000598a <sys_unlink+0x15a>

00000000800059b0 <sys_open>:

uint64
sys_open(void)
{
    800059b0:	7131                	addi	sp,sp,-192
    800059b2:	fd06                	sd	ra,184(sp)
    800059b4:	f922                	sd	s0,176(sp)
    800059b6:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800059b8:	f4c40593          	addi	a1,s0,-180
    800059bc:	4505                	li	a0,1
    800059be:	e28fd0ef          	jal	80002fe6 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800059c2:	08000613          	li	a2,128
    800059c6:	f5040593          	addi	a1,s0,-176
    800059ca:	4501                	li	a0,0
    800059cc:	e52fd0ef          	jal	8000301e <argstr>
    800059d0:	87aa                	mv	a5,a0
    return -1;
    800059d2:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    800059d4:	0a07c363          	bltz	a5,80005a7a <sys_open+0xca>
    800059d8:	f526                	sd	s1,168(sp)

  begin_op();
    800059da:	acdfe0ef          	jal	800044a6 <begin_op>

  if (omode & O_CREATE) {
    800059de:	f4c42783          	lw	a5,-180(s0)
    800059e2:	2007f793          	andi	a5,a5,512
    800059e6:	c3dd                	beqz	a5,80005a8c <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    800059e8:	4681                	li	a3,0
    800059ea:	4601                	li	a2,0
    800059ec:	4589                	li	a1,2
    800059ee:	f5040513          	addi	a0,s0,-176
    800059f2:	a5dff0ef          	jal	8000544e <create>
    800059f6:	84aa                	mv	s1,a0
    if (ip == 0) {
    800059f8:	c549                	beqz	a0,80005a82 <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    800059fa:	04449703          	lh	a4,68(s1)
    800059fe:	478d                	li	a5,3
    80005a00:	00f71763          	bne	a4,a5,80005a0e <sys_open+0x5e>
    80005a04:	0464d703          	lhu	a4,70(s1)
    80005a08:	47a5                	li	a5,9
    80005a0a:	0ae7ee63          	bltu	a5,a4,80005ac6 <sys_open+0x116>
    80005a0e:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    80005a10:	eadfe0ef          	jal	800048bc <filealloc>
    80005a14:	892a                	mv	s2,a0
    80005a16:	c561                	beqz	a0,80005ade <sys_open+0x12e>
    80005a18:	ed4e                	sd	s3,152(sp)
    80005a1a:	9f5ff0ef          	jal	8000540e <fdalloc>
    80005a1e:	89aa                	mv	s3,a0
    80005a20:	0a054b63          	bltz	a0,80005ad6 <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80005a24:	04449703          	lh	a4,68(s1)
    80005a28:	478d                	li	a5,3
    80005a2a:	0cf70363          	beq	a4,a5,80005af0 <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005a2e:	4789                	li	a5,2
    80005a30:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005a34:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005a38:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005a3c:	f4c42783          	lw	a5,-180(s0)
    80005a40:	0017f713          	andi	a4,a5,1
    80005a44:	00174713          	xori	a4,a4,1
    80005a48:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005a4c:	0037f713          	andi	a4,a5,3
    80005a50:	00e03733          	snez	a4,a4
    80005a54:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    80005a58:	4007f793          	andi	a5,a5,1024
    80005a5c:	c791                	beqz	a5,80005a68 <sys_open+0xb8>
    80005a5e:	04449703          	lh	a4,68(s1)
    80005a62:	4789                	li	a5,2
    80005a64:	08f70d63          	beq	a4,a5,80005afe <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    80005a68:	8526                	mv	a0,s1
    80005a6a:	872fe0ef          	jal	80003adc <iunlock>
  end_op();
    80005a6e:	ac5fe0ef          	jal	80004532 <end_op>

  return fd;
    80005a72:	854e                	mv	a0,s3
    80005a74:	74aa                	ld	s1,168(sp)
    80005a76:	790a                	ld	s2,160(sp)
    80005a78:	69ea                	ld	s3,152(sp)
}
    80005a7a:	70ea                	ld	ra,184(sp)
    80005a7c:	744a                	ld	s0,176(sp)
    80005a7e:	6129                	addi	sp,sp,192
    80005a80:	8082                	ret
      end_op();
    80005a82:	ab1fe0ef          	jal	80004532 <end_op>
      return -1;
    80005a86:	557d                	li	a0,-1
    80005a88:	74aa                	ld	s1,168(sp)
    80005a8a:	bfc5                	j	80005a7a <sys_open+0xca>
    if ((ip = namei(path)) == 0) {
    80005a8c:	f5040513          	addi	a0,s0,-176
    80005a90:	839fe0ef          	jal	800042c8 <namei>
    80005a94:	84aa                	mv	s1,a0
    80005a96:	c11d                	beqz	a0,80005abc <sys_open+0x10c>
    ilock(ip);
    80005a98:	f97fd0ef          	jal	80003a2e <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005a9c:	04449703          	lh	a4,68(s1)
    80005aa0:	4785                	li	a5,1
    80005aa2:	f4f71ce3          	bne	a4,a5,800059fa <sys_open+0x4a>
    80005aa6:	f4c42783          	lw	a5,-180(s0)
    80005aaa:	d3b5                	beqz	a5,80005a0e <sys_open+0x5e>
      iunlockput(ip);
    80005aac:	8526                	mv	a0,s1
    80005aae:	9d4fe0ef          	jal	80003c82 <iunlockput>
      end_op();
    80005ab2:	a81fe0ef          	jal	80004532 <end_op>
      return -1;
    80005ab6:	557d                	li	a0,-1
    80005ab8:	74aa                	ld	s1,168(sp)
    80005aba:	b7c1                	j	80005a7a <sys_open+0xca>
      end_op();
    80005abc:	a77fe0ef          	jal	80004532 <end_op>
      return -1;
    80005ac0:	557d                	li	a0,-1
    80005ac2:	74aa                	ld	s1,168(sp)
    80005ac4:	bf5d                	j	80005a7a <sys_open+0xca>
    iunlockput(ip);
    80005ac6:	8526                	mv	a0,s1
    80005ac8:	9bafe0ef          	jal	80003c82 <iunlockput>
    end_op();
    80005acc:	a67fe0ef          	jal	80004532 <end_op>
    return -1;
    80005ad0:	557d                	li	a0,-1
    80005ad2:	74aa                	ld	s1,168(sp)
    80005ad4:	b75d                	j	80005a7a <sys_open+0xca>
      fileclose(f);
    80005ad6:	854a                	mv	a0,s2
    80005ad8:	e89fe0ef          	jal	80004960 <fileclose>
    80005adc:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80005ade:	8526                	mv	a0,s1
    80005ae0:	9a2fe0ef          	jal	80003c82 <iunlockput>
    end_op();
    80005ae4:	a4ffe0ef          	jal	80004532 <end_op>
    return -1;
    80005ae8:	557d                	li	a0,-1
    80005aea:	74aa                	ld	s1,168(sp)
    80005aec:	790a                	ld	s2,160(sp)
    80005aee:	b771                	j	80005a7a <sys_open+0xca>
    f->type = FD_DEVICE;
    80005af0:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005af4:	04649783          	lh	a5,70(s1)
    80005af8:	02f91223          	sh	a5,36(s2)
    80005afc:	bf35                	j	80005a38 <sys_open+0x88>
    itrunc(ip);
    80005afe:	8526                	mv	a0,s1
    80005b00:	81cfe0ef          	jal	80003b1c <itrunc>
    80005b04:	b795                	j	80005a68 <sys_open+0xb8>

0000000080005b06 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005b06:	7175                	addi	sp,sp,-144
    80005b08:	e506                	sd	ra,136(sp)
    80005b0a:	e122                	sd	s0,128(sp)
    80005b0c:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005b0e:	999fe0ef          	jal	800044a6 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    80005b12:	08000613          	li	a2,128
    80005b16:	f7040593          	addi	a1,s0,-144
    80005b1a:	4501                	li	a0,0
    80005b1c:	d02fd0ef          	jal	8000301e <argstr>
    80005b20:	02054363          	bltz	a0,80005b46 <sys_mkdir+0x40>
    80005b24:	4681                	li	a3,0
    80005b26:	4601                	li	a2,0
    80005b28:	4585                	li	a1,1
    80005b2a:	f7040513          	addi	a0,s0,-144
    80005b2e:	921ff0ef          	jal	8000544e <create>
    80005b32:	c911                	beqz	a0,80005b46 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005b34:	94efe0ef          	jal	80003c82 <iunlockput>
  end_op();
    80005b38:	9fbfe0ef          	jal	80004532 <end_op>
  return 0;
    80005b3c:	4501                	li	a0,0
}
    80005b3e:	60aa                	ld	ra,136(sp)
    80005b40:	640a                	ld	s0,128(sp)
    80005b42:	6149                	addi	sp,sp,144
    80005b44:	8082                	ret
    end_op();
    80005b46:	9edfe0ef          	jal	80004532 <end_op>
    return -1;
    80005b4a:	557d                	li	a0,-1
    80005b4c:	bfcd                	j	80005b3e <sys_mkdir+0x38>

0000000080005b4e <sys_mknod>:

uint64
sys_mknod(void)
{
    80005b4e:	7135                	addi	sp,sp,-160
    80005b50:	ed06                	sd	ra,152(sp)
    80005b52:	e922                	sd	s0,144(sp)
    80005b54:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005b56:	951fe0ef          	jal	800044a6 <begin_op>
  argint(1, &major);
    80005b5a:	f6c40593          	addi	a1,s0,-148
    80005b5e:	4505                	li	a0,1
    80005b60:	c86fd0ef          	jal	80002fe6 <argint>
  argint(2, &minor);
    80005b64:	f6840593          	addi	a1,s0,-152
    80005b68:	4509                	li	a0,2
    80005b6a:	c7cfd0ef          	jal	80002fe6 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005b6e:	08000613          	li	a2,128
    80005b72:	f7040593          	addi	a1,s0,-144
    80005b76:	4501                	li	a0,0
    80005b78:	ca6fd0ef          	jal	8000301e <argstr>
    80005b7c:	02054563          	bltz	a0,80005ba6 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    80005b80:	f6841683          	lh	a3,-152(s0)
    80005b84:	f6c41603          	lh	a2,-148(s0)
    80005b88:	458d                	li	a1,3
    80005b8a:	f7040513          	addi	a0,s0,-144
    80005b8e:	8c1ff0ef          	jal	8000544e <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005b92:	c911                	beqz	a0,80005ba6 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005b94:	8eefe0ef          	jal	80003c82 <iunlockput>
  end_op();
    80005b98:	99bfe0ef          	jal	80004532 <end_op>
  return 0;
    80005b9c:	4501                	li	a0,0
}
    80005b9e:	60ea                	ld	ra,152(sp)
    80005ba0:	644a                	ld	s0,144(sp)
    80005ba2:	610d                	addi	sp,sp,160
    80005ba4:	8082                	ret
    end_op();
    80005ba6:	98dfe0ef          	jal	80004532 <end_op>
    return -1;
    80005baa:	557d                	li	a0,-1
    80005bac:	bfcd                	j	80005b9e <sys_mknod+0x50>

0000000080005bae <sys_chdir>:

uint64
sys_chdir(void)
{
    80005bae:	7135                	addi	sp,sp,-160
    80005bb0:	ed06                	sd	ra,152(sp)
    80005bb2:	e922                	sd	s0,144(sp)
    80005bb4:	e14a                	sd	s2,128(sp)
    80005bb6:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005bb8:	dfdfb0ef          	jal	800019b4 <myproc>
    80005bbc:	892a                	mv	s2,a0

  begin_op();
    80005bbe:	8e9fe0ef          	jal	800044a6 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    80005bc2:	08000613          	li	a2,128
    80005bc6:	f6040593          	addi	a1,s0,-160
    80005bca:	4501                	li	a0,0
    80005bcc:	c52fd0ef          	jal	8000301e <argstr>
    80005bd0:	04054363          	bltz	a0,80005c16 <sys_chdir+0x68>
    80005bd4:	e526                	sd	s1,136(sp)
    80005bd6:	f6040513          	addi	a0,s0,-160
    80005bda:	eeefe0ef          	jal	800042c8 <namei>
    80005bde:	84aa                	mv	s1,a0
    80005be0:	c915                	beqz	a0,80005c14 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005be2:	e4dfd0ef          	jal	80003a2e <ilock>
  if (ip->type != T_DIR) {
    80005be6:	04449703          	lh	a4,68(s1)
    80005bea:	4785                	li	a5,1
    80005bec:	02f71963          	bne	a4,a5,80005c1e <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005bf0:	8526                	mv	a0,s1
    80005bf2:	eebfd0ef          	jal	80003adc <iunlock>
  iput(p->cwd);
    80005bf6:	16893503          	ld	a0,360(s2)
    80005bfa:	fb7fd0ef          	jal	80003bb0 <iput>
  end_op();
    80005bfe:	935fe0ef          	jal	80004532 <end_op>
  p->cwd = ip;
    80005c02:	16993423          	sd	s1,360(s2)
  return 0;
    80005c06:	4501                	li	a0,0
    80005c08:	64aa                	ld	s1,136(sp)
}
    80005c0a:	60ea                	ld	ra,152(sp)
    80005c0c:	644a                	ld	s0,144(sp)
    80005c0e:	690a                	ld	s2,128(sp)
    80005c10:	610d                	addi	sp,sp,160
    80005c12:	8082                	ret
    80005c14:	64aa                	ld	s1,136(sp)
    end_op();
    80005c16:	91dfe0ef          	jal	80004532 <end_op>
    return -1;
    80005c1a:	557d                	li	a0,-1
    80005c1c:	b7fd                	j	80005c0a <sys_chdir+0x5c>
    iunlockput(ip);
    80005c1e:	8526                	mv	a0,s1
    80005c20:	862fe0ef          	jal	80003c82 <iunlockput>
    end_op();
    80005c24:	90ffe0ef          	jal	80004532 <end_op>
    return -1;
    80005c28:	557d                	li	a0,-1
    80005c2a:	64aa                	ld	s1,136(sp)
    80005c2c:	bff9                	j	80005c0a <sys_chdir+0x5c>

0000000080005c2e <sys_exec>:

uint64
sys_exec(void)
{
    80005c2e:	7105                	addi	sp,sp,-480
    80005c30:	ef86                	sd	ra,472(sp)
    80005c32:	eba2                	sd	s0,464(sp)
    80005c34:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005c36:	e2840593          	addi	a1,s0,-472
    80005c3a:	4505                	li	a0,1
    80005c3c:	bc6fd0ef          	jal	80003002 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    80005c40:	08000613          	li	a2,128
    80005c44:	f3040593          	addi	a1,s0,-208
    80005c48:	4501                	li	a0,0
    80005c4a:	bd4fd0ef          	jal	8000301e <argstr>
    80005c4e:	87aa                	mv	a5,a0
    return -1;
    80005c50:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005c52:	0e07c063          	bltz	a5,80005d32 <sys_exec+0x104>
    80005c56:	e7a6                	sd	s1,456(sp)
    80005c58:	e3ca                	sd	s2,448(sp)
    80005c5a:	ff4e                	sd	s3,440(sp)
    80005c5c:	fb52                	sd	s4,432(sp)
    80005c5e:	f756                	sd	s5,424(sp)
    80005c60:	f35a                	sd	s6,416(sp)
    80005c62:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005c64:	e3040a13          	addi	s4,s0,-464
    80005c68:	10000613          	li	a2,256
    80005c6c:	4581                	li	a1,0
    80005c6e:	8552                	mv	a0,s4
    80005c70:	878fb0ef          	jal	80000ce8 <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    80005c74:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005c76:	89d2                	mv	s3,s4
    80005c78:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005c7a:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005c7e:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    80005c80:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    80005c84:	00391513          	slli	a0,s2,0x3
    80005c88:	85d6                	mv	a1,s5
    80005c8a:	e2843783          	ld	a5,-472(s0)
    80005c8e:	953e                	add	a0,a0,a5
    80005c90:	acafd0ef          	jal	80002f5a <fetchaddr>
    80005c94:	02054663          	bltz	a0,80005cc0 <sys_exec+0x92>
    if (uarg == 0) {
    80005c98:	e2043783          	ld	a5,-480(s0)
    80005c9c:	c7a1                	beqz	a5,80005ce4 <sys_exec+0xb6>
    argv[i] = kalloc();
    80005c9e:	eb1fa0ef          	jal	80000b4e <kalloc>
    80005ca2:	85aa                	mv	a1,a0
    80005ca4:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    80005ca8:	cd01                	beqz	a0,80005cc0 <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005caa:	865a                	mv	a2,s6
    80005cac:	e2043503          	ld	a0,-480(s0)
    80005cb0:	af4fd0ef          	jal	80002fa4 <fetchstr>
    80005cb4:	00054663          	bltz	a0,80005cc0 <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    80005cb8:	0905                	addi	s2,s2,1
    80005cba:	09a1                	addi	s3,s3,8
    80005cbc:	fd7914e3          	bne	s2,s7,80005c84 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005cc0:	100a0a13          	addi	s4,s4,256
    80005cc4:	6088                	ld	a0,0(s1)
    80005cc6:	cd31                	beqz	a0,80005d22 <sys_exec+0xf4>
    kfree(argv[i]);
    80005cc8:	d9ffa0ef          	jal	80000a66 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005ccc:	04a1                	addi	s1,s1,8
    80005cce:	ff449be3          	bne	s1,s4,80005cc4 <sys_exec+0x96>
  return -1;
    80005cd2:	557d                	li	a0,-1
    80005cd4:	64be                	ld	s1,456(sp)
    80005cd6:	691e                	ld	s2,448(sp)
    80005cd8:	79fa                	ld	s3,440(sp)
    80005cda:	7a5a                	ld	s4,432(sp)
    80005cdc:	7aba                	ld	s5,424(sp)
    80005cde:	7b1a                	ld	s6,416(sp)
    80005ce0:	6bfa                	ld	s7,408(sp)
    80005ce2:	a881                	j	80005d32 <sys_exec+0x104>
      argv[i] = 0;
    80005ce4:	0009079b          	sext.w	a5,s2
    80005ce8:	e3040593          	addi	a1,s0,-464
    80005cec:	078e                	slli	a5,a5,0x3
    80005cee:	97ae                	add	a5,a5,a1
    80005cf0:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005cf4:	f3040513          	addi	a0,s0,-208
    80005cf8:	b26ff0ef          	jal	8000501e <kexec>
    80005cfc:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005cfe:	100a0a13          	addi	s4,s4,256
    80005d02:	6088                	ld	a0,0(s1)
    80005d04:	c511                	beqz	a0,80005d10 <sys_exec+0xe2>
    kfree(argv[i]);
    80005d06:	d61fa0ef          	jal	80000a66 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005d0a:	04a1                	addi	s1,s1,8
    80005d0c:	ff449be3          	bne	s1,s4,80005d02 <sys_exec+0xd4>
  return ret;
    80005d10:	854a                	mv	a0,s2
    80005d12:	64be                	ld	s1,456(sp)
    80005d14:	691e                	ld	s2,448(sp)
    80005d16:	79fa                	ld	s3,440(sp)
    80005d18:	7a5a                	ld	s4,432(sp)
    80005d1a:	7aba                	ld	s5,424(sp)
    80005d1c:	7b1a                	ld	s6,416(sp)
    80005d1e:	6bfa                	ld	s7,408(sp)
    80005d20:	a809                	j	80005d32 <sys_exec+0x104>
  return -1;
    80005d22:	557d                	li	a0,-1
    80005d24:	64be                	ld	s1,456(sp)
    80005d26:	691e                	ld	s2,448(sp)
    80005d28:	79fa                	ld	s3,440(sp)
    80005d2a:	7a5a                	ld	s4,432(sp)
    80005d2c:	7aba                	ld	s5,424(sp)
    80005d2e:	7b1a                	ld	s6,416(sp)
    80005d30:	6bfa                	ld	s7,408(sp)
}
    80005d32:	60fe                	ld	ra,472(sp)
    80005d34:	645e                	ld	s0,464(sp)
    80005d36:	613d                	addi	sp,sp,480
    80005d38:	8082                	ret

0000000080005d3a <sys_pipe>:

uint64
sys_pipe(void)
{
    80005d3a:	7139                	addi	sp,sp,-64
    80005d3c:	fc06                	sd	ra,56(sp)
    80005d3e:	f822                	sd	s0,48(sp)
    80005d40:	f426                	sd	s1,40(sp)
    80005d42:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005d44:	c71fb0ef          	jal	800019b4 <myproc>
    80005d48:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005d4a:	fd840593          	addi	a1,s0,-40
    80005d4e:	4501                	li	a0,0
    80005d50:	ab2fd0ef          	jal	80003002 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005d54:	fc840593          	addi	a1,s0,-56
    80005d58:	fd040513          	addi	a0,s0,-48
    80005d5c:	f43fe0ef          	jal	80004c9e <pipealloc>
    return -1;
    80005d60:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005d62:	0a054963          	bltz	a0,80005e14 <sys_pipe+0xda>
  fd0 = -1;
    80005d66:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005d6a:	fd043503          	ld	a0,-48(s0)
    80005d6e:	ea0ff0ef          	jal	8000540e <fdalloc>
    80005d72:	fca42223          	sw	a0,-60(s0)
    80005d76:	08054663          	bltz	a0,80005e02 <sys_pipe+0xc8>
    80005d7a:	fc843503          	ld	a0,-56(s0)
    80005d7e:	e90ff0ef          	jal	8000540e <fdalloc>
    80005d82:	fca42023          	sw	a0,-64(s0)
    80005d86:	06054463          	bltz	a0,80005dee <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005d8a:	4711                	li	a4,4
    80005d8c:	fc440693          	addi	a3,s0,-60
    80005d90:	fd843603          	ld	a2,-40(s0)
    80005d94:	70ac                	ld	a1,96(s1)
    80005d96:	74a8                	ld	a0,104(s1)
    80005d98:	feafb0ef          	jal	80001582 <copyout>
    80005d9c:	00054f63          	bltz	a0,80005dba <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80005da0:	4711                	li	a4,4
    80005da2:	fc040693          	addi	a3,s0,-64
    80005da6:	fd843603          	ld	a2,-40(s0)
    80005daa:	963a                	add	a2,a2,a4
    80005dac:	70ac                	ld	a1,96(s1)
    80005dae:	74a8                	ld	a0,104(s1)
    80005db0:	fd2fb0ef          	jal	80001582 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005db4:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005db6:	04055f63          	bgez	a0,80005e14 <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    80005dba:	fc442783          	lw	a5,-60(s0)
    80005dbe:	078e                	slli	a5,a5,0x3
    80005dc0:	0e078793          	addi	a5,a5,224
    80005dc4:	97a6                	add	a5,a5,s1
    80005dc6:	0007b423          	sd	zero,8(a5)
    p->ofile[fd1] = 0;
    80005dca:	fc042783          	lw	a5,-64(s0)
    80005dce:	078e                	slli	a5,a5,0x3
    80005dd0:	0e078793          	addi	a5,a5,224
    80005dd4:	94be                	add	s1,s1,a5
    80005dd6:	0004b423          	sd	zero,8(s1)
    fileclose(rf);
    80005dda:	fd043503          	ld	a0,-48(s0)
    80005dde:	b83fe0ef          	jal	80004960 <fileclose>
    fileclose(wf);
    80005de2:	fc843503          	ld	a0,-56(s0)
    80005de6:	b7bfe0ef          	jal	80004960 <fileclose>
    return -1;
    80005dea:	57fd                	li	a5,-1
    80005dec:	a025                	j	80005e14 <sys_pipe+0xda>
    if (fd0 >= 0)
    80005dee:	fc442783          	lw	a5,-60(s0)
    80005df2:	0007c863          	bltz	a5,80005e02 <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80005df6:	078e                	slli	a5,a5,0x3
    80005df8:	0e078793          	addi	a5,a5,224
    80005dfc:	97a6                	add	a5,a5,s1
    80005dfe:	0007b423          	sd	zero,8(a5)
    fileclose(rf);
    80005e02:	fd043503          	ld	a0,-48(s0)
    80005e06:	b5bfe0ef          	jal	80004960 <fileclose>
    fileclose(wf);
    80005e0a:	fc843503          	ld	a0,-56(s0)
    80005e0e:	b53fe0ef          	jal	80004960 <fileclose>
    return -1;
    80005e12:	57fd                	li	a5,-1
}
    80005e14:	853e                	mv	a0,a5
    80005e16:	70e2                	ld	ra,56(sp)
    80005e18:	7442                	ld	s0,48(sp)
    80005e1a:	74a2                	ld	s1,40(sp)
    80005e1c:	6121                	addi	sp,sp,64
    80005e1e:	8082                	ret

0000000080005e20 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005e20:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005e22:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005e24:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80005e26:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80005e28:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80005e2a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80005e2c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005e2e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005e30:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005e32:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005e34:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005e36:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80005e38:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80005e3a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80005e3c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005e3e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005e40:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005e42:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005e44:	81efd0ef          	jal	80002e62 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80005e48:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80005e4a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80005e4c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005e4e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005e50:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005e52:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005e54:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005e56:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005e58:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80005e5a:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80005e5c:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005e5e:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005e60:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005e62:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005e64:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005e66:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005e68:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80005e6a:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80005e6c:	10200073          	sret
    80005e70:	0001                	nop
    80005e72:	00000013          	nop
    80005e76:	00000013          	nop
    80005e7a:	00000013          	nop

0000000080005e7e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005e7e:	1141                	addi	sp,sp,-16
    80005e80:	e406                	sd	ra,8(sp)
    80005e82:	e022                	sd	s0,0(sp)
    80005e84:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005e86:	0c000737          	lui	a4,0xc000
    80005e8a:	4785                	li	a5,1
    80005e8c:	d71c                	sw	a5,40(a4)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80005e8e:	c35c                	sw	a5,4(a4)
}
    80005e90:	60a2                	ld	ra,8(sp)
    80005e92:	6402                	ld	s0,0(sp)
    80005e94:	0141                	addi	sp,sp,16
    80005e96:	8082                	ret

0000000080005e98 <plicinithart>:

void
plicinithart(void)
{
    80005e98:	1141                	addi	sp,sp,-16
    80005e9a:	e406                	sd	ra,8(sp)
    80005e9c:	e022                	sd	s0,0(sp)
    80005e9e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005ea0:	ae1fb0ef          	jal	80001980 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80005ea4:	0085179b          	slliw	a5,a0,0x8
    80005ea8:	0c002737          	lui	a4,0xc002
    80005eac:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005eb0:	97ba                	add	a5,a5,a4
    80005eb2:	40200713          	li	a4,1026
    80005eb6:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005eb8:	00d5151b          	slliw	a0,a0,0xd
    80005ebc:	0c2017b7          	lui	a5,0xc201
    80005ec0:	953e                	add	a0,a0,a5
    80005ec2:	00052023          	sw	zero,0(a0)
}
    80005ec6:	60a2                	ld	ra,8(sp)
    80005ec8:	6402                	ld	s0,0(sp)
    80005eca:	0141                	addi	sp,sp,16
    80005ecc:	8082                	ret

0000000080005ece <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005ece:	1141                	addi	sp,sp,-16
    80005ed0:	e406                	sd	ra,8(sp)
    80005ed2:	e022                	sd	s0,0(sp)
    80005ed4:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005ed6:	aabfb0ef          	jal	80001980 <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    80005eda:	00d5151b          	slliw	a0,a0,0xd
    80005ede:	0c2017b7          	lui	a5,0xc201
    80005ee2:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005ee4:	953e                	add	a0,a0,a5
    80005ee6:	4108                	lw	a0,0(a0)
  return irq;
}
    80005ee8:	60a2                	ld	ra,8(sp)
    80005eea:	6402                	ld	s0,0(sp)
    80005eec:	0141                	addi	sp,sp,16
    80005eee:	8082                	ret

0000000080005ef0 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005ef0:	1101                	addi	sp,sp,-32
    80005ef2:	ec06                	sd	ra,24(sp)
    80005ef4:	e822                	sd	s0,16(sp)
    80005ef6:	e426                	sd	s1,8(sp)
    80005ef8:	1000                	addi	s0,sp,32
    80005efa:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005efc:	a85fb0ef          	jal	80001980 <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    80005f00:	00d5179b          	slliw	a5,a0,0xd
    80005f04:	0c201737          	lui	a4,0xc201
    80005f08:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    80005f0a:	97ba                	add	a5,a5,a4
    80005f0c:	c384                	sw	s1,0(a5)
}
    80005f0e:	60e2                	ld	ra,24(sp)
    80005f10:	6442                	ld	s0,16(sp)
    80005f12:	64a2                	ld	s1,8(sp)
    80005f14:	6105                	addi	sp,sp,32
    80005f16:	8082                	ret

0000000080005f18 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005f18:	1141                	addi	sp,sp,-16
    80005f1a:	e406                	sd	ra,8(sp)
    80005f1c:	e022                	sd	s0,0(sp)
    80005f1e:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80005f20:	479d                	li	a5,7
    80005f22:	04a7ca63          	blt	a5,a0,80005f76 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80005f26:	0001f797          	auipc	a5,0x1f
    80005f2a:	e4a78793          	addi	a5,a5,-438 # 80024d70 <disk>
    80005f2e:	97aa                	add	a5,a5,a0
    80005f30:	0187c783          	lbu	a5,24(a5)
    80005f34:	e7b9                	bnez	a5,80005f82 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005f36:	00451693          	slli	a3,a0,0x4
    80005f3a:	0001f797          	auipc	a5,0x1f
    80005f3e:	e3678793          	addi	a5,a5,-458 # 80024d70 <disk>
    80005f42:	6398                	ld	a4,0(a5)
    80005f44:	9736                	add	a4,a4,a3
    80005f46:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005f4a:	6398                	ld	a4,0(a5)
    80005f4c:	9736                	add	a4,a4,a3
    80005f4e:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005f52:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005f56:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005f5a:	97aa                	add	a5,a5,a0
    80005f5c:	4705                	li	a4,1
    80005f5e:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005f62:	0001f517          	auipc	a0,0x1f
    80005f66:	e2650513          	addi	a0,a0,-474 # 80024d88 <disk+0x18>
    80005f6a:	e0cfc0ef          	jal	80002576 <wakeup>
}
    80005f6e:	60a2                	ld	ra,8(sp)
    80005f70:	6402                	ld	s0,0(sp)
    80005f72:	0141                	addi	sp,sp,16
    80005f74:	8082                	ret
    panic("free_desc 1");
    80005f76:	00002517          	auipc	a0,0x2
    80005f7a:	6ca50513          	addi	a0,a0,1738 # 80008640 <etext+0x640>
    80005f7e:	8b7fa0ef          	jal	80000834 <panic>
    panic("free_desc 2");
    80005f82:	00002517          	auipc	a0,0x2
    80005f86:	6ce50513          	addi	a0,a0,1742 # 80008650 <etext+0x650>
    80005f8a:	8abfa0ef          	jal	80000834 <panic>

0000000080005f8e <virtio_disk_init>:
{
    80005f8e:	1101                	addi	sp,sp,-32
    80005f90:	ec06                	sd	ra,24(sp)
    80005f92:	e822                	sd	s0,16(sp)
    80005f94:	e426                	sd	s1,8(sp)
    80005f96:	e04a                	sd	s2,0(sp)
    80005f98:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005f9a:	00002597          	auipc	a1,0x2
    80005f9e:	6c658593          	addi	a1,a1,1734 # 80008660 <etext+0x660>
    80005fa2:	0001f517          	auipc	a0,0x1f
    80005fa6:	ef650513          	addi	a0,a0,-266 # 80024e98 <disk+0x128>
    80005faa:	bfffa0ef          	jal	80000ba8 <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005fae:	100017b7          	lui	a5,0x10001
    80005fb2:	4398                	lw	a4,0(a5)
    80005fb4:	2701                	sext.w	a4,a4
    80005fb6:	747277b7          	lui	a5,0x74727
    80005fba:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005fbe:	14f71863          	bne	a4,a5,8000610e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005fc2:	100017b7          	lui	a5,0x10001
    80005fc6:	43dc                	lw	a5,4(a5)
    80005fc8:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005fca:	4709                	li	a4,2
    80005fcc:	14e79163          	bne	a5,a4,8000610e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005fd0:	100017b7          	lui	a5,0x10001
    80005fd4:	479c                	lw	a5,8(a5)
    80005fd6:	2781                	sext.w	a5,a5
    80005fd8:	12e79b63          	bne	a5,a4,8000610e <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005fdc:	100017b7          	lui	a5,0x10001
    80005fe0:	47d8                	lw	a4,12(a5)
    80005fe2:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005fe4:	554d47b7          	lui	a5,0x554d4
    80005fe8:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005fec:	12f71163          	bne	a4,a5,8000610e <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005ff0:	100017b7          	lui	a5,0x10001
    80005ff4:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005ff8:	4705                	li	a4,1
    80005ffa:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005ffc:	470d                	li	a4,3
    80005ffe:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80006000:	10001737          	lui	a4,0x10001
    80006004:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80006006:	c7ffe6b7          	lui	a3,0xc7ffe
    8000600a:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fd96af>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    8000600e:	8f75                	and	a4,a4,a3
    80006010:	100016b7          	lui	a3,0x10001
    80006014:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006016:	472d                	li	a4,11
    80006018:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000601a:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    8000601e:	439c                	lw	a5,0(a5)
    80006020:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80006024:	8ba1                	andi	a5,a5,8
    80006026:	0e078a63          	beqz	a5,8000611a <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    8000602a:	100017b7          	lui	a5,0x10001
    8000602e:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80006032:	43fc                	lw	a5,68(a5)
    80006034:	2781                	sext.w	a5,a5
    80006036:	0e079863          	bnez	a5,80006126 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    8000603a:	100017b7          	lui	a5,0x10001
    8000603e:	5bdc                	lw	a5,52(a5)
    80006040:	2781                	sext.w	a5,a5
  if (max == 0)
    80006042:	0e078863          	beqz	a5,80006132 <virtio_disk_init+0x1a4>
  if (max < NUM)
    80006046:	471d                	li	a4,7
    80006048:	0ef77b63          	bgeu	a4,a5,8000613e <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    8000604c:	b03fa0ef          	jal	80000b4e <kalloc>
    80006050:	0001f497          	auipc	s1,0x1f
    80006054:	d2048493          	addi	s1,s1,-736 # 80024d70 <disk>
    80006058:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    8000605a:	af5fa0ef          	jal	80000b4e <kalloc>
    8000605e:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80006060:	aeffa0ef          	jal	80000b4e <kalloc>
    80006064:	87aa                	mv	a5,a0
    80006066:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80006068:	6088                	ld	a0,0(s1)
    8000606a:	0e050063          	beqz	a0,8000614a <virtio_disk_init+0x1bc>
    8000606e:	0001f717          	auipc	a4,0x1f
    80006072:	d0a73703          	ld	a4,-758(a4) # 80024d78 <disk+0x8>
    80006076:	cb71                	beqz	a4,8000614a <virtio_disk_init+0x1bc>
    80006078:	cbe9                	beqz	a5,8000614a <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    8000607a:	6605                	lui	a2,0x1
    8000607c:	4581                	li	a1,0
    8000607e:	c6bfa0ef          	jal	80000ce8 <memset>
  memset(disk.avail, 0, PGSIZE);
    80006082:	0001f497          	auipc	s1,0x1f
    80006086:	cee48493          	addi	s1,s1,-786 # 80024d70 <disk>
    8000608a:	6605                	lui	a2,0x1
    8000608c:	4581                	li	a1,0
    8000608e:	6488                	ld	a0,8(s1)
    80006090:	c59fa0ef          	jal	80000ce8 <memset>
  memset(disk.used, 0, PGSIZE);
    80006094:	6605                	lui	a2,0x1
    80006096:	4581                	li	a1,0
    80006098:	6888                	ld	a0,16(s1)
    8000609a:	c4ffa0ef          	jal	80000ce8 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    8000609e:	100017b7          	lui	a5,0x10001
    800060a2:	4721                	li	a4,8
    800060a4:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800060a6:	4098                	lw	a4,0(s1)
    800060a8:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    800060ac:	40d8                	lw	a4,4(s1)
    800060ae:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    800060b2:	649c                	ld	a5,8(s1)
    800060b4:	0007869b          	sext.w	a3,a5
    800060b8:	10001737          	lui	a4,0x10001
    800060bc:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    800060c0:	9781                	srai	a5,a5,0x20
    800060c2:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    800060c6:	689c                	ld	a5,16(s1)
    800060c8:	0007869b          	sext.w	a3,a5
    800060cc:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    800060d0:	9781                	srai	a5,a5,0x20
    800060d2:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    800060d6:	4785                	li	a5,1
    800060d8:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    800060da:	00f48c23          	sb	a5,24(s1)
    800060de:	00f48ca3          	sb	a5,25(s1)
    800060e2:	00f48d23          	sb	a5,26(s1)
    800060e6:	00f48da3          	sb	a5,27(s1)
    800060ea:	00f48e23          	sb	a5,28(s1)
    800060ee:	00f48ea3          	sb	a5,29(s1)
    800060f2:	00f48f23          	sb	a5,30(s1)
    800060f6:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    800060fa:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    800060fe:	07272823          	sw	s2,112(a4)
}
    80006102:	60e2                	ld	ra,24(sp)
    80006104:	6442                	ld	s0,16(sp)
    80006106:	64a2                	ld	s1,8(sp)
    80006108:	6902                	ld	s2,0(sp)
    8000610a:	6105                	addi	sp,sp,32
    8000610c:	8082                	ret
    panic("could not find virtio disk");
    8000610e:	00002517          	auipc	a0,0x2
    80006112:	56250513          	addi	a0,a0,1378 # 80008670 <etext+0x670>
    80006116:	f1efa0ef          	jal	80000834 <panic>
    panic("virtio disk FEATURES_OK unset");
    8000611a:	00002517          	auipc	a0,0x2
    8000611e:	57650513          	addi	a0,a0,1398 # 80008690 <etext+0x690>
    80006122:	f12fa0ef          	jal	80000834 <panic>
    panic("virtio disk should not be ready");
    80006126:	00002517          	auipc	a0,0x2
    8000612a:	58a50513          	addi	a0,a0,1418 # 800086b0 <etext+0x6b0>
    8000612e:	f06fa0ef          	jal	80000834 <panic>
    panic("virtio disk has no queue 0");
    80006132:	00002517          	auipc	a0,0x2
    80006136:	59e50513          	addi	a0,a0,1438 # 800086d0 <etext+0x6d0>
    8000613a:	efafa0ef          	jal	80000834 <panic>
    panic("virtio disk max queue too short");
    8000613e:	00002517          	auipc	a0,0x2
    80006142:	5b250513          	addi	a0,a0,1458 # 800086f0 <etext+0x6f0>
    80006146:	eeefa0ef          	jal	80000834 <panic>
    panic("virtio disk kalloc");
    8000614a:	00002517          	auipc	a0,0x2
    8000614e:	5c650513          	addi	a0,a0,1478 # 80008710 <etext+0x710>
    80006152:	ee2fa0ef          	jal	80000834 <panic>

0000000080006156 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80006156:	711d                	addi	sp,sp,-96
    80006158:	ec86                	sd	ra,88(sp)
    8000615a:	e8a2                	sd	s0,80(sp)
    8000615c:	e4a6                	sd	s1,72(sp)
    8000615e:	e0ca                	sd	s2,64(sp)
    80006160:	fc4e                	sd	s3,56(sp)
    80006162:	f852                	sd	s4,48(sp)
    80006164:	f456                	sd	s5,40(sp)
    80006166:	f05a                	sd	s6,32(sp)
    80006168:	ec5e                	sd	s7,24(sp)
    8000616a:	e862                	sd	s8,16(sp)
    8000616c:	1080                	addi	s0,sp,96
    8000616e:	89aa                	mv	s3,a0
    80006170:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80006172:	00c52b83          	lw	s7,12(a0)
    80006176:	001b9b9b          	slliw	s7,s7,0x1
    8000617a:	1b82                	slli	s7,s7,0x20
    8000617c:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80006180:	0001f517          	auipc	a0,0x1f
    80006184:	d1850513          	addi	a0,a0,-744 # 80024e98 <disk+0x128>
    80006188:	aa1fa0ef          	jal	80000c28 <acquire>
  for (int i = 0; i < NUM; i++) {
    8000618c:	44a1                	li	s1,8
      disk.free[i] = 0;
    8000618e:	0001fa97          	auipc	s5,0x1f
    80006192:	be2a8a93          	addi	s5,s5,-1054 # 80024d70 <disk>
  for (int i = 0; i < 3; i++) {
    80006196:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80006198:	5c7d                	li	s8,-1
    8000619a:	a8a5                	j	80006212 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    8000619c:	00fa8733          	add	a4,s5,a5
    800061a0:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    800061a4:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    800061a6:	0207c563          	bltz	a5,800061d0 <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    800061aa:	2905                	addiw	s2,s2,1
    800061ac:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    800061ae:	07490663          	beq	s2,s4,8000621a <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    800061b2:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    800061b4:	0001f717          	auipc	a4,0x1f
    800061b8:	bbc70713          	addi	a4,a4,-1092 # 80024d70 <disk>
    800061bc:	4781                	li	a5,0
    if (disk.free[i]) {
    800061be:	01874683          	lbu	a3,24(a4)
    800061c2:	fee9                	bnez	a3,8000619c <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    800061c4:	2785                	addiw	a5,a5,1
    800061c6:	0705                	addi	a4,a4,1
    800061c8:	fe979be3          	bne	a5,s1,800061be <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    800061cc:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    800061d0:	01205d63          	blez	s2,800061ea <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    800061d4:	fa042503          	lw	a0,-96(s0)
    800061d8:	d41ff0ef          	jal	80005f18 <free_desc>
      for (int j = 0; j < i; j++)
    800061dc:	4785                	li	a5,1
    800061de:	0127d663          	bge	a5,s2,800061ea <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    800061e2:	fa442503          	lw	a0,-92(s0)
    800061e6:	d33ff0ef          	jal	80005f18 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    800061ea:	0001f517          	auipc	a0,0x1f
    800061ee:	b9e50513          	addi	a0,a0,-1122 # 80024d88 <disk+0x18>
    800061f2:	b02fc0ef          	jal	800024f4 <sleep_prepare>
    release(&disk.vdisk_lock);
    800061f6:	0001f517          	auipc	a0,0x1f
    800061fa:	ca250513          	addi	a0,a0,-862 # 80024e98 <disk+0x128>
    800061fe:	ab3fa0ef          	jal	80000cb0 <release>
    sleep();
    80006202:	b3afc0ef          	jal	8000253c <sleep>
    acquire(&disk.vdisk_lock);
    80006206:	0001f517          	auipc	a0,0x1f
    8000620a:	c9250513          	addi	a0,a0,-878 # 80024e98 <disk+0x128>
    8000620e:	a1bfa0ef          	jal	80000c28 <acquire>
  for (int i = 0; i < 3; i++) {
    80006212:	fa040613          	addi	a2,s0,-96
    80006216:	4901                	li	s2,0
    80006218:	bf69                	j	800061b2 <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000621a:	fa042503          	lw	a0,-96(s0)
    8000621e:	00451693          	slli	a3,a0,0x4

  if (write)
    80006222:	0001f797          	auipc	a5,0x1f
    80006226:	b4e78793          	addi	a5,a5,-1202 # 80024d70 <disk>
    8000622a:	00451713          	slli	a4,a0,0x4
    8000622e:	0a070713          	addi	a4,a4,160
    80006232:	973e                	add	a4,a4,a5
    80006234:	01603633          	snez	a2,s6
    80006238:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    8000623a:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    8000623e:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80006242:	6398                	ld	a4,0(a5)
    80006244:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006246:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    8000624a:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    8000624c:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    8000624e:	6390                	ld	a2,0(a5)
    80006250:	00d60833          	add	a6,a2,a3
    80006254:	4741                	li	a4,16
    80006256:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    8000625a:	4585                	li	a1,1
    8000625c:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80006260:	fa442703          	lw	a4,-92(s0)
    80006264:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80006268:	0712                	slli	a4,a4,0x4
    8000626a:	963a                	add	a2,a2,a4
    8000626c:	05898813          	addi	a6,s3,88
    80006270:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80006274:	0007b883          	ld	a7,0(a5)
    80006278:	9746                	add	a4,a4,a7
    8000627a:	40000613          	li	a2,1024
    8000627e:	c710                	sw	a2,8(a4)
  if (write)
    80006280:	001b3613          	seqz	a2,s6
    80006284:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80006288:	8e4d                	or	a2,a2,a1
    8000628a:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    8000628e:	fa842603          	lw	a2,-88(s0)
    80006292:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80006296:	00451813          	slli	a6,a0,0x4
    8000629a:	02080813          	addi	a6,a6,32
    8000629e:	983e                	add	a6,a6,a5
    800062a0:	577d                	li	a4,-1
    800062a2:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    800062a6:	0612                	slli	a2,a2,0x4
    800062a8:	98b2                	add	a7,a7,a2
    800062aa:	03068713          	addi	a4,a3,48
    800062ae:	973e                	add	a4,a4,a5
    800062b0:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    800062b4:	6398                	ld	a4,0(a5)
    800062b6:	9732                	add	a4,a4,a2
    800062b8:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    800062ba:	4689                	li	a3,2
    800062bc:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    800062c0:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    800062c4:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    800062c8:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    800062cc:	6794                	ld	a3,8(a5)
    800062ce:	0026d703          	lhu	a4,2(a3)
    800062d2:	8b1d                	andi	a4,a4,7
    800062d4:	0706                	slli	a4,a4,0x1
    800062d6:	96ba                	add	a3,a3,a4
    800062d8:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    800062dc:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    800062e0:	6798                	ld	a4,8(a5)
    800062e2:	00275783          	lhu	a5,2(a4)
    800062e6:	2785                	addiw	a5,a5,1
    800062e8:	00f71123          	sh	a5,2(a4)
    800062ec:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800062f0:	100017b7          	lui	a5,0x10001
    800062f4:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    800062f8:	0049a783          	lw	a5,4(s3)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    800062fc:	0001f497          	auipc	s1,0x1f
    80006300:	b9c48493          	addi	s1,s1,-1124 # 80024e98 <disk+0x128>
  while (b->disk == 1) {
    80006304:	892e                	mv	s2,a1
    80006306:	02b79163          	bne	a5,a1,80006328 <virtio_disk_rw+0x1d2>
    sleep_prepare(b);
    8000630a:	854e                	mv	a0,s3
    8000630c:	9e8fc0ef          	jal	800024f4 <sleep_prepare>
    release(&disk.vdisk_lock);
    80006310:	8526                	mv	a0,s1
    80006312:	99ffa0ef          	jal	80000cb0 <release>
    sleep();
    80006316:	a26fc0ef          	jal	8000253c <sleep>
    acquire(&disk.vdisk_lock);
    8000631a:	8526                	mv	a0,s1
    8000631c:	90dfa0ef          	jal	80000c28 <acquire>
  while (b->disk == 1) {
    80006320:	0049a783          	lw	a5,4(s3)
    80006324:	ff2783e3          	beq	a5,s2,8000630a <virtio_disk_rw+0x1b4>
  }

  disk.info[idx[0]].b = 0;
    80006328:	fa042903          	lw	s2,-96(s0)
    8000632c:	00491713          	slli	a4,s2,0x4
    80006330:	02070713          	addi	a4,a4,32
    80006334:	0001f797          	auipc	a5,0x1f
    80006338:	a3c78793          	addi	a5,a5,-1476 # 80024d70 <disk>
    8000633c:	97ba                	add	a5,a5,a4
    8000633e:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80006342:	0001f997          	auipc	s3,0x1f
    80006346:	a2e98993          	addi	s3,s3,-1490 # 80024d70 <disk>
    8000634a:	00491713          	slli	a4,s2,0x4
    8000634e:	0009b783          	ld	a5,0(s3)
    80006352:	97ba                	add	a5,a5,a4
    80006354:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80006358:	854a                	mv	a0,s2
    8000635a:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    8000635e:	bbbff0ef          	jal	80005f18 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80006362:	8885                	andi	s1,s1,1
    80006364:	f0fd                	bnez	s1,8000634a <virtio_disk_rw+0x1f4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80006366:	0001f517          	auipc	a0,0x1f
    8000636a:	b3250513          	addi	a0,a0,-1230 # 80024e98 <disk+0x128>
    8000636e:	943fa0ef          	jal	80000cb0 <release>
}
    80006372:	60e6                	ld	ra,88(sp)
    80006374:	6446                	ld	s0,80(sp)
    80006376:	64a6                	ld	s1,72(sp)
    80006378:	6906                	ld	s2,64(sp)
    8000637a:	79e2                	ld	s3,56(sp)
    8000637c:	7a42                	ld	s4,48(sp)
    8000637e:	7aa2                	ld	s5,40(sp)
    80006380:	7b02                	ld	s6,32(sp)
    80006382:	6be2                	ld	s7,24(sp)
    80006384:	6c42                	ld	s8,16(sp)
    80006386:	6125                	addi	sp,sp,96
    80006388:	8082                	ret

000000008000638a <virtio_disk_intr>:

void
virtio_disk_intr()
{
    8000638a:	1101                	addi	sp,sp,-32
    8000638c:	ec06                	sd	ra,24(sp)
    8000638e:	e822                	sd	s0,16(sp)
    80006390:	e426                	sd	s1,8(sp)
    80006392:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006394:	0001f497          	auipc	s1,0x1f
    80006398:	9dc48493          	addi	s1,s1,-1572 # 80024d70 <disk>
    8000639c:	0001f517          	auipc	a0,0x1f
    800063a0:	afc50513          	addi	a0,a0,-1284 # 80024e98 <disk+0x128>
    800063a4:	885fa0ef          	jal	80000c28 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    800063a8:	100017b7          	lui	a5,0x10001
    800063ac:	53bc                	lw	a5,96(a5)
    800063ae:	8b8d                	andi	a5,a5,3
    800063b0:	10001737          	lui	a4,0x10001
    800063b4:	d37c                	sw	a5,100(a4)
    800063b6:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    800063ba:	689c                	ld	a5,16(s1)
    800063bc:	0204d703          	lhu	a4,32(s1)
    800063c0:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    800063c4:	04f70863          	beq	a4,a5,80006414 <virtio_disk_intr+0x8a>
    800063c8:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    800063cc:	6898                	ld	a4,16(s1)
    800063ce:	0204d783          	lhu	a5,32(s1)
    800063d2:	8b9d                	andi	a5,a5,7
    800063d4:	078e                	slli	a5,a5,0x3
    800063d6:	97ba                	add	a5,a5,a4
    800063d8:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    800063da:	00479713          	slli	a4,a5,0x4
    800063de:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    800063e2:	9726                	add	a4,a4,s1
    800063e4:	01074703          	lbu	a4,16(a4)
    800063e8:	e329                	bnez	a4,8000642a <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    800063ea:	0792                	slli	a5,a5,0x4
    800063ec:	02078793          	addi	a5,a5,32
    800063f0:	97a6                	add	a5,a5,s1
    800063f2:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    800063f4:	00052223          	sw	zero,4(a0)
    wakeup(b);
    800063f8:	97efc0ef          	jal	80002576 <wakeup>

    disk.used_idx += 1;
    800063fc:	0204d783          	lhu	a5,32(s1)
    80006400:	2785                	addiw	a5,a5,1
    80006402:	17c2                	slli	a5,a5,0x30
    80006404:	93c1                	srli	a5,a5,0x30
    80006406:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    8000640a:	6898                	ld	a4,16(s1)
    8000640c:	00275703          	lhu	a4,2(a4)
    80006410:	faf71ce3          	bne	a4,a5,800063c8 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80006414:	0001f517          	auipc	a0,0x1f
    80006418:	a8450513          	addi	a0,a0,-1404 # 80024e98 <disk+0x128>
    8000641c:	895fa0ef          	jal	80000cb0 <release>
}
    80006420:	60e2                	ld	ra,24(sp)
    80006422:	6442                	ld	s0,16(sp)
    80006424:	64a2                	ld	s1,8(sp)
    80006426:	6105                	addi	sp,sp,32
    80006428:	8082                	ret
      panic("virtio_disk_intr status");
    8000642a:	00002517          	auipc	a0,0x2
    8000642e:	2fe50513          	addi	a0,a0,766 # 80008728 <etext+0x728>
    80006432:	c02fa0ef          	jal	80000834 <panic>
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
