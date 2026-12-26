///|
/// A compact interchange table with stable point names, in order of first use.
struct Survey {
  names : Array[String]
  net : Network
}

///|
pub fn Survey::network(self : Survey) -> Network {
  self.net
}

///|
pub fn Survey::stations(self : Survey) -> Array[String] {
  self.names.copy()
}

///|
pub fn Survey::station(self : Survey, name : String) -> Int32 raise LevelError {
  for i, s in self.names {
    if s == name {
      return i
    }
  }
  raise Invalid("unknown station")
}

///|
fn intern_station(
  names : Array[String],
  name : String,
  line : Int32,
) -> Int32 raise LevelError {
  guard name.length() > 0 && name.length() <= 48 else {
    raise Invalid("line \{line}: station length")
  }
  for c in name {
    guard c.is_ascii_digit() || c.is_ascii_alphabetic() || c == '_' || c == '-' else {
      raise Invalid("line \{line}: station character")
    }
  }
  for i, s in names {
    if s == name {
      return i
    }
  }
  guard names.length() < 256 else { raise TooLarge("station count") }
  names.push(name)
  names.length() - 1
}

///|
/// Simple fixed-point syntax is deliberate. Field records never accept
/// exponents, NaN or locale-dependent separators.
fn decimal(
  text : String,
  line : Int32,
  divisor~ : Double = 1.0,
) -> Double raise LevelError {
  guard text.length() > 0 && text.length() <= 24 else {
    raise Invalid("line \{line}: number length")
  }
  let mut scale = 1.0
  let mut numerator = 0.0
  let mut sign = 1.0
  let mut dot = false
  let mut digits = 0
  for i, c in text.iter() {
    if i == 0 && (c == '-' || c == '+') {
      if c == '-' {
        sign = -1.0
      }
    } else if c == '.' && !dot && digits > 0 {
      dot = true
    } else if c.is_ascii_digit() {
      digits += 1
      numerator = numerator * 10.0 + (c.to_int() - 48).to_double()
      if dot {
        scale *= 10.0
      }
    } else {
      raise Invalid("line \{line}: invalid decimal")
    }
  }
  guard digits > 0 && digits <= 15 && (!dot || scale > 1.0) else {
    raise Invalid("line \{line}: decimal precision")
  }
  // Convert millimetres before rounding, not via an intermediate Double.
  sign * numerator / (scale * divisor)
}

///|
/// M,name,height_m or D,start,end,rise_m,sigma_mm. Whitespace around
/// fields is ignored. No quotes or embedded field separators are permitted.
pub fn parse_survey(text : String) -> Survey raise LevelError {
  guard text.length() <= 2097152 else { raise TooLarge("survey input") }
  let names = []
  let marks = []
  let shots = []
  let mut line = 0
  let mut offset = 0
  for row in text.split("\n") {
    line += 1
    // split removes LF but retains its paired CR. Count every other
    // code unit, including whitespace and an unpaired CR at EOF.
    let end = offset + row.length()
    let crlf = end < text.length() && row.has_suffix("\r")
    offset = end + 1
    let length = if crlf { row.length() - 1 } else { row.length() }
    guard length <= 256 else { raise TooLarge("line \{line}: record length") }
    let body = row.trim()
    if body.length() == 0 || body.has_prefix("#") {
      continue
    }
    let fields = body.split(",").map(x => x.trim().to_owned()).collect()
    match fields {
      ["M", name, h] => {
        guard marks.length() < 256 else { raise TooLarge("mark count") }
        let point = intern_station(names, name, line)
        let height = decimal(h, line)
        marks.push(Mark::{ point, height, })
      }
      ["D", a, b, h, s] => {
        guard shots.length() < 8192 else { raise TooLarge("shot count") }
        let start = intern_station(names, a, line)
        let end = intern_station(names, b, line)
        let rise = decimal(h, line)
        let sigma = decimal(s, line, divisor=1000.0)
        shots.push(Shot::{ start, end, rise, sigma, })
      }
      _ => raise Invalid("line \{line}: expected M or D record")
    }
  }
  // Only the parser can certify that the original observations were
  // decimal readings, not rounded results of field or pooling operations.
  let net = Network::new(names.length(), marks, shots)
  { names, net: Network::{ ..net, decimal_source: true, }, }
}
