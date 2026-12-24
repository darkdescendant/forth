\ Missing words 8: NIP TUCK 2OVER R@
\ Run: cat tests/tester.fs tests/todo/08-nip-tuck-2over-rfetch.fs | ./build/bin/forth

\ NIP ( a b -- b )
T{ 1 2 NIP -> 2 }T
T{ 1 2 3 NIP -> 1 3 }T

\ TUCK ( a b -- b a b )
T{ 1 2 TUCK -> 2 1 2 }T
T{ 1 2 3 TUCK -> 1 3 2 3 }T

\ 2OVER ( a b c d -- a b c d a b )
T{ 1 2 3 4 2OVER -> 1 2 3 4 1 2 }T
T{ 1 2 3 4 5 2OVER -> 1 2 3 4 5 2 3 }T

\ R@ ( -- x ) ( R: x -- x )  copy the top of the return stack
: GR3 >R R@ R> ;
: GR4 >R >R R@ R> R> ;
T{ 5 GR3 -> 5 5 }T
T{ 1 2 GR4 -> 1 1 2 }T
T{ -1 GR3 -> -1 -1 }T

T{ DEPTH -> 0 }T
." DONE"
