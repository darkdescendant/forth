\ Missing words 7: ?DO
\ Run: cat tests/tester.fs tests/todo/7-qdo.fs | ./build/bin/forth
\ ?DO is DO, except that it skips the loop when limit = start.

: GQ1 ?DO I LOOP ;
T{ 3 0 GQ1 -> 0 1 2 }T
T{ 0 0 GQ1 -> }T
T{ 5 5 GQ1 -> }T
T{ -1 -1 GQ1 -> }T

\ Sum 0 + 1 + ... + (n-1)
: GQ2 0 SWAP 0 ?DO I + LOOP ;
T{ 5 GQ2 -> 10 }T
T{ 0 GQ2 -> 0 }T

\ Code after the loop still runs when the loop is skipped
: GQ3 0 0 ?DO 1 LOOP 99 ;
T{ GQ3 -> 99 }T

\ Nested ?DO loops
: GQ4 2 0 ?DO 3 0 ?DO I LOOP LOOP ;
T{ GQ4 -> 0 1 2 0 1 2 }T

\ LEAVE works inside ?DO
: GQ5 10 0 ?DO I DUP 2 = IF LEAVE THEN LOOP ;
T{ GQ5 -> 0 1 2 }T

\ ?DO with +LOOP
: GQ6 ?DO I 2 +LOOP ;
T{ 4 0 GQ6 -> 0 2 }T
T{ 0 0 GQ6 -> }T

T{ DEPTH -> 0 }T
." DONE"
