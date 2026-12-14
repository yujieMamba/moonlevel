///|
pub(all) struct Term {
  point : Int32
  coefficient : Double
}

///|
/// Propagate any bounded linear combination of heights, including repeated
/// station references. Evaluate the variance as a scaled triangular norm.
pub fn Solution::contrast(
  self : Solution,
  terms : Array[Term],
) -> Estimate raise LevelError {
  guard terms.length() > 0 && terms.length() <= 4096 else {
    raise Invalid("contrast length")
  }
  let weights = Array::make(self.network.count, 0.0)
  for term in terms {
    check_point(term.point, self.network.count)
    guard term.coefficient.is_finite() && term.coefficient.abs() <= 1000000.0 else {
      raise Invalid("contrast coefficient")
    }
    weights[term.point] += term.coefficient
  }
  let mut value = 0.0
  let rhs = Array::make(self.system.scale.length(), 0.0)
  for p, w in weights {
    value += w * self.elevations[p]
    let i = self.free[p]
    if i >= 0 {
      rhs[i] = w * self.system.scale[i]
    }
  }
  let mut variance = 0.0
  for i in 0..<rhs.length() {
    let row = self.system.lower[i]
    let mut x = rhs[i]
    for j in 0..<i {
      x -= row[j] * rhs[j]
    }
    rhs[i] = x / row[i]
    variance += rhs[i] * rhs[i]
  }
  guard variance.is_finite() && value.is_finite() else {
    raise Numeric("contrast overflow")
  }
  { value, sigma: variance.sqrt(), }
}
