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
  let sum_tt = LevelSum::new()
  let sum_th = LevelSum::new()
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
    // Carry subtraction and product tails through both normal equations.
    // Large opposite time-height products can cancel down to a tiny drift.
    let (w, low) = shot_weight(sigma)
    weight.add(w)
    weight.add(low)
    let dt = LevelSum::new(initial=e.time)
    dt.add(-t0)
    let dh = LevelSum::new(initial=e.height.value)
    dh.add(-h0)
    let wt = LevelSum::new()
    wt.add_scaled(dt, w)
    wt.add_scaled(dt, low)
    sum_t.add_scaled(wt, 1.0)
    sum_h.add_scaled(dh, w)
    sum_h.add_scaled(dh, low)
    sum_tt.add_product(wt, dt)
    sum_th.add_product(wt, dh)
  }
  let sum = weight.value()
  let determinant = sum_tt.times(weight).minus(sum_t.times(sum_t))
  let tt = determinant.value() / sum
  guard tt > 1.0e-24 else { raise Numeric("time spread too small") }
  let center = sum_t.quotient(weight)
  let timestamp = center.copy()
  timestamp.add(t0)
  let reference_time = timestamp.value()
  timestamp.add(-reference_time)
  guard timestamp.value().abs() <= 1.0e-6 * (tt / sum).sqrt() else {
    raise Numeric("epoch center lost precision; use relative times")
  }
  let rate = sum_th
    .times(weight)
    .minus(sum_t.times(sum_h))
    .quotient(determinant)
  let mean = sum_h.quotient(weight)
  let base = mean.minus(timestamp.times(rate))
  base.add(h0)
  let slope = rate.value()
  let intercept = base.value()
  let scatter = LevelSum::new()
  for e in series {
    let dt = LevelSum::new(initial=e.time)
    dt.add(-t0)
    let dh = LevelSum::new(initial=e.height.value)
    dh.add(-h0)
    let residual = dh.minus(mean).minus(dt.minus(center).times(rate)).value()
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
