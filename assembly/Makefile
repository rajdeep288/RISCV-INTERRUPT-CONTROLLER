# Include common settings if needed (optional)
# include ../common/Makefile.common

AS        = riscv64-unknown-elf-as
OBJCOPY   = riscv64-unknown-elf-objcopy
HEXTOOL   = hexdump -e '"%08x\n"'
TARGET    = ex
SRC       = $(TARGET).s
ELF       = $(TARGET).elf
BIN       = $(TARGET).bin
HEX       = $(TARGET).hex

.PHONY: all clean open

all: $(HEX)

$(ELF): $(SRC)
	$(AS) -o $@ $<

$(BIN): $(ELF)
	$(OBJCOPY) -O binary $< $@

$(HEX): $(BIN)
	$(HEXTOOL) $< > $@

open: $(HEX)
	code $(HEX)

clean:
	rm -f $(ELF) $(BIN) $(HEX)


