///|
pub(all) struct Epoch {
  time : Double
  height : Estimate
}

///|
pub(all) struct Trend {
  reference_time : Double
  reference_height : Estimate
  rate : Estimate
  weighted_sum : Double
  degrees : Int32
}

///|
/// Weighted straight line through independently estimated epoch heights.
/// Centering at the weighted time removes the intercept/rate covariance.
pub fn estimate_trend(series : Array[Epoch]) -> Trend raise LevelError {
  guard series.length() >= 2 && series.length() <= 4096 else {
    raise Invalid("trend requires 2..4096 epochs")
  }
  // Subtract the most precise epoch before accumulating weighted offsets.
  // Its large weight then multiplies exact zeros, even if it is last.
  let mut origin = series[0]
  for e in series {
    if e.height.sigma < origin.height.sigma {
      origin = e
    }
  }
  let t0 = origin.time
  let h0 = origin.height.value
  let mut sum = 0.0
  let mut sum_t = 0.0
  let mut sum_h = 0.0
  for i, e in series {
    guard e.time.is_finite() && e.time.abs() <= 1.0e12 else {
      raise Invalid("epoch time")
    }
    if i > 0 && e.time <= series[i - 1].time {
      raise Invalid("unordered epochs")
    }
    let sigma = e.height.sigma
    guard sigma >= 1.0e-10 && sigma <= 1.0e6 && e.height.value.abs() <= 1.0e9 else {
      raise Invalid("epoch height or sigma")
    }
    let w = 1.0 / (sigma * sigma)
    sum += w
    sum_t += w * (e.time - t0)
    sum_h += w * (e.height.value - h0)
  }
  let center = sum_t / sum
  let mean = sum_h / sum
  let mut tt = 0.0
  let mut th = 0.0
  for e in series {
    let t = (e.time - t0 - center) / e.height.sigma
    let h = (e.height.value - h0 - mean) / e.height.sigma
    tt += t * t
    th += t * h
  }
  guard tt > 1.0e-24 else { raise Numeric("time spread too small") }
  let reference_time = t0 + center
  let rounding = (reference_time - t0 - center).abs()
  guard rounding <= 1.0e-6 * (tt / sum).sqrt() else {
    raise Numeric("epoch center lost precision; use relative times")
  }
  let slope = th / tt
  let mut weighted_sum = 0.0
  for e in series {
    let residual = (e.height.value - h0 - mean - slope * (e.time - t0 - center)) /
      e.height.sigma
    weighted_sum += residual * residual
  }
  {
    reference_time,
    reference_height: { value: h0 + mean, sigma: 1.0 / sum.sqrt(), },
    rate: { value: slope, sigma: 1.0 / tt.sqrt(), },
    weighted_sum,
    degrees: series.length() - 2,
  }
}

///|
pub fn Trend::predict(self : Trend, time : Double) -> Estimate raise LevelError {
  guard time.is_finite() && time.abs() <= 1.0e12 else {
    raise Invalid("prediction time")
  }
  let delta = time - self.reference_time
  let value = self.reference_height.value + delta * self.rate.value
  let a = self.reference_height.sigma
  let b = delta * self.rate.sigma
  let sigma = (a * a + b * b).sqrt()
  guard value.is_finite() && sigma.is_finite() else {
    raise Numeric("prediction overflow")
  }
  { value, sigma, }
}
