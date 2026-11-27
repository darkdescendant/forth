; =============================================================================
; forth.asm -- the Forth core.
;
; For now, a test loop for the platform layer: for every input byte it prints
; a "\n> " prompt and then echoes the byte, until end of input.
; =============================================================================
%include "macros.inc"
%include "platform.inc"

NEWLINE         equ 10

section .text

global _start
_start:
        call    plat_init
.next_key:
        mov     edi, NEWLINE            ; prompt: "\n> "
        call    plat_emit
        mov     edi, '>'
        call    plat_emit
        mov     edi, ' '
        call    plat_emit

        call    plat_key
        cmp     rax, PLAT_EOF
        je      .eof
        mov     edi, eax                ; echo the byte back
        call    plat_emit
        jmp     .next_key
.eof:
        EXIT_WITH 0
