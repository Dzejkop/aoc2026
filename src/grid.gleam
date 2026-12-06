import gleam/list
import gleam/result
import gleam/string

pub type Grid(a) {
  Grid(List(List(a)))
}

pub fn from_graphemes(s: String) -> Grid(String) {
  let inner = string.split(s, "\n") |> list.map(string.to_graphemes)

  Grid(inner)
}

pub fn to_double_nested_list(g: Grid(a)) -> List(List(a)) {
  let Grid(inner) = g

  inner
}

pub fn map(grid: Grid(a), with with: fn(a, Int, Int) -> b) -> Grid(b) {
  let Grid(inner) = grid

  Grid(
    inner
    |> list.index_map(fn(row, r) {
      list.index_map(row, fn(v, c) { with(v, r, c) })
    }),
  )
}

pub fn at(grid: Grid(a), row: Int, col: Int) -> Result(a, Nil) {
  let Grid(inner) = grid

  use row <- result.try(list_at(inner, row))
  list_at(row, col)
}

/// Returns the width & height of a given grid
pub fn dims(grid: Grid(a)) -> #(Int, Int) {
  let Grid(inner) = grid

  let height = list.length(inner)
  let width = list.first(inner) |> result.map(list.length) |> result.unwrap(0)

  #(width, height)
}

fn list_at(list: List(a), i: Int) -> Result(a, Nil) {
  case list {
    [x, ..] if i == 0 -> Ok(x)
    [_, ..rest] -> list_at(rest, i - 1)
    [] -> Error(Nil)
  }
}
