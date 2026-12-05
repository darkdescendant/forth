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
%include "macros.inc"
%include "platform.inc"

extern data_space
extern head_LATEST

section .bss
test_cell:      resq 1

section .data
tw_fetch:       db "@"
tw_dup:         db "DUP"
tw_drop:        db "DROP"
tw_unknown:     db "FLUBBER"
tw_nomatch:     db "DUX"
tn_good:        db "123"
tn_pos:         db "+45"
tn_neg:         db "-45"
tn_good_b16:    db "1234CAFE"
tn_neg_only:    db "-"
tn_plus_only:   db "+"
tn_bad:         db "FOO"
tn_some_bad:    db "123X"

BREAKLINE:      dq DOCOL
                dq NL
                dq LIT, 20
.loop:
                dq LIT, '-', EMIT
                dq LIT, 1, MINUS, DUP, ZBRANCH
                dq .exit - $
                dq BRANCH
                dq .loop - $
.exit:
                dq DROP, NL
                dq EXIT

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
                dq  BREAKLINE, BASE, FETCH, HEX_DOT, NL
                dq  LIT, 16, BASE, STORE
                dq  BREAKLINE, BASE, FETCH, HEX_DOT, NL
                dq  LIT, 10, BASE, STORE
                dq  BREAKLINE, STATE, FETCH, HEX_DOT, NL
                dq  BREAKLINE, HERE, FETCH, LIT, data_space, EQUALS, HEX_DOT, NL
                dq  BREAKLINE, LATEST, FETCH, LIT, head_LATEST, EQUALS, HEX_DOT, NL
                dq  EXIT

TEST_FIND:      dq  DOCOL
                dq  BREAKLINE, LIT, tw_fetch, LIT, 1, FIND, TO_CFA, LIT, FETCH, EQUALS, HEX_DOT, NL
                dq  BREAKLINE, LIT, tw_dup, LIT, 3, FIND, TO_CFA, LIT, DUP, EQUALS, HEX_DOT, NL
                dq  BREAKLINE, LIT, tw_drop, LIT, 4, FIND, TO_CFA, LIT, DROP, EQUALS, HEX_DOT, NL
                dq  BREAKLINE, LIT, tw_unknown, LIT, 7, FIND, LIT, 0, EQUALS, HEX_DOT, NL
                dq  BREAKLINE, LIT, tw_nomatch, LIT, 3, FIND, LIT, 0, EQUALS, HEX_DOT, NL
                dq  BREAKLINE, LIT, tw_nomatch, LIT, 0, FIND, LIT, 0, EQUALS, HEX_DOT, NL
                ; TODO: Hidden Word
                dq  EXIT

TEST_NUMBER:    dq  DOCOL
                dq  BREAKLINE
                dq  LIT, tn_good, LIT, 3, NUMBER
                dq  LIT, 0, EQUALS, HEX_DOT, NL
                dq  LIT, 123, EQUALS, HEX_DOT, NL
                dq  BREAKLINE
                dq  LIT, tn_pos, LIT, 3, NUMBER
                dq  LIT, 0, EQUALS, HEX_DOT, NL
                dq  LIT, 45, EQUALS, HEX_DOT, NL
                dq  BREAKLINE
                dq  LIT, tn_neg, LIT, 3, NUMBER
                dq  LIT, 0, EQUALS, HEX_DOT, NL
                dq  LIT, -45, EQUALS, HEX_DOT, NL
                dq  BREAKLINE
                dq  LIT, 16, BASE, STORE
                dq  LIT, tn_good_b16, LIT, 8, NUMBER
                dq  LIT, 0, EQUALS, HEX_DOT, NL
                dq  LIT, 0x1234CAFE, EQUALS, HEX_DOT, NL
                dq  LIT, 10, BASE, STORE
                dq  BREAKLINE
                dq  LIT, tn_neg_only, LIT, 1, NUMBER
                dq  LIT, 1, EQUALS, HEX_DOT, NL
                dq  DROP
                dq  BREAKLINE
                dq  LIT, tn_plus_only, LIT, 1, NUMBER
                dq  LIT, 1, EQUALS, HEX_DOT, NL
                dq  DROP
                dq  BREAKLINE
                dq  LIT, tn_bad, LIT, 3, NUMBER
                dq  LIT, 3, EQUALS, HEX_DOT, NL
                dq  DROP
                dq  BREAKLINE
                dq  LIT, tn_some_bad, LIT, 4, NUMBER
                dq  LIT, 1, EQUALS, HEX_DOT, NL
                dq  LIT, 123, EQUALS, HEX_DOT, NL
                dq  EXIT

TEST_DEPTH:     dq  DOCOL
                dq  DEPTH, LIT, 0, EQUALS, HEX_DOT, NL
                dq  LIT, 1, LIT, 2, DEPTH, LIT, 2, EQUALS, HEX_DOT, NL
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
                dq  TEST_FIND, NL
                dq  TEST_NUMBER, NL
                dq  TEST_DEPTH, NL
                dq  BREAKLINE
                dq  LIT, 33, LIT, tw_dup, LIT, 3, FIND, TO_CFA, EXECUTE, HEX_DOT, NL, HEX_DOT, NL
                ; every test must leave the stack as it found it
                dq  BREAKLINE
                dq  DEPTH, DUP, HEX_DOT, NL, LIT, 0, EQUALS, HEX_DOT, NL
                dq  EXIT
