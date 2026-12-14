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
