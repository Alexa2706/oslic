#pragma once

class ThreadContext;

class Scheduler {
public:
    static void addThread(ThreadContext* t);
    static ThreadContext* getThread();

private:
    static ThreadContext* head;
};
