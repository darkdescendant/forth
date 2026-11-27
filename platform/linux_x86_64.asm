%include "macros.inc"

%define SYSCALL_READ 	0
%define SYSCALL_WRITE 	1
%define SYSCALL_EXIT 	60


%define IO_STDIN	0
%define IO_STDOUT	1

%define READ_BUFFER_LEN	4096

section .bss
	emit_buf resb 1
	key_buf  resb READ_BUFFER_LEN
	key_len  resq 1
	key_pos  resq 1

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

	mov rcx, [rel key_pos]
	cmp rcx, [rel key_len]
	jne .no_fetch
	
	mov eax, SYSCALL_READ
	mov edi, IO_STDIN
	lea rsi, [rel key_buf]
	mov rdx, READ_BUFFER_LEN 
	syscall
	cmp rax, 0
	jle .no_value

	mov [rel key_len], rax
	mov qword [rel key_pos], 0
.no_fetch:
	lea rsi, [rel key_buf]
	mov rcx, [rel key_pos]
	movzx eax, byte [rsi + rcx]
	inc qword [rel key_pos]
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

