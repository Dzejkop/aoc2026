//// A simple module for 2x2 matrix math to solve an equation

import gleam/bool

pub type M2x2 {
  M2x2(a: Int, b: Int, c: Int, d: Int)
}

pub type V2 {
  V2(a: Int, b: Int)
}

pub fn solve(m: M2x2, v: V2) -> Result(V2, Nil) {
  // x = (d·A − b·B) / (ad − bc)
  // y = (a·B − c·A) / (ad − bc)

  let M2x2(a, b, c, d) = m
  let V2(a: aa, b: bb) = v

  let det = a * d - b * c
  use <- bool.guard(det == 0, Error(Nil))

  let x = { d * aa - b * bb } / det
  let y = { a * bb - c * aa } / det

  Ok(V2(a: x, b: y))
}
