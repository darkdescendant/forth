%ifndef FORTH_INC
%define FORTH_INC

%define F_IMMED         0x80
%define F_HIDDEN        0x20
%define F_LENMASK       0x1F

; This defines the current head of the dictionary
%define LINK            0

; Symbols defined in forth.asm that boot.asm needs. Every other word is
; only referenced inside forth.asm, so it needs no extern.
extern LOADPRELUDE
extern QUIT
extern BYE
extern TITLE
extern IS_TTY
extern ZBRANCH

extern ds_base
extern rs_top

; Call to the next word to execute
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

; Header takes 2 paramters: The string
; name for the word, and the label of the
; word that can be used in manually build FORTH.
;
; The third paramerter is optional and is one
; of HIDDEN or IMMEDIATE.
;
; The current definition of the dictionary
; head is used to fill in the link to the
; last ditionarty entrey, and then LINK is
; redefined to be a pointer to the new
; entry.
%macro HEADER 2-3 0
%strlen  len %1
%if len > F_LENMASK
%assign %%maxlen F_LENMASK
%error Word %1 has a length (len) that is greater than max length (%%maxlen).
%endif
section .data
global %2
head_%2:    dq LINK      ; The pointer to the previous word in the dictionary
%define LINK head_%2     ; Redefine the link pointer to this new workd
        db  len | %3     ; Length of the word string or'd with the masks
        db  %1           ; The actual word string.
align 8,db 0             ; Align that to the next 8 byte boundary.
%2:
%endmacro

; Macro used to define a prim word that we can execute.
; Defined using ASM primitives and not FORTH.
%macro DEFCODE 2-3 0
HEADER %1, %2, %3
    dq  code_%2
section .text
code_%2:
%endmacro

; Macro used to define actual FORTH words in
; assembly source rather than FORTH source.
%macro DEFWORD 2-3 0
HEADER %1, %2, %3
    dq DOCOL
%endmacro

; A variable that can be written.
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

; A const value that can be only read.
%macro DEFCONST 3-4 0
DEFCODE %1, %2, %4
    mov     rax, %3
    PUSH_DS rax
    NEXT
%endmacro
%endif ; FORTH_INC

