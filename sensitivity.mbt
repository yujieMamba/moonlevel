///|
pub(all) struct Sensitivity {
  index : Int32
  height_per_metre : Double
  variance : Double
  fraction : Double
}

///|
/// Differentiate a station height with respect to every rise in the fixed
/// weighted design. Fractions sum to one at a free point and zero at controls.
pub fn Precision::budget(
  self : Precision,
  target : Int32,
) -> Array[Sensitivity] raise LevelError {
  let total = self.covariance(target, target)
  let rows = []
  let mut allocated = 0.0
  for i, e in self.solution.network.edges {
    let coupling = self.coupling(target, e.start, e.end)
    let height_per_metre = coupling / (e.sigma * e.sigma)
    let error = height_per_metre * e.sigma
    let variance = error * error
    let fraction = if total > 0.0 { variance / total } else { 0.0 }
    allocated += fraction
    rows.push(Sensitivity::{ index: i, height_per_metre, variance, fraction, })
  }
  if total > 0.0 && (allocated - 1.0).abs() > 1.0e-6 {
    raise Numeric("inconsistent station variance budget")
  }
  rows
}

///|
/// Predicted effect of known additive errors in each measured rise, with
/// weights and control heights held fixed.
pub fn Precision::bias_shift(
  self : Precision,
  target : Int32,
  biases : Array[Double],
) -> Double raise LevelError {
  guard biases.length() == self.solution.network.edges.length() else {
    raise Invalid("bias count")
  }
  let budget = self.budget(target)
  let effects = LevelSum::new()
  for i, bias in biases {
    check_value(bias)
    let scale = budget[i].height_per_metre
    effects.add(scale * bias)
    effects.add(product_tail(scale, bias))
  }
  let shift = effects.value()
  guard shift.is_finite() else { raise Numeric("bias shift overflow") }
  shift
}
