import days/day3
import gleam/list

fn solve_part_one(s: String) -> Int {
  day3.parse(s) |> day3.num_squares()
}

fn solve_part_two(s: String) -> Int {
  day3.parse(s) |> day3.num_squares_part_two()
}

pub fn one_square_grids_test() {
  let grids = [
    "#...#
.....
.....
.....
#...#",
    ".#..#
.....
.....
.#..#
.....",
    ".....
.....
.##..
.##..
.....",

    "#.###
.##.#
##.##
.#.#.
.##.#",
  ]

  list.each(grids, fn(g) {
    assert solve_part_one(g) == 1
  })
}

pub fn two_square_grids_test() {
  let grids = [
    "#...#..
.......
..#...#
.......
#...#..
.......
..#...#",
  ]

  list.each(grids, fn(g) {
    assert solve_part_one(g) == 2
  })
}

pub fn full_grid_test() {
  let grids = [
    "#####
#####
#####
#####
#####",
  ]

  list.each(grids, fn(g) {
    assert solve_part_one(g) == 30
  })
}

pub fn possible_offsets_test() {
  let expected = [
    #(1, 2),
    #(2, 1),
    #(3, 0),
  ]
  assert day3.possible_offsets(3) == expected
}

pub fn part_two_example_test() {
  let grid =
    "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#"

  assert solve_part_two(grid) == 6
}

pub fn part_two_full_grid_test() {
  let full =
    "#######
#######
#######
#######
#######
#######
#######"

  assert solve_part_two(full) == 196
}
