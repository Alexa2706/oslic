#pragma once
#include "../lib/hw.h"

class ThreadContext;
typedef ThreadContext* thread_t;

class KSemaphore;
typedef KSemaphore* sem_t;

typedef unsigned long time_t;

void* mem_alloc (size_t size);
int mem_free (void*);

int thread_create (thread_t* handle, void(*start_routine)(void*), void* arg);
int thread_exit ();
void thread_dispatch ();

int sem_open (sem_t* handle, unsigned init);
int sem_close (sem_t handle);
int sem_wait (sem_t id);
int sem_signal (sem_t id);
int sem_wait_n (sem_t id, unsigned n);
int sem_signal_n (sem_t id, unsigned n);

int time_sleep (time_t);

char getc ();
void putc (char);

