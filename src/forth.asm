
; =============================================================================
; forth.asm -- the Forth core.
;
; Core words for Forth system.
; =============================================================================
%include "forth.inc"
%include "macros.inc"
%include "platform.inc"

section .data
global EXIT
EXIT:   dq      code_EXIT
global BYE
BYE:    dq      code_BYE
global LIT
LIT:    dq      code_LIT
global EMIT
EMIT:   dq      code_EMIT

section .text
global DOCOL
DOCOL:
    PUSH_RS
    add     rax, 8
    mov     rsi, rax
    NEXT

code_EXIT:
    POP_RS
    NEXT

code_BYE:
    EXIT_WITH 0

code_EMIT:
    POP_DS  rdi
    call    plat_emit
    NEXT

code_LIT:
    lodsq
    PUSH_DS rax
    NEXT
