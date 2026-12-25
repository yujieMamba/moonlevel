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
  let mut distance_m = 0.0
  let mut imbalance_m = 0.0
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
    let offset = row.back_m - row.fore_m
    distance_m += row.back_m + row.fore_m
    imbalance_m += offset
    max_imbalance_m = max_imbalance_m.max(offset.abs())
    rises.add(row.back)
    rises.add(-row.fore)
    rises.add(-offset * collimation / 1000.0)
    check_value(rises.value())
    turns.push(rises.value())
  }
  let sigma = mm_per_sqrt_km * (distance_m / 1000.0).sqrt() / 1000.0
  let shot : Shot = { start, end, rise: rises.value(), sigma, }
  check_shot(shot, 256)
  { shot, distance_m, imbalance_m, max_imbalance_m, turns, }
}
