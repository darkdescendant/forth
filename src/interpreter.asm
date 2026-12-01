;--------------------------------------------
; Interpreter
;--------------------------------------------

%include "forth.inc"
%include "macros.inc"
%include "platform.inc"

section .bss
global word_buffer
word_buffer: resb 32

section .text
global _word
;---------------------------------------------
; Get the next word from the input stream.
; A word is delimited by whitespace and is < 32
; characters in length. A word longer than that
; is truncated to 31.
;
; Input registers: None
; Output registers:
;   rdi: The address of the start of the word.
;   rcx: The length of the word.
;
; rcx = 0 -> EOF and rdi is undefined.
;
; rax and r11 are clobbered.
;---------------------------------------------
_word:
    xor     r11, r11
    xor     rcx, rcx
.skip:
    call    plat_key
    cmp     rax, PLAT_EOF
    je      .exit
    cmp     rax, '\'
    je      .comment
    cmp     rax, ' '
    jle     .skip
    lea     rdi, [word_buffer]
.copy:
    cmp     r11, F_LENMASK
    jge     .overflow
    mov     [rdi + r11], al
    inc     r11
    call    plat_key
    cmp     rax, ' '
    jg      .copy
.out:
    mov     rcx, r11
    jmp     .exit
.comment:
    call    plat_key
    cmp     rax, PLAT_EOF
    je      .exit
    cmp     rax, 10
    jne     .comment
    jmp     .skip
.exit:
    ret
.overflow:
    call    plat_key
    cmp     rax, PLAT_EOF
    je      .out
    cmp     rax, ' '
    jle     .out
    jmp     .overflow

