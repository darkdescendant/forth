; =============================================================================
; forth.asm -- the Forth core.
;
; Core words for Forth system.
; =============================================================================
%include "forth.inc"
%include "macros.inc"
%include "platform.inc"

section .text
global DOCOL
DOCOL:
    PUSH_RS rsi
    add     rax, 8
    mov     rsi, rax
    NEXT

DEFCODE EXIT
    POP_RS rsi
    NEXT

DEFCODE BYE
    EXIT_WITH 0

DEFCODE LIT
    lodsq
    PUSH_DS rax
    NEXT

DEFCODE EMIT
    POP_DS  rdi
    call    plat_emit
    NEXT

DEFCODE HEX_DOT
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

DEFCODE DUP
    mov     rax, [rsp]
    push    rax
    NEXT

DEFCODE DROP
    add     rsp, 8
    NEXT

DEFCODE SWAP
    POP_DS  rdx
    POP_DS  rdi
    PUSH_DS rdx
    PUSH_DS rdi
    NEXT

DEFCODE OVER
    mov     rdx, [rsp + 8]
    PUSH_DS rdx
    NEXT

DEFCODE ROT
    POP_DS  rax
    POP_DS  rdx
    POP_DS  rdi
    PUSH_DS rdx
    PUSH_DS rax
    PUSH_DS rdi
    NEXT

DEFCODE TO_R
    POP_DS  rax
    PUSH_RS rax
    NEXT

DEFCODE R_FROM
    POP_RS  rax
    PUSH_DS rax
    NEXT

DEFCODE PLUS
    POP_DS  rdx
    add     [rsp], rdx
    NEXT

DEFCODE MINUS
    POP_DS  rdx
    sub     [rsp], rdx
    NEXT

DEFCODE STAR
    POP_DS  rdx
    imul    rdx, [rsp]
    mov     [rsp], rdx
    NEXT

DEFCODE SLASH_MOD
    POP_DS  rcx
    POP_DS  rax
    cqo
    idiv    rcx
    PUSH_DS rdx
    PUSH_DS rax
    NEXT

DEFCODE AND
    POP_DS  rdx
    and     [rsp], rdx
    NEXT

DEFCODE OR
    POP_DS  rdx
    or      [rsp], rdx
    NEXT

DEFCODE XOR
    POP_DS  rdx
    xor     [rsp], rdx
    NEXT

DEFCODE INVERT
    not     qword [rsp]
    NEXT

DEFCODE EQUALS
    POP_DS  rdx
    POP_DS  rdi
    PUSH_DS rdi
    mov     qword [rsp], 0
    cmp     rdx, rdi
    jne     .exit
    not     qword [rsp]
.exit:
    NEXT

DEFCODE LESS
    POP_DS  rdx
    POP_DS  rdi
    PUSH_DS rdi
    mov     qword [rsp], 0
    cmp     rdi, rdx
    jge     .exit
    not     qword [rsp]
.exit:
    NEXT

DEFCODE ZERO_EQUALS
    mov     rdx, [rsp]
    mov     qword [rsp], 0
    test    rdx, rdx
    jnz     .exit
    not     qword [rsp]
.exit:
    NEXT

DEFCODE FETCH
    POP_DS  rdx
    mov     rdi, [rdx]
    PUSH_DS rdi
    NEXT

DEFCODE STORE
    POP_DS  rdx
    POP_DS  rdi
    mov     [rdx], rdi
    NEXT

DEFCODE C_FETCH
    POP_DS  rdx
    movzx   rdi, byte [rdx]
    PUSH_DS rdi
    NEXT

DEFCODE C_STORE
    POP_DS  rdx
    POP_DS  rdi
    mov     [rdx], dil
    NEXT

DEFCODE KEY
    call    plat_key
    PUSH_DS rax
    NEXT

DEFCODE BRANCH
    add     rsi, [rsi]
    NEXT

DEFCODE ZBRANCH
    POP_DS  rax
    test    rax, rax
    jne     .no_branch
    add     rsi, [rsi]
    NEXT
.no_branch:
    add     rsi, 8
    NEXT

; -----------------------------------------------------------------------------
; Colon words, built by hand until the DEFWORD macro exists (Phase 4).
; -----------------------------------------------------------------------------
section .data
global NL
NL:             dq  DOCOL, LIT, 10, EMIT, EXIT
global HI
HI:             dq  DOCOL, LIT, 'H', EMIT, LIT, 'I', EMIT, NL, EXIT
global PROMPT
PROMPT:         dq  DOCOL, NL, LIT, '>', EMIT, LIT, ' ', EMIT, EXIT
