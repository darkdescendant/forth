; =============================================================================
; platform.inc -- the interface between the Forth core and the host OS.
;
; Every OS port (platform/*.asm) provides these routines, and the core uses
; nothing else to talk to the outside world.
;
; Calling convention (all routines):
;   - Argument, if any, in rdi (or edi / dil).
;   - Result, if any, in rax.
;   - ALL other registers are preserved, including rcx and r11, which the
;     kernel's syscall instruction overwrites. The core relies on this:
;     rsi, rbp and others will hold interpreter state.
;   - Flags are NOT preserved.
;
; Routine      Takes          Returns   Notes
; plat_init    -              -         One-time setup; call before any other.
; plat_key     -              rax       Next input byte (0..255), or PLAT_EOF
;                                       at end of input or on a read error.
;                                       Input is buffered.
; plat_emit    dil = byte     -         Write one byte to output. Unbuffered.
; plat_bye     edi = status   never     Exit the process with that status.
; plat_istty   -              rax       1 if in a terminal, 0 otherwise
; =============================================================================
%ifndef PLATFORM_INC
%define PLATFORM_INC

extern plat_init
extern plat_key
extern plat_emit
extern plat_bye
extern plat_istty

PLAT_EOF        equ -1              ; End of input
PLAT_EOL        equ -1              ; End of line

; EXIT_WITH status -- leave the program via the platform layer.
%macro EXIT_WITH 1
    mov     edi, %1
    call    plat_bye                ; never returns
%endmacro

%endif ; PLATFORM_INC
