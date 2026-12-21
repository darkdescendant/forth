;--------------------------------------------
; Interpreter
;--------------------------------------------

%include "forth.inc"
%include "macros.inc"
%include "platform.inc"

%define TIB_SIZE    256

extern var_BASE
section .rodata
prelude:    incbin "prelude.fs"
prelude_end:

section .data
prelude_ptr: dq prelude


section .bss
global word_buffer
word_buffer: resb 32
; Text input processing buffer
global tib
tib:         resb TIB_SIZE
global tibc
tibc:        resq 1
global to_in
to_in:       resq 1

section .text
global _prelude_off
_prelude_off:
    mov     qword [prelude_ptr], 0
    ret

global _getc
;---------------------------------------------
; Reads characters from an internal binary
; buffer rather than plat_key like _refill.
;
; Next input byte in rax, or PLAT_EOF if done.
; Clobbers rdx
;---------------------------------------------
_getc:
    mov     rdx, [prelude_ptr]
    test    rdx, rdx
    jz      .get_key
    cmp     rdx, prelude_end
    jae     .eof
    movzx   eax, byte [rdx]
    inc     rdx
    mov     [prelude_ptr], rdx
    ret
.get_key:
    call    plat_key
    ret
.eof:
    mov     qword [prelude_ptr], 0
    mov     rax, PLAT_EOF
    ret

;---------------------------------------------
; Reads one line into the TIB, setting
; #TIB (tibc) to length read and >IN (to_in) to the
; beginning index. The trailing new line is not include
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
    call    _getc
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
    cmp     [tib + r11 - 1], 10
    jne     .store
    dec     r11
.store:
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
    lea     rdi, [word_buffer]
.skip:
    call    _next_char
    cmp     rax, PLAT_EOL
    je      .exit
    cmp     rax, '\'
    je      .comment
    cmp     rax, ' '
    jle     .skip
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


extern  var_LATEST

global _find
;---------------------------------------------
; Find the word that matches the input
; request.
;
; Input registers:
;   rdi  The pointer to the word text.
;   rcx  The length of the text.
; Output registers:
;   rax: The adress of the matching word header. or 0
;
; rdx, rbx, and r11 are clobbered.
; rcx, rdi are preserved
;---------------------------------------------
_find:
    mov     rax, [var_LATEST]
.next:
    test    rcx, rcx
    je      .clear
    test    rax, rax
    je      .exit
    mov     dl, byte [rax + 8]
    and     dl, F_LENMASK | F_HIDDEN
    cmp     cl, dl
    jne     .follow
    mov     r11, 0
.loop:
    movzx   edx, byte [rax + 9 + r11]
    movzx   ebx,  byte [rdi + r11]
    cmp     rdx, rbx
    jne     .follow
    inc     r11
    cmp     r11, rcx
    jl      .loop
    jmp     .exit
.follow:
    mov     rax, [rax]
    jmp     .next
.clear:
    xor     rax, rax
.exit:
    ret

global _number
;---------------------------------------------
; Given a string, will parse our a number,
; returning the number and the remaining
; count of characters, or 0 if the whole word
; was converted to a number.
;
; Input registers:
;   rax  The pointer to the word text.
;   rcx  The length of the text.
;        Must be > 0.
; Output registers:
;   rbx: The number, if parse, or 0
;   rcx: The remaining number of characters.
;        0 means the word converted totally to
;        a number
;
; rdx, rbx, rdi, and r11 are clobbered.
; rcx is preserved
;---------------------------------------------
_number:
.next:
    ; clear registers
    xor     rbx, rbx
    xor     rdx, rdx
    xor     r11, r11
    mov     rdi, 1
    ; validate input
    test    rcx, rcx
    je      .no_digit
    test    rax, rax
    je      .no_digit
    ; check first byte for -/+
    movzx   edx, byte [rax]
    cmp     rdx, '-'
    jne    .pos
    mov     rdi, -1
    jmp     .remove
.pos:
    cmp     rdx, '+'
    jne     .loop
.remove:
    add     r11, 1
    cmp     r11, rcx
    jb      .loop
.no_digit:
    xor     r11, r11
    jmp     .exit
    ; Parse number
.loop:
    cmp     r11, rcx
    jae     .exit
    movzx   edx, byte [rax + r11]
    sub     rdx, '0'
    cmp     rdx, 9
    jbe     .base
    sub     rdx, 7
    cmp     rdx, 10
    jb      .exit
.base:
    cmp     rdx, [var_BASE]
    jae     .exit
.number:
    imul    rbx, [var_BASE]
    add     rbx, rdx
    inc     r11
    jmp     .loop
.exit:
    imul    rbx, rdi
    sub     rcx, r11
    ret
