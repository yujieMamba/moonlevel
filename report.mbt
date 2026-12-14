///|
pub(all) struct Tables {
  heights : String
  residuals : String
  checks : String
}

///|
/// Export three machine-readable tables. Station identifiers originate from
/// the validated grammar. Blank standardized residuals mean untestable lines.
pub fn Survey::report(
  self : Survey,
  cutoff : Double,
) -> Tables raise LevelError {
  let q = self.net.adjust().precision()
  let d = q.diagnose()
  let flags = Array::make(d.rows.length(), false)
  for i in d.flagged(cutoff) {
    flags[i] = true
  }
  let heights = StringBuilder()
  let residuals = StringBuilder()
  let checks = StringBuilder()
  heights.write_string("station,fixed,height_m,sigma_mm\n")
  for i, name in self.names {
    let h = q.elevation(i)
    let fixed = self.net.control[i] is Some(_)
    let mm = h.sigma * 1000.0
    heights.write_string("\{name},\{fixed},\{h.value},\{mm}\n")
  }
  residuals.write_string(
    "index,from,to,observed_m,fitted_m,correction_mm,redundancy,z,flagged\n",
  )
  for row in d.rows {
    let i = row.index
    let e = self.net.edges[i]
    let a = self.names[e.start]
    let b = self.names[e.end]
    let mm = row.correction * 1000.0
    let z = match row.standardized {
      None => ""
      Some(x) => x.to_string()
    }
    residuals.write_string(
      "\{i},\{a},\{b},\{e.rise},\{row.fitted},\{mm},\{row.redundancy},\{z},\{flags[i]}\n",
    )
  }
  checks.write_string("chord,legs,misclosure_mm,sigma_mm,z\n")
  for cycle in self.net.circuits() {
    let c = cycle.result
    let mm = c.misclosure * 1000.0
    let sigma = c.sigma * 1000.0
    let chord = cycle.steps[0].index
    checks.write_string(
      "\{chord},\{cycle.steps.length()},\{mm},\{sigma},\{c.standardized}\n",
    )
  }
  {
    heights: heights.to_string(),
    residuals: residuals.to_string(),
    checks: checks.to_string(),
  }
}
