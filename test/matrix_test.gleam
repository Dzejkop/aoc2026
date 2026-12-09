import matrix

pub fn basic_solve_test() {
  // equations:
  // 2x + 3y = 8
  // 1x + 4y = 9
  let m = matrix.M2x2(a: 2, b: 3, c: 1, d: 4)
  let v = matrix.V2(a: 8, b: 9)

  assert matrix.solve(m, v) == Ok(matrix.V2(a: 1, b: 2))
}
