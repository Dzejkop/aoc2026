import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/order
import gleam/result
import gleam/set.{type Set}
import gleam/string
import matrix
import utils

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

pub fn pick_edge(graph: Dict(Int, Set(Int))) -> #(Int, Int) {
  let corners = find_corners(graph)

  // We must always have corners
  let assert [first, ..corners] = corners |> set.to_list()

  let distance_map = construct_distance_map(graph, first)

  // We want to select a corner that is not the most distant one

  let corners =
    list.sort(corners, fn(a, b) {
      let assert Ok(da) = dict.get(distance_map, a)
      let assert Ok(db) = dict.get(distance_map, b)

      int.compare(da, db)
    })

  let assert [second, ..] = corners

  #(first, second)
}

pub fn edge_nodes(graph: Dict(Int, Set(Int)), edge: #(Int, Int)) -> List(Int) {
  let first_distance_map = construct_distance_map(graph, edge.0)
  let second_distance_map = construct_distance_map(graph, edge.1)
  let edge_len = dict.get(first_distance_map, edge.1) |> utils.unwrap()
  let edge_nodes =
    int.range(0, edge_len, [edge.0], fn(edge_nodes, _) {
      let current_node = list.first(edge_nodes) |> utils.unwrap()

      let neighbours = dict.get(graph, current_node) |> utils.unwrap()

      let neighour_closest_to_end =
        neighbours
        |> set.to_list()
        |> list.map(fn(n) {
          let d = dict.get(second_distance_map, n) |> utils.unwrap()

          #(n, d)
        })
        |> list.max(fn(a, b) {
          let #(_, ad) = a
          let #(_, bd) = b

          int.compare(ad, bd) |> order.negate()
        })
        |> utils.unwrap()

      [neighour_closest_to_end.0, ..edge_nodes]
    })

  edge_nodes |> list.reverse()
}

/// Walks along the given edge and along the way captures the positions of points
/// expressed as coordinates with respect to the first corner of the edge
pub fn walk_edge(
  graph: Dict(Int, Set(Int)),
  edge: #(Int, Int),
  points: List(Int),
) -> Dict(Int, #(Int, Int)) {
  let edge_nodes = edge_nodes(graph, edge)

  points
  |> list.map(fn(p) {
    // TODO: This could be more efficint if we pre-calc the distance maps
    //       from edge nodes just once
    let position =
      list.index_map(edge_nodes, fn(en, i) { #(i, distance_to(graph, en, p)) })
      |> min_by(fn(x) { x.1 }, int.compare)
      |> utils.unwrap()

    #(p, position)
  })
  |> dict.from_list()
}

pub fn distance_to(graph: Dict(Int, Set(Int)), a: Int, b: Int) -> Int {
  let distance_map = construct_distance_map(graph, a)
  dict.get(distance_map, b) |> utils.unwrap()
}

pub fn triangulate(
  graph: Dict(Int, Set(Int)),
  points: Dict(Int, #(Int, Int)),
  sought: Int,
) {
  let edge = pick_edge(graph)

  let ps = points |> dict.keys() |> list.prepend(sought)

  let points_in_abstract_coords = walk_edge(graph, edge, ps)

  let points = dict.to_list(points)
  let assert [ap, bp, cp] = points

  // we construct the 2 equations where left sides are A - B and A - C

  let abx = ap.1.0 - bp.1.0
  let acx = ap.1.0 - cp.1.0

  let aby = ap.1.1 - bp.1.1
  let acy = ap.1.1 - cp.1.1

  // and for right side we need the determined abstract coords
  let pa = dict.get(points_in_abstract_coords, ap.0) |> utils.unwrap()
  let pb = dict.get(points_in_abstract_coords, bp.0) |> utils.unwrap()
  let pc = dict.get(points_in_abstract_coords, cp.0) |> utils.unwrap()

  let aba = pa.0 - pb.0
  let abb = pa.1 - pb.1
  let aca = pa.0 - pc.0
  let acb = pa.1 - pc.1

  // We then solve 2 equations
  let m = matrix.M2x2(a: aba, b: abb, c: aca, d: acb)
  let axbx = matrix.solve(m, matrix.V2(a: abx, b: acx)) |> utils.unwrap()
  let ayby = matrix.solve(m, matrix.V2(a: aby, b: acy)) |> utils.unwrap()

  let v_add = fn(a: #(Int, Int), b: #(Int, Int)) { #(a.0 + b.0, a.1 + b.1) }
  let v_neg = fn(a: #(Int, Int)) { #(-a.0, -a.1) }
  let v_sub = fn(a: #(Int, Int), b: #(Int, Int)) { v_add(a, v_neg(b)) }
  let v_mul = fn(a: #(Int, Int), v: Int) { #(a.0 * v, a.1 * v) }

  let a = #(axbx.a, ayby.a)
  let b = #(axbx.b, ayby.b)

  // we also need to calculate the origin, we can just pick an arbitrary point
  let o = v_sub(ap.1, v_add(v_mul(a, pa.0), v_mul(b, pa.1)))

  let s = dict.get(points_in_abstract_coords, sought) |> utils.unwrap()

  let coords = v_add(o, v_add(v_mul(a, s.0), v_mul(b, s.1)))

  coords
}

fn max_by(
  l: List(a),
  by: fn(a) -> b,
  compare: fn(b, b) -> order.Order,
) -> Result(a, Nil) {
  list.max(l, fn(a, b) {
    let a = by(a)
    let b = by(b)

    compare(a, b)
  })
}

fn min_by(
  l: List(a),
  by: fn(a) -> b,
  compare: fn(b, b) -> order.Order,
) -> Result(a, Nil) {
  max_by(l, by, fn(a, b) { compare(a, b) |> order.negate() })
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
