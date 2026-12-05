
user/_mlfqstress:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
  }
}

int
main(void)
{
   0:	7139                	addi	sp,sp,-64
   2:	fc06                	sd	ra,56(sp)
   4:	f822                	sd	s0,48(sp)
   6:	f426                	sd	s1,40(sp)
   8:	f04a                	sd	s2,32(sp)
   a:	0080                	addi	s0,sp,64
  printf("MLFQ multi-CPU stress test: creating %d workers.\n", CHILDREN);
   c:	4599                	li	a1,6
   e:	00001517          	auipc	a0,0x1
  12:	9c250513          	addi	a0,a0,-1598 # 9d0 <malloc+0xf8>
  16:	00b000ef          	jal	820 <printf>

  for (int i = 0; i < CHILDREN; i++) {
  1a:	4481                	li	s1,0
  1c:	4919                	li	s2,6
    int pid = fork();
  1e:	39c000ef          	jal	3ba <fork>
    if (pid < 0) {
  22:	04054063          	bltz	a0,62 <main+0x62>
      printf("mlfqstress: fork failed\n");
      exit(1);
    }

    if (pid == 0) {
  26:	c921                	beqz	a0,76 <main+0x76>
  for (int i = 0; i < CHILDREN; i++) {
  28:	2485                	addiw	s1,s1,1
  2a:	ff249ae3          	bne	s1,s2,1e <main+0x1e>
  2e:	ec4e                	sd	s3,24(sp)
  30:	4499                	li	s1,6
      exit(0);
    }
  }

  for (int i = 0; i < CHILDREN; i++) {
    int status = -1;
  32:	59fd                	li	s3,-1
    if (wait(&status) < 0 || status != 0) {
  34:	fcc40913          	addi	s2,s0,-52
    int status = -1;
  38:	fd342623          	sw	s3,-52(s0)
    if (wait(&status) < 0 || status != 0) {
  3c:	854a                	mv	a0,s2
  3e:	38c000ef          	jal	3ca <wait>
  42:	0a054a63          	bltz	a0,f6 <main+0xf6>
  46:	fcc42783          	lw	a5,-52(s0)
  4a:	e7d5                	bnez	a5,f6 <main+0xf6>
  for (int i = 0; i < CHILDREN; i++) {
  4c:	34fd                	addiw	s1,s1,-1
  4e:	f4ed                	bnez	s1,38 <main+0x38>
      printf("mlfqstress: worker failed (status=%d)\n", status);
      exit(1);
    }
  }

  printf("MLFQ multi-CPU stress test: PASS\n");
  50:	00001517          	auipc	a0,0x1
  54:	a7050513          	addi	a0,a0,-1424 # ac0 <malloc+0x1e8>
  58:	7c8000ef          	jal	820 <printf>
  exit(0);
  5c:	4501                	li	a0,0
  5e:	364000ef          	jal	3c2 <exit>
  62:	ec4e                	sd	s3,24(sp)
      printf("mlfqstress: fork failed\n");
  64:	00001517          	auipc	a0,0x1
  68:	9a450513          	addi	a0,a0,-1628 # a08 <malloc+0x130>
  6c:	7b4000ef          	jal	820 <printf>
      exit(1);
  70:	4505                	li	a0,1
  72:	350000ef          	jal	3c2 <exit>
      int burst = 1 + (i * 3);
  76:	490d                	li	s2,3
  78:	0324893b          	mulw	s2,s1,s2
  7c:	2905                	addiw	s2,s2,1
      if (setmlfq(getpid(), burst, 100) < 0) {
  7e:	3c4000ef          	jal	442 <getpid>
  82:	06400613          	li	a2,100
  86:	85ca                	mv	a1,s2
  88:	3ea000ef          	jal	472 <setmlfq>
  8c:	04054863          	bltz	a0,dc <main+0xdc>
  90:	ec4e                	sd	s3,24(sp)
      printf("worker %d (PID %d, burst=%d) started\n", i, getpid(), burst);
  92:	3b0000ef          	jal	442 <getpid>
  96:	862a                	mv	a2,a0
  98:	86ca                	mv	a3,s2
  9a:	85a6                	mv	a1,s1
  9c:	00001517          	auipc	a0,0x1
  a0:	9b450513          	addi	a0,a0,-1612 # a50 <malloc+0x178>
  a4:	77c000ef          	jal	820 <printf>
      run_for_ticks(RUN_TICKS + (uint)i * 5);
  a8:	4915                	li	s2,5
  aa:	0324893b          	mulw	s2,s1,s2
  ae:	2979                	addiw	s2,s2,30
  uint start = (uint)uptime();
  b0:	3aa000ef          	jal	45a <uptime>
  b4:	89aa                	mv	s3,a0
  while ((uint)uptime() - start < duration) {
  b6:	3a4000ef          	jal	45a <uptime>
  ba:	4135053b          	subw	a0,a0,s3
  be:	ff256ce3          	bltu	a0,s2,b6 <main+0xb6>
      printf("worker %d (PID %d) finished\n", i, getpid());
  c2:	380000ef          	jal	442 <getpid>
  c6:	862a                	mv	a2,a0
  c8:	85a6                	mv	a1,s1
  ca:	00001517          	auipc	a0,0x1
  ce:	9ae50513          	addi	a0,a0,-1618 # a78 <malloc+0x1a0>
  d2:	74e000ef          	jal	820 <printf>
      exit(0);
  d6:	4501                	li	a0,0
  d8:	2ea000ef          	jal	3c2 <exit>
  dc:	ec4e                	sd	s3,24(sp)
        printf("mlfqstress: setmlfq failed for PID %d\n", getpid());
  de:	364000ef          	jal	442 <getpid>
  e2:	85aa                	mv	a1,a0
  e4:	00001517          	auipc	a0,0x1
  e8:	94450513          	addi	a0,a0,-1724 # a28 <malloc+0x150>
  ec:	734000ef          	jal	820 <printf>
        exit(1);
  f0:	4505                	li	a0,1
  f2:	2d0000ef          	jal	3c2 <exit>
      printf("mlfqstress: worker failed (status=%d)\n", status);
  f6:	fcc42583          	lw	a1,-52(s0)
  fa:	00001517          	auipc	a0,0x1
  fe:	99e50513          	addi	a0,a0,-1634 # a98 <malloc+0x1c0>
 102:	71e000ef          	jal	820 <printf>
      exit(1);
 106:	4505                	li	a0,1
 108:	2ba000ef          	jal	3c2 <exit>

000000000000010c <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 10c:	1141                	addi	sp,sp,-16
 10e:	e406                	sd	ra,8(sp)
 110:	e022                	sd	s0,0(sp)
 112:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 114:	eedff0ef          	jal	0 <main>
  exit(r);
 118:	2aa000ef          	jal	3c2 <exit>

000000000000011c <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 11c:	1141                	addi	sp,sp,-16
 11e:	e406                	sd	ra,8(sp)
 120:	e022                	sd	s0,0(sp)
 122:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 124:	87aa                	mv	a5,a0
 126:	0585                	addi	a1,a1,1
 128:	0785                	addi	a5,a5,1
 12a:	fff5c703          	lbu	a4,-1(a1)
 12e:	fee78fa3          	sb	a4,-1(a5)
 132:	fb75                	bnez	a4,126 <strcpy+0xa>
    ;
  return os;
}
 134:	60a2                	ld	ra,8(sp)
 136:	6402                	ld	s0,0(sp)
 138:	0141                	addi	sp,sp,16
 13a:	8082                	ret

000000000000013c <strcmp>:

int
strcmp(const char *p, const char *q)
{
 13c:	1141                	addi	sp,sp,-16
 13e:	e406                	sd	ra,8(sp)
 140:	e022                	sd	s0,0(sp)
 142:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 144:	00054783          	lbu	a5,0(a0)
 148:	cb91                	beqz	a5,15c <strcmp+0x20>
 14a:	0005c703          	lbu	a4,0(a1)
 14e:	00f71763          	bne	a4,a5,15c <strcmp+0x20>
    p++, q++;
 152:	0505                	addi	a0,a0,1
 154:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 156:	00054783          	lbu	a5,0(a0)
 15a:	fbe5                	bnez	a5,14a <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 15c:	0005c503          	lbu	a0,0(a1)
}
 160:	40a7853b          	subw	a0,a5,a0
 164:	60a2                	ld	ra,8(sp)
 166:	6402                	ld	s0,0(sp)
 168:	0141                	addi	sp,sp,16
 16a:	8082                	ret

000000000000016c <strlen>:

uint
strlen(const char *s)
{
 16c:	1141                	addi	sp,sp,-16
 16e:	e406                	sd	ra,8(sp)
 170:	e022                	sd	s0,0(sp)
 172:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 174:	00054783          	lbu	a5,0(a0)
 178:	cf91                	beqz	a5,194 <strlen+0x28>
 17a:	00150793          	addi	a5,a0,1
 17e:	86be                	mv	a3,a5
 180:	0785                	addi	a5,a5,1
 182:	fff7c703          	lbu	a4,-1(a5)
 186:	ff65                	bnez	a4,17e <strlen+0x12>
 188:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 18c:	60a2                	ld	ra,8(sp)
 18e:	6402                	ld	s0,0(sp)
 190:	0141                	addi	sp,sp,16
 192:	8082                	ret
  for (n = 0; s[n]; n++)
 194:	4501                	li	a0,0
 196:	bfdd                	j	18c <strlen+0x20>

0000000000000198 <memset>:

void *
memset(void *dst, int c, uint n)
{
 198:	1141                	addi	sp,sp,-16
 19a:	e406                	sd	ra,8(sp)
 19c:	e022                	sd	s0,0(sp)
 19e:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 1a0:	ca19                	beqz	a2,1b6 <memset+0x1e>
 1a2:	87aa                	mv	a5,a0
 1a4:	1602                	slli	a2,a2,0x20
 1a6:	9201                	srli	a2,a2,0x20
 1a8:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 1ac:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 1b0:	0785                	addi	a5,a5,1
 1b2:	fee79de3          	bne	a5,a4,1ac <memset+0x14>
  }
  return dst;
}
 1b6:	60a2                	ld	ra,8(sp)
 1b8:	6402                	ld	s0,0(sp)
 1ba:	0141                	addi	sp,sp,16
 1bc:	8082                	ret

00000000000001be <strchr>:

char *
strchr(const char *s, char c)
{
 1be:	1141                	addi	sp,sp,-16
 1c0:	e406                	sd	ra,8(sp)
 1c2:	e022                	sd	s0,0(sp)
 1c4:	0800                	addi	s0,sp,16
  for (; *s; s++)
 1c6:	00054783          	lbu	a5,0(a0)
 1ca:	cf81                	beqz	a5,1e2 <strchr+0x24>
    if (*s == c)
 1cc:	00f58763          	beq	a1,a5,1da <strchr+0x1c>
  for (; *s; s++)
 1d0:	0505                	addi	a0,a0,1
 1d2:	00054783          	lbu	a5,0(a0)
 1d6:	fbfd                	bnez	a5,1cc <strchr+0xe>
      return (char *)s;
  return 0;
 1d8:	4501                	li	a0,0
}
 1da:	60a2                	ld	ra,8(sp)
 1dc:	6402                	ld	s0,0(sp)
 1de:	0141                	addi	sp,sp,16
 1e0:	8082                	ret
  return 0;
 1e2:	4501                	li	a0,0
 1e4:	bfdd                	j	1da <strchr+0x1c>

00000000000001e6 <gets>:

char *
gets(char *buf, int max)
{
 1e6:	711d                	addi	sp,sp,-96
 1e8:	ec86                	sd	ra,88(sp)
 1ea:	e8a2                	sd	s0,80(sp)
 1ec:	e4a6                	sd	s1,72(sp)
 1ee:	e0ca                	sd	s2,64(sp)
 1f0:	fc4e                	sd	s3,56(sp)
 1f2:	f852                	sd	s4,48(sp)
 1f4:	f456                	sd	s5,40(sp)
 1f6:	f05a                	sd	s6,32(sp)
 1f8:	ec5e                	sd	s7,24(sp)
 1fa:	e862                	sd	s8,16(sp)
 1fc:	1080                	addi	s0,sp,96
 1fe:	8baa                	mv	s7,a0
 200:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 202:	892a                	mv	s2,a0
 204:	4481                	li	s1,0
    cc = read(0, &c, 1);
 206:	faf40b13          	addi	s6,s0,-81
 20a:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 20c:	8c26                	mv	s8,s1
 20e:	0014899b          	addiw	s3,s1,1
 212:	84ce                	mv	s1,s3
 214:	0349d463          	bge	s3,s4,23c <gets+0x56>
    cc = read(0, &c, 1);
 218:	8656                	mv	a2,s5
 21a:	85da                	mv	a1,s6
 21c:	4501                	li	a0,0
 21e:	1bc000ef          	jal	3da <read>
    if (cc < 1)
 222:	00a05d63          	blez	a0,23c <gets+0x56>
      break;
    buf[i++] = c;
 226:	faf44783          	lbu	a5,-81(s0)
 22a:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 22e:	0905                	addi	s2,s2,1
 230:	ff678713          	addi	a4,a5,-10
 234:	c319                	beqz	a4,23a <gets+0x54>
 236:	17cd                	addi	a5,a5,-13
 238:	fbf1                	bnez	a5,20c <gets+0x26>
    buf[i++] = c;
 23a:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 23c:	9c5e                	add	s8,s8,s7
 23e:	000c0023          	sb	zero,0(s8)
  return buf;
}
 242:	855e                	mv	a0,s7
 244:	60e6                	ld	ra,88(sp)
 246:	6446                	ld	s0,80(sp)
 248:	64a6                	ld	s1,72(sp)
 24a:	6906                	ld	s2,64(sp)
 24c:	79e2                	ld	s3,56(sp)
 24e:	7a42                	ld	s4,48(sp)
 250:	7aa2                	ld	s5,40(sp)
 252:	7b02                	ld	s6,32(sp)
 254:	6be2                	ld	s7,24(sp)
 256:	6c42                	ld	s8,16(sp)
 258:	6125                	addi	sp,sp,96
 25a:	8082                	ret

000000000000025c <stat>:

int
stat(const char *n, struct stat *st)
{
 25c:	1101                	addi	sp,sp,-32
 25e:	ec06                	sd	ra,24(sp)
 260:	e822                	sd	s0,16(sp)
 262:	e04a                	sd	s2,0(sp)
 264:	1000                	addi	s0,sp,32
 266:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 268:	4581                	li	a1,0
 26a:	198000ef          	jal	402 <open>
  if (fd < 0)
 26e:	02054263          	bltz	a0,292 <stat+0x36>
 272:	e426                	sd	s1,8(sp)
 274:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 276:	85ca                	mv	a1,s2
 278:	1a2000ef          	jal	41a <fstat>
 27c:	892a                	mv	s2,a0
  close(fd);
 27e:	8526                	mv	a0,s1
 280:	16a000ef          	jal	3ea <close>
  return r;
 284:	64a2                	ld	s1,8(sp)
}
 286:	854a                	mv	a0,s2
 288:	60e2                	ld	ra,24(sp)
 28a:	6442                	ld	s0,16(sp)
 28c:	6902                	ld	s2,0(sp)
 28e:	6105                	addi	sp,sp,32
 290:	8082                	ret
    return -1;
 292:	57fd                	li	a5,-1
 294:	893e                	mv	s2,a5
 296:	bfc5                	j	286 <stat+0x2a>

0000000000000298 <atoi>:

int
atoi(const char *s)
{
 298:	1141                	addi	sp,sp,-16
 29a:	e406                	sd	ra,8(sp)
 29c:	e022                	sd	s0,0(sp)
 29e:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 2a0:	00054683          	lbu	a3,0(a0)
 2a4:	fd06879b          	addiw	a5,a3,-48
 2a8:	0ff7f793          	zext.b	a5,a5
 2ac:	4625                	li	a2,9
 2ae:	02f66963          	bltu	a2,a5,2e0 <atoi+0x48>
 2b2:	872a                	mv	a4,a0
  n = 0;
 2b4:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 2b6:	0705                	addi	a4,a4,1
 2b8:	0025179b          	slliw	a5,a0,0x2
 2bc:	9fa9                	addw	a5,a5,a0
 2be:	0017979b          	slliw	a5,a5,0x1
 2c2:	9fb5                	addw	a5,a5,a3
 2c4:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 2c8:	00074683          	lbu	a3,0(a4)
 2cc:	fd06879b          	addiw	a5,a3,-48
 2d0:	0ff7f793          	zext.b	a5,a5
 2d4:	fef671e3          	bgeu	a2,a5,2b6 <atoi+0x1e>
  return n;
}
 2d8:	60a2                	ld	ra,8(sp)
 2da:	6402                	ld	s0,0(sp)
 2dc:	0141                	addi	sp,sp,16
 2de:	8082                	ret
  n = 0;
 2e0:	4501                	li	a0,0
 2e2:	bfdd                	j	2d8 <atoi+0x40>

00000000000002e4 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 2e4:	1141                	addi	sp,sp,-16
 2e6:	e406                	sd	ra,8(sp)
 2e8:	e022                	sd	s0,0(sp)
 2ea:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 2ec:	02b57563          	bgeu	a0,a1,316 <memmove+0x32>
    while (n-- > 0)
 2f0:	00c05f63          	blez	a2,30e <memmove+0x2a>
 2f4:	1602                	slli	a2,a2,0x20
 2f6:	9201                	srli	a2,a2,0x20
 2f8:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 2fc:	872a                	mv	a4,a0
      *dst++ = *src++;
 2fe:	0585                	addi	a1,a1,1
 300:	0705                	addi	a4,a4,1
 302:	fff5c683          	lbu	a3,-1(a1)
 306:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 30a:	fee79ae3          	bne	a5,a4,2fe <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 30e:	60a2                	ld	ra,8(sp)
 310:	6402                	ld	s0,0(sp)
 312:	0141                	addi	sp,sp,16
 314:	8082                	ret
    while (n-- > 0)
 316:	fec05ce3          	blez	a2,30e <memmove+0x2a>
    dst += n;
 31a:	00c50733          	add	a4,a0,a2
    src += n;
 31e:	95b2                	add	a1,a1,a2
 320:	fff6079b          	addiw	a5,a2,-1
 324:	1782                	slli	a5,a5,0x20
 326:	9381                	srli	a5,a5,0x20
 328:	fff7c793          	not	a5,a5
 32c:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 32e:	15fd                	addi	a1,a1,-1
 330:	177d                	addi	a4,a4,-1
 332:	0005c683          	lbu	a3,0(a1)
 336:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 33a:	fef71ae3          	bne	a4,a5,32e <memmove+0x4a>
 33e:	bfc1                	j	30e <memmove+0x2a>

0000000000000340 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 340:	1141                	addi	sp,sp,-16
 342:	e406                	sd	ra,8(sp)
 344:	e022                	sd	s0,0(sp)
 346:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 348:	c61d                	beqz	a2,376 <memcmp+0x36>
 34a:	1602                	slli	a2,a2,0x20
 34c:	9201                	srli	a2,a2,0x20
 34e:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 352:	00054783          	lbu	a5,0(a0)
 356:	0005c703          	lbu	a4,0(a1)
 35a:	00e79863          	bne	a5,a4,36a <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 35e:	0505                	addi	a0,a0,1
    p2++;
 360:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 362:	fed518e3          	bne	a0,a3,352 <memcmp+0x12>
  }
  return 0;
 366:	4501                	li	a0,0
 368:	a019                	j	36e <memcmp+0x2e>
      return *p1 - *p2;
 36a:	40e7853b          	subw	a0,a5,a4
}
 36e:	60a2                	ld	ra,8(sp)
 370:	6402                	ld	s0,0(sp)
 372:	0141                	addi	sp,sp,16
 374:	8082                	ret
  return 0;
 376:	4501                	li	a0,0
 378:	bfdd                	j	36e <memcmp+0x2e>

000000000000037a <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 37a:	1141                	addi	sp,sp,-16
 37c:	e406                	sd	ra,8(sp)
 37e:	e022                	sd	s0,0(sp)
 380:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 382:	f63ff0ef          	jal	2e4 <memmove>
}
 386:	60a2                	ld	ra,8(sp)
 388:	6402                	ld	s0,0(sp)
 38a:	0141                	addi	sp,sp,16
 38c:	8082                	ret

000000000000038e <sbrk>:

char *
sbrk(int n)
{
 38e:	1141                	addi	sp,sp,-16
 390:	e406                	sd	ra,8(sp)
 392:	e022                	sd	s0,0(sp)
 394:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 396:	4585                	li	a1,1
 398:	0b2000ef          	jal	44a <sys_sbrk>
}
 39c:	60a2                	ld	ra,8(sp)
 39e:	6402                	ld	s0,0(sp)
 3a0:	0141                	addi	sp,sp,16
 3a2:	8082                	ret

00000000000003a4 <sbrklazy>:

char *
sbrklazy(int n)
{
 3a4:	1141                	addi	sp,sp,-16
 3a6:	e406                	sd	ra,8(sp)
 3a8:	e022                	sd	s0,0(sp)
 3aa:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 3ac:	4589                	li	a1,2
 3ae:	09c000ef          	jal	44a <sys_sbrk>
}
 3b2:	60a2                	ld	ra,8(sp)
 3b4:	6402                	ld	s0,0(sp)
 3b6:	0141                	addi	sp,sp,16
 3b8:	8082                	ret

00000000000003ba <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 3ba:	4885                	li	a7,1
 ecall
 3bc:	00000073          	ecall
 ret
 3c0:	8082                	ret

00000000000003c2 <exit>:
.global exit
exit:
 li a7, SYS_exit
 3c2:	4889                	li	a7,2
 ecall
 3c4:	00000073          	ecall
 ret
 3c8:	8082                	ret

00000000000003ca <wait>:
.global wait
wait:
 li a7, SYS_wait
 3ca:	488d                	li	a7,3
 ecall
 3cc:	00000073          	ecall
 ret
 3d0:	8082                	ret

00000000000003d2 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 3d2:	4891                	li	a7,4
 ecall
 3d4:	00000073          	ecall
 ret
 3d8:	8082                	ret

00000000000003da <read>:
.global read
read:
 li a7, SYS_read
 3da:	4895                	li	a7,5
 ecall
 3dc:	00000073          	ecall
 ret
 3e0:	8082                	ret

00000000000003e2 <write>:
.global write
write:
 li a7, SYS_write
 3e2:	48c1                	li	a7,16
 ecall
 3e4:	00000073          	ecall
 ret
 3e8:	8082                	ret

00000000000003ea <close>:
.global close
close:
 li a7, SYS_close
 3ea:	48d5                	li	a7,21
 ecall
 3ec:	00000073          	ecall
 ret
 3f0:	8082                	ret

00000000000003f2 <kill>:
.global kill
kill:
 li a7, SYS_kill
 3f2:	4899                	li	a7,6
 ecall
 3f4:	00000073          	ecall
 ret
 3f8:	8082                	ret

00000000000003fa <exec>:
.global exec
exec:
 li a7, SYS_exec
 3fa:	489d                	li	a7,7
 ecall
 3fc:	00000073          	ecall
 ret
 400:	8082                	ret

0000000000000402 <open>:
.global open
open:
 li a7, SYS_open
 402:	48bd                	li	a7,15
 ecall
 404:	00000073          	ecall
 ret
 408:	8082                	ret

000000000000040a <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 40a:	48c5                	li	a7,17
 ecall
 40c:	00000073          	ecall
 ret
 410:	8082                	ret

0000000000000412 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 412:	48c9                	li	a7,18
 ecall
 414:	00000073          	ecall
 ret
 418:	8082                	ret

000000000000041a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 41a:	48a1                	li	a7,8
 ecall
 41c:	00000073          	ecall
 ret
 420:	8082                	ret

0000000000000422 <link>:
.global link
link:
 li a7, SYS_link
 422:	48cd                	li	a7,19
 ecall
 424:	00000073          	ecall
 ret
 428:	8082                	ret

000000000000042a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 42a:	48d1                	li	a7,20
 ecall
 42c:	00000073          	ecall
 ret
 430:	8082                	ret

0000000000000432 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 432:	48a5                	li	a7,9
 ecall
 434:	00000073          	ecall
 ret
 438:	8082                	ret

000000000000043a <dup>:
.global dup
dup:
 li a7, SYS_dup
 43a:	48a9                	li	a7,10
 ecall
 43c:	00000073          	ecall
 ret
 440:	8082                	ret

0000000000000442 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 442:	48ad                	li	a7,11
 ecall
 444:	00000073          	ecall
 ret
 448:	8082                	ret

000000000000044a <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 44a:	48b1                	li	a7,12
 ecall
 44c:	00000073          	ecall
 ret
 450:	8082                	ret

0000000000000452 <pause>:
.global pause
pause:
 li a7, SYS_pause
 452:	48b5                	li	a7,13
 ecall
 454:	00000073          	ecall
 ret
 458:	8082                	ret

000000000000045a <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 45a:	48b9                	li	a7,14
 ecall
 45c:	00000073          	ecall
 ret
 460:	8082                	ret

0000000000000462 <sync>:
.global sync
sync:
 li a7, SYS_sync
 462:	48d9                	li	a7,22
 ecall
 464:	00000073          	ecall
 ret
 468:	8082                	ret

000000000000046a <getprocs>:
.global getprocs
getprocs:
 li a7, SYS_getprocs
 46a:	48dd                	li	a7,23
 ecall
 46c:	00000073          	ecall
 ret
 470:	8082                	ret

0000000000000472 <setmlfq>:
.global setmlfq
setmlfq:
 li a7, SYS_setmlfq
 472:	48e1                	li	a7,24
 ecall
 474:	00000073          	ecall
 ret
 478:	8082                	ret

000000000000047a <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 47a:	1101                	addi	sp,sp,-32
 47c:	ec06                	sd	ra,24(sp)
 47e:	e822                	sd	s0,16(sp)
 480:	1000                	addi	s0,sp,32
 482:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 486:	4605                	li	a2,1
 488:	fef40593          	addi	a1,s0,-17
 48c:	f57ff0ef          	jal	3e2 <write>
}
 490:	60e2                	ld	ra,24(sp)
 492:	6442                	ld	s0,16(sp)
 494:	6105                	addi	sp,sp,32
 496:	8082                	ret

0000000000000498 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 498:	715d                	addi	sp,sp,-80
 49a:	e486                	sd	ra,72(sp)
 49c:	e0a2                	sd	s0,64(sp)
 49e:	f84a                	sd	s2,48(sp)
 4a0:	f44e                	sd	s3,40(sp)
 4a2:	0880                	addi	s0,sp,80
 4a4:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 4a6:	c6d1                	beqz	a3,532 <printint+0x9a>
 4a8:	0805d563          	bgez	a1,532 <printint+0x9a>
    neg = 1;
    x = -xx;
 4ac:	40b005b3          	neg	a1,a1
    neg = 1;
 4b0:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 4b2:	fb840993          	addi	s3,s0,-72
  neg = 0;
 4b6:	86ce                	mv	a3,s3
  i = 0;
 4b8:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 4ba:	00000817          	auipc	a6,0x0
 4be:	63680813          	addi	a6,a6,1590 # af0 <digits>
 4c2:	88ba                	mv	a7,a4
 4c4:	0017051b          	addiw	a0,a4,1
 4c8:	872a                	mv	a4,a0
 4ca:	02c5f7b3          	remu	a5,a1,a2
 4ce:	97c2                	add	a5,a5,a6
 4d0:	0007c783          	lbu	a5,0(a5)
 4d4:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 4d8:	87ae                	mv	a5,a1
 4da:	02c5d5b3          	divu	a1,a1,a2
 4de:	0685                	addi	a3,a3,1
 4e0:	fec7f1e3          	bgeu	a5,a2,4c2 <printint+0x2a>
  if (neg)
 4e4:	00030c63          	beqz	t1,4fc <printint+0x64>
    buf[i++] = '-';
 4e8:	fd050793          	addi	a5,a0,-48
 4ec:	00878533          	add	a0,a5,s0
 4f0:	02d00793          	li	a5,45
 4f4:	fef50423          	sb	a5,-24(a0)
 4f8:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 4fc:	02e05563          	blez	a4,526 <printint+0x8e>
 500:	fc26                	sd	s1,56(sp)
 502:	377d                	addiw	a4,a4,-1
 504:	00e984b3          	add	s1,s3,a4
 508:	19fd                	addi	s3,s3,-1
 50a:	99ba                	add	s3,s3,a4
 50c:	1702                	slli	a4,a4,0x20
 50e:	9301                	srli	a4,a4,0x20
 510:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 514:	0004c583          	lbu	a1,0(s1)
 518:	854a                	mv	a0,s2
 51a:	f61ff0ef          	jal	47a <putc>
  while (--i >= 0)
 51e:	14fd                	addi	s1,s1,-1
 520:	ff349ae3          	bne	s1,s3,514 <printint+0x7c>
 524:	74e2                	ld	s1,56(sp)
}
 526:	60a6                	ld	ra,72(sp)
 528:	6406                	ld	s0,64(sp)
 52a:	7942                	ld	s2,48(sp)
 52c:	79a2                	ld	s3,40(sp)
 52e:	6161                	addi	sp,sp,80
 530:	8082                	ret
  neg = 0;
 532:	4301                	li	t1,0
 534:	bfbd                	j	4b2 <printint+0x1a>

0000000000000536 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 536:	711d                	addi	sp,sp,-96
 538:	ec86                	sd	ra,88(sp)
 53a:	e8a2                	sd	s0,80(sp)
 53c:	e4a6                	sd	s1,72(sp)
 53e:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 540:	0005c483          	lbu	s1,0(a1)
 544:	22048363          	beqz	s1,76a <vprintf+0x234>
 548:	e0ca                	sd	s2,64(sp)
 54a:	fc4e                	sd	s3,56(sp)
 54c:	f852                	sd	s4,48(sp)
 54e:	f456                	sd	s5,40(sp)
 550:	f05a                	sd	s6,32(sp)
 552:	ec5e                	sd	s7,24(sp)
 554:	e862                	sd	s8,16(sp)
 556:	8b2a                	mv	s6,a0
 558:	8a2e                	mv	s4,a1
 55a:	8bb2                	mv	s7,a2
  state = 0;
 55c:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 55e:	4901                	li	s2,0
 560:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 562:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 566:	06400c13          	li	s8,100
 56a:	a00d                	j	58c <vprintf+0x56>
        putc(fd, c0);
 56c:	85a6                	mv	a1,s1
 56e:	855a                	mv	a0,s6
 570:	f0bff0ef          	jal	47a <putc>
 574:	a019                	j	57a <vprintf+0x44>
    } else if (state == '%') {
 576:	03598363          	beq	s3,s5,59c <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 57a:	0019079b          	addiw	a5,s2,1
 57e:	893e                	mv	s2,a5
 580:	873e                	mv	a4,a5
 582:	97d2                	add	a5,a5,s4
 584:	0007c483          	lbu	s1,0(a5)
 588:	1c048a63          	beqz	s1,75c <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 58c:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 590:	fe0993e3          	bnez	s3,576 <vprintf+0x40>
      if (c0 == '%') {
 594:	fd579ce3          	bne	a5,s5,56c <vprintf+0x36>
        state = '%';
 598:	89be                	mv	s3,a5
 59a:	b7c5                	j	57a <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 59c:	00ea06b3          	add	a3,s4,a4
 5a0:	0016c603          	lbu	a2,1(a3)
      if (c1)
 5a4:	1c060863          	beqz	a2,774 <vprintf+0x23e>
      if (c0 == 'd') {
 5a8:	03878763          	beq	a5,s8,5d6 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 5ac:	f9478693          	addi	a3,a5,-108
 5b0:	0016b693          	seqz	a3,a3
 5b4:	f9c60593          	addi	a1,a2,-100
 5b8:	e99d                	bnez	a1,5ee <vprintf+0xb8>
 5ba:	ca95                	beqz	a3,5ee <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 5bc:	008b8493          	addi	s1,s7,8
 5c0:	4685                	li	a3,1
 5c2:	4629                	li	a2,10
 5c4:	000bb583          	ld	a1,0(s7)
 5c8:	855a                	mv	a0,s6
 5ca:	ecfff0ef          	jal	498 <printint>
        i += 1;
 5ce:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 5d0:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 5d2:	4981                	li	s3,0
 5d4:	b75d                	j	57a <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 5d6:	008b8493          	addi	s1,s7,8
 5da:	4685                	li	a3,1
 5dc:	4629                	li	a2,10
 5de:	000ba583          	lw	a1,0(s7)
 5e2:	855a                	mv	a0,s6
 5e4:	eb5ff0ef          	jal	498 <printint>
 5e8:	8ba6                	mv	s7,s1
      state = 0;
 5ea:	4981                	li	s3,0
 5ec:	b779                	j	57a <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 5ee:	9752                	add	a4,a4,s4
 5f0:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 5f4:	f9460713          	addi	a4,a2,-108
 5f8:	00173713          	seqz	a4,a4
 5fc:	8f75                	and	a4,a4,a3
 5fe:	f9c58513          	addi	a0,a1,-100
 602:	18051363          	bnez	a0,788 <vprintf+0x252>
 606:	18070163          	beqz	a4,788 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 60a:	008b8493          	addi	s1,s7,8
 60e:	4685                	li	a3,1
 610:	4629                	li	a2,10
 612:	000bb583          	ld	a1,0(s7)
 616:	855a                	mv	a0,s6
 618:	e81ff0ef          	jal	498 <printint>
        i += 2;
 61c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 61e:	8ba6                	mv	s7,s1
      state = 0;
 620:	4981                	li	s3,0
        i += 2;
 622:	bfa1                	j	57a <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 624:	008b8493          	addi	s1,s7,8
 628:	4681                	li	a3,0
 62a:	4629                	li	a2,10
 62c:	000be583          	lwu	a1,0(s7)
 630:	855a                	mv	a0,s6
 632:	e67ff0ef          	jal	498 <printint>
 636:	8ba6                	mv	s7,s1
      state = 0;
 638:	4981                	li	s3,0
 63a:	b781                	j	57a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 63c:	008b8493          	addi	s1,s7,8
 640:	4681                	li	a3,0
 642:	4629                	li	a2,10
 644:	000bb583          	ld	a1,0(s7)
 648:	855a                	mv	a0,s6
 64a:	e4fff0ef          	jal	498 <printint>
        i += 1;
 64e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 650:	8ba6                	mv	s7,s1
      state = 0;
 652:	4981                	li	s3,0
 654:	b71d                	j	57a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 656:	008b8493          	addi	s1,s7,8
 65a:	4681                	li	a3,0
 65c:	4629                	li	a2,10
 65e:	000bb583          	ld	a1,0(s7)
 662:	855a                	mv	a0,s6
 664:	e35ff0ef          	jal	498 <printint>
        i += 2;
 668:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 66a:	8ba6                	mv	s7,s1
      state = 0;
 66c:	4981                	li	s3,0
        i += 2;
 66e:	b731                	j	57a <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 670:	008b8493          	addi	s1,s7,8
 674:	4681                	li	a3,0
 676:	4641                	li	a2,16
 678:	000be583          	lwu	a1,0(s7)
 67c:	855a                	mv	a0,s6
 67e:	e1bff0ef          	jal	498 <printint>
 682:	8ba6                	mv	s7,s1
      state = 0;
 684:	4981                	li	s3,0
 686:	bdd5                	j	57a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 688:	008b8493          	addi	s1,s7,8
 68c:	4681                	li	a3,0
 68e:	4641                	li	a2,16
 690:	000bb583          	ld	a1,0(s7)
 694:	855a                	mv	a0,s6
 696:	e03ff0ef          	jal	498 <printint>
        i += 1;
 69a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 69c:	8ba6                	mv	s7,s1
      state = 0;
 69e:	4981                	li	s3,0
 6a0:	bde9                	j	57a <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 6a2:	008b8493          	addi	s1,s7,8
 6a6:	4681                	li	a3,0
 6a8:	4641                	li	a2,16
 6aa:	000bb583          	ld	a1,0(s7)
 6ae:	855a                	mv	a0,s6
 6b0:	de9ff0ef          	jal	498 <printint>
        i += 2;
 6b4:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 6b6:	8ba6                	mv	s7,s1
      state = 0;
 6b8:	4981                	li	s3,0
        i += 2;
 6ba:	b5c1                	j	57a <vprintf+0x44>
 6bc:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 6be:	008b8793          	addi	a5,s7,8
 6c2:	8cbe                	mv	s9,a5
 6c4:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 6c8:	03000593          	li	a1,48
 6cc:	855a                	mv	a0,s6
 6ce:	dadff0ef          	jal	47a <putc>
  putc(fd, 'x');
 6d2:	07800593          	li	a1,120
 6d6:	855a                	mv	a0,s6
 6d8:	da3ff0ef          	jal	47a <putc>
 6dc:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 6de:	00000b97          	auipc	s7,0x0
 6e2:	412b8b93          	addi	s7,s7,1042 # af0 <digits>
 6e6:	03c9d793          	srli	a5,s3,0x3c
 6ea:	97de                	add	a5,a5,s7
 6ec:	0007c583          	lbu	a1,0(a5)
 6f0:	855a                	mv	a0,s6
 6f2:	d89ff0ef          	jal	47a <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 6f6:	0992                	slli	s3,s3,0x4
 6f8:	34fd                	addiw	s1,s1,-1
 6fa:	f4f5                	bnez	s1,6e6 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 6fc:	8be6                	mv	s7,s9
      state = 0;
 6fe:	4981                	li	s3,0
 700:	6ca2                	ld	s9,8(sp)
 702:	bda5                	j	57a <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 704:	008b8493          	addi	s1,s7,8
 708:	000bc583          	lbu	a1,0(s7)
 70c:	855a                	mv	a0,s6
 70e:	d6dff0ef          	jal	47a <putc>
 712:	8ba6                	mv	s7,s1
      state = 0;
 714:	4981                	li	s3,0
 716:	b595                	j	57a <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 718:	008b8993          	addi	s3,s7,8
 71c:	000bb483          	ld	s1,0(s7)
 720:	cc91                	beqz	s1,73c <vprintf+0x206>
        for (; *s; s++)
 722:	0004c583          	lbu	a1,0(s1)
 726:	c985                	beqz	a1,756 <vprintf+0x220>
          putc(fd, *s);
 728:	855a                	mv	a0,s6
 72a:	d51ff0ef          	jal	47a <putc>
        for (; *s; s++)
 72e:	0485                	addi	s1,s1,1
 730:	0004c583          	lbu	a1,0(s1)
 734:	f9f5                	bnez	a1,728 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 736:	8bce                	mv	s7,s3
      state = 0;
 738:	4981                	li	s3,0
 73a:	b581                	j	57a <vprintf+0x44>
          s = "(null)";
 73c:	00000497          	auipc	s1,0x0
 740:	3ac48493          	addi	s1,s1,940 # ae8 <malloc+0x210>
        for (; *s; s++)
 744:	02800593          	li	a1,40
 748:	b7c5                	j	728 <vprintf+0x1f2>
        putc(fd, '%');
 74a:	85be                	mv	a1,a5
 74c:	855a                	mv	a0,s6
 74e:	d2dff0ef          	jal	47a <putc>
      state = 0;
 752:	4981                	li	s3,0
 754:	b51d                	j	57a <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 756:	8bce                	mv	s7,s3
      state = 0;
 758:	4981                	li	s3,0
 75a:	b505                	j	57a <vprintf+0x44>
 75c:	6906                	ld	s2,64(sp)
 75e:	79e2                	ld	s3,56(sp)
 760:	7a42                	ld	s4,48(sp)
 762:	7aa2                	ld	s5,40(sp)
 764:	7b02                	ld	s6,32(sp)
 766:	6be2                	ld	s7,24(sp)
 768:	6c42                	ld	s8,16(sp)
    }
  }
}
 76a:	60e6                	ld	ra,88(sp)
 76c:	6446                	ld	s0,80(sp)
 76e:	64a6                	ld	s1,72(sp)
 770:	6125                	addi	sp,sp,96
 772:	8082                	ret
      if (c0 == 'd') {
 774:	06400713          	li	a4,100
 778:	e4e78fe3          	beq	a5,a4,5d6 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 77c:	f9478693          	addi	a3,a5,-108
 780:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 784:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 786:	4701                	li	a4,0
      } else if (c0 == 'u') {
 788:	07500513          	li	a0,117
 78c:	e8a78ce3          	beq	a5,a0,624 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 790:	f8b60513          	addi	a0,a2,-117
 794:	e119                	bnez	a0,79a <vprintf+0x264>
 796:	ea0693e3          	bnez	a3,63c <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 79a:	f8b58513          	addi	a0,a1,-117
 79e:	e119                	bnez	a0,7a4 <vprintf+0x26e>
 7a0:	ea071be3          	bnez	a4,656 <vprintf+0x120>
      } else if (c0 == 'x') {
 7a4:	07800513          	li	a0,120
 7a8:	eca784e3          	beq	a5,a0,670 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 7ac:	f8860613          	addi	a2,a2,-120
 7b0:	e219                	bnez	a2,7b6 <vprintf+0x280>
 7b2:	ec069be3          	bnez	a3,688 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 7b6:	f8858593          	addi	a1,a1,-120
 7ba:	e199                	bnez	a1,7c0 <vprintf+0x28a>
 7bc:	ee0713e3          	bnez	a4,6a2 <vprintf+0x16c>
      } else if (c0 == 'p') {
 7c0:	07000713          	li	a4,112
 7c4:	eee78ce3          	beq	a5,a4,6bc <vprintf+0x186>
      } else if (c0 == 'c') {
 7c8:	06300713          	li	a4,99
 7cc:	f2e78ce3          	beq	a5,a4,704 <vprintf+0x1ce>
      } else if (c0 == 's') {
 7d0:	07300713          	li	a4,115
 7d4:	f4e782e3          	beq	a5,a4,718 <vprintf+0x1e2>
      } else if (c0 == '%') {
 7d8:	02500713          	li	a4,37
 7dc:	f6e787e3          	beq	a5,a4,74a <vprintf+0x214>
        putc(fd, '%');
 7e0:	02500593          	li	a1,37
 7e4:	855a                	mv	a0,s6
 7e6:	c95ff0ef          	jal	47a <putc>
        putc(fd, c0);
 7ea:	85a6                	mv	a1,s1
 7ec:	855a                	mv	a0,s6
 7ee:	c8dff0ef          	jal	47a <putc>
      state = 0;
 7f2:	4981                	li	s3,0
 7f4:	b359                	j	57a <vprintf+0x44>

00000000000007f6 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 7f6:	715d                	addi	sp,sp,-80
 7f8:	ec06                	sd	ra,24(sp)
 7fa:	e822                	sd	s0,16(sp)
 7fc:	1000                	addi	s0,sp,32
 7fe:	e010                	sd	a2,0(s0)
 800:	e414                	sd	a3,8(s0)
 802:	e818                	sd	a4,16(s0)
 804:	ec1c                	sd	a5,24(s0)
 806:	03043023          	sd	a6,32(s0)
 80a:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 80e:	8622                	mv	a2,s0
 810:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 814:	d23ff0ef          	jal	536 <vprintf>
}
 818:	60e2                	ld	ra,24(sp)
 81a:	6442                	ld	s0,16(sp)
 81c:	6161                	addi	sp,sp,80
 81e:	8082                	ret

0000000000000820 <printf>:

void
printf(const char *fmt, ...)
{
 820:	711d                	addi	sp,sp,-96
 822:	ec06                	sd	ra,24(sp)
 824:	e822                	sd	s0,16(sp)
 826:	1000                	addi	s0,sp,32
 828:	e40c                	sd	a1,8(s0)
 82a:	e810                	sd	a2,16(s0)
 82c:	ec14                	sd	a3,24(s0)
 82e:	f018                	sd	a4,32(s0)
 830:	f41c                	sd	a5,40(s0)
 832:	03043823          	sd	a6,48(s0)
 836:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 83a:	00840613          	addi	a2,s0,8
 83e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 842:	85aa                	mv	a1,a0
 844:	4505                	li	a0,1
 846:	cf1ff0ef          	jal	536 <vprintf>
}
 84a:	60e2                	ld	ra,24(sp)
 84c:	6442                	ld	s0,16(sp)
 84e:	6125                	addi	sp,sp,96
 850:	8082                	ret

0000000000000852 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 852:	1141                	addi	sp,sp,-16
 854:	e406                	sd	ra,8(sp)
 856:	e022                	sd	s0,0(sp)
 858:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 85a:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 85e:	00000797          	auipc	a5,0x0
 862:	7a27b783          	ld	a5,1954(a5) # 1000 <freep>
 866:	a039                	j	874 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 868:	6398                	ld	a4,0(a5)
 86a:	00e7e463          	bltu	a5,a4,872 <free+0x20>
 86e:	00e6ea63          	bltu	a3,a4,882 <free+0x30>
{
 872:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 874:	fed7fae3          	bgeu	a5,a3,868 <free+0x16>
 878:	6398                	ld	a4,0(a5)
 87a:	00e6e463          	bltu	a3,a4,882 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 87e:	fee7eae3          	bltu	a5,a4,872 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 882:	ff852583          	lw	a1,-8(a0)
 886:	6390                	ld	a2,0(a5)
 888:	02059813          	slli	a6,a1,0x20
 88c:	01c85713          	srli	a4,a6,0x1c
 890:	9736                	add	a4,a4,a3
 892:	02e60563          	beq	a2,a4,8bc <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 896:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 89a:	4790                	lw	a2,8(a5)
 89c:	02061593          	slli	a1,a2,0x20
 8a0:	01c5d713          	srli	a4,a1,0x1c
 8a4:	973e                	add	a4,a4,a5
 8a6:	02e68263          	beq	a3,a4,8ca <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 8aa:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 8ac:	00000717          	auipc	a4,0x0
 8b0:	74f73a23          	sd	a5,1876(a4) # 1000 <freep>
}
 8b4:	60a2                	ld	ra,8(sp)
 8b6:	6402                	ld	s0,0(sp)
 8b8:	0141                	addi	sp,sp,16
 8ba:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 8bc:	4618                	lw	a4,8(a2)
 8be:	9f2d                	addw	a4,a4,a1
 8c0:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 8c4:	6398                	ld	a4,0(a5)
 8c6:	6310                	ld	a2,0(a4)
 8c8:	b7f9                	j	896 <free+0x44>
    p->s.size += bp->s.size;
 8ca:	ff852703          	lw	a4,-8(a0)
 8ce:	9f31                	addw	a4,a4,a2
 8d0:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 8d2:	ff053683          	ld	a3,-16(a0)
 8d6:	bfd1                	j	8aa <free+0x58>

00000000000008d8 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 8d8:	7139                	addi	sp,sp,-64
 8da:	fc06                	sd	ra,56(sp)
 8dc:	f822                	sd	s0,48(sp)
 8de:	f04a                	sd	s2,32(sp)
 8e0:	ec4e                	sd	s3,24(sp)
 8e2:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 8e4:	02051993          	slli	s3,a0,0x20
 8e8:	0209d993          	srli	s3,s3,0x20
 8ec:	09bd                	addi	s3,s3,15
 8ee:	0049d993          	srli	s3,s3,0x4
 8f2:	2985                	addiw	s3,s3,1
 8f4:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 8f6:	00000517          	auipc	a0,0x0
 8fa:	70a53503          	ld	a0,1802(a0) # 1000 <freep>
 8fe:	c905                	beqz	a0,92e <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 900:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 902:	4798                	lw	a4,8(a5)
 904:	09377663          	bgeu	a4,s3,990 <malloc+0xb8>
 908:	f426                	sd	s1,40(sp)
 90a:	e852                	sd	s4,16(sp)
 90c:	e456                	sd	s5,8(sp)
 90e:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 910:	8a4e                	mv	s4,s3
 912:	6705                	lui	a4,0x1
 914:	00e9f363          	bgeu	s3,a4,91a <malloc+0x42>
 918:	6a05                	lui	s4,0x1
 91a:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 91e:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 922:	00000497          	auipc	s1,0x0
 926:	6de48493          	addi	s1,s1,1758 # 1000 <freep>
  if (p == SBRK_ERROR)
 92a:	5afd                	li	s5,-1
 92c:	a83d                	j	96a <malloc+0x92>
 92e:	f426                	sd	s1,40(sp)
 930:	e852                	sd	s4,16(sp)
 932:	e456                	sd	s5,8(sp)
 934:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 936:	00000797          	auipc	a5,0x0
 93a:	6da78793          	addi	a5,a5,1754 # 1010 <base>
 93e:	00000717          	auipc	a4,0x0
 942:	6cf73123          	sd	a5,1730(a4) # 1000 <freep>
 946:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 948:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 94c:	b7d1                	j	910 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 94e:	6398                	ld	a4,0(a5)
 950:	e118                	sd	a4,0(a0)
 952:	a899                	j	9a8 <malloc+0xd0>
  hp->s.size = nu;
 954:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 958:	0541                	addi	a0,a0,16
 95a:	ef9ff0ef          	jal	852 <free>
  return freep;
 95e:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 960:	c125                	beqz	a0,9c0 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 962:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 964:	4798                	lw	a4,8(a5)
 966:	03277163          	bgeu	a4,s2,988 <malloc+0xb0>
    if (p == freep)
 96a:	6098                	ld	a4,0(s1)
 96c:	853e                	mv	a0,a5
 96e:	fef71ae3          	bne	a4,a5,962 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 972:	8552                	mv	a0,s4
 974:	a1bff0ef          	jal	38e <sbrk>
  if (p == SBRK_ERROR)
 978:	fd551ee3          	bne	a0,s5,954 <malloc+0x7c>
        return 0;
 97c:	4501                	li	a0,0
 97e:	74a2                	ld	s1,40(sp)
 980:	6a42                	ld	s4,16(sp)
 982:	6aa2                	ld	s5,8(sp)
 984:	6b02                	ld	s6,0(sp)
 986:	a03d                	j	9b4 <malloc+0xdc>
 988:	74a2                	ld	s1,40(sp)
 98a:	6a42                	ld	s4,16(sp)
 98c:	6aa2                	ld	s5,8(sp)
 98e:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 990:	fae90fe3          	beq	s2,a4,94e <malloc+0x76>
        p->s.size -= nunits;
 994:	4137073b          	subw	a4,a4,s3
 998:	c798                	sw	a4,8(a5)
        p += p->s.size;
 99a:	02071693          	slli	a3,a4,0x20
 99e:	01c6d713          	srli	a4,a3,0x1c
 9a2:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 9a4:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 9a8:	00000717          	auipc	a4,0x0
 9ac:	64a73c23          	sd	a0,1624(a4) # 1000 <freep>
      return (void *)(p + 1);
 9b0:	01078513          	addi	a0,a5,16
  }
}
 9b4:	70e2                	ld	ra,56(sp)
 9b6:	7442                	ld	s0,48(sp)
 9b8:	7902                	ld	s2,32(sp)
 9ba:	69e2                	ld	s3,24(sp)
 9bc:	6121                	addi	sp,sp,64
 9be:	8082                	ret
 9c0:	74a2                	ld	s1,40(sp)
 9c2:	6a42                	ld	s4,16(sp)
 9c4:	6aa2                	ld	s5,8(sp)
 9c6:	6b02                	ld	s6,0(sp)
 9c8:	b7f5                	j	9b4 <malloc+0xdc>
