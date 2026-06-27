#pragma once

#include "../lib/hw.h"

struct FreeSeg {
    size_t size;
    FreeSeg* next;
};

class MemoryAllocator {
public:
    static MemoryAllocator &getInstance();

    void* allocate(size_t size);

    int deallocate(void* ptr);

private:
    MemoryAllocator();

    FreeSeg* head;

    MemoryAllocator(const MemoryAllocator&) = delete;
    MemoryAllocator& operator=(const MemoryAllocator&) = delete;
};
