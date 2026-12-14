///|
pub(all) struct Deletion {
  index : Int32
  predicted_rise : Double
  innovation : Double
  largest_shift : Double
  most_affected : Int32?
}

///|
/// Leave one observation out using the rank-one downdate. A missing result
/// denotes a line whose removal would lose rank or be numerically unstable.
pub fn Precision::omit(
  self : Precision,
  index : Int32,
) -> Deletion? raise LevelError {
  let net = self.solution.network
  guard index >= 0 && index < net.edges.length() else {
    raise Invalid("omission index")
  }
  let shot = net.edges[index]
  let fit = self.difference(shot.start, shot.end)
  let v = shot.sigma * shot.sigma
  let remaining = v - fit.sigma * fit.sigma
  if remaining <= v * 1.0e-9 {
    return None
  }
  let scale = (fit.value - shot.rise) / remaining
  let innovation = -scale * v
  let mut largest_shift = 0.0
  let mut most_affected = None
  for p in 0..<net.count {
    let cov = self.covariance(p, shot.end) - self.covariance(p, shot.start)
    let shift = (cov * scale).abs()
    if shift > largest_shift {
      largest_shift = shift
      most_affected = Some(p)
    }
  }
  Some({
    index,
    predicted_rise: shot.rise - innovation,
    innovation,
    largest_shift,
    most_affected,
  })
}
