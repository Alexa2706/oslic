#pragma once

#include "../lib/hw.h"

class KSemaphore;

class KConsole {
public:
    static void init();
    static void putc(char c);
    static char getc();
    static void handleInterrupt();

private:
    static const int BUFFER_SIZE = 256;

    static char outputBuffer[BUFFER_SIZE];
    static int outHead, outTail, outCount;
    static KSemaphore* outputItemAvailable;

    static char inputBuffer[BUFFER_SIZE];
    static int inHead, inTail, inCount;
    static KSemaphore* inputItemAvailable;

    static void outputThreadBody(void*);
};
