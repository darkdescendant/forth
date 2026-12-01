; =============================================================================
; selftest.asm -- hand-threaded checks for the primitives.
;
; SELFTEST runs every TEST_* word; each prints its results with EMIT or
; HEX_DOT and leaves the stack as it found it. The output is compared with
; tests/*.expected by "make test" (regenerate with "make regen").
;
; Temporary: once the outer interpreter works (Phase 5), these checks become
; Forth source in tests/*.in and this file goes away.
; =============================================================================
%include "forth.inc"
%include "interpreter.inc"
%include "macros.inc"
%include "platform.inc"

extern data_space
extern head_LATEST

section .bss
test_cell:      resq 1

section .data

TEST_SWAP:      dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2'
                dq  SWAP
                dq  EMIT, NL, EMIT, NL
                dq  EXIT

TEST_ROT:       dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2', LIT, '3'
                dq  ROT
                dq  EMIT, NL, EMIT, NL, EMIT, NL
                dq  EXIT

TEST_DUP:       dq  DOCOL
                dq  NL
                dq  LIT, '1'
                dq  DUP
                dq  EMIT, NL, EMIT, NL
                dq  EXIT

TEST_OVER:      dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2'
                dq  OVER
                dq  EMIT, NL, EMIT, NL, EMIT, NL
                dq  EXIT

TEST_DROP:      dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2'
                dq  DROP
                dq  EMIT, NL
                dq  EXIT

TEST_RS:        dq  DOCOL
                dq  NL
                dq  LIT, '1', LIT, '2'
                dq  TO_R
                dq  EMIT, NL
                dq  LIT, '3'
                dq  R_FROM
                dq  EMIT, NL
                dq  EMIT, NL
                dq  EXIT

TEST_PLUS:      dq  DOCOL
                dq  LIT, 1, LIT, 2
                dq  PLUS
                dq  HEX_DOT, NL
                dq  EXIT

TEST_MINUS:     dq  DOCOL
                dq  LIT, 5, LIT, 3
                dq  MINUS
                dq  HEX_DOT, NL
                dq  EXIT

TEST_STAR:      dq  DOCOL
                dq  LIT, 5, LIT, 3
                dq  STAR
                dq  HEX_DOT, NL
                dq  EXIT

TEST_SLASHMOD:  dq  DOCOL
                dq  LIT, 19, LIT, 3
                dq  SLASH_MOD
                dq  HEX_DOT, NL
                dq  HEX_DOT, NL
                dq  LIT, -7
                dq  LIT, 2
                dq  SLASH_MOD
                dq  HEX_DOT, NL
                dq  HEX_DOT, NL
                dq  EXIT

TEST_AND:       dq  DOCOL
                dq  LIT, 0xFF
                dq  LIT, 0x03
                dq  AND
                dq  HEX_DOT, NL
                dq  EXIT

TEST_OR:        dq  DOCOL
                dq  LIT, 0x6
                dq  LIT, 0x3
                dq  OR
                dq  HEX_DOT, NL
                dq  EXIT

TEST_XOR:       dq  DOCOL
                dq  LIT, 0xFF
                dq  LIT, 0xAA
                dq  XOR
                dq  HEX_DOT, NL
                dq  EXIT

TEST_INVERT:    dq  DOCOL
                dq  LIT, 0xFFFFFFFFFFFFFFFF
                dq  INVERT
                dq  HEX_DOT, NL
                dq  LIT, 0
                dq  INVERT
                dq  HEX_DOT, NL
                dq  EXIT

TEST_EQUALS:    dq  DOCOL
                dq  LIT, 5
                dq  LIT, 5
                dq  EQUALS
                dq  HEX_DOT, NL
                dq  LIT, 5
                dq  LIT, 6
                dq  EQUALS
                dq  HEX_DOT, NL
                dq  EXIT

TEST_LESS:      dq  DOCOL
                dq  LIT, 5
                dq  LIT, 5
                dq  LESS
                dq  HEX_DOT, NL
                dq  LIT, 5
                dq  LIT, 3
                dq  LESS
                dq  HEX_DOT, NL
                dq  LIT, 3
                dq  LIT, 5
                dq  LESS
                dq  HEX_DOT, NL
                dq  LIT, -1
                dq  LIT, 1
                dq  LESS
                dq  HEX_DOT, NL
                dq  EXIT

TEST_0EQ:       dq  DOCOL
                dq  LIT, 5
                dq  LIT, 0
                dq  ZERO_EQUALS
                dq  HEX_DOT, NL
                dq  HEX_DOT, NL
                dq  LIT, 3
                dq  ZERO_EQUALS
                dq  HEX_DOT, NL
                dq  EXIT

TEST_FETCH:     dq  DOCOL
                dq  LIT, 0x1122334455667788, LIT, test_cell, STORE
                dq  LIT, test_cell, FETCH, HEX_DOT, NL
                dq  EXIT

TEST_CFETCH:    dq  DOCOL
                dq  LIT, 0xAB, LIT, test_cell, C_STORE
                dq  LIT, test_cell, C_FETCH, HEX_DOT, NL
                dq  LIT, test_cell, LIT, 1, PLUS, C_FETCH, HEX_DOT, NL
                dq  LIT, test_cell, FETCH, HEX_DOT, NL
                dq  EXIT

TEST_BRANCH:    dq  DOCOL
                dq  BRANCH
                dq  .b1 - $
                dq  LIT, 'X', EMIT
.b1:            dq  LIT, 'A', EMIT
                dq  LIT, 0, ZBRANCH
                dq  .b2 - $
                dq  LIT, 'X', EMIT
.b2:            dq  LIT, 'B', EMIT
                dq  LIT, -1, ZBRANCH
                dq  .b3 - $
                dq  LIT, 'C', EMIT
.b3:            dq  LIT, 'D', EMIT
                dq  EXIT

TEST_LOOP:      dq  DOCOL
                dq  LIT, 3
.loop:          dq  DUP, HEX_DOT, NL
                dq  LIT, 1, MINUS, DUP, ZERO_EQUALS
                dq  ZBRANCH
                dq  .loop - $
                dq  DROP
                dq  EXIT

TEST_CONST:     dq  DOCOL
                dq  CONST_F_IMMED, HEX_DOT, NL
                dq  CONST_F_HIDDEN, HEX_DOT, NL
                dq  CONST_F_LENMASK, HEX_DOT, NL
                dq  EXIT

TEST_VAR:       dq  DOCOL
                dq  BASE, FETCH, HEX_DOT, NL
                dq  LIT, 16, BASE, STORE
                dq  BASE, FETCH, HEX_DOT, NL
                dq  LIT, 10, BASE, STORE
                dq  BASE, FETCH, HEX_DOT, NL
                dq  STATE, FETCH, HEX_DOT, NL
                dq  HERE, FETCH, LIT, data_space, EQUALS, HEX_DOT, NL
                dq  LATEST, FETCH, LIT, head_LATEST, EQUALS, HEX_DOT, NL
                dq  EXIT

; Top two items on the stack are expected to being
; Length of string to PRINT
; Pointer to the buffer the string is in
; When done, both are off the stack
global PRINT
PRINT:
                dq  DOCOL
.loop:
                dq  DUP
                dq  ZBRANCH
                dq  .exit - $
                dq  SWAP
                dq  DUP, C_FETCH, EMIT
                dq  LIT, 1, PLUS
                dq  SWAP
                dq  LIT, 1, MINUS
                dq  BRANCH
                dq  .loop - $
.exit:
                dq  DROP, DROP
                dq  EXIT

TEST_WORD:      dq  DOCOL
.loop:
                dq  PROMPT
                dq  WORD_
                dq  DUP
                dq  ZBRANCH
                dq  .exit - $
                dq  DUP
                dq  HEX_DOT
                dq  LIT, ' ', EMIT
                dq  PRINT
                dq  BRANCH
                dq  .loop - $
.exit:
                dq  DROP, DROP
                dq  EXIT

global SELFTEST
SELFTEST:       dq  DOCOL
                dq  LIT, -1, HEX_DOT, NL
                dq  LIT, 0x1234CAFE, HEX_DOT, NL
                dq  TEST_SWAP
                dq  TEST_ROT
                dq  TEST_DUP
                dq  TEST_OVER
                dq  TEST_DROP
                dq  TEST_RS
                dq  TEST_PLUS, NL
                dq  TEST_MINUS, NL
                dq  TEST_STAR, NL
                dq  TEST_SLASHMOD, NL
                dq  TEST_AND, NL
                dq  TEST_OR, NL
                dq  TEST_XOR, NL
                dq  TEST_INVERT, NL
                dq  TEST_EQUALS, NL
                dq  TEST_LESS, NL
                dq  TEST_0EQ, NL
                dq  TEST_FETCH, NL
                dq  TEST_CFETCH, NL
                dq  TEST_BRANCH, NL
                dq  TEST_LOOP, NL
                dq  TEST_CONST, NL
                dq  TEST_VAR, NL
                ; dq  TEST_WORD, NL
                dq  EXIT
