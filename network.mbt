///|
#derive(@debug.Debug)
pub(all) suberror LevelError {
  Invalid(String)
  Unanchored(Int32)
  Numeric(String)
  TooLarge(String)
}

///|
pub(all) struct Mark {
  point : Int32
  height : Double
}

///|
pub(all) struct Shot {
  start : Int32
  end : Int32
  rise : Double
  sigma : Double
}

///|
struct Network {
  count : Int32
  control : Array[Double?]
  edges : Array[Shot]
  decimal_source : Bool
}

///|
fn check_point(p : Int32, n : Int32) -> Unit raise LevelError {
  guard p >= 0 && p < n else { raise Invalid("point index \{p}") }
}

///|
fn check_value(x : Double) -> Unit raise LevelError {
  guard x.is_finite() && x.abs() <= 1000000.0 else {
    raise Invalid("height or reading outside supported range")
  }
}

///|
fn check_shot(e : Shot, n : Int32) -> Unit raise LevelError {
  check_point(e.start, n)
  check_point(e.end, n)
  guard e.start != e.end else { raise Invalid("self observation") }
  check_value(e.rise)
  guard e.sigma.is_finite() && e.sigma >= 0.000001 && e.sigma <= 100.0 else {
    raise Invalid("sigma outside [1e-6,100] m")
  }
}

///|
pub fn Network::new(
  count : Int32,
  marks : Array[Mark],
  shots : Array[Shot],
) -> Network raise LevelError {
  guard count >= 2 && count <= 256 else { raise TooLarge("2..256 points") }
  guard shots.length() > 0 && shots.length() <= 8192 else {
    raise TooLarge("1..8192 shots")
  }
  guard marks.length() <= count else { raise Invalid("too many controls") }
  let control = Array::make(count, None)
  for m in marks {
    check_point(m.point, count)
    check_value(m.height)
    guard control[m.point] is None else { raise Invalid("duplicate control") }
    control[m.point] = Some(m.height)
  }
  for e in shots {
    check_shot(e, count)
  }
  { count, control, edges: shots.copy(), decimal_source: false, }
}

///|
pub fn Network::size(self : Network) -> Int32 {
  self.count
}

///|
pub fn Network::observations(self : Network) -> Array[Shot] {
  self.edges.copy()
}

///|
pub fn Network::benchmark(
  self : Network,
  p : Int32,
) -> Double? raise LevelError {
  check_point(p, self.count)
  self.control[p]
}

///|
// Only derived sigmas undergo sqrt and unit conversion. Snap outward
// roundoff at the two closed endpoints, never relax raw shot validation.
fn derived_sigma(s : Double) -> Double {
  let guard_band = 4.0 * 2.220446049250313e-16
  if s < 1.0e-6 && s >= 1.0e-6 * (1.0 - guard_band) {
    1.0e-6
  } else if s > 100.0 && s <= 100.0 * (1.0 + guard_band) {
    100.0
  } else {
    s
  }
}
