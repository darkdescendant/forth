\ TESTER

VARIABLE #ACTUAL
CREATE ACTUAL 32 CELLS ALLOT

: CLEAR ( ... -- )
  BEGIN
    DEPTH
  WHILE
    DROP
  REPEAT
  ;

: FAIL ( addr len -- ) TYPE SOURCE TYPE CLEAR ;

: T{ ( -- ) ;
: }T ( ... -- )
  DEPTH #ACTUAL @ = IF
    #ACTUAL @ ?DUP IF
      0 DO
        I CELLS ACTUAL + @
        <> IF
          S" TEST FAILURE: " FAIL LEAVE
        THEN
      LOOP
    THEN
  ELSE
    S" TEST FAILURE: " FAIL
  THEN
  ;

: -> ( -- )
  DEPTH
  DUP
  #ACTUAL !
  ?DUP
  IF
    0
    DO
      I CELLS ACTUAL + !
    LOOP
  THEN
  ;
