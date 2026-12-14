///|
test "named result tables retain rows and mark untestable lines" {
  let t = parse_survey("M,A,5\nD,A,B,2,1\nD,A,B,2,1\nD,B,C,3,1").report(3.0)
  assert_true(t.heights.contains("A,true,"))
  assert_true(t.residuals.contains("2,B,C,"))
  assert_true(t.residuals.contains(",,false"))
  assert_true(t.checks.contains("\n1,2,"))
}
