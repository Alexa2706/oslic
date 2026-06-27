#include "../h/KConsole.hpp"
#include "../h/KSemaphore.hpp"
#include "../h/ThreadContext.hpp"
#include "../h/syscall_c.h"

char KConsole::outputBuffer[KConsole::BUFFER_SIZE];
int KConsole::outHead = 0;
int KConsole::outTail = 0;
int KConsole::outCount = 0;
KSemaphore* KConsole::outputItemAvailable = nullptr;

char KConsole::inputBuffer[KConsole::BUFFER_SIZE];
int KConsole::inHead = 0;
int KConsole::inTail = 0;
int KConsole::inCount = 0;
KSemaphore* KConsole::inputItemAvailable = nullptr;
sem_t inputConsoleSem = nullptr;

void KConsole::init() {
    outputItemAvailable = KSemaphore::create(0);
    inputItemAvailable = KSemaphore::create(0);
    inputConsoleSem = (sem_t)inputItemAvailable;
    ThreadContext::createKernelThread(outputThreadBody, nullptr);
}

void KConsole::putc(char c) {
    if (outCount >= BUFFER_SIZE)
        return;

    outputBuffer[outTail] = c;
    outTail = (outTail + 1) % BUFFER_SIZE;
    outCount++;
    outputItemAvailable->signal();
}



char KConsole::getc() {
    char c = inputBuffer[inHead];
    inHead = (inHead + 1) % BUFFER_SIZE;
    inCount--;
    return c;
}

void KConsole::handleInterrupt() {
    while (*(volatile char*)CONSOLE_STATUS & CONSOLE_RX_STATUS_BIT) {
        char c = *(volatile char*)CONSOLE_RX_DATA;
        if (inCount < BUFFER_SIZE) {
            inputBuffer[inTail] = c;
            inTail = (inTail + 1) % BUFFER_SIZE;
            inCount++;
            inputItemAvailable->signal();
        }
    }
}

void KConsole::outputThreadBody(void*) {
    while (true) {
        sem_wait((sem_t)outputItemAvailable);

        char c = outputBuffer[outHead];
        outHead = (outHead + 1) % BUFFER_SIZE;
        outCount--;

        while (!(*(volatile char*)CONSOLE_STATUS & CONSOLE_TX_STATUS_BIT)) {}
        *(volatile char*)CONSOLE_TX_DATA = c;
    }
}
