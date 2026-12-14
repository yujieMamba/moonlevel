///|
fn step(i : Int32, r~ : Bool = false) -> Step {
  { index: i, reverse: r, }
}

///|
test "reversals and shared error in a repeated circuit" {
  let n = Network::new(2, [], [leg(0, 1, 2.0, s=3.0), leg(0, 1, 1.0, s=4.0)])
  let c = n.closure([step(0), step(1, r=true), step(0), step(1, r=true)])
  assert_eq(c.sigma, 10.0)
  assert_eq(c.misclosure, 2.0)
  for
    path in [
      [],
      [step(0)],
      [step(0), step(1)],
      [step(0), step(0, r=true)],
      [step(9)],
    ] {
    let bad = try {
      ignore(n.closure(path))
      false
    } catch {
      _ => true
    }
    assert_true(bad)
  }
}
