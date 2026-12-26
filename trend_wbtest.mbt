///|
test "independent epoch trend centers time and propagates rate uncertainty" {
  let observations : Array[Epoch] = [
    { time: 2024.0, height: { value: 8.0, sigma: 1.0, }, },
    { time: 2025.0, height: { value: 6.0, sigma: 0.5, }, },
    { time: 2026.0, height: { value: 4.0, sigma: 1.0, }, },
  ]
  let t = estimate_trend(observations)
  near(t.rate.value, -2.0)
  near(t.reference_time, 2025.0)
  near(t.predict(2027.0).value, 2.0)
  near(t.predict(2027.0).sigma, (2.0 + 1.0 / 6.0).sqrt())
  observations[2] = observations[1]
  let bad = try {
    ignore(estimate_trend(observations))
    false
  } catch {
    _ => true
  }
  assert_true(bad)
}

///|
test "moving the time origin preserves fitted heights at observations and between them" {
  for t in [0.0, 999999999746.0, -1000000000000.0] {
    for last in [false, true] {
      let a = if last { 0.000002 } else { 0.000001 }
      let b = if last { 0.000001 } else { 0.000002 }
      let fit = estimate_trend([
        { time: t, height: { value: 100.0, sigma: a, }, },
        { time: t + 254.0, height: { value: 200.0, sigma: b, }, },
      ])
      for dx in [0.0, 127.0, 254.0] {
        let x = dx / 254.0
        let expected = 100.0 + 100.0 * x
        let p = fit.predict(t + dx)
        assert_true(
          (p.value - expected).abs() < 1.0e-11,
          msg="t=\{t}, dx=\{dx}, prediction=\{p.value}",
        )
        let sigma = ((1.0 - x) * (1.0 - x) * a * a + x * x * b * b).sqrt()
        assert_true((p.sigma / sigma - 1.0).abs() < 1.0e-6)
      }
      assert_true(
        (fit.reference_height.value -
        100.0 -
        (fit.reference_time - t) * 100.0 / 254.0).abs() <
        1.0e-11,
      )
    }
  }
}

///|
test "a steep exact line does not report spurious weighted scatter" {
  for h in [10.0, 1000000.0, 1000000000.0] {
    let series : Array[Epoch] = [
      { time: 0.0, height: { value: -h, sigma: 1.0e-10, }, },
      { time: 37.0, height: { value: h, sigma: 3.0e-10, }, },
    ]
    let fit = Some(estimate_trend(series)) catch {
      Numeric(_) if h > 1000000.0 => None
      other => raise other
    }
    if fit is Some(t) {
      assert_true(t.weighted_sum < 1.0e-18, msg="h=\{h} sum=\{t.weighted_sum}")
      for e in series {
        assert_true(
          (t.predict(e.time).value - e.height.value).abs() <= e.height.sigma,
        )
      }
    }
  }
}

///|
test "refining a noisy trend keeps the nonzero weighted scatter" {
  // Weights 1,4,1 give a mean of 31/6 and residuals 1/3,-1/6,1/3.
  let t = 999999999996.0
  let fit = estimate_trend([
    { time: t, height: { value: 2.0, sigma: 1.0, }, },
    { time: t + 2.0, height: { value: 5.0, sigma: 0.5, }, },
    { time: t + 4.0, height: { value: 9.0, sigma: 1.0, }, },
  ])
  near(fit.rate.value, 7.0 / 4.0)
  near(fit.reference_height.value, 31.0 / 6.0)
  near(fit.weighted_sum, 1.0 / 3.0)
  near(fit.predict(t).sigma, (2.0 / 3.0).sqrt())
}

///|
test "symmetric epoch weights isolate endpoint drift from the middle height" {
  for end in [1.0e-7, -1.0e-7, 1.0e-8] {
    let line = estimate_trend([
      { time: 0.0, height: { value: 0.0, sigma: 2.0e-10, }, },
      { time: 1.0, height: { value: 1.0e9, sigma: 1.0e-10, }, },
      { time: 2.0, height: { value: end, sigma: 2.0e-10, }, },
    ])
    assert_true((line.rate.value - end / 2.0).abs() < 1.0e-18)
  }
}
