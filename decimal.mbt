///|
// Recover the low part of a fixed-point reading without widening a decision
// threshold. Within the table grammar (<=15 digits, <=14 decimal places),
// different decimal values round to distinct Doubles. Both integer operands
// are exact. Only use a candidate if its division round-trips bit-for-bit;
// otherwise keep the caller's binary value. The product error is needed
// even when x * scale rounds to the exact integer.
// A sigma imported in mm can have three more decimal places in metres.
fn reading_tail(x : Double, places : Int32) -> Double? {
  let magnitude = x.abs()
  let mut scale = 1.0
  for _ in 0..<(places + 1) {
    let scaled = magnitude * scale
    if scaled >= 1.0e15 {
      break
    }
    let ticks = (scaled + 0.5).to_int64().to_double()
    if ticks / scale == magnitude {
      let tail = (ticks - scaled - product_tail(magnitude, scale)) / scale
      return Some(if x < 0.0 { -tail } else { tail })
    }
    scale *= 10.0
  }
  None
}

///|
fn decimal_tail(x : Double, places~ : Int32 = 14) -> Double {
  reading_tail(x, places).unwrap_or(0.0)
}

///|
// A standalone Shot has no provenance. A derived reading may round to
// exactly the same bits as a decimal literal. Account for both the rounding
// of that Double and the decimal correction used in the residual. Parsed
// tables have known decimal provenance and do not use this fallback.
fn rise_roundoff(rise : Double) -> Double {
  rise.abs() * 1.1102230246251565e-16 + decimal_tail(rise).abs()
}

///|
fn LevelSum::add_reading(self : LevelSum, reading : Double) -> Unit {
  self.add(reading)
  self.add(decimal_tail(reading))
}
