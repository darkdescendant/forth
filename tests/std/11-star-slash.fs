\ Missing words 11: */MOD */
\ Run: cat tests/tester.fs tests/todo/11-star-slash.fs | ./build/bin/forth
\ n1*n2 must be kept as a 128-bit result before dividing by n3,
\ so "MAX-N 2 2 */" gives MAX-N back. ": */ * / ;" fails that test.
\ Rounding matches / and MOD here: toward zero.

: GROW 1 62 0 DO 2 * LOOP ;
GROW 1- GROW + CONSTANT MAX-N
MAX-N INVERT CONSTANT MIN-N
0 INVERT CONSTANT <TRUE>
0 CONSTANT <FALSE>

\ */MOD ( n1 n2 n3 -- rem quot )
T{ 0 2 1 */MOD -> 0 0 }T
T{ 2 3 1 */MOD -> 0 6 }T
T{ 2 3 4 */MOD -> 2 1 }T
T{ -2 3 4 */MOD -> -2 -1 }T
T{ 2 -3 4 */MOD -> -2 -1 }T
T{ 2 3 -4 */MOD -> 2 -1 }T
T{ MAX-N 2 2 */MOD -> 0 MAX-N }T
T{ MAX-N MAX-N MAX-N */MOD -> 0 MAX-N }T

\ */ ( n1 n2 n3 -- quot )
T{ 0 2 1 */ -> 0 }T
T{ 2 3 1 */ -> 6 }T
T{ 2 3 4 */ -> 1 }T
T{ -7 2 3 */ -> -4 }T
T{ MAX-N 2 2 */ -> MAX-N }T
T{ MIN-N 2 4 */ -> MIN-N 2 / }T

T{ DEPTH -> 0 }T
." DONE"
