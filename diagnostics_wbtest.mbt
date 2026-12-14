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
