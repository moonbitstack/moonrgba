// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// CSS serialisation format enum and numeric/hex formatting helpers.

///|
/// How to write a colour out.
#derive(Eq, Debug)
pub(all) enum Format {
  Shortest
  Hex
  Rgb
  Hsl
  Hwb
  Lab
  Lch
  Oklab
  Oklch
  Color
  Named
}

///|
pub extend Format with Eq::{equal, not_equal}

///|
pub extend Format with Debug::{to_repr}

///|
pub impl Show for Format with fn output(self, logger) {
  logger.write_string(
    match self {
      Shortest => "shortest"
      Hex => "hex"
      Rgb => "rgb"
      Hsl => "hsl"
      Hwb => "hwb"
      Lab => "lab"
      Lch => "lch"
      Oklab => "oklab"
      Oklch => "oklch"
      Color => "color"
      Named => "named"
    },
  )
}

///|
pub extend Format with Show::{to_string, output}

///|
let decimals : Double = 100000.0

///|
fn decimal(value : Double) -> String {
  if value.is_nan() ||
    value == @double.infinity ||
    value == @double.neg_infinity {
    return "none"
  }
  let rounded = @math.round(value * decimals) / decimals
  let text = rounded.to_string()
  if text == "-0" {
    "0"
  } else {
    text
  }
}

///|
fn hue_text(value : Double) -> String {
  let text = decimal(value)
  if text == "360" {
    "0"
  } else {
    text
  }
}

///|
fn percentage(value : Double) -> String {
  let text = decimal(value * 100.0)
  if text == "none" {
    text
  } else {
    text + "%"
  }
}

///|
fn hex_digit(value : Int32) -> Char {
  let digits = "0123456789abcdef"
  digits.unsafe_get(value).unsafe_to_char()
}

///|
fn byte_of(value : Double) -> Int32 {
  if value.is_nan() {
    return 0
  }
  let scaled = @math.round(value * 255.0)
  if scaled <= 0.0 {
    0
  } else if scaled >= 255.0 {
    255
  } else {
    scaled.to_int()
  }
}

///|
fn is_short_byte(value : Int32) -> Bool {
  value % 17 == 0
}

///|
fn write_hex_pairs(
  out : StringBuilder,
  r : Int32,
  g : Int32,
  b : Int32,
  a : Int32?,
) -> Unit {
  out.write_char(hex_digit(r / 16))
  out.write_char(hex_digit(r % 16))
  out.write_char(hex_digit(g / 16))
  out.write_char(hex_digit(g % 16))
  out.write_char(hex_digit(b / 16))
  out.write_char(hex_digit(b % 16))
  match a {
    Some(a) => {
      out.write_char(hex_digit(a / 16))
      out.write_char(hex_digit(a % 16))
    }
    None => ()
  }
}

///|
fn write_alpha(out : StringBuilder, alpha : Double) -> Unit {
  if alpha >= 1.0 {
    return
  }
  out.write_string(" / ")
  out.write_string(decimal(if alpha <= 0.0 { 0.0 } else { alpha }))
}

///|
fn function_text(
  name : StringView,
  first : String,
  second : String,
  third : String,
  alpha : Double,
) -> String {
  let out = StringBuilder()
  out.write_view(name)
  out.write_char('(')
  out.write_string(first)
  out.write_char(' ')
  out.write_string(second)
  out.write_char(' ')
  out.write_string(third)
  write_alpha(out, alpha)
  out.write_char(')')
  out.to_string()
}
