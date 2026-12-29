// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Writing a colour as CSS.

///|
fn hex_text(color : Color) -> String {
  let srgb = color.to_srgb()
  let (r, g, b) = (byte_of(srgb.x), byte_of(srgb.y), byte_of(srgb.z))
  let alpha = if srgb.alpha >= 1.0 {
    None
  } else if srgb.alpha <= 0.0 {
    Some(0)
  } else {
    Some(byte_of(srgb.alpha))
  }
  let out = StringBuilder()
  out.write_char('#')
  let short = is_short_byte(r) && is_short_byte(g) && is_short_byte(b)
  let short_alpha = match alpha {
    None => true
    Some(a) => is_short_byte(a)
  }
  if short && short_alpha {
    out.write_char(hex_digit(r / 17))
    out.write_char(hex_digit(g / 17))
    out.write_char(hex_digit(b / 17))
    match alpha {
      Some(a) => out.write_char(hex_digit(a / 17))
      None => ()
    }
  } else {
    write_hex_pairs(out, r, g, b, alpha)
  }
  out.to_string()
}

///|
fn is_byte_exact(color : Color) -> Bool {
  let (r, g, b) = color.components()
  let is_whole_byte = fn(value : Double) {
    let scaled = value * 255.0
    (scaled - @math.round(scaled)).abs() < 1.0e-9
  }
  is_whole_byte(r) &&
  is_whole_byte(g) &&
  is_whole_byte(b) &&
  is_whole_byte(color.alpha)
}

///|
fn rgb_text(color : Color) -> String {
  let srgb = color.to_srgb()
  let out = StringBuilder()
  out.write_string("rgb(")
  out.write_string(decimal(clamp01(srgb.x) * 255.0))
  out.write_char(' ')
  out.write_string(decimal(clamp01(srgb.y) * 255.0))
  out.write_char(' ')
  out.write_string(decimal(clamp01(srgb.z) * 255.0))
  write_alpha(out, srgb.alpha)
  out.write_char(')')
  out.to_string()
}

///|
fn hsl_text(color : Color) -> String {
  let hsl = color.to_hsl()
  function_text(
    "hsl",
    hue_text(hsl.x),
    percentage(clamp01(hsl.y)),
    percentage(clamp01(hsl.z)),
    hsl.alpha,
  )
}

///|
fn hwb_text(color : Color) -> String {
  let hwb = color.to_hwb()
  function_text(
    "hwb",
    hue_text(hwb.x),
    percentage(clamp01(hwb.y)),
    percentage(clamp01(hwb.z)),
    hwb.alpha,
  )
}

///|
fn lab_text(color : Color) -> String {
  let lab = color.to_lab()
  function_text(
    "lab",
    decimal(lab.x),
    decimal(lab.y),
    decimal(lab.z),
    lab.alpha,
  )
}

///|
fn lch_text(color : Color) -> String {
  let lch = color.to_lch()
  function_text(
    "lch",
    decimal(lch.x),
    decimal(lch.y),
    hue_text(lch.z),
    lch.alpha,
  )
}

///|
fn oklab_text(color : Color) -> String {
  let oklab = color.to_oklab()
  function_text(
    "oklab",
    decimal(oklab.x),
    decimal(oklab.y),
    decimal(oklab.z),
    oklab.alpha,
  )
}

///|
fn oklch_text(color : Color) -> String {
  let oklch = color.to_oklch()
  function_text(
    "oklch",
    decimal(oklch.x),
    decimal(oklch.y),
    hue_text(oklch.z),
    oklch.alpha,
  )
}

///|
fn is_unit_ranged(color : Color) -> Bool {
  let (r, g, b) = color.components()
  let inside = fn(value : Double) {
    if value.is_nan() {
      return true
    }
    value >= -1.0e-6 && value <= 1.0 + 1.0e-6
  }
  inside(r) && inside(g) && inside(b) && inside(color.alpha)
}

///|
fn srgb_text(color : Color) -> String {
  let srgb = color.to_srgb()
  if !is_unit_ranged(srgb) {
    color_syntax(srgb)
  } else if is_byte_exact(srgb) {
    hex_text(srgb)
  } else {
    rgb_text(srgb)
  }
}

///|
/// A colour as CSS, in the shortest spelling that reads back as the same colour.
pub fn Color::encode(self : Color, format? : Format) -> String {
  if self.space is Current {
    return "currentcolor"
  }
  match format {
    Some(Hex) => hex_text(self)
    Some(Rgb) => rgb_text(self)
    Some(Hsl) => hsl_text(self)
    Some(Hwb) => hwb_text(self)
    Some(Lab) => lab_text(self)
    Some(Lch) => lch_text(self)
    Some(Oklab) => oklab_text(self)
    Some(Oklch) => oklch_text(self)
    Some(Color) =>
      if self.space.is_predefined() {
        color_syntax(self)
      } else {
        self.natural_text()
      }
    Some(Named) =>
      match self.name() {
        Some(name) => name
        None => hex_text(self)
      }
    Some(Shortest) | None => self.natural_text()
  }
}

///|
fn Color::natural_text(self : Color) -> String {
  match self.space {
    Srgb => srgb_text(self)
    Hsl => hsl_text(self)
    Hwb => hwb_text(self)
    Lab => lab_text(self)
    Lch => lch_text(self)
    Oklab => oklab_text(self)
    Oklch => oklch_text(self)
    _ =>
      if self.space.is_predefined() {
        color_syntax(self)
      } else {
        srgb_text(self)
      }
  }
}

///|
fn color_syntax(color : Color) -> String {
  let out = StringBuilder()
  out.write_string("color(")
  out.write_string(color.space.code())
  out.write_char(' ')
  out.write_string(decimal(color.x))
  out.write_char(' ')
  out.write_string(decimal(color.y))
  out.write_char(' ')
  out.write_string(decimal(color.z))
  write_alpha(out, color.alpha)
  out.write_char(')')
  out.to_string()
}

///|
pub impl Show for Color with fn output(self, logger) {
  logger.write_string(self.encode())
}

///|
pub extend Color with Show::{to_string, output}
