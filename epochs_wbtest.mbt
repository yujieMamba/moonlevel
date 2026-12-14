///|
test "epoch test honors fixed controls and combined uncertainty" {
  let a = Network::new(2, [mark(0, 0.0)], [leg(0, 1, 2.0, s=3.0)])
    .adjust()
    .precision()
  let b = Network::new(2, [mark(0, 0.0)], [leg(0, 1, 13.0, s=4.0)])
    .adjust()
    .precision()
  let rows = a.changes(b, 2.0)
  near(rows[1].displacement.sigma, 5.0)
  assert_true(rows[1].flagged)
  assert_eq(rows[0].standardized, None)
  let c = Network::new(2, [mark(0, 1.0)], [leg(0, 1, 2.0)]).adjust().precision()
  let bad = try {
    ignore(a.changes(c, 2.0))
    false
  } catch {
    _ => true
  }
  assert_true(bad)
}
