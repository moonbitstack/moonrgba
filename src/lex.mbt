// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// CSS colour lexer cursor and number/angle/percentage terms.

///|
priv struct Cursor {
  text : StringView
  length : Int32
  mut at : Int32
}

///|
fn Cursor::new(text : StringView) -> Cursor {
  { text, length: text.length(), at: 0, }
}

///|
fn Cursor::done(self : Cursor) -> Bool {
  self.at >= self.length
}

///|
fn Cursor::peek(self : Cursor) -> Int32 {
  if self.done() {
    -1
  } else {
    self.text.unsafe_get(self.at).to_int()
  }
}

///|
fn Cursor::bump(self : Cursor) -> Unit {
  if !self.done() {
    self.at = self.at + 1
  }
}

///|
fn Cursor::eat(self : Cursor, code : Int32) -> Bool {
  if self.peek() == code {
    self.bump()
    true
  } else {
    false
  }
}

///|
fn Cursor::offset(self : Cursor) -> Int32 {
  self.at
}

///|
fn Cursor::got_from(self : Cursor, start : Int32) -> String {
  if start >= self.length {
    return "end of input"
  }
  let stop = if start + 12 < self.length { start + 12 } else { self.length }
  self.text.clamped_view(start~, end=stop).to_owned()
}

///|
fn Cursor::got(self : Cursor) -> String {
  self.got_from(self.at)
}

///|
fn Cursor::unexpected(self : Cursor, want : String) -> Refused {
  Unexpected(at=self.offset(), got=self.got(), want~)
}

///|
fn Cursor::unknown(self : Cursor, got : String) -> Refused {
  Unknown(at=self.offset(), got~)
}

///|
fn is_space(code : Int32) -> Bool {
  code == 0x20 || code == 0x09 || code == 0x0A || code == 0x0D || code == 0x0C
}

///|
fn is_digit(code : Int32) -> Bool {
  code >= 0x30 && code <= 0x39
}

///|
fn is_name_start(code : Int32) -> Bool {
  (code >= 0x61 && code <= 0x7A) ||
  (code >= 0x41 && code <= 0x5A) ||
  code == 0x5F
}

///|
fn is_name_char(code : Int32) -> Bool {
  is_name_start(code) || is_digit(code) || code == 0x2D
}

///|
fn is_hex_digit(code : Int32) -> Bool {
  is_digit(code) ||
  (code >= 0x61 && code <= 0x66) ||
  (code >= 0x41 && code <= 0x46)
}

///|
fn hex_value(code : Int32) -> Int32 {
  if is_digit(code) {
    code - 0x30
  } else if code >= 0x61 {
    code - 0x61 + 10
  } else {
    code - 0x41 + 10
  }
}

///|
fn Cursor::skip_spaces(self : Cursor) -> Unit {
  while !self.done() {
    if is_space(self.peek()) {
      self.bump()
    } else if self.peek() == '/' &&
      self.at + 1 < self.length &&
      self.text.unsafe_get(self.at + 1).to_int() == 0x2A {
      self.bump()
      self.bump()
      while !self.done() {
        if self.peek() == 0x2A &&
          self.at + 1 < self.length &&
          self.text.unsafe_get(self.at + 1).to_int() == 0x2F {
          self.bump()
          self.bump()
          break
        }
        self.bump()
      }
    } else {
      break
    }
  }
}

///|
fn Cursor::ident(self : Cursor) -> StringView {
  let start = self.at
  while is_name_char(self.peek()) {
    self.bump()
  }
  self.text.clamped_view(start~, end=self.at)
}

///|
fn Cursor::at_comma(self : Cursor) -> Bool {
  self.skip_spaces()
  self.peek() == 0x2C
}

///|
priv struct Term {
  kind : TermKind
  at : Int32
}

///|
priv enum TermKind {
  Missing
  Number(Double)
  Percent(Double)
  Angle(Double)
}

///|
priv enum Wanted {
  Channel
  Fraction
  Percentage
  Scaled(Double)
  Hue
  Alpha
  Light(Double)
}

///|
fn parse_number(cursor : Cursor) -> Double raise Refused {
  let start = cursor.at
  let mut sign = 1.0
  if cursor.eat(0x2D) {
    sign = -1.0
  } else {
    ignore(cursor.eat(0x2B))
  }
  let mut value = 0.0
  let mut digits = 0
  while is_digit(cursor.peek()) {
    value = value * 10.0 + (cursor.peek() - 0x30).to_double()
    digits = digits + 1
    cursor.bump()
  }
  if cursor.peek() == 0x2E {
    cursor.bump()
    let mut scale = 0.1
    while is_digit(cursor.peek()) {
      value = value + (cursor.peek() - 0x30).to_double() * scale
      scale = scale / 10.0
      digits = digits + 1
      cursor.bump()
    }
  }
  if digits == 0 {
    cursor.at = start
    raise cursor.unexpected("a number")
  }
  if cursor.peek() == 0x65 || cursor.peek() == 0x45 {
    let mark = cursor.at
    cursor.bump()
    let mut exponent_sign = 1
    if cursor.eat(0x2D) {
      exponent_sign = -1
    } else {
      ignore(cursor.eat(0x2B))
    }
    let mut exponent = 0
    let mut exponent_digits = 0
    while is_digit(cursor.peek()) {
      exponent = exponent * 10 + (cursor.peek() - 0x30)
      exponent_digits = exponent_digits + 1
      cursor.bump()
    }
    if exponent_digits == 0 {
      cursor.at = mark
    } else {
      value = value * @math.pow(10.0, (exponent * exponent_sign).to_double())
    }
  }
  sign * value
}

///|
fn read_term(cursor : Cursor) -> Term raise Refused {
  let at = cursor.at
  if is_name_start(cursor.peek()) {
    let start = cursor.at
    let word = cursor.ident()
    if word.equal_ignore_ascii_case("none") {
      return { kind: Missing, at, }
    }
    cursor.at = start
    raise cursor.unknown(word.to_owned())
  }
  let value = parse_number(cursor)
  if cursor.eat(0x25) {
    return { kind: Percent(value), at, }
  }
  if is_name_start(cursor.peek()) {
    let start = cursor.at
    let unit = cursor.ident()
    let factor = if unit.equal_ignore_ascii_case("deg") {
      Some(1.0)
    } else if unit.equal_ignore_ascii_case("grad") {
      Some(0.9)
    } else if unit.equal_ignore_ascii_case("rad") {
      Some(180.0 / @math.PI)
    } else if unit.equal_ignore_ascii_case("turn") {
      Some(360.0)
    } else {
      None
    }
    match factor {
      Some(factor) => return { kind: Angle(value * factor), at, }
      None => {
        cursor.at = start
        raise cursor.unknown(unit.to_owned())
      }
    }
  }
  { kind: Number(value), at, }
}

///|
fn wrap_hue(degrees : Double) -> Double {
  let wrapped = degrees % 360.0
  if wrapped < 0.0 {
    wrapped + 360.0
  } else {
    wrapped
  }
}

///|
fn parse_component(cursor : Cursor, wanted : Wanted) -> Double raise Refused {
  convert_term(read_term(cursor), wanted, cursor)
}

///|
fn convert_term(
  term : Term,
  wanted : Wanted,
  cursor : Cursor,
) -> Double raise Refused {
  match term.kind {
    Missing => @double.not_a_number
    Angle(degrees) =>
      match wanted {
        Hue => wrap_hue(degrees)
        _ =>
          raise Unexpected(
            at=term.at,
            got=cursor.got_from(term.at),
            want="a number, because only a hue may be an angle",
          )
      }
    Percent(value) =>
      match wanted {
        Hue =>
          raise Unexpected(
            at=term.at,
            got=cursor.got_from(term.at),
            want="a number or angle, not a percentage",
          )
        Channel => clamp01(value / 100.0)
        Fraction => value / 100.0
        Percentage => clamp01(value / 100.0)
        Scaled(scale) => value / 100.0 * scale
        Alpha => clamp01(value / 100.0)
        Light(scale) => clamp01(value / 100.0) * scale
      }
    Number(value) =>
      match wanted {
        Hue => wrap_hue(value)
        Channel => clamp01(value / 255.0)
        Fraction => value
        Percentage => clamp01(value / 100.0)
        Scaled(_) => value
        Alpha => clamp01(value)
        Light(scale) => clamp01(value / scale) * scale
      }
  }
}

///|
fn parse_component_after_space(
  cursor : Cursor,
  wanted : Wanted,
) -> Double raise Refused {
  cursor.skip_spaces()
  parse_component(cursor, wanted)
}

///|
fn legacy_alpha(cursor : Cursor, term : Term) -> Double raise Refused {
  if term.kind is Missing {
    raise cursor.unexpected(
      "a number for alpha, because `none` is modern syntax",
    )
  }
  convert_term(term, Alpha, cursor)
}

///|
fn non_negative(value : Double) -> Double {
  if value.is_nan() {
    value
  } else if value < 0.0 {
    0.0
  } else {
    value
  }
}

///|
fn parse_alpha(cursor : Cursor) -> Double raise Refused {
  cursor.skip_spaces()
  if cursor.eat(0x2F) {
    cursor.skip_spaces()
    let alpha = parse_component(cursor, Alpha)
    cursor.skip_spaces()
    return alpha
  }
  1.0
}
