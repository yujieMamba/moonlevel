///|
fn near(a : Double, b : Double) -> Unit raise {
  assert_true((a - b).abs() < 1.0e-8)
}

///|
test "scaled linear system accepts unequal units" {
  let f = factor([[4.0, 2.0], [2.0, 10.0]])
  let x = f.solve([6.0, 12.0])
  near(x[0], 1.0)
  near(x[1], 1.0)
}

///|
test "zero and dependent pivots fail closed" {
  for m in [[[0.0]], [[1.0, 1.0], [1.0, 1.0]]] {
    let bad = try {
      ignore(factor(m))
      false
    } catch {
      _ => true
    }
    assert_true(bad)
  }
}
