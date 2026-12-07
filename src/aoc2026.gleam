import argv
import clip
import clip/opt
import days/day1
import days/day2
import days/day3
import gleam/int
import gleam/io
import gleam/result
import utils

type Day {
  Day1
  Day2
  Day3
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
    _ -> Error("Invalid day")
  }
}

pub fn main() -> Result(Nil, String) {
  use day <- result.try(command() |> clip.run(argv.load().arguments))
  case day {
    Day1 -> day1()
    Day2 -> day2()
    Day3 -> day3()
  }
}

fn day1() -> Result(Nil, String) {
  use input <- result.try(utils.try_load_input("inputs/day1.txt"))

  let part_one =
    input
    |> day1.parse()
    |> day1.solve(day1.LeastCommon)
    |> int.to_string()

  let part_two =
    input
    |> day1.parse()
    |> day1.solve(day1.MostCommon)
    |> int.to_string()

  io.println("Part one: " <> part_one)
  io.println("Part two: " <> part_two)

  Ok(Nil)
}

fn day2() -> Result(Nil, String) {
  use input <- result.try(utils.try_load_input("inputs/day2.txt"))

  let program = day2.parse_program(input)

  let part_one = day2.solve(program)
  let part_two = day2.solve(day2.rearrange(program))

  io.println("Part one: " <> int.to_string(part_one))
  io.println("Part two: " <> int.to_string(part_two))

  Ok(Nil)
}

fn day3() -> Result(Nil, String) {
  use input <- result.try(utils.try_load_input("inputs/day3.txt"))

  let grid = day3.parse(input)

  let part_one = day3.num_squares(grid)
  let part_two = day3.num_squares_part_two(grid)

  io.println("Part one: " <> int.to_string(part_one))
  io.println("Part two: " <> int.to_string(part_two))

  Ok(Nil)
}
