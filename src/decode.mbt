// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// CSS Color 4 recursive-descent parser.

///|
fn parse_hex(cursor : Cursor) -> Color raise Refused {
  let start = cursor.at
  cursor.bump()
  let digits_start = cursor.at
  while is_hex_digit(cursor.peek()) {
    cursor.bump()
  }
  let count = cursor.at - digits_start
  if count != 3 && count != 4 && count != 6 && count != 8 {
    cursor.at = start
    raise cursor.unexpected("three, four, six or eight hexadecimal digits")
  }
  let digit = fn(index : Int32) {
    hex_value(cursor.text.unsafe_get(digits_start + index).to_int())
  }
  let pair = fn(index : Int32) { digit(index) * 16 + digit(index + 1) }
  if count == 3 {
    Color::rgb(digit(0) * 17, digit(1) * 17, digit(2) * 17)
  } else if count == 4 {
    Color::rgb(
      digit(0) * 17,
      digit(1) * 17,
      digit(2) * 17,
      alpha=digit(3).to_double() / 15.0,
    )
  } else if count == 6 {
    Color::rgb(pair(0), pair(2), pair(4))
  } else {
    Color::rgb(pair(0), pair(2), pair(4), alpha=pair(6).to_double() / 255.0)
  }
}

///|
fn parse_rgb(cursor : Cursor) -> Color raise Refused {
  let first = read_term(cursor)
  if cursor.at_comma() {
    return parse_rgb_legacy(cursor, first)
  }
  let red = convert_term(first, Channel, cursor)
  let green = parse_component_after_space(cursor, Channel)
  let blue = parse_component_after_space(cursor, Channel)
  let alpha = parse_alpha(cursor)
  Color::srgb(red, green, blue, alpha~)
}

///|
fn parse_rgb_legacy(cursor : Cursor, first : Term) -> Color raise Refused {
  ignore(cursor.eat(0x2C))
  cursor.skip_spaces()
  let second = read_term(cursor)
  cursor.skip_spaces()
  if !cursor.eat(0x2C) {
    raise cursor.unexpected("a comma")
  }
  cursor.skip_spaces()
  let third = read_term(cursor)
  let alpha = if cursor.at_comma() {
    ignore(cursor.eat(0x2C))
    cursor.skip_spaces()
    legacy_alpha(cursor, read_term(cursor))
  } else {
    cursor.skip_spaces()
    1.0
  }
  let (r, g, b) = match (first.kind, second.kind, third.kind) {
    (Number(r), Number(g), Number(b)) =>
      (clamp01(r / 255.0), clamp01(g / 255.0), clamp01(b / 255.0))
    (Percent(r), Percent(g), Percent(b)) =>
      (clamp01(r / 100.0), clamp01(g / 100.0), clamp01(b / 100.0))
    (Missing, _, _) | (_, Missing, _) | (_, _, Missing) =>
      raise cursor.unexpected("numbers, because `none` is modern syntax")
    _ =>
      raise cursor.unexpected("three numbers or three percentages, not a mix")
  }
  Color::srgb(r, g, b, alpha~)
}

///|
fn parse_hsl(cursor : Cursor) -> Color raise Refused {
  let first = read_term(cursor)
  if cursor.at_comma() {
    let hue = match first.kind {
      Number(value) => wrap_hue(value)
      Angle(degrees) => wrap_hue(degrees)
      _ => raise cursor.unexpected("a number or angle for the hue")
    }
    ignore(cursor.eat(0x2C))
    cursor.skip_spaces()
    let saturation = read_term(cursor)
    cursor.skip_spaces()
    if !cursor.eat(0x2C) {
      raise cursor.unexpected("a comma")
    }
    cursor.skip_spaces()
    let lightness = read_term(cursor)
    let (saturation, lightness) = match (saturation.kind, lightness.kind) {
      (Percent(s), Percent(l)) => (clamp01(s / 100.0), clamp01(l / 100.0))
      (Missing, _) | (_, Missing) =>
        raise cursor.unexpected("percentages, because `none` is modern syntax")
      _ => raise cursor.unexpected("percentages for saturation and lightness")
    }
    let alpha = if cursor.at_comma() {
      ignore(cursor.eat(0x2C))
      cursor.skip_spaces()
      legacy_alpha(cursor, read_term(cursor))
    } else {
      cursor.skip_spaces()
      1.0
    }
    Color::hsl(hue, saturation, lightness, alpha~)
  } else {
    let hue = convert_term(first, Hue, cursor)
    let saturation = parse_component_after_space(cursor, Percentage)
    let lightness = parse_component_after_space(cursor, Percentage)
    let alpha = parse_alpha(cursor)
    Color::hsl(hue, saturation, lightness, alpha~)
  }
}

///|
fn parse_hwb(cursor : Cursor) -> Color raise Refused {
  let hue = parse_component(cursor, Hue)
  let whiteness = parse_component_after_space(cursor, Percentage)
  let blackness = parse_component_after_space(cursor, Percentage)
  let alpha = parse_alpha(cursor)
  Color::hwb(hue, whiteness, blackness, alpha~)
}

///|
fn parse_lab(cursor : Cursor) -> Color raise Refused {
  let lightness = parse_component(cursor, Light(100.0))
  let a = parse_component_after_space(cursor, Scaled(125.0))
  let b = parse_component_after_space(cursor, Scaled(125.0))
  let alpha = parse_alpha(cursor)
  Color::lab(lightness, a, b, alpha~)
}

///|
fn parse_lch(cursor : Cursor) -> Color raise Refused {
  let lightness = parse_component(cursor, Light(100.0))
  let chroma = parse_component_after_space(cursor, Scaled(150.0))
  let hue = parse_component_after_space(cursor, Hue)
  let alpha = parse_alpha(cursor)
  Color::lch(lightness, non_negative(chroma), hue, alpha~)
}

///|
fn parse_oklab(cursor : Cursor) -> Color raise Refused {
  let lightness = parse_component(cursor, Light(1.0))
  let a = parse_component_after_space(cursor, Scaled(0.4))
  let b = parse_component_after_space(cursor, Scaled(0.4))
  let alpha = parse_alpha(cursor)
  Color::oklab(lightness, a, b, alpha~)
}

///|
fn parse_oklch(cursor : Cursor) -> Color raise Refused {
  let lightness = parse_component(cursor, Light(1.0))
  let chroma = parse_component_after_space(cursor, Scaled(0.4))
  let hue = parse_component_after_space(cursor, Hue)
  let alpha = parse_alpha(cursor)
  Color::oklch(lightness, non_negative(chroma), hue, alpha~)
}

///|
fn parse_color_function(cursor : Cursor) -> Color raise Refused {
  cursor.skip_spaces()
  if !is_name_start(cursor.peek()) {
    raise cursor.unexpected("a colour space")
  }
  let start = cursor.at
  let name = cursor.ident()
  let space = match Space::of(name) {
    Some(space) =>
      if space.is_predefined() {
        space
      } else {
        raise Unknown(at=start, got=name.to_owned())
      }
    None => raise Unknown(at=start, got=name.to_owned())
  }
  let first = parse_component_after_space(cursor, Fraction)
  let second = parse_component_after_space(cursor, Fraction)
  let third = parse_component_after_space(cursor, Fraction)
  let alpha = parse_alpha(cursor)
  Color::of(space, first, second, third, alpha~)
}

///|
fn parse_keyword(word : StringView, at : Int32) -> Color raise Refused {
  if word.equal_ignore_ascii_case("transparent") {
    return Color::transparent()
  }
  if word.equal_ignore_ascii_case("currentcolor") {
    return Color::current()
  }
  match Color::of_name(word) {
    Some(color) => color
    None => raise Unknown(at~, got=word.to_owned())
  }
}

///|
fn parse_function(
  cursor : Cursor,
  name : StringView,
  at : Int32,
) -> Color raise Refused {
  cursor.skip_spaces()
  let key = name.to_lower()
  let color = if key.equal("rgb") || key.equal("rgba") {
    parse_rgb(cursor)
  } else if key.equal("hsl") || key.equal("hsla") {
    parse_hsl(cursor)
  } else if key.equal("hwb") {
    parse_hwb(cursor)
  } else if key.equal("lab") {
    parse_lab(cursor)
  } else if key.equal("lch") {
    parse_lch(cursor)
  } else if key.equal("oklab") {
    parse_oklab(cursor)
  } else if key.equal("oklch") {
    parse_oklch(cursor)
  } else if key.equal("color") {
    parse_color_function(cursor)
  } else {
    raise Unknown(at~, got=name.to_owned())
  }
  cursor.skip_spaces()
  if !cursor.eat(0x29) {
    raise cursor.unexpected("the closing parenthesis")
  }
  color
}

///|
/// Decode a CSS Color 4 value.
pub fn Color::decode(text : StringView) -> Color raise Refused {
  let cursor = Cursor::new(text)
  cursor.skip_spaces()
  let color = if cursor.peek() == 0x23 {
    parse_hex(cursor)
  } else if is_name_start(cursor.peek()) {
    let start = cursor.at
    let word = cursor.ident()
    if cursor.peek() == 0x28 {
      cursor.bump()
      parse_function(cursor, word, start)
    } else {
      parse_keyword(word, start)
    }
  } else {
    raise cursor.unexpected("a colour")
  }
  cursor.skip_spaces()
  if !cursor.done() {
    raise cursor.unexpected("end of input")
  }
  color
}

///|
/// Read a colour, or `None` where the text is not one.
pub fn Color::decode_opt(text : StringView) -> Color? {
  Some(Color::decode(text)) catch {
    _ => None
  }
}
