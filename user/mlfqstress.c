#include "kernel/types.h"
#include "user/user.h"

#define CHILDREN 6
#define RUN_TICKS 30

static void
run_for_ticks(uint duration)
{
  uint start = (uint)uptime();
  while ((uint)uptime() - start < duration) {
    // Intentionally consume CPU time; timer interrupts must remain safe.
  }
}

int
main(void)
{
  printf("MLFQ multi-CPU stress test: creating %d workers.\n", CHILDREN);

  for (int i = 0; i < CHILDREN; i++) {
    int pid = fork();
    if (pid < 0) {
      printf("mlfqstress: fork failed\n");
      exit(1);
    }

    if (pid == 0) {
      int burst = 1 + (i * 3);
      if (setmlfq(getpid(), burst, 100) < 0) {
        printf("mlfqstress: setmlfq failed for PID %d\n", getpid());
        exit(1);
      }
      printf("worker %d (PID %d, burst=%d) started\n", i, getpid(), burst);
      run_for_ticks(RUN_TICKS + (uint)i * 5);
      printf("worker %d (PID %d) finished\n", i, getpid());
      exit(0);
    }
  }

  for (int i = 0; i < CHILDREN; i++) {
    int status = -1;
    if (wait(&status) < 0 || status != 0) {
      printf("mlfqstress: worker failed (status=%d)\n", status);
      exit(1);
    }
  }

  printf("MLFQ multi-CPU stress test: PASS\n");
  exit(0);
}
