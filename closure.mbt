///|
pub(all) struct Step {
  index : Int32
  reverse : Bool
}

///|
pub(all) struct Closure {
  start : Int32
  end : Int32
  observed : Double
  expected : Double
  misclosure : Double
  sigma : Double
  standardized : Double
}

///|
/// Reusing the same observation reuses its error. Combine signed counts first.
pub fn Network::closure(
  self : Network,
  steps : Array[Step],
) -> Closure raise LevelError {
  guard steps.length() > 0 && steps.length() <= 16384 else {
    raise Invalid("walk length")
  }
  let coeff = Array::make(self.edges.length(), 0)
  let mut start = -1
  let mut last = -1
  for step in steps {
    guard step.index >= 0 && step.index < self.edges.length() else {
      raise Invalid("walk observation index")
    }
    let e = self.edges[step.index]
    let (a, b, sign) = if step.reverse {
      (e.end, e.start, -1)
    } else {
      (e.start, e.end, 1)
    }
    if start < 0 {
      start = a
    } else if a != last {
      raise Invalid("disconnected walk")
    }
    last = b
    coeff[step.index] += sign
  }
  let expected = if last == start {
    0.0
  } else {
    match (self.control[start], self.control[last]) {
      (Some(a), Some(b)) => b - a
      _ => raise Invalid("open walk needs two benchmarks")
    }
  }
  let mut observed = 0.0
  let mut variance = 0.0
  for i, k in coeff {
    let e = self.edges[i]
    observed += k.to_double() * e.rise
    let error = k.to_double() * e.sigma
    variance += error * error
  }
  guard variance > 0.0 else { raise Invalid("walk cancels itself") }
  let sigma = variance.sqrt()
  let misclosure = observed - expected
  {
    start,
    end: last,
    observed,
    expected,
    misclosure,
    sigma,
    standardized: misclosure / sigma,
  }
}
