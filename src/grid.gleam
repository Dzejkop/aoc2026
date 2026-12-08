import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub opaque type Grid(a) {
  Grid(inner: Dict(#(Int, Int), a), width: Int, height: Int)
}

pub fn new() -> Grid(a) {
  Grid(inner: dict.new(), width: 0, height: 0)
}

pub fn from_graphemes(s: String) -> Grid(String) {
  let inner = string.split(s, "\n") |> list.map(string.to_graphemes)

  let grid =
    inner
    |> list.index_fold(new(), fn(grid, l, row) {
      l
      |> list.index_fold(grid, fn(grid, item, col) { set(grid, row, col, item) })
    })

  grid
}

pub fn map(grid: Grid(a), with with: fn(a, Int, Int) -> b) -> Grid(b) {
  let Grid(inner, ..) = grid

  let inner =
    dict.map_values(inner, fn(k, v) {
      let #(r, c) = k

      with(v, r, c)
    })

  Grid(..grid, inner:)
}

pub fn set(grid: Grid(a), row: Int, col: Int, value: a) -> Grid(a) {
  let inner = dict.insert(grid.inner, #(row, col), value)
  let width = int.max(grid.width, col + 1)
  let height = int.max(grid.height, row + 1)

  Grid(inner:, width:, height:)
}

pub fn at(grid: Grid(a), row: Int, col: Int) -> Result(a, Nil) {
  let Grid(inner, ..) = grid

  dict.get(inner, #(row, col))
}

/// Returns the width & height of a given grid
pub fn dims(grid: Grid(a)) -> #(Int, Int) {
  #(grid.width, grid.height)
}
