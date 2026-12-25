///|
test "bridges cannot be tested and parallel residuals share redundancy" {
  let d = Network::new(3, [mark(0, 0.0)], [
      leg(0, 1, 1.0),
      leg(0, 1, 5.0),
      leg(1, 2, 2.0),
    ])
    .adjust()
    .precision()
    .diagnose()
  near(d.weighted_sum, 8.0)
  near(d.rows[0].redundancy, 0.5)
  assert_eq(d.rows[2].standardized, None)
  assert_eq(d.flagged(2.0), [0, 1])
}

///|
test "tree has no posterior scale estimate" {
  let d = Network::new(2, [mark(0, 10.0)], [leg(0, 1, 1.0)])
    .adjust()
    .precision()
    .diagnose()
  assert_eq(d.unit_sigma, None)
}

///|
test "parallel shots at an inclusive cutoff agree in either order and direction" {
  // Integer right triangles in binary units: gap = 3 * hypot(s1, s2).
  for i in 2..<200 {
    let n = i.to_double()
    let first = leg(0, 1, 0.0, s=2.0 * n / 32768.0)
    let b = (n * n - 1.0) / 32768.0
    let gap = 3.0 * (n * n + 1.0) / 32768.0
    for edges in [[first, leg(0, 1, gap, s=b)], [leg(1, 0, -gap, s=b), first]] {
      let d = Network::new(2, [mark(0, 100.0)], edges)
        .adjust()
        .precision()
        .diagnose()
      for cutoff in [3.0, 3.0 - 1.0e-10] {
        assert_eq(d.flagged(cutoff).length(), 2, msg="n=\{i}, cutoff=\{cutoff}")
      }
      assert_eq(d.flagged(3.0 + 1.0e-10).length(), 0)
    }
  }
}

///|
test "the decimal survey report flags both observations on the boundary" {
  let survey = parse_survey("M,A,100\nD,A,B,0,0.064\nD,A,B,0.003075,1.023")
  let rows = survey.report(3.0).residuals.split("\n").to_array()
  assert_true(rows[1].has_suffix(",true"))
  assert_true(rows[2].has_suffix(",true"))
}
