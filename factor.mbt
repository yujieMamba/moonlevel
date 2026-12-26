///|
/// Jacobi scaling followed by an in-place Cholesky factorization of the
/// scaled system. All callers supply a square, symmetric normal matrix.
priv struct Factor {
  lower : Array[Array[Double]]
  scale : Array[Double]
  pivots : Array[Double]
  ground : Array[Double]
}

///|
fn square(n : Int32) -> Array[Array[Double]] {
  Array::makei(n, _ => Array::make(n, 0.0))
}

///|
// Only the lower triangle is needed by Cholesky. Use the entry opposite
// each off-diagonal to carry roundoff from parallel shots and elimination.
fn add_lower(
  matrix : Array[Array[Double]],
  row : Int32,
  col : Int32,
  term : Double,
) -> Unit {
  let (hi, lo) = two_sum(matrix[row][col], term)
  matrix[row][col] = hi
  matrix[col][row] += lo
}

///|
fn factor(
  matrix : Array[Array[Double]],
  ground? : Array[Double],
) -> Factor raise LevelError {
  let n = matrix.length()
  let scale = Array::make(n, 0.0)
  for i in 0..<n {
    let d = matrix[i][i]
    guard d.is_finite() && d > 0.0 else { raise Numeric("missing weight") }
    scale[i] = 1.0 / d.sqrt()
  }
  // Row sums of a grounded Laplacian are the weights to exact controls.
  // Propagate them separately through the Schur complement. Reconstructing
  // a pivot from positive weights avoids subtracting two huge diagonals.
  let anchors = match ground {
    Some(g) => g
    None => {
      let sums = Array::makei(n, i => matrix[i].fold(init=0.0, (a, b) => a + b))
      for i in 0..<n {
        for j in (i + 1)..<n {
          matrix[i][j] = 0.0
        }
      }
      sums
    }
  }
  let pivots = Array::make(n, 0.0)
  let lost = Array::make(n, 0.0)
  for i in 0..<n {
    anchors[i] += lost[i]
    let total = LevelSum::new(initial=anchors[i])
    for j in (i + 1)..<n {
      matrix[j][i] += matrix[i][j]
      total.add(-matrix[j][i])
    }
    let pivot = total.value()
    guard pivot * scale[i] * scale[i] > 1.0e-12 && pivot.is_finite() else {
      raise Numeric("ill-conditioned datum")
    }
    pivots[i] = pivot
    let root = pivot.sqrt()
    matrix[i][i] = root * scale[i]
    // Keep column i unscaled until all trailing entries have been updated.
    for j in (i + 1)..<n {
      if matrix[j][i] == 0.0 {
        continue
      }
      let ratio = matrix[j][i] / pivot
      accumulate(anchors, lost, j, -ratio * anchors[i])
      for k in (i + 1)..<j {
        add_lower(matrix, j, k, -ratio * matrix[k][i])
      }
    }
    for j in (i + 1)..<n {
      // The correction in this upper entry was already consumed. Save
      // the reduced conductance for difference-preserving substitution.
      matrix[i][j] = -matrix[j][i]
      matrix[j][i] = matrix[j][i] / root * scale[j]
    }
  }
  { lower: matrix, scale, pivots, ground: anchors, }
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

///|
// Solve using the same elimination, but reconstruct each potential relative
// to its strongest remaining neighbour (or ground). Summing absolute
// potentials first would lose a tiny voltage drop on a high-weight edge.
fn Factor::response(self : Factor, rhs : Array[Double]) -> Array[LevelSum] {
  let n = rhs.length()
  let load = rhs.copy()
  let low = Array::make(n, 0.0)
  let x = Array::makei(n, _ => LevelSum::new())
  let ground = LevelSum::new()
  for i in 0..<n {
    load[i] += low[i]
    for j in (i + 1)..<n {
      let g = self.lower[i][j]
      if g != 0.0 {
        accumulate(load, low, j, load[i] * (g / self.pivots[i]))
      }
    }
  }
  for i = n - 1; i >= 0; i = i - 1 {
    let mut base = ground
    let mut best = self.ground[i]
    for j in (i + 1)..<n {
      if self.lower[i][j] > best {
        best = self.lower[i][j]
        base = x[j]
      }
    }
    let flow = LevelSum::new(initial=load[i])
    flow.add(-self.ground[i] * base.value())
    for j in (i + 1)..<n {
      let g = self.lower[i][j]
      if g != 0.0 {
        flow.add(g * x[j].minus(base).value())
      }
    }
    x[i] = base.copy()
    x[i].add(flow.value() / self.pivots[i])
  }
  x
}
