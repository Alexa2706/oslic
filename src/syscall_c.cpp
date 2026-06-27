#include "../h/syscall_c.h"

static uint64 syscall(uint64 code, uint64 arg1 = 0, uint64 arg2 = 0, uint64 arg3 = 0, uint64 arg4 = 0) {
    register uint64 a0 asm("a0") = code;
    register uint64 a1 asm("a1") = arg1;
    register uint64 a2 asm("a2") = arg2;
    register uint64 a3 asm("a3") = arg3;
    register uint64 a4 asm("a4") = arg4;
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4) : "memory");
    return a0;
}

void* mem_alloc(size_t size) {
    size_t blocks = (size + MEM_BLOCK_SIZE - 1) / MEM_BLOCK_SIZE;
    return (void*)syscall(0x01, blocks);
}

int mem_free(void* ptr) {
    return (int)syscall(0x02, (uint64)ptr);
}

int thread_create(thread_t* handle, void(*start_routine)(void*), void* arg) {
    void* stackMem = mem_alloc(DEFAULT_STACK_SIZE);
    if (!stackMem)
        return -1;
    void* stackTop = (char*)stackMem + DEFAULT_STACK_SIZE;
    return (int)syscall(0x11, (uint64)handle, (uint64)start_routine, (uint64)arg, (uint64)stackTop);
}

int thread_exit() {
    return (int)syscall(0x12);
}

void thread_dispatch() {
    syscall(0x13);
}

int sem_open(sem_t* handle, unsigned init) {
    return (int)syscall(0x21, (uint64)handle, (uint64)init);
}

int sem_close(sem_t handle) {
    return (int)syscall(0x22, (uint64)handle);
}

int sem_wait(sem_t id) {
    return (int)syscall(0x23, (uint64)id);
}

int sem_signal(sem_t id) {
    return (int)syscall(0x24, (uint64)id);
}

int sem_wait_n(sem_t id, unsigned n) {
    return (int)syscall(0x25, (uint64)id, (uint64)n);
}

int sem_signal_n(sem_t id, unsigned n) {
    return (int)syscall(0x26, (uint64)id, (uint64)n);
}

int time_sleep(time_t t) {
    return (int)syscall(0x31, (uint64)t);
}

extern sem_t inputConsoleSem;

char getc() {
    sem_wait(inputConsoleSem);
    return (char)syscall(0x41);
}

void putc(char c) {
    syscall(0x42, (uint64)c);
}

