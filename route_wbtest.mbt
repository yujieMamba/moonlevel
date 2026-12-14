///|
test "variance allocation equals the constrained network result" {
  let shots = [leg(0, 1, 2.0), leg(1, 2, 3.0, s=2.0)]
  let route = balance_route(shots, 10.0, 20.0)
  let q = Network::new(3, [mark(0, 10.0), mark(2, 20.0)], shots)
    .adjust()
    .precision()
  near(route[1].correction, 1.0)
  near(route[1].elevation.value, q.elevation(1).value)
  near(route[1].elevation.sigma, q.elevation(1).sigma)
  near(route[2].elevation.sigma, 0.0)
}
