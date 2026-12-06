import grid

pub fn parse_graphemes_test() {
  let grid_input =
    "#...#
.....
...#.
#...#"

  let expected_list = [
    ["#", ".", ".", ".", "#"],
    [".", ".", ".", ".", "."],
    [".", ".", ".", "#", "."],
    ["#", ".", ".", ".", "#"],
  ]

  let grid = grid.from_graphemes(grid_input)
  let list = grid |> grid.to_double_nested_list()

  assert list == expected_list

  assert grid.dims(grid) == #(5, 4)
}
