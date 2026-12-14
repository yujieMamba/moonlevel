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
