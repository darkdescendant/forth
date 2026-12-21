\ Missing words 5: J
\ Run: cat tests/tester.fs tests/todo/5-j.fs | ./build/bin/forth
\ J is the index of the loop around the innermost one.

: GJ1 3 1 DO 2 0 DO J LOOP LOOP ;
T{ GJ1 -> 1 1 2 2 }T
: GJ2 2 0 DO 2 0 DO I J LOOP LOOP ;
T{ GJ2 -> 0 0 1 0 0 1 1 1 }T
: GJ3 3 0 DO 3 0 DO I J * LOOP LOOP ;
T{ GJ3 -> 0 0 0 0 1 2 0 2 4 }T
\ After LEAVE in the inner loop, J still gives the outer index
: GJ4 3 0 DO 5 0 DO I 1 = IF LEAVE THEN J LOOP LOOP ;
T{ GJ4 -> 0 1 2 }T

T{ DEPTH -> 0 }T
." DONE"
