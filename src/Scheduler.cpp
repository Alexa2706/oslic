#include "../h/Scheduler.hpp"
#include "../h/ThreadContext.hpp"

ThreadContext* Scheduler::head = nullptr;

void Scheduler::addThread(ThreadContext* t) {
    t->next = nullptr;
    ThreadContext *curr = head;
    if (curr == nullptr)
        head = t;
    else {
        while (curr->next != nullptr)
            curr = curr->next;
        curr->next = t;
    }
}

ThreadContext* Scheduler::getThread() {
    if (!head) 
        return nullptr;

    ThreadContext* t = head;
    head = head->next;
    t->next = nullptr;
    return t;
}
