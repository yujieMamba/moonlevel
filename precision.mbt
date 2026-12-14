///|
pub(all) struct Estimate {
  value : Double
  sigma : Double
}

///|
/// Covariance uses the supplied absolute standard deviations. Fixed marks
/// are exact, so their rows and columns are zero.
pub struct Precision {
  priv solution : Solution
  priv inverse : Array[Array[Double]]
}

///|
pub fn Solution::precision(self : Solution) -> Precision raise LevelError {
  let count = self.system.scale.length()
  let inverse = square(count)
  let rhs = Array::make(count, 0.0)
  for i in 0..<count {
    rhs[i] = 1.0
    let column = self.system.solve(rhs)
    rhs[i] = 0.0
    guard column[i] > 0.0 else { raise Numeric("invalid covariance diagonal") }
    for j in 0..<(i + 1) {
      inverse[i][j] = column[j]
      inverse[j][i] = column[j]
    }
  }
  { solution: self, inverse, }
}

///|
pub fn Precision::covariance(
  self : Precision,
  a : Int32,
  b : Int32,
) -> Double raise LevelError {
  let s = self.solution
  check_point(a, s.network.count)
  check_point(b, s.network.count)
  let i = s.free[a]
  let j = s.free[b]
  if i < 0 || j < 0 {
    0.0
  } else {
    self.inverse[i][j]
  }
}

///|
pub fn Precision::elevation(
  self : Precision,
  p : Int32,
) -> Estimate raise LevelError {
  { value: self.solution.height(p), sigma: self.covariance(p, p).sqrt(), }
}

///|
pub fn Precision::difference(
  self : Precision,
  a : Int32,
  b : Int32,
) -> Estimate raise LevelError {
  let value = self.solution.height(b) - self.solution.height(a)
  if a == b {
    return { value, sigma: 0.0, }
  }
  let diagonal = self.covariance(a, a) + self.covariance(b, b)
  let variance = diagonal - 2.0 * self.covariance(a, b)
  // Subtracting nearly equal moments loses the short leg's variance.
  if variance <= 1.0e-7 * diagonal {
    return self.solution.contrast([
      { point: b, coefficient: 1.0, },
      { point: a, coefficient: -1.0, },
    ])
  }
  { value, sigma: variance.sqrt(), }
}
