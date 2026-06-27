#include "../h/ThreadContext.hpp"
#include "../h/Scheduler.hpp"
#include "../h/MemoryAllocator.hpp"

ThreadContext* ThreadContext::running = nullptr;
ThreadContext* ThreadContext::sleepHead = nullptr;
time_t ThreadContext::timeSliceRemaining = 0;

ThreadContext* ThreadContext::createThread(Body body, void* arg, void* stackTop) {
    ThreadContext* tcb = (ThreadContext*)MemoryAllocator::getInstance().allocate(sizeof(ThreadContext));
    if (!tcb) 
        return nullptr;

    tcb->body = body;
    tcb->arg = arg;
    tcb->state = READY;
    tcb->next = nullptr;
    tcb->sleepTime = 0;
    tcb->waitCount = 0;

    uint64* frame = ((uint64*)stackTop) - 32;
    for (int i = 0; i < 32; i++) 
        frame[i] = 0;

    frame[0] = (uint64)&ThreadContext::wrapper;
    frame[1] = (1UL << 5);

    tcb->stackPointer = (uint64)frame;
    Scheduler::addThread(tcb);
    return tcb;
}

ThreadContext* ThreadContext::createKernelThread(Body body, void* arg) {
    void* stackMem = MemoryAllocator::getInstance().allocate(DEFAULT_STACK_SIZE);
    if (!stackMem) 
        return nullptr;
    void* stackTop = (char*)stackMem + DEFAULT_STACK_SIZE;

    ThreadContext* tcb = (ThreadContext*)MemoryAllocator::getInstance().allocate(sizeof(ThreadContext));
    if (!tcb) {
        MemoryAllocator::getInstance().deallocate(stackMem);
        return nullptr;
    }

    tcb->body = body;
    tcb->arg = arg;
    tcb->state = READY;
    tcb->next = nullptr;
    tcb->sleepTime = 0;
    tcb->waitCount = 0;

    uint64* frame = ((uint64*)stackTop) - 32;
    for (int i = 0; i < 32; i++) 
        frame[i] = 0;

    frame[0] = (uint64)&ThreadContext::wrapper;
    frame[1] = (1UL << 5) | (1UL << 8);

    tcb->stackPointer = (uint64)frame;
    Scheduler::addThread(tcb);
    return tcb;
}

ThreadContext* ThreadContext::createMainThread() {

    ThreadContext* tcb = (ThreadContext*)MemoryAllocator::getInstance().allocate(sizeof(ThreadContext));
    if (!tcb)
        return nullptr;

    tcb->body = nullptr;
    tcb->arg = nullptr;
    tcb->state = RUNNING;
    tcb->next = nullptr;
    tcb->sleepTime = 0;
    tcb->waitCount = 0;
    tcb->stackPointer = 0;

    return tcb;
}

void ThreadContext::dispatch() {
    ThreadContext* old = running;

    if (old && old->state == RUNNING) {
        old->state = READY;
        Scheduler::addThread(old);
    }

    ThreadContext* next = Scheduler::getThread();
    if (next) {
        next->state = RUNNING;
        running = next;
    } else if (old) {
        old->state = RUNNING;
        running = old;
    }

    timeSliceRemaining = DEFAULT_TIME_SLICE;
}

int ThreadContext::exit() {
    running->state = FINISHED;

    ThreadContext* next = Scheduler::getThread();
    if (next) {
        next->state = RUNNING;
        running = next;
    }
    return 0;
}

void ThreadContext::wrapper() {
    running->body(running->arg);
    asm volatile("li a0, 0x12; ecall");
}

void ThreadContext::deleteThread(ThreadContext* t) {
    if (t) {
        MemoryAllocator::getInstance().deallocate(t);
    }
}

void ThreadContext::putToSleep(time_t time) {
    if (time == 0) {
        dispatch();
        return;
    }

    running->state = SLEEPING;
    running->sleepTime = time;

    ThreadContext* prev = nullptr;
    ThreadContext* curr = sleepHead;

    while (curr && time > curr->sleepTime) {
        time -= curr->sleepTime;
        prev = curr;
        curr = curr->next;
    }

    running->sleepTime = time;
    running->next = curr;

    if (curr)
        curr->sleepTime -= time;

    if (prev)
        prev->next = running;
    else
        sleepHead = running;

    dispatch();
}

void ThreadContext::tickSleeping() {
    if (!sleepHead)
        return;

    sleepHead->sleepTime--;

    while (sleepHead && sleepHead->sleepTime <= 0) {
        ThreadContext* t = sleepHead;
        sleepHead = sleepHead->next;
        t->next = nullptr;
        t->state = READY;
        Scheduler::addThread(t);
    }
}

