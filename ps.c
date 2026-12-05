#include "kernel/types.h"
#include "kernel/param.h"
#include "kernel/pinfo.h"
#include "user/user.h"

static char *states[] = {
  "UNUSED", "USED", "SLEEPING", "RUNNABLE", "RUNNING", "ZOMBIE"
};

static struct pinfo list[NPROC];

int
main(void)
{
  int n, i;

  n = getprocs(list, NPROC);

  if (n < 0) {
    fprintf(2, "ps: getprocs failed\n");
    exit(1);
  }

  printf("PID\tPPID\tSTATE\t\tQUEUE\tWAIT\tBURST\tCONF\tNICE\tWEIGHT\tSIZE\tNAME\n");

  for (i = 0; i < n; i++) {
    char *s = (list[i].state >= 0 && list[i].state < 6)
                ? states[list[i].state] : "???";

    printf("%d\t%d\t%s\t\t%d\t%d\t%d\t%d\t%d\t%d\t%ld\t%s\n",
           list[i].pid,
           list[i].ppid,
           s,
           list[i].queue_level,
           list[i].waiting_time,
           list[i].burst_time,
           list[i].confidence,
           list[i].nice,
           list[i].weight,
           list[i].sz,
           list[i].name);
  }

  exit(0);
}