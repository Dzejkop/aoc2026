import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list.{type ContinueOrStop, Continue, Stop}
import gleam/option.{type Option, None, Some}
import gleam/string

pub fn shortest_pattern(s: String) -> Int {
  let s = trim_wildcards(s)
  let pat = string.split(s, "")

  let l = list.length(pat)
  use <- bool.guard(l == 0, 1)

  shortest_pattern_loop(pat, 1, l)
}

fn shortest_pattern_loop(pat: List(String), l: Int, max: Int) -> Int {
  use <- bool.guard(l == max, l)
  use <- bool.guard(consider_pattern(pat, l), l)
  shortest_pattern_loop(pat, l + 1, max)
}

fn consider_pattern(pat: List(String), l: Int) -> Bool {
  let slots = dict.new()

  let #(_, valid) =
    index_fold_until(pat, #(slots, True), fn(acc, i, c) {
      let #(slots, _) = acc
      let c_pos = i % l

      case c, dict.get(slots, c_pos) {
        // Skip the wildcards
        "?", _ -> Continue(#(slots, True))
        _, Ok(occupied) if occupied != c -> {
          // Invalid case - we have a clash with a different character
          Stop(#(slots, False))
        }
        // Any other case - either not occupied, or same character
        _, _ -> Continue(#(dict.insert(slots, c_pos, c), True))
      }
    })

  valid
}

fn index_fold_until(
  over list: List(a),
  from initial: acc,
  with fun: fn(acc, Int, a) -> ContinueOrStop(acc),
) -> acc {
  index_fold_until_inner(0, list, initial, fun)
}

fn index_fold_until_inner(
  index i: Int,
  over list: List(a),
  from initial: acc,
  with fun: fn(acc, Int, a) -> ContinueOrStop(acc),
) -> acc {
  case list {
    [] -> initial
    [first, ..rest] ->
      case fun(initial, i, first) {
        Continue(next_accumulator) ->
          index_fold_until_inner(i + 1, rest, next_accumulator, fun)
        Stop(b) -> b
      }
  }
}

fn consider_pattern_position(
  i: Int,
  c: String,
  slots: Dict(Int, String),
  l: Int,
) -> #(Dict(Int, String), Bool) {
  let c_pos = i % l

  case dict.get(slots, c_pos) {
    Ok(occupied) if occupied != c -> #(slots, False)
    _ -> #(dict.insert(slots, c_pos, c), True)
  }
}

fn try_insert(
  slots: List(Option(String)),
  i: Int,
  c: String,
) -> List(Option(String)) {
  case i, slots {
    0, [x, ..rest] if x == Some(c) -> {
      [Some(c), ..rest]
    }
    n, [x, ..rest] -> [x, ..try_insert(rest, n - 1, c)]
    _, _ -> todo
  }
}

fn trim_wildcards(s: String) -> String {
  let n = s |> string.remove_prefix("?") |> string.remove_suffix("?")

  case n == s {
    True -> s
    False -> trim_wildcards(n)
  }
}
