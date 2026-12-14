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
  let mut weighted_sum = 0.0
  let mut trace = 0.0
  for i, e in self.solution.network.edges {
    let pair = self.difference(e.start, e.end)
    let correction = pair.value - e.rise
    let leverage = pair.sigma / e.sigma
    let raw = 1.0 - leverage * leverage
    guard raw >= -1.0e-7 else { raise Numeric("leverage exceeds one") }
    let redundancy = raw.max(0.0)
    trace += redundancy
    let scaled = correction / e.sigma
    weighted_sum += scaled * scaled
    let standardized = if redundancy <= 1.0e-9 {
      None
    } else {
      Some(scaled / redundancy.sqrt())
    }
    rows.push(Residual::{
      index: i,
      fitted: pair.value,
      correction,
      redundancy,
      standardized,
    })
  }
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
  let result = []
  for r in self.rows {
    if r.standardized is Some(z) && z.abs() >= cutoff {
      result.push(r.index)
    }
  }
  result
}
