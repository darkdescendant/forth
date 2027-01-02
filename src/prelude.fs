\ CR ( -- )
: CR 10 EMIT ;
: SPACE 32 EMIT ;

\ 1+ ( n -- n+1 )
: 1+ 1 + ;

\ 1- ( n -- n-1 )
: 1- 1 - ;

\ ( "name" -- )
: CREATE WORD HEADER DOVAR , 0 , ;

\ ( n "name" -- )
: CONSTANT  WORD HEADER DOCONST , , ;

: >R ?COMPILE ['] [>R] , ; IMMEDIATE
: R> ?COMPILE ['] [R>] , ; IMMEDIATE
: R@ ?COMPILE ['] [R@] , ; IMMEDIATE

\ IF ( -- addr )
: IF ?COMPILE ['] 0BRANCH , HERE @ 0 , ; IMMEDIATE

\ THEN ( addr -- )
: THEN ?COMPILE HERE @ OVER - SWAP ! ; IMMEDIATE

\ ELSE ( addr1 -- addr2 )
: ELSE ?COMPILE ['] BRANCH , HERE @ 0 , SWAP HERE @ OVER - SWAP ! ; IMMEDIATE

\ BEGIN ( -- addr )
: BEGIN ?COMPILE HERE @ ; IMMEDIATE

\ UNTIL ( addr -- )
: UNTIL ?COMPILE ['] 0BRANCH , HERE @ - , ; IMMEDIATE

\ WHILE ( -- addr )
: WHILE ?COMPILE ['] 0BRANCH , HERE @ 0 , ; IMMEDIATE

\ REPEAT ( addr1 -- addr2 )
: REPEAT ?COMPILE ['] BRANCH , SWAP HERE @ - , DUP HERE @ SWAP - SWAP ! ; IMMEDIATE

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

: STRING ( "text" --  )
  PARSE"                     \ Parse string out of current TIB
  DUP ,                      \ Write length into new WORD
  BEGIN DUP WHILE            \ Copy string characters into memory
    OVER C@ HERE @ C! HERE+
    SWAP 1+ SWAP
    1-
  REPEAT DROP DROP
  HERE @ ALIGNED HERE ! ;     \ Update HERE to point to the aligne memory after the new WORD.

: ." ( -- )
  STATE @ IF
    ['] (.") ,                   \ Yes, so copy the string into memory.
    STRING
  ELSE
    PARSE" TYPE               \ Not compiling, then just print the string.
  THEN ; IMMEDIATE

: (S") ( -- addr len )
  R>
  DUP 8 + SWAP @
  2DUP
  + ALIGNED >R
  ;

: S" ( -- )
  STATE @ IF                  \ Are we Compiling?
    ['] (S") ,                \ Yes, so copy the string into memory.
    STRING
  ELSE
    PARSE"                    \ Not compiling, then just print the string.
  THEN ; IMMEDIATE

: ID ( header -- header )
  DUP 8 + C@ F_HIDDEN AND 0=
  IF
    DUP
    9 +
    OVER 8 + C@ F_LENMASK AND
    TYPE SPACE
  THEN
  ;

\ Dump the current dictionary of defined words.
: WORDS ( -- )
  LATEST @
  BEGIN
  DUP
  WHILE
    ID @
  REPEAT
  DROP CR ;

: +! ( n addr -- ) DUP @ ROT + SWAP ! ;
: -! ( n addr -- ) DUP @ ROT - SWAP ! ;

: CELLS ( n -- n*8 ) 8 * ;
: ALLOT ( n -- ) HERE +! ;
: VARIABLE ( "name" -- ) CREATE 0 , ;

: NEGATE ( n -- -n) 0 SWAP - ;
: ?DUP ( x -- 0 | x x ) DUP IF DUP THEN ;

: DO ( --  addr ) ?COMPILE ['] (DO) , 0 ,  HERE @ ; IMMEDIATE
: ?DO ( --  addr ) ?COMPILE ['] (?DO) , 0 ,  HERE @ ; IMMEDIATE
: LOOP ( addr -- ) ?COMPILE ['] (LOOP) , DUP HERE @ - , 1 CELLS - HERE @ OVER - SWAP ! ; IMMEDIATE
: +LOOP ( addr -- ) ?COMPILE ['] (+LOOP) , DUP HERE @ - , 1 CELLS - HERE @ OVER - SWAP ! ; IMMEDIATE

: > ( a b -- flag ) SWAP < ;

: HEX ( -- ) 16 BASE ! ;
: DECIMAL ( -- ) 10 BASE ! ;
: RECURSE ( -- ) ?COMPILE LATEST @ >CFA , ; IMMEDIATE

: SOURCE ( -- addr len ) TIB #TIB @ ;

: 2DROP ( a b -- ) DROP DROP ;
: 2SWAP ( a b c d -- c d a b ) ROT >R ROT R> ;

: ABS ( a -- a|-a) DUP 0 < IF NEGATE THEN ;
: MIN  ( a b -- min ) 2DUP > IF SWAP THEN DROP ;
: MAX  ( a b -- max ) 2DUP < IF SWAP THEN DROP ;

: / ( a b -- quotient ) /MOD SWAP DROP ;
: MOD ( a b -- remainder ) /MOD DROP ;

: CHAR ( "name" -- char ) WORD DROP C@ ;
: [CHAR] ( "name" -- ) ?COMPILE CHAR ['] LIT , , ; IMMEDIATE
: C, ( c -- ) HERE @ C! HERE+ ;

: NIP ( a b -- b ) SWAP DROP ;
: TUCK ( a b -- b a b ) DUP ROT ROT ;
: 2OVER ( a b c d -- a b c d a b )  >R >R 2DUP R> R> 2SWAP ;

VARIABLE #S
: .S ( ... - ...)
  0 #S !
  BEGIN DEPTH WHILE DUP . CR 1 #S +! >R REPEAT
  BEGIN #S @ WHILE 1 #S -! R> REPEAT
  ;

: 0> ( n -- flag ) 0 > IF -1 ELSE 0 THEN ;
: 0<> ( n -- flag ) 0= IF 0 ELSE -1 THEN ;

: */ ( n1 n2 n3 -- quot ) */MOD NIP ;

: CELL+ ( addr -- addr + 8 ) 1 CELLS + ;
: CHAR+ ( addr -- addr + 1 )  1 + ;
: CHARS ( n -- n ) ;
: 2! ( x1 x2 addr -- ) DUP >R ! R> CELL+ ! ;
: 2@ ( addr -- x1 x2 ) DUP @ SWAP CELL+ @ SWAP ;
: COUNT ( c-addr -- addr len ) DUP C@ SWAP CHAR+ SWAP ;

: (DOES>) ( -- ) DODOES LATEST @ >CFA ! R> LATEST @ >CFA 8 + ! ;
: DOES> ( -- ) ?COMPILE ['] (DOES>) , ; IMMEDIATE

: CONST CREATE , DOES> @ ;

: POSTPONE ( -- )
  ?COMPILE
  WORD DUP IF
    2DUP FIND DUP IF
      >R DROP DROP R>
      DUP 8 + C@ F_IMMED AND IF
        >CFA ,
      ELSE
        ['] LIT , >CFA , ['] , ,
      THEN
    ELSE DROP ERROR_PROMPT TYPE 63 EMIT ABORT
    THEN
  ELSE DROP DROP ERROR_PROMPT S" INCOMPLETE" TYPE 63 EMIT ABORT
  THEN
  ; IMMEDIATE

: CLEAR ( ... -- ) BEGIN DEPTH WHILE DROP REPEAT ;


: -ROT ( a b c -- c a b ) ROT ROT ;

VARIABLE #T1
VARIABLE #T2

: ROLL ( u x0 x1 x2 ... xu ... xu+1 -- xu x0 x1 x2 ... xu+1 ... )
  DUP #T1 !
  #T2 !
  BEGIN #T2 @ WHILE >R 1 #T2 -! REPEAT
  #T2 ! \ Re-using #T2
  BEGIN #T1 @ WHILE R> 1 #T1 -! REPEAT
  #T2 @
  ;

-1 CONST TRUE
0 CONST FALSE
32 CONST BL

: SPACES ( n -- ) BEGIN DUP 0> WHILE SPACE 1- REPEAT DROP ;

VARIABLE #L
VARIABLE #H

: WITHIN ( n lo hi -- flag)
  #H ! #L !
  #H @ #L @ - #H !
  #L @ - #L !
  #L @ #H @ U<
  ;

: FILL ( addr u char -- )
  -ROT
  0 ?DO
    2DUP I + C!
  LOOP
  2DROP
  ;

: ERASE ( addr u -- ) 0 FILL ;

: CMOVE ( src dst u -- )
  0 ?DO
    2DUP I +
    SWAP I +
    C@ SWAP C!
  LOOP
  2DROP
  ;

: CMOVE> ( src dst u -- )
  ?DUP IF
    1- 0 SWAP DO
      2DUP I +
      SWAP I +
      C@ SWAP C!
    -1 +LOOP
  THEN
  2DROP
  ;

: MOVE ( src dst u -- )
  >R 2DUP U<
  IF R> CMOVE>
  ELSE R> CMOVE
  THEN
  ;

: 2>R ( a b -- )   ( R: -- a b )    ?COMPILE POSTPONE SWAP POSTPONE [>R] POSTPONE [>R] ; IMMEDIATE
: 2R> (  -- a b )  ( R: a b --  )   ?COMPILE POSTPONE [R>] POSTPONE [R>] POSTPONE SWAP ; IMMEDIATE
: 2R@ (  -- a b )  ( R: a b -- a b )
  ?COMPILE
  POSTPONE [R>] POSTPONE [R>]
  POSTPONE 2DUP
  POSTPONE [>R] POSTPONE [>R]
  POSTPONE SWAP
  ; IMMEDIATE

: ABORT" ( flag -- ) ?COMPILE POSTPONE IF POSTPONE S" POSTPONE TYPE POSTPONE ABORT POSTPONE THEN ; IMMEDIATE

: CASE ( )
  ?COMPILE
  0 \ Set THEN return loop marker
  ; IMMEDIATE

: OF ( )
  ?COMPILE
  POSTPONE OVER POSTPONE = POSTPONE IF POSTPONE DROP
  ; IMMEDIATE

: ENDOF ( )
  ?COMPILE
  POSTPONE ELSE
  ; IMMEDIATE

: ENDCASE ( )
  ?COMPILE
  POSTPONE DROP
  BEGIN
  DUP
  WHILE
    POSTPONE THEN
  REPEAT
  DROP
  ; IMMEDIATE


VARIABLE #XT
: >HEAD ( xt -- header | 0 )
  #XT !
  LATEST @
  BEGIN
  DUP
  WHILE
    DUP >CFA #XT @ = IF EXIT THEN
    @
  REPEAT
  DROP 0 ;

\ Variables used for SEE implementation only.
VARIABLE #SEE
VARIABLE #CELL

\ Helper functions for SEE. They use the abve global VARIABLEs
\ and should not be used outside of SEE>
: CELL> #CELL @ @ ;
: CINC #CELL @ CELL+ #CELL ! ;

\ Print out a compiled word to see what the implementation
\ actually looks like.
: SEE ( xt -- )
  #CELL ! CINC
  1 #SEE !
  BEGIN
    #SEE @
  WHILE
    #CELL @ @
    DUP ['] EXIT = IF S" EXIT" TYPE 0 #SEE ! ELSE
      DUP ['] LIT = IF S" LIT " TYPE CINC CELL> . ELSE
      DUP ['] BRANCH = IF S" BRANCH " TYPE CINC CELL> . ELSE
      DUP ['] 0BRANCH = IF S" 0BRANCH " TYPE CINC CELL> . ELSE
        >HEAD DUP IF ID THEN
      THEN THEN THEN
    THEN
    DROP
    CINC
  REPEAT
  ;

\ USPLIT ( u -- -1 dk .. d1 )
: USPLIT -1 SWAP BEGIN 0 BASE @ UM/MOD DUP 0= UNTIL DROP ;

\ ( u -- )
: U. USPLIT BEGIN DUP -1 SWAP < WHILE DUP 9 SWAP < IF 7 + THEN 48 + EMIT REPEAT DROP SPACE ;

