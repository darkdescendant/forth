# forth_gdb.py -- gdb helpers for debugging the threaded code.
#
# NASM labels have no size, so gdb's own `info symbol` can only name an
# address that is exactly on a label. These helpers name any address as the
# nearest label before it plus an offset, e.g. TEST_NUMBER+0x18.
#
# Commands:
#   fsym ADDR     name an address
#   fstate [N]    W, IP, the thread around IP, return stack, and the top N
#                 (default 6) data stack cells
#
# Register map (PLAN.md): rsi = IP, rax = W, rbp = return stack,
# rsp = data stack.

import bisect
import subprocess

import gdb

_syms = None  # sorted list of (addr, name)
_addrs = None


def _load_symbols():
    """Read every symbol from the debug file with nm, sorted by address."""
    global _syms, _addrs
    if _syms is not None:
        return
    files = [o.filename for o in gdb.objfiles() if o.filename]
    # Prefer the split-off debug file: the binary itself is stripped.
    files.sort(key=lambda f: not f.endswith(".debug"))
    _syms = []
    for f in files:
        try:
            out = subprocess.run(["nm", "-n", f], capture_output=True,
                                 text=True, check=True).stdout
        except (OSError, subprocess.CalledProcessError):
            continue
        for line in out.splitlines():
            parts = line.split()
            # Skip absolute symbols (EQU constants such as SYS_WRITE): they
            # are numbers, not addresses, and would name small values.
            if len(parts) == 3 and parts[1] not in "aA":
                _syms.append((int(parts[0], 16), parts[2]))
        if _syms:
            break
    _syms.sort()
    _addrs = [a for a, _ in _syms]


def name_of(addr):
    """Return 'NAME' or 'NAME+0xOFF' for addr, or None if no label is near."""
    _load_symbols()
    i = bisect.bisect_right(_addrs, addr) - 1
    if i < 0:
        return None
    base, name = _syms[i]
    off = addr - base
    if off > 0x10000:  # too far from any label to mean anything
        return None
    return name if off == 0 else f"{name}+{off:#x}"


def _reg(name):
    return int(gdb.parse_and_eval(f"(unsigned long)${name}"))


def _cell(addr):
    return int(gdb.parse_and_eval(f"*(unsigned long *){addr}"))


def _fmt(value):
    """A cell's value, with a name if it points at a label."""
    n = name_of(value)
    return f"{value:#018x}  {n}" if n else f"{value:#018x}  ({value})"


class FSym(gdb.Command):
    """fsym ADDR -- name ADDR as the nearest label plus an offset."""

    def __init__(self):
        super().__init__("fsym", gdb.COMMAND_DATA)

    def invoke(self, arg, from_tty):
        addr = int(gdb.parse_and_eval(arg))
        print(name_of(addr) or f"{addr:#x}: no label")


class FState(gdb.Command):
    """fstate [N] -- show the Forth machine: W, IP, thread, return and data stacks."""

    def __init__(self):
        super().__init__("fstate", gdb.COMMAND_DATA)

    def invoke(self, arg, from_tty):
        ds_cells = int(arg) if arg.strip() else 6
        w, ip, rp, sp = _reg("rax"), _reg("rsi"), _reg("rbp"), _reg("rsp")

        print(f"W  (rax) {_fmt(w)}")
        print(f"IP (rsi) {ip:#018x}  {name_of(ip) or '?'}")

        print("\nthread (=> is the cell NEXT loaded last):")
        for off in range(-3, 3):
            a = ip + off * 8
            try:
                v = _cell(a)
            except gdb.MemoryError:
                continue
            mark = "=>" if off == -1 else "  "
            print(f" {mark} {name_of(a) or hex(a):<22} {_fmt(v)}")

        print("\nreturn stack (top first: who called whom):")
        try:
            top = int(gdb.parse_and_eval("(unsigned long)&rs_top"))
            depth = (top - rp) // 8
        except gdb.error:
            depth = 4
        if depth <= 0:
            print("  (empty)")
        for i in range(min(depth, 16)):
            print(f"  [{i}] {_fmt(_cell(rp + i * 8))}")

        print(f"\ndata stack (top {ds_cells} cells, top first):")
        for i in range(ds_cells):
            try:
                print(f"  [{i}] {_fmt(_cell(sp + i * 8))}")
            except gdb.MemoryError:
                break


FSym()
FState()
