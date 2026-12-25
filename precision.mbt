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
  inverse : Array[Array[Double]]
  remainder : Array[Array[Double]]
  critical : Array[Bool]
}

///|
pub fn Solution::precision(self : Solution) -> Precision raise LevelError {
  let count = self.system.scale.length()
  let inverse = square(count)
  let remainder = square(count)
  for i in 0..<count {
    let rhs = Array::make(count, 0.0)
    rhs[i] = 1.0
    let column = self.system.solve(rhs)
    guard column[i] > 0.0 else { raise Numeric("invalid covariance diagonal") }
    inverse[i] = column
    // A short leg on a long shared path can disappear in rounded inverse
    // entries. Refine A x = e_i in edge space and retain each low part.
    let tail = remainder[i]
    for _ in 0..<2 {
      let error = Array::make(count, 0.0)
      let low = Array::make(count, 0.0)
      error[i] = 1.0
      for e in self.network.edges {
        let a = self.free[e.start]
        let b = self.free[e.end]
        let x = if a < 0 { 0.0 } else { column[a] }
        let y = if b < 0 { 0.0 } else { column[b] }
        let dx = if a < 0 { 0.0 } else { tail[a] }
        let dy = if b < 0 { 0.0 } else { tail[b] }
        let current = (y - x + (dy - dx)) / (e.sigma * e.sigma)
        if a >= 0 {
          accumulate(error, low, a, current)
        }
        if b >= 0 {
          accumulate(error, low, b, -current)
        }
      }
      for j in 0..<count {
        error[j] += low[j]
      }
      let delta = self.system.solve(error)
      for j in 0..<count {
        let (hi, lo) = two_sum(column[j], delta[j] + tail[j])
        column[j] = hi
        tail[j] = lo
      }
    }
  }
  let critical = Array::make(self.network.edges.length(), false)
  for line in self.network.critical_lines() {
    critical[line.index] = true
  }
  { solution: self, inverse, remainder, critical, }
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
    self.inverse[i.max(j)][i.min(j)]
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
    return if k < 0 { 0.0 } else { self.inverse[i][k] }
  }
  if k < 0 {
    return -self.inverse[i][j]
  }
  self.inverse[i][k] -
  self.inverse[i][j] +
  (self.remainder[i][k] - self.remainder[i][j])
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
