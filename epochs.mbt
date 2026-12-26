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
    let value = self.solution.shift_to(later.solution, p)
    let sigma = (a.sigma * a.sigma + b.sigma * b.sigma).sqrt()
    let standardized = if sigma > 0.0 { Some(value / sigma) } else { None }
    let flagged = match standardized {
      None => false
      Some(z) => {
        let magnitude = z.abs()
        meets_cutoff(magnitude, cutoff) ||
        (
          magnitude > 0.0 &&
          meets_cutoff(
            magnitude +
            (self.height_roundoff(p) + later.height_roundoff(p)) / sigma,
            cutoff,
          )
        )
      }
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

///|
/// Match named stations across independently ordered tables. Results use
/// the first survey's indices. A matching name must denote the same marker.
pub fn Survey::changes(
  self : Survey,
  later : Survey,
  cutoff : Double,
) -> Array[Movement] raise LevelError {
  guard self.net.count == later.net.count else {
    raise Invalid("different station counts")
  }
  let remap = []
  let control = Array::make(self.net.count, None)
  for i, name in later.names {
    let p = self.station(name)
    remap.push(p)
    control[p] = later.net.control[i]
  }
  let edges = later.net.edges.map(e => Shot::{
    ..e,
    start: remap[e.start],
    end: remap[e.end],
  })
  let aligned : Network = { ..later.net, control, edges, }
  self.net.adjust().precision().changes(aligned.adjust().precision(), cutoff)
}

///|
// Propagate only rounding of the source rises through the same derivatives
// as budget(). A large fixed datum must not broaden a displacement test.
fn Precision::height_roundoff(self : Precision, p : Int32) -> Double {
  if self.solution.network.decimal_source {
    return 0.0
  }
  let mut bound = 0.0
  for e in self.solution.network.edges {
    let error = rise_roundoff(e.rise)
    if error > 0.0 {
      bound += error *
        self.coupling(p, e.start, e.end).abs() /
        (e.sigma * e.sigma)
    }
  }
  bound
}
