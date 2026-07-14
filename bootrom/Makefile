# ActiveN FPGA bootrom.
#
# Produces bootrom.bin, a raw flat image linked to run in place from the QSPI
# XIP window at 0x60000000.  The payload (payload.bin) is embedded via .incbin
# at build time; rebuild after replacing it.  Feed bootrom.bin to
# ../proj/tcl/make_flash_image.tcl as the <software.bin> argument.

PREFIX  ?= riscv64-unknown-none-elf-
CC      := $(PREFIX)gcc
OBJCOPY := $(PREFIX)objcopy

CFLAGS   := -mabi=ilp32 -march=rv32i_zicsr -nostdlib -nostartfiles
LDSCRIPT := linker_bootrom.ld
LDFLAGS  := -Wl,-T,$(LDSCRIPT)

.PHONY: all clean

all: bootrom.bin

bootrom.elf: bootrom.S $(LDSCRIPT) payload.bin
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ bootrom.S

bootrom.bin: bootrom.elf
	$(OBJCOPY) -j .text -O binary $< $@

clean:
	rm -f bootrom.elf bootrom.bin
