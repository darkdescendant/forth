; =============================================================================
; boot.asm -- the Forth system boot.
; =============================================================================
%include "forth.inc"
%include "macros.inc"
%include "platform.inc"

RSTACK_CELLS    equ 1024

section .bss
    alignb  8
return_stack    resq RSTACK_CELLS
rs_top:         ; top of stack

section .data
NL:             dq  DOCOL, LIT, 10, EMIT, EXIT
HI:             dq  DOCOL, LIT, 'H', EMIT, LIT, 'I', EMIT, NL, EXIT
PROMPT:         dq  DOCOL, NL, LIT, '>', EMIT, LIT, ' ', EMIT, EXIT

TEST_SWAP:      dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2'
                dq  SWAP
                dq  EMIT, NL, EMIT, NL
                dq  EXIT

TEST_ROT:       dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2', LIT, '3'
                dq  ROT
                dq  EMIT, NL, EMIT, NL, EMIT, NL
                dq  EXIT

TEST_DUP:       dq  DOCOL
                dq  NL
                dq  LIT, '1'
                dq  DUP
                dq  EMIT, NL, EMIT, NL
                dq  EXIT

TEST_OVER:      dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2'
                dq  OVER
                dq  EMIT, NL, EMIT, NL, EMIT, NL
                dq  EXIT

TEST_DROP:      dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2'
                dq  DROP
                dq  EMIT, NL
                dq  EXIT

TEST_RS:        dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2'
                dq  TO_R
                dq  EMIT, NL
                dq  LIT, '3'
                dq  R_FROM
                dq  EMIT, NL
                dq  EMIT, NL
                dq  EXIT

TEST_PLUS:      dq  DOCOL
                dq  LIT, 1, LIT, 2
                dq  PLUS
                dq  HEX_DOT, NL
                dq  EXIT

TEST_MINUS:     dq  DOCOL
                dq  LIT, 5, LIT, 3
                dq  MINUS
                dq  HEX_DOT, NL
                dq  EXIT

TEST_STAR:      dq  DOCOL
                dq  LIT, 5, LIT, 3
                dq  STAR
                dq  HEX_DOT, NL
                dq  EXIT

TEST_SLASHMOD:  dq  DOCOL
                dq  LIT, 19, LIT, 3
                dq  SLASH_MOD
                dq  HEX_DOT, NL
                dq  HEX_DOT, NL
                dq  EXIT

TEST_AND:       dq  DOCOL
                dq  LIT, 0xFF
                dq  LIT, 0x03
                dq  AND
                dq  HEX_DOT, NL
                dq  EXIT

TEST_OR:        dq  DOCOL
                dq  LIT, 0x6
                dq  LIT, 0x3
                dq  OR
                dq  HEX_DOT, NL
                dq  EXIT

TEST_XOR:       dq  DOCOL
                dq  LIT, 0xFF
                dq  LIT, 0xAA
                dq  XOR
                dq  HEX_DOT, NL
                dq  EXIT

TEST_INVERT:    dq  DOCOL
                dq  LIT, 0xFFFFFFFFFFFFFFFF
                dq  INVERT
                dq  HEX_DOT, NL
                dq  LIT, 0
                dq  INVERT
                dq  HEX_DOT, NL
                dq  EXIT

TEST_EQUALS:    dq  DOCOL
                dq  LIT, 5
                dq  LIT, 5
                dq  EQUALS
                dq  HEX_DOT, NL
                dq  LIT, 5
                dq  LIT, 6
                dq  EQUALS
                dq  HEX_DOT, NL
                dq  EXIT

TEST_LESS:      dq  DOCOL
                dq  LIT, 5
                dq  LIT, 5
                dq  LESS
                dq  HEX_DOT, NL
                dq  LIT, 5
                dq  LIT, 3
                dq  LESS
                dq  HEX_DOT, NL
                dq  LIT, 3
                dq  LIT, 5
                dq  LESS
                dq  HEX_DOT, NL
                dq  EXIT

TEST_0EQ:       dq  DOCOL
                dq  LIT, 5
                dq  LIT, 0
                dq  ZERO_EQUALS
                dq  HEX_DOT, NL
                dq  HEX_DOT, NL
                dq  LIT, 3
                dq  ZERO_EQUALS
                dq  HEX_DOT, NL
                dq  EXIT

SELFTEST:       dq  DOCOL
                dq  LIT, -1, HEX_DOT, NL
                dq  LIT, 0x1234CAFE, HEX_DOT, NL
                dq  TEST_SWAP
                dq  TEST_ROT
                dq  TEST_DUP
                dq  TEST_OVER
                dq  TEST_DROP
                dq  TEST_RS
                dq  TEST_PLUS, NL
                dq  TEST_MINUS, NL
                dq  TEST_STAR, NL
                dq  TEST_SLASHMOD, NL
                dq  TEST_AND, NL
                dq  TEST_OR, NL
                dq  TEST_XOR, NL
                dq  TEST_INVERT, NL
                dq  TEST_EQUALS, NL
                dq  TEST_LESS, NL
                dq  TEST_0EQ, NL
                dq  EXIT

ECHO:           dq  code_ECHO
cold_start:     dq  SELFTEST
                dq  ECHO
                dq  BYE

section .text
global _start
_start:
    ; setup return stack
    lea     rbp, [rs_top]
    cld

    call    plat_init

    lea     rsi, [cold_start]
    NEXT

code_ECHO:
.prompt:
    mov     edi, 10
    call    plat_emit
    mov     edi, '>'
    call    plat_emit
    mov     edi, ' '
    call    plat_emit

    call    plat_key
    cmp     rax, PLAT_EOF
    je      .exit

    mov     edi, eax
    call    plat_emit

    jmp     .prompt
.exit:
    NEXT
