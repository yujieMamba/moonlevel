///|
test "settlement relative to a mean reference includes covariance" {
  let s = Network::new(3, [mark(0, 10.0)], [leg(0, 1, 1.0), leg(1, 2, 2.0)]).adjust()
  let c = s.contrast([
    { point: 2, coefficient: 1.0, },
    { point: 1, coefficient: -0.5, },
    { point: 0, coefficient: -0.5, },
  ])
  near(c.value, 2.5)
  near(c.sigma, 1.25.sqrt())
}
