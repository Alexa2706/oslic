#include "../h/KSemaphore.hpp"
#include "../h/ThreadContext.hpp"
#include "../h/Scheduler.hpp"
#include "../h/MemoryAllocator.hpp"

KSemaphore::KSemaphore(unsigned init)
    : value((int)init), closed(false), blockedHead(nullptr), blockedTail(nullptr) {}

// Alocira semafor direktno iz alokatora jezgra
KSemaphore* KSemaphore::create(unsigned init) {
    KSemaphore* sem = (KSemaphore*)MemoryAllocator::getInstance().allocate(sizeof(KSemaphore));
    if (!sem) return nullptr;

    sem->value = (int)init;
    sem->closed = false;
    sem->blockedHead = nullptr;
    sem->blockedTail = nullptr;
    return sem;
}

// Oslobadja semafor — sve blokirane niti se deblokiraju sa greskom
void KSemaphore::destroy(KSemaphore* sem) {
    if (!sem) return;
    sem->close();
    MemoryAllocator::getInstance().deallocate(sem);
}

// wait: smanji vrednost za 1; ako je < 0, blokiraj tekucu nit
int KSemaphore::wait() {
    if (closed) return -1;

    value--;
    if (value < 0) {
        block();
    }

    // Proveravamo ponovo — mozda je semafor zatvoren dok smo cekali
    if (closed) return -1;
    return 0;
}

// signal: povecaj vrednost za 1; ako ima blokiranih, deblokiraj jednu
int KSemaphore::signal() {
    if (closed) return -1;

    value++;
    if (value <= 0) {
        unblock();
    }
    return 0;
}

// close: zatvori semafor, deblokiraj sve niti (vracaju gresku)
int KSemaphore::close() {
    closed = true;
    unblockAll();
    return 0;
}

// waitN: cekaj na n resursa
int KSemaphore::waitN(unsigned n) {
    if (closed) return -1;

    // Jednostavna implementacija: cekaj n puta
    // Napomena: ovo nije atomicno — za atomicnu verziju
    // potrebno je cuvati koliko svaka nit ceka u PCB-u
    for (unsigned i = 0; i < n; i++) {
        int ret = wait();
        if (ret < 0) return ret;
    }
    return 0;
}

// signalN: oslobodi n resursa
int KSemaphore::signalN(unsigned n) {
    if (closed) return -1;

    for (unsigned i = 0; i < n; i++) {
        int ret = signal();
        if (ret < 0) return ret;
    }
    return 0;
}

// Blokira tekucu nit — stavlja je u red blokiranih i poziva dispatch
void KSemaphore::block() {
    ThreadContext* t = ThreadContext::running;
    t->setState(ThreadContext::BLOCKED);

    // Dodaj na kraj reda blokiranih
    t->next = nullptr;
    if (blockedTail) {
        blockedTail->next = t;
        blockedTail = t;
    } else {
        blockedHead = blockedTail = t;
    }

    // Dispatch bira sledecu nit (tekuca je BLOCKED pa se ne vraca u scheduler)
    ThreadContext::dispatch();
}

// Deblokira jednu nit sa pocetka reda blokiranih
void KSemaphore::unblock() {
    if (!blockedHead) return;

    ThreadContext* t = blockedHead;
    blockedHead = blockedHead->next;
    if (!blockedHead) blockedTail = nullptr;
    t->next = nullptr;

    t->setState(ThreadContext::READY);
    Scheduler::addThread(t);
}

// Deblokira sve niti (koristi se pri close)
void KSemaphore::unblockAll() {
    while (blockedHead) {
        unblock();
    }
}
