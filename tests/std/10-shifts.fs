\ Missing words 10: 2* 2/ LSHIFT RSHIFT
\ Run: cat tests/tester.fs tests/todo/10-shifts.fs | ./build/bin/forth

: GROW 1 62 0 DO 2 * LOOP ;
GROW 1- GROW + CONSTANT MAX-N
MAX-N INVERT CONSTANT MIN-N
0 INVERT CONSTANT <TRUE>
0 CONSTANT <FALSE>

\ 2* ( n -- n*2 )  shift left one bit
T{ 0 2* -> 0 }T
T{ 1 2* -> 2 }T
T{ 4000 2* -> 8000 }T
T{ -1 2* -> -2 }T
T{ MAX-N 2* -> -2 }T

\ 2/ ( n -- n/2 )  ARITHMETIC shift right: the sign bit is kept
T{ 0 2/ -> 0 }T
T{ 1 2/ -> 0 }T
T{ 4000 2/ -> 2000 }T
T{ -2 2/ -> -1 }T
T{ -1 2/ -> -1 }T
T{ MIN-N 2/ MIN-N AND -> MIN-N }T

\ LSHIFT ( x u -- x' )
T{ 1 0 LSHIFT -> 1 }T
T{ 1 1 LSHIFT -> 2 }T
T{ 1 2 LSHIFT -> 4 }T
T{ 1 63 LSHIFT -> MIN-N }T
T{ -1 1 LSHIFT -> -2 }T

\ RSHIFT ( x u -- x' )  LOGICAL shift right: zeros come in at the top
T{ 1 0 RSHIFT -> 1 }T
T{ 1 1 RSHIFT -> 0 }T
T{ 2 1 RSHIFT -> 1 }T
T{ 4 2 RSHIFT -> 1 }T
T{ MIN-N 63 RSHIFT -> 1 }T
T{ -1 1 RSHIFT -> MAX-N }T

T{ DEPTH -> 0 }T
." DONE"
