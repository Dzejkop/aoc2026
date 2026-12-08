import gleam/bool
import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string

pub type Button {
  Add(Int)
  Mul(Int)
  Div(Int)
  Translate(Int, Int)
  Oct
  Del
}

pub type Machine {
  Machine(digits: Int)
}

pub fn possible_values_sum(m: Machine, btns: List(Button), n: Int) -> Int {
  let combos = combos(btns, n)

  combos
  |> list.map(eval_buttons(m, _))
  |> set.from_list()
  |> set.fold(0, int.add)
}

/// Returns a list of combinations possible from set of items
pub fn combos(items: List(a), n: Int) -> List(List(a)) {
  int.range(1, n + 1, [], fn(acc, n) {
    list.append(combinations(items, n), acc)
  })
}

pub fn combinations(items: List(a), n: Int) -> List(List(a)) {
  use <- bool.lazy_guard(n == 1, fn() { items |> list.map(fn(x) { [x] }) })

  list.flat_map(items, fn(item) {
    combinations(items, n - 1) |> list.map(fn(lst) { [item, ..lst] })
  })
}

pub fn parse_buttons(s: String) -> Result(List(Button), Nil) {
  s |> string.trim() |> string.split(" ") |> list.try_map(parse_button)
}

pub fn parse_button(s: String) -> Result(Button, Nil) {
  let inner = s |> string.remove_prefix("[") |> string.remove_suffix("]")

  case inner {
    "oct" -> Ok(Oct)
    "bksp" -> Ok(Del)

    "*" <> n -> {
      use n <- result.try(int.parse(n))

      Ok(Mul(n))
    }

    "/" <> n -> {
      use n <- result.try(int.parse(n))

      Ok(Div(n))
    }

    other -> {
      case string.split(other, "->") {
        [a, b] -> {
          use a <- result.try(int.parse(a))
          use b <- result.try(int.parse(b))

          Ok(Translate(a, b))
        }
        [n] -> {
          use n <- result.try(int.parse(n))

          Ok(Add(n))
        }

        _ -> Error(Nil)
      }
    }
  }
}

pub fn eval_buttons(m: Machine, btns: List(Button)) -> Int {
  list.fold(btns, 0, with: fn(state, btn) { eval_button(m, state, btn) })
}

pub fn eval_button(m: Machine, s: Int, btn: Button) -> Int {
  let new_val = case btn {
    Add(n) -> s * 10 + n
    Mul(n) -> s * n
    Div(n) -> s / n
    Translate(a, b) -> translate(s, a, b)
    Oct -> oct(s)
    Del -> s / 10
  }

  use <- bool.guard(m.digits < 0, new_val)

  let max_v = pow(10, m.digits) - 1
  case new_val > max_v {
    True -> s
    False -> new_val
  }
}

pub fn pow(a: Int, n: Int) -> Int {
  case n {
    0 -> 1
    _ -> a * pow(a, n - 1)
  }
}

pub fn oct(n: Int) -> Int {
  use <- bool.guard(n == 0, 0)
  let r = n % 8
  let n = n / 8

  r + oct(n) * 10
}

// NOTE: We assume here that a & b are both single digits
// It makes this function much simpler
pub fn translate(s: Int, a: Int, b: Int) -> Int {
  use <- bool.guard(s == a, b)
  translate_inner(s, a, b)
}

fn translate_inner(s: Int, a: Int, b: Int) -> Int {
  use <- bool.guard(s == 0, 0)

  assert a < 10
  assert b < 10

  let r = s % 10
  let n = s / 10

  case r == a {
    True -> b + translate_inner(n, a, b) * 10
    False -> r + translate_inner(n, a, b) * 10
  }
}
