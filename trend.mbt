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
  let weight = LevelSum::new()
  let sum_t = LevelSum::new()
  let sum_h = LevelSum::new()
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
    weight.add(w)
    sum_t.add(w * (e.time - t0))
    sum_h.add(w * (e.height.value - h0))
  }
  let sum = weight.value()
  let center = sum_t.value() / sum
  let mean = sum_h.value() / sum
  let time_power = LevelSum::new()
  let th = LevelSum::new()
  for e in series {
    let t = (e.time - t0 - center) / e.height.sigma
    let h = (e.height.value - h0 - mean) / e.height.sigma
    time_power.add(t * t)
    th.add(t * h)
  }
  let tt = time_power.value()
  guard tt > 1.0e-24 else { raise Numeric("time spread too small") }
  let (reference_time, time_tail) = two_sum(t0, center)
  guard time_tail.abs() <= 1.0e-6 * (tt / sum).sqrt() else {
    raise Numeric("epoch center lost precision; use relative times")
  }
  // Fit the residuals of a provisional line. Recover the product and
  // subtraction tails *before* scaling by a potentially tiny epoch sigma.
  let initial_rate = th.value() / tt
  let offsets = []
  let level = LevelSum::new()
  let drift = LevelSum::new()
  for e in series {
    let (dt, dt_low) = two_sum(e.time, -t0)
    let (dh, dh_low) = two_sum(e.height.value, -h0)
    let offset = dh -
      initial_rate * dt +
      (dh_low - product_tail(initial_rate, dt) - initial_rate * dt_low)
    offsets.push(offset)
    let w = offset / (e.height.sigma * e.height.sigma)
    level.add(w)
    drift.add(w * (dt - center))
  }
  let mean_offset = level.value() / sum
  let correction = drift.value() / tt
  let slope = initial_rate + correction
  // The intercept belongs to the stored timestamp, not the unrounded center.
  let base = line_value(h0, initial_rate, t0, reference_time)
  let intercept = base + (mean_offset - correction * time_tail)
  let scatter = LevelSum::new()
  for i, e in series {
    let residual = offsets[i] -
      mean_offset -
      correction * (e.time - t0 - center)
    let predicted = line_value(intercept, slope, reference_time, e.time)
    guard (e.height.value - predicted - residual).abs() <=
      e.height.sigma + 1.0e-12 * residual.abs() else {
      raise Numeric(
        "trend lost height precision; use relative heights and times",
      )
    }
    let z = residual / e.height.sigma
    scatter.add(z * z)
  }
  {
    reference_time,
    reference_height: { value: intercept, sigma: 1.0 / sum.sqrt(), },
    rate: { value: slope, sigma: 1.0 / tt.sqrt(), },
    weighted_sum: scatter.value(),
    degrees: series.length() - 2,
  }
}

///|
fn line_value(
  h : Double,
  slope : Double,
  origin : Double,
  time : Double,
) -> Double {
  let (dt, tail) = two_sum(time, -origin)
  let (value, error) = two_sum(h, dt * slope)
  value + (error + product_tail(dt, slope) + tail * slope)
}

///|
pub fn Trend::predict(self : Trend, time : Double) -> Estimate raise LevelError {
  guard time.is_finite() && time.abs() <= 1.0e12 else {
    raise Invalid("prediction time")
  }
  let delta = time - self.reference_time
  let value = line_value(
    self.reference_height.value,
    self.rate.value,
    self.reference_time,
    time,
  )
  let a = self.reference_height.sigma
  let b = delta * self.rate.sigma
  let sigma = (a * a + b * b).sqrt()
  guard value.is_finite() && sigma.is_finite() else {
    raise Numeric("prediction overflow")
  }
  { value, sigma, }
}
