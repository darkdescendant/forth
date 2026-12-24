\ Missing words 9: 0> U<
\ Run: cat tests/tester.fs tests/todo/09-zero-gt-u-less.fs | ./build/bin/forth

: GROW 1 62 0 DO 2 * LOOP ;
GROW 1- GROW + CONSTANT MAX-N
MAX-N INVERT CONSTANT MIN-N
0 INVERT CONSTANT <TRUE>
0 CONSTANT <FALSE>

\ 0> ( n -- flag )
T{ 0 0> -> <FALSE> }T
T{ 1 0> -> <TRUE> }T
T{ -1 0> -> <FALSE> }T
T{ MAX-N 0> -> <TRUE> }T
T{ MIN-N 0> -> <FALSE> }T

\ U< ( u1 u2 -- flag )  unsigned: negative numbers are huge
T{ 0 1 U< -> <TRUE> }T
T{ 1 0 U< -> <FALSE> }T
T{ 1 1 U< -> <FALSE> }T
T{ 1 -1 U< -> <TRUE> }T
T{ -1 1 U< -> <FALSE> }T
T{ MAX-N MIN-N U< -> <TRUE> }T
T{ MIN-N MAX-N U< -> <FALSE> }T
T{ -2 -1 U< -> <TRUE> }T

T{ DEPTH -> 0 }T
." DONE"
