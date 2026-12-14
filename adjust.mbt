///|
pub struct Solution {
  priv network : Network
  priv elevations : Array[Double]
  priv free : Array[Int32]
  priv system : Factor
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
  let rhs = Array::make(n, 0.0)
  let elevations = self.seed()
  for e in self.edges {
    let a = free[e.start]
    let b = free[e.end]
    let w = 1.0 / (e.sigma * e.sigma)
    let delta = e.rise - (elevations[e.end] - elevations[e.start])
    if a >= 0 {
      matrix[a][a] += w
      rhs[a] -= w * delta
    }
    if b >= 0 {
      matrix[b][b] += w
      rhs[b] += w * delta
    }
    if a >= 0 && b >= 0 {
      matrix[a][b] -= w
      matrix[b][a] -= w
    }
  }
  let system = factor(matrix)
  let corrections = system.solve(rhs)
  for p, i in free {
    if i >= 0 {
      elevations[p] += corrections[i]
    }
  }
  { network: self, elevations, free, system, }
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
