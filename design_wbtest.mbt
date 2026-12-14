///|
test "rank-one design forecast agrees with explicit new adjustment" {
  let edges = [leg(0, 1, 0.0), leg(1, 2, 0.0)]
  let q = Network::new(3, [mark(0, 0.0)], edges).adjust().precision()
  let f = q.forecast(2, [{ start: 0, end: 2, sigma: 1.0, }])[0]
  edges.push(leg(0, 2, 3.0))
  let updated = Network::new(3, [mark(0, 0.0)], edges).adjust().precision()
  near(f.target_sigma, updated.elevation(2).sigma)
  near(f.variance_reduction, 4.0 / 3.0)
  near(f.trace_reduction, 5.0 / 3.0)
}
