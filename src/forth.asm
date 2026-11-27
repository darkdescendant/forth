
%include "macros.inc"

extern plat_key
extern plat_bye
extern plat_emit

section .rodata

section .text
	prompt	db '>'
	space	db ' '
	nl	db 10 

global _start

_start:

.read_key:
	
	mov rdi, 10 
	call plat_emit

	mov rdi, '>'
	call plat_emit

	mov rdi, ' '
	call plat_emit

	call plat_key
	cmp rax, -1
	je .exit

	mov rdi, rax
	call plat_emit
	jmp .read_key

.exit:
	bye 0
