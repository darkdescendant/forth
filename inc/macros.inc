
%macro bye 1
	mov edi, %1
	call plat_bye
%endmacro

%macro push_reg 0
	push rcx
	push rdi
	push rsi
	push rdx
	push r11
%endmacro

%macro pop_reg 0
	pop r11
	pop rdx
	pop rsi
	pop rdi
	pop rcx
%endmacro

