///|
pub(all) struct Estimate {
  value : Double
  sigma : Double
}

///|
/// Covariance uses the supplied absolute standard deviations. Fixed marks
/// are exact, so their rows and columns are zero.
struct Precision {
  solution : Solution
  inverse : Array[Array[LevelSum]]
  critical : Array[Bool]
}

///|
pub fn Solution::precision(self : Solution) -> Precision raise LevelError {
  let count = self.system.scale.length()
  let inverse = []
  let zero = LevelSum::new()
  for i in 0..<count {
    let rhs = Array::make(count, 0.0)
    rhs[i] = 1.0
    let column = self.system.response(rhs)
    // Each column is the potential under a unit load. A short series leg
    // after a weak stem can be over twenty orders smaller than that common
    // potential. Retain the entire expansion through edge differencing and
    // verify current balance, not just the total variance budget.
    for pass in 0..<4 {
      let error = Array::make(count, 0.0)
      let low = Array::make(count, 0.0)
      error[i] = 1.0
      for e in self.network.edges {
        let a = self.free[e.start]
        let b = self.free[e.end]
        let x = if a < 0 { zero } else { column[a] }
        let y = if b < 0 { zero } else { column[b] }
        let current = y.minus(x).value() / (e.sigma * e.sigma)
        if a >= 0 {
          accumulate(error, low, a, current)
        }
        if b >= 0 {
          accumulate(error, low, b, -current)
        }
      }
      let mut defect = 0.0
      for j in 0..<count {
        error[j] += low[j]
        defect += error[j].abs()
      }
      if defect <= 1.0e-13 {
        break
      }
      guard pass < 3 else { raise Numeric("unbalanced covariance response") }
      let delta = self.system.response(error)
      for j in 0..<count {
        column[j].add_scaled(delta[j], 1.0)
      }
    }
    guard column[i].value() > 0.0 else {
      raise Numeric("invalid covariance diagonal")
    }
    inverse.push(column)
  }
  let critical = Array::make(self.network.edges.length(), false)
  for line in self.network.critical_lines() {
    critical[line.index] = true
  }
  { solution: self, inverse, critical, }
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
    self.inverse[i.max(j)][i.min(j)].value()
  }
}

///|
// Covariance of station p with the directed rise a -> b. Use both
// entries from one refined solve, not two independently rounded columns.
fn Precision::coupling(
  self : Precision,
  p : Int32,
  a : Int32,
  b : Int32,
) -> Double {
  let i = self.solution.free[p]
  if i < 0 {
    return 0.0
  }
  let j = self.solution.free[a]
  let k = self.solution.free[b]
  if j < 0 {
    return if k < 0 { 0.0 } else { self.inverse[i][k].value() }
  }
  if k < 0 {
    return -self.inverse[i][j].value()
  }
  self.inverse[i][k].minus(self.inverse[i][j]).value()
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
  check_point(a, self.solution.network.count)
  check_point(b, self.solution.network.count)
  let value = self.solution.gap(a, b).value()
  if a == b {
    return { value, sigma: 0.0, }
  }
  let diagonal = self.covariance(a, a) + self.covariance(b, b)
  let variance = self.coupling(b, a, b) - self.coupling(a, a, b)
  // Subtracting nearly equal moments loses the short leg's variance.
  if variance <= 1.0e-7 * diagonal {
    let propagated = self.solution.contrast([
      { point: b, coefficient: 1.0, },
      { point: a, coefficient: -1.0, },
    ])
    return { value, sigma: propagated.sigma, }
  }
  { value, sigma: variance.sqrt(), }
}
