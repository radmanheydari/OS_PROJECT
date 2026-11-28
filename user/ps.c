#include "kernel/types.h"
#include "kernel/param.h"
#include "kernel/pinfo.h"
#include "user/user.h"

static char *states[] = {
  "UNUSED", "USED", "SLEEPING", "RUNNABLE", "RUNNING", "ZOMBIE"
};

static struct pinfo list[NPROC]; // global: avoids a big user stack frame

int
main(void)
{
  int n, i;

  n = getprocs(list, NPROC);
  if (n < 0) {
    fprintf(2, "ps: getprocs failed\n");
    exit(1);
  }

  printf("PID\tPPID\tSTATE\t\tSIZE\tNAME\n");
  for (i = 0; i < n; i++) {
    char *s = (list[i].state >= 0 && list[i].state < 6)
                ? states[list[i].state] : "???";
    printf("%d\t%d\t%s\t\t%ld\t%s\n",
           list[i].pid, list[i].ppid, s, list[i].sz, list[i].name);
  }
  exit(0);
}