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
ECHO:           dq  DOCOL
.prompt:        dq  PROMPT
                dq  KEY
                dq  DUP, LIT, PLAT_EOF, MINUS, ZBRANCH  ; c - PLAT_EOF == 0 if c == PLAT_EOF
                dq  .exit - $
                dq  EMIT
                dq  BRANCH
                dq  .prompt - $
.exit:          dq  DROP
                dq  EXIT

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
