\ Core tests, group 2: arithmetic and comparison
\ Run: cat tests/tester.fs tests/std/arith.fs | ./build/bin/forth

\ The largest and smallest numbers, built without typing them in
: GROW ( -- n ) 1 62 0 DO 2 * LOOP ;
GROW 1- GROW + CONSTANT MAX-N
MAX-N INVERT CONSTANT MIN-N
T{ MAX-N -> 9223372036854775807 }T
T{ MIN-N -> -9223372036854775808 }T

\ + -
T{ 0 5 + -> 5 }T
T{ 5 -3 + -> 2 }T
T{ -5 -3 + -> -8 }T
T{ 0 5 - -> -5 }T
T{ 5 3 - -> 2 }T
T{ -5 -3 - -> -2 }T
T{ MAX-N 1 + -> MIN-N }T
T{ MIN-N 1 - -> MAX-N }T
T{ MAX-N MIN-N + -> -1 }T

\ 1+ 1- NEGATE
T{ 0 1+ -> 1 }T
T{ -1 1+ -> 0 }T
T{ 0 1- -> -1 }T
T{ MAX-N 1+ -> MIN-N }T
T{ MIN-N 1- -> MAX-N }T
T{ 0 NEGATE -> 0 }T
T{ 5 NEGATE -> -5 }T
T{ -5 NEGATE -> 5 }T
T{ MAX-N NEGATE -> MIN-N 1+ }T

\ *
T{ 0 5 * -> 0 }T
T{ 3 4 * -> 12 }T
T{ -3 4 * -> -12 }T
T{ -3 -4 * -> 12 }T
T{ MAX-N -1 * -> MIN-N 1+ }T
T{ 4294967296 1073741824 * -> 4611686018427387904 }T

\ /MOD ( n d -- rem quot ): rounds towards zero
T{ 7 2 /MOD -> 1 3 }T
T{ 6 2 /MOD -> 0 3 }T
T{ 0 5 /MOD -> 0 0 }T
T{ 1 5 /MOD -> 1 0 }T
T{ -7 2 /MOD -> -1 -3 }T
T{ 7 -2 /MOD -> 1 -3 }T
T{ -7 -2 /MOD -> -1 3 }T
T{ MAX-N 1 /MOD -> 0 MAX-N }T
T{ MIN-N 1 /MOD -> 0 MIN-N }T
T{ MIN-N MIN-N /MOD -> 0 1 }T

\ = <>
T{ 0 0 = -> -1 }T
T{ 1 0 = -> 0 }T
T{ -1 -1 = -> -1 }T
T{ MAX-N MIN-N = -> 0 }T
T{ 0 0 <> -> 0 }T
T{ 1 0 <> -> -1 }T
T{ MAX-N MIN-N <> -> -1 }T

\ < >
T{ 0 1 < -> -1 }T
T{ 1 0 < -> 0 }T
T{ 1 1 < -> 0 }T
T{ -1 0 < -> -1 }T
T{ -2 -1 < -> -1 }T
T{ MIN-N MAX-N < -> -1 }T
T{ MAX-N MIN-N < -> 0 }T
T{ MIN-N 0 < -> -1 }T
T{ 0 1 > -> 0 }T
T{ 1 0 > -> -1 }T
T{ 1 1 > -> 0 }T
T{ MAX-N MIN-N > -> -1 }T
T{ MIN-N MAX-N > -> 0 }T

\ 0= 0<
T{ 0 0= -> -1 }T
T{ 1 0= -> 0 }T
T{ -1 0= -> 0 }T
T{ MIN-N 0= -> 0 }T
T{ 0 0< -> 0 }T
T{ 1 0< -> 0 }T
T{ -1 0< -> -1 }T
T{ MIN-N 0< -> -1 }T
T{ MAX-N 0< -> 0 }T

T{ DEPTH -> 0 }T
." DONE"
