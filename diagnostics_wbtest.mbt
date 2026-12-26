///|
test "bridges cannot be tested and parallel residuals share redundancy" {
  let d = Network::new(3, [mark(0, 0.0)], [
      leg(0, 1, 1.0),
      leg(0, 1, 5.0),
      leg(1, 2, 2.0),
    ])
    .adjust()
    .precision()
    .diagnose()
  near(d.weighted_sum, 8.0)
  near(d.rows[0].redundancy, 0.5)
  assert_eq(d.rows[2].standardized, None)
  assert_eq(d.flagged(2.0), [0, 1])
}

///|
test "tree has no posterior scale estimate" {
  let d = Network::new(2, [mark(0, 10.0)], [leg(0, 1, 1.0)])
    .adjust()
    .precision()
    .diagnose()
  assert_eq(d.unit_sigma, None)
}

///|
test "parallel shots at an inclusive cutoff agree in either order and direction" {
  // Integer right triangles in binary units: gap = 3 * hypot(s1, s2).
  for i in 2..<200 {
    let n = i.to_double()
    let first = leg(0, 1, 0.0, s=2.0 * n / 32768.0)
    let b = (n * n - 1.0) / 32768.0
    let gap = 3.0 * (n * n + 1.0) / 32768.0
    for edges in [[first, leg(0, 1, gap, s=b)], [leg(1, 0, -gap, s=b), first]] {
      let d = Network::new(2, [mark(0, 100.0)], edges)
        .adjust()
        .precision()
        .diagnose()
      for cutoff in [3.0, 3.0 - 1.0e-10] {
        assert_eq(d.flagged(cutoff).length(), 2, msg="n=\{i}, cutoff=\{cutoff}")
      }
      assert_eq(d.flagged(3.0 + 1.0e-10).length(), 0)
    }
  }
}

///|
test "the decimal survey report flags both observations on the boundary" {
  let survey = parse_survey("M,A,100\nD,A,B,0,0.064\nD,A,B,0.003075,1.023")
  let rows = survey.report(3.0).residuals.split("\n").to_array()
  assert_true(rows[1].has_suffix(",true"))
  assert_true(rows[2].has_suffix(",true"))
}

///|
test "the same subcritical innovation cannot produce opposing CSV decisions" {
  for
    (a, b, sigma) in [
      ("128", "128.000015", "0.00400000001"),
      ("600000", "600000.000015", "0.004000009"),
    ] {
    let first = "D,A,B,\{a},0.003"
    let second = "D,A,B,\{b},\{sigma}"
    for rows in [first + "\n" + second, second + "\n" + first] {
      let survey = parse_survey("M,A,0\n\{rows}")
      assert_eq(
        survey.network().adjust().precision().diagnose().flagged(3.0).length(),
        0,
      )
      assert_false(survey.report(3.0).residuals.contains(",true\n"))
    }
  }
}

///|
test "computed predictions are not additional sources of input rounding" {
  for (a, c) in [("900000", "899999.000039"), ("1", "0.000039")] {
    let t = parse_survey(
      "M,A,0\nD,A,B,\{a},0.003000033\nD,A,C,\{c},0.004000044\nD,B,C,-1.0000000004,0.012000132",
    )
    // One condition: |misclosure| / sigma = 0.0390004 / 0.013000143 < 3.
    let d = t.network().adjust().precision().diagnose()
    for row in d.rows {
      near(row.standardized.unwrap().abs(), 0.0390004 / 0.013000143)
    }
    assert_eq(d.flagged(3.0), [])
    assert_eq(d.flagged(2.99999), [0, 1, 2])
    assert_false(t.report(3.0).residuals.contains(",true"))
  }
}

///|
test "a common shift of parallel decimal shots never widens the alert band" {
  for base in ["900000", "0"] {
    let t = parse_survey(
      "M,A,0\nD,A,B,\{base},0.003200128\nD,A,B,\{base}.000012004,0.00300012\nD,A,B,\{base}.000011994,0.00400016",
    )
    let d = t.network().adjust().precision().diagnose()
    assert_true(d.rows[0].standardized.unwrap().abs() < 2.99999)
    assert_false(d.flagged(3.0).contains(0))
  }
}

///|
// The two merged rises differ by 1800/17 micrometres. Their combined
// sigma is 600/17 micrometres, so both residuals have exactly |z| = 3.
test "independent or benchmark-sharing observations cannot change pooled alerts" {
  for delta in [0.0, -1.0e-9, 1.0e-9] {
    let a = check_pair(
      leg(0, 1, 1.0001, s=0.000024),
      leg(1, 0, -1.0001, s=0.000045),
      3.0,
    )
    let b = check_pair(
      leg(0, 1, 1.000236 + delta, s=0.000032),
      leg(1, 0, -1.0001, s=0.000060),
      3.0,
    )
    assert_true(a.accepted && b.accepted)
    for shots in [[a.merged, b.merged], [b.merged, a.merged]] {
      for other in [2, 0, 1] {
        let marks = if other == 2 {
          [mark(0, 0.0), mark(2, 20.0)]
        } else {
          [mark(0, 0.0)]
        }
        let count = if other == 2 { 4 } else { 3 }
        let data = shots.copy()
        for _ in 0..<3 {
          data.push(leg(other, count - 1, 0.0, s=0.001))
          let q = Network::new(count, marks, data)
            .adjust()
            .precision()
            .diagnose()
          assert_eq(q.flagged(3.0), if delta < 0.0 { [] } else { [0, 1] })
        }
      }
    }
  }
}
