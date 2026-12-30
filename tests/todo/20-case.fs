\ Missing words 20: CASE OF ENDOF ENDCASE
\ Run: cat tests/tester.fs tests/todo/20-case.fs | ./build/bin/forth

\ CASE ( x -- x )  OF ( x y -- x | ) runs its body when x = y, dropping x
\ ENDOF jumps to ENDCASE.  ENDCASE ( x -- ) drops the selector.
\ Code between the last ENDOF and ENDCASE is the default; it sees x on top.
: CS1 ( n -- m )
  CASE
    1 OF 111 ENDOF
    2 OF 222 ENDOF
    3 OF 333 ENDOF
    >R 999 R>
  ENDCASE ;
T{ 1 CS1 -> 111 }T
T{ 2 CS1 -> 222 }T
T{ 3 CS1 -> 333 }T
T{ 4 CS1 -> 999 }T
T{ 0 CS1 -> 999 }T

\ No default: ENDCASE still drops the selector
: CS2 CASE 1 OF 10 ENDOF 2 OF 20 ENDOF ENDCASE ;
T{ 1 CS2 -> 10 }T
T{ 2 CS2 -> 20 }T
T{ 5 CS2 -> }T

\ No OFs at all
: CS3 CASE ENDCASE ;
T{ 7 CS3 -> }T

\ OF values can be computed
: CS4 CASE 1 1 + OF 2 ENDOF 3 2 * OF 6 ENDOF 0 SWAP ENDCASE ;
T{ 2 CS4 -> 2 }T
T{ 6 CS4 -> 6 }T
T{ 4 CS4 -> 0 }T

\ Only the first match runs
: CS5 CASE 1 OF 10 ENDOF 1 OF 20 ENDOF ENDCASE ;
T{ 1 CS5 -> 10 }T

\ OF bodies can hold several words, and IF
: CS6 ( n f -- m )
  SWAP CASE
    1 OF DROP 2 3 + ENDOF
    2 OF IF 7 ELSE 8 THEN ENDOF
    NIP 0 SWAP
  ENDCASE ;
T{ 1 0 CS6 -> 5 }T
T{ 2 -1 CS6 -> 7 }T
T{ 2 0 CS6 -> 8 }T
T{ 9 -1 CS6 -> 0 }T

\ Nested CASE
: CS7 ( a b -- n )
  SWAP CASE
    1 OF CASE 1 OF 11 ENDOF 2 OF 12 ENDOF 0 SWAP ENDCASE ENDOF
    2 OF CASE 1 OF 21 ENDOF 2 OF 22 ENDOF 0 SWAP ENDCASE ENDOF
    >R DROP 0 R>
  ENDCASE ;
T{ 1 1 CS7 -> 11 }T
T{ 1 2 CS7 -> 12 }T
T{ 2 1 CS7 -> 21 }T
T{ 2 2 CS7 -> 22 }T
T{ 1 3 CS7 -> 0 }T
T{ 3 1 CS7 -> 0 }T

\ Inside a DO loop: 1 + 10 + 100 + 10
: CS8 ( -- n ) 0 4 0 DO I CASE 0 OF 1 ENDOF 2 OF 100 ENDOF 10 SWAP ENDCASE + LOOP ;
T{ CS8 -> 121 }T

T{ DEPTH -> 0 }T
." DONE"
