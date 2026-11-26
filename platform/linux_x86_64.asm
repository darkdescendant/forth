
section .text

global plat_bye

plat_bye:
	mov eax, 60 	; exit syscall
	mov edi, 0	; status 0
	syscall		; never returns

