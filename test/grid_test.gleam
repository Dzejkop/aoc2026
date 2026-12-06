import grid

pub fn parse_graphemes_test() {
  let grid_input =
    "#...#
.....
.....
...#.
#...#"

  let expected_list = [
    ["#", ".", ".", ".", "#"],
    [".", ".", ".", ".", "."],
    [".", ".", ".", ".", "."],
    [".", ".", ".", "#", "."],
    ["#", ".", ".", ".", "#"],
  ]

  let list = grid.from_graphemes(grid_input) |> grid.to_double_nested_list()

  assert list == expected_list
}
