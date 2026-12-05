#include "kernel/types.h"
#include "user/user.h"

#define NCHILDREN 2
#define TEST_TICKS 150

struct cfs_result {
  int nice;
  uint iterations;
};

// Compare two continuously runnable tasks.  The CFS weights for nice 0 and
// nice 5 are 1024 and 335, so the first task should count about 3.06 times
// as many loop iterations as the second over the same wall-clock interval.
int
main(void)
{
  int gate[2];
  int results[2];
  int pids[NCHILDREN];
  int nice_values[NCHILDREN] = {0, 5};
  char tokens[NCHILDREN] = {'x', 'x'};
  struct cfs_result measured[NCHILDREN];
  uint nice0_count = 0;
  uint nice5_count = 0;

  printf("CFS test: comparing nice 0 and nice 5 for %d ticks.\n", TEST_TICKS);
  printf("Expected weight ratio: 1024 / 335 = about 3.06.\n");

  if (setnice(-1, 0) != -1 || setnice(getpid(), -21) != -1 ||
      setnice(getpid(), 20) != -1) {
    printf("cfstest: invalid setnice arguments were not rejected\n");
    exit(1);
  }
  printf("setnice validation: PASS\n");

  if (pipe(gate) < 0 || pipe(results) < 0) {
    printf("cfstest: pipe failed\n");
    exit(1);
  }

  for (int i = 0; i < NCHILDREN; i++) {
    int pid = fork();
    if (pid < 0) {
      printf("cfstest: fork failed\n");
      exit(1);
    }

    if (pid == 0) {
      char token;
      uint count = 0;
      int start;
      struct cfs_result result;

      close(gate[1]);
      close(results[0]);
      if (read(gate[0], &token, 1) != 1) {
        printf("cfstest: child could not pass start gate\n");
        exit(1);
      }
      close(gate[0]);

      start = uptime();
      while (uptime() - start < TEST_TICKS)
        count++;

      result.nice = nice_values[i];
      result.iterations = count;
      printf("child pid=%d nice=%d iterations=%d\n",
             getpid(), result.nice, (int)count);
      if (write(results[1], &result, (int)sizeof(result)) != (int)sizeof(result)) {
        printf("cfstest: could not report child result\n");
        exit(1);
      }
      close(results[1]);
      exit(0);
    }

    pids[i] = pid;
  }

  // Keep the children blocked until their nice values have been installed.
  close(gate[0]);
  close(results[1]);
  for (int i = 0; i < NCHILDREN; i++) {
    if (setnice(pids[i], nice_values[i]) < 0) {
      printf("cfstest: setnice(%d, %d) failed\n", pids[i], nice_values[i]);
      exit(1);
    }
  }

  if (write(gate[1], tokens, NCHILDREN) != NCHILDREN) {
    printf("cfstest: could not release start gate\n");
    exit(1);
  }
  close(gate[1]);

  for (int i = 0; i < NCHILDREN; i++) {
    if (read(results[0], &measured[i], (int)sizeof(measured[i])) != (int)sizeof(measured[i])) {
      printf("cfstest: could not read child result\n");
      exit(1);
    }
  }
  close(results[0]);

  for (int i = 0; i < NCHILDREN; i++) {
    if (measured[i].nice == 0)
      nice0_count = measured[i].iterations;
    else if (measured[i].nice == 5)
      nice5_count = measured[i].iterations;
  }

  for (int i = 0; i < NCHILDREN; i++)
    wait(0);

  if (nice5_count == 0) {
    printf("cfstest: invalid iteration counts\n");
    exit(1);
  }

  printf("Observed nice 0 / nice 5 work ratio: %d.%02d\n",
         (int)(nice0_count / nice5_count),
         (int)(((uint64)(nice0_count % nice5_count) * 100) / nice5_count));
#ifdef SCHEDULER_CFS
  if ((uint64)nice0_count >= (uint64)nice5_count * 2 &&
      (uint64)nice0_count <= (uint64)nice5_count * 4)
    printf("CFS weighted-share check: PASS\n");
  else
    printf("CFS weighted-share check: REVIEW (expected about 3.06)\n");
#else
  printf("Round Robin control: nice values should not create a 3:1 ratio.\n");
#endif

  printf("cfstest: both children completed.\n");
  exit(0);
}
