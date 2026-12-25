///|
/// Two parallel readings give equal |z| = |delta| / hypot(s1,s2).
test "F1 unequal precision must not invent a threshold crossing" {
  let book = parse_survey("M,A,4000\nD,A,B,1,0.001\nD,A,B,1.0899,30")
  let expected = 89.9 / (900.0 + 0.000001).sqrt()
  assert_true(expected < 3.0)
  let q = book.network().adjust().precision()
  let d = q.diagnose()
  let flags = d.flagged(3.0)
  assert_true(flags.is_empty(), msg=book.report(3.0).residuals)
}

///|
/// A tree with one known control has no testable measurements.
test "F2 a critical line is not removable" {
  let book = parse_survey("M,A,100\nD,A,B,1,4\nD,B,C,2,0.001")
  let net = book.network()
  assert_eq(net.critical_lines().length(), 2)
  let q = net.adjust().precision()
  let d = q.diagnose()
  assert_eq(d.degrees, 0)
  let lost = try {
    ignore(parse_survey("M,A,100\nD,B,C,2,0.001").network().adjust())
    false
  } catch {
    Unanchored(_) => true
    e => raise e
  }
  assert_true(lost)
  let can_omit = q.omit(0) is Some(_)
  let has_z = d.rows[0].standardized is Some(_)
  assert_true(
    !can_omit && !has_z,
    msg="can_omit=\{can_omit} has_z=\{has_z} redundancy=\{d.rows[0].redundancy}",
  )
}

///|
/// With exactly one remaining reading the solution is the remaining reading.
test "F3 leave one out agrees with explicit removal" {
  let book = parse_survey("M,A,1000\nD,A,B,1,0.001\nD,A,B,1.00005,30")
  let actual = book.network().adjust().precision().omit(0)
  let refit = parse_survey("M,A,1000\nD,A,B,1.00005,30")
    .network()
    .adjust()
    .precision()
  let expected = refit.difference(0, 1).value
  assert_true((expected - 1.00005).abs() < 1.0e-10)
  guard actual is Some(v) else { abort("missing prediction") }
  assert_true(
    (v.predicted_rise - expected).abs() < 1.0e-8,
    msg="predicted=\{v.predicted_rise} shift=\{v.largest_shift} refit=\{expected}",
  )
}

///|
/// Symmetry mandates B+C=0 on this anchored network.
test "F4 renumbering cannot shift the symmetric solution" {
  for both in ["D,A,B,0,1400\nD,A,C,0,1400", "D,A,C,0,1400\nD,A,B,0,1400"] {
    let book = parse_survey("M,A,0\n\{both}\nD,B,C,1,0.001")
    let q = book.network().adjust()
    let sum = q.height(book.station("B")) + q.height(book.station("C"))
    assert_true(sum.abs() < 1.0e-9, msg="B+C=\{sum} m")
  }
}

///|
test "F5 two epoch trend interpolates both precision extremes" {
  let line = estimate_trend([
    { time: 0.0, height: { value: 10.0, sigma: 1000000.0, }, },
    { time: 1000.0, height: { value: 11.0, sigma: 0.0000000001, }, },
  ])
  assert_true((line.predict(0.0).value - 10.0).abs() < 1.0e-10)
  assert_true((line.predict(1000.0).value - 11.0).abs() < 1.0e-10)
  assert_true((line.rate.value - 0.001).abs() < 1.0e-14)
}

///|
/// 15 mm compared with a combined uncertainty of exactly 5 mm.
test "F6a inclusive cutoff for reciprocal readings" {
  let pair = check_pair(
    { start: 0, end: 1, rise: 0.515, sigma: 0.003, },
    { start: 1, end: 0, rise: -0.5, sigma: 0.004, },
    3.0,
  )
  assert_true(pair.accepted, msg="z=\{pair.standardized}")
}

///|
test "F6b movement cutoff must not depend on datum translation" {
  let flags = []
  for h in [0.0, 100.0] {
    let a = parse_survey("M,A,\{h}\nD,A,B,1,3").network().adjust().precision()
    let b = parse_survey("M,A,\{h}\nD,A,B,1.015,4")
      .network()
      .adjust()
      .precision()
    flags.push(a.changes(b, 3.0)[1].flagged)
  }
  assert_true(flags[0] && flags[1])
}

///|
test "F6c opposite residuals on the same parallel pair must agree on flag" {
  let a = parse_survey("M,A,0\nD,A,B,1,3\nD,A,B,1.015,4")
  let flagged = a.network().adjust().precision().diagnose().flagged(3.0)
  assert_true(flagged.length() == 2, msg=a.report(3.0).residuals)
}

///|
/// Workflow requirement: keep the quality decision accessible for valid runs.
test "F7 two admissible field runs should give a quality decision" {
  let f = reduce_run(
    0,
    1,
    [{ back: 1.5, fore: 0.5, back_m: 500.0, fore_m: 500.0, }],
    0.001,
  )
  let b = reduce_run(
    1,
    0,
    [{ back: 0.5, fore: 1.5, back_m: 500.0, fore_m: 500.0, }],
    0.001,
  )
  assert_eq(f.shot.sigma, 0.000001)
  let pair = check_pair(f.shot, b.shot, 3.0)
  assert_true(pair.accepted)
  assert_false(pair.can_insert())
  assert_true(pair.merged.sigma < f.shot.sigma)
}

///|
test "positive controls normal field reduction, report and monitoring" {
  let f = reduce_run(
    0,
    1,
    [{ back: 1.5, fore: 0.5, back_m: 60.0, fore_m: 40.0, }],
    2.0,
    collimation=0.1,
  )
  assert_true((f.shot.rise - 0.998).abs() < 1.0e-12)
  let a = parse_survey("M,A,100\nD,A,B,1.002,2\nD,B,C,0.501,2\nD,A,C,1.500,2")
  let q = a.network().adjust().precision()
  assert_true((q.elevation(2).value - 101.501).abs() < 1.0e-10)
  assert_true(a.report(3.0).checks.contains("1,3,"))
  let base = parse_survey("M,A,40\nD,A,P,2,2\nD,P,Q,1,2")
    .network()
    .adjust()
    .precision()
  let later = parse_survey("M,A,40\nD,A,P,1.999,2\nD,P,Q,0.985,2")
    .network()
    .adjust()
    .precision()
  let event = base.changes(later, 3.0)[2]
  assert_true(
    event.flagged && (event.displacement.value + 0.016).abs() < 1.0e-10,
  )
  let plan = later.forecast(2, [{ start: 0, end: 2, sigma: 0.002, }])[0]
  assert_true((plan.target_sigma - 0.002 * (2.0 / 3.0).sqrt()).abs() < 1.0e-12)
}

///|
test "F6 both sides of the cutoff stay distinct" {
  for value in [0.51499999, 0.51500001] {
    let result = check_pair(
      { start: 0, end: 1, rise: value, sigma: 0.003, },
      { start: 1, end: 0, rise: -0.5, sigma: 0.004, },
      3.0,
    )
    assert_eq(result.accepted, value < 0.515)
    assert_true(result.can_insert())
  }
}

///|
test "F8 named surveys align reordered rows and reject mismatched markers" {
  let base = parse_survey("M,A,40\nD,A,P,2,2\nD,P,Q,1,2")
  let repeat = parse_survey("D,Q,P,-0.985,2\nM,A,40\nD,A,P,1.999,2")
  let events = base.changes(repeat, 3.0)
  assert_true(events[2].flagged && !events[1].flagged)
  assert_true((events[2].displacement.value + 0.016).abs() < 1.0e-12)
  for
    text in [
      "M,A,40\nD,A,R,2,2\nD,R,Q,1,2", "M,A,41\nD,A,P,2,2\nD,P,Q,1,2", "M,A,40\nD,A,P,2,2",
    ] {
    let rejected = try {
      ignore(base.changes(parse_survey(text), 3.0))
      false
    } catch {
      Invalid(_) => true
      e => raise e
    }
    assert_true(rejected)
  }
}

///|
test "a short repeated line on a noisy stem preserves sensitivity and shift" {
  let q = parse_survey(
      "M,A,0\nD,B,A,-0.05223,500\nD,C,B,1.69879,0.005\nD,D,C,1.22691,20\nD,C,B,-2.62296,0.2",
    )
    .network()
    .adjust()
    .precision()
  assert_true(
    (q.budget(2)[1].height_per_metre + 1600.0 / 1601.0).abs() < 1.0e-10,
  )
  guard q.omit(1) is Some(d) else { abort("missing deletion") }
  assert_true((d.largest_shift - 4.319050593379138).abs() < 1.0e-9)
}

///|
test "weak constraints survive opposite large observation forces" {
  let s = parse_survey(
      "M,A,4000\nD,A,B,-0.54248,500\nD,C,B,0.41727,0.002\nD,B,A,0.40702,100\nD,C,B,-0.79049,0.002\nD,B,A,0.54593,100",
    )
    .network()
    .adjust()
  let rise = (-0.54248 - 25.0 * (0.40702 + 0.54593)) / 51.0
  assert_true((s.height(1) - 4000.0 - rise).abs() < 1.0e-10)
}

///|
test "a deletion just above the refit cutoff matches an explicit refit" {
  let table = "M,A,0\nD,B,A,2.63599,20\nD,B,C,-0.65432,20\nD,C,D,-1.53499,500\nD,B,D,1.8156,0.002"
  let q = parse_survey(table + "\nD,A,B,1.95039,20\nD,C,D,-2.75278,0.2")
    .network()
    .adjust()
    .precision()
  guard q.omit(5) is Some(d) else { abort("missing deletion") }
  assert_true((d.predicted_rise - 2.463522380127819).abs() < 1.0e-9)
}

///|
test "linear combinations preserve tiny offsets and repeated coefficients" {
  let s = parse_survey("M,A,900000\nD,A,B,0.00000000001,1").network().adjust()
  let v = s.contrast([
    { point: 1, coefficient: 1.0, },
    { point: 0, coefficient: -1.0, },
  ])
  assert_true((v.value - 1.0e-11).abs() < 1.0e-20)
  let w = s.contrast([
    { point: 1, coefficient: 1000000.0, },
    { point: 1, coefficient: 1.0e-12, },
    { point: 1, coefficient: -1000000.0, },
  ])
  assert_true(
    (w.value - 9.0e-7).abs() < 1.0e-16 && (w.sigma - 1.0e-15).abs() < 1.0e-24,
  )
}
