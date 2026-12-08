import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/set.{type Set}
import gleam/string

/// Constructs a bidirectional graph of connections
pub fn construct_graph(
  entries: List(#(Int, List(Int))),
) -> Dict(Int, Set(Int)) {
  entries
  |> list.fold(dict.new(), fn(graph, item) {
    let #(node, connections) = item

    connections
    |> list.fold(graph, fn(graph, conn) {
      graph
      |> upsert_entry(node, conn)
      |> upsert_entry(conn, node)
    })
  })
}

pub fn find_corners(graph: Dict(Int, Set(Int))) -> Set(Int) {
  graph
  |> dict.filter(fn(_, connections) { set.size(connections) == 2 })
  |> dict.keys()
  |> set.from_list()
}

fn upsert_entry(d: Dict(a, Set(b)), a: a, b: b) -> Dict(a, Set(b)) {
  dict.upsert(d, a, fn(occupied) {
    case occupied {
      option.Some(items) -> set.insert(items, b)
      option.None -> set.new() |> set.insert(b)
    }
  })
}

/// Constructs a distance map from a given node
///
/// The returned value is a mapping of a given node -> distance to `node`
pub fn construct_distance_map(
  graph: Dict(Int, Set(Int)),
  node: Int,
) -> Dict(Int, Int) {
  let candidates =
    dict.get(graph, node)
    |> result.unwrap(set.new())
    |> set.to_list()
    |> list.map(fn(k) { #(k, 1) })

  let map = dict.new() |> dict.insert(node, 0)

  let state = State(candidates:, map:)

  let state = construct_distance_map_inner(graph, state)

  state.map
}

type State {
  State(candidates: List(#(Int, Int)), map: Dict(Int, Int))
}

fn construct_distance_map_inner(
  graph: Dict(Int, Set(Int)),
  state: State,
) -> State {
  case state.candidates {
    [] -> state
    [#(candidate, dist), ..rest] -> {
      case dict.get(state.map, candidate) {
        // we already visited, and distance was no better or lower
        Ok(d) if d <= dist -> {
          let new_map = state.map
          let new_candidates = rest

          construct_distance_map_inner(
            graph,
            State(candidates: new_candidates, map: new_map),
          )
        }
        // We either haven't visited, or distance was worse (higher)
        _ -> {
          let neighbour_candidates =
            dict.get(graph, candidate)
            |> result.unwrap(set.new())
            |> set.to_list()
            |> list.map(fn(c) { #(c, dist + 1) })

          let new_candidates = list.append(neighbour_candidates, rest)
          let new_map = dict.insert(state.map, candidate, dist)

          construct_distance_map_inner(
            graph,
            State(candidates: new_candidates, map: new_map),
          )
        }
      }
    }
  }
}

pub fn find_middle_node(graph: Dict(Int, Set(Int))) {
  let corners = find_corners(graph)

  let corner_distance_maps =
    corners
    |> set.map(fn(c) { construct_distance_map(graph, c) })
    |> set.to_list()

  dict.keys(graph)
  |> list.find(fn(node) {
    let all_distances =
      list.try_map(corner_distance_maps, fn(dm) { dict.get(dm, node) })

    case all_distances {
      Ok(distances) -> {
        all_eq(distances)
      }
      Error(_) -> False
    }
  })
}

fn all_eq(l: List(a)) -> Bool {
  case l {
    [x, ..rest] -> list.all(rest, fn(y) { x == y })
    _ -> False
  }
}

pub fn parse_input(s: String) -> List(#(Int, List(Int))) {
  s
  |> string.trim()
  |> string.split(on: "\n")
  |> list.filter(fn(s) { !string.is_empty(s) })
  |> list.map(parse_line)
}

fn parse_line(s: String) -> #(Int, List(Int)) {
  let assert [a, links] = string.split(s, on: "-")
  let links = string.split(links, on: ",")

  let assert Ok(a) = int.parse(a)
  let assert Ok(links) = links |> list.try_map(int.parse)

  #(a, links)
}
