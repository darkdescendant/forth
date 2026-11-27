
TARGET := forth
PLATFORM := linux_x86_64

BUILD := build
OBJ_DIR := $(BUILD)/obj
SYM_DIR := $(BUILD)/sym
BIN_DIR := $(BUILD)/bin

AS      := nasm
ASFLAGS := -f elf64 -g -F dwarf -I inc/ -I src/ -w+error=label-orphan
LD      := ld
LDFLAGS := 

SRCS := $(wildcard src/*.asm) platform/$(PLATFORM).asm
OBJS := $(SRCS:%.asm=$(OBJ_DIR)/%.o)
DEPS := $(OBJS:.o=.d)

BIN  := $(BIN_DIR)/$(TARGET)
SYM  := $(SYM_DIR)/$(TARGET).debug


.PHONY: all run clean
.DELETE_ON_ERROR:


all: compile_commands.json $(BIN)

$(BIN): $(OBJS)
	@mkdir -p $(BIN_DIR) $(SYM_DIR)
	$(LD) $(LDFLAGS) -o $@ $^
	objcopy --only-keep-debug $@ $(SYM)
	objcopy --strip-all --add-gnu-debuglink=$(SYM) $@
	@ln -sfn ../sym $(BIN_DIR)/.debug

$(OBJ_DIR)/%.o: %.asm
	@mkdir -p $(@D)
	$(AS) $(ASFLAGS) -MD $(@:.o=.d) -MP -o $@ $(abspath $<)

# For asm-lsp: tells it how to assemble each file, so the editor shows
# real NASM errors. Regenerated when the Makefile or the file list changes.
compile_commands.json: Makefile $(SRCS)
	@printf '[\n' > $@
	@first=1; for f in $(SRCS); do \
	  [ $$first = 1 ] || printf ',\n' >> $@; first=0; \
	  printf '  {"directory": "%s", "file": "%s", "command": "$(AS) $(ASFLAGS) -o /dev/null %s"}' \
	    "$(CURDIR)" "$(CURDIR)/$$f" "$$f" >> $@; \
	done
	@printf '\n]\n' >> $@

run: $(BIN)
	./$(BIN)

clean:
	rm -rf $(BUILD)

-include $(DEPS)


