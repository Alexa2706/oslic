#pragma once
#include "../lib/hw.h"
#include "../lib/console.h"

inline void putStr(const char* s) {
    while (*s) __putc(*s++);
}

inline void putInt(uint64 n) {
    if (n >= 10) putInt(n / 10);
    __putc('0' + n % 10);
}

inline void putHex(uint64 n) {
    putStr("0x");
    for (int i = 60; i >= 0; i -= 4) {
        uint64 d = (n >> i) & 0xF;
        __putc(d < 10 ? '0' + d : 'a' + d - 10);
    }
}

inline void putReg(const char* name, uint64 val) {
    putStr(name);
    putStr(" = ");
    putHex(val);
    putStr("\n");
}
