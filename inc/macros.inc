; =============================================================================
; macros.inc -- general-purpose assembler macros, shared by every source file.
; =============================================================================
%ifndef MACROS_INC
%define MACROS_INC

default rel                             ; [label] memory references are
                                        ; RIP-relative, so no "rel" needed

; -----------------------------------------------------------------------------
; PUSHM reg, reg, ...   push registers, left to right
; POPM  reg, reg, ...   pop registers, right to left
;
; Pass both the SAME list (ideally one %define) and the order always matches:
;       PUSHM   SAVED_REGS
;       ...
;       POPM    SAVED_REGS
; -----------------------------------------------------------------------------
%macro PUSHM 1-*
  %rep %0
        push    %1
    %rotate 1
  %endrep
%endmacro

%macro POPM 1-*
  %rep %0
    %rotate -1
        pop     %1
  %endrep
%endmacro

%endif ; MACROS_INC
