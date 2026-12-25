///|
pub(all) struct BenchmarkCheck {
  point : Int32
  published_height : Double
  predicted : Estimate
  discrepancy : Double
  standardized : Double
}

///|
/// Temporarily free one benchmark, retaining every reading and all other
/// controls. A lone datum in its component cannot be checked this way.
pub fn Network::check_benchmark(
  self : Network,
  point : Int32,
) -> BenchmarkCheck raise LevelError {
  check_point(point, self.count)
  guard self.control[point] is Some(published_height) else {
    raise Invalid("station is not fixed")
  }
  let control = self.control.copy()
  control[point] = None
  let trial = Network::{ ..self, control, }
  let fit = trial.adjust()
  let predicted = fit.contrast([{ point, coefficient: 1.0, }])
  guard predicted.sigma > 0.0 else {
    raise Numeric("benchmark prediction variance")
  }
  let discrepancy = fit.elevations[point] -
    published_height +
    (fit.tails[point] - decimal_tail(published_height))
  {
    point,
    published_height,
    predicted,
    discrepancy,
    standardized: discrepancy / predicted.sigma,
  }
}

///|
/// Solve relative heights for a disconnected survey by explicitly choosing
/// one zero per unanchored component. The new controls are returned so that
/// consumers can distinguish them from measured benchmarks.
pub(all) struct RelativeNetwork {
  network : Network
  artificial : Array[Int32]
}

///|
pub fn Network::with_local_datums(self : Network) -> RelativeNetwork {
  let control = self.control.copy()
  let artificial = []
  for component in self.components() {
    if component.controls.is_empty() {
      let p = component.points[0]
      control[p] = Some(0.0)
      artificial.push(p)
    }
  }
  { network: Network::{ ..self, control, }, artificial, }
}
