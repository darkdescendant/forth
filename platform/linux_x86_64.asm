%include "macros.inc"

%define SYSCALL_READ 	0
%define SYSCALL_WRITE 	1
%define SYSCALL_EXIT 	60


%define IO_STDIN	0
%define IO_STDOUT	1

section .bss
	emit_buf resb 1
	read_buf resb 1

section .text

global plat_init
global plat_key
global plat_emit
global plat_bye

plat_init:
	push_reg
	pop_reg
	ret

; returns byte in rax, or -1 at EOI
plat_key:
	push_reg
	mov eax, SYSCALL_READ
	mov edi, IO_STDIN
	lea rsi, [rel read_buf]
	mov rdx, 1
	syscall
	cmp rax, 0
	jle .no_value
	movzx eax, byte [rel read_buf]
	jmp .exit
.no_value:
	mov rax, -1
.exit:
	pop_reg
	ret

; char in dil
; no return value
plat_emit:
	push_reg
	mov [rel emit_buf], dil
	mov eax, SYSCALL_WRITE
	mov edi, IO_STDOUT
	lea rsi, [rel emit_buf]
	mov rdx, 1
	syscall
	pop_reg
	ret

; status in edi
; no return
plat_bye:
	mov eax, SYSCALL_EXIT
	syscall		; never returns

