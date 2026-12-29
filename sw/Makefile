# Build a C program and run it on EvRV in simulation.
# Usage (from the repo root): make -C sw run PROG=return42

PROG ?= return42

CC      := riscv64-unknown-elf-gcc
OBJCOPY := riscv64-unknown-elf-objcopy
CFLAGS  := -march=rv32i -mabi=ilp32 -O1 -Wall -ffreestanding
LDFLAGS := -nostdlib -nostartfiles -T common/link.ld -Wl,--no-warn-rwx-segments

BUILD := ../build
BOARD := ../fpga/de1soc/evrv
SRCS  := common/start.S $(wildcard $(PROG)/*.c)
RTL   := $(wildcard ../rtl/*.v)
TB    := ../sim/c_program_tb.v

.PHONY: run board
run: $(BUILD)/c_program_tb.vvp $(BUILD)/$(PROG).hex
	vvp -n $(BUILD)/c_program_tb.vvp +HEX=$(BUILD)/$(PROG).hex

# Put a program in the Quartus project, padded to fill the whole 16 KB memory
# and split into one file per byte lane
board: $(BUILD)/$(PROG).elf
	$(OBJCOPY) -O binary --gap-fill 0 --pad-to 0x4000 $< $(BUILD)/$(PROG)_board.bin
	od -An -tx1 -v -w4 $(BUILD)/$(PROG)_board.bin | \
	    awk '{ for (i = 0; i < 4; i++) print $$(i+1) > ("$(BOARD)/program_" i ".hex") }'

$(BUILD)/$(PROG).elf: $(SRCS) common/link.ld
	mkdir -p $(BUILD)
	$(CC) $(CFLAGS) $(LDFLAGS) $(SRCS) -lgcc -o $@

$(BUILD)/$(PROG).hex: $(BUILD)/$(PROG).elf
	$(OBJCOPY) -O binary $< $(BUILD)/$(PROG).bin
	od -An -tx4 -v -w4 $(BUILD)/$(PROG).bin | tr -d ' ' > $@

$(BUILD)/c_program_tb.vvp: $(TB) $(RTL)
	mkdir -p $(BUILD)
	iverilog -o $@ $(TB) $(RTL)
