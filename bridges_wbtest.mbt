///|
test "a bridge between anchors remains checkable" {
  let n = Network::new(5, [mark(0, 0.0), mark(2, 0.0)], [
    leg(0, 1, 1.0),
    leg(1, 2, 1.0),
    leg(1, 3, 0.0),
    leg(3, 4, 0.0),
    leg(3, 4, 0.0),
  ])
  let lines = n.critical_lines()
  assert_eq(lines.length(), 1)
  assert_eq(lines[0].index, 2)
  assert_eq(lines[0].isolated, [3, 4])
}
