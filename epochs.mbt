///|
pub(all) struct Movement {
  point : Int32
  displacement : Estimate
  standardized : Double?
  flagged : Bool
}

///|
/// Point indices represent the same physical markers across both epochs.
/// Caller guarantees independence and a common vertical reference system.
pub fn Precision::changes(
  self : Precision,
  later : Precision,
  cutoff : Double,
) -> Array[Movement] raise LevelError {
  let before = self.solution.network
  let after = later.solution.network
  guard before.count == after.count else {
    raise Invalid("different station counts")
  }
  guard cutoff > 0.0 && cutoff.is_finite() else {
    raise Invalid("movement cutoff")
  }
  let result = []
  for p in 0..<before.count {
    guard before.control[p] == after.control[p] else {
      raise Invalid("changed benchmark at \{p}")
    }
    let a = self.elevation(p)
    let b = later.elevation(p)
    let value = b.value - a.value
    let sigma = (a.sigma * a.sigma + b.sigma * b.sigma).sqrt()
    let standardized = if sigma > 0.0 { Some(value / sigma) } else { None }
    let flagged = match standardized {
      None => false
      Some(z) => z.abs() >= cutoff
    }
    result.push(Movement::{
      point: p,
      displacement: { value, sigma, },
      standardized,
      flagged,
    })
  }
  result
}
