; =============================================================================
; forth.asm -- the Forth core.
;
; Core words for Forth system.
; =============================================================================
%include "forth.inc"
%include "interpreter.inc"
%include "macros.inc"
%include "platform.inc"

extern tib, tibc, to_in
extern _prelude_off

RSTACK_CELLS    equ 1024

section .bss
    alignb  8
return_stack    resq RSTACK_CELLS
global rs_top
rs_top:                             ; top of stack

section .data
title_string:   db "joesforth"
title_len:      equ $ - title_string
copyright_string: db "Copyright Joe Jones, 2026."
copy_len:       equ $ - copyright_string
error_prompt:   db "ERROR:"
ep_len: equ $ - error_prompt
stack_underflow: db "ERROR: STACK UNDERFLOW"
su_len: equ $ - stack_underflow
compile_only: db "ERROR: COMPILE ONLY"
co_len: equ $ - compile_only
div_by_zero:   db "ERROR: DIVISION BY ZERO"
dbz_len: equ   $ - div_by_zero
div_overflow:   db "ERROR: DIVISION OVERFLOW"
dof_len: equ   $ - div_overflow
    align  8
abort_thread:   dq QUIT, BYE
dbz_thread:     dq DIV_BY_ZERO_ERROR, ABORT
dof_thread:     dq DIV_OVERFLOW_ERROR, ABORT

section .bss
global data_space
data_space: resb 65536

; The data stack is the machine stack (rsp). _start saves rsp here before
; the first NEXT, so this marks the empty data stack. DEPTH measures from it.
global ds_base
ds_base:    resq 1

section .text
global DOCOL
DOCOL:
    PUSH_RS rsi
    add     rax, 8
    mov     rsi, rax
    NEXT

global DOVAR
DOVAR:
    add     rax, 16
    PUSH_DS rax
    NEXT

global DOCONST
DOCONST:
    add     rax, 8
    PUSH_DS [rax]
    NEXT

global DODOES
DODOES:
    PUSH_RS rsi
    add     rax, 16
    PUSH_DS rax
    mov     rsi, [rax - 8]
    NEXT

DEFCODE 'EXIT', EXIT
    POP_RS rsi
    NEXT

DEFCODE 'BYE', BYE
    EXIT_WITH 0

DEFCODE 'LIT', LIT
    lodsq
    PUSH_DS rax
    NEXT

DEFCODE 'EMIT', EMIT
    POP_DS  rdi
    call    plat_emit
    NEXT

DEFCODE 'HEX.', HEX_DOT
    POP_DS  rdx
    mov     ecx, 0x10
.loop:
    rol     rdx, 4
    mov     edi, edx
    and     edi, 0xF
    add     edi, '0'
    cmp     edi, '9'
    jbe     .emit
    add     edi, 7

.emit:
    call    plat_emit

    dec     ecx
    jnz     .loop
    NEXT

DEFCODE 'DUP', DUP
    mov     rax, [rsp]
    push    rax
    NEXT

DEFCODE 'DROP', DROP
    add     rsp, 8
    NEXT

DEFCODE 'SWAP', SWAP
    POP_DS  rdx
    POP_DS  rdi
    PUSH_DS rdx
    PUSH_DS rdi
    NEXT

DEFCODE 'OVER', OVER
    mov     rdx, [rsp + 8]
    PUSH_DS rdx
    NEXT

DEFCODE 'ROT', ROT
    POP_DS  rax
    POP_DS  rdx
    POP_DS  rdi
    PUSH_DS rdx
    PUSH_DS rax
    PUSH_DS rdi
    NEXT

DEFCODE '[>R]', TO_R
    POP_DS  rax
    PUSH_RS rax
    NEXT

DEFCODE '[R>]', R_FROM
    POP_RS  rax
    PUSH_DS rax
    NEXT

; DEPTH ( -- n ) number of cells on the data stack, not counting n itself.
; The stack grows down, so the depth in bytes is ds_base - rsp. It has to
; be measured before n is pushed.
DEFCODE 'DEPTH', DEPTH
    mov     rax, [ds_base]
    sub     rax, rsp
    sar     rax, 3                  ; bytes to cells (sar keeps the sign, so
                                    ; an underflow shows as a negative depth)
    PUSH_DS rax
    NEXT

DEFCODE '+', PLUS
    POP_DS  rdx
    add     [rsp], rdx
    NEXT

DEFCODE '-', MINUS
    POP_DS  rdx
    sub     [rsp], rdx
    NEXT

DEFCODE '*', STAR
    POP_DS  rdx
    imul    rdx, [rsp]
    mov     [rsp], rdx
    NEXT

DEFCODE '/MOD', SLASH_MOD
    POP_DS  rcx
    POP_DS  rax
    test    rcx, rcx
    je      .error
    cqo
    idiv    rcx
    PUSH_DS rdx
    PUSH_DS rax
    NEXT
.error:
    lea     rsi, [dbz_thread]
    NEXT

; ( n1 n2 n3 --- rem quot )
DEFCODE '*/MOD', STAR_SLASH_MOD
    POP_DS  rbx
    POP_DS  rcx
    POP_DS  rax
    test    rbx, rbx
    je      .error
    imul    rcx
    idiv    rbx
    PUSH_DS rdx
    PUSH_DS rax
    NEXT
.error:
    lea     rsi, [dbz_thread]
    NEXT

;  ( n -- lo hi )
DEFCODE 'S>D', SINGLE_TO_DOUBLE
    POP_DS  rax
    cqo
    PUSH_DS rax
    PUSH_DS rdx
    NEXT

DEFCODE 'UM*', UNSIGNED_MUL
    POP_DS  rdx
    POP_DS  rax
    mul     rdx
    PUSH_DS rax
    PUSH_DS rdx
    NEXT

DEFCODE 'M*', SIGNED_MUL
    POP_DS  rax
    cqo
    imul    qword [rsp]
    mov     [rsp], rax
    PUSH_DS rdx
    NEXT

;
; Unsigned division check.
;   In:  rdx:rax = unsigned dividend, rcx = unsigned divisor.
;   Out: CF=0 if it is safe to `div rcx`.
;        CF=1 on error, with rsi pointing at the error thread, so the
;        caller only has to skip the division and NEXT.
; Changes only rsi and the flags.
; Must not push/pop anything except via call/ret: rsp is the data stack.
;
unsigned_division_error_check:
    test    rcx, rcx            ; divisor == 0?
    jz      .error_dz
    cmp     rdx, rcx            ; quotient fits in 64 bits only if hi < divisor
    jae     .error_dof
    clc                         ; (cmp left CF=1 here, but be explicit)
    ret
.error_dz:
    lea     rsi, [dbz_thread]
    stc                         ; lea does not touch the flags, so set CF
    ret
.error_dof:
    lea     rsi, [dof_thread]
    stc
    ret

DEFCODE 'UM/MOD', UNSIGNED_SLASH_MOD
    POP_DS  rcx
    POP_DS  rdx
    POP_DS  rax
    call    unsigned_division_error_check
    jc      .exit
    div     rcx
    PUSH_DS rdx
    PUSH_DS rax
.exit:
    NEXT

;
; Signed symmetric division (truncates toward zero), with error checks.
;   In:  rdx:rax = signed 128-bit dividend, rcx = signed divisor.
;   Out: CF=0: rax = quotient, rdx = remainder (same sign as the dividend).
;        CF=1: error, rsi points at the error thread.
; Clobbers rcx (it ends up as |divisor|), r8, r9, r10.
; Must not push/pop: rsp is the data stack.
;
; Idea: strip the signs, do an unsigned divide, and put the signs back.
;   sign(remainder) = sign(dividend)
;   sign(quotient)  = sign(dividend) XOR sign(divisor)
;
signed_divide:
    mov     r8, rdx             ; r8's sign bit  = remainder's sign
    mov     r9, rdx
    xor     r9, rcx             ; r9's sign bit  = quotient's sign

    ; |dividend|: 128-bit negate of rdx:rax if it is negative.
    ;   neg rax  sets CF=1 unless rax was 0 (that is the "borrow")
    ;   adc rdx,0 / neg rdx  then gives -(hi + borrow) = the new hi
    test    rdx, rdx
    jns     .dividend_pos
    neg     rax
    adc     rdx, 0
    neg     rdx
.dividend_pos:
    ; |divisor|
    test    rcx, rcx
    jns     .divisor_pos
    neg     rcx
.divisor_pos:
    ; Both are now unsigned magnitudes, so the unsigned check is valid.
    ; It catches divide-by-zero and "quotient needs more than 64 bits".
    call    unsigned_division_error_check
    jc      .exit
    div     rcx                 ; rax = |quotient|, rdx = |remainder|

    ; |quotient| fits in 64 unsigned bits, but it must also fit the
    ; signed range: at most 2^63-1 if positive, at most 2^63 if negative.
    test    r9, r9
    js      .neg_quot
    test    rax, rax            ; positive: top bit must be clear
    js      .overflow
    jmp     .fix_rem
.neg_quot:
    mov     r10, 0x8000000000000000   ; 2^63 (cmp cannot take a 64-bit immediate)
    cmp     rax, r10
    ja      .overflow
    neg     rax                 ; neg of 2^63 is 2^63 = MIN-INT: correct
.fix_rem:
    test    r8, r8
    jns     .done
    neg     rdx
.done:
    clc
.exit:
    ret
.overflow:
    lea     rsi, [dof_thread]
    stc
    ret

DEFCODE 'SM/REM', SIGNED_SYMMETRIC_DIV
    POP_DS  rcx
    POP_DS  rdx
    POP_DS  rax
    call    signed_divide
    jc      .exit
    PUSH_DS rdx
    PUSH_DS rax
.exit:
    NEXT

; Floored = symmetric, then if the remainder is non-zero and its sign
; differs from the divisor's: quotient - 1, remainder + divisor.
DEFCODE 'FM/MOD', SIGNED_FLOORED_DIV
    POP_DS  rcx
    POP_DS  rdx
    POP_DS  rax
    mov     r11, rcx            ; keep the real divisor: signed_divide wrecks rcx
    call    signed_divide
    jc      .exit
    test    rdx, rdx
    jz      .end_floor
    mov     r8, rdx
    xor     r8, r11
    jns     .end_floor
    sub     rax, 1
    jo      .overflow           ; MIN-INT - 1: the floored quotient doesn't fit
    add     rdx, r11
.end_floor:
    PUSH_DS rdx
    PUSH_DS rax
.exit:
    NEXT
.overflow:
    lea     rsi, [dof_thread]
    NEXT

DEFCODE 'AND', AND
    POP_DS  rdx
    and     [rsp], rdx
    NEXT

DEFCODE 'OR', OR
    POP_DS  rdx
    or      [rsp], rdx
    NEXT

DEFCODE 'XOR', XOR
    POP_DS  rdx
    xor     [rsp], rdx
    NEXT

DEFCODE 'INVERT', INVERT
    not     qword [rsp]
    NEXT

DEFCODE '=', EQUALS
    POP_DS  rdx
    POP_DS  rdi
    PUSH_DS rdi
    mov     qword [rsp], 0
    cmp     rdx, rdi
    jne     .exit
    not     qword [rsp]
.exit:
    NEXT

DEFCODE '<', LESS
    POP_DS  rdx
    POP_DS  rdi
    PUSH_DS rdi
    mov     qword [rsp], 0
    cmp     rdi, rdx
    jge     .exit
    not     qword [rsp]
.exit:
    NEXT

DEFCODE '0=', ZERO_EQUALS
    mov     rdx, [rsp]
    mov     qword [rsp], 0
    test    rdx, rdx
    jnz     .exit
    not     qword [rsp]
.exit:
    NEXT

DEFCODE '@', FETCH
    POP_DS  rdx
    mov     rdi, [rdx]
    PUSH_DS rdi
    NEXT

DEFCODE '!', STORE
    POP_DS  rdx
    POP_DS  rdi
    mov     [rdx], rdi
    NEXT

DEFCODE 'C@', C_FETCH
    POP_DS  rdx
    movzx   rdi, byte [rdx]
    PUSH_DS rdi
    NEXT

DEFCODE 'C!', C_STORE
    POP_DS  rdx
    POP_DS  rdi
    mov     [rdx], dil
    NEXT

DEFCODE 'KEY', KEY
    call    plat_key
    PUSH_DS rax
    NEXT

DEFCODE 'BRANCH', BRANCH
    add     rsi, [rsi]
    NEXT

DEFCODE '0BRANCH', ZBRANCH
    POP_DS  rax
    test    rax, rax
    jne     .no_branch
    add     rsi, [rsi]
    NEXT
.no_branch:
    add     rsi, 8
    NEXT

DEFCODE 'WORD', WORD_
    call    _word
    PUSH_DS rdi
    PUSH_DS rcx
    NEXT

DEFCODE 'REFILL', REFILL
    call _refill
    PUSH_DS rax
    NEXT

; FIND (addr len -- header|0)
DEFCODE 'FIND', FIND
    POP_DS  rcx
    POP_DS  rdi
    call    _find
    PUSH_DS rax
    NEXT

DEFCODE 'NUMBER', NUMBER
    POP_DS  rcx
    POP_DS  rax
    call    _number
    PUSH_DS rbx
    PUSH_DS rcx
    NEXT

DEFCODE 'EXECUTE', EXECUTE
    POP_DS  rax
    jmp     [rax]

; HEADER (addr len -- )
DEFCODE "HEADER", CREATE_HEADER
    POP_DS  rcx
    POP_DS  rax
    push    rsi
    ; Create Header for new command
    mov     rdi, [var_HERE]
    push    rdi
    ; point back link to current LATEST
    mov     rsi, [var_LATEST]
    mov     [rdi], rsi
    ; Copy len into header
    add     rdi, 8
    mov     byte [rdi], cl
    inc     rdi
    ; Copy string into header
    mov     rsi, rax
    rep movsb
    mov     rsi, rdi
    add     rsi, 7
    and     rsi, ~7
    ; Pad reset of header with 0s to alignment
 .loop:
    mov     byte [rdi], 0
    inc     rdi
    cmp     rdi, rsi
    jb     .loop
    pop     rdi
    ; Set here to point at the end of the header
    mov     [var_HERE], rsi
    ; Set latest to point to the new header
    mov     [var_LATEST], rdi
    pop     rsi
    NEXT

DEFCODE ",", COMMA
    POP_DS  rbx
    ; Store value in stack into cell pointed to by HERE
    mov     rax, [var_HERE]
    mov     [rax], rbx
    ; Increment HERE to next cell
    add     rax, 8
    mov     [var_HERE], rax
    NEXT

; HIDDEN ( header --)
DEFCODE "HIDDEN", HIDDEN
    POP_DS  rax
    xor     byte [rax + 8], F_HIDDEN
    NEXT

; IMMEDIATE ( -- )
DEFCODE "IMMEDIATE", IMMEDIATE, F_IMMED
    mov     rax, [var_LATEST]
    xor     byte [rax + 8], F_IMMED
    NEXT

DEFCODE "ABORT", ABORT
    mov     rsp, [ds_base]
    lea     rbp, [rs_top]
    mov     qword [var_STATE], 0
    call    _prelude_off
    lea     rsi, [abort_thread]
    NEXT

DEFCODE "(DO)", DO
    push    rsi
    add     rsi, [rsi]
    PUSH_RS rsi
    pop     rsi
    add     rsi, 8
    POP_DS  rax
    POP_DS  rbx
    PUSH_RS rbx
    PUSH_RS rax
    NEXT

DEFCODE "(?DO)", CHECK_DO
    POP_DS  rax
    POP_DS  rbx
    cmp     rbx, rax
    je      .skip
    mov     rcx, rsi
    add     rcx, [rsi]
    PUSH_RS rcx
    add     rsi, 8
    PUSH_RS rbx
    PUSH_RS rax
    NEXT
.skip:
    add     rsi, [rsi]
    NEXT

DEFCODE "I", I
    PUSH_DS [rbp]
    NEXT

DEFCODE "J", J
    PUSH_DS [rbp + 24]
    NEXT

DEFCODE "(LOOP)", LOOP
    POP_RS  rax
    inc     rax
    PUSH_RS rax
    cmp     rax, [rbp + 8]
    je      .done
    add     rsi, [rsi]
    NEXT
.done:
    add     rsi, 8
    add     rbp, 24
    NEXT

DEFCODE "UNLOOP", UNLOOP
    add     rbp, 24
    NEXT

DEFCODE "LEAVE", LEAVE
    POP_RS  rax
    POP_RS  rax
    POP_RS  rsi
    NEXT

DEFCODE "(+LOOP)", PLUS_LOOP
    mov     rcx, [rbp + 8]
    POP_RS  rax
    mov     r11, rax
    sub     r11, rcx
    POP_DS  rdx
    add     rax, rdx
    PUSH_RS rax
    sub     rax, rcx
    xor     r11, rax
    js      .done
    add     rsi, [rsi]
    NEXT
.done:
    add     rsi, 8
    add     rbp, 24
    NEXT

; Simple FORTH breakpoint word. Should force a debugger breakpoint
; when executed.
DEFCODE "PAUSE", PAUSE
    int     3
    NEXT

DEFCODE "[R@]", FETCH_R
    POP_RS  rax
    PUSH_DS rax
    PUSH_RS rax
    NEXT

DEFCODE "U<", U_LESS
    mov     rcx, -1
    POP_DS  rax
    POP_DS  rbx
    cmp     rbx, rax
    jb      .true
    xor     rcx, rcx
.true:
    PUSH_DS rcx
    NEXT

DEFCODE "U>", U_GREATER
    mov     rcx, -1
    POP_DS  rax
    POP_DS  rbx
    cmp     rbx, rax
    ja      .true
    xor     rcx, rcx
.true:
    PUSH_DS rcx
    NEXT

DEFCODE "U=", U_EQUAL
    mov     rcx, -1
    POP_DS  rax
    POP_DS  rbx
    cmp     rbx, rax
    je      .true
    xor     rcx, rcx
.true:
    PUSH_DS rcx
    NEXT

; ( n c -- n << c )
DEFCODE "LSHIFT", LSHIFT
    POP_DS  rcx
    POP_DS  rbx
    shl     rbx, rcx
    PUSH_DS rbx
    NEXT

; ( n c -- n >> c )
DEFCODE "RSHIFT", RSHIFT
    POP_DS  rcx
    POP_DS  rbx
    shr     rbx, rcx
    PUSH_DS rbx
    NEXT

; ( n -- n << 1 )
DEFCODE "2*", LASHIFT
    POP_DS  rbx
    sal     rbx, 1
    PUSH_DS rbx
    NEXT

; ( n -- n >> 1 )
DEFCODE "2/", RASHIFT
    POP_DS  rbx
    sar     rbx, 1
    PUSH_DS rbx
    NEXT

DEFCODE ">BODY", TO_BODY
    add qword [rsp], 16
    NEXT

DEFCODE "PICK", PICK
    POP_DS  rax
    mov     rax, [rsp + 8 * rax]
    PUSH_DS rax
    NEXT

DEFCODE "TTY?", IS_TTY
    call plat_istty
    PUSH_DS rax
    NEXT

; COLON words
; ---------------------------------------------------

DEFWORD 'PROMPT', PROMPT
    dq LIT, 10, EMIT
    dq LIT, '>', EMIT
    dq LIT, ' ', EMIT
    dq EXIT

DEFWORD 'TITLE', TITLE
    dq LIT, 10, EMIT
    dq LIT, title_string, LIT, title_len, TYPE, LIT, 10, EMIT
    dq LIT, copyright_string, LIT, copy_len, TYPE, LIT, 10, EMIT
    dq EXIT


DEFWORD 'ERROR_PROMPT', ERROR_PROMPT
    dq LIT, 10, EMIT
    dq LIT, error_prompt, LIT, ep_len, TYPE
    dq LIT, ' ', EMIT
    dq EXIT

DEFWORD 'STACK_UNDER_ERROR',STACK_UNDERFLOW_ERROR
    dq  LIT, 10, EMIT
    dq LIT, stack_underflow, LIT, su_len, TYPE
    dq LIT, ' ', EMIT
    dq EXIT

DEFWORD 'COMP_ONLY_ERROR', COMP_ONLY_ERROR
    dq LIT, 10, EMIT
    dq LIT, compile_only, LIT, co_len, TYPE
    dq LIT, ' ', EMIT
    dq EXIT

DEFWORD 'DIV_BY_ZERO_ERROR', DIV_BY_ZERO_ERROR
    DQ LIT, 10, EMIT
    DQ LIT, div_by_zero, LIT, dbz_len, TYPE
    DQ LIT, ' ', EMIT
    DQ EXIT

DEFWORD 'DIV_OVERFLOW_ERROR', DIV_OVERFLOW_ERROR
    DQ LIT, 10, EMIT
    DQ LIT, div_overflow, LIT, dof_len, TYPE
    DQ LIT, ' ', EMIT
    DQ EXIT

; Failing EQUALS returns 0 (false), 0= then
; sets -1 (true), which is the same as <>
DEFWORD "<>", NOTEQ
    dq EQUALS
    dq ZERO_EQUALS
    dq EXIT

DEFWORD "0<", ZERO_LESS
    dq LIT, 0
    dq LESS
    dq EXIT

DEFWORD "?COMPILE", CHECK_COMPILE
    dq STATE, FETCH, ZERO_EQUALS, ZBRANCH
    dq .exit - $
    dq COMP_ONLY_ERROR
    dq ABORT
.exit:
    dq  EXIT

DEFWORD 'TYPE', TYPE
.loop:
    dq  DUP
    dq  ZBRANCH
    dq  .exit - $
    dq  SWAP
    dq  DUP, C_FETCH, EMIT

    dq  LIT, 1, PLUS
    dq  SWAP
    dq  LIT, 1, MINUS
    dq  BRANCH
    dq  .loop - $
.exit:
    dq  DROP, DROP
    dq  EXIT

; >CFS (header -- xt)
DEFWORD ">CFA", TO_CFA
    dq  DUP
    dq  ZBRANCH
    dq  .exit - $
    dq  DUP, LIT, 8, PLUS, C_FETCH
    dq  LIT, F_LENMASK, AND
    dq  PLUS, LIT, 9, PLUS, LIT, 7, PLUS
    dq  LIT, ~7, AND
.exit:
    dq  EXIT

; 2DUP (x y -- x y x y)
DEFWORD "2DUP", DUP2
    dq OVER
    dq OVER
    dq EXIT

DEFWORD "UNDERFLOW", UNDERFLOW
    dq DEPTH
    dq ZERO_LESS
    dq EXIT

DEFWORD "INTERPRET", INTERPRET
.next:
    dq WORD_
    dq DUP, ZBRANCH
    dq .eol - $
    dq DUP2
    dq FIND
    dq DUP, ZBRANCH
    dq .number - $
    dq TO_R, DROP, DROP, R_FROM
    dq DUP, LIT, 8, PLUS, C_FETCH, CONST_F_IMMED, AND
    dq STATE, FETCH, ZERO_EQUALS
    dq OR
    dq ZBRANCH
    dq .compile - $
    dq TO_CFA, EXECUTE
    dq UNDERFLOW
    dq ZBRANCH
    dq .next - $
    dq STACK_UNDERFLOW_ERROR
    dq ABORT
.compile:
    dq TO_CFA
    dq COMMA
    dq BRANCH
    dq .next - $
.number:            ; (addr len 0)
    dq DROP         ; (addr len)
    dq DUP2         ; (addr len addr len)
    dq NUMBER       ; (addr len n 0)
    dq ZBRANCH      ; (addr len n)
    dq .ok - $
    dq DROP
    dq ERROR_PROMPT, TYPE, LIT, '?', EMIT
    dq ABORT
.ok:
    dq TO_R, DROP, DROP, R_FROM
    dq STATE, FETCH, ZBRANCH
    dq .next - $
    dq LIT, LIT, COMMA, COMMA
    dq BRANCH
    dq .next - $
.eol:
    dq DROP, DROP
    dq EXIT

DEFWORD "QUIT", QUIT
.prompt:
    dq  PROMPT
    dq  REFILL
    dq  ZBRANCH
    dq  .exit - $

    dq  INTERPRET
    dq  BRANCH
    dq  .prompt - $
.exit:
    dq  EXIT

DEFWORD "[", CLEAR_STATE, F_IMMED
    dq LIT, 0, STATE, STORE, EXIT

DEFWORD "]", SET_STATE
    dq LIT, 1, STATE, STORE, EXIT

DEFWORD ":", COLON
    dq WORD_, CREATE_HEADER
    dq LIT, DOCOL, COMMA
    dq LATEST, FETCH, HIDDEN
    dq SET_STATE
    dq EXIT

DEFWORD ";", SEMI_COLON, F_IMMED
    dq CHECK_COMPILE
    dq LIT, EXIT, COMMA
    dq LATEST, FETCH, HIDDEN
    dq CLEAR_STATE
    dq EXIT

; ( "name" -- xt )
DEFWORD "'", TICK
    dq WORD_
    dq DUP, ZBRANCH
    dq .error - $
    dq DUP2
    dq FIND
    dq DUP, ZBRANCH
    dq .not_found - $
    dq TO_R, DROP, DROP, R_FROM
    dq TO_CFA, EXIT
.not_found:
    dq DROP
.error:
    dq ERROR_PROMPT, TYPE, LIT, '?', EMIT
    dq ABORT

DEFWORD "[']", BRACKET_TICK, F_IMMED
    dq CHECK_COMPILE, TICK, LITERAL
    dq EXIT

DEFWORD "LITERAL", LITERAL, F_IMMED
    dq LIT, LIT, COMMA, COMMA
    dq EXIT

DEFWORD "LOAD-PRELUDE", LOADPRELUDE
.loop:
    dq  REFILL
    dq  ZBRANCH
    dq  .exit - $

    dq  INTERPRET
    dq  BRANCH
    dq  .loop - $
.exit:
    dq  EXIT

; ---------------------------------------------------
; COLON variables
; ---------------------------------------------------
DEFVAR 'BASE', BASE, 10
DEFVAR 'STATE', STATE, 0
DEFVAR 'HERE', HERE, data_space

; ---------------------------------------------------
; COLON constants
; ---------------------------------------------------
DEFCONST 'F_IMMED', CONST_F_IMMED, F_IMMED
DEFCONST 'F_HIDDEN', CONST_F_HIDDEN, F_HIDDEN
DEFCONST 'F_LENMASK', CONST_F_LENMASK, F_LENMASK
DEFCONST '#TIB', TIBC, tibc
DEFCONST '>IN', TO_IN, to_in
DEFCONST 'TIB', TIB, tib
DEFCONST 'DOVAR', CONST_DOVAR, DOVAR
DEFCONST 'DOCONST', CONST_DOCONST, DOCONST
DEFCONST 'DODOES', CONST_DODOES, DODOES

; ---------------------------------------------------
; DO NOT ADD ANYTHING AFTER THIS DEFVAR.
; This is the "head" of the workd list at the start
; and has to be the last thing defined.
; ---------------------------------------------------
global head_LATEST
global var_LATEST
DEFVAR 'LATEST', LATEST, head_LATEST
