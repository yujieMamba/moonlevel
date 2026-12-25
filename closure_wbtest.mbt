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

///|
test "closure preserves small rises after thousands of cancelling observations" {
  let legs = []
  let steps : Array[Step] = []
  let tiny = 1.0 / 8388608.0
  for i in 0..<8192 {
    let rise = if i < 2048 {
      1000000.0
    } else if i < 6144 {
      tiny
    } else {
      -1000000.0
    }
    legs.push(leg(i % 2, (i + 1) % 2, rise, s=0.000001))
    steps.push({ index: i, reverse: false, })
  }
  let walk = Network::new(2, [mark(0, 0.0)], legs).closure(steps)
  assert_eq(walk.misclosure, 4096.0 * tiny)
  assert_true(walk.standardized > 5.0)
}

///|
test "a circuit and its walk retain the same short rise regardless of edge order" {
  let tiny = 1.0 / 34359738368.0
  let legs = [leg(0, 1, 900000.0), leg(1, 2, tiny), leg(2, 3, -900000.0)]
  let route = balance_route(legs, 0.0, 0.0)
  assert_eq(route[3].correction, -tiny)
  legs.push(leg(3, 0, 0.0))
  let net = Network::new(4, [mark(0, 0.0)], legs)
  let cycle = net.circuits()[0]
  assert_eq(cycle.result.misclosure.abs(), tiny)
  assert_eq(net.closure(cycle.steps).misclosure, cycle.result.misclosure)
}
