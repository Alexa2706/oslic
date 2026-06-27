#include "../h/KSemaphore.hpp"
#include "../h/ThreadContext.hpp"
#include "../h/Scheduler.hpp"
#include "../h/MemoryAllocator.hpp"

KSemaphore::KSemaphore(unsigned init)
    : value((int)init), closed(false), blockedHead(nullptr), blockedTail(nullptr) {}

KSemaphore* KSemaphore::create(unsigned init) {
    KSemaphore* sem = (KSemaphore*)MemoryAllocator::getInstance().allocate(sizeof(KSemaphore));
    if (!sem)
        return nullptr;

    sem->value = (int)init;
    sem->closed = false;
    sem->blockedHead = nullptr;
    sem->blockedTail = nullptr;
    return sem;
}

void KSemaphore::destroy(KSemaphore* sem) {
    if (!sem)
        return;
    sem->close();
    MemoryAllocator::getInstance().deallocate(sem);
}

int KSemaphore::wait(unsigned n) {
    if (closed)
        return -1;

    if (value >= (int)n) {
        value -= (int)n;
    } else {
        ThreadContext::running->waitCount = n;
        block();
    }

    if (closed)
        return -1;
    return 0;
}

int KSemaphore::signal(unsigned n) {
    if (closed)
        return -1;

    value += (int)n;

    while (blockedHead && value >= (int)blockedHead->waitCount) {
        value -= (int)blockedHead->waitCount;
        unblock();
    }

    return 0;
}

int KSemaphore::close() {
    closed = true;
    unblockAll();
    return 0;
}

void KSemaphore::block() {
    ThreadContext* t = ThreadContext::running;
    t->setState(ThreadContext::BLOCKED);

    t->next = nullptr;
    if (blockedTail) {
        blockedTail->next = t;
        blockedTail = t;
    } else {
        blockedHead = blockedTail = t;
    }

    ThreadContext::dispatch();
}

void KSemaphore::unblock() {
    if (!blockedHead)
        return;

    ThreadContext* t = blockedHead;
    blockedHead = blockedHead->next;
    if (!blockedHead) blockedTail = nullptr;
    t->next = nullptr;

    t->setState(ThreadContext::READY);
    Scheduler::addThread(t);
}

void KSemaphore::unblockAll() {
    while (blockedHead) {
        unblock();
    }
}
