///|
test "reverse sight contributes negative sensitivity and positive variance" {
  let q = Network::new(3, [mark(0, 0.0)], [
      leg(0, 1, 1.0, s=3.0),
      leg(2, 1, 1.0, s=4.0),
    ])
    .adjust()
    .precision()
  let v = q.budget(2)
  near(v[0].fraction, 0.36)
  near(v[1].fraction, 0.64)
  near(v[1].height_per_metre, -1.0)
  near(q.bias_shift(2, [0.1, 0.3]), -0.2)
  near(q.budget(0)[1].variance, 0.0)
}

///|
test "bias projection preserves a small uncompensated term on a chain" {
  let tiny = 1.0 / 34359738368.0
  let q = Network::new(4, [mark(0, 0.0)], [
      leg(0, 1, 0.0),
      leg(1, 2, 0.0),
      leg(2, 3, 0.0),
    ])
    .adjust()
    .precision()
  assert_eq(q.bias_shift(3, [900000.0, tiny, -900000.0]), tiny)
}
