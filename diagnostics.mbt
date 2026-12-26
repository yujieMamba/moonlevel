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
  { rows, weighted_sum, degrees, unit_sigma, }
}

///|
pub fn Diagnostics::flagged(
  self : Diagnostics,
  cutoff : Double,
) -> Array[Int32] raise LevelError {
  guard cutoff > 0.0 && cutoff.is_finite() else {
    raise Invalid("standardized residual cutoff")
  }
  // With one independent condition the residual projector is u*u^T.
  // All testable rows represent that same condition (up to sign), so a
  // reading error on row i changes its standardized value by at most
  // |u_i| * error_i / sigma_i. Sum those contributions only once.
  let common = if self.degrees == 1 {
    self.rows.fold(init=0.0, (acc, r) => acc + r.input_roundoff())
  } else {
    0.0
  }
  let result = []
  for r in self.rows {
    if r.standardized is Some(z) && z != 0.0 {
      // For several independent conditions the public rows do not encode
      // cross-leverages. Only attribute this row's own measurement error;
      // an unrelated observation must not widen its decision interval.
      let bound = if self.degrees == 1 { common } else { r.input_roundoff() }
      if meets_cutoff(z.abs() + bound, cutoff) {
        result.push(r.index)
      }
    }
  }
  result
}

///|
fn Residual::input_roundoff(self : Residual) -> Double {
  guard self.standardized is Some(z) &&
    self.correction != 0.0 &&
    self.redundancy > 0.0 else {
    return 0.0
  }
  // Only a measured rise can lose bits at the Shot boundary. In particular
  // a leave-one-out prediction need not be a decimal even on an exact table.
  // Allow for rounding fitted and then subtracting the correction.
  let observed = self.fitted - self.correction
  let slack = 2.220446049250313e-16 *
    (self.fitted.abs() + self.correction.abs())
  let error = rise_roundoff(observed, reconstruction=slack)
  // sqrt(redundancy)/sigma = |z| * redundancy / |correction|.
  error * (z * self.redundancy / self.correction).abs()
}
