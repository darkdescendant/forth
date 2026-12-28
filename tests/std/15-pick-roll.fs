\ Missing words 15: PICK ROLL -ROT
\ Run: cat tests/tester.fs tests/todo/15-pick-roll.fs | ./build/bin/forth

\ PICK ( xu ... x1 x0 u -- xu ... x1 x0 xu )  copy the item u deep
\ (u itself doesn't count). 0 PICK is DUP, 1 PICK is OVER.
T{ 1 0 PICK -> 1 1 }T
T{ 1 2 0 PICK -> 1 2 2 }T
T{ 1 2 1 PICK -> 1 2 1 }T
T{ 1 2 3 2 PICK -> 1 2 3 1 }T
T{ 1 2 3 4 3 PICK -> 1 2 3 4 1 }T
T{ 1 2 3 4 5 6 7 8 7 PICK -> 1 2 3 4 5 6 7 8 1 }T

\ The index can be computed at run time
T{ 10 20 30 1 1 + PICK -> 10 20 30 10 }T

\ Inside a definition
: P2 ( a b c -- a b c a ) 2 PICK ;
T{ 7 8 9 P2 -> 7 8 9 7 }T

\ ROLL ( xu xu-1 ... x0 u -- xu-1 ... x0 xu )  move the item u deep to the top
\ 0 ROLL does nothing, 1 ROLL is SWAP, 2 ROLL is ROT.
T{ 1 0 ROLL -> 1 }T
T{ 1 2 1 ROLL -> 2 1 }T
T{ 1 2 3 2 ROLL -> 2 3 1 }T
T{ 1 2 3 4 1 ROLL -> 1 2 4 3 }T
T{ 1 2 3 4 2 ROLL -> 1 3 4 2 }T
T{ 1 2 3 4 3 ROLL -> 2 3 4 1 }T
T{ 1 2 3 4 5 6 7 8 7 ROLL -> 2 3 4 5 6 7 8 1 }T

\ The rest of the stack is left alone
T{ 9 1 2 3 2 ROLL -> 9 2 3 1 }T

: R3 ( a b c d -- b c d a ) 3 ROLL ;
T{ 1 2 3 4 R3 -> 2 3 4 1 }T

\ -ROT ( a b c -- c a b )  ROT the other way
T{ 1 2 3 -ROT -> 3 1 2 }T
T{ 1 2 3 ROT -ROT -> 1 2 3 }T
T{ 1 2 3 -ROT ROT -> 1 2 3 }T

T{ DEPTH -> 0 }T
." DONE"
