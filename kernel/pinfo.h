#ifndef PINFO_H
#define PINFO_H

struct pinfo {
  int pid;
  int ppid;
  int state;
  uint64 sz;
  char name[16];

  int queue_level;
  uint waiting_time;
  int burst_time;
  int confidence;

  int nice;
  int weight;
};

#endif