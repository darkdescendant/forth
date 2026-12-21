\ Missing words 6: +LOOP
\ Run: cat tests/tester.fs tests/todo/6-plusloop.fs | ./build/bin/forth
\ +LOOP ( n -- ) adds n to the index. The loop ends when the index
\ crosses the line between limit-1 and limit, in either direction.
\ So with a positive step the limit itself is never reached, and with
\ a negative step the limit is the last index used.

: GP1 DO I 2 +LOOP ;
T{ 10 0 GP1 -> 0 2 4 6 8 }T
T{ 9 0 GP1 -> 0 2 4 6 8 }T
T{ 3 0 GP1 -> 0 2 }T
T{ 1 0 GP1 -> 0 }T

\ A step of 1 works like LOOP
: GP2 DO I 1 +LOOP ;
T{ 4 1 GP2 -> 1 2 3 }T

\ Negative steps count down
: GP3 DO I -1 +LOOP ;
T{ 1 4 GP3 -> 4 3 2 1 }T
T{ -1 2 GP3 -> 2 1 0 -1 }T
T{ 0 0 GP3 -> 0 }T
: GP4 DO I -3 +LOOP ;
T{ 0 10 GP4 -> 10 7 4 1 }T

\ LEAVE works inside +LOOP
: GP5 20 0 DO I DUP 6 = IF LEAVE THEN 3 +LOOP ;
T{ GP5 -> 0 3 6 }T

T{ DEPTH -> 0 }T
." DONE"
