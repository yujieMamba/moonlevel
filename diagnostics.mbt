///|
pub(all) struct Residual {
  index : Int32
  fitted : Double
  correction : Double
  redundancy : Double
  standardized : Double?
}

///|
pub(all) struct Diagnostics {
  rows : Array[Residual]
  weighted_sum : Double
  degrees : Int32
  unit_sigma : Double?
  roundoff : Array[Double]
}

///|
pub fn Precision::diagnose(self : Precision) -> Diagnostics raise LevelError {
  let rows = []
  let squares = LevelSum::new()
  let mut trace = 0.0
  for i, e in self.solution.network.edges {
    if self.critical[i] {
      rows.push({
        index: i,
        fitted: e.rise,
        correction: 0.0,
        redundancy: 0.0,
        standardized: None,
      })
      continue
    }
    let pair = self.difference(e.start, e.end)
    let leverage = pair.sigma / e.sigma
    let raw = 1.0 - leverage * leverage
    // Limit the amplification of leverage roundoff to 16x. Otherwise a
    // point exactly at a cutoff can be missed even on a two-shot network.
    let (redundancy, correction, z) = if raw < 0.0625 {
      // The independent deleted fit does not subtract nearly equal variances.
      // With innovation variance S, redundancy = observation variance / S.
      let other = self.refit_without(i)
      let prior = other.contrast([
        { point: e.end, coefficient: 1.0, },
        { point: e.start, coefficient: -1.0, },
      ])
      let v = e.sigma * e.sigma
      let innovation = v + prior.sigma * prior.sigma
      let r = v / innovation
      let gap = other.residual(e)
      (r, r * gap, gap / innovation.sqrt())
    } else {
      let residual = self.solution.residual(e)
      (raw, residual, residual / (e.sigma * raw.sqrt()))
    }
    trace += redundancy
    let scaled = correction / e.sigma
    squares.add(scaled * scaled)
    let standardized = Some(z)
    rows.push(Residual::{
      index: i,
      fitted: pair.value,
      correction,
      redundancy,
      standardized,
    })
  }
  let weighted_sum = squares.value()
  let degrees = self.solution.degrees()
  guard (trace - degrees.to_double()).abs() <= 1.0e-5 else {
    raise Numeric("redundancy trace inconsistent with datum rank")
  }
  let unit_sigma = if degrees == 0 {
    None
  } else {
    Some((weighted_sum / degrees.to_double()).sqrt())
  }
  let roundoff = self.residual_roundoff(rows)
  { rows, weighted_sum, degrees, unit_sigma, roundoff, }
}

///|
// For h = A Q A^T W, the derivative of correction i with respect
// to rise j is h_ij - I_ij. Apply the absolute derivatives to source
// rounding only. Separate networks and exact controls do not transmit
// error. Use the known redundancy on the diagonal to avoid 1 - h_ii.
fn Precision::residual_roundoff(
  self : Precision,
  rows : Array[Residual],
) -> Array[Double] {
  let edges = self.solution.network.edges
  let bounds = Array::make(edges.length(), 0.0)
  if self.solution.network.decimal_source {
    return bounds
  }
  let response = Array::make(self.solution.network.count, 0.0)
  for j, e in edges {
    let error = rise_roundoff(e.rise)
    if error == 0.0 || self.critical[j] {
      continue
    }
    let scale = error / (e.sigma * e.sigma)
    for p in 0..<response.length() {
      response[p] = self.coupling(p, e.start, e.end)
    }
    for i, target in edges {
      if i == j {
        bounds[i] += rows[i].redundancy * error
      } else if !self.critical[i] {
        bounds[i] += (response[target.end] - response[target.start]).abs() *
          scale
      }
    }
  }
  for i, row in rows {
    if row.redundancy > 0.0 {
      bounds[i] /= edges[i].sigma * row.redundancy.sqrt()
    }
  }
  bounds
}

///|
pub fn Diagnostics::flagged(
  self : Diagnostics,
  cutoff : Double,
) -> Array[Int32] raise LevelError {
  guard cutoff > 0.0 && cutoff.is_finite() else {
    raise Invalid("standardized residual cutoff")
  }
  let result = []
  for r in self.rows {
    if r.standardized is Some(z) && z != 0.0 {
      let bound = self.roundoff.get(r.index).unwrap_or(0.0)
      if meets_cutoff(z.abs() + bound, cutoff) {
        result.push(r.index)
      }
    }
  }
  result
}
