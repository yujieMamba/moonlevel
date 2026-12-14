///|
pub(all) struct RobustFit {
  solution : Solution
  weights : Array[Double]
  iterations : Int32
  converged : Bool
  max_change : Double
  objective : Double
}

///|
fn huber_cost(net : Network, fit : Solution, k : Double) -> Double {
  let mut cost = 0.0
  for e in net.edges {
    let z = (fit.elevations[e.end] - fit.elevations[e.start] - e.rise).abs() /
      e.sigma
    if z <= k {
      cost += 0.5 * z * z
    } else {
      cost += k * (z - 0.5 * k)
    }
  }
  cost
}

///|
/// Iteratively reweighted fit. Sigma inflation is capped at the network
/// limit, so a returned weight can never imply an inadmissible observation.
pub fn Network::robust(
  self : Network,
  k~ : Double = 1.5,
  tolerance~ : Double = 1.0e-8,
  max_iterations~ : Int32 = 30,
) -> RobustFit raise LevelError {
  guard k > 0.0 && k.is_finite() else { raise Invalid("Huber threshold") }
  guard tolerance > 0.0 && tolerance.is_finite() else {
    raise Invalid("height tolerance")
  }
  guard max_iterations >= 1 && max_iterations <= 100 else {
    raise Invalid("iteration limit")
  }
  let mut current = self.adjust()
  let mut max_change = 0.0
  let weights = Array::make(self.edges.length(), 1.0)
  let mut iterations = 0
  let mut converged = false
  while iterations < max_iterations {
    let shots = []
    for i, e in self.edges {
      let fitted = current.elevations[e.end] - current.elevations[e.start]
      let z = (fitted - e.rise).abs() / e.sigma
      let weight = if z <= k { 1.0 } else { k / z }
      let floor = e.sigma / 100.0
      let effective = weight.max(floor * floor)
      let sigma = (e.sigma / effective.sqrt()).min(100.0)
      weights[i] = effective
      shots.push(Shot::{ ..e, sigma, })
    }
    let next = Network::{ ..self, edges: shots, }.adjust()
    max_change = 0.0
    for i, h in next.elevations {
      max_change = max_change.max((h - current.elevations[i]).abs())
    }
    iterations += 1
    current = next
    if max_change <= tolerance {
      converged = true
      break
    }
  }
  {
    solution: current,
    weights,
    iterations,
    converged,
    max_change,
    objective: huber_cost(self, current, k),
  }
}
