\ Missing words 17: FILL ERASE MOVE
\ Run: cat tests/tester.fs tests/todo/17-fill-move.fs | ./build/bin/forth
\ (Optional helpers, not tested: CMOVE copies low to high, CMOVE> high to low.)

CREATE BUF 16 ALLOT
CREATE BUF2 16 ALLOT
: B@ ( i -- c ) BUF + C@ ;
: SEQ ( -- ) 16 0 DO I 1+ BUF I + C! LOOP ;   \ BUF = 1 2 3 ... 16

\ FILL ( addr u char -- )  store char in u bytes starting at addr
T{ BUF 16 0 FILL -> }T
T{ 0 B@ 15 B@ -> 0 0 }T
T{ BUF 4 65 FILL -> }T
T{ 0 B@ 3 B@ 4 B@ -> 65 65 0 }T        \ exactly 4 bytes
T{ BUF 2 + 3 7 FILL -> }T
T{ 1 B@ 2 B@ 4 B@ 5 B@ -> 65 7 7 0 }T
T{ BUF 0 99 FILL -> }T                 \ u = 0 does nothing
T{ 0 B@ -> 65 }T

\ ERASE ( addr u -- )  FILL with 0
T{ SEQ BUF 4 ERASE -> }T
T{ 0 B@ 3 B@ 4 B@ -> 0 0 5 }T
T{ BUF 0 ERASE 4 B@ -> 5 }T

\ MOVE ( src dst u -- )  copy u bytes from src to dst
T{ SEQ BUF2 16 ERASE -> }T
T{ BUF BUF2 5 MOVE -> }T
T{ BUF2 C@ BUF2 4 + C@ BUF2 5 + C@ -> 1 5 0 }T
T{ 0 B@ 4 B@ -> 1 5 }T                 \ the source is unchanged

\ Zero length and the same address both leave memory alone
T{ SEQ BUF BUF 4 + 0 MOVE -> }T
T{ 4 B@ -> 5 }T
T{ BUF BUF 16 MOVE -> }T
T{ 0 B@ 15 B@ -> 1 16 }T

\ Overlap, dst after src: copy must not read bytes it already overwrote
T{ SEQ BUF BUF 2 + 6 MOVE -> }T
T{ 0 B@ 1 B@ 2 B@ 3 B@ 4 B@ 5 B@ 6 B@ 7 B@ 8 B@ -> 1 2 1 2 3 4 5 6 9 }T

\ Overlap, dst before src
T{ SEQ BUF 2 + BUF 6 MOVE -> }T
T{ 0 B@ 1 B@ 2 B@ 3 B@ 4 B@ 5 B@ 6 B@ 7 B@ 8 B@ -> 3 4 5 6 7 8 7 8 9 }T

\ Overlap by one byte, both ways
T{ SEQ BUF BUF 1+ 15 MOVE -> }T
T{ 0 B@ 1 B@ 2 B@ 15 B@ -> 1 1 2 15 }T
T{ SEQ BUF 1+ BUF 15 MOVE -> }T
T{ 0 B@ 1 B@ 14 B@ 15 B@ -> 2 3 16 16 }T

\ MOVE works on cells too (u is in bytes)
CREATE C1 1 , 2 , 3 ,
CREATE C2 0 , 0 , 0 ,
T{ C1 C2 3 CELLS MOVE -> }T
T{ C2 @ C2 CELL+ @ C2 2 CELLS + @ -> 1 2 3 }T

T{ DEPTH -> 0 }T
." DONE"
