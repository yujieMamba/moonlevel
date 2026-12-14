///|
fn leg(a : Int32, b : Int32, h : Double, s~ : Double = 1.0) -> Shot {
  { start: a, end: b, rise: h, sigma: s, }
}

///|
fn mark(p : Int32, h : Double) -> Mark {
  { point: p, height: h, }
}

///|
test "network snapshots observations" {
  let data = [leg(0, 1, 2.0)]
  let n = Network::new(2, [mark(0, 1.0)], data)
  data[0] = leg(0, 1, 5.0)
  assert_eq(n.observations()[0].rise, 2.0)
  assert_eq(n.benchmark(1), None)
}

///|
test "reject duplicate benchmark and invalid segments" {
  for
    e in [
      leg(0, 0, 0.0),
      leg(0, 2, 1.0),
      leg(0, 1, 1.0, s=0.0),
      leg(-1, 1, 1.0),
    ] {
    let rejected = try {
      ignore(Network::new(2, [], [e]))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
  let rejected = try {
    ignore(Network::new(2, [mark(0, 0.0), mark(0, 1.0)], [leg(0, 1, 1.0)]))
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}
