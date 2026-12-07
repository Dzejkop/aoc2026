Ok, so we've got 6 kinds of state transitions:

```
[A]
[*A]
[/A]
[A->B]
[oct]
[bksp]
```

And given a set of buttons - the point is to figure out what kind of numbers are reachable with at most 3 pressed.

Example presented is set `[9] [*9] [/2] [1->9] [oct] [bksp]`

```
0: (no buttons pushed)
1: [9][oct][bksp]
2: [9][/2][/2]
4: [9][/2]
5: [9][oct][/2]
8: [9][*9][bksp]
9: [9]
11: [9][oct]
13: [9][oct][oct]
36: [9][/2][*9]
40: [9][*9][/2]
49: [9][9][/2]
81: [9][*9]
89: [9][*9][1->9]
99: [9][9]
119: [9][oct][9]
121: [9][*9][oct]
143: [9][9][oct]
729: [9][*9][*9]
819: [9][*9][9]
891: [9][9][*9]
999: [9][9][9]
```

Puzzle input has 9 buttons, the total number of button combinations is thus:

For 3 buttons: 9^3 = 729
For 2 buttons: 9^2 = 81
For 1 button: 9
And no buttons

That's not bad, should be easily brute-forcable
