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
