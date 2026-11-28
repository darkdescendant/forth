%ifndef FORTH_INC
%define FORTH_INC

extern DOCOL
extern EXIT
extern BYE
extern LIT
extern EMIT
extern HEX_DOT

%macro NEXT 0
    lodsq
    jmp     [rax]
%endmacro

%macro PUSH_RS 0
    sub     rbp, 8
    ; TODO stack validation
    mov     [rbp], rsi
%endmacro

%macro POP_RS 0
    mov     rsi, [rbp]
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

