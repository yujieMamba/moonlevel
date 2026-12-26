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

///|
test "record length excludes LF and CRLF but not trailing spaces" {
  for n in [255, 256, 257] {
    let line = StringBuilder()
    line.write_string("M,A,0")
    for _ in 5..<n {
      line.write_string(" ")
    }
    for nl in ["\n", "\r\n"] {
      let text = line.to_string() + nl + "D,A,B,1,1" + nl
      let ok = try {
        ignore(parse_survey(text).report(3.0))
        true
      } catch {
        TooLarge(_) => false
        other => raise other
      }
      assert_eq(ok, n <= 256)
    }
  }
}

///|
test "only a CR paired with LF is excluded from the row length" {
  let line = StringBuilder()
  line.write_string("M,A,0")
  for _ in 5..<256 {
    line.write_string(" ")
  }
  for ending in ["\r", "\r\r\n"] {
    let rejected = try {
      ignore(parse_survey("D,A,B,0,1\n" + line.to_string() + ending))
      false
    } catch {
      TooLarge(_) => true
      other => raise other
    }
    assert_true(rejected)
  }
}

///|
test "sigma is rounded once after conversion from millimetres" {
  for
    (raw, metres) in [
      ("0.3", 0.0003),
      ("0.036", 0.000036),
      ("0.00123456789012", 0.00000123456789012),
      ("0.001", 0.000001),
      ("100000", 100.0),
    ] {
    let survey = parse_survey("M,A,0\nD,A,B,1,\{raw}")
    assert_eq(survey.network().observations()[0].sigma, metres)
  }
}
