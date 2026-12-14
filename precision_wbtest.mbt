///|
test "shared path variance cancels in differences" {
  let q = Network::new(3, [mark(0, 0.0)], [
      leg(0, 1, 1.0, s=3.0),
      leg(1, 2, 1.0, s=4.0),
    ])
    .adjust()
    .precision()
  near(q.covariance(1, 2), 9.0)
  near(q.elevation(2).sigma, 5.0)
  near(q.difference(1, 2).sigma, 4.0)
  near(q.difference(2, 2).sigma, 0.0)
  near(q.elevation(0).sigma, 0.0)
}

///|
test "tiny rise uncertainty on a long uncertain path stays positive" {
  let s = Network::new(3, [mark(0, 0.0)], [
    leg(0, 1, 0.0, s=1.0),
    leg(1, 2, 1.0, s=0.00001),
  ]).adjust()
  let q = s.precision()
  assert_true((q.difference(1, 2).sigma - 0.00001).abs() < 1.0e-13)
  let exact = s.contrast([
    { point: 2, coefficient: 1.0, },
    { point: 1, coefficient: -1.0, },
  ])
  assert_true((q.difference(1, 2).sigma - exact.sigma).abs() < 1.0e-13)
}
