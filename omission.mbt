///|
pub(all) struct Deletion {
  index : Int32
  predicted_rise : Double
  innovation : Double
  largest_shift : Double
  most_affected : Int32?
}

///|
fn Precision::refit_without(
  self : Precision,
  index : Int32,
) -> Solution raise LevelError {
  let net = self.solution.network
  let edges = []
  for i, e in net.edges {
    if i != index {
      edges.push(e)
    }
  }
  Network::{ ..net, edges, }.adjust()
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
  if self.critical[index] {
    return None
  }
  let shot = net.edges[index]
  let fit = self.difference(shot.start, shot.end)
  let v = shot.sigma * shot.sigma
  let remaining = v - fit.sigma * fit.sigma
  if remaining <= v * 1.0e-4 {
    let other = self.refit_without(index) catch {
      Numeric(_) => return None
      e => raise e
    }
    let mut largest_shift = 0.0
    let mut most_affected = None
    for p in 0..<net.count {
      let change = self.solution.shift_to(other, p).abs()
      if change > largest_shift {
        largest_shift = change
        most_affected = Some(p)
      }
    }
    let innovation = -other.residual(shot)
    let predicted_rise = other.elevations[shot.end] -
      other.elevations[shot.start] +
      (other.tails[shot.end] - other.tails[shot.start])
    return Some({
      index,
      predicted_rise,
      innovation,
      largest_shift,
      most_affected,
    })
  }
  let scale = self.solution.residual(shot) / remaining
  let innovation = -scale * v
  let mut largest_shift = 0.0
  let mut most_affected = None
  for p in 0..<net.count {
    let cov = self.coupling(p, shot.start, shot.end)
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
