///|
pub(all) struct PairCheck {
  merged : Shot
  disagreement : Double
  sigma : Double
  standardized : Double
  accepted : Bool
}

///|
/// Compare independent forward and return runs, expressing the weighted
/// average in the forward direction. Rejected pairs remain visible.
pub fn check_pair(
  forward : Shot,
  backward : Shot,
  cutoff : Double,
) -> PairCheck raise LevelError {
  check_shot(forward, 256)
  check_shot(backward, 256)
  guard forward.start == backward.end && forward.end == backward.start else {
    raise Invalid("expected reciprocal endpoints")
  }
  guard cutoff > 0.0 && cutoff.is_finite() else { raise Invalid("pair cutoff") }
  let v = forward.sigma * forward.sigma
  let w = backward.sigma * backward.sigma
  let disagreement = forward.rise + backward.rise
  let sigma = (v + w).sqrt()
  let standardized = disagreement / sigma
  let merged : Shot = {
    start: forward.start,
    end: forward.end,
    rise: (forward.rise * w - backward.rise * v) / (v + w),
    sigma: (v * w / (v + w)).sqrt(),
  }
  check_shot(merged, 256)
  {
    merged,
    disagreement,
    sigma,
    standardized,
    accepted: standardized.abs() <= cutoff,
  }
}
