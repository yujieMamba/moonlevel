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
  let (expected, tail) = if last == start {
    (0.0, 0.0)
  } else {
    match (self.control[start], self.control[last]) {
      (Some(a), Some(b)) => {
        let (v, err) = two_sum(b, -a)
        two_sum(v, err + decimal_tail(b) - decimal_tail(a))
      }
      _ => raise Invalid("open walk needs two benchmarks")
    }
  }
  let sum = LevelSum::new()
  let variance = LevelSum::new()
  for i, k in coeff {
    let e = self.edges[i]
    if k == 0 {
      continue
    }
    sum.add(k.to_double() * e.rise)
    sum.add(
      product_tail(k.to_double(), e.rise) + k.to_double() * decimal_tail(e.rise),
    )
    let error = k.to_double() * e.sigma
    variance.add(error * error)
  }
  guard variance.value() > 0.0 else { raise Invalid("walk cancels itself") }
  let sigma = variance.value().sqrt()
  let observed = sum.value()
  sum.add(-tail)
  let misclosure = sum.value(offset=-expected)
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
