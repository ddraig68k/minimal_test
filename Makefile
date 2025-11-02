# Makefile for Y Ddraig ROM
CPU := 68000
TARGET := minimal

# Output files
ELF         = $(TARGET).elf
BINARY      = $(TARGET).bin
SRECORD     = $(TARGET).s68
MAP         = $(TARGET).map
BINARY_EVEN = $(TARGET)_even.bin
BINARY_ODD  = $(TARGET)_odd.bin

# Toolchain
PREFIX := m68k-linux-gnu-
CC      = /usr/bin/$(PREFIX)gcc
LD      = /usr/bin/$(PREFIX)ld
OBJCOPY = /usr/bin/$(PREFIX)objcopy
SIZE    = /usr/bin/$(PREFIX)size
AS      = /usr/bin/$(PREFIX)as

CDEFS := -DDDRAIG68K
CPU   := 68000

ARCH ?= $(CPU)
TUNE ?= $(CPU)
EXTRA_CFLAGS ?=

CFLAGS = -nostartfiles -Wall -Wpedantic -Werror -nostdlib \
         -I. -mcpu=$(CPU) -O2 \
         -mstrict-align -fomit-frame-pointer -ffreestanding \
         -fno-asynchronous-unwind-tables -fno-dwarf2-cfi-asm \
         -fno-ident -fno-guess-branch-probability \
	     -Wa,--register-prefix-optional $(DEFINES) $(CDEFS)

LDFLAGS = -T ddraig68k_rom.ld -Map=$(MAP) -print-memory-usage

GCC_VERSION = $(shell $(CC) -dumpversion)
LIBS = -lgcc

# GCC-version-specific settings
ifneq ($(findstring GCC,$(shell $(CC) --version 2>/dev/null)),)
    CC_VERSION := $(shell $(CC) -dumpfullversion)
    CC_MAJOR   := $(firstword $(subst ., ,$(CC_VERSION)))
    ifeq ($(filter 12 13 14,$(CC_MAJOR)),$(CC_MAJOR))
        CFLAGS += --param=min-pagesize=0
    endif
endif

OBJECTS = startup.o main.o duart.o string.o
ASM_FILES = $(patsubst %.o,%.s,$(filter-out startup.o,$(OBJECTS)))
LST_FILES = $(patsubst %.s,%.lst,$(ASM_FILES))

.PHONY: all clean roms size

# --- Build Targets ---
all: $(BINARY) $(SRECORD) $(LST_FILES) size

$(ELF): $(OBJECTS)
	$(LD) $(LDFLAGS) $^ -o $@ $(LIBS)

$(BINARY): $(ELF)
	$(OBJCOPY) -O binary $< $@

$(SRECORD): $(ELF)
	$(OBJCOPY) -O srec $< $@

roms: $(BINARY)
	@echo "Generating even/odd split binaries..."
	@rm -f $(BINARY_EVEN) $(BINARY_ODD)
	@dd if=$(BINARY) of=$(BINARY_EVEN) bs=2 skip=0 iflag=skip_bytes,count_bytes conv=notrunc 2>/dev/null
	@dd if=$(BINARY) of=$(BINARY_ODD)  bs=2 skip=1 iflag=skip_bytes,count_bytes conv=notrunc 2>/dev/null

size: $(ELF)
	@echo ""
	@$(SIZE) -Ax $(ELF)

# --- Compilation Rules ---
%.s: %.c
	$(CC) -S $(CFLAGS) $(EXTRA_CFLAGS) -o $@ $<
	cp $@ $@.asm  # Keep a backup of the .s file

%.lst: %.s
	$(AS) -alh=$@ $<

%.o: %.s
	$(AS) -o $@ $<


%.o: %.S
	$(CC) -c $(CFLAGS) $(EXTRA_CFLAGS) -o $@ $<

# --- Clean Target ---
clean:
ifeq ($(OS),Windows_NT)
	cmd /c del /q /f *.lst
	cmd /c del /s /q /f *.o
	cmd /c del /q /f *.map
	cmd /c del /q /f *.hex
	cmd /c del /q /f *.bin
	cmd /c del /q /f *.elf
	cmd /c del /q /f *.s68
else
	rm -f *.lst *.LST
	find . -name '*.o' -delete
	rm -f *.a *.map *.hex *.bin *.BIN *.elf *.s68
endif
