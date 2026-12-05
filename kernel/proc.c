#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "proc.h"
#include "pinfo.h"
#include "defs.h"

// MLFQ configuration

#define RR_QUANTUM 5
#define AGING_THRESHOLD 800

// CFS parameters from the project specification.  vruntime is stored with
// 1024 fractional units per tick to avoid truncating small weight shares.
#define CFS_TARGET_LATENCY 12
#define CFS_MIN_GRANULARITY 2
#define CFS_VRUNTIME_SCALE 1024ULL
#define NICE_MIN (-20)
#define NICE_MAX 19

static const int cfs_nice_weights[40] = {
  88761, 71755, 56483, 46273, 36291,
  29154, 23254, 18705, 14949, 11916,
  9548, 7620, 6100, 4904, 3906,
  3121, 2501, 1991, 1586, 1277,
  1024, 820, 655, 526, 423,
  335, 272, 215, 172, 137,
  110, 87, 70, 56, 45,
  36, 29, 23, 18, 15
};

static struct spinlock random_lock;

static void
random_init(void)
{
  initlock(&random_lock, "random");
}


static uint random_seed = 1;

// Linear congruential generator: X(n+1) = (a * X(n) + c) mod m,
// with a=1664525, c=1013904223, and m=2^32 (uint overflow).
// The increment is odd and a is 1 modulo 4, satisfying the full-period
// conditions for a power-of-two modulus.
uint
random_100(void)
{
  uint result;

  acquire(&random_lock);

  random_seed = 1664525U * random_seed + 1013904223U;

  result = random_seed % 100;

  release(&random_lock);

  return result;
}

struct cpu cpus[NCPU];

struct proc proc[NPROC];

// Monotonic lower bound used when a process is created or wakes up.
// This lock is never held while acquiring a process lock.
static struct spinlock cfs_min_lock;
static uint64 cfs_min_vruntime;

struct proc *initproc;

int nextpid = 1;
struct spinlock pid_lock;

extern void forkret(void);
static void freeproc(struct proc *p);
static uint64 cfs_min_vruntime_snapshot(void);
static void cfs_place_entity(struct proc *p);

extern char trampoline[]; // trampoline.S

// helps ensure that wakeups of wait()ing
// parents are not lost. helps obey the
// memory model when using p->parent.
// must be acquired before any p->lock.
struct spinlock wait_lock;

// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
  }
}

// initialize the proc table.
void
procinit(void)
{

  random_init();

  struct proc *p;

  initlock(&pid_lock, "nextpid");
  initlock(&wait_lock, "wait_lock");
  initlock(&cfs_min_lock, "cfs_min_vruntime");
  cfs_min_vruntime = 0;
  for (p = proc; p < &proc[NPROC]; p++) {
    initlock(&p->lock, "proc");
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
  }
}

// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
  int id = r_tp();
  return id;
}

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
  int id = cpuid();
  struct cpu *c = &cpus[id];
  return c;
}

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
  push_off();
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
  pop_off();
  return p;
}

int
allocpid()
{
  int pid;

  acquire(&pid_lock);
  pid = nextpid;
  nextpid = nextpid + 1;
  release(&pid_lock);

  return pid;
}

// Look in the process table for an UNUSED proc.
// If found, initialize state required to run in the kernel,
// and return with p->lock held.
// If there are no free procs, or a memory allocation fails, return 0.
static struct proc *
allocproc(void)
{
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    acquire(&p->lock);
    if (p->state == UNUSED) {
      goto found;
    } else {
      release(&p->lock);
    }
  }
  return 0;

found:
  p->pid = allocpid();
  p->state = USED;

  p->burst_time = 2;
  p->confidence = 50;
  p->queue_level = 3;
  p->queue_entry_time = 0;
  p->waiting_time = 0;
  p->quantum_ticks = 0;
  p->nice = 0;
  p->weight = 1024;
  p->vruntime = cfs_min_vruntime_snapshot();
  p->cfs_slice = CFS_MIN_GRANULARITY;
  p->cfs_slice_ticks = 0;

  // Allocate a trapframe page.
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    freeproc(p);
    release(&p->lock);
    return 0;
  }

  // An empty user page table.
  p->pagetable = proc_pagetable(p);
  if (p->pagetable == 0) {
    freeproc(p);
    release(&p->lock);
    return 0;
  }

  // Set up new context to start executing at forkret,
  // which returns to user space.
  memset(&p->context, 0, sizeof(p->context));
  p->context.ra = (uint64)forkret;
  p->context.sp = p->kstack + PGSIZE;

  return p;
}

// free a proc structure and the data hanging from it,
// including user pages.
// p->lock must be held.
static void
freeproc(struct proc *p)
{
  if (p->trapframe)
    kfree((void *)p->trapframe);
  p->trapframe = 0;
  if (p->pagetable)
    proc_freepagetable(p->pagetable, p->sz);
  p->pagetable = 0;
  p->sz = 0;
  p->pid = 0;
  p->name[0] = 0;
  p->chan = 0;
  p->killed = 0;
  p->xstate = 0;
  p->state = UNUSED;
  // Reset MLFQ scheduling information.
  p->queue_level = 3;
  p->queue_entry_time = 0;
  p->waiting_time = 0;
  p->burst_time = 2;
  p->confidence = 50;
  p->quantum_ticks = 0;
  p->nice = 0;
  p->weight = 1024;
  p->vruntime = 0;
  p->cfs_slice = CFS_MIN_GRANULARITY;
  p->cfs_slice_ticks = 0;
}

// Create a user page table for a given process, with no user memory,
// but with trampoline and trapframe pages.
pagetable_t
proc_pagetable(struct proc *p)
{
  pagetable_t pagetable;

  // An empty page table.
  pagetable = uvmcreate();
  if (pagetable == 0)
    return 0;

  // map the trampoline code (for system call return)
  // at the highest user virtual address.
  // only the supervisor uses it, on the way
  // to/from user space, so not PTE_U.
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
               PTE_R | PTE_X) < 0) {
    uvmfree(pagetable, 0);
    return 0;
  }

  // map the trapframe page just below the trampoline page, for
  // trampoline.S.
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
               PTE_R | PTE_W) < 0) {
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    uvmfree(pagetable, 0);
    return 0;
  }

  return pagetable;
}

// Free a process's page table, and free the
// physical memory it refers to.
void
proc_freepagetable(pagetable_t pagetable, uint64 sz)
{
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
  uvmfree(pagetable, sz);
}

uint
get_ticks(void)
{
  return ticks;
}

static int
cfs_weight_for_nice(int nice)
{
  if (nice < NICE_MIN || nice > NICE_MAX)
    return -1;
  return cfs_nice_weights[nice - NICE_MIN];
}

static uint64
cfs_min_vruntime_snapshot(void)
{
  uint64 value;

  acquire(&cfs_min_lock);
  value = cfs_min_vruntime;
  release(&cfs_min_lock);
  return value;
}

void
cfs_advance_min_vruntime(uint64 value)
{
  acquire(&cfs_min_lock);
  if (value > cfs_min_vruntime)
    cfs_min_vruntime = value;
  release(&cfs_min_lock);
}

// Called with p->lock held.  A newly runnable entity must not be placed
// behind the current CFS timeline after a long sleep or late fork.
static void
cfs_place_entity(struct proc *p)
{
  uint64 floor = cfs_min_vruntime_snapshot();
  if (p->vruntime < floor)
    p->vruntime = floor;
}

// Update the scheduling estimate for the calling process or one of its
// children.  wait_lock protects p->parent and must be acquired before p->lock.
int
ksetmlfq(int pid, int burst_time, int confidence)
{
  struct proc *p;
  struct proc *caller = myproc();

  if (pid <= 0 || burst_time <= 0 || confidence < 0 || confidence > 100)
    return -1;

  acquire(&wait_lock);
  for (p = proc; p < &proc[NPROC]; p++) {
    acquire(&p->lock);
    if (p->state != UNUSED && p->state != ZOMBIE && p->pid == pid &&
        (p == caller || p->parent == caller)) {
      p->burst_time = burst_time;
      p->confidence = confidence;
      release(&p->lock);
      release(&wait_lock);
      return 0;
    }
    release(&p->lock);
  }
  release(&wait_lock);
  return -1;
}

// Change the nice value and corresponding CFS weight of a live process.
// The assignment does not restrict callers to their own children, so any
// existing non-zombie PID may be updated.
int
ksetnice(int pid, int nice)
{
  struct proc *p;
  int weight = cfs_weight_for_nice(nice);

  if (pid <= 0 || weight < 0)
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    acquire(&p->lock);
    if (p->state != UNUSED && p->state != ZOMBIE && p->pid == pid) {
      p->nice = nice;
      p->weight = weight;
      p->cfs_slice = CFS_MIN_GRANULARITY;
      p->cfs_slice_ticks = 0;
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
  }
  return -1;
}

void
mlfq_age_processes(void)
{
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    acquire(&p->lock);

    if (p->state == RUNNABLE) {
      p->waiting_time++;

      if (p->waiting_time >= AGING_THRESHOLD) {

        if (p->queue_level == QUEUE_LOW) {
          p->queue_level = QUEUE_MID;
        }
        else if (p->queue_level == QUEUE_MID) {
          p->queue_level = QUEUE_HIGH;
        }

        p->waiting_time = 0;
        p->queue_entry_time = get_ticks();
      }
    }

    release(&p->lock);
  }
}

int
mlfq_timer_should_yield(void)
{
  struct proc *p = myproc();
  int should_yield = 1;

  if (p == 0)
    return 1;

  acquire(&p->lock);

  if (p->queue_level == QUEUE_HIGH) {
    p->quantum_ticks++;

    if (p->quantum_ticks < RR_QUANTUM)
      should_yield = 0;
  }
  else if (p->queue_level == QUEUE_LOW) {
    // Queue 3 is non-preemptive.
    should_yield = 0;
  }

  release(&p->lock);

  return should_yield;
}

// Account one timer tick using the CFS virtual-runtime formula:
// vruntime += delta_t * 1024 / weight.  The fixed-point scale keeps
// fractional progress for high-weight (negative nice) processes.
int
cfs_timer_should_yield(void)
{
  struct proc *p = myproc();
  int should_yield = 0;

  if (p == 0)
    return 0;

  acquire(&p->lock);
  if (p->state == RUNNING) {
    uint64 increment = (1024ULL * CFS_VRUNTIME_SCALE +
                        (uint64)p->weight / 2) / (uint64)p->weight;
    p->vruntime += increment;
    p->cfs_slice_ticks++;
    if (p->cfs_slice_ticks >= p->cfs_slice)
      should_yield = 1;
  }
  release(&p->lock);

  return should_yield;
}

// Set up first user process.
void
userinit(void)
{
  struct proc *p;

  p = allocproc();
  initproc = p;

  p->cwd = namei("/");

  p->queue_level = 1;
  p->queue_entry_time = get_ticks();
  p->waiting_time = 0;
  p->quantum_ticks = 0;

  p->state = RUNNABLE;

  release(&p->lock);
}

// Grow or shrink user memory by n bytes.
// Return 0 on success, -1 on failure.
int
growproc(int n)
{
  uint64 sz;
  struct proc *p = myproc();

  sz = p->sz;
  if (n > 0) {
    if (sz + n > TRAPFRAME) {
      return -1;
    }
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
      return -1;
    }
  } else if (n < 0) {
    sz = uvmdealloc(p->pagetable, sz, sz + n);
  }
  p->sz = sz;
  return 0;
}

// Create a new process, copying the parent.
// Sets up child kernel stack to return as if from fork() system call.
int
kfork(void)
{
  int i, pid;
  int child_nice, child_weight;
  uint64 child_vruntime;
  struct proc *np;
  struct proc *p = myproc();

  // Allocate process.
  if ((np = allocproc()) == 0) {
    return -1;
  }

  // Copy user memory from parent to child.
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    freeproc(np);
    release(&np->lock);
    return -1;
  }
  np->sz = p->sz;

  // copy saved user registers.
  *(np->trapframe) = *(p->trapframe);

  // Cause fork to return 0 in the child.
  np->trapframe->a0 = 0;

  // increment reference counts on open file descriptors.
  for (i = 0; i < NOFILE; i++)
    if (p->ofile[i])
      np->ofile[i] = filedup(p->ofile[i]);
  np->cwd = idup(p->cwd);

  pid = np->pid;

  // Like Unix process priority, nice is inherited by forked children.
  acquire(&p->lock);
  child_nice = p->nice;
  child_weight = p->weight;
  child_vruntime = p->vruntime;
  release(&p->lock);

  release(&np->lock);

  acquire(&wait_lock);
  np->parent = p;
  release(&wait_lock);

  acquire(&np->lock);

  // Finish all child metadata initialization while the child is locked,
  // before making it visible to the scheduler as RUNNABLE.
  safestrcpy(np->name, p->name, sizeof(p->name));
  np->queue_level = 3;
  np->queue_entry_time = get_ticks();
  np->waiting_time = 0;
  np->quantum_ticks = 0;
  np->nice = child_nice;
  np->weight = child_weight;
  np->vruntime = child_vruntime;
  cfs_place_entity(np);
  np->cfs_slice = CFS_MIN_GRANULARITY;
  np->cfs_slice_ticks = 0;

  np->state = RUNNABLE;

  release(&np->lock);

  return pid;
}

// Pass p's abandoned children to init.
// Caller must hold wait_lock.
void
reparent(struct proc *p)
{
  struct proc *pp;

  for (pp = proc; pp < &proc[NPROC]; pp++) {
    if (pp->parent == p) {
      pp->parent = initproc;
      wakeup(initproc);
    }
  }
}

// Exit the current process.  Does not return.
// An exited process remains in the zombie state
// until its parent calls wait().
void
kexit(int status)
{
  struct proc *p = myproc();

  if (p == initproc)
    panic("init exiting");

  // Close all open files.
  for (int fd = 0; fd < NOFILE; fd++) {
    if (p->ofile[fd]) {
      struct file *f = p->ofile[fd];
      fileclose(f);
      p->ofile[fd] = 0;
    }
  }

  begin_op();
  iput(p->cwd);
  end_op();
  p->cwd = 0;

  acquire(&wait_lock);

  // Give any children to init.
  reparent(p);

  // Parent might be sleeping in wait().
  wakeup(p->parent);

  acquire(&p->lock);

  p->xstate = status;
  p->state = ZOMBIE;

  release(&wait_lock);

  // Jump into the scheduler, never to return.
  sched();
  panic("zombie exit");
}

// Wait for a child process to exit and return its pid.
// Return -1 if this process has no children.
int
kwait(uint64 addr)
{
  struct proc *pp;
  int havekids, pid;
  struct proc *p = myproc();

  acquire(&wait_lock);

  for (;;) {
    // Scan through table looking for exited children.
    havekids = 0;
    for (pp = proc; pp < &proc[NPROC]; pp++) {
      if (pp->parent == p) {
        // make sure the child isn't still in exit() or swtch().
        acquire(&pp->lock);

        havekids = 1;
        if (pp->state == ZOMBIE) {
          // Found one.
          pid = pp->pid;
          if (addr != 0 &&
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
                      sizeof(pp->xstate)) < 0) {
            release(&pp->lock);
            release(&wait_lock);
            return -1;
          }
          pp->parent = 0;
          freeproc(pp);
          release(&pp->lock);
          release(&wait_lock);
          return pid;
        }
        release(&pp->lock);
      }
    }

    // No point waiting if we don't have any children.
    if (!havekids || killed(p)) {
      release(&wait_lock);
      return -1;
    }

    // Wait for a child to exit.
    sleep_prepare(p); //DOC: wait-sleep
    release(&wait_lock);
    sleep();
    acquire(&wait_lock);
  }
}

// Per-CPU process scheduler.
// Each CPU calls scheduler() after setting itself up.
// Scheduler never returns.  It loops, doing:
//  - choose a process to run.
//  - swtch to start running that process.
//  - eventually that process transfers control
//    via swtch back to the scheduler.
void
scheduler(void)
{
  #ifdef SCHEDULER_MLFQ
  struct proc *p;
  struct cpu *c = mycpu();

  // Remember the last process selected from Queue 1.
  static int rr_last[NCPU];

  c->proc = 0;

  for (;;) {
    intr_on();
    intr_off();

    int highest_queue = QUEUE_LOW + 1;
    struct proc *selected = 0;

    // Pass 1: Find the highest-priority nonempty queue.
    for (p = proc; p < &proc[NPROC]; p++) {
      acquire(&p->lock);

      if (p->state == RUNNABLE &&
          p->queue_level < highest_queue) {
        highest_queue = p->queue_level;
      }

      release(&p->lock);
    }

    // Pass 2: Select exactly one process.
    if (highest_queue <= QUEUE_LOW) {

      if (highest_queue == QUEUE_HIGH) {
        // Queue 1: Round Robin.
        // Start searching after the previously selected process.
        for (int offset = 1; offset <= NPROC; offset++) {
          int i = (rr_last[cpuid()] + offset + NPROC) % NPROC;
          p = &proc[i];

          acquire(&p->lock);

          if (p->state == RUNNABLE &&
              p->queue_level == QUEUE_HIGH) {
            selected = p;
            rr_last[cpuid()] = i;
            break;
          }

          release(&p->lock);
        }
      } else if (highest_queue == QUEUE_MID) {
      // Queue 2: Approximate SJF.

      struct proc *candidates[NPROC];
      int bursts[NPROC];
      int n = 0;

      // Collect all RUNNABLE processes in Queue 2.
      for (p = proc; p < &proc[NPROC]; p++) {
        acquire(&p->lock);

        if (p->state == RUNNABLE &&
            p->queue_level == QUEUE_MID) {
          candidates[n] = p;
          bursts[n] = p->burst_time;
          n++;
        }

        release(&p->lock);
      }

      // Sort candidates by increasing burst_time.
      for (int i = 1; i < n; i++) {
        struct proc *temp_proc = candidates[i];
        int temp_burst = bursts[i];

        int j = i - 1;

        while (j >= 0 && bursts[j] > temp_burst) {
          candidates[j + 1] = candidates[j];
          bursts[j + 1] = bursts[j];
          j--;
        }

        candidates[j + 1] = temp_proc;
        bursts[j + 1] = temp_burst;
      }

      // Check candidates in sorted order.
      for (int i = 0; i < n; i++) {
        p = candidates[i];

        acquire(&p->lock);

        if (p->state != RUNNABLE ||
            p->queue_level != QUEUE_MID) {
          release(&p->lock);
          continue;
        }

        // The last candidate is selected automatically.
        if (i == n - 1 || random_100() <= p->confidence) {
          selected = p;
          break;  // Keep selected process lock acquired.
        }

        release(&p->lock);
      }
      } else if (highest_queue == QUEUE_LOW) {
        // Queue 3: FCFS.
        uint earliest_time = 0;
        int found = 0;

        for (p = proc; p < &proc[NPROC]; p++) {
          acquire(&p->lock);

          if (p->state == RUNNABLE &&
              p->queue_level == QUEUE_LOW) {

            if (!found || p->queue_entry_time < earliest_time) {
              if (selected != 0)
                release(&selected->lock);

              selected = p;
              earliest_time = p->queue_entry_time;
              found = 1;
              continue;
            }
          }

          release(&p->lock);
        }
      }
    }

    // Run only the selected process.
    if (selected != 0) {
      p = selected;

      p->waiting_time = 0;

      if (p->queue_level == QUEUE_HIGH)
        p->quantum_ticks = 0;

      p->state = RUNNING;
      c->proc = p;

      swtch(&c->context, &p->context);

      mycpu()->intena = 0;
      c->proc = 0;

      release(&p->lock);
    } else {
      asm volatile("wfi");
    }
  }
  #elif defined(SCHEDULER_CFS)
  struct proc *p;
  struct cpu *c = mycpu();

  c->proc = 0;
  for (;;) {
    intr_on();
    intr_off();

    struct proc *selected = 0;
    uint64 min_vruntime = ~0ULL;
    uint64 best_vruntime = ~0ULL;
    uint64 total_weight = 0;

    // Consider both runnable and currently running entities when computing
    // the scheduling period's total weight.  Select the runnable process
    // with the smallest vruntime; break ties by lower PID.
    for (p = proc; p < &proc[NPROC]; p++) {
      acquire(&p->lock);
      if (p->state == RUNNABLE || p->state == RUNNING) {
        if (p->weight > 0)
          total_weight += (uint64)p->weight;
        if (p->vruntime < min_vruntime)
          min_vruntime = p->vruntime;
        if (p->state == RUNNABLE &&
            (selected == 0 || p->vruntime < best_vruntime ||
             (p->vruntime == best_vruntime && p->pid < selected->pid))) {
          selected = p;
          best_vruntime = p->vruntime;
        }
      }
      release(&p->lock);
    }

    if (min_vruntime != ~0ULL)
      cfs_advance_min_vruntime(min_vruntime);

    if (selected != 0) {
      acquire(&selected->lock);
      if (selected->state == RUNNABLE) {
        uint64 slice;
        if (total_weight == 0)
          total_weight = (uint64)selected->weight;
        slice = ((uint64)CFS_TARGET_LATENCY *
                 (uint64)selected->weight + total_weight / 2) /
                total_weight;
        if (slice < CFS_MIN_GRANULARITY)
          slice = CFS_MIN_GRANULARITY;

        selected->cfs_slice = (int)slice;
        selected->cfs_slice_ticks = 0;
        selected->state = RUNNING;
        c->proc = selected;

        swtch(&c->context, &selected->context);

        c->proc = 0;
      }
      release(&selected->lock);
    } else {
      asm volatile("wfi");
    }
  }
  #else

    // Default Round Robin scheduler.
    struct proc *p;
    struct cpu *c = mycpu();

    c->proc = 0;

    for (;;) {
      intr_on();
      intr_off();

      int found = 0;

      for (p = proc; p < &proc[NPROC]; p++) {
        acquire(&p->lock);

        if (p->state == RUNNABLE) {
          p->state = RUNNING;
          c->proc = p;

          swtch(&c->context, &p->context);

          c->proc = 0;
          found = 1;
        }

        release(&p->lock);
      }

      if (!found)
        asm volatile("wfi");
    }

  #endif
}

// Switch to scheduler.  Must hold only p->lock
// and have changed proc->state. Saves and restores
// intena because intena is a property of this
// kernel thread, not this CPU. It should
// be proc->intena and proc->noff, but that would
// break in the few places where a lock is held but
// there's no process.
void
sched(void)
{
  int intena;
  struct proc *p = myproc();

  if (!holding(&p->lock))
    panic("sched p->lock");
  if (mycpu()->noff != 1)
    panic("sched locks");
  if (p->state == RUNNING)
    panic("sched RUNNING");
  if (intr_get())
    panic("sched interruptible");

  intena = mycpu()->intena;
  swtch(&p->context, &mycpu()->context);
  mycpu()->intena = intena;
}

// Give up the CPU for one scheduling round.
void
yield(void)
{
  struct proc *p = myproc();

  acquire(&p->lock);

  p->waiting_time = 0;
  p->queue_entry_time = get_ticks();

  p->state = RUNNABLE;

  sched();

  release(&p->lock);
}

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();

  // Still holding p->lock from scheduler.
  release(&p->lock);

  if (first) {
    first = 0;

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    if (p->trapframe->a0 == -1) {
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
  uint64 satp = MAKE_SATP(p->pagetable);
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
  ((void (*)(uint64))trampoline_userret)(satp);
}

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
  struct proc *p = myproc();

  acquire(&p->lock);
  if (chan == 0)
    panic("sleep_prepare: zero chan");
  p->chan = chan;
  release(&p->lock);
}

// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
  struct proc *p = myproc();

  acquire(&p->lock);
  if (p->chan != 0) {
    p->state = SLEEPING;
    sched();
  }
  release(&p->lock);
}

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    acquire(&p->lock);
    if (p->chan == chan) {
      // If the process is waiting for wakeups on this channel,
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
        cfs_place_entity(p);
        p->state = RUNNABLE;

        p->queue_entry_time = get_ticks();
        p->waiting_time = 0;
        p->quantum_ticks = 0;
      }
    }
    release(&p->lock);
  }
}

// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    acquire(&p->lock);
    if (p->pid == pid) {
      p->killed = 1;
      if (p->state == SLEEPING) {
          cfs_place_entity(p);
          p->state = RUNNABLE;

          p->queue_entry_time = get_ticks();
          p->waiting_time = 0;
          p->quantum_ticks = 0;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
  }
  return -1;
}

void
setkilled(struct proc *p)
{
  acquire(&p->lock);
  p->killed = 1;
  release(&p->lock);
}

int
killed(struct proc *p)
{
  int k;

  acquire(&p->lock);
  k = p->killed;
  release(&p->lock);
  return k;
}

// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
  struct proc *p = myproc();
  if (user_dst) {
    return copyout(p->pagetable, p->sz, dst, src, len);
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}

// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
  struct proc *p = myproc();
  if (user_src) {
    return copyin(p->pagetable, p->sz, dst, src, len);
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}

// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
  static char *states[] = {
    // clang-format off
    [UNUSED]    = "unused",
    [USED]      = "used",
    [SLEEPING]  = "sleep ",
    [RUNNABLE]  = "runble",
    [RUNNING]   = "run   ",
    [ZOMBIE]    = "zombie"
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
  for (p = proc; p < &proc[NPROC]; p++) {
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
      state = states[p->state];
    else
      state = "???";
    #ifdef SCHEDULER_CFS
      printk("%d %s %s nice=%d weight=%d vruntime=%ld",
             p->pid, state, p->name, p->nice, p->weight, p->vruntime);
    #else
      printk("%d %s %s", p->pid, state, p->name);
    #endif
    printk("\n");
  }
}


// Copy info about up to max in-use processes to the user array at uaddr.
// Returns the number of entries written, or -1 on error.
int
kgetprocs(uint64 uaddr, int max)
{
  struct proc *p, *cp = myproc();
  struct pinfo *tmp;
  int n = 0;

  if (max <= 0 || uaddr == 0)
    return -1;

  // A page-sized buffer: NPROC * sizeof(struct pinfo) is too big for
  // the small kernel stack, so take a page from the allocator.
  tmp = kalloc();
  if (tmp == 0)
    return -1;

  acquire(&wait_lock); // protects p->parent; taken before p->lock, like kwait
  for (p = proc; p < &proc[NPROC] && n < max; p++) {
    acquire(&p->lock);
    if (p->state != UNUSED) {
      tmp[n].pid = p->pid;
      tmp[n].ppid = p->parent ? p->parent->pid : 0; // init has no parent
      tmp[n].state = p->state;
      tmp[n].sz = p->sz;
      safestrcpy(tmp[n].name, p->name, sizeof(tmp[n].name));
      tmp[n].queue_level = p->queue_level;
      tmp[n].waiting_time = p->waiting_time;
      tmp[n].burst_time = p->burst_time;
      tmp[n].confidence = p->confidence;
      tmp[n].nice = p->nice;
      tmp[n].weight = p->weight;
      n++;
    }
    release(&p->lock);
  }
  release(&wait_lock);

  // copyout may block, so do it with no locks held.
  if (n > 0 && copyout(cp->pagetable, cp->sz, uaddr, (char *)tmp,
                       n * sizeof(struct pinfo)) < 0)
    n = -1;

  kfree(tmp);
  return n;
}
