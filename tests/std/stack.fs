\ Core tests, group 1: stack and logic words
\ Run: cat tests/tester.fs tests/std/stack.fs | ./build/bin/forth

\ DEPTH
T{ DEPTH -> 0 }T
T{ 5 DEPTH -> 5 1 }T
T{ 5 6 DEPTH -> 5 6 2 }T

\ DUP DROP SWAP OVER ROT
T{ 1 DUP -> 1 1 }T
T{ 1 2 DROP -> 1 }T
T{ 0 DROP -> }T
T{ 1 2 SWAP -> 2 1 }T
T{ 1 2 OVER -> 1 2 1 }T
T{ 1 2 3 ROT -> 2 3 1 }T
T{ 1 2 3 ROT ROT -> 3 1 2 }T
T{ 1 2 3 ROT ROT ROT -> 1 2 3 }T

\ ?DUP 2DUP
T{ 0 ?DUP -> 0 }T
T{ 1 ?DUP -> 1 1 }T
T{ -1 ?DUP -> -1 -1 }T
T{ 1 2 2DUP -> 1 2 1 2 }T

\ >R R>
: GR1 >R R> ;
: GR2 >R >R R> R> ;
T{ 123 GR1 -> 123 }T
T{ 1 2 GR2 -> 1 2 }T
T{ -1 GR1 -> -1 }T

\ AND OR XOR
T{ 0 0 AND -> 0 }T
T{ 0 1 AND -> 0 }T
T{ 1 1 AND -> 1 }T
T{ 12 10 AND -> 8 }T
T{ -1 5 AND -> 5 }T
T{ 0 0 OR -> 0 }T
T{ 12 10 OR -> 14 }T
T{ 5 -1 OR -> -1 }T
T{ 0 0 XOR -> 0 }T
T{ 12 10 XOR -> 6 }T
T{ 5 5 XOR -> 0 }T
T{ 5 -1 XOR -> -6 }T

\ INVERT
T{ 0 INVERT -> -1 }T
T{ -1 INVERT -> 0 }T
T{ 5 INVERT -> -6 }T
T{ 5 INVERT INVERT -> 5 }T

T{ DEPTH -> 0 }T
." DONE"
