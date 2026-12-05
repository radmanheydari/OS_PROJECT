
user/_mlfqtest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <run_for_ticks>:
  return found == CHILDREN;
}

static void
run_for_ticks(uint duration)
{
   0:	1101                	addi	sp,sp,-32
   2:	ec06                	sd	ra,24(sp)
   4:	e822                	sd	s0,16(sp)
   6:	e426                	sd	s1,8(sp)
   8:	e04a                	sd	s2,0(sp)
   a:	1000                	addi	s0,sp,32
   c:	892a                	mv	s2,a0
  uint start = (uint)uptime();
   e:	798000ef          	jal	7a6 <uptime>
  12:	84aa                	mv	s1,a0
  while ((uint)uptime() - start < duration) {
  14:	792000ef          	jal	7a6 <uptime>
  18:	9d05                	subw	a0,a0,s1
  1a:	ff256de3          	bltu	a0,s2,14 <run_for_ticks+0x14>
    // Intentionally keep the process runnable and consuming CPU ticks.
  }
}
  1e:	60e2                	ld	ra,24(sp)
  20:	6442                	ld	s0,16(sp)
  22:	64a2                	ld	s1,8(sp)
  24:	6902                	ld	s2,0(sp)
  26:	6105                	addi	sp,sp,32
  28:	8082                	ret

000000000000002a <main>:
  return promoted;
}

int
main(void)
{
  2a:	7119                	addi	sp,sp,-128
  2c:	fc86                	sd	ra,120(sp)
  2e:	f8a2                	sd	s0,112(sp)
  30:	f4a6                	sd	s1,104(sp)
  32:	f0ca                	sd	s2,96(sp)
  34:	ecce                	sd	s3,88(sp)
  36:	e8d2                	sd	s4,80(sp)
  38:	e4d6                	sd	s5,72(sp)
  3a:	e0da                	sd	s6,64(sp)
  3c:	fc5e                	sd	s7,56(sp)
  3e:	f862                	sd	s8,48(sp)
  40:	f466                	sd	s9,40(sp)
  42:	f06a                	sd	s10,32(sp)
  44:	0100                	addi	s0,sp,128
  int pids[CHILDREN];
  int failed = 0;

  printf("MLFQ test: run with CPUS=1 for deterministic aging/SJF checks.\n");
  46:	00001517          	auipc	a0,0x1
  4a:	cda50513          	addi	a0,a0,-806 # d20 <malloc+0xfc>
  4e:	31f000ef          	jal	b6c <printf>
  int n = getprocs(snapshot, NPROC);
  52:	04000593          	li	a1,64
  56:	00002517          	auipc	a0,0x2
  5a:	fba50513          	addi	a0,a0,-70 # 2010 <snapshot>
  5e:	758000ef          	jal	7b6 <getprocs>
  62:	89aa                	mv	s3,a0
  int self = getpid();
  64:	72a000ef          	jal	78e <getpid>
  if (n < 0)
  68:	3e09c063          	bltz	s3,448 <main+0x41e>
  6c:	8a2a                	mv	s4,a0
  for (int i = 0; i < n; i++) {
  6e:	3d305563          	blez	s3,438 <main+0x40e>
  72:	00002497          	auipc	s1,0x2
  76:	fb648493          	addi	s1,s1,-74 # 2028 <snapshot+0x18>
  7a:	03800793          	li	a5,56
  7e:	02f989b3          	mul	s3,s3,a5
  82:	99a6                	add	s3,s3,s1
  int shell_queue = -1;
  84:	5b7d                	li	s6,-1
  int own_queue = -1;
  86:	8bda                	mv	s7,s6
    if (strcmp(snapshot[i].name, "sh") == 0)
  88:	00001a97          	auipc	s5,0x1
  8c:	cd8a8a93          	addi	s5,s5,-808 # d60 <malloc+0x13c>
  90:	a811                	j	a4 <main+0x7a>
      own_queue = snapshot[i].queue_level;
  92:	0104ab83          	lw	s7,16(s1)
  96:	a821                	j	ae <main+0x84>
      shell_queue = snapshot[i].queue_level;
  98:	01092b03          	lw	s6,16(s2)
  for (int i = 0; i < n; i++) {
  9c:	03848493          	addi	s1,s1,56
  a0:	01348d63          	beq	s1,s3,ba <main+0x90>
    if (snapshot[i].pid == self)
  a4:	8926                	mv	s2,s1
  a6:	fe84a783          	lw	a5,-24(s1)
  aa:	ff4784e3          	beq	a5,s4,92 <main+0x68>
    if (strcmp(snapshot[i].name, "sh") == 0)
  ae:	85d6                	mv	a1,s5
  b0:	854a                	mv	a0,s2
  b2:	3d6000ef          	jal	488 <strcmp>
  b6:	f17d                	bnez	a0,9c <main+0x72>
  b8:	b7c5                	j	98 <main+0x6e>
  printf("START: mlfqtest queue=%d; shell queue=%d (expected 3 and 1).\n",
  ba:	865a                	mv	a2,s6
  bc:	85de                	mv	a1,s7
  be:	00001517          	auipc	a0,0x1
  c2:	caa50513          	addi	a0,a0,-854 # d68 <malloc+0x144>
  c6:	2a7000ef          	jal	b6c <printf>
  return own_queue == 3 && shell_queue == 1;
  ca:	1bf5                	addi	s7,s7,-3
  if (check_initial_queues() != 1) {
  cc:	360b9e63          	bnez	s7,448 <main+0x41e>
  return own_queue == 3 && shell_queue == 1;
  d0:	1b7d                	addi	s6,s6,-1
  int failed = 0;
  d2:	4a81                	li	s5,0
  if (check_initial_queues() != 1) {
  d4:	360b1a63          	bnez	s6,448 <main+0x41e>
    printf("START: FAIL (expected mlfqtest in Queue 3 and shell in Queue 1).\n");
    failed = 1;
  }
  printf("Creating three children; all new children should start in Queue 3.\n");
  d8:	00001517          	auipc	a0,0x1
  dc:	d1850513          	addi	a0,a0,-744 # df0 <malloc+0x1cc>
  e0:	28d000ef          	jal	b6c <printf>

  for (int i = 0; i < CHILDREN; i++) {
  e4:	f9040913          	addi	s2,s0,-112
  printf("Creating three children; all new children should start in Queue 3.\n");
  e8:	8a4a                	mv	s4,s2
  for (int i = 0; i < CHILDREN; i++) {
  ea:	4981                	li	s3,0

    pids[i] = pid;

    // Set different SJF estimates before the parent sleeps.  The syscall
    // permits a parent to configure its own child and validates the values.
    if (i == 1 && setmlfq(pid, 2, 100) < 0) {
  ec:	4b05                	li	s6,1
      printf("MLFQ test: could not configure short child PID %d\n", pid);
      failed = 1;
    } else if (i == 2 && setmlfq(pid, 12, 100) < 0) {
  ee:	4b89                	li	s7,2
  f0:	aa41                	j	280 <main+0x256>
      printf("MLFQ test: fork failed\n");
  f2:	00001517          	auipc	a0,0x1
  f6:	d4650513          	addi	a0,a0,-698 # e38 <malloc+0x214>
  fa:	273000ef          	jal	b6c <printf>
      exit(1);
  fe:	4505                	li	a0,1
 100:	60e000ef          	jal	70e <exit>
      if (i == 0) {
 104:	02098e63          	beqz	s3,140 <main+0x116>
      } else if (i == 1) {
 108:	4785                	li	a5,1
 10a:	12f98a63          	beq	s3,a5,23e <main+0x214>
        printf("SJF: LONG job PID %d selected (Burst Time=12).\n", getpid());
 10e:	680000ef          	jal	78e <getpid>
 112:	85aa                	mv	a1,a0
 114:	00001517          	auipc	a0,0x1
 118:	eb450513          	addi	a0,a0,-332 # fc8 <malloc+0x3a4>
 11c:	251000ef          	jal	b6c <printf>
        run_for_ticks(LONG_JOB_TICKS);
 120:	02300513          	li	a0,35
 124:	eddff0ef          	jal	0 <run_for_ticks>
        printf("SJF: LONG job PID %d finished.\n", getpid());
 128:	666000ef          	jal	78e <getpid>
 12c:	85aa                	mv	a1,a0
 12e:	00001517          	auipc	a0,0x1
 132:	eca50513          	addi	a0,a0,-310 # ff8 <malloc+0x3d4>
 136:	237000ef          	jal	b6c <printf>
        exit(0);
 13a:	4501                	li	a0,0
 13c:	5d2000ef          	jal	70e <exit>
        printf("FCFS: blocker PID %d started first in Queue 3.\n", getpid());
 140:	64e000ef          	jal	78e <getpid>
 144:	85aa                	mv	a1,a0
 146:	00001517          	auipc	a0,0x1
 14a:	d0a50513          	addi	a0,a0,-758 # e50 <malloc+0x22c>
 14e:	21f000ef          	jal	b6c <printf>
        run_for_ticks(AGING_TEST_TICKS);
 152:	35200513          	li	a0,850
 156:	eabff0ef          	jal	0 <run_for_ticks>
  int n = getprocs(snapshot, NPROC);
 15a:	04000593          	li	a1,64
 15e:	00002517          	auipc	a0,0x2
 162:	eb250513          	addi	a0,a0,-334 # 2010 <snapshot>
 166:	650000ef          	jal	7b6 <getprocs>
 16a:	8a2a                	mv	s4,a0
  int self = getpid();
 16c:	622000ef          	jal	78e <getpid>
 170:	8aaa                	mv	s5,a0
  if (n < 0)
 172:	0a0a4463          	bltz	s4,21a <main+0x1f0>
 176:	00002497          	auipc	s1,0x2
 17a:	e9a48493          	addi	s1,s1,-358 # 2010 <snapshot>
 17e:	8726                	mv	a4,s1
  for (int i = 0; i < n; i++) {
 180:	87ce                	mv	a5,s3
 182:	08fa0c63          	beq	s4,a5,21a <main+0x1f0>
    if (snapshot[i].pid == self) {
 186:	03870713          	addi	a4,a4,56
 18a:	fc872683          	lw	a3,-56(a4)
 18e:	01568463          	beq	a3,s5,196 <main+0x16c>
  for (int i = 0; i < n; i++) {
 192:	2785                	addiw	a5,a5,1
 194:	b7fd                	j	182 <main+0x158>
      parent_pid = snapshot[i].ppid;
 196:	03800713          	li	a4,56
 19a:	02e787b3          	mul	a5,a5,a4
 19e:	00002717          	auipc	a4,0x2
 1a2:	e7270713          	addi	a4,a4,-398 # 2010 <snapshot>
 1a6:	97ba                	add	a5,a5,a4
 1a8:	0047ab03          	lw	s6,4(a5)
  if (parent_pid < 0)
 1ac:	060b4763          	bltz	s6,21a <main+0x1f0>
  for (int i = 0; i < n; i++) {
 1b0:	894e                	mv	s2,s3
        snapshot[i].ppid == parent_pid &&
 1b2:	4b8d                	li	s7,3
 1b4:	a021                	j	1bc <main+0x192>
  for (int i = 0; i < n; i++) {
 1b6:	2905                	addiw	s2,s2,1
 1b8:	03848493          	addi	s1,s1,56
 1bc:	032a0a63          	beq	s4,s2,1f0 <main+0x1c6>
    if (snapshot[i].pid != self &&
 1c0:	408c                	lw	a1,0(s1)
 1c2:	feba8ae3          	beq	s5,a1,1b6 <main+0x18c>
 1c6:	40dc                	lw	a5,4(s1)
 1c8:	ff6797e3          	bne	a5,s6,1b6 <main+0x18c>
        snapshot[i].ppid == parent_pid &&
 1cc:	449c                	lw	a5,8(s1)
 1ce:	ff7794e3          	bne	a5,s7,1b6 <main+0x18c>
        snapshot[i].state == RUNNABLE_STATE &&
 1d2:	5498                	lw	a4,40(s1)
 1d4:	4789                	li	a5,2
 1d6:	fef710e3          	bne	a4,a5,1b6 <main+0x18c>
      printf("AGING: PID %d promoted to Queue 2 (wait=%d, burst=%d, conf=%d)\n",
 1da:	58d8                	lw	a4,52(s1)
 1dc:	5894                	lw	a3,48(s1)
 1de:	54d0                	lw	a2,44(s1)
 1e0:	00001517          	auipc	a0,0x1
 1e4:	ca050513          	addi	a0,a0,-864 # e80 <malloc+0x25c>
 1e8:	185000ef          	jal	b6c <printf>
      promoted++;
 1ec:	2985                	addiw	s3,s3,1
 1ee:	b7e1                	j	1b6 <main+0x18c>
        if (promoted < 0) {
 1f0:	0209c563          	bltz	s3,21a <main+0x1f0>
        printf("AGING: observed %d sibling(s) promoted to Queue 2.\n", promoted);
 1f4:	85ce                	mv	a1,s3
 1f6:	00001517          	auipc	a0,0x1
 1fa:	cf250513          	addi	a0,a0,-782 # ee8 <malloc+0x2c4>
 1fe:	16f000ef          	jal	b6c <printf>
        if (promoted < 2) {
 202:	4785                	li	a5,1
 204:	0337d463          	bge	a5,s3,22c <main+0x202>
        printf("AGING: PASS\n");
 208:	00001517          	auipc	a0,0x1
 20c:	d5850513          	addi	a0,a0,-680 # f60 <malloc+0x33c>
 210:	15d000ef          	jal	b6c <printf>
        exit(0);
 214:	4501                	li	a0,0
 216:	4f8000ef          	jal	70e <exit>
          printf("AGING: getprocs inspection failed.\n");
 21a:	00001517          	auipc	a0,0x1
 21e:	ca650513          	addi	a0,a0,-858 # ec0 <malloc+0x29c>
 222:	14b000ef          	jal	b6c <printf>
          exit(1);
 226:	4505                	li	a0,1
 228:	4e6000ef          	jal	70e <exit>
          printf("AGING: FAIL (expected both waiting siblings in Queue 2).\n");
 22c:	00001517          	auipc	a0,0x1
 230:	cf450513          	addi	a0,a0,-780 # f20 <malloc+0x2fc>
 234:	139000ef          	jal	b6c <printf>
          exit(1);
 238:	4505                	li	a0,1
 23a:	4d4000ef          	jal	70e <exit>
        printf("SJF: SHORT job PID %d selected (Burst Time=2).\n", getpid());
 23e:	550000ef          	jal	78e <getpid>
 242:	85aa                	mv	a1,a0
 244:	00001517          	auipc	a0,0x1
 248:	d2c50513          	addi	a0,a0,-724 # f70 <malloc+0x34c>
 24c:	121000ef          	jal	b6c <printf>
        run_for_ticks(SHORT_JOB_TICKS);
 250:	453d                	li	a0,15
 252:	dafff0ef          	jal	0 <run_for_ticks>
        printf("SJF: SHORT job PID %d finished.\n", getpid());
 256:	538000ef          	jal	78e <getpid>
 25a:	85aa                	mv	a1,a0
 25c:	00001517          	auipc	a0,0x1
 260:	d4450513          	addi	a0,a0,-700 # fa0 <malloc+0x37c>
 264:	109000ef          	jal	b6c <printf>
        exit(0);
 268:	4501                	li	a0,0
 26a:	4a4000ef          	jal	70e <exit>
    if (i == 1 && setmlfq(pid, 2, 100) < 0) {
 26e:	06400613          	li	a2,100
 272:	4589                	li	a1,2
 274:	54a000ef          	jal	7be <setmlfq>
 278:	06054c63          	bltz	a0,2f0 <main+0x2c6>
  for (int i = 0; i < CHILDREN; i++) {
 27c:	2985                	addiw	s3,s3,1
 27e:	0a11                	addi	s4,s4,4
    int pid = fork();
 280:	486000ef          	jal	706 <fork>
 284:	84aa                	mv	s1,a0
    if (pid < 0) {
 286:	e60546e3          	bltz	a0,f2 <main+0xc8>
    if (pid == 0) {
 28a:	e6050de3          	beqz	a0,104 <main+0xda>
    pids[i] = pid;
 28e:	00aa2023          	sw	a0,0(s4)
    if (i == 1 && setmlfq(pid, 2, 100) < 0) {
 292:	fd698ee3          	beq	s3,s6,26e <main+0x244>
    } else if (i == 2 && setmlfq(pid, 12, 100) < 0) {
 296:	ff7993e3          	bne	s3,s7,27c <main+0x252>
 29a:	06400613          	li	a2,100
 29e:	45b1                	li	a1,12
 2a0:	51e000ef          	jal	7be <setmlfq>
 2a4:	04054f63          	bltz	a0,302 <main+0x2d8>
      printf("MLFQ test: could not configure long child PID %d\n", pid);
      failed = 1;
    }
  }

  printf("Created PIDs: %d %d %d\n", pids[0], pids[1], pids[2]);
 2a8:	f9442b03          	lw	s6,-108(s0)
 2ac:	f9842b83          	lw	s7,-104(s0)
 2b0:	86de                	mv	a3,s7
 2b2:	865a                	mv	a2,s6
 2b4:	f9042583          	lw	a1,-112(s0)
 2b8:	00001517          	auipc	a0,0x1
 2bc:	f3850513          	addi	a0,a0,-200 # 11f0 <malloc+0x5cc>
 2c0:	0ad000ef          	jal	b6c <printf>
  int n = getprocs(snapshot, NPROC);
 2c4:	04000593          	li	a1,64
 2c8:	00002517          	auipc	a0,0x2
 2cc:	d4850513          	addi	a0,a0,-696 # 2010 <snapshot>
 2d0:	4e6000ef          	jal	7b6 <getprocs>
 2d4:	84aa                	mv	s1,a0
  if (n < 0)
 2d6:	0a054063          	bltz	a0,376 <main+0x34c>
  int found = 0;
 2da:	4981                	li	s3,0
        queue = snapshot[i].queue_level;
 2dc:	00002c97          	auipc	s9,0x2
 2e0:	d34c8c93          	addi	s9,s9,-716 # 2010 <snapshot>
    printf("START: child PID %d queue=%d (expected 3)\n",
 2e4:	00001c17          	auipc	s8,0x1
 2e8:	da4c0c13          	addi	s8,s8,-604 # 1088 <malloc+0x464>
    if (queue != 3)
 2ec:	4a0d                	li	s4,3
 2ee:	a0a9                	j	338 <main+0x30e>
      printf("MLFQ test: could not configure short child PID %d\n", pid);
 2f0:	85a6                	mv	a1,s1
 2f2:	00001517          	auipc	a0,0x1
 2f6:	d2650513          	addi	a0,a0,-730 # 1018 <malloc+0x3f4>
 2fa:	073000ef          	jal	b6c <printf>
      failed = 1;
 2fe:	8ace                	mv	s5,s3
 300:	bfb5                	j	27c <main+0x252>
      printf("MLFQ test: could not configure long child PID %d\n", pid);
 302:	85a6                	mv	a1,s1
 304:	00001517          	auipc	a0,0x1
 308:	d4c50513          	addi	a0,a0,-692 # 1050 <malloc+0x42c>
 30c:	061000ef          	jal	b6c <printf>
      failed = 1;
 310:	4a85                	li	s5,1
 312:	bf59                	j	2a8 <main+0x27e>
        queue = snapshot[i].queue_level;
 314:	00379713          	slli	a4,a5,0x3
 318:	40f707b3          	sub	a5,a4,a5
 31c:	078e                	slli	a5,a5,0x3
 31e:	97e6                	add	a5,a5,s9
 320:	0287ad03          	lw	s10,40(a5)
    printf("START: child PID %d queue=%d (expected 3)\n",
 324:	866a                	mv	a2,s10
 326:	8562                	mv	a0,s8
 328:	045000ef          	jal	b6c <printf>
    if (queue != 3)
 32c:	054d1563          	bne	s10,s4,376 <main+0x34c>
    found++;
 330:	2985                	addiw	s3,s3,1
  for (int child = 0; child < CHILDREN; child++) {
 332:	0911                	addi	s2,s2,4
 334:	05498863          	beq	s3,s4,384 <main+0x35a>
    for (int i = 0; i < n; i++) {
 338:	02905163          	blez	s1,35a <main+0x330>
      if (snapshot[i].pid == pids[child]) {
 33c:	00092583          	lw	a1,0(s2)
 340:	00002717          	auipc	a4,0x2
 344:	cd070713          	addi	a4,a4,-816 # 2010 <snapshot>
    for (int i = 0; i < n; i++) {
 348:	4781                	li	a5,0
      if (snapshot[i].pid == pids[child]) {
 34a:	4314                	lw	a3,0(a4)
 34c:	fcb684e3          	beq	a3,a1,314 <main+0x2ea>
    for (int i = 0; i < n; i++) {
 350:	2785                	addiw	a5,a5,1
 352:	03870713          	addi	a4,a4,56
 356:	fef49ae3          	bne	s1,a5,34a <main+0x320>
    printf("START: child PID %d queue=%d (expected 3)\n",
 35a:	00299793          	slli	a5,s3,0x2
 35e:	fa078793          	addi	a5,a5,-96
 362:	97a2                	add	a5,a5,s0
 364:	567d                	li	a2,-1
 366:	ff07a583          	lw	a1,-16(a5)
 36a:	00001517          	auipc	a0,0x1
 36e:	d1e50513          	addi	a0,a0,-738 # 1088 <malloc+0x464>
 372:	7fa000ef          	jal	b6c <printf>
  if (check_children_start_in_queue3(pids) != 1) {
    printf("START: FAIL (a new child did not start in Queue 3).\n");
 376:	00001517          	auipc	a0,0x1
 37a:	d4250513          	addi	a0,a0,-702 # 10b8 <malloc+0x494>
 37e:	7ee000ef          	jal	b6c <printf>
    failed = 1;
 382:	4a85                	li	s5,1
  }
  printf("SJF estimates: PID %d -> 2/100; PID %d -> 12/100.\n",
 384:	865e                	mv	a2,s7
 386:	85da                	mv	a1,s6
 388:	00001517          	auipc	a0,0x1
 38c:	d6850513          	addi	a0,a0,-664 # 10f0 <malloc+0x4cc>
 390:	7dc000ef          	jal	b6c <printf>
         pids[1], pids[2]);
  printf("Waiting for children...\n");
 394:	00001517          	auipc	a0,0x1
 398:	d9450513          	addi	a0,a0,-620 # 1128 <malloc+0x504>
 39c:	7d0000ef          	jal	b6c <printf>
 3a0:	448d                	li	s1,3

  for (int i = 0; i < CHILDREN; i++) {
    int status = -1;
 3a2:	59fd                	li	s3,-1
    int pid = wait(&status);
 3a4:	f8c40913          	addi	s2,s0,-116
    if (pid < 0 || status != 0) {
      printf("MLFQ test: child failure (waited PID=%d status=%d)\n", pid, status);
 3a8:	00001b17          	auipc	s6,0x1
 3ac:	da0b0b13          	addi	s6,s6,-608 # 1148 <malloc+0x524>
      failed = 1;
 3b0:	4a05                	li	s4,1
 3b2:	a809                	j	3c4 <main+0x39a>
      printf("MLFQ test: child failure (waited PID=%d status=%d)\n", pid, status);
 3b4:	f8c42603          	lw	a2,-116(s0)
 3b8:	855a                	mv	a0,s6
 3ba:	7b2000ef          	jal	b6c <printf>
      failed = 1;
 3be:	8ad2                	mv	s5,s4
  for (int i = 0; i < CHILDREN; i++) {
 3c0:	34fd                	addiw	s1,s1,-1
 3c2:	cc89                	beqz	s1,3dc <main+0x3b2>
    int status = -1;
 3c4:	f9342623          	sw	s3,-116(s0)
    int pid = wait(&status);
 3c8:	854a                	mv	a0,s2
 3ca:	34c000ef          	jal	716 <wait>
 3ce:	85aa                	mv	a1,a0
    if (pid < 0 || status != 0) {
 3d0:	fe0542e3          	bltz	a0,3b4 <main+0x38a>
 3d4:	f8c42783          	lw	a5,-116(s0)
 3d8:	d7e5                	beqz	a5,3c0 <main+0x396>
 3da:	bfe9                	j	3b4 <main+0x38a>
    }
  }

  // Also verify argument validation for the helper syscall.
  if (setmlfq(getpid(), 0, 50) != -1 ||
 3dc:	3b2000ef          	jal	78e <getpid>
 3e0:	03200613          	li	a2,50
 3e4:	4581                	li	a1,0
 3e6:	3d8000ef          	jal	7be <setmlfq>
 3ea:	57fd                	li	a5,-1
 3ec:	02f50163          	beq	a0,a5,40e <main+0x3e4>
      setmlfq(getpid(), 2, 101) != -1) {
    printf("MLFQ test: invalid setmlfq arguments were not rejected.\n");
 3f0:	00001517          	auipc	a0,0x1
 3f4:	d9050513          	addi	a0,a0,-624 # 1180 <malloc+0x55c>
 3f8:	774000ef          	jal	b6c <printf>
    failed = 1;
  }

  if (failed) {
    printf("MLFQ test: FAILED\n");
 3fc:	00001517          	auipc	a0,0x1
 400:	dc450513          	addi	a0,a0,-572 # 11c0 <malloc+0x59c>
 404:	768000ef          	jal	b6c <printf>
    exit(1);
 408:	4505                	li	a0,1
 40a:	304000ef          	jal	70e <exit>
      setmlfq(getpid(), 2, 101) != -1) {
 40e:	380000ef          	jal	78e <getpid>
 412:	06500613          	li	a2,101
 416:	4589                	li	a1,2
 418:	3a6000ef          	jal	7be <setmlfq>
  if (setmlfq(getpid(), 0, 50) != -1 ||
 41c:	57fd                	li	a5,-1
 41e:	fcf519e3          	bne	a0,a5,3f0 <main+0x3c6>
  if (failed) {
 422:	fc0a9de3          	bnez	s5,3fc <main+0x3d2>
  }

  printf("MLFQ test: PASS\n");
 426:	00001517          	auipc	a0,0x1
 42a:	db250513          	addi	a0,a0,-590 # 11d8 <malloc+0x5b4>
 42e:	73e000ef          	jal	b6c <printf>
  exit(0);
 432:	4501                	li	a0,0
 434:	2da000ef          	jal	70e <exit>
  printf("START: mlfqtest queue=%d; shell queue=%d (expected 3 and 1).\n",
 438:	567d                	li	a2,-1
 43a:	85b2                	mv	a1,a2
 43c:	00001517          	auipc	a0,0x1
 440:	92c50513          	addi	a0,a0,-1748 # d68 <malloc+0x144>
 444:	728000ef          	jal	b6c <printf>
    printf("START: FAIL (expected mlfqtest in Queue 3 and shell in Queue 1).\n");
 448:	00001517          	auipc	a0,0x1
 44c:	96050513          	addi	a0,a0,-1696 # da8 <malloc+0x184>
 450:	71c000ef          	jal	b6c <printf>
    failed = 1;
 454:	4a85                	li	s5,1
 456:	b149                	j	d8 <main+0xae>

0000000000000458 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 458:	1141                	addi	sp,sp,-16
 45a:	e406                	sd	ra,8(sp)
 45c:	e022                	sd	s0,0(sp)
 45e:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 460:	bcbff0ef          	jal	2a <main>
  exit(r);
 464:	2aa000ef          	jal	70e <exit>

0000000000000468 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 468:	1141                	addi	sp,sp,-16
 46a:	e406                	sd	ra,8(sp)
 46c:	e022                	sd	s0,0(sp)
 46e:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 470:	87aa                	mv	a5,a0
 472:	0585                	addi	a1,a1,1
 474:	0785                	addi	a5,a5,1
 476:	fff5c703          	lbu	a4,-1(a1)
 47a:	fee78fa3          	sb	a4,-1(a5)
 47e:	fb75                	bnez	a4,472 <strcpy+0xa>
    ;
  return os;
}
 480:	60a2                	ld	ra,8(sp)
 482:	6402                	ld	s0,0(sp)
 484:	0141                	addi	sp,sp,16
 486:	8082                	ret

0000000000000488 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 488:	1141                	addi	sp,sp,-16
 48a:	e406                	sd	ra,8(sp)
 48c:	e022                	sd	s0,0(sp)
 48e:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 490:	00054783          	lbu	a5,0(a0)
 494:	cb91                	beqz	a5,4a8 <strcmp+0x20>
 496:	0005c703          	lbu	a4,0(a1)
 49a:	00f71763          	bne	a4,a5,4a8 <strcmp+0x20>
    p++, q++;
 49e:	0505                	addi	a0,a0,1
 4a0:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 4a2:	00054783          	lbu	a5,0(a0)
 4a6:	fbe5                	bnez	a5,496 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 4a8:	0005c503          	lbu	a0,0(a1)
}
 4ac:	40a7853b          	subw	a0,a5,a0
 4b0:	60a2                	ld	ra,8(sp)
 4b2:	6402                	ld	s0,0(sp)
 4b4:	0141                	addi	sp,sp,16
 4b6:	8082                	ret

00000000000004b8 <strlen>:

uint
strlen(const char *s)
{
 4b8:	1141                	addi	sp,sp,-16
 4ba:	e406                	sd	ra,8(sp)
 4bc:	e022                	sd	s0,0(sp)
 4be:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 4c0:	00054783          	lbu	a5,0(a0)
 4c4:	cf91                	beqz	a5,4e0 <strlen+0x28>
 4c6:	00150793          	addi	a5,a0,1
 4ca:	86be                	mv	a3,a5
 4cc:	0785                	addi	a5,a5,1
 4ce:	fff7c703          	lbu	a4,-1(a5)
 4d2:	ff65                	bnez	a4,4ca <strlen+0x12>
 4d4:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 4d8:	60a2                	ld	ra,8(sp)
 4da:	6402                	ld	s0,0(sp)
 4dc:	0141                	addi	sp,sp,16
 4de:	8082                	ret
  for (n = 0; s[n]; n++)
 4e0:	4501                	li	a0,0
 4e2:	bfdd                	j	4d8 <strlen+0x20>

00000000000004e4 <memset>:

void *
memset(void *dst, int c, uint n)
{
 4e4:	1141                	addi	sp,sp,-16
 4e6:	e406                	sd	ra,8(sp)
 4e8:	e022                	sd	s0,0(sp)
 4ea:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 4ec:	ca19                	beqz	a2,502 <memset+0x1e>
 4ee:	87aa                	mv	a5,a0
 4f0:	1602                	slli	a2,a2,0x20
 4f2:	9201                	srli	a2,a2,0x20
 4f4:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 4f8:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 4fc:	0785                	addi	a5,a5,1
 4fe:	fee79de3          	bne	a5,a4,4f8 <memset+0x14>
  }
  return dst;
}
 502:	60a2                	ld	ra,8(sp)
 504:	6402                	ld	s0,0(sp)
 506:	0141                	addi	sp,sp,16
 508:	8082                	ret

000000000000050a <strchr>:

char *
strchr(const char *s, char c)
{
 50a:	1141                	addi	sp,sp,-16
 50c:	e406                	sd	ra,8(sp)
 50e:	e022                	sd	s0,0(sp)
 510:	0800                	addi	s0,sp,16
  for (; *s; s++)
 512:	00054783          	lbu	a5,0(a0)
 516:	cf81                	beqz	a5,52e <strchr+0x24>
    if (*s == c)
 518:	00f58763          	beq	a1,a5,526 <strchr+0x1c>
  for (; *s; s++)
 51c:	0505                	addi	a0,a0,1
 51e:	00054783          	lbu	a5,0(a0)
 522:	fbfd                	bnez	a5,518 <strchr+0xe>
      return (char *)s;
  return 0;
 524:	4501                	li	a0,0
}
 526:	60a2                	ld	ra,8(sp)
 528:	6402                	ld	s0,0(sp)
 52a:	0141                	addi	sp,sp,16
 52c:	8082                	ret
  return 0;
 52e:	4501                	li	a0,0
 530:	bfdd                	j	526 <strchr+0x1c>

0000000000000532 <gets>:

char *
gets(char *buf, int max)
{
 532:	711d                	addi	sp,sp,-96
 534:	ec86                	sd	ra,88(sp)
 536:	e8a2                	sd	s0,80(sp)
 538:	e4a6                	sd	s1,72(sp)
 53a:	e0ca                	sd	s2,64(sp)
 53c:	fc4e                	sd	s3,56(sp)
 53e:	f852                	sd	s4,48(sp)
 540:	f456                	sd	s5,40(sp)
 542:	f05a                	sd	s6,32(sp)
 544:	ec5e                	sd	s7,24(sp)
 546:	e862                	sd	s8,16(sp)
 548:	1080                	addi	s0,sp,96
 54a:	8baa                	mv	s7,a0
 54c:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 54e:	892a                	mv	s2,a0
 550:	4481                	li	s1,0
    cc = read(0, &c, 1);
 552:	faf40b13          	addi	s6,s0,-81
 556:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 558:	8c26                	mv	s8,s1
 55a:	0014899b          	addiw	s3,s1,1
 55e:	84ce                	mv	s1,s3
 560:	0349d463          	bge	s3,s4,588 <gets+0x56>
    cc = read(0, &c, 1);
 564:	8656                	mv	a2,s5
 566:	85da                	mv	a1,s6
 568:	4501                	li	a0,0
 56a:	1bc000ef          	jal	726 <read>
    if (cc < 1)
 56e:	00a05d63          	blez	a0,588 <gets+0x56>
      break;
    buf[i++] = c;
 572:	faf44783          	lbu	a5,-81(s0)
 576:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 57a:	0905                	addi	s2,s2,1
 57c:	ff678713          	addi	a4,a5,-10
 580:	c319                	beqz	a4,586 <gets+0x54>
 582:	17cd                	addi	a5,a5,-13
 584:	fbf1                	bnez	a5,558 <gets+0x26>
    buf[i++] = c;
 586:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 588:	9c5e                	add	s8,s8,s7
 58a:	000c0023          	sb	zero,0(s8)
  return buf;
}
 58e:	855e                	mv	a0,s7
 590:	60e6                	ld	ra,88(sp)
 592:	6446                	ld	s0,80(sp)
 594:	64a6                	ld	s1,72(sp)
 596:	6906                	ld	s2,64(sp)
 598:	79e2                	ld	s3,56(sp)
 59a:	7a42                	ld	s4,48(sp)
 59c:	7aa2                	ld	s5,40(sp)
 59e:	7b02                	ld	s6,32(sp)
 5a0:	6be2                	ld	s7,24(sp)
 5a2:	6c42                	ld	s8,16(sp)
 5a4:	6125                	addi	sp,sp,96
 5a6:	8082                	ret

00000000000005a8 <stat>:

int
stat(const char *n, struct stat *st)
{
 5a8:	1101                	addi	sp,sp,-32
 5aa:	ec06                	sd	ra,24(sp)
 5ac:	e822                	sd	s0,16(sp)
 5ae:	e04a                	sd	s2,0(sp)
 5b0:	1000                	addi	s0,sp,32
 5b2:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 5b4:	4581                	li	a1,0
 5b6:	198000ef          	jal	74e <open>
  if (fd < 0)
 5ba:	02054263          	bltz	a0,5de <stat+0x36>
 5be:	e426                	sd	s1,8(sp)
 5c0:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 5c2:	85ca                	mv	a1,s2
 5c4:	1a2000ef          	jal	766 <fstat>
 5c8:	892a                	mv	s2,a0
  close(fd);
 5ca:	8526                	mv	a0,s1
 5cc:	16a000ef          	jal	736 <close>
  return r;
 5d0:	64a2                	ld	s1,8(sp)
}
 5d2:	854a                	mv	a0,s2
 5d4:	60e2                	ld	ra,24(sp)
 5d6:	6442                	ld	s0,16(sp)
 5d8:	6902                	ld	s2,0(sp)
 5da:	6105                	addi	sp,sp,32
 5dc:	8082                	ret
    return -1;
 5de:	57fd                	li	a5,-1
 5e0:	893e                	mv	s2,a5
 5e2:	bfc5                	j	5d2 <stat+0x2a>

00000000000005e4 <atoi>:

int
atoi(const char *s)
{
 5e4:	1141                	addi	sp,sp,-16
 5e6:	e406                	sd	ra,8(sp)
 5e8:	e022                	sd	s0,0(sp)
 5ea:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 5ec:	00054683          	lbu	a3,0(a0)
 5f0:	fd06879b          	addiw	a5,a3,-48
 5f4:	0ff7f793          	zext.b	a5,a5
 5f8:	4625                	li	a2,9
 5fa:	02f66963          	bltu	a2,a5,62c <atoi+0x48>
 5fe:	872a                	mv	a4,a0
  n = 0;
 600:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 602:	0705                	addi	a4,a4,1
 604:	0025179b          	slliw	a5,a0,0x2
 608:	9fa9                	addw	a5,a5,a0
 60a:	0017979b          	slliw	a5,a5,0x1
 60e:	9fb5                	addw	a5,a5,a3
 610:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 614:	00074683          	lbu	a3,0(a4)
 618:	fd06879b          	addiw	a5,a3,-48
 61c:	0ff7f793          	zext.b	a5,a5
 620:	fef671e3          	bgeu	a2,a5,602 <atoi+0x1e>
  return n;
}
 624:	60a2                	ld	ra,8(sp)
 626:	6402                	ld	s0,0(sp)
 628:	0141                	addi	sp,sp,16
 62a:	8082                	ret
  n = 0;
 62c:	4501                	li	a0,0
 62e:	bfdd                	j	624 <atoi+0x40>

0000000000000630 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 630:	1141                	addi	sp,sp,-16
 632:	e406                	sd	ra,8(sp)
 634:	e022                	sd	s0,0(sp)
 636:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 638:	02b57563          	bgeu	a0,a1,662 <memmove+0x32>
    while (n-- > 0)
 63c:	00c05f63          	blez	a2,65a <memmove+0x2a>
 640:	1602                	slli	a2,a2,0x20
 642:	9201                	srli	a2,a2,0x20
 644:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 648:	872a                	mv	a4,a0
      *dst++ = *src++;
 64a:	0585                	addi	a1,a1,1
 64c:	0705                	addi	a4,a4,1
 64e:	fff5c683          	lbu	a3,-1(a1)
 652:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 656:	fee79ae3          	bne	a5,a4,64a <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 65a:	60a2                	ld	ra,8(sp)
 65c:	6402                	ld	s0,0(sp)
 65e:	0141                	addi	sp,sp,16
 660:	8082                	ret
    while (n-- > 0)
 662:	fec05ce3          	blez	a2,65a <memmove+0x2a>
    dst += n;
 666:	00c50733          	add	a4,a0,a2
    src += n;
 66a:	95b2                	add	a1,a1,a2
 66c:	fff6079b          	addiw	a5,a2,-1
 670:	1782                	slli	a5,a5,0x20
 672:	9381                	srli	a5,a5,0x20
 674:	fff7c793          	not	a5,a5
 678:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 67a:	15fd                	addi	a1,a1,-1
 67c:	177d                	addi	a4,a4,-1
 67e:	0005c683          	lbu	a3,0(a1)
 682:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 686:	fef71ae3          	bne	a4,a5,67a <memmove+0x4a>
 68a:	bfc1                	j	65a <memmove+0x2a>

000000000000068c <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 68c:	1141                	addi	sp,sp,-16
 68e:	e406                	sd	ra,8(sp)
 690:	e022                	sd	s0,0(sp)
 692:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 694:	c61d                	beqz	a2,6c2 <memcmp+0x36>
 696:	1602                	slli	a2,a2,0x20
 698:	9201                	srli	a2,a2,0x20
 69a:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 69e:	00054783          	lbu	a5,0(a0)
 6a2:	0005c703          	lbu	a4,0(a1)
 6a6:	00e79863          	bne	a5,a4,6b6 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 6aa:	0505                	addi	a0,a0,1
    p2++;
 6ac:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 6ae:	fed518e3          	bne	a0,a3,69e <memcmp+0x12>
  }
  return 0;
 6b2:	4501                	li	a0,0
 6b4:	a019                	j	6ba <memcmp+0x2e>
      return *p1 - *p2;
 6b6:	40e7853b          	subw	a0,a5,a4
}
 6ba:	60a2                	ld	ra,8(sp)
 6bc:	6402                	ld	s0,0(sp)
 6be:	0141                	addi	sp,sp,16
 6c0:	8082                	ret
  return 0;
 6c2:	4501                	li	a0,0
 6c4:	bfdd                	j	6ba <memcmp+0x2e>

00000000000006c6 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 6c6:	1141                	addi	sp,sp,-16
 6c8:	e406                	sd	ra,8(sp)
 6ca:	e022                	sd	s0,0(sp)
 6cc:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 6ce:	f63ff0ef          	jal	630 <memmove>
}
 6d2:	60a2                	ld	ra,8(sp)
 6d4:	6402                	ld	s0,0(sp)
 6d6:	0141                	addi	sp,sp,16
 6d8:	8082                	ret

00000000000006da <sbrk>:

char *
sbrk(int n)
{
 6da:	1141                	addi	sp,sp,-16
 6dc:	e406                	sd	ra,8(sp)
 6de:	e022                	sd	s0,0(sp)
 6e0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 6e2:	4585                	li	a1,1
 6e4:	0b2000ef          	jal	796 <sys_sbrk>
}
 6e8:	60a2                	ld	ra,8(sp)
 6ea:	6402                	ld	s0,0(sp)
 6ec:	0141                	addi	sp,sp,16
 6ee:	8082                	ret

00000000000006f0 <sbrklazy>:

char *
sbrklazy(int n)
{
 6f0:	1141                	addi	sp,sp,-16
 6f2:	e406                	sd	ra,8(sp)
 6f4:	e022                	sd	s0,0(sp)
 6f6:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 6f8:	4589                	li	a1,2
 6fa:	09c000ef          	jal	796 <sys_sbrk>
}
 6fe:	60a2                	ld	ra,8(sp)
 700:	6402                	ld	s0,0(sp)
 702:	0141                	addi	sp,sp,16
 704:	8082                	ret

0000000000000706 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 706:	4885                	li	a7,1
 ecall
 708:	00000073          	ecall
 ret
 70c:	8082                	ret

000000000000070e <exit>:
.global exit
exit:
 li a7, SYS_exit
 70e:	4889                	li	a7,2
 ecall
 710:	00000073          	ecall
 ret
 714:	8082                	ret

0000000000000716 <wait>:
.global wait
wait:
 li a7, SYS_wait
 716:	488d                	li	a7,3
 ecall
 718:	00000073          	ecall
 ret
 71c:	8082                	ret

000000000000071e <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 71e:	4891                	li	a7,4
 ecall
 720:	00000073          	ecall
 ret
 724:	8082                	ret

0000000000000726 <read>:
.global read
read:
 li a7, SYS_read
 726:	4895                	li	a7,5
 ecall
 728:	00000073          	ecall
 ret
 72c:	8082                	ret

000000000000072e <write>:
.global write
write:
 li a7, SYS_write
 72e:	48c1                	li	a7,16
 ecall
 730:	00000073          	ecall
 ret
 734:	8082                	ret

0000000000000736 <close>:
.global close
close:
 li a7, SYS_close
 736:	48d5                	li	a7,21
 ecall
 738:	00000073          	ecall
 ret
 73c:	8082                	ret

000000000000073e <kill>:
.global kill
kill:
 li a7, SYS_kill
 73e:	4899                	li	a7,6
 ecall
 740:	00000073          	ecall
 ret
 744:	8082                	ret

0000000000000746 <exec>:
.global exec
exec:
 li a7, SYS_exec
 746:	489d                	li	a7,7
 ecall
 748:	00000073          	ecall
 ret
 74c:	8082                	ret

000000000000074e <open>:
.global open
open:
 li a7, SYS_open
 74e:	48bd                	li	a7,15
 ecall
 750:	00000073          	ecall
 ret
 754:	8082                	ret

0000000000000756 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 756:	48c5                	li	a7,17
 ecall
 758:	00000073          	ecall
 ret
 75c:	8082                	ret

000000000000075e <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 75e:	48c9                	li	a7,18
 ecall
 760:	00000073          	ecall
 ret
 764:	8082                	ret

0000000000000766 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 766:	48a1                	li	a7,8
 ecall
 768:	00000073          	ecall
 ret
 76c:	8082                	ret

000000000000076e <link>:
.global link
link:
 li a7, SYS_link
 76e:	48cd                	li	a7,19
 ecall
 770:	00000073          	ecall
 ret
 774:	8082                	ret

0000000000000776 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 776:	48d1                	li	a7,20
 ecall
 778:	00000073          	ecall
 ret
 77c:	8082                	ret

000000000000077e <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 77e:	48a5                	li	a7,9
 ecall
 780:	00000073          	ecall
 ret
 784:	8082                	ret

0000000000000786 <dup>:
.global dup
dup:
 li a7, SYS_dup
 786:	48a9                	li	a7,10
 ecall
 788:	00000073          	ecall
 ret
 78c:	8082                	ret

000000000000078e <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 78e:	48ad                	li	a7,11
 ecall
 790:	00000073          	ecall
 ret
 794:	8082                	ret

0000000000000796 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 796:	48b1                	li	a7,12
 ecall
 798:	00000073          	ecall
 ret
 79c:	8082                	ret

000000000000079e <pause>:
.global pause
pause:
 li a7, SYS_pause
 79e:	48b5                	li	a7,13
 ecall
 7a0:	00000073          	ecall
 ret
 7a4:	8082                	ret

00000000000007a6 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 7a6:	48b9                	li	a7,14
 ecall
 7a8:	00000073          	ecall
 ret
 7ac:	8082                	ret

00000000000007ae <sync>:
.global sync
sync:
 li a7, SYS_sync
 7ae:	48d9                	li	a7,22
 ecall
 7b0:	00000073          	ecall
 ret
 7b4:	8082                	ret

00000000000007b6 <getprocs>:
.global getprocs
getprocs:
 li a7, SYS_getprocs
 7b6:	48dd                	li	a7,23
 ecall
 7b8:	00000073          	ecall
 ret
 7bc:	8082                	ret

00000000000007be <setmlfq>:
.global setmlfq
setmlfq:
 li a7, SYS_setmlfq
 7be:	48e1                	li	a7,24
 ecall
 7c0:	00000073          	ecall
 ret
 7c4:	8082                	ret

00000000000007c6 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 7c6:	1101                	addi	sp,sp,-32
 7c8:	ec06                	sd	ra,24(sp)
 7ca:	e822                	sd	s0,16(sp)
 7cc:	1000                	addi	s0,sp,32
 7ce:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 7d2:	4605                	li	a2,1
 7d4:	fef40593          	addi	a1,s0,-17
 7d8:	f57ff0ef          	jal	72e <write>
}
 7dc:	60e2                	ld	ra,24(sp)
 7de:	6442                	ld	s0,16(sp)
 7e0:	6105                	addi	sp,sp,32
 7e2:	8082                	ret

00000000000007e4 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 7e4:	715d                	addi	sp,sp,-80
 7e6:	e486                	sd	ra,72(sp)
 7e8:	e0a2                	sd	s0,64(sp)
 7ea:	f84a                	sd	s2,48(sp)
 7ec:	f44e                	sd	s3,40(sp)
 7ee:	0880                	addi	s0,sp,80
 7f0:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 7f2:	c6d1                	beqz	a3,87e <printint+0x9a>
 7f4:	0805d563          	bgez	a1,87e <printint+0x9a>
    neg = 1;
    x = -xx;
 7f8:	40b005b3          	neg	a1,a1
    neg = 1;
 7fc:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 7fe:	fb840993          	addi	s3,s0,-72
  neg = 0;
 802:	86ce                	mv	a3,s3
  i = 0;
 804:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 806:	00001817          	auipc	a6,0x1
 80a:	a0a80813          	addi	a6,a6,-1526 # 1210 <digits>
 80e:	88ba                	mv	a7,a4
 810:	0017051b          	addiw	a0,a4,1
 814:	872a                	mv	a4,a0
 816:	02c5f7b3          	remu	a5,a1,a2
 81a:	97c2                	add	a5,a5,a6
 81c:	0007c783          	lbu	a5,0(a5)
 820:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 824:	87ae                	mv	a5,a1
 826:	02c5d5b3          	divu	a1,a1,a2
 82a:	0685                	addi	a3,a3,1
 82c:	fec7f1e3          	bgeu	a5,a2,80e <printint+0x2a>
  if (neg)
 830:	00030c63          	beqz	t1,848 <printint+0x64>
    buf[i++] = '-';
 834:	fd050793          	addi	a5,a0,-48
 838:	00878533          	add	a0,a5,s0
 83c:	02d00793          	li	a5,45
 840:	fef50423          	sb	a5,-24(a0)
 844:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 848:	02e05563          	blez	a4,872 <printint+0x8e>
 84c:	fc26                	sd	s1,56(sp)
 84e:	377d                	addiw	a4,a4,-1
 850:	00e984b3          	add	s1,s3,a4
 854:	19fd                	addi	s3,s3,-1
 856:	99ba                	add	s3,s3,a4
 858:	1702                	slli	a4,a4,0x20
 85a:	9301                	srli	a4,a4,0x20
 85c:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 860:	0004c583          	lbu	a1,0(s1)
 864:	854a                	mv	a0,s2
 866:	f61ff0ef          	jal	7c6 <putc>
  while (--i >= 0)
 86a:	14fd                	addi	s1,s1,-1
 86c:	ff349ae3          	bne	s1,s3,860 <printint+0x7c>
 870:	74e2                	ld	s1,56(sp)
}
 872:	60a6                	ld	ra,72(sp)
 874:	6406                	ld	s0,64(sp)
 876:	7942                	ld	s2,48(sp)
 878:	79a2                	ld	s3,40(sp)
 87a:	6161                	addi	sp,sp,80
 87c:	8082                	ret
  neg = 0;
 87e:	4301                	li	t1,0
 880:	bfbd                	j	7fe <printint+0x1a>

0000000000000882 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 882:	711d                	addi	sp,sp,-96
 884:	ec86                	sd	ra,88(sp)
 886:	e8a2                	sd	s0,80(sp)
 888:	e4a6                	sd	s1,72(sp)
 88a:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 88c:	0005c483          	lbu	s1,0(a1)
 890:	22048363          	beqz	s1,ab6 <vprintf+0x234>
 894:	e0ca                	sd	s2,64(sp)
 896:	fc4e                	sd	s3,56(sp)
 898:	f852                	sd	s4,48(sp)
 89a:	f456                	sd	s5,40(sp)
 89c:	f05a                	sd	s6,32(sp)
 89e:	ec5e                	sd	s7,24(sp)
 8a0:	e862                	sd	s8,16(sp)
 8a2:	8b2a                	mv	s6,a0
 8a4:	8a2e                	mv	s4,a1
 8a6:	8bb2                	mv	s7,a2
  state = 0;
 8a8:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 8aa:	4901                	li	s2,0
 8ac:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 8ae:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 8b2:	06400c13          	li	s8,100
 8b6:	a00d                	j	8d8 <vprintf+0x56>
        putc(fd, c0);
 8b8:	85a6                	mv	a1,s1
 8ba:	855a                	mv	a0,s6
 8bc:	f0bff0ef          	jal	7c6 <putc>
 8c0:	a019                	j	8c6 <vprintf+0x44>
    } else if (state == '%') {
 8c2:	03598363          	beq	s3,s5,8e8 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 8c6:	0019079b          	addiw	a5,s2,1
 8ca:	893e                	mv	s2,a5
 8cc:	873e                	mv	a4,a5
 8ce:	97d2                	add	a5,a5,s4
 8d0:	0007c483          	lbu	s1,0(a5)
 8d4:	1c048a63          	beqz	s1,aa8 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 8d8:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 8dc:	fe0993e3          	bnez	s3,8c2 <vprintf+0x40>
      if (c0 == '%') {
 8e0:	fd579ce3          	bne	a5,s5,8b8 <vprintf+0x36>
        state = '%';
 8e4:	89be                	mv	s3,a5
 8e6:	b7c5                	j	8c6 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 8e8:	00ea06b3          	add	a3,s4,a4
 8ec:	0016c603          	lbu	a2,1(a3)
      if (c1)
 8f0:	1c060863          	beqz	a2,ac0 <vprintf+0x23e>
      if (c0 == 'd') {
 8f4:	03878763          	beq	a5,s8,922 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 8f8:	f9478693          	addi	a3,a5,-108
 8fc:	0016b693          	seqz	a3,a3
 900:	f9c60593          	addi	a1,a2,-100
 904:	e99d                	bnez	a1,93a <vprintf+0xb8>
 906:	ca95                	beqz	a3,93a <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 908:	008b8493          	addi	s1,s7,8
 90c:	4685                	li	a3,1
 90e:	4629                	li	a2,10
 910:	000bb583          	ld	a1,0(s7)
 914:	855a                	mv	a0,s6
 916:	ecfff0ef          	jal	7e4 <printint>
        i += 1;
 91a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 91c:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 91e:	4981                	li	s3,0
 920:	b75d                	j	8c6 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 922:	008b8493          	addi	s1,s7,8
 926:	4685                	li	a3,1
 928:	4629                	li	a2,10
 92a:	000ba583          	lw	a1,0(s7)
 92e:	855a                	mv	a0,s6
 930:	eb5ff0ef          	jal	7e4 <printint>
 934:	8ba6                	mv	s7,s1
      state = 0;
 936:	4981                	li	s3,0
 938:	b779                	j	8c6 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 93a:	9752                	add	a4,a4,s4
 93c:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 940:	f9460713          	addi	a4,a2,-108
 944:	00173713          	seqz	a4,a4
 948:	8f75                	and	a4,a4,a3
 94a:	f9c58513          	addi	a0,a1,-100
 94e:	18051363          	bnez	a0,ad4 <vprintf+0x252>
 952:	18070163          	beqz	a4,ad4 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 956:	008b8493          	addi	s1,s7,8
 95a:	4685                	li	a3,1
 95c:	4629                	li	a2,10
 95e:	000bb583          	ld	a1,0(s7)
 962:	855a                	mv	a0,s6
 964:	e81ff0ef          	jal	7e4 <printint>
        i += 2;
 968:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 96a:	8ba6                	mv	s7,s1
      state = 0;
 96c:	4981                	li	s3,0
        i += 2;
 96e:	bfa1                	j	8c6 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 970:	008b8493          	addi	s1,s7,8
 974:	4681                	li	a3,0
 976:	4629                	li	a2,10
 978:	000be583          	lwu	a1,0(s7)
 97c:	855a                	mv	a0,s6
 97e:	e67ff0ef          	jal	7e4 <printint>
 982:	8ba6                	mv	s7,s1
      state = 0;
 984:	4981                	li	s3,0
 986:	b781                	j	8c6 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 988:	008b8493          	addi	s1,s7,8
 98c:	4681                	li	a3,0
 98e:	4629                	li	a2,10
 990:	000bb583          	ld	a1,0(s7)
 994:	855a                	mv	a0,s6
 996:	e4fff0ef          	jal	7e4 <printint>
        i += 1;
 99a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 99c:	8ba6                	mv	s7,s1
      state = 0;
 99e:	4981                	li	s3,0
 9a0:	b71d                	j	8c6 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 9a2:	008b8493          	addi	s1,s7,8
 9a6:	4681                	li	a3,0
 9a8:	4629                	li	a2,10
 9aa:	000bb583          	ld	a1,0(s7)
 9ae:	855a                	mv	a0,s6
 9b0:	e35ff0ef          	jal	7e4 <printint>
        i += 2;
 9b4:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 9b6:	8ba6                	mv	s7,s1
      state = 0;
 9b8:	4981                	li	s3,0
        i += 2;
 9ba:	b731                	j	8c6 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 9bc:	008b8493          	addi	s1,s7,8
 9c0:	4681                	li	a3,0
 9c2:	4641                	li	a2,16
 9c4:	000be583          	lwu	a1,0(s7)
 9c8:	855a                	mv	a0,s6
 9ca:	e1bff0ef          	jal	7e4 <printint>
 9ce:	8ba6                	mv	s7,s1
      state = 0;
 9d0:	4981                	li	s3,0
 9d2:	bdd5                	j	8c6 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 9d4:	008b8493          	addi	s1,s7,8
 9d8:	4681                	li	a3,0
 9da:	4641                	li	a2,16
 9dc:	000bb583          	ld	a1,0(s7)
 9e0:	855a                	mv	a0,s6
 9e2:	e03ff0ef          	jal	7e4 <printint>
        i += 1;
 9e6:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 9e8:	8ba6                	mv	s7,s1
      state = 0;
 9ea:	4981                	li	s3,0
 9ec:	bde9                	j	8c6 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 9ee:	008b8493          	addi	s1,s7,8
 9f2:	4681                	li	a3,0
 9f4:	4641                	li	a2,16
 9f6:	000bb583          	ld	a1,0(s7)
 9fa:	855a                	mv	a0,s6
 9fc:	de9ff0ef          	jal	7e4 <printint>
        i += 2;
 a00:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 a02:	8ba6                	mv	s7,s1
      state = 0;
 a04:	4981                	li	s3,0
        i += 2;
 a06:	b5c1                	j	8c6 <vprintf+0x44>
 a08:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 a0a:	008b8793          	addi	a5,s7,8
 a0e:	8cbe                	mv	s9,a5
 a10:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 a14:	03000593          	li	a1,48
 a18:	855a                	mv	a0,s6
 a1a:	dadff0ef          	jal	7c6 <putc>
  putc(fd, 'x');
 a1e:	07800593          	li	a1,120
 a22:	855a                	mv	a0,s6
 a24:	da3ff0ef          	jal	7c6 <putc>
 a28:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 a2a:	00000b97          	auipc	s7,0x0
 a2e:	7e6b8b93          	addi	s7,s7,2022 # 1210 <digits>
 a32:	03c9d793          	srli	a5,s3,0x3c
 a36:	97de                	add	a5,a5,s7
 a38:	0007c583          	lbu	a1,0(a5)
 a3c:	855a                	mv	a0,s6
 a3e:	d89ff0ef          	jal	7c6 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 a42:	0992                	slli	s3,s3,0x4
 a44:	34fd                	addiw	s1,s1,-1
 a46:	f4f5                	bnez	s1,a32 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 a48:	8be6                	mv	s7,s9
      state = 0;
 a4a:	4981                	li	s3,0
 a4c:	6ca2                	ld	s9,8(sp)
 a4e:	bda5                	j	8c6 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 a50:	008b8493          	addi	s1,s7,8
 a54:	000bc583          	lbu	a1,0(s7)
 a58:	855a                	mv	a0,s6
 a5a:	d6dff0ef          	jal	7c6 <putc>
 a5e:	8ba6                	mv	s7,s1
      state = 0;
 a60:	4981                	li	s3,0
 a62:	b595                	j	8c6 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 a64:	008b8993          	addi	s3,s7,8
 a68:	000bb483          	ld	s1,0(s7)
 a6c:	cc91                	beqz	s1,a88 <vprintf+0x206>
        for (; *s; s++)
 a6e:	0004c583          	lbu	a1,0(s1)
 a72:	c985                	beqz	a1,aa2 <vprintf+0x220>
          putc(fd, *s);
 a74:	855a                	mv	a0,s6
 a76:	d51ff0ef          	jal	7c6 <putc>
        for (; *s; s++)
 a7a:	0485                	addi	s1,s1,1
 a7c:	0004c583          	lbu	a1,0(s1)
 a80:	f9f5                	bnez	a1,a74 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 a82:	8bce                	mv	s7,s3
      state = 0;
 a84:	4981                	li	s3,0
 a86:	b581                	j	8c6 <vprintf+0x44>
          s = "(null)";
 a88:	00000497          	auipc	s1,0x0
 a8c:	78048493          	addi	s1,s1,1920 # 1208 <malloc+0x5e4>
        for (; *s; s++)
 a90:	02800593          	li	a1,40
 a94:	b7c5                	j	a74 <vprintf+0x1f2>
        putc(fd, '%');
 a96:	85be                	mv	a1,a5
 a98:	855a                	mv	a0,s6
 a9a:	d2dff0ef          	jal	7c6 <putc>
      state = 0;
 a9e:	4981                	li	s3,0
 aa0:	b51d                	j	8c6 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 aa2:	8bce                	mv	s7,s3
      state = 0;
 aa4:	4981                	li	s3,0
 aa6:	b505                	j	8c6 <vprintf+0x44>
 aa8:	6906                	ld	s2,64(sp)
 aaa:	79e2                	ld	s3,56(sp)
 aac:	7a42                	ld	s4,48(sp)
 aae:	7aa2                	ld	s5,40(sp)
 ab0:	7b02                	ld	s6,32(sp)
 ab2:	6be2                	ld	s7,24(sp)
 ab4:	6c42                	ld	s8,16(sp)
    }
  }
}
 ab6:	60e6                	ld	ra,88(sp)
 ab8:	6446                	ld	s0,80(sp)
 aba:	64a6                	ld	s1,72(sp)
 abc:	6125                	addi	sp,sp,96
 abe:	8082                	ret
      if (c0 == 'd') {
 ac0:	06400713          	li	a4,100
 ac4:	e4e78fe3          	beq	a5,a4,922 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 ac8:	f9478693          	addi	a3,a5,-108
 acc:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 ad0:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 ad2:	4701                	li	a4,0
      } else if (c0 == 'u') {
 ad4:	07500513          	li	a0,117
 ad8:	e8a78ce3          	beq	a5,a0,970 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 adc:	f8b60513          	addi	a0,a2,-117
 ae0:	e119                	bnez	a0,ae6 <vprintf+0x264>
 ae2:	ea0693e3          	bnez	a3,988 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 ae6:	f8b58513          	addi	a0,a1,-117
 aea:	e119                	bnez	a0,af0 <vprintf+0x26e>
 aec:	ea071be3          	bnez	a4,9a2 <vprintf+0x120>
      } else if (c0 == 'x') {
 af0:	07800513          	li	a0,120
 af4:	eca784e3          	beq	a5,a0,9bc <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 af8:	f8860613          	addi	a2,a2,-120
 afc:	e219                	bnez	a2,b02 <vprintf+0x280>
 afe:	ec069be3          	bnez	a3,9d4 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 b02:	f8858593          	addi	a1,a1,-120
 b06:	e199                	bnez	a1,b0c <vprintf+0x28a>
 b08:	ee0713e3          	bnez	a4,9ee <vprintf+0x16c>
      } else if (c0 == 'p') {
 b0c:	07000713          	li	a4,112
 b10:	eee78ce3          	beq	a5,a4,a08 <vprintf+0x186>
      } else if (c0 == 'c') {
 b14:	06300713          	li	a4,99
 b18:	f2e78ce3          	beq	a5,a4,a50 <vprintf+0x1ce>
      } else if (c0 == 's') {
 b1c:	07300713          	li	a4,115
 b20:	f4e782e3          	beq	a5,a4,a64 <vprintf+0x1e2>
      } else if (c0 == '%') {
 b24:	02500713          	li	a4,37
 b28:	f6e787e3          	beq	a5,a4,a96 <vprintf+0x214>
        putc(fd, '%');
 b2c:	02500593          	li	a1,37
 b30:	855a                	mv	a0,s6
 b32:	c95ff0ef          	jal	7c6 <putc>
        putc(fd, c0);
 b36:	85a6                	mv	a1,s1
 b38:	855a                	mv	a0,s6
 b3a:	c8dff0ef          	jal	7c6 <putc>
      state = 0;
 b3e:	4981                	li	s3,0
 b40:	b359                	j	8c6 <vprintf+0x44>

0000000000000b42 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 b42:	715d                	addi	sp,sp,-80
 b44:	ec06                	sd	ra,24(sp)
 b46:	e822                	sd	s0,16(sp)
 b48:	1000                	addi	s0,sp,32
 b4a:	e010                	sd	a2,0(s0)
 b4c:	e414                	sd	a3,8(s0)
 b4e:	e818                	sd	a4,16(s0)
 b50:	ec1c                	sd	a5,24(s0)
 b52:	03043023          	sd	a6,32(s0)
 b56:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 b5a:	8622                	mv	a2,s0
 b5c:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 b60:	d23ff0ef          	jal	882 <vprintf>
}
 b64:	60e2                	ld	ra,24(sp)
 b66:	6442                	ld	s0,16(sp)
 b68:	6161                	addi	sp,sp,80
 b6a:	8082                	ret

0000000000000b6c <printf>:

void
printf(const char *fmt, ...)
{
 b6c:	711d                	addi	sp,sp,-96
 b6e:	ec06                	sd	ra,24(sp)
 b70:	e822                	sd	s0,16(sp)
 b72:	1000                	addi	s0,sp,32
 b74:	e40c                	sd	a1,8(s0)
 b76:	e810                	sd	a2,16(s0)
 b78:	ec14                	sd	a3,24(s0)
 b7a:	f018                	sd	a4,32(s0)
 b7c:	f41c                	sd	a5,40(s0)
 b7e:	03043823          	sd	a6,48(s0)
 b82:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 b86:	00840613          	addi	a2,s0,8
 b8a:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 b8e:	85aa                	mv	a1,a0
 b90:	4505                	li	a0,1
 b92:	cf1ff0ef          	jal	882 <vprintf>
}
 b96:	60e2                	ld	ra,24(sp)
 b98:	6442                	ld	s0,16(sp)
 b9a:	6125                	addi	sp,sp,96
 b9c:	8082                	ret

0000000000000b9e <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 b9e:	1141                	addi	sp,sp,-16
 ba0:	e406                	sd	ra,8(sp)
 ba2:	e022                	sd	s0,0(sp)
 ba4:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 ba6:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 baa:	00001797          	auipc	a5,0x1
 bae:	4567b783          	ld	a5,1110(a5) # 2000 <freep>
 bb2:	a039                	j	bc0 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 bb4:	6398                	ld	a4,0(a5)
 bb6:	00e7e463          	bltu	a5,a4,bbe <free+0x20>
 bba:	00e6ea63          	bltu	a3,a4,bce <free+0x30>
{
 bbe:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 bc0:	fed7fae3          	bgeu	a5,a3,bb4 <free+0x16>
 bc4:	6398                	ld	a4,0(a5)
 bc6:	00e6e463          	bltu	a3,a4,bce <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 bca:	fee7eae3          	bltu	a5,a4,bbe <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 bce:	ff852583          	lw	a1,-8(a0)
 bd2:	6390                	ld	a2,0(a5)
 bd4:	02059813          	slli	a6,a1,0x20
 bd8:	01c85713          	srli	a4,a6,0x1c
 bdc:	9736                	add	a4,a4,a3
 bde:	02e60563          	beq	a2,a4,c08 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 be2:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 be6:	4790                	lw	a2,8(a5)
 be8:	02061593          	slli	a1,a2,0x20
 bec:	01c5d713          	srli	a4,a1,0x1c
 bf0:	973e                	add	a4,a4,a5
 bf2:	02e68263          	beq	a3,a4,c16 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 bf6:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 bf8:	00001717          	auipc	a4,0x1
 bfc:	40f73423          	sd	a5,1032(a4) # 2000 <freep>
}
 c00:	60a2                	ld	ra,8(sp)
 c02:	6402                	ld	s0,0(sp)
 c04:	0141                	addi	sp,sp,16
 c06:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 c08:	4618                	lw	a4,8(a2)
 c0a:	9f2d                	addw	a4,a4,a1
 c0c:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 c10:	6398                	ld	a4,0(a5)
 c12:	6310                	ld	a2,0(a4)
 c14:	b7f9                	j	be2 <free+0x44>
    p->s.size += bp->s.size;
 c16:	ff852703          	lw	a4,-8(a0)
 c1a:	9f31                	addw	a4,a4,a2
 c1c:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 c1e:	ff053683          	ld	a3,-16(a0)
 c22:	bfd1                	j	bf6 <free+0x58>

0000000000000c24 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 c24:	7139                	addi	sp,sp,-64
 c26:	fc06                	sd	ra,56(sp)
 c28:	f822                	sd	s0,48(sp)
 c2a:	f04a                	sd	s2,32(sp)
 c2c:	ec4e                	sd	s3,24(sp)
 c2e:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 c30:	02051993          	slli	s3,a0,0x20
 c34:	0209d993          	srli	s3,s3,0x20
 c38:	09bd                	addi	s3,s3,15
 c3a:	0049d993          	srli	s3,s3,0x4
 c3e:	2985                	addiw	s3,s3,1
 c40:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 c42:	00001517          	auipc	a0,0x1
 c46:	3be53503          	ld	a0,958(a0) # 2000 <freep>
 c4a:	c905                	beqz	a0,c7a <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 c4c:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 c4e:	4798                	lw	a4,8(a5)
 c50:	09377663          	bgeu	a4,s3,cdc <malloc+0xb8>
 c54:	f426                	sd	s1,40(sp)
 c56:	e852                	sd	s4,16(sp)
 c58:	e456                	sd	s5,8(sp)
 c5a:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 c5c:	8a4e                	mv	s4,s3
 c5e:	6705                	lui	a4,0x1
 c60:	00e9f363          	bgeu	s3,a4,c66 <malloc+0x42>
 c64:	6a05                	lui	s4,0x1
 c66:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 c6a:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 c6e:	00001497          	auipc	s1,0x1
 c72:	39248493          	addi	s1,s1,914 # 2000 <freep>
  if (p == SBRK_ERROR)
 c76:	5afd                	li	s5,-1
 c78:	a83d                	j	cb6 <malloc+0x92>
 c7a:	f426                	sd	s1,40(sp)
 c7c:	e852                	sd	s4,16(sp)
 c7e:	e456                	sd	s5,8(sp)
 c80:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 c82:	00002797          	auipc	a5,0x2
 c86:	18e78793          	addi	a5,a5,398 # 2e10 <base>
 c8a:	00001717          	auipc	a4,0x1
 c8e:	36f73b23          	sd	a5,886(a4) # 2000 <freep>
 c92:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 c94:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 c98:	b7d1                	j	c5c <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 c9a:	6398                	ld	a4,0(a5)
 c9c:	e118                	sd	a4,0(a0)
 c9e:	a899                	j	cf4 <malloc+0xd0>
  hp->s.size = nu;
 ca0:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 ca4:	0541                	addi	a0,a0,16
 ca6:	ef9ff0ef          	jal	b9e <free>
  return freep;
 caa:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 cac:	c125                	beqz	a0,d0c <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 cae:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 cb0:	4798                	lw	a4,8(a5)
 cb2:	03277163          	bgeu	a4,s2,cd4 <malloc+0xb0>
    if (p == freep)
 cb6:	6098                	ld	a4,0(s1)
 cb8:	853e                	mv	a0,a5
 cba:	fef71ae3          	bne	a4,a5,cae <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 cbe:	8552                	mv	a0,s4
 cc0:	a1bff0ef          	jal	6da <sbrk>
  if (p == SBRK_ERROR)
 cc4:	fd551ee3          	bne	a0,s5,ca0 <malloc+0x7c>
        return 0;
 cc8:	4501                	li	a0,0
 cca:	74a2                	ld	s1,40(sp)
 ccc:	6a42                	ld	s4,16(sp)
 cce:	6aa2                	ld	s5,8(sp)
 cd0:	6b02                	ld	s6,0(sp)
 cd2:	a03d                	j	d00 <malloc+0xdc>
 cd4:	74a2                	ld	s1,40(sp)
 cd6:	6a42                	ld	s4,16(sp)
 cd8:	6aa2                	ld	s5,8(sp)
 cda:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 cdc:	fae90fe3          	beq	s2,a4,c9a <malloc+0x76>
        p->s.size -= nunits;
 ce0:	4137073b          	subw	a4,a4,s3
 ce4:	c798                	sw	a4,8(a5)
        p += p->s.size;
 ce6:	02071693          	slli	a3,a4,0x20
 cea:	01c6d713          	srli	a4,a3,0x1c
 cee:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 cf0:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 cf4:	00001717          	auipc	a4,0x1
 cf8:	30a73623          	sd	a0,780(a4) # 2000 <freep>
      return (void *)(p + 1);
 cfc:	01078513          	addi	a0,a5,16
  }
}
 d00:	70e2                	ld	ra,56(sp)
 d02:	7442                	ld	s0,48(sp)
 d04:	7902                	ld	s2,32(sp)
 d06:	69e2                	ld	s3,24(sp)
 d08:	6121                	addi	sp,sp,64
 d0a:	8082                	ret
 d0c:	74a2                	ld	s1,40(sp)
 d0e:	6a42                	ld	s4,16(sp)
 d10:	6aa2                	ld	s5,8(sp)
 d12:	6b02                	ld	s6,0(sp)
 d14:	b7f5                	j	d00 <malloc+0xdc>
