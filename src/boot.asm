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
