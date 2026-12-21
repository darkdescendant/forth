\ Missing words 3: / MOD
\ Run: cat tests/tester.fs tests/todo/3-slash-mod.fs | ./build/bin/forth
\ Same rounding as /MOD: the quotient rounds towards zero and the
\ remainder takes the sign of the dividend.

\ / ( n1 n2 -- quotient )
T{ 0 1 / -> 0 }T
T{ 1 1 / -> 1 }T
T{ 6 3 / -> 2 }T
T{ 7 2 / -> 3 }T
T{ -7 2 / -> -3 }T
T{ 7 -2 / -> -3 }T
T{ -7 -2 / -> 3 }T

\ MOD ( n1 n2 -- remainder )
T{ 0 5 MOD -> 0 }T
T{ 6 3 MOD -> 0 }T
T{ 7 2 MOD -> 1 }T
T{ -7 2 MOD -> -1 }T
T{ 7 -2 MOD -> 1 }T
T{ -7 -2 MOD -> -1 }T

\ They agree with each other: (n1 / n2) * n2 + (n1 MOD n2) = n1
T{ 7 3 / 3 * 7 3 MOD + -> 7 }T
T{ -7 3 / 3 * -7 3 MOD + -> -7 }T

T{ DEPTH -> 0 }T
." DONE"
