///|
struct Solution {
  network : Network
  levels : Array[LevelSum]
  free : Array[Int32]
  system : Factor
}

///|
/// Seed each free point from a measured path to a benchmark. Solving only
/// for corrections avoids multiplying absolute datum heights by large weights.
fn Network::seed(self : Network) -> Array[LevelSum] {
  let graph = self.adjacency()
  let h = Array::makei(self.count, _ => LevelSum::new())
  let known = Array::make(self.count, false)
  let queue = []
  for i, m in self.control {
    if m is Some(x) {
      known[i] = true
      h[i].add_reading(x)
      queue.push(i)
    }
  }
  let mut head = 0
  while head < queue.length() {
    let p = queue[head]
    head += 1
    for link in graph[p] {
      if !known[link.other] {
        let e = self.edges[link.index]
        h[link.other] = h[p].copy()
        h[link.other].add_reading(if p == e.start { e.rise } else { -e.rise })
        known[link.other] = true
        queue.push(link.other)
      }
    }
  }
  h
}

///|
// A rounded 1/s² can bias the mean of opposite large residuals even
// when their products are accumulated exactly. Retain the first-order
// correction (1 - w * s²) / s² for residual refinement only; the matrix
// with ordinary weights is still a good preconditioner for this solve.
fn shot_weight(sigma : Double) -> (Double, Double) {
  let variance = sigma * sigma
  let w = 1.0 / variance
  let tail = decimal_tail(sigma, places=17)
  let variance_low = product_tail(sigma, sigma) + 2.0 * sigma * tail
  let error = 1.0 - w * variance - product_tail(w, variance) - w * variance_low
  (w, error / variance)
}

///|
pub fn Network::adjust(self : Network) -> Solution raise LevelError {
  self.check_datum()
  let mut n = 0
  let free = Array::make(self.count, -1)
  for p, m in self.control {
    if m is None {
      free[p] = n
      n += 1
    }
  }
  let matrix = square(n)
  let ground = Array::make(n, 0.0)
  let ground_low = Array::make(n, 0.0)
  let diagonal_low = Array::make(n, 0.0)
  let weights = self.edges.map(e => shot_weight(e.sigma))
  for index, e in self.edges {
    let a = free[e.start]
    let b = free[e.end]
    let (w, _) = weights[index]
    if a >= 0 {
      accumulate(matrix[a], diagonal_low, a, w)
    }
    if b >= 0 {
      accumulate(matrix[b], diagonal_low, b, w)
    }
    if a >= 0 && b >= 0 {
      add_lower(matrix, a.max(b), a.min(b), -w)
    } else if a >= 0 {
      accumulate(ground, ground_low, a, w)
    } else if b >= 0 {
      accumulate(ground, ground_low, b, w)
    }
  }
  for i in 0..<n {
    ground[i] += ground_low[i]
    matrix[i][i] += diagonal_low[i]
  }
  let system = factor(matrix, ground~)
  let levels = self.seed()
  let fit : Solution = { network: self, levels, free, system, }
  if n == 0 {
    return fit
  }
  // Form weighted residuals before rounding to Double. Even a correctly
  // rounded residual can lose a shared tiny shift between opposite shots.
  // After four passes, continue only if cancellation is still changing a
  // significant part of a height. Bound work even on ill-conditioned data.
  for step in 0..<24 {
    let rhs = Array::makei(n, _ => LevelSum::new())
    for index, e in self.edges {
      let a = free[e.start]
      let b = free[e.end]
      if a < 0 && b < 0 {
        continue
      }
      let gap = fit.gap(e.start, e.end)
      gap.add_reading(-e.rise)
      let (w, low) = weights[index]
      if a >= 0 {
        rhs[a].add_scaled(gap, w)
        rhs[a].add_scaled(gap, low)
      }
      if b >= 0 {
        rhs[b].add_scaled(gap, -w)
        rhs[b].add_scaled(gap, -low)
      }
    }
    // A scalar system needs no square-root round trip: opposing
    // readings of equal precision can give exactly zero.
    let corrections = if n == 1 {
      [rhs[0].value() / ground[0]]
    } else {
      system.solve(rhs.map(s => s.value()))
    }
    let mut settled = true
    for p, i in free {
      if i >= 0 && corrections[i] != 0.0 {
        levels[p].add(corrections[i])
        if step < 3 || corrections[i].abs() > levels[p].value().abs() * 1.0e-14 {
          settled = false
        }
      }
    }
    if settled {
      break
    }
  }
  fit
}

///|
// Error-free transform for finite bounded inputs, no magnitude ordering.
fn two_sum(a : Double, b : Double) -> (Double, Double) {
  let s = a + b
  let z = s - a
  (s, a - (s - z) + (b - z))
}

///|
// Carry non-overlapping roundoff components from smallest to largest.
// A single low component can itself swallow a small term when two large
// pairs cancel in a different order. Most sums need zero or one part.
priv struct LevelSum {
  mut high : Double
  parts : Array[Double]
}

///|
fn LevelSum::new(initial~ : Double = 0.0) -> LevelSum {
  { high: initial, parts: [], }
}

///|
fn LevelSum::add(self : LevelSum, term : Double) -> Unit {
  if term == 0.0 {
    return
  }
  let mut x = term
  let mut count = 0
  for i in 0..<self.parts.length() {
    let (sum, error) = two_sum(x, self.parts[i])
    if error != 0.0 {
      self.parts[count] = error
      count += 1
    }
    x = sum
  }
  while self.parts.length() > count {
    ignore(self.parts.pop())
  }
  let (high, carry) = two_sum(x, self.high)
  if carry != 0.0 {
    self.parts.push(carry)
  }
  self.high = if high == 0.0 && !self.parts.is_empty() {
    self.parts.pop().unwrap()
  } else {
    high
  }
}

///|
fn LevelSum::copy(self : LevelSum) -> LevelSum {
  { high: self.high, parts: self.parts.copy(), }
}

///|
fn LevelSum::add_scaled(self : LevelSum, other : LevelSum, w : Double) -> Unit {
  if w == 0.0 {
    return
  }
  self.add(other.high * w)
  self.add(product_tail(other.high, w))
  for x in other.parts {
    self.add(x * w)
    self.add(product_tail(x, w))
  }
}

///|
fn LevelSum::minus(self : LevelSum, other : LevelSum) -> LevelSum {
  let result = self.copy()
  result.add(-other.high)
  for x in other.parts {
    result.add(-x)
  }
  result
}

///|
fn LevelSum::value(self : LevelSum, offset~ : Double = 0.0) -> Double {
  let (high, error) = two_sum(self.high, offset)
  let mut low = 0.0
  for part in self.parts {
    low += part
  }
  high + (low + error)
}

///|
// Preserve a weak constraint between two opposite, much larger weights.
fn accumulate(
  high : Array[Double],
  low : Array[Double],
  i : Int32,
  x : Double,
) -> Unit {
  let (s, e) = two_sum(high[i], x)
  high[i] = s
  low[i] += e
}

///|
fn Solution::gap(self : Solution, a : Int32, b : Int32) -> LevelSum {
  self.levels[b].minus(self.levels[a])
}

///|
fn Solution::residual(self : Solution, e : Shot) -> Double {
  let gap = self.gap(e.start, e.end)
  gap.add_reading(-e.rise)
  gap.value()
}

///|
fn Solution::shift_to(self : Solution, other : Solution, p : Int32) -> Double {
  other.levels[p].minus(self.levels[p]).value()
}

///|
pub fn Solution::height(self : Solution, p : Int32) -> Double raise LevelError {
  check_point(p, self.network.count)
  self.levels[p].value()
}

///|
pub fn Solution::degrees(self : Solution) -> Int32 {
  self.network.edges.length() - self.system.scale.length()
}

///|
/// Return the point ordering of the reduced normal matrix.
pub fn Solution::unknowns(self : Solution) -> Array[Int32] {
  let points = []
  for p, i in self.free {
    if i >= 0 {
      points.push(p)
    }
  }
  points
}

///|
fn LevelSum::add_product(self : LevelSum, a : LevelSum, b : LevelSum) -> Unit {
  self.add_scaled(a, b.high)
  for part in b.parts {
    self.add_scaled(a, part)
  }
}

///|
fn LevelSum::times(self : LevelSum, other : LevelSum) -> LevelSum {
  let result = LevelSum::new()
  result.add_product(self, other)
  result
}

///|
// All callers establish a strictly positive denominator before division.
fn LevelSum::quotient(self : LevelSum, denominator : LevelSum) -> LevelSum {
  let divisor = denominator.value()
  let estimate = self.value() / divisor
  let remainder = self.copy()
  remainder.add_scaled(denominator, -estimate)
  let result = LevelSum::new(initial=estimate)
  result.add(remainder.value() / divisor)
  result
}
