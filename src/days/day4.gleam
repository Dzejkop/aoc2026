import gleam/bool
import gleam/dict
import gleam/list.{type ContinueOrStop, Continue, Stop}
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
  let #(_, acc) =
    list.fold_until(list, #(0, initial), fn(acc, x) {
      let #(i, acc) = acc
      case fun(acc, i, x) {
        Continue(acc) -> Continue(#(i + 1, acc))
        Stop(acc) -> Stop(#(i + 1, acc))
      }
    })
  acc
}

fn trim_wildcards(s: String) -> String {
  let n = s |> string.remove_prefix("?") |> string.remove_suffix("?")

  case n == s {
    True -> s
    False -> trim_wildcards(n)
  }
}
