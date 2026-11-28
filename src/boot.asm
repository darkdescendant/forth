; =============================================================================
; boot.asm -- the Forth system boot.
;
; Sets up the return stack and starts the inner interpreter on cold_start.
; =============================================================================
%include "forth.inc"
%include "macros.inc"
%include "platform.inc"

extern SELFTEST                     ; tests/selftest.asm

RSTACK_CELLS    equ 1024

section .bss
    alignb  8
return_stack    resq RSTACK_CELLS
rs_top:                             ; top of stack

section .data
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

; -----------------------------------------------------------------------------
; ECHO -- prompt, then echo each input byte until end of input.
; Temporary: keeps the platform tests running until ECHO can be written in
; Forth with KEY and the branch words.
; -----------------------------------------------------------------------------
DEFCODE ECHO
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
