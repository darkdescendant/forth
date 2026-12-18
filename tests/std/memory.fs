\ Core tests, group 4: memory and defining words
\ Run: cat tests/tester.fs tests/std/memory.fs | ./build/bin/forth

\ VARIABLE @ !
VARIABLE GV1
T{ 123 GV1 ! -> }T
T{ GV1 @ -> 123 }T
T{ -1 GV1 ! GV1 @ -> -1 }T
VARIABLE GV2
T{ 5 GV2 ! GV1 @ GV2 @ -> -1 5 }T
T{ GV1 GV2 = -> 0 }T
\ Not required by the standard, but this VARIABLE starts at 0
VARIABLE GV3
T{ GV3 @ -> 0 }T

\ +!
T{ 0 GV1 ! 1 GV1 +! GV1 @ -> 1 }T
T{ -1 GV1 +! GV1 @ -> 0 }T
T{ 10 GV1 +! 10 GV1 +! GV1 @ -> 20 }T

\ CONSTANT
123 CONSTANT GC1
-1 CONSTANT GC2
T{ GC1 -> 123 }T
T{ GC2 -> -1 }T
T{ GC1 GC2 + -> 122 }T
: GC3 GC1 1+ ;
T{ GC3 -> 124 }T

\ C@ C!: one byte, unsigned, cells are little-endian
VARIABLE GB
T{ 0 GB ! 65 GB C! GB C@ -> 65 }T
T{ GB @ -> 65 }T
T{ 255 GB C! GB C@ -> 255 }T
T{ 256 GB C! GB C@ -> 0 }T
T{ -1 GB ! GB C@ -> 255 }T
T{ 0 GB ! 1 GB 1 + C! GB @ -> 256 }T
T{ -1 GB ! 0 GB C! GB @ -> -256 }T

\ CELLS
T{ 0 CELLS -> 0 }T
T{ 1 CELLS -> 8 }T
T{ 3 CELLS -> 24 }T

\ HERE , ALLOT
T{ HERE @ 5 , HERE @ SWAP - -> 8 }T
T{ HERE @ 7 , @ -> 7 }T
T{ HERE @ 3 CELLS ALLOT HERE @ SWAP - -> 24 }T
T{ HERE @ 0 ALLOT HERE @ = -> -1 }T

\ ALIGNED
T{ 0 ALIGNED -> 0 }T
T{ 1 ALIGNED -> 8 }T
T{ 7 ALIGNED -> 8 }T
T{ 8 ALIGNED -> 8 }T
T{ 9 ALIGNED -> 16 }T

\ CREATE: the new word pushes the address of its data space
CREATE GCR1
T{ GCR1 HERE @ = -> -1 }T
CREATE GCR2 1 , 2 , 3 ,
T{ GCR2 @ GCR2 1 CELLS + @ GCR2 2 CELLS + @ -> 1 2 3 }T
CREATE GCR3 4 CELLS ALLOT
T{ 9 GCR3 3 CELLS + ! GCR3 3 CELLS + @ -> 9 }T
T{ GCR2 @ -> 1 }T

\ : and ;
: GN1 ;
T{ GN1 -> }T
: GN2 1 2 ;
T{ GN2 -> 1 2 }T
: GN3 GN2 + ;
T{ GN3 -> 3 }T

\ A new definition hides the old one, but words that already use
\ the old one keep it
: GN4 1 ;
: GN5 GN4 ;
: GN4 2 ;
T{ GN4 -> 2 }T
T{ GN5 -> 1 }T

\ [ ] LITERAL
: GLI1 [ 3 4 + ] LITERAL ;
T{ GLI1 -> 7 }T
: GLI2 [ GC1 ] LITERAL 1+ ;
T{ GLI2 -> 124 }T

\ STATE is 0 while interpreting, including between [ and ]
T{ STATE @ -> 0 }T
: GS1 [ STATE @ ] LITERAL ;
T{ GS1 -> 0 }T
: GS2 STATE @ ;
T{ GS2 -> 0 }T

\ IMMEDIATE: the word runs while the next definition is compiled
: GIM1 123 ; IMMEDIATE
T{ GIM1 -> 123 }T
T{ : GIM2 GIM1 ; -> 123 }T
T{ GIM2 -> }T

\ BASE HEX DECIMAL
T{ BASE @ -> 10 }T
T{ HEX BASE @ DECIMAL -> 16 }T
T{ HEX 10 DECIMAL -> 16 }T
T{ HEX FF DECIMAL -> 255 }T

T{ DEPTH -> 0 }T
." DONE"
