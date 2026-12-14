///|
test "forest cycles use oriented edges even with a parallel pair" {
  let n = Network::new(5, [], [
    leg(1, 0, -2.0),
    leg(1, 2, 1.0),
    leg(0, 2, 3.0),
    leg(3, 4, 1.0),
    leg(4, 3, -1.0),
  ])
  let c = n.circuits()
  assert_eq(c.length(), 2)
  for item in c {
    assert_eq(item.result.misclosure, 0.0)
  }
}

///|
test "simple circuit accumulation agrees with general signed walk" {
  let n = Network::new(6, [], [
    leg(0, 1, 3.0),
    leg(2, 1, 2.0),
    leg(3, 2, 1.0),
    leg(4, 3, 4.0),
    leg(4, 5, 3.0),
    leg(0, 5, 2.0),
    leg(1, 4, 0.0),
  ])
  for c in n.circuits() {
    let other = n.closure(c.steps)
    near(c.result.standardized, other.standardized)
    near(c.result.sigma, other.sigma)
    assert_eq(other.start, other.end)
  }
}
