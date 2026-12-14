///|
test "opposite observations pool by inverse variance" {
  let p = check_pair(leg(0, 1, 1.0), leg(1, 0, -6.0, s=2.0), 2.0)
  near(p.merged.rise, 2.0)
  near(p.merged.sigma, 0.8.sqrt())
  assert_false(p.accepted)
  let bad = try {
    ignore(check_pair(leg(0, 1, 1.0), leg(0, 1, 1.0), 2.0))
    false
  } catch {
    _ => true
  }
  assert_true(bad)
}
