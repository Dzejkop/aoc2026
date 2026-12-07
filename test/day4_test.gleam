import days/day4
import gleam/list

pub fn shortest_pattern_test() {
  let cases = [
    #("??bg?v??", 4),
    #("o??v???y", 5),
    #("rgbrgbrgbr", 3),
    #("?rv", 2),
    #("??b?????", 1),
    #("????????", 1),
  ]

  cases
  |> list.each(fn(c) {
    let #(pat, exp) = c

    assert day4.shortest_pattern(pat) == exp
  })
}
