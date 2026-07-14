OUTPUT_ARCH("riscv")

ENTRY(_start)

/* QSPI XIP window: CPU 0x60000000 maps to flash physical offset 0x07000000. */
MEMORY {
    xip (rx) : ORIGIN = 0x60000000, LENGTH = 0x01000000
}

SECTIONS {
    . = 0x60000000;

    .text : {
        KEEP(*(.text.boot))         /* _start must be at the reset vector */
        *(.text .text.*)
        *(.rodata .rodata.*)

        . = ALIGN(4);
        _payload_start = .;
        KEEP(*(.payload))
        . = ALIGN(4);
        _payload_end = .;
    } >xip

    /DISCARD/ : {
        *(.eh_frame .eh_frame.* .riscv.* .comment .note .note.*)
    }
}
