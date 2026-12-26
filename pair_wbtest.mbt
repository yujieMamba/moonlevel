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

///|
test "pooled and raw surveys agree just below, at and above the alarm in either direction" {
  for
    (a, b, s1, s2, center, step, sigma) in [
      (1.928, -1.930, 0.004, 0.004, 1929000, 9000, 0.001),
      (3.388, -3.413, 0.006, 0.008, 3397000, 24000, 0.0064),
    ] {
    let forward = leg(0, 1, a, s=s1)
    let backward = leg(1, 0, b, s=s2)
    let pair = check_pair(forward, backward, 3.0)
    assert_true(pair.accepted && pair.can_insert())
    let marks = [mark(0, 100.0)]
    let raw = Network::new(2, marks, [forward, backward]).adjust().precision()
    let pooled = Network::new(2, marks, [pair.merged]).adjust().precision()
    for sign in [-1, 1] {
      for offset in [-1, 0, 1] {
        let ticks = center + sign * (step + offset)
        let later = leg(0, 1, ticks.to_double() / 1000000.0, s=sigma)
        let next = Network::new(2, marks, [later]).adjust().precision()
        assert_eq(raw.changes(next, 3.0)[1].flagged, offset >= 0)
        assert_eq(pooled.changes(next, 3.0)[1].flagged, offset >= 0)
        let diagnostics = Network::new(2, marks, [pair.merged, later])
          .adjust()
          .precision()
          .diagnose()
        assert_eq(
          diagnostics.flagged(3.0).length(),
          if offset >= 0 {
            2
          } else {
            0
          },
        )
      }
    }
    assert_eq(pair.merged.rise, center.to_double() / 1000000.0)
    assert_eq(check_pair(backward, forward, 3.0).merged.rise, -pair.merged.rise)
  }
}

///|
test "two repeating pooled fractions preserve an inclusive displacement decision" {
  // Both pairs have weights 16:1. Their common 0.0002/17 term cancels.
  let marks = [mark(0, 100.0)]
  let a = check_pair(
      leg(0, 1, 1.0, s=0.0001),
      leg(1, 0, -1.0002, s=0.0004),
      3.0,
    ).merged
  let first = Network::new(2, marks, [a]).adjust().precision()
  for
    (outward, back, alarm) in [
      (1.00119999, -1.00139999, false),
      (1.0012, -1.0014, true),
      (1.00120001, -1.00140001, true),
    ] {
    let b = check_pair(
        leg(0, 1, outward, s=0.0004),
        leg(1, 0, back, s=0.0016),
        3.0,
      ).merged
    let next = Network::new(2, marks, [b]).adjust().precision()
    assert_eq(first.changes(next, 3.0)[1].flagged, alarm)
    assert_eq(next.changes(first, 3.0)[1].flagged, alarm)
    let diag = Network::new(2, marks, [a, b]).adjust().precision().diagnose()
    assert_eq(diag.flagged(3.0).length(), if alarm { 2 } else { 0 })
    assert_false(first.changes(next, 3.0001)[1].flagged)
    assert_eq(diag.flagged(3.0001).length(), 0)
  }
}

///|
test "the lower bound includes pooled field variances of exactly one square micrometre" {
  let forward = reduce_run(
      0,
      1,
      [{ back: 1.0, fore: 1.0, back_m: 735.3515625, fore_m: 735.3515625, }],
      0.002,
    ).shot
  for d in [150.5999995, 150.6, 150.6000005] {
    let backward = reduce_run(
        1,
        0,
        [{ back: 1.0, fore: 1.0, back_m: d, fore_m: d, }],
        0.002,
      ).shot
    let pair = check_pair(forward, backward, 3.0)
    assert_eq(pair.can_insert(), d >= 150.6)
    if d == 150.6 {
      assert_eq(pair.merged.sigma, 0.000001)
    }
  }
}

///|
test "opposite recurring collimation corrections cancel at the pair cutoff" {
  let a = reduce_run(
    0,
    1,
    [{ back: 2.5, fore: 0.5, back_m: 501.0, fore_m: 499.0, }],
    0.6,
    collimation=1.0 / 30.0,
  )
  for end in [2.50299999, 2.503, 2.50300001] {
    let b = reduce_run(
      1,
      0,
      [{ back: 0.5, fore: end, back_m: 499.0, fore_m: 501.0, }],
      0.8,
      collimation=1.0 / 30.0,
    )
    assert_eq(check_pair(a.shot, b.shot, 3.0).accepted, end <= 2.503)
  }
}
