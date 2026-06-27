#pragma once

#include "../lib/hw.h"

class ThreadContext;

class KSemaphore {
public:
    static KSemaphore* create(unsigned init);
    static void destroy(KSemaphore* sem);

    int wait();
    int signal();
    int close();

    int waitN(unsigned n);
    int signalN(unsigned n);

private:
    KSemaphore(unsigned init);

    int value;
    bool closed;

    // Red blokiranih niti (FIFO)
    ThreadContext* blockedHead;
    ThreadContext* blockedTail;

    void block();
    void unblock();
    void unblockAll();
};
