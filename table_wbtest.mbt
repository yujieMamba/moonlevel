///|
test "field interchange uses millimetres for precision only" {
  let data = parse_survey(
    "# run\r\nM, BM-1, 23.0\r\nD, BM-1, X, -2.125, 3.25\n",
  )
  let p = data.network().adjust().precision().elevation(data.station("X"))
  near(p.value, 20.875)
  near(p.sigma, 0.00325)
  assert_eq(data.stations(), ["BM-1", "X"])
}

///|
test "malformed field rows and exotic numbers fail" {
  for
    line in [
      "M,b,1", "D,a,b,0,0", "D,a,b,1.2.3,1", "D,a,b,1e9,1", "D,a,b,NaN,1", "D,a,b,1.,2",
      "D,a,b,1,1,2", "D,a,=foo,1,2", "D,a,b,+,2",
    ] {
    let bad = try {
      ignore(parse_survey("M,a,1\n" + line))
      false
    } catch {
      _ => true
    }
    assert_true(bad)
  }
}
