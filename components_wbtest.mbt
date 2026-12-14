///|
test "parallel edges count as a cycle and isolate lacks datum" {
  let n = Network::new(3, [mark(0, 0.0)], [leg(0, 1, 1.0), leg(1, 0, -1.0)])
  let c = n.components()
  assert_eq(c.length(), 2)
  assert_eq(c[0].cycles, 1)
  assert_eq(c[1].observations, 0)
  let p = try {
    n.check_datum()
    -1
  } catch {
    Unanchored(i) => i
    _ => -2
  }
  assert_eq(p, 2)
}
