import gleam/bool
import gleam/int
import gleam/list
import gleam/result
import grid.{type Grid}

pub type Cell {
  Tree
  Ground
}

pub fn parse(s: String) -> Grid(Cell) {
  grid.from_graphemes(s)
  |> grid.map(fn(v, _, _) {
    case v {
      "#" -> Tree
      "." -> Ground
      _ -> panic as "unknown cell type"
    }
  })
}

pub fn num_squares(grid: Grid(Cell)) -> Int {
  let #(w, h) = grid.dims(grid)

  // we're loking for squares so we pick the smaller dim
  let s = int.min(w, h)

  // check squares for each dim, so e.g. 1 size squares, 2 size squares, etc.
  int.range(1, s, 0, fn(acc, s) { acc + num_squares_dim(grid, s) })
}

/// Finds the number of squares of given size in the grid
pub fn num_squares_dim(grid: Grid(Cell), s: Int) -> Int {
  let #(w, h) = grid.dims(grid)
  let ms = int.min(w, h)

  int.range(0, ms, 0, fn(acc, r) {
    acc + int.range(0, ms, 0, fn(acc, c) { acc + check_square(grid, r, c, s) })
  })
}

fn check_square(grid: Grid(Cell), r: Int, c: Int, s: Int) -> Int {
  result.unwrap(try_check_square(grid, r, c, s), 0)
}

fn try_check_square(
  grid: Grid(Cell),
  r: Int,
  c: Int,
  s: Int,
) -> Result(Int, Nil) {
  use x <- result.try(grid.at(grid, r, c))
  use <- bool.guard(x != Tree, Error(Nil))
  use y <- result.try(grid.at(grid, r + s, c))
  use <- bool.guard(y != Tree, Error(Nil))
  use z <- result.try(grid.at(grid, r + s, c + s))
  use <- bool.guard(z != Tree, Error(Nil))
  use w <- result.try(grid.at(grid, r, c + s))
  use <- bool.guard(w != Tree, Error(Nil))

  case x == Tree && x == y && y == z && z == w {
    True -> Ok(1)
    False -> Ok(0)
  }
}

pub fn num_squares_part_two(grid: Grid(Cell)) -> Int {
  let #(w, h) = grid.dims(grid)

  // we're loking for squares so we pick the smaller dim
  let s = int.min(w, h)

  // check squares for each dim, so e.g. 1 size squares, 2 size squares, etc.
  int.range(1, s, 0, fn(acc, s) { acc + num_squares_dim_part_two(grid, s) })
}

/// Finds the number of squares of given size in the grid
pub fn num_squares_dim_part_two(grid: Grid(Cell), s: Int) -> Int {
  let #(w, h) = grid.dims(grid)
  let ms = int.min(w, h)

  int.range(0, ms, 0, fn(acc, r) {
    acc
    + int.range(0, ms, 0, fn(acc, c) {
      acc + check_square_with_rotations(grid, r, c, s)
    })
  })
}

/// The key thing to notice & understand here is that rotations on the grid are more like permutations
/// For every check position and size on the board we must simply check all permutations of "walks"
/// a "walk" can e.g. be (2, 3), etc. 
/// What makes this work though is the fact that a walk must always sum to at most grid width, or more precisely the remaining width from starting position.
///
/// For example - if we're checking position (0, 0) and s = 3 then possible walks are: (3, 0), (2, 1), (1, 2), (0, 3)
///
///
fn check_square_with_rotations(
  grid: Grid(Cell),
  r: Int,
  c: Int,
  s: Int,
) -> Int {
  possible_offsets(s)
  |> list.filter_map(fn(offset) {
    try_check_square_with_offset(grid, r, c, offset)
  })
  |> list.fold(0, int.add)
}

pub fn possible_offsets(s: Int) -> List(#(Int, Int)) {
  int.range(0, s, [], fn(acc, x) { [#(s - x, x), ..acc] })
}

fn try_check_square_with_offset(
  grid: Grid(Cell),
  r: Int,
  c: Int,
  offset: #(Int, Int),
) {
  let #(ox, oy) = offset

  use x <- result.try(grid.at(grid, r, c))
  use <- bool.guard(x != Tree, Error(Nil))
  use y <- result.try(grid.at(grid, r + ox, c + oy))
  use <- bool.guard(y != Tree, Error(Nil))
  use z <- result.try(grid.at(grid, r + ox - oy, c + oy + ox))
  use <- bool.guard(z != Tree, Error(Nil))
  use w <- result.try(grid.at(grid, r - oy, c + ox))
  use <- bool.guard(w != Tree, Error(Nil))

  case x == Tree && x == y && y == z && z == w {
    True -> Ok(1)
    False -> Ok(0)
  }
}
