///|
pub(all) struct Proposal {
  start : Int32
  end : Int32
  sigma : Double
}

///|
pub(all) struct Forecast {
  proposal : Proposal
  variance_reduction : Double
  target_sigma : Double
  trace_reduction : Double
}

///|
/// Rank-one covariance update for each hypothetical measurement. Every
/// proposal is evaluated separately against the same network.
pub fn Precision::forecast(
  self : Precision,
  target : Int32,
  choices : Array[Proposal],
) -> Array[Forecast] raise LevelError {
  let n = self.solution.network.count
  check_point(target, n)
  guard choices.length() <= 4096 else { raise TooLarge("proposal count") }
  let base = self.covariance(target, target)
  let result = []
  for choice in choices {
    let a = choice.start
    let b = choice.end
    check_shot({ start: a, end: b, rise: 0.0, sigma: choice.sigma, }, n)
    let prior = self.difference(a, b).sigma
    let innovation = prior * prior + choice.sigma * choice.sigma
    let mut trace_reduction = 0.0
    let mut reduction = 0.0
    for p in 0..<n {
      let coupling = self.covariance(p, b) - self.covariance(p, a)
      let gain = coupling * coupling / innovation
      trace_reduction += gain
      if p == target {
        reduction = gain
      }
    }
    guard reduction <= base * (1.0 + 1.0e-9) else {
      raise Numeric("inconsistent proposed covariance")
    }
    let posterior = if base > 0.0 && base - reduction <= 1.0e-7 * base {
      let weight = (self.covariance(target, b) - self.covariance(target, a)) /
        innovation
      let residual = self.solution.contrast([
        { point: target, coefficient: 1.0, },
        { point: a, coefficient: weight, },
        { point: b, coefficient: -weight, },
      ])
      let noise = weight * choice.sigma
      residual.sigma * residual.sigma + noise * noise
    } else {
      base - reduction
    }
    result.push(Forecast::{
      proposal: choice,
      variance_reduction: reduction,
      target_sigma: posterior.sqrt(),
      trace_reduction,
    })
  }
  result
}
