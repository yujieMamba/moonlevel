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
