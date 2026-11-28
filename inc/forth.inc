%ifndef FORTH_INC
%define FORTH_INC

extern DOCOL
extern EXIT
extern BYE
extern LIT
extern EMIT
extern HEX_DOT
extern DUP
extern DROP
extern SWAP
extern OVER
extern ROT
extern TO_R
extern R_FROM
extern PLUS
extern MINUS
extern STAR
extern SLASH_MOD
extern AND
extern OR
extern XOR
extern INVERT
extern EQUALS
extern LESS
extern ZERO_EQUALS
extern NL
extern HI
extern PROMPT
extern FETCH
extern STORE
extern C_FETCH
extern C_STORE
extern KEY
extern BRANCH
extern ZBRANCH

%macro NEXT 0
    lodsq
    jmp     [rax]
%endmacro

%macro PUSH_RS 1
    sub     rbp, 8
    ; TODO stack validation
    mov     [rbp], %1
%endmacro

%macro POP_RS 1
    mov     %1, [rbp]
    add     rbp, 8
    ; TODO stack validation
%endmacro

%macro PUSH_DS 1
    push    %1
%endmacro

%macro POP_DS 1
    pop     %1
%endmacro

%macro DEFCODE 1
section .data
global %1
%1:     dq  code_%1
section .text
code_%1:
%endmacro

%endif ; FORTH_INC

