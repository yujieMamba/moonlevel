///|
test "freeing a control predicts it using only the remaining datum" {
  let n = Network::new(3, [mark(0, 1.0), mark(2, 12.0)], [
    leg(0, 1, 3.0, s=3.0),
    leg(1, 2, 4.0, s=4.0),
  ])
  let b = n.check_benchmark(2)
  near(b.predicted.value, 8.0)
  near(b.discrepancy, -4.0)
  near(b.standardized, -0.8)
  assert_eq(n.benchmark(2), Some(12.0))
}

///|
test "relative mode discloses artificial datums without mutating input" {
  let n = Network::new(4, [mark(2, 20.0)], [leg(0, 1, 1.0), leg(2, 3, 3.0)])
  let r = n.with_local_datums()
  assert_eq(r.artificial, [0])
  near(r.network.adjust().height(1), 1.0)
  assert_eq(n.benchmark(0), None)
  let bad = try {
    ignore(r.network.check_benchmark(2))
    false
  } catch {
    Unanchored(_) => true
    _ => false
  }
  assert_true(bad)
}
