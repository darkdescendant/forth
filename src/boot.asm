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

RSTACK_CELLS    equ 1024

section .bss
    alignb  8
return_stack    resq RSTACK_CELLS
rs_top:                             ; top of stack

section .data

ECHO:           dq  DOCOL
.prompt:        dq  PROMPT
                dq  REFILL
                dq  ZBRANCH
                dq  .exit- $

.word:          dq  WORD_
                dq  DUP
                dq  ZBRANCH
                dq  .break - $
                dq  TYPE
                dq  LIT, ' ', EMIT
                dq  BRANCH
                dq  .word - $

.break:         dq  DROP, DROP
                dq  BRANCH
                dq  .prompt - $

.exit:          dq  EXIT

cold_start:     dq  SELFTEST
                dq  LOADPRELUDE
                dq  QUIT
                dq  BYE

section .text
global _start
_start:
    ; setup return stack
    lea     rbp, [rs_top]
    cld

    call    plat_init

    ; remember where the empty data stack is, for DEPTH
    mov     [ds_base], rsp

    lea     rsi, [cold_start]
    NEXT
