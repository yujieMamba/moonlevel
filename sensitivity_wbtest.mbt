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

///|
test "opposing biases after a long weak stem cancel as in an independent refit" {
  for n in [150] {
    let shots : Array[Shot] = []
    let shifted : Array[Shot] = []
    let biases : Array[Double] = []
    for i in 0..<(n - 4) {
      let e = leg(if i == 0 { 0 } else { n - i }, n - i - 1, 0.0, s=97.317)
      shots.push(e)
      shifted.push(e)
      biases.push(0.0)
    }
    let link = leg(4, 3, 0.0, s=0.001)
    shots.push(link)
    shifted.push(link)
    biases.push(0.0)
    for _ in 0..<3999 {
      shots.push(leg(3, 2, 0.0, s=0.00000117))
      shots.push(leg(2, 1, 0.0, s=0.000001404))
      shifted.push(leg(3, 2, 10.0, s=0.00000117))
      shifted.push(leg(2, 1, -10.0, s=0.000001404))
      biases.push(10.0)
      biases.push(-10.0)
    }
    let base = Network::new(n, [mark(0, 0.0)], shots).adjust()
    let actual = Network::new(n, [mark(0, 0.0)], shifted).adjust()
    let p = base.precision()
    let rows = p.budget(1)
    let u = rows[n - 3].height_per_metre * 3999.0
    let v = rows[n - 2].height_per_metre * 3999.0
    assert_true((u - 1.0).abs() < 1.0e-12 && (v - 1.0).abs() < 1.0e-12)
    assert_true(
      (p.bias_shift(1, biases) - (actual.height(1) - base.height(1))).abs() <
      1.0e-8,
    )
  }
}
