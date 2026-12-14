///|
/// Jacobi scaling followed by an in-place Cholesky factorization of the
/// scaled system. All callers supply a square, symmetric normal matrix.
priv struct Factor {
  lower : Array[Array[Double]]
  scale : Array[Double]
}

///|
fn square(n : Int32) -> Array[Array[Double]] {
  Array::makei(n, _ => Array::make(n, 0.0))
}

///|
fn factor(matrix : Array[Array[Double]]) -> Factor raise LevelError {
  let n = matrix.length()
  let scale = Array::make(n, 0.0)
  for i in 0..<n {
    let d = matrix[i][i]
    guard d.is_finite() && d > 0.0 else { raise Numeric("missing weight") }
    scale[i] = 1.0 / d.sqrt()
  }
  for i in 0..<n {
    for j in 0..<(i + 1) {
      let mut x = matrix[i][j] * scale[i] * scale[j]
      for k in 0..<j {
        x -= matrix[i][k] * matrix[j][k]
      }
      if i == j {
        guard x > 1.0e-12 && x.is_finite() else {
          raise Numeric("ill-conditioned datum")
        }
        matrix[i][j] = x.sqrt()
      } else {
        matrix[i][j] = x / matrix[j][j]
      }
    }
  }
  { lower: matrix, scale, }
}

///|
fn Factor::solve(
  self : Factor,
  b : Array[Double],
) -> Array[Double] raise LevelError {
  let n = b.length()
  let y = Array::make(n, 0.0)
  for i in 0..<n {
    let mut v = b[i] * self.scale[i]
    for k in 0..<i {
      v -= self.lower[i][k] * y[k]
    }
    y[i] = v / self.lower[i][i]
  }
  for i = n - 1; i >= 0; i = i - 1 {
    let mut v = y[i]
    for k in (i + 1)..<n {
      v -= self.lower[k][i] * y[k]
    }
    y[i] = v / self.lower[i][i]
  }
  for i in 0..<n {
    y[i] *= self.scale[i]
    guard y[i].is_finite() else { raise Numeric("non-finite solution") }
  }
  y
}
