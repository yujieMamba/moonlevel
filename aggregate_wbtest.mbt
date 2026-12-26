///|
// The 686 other readings have effective sigma 0.684 mm:
// 1 / 0.686^2 + 685 / 234.612^2 = 1 / 0.684^2. Including
// 0.1539 mm gives 0.7011 mm innovation sigma (9:40:41).
test "unequal repeated observations cannot change a CSV decision by reordering" {
  for gap in ["0.00210329", "0.0021033", "0.00210331"] {
    for first in [true, false] {
      let rows = StringBuilder()
      rows.write_string("M,A,100\n")
      let strong = "D,A,B,\{gap},0.686\n"
      if first {
        rows.write_string(strong)
      }
      for _ in 0..<685 {
        rows.write_string("D,A,B,\{gap},234.612\n")
      }
      if !first {
        rows.write_string(strong)
      }
      rows.write_string("D,A,B,0,0.1539\n")
      let survey = parse_survey(rows.to_string())
      let flags = survey.network().adjust().precision().diagnose().flagged(3.0)
      let alert = gap != "0.00210329"
      assert_eq(flags.contains(686), alert)
      assert_true(survey.report(3.0).residuals.has_suffix(",\{alert}\n"))
    }
  }
}

///|
test "parallel free legs have the same precision as their inverse variance mean" {
  let shots = Array::make(4096, leg(1, 2, 0.0, s=0.00003))
  shots.push(leg(0, 1, 0.0, s=0.0001))
  let fit = Network::new(3, [mark(0, 0.0)], shots).adjust()
  let contrast = fit.contrast([
    { point: 2, coefficient: 1.0, },
    { point: 1, coefficient: -1.0, },
  ])
  assert_true((contrast.sigma / (0.00003 / 64.0) - 1.0).abs() < 1.0e-14)
}

///|
test "a representable uncertainty survives squaring a tiny contrast coefficient" {
  let fit = Network::new(2, [mark(0, 0.0)], [leg(0, 1, 1.0)]).adjust()
  for w in [1.0, 1.0e-100, 1.0e-165, 1.0e-200, 1.0e-310] {
    let c = fit.contrast([{ point: 1, coefficient: -w, }])
    assert_eq(c.value, -w)
    assert_eq(c.sigma, w)
  }
}

///|
test "an 8192-observation circuit accumulates independent variances" {
  let edges : Array[Shot] = []
  let path : Array[Step] = []
  for i in 0..<8192 {
    edges.push(leg(i % 2, 1 - i % 2, 0.0, s=0.00033))
    path.push({ index: i, reverse: false, })
  }
  let total = Network::new(2, [mark(0, 0.0)], edges).closure(path)
  assert_true((total.sigma / (8192.0.sqrt() * 0.00033) - 1.0).abs() < 1.0e-14)
}

///|
test "equal independent epoch precision scales by square root of sample count" {
  let points : Array[Epoch] = Array::makei(4096, i => {
    time: i.to_double(),
    height: { value: 10.0, sigma: 0.00003, },
  })
  let trend = estimate_trend(points)
  assert_true(
    (trend.reference_height.sigma / (0.00003 / 64.0) - 1.0).abs() < 1.0e-14,
  )
  assert_true((trend.reference_time - 2047.5).abs() < 1.0e-11)
}

///|
test "nested cancellations preserve the last nonzero contribution" {
  let tiny = 1.0e-200
  let terms = [1.0, 1.0e-20, tiny, -1.0e-20, -1.0]
  let steps : Array[Shot] = Array::makei(5, i => leg(i, i + 1, terms[i]))
  let fit = Network::new(6, [mark(0, 0.0)], steps).adjust()
  let simple = Network::new(2, [mark(0, 0.0)], [leg(0, 1, 1.0)]).adjust()
  let result = simple.contrast(
    terms.map(x => Term::{ point: 1, coefficient: x, }),
  )
  assert_eq(result.value, tiny)
  assert_eq(result.sigma, tiny)
  assert_eq(fit.precision().bias_shift(5, terms), tiny)
  assert_eq(balance_route(steps, 0.0, 0.0)[5].correction, -tiny)
  steps.push(leg(5, 0, 0.0))
  let ring = Network::new(6, [mark(0, 0.0)], steps)
  let c = ring.circuits()[0]
  assert_eq(c.result.misclosure, tiny)
  assert_eq(ring.closure(c.steps).misclosure, tiny)
  let book = terms.map(x => Reading::{
    back: x,
    fore: 0.0,
    back_m: 1.0,
    fore_m: 1.0,
  })
  assert_eq(reduce_run(0, 1, book, 1.0).shot.rise, tiny)
}

///|
test "weighted residual and Huber totals retain full-length contributions" {
  let net = Network::new(
    2,
    [mark(0, 0.0), mark(1, 0.0)],
    Array::make(8192, leg(0, 1, 0.00033)),
  )
  let expected = 8192.0 * 0.00033 * 0.00033
  assert_true(
    (net.adjust().precision().diagnose().weighted_sum / expected - 1.0).abs() <
    1.0e-14,
  )
  assert_true((net.robust().objective * 2.0 / expected - 1.0).abs() < 1.0e-14)
}

///|
test "tiny signals in a traverse or repeated readings survive cancellation" {
  for tiny in [1.0e-10, 1.0e-20, 1.0e-35, 1.0e-165] {
    let xs = [1.0, 1.0e-12, tiny, -1.0e-12, -1.0]
    let fixed = [mark(0, 0.0)]
    let path = Array::makei(5, i => leg(i, i + 1, xs[i]))
    let parallel = xs.map(z => leg(0, 1, z))
    let p = Network::new(6, fixed, path).adjust()
    let s = Network::new(2, fixed, parallel).adjust()
    assert_eq(p.height(5), tiny)
    assert_eq(p.precision().difference(0, 5).value, tiny)
    assert_true((s.height(1) * 5.0 / tiny - 1.0).abs() < 1.0e-13)
  }
}

///|
test "leave-one-out can predict a small rise next to a large innovation" {
  let q = Network::new(2, [mark(0, 10.0)], [
      leg(0, 1, 1.0e-12),
      leg(0, 1, 1000000.0),
    ])
    .adjust()
    .precision()
  guard q.omit(1) is Some(row) else { fail("expected a redundant measurement") }
  assert_eq(row.predicted_rise, 1.0e-12)
}

///|
test "reciprocal mean and two-leg route preserve small heights near zero" {
  let a = leg(0, 1, 100.0, s=100.0)
  for y in [99.9999999999999, 100.0, 100.000000000001] {
    let expected = if y == 100.0 {
      0.0
    } else if y < 100.0 {
      5.0e-14
    } else {
      -5.0e-13
    }
    let b = leg(1, 0, y, s=100.0)
    let merged = check_pair(a, b, 3.0)
    assert_true(merged.accepted)
    let route = balance_route([a, { ..b, end: 2, }], 0.0, 0.0)
    let net = Network::new(2, [mark(0, 0.0)], [a, b]).adjust()
    for
      h in [
        merged.merged.rise,
        -check_pair(b, a, 3.0).merged.rise,
        route[1].elevation.value,
        net.height(1),
      ] {
      assert_true(
        (h - expected).abs() <= expected.abs() * 1.0e-14,
        msg="wanted \{expected}, got \{h}",
      )
    }
  }
}

///|
// Weights 9:1 give a mean of 1 m and variance 0.009 mm² in either
// order of the two signs. Adding 0.135² gives exactly 0.165² mm².
test "a cancelling weighted mean preserves the inclusive three sigma boundary" {
  for
    readings in [
      "D,A,B,0.9,0.1\nD,A,B,1.9,0.3", "D,A,B,1.1,0.1\nD,A,B,0.1,0.3", "D,B,A,-1.9,0.3\nD,A,B,0.9,0.1",
    ] {
    let base = "M,A,100\n" + readings
    let first = parse_survey(base)
    for
      (rise, alert) in [
        ("1.000494999", false),
        ("1.000495", true),
        ("1.000495001", true),
        ("0.999505001", false),
        ("0.999505", true),
        ("0.999504999", true),
      ] {
      let last = "D,A,B,\{rise},0.135"
      let combined = parse_survey(base + "\n" + last)
      let report = combined.report(3.0)
      assert_true(
        report.residuals.has_suffix(",\{alert}\n"),
        msg="\{readings} at \{rise}",
      )
      let later = parse_survey("M,A,100\n" + last)
      assert_eq(first.changes(later, 3.0)[1].flagged, alert)
    }
  }
}

///|
test "unrounded reciprocal weights preserve the displacement of a small reading" {
  // A 9:1 mean of -10 and 90 mm is zero. Combining the mean's
  // variance with 0.0162² gives an innovation sigma of 0.0198 mm.
  let before = Network::new(2, [mark(0, 0.0)], [
    leg(0, 1, -0.01, s=0.000012),
    leg(0, 1, 0.09, s=0.000036),
  ])
  let after = Network::new(2, [mark(0, 0.0)], [
    leg(0, 1, 0.0000594, s=0.0000162),
  ])
  let q = before.adjust().precision()
  let delta = q.changes(after.adjust().precision(), 3.0)[1]
  assert_true(delta.flagged)
  assert_true((delta.standardized.unwrap() - 3.0).abs() < 2.0e-15)
  assert_true(q.elevation(1).value.abs() < 1.0e-25)
}
