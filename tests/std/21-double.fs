\ Missing words 21: S>D UM* M* UM/MOD SM/REM FM/MOD
\ Run: cat tests/tester.fs tests/todo/21-double.fs | ./build/bin/forth
\ U. and the error paths print, so they are checked by tests/todo/21-double.in.
\
\ A double (d, ud) is two cells: ( lo hi ), high cell on top.
\ Every double below is built explicitly: with S>D, or written as lo hi.

1 63 LSHIFT CONSTANT MIN-INT        \ -9223372036854775808
MIN-INT 1 - CONSTANT MAX-INT        \  9223372036854775807

\ S>D ( n -- d )  sign-extend: hi is 0 for n >= 0, -1 for n < 0
T{ 0 S>D -> 0 0 }T
T{ 5 S>D -> 5 0 }T
T{ -5 S>D -> -5 -1 }T
T{ MAX-INT S>D -> MAX-INT 0 }T
T{ MIN-INT S>D -> MIN-INT -1 }T

\ UM* ( u1 u2 -- ud )  unsigned 64x64 -> 128
T{ 0 0 UM* -> 0 0 }T
T{ 3 4 UM* -> 12 0 }T
T{ -1 2 UM* -> -2 1 }T                 \ (2^64-1)*2 = 2^65-2
T{ -1 -1 UM* -> 1 -2 }T                \ (2^64-1)^2 = 2^128 - 2^65 + 1
T{ 4294967296 4294967296 UM* -> 0 1 }T \ 2^32 * 2^32 = 2^64
T{ MIN-INT 2 UM* -> 0 1 }T             \ 2^63 * 2 = 2^64

\ M* ( n1 n2 -- d )  signed 64x64 -> 128
T{ 3 4 M* -> 12 0 }T
T{ -3 4 M* -> -12 -1 }T
T{ 3 -4 M* -> -12 -1 }T
T{ -3 -4 M* -> 12 0 }T
T{ -1 -1 M* -> 1 0 }T
T{ 0 -7 M* -> 0 0 }T
T{ MIN-INT -1 M* -> MIN-INT 0 }T       \ +2^63: fits in a double, not a single
T{ MIN-INT MIN-INT M* -> 0 4611686018427387904 }T
T{ MAX-INT MAX-INT M* -> 1 4611686018427387903 }T
T{ MIN-INT MAX-INT M* -> MIN-INT -4611686018427387904 }T

\ UM/MOD ( ud u -- urem uquot )  unsigned 128 / 64
T{ 7 0 2 UM/MOD -> 1 3 }T
T{ 5 0 7 UM/MOD -> 5 0 }T
T{ 0 0 3 UM/MOD -> 0 0 }T
T{ 0 1 10 UM/MOD -> 6 1844674407370955161 }T   \ 2^64 / 10
T{ 0 1 3 UM/MOD -> 1 6148914691236517205 }T    \ 2^64 / 3
T{ 10 0 -1 UM/MOD -> 10 0 }T                   \ divisor 2^64-1, not -1
T{ 0 -2 -1 UM/MOD -> -2 -2 }T                  \ hi has its top bit set
T{ -1 -2 -1 UM/MOD -> -2 -1 }T                 \ largest quotient that fits
T{ 12 4 UM* 4 UM/MOD -> 0 12 }T                \ round trip

\ SM/REM ( d n -- rem quot )  signed, symmetric: quotient rounds toward 0,
\ remainder has the sign of the dividend
T{ 7 S>D 2 SM/REM -> 1 3 }T
T{ -7 S>D 2 SM/REM -> -1 -3 }T
T{ 7 S>D -2 SM/REM -> 1 -3 }T
T{ -7 S>D -2 SM/REM -> -1 3 }T
T{ 6 S>D 3 SM/REM -> 0 2 }T
T{ -6 S>D 3 SM/REM -> 0 -2 }T
T{ 6 S>D -3 SM/REM -> 0 -2 }T
T{ -1 S>D 2 SM/REM -> -1 0 }T
T{ 1 S>D -2 SM/REM -> 1 0 }T
T{ 0 S>D 5 SM/REM -> 0 0 }T
T{ 0 S>D -5 SM/REM -> 0 0 }T
T{ MIN-INT S>D 1 SM/REM -> 0 MIN-INT }T
T{ MIN-INT S>D 2 SM/REM -> 0 -4611686018427387904 }T
T{ MIN-INT S>D -2 SM/REM -> 0 4611686018427387904 }T
T{ MAX-INT S>D -1 SM/REM -> 0 MIN-INT 1 + }T
T{ 0 1 3 SM/REM -> 1 6148914691236517205 }T    \ +2^64 / 3
T{ 0 -1 3 SM/REM -> -1 -6148914691236517205 }T \ -2^64 / 3
T{ -3 4 M* 4 SM/REM -> 0 -3 }T                 \ round trip

\ FM/MOD ( d n -- rem quot )  signed, floored: quotient rounds toward -inf,
\ remainder has the sign of the divisor. Differs from SM/REM only when the
\ remainder is non-zero and the signs of dividend and divisor differ.
T{ 7 S>D 2 FM/MOD -> 1 3 }T
T{ -7 S>D 2 FM/MOD -> 1 -4 }T
T{ 7 S>D -2 FM/MOD -> -1 -4 }T
T{ -7 S>D -2 FM/MOD -> -1 3 }T
T{ 6 S>D 3 FM/MOD -> 0 2 }T
T{ -6 S>D 3 FM/MOD -> 0 -2 }T
T{ 6 S>D -3 FM/MOD -> 0 -2 }T
T{ -1 S>D 2 FM/MOD -> 1 -1 }T                  \ quotient 0 before adjusting
T{ 1 S>D -2 FM/MOD -> -1 -1 }T                 \ quotient 0 before adjusting
T{ 0 S>D 5 FM/MOD -> 0 0 }T
T{ 0 S>D -5 FM/MOD -> 0 0 }T
T{ MIN-INT S>D 1 FM/MOD -> 0 MIN-INT }T
T{ MIN-INT S>D -2 FM/MOD -> 0 4611686018427387904 }T
T{ MAX-INT S>D 2 FM/MOD -> 1 4611686018427387903 }T
T{ MAX-INT S>D -2 FM/MOD -> -1 -4611686018427387904 }T
T{ 0 1 3 FM/MOD -> 1 6148914691236517205 }T    \ +2^64 / 3
T{ 0 -1 3 FM/MOD -> 2 -6148914691236517206 }T  \ -2^64 / 3
T{ -3 4 M* 4 FM/MOD -> 0 -3 }T                 \ round trip

T{ DEPTH -> 0 }T
." DONE"
