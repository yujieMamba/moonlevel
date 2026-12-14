///|
fn run() -> Unit raise @level.LevelError {
  let initial = @level.parse_survey("M,A,40\nD,A,P,2,2\nD,P,Q,1,2")
  let repeat = @level.parse_survey("M,A,40\nD,A,P,1.999,2\nD,P,Q,0.985,2")
  guard initial.stations() == repeat.stations() else {
    abort("misaligned stations")
  }
  let base = initial.network().adjust().precision()
  let now = repeat.network().adjust().precision()
  let p = repeat.station("Q")
  let event = base.changes(now, 3.0)[p]
  println(
    "movement (mm) = \{event.displacement.value * 1000.0}, flagged = \{event.flagged}",
  )
  let alternatives = now.forecast(p, [
    { start: repeat.station("A"), end: p, sigma: 0.002, },
  ])
  println(
    "sigma after extra line (mm) = \{alternatives[0].target_sigma * 1000.0}",
  )
}

///|
fn main {
  run() catch {
    _ => abort("invalid monitoring data")
  }
}
