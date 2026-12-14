///|
fn run() -> Unit raise @level.LevelError {
  let book = @level.parse_survey(
    "M,A,100\nD,A,B,1.002,2\nD,B,C,0.501,2\nD,A,C,1.500,2",
  )
  let output = book.report(3.0)
  println(output.heights)
  println(output.residuals)
  println(output.checks)
}

///|
fn main {
  run() catch {
    _ => abort("invalid survey")
  }
}
