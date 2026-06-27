#include "../h/MemoryAllocator.hpp"
#include "../lib/hw.h"

MemoryAllocator &MemoryAllocator::getInstance() {
    static MemoryAllocator instance;
    return instance;
}

MemoryAllocator::MemoryAllocator() {
    head = (FreeSeg*)HEAP_START_ADDR;
    head->size = ((char*)HEAP_END_ADDR - (char*)HEAP_START_ADDR) / MEM_BLOCK_SIZE;
    head->next = nullptr;
}

void* MemoryAllocator::allocate(size_t sizeBytes) {

    if (sizeBytes <= 0) 
        return nullptr;

    size_t blocks = (sizeBytes + MEM_BLOCK_SIZE - 1) / MEM_BLOCK_SIZE + 1;

    FreeSeg* prev = nullptr;
    FreeSeg* curr = head;

    while (curr) {
        if (curr->size >= blocks) {
            if (curr->size > blocks) {
                FreeSeg* rest = (FreeSeg*)((char*)curr + blocks * MEM_BLOCK_SIZE);
                rest->size = curr->size - blocks;
                rest->next = curr->next;
                if (prev) 
                    prev->next = rest;
                else 
                    head = rest;
            } else {
                if (prev) 
                    prev->next = curr->next;
                else 
                    head = curr->next;
            }

            curr->size = blocks;
            return (void*)((char*)curr + MEM_BLOCK_SIZE);
        }
        prev = curr;
        curr = curr->next;
    }

    return nullptr;
}

int MemoryAllocator::deallocate(void* ptr) {
    if (!ptr) 
        return -1;

    FreeSeg* seg = (FreeSeg*)((char*)ptr - MEM_BLOCK_SIZE);

    FreeSeg* prev = nullptr;
    FreeSeg* curr = head;
    while (curr && curr < seg) {
        prev = curr;
        curr = curr->next;
    }

    seg->next = curr;
    if (prev) 
        prev->next = seg;
    else 
        head = seg;

    if (curr && (char*)seg + seg->size * MEM_BLOCK_SIZE == (char*)curr) {
        seg->size += curr->size;
        seg->next = curr->next;
    }

    if (prev && (char*)prev + prev->size * MEM_BLOCK_SIZE == (char*)seg) {
        prev->size += seg->size;
        prev->next = seg->next;
    }

    return 0;
}
