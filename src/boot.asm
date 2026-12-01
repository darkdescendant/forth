; =============================================================================
; boot.asm -- the Forth system boot.
;
; Sets up the return stack and starts the inner interpreter on cold_start.
; =============================================================================
%include "forth.inc"
%include "interpreter.inc"
%include "macros.inc"
%include "platform.inc"

extern SELFTEST                     ; tests/selftest.asm
extern PRINT

RSTACK_CELLS    equ 1024

section .bss
    alignb  8
return_stack    resq RSTACK_CELLS
rs_top:                             ; top of stack

section .data
ECHO:           dq  DOCOL
.prompt:        dq  PROMPT
                dq  WORD_
                dq  DUP
                dq  ZBRANCH
                dq  .exit- $
                dq  PRINT
                dq  LIT, ' ', EMIT

.word:          dq  WORD_
                dq  DUP
                dq  ZBRANCH
                dq  .break - $
                dq  PRINT
                dq  LIT, ' ', EMIT
                dq  BRANCH
                dq  .word - $

.break:         dq  DROP, DROP
                dq  NL
                dq  BRANCH
                dq  .prompt - $

.exit:          dq  DROP, DROP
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
