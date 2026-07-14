/*
 * ActiveN FPGA bootrom.
 *
 * Runs in place from the QSPI XIP window at 0x60000000 (the core reset
 * vector).  Only SMT thread 0 on PU1 performs the boot sequence; every other
 * hart spins forever (warm-boot handling is left for later).
 *
 * Boot sequence (PU1 / thread 0 only):
 *   1. Bring up the AXI UARTLite (reset FIFOs, interrupts disabled) and print
 *      "SERIAL UP\r\n".
 *   2. Copy the embedded payload into DRAM starting at 0x80000000.
 *   3. Jump to 0x80000000.
 *
 * Memory map used here (CPU-side addresses):
 *   0x40000000  AXI UARTLite  (0x00 RX, 0x04 TX, 0x08 status, 0x0c control)
 *   0x60000000  QSPI XIP window (this bootrom + embedded payload)
 *   0x80000000  DRAM (payload destination)
 */

    .equ UART_BASE,     0x40000000
    .equ UART_TX,       0x04            /* TX FIFO (write)                    */
    .equ UART_STAT,     0x08            /* status: bit3 = TX FIFO full        */
    .equ UART_CTRL,     0x0c            /* control: bit0 rst TX, bit1 rst RX  */
    .equ UART_STAT_TXFULL, 0x08
    .equ UART_CTRL_RSTFIFO, 0x03        /* reset both FIFOs, interrupts off   */

    .equ DRAM_BASE,     0x80000000
    .equ CSR_MHARTID,   0xf14           /* = PU id, 1-based                   */

    .section .text.boot, "ax", @progbits
    .globl _start
_start:
    /*
     * Identity gate: only PU1 (mhartid == 1), SMT thread 0 (a0 == 0) boots.
     * At reset a0 holds the SMT thread id, so it must be tested before it is
     * clobbered.  All other harts fall through to the spin loop.
     */
    bnez    a0, spin
    csrr    t0, CSR_MHARTID
    li      t1, 1
    bne     t0, t1, spin

    /* UART init: reset TX and RX FIFOs, leave interrupts disabled. */
    li      t0, UART_BASE
    li      t1, UART_CTRL_RSTFIFO
    sw      t1, UART_CTRL(t0)

    /* Print the boot banner. */
    la      a1, boot_msg
.Lputs:
    lbu     a0, 0(a1)
    beqz    a0, .Lputs_done
    jal     ra, uart_putc
    addi    a1, a1, 1
    j       .Lputs
.Lputs_done:

    /* Copy the embedded payload into DRAM at 0x80000000 (word loop). */
    la      t0, _payload_start          /* source (XIP)                       */
    la      t1, _payload_end
    li      t2, DRAM_BASE               /* destination                        */
.Lcopy:
    bgeu    t0, t1, .Lcopy_done
    lw      t3, 0(t0)
    sw      t3, 0(t2)
    addi    t0, t0, 4
    addi    t2, t2, 4
    j       .Lcopy
.Lcopy_done:

    /*
     * TODO(sync): store -> instruction-fetch synchronization point.
     * FENCE / FENCE.I are not decoded by the ActiveN core, so no explicit
     * barrier is emitted here; the in-order pipeline is relied upon to make
     * the payload writes above visible to the fetch of 0x80000000 below.  If
     * the core's memory-ordering guarantees ever change, insert the required
     * store->fetch barrier here before the jump.
     */

    /* Enter the payload. */
    li      t0, DRAM_BASE
    jr      t0

/*
 * uart_putc: transmit the byte in a0.
 * Waits until the UARTLite TX FIFO is not full (status bit3 clear) before
 * writing, so the FIFO never overflows.  Clobbers t0, t1.
 */
uart_putc:
    li      t0, UART_BASE
.Ltx_wait:
    lw      t1, UART_STAT(t0)
    andi    t1, t1, UART_STAT_TXFULL
    bnez    t1, .Ltx_wait
    sw      a0, UART_TX(t0)
    ret

/* Harts other than PU1/thread 0 (and future warm-boot threads) spin here. */
spin:
    wfi
    j       spin

    .section .rodata
boot_msg:
    .asciz "SERIAL UP\r\n"

    .section .payload, "a", @progbits
    .balign 4
    .incbin "payload.bin"
