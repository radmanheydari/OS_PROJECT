#include "kernel/types.h"
#include "kernel/param.h"
#include "user/user.h"

#define NCHILDREN 3

int
main(void)
{
  printf("Starting MLFQ test...\n");

  for (int i = 0; i < NCHILDREN; i++) {
    int pid = fork();

    if (pid < 0) {
      printf("fork failed\n");
      exit(1);
    }

    if (pid == 0) {
      printf("Child %d started. PID=%d\n", i, getpid());

      volatile int x = 0;

      for (int j = 0; j < 1000000; j++)
        x += j;

      printf("Child %d finished. PID=%d\n", i, getpid());

      exit(0);
    }
  }

  for (int i = 0; i < NCHILDREN; i++)
    wait(0);

  printf("All children finished.\n");

  exit(0);
}