import days/day5.{Add, Del, Div, Mul, Oct, Translate}
import gleam/list

pub fn parse_button_test() {
  let cases = [
    #("[123]", Add(123)),
    #("[12]", Add(12)),
    #("[*3]", Mul(3)),
    #("[/5]", Div(5)),
    #("[oct]", Oct),
    #("[bksp]", Del),
    #("[1->8]", Translate(1, 8)),
  ]

  list.each(cases, fn(c) {
    let #(src, exp) = c

    assert day5.parse_button(src) == Ok(exp)
  })
}

pub fn eval_button_test() {
  let cases = [
    #(0, Add(5), 5),
    #(5, Add(5), 55),
    #(0, Mul(11), 0),
    #(123, Mul(11), 1353),
    #(22, Div(2), 11),
    #(5, Div(5), 1),
    #(118, Div(7), 16),
    #(123, Oct, 173),
    #(173, Oct, 255),
    #(173, Del, 17),
    #(101, Translate(1, 8), 808),
  ]

  list.each(cases, fn(c) {
    let #(src, btn, exp) = c

    assert day5.eval_button(src, btn) == exp
  })
}

pub fn oct_test() {
  assert day5.oct(123) == 173
  assert day5.oct(173) == 255
}

pub fn translate_test() {
  assert day5.translate(101, 1, 8) == 808
}

pub fn combos_test() {
  assert day5.combos([1, 2, 3], 3)
    == [[1, 2], [1, 3], [2, 3], [1], [2], [3], []]
}
