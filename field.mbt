///|
pub(all) struct Reading {
  back : Double
  fore : Double
  back_m : Double
  fore_m : Double
}

///|
pub(all) struct Run {
  shot : Shot
  distance_m : Double
  imbalance_m : Double
  max_imbalance_m : Double
  turns : Array[Double]
}

///|
/// Reduce successive setups between two station IDs. The calibration is the
/// signed reading error in mm per metre of sight, subtracted from each sight.
pub fn reduce_run(
  start : Int32,
  end : Int32,
  book : Array[Reading],
  mm_per_sqrt_km : Double,
  collimation~ : Double = 0.0,
) -> Run raise LevelError {
  guard start >= 0 && end >= 0 && start != end && start < 256 && end < 256 else {
    raise Invalid("run endpoints")
  }
  guard !book.is_empty() && book.length() <= 8192 else {
    raise Invalid("field book size")
  }
  guard mm_per_sqrt_km > 0.0 &&
    mm_per_sqrt_km.is_finite() &&
    collimation.is_finite() else {
    raise Invalid("instrument parameters")
  }
  let distance = LevelSum::new()
  let imbalance = LevelSum::new()
  let mut max_imbalance_m = 0.0
  let rises = LevelSum::new()
  let turns = []
  for row in book {
    check_value(row.back)
    check_value(row.fore)
    guard row.back_m > 0.0 &&
      row.back_m <= 1000.0 &&
      row.fore_m > 0.0 &&
      row.fore_m <= 1000.0 else {
      raise Invalid("sight distance")
    }
    // Accumulate both sights separately: rounding a pair first can lose
    // information that a compensated running sum cannot recover.
    let back_tail = decimal_tail(row.back_m)
    let fore_tail = decimal_tail(row.fore_m)
    let offset = row.back_m - row.fore_m + (back_tail - fore_tail)
    distance.add(row.back_m)
    distance.add(row.fore_m)
    distance.add(back_tail + fore_tail)
    imbalance.add(row.back_m)
    imbalance.add(-row.fore_m)
    imbalance.add(back_tail - fore_tail)
    max_imbalance_m = max_imbalance_m.max(offset.abs())
    rises.add_reading(row.back)
    rises.add_reading(-row.fore)
    let value = calibrated_rise(rises, imbalance, collimation)
    check_value(value)
    turns.push(value)
  }
  let distance_m = distance.value()
  let imbalance_m = imbalance.value()
  let sigma = derived_sigma(
    mm_per_sqrt_km * (distance_m / 1000.0).sqrt() / 1000.0,
  )
  let shot : Shot = { start, end, rise: turns[turns.length() - 1], sigma, }
  check_shot(shot, 256)
  { shot, distance_m, imbalance_m, max_imbalance_m, turns, }
}

///|
// Correct the cumulative reading once per turn. Carry the low parts of the
// metre conversion and the product through the final subtraction: the
// correction can be nearly as large as the uncorrected reading.
fn calibrated_rise(
  rises : LevelSum,
  imbalance : LevelSum,
  calibration : Double,
) -> Double {
  if calibration == 0.0 {
    return rises.value()
  }
  let scale = calibration / 1000.0
  let d = imbalance.value()
  let correction = d * scale
  // Avoid overflowing the splitter on unbounded instrument parameters.
  if calibration.abs() > 1.0e290 {
    return rises.value(offset=-correction)
  }
  let remainder = calibration -
    scale * 1000.0 -
    product_tail(scale, 1000.0) +
    decimal_tail(calibration)
  let tail = product_tail(d, scale) +
    d * (remainder / 1000.0) +
    imbalance.value(offset=-d) * scale
  let residual = rises.copy()
  residual.add(-correction)
  residual.value(offset=-tail)
}
