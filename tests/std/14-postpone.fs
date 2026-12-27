\ Missing words 14: POSTPONE
\ Run: cat tests/tester.fs tests/todo/14-postpone.fs | ./build/bin/forth

\ --- A normal (non-IMMEDIATE) word: POSTPONE delays compiling it -------------

\ Defining a word that uses POSTPONE must not run DUP, or change the stack
T{ : C-DUP POSTPONE DUP ; IMMEDIATE -> }T

\ C-DUP runs while SQR is being compiled and puts DUP into SQR
: SQR C-DUP * ;
T{ 3 SQR -> 9 }T
T{ -4 SQR -> 16 }T

\ Each use compiles another copy
: DUP3 C-DUP C-DUP ;
T{ 7 DUP3 -> 7 7 7 }T

\ The standard test: a normal word postponed inside an IMMEDIATE word
: GT1 123 ;
: GT4 POSTPONE GT1 ; IMMEDIATE
: GT5 GT4 ;
T{ GT5 -> 123 }T

\ --- An IMMEDIATE word: POSTPONE compiles it so it runs later -------------

\ The standard test: without POSTPONE, GT6 would run while GT7 is compiled
: GT6 345 ; IMMEDIATE
: GT7 POSTPONE GT6 ;
T{ GT7 -> 345 }T

\ Our own control-flow words built from IF / ELSE / THEN
: MY-IF   POSTPONE IF   ; IMMEDIATE
: MY-ELSE POSTPONE ELSE ; IMMEDIATE
: MY-THEN POSTPONE THEN ; IMMEDIATE
: PICK12 MY-IF 1 MY-ELSE 2 MY-THEN ;
T{ -1 PICK12 -> 1 }T
T{  0 PICK12 -> 2 }T

\ A synonym for UNLESS: runs the body when the flag is false
: UNLESS POSTPONE 0= POSTPONE IF ; IMMEDIATE
: ZERO? UNLESS 99 THEN ;
T{ 0 ZERO? -> 99 }T
T{ 5 ZERO? -> }T

\ LITERAL is IMMEDIATE: POSTPONE it to compile a number computed at compile time
: LIT42 [ 6 7 * ] LITERAL ;
T{ LIT42 -> 42 }T
: COMPILE-SQUARE ( n -- ) DUP * POSTPONE LITERAL ; IMMEDIATE
: NINE [ 3 ] COMPILE-SQUARE ;
T{ NINE -> 9 }T

\ Your compile-only >R and R> are IMMEDIATE wrappers, so they postpone too
: MY>R POSTPONE >R ; IMMEDIATE
: MYR> POSTPONE R> ; IMMEDIATE
: RT ( a b -- b a ) MY>R 10 + MYR> ;
T{ 1 2 RT -> 11 2 }T

\ --- Mixed: one word postponing both kinds ---------------------------------
: DUP-IF POSTPONE DUP POSTPONE IF ; IMMEDIATE
: KEEP-NONZERO ( n -- n n | 0 ) DUP-IF DUP THEN ;
T{ 5 KEEP-NONZERO -> 5 5 }T
T{ 0 KEEP-NONZERO -> 0 }T

T{ DEPTH -> 0 }T
." DONE"
