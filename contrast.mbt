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
  let corrections = Array::make(self.network.count, 0.0)
  for term in terms {
    check_point(term.point, self.network.count)
    guard term.coefficient.is_finite() && term.coefficient.abs() <= 1000000.0 else {
      raise Invalid("contrast coefficient")
    }
    accumulate(weights, corrections, term.point, term.coefficient)
  }
  let mut high = 0.0
  let mut low = 0.0
  let rhs = Array::make(self.system.scale.length(), 0.0)
  for p, coefficient in weights {
    let (w, dw) = two_sum(coefficient, corrections[p])
    let h = self.elevations[p]
    let (sum, error) = two_sum(high, w * h)
    high = sum
    low += error + product_tail(w, h) + w * self.tails[p] + dw * h
    let i = self.free[p]
    if i >= 0 {
      rhs[i] = w * self.system.scale[i]
    }
  }
  let value = high + low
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

///|
// Split bounded binary64 factors at 27 bits to recover product roundoff
// before subtracting two large, nearly identical weighted elevations.
fn product_tail(a : Double, b : Double) -> Double {
  let x = 134217729.0 * a
  let y = 134217729.0 * b
  let ah = x - (x - a)
  let bh = y - (y - b)
  let al = a - ah
  let bl = b - bh
  ah * bh - a * b + ah * bl + al * bh + al * bl
}
