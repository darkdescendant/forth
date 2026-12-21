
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

SRCS := $(wildcard src/*.asm) $(wildcard tests/*.asm) platform/$(PLATFORM).asm
OBJS := $(SRCS:%.asm=$(OBJ_DIR)/%.o)
DEPS := $(OBJS:.o=.d)

BIN  := $(BIN_DIR)/$(TARGET)
SYM  := $(SYM_DIR)/$(TARGET).debug

TESTS := $(wildcard tests/*.in)
STD   := $(wildcard tests/std/*.fs)


.PHONY: all run clean test todo regen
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

# Each tests/NAME.in is fed to the program on stdin; its stdout must match
# tests/NAME.expected exactly. On a mismatch the diff is shown (- expected,
# + actual) and a "file:1:" line is printed so the quickfix list can jump to
# the failing test.
#
# Each tests/std/NAME.fs holds T{ ... -> ... }T tests and is loaded after
# tests/tester.fs. It passes if the program exits normally, prints no
# TEST FAILURE or ERROR, and reaches the DONE printed at the end of the file.
test: $(BIN)
	@pass=0; fail=0; \
	for t in $(TESTS); do \
	  exp=$${t%.in}.expected; \
	  if ./$(BIN) < $$t | diff -u --text --label expected --label actual $$exp -; then \
	    echo "PASS $$t"; pass=$$((pass + 1)); \
	  else \
	    echo "$$t:1: FAIL (output differs from $$exp)"; fail=$$((fail + 1)); \
	  fi; \
	done; \
	for t in $(STD); do \
	  out=$$(cat tests/tester.fs $$t | timeout 10 ./$(BIN) 2>&1); status=$$?; \
	  bad=$$(printf '%s\n' "$$out" | grep -a -E 'TEST FAILURE|ERROR'); \
	  if [ $$status -eq 0 ] && [ -z "$$bad" ] && \
	     printf '%s\n' "$$out" | grep -a -q DONE; then \
	    echo "PASS $$t"; pass=$$((pass + 1)); \
	  else \
	    [ -z "$$bad" ] || printf '%s\n' "$$bad"; \
	    echo "$$t:1: FAIL (exit status $$status)"; fail=$$((fail + 1)); \
	  fi; \
	done; \
	echo "$$pass passed, $$fail failed"; \
	[ $$fail -eq 0 ]

# tests/todo/ holds T{ }T tests for words that are not written yet, in
# the order to write them. Same rules as tests/std. When a file passes,
# move it into tests/std (git mv) so make test keeps checking it.
todo: $(BIN)
	@$(MAKE) --no-print-directory test TESTS= STD="$(sort $(wildcard tests/todo/*.fs))"

# Overwrite every tests/NAME.expected with the program's current output.
# It records whatever the program prints, bugs included: check the output
# first (e.g. ./build/bin/forth < tests/echo.in), then review "git diff tests/".
regen: $(BIN)
	@for t in $(TESTS); do \
	  ./$(BIN) < $$t > $${t%.in}.expected; \
	  echo "regenerated $${t%.in}.expected"; \
	done

clean:
	rm -rf $(BUILD)

-include $(DEPS)


