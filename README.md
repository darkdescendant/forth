# Forth in x86-64 Assembly

A small Forth interpreter written from scratch in NASM assembly for x86-64
Linux, modelled on jonesforth. It is a learning project: the aim is to
understand how a Forth works from the inner interpreter up, not to build a
complete or standard Forth.

- Indirect-threaded code, 64-bit cells
- Static ELF binary with no libc; the few syscalls it needs are all in
  `platform/linux_x86_64.asm`
- Primitives are written in assembly; higher-level words such as `IF`,
  `BEGIN … UNTIL`, `.` and `(` are written in Forth in `src/prelude.fs`,
  which is built into the binary and compiled at startup

See [PLAN.md](PLAN.md) for the design decisions and the phase-by-phase plan.

## Requirements

- x86-64 Linux
- [NASM](https://www.nasm.us/) (developed with 3.02)
- GNU binutils: `ld` and `objcopy`
- GNU Make
- Optional: `gdb`, for debugging with the helpers in `tools/forth_gdb.py`

## Building

```sh
make            # builds build/bin/forth
make clean      # removes build/
```

The build also writes `compile_commands.json` so that asm-lsp can show NASM
errors in the editor.

Debug symbols are split off into `build/sym/forth.debug`; the binary in
`build/bin/` is stripped and points to them with a debug link, so gdb finds
them automatically.

`src/prelude.fs` is pulled in with `incbin`, so changes to it take effect
only after a rebuild.

## Running

```sh
make run        # or: ./build/bin/forth
```

At startup the interpreter runs its self-tests (hand-threaded checks of the
primitives, in `tests/selftest.asm`), prints their output, loads the prelude
and then shows a `>` prompt. Type Forth, one line at a time:

```
> 2 3 + .
5
> : SQ DUP * ;
> 7 SQ .
49
> BYE
```

Numbers are read and printed in the current `BASE` (`16 BASE !` for hex).
Comments are `\` to the end of the line, or `( … )` within a line.

## Testing

```sh
make test       # run every test, report pass/fail
make regen      # overwrite every .expected file with the current output
```

Each test is a pair of files: `tests/NAME.in` is fed to the interpreter on
stdin, and its output must match `tests/NAME.expected` exactly. On a
mismatch `make test` prints a diff (`-` expected, `+` actual) and a
`tests/NAME.in:1:` line, so `:make test` in nvim puts failures in the
quickfix list. The expected files include the self-test output.

To add a test, write `tests/NAME.in`, check its output by eye with
`./build/bin/forth < tests/NAME.in`, and then save it as the expected file:

```sh
./build/bin/forth < tests/NAME.in > tests/NAME.expected
```

`make regen` records whatever the program prints, bugs included, so review
`git diff tests/` after running it.

## Debugging

`.gdbinit` loads `tools/forth_gdb.py`, which adds two commands:

- `fsym ADDR` names any address as the nearest label plus an offset
- `fstate [N]` shows W, IP, the thread around IP, the return stack and the
  top N data stack cells

gdb only loads a project `.gdbinit` from a directory on its auto-load safe
path, e.g. add this to `~/.config/gdb/gdbinit`:

```
add-auto-load-safe-path /path/to/this/project/.gdbinit
```

## Layout

```
src/boot.asm              entry point: init, self-tests, prelude, QUIT
src/forth.asm             inner interpreter, primitives, dictionary
src/interpreter.asm       input: TIB, WORD, REFILL, prelude loading
src/prelude.fs            words defined in Forth, compiled at startup
inc/                      macros (NEXT, DEFCODE, DEFWORD, …) and shared definitions
platform/linux_x86_64.asm OS interface: plat_init, plat_key, plat_emit, plat_bye
tests/                    .in / .expected test pairs, selftest.asm
tools/forth_gdb.py        gdb helpers
```
