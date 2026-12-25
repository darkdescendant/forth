\ Missing words 13: DOES> >BODY
\ Run: cat tests/tester.fs tests/todo/13-does.fs | ./build/bin/forth

\ >BODY ( xt -- addr )  the data field of a CREATEd word
CREATE BOD1
T{ ' BOD1 >BODY -> BOD1 }T
T{ ' BOD1 >BODY -> HERE @ }T

\ DOES> run on its own, right after CREATE, changes the newest word
: DOES1 DOES> @ 1 + ;
: DOES2 DOES> @ 2 + ;
CREATE CR1
T{ CR1 -> HERE @ }T
T{ 1 , -> }T
T{ CR1 @ -> 1 }T
T{ DOES1 -> }T
T{ CR1 -> 2 }T
T{ DOES2 -> }T
T{ CR1 -> 3 }T

\ the usual use: a defining word
: CONST2 CREATE , DOES> @ ;
5 CONST2 FIVE
7 CONST2 SEVEN
T{ FIVE -> 5 }T
T{ FIVE SEVEN + -> 12 }T

: ARRAY CREATE CELLS ALLOT DOES> SWAP CELLS + ;
3 ARRAY A3
T{ 10 0 A3 ! 30 2 A3 ! -> }T
T{ 0 A3 @ 2 A3 @ -> 10 30 }T
T{ 1 A3 0 A3 - -> 1 CELLS }T
T{ 0 A3 -> ' A3 >BODY }T

: COUNTER CREATE 0 , DOES> 1 OVER +! @ ;
COUNTER C1
COUNTER C2
T{ C1 C1 C1 -> 1 2 3 }T
T{ C2 -> 1 }T
T{ C1 -> 4 }T

\ a DOES> part with its own control flow
: CLAMP CREATE , DOES> @ 2DUP > IF SWAP THEN DROP ;
10 CLAMP CAP10
T{ 3 CAP10 -> 3 }T
T{ 42 CAP10 -> 10 }T

\ a second DOES> inside the DOES> part: the first run switches the word
: WEIRD: CREATE DOES> 1 + DOES> 2 + ;
WEIRD: W1
T{ ' W1 >BODY -> HERE @ }T
T{ W1 -> HERE @ 1 + }T
T{ W1 -> HERE @ 2 + }T

\ plain CREATE and VARIABLE still work
VARIABLE V13
T{ 9 V13 ! V13 @ -> 9 }T
CREATE CR13 4 , 5 ,
T{ CR13 @ CR13 CELL+ @ -> 4 5 }T

T{ DEPTH -> 0 }T
." DONE"
