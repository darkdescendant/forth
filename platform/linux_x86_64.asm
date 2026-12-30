; =============================================================================
; linux_x86_64.asm -- platform layer for Linux on x86-64.
;
; Implements the interface described in inc/platform.inc using raw Linux
; syscalls (no libc). This is the only file that executes "syscall".
; =============================================================================
%include "macros.inc"
%include "platform.inc"

; Linux syscall numbers (see /usr/include/asm/unistd_64.h)
SYS_READ        equ 0
SYS_WRITE       equ 1
SYS_IOCTL       equ 16
SYS_EXIT        equ 60

STDIN           equ 0
STDOUT          equ 1
TCGETS          equ 0x5401

KEY_BUF_LEN     equ 4096

; Registers that our syscalls overwrite (rax is the result, so not saved):
; rcx and r11 by the syscall instruction itself, rdi/rsi/rdx for arguments.
%define SAVED_REGS rcx, rdx, rsi, rdi, r11

section .bss
    alignb  8
key_len         resq 1              ; bytes in key_buf from the last read
key_pos         resq 1              ; index of the next byte to hand out
key_buf         resb KEY_BUF_LEN
emit_buf        resb 1
termio_buf      resb 64

section .text

; -----------------------------------------------------------------------------
; plat_init -- nothing to set up on Linux.
; -----------------------------------------------------------------------------
global plat_init
plat_init:
    ret

; -----------------------------------------------------------------------------
; plat_key -- next input byte in rax, or PLAT_EOF.
; Hands out bytes from key_buf; refills it with one read() when it runs dry.
; -----------------------------------------------------------------------------
global plat_key
plat_key:
    PUSHM   SAVED_REGS
    lea     rsi, [key_buf]          ; used by both read() and the fetch
    mov     rcx, [key_pos]
    cmp     rcx, [key_len]
    jne     .fetch                  ; bytes left: no syscall needed

    ; buffer empty -> refill: read(STDIN, key_buf, KEY_BUF_LEN)
    mov     eax, SYS_READ
    mov     edi, STDIN
    mov     edx, KEY_BUF_LEN
    syscall                         ; rsi survives; rcx does not
    test    rax, rax
    jle     .eof                    ; 0 = end of input, <0 = error
    mov     [key_len], rax
    xor     ecx, ecx                ; start again at the front
.fetch:
    movzx   eax, byte [rsi + rcx]
    inc     rcx
    mov     [key_pos], rcx
.done:
    POPM    SAVED_REGS
    ret
.eof:
    mov     rax, PLAT_EOF
    jmp     .done

; -----------------------------------------------------------------------------
; plat_emit -- write the byte in dil. Write errors are ignored.
; -----------------------------------------------------------------------------
global plat_emit
plat_emit:
    PUSHM   SAVED_REGS
    mov     [emit_buf], dil         ; write() needs the byte in memory
    mov     eax, SYS_WRITE
    mov     edi, STDOUT
    lea     rsi, [emit_buf]
    mov     edx, 1
    syscall
    POPM    SAVED_REGS
    ret

; -----------------------------------------------------------------------------
; plat_bye -- exit with the status in edi. Nothing to save: never returns.
; -----------------------------------------------------------------------------
global plat_bye
plat_bye:
    mov     eax, SYS_EXIT
    syscall                         ; never returns

global plat_istty
; -----------------------------------------------------------------------------
; Returns if the terminal is an STDIN TTY or not.
; rax: 1 -> terminal, 0 not.
; -----------------------------------------------------------------------------
plat_istty:
    PUSHM   SAVED_REGS
    mov     rax, SYS_IOCTL
    mov     rdi, STDIN
    mov     rsi, TCGETS
    mov     rdx, termio_buf
    syscall
    POPM    SAVED_REGS
    cmp     rax, 0
    jne     .no_terminal
    mov     rax, 1
    ret
.no_terminal:
    mov     rax, 0
    ret
