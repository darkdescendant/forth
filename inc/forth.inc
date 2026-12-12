%ifndef FORTH_INC
%define FORTH_INC

%define F_IMMED         0x80
%define F_HIDDEN        0x20
%define F_LENMASK       0x1F

%define LINK            0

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
extern FETCH
extern STORE
extern C_FETCH
extern C_STORE
extern KEY
extern BRANCH
extern ZBRANCH
extern REFILL
extern FIND
extern NUMBER
extern DEPTH
extern ds_base
extern EXECUTE
extern DUP2
extern INTERPRET
extern QUIT
extern CREATE
extern COMMA
extern LOADPRELUDE

extern NL
extern HI
extern PROMPT
extern TYPE
extern TO_CFA

extern BASE
extern STATE
extern HERE
extern LATEST

extern CONST_F_IMMED
extern CONST_F_HIDDEN
extern CONST_F_LENMASK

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

%macro HEADER 2-3 0
%strlen  len %1
%if len > F_LENMASK
%assign %%maxlen F_LENMASK
%error Word %1 has a length (len) that is greater than max length (%%maxlen).
%endif
section .data
global %2
head_%2:    dq LINK
%define LINK head_%2
        db  len | %3
        db  %1
align 8,db 0
%2:
%endmacro

%macro DEFCODE 2-3 0
HEADER %1, %2, %3
    dq  code_%2
section .text
code_%2:
%endmacro

%macro DEFWORD 2-3 0
HEADER %1, %2, %3
    dq DOCOL
%endmacro

%macro DEFVAR 2-4 0, 0
DEFCODE %1, %2, %4
    lea     rax, [var_%2]
    PUSH_DS rax
    NEXT
section .data
global var_%2
var_%2:
    dq %3
%endmacro

%macro DEFCONST 3-4 0
DEFCODE %1, %2, %4
    mov     rax, %3
    PUSH_DS rax
    NEXT
%endmacro
%endif ; FORTH_INC

