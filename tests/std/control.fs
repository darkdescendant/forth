\ Core tests, group 3: control flow
\ Run: cat tests/tester.fs tests/std/control.fs | ./build/bin/forth
\ Control words only work inside a definition, so each test defines
\ a small word first.

\ IF THEN: any non-zero value counts as true
: GI1 IF 123 THEN ;
T{ 0 GI1 -> }T
T{ 1 GI1 -> 123 }T
T{ -1 GI1 -> 123 }T
T{ 99 GI1 -> 123 }T

\ IF ELSE THEN
: GI2 IF 123 ELSE 234 THEN ;
T{ 0 GI2 -> 234 }T
T{ 1 GI2 -> 123 }T
T{ -1 GI2 -> 123 }T

\ Nested IF: ( inner-flag outer-flag -- n )
: GI3 IF IF 1 ELSE 2 THEN ELSE IF 3 ELSE 4 THEN THEN ;
T{ 0 0 GI3 -> 4 }T
T{ 1 0 GI3 -> 3 }T
T{ 0 1 GI3 -> 2 }T
T{ 1 1 GI3 -> 1 }T

\ Empty branches
: GI4 IF ELSE THEN ;
T{ 0 GI4 -> }T
T{ 1 GI4 -> }T

\ Code before and after the IF
: GI5 DUP 0< IF NEGATE THEN 1+ ;
T{ 5 GI5 -> 6 }T
T{ -5 GI5 -> 6 }T
T{ 0 GI5 -> 1 }T

\ EXIT leaves the word early
: GE1 1 EXIT 2 ;
T{ GE1 -> 1 }T
: GE2 IF 1 EXIT THEN 2 ;
T{ 0 GE2 -> 2 }T
T{ 1 GE2 -> 1 }T

\ BEGIN UNTIL: the body always runs at least once
: GU1 BEGIN DUP 1+ DUP 5 > UNTIL ;
T{ 3 GU1 -> 3 4 5 6 }T
T{ 5 GU1 -> 5 6 }T
T{ 6 GU1 -> 6 7 }T

\ BEGIN WHILE REPEAT: the body may not run at all
: GW1 BEGIN DUP 5 < WHILE DUP 1+ REPEAT ;
T{ 0 GW1 -> 0 1 2 3 4 5 }T
T{ 4 GW1 -> 4 5 }T
T{ 5 GW1 -> 5 }T
T{ 6 GW1 -> 6 }T

\ Sum n + (n-1) + ... + 1
: GW2 0 SWAP BEGIN DUP WHILE DUP ROT + SWAP 1- REPEAT DROP ;
T{ 10 GW2 -> 55 }T
T{ 1 GW2 -> 1 }T
T{ 0 GW2 -> 0 }T

\ A BEGIN loop inside a BEGIN loop: adds 1 for every step of the
\ inner loop, so the answer is n + (n-1) + ... + 1 again
: GW3 0 SWAP BEGIN DUP WHILE DUP BEGIN DUP WHILE ROT 1+ ROT ROT 1- REPEAT DROP 1- REPEAT DROP ;
T{ 3 GW3 -> 6 }T
T{ 4 GW3 -> 10 }T
T{ 0 GW3 -> 0 }T

\ DO LOOP and I: ( limit start -- )
: GD1 DO I LOOP ;
T{ 4 1 GD1 -> 1 2 3 }T
T{ 2 -1 GD1 -> -1 0 1 }T
T{ 1 0 GD1 -> 0 }T

\ Sum 0 + 1 + ... + (n-1)
: GD2 0 SWAP 0 DO I + LOOP ;
T{ 5 GD2 -> 10 }T
T{ 1 GD2 -> 0 }T

\ Nested DO loops: I is the innermost index
: GD3 3 0 DO 2 0 DO 1 LOOP LOOP ;
T{ GD3 -> 1 1 1 1 1 1 }T
: GD4 3 0 DO 2 0 DO I LOOP LOOP ;
T{ GD4 -> 0 1 0 1 0 1 }T
\ Outside the inner loop, I is the outer index again
: GD5 3 0 DO 2 0 DO LOOP I LOOP ;
T{ GD5 -> 0 1 2 }T

\ LEAVE jumps past LOOP straight away
: GL1 10 0 DO I DUP 3 = IF LEAVE THEN LOOP ;
T{ GL1 -> 0 1 2 3 }T
: GL2 10 0 DO I 2 = IF LEAVE THEN I LOOP ;
T{ GL2 -> 0 1 }T
: GL3 5 0 DO LEAVE LOOP 99 ;
T{ GL3 -> 99 }T
\ LEAVE only leaves the innermost loop
: GL4 3 0 DO 5 0 DO I 1 = IF LEAVE THEN I LOOP LOOP ;
T{ GL4 -> 0 0 0 }T

\ UNLOOP then EXIT leaves the word from inside a loop
: GX1 10 0 DO I 3 = IF UNLOOP 77 EXIT THEN LOOP 88 ;
T{ GX1 -> 77 }T
: GX2 3 0 DO 3 0 DO I 1 = IF UNLOOP UNLOOP 55 EXIT THEN LOOP LOOP 66 ;
T{ GX2 -> 55 }T

\ RECURSE
: GFACT DUP 2 < IF DROP 1 ELSE DUP 1- RECURSE * THEN ;
T{ 0 GFACT -> 1 }T
T{ 1 GFACT -> 1 }T
T{ 5 GFACT -> 120 }T
T{ 10 GFACT -> 3628800 }T
: GFIB DUP 2 < IF EXIT THEN DUP 1- RECURSE SWAP 2 - RECURSE + ;
T{ 0 GFIB -> 0 }T
T{ 1 GFIB -> 1 }T
T{ 10 GFIB -> 55 }T

\ ' ['] EXECUTE
T{ 1 ' DUP EXECUTE -> 1 1 }T
T{ 3 4 ' + EXECUTE -> 7 }T
T{ ' DUP ' DUP = -> -1 }T
T{ ' DUP ' DROP = -> 0 }T
: GT1 ['] SWAP ;
T{ 1 2 GT1 EXECUTE -> 2 1 }T
T{ GT1 ' SWAP = -> -1 }T
: GT2 EXECUTE ;
T{ 3 4 ' * GT2 -> 12 }T
T{ 5 ' GFACT GT2 -> 120 }T

T{ DEPTH -> 0 }T
." DONE"
