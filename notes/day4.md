Ok, so - we have a string like `??bg?v??` and we need to find the shortest possible pattern
that can generate it - where ? are wildcards.

the clear observation - if text is all ? then that pattern length is 1, and it's any character

There seems to be something about shifting and trimming here, for example

`?rv` shortest pattern is `vr`

`??bg?v??` if we trim it we get `bg?v`, which seems to be the only relevant constraint
and in fact the shortest pattern is 4

Ok so for a start - I think we can be sure, that we can trim the outer wildcards, and only focus on the inner pattern
And tbh. we don'y need to worry about outer shifting, we only need to know the length
and the inner pattern can be reproduced by shifting it to match the outer wildcards

So now what if we have large gaps in the middle?
Like `o??v???y`

My gut is telling me module arithmetic, prime numbers, etc.
Not sure how yet

Well, let's think about positions, in the pattern above:

1. `o` has to be at position 0
2. `v` has to be at position 3
3. `y` has to be at position 7

All in total legnth of 8.

Is this some fucking Chinese Remainder Theorem bullshit?

A (possible) solution to this one is `ovyvo` where we see that:

1. o is at both 0 and 4
2. v is at both 1 and 3
3. y is at 2

Ok, importantly the pattern is actually of form `ovyv?`, right?
This generates `o?yv?o?yv?` - which contains `o?yv?o?y?` - which matches our pattern

Ok, I think I got it - if we determine the prime factors of the number that marks the position of each non illegible character in the pattern
The LENGTH of the pattern is thus... no that doesn't work.

But what if we go to 1-indexed math.

1. `o` has to be at position 1 -> 1
2. `v` has to be at position 4 -> 1, 2, 4
3. `y` has to be at position 8 -> 1, 2, 4, 8

Do we just pick the largest common denominator excluding 1? But then why is this pattern length 5?

Let's take a nother pattern just for testing, let's revisit `bg?v`

So:

1. b is at 1 -> 1
2. g is at 2 -> 1, 2
3. v is at 4 -> 1, 2, 4

...

Wait a second...

`o??v???y` -> shit right -> `yo??v???` -> trim right -> `yo??v`
nope...

Ok, how about this

We start with the original string as a pattern:
`o??v???y` and then for each character we try and find an unocuppied slot in the pattern (a wildcard)

and we do this in reverse, so we consider `y` which is at position 8 (1 indexed math).
The possible slots are divisors of the position so 1, 2, 4, 8. Position 2 is unocuppied, so we populate:
`oy?v???y` - and remove from end...

WAIT

The POSITION IN PATTERN has to be the original position MODULUS the legnth of the pattern!

So if original position is 7, 7 % 5 -> 2, which gives us a position that works. INTERESTING!

Ok, so for a character at position 7, possible candidate positions are: 7 % 1 = 0, 7 % 2 = 1, 7 % 3 = 1, 7 % 4 = 3, 7 % 5 = 2, 7 % 6 = 1, 7 % 7 = 0 and 7 % 8 = 7

Which in form pattern_length:pos is:
1:0, 2:1, 3:1, 4:3, 5:2, 6:1, 7:0, 8:7

Okm nwo for character o:
1:0, 2:0, 3:0, 4:0, 5:0, 6:0, 7:0, 8:0

And for v at pos 3:
1:0, 2:1, 3:0, 4:1, 5:2, 6:3, 7:3, 8:3

Let's consider them in aggregate per pattern length:

1. {0, 0, 0}
2. {1, 0, 1}
3. {1, 0, 0}
4. {3, 0, 1}
5. {2, 0, 2}
6. {1, 0, 3}
7. {0, 0, 3}
8. {7, 0, 3}

Note that the pattern of length 4 is the first one that has non repeating candidate positions! Ok, I thin this is it - the solution to the problem is thus:

1. Trim outer wildcards, since any resulting inner pattern can be shifted into "submission"
2. Iterate from pattern legnth 1 to total string length:
3. Find the first entry where none of the candidate modulus positions clash

ovy?

ovy?ovy?ovy?
o??v???y

uuuuuh, that doesn't work... and pattern should be of length 5 - maybe 1-indexed math would work:

o at pos 1:
1:1, 2:1, 3:1, 4:1, 5:1, 6:1, 7:1, 8:1

v at pos 4:
1:0, 2:0, 3:1, 4:0, 5:4, 6:4, 7:4, 8:4

y at pos 8:
1:0, 2:0, 3:2, 4:0, 5:3, 6:2, 7:1, 8:0

Which gives:

1. {1, 0, 0}
2. {1, 0, 0}
3. {1, 1, 2}
4. {1, 0, 0}
5. {1, 4, 3}
6. {1, 4, 2}
7. {1, 4, 1}
8. {1, 4, 0}

Ok, what about repeating characters?
Consider string `rgbrg` - the shortest pattern here is `rgb`

What would our math give us?
We have:

1. r at 1 and 4
2. g at 2 and 5
3. b at 3

r at 1:
1:1, 2:1, 3:1, 4:1, 5:1

r at 4:
1:0, 2:0, 3:1, 4:0, 5:4

g at 2:
1:0, 2:0, 3:2, 4:2, 5:2

g at 5:
1:0, 2:1, 3:2, 4:1, 5:0

b at 3:
1:0, 2:1, 3:0, 4:3, 5:3

So:

1. {1, 0, 0, 0, 0}
2. {1, 0, 0, 1, 1}
3. {1, 1, 2, 2, 0}
4. {1, 0, 2, 1, 3}
5. {1, 4, 2, 0, 3}

Ok, so the clear observation here is to note that clashing CAN HAPPEN on the same character and our solution still works.

So I think per pattern we will create an array of empty cells: [. . . . .]
And for every length we fill it with characters, e.g. [r o . . .]
And if we clash with the same character? That works. Otherwise no
