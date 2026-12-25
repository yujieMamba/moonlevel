///|
// sqrt(0.6^2 + 0.8^2) = 1 mm. The two inclusive tests face opposite ways.
test "decimal readings preserve inclusive cutoffs and both neighbours" {
  for base in ["0", "1", "2", "57", "255", "999999"] {
    for sign in ["", "-"] {
      for tail in ["00299999", "003", "00300001"] {
        let a = "D,A,B,\{sign}\{base},0.6"
        let b = "D,A,B,\{sign}\{base}.\{tail},0.8"
        let head = "M,A,924567.321\n"
        let before = parse_survey(head + a)
        let after = parse_survey(head + b)
        let alert = tail != "00299999"
        let accept = tail != "00300001"
        for rows in [a + "\n" + b, b + "\n" + a] {
          let table = parse_survey(head + rows)
          let csv = table.report(3.0).residuals
          assert_true(!csv.contains(",\{!alert}\n"), msg=csv)
          let e = table.network().observations()
          let pair = check_pair(
            e[0],
            { ..e[1], start: 1, end: 0, rise: -e[1].rise, },
            3.0,
          )
          assert_eq(pair.accepted, accept)
        }
        assert_eq(before.changes(after, 3.0)[1].flagged, alert)
        assert_eq(after.changes(before, 3.0)[1].flagged, alert)
      }
    }
  }
}

///|
test "decimal controls retain millimetre discrepancies in reports and closure" {
  let book = parse_survey("M,A,900000.125\nM,B,900001.128\nD,A,B,1,1")
  let net = book.network()
  let path = net.closure([{ index: 0, reverse: false, }])
  assert_true((path.standardized + 3.0).abs() < 1.0e-13)
  assert_true((net.check_benchmark(1).standardized + 3.0).abs() < 1.0e-13)
  assert_true(book.report(3.0).residuals.contains(",true\n"))
  let route = balance_route(net.observations(), 900000.125, 900001.128)
  assert_true((route[1].correction - 0.003).abs() < 1.0e-16)
}

///|
test "exact one kilometre field books reach the lower sigma bound in either order" {
  for i in 1..<100 {
    for sign in [1, -1] {
      let book : Array[Reading] = []
      for j in 0..<8 {
        let d = (625 + (if j < 4 { sign } else { -sign }) * i).to_double() /
          10.0
        book.push({ back: 1.0, fore: 1.0, back_m: d, fore_m: d, })
      }
      let run = reduce_run(0, 1, book, 0.001)
      assert_eq(run.distance_m, 1000.0)
      assert_eq(run.shot.sigma, 0.000001)
      let invalid = try {
        ignore(reduce_run(0, 1, book, 0.00099999))
        false
      } catch {
        Invalid(_) => true
        other => raise other
      }
      assert_true(invalid)
    }
  }
}

///|
test "fifty kilometre checks do not depend on grouping long and short sights" {
  for reverse in [true, false] {
    let book : Array[Reading] = []
    for i in 0..<2500 {
      let d = if (i < 1250) == reverse { 8.1 } else { 11.9 }
      book.push({ back: 0.0, fore: 0.0, back_m: d, fore_m: d, })
    }
    let forward = reduce_run(0, 1, book, 1.0)
    assert_eq(forward.distance_m, 50000.0)
    for gap in [0.02999999, 0.03, 0.03000001] {
      book[0] = { ..book[0], back: gap, }
      let back = reduce_run(1, 0, book, 1.0)
      assert_eq(check_pair(forward.shot, back.shot, 3.0).accepted, gap <= 0.03)
    }
  }
}

///|
test "collimation cancellation preserves the pair decision on both sides" {
  for back in [2.06099999, 2.061, 2.06100001] {
    let run = reduce_run(
      0,
      1,
      [{ back, fore: 0.0, back_m: 843.0, fore_m: 157.0, }],
      0.6,
      collimation=3.0,
    )
    let pair = check_pair(run.shot, leg(1, 0, 0.0, s=0.0008), 3.0)
    assert_eq(pair.accepted, back <= 2.061)
    if back == 2.061 {
      assert_eq(run.shot.rise, 0.003)
    }
  }
}
