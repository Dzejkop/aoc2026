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
