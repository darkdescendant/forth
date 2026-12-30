\ Missing words 18: 2>R 2R> 2R@   (compile-only, like >R)
\ Run: cat tests/tester.fs tests/todo/18-two-r.fs | ./build/bin/forth

\ 2>R ( x1 x2 -- ) ( R: -- x1 x2 )   2R> ( -- x1 x2 ) ( R: x1 x2 -- )
: T1 1 2 2>R 2R> ;
T{ T1 -> 1 2 }T
: T2 1 2 2>R 3 2R> ;
T{ T2 -> 3 1 2 }T

\ x2 ends up on top of the return stack: the same as SWAP >R >R
: T3 1 2 2>R R> R> ;
T{ T3 -> 2 1 }T
: T4 1 >R 2 >R 2R> ;
T{ T4 -> 1 2 }T

\ 2R@ ( -- x1 x2 ) ( R: x1 x2 -- x1 x2 )  copy, leave the return stack alone
: T5 1 2 2>R 2R@ 2R> ;
T{ T5 -> 1 2 1 2 }T
: T6 5 6 2>R 2R@ + 2R> ;
T{ T6 -> 11 5 6 }T

\ Nesting: last in, first out
: T7 1 2 2>R 3 4 2>R 2R> 2R> ;
T{ T7 -> 3 4 1 2 }T

\ Saving a pair across other work
: KEEP2 ( a b -- a+b a b ) 2DUP 2>R + 2R> ;
T{ 3 4 KEEP2 -> 7 3 4 }T

\ Across IF / ELSE
: T8 ( f -- n x1 x2 ) 1 2 2>R IF 2R@ + ELSE 0 THEN 2R> ;
T{ -1 T8 -> 3 1 2 }T
T{  0 T8 -> 0 1 2 }T

T{ DEPTH -> 0 }T
." DONE"
