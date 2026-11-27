
; =============================================================================
; forth.asm -- the Forth core.
;
; Core words for Forth system.
; =============================================================================
%include "forth.inc"
%include "macros.inc"
%include "platform.inc"

section .text
global DOCOL
DOCOL:
    PUSH_RS
    add     rax, 8
    mov     rsi, rax
    NEXT


DEFCODE EXIT
    POP_RS
    NEXT

DEFCODE BYE
    EXIT_WITH 0

DEFCODE LIT
    lodsq
    PUSH_DS rax
    NEXT

DEFCODE EMIT
    POP_DS  rdi
    call    plat_emit
    NEXT
