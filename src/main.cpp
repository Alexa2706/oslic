#include "../lib/hw.h"
#include "../h/MemoryAllocator.hpp"
#include "../h/ThreadContext.hpp"
#include "../h/KConsole.hpp"
#include "../h/syscall_c.h"

extern "C" void trap();
extern void userMain();

void userMainWrapper(void* arg) {
    userMain();
}

int main() {
    MemoryAllocator::getInstance();
    asm volatile("csrw stvec, %0" : : "r"((uint64)&trap));

    ThreadContext* mainThread = ThreadContext::createMainThread();

    ThreadContext::running = mainThread;
    ThreadContext::timeSliceRemaining = DEFAULT_TIME_SLICE;

    asm volatile("csrs sie, %0" : : "r"((1UL << 1) | (1UL << 9)));
    asm volatile("csrs sstatus, %0" : : "r"(1UL << 1));

    KConsole::init();

    thread_t t;
    thread_create(&t, userMainWrapper, nullptr);
    while (!t->isFinished()) {
        thread_dispatch();
    }

    return 0;
}
