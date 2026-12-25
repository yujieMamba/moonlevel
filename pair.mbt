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
  let (sum, carry) = two_sum(forward.rise, backward.rise)
  let disagreement = sum +
    (carry + decimal_tail(forward.rise) + decimal_tail(backward.rise))
  let sigma = (v + w).sqrt()
  let standardized = disagreement / sigma
  let merged : Shot = {
    start: forward.start,
    end: forward.end,
    rise: if v <= w {
      forward.rise - disagreement * (v / (v + w))
    } else {
      -backward.rise + disagreement * (w / (v + w))
    },
    sigma: (v * w / (v + w)).sqrt(),
  }
  // The combined estimate can be more precise than any admissible raw shot.
  {
    merged,
    disagreement,
    sigma,
    standardized,
    accepted: meets_cutoff(cutoff, standardized.abs()),
  }
}

///|
/// Whether the merged estimate is a valid raw shot (check actual network size separately).
/// Check accepted separately: a rejected pair is still available for review.
pub fn PairCheck::can_insert(self : PairCheck) -> Bool {
  check_shot(self.merged, 256) catch {
    _ => return false
  }
  true
}

///|
// Inclusive comparison in either direction. Only allow roundoff relative
// to the operands; there is no absolute dead zone near zero.
fn meets_cutoff(value : Double, minimum : Double) -> Bool {
  value >= minimum || minimum - value <= 128.0 * 2.220446049250313e-16 * minimum
}
