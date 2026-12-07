import days/day2

pub fn da2_rearrange_test() {
  let program = day2.parse_program("rybryb")
  assert day2.rearrange(program) == day2.parse_program("rrbbyy")
}
