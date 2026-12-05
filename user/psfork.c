#include "kernel/types.h"
#include "kernel/pinfo.h"
#include "user/user.h"

#define NKIDS 3

static struct pinfo list[64];

int
main(void)
{
  int i, n;

  for (i = 0; i < NKIDS; i++) {
    if (fork() == 0) {
      pause(50 * (i + 1)); // children sleep for different times
      exit(0);
    }
  }
  pause(5); // let the children start

  n = getprocs(list, 64);
  printf("max=64    -> %d\n", n);
  for (i = 0; i < n; i++)
    printf("  pid=%d ppid=%d state=%d name=%s\n",
           list[i].pid, list[i].ppid, list[i].state, list[i].name);

  printf("max=2     -> %d (expect 2)\n", getprocs(list, 2));
  printf("max=-1    -> %d (expect -1)\n", getprocs(list, -1));
  printf("bad ptr   -> %d (expect -1)\n", getprocs((struct pinfo *)0x80000000, 8));

  for (i = 0; i < NKIDS; i++)
    wait(0);
  exit(0);
}