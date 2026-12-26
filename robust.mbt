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
  let cost = LevelSum::new()
  for e in net.edges {
    let z = fit.residual(e).abs() / e.sigma
    if z <= k {
      cost.add(0.5 * z * z)
    } else {
      cost.add(k * (z - 0.5 * k))
    }
  }
  cost.value()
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
      let z = current.residual(e).abs() / e.sigma
      let weight = if z <= k { 1.0 } else { k / z }
      let floor = e.sigma / 100.0
      let effective = weight.max(floor * floor)
      let sigma = (e.sigma / effective.sqrt()).min(100.0)
      weights[i] = effective
      shots.push(Shot::{ ..e, sigma, })
    }
    let next = Network::{ ..self, edges: shots, }.adjust()
    max_change = 0.0
    for i in 0..<self.count {
      max_change = max_change.max(current.shift_to(next, i).abs())
    }
    iterations += 1
    current = next
    if max_change <= tolerance && self.stationary(current, k, tolerance) {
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

///|
// IRLS step size alone is misleading when the Huber objective is nearly
// flat. Check the remaining Newton step on the current quadratic pieces.
// A clipped edge contributes a constant score, not a spring. On a floating
// component those scores must balance before fixing an arbitrary origin.
fn Network::stationary(
  self : Network,
  fit : Solution,
  k : Double,
  tolerance : Double,
) -> Bool {
  let active = []
  let score = Array::makei(self.count, _ => LevelSum::new())
  let clipped = []
  for e in self.edges {
    let residual = fit.gap(e.start, e.end)
    residual.add_reading(-e.rise)
    let r = residual.value()
    let piece = huber_piece(residual, e.sigma, k)
    let sigma = LevelSum::new(initial=e.sigma)
    sigma.add(decimal_tail(e.sigma, places=17))
    // Keep the quotient tail before summing scores. A very weak spring
    // amplifies differences between otherwise cancelling clipped forces.
    let force = if piece != 1 && piece != -1 {
      let effective = if piece == 0 { e.sigma } else { 100.0 }
      active.push(Shot::{ ..e, rise: 0.0, sigma: effective, })
      let variance = if piece == 0 {
        sigma.times(sigma)
      } else {
        LevelSum::new(initial=10000.0)
      }
      residual.quotient(variance)
    } else {
      let inv = LevelSum::new(initial=if r > 0.0 { 1.0 } else { -1.0 }).quotient(
        sigma,
      )
      clipped.push((e.start, e.end, inv))
      let f = LevelSum::new()
      f.add_scaled(inv, k)
      f
    }
    score[e.start].add_scaled(force, 1.0)
    score[e.end].add_scaled(force, -1.0)
  }
  let fixed = self.control.map(h => if h is Some(_) { Some(0.0) } else { None })
  let curvature : Network = { ..self, control: fixed, edges: active, }
  let group = Array::make(self.count, -1)
  for c in curvature.components() {
    if c.controls.is_empty() {
      let anchor = c.points[0]
      fixed[anchor] = Some(0.0)
      for p in c.points {
        group[p] = anchor
      }
    }
  }
  let balance = Array::makei(self.count, _ => LevelSum::new())
  // Factor out k before summing the signed reciprocal sigmas. Even a
  // second-order tilt can move the minimum all the way to a distant kink.
  // If cancellation cannot be certified, leave convergence unconfirmed.
  for (a, b, inv) in clipped {
    if group[a] != group[b] {
      if group[a] >= 0 {
        balance[group[a]].add_scaled(inv, 1.0)
      }
      if group[b] >= 0 {
        balance[group[b]].add_scaled(inv, -1.0)
      }
    }
  }
  for total in balance {
    if total.value() != 0.0 {
      return false
    }
  }
  let tangent = curvature.adjust() catch { _ => return false }
  let rhs = []
  for p, index in tangent.free {
    if index >= 0 {
      rhs.push(score[p].value())
    }
  }
  let step = tangent.system.solve(rhs) catch { _ => return false }
  for delta in step {
    if delta.abs() > tolerance {
      return false
    }
  }
  // A local Newton step is a certificate only within the piece whose
  // Hessian we solved. Crossing either kink can remove the only spring
  // on a component. In that case let IRLS continue rather than declaring
  // a minimum on the extrapolated quadratic.
  for e in self.edges {
    let a = tangent.free[e.start]
    let b = tangent.free[e.end]
    let r = fit.gap(e.start, e.end)
    r.add_reading(-e.rise)
    let old = huber_piece(r, e.sigma, k)
    if a >= 0 {
      r.add(-step[a])
    }
    if b >= 0 {
      r.add(step[b])
    }
    if old != huber_piece(r, e.sigma, k) {
      return false
    }
  }
  true
}

///|
// The slope has a central quadratic, two clipped pieces and, beyond
// the weight floor, two quadratic tails. Compare low parts at the kinks:
// a rounded z alone can land on the wrong side of a very flat interval.
fn huber_piece(residual : LevelSum, sigma : Double, k : Double) -> Int32 {
  let r = residual.value()
  if sigma == 100.0 || k > 1.0e100 {
    return 0
  }
  let sign = if r < 0.0 { -1 } else { 1 }
  let magnitude = LevelSum::new()
  magnitude.add_scaled(residual, sign.to_double())
  let s = LevelSum::new(initial=sigma)
  s.add(decimal_tail(sigma, places=17))
  let inner = magnitude.copy()
  inner.add_scaled(s, -k)
  if inner.value() <= 0.0 {
    return 0
  }
  let outer = magnitude.times(s)
  outer.add_scaled(LevelSum::new(initial=k), -10000.0)
  if outer.value() >= 0.0 {
    2 * sign
  } else {
    sign
  }
}
