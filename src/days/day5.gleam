import gleam/bool
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub type Button {
  Add(Int)
  Mul(Int)
  Div(Int)
  Translate(Int, Int)
  Oct
  Del
}

pub fn all_possible_values_with_limit(digits: Int, btns: List(Button)) -> Int {
  assert digits > 0
  let limit = pow(10, digits) - 1

  explore_initial(btns, limit)
}

fn explore_initial(btns: List(Button), limit: Int) -> Int {
  // initial candidates are just the starting buttons + no press
  let candidates = btns |> list.map(fn(x) { [x] })
  let candidates = [[], ..candidates]

  // initial explored set - if we hit a value from here again, no need to explore it again
  let explored = candidates |> list.map(eval_buttons) |> set.from_list()

  let exploration = Exploration(btns:, limit:, candidates:, explored:)
  let exploration = explore(exploration)

  exploration.explored |> set.fold(0, int.add)
}

type Exploration {
  Exploration(
    btns: List(Button),
    limit: Int,
    candidates: List(List(Button)),
    explored: Set(Int),
  )
}

/// Explores out possible options from a given position
///
///
fn explore(e: Exploration) -> Exploration {
  case e.candidates {
    [] -> e

    [candidate, ..rest] -> {
      // for every button, we consider a new candidate based on this one + the new button
      // we then evaluate it - if the value is over limit, it is to be abandoned and NOT RECOREDED
      // otherwise we try & record it - if set already has this value, abandon it

      let #(new_candidates, new_explored) =
        e.btns
        |> list.fold(#(rest, e.explored), fn(acc, btn) {
          // TODO: Not efficient
          let new_candidate = list.append(candidate, [btn])

          let v = eval_buttons(new_candidate)

          // dropped & not recorded
          use <- bool.guard(v > e.limit, acc)
          // we've already explored this value
          use <- bool.guard(set.contains(e.explored, v), acc)

          let #(candidates, explored) = acc

          #([new_candidate, ..candidates], set.insert(explored, v))
        })

      explore(
        Exploration(..e, candidates: new_candidates, explored: new_explored),
      )
    }
  }
}

pub fn possible_values_sum(btns: List(Button), n: Int) -> Int {
  let combos = combos(btns, n)

  combos
  |> list.map(eval_buttons)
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

pub fn eval_buttons(btns: List(Button)) -> Int {
  list.fold(btns, 0, with: fn(state, btn) { eval_button(state, btn) })
}

pub fn eval_button(s: Int, btn: Button) -> Int {
  case btn {
    Add(n) -> s * 10 + n
    Mul(n) -> s * n
    Div(n) -> s / n
    Translate(a, b) -> translate(s, a, b)
    Oct -> oct(s)
    Del -> s / 10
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
