#ifndef PINFO_H
#define PINFO_H

struct pinfo {
  int pid;
  int ppid;
  int state;      // همان مقدار enum procstate در هسته
  uint64 sz;
  char name[16];
};

#endif