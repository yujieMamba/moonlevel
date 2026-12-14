///|
fn run() -> Unit raise @level.LevelError {
  let outward = @level.reduce_run(
    0,
    1,
    [
      { back: 1.52, fore: 1.02, back_m: 55.0, fore_m: 45.0, },
      { back: 1.25, fore: 0.75, back_m: 50.0, fore_m: 50.0, },
    ],
    2.0,
    collimation=0.02,
  )
  let inward = @level.reduce_run(
    1,
    0,
    [{ back: 0.4, fore: 1.399, back_m: 100.0, fore_m: 100.0, }],
    2.0,
  )
  let pair = @level.check_pair(outward.shot, inward.shot, 2.5)
  println("misclosure (mm) = \{pair.disagreement * 1000.0}")
  if pair.accepted {
    println("merged rise (m) = \{pair.merged.rise}")
  } else {
    println("repeat both runs")
  }
}

///|
fn main {
  run() catch {
    _ => abort("invalid field readings")
  }
}
