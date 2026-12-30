; =============================================================================
; boot.asm -- the Forth system boot.
;
; Sets up the return stack and starts the inner interpreter on cold_start.
; =============================================================================
%include "forth.inc"
%include "interpreter.inc"
%include "macros.inc"
%include "platform.inc"

section .data

cold_start:     dq  LOADPRELUDE
                dq  IS_TTY
                dq  ZBRANCH
                dq  .no_title - $
                dq  TITLE
.no_title:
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
