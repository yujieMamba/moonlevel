///|
struct Solution {
  network : Network
  elevations : Array[Double]
  tails : Array[Double]
  free : Array[Int32]
  system : Factor
}

///|
/// Seed each free point from a measured path to a benchmark. Solving only
/// for corrections avoids multiplying absolute datum heights by large weights.
fn Network::seed(self : Network) -> Array[Double] {
  let graph = self.adjacency()
  let h = Array::make(self.count, 0.0)
  let known = Array::make(self.count, false)
  let queue = []
  for i, m in self.control {
    if m is Some(x) {
      known[i] = true
      h[i] = x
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
        h[link.other] = if p == e.start { h[p] + e.rise } else { h[p] - e.rise }
        known[link.other] = true
        queue.push(link.other)
      }
    }
  }
  h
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
  for e in self.edges {
    let a = free[e.start]
    let b = free[e.end]
    let w = 1.0 / (e.sigma * e.sigma)
    if a >= 0 {
      matrix[a][a] += w
    }
    if b >= 0 {
      matrix[b][b] += w
    }
    if a >= 0 && b >= 0 {
      matrix[a][b] -= w
      matrix[b][a] -= w
    } else if a >= 0 {
      ground[a] += w
    } else if b >= 0 {
      ground[b] += w
    }
  }
  let system = factor(matrix, ground~)
  let elevations = self.seed()
  let tails = self.control.map(fn(m) {
    match m {
      Some(h) => decimal_tail(h)
      None => 0.0
    }
  })
  let fit : Solution = { network: self, elevations, tails, free, system, }
  // Iterative refinement in observation space. Keep corrections smaller
  // than one ulp of the absolute benchmark for subsequent diagnostics.
  for _ in 0..<4 {
    let rhs = Array::make(n, 0.0)
    let roundoff = Array::make(n, 0.0)
    for e in self.edges {
      let a = free[e.start]
      let b = free[e.end]
      let imbalance = fit.residual(e) / (e.sigma * e.sigma)
      if a >= 0 {
        accumulate(rhs, roundoff, a, imbalance)
      }
      if b >= 0 {
        accumulate(rhs, roundoff, b, -imbalance)
      }
    }
    for i in 0..<n {
      rhs[i] += roundoff[i]
    }
    let corrections = system.solve(rhs)
    let mut unchanged = true
    for p, i in free {
      if i >= 0 {
        let (hi, lo) = two_sum(elevations[p], corrections[i] + tails[p])
        if hi != elevations[p] || lo != tails[p] {
          unchanged = false
        }
        elevations[p] = hi
        tails[p] = lo
      }
    }
    if unchanged {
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
// Keep sub-ulp rises when a traverse climbs and then descends again.
priv struct LevelSum {
  mut high : Double
  mut low : Double
}

///|
fn LevelSum::new(initial~ : Double = 0.0) -> LevelSum {
  { high: initial, low: 0.0, }
}

///|
fn LevelSum::add(self : LevelSum, term : Double) -> Unit {
  let (high, error) = two_sum(self.high, term)
  let (sum, carry) = two_sum(high, self.low + error)
  self.high = sum
  self.low = carry
}

///|
fn LevelSum::value(self : LevelSum, offset~ : Double = 0.0) -> Double {
  let (high, error) = two_sum(self.high, offset)
  high + (self.low + error)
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
fn Solution::residual(self : Solution, e : Shot) -> Double {
  let (rise, err) = two_sum(self.elevations[e.end], -self.elevations[e.start])
  let (gap, loss) = two_sum(rise, -e.rise)
  gap +
  (
    loss +
    err +
    (self.tails[e.end] - self.tails[e.start]) -
    decimal_tail(e.rise)
  )
}

///|
fn Solution::shift_to(self : Solution, other : Solution, p : Int32) -> Double {
  other.elevations[p] - self.elevations[p] + (other.tails[p] - self.tails[p])
}

///|
pub fn Solution::height(self : Solution, p : Int32) -> Double raise LevelError {
  check_point(p, self.network.count)
  self.elevations[p]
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
