#include "../h/syscall_cpp.hpp"

void* operator new(size_t size) {
    return mem_alloc(size);
}

void operator delete(void* ptr) {
    mem_free(ptr);
}

// void operator delete(void* ptr, size_t) {
//     mem_free(ptr);
// }

void Thread::runWrapper(void* arg) {
    Thread* t = (Thread*)arg;
    t->run();
    thread_exit();
}

Thread::Thread(void (*body)(void*), void* arg) : myHandle(nullptr), body(body), arg(arg) {}

Thread::Thread() : myHandle(nullptr), body(nullptr), arg(nullptr) {}

Thread::~Thread() {}

int Thread::start() {
    if (body) {
        return thread_create(&myHandle, body, arg);
    } else {
        return thread_create(&myHandle, &Thread::runWrapper, this);
    }
}

void Thread::dispatch() {
    thread_dispatch();
}

int Thread::sleep(time_t t) {
    return time_sleep(t);
}

Semaphore::Semaphore(unsigned init) : myHandle(nullptr) {
    sem_open(&myHandle, init);
}

Semaphore::~Semaphore() {
    sem_close(myHandle);
}

int Semaphore::wait() {
    return sem_wait(myHandle);
}

int Semaphore::signal() {
    return sem_signal(myHandle);
}

void PeriodicThread::periodicBody(void* arg) {
    PeriodicThread* pt = (PeriodicThread*)arg;
    while (pt->period > 0) {
        pt->periodicActivation();
        time_sleep(pt->period);
    }
}

PeriodicThread::PeriodicThread(time_t period)
    : Thread(periodicBody, this), period(period) {}

void PeriodicThread::terminate() {
    period = 0;
}

char Console::getc() {
    return ::getc();
}

void Console::putc(char c) {
    ::putc(c);
}

