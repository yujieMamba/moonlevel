///|
test "calibration depends on signed sight imbalance" {
  let run = reduce_run(
    0,
    1,
    [
      { back: 2.0, fore: 1.0, back_m: 60.0, fore_m: 40.0, },
      { back: 1.4, fore: 1.0, back_m: 45.0, fore_m: 55.0, },
    ],
    2.0,
    collimation=0.2,
  )
  near(run.shot.rise, 1.398)
  near(run.shot.sigma, 0.002 * 0.2.sqrt())
  near(run.imbalance_m, 10.0)
  near(run.max_imbalance_m, 20.0)
}

///|
test "empty field book fails" {
  let bad = try {
    ignore(reduce_run(0, 1, [], 1.0))
    false
  } catch {
    _ => true
  }
  assert_true(bad)
}

///|
test "field reduction retains small corrections between opposite readings" {
  let tiny = 1.0 / 34359738368.0
  let rows : Array[Reading] = [
    { back: 900000.0, fore: 0.0, back_m: 1.0, fore_m: 1.0, },
    { back: tiny, fore: 0.0, back_m: 1.0, fore_m: 1.0, },
    { back: 0.0, fore: 900000.0, back_m: 1.0, fore_m: 1.0, },
  ]
  let run = reduce_run(0, 1, rows, 1.0)
  assert_eq(run.shot.rise, tiny)
  assert_eq(run.turns[2], tiny)
}
