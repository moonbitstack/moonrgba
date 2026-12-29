// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// W3C CSS Color 5 expression evaluation: `color-mix()`, `light-dark()`,
// `device-cmyk()`, and relative colour syntax (`from <origin>` with `calc()`).

///|
#derive(Eq, Debug)
pub(all) enum Scheme {
  Light
  Dark
}

///|
pub extend Scheme with Eq::{equal, not_equal}

///|
pub extend Scheme with Debug::{to_repr}

///|
pub(all) struct DecodeOptions {
  scheme : Scheme
  current : Color?
}

///|
pub fn DecodeOptions::default() -> DecodeOptions {
  { scheme: Light, current: None, }
}

///|
/// Decode CSS Color 4 or Color 5 expressions with explicit scheme and
/// `currentcolor` injection.
pub fn Color::decode_with(
  text : StringView,
  options? : DecodeOptions,
) -> Color raise Refused {
  let opts = options.unwrap_or(DecodeOptions::default())
  let trimmed = text.trim()
  let lower = trimmed.to_lower()
  let color = if lower.has_prefix("light-dark(") && lower.has_suffix(")") {
    parse_light_dark(trimmed, opts)
  } else if lower.has_prefix("color-mix(") && lower.has_suffix(")") {
    parse_color_mix(trimmed, opts)
  } else if lower.has_prefix("device-cmyk(") && lower.has_suffix(")") {
    parse_device_cmyk(trimmed)
  } else if (lower.contains("(from ") || lower.contains(" from ")) &&
    lower.has_suffix(")") {
    parse_relative_color(trimmed, opts)
  } else {
    Color::decode(trimmed)
  }
  match opts.current {
    Some(cur) => color.resolve(cur)
    None => color
  }
}

///|
fn split_top_level_commas(text : StringView) -> Array[StringView] {
  let out : Array[StringView] = []
  let mut depth : Int32 = 0
  let mut start : Int32 = 0
  let len = text.length()
  for i = 0; i < len; i = i + 1 {
    let ch = text.unsafe_get(i).to_int()
    if ch == 0x28 {
      depth = depth + 1
    } else if ch == 0x29 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if ch == 0x2C && depth == 0 {
      out.push(text.clamped_view(start~, end=i).trim())
      start = i + 1
    }
  }
  out.push(text.clamped_view(start~, end=len).trim())
  out
}

///|
fn inner_args(text : StringView, fn_len : Int32) -> StringView {
  text.clamped_view(start=fn_len, end=text.length() - 1).trim()
}

///|
fn parse_light_dark(
  text : StringView,
  opts : DecodeOptions,
) -> Color raise Refused {
  let parts = split_top_level_commas(inner_args(text, 11))
  if parts.length() != 2 {
    raise Unexpected(at=0, got=text.to_owned(), want="light-dark(light, dark)")
  }
  match opts.scheme {
    Light => Color::decode_with(parts[0], options=opts)
    Dark => Color::decode_with(parts[1], options=opts)
  }
}

///|
fn split_top_level_spaces(text : StringView) -> Array[StringView] {
  let out : Array[StringView] = []
  let mut depth : Int32 = 0
  let mut start : Int32 = -1
  let len = text.length()
  for i = 0; i < len; i = i + 1 {
    let ch = text.unsafe_get(i).to_int()
    if ch == 0x28 {
      if start < 0 {
        start = i
      }
      depth = depth + 1
    } else if ch == 0x29 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if is_space(ch) && depth == 0 {
      if start >= 0 {
        out.push(text.clamped_view(start~, end=i))
        start = -1
      }
    } else if start < 0 {
      start = i
    }
  }
  if start >= 0 {
    out.push(text.clamped_view(start~, end=len))
  }
  out
}

///|
fn parse_mix_part(
  part : StringView,
  opts : DecodeOptions,
) -> (Color, Double?) raise Refused {
  let toks = split_top_level_spaces(part)
  if toks.length() == 0 {
    raise Unexpected(at=0, got=part.to_owned(), want="colour stop")
  }
  if toks.length() == 1 {
    return (Color::decode_with(toks[0], options=opts), None)
  }
  let last = toks[toks.length() - 1]
  if last.has_suffix("%") {
    let num_view = last.clamped_view(start=0, end=last.length() - 1)
    let c = Cursor::new(num_view)
    let p = parse_number(c)
    let color_str = part
      .clamped_view(start=0, end=part.length() - last.length())
      .trim()
    (Color::decode_with(color_str, options=opts), Some(p))
  } else {
    (Color::decode_with(part, options=opts), None)
  }
}

///|
fn parse_color_mix(
  text : StringView,
  opts : DecodeOptions,
) -> Color raise Refused {
  let parts = split_top_level_commas(inner_args(text, 10))
  if parts.length() != 3 {
    raise Unexpected(
      at=0,
      got=text.to_owned(),
      want="color-mix(in <space> [hue], c1, c2)",
    )
  }
  let hdr = split_top_level_spaces(parts[0])
  if hdr.length() < 2 || !hdr[0].equal_ignore_ascii_case("in") {
    raise Unexpected(at=0, got=parts[0].to_owned(), want="in <space>")
  }
  let space = match Space::of(hdr[1]) {
    Some(s) => s
    None => raise Unknown(at=0, got=hdr[1].to_owned())
  }
  let hue = if hdr.length() >= 3 {
    let h = hdr[2].to_lower()
    if h == "shorter" {
      Hue::Shorter
    } else if h == "longer" {
      Hue::Longer
    } else if h == "increasing" {
      Hue::Increasing
    } else if h == "decreasing" {
      Hue::Decreasing
    } else {
      Hue::Shorter
    }
  } else {
    Hue::Shorter
  }
  let (c1, p1_opt) = parse_mix_part(parts[1], opts)
  let (c2, p2_opt) = parse_mix_part(parts[2], opts)
  let (p1, p2) = match (p1_opt, p2_opt) {
    (None, None) => (50.0, 50.0)
    (Some(a), None) => (a, 100.0 - a)
    (None, Some(b)) => (100.0 - b, b)
    (Some(a), Some(b)) => (a, b)
  }
  let sum = p1 + p2
  if sum <= 0.0 {
    raise Unexpected(at=0, got=text.to_owned(), want="positive mix percentages")
  }
  let alpha_mult = if sum < 100.0 { sum / 100.0 } else { 1.0 }
  let mixed = c1.mix(c2, space~, hue~, weight=p1 / sum)
  mixed.with_alpha(mixed.alpha * alpha_mult)
}

///|
fn parse_device_cmyk(text : StringView) -> Color raise Refused {
  let cursor = Cursor::new(inner_args(text, 12))
  cursor.skip_spaces()
  let c = parse_component(cursor, Fraction)
  let m = parse_component_after_space(cursor, Fraction)
  let y = parse_component_after_space(cursor, Fraction)
  let k = parse_component_after_space(cursor, Fraction)
  let alpha = parse_alpha(cursor)
  Cmyk::of(c, m, y, k).to_color(alpha~)
}

///|
fn lookup_channel(env : Array[(String, Double)], name : StringView) -> Double? {
  let key = name.to_lower()
  for i = 0; i < env.length(); i = i + 1 {
    if env[i].0 == key.to_owned() {
      return Some(env[i].1)
    }
  }
  None
}

///|
fn eval_expr(
  cursor : Cursor,
  env : Array[(String, Double)],
) -> Double raise Refused {
  let mut left = eval_term(cursor, env)
  while true {
    cursor.skip_spaces()
    let ch = cursor.peek()
    if ch == 0x2B {
      cursor.bump()
      left = left + eval_term(cursor, env)
    } else if ch == 0x2D {
      cursor.bump()
      left = left - eval_term(cursor, env)
    } else {
      break
    }
  }
  left
}

///|
fn eval_term(
  cursor : Cursor,
  env : Array[(String, Double)],
) -> Double raise Refused {
  let mut left = eval_atom(cursor, env)
  while true {
    cursor.skip_spaces()
    let ch = cursor.peek()
    if ch == 0x2A {
      cursor.bump()
      left = left * eval_atom(cursor, env)
    } else if ch == 0x2F {
      cursor.bump()
      let rhs = eval_atom(cursor, env)
      left = if rhs == 0.0 { 0.0 } else { left / rhs }
    } else {
      break
    }
  }
  left
}

///|
fn eval_atom(
  cursor : Cursor,
  env : Array[(String, Double)],
) -> Double raise Refused {
  cursor.skip_spaces()
  if cursor.eat(0x28) {
    let v = eval_expr(cursor, env)
    cursor.skip_spaces()
    ignore(cursor.eat(0x29))
    return v
  }
  if is_name_start(cursor.peek()) {
    let word = cursor.ident()
    if word.equal_ignore_ascii_case("calc") && cursor.eat(0x28) {
      let v = eval_expr(cursor, env)
      cursor.skip_spaces()
      ignore(cursor.eat(0x29))
      return v
    }
    match lookup_channel(env, word) {
      Some(v) => return v
      None => raise Unknown(at=cursor.offset(), got=word.to_owned())
    }
  }
  let v = parse_number(cursor)
  if cursor.eat(0x25) {
    v / 100.0
  } else {
    v
  }
}

///|
fn parse_relative_color(
  text : StringView,
  opts : DecodeOptions,
) -> Color raise Refused {
  let paren = match text.find("(") {
    Some(i) => i
    None => raise Unexpected(at=0, got=text.to_owned(), want="(")
  }
  let fn_name = text.clamped_view(start=0, end=paren).trim().to_lower()
  let inner = text.clamped_view(start=paren + 1, end=text.length() - 1).trim()
  if !inner.to_lower().has_prefix("from ") {
    return Color::decode(text)
  }
  let rest = inner.clamped_view(start=5, end=inner.length()).trim()
  let toks = split_top_level_spaces(rest)
  if toks.length() < 4 {
    raise Unexpected(at=0, got=text.to_owned(), want="from <color> c1 c2 c3")
  }
  let origin = Color::decode_with(toks[0], options=opts)
  let (space, names) : (Space, (String, String, String)) = match fn_name {
    "rgb" | "rgba" => (Srgb, ("r", "g", "b"))
    "hsl" | "hsla" => (Hsl, ("h", "s", "l"))
    "hwb" => (Hwb, ("h", "w", "b"))
    "lab" => (Lab, ("l", "a", "b"))
    "lch" => (Lch, ("l", "c", "h"))
    "oklab" => (Oklab, ("l", "a", "b"))
    "oklch" => (Oklch, ("l", "c", "h"))
    _ => raise Unknown(at=0, got=fn_name.to_owned())
  }
  let o = origin.to_space(space)
  let env : Array[(String, Double)] = [
    (names.0, or_zero(o.x)),
    (names.1, or_zero(o.y)),
    (names.2, or_zero(o.z)),
    ("alpha", or_zero(o.alpha)),
  ]
  let c1 = eval_atom(Cursor::new(toks[1]), env)
  let c2 = eval_atom(Cursor::new(toks[2]), env)
  let c3 = eval_atom(Cursor::new(toks[3]), env)
  let alpha = if toks.length() >= 6 && toks[4] == "/" {
    clamp01(eval_atom(Cursor::new(toks[5]), env))
  } else {
    o.alpha
  }
  Color::of(space, c1, c2, c3, alpha~)
}
