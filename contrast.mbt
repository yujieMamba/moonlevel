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
  let weights = Array::makei(self.network.count, _ => LevelSum::new())
  for term in terms {
    check_point(term.point, self.network.count)
    guard term.coefficient.is_finite() && term.coefficient.abs() <= 1000000.0 else {
      raise Invalid("contrast coefficient")
    }
    weights[term.point].add(term.coefficient)
  }
  let estimate = LevelSum::new()
  let rhs = Array::make(self.system.scale.length(), 0.0)
  let mut maximum = 0.0
  for p, coefficient in weights {
    let w = coefficient.value()
    // Large terms can cancel between different stations too.
    estimate.add_scaled(self.levels[p], coefficient.high)
    for x in coefficient.parts {
      estimate.add_scaled(self.levels[p], x)
    }
    let i = self.free[p]
    if i >= 0 {
      rhs[i] = w
      maximum = maximum.max(w.abs())
    }
  }
  let value = estimate.value()
  // The standard deviation can be representable even when its square is
  // not. Normalize before multiplying by the matrix scale, not afterwards.
  let unit = if maximum > 0.0 && maximum < 1.0e-100 { maximum } else { 1.0 }
  let variance = LevelSum::new()
  for i in 0..<rhs.length() {
    let row = self.system.lower[i]
    let mut x = rhs[i] / unit * self.system.scale[i]
    for j in 0..<i {
      x -= row[j] * rhs[j]
    }
    rhs[i] = x / row[i]
    variance.add(rhs[i] * rhs[i])
  }
  let sigma = variance.value().sqrt() * unit
  guard sigma.is_finite() && value.is_finite() else {
    raise Numeric("contrast overflow")
  }
  guard sigma > 0.0 || maximum == 0.0 else {
    raise Numeric("contrast uncertainty underflow")
  }
  { value, sigma, }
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
