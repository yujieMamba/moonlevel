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
fn[T] expect_ill_conditioned(run : () -> T raise LevelError) -> Unit raise {
  ignore(run()) catch {
    Numeric("ill-conditioned datum") => return
    other => raise other
  }
  fail("expected an ill-conditioned datum")
}

///|
test "a connected deletion can fail the datum check after a valid adjustment" {
  let remaining = "D,B,C,2,0.001\nD,A,C,4,100000"
  let book = parse_survey("M,A,0\nD,A,B,1,0.001\n\{remaining}")
  let net = book.network()
  assert_true(net.critical_lines().is_empty())
  let fit = net.adjust()
  near(fit.height(1), 1.0)
  near(fit.height(2), 3.0)
  let q = fit.precision()
  // Without A-B the only tie to A has 1e-16 of the weight of B-C.
  let reduced = parse_survey("M,A,0\n\{remaining}").network()
  reduced.check_datum()
  expect_ill_conditioned(() => reduced.adjust())
  assert_true(q.omit(0) is None)
  expect_ill_conditioned(() => q.diagnose())
  expect_ill_conditioned(() => book.report(3.0))
  guard q.omit(1) is Some(d) else { fail("B-C should be removable") }
  near(d.predicted_rise, 3.0)
  near(d.innovation, -1.0)
}

///|
test "the same weight ratio permits diagnostics with both precise shots tied to A" {
  let book = parse_survey("M,A,0\nD,A,B,1,0.001\nD,B,C,2,100000\nD,A,C,4,0.001")
  let q = book.network().adjust().precision()
  guard q.omit(0) is Some(d) else { fail("A-B should be removable") }
  near(d.predicted_rise, 2.0)
  // One loop: 1 m misclosure, about 100 m combined sigma.
  let diag = q.diagnose()
  assert_eq(diag.rows.length(), 3)
  near(diag.rows[0].redundancy / 1.0e-16, 1.0)
  let csv = book.report(0.005).residuals.split("\n").to_array()
  for i, row in diag.rows {
    near(row.standardized.unwrap().abs(), 0.01)
    assert_true(csv[i + 1].has_suffix(",true"))
  }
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
