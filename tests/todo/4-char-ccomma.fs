\ Missing words 4: CHAR [CHAR] C,
\ Run: cat tests/tester.fs tests/todo/4-char-ccomma.fs | ./build/bin/forth

\ CHAR ( "name" -- c ) the first character of the next word
T{ CHAR A -> 65 }T
T{ CHAR z -> 122 }T
T{ CHAR 0 -> 48 }T
T{ CHAR ABC -> 65 }T

\ [CHAR] ( "name" -- ) compiles the character as a literal
: GCH1 [CHAR] X ;
T{ GCH1 -> 88 }T
: GCH2 [CHAR] a [CHAR] b ;
T{ GCH2 -> 97 98 }T
: GCH3 [CHAR] Q 1+ ;
T{ GCH3 -> 82 }T

\ C, ( c -- ) stores one byte at HERE and moves HERE on by 1
T{ HERE @ 65 C, HERE @ SWAP - -> 1 }T
T{ HERE @ 66 C, C@ -> 66 }T
T{ HERE @ 1 C, 2 C, DUP C@ SWAP 1+ C@ -> 1 2 }T
T{ HERE @ 258 C, C@ -> 2 }T
\ Put HERE back on a cell boundary before anything else is compiled
HERE @ ALIGNED HERE !

T{ DEPTH -> 0 }T
." DONE"
