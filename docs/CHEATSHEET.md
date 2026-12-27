# Forth internals cheat sheet

How this Forth works, mapped to the code in `inc/forth.inc` and `src/forth.asm`.

---

## 1. "Threading" means a thread through words, not concurrency

**Forth threading has nothing to do with threads in parallel processing.** The word
comes from *threading a needle*. A compiled Forth word is not machine code. It is a
list of addresses of other words, and execution follows that list like a needle
following a thread. Only one thing runs at a time.

```forth
: SQUARE DUP * ;
```

compiles to a **thread**, which is just an array of cells:

```
SQUARE:  [DOCOL] [DUP] [*] [EXIT]
                  └───── the thread ─────┘
```

The different "threading models" disagree on just one thing: **what is in each cell
of that list, and how the next one gets run.**

| model | what a thread cell holds | NEXT | used by |
|---|---|---|---|
| **Subroutine threaded** | real `call` instructions: `call DUP / call STAR / ret` | none: the CPU does it | many modern native Forths |
| **Direct threaded (DTC)** | address of a word; the code field *is* machine code (e.g. `jmp DOCOL`) | `lodsq / jmp rax` | many classic Forths |
| **Indirect threaded (ITC)** | address of a word; the code field *holds a pointer* to machine code | `lodsq / jmp [rax]` | **this Forth**, jonesforth, FIG-Forth |
| **Token threaded** | a small number, used as an index into a table of words | table lookup + jump | compact/embedded Forths |

"Indirect" refers to the extra `[ ]` in `jmp [rax]`. The thread points at a word, the
word's code field points at machine code, and that makes two hops. The payoff: every word
starts with one cell that says *how to run me*, so code words, colon words, variables,
constants and DOES> words all look the same to a thread.

---

## 2. Registers

| register | role | macros |
|---|---|---|
| `rsi` | **IP**, the instruction pointer into the current thread: the address of the *next* cell to run | `lodsq` reads `[rsi]` into rax and moves rsi on by 8 |
| `rsp` | **data stack** (grows down, top at `[rsp]`) | `PUSH_DS` / `POP_DS` = `push` / `pop` |
| `rbp` | **return stack** (grows down, top at `[rbp]`) | `PUSH_RS` / `POP_RS` |
| `rax` | **the XT of the word being run**, when its code routine starts | set by NEXT |

---

## 3. The inner interpreter: NEXT, DOCOL, EXIT

```nasm
NEXT:   lodsq            ; rax = [rsi] (next XT); rsi += 8
        jmp  [rax]       ; jump to the code field's target

DOCOL:  PUSH_RS rsi      ; remember where we were in the caller's thread
        add  rax, 8      ; rax = xt+8 = start of my thread
        mov  rsi, rax
        NEXT

EXIT:   POP_RS rsi       ; resume the caller's thread
        NEXT
```

DOCOL is a *call* and EXIT is a *return*. The return stack holds old rsi values.

### Trace: `3 SQUARE` run from some thread `... [SQUARE] [X] ...`

```
NEXT        rax = SQUARE, rsi → [X]          jmp [SQUARE] = DOCOL
DOCOL       push rsi (→[X]) onto RS; rsi = SQUARE+8 → [DUP]
NEXT        rax = DUP, rsi → [*]             jmp [DUP] = code_DUP    stack: 3 3
NEXT        rax = STAR, rsi → [EXIT]         jmp code_STAR           stack: 9
NEXT        rax = EXIT                       jmp code_EXIT
EXIT        rsi = pop RS (→[X])
NEXT        carries on with X in the caller
```

---

## 4. Anatomy of a word: header, XT, CFA, body

```
head_X:  ┌──────────────┐
         │ link         │ 8 bytes: address of the previous header (LINK)
         ├──────────────┤
         │ len | flags  │ 1 byte: F_IMMED 0x80, F_HIDDEN 0x20, length & 0x1F
         │ name ...     │ len bytes
         │ pad to 8     │
X:       ├──────────────┤ ◄── XT = CFA  (the NASM label %2)
         │ code field   │ 8 bytes: address of machine code
         ├──────────────┤
         │ ...          │ what this holds depends on the code field (section 5)
         └──────────────┘
```

| term | means | in your code |
|---|---|---|
| **header / name token** | start of the dictionary entry | `head_X`, `LATEST @`, what `FIND` walks |
| **CFA** | Code Field Address: the address of the code field | the label `X` |
| **XT** | Execution Token: what `EXECUTE` takes. **Here XT = CFA.** | `' X`, `['] X`, every cell in a thread |
| **>CFA** | header → XT (skips link, len, name, padding) | `DEFWORD ">CFA"` |
| **body / PFA** | the data after the code field | `>BODY` = xt+16 (CREATEd words only) |

`EXECUTE` is just NEXT without the `lodsq`: `pop rax / jmp [rax]`.

---

## 5. The code field kinds, with layouts

The code field says *how to run me*, and the routine uses `rax` (= XT) to find
*my data*.

### Code word: `DEFCODE 'DUP', DUP`
```
DUP:      [code_DUP]
code_DUP: mov rax, [rsp] / push rax / NEXT        (machine code in .text)
```
The routine is specific to this word and ignores rax.

### Colon word: `: SQUARE DUP * ;`  or  `DEFWORD`
```
SQUARE+0   [DOCOL]
      +8   [DUP]        ◄── rsi = xt+8: "my thread is RIGHT HERE"
      +16  [*]
      +24  [EXIT]
```

### Constant, defined in Forth: `5 CONSTANT FIVE`  (`WORD HEADER DOCONST , ,`)
```
FIVE+0   [DOCONST]
    +8   [5]            ◄── DOCONST pushes [xt+8]
```

### Constant or variable defined in asm: `DEFCONST` / `DEFVAR`
These are really **code words**. Each one gets its own small asm routine
(`mov rax, value / push` or `lea rax, [var_X] / push`). `DEFVAR`'s storage is
the separate label `var_X` in `.data`, not at xt+8.

### CREATE / VARIABLE: `CREATE BUF 1 , 2 ,`  (`WORD HEADER DOVAR , 0 ,`)
```
BUF+0    [DOVAR]
   +8    [0]            spare cell, used only if DOES> rewires this word
   +16   [1]            ◄── body: DOVAR pushes xt+16 (= >BODY)
   +24   [2]
```
`VARIABLE V` is just `CREATE V 0 ,`.

### DOES> word: `: CONST CREATE , DOES> @ ;   5 CONST FIVE`
```
FIVE+0   [DODOES]
    +8   [CONST+32] ──────┐   pointer to the does-thread
    +16  [5]              │   body: pushed for the does-code
                          │
CONST+0  [DOCOL]          │
    +8   [CREATE]         │
    +16  [,]              │
    +24  [(DOES>)]        │
    +32  [@]        ◄─────┘   rsi = [xt+8]: "my thread is OVER THERE"
    +40  [EXIT]
```
```nasm
DODOES: PUSH_RS rsi        ; same as DOCOL...
        add  rax, 16
        PUSH_DS rax        ; ...plus: push the body address
        mov  rsi, [rax-8]  ; ...and the thread comes from a pointer, not inline
        NEXT
```

| code field | data at xt+8 | data at xt+16 | pushes | sets rsi |
|---|---|---|---|---|
| `code_X` | (own) | (own) | (own) | no |
| `DOCOL` | thread starts | ... | nothing | `xt+8` |
| `DOCONST` | value | | `[xt+8]` | no |
| `DOVAR` | spare (0) | body | `xt+16` | no |
| `DODOES` | → does-thread | body | `xt+16` | `[xt+8]` |

---

## 6. Special cells inside a thread

Some words read the cell after them in the thread, using rsi:

| in the thread | does | how |
|---|---|---|
| `[LIT] [n]` | push n | `lodsq` grabs n and skips it |
| `[BRANCH] [off]` | jump | `add rsi, [rsi]`: the target = address of the offset cell + off |
| `[0BRANCH] [off]` | jump if top = 0 | same, else skip the offset cell |
| `[(DOES>)] ...` | rewire LATEST | `R>` takes the return address (= the rest of the thread) and keeps it |

In asm threads, the offset is written `dq label - $` (`$` = the offset cell itself).

---

## 7. Compile time vs run time

| | |
|---|---|
| `STATE` | 0 = interpreting, non-zero = compiling |
| INTERPRET, word found | interpreting **or** IMMEDIATE → `EXECUTE` it; otherwise `,` its XT into the thread |
| INTERPRET, number | interpreting → push it; compiling → `,` `LIT` then `,` the number |
| `,` | store a cell at `HERE` and move `HERE` on by 8 |
| `'` | parse the next word **when it runs** and push its XT |
| `[']` | IMMEDIATE: parse the next word **now** and compile `LIT xt` |
| IMMEDIATE | the word runs *during* compilation (e.g. `IF`, `;`, `DOES>`, `>R`) |
| compile-only | IMMEDIATE + `?COMPILE`, which compiles a primitive, e.g. `: >R ?COMPILE ['] [>R] , ; IMMEDIATE` |

**Why `>R` must be compile-only:** the interpreter loop is a colon word with
its own return address on the return stack. Using `>R` at the prompt pushes on
top of that, so INTERPRET's `EXIT` pops your number and jumps into nowhere.

**DOES> at each stage:**
1. *Compiling the defining word* (`CONST`): `DOES>` is IMMEDIATE and compiles `(DOES>)`. The words after it are compiled as usual.
2. *Running the defining word* (`5 CONST FIVE`): `CREATE ,` builds FIVE, then `(DOES>)` sets FIVE's code field to DODOES and its spare cell to the rest of CONST's thread, and returns to *CONST's caller*, which skips that rest.
3. *Running the child* (`FIVE`): DODOES pushes the body and runs the does-part.

---

## 8. Things to poke at in the REPL

```forth
' DUP .                          \ an XT is just an address
' FIVE @ DODOES = .              \ -1  code field kind
' FIVE 8 + @ ' CONST - .         \ 32  offset of the does-part inside CONST
' FIVE >BODY @ .                 \ 5
LATEST @ >CFA ' FIVE = .         \ -1  the newest header's XT
```
