#include "kernel/types.h"
#include "kernel/param.h"
#include "kernel/pinfo.h"
#include "user/user.h"

#define QUEUE_MID 2
#define RUNNABLE_STATE 3
#define AGING_TEST_TICKS 850
#define SHORT_JOB_TICKS 15
#define LONG_JOB_TICKS 35
#define CHILDREN 3

// Keep the snapshot in global storage: NPROC * sizeof(struct pinfo) is too
// large for xv6's one-page user stack.
static struct pinfo snapshot[NPROC];

static int
check_initial_queues(void)
{
  int n = getprocs(snapshot, NPROC);
  int own_queue = -1;
  int shell_queue = -1;
  int self = getpid();

  if (n < 0)
    return -1;

  for (int i = 0; i < n; i++) {
    if (snapshot[i].pid == self)
      own_queue = snapshot[i].queue_level;
    if (strcmp(snapshot[i].name, "sh") == 0)
      shell_queue = snapshot[i].queue_level;
  }

  printf("START: mlfqtest queue=%d; shell queue=%d (expected 3 and 1).\n",
         own_queue, shell_queue);
  return own_queue == 3 && shell_queue == 1;
}

static int
check_children_start_in_queue3(const int *pids)
{
  int n = getprocs(snapshot, NPROC);
  int found = 0;

  if (n < 0)
    return -1;

  for (int child = 0; child < CHILDREN; child++) {
    int queue = -1;
    for (int i = 0; i < n; i++) {
      if (snapshot[i].pid == pids[child]) {
        queue = snapshot[i].queue_level;
        break;
      }
    }
    printf("START: child PID %d queue=%d (expected 3)\n",
           pids[child], queue);
    if (queue != 3)
      return 0;
    found++;
  }

  return found == CHILDREN;
}

static void
run_for_ticks(uint duration)
{
  uint start = (uint)uptime();
  while ((uint)uptime() - start < duration) {
    // Intentionally keep the process runnable and consuming CPU ticks.
  }
}

// Called by the first FCFS child while it is still running.  Its two younger
// siblings should have waited in Queue 3 long enough to be promoted to Queue 2.
static int
count_promoted_siblings(void)
{
  int n = getprocs(snapshot, NPROC);
  int self = getpid();
  int parent_pid = -1;
  int promoted = 0;

  if (n < 0)
    return -1;

  for (int i = 0; i < n; i++) {
    if (snapshot[i].pid == self) {
      parent_pid = snapshot[i].ppid;
      break;
    }
  }

  if (parent_pid < 0)
    return -1;

  for (int i = 0; i < n; i++) {
    if (snapshot[i].pid != self &&
        snapshot[i].ppid == parent_pid &&
        snapshot[i].state == RUNNABLE_STATE &&
        snapshot[i].queue_level == QUEUE_MID) {
      printf("AGING: PID %d promoted to Queue 2 (wait=%d, burst=%d, conf=%d)\n",
             snapshot[i].pid, snapshot[i].waiting_time,
             snapshot[i].burst_time, snapshot[i].confidence);
      promoted++;
    }
  }

  return promoted;
}

int
main(void)
{
  int pids[CHILDREN];
  int failed = 0;

  printf("MLFQ test: run with CPUS=1 for deterministic aging/SJF checks.\n");
  if (check_initial_queues() != 1) {
    printf("START: FAIL (expected mlfqtest in Queue 3 and shell in Queue 1).\n");
    failed = 1;
  }
  printf("Creating three children; all new children should start in Queue 3.\n");

  for (int i = 0; i < CHILDREN; i++) {
    int pid = fork();

    if (pid < 0) {
      printf("MLFQ test: fork failed\n");
      exit(1);
    }

    if (pid == 0) {
      if (i == 0) {
        // This is the oldest Queue 3 process.  Queue 3 is non-preemptive, so
        // it holds the CPU while its younger siblings accumulate wait time.
        printf("FCFS: blocker PID %d started first in Queue 3.\n", getpid());
        run_for_ticks(AGING_TEST_TICKS);

        int promoted = count_promoted_siblings();
        if (promoted < 0) {
          printf("AGING: getprocs inspection failed.\n");
          exit(1);
        }
        printf("AGING: observed %d sibling(s) promoted to Queue 2.\n", promoted);
        if (promoted < 2) {
          printf("AGING: FAIL (expected both waiting siblings in Queue 2).\n");
          exit(1);
        }
        printf("AGING: PASS\n");
        exit(0);
      } else if (i == 1) {
        // The parent configures this process with the smaller Burst Time.
        printf("SJF: SHORT job PID %d selected (Burst Time=2).\n", getpid());
        run_for_ticks(SHORT_JOB_TICKS);
        printf("SJF: SHORT job PID %d finished.\n", getpid());
        exit(0);
      } else {
        // The parent configures this process with the larger Burst Time.
        printf("SJF: LONG job PID %d selected (Burst Time=12).\n", getpid());
        run_for_ticks(LONG_JOB_TICKS);
        printf("SJF: LONG job PID %d finished.\n", getpid());
        exit(0);
      }
    }

    pids[i] = pid;

    // Set different SJF estimates before the parent sleeps.  The syscall
    // permits a parent to configure its own child and validates the values.
    if (i == 1 && setmlfq(pid, 2, 100) < 0) {
      printf("MLFQ test: could not configure short child PID %d\n", pid);
      failed = 1;
    } else if (i == 2 && setmlfq(pid, 12, 100) < 0) {
      printf("MLFQ test: could not configure long child PID %d\n", pid);
      failed = 1;
    }
  }

  printf("Created PIDs: %d %d %d\n", pids[0], pids[1], pids[2]);
  if (check_children_start_in_queue3(pids) != 1) {
    printf("START: FAIL (a new child did not start in Queue 3).\n");
    failed = 1;
  }
  printf("SJF estimates: PID %d -> 2/100; PID %d -> 12/100.\n",
         pids[1], pids[2]);
  printf("Waiting for children...\n");

  for (int i = 0; i < CHILDREN; i++) {
    int status = -1;
    int pid = wait(&status);
    if (pid < 0 || status != 0) {
      printf("MLFQ test: child failure (waited PID=%d status=%d)\n", pid, status);
      failed = 1;
    }
  }

  // Also verify argument validation for the helper syscall.
  if (setmlfq(getpid(), 0, 50) != -1 ||
      setmlfq(getpid(), 2, 101) != -1) {
    printf("MLFQ test: invalid setmlfq arguments were not rejected.\n");
    failed = 1;
  }

  if (failed) {
    printf("MLFQ test: FAILED\n");
    exit(1);
  }

  printf("MLFQ test: PASS\n");
  exit(0);
}
