import gleam/int
import gleam/list
import gleam/order
import gleam/string

pub fn parse_program(s: String) -> List(Int) {
  string.to_graphemes(s)
  |> list.filter_map(fn(c) {
    case c {
      "r" -> Ok(0)
      "o" -> Ok(1)
      "y" -> Ok(2)
      "g" -> Ok(3)
      "b" -> Ok(4)
      "v" -> Ok(5)
      _ -> Error(Nil)
    }
  })
}

/// red orange yellow green blue violet
///
/// roygbv
///
/// 012345
///
/// a program is thus obbvo - or 14454
///
/// encoding as integers is somewhat nice, because then we can deduct the current position
///
/// e.g. starting position is always 0. Say our program is 14451, first instruction is 1, meaning we have to go one forward to hit 1
///
/// our new position is 1, our next instruction is 4 - we need to move 4 - 1 = 3 to hit position 4
/// our position is 4 and instruction 4 - it's a special case where we need to go 6 to get to the same color
/// our position is 4 (we moved to the next one) and instruction 5 - we move forward 1
/// our position is 5 and instruction 4 - so now we need to move such that (5 + n) % 6 = 4
/// in this case n is 5. I think we can generalize this:
///
/// let current be c and instruction be i
/// then distance to travel is:
///
/// if c == i: 6
/// if c < i: i - c
/// if c > i: 6 - c - i
pub fn solve(items: List(Int)) {
  let #(_, total) =
    list.fold(items, #(0, 0), fn(state, i) {
      let #(c, t) = state

      case int.compare(c, i) {
        order.Lt -> #(i, t + i - c)
        order.Eq -> #(c, t + 6)
        order.Gt -> #(i, t + 6 - { c - i })
      }
    })

  total
}

/// Rearranges a program for maximum distance
///
/// the thing to note is that a program like "rybryb" should be rearranged into "rrbbyy"
///
/// the trick here seems to be sorting, we can sort a programs entires, but it's slightly tricky
/// same items have to be grouped together, but apart from that there needs to be strict ordering in reverse
/// except `r` always has to be first, since that is always the starting color
///
/// so the ordering always prefers e.g. v over b
pub fn rearrange(program: List(Int)) -> List(Int) {
  list.sort(program, fn(a, b) {
    case int.compare(a, b) {
      order.Eq -> order.Eq
      // overrides so that 0 is always greater
      _ if a == 0 -> order.Lt
      _ if b == 0 -> order.Gt
      // otherwise nothing
      otherwise -> order.negate(otherwise)
    }
  })
}
