import days/day6
import gleam/dict
import gleam/set

/// This input describes the following graph
///
/// 4--9--2
/// |  |  |
/// 1--6--5
/// |  |  |
/// 3--8--7
const example_input =
  "7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3"

pub fn parse_example_input_test() {
  assert day6.parse_input(example_input)
    == [
      #(7, [8]),
      #(6, [9, 8]),
      #(1, [4, 6]),
      #(5, [7, 6, 2]),
      #(9, [2, 4]),
      #(3, [1]),
      #(8, [3]),
    ]
}

pub fn find_corners_test() {
  let graph = day6.construct_graph(day6.parse_input(example_input))
  let corners = day6.find_corners(graph)

  assert corners == set.from_list([2, 4, 3, 7])
}

pub fn construct_distance_map_simple_test() {
  // 1--2
  // |  |
  // 3--4
  let simple_input =
    "1-2
2-4
3-4,1"
  let graph = day6.construct_graph(day6.parse_input(simple_input))

  // distance map to corner 2
  let distance_map = day6.construct_distance_map(graph, 1)
  let expected_map =
    dict.new()
    |> dict.insert(1, 0)
    |> dict.insert(2, 1)
    |> dict.insert(3, 1)
    |> dict.insert(4, 2)

  assert distance_map == expected_map
}

pub fn example_test() {
  // 4--9--2
  // |  |  |
  // 1--6--5
  // |  |  |
  // 3--8--7
  let graph = day6.construct_graph(day6.parse_input(example_input))

  // distance map to corner 2
  let distance_map = day6.construct_distance_map(graph, 2)
  let expected_map =
    dict.new()
    |> dict.insert(2, 0)
    |> dict.insert(9, 1)
    |> dict.insert(4, 2)
    |> dict.insert(1, 3)
    |> dict.insert(6, 2)
    |> dict.insert(5, 1)
    |> dict.insert(7, 2)
    |> dict.insert(8, 3)
    |> dict.insert(3, 4)

  assert distance_map == expected_map

  assert day6.find_middle_node(graph) == Ok(6)

  assert day6.pick_edge(graph) == #(2, 4)

  assert day6.edge_nodes(graph, #(2, 4)) == [2, 9, 4]

  assert day6.walk_edge(graph, #(2, 4), [7, 6, 4])
    == dict.new()
    |> dict.insert(7, #(0, 2))
    |> dict.insert(6, #(1, 1))
    |> dict.insert(4, #(2, 0))

  let known_points =
    dict.new()
    |> dict.insert(1, #(11, 20))
    |> dict.insert(2, #(10, 22))
    |> dict.insert(3, #(12, 20))

  let sough_point = 7

  assert day6.triangulate(graph, known_points, sough_point) == #(12, 22)
}
