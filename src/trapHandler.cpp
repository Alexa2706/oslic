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

static void saveFrame(uint64* frame) {
    ThreadContext::running->setStackPointer((uint64)frame);
}

static uint64* loadFrame() {
    return (uint64*)ThreadContext::running->getStackPointer();
}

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
            case 0x01: // mem_alloc
                frame[A0] = (uint64)MemoryAllocator::getInstance().allocate(a1 * MEM_BLOCK_SIZE);
                break;
            case 0x02: // mem_free
                frame[A0] = (uint64)MemoryAllocator::getInstance().deallocate((void*)a1);
                break;
            case 0x11: { // thread_create
                ThreadContext* tcb = ThreadContext::createThread(
                    (ThreadContext::Body)a2, (void*)a3, (void*)a4
                );
                *(thread_t*)a1 = tcb;
                frame[A0] = tcb ? 0 : (uint64)-1;
                break;
            }
            case 0x12: // thread_exit
                ThreadContext::exit();
                frame = loadFrame();
                break;
            case 0x13: // thread_dispatch
                saveFrame(frame);
                ThreadContext::dispatch();
                frame = loadFrame();
                break;
            case 0x21: { // sem_open
                KSemaphore* sem = KSemaphore::create((unsigned)a2);
                *(sem_t*)a1 = sem;
                frame[A0] = sem ? 0 : (uint64)-1;
                break;
            }
            case 0x22: // sem_close
                saveFrame(frame);
                ((KSemaphore*)a1)->close();
                KSemaphore::destroy((KSemaphore*)a1);
                frame = loadFrame();
                frame[A0] = 0;
                break;
            case 0x23: { // sem_wait
                saveFrame(frame);
                int ret = ((KSemaphore*)a1)->wait();
                frame = loadFrame();
                frame[A0] = (uint64)ret;
                break;
            }
            case 0x24: // sem_signal
                frame[A0] = (uint64)((KSemaphore*)a1)->signal();
                break;
            case 0x25: { // sem_wait_n
                saveFrame(frame);
                int ret = ((KSemaphore*)a1)->wait((unsigned)a2);
                frame = loadFrame();
                frame[A0] = (uint64)ret;
                break;
            }
            case 0x26: // sem_signal_n
                frame[A0] = (uint64)((KSemaphore*)a1)->signal((unsigned)a2);
                break;
            case 0x31: // time_sleep
                saveFrame(frame);
                ThreadContext::putToSleep((time_t)a1);
                frame = loadFrame();
                frame[A0] = 0;
                break;
            case 0x41: // getc
                frame[A0] = (uint64)KConsole::getc();
                break;
            case 0x42: // putc
                KConsole::putc((char)a1);
                break;
        }
    }
    else if (scause == 0x8000000000000001UL) {
        asm volatile("csrc sip, 0x02");
        saveFrame(frame);
        ThreadContext::tickSleeping();
        if (ThreadContext::timeSliceRemaining > 0)
            ThreadContext::timeSliceRemaining--;
        if (ThreadContext::timeSliceRemaining == 0)
            ThreadContext::dispatch();
        frame = loadFrame();
    }
    else if (scause == 0x8000000000000009UL) {
        uint64 irq = plic_claim();
        if (irq == 0x0a)
            KConsole::handleInterrupt();
        plic_complete(irq);
    }

    return (uint64)frame;
}
