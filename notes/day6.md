# Part One

Examples gives a list like

```
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
```

and says that creates

```
4--9--2
|  |  |
1--6--5
|  |  |
3--8--7
```

by virtue of connections - the ask is to figure out which number is "exactly in the middle" - which is kinda confusing tbh.

For one - no specific definition of the middle is provided and must be inferred.

We also know that connections are always orthagonal and that lights form a square grid.

But how do we determine the middle? Let's start going through the e example, and figure it out.

So we've ot 7-8 we can then create a temporary grid `7-8`. In terms of data strucgure, I think we can use a dictionary. `6-9,8` changes our grid to:

```
      8
      |
9--6--7
```

I was thinking for a moment, we wanna pick the node with most connections - but in all honesty every node will have at most 4 connections.

Ok, I think I know - the idea is to construct a graph. And then figure out node that is equidistant from corner nodes.

How about this - we construct the graph. We can somewhat easily figure out the corners - they are the only nodes with only 2 connections.

Now I was thinking of some clever - find the middle of outer wall, then from there move to middle. But that won't work. I think we just need to 4x Dijkstra this.

So essentially - we take the 4 courners, we construct a distance map out of each corner. And find a node that is equidistant to all corners.

Yeah, that works.

# Part Two

Ok, so now we have to convert the graph into an array/map by placing 3 nodes at concrete coordinates.

Take the example again

```
4--9--2
|  |  |
1--6--5
|  |  |
3--8--7
```

nodes 1, 2, 3 are respecitevy at:

1. 11,20
2. 10,22
3. 12,20

Right, so it's a triangulation thing - I think this carries over from our distance maps. Except we'll have to calculate distance maps for nodes 1,2 and 3 but that's easy.

If we want to find the coordinates of node 7 knowing coords of nodes 1, 2 and 3 and their distance maps we can ask - what is the distance from each? Which is:

Distance to node 7 from each node:

1. 3
2. 2
3. 2

The coordinate system is additive and goes right & down

```
+--->
|
|
v
```

Ok, so:

let node 7 coords be q
let node 1,2,3 coords be x, y, z
and distances to node 7 from each: dx, dy, dz
we need to come up with some vectors: a, b, c such that:

```
q = x + a * dx
q = y + b * dy
q = z + c * dz
```

So we've got x, y, z & dx, dy, dz which are known

And I can also easily get e.g. (x - y) as vectors.

What if it's 3 triangles?

Like consider the paths:

x -> y -> q
y -> z -> q
z -> x -> q

these form 3 triangles with a shared vertex

in fact with 2 shared vertices, but only in pairs

Ok, hold up - what if we walk?

So we know these 3 points. And we also know which nodes are corners.

Corners are kinda good, because the vectors between them are straight. We just don't know on what axis.

Ok, get this - I pick a corner and I start going from it to visit every other corner. I walk the outside.

On the way I record how the distance to each of the points changes along the way. What does it give me?

There will be nodes on the path at which the distance change flips - i.e. it starts decreasing or starts increasing for a specific points.

Those points are are on the same line as the node in the path. And in a way - we've described one of their coordinates in terms of the corner given vectors.

So I'll end up with something like (where A, B and C are known points):

A = O + 3a + 5b
B = O + 1a + 2b
C = O + 6a + 7b

and I'll also know the searched point

Q = O + 5a + 3b

from that it's simple math:

a(3 + 1 + 6) = Ax + Bx + Cx

etc.

Actually now that I think about it - how do I know that a maps to x and not y? Does it not matter?

It does matter - but I think it's fine, let's consider the equations to solve - we'll split A, B, C into their actual x, y components.

Actually, first let's do pairwise substraction

A - B = 2a + 3b
A - C = -3a - 2b

and now we can split into x, y

Ax - Bx = 2a_x + 3b_x
Ax - Cx = -3a_x - 2b_x

note, that both A, B and C are known - so the expression on the left side is a constant and we have 2 unknown vars a_x and b_x. We will also have a similar set of equations for y coordinates.

And we can easily solve this with a matrix.
