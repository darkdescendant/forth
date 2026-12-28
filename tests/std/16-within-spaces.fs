\ Missing words 16: TRUE FALSE BL 0<> U> WITHIN SPACES
\ Run: cat tests/tester.fs tests/todo/16-within-spaces.fs | ./build/bin/forth
\ SPACES output is checked by 16-spaces.in (see the comment there).

: GROW 1 62 0 DO 2 * LOOP ;   \ 2^62
GROW 1- GROW + CONSTANT MAX-N
MAX-N INVERT CONSTANT MIN-N

\ TRUE FALSE BL are constants
T{ TRUE -> -1 }T
T{ FALSE -> 0 }T
T{ BL -> 32 }T

\ 0<> ( x -- flag )  true when x is not zero; the flag must be -1, not x
T{ 0 0<> -> FALSE }T
T{ 5 0<> -> TRUE }T
T{ -1 0<> -> TRUE }T
T{ MIN-N 0<> -> TRUE }T

\ U> ( u1 u2 -- flag )  unsigned greater-than
T{ 2 1 U> -> TRUE }T
T{ 1 2 U> -> FALSE }T
T{ 1 1 U> -> FALSE }T
T{ -1 1 U> -> TRUE }T      \ -1 is the biggest unsigned number
T{ 1 -1 U> -> FALSE }T
T{ MIN-N MAX-N U> -> TRUE }T

\ WITHIN ( n lo hi -- flag )  true when lo <= n < hi
T{ 1 0 2 WITHIN -> TRUE }T
T{ 0 0 2 WITHIN -> TRUE }T     \ lo is included
T{ 2 0 2 WITHIN -> FALSE }T    \ hi is not
T{ 3 0 2 WITHIN -> FALSE }T
T{ -1 0 2 WITHIN -> FALSE }T
T{ -3 -5 5 WITHIN -> TRUE }T
T{ -5 -5 5 WITHIN -> TRUE }T
T{ -6 -5 5 WITHIN -> FALSE }T
T{ 5 -5 5 WITHIN -> FALSE }T
T{ 3 3 3 WITHIN -> FALSE }T    \ empty range
T{ MIN-N MIN-N MAX-N WITHIN -> TRUE }T
T{ MAX-N MIN-N MAX-N WITHIN -> FALSE }T
T{ MAX-N 0 MIN-N WITHIN -> TRUE }T

\ When hi < lo the range wraps around: everything EXCEPT hi <= n < lo
T{ 10 5 0 WITHIN -> TRUE }T
T{ -1 5 0 WITHIN -> TRUE }T
T{ 3 5 0 WITHIN -> FALSE }T
T{ 0 5 0 WITHIN -> FALSE }T

\ SPACES ( n -- )  only the stack effect here; 0 or negative prints nothing
T{ 0 SPACES -> }T
T{ 3 SPACES -> }T
T{ -2 SPACES -> }T

T{ DEPTH -> 0 }T
." DONE"
