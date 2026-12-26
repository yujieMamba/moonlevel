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
  // Form the signed numerator before dividing. Subtracting half a
  // rounded disagreement can destroy the entire near-zero mean.
  let left = LevelSum::new()
  left.add_reading(forward.rise)
  let right = LevelSum::new()
  right.add_reading(-backward.rise)
  let numerator = LevelSum::new()
  let denominator = LevelSum::new()
  add_pair_term(numerator, denominator, left, backward.sigma)
  add_pair_term(numerator, denominator, right, forward.sigma)
  // Correct the quotient with the unrounded remainder. Even one ulp in
  // the pooled rise can change a later small displacement at its cutoff.
  let mean = numerator.quotient(denominator).value()
  let merged : Shot = {
    start: forward.start,
    end: forward.end,
    rise: mean
    .max(forward.rise.min(-backward.rise))
    .min(forward.rise.max(-backward.rise)),
    sigma: derived_sigma((v * w / (v + w)).sqrt()),
  }
  // Opposite collimation corrections can recur in binary. Only account
  // for lost input bits when deciding, never alter the reported residual.
  let uncertainty = (rise_roundoff(forward.rise) + rise_roundoff(backward.rise)) /
    sigma
  // The combined estimate can be more precise than any admissible raw shot.
  {
    merged,
    disagreement,
    sigma,
    standardized,
    accepted: meets_cutoff(cutoff + uncertainty, standardized.abs()),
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

///|
// After clearing the inverse variances, each reading is multiplied by
// the other run's variance. Keep the same expansion in both sums.
fn add_pair_term(
  numerator : LevelSum,
  denominator : LevelSum,
  reading : LevelSum,
  sigma : Double,
) -> Unit {
  let scale = 1048576.0 // common 2^20 factor before squaring
  let high = sigma * scale
  let low = decimal_tail(sigma, places=17) * scale
  let s = LevelSum::new(initial=high)
  s.add(low)
  let variance = s.times(s)
  denominator.add_scaled(variance, 1.0)
  numerator.add_product(reading, variance)
}
