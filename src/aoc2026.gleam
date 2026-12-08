import argv
import clip
import clip/opt
import days/day1
import days/day2
import days/day3
import days/day4
import days/day5
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import utils

type Day {
  Day1
  Day2
  Day3
  Day4
  Day5
}

fn command() -> clip.Command(Day) {
  clip.command({
    use day <- clip.parameter

    day
  })
  |> clip.opt(opt.new("day") |> opt.help("Day") |> opt.try_map(parse_day))
}

fn parse_day(s: String) -> Result(Day, String) {
  case s {
    "1" -> Ok(Day1)
    "2" -> Ok(Day2)
    "3" -> Ok(Day3)
    "4" -> Ok(Day4)
    "5" -> Ok(Day5)
    _ -> Error("Invalid day")
  }
}

pub fn main() -> Result(Nil, String) {
  use day <- result.try(command() |> clip.run(argv.load().arguments))
  case day {
    Day1 -> day1()
    Day2 -> day2()
    Day3 -> day3()
    Day4 -> day4()
    Day5 -> day5()
  }
}

fn day1() -> Result(Nil, String) {
  use input <- result.try(utils.try_load_input("inputs/day1.txt"))

  let part_one =
    input
    |> day1.parse()
    |> day1.solve(day1.LeastCommon)
    |> int.to_string()
  io.println("Part one: " <> part_one)

  let part_two =
    input
    |> day1.parse()
    |> day1.solve(day1.MostCommon)
    |> int.to_string()
  io.println("Part two: " <> part_two)

  Ok(Nil)
}

fn day2() -> Result(Nil, String) {
  use input <- result.try(utils.try_load_input("inputs/day2.txt"))

  let program = day2.parse_program(input)

  let part_one = day2.solve(program)
  io.println("Part one: " <> int.to_string(part_one))

  let part_two = day2.solve(day2.rearrange(program))
  io.println("Part two: " <> int.to_string(part_two))

  Ok(Nil)
}

fn day3() -> Result(Nil, String) {
  use input <- result.try(utils.try_load_input("inputs/day3.txt"))

  let grid = day3.parse(input)

  let part_one = day3.num_squares(grid)
  io.println("Part one: " <> int.to_string(part_one))

  let part_two = day3.num_squares_part_two(grid)
  io.println("Part two: " <> int.to_string(part_two))

  Ok(Nil)
}

fn day4() -> Result(Nil, String) {
  use input <- result.try(utils.try_load_input("inputs/day4.txt"))
  let lines =
    string.split(input, "\n")
    |> list.filter(fn(s) { !string.is_empty(s) })

  let part_one =
    lines
    |> list.map(day4.shortest_pattern)
    |> list.fold(0, int.add)

  io.println("Part one: " <> int.to_string(part_one))

  let part_two = lines |> string.concat() |> day4.shortest_pattern()
  io.println("Part two: " <> int.to_string(part_two))

  Ok(Nil)
}

fn day5() -> Result(Nil, String) {
  use input <- result.try(utils.try_load_input("inputs/day5.txt"))

  use btns <- result.try(
    day5.parse_buttons(input) |> result.replace_error("Invalid buttons"),
  )

  let part_one = day5.possible_values_sum(btns, 3)
  io.println("Part one: " <> int.to_string(part_one))

  let part_two = day5.all_possible_values_with_limit(4, btns)
  io.println("Part two: " <> int.to_string(part_two))

  Ok(Nil)
}
