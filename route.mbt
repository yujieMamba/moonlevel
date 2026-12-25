///|
pub(all) struct RoutePoint {
  point : Int32
  variance_fraction : Double
  correction : Double
  elevation : Estimate
}

///|
/// A single open chain with exact end heights. Independent leg variances
/// determine the correction fractions and the conditional interior variance.
pub fn balance_route(
  legs : Array[Shot],
  initial : Double,
  final_height : Double,
) -> Array[RoutePoint] raise LevelError {
  check_value(initial)
  check_value(final_height)
  guard !legs.is_empty() && legs.length() < 256 else {
    raise Invalid("route length")
  }
  let total = LevelSum::new()
  let rise = LevelSum::new(initial~)
  rise.add(decimal_tail(initial))
  let seen = Array::make(256, false)
  let mut last = legs[0].start
  for e in legs {
    check_shot(e, 256)
    guard e.start == last else { raise Invalid("route discontinuity") }
    seen[e.start] = true
    guard !seen[e.end] else { raise Invalid("route revisits point") }
    last = e.end
    rise.add_reading(e.rise)
    total.add(e.sigma * e.sigma)
  }
  rise.add_reading(-final_height)
  let error = -rise.value()
  let suffix = Array::make(legs.length() + 1, 0.0)
  let remaining = LevelSum::new()
  for index = legs.length() - 1; index >= 0; index = index - 1 {
    let sigma = legs[index].sigma
    remaining.add(sigma * sigma)
    suffix[index] = remaining.value()
  }
  let variance = LevelSum::new()
  let raw = LevelSum::new(initial~)
  raw.add(decimal_tail(initial))
  let result = [
    RoutePoint::{
      point: legs[0].start,
      variance_fraction: 0.0,
      correction: 0.0,
      elevation: { value: initial, sigma: 0.0, },
    },
  ]
  for i, e in legs {
    raw.add_reading(e.rise)
    variance.add(e.sigma * e.sigma)
    let fraction = variance.value() / total.value()
    let correction = error * fraction
    let value = if i == legs.length() - 1 {
      final_height
    } else {
      // Evaluate (raw * total - misclosure * prefix) / total without
      // first rounding the correction to an absolute height increment.
      let numerator = LevelSum::new()
      let scale = 1099511627776.0
      numerator.add_scaled(raw, total.high * scale)
      for part in total.parts {
        numerator.add_scaled(raw, part * scale)
      }
      numerator.add_scaled(rise, -variance.high * scale)
      for part in variance.parts {
        numerator.add_scaled(rise, -part * scale)
      }
      numerator.value() / (total.value() * scale)
    }
    let sigma = (fraction * suffix[i + 1]).sqrt()
    result.push({
      point: e.end,
      variance_fraction: fraction,
      correction,
      elevation: { value, sigma, },
    })
  }
  result
}
