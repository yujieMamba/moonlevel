///|
test "weighted parallel observations plus a reversed tree edge" {
  let s = Network::new(3, [mark(0, 100.0)], [
    leg(0, 1, 1.0),
    leg(0, 1, 6.0, s=2.0),
    leg(2, 1, -3.0),
  ]).adjust()
  near(s.height(1), 102.0)
  near(s.height(2), 105.0)
  assert_eq(s.degrees(), 1)
  assert_eq(s.free[0], -1)
}

///|
test "all fixed and disconnected solutions" {
  let s = Network::new(4, [mark(0, 0.0), mark(1, 2.0), mark(3, 8.0)], [
    leg(0, 1, 9.0),
    leg(2, 3, 4.0),
  ]).adjust()
  near(s.height(1), 2.0)
  near(s.height(2), 4.0)
}
