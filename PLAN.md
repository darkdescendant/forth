# Forth in x86-64 Assembly: Plan

## Decisions

| Topic | Choice | Notes |
|---|---|---|
| Target | x86-64 Linux, static ELF, no libc | Only a few syscalls, all in one platform file |
| Assembler | NASM (Intel syntax) | `nasm -f elf64 -g -F dwarf` |
| Linker | GNU `ld` | |
| Build | GNU Make | `:make` in nvim, errors go to quickfix |
| Threading | Indirect threaded (ITC) | Could change to direct threading later |
| Cell | 64-bit | |
| Editor | nvim / LazyVim | NASM treesitter, asm-lsp, Termdebug, nvim-dap with gdb DAP |

### Register map (proposed, decide in Phase 2)

| Register | Role |
|---|---|
| `rsi` | IP (Forth instruction pointer), so `NEXT` = `lodsq` / `jmp [rax]` |
| `rsp` | Data stack pointer |
| `rbp` | Return stack pointer |
| `rax` | W (current code field address) / scratch |
| others | Scratch. Note that `syscall` overwrites `rcx` and `r11` |

### Planned layout

```
Makefile
src/forth.asm               core: inner interpreter, primitives, outer interpreter
inc/macros.inc              general macros (PUSHM/POPM; later defcode / defword / NEXT)
inc/platform.inc            platform interface: contract, externs, PLAT_EOF
platform/linux_x86_64.asm   the only file that uses `syscall`
lib/core.fs                 Forth-level definitions loaded at startup
tests/                      NAME.in + NAME.expected pairs, run by `make test`
tests/selftest.asm          SELFTEST: hand-threaded primitive checks (until Phase 5)
build/                      generated (git-ignored)
  obj/                      object files, mirroring source dirs (obj/src/, obj/platform/)
  sym/                      split-off debug symbols (forth.debug)
  bin/                      the stripped executable; bin/.debug -> ../sym so gdb finds symbols
```

### Platform interface

The core calls only these routines. Porting to another OS means rewriting
just this file.

| Routine | Purpose |
|---|---|
| `plat_init` | Startup setup the OS needs |
| `plat_key` | Read one byte; return it, or -1 on EOF (buffered later) |
| `plat_emit` | Write one character |
| `plat_bye` | Exit with a status code |

The platform routines must save and restore every register the core relies on
(`rsi`, `rbp`, ...). The `write` and `read` syscalls take their buffer address
in `rsi`.

## Roadmap

- [X] **Phase 0: Tooling**
  - [X] Write `hello.asm`: `write` syscall, then `exit`
  - [X] Write a Makefile (`build/` output, DWARF debug info, `clean` target)
  - [X] `<leader>cb` builds; introduce an error and jump to it from quickfix
  - [X] `<leader>cg` runs it under Termdebug; single-step (`stepi`), view `info registers`
  - [X] git repo + GitHub remote
- [X] **Phase 1: Platform layer**
  - [X] `plat_key`, `plat_emit`, `plat_bye`
  - [X] Test program that echoes stdin to stdout until EOF
  - [X] `make test`: pipe input in, diff against expected output
- [X] **Phase 2: Inner interpreter**
  - [X] Settle the register map; set up the return stack
  - [X] `NEXT`, `DOCOL`, `EXIT`
  - [X] Hand-built threaded word list that prints "HI"
- [ ] **Phase 3: Primitives**
  - [X] Stack: `DUP DROP SWAP OVER ROT >R R>`
  - [X] Arithmetic and logic: `+ - * /MOD AND OR XOR INVERT = < 0=`
  - [ ] Memory: `@ ! C@ C!`, `LIT`
  - [ ] `EMIT`, `KEY`
- [ ] **Phase 4: Dictionary and macros**
  - [ ] Header layout: link field, flags and name length, name, alignment, code field
  - [ ] `defcode` / `defword` / `defvar` / `defconst` macros
  - [ ] Variables: `HERE LATEST STATE BASE`
- [ ] **Phase 5: Outer interpreter**
  - [ ] `WORD`, `FIND`, `>CFA`, `NUMBER`
  - [ ] `INTERPRET`, `QUIT`: a working REPL
- [ ] **Phase 6: Compiler**
  - [ ] `CREATE , [ ] : ; IMMEDIATE HIDDEN '`
  - [ ] `BRANCH`, `0BRANCH`, `LITERAL`
- [ ] **Phase 7: Self-hosting**
  - [ ] Load `lib/core.fs` at startup
  - [ ] `IF ELSE THEN BEGIN UNTIL WHILE REPEAT`, comments, `."`, `.`, `CR`
- [ ] **Phase 8: Testing and polish**
  - [ ] Larger test suite (parts of the standard Forth test suite)
  - [ ] Error handling: unknown words, stack underflow

## nvim cheat sheet (NASM buffers)

| Key / command | Action |
|---|---|
| `<leader>cb` | `make`: reports Build OK / warnings / FAILED; quickfix opens on warnings or errors |
| `<leader>cB` | `make clean all` (full rebuild) |
| `<leader>ce` | Run `build/bin/forth` in a terminal split |
| `<leader>ct` | `make test` |
| `]q` / `[q` | Next / previous error |
| `K` | asm-lsp hover (instruction / register docs) |
| `<leader>cg` | Termdebug on `build/bin/forth` (gdb in a split) |
| `<leader>d…` | nvim-dap (`<leader>db` breakpoint, `<leader>dc` continue, ...) |

Termdebug (`<leader>cg`) opens a gdb window, a program window and your source.
In the source window: `:Break` / `:Clear` (breakpoint at cursor), `:Run`,
`:Step`, `:Over`, `:Finish`, `:Continue`, `:Stop`, `:Asm` (disassembly window).
In the gdb window: `break _start`, `run`, `si` / `ni` (one instruction),
`info registers rax rdi rsi rdx`, `display/x $rax` (show after every step),
`x/8gx $rsp` (memory), `x/s &hello`, `x/i $pc`.
Don't use gdb's `layout` (TUI) commands in Termdebug; they fight with the window.

nvim-dap can't easily feed input to the program's stdin. Use Termdebug for
interactive (REPL) debugging, since it gives the program its own terminal.

gdb settings (Intel syntax, no debuginfod, no pager) are in `~/.config/gdb/gdbinit`.

## Reading

- *jonesforth* (Richard W.M. Jones): i386 GAS, a single very well-commented file
- *Moving Forth* (Brad Rodriguez): threading models and design choices
- Intel SDM vol. 2 / `K` hover in nvim for instruction details
- Linux x86-64 syscall table (`read`=0, `write`=1, `exit`=60)
