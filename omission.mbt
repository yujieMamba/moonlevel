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
  // The downdate can also lose the predicted rise by subtracting a large
  // innovation from a nearly equal observation, even at high redundancy.
  let scale = if remaining > 0.0 {
    self.solution.residual(shot) / remaining
  } else {
    0.0
  }
  let innovation = -scale * v
  let predicted_rise = shot.rise - innovation
  // Relative error in the variance difference is amplified by v / remaining.
  // Propagate it through the innovation before trusting the fast subtraction.
  let risk = 16.0 * 2.220446049250313e-16 * innovation.abs() * v
  if remaining <= v * 1.0e-4 ||
    risk > remaining * 1.0e-10 * predicted_rise.abs().max(1.0) ||
    (innovation != 0.0 && predicted_rise.abs() <= 1.0e-6 * innovation.abs()) {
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
    let predicted_rise = other.gap(shot.start, shot.end).value()
    return Some({
      index,
      predicted_rise,
      innovation,
      largest_shift,
      most_affected,
    })
  }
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
  Some({ index, predicted_rise, innovation, largest_shift, most_affected, })
}
