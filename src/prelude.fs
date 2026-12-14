\ CR ( -- )
: CR 10 EMIT ;
: SPACE ' ' EMIT ;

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

\ Word to increment the HERE pointer
: HERE+ ( -- ) HERE DUP @ 1+ SWAP ! ;

\ Word to align a value to the current
\ memory address.
: ALIGNED ( addr -- addr') 7 + -8 AND ;

\ Failing EQUALS returns 0 (false), 0= then
\ sets -1 (true), which is the same as <>
: <> ( a b -- v ) = 0= ;

\ Handling strings
: GETC ( -- c)
  TIB >IN @ +       \ Find the cell for the current character
  C@ ;               \ Fetch that character

: PARSE" ( -- addr len )
  TIB >IN @ +           \ Get the next character location in tib
  BEGIN
    \ While IN < TIB Length and TIB[IN] != "
    >IN @ #TIB @ <          \ Check that IN is still in the bounds of TIB
    GETC 34 <>             \ Check that we are not pointing at a "
    AND
  WHILE
    >IN @ 1+ >IN !      \ Increment IN
  REPEAT
  DUP TIB >IN @ + SWAP -
  >IN @ 1+ >IN ! ;      \ Increment IN to one past the " (if found) or past TIBC Len

: (.") ( -- )
  R>
  DUP 8 + SWAP @
  2DUP TYPE
  +
  ALIGNED
  >R ;

: ." ( -- )
  STATE @ IF                  \ Are we Compiling?
    ' (.") ,                   \ Yes, so copy the string into memory.
    PARSE"                     \ Parse string out of current TIB
    DUP ,                      \ Write length into new WORD
    BEGIN DUP WHILE            \ Copy string characters into memory
      OVER C@ HERE @ C! HERE+
      SWAP 1+ SWAP
      1-
    REPEAT DROP DROP
    HERE @ ALIGNED HERE !     \ Update HERE to point to the aligne memory after the new WORD.
  ELSE
    PARSE" TYPE               \ Not compiling, then just print the string.
  THEN ; IMMEDIATE
