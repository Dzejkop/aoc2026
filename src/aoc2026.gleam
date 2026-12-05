import days/day1
import gleam/int
import gleam/io
import utils

pub fn main() -> Nil {
  utils.load_input("inputs/day1.txt")
  |> day1.parse()
  |> day1.solve(day1.LeastCommon)
  |> int.to_string()
  |> io.println()
}
