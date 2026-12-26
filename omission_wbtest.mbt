///|
test "leave one out distinguishes datum loss from a check shot" {
  let q = Network::new(3, [mark(0, 0.0)], [
      leg(0, 1, 1.0),
      leg(0, 1, 3.0),
      leg(1, 2, 2.0),
    ])
    .adjust()
    .precision()
  guard q.omit(1) is Some(row) else { fail("check shot") }
  near(row.predicted_rise, 1.0)
  near(row.innovation, 2.0)
  near(row.largest_shift, 1.0)
  assert_true(q.omit(2) is None)
}

///|
test "large innovations near a leverage cutoff agree with refitting" {
  for noise in [0.00009935, 0.000091, 0.000083] {
    for small in [2.0, -5.0, 25.0] {
      let net = Network::new(2, [mark(0, 0.0)], [
        leg(0, 1, 1000000.0, s=0.000001),
        leg(0, 1, small, s=noise),
      ])
      guard net.adjust().precision().omit(0) is Some(deletion) else {
        fail("redundant")
      }
      assert_eq(deletion.predicted_rise, small)
    }
  }
}
