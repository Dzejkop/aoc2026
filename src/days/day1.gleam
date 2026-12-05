import gleam/dict
import gleam/function
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string

pub fn parse(s: String) -> List(Int) {
  string.split(s, "\n") |> list.filter_map(int.parse)
}

pub type Variant {
  MostCommon
  LeastCommon
}

pub fn solve(items: List(Int), var: Variant) -> Int {
  list.group(items, function.identity)
  |> dict.map_values(fn(_k, v) { list.length(v) })
  |> dict.to_list()
  |> list.sort(fn(a, b) {
    let #(_, count_a) = a
    let #(_, count_b) = b

    let c = int.compare(count_a, count_b)

    case var {
      MostCommon -> c |> order.negate()
      LeastCommon -> c
    }
  })
  |> list.take(3)
  |> list.map(fn(v) { v.0 })
  |> list.fold(1, int.multiply)
}

const example_input =
  "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76"

pub fn example() {
  let input = parse(example_input)

  let answer = solve(input, LeastCommon)

  io.println(answer |> int.to_string())
}
