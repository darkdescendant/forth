\ Missing words 12: CELL+ CHAR+ CHARS 2! 2@ COUNT
\ Run: cat tests/tester.fs tests/todo/12-cells-count.fs | ./build/bin/forth

\ CELL+ ( addr -- addr+cell )  CHAR+ ( addr -- addr+1 )  CHARS ( n -- n )
T{ 0 CELL+ -> 1 CELLS }T
T{ 100 CELL+ -> 108 }T
T{ 0 CHAR+ -> 1 }T
T{ 100 CHAR+ -> 101 }T
T{ 0 CHARS -> 0 }T
T{ 5 CHARS -> 5 }T

\ 2! ( x1 x2 addr -- )  x2 goes at addr, x1 at addr CELL+
\ 2@ ( addr -- x1 x2 )  the reverse of 2!
CREATE 2V 2 CELLS ALLOT
T{ 1 2 2V 2! -> }T
T{ 2V 2@ -> 1 2 }T
T{ 2V @ -> 2 }T
T{ 2V 1 CELLS + @ -> 1 }T
T{ -1 7 2V 2! 2V 2@ -> -1 7 }T

\ COUNT ( c-addr -- addr len )  a counted string: length byte, then chars
CREATE CS 3 C, CHAR a C, CHAR b C, CHAR c C,
T{ CS COUNT -> CS 1+ 3 }T
T{ CS COUNT DROP C@ -> CHAR a }T
T{ CS COUNT + 1- C@ -> CHAR c }T

T{ DEPTH -> 0 }T
." DONE"
