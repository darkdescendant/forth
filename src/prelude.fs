\ 1+ ( n -- n+1 )
: 1+ 1 + ;

\ 1- ( n -- n-1 )
: 1- 1 - ;

\ IF ( -- addr )
: IF ' 0BRANCH , HERE @ 0 , ; IMMEDIATE

\ THEN ( addr -- )
: THEN HERE @ OVER - SWAP ! ; IMMEDIATE

\ ELSE ( addr1 -- addr2 )
: ELSE ' BRANCH , HERE @ 0 , SWAP HERE @ OVER - SWAP ! ; IMMEDIATE

\ BEGIN ( -- addr )
: BEGIN HERE @ ; IMMEDIATE

\ UNTIL ( addr -- )
: UNTIL ' 0BRANCH , HERE @ - , ; IMMEDIATE

\ WHILE ( -- addr )
: WHILE ' 0BRANCH , HERE @ 0 , ; IMMEDIATE

\ REPEAT ( addr1 -- addr2 )
: REPEAT ' BRANCH , SWAP HERE @ - , DUP HERE @ SWAP - SWAP ! ; IMMEDIATE

\ CR ( -- )
: CR 10 EMIT ;

\ .SIGN ( n -- |n| )
: .SIGN DUP 0 < IF 45 EMIT -1 * THEN ;

\ SPLIT ( n -- -1 dk .. d1 )
: SPLIT -1 SWAP BEGIN BASE @ /MOD DUP 0= UNTIL DROP ;

\ . ( n -- )
: . .SIGN SPLIT BEGIN DUP -1 SWAP < WHILE DUP 9 SWAP < IF 7 + THEN 48 + EMIT REPEAT DROP SPACE ;

\ ( ( -- ) skip to the closing paren
: ( BEGIN
      >IN @ #TIB @ <
    WHILE
      >IN @ TIB + C@
      >IN @ 1+ >IN !
      41 = IF EXIT THEN
    REPEAT ; IMMEDIATE
