\ Missing words 2: ABS MIN MAX
\ Run: cat tests/tester.fs tests/todo/2-abs-min-max.fs | ./build/bin/forth

: GROW 1 62 0 DO 2 * LOOP ;
GROW 1- GROW + CONSTANT MAX-N
MAX-N INVERT CONSTANT MIN-N

\ ABS ( n -- |n| )
T{ 0 ABS -> 0 }T
T{ 1 ABS -> 1 }T
T{ -1 ABS -> 1 }T
T{ -123 ABS -> 123 }T
T{ MAX-N ABS -> MAX-N }T
T{ MIN-N 1+ ABS -> MAX-N }T

\ MIN ( a b -- smaller )
T{ 0 1 MIN -> 0 }T
T{ 1 0 MIN -> 0 }T
T{ -1 0 MIN -> -1 }T
T{ 0 -1 MIN -> -1 }T
T{ 1 1 MIN -> 1 }T
T{ -5 5 MIN -> -5 }T
\ Signed compare: MIN-N is the smallest number, not the largest
T{ MIN-N MAX-N MIN -> MIN-N }T
T{ MAX-N MIN-N MIN -> MIN-N }T

\ MAX ( a b -- larger )
T{ 0 1 MAX -> 1 }T
T{ 1 0 MAX -> 1 }T
T{ -1 0 MAX -> 0 }T
T{ 0 -1 MAX -> 0 }T
T{ 1 1 MAX -> 1 }T
T{ -5 5 MAX -> 5 }T
T{ MIN-N MAX-N MAX -> MAX-N }T
T{ MAX-N MIN-N MAX -> MAX-N }T

T{ DEPTH -> 0 }T
." DONE"
