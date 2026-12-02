;--------------------------------------------
; Interpreter
;--------------------------------------------

%include "forth.inc"
%include "macros.inc"
%include "platform.inc"

%define TIB_SIZE    256

section .bss
global word_buffer
word_buffer: resb 32
global tib
tib:         resb TIB_SIZE
global tibc
tibc:        resq 1
global to_in
to_in:          resq 1

section .text
;---------------------------------------------
; Reads one line into the TIB, setting
; #TIB (tibc) to length read and >IN (to_in) to the
; beginning index. The trailing new line is include
; in the #TIB (tibc) count.
;
; rax and r11 are clobbered.
; returns -1 in rax if a line was read
; otherwise 0.
;---------------------------------------------

global _refill
_refill:
    xor     r11, r11
    mov     [tibc],  qword 0
    mov     [to_in], qword 0
.read:
    call    plat_key
    cmp     rax, PLAT_EOF
    je      .exit
    cmp     r11, TIB_SIZE
    je      .ignore
    mov     [tib + r11], al
    inc     r11
.ignore:
    cmp     al, 10
    jne     .read
.exit:
    xor     rax, rax
    cmp     r11, 0
    je      .ret
    mov     [tibc], r11
    mov     rax, -1
.ret:
    ret

global _next_char
;---------------------------------------------
; Returns the next character in the TIB and
; increments the >IN pointer. If the >IN pointer
; is past the end of the TIB (as per TIBC), the
; return -1.
;
; Clobbers rax, rdx
; Returns the next character in the TIB, or PLAT_EOF
; in rax.
;---------------------------------------------
_next_char:
    mov     rax, PLAT_EOL
    mov     rdx, [to_in]
    cmp     rdx, [tibc]
    jae     .exit
    movzx   eax, byte [tib + rdx]
    inc     rdx
    mov     [to_in], rdx
.exit:
    ret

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
; rcx = 0 -> End of line.
;
; rax, rdx and r11 are clobbered.
;---------------------------------------------
_word:
    xor     r11, r11
    xor     rcx, rcx
.skip:
    call    _next_char
    cmp     rax, PLAT_EOL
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
    call    _next_char
    cmp     rax, ' '
    jg      .copy
.out:
    mov     rcx, r11
    jmp     .exit
.comment:
    call    _next_char
    cmp     rax, PLAT_EOF
    je      .exit
    cmp     rax, 10
    jne     .comment
    jmp     .skip
.exit:
    ret
.overflow:
    call    _next_char
    cmp     rax, PLAT_EOF
    je      .out
    cmp     rax, ' '
    jle     .out
    jmp     .overflow

