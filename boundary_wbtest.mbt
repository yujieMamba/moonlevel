///|
test "point bound and extreme precision ratio fail explicitly" {
  let bad = try {
    ignore(Network::new(257, [], [leg(0, 1, 0.0)]))
    false
  } catch {
    TooLarge(_) => true
    _ => false
  }
  assert_true(bad)
  let weak = Network::new(3, [mark(0, 1.0)], [
    leg(0, 1, 1.0, s=100.0),
    leg(1, 2, 1.0, s=0.000001),
  ])
  let rejected = try {
    ignore(weak.adjust())
    false
  } catch {
    Numeric(_) => true
    _ => false
  }
  assert_true(rejected)
}

///|
test "reversing every edge and shifting datum preserves noise and fit" {
  let a = Network::new(3, [mark(0, 2.0)], [
      leg(0, 1, 1.0),
      leg(2, 1, -2.0),
      leg(0, 2, 4.0),
    ])
    .adjust()
    .precision()
  let b = Network::new(3, [mark(0, 102.0)], [
      leg(1, 0, -1.0),
      leg(1, 2, 2.0),
      leg(2, 0, -4.0),
    ])
    .adjust()
    .precision()
  for i in 0..<3 {
    near(b.elevation(i).value - a.elevation(i).value, 100.0)
    near(b.elevation(i).sigma, a.elevation(i).sigma)
  }
  near(a.diagnose().weighted_sum, b.diagnose().weighted_sum)
}

///|
test "all-fixed network has zero propagated uncertainty" {
  let q = Network::new(2, [mark(0, 3.0), mark(1, 4.0)], [leg(0, 1, 3.0)])
    .adjust()
    .precision()
  near(q.elevation(1).sigma, 0.0)
  near(q.diagnose().weighted_sum, 4.0)
  near(q.diagnose().rows[0].redundancy, 1.0)
}

///|
test "long chain exposes every critical section and cumulative variance" {
  let edges = Array::makei(255, i => leg(i, i + 1, 0.125))
  let n = Network::new(256, [mark(0, 0.0)], edges)
  assert_eq(n.critical_lines().length(), 255)
  let s = n.adjust()
  near(s.height(255), 31.875)
  near(s.contrast([{ point: 255, coefficient: 1.0, }]).sigma, 255.0.sqrt())
}
