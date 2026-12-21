\ Missing words 1: 2DROP 2SWAP
\ Run: cat tests/tester.fs tests/todo/1-2drop-2swap.fs | ./build/bin/forth

\ 2DROP ( a b -- )
T{ 1 2 2DROP -> }T
T{ 1 2 3 2DROP -> 1 }T

\ 2SWAP ( a b c d -- c d a b )
T{ 1 2 3 4 2SWAP -> 3 4 1 2 }T
T{ 1 2 3 4 5 2SWAP -> 1 4 5 2 3 }T
T{ 1 2 3 4 2SWAP 2SWAP -> 1 2 3 4 }T

T{ DEPTH -> 0 }T
." DONE"
