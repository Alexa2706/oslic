#pragma once

#include "../lib/hw.h"

class ThreadContext {
public:
    using Body = void(*)(void*);

    enum State {
        READY,
        RUNNING,
        FINISHED,
        BLOCKED,
        SLEEPING
    };

    static ThreadContext* running;

    static ThreadContext* createThread(Body body, void* arg, void* stackTop);
    static ThreadContext* createKernelThread(Body body, void* arg);
    static ThreadContext* createMainThread();
    static void dispatch();
    static int exit();
    static void deleteThread(ThreadContext* t);

    static time_t timeSliceRemaining;

    static void putToSleep(time_t time);
    static void tickSleeping();


    bool isFinished() const { return state == FINISHED; }

    uint64 getStackPointer() const { return stackPointer; }
    void setStackPointer(uint64 sp) { stackPointer = sp; }

    State getState() const { return state; }
    void setState(State s) { state = s; }

private:
    uint64 stackPointer;

    Body body;
    void* arg;
    State state;
    time_t sleepTime;
    unsigned waitCount;

    static void wrapper();
    static ThreadContext* sleepHead;

    friend class Scheduler;
    friend class KSemaphore;
    ThreadContext* next;
};
