
kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	0000b117          	auipc	sp,0xb
    80000004:	3b013103          	ld	sp,944(sp) # 8000b3b0 <_GLOBAL_OFFSET_TABLE_+0x8>
    80000008:	00001537          	lui	a0,0x1
    8000000c:	f14025f3          	csrr	a1,mhartid
    80000010:	00158593          	addi	a1,a1,1
    80000014:	02b50533          	mul	a0,a0,a1
    80000018:	00a10133          	add	sp,sp,a0
    8000001c:	0c8060ef          	jal	ra,800060e4 <start>

0000000080000020 <spin>:
    80000020:	0000006f          	j	80000020 <spin>
	...

0000000080001000 <copy_and_swap>:
# a1 holds expected value
# a2 holds desired value
# a0 holds return value, 0 if successful, !0 otherwise
.global copy_and_swap
copy_and_swap:
    lr.w t0, (a0)          # Load original value.
    80001000:	100522af          	lr.w	t0,(a0)
    bne t0, a1, fail       # Doesn’t match, so fail.
    80001004:	00b29a63          	bne	t0,a1,80001018 <fail>
    sc.w t0, a2, (a0)      # Try to update.
    80001008:	18c522af          	sc.w	t0,a2,(a0)
    bnez t0, copy_and_swap # Retry if store-conditional failed.
    8000100c:	fe029ae3          	bnez	t0,80001000 <copy_and_swap>
    li a0, 0               # Set return to success.
    80001010:	00000513          	li	a0,0
    jr ra                  # Return.
    80001014:	00008067          	ret

0000000080001018 <fail>:
    fail:
    li a0, 1               # Set return to failure.
    80001018:	00100513          	li	a0,1
    8000101c:	00008067          	ret

0000000080001020 <trap>:
.globl trap
.align 4
trap:
    addi sp, sp, -256
    80001020:	f0010113          	addi	sp,sp,-256

    # Cuvamo sepc i sstatus PRVO
    csrr t0, sepc
    80001024:	141022f3          	csrr	t0,sepc
    sd t0, 0(sp)
    80001028:	00513023          	sd	t0,0(sp)
    csrr t0, sstatus
    8000102c:	100022f3          	csrr	t0,sstatus
    sd t0, 8(sp)
    80001030:	00513423          	sd	t0,8(sp)

    sd x1,  16(sp)
    80001034:	00113823          	sd	ra,16(sp)
    sd x3,  24(sp)
    80001038:	00313c23          	sd	gp,24(sp)
    sd x4,  32(sp)
    8000103c:	02413023          	sd	tp,32(sp)
    sd x5,  40(sp)
    80001040:	02513423          	sd	t0,40(sp)
    sd x6,  48(sp)
    80001044:	02613823          	sd	t1,48(sp)
    sd x7,  56(sp)
    80001048:	02713c23          	sd	t2,56(sp)
    sd x8,  64(sp)
    8000104c:	04813023          	sd	s0,64(sp)
    sd x9,  72(sp)
    80001050:	04913423          	sd	s1,72(sp)
    sd x10, 80(sp)
    80001054:	04a13823          	sd	a0,80(sp)
    sd x11, 88(sp)
    80001058:	04b13c23          	sd	a1,88(sp)
    sd x12, 96(sp)
    8000105c:	06c13023          	sd	a2,96(sp)
    sd x13, 104(sp)
    80001060:	06d13423          	sd	a3,104(sp)
    sd x14, 112(sp)
    80001064:	06e13823          	sd	a4,112(sp)
    sd x15, 120(sp)
    80001068:	06f13c23          	sd	a5,120(sp)
    sd x16, 128(sp)
    8000106c:	09013023          	sd	a6,128(sp)
    sd x17, 136(sp)
    80001070:	09113423          	sd	a7,136(sp)
    sd x18, 144(sp)
    80001074:	09213823          	sd	s2,144(sp)
    sd x19, 152(sp)
    80001078:	09313c23          	sd	s3,152(sp)
    sd x20, 160(sp)
    8000107c:	0b413023          	sd	s4,160(sp)
    sd x21, 168(sp)
    80001080:	0b513423          	sd	s5,168(sp)
    sd x22, 176(sp)
    80001084:	0b613823          	sd	s6,176(sp)
    sd x23, 184(sp)
    80001088:	0b713c23          	sd	s7,184(sp)
    sd x24, 192(sp)
    8000108c:	0d813023          	sd	s8,192(sp)
    sd x25, 200(sp)
    80001090:	0d913423          	sd	s9,200(sp)
    sd x26, 208(sp)
    80001094:	0da13823          	sd	s10,208(sp)
    sd x27, 216(sp)
    80001098:	0db13c23          	sd	s11,216(sp)
    sd x28, 224(sp)
    8000109c:	0fc13023          	sd	t3,224(sp)
    sd x29, 232(sp)
    800010a0:	0fd13423          	sd	t4,232(sp)
    sd x30, 240(sp)
    800010a4:	0fe13823          	sd	t5,240(sp)
    sd x31, 248(sp)
    800010a8:	0ff13c23          	sd	t6,248(sp)

    # Pozovi handler — prosledjujemo sp (= pointer na trap frame)
    mv a0, sp
    800010ac:	00010513          	mv	a0,sp
    call handleTrap
    800010b0:	098040ef          	jal	ra,80005148 <handleTrap>

    # handleTrap vraca sp za (mozda novu) nit
    mv sp, a0
    800010b4:	00050113          	mv	sp,a0

    # Restauracija sepc i sstatus
    ld t0, 0(sp)
    800010b8:	00013283          	ld	t0,0(sp)
    csrw sepc, t0
    800010bc:	14129073          	csrw	sepc,t0
    ld t0, 8(sp)
    800010c0:	00813283          	ld	t0,8(sp)
    csrw sstatus, t0
    800010c4:	10029073          	csrw	sstatus,t0

    # Restauracija registara
    ld x1,  16(sp)
    800010c8:	01013083          	ld	ra,16(sp)
    ld x3,  24(sp)
    800010cc:	01813183          	ld	gp,24(sp)
    ld x4,  32(sp)
    800010d0:	02013203          	ld	tp,32(sp)
    ld x5,  40(sp)
    800010d4:	02813283          	ld	t0,40(sp)
    ld x6,  48(sp)
    800010d8:	03013303          	ld	t1,48(sp)
    ld x7,  56(sp)
    800010dc:	03813383          	ld	t2,56(sp)
    ld x8,  64(sp)
    800010e0:	04013403          	ld	s0,64(sp)
    ld x9,  72(sp)
    800010e4:	04813483          	ld	s1,72(sp)
    ld x10, 80(sp)
    800010e8:	05013503          	ld	a0,80(sp)
    ld x11, 88(sp)
    800010ec:	05813583          	ld	a1,88(sp)
    ld x12, 96(sp)
    800010f0:	06013603          	ld	a2,96(sp)
    ld x13, 104(sp)
    800010f4:	06813683          	ld	a3,104(sp)
    ld x14, 112(sp)
    800010f8:	07013703          	ld	a4,112(sp)
    ld x15, 120(sp)
    800010fc:	07813783          	ld	a5,120(sp)
    ld x16, 128(sp)
    80001100:	08013803          	ld	a6,128(sp)
    ld x17, 136(sp)
    80001104:	08813883          	ld	a7,136(sp)
    ld x18, 144(sp)
    80001108:	09013903          	ld	s2,144(sp)
    ld x19, 152(sp)
    8000110c:	09813983          	ld	s3,152(sp)
    ld x20, 160(sp)
    80001110:	0a013a03          	ld	s4,160(sp)
    ld x21, 168(sp)
    80001114:	0a813a83          	ld	s5,168(sp)
    ld x22, 176(sp)
    80001118:	0b013b03          	ld	s6,176(sp)
    ld x23, 184(sp)
    8000111c:	0b813b83          	ld	s7,184(sp)
    ld x24, 192(sp)
    80001120:	0c013c03          	ld	s8,192(sp)
    ld x25, 200(sp)
    80001124:	0c813c83          	ld	s9,200(sp)
    ld x26, 208(sp)
    80001128:	0d013d03          	ld	s10,208(sp)
    ld x27, 216(sp)
    8000112c:	0d813d83          	ld	s11,216(sp)
    ld x28, 224(sp)
    80001130:	0e013e03          	ld	t3,224(sp)
    ld x29, 232(sp)
    80001134:	0e813e83          	ld	t4,232(sp)
    ld x30, 240(sp)
    80001138:	0f013f03          	ld	t5,240(sp)
    ld x31, 248(sp)
    8000113c:	0f813f83          	ld	t6,248(sp)

    addi sp, sp, 256
    80001140:	10010113          	addi	sp,sp,256

    sret
    80001144:	10200073          	sret
	...

0000000080001150 <_ZL9fibonaccim>:
static volatile bool finishedA = false;
static volatile bool finishedB = false;
static volatile bool finishedC = false;
static volatile bool finishedD = false;

static uint64 fibonacci(uint64 n) {
    80001150:	fe010113          	addi	sp,sp,-32
    80001154:	00113c23          	sd	ra,24(sp)
    80001158:	00813823          	sd	s0,16(sp)
    8000115c:	00913423          	sd	s1,8(sp)
    80001160:	01213023          	sd	s2,0(sp)
    80001164:	02010413          	addi	s0,sp,32
    80001168:	00050493          	mv	s1,a0
    if (n == 0 || n == 1) { return n; }
    8000116c:	00100793          	li	a5,1
    80001170:	02a7f863          	bgeu	a5,a0,800011a0 <_ZL9fibonaccim+0x50>
    if (n % 10 == 0) { thread_dispatch(); }
    80001174:	00a00793          	li	a5,10
    80001178:	02f577b3          	remu	a5,a0,a5
    8000117c:	02078e63          	beqz	a5,800011b8 <_ZL9fibonaccim+0x68>
    return fibonacci(n - 1) + fibonacci(n - 2);
    80001180:	fff48513          	addi	a0,s1,-1
    80001184:	00000097          	auipc	ra,0x0
    80001188:	fcc080e7          	jalr	-52(ra) # 80001150 <_ZL9fibonaccim>
    8000118c:	00050913          	mv	s2,a0
    80001190:	ffe48513          	addi	a0,s1,-2
    80001194:	00000097          	auipc	ra,0x0
    80001198:	fbc080e7          	jalr	-68(ra) # 80001150 <_ZL9fibonaccim>
    8000119c:	00a90533          	add	a0,s2,a0
}
    800011a0:	01813083          	ld	ra,24(sp)
    800011a4:	01013403          	ld	s0,16(sp)
    800011a8:	00813483          	ld	s1,8(sp)
    800011ac:	00013903          	ld	s2,0(sp)
    800011b0:	02010113          	addi	sp,sp,32
    800011b4:	00008067          	ret
    if (n % 10 == 0) { thread_dispatch(); }
    800011b8:	00003097          	auipc	ra,0x3
    800011bc:	75c080e7          	jalr	1884(ra) # 80004914 <_Z15thread_dispatchv>
    800011c0:	fc1ff06f          	j	80001180 <_ZL9fibonaccim+0x30>

00000000800011c4 <_ZN7WorkerA11workerBodyAEPv>:
    void run() override {
        workerBodyD(nullptr);
    }
};

void WorkerA::workerBodyA(void *arg) {
    800011c4:	fe010113          	addi	sp,sp,-32
    800011c8:	00113c23          	sd	ra,24(sp)
    800011cc:	00813823          	sd	s0,16(sp)
    800011d0:	00913423          	sd	s1,8(sp)
    800011d4:	01213023          	sd	s2,0(sp)
    800011d8:	02010413          	addi	s0,sp,32
    for (uint64 i = 0; i < 10; i++) {
    800011dc:	00000913          	li	s2,0
    800011e0:	0380006f          	j	80001218 <_ZN7WorkerA11workerBodyAEPv+0x54>
        printString("A: i="); printInt(i); printString("\n");
        for (uint64 j = 0; j < 10000; j++) {
            for (uint64 k = 0; k < 30000; k++) { /* busy wait */ }
            thread_dispatch();
    800011e4:	00003097          	auipc	ra,0x3
    800011e8:	730080e7          	jalr	1840(ra) # 80004914 <_Z15thread_dispatchv>
        for (uint64 j = 0; j < 10000; j++) {
    800011ec:	00148493          	addi	s1,s1,1
    800011f0:	000027b7          	lui	a5,0x2
    800011f4:	70f78793          	addi	a5,a5,1807 # 270f <_entry-0x7fffd8f1>
    800011f8:	0097ee63          	bltu	a5,s1,80001214 <_ZN7WorkerA11workerBodyAEPv+0x50>
            for (uint64 k = 0; k < 30000; k++) { /* busy wait */ }
    800011fc:	00000713          	li	a4,0
    80001200:	000077b7          	lui	a5,0x7
    80001204:	52f78793          	addi	a5,a5,1327 # 752f <_entry-0x7fff8ad1>
    80001208:	fce7eee3          	bltu	a5,a4,800011e4 <_ZN7WorkerA11workerBodyAEPv+0x20>
    8000120c:	00170713          	addi	a4,a4,1
    80001210:	ff1ff06f          	j	80001200 <_ZN7WorkerA11workerBodyAEPv+0x3c>
    for (uint64 i = 0; i < 10; i++) {
    80001214:	00190913          	addi	s2,s2,1
    80001218:	00900793          	li	a5,9
    8000121c:	0527e063          	bltu	a5,s2,8000125c <_ZN7WorkerA11workerBodyAEPv+0x98>
        printString("A: i="); printInt(i); printString("\n");
    80001220:	00008517          	auipc	a0,0x8
    80001224:	e0050513          	addi	a0,a0,-512 # 80009020 <CONSOLE_STATUS+0x10>
    80001228:	00002097          	auipc	ra,0x2
    8000122c:	f94080e7          	jalr	-108(ra) # 800031bc <_Z11printStringPKc>
    80001230:	00000613          	li	a2,0
    80001234:	00a00593          	li	a1,10
    80001238:	0009051b          	sext.w	a0,s2
    8000123c:	00002097          	auipc	ra,0x2
    80001240:	130080e7          	jalr	304(ra) # 8000336c <_Z8printIntiii>
    80001244:	00008517          	auipc	a0,0x8
    80001248:	21450513          	addi	a0,a0,532 # 80009458 <_ZTV8Consumer+0x168>
    8000124c:	00002097          	auipc	ra,0x2
    80001250:	f70080e7          	jalr	-144(ra) # 800031bc <_Z11printStringPKc>
        for (uint64 j = 0; j < 10000; j++) {
    80001254:	00000493          	li	s1,0
    80001258:	f99ff06f          	j	800011f0 <_ZN7WorkerA11workerBodyAEPv+0x2c>
        }
    }
    printString("A finished!\n");
    8000125c:	00008517          	auipc	a0,0x8
    80001260:	dcc50513          	addi	a0,a0,-564 # 80009028 <CONSOLE_STATUS+0x18>
    80001264:	00002097          	auipc	ra,0x2
    80001268:	f58080e7          	jalr	-168(ra) # 800031bc <_Z11printStringPKc>
    finishedA = true;
    8000126c:	00100793          	li	a5,1
    80001270:	0000a717          	auipc	a4,0xa
    80001274:	48f709a3          	sb	a5,1171(a4) # 8000b703 <_ZL9finishedA>
}
    80001278:	01813083          	ld	ra,24(sp)
    8000127c:	01013403          	ld	s0,16(sp)
    80001280:	00813483          	ld	s1,8(sp)
    80001284:	00013903          	ld	s2,0(sp)
    80001288:	02010113          	addi	sp,sp,32
    8000128c:	00008067          	ret

0000000080001290 <_ZN7WorkerB11workerBodyBEPv>:

void WorkerB::workerBodyB(void *arg) {
    80001290:	fe010113          	addi	sp,sp,-32
    80001294:	00113c23          	sd	ra,24(sp)
    80001298:	00813823          	sd	s0,16(sp)
    8000129c:	00913423          	sd	s1,8(sp)
    800012a0:	01213023          	sd	s2,0(sp)
    800012a4:	02010413          	addi	s0,sp,32
    for (uint64 i = 0; i < 16; i++) {
    800012a8:	00000913          	li	s2,0
    800012ac:	0380006f          	j	800012e4 <_ZN7WorkerB11workerBodyBEPv+0x54>
        printString("B: i="); printInt(i); printString("\n");
        for (uint64 j = 0; j < 10000; j++) {
            for (uint64 k = 0; k < 30000; k++) { /* busy wait */ }
            thread_dispatch();
    800012b0:	00003097          	auipc	ra,0x3
    800012b4:	664080e7          	jalr	1636(ra) # 80004914 <_Z15thread_dispatchv>
        for (uint64 j = 0; j < 10000; j++) {
    800012b8:	00148493          	addi	s1,s1,1
    800012bc:	000027b7          	lui	a5,0x2
    800012c0:	70f78793          	addi	a5,a5,1807 # 270f <_entry-0x7fffd8f1>
    800012c4:	0097ee63          	bltu	a5,s1,800012e0 <_ZN7WorkerB11workerBodyBEPv+0x50>
            for (uint64 k = 0; k < 30000; k++) { /* busy wait */ }
    800012c8:	00000713          	li	a4,0
    800012cc:	000077b7          	lui	a5,0x7
    800012d0:	52f78793          	addi	a5,a5,1327 # 752f <_entry-0x7fff8ad1>
    800012d4:	fce7eee3          	bltu	a5,a4,800012b0 <_ZN7WorkerB11workerBodyBEPv+0x20>
    800012d8:	00170713          	addi	a4,a4,1
    800012dc:	ff1ff06f          	j	800012cc <_ZN7WorkerB11workerBodyBEPv+0x3c>
    for (uint64 i = 0; i < 16; i++) {
    800012e0:	00190913          	addi	s2,s2,1
    800012e4:	00f00793          	li	a5,15
    800012e8:	0527e063          	bltu	a5,s2,80001328 <_ZN7WorkerB11workerBodyBEPv+0x98>
        printString("B: i="); printInt(i); printString("\n");
    800012ec:	00008517          	auipc	a0,0x8
    800012f0:	d4c50513          	addi	a0,a0,-692 # 80009038 <CONSOLE_STATUS+0x28>
    800012f4:	00002097          	auipc	ra,0x2
    800012f8:	ec8080e7          	jalr	-312(ra) # 800031bc <_Z11printStringPKc>
    800012fc:	00000613          	li	a2,0
    80001300:	00a00593          	li	a1,10
    80001304:	0009051b          	sext.w	a0,s2
    80001308:	00002097          	auipc	ra,0x2
    8000130c:	064080e7          	jalr	100(ra) # 8000336c <_Z8printIntiii>
    80001310:	00008517          	auipc	a0,0x8
    80001314:	14850513          	addi	a0,a0,328 # 80009458 <_ZTV8Consumer+0x168>
    80001318:	00002097          	auipc	ra,0x2
    8000131c:	ea4080e7          	jalr	-348(ra) # 800031bc <_Z11printStringPKc>
        for (uint64 j = 0; j < 10000; j++) {
    80001320:	00000493          	li	s1,0
    80001324:	f99ff06f          	j	800012bc <_ZN7WorkerB11workerBodyBEPv+0x2c>
        }
    }
    printString("B finished!\n");
    80001328:	00008517          	auipc	a0,0x8
    8000132c:	d1850513          	addi	a0,a0,-744 # 80009040 <CONSOLE_STATUS+0x30>
    80001330:	00002097          	auipc	ra,0x2
    80001334:	e8c080e7          	jalr	-372(ra) # 800031bc <_Z11printStringPKc>
    finishedB = true;
    80001338:	00100793          	li	a5,1
    8000133c:	0000a717          	auipc	a4,0xa
    80001340:	3cf70323          	sb	a5,966(a4) # 8000b702 <_ZL9finishedB>
    thread_dispatch();
    80001344:	00003097          	auipc	ra,0x3
    80001348:	5d0080e7          	jalr	1488(ra) # 80004914 <_Z15thread_dispatchv>
}
    8000134c:	01813083          	ld	ra,24(sp)
    80001350:	01013403          	ld	s0,16(sp)
    80001354:	00813483          	ld	s1,8(sp)
    80001358:	00013903          	ld	s2,0(sp)
    8000135c:	02010113          	addi	sp,sp,32
    80001360:	00008067          	ret

0000000080001364 <_ZN7WorkerC11workerBodyCEPv>:

void WorkerC::workerBodyC(void *arg) {
    80001364:	fe010113          	addi	sp,sp,-32
    80001368:	00113c23          	sd	ra,24(sp)
    8000136c:	00813823          	sd	s0,16(sp)
    80001370:	00913423          	sd	s1,8(sp)
    80001374:	01213023          	sd	s2,0(sp)
    80001378:	02010413          	addi	s0,sp,32
    uint8 i = 0;
    8000137c:	00000493          	li	s1,0
    80001380:	0400006f          	j	800013c0 <_ZN7WorkerC11workerBodyCEPv+0x5c>
    for (; i < 3; i++) {
        printString("C: i="); printInt(i); printString("\n");
    80001384:	00008517          	auipc	a0,0x8
    80001388:	ccc50513          	addi	a0,a0,-820 # 80009050 <CONSOLE_STATUS+0x40>
    8000138c:	00002097          	auipc	ra,0x2
    80001390:	e30080e7          	jalr	-464(ra) # 800031bc <_Z11printStringPKc>
    80001394:	00000613          	li	a2,0
    80001398:	00a00593          	li	a1,10
    8000139c:	00048513          	mv	a0,s1
    800013a0:	00002097          	auipc	ra,0x2
    800013a4:	fcc080e7          	jalr	-52(ra) # 8000336c <_Z8printIntiii>
    800013a8:	00008517          	auipc	a0,0x8
    800013ac:	0b050513          	addi	a0,a0,176 # 80009458 <_ZTV8Consumer+0x168>
    800013b0:	00002097          	auipc	ra,0x2
    800013b4:	e0c080e7          	jalr	-500(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 3; i++) {
    800013b8:	0014849b          	addiw	s1,s1,1
    800013bc:	0ff4f493          	andi	s1,s1,255
    800013c0:	00200793          	li	a5,2
    800013c4:	fc97f0e3          	bgeu	a5,s1,80001384 <_ZN7WorkerC11workerBodyCEPv+0x20>
    }

    printString("C: dispatch\n");
    800013c8:	00008517          	auipc	a0,0x8
    800013cc:	c9050513          	addi	a0,a0,-880 # 80009058 <CONSOLE_STATUS+0x48>
    800013d0:	00002097          	auipc	ra,0x2
    800013d4:	dec080e7          	jalr	-532(ra) # 800031bc <_Z11printStringPKc>
    __asm__ ("li t1, 7");
    800013d8:	00700313          	li	t1,7
    thread_dispatch();
    800013dc:	00003097          	auipc	ra,0x3
    800013e0:	538080e7          	jalr	1336(ra) # 80004914 <_Z15thread_dispatchv>

    uint64 t1 = 0;
    __asm__ ("mv %[t1], t1" : [t1] "=r"(t1));
    800013e4:	00030913          	mv	s2,t1

    printString("C: t1="); printInt(t1); printString("\n");
    800013e8:	00008517          	auipc	a0,0x8
    800013ec:	c8050513          	addi	a0,a0,-896 # 80009068 <CONSOLE_STATUS+0x58>
    800013f0:	00002097          	auipc	ra,0x2
    800013f4:	dcc080e7          	jalr	-564(ra) # 800031bc <_Z11printStringPKc>
    800013f8:	00000613          	li	a2,0
    800013fc:	00a00593          	li	a1,10
    80001400:	0009051b          	sext.w	a0,s2
    80001404:	00002097          	auipc	ra,0x2
    80001408:	f68080e7          	jalr	-152(ra) # 8000336c <_Z8printIntiii>
    8000140c:	00008517          	auipc	a0,0x8
    80001410:	04c50513          	addi	a0,a0,76 # 80009458 <_ZTV8Consumer+0x168>
    80001414:	00002097          	auipc	ra,0x2
    80001418:	da8080e7          	jalr	-600(ra) # 800031bc <_Z11printStringPKc>

    uint64 result = fibonacci(12);
    8000141c:	00c00513          	li	a0,12
    80001420:	00000097          	auipc	ra,0x0
    80001424:	d30080e7          	jalr	-720(ra) # 80001150 <_ZL9fibonaccim>
    80001428:	00050913          	mv	s2,a0
    printString("C: fibonaci="); printInt(result); printString("\n");
    8000142c:	00008517          	auipc	a0,0x8
    80001430:	c4450513          	addi	a0,a0,-956 # 80009070 <CONSOLE_STATUS+0x60>
    80001434:	00002097          	auipc	ra,0x2
    80001438:	d88080e7          	jalr	-632(ra) # 800031bc <_Z11printStringPKc>
    8000143c:	00000613          	li	a2,0
    80001440:	00a00593          	li	a1,10
    80001444:	0009051b          	sext.w	a0,s2
    80001448:	00002097          	auipc	ra,0x2
    8000144c:	f24080e7          	jalr	-220(ra) # 8000336c <_Z8printIntiii>
    80001450:	00008517          	auipc	a0,0x8
    80001454:	00850513          	addi	a0,a0,8 # 80009458 <_ZTV8Consumer+0x168>
    80001458:	00002097          	auipc	ra,0x2
    8000145c:	d64080e7          	jalr	-668(ra) # 800031bc <_Z11printStringPKc>
    80001460:	0400006f          	j	800014a0 <_ZN7WorkerC11workerBodyCEPv+0x13c>

    for (; i < 6; i++) {
        printString("C: i="); printInt(i); printString("\n");
    80001464:	00008517          	auipc	a0,0x8
    80001468:	bec50513          	addi	a0,a0,-1044 # 80009050 <CONSOLE_STATUS+0x40>
    8000146c:	00002097          	auipc	ra,0x2
    80001470:	d50080e7          	jalr	-688(ra) # 800031bc <_Z11printStringPKc>
    80001474:	00000613          	li	a2,0
    80001478:	00a00593          	li	a1,10
    8000147c:	00048513          	mv	a0,s1
    80001480:	00002097          	auipc	ra,0x2
    80001484:	eec080e7          	jalr	-276(ra) # 8000336c <_Z8printIntiii>
    80001488:	00008517          	auipc	a0,0x8
    8000148c:	fd050513          	addi	a0,a0,-48 # 80009458 <_ZTV8Consumer+0x168>
    80001490:	00002097          	auipc	ra,0x2
    80001494:	d2c080e7          	jalr	-724(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 6; i++) {
    80001498:	0014849b          	addiw	s1,s1,1
    8000149c:	0ff4f493          	andi	s1,s1,255
    800014a0:	00500793          	li	a5,5
    800014a4:	fc97f0e3          	bgeu	a5,s1,80001464 <_ZN7WorkerC11workerBodyCEPv+0x100>
    }

    printString("A finished!\n");
    800014a8:	00008517          	auipc	a0,0x8
    800014ac:	b8050513          	addi	a0,a0,-1152 # 80009028 <CONSOLE_STATUS+0x18>
    800014b0:	00002097          	auipc	ra,0x2
    800014b4:	d0c080e7          	jalr	-756(ra) # 800031bc <_Z11printStringPKc>
    finishedC = true;
    800014b8:	00100793          	li	a5,1
    800014bc:	0000a717          	auipc	a4,0xa
    800014c0:	24f702a3          	sb	a5,581(a4) # 8000b701 <_ZL9finishedC>
    thread_dispatch();
    800014c4:	00003097          	auipc	ra,0x3
    800014c8:	450080e7          	jalr	1104(ra) # 80004914 <_Z15thread_dispatchv>
}
    800014cc:	01813083          	ld	ra,24(sp)
    800014d0:	01013403          	ld	s0,16(sp)
    800014d4:	00813483          	ld	s1,8(sp)
    800014d8:	00013903          	ld	s2,0(sp)
    800014dc:	02010113          	addi	sp,sp,32
    800014e0:	00008067          	ret

00000000800014e4 <_ZN7WorkerD11workerBodyDEPv>:

void WorkerD::workerBodyD(void* arg) {
    800014e4:	fe010113          	addi	sp,sp,-32
    800014e8:	00113c23          	sd	ra,24(sp)
    800014ec:	00813823          	sd	s0,16(sp)
    800014f0:	00913423          	sd	s1,8(sp)
    800014f4:	01213023          	sd	s2,0(sp)
    800014f8:	02010413          	addi	s0,sp,32
    uint8 i = 10;
    800014fc:	00a00493          	li	s1,10
    80001500:	0400006f          	j	80001540 <_ZN7WorkerD11workerBodyDEPv+0x5c>
    for (; i < 13; i++) {
        printString("D: i="); printInt(i); printString("\n");
    80001504:	00008517          	auipc	a0,0x8
    80001508:	b7c50513          	addi	a0,a0,-1156 # 80009080 <CONSOLE_STATUS+0x70>
    8000150c:	00002097          	auipc	ra,0x2
    80001510:	cb0080e7          	jalr	-848(ra) # 800031bc <_Z11printStringPKc>
    80001514:	00000613          	li	a2,0
    80001518:	00a00593          	li	a1,10
    8000151c:	00048513          	mv	a0,s1
    80001520:	00002097          	auipc	ra,0x2
    80001524:	e4c080e7          	jalr	-436(ra) # 8000336c <_Z8printIntiii>
    80001528:	00008517          	auipc	a0,0x8
    8000152c:	f3050513          	addi	a0,a0,-208 # 80009458 <_ZTV8Consumer+0x168>
    80001530:	00002097          	auipc	ra,0x2
    80001534:	c8c080e7          	jalr	-884(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 13; i++) {
    80001538:	0014849b          	addiw	s1,s1,1
    8000153c:	0ff4f493          	andi	s1,s1,255
    80001540:	00c00793          	li	a5,12
    80001544:	fc97f0e3          	bgeu	a5,s1,80001504 <_ZN7WorkerD11workerBodyDEPv+0x20>
    }

    printString("D: dispatch\n");
    80001548:	00008517          	auipc	a0,0x8
    8000154c:	b4050513          	addi	a0,a0,-1216 # 80009088 <CONSOLE_STATUS+0x78>
    80001550:	00002097          	auipc	ra,0x2
    80001554:	c6c080e7          	jalr	-916(ra) # 800031bc <_Z11printStringPKc>
    __asm__ ("li t1, 5");
    80001558:	00500313          	li	t1,5
    thread_dispatch();
    8000155c:	00003097          	auipc	ra,0x3
    80001560:	3b8080e7          	jalr	952(ra) # 80004914 <_Z15thread_dispatchv>

    uint64 result = fibonacci(16);
    80001564:	01000513          	li	a0,16
    80001568:	00000097          	auipc	ra,0x0
    8000156c:	be8080e7          	jalr	-1048(ra) # 80001150 <_ZL9fibonaccim>
    80001570:	00050913          	mv	s2,a0
    printString("D: fibonaci="); printInt(result); printString("\n");
    80001574:	00008517          	auipc	a0,0x8
    80001578:	b2450513          	addi	a0,a0,-1244 # 80009098 <CONSOLE_STATUS+0x88>
    8000157c:	00002097          	auipc	ra,0x2
    80001580:	c40080e7          	jalr	-960(ra) # 800031bc <_Z11printStringPKc>
    80001584:	00000613          	li	a2,0
    80001588:	00a00593          	li	a1,10
    8000158c:	0009051b          	sext.w	a0,s2
    80001590:	00002097          	auipc	ra,0x2
    80001594:	ddc080e7          	jalr	-548(ra) # 8000336c <_Z8printIntiii>
    80001598:	00008517          	auipc	a0,0x8
    8000159c:	ec050513          	addi	a0,a0,-320 # 80009458 <_ZTV8Consumer+0x168>
    800015a0:	00002097          	auipc	ra,0x2
    800015a4:	c1c080e7          	jalr	-996(ra) # 800031bc <_Z11printStringPKc>
    800015a8:	0400006f          	j	800015e8 <_ZN7WorkerD11workerBodyDEPv+0x104>

    for (; i < 16; i++) {
        printString("D: i="); printInt(i); printString("\n");
    800015ac:	00008517          	auipc	a0,0x8
    800015b0:	ad450513          	addi	a0,a0,-1324 # 80009080 <CONSOLE_STATUS+0x70>
    800015b4:	00002097          	auipc	ra,0x2
    800015b8:	c08080e7          	jalr	-1016(ra) # 800031bc <_Z11printStringPKc>
    800015bc:	00000613          	li	a2,0
    800015c0:	00a00593          	li	a1,10
    800015c4:	00048513          	mv	a0,s1
    800015c8:	00002097          	auipc	ra,0x2
    800015cc:	da4080e7          	jalr	-604(ra) # 8000336c <_Z8printIntiii>
    800015d0:	00008517          	auipc	a0,0x8
    800015d4:	e8850513          	addi	a0,a0,-376 # 80009458 <_ZTV8Consumer+0x168>
    800015d8:	00002097          	auipc	ra,0x2
    800015dc:	be4080e7          	jalr	-1052(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 16; i++) {
    800015e0:	0014849b          	addiw	s1,s1,1
    800015e4:	0ff4f493          	andi	s1,s1,255
    800015e8:	00f00793          	li	a5,15
    800015ec:	fc97f0e3          	bgeu	a5,s1,800015ac <_ZN7WorkerD11workerBodyDEPv+0xc8>
    }

    printString("D finished!\n");
    800015f0:	00008517          	auipc	a0,0x8
    800015f4:	ab850513          	addi	a0,a0,-1352 # 800090a8 <CONSOLE_STATUS+0x98>
    800015f8:	00002097          	auipc	ra,0x2
    800015fc:	bc4080e7          	jalr	-1084(ra) # 800031bc <_Z11printStringPKc>
    finishedD = true;
    80001600:	00100793          	li	a5,1
    80001604:	0000a717          	auipc	a4,0xa
    80001608:	0ef70e23          	sb	a5,252(a4) # 8000b700 <_ZL9finishedD>
    thread_dispatch();
    8000160c:	00003097          	auipc	ra,0x3
    80001610:	308080e7          	jalr	776(ra) # 80004914 <_Z15thread_dispatchv>
}
    80001614:	01813083          	ld	ra,24(sp)
    80001618:	01013403          	ld	s0,16(sp)
    8000161c:	00813483          	ld	s1,8(sp)
    80001620:	00013903          	ld	s2,0(sp)
    80001624:	02010113          	addi	sp,sp,32
    80001628:	00008067          	ret

000000008000162c <_Z20Threads_CPP_API_testv>:


void Threads_CPP_API_test() {
    8000162c:	fc010113          	addi	sp,sp,-64
    80001630:	02113c23          	sd	ra,56(sp)
    80001634:	02813823          	sd	s0,48(sp)
    80001638:	02913423          	sd	s1,40(sp)
    8000163c:	03213023          	sd	s2,32(sp)
    80001640:	04010413          	addi	s0,sp,64
    Thread* threads[4];

    threads[0] = new WorkerA();
    80001644:	02000513          	li	a0,32
    80001648:	00004097          	auipc	ra,0x4
    8000164c:	f08080e7          	jalr	-248(ra) # 80005550 <_Znwm>
    80001650:	00050493          	mv	s1,a0
    WorkerA():Thread() {}
    80001654:	00004097          	auipc	ra,0x4
    80001658:	fe4080e7          	jalr	-28(ra) # 80005638 <_ZN6ThreadC1Ev>
    8000165c:	00008797          	auipc	a5,0x8
    80001660:	acc78793          	addi	a5,a5,-1332 # 80009128 <_ZTV7WorkerA+0x10>
    80001664:	00f4b023          	sd	a5,0(s1)
    threads[0] = new WorkerA();
    80001668:	fc943023          	sd	s1,-64(s0)
    printString("ThreadA created\n");
    8000166c:	00008517          	auipc	a0,0x8
    80001670:	a4c50513          	addi	a0,a0,-1460 # 800090b8 <CONSOLE_STATUS+0xa8>
    80001674:	00002097          	auipc	ra,0x2
    80001678:	b48080e7          	jalr	-1208(ra) # 800031bc <_Z11printStringPKc>

    threads[1] = new WorkerB();
    8000167c:	02000513          	li	a0,32
    80001680:	00004097          	auipc	ra,0x4
    80001684:	ed0080e7          	jalr	-304(ra) # 80005550 <_Znwm>
    80001688:	00050493          	mv	s1,a0
    WorkerB():Thread() {}
    8000168c:	00004097          	auipc	ra,0x4
    80001690:	fac080e7          	jalr	-84(ra) # 80005638 <_ZN6ThreadC1Ev>
    80001694:	00008797          	auipc	a5,0x8
    80001698:	abc78793          	addi	a5,a5,-1348 # 80009150 <_ZTV7WorkerB+0x10>
    8000169c:	00f4b023          	sd	a5,0(s1)
    threads[1] = new WorkerB();
    800016a0:	fc943423          	sd	s1,-56(s0)
    printString("ThreadB created\n");
    800016a4:	00008517          	auipc	a0,0x8
    800016a8:	a2c50513          	addi	a0,a0,-1492 # 800090d0 <CONSOLE_STATUS+0xc0>
    800016ac:	00002097          	auipc	ra,0x2
    800016b0:	b10080e7          	jalr	-1264(ra) # 800031bc <_Z11printStringPKc>

    threads[2] = new WorkerC();
    800016b4:	02000513          	li	a0,32
    800016b8:	00004097          	auipc	ra,0x4
    800016bc:	e98080e7          	jalr	-360(ra) # 80005550 <_Znwm>
    800016c0:	00050493          	mv	s1,a0
    WorkerC():Thread() {}
    800016c4:	00004097          	auipc	ra,0x4
    800016c8:	f74080e7          	jalr	-140(ra) # 80005638 <_ZN6ThreadC1Ev>
    800016cc:	00008797          	auipc	a5,0x8
    800016d0:	aac78793          	addi	a5,a5,-1364 # 80009178 <_ZTV7WorkerC+0x10>
    800016d4:	00f4b023          	sd	a5,0(s1)
    threads[2] = new WorkerC();
    800016d8:	fc943823          	sd	s1,-48(s0)
    printString("ThreadC created\n");
    800016dc:	00008517          	auipc	a0,0x8
    800016e0:	a0c50513          	addi	a0,a0,-1524 # 800090e8 <CONSOLE_STATUS+0xd8>
    800016e4:	00002097          	auipc	ra,0x2
    800016e8:	ad8080e7          	jalr	-1320(ra) # 800031bc <_Z11printStringPKc>

    threads[3] = new WorkerD();
    800016ec:	02000513          	li	a0,32
    800016f0:	00004097          	auipc	ra,0x4
    800016f4:	e60080e7          	jalr	-416(ra) # 80005550 <_Znwm>
    800016f8:	00050493          	mv	s1,a0
    WorkerD():Thread() {}
    800016fc:	00004097          	auipc	ra,0x4
    80001700:	f3c080e7          	jalr	-196(ra) # 80005638 <_ZN6ThreadC1Ev>
    80001704:	00008797          	auipc	a5,0x8
    80001708:	a9c78793          	addi	a5,a5,-1380 # 800091a0 <_ZTV7WorkerD+0x10>
    8000170c:	00f4b023          	sd	a5,0(s1)
    threads[3] = new WorkerD();
    80001710:	fc943c23          	sd	s1,-40(s0)
    printString("ThreadD created\n");
    80001714:	00008517          	auipc	a0,0x8
    80001718:	9ec50513          	addi	a0,a0,-1556 # 80009100 <CONSOLE_STATUS+0xf0>
    8000171c:	00002097          	auipc	ra,0x2
    80001720:	aa0080e7          	jalr	-1376(ra) # 800031bc <_Z11printStringPKc>

    for(int i=0; i<4; i++) {
    80001724:	00000493          	li	s1,0
    80001728:	00300793          	li	a5,3
    8000172c:	0297c663          	blt	a5,s1,80001758 <_Z20Threads_CPP_API_testv+0x12c>
        threads[i]->start();
    80001730:	00349793          	slli	a5,s1,0x3
    80001734:	fe040713          	addi	a4,s0,-32
    80001738:	00f707b3          	add	a5,a4,a5
    8000173c:	fe07b503          	ld	a0,-32(a5)
    80001740:	00004097          	auipc	ra,0x4
    80001744:	f28080e7          	jalr	-216(ra) # 80005668 <_ZN6Thread5startEv>
    for(int i=0; i<4; i++) {
    80001748:	0014849b          	addiw	s1,s1,1
    8000174c:	fddff06f          	j	80001728 <_Z20Threads_CPP_API_testv+0xfc>
    }

    while (!(finishedA && finishedB && finishedC && finishedD)) {
        Thread::dispatch();
    80001750:	00004097          	auipc	ra,0x4
    80001754:	f6c080e7          	jalr	-148(ra) # 800056bc <_ZN6Thread8dispatchEv>
    while (!(finishedA && finishedB && finishedC && finishedD)) {
    80001758:	0000a797          	auipc	a5,0xa
    8000175c:	fab7c783          	lbu	a5,-85(a5) # 8000b703 <_ZL9finishedA>
    80001760:	fe0788e3          	beqz	a5,80001750 <_Z20Threads_CPP_API_testv+0x124>
    80001764:	0000a797          	auipc	a5,0xa
    80001768:	f9e7c783          	lbu	a5,-98(a5) # 8000b702 <_ZL9finishedB>
    8000176c:	fe0782e3          	beqz	a5,80001750 <_Z20Threads_CPP_API_testv+0x124>
    80001770:	0000a797          	auipc	a5,0xa
    80001774:	f917c783          	lbu	a5,-111(a5) # 8000b701 <_ZL9finishedC>
    80001778:	fc078ce3          	beqz	a5,80001750 <_Z20Threads_CPP_API_testv+0x124>
    8000177c:	0000a797          	auipc	a5,0xa
    80001780:	f847c783          	lbu	a5,-124(a5) # 8000b700 <_ZL9finishedD>
    80001784:	fc0786e3          	beqz	a5,80001750 <_Z20Threads_CPP_API_testv+0x124>
    80001788:	fc040493          	addi	s1,s0,-64
    8000178c:	0080006f          	j	80001794 <_Z20Threads_CPP_API_testv+0x168>
    }

    for (auto thread: threads) { delete thread; }
    80001790:	00848493          	addi	s1,s1,8
    80001794:	fe040793          	addi	a5,s0,-32
    80001798:	08f48663          	beq	s1,a5,80001824 <_Z20Threads_CPP_API_testv+0x1f8>
    8000179c:	0004b503          	ld	a0,0(s1)
    800017a0:	fe0508e3          	beqz	a0,80001790 <_Z20Threads_CPP_API_testv+0x164>
    800017a4:	00053783          	ld	a5,0(a0)
    800017a8:	0087b783          	ld	a5,8(a5)
    800017ac:	000780e7          	jalr	a5
    800017b0:	fe1ff06f          	j	80001790 <_Z20Threads_CPP_API_testv+0x164>
    800017b4:	00050913          	mv	s2,a0
    threads[0] = new WorkerA();
    800017b8:	00048513          	mv	a0,s1
    800017bc:	00004097          	auipc	ra,0x4
    800017c0:	dbc080e7          	jalr	-580(ra) # 80005578 <_ZdlPv>
    800017c4:	00090513          	mv	a0,s2
    800017c8:	0000b097          	auipc	ra,0xb
    800017cc:	2f0080e7          	jalr	752(ra) # 8000cab8 <_Unwind_Resume>
    800017d0:	00050913          	mv	s2,a0
    threads[1] = new WorkerB();
    800017d4:	00048513          	mv	a0,s1
    800017d8:	00004097          	auipc	ra,0x4
    800017dc:	da0080e7          	jalr	-608(ra) # 80005578 <_ZdlPv>
    800017e0:	00090513          	mv	a0,s2
    800017e4:	0000b097          	auipc	ra,0xb
    800017e8:	2d4080e7          	jalr	724(ra) # 8000cab8 <_Unwind_Resume>
    800017ec:	00050913          	mv	s2,a0
    threads[2] = new WorkerC();
    800017f0:	00048513          	mv	a0,s1
    800017f4:	00004097          	auipc	ra,0x4
    800017f8:	d84080e7          	jalr	-636(ra) # 80005578 <_ZdlPv>
    800017fc:	00090513          	mv	a0,s2
    80001800:	0000b097          	auipc	ra,0xb
    80001804:	2b8080e7          	jalr	696(ra) # 8000cab8 <_Unwind_Resume>
    80001808:	00050913          	mv	s2,a0
    threads[3] = new WorkerD();
    8000180c:	00048513          	mv	a0,s1
    80001810:	00004097          	auipc	ra,0x4
    80001814:	d68080e7          	jalr	-664(ra) # 80005578 <_ZdlPv>
    80001818:	00090513          	mv	a0,s2
    8000181c:	0000b097          	auipc	ra,0xb
    80001820:	29c080e7          	jalr	668(ra) # 8000cab8 <_Unwind_Resume>
}
    80001824:	03813083          	ld	ra,56(sp)
    80001828:	03013403          	ld	s0,48(sp)
    8000182c:	02813483          	ld	s1,40(sp)
    80001830:	02013903          	ld	s2,32(sp)
    80001834:	04010113          	addi	sp,sp,64
    80001838:	00008067          	ret

000000008000183c <_ZN7WorkerAD1Ev>:
class WorkerA: public Thread {
    8000183c:	ff010113          	addi	sp,sp,-16
    80001840:	00113423          	sd	ra,8(sp)
    80001844:	00813023          	sd	s0,0(sp)
    80001848:	01010413          	addi	s0,sp,16
    8000184c:	00008797          	auipc	a5,0x8
    80001850:	8dc78793          	addi	a5,a5,-1828 # 80009128 <_ZTV7WorkerA+0x10>
    80001854:	00f53023          	sd	a5,0(a0)
    80001858:	00004097          	auipc	ra,0x4
    8000185c:	c20080e7          	jalr	-992(ra) # 80005478 <_ZN6ThreadD1Ev>
    80001860:	00813083          	ld	ra,8(sp)
    80001864:	00013403          	ld	s0,0(sp)
    80001868:	01010113          	addi	sp,sp,16
    8000186c:	00008067          	ret

0000000080001870 <_ZN7WorkerAD0Ev>:
    80001870:	fe010113          	addi	sp,sp,-32
    80001874:	00113c23          	sd	ra,24(sp)
    80001878:	00813823          	sd	s0,16(sp)
    8000187c:	00913423          	sd	s1,8(sp)
    80001880:	02010413          	addi	s0,sp,32
    80001884:	00050493          	mv	s1,a0
    80001888:	00008797          	auipc	a5,0x8
    8000188c:	8a078793          	addi	a5,a5,-1888 # 80009128 <_ZTV7WorkerA+0x10>
    80001890:	00f53023          	sd	a5,0(a0)
    80001894:	00004097          	auipc	ra,0x4
    80001898:	be4080e7          	jalr	-1052(ra) # 80005478 <_ZN6ThreadD1Ev>
    8000189c:	00048513          	mv	a0,s1
    800018a0:	00004097          	auipc	ra,0x4
    800018a4:	cd8080e7          	jalr	-808(ra) # 80005578 <_ZdlPv>
    800018a8:	01813083          	ld	ra,24(sp)
    800018ac:	01013403          	ld	s0,16(sp)
    800018b0:	00813483          	ld	s1,8(sp)
    800018b4:	02010113          	addi	sp,sp,32
    800018b8:	00008067          	ret

00000000800018bc <_ZN7WorkerBD1Ev>:
class WorkerB: public Thread {
    800018bc:	ff010113          	addi	sp,sp,-16
    800018c0:	00113423          	sd	ra,8(sp)
    800018c4:	00813023          	sd	s0,0(sp)
    800018c8:	01010413          	addi	s0,sp,16
    800018cc:	00008797          	auipc	a5,0x8
    800018d0:	88478793          	addi	a5,a5,-1916 # 80009150 <_ZTV7WorkerB+0x10>
    800018d4:	00f53023          	sd	a5,0(a0)
    800018d8:	00004097          	auipc	ra,0x4
    800018dc:	ba0080e7          	jalr	-1120(ra) # 80005478 <_ZN6ThreadD1Ev>
    800018e0:	00813083          	ld	ra,8(sp)
    800018e4:	00013403          	ld	s0,0(sp)
    800018e8:	01010113          	addi	sp,sp,16
    800018ec:	00008067          	ret

00000000800018f0 <_ZN7WorkerBD0Ev>:
    800018f0:	fe010113          	addi	sp,sp,-32
    800018f4:	00113c23          	sd	ra,24(sp)
    800018f8:	00813823          	sd	s0,16(sp)
    800018fc:	00913423          	sd	s1,8(sp)
    80001900:	02010413          	addi	s0,sp,32
    80001904:	00050493          	mv	s1,a0
    80001908:	00008797          	auipc	a5,0x8
    8000190c:	84878793          	addi	a5,a5,-1976 # 80009150 <_ZTV7WorkerB+0x10>
    80001910:	00f53023          	sd	a5,0(a0)
    80001914:	00004097          	auipc	ra,0x4
    80001918:	b64080e7          	jalr	-1180(ra) # 80005478 <_ZN6ThreadD1Ev>
    8000191c:	00048513          	mv	a0,s1
    80001920:	00004097          	auipc	ra,0x4
    80001924:	c58080e7          	jalr	-936(ra) # 80005578 <_ZdlPv>
    80001928:	01813083          	ld	ra,24(sp)
    8000192c:	01013403          	ld	s0,16(sp)
    80001930:	00813483          	ld	s1,8(sp)
    80001934:	02010113          	addi	sp,sp,32
    80001938:	00008067          	ret

000000008000193c <_ZN7WorkerCD1Ev>:
class WorkerC: public Thread {
    8000193c:	ff010113          	addi	sp,sp,-16
    80001940:	00113423          	sd	ra,8(sp)
    80001944:	00813023          	sd	s0,0(sp)
    80001948:	01010413          	addi	s0,sp,16
    8000194c:	00008797          	auipc	a5,0x8
    80001950:	82c78793          	addi	a5,a5,-2004 # 80009178 <_ZTV7WorkerC+0x10>
    80001954:	00f53023          	sd	a5,0(a0)
    80001958:	00004097          	auipc	ra,0x4
    8000195c:	b20080e7          	jalr	-1248(ra) # 80005478 <_ZN6ThreadD1Ev>
    80001960:	00813083          	ld	ra,8(sp)
    80001964:	00013403          	ld	s0,0(sp)
    80001968:	01010113          	addi	sp,sp,16
    8000196c:	00008067          	ret

0000000080001970 <_ZN7WorkerCD0Ev>:
    80001970:	fe010113          	addi	sp,sp,-32
    80001974:	00113c23          	sd	ra,24(sp)
    80001978:	00813823          	sd	s0,16(sp)
    8000197c:	00913423          	sd	s1,8(sp)
    80001980:	02010413          	addi	s0,sp,32
    80001984:	00050493          	mv	s1,a0
    80001988:	00007797          	auipc	a5,0x7
    8000198c:	7f078793          	addi	a5,a5,2032 # 80009178 <_ZTV7WorkerC+0x10>
    80001990:	00f53023          	sd	a5,0(a0)
    80001994:	00004097          	auipc	ra,0x4
    80001998:	ae4080e7          	jalr	-1308(ra) # 80005478 <_ZN6ThreadD1Ev>
    8000199c:	00048513          	mv	a0,s1
    800019a0:	00004097          	auipc	ra,0x4
    800019a4:	bd8080e7          	jalr	-1064(ra) # 80005578 <_ZdlPv>
    800019a8:	01813083          	ld	ra,24(sp)
    800019ac:	01013403          	ld	s0,16(sp)
    800019b0:	00813483          	ld	s1,8(sp)
    800019b4:	02010113          	addi	sp,sp,32
    800019b8:	00008067          	ret

00000000800019bc <_ZN7WorkerDD1Ev>:
class WorkerD: public Thread {
    800019bc:	ff010113          	addi	sp,sp,-16
    800019c0:	00113423          	sd	ra,8(sp)
    800019c4:	00813023          	sd	s0,0(sp)
    800019c8:	01010413          	addi	s0,sp,16
    800019cc:	00007797          	auipc	a5,0x7
    800019d0:	7d478793          	addi	a5,a5,2004 # 800091a0 <_ZTV7WorkerD+0x10>
    800019d4:	00f53023          	sd	a5,0(a0)
    800019d8:	00004097          	auipc	ra,0x4
    800019dc:	aa0080e7          	jalr	-1376(ra) # 80005478 <_ZN6ThreadD1Ev>
    800019e0:	00813083          	ld	ra,8(sp)
    800019e4:	00013403          	ld	s0,0(sp)
    800019e8:	01010113          	addi	sp,sp,16
    800019ec:	00008067          	ret

00000000800019f0 <_ZN7WorkerDD0Ev>:
    800019f0:	fe010113          	addi	sp,sp,-32
    800019f4:	00113c23          	sd	ra,24(sp)
    800019f8:	00813823          	sd	s0,16(sp)
    800019fc:	00913423          	sd	s1,8(sp)
    80001a00:	02010413          	addi	s0,sp,32
    80001a04:	00050493          	mv	s1,a0
    80001a08:	00007797          	auipc	a5,0x7
    80001a0c:	79878793          	addi	a5,a5,1944 # 800091a0 <_ZTV7WorkerD+0x10>
    80001a10:	00f53023          	sd	a5,0(a0)
    80001a14:	00004097          	auipc	ra,0x4
    80001a18:	a64080e7          	jalr	-1436(ra) # 80005478 <_ZN6ThreadD1Ev>
    80001a1c:	00048513          	mv	a0,s1
    80001a20:	00004097          	auipc	ra,0x4
    80001a24:	b58080e7          	jalr	-1192(ra) # 80005578 <_ZdlPv>
    80001a28:	01813083          	ld	ra,24(sp)
    80001a2c:	01013403          	ld	s0,16(sp)
    80001a30:	00813483          	ld	s1,8(sp)
    80001a34:	02010113          	addi	sp,sp,32
    80001a38:	00008067          	ret

0000000080001a3c <_ZN7WorkerA3runEv>:
    void run() override {
    80001a3c:	ff010113          	addi	sp,sp,-16
    80001a40:	00113423          	sd	ra,8(sp)
    80001a44:	00813023          	sd	s0,0(sp)
    80001a48:	01010413          	addi	s0,sp,16
        workerBodyA(nullptr);
    80001a4c:	00000593          	li	a1,0
    80001a50:	fffff097          	auipc	ra,0xfffff
    80001a54:	774080e7          	jalr	1908(ra) # 800011c4 <_ZN7WorkerA11workerBodyAEPv>
    }
    80001a58:	00813083          	ld	ra,8(sp)
    80001a5c:	00013403          	ld	s0,0(sp)
    80001a60:	01010113          	addi	sp,sp,16
    80001a64:	00008067          	ret

0000000080001a68 <_ZN7WorkerB3runEv>:
    void run() override {
    80001a68:	ff010113          	addi	sp,sp,-16
    80001a6c:	00113423          	sd	ra,8(sp)
    80001a70:	00813023          	sd	s0,0(sp)
    80001a74:	01010413          	addi	s0,sp,16
        workerBodyB(nullptr);
    80001a78:	00000593          	li	a1,0
    80001a7c:	00000097          	auipc	ra,0x0
    80001a80:	814080e7          	jalr	-2028(ra) # 80001290 <_ZN7WorkerB11workerBodyBEPv>
    }
    80001a84:	00813083          	ld	ra,8(sp)
    80001a88:	00013403          	ld	s0,0(sp)
    80001a8c:	01010113          	addi	sp,sp,16
    80001a90:	00008067          	ret

0000000080001a94 <_ZN7WorkerC3runEv>:
    void run() override {
    80001a94:	ff010113          	addi	sp,sp,-16
    80001a98:	00113423          	sd	ra,8(sp)
    80001a9c:	00813023          	sd	s0,0(sp)
    80001aa0:	01010413          	addi	s0,sp,16
        workerBodyC(nullptr);
    80001aa4:	00000593          	li	a1,0
    80001aa8:	00000097          	auipc	ra,0x0
    80001aac:	8bc080e7          	jalr	-1860(ra) # 80001364 <_ZN7WorkerC11workerBodyCEPv>
    }
    80001ab0:	00813083          	ld	ra,8(sp)
    80001ab4:	00013403          	ld	s0,0(sp)
    80001ab8:	01010113          	addi	sp,sp,16
    80001abc:	00008067          	ret

0000000080001ac0 <_ZN7WorkerD3runEv>:
    void run() override {
    80001ac0:	ff010113          	addi	sp,sp,-16
    80001ac4:	00113423          	sd	ra,8(sp)
    80001ac8:	00813023          	sd	s0,0(sp)
    80001acc:	01010413          	addi	s0,sp,16
        workerBodyD(nullptr);
    80001ad0:	00000593          	li	a1,0
    80001ad4:	00000097          	auipc	ra,0x0
    80001ad8:	a10080e7          	jalr	-1520(ra) # 800014e4 <_ZN7WorkerD11workerBodyDEPv>
    }
    80001adc:	00813083          	ld	ra,8(sp)
    80001ae0:	00013403          	ld	s0,0(sp)
    80001ae4:	01010113          	addi	sp,sp,16
    80001ae8:	00008067          	ret

0000000080001aec <_Z20testConsumerProducerv>:

        td->sem->signal();
    }
};

void testConsumerProducer() {
    80001aec:	f8010113          	addi	sp,sp,-128
    80001af0:	06113c23          	sd	ra,120(sp)
    80001af4:	06813823          	sd	s0,112(sp)
    80001af8:	06913423          	sd	s1,104(sp)
    80001afc:	07213023          	sd	s2,96(sp)
    80001b00:	05313c23          	sd	s3,88(sp)
    80001b04:	05413823          	sd	s4,80(sp)
    80001b08:	05513423          	sd	s5,72(sp)
    80001b0c:	05613023          	sd	s6,64(sp)
    80001b10:	03713c23          	sd	s7,56(sp)
    80001b14:	03813823          	sd	s8,48(sp)
    80001b18:	03913423          	sd	s9,40(sp)
    80001b1c:	08010413          	addi	s0,sp,128
    delete waitForAll;
    for (int i = 0; i < threadNum; i++) {
        delete producers[i];
    }
    delete consumer;
    delete buffer;
    80001b20:	00010c13          	mv	s8,sp
    printString("Unesite broj proizvodjaca?\n");
    80001b24:	00007517          	auipc	a0,0x7
    80001b28:	69450513          	addi	a0,a0,1684 # 800091b8 <_ZTV7WorkerD+0x28>
    80001b2c:	00001097          	auipc	ra,0x1
    80001b30:	690080e7          	jalr	1680(ra) # 800031bc <_Z11printStringPKc>
    getString(input, 30);
    80001b34:	01e00593          	li	a1,30
    80001b38:	f8040513          	addi	a0,s0,-128
    80001b3c:	00001097          	auipc	ra,0x1
    80001b40:	708080e7          	jalr	1800(ra) # 80003244 <_Z9getStringPci>
    threadNum = stringToInt(input);
    80001b44:	f8040513          	addi	a0,s0,-128
    80001b48:	00001097          	auipc	ra,0x1
    80001b4c:	7d4080e7          	jalr	2004(ra) # 8000331c <_Z11stringToIntPKc>
    80001b50:	00050993          	mv	s3,a0
    printString("Unesite velicinu bafera?\n");
    80001b54:	00007517          	auipc	a0,0x7
    80001b58:	68450513          	addi	a0,a0,1668 # 800091d8 <_ZTV7WorkerD+0x48>
    80001b5c:	00001097          	auipc	ra,0x1
    80001b60:	660080e7          	jalr	1632(ra) # 800031bc <_Z11printStringPKc>
    getString(input, 30);
    80001b64:	01e00593          	li	a1,30
    80001b68:	f8040513          	addi	a0,s0,-128
    80001b6c:	00001097          	auipc	ra,0x1
    80001b70:	6d8080e7          	jalr	1752(ra) # 80003244 <_Z9getStringPci>
    n = stringToInt(input);
    80001b74:	f8040513          	addi	a0,s0,-128
    80001b78:	00001097          	auipc	ra,0x1
    80001b7c:	7a4080e7          	jalr	1956(ra) # 8000331c <_Z11stringToIntPKc>
    80001b80:	00050493          	mv	s1,a0
    printString("Broj proizvodjaca ");
    80001b84:	00007517          	auipc	a0,0x7
    80001b88:	67450513          	addi	a0,a0,1652 # 800091f8 <_ZTV7WorkerD+0x68>
    80001b8c:	00001097          	auipc	ra,0x1
    80001b90:	630080e7          	jalr	1584(ra) # 800031bc <_Z11printStringPKc>
    printInt(threadNum);
    80001b94:	00000613          	li	a2,0
    80001b98:	00a00593          	li	a1,10
    80001b9c:	00098513          	mv	a0,s3
    80001ba0:	00001097          	auipc	ra,0x1
    80001ba4:	7cc080e7          	jalr	1996(ra) # 8000336c <_Z8printIntiii>
    printString(" i velicina bafera ");
    80001ba8:	00007517          	auipc	a0,0x7
    80001bac:	66850513          	addi	a0,a0,1640 # 80009210 <_ZTV7WorkerD+0x80>
    80001bb0:	00001097          	auipc	ra,0x1
    80001bb4:	60c080e7          	jalr	1548(ra) # 800031bc <_Z11printStringPKc>
    printInt(n);
    80001bb8:	00000613          	li	a2,0
    80001bbc:	00a00593          	li	a1,10
    80001bc0:	00048513          	mv	a0,s1
    80001bc4:	00001097          	auipc	ra,0x1
    80001bc8:	7a8080e7          	jalr	1960(ra) # 8000336c <_Z8printIntiii>
    printString(".\n");
    80001bcc:	00007517          	auipc	a0,0x7
    80001bd0:	65c50513          	addi	a0,a0,1628 # 80009228 <_ZTV7WorkerD+0x98>
    80001bd4:	00001097          	auipc	ra,0x1
    80001bd8:	5e8080e7          	jalr	1512(ra) # 800031bc <_Z11printStringPKc>
    if (threadNum > n) {
    80001bdc:	0334c463          	blt	s1,s3,80001c04 <_Z20testConsumerProducerv+0x118>
    } else if (threadNum < 1) {
    80001be0:	03305c63          	blez	s3,80001c18 <_Z20testConsumerProducerv+0x12c>
    BufferCPP *buffer = new BufferCPP(n);
    80001be4:	03800513          	li	a0,56
    80001be8:	00004097          	auipc	ra,0x4
    80001bec:	968080e7          	jalr	-1688(ra) # 80005550 <_Znwm>
    80001bf0:	00050a93          	mv	s5,a0
    80001bf4:	00048593          	mv	a1,s1
    80001bf8:	00002097          	auipc	ra,0x2
    80001bfc:	894080e7          	jalr	-1900(ra) # 8000348c <_ZN9BufferCPPC1Ei>
    80001c00:	0300006f          	j	80001c30 <_Z20testConsumerProducerv+0x144>
        printString("Broj proizvodjaca ne sme biti manji od velicine bafera!\n");
    80001c04:	00007517          	auipc	a0,0x7
    80001c08:	62c50513          	addi	a0,a0,1580 # 80009230 <_ZTV7WorkerD+0xa0>
    80001c0c:	00001097          	auipc	ra,0x1
    80001c10:	5b0080e7          	jalr	1456(ra) # 800031bc <_Z11printStringPKc>
        return;
    80001c14:	0140006f          	j	80001c28 <_Z20testConsumerProducerv+0x13c>
        printString("Broj proizvodjaca mora biti veci od nula!\n");
    80001c18:	00007517          	auipc	a0,0x7
    80001c1c:	65850513          	addi	a0,a0,1624 # 80009270 <_ZTV7WorkerD+0xe0>
    80001c20:	00001097          	auipc	ra,0x1
    80001c24:	59c080e7          	jalr	1436(ra) # 800031bc <_Z11printStringPKc>
        return;
    80001c28:	000c0113          	mv	sp,s8
    80001c2c:	2140006f          	j	80001e40 <_Z20testConsumerProducerv+0x354>
    waitForAll = new Semaphore(0);
    80001c30:	01000513          	li	a0,16
    80001c34:	00004097          	auipc	ra,0x4
    80001c38:	91c080e7          	jalr	-1764(ra) # 80005550 <_Znwm>
    80001c3c:	00050913          	mv	s2,a0
    80001c40:	00000593          	li	a1,0
    80001c44:	00004097          	auipc	ra,0x4
    80001c48:	ac8080e7          	jalr	-1336(ra) # 8000570c <_ZN9SemaphoreC1Ej>
    80001c4c:	0000a797          	auipc	a5,0xa
    80001c50:	ad27b223          	sd	s2,-1340(a5) # 8000b710 <_ZL10waitForAll>
    Thread *producers[threadNum];
    80001c54:	00399793          	slli	a5,s3,0x3
    80001c58:	00f78793          	addi	a5,a5,15
    80001c5c:	ff07f793          	andi	a5,a5,-16
    80001c60:	40f10133          	sub	sp,sp,a5
    80001c64:	00010a13          	mv	s4,sp
    thread_data threadData[threadNum + 1];
    80001c68:	0019871b          	addiw	a4,s3,1
    80001c6c:	00171793          	slli	a5,a4,0x1
    80001c70:	00e787b3          	add	a5,a5,a4
    80001c74:	00379793          	slli	a5,a5,0x3
    80001c78:	00f78793          	addi	a5,a5,15
    80001c7c:	ff07f793          	andi	a5,a5,-16
    80001c80:	40f10133          	sub	sp,sp,a5
    80001c84:	00010b13          	mv	s6,sp
    threadData[threadNum].id = threadNum;
    80001c88:	00199493          	slli	s1,s3,0x1
    80001c8c:	013484b3          	add	s1,s1,s3
    80001c90:	00349493          	slli	s1,s1,0x3
    80001c94:	009b04b3          	add	s1,s6,s1
    80001c98:	0134a023          	sw	s3,0(s1)
    threadData[threadNum].buffer = buffer;
    80001c9c:	0154b423          	sd	s5,8(s1)
    threadData[threadNum].sem = waitForAll;
    80001ca0:	0124b823          	sd	s2,16(s1)
    Thread *consumer = new Consumer(&threadData[threadNum]);
    80001ca4:	02800513          	li	a0,40
    80001ca8:	00004097          	auipc	ra,0x4
    80001cac:	8a8080e7          	jalr	-1880(ra) # 80005550 <_Znwm>
    80001cb0:	00050b93          	mv	s7,a0
    Consumer(thread_data *_td) : Thread(), td(_td) {}
    80001cb4:	00004097          	auipc	ra,0x4
    80001cb8:	984080e7          	jalr	-1660(ra) # 80005638 <_ZN6ThreadC1Ev>
    80001cbc:	00007797          	auipc	a5,0x7
    80001cc0:	64478793          	addi	a5,a5,1604 # 80009300 <_ZTV8Consumer+0x10>
    80001cc4:	00fbb023          	sd	a5,0(s7)
    80001cc8:	029bb023          	sd	s1,32(s7)
    consumer->start();
    80001ccc:	000b8513          	mv	a0,s7
    80001cd0:	00004097          	auipc	ra,0x4
    80001cd4:	998080e7          	jalr	-1640(ra) # 80005668 <_ZN6Thread5startEv>
    threadData[0].id = 0;
    80001cd8:	000b2023          	sw	zero,0(s6)
    threadData[0].buffer = buffer;
    80001cdc:	015b3423          	sd	s5,8(s6)
    threadData[0].sem = waitForAll;
    80001ce0:	0000a797          	auipc	a5,0xa
    80001ce4:	a307b783          	ld	a5,-1488(a5) # 8000b710 <_ZL10waitForAll>
    80001ce8:	00fb3823          	sd	a5,16(s6)
    producers[0] = new ProducerKeyborad(&threadData[0]);
    80001cec:	02800513          	li	a0,40
    80001cf0:	00004097          	auipc	ra,0x4
    80001cf4:	860080e7          	jalr	-1952(ra) # 80005550 <_Znwm>
    80001cf8:	00050493          	mv	s1,a0
    ProducerKeyborad(thread_data *_td) : Thread(), td(_td) {}
    80001cfc:	00004097          	auipc	ra,0x4
    80001d00:	93c080e7          	jalr	-1732(ra) # 80005638 <_ZN6ThreadC1Ev>
    80001d04:	00007797          	auipc	a5,0x7
    80001d08:	5ac78793          	addi	a5,a5,1452 # 800092b0 <_ZTV16ProducerKeyborad+0x10>
    80001d0c:	00f4b023          	sd	a5,0(s1)
    80001d10:	0364b023          	sd	s6,32(s1)
    producers[0] = new ProducerKeyborad(&threadData[0]);
    80001d14:	009a3023          	sd	s1,0(s4)
    producers[0]->start();
    80001d18:	00048513          	mv	a0,s1
    80001d1c:	00004097          	auipc	ra,0x4
    80001d20:	94c080e7          	jalr	-1716(ra) # 80005668 <_ZN6Thread5startEv>
    for (int i = 1; i < threadNum; i++) {
    80001d24:	00100913          	li	s2,1
    80001d28:	0300006f          	j	80001d58 <_Z20testConsumerProducerv+0x26c>
    Producer(thread_data *_td) : Thread(), td(_td) {}
    80001d2c:	00007797          	auipc	a5,0x7
    80001d30:	5ac78793          	addi	a5,a5,1452 # 800092d8 <_ZTV8Producer+0x10>
    80001d34:	00fcb023          	sd	a5,0(s9)
    80001d38:	029cb023          	sd	s1,32(s9)
        producers[i] = new Producer(&threadData[i]);
    80001d3c:	00391793          	slli	a5,s2,0x3
    80001d40:	00fa07b3          	add	a5,s4,a5
    80001d44:	0197b023          	sd	s9,0(a5)
        producers[i]->start();
    80001d48:	000c8513          	mv	a0,s9
    80001d4c:	00004097          	auipc	ra,0x4
    80001d50:	91c080e7          	jalr	-1764(ra) # 80005668 <_ZN6Thread5startEv>
    for (int i = 1; i < threadNum; i++) {
    80001d54:	0019091b          	addiw	s2,s2,1
    80001d58:	05395263          	bge	s2,s3,80001d9c <_Z20testConsumerProducerv+0x2b0>
        threadData[i].id = i;
    80001d5c:	00191493          	slli	s1,s2,0x1
    80001d60:	012484b3          	add	s1,s1,s2
    80001d64:	00349493          	slli	s1,s1,0x3
    80001d68:	009b04b3          	add	s1,s6,s1
    80001d6c:	0124a023          	sw	s2,0(s1)
        threadData[i].buffer = buffer;
    80001d70:	0154b423          	sd	s5,8(s1)
        threadData[i].sem = waitForAll;
    80001d74:	0000a797          	auipc	a5,0xa
    80001d78:	99c7b783          	ld	a5,-1636(a5) # 8000b710 <_ZL10waitForAll>
    80001d7c:	00f4b823          	sd	a5,16(s1)
        producers[i] = new Producer(&threadData[i]);
    80001d80:	02800513          	li	a0,40
    80001d84:	00003097          	auipc	ra,0x3
    80001d88:	7cc080e7          	jalr	1996(ra) # 80005550 <_Znwm>
    80001d8c:	00050c93          	mv	s9,a0
    Producer(thread_data *_td) : Thread(), td(_td) {}
    80001d90:	00004097          	auipc	ra,0x4
    80001d94:	8a8080e7          	jalr	-1880(ra) # 80005638 <_ZN6ThreadC1Ev>
    80001d98:	f95ff06f          	j	80001d2c <_Z20testConsumerProducerv+0x240>
    Thread::dispatch();
    80001d9c:	00004097          	auipc	ra,0x4
    80001da0:	920080e7          	jalr	-1760(ra) # 800056bc <_ZN6Thread8dispatchEv>
    for (int i = 0; i <= threadNum; i++) {
    80001da4:	00000493          	li	s1,0
    80001da8:	0099ce63          	blt	s3,s1,80001dc4 <_Z20testConsumerProducerv+0x2d8>
        waitForAll->wait();
    80001dac:	0000a517          	auipc	a0,0xa
    80001db0:	96453503          	ld	a0,-1692(a0) # 8000b710 <_ZL10waitForAll>
    80001db4:	00004097          	auipc	ra,0x4
    80001db8:	994080e7          	jalr	-1644(ra) # 80005748 <_ZN9Semaphore4waitEv>
    for (int i = 0; i <= threadNum; i++) {
    80001dbc:	0014849b          	addiw	s1,s1,1
    80001dc0:	fe9ff06f          	j	80001da8 <_Z20testConsumerProducerv+0x2bc>
    delete waitForAll;
    80001dc4:	0000a517          	auipc	a0,0xa
    80001dc8:	94c53503          	ld	a0,-1716(a0) # 8000b710 <_ZL10waitForAll>
    80001dcc:	00050863          	beqz	a0,80001ddc <_Z20testConsumerProducerv+0x2f0>
    80001dd0:	00053783          	ld	a5,0(a0)
    80001dd4:	0087b783          	ld	a5,8(a5)
    80001dd8:	000780e7          	jalr	a5
    for (int i = 0; i <= threadNum; i++) {
    80001ddc:	00000493          	li	s1,0
    80001de0:	0080006f          	j	80001de8 <_Z20testConsumerProducerv+0x2fc>
    for (int i = 0; i < threadNum; i++) {
    80001de4:	0014849b          	addiw	s1,s1,1
    80001de8:	0334d263          	bge	s1,s3,80001e0c <_Z20testConsumerProducerv+0x320>
        delete producers[i];
    80001dec:	00349793          	slli	a5,s1,0x3
    80001df0:	00fa07b3          	add	a5,s4,a5
    80001df4:	0007b503          	ld	a0,0(a5)
    80001df8:	fe0506e3          	beqz	a0,80001de4 <_Z20testConsumerProducerv+0x2f8>
    80001dfc:	00053783          	ld	a5,0(a0)
    80001e00:	0087b783          	ld	a5,8(a5)
    80001e04:	000780e7          	jalr	a5
    80001e08:	fddff06f          	j	80001de4 <_Z20testConsumerProducerv+0x2f8>
    delete consumer;
    80001e0c:	000b8a63          	beqz	s7,80001e20 <_Z20testConsumerProducerv+0x334>
    80001e10:	000bb783          	ld	a5,0(s7)
    80001e14:	0087b783          	ld	a5,8(a5)
    80001e18:	000b8513          	mv	a0,s7
    80001e1c:	000780e7          	jalr	a5
    delete buffer;
    80001e20:	000a8e63          	beqz	s5,80001e3c <_Z20testConsumerProducerv+0x350>
    80001e24:	000a8513          	mv	a0,s5
    80001e28:	00002097          	auipc	ra,0x2
    80001e2c:	95c080e7          	jalr	-1700(ra) # 80003784 <_ZN9BufferCPPD1Ev>
    80001e30:	000a8513          	mv	a0,s5
    80001e34:	00003097          	auipc	ra,0x3
    80001e38:	744080e7          	jalr	1860(ra) # 80005578 <_ZdlPv>
    80001e3c:	000c0113          	mv	sp,s8
}
    80001e40:	f8040113          	addi	sp,s0,-128
    80001e44:	07813083          	ld	ra,120(sp)
    80001e48:	07013403          	ld	s0,112(sp)
    80001e4c:	06813483          	ld	s1,104(sp)
    80001e50:	06013903          	ld	s2,96(sp)
    80001e54:	05813983          	ld	s3,88(sp)
    80001e58:	05013a03          	ld	s4,80(sp)
    80001e5c:	04813a83          	ld	s5,72(sp)
    80001e60:	04013b03          	ld	s6,64(sp)
    80001e64:	03813b83          	ld	s7,56(sp)
    80001e68:	03013c03          	ld	s8,48(sp)
    80001e6c:	02813c83          	ld	s9,40(sp)
    80001e70:	08010113          	addi	sp,sp,128
    80001e74:	00008067          	ret
    80001e78:	00050493          	mv	s1,a0
    BufferCPP *buffer = new BufferCPP(n);
    80001e7c:	000a8513          	mv	a0,s5
    80001e80:	00003097          	auipc	ra,0x3
    80001e84:	6f8080e7          	jalr	1784(ra) # 80005578 <_ZdlPv>
    80001e88:	00048513          	mv	a0,s1
    80001e8c:	0000b097          	auipc	ra,0xb
    80001e90:	c2c080e7          	jalr	-980(ra) # 8000cab8 <_Unwind_Resume>
    80001e94:	00050493          	mv	s1,a0
    waitForAll = new Semaphore(0);
    80001e98:	00090513          	mv	a0,s2
    80001e9c:	00003097          	auipc	ra,0x3
    80001ea0:	6dc080e7          	jalr	1756(ra) # 80005578 <_ZdlPv>
    80001ea4:	00048513          	mv	a0,s1
    80001ea8:	0000b097          	auipc	ra,0xb
    80001eac:	c10080e7          	jalr	-1008(ra) # 8000cab8 <_Unwind_Resume>
    80001eb0:	00050493          	mv	s1,a0
    Thread *consumer = new Consumer(&threadData[threadNum]);
    80001eb4:	000b8513          	mv	a0,s7
    80001eb8:	00003097          	auipc	ra,0x3
    80001ebc:	6c0080e7          	jalr	1728(ra) # 80005578 <_ZdlPv>
    80001ec0:	00048513          	mv	a0,s1
    80001ec4:	0000b097          	auipc	ra,0xb
    80001ec8:	bf4080e7          	jalr	-1036(ra) # 8000cab8 <_Unwind_Resume>
    80001ecc:	00050913          	mv	s2,a0
    producers[0] = new ProducerKeyborad(&threadData[0]);
    80001ed0:	00048513          	mv	a0,s1
    80001ed4:	00003097          	auipc	ra,0x3
    80001ed8:	6a4080e7          	jalr	1700(ra) # 80005578 <_ZdlPv>
    80001edc:	00090513          	mv	a0,s2
    80001ee0:	0000b097          	auipc	ra,0xb
    80001ee4:	bd8080e7          	jalr	-1064(ra) # 8000cab8 <_Unwind_Resume>
    80001ee8:	00050493          	mv	s1,a0
        producers[i] = new Producer(&threadData[i]);
    80001eec:	000c8513          	mv	a0,s9
    80001ef0:	00003097          	auipc	ra,0x3
    80001ef4:	688080e7          	jalr	1672(ra) # 80005578 <_ZdlPv>
    80001ef8:	00048513          	mv	a0,s1
    80001efc:	0000b097          	auipc	ra,0xb
    80001f00:	bbc080e7          	jalr	-1092(ra) # 8000cab8 <_Unwind_Resume>

0000000080001f04 <_ZN8Consumer3runEv>:
    void run() override {
    80001f04:	fd010113          	addi	sp,sp,-48
    80001f08:	02113423          	sd	ra,40(sp)
    80001f0c:	02813023          	sd	s0,32(sp)
    80001f10:	00913c23          	sd	s1,24(sp)
    80001f14:	01213823          	sd	s2,16(sp)
    80001f18:	01313423          	sd	s3,8(sp)
    80001f1c:	03010413          	addi	s0,sp,48
    80001f20:	00050913          	mv	s2,a0
        int i = 0;
    80001f24:	00000993          	li	s3,0
    80001f28:	0100006f          	j	80001f38 <_ZN8Consumer3runEv+0x34>
                Console::putc('\n');
    80001f2c:	00a00513          	li	a0,10
    80001f30:	00004097          	auipc	ra,0x4
    80001f34:	910080e7          	jalr	-1776(ra) # 80005840 <_ZN7Console4putcEc>
        while (!threadEnd) {
    80001f38:	00009797          	auipc	a5,0x9
    80001f3c:	7d07a783          	lw	a5,2000(a5) # 8000b708 <_ZL9threadEnd>
    80001f40:	04079a63          	bnez	a5,80001f94 <_ZN8Consumer3runEv+0x90>
            int key = td->buffer->get();
    80001f44:	02093783          	ld	a5,32(s2)
    80001f48:	0087b503          	ld	a0,8(a5)
    80001f4c:	00001097          	auipc	ra,0x1
    80001f50:	724080e7          	jalr	1828(ra) # 80003670 <_ZN9BufferCPP3getEv>
            i++;
    80001f54:	0019849b          	addiw	s1,s3,1
    80001f58:	0004899b          	sext.w	s3,s1
            Console::putc(key);
    80001f5c:	0ff57513          	andi	a0,a0,255
    80001f60:	00004097          	auipc	ra,0x4
    80001f64:	8e0080e7          	jalr	-1824(ra) # 80005840 <_ZN7Console4putcEc>
            if (i % 80 == 0) {
    80001f68:	05000793          	li	a5,80
    80001f6c:	02f4e4bb          	remw	s1,s1,a5
    80001f70:	fc0494e3          	bnez	s1,80001f38 <_ZN8Consumer3runEv+0x34>
    80001f74:	fb9ff06f          	j	80001f2c <_ZN8Consumer3runEv+0x28>
            int key = td->buffer->get();
    80001f78:	02093783          	ld	a5,32(s2)
    80001f7c:	0087b503          	ld	a0,8(a5)
    80001f80:	00001097          	auipc	ra,0x1
    80001f84:	6f0080e7          	jalr	1776(ra) # 80003670 <_ZN9BufferCPP3getEv>
            Console::putc(key);
    80001f88:	0ff57513          	andi	a0,a0,255
    80001f8c:	00004097          	auipc	ra,0x4
    80001f90:	8b4080e7          	jalr	-1868(ra) # 80005840 <_ZN7Console4putcEc>
        while (td->buffer->getCnt() > 0) {
    80001f94:	02093783          	ld	a5,32(s2)
    80001f98:	0087b503          	ld	a0,8(a5)
    80001f9c:	00001097          	auipc	ra,0x1
    80001fa0:	760080e7          	jalr	1888(ra) # 800036fc <_ZN9BufferCPP6getCntEv>
    80001fa4:	fca04ae3          	bgtz	a0,80001f78 <_ZN8Consumer3runEv+0x74>
        td->sem->signal();
    80001fa8:	02093783          	ld	a5,32(s2)
    80001fac:	0107b503          	ld	a0,16(a5)
    80001fb0:	00003097          	auipc	ra,0x3
    80001fb4:	7c4080e7          	jalr	1988(ra) # 80005774 <_ZN9Semaphore6signalEv>
    }
    80001fb8:	02813083          	ld	ra,40(sp)
    80001fbc:	02013403          	ld	s0,32(sp)
    80001fc0:	01813483          	ld	s1,24(sp)
    80001fc4:	01013903          	ld	s2,16(sp)
    80001fc8:	00813983          	ld	s3,8(sp)
    80001fcc:	03010113          	addi	sp,sp,48
    80001fd0:	00008067          	ret

0000000080001fd4 <_ZN8ConsumerD1Ev>:
class Consumer : public Thread {
    80001fd4:	ff010113          	addi	sp,sp,-16
    80001fd8:	00113423          	sd	ra,8(sp)
    80001fdc:	00813023          	sd	s0,0(sp)
    80001fe0:	01010413          	addi	s0,sp,16
    80001fe4:	00007797          	auipc	a5,0x7
    80001fe8:	31c78793          	addi	a5,a5,796 # 80009300 <_ZTV8Consumer+0x10>
    80001fec:	00f53023          	sd	a5,0(a0)
    80001ff0:	00003097          	auipc	ra,0x3
    80001ff4:	488080e7          	jalr	1160(ra) # 80005478 <_ZN6ThreadD1Ev>
    80001ff8:	00813083          	ld	ra,8(sp)
    80001ffc:	00013403          	ld	s0,0(sp)
    80002000:	01010113          	addi	sp,sp,16
    80002004:	00008067          	ret

0000000080002008 <_ZN8ConsumerD0Ev>:
    80002008:	fe010113          	addi	sp,sp,-32
    8000200c:	00113c23          	sd	ra,24(sp)
    80002010:	00813823          	sd	s0,16(sp)
    80002014:	00913423          	sd	s1,8(sp)
    80002018:	02010413          	addi	s0,sp,32
    8000201c:	00050493          	mv	s1,a0
    80002020:	00007797          	auipc	a5,0x7
    80002024:	2e078793          	addi	a5,a5,736 # 80009300 <_ZTV8Consumer+0x10>
    80002028:	00f53023          	sd	a5,0(a0)
    8000202c:	00003097          	auipc	ra,0x3
    80002030:	44c080e7          	jalr	1100(ra) # 80005478 <_ZN6ThreadD1Ev>
    80002034:	00048513          	mv	a0,s1
    80002038:	00003097          	auipc	ra,0x3
    8000203c:	540080e7          	jalr	1344(ra) # 80005578 <_ZdlPv>
    80002040:	01813083          	ld	ra,24(sp)
    80002044:	01013403          	ld	s0,16(sp)
    80002048:	00813483          	ld	s1,8(sp)
    8000204c:	02010113          	addi	sp,sp,32
    80002050:	00008067          	ret

0000000080002054 <_ZN16ProducerKeyboradD1Ev>:
class ProducerKeyborad : public Thread {
    80002054:	ff010113          	addi	sp,sp,-16
    80002058:	00113423          	sd	ra,8(sp)
    8000205c:	00813023          	sd	s0,0(sp)
    80002060:	01010413          	addi	s0,sp,16
    80002064:	00007797          	auipc	a5,0x7
    80002068:	24c78793          	addi	a5,a5,588 # 800092b0 <_ZTV16ProducerKeyborad+0x10>
    8000206c:	00f53023          	sd	a5,0(a0)
    80002070:	00003097          	auipc	ra,0x3
    80002074:	408080e7          	jalr	1032(ra) # 80005478 <_ZN6ThreadD1Ev>
    80002078:	00813083          	ld	ra,8(sp)
    8000207c:	00013403          	ld	s0,0(sp)
    80002080:	01010113          	addi	sp,sp,16
    80002084:	00008067          	ret

0000000080002088 <_ZN16ProducerKeyboradD0Ev>:
    80002088:	fe010113          	addi	sp,sp,-32
    8000208c:	00113c23          	sd	ra,24(sp)
    80002090:	00813823          	sd	s0,16(sp)
    80002094:	00913423          	sd	s1,8(sp)
    80002098:	02010413          	addi	s0,sp,32
    8000209c:	00050493          	mv	s1,a0
    800020a0:	00007797          	auipc	a5,0x7
    800020a4:	21078793          	addi	a5,a5,528 # 800092b0 <_ZTV16ProducerKeyborad+0x10>
    800020a8:	00f53023          	sd	a5,0(a0)
    800020ac:	00003097          	auipc	ra,0x3
    800020b0:	3cc080e7          	jalr	972(ra) # 80005478 <_ZN6ThreadD1Ev>
    800020b4:	00048513          	mv	a0,s1
    800020b8:	00003097          	auipc	ra,0x3
    800020bc:	4c0080e7          	jalr	1216(ra) # 80005578 <_ZdlPv>
    800020c0:	01813083          	ld	ra,24(sp)
    800020c4:	01013403          	ld	s0,16(sp)
    800020c8:	00813483          	ld	s1,8(sp)
    800020cc:	02010113          	addi	sp,sp,32
    800020d0:	00008067          	ret

00000000800020d4 <_ZN8ProducerD1Ev>:
class Producer : public Thread {
    800020d4:	ff010113          	addi	sp,sp,-16
    800020d8:	00113423          	sd	ra,8(sp)
    800020dc:	00813023          	sd	s0,0(sp)
    800020e0:	01010413          	addi	s0,sp,16
    800020e4:	00007797          	auipc	a5,0x7
    800020e8:	1f478793          	addi	a5,a5,500 # 800092d8 <_ZTV8Producer+0x10>
    800020ec:	00f53023          	sd	a5,0(a0)
    800020f0:	00003097          	auipc	ra,0x3
    800020f4:	388080e7          	jalr	904(ra) # 80005478 <_ZN6ThreadD1Ev>
    800020f8:	00813083          	ld	ra,8(sp)
    800020fc:	00013403          	ld	s0,0(sp)
    80002100:	01010113          	addi	sp,sp,16
    80002104:	00008067          	ret

0000000080002108 <_ZN8ProducerD0Ev>:
    80002108:	fe010113          	addi	sp,sp,-32
    8000210c:	00113c23          	sd	ra,24(sp)
    80002110:	00813823          	sd	s0,16(sp)
    80002114:	00913423          	sd	s1,8(sp)
    80002118:	02010413          	addi	s0,sp,32
    8000211c:	00050493          	mv	s1,a0
    80002120:	00007797          	auipc	a5,0x7
    80002124:	1b878793          	addi	a5,a5,440 # 800092d8 <_ZTV8Producer+0x10>
    80002128:	00f53023          	sd	a5,0(a0)
    8000212c:	00003097          	auipc	ra,0x3
    80002130:	34c080e7          	jalr	844(ra) # 80005478 <_ZN6ThreadD1Ev>
    80002134:	00048513          	mv	a0,s1
    80002138:	00003097          	auipc	ra,0x3
    8000213c:	440080e7          	jalr	1088(ra) # 80005578 <_ZdlPv>
    80002140:	01813083          	ld	ra,24(sp)
    80002144:	01013403          	ld	s0,16(sp)
    80002148:	00813483          	ld	s1,8(sp)
    8000214c:	02010113          	addi	sp,sp,32
    80002150:	00008067          	ret

0000000080002154 <_ZN16ProducerKeyborad3runEv>:
    void run() override {
    80002154:	fe010113          	addi	sp,sp,-32
    80002158:	00113c23          	sd	ra,24(sp)
    8000215c:	00813823          	sd	s0,16(sp)
    80002160:	00913423          	sd	s1,8(sp)
    80002164:	02010413          	addi	s0,sp,32
    80002168:	00050493          	mv	s1,a0
        while ((key = getc()) != 0x1b) {
    8000216c:	00003097          	auipc	ra,0x3
    80002170:	910080e7          	jalr	-1776(ra) # 80004a7c <_Z4getcv>
    80002174:	0005059b          	sext.w	a1,a0
    80002178:	01b00793          	li	a5,27
    8000217c:	00f58c63          	beq	a1,a5,80002194 <_ZN16ProducerKeyborad3runEv+0x40>
            td->buffer->put(key);
    80002180:	0204b783          	ld	a5,32(s1)
    80002184:	0087b503          	ld	a0,8(a5)
    80002188:	00001097          	auipc	ra,0x1
    8000218c:	458080e7          	jalr	1112(ra) # 800035e0 <_ZN9BufferCPP3putEi>
        while ((key = getc()) != 0x1b) {
    80002190:	fddff06f          	j	8000216c <_ZN16ProducerKeyborad3runEv+0x18>
        threadEnd = 1;
    80002194:	00100793          	li	a5,1
    80002198:	00009717          	auipc	a4,0x9
    8000219c:	56f72823          	sw	a5,1392(a4) # 8000b708 <_ZL9threadEnd>
        td->buffer->put('!');
    800021a0:	0204b783          	ld	a5,32(s1)
    800021a4:	02100593          	li	a1,33
    800021a8:	0087b503          	ld	a0,8(a5)
    800021ac:	00001097          	auipc	ra,0x1
    800021b0:	434080e7          	jalr	1076(ra) # 800035e0 <_ZN9BufferCPP3putEi>
        td->sem->signal();
    800021b4:	0204b783          	ld	a5,32(s1)
    800021b8:	0107b503          	ld	a0,16(a5)
    800021bc:	00003097          	auipc	ra,0x3
    800021c0:	5b8080e7          	jalr	1464(ra) # 80005774 <_ZN9Semaphore6signalEv>
    }
    800021c4:	01813083          	ld	ra,24(sp)
    800021c8:	01013403          	ld	s0,16(sp)
    800021cc:	00813483          	ld	s1,8(sp)
    800021d0:	02010113          	addi	sp,sp,32
    800021d4:	00008067          	ret

00000000800021d8 <_ZN8Producer3runEv>:
    void run() override {
    800021d8:	fe010113          	addi	sp,sp,-32
    800021dc:	00113c23          	sd	ra,24(sp)
    800021e0:	00813823          	sd	s0,16(sp)
    800021e4:	00913423          	sd	s1,8(sp)
    800021e8:	01213023          	sd	s2,0(sp)
    800021ec:	02010413          	addi	s0,sp,32
    800021f0:	00050493          	mv	s1,a0
        int i = 0;
    800021f4:	00000913          	li	s2,0
        while (!threadEnd) {
    800021f8:	00009797          	auipc	a5,0x9
    800021fc:	5107a783          	lw	a5,1296(a5) # 8000b708 <_ZL9threadEnd>
    80002200:	04079263          	bnez	a5,80002244 <_ZN8Producer3runEv+0x6c>
            td->buffer->put(td->id + '0');
    80002204:	0204b783          	ld	a5,32(s1)
    80002208:	0007a583          	lw	a1,0(a5)
    8000220c:	0305859b          	addiw	a1,a1,48
    80002210:	0087b503          	ld	a0,8(a5)
    80002214:	00001097          	auipc	ra,0x1
    80002218:	3cc080e7          	jalr	972(ra) # 800035e0 <_ZN9BufferCPP3putEi>
            i++;
    8000221c:	0019071b          	addiw	a4,s2,1
    80002220:	0007091b          	sext.w	s2,a4
            Thread::sleep((i + td->id) % 5);
    80002224:	0204b783          	ld	a5,32(s1)
    80002228:	0007a783          	lw	a5,0(a5)
    8000222c:	00e787bb          	addw	a5,a5,a4
    80002230:	00500513          	li	a0,5
    80002234:	02a7e53b          	remw	a0,a5,a0
    80002238:	00003097          	auipc	ra,0x3
    8000223c:	4ac080e7          	jalr	1196(ra) # 800056e4 <_ZN6Thread5sleepEm>
        while (!threadEnd) {
    80002240:	fb9ff06f          	j	800021f8 <_ZN8Producer3runEv+0x20>
        td->sem->signal();
    80002244:	0204b783          	ld	a5,32(s1)
    80002248:	0107b503          	ld	a0,16(a5)
    8000224c:	00003097          	auipc	ra,0x3
    80002250:	528080e7          	jalr	1320(ra) # 80005774 <_ZN9Semaphore6signalEv>
    }
    80002254:	01813083          	ld	ra,24(sp)
    80002258:	01013403          	ld	s0,16(sp)
    8000225c:	00813483          	ld	s1,8(sp)
    80002260:	00013903          	ld	s2,0(sp)
    80002264:	02010113          	addi	sp,sp,32
    80002268:	00008067          	ret

000000008000226c <_ZL16producerKeyboardPv>:
    sem_t wait;
};

static volatile int threadEnd = 0;

static void producerKeyboard(void *arg) {
    8000226c:	fe010113          	addi	sp,sp,-32
    80002270:	00113c23          	sd	ra,24(sp)
    80002274:	00813823          	sd	s0,16(sp)
    80002278:	00913423          	sd	s1,8(sp)
    8000227c:	01213023          	sd	s2,0(sp)
    80002280:	02010413          	addi	s0,sp,32
    80002284:	00050493          	mv	s1,a0
    struct thread_data *data = (struct thread_data *) arg;

    int key;
    int i = 0;
    80002288:	00000913          	li	s2,0
    8000228c:	00c0006f          	j	80002298 <_ZL16producerKeyboardPv+0x2c>
    while ((key = getc()) != 0x1b) {
        data->buffer->put(key);
        i++;

        if (i % (10 * data->id) == 0) {
            thread_dispatch();
    80002290:	00002097          	auipc	ra,0x2
    80002294:	684080e7          	jalr	1668(ra) # 80004914 <_Z15thread_dispatchv>
    while ((key = getc()) != 0x1b) {
    80002298:	00002097          	auipc	ra,0x2
    8000229c:	7e4080e7          	jalr	2020(ra) # 80004a7c <_Z4getcv>
    800022a0:	0005059b          	sext.w	a1,a0
    800022a4:	01b00793          	li	a5,27
    800022a8:	02f58a63          	beq	a1,a5,800022dc <_ZL16producerKeyboardPv+0x70>
        data->buffer->put(key);
    800022ac:	0084b503          	ld	a0,8(s1)
    800022b0:	00001097          	auipc	ra,0x1
    800022b4:	c88080e7          	jalr	-888(ra) # 80002f38 <_ZN6Buffer3putEi>
        i++;
    800022b8:	0019071b          	addiw	a4,s2,1
    800022bc:	0007091b          	sext.w	s2,a4
        if (i % (10 * data->id) == 0) {
    800022c0:	0004a683          	lw	a3,0(s1)
    800022c4:	0026979b          	slliw	a5,a3,0x2
    800022c8:	00d787bb          	addw	a5,a5,a3
    800022cc:	0017979b          	slliw	a5,a5,0x1
    800022d0:	02f767bb          	remw	a5,a4,a5
    800022d4:	fc0792e3          	bnez	a5,80002298 <_ZL16producerKeyboardPv+0x2c>
    800022d8:	fb9ff06f          	j	80002290 <_ZL16producerKeyboardPv+0x24>
        }
    }

    threadEnd = 1;
    800022dc:	00100793          	li	a5,1
    800022e0:	00009717          	auipc	a4,0x9
    800022e4:	42f72c23          	sw	a5,1080(a4) # 8000b718 <_ZL9threadEnd>
    data->buffer->put('!');
    800022e8:	02100593          	li	a1,33
    800022ec:	0084b503          	ld	a0,8(s1)
    800022f0:	00001097          	auipc	ra,0x1
    800022f4:	c48080e7          	jalr	-952(ra) # 80002f38 <_ZN6Buffer3putEi>

    sem_signal(data->wait);
    800022f8:	0104b503          	ld	a0,16(s1)
    800022fc:	00002097          	auipc	ra,0x2
    80002300:	6c0080e7          	jalr	1728(ra) # 800049bc <_Z10sem_signalP10KSemaphore>
}
    80002304:	01813083          	ld	ra,24(sp)
    80002308:	01013403          	ld	s0,16(sp)
    8000230c:	00813483          	ld	s1,8(sp)
    80002310:	00013903          	ld	s2,0(sp)
    80002314:	02010113          	addi	sp,sp,32
    80002318:	00008067          	ret

000000008000231c <_ZL8producerPv>:

static void producer(void *arg) {
    8000231c:	fe010113          	addi	sp,sp,-32
    80002320:	00113c23          	sd	ra,24(sp)
    80002324:	00813823          	sd	s0,16(sp)
    80002328:	00913423          	sd	s1,8(sp)
    8000232c:	01213023          	sd	s2,0(sp)
    80002330:	02010413          	addi	s0,sp,32
    80002334:	00050493          	mv	s1,a0
    struct thread_data *data = (struct thread_data *) arg;

    int i = 0;
    80002338:	00000913          	li	s2,0
    8000233c:	00c0006f          	j	80002348 <_ZL8producerPv+0x2c>
    while (!threadEnd) {
        data->buffer->put(data->id + '0');
        i++;

        if (i % (10 * data->id) == 0) {
            thread_dispatch();
    80002340:	00002097          	auipc	ra,0x2
    80002344:	5d4080e7          	jalr	1492(ra) # 80004914 <_Z15thread_dispatchv>
    while (!threadEnd) {
    80002348:	00009797          	auipc	a5,0x9
    8000234c:	3d07a783          	lw	a5,976(a5) # 8000b718 <_ZL9threadEnd>
    80002350:	02079e63          	bnez	a5,8000238c <_ZL8producerPv+0x70>
        data->buffer->put(data->id + '0');
    80002354:	0004a583          	lw	a1,0(s1)
    80002358:	0305859b          	addiw	a1,a1,48
    8000235c:	0084b503          	ld	a0,8(s1)
    80002360:	00001097          	auipc	ra,0x1
    80002364:	bd8080e7          	jalr	-1064(ra) # 80002f38 <_ZN6Buffer3putEi>
        i++;
    80002368:	0019071b          	addiw	a4,s2,1
    8000236c:	0007091b          	sext.w	s2,a4
        if (i % (10 * data->id) == 0) {
    80002370:	0004a683          	lw	a3,0(s1)
    80002374:	0026979b          	slliw	a5,a3,0x2
    80002378:	00d787bb          	addw	a5,a5,a3
    8000237c:	0017979b          	slliw	a5,a5,0x1
    80002380:	02f767bb          	remw	a5,a4,a5
    80002384:	fc0792e3          	bnez	a5,80002348 <_ZL8producerPv+0x2c>
    80002388:	fb9ff06f          	j	80002340 <_ZL8producerPv+0x24>
        }
    }

    sem_signal(data->wait);
    8000238c:	0104b503          	ld	a0,16(s1)
    80002390:	00002097          	auipc	ra,0x2
    80002394:	62c080e7          	jalr	1580(ra) # 800049bc <_Z10sem_signalP10KSemaphore>
}
    80002398:	01813083          	ld	ra,24(sp)
    8000239c:	01013403          	ld	s0,16(sp)
    800023a0:	00813483          	ld	s1,8(sp)
    800023a4:	00013903          	ld	s2,0(sp)
    800023a8:	02010113          	addi	sp,sp,32
    800023ac:	00008067          	ret

00000000800023b0 <_ZL8consumerPv>:

static void consumer(void *arg) {
    800023b0:	fd010113          	addi	sp,sp,-48
    800023b4:	02113423          	sd	ra,40(sp)
    800023b8:	02813023          	sd	s0,32(sp)
    800023bc:	00913c23          	sd	s1,24(sp)
    800023c0:	01213823          	sd	s2,16(sp)
    800023c4:	01313423          	sd	s3,8(sp)
    800023c8:	03010413          	addi	s0,sp,48
    800023cc:	00050913          	mv	s2,a0
    struct thread_data *data = (struct thread_data *) arg;

    int i = 0;
    800023d0:	00000993          	li	s3,0
    800023d4:	01c0006f          	j	800023f0 <_ZL8consumerPv+0x40>
        i++;

        putc(key);

        if (i % (5 * data->id) == 0) {
            thread_dispatch();
    800023d8:	00002097          	auipc	ra,0x2
    800023dc:	53c080e7          	jalr	1340(ra) # 80004914 <_Z15thread_dispatchv>
    800023e0:	0500006f          	j	80002430 <_ZL8consumerPv+0x80>
        }

        if (i % 80 == 0) {
            putc('\n');
    800023e4:	00a00513          	li	a0,10
    800023e8:	00002097          	auipc	ra,0x2
    800023ec:	6d0080e7          	jalr	1744(ra) # 80004ab8 <_Z4putcc>
    while (!threadEnd) {
    800023f0:	00009797          	auipc	a5,0x9
    800023f4:	3287a783          	lw	a5,808(a5) # 8000b718 <_ZL9threadEnd>
    800023f8:	06079063          	bnez	a5,80002458 <_ZL8consumerPv+0xa8>
        int key = data->buffer->get();
    800023fc:	00893503          	ld	a0,8(s2)
    80002400:	00001097          	auipc	ra,0x1
    80002404:	bc8080e7          	jalr	-1080(ra) # 80002fc8 <_ZN6Buffer3getEv>
        i++;
    80002408:	0019849b          	addiw	s1,s3,1
    8000240c:	0004899b          	sext.w	s3,s1
        putc(key);
    80002410:	0ff57513          	andi	a0,a0,255
    80002414:	00002097          	auipc	ra,0x2
    80002418:	6a4080e7          	jalr	1700(ra) # 80004ab8 <_Z4putcc>
        if (i % (5 * data->id) == 0) {
    8000241c:	00092703          	lw	a4,0(s2)
    80002420:	0027179b          	slliw	a5,a4,0x2
    80002424:	00e787bb          	addw	a5,a5,a4
    80002428:	02f4e7bb          	remw	a5,s1,a5
    8000242c:	fa0786e3          	beqz	a5,800023d8 <_ZL8consumerPv+0x28>
        if (i % 80 == 0) {
    80002430:	05000793          	li	a5,80
    80002434:	02f4e4bb          	remw	s1,s1,a5
    80002438:	fa049ce3          	bnez	s1,800023f0 <_ZL8consumerPv+0x40>
    8000243c:	fa9ff06f          	j	800023e4 <_ZL8consumerPv+0x34>
        }
    }

    while (data->buffer->getCnt() > 0) {
        int key = data->buffer->get();
    80002440:	00893503          	ld	a0,8(s2)
    80002444:	00001097          	auipc	ra,0x1
    80002448:	b84080e7          	jalr	-1148(ra) # 80002fc8 <_ZN6Buffer3getEv>
        putc(key);
    8000244c:	0ff57513          	andi	a0,a0,255
    80002450:	00002097          	auipc	ra,0x2
    80002454:	668080e7          	jalr	1640(ra) # 80004ab8 <_Z4putcc>
    while (data->buffer->getCnt() > 0) {
    80002458:	00893503          	ld	a0,8(s2)
    8000245c:	00001097          	auipc	ra,0x1
    80002460:	bf8080e7          	jalr	-1032(ra) # 80003054 <_ZN6Buffer6getCntEv>
    80002464:	fca04ee3          	bgtz	a0,80002440 <_ZL8consumerPv+0x90>
    }

    sem_signal(data->wait);
    80002468:	01093503          	ld	a0,16(s2)
    8000246c:	00002097          	auipc	ra,0x2
    80002470:	550080e7          	jalr	1360(ra) # 800049bc <_Z10sem_signalP10KSemaphore>
}
    80002474:	02813083          	ld	ra,40(sp)
    80002478:	02013403          	ld	s0,32(sp)
    8000247c:	01813483          	ld	s1,24(sp)
    80002480:	01013903          	ld	s2,16(sp)
    80002484:	00813983          	ld	s3,8(sp)
    80002488:	03010113          	addi	sp,sp,48
    8000248c:	00008067          	ret

0000000080002490 <_Z22producerConsumer_C_APIv>:

void producerConsumer_C_API() {
    80002490:	f9010113          	addi	sp,sp,-112
    80002494:	06113423          	sd	ra,104(sp)
    80002498:	06813023          	sd	s0,96(sp)
    8000249c:	04913c23          	sd	s1,88(sp)
    800024a0:	05213823          	sd	s2,80(sp)
    800024a4:	05313423          	sd	s3,72(sp)
    800024a8:	05413023          	sd	s4,64(sp)
    800024ac:	03513c23          	sd	s5,56(sp)
    800024b0:	03613823          	sd	s6,48(sp)
    800024b4:	07010413          	addi	s0,sp,112
        sem_wait(waitForAll);
    }

    sem_close(waitForAll);

    delete buffer;
    800024b8:	00010b13          	mv	s6,sp
    printString("Unesite broj proizvodjaca?\n");
    800024bc:	00007517          	auipc	a0,0x7
    800024c0:	cfc50513          	addi	a0,a0,-772 # 800091b8 <_ZTV7WorkerD+0x28>
    800024c4:	00001097          	auipc	ra,0x1
    800024c8:	cf8080e7          	jalr	-776(ra) # 800031bc <_Z11printStringPKc>
    getString(input, 30);
    800024cc:	01e00593          	li	a1,30
    800024d0:	fa040513          	addi	a0,s0,-96
    800024d4:	00001097          	auipc	ra,0x1
    800024d8:	d70080e7          	jalr	-656(ra) # 80003244 <_Z9getStringPci>
    threadNum = stringToInt(input);
    800024dc:	fa040513          	addi	a0,s0,-96
    800024e0:	00001097          	auipc	ra,0x1
    800024e4:	e3c080e7          	jalr	-452(ra) # 8000331c <_Z11stringToIntPKc>
    800024e8:	00050913          	mv	s2,a0
    printString("Unesite velicinu bafera?\n");
    800024ec:	00007517          	auipc	a0,0x7
    800024f0:	cec50513          	addi	a0,a0,-788 # 800091d8 <_ZTV7WorkerD+0x48>
    800024f4:	00001097          	auipc	ra,0x1
    800024f8:	cc8080e7          	jalr	-824(ra) # 800031bc <_Z11printStringPKc>
    getString(input, 30);
    800024fc:	01e00593          	li	a1,30
    80002500:	fa040513          	addi	a0,s0,-96
    80002504:	00001097          	auipc	ra,0x1
    80002508:	d40080e7          	jalr	-704(ra) # 80003244 <_Z9getStringPci>
    n = stringToInt(input);
    8000250c:	fa040513          	addi	a0,s0,-96
    80002510:	00001097          	auipc	ra,0x1
    80002514:	e0c080e7          	jalr	-500(ra) # 8000331c <_Z11stringToIntPKc>
    80002518:	00050493          	mv	s1,a0
    printString("Broj proizvodjaca "); printInt(threadNum);
    8000251c:	00007517          	auipc	a0,0x7
    80002520:	cdc50513          	addi	a0,a0,-804 # 800091f8 <_ZTV7WorkerD+0x68>
    80002524:	00001097          	auipc	ra,0x1
    80002528:	c98080e7          	jalr	-872(ra) # 800031bc <_Z11printStringPKc>
    8000252c:	00000613          	li	a2,0
    80002530:	00a00593          	li	a1,10
    80002534:	00090513          	mv	a0,s2
    80002538:	00001097          	auipc	ra,0x1
    8000253c:	e34080e7          	jalr	-460(ra) # 8000336c <_Z8printIntiii>
    printString(" i velicina bafera "); printInt(n);
    80002540:	00007517          	auipc	a0,0x7
    80002544:	cd050513          	addi	a0,a0,-816 # 80009210 <_ZTV7WorkerD+0x80>
    80002548:	00001097          	auipc	ra,0x1
    8000254c:	c74080e7          	jalr	-908(ra) # 800031bc <_Z11printStringPKc>
    80002550:	00000613          	li	a2,0
    80002554:	00a00593          	li	a1,10
    80002558:	00048513          	mv	a0,s1
    8000255c:	00001097          	auipc	ra,0x1
    80002560:	e10080e7          	jalr	-496(ra) # 8000336c <_Z8printIntiii>
    printString(".\n");
    80002564:	00007517          	auipc	a0,0x7
    80002568:	cc450513          	addi	a0,a0,-828 # 80009228 <_ZTV7WorkerD+0x98>
    8000256c:	00001097          	auipc	ra,0x1
    80002570:	c50080e7          	jalr	-944(ra) # 800031bc <_Z11printStringPKc>
    if(threadNum > n) {
    80002574:	0324c463          	blt	s1,s2,8000259c <_Z22producerConsumer_C_APIv+0x10c>
    } else if (threadNum < 1) {
    80002578:	03205c63          	blez	s2,800025b0 <_Z22producerConsumer_C_APIv+0x120>
    Buffer *buffer = new Buffer(n);
    8000257c:	03800513          	li	a0,56
    80002580:	00003097          	auipc	ra,0x3
    80002584:	fd0080e7          	jalr	-48(ra) # 80005550 <_Znwm>
    80002588:	00050a13          	mv	s4,a0
    8000258c:	00048593          	mv	a1,s1
    80002590:	00001097          	auipc	ra,0x1
    80002594:	90c080e7          	jalr	-1780(ra) # 80002e9c <_ZN6BufferC1Ei>
    80002598:	0300006f          	j	800025c8 <_Z22producerConsumer_C_APIv+0x138>
        printString("Broj proizvodjaca ne sme biti manji od velicine bafera!\n");
    8000259c:	00007517          	auipc	a0,0x7
    800025a0:	c9450513          	addi	a0,a0,-876 # 80009230 <_ZTV7WorkerD+0xa0>
    800025a4:	00001097          	auipc	ra,0x1
    800025a8:	c18080e7          	jalr	-1000(ra) # 800031bc <_Z11printStringPKc>
        return;
    800025ac:	0140006f          	j	800025c0 <_Z22producerConsumer_C_APIv+0x130>
        printString("Broj proizvodjaca mora biti veci od nula!\n");
    800025b0:	00007517          	auipc	a0,0x7
    800025b4:	cc050513          	addi	a0,a0,-832 # 80009270 <_ZTV7WorkerD+0xe0>
    800025b8:	00001097          	auipc	ra,0x1
    800025bc:	c04080e7          	jalr	-1020(ra) # 800031bc <_Z11printStringPKc>
        return;
    800025c0:	000b0113          	mv	sp,s6
    800025c4:	1500006f          	j	80002714 <_Z22producerConsumer_C_APIv+0x284>
    sem_open(&waitForAll, 0);
    800025c8:	00000593          	li	a1,0
    800025cc:	00009517          	auipc	a0,0x9
    800025d0:	15450513          	addi	a0,a0,340 # 8000b720 <_ZL10waitForAll>
    800025d4:	00002097          	auipc	ra,0x2
    800025d8:	360080e7          	jalr	864(ra) # 80004934 <_Z8sem_openPP10KSemaphorej>
    thread_t threads[threadNum];
    800025dc:	00391793          	slli	a5,s2,0x3
    800025e0:	00f78793          	addi	a5,a5,15
    800025e4:	ff07f793          	andi	a5,a5,-16
    800025e8:	40f10133          	sub	sp,sp,a5
    800025ec:	00010a93          	mv	s5,sp
    struct thread_data data[threadNum + 1];
    800025f0:	0019071b          	addiw	a4,s2,1
    800025f4:	00171793          	slli	a5,a4,0x1
    800025f8:	00e787b3          	add	a5,a5,a4
    800025fc:	00379793          	slli	a5,a5,0x3
    80002600:	00f78793          	addi	a5,a5,15
    80002604:	ff07f793          	andi	a5,a5,-16
    80002608:	40f10133          	sub	sp,sp,a5
    8000260c:	00010993          	mv	s3,sp
    data[threadNum].id = threadNum;
    80002610:	00191613          	slli	a2,s2,0x1
    80002614:	012607b3          	add	a5,a2,s2
    80002618:	00379793          	slli	a5,a5,0x3
    8000261c:	00f987b3          	add	a5,s3,a5
    80002620:	0127a023          	sw	s2,0(a5)
    data[threadNum].buffer = buffer;
    80002624:	0147b423          	sd	s4,8(a5)
    data[threadNum].wait = waitForAll;
    80002628:	00009717          	auipc	a4,0x9
    8000262c:	0f873703          	ld	a4,248(a4) # 8000b720 <_ZL10waitForAll>
    80002630:	00e7b823          	sd	a4,16(a5)
    thread_create(&consumerThread, consumer, data + threadNum);
    80002634:	00078613          	mv	a2,a5
    80002638:	00000597          	auipc	a1,0x0
    8000263c:	d7858593          	addi	a1,a1,-648 # 800023b0 <_ZL8consumerPv>
    80002640:	f9840513          	addi	a0,s0,-104
    80002644:	00002097          	auipc	ra,0x2
    80002648:	22c080e7          	jalr	556(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    for (int i = 0; i < threadNum; i++) {
    8000264c:	00000493          	li	s1,0
    80002650:	0280006f          	j	80002678 <_Z22producerConsumer_C_APIv+0x1e8>
        thread_create(threads + i,
    80002654:	00000597          	auipc	a1,0x0
    80002658:	c1858593          	addi	a1,a1,-1000 # 8000226c <_ZL16producerKeyboardPv>
                      data + i);
    8000265c:	00179613          	slli	a2,a5,0x1
    80002660:	00f60633          	add	a2,a2,a5
    80002664:	00361613          	slli	a2,a2,0x3
        thread_create(threads + i,
    80002668:	00c98633          	add	a2,s3,a2
    8000266c:	00002097          	auipc	ra,0x2
    80002670:	204080e7          	jalr	516(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    for (int i = 0; i < threadNum; i++) {
    80002674:	0014849b          	addiw	s1,s1,1
    80002678:	0524d263          	bge	s1,s2,800026bc <_Z22producerConsumer_C_APIv+0x22c>
        data[i].id = i;
    8000267c:	00149793          	slli	a5,s1,0x1
    80002680:	009787b3          	add	a5,a5,s1
    80002684:	00379793          	slli	a5,a5,0x3
    80002688:	00f987b3          	add	a5,s3,a5
    8000268c:	0097a023          	sw	s1,0(a5)
        data[i].buffer = buffer;
    80002690:	0147b423          	sd	s4,8(a5)
        data[i].wait = waitForAll;
    80002694:	00009717          	auipc	a4,0x9
    80002698:	08c73703          	ld	a4,140(a4) # 8000b720 <_ZL10waitForAll>
    8000269c:	00e7b823          	sd	a4,16(a5)
        thread_create(threads + i,
    800026a0:	00048793          	mv	a5,s1
    800026a4:	00349513          	slli	a0,s1,0x3
    800026a8:	00aa8533          	add	a0,s5,a0
    800026ac:	fa9054e3          	blez	s1,80002654 <_Z22producerConsumer_C_APIv+0x1c4>
    800026b0:	00000597          	auipc	a1,0x0
    800026b4:	c6c58593          	addi	a1,a1,-916 # 8000231c <_ZL8producerPv>
    800026b8:	fa5ff06f          	j	8000265c <_Z22producerConsumer_C_APIv+0x1cc>
    thread_dispatch();
    800026bc:	00002097          	auipc	ra,0x2
    800026c0:	258080e7          	jalr	600(ra) # 80004914 <_Z15thread_dispatchv>
    for (int i = 0; i <= threadNum; i++) {
    800026c4:	00000493          	li	s1,0
    800026c8:	00994e63          	blt	s2,s1,800026e4 <_Z22producerConsumer_C_APIv+0x254>
        sem_wait(waitForAll);
    800026cc:	00009517          	auipc	a0,0x9
    800026d0:	05453503          	ld	a0,84(a0) # 8000b720 <_ZL10waitForAll>
    800026d4:	00002097          	auipc	ra,0x2
    800026d8:	2c0080e7          	jalr	704(ra) # 80004994 <_Z8sem_waitP10KSemaphore>
    for (int i = 0; i <= threadNum; i++) {
    800026dc:	0014849b          	addiw	s1,s1,1
    800026e0:	fe9ff06f          	j	800026c8 <_Z22producerConsumer_C_APIv+0x238>
    sem_close(waitForAll);
    800026e4:	00009517          	auipc	a0,0x9
    800026e8:	03c53503          	ld	a0,60(a0) # 8000b720 <_ZL10waitForAll>
    800026ec:	00002097          	auipc	ra,0x2
    800026f0:	280080e7          	jalr	640(ra) # 8000496c <_Z9sem_closeP10KSemaphore>
    delete buffer;
    800026f4:	000a0e63          	beqz	s4,80002710 <_Z22producerConsumer_C_APIv+0x280>
    800026f8:	000a0513          	mv	a0,s4
    800026fc:	00001097          	auipc	ra,0x1
    80002700:	9e0080e7          	jalr	-1568(ra) # 800030dc <_ZN6BufferD1Ev>
    80002704:	000a0513          	mv	a0,s4
    80002708:	00003097          	auipc	ra,0x3
    8000270c:	e70080e7          	jalr	-400(ra) # 80005578 <_ZdlPv>
    80002710:	000b0113          	mv	sp,s6

}
    80002714:	f9040113          	addi	sp,s0,-112
    80002718:	06813083          	ld	ra,104(sp)
    8000271c:	06013403          	ld	s0,96(sp)
    80002720:	05813483          	ld	s1,88(sp)
    80002724:	05013903          	ld	s2,80(sp)
    80002728:	04813983          	ld	s3,72(sp)
    8000272c:	04013a03          	ld	s4,64(sp)
    80002730:	03813a83          	ld	s5,56(sp)
    80002734:	03013b03          	ld	s6,48(sp)
    80002738:	07010113          	addi	sp,sp,112
    8000273c:	00008067          	ret
    80002740:	00050493          	mv	s1,a0
    Buffer *buffer = new Buffer(n);
    80002744:	000a0513          	mv	a0,s4
    80002748:	00003097          	auipc	ra,0x3
    8000274c:	e30080e7          	jalr	-464(ra) # 80005578 <_ZdlPv>
    80002750:	00048513          	mv	a0,s1
    80002754:	0000a097          	auipc	ra,0xa
    80002758:	364080e7          	jalr	868(ra) # 8000cab8 <_Unwind_Resume>

000000008000275c <_ZL9fibonaccim>:
static volatile bool finishedA = false;
static volatile bool finishedB = false;
static volatile bool finishedC = false;
static volatile bool finishedD = false;

static uint64 fibonacci(uint64 n) {
    8000275c:	fe010113          	addi	sp,sp,-32
    80002760:	00113c23          	sd	ra,24(sp)
    80002764:	00813823          	sd	s0,16(sp)
    80002768:	00913423          	sd	s1,8(sp)
    8000276c:	01213023          	sd	s2,0(sp)
    80002770:	02010413          	addi	s0,sp,32
    80002774:	00050493          	mv	s1,a0
    if (n == 0 || n == 1) { return n; }
    80002778:	00100793          	li	a5,1
    8000277c:	02a7f863          	bgeu	a5,a0,800027ac <_ZL9fibonaccim+0x50>
    if (n % 10 == 0) { thread_dispatch(); }
    80002780:	00a00793          	li	a5,10
    80002784:	02f577b3          	remu	a5,a0,a5
    80002788:	02078e63          	beqz	a5,800027c4 <_ZL9fibonaccim+0x68>
    return fibonacci(n - 1) + fibonacci(n - 2);
    8000278c:	fff48513          	addi	a0,s1,-1
    80002790:	00000097          	auipc	ra,0x0
    80002794:	fcc080e7          	jalr	-52(ra) # 8000275c <_ZL9fibonaccim>
    80002798:	00050913          	mv	s2,a0
    8000279c:	ffe48513          	addi	a0,s1,-2
    800027a0:	00000097          	auipc	ra,0x0
    800027a4:	fbc080e7          	jalr	-68(ra) # 8000275c <_ZL9fibonaccim>
    800027a8:	00a90533          	add	a0,s2,a0
}
    800027ac:	01813083          	ld	ra,24(sp)
    800027b0:	01013403          	ld	s0,16(sp)
    800027b4:	00813483          	ld	s1,8(sp)
    800027b8:	00013903          	ld	s2,0(sp)
    800027bc:	02010113          	addi	sp,sp,32
    800027c0:	00008067          	ret
    if (n % 10 == 0) { thread_dispatch(); }
    800027c4:	00002097          	auipc	ra,0x2
    800027c8:	150080e7          	jalr	336(ra) # 80004914 <_Z15thread_dispatchv>
    800027cc:	fc1ff06f          	j	8000278c <_ZL9fibonaccim+0x30>

00000000800027d0 <_ZL11workerBodyDPv>:
    printString("A finished!\n");
    finishedC = true;
    thread_dispatch();
}

static void workerBodyD(void* arg) {
    800027d0:	fe010113          	addi	sp,sp,-32
    800027d4:	00113c23          	sd	ra,24(sp)
    800027d8:	00813823          	sd	s0,16(sp)
    800027dc:	00913423          	sd	s1,8(sp)
    800027e0:	01213023          	sd	s2,0(sp)
    800027e4:	02010413          	addi	s0,sp,32
    uint8 i = 10;
    800027e8:	00a00493          	li	s1,10
    800027ec:	0400006f          	j	8000282c <_ZL11workerBodyDPv+0x5c>
    for (; i < 13; i++) {
        printString("D: i="); printInt(i); printString("\n");
    800027f0:	00007517          	auipc	a0,0x7
    800027f4:	89050513          	addi	a0,a0,-1904 # 80009080 <CONSOLE_STATUS+0x70>
    800027f8:	00001097          	auipc	ra,0x1
    800027fc:	9c4080e7          	jalr	-1596(ra) # 800031bc <_Z11printStringPKc>
    80002800:	00000613          	li	a2,0
    80002804:	00a00593          	li	a1,10
    80002808:	00048513          	mv	a0,s1
    8000280c:	00001097          	auipc	ra,0x1
    80002810:	b60080e7          	jalr	-1184(ra) # 8000336c <_Z8printIntiii>
    80002814:	00007517          	auipc	a0,0x7
    80002818:	c4450513          	addi	a0,a0,-956 # 80009458 <_ZTV8Consumer+0x168>
    8000281c:	00001097          	auipc	ra,0x1
    80002820:	9a0080e7          	jalr	-1632(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 13; i++) {
    80002824:	0014849b          	addiw	s1,s1,1
    80002828:	0ff4f493          	andi	s1,s1,255
    8000282c:	00c00793          	li	a5,12
    80002830:	fc97f0e3          	bgeu	a5,s1,800027f0 <_ZL11workerBodyDPv+0x20>
    }

    printString("D: dispatch\n");
    80002834:	00007517          	auipc	a0,0x7
    80002838:	85450513          	addi	a0,a0,-1964 # 80009088 <CONSOLE_STATUS+0x78>
    8000283c:	00001097          	auipc	ra,0x1
    80002840:	980080e7          	jalr	-1664(ra) # 800031bc <_Z11printStringPKc>
    __asm__ ("li t1, 5");
    80002844:	00500313          	li	t1,5
    thread_dispatch();
    80002848:	00002097          	auipc	ra,0x2
    8000284c:	0cc080e7          	jalr	204(ra) # 80004914 <_Z15thread_dispatchv>

    uint64 result = fibonacci(16);
    80002850:	01000513          	li	a0,16
    80002854:	00000097          	auipc	ra,0x0
    80002858:	f08080e7          	jalr	-248(ra) # 8000275c <_ZL9fibonaccim>
    8000285c:	00050913          	mv	s2,a0
    printString("D: fibonaci="); printInt(result); printString("\n");
    80002860:	00007517          	auipc	a0,0x7
    80002864:	83850513          	addi	a0,a0,-1992 # 80009098 <CONSOLE_STATUS+0x88>
    80002868:	00001097          	auipc	ra,0x1
    8000286c:	954080e7          	jalr	-1708(ra) # 800031bc <_Z11printStringPKc>
    80002870:	00000613          	li	a2,0
    80002874:	00a00593          	li	a1,10
    80002878:	0009051b          	sext.w	a0,s2
    8000287c:	00001097          	auipc	ra,0x1
    80002880:	af0080e7          	jalr	-1296(ra) # 8000336c <_Z8printIntiii>
    80002884:	00007517          	auipc	a0,0x7
    80002888:	bd450513          	addi	a0,a0,-1068 # 80009458 <_ZTV8Consumer+0x168>
    8000288c:	00001097          	auipc	ra,0x1
    80002890:	930080e7          	jalr	-1744(ra) # 800031bc <_Z11printStringPKc>
    80002894:	0400006f          	j	800028d4 <_ZL11workerBodyDPv+0x104>

    for (; i < 16; i++) {
        printString("D: i="); printInt(i); printString("\n");
    80002898:	00006517          	auipc	a0,0x6
    8000289c:	7e850513          	addi	a0,a0,2024 # 80009080 <CONSOLE_STATUS+0x70>
    800028a0:	00001097          	auipc	ra,0x1
    800028a4:	91c080e7          	jalr	-1764(ra) # 800031bc <_Z11printStringPKc>
    800028a8:	00000613          	li	a2,0
    800028ac:	00a00593          	li	a1,10
    800028b0:	00048513          	mv	a0,s1
    800028b4:	00001097          	auipc	ra,0x1
    800028b8:	ab8080e7          	jalr	-1352(ra) # 8000336c <_Z8printIntiii>
    800028bc:	00007517          	auipc	a0,0x7
    800028c0:	b9c50513          	addi	a0,a0,-1124 # 80009458 <_ZTV8Consumer+0x168>
    800028c4:	00001097          	auipc	ra,0x1
    800028c8:	8f8080e7          	jalr	-1800(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 16; i++) {
    800028cc:	0014849b          	addiw	s1,s1,1
    800028d0:	0ff4f493          	andi	s1,s1,255
    800028d4:	00f00793          	li	a5,15
    800028d8:	fc97f0e3          	bgeu	a5,s1,80002898 <_ZL11workerBodyDPv+0xc8>
    }

    printString("D finished!\n");
    800028dc:	00006517          	auipc	a0,0x6
    800028e0:	7cc50513          	addi	a0,a0,1996 # 800090a8 <CONSOLE_STATUS+0x98>
    800028e4:	00001097          	auipc	ra,0x1
    800028e8:	8d8080e7          	jalr	-1832(ra) # 800031bc <_Z11printStringPKc>
    finishedD = true;
    800028ec:	00100793          	li	a5,1
    800028f0:	00009717          	auipc	a4,0x9
    800028f4:	e2f70c23          	sb	a5,-456(a4) # 8000b728 <_ZL9finishedD>
    thread_dispatch();
    800028f8:	00002097          	auipc	ra,0x2
    800028fc:	01c080e7          	jalr	28(ra) # 80004914 <_Z15thread_dispatchv>
}
    80002900:	01813083          	ld	ra,24(sp)
    80002904:	01013403          	ld	s0,16(sp)
    80002908:	00813483          	ld	s1,8(sp)
    8000290c:	00013903          	ld	s2,0(sp)
    80002910:	02010113          	addi	sp,sp,32
    80002914:	00008067          	ret

0000000080002918 <_ZL11workerBodyCPv>:
static void workerBodyC(void* arg) {
    80002918:	fe010113          	addi	sp,sp,-32
    8000291c:	00113c23          	sd	ra,24(sp)
    80002920:	00813823          	sd	s0,16(sp)
    80002924:	00913423          	sd	s1,8(sp)
    80002928:	01213023          	sd	s2,0(sp)
    8000292c:	02010413          	addi	s0,sp,32
    uint8 i = 0;
    80002930:	00000493          	li	s1,0
    80002934:	0400006f          	j	80002974 <_ZL11workerBodyCPv+0x5c>
        printString("C: i="); printInt(i); printString("\n");
    80002938:	00006517          	auipc	a0,0x6
    8000293c:	71850513          	addi	a0,a0,1816 # 80009050 <CONSOLE_STATUS+0x40>
    80002940:	00001097          	auipc	ra,0x1
    80002944:	87c080e7          	jalr	-1924(ra) # 800031bc <_Z11printStringPKc>
    80002948:	00000613          	li	a2,0
    8000294c:	00a00593          	li	a1,10
    80002950:	00048513          	mv	a0,s1
    80002954:	00001097          	auipc	ra,0x1
    80002958:	a18080e7          	jalr	-1512(ra) # 8000336c <_Z8printIntiii>
    8000295c:	00007517          	auipc	a0,0x7
    80002960:	afc50513          	addi	a0,a0,-1284 # 80009458 <_ZTV8Consumer+0x168>
    80002964:	00001097          	auipc	ra,0x1
    80002968:	858080e7          	jalr	-1960(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 3; i++) {
    8000296c:	0014849b          	addiw	s1,s1,1
    80002970:	0ff4f493          	andi	s1,s1,255
    80002974:	00200793          	li	a5,2
    80002978:	fc97f0e3          	bgeu	a5,s1,80002938 <_ZL11workerBodyCPv+0x20>
    printString("C: dispatch\n");
    8000297c:	00006517          	auipc	a0,0x6
    80002980:	6dc50513          	addi	a0,a0,1756 # 80009058 <CONSOLE_STATUS+0x48>
    80002984:	00001097          	auipc	ra,0x1
    80002988:	838080e7          	jalr	-1992(ra) # 800031bc <_Z11printStringPKc>
    __asm__ ("li t1, 7");
    8000298c:	00700313          	li	t1,7
    thread_dispatch();
    80002990:	00002097          	auipc	ra,0x2
    80002994:	f84080e7          	jalr	-124(ra) # 80004914 <_Z15thread_dispatchv>
    __asm__ ("mv %[t1], t1" : [t1] "=r"(t1));
    80002998:	00030913          	mv	s2,t1
    printString("C: t1="); printInt(t1); printString("\n");
    8000299c:	00006517          	auipc	a0,0x6
    800029a0:	6cc50513          	addi	a0,a0,1740 # 80009068 <CONSOLE_STATUS+0x58>
    800029a4:	00001097          	auipc	ra,0x1
    800029a8:	818080e7          	jalr	-2024(ra) # 800031bc <_Z11printStringPKc>
    800029ac:	00000613          	li	a2,0
    800029b0:	00a00593          	li	a1,10
    800029b4:	0009051b          	sext.w	a0,s2
    800029b8:	00001097          	auipc	ra,0x1
    800029bc:	9b4080e7          	jalr	-1612(ra) # 8000336c <_Z8printIntiii>
    800029c0:	00007517          	auipc	a0,0x7
    800029c4:	a9850513          	addi	a0,a0,-1384 # 80009458 <_ZTV8Consumer+0x168>
    800029c8:	00000097          	auipc	ra,0x0
    800029cc:	7f4080e7          	jalr	2036(ra) # 800031bc <_Z11printStringPKc>
    uint64 result = fibonacci(12);
    800029d0:	00c00513          	li	a0,12
    800029d4:	00000097          	auipc	ra,0x0
    800029d8:	d88080e7          	jalr	-632(ra) # 8000275c <_ZL9fibonaccim>
    800029dc:	00050913          	mv	s2,a0
    printString("C: fibonaci="); printInt(result); printString("\n");
    800029e0:	00006517          	auipc	a0,0x6
    800029e4:	69050513          	addi	a0,a0,1680 # 80009070 <CONSOLE_STATUS+0x60>
    800029e8:	00000097          	auipc	ra,0x0
    800029ec:	7d4080e7          	jalr	2004(ra) # 800031bc <_Z11printStringPKc>
    800029f0:	00000613          	li	a2,0
    800029f4:	00a00593          	li	a1,10
    800029f8:	0009051b          	sext.w	a0,s2
    800029fc:	00001097          	auipc	ra,0x1
    80002a00:	970080e7          	jalr	-1680(ra) # 8000336c <_Z8printIntiii>
    80002a04:	00007517          	auipc	a0,0x7
    80002a08:	a5450513          	addi	a0,a0,-1452 # 80009458 <_ZTV8Consumer+0x168>
    80002a0c:	00000097          	auipc	ra,0x0
    80002a10:	7b0080e7          	jalr	1968(ra) # 800031bc <_Z11printStringPKc>
    80002a14:	0400006f          	j	80002a54 <_ZL11workerBodyCPv+0x13c>
        printString("C: i="); printInt(i); printString("\n");
    80002a18:	00006517          	auipc	a0,0x6
    80002a1c:	63850513          	addi	a0,a0,1592 # 80009050 <CONSOLE_STATUS+0x40>
    80002a20:	00000097          	auipc	ra,0x0
    80002a24:	79c080e7          	jalr	1948(ra) # 800031bc <_Z11printStringPKc>
    80002a28:	00000613          	li	a2,0
    80002a2c:	00a00593          	li	a1,10
    80002a30:	00048513          	mv	a0,s1
    80002a34:	00001097          	auipc	ra,0x1
    80002a38:	938080e7          	jalr	-1736(ra) # 8000336c <_Z8printIntiii>
    80002a3c:	00007517          	auipc	a0,0x7
    80002a40:	a1c50513          	addi	a0,a0,-1508 # 80009458 <_ZTV8Consumer+0x168>
    80002a44:	00000097          	auipc	ra,0x0
    80002a48:	778080e7          	jalr	1912(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 6; i++) {
    80002a4c:	0014849b          	addiw	s1,s1,1
    80002a50:	0ff4f493          	andi	s1,s1,255
    80002a54:	00500793          	li	a5,5
    80002a58:	fc97f0e3          	bgeu	a5,s1,80002a18 <_ZL11workerBodyCPv+0x100>
    printString("A finished!\n");
    80002a5c:	00006517          	auipc	a0,0x6
    80002a60:	5cc50513          	addi	a0,a0,1484 # 80009028 <CONSOLE_STATUS+0x18>
    80002a64:	00000097          	auipc	ra,0x0
    80002a68:	758080e7          	jalr	1880(ra) # 800031bc <_Z11printStringPKc>
    finishedC = true;
    80002a6c:	00100793          	li	a5,1
    80002a70:	00009717          	auipc	a4,0x9
    80002a74:	caf70ca3          	sb	a5,-839(a4) # 8000b729 <_ZL9finishedC>
    thread_dispatch();
    80002a78:	00002097          	auipc	ra,0x2
    80002a7c:	e9c080e7          	jalr	-356(ra) # 80004914 <_Z15thread_dispatchv>
}
    80002a80:	01813083          	ld	ra,24(sp)
    80002a84:	01013403          	ld	s0,16(sp)
    80002a88:	00813483          	ld	s1,8(sp)
    80002a8c:	00013903          	ld	s2,0(sp)
    80002a90:	02010113          	addi	sp,sp,32
    80002a94:	00008067          	ret

0000000080002a98 <_ZL11workerBodyBPv>:
static void workerBodyB(void* arg) {
    80002a98:	fe010113          	addi	sp,sp,-32
    80002a9c:	00113c23          	sd	ra,24(sp)
    80002aa0:	00813823          	sd	s0,16(sp)
    80002aa4:	00913423          	sd	s1,8(sp)
    80002aa8:	01213023          	sd	s2,0(sp)
    80002aac:	02010413          	addi	s0,sp,32
    for (uint64 i = 0; i < 16; i++) {
    80002ab0:	00000913          	li	s2,0
    80002ab4:	0380006f          	j	80002aec <_ZL11workerBodyBPv+0x54>
            thread_dispatch();
    80002ab8:	00002097          	auipc	ra,0x2
    80002abc:	e5c080e7          	jalr	-420(ra) # 80004914 <_Z15thread_dispatchv>
        for (uint64 j = 0; j < 10000; j++) {
    80002ac0:	00148493          	addi	s1,s1,1
    80002ac4:	000027b7          	lui	a5,0x2
    80002ac8:	70f78793          	addi	a5,a5,1807 # 270f <_entry-0x7fffd8f1>
    80002acc:	0097ee63          	bltu	a5,s1,80002ae8 <_ZL11workerBodyBPv+0x50>
            for (uint64 k = 0; k < 30000; k++) { /* busy wait */ }
    80002ad0:	00000713          	li	a4,0
    80002ad4:	000077b7          	lui	a5,0x7
    80002ad8:	52f78793          	addi	a5,a5,1327 # 752f <_entry-0x7fff8ad1>
    80002adc:	fce7eee3          	bltu	a5,a4,80002ab8 <_ZL11workerBodyBPv+0x20>
    80002ae0:	00170713          	addi	a4,a4,1
    80002ae4:	ff1ff06f          	j	80002ad4 <_ZL11workerBodyBPv+0x3c>
    for (uint64 i = 0; i < 16; i++) {
    80002ae8:	00190913          	addi	s2,s2,1
    80002aec:	00f00793          	li	a5,15
    80002af0:	0527e063          	bltu	a5,s2,80002b30 <_ZL11workerBodyBPv+0x98>
        printString("B: i="); printInt(i); printString("\n");
    80002af4:	00006517          	auipc	a0,0x6
    80002af8:	54450513          	addi	a0,a0,1348 # 80009038 <CONSOLE_STATUS+0x28>
    80002afc:	00000097          	auipc	ra,0x0
    80002b00:	6c0080e7          	jalr	1728(ra) # 800031bc <_Z11printStringPKc>
    80002b04:	00000613          	li	a2,0
    80002b08:	00a00593          	li	a1,10
    80002b0c:	0009051b          	sext.w	a0,s2
    80002b10:	00001097          	auipc	ra,0x1
    80002b14:	85c080e7          	jalr	-1956(ra) # 8000336c <_Z8printIntiii>
    80002b18:	00007517          	auipc	a0,0x7
    80002b1c:	94050513          	addi	a0,a0,-1728 # 80009458 <_ZTV8Consumer+0x168>
    80002b20:	00000097          	auipc	ra,0x0
    80002b24:	69c080e7          	jalr	1692(ra) # 800031bc <_Z11printStringPKc>
        for (uint64 j = 0; j < 10000; j++) {
    80002b28:	00000493          	li	s1,0
    80002b2c:	f99ff06f          	j	80002ac4 <_ZL11workerBodyBPv+0x2c>
    printString("B finished!\n");
    80002b30:	00006517          	auipc	a0,0x6
    80002b34:	51050513          	addi	a0,a0,1296 # 80009040 <CONSOLE_STATUS+0x30>
    80002b38:	00000097          	auipc	ra,0x0
    80002b3c:	684080e7          	jalr	1668(ra) # 800031bc <_Z11printStringPKc>
    finishedB = true;
    80002b40:	00100793          	li	a5,1
    80002b44:	00009717          	auipc	a4,0x9
    80002b48:	bef70323          	sb	a5,-1050(a4) # 8000b72a <_ZL9finishedB>
    thread_dispatch();
    80002b4c:	00002097          	auipc	ra,0x2
    80002b50:	dc8080e7          	jalr	-568(ra) # 80004914 <_Z15thread_dispatchv>
}
    80002b54:	01813083          	ld	ra,24(sp)
    80002b58:	01013403          	ld	s0,16(sp)
    80002b5c:	00813483          	ld	s1,8(sp)
    80002b60:	00013903          	ld	s2,0(sp)
    80002b64:	02010113          	addi	sp,sp,32
    80002b68:	00008067          	ret

0000000080002b6c <_ZL11workerBodyAPv>:
static void workerBodyA(void* arg) {
    80002b6c:	fe010113          	addi	sp,sp,-32
    80002b70:	00113c23          	sd	ra,24(sp)
    80002b74:	00813823          	sd	s0,16(sp)
    80002b78:	00913423          	sd	s1,8(sp)
    80002b7c:	01213023          	sd	s2,0(sp)
    80002b80:	02010413          	addi	s0,sp,32
    for (uint64 i = 0; i < 10; i++) {
    80002b84:	00000913          	li	s2,0
    80002b88:	0380006f          	j	80002bc0 <_ZL11workerBodyAPv+0x54>
            thread_dispatch();
    80002b8c:	00002097          	auipc	ra,0x2
    80002b90:	d88080e7          	jalr	-632(ra) # 80004914 <_Z15thread_dispatchv>
        for (uint64 j = 0; j < 10000; j++) {
    80002b94:	00148493          	addi	s1,s1,1
    80002b98:	000027b7          	lui	a5,0x2
    80002b9c:	70f78793          	addi	a5,a5,1807 # 270f <_entry-0x7fffd8f1>
    80002ba0:	0097ee63          	bltu	a5,s1,80002bbc <_ZL11workerBodyAPv+0x50>
            for (uint64 k = 0; k < 30000; k++) { /* busy wait */ }
    80002ba4:	00000713          	li	a4,0
    80002ba8:	000077b7          	lui	a5,0x7
    80002bac:	52f78793          	addi	a5,a5,1327 # 752f <_entry-0x7fff8ad1>
    80002bb0:	fce7eee3          	bltu	a5,a4,80002b8c <_ZL11workerBodyAPv+0x20>
    80002bb4:	00170713          	addi	a4,a4,1
    80002bb8:	ff1ff06f          	j	80002ba8 <_ZL11workerBodyAPv+0x3c>
    for (uint64 i = 0; i < 10; i++) {
    80002bbc:	00190913          	addi	s2,s2,1
    80002bc0:	00900793          	li	a5,9
    80002bc4:	0527e063          	bltu	a5,s2,80002c04 <_ZL11workerBodyAPv+0x98>
        printString("A: i="); printInt(i); printString("\n");
    80002bc8:	00006517          	auipc	a0,0x6
    80002bcc:	45850513          	addi	a0,a0,1112 # 80009020 <CONSOLE_STATUS+0x10>
    80002bd0:	00000097          	auipc	ra,0x0
    80002bd4:	5ec080e7          	jalr	1516(ra) # 800031bc <_Z11printStringPKc>
    80002bd8:	00000613          	li	a2,0
    80002bdc:	00a00593          	li	a1,10
    80002be0:	0009051b          	sext.w	a0,s2
    80002be4:	00000097          	auipc	ra,0x0
    80002be8:	788080e7          	jalr	1928(ra) # 8000336c <_Z8printIntiii>
    80002bec:	00007517          	auipc	a0,0x7
    80002bf0:	86c50513          	addi	a0,a0,-1940 # 80009458 <_ZTV8Consumer+0x168>
    80002bf4:	00000097          	auipc	ra,0x0
    80002bf8:	5c8080e7          	jalr	1480(ra) # 800031bc <_Z11printStringPKc>
        for (uint64 j = 0; j < 10000; j++) {
    80002bfc:	00000493          	li	s1,0
    80002c00:	f99ff06f          	j	80002b98 <_ZL11workerBodyAPv+0x2c>
    printString("A finished!\n");
    80002c04:	00006517          	auipc	a0,0x6
    80002c08:	42450513          	addi	a0,a0,1060 # 80009028 <CONSOLE_STATUS+0x18>
    80002c0c:	00000097          	auipc	ra,0x0
    80002c10:	5b0080e7          	jalr	1456(ra) # 800031bc <_Z11printStringPKc>
    finishedA = true;
    80002c14:	00100793          	li	a5,1
    80002c18:	00009717          	auipc	a4,0x9
    80002c1c:	b0f709a3          	sb	a5,-1261(a4) # 8000b72b <_ZL9finishedA>
}
    80002c20:	01813083          	ld	ra,24(sp)
    80002c24:	01013403          	ld	s0,16(sp)
    80002c28:	00813483          	ld	s1,8(sp)
    80002c2c:	00013903          	ld	s2,0(sp)
    80002c30:	02010113          	addi	sp,sp,32
    80002c34:	00008067          	ret

0000000080002c38 <_Z18Threads_C_API_testv>:


void Threads_C_API_test() {
    80002c38:	fd010113          	addi	sp,sp,-48
    80002c3c:	02113423          	sd	ra,40(sp)
    80002c40:	02813023          	sd	s0,32(sp)
    80002c44:	03010413          	addi	s0,sp,48
    thread_t threads[4];
    thread_create(&threads[0], workerBodyA, nullptr);
    80002c48:	00000613          	li	a2,0
    80002c4c:	00000597          	auipc	a1,0x0
    80002c50:	f2058593          	addi	a1,a1,-224 # 80002b6c <_ZL11workerBodyAPv>
    80002c54:	fd040513          	addi	a0,s0,-48
    80002c58:	00002097          	auipc	ra,0x2
    80002c5c:	c18080e7          	jalr	-1000(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    printString("ThreadA created\n");
    80002c60:	00006517          	auipc	a0,0x6
    80002c64:	45850513          	addi	a0,a0,1112 # 800090b8 <CONSOLE_STATUS+0xa8>
    80002c68:	00000097          	auipc	ra,0x0
    80002c6c:	554080e7          	jalr	1364(ra) # 800031bc <_Z11printStringPKc>

    thread_create(&threads[1], workerBodyB, nullptr);
    80002c70:	00000613          	li	a2,0
    80002c74:	00000597          	auipc	a1,0x0
    80002c78:	e2458593          	addi	a1,a1,-476 # 80002a98 <_ZL11workerBodyBPv>
    80002c7c:	fd840513          	addi	a0,s0,-40
    80002c80:	00002097          	auipc	ra,0x2
    80002c84:	bf0080e7          	jalr	-1040(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    printString("ThreadB created\n");
    80002c88:	00006517          	auipc	a0,0x6
    80002c8c:	44850513          	addi	a0,a0,1096 # 800090d0 <CONSOLE_STATUS+0xc0>
    80002c90:	00000097          	auipc	ra,0x0
    80002c94:	52c080e7          	jalr	1324(ra) # 800031bc <_Z11printStringPKc>

    thread_create(&threads[2], workerBodyC, nullptr);
    80002c98:	00000613          	li	a2,0
    80002c9c:	00000597          	auipc	a1,0x0
    80002ca0:	c7c58593          	addi	a1,a1,-900 # 80002918 <_ZL11workerBodyCPv>
    80002ca4:	fe040513          	addi	a0,s0,-32
    80002ca8:	00002097          	auipc	ra,0x2
    80002cac:	bc8080e7          	jalr	-1080(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    printString("ThreadC created\n");
    80002cb0:	00006517          	auipc	a0,0x6
    80002cb4:	43850513          	addi	a0,a0,1080 # 800090e8 <CONSOLE_STATUS+0xd8>
    80002cb8:	00000097          	auipc	ra,0x0
    80002cbc:	504080e7          	jalr	1284(ra) # 800031bc <_Z11printStringPKc>

    thread_create(&threads[3], workerBodyD, nullptr);
    80002cc0:	00000613          	li	a2,0
    80002cc4:	00000597          	auipc	a1,0x0
    80002cc8:	b0c58593          	addi	a1,a1,-1268 # 800027d0 <_ZL11workerBodyDPv>
    80002ccc:	fe840513          	addi	a0,s0,-24
    80002cd0:	00002097          	auipc	ra,0x2
    80002cd4:	ba0080e7          	jalr	-1120(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    printString("ThreadD created\n");
    80002cd8:	00006517          	auipc	a0,0x6
    80002cdc:	42850513          	addi	a0,a0,1064 # 80009100 <CONSOLE_STATUS+0xf0>
    80002ce0:	00000097          	auipc	ra,0x0
    80002ce4:	4dc080e7          	jalr	1244(ra) # 800031bc <_Z11printStringPKc>
    80002ce8:	00c0006f          	j	80002cf4 <_Z18Threads_C_API_testv+0xbc>

    while (!(finishedA && finishedB && finishedC && finishedD)) {
        thread_dispatch();
    80002cec:	00002097          	auipc	ra,0x2
    80002cf0:	c28080e7          	jalr	-984(ra) # 80004914 <_Z15thread_dispatchv>
    while (!(finishedA && finishedB && finishedC && finishedD)) {
    80002cf4:	00009797          	auipc	a5,0x9
    80002cf8:	a377c783          	lbu	a5,-1481(a5) # 8000b72b <_ZL9finishedA>
    80002cfc:	fe0788e3          	beqz	a5,80002cec <_Z18Threads_C_API_testv+0xb4>
    80002d00:	00009797          	auipc	a5,0x9
    80002d04:	a2a7c783          	lbu	a5,-1494(a5) # 8000b72a <_ZL9finishedB>
    80002d08:	fe0782e3          	beqz	a5,80002cec <_Z18Threads_C_API_testv+0xb4>
    80002d0c:	00009797          	auipc	a5,0x9
    80002d10:	a1d7c783          	lbu	a5,-1507(a5) # 8000b729 <_ZL9finishedC>
    80002d14:	fc078ce3          	beqz	a5,80002cec <_Z18Threads_C_API_testv+0xb4>
    80002d18:	00009797          	auipc	a5,0x9
    80002d1c:	a107c783          	lbu	a5,-1520(a5) # 8000b728 <_ZL9finishedD>
    80002d20:	fc0786e3          	beqz	a5,80002cec <_Z18Threads_C_API_testv+0xb4>
    }

}
    80002d24:	02813083          	ld	ra,40(sp)
    80002d28:	02013403          	ld	s0,32(sp)
    80002d2c:	03010113          	addi	sp,sp,48
    80002d30:	00008067          	ret

0000000080002d34 <_Z8userMainv>:
#include "../test/ConsumerProducer_CPP_API_test.hpp"
#include "System_Mode_test.hpp"

#endif

void userMain() {
    80002d34:	fe010113          	addi	sp,sp,-32
    80002d38:	00113c23          	sd	ra,24(sp)
    80002d3c:	00813823          	sd	s0,16(sp)
    80002d40:	00913423          	sd	s1,8(sp)
    80002d44:	02010413          	addi	s0,sp,32
    printString("Unesite broj testa? [1-7]\n");
    80002d48:	00006517          	auipc	a0,0x6
    80002d4c:	5d050513          	addi	a0,a0,1488 # 80009318 <_ZTV8Consumer+0x28>
    80002d50:	00000097          	auipc	ra,0x0
    80002d54:	46c080e7          	jalr	1132(ra) # 800031bc <_Z11printStringPKc>
    int test = getc() - '0';
    80002d58:	00002097          	auipc	ra,0x2
    80002d5c:	d24080e7          	jalr	-732(ra) # 80004a7c <_Z4getcv>
    80002d60:	fd05049b          	addiw	s1,a0,-48
    putc((char)(test + '0'));
    80002d64:	00002097          	auipc	ra,0x2
    80002d68:	d54080e7          	jalr	-684(ra) # 80004ab8 <_Z4putcc>
    getc(); // Enter posle broja
    80002d6c:	00002097          	auipc	ra,0x2
    80002d70:	d10080e7          	jalr	-752(ra) # 80004a7c <_Z4getcv>
    putc('\n');
    80002d74:	00a00513          	li	a0,10
    80002d78:	00002097          	auipc	ra,0x2
    80002d7c:	d40080e7          	jalr	-704(ra) # 80004ab8 <_Z4putcc>
            printString("Nije navedeno da je zadatak 4 implementiran\n");
            return;
        }
    }

    switch (test) {
    80002d80:	00700793          	li	a5,7
    80002d84:	1097e263          	bltu	a5,s1,80002e88 <_Z8userMainv+0x154>
    80002d88:	00249493          	slli	s1,s1,0x2
    80002d8c:	00006717          	auipc	a4,0x6
    80002d90:	7e470713          	addi	a4,a4,2020 # 80009570 <_ZTV8Consumer+0x280>
    80002d94:	00e484b3          	add	s1,s1,a4
    80002d98:	0004a783          	lw	a5,0(s1)
    80002d9c:	00e787b3          	add	a5,a5,a4
    80002da0:	00078067          	jr	a5
        case 1:
#if LEVEL_2_IMPLEMENTED == 1
            Threads_C_API_test();
    80002da4:	00000097          	auipc	ra,0x0
    80002da8:	e94080e7          	jalr	-364(ra) # 80002c38 <_Z18Threads_C_API_testv>
            printString("TEST 1 (zadatak 2, niti C API i sinhrona promena konteksta)\n");
    80002dac:	00006517          	auipc	a0,0x6
    80002db0:	58c50513          	addi	a0,a0,1420 # 80009338 <_ZTV8Consumer+0x48>
    80002db4:	00000097          	auipc	ra,0x0
    80002db8:	408080e7          	jalr	1032(ra) # 800031bc <_Z11printStringPKc>
#endif
            break;
        default:
            printString("Niste uneli odgovarajuci broj za test\n");
    }
    80002dbc:	01813083          	ld	ra,24(sp)
    80002dc0:	01013403          	ld	s0,16(sp)
    80002dc4:	00813483          	ld	s1,8(sp)
    80002dc8:	02010113          	addi	sp,sp,32
    80002dcc:	00008067          	ret
            Threads_CPP_API_test();
    80002dd0:	fffff097          	auipc	ra,0xfffff
    80002dd4:	85c080e7          	jalr	-1956(ra) # 8000162c <_Z20Threads_CPP_API_testv>
            printString("TEST 2 (zadatak 2., niti CPP API i sinhrona promena konteksta)\n");
    80002dd8:	00006517          	auipc	a0,0x6
    80002ddc:	5a050513          	addi	a0,a0,1440 # 80009378 <_ZTV8Consumer+0x88>
    80002de0:	00000097          	auipc	ra,0x0
    80002de4:	3dc080e7          	jalr	988(ra) # 800031bc <_Z11printStringPKc>
            break;
    80002de8:	fd5ff06f          	j	80002dbc <_Z8userMainv+0x88>
            producerConsumer_C_API();
    80002dec:	fffff097          	auipc	ra,0xfffff
    80002df0:	6a4080e7          	jalr	1700(ra) # 80002490 <_Z22producerConsumer_C_APIv>
            printString("TEST 3 (zadatak 3., kompletan C API sa semaforima, sinhrona promena konteksta)\n");
    80002df4:	00006517          	auipc	a0,0x6
    80002df8:	5c450513          	addi	a0,a0,1476 # 800093b8 <_ZTV8Consumer+0xc8>
    80002dfc:	00000097          	auipc	ra,0x0
    80002e00:	3c0080e7          	jalr	960(ra) # 800031bc <_Z11printStringPKc>
            break;
    80002e04:	fb9ff06f          	j	80002dbc <_Z8userMainv+0x88>
            producerConsumer_CPP_Sync_API();
    80002e08:	00001097          	auipc	ra,0x1
    80002e0c:	2ac080e7          	jalr	684(ra) # 800040b4 <_Z29producerConsumer_CPP_Sync_APIv>
            printString("TEST 4 (zadatak 3., kompletan CPP API sa semaforima, sinhrona promena konteksta)\n");
    80002e10:	00006517          	auipc	a0,0x6
    80002e14:	5f850513          	addi	a0,a0,1528 # 80009408 <_ZTV8Consumer+0x118>
    80002e18:	00000097          	auipc	ra,0x0
    80002e1c:	3a4080e7          	jalr	932(ra) # 800031bc <_Z11printStringPKc>
            break;
    80002e20:	f9dff06f          	j	80002dbc <_Z8userMainv+0x88>
            testSleeping();
    80002e24:	00002097          	auipc	ra,0x2
    80002e28:	974080e7          	jalr	-1676(ra) # 80004798 <_Z12testSleepingv>
            printString("TEST 5 (zadatak 4., thread_sleep test C API)\n");
    80002e2c:	00006517          	auipc	a0,0x6
    80002e30:	63450513          	addi	a0,a0,1588 # 80009460 <_ZTV8Consumer+0x170>
    80002e34:	00000097          	auipc	ra,0x0
    80002e38:	388080e7          	jalr	904(ra) # 800031bc <_Z11printStringPKc>
            break;
    80002e3c:	f81ff06f          	j	80002dbc <_Z8userMainv+0x88>
            testConsumerProducer();
    80002e40:	fffff097          	auipc	ra,0xfffff
    80002e44:	cac080e7          	jalr	-852(ra) # 80001aec <_Z20testConsumerProducerv>
            printString("TEST 6 (zadatak 4. CPP API i asinhrona promena konteksta)\n");
    80002e48:	00006517          	auipc	a0,0x6
    80002e4c:	64850513          	addi	a0,a0,1608 # 80009490 <_ZTV8Consumer+0x1a0>
    80002e50:	00000097          	auipc	ra,0x0
    80002e54:	36c080e7          	jalr	876(ra) # 800031bc <_Z11printStringPKc>
            break;
    80002e58:	f65ff06f          	j	80002dbc <_Z8userMainv+0x88>
            System_Mode_test();
    80002e5c:	00001097          	auipc	ra,0x1
    80002e60:	f14080e7          	jalr	-236(ra) # 80003d70 <_Z16System_Mode_testv>
            printString("Test se nije uspesno zavrsio\n");
    80002e64:	00006517          	auipc	a0,0x6
    80002e68:	66c50513          	addi	a0,a0,1644 # 800094d0 <_ZTV8Consumer+0x1e0>
    80002e6c:	00000097          	auipc	ra,0x0
    80002e70:	350080e7          	jalr	848(ra) # 800031bc <_Z11printStringPKc>
            printString("TEST 7 (zadatak 2., testiranje da li se korisnicki kod izvrsava u korisnickom rezimu)\n");
    80002e74:	00006517          	auipc	a0,0x6
    80002e78:	67c50513          	addi	a0,a0,1660 # 800094f0 <_ZTV8Consumer+0x200>
    80002e7c:	00000097          	auipc	ra,0x0
    80002e80:	340080e7          	jalr	832(ra) # 800031bc <_Z11printStringPKc>
            break;
    80002e84:	f39ff06f          	j	80002dbc <_Z8userMainv+0x88>
            printString("Niste uneli odgovarajuci broj za test\n");
    80002e88:	00006517          	auipc	a0,0x6
    80002e8c:	6c050513          	addi	a0,a0,1728 # 80009548 <_ZTV8Consumer+0x258>
    80002e90:	00000097          	auipc	ra,0x0
    80002e94:	32c080e7          	jalr	812(ra) # 800031bc <_Z11printStringPKc>
    80002e98:	f25ff06f          	j	80002dbc <_Z8userMainv+0x88>

0000000080002e9c <_ZN6BufferC1Ei>:
#include "buffer.hpp"

Buffer::Buffer(int _cap) : cap(_cap + 1), head(0), tail(0) {
    80002e9c:	fe010113          	addi	sp,sp,-32
    80002ea0:	00113c23          	sd	ra,24(sp)
    80002ea4:	00813823          	sd	s0,16(sp)
    80002ea8:	00913423          	sd	s1,8(sp)
    80002eac:	01213023          	sd	s2,0(sp)
    80002eb0:	02010413          	addi	s0,sp,32
    80002eb4:	00050493          	mv	s1,a0
    80002eb8:	00058913          	mv	s2,a1
    80002ebc:	0015879b          	addiw	a5,a1,1
    80002ec0:	0007851b          	sext.w	a0,a5
    80002ec4:	00f4a023          	sw	a5,0(s1)
    80002ec8:	0004a823          	sw	zero,16(s1)
    80002ecc:	0004aa23          	sw	zero,20(s1)
    buffer = (int *)mem_alloc(sizeof(int) * cap);
    80002ed0:	00251513          	slli	a0,a0,0x2
    80002ed4:	00002097          	auipc	ra,0x2
    80002ed8:	94c080e7          	jalr	-1716(ra) # 80004820 <_Z9mem_allocm>
    80002edc:	00a4b423          	sd	a0,8(s1)
    sem_open(&itemAvailable, 0);
    80002ee0:	00000593          	li	a1,0
    80002ee4:	02048513          	addi	a0,s1,32
    80002ee8:	00002097          	auipc	ra,0x2
    80002eec:	a4c080e7          	jalr	-1460(ra) # 80004934 <_Z8sem_openPP10KSemaphorej>
    sem_open(&spaceAvailable, _cap);
    80002ef0:	00090593          	mv	a1,s2
    80002ef4:	01848513          	addi	a0,s1,24
    80002ef8:	00002097          	auipc	ra,0x2
    80002efc:	a3c080e7          	jalr	-1476(ra) # 80004934 <_Z8sem_openPP10KSemaphorej>
    sem_open(&mutexHead, 1);
    80002f00:	00100593          	li	a1,1
    80002f04:	02848513          	addi	a0,s1,40
    80002f08:	00002097          	auipc	ra,0x2
    80002f0c:	a2c080e7          	jalr	-1492(ra) # 80004934 <_Z8sem_openPP10KSemaphorej>
    sem_open(&mutexTail, 1);
    80002f10:	00100593          	li	a1,1
    80002f14:	03048513          	addi	a0,s1,48
    80002f18:	00002097          	auipc	ra,0x2
    80002f1c:	a1c080e7          	jalr	-1508(ra) # 80004934 <_Z8sem_openPP10KSemaphorej>
}
    80002f20:	01813083          	ld	ra,24(sp)
    80002f24:	01013403          	ld	s0,16(sp)
    80002f28:	00813483          	ld	s1,8(sp)
    80002f2c:	00013903          	ld	s2,0(sp)
    80002f30:	02010113          	addi	sp,sp,32
    80002f34:	00008067          	ret

0000000080002f38 <_ZN6Buffer3putEi>:
    sem_close(spaceAvailable);
    sem_close(mutexTail);
    sem_close(mutexHead);
}

void Buffer::put(int val) {
    80002f38:	fe010113          	addi	sp,sp,-32
    80002f3c:	00113c23          	sd	ra,24(sp)
    80002f40:	00813823          	sd	s0,16(sp)
    80002f44:	00913423          	sd	s1,8(sp)
    80002f48:	01213023          	sd	s2,0(sp)
    80002f4c:	02010413          	addi	s0,sp,32
    80002f50:	00050493          	mv	s1,a0
    80002f54:	00058913          	mv	s2,a1
    sem_wait(spaceAvailable);
    80002f58:	01853503          	ld	a0,24(a0)
    80002f5c:	00002097          	auipc	ra,0x2
    80002f60:	a38080e7          	jalr	-1480(ra) # 80004994 <_Z8sem_waitP10KSemaphore>

    sem_wait(mutexTail);
    80002f64:	0304b503          	ld	a0,48(s1)
    80002f68:	00002097          	auipc	ra,0x2
    80002f6c:	a2c080e7          	jalr	-1492(ra) # 80004994 <_Z8sem_waitP10KSemaphore>
    buffer[tail] = val;
    80002f70:	0084b783          	ld	a5,8(s1)
    80002f74:	0144a703          	lw	a4,20(s1)
    80002f78:	00271713          	slli	a4,a4,0x2
    80002f7c:	00e787b3          	add	a5,a5,a4
    80002f80:	0127a023          	sw	s2,0(a5)
    tail = (tail + 1) % cap;
    80002f84:	0144a783          	lw	a5,20(s1)
    80002f88:	0017879b          	addiw	a5,a5,1
    80002f8c:	0004a703          	lw	a4,0(s1)
    80002f90:	02e7e7bb          	remw	a5,a5,a4
    80002f94:	00f4aa23          	sw	a5,20(s1)
    sem_signal(mutexTail);
    80002f98:	0304b503          	ld	a0,48(s1)
    80002f9c:	00002097          	auipc	ra,0x2
    80002fa0:	a20080e7          	jalr	-1504(ra) # 800049bc <_Z10sem_signalP10KSemaphore>

    sem_signal(itemAvailable);
    80002fa4:	0204b503          	ld	a0,32(s1)
    80002fa8:	00002097          	auipc	ra,0x2
    80002fac:	a14080e7          	jalr	-1516(ra) # 800049bc <_Z10sem_signalP10KSemaphore>

}
    80002fb0:	01813083          	ld	ra,24(sp)
    80002fb4:	01013403          	ld	s0,16(sp)
    80002fb8:	00813483          	ld	s1,8(sp)
    80002fbc:	00013903          	ld	s2,0(sp)
    80002fc0:	02010113          	addi	sp,sp,32
    80002fc4:	00008067          	ret

0000000080002fc8 <_ZN6Buffer3getEv>:

int Buffer::get() {
    80002fc8:	fe010113          	addi	sp,sp,-32
    80002fcc:	00113c23          	sd	ra,24(sp)
    80002fd0:	00813823          	sd	s0,16(sp)
    80002fd4:	00913423          	sd	s1,8(sp)
    80002fd8:	01213023          	sd	s2,0(sp)
    80002fdc:	02010413          	addi	s0,sp,32
    80002fe0:	00050493          	mv	s1,a0
    sem_wait(itemAvailable);
    80002fe4:	02053503          	ld	a0,32(a0)
    80002fe8:	00002097          	auipc	ra,0x2
    80002fec:	9ac080e7          	jalr	-1620(ra) # 80004994 <_Z8sem_waitP10KSemaphore>

    sem_wait(mutexHead);
    80002ff0:	0284b503          	ld	a0,40(s1)
    80002ff4:	00002097          	auipc	ra,0x2
    80002ff8:	9a0080e7          	jalr	-1632(ra) # 80004994 <_Z8sem_waitP10KSemaphore>

    int ret = buffer[head];
    80002ffc:	0084b703          	ld	a4,8(s1)
    80003000:	0104a783          	lw	a5,16(s1)
    80003004:	00279693          	slli	a3,a5,0x2
    80003008:	00d70733          	add	a4,a4,a3
    8000300c:	00072903          	lw	s2,0(a4)
    head = (head + 1) % cap;
    80003010:	0017879b          	addiw	a5,a5,1
    80003014:	0004a703          	lw	a4,0(s1)
    80003018:	02e7e7bb          	remw	a5,a5,a4
    8000301c:	00f4a823          	sw	a5,16(s1)
    sem_signal(mutexHead);
    80003020:	0284b503          	ld	a0,40(s1)
    80003024:	00002097          	auipc	ra,0x2
    80003028:	998080e7          	jalr	-1640(ra) # 800049bc <_Z10sem_signalP10KSemaphore>

    sem_signal(spaceAvailable);
    8000302c:	0184b503          	ld	a0,24(s1)
    80003030:	00002097          	auipc	ra,0x2
    80003034:	98c080e7          	jalr	-1652(ra) # 800049bc <_Z10sem_signalP10KSemaphore>

    return ret;
}
    80003038:	00090513          	mv	a0,s2
    8000303c:	01813083          	ld	ra,24(sp)
    80003040:	01013403          	ld	s0,16(sp)
    80003044:	00813483          	ld	s1,8(sp)
    80003048:	00013903          	ld	s2,0(sp)
    8000304c:	02010113          	addi	sp,sp,32
    80003050:	00008067          	ret

0000000080003054 <_ZN6Buffer6getCntEv>:

int Buffer::getCnt() {
    80003054:	fe010113          	addi	sp,sp,-32
    80003058:	00113c23          	sd	ra,24(sp)
    8000305c:	00813823          	sd	s0,16(sp)
    80003060:	00913423          	sd	s1,8(sp)
    80003064:	01213023          	sd	s2,0(sp)
    80003068:	02010413          	addi	s0,sp,32
    8000306c:	00050493          	mv	s1,a0
    int ret;

    sem_wait(mutexHead);
    80003070:	02853503          	ld	a0,40(a0)
    80003074:	00002097          	auipc	ra,0x2
    80003078:	920080e7          	jalr	-1760(ra) # 80004994 <_Z8sem_waitP10KSemaphore>
    sem_wait(mutexTail);
    8000307c:	0304b503          	ld	a0,48(s1)
    80003080:	00002097          	auipc	ra,0x2
    80003084:	914080e7          	jalr	-1772(ra) # 80004994 <_Z8sem_waitP10KSemaphore>

    if (tail >= head) {
    80003088:	0144a783          	lw	a5,20(s1)
    8000308c:	0104a903          	lw	s2,16(s1)
    80003090:	0327ce63          	blt	a5,s2,800030cc <_ZN6Buffer6getCntEv+0x78>
        ret = tail - head;
    80003094:	4127893b          	subw	s2,a5,s2
    } else {
        ret = cap - head + tail;
    }

    sem_signal(mutexTail);
    80003098:	0304b503          	ld	a0,48(s1)
    8000309c:	00002097          	auipc	ra,0x2
    800030a0:	920080e7          	jalr	-1760(ra) # 800049bc <_Z10sem_signalP10KSemaphore>
    sem_signal(mutexHead);
    800030a4:	0284b503          	ld	a0,40(s1)
    800030a8:	00002097          	auipc	ra,0x2
    800030ac:	914080e7          	jalr	-1772(ra) # 800049bc <_Z10sem_signalP10KSemaphore>

    return ret;
}
    800030b0:	00090513          	mv	a0,s2
    800030b4:	01813083          	ld	ra,24(sp)
    800030b8:	01013403          	ld	s0,16(sp)
    800030bc:	00813483          	ld	s1,8(sp)
    800030c0:	00013903          	ld	s2,0(sp)
    800030c4:	02010113          	addi	sp,sp,32
    800030c8:	00008067          	ret
        ret = cap - head + tail;
    800030cc:	0004a703          	lw	a4,0(s1)
    800030d0:	4127093b          	subw	s2,a4,s2
    800030d4:	00f9093b          	addw	s2,s2,a5
    800030d8:	fc1ff06f          	j	80003098 <_ZN6Buffer6getCntEv+0x44>

00000000800030dc <_ZN6BufferD1Ev>:
Buffer::~Buffer() {
    800030dc:	fe010113          	addi	sp,sp,-32
    800030e0:	00113c23          	sd	ra,24(sp)
    800030e4:	00813823          	sd	s0,16(sp)
    800030e8:	00913423          	sd	s1,8(sp)
    800030ec:	02010413          	addi	s0,sp,32
    800030f0:	00050493          	mv	s1,a0
    putc('\n');
    800030f4:	00a00513          	li	a0,10
    800030f8:	00002097          	auipc	ra,0x2
    800030fc:	9c0080e7          	jalr	-1600(ra) # 80004ab8 <_Z4putcc>
    printString("Buffer deleted!\n");
    80003100:	00006517          	auipc	a0,0x6
    80003104:	49050513          	addi	a0,a0,1168 # 80009590 <_ZTV8Consumer+0x2a0>
    80003108:	00000097          	auipc	ra,0x0
    8000310c:	0b4080e7          	jalr	180(ra) # 800031bc <_Z11printStringPKc>
    while (getCnt() > 0) {
    80003110:	00048513          	mv	a0,s1
    80003114:	00000097          	auipc	ra,0x0
    80003118:	f40080e7          	jalr	-192(ra) # 80003054 <_ZN6Buffer6getCntEv>
    8000311c:	02a05c63          	blez	a0,80003154 <_ZN6BufferD1Ev+0x78>
        char ch = buffer[head];
    80003120:	0084b783          	ld	a5,8(s1)
    80003124:	0104a703          	lw	a4,16(s1)
    80003128:	00271713          	slli	a4,a4,0x2
    8000312c:	00e787b3          	add	a5,a5,a4
        putc(ch);
    80003130:	0007c503          	lbu	a0,0(a5)
    80003134:	00002097          	auipc	ra,0x2
    80003138:	984080e7          	jalr	-1660(ra) # 80004ab8 <_Z4putcc>
        head = (head + 1) % cap;
    8000313c:	0104a783          	lw	a5,16(s1)
    80003140:	0017879b          	addiw	a5,a5,1
    80003144:	0004a703          	lw	a4,0(s1)
    80003148:	02e7e7bb          	remw	a5,a5,a4
    8000314c:	00f4a823          	sw	a5,16(s1)
    while (getCnt() > 0) {
    80003150:	fc1ff06f          	j	80003110 <_ZN6BufferD1Ev+0x34>
    putc('!');
    80003154:	02100513          	li	a0,33
    80003158:	00002097          	auipc	ra,0x2
    8000315c:	960080e7          	jalr	-1696(ra) # 80004ab8 <_Z4putcc>
    putc('\n');
    80003160:	00a00513          	li	a0,10
    80003164:	00002097          	auipc	ra,0x2
    80003168:	954080e7          	jalr	-1708(ra) # 80004ab8 <_Z4putcc>
    mem_free(buffer);
    8000316c:	0084b503          	ld	a0,8(s1)
    80003170:	00001097          	auipc	ra,0x1
    80003174:	6d8080e7          	jalr	1752(ra) # 80004848 <_Z8mem_freePv>
    sem_close(itemAvailable);
    80003178:	0204b503          	ld	a0,32(s1)
    8000317c:	00001097          	auipc	ra,0x1
    80003180:	7f0080e7          	jalr	2032(ra) # 8000496c <_Z9sem_closeP10KSemaphore>
    sem_close(spaceAvailable);
    80003184:	0184b503          	ld	a0,24(s1)
    80003188:	00001097          	auipc	ra,0x1
    8000318c:	7e4080e7          	jalr	2020(ra) # 8000496c <_Z9sem_closeP10KSemaphore>
    sem_close(mutexTail);
    80003190:	0304b503          	ld	a0,48(s1)
    80003194:	00001097          	auipc	ra,0x1
    80003198:	7d8080e7          	jalr	2008(ra) # 8000496c <_Z9sem_closeP10KSemaphore>
    sem_close(mutexHead);
    8000319c:	0284b503          	ld	a0,40(s1)
    800031a0:	00001097          	auipc	ra,0x1
    800031a4:	7cc080e7          	jalr	1996(ra) # 8000496c <_Z9sem_closeP10KSemaphore>
}
    800031a8:	01813083          	ld	ra,24(sp)
    800031ac:	01013403          	ld	s0,16(sp)
    800031b0:	00813483          	ld	s1,8(sp)
    800031b4:	02010113          	addi	sp,sp,32
    800031b8:	00008067          	ret

00000000800031bc <_Z11printStringPKc>:

#define LOCK() while(copy_and_swap(lockPrint, 0, 1)) thread_dispatch()
#define UNLOCK() while(copy_and_swap(lockPrint, 1, 0))

void printString(char const *string)
{
    800031bc:	fe010113          	addi	sp,sp,-32
    800031c0:	00113c23          	sd	ra,24(sp)
    800031c4:	00813823          	sd	s0,16(sp)
    800031c8:	00913423          	sd	s1,8(sp)
    800031cc:	02010413          	addi	s0,sp,32
    800031d0:	00050493          	mv	s1,a0
    LOCK();
    800031d4:	00100613          	li	a2,1
    800031d8:	00000593          	li	a1,0
    800031dc:	00008517          	auipc	a0,0x8
    800031e0:	55450513          	addi	a0,a0,1364 # 8000b730 <lockPrint>
    800031e4:	ffffe097          	auipc	ra,0xffffe
    800031e8:	e1c080e7          	jalr	-484(ra) # 80001000 <copy_and_swap>
    800031ec:	00050863          	beqz	a0,800031fc <_Z11printStringPKc+0x40>
    800031f0:	00001097          	auipc	ra,0x1
    800031f4:	724080e7          	jalr	1828(ra) # 80004914 <_Z15thread_dispatchv>
    800031f8:	fddff06f          	j	800031d4 <_Z11printStringPKc+0x18>
    while (*string != '\0')
    800031fc:	0004c503          	lbu	a0,0(s1)
    80003200:	00050a63          	beqz	a0,80003214 <_Z11printStringPKc+0x58>
    {
        putc(*string);
    80003204:	00002097          	auipc	ra,0x2
    80003208:	8b4080e7          	jalr	-1868(ra) # 80004ab8 <_Z4putcc>
        string++;
    8000320c:	00148493          	addi	s1,s1,1
    while (*string != '\0')
    80003210:	fedff06f          	j	800031fc <_Z11printStringPKc+0x40>
    }
    UNLOCK();
    80003214:	00000613          	li	a2,0
    80003218:	00100593          	li	a1,1
    8000321c:	00008517          	auipc	a0,0x8
    80003220:	51450513          	addi	a0,a0,1300 # 8000b730 <lockPrint>
    80003224:	ffffe097          	auipc	ra,0xffffe
    80003228:	ddc080e7          	jalr	-548(ra) # 80001000 <copy_and_swap>
    8000322c:	fe0514e3          	bnez	a0,80003214 <_Z11printStringPKc+0x58>
}
    80003230:	01813083          	ld	ra,24(sp)
    80003234:	01013403          	ld	s0,16(sp)
    80003238:	00813483          	ld	s1,8(sp)
    8000323c:	02010113          	addi	sp,sp,32
    80003240:	00008067          	ret

0000000080003244 <_Z9getStringPci>:

char* getString(char *buf, int max) {
    80003244:	fd010113          	addi	sp,sp,-48
    80003248:	02113423          	sd	ra,40(sp)
    8000324c:	02813023          	sd	s0,32(sp)
    80003250:	00913c23          	sd	s1,24(sp)
    80003254:	01213823          	sd	s2,16(sp)
    80003258:	01313423          	sd	s3,8(sp)
    8000325c:	01413023          	sd	s4,0(sp)
    80003260:	03010413          	addi	s0,sp,48
    80003264:	00050993          	mv	s3,a0
    80003268:	00058a13          	mv	s4,a1
    LOCK();
    8000326c:	00100613          	li	a2,1
    80003270:	00000593          	li	a1,0
    80003274:	00008517          	auipc	a0,0x8
    80003278:	4bc50513          	addi	a0,a0,1212 # 8000b730 <lockPrint>
    8000327c:	ffffe097          	auipc	ra,0xffffe
    80003280:	d84080e7          	jalr	-636(ra) # 80001000 <copy_and_swap>
    80003284:	00050863          	beqz	a0,80003294 <_Z9getStringPci+0x50>
    80003288:	00001097          	auipc	ra,0x1
    8000328c:	68c080e7          	jalr	1676(ra) # 80004914 <_Z15thread_dispatchv>
    80003290:	fddff06f          	j	8000326c <_Z9getStringPci+0x28>
    int i, cc;
    char c;

    for(i=0; i+1 < max; ){
    80003294:	00000913          	li	s2,0
    80003298:	00090493          	mv	s1,s2
    8000329c:	0019091b          	addiw	s2,s2,1
    800032a0:	03495a63          	bge	s2,s4,800032d4 <_Z9getStringPci+0x90>
        cc = getc();
    800032a4:	00001097          	auipc	ra,0x1
    800032a8:	7d8080e7          	jalr	2008(ra) # 80004a7c <_Z4getcv>
        if(cc < 1)
    800032ac:	02050463          	beqz	a0,800032d4 <_Z9getStringPci+0x90>
            break;
        c = cc;
        buf[i++] = c;
    800032b0:	009984b3          	add	s1,s3,s1
    800032b4:	00a48023          	sb	a0,0(s1)
        if(c == '\n' || c == '\r')
    800032b8:	00a00793          	li	a5,10
    800032bc:	00f50a63          	beq	a0,a5,800032d0 <_Z9getStringPci+0x8c>
    800032c0:	00d00793          	li	a5,13
    800032c4:	fcf51ae3          	bne	a0,a5,80003298 <_Z9getStringPci+0x54>
        buf[i++] = c;
    800032c8:	00090493          	mv	s1,s2
    800032cc:	0080006f          	j	800032d4 <_Z9getStringPci+0x90>
    800032d0:	00090493          	mv	s1,s2
            break;
    }
    buf[i] = '\0';
    800032d4:	009984b3          	add	s1,s3,s1
    800032d8:	00048023          	sb	zero,0(s1)

    UNLOCK();
    800032dc:	00000613          	li	a2,0
    800032e0:	00100593          	li	a1,1
    800032e4:	00008517          	auipc	a0,0x8
    800032e8:	44c50513          	addi	a0,a0,1100 # 8000b730 <lockPrint>
    800032ec:	ffffe097          	auipc	ra,0xffffe
    800032f0:	d14080e7          	jalr	-748(ra) # 80001000 <copy_and_swap>
    800032f4:	fe0514e3          	bnez	a0,800032dc <_Z9getStringPci+0x98>
    return buf;
}
    800032f8:	00098513          	mv	a0,s3
    800032fc:	02813083          	ld	ra,40(sp)
    80003300:	02013403          	ld	s0,32(sp)
    80003304:	01813483          	ld	s1,24(sp)
    80003308:	01013903          	ld	s2,16(sp)
    8000330c:	00813983          	ld	s3,8(sp)
    80003310:	00013a03          	ld	s4,0(sp)
    80003314:	03010113          	addi	sp,sp,48
    80003318:	00008067          	ret

000000008000331c <_Z11stringToIntPKc>:

int stringToInt(const char *s) {
    8000331c:	ff010113          	addi	sp,sp,-16
    80003320:	00813423          	sd	s0,8(sp)
    80003324:	01010413          	addi	s0,sp,16
    80003328:	00050693          	mv	a3,a0
    int n;

    n = 0;
    8000332c:	00000513          	li	a0,0
    while ('0' <= *s && *s <= '9')
    80003330:	0006c603          	lbu	a2,0(a3)
    80003334:	fd06071b          	addiw	a4,a2,-48
    80003338:	0ff77713          	andi	a4,a4,255
    8000333c:	00900793          	li	a5,9
    80003340:	02e7e063          	bltu	a5,a4,80003360 <_Z11stringToIntPKc+0x44>
        n = n * 10 + *s++ - '0';
    80003344:	0025179b          	slliw	a5,a0,0x2
    80003348:	00a787bb          	addw	a5,a5,a0
    8000334c:	0017979b          	slliw	a5,a5,0x1
    80003350:	00168693          	addi	a3,a3,1
    80003354:	00c787bb          	addw	a5,a5,a2
    80003358:	fd07851b          	addiw	a0,a5,-48
    while ('0' <= *s && *s <= '9')
    8000335c:	fd5ff06f          	j	80003330 <_Z11stringToIntPKc+0x14>
    return n;
}
    80003360:	00813403          	ld	s0,8(sp)
    80003364:	01010113          	addi	sp,sp,16
    80003368:	00008067          	ret

000000008000336c <_Z8printIntiii>:

char digits[] = "0123456789ABCDEF";

void printInt(int xx, int base, int sgn)
{
    8000336c:	fc010113          	addi	sp,sp,-64
    80003370:	02113c23          	sd	ra,56(sp)
    80003374:	02813823          	sd	s0,48(sp)
    80003378:	02913423          	sd	s1,40(sp)
    8000337c:	03213023          	sd	s2,32(sp)
    80003380:	01313c23          	sd	s3,24(sp)
    80003384:	04010413          	addi	s0,sp,64
    80003388:	00050493          	mv	s1,a0
    8000338c:	00058913          	mv	s2,a1
    80003390:	00060993          	mv	s3,a2
    LOCK();
    80003394:	00100613          	li	a2,1
    80003398:	00000593          	li	a1,0
    8000339c:	00008517          	auipc	a0,0x8
    800033a0:	39450513          	addi	a0,a0,916 # 8000b730 <lockPrint>
    800033a4:	ffffe097          	auipc	ra,0xffffe
    800033a8:	c5c080e7          	jalr	-932(ra) # 80001000 <copy_and_swap>
    800033ac:	00050863          	beqz	a0,800033bc <_Z8printIntiii+0x50>
    800033b0:	00001097          	auipc	ra,0x1
    800033b4:	564080e7          	jalr	1380(ra) # 80004914 <_Z15thread_dispatchv>
    800033b8:	fddff06f          	j	80003394 <_Z8printIntiii+0x28>
    char buf[16];
    int i, neg;
    uint x;

    neg = 0;
    if(sgn && xx < 0){
    800033bc:	00098463          	beqz	s3,800033c4 <_Z8printIntiii+0x58>
    800033c0:	0804c463          	bltz	s1,80003448 <_Z8printIntiii+0xdc>
        neg = 1;
        x = -xx;
    } else {
        x = xx;
    800033c4:	0004851b          	sext.w	a0,s1
    neg = 0;
    800033c8:	00000593          	li	a1,0
    }

    i = 0;
    800033cc:	00000493          	li	s1,0
    do{
        buf[i++] = digits[x % base];
    800033d0:	0009079b          	sext.w	a5,s2
    800033d4:	0325773b          	remuw	a4,a0,s2
    800033d8:	00048613          	mv	a2,s1
    800033dc:	0014849b          	addiw	s1,s1,1
    800033e0:	02071693          	slli	a3,a4,0x20
    800033e4:	0206d693          	srli	a3,a3,0x20
    800033e8:	00008717          	auipc	a4,0x8
    800033ec:	fa870713          	addi	a4,a4,-88 # 8000b390 <digits>
    800033f0:	00d70733          	add	a4,a4,a3
    800033f4:	00074683          	lbu	a3,0(a4)
    800033f8:	fd040713          	addi	a4,s0,-48
    800033fc:	00c70733          	add	a4,a4,a2
    80003400:	fed70823          	sb	a3,-16(a4)
    }while((x /= base) != 0);
    80003404:	0005071b          	sext.w	a4,a0
    80003408:	0325553b          	divuw	a0,a0,s2
    8000340c:	fcf772e3          	bgeu	a4,a5,800033d0 <_Z8printIntiii+0x64>
    if(neg)
    80003410:	00058c63          	beqz	a1,80003428 <_Z8printIntiii+0xbc>
        buf[i++] = '-';
    80003414:	fd040793          	addi	a5,s0,-48
    80003418:	009784b3          	add	s1,a5,s1
    8000341c:	02d00793          	li	a5,45
    80003420:	fef48823          	sb	a5,-16(s1)
    80003424:	0026049b          	addiw	s1,a2,2

    while(--i >= 0)
    80003428:	fff4849b          	addiw	s1,s1,-1
    8000342c:	0204c463          	bltz	s1,80003454 <_Z8printIntiii+0xe8>
        putc(buf[i]);
    80003430:	fd040793          	addi	a5,s0,-48
    80003434:	009787b3          	add	a5,a5,s1
    80003438:	ff07c503          	lbu	a0,-16(a5)
    8000343c:	00001097          	auipc	ra,0x1
    80003440:	67c080e7          	jalr	1660(ra) # 80004ab8 <_Z4putcc>
    80003444:	fe5ff06f          	j	80003428 <_Z8printIntiii+0xbc>
        x = -xx;
    80003448:	4090053b          	negw	a0,s1
        neg = 1;
    8000344c:	00100593          	li	a1,1
        x = -xx;
    80003450:	f7dff06f          	j	800033cc <_Z8printIntiii+0x60>

    UNLOCK();
    80003454:	00000613          	li	a2,0
    80003458:	00100593          	li	a1,1
    8000345c:	00008517          	auipc	a0,0x8
    80003460:	2d450513          	addi	a0,a0,724 # 8000b730 <lockPrint>
    80003464:	ffffe097          	auipc	ra,0xffffe
    80003468:	b9c080e7          	jalr	-1124(ra) # 80001000 <copy_and_swap>
    8000346c:	fe0514e3          	bnez	a0,80003454 <_Z8printIntiii+0xe8>
    80003470:	03813083          	ld	ra,56(sp)
    80003474:	03013403          	ld	s0,48(sp)
    80003478:	02813483          	ld	s1,40(sp)
    8000347c:	02013903          	ld	s2,32(sp)
    80003480:	01813983          	ld	s3,24(sp)
    80003484:	04010113          	addi	sp,sp,64
    80003488:	00008067          	ret

000000008000348c <_ZN9BufferCPPC1Ei>:
#include "buffer_CPP_API.hpp"

BufferCPP::BufferCPP(int _cap) : cap(_cap + 1), head(0), tail(0) {
    8000348c:	fd010113          	addi	sp,sp,-48
    80003490:	02113423          	sd	ra,40(sp)
    80003494:	02813023          	sd	s0,32(sp)
    80003498:	00913c23          	sd	s1,24(sp)
    8000349c:	01213823          	sd	s2,16(sp)
    800034a0:	01313423          	sd	s3,8(sp)
    800034a4:	03010413          	addi	s0,sp,48
    800034a8:	00050493          	mv	s1,a0
    800034ac:	00058913          	mv	s2,a1
    800034b0:	0015879b          	addiw	a5,a1,1
    800034b4:	0007851b          	sext.w	a0,a5
    800034b8:	00f4a023          	sw	a5,0(s1)
    800034bc:	0004a823          	sw	zero,16(s1)
    800034c0:	0004aa23          	sw	zero,20(s1)
    buffer = (int *)mem_alloc(sizeof(int) * cap);
    800034c4:	00251513          	slli	a0,a0,0x2
    800034c8:	00001097          	auipc	ra,0x1
    800034cc:	358080e7          	jalr	856(ra) # 80004820 <_Z9mem_allocm>
    800034d0:	00a4b423          	sd	a0,8(s1)
    itemAvailable = new Semaphore(0);
    800034d4:	01000513          	li	a0,16
    800034d8:	00002097          	auipc	ra,0x2
    800034dc:	078080e7          	jalr	120(ra) # 80005550 <_Znwm>
    800034e0:	00050993          	mv	s3,a0
    800034e4:	00000593          	li	a1,0
    800034e8:	00002097          	auipc	ra,0x2
    800034ec:	224080e7          	jalr	548(ra) # 8000570c <_ZN9SemaphoreC1Ej>
    800034f0:	0334b023          	sd	s3,32(s1)
    spaceAvailable = new Semaphore(_cap);
    800034f4:	01000513          	li	a0,16
    800034f8:	00002097          	auipc	ra,0x2
    800034fc:	058080e7          	jalr	88(ra) # 80005550 <_Znwm>
    80003500:	00050993          	mv	s3,a0
    80003504:	00090593          	mv	a1,s2
    80003508:	00002097          	auipc	ra,0x2
    8000350c:	204080e7          	jalr	516(ra) # 8000570c <_ZN9SemaphoreC1Ej>
    80003510:	0134bc23          	sd	s3,24(s1)
    mutexHead = new Semaphore(1);
    80003514:	01000513          	li	a0,16
    80003518:	00002097          	auipc	ra,0x2
    8000351c:	038080e7          	jalr	56(ra) # 80005550 <_Znwm>
    80003520:	00050913          	mv	s2,a0
    80003524:	00100593          	li	a1,1
    80003528:	00002097          	auipc	ra,0x2
    8000352c:	1e4080e7          	jalr	484(ra) # 8000570c <_ZN9SemaphoreC1Ej>
    80003530:	0324b423          	sd	s2,40(s1)
    mutexTail = new Semaphore(1);
    80003534:	01000513          	li	a0,16
    80003538:	00002097          	auipc	ra,0x2
    8000353c:	018080e7          	jalr	24(ra) # 80005550 <_Znwm>
    80003540:	00050913          	mv	s2,a0
    80003544:	00100593          	li	a1,1
    80003548:	00002097          	auipc	ra,0x2
    8000354c:	1c4080e7          	jalr	452(ra) # 8000570c <_ZN9SemaphoreC1Ej>
    80003550:	0324b823          	sd	s2,48(s1)
}
    80003554:	02813083          	ld	ra,40(sp)
    80003558:	02013403          	ld	s0,32(sp)
    8000355c:	01813483          	ld	s1,24(sp)
    80003560:	01013903          	ld	s2,16(sp)
    80003564:	00813983          	ld	s3,8(sp)
    80003568:	03010113          	addi	sp,sp,48
    8000356c:	00008067          	ret
    80003570:	00050493          	mv	s1,a0
    itemAvailable = new Semaphore(0);
    80003574:	00098513          	mv	a0,s3
    80003578:	00002097          	auipc	ra,0x2
    8000357c:	000080e7          	jalr	ra # 80005578 <_ZdlPv>
    80003580:	00048513          	mv	a0,s1
    80003584:	00009097          	auipc	ra,0x9
    80003588:	534080e7          	jalr	1332(ra) # 8000cab8 <_Unwind_Resume>
    8000358c:	00050493          	mv	s1,a0
    spaceAvailable = new Semaphore(_cap);
    80003590:	00098513          	mv	a0,s3
    80003594:	00002097          	auipc	ra,0x2
    80003598:	fe4080e7          	jalr	-28(ra) # 80005578 <_ZdlPv>
    8000359c:	00048513          	mv	a0,s1
    800035a0:	00009097          	auipc	ra,0x9
    800035a4:	518080e7          	jalr	1304(ra) # 8000cab8 <_Unwind_Resume>
    800035a8:	00050493          	mv	s1,a0
    mutexHead = new Semaphore(1);
    800035ac:	00090513          	mv	a0,s2
    800035b0:	00002097          	auipc	ra,0x2
    800035b4:	fc8080e7          	jalr	-56(ra) # 80005578 <_ZdlPv>
    800035b8:	00048513          	mv	a0,s1
    800035bc:	00009097          	auipc	ra,0x9
    800035c0:	4fc080e7          	jalr	1276(ra) # 8000cab8 <_Unwind_Resume>
    800035c4:	00050493          	mv	s1,a0
    mutexTail = new Semaphore(1);
    800035c8:	00090513          	mv	a0,s2
    800035cc:	00002097          	auipc	ra,0x2
    800035d0:	fac080e7          	jalr	-84(ra) # 80005578 <_ZdlPv>
    800035d4:	00048513          	mv	a0,s1
    800035d8:	00009097          	auipc	ra,0x9
    800035dc:	4e0080e7          	jalr	1248(ra) # 8000cab8 <_Unwind_Resume>

00000000800035e0 <_ZN9BufferCPP3putEi>:
    delete mutexTail;
    delete mutexHead;

}

void BufferCPP::put(int val) {
    800035e0:	fe010113          	addi	sp,sp,-32
    800035e4:	00113c23          	sd	ra,24(sp)
    800035e8:	00813823          	sd	s0,16(sp)
    800035ec:	00913423          	sd	s1,8(sp)
    800035f0:	01213023          	sd	s2,0(sp)
    800035f4:	02010413          	addi	s0,sp,32
    800035f8:	00050493          	mv	s1,a0
    800035fc:	00058913          	mv	s2,a1
    spaceAvailable->wait();
    80003600:	01853503          	ld	a0,24(a0)
    80003604:	00002097          	auipc	ra,0x2
    80003608:	144080e7          	jalr	324(ra) # 80005748 <_ZN9Semaphore4waitEv>

    mutexTail->wait();
    8000360c:	0304b503          	ld	a0,48(s1)
    80003610:	00002097          	auipc	ra,0x2
    80003614:	138080e7          	jalr	312(ra) # 80005748 <_ZN9Semaphore4waitEv>
    buffer[tail] = val;
    80003618:	0084b783          	ld	a5,8(s1)
    8000361c:	0144a703          	lw	a4,20(s1)
    80003620:	00271713          	slli	a4,a4,0x2
    80003624:	00e787b3          	add	a5,a5,a4
    80003628:	0127a023          	sw	s2,0(a5)
    tail = (tail + 1) % cap;
    8000362c:	0144a783          	lw	a5,20(s1)
    80003630:	0017879b          	addiw	a5,a5,1
    80003634:	0004a703          	lw	a4,0(s1)
    80003638:	02e7e7bb          	remw	a5,a5,a4
    8000363c:	00f4aa23          	sw	a5,20(s1)
    mutexTail->signal();
    80003640:	0304b503          	ld	a0,48(s1)
    80003644:	00002097          	auipc	ra,0x2
    80003648:	130080e7          	jalr	304(ra) # 80005774 <_ZN9Semaphore6signalEv>

    itemAvailable->signal();
    8000364c:	0204b503          	ld	a0,32(s1)
    80003650:	00002097          	auipc	ra,0x2
    80003654:	124080e7          	jalr	292(ra) # 80005774 <_ZN9Semaphore6signalEv>

}
    80003658:	01813083          	ld	ra,24(sp)
    8000365c:	01013403          	ld	s0,16(sp)
    80003660:	00813483          	ld	s1,8(sp)
    80003664:	00013903          	ld	s2,0(sp)
    80003668:	02010113          	addi	sp,sp,32
    8000366c:	00008067          	ret

0000000080003670 <_ZN9BufferCPP3getEv>:

int BufferCPP::get() {
    80003670:	fe010113          	addi	sp,sp,-32
    80003674:	00113c23          	sd	ra,24(sp)
    80003678:	00813823          	sd	s0,16(sp)
    8000367c:	00913423          	sd	s1,8(sp)
    80003680:	01213023          	sd	s2,0(sp)
    80003684:	02010413          	addi	s0,sp,32
    80003688:	00050493          	mv	s1,a0
    itemAvailable->wait();
    8000368c:	02053503          	ld	a0,32(a0)
    80003690:	00002097          	auipc	ra,0x2
    80003694:	0b8080e7          	jalr	184(ra) # 80005748 <_ZN9Semaphore4waitEv>

    mutexHead->wait();
    80003698:	0284b503          	ld	a0,40(s1)
    8000369c:	00002097          	auipc	ra,0x2
    800036a0:	0ac080e7          	jalr	172(ra) # 80005748 <_ZN9Semaphore4waitEv>

    int ret = buffer[head];
    800036a4:	0084b703          	ld	a4,8(s1)
    800036a8:	0104a783          	lw	a5,16(s1)
    800036ac:	00279693          	slli	a3,a5,0x2
    800036b0:	00d70733          	add	a4,a4,a3
    800036b4:	00072903          	lw	s2,0(a4)
    head = (head + 1) % cap;
    800036b8:	0017879b          	addiw	a5,a5,1
    800036bc:	0004a703          	lw	a4,0(s1)
    800036c0:	02e7e7bb          	remw	a5,a5,a4
    800036c4:	00f4a823          	sw	a5,16(s1)
    mutexHead->signal();
    800036c8:	0284b503          	ld	a0,40(s1)
    800036cc:	00002097          	auipc	ra,0x2
    800036d0:	0a8080e7          	jalr	168(ra) # 80005774 <_ZN9Semaphore6signalEv>

    spaceAvailable->signal();
    800036d4:	0184b503          	ld	a0,24(s1)
    800036d8:	00002097          	auipc	ra,0x2
    800036dc:	09c080e7          	jalr	156(ra) # 80005774 <_ZN9Semaphore6signalEv>

    return ret;
}
    800036e0:	00090513          	mv	a0,s2
    800036e4:	01813083          	ld	ra,24(sp)
    800036e8:	01013403          	ld	s0,16(sp)
    800036ec:	00813483          	ld	s1,8(sp)
    800036f0:	00013903          	ld	s2,0(sp)
    800036f4:	02010113          	addi	sp,sp,32
    800036f8:	00008067          	ret

00000000800036fc <_ZN9BufferCPP6getCntEv>:

int BufferCPP::getCnt() {
    800036fc:	fe010113          	addi	sp,sp,-32
    80003700:	00113c23          	sd	ra,24(sp)
    80003704:	00813823          	sd	s0,16(sp)
    80003708:	00913423          	sd	s1,8(sp)
    8000370c:	01213023          	sd	s2,0(sp)
    80003710:	02010413          	addi	s0,sp,32
    80003714:	00050493          	mv	s1,a0
    int ret;

    mutexHead->wait();
    80003718:	02853503          	ld	a0,40(a0)
    8000371c:	00002097          	auipc	ra,0x2
    80003720:	02c080e7          	jalr	44(ra) # 80005748 <_ZN9Semaphore4waitEv>
    mutexTail->wait();
    80003724:	0304b503          	ld	a0,48(s1)
    80003728:	00002097          	auipc	ra,0x2
    8000372c:	020080e7          	jalr	32(ra) # 80005748 <_ZN9Semaphore4waitEv>

    if (tail >= head) {
    80003730:	0144a783          	lw	a5,20(s1)
    80003734:	0104a903          	lw	s2,16(s1)
    80003738:	0327ce63          	blt	a5,s2,80003774 <_ZN9BufferCPP6getCntEv+0x78>
        ret = tail - head;
    8000373c:	4127893b          	subw	s2,a5,s2
    } else {
        ret = cap - head + tail;
    }

    mutexTail->signal();
    80003740:	0304b503          	ld	a0,48(s1)
    80003744:	00002097          	auipc	ra,0x2
    80003748:	030080e7          	jalr	48(ra) # 80005774 <_ZN9Semaphore6signalEv>
    mutexHead->signal();
    8000374c:	0284b503          	ld	a0,40(s1)
    80003750:	00002097          	auipc	ra,0x2
    80003754:	024080e7          	jalr	36(ra) # 80005774 <_ZN9Semaphore6signalEv>

    return ret;
}
    80003758:	00090513          	mv	a0,s2
    8000375c:	01813083          	ld	ra,24(sp)
    80003760:	01013403          	ld	s0,16(sp)
    80003764:	00813483          	ld	s1,8(sp)
    80003768:	00013903          	ld	s2,0(sp)
    8000376c:	02010113          	addi	sp,sp,32
    80003770:	00008067          	ret
        ret = cap - head + tail;
    80003774:	0004a703          	lw	a4,0(s1)
    80003778:	4127093b          	subw	s2,a4,s2
    8000377c:	00f9093b          	addw	s2,s2,a5
    80003780:	fc1ff06f          	j	80003740 <_ZN9BufferCPP6getCntEv+0x44>

0000000080003784 <_ZN9BufferCPPD1Ev>:
BufferCPP::~BufferCPP() {
    80003784:	fe010113          	addi	sp,sp,-32
    80003788:	00113c23          	sd	ra,24(sp)
    8000378c:	00813823          	sd	s0,16(sp)
    80003790:	00913423          	sd	s1,8(sp)
    80003794:	02010413          	addi	s0,sp,32
    80003798:	00050493          	mv	s1,a0
    Console::putc('\n');
    8000379c:	00a00513          	li	a0,10
    800037a0:	00002097          	auipc	ra,0x2
    800037a4:	0a0080e7          	jalr	160(ra) # 80005840 <_ZN7Console4putcEc>
    printString("Buffer deleted!\n");
    800037a8:	00006517          	auipc	a0,0x6
    800037ac:	de850513          	addi	a0,a0,-536 # 80009590 <_ZTV8Consumer+0x2a0>
    800037b0:	00000097          	auipc	ra,0x0
    800037b4:	a0c080e7          	jalr	-1524(ra) # 800031bc <_Z11printStringPKc>
    while (getCnt()) {
    800037b8:	00048513          	mv	a0,s1
    800037bc:	00000097          	auipc	ra,0x0
    800037c0:	f40080e7          	jalr	-192(ra) # 800036fc <_ZN9BufferCPP6getCntEv>
    800037c4:	02050c63          	beqz	a0,800037fc <_ZN9BufferCPPD1Ev+0x78>
        char ch = buffer[head];
    800037c8:	0084b783          	ld	a5,8(s1)
    800037cc:	0104a703          	lw	a4,16(s1)
    800037d0:	00271713          	slli	a4,a4,0x2
    800037d4:	00e787b3          	add	a5,a5,a4
        Console::putc(ch);
    800037d8:	0007c503          	lbu	a0,0(a5)
    800037dc:	00002097          	auipc	ra,0x2
    800037e0:	064080e7          	jalr	100(ra) # 80005840 <_ZN7Console4putcEc>
        head = (head + 1) % cap;
    800037e4:	0104a783          	lw	a5,16(s1)
    800037e8:	0017879b          	addiw	a5,a5,1
    800037ec:	0004a703          	lw	a4,0(s1)
    800037f0:	02e7e7bb          	remw	a5,a5,a4
    800037f4:	00f4a823          	sw	a5,16(s1)
    while (getCnt()) {
    800037f8:	fc1ff06f          	j	800037b8 <_ZN9BufferCPPD1Ev+0x34>
    Console::putc('!');
    800037fc:	02100513          	li	a0,33
    80003800:	00002097          	auipc	ra,0x2
    80003804:	040080e7          	jalr	64(ra) # 80005840 <_ZN7Console4putcEc>
    Console::putc('\n');
    80003808:	00a00513          	li	a0,10
    8000380c:	00002097          	auipc	ra,0x2
    80003810:	034080e7          	jalr	52(ra) # 80005840 <_ZN7Console4putcEc>
    mem_free(buffer);
    80003814:	0084b503          	ld	a0,8(s1)
    80003818:	00001097          	auipc	ra,0x1
    8000381c:	030080e7          	jalr	48(ra) # 80004848 <_Z8mem_freePv>
    delete itemAvailable;
    80003820:	0204b503          	ld	a0,32(s1)
    80003824:	00050863          	beqz	a0,80003834 <_ZN9BufferCPPD1Ev+0xb0>
    80003828:	00053783          	ld	a5,0(a0)
    8000382c:	0087b783          	ld	a5,8(a5)
    80003830:	000780e7          	jalr	a5
    delete spaceAvailable;
    80003834:	0184b503          	ld	a0,24(s1)
    80003838:	00050863          	beqz	a0,80003848 <_ZN9BufferCPPD1Ev+0xc4>
    8000383c:	00053783          	ld	a5,0(a0)
    80003840:	0087b783          	ld	a5,8(a5)
    80003844:	000780e7          	jalr	a5
    delete mutexTail;
    80003848:	0304b503          	ld	a0,48(s1)
    8000384c:	00050863          	beqz	a0,8000385c <_ZN9BufferCPPD1Ev+0xd8>
    80003850:	00053783          	ld	a5,0(a0)
    80003854:	0087b783          	ld	a5,8(a5)
    80003858:	000780e7          	jalr	a5
    delete mutexHead;
    8000385c:	0284b503          	ld	a0,40(s1)
    80003860:	00050863          	beqz	a0,80003870 <_ZN9BufferCPPD1Ev+0xec>
    80003864:	00053783          	ld	a5,0(a0)
    80003868:	0087b783          	ld	a5,8(a5)
    8000386c:	000780e7          	jalr	a5
}
    80003870:	01813083          	ld	ra,24(sp)
    80003874:	01013403          	ld	s0,16(sp)
    80003878:	00813483          	ld	s1,8(sp)
    8000387c:	02010113          	addi	sp,sp,32
    80003880:	00008067          	ret

0000000080003884 <_ZL9fibonaccim>:
static volatile bool finishedA = false;
static volatile bool finishedB = false;
static volatile bool finishedC = false;
static volatile bool finishedD = false;

static uint64 fibonacci(uint64 n) {
    80003884:	fe010113          	addi	sp,sp,-32
    80003888:	00113c23          	sd	ra,24(sp)
    8000388c:	00813823          	sd	s0,16(sp)
    80003890:	00913423          	sd	s1,8(sp)
    80003894:	01213023          	sd	s2,0(sp)
    80003898:	02010413          	addi	s0,sp,32
    8000389c:	00050493          	mv	s1,a0
    if (n == 0 || n == 1) { return n; }
    800038a0:	00100793          	li	a5,1
    800038a4:	02a7f863          	bgeu	a5,a0,800038d4 <_ZL9fibonaccim+0x50>
    if (n % 10 == 0) { thread_dispatch(); }
    800038a8:	00a00793          	li	a5,10
    800038ac:	02f577b3          	remu	a5,a0,a5
    800038b0:	02078e63          	beqz	a5,800038ec <_ZL9fibonaccim+0x68>
    return fibonacci(n - 1) + fibonacci(n - 2);
    800038b4:	fff48513          	addi	a0,s1,-1
    800038b8:	00000097          	auipc	ra,0x0
    800038bc:	fcc080e7          	jalr	-52(ra) # 80003884 <_ZL9fibonaccim>
    800038c0:	00050913          	mv	s2,a0
    800038c4:	ffe48513          	addi	a0,s1,-2
    800038c8:	00000097          	auipc	ra,0x0
    800038cc:	fbc080e7          	jalr	-68(ra) # 80003884 <_ZL9fibonaccim>
    800038d0:	00a90533          	add	a0,s2,a0
}
    800038d4:	01813083          	ld	ra,24(sp)
    800038d8:	01013403          	ld	s0,16(sp)
    800038dc:	00813483          	ld	s1,8(sp)
    800038e0:	00013903          	ld	s2,0(sp)
    800038e4:	02010113          	addi	sp,sp,32
    800038e8:	00008067          	ret
    if (n % 10 == 0) { thread_dispatch(); }
    800038ec:	00001097          	auipc	ra,0x1
    800038f0:	028080e7          	jalr	40(ra) # 80004914 <_Z15thread_dispatchv>
    800038f4:	fc1ff06f          	j	800038b4 <_ZL9fibonaccim+0x30>

00000000800038f8 <_ZL11workerBodyDPv>:
    printString("A finished!\n");
    finishedC = true;
    thread_dispatch();
}

static void workerBodyD(void* arg) {
    800038f8:	fe010113          	addi	sp,sp,-32
    800038fc:	00113c23          	sd	ra,24(sp)
    80003900:	00813823          	sd	s0,16(sp)
    80003904:	00913423          	sd	s1,8(sp)
    80003908:	01213023          	sd	s2,0(sp)
    8000390c:	02010413          	addi	s0,sp,32
    uint8 i = 10;
    80003910:	00a00493          	li	s1,10
    80003914:	0400006f          	j	80003954 <_ZL11workerBodyDPv+0x5c>
    for (; i < 13; i++) {
        printString("D: i="); printInt(i); printString("\n");
    80003918:	00005517          	auipc	a0,0x5
    8000391c:	76850513          	addi	a0,a0,1896 # 80009080 <CONSOLE_STATUS+0x70>
    80003920:	00000097          	auipc	ra,0x0
    80003924:	89c080e7          	jalr	-1892(ra) # 800031bc <_Z11printStringPKc>
    80003928:	00000613          	li	a2,0
    8000392c:	00a00593          	li	a1,10
    80003930:	00048513          	mv	a0,s1
    80003934:	00000097          	auipc	ra,0x0
    80003938:	a38080e7          	jalr	-1480(ra) # 8000336c <_Z8printIntiii>
    8000393c:	00006517          	auipc	a0,0x6
    80003940:	b1c50513          	addi	a0,a0,-1252 # 80009458 <_ZTV8Consumer+0x168>
    80003944:	00000097          	auipc	ra,0x0
    80003948:	878080e7          	jalr	-1928(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 13; i++) {
    8000394c:	0014849b          	addiw	s1,s1,1
    80003950:	0ff4f493          	andi	s1,s1,255
    80003954:	00c00793          	li	a5,12
    80003958:	fc97f0e3          	bgeu	a5,s1,80003918 <_ZL11workerBodyDPv+0x20>
    }

    printString("D: dispatch\n");
    8000395c:	00005517          	auipc	a0,0x5
    80003960:	72c50513          	addi	a0,a0,1836 # 80009088 <CONSOLE_STATUS+0x78>
    80003964:	00000097          	auipc	ra,0x0
    80003968:	858080e7          	jalr	-1960(ra) # 800031bc <_Z11printStringPKc>
    __asm__ ("li t1, 5");
    8000396c:	00500313          	li	t1,5
    thread_dispatch();
    80003970:	00001097          	auipc	ra,0x1
    80003974:	fa4080e7          	jalr	-92(ra) # 80004914 <_Z15thread_dispatchv>

    uint64 result = fibonacci(16);
    80003978:	01000513          	li	a0,16
    8000397c:	00000097          	auipc	ra,0x0
    80003980:	f08080e7          	jalr	-248(ra) # 80003884 <_ZL9fibonaccim>
    80003984:	00050913          	mv	s2,a0
    printString("D: fibonaci="); printInt(result); printString("\n");
    80003988:	00005517          	auipc	a0,0x5
    8000398c:	71050513          	addi	a0,a0,1808 # 80009098 <CONSOLE_STATUS+0x88>
    80003990:	00000097          	auipc	ra,0x0
    80003994:	82c080e7          	jalr	-2004(ra) # 800031bc <_Z11printStringPKc>
    80003998:	00000613          	li	a2,0
    8000399c:	00a00593          	li	a1,10
    800039a0:	0009051b          	sext.w	a0,s2
    800039a4:	00000097          	auipc	ra,0x0
    800039a8:	9c8080e7          	jalr	-1592(ra) # 8000336c <_Z8printIntiii>
    800039ac:	00006517          	auipc	a0,0x6
    800039b0:	aac50513          	addi	a0,a0,-1364 # 80009458 <_ZTV8Consumer+0x168>
    800039b4:	00000097          	auipc	ra,0x0
    800039b8:	808080e7          	jalr	-2040(ra) # 800031bc <_Z11printStringPKc>
    800039bc:	0400006f          	j	800039fc <_ZL11workerBodyDPv+0x104>

    for (; i < 16; i++) {
        printString("D: i="); printInt(i); printString("\n");
    800039c0:	00005517          	auipc	a0,0x5
    800039c4:	6c050513          	addi	a0,a0,1728 # 80009080 <CONSOLE_STATUS+0x70>
    800039c8:	fffff097          	auipc	ra,0xfffff
    800039cc:	7f4080e7          	jalr	2036(ra) # 800031bc <_Z11printStringPKc>
    800039d0:	00000613          	li	a2,0
    800039d4:	00a00593          	li	a1,10
    800039d8:	00048513          	mv	a0,s1
    800039dc:	00000097          	auipc	ra,0x0
    800039e0:	990080e7          	jalr	-1648(ra) # 8000336c <_Z8printIntiii>
    800039e4:	00006517          	auipc	a0,0x6
    800039e8:	a7450513          	addi	a0,a0,-1420 # 80009458 <_ZTV8Consumer+0x168>
    800039ec:	fffff097          	auipc	ra,0xfffff
    800039f0:	7d0080e7          	jalr	2000(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 16; i++) {
    800039f4:	0014849b          	addiw	s1,s1,1
    800039f8:	0ff4f493          	andi	s1,s1,255
    800039fc:	00f00793          	li	a5,15
    80003a00:	fc97f0e3          	bgeu	a5,s1,800039c0 <_ZL11workerBodyDPv+0xc8>
    }

    printString("D finished!\n");
    80003a04:	00005517          	auipc	a0,0x5
    80003a08:	6a450513          	addi	a0,a0,1700 # 800090a8 <CONSOLE_STATUS+0x98>
    80003a0c:	fffff097          	auipc	ra,0xfffff
    80003a10:	7b0080e7          	jalr	1968(ra) # 800031bc <_Z11printStringPKc>
    finishedD = true;
    80003a14:	00100793          	li	a5,1
    80003a18:	00008717          	auipc	a4,0x8
    80003a1c:	d2f70023          	sb	a5,-736(a4) # 8000b738 <_ZL9finishedD>
    thread_dispatch();
    80003a20:	00001097          	auipc	ra,0x1
    80003a24:	ef4080e7          	jalr	-268(ra) # 80004914 <_Z15thread_dispatchv>
}
    80003a28:	01813083          	ld	ra,24(sp)
    80003a2c:	01013403          	ld	s0,16(sp)
    80003a30:	00813483          	ld	s1,8(sp)
    80003a34:	00013903          	ld	s2,0(sp)
    80003a38:	02010113          	addi	sp,sp,32
    80003a3c:	00008067          	ret

0000000080003a40 <_ZL11workerBodyCPv>:
static void workerBodyC(void* arg) {
    80003a40:	fe010113          	addi	sp,sp,-32
    80003a44:	00113c23          	sd	ra,24(sp)
    80003a48:	00813823          	sd	s0,16(sp)
    80003a4c:	00913423          	sd	s1,8(sp)
    80003a50:	01213023          	sd	s2,0(sp)
    80003a54:	02010413          	addi	s0,sp,32
    uint8 i = 0;
    80003a58:	00000493          	li	s1,0
    80003a5c:	0400006f          	j	80003a9c <_ZL11workerBodyCPv+0x5c>
        printString("C: i="); printInt(i); printString("\n");
    80003a60:	00005517          	auipc	a0,0x5
    80003a64:	5f050513          	addi	a0,a0,1520 # 80009050 <CONSOLE_STATUS+0x40>
    80003a68:	fffff097          	auipc	ra,0xfffff
    80003a6c:	754080e7          	jalr	1876(ra) # 800031bc <_Z11printStringPKc>
    80003a70:	00000613          	li	a2,0
    80003a74:	00a00593          	li	a1,10
    80003a78:	00048513          	mv	a0,s1
    80003a7c:	00000097          	auipc	ra,0x0
    80003a80:	8f0080e7          	jalr	-1808(ra) # 8000336c <_Z8printIntiii>
    80003a84:	00006517          	auipc	a0,0x6
    80003a88:	9d450513          	addi	a0,a0,-1580 # 80009458 <_ZTV8Consumer+0x168>
    80003a8c:	fffff097          	auipc	ra,0xfffff
    80003a90:	730080e7          	jalr	1840(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 3; i++) {
    80003a94:	0014849b          	addiw	s1,s1,1
    80003a98:	0ff4f493          	andi	s1,s1,255
    80003a9c:	00200793          	li	a5,2
    80003aa0:	fc97f0e3          	bgeu	a5,s1,80003a60 <_ZL11workerBodyCPv+0x20>
    printString("C: dispatch\n");
    80003aa4:	00005517          	auipc	a0,0x5
    80003aa8:	5b450513          	addi	a0,a0,1460 # 80009058 <CONSOLE_STATUS+0x48>
    80003aac:	fffff097          	auipc	ra,0xfffff
    80003ab0:	710080e7          	jalr	1808(ra) # 800031bc <_Z11printStringPKc>
    __asm__ ("li t1, 7");
    80003ab4:	00700313          	li	t1,7
    thread_dispatch();
    80003ab8:	00001097          	auipc	ra,0x1
    80003abc:	e5c080e7          	jalr	-420(ra) # 80004914 <_Z15thread_dispatchv>
    __asm__ ("mv %[t1], t1" : [t1] "=r"(t1));
    80003ac0:	00030913          	mv	s2,t1
    printString("C: t1="); printInt(t1); printString("\n");
    80003ac4:	00005517          	auipc	a0,0x5
    80003ac8:	5a450513          	addi	a0,a0,1444 # 80009068 <CONSOLE_STATUS+0x58>
    80003acc:	fffff097          	auipc	ra,0xfffff
    80003ad0:	6f0080e7          	jalr	1776(ra) # 800031bc <_Z11printStringPKc>
    80003ad4:	00000613          	li	a2,0
    80003ad8:	00a00593          	li	a1,10
    80003adc:	0009051b          	sext.w	a0,s2
    80003ae0:	00000097          	auipc	ra,0x0
    80003ae4:	88c080e7          	jalr	-1908(ra) # 8000336c <_Z8printIntiii>
    80003ae8:	00006517          	auipc	a0,0x6
    80003aec:	97050513          	addi	a0,a0,-1680 # 80009458 <_ZTV8Consumer+0x168>
    80003af0:	fffff097          	auipc	ra,0xfffff
    80003af4:	6cc080e7          	jalr	1740(ra) # 800031bc <_Z11printStringPKc>
    uint64 result = fibonacci(12);
    80003af8:	00c00513          	li	a0,12
    80003afc:	00000097          	auipc	ra,0x0
    80003b00:	d88080e7          	jalr	-632(ra) # 80003884 <_ZL9fibonaccim>
    80003b04:	00050913          	mv	s2,a0
    printString("C: fibonaci="); printInt(result); printString("\n");
    80003b08:	00005517          	auipc	a0,0x5
    80003b0c:	56850513          	addi	a0,a0,1384 # 80009070 <CONSOLE_STATUS+0x60>
    80003b10:	fffff097          	auipc	ra,0xfffff
    80003b14:	6ac080e7          	jalr	1708(ra) # 800031bc <_Z11printStringPKc>
    80003b18:	00000613          	li	a2,0
    80003b1c:	00a00593          	li	a1,10
    80003b20:	0009051b          	sext.w	a0,s2
    80003b24:	00000097          	auipc	ra,0x0
    80003b28:	848080e7          	jalr	-1976(ra) # 8000336c <_Z8printIntiii>
    80003b2c:	00006517          	auipc	a0,0x6
    80003b30:	92c50513          	addi	a0,a0,-1748 # 80009458 <_ZTV8Consumer+0x168>
    80003b34:	fffff097          	auipc	ra,0xfffff
    80003b38:	688080e7          	jalr	1672(ra) # 800031bc <_Z11printStringPKc>
    80003b3c:	0400006f          	j	80003b7c <_ZL11workerBodyCPv+0x13c>
        printString("C: i="); printInt(i); printString("\n");
    80003b40:	00005517          	auipc	a0,0x5
    80003b44:	51050513          	addi	a0,a0,1296 # 80009050 <CONSOLE_STATUS+0x40>
    80003b48:	fffff097          	auipc	ra,0xfffff
    80003b4c:	674080e7          	jalr	1652(ra) # 800031bc <_Z11printStringPKc>
    80003b50:	00000613          	li	a2,0
    80003b54:	00a00593          	li	a1,10
    80003b58:	00048513          	mv	a0,s1
    80003b5c:	00000097          	auipc	ra,0x0
    80003b60:	810080e7          	jalr	-2032(ra) # 8000336c <_Z8printIntiii>
    80003b64:	00006517          	auipc	a0,0x6
    80003b68:	8f450513          	addi	a0,a0,-1804 # 80009458 <_ZTV8Consumer+0x168>
    80003b6c:	fffff097          	auipc	ra,0xfffff
    80003b70:	650080e7          	jalr	1616(ra) # 800031bc <_Z11printStringPKc>
    for (; i < 6; i++) {
    80003b74:	0014849b          	addiw	s1,s1,1
    80003b78:	0ff4f493          	andi	s1,s1,255
    80003b7c:	00500793          	li	a5,5
    80003b80:	fc97f0e3          	bgeu	a5,s1,80003b40 <_ZL11workerBodyCPv+0x100>
    printString("A finished!\n");
    80003b84:	00005517          	auipc	a0,0x5
    80003b88:	4a450513          	addi	a0,a0,1188 # 80009028 <CONSOLE_STATUS+0x18>
    80003b8c:	fffff097          	auipc	ra,0xfffff
    80003b90:	630080e7          	jalr	1584(ra) # 800031bc <_Z11printStringPKc>
    finishedC = true;
    80003b94:	00100793          	li	a5,1
    80003b98:	00008717          	auipc	a4,0x8
    80003b9c:	baf700a3          	sb	a5,-1119(a4) # 8000b739 <_ZL9finishedC>
    thread_dispatch();
    80003ba0:	00001097          	auipc	ra,0x1
    80003ba4:	d74080e7          	jalr	-652(ra) # 80004914 <_Z15thread_dispatchv>
}
    80003ba8:	01813083          	ld	ra,24(sp)
    80003bac:	01013403          	ld	s0,16(sp)
    80003bb0:	00813483          	ld	s1,8(sp)
    80003bb4:	00013903          	ld	s2,0(sp)
    80003bb8:	02010113          	addi	sp,sp,32
    80003bbc:	00008067          	ret

0000000080003bc0 <_ZL11workerBodyBPv>:
static void workerBodyB(void* arg) {
    80003bc0:	fe010113          	addi	sp,sp,-32
    80003bc4:	00113c23          	sd	ra,24(sp)
    80003bc8:	00813823          	sd	s0,16(sp)
    80003bcc:	00913423          	sd	s1,8(sp)
    80003bd0:	01213023          	sd	s2,0(sp)
    80003bd4:	02010413          	addi	s0,sp,32
    for (uint64 i = 0; i < 16; i++) {
    80003bd8:	00000913          	li	s2,0
    80003bdc:	0400006f          	j	80003c1c <_ZL11workerBodyBPv+0x5c>
            thread_dispatch();
    80003be0:	00001097          	auipc	ra,0x1
    80003be4:	d34080e7          	jalr	-716(ra) # 80004914 <_Z15thread_dispatchv>
        for (uint64 j = 0; j < 10000; j++) {
    80003be8:	00148493          	addi	s1,s1,1
    80003bec:	000027b7          	lui	a5,0x2
    80003bf0:	70f78793          	addi	a5,a5,1807 # 270f <_entry-0x7fffd8f1>
    80003bf4:	0097ee63          	bltu	a5,s1,80003c10 <_ZL11workerBodyBPv+0x50>
            for (uint64 k = 0; k < 30000; k++) { /* busy wait */ }
    80003bf8:	00000713          	li	a4,0
    80003bfc:	000077b7          	lui	a5,0x7
    80003c00:	52f78793          	addi	a5,a5,1327 # 752f <_entry-0x7fff8ad1>
    80003c04:	fce7eee3          	bltu	a5,a4,80003be0 <_ZL11workerBodyBPv+0x20>
    80003c08:	00170713          	addi	a4,a4,1
    80003c0c:	ff1ff06f          	j	80003bfc <_ZL11workerBodyBPv+0x3c>
        if (i == 10) {
    80003c10:	00a00793          	li	a5,10
    80003c14:	04f90663          	beq	s2,a5,80003c60 <_ZL11workerBodyBPv+0xa0>
    for (uint64 i = 0; i < 16; i++) {
    80003c18:	00190913          	addi	s2,s2,1
    80003c1c:	00f00793          	li	a5,15
    80003c20:	0527e463          	bltu	a5,s2,80003c68 <_ZL11workerBodyBPv+0xa8>
        printString("B: i="); printInt(i); printString("\n");
    80003c24:	00005517          	auipc	a0,0x5
    80003c28:	41450513          	addi	a0,a0,1044 # 80009038 <CONSOLE_STATUS+0x28>
    80003c2c:	fffff097          	auipc	ra,0xfffff
    80003c30:	590080e7          	jalr	1424(ra) # 800031bc <_Z11printStringPKc>
    80003c34:	00000613          	li	a2,0
    80003c38:	00a00593          	li	a1,10
    80003c3c:	0009051b          	sext.w	a0,s2
    80003c40:	fffff097          	auipc	ra,0xfffff
    80003c44:	72c080e7          	jalr	1836(ra) # 8000336c <_Z8printIntiii>
    80003c48:	00006517          	auipc	a0,0x6
    80003c4c:	81050513          	addi	a0,a0,-2032 # 80009458 <_ZTV8Consumer+0x168>
    80003c50:	fffff097          	auipc	ra,0xfffff
    80003c54:	56c080e7          	jalr	1388(ra) # 800031bc <_Z11printStringPKc>
        for (uint64 j = 0; j < 10000; j++) {
    80003c58:	00000493          	li	s1,0
    80003c5c:	f91ff06f          	j	80003bec <_ZL11workerBodyBPv+0x2c>
            asm volatile("csrr t6, sepc");
    80003c60:	14102ff3          	csrr	t6,sepc
    80003c64:	fb5ff06f          	j	80003c18 <_ZL11workerBodyBPv+0x58>
    printString("B finished!\n");
    80003c68:	00005517          	auipc	a0,0x5
    80003c6c:	3d850513          	addi	a0,a0,984 # 80009040 <CONSOLE_STATUS+0x30>
    80003c70:	fffff097          	auipc	ra,0xfffff
    80003c74:	54c080e7          	jalr	1356(ra) # 800031bc <_Z11printStringPKc>
    finishedB = true;
    80003c78:	00100793          	li	a5,1
    80003c7c:	00008717          	auipc	a4,0x8
    80003c80:	aaf70f23          	sb	a5,-1346(a4) # 8000b73a <_ZL9finishedB>
    thread_dispatch();
    80003c84:	00001097          	auipc	ra,0x1
    80003c88:	c90080e7          	jalr	-880(ra) # 80004914 <_Z15thread_dispatchv>
}
    80003c8c:	01813083          	ld	ra,24(sp)
    80003c90:	01013403          	ld	s0,16(sp)
    80003c94:	00813483          	ld	s1,8(sp)
    80003c98:	00013903          	ld	s2,0(sp)
    80003c9c:	02010113          	addi	sp,sp,32
    80003ca0:	00008067          	ret

0000000080003ca4 <_ZL11workerBodyAPv>:
static void workerBodyA(void* arg) {
    80003ca4:	fe010113          	addi	sp,sp,-32
    80003ca8:	00113c23          	sd	ra,24(sp)
    80003cac:	00813823          	sd	s0,16(sp)
    80003cb0:	00913423          	sd	s1,8(sp)
    80003cb4:	01213023          	sd	s2,0(sp)
    80003cb8:	02010413          	addi	s0,sp,32
    for (uint64 i = 0; i < 10; i++) {
    80003cbc:	00000913          	li	s2,0
    80003cc0:	0380006f          	j	80003cf8 <_ZL11workerBodyAPv+0x54>
            thread_dispatch();
    80003cc4:	00001097          	auipc	ra,0x1
    80003cc8:	c50080e7          	jalr	-944(ra) # 80004914 <_Z15thread_dispatchv>
        for (uint64 j = 0; j < 10000; j++) {
    80003ccc:	00148493          	addi	s1,s1,1
    80003cd0:	000027b7          	lui	a5,0x2
    80003cd4:	70f78793          	addi	a5,a5,1807 # 270f <_entry-0x7fffd8f1>
    80003cd8:	0097ee63          	bltu	a5,s1,80003cf4 <_ZL11workerBodyAPv+0x50>
            for (uint64 k = 0; k < 30000; k++) { /* busy wait */ }
    80003cdc:	00000713          	li	a4,0
    80003ce0:	000077b7          	lui	a5,0x7
    80003ce4:	52f78793          	addi	a5,a5,1327 # 752f <_entry-0x7fff8ad1>
    80003ce8:	fce7eee3          	bltu	a5,a4,80003cc4 <_ZL11workerBodyAPv+0x20>
    80003cec:	00170713          	addi	a4,a4,1
    80003cf0:	ff1ff06f          	j	80003ce0 <_ZL11workerBodyAPv+0x3c>
    for (uint64 i = 0; i < 10; i++) {
    80003cf4:	00190913          	addi	s2,s2,1
    80003cf8:	00900793          	li	a5,9
    80003cfc:	0527e063          	bltu	a5,s2,80003d3c <_ZL11workerBodyAPv+0x98>
        printString("A: i="); printInt(i); printString("\n");
    80003d00:	00005517          	auipc	a0,0x5
    80003d04:	32050513          	addi	a0,a0,800 # 80009020 <CONSOLE_STATUS+0x10>
    80003d08:	fffff097          	auipc	ra,0xfffff
    80003d0c:	4b4080e7          	jalr	1204(ra) # 800031bc <_Z11printStringPKc>
    80003d10:	00000613          	li	a2,0
    80003d14:	00a00593          	li	a1,10
    80003d18:	0009051b          	sext.w	a0,s2
    80003d1c:	fffff097          	auipc	ra,0xfffff
    80003d20:	650080e7          	jalr	1616(ra) # 8000336c <_Z8printIntiii>
    80003d24:	00005517          	auipc	a0,0x5
    80003d28:	73450513          	addi	a0,a0,1844 # 80009458 <_ZTV8Consumer+0x168>
    80003d2c:	fffff097          	auipc	ra,0xfffff
    80003d30:	490080e7          	jalr	1168(ra) # 800031bc <_Z11printStringPKc>
        for (uint64 j = 0; j < 10000; j++) {
    80003d34:	00000493          	li	s1,0
    80003d38:	f99ff06f          	j	80003cd0 <_ZL11workerBodyAPv+0x2c>
    printString("A finished!\n");
    80003d3c:	00005517          	auipc	a0,0x5
    80003d40:	2ec50513          	addi	a0,a0,748 # 80009028 <CONSOLE_STATUS+0x18>
    80003d44:	fffff097          	auipc	ra,0xfffff
    80003d48:	478080e7          	jalr	1144(ra) # 800031bc <_Z11printStringPKc>
    finishedA = true;
    80003d4c:	00100793          	li	a5,1
    80003d50:	00008717          	auipc	a4,0x8
    80003d54:	9ef705a3          	sb	a5,-1557(a4) # 8000b73b <_ZL9finishedA>
}
    80003d58:	01813083          	ld	ra,24(sp)
    80003d5c:	01013403          	ld	s0,16(sp)
    80003d60:	00813483          	ld	s1,8(sp)
    80003d64:	00013903          	ld	s2,0(sp)
    80003d68:	02010113          	addi	sp,sp,32
    80003d6c:	00008067          	ret

0000000080003d70 <_Z16System_Mode_testv>:


void System_Mode_test() {
    80003d70:	fd010113          	addi	sp,sp,-48
    80003d74:	02113423          	sd	ra,40(sp)
    80003d78:	02813023          	sd	s0,32(sp)
    80003d7c:	03010413          	addi	s0,sp,48
    thread_t threads[4];
    thread_create(&threads[0], workerBodyA, nullptr);
    80003d80:	00000613          	li	a2,0
    80003d84:	00000597          	auipc	a1,0x0
    80003d88:	f2058593          	addi	a1,a1,-224 # 80003ca4 <_ZL11workerBodyAPv>
    80003d8c:	fd040513          	addi	a0,s0,-48
    80003d90:	00001097          	auipc	ra,0x1
    80003d94:	ae0080e7          	jalr	-1312(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    printString("ThreadA created\n");
    80003d98:	00005517          	auipc	a0,0x5
    80003d9c:	32050513          	addi	a0,a0,800 # 800090b8 <CONSOLE_STATUS+0xa8>
    80003da0:	fffff097          	auipc	ra,0xfffff
    80003da4:	41c080e7          	jalr	1052(ra) # 800031bc <_Z11printStringPKc>

    thread_create(&threads[1], workerBodyB, nullptr);
    80003da8:	00000613          	li	a2,0
    80003dac:	00000597          	auipc	a1,0x0
    80003db0:	e1458593          	addi	a1,a1,-492 # 80003bc0 <_ZL11workerBodyBPv>
    80003db4:	fd840513          	addi	a0,s0,-40
    80003db8:	00001097          	auipc	ra,0x1
    80003dbc:	ab8080e7          	jalr	-1352(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    printString("ThreadB created\n");
    80003dc0:	00005517          	auipc	a0,0x5
    80003dc4:	31050513          	addi	a0,a0,784 # 800090d0 <CONSOLE_STATUS+0xc0>
    80003dc8:	fffff097          	auipc	ra,0xfffff
    80003dcc:	3f4080e7          	jalr	1012(ra) # 800031bc <_Z11printStringPKc>

    thread_create(&threads[2], workerBodyC, nullptr);
    80003dd0:	00000613          	li	a2,0
    80003dd4:	00000597          	auipc	a1,0x0
    80003dd8:	c6c58593          	addi	a1,a1,-916 # 80003a40 <_ZL11workerBodyCPv>
    80003ddc:	fe040513          	addi	a0,s0,-32
    80003de0:	00001097          	auipc	ra,0x1
    80003de4:	a90080e7          	jalr	-1392(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    printString("ThreadC created\n");
    80003de8:	00005517          	auipc	a0,0x5
    80003dec:	30050513          	addi	a0,a0,768 # 800090e8 <CONSOLE_STATUS+0xd8>
    80003df0:	fffff097          	auipc	ra,0xfffff
    80003df4:	3cc080e7          	jalr	972(ra) # 800031bc <_Z11printStringPKc>

    thread_create(&threads[3], workerBodyD, nullptr);
    80003df8:	00000613          	li	a2,0
    80003dfc:	00000597          	auipc	a1,0x0
    80003e00:	afc58593          	addi	a1,a1,-1284 # 800038f8 <_ZL11workerBodyDPv>
    80003e04:	fe840513          	addi	a0,s0,-24
    80003e08:	00001097          	auipc	ra,0x1
    80003e0c:	a68080e7          	jalr	-1432(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    printString("ThreadD created\n");
    80003e10:	00005517          	auipc	a0,0x5
    80003e14:	2f050513          	addi	a0,a0,752 # 80009100 <CONSOLE_STATUS+0xf0>
    80003e18:	fffff097          	auipc	ra,0xfffff
    80003e1c:	3a4080e7          	jalr	932(ra) # 800031bc <_Z11printStringPKc>
    80003e20:	00c0006f          	j	80003e2c <_Z16System_Mode_testv+0xbc>

    while (!(finishedA && finishedB && finishedC && finishedD)) {
        thread_dispatch();
    80003e24:	00001097          	auipc	ra,0x1
    80003e28:	af0080e7          	jalr	-1296(ra) # 80004914 <_Z15thread_dispatchv>
    while (!(finishedA && finishedB && finishedC && finishedD)) {
    80003e2c:	00008797          	auipc	a5,0x8
    80003e30:	90f7c783          	lbu	a5,-1777(a5) # 8000b73b <_ZL9finishedA>
    80003e34:	fe0788e3          	beqz	a5,80003e24 <_Z16System_Mode_testv+0xb4>
    80003e38:	00008797          	auipc	a5,0x8
    80003e3c:	9027c783          	lbu	a5,-1790(a5) # 8000b73a <_ZL9finishedB>
    80003e40:	fe0782e3          	beqz	a5,80003e24 <_Z16System_Mode_testv+0xb4>
    80003e44:	00008797          	auipc	a5,0x8
    80003e48:	8f57c783          	lbu	a5,-1803(a5) # 8000b739 <_ZL9finishedC>
    80003e4c:	fc078ce3          	beqz	a5,80003e24 <_Z16System_Mode_testv+0xb4>
    80003e50:	00008797          	auipc	a5,0x8
    80003e54:	8e87c783          	lbu	a5,-1816(a5) # 8000b738 <_ZL9finishedD>
    80003e58:	fc0786e3          	beqz	a5,80003e24 <_Z16System_Mode_testv+0xb4>
    }

}
    80003e5c:	02813083          	ld	ra,40(sp)
    80003e60:	02013403          	ld	s0,32(sp)
    80003e64:	03010113          	addi	sp,sp,48
    80003e68:	00008067          	ret

0000000080003e6c <_ZN16ProducerKeyboard16producerKeyboardEPv>:
    void run() override {
        producerKeyboard(td);
    }
};

void ProducerKeyboard::producerKeyboard(void *arg) {
    80003e6c:	fd010113          	addi	sp,sp,-48
    80003e70:	02113423          	sd	ra,40(sp)
    80003e74:	02813023          	sd	s0,32(sp)
    80003e78:	00913c23          	sd	s1,24(sp)
    80003e7c:	01213823          	sd	s2,16(sp)
    80003e80:	01313423          	sd	s3,8(sp)
    80003e84:	03010413          	addi	s0,sp,48
    80003e88:	00050993          	mv	s3,a0
    80003e8c:	00058493          	mv	s1,a1
    struct thread_data *data = (struct thread_data *) arg;

    int key;
    int i = 0;
    80003e90:	00000913          	li	s2,0
    80003e94:	00c0006f          	j	80003ea0 <_ZN16ProducerKeyboard16producerKeyboardEPv+0x34>
    while ((key = getc()) != 0x1b) {
        data->buffer->put(key);
        i++;

        if (i % (10 * data->id) == 0) {
            Thread::dispatch();
    80003e98:	00002097          	auipc	ra,0x2
    80003e9c:	824080e7          	jalr	-2012(ra) # 800056bc <_ZN6Thread8dispatchEv>
    while ((key = getc()) != 0x1b) {
    80003ea0:	00001097          	auipc	ra,0x1
    80003ea4:	bdc080e7          	jalr	-1060(ra) # 80004a7c <_Z4getcv>
    80003ea8:	0005059b          	sext.w	a1,a0
    80003eac:	01b00793          	li	a5,27
    80003eb0:	02f58a63          	beq	a1,a5,80003ee4 <_ZN16ProducerKeyboard16producerKeyboardEPv+0x78>
        data->buffer->put(key);
    80003eb4:	0084b503          	ld	a0,8(s1)
    80003eb8:	fffff097          	auipc	ra,0xfffff
    80003ebc:	728080e7          	jalr	1832(ra) # 800035e0 <_ZN9BufferCPP3putEi>
        i++;
    80003ec0:	0019071b          	addiw	a4,s2,1
    80003ec4:	0007091b          	sext.w	s2,a4
        if (i % (10 * data->id) == 0) {
    80003ec8:	0004a683          	lw	a3,0(s1)
    80003ecc:	0026979b          	slliw	a5,a3,0x2
    80003ed0:	00d787bb          	addw	a5,a5,a3
    80003ed4:	0017979b          	slliw	a5,a5,0x1
    80003ed8:	02f767bb          	remw	a5,a4,a5
    80003edc:	fc0792e3          	bnez	a5,80003ea0 <_ZN16ProducerKeyboard16producerKeyboardEPv+0x34>
    80003ee0:	fb9ff06f          	j	80003e98 <_ZN16ProducerKeyboard16producerKeyboardEPv+0x2c>
        }
    }

    threadEnd = 1;
    80003ee4:	00100793          	li	a5,1
    80003ee8:	00008717          	auipc	a4,0x8
    80003eec:	84f72c23          	sw	a5,-1960(a4) # 8000b740 <_ZL9threadEnd>
    td->buffer->put('!');
    80003ef0:	0209b783          	ld	a5,32(s3)
    80003ef4:	02100593          	li	a1,33
    80003ef8:	0087b503          	ld	a0,8(a5)
    80003efc:	fffff097          	auipc	ra,0xfffff
    80003f00:	6e4080e7          	jalr	1764(ra) # 800035e0 <_ZN9BufferCPP3putEi>

    data->wait->signal();
    80003f04:	0104b503          	ld	a0,16(s1)
    80003f08:	00002097          	auipc	ra,0x2
    80003f0c:	86c080e7          	jalr	-1940(ra) # 80005774 <_ZN9Semaphore6signalEv>
}
    80003f10:	02813083          	ld	ra,40(sp)
    80003f14:	02013403          	ld	s0,32(sp)
    80003f18:	01813483          	ld	s1,24(sp)
    80003f1c:	01013903          	ld	s2,16(sp)
    80003f20:	00813983          	ld	s3,8(sp)
    80003f24:	03010113          	addi	sp,sp,48
    80003f28:	00008067          	ret

0000000080003f2c <_ZN12ProducerSync8producerEPv>:
    void run() override {
        producer(td);
    }
};

void ProducerSync::producer(void *arg) {
    80003f2c:	fe010113          	addi	sp,sp,-32
    80003f30:	00113c23          	sd	ra,24(sp)
    80003f34:	00813823          	sd	s0,16(sp)
    80003f38:	00913423          	sd	s1,8(sp)
    80003f3c:	01213023          	sd	s2,0(sp)
    80003f40:	02010413          	addi	s0,sp,32
    80003f44:	00058493          	mv	s1,a1
    struct thread_data *data = (struct thread_data *) arg;

    int i = 0;
    80003f48:	00000913          	li	s2,0
    80003f4c:	00c0006f          	j	80003f58 <_ZN12ProducerSync8producerEPv+0x2c>
    while (!threadEnd) {
        data->buffer->put(data->id + '0');
        i++;

        if (i % (10 * data->id) == 0) {
            Thread::dispatch();
    80003f50:	00001097          	auipc	ra,0x1
    80003f54:	76c080e7          	jalr	1900(ra) # 800056bc <_ZN6Thread8dispatchEv>
    while (!threadEnd) {
    80003f58:	00007797          	auipc	a5,0x7
    80003f5c:	7e87a783          	lw	a5,2024(a5) # 8000b740 <_ZL9threadEnd>
    80003f60:	02079e63          	bnez	a5,80003f9c <_ZN12ProducerSync8producerEPv+0x70>
        data->buffer->put(data->id + '0');
    80003f64:	0004a583          	lw	a1,0(s1)
    80003f68:	0305859b          	addiw	a1,a1,48
    80003f6c:	0084b503          	ld	a0,8(s1)
    80003f70:	fffff097          	auipc	ra,0xfffff
    80003f74:	670080e7          	jalr	1648(ra) # 800035e0 <_ZN9BufferCPP3putEi>
        i++;
    80003f78:	0019071b          	addiw	a4,s2,1
    80003f7c:	0007091b          	sext.w	s2,a4
        if (i % (10 * data->id) == 0) {
    80003f80:	0004a683          	lw	a3,0(s1)
    80003f84:	0026979b          	slliw	a5,a3,0x2
    80003f88:	00d787bb          	addw	a5,a5,a3
    80003f8c:	0017979b          	slliw	a5,a5,0x1
    80003f90:	02f767bb          	remw	a5,a4,a5
    80003f94:	fc0792e3          	bnez	a5,80003f58 <_ZN12ProducerSync8producerEPv+0x2c>
    80003f98:	fb9ff06f          	j	80003f50 <_ZN12ProducerSync8producerEPv+0x24>
        }
    }

    data->wait->signal();
    80003f9c:	0104b503          	ld	a0,16(s1)
    80003fa0:	00001097          	auipc	ra,0x1
    80003fa4:	7d4080e7          	jalr	2004(ra) # 80005774 <_ZN9Semaphore6signalEv>
}
    80003fa8:	01813083          	ld	ra,24(sp)
    80003fac:	01013403          	ld	s0,16(sp)
    80003fb0:	00813483          	ld	s1,8(sp)
    80003fb4:	00013903          	ld	s2,0(sp)
    80003fb8:	02010113          	addi	sp,sp,32
    80003fbc:	00008067          	ret

0000000080003fc0 <_ZN12ConsumerSync8consumerEPv>:
    void run() override {
        consumer(td);
    }
};

void ConsumerSync::consumer(void *arg) {
    80003fc0:	fd010113          	addi	sp,sp,-48
    80003fc4:	02113423          	sd	ra,40(sp)
    80003fc8:	02813023          	sd	s0,32(sp)
    80003fcc:	00913c23          	sd	s1,24(sp)
    80003fd0:	01213823          	sd	s2,16(sp)
    80003fd4:	01313423          	sd	s3,8(sp)
    80003fd8:	01413023          	sd	s4,0(sp)
    80003fdc:	03010413          	addi	s0,sp,48
    80003fe0:	00050993          	mv	s3,a0
    80003fe4:	00058913          	mv	s2,a1
    struct thread_data *data = (struct thread_data *) arg;

    int i = 0;
    80003fe8:	00000a13          	li	s4,0
    80003fec:	01c0006f          	j	80004008 <_ZN12ConsumerSync8consumerEPv+0x48>
        i++;

        putc(key);

        if (i % (5 * data->id) == 0) {
            Thread::dispatch();
    80003ff0:	00001097          	auipc	ra,0x1
    80003ff4:	6cc080e7          	jalr	1740(ra) # 800056bc <_ZN6Thread8dispatchEv>
    80003ff8:	0500006f          	j	80004048 <_ZN12ConsumerSync8consumerEPv+0x88>
        }

        if (i % 80 == 0) {
            putc('\n');
    80003ffc:	00a00513          	li	a0,10
    80004000:	00001097          	auipc	ra,0x1
    80004004:	ab8080e7          	jalr	-1352(ra) # 80004ab8 <_Z4putcc>
    while (!threadEnd) {
    80004008:	00007797          	auipc	a5,0x7
    8000400c:	7387a783          	lw	a5,1848(a5) # 8000b740 <_ZL9threadEnd>
    80004010:	06079263          	bnez	a5,80004074 <_ZN12ConsumerSync8consumerEPv+0xb4>
        int key = data->buffer->get();
    80004014:	00893503          	ld	a0,8(s2)
    80004018:	fffff097          	auipc	ra,0xfffff
    8000401c:	658080e7          	jalr	1624(ra) # 80003670 <_ZN9BufferCPP3getEv>
        i++;
    80004020:	001a049b          	addiw	s1,s4,1
    80004024:	00048a1b          	sext.w	s4,s1
        putc(key);
    80004028:	0ff57513          	andi	a0,a0,255
    8000402c:	00001097          	auipc	ra,0x1
    80004030:	a8c080e7          	jalr	-1396(ra) # 80004ab8 <_Z4putcc>
        if (i % (5 * data->id) == 0) {
    80004034:	00092703          	lw	a4,0(s2)
    80004038:	0027179b          	slliw	a5,a4,0x2
    8000403c:	00e787bb          	addw	a5,a5,a4
    80004040:	02f4e7bb          	remw	a5,s1,a5
    80004044:	fa0786e3          	beqz	a5,80003ff0 <_ZN12ConsumerSync8consumerEPv+0x30>
        if (i % 80 == 0) {
    80004048:	05000793          	li	a5,80
    8000404c:	02f4e4bb          	remw	s1,s1,a5
    80004050:	fa049ce3          	bnez	s1,80004008 <_ZN12ConsumerSync8consumerEPv+0x48>
    80004054:	fa9ff06f          	j	80003ffc <_ZN12ConsumerSync8consumerEPv+0x3c>
        }
    }


    while (td->buffer->getCnt() > 0) {
        int key = td->buffer->get();
    80004058:	0209b783          	ld	a5,32(s3)
    8000405c:	0087b503          	ld	a0,8(a5)
    80004060:	fffff097          	auipc	ra,0xfffff
    80004064:	610080e7          	jalr	1552(ra) # 80003670 <_ZN9BufferCPP3getEv>
        Console::putc(key);
    80004068:	0ff57513          	andi	a0,a0,255
    8000406c:	00001097          	auipc	ra,0x1
    80004070:	7d4080e7          	jalr	2004(ra) # 80005840 <_ZN7Console4putcEc>
    while (td->buffer->getCnt() > 0) {
    80004074:	0209b783          	ld	a5,32(s3)
    80004078:	0087b503          	ld	a0,8(a5)
    8000407c:	fffff097          	auipc	ra,0xfffff
    80004080:	680080e7          	jalr	1664(ra) # 800036fc <_ZN9BufferCPP6getCntEv>
    80004084:	fca04ae3          	bgtz	a0,80004058 <_ZN12ConsumerSync8consumerEPv+0x98>
    }

    data->wait->signal();
    80004088:	01093503          	ld	a0,16(s2)
    8000408c:	00001097          	auipc	ra,0x1
    80004090:	6e8080e7          	jalr	1768(ra) # 80005774 <_ZN9Semaphore6signalEv>
}
    80004094:	02813083          	ld	ra,40(sp)
    80004098:	02013403          	ld	s0,32(sp)
    8000409c:	01813483          	ld	s1,24(sp)
    800040a0:	01013903          	ld	s2,16(sp)
    800040a4:	00813983          	ld	s3,8(sp)
    800040a8:	00013a03          	ld	s4,0(sp)
    800040ac:	03010113          	addi	sp,sp,48
    800040b0:	00008067          	ret

00000000800040b4 <_Z29producerConsumer_CPP_Sync_APIv>:

void producerConsumer_CPP_Sync_API() {
    800040b4:	f8010113          	addi	sp,sp,-128
    800040b8:	06113c23          	sd	ra,120(sp)
    800040bc:	06813823          	sd	s0,112(sp)
    800040c0:	06913423          	sd	s1,104(sp)
    800040c4:	07213023          	sd	s2,96(sp)
    800040c8:	05313c23          	sd	s3,88(sp)
    800040cc:	05413823          	sd	s4,80(sp)
    800040d0:	05513423          	sd	s5,72(sp)
    800040d4:	05613023          	sd	s6,64(sp)
    800040d8:	03713c23          	sd	s7,56(sp)
    800040dc:	03813823          	sd	s8,48(sp)
    800040e0:	03913423          	sd	s9,40(sp)
    800040e4:	08010413          	addi	s0,sp,128
    for (int i = 0; i < threadNum; i++) {
        delete threads[i];
    }
    delete consumerThread;
    delete waitForAll;
    delete buffer;
    800040e8:	00010b93          	mv	s7,sp
    printString("Unesite broj proizvodjaca?\n");
    800040ec:	00005517          	auipc	a0,0x5
    800040f0:	0cc50513          	addi	a0,a0,204 # 800091b8 <_ZTV7WorkerD+0x28>
    800040f4:	fffff097          	auipc	ra,0xfffff
    800040f8:	0c8080e7          	jalr	200(ra) # 800031bc <_Z11printStringPKc>
    getString(input, 30);
    800040fc:	01e00593          	li	a1,30
    80004100:	f8040513          	addi	a0,s0,-128
    80004104:	fffff097          	auipc	ra,0xfffff
    80004108:	140080e7          	jalr	320(ra) # 80003244 <_Z9getStringPci>
    threadNum = stringToInt(input);
    8000410c:	f8040513          	addi	a0,s0,-128
    80004110:	fffff097          	auipc	ra,0xfffff
    80004114:	20c080e7          	jalr	524(ra) # 8000331c <_Z11stringToIntPKc>
    80004118:	00050913          	mv	s2,a0
    printString("Unesite velicinu bafera?\n");
    8000411c:	00005517          	auipc	a0,0x5
    80004120:	0bc50513          	addi	a0,a0,188 # 800091d8 <_ZTV7WorkerD+0x48>
    80004124:	fffff097          	auipc	ra,0xfffff
    80004128:	098080e7          	jalr	152(ra) # 800031bc <_Z11printStringPKc>
    getString(input, 30);
    8000412c:	01e00593          	li	a1,30
    80004130:	f8040513          	addi	a0,s0,-128
    80004134:	fffff097          	auipc	ra,0xfffff
    80004138:	110080e7          	jalr	272(ra) # 80003244 <_Z9getStringPci>
    n = stringToInt(input);
    8000413c:	f8040513          	addi	a0,s0,-128
    80004140:	fffff097          	auipc	ra,0xfffff
    80004144:	1dc080e7          	jalr	476(ra) # 8000331c <_Z11stringToIntPKc>
    80004148:	00050493          	mv	s1,a0
    printString("Broj proizvodjaca "); printInt(threadNum);
    8000414c:	00005517          	auipc	a0,0x5
    80004150:	0ac50513          	addi	a0,a0,172 # 800091f8 <_ZTV7WorkerD+0x68>
    80004154:	fffff097          	auipc	ra,0xfffff
    80004158:	068080e7          	jalr	104(ra) # 800031bc <_Z11printStringPKc>
    8000415c:	00000613          	li	a2,0
    80004160:	00a00593          	li	a1,10
    80004164:	00090513          	mv	a0,s2
    80004168:	fffff097          	auipc	ra,0xfffff
    8000416c:	204080e7          	jalr	516(ra) # 8000336c <_Z8printIntiii>
    printString(" i velicina bafera "); printInt(n);
    80004170:	00005517          	auipc	a0,0x5
    80004174:	0a050513          	addi	a0,a0,160 # 80009210 <_ZTV7WorkerD+0x80>
    80004178:	fffff097          	auipc	ra,0xfffff
    8000417c:	044080e7          	jalr	68(ra) # 800031bc <_Z11printStringPKc>
    80004180:	00000613          	li	a2,0
    80004184:	00a00593          	li	a1,10
    80004188:	00048513          	mv	a0,s1
    8000418c:	fffff097          	auipc	ra,0xfffff
    80004190:	1e0080e7          	jalr	480(ra) # 8000336c <_Z8printIntiii>
    printString(".\n");
    80004194:	00005517          	auipc	a0,0x5
    80004198:	09450513          	addi	a0,a0,148 # 80009228 <_ZTV7WorkerD+0x98>
    8000419c:	fffff097          	auipc	ra,0xfffff
    800041a0:	020080e7          	jalr	32(ra) # 800031bc <_Z11printStringPKc>
    if(threadNum > n) {
    800041a4:	0324c463          	blt	s1,s2,800041cc <_Z29producerConsumer_CPP_Sync_APIv+0x118>
    } else if (threadNum < 1) {
    800041a8:	03205c63          	blez	s2,800041e0 <_Z29producerConsumer_CPP_Sync_APIv+0x12c>
    BufferCPP *buffer = new BufferCPP(n);
    800041ac:	03800513          	li	a0,56
    800041b0:	00001097          	auipc	ra,0x1
    800041b4:	3a0080e7          	jalr	928(ra) # 80005550 <_Znwm>
    800041b8:	00050a93          	mv	s5,a0
    800041bc:	00048593          	mv	a1,s1
    800041c0:	fffff097          	auipc	ra,0xfffff
    800041c4:	2cc080e7          	jalr	716(ra) # 8000348c <_ZN9BufferCPPC1Ei>
    800041c8:	0300006f          	j	800041f8 <_Z29producerConsumer_CPP_Sync_APIv+0x144>
        printString("Broj proizvodjaca ne sme biti manji od velicine bafera!\n");
    800041cc:	00005517          	auipc	a0,0x5
    800041d0:	06450513          	addi	a0,a0,100 # 80009230 <_ZTV7WorkerD+0xa0>
    800041d4:	fffff097          	auipc	ra,0xfffff
    800041d8:	fe8080e7          	jalr	-24(ra) # 800031bc <_Z11printStringPKc>
        return;
    800041dc:	0140006f          	j	800041f0 <_Z29producerConsumer_CPP_Sync_APIv+0x13c>
        printString("Broj proizvodjaca mora biti veci od nula!\n");
    800041e0:	00005517          	auipc	a0,0x5
    800041e4:	09050513          	addi	a0,a0,144 # 80009270 <_ZTV7WorkerD+0xe0>
    800041e8:	fffff097          	auipc	ra,0xfffff
    800041ec:	fd4080e7          	jalr	-44(ra) # 800031bc <_Z11printStringPKc>
        return;
    800041f0:	000b8113          	mv	sp,s7
    800041f4:	2380006f          	j	8000442c <_Z29producerConsumer_CPP_Sync_APIv+0x378>
    waitForAll = new Semaphore(0);
    800041f8:	01000513          	li	a0,16
    800041fc:	00001097          	auipc	ra,0x1
    80004200:	354080e7          	jalr	852(ra) # 80005550 <_Znwm>
    80004204:	00050493          	mv	s1,a0
    80004208:	00000593          	li	a1,0
    8000420c:	00001097          	auipc	ra,0x1
    80004210:	500080e7          	jalr	1280(ra) # 8000570c <_ZN9SemaphoreC1Ej>
    80004214:	00007797          	auipc	a5,0x7
    80004218:	5297ba23          	sd	s1,1332(a5) # 8000b748 <_ZL10waitForAll>
    Thread* threads[threadNum];
    8000421c:	00391793          	slli	a5,s2,0x3
    80004220:	00f78793          	addi	a5,a5,15
    80004224:	ff07f793          	andi	a5,a5,-16
    80004228:	40f10133          	sub	sp,sp,a5
    8000422c:	00010993          	mv	s3,sp
    struct thread_data data[threadNum + 1];
    80004230:	0019071b          	addiw	a4,s2,1
    80004234:	00171793          	slli	a5,a4,0x1
    80004238:	00e787b3          	add	a5,a5,a4
    8000423c:	00379793          	slli	a5,a5,0x3
    80004240:	00f78793          	addi	a5,a5,15
    80004244:	ff07f793          	andi	a5,a5,-16
    80004248:	40f10133          	sub	sp,sp,a5
    8000424c:	00010a13          	mv	s4,sp
    data[threadNum].id = threadNum;
    80004250:	00191c13          	slli	s8,s2,0x1
    80004254:	012c07b3          	add	a5,s8,s2
    80004258:	00379793          	slli	a5,a5,0x3
    8000425c:	00fa07b3          	add	a5,s4,a5
    80004260:	0127a023          	sw	s2,0(a5)
    data[threadNum].buffer = buffer;
    80004264:	0157b423          	sd	s5,8(a5)
    data[threadNum].wait = waitForAll;
    80004268:	0097b823          	sd	s1,16(a5)
    consumerThread = new ConsumerSync(data+threadNum);
    8000426c:	02800513          	li	a0,40
    80004270:	00001097          	auipc	ra,0x1
    80004274:	2e0080e7          	jalr	736(ra) # 80005550 <_Znwm>
    80004278:	00050b13          	mv	s6,a0
    8000427c:	012c0c33          	add	s8,s8,s2
    80004280:	003c1c13          	slli	s8,s8,0x3
    80004284:	018a0c33          	add	s8,s4,s8
    ConsumerSync(thread_data* _td):Thread(), td(_td) {}
    80004288:	00001097          	auipc	ra,0x1
    8000428c:	3b0080e7          	jalr	944(ra) # 80005638 <_ZN6ThreadC1Ev>
    80004290:	00005797          	auipc	a5,0x5
    80004294:	37878793          	addi	a5,a5,888 # 80009608 <_ZTV12ConsumerSync+0x10>
    80004298:	00fb3023          	sd	a5,0(s6)
    8000429c:	038b3023          	sd	s8,32(s6)
    consumerThread->start();
    800042a0:	000b0513          	mv	a0,s6
    800042a4:	00001097          	auipc	ra,0x1
    800042a8:	3c4080e7          	jalr	964(ra) # 80005668 <_ZN6Thread5startEv>
    for (int i = 0; i < threadNum; i++) {
    800042ac:	00000493          	li	s1,0
    800042b0:	0380006f          	j	800042e8 <_Z29producerConsumer_CPP_Sync_APIv+0x234>
    ProducerSync(thread_data* _td):Thread(), td(_td) {}
    800042b4:	00005797          	auipc	a5,0x5
    800042b8:	32c78793          	addi	a5,a5,812 # 800095e0 <_ZTV12ProducerSync+0x10>
    800042bc:	00fcb023          	sd	a5,0(s9)
    800042c0:	038cb023          	sd	s8,32(s9)
            threads[i] = new ProducerSync(data+i);
    800042c4:	00349793          	slli	a5,s1,0x3
    800042c8:	00f987b3          	add	a5,s3,a5
    800042cc:	0197b023          	sd	s9,0(a5)
        threads[i]->start();
    800042d0:	00349793          	slli	a5,s1,0x3
    800042d4:	00f987b3          	add	a5,s3,a5
    800042d8:	0007b503          	ld	a0,0(a5)
    800042dc:	00001097          	auipc	ra,0x1
    800042e0:	38c080e7          	jalr	908(ra) # 80005668 <_ZN6Thread5startEv>
    for (int i = 0; i < threadNum; i++) {
    800042e4:	0014849b          	addiw	s1,s1,1
    800042e8:	0b24d063          	bge	s1,s2,80004388 <_Z29producerConsumer_CPP_Sync_APIv+0x2d4>
        data[i].id = i;
    800042ec:	00149793          	slli	a5,s1,0x1
    800042f0:	009787b3          	add	a5,a5,s1
    800042f4:	00379793          	slli	a5,a5,0x3
    800042f8:	00fa07b3          	add	a5,s4,a5
    800042fc:	0097a023          	sw	s1,0(a5)
        data[i].buffer = buffer;
    80004300:	0157b423          	sd	s5,8(a5)
        data[i].wait = waitForAll;
    80004304:	00007717          	auipc	a4,0x7
    80004308:	44473703          	ld	a4,1092(a4) # 8000b748 <_ZL10waitForAll>
    8000430c:	00e7b823          	sd	a4,16(a5)
        if(i>0) {
    80004310:	02905863          	blez	s1,80004340 <_Z29producerConsumer_CPP_Sync_APIv+0x28c>
            threads[i] = new ProducerSync(data+i);
    80004314:	02800513          	li	a0,40
    80004318:	00001097          	auipc	ra,0x1
    8000431c:	238080e7          	jalr	568(ra) # 80005550 <_Znwm>
    80004320:	00050c93          	mv	s9,a0
    80004324:	00149c13          	slli	s8,s1,0x1
    80004328:	009c0c33          	add	s8,s8,s1
    8000432c:	003c1c13          	slli	s8,s8,0x3
    80004330:	018a0c33          	add	s8,s4,s8
    ProducerSync(thread_data* _td):Thread(), td(_td) {}
    80004334:	00001097          	auipc	ra,0x1
    80004338:	304080e7          	jalr	772(ra) # 80005638 <_ZN6ThreadC1Ev>
    8000433c:	f79ff06f          	j	800042b4 <_Z29producerConsumer_CPP_Sync_APIv+0x200>
            threads[i] = new ProducerKeyboard(data+i);
    80004340:	02800513          	li	a0,40
    80004344:	00001097          	auipc	ra,0x1
    80004348:	20c080e7          	jalr	524(ra) # 80005550 <_Znwm>
    8000434c:	00050c93          	mv	s9,a0
    80004350:	00149c13          	slli	s8,s1,0x1
    80004354:	009c0c33          	add	s8,s8,s1
    80004358:	003c1c13          	slli	s8,s8,0x3
    8000435c:	018a0c33          	add	s8,s4,s8
    ProducerKeyboard(thread_data* _td):Thread(), td(_td) {}
    80004360:	00001097          	auipc	ra,0x1
    80004364:	2d8080e7          	jalr	728(ra) # 80005638 <_ZN6ThreadC1Ev>
    80004368:	00005797          	auipc	a5,0x5
    8000436c:	25078793          	addi	a5,a5,592 # 800095b8 <_ZTV16ProducerKeyboard+0x10>
    80004370:	00fcb023          	sd	a5,0(s9)
    80004374:	038cb023          	sd	s8,32(s9)
            threads[i] = new ProducerKeyboard(data+i);
    80004378:	00349793          	slli	a5,s1,0x3
    8000437c:	00f987b3          	add	a5,s3,a5
    80004380:	0197b023          	sd	s9,0(a5)
    80004384:	f4dff06f          	j	800042d0 <_Z29producerConsumer_CPP_Sync_APIv+0x21c>
    Thread::dispatch();
    80004388:	00001097          	auipc	ra,0x1
    8000438c:	334080e7          	jalr	820(ra) # 800056bc <_ZN6Thread8dispatchEv>
    for (int i = 0; i <= threadNum; i++) {
    80004390:	00000493          	li	s1,0
    80004394:	00994e63          	blt	s2,s1,800043b0 <_Z29producerConsumer_CPP_Sync_APIv+0x2fc>
        waitForAll->wait();
    80004398:	00007517          	auipc	a0,0x7
    8000439c:	3b053503          	ld	a0,944(a0) # 8000b748 <_ZL10waitForAll>
    800043a0:	00001097          	auipc	ra,0x1
    800043a4:	3a8080e7          	jalr	936(ra) # 80005748 <_ZN9Semaphore4waitEv>
    for (int i = 0; i <= threadNum; i++) {
    800043a8:	0014849b          	addiw	s1,s1,1
    800043ac:	fe9ff06f          	j	80004394 <_Z29producerConsumer_CPP_Sync_APIv+0x2e0>
    for (int i = 0; i < threadNum; i++) {
    800043b0:	00000493          	li	s1,0
    800043b4:	0080006f          	j	800043bc <_Z29producerConsumer_CPP_Sync_APIv+0x308>
    800043b8:	0014849b          	addiw	s1,s1,1
    800043bc:	0324d263          	bge	s1,s2,800043e0 <_Z29producerConsumer_CPP_Sync_APIv+0x32c>
        delete threads[i];
    800043c0:	00349793          	slli	a5,s1,0x3
    800043c4:	00f987b3          	add	a5,s3,a5
    800043c8:	0007b503          	ld	a0,0(a5)
    800043cc:	fe0506e3          	beqz	a0,800043b8 <_Z29producerConsumer_CPP_Sync_APIv+0x304>
    800043d0:	00053783          	ld	a5,0(a0)
    800043d4:	0087b783          	ld	a5,8(a5)
    800043d8:	000780e7          	jalr	a5
    800043dc:	fddff06f          	j	800043b8 <_Z29producerConsumer_CPP_Sync_APIv+0x304>
    delete consumerThread;
    800043e0:	000b0a63          	beqz	s6,800043f4 <_Z29producerConsumer_CPP_Sync_APIv+0x340>
    800043e4:	000b3783          	ld	a5,0(s6)
    800043e8:	0087b783          	ld	a5,8(a5)
    800043ec:	000b0513          	mv	a0,s6
    800043f0:	000780e7          	jalr	a5
    delete waitForAll;
    800043f4:	00007517          	auipc	a0,0x7
    800043f8:	35453503          	ld	a0,852(a0) # 8000b748 <_ZL10waitForAll>
    800043fc:	00050863          	beqz	a0,8000440c <_Z29producerConsumer_CPP_Sync_APIv+0x358>
    80004400:	00053783          	ld	a5,0(a0)
    80004404:	0087b783          	ld	a5,8(a5)
    80004408:	000780e7          	jalr	a5
    delete buffer;
    8000440c:	000a8e63          	beqz	s5,80004428 <_Z29producerConsumer_CPP_Sync_APIv+0x374>
    80004410:	000a8513          	mv	a0,s5
    80004414:	fffff097          	auipc	ra,0xfffff
    80004418:	370080e7          	jalr	880(ra) # 80003784 <_ZN9BufferCPPD1Ev>
    8000441c:	000a8513          	mv	a0,s5
    80004420:	00001097          	auipc	ra,0x1
    80004424:	158080e7          	jalr	344(ra) # 80005578 <_ZdlPv>
    80004428:	000b8113          	mv	sp,s7

}
    8000442c:	f8040113          	addi	sp,s0,-128
    80004430:	07813083          	ld	ra,120(sp)
    80004434:	07013403          	ld	s0,112(sp)
    80004438:	06813483          	ld	s1,104(sp)
    8000443c:	06013903          	ld	s2,96(sp)
    80004440:	05813983          	ld	s3,88(sp)
    80004444:	05013a03          	ld	s4,80(sp)
    80004448:	04813a83          	ld	s5,72(sp)
    8000444c:	04013b03          	ld	s6,64(sp)
    80004450:	03813b83          	ld	s7,56(sp)
    80004454:	03013c03          	ld	s8,48(sp)
    80004458:	02813c83          	ld	s9,40(sp)
    8000445c:	08010113          	addi	sp,sp,128
    80004460:	00008067          	ret
    80004464:	00050493          	mv	s1,a0
    BufferCPP *buffer = new BufferCPP(n);
    80004468:	000a8513          	mv	a0,s5
    8000446c:	00001097          	auipc	ra,0x1
    80004470:	10c080e7          	jalr	268(ra) # 80005578 <_ZdlPv>
    80004474:	00048513          	mv	a0,s1
    80004478:	00008097          	auipc	ra,0x8
    8000447c:	640080e7          	jalr	1600(ra) # 8000cab8 <_Unwind_Resume>
    80004480:	00050913          	mv	s2,a0
    waitForAll = new Semaphore(0);
    80004484:	00048513          	mv	a0,s1
    80004488:	00001097          	auipc	ra,0x1
    8000448c:	0f0080e7          	jalr	240(ra) # 80005578 <_ZdlPv>
    80004490:	00090513          	mv	a0,s2
    80004494:	00008097          	auipc	ra,0x8
    80004498:	624080e7          	jalr	1572(ra) # 8000cab8 <_Unwind_Resume>
    8000449c:	00050493          	mv	s1,a0
    consumerThread = new ConsumerSync(data+threadNum);
    800044a0:	000b0513          	mv	a0,s6
    800044a4:	00001097          	auipc	ra,0x1
    800044a8:	0d4080e7          	jalr	212(ra) # 80005578 <_ZdlPv>
    800044ac:	00048513          	mv	a0,s1
    800044b0:	00008097          	auipc	ra,0x8
    800044b4:	608080e7          	jalr	1544(ra) # 8000cab8 <_Unwind_Resume>
    800044b8:	00050493          	mv	s1,a0
            threads[i] = new ProducerSync(data+i);
    800044bc:	000c8513          	mv	a0,s9
    800044c0:	00001097          	auipc	ra,0x1
    800044c4:	0b8080e7          	jalr	184(ra) # 80005578 <_ZdlPv>
    800044c8:	00048513          	mv	a0,s1
    800044cc:	00008097          	auipc	ra,0x8
    800044d0:	5ec080e7          	jalr	1516(ra) # 8000cab8 <_Unwind_Resume>
    800044d4:	00050493          	mv	s1,a0
            threads[i] = new ProducerKeyboard(data+i);
    800044d8:	000c8513          	mv	a0,s9
    800044dc:	00001097          	auipc	ra,0x1
    800044e0:	09c080e7          	jalr	156(ra) # 80005578 <_ZdlPv>
    800044e4:	00048513          	mv	a0,s1
    800044e8:	00008097          	auipc	ra,0x8
    800044ec:	5d0080e7          	jalr	1488(ra) # 8000cab8 <_Unwind_Resume>

00000000800044f0 <_ZN12ConsumerSyncD1Ev>:
class ConsumerSync:public Thread {
    800044f0:	ff010113          	addi	sp,sp,-16
    800044f4:	00113423          	sd	ra,8(sp)
    800044f8:	00813023          	sd	s0,0(sp)
    800044fc:	01010413          	addi	s0,sp,16
    80004500:	00005797          	auipc	a5,0x5
    80004504:	10878793          	addi	a5,a5,264 # 80009608 <_ZTV12ConsumerSync+0x10>
    80004508:	00f53023          	sd	a5,0(a0)
    8000450c:	00001097          	auipc	ra,0x1
    80004510:	f6c080e7          	jalr	-148(ra) # 80005478 <_ZN6ThreadD1Ev>
    80004514:	00813083          	ld	ra,8(sp)
    80004518:	00013403          	ld	s0,0(sp)
    8000451c:	01010113          	addi	sp,sp,16
    80004520:	00008067          	ret

0000000080004524 <_ZN12ConsumerSyncD0Ev>:
    80004524:	fe010113          	addi	sp,sp,-32
    80004528:	00113c23          	sd	ra,24(sp)
    8000452c:	00813823          	sd	s0,16(sp)
    80004530:	00913423          	sd	s1,8(sp)
    80004534:	02010413          	addi	s0,sp,32
    80004538:	00050493          	mv	s1,a0
    8000453c:	00005797          	auipc	a5,0x5
    80004540:	0cc78793          	addi	a5,a5,204 # 80009608 <_ZTV12ConsumerSync+0x10>
    80004544:	00f53023          	sd	a5,0(a0)
    80004548:	00001097          	auipc	ra,0x1
    8000454c:	f30080e7          	jalr	-208(ra) # 80005478 <_ZN6ThreadD1Ev>
    80004550:	00048513          	mv	a0,s1
    80004554:	00001097          	auipc	ra,0x1
    80004558:	024080e7          	jalr	36(ra) # 80005578 <_ZdlPv>
    8000455c:	01813083          	ld	ra,24(sp)
    80004560:	01013403          	ld	s0,16(sp)
    80004564:	00813483          	ld	s1,8(sp)
    80004568:	02010113          	addi	sp,sp,32
    8000456c:	00008067          	ret

0000000080004570 <_ZN12ProducerSyncD1Ev>:
class ProducerSync:public Thread {
    80004570:	ff010113          	addi	sp,sp,-16
    80004574:	00113423          	sd	ra,8(sp)
    80004578:	00813023          	sd	s0,0(sp)
    8000457c:	01010413          	addi	s0,sp,16
    80004580:	00005797          	auipc	a5,0x5
    80004584:	06078793          	addi	a5,a5,96 # 800095e0 <_ZTV12ProducerSync+0x10>
    80004588:	00f53023          	sd	a5,0(a0)
    8000458c:	00001097          	auipc	ra,0x1
    80004590:	eec080e7          	jalr	-276(ra) # 80005478 <_ZN6ThreadD1Ev>
    80004594:	00813083          	ld	ra,8(sp)
    80004598:	00013403          	ld	s0,0(sp)
    8000459c:	01010113          	addi	sp,sp,16
    800045a0:	00008067          	ret

00000000800045a4 <_ZN12ProducerSyncD0Ev>:
    800045a4:	fe010113          	addi	sp,sp,-32
    800045a8:	00113c23          	sd	ra,24(sp)
    800045ac:	00813823          	sd	s0,16(sp)
    800045b0:	00913423          	sd	s1,8(sp)
    800045b4:	02010413          	addi	s0,sp,32
    800045b8:	00050493          	mv	s1,a0
    800045bc:	00005797          	auipc	a5,0x5
    800045c0:	02478793          	addi	a5,a5,36 # 800095e0 <_ZTV12ProducerSync+0x10>
    800045c4:	00f53023          	sd	a5,0(a0)
    800045c8:	00001097          	auipc	ra,0x1
    800045cc:	eb0080e7          	jalr	-336(ra) # 80005478 <_ZN6ThreadD1Ev>
    800045d0:	00048513          	mv	a0,s1
    800045d4:	00001097          	auipc	ra,0x1
    800045d8:	fa4080e7          	jalr	-92(ra) # 80005578 <_ZdlPv>
    800045dc:	01813083          	ld	ra,24(sp)
    800045e0:	01013403          	ld	s0,16(sp)
    800045e4:	00813483          	ld	s1,8(sp)
    800045e8:	02010113          	addi	sp,sp,32
    800045ec:	00008067          	ret

00000000800045f0 <_ZN16ProducerKeyboardD1Ev>:
class ProducerKeyboard:public Thread {
    800045f0:	ff010113          	addi	sp,sp,-16
    800045f4:	00113423          	sd	ra,8(sp)
    800045f8:	00813023          	sd	s0,0(sp)
    800045fc:	01010413          	addi	s0,sp,16
    80004600:	00005797          	auipc	a5,0x5
    80004604:	fb878793          	addi	a5,a5,-72 # 800095b8 <_ZTV16ProducerKeyboard+0x10>
    80004608:	00f53023          	sd	a5,0(a0)
    8000460c:	00001097          	auipc	ra,0x1
    80004610:	e6c080e7          	jalr	-404(ra) # 80005478 <_ZN6ThreadD1Ev>
    80004614:	00813083          	ld	ra,8(sp)
    80004618:	00013403          	ld	s0,0(sp)
    8000461c:	01010113          	addi	sp,sp,16
    80004620:	00008067          	ret

0000000080004624 <_ZN16ProducerKeyboardD0Ev>:
    80004624:	fe010113          	addi	sp,sp,-32
    80004628:	00113c23          	sd	ra,24(sp)
    8000462c:	00813823          	sd	s0,16(sp)
    80004630:	00913423          	sd	s1,8(sp)
    80004634:	02010413          	addi	s0,sp,32
    80004638:	00050493          	mv	s1,a0
    8000463c:	00005797          	auipc	a5,0x5
    80004640:	f7c78793          	addi	a5,a5,-132 # 800095b8 <_ZTV16ProducerKeyboard+0x10>
    80004644:	00f53023          	sd	a5,0(a0)
    80004648:	00001097          	auipc	ra,0x1
    8000464c:	e30080e7          	jalr	-464(ra) # 80005478 <_ZN6ThreadD1Ev>
    80004650:	00048513          	mv	a0,s1
    80004654:	00001097          	auipc	ra,0x1
    80004658:	f24080e7          	jalr	-220(ra) # 80005578 <_ZdlPv>
    8000465c:	01813083          	ld	ra,24(sp)
    80004660:	01013403          	ld	s0,16(sp)
    80004664:	00813483          	ld	s1,8(sp)
    80004668:	02010113          	addi	sp,sp,32
    8000466c:	00008067          	ret

0000000080004670 <_ZN16ProducerKeyboard3runEv>:
    void run() override {
    80004670:	ff010113          	addi	sp,sp,-16
    80004674:	00113423          	sd	ra,8(sp)
    80004678:	00813023          	sd	s0,0(sp)
    8000467c:	01010413          	addi	s0,sp,16
        producerKeyboard(td);
    80004680:	02053583          	ld	a1,32(a0)
    80004684:	fffff097          	auipc	ra,0xfffff
    80004688:	7e8080e7          	jalr	2024(ra) # 80003e6c <_ZN16ProducerKeyboard16producerKeyboardEPv>
    }
    8000468c:	00813083          	ld	ra,8(sp)
    80004690:	00013403          	ld	s0,0(sp)
    80004694:	01010113          	addi	sp,sp,16
    80004698:	00008067          	ret

000000008000469c <_ZN12ProducerSync3runEv>:
    void run() override {
    8000469c:	ff010113          	addi	sp,sp,-16
    800046a0:	00113423          	sd	ra,8(sp)
    800046a4:	00813023          	sd	s0,0(sp)
    800046a8:	01010413          	addi	s0,sp,16
        producer(td);
    800046ac:	02053583          	ld	a1,32(a0)
    800046b0:	00000097          	auipc	ra,0x0
    800046b4:	87c080e7          	jalr	-1924(ra) # 80003f2c <_ZN12ProducerSync8producerEPv>
    }
    800046b8:	00813083          	ld	ra,8(sp)
    800046bc:	00013403          	ld	s0,0(sp)
    800046c0:	01010113          	addi	sp,sp,16
    800046c4:	00008067          	ret

00000000800046c8 <_ZN12ConsumerSync3runEv>:
    void run() override {
    800046c8:	ff010113          	addi	sp,sp,-16
    800046cc:	00113423          	sd	ra,8(sp)
    800046d0:	00813023          	sd	s0,0(sp)
    800046d4:	01010413          	addi	s0,sp,16
        consumer(td);
    800046d8:	02053583          	ld	a1,32(a0)
    800046dc:	00000097          	auipc	ra,0x0
    800046e0:	8e4080e7          	jalr	-1820(ra) # 80003fc0 <_ZN12ConsumerSync8consumerEPv>
    }
    800046e4:	00813083          	ld	ra,8(sp)
    800046e8:	00013403          	ld	s0,0(sp)
    800046ec:	01010113          	addi	sp,sp,16
    800046f0:	00008067          	ret

00000000800046f4 <_ZL9sleepyRunPv>:

#include "printing.hpp"

static volatile bool finished[2];

static void sleepyRun(void *arg) {
    800046f4:	fe010113          	addi	sp,sp,-32
    800046f8:	00113c23          	sd	ra,24(sp)
    800046fc:	00813823          	sd	s0,16(sp)
    80004700:	00913423          	sd	s1,8(sp)
    80004704:	01213023          	sd	s2,0(sp)
    80004708:	02010413          	addi	s0,sp,32
    time_t sleep_time = *((time_t *) arg);
    8000470c:	00053903          	ld	s2,0(a0)
    int i = 6;
    80004710:	00600493          	li	s1,6
    while (--i > 0) {
    80004714:	fff4849b          	addiw	s1,s1,-1
    80004718:	04905463          	blez	s1,80004760 <_ZL9sleepyRunPv+0x6c>

        printString("Hello ");
    8000471c:	00005517          	auipc	a0,0x5
    80004720:	f0450513          	addi	a0,a0,-252 # 80009620 <_ZTV12ConsumerSync+0x28>
    80004724:	fffff097          	auipc	ra,0xfffff
    80004728:	a98080e7          	jalr	-1384(ra) # 800031bc <_Z11printStringPKc>
        printInt(sleep_time);
    8000472c:	00000613          	li	a2,0
    80004730:	00a00593          	li	a1,10
    80004734:	0009051b          	sext.w	a0,s2
    80004738:	fffff097          	auipc	ra,0xfffff
    8000473c:	c34080e7          	jalr	-972(ra) # 8000336c <_Z8printIntiii>
        printString(" !\n");
    80004740:	00005517          	auipc	a0,0x5
    80004744:	ee850513          	addi	a0,a0,-280 # 80009628 <_ZTV12ConsumerSync+0x30>
    80004748:	fffff097          	auipc	ra,0xfffff
    8000474c:	a74080e7          	jalr	-1420(ra) # 800031bc <_Z11printStringPKc>
        time_sleep(sleep_time);
    80004750:	00090513          	mv	a0,s2
    80004754:	00000097          	auipc	ra,0x0
    80004758:	300080e7          	jalr	768(ra) # 80004a54 <_Z10time_sleepm>
    while (--i > 0) {
    8000475c:	fb9ff06f          	j	80004714 <_ZL9sleepyRunPv+0x20>
    }
    finished[sleep_time/10-1] = true;
    80004760:	00a00793          	li	a5,10
    80004764:	02f95933          	divu	s2,s2,a5
    80004768:	fff90913          	addi	s2,s2,-1
    8000476c:	00007797          	auipc	a5,0x7
    80004770:	fe478793          	addi	a5,a5,-28 # 8000b750 <_ZL8finished>
    80004774:	01278933          	add	s2,a5,s2
    80004778:	00100793          	li	a5,1
    8000477c:	00f90023          	sb	a5,0(s2)
}
    80004780:	01813083          	ld	ra,24(sp)
    80004784:	01013403          	ld	s0,16(sp)
    80004788:	00813483          	ld	s1,8(sp)
    8000478c:	00013903          	ld	s2,0(sp)
    80004790:	02010113          	addi	sp,sp,32
    80004794:	00008067          	ret

0000000080004798 <_Z12testSleepingv>:

void testSleeping() {
    80004798:	fc010113          	addi	sp,sp,-64
    8000479c:	02113c23          	sd	ra,56(sp)
    800047a0:	02813823          	sd	s0,48(sp)
    800047a4:	02913423          	sd	s1,40(sp)
    800047a8:	04010413          	addi	s0,sp,64
    const int sleepy_thread_count = 2;
    time_t sleep_times[sleepy_thread_count] = {10, 20};
    800047ac:	00a00793          	li	a5,10
    800047b0:	fcf43823          	sd	a5,-48(s0)
    800047b4:	01400793          	li	a5,20
    800047b8:	fcf43c23          	sd	a5,-40(s0)
    thread_t sleepyThread[sleepy_thread_count];

    for (int i = 0; i < sleepy_thread_count; i++) {
    800047bc:	00000493          	li	s1,0
    800047c0:	02c0006f          	j	800047ec <_Z12testSleepingv+0x54>
        thread_create(&sleepyThread[i], sleepyRun, sleep_times + i);
    800047c4:	00349513          	slli	a0,s1,0x3
    800047c8:	fd040793          	addi	a5,s0,-48
    800047cc:	00a78633          	add	a2,a5,a0
    800047d0:	00000597          	auipc	a1,0x0
    800047d4:	f2458593          	addi	a1,a1,-220 # 800046f4 <_ZL9sleepyRunPv>
    800047d8:	fc040793          	addi	a5,s0,-64
    800047dc:	00a78533          	add	a0,a5,a0
    800047e0:	00000097          	auipc	ra,0x0
    800047e4:	090080e7          	jalr	144(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    for (int i = 0; i < sleepy_thread_count; i++) {
    800047e8:	0014849b          	addiw	s1,s1,1
    800047ec:	00100793          	li	a5,1
    800047f0:	fc97dae3          	bge	a5,s1,800047c4 <_Z12testSleepingv+0x2c>
    }

    while (!(finished[0] && finished[1])) {}
    800047f4:	00007797          	auipc	a5,0x7
    800047f8:	f5c7c783          	lbu	a5,-164(a5) # 8000b750 <_ZL8finished>
    800047fc:	fe078ce3          	beqz	a5,800047f4 <_Z12testSleepingv+0x5c>
    80004800:	00007797          	auipc	a5,0x7
    80004804:	f517c783          	lbu	a5,-175(a5) # 8000b751 <_ZL8finished+0x1>
    80004808:	fe0786e3          	beqz	a5,800047f4 <_Z12testSleepingv+0x5c>
}
    8000480c:	03813083          	ld	ra,56(sp)
    80004810:	03013403          	ld	s0,48(sp)
    80004814:	02813483          	ld	s1,40(sp)
    80004818:	04010113          	addi	sp,sp,64
    8000481c:	00008067          	ret

0000000080004820 <_Z9mem_allocm>:
#include "../h/syscall_c.h"

void* mem_alloc(size_t size) {
    80004820:	ff010113          	addi	sp,sp,-16
    80004824:	00813423          	sd	s0,8(sp)
    80004828:	01010413          	addi	s0,sp,16
    size_t blocks = (size + MEM_BLOCK_SIZE - 1) / MEM_BLOCK_SIZE;
    8000482c:	03f50593          	addi	a1,a0,63
    register uint64 a0 asm("a0") = 0x01;
    80004830:	00100513          	li	a0,1
    register uint64 a1 asm("a1") = blocks;
    80004834:	0065d593          	srli	a1,a1,0x6
    asm volatile("ecall" : "+r"(a0) : "r"(a1) : "memory");
    80004838:	00000073          	ecall
    return (void*)a0;
}
    8000483c:	00813403          	ld	s0,8(sp)
    80004840:	01010113          	addi	sp,sp,16
    80004844:	00008067          	ret

0000000080004848 <_Z8mem_freePv>:

int mem_free(void* ptr) {
    80004848:	ff010113          	addi	sp,sp,-16
    8000484c:	00813423          	sd	s0,8(sp)
    80004850:	01010413          	addi	s0,sp,16
    80004854:	00050593          	mv	a1,a0
    register uint64 a0 asm("a0") = 0x02;
    80004858:	00200513          	li	a0,2
    register uint64 a1 asm("a1") = (uint64)ptr;
    asm volatile("ecall" : "+r"(a0) : "r"(a1) : "memory");
    8000485c:	00000073          	ecall
    return (int)a0;
}
    80004860:	0005051b          	sext.w	a0,a0
    80004864:	00813403          	ld	s0,8(sp)
    80004868:	01010113          	addi	sp,sp,16
    8000486c:	00008067          	ret

0000000080004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>:

int thread_create(thread_t* handle, void(*start_routine)(void*), void* arg) {
    80004870:	fd010113          	addi	sp,sp,-48
    80004874:	02113423          	sd	ra,40(sp)
    80004878:	02813023          	sd	s0,32(sp)
    8000487c:	00913c23          	sd	s1,24(sp)
    80004880:	01213823          	sd	s2,16(sp)
    80004884:	01313423          	sd	s3,8(sp)
    80004888:	03010413          	addi	s0,sp,48
    8000488c:	00050993          	mv	s3,a0
    80004890:	00058913          	mv	s2,a1
    80004894:	00060493          	mv	s1,a2
    
    void* stackMem = mem_alloc(DEFAULT_STACK_SIZE);
    80004898:	00001537          	lui	a0,0x1
    8000489c:	00000097          	auipc	ra,0x0
    800048a0:	f84080e7          	jalr	-124(ra) # 80004820 <_Z9mem_allocm>
    
    if (!stackMem) 
    800048a4:	04050263          	beqz	a0,800048e8 <_Z13thread_createPP13ThreadContextPFvPvES2_+0x78>
    800048a8:	00050713          	mv	a4,a0
        return -1;

    void* stackTop = (char*)stackMem + DEFAULT_STACK_SIZE;

    register uint64 a0 asm("a0") = 0x11;
    800048ac:	01100513          	li	a0,17

    register uint64 a1 asm("a1") = (uint64)handle;
    800048b0:	00098593          	mv	a1,s3
    register uint64 a2 asm("a2") = (uint64)start_routine;
    800048b4:	00090613          	mv	a2,s2
    register uint64 a3 asm("a3") = (uint64)arg;
    800048b8:	00048693          	mv	a3,s1
    register uint64 a4 asm("a4") = (uint64)stackTop;
    800048bc:	000017b7          	lui	a5,0x1
    800048c0:	00f70733          	add	a4,a4,a5
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4) : "memory");
    800048c4:	00000073          	ecall
    return (int)a0;
    800048c8:	0005051b          	sext.w	a0,a0
}
    800048cc:	02813083          	ld	ra,40(sp)
    800048d0:	02013403          	ld	s0,32(sp)
    800048d4:	01813483          	ld	s1,24(sp)
    800048d8:	01013903          	ld	s2,16(sp)
    800048dc:	00813983          	ld	s3,8(sp)
    800048e0:	03010113          	addi	sp,sp,48
    800048e4:	00008067          	ret
        return -1;
    800048e8:	fff00513          	li	a0,-1
    800048ec:	fe1ff06f          	j	800048cc <_Z13thread_createPP13ThreadContextPFvPvES2_+0x5c>

00000000800048f0 <_Z11thread_exitv>:

int thread_exit() {
    800048f0:	ff010113          	addi	sp,sp,-16
    800048f4:	00813423          	sd	s0,8(sp)
    800048f8:	01010413          	addi	s0,sp,16
    register uint64 a0 asm("a0") = 0x12;
    800048fc:	01200513          	li	a0,18
    asm volatile("ecall" : "+r"(a0) : : "memory");
    80004900:	00000073          	ecall
    return (int)a0;
}
    80004904:	0005051b          	sext.w	a0,a0
    80004908:	00813403          	ld	s0,8(sp)
    8000490c:	01010113          	addi	sp,sp,16
    80004910:	00008067          	ret

0000000080004914 <_Z15thread_dispatchv>:

void thread_dispatch() {
    80004914:	ff010113          	addi	sp,sp,-16
    80004918:	00813423          	sd	s0,8(sp)
    8000491c:	01010413          	addi	s0,sp,16
    register uint64 a0 asm("a0") = 0x13;
    80004920:	01300513          	li	a0,19
    asm volatile("ecall" : "+r"(a0) :  : "memory");
    80004924:	00000073          	ecall
}
    80004928:	00813403          	ld	s0,8(sp)
    8000492c:	01010113          	addi	sp,sp,16
    80004930:	00008067          	ret

0000000080004934 <_Z8sem_openPP10KSemaphorej>:

int sem_open(sem_t* handle, unsigned init) {
    80004934:	ff010113          	addi	sp,sp,-16
    80004938:	00813423          	sd	s0,8(sp)
    8000493c:	01010413          	addi	s0,sp,16
    80004940:	00050793          	mv	a5,a0
    80004944:	00058613          	mv	a2,a1
    register uint64 a0 asm("a0") = 0x21;
    80004948:	02100513          	li	a0,33
    register uint64 a1 asm("a1") = (uint64)handle;
    8000494c:	00078593          	mv	a1,a5
    register uint64 a2 asm("a2") = (uint64)init;
    80004950:	02061613          	slli	a2,a2,0x20
    80004954:	02065613          	srli	a2,a2,0x20
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2) : "memory");
    80004958:	00000073          	ecall
    return (int)a0;
}
    8000495c:	0005051b          	sext.w	a0,a0
    80004960:	00813403          	ld	s0,8(sp)
    80004964:	01010113          	addi	sp,sp,16
    80004968:	00008067          	ret

000000008000496c <_Z9sem_closeP10KSemaphore>:

int sem_close(sem_t handle) {
    8000496c:	ff010113          	addi	sp,sp,-16
    80004970:	00813423          	sd	s0,8(sp)
    80004974:	01010413          	addi	s0,sp,16
    80004978:	00050593          	mv	a1,a0
    register uint64 a0 asm("a0") = 0x22;
    8000497c:	02200513          	li	a0,34
    register uint64 a1 asm("a1") = (uint64)handle;
    asm volatile("ecall" : "+r"(a0) : "r"(a1) : "memory");
    80004980:	00000073          	ecall
    return (int)a0;
}
    80004984:	0005051b          	sext.w	a0,a0
    80004988:	00813403          	ld	s0,8(sp)
    8000498c:	01010113          	addi	sp,sp,16
    80004990:	00008067          	ret

0000000080004994 <_Z8sem_waitP10KSemaphore>:

int sem_wait(sem_t id) {
    80004994:	ff010113          	addi	sp,sp,-16
    80004998:	00813423          	sd	s0,8(sp)
    8000499c:	01010413          	addi	s0,sp,16
    800049a0:	00050593          	mv	a1,a0
    register uint64 a0 asm("a0") = 0x23;
    800049a4:	02300513          	li	a0,35
    register uint64 a1 asm("a1") = (uint64)id;
    asm volatile("ecall" : "+r"(a0) : "r"(a1) : "memory");
    800049a8:	00000073          	ecall
    return (int)a0;
}
    800049ac:	0005051b          	sext.w	a0,a0
    800049b0:	00813403          	ld	s0,8(sp)
    800049b4:	01010113          	addi	sp,sp,16
    800049b8:	00008067          	ret

00000000800049bc <_Z10sem_signalP10KSemaphore>:

int sem_signal(sem_t id) {
    800049bc:	ff010113          	addi	sp,sp,-16
    800049c0:	00813423          	sd	s0,8(sp)
    800049c4:	01010413          	addi	s0,sp,16
    800049c8:	00050593          	mv	a1,a0
    register uint64 a0 asm("a0") = 0x24;
    800049cc:	02400513          	li	a0,36
    register uint64 a1 asm("a1") = (uint64)id;
    asm volatile("ecall" : "+r"(a0) : "r"(a1) : "memory");
    800049d0:	00000073          	ecall
    return (int)a0;
}
    800049d4:	0005051b          	sext.w	a0,a0
    800049d8:	00813403          	ld	s0,8(sp)
    800049dc:	01010113          	addi	sp,sp,16
    800049e0:	00008067          	ret

00000000800049e4 <_Z10sem_wait_nP10KSemaphorej>:

int sem_wait_n(sem_t id, unsigned n) {
    800049e4:	ff010113          	addi	sp,sp,-16
    800049e8:	00813423          	sd	s0,8(sp)
    800049ec:	01010413          	addi	s0,sp,16
    800049f0:	00050793          	mv	a5,a0
    800049f4:	00058613          	mv	a2,a1
    register uint64 a0 asm("a0") = 0x25;
    800049f8:	02500513          	li	a0,37
    register uint64 a1 asm("a1") = (uint64)id;
    800049fc:	00078593          	mv	a1,a5
    register uint64 a2 asm("a2") = (uint64)n;
    80004a00:	02061613          	slli	a2,a2,0x20
    80004a04:	02065613          	srli	a2,a2,0x20
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2) : "memory");
    80004a08:	00000073          	ecall
    return (int)a0;
}
    80004a0c:	0005051b          	sext.w	a0,a0
    80004a10:	00813403          	ld	s0,8(sp)
    80004a14:	01010113          	addi	sp,sp,16
    80004a18:	00008067          	ret

0000000080004a1c <_Z12sem_signal_nP10KSemaphorej>:

int sem_signal_n(sem_t id, unsigned n) {
    80004a1c:	ff010113          	addi	sp,sp,-16
    80004a20:	00813423          	sd	s0,8(sp)
    80004a24:	01010413          	addi	s0,sp,16
    80004a28:	00050793          	mv	a5,a0
    80004a2c:	00058613          	mv	a2,a1
    register uint64 a0 asm("a0") = 0x26;
    80004a30:	02600513          	li	a0,38
    register uint64 a1 asm("a1") = (uint64)id;
    80004a34:	00078593          	mv	a1,a5
    register uint64 a2 asm("a2") = (uint64)n;
    80004a38:	02061613          	slli	a2,a2,0x20
    80004a3c:	02065613          	srli	a2,a2,0x20
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2) : "memory");
    80004a40:	00000073          	ecall
    return (int)a0;
}
    80004a44:	0005051b          	sext.w	a0,a0
    80004a48:	00813403          	ld	s0,8(sp)
    80004a4c:	01010113          	addi	sp,sp,16
    80004a50:	00008067          	ret

0000000080004a54 <_Z10time_sleepm>:

int time_sleep(time_t t) {
    80004a54:	ff010113          	addi	sp,sp,-16
    80004a58:	00813423          	sd	s0,8(sp)
    80004a5c:	01010413          	addi	s0,sp,16
    80004a60:	00050593          	mv	a1,a0
    register uint64 a0 asm("a0") = 0x31;
    80004a64:	03100513          	li	a0,49
    register uint64 a1 asm("a1") = (uint64)t;
    asm volatile("ecall" : "+r"(a0) : "r"(a1) : "memory");
    80004a68:	00000073          	ecall
    return (int)a0;
}
    80004a6c:	0005051b          	sext.w	a0,a0
    80004a70:	00813403          	ld	s0,8(sp)
    80004a74:	01010113          	addi	sp,sp,16
    80004a78:	00008067          	ret

0000000080004a7c <_Z4getcv>:

extern sem_t inputConsoleSem;

char getc() {
    80004a7c:	ff010113          	addi	sp,sp,-16
    80004a80:	00113423          	sd	ra,8(sp)
    80004a84:	00813023          	sd	s0,0(sp)
    80004a88:	01010413          	addi	s0,sp,16
    sem_wait(inputConsoleSem);
    80004a8c:	00007517          	auipc	a0,0x7
    80004a90:	ccc53503          	ld	a0,-820(a0) # 8000b758 <inputConsoleSem>
    80004a94:	00000097          	auipc	ra,0x0
    80004a98:	f00080e7          	jalr	-256(ra) # 80004994 <_Z8sem_waitP10KSemaphore>
    register uint64 a0 asm("a0") = 0x41;
    80004a9c:	04100513          	li	a0,65
    asm volatile("ecall" : "+r"(a0) : : "memory");
    80004aa0:	00000073          	ecall
    return (char)a0;
}
    80004aa4:	0ff57513          	andi	a0,a0,255
    80004aa8:	00813083          	ld	ra,8(sp)
    80004aac:	00013403          	ld	s0,0(sp)
    80004ab0:	01010113          	addi	sp,sp,16
    80004ab4:	00008067          	ret

0000000080004ab8 <_Z4putcc>:

void putc(char c) {
    80004ab8:	ff010113          	addi	sp,sp,-16
    80004abc:	00813423          	sd	s0,8(sp)
    80004ac0:	01010413          	addi	s0,sp,16
    80004ac4:	00050593          	mv	a1,a0
    register uint64 a0 asm("a0") = 0x42;
    80004ac8:	04200513          	li	a0,66
    register uint64 a1 asm("a1") = (uint64)c;
    asm volatile("ecall" : "+r"(a0) : "r"(a1) : "memory");
    80004acc:	00000073          	ecall
}
    80004ad0:	00813403          	ld	s0,8(sp)
    80004ad4:	01010113          	addi	sp,sp,16
    80004ad8:	00008067          	ret

0000000080004adc <_ZN8KConsole16outputThreadBodyEPv>:
            inputItemAvailable->signal();
        }
    }
}

void KConsole::outputThreadBody(void*) {
    80004adc:	ff010113          	addi	sp,sp,-16
    80004ae0:	00113423          	sd	ra,8(sp)
    80004ae4:	00813023          	sd	s0,0(sp)
    80004ae8:	01010413          	addi	s0,sp,16
    80004aec:	0100006f          	j	80004afc <_ZN8KConsole16outputThreadBodyEPv+0x20>
        char c = outputBuffer[outHead];
        outHead = (outHead + 1) % BUFFER_SIZE;
        outCount--;

        while (!(*(volatile char*)CONSOLE_STATUS & CONSOLE_TX_STATUS_BIT)) {}
        *(volatile char*)CONSOLE_TX_DATA = c;
    80004af0:	00004797          	auipc	a5,0x4
    80004af4:	5187b783          	ld	a5,1304(a5) # 80009008 <CONSOLE_TX_DATA>
    80004af8:	00c78023          	sb	a2,0(a5)
        sem_wait((sem_t)outputItemAvailable);
    80004afc:	00007517          	auipc	a0,0x7
    80004b00:	c7c53503          	ld	a0,-900(a0) # 8000b778 <_ZN8KConsole19outputItemAvailableE>
    80004b04:	00000097          	auipc	ra,0x0
    80004b08:	e90080e7          	jalr	-368(ra) # 80004994 <_Z8sem_waitP10KSemaphore>
        char c = outputBuffer[outHead];
    80004b0c:	00007697          	auipc	a3,0x7
    80004b10:	c7c68693          	addi	a3,a3,-900 # 8000b788 <_ZN8KConsole7outHeadE>
    80004b14:	0006a783          	lw	a5,0(a3)
    80004b18:	00007717          	auipc	a4,0x7
    80004b1c:	cd870713          	addi	a4,a4,-808 # 8000b7f0 <_ZN8KConsole12outputBufferE>
    80004b20:	00f70733          	add	a4,a4,a5
    80004b24:	00074603          	lbu	a2,0(a4)
        outHead = (outHead + 1) % BUFFER_SIZE;
    80004b28:	0017879b          	addiw	a5,a5,1
    80004b2c:	41f7d71b          	sraiw	a4,a5,0x1f
    80004b30:	0187571b          	srliw	a4,a4,0x18
    80004b34:	00e787bb          	addw	a5,a5,a4
    80004b38:	0ff7f793          	andi	a5,a5,255
    80004b3c:	40e787bb          	subw	a5,a5,a4
    80004b40:	00f6a023          	sw	a5,0(a3)
        outCount--;
    80004b44:	00007717          	auipc	a4,0x7
    80004b48:	c3c70713          	addi	a4,a4,-964 # 8000b780 <_ZN8KConsole8outCountE>
    80004b4c:	00072783          	lw	a5,0(a4)
    80004b50:	fff7879b          	addiw	a5,a5,-1
    80004b54:	00f72023          	sw	a5,0(a4)
        while (!(*(volatile char*)CONSOLE_STATUS & CONSOLE_TX_STATUS_BIT)) {}
    80004b58:	00004797          	auipc	a5,0x4
    80004b5c:	4b87b783          	ld	a5,1208(a5) # 80009010 <CONSOLE_STATUS>
    80004b60:	0007c783          	lbu	a5,0(a5)
    80004b64:	0ff7f793          	andi	a5,a5,255
    80004b68:	0207f793          	andi	a5,a5,32
    80004b6c:	fe0786e3          	beqz	a5,80004b58 <_ZN8KConsole16outputThreadBodyEPv+0x7c>
    80004b70:	f81ff06f          	j	80004af0 <_ZN8KConsole16outputThreadBodyEPv+0x14>

0000000080004b74 <_ZN8KConsole4initEv>:
void KConsole::init() {
    80004b74:	ff010113          	addi	sp,sp,-16
    80004b78:	00113423          	sd	ra,8(sp)
    80004b7c:	00813023          	sd	s0,0(sp)
    80004b80:	01010413          	addi	s0,sp,16
    outputItemAvailable = KSemaphore::create(0);
    80004b84:	00000513          	li	a0,0
    80004b88:	00000097          	auipc	ra,0x0
    80004b8c:	248080e7          	jalr	584(ra) # 80004dd0 <_ZN10KSemaphore6createEj>
    80004b90:	00007797          	auipc	a5,0x7
    80004b94:	bea7b423          	sd	a0,-1048(a5) # 8000b778 <_ZN8KConsole19outputItemAvailableE>
    inputItemAvailable = KSemaphore::create(0);
    80004b98:	00000513          	li	a0,0
    80004b9c:	00000097          	auipc	ra,0x0
    80004ba0:	234080e7          	jalr	564(ra) # 80004dd0 <_ZN10KSemaphore6createEj>
    80004ba4:	00007797          	auipc	a5,0x7
    80004ba8:	baa7be23          	sd	a0,-1092(a5) # 8000b760 <_ZN8KConsole18inputItemAvailableE>
    inputConsoleSem = (sem_t)inputItemAvailable;
    80004bac:	00007797          	auipc	a5,0x7
    80004bb0:	baa7b623          	sd	a0,-1108(a5) # 8000b758 <inputConsoleSem>
    ThreadContext::createKernelThread(outputThreadBody, nullptr);
    80004bb4:	00000593          	li	a1,0
    80004bb8:	00000517          	auipc	a0,0x0
    80004bbc:	f2450513          	addi	a0,a0,-220 # 80004adc <_ZN8KConsole16outputThreadBodyEPv>
    80004bc0:	00001097          	auipc	ra,0x1
    80004bc4:	eac080e7          	jalr	-340(ra) # 80005a6c <_ZN13ThreadContext18createKernelThreadEPFvPvES0_>
}
    80004bc8:	00813083          	ld	ra,8(sp)
    80004bcc:	00013403          	ld	s0,0(sp)
    80004bd0:	01010113          	addi	sp,sp,16
    80004bd4:	00008067          	ret

0000000080004bd8 <_ZN8KConsole4putcEc>:
    if (outCount >= BUFFER_SIZE) return;
    80004bd8:	00007717          	auipc	a4,0x7
    80004bdc:	ba872703          	lw	a4,-1112(a4) # 8000b780 <_ZN8KConsole8outCountE>
    80004be0:	0ff00793          	li	a5,255
    80004be4:	00e7d463          	bge	a5,a4,80004bec <_ZN8KConsole4putcEc+0x14>
    80004be8:	00008067          	ret
void KConsole::putc(char c) {
    80004bec:	ff010113          	addi	sp,sp,-16
    80004bf0:	00113423          	sd	ra,8(sp)
    80004bf4:	00813023          	sd	s0,0(sp)
    80004bf8:	01010413          	addi	s0,sp,16
    outputBuffer[outTail] = c;
    80004bfc:	00007617          	auipc	a2,0x7
    80004c00:	b8860613          	addi	a2,a2,-1144 # 8000b784 <_ZN8KConsole7outTailE>
    80004c04:	00062783          	lw	a5,0(a2)
    80004c08:	00007697          	auipc	a3,0x7
    80004c0c:	be868693          	addi	a3,a3,-1048 # 8000b7f0 <_ZN8KConsole12outputBufferE>
    80004c10:	00f686b3          	add	a3,a3,a5
    80004c14:	00a68023          	sb	a0,0(a3)
    outTail = (outTail + 1) % BUFFER_SIZE;
    80004c18:	0017879b          	addiw	a5,a5,1
    80004c1c:	41f7d69b          	sraiw	a3,a5,0x1f
    80004c20:	0186d69b          	srliw	a3,a3,0x18
    80004c24:	00d787bb          	addw	a5,a5,a3
    80004c28:	0ff7f793          	andi	a5,a5,255
    80004c2c:	40d787bb          	subw	a5,a5,a3
    80004c30:	00f62023          	sw	a5,0(a2)
    outCount++;
    80004c34:	0017071b          	addiw	a4,a4,1
    80004c38:	00007797          	auipc	a5,0x7
    80004c3c:	b4e7a423          	sw	a4,-1208(a5) # 8000b780 <_ZN8KConsole8outCountE>
    outputItemAvailable->signal();
    80004c40:	00007517          	auipc	a0,0x7
    80004c44:	b3853503          	ld	a0,-1224(a0) # 8000b778 <_ZN8KConsole19outputItemAvailableE>
    80004c48:	00000097          	auipc	ra,0x0
    80004c4c:	36c080e7          	jalr	876(ra) # 80004fb4 <_ZN10KSemaphore6signalEv>
}
    80004c50:	00813083          	ld	ra,8(sp)
    80004c54:	00013403          	ld	s0,0(sp)
    80004c58:	01010113          	addi	sp,sp,16
    80004c5c:	00008067          	ret

0000000080004c60 <_ZN8KConsole4getcEv>:
char KConsole::getc() {
    80004c60:	ff010113          	addi	sp,sp,-16
    80004c64:	00813423          	sd	s0,8(sp)
    80004c68:	01010413          	addi	s0,sp,16
    char c = inputBuffer[inHead];
    80004c6c:	00007617          	auipc	a2,0x7
    80004c70:	b0460613          	addi	a2,a2,-1276 # 8000b770 <_ZN8KConsole6inHeadE>
    80004c74:	00062783          	lw	a5,0(a2)
    80004c78:	00007697          	auipc	a3,0x7
    80004c7c:	b7868693          	addi	a3,a3,-1160 # 8000b7f0 <_ZN8KConsole12outputBufferE>
    80004c80:	00f686b3          	add	a3,a3,a5
    inHead = (inHead + 1) % BUFFER_SIZE;
    80004c84:	0017879b          	addiw	a5,a5,1
    80004c88:	41f7d71b          	sraiw	a4,a5,0x1f
    80004c8c:	0187571b          	srliw	a4,a4,0x18
    80004c90:	00e787bb          	addw	a5,a5,a4
    80004c94:	0ff7f793          	andi	a5,a5,255
    80004c98:	40e787bb          	subw	a5,a5,a4
    80004c9c:	00f62023          	sw	a5,0(a2)
    inCount--;
    80004ca0:	00007717          	auipc	a4,0x7
    80004ca4:	ac870713          	addi	a4,a4,-1336 # 8000b768 <_ZN8KConsole7inCountE>
    80004ca8:	00072783          	lw	a5,0(a4)
    80004cac:	fff7879b          	addiw	a5,a5,-1
    80004cb0:	00f72023          	sw	a5,0(a4)
}
    80004cb4:	1006c503          	lbu	a0,256(a3)
    80004cb8:	00813403          	ld	s0,8(sp)
    80004cbc:	01010113          	addi	sp,sp,16
    80004cc0:	00008067          	ret

0000000080004cc4 <_ZN8KConsole15handleInterruptEv>:
    while (*(volatile char*)CONSOLE_STATUS & CONSOLE_RX_STATUS_BIT) {
    80004cc4:	00004797          	auipc	a5,0x4
    80004cc8:	34c7b783          	ld	a5,844(a5) # 80009010 <CONSOLE_STATUS>
    80004ccc:	0007c783          	lbu	a5,0(a5)
    80004cd0:	0017f793          	andi	a5,a5,1
    80004cd4:	0c078863          	beqz	a5,80004da4 <_ZN8KConsole15handleInterruptEv+0xe0>
        char c = *(volatile char*)CONSOLE_RX_DATA;
    80004cd8:	00004797          	auipc	a5,0x4
    80004cdc:	3287b783          	ld	a5,808(a5) # 80009000 <CONSOLE_RX_DATA>
    80004ce0:	0007c783          	lbu	a5,0(a5)
    80004ce4:	0ff7f793          	andi	a5,a5,255
        if (inCount < BUFFER_SIZE) {
    80004ce8:	00007717          	auipc	a4,0x7
    80004cec:	a8072703          	lw	a4,-1408(a4) # 8000b768 <_ZN8KConsole7inCountE>
    80004cf0:	0ff00693          	li	a3,255
    80004cf4:	fce6c8e3          	blt	a3,a4,80004cc4 <_ZN8KConsole15handleInterruptEv>
void KConsole::handleInterrupt() {
    80004cf8:	ff010113          	addi	sp,sp,-16
    80004cfc:	00113423          	sd	ra,8(sp)
    80004d00:	00813023          	sd	s0,0(sp)
    80004d04:	01010413          	addi	s0,sp,16
            inputBuffer[inTail] = c;
    80004d08:	00007597          	auipc	a1,0x7
    80004d0c:	a6458593          	addi	a1,a1,-1436 # 8000b76c <_ZN8KConsole6inTailE>
    80004d10:	0005a683          	lw	a3,0(a1)
    80004d14:	00007617          	auipc	a2,0x7
    80004d18:	adc60613          	addi	a2,a2,-1316 # 8000b7f0 <_ZN8KConsole12outputBufferE>
    80004d1c:	00d60633          	add	a2,a2,a3
    80004d20:	10f60023          	sb	a5,256(a2)
            inTail = (inTail + 1) % BUFFER_SIZE;
    80004d24:	0016879b          	addiw	a5,a3,1
    80004d28:	41f7d69b          	sraiw	a3,a5,0x1f
    80004d2c:	0186d69b          	srliw	a3,a3,0x18
    80004d30:	00d787bb          	addw	a5,a5,a3
    80004d34:	0ff7f793          	andi	a5,a5,255
    80004d38:	40d787bb          	subw	a5,a5,a3
    80004d3c:	00f5a023          	sw	a5,0(a1)
            inCount++;
    80004d40:	0017071b          	addiw	a4,a4,1
    80004d44:	00007797          	auipc	a5,0x7
    80004d48:	a2e7a223          	sw	a4,-1500(a5) # 8000b768 <_ZN8KConsole7inCountE>
            inputItemAvailable->signal();
    80004d4c:	00007517          	auipc	a0,0x7
    80004d50:	a1453503          	ld	a0,-1516(a0) # 8000b760 <_ZN8KConsole18inputItemAvailableE>
    80004d54:	00000097          	auipc	ra,0x0
    80004d58:	260080e7          	jalr	608(ra) # 80004fb4 <_ZN10KSemaphore6signalEv>
    while (*(volatile char*)CONSOLE_STATUS & CONSOLE_RX_STATUS_BIT) {
    80004d5c:	00004797          	auipc	a5,0x4
    80004d60:	2b47b783          	ld	a5,692(a5) # 80009010 <CONSOLE_STATUS>
    80004d64:	0007c783          	lbu	a5,0(a5)
    80004d68:	0017f793          	andi	a5,a5,1
    80004d6c:	02078463          	beqz	a5,80004d94 <_ZN8KConsole15handleInterruptEv+0xd0>
        char c = *(volatile char*)CONSOLE_RX_DATA;
    80004d70:	00004797          	auipc	a5,0x4
    80004d74:	2907b783          	ld	a5,656(a5) # 80009000 <CONSOLE_RX_DATA>
    80004d78:	0007c783          	lbu	a5,0(a5)
    80004d7c:	0ff7f793          	andi	a5,a5,255
        if (inCount < BUFFER_SIZE) {
    80004d80:	00007717          	auipc	a4,0x7
    80004d84:	9e872703          	lw	a4,-1560(a4) # 8000b768 <_ZN8KConsole7inCountE>
    80004d88:	0ff00693          	li	a3,255
    80004d8c:	fce6c8e3          	blt	a3,a4,80004d5c <_ZN8KConsole15handleInterruptEv+0x98>
    80004d90:	f79ff06f          	j	80004d08 <_ZN8KConsole15handleInterruptEv+0x44>
}
    80004d94:	00813083          	ld	ra,8(sp)
    80004d98:	00013403          	ld	s0,0(sp)
    80004d9c:	01010113          	addi	sp,sp,16
    80004da0:	00008067          	ret
    80004da4:	00008067          	ret

0000000080004da8 <_ZN10KSemaphoreC1Ej>:
#include "../h/KSemaphore.hpp"
#include "../h/ThreadContext.hpp"
#include "../h/Scheduler.hpp"
#include "../h/MemoryAllocator.hpp"

KSemaphore::KSemaphore(unsigned init)
    80004da8:	ff010113          	addi	sp,sp,-16
    80004dac:	00813423          	sd	s0,8(sp)
    80004db0:	01010413          	addi	s0,sp,16
    : value((int)init), closed(false), blockedHead(nullptr), blockedTail(nullptr) {}
    80004db4:	00b52023          	sw	a1,0(a0)
    80004db8:	00050223          	sb	zero,4(a0)
    80004dbc:	00053423          	sd	zero,8(a0)
    80004dc0:	00053823          	sd	zero,16(a0)
    80004dc4:	00813403          	ld	s0,8(sp)
    80004dc8:	01010113          	addi	sp,sp,16
    80004dcc:	00008067          	ret

0000000080004dd0 <_ZN10KSemaphore6createEj>:

// Alocira semafor direktno iz alokatora jezgra
KSemaphore* KSemaphore::create(unsigned init) {
    80004dd0:	fe010113          	addi	sp,sp,-32
    80004dd4:	00113c23          	sd	ra,24(sp)
    80004dd8:	00813823          	sd	s0,16(sp)
    80004ddc:	00913423          	sd	s1,8(sp)
    80004de0:	02010413          	addi	s0,sp,32
    80004de4:	00050493          	mv	s1,a0
    KSemaphore* sem = (KSemaphore*)MemoryAllocator::getInstance().allocate(sizeof(KSemaphore));
    80004de8:	00001097          	auipc	ra,0x1
    80004dec:	078080e7          	jalr	120(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    80004df0:	01800593          	li	a1,24
    80004df4:	00001097          	auipc	ra,0x1
    80004df8:	0c8080e7          	jalr	200(ra) # 80005ebc <_ZN15MemoryAllocator8allocateEm>
    if (!sem) return nullptr;
    80004dfc:	00050a63          	beqz	a0,80004e10 <_ZN10KSemaphore6createEj+0x40>

    sem->value = (int)init;
    80004e00:	00952023          	sw	s1,0(a0)
    sem->closed = false;
    80004e04:	00050223          	sb	zero,4(a0)
    sem->blockedHead = nullptr;
    80004e08:	00053423          	sd	zero,8(a0)
    sem->blockedTail = nullptr;
    80004e0c:	00053823          	sd	zero,16(a0)
    return sem;
}
    80004e10:	01813083          	ld	ra,24(sp)
    80004e14:	01013403          	ld	s0,16(sp)
    80004e18:	00813483          	ld	s1,8(sp)
    80004e1c:	02010113          	addi	sp,sp,32
    80004e20:	00008067          	ret

0000000080004e24 <_ZN10KSemaphore5blockEv>:
    }
    return 0;
}

// Blokira tekucu nit — stavlja je u red blokiranih i poziva dispatch
void KSemaphore::block() {
    80004e24:	ff010113          	addi	sp,sp,-16
    80004e28:	00113423          	sd	ra,8(sp)
    80004e2c:	00813023          	sd	s0,0(sp)
    80004e30:	01010413          	addi	s0,sp,16
    ThreadContext* t = ThreadContext::running;
    80004e34:	00007797          	auipc	a5,0x7
    80004e38:	9747b783          	ld	a5,-1676(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>

    uint64 getStackPointer() const { return stackPointer; }
    void setStackPointer(uint64 sp) { stackPointer = sp; }

    State getState() const { return state; }
    void setState(State s) { state = s; }
    80004e3c:	00300713          	li	a4,3
    80004e40:	00e7ac23          	sw	a4,24(a5)
    t->setState(ThreadContext::BLOCKED);

    // Dodaj na kraj reda blokiranih
    t->next = nullptr;
    80004e44:	0207b423          	sd	zero,40(a5)
    if (blockedTail) {
    80004e48:	01053703          	ld	a4,16(a0)
    80004e4c:	02070263          	beqz	a4,80004e70 <_ZN10KSemaphore5blockEv+0x4c>
        blockedTail->next = t;
    80004e50:	02f73423          	sd	a5,40(a4)
        blockedTail = t;
    80004e54:	00f53823          	sd	a5,16(a0)
    } else {
        blockedHead = blockedTail = t;
    }

    // Dispatch bira sledecu nit (tekuca je BLOCKED pa se ne vraca u scheduler)
    ThreadContext::dispatch();
    80004e58:	00001097          	auipc	ra,0x1
    80004e5c:	d78080e7          	jalr	-648(ra) # 80005bd0 <_ZN13ThreadContext8dispatchEv>
}
    80004e60:	00813083          	ld	ra,8(sp)
    80004e64:	00013403          	ld	s0,0(sp)
    80004e68:	01010113          	addi	sp,sp,16
    80004e6c:	00008067          	ret
        blockedHead = blockedTail = t;
    80004e70:	00f53823          	sd	a5,16(a0)
    80004e74:	00f53423          	sd	a5,8(a0)
    80004e78:	fe1ff06f          	j	80004e58 <_ZN10KSemaphore5blockEv+0x34>

0000000080004e7c <_ZN10KSemaphore4waitEv>:
    if (closed) return -1;
    80004e7c:	00454783          	lbu	a5,4(a0)
    80004e80:	04079e63          	bnez	a5,80004edc <_ZN10KSemaphore4waitEv+0x60>
int KSemaphore::wait() {
    80004e84:	fe010113          	addi	sp,sp,-32
    80004e88:	00113c23          	sd	ra,24(sp)
    80004e8c:	00813823          	sd	s0,16(sp)
    80004e90:	00913423          	sd	s1,8(sp)
    80004e94:	02010413          	addi	s0,sp,32
    80004e98:	00050493          	mv	s1,a0
    value--;
    80004e9c:	00052783          	lw	a5,0(a0)
    80004ea0:	fff7879b          	addiw	a5,a5,-1
    80004ea4:	00f52023          	sw	a5,0(a0)
    if (value < 0) {
    80004ea8:	02079713          	slli	a4,a5,0x20
    80004eac:	02074263          	bltz	a4,80004ed0 <_ZN10KSemaphore4waitEv+0x54>
    if (closed) return -1;
    80004eb0:	0044c783          	lbu	a5,4(s1)
    80004eb4:	02079863          	bnez	a5,80004ee4 <_ZN10KSemaphore4waitEv+0x68>
    return 0;
    80004eb8:	00000513          	li	a0,0
}
    80004ebc:	01813083          	ld	ra,24(sp)
    80004ec0:	01013403          	ld	s0,16(sp)
    80004ec4:	00813483          	ld	s1,8(sp)
    80004ec8:	02010113          	addi	sp,sp,32
    80004ecc:	00008067          	ret
        block();
    80004ed0:	00000097          	auipc	ra,0x0
    80004ed4:	f54080e7          	jalr	-172(ra) # 80004e24 <_ZN10KSemaphore5blockEv>
    80004ed8:	fd9ff06f          	j	80004eb0 <_ZN10KSemaphore4waitEv+0x34>
    if (closed) return -1;
    80004edc:	fff00513          	li	a0,-1
}
    80004ee0:	00008067          	ret
    if (closed) return -1;
    80004ee4:	fff00513          	li	a0,-1
    80004ee8:	fd5ff06f          	j	80004ebc <_ZN10KSemaphore4waitEv+0x40>

0000000080004eec <_ZN10KSemaphore5waitNEj>:
    if (closed) return -1;
    80004eec:	00454783          	lbu	a5,4(a0)
    80004ef0:	04079463          	bnez	a5,80004f38 <_ZN10KSemaphore5waitNEj+0x4c>
int KSemaphore::waitN(unsigned n) {
    80004ef4:	fd010113          	addi	sp,sp,-48
    80004ef8:	02113423          	sd	ra,40(sp)
    80004efc:	02813023          	sd	s0,32(sp)
    80004f00:	00913c23          	sd	s1,24(sp)
    80004f04:	01213823          	sd	s2,16(sp)
    80004f08:	01313423          	sd	s3,8(sp)
    80004f0c:	03010413          	addi	s0,sp,48
    80004f10:	00050913          	mv	s2,a0
    80004f14:	00058993          	mv	s3,a1
    for (unsigned i = 0; i < n; i++) {
    80004f18:	00000493          	li	s1,0
    80004f1c:	0334f263          	bgeu	s1,s3,80004f40 <_ZN10KSemaphore5waitNEj+0x54>
        int ret = wait();
    80004f20:	00090513          	mv	a0,s2
    80004f24:	00000097          	auipc	ra,0x0
    80004f28:	f58080e7          	jalr	-168(ra) # 80004e7c <_ZN10KSemaphore4waitEv>
        if (ret < 0) return ret;
    80004f2c:	00054c63          	bltz	a0,80004f44 <_ZN10KSemaphore5waitNEj+0x58>
    for (unsigned i = 0; i < n; i++) {
    80004f30:	0014849b          	addiw	s1,s1,1
    80004f34:	fe9ff06f          	j	80004f1c <_ZN10KSemaphore5waitNEj+0x30>
    if (closed) return -1;
    80004f38:	fff00513          	li	a0,-1
}
    80004f3c:	00008067          	ret
    return 0;
    80004f40:	00000513          	li	a0,0
}
    80004f44:	02813083          	ld	ra,40(sp)
    80004f48:	02013403          	ld	s0,32(sp)
    80004f4c:	01813483          	ld	s1,24(sp)
    80004f50:	01013903          	ld	s2,16(sp)
    80004f54:	00813983          	ld	s3,8(sp)
    80004f58:	03010113          	addi	sp,sp,48
    80004f5c:	00008067          	ret

0000000080004f60 <_ZN10KSemaphore7unblockEv>:

// Deblokira jednu nit sa pocetka reda blokiranih
void KSemaphore::unblock() {
    80004f60:	00050793          	mv	a5,a0
    if (!blockedHead) return;
    80004f64:	00853503          	ld	a0,8(a0)
    80004f68:	04050463          	beqz	a0,80004fb0 <_ZN10KSemaphore7unblockEv+0x50>
void KSemaphore::unblock() {
    80004f6c:	ff010113          	addi	sp,sp,-16
    80004f70:	00113423          	sd	ra,8(sp)
    80004f74:	00813023          	sd	s0,0(sp)
    80004f78:	01010413          	addi	s0,sp,16

    ThreadContext* t = blockedHead;
    blockedHead = blockedHead->next;
    80004f7c:	02853703          	ld	a4,40(a0)
    80004f80:	00e7b423          	sd	a4,8(a5)
    if (!blockedHead) blockedTail = nullptr;
    80004f84:	02070263          	beqz	a4,80004fa8 <_ZN10KSemaphore7unblockEv+0x48>
    t->next = nullptr;
    80004f88:	02053423          	sd	zero,40(a0)
    80004f8c:	00052c23          	sw	zero,24(a0)

    t->setState(ThreadContext::READY);
    Scheduler::addThread(t);
    80004f90:	00001097          	auipc	ra,0x1
    80004f94:	960080e7          	jalr	-1696(ra) # 800058f0 <_ZN9Scheduler9addThreadEP13ThreadContext>
}
    80004f98:	00813083          	ld	ra,8(sp)
    80004f9c:	00013403          	ld	s0,0(sp)
    80004fa0:	01010113          	addi	sp,sp,16
    80004fa4:	00008067          	ret
    if (!blockedHead) blockedTail = nullptr;
    80004fa8:	0007b823          	sd	zero,16(a5)
    80004fac:	fddff06f          	j	80004f88 <_ZN10KSemaphore7unblockEv+0x28>
    80004fb0:	00008067          	ret

0000000080004fb4 <_ZN10KSemaphore6signalEv>:
    if (closed) return -1;
    80004fb4:	00454783          	lbu	a5,4(a0)
    80004fb8:	04079663          	bnez	a5,80005004 <_ZN10KSemaphore6signalEv+0x50>
    value++;
    80004fbc:	00052783          	lw	a5,0(a0)
    80004fc0:	0017879b          	addiw	a5,a5,1
    80004fc4:	0007871b          	sext.w	a4,a5
    80004fc8:	00f52023          	sw	a5,0(a0)
    if (value <= 0) {
    80004fcc:	00e05663          	blez	a4,80004fd8 <_ZN10KSemaphore6signalEv+0x24>
    return 0;
    80004fd0:	00000513          	li	a0,0
}
    80004fd4:	00008067          	ret
int KSemaphore::signal() {
    80004fd8:	ff010113          	addi	sp,sp,-16
    80004fdc:	00113423          	sd	ra,8(sp)
    80004fe0:	00813023          	sd	s0,0(sp)
    80004fe4:	01010413          	addi	s0,sp,16
        unblock();
    80004fe8:	00000097          	auipc	ra,0x0
    80004fec:	f78080e7          	jalr	-136(ra) # 80004f60 <_ZN10KSemaphore7unblockEv>
    return 0;
    80004ff0:	00000513          	li	a0,0
}
    80004ff4:	00813083          	ld	ra,8(sp)
    80004ff8:	00013403          	ld	s0,0(sp)
    80004ffc:	01010113          	addi	sp,sp,16
    80005000:	00008067          	ret
    if (closed) return -1;
    80005004:	fff00513          	li	a0,-1
    80005008:	00008067          	ret

000000008000500c <_ZN10KSemaphore7signalNEj>:
    if (closed) return -1;
    8000500c:	00454783          	lbu	a5,4(a0)
    80005010:	04079463          	bnez	a5,80005058 <_ZN10KSemaphore7signalNEj+0x4c>
int KSemaphore::signalN(unsigned n) {
    80005014:	fd010113          	addi	sp,sp,-48
    80005018:	02113423          	sd	ra,40(sp)
    8000501c:	02813023          	sd	s0,32(sp)
    80005020:	00913c23          	sd	s1,24(sp)
    80005024:	01213823          	sd	s2,16(sp)
    80005028:	01313423          	sd	s3,8(sp)
    8000502c:	03010413          	addi	s0,sp,48
    80005030:	00050913          	mv	s2,a0
    80005034:	00058993          	mv	s3,a1
    for (unsigned i = 0; i < n; i++) {
    80005038:	00000493          	li	s1,0
    8000503c:	0334f263          	bgeu	s1,s3,80005060 <_ZN10KSemaphore7signalNEj+0x54>
        int ret = signal();
    80005040:	00090513          	mv	a0,s2
    80005044:	00000097          	auipc	ra,0x0
    80005048:	f70080e7          	jalr	-144(ra) # 80004fb4 <_ZN10KSemaphore6signalEv>
        if (ret < 0) return ret;
    8000504c:	00054c63          	bltz	a0,80005064 <_ZN10KSemaphore7signalNEj+0x58>
    for (unsigned i = 0; i < n; i++) {
    80005050:	0014849b          	addiw	s1,s1,1
    80005054:	fe9ff06f          	j	8000503c <_ZN10KSemaphore7signalNEj+0x30>
    if (closed) return -1;
    80005058:	fff00513          	li	a0,-1
}
    8000505c:	00008067          	ret
    return 0;
    80005060:	00000513          	li	a0,0
}
    80005064:	02813083          	ld	ra,40(sp)
    80005068:	02013403          	ld	s0,32(sp)
    8000506c:	01813483          	ld	s1,24(sp)
    80005070:	01013903          	ld	s2,16(sp)
    80005074:	00813983          	ld	s3,8(sp)
    80005078:	03010113          	addi	sp,sp,48
    8000507c:	00008067          	ret

0000000080005080 <_ZN10KSemaphore10unblockAllEv>:

// Deblokira sve niti (koristi se pri close)
void KSemaphore::unblockAll() {
    80005080:	fe010113          	addi	sp,sp,-32
    80005084:	00113c23          	sd	ra,24(sp)
    80005088:	00813823          	sd	s0,16(sp)
    8000508c:	00913423          	sd	s1,8(sp)
    80005090:	02010413          	addi	s0,sp,32
    80005094:	00050493          	mv	s1,a0
    while (blockedHead) {
    80005098:	0084b783          	ld	a5,8(s1)
    8000509c:	00078a63          	beqz	a5,800050b0 <_ZN10KSemaphore10unblockAllEv+0x30>
        unblock();
    800050a0:	00048513          	mv	a0,s1
    800050a4:	00000097          	auipc	ra,0x0
    800050a8:	ebc080e7          	jalr	-324(ra) # 80004f60 <_ZN10KSemaphore7unblockEv>
    while (blockedHead) {
    800050ac:	fedff06f          	j	80005098 <_ZN10KSemaphore10unblockAllEv+0x18>
    }
}
    800050b0:	01813083          	ld	ra,24(sp)
    800050b4:	01013403          	ld	s0,16(sp)
    800050b8:	00813483          	ld	s1,8(sp)
    800050bc:	02010113          	addi	sp,sp,32
    800050c0:	00008067          	ret

00000000800050c4 <_ZN10KSemaphore5closeEv>:
int KSemaphore::close() {
    800050c4:	ff010113          	addi	sp,sp,-16
    800050c8:	00113423          	sd	ra,8(sp)
    800050cc:	00813023          	sd	s0,0(sp)
    800050d0:	01010413          	addi	s0,sp,16
    closed = true;
    800050d4:	00100793          	li	a5,1
    800050d8:	00f50223          	sb	a5,4(a0)
    unblockAll();
    800050dc:	00000097          	auipc	ra,0x0
    800050e0:	fa4080e7          	jalr	-92(ra) # 80005080 <_ZN10KSemaphore10unblockAllEv>
}
    800050e4:	00000513          	li	a0,0
    800050e8:	00813083          	ld	ra,8(sp)
    800050ec:	00013403          	ld	s0,0(sp)
    800050f0:	01010113          	addi	sp,sp,16
    800050f4:	00008067          	ret

00000000800050f8 <_ZN10KSemaphore7destroyEPS_>:
    if (!sem) return;
    800050f8:	04050663          	beqz	a0,80005144 <_ZN10KSemaphore7destroyEPS_+0x4c>
void KSemaphore::destroy(KSemaphore* sem) {
    800050fc:	fe010113          	addi	sp,sp,-32
    80005100:	00113c23          	sd	ra,24(sp)
    80005104:	00813823          	sd	s0,16(sp)
    80005108:	00913423          	sd	s1,8(sp)
    8000510c:	02010413          	addi	s0,sp,32
    80005110:	00050493          	mv	s1,a0
    sem->close();
    80005114:	00000097          	auipc	ra,0x0
    80005118:	fb0080e7          	jalr	-80(ra) # 800050c4 <_ZN10KSemaphore5closeEv>
    MemoryAllocator::getInstance().deallocate(sem);
    8000511c:	00001097          	auipc	ra,0x1
    80005120:	d44080e7          	jalr	-700(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    80005124:	00048593          	mv	a1,s1
    80005128:	00001097          	auipc	ra,0x1
    8000512c:	e38080e7          	jalr	-456(ra) # 80005f60 <_ZN15MemoryAllocator10deallocateEPv>
}
    80005130:	01813083          	ld	ra,24(sp)
    80005134:	01013403          	ld	s0,16(sp)
    80005138:	00813483          	ld	s1,8(sp)
    8000513c:	02010113          	addi	sp,sp,32
    80005140:	00008067          	ret
    80005144:	00008067          	ret

0000000080005148 <handleTrap>:
static const int A1 = 11;   // x11
static const int A2 = 12;   // x12
static const int A3 = 13;   // x13
static const int A4 = 14;   // x14

extern "C" uint64 handleTrap(uint64* frame) {
    80005148:	fd010113          	addi	sp,sp,-48
    8000514c:	02113423          	sd	ra,40(sp)
    80005150:	02813023          	sd	s0,32(sp)
    80005154:	00913c23          	sd	s1,24(sp)
    80005158:	01213823          	sd	s2,16(sp)
    8000515c:	01313423          	sd	s3,8(sp)
    80005160:	03010413          	addi	s0,sp,48
    80005164:	00050493          	mv	s1,a0

    uint64 scause;
    asm volatile("csrr %0, scause" : "=r"(scause));
    80005168:	14202773          	csrr	a4,scause
    if (scause == 0x08 || scause == 0x09) {
    8000516c:	ff870693          	addi	a3,a4,-8
    80005170:	00100793          	li	a5,1
    80005174:	04d7f263          	bgeu	a5,a3,800051b8 <handleTrap+0x70>
                KConsole::putc((char)a1);
                return (uint64)frame;
            }
        }
    }
    else if (scause == 0x8000000000000001UL) {
    80005178:	fff00793          	li	a5,-1
    8000517c:	03f79793          	slli	a5,a5,0x3f
    80005180:	00178793          	addi	a5,a5,1
    80005184:	26f70663          	beq	a4,a5,800053f0 <handleTrap+0x2a8>
            ThreadContext::dispatch();
        }

        return ThreadContext::running->getStackPointer();
    }
    else if (scause == 0x8000000000000009UL) {
    80005188:	fff00793          	li	a5,-1
    8000518c:	03f79793          	slli	a5,a5,0x3f
    80005190:	00978793          	addi	a5,a5,9
    80005194:	2af70a63          	beq	a4,a5,80005448 <handleTrap+0x300>
            KConsole::handleInterrupt();
        }
        plic_complete(irq);
    }

    return (uint64)frame;
    80005198:	00048513          	mv	a0,s1
}
    8000519c:	02813083          	ld	ra,40(sp)
    800051a0:	02013403          	ld	s0,32(sp)
    800051a4:	01813483          	ld	s1,24(sp)
    800051a8:	01013903          	ld	s2,16(sp)
    800051ac:	00813983          	ld	s3,8(sp)
    800051b0:	03010113          	addi	sp,sp,48
    800051b4:	00008067          	ret
        frame[SEPC] += 4;
    800051b8:	00053783          	ld	a5,0(a0)
    800051bc:	00478793          	addi	a5,a5,4
    800051c0:	00f53023          	sd	a5,0(a0)
        uint64 code = frame[A0];
    800051c4:	05053783          	ld	a5,80(a0)
        uint64 a1 = frame[A1];
    800051c8:	05853903          	ld	s2,88(a0)
        uint64 a2 = frame[A2];
    800051cc:	06053503          	ld	a0,96(a0)
        uint64 a3 = frame[A3];
    800051d0:	0684b583          	ld	a1,104(s1)
        uint64 a4 = frame[A4];
    800051d4:	0704b603          	ld	a2,112(s1)
        switch (code) {
    800051d8:	04200713          	li	a4,66
    800051dc:	faf76ee3          	bltu	a4,a5,80005198 <handleTrap+0x50>
    800051e0:	00279793          	slli	a5,a5,0x2
    800051e4:	00004717          	auipc	a4,0x4
    800051e8:	44870713          	addi	a4,a4,1096 # 8000962c <_ZTV12ConsumerSync+0x34>
    800051ec:	00e787b3          	add	a5,a5,a4
    800051f0:	0007a783          	lw	a5,0(a5)
    800051f4:	00e787b3          	add	a5,a5,a4
    800051f8:	00078067          	jr	a5
                frame[A0] = (uint64)MemoryAllocator::getInstance().allocate(a1 * MEM_BLOCK_SIZE);
    800051fc:	00001097          	auipc	ra,0x1
    80005200:	c64080e7          	jalr	-924(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    80005204:	00691593          	slli	a1,s2,0x6
    80005208:	00001097          	auipc	ra,0x1
    8000520c:	cb4080e7          	jalr	-844(ra) # 80005ebc <_ZN15MemoryAllocator8allocateEm>
    80005210:	04a4b823          	sd	a0,80(s1)
                return (uint64)frame;
    80005214:	00048513          	mv	a0,s1
    80005218:	f85ff06f          	j	8000519c <handleTrap+0x54>
                frame[A0] = (uint64)MemoryAllocator::getInstance().deallocate((void*)a1);
    8000521c:	00001097          	auipc	ra,0x1
    80005220:	c44080e7          	jalr	-956(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    80005224:	00090593          	mv	a1,s2
    80005228:	00001097          	auipc	ra,0x1
    8000522c:	d38080e7          	jalr	-712(ra) # 80005f60 <_ZN15MemoryAllocator10deallocateEPv>
    80005230:	04a4b823          	sd	a0,80(s1)
                return (uint64)frame;
    80005234:	00048513          	mv	a0,s1
    80005238:	f65ff06f          	j	8000519c <handleTrap+0x54>
                ThreadContext* tcb = ThreadContext::createThread(
    8000523c:	00000097          	auipc	ra,0x0
    80005240:	768080e7          	jalr	1896(ra) # 800059a4 <_ZN13ThreadContext12createThreadEPFvPvES0_S0_>
                if (tcb) {
    80005244:	00050a63          	beqz	a0,80005258 <handleTrap+0x110>
                    *(thread_t*)a1 = tcb;
    80005248:	00a93023          	sd	a0,0(s2)
                    frame[A0] = 0;
    8000524c:	0404b823          	sd	zero,80(s1)
                return (uint64)frame;
    80005250:	00048513          	mv	a0,s1
    80005254:	f49ff06f          	j	8000519c <handleTrap+0x54>
                    frame[A0] = (uint64)-1;
    80005258:	fff00793          	li	a5,-1
    8000525c:	04f4b823          	sd	a5,80(s1)
    80005260:	ff1ff06f          	j	80005250 <handleTrap+0x108>
                ThreadContext::exit();
    80005264:	00001097          	auipc	ra,0x1
    80005268:	a00080e7          	jalr	-1536(ra) # 80005c64 <_ZN13ThreadContext4exitEv>
                return ThreadContext::running->getStackPointer();
    8000526c:	00006797          	auipc	a5,0x6
    80005270:	53c7b783          	ld	a5,1340(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>
    uint64 getStackPointer() const { return stackPointer; }
    80005274:	0007b503          	ld	a0,0(a5)
    80005278:	f25ff06f          	j	8000519c <handleTrap+0x54>
                ThreadContext::running->setStackPointer((uint64)frame);
    8000527c:	00006917          	auipc	s2,0x6
    80005280:	52c90913          	addi	s2,s2,1324 # 8000b7a8 <_ZN13ThreadContext7runningE>
    80005284:	00093783          	ld	a5,0(s2)
    void setStackPointer(uint64 sp) { stackPointer = sp; }
    80005288:	0097b023          	sd	s1,0(a5)
                ThreadContext::dispatch();
    8000528c:	00001097          	auipc	ra,0x1
    80005290:	944080e7          	jalr	-1724(ra) # 80005bd0 <_ZN13ThreadContext8dispatchEv>
                return ThreadContext::running->getStackPointer();
    80005294:	00093783          	ld	a5,0(s2)
    uint64 getStackPointer() const { return stackPointer; }
    80005298:	0007b503          	ld	a0,0(a5)
    8000529c:	f01ff06f          	j	8000519c <handleTrap+0x54>
                KSemaphore* sem = KSemaphore::create((unsigned)a2);
    800052a0:	0005051b          	sext.w	a0,a0
    800052a4:	00000097          	auipc	ra,0x0
    800052a8:	b2c080e7          	jalr	-1236(ra) # 80004dd0 <_ZN10KSemaphore6createEj>
                if (sem) {
    800052ac:	00050a63          	beqz	a0,800052c0 <handleTrap+0x178>
                    *(sem_t*)a1 = sem;
    800052b0:	00a93023          	sd	a0,0(s2)
                    frame[A0] = 0;
    800052b4:	0404b823          	sd	zero,80(s1)
                return (uint64)frame;
    800052b8:	00048513          	mv	a0,s1
    800052bc:	ee1ff06f          	j	8000519c <handleTrap+0x54>
                    frame[A0] = (uint64)-1;
    800052c0:	fff00793          	li	a5,-1
    800052c4:	04f4b823          	sd	a5,80(s1)
    800052c8:	ff1ff06f          	j	800052b8 <handleTrap+0x170>
                ThreadContext::running->setStackPointer((uint64)frame);
    800052cc:	00006997          	auipc	s3,0x6
    800052d0:	4dc98993          	addi	s3,s3,1244 # 8000b7a8 <_ZN13ThreadContext7runningE>
    800052d4:	0009b783          	ld	a5,0(s3)
    void setStackPointer(uint64 sp) { stackPointer = sp; }
    800052d8:	0097b023          	sd	s1,0(a5)
                sem->close();
    800052dc:	00090513          	mv	a0,s2
    800052e0:	00000097          	auipc	ra,0x0
    800052e4:	de4080e7          	jalr	-540(ra) # 800050c4 <_ZN10KSemaphore5closeEv>
                KSemaphore::destroy(sem);
    800052e8:	00090513          	mv	a0,s2
    800052ec:	00000097          	auipc	ra,0x0
    800052f0:	e0c080e7          	jalr	-500(ra) # 800050f8 <_ZN10KSemaphore7destroyEPS_>
                frame = (uint64*)ThreadContext::running->getStackPointer();
    800052f4:	0009b783          	ld	a5,0(s3)
    uint64 getStackPointer() const { return stackPointer; }
    800052f8:	0007b503          	ld	a0,0(a5)
                frame[A0] = 0;
    800052fc:	04053823          	sd	zero,80(a0)
                return (uint64)frame;
    80005300:	e9dff06f          	j	8000519c <handleTrap+0x54>
                ThreadContext::running->setStackPointer((uint64)frame);
    80005304:	00006997          	auipc	s3,0x6
    80005308:	4a498993          	addi	s3,s3,1188 # 8000b7a8 <_ZN13ThreadContext7runningE>
    8000530c:	0009b783          	ld	a5,0(s3)
    void setStackPointer(uint64 sp) { stackPointer = sp; }
    80005310:	0097b023          	sd	s1,0(a5)
                int ret = sem->wait();
    80005314:	00090513          	mv	a0,s2
    80005318:	00000097          	auipc	ra,0x0
    8000531c:	b64080e7          	jalr	-1180(ra) # 80004e7c <_ZN10KSemaphore4waitEv>
    80005320:	00050793          	mv	a5,a0
                frame = (uint64*)ThreadContext::running->getStackPointer();
    80005324:	0009b703          	ld	a4,0(s3)
    uint64 getStackPointer() const { return stackPointer; }
    80005328:	00073503          	ld	a0,0(a4)
                frame[A0] = (uint64)ret;
    8000532c:	04f53823          	sd	a5,80(a0)
                return (uint64)frame;
    80005330:	e6dff06f          	j	8000519c <handleTrap+0x54>
                frame[A0] = (uint64)sem->signal();
    80005334:	00090513          	mv	a0,s2
    80005338:	00000097          	auipc	ra,0x0
    8000533c:	c7c080e7          	jalr	-900(ra) # 80004fb4 <_ZN10KSemaphore6signalEv>
    80005340:	04a4b823          	sd	a0,80(s1)
                return (uint64)frame;
    80005344:	00048513          	mv	a0,s1
    80005348:	e55ff06f          	j	8000519c <handleTrap+0x54>
                ThreadContext::running->setStackPointer((uint64)frame);
    8000534c:	00006997          	auipc	s3,0x6
    80005350:	45c98993          	addi	s3,s3,1116 # 8000b7a8 <_ZN13ThreadContext7runningE>
    80005354:	0009b783          	ld	a5,0(s3)
    void setStackPointer(uint64 sp) { stackPointer = sp; }
    80005358:	0097b023          	sd	s1,0(a5)
                int ret = sem->waitN((unsigned)a2);
    8000535c:	0005059b          	sext.w	a1,a0
    80005360:	00090513          	mv	a0,s2
    80005364:	00000097          	auipc	ra,0x0
    80005368:	b88080e7          	jalr	-1144(ra) # 80004eec <_ZN10KSemaphore5waitNEj>
    8000536c:	00050793          	mv	a5,a0
                frame = (uint64*)ThreadContext::running->getStackPointer();
    80005370:	0009b703          	ld	a4,0(s3)
    uint64 getStackPointer() const { return stackPointer; }
    80005374:	00073503          	ld	a0,0(a4)
                frame[A0] = (uint64)ret;
    80005378:	04f53823          	sd	a5,80(a0)
                return (uint64)frame;
    8000537c:	e21ff06f          	j	8000519c <handleTrap+0x54>
                frame[A0] = (uint64)sem->signalN((unsigned)a2);
    80005380:	0005059b          	sext.w	a1,a0
    80005384:	00090513          	mv	a0,s2
    80005388:	00000097          	auipc	ra,0x0
    8000538c:	c84080e7          	jalr	-892(ra) # 8000500c <_ZN10KSemaphore7signalNEj>
    80005390:	04a4b823          	sd	a0,80(s1)
                return (uint64)frame;
    80005394:	00048513          	mv	a0,s1
    80005398:	e05ff06f          	j	8000519c <handleTrap+0x54>
                ThreadContext::running->setStackPointer((uint64)frame);
    8000539c:	00006997          	auipc	s3,0x6
    800053a0:	40c98993          	addi	s3,s3,1036 # 8000b7a8 <_ZN13ThreadContext7runningE>
    800053a4:	0009b783          	ld	a5,0(s3)
    void setStackPointer(uint64 sp) { stackPointer = sp; }
    800053a8:	0097b023          	sd	s1,0(a5)
                ThreadContext::putToSleep((time_t)a1);
    800053ac:	00090513          	mv	a0,s2
    800053b0:	00001097          	auipc	ra,0x1
    800053b4:	94c080e7          	jalr	-1716(ra) # 80005cfc <_ZN13ThreadContext10putToSleepEm>
                frame = (uint64*)ThreadContext::running->getStackPointer();
    800053b8:	0009b783          	ld	a5,0(s3)
    uint64 getStackPointer() const { return stackPointer; }
    800053bc:	0007b503          	ld	a0,0(a5)
                frame[A0] = 0;
    800053c0:	04053823          	sd	zero,80(a0)
                return (uint64)frame;
    800053c4:	dd9ff06f          	j	8000519c <handleTrap+0x54>
                frame[A0] = (uint64)KConsole::getc();
    800053c8:	00000097          	auipc	ra,0x0
    800053cc:	898080e7          	jalr	-1896(ra) # 80004c60 <_ZN8KConsole4getcEv>
    800053d0:	04a4b823          	sd	a0,80(s1)
                return (uint64)frame;
    800053d4:	00048513          	mv	a0,s1
    800053d8:	dc5ff06f          	j	8000519c <handleTrap+0x54>
                KConsole::putc((char)a1);
    800053dc:	0ff97513          	andi	a0,s2,255
    800053e0:	fffff097          	auipc	ra,0xfffff
    800053e4:	7f8080e7          	jalr	2040(ra) # 80004bd8 <_ZN8KConsole4putcEc>
                return (uint64)frame;
    800053e8:	00048513          	mv	a0,s1
    800053ec:	db1ff06f          	j	8000519c <handleTrap+0x54>
        asm volatile("csrc sip, 0x02");
    800053f0:	14417073          	csrci	sip,2
        ThreadContext::running->setStackPointer((uint64)frame);
    800053f4:	00006797          	auipc	a5,0x6
    800053f8:	3b47b783          	ld	a5,948(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>
    void setStackPointer(uint64 sp) { stackPointer = sp; }
    800053fc:	00a7b023          	sd	a0,0(a5)
        ThreadContext::tickSleeping();
    80005400:	00001097          	auipc	ra,0x1
    80005404:	99c080e7          	jalr	-1636(ra) # 80005d9c <_ZN13ThreadContext12tickSleepingEv>
        if (ThreadContext::timeSliceRemaining > 0)
    80005408:	00006797          	auipc	a5,0x6
    8000540c:	3907b783          	ld	a5,912(a5) # 8000b798 <_ZN13ThreadContext18timeSliceRemainingE>
    80005410:	00078863          	beqz	a5,80005420 <handleTrap+0x2d8>
            ThreadContext::timeSliceRemaining--;
    80005414:	fff78793          	addi	a5,a5,-1
    80005418:	00006717          	auipc	a4,0x6
    8000541c:	38f73023          	sd	a5,896(a4) # 8000b798 <_ZN13ThreadContext18timeSliceRemainingE>
        if (ThreadContext::timeSliceRemaining == 0) {
    80005420:	00006797          	auipc	a5,0x6
    80005424:	3787b783          	ld	a5,888(a5) # 8000b798 <_ZN13ThreadContext18timeSliceRemainingE>
    80005428:	00078a63          	beqz	a5,8000543c <handleTrap+0x2f4>
        return ThreadContext::running->getStackPointer();
    8000542c:	00006797          	auipc	a5,0x6
    80005430:	37c7b783          	ld	a5,892(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>
    uint64 getStackPointer() const { return stackPointer; }
    80005434:	0007b503          	ld	a0,0(a5)
    80005438:	d65ff06f          	j	8000519c <handleTrap+0x54>
            ThreadContext::dispatch();
    8000543c:	00000097          	auipc	ra,0x0
    80005440:	794080e7          	jalr	1940(ra) # 80005bd0 <_ZN13ThreadContext8dispatchEv>
    80005444:	fe9ff06f          	j	8000542c <handleTrap+0x2e4>
        uint64 irq = plic_claim();
    80005448:	00001097          	auipc	ra,0x1
    8000544c:	4fc080e7          	jalr	1276(ra) # 80006944 <plic_claim>
    80005450:	00050913          	mv	s2,a0
        if (irq == 0x0a) {
    80005454:	00a00793          	li	a5,10
    80005458:	00f50a63          	beq	a0,a5,8000546c <handleTrap+0x324>
        plic_complete(irq);
    8000545c:	00090513          	mv	a0,s2
    80005460:	00001097          	auipc	ra,0x1
    80005464:	51c080e7          	jalr	1308(ra) # 8000697c <plic_complete>
    80005468:	d31ff06f          	j	80005198 <handleTrap+0x50>
            KConsole::handleInterrupt();
    8000546c:	00000097          	auipc	ra,0x0
    80005470:	858080e7          	jalr	-1960(ra) # 80004cc4 <_ZN8KConsole15handleInterruptEv>
    80005474:	fe9ff06f          	j	8000545c <handleTrap+0x314>

0000000080005478 <_ZN6ThreadD1Ev>:

Thread::Thread(void (*body)(void*), void* arg) : myHandle(nullptr), body(body), arg(arg) {}

Thread::Thread() : myHandle(nullptr), body(nullptr), arg(nullptr) {}

Thread::~Thread() {}
    80005478:	ff010113          	addi	sp,sp,-16
    8000547c:	00813423          	sd	s0,8(sp)
    80005480:	01010413          	addi	s0,sp,16
    80005484:	00813403          	ld	s0,8(sp)
    80005488:	01010113          	addi	sp,sp,16
    8000548c:	00008067          	ret

0000000080005490 <_ZN6Thread10runWrapperEPv>:
void Thread::runWrapper(void* arg) {
    80005490:	ff010113          	addi	sp,sp,-16
    80005494:	00113423          	sd	ra,8(sp)
    80005498:	00813023          	sd	s0,0(sp)
    8000549c:	01010413          	addi	s0,sp,16
    t->run();
    800054a0:	00053783          	ld	a5,0(a0)
    800054a4:	0107b783          	ld	a5,16(a5)
    800054a8:	000780e7          	jalr	a5
    thread_exit();
    800054ac:	fffff097          	auipc	ra,0xfffff
    800054b0:	444080e7          	jalr	1092(ra) # 800048f0 <_Z11thread_exitv>
}
    800054b4:	00813083          	ld	ra,8(sp)
    800054b8:	00013403          	ld	s0,0(sp)
    800054bc:	01010113          	addi	sp,sp,16
    800054c0:	00008067          	ret

00000000800054c4 <_ZN14PeriodicThread12periodicBodyEPv>:

int Semaphore::signal() {
    return sem_signal(myHandle);
}

void PeriodicThread::periodicBody(void* arg) {
    800054c4:	fe010113          	addi	sp,sp,-32
    800054c8:	00113c23          	sd	ra,24(sp)
    800054cc:	00813823          	sd	s0,16(sp)
    800054d0:	00913423          	sd	s1,8(sp)
    800054d4:	02010413          	addi	s0,sp,32
    800054d8:	00050493          	mv	s1,a0
    PeriodicThread* pt = (PeriodicThread*)arg;
    while (pt->period > 0) {
    800054dc:	0204b783          	ld	a5,32(s1)
    800054e0:	02078263          	beqz	a5,80005504 <_ZN14PeriodicThread12periodicBodyEPv+0x40>
        pt->periodicActivation();
    800054e4:	0004b783          	ld	a5,0(s1)
    800054e8:	0187b783          	ld	a5,24(a5)
    800054ec:	00048513          	mv	a0,s1
    800054f0:	000780e7          	jalr	a5
        time_sleep(pt->period);
    800054f4:	0204b503          	ld	a0,32(s1)
    800054f8:	fffff097          	auipc	ra,0xfffff
    800054fc:	55c080e7          	jalr	1372(ra) # 80004a54 <_Z10time_sleepm>
    while (pt->period > 0) {
    80005500:	fddff06f          	j	800054dc <_ZN14PeriodicThread12periodicBodyEPv+0x18>
    }
}
    80005504:	01813083          	ld	ra,24(sp)
    80005508:	01013403          	ld	s0,16(sp)
    8000550c:	00813483          	ld	s1,8(sp)
    80005510:	02010113          	addi	sp,sp,32
    80005514:	00008067          	ret

0000000080005518 <_ZN9SemaphoreD1Ev>:
Semaphore::~Semaphore() {
    80005518:	ff010113          	addi	sp,sp,-16
    8000551c:	00113423          	sd	ra,8(sp)
    80005520:	00813023          	sd	s0,0(sp)
    80005524:	01010413          	addi	s0,sp,16
    80005528:	00004797          	auipc	a5,0x4
    8000552c:	27878793          	addi	a5,a5,632 # 800097a0 <_ZTV9Semaphore+0x10>
    80005530:	00f53023          	sd	a5,0(a0)
    sem_close(myHandle);
    80005534:	00853503          	ld	a0,8(a0)
    80005538:	fffff097          	auipc	ra,0xfffff
    8000553c:	434080e7          	jalr	1076(ra) # 8000496c <_Z9sem_closeP10KSemaphore>
}
    80005540:	00813083          	ld	ra,8(sp)
    80005544:	00013403          	ld	s0,0(sp)
    80005548:	01010113          	addi	sp,sp,16
    8000554c:	00008067          	ret

0000000080005550 <_Znwm>:
void* operator new(size_t size) {
    80005550:	ff010113          	addi	sp,sp,-16
    80005554:	00113423          	sd	ra,8(sp)
    80005558:	00813023          	sd	s0,0(sp)
    8000555c:	01010413          	addi	s0,sp,16
    return mem_alloc(size);
    80005560:	fffff097          	auipc	ra,0xfffff
    80005564:	2c0080e7          	jalr	704(ra) # 80004820 <_Z9mem_allocm>
}
    80005568:	00813083          	ld	ra,8(sp)
    8000556c:	00013403          	ld	s0,0(sp)
    80005570:	01010113          	addi	sp,sp,16
    80005574:	00008067          	ret

0000000080005578 <_ZdlPv>:
void operator delete(void* ptr) {
    80005578:	ff010113          	addi	sp,sp,-16
    8000557c:	00113423          	sd	ra,8(sp)
    80005580:	00813023          	sd	s0,0(sp)
    80005584:	01010413          	addi	s0,sp,16
    mem_free(ptr);
    80005588:	fffff097          	auipc	ra,0xfffff
    8000558c:	2c0080e7          	jalr	704(ra) # 80004848 <_Z8mem_freePv>
}
    80005590:	00813083          	ld	ra,8(sp)
    80005594:	00013403          	ld	s0,0(sp)
    80005598:	01010113          	addi	sp,sp,16
    8000559c:	00008067          	ret

00000000800055a0 <_ZN6ThreadD0Ev>:
Thread::~Thread() {}
    800055a0:	ff010113          	addi	sp,sp,-16
    800055a4:	00113423          	sd	ra,8(sp)
    800055a8:	00813023          	sd	s0,0(sp)
    800055ac:	01010413          	addi	s0,sp,16
    800055b0:	00000097          	auipc	ra,0x0
    800055b4:	fc8080e7          	jalr	-56(ra) # 80005578 <_ZdlPv>
    800055b8:	00813083          	ld	ra,8(sp)
    800055bc:	00013403          	ld	s0,0(sp)
    800055c0:	01010113          	addi	sp,sp,16
    800055c4:	00008067          	ret

00000000800055c8 <_ZN9SemaphoreD0Ev>:
Semaphore::~Semaphore() {
    800055c8:	fe010113          	addi	sp,sp,-32
    800055cc:	00113c23          	sd	ra,24(sp)
    800055d0:	00813823          	sd	s0,16(sp)
    800055d4:	00913423          	sd	s1,8(sp)
    800055d8:	02010413          	addi	s0,sp,32
    800055dc:	00050493          	mv	s1,a0
}
    800055e0:	00000097          	auipc	ra,0x0
    800055e4:	f38080e7          	jalr	-200(ra) # 80005518 <_ZN9SemaphoreD1Ev>
    800055e8:	00048513          	mv	a0,s1
    800055ec:	00000097          	auipc	ra,0x0
    800055f0:	f8c080e7          	jalr	-116(ra) # 80005578 <_ZdlPv>
    800055f4:	01813083          	ld	ra,24(sp)
    800055f8:	01013403          	ld	s0,16(sp)
    800055fc:	00813483          	ld	s1,8(sp)
    80005600:	02010113          	addi	sp,sp,32
    80005604:	00008067          	ret

0000000080005608 <_ZN6ThreadC1EPFvPvES0_>:
Thread::Thread(void (*body)(void*), void* arg) : myHandle(nullptr), body(body), arg(arg) {}
    80005608:	ff010113          	addi	sp,sp,-16
    8000560c:	00813423          	sd	s0,8(sp)
    80005610:	01010413          	addi	s0,sp,16
    80005614:	00004797          	auipc	a5,0x4
    80005618:	16478793          	addi	a5,a5,356 # 80009778 <_ZTV6Thread+0x10>
    8000561c:	00f53023          	sd	a5,0(a0)
    80005620:	00053423          	sd	zero,8(a0)
    80005624:	00b53823          	sd	a1,16(a0)
    80005628:	00c53c23          	sd	a2,24(a0)
    8000562c:	00813403          	ld	s0,8(sp)
    80005630:	01010113          	addi	sp,sp,16
    80005634:	00008067          	ret

0000000080005638 <_ZN6ThreadC1Ev>:
Thread::Thread() : myHandle(nullptr), body(nullptr), arg(nullptr) {}
    80005638:	ff010113          	addi	sp,sp,-16
    8000563c:	00813423          	sd	s0,8(sp)
    80005640:	01010413          	addi	s0,sp,16
    80005644:	00004797          	auipc	a5,0x4
    80005648:	13478793          	addi	a5,a5,308 # 80009778 <_ZTV6Thread+0x10>
    8000564c:	00f53023          	sd	a5,0(a0)
    80005650:	00053423          	sd	zero,8(a0)
    80005654:	00053823          	sd	zero,16(a0)
    80005658:	00053c23          	sd	zero,24(a0)
    8000565c:	00813403          	ld	s0,8(sp)
    80005660:	01010113          	addi	sp,sp,16
    80005664:	00008067          	ret

0000000080005668 <_ZN6Thread5startEv>:
int Thread::start() {
    80005668:	ff010113          	addi	sp,sp,-16
    8000566c:	00113423          	sd	ra,8(sp)
    80005670:	00813023          	sd	s0,0(sp)
    80005674:	01010413          	addi	s0,sp,16
    if (body) {
    80005678:	01053583          	ld	a1,16(a0)
    8000567c:	02058263          	beqz	a1,800056a0 <_ZN6Thread5startEv+0x38>
        return thread_create(&myHandle, body, arg);
    80005680:	01853603          	ld	a2,24(a0)
    80005684:	00850513          	addi	a0,a0,8
    80005688:	fffff097          	auipc	ra,0xfffff
    8000568c:	1e8080e7          	jalr	488(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
}
    80005690:	00813083          	ld	ra,8(sp)
    80005694:	00013403          	ld	s0,0(sp)
    80005698:	01010113          	addi	sp,sp,16
    8000569c:	00008067          	ret
        return thread_create(&myHandle, &Thread::runWrapper, this);
    800056a0:	00050613          	mv	a2,a0
    800056a4:	00000597          	auipc	a1,0x0
    800056a8:	dec58593          	addi	a1,a1,-532 # 80005490 <_ZN6Thread10runWrapperEPv>
    800056ac:	00850513          	addi	a0,a0,8
    800056b0:	fffff097          	auipc	ra,0xfffff
    800056b4:	1c0080e7          	jalr	448(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    800056b8:	fd9ff06f          	j	80005690 <_ZN6Thread5startEv+0x28>

00000000800056bc <_ZN6Thread8dispatchEv>:
void Thread::dispatch() {
    800056bc:	ff010113          	addi	sp,sp,-16
    800056c0:	00113423          	sd	ra,8(sp)
    800056c4:	00813023          	sd	s0,0(sp)
    800056c8:	01010413          	addi	s0,sp,16
    thread_dispatch();
    800056cc:	fffff097          	auipc	ra,0xfffff
    800056d0:	248080e7          	jalr	584(ra) # 80004914 <_Z15thread_dispatchv>
}
    800056d4:	00813083          	ld	ra,8(sp)
    800056d8:	00013403          	ld	s0,0(sp)
    800056dc:	01010113          	addi	sp,sp,16
    800056e0:	00008067          	ret

00000000800056e4 <_ZN6Thread5sleepEm>:
int Thread::sleep(time_t t) {
    800056e4:	ff010113          	addi	sp,sp,-16
    800056e8:	00113423          	sd	ra,8(sp)
    800056ec:	00813023          	sd	s0,0(sp)
    800056f0:	01010413          	addi	s0,sp,16
    return time_sleep(t);
    800056f4:	fffff097          	auipc	ra,0xfffff
    800056f8:	360080e7          	jalr	864(ra) # 80004a54 <_Z10time_sleepm>
}
    800056fc:	00813083          	ld	ra,8(sp)
    80005700:	00013403          	ld	s0,0(sp)
    80005704:	01010113          	addi	sp,sp,16
    80005708:	00008067          	ret

000000008000570c <_ZN9SemaphoreC1Ej>:
Semaphore::Semaphore(unsigned init) : myHandle(nullptr) {
    8000570c:	ff010113          	addi	sp,sp,-16
    80005710:	00113423          	sd	ra,8(sp)
    80005714:	00813023          	sd	s0,0(sp)
    80005718:	01010413          	addi	s0,sp,16
    8000571c:	00004797          	auipc	a5,0x4
    80005720:	08478793          	addi	a5,a5,132 # 800097a0 <_ZTV9Semaphore+0x10>
    80005724:	00f53023          	sd	a5,0(a0)
    80005728:	00053423          	sd	zero,8(a0)
    sem_open(&myHandle, init);
    8000572c:	00850513          	addi	a0,a0,8
    80005730:	fffff097          	auipc	ra,0xfffff
    80005734:	204080e7          	jalr	516(ra) # 80004934 <_Z8sem_openPP10KSemaphorej>
}
    80005738:	00813083          	ld	ra,8(sp)
    8000573c:	00013403          	ld	s0,0(sp)
    80005740:	01010113          	addi	sp,sp,16
    80005744:	00008067          	ret

0000000080005748 <_ZN9Semaphore4waitEv>:
int Semaphore::wait() {
    80005748:	ff010113          	addi	sp,sp,-16
    8000574c:	00113423          	sd	ra,8(sp)
    80005750:	00813023          	sd	s0,0(sp)
    80005754:	01010413          	addi	s0,sp,16
    return sem_wait(myHandle);
    80005758:	00853503          	ld	a0,8(a0)
    8000575c:	fffff097          	auipc	ra,0xfffff
    80005760:	238080e7          	jalr	568(ra) # 80004994 <_Z8sem_waitP10KSemaphore>
}
    80005764:	00813083          	ld	ra,8(sp)
    80005768:	00013403          	ld	s0,0(sp)
    8000576c:	01010113          	addi	sp,sp,16
    80005770:	00008067          	ret

0000000080005774 <_ZN9Semaphore6signalEv>:
int Semaphore::signal() {
    80005774:	ff010113          	addi	sp,sp,-16
    80005778:	00113423          	sd	ra,8(sp)
    8000577c:	00813023          	sd	s0,0(sp)
    80005780:	01010413          	addi	s0,sp,16
    return sem_signal(myHandle);
    80005784:	00853503          	ld	a0,8(a0)
    80005788:	fffff097          	auipc	ra,0xfffff
    8000578c:	234080e7          	jalr	564(ra) # 800049bc <_Z10sem_signalP10KSemaphore>
}
    80005790:	00813083          	ld	ra,8(sp)
    80005794:	00013403          	ld	s0,0(sp)
    80005798:	01010113          	addi	sp,sp,16
    8000579c:	00008067          	ret

00000000800057a0 <_ZN14PeriodicThreadC1Em>:

PeriodicThread::PeriodicThread(time_t period)
    800057a0:	fe010113          	addi	sp,sp,-32
    800057a4:	00113c23          	sd	ra,24(sp)
    800057a8:	00813823          	sd	s0,16(sp)
    800057ac:	00913423          	sd	s1,8(sp)
    800057b0:	01213023          	sd	s2,0(sp)
    800057b4:	02010413          	addi	s0,sp,32
    800057b8:	00050493          	mv	s1,a0
    800057bc:	00058913          	mv	s2,a1
    : Thread(periodicBody, this), period(period) {}
    800057c0:	00050613          	mv	a2,a0
    800057c4:	00000597          	auipc	a1,0x0
    800057c8:	d0058593          	addi	a1,a1,-768 # 800054c4 <_ZN14PeriodicThread12periodicBodyEPv>
    800057cc:	00000097          	auipc	ra,0x0
    800057d0:	e3c080e7          	jalr	-452(ra) # 80005608 <_ZN6ThreadC1EPFvPvES0_>
    800057d4:	00004797          	auipc	a5,0x4
    800057d8:	f7478793          	addi	a5,a5,-140 # 80009748 <_ZTV14PeriodicThread+0x10>
    800057dc:	00f4b023          	sd	a5,0(s1)
    800057e0:	0324b023          	sd	s2,32(s1)
    800057e4:	01813083          	ld	ra,24(sp)
    800057e8:	01013403          	ld	s0,16(sp)
    800057ec:	00813483          	ld	s1,8(sp)
    800057f0:	00013903          	ld	s2,0(sp)
    800057f4:	02010113          	addi	sp,sp,32
    800057f8:	00008067          	ret

00000000800057fc <_ZN14PeriodicThread9terminateEv>:

void PeriodicThread::terminate() {
    800057fc:	ff010113          	addi	sp,sp,-16
    80005800:	00813423          	sd	s0,8(sp)
    80005804:	01010413          	addi	s0,sp,16
    period = 0;
    80005808:	02053023          	sd	zero,32(a0)
}
    8000580c:	00813403          	ld	s0,8(sp)
    80005810:	01010113          	addi	sp,sp,16
    80005814:	00008067          	ret

0000000080005818 <_ZN7Console4getcEv>:

char Console::getc() {
    80005818:	ff010113          	addi	sp,sp,-16
    8000581c:	00113423          	sd	ra,8(sp)
    80005820:	00813023          	sd	s0,0(sp)
    80005824:	01010413          	addi	s0,sp,16
    return ::getc();
    80005828:	fffff097          	auipc	ra,0xfffff
    8000582c:	254080e7          	jalr	596(ra) # 80004a7c <_Z4getcv>
}
    80005830:	00813083          	ld	ra,8(sp)
    80005834:	00013403          	ld	s0,0(sp)
    80005838:	01010113          	addi	sp,sp,16
    8000583c:	00008067          	ret

0000000080005840 <_ZN7Console4putcEc>:

void Console::putc(char c) {
    80005840:	ff010113          	addi	sp,sp,-16
    80005844:	00113423          	sd	ra,8(sp)
    80005848:	00813023          	sd	s0,0(sp)
    8000584c:	01010413          	addi	s0,sp,16
    ::putc(c);
    80005850:	fffff097          	auipc	ra,0xfffff
    80005854:	268080e7          	jalr	616(ra) # 80004ab8 <_Z4putcc>
}
    80005858:	00813083          	ld	ra,8(sp)
    8000585c:	00013403          	ld	s0,0(sp)
    80005860:	01010113          	addi	sp,sp,16
    80005864:	00008067          	ret

0000000080005868 <_ZN6Thread3runEv>:
    int start ();
    static void dispatch ();
    static int sleep (time_t);
protected:
    Thread ();
    virtual void run () {}
    80005868:	ff010113          	addi	sp,sp,-16
    8000586c:	00813423          	sd	s0,8(sp)
    80005870:	01010413          	addi	s0,sp,16
    80005874:	00813403          	ld	s0,8(sp)
    80005878:	01010113          	addi	sp,sp,16
    8000587c:	00008067          	ret

0000000080005880 <_ZN14PeriodicThread18periodicActivationEv>:
class PeriodicThread : public Thread {
public:
    void terminate ();
protected:
    PeriodicThread (time_t period);
    virtual void periodicActivation () {}
    80005880:	ff010113          	addi	sp,sp,-16
    80005884:	00813423          	sd	s0,8(sp)
    80005888:	01010413          	addi	s0,sp,16
    8000588c:	00813403          	ld	s0,8(sp)
    80005890:	01010113          	addi	sp,sp,16
    80005894:	00008067          	ret

0000000080005898 <_ZN14PeriodicThreadD1Ev>:
class PeriodicThread : public Thread {
    80005898:	ff010113          	addi	sp,sp,-16
    8000589c:	00813423          	sd	s0,8(sp)
    800058a0:	01010413          	addi	s0,sp,16
    800058a4:	00004797          	auipc	a5,0x4
    800058a8:	ea478793          	addi	a5,a5,-348 # 80009748 <_ZTV14PeriodicThread+0x10>
    800058ac:	00f53023          	sd	a5,0(a0)
    800058b0:	00813403          	ld	s0,8(sp)
    800058b4:	01010113          	addi	sp,sp,16
    800058b8:	00008067          	ret

00000000800058bc <_ZN14PeriodicThreadD0Ev>:
    800058bc:	ff010113          	addi	sp,sp,-16
    800058c0:	00113423          	sd	ra,8(sp)
    800058c4:	00813023          	sd	s0,0(sp)
    800058c8:	01010413          	addi	s0,sp,16
    800058cc:	00004797          	auipc	a5,0x4
    800058d0:	e7c78793          	addi	a5,a5,-388 # 80009748 <_ZTV14PeriodicThread+0x10>
    800058d4:	00f53023          	sd	a5,0(a0)
    800058d8:	00000097          	auipc	ra,0x0
    800058dc:	ca0080e7          	jalr	-864(ra) # 80005578 <_ZdlPv>
    800058e0:	00813083          	ld	ra,8(sp)
    800058e4:	00013403          	ld	s0,0(sp)
    800058e8:	01010113          	addi	sp,sp,16
    800058ec:	00008067          	ret

00000000800058f0 <_ZN9Scheduler9addThreadEP13ThreadContext>:
#include "../h/Scheduler.hpp"
#include "../h/ThreadContext.hpp"

ThreadContext* Scheduler::head = nullptr;

void Scheduler::addThread(ThreadContext* t) {
    800058f0:	ff010113          	addi	sp,sp,-16
    800058f4:	00813423          	sd	s0,8(sp)
    800058f8:	01010413          	addi	s0,sp,16
    t->next = nullptr;
    800058fc:	02053423          	sd	zero,40(a0)
    ThreadContext *curr = head;
    80005900:	00006797          	auipc	a5,0x6
    80005904:	e907b783          	ld	a5,-368(a5) # 8000b790 <_ZN9Scheduler4headE>
    if (curr == nullptr)
    80005908:	02078063          	beqz	a5,80005928 <_ZN9Scheduler9addThreadEP13ThreadContext+0x38>
        head = t;
    else {
        while (curr->next != nullptr)
    8000590c:	00078713          	mv	a4,a5
    80005910:	0287b783          	ld	a5,40(a5)
    80005914:	fe079ce3          	bnez	a5,8000590c <_ZN9Scheduler9addThreadEP13ThreadContext+0x1c>
            curr = curr->next;
        curr->next = t;
    80005918:	02a73423          	sd	a0,40(a4)
    }
}
    8000591c:	00813403          	ld	s0,8(sp)
    80005920:	01010113          	addi	sp,sp,16
    80005924:	00008067          	ret
        head = t;
    80005928:	00006797          	auipc	a5,0x6
    8000592c:	e6a7b423          	sd	a0,-408(a5) # 8000b790 <_ZN9Scheduler4headE>
    80005930:	fedff06f          	j	8000591c <_ZN9Scheduler9addThreadEP13ThreadContext+0x2c>

0000000080005934 <_ZN9Scheduler9getThreadEv>:

ThreadContext* Scheduler::getThread() {
    80005934:	ff010113          	addi	sp,sp,-16
    80005938:	00813423          	sd	s0,8(sp)
    8000593c:	01010413          	addi	s0,sp,16
    if (!head) 
    80005940:	00006517          	auipc	a0,0x6
    80005944:	e5053503          	ld	a0,-432(a0) # 8000b790 <_ZN9Scheduler4headE>
    80005948:	00050a63          	beqz	a0,8000595c <_ZN9Scheduler9getThreadEv+0x28>
        return nullptr;

    ThreadContext* t = head;
    head = head->next;
    8000594c:	02853783          	ld	a5,40(a0)
    80005950:	00006717          	auipc	a4,0x6
    80005954:	e4f73023          	sd	a5,-448(a4) # 8000b790 <_ZN9Scheduler4headE>
    t->next = nullptr;
    80005958:	02053423          	sd	zero,40(a0)
    return t;
}
    8000595c:	00813403          	ld	s0,8(sp)
    80005960:	01010113          	addi	sp,sp,16
    80005964:	00008067          	ret

0000000080005968 <_ZN13ThreadContext7wrapperEv>:
        running = next;
    }
    return 0;
}

void ThreadContext::wrapper() {
    80005968:	ff010113          	addi	sp,sp,-16
    8000596c:	00113423          	sd	ra,8(sp)
    80005970:	00813023          	sd	s0,0(sp)
    80005974:	01010413          	addi	s0,sp,16
    running->body(running->arg);
    80005978:	00006797          	auipc	a5,0x6
    8000597c:	e307b783          	ld	a5,-464(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>
    80005980:	0087b703          	ld	a4,8(a5)
    80005984:	0107b503          	ld	a0,16(a5)
    80005988:	000700e7          	jalr	a4
    asm volatile("li a0, 0x12; ecall");
    8000598c:	01200513          	li	a0,18
    80005990:	00000073          	ecall
}
    80005994:	00813083          	ld	ra,8(sp)
    80005998:	00013403          	ld	s0,0(sp)
    8000599c:	01010113          	addi	sp,sp,16
    800059a0:	00008067          	ret

00000000800059a4 <_ZN13ThreadContext12createThreadEPFvPvES0_S0_>:
ThreadContext* ThreadContext::createThread(Body body, void* arg, void* stackTop) {
    800059a4:	fd010113          	addi	sp,sp,-48
    800059a8:	02113423          	sd	ra,40(sp)
    800059ac:	02813023          	sd	s0,32(sp)
    800059b0:	00913c23          	sd	s1,24(sp)
    800059b4:	01213823          	sd	s2,16(sp)
    800059b8:	01313423          	sd	s3,8(sp)
    800059bc:	01413023          	sd	s4,0(sp)
    800059c0:	03010413          	addi	s0,sp,48
    800059c4:	00050a13          	mv	s4,a0
    800059c8:	00058993          	mv	s3,a1
    800059cc:	00060913          	mv	s2,a2
    ThreadContext* tcb = (ThreadContext*)MemoryAllocator::getInstance().allocate(sizeof(ThreadContext));
    800059d0:	00000097          	auipc	ra,0x0
    800059d4:	490080e7          	jalr	1168(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    800059d8:	03000593          	li	a1,48
    800059dc:	00000097          	auipc	ra,0x0
    800059e0:	4e0080e7          	jalr	1248(ra) # 80005ebc <_ZN15MemoryAllocator8allocateEm>
    800059e4:	00050493          	mv	s1,a0
    if (!tcb) return nullptr;
    800059e8:	06050063          	beqz	a0,80005a48 <_ZN13ThreadContext12createThreadEPFvPvES0_S0_+0xa4>
    tcb->body = body;
    800059ec:	01453423          	sd	s4,8(a0)
    tcb->arg = arg;
    800059f0:	01353823          	sd	s3,16(a0)
    tcb->state = READY;
    800059f4:	00052c23          	sw	zero,24(a0)
    tcb->next = nullptr;
    800059f8:	02053423          	sd	zero,40(a0)
    tcb->sleepTime = 0;
    800059fc:	02053023          	sd	zero,32(a0)
    uint64* frame = ((uint64*)stackTop) - 32;
    80005a00:	f0090693          	addi	a3,s2,-256
    for (int i = 0; i < 32; i++) frame[i] = 0;
    80005a04:	00000793          	li	a5,0
    80005a08:	01f00713          	li	a4,31
    80005a0c:	00f74c63          	blt	a4,a5,80005a24 <_ZN13ThreadContext12createThreadEPFvPvES0_S0_+0x80>
    80005a10:	00379713          	slli	a4,a5,0x3
    80005a14:	00e68733          	add	a4,a3,a4
    80005a18:	00073023          	sd	zero,0(a4)
    80005a1c:	0017879b          	addiw	a5,a5,1
    80005a20:	fe9ff06f          	j	80005a08 <_ZN13ThreadContext12createThreadEPFvPvES0_S0_+0x64>
    frame[0] = (uint64)&ThreadContext::wrapper;
    80005a24:	00000797          	auipc	a5,0x0
    80005a28:	f4478793          	addi	a5,a5,-188 # 80005968 <_ZN13ThreadContext7wrapperEv>
    80005a2c:	f0f93023          	sd	a5,-256(s2)
    frame[1] = (1UL << 5);
    80005a30:	02000793          	li	a5,32
    80005a34:	f0f93423          	sd	a5,-248(s2)
    tcb->stackPointer = (uint64)frame;
    80005a38:	00d4b023          	sd	a3,0(s1)
    Scheduler::addThread(tcb);
    80005a3c:	00048513          	mv	a0,s1
    80005a40:	00000097          	auipc	ra,0x0
    80005a44:	eb0080e7          	jalr	-336(ra) # 800058f0 <_ZN9Scheduler9addThreadEP13ThreadContext>
}
    80005a48:	00048513          	mv	a0,s1
    80005a4c:	02813083          	ld	ra,40(sp)
    80005a50:	02013403          	ld	s0,32(sp)
    80005a54:	01813483          	ld	s1,24(sp)
    80005a58:	01013903          	ld	s2,16(sp)
    80005a5c:	00813983          	ld	s3,8(sp)
    80005a60:	00013a03          	ld	s4,0(sp)
    80005a64:	03010113          	addi	sp,sp,48
    80005a68:	00008067          	ret

0000000080005a6c <_ZN13ThreadContext18createKernelThreadEPFvPvES0_>:
ThreadContext* ThreadContext::createKernelThread(Body body, void* arg) {
    80005a6c:	fd010113          	addi	sp,sp,-48
    80005a70:	02113423          	sd	ra,40(sp)
    80005a74:	02813023          	sd	s0,32(sp)
    80005a78:	00913c23          	sd	s1,24(sp)
    80005a7c:	01213823          	sd	s2,16(sp)
    80005a80:	01313423          	sd	s3,8(sp)
    80005a84:	01413023          	sd	s4,0(sp)
    80005a88:	03010413          	addi	s0,sp,48
    80005a8c:	00050a13          	mv	s4,a0
    80005a90:	00058993          	mv	s3,a1
    void* stackMem = MemoryAllocator::getInstance().allocate(DEFAULT_STACK_SIZE);
    80005a94:	00000097          	auipc	ra,0x0
    80005a98:	3cc080e7          	jalr	972(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    80005a9c:	000015b7          	lui	a1,0x1
    80005aa0:	00000097          	auipc	ra,0x0
    80005aa4:	41c080e7          	jalr	1052(ra) # 80005ebc <_ZN15MemoryAllocator8allocateEm>
    80005aa8:	00050913          	mv	s2,a0
    if (!stackMem) return nullptr;
    80005aac:	0c050463          	beqz	a0,80005b74 <_ZN13ThreadContext18createKernelThreadEPFvPvES0_+0x108>
    ThreadContext* tcb = (ThreadContext*)MemoryAllocator::getInstance().allocate(sizeof(ThreadContext));
    80005ab0:	00000097          	auipc	ra,0x0
    80005ab4:	3b0080e7          	jalr	944(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    80005ab8:	03000593          	li	a1,48
    80005abc:	00000097          	auipc	ra,0x0
    80005ac0:	400080e7          	jalr	1024(ra) # 80005ebc <_ZN15MemoryAllocator8allocateEm>
    80005ac4:	00050493          	mv	s1,a0
    if (!tcb) {
    80005ac8:	04050263          	beqz	a0,80005b0c <_ZN13ThreadContext18createKernelThreadEPFvPvES0_+0xa0>
    tcb->body = body;
    80005acc:	01453423          	sd	s4,8(a0)
    tcb->arg = arg;
    80005ad0:	01353823          	sd	s3,16(a0)
    tcb->state = READY;
    80005ad4:	00052c23          	sw	zero,24(a0)
    tcb->next = nullptr;
    80005ad8:	02053423          	sd	zero,40(a0)
    tcb->sleepTime = 0;
    80005adc:	02053023          	sd	zero,32(a0)
    uint64* frame = ((uint64*)stackTop) - 32;
    80005ae0:	000016b7          	lui	a3,0x1
    80005ae4:	f0068693          	addi	a3,a3,-256 # f00 <_entry-0x7ffff100>
    80005ae8:	00d906b3          	add	a3,s2,a3
    for (int i = 0; i < 32; i++) frame[i] = 0;
    80005aec:	00000793          	li	a5,0
    80005af0:	01f00713          	li	a4,31
    80005af4:	02f74863          	blt	a4,a5,80005b24 <_ZN13ThreadContext18createKernelThreadEPFvPvES0_+0xb8>
    80005af8:	00379713          	slli	a4,a5,0x3
    80005afc:	00e68733          	add	a4,a3,a4
    80005b00:	00073023          	sd	zero,0(a4)
    80005b04:	0017879b          	addiw	a5,a5,1
    80005b08:	fe9ff06f          	j	80005af0 <_ZN13ThreadContext18createKernelThreadEPFvPvES0_+0x84>
        MemoryAllocator::getInstance().deallocate(stackMem);
    80005b0c:	00000097          	auipc	ra,0x0
    80005b10:	354080e7          	jalr	852(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    80005b14:	00090593          	mv	a1,s2
    80005b18:	00000097          	auipc	ra,0x0
    80005b1c:	448080e7          	jalr	1096(ra) # 80005f60 <_ZN15MemoryAllocator10deallocateEPv>
        return nullptr;
    80005b20:	0300006f          	j	80005b50 <_ZN13ThreadContext18createKernelThreadEPFvPvES0_+0xe4>
    frame[0] = (uint64)&ThreadContext::wrapper;
    80005b24:	000017b7          	lui	a5,0x1
    80005b28:	00f90933          	add	s2,s2,a5
    80005b2c:	00000797          	auipc	a5,0x0
    80005b30:	e3c78793          	addi	a5,a5,-452 # 80005968 <_ZN13ThreadContext7wrapperEv>
    80005b34:	f0f93023          	sd	a5,-256(s2)
    frame[1] = (1UL << 5) | (1UL << 8);
    80005b38:	12000793          	li	a5,288
    80005b3c:	f0f93423          	sd	a5,-248(s2)
    tcb->stackPointer = (uint64)frame;
    80005b40:	00d4b023          	sd	a3,0(s1)
    Scheduler::addThread(tcb);
    80005b44:	00048513          	mv	a0,s1
    80005b48:	00000097          	auipc	ra,0x0
    80005b4c:	da8080e7          	jalr	-600(ra) # 800058f0 <_ZN9Scheduler9addThreadEP13ThreadContext>
}
    80005b50:	00048513          	mv	a0,s1
    80005b54:	02813083          	ld	ra,40(sp)
    80005b58:	02013403          	ld	s0,32(sp)
    80005b5c:	01813483          	ld	s1,24(sp)
    80005b60:	01013903          	ld	s2,16(sp)
    80005b64:	00813983          	ld	s3,8(sp)
    80005b68:	00013a03          	ld	s4,0(sp)
    80005b6c:	03010113          	addi	sp,sp,48
    80005b70:	00008067          	ret
    if (!stackMem) return nullptr;
    80005b74:	00050493          	mv	s1,a0
    80005b78:	fd9ff06f          	j	80005b50 <_ZN13ThreadContext18createKernelThreadEPFvPvES0_+0xe4>

0000000080005b7c <_ZN13ThreadContext16createMainThreadEv>:
ThreadContext* ThreadContext::createMainThread() {
    80005b7c:	ff010113          	addi	sp,sp,-16
    80005b80:	00113423          	sd	ra,8(sp)
    80005b84:	00813023          	sd	s0,0(sp)
    80005b88:	01010413          	addi	s0,sp,16
    ThreadContext* tcb = (ThreadContext*)MemoryAllocator::getInstance().allocate(sizeof(ThreadContext));
    80005b8c:	00000097          	auipc	ra,0x0
    80005b90:	2d4080e7          	jalr	724(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    80005b94:	03000593          	li	a1,48
    80005b98:	00000097          	auipc	ra,0x0
    80005b9c:	324080e7          	jalr	804(ra) # 80005ebc <_ZN15MemoryAllocator8allocateEm>
    if (!tcb)
    80005ba0:	02050063          	beqz	a0,80005bc0 <_ZN13ThreadContext16createMainThreadEv+0x44>
    tcb->body = nullptr;
    80005ba4:	00053423          	sd	zero,8(a0)
    tcb->arg = nullptr;
    80005ba8:	00053823          	sd	zero,16(a0)
    tcb->state = RUNNING;
    80005bac:	00100793          	li	a5,1
    80005bb0:	00f52c23          	sw	a5,24(a0)
    tcb->next = nullptr;
    80005bb4:	02053423          	sd	zero,40(a0)
    tcb->sleepTime = 0;
    80005bb8:	02053023          	sd	zero,32(a0)
    tcb->stackPointer = 0;
    80005bbc:	00053023          	sd	zero,0(a0)
}
    80005bc0:	00813083          	ld	ra,8(sp)
    80005bc4:	00013403          	ld	s0,0(sp)
    80005bc8:	01010113          	addi	sp,sp,16
    80005bcc:	00008067          	ret

0000000080005bd0 <_ZN13ThreadContext8dispatchEv>:
void ThreadContext::dispatch() {
    80005bd0:	fe010113          	addi	sp,sp,-32
    80005bd4:	00113c23          	sd	ra,24(sp)
    80005bd8:	00813823          	sd	s0,16(sp)
    80005bdc:	00913423          	sd	s1,8(sp)
    80005be0:	02010413          	addi	s0,sp,32
    ThreadContext* old = running;
    80005be4:	00006497          	auipc	s1,0x6
    80005be8:	bc44b483          	ld	s1,-1084(s1) # 8000b7a8 <_ZN13ThreadContext7runningE>
    if (old && old->state == RUNNING) {
    80005bec:	00048863          	beqz	s1,80005bfc <_ZN13ThreadContext8dispatchEv+0x2c>
    80005bf0:	0184a703          	lw	a4,24(s1)
    80005bf4:	00100793          	li	a5,1
    80005bf8:	04f70063          	beq	a4,a5,80005c38 <_ZN13ThreadContext8dispatchEv+0x68>
    ThreadContext* next = Scheduler::getThread();
    80005bfc:	00000097          	auipc	ra,0x0
    80005c00:	d38080e7          	jalr	-712(ra) # 80005934 <_ZN9Scheduler9getThreadEv>
    if (next) {
    80005c04:	04050463          	beqz	a0,80005c4c <_ZN13ThreadContext8dispatchEv+0x7c>
        next->state = RUNNING;
    80005c08:	00100793          	li	a5,1
    80005c0c:	00f52c23          	sw	a5,24(a0)
        running = next;
    80005c10:	00006797          	auipc	a5,0x6
    80005c14:	b8a7bc23          	sd	a0,-1128(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>
    timeSliceRemaining = DEFAULT_TIME_SLICE;
    80005c18:	00200793          	li	a5,2
    80005c1c:	00006717          	auipc	a4,0x6
    80005c20:	b6f73e23          	sd	a5,-1156(a4) # 8000b798 <_ZN13ThreadContext18timeSliceRemainingE>
}
    80005c24:	01813083          	ld	ra,24(sp)
    80005c28:	01013403          	ld	s0,16(sp)
    80005c2c:	00813483          	ld	s1,8(sp)
    80005c30:	02010113          	addi	sp,sp,32
    80005c34:	00008067          	ret
        old->state = READY;
    80005c38:	0004ac23          	sw	zero,24(s1)
        Scheduler::addThread(old);
    80005c3c:	00048513          	mv	a0,s1
    80005c40:	00000097          	auipc	ra,0x0
    80005c44:	cb0080e7          	jalr	-848(ra) # 800058f0 <_ZN9Scheduler9addThreadEP13ThreadContext>
    80005c48:	fb5ff06f          	j	80005bfc <_ZN13ThreadContext8dispatchEv+0x2c>
    } else if (old) {
    80005c4c:	fc0486e3          	beqz	s1,80005c18 <_ZN13ThreadContext8dispatchEv+0x48>
        old->state = RUNNING;
    80005c50:	00100793          	li	a5,1
    80005c54:	00f4ac23          	sw	a5,24(s1)
        running = old;
    80005c58:	00006797          	auipc	a5,0x6
    80005c5c:	b497b823          	sd	s1,-1200(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>
    80005c60:	fb9ff06f          	j	80005c18 <_ZN13ThreadContext8dispatchEv+0x48>

0000000080005c64 <_ZN13ThreadContext4exitEv>:
int ThreadContext::exit() {
    80005c64:	ff010113          	addi	sp,sp,-16
    80005c68:	00113423          	sd	ra,8(sp)
    80005c6c:	00813023          	sd	s0,0(sp)
    80005c70:	01010413          	addi	s0,sp,16
    running->state = FINISHED;
    80005c74:	00006797          	auipc	a5,0x6
    80005c78:	b347b783          	ld	a5,-1228(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>
    80005c7c:	00200713          	li	a4,2
    80005c80:	00e7ac23          	sw	a4,24(a5)
    ThreadContext* next = Scheduler::getThread();
    80005c84:	00000097          	auipc	ra,0x0
    80005c88:	cb0080e7          	jalr	-848(ra) # 80005934 <_ZN9Scheduler9getThreadEv>
    if (next) {
    80005c8c:	00050a63          	beqz	a0,80005ca0 <_ZN13ThreadContext4exitEv+0x3c>
        next->state = RUNNING;
    80005c90:	00100793          	li	a5,1
    80005c94:	00f52c23          	sw	a5,24(a0)
        running = next;
    80005c98:	00006797          	auipc	a5,0x6
    80005c9c:	b0a7b823          	sd	a0,-1264(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>
}
    80005ca0:	00000513          	li	a0,0
    80005ca4:	00813083          	ld	ra,8(sp)
    80005ca8:	00013403          	ld	s0,0(sp)
    80005cac:	01010113          	addi	sp,sp,16
    80005cb0:	00008067          	ret

0000000080005cb4 <_ZN13ThreadContext12deleteThreadEPS_>:

void ThreadContext::deleteThread(ThreadContext* t) {
    if (t) {
    80005cb4:	04050263          	beqz	a0,80005cf8 <_ZN13ThreadContext12deleteThreadEPS_+0x44>
void ThreadContext::deleteThread(ThreadContext* t) {
    80005cb8:	fe010113          	addi	sp,sp,-32
    80005cbc:	00113c23          	sd	ra,24(sp)
    80005cc0:	00813823          	sd	s0,16(sp)
    80005cc4:	00913423          	sd	s1,8(sp)
    80005cc8:	02010413          	addi	s0,sp,32
    80005ccc:	00050493          	mv	s1,a0
        MemoryAllocator::getInstance().deallocate(t);
    80005cd0:	00000097          	auipc	ra,0x0
    80005cd4:	190080e7          	jalr	400(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    80005cd8:	00048593          	mv	a1,s1
    80005cdc:	00000097          	auipc	ra,0x0
    80005ce0:	284080e7          	jalr	644(ra) # 80005f60 <_ZN15MemoryAllocator10deallocateEPv>
    }
}
    80005ce4:	01813083          	ld	ra,24(sp)
    80005ce8:	01013403          	ld	s0,16(sp)
    80005cec:	00813483          	ld	s1,8(sp)
    80005cf0:	02010113          	addi	sp,sp,32
    80005cf4:	00008067          	ret
    80005cf8:	00008067          	ret

0000000080005cfc <_ZN13ThreadContext10putToSleepEm>:

void ThreadContext::putToSleep(time_t time) {
    80005cfc:	ff010113          	addi	sp,sp,-16
    80005d00:	00113423          	sd	ra,8(sp)
    80005d04:	00813023          	sd	s0,0(sp)
    80005d08:	01010413          	addi	s0,sp,16
    if (time == 0) {
    80005d0c:	04050063          	beqz	a0,80005d4c <_ZN13ThreadContext10putToSleepEm+0x50>
        dispatch();
        return;
    }

    running->state = SLEEPING;
    80005d10:	00006617          	auipc	a2,0x6
    80005d14:	a9863603          	ld	a2,-1384(a2) # 8000b7a8 <_ZN13ThreadContext7runningE>
    80005d18:	00400793          	li	a5,4
    80005d1c:	00f62c23          	sw	a5,24(a2)
    running->sleepTime = time;
    80005d20:	02a63023          	sd	a0,32(a2)

    ThreadContext* prev = nullptr;
    ThreadContext* curr = sleepHead;
    80005d24:	00006797          	auipc	a5,0x6
    80005d28:	a7c7b783          	ld	a5,-1412(a5) # 8000b7a0 <_ZN13ThreadContext9sleepHeadE>
    ThreadContext* prev = nullptr;
    80005d2c:	00000693          	li	a3,0

    while (curr && time > curr->sleepTime) {
    80005d30:	02078463          	beqz	a5,80005d58 <_ZN13ThreadContext10putToSleepEm+0x5c>
    80005d34:	0207b703          	ld	a4,32(a5)
    80005d38:	02a77063          	bgeu	a4,a0,80005d58 <_ZN13ThreadContext10putToSleepEm+0x5c>
        time -= curr->sleepTime;
    80005d3c:	40e50533          	sub	a0,a0,a4
        prev = curr;
    80005d40:	00078693          	mv	a3,a5
        curr = curr->next;
    80005d44:	0287b783          	ld	a5,40(a5)
    while (curr && time > curr->sleepTime) {
    80005d48:	fe9ff06f          	j	80005d30 <_ZN13ThreadContext10putToSleepEm+0x34>
        dispatch();
    80005d4c:	00000097          	auipc	ra,0x0
    80005d50:	e84080e7          	jalr	-380(ra) # 80005bd0 <_ZN13ThreadContext8dispatchEv>
        return;
    80005d54:	02c0006f          	j	80005d80 <_ZN13ThreadContext10putToSleepEm+0x84>
    }

    running->sleepTime = time;
    80005d58:	02a63023          	sd	a0,32(a2)
    running->next = curr;
    80005d5c:	02f63423          	sd	a5,40(a2)

    if (curr)
    80005d60:	00078863          	beqz	a5,80005d70 <_ZN13ThreadContext10putToSleepEm+0x74>
        curr->sleepTime -= time;
    80005d64:	0207b703          	ld	a4,32(a5)
    80005d68:	40a70533          	sub	a0,a4,a0
    80005d6c:	02a7b023          	sd	a0,32(a5)

    if (prev)
    80005d70:	02068063          	beqz	a3,80005d90 <_ZN13ThreadContext10putToSleepEm+0x94>
        prev->next = running;
    80005d74:	02c6b423          	sd	a2,40(a3)
    else
        sleepHead = running;

    dispatch();
    80005d78:	00000097          	auipc	ra,0x0
    80005d7c:	e58080e7          	jalr	-424(ra) # 80005bd0 <_ZN13ThreadContext8dispatchEv>
}
    80005d80:	00813083          	ld	ra,8(sp)
    80005d84:	00013403          	ld	s0,0(sp)
    80005d88:	01010113          	addi	sp,sp,16
    80005d8c:	00008067          	ret
        sleepHead = running;
    80005d90:	00006797          	auipc	a5,0x6
    80005d94:	a0c7b823          	sd	a2,-1520(a5) # 8000b7a0 <_ZN13ThreadContext9sleepHeadE>
    80005d98:	fe1ff06f          	j	80005d78 <_ZN13ThreadContext10putToSleepEm+0x7c>

0000000080005d9c <_ZN13ThreadContext12tickSleepingEv>:

void ThreadContext::tickSleeping() {
    if (!sleepHead)
    80005d9c:	00006797          	auipc	a5,0x6
    80005da0:	a047b783          	ld	a5,-1532(a5) # 8000b7a0 <_ZN13ThreadContext9sleepHeadE>
    80005da4:	06078c63          	beqz	a5,80005e1c <_ZN13ThreadContext12tickSleepingEv+0x80>
        return;

    sleepHead->sleepTime--;
    80005da8:	0207b703          	ld	a4,32(a5)
    80005dac:	fff70713          	addi	a4,a4,-1
    80005db0:	02e7b023          	sd	a4,32(a5)

    while (sleepHead && sleepHead->sleepTime <= 0) {
    80005db4:	00006517          	auipc	a0,0x6
    80005db8:	9ec53503          	ld	a0,-1556(a0) # 8000b7a0 <_ZN13ThreadContext9sleepHeadE>
    80005dbc:	06050063          	beqz	a0,80005e1c <_ZN13ThreadContext12tickSleepingEv+0x80>
    80005dc0:	02053783          	ld	a5,32(a0)
    80005dc4:	04079c63          	bnez	a5,80005e1c <_ZN13ThreadContext12tickSleepingEv+0x80>
void ThreadContext::tickSleeping() {
    80005dc8:	ff010113          	addi	sp,sp,-16
    80005dcc:	00113423          	sd	ra,8(sp)
    80005dd0:	00813023          	sd	s0,0(sp)
    80005dd4:	01010413          	addi	s0,sp,16
    80005dd8:	00c0006f          	j	80005de4 <_ZN13ThreadContext12tickSleepingEv+0x48>
    while (sleepHead && sleepHead->sleepTime <= 0) {
    80005ddc:	02053783          	ld	a5,32(a0)
    80005de0:	02079663          	bnez	a5,80005e0c <_ZN13ThreadContext12tickSleepingEv+0x70>
        ThreadContext* t = sleepHead;
        sleepHead = sleepHead->next;
    80005de4:	02853783          	ld	a5,40(a0)
    80005de8:	00006717          	auipc	a4,0x6
    80005dec:	9af73c23          	sd	a5,-1608(a4) # 8000b7a0 <_ZN13ThreadContext9sleepHeadE>
        t->next = nullptr;
    80005df0:	02053423          	sd	zero,40(a0)
        t->state = READY;
    80005df4:	00052c23          	sw	zero,24(a0)
        Scheduler::addThread(t);
    80005df8:	00000097          	auipc	ra,0x0
    80005dfc:	af8080e7          	jalr	-1288(ra) # 800058f0 <_ZN9Scheduler9addThreadEP13ThreadContext>
    while (sleepHead && sleepHead->sleepTime <= 0) {
    80005e00:	00006517          	auipc	a0,0x6
    80005e04:	9a053503          	ld	a0,-1632(a0) # 8000b7a0 <_ZN13ThreadContext9sleepHeadE>
    80005e08:	fc051ae3          	bnez	a0,80005ddc <_ZN13ThreadContext12tickSleepingEv+0x40>
    }
}
    80005e0c:	00813083          	ld	ra,8(sp)
    80005e10:	00013403          	ld	s0,0(sp)
    80005e14:	01010113          	addi	sp,sp,16
    80005e18:	00008067          	ret
    80005e1c:	00008067          	ret

0000000080005e20 <_ZN15MemoryAllocatorC1Ev>:
MemoryAllocator &MemoryAllocator::getInstance() {
    static MemoryAllocator instance;
    return instance;
}

MemoryAllocator::MemoryAllocator() {
    80005e20:	ff010113          	addi	sp,sp,-16
    80005e24:	00813423          	sd	s0,8(sp)
    80005e28:	01010413          	addi	s0,sp,16
    head = (FreeSeg*)HEAP_START_ADDR;
    80005e2c:	00005717          	auipc	a4,0x5
    80005e30:	55473703          	ld	a4,1364(a4) # 8000b380 <HEAP_START_ADDR>
    80005e34:	00e53023          	sd	a4,0(a0)
    head->size = ((char*)HEAP_END_ADDR - (char*)HEAP_START_ADDR) / MEM_BLOCK_SIZE;
    80005e38:	00005797          	auipc	a5,0x5
    80005e3c:	5407b783          	ld	a5,1344(a5) # 8000b378 <HEAP_END_ADDR>
    80005e40:	40e787b3          	sub	a5,a5,a4
    80005e44:	0067d793          	srli	a5,a5,0x6
    80005e48:	00f73023          	sd	a5,0(a4)
    head->next = nullptr;
    80005e4c:	00053783          	ld	a5,0(a0)
    80005e50:	0007b423          	sd	zero,8(a5)
}
    80005e54:	00813403          	ld	s0,8(sp)
    80005e58:	01010113          	addi	sp,sp,16
    80005e5c:	00008067          	ret

0000000080005e60 <_ZN15MemoryAllocator11getInstanceEv>:
    static MemoryAllocator instance;
    80005e60:	00006797          	auipc	a5,0x6
    80005e64:	9507c783          	lbu	a5,-1712(a5) # 8000b7b0 <_ZGVZN15MemoryAllocator11getInstanceEvE8instance>
    80005e68:	00078863          	beqz	a5,80005e78 <_ZN15MemoryAllocator11getInstanceEv+0x18>
}
    80005e6c:	00006517          	auipc	a0,0x6
    80005e70:	94c50513          	addi	a0,a0,-1716 # 8000b7b8 <_ZZN15MemoryAllocator11getInstanceEvE8instance>
    80005e74:	00008067          	ret
MemoryAllocator &MemoryAllocator::getInstance() {
    80005e78:	ff010113          	addi	sp,sp,-16
    80005e7c:	00113423          	sd	ra,8(sp)
    80005e80:	00813023          	sd	s0,0(sp)
    80005e84:	01010413          	addi	s0,sp,16
    static MemoryAllocator instance;
    80005e88:	00006517          	auipc	a0,0x6
    80005e8c:	93050513          	addi	a0,a0,-1744 # 8000b7b8 <_ZZN15MemoryAllocator11getInstanceEvE8instance>
    80005e90:	00000097          	auipc	ra,0x0
    80005e94:	f90080e7          	jalr	-112(ra) # 80005e20 <_ZN15MemoryAllocatorC1Ev>
    80005e98:	00100793          	li	a5,1
    80005e9c:	00006717          	auipc	a4,0x6
    80005ea0:	90f70a23          	sb	a5,-1772(a4) # 8000b7b0 <_ZGVZN15MemoryAllocator11getInstanceEvE8instance>
}
    80005ea4:	00006517          	auipc	a0,0x6
    80005ea8:	91450513          	addi	a0,a0,-1772 # 8000b7b8 <_ZZN15MemoryAllocator11getInstanceEvE8instance>
    80005eac:	00813083          	ld	ra,8(sp)
    80005eb0:	00013403          	ld	s0,0(sp)
    80005eb4:	01010113          	addi	sp,sp,16
    80005eb8:	00008067          	ret

0000000080005ebc <_ZN15MemoryAllocator8allocateEm>:

void* MemoryAllocator::allocate(size_t sizeBytes) {
    80005ebc:	ff010113          	addi	sp,sp,-16
    80005ec0:	00813423          	sd	s0,8(sp)
    80005ec4:	01010413          	addi	s0,sp,16

    if (sizeBytes <= 0) 
    80005ec8:	08058863          	beqz	a1,80005f58 <_ZN15MemoryAllocator8allocateEm+0x9c>
    80005ecc:	00050613          	mv	a2,a0
        return nullptr;

    size_t blocks = (sizeBytes + MEM_BLOCK_SIZE - 1) / MEM_BLOCK_SIZE + 1;
    80005ed0:	03f58793          	addi	a5,a1,63 # 103f <_entry-0x7fffefc1>
    80005ed4:	0067d793          	srli	a5,a5,0x6
    80005ed8:	00178793          	addi	a5,a5,1

    FreeSeg* prev = nullptr;
    FreeSeg* curr = head;
    80005edc:	00053503          	ld	a0,0(a0)
    FreeSeg* prev = nullptr;
    80005ee0:	00000693          	li	a3,0

    while (curr) {
    80005ee4:	04050263          	beqz	a0,80005f28 <_ZN15MemoryAllocator8allocateEm+0x6c>
        if (curr->size >= blocks) {
    80005ee8:	00053703          	ld	a4,0(a0)
    80005eec:	00f77863          	bgeu	a4,a5,80005efc <_ZN15MemoryAllocator8allocateEm+0x40>
            }

            curr->size = blocks;
            return (void*)((char*)curr + MEM_BLOCK_SIZE);
        }
        prev = curr;
    80005ef0:	00050693          	mv	a3,a0
        curr = curr->next;
    80005ef4:	00853503          	ld	a0,8(a0)
    while (curr) {
    80005ef8:	fedff06f          	j	80005ee4 <_ZN15MemoryAllocator8allocateEm+0x28>
            if (curr->size > blocks) {
    80005efc:	04e7f063          	bgeu	a5,a4,80005f3c <_ZN15MemoryAllocator8allocateEm+0x80>
                FreeSeg* rest = (FreeSeg*)((char*)curr + blocks * MEM_BLOCK_SIZE);
    80005f00:	00679593          	slli	a1,a5,0x6
    80005f04:	00b505b3          	add	a1,a0,a1
                rest->size = curr->size - blocks;
    80005f08:	40f70733          	sub	a4,a4,a5
    80005f0c:	00e5b023          	sd	a4,0(a1)
                rest->next = curr->next;
    80005f10:	00853703          	ld	a4,8(a0)
    80005f14:	00e5b423          	sd	a4,8(a1)
                if (prev) 
    80005f18:	00068e63          	beqz	a3,80005f34 <_ZN15MemoryAllocator8allocateEm+0x78>
                    prev->next = rest;
    80005f1c:	00b6b423          	sd	a1,8(a3)
            curr->size = blocks;
    80005f20:	00f53023          	sd	a5,0(a0)
            return (void*)((char*)curr + MEM_BLOCK_SIZE);
    80005f24:	04050513          	addi	a0,a0,64
    }

    return nullptr;
}
    80005f28:	00813403          	ld	s0,8(sp)
    80005f2c:	01010113          	addi	sp,sp,16
    80005f30:	00008067          	ret
                    head = rest;
    80005f34:	00b63023          	sd	a1,0(a2)
    80005f38:	fe9ff06f          	j	80005f20 <_ZN15MemoryAllocator8allocateEm+0x64>
                if (prev) 
    80005f3c:	00068863          	beqz	a3,80005f4c <_ZN15MemoryAllocator8allocateEm+0x90>
                    prev->next = curr->next;
    80005f40:	00853703          	ld	a4,8(a0)
    80005f44:	00e6b423          	sd	a4,8(a3)
    80005f48:	fd9ff06f          	j	80005f20 <_ZN15MemoryAllocator8allocateEm+0x64>
                    head = curr->next;
    80005f4c:	00853703          	ld	a4,8(a0)
    80005f50:	00e63023          	sd	a4,0(a2)
    80005f54:	fcdff06f          	j	80005f20 <_ZN15MemoryAllocator8allocateEm+0x64>
        return nullptr;
    80005f58:	00000513          	li	a0,0
    80005f5c:	fcdff06f          	j	80005f28 <_ZN15MemoryAllocator8allocateEm+0x6c>

0000000080005f60 <_ZN15MemoryAllocator10deallocateEPv>:

int MemoryAllocator::deallocate(void* ptr) {
    80005f60:	ff010113          	addi	sp,sp,-16
    80005f64:	00813423          	sd	s0,8(sp)
    80005f68:	01010413          	addi	s0,sp,16
    if (!ptr) 
    80005f6c:	0a058263          	beqz	a1,80006010 <_ZN15MemoryAllocator10deallocateEPv+0xb0>
        return -1;

    FreeSeg* seg = (FreeSeg*)((char*)ptr - MEM_BLOCK_SIZE);
    80005f70:	fc058693          	addi	a3,a1,-64

    FreeSeg* prev = nullptr;
    FreeSeg* curr = head;
    80005f74:	00053783          	ld	a5,0(a0)
    FreeSeg* prev = nullptr;
    80005f78:	00000713          	li	a4,0
    while (curr && curr < seg) {
    80005f7c:	00078a63          	beqz	a5,80005f90 <_ZN15MemoryAllocator10deallocateEPv+0x30>
    80005f80:	00d7f863          	bgeu	a5,a3,80005f90 <_ZN15MemoryAllocator10deallocateEPv+0x30>
        prev = curr;
    80005f84:	00078713          	mv	a4,a5
        curr = curr->next;
    80005f88:	0087b783          	ld	a5,8(a5)
    while (curr && curr < seg) {
    80005f8c:	ff1ff06f          	j	80005f7c <_ZN15MemoryAllocator10deallocateEPv+0x1c>
    }

    seg->next = curr;
    80005f90:	fcf5b423          	sd	a5,-56(a1)
    if (prev) 
    80005f94:	04070063          	beqz	a4,80005fd4 <_ZN15MemoryAllocator10deallocateEPv+0x74>
        prev->next = seg;
    80005f98:	00d73423          	sd	a3,8(a4)
    else 
        head = seg;

    if (curr && (char*)seg + seg->size * MEM_BLOCK_SIZE == (char*)curr) {
    80005f9c:	00078a63          	beqz	a5,80005fb0 <_ZN15MemoryAllocator10deallocateEPv+0x50>
    80005fa0:	fc05b503          	ld	a0,-64(a1)
    80005fa4:	00651613          	slli	a2,a0,0x6
    80005fa8:	00c68633          	add	a2,a3,a2
    80005fac:	02f60863          	beq	a2,a5,80005fdc <_ZN15MemoryAllocator10deallocateEPv+0x7c>
        seg->size += curr->size;
        seg->next = curr->next;
    }

    if (prev && (char*)prev + prev->size * MEM_BLOCK_SIZE == (char*)seg) {
    80005fb0:	06070463          	beqz	a4,80006018 <_ZN15MemoryAllocator10deallocateEPv+0xb8>
    80005fb4:	00073603          	ld	a2,0(a4)
    80005fb8:	00661793          	slli	a5,a2,0x6
    80005fbc:	00f707b3          	add	a5,a4,a5
    80005fc0:	02d78a63          	beq	a5,a3,80005ff4 <_ZN15MemoryAllocator10deallocateEPv+0x94>
        prev->size += seg->size;
        prev->next = seg->next;
    }

    return 0;
    80005fc4:	00000513          	li	a0,0
}
    80005fc8:	00813403          	ld	s0,8(sp)
    80005fcc:	01010113          	addi	sp,sp,16
    80005fd0:	00008067          	ret
        head = seg;
    80005fd4:	00d53023          	sd	a3,0(a0)
    80005fd8:	fc5ff06f          	j	80005f9c <_ZN15MemoryAllocator10deallocateEPv+0x3c>
        seg->size += curr->size;
    80005fdc:	0007b603          	ld	a2,0(a5)
    80005fe0:	00c50533          	add	a0,a0,a2
    80005fe4:	fca5b023          	sd	a0,-64(a1)
        seg->next = curr->next;
    80005fe8:	0087b783          	ld	a5,8(a5)
    80005fec:	fcf5b423          	sd	a5,-56(a1)
    80005ff0:	fc1ff06f          	j	80005fb0 <_ZN15MemoryAllocator10deallocateEPv+0x50>
        prev->size += seg->size;
    80005ff4:	fc05b783          	ld	a5,-64(a1)
    80005ff8:	00f60633          	add	a2,a2,a5
    80005ffc:	00c73023          	sd	a2,0(a4)
        prev->next = seg->next;
    80006000:	fc85b783          	ld	a5,-56(a1)
    80006004:	00f73423          	sd	a5,8(a4)
    return 0;
    80006008:	00000513          	li	a0,0
    8000600c:	fbdff06f          	j	80005fc8 <_ZN15MemoryAllocator10deallocateEPv+0x68>
        return -1;
    80006010:	fff00513          	li	a0,-1
    80006014:	fb5ff06f          	j	80005fc8 <_ZN15MemoryAllocator10deallocateEPv+0x68>
    return 0;
    80006018:	00000513          	li	a0,0
    8000601c:	fadff06f          	j	80005fc8 <_ZN15MemoryAllocator10deallocateEPv+0x68>

0000000080006020 <_Z15userMainWrapperPv>:
#include "../h/syscall_c.h"

extern "C" void trap();
extern void userMain();

void userMainWrapper(void* arg) {
    80006020:	ff010113          	addi	sp,sp,-16
    80006024:	00113423          	sd	ra,8(sp)
    80006028:	00813023          	sd	s0,0(sp)
    8000602c:	01010413          	addi	s0,sp,16
    userMain();
    80006030:	ffffd097          	auipc	ra,0xffffd
    80006034:	d04080e7          	jalr	-764(ra) # 80002d34 <_Z8userMainv>
}
    80006038:	00813083          	ld	ra,8(sp)
    8000603c:	00013403          	ld	s0,0(sp)
    80006040:	01010113          	addi	sp,sp,16
    80006044:	00008067          	ret

0000000080006048 <main>:

int main() {
    80006048:	fe010113          	addi	sp,sp,-32
    8000604c:	00113c23          	sd	ra,24(sp)
    80006050:	00813823          	sd	s0,16(sp)
    80006054:	02010413          	addi	s0,sp,32
    MemoryAllocator::getInstance();
    80006058:	00000097          	auipc	ra,0x0
    8000605c:	e08080e7          	jalr	-504(ra) # 80005e60 <_ZN15MemoryAllocator11getInstanceEv>
    asm volatile("csrw stvec, %0" : : "r"((uint64)&trap));
    80006060:	ffffb797          	auipc	a5,0xffffb
    80006064:	fc078793          	addi	a5,a5,-64 # 80001020 <trap>
    80006068:	10579073          	csrw	stvec,a5

    ThreadContext* mainThread = ThreadContext::createMainThread();
    8000606c:	00000097          	auipc	ra,0x0
    80006070:	b10080e7          	jalr	-1264(ra) # 80005b7c <_ZN13ThreadContext16createMainThreadEv>

    ThreadContext::running = mainThread;
    80006074:	00005797          	auipc	a5,0x5
    80006078:	72a7ba23          	sd	a0,1844(a5) # 8000b7a8 <_ZN13ThreadContext7runningE>
    ThreadContext::timeSliceRemaining = DEFAULT_TIME_SLICE;
    8000607c:	00200793          	li	a5,2
    80006080:	00005717          	auipc	a4,0x5
    80006084:	70f73c23          	sd	a5,1816(a4) # 8000b798 <_ZN13ThreadContext18timeSliceRemainingE>

    asm volatile("csrs sie, %0" : : "r"((1UL << 1) | (1UL << 9)));
    80006088:	20200713          	li	a4,514
    8000608c:	10472073          	csrs	sie,a4
    asm volatile("csrs sstatus, %0" : : "r"(1UL << 1));
    80006090:	1007a073          	csrs	sstatus,a5

    KConsole::init();
    80006094:	fffff097          	auipc	ra,0xfffff
    80006098:	ae0080e7          	jalr	-1312(ra) # 80004b74 <_ZN8KConsole4initEv>

    thread_t t;
    thread_create(&t, userMainWrapper, nullptr);
    8000609c:	00000613          	li	a2,0
    800060a0:	00000597          	auipc	a1,0x0
    800060a4:	f8058593          	addi	a1,a1,-128 # 80006020 <_Z15userMainWrapperPv>
    800060a8:	fe840513          	addi	a0,s0,-24
    800060ac:	ffffe097          	auipc	ra,0xffffe
    800060b0:	7c4080e7          	jalr	1988(ra) # 80004870 <_Z13thread_createPP13ThreadContextPFvPvES2_>
    while (!t->isFinished()) {
    800060b4:	fe843783          	ld	a5,-24(s0)
    bool isFinished() const { return state == FINISHED; }
    800060b8:	0187a703          	lw	a4,24(a5)
    800060bc:	00200793          	li	a5,2
    800060c0:	00f70863          	beq	a4,a5,800060d0 <main+0x88>
        thread_dispatch();
    800060c4:	fffff097          	auipc	ra,0xfffff
    800060c8:	850080e7          	jalr	-1968(ra) # 80004914 <_Z15thread_dispatchv>
    800060cc:	fe9ff06f          	j	800060b4 <main+0x6c>
    }

    return 0;
}
    800060d0:	00000513          	li	a0,0
    800060d4:	01813083          	ld	ra,24(sp)
    800060d8:	01013403          	ld	s0,16(sp)
    800060dc:	02010113          	addi	sp,sp,32
    800060e0:	00008067          	ret

00000000800060e4 <start>:
    800060e4:	ff010113          	addi	sp,sp,-16
    800060e8:	00813423          	sd	s0,8(sp)
    800060ec:	01010413          	addi	s0,sp,16
    800060f0:	300027f3          	csrr	a5,mstatus
    800060f4:	ffffe737          	lui	a4,0xffffe
    800060f8:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7fff1baf>
    800060fc:	00e7f7b3          	and	a5,a5,a4
    80006100:	00001737          	lui	a4,0x1
    80006104:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80006108:	00e7e7b3          	or	a5,a5,a4
    8000610c:	30079073          	csrw	mstatus,a5
    80006110:	00000797          	auipc	a5,0x0
    80006114:	16078793          	addi	a5,a5,352 # 80006270 <system_main>
    80006118:	34179073          	csrw	mepc,a5
    8000611c:	00000793          	li	a5,0
    80006120:	18079073          	csrw	satp,a5
    80006124:	000107b7          	lui	a5,0x10
    80006128:	fff78793          	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    8000612c:	30279073          	csrw	medeleg,a5
    80006130:	30379073          	csrw	mideleg,a5
    80006134:	104027f3          	csrr	a5,sie
    80006138:	2227e793          	ori	a5,a5,546
    8000613c:	10479073          	csrw	sie,a5
    80006140:	fff00793          	li	a5,-1
    80006144:	00a7d793          	srli	a5,a5,0xa
    80006148:	3b079073          	csrw	pmpaddr0,a5
    8000614c:	00f00793          	li	a5,15
    80006150:	3a079073          	csrw	pmpcfg0,a5
    80006154:	f14027f3          	csrr	a5,mhartid
    80006158:	0200c737          	lui	a4,0x200c
    8000615c:	ff873583          	ld	a1,-8(a4) # 200bff8 <_entry-0x7dff4008>
    80006160:	0007869b          	sext.w	a3,a5
    80006164:	00269713          	slli	a4,a3,0x2
    80006168:	000f4637          	lui	a2,0xf4
    8000616c:	24060613          	addi	a2,a2,576 # f4240 <_entry-0x7ff0bdc0>
    80006170:	00d70733          	add	a4,a4,a3
    80006174:	0037979b          	slliw	a5,a5,0x3
    80006178:	020046b7          	lui	a3,0x2004
    8000617c:	00d787b3          	add	a5,a5,a3
    80006180:	00c585b3          	add	a1,a1,a2
    80006184:	00371693          	slli	a3,a4,0x3
    80006188:	00006717          	auipc	a4,0x6
    8000618c:	86870713          	addi	a4,a4,-1944 # 8000b9f0 <timer_scratch>
    80006190:	00b7b023          	sd	a1,0(a5)
    80006194:	00d70733          	add	a4,a4,a3
    80006198:	00f73c23          	sd	a5,24(a4)
    8000619c:	02c73023          	sd	a2,32(a4)
    800061a0:	34071073          	csrw	mscratch,a4
    800061a4:	00000797          	auipc	a5,0x0
    800061a8:	6ec78793          	addi	a5,a5,1772 # 80006890 <timervec>
    800061ac:	30579073          	csrw	mtvec,a5
    800061b0:	300027f3          	csrr	a5,mstatus
    800061b4:	0087e793          	ori	a5,a5,8
    800061b8:	30079073          	csrw	mstatus,a5
    800061bc:	304027f3          	csrr	a5,mie
    800061c0:	0807e793          	ori	a5,a5,128
    800061c4:	30479073          	csrw	mie,a5
    800061c8:	f14027f3          	csrr	a5,mhartid
    800061cc:	0007879b          	sext.w	a5,a5
    800061d0:	00078213          	mv	tp,a5
    800061d4:	30200073          	mret
    800061d8:	00813403          	ld	s0,8(sp)
    800061dc:	01010113          	addi	sp,sp,16
    800061e0:	00008067          	ret

00000000800061e4 <timerinit>:
    800061e4:	ff010113          	addi	sp,sp,-16
    800061e8:	00813423          	sd	s0,8(sp)
    800061ec:	01010413          	addi	s0,sp,16
    800061f0:	f14027f3          	csrr	a5,mhartid
    800061f4:	0200c737          	lui	a4,0x200c
    800061f8:	ff873583          	ld	a1,-8(a4) # 200bff8 <_entry-0x7dff4008>
    800061fc:	0007869b          	sext.w	a3,a5
    80006200:	00269713          	slli	a4,a3,0x2
    80006204:	000f4637          	lui	a2,0xf4
    80006208:	24060613          	addi	a2,a2,576 # f4240 <_entry-0x7ff0bdc0>
    8000620c:	00d70733          	add	a4,a4,a3
    80006210:	0037979b          	slliw	a5,a5,0x3
    80006214:	020046b7          	lui	a3,0x2004
    80006218:	00d787b3          	add	a5,a5,a3
    8000621c:	00c585b3          	add	a1,a1,a2
    80006220:	00371693          	slli	a3,a4,0x3
    80006224:	00005717          	auipc	a4,0x5
    80006228:	7cc70713          	addi	a4,a4,1996 # 8000b9f0 <timer_scratch>
    8000622c:	00b7b023          	sd	a1,0(a5)
    80006230:	00d70733          	add	a4,a4,a3
    80006234:	00f73c23          	sd	a5,24(a4)
    80006238:	02c73023          	sd	a2,32(a4)
    8000623c:	34071073          	csrw	mscratch,a4
    80006240:	00000797          	auipc	a5,0x0
    80006244:	65078793          	addi	a5,a5,1616 # 80006890 <timervec>
    80006248:	30579073          	csrw	mtvec,a5
    8000624c:	300027f3          	csrr	a5,mstatus
    80006250:	0087e793          	ori	a5,a5,8
    80006254:	30079073          	csrw	mstatus,a5
    80006258:	304027f3          	csrr	a5,mie
    8000625c:	0807e793          	ori	a5,a5,128
    80006260:	30479073          	csrw	mie,a5
    80006264:	00813403          	ld	s0,8(sp)
    80006268:	01010113          	addi	sp,sp,16
    8000626c:	00008067          	ret

0000000080006270 <system_main>:
    80006270:	fe010113          	addi	sp,sp,-32
    80006274:	00813823          	sd	s0,16(sp)
    80006278:	00913423          	sd	s1,8(sp)
    8000627c:	00113c23          	sd	ra,24(sp)
    80006280:	02010413          	addi	s0,sp,32
    80006284:	00000097          	auipc	ra,0x0
    80006288:	0c4080e7          	jalr	196(ra) # 80006348 <cpuid>
    8000628c:	00005497          	auipc	s1,0x5
    80006290:	53448493          	addi	s1,s1,1332 # 8000b7c0 <started>
    80006294:	02050263          	beqz	a0,800062b8 <system_main+0x48>
    80006298:	0004a783          	lw	a5,0(s1)
    8000629c:	0007879b          	sext.w	a5,a5
    800062a0:	fe078ce3          	beqz	a5,80006298 <system_main+0x28>
    800062a4:	0ff0000f          	fence
    800062a8:	00003517          	auipc	a0,0x3
    800062ac:	53850513          	addi	a0,a0,1336 # 800097e0 <_ZTV9Semaphore+0x50>
    800062b0:	00001097          	auipc	ra,0x1
    800062b4:	a7c080e7          	jalr	-1412(ra) # 80006d2c <panic>
    800062b8:	00001097          	auipc	ra,0x1
    800062bc:	9d0080e7          	jalr	-1584(ra) # 80006c88 <consoleinit>
    800062c0:	00001097          	auipc	ra,0x1
    800062c4:	15c080e7          	jalr	348(ra) # 8000741c <printfinit>
    800062c8:	00003517          	auipc	a0,0x3
    800062cc:	19050513          	addi	a0,a0,400 # 80009458 <_ZTV8Consumer+0x168>
    800062d0:	00001097          	auipc	ra,0x1
    800062d4:	ab8080e7          	jalr	-1352(ra) # 80006d88 <__printf>
    800062d8:	00003517          	auipc	a0,0x3
    800062dc:	4d850513          	addi	a0,a0,1240 # 800097b0 <_ZTV9Semaphore+0x20>
    800062e0:	00001097          	auipc	ra,0x1
    800062e4:	aa8080e7          	jalr	-1368(ra) # 80006d88 <__printf>
    800062e8:	00003517          	auipc	a0,0x3
    800062ec:	17050513          	addi	a0,a0,368 # 80009458 <_ZTV8Consumer+0x168>
    800062f0:	00001097          	auipc	ra,0x1
    800062f4:	a98080e7          	jalr	-1384(ra) # 80006d88 <__printf>
    800062f8:	00001097          	auipc	ra,0x1
    800062fc:	4b0080e7          	jalr	1200(ra) # 800077a8 <kinit>
    80006300:	00000097          	auipc	ra,0x0
    80006304:	148080e7          	jalr	328(ra) # 80006448 <trapinit>
    80006308:	00000097          	auipc	ra,0x0
    8000630c:	16c080e7          	jalr	364(ra) # 80006474 <trapinithart>
    80006310:	00000097          	auipc	ra,0x0
    80006314:	5c0080e7          	jalr	1472(ra) # 800068d0 <plicinit>
    80006318:	00000097          	auipc	ra,0x0
    8000631c:	5e0080e7          	jalr	1504(ra) # 800068f8 <plicinithart>
    80006320:	00000097          	auipc	ra,0x0
    80006324:	078080e7          	jalr	120(ra) # 80006398 <userinit>
    80006328:	0ff0000f          	fence
    8000632c:	00100793          	li	a5,1
    80006330:	00003517          	auipc	a0,0x3
    80006334:	49850513          	addi	a0,a0,1176 # 800097c8 <_ZTV9Semaphore+0x38>
    80006338:	00f4a023          	sw	a5,0(s1)
    8000633c:	00001097          	auipc	ra,0x1
    80006340:	a4c080e7          	jalr	-1460(ra) # 80006d88 <__printf>
    80006344:	0000006f          	j	80006344 <system_main+0xd4>

0000000080006348 <cpuid>:
    80006348:	ff010113          	addi	sp,sp,-16
    8000634c:	00813423          	sd	s0,8(sp)
    80006350:	01010413          	addi	s0,sp,16
    80006354:	00020513          	mv	a0,tp
    80006358:	00813403          	ld	s0,8(sp)
    8000635c:	0005051b          	sext.w	a0,a0
    80006360:	01010113          	addi	sp,sp,16
    80006364:	00008067          	ret

0000000080006368 <mycpu>:
    80006368:	ff010113          	addi	sp,sp,-16
    8000636c:	00813423          	sd	s0,8(sp)
    80006370:	01010413          	addi	s0,sp,16
    80006374:	00020793          	mv	a5,tp
    80006378:	00813403          	ld	s0,8(sp)
    8000637c:	0007879b          	sext.w	a5,a5
    80006380:	00779793          	slli	a5,a5,0x7
    80006384:	00006517          	auipc	a0,0x6
    80006388:	69c50513          	addi	a0,a0,1692 # 8000ca20 <cpus>
    8000638c:	00f50533          	add	a0,a0,a5
    80006390:	01010113          	addi	sp,sp,16
    80006394:	00008067          	ret

0000000080006398 <userinit>:
    80006398:	ff010113          	addi	sp,sp,-16
    8000639c:	00813423          	sd	s0,8(sp)
    800063a0:	01010413          	addi	s0,sp,16
    800063a4:	00813403          	ld	s0,8(sp)
    800063a8:	01010113          	addi	sp,sp,16
    800063ac:	00000317          	auipc	t1,0x0
    800063b0:	c9c30067          	jr	-868(t1) # 80006048 <main>

00000000800063b4 <either_copyout>:
    800063b4:	ff010113          	addi	sp,sp,-16
    800063b8:	00813023          	sd	s0,0(sp)
    800063bc:	00113423          	sd	ra,8(sp)
    800063c0:	01010413          	addi	s0,sp,16
    800063c4:	02051663          	bnez	a0,800063f0 <either_copyout+0x3c>
    800063c8:	00058513          	mv	a0,a1
    800063cc:	00060593          	mv	a1,a2
    800063d0:	0006861b          	sext.w	a2,a3
    800063d4:	00002097          	auipc	ra,0x2
    800063d8:	c60080e7          	jalr	-928(ra) # 80008034 <__memmove>
    800063dc:	00813083          	ld	ra,8(sp)
    800063e0:	00013403          	ld	s0,0(sp)
    800063e4:	00000513          	li	a0,0
    800063e8:	01010113          	addi	sp,sp,16
    800063ec:	00008067          	ret
    800063f0:	00003517          	auipc	a0,0x3
    800063f4:	41850513          	addi	a0,a0,1048 # 80009808 <_ZTV9Semaphore+0x78>
    800063f8:	00001097          	auipc	ra,0x1
    800063fc:	934080e7          	jalr	-1740(ra) # 80006d2c <panic>

0000000080006400 <either_copyin>:
    80006400:	ff010113          	addi	sp,sp,-16
    80006404:	00813023          	sd	s0,0(sp)
    80006408:	00113423          	sd	ra,8(sp)
    8000640c:	01010413          	addi	s0,sp,16
    80006410:	02059463          	bnez	a1,80006438 <either_copyin+0x38>
    80006414:	00060593          	mv	a1,a2
    80006418:	0006861b          	sext.w	a2,a3
    8000641c:	00002097          	auipc	ra,0x2
    80006420:	c18080e7          	jalr	-1000(ra) # 80008034 <__memmove>
    80006424:	00813083          	ld	ra,8(sp)
    80006428:	00013403          	ld	s0,0(sp)
    8000642c:	00000513          	li	a0,0
    80006430:	01010113          	addi	sp,sp,16
    80006434:	00008067          	ret
    80006438:	00003517          	auipc	a0,0x3
    8000643c:	3f850513          	addi	a0,a0,1016 # 80009830 <_ZTV9Semaphore+0xa0>
    80006440:	00001097          	auipc	ra,0x1
    80006444:	8ec080e7          	jalr	-1812(ra) # 80006d2c <panic>

0000000080006448 <trapinit>:
    80006448:	ff010113          	addi	sp,sp,-16
    8000644c:	00813423          	sd	s0,8(sp)
    80006450:	01010413          	addi	s0,sp,16
    80006454:	00813403          	ld	s0,8(sp)
    80006458:	00003597          	auipc	a1,0x3
    8000645c:	40058593          	addi	a1,a1,1024 # 80009858 <_ZTV9Semaphore+0xc8>
    80006460:	00006517          	auipc	a0,0x6
    80006464:	64050513          	addi	a0,a0,1600 # 8000caa0 <tickslock>
    80006468:	01010113          	addi	sp,sp,16
    8000646c:	00001317          	auipc	t1,0x1
    80006470:	5cc30067          	jr	1484(t1) # 80007a38 <initlock>

0000000080006474 <trapinithart>:
    80006474:	ff010113          	addi	sp,sp,-16
    80006478:	00813423          	sd	s0,8(sp)
    8000647c:	01010413          	addi	s0,sp,16
    80006480:	00000797          	auipc	a5,0x0
    80006484:	30078793          	addi	a5,a5,768 # 80006780 <kernelvec>
    80006488:	10579073          	csrw	stvec,a5
    8000648c:	00813403          	ld	s0,8(sp)
    80006490:	01010113          	addi	sp,sp,16
    80006494:	00008067          	ret

0000000080006498 <usertrap>:
    80006498:	ff010113          	addi	sp,sp,-16
    8000649c:	00813423          	sd	s0,8(sp)
    800064a0:	01010413          	addi	s0,sp,16
    800064a4:	00813403          	ld	s0,8(sp)
    800064a8:	01010113          	addi	sp,sp,16
    800064ac:	00008067          	ret

00000000800064b0 <usertrapret>:
    800064b0:	ff010113          	addi	sp,sp,-16
    800064b4:	00813423          	sd	s0,8(sp)
    800064b8:	01010413          	addi	s0,sp,16
    800064bc:	00813403          	ld	s0,8(sp)
    800064c0:	01010113          	addi	sp,sp,16
    800064c4:	00008067          	ret

00000000800064c8 <kerneltrap>:
    800064c8:	fe010113          	addi	sp,sp,-32
    800064cc:	00813823          	sd	s0,16(sp)
    800064d0:	00113c23          	sd	ra,24(sp)
    800064d4:	00913423          	sd	s1,8(sp)
    800064d8:	02010413          	addi	s0,sp,32
    800064dc:	142025f3          	csrr	a1,scause
    800064e0:	100027f3          	csrr	a5,sstatus
    800064e4:	0027f793          	andi	a5,a5,2
    800064e8:	10079c63          	bnez	a5,80006600 <kerneltrap+0x138>
    800064ec:	142027f3          	csrr	a5,scause
    800064f0:	0207ce63          	bltz	a5,8000652c <kerneltrap+0x64>
    800064f4:	00003517          	auipc	a0,0x3
    800064f8:	3ac50513          	addi	a0,a0,940 # 800098a0 <_ZTV9Semaphore+0x110>
    800064fc:	00001097          	auipc	ra,0x1
    80006500:	88c080e7          	jalr	-1908(ra) # 80006d88 <__printf>
    80006504:	141025f3          	csrr	a1,sepc
    80006508:	14302673          	csrr	a2,stval
    8000650c:	00003517          	auipc	a0,0x3
    80006510:	3a450513          	addi	a0,a0,932 # 800098b0 <_ZTV9Semaphore+0x120>
    80006514:	00001097          	auipc	ra,0x1
    80006518:	874080e7          	jalr	-1932(ra) # 80006d88 <__printf>
    8000651c:	00003517          	auipc	a0,0x3
    80006520:	3ac50513          	addi	a0,a0,940 # 800098c8 <_ZTV9Semaphore+0x138>
    80006524:	00001097          	auipc	ra,0x1
    80006528:	808080e7          	jalr	-2040(ra) # 80006d2c <panic>
    8000652c:	0ff7f713          	andi	a4,a5,255
    80006530:	00900693          	li	a3,9
    80006534:	04d70063          	beq	a4,a3,80006574 <kerneltrap+0xac>
    80006538:	fff00713          	li	a4,-1
    8000653c:	03f71713          	slli	a4,a4,0x3f
    80006540:	00170713          	addi	a4,a4,1
    80006544:	fae798e3          	bne	a5,a4,800064f4 <kerneltrap+0x2c>
    80006548:	00000097          	auipc	ra,0x0
    8000654c:	e00080e7          	jalr	-512(ra) # 80006348 <cpuid>
    80006550:	06050663          	beqz	a0,800065bc <kerneltrap+0xf4>
    80006554:	144027f3          	csrr	a5,sip
    80006558:	ffd7f793          	andi	a5,a5,-3
    8000655c:	14479073          	csrw	sip,a5
    80006560:	01813083          	ld	ra,24(sp)
    80006564:	01013403          	ld	s0,16(sp)
    80006568:	00813483          	ld	s1,8(sp)
    8000656c:	02010113          	addi	sp,sp,32
    80006570:	00008067          	ret
    80006574:	00000097          	auipc	ra,0x0
    80006578:	3d0080e7          	jalr	976(ra) # 80006944 <plic_claim>
    8000657c:	00a00793          	li	a5,10
    80006580:	00050493          	mv	s1,a0
    80006584:	06f50863          	beq	a0,a5,800065f4 <kerneltrap+0x12c>
    80006588:	fc050ce3          	beqz	a0,80006560 <kerneltrap+0x98>
    8000658c:	00050593          	mv	a1,a0
    80006590:	00003517          	auipc	a0,0x3
    80006594:	2f050513          	addi	a0,a0,752 # 80009880 <_ZTV9Semaphore+0xf0>
    80006598:	00000097          	auipc	ra,0x0
    8000659c:	7f0080e7          	jalr	2032(ra) # 80006d88 <__printf>
    800065a0:	01013403          	ld	s0,16(sp)
    800065a4:	01813083          	ld	ra,24(sp)
    800065a8:	00048513          	mv	a0,s1
    800065ac:	00813483          	ld	s1,8(sp)
    800065b0:	02010113          	addi	sp,sp,32
    800065b4:	00000317          	auipc	t1,0x0
    800065b8:	3c830067          	jr	968(t1) # 8000697c <plic_complete>
    800065bc:	00006517          	auipc	a0,0x6
    800065c0:	4e450513          	addi	a0,a0,1252 # 8000caa0 <tickslock>
    800065c4:	00001097          	auipc	ra,0x1
    800065c8:	498080e7          	jalr	1176(ra) # 80007a5c <acquire>
    800065cc:	00005717          	auipc	a4,0x5
    800065d0:	1f870713          	addi	a4,a4,504 # 8000b7c4 <ticks>
    800065d4:	00072783          	lw	a5,0(a4)
    800065d8:	00006517          	auipc	a0,0x6
    800065dc:	4c850513          	addi	a0,a0,1224 # 8000caa0 <tickslock>
    800065e0:	0017879b          	addiw	a5,a5,1
    800065e4:	00f72023          	sw	a5,0(a4)
    800065e8:	00001097          	auipc	ra,0x1
    800065ec:	540080e7          	jalr	1344(ra) # 80007b28 <release>
    800065f0:	f65ff06f          	j	80006554 <kerneltrap+0x8c>
    800065f4:	00001097          	auipc	ra,0x1
    800065f8:	09c080e7          	jalr	156(ra) # 80007690 <uartintr>
    800065fc:	fa5ff06f          	j	800065a0 <kerneltrap+0xd8>
    80006600:	00003517          	auipc	a0,0x3
    80006604:	26050513          	addi	a0,a0,608 # 80009860 <_ZTV9Semaphore+0xd0>
    80006608:	00000097          	auipc	ra,0x0
    8000660c:	724080e7          	jalr	1828(ra) # 80006d2c <panic>

0000000080006610 <clockintr>:
    80006610:	fe010113          	addi	sp,sp,-32
    80006614:	00813823          	sd	s0,16(sp)
    80006618:	00913423          	sd	s1,8(sp)
    8000661c:	00113c23          	sd	ra,24(sp)
    80006620:	02010413          	addi	s0,sp,32
    80006624:	00006497          	auipc	s1,0x6
    80006628:	47c48493          	addi	s1,s1,1148 # 8000caa0 <tickslock>
    8000662c:	00048513          	mv	a0,s1
    80006630:	00001097          	auipc	ra,0x1
    80006634:	42c080e7          	jalr	1068(ra) # 80007a5c <acquire>
    80006638:	00005717          	auipc	a4,0x5
    8000663c:	18c70713          	addi	a4,a4,396 # 8000b7c4 <ticks>
    80006640:	00072783          	lw	a5,0(a4)
    80006644:	01013403          	ld	s0,16(sp)
    80006648:	01813083          	ld	ra,24(sp)
    8000664c:	00048513          	mv	a0,s1
    80006650:	0017879b          	addiw	a5,a5,1
    80006654:	00813483          	ld	s1,8(sp)
    80006658:	00f72023          	sw	a5,0(a4)
    8000665c:	02010113          	addi	sp,sp,32
    80006660:	00001317          	auipc	t1,0x1
    80006664:	4c830067          	jr	1224(t1) # 80007b28 <release>

0000000080006668 <devintr>:
    80006668:	142027f3          	csrr	a5,scause
    8000666c:	00000513          	li	a0,0
    80006670:	0007c463          	bltz	a5,80006678 <devintr+0x10>
    80006674:	00008067          	ret
    80006678:	fe010113          	addi	sp,sp,-32
    8000667c:	00813823          	sd	s0,16(sp)
    80006680:	00113c23          	sd	ra,24(sp)
    80006684:	00913423          	sd	s1,8(sp)
    80006688:	02010413          	addi	s0,sp,32
    8000668c:	0ff7f713          	andi	a4,a5,255
    80006690:	00900693          	li	a3,9
    80006694:	04d70c63          	beq	a4,a3,800066ec <devintr+0x84>
    80006698:	fff00713          	li	a4,-1
    8000669c:	03f71713          	slli	a4,a4,0x3f
    800066a0:	00170713          	addi	a4,a4,1
    800066a4:	00e78c63          	beq	a5,a4,800066bc <devintr+0x54>
    800066a8:	01813083          	ld	ra,24(sp)
    800066ac:	01013403          	ld	s0,16(sp)
    800066b0:	00813483          	ld	s1,8(sp)
    800066b4:	02010113          	addi	sp,sp,32
    800066b8:	00008067          	ret
    800066bc:	00000097          	auipc	ra,0x0
    800066c0:	c8c080e7          	jalr	-884(ra) # 80006348 <cpuid>
    800066c4:	06050663          	beqz	a0,80006730 <devintr+0xc8>
    800066c8:	144027f3          	csrr	a5,sip
    800066cc:	ffd7f793          	andi	a5,a5,-3
    800066d0:	14479073          	csrw	sip,a5
    800066d4:	01813083          	ld	ra,24(sp)
    800066d8:	01013403          	ld	s0,16(sp)
    800066dc:	00813483          	ld	s1,8(sp)
    800066e0:	00200513          	li	a0,2
    800066e4:	02010113          	addi	sp,sp,32
    800066e8:	00008067          	ret
    800066ec:	00000097          	auipc	ra,0x0
    800066f0:	258080e7          	jalr	600(ra) # 80006944 <plic_claim>
    800066f4:	00a00793          	li	a5,10
    800066f8:	00050493          	mv	s1,a0
    800066fc:	06f50663          	beq	a0,a5,80006768 <devintr+0x100>
    80006700:	00100513          	li	a0,1
    80006704:	fa0482e3          	beqz	s1,800066a8 <devintr+0x40>
    80006708:	00048593          	mv	a1,s1
    8000670c:	00003517          	auipc	a0,0x3
    80006710:	17450513          	addi	a0,a0,372 # 80009880 <_ZTV9Semaphore+0xf0>
    80006714:	00000097          	auipc	ra,0x0
    80006718:	674080e7          	jalr	1652(ra) # 80006d88 <__printf>
    8000671c:	00048513          	mv	a0,s1
    80006720:	00000097          	auipc	ra,0x0
    80006724:	25c080e7          	jalr	604(ra) # 8000697c <plic_complete>
    80006728:	00100513          	li	a0,1
    8000672c:	f7dff06f          	j	800066a8 <devintr+0x40>
    80006730:	00006517          	auipc	a0,0x6
    80006734:	37050513          	addi	a0,a0,880 # 8000caa0 <tickslock>
    80006738:	00001097          	auipc	ra,0x1
    8000673c:	324080e7          	jalr	804(ra) # 80007a5c <acquire>
    80006740:	00005717          	auipc	a4,0x5
    80006744:	08470713          	addi	a4,a4,132 # 8000b7c4 <ticks>
    80006748:	00072783          	lw	a5,0(a4)
    8000674c:	00006517          	auipc	a0,0x6
    80006750:	35450513          	addi	a0,a0,852 # 8000caa0 <tickslock>
    80006754:	0017879b          	addiw	a5,a5,1
    80006758:	00f72023          	sw	a5,0(a4)
    8000675c:	00001097          	auipc	ra,0x1
    80006760:	3cc080e7          	jalr	972(ra) # 80007b28 <release>
    80006764:	f65ff06f          	j	800066c8 <devintr+0x60>
    80006768:	00001097          	auipc	ra,0x1
    8000676c:	f28080e7          	jalr	-216(ra) # 80007690 <uartintr>
    80006770:	fadff06f          	j	8000671c <devintr+0xb4>
	...

0000000080006780 <kernelvec>:
    80006780:	f0010113          	addi	sp,sp,-256
    80006784:	00113023          	sd	ra,0(sp)
    80006788:	00213423          	sd	sp,8(sp)
    8000678c:	00313823          	sd	gp,16(sp)
    80006790:	00413c23          	sd	tp,24(sp)
    80006794:	02513023          	sd	t0,32(sp)
    80006798:	02613423          	sd	t1,40(sp)
    8000679c:	02713823          	sd	t2,48(sp)
    800067a0:	02813c23          	sd	s0,56(sp)
    800067a4:	04913023          	sd	s1,64(sp)
    800067a8:	04a13423          	sd	a0,72(sp)
    800067ac:	04b13823          	sd	a1,80(sp)
    800067b0:	04c13c23          	sd	a2,88(sp)
    800067b4:	06d13023          	sd	a3,96(sp)
    800067b8:	06e13423          	sd	a4,104(sp)
    800067bc:	06f13823          	sd	a5,112(sp)
    800067c0:	07013c23          	sd	a6,120(sp)
    800067c4:	09113023          	sd	a7,128(sp)
    800067c8:	09213423          	sd	s2,136(sp)
    800067cc:	09313823          	sd	s3,144(sp)
    800067d0:	09413c23          	sd	s4,152(sp)
    800067d4:	0b513023          	sd	s5,160(sp)
    800067d8:	0b613423          	sd	s6,168(sp)
    800067dc:	0b713823          	sd	s7,176(sp)
    800067e0:	0b813c23          	sd	s8,184(sp)
    800067e4:	0d913023          	sd	s9,192(sp)
    800067e8:	0da13423          	sd	s10,200(sp)
    800067ec:	0db13823          	sd	s11,208(sp)
    800067f0:	0dc13c23          	sd	t3,216(sp)
    800067f4:	0fd13023          	sd	t4,224(sp)
    800067f8:	0fe13423          	sd	t5,232(sp)
    800067fc:	0ff13823          	sd	t6,240(sp)
    80006800:	cc9ff0ef          	jal	ra,800064c8 <kerneltrap>
    80006804:	00013083          	ld	ra,0(sp)
    80006808:	00813103          	ld	sp,8(sp)
    8000680c:	01013183          	ld	gp,16(sp)
    80006810:	02013283          	ld	t0,32(sp)
    80006814:	02813303          	ld	t1,40(sp)
    80006818:	03013383          	ld	t2,48(sp)
    8000681c:	03813403          	ld	s0,56(sp)
    80006820:	04013483          	ld	s1,64(sp)
    80006824:	04813503          	ld	a0,72(sp)
    80006828:	05013583          	ld	a1,80(sp)
    8000682c:	05813603          	ld	a2,88(sp)
    80006830:	06013683          	ld	a3,96(sp)
    80006834:	06813703          	ld	a4,104(sp)
    80006838:	07013783          	ld	a5,112(sp)
    8000683c:	07813803          	ld	a6,120(sp)
    80006840:	08013883          	ld	a7,128(sp)
    80006844:	08813903          	ld	s2,136(sp)
    80006848:	09013983          	ld	s3,144(sp)
    8000684c:	09813a03          	ld	s4,152(sp)
    80006850:	0a013a83          	ld	s5,160(sp)
    80006854:	0a813b03          	ld	s6,168(sp)
    80006858:	0b013b83          	ld	s7,176(sp)
    8000685c:	0b813c03          	ld	s8,184(sp)
    80006860:	0c013c83          	ld	s9,192(sp)
    80006864:	0c813d03          	ld	s10,200(sp)
    80006868:	0d013d83          	ld	s11,208(sp)
    8000686c:	0d813e03          	ld	t3,216(sp)
    80006870:	0e013e83          	ld	t4,224(sp)
    80006874:	0e813f03          	ld	t5,232(sp)
    80006878:	0f013f83          	ld	t6,240(sp)
    8000687c:	10010113          	addi	sp,sp,256
    80006880:	10200073          	sret
    80006884:	00000013          	nop
    80006888:	00000013          	nop
    8000688c:	00000013          	nop

0000000080006890 <timervec>:
    80006890:	34051573          	csrrw	a0,mscratch,a0
    80006894:	00b53023          	sd	a1,0(a0)
    80006898:	00c53423          	sd	a2,8(a0)
    8000689c:	00d53823          	sd	a3,16(a0)
    800068a0:	01853583          	ld	a1,24(a0)
    800068a4:	02053603          	ld	a2,32(a0)
    800068a8:	0005b683          	ld	a3,0(a1)
    800068ac:	00c686b3          	add	a3,a3,a2
    800068b0:	00d5b023          	sd	a3,0(a1)
    800068b4:	00200593          	li	a1,2
    800068b8:	14459073          	csrw	sip,a1
    800068bc:	01053683          	ld	a3,16(a0)
    800068c0:	00853603          	ld	a2,8(a0)
    800068c4:	00053583          	ld	a1,0(a0)
    800068c8:	34051573          	csrrw	a0,mscratch,a0
    800068cc:	30200073          	mret

00000000800068d0 <plicinit>:
    800068d0:	ff010113          	addi	sp,sp,-16
    800068d4:	00813423          	sd	s0,8(sp)
    800068d8:	01010413          	addi	s0,sp,16
    800068dc:	00813403          	ld	s0,8(sp)
    800068e0:	0c0007b7          	lui	a5,0xc000
    800068e4:	00100713          	li	a4,1
    800068e8:	02e7a423          	sw	a4,40(a5) # c000028 <_entry-0x73ffffd8>
    800068ec:	00e7a223          	sw	a4,4(a5)
    800068f0:	01010113          	addi	sp,sp,16
    800068f4:	00008067          	ret

00000000800068f8 <plicinithart>:
    800068f8:	ff010113          	addi	sp,sp,-16
    800068fc:	00813023          	sd	s0,0(sp)
    80006900:	00113423          	sd	ra,8(sp)
    80006904:	01010413          	addi	s0,sp,16
    80006908:	00000097          	auipc	ra,0x0
    8000690c:	a40080e7          	jalr	-1472(ra) # 80006348 <cpuid>
    80006910:	0085171b          	slliw	a4,a0,0x8
    80006914:	0c0027b7          	lui	a5,0xc002
    80006918:	00e787b3          	add	a5,a5,a4
    8000691c:	40200713          	li	a4,1026
    80006920:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>
    80006924:	00813083          	ld	ra,8(sp)
    80006928:	00013403          	ld	s0,0(sp)
    8000692c:	00d5151b          	slliw	a0,a0,0xd
    80006930:	0c2017b7          	lui	a5,0xc201
    80006934:	00a78533          	add	a0,a5,a0
    80006938:	00052023          	sw	zero,0(a0)
    8000693c:	01010113          	addi	sp,sp,16
    80006940:	00008067          	ret

0000000080006944 <plic_claim>:
    80006944:	ff010113          	addi	sp,sp,-16
    80006948:	00813023          	sd	s0,0(sp)
    8000694c:	00113423          	sd	ra,8(sp)
    80006950:	01010413          	addi	s0,sp,16
    80006954:	00000097          	auipc	ra,0x0
    80006958:	9f4080e7          	jalr	-1548(ra) # 80006348 <cpuid>
    8000695c:	00813083          	ld	ra,8(sp)
    80006960:	00013403          	ld	s0,0(sp)
    80006964:	00d5151b          	slliw	a0,a0,0xd
    80006968:	0c2017b7          	lui	a5,0xc201
    8000696c:	00a78533          	add	a0,a5,a0
    80006970:	00452503          	lw	a0,4(a0)
    80006974:	01010113          	addi	sp,sp,16
    80006978:	00008067          	ret

000000008000697c <plic_complete>:
    8000697c:	fe010113          	addi	sp,sp,-32
    80006980:	00813823          	sd	s0,16(sp)
    80006984:	00913423          	sd	s1,8(sp)
    80006988:	00113c23          	sd	ra,24(sp)
    8000698c:	02010413          	addi	s0,sp,32
    80006990:	00050493          	mv	s1,a0
    80006994:	00000097          	auipc	ra,0x0
    80006998:	9b4080e7          	jalr	-1612(ra) # 80006348 <cpuid>
    8000699c:	01813083          	ld	ra,24(sp)
    800069a0:	01013403          	ld	s0,16(sp)
    800069a4:	00d5179b          	slliw	a5,a0,0xd
    800069a8:	0c201737          	lui	a4,0xc201
    800069ac:	00f707b3          	add	a5,a4,a5
    800069b0:	0097a223          	sw	s1,4(a5) # c201004 <_entry-0x73dfeffc>
    800069b4:	00813483          	ld	s1,8(sp)
    800069b8:	02010113          	addi	sp,sp,32
    800069bc:	00008067          	ret

00000000800069c0 <consolewrite>:
    800069c0:	fb010113          	addi	sp,sp,-80
    800069c4:	04813023          	sd	s0,64(sp)
    800069c8:	04113423          	sd	ra,72(sp)
    800069cc:	02913c23          	sd	s1,56(sp)
    800069d0:	03213823          	sd	s2,48(sp)
    800069d4:	03313423          	sd	s3,40(sp)
    800069d8:	03413023          	sd	s4,32(sp)
    800069dc:	01513c23          	sd	s5,24(sp)
    800069e0:	05010413          	addi	s0,sp,80
    800069e4:	06c05c63          	blez	a2,80006a5c <consolewrite+0x9c>
    800069e8:	00060993          	mv	s3,a2
    800069ec:	00050a13          	mv	s4,a0
    800069f0:	00058493          	mv	s1,a1
    800069f4:	00000913          	li	s2,0
    800069f8:	fff00a93          	li	s5,-1
    800069fc:	01c0006f          	j	80006a18 <consolewrite+0x58>
    80006a00:	fbf44503          	lbu	a0,-65(s0)
    80006a04:	0019091b          	addiw	s2,s2,1
    80006a08:	00148493          	addi	s1,s1,1
    80006a0c:	00001097          	auipc	ra,0x1
    80006a10:	a9c080e7          	jalr	-1380(ra) # 800074a8 <uartputc>
    80006a14:	03298063          	beq	s3,s2,80006a34 <consolewrite+0x74>
    80006a18:	00048613          	mv	a2,s1
    80006a1c:	00100693          	li	a3,1
    80006a20:	000a0593          	mv	a1,s4
    80006a24:	fbf40513          	addi	a0,s0,-65
    80006a28:	00000097          	auipc	ra,0x0
    80006a2c:	9d8080e7          	jalr	-1576(ra) # 80006400 <either_copyin>
    80006a30:	fd5518e3          	bne	a0,s5,80006a00 <consolewrite+0x40>
    80006a34:	04813083          	ld	ra,72(sp)
    80006a38:	04013403          	ld	s0,64(sp)
    80006a3c:	03813483          	ld	s1,56(sp)
    80006a40:	02813983          	ld	s3,40(sp)
    80006a44:	02013a03          	ld	s4,32(sp)
    80006a48:	01813a83          	ld	s5,24(sp)
    80006a4c:	00090513          	mv	a0,s2
    80006a50:	03013903          	ld	s2,48(sp)
    80006a54:	05010113          	addi	sp,sp,80
    80006a58:	00008067          	ret
    80006a5c:	00000913          	li	s2,0
    80006a60:	fd5ff06f          	j	80006a34 <consolewrite+0x74>

0000000080006a64 <consoleread>:
    80006a64:	f9010113          	addi	sp,sp,-112
    80006a68:	06813023          	sd	s0,96(sp)
    80006a6c:	04913c23          	sd	s1,88(sp)
    80006a70:	05213823          	sd	s2,80(sp)
    80006a74:	05313423          	sd	s3,72(sp)
    80006a78:	05413023          	sd	s4,64(sp)
    80006a7c:	03513c23          	sd	s5,56(sp)
    80006a80:	03613823          	sd	s6,48(sp)
    80006a84:	03713423          	sd	s7,40(sp)
    80006a88:	03813023          	sd	s8,32(sp)
    80006a8c:	06113423          	sd	ra,104(sp)
    80006a90:	01913c23          	sd	s9,24(sp)
    80006a94:	07010413          	addi	s0,sp,112
    80006a98:	00060b93          	mv	s7,a2
    80006a9c:	00050913          	mv	s2,a0
    80006aa0:	00058c13          	mv	s8,a1
    80006aa4:	00060b1b          	sext.w	s6,a2
    80006aa8:	00006497          	auipc	s1,0x6
    80006aac:	02048493          	addi	s1,s1,32 # 8000cac8 <cons>
    80006ab0:	00400993          	li	s3,4
    80006ab4:	fff00a13          	li	s4,-1
    80006ab8:	00a00a93          	li	s5,10
    80006abc:	05705e63          	blez	s7,80006b18 <consoleread+0xb4>
    80006ac0:	09c4a703          	lw	a4,156(s1)
    80006ac4:	0984a783          	lw	a5,152(s1)
    80006ac8:	0007071b          	sext.w	a4,a4
    80006acc:	08e78463          	beq	a5,a4,80006b54 <consoleread+0xf0>
    80006ad0:	07f7f713          	andi	a4,a5,127
    80006ad4:	00e48733          	add	a4,s1,a4
    80006ad8:	01874703          	lbu	a4,24(a4) # c201018 <_entry-0x73dfefe8>
    80006adc:	0017869b          	addiw	a3,a5,1
    80006ae0:	08d4ac23          	sw	a3,152(s1)
    80006ae4:	00070c9b          	sext.w	s9,a4
    80006ae8:	0b370663          	beq	a4,s3,80006b94 <consoleread+0x130>
    80006aec:	00100693          	li	a3,1
    80006af0:	f9f40613          	addi	a2,s0,-97
    80006af4:	000c0593          	mv	a1,s8
    80006af8:	00090513          	mv	a0,s2
    80006afc:	f8e40fa3          	sb	a4,-97(s0)
    80006b00:	00000097          	auipc	ra,0x0
    80006b04:	8b4080e7          	jalr	-1868(ra) # 800063b4 <either_copyout>
    80006b08:	01450863          	beq	a0,s4,80006b18 <consoleread+0xb4>
    80006b0c:	001c0c13          	addi	s8,s8,1
    80006b10:	fffb8b9b          	addiw	s7,s7,-1
    80006b14:	fb5c94e3          	bne	s9,s5,80006abc <consoleread+0x58>
    80006b18:	000b851b          	sext.w	a0,s7
    80006b1c:	06813083          	ld	ra,104(sp)
    80006b20:	06013403          	ld	s0,96(sp)
    80006b24:	05813483          	ld	s1,88(sp)
    80006b28:	05013903          	ld	s2,80(sp)
    80006b2c:	04813983          	ld	s3,72(sp)
    80006b30:	04013a03          	ld	s4,64(sp)
    80006b34:	03813a83          	ld	s5,56(sp)
    80006b38:	02813b83          	ld	s7,40(sp)
    80006b3c:	02013c03          	ld	s8,32(sp)
    80006b40:	01813c83          	ld	s9,24(sp)
    80006b44:	40ab053b          	subw	a0,s6,a0
    80006b48:	03013b03          	ld	s6,48(sp)
    80006b4c:	07010113          	addi	sp,sp,112
    80006b50:	00008067          	ret
    80006b54:	00001097          	auipc	ra,0x1
    80006b58:	1d8080e7          	jalr	472(ra) # 80007d2c <push_on>
    80006b5c:	0984a703          	lw	a4,152(s1)
    80006b60:	09c4a783          	lw	a5,156(s1)
    80006b64:	0007879b          	sext.w	a5,a5
    80006b68:	fef70ce3          	beq	a4,a5,80006b60 <consoleread+0xfc>
    80006b6c:	00001097          	auipc	ra,0x1
    80006b70:	234080e7          	jalr	564(ra) # 80007da0 <pop_on>
    80006b74:	0984a783          	lw	a5,152(s1)
    80006b78:	07f7f713          	andi	a4,a5,127
    80006b7c:	00e48733          	add	a4,s1,a4
    80006b80:	01874703          	lbu	a4,24(a4)
    80006b84:	0017869b          	addiw	a3,a5,1
    80006b88:	08d4ac23          	sw	a3,152(s1)
    80006b8c:	00070c9b          	sext.w	s9,a4
    80006b90:	f5371ee3          	bne	a4,s3,80006aec <consoleread+0x88>
    80006b94:	000b851b          	sext.w	a0,s7
    80006b98:	f96bf2e3          	bgeu	s7,s6,80006b1c <consoleread+0xb8>
    80006b9c:	08f4ac23          	sw	a5,152(s1)
    80006ba0:	f7dff06f          	j	80006b1c <consoleread+0xb8>

0000000080006ba4 <consputc>:
    80006ba4:	10000793          	li	a5,256
    80006ba8:	00f50663          	beq	a0,a5,80006bb4 <consputc+0x10>
    80006bac:	00001317          	auipc	t1,0x1
    80006bb0:	9f430067          	jr	-1548(t1) # 800075a0 <uartputc_sync>
    80006bb4:	ff010113          	addi	sp,sp,-16
    80006bb8:	00113423          	sd	ra,8(sp)
    80006bbc:	00813023          	sd	s0,0(sp)
    80006bc0:	01010413          	addi	s0,sp,16
    80006bc4:	00800513          	li	a0,8
    80006bc8:	00001097          	auipc	ra,0x1
    80006bcc:	9d8080e7          	jalr	-1576(ra) # 800075a0 <uartputc_sync>
    80006bd0:	02000513          	li	a0,32
    80006bd4:	00001097          	auipc	ra,0x1
    80006bd8:	9cc080e7          	jalr	-1588(ra) # 800075a0 <uartputc_sync>
    80006bdc:	00013403          	ld	s0,0(sp)
    80006be0:	00813083          	ld	ra,8(sp)
    80006be4:	00800513          	li	a0,8
    80006be8:	01010113          	addi	sp,sp,16
    80006bec:	00001317          	auipc	t1,0x1
    80006bf0:	9b430067          	jr	-1612(t1) # 800075a0 <uartputc_sync>

0000000080006bf4 <consoleintr>:
    80006bf4:	fe010113          	addi	sp,sp,-32
    80006bf8:	00813823          	sd	s0,16(sp)
    80006bfc:	00913423          	sd	s1,8(sp)
    80006c00:	01213023          	sd	s2,0(sp)
    80006c04:	00113c23          	sd	ra,24(sp)
    80006c08:	02010413          	addi	s0,sp,32
    80006c0c:	00006917          	auipc	s2,0x6
    80006c10:	ebc90913          	addi	s2,s2,-324 # 8000cac8 <cons>
    80006c14:	00050493          	mv	s1,a0
    80006c18:	00090513          	mv	a0,s2
    80006c1c:	00001097          	auipc	ra,0x1
    80006c20:	e40080e7          	jalr	-448(ra) # 80007a5c <acquire>
    80006c24:	02048c63          	beqz	s1,80006c5c <consoleintr+0x68>
    80006c28:	0a092783          	lw	a5,160(s2)
    80006c2c:	09892703          	lw	a4,152(s2)
    80006c30:	07f00693          	li	a3,127
    80006c34:	40e7873b          	subw	a4,a5,a4
    80006c38:	02e6e263          	bltu	a3,a4,80006c5c <consoleintr+0x68>
    80006c3c:	00d00713          	li	a4,13
    80006c40:	04e48063          	beq	s1,a4,80006c80 <consoleintr+0x8c>
    80006c44:	07f7f713          	andi	a4,a5,127
    80006c48:	00e90733          	add	a4,s2,a4
    80006c4c:	0017879b          	addiw	a5,a5,1
    80006c50:	0af92023          	sw	a5,160(s2)
    80006c54:	00970c23          	sb	s1,24(a4)
    80006c58:	08f92e23          	sw	a5,156(s2)
    80006c5c:	01013403          	ld	s0,16(sp)
    80006c60:	01813083          	ld	ra,24(sp)
    80006c64:	00813483          	ld	s1,8(sp)
    80006c68:	00013903          	ld	s2,0(sp)
    80006c6c:	00006517          	auipc	a0,0x6
    80006c70:	e5c50513          	addi	a0,a0,-420 # 8000cac8 <cons>
    80006c74:	02010113          	addi	sp,sp,32
    80006c78:	00001317          	auipc	t1,0x1
    80006c7c:	eb030067          	jr	-336(t1) # 80007b28 <release>
    80006c80:	00a00493          	li	s1,10
    80006c84:	fc1ff06f          	j	80006c44 <consoleintr+0x50>

0000000080006c88 <consoleinit>:
    80006c88:	fe010113          	addi	sp,sp,-32
    80006c8c:	00113c23          	sd	ra,24(sp)
    80006c90:	00813823          	sd	s0,16(sp)
    80006c94:	00913423          	sd	s1,8(sp)
    80006c98:	02010413          	addi	s0,sp,32
    80006c9c:	00006497          	auipc	s1,0x6
    80006ca0:	e2c48493          	addi	s1,s1,-468 # 8000cac8 <cons>
    80006ca4:	00048513          	mv	a0,s1
    80006ca8:	00003597          	auipc	a1,0x3
    80006cac:	c3058593          	addi	a1,a1,-976 # 800098d8 <_ZTV9Semaphore+0x148>
    80006cb0:	00001097          	auipc	ra,0x1
    80006cb4:	d88080e7          	jalr	-632(ra) # 80007a38 <initlock>
    80006cb8:	00000097          	auipc	ra,0x0
    80006cbc:	7ac080e7          	jalr	1964(ra) # 80007464 <uartinit>
    80006cc0:	01813083          	ld	ra,24(sp)
    80006cc4:	01013403          	ld	s0,16(sp)
    80006cc8:	00000797          	auipc	a5,0x0
    80006ccc:	d9c78793          	addi	a5,a5,-612 # 80006a64 <consoleread>
    80006cd0:	0af4bc23          	sd	a5,184(s1)
    80006cd4:	00000797          	auipc	a5,0x0
    80006cd8:	cec78793          	addi	a5,a5,-788 # 800069c0 <consolewrite>
    80006cdc:	0cf4b023          	sd	a5,192(s1)
    80006ce0:	00813483          	ld	s1,8(sp)
    80006ce4:	02010113          	addi	sp,sp,32
    80006ce8:	00008067          	ret

0000000080006cec <console_read>:
    80006cec:	ff010113          	addi	sp,sp,-16
    80006cf0:	00813423          	sd	s0,8(sp)
    80006cf4:	01010413          	addi	s0,sp,16
    80006cf8:	00813403          	ld	s0,8(sp)
    80006cfc:	00006317          	auipc	t1,0x6
    80006d00:	e8433303          	ld	t1,-380(t1) # 8000cb80 <devsw+0x10>
    80006d04:	01010113          	addi	sp,sp,16
    80006d08:	00030067          	jr	t1

0000000080006d0c <console_write>:
    80006d0c:	ff010113          	addi	sp,sp,-16
    80006d10:	00813423          	sd	s0,8(sp)
    80006d14:	01010413          	addi	s0,sp,16
    80006d18:	00813403          	ld	s0,8(sp)
    80006d1c:	00006317          	auipc	t1,0x6
    80006d20:	e6c33303          	ld	t1,-404(t1) # 8000cb88 <devsw+0x18>
    80006d24:	01010113          	addi	sp,sp,16
    80006d28:	00030067          	jr	t1

0000000080006d2c <panic>:
    80006d2c:	fe010113          	addi	sp,sp,-32
    80006d30:	00113c23          	sd	ra,24(sp)
    80006d34:	00813823          	sd	s0,16(sp)
    80006d38:	00913423          	sd	s1,8(sp)
    80006d3c:	02010413          	addi	s0,sp,32
    80006d40:	00050493          	mv	s1,a0
    80006d44:	00003517          	auipc	a0,0x3
    80006d48:	b9c50513          	addi	a0,a0,-1124 # 800098e0 <_ZTV9Semaphore+0x150>
    80006d4c:	00006797          	auipc	a5,0x6
    80006d50:	ec07ae23          	sw	zero,-292(a5) # 8000cc28 <pr+0x18>
    80006d54:	00000097          	auipc	ra,0x0
    80006d58:	034080e7          	jalr	52(ra) # 80006d88 <__printf>
    80006d5c:	00048513          	mv	a0,s1
    80006d60:	00000097          	auipc	ra,0x0
    80006d64:	028080e7          	jalr	40(ra) # 80006d88 <__printf>
    80006d68:	00002517          	auipc	a0,0x2
    80006d6c:	6f050513          	addi	a0,a0,1776 # 80009458 <_ZTV8Consumer+0x168>
    80006d70:	00000097          	auipc	ra,0x0
    80006d74:	018080e7          	jalr	24(ra) # 80006d88 <__printf>
    80006d78:	00100793          	li	a5,1
    80006d7c:	00005717          	auipc	a4,0x5
    80006d80:	a4f72623          	sw	a5,-1460(a4) # 8000b7c8 <panicked>
    80006d84:	0000006f          	j	80006d84 <panic+0x58>

0000000080006d88 <__printf>:
    80006d88:	f3010113          	addi	sp,sp,-208
    80006d8c:	08813023          	sd	s0,128(sp)
    80006d90:	07313423          	sd	s3,104(sp)
    80006d94:	09010413          	addi	s0,sp,144
    80006d98:	05813023          	sd	s8,64(sp)
    80006d9c:	08113423          	sd	ra,136(sp)
    80006da0:	06913c23          	sd	s1,120(sp)
    80006da4:	07213823          	sd	s2,112(sp)
    80006da8:	07413023          	sd	s4,96(sp)
    80006dac:	05513c23          	sd	s5,88(sp)
    80006db0:	05613823          	sd	s6,80(sp)
    80006db4:	05713423          	sd	s7,72(sp)
    80006db8:	03913c23          	sd	s9,56(sp)
    80006dbc:	03a13823          	sd	s10,48(sp)
    80006dc0:	03b13423          	sd	s11,40(sp)
    80006dc4:	00006317          	auipc	t1,0x6
    80006dc8:	e4c30313          	addi	t1,t1,-436 # 8000cc10 <pr>
    80006dcc:	01832c03          	lw	s8,24(t1)
    80006dd0:	00b43423          	sd	a1,8(s0)
    80006dd4:	00c43823          	sd	a2,16(s0)
    80006dd8:	00d43c23          	sd	a3,24(s0)
    80006ddc:	02e43023          	sd	a4,32(s0)
    80006de0:	02f43423          	sd	a5,40(s0)
    80006de4:	03043823          	sd	a6,48(s0)
    80006de8:	03143c23          	sd	a7,56(s0)
    80006dec:	00050993          	mv	s3,a0
    80006df0:	4a0c1663          	bnez	s8,8000729c <__printf+0x514>
    80006df4:	60098c63          	beqz	s3,8000740c <__printf+0x684>
    80006df8:	0009c503          	lbu	a0,0(s3)
    80006dfc:	00840793          	addi	a5,s0,8
    80006e00:	f6f43c23          	sd	a5,-136(s0)
    80006e04:	00000493          	li	s1,0
    80006e08:	22050063          	beqz	a0,80007028 <__printf+0x2a0>
    80006e0c:	00002a37          	lui	s4,0x2
    80006e10:	00018ab7          	lui	s5,0x18
    80006e14:	000f4b37          	lui	s6,0xf4
    80006e18:	00989bb7          	lui	s7,0x989
    80006e1c:	70fa0a13          	addi	s4,s4,1807 # 270f <_entry-0x7fffd8f1>
    80006e20:	69fa8a93          	addi	s5,s5,1695 # 1869f <_entry-0x7ffe7961>
    80006e24:	23fb0b13          	addi	s6,s6,575 # f423f <_entry-0x7ff0bdc1>
    80006e28:	67fb8b93          	addi	s7,s7,1663 # 98967f <_entry-0x7f676981>
    80006e2c:	00148c9b          	addiw	s9,s1,1
    80006e30:	02500793          	li	a5,37
    80006e34:	01998933          	add	s2,s3,s9
    80006e38:	38f51263          	bne	a0,a5,800071bc <__printf+0x434>
    80006e3c:	00094783          	lbu	a5,0(s2)
    80006e40:	00078c9b          	sext.w	s9,a5
    80006e44:	1e078263          	beqz	a5,80007028 <__printf+0x2a0>
    80006e48:	0024849b          	addiw	s1,s1,2
    80006e4c:	07000713          	li	a4,112
    80006e50:	00998933          	add	s2,s3,s1
    80006e54:	38e78a63          	beq	a5,a4,800071e8 <__printf+0x460>
    80006e58:	20f76863          	bltu	a4,a5,80007068 <__printf+0x2e0>
    80006e5c:	42a78863          	beq	a5,a0,8000728c <__printf+0x504>
    80006e60:	06400713          	li	a4,100
    80006e64:	40e79663          	bne	a5,a4,80007270 <__printf+0x4e8>
    80006e68:	f7843783          	ld	a5,-136(s0)
    80006e6c:	0007a603          	lw	a2,0(a5)
    80006e70:	00878793          	addi	a5,a5,8
    80006e74:	f6f43c23          	sd	a5,-136(s0)
    80006e78:	42064a63          	bltz	a2,800072ac <__printf+0x524>
    80006e7c:	00a00713          	li	a4,10
    80006e80:	02e677bb          	remuw	a5,a2,a4
    80006e84:	00003d97          	auipc	s11,0x3
    80006e88:	a84d8d93          	addi	s11,s11,-1404 # 80009908 <digits>
    80006e8c:	00900593          	li	a1,9
    80006e90:	0006051b          	sext.w	a0,a2
    80006e94:	00000c93          	li	s9,0
    80006e98:	02079793          	slli	a5,a5,0x20
    80006e9c:	0207d793          	srli	a5,a5,0x20
    80006ea0:	00fd87b3          	add	a5,s11,a5
    80006ea4:	0007c783          	lbu	a5,0(a5)
    80006ea8:	02e656bb          	divuw	a3,a2,a4
    80006eac:	f8f40023          	sb	a5,-128(s0)
    80006eb0:	14c5d863          	bge	a1,a2,80007000 <__printf+0x278>
    80006eb4:	06300593          	li	a1,99
    80006eb8:	00100c93          	li	s9,1
    80006ebc:	02e6f7bb          	remuw	a5,a3,a4
    80006ec0:	02079793          	slli	a5,a5,0x20
    80006ec4:	0207d793          	srli	a5,a5,0x20
    80006ec8:	00fd87b3          	add	a5,s11,a5
    80006ecc:	0007c783          	lbu	a5,0(a5)
    80006ed0:	02e6d73b          	divuw	a4,a3,a4
    80006ed4:	f8f400a3          	sb	a5,-127(s0)
    80006ed8:	12a5f463          	bgeu	a1,a0,80007000 <__printf+0x278>
    80006edc:	00a00693          	li	a3,10
    80006ee0:	00900593          	li	a1,9
    80006ee4:	02d777bb          	remuw	a5,a4,a3
    80006ee8:	02079793          	slli	a5,a5,0x20
    80006eec:	0207d793          	srli	a5,a5,0x20
    80006ef0:	00fd87b3          	add	a5,s11,a5
    80006ef4:	0007c503          	lbu	a0,0(a5)
    80006ef8:	02d757bb          	divuw	a5,a4,a3
    80006efc:	f8a40123          	sb	a0,-126(s0)
    80006f00:	48e5f263          	bgeu	a1,a4,80007384 <__printf+0x5fc>
    80006f04:	06300513          	li	a0,99
    80006f08:	02d7f5bb          	remuw	a1,a5,a3
    80006f0c:	02059593          	slli	a1,a1,0x20
    80006f10:	0205d593          	srli	a1,a1,0x20
    80006f14:	00bd85b3          	add	a1,s11,a1
    80006f18:	0005c583          	lbu	a1,0(a1)
    80006f1c:	02d7d7bb          	divuw	a5,a5,a3
    80006f20:	f8b401a3          	sb	a1,-125(s0)
    80006f24:	48e57263          	bgeu	a0,a4,800073a8 <__printf+0x620>
    80006f28:	3e700513          	li	a0,999
    80006f2c:	02d7f5bb          	remuw	a1,a5,a3
    80006f30:	02059593          	slli	a1,a1,0x20
    80006f34:	0205d593          	srli	a1,a1,0x20
    80006f38:	00bd85b3          	add	a1,s11,a1
    80006f3c:	0005c583          	lbu	a1,0(a1)
    80006f40:	02d7d7bb          	divuw	a5,a5,a3
    80006f44:	f8b40223          	sb	a1,-124(s0)
    80006f48:	46e57663          	bgeu	a0,a4,800073b4 <__printf+0x62c>
    80006f4c:	02d7f5bb          	remuw	a1,a5,a3
    80006f50:	02059593          	slli	a1,a1,0x20
    80006f54:	0205d593          	srli	a1,a1,0x20
    80006f58:	00bd85b3          	add	a1,s11,a1
    80006f5c:	0005c583          	lbu	a1,0(a1)
    80006f60:	02d7d7bb          	divuw	a5,a5,a3
    80006f64:	f8b402a3          	sb	a1,-123(s0)
    80006f68:	46ea7863          	bgeu	s4,a4,800073d8 <__printf+0x650>
    80006f6c:	02d7f5bb          	remuw	a1,a5,a3
    80006f70:	02059593          	slli	a1,a1,0x20
    80006f74:	0205d593          	srli	a1,a1,0x20
    80006f78:	00bd85b3          	add	a1,s11,a1
    80006f7c:	0005c583          	lbu	a1,0(a1)
    80006f80:	02d7d7bb          	divuw	a5,a5,a3
    80006f84:	f8b40323          	sb	a1,-122(s0)
    80006f88:	3eeaf863          	bgeu	s5,a4,80007378 <__printf+0x5f0>
    80006f8c:	02d7f5bb          	remuw	a1,a5,a3
    80006f90:	02059593          	slli	a1,a1,0x20
    80006f94:	0205d593          	srli	a1,a1,0x20
    80006f98:	00bd85b3          	add	a1,s11,a1
    80006f9c:	0005c583          	lbu	a1,0(a1)
    80006fa0:	02d7d7bb          	divuw	a5,a5,a3
    80006fa4:	f8b403a3          	sb	a1,-121(s0)
    80006fa8:	42eb7e63          	bgeu	s6,a4,800073e4 <__printf+0x65c>
    80006fac:	02d7f5bb          	remuw	a1,a5,a3
    80006fb0:	02059593          	slli	a1,a1,0x20
    80006fb4:	0205d593          	srli	a1,a1,0x20
    80006fb8:	00bd85b3          	add	a1,s11,a1
    80006fbc:	0005c583          	lbu	a1,0(a1)
    80006fc0:	02d7d7bb          	divuw	a5,a5,a3
    80006fc4:	f8b40423          	sb	a1,-120(s0)
    80006fc8:	42ebfc63          	bgeu	s7,a4,80007400 <__printf+0x678>
    80006fcc:	02079793          	slli	a5,a5,0x20
    80006fd0:	0207d793          	srli	a5,a5,0x20
    80006fd4:	00fd8db3          	add	s11,s11,a5
    80006fd8:	000dc703          	lbu	a4,0(s11)
    80006fdc:	00a00793          	li	a5,10
    80006fe0:	00900c93          	li	s9,9
    80006fe4:	f8e404a3          	sb	a4,-119(s0)
    80006fe8:	00065c63          	bgez	a2,80007000 <__printf+0x278>
    80006fec:	f9040713          	addi	a4,s0,-112
    80006ff0:	00f70733          	add	a4,a4,a5
    80006ff4:	02d00693          	li	a3,45
    80006ff8:	fed70823          	sb	a3,-16(a4)
    80006ffc:	00078c93          	mv	s9,a5
    80007000:	f8040793          	addi	a5,s0,-128
    80007004:	01978cb3          	add	s9,a5,s9
    80007008:	f7f40d13          	addi	s10,s0,-129
    8000700c:	000cc503          	lbu	a0,0(s9)
    80007010:	fffc8c93          	addi	s9,s9,-1
    80007014:	00000097          	auipc	ra,0x0
    80007018:	b90080e7          	jalr	-1136(ra) # 80006ba4 <consputc>
    8000701c:	ffac98e3          	bne	s9,s10,8000700c <__printf+0x284>
    80007020:	00094503          	lbu	a0,0(s2)
    80007024:	e00514e3          	bnez	a0,80006e2c <__printf+0xa4>
    80007028:	1a0c1663          	bnez	s8,800071d4 <__printf+0x44c>
    8000702c:	08813083          	ld	ra,136(sp)
    80007030:	08013403          	ld	s0,128(sp)
    80007034:	07813483          	ld	s1,120(sp)
    80007038:	07013903          	ld	s2,112(sp)
    8000703c:	06813983          	ld	s3,104(sp)
    80007040:	06013a03          	ld	s4,96(sp)
    80007044:	05813a83          	ld	s5,88(sp)
    80007048:	05013b03          	ld	s6,80(sp)
    8000704c:	04813b83          	ld	s7,72(sp)
    80007050:	04013c03          	ld	s8,64(sp)
    80007054:	03813c83          	ld	s9,56(sp)
    80007058:	03013d03          	ld	s10,48(sp)
    8000705c:	02813d83          	ld	s11,40(sp)
    80007060:	0d010113          	addi	sp,sp,208
    80007064:	00008067          	ret
    80007068:	07300713          	li	a4,115
    8000706c:	1ce78a63          	beq	a5,a4,80007240 <__printf+0x4b8>
    80007070:	07800713          	li	a4,120
    80007074:	1ee79e63          	bne	a5,a4,80007270 <__printf+0x4e8>
    80007078:	f7843783          	ld	a5,-136(s0)
    8000707c:	0007a703          	lw	a4,0(a5)
    80007080:	00878793          	addi	a5,a5,8
    80007084:	f6f43c23          	sd	a5,-136(s0)
    80007088:	28074263          	bltz	a4,8000730c <__printf+0x584>
    8000708c:	00003d97          	auipc	s11,0x3
    80007090:	87cd8d93          	addi	s11,s11,-1924 # 80009908 <digits>
    80007094:	00f77793          	andi	a5,a4,15
    80007098:	00fd87b3          	add	a5,s11,a5
    8000709c:	0007c683          	lbu	a3,0(a5)
    800070a0:	00f00613          	li	a2,15
    800070a4:	0007079b          	sext.w	a5,a4
    800070a8:	f8d40023          	sb	a3,-128(s0)
    800070ac:	0047559b          	srliw	a1,a4,0x4
    800070b0:	0047569b          	srliw	a3,a4,0x4
    800070b4:	00000c93          	li	s9,0
    800070b8:	0ee65063          	bge	a2,a4,80007198 <__printf+0x410>
    800070bc:	00f6f693          	andi	a3,a3,15
    800070c0:	00dd86b3          	add	a3,s11,a3
    800070c4:	0006c683          	lbu	a3,0(a3) # 2004000 <_entry-0x7dffc000>
    800070c8:	0087d79b          	srliw	a5,a5,0x8
    800070cc:	00100c93          	li	s9,1
    800070d0:	f8d400a3          	sb	a3,-127(s0)
    800070d4:	0cb67263          	bgeu	a2,a1,80007198 <__printf+0x410>
    800070d8:	00f7f693          	andi	a3,a5,15
    800070dc:	00dd86b3          	add	a3,s11,a3
    800070e0:	0006c583          	lbu	a1,0(a3)
    800070e4:	00f00613          	li	a2,15
    800070e8:	0047d69b          	srliw	a3,a5,0x4
    800070ec:	f8b40123          	sb	a1,-126(s0)
    800070f0:	0047d593          	srli	a1,a5,0x4
    800070f4:	28f67e63          	bgeu	a2,a5,80007390 <__printf+0x608>
    800070f8:	00f6f693          	andi	a3,a3,15
    800070fc:	00dd86b3          	add	a3,s11,a3
    80007100:	0006c503          	lbu	a0,0(a3)
    80007104:	0087d813          	srli	a6,a5,0x8
    80007108:	0087d69b          	srliw	a3,a5,0x8
    8000710c:	f8a401a3          	sb	a0,-125(s0)
    80007110:	28b67663          	bgeu	a2,a1,8000739c <__printf+0x614>
    80007114:	00f6f693          	andi	a3,a3,15
    80007118:	00dd86b3          	add	a3,s11,a3
    8000711c:	0006c583          	lbu	a1,0(a3)
    80007120:	00c7d513          	srli	a0,a5,0xc
    80007124:	00c7d69b          	srliw	a3,a5,0xc
    80007128:	f8b40223          	sb	a1,-124(s0)
    8000712c:	29067a63          	bgeu	a2,a6,800073c0 <__printf+0x638>
    80007130:	00f6f693          	andi	a3,a3,15
    80007134:	00dd86b3          	add	a3,s11,a3
    80007138:	0006c583          	lbu	a1,0(a3)
    8000713c:	0107d813          	srli	a6,a5,0x10
    80007140:	0107d69b          	srliw	a3,a5,0x10
    80007144:	f8b402a3          	sb	a1,-123(s0)
    80007148:	28a67263          	bgeu	a2,a0,800073cc <__printf+0x644>
    8000714c:	00f6f693          	andi	a3,a3,15
    80007150:	00dd86b3          	add	a3,s11,a3
    80007154:	0006c683          	lbu	a3,0(a3)
    80007158:	0147d79b          	srliw	a5,a5,0x14
    8000715c:	f8d40323          	sb	a3,-122(s0)
    80007160:	21067663          	bgeu	a2,a6,8000736c <__printf+0x5e4>
    80007164:	02079793          	slli	a5,a5,0x20
    80007168:	0207d793          	srli	a5,a5,0x20
    8000716c:	00fd8db3          	add	s11,s11,a5
    80007170:	000dc683          	lbu	a3,0(s11)
    80007174:	00800793          	li	a5,8
    80007178:	00700c93          	li	s9,7
    8000717c:	f8d403a3          	sb	a3,-121(s0)
    80007180:	00075c63          	bgez	a4,80007198 <__printf+0x410>
    80007184:	f9040713          	addi	a4,s0,-112
    80007188:	00f70733          	add	a4,a4,a5
    8000718c:	02d00693          	li	a3,45
    80007190:	fed70823          	sb	a3,-16(a4)
    80007194:	00078c93          	mv	s9,a5
    80007198:	f8040793          	addi	a5,s0,-128
    8000719c:	01978cb3          	add	s9,a5,s9
    800071a0:	f7f40d13          	addi	s10,s0,-129
    800071a4:	000cc503          	lbu	a0,0(s9)
    800071a8:	fffc8c93          	addi	s9,s9,-1
    800071ac:	00000097          	auipc	ra,0x0
    800071b0:	9f8080e7          	jalr	-1544(ra) # 80006ba4 <consputc>
    800071b4:	ff9d18e3          	bne	s10,s9,800071a4 <__printf+0x41c>
    800071b8:	0100006f          	j	800071c8 <__printf+0x440>
    800071bc:	00000097          	auipc	ra,0x0
    800071c0:	9e8080e7          	jalr	-1560(ra) # 80006ba4 <consputc>
    800071c4:	000c8493          	mv	s1,s9
    800071c8:	00094503          	lbu	a0,0(s2)
    800071cc:	c60510e3          	bnez	a0,80006e2c <__printf+0xa4>
    800071d0:	e40c0ee3          	beqz	s8,8000702c <__printf+0x2a4>
    800071d4:	00006517          	auipc	a0,0x6
    800071d8:	a3c50513          	addi	a0,a0,-1476 # 8000cc10 <pr>
    800071dc:	00001097          	auipc	ra,0x1
    800071e0:	94c080e7          	jalr	-1716(ra) # 80007b28 <release>
    800071e4:	e49ff06f          	j	8000702c <__printf+0x2a4>
    800071e8:	f7843783          	ld	a5,-136(s0)
    800071ec:	03000513          	li	a0,48
    800071f0:	01000d13          	li	s10,16
    800071f4:	00878713          	addi	a4,a5,8
    800071f8:	0007bc83          	ld	s9,0(a5)
    800071fc:	f6e43c23          	sd	a4,-136(s0)
    80007200:	00000097          	auipc	ra,0x0
    80007204:	9a4080e7          	jalr	-1628(ra) # 80006ba4 <consputc>
    80007208:	07800513          	li	a0,120
    8000720c:	00000097          	auipc	ra,0x0
    80007210:	998080e7          	jalr	-1640(ra) # 80006ba4 <consputc>
    80007214:	00002d97          	auipc	s11,0x2
    80007218:	6f4d8d93          	addi	s11,s11,1780 # 80009908 <digits>
    8000721c:	03ccd793          	srli	a5,s9,0x3c
    80007220:	00fd87b3          	add	a5,s11,a5
    80007224:	0007c503          	lbu	a0,0(a5)
    80007228:	fffd0d1b          	addiw	s10,s10,-1
    8000722c:	004c9c93          	slli	s9,s9,0x4
    80007230:	00000097          	auipc	ra,0x0
    80007234:	974080e7          	jalr	-1676(ra) # 80006ba4 <consputc>
    80007238:	fe0d12e3          	bnez	s10,8000721c <__printf+0x494>
    8000723c:	f8dff06f          	j	800071c8 <__printf+0x440>
    80007240:	f7843783          	ld	a5,-136(s0)
    80007244:	0007bc83          	ld	s9,0(a5)
    80007248:	00878793          	addi	a5,a5,8
    8000724c:	f6f43c23          	sd	a5,-136(s0)
    80007250:	000c9a63          	bnez	s9,80007264 <__printf+0x4dc>
    80007254:	1080006f          	j	8000735c <__printf+0x5d4>
    80007258:	001c8c93          	addi	s9,s9,1
    8000725c:	00000097          	auipc	ra,0x0
    80007260:	948080e7          	jalr	-1720(ra) # 80006ba4 <consputc>
    80007264:	000cc503          	lbu	a0,0(s9)
    80007268:	fe0518e3          	bnez	a0,80007258 <__printf+0x4d0>
    8000726c:	f5dff06f          	j	800071c8 <__printf+0x440>
    80007270:	02500513          	li	a0,37
    80007274:	00000097          	auipc	ra,0x0
    80007278:	930080e7          	jalr	-1744(ra) # 80006ba4 <consputc>
    8000727c:	000c8513          	mv	a0,s9
    80007280:	00000097          	auipc	ra,0x0
    80007284:	924080e7          	jalr	-1756(ra) # 80006ba4 <consputc>
    80007288:	f41ff06f          	j	800071c8 <__printf+0x440>
    8000728c:	02500513          	li	a0,37
    80007290:	00000097          	auipc	ra,0x0
    80007294:	914080e7          	jalr	-1772(ra) # 80006ba4 <consputc>
    80007298:	f31ff06f          	j	800071c8 <__printf+0x440>
    8000729c:	00030513          	mv	a0,t1
    800072a0:	00000097          	auipc	ra,0x0
    800072a4:	7bc080e7          	jalr	1980(ra) # 80007a5c <acquire>
    800072a8:	b4dff06f          	j	80006df4 <__printf+0x6c>
    800072ac:	40c0053b          	negw	a0,a2
    800072b0:	00a00713          	li	a4,10
    800072b4:	02e576bb          	remuw	a3,a0,a4
    800072b8:	00002d97          	auipc	s11,0x2
    800072bc:	650d8d93          	addi	s11,s11,1616 # 80009908 <digits>
    800072c0:	ff700593          	li	a1,-9
    800072c4:	02069693          	slli	a3,a3,0x20
    800072c8:	0206d693          	srli	a3,a3,0x20
    800072cc:	00dd86b3          	add	a3,s11,a3
    800072d0:	0006c683          	lbu	a3,0(a3)
    800072d4:	02e557bb          	divuw	a5,a0,a4
    800072d8:	f8d40023          	sb	a3,-128(s0)
    800072dc:	10b65e63          	bge	a2,a1,800073f8 <__printf+0x670>
    800072e0:	06300593          	li	a1,99
    800072e4:	02e7f6bb          	remuw	a3,a5,a4
    800072e8:	02069693          	slli	a3,a3,0x20
    800072ec:	0206d693          	srli	a3,a3,0x20
    800072f0:	00dd86b3          	add	a3,s11,a3
    800072f4:	0006c683          	lbu	a3,0(a3)
    800072f8:	02e7d73b          	divuw	a4,a5,a4
    800072fc:	00200793          	li	a5,2
    80007300:	f8d400a3          	sb	a3,-127(s0)
    80007304:	bca5ece3          	bltu	a1,a0,80006edc <__printf+0x154>
    80007308:	ce5ff06f          	j	80006fec <__printf+0x264>
    8000730c:	40e007bb          	negw	a5,a4
    80007310:	00002d97          	auipc	s11,0x2
    80007314:	5f8d8d93          	addi	s11,s11,1528 # 80009908 <digits>
    80007318:	00f7f693          	andi	a3,a5,15
    8000731c:	00dd86b3          	add	a3,s11,a3
    80007320:	0006c583          	lbu	a1,0(a3)
    80007324:	ff100613          	li	a2,-15
    80007328:	0047d69b          	srliw	a3,a5,0x4
    8000732c:	f8b40023          	sb	a1,-128(s0)
    80007330:	0047d59b          	srliw	a1,a5,0x4
    80007334:	0ac75e63          	bge	a4,a2,800073f0 <__printf+0x668>
    80007338:	00f6f693          	andi	a3,a3,15
    8000733c:	00dd86b3          	add	a3,s11,a3
    80007340:	0006c603          	lbu	a2,0(a3)
    80007344:	00f00693          	li	a3,15
    80007348:	0087d79b          	srliw	a5,a5,0x8
    8000734c:	f8c400a3          	sb	a2,-127(s0)
    80007350:	d8b6e4e3          	bltu	a3,a1,800070d8 <__printf+0x350>
    80007354:	00200793          	li	a5,2
    80007358:	e2dff06f          	j	80007184 <__printf+0x3fc>
    8000735c:	00002c97          	auipc	s9,0x2
    80007360:	58cc8c93          	addi	s9,s9,1420 # 800098e8 <_ZTV9Semaphore+0x158>
    80007364:	02800513          	li	a0,40
    80007368:	ef1ff06f          	j	80007258 <__printf+0x4d0>
    8000736c:	00700793          	li	a5,7
    80007370:	00600c93          	li	s9,6
    80007374:	e0dff06f          	j	80007180 <__printf+0x3f8>
    80007378:	00700793          	li	a5,7
    8000737c:	00600c93          	li	s9,6
    80007380:	c69ff06f          	j	80006fe8 <__printf+0x260>
    80007384:	00300793          	li	a5,3
    80007388:	00200c93          	li	s9,2
    8000738c:	c5dff06f          	j	80006fe8 <__printf+0x260>
    80007390:	00300793          	li	a5,3
    80007394:	00200c93          	li	s9,2
    80007398:	de9ff06f          	j	80007180 <__printf+0x3f8>
    8000739c:	00400793          	li	a5,4
    800073a0:	00300c93          	li	s9,3
    800073a4:	dddff06f          	j	80007180 <__printf+0x3f8>
    800073a8:	00400793          	li	a5,4
    800073ac:	00300c93          	li	s9,3
    800073b0:	c39ff06f          	j	80006fe8 <__printf+0x260>
    800073b4:	00500793          	li	a5,5
    800073b8:	00400c93          	li	s9,4
    800073bc:	c2dff06f          	j	80006fe8 <__printf+0x260>
    800073c0:	00500793          	li	a5,5
    800073c4:	00400c93          	li	s9,4
    800073c8:	db9ff06f          	j	80007180 <__printf+0x3f8>
    800073cc:	00600793          	li	a5,6
    800073d0:	00500c93          	li	s9,5
    800073d4:	dadff06f          	j	80007180 <__printf+0x3f8>
    800073d8:	00600793          	li	a5,6
    800073dc:	00500c93          	li	s9,5
    800073e0:	c09ff06f          	j	80006fe8 <__printf+0x260>
    800073e4:	00800793          	li	a5,8
    800073e8:	00700c93          	li	s9,7
    800073ec:	bfdff06f          	j	80006fe8 <__printf+0x260>
    800073f0:	00100793          	li	a5,1
    800073f4:	d91ff06f          	j	80007184 <__printf+0x3fc>
    800073f8:	00100793          	li	a5,1
    800073fc:	bf1ff06f          	j	80006fec <__printf+0x264>
    80007400:	00900793          	li	a5,9
    80007404:	00800c93          	li	s9,8
    80007408:	be1ff06f          	j	80006fe8 <__printf+0x260>
    8000740c:	00002517          	auipc	a0,0x2
    80007410:	4e450513          	addi	a0,a0,1252 # 800098f0 <_ZTV9Semaphore+0x160>
    80007414:	00000097          	auipc	ra,0x0
    80007418:	918080e7          	jalr	-1768(ra) # 80006d2c <panic>

000000008000741c <printfinit>:
    8000741c:	fe010113          	addi	sp,sp,-32
    80007420:	00813823          	sd	s0,16(sp)
    80007424:	00913423          	sd	s1,8(sp)
    80007428:	00113c23          	sd	ra,24(sp)
    8000742c:	02010413          	addi	s0,sp,32
    80007430:	00005497          	auipc	s1,0x5
    80007434:	7e048493          	addi	s1,s1,2016 # 8000cc10 <pr>
    80007438:	00048513          	mv	a0,s1
    8000743c:	00002597          	auipc	a1,0x2
    80007440:	4c458593          	addi	a1,a1,1220 # 80009900 <_ZTV9Semaphore+0x170>
    80007444:	00000097          	auipc	ra,0x0
    80007448:	5f4080e7          	jalr	1524(ra) # 80007a38 <initlock>
    8000744c:	01813083          	ld	ra,24(sp)
    80007450:	01013403          	ld	s0,16(sp)
    80007454:	0004ac23          	sw	zero,24(s1)
    80007458:	00813483          	ld	s1,8(sp)
    8000745c:	02010113          	addi	sp,sp,32
    80007460:	00008067          	ret

0000000080007464 <uartinit>:
    80007464:	ff010113          	addi	sp,sp,-16
    80007468:	00813423          	sd	s0,8(sp)
    8000746c:	01010413          	addi	s0,sp,16
    80007470:	100007b7          	lui	a5,0x10000
    80007474:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>
    80007478:	f8000713          	li	a4,-128
    8000747c:	00e781a3          	sb	a4,3(a5)
    80007480:	00300713          	li	a4,3
    80007484:	00e78023          	sb	a4,0(a5)
    80007488:	000780a3          	sb	zero,1(a5)
    8000748c:	00e781a3          	sb	a4,3(a5)
    80007490:	00700693          	li	a3,7
    80007494:	00d78123          	sb	a3,2(a5)
    80007498:	00e780a3          	sb	a4,1(a5)
    8000749c:	00813403          	ld	s0,8(sp)
    800074a0:	01010113          	addi	sp,sp,16
    800074a4:	00008067          	ret

00000000800074a8 <uartputc>:
    800074a8:	00004797          	auipc	a5,0x4
    800074ac:	3207a783          	lw	a5,800(a5) # 8000b7c8 <panicked>
    800074b0:	00078463          	beqz	a5,800074b8 <uartputc+0x10>
    800074b4:	0000006f          	j	800074b4 <uartputc+0xc>
    800074b8:	fd010113          	addi	sp,sp,-48
    800074bc:	02813023          	sd	s0,32(sp)
    800074c0:	00913c23          	sd	s1,24(sp)
    800074c4:	01213823          	sd	s2,16(sp)
    800074c8:	01313423          	sd	s3,8(sp)
    800074cc:	02113423          	sd	ra,40(sp)
    800074d0:	03010413          	addi	s0,sp,48
    800074d4:	00004917          	auipc	s2,0x4
    800074d8:	2fc90913          	addi	s2,s2,764 # 8000b7d0 <uart_tx_r>
    800074dc:	00093783          	ld	a5,0(s2)
    800074e0:	00004497          	auipc	s1,0x4
    800074e4:	2f848493          	addi	s1,s1,760 # 8000b7d8 <uart_tx_w>
    800074e8:	0004b703          	ld	a4,0(s1)
    800074ec:	02078693          	addi	a3,a5,32
    800074f0:	00050993          	mv	s3,a0
    800074f4:	02e69c63          	bne	a3,a4,8000752c <uartputc+0x84>
    800074f8:	00001097          	auipc	ra,0x1
    800074fc:	834080e7          	jalr	-1996(ra) # 80007d2c <push_on>
    80007500:	00093783          	ld	a5,0(s2)
    80007504:	0004b703          	ld	a4,0(s1)
    80007508:	02078793          	addi	a5,a5,32
    8000750c:	00e79463          	bne	a5,a4,80007514 <uartputc+0x6c>
    80007510:	0000006f          	j	80007510 <uartputc+0x68>
    80007514:	00001097          	auipc	ra,0x1
    80007518:	88c080e7          	jalr	-1908(ra) # 80007da0 <pop_on>
    8000751c:	00093783          	ld	a5,0(s2)
    80007520:	0004b703          	ld	a4,0(s1)
    80007524:	02078693          	addi	a3,a5,32
    80007528:	fce688e3          	beq	a3,a4,800074f8 <uartputc+0x50>
    8000752c:	01f77693          	andi	a3,a4,31
    80007530:	00005597          	auipc	a1,0x5
    80007534:	70058593          	addi	a1,a1,1792 # 8000cc30 <uart_tx_buf>
    80007538:	00d586b3          	add	a3,a1,a3
    8000753c:	00170713          	addi	a4,a4,1
    80007540:	01368023          	sb	s3,0(a3)
    80007544:	00e4b023          	sd	a4,0(s1)
    80007548:	10000637          	lui	a2,0x10000
    8000754c:	02f71063          	bne	a4,a5,8000756c <uartputc+0xc4>
    80007550:	0340006f          	j	80007584 <uartputc+0xdc>
    80007554:	00074703          	lbu	a4,0(a4)
    80007558:	00f93023          	sd	a5,0(s2)
    8000755c:	00e60023          	sb	a4,0(a2) # 10000000 <_entry-0x70000000>
    80007560:	00093783          	ld	a5,0(s2)
    80007564:	0004b703          	ld	a4,0(s1)
    80007568:	00f70e63          	beq	a4,a5,80007584 <uartputc+0xdc>
    8000756c:	00564683          	lbu	a3,5(a2)
    80007570:	01f7f713          	andi	a4,a5,31
    80007574:	00e58733          	add	a4,a1,a4
    80007578:	0206f693          	andi	a3,a3,32
    8000757c:	00178793          	addi	a5,a5,1
    80007580:	fc069ae3          	bnez	a3,80007554 <uartputc+0xac>
    80007584:	02813083          	ld	ra,40(sp)
    80007588:	02013403          	ld	s0,32(sp)
    8000758c:	01813483          	ld	s1,24(sp)
    80007590:	01013903          	ld	s2,16(sp)
    80007594:	00813983          	ld	s3,8(sp)
    80007598:	03010113          	addi	sp,sp,48
    8000759c:	00008067          	ret

00000000800075a0 <uartputc_sync>:
    800075a0:	ff010113          	addi	sp,sp,-16
    800075a4:	00813423          	sd	s0,8(sp)
    800075a8:	01010413          	addi	s0,sp,16
    800075ac:	00004717          	auipc	a4,0x4
    800075b0:	21c72703          	lw	a4,540(a4) # 8000b7c8 <panicked>
    800075b4:	02071663          	bnez	a4,800075e0 <uartputc_sync+0x40>
    800075b8:	00050793          	mv	a5,a0
    800075bc:	100006b7          	lui	a3,0x10000
    800075c0:	0056c703          	lbu	a4,5(a3) # 10000005 <_entry-0x6ffffffb>
    800075c4:	02077713          	andi	a4,a4,32
    800075c8:	fe070ce3          	beqz	a4,800075c0 <uartputc_sync+0x20>
    800075cc:	0ff7f793          	andi	a5,a5,255
    800075d0:	00f68023          	sb	a5,0(a3)
    800075d4:	00813403          	ld	s0,8(sp)
    800075d8:	01010113          	addi	sp,sp,16
    800075dc:	00008067          	ret
    800075e0:	0000006f          	j	800075e0 <uartputc_sync+0x40>

00000000800075e4 <uartstart>:
    800075e4:	ff010113          	addi	sp,sp,-16
    800075e8:	00813423          	sd	s0,8(sp)
    800075ec:	01010413          	addi	s0,sp,16
    800075f0:	00004617          	auipc	a2,0x4
    800075f4:	1e060613          	addi	a2,a2,480 # 8000b7d0 <uart_tx_r>
    800075f8:	00004517          	auipc	a0,0x4
    800075fc:	1e050513          	addi	a0,a0,480 # 8000b7d8 <uart_tx_w>
    80007600:	00063783          	ld	a5,0(a2)
    80007604:	00053703          	ld	a4,0(a0)
    80007608:	04f70263          	beq	a4,a5,8000764c <uartstart+0x68>
    8000760c:	100005b7          	lui	a1,0x10000
    80007610:	00005817          	auipc	a6,0x5
    80007614:	62080813          	addi	a6,a6,1568 # 8000cc30 <uart_tx_buf>
    80007618:	01c0006f          	j	80007634 <uartstart+0x50>
    8000761c:	0006c703          	lbu	a4,0(a3)
    80007620:	00f63023          	sd	a5,0(a2)
    80007624:	00e58023          	sb	a4,0(a1) # 10000000 <_entry-0x70000000>
    80007628:	00063783          	ld	a5,0(a2)
    8000762c:	00053703          	ld	a4,0(a0)
    80007630:	00f70e63          	beq	a4,a5,8000764c <uartstart+0x68>
    80007634:	01f7f713          	andi	a4,a5,31
    80007638:	00e806b3          	add	a3,a6,a4
    8000763c:	0055c703          	lbu	a4,5(a1)
    80007640:	00178793          	addi	a5,a5,1
    80007644:	02077713          	andi	a4,a4,32
    80007648:	fc071ae3          	bnez	a4,8000761c <uartstart+0x38>
    8000764c:	00813403          	ld	s0,8(sp)
    80007650:	01010113          	addi	sp,sp,16
    80007654:	00008067          	ret

0000000080007658 <uartgetc>:
    80007658:	ff010113          	addi	sp,sp,-16
    8000765c:	00813423          	sd	s0,8(sp)
    80007660:	01010413          	addi	s0,sp,16
    80007664:	10000737          	lui	a4,0x10000
    80007668:	00574783          	lbu	a5,5(a4) # 10000005 <_entry-0x6ffffffb>
    8000766c:	0017f793          	andi	a5,a5,1
    80007670:	00078c63          	beqz	a5,80007688 <uartgetc+0x30>
    80007674:	00074503          	lbu	a0,0(a4)
    80007678:	0ff57513          	andi	a0,a0,255
    8000767c:	00813403          	ld	s0,8(sp)
    80007680:	01010113          	addi	sp,sp,16
    80007684:	00008067          	ret
    80007688:	fff00513          	li	a0,-1
    8000768c:	ff1ff06f          	j	8000767c <uartgetc+0x24>

0000000080007690 <uartintr>:
    80007690:	100007b7          	lui	a5,0x10000
    80007694:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80007698:	0017f793          	andi	a5,a5,1
    8000769c:	0a078463          	beqz	a5,80007744 <uartintr+0xb4>
    800076a0:	fe010113          	addi	sp,sp,-32
    800076a4:	00813823          	sd	s0,16(sp)
    800076a8:	00913423          	sd	s1,8(sp)
    800076ac:	00113c23          	sd	ra,24(sp)
    800076b0:	02010413          	addi	s0,sp,32
    800076b4:	100004b7          	lui	s1,0x10000
    800076b8:	0004c503          	lbu	a0,0(s1) # 10000000 <_entry-0x70000000>
    800076bc:	0ff57513          	andi	a0,a0,255
    800076c0:	fffff097          	auipc	ra,0xfffff
    800076c4:	534080e7          	jalr	1332(ra) # 80006bf4 <consoleintr>
    800076c8:	0054c783          	lbu	a5,5(s1)
    800076cc:	0017f793          	andi	a5,a5,1
    800076d0:	fe0794e3          	bnez	a5,800076b8 <uartintr+0x28>
    800076d4:	00004617          	auipc	a2,0x4
    800076d8:	0fc60613          	addi	a2,a2,252 # 8000b7d0 <uart_tx_r>
    800076dc:	00004517          	auipc	a0,0x4
    800076e0:	0fc50513          	addi	a0,a0,252 # 8000b7d8 <uart_tx_w>
    800076e4:	00063783          	ld	a5,0(a2)
    800076e8:	00053703          	ld	a4,0(a0)
    800076ec:	04f70263          	beq	a4,a5,80007730 <uartintr+0xa0>
    800076f0:	100005b7          	lui	a1,0x10000
    800076f4:	00005817          	auipc	a6,0x5
    800076f8:	53c80813          	addi	a6,a6,1340 # 8000cc30 <uart_tx_buf>
    800076fc:	01c0006f          	j	80007718 <uartintr+0x88>
    80007700:	0006c703          	lbu	a4,0(a3)
    80007704:	00f63023          	sd	a5,0(a2)
    80007708:	00e58023          	sb	a4,0(a1) # 10000000 <_entry-0x70000000>
    8000770c:	00063783          	ld	a5,0(a2)
    80007710:	00053703          	ld	a4,0(a0)
    80007714:	00f70e63          	beq	a4,a5,80007730 <uartintr+0xa0>
    80007718:	01f7f713          	andi	a4,a5,31
    8000771c:	00e806b3          	add	a3,a6,a4
    80007720:	0055c703          	lbu	a4,5(a1)
    80007724:	00178793          	addi	a5,a5,1
    80007728:	02077713          	andi	a4,a4,32
    8000772c:	fc071ae3          	bnez	a4,80007700 <uartintr+0x70>
    80007730:	01813083          	ld	ra,24(sp)
    80007734:	01013403          	ld	s0,16(sp)
    80007738:	00813483          	ld	s1,8(sp)
    8000773c:	02010113          	addi	sp,sp,32
    80007740:	00008067          	ret
    80007744:	00004617          	auipc	a2,0x4
    80007748:	08c60613          	addi	a2,a2,140 # 8000b7d0 <uart_tx_r>
    8000774c:	00004517          	auipc	a0,0x4
    80007750:	08c50513          	addi	a0,a0,140 # 8000b7d8 <uart_tx_w>
    80007754:	00063783          	ld	a5,0(a2)
    80007758:	00053703          	ld	a4,0(a0)
    8000775c:	04f70263          	beq	a4,a5,800077a0 <uartintr+0x110>
    80007760:	100005b7          	lui	a1,0x10000
    80007764:	00005817          	auipc	a6,0x5
    80007768:	4cc80813          	addi	a6,a6,1228 # 8000cc30 <uart_tx_buf>
    8000776c:	01c0006f          	j	80007788 <uartintr+0xf8>
    80007770:	0006c703          	lbu	a4,0(a3)
    80007774:	00f63023          	sd	a5,0(a2)
    80007778:	00e58023          	sb	a4,0(a1) # 10000000 <_entry-0x70000000>
    8000777c:	00063783          	ld	a5,0(a2)
    80007780:	00053703          	ld	a4,0(a0)
    80007784:	02f70063          	beq	a4,a5,800077a4 <uartintr+0x114>
    80007788:	01f7f713          	andi	a4,a5,31
    8000778c:	00e806b3          	add	a3,a6,a4
    80007790:	0055c703          	lbu	a4,5(a1)
    80007794:	00178793          	addi	a5,a5,1
    80007798:	02077713          	andi	a4,a4,32
    8000779c:	fc071ae3          	bnez	a4,80007770 <uartintr+0xe0>
    800077a0:	00008067          	ret
    800077a4:	00008067          	ret

00000000800077a8 <kinit>:
    800077a8:	fc010113          	addi	sp,sp,-64
    800077ac:	02913423          	sd	s1,40(sp)
    800077b0:	fffff7b7          	lui	a5,0xfffff
    800077b4:	00006497          	auipc	s1,0x6
    800077b8:	49b48493          	addi	s1,s1,1179 # 8000dc4f <end+0xfff>
    800077bc:	02813823          	sd	s0,48(sp)
    800077c0:	01313c23          	sd	s3,24(sp)
    800077c4:	00f4f4b3          	and	s1,s1,a5
    800077c8:	02113c23          	sd	ra,56(sp)
    800077cc:	03213023          	sd	s2,32(sp)
    800077d0:	01413823          	sd	s4,16(sp)
    800077d4:	01513423          	sd	s5,8(sp)
    800077d8:	04010413          	addi	s0,sp,64
    800077dc:	000017b7          	lui	a5,0x1
    800077e0:	01100993          	li	s3,17
    800077e4:	00f487b3          	add	a5,s1,a5
    800077e8:	01b99993          	slli	s3,s3,0x1b
    800077ec:	06f9e063          	bltu	s3,a5,8000784c <kinit+0xa4>
    800077f0:	00005a97          	auipc	s5,0x5
    800077f4:	460a8a93          	addi	s5,s5,1120 # 8000cc50 <end>
    800077f8:	0754ec63          	bltu	s1,s5,80007870 <kinit+0xc8>
    800077fc:	0734fa63          	bgeu	s1,s3,80007870 <kinit+0xc8>
    80007800:	00088a37          	lui	s4,0x88
    80007804:	fffa0a13          	addi	s4,s4,-1 # 87fff <_entry-0x7ff78001>
    80007808:	00004917          	auipc	s2,0x4
    8000780c:	fd890913          	addi	s2,s2,-40 # 8000b7e0 <kmem>
    80007810:	00ca1a13          	slli	s4,s4,0xc
    80007814:	0140006f          	j	80007828 <kinit+0x80>
    80007818:	000017b7          	lui	a5,0x1
    8000781c:	00f484b3          	add	s1,s1,a5
    80007820:	0554e863          	bltu	s1,s5,80007870 <kinit+0xc8>
    80007824:	0534f663          	bgeu	s1,s3,80007870 <kinit+0xc8>
    80007828:	00001637          	lui	a2,0x1
    8000782c:	00100593          	li	a1,1
    80007830:	00048513          	mv	a0,s1
    80007834:	00000097          	auipc	ra,0x0
    80007838:	5e4080e7          	jalr	1508(ra) # 80007e18 <__memset>
    8000783c:	00093783          	ld	a5,0(s2)
    80007840:	00f4b023          	sd	a5,0(s1)
    80007844:	00993023          	sd	s1,0(s2)
    80007848:	fd4498e3          	bne	s1,s4,80007818 <kinit+0x70>
    8000784c:	03813083          	ld	ra,56(sp)
    80007850:	03013403          	ld	s0,48(sp)
    80007854:	02813483          	ld	s1,40(sp)
    80007858:	02013903          	ld	s2,32(sp)
    8000785c:	01813983          	ld	s3,24(sp)
    80007860:	01013a03          	ld	s4,16(sp)
    80007864:	00813a83          	ld	s5,8(sp)
    80007868:	04010113          	addi	sp,sp,64
    8000786c:	00008067          	ret
    80007870:	00002517          	auipc	a0,0x2
    80007874:	0b050513          	addi	a0,a0,176 # 80009920 <digits+0x18>
    80007878:	fffff097          	auipc	ra,0xfffff
    8000787c:	4b4080e7          	jalr	1204(ra) # 80006d2c <panic>

0000000080007880 <freerange>:
    80007880:	fc010113          	addi	sp,sp,-64
    80007884:	000017b7          	lui	a5,0x1
    80007888:	02913423          	sd	s1,40(sp)
    8000788c:	fff78493          	addi	s1,a5,-1 # fff <_entry-0x7ffff001>
    80007890:	009504b3          	add	s1,a0,s1
    80007894:	fffff537          	lui	a0,0xfffff
    80007898:	02813823          	sd	s0,48(sp)
    8000789c:	02113c23          	sd	ra,56(sp)
    800078a0:	03213023          	sd	s2,32(sp)
    800078a4:	01313c23          	sd	s3,24(sp)
    800078a8:	01413823          	sd	s4,16(sp)
    800078ac:	01513423          	sd	s5,8(sp)
    800078b0:	01613023          	sd	s6,0(sp)
    800078b4:	04010413          	addi	s0,sp,64
    800078b8:	00a4f4b3          	and	s1,s1,a0
    800078bc:	00f487b3          	add	a5,s1,a5
    800078c0:	06f5e463          	bltu	a1,a5,80007928 <freerange+0xa8>
    800078c4:	00005a97          	auipc	s5,0x5
    800078c8:	38ca8a93          	addi	s5,s5,908 # 8000cc50 <end>
    800078cc:	0954e263          	bltu	s1,s5,80007950 <freerange+0xd0>
    800078d0:	01100993          	li	s3,17
    800078d4:	01b99993          	slli	s3,s3,0x1b
    800078d8:	0734fc63          	bgeu	s1,s3,80007950 <freerange+0xd0>
    800078dc:	00058a13          	mv	s4,a1
    800078e0:	00004917          	auipc	s2,0x4
    800078e4:	f0090913          	addi	s2,s2,-256 # 8000b7e0 <kmem>
    800078e8:	00002b37          	lui	s6,0x2
    800078ec:	0140006f          	j	80007900 <freerange+0x80>
    800078f0:	000017b7          	lui	a5,0x1
    800078f4:	00f484b3          	add	s1,s1,a5
    800078f8:	0554ec63          	bltu	s1,s5,80007950 <freerange+0xd0>
    800078fc:	0534fa63          	bgeu	s1,s3,80007950 <freerange+0xd0>
    80007900:	00001637          	lui	a2,0x1
    80007904:	00100593          	li	a1,1
    80007908:	00048513          	mv	a0,s1
    8000790c:	00000097          	auipc	ra,0x0
    80007910:	50c080e7          	jalr	1292(ra) # 80007e18 <__memset>
    80007914:	00093703          	ld	a4,0(s2)
    80007918:	016487b3          	add	a5,s1,s6
    8000791c:	00e4b023          	sd	a4,0(s1)
    80007920:	00993023          	sd	s1,0(s2)
    80007924:	fcfa76e3          	bgeu	s4,a5,800078f0 <freerange+0x70>
    80007928:	03813083          	ld	ra,56(sp)
    8000792c:	03013403          	ld	s0,48(sp)
    80007930:	02813483          	ld	s1,40(sp)
    80007934:	02013903          	ld	s2,32(sp)
    80007938:	01813983          	ld	s3,24(sp)
    8000793c:	01013a03          	ld	s4,16(sp)
    80007940:	00813a83          	ld	s5,8(sp)
    80007944:	00013b03          	ld	s6,0(sp)
    80007948:	04010113          	addi	sp,sp,64
    8000794c:	00008067          	ret
    80007950:	00002517          	auipc	a0,0x2
    80007954:	fd050513          	addi	a0,a0,-48 # 80009920 <digits+0x18>
    80007958:	fffff097          	auipc	ra,0xfffff
    8000795c:	3d4080e7          	jalr	980(ra) # 80006d2c <panic>

0000000080007960 <kfree>:
    80007960:	fe010113          	addi	sp,sp,-32
    80007964:	00813823          	sd	s0,16(sp)
    80007968:	00113c23          	sd	ra,24(sp)
    8000796c:	00913423          	sd	s1,8(sp)
    80007970:	02010413          	addi	s0,sp,32
    80007974:	03451793          	slli	a5,a0,0x34
    80007978:	04079c63          	bnez	a5,800079d0 <kfree+0x70>
    8000797c:	00005797          	auipc	a5,0x5
    80007980:	2d478793          	addi	a5,a5,724 # 8000cc50 <end>
    80007984:	00050493          	mv	s1,a0
    80007988:	04f56463          	bltu	a0,a5,800079d0 <kfree+0x70>
    8000798c:	01100793          	li	a5,17
    80007990:	01b79793          	slli	a5,a5,0x1b
    80007994:	02f57e63          	bgeu	a0,a5,800079d0 <kfree+0x70>
    80007998:	00001637          	lui	a2,0x1
    8000799c:	00100593          	li	a1,1
    800079a0:	00000097          	auipc	ra,0x0
    800079a4:	478080e7          	jalr	1144(ra) # 80007e18 <__memset>
    800079a8:	00004797          	auipc	a5,0x4
    800079ac:	e3878793          	addi	a5,a5,-456 # 8000b7e0 <kmem>
    800079b0:	0007b703          	ld	a4,0(a5)
    800079b4:	01813083          	ld	ra,24(sp)
    800079b8:	01013403          	ld	s0,16(sp)
    800079bc:	00e4b023          	sd	a4,0(s1)
    800079c0:	0097b023          	sd	s1,0(a5)
    800079c4:	00813483          	ld	s1,8(sp)
    800079c8:	02010113          	addi	sp,sp,32
    800079cc:	00008067          	ret
    800079d0:	00002517          	auipc	a0,0x2
    800079d4:	f5050513          	addi	a0,a0,-176 # 80009920 <digits+0x18>
    800079d8:	fffff097          	auipc	ra,0xfffff
    800079dc:	354080e7          	jalr	852(ra) # 80006d2c <panic>

00000000800079e0 <kalloc>:
    800079e0:	fe010113          	addi	sp,sp,-32
    800079e4:	00813823          	sd	s0,16(sp)
    800079e8:	00913423          	sd	s1,8(sp)
    800079ec:	00113c23          	sd	ra,24(sp)
    800079f0:	02010413          	addi	s0,sp,32
    800079f4:	00004797          	auipc	a5,0x4
    800079f8:	dec78793          	addi	a5,a5,-532 # 8000b7e0 <kmem>
    800079fc:	0007b483          	ld	s1,0(a5)
    80007a00:	02048063          	beqz	s1,80007a20 <kalloc+0x40>
    80007a04:	0004b703          	ld	a4,0(s1)
    80007a08:	00001637          	lui	a2,0x1
    80007a0c:	00500593          	li	a1,5
    80007a10:	00048513          	mv	a0,s1
    80007a14:	00e7b023          	sd	a4,0(a5)
    80007a18:	00000097          	auipc	ra,0x0
    80007a1c:	400080e7          	jalr	1024(ra) # 80007e18 <__memset>
    80007a20:	01813083          	ld	ra,24(sp)
    80007a24:	01013403          	ld	s0,16(sp)
    80007a28:	00048513          	mv	a0,s1
    80007a2c:	00813483          	ld	s1,8(sp)
    80007a30:	02010113          	addi	sp,sp,32
    80007a34:	00008067          	ret

0000000080007a38 <initlock>:
    80007a38:	ff010113          	addi	sp,sp,-16
    80007a3c:	00813423          	sd	s0,8(sp)
    80007a40:	01010413          	addi	s0,sp,16
    80007a44:	00813403          	ld	s0,8(sp)
    80007a48:	00b53423          	sd	a1,8(a0)
    80007a4c:	00052023          	sw	zero,0(a0)
    80007a50:	00053823          	sd	zero,16(a0)
    80007a54:	01010113          	addi	sp,sp,16
    80007a58:	00008067          	ret

0000000080007a5c <acquire>:
    80007a5c:	fe010113          	addi	sp,sp,-32
    80007a60:	00813823          	sd	s0,16(sp)
    80007a64:	00913423          	sd	s1,8(sp)
    80007a68:	00113c23          	sd	ra,24(sp)
    80007a6c:	01213023          	sd	s2,0(sp)
    80007a70:	02010413          	addi	s0,sp,32
    80007a74:	00050493          	mv	s1,a0
    80007a78:	10002973          	csrr	s2,sstatus
    80007a7c:	100027f3          	csrr	a5,sstatus
    80007a80:	ffd7f793          	andi	a5,a5,-3
    80007a84:	10079073          	csrw	sstatus,a5
    80007a88:	fffff097          	auipc	ra,0xfffff
    80007a8c:	8e0080e7          	jalr	-1824(ra) # 80006368 <mycpu>
    80007a90:	07852783          	lw	a5,120(a0)
    80007a94:	06078e63          	beqz	a5,80007b10 <acquire+0xb4>
    80007a98:	fffff097          	auipc	ra,0xfffff
    80007a9c:	8d0080e7          	jalr	-1840(ra) # 80006368 <mycpu>
    80007aa0:	07852783          	lw	a5,120(a0)
    80007aa4:	0004a703          	lw	a4,0(s1)
    80007aa8:	0017879b          	addiw	a5,a5,1
    80007aac:	06f52c23          	sw	a5,120(a0)
    80007ab0:	04071063          	bnez	a4,80007af0 <acquire+0x94>
    80007ab4:	00100713          	li	a4,1
    80007ab8:	00070793          	mv	a5,a4
    80007abc:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80007ac0:	0007879b          	sext.w	a5,a5
    80007ac4:	fe079ae3          	bnez	a5,80007ab8 <acquire+0x5c>
    80007ac8:	0ff0000f          	fence
    80007acc:	fffff097          	auipc	ra,0xfffff
    80007ad0:	89c080e7          	jalr	-1892(ra) # 80006368 <mycpu>
    80007ad4:	01813083          	ld	ra,24(sp)
    80007ad8:	01013403          	ld	s0,16(sp)
    80007adc:	00a4b823          	sd	a0,16(s1)
    80007ae0:	00013903          	ld	s2,0(sp)
    80007ae4:	00813483          	ld	s1,8(sp)
    80007ae8:	02010113          	addi	sp,sp,32
    80007aec:	00008067          	ret
    80007af0:	0104b903          	ld	s2,16(s1)
    80007af4:	fffff097          	auipc	ra,0xfffff
    80007af8:	874080e7          	jalr	-1932(ra) # 80006368 <mycpu>
    80007afc:	faa91ce3          	bne	s2,a0,80007ab4 <acquire+0x58>
    80007b00:	00002517          	auipc	a0,0x2
    80007b04:	e2850513          	addi	a0,a0,-472 # 80009928 <digits+0x20>
    80007b08:	fffff097          	auipc	ra,0xfffff
    80007b0c:	224080e7          	jalr	548(ra) # 80006d2c <panic>
    80007b10:	00195913          	srli	s2,s2,0x1
    80007b14:	fffff097          	auipc	ra,0xfffff
    80007b18:	854080e7          	jalr	-1964(ra) # 80006368 <mycpu>
    80007b1c:	00197913          	andi	s2,s2,1
    80007b20:	07252e23          	sw	s2,124(a0)
    80007b24:	f75ff06f          	j	80007a98 <acquire+0x3c>

0000000080007b28 <release>:
    80007b28:	fe010113          	addi	sp,sp,-32
    80007b2c:	00813823          	sd	s0,16(sp)
    80007b30:	00113c23          	sd	ra,24(sp)
    80007b34:	00913423          	sd	s1,8(sp)
    80007b38:	01213023          	sd	s2,0(sp)
    80007b3c:	02010413          	addi	s0,sp,32
    80007b40:	00052783          	lw	a5,0(a0)
    80007b44:	00079a63          	bnez	a5,80007b58 <release+0x30>
    80007b48:	00002517          	auipc	a0,0x2
    80007b4c:	de850513          	addi	a0,a0,-536 # 80009930 <digits+0x28>
    80007b50:	fffff097          	auipc	ra,0xfffff
    80007b54:	1dc080e7          	jalr	476(ra) # 80006d2c <panic>
    80007b58:	01053903          	ld	s2,16(a0)
    80007b5c:	00050493          	mv	s1,a0
    80007b60:	fffff097          	auipc	ra,0xfffff
    80007b64:	808080e7          	jalr	-2040(ra) # 80006368 <mycpu>
    80007b68:	fea910e3          	bne	s2,a0,80007b48 <release+0x20>
    80007b6c:	0004b823          	sd	zero,16(s1)
    80007b70:	0ff0000f          	fence
    80007b74:	0f50000f          	fence	iorw,ow
    80007b78:	0804a02f          	amoswap.w	zero,zero,(s1)
    80007b7c:	ffffe097          	auipc	ra,0xffffe
    80007b80:	7ec080e7          	jalr	2028(ra) # 80006368 <mycpu>
    80007b84:	100027f3          	csrr	a5,sstatus
    80007b88:	0027f793          	andi	a5,a5,2
    80007b8c:	04079a63          	bnez	a5,80007be0 <release+0xb8>
    80007b90:	07852783          	lw	a5,120(a0)
    80007b94:	02f05e63          	blez	a5,80007bd0 <release+0xa8>
    80007b98:	fff7871b          	addiw	a4,a5,-1
    80007b9c:	06e52c23          	sw	a4,120(a0)
    80007ba0:	00071c63          	bnez	a4,80007bb8 <release+0x90>
    80007ba4:	07c52783          	lw	a5,124(a0)
    80007ba8:	00078863          	beqz	a5,80007bb8 <release+0x90>
    80007bac:	100027f3          	csrr	a5,sstatus
    80007bb0:	0027e793          	ori	a5,a5,2
    80007bb4:	10079073          	csrw	sstatus,a5
    80007bb8:	01813083          	ld	ra,24(sp)
    80007bbc:	01013403          	ld	s0,16(sp)
    80007bc0:	00813483          	ld	s1,8(sp)
    80007bc4:	00013903          	ld	s2,0(sp)
    80007bc8:	02010113          	addi	sp,sp,32
    80007bcc:	00008067          	ret
    80007bd0:	00002517          	auipc	a0,0x2
    80007bd4:	d8050513          	addi	a0,a0,-640 # 80009950 <digits+0x48>
    80007bd8:	fffff097          	auipc	ra,0xfffff
    80007bdc:	154080e7          	jalr	340(ra) # 80006d2c <panic>
    80007be0:	00002517          	auipc	a0,0x2
    80007be4:	d5850513          	addi	a0,a0,-680 # 80009938 <digits+0x30>
    80007be8:	fffff097          	auipc	ra,0xfffff
    80007bec:	144080e7          	jalr	324(ra) # 80006d2c <panic>

0000000080007bf0 <holding>:
    80007bf0:	00052783          	lw	a5,0(a0)
    80007bf4:	00079663          	bnez	a5,80007c00 <holding+0x10>
    80007bf8:	00000513          	li	a0,0
    80007bfc:	00008067          	ret
    80007c00:	fe010113          	addi	sp,sp,-32
    80007c04:	00813823          	sd	s0,16(sp)
    80007c08:	00913423          	sd	s1,8(sp)
    80007c0c:	00113c23          	sd	ra,24(sp)
    80007c10:	02010413          	addi	s0,sp,32
    80007c14:	01053483          	ld	s1,16(a0)
    80007c18:	ffffe097          	auipc	ra,0xffffe
    80007c1c:	750080e7          	jalr	1872(ra) # 80006368 <mycpu>
    80007c20:	01813083          	ld	ra,24(sp)
    80007c24:	01013403          	ld	s0,16(sp)
    80007c28:	40a48533          	sub	a0,s1,a0
    80007c2c:	00153513          	seqz	a0,a0
    80007c30:	00813483          	ld	s1,8(sp)
    80007c34:	02010113          	addi	sp,sp,32
    80007c38:	00008067          	ret

0000000080007c3c <push_off>:
    80007c3c:	fe010113          	addi	sp,sp,-32
    80007c40:	00813823          	sd	s0,16(sp)
    80007c44:	00113c23          	sd	ra,24(sp)
    80007c48:	00913423          	sd	s1,8(sp)
    80007c4c:	02010413          	addi	s0,sp,32
    80007c50:	100024f3          	csrr	s1,sstatus
    80007c54:	100027f3          	csrr	a5,sstatus
    80007c58:	ffd7f793          	andi	a5,a5,-3
    80007c5c:	10079073          	csrw	sstatus,a5
    80007c60:	ffffe097          	auipc	ra,0xffffe
    80007c64:	708080e7          	jalr	1800(ra) # 80006368 <mycpu>
    80007c68:	07852783          	lw	a5,120(a0)
    80007c6c:	02078663          	beqz	a5,80007c98 <push_off+0x5c>
    80007c70:	ffffe097          	auipc	ra,0xffffe
    80007c74:	6f8080e7          	jalr	1784(ra) # 80006368 <mycpu>
    80007c78:	07852783          	lw	a5,120(a0)
    80007c7c:	01813083          	ld	ra,24(sp)
    80007c80:	01013403          	ld	s0,16(sp)
    80007c84:	0017879b          	addiw	a5,a5,1
    80007c88:	06f52c23          	sw	a5,120(a0)
    80007c8c:	00813483          	ld	s1,8(sp)
    80007c90:	02010113          	addi	sp,sp,32
    80007c94:	00008067          	ret
    80007c98:	0014d493          	srli	s1,s1,0x1
    80007c9c:	ffffe097          	auipc	ra,0xffffe
    80007ca0:	6cc080e7          	jalr	1740(ra) # 80006368 <mycpu>
    80007ca4:	0014f493          	andi	s1,s1,1
    80007ca8:	06952e23          	sw	s1,124(a0)
    80007cac:	fc5ff06f          	j	80007c70 <push_off+0x34>

0000000080007cb0 <pop_off>:
    80007cb0:	ff010113          	addi	sp,sp,-16
    80007cb4:	00813023          	sd	s0,0(sp)
    80007cb8:	00113423          	sd	ra,8(sp)
    80007cbc:	01010413          	addi	s0,sp,16
    80007cc0:	ffffe097          	auipc	ra,0xffffe
    80007cc4:	6a8080e7          	jalr	1704(ra) # 80006368 <mycpu>
    80007cc8:	100027f3          	csrr	a5,sstatus
    80007ccc:	0027f793          	andi	a5,a5,2
    80007cd0:	04079663          	bnez	a5,80007d1c <pop_off+0x6c>
    80007cd4:	07852783          	lw	a5,120(a0)
    80007cd8:	02f05a63          	blez	a5,80007d0c <pop_off+0x5c>
    80007cdc:	fff7871b          	addiw	a4,a5,-1
    80007ce0:	06e52c23          	sw	a4,120(a0)
    80007ce4:	00071c63          	bnez	a4,80007cfc <pop_off+0x4c>
    80007ce8:	07c52783          	lw	a5,124(a0)
    80007cec:	00078863          	beqz	a5,80007cfc <pop_off+0x4c>
    80007cf0:	100027f3          	csrr	a5,sstatus
    80007cf4:	0027e793          	ori	a5,a5,2
    80007cf8:	10079073          	csrw	sstatus,a5
    80007cfc:	00813083          	ld	ra,8(sp)
    80007d00:	00013403          	ld	s0,0(sp)
    80007d04:	01010113          	addi	sp,sp,16
    80007d08:	00008067          	ret
    80007d0c:	00002517          	auipc	a0,0x2
    80007d10:	c4450513          	addi	a0,a0,-956 # 80009950 <digits+0x48>
    80007d14:	fffff097          	auipc	ra,0xfffff
    80007d18:	018080e7          	jalr	24(ra) # 80006d2c <panic>
    80007d1c:	00002517          	auipc	a0,0x2
    80007d20:	c1c50513          	addi	a0,a0,-996 # 80009938 <digits+0x30>
    80007d24:	fffff097          	auipc	ra,0xfffff
    80007d28:	008080e7          	jalr	8(ra) # 80006d2c <panic>

0000000080007d2c <push_on>:
    80007d2c:	fe010113          	addi	sp,sp,-32
    80007d30:	00813823          	sd	s0,16(sp)
    80007d34:	00113c23          	sd	ra,24(sp)
    80007d38:	00913423          	sd	s1,8(sp)
    80007d3c:	02010413          	addi	s0,sp,32
    80007d40:	100024f3          	csrr	s1,sstatus
    80007d44:	100027f3          	csrr	a5,sstatus
    80007d48:	0027e793          	ori	a5,a5,2
    80007d4c:	10079073          	csrw	sstatus,a5
    80007d50:	ffffe097          	auipc	ra,0xffffe
    80007d54:	618080e7          	jalr	1560(ra) # 80006368 <mycpu>
    80007d58:	07852783          	lw	a5,120(a0)
    80007d5c:	02078663          	beqz	a5,80007d88 <push_on+0x5c>
    80007d60:	ffffe097          	auipc	ra,0xffffe
    80007d64:	608080e7          	jalr	1544(ra) # 80006368 <mycpu>
    80007d68:	07852783          	lw	a5,120(a0)
    80007d6c:	01813083          	ld	ra,24(sp)
    80007d70:	01013403          	ld	s0,16(sp)
    80007d74:	0017879b          	addiw	a5,a5,1
    80007d78:	06f52c23          	sw	a5,120(a0)
    80007d7c:	00813483          	ld	s1,8(sp)
    80007d80:	02010113          	addi	sp,sp,32
    80007d84:	00008067          	ret
    80007d88:	0014d493          	srli	s1,s1,0x1
    80007d8c:	ffffe097          	auipc	ra,0xffffe
    80007d90:	5dc080e7          	jalr	1500(ra) # 80006368 <mycpu>
    80007d94:	0014f493          	andi	s1,s1,1
    80007d98:	06952e23          	sw	s1,124(a0)
    80007d9c:	fc5ff06f          	j	80007d60 <push_on+0x34>

0000000080007da0 <pop_on>:
    80007da0:	ff010113          	addi	sp,sp,-16
    80007da4:	00813023          	sd	s0,0(sp)
    80007da8:	00113423          	sd	ra,8(sp)
    80007dac:	01010413          	addi	s0,sp,16
    80007db0:	ffffe097          	auipc	ra,0xffffe
    80007db4:	5b8080e7          	jalr	1464(ra) # 80006368 <mycpu>
    80007db8:	100027f3          	csrr	a5,sstatus
    80007dbc:	0027f793          	andi	a5,a5,2
    80007dc0:	04078463          	beqz	a5,80007e08 <pop_on+0x68>
    80007dc4:	07852783          	lw	a5,120(a0)
    80007dc8:	02f05863          	blez	a5,80007df8 <pop_on+0x58>
    80007dcc:	fff7879b          	addiw	a5,a5,-1
    80007dd0:	06f52c23          	sw	a5,120(a0)
    80007dd4:	07853783          	ld	a5,120(a0)
    80007dd8:	00079863          	bnez	a5,80007de8 <pop_on+0x48>
    80007ddc:	100027f3          	csrr	a5,sstatus
    80007de0:	ffd7f793          	andi	a5,a5,-3
    80007de4:	10079073          	csrw	sstatus,a5
    80007de8:	00813083          	ld	ra,8(sp)
    80007dec:	00013403          	ld	s0,0(sp)
    80007df0:	01010113          	addi	sp,sp,16
    80007df4:	00008067          	ret
    80007df8:	00002517          	auipc	a0,0x2
    80007dfc:	b8050513          	addi	a0,a0,-1152 # 80009978 <digits+0x70>
    80007e00:	fffff097          	auipc	ra,0xfffff
    80007e04:	f2c080e7          	jalr	-212(ra) # 80006d2c <panic>
    80007e08:	00002517          	auipc	a0,0x2
    80007e0c:	b5050513          	addi	a0,a0,-1200 # 80009958 <digits+0x50>
    80007e10:	fffff097          	auipc	ra,0xfffff
    80007e14:	f1c080e7          	jalr	-228(ra) # 80006d2c <panic>

0000000080007e18 <__memset>:
    80007e18:	ff010113          	addi	sp,sp,-16
    80007e1c:	00813423          	sd	s0,8(sp)
    80007e20:	01010413          	addi	s0,sp,16
    80007e24:	1a060e63          	beqz	a2,80007fe0 <__memset+0x1c8>
    80007e28:	40a007b3          	neg	a5,a0
    80007e2c:	0077f793          	andi	a5,a5,7
    80007e30:	00778693          	addi	a3,a5,7
    80007e34:	00b00813          	li	a6,11
    80007e38:	0ff5f593          	andi	a1,a1,255
    80007e3c:	fff6071b          	addiw	a4,a2,-1
    80007e40:	1b06e663          	bltu	a3,a6,80007fec <__memset+0x1d4>
    80007e44:	1cd76463          	bltu	a4,a3,8000800c <__memset+0x1f4>
    80007e48:	1a078e63          	beqz	a5,80008004 <__memset+0x1ec>
    80007e4c:	00b50023          	sb	a1,0(a0)
    80007e50:	00100713          	li	a4,1
    80007e54:	1ae78463          	beq	a5,a4,80007ffc <__memset+0x1e4>
    80007e58:	00b500a3          	sb	a1,1(a0)
    80007e5c:	00200713          	li	a4,2
    80007e60:	1ae78a63          	beq	a5,a4,80008014 <__memset+0x1fc>
    80007e64:	00b50123          	sb	a1,2(a0)
    80007e68:	00300713          	li	a4,3
    80007e6c:	18e78463          	beq	a5,a4,80007ff4 <__memset+0x1dc>
    80007e70:	00b501a3          	sb	a1,3(a0)
    80007e74:	00400713          	li	a4,4
    80007e78:	1ae78263          	beq	a5,a4,8000801c <__memset+0x204>
    80007e7c:	00b50223          	sb	a1,4(a0)
    80007e80:	00500713          	li	a4,5
    80007e84:	1ae78063          	beq	a5,a4,80008024 <__memset+0x20c>
    80007e88:	00b502a3          	sb	a1,5(a0)
    80007e8c:	00700713          	li	a4,7
    80007e90:	18e79e63          	bne	a5,a4,8000802c <__memset+0x214>
    80007e94:	00b50323          	sb	a1,6(a0)
    80007e98:	00700e93          	li	t4,7
    80007e9c:	00859713          	slli	a4,a1,0x8
    80007ea0:	00e5e733          	or	a4,a1,a4
    80007ea4:	01059e13          	slli	t3,a1,0x10
    80007ea8:	01c76e33          	or	t3,a4,t3
    80007eac:	01859313          	slli	t1,a1,0x18
    80007eb0:	006e6333          	or	t1,t3,t1
    80007eb4:	02059893          	slli	a7,a1,0x20
    80007eb8:	40f60e3b          	subw	t3,a2,a5
    80007ebc:	011368b3          	or	a7,t1,a7
    80007ec0:	02859813          	slli	a6,a1,0x28
    80007ec4:	0108e833          	or	a6,a7,a6
    80007ec8:	03059693          	slli	a3,a1,0x30
    80007ecc:	003e589b          	srliw	a7,t3,0x3
    80007ed0:	00d866b3          	or	a3,a6,a3
    80007ed4:	03859713          	slli	a4,a1,0x38
    80007ed8:	00389813          	slli	a6,a7,0x3
    80007edc:	00f507b3          	add	a5,a0,a5
    80007ee0:	00e6e733          	or	a4,a3,a4
    80007ee4:	000e089b          	sext.w	a7,t3
    80007ee8:	00f806b3          	add	a3,a6,a5
    80007eec:	00e7b023          	sd	a4,0(a5)
    80007ef0:	00878793          	addi	a5,a5,8
    80007ef4:	fed79ce3          	bne	a5,a3,80007eec <__memset+0xd4>
    80007ef8:	ff8e7793          	andi	a5,t3,-8
    80007efc:	0007871b          	sext.w	a4,a5
    80007f00:	01d787bb          	addw	a5,a5,t4
    80007f04:	0ce88e63          	beq	a7,a4,80007fe0 <__memset+0x1c8>
    80007f08:	00f50733          	add	a4,a0,a5
    80007f0c:	00b70023          	sb	a1,0(a4)
    80007f10:	0017871b          	addiw	a4,a5,1
    80007f14:	0cc77663          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007f18:	00e50733          	add	a4,a0,a4
    80007f1c:	00b70023          	sb	a1,0(a4)
    80007f20:	0027871b          	addiw	a4,a5,2
    80007f24:	0ac77e63          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007f28:	00e50733          	add	a4,a0,a4
    80007f2c:	00b70023          	sb	a1,0(a4)
    80007f30:	0037871b          	addiw	a4,a5,3
    80007f34:	0ac77663          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007f38:	00e50733          	add	a4,a0,a4
    80007f3c:	00b70023          	sb	a1,0(a4)
    80007f40:	0047871b          	addiw	a4,a5,4
    80007f44:	08c77e63          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007f48:	00e50733          	add	a4,a0,a4
    80007f4c:	00b70023          	sb	a1,0(a4)
    80007f50:	0057871b          	addiw	a4,a5,5
    80007f54:	08c77663          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007f58:	00e50733          	add	a4,a0,a4
    80007f5c:	00b70023          	sb	a1,0(a4)
    80007f60:	0067871b          	addiw	a4,a5,6
    80007f64:	06c77e63          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007f68:	00e50733          	add	a4,a0,a4
    80007f6c:	00b70023          	sb	a1,0(a4)
    80007f70:	0077871b          	addiw	a4,a5,7
    80007f74:	06c77663          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007f78:	00e50733          	add	a4,a0,a4
    80007f7c:	00b70023          	sb	a1,0(a4)
    80007f80:	0087871b          	addiw	a4,a5,8
    80007f84:	04c77e63          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007f88:	00e50733          	add	a4,a0,a4
    80007f8c:	00b70023          	sb	a1,0(a4)
    80007f90:	0097871b          	addiw	a4,a5,9
    80007f94:	04c77663          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007f98:	00e50733          	add	a4,a0,a4
    80007f9c:	00b70023          	sb	a1,0(a4)
    80007fa0:	00a7871b          	addiw	a4,a5,10
    80007fa4:	02c77e63          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007fa8:	00e50733          	add	a4,a0,a4
    80007fac:	00b70023          	sb	a1,0(a4)
    80007fb0:	00b7871b          	addiw	a4,a5,11
    80007fb4:	02c77663          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007fb8:	00e50733          	add	a4,a0,a4
    80007fbc:	00b70023          	sb	a1,0(a4)
    80007fc0:	00c7871b          	addiw	a4,a5,12
    80007fc4:	00c77e63          	bgeu	a4,a2,80007fe0 <__memset+0x1c8>
    80007fc8:	00e50733          	add	a4,a0,a4
    80007fcc:	00b70023          	sb	a1,0(a4)
    80007fd0:	00d7879b          	addiw	a5,a5,13
    80007fd4:	00c7f663          	bgeu	a5,a2,80007fe0 <__memset+0x1c8>
    80007fd8:	00f507b3          	add	a5,a0,a5
    80007fdc:	00b78023          	sb	a1,0(a5)
    80007fe0:	00813403          	ld	s0,8(sp)
    80007fe4:	01010113          	addi	sp,sp,16
    80007fe8:	00008067          	ret
    80007fec:	00b00693          	li	a3,11
    80007ff0:	e55ff06f          	j	80007e44 <__memset+0x2c>
    80007ff4:	00300e93          	li	t4,3
    80007ff8:	ea5ff06f          	j	80007e9c <__memset+0x84>
    80007ffc:	00100e93          	li	t4,1
    80008000:	e9dff06f          	j	80007e9c <__memset+0x84>
    80008004:	00000e93          	li	t4,0
    80008008:	e95ff06f          	j	80007e9c <__memset+0x84>
    8000800c:	00000793          	li	a5,0
    80008010:	ef9ff06f          	j	80007f08 <__memset+0xf0>
    80008014:	00200e93          	li	t4,2
    80008018:	e85ff06f          	j	80007e9c <__memset+0x84>
    8000801c:	00400e93          	li	t4,4
    80008020:	e7dff06f          	j	80007e9c <__memset+0x84>
    80008024:	00500e93          	li	t4,5
    80008028:	e75ff06f          	j	80007e9c <__memset+0x84>
    8000802c:	00600e93          	li	t4,6
    80008030:	e6dff06f          	j	80007e9c <__memset+0x84>

0000000080008034 <__memmove>:
    80008034:	ff010113          	addi	sp,sp,-16
    80008038:	00813423          	sd	s0,8(sp)
    8000803c:	01010413          	addi	s0,sp,16
    80008040:	0e060863          	beqz	a2,80008130 <__memmove+0xfc>
    80008044:	fff6069b          	addiw	a3,a2,-1
    80008048:	0006881b          	sext.w	a6,a3
    8000804c:	0ea5e863          	bltu	a1,a0,8000813c <__memmove+0x108>
    80008050:	00758713          	addi	a4,a1,7
    80008054:	00a5e7b3          	or	a5,a1,a0
    80008058:	40a70733          	sub	a4,a4,a0
    8000805c:	0077f793          	andi	a5,a5,7
    80008060:	00f73713          	sltiu	a4,a4,15
    80008064:	00174713          	xori	a4,a4,1
    80008068:	0017b793          	seqz	a5,a5
    8000806c:	00e7f7b3          	and	a5,a5,a4
    80008070:	10078863          	beqz	a5,80008180 <__memmove+0x14c>
    80008074:	00900793          	li	a5,9
    80008078:	1107f463          	bgeu	a5,a6,80008180 <__memmove+0x14c>
    8000807c:	0036581b          	srliw	a6,a2,0x3
    80008080:	fff8081b          	addiw	a6,a6,-1
    80008084:	02081813          	slli	a6,a6,0x20
    80008088:	01d85893          	srli	a7,a6,0x1d
    8000808c:	00858813          	addi	a6,a1,8
    80008090:	00058793          	mv	a5,a1
    80008094:	00050713          	mv	a4,a0
    80008098:	01088833          	add	a6,a7,a6
    8000809c:	0007b883          	ld	a7,0(a5)
    800080a0:	00878793          	addi	a5,a5,8
    800080a4:	00870713          	addi	a4,a4,8
    800080a8:	ff173c23          	sd	a7,-8(a4)
    800080ac:	ff0798e3          	bne	a5,a6,8000809c <__memmove+0x68>
    800080b0:	ff867713          	andi	a4,a2,-8
    800080b4:	02071793          	slli	a5,a4,0x20
    800080b8:	0207d793          	srli	a5,a5,0x20
    800080bc:	00f585b3          	add	a1,a1,a5
    800080c0:	40e686bb          	subw	a3,a3,a4
    800080c4:	00f507b3          	add	a5,a0,a5
    800080c8:	06e60463          	beq	a2,a4,80008130 <__memmove+0xfc>
    800080cc:	0005c703          	lbu	a4,0(a1)
    800080d0:	00e78023          	sb	a4,0(a5)
    800080d4:	04068e63          	beqz	a3,80008130 <__memmove+0xfc>
    800080d8:	0015c603          	lbu	a2,1(a1)
    800080dc:	00100713          	li	a4,1
    800080e0:	00c780a3          	sb	a2,1(a5)
    800080e4:	04e68663          	beq	a3,a4,80008130 <__memmove+0xfc>
    800080e8:	0025c603          	lbu	a2,2(a1)
    800080ec:	00200713          	li	a4,2
    800080f0:	00c78123          	sb	a2,2(a5)
    800080f4:	02e68e63          	beq	a3,a4,80008130 <__memmove+0xfc>
    800080f8:	0035c603          	lbu	a2,3(a1)
    800080fc:	00300713          	li	a4,3
    80008100:	00c781a3          	sb	a2,3(a5)
    80008104:	02e68663          	beq	a3,a4,80008130 <__memmove+0xfc>
    80008108:	0045c603          	lbu	a2,4(a1)
    8000810c:	00400713          	li	a4,4
    80008110:	00c78223          	sb	a2,4(a5)
    80008114:	00e68e63          	beq	a3,a4,80008130 <__memmove+0xfc>
    80008118:	0055c603          	lbu	a2,5(a1)
    8000811c:	00500713          	li	a4,5
    80008120:	00c782a3          	sb	a2,5(a5)
    80008124:	00e68663          	beq	a3,a4,80008130 <__memmove+0xfc>
    80008128:	0065c703          	lbu	a4,6(a1)
    8000812c:	00e78323          	sb	a4,6(a5)
    80008130:	00813403          	ld	s0,8(sp)
    80008134:	01010113          	addi	sp,sp,16
    80008138:	00008067          	ret
    8000813c:	02061713          	slli	a4,a2,0x20
    80008140:	02075713          	srli	a4,a4,0x20
    80008144:	00e587b3          	add	a5,a1,a4
    80008148:	f0f574e3          	bgeu	a0,a5,80008050 <__memmove+0x1c>
    8000814c:	02069613          	slli	a2,a3,0x20
    80008150:	02065613          	srli	a2,a2,0x20
    80008154:	fff64613          	not	a2,a2
    80008158:	00e50733          	add	a4,a0,a4
    8000815c:	00c78633          	add	a2,a5,a2
    80008160:	fff7c683          	lbu	a3,-1(a5)
    80008164:	fff78793          	addi	a5,a5,-1
    80008168:	fff70713          	addi	a4,a4,-1
    8000816c:	00d70023          	sb	a3,0(a4)
    80008170:	fec798e3          	bne	a5,a2,80008160 <__memmove+0x12c>
    80008174:	00813403          	ld	s0,8(sp)
    80008178:	01010113          	addi	sp,sp,16
    8000817c:	00008067          	ret
    80008180:	02069713          	slli	a4,a3,0x20
    80008184:	02075713          	srli	a4,a4,0x20
    80008188:	00170713          	addi	a4,a4,1
    8000818c:	00e50733          	add	a4,a0,a4
    80008190:	00050793          	mv	a5,a0
    80008194:	0005c683          	lbu	a3,0(a1)
    80008198:	00178793          	addi	a5,a5,1
    8000819c:	00158593          	addi	a1,a1,1
    800081a0:	fed78fa3          	sb	a3,-1(a5)
    800081a4:	fee798e3          	bne	a5,a4,80008194 <__memmove+0x160>
    800081a8:	f89ff06f          	j	80008130 <__memmove+0xfc>
	...
