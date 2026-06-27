#include "../h/MemoryAllocator.hpp"
#include "../h/ThreadContext.hpp"
#include "../h/Scheduler.hpp"
#include "../h/KSemaphore.hpp"
#include "../h/KConsole.hpp"
#include "../h/syscall_c.h"
#include "../lib/console.h"

static const int SEPC = 0;
static const int A0 = 10;   // x10
static const int A1 = 11;   // x11
static const int A2 = 12;   // x12
static const int A3 = 13;   // x13
static const int A4 = 14;   // x14

extern "C" uint64 handleTrap(uint64* frame) {

    uint64 scause;
    asm volatile("csrr %0, scause" : "=r"(scause));
    if (scause == 0x08 || scause == 0x09) {

        frame[SEPC] += 4;

        uint64 code = frame[A0];
        uint64 a1 = frame[A1];
        uint64 a2 = frame[A2];
        uint64 a3 = frame[A3];
        uint64 a4 = frame[A4];

        switch (code) {

            case 0x01: { // mem_alloc
                frame[A0] = (uint64)MemoryAllocator::getInstance().allocate(a1 * MEM_BLOCK_SIZE);
                return (uint64)frame;
            }
            case 0x02: { // mem_free
                frame[A0] = (uint64)MemoryAllocator::getInstance().deallocate((void*)a1);
                return (uint64)frame;
            }
            case 0x11: { // thread_create
                ThreadContext* tcb = ThreadContext::createThread(
                    (ThreadContext::Body)a2,
                    (void*)a3,
                    (void*)a4
                );
                if (tcb) {
                    *(thread_t*)a1 = tcb;
                    frame[A0] = 0;
                } else {
                    frame[A0] = (uint64)-1;
                }
                return (uint64)frame;
            }
            case 0x12: { // thread_exit
                ThreadContext::exit();
                return ThreadContext::running->getStackPointer();
            }
            case 0x13: { // thread_dispatch
                ThreadContext::running->setStackPointer((uint64)frame);
                ThreadContext::dispatch();
                return ThreadContext::running->getStackPointer();
            }
            case 0x21: { // sem_open
                KSemaphore* sem = KSemaphore::create((unsigned)a2);
                if (sem) {
                    *(sem_t*)a1 = sem;
                    frame[A0] = 0;
                } else {
                    frame[A0] = (uint64)-1;
                }
                return (uint64)frame;
            }
            case 0x22: { // sem_close
                KSemaphore* sem = (KSemaphore*)a1;
                ThreadContext::running->setStackPointer((uint64)frame);
                sem->close();
                KSemaphore::destroy(sem);
                frame = (uint64*)ThreadContext::running->getStackPointer();
                frame[A0] = 0;
                return (uint64)frame;
            }
            case 0x23: { // sem_wait
                KSemaphore* sem = (KSemaphore*)a1;
                ThreadContext::running->setStackPointer((uint64)frame);
                int ret = sem->wait();
                frame = (uint64*)ThreadContext::running->getStackPointer();
                frame[A0] = (uint64)ret;
                return (uint64)frame;
            }
            case 0x24: { // sem_signal
                KSemaphore* sem = (KSemaphore*)a1;
                frame[A0] = (uint64)sem->signal();
                return (uint64)frame;
            }
            case 0x25: { // sem_wait_n
                KSemaphore* sem = (KSemaphore*)a1;
                ThreadContext::running->setStackPointer((uint64)frame);
                int ret = sem->waitN((unsigned)a2);
                frame = (uint64*)ThreadContext::running->getStackPointer();
                frame[A0] = (uint64)ret;
                return (uint64)frame;
            }
            case 0x26: { // sem_signal_n
                KSemaphore* sem = (KSemaphore*)a1;
                frame[A0] = (uint64)sem->signalN((unsigned)a2);
                return (uint64)frame;
            }
            case 0x31: { // time_sleep
                ThreadContext::running->setStackPointer((uint64)frame);
                ThreadContext::putToSleep((time_t)a1);
                frame = (uint64*)ThreadContext::running->getStackPointer();
                frame[A0] = 0;
                return (uint64)frame;
            }
            case 0x41: { // getc
                frame[A0] = (uint64)KConsole::getc();
                return (uint64)frame;
            }
            case 0x42: { // putc
                KConsole::putc((char)a1);
                return (uint64)frame;
            }
        }
    }
    else if (scause == 0x8000000000000001UL) {
        asm volatile("csrc sip, 0x02");

        ThreadContext::running->setStackPointer((uint64)frame);

        ThreadContext::tickSleeping();

        if (ThreadContext::timeSliceRemaining > 0)
            ThreadContext::timeSliceRemaining--;

        if (ThreadContext::timeSliceRemaining == 0) {
            ThreadContext::dispatch();
        }

        return ThreadContext::running->getStackPointer();
    }
    else if (scause == 0x8000000000000009UL) {
        uint64 irq = plic_claim();
        if (irq == 0x0a) {
            KConsole::handleInterrupt();
        }
        plic_complete(irq);
    }

    return (uint64)frame;
}
