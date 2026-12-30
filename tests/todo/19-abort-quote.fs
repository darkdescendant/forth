\ Missing words 19: ABORT"
\ Run: cat tests/tester.fs tests/todo/19-abort-quote.fs | ./build/bin/forth
\ The printed message is checked by 19-abort-quote.in.

\ ABORT" ccc" ( flag -- )  compile-only. Non-zero flag: print ccc and ABORT.
\ Zero flag: drop it and carry on.
: AQ1 ( f -- n ) ABORT" should not print" 11 ;
T{ 0 AQ1 -> 11 }T

: AQ2 ( n -- n ) DUP 0< ABORT" negative" 2 * ;
T{ 4 AQ2 -> 8 }T
T{ 0 AQ2 -> 0 }T

\ Two in one word, one with an empty message
: AQ3 ( f1 f2 -- n ) ABORT" first" ABORT" " 33 ;
T{ 0 0 AQ3 -> 33 }T

\ The aborting path. ABORT empties the stack and skips the rest of the line,
\ so AFTER shows whether anything after ABORT" ran. (Prints "boom" a few times.)
VARIABLE AFTER
0 AFTER !
: AQ4 ( f -- ) ABORT" boom" 1 AFTER ! ;
5 6 -1 AQ4 2 AFTER !
T{ AFTER @ -> 0 }T

\ Any non-zero flag aborts, not just -1
7 AQ4 3 AFTER !
T{ AFTER @ -> 0 }T

\ Two words deep
: AQ5 ( -- ) 1 AQ4 4 AFTER ! ;
AQ5 5 AFTER !
T{ AFTER @ -> 0 }T

\ Everything still works afterwards
T{ 0 AQ4 AFTER @ -> 1 }T

T{ DEPTH -> 0 }T
." DONE"
