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
HI:             dq  DOCOL, LIT, 'H', EMIT, LIT, 'I', EMIT, EXIT
PROMPT:         dq  DOCOL, LIT, 10, EMIT, LIT, '>', EMIT, LIT, ' ', EMIT, EXIT
SELFTEST:       dq  DOCOL
                dq  LIT, -1, HEX_DOT, NL
                dq  LIT, 0x1234CAFE, HEX_DOT, NL
                dq  EXIT
ECHO:           dq  code_ECHO
cold_start:     dq  SELFTEST, ECHO, BYE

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
