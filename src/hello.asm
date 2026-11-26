
extern plat_bye

section .rodata
	hello db "Hello, World!"
	hello_len equ $ - hello

section .text

global _start

_start:
	mov eax, 1		; write syscall
	mov edi, 1		; std out
	lea rsi, [rel hello]	; string to print
	mov rdx, hello_len	; length
	syscall

	call plat_bye
