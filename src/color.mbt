// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// A colour: three components in a named space, and an alpha.
///
/// Alpha is kept apart from the components because it survives a change of
/// space untouched. Missing components (`none`) are carried as NaN.
#derive(Debug)
pub(all) struct Color {
  space : Space
  x : Double
  y : Double
  z : Double
  alpha : Double
}

///|
pub extend Color with Debug::{to_repr}

///|
/// A colour in any space, from components already in that space's own units.
pub fn Color::of(
  space : Space,
  x : Double,
  y : Double,
  z : Double,
  alpha? : Double,
) -> Color {
  { space, x, y, z, alpha: alpha.unwrap_or(1.0), }
}

///|
/// sRGB from components in 0–1.
pub fn Color::srgb(
  r : Double,
  g : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: Srgb, x: r, y: g, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// sRGB from bytes, 0–255.
pub fn Color::rgb(
  red : Int32,
  green : Int32,
  blue : Int32,
  alpha? : Double,
) -> Color {
  {
    space: Srgb,
    x: red.to_double() / 255.0,
    y: green.to_double() / 255.0,
    z: blue.to_double() / 255.0,
    alpha: alpha.unwrap_or(1.0),
  }
}

///|
/// Linear-light sRGB from components in 0–1.
pub fn Color::srgb_linear(
  r : Double,
  g : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: SrgbLinear, x: r, y: g, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// HSL: hue in degrees, saturation and lightness in 0–1.
pub fn Color::hsl(h : Double, s : Double, l : Double, alpha? : Double) -> Color {
  { space: Hsl, x: h, y: s, z: l, alpha: alpha.unwrap_or(1.0), }
}

///|
/// HSV: hue in degrees, saturation and value in 0–1.
pub fn Color::hsv(h : Double, s : Double, v : Double, alpha? : Double) -> Color {
  { space: Hsv, x: h, y: s, z: v, alpha: alpha.unwrap_or(1.0), }
}

///|
/// HWB: hue in degrees, whiteness and blackness in 0–1.
pub fn Color::hwb(h : Double, w : Double, b : Double, alpha? : Double) -> Color {
  { space: Hwb, x: h, y: w, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// CIE Lab with a D50 white: lightness 0–100.
pub fn Color::lab(l : Double, a : Double, b : Double, alpha? : Double) -> Color {
  { space: Lab, x: l, y: a, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// CIE LCh with a D50 white: lightness 0–100, hue in degrees.
pub fn Color::lch(l : Double, c : Double, h : Double, alpha? : Double) -> Color {
  { space: Lch, x: l, y: c, z: h, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Oklab: lightness 0–1.
pub fn Color::oklab(
  l : Double,
  a : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: Oklab, x: l, y: a, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// OkLCh: lightness 0–1, hue in degrees.
pub fn Color::oklch(
  l : Double,
  c : Double,
  h : Double,
  alpha? : Double,
) -> Color {
  { space: Oklch, x: l, y: c, z: h, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Okhsv: hue in degrees, saturation and value in 0–1.
pub fn Color::okhsv(
  h : Double,
  s : Double,
  v : Double,
  alpha? : Double,
) -> Color {
  { space: Okhsv, x: h, y: s, z: v, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Okhsl: hue in degrees, saturation and lightness in 0–1.
pub fn Color::okhsl(
  h : Double,
  s : Double,
  l : Double,
  alpha? : Double,
) -> Color {
  { space: Okhsl, x: h, y: s, z: l, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Jzazbz HDR perceptual space.
pub fn Color::jzazbz(
  jz : Double,
  az : Double,
  bz : Double,
  alpha? : Double,
) -> Color {
  { space: Jzazbz, x: jz, y: az, z: bz, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Jzczhz polar HDR perceptual space: lightness, chroma, hue in degrees.
pub fn Color::jzczhz(
  jz : Double,
  cz : Double,
  hz : Double,
  alpha? : Double,
) -> Color {
  { space: Jzczhz, x: jz, y: cz, z: hz, alpha: alpha.unwrap_or(1.0), }
}

///|
/// ITU-R BT.2100 ICtCp (PQ) perceptual space.
pub fn Color::ictcp(
  i : Double,
  ct : Double,
  cp : Double,
  alpha? : Double,
) -> Color {
  { space: Ictcp, x: i, y: ct, z: cp, alpha: alpha.unwrap_or(1.0), }
}

///|
/// CIE XYZ relative to D65, Y = 1 for white.
pub fn Color::xyz_d65(
  x : Double,
  y : Double,
  z : Double,
  alpha? : Double,
) -> Color {
  { space: XyzD65, x, y, z, alpha: alpha.unwrap_or(1.0), }
}

///|
/// CIE XYZ relative to D50, Y = 1 for white.
pub fn Color::xyz_d50(
  x : Double,
  y : Double,
  z : Double,
  alpha? : Double,
) -> Color {
  { space: XyzD50, x, y, z, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Display P3, components in 0–1.
pub fn Color::display_p3(
  r : Double,
  g : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: DisplayP3, x: r, y: g, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Linear-light Display P3.
pub fn Color::display_p3_linear(
  r : Double,
  g : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: DisplayP3Linear, x: r, y: g, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Rec. 2020, components in 0–1.
pub fn Color::rec2020(
  r : Double,
  g : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: Rec2020, x: r, y: g, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Linear-light Rec. 2020.
pub fn Color::rec2020_linear(
  r : Double,
  g : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: Rec2020Linear, x: r, y: g, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Adobe RGB (1998), components in 0–1.
pub fn Color::a98_rgb(
  r : Double,
  g : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: A98Rgb, x: r, y: g, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// Linear-light Adobe RGB (1998).
pub fn Color::a98_rgb_linear(
  r : Double,
  g : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: A98RgbLinear, x: r, y: g, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// ProPhoto RGB, components in 0–1, D50 white.
pub fn Color::prophoto(
  r : Double,
  g : Double,
  b : Double,
  alpha? : Double,
) -> Color {
  { space: ProPhoto, x: r, y: g, z: b, alpha: alpha.unwrap_or(1.0), }
}

///|
/// YCbCr: luma in 0–1, chroma in −0.5–0.5.
pub fn Color::ycbcr(
  y : Double,
  cb : Double,
  cr : Double,
  luma? : Luma,
  alpha? : Double,
) -> Color {
  {
    space: YCbCr(luma.unwrap_or(Luma::Bt709)),
    x: y,
    y: cb,
    z: cr,
    alpha: alpha.unwrap_or(1.0),
  }
}

///|
/// The `currentcolor` keyword.
pub fn Color::current() -> Color {
  { space: Current, x: 0.0, y: 0.0, z: 0.0, alpha: 1.0, }
}

///|
/// `transparent`: black with zero alpha.
pub fn Color::transparent() -> Color {
  { space: Srgb, x: 0.0, y: 0.0, z: 0.0, alpha: 0.0, }
}

///|
/// Black in sRGB.
pub fn Color::black() -> Color {
  { space: Srgb, x: 0.0, y: 0.0, z: 0.0, alpha: 1.0, }
}

///|
/// White in sRGB.
pub fn Color::white() -> Color {
  { space: Srgb, x: 1.0, y: 1.0, z: 1.0, alpha: 1.0, }
}

///|
/// The three components, in the order the space writes them.
pub fn Color::components(self : Color) -> (Double, Double, Double) {
  (self.x, self.y, self.z)
}

///|
/// The same colour with different components, in the same space.
pub fn Color::with_components(
  self : Color,
  x : Double,
  y : Double,
  z : Double,
) -> Color {
  { ..self, x, y, z, }
}

///|
/// The same colour at a different alpha.
pub fn Color::with_alpha(self : Color, alpha : Double) -> Color {
  { ..self, alpha, }
}

///|
/// Whether this is the unresolved `currentcolor` keyword.
pub fn Color::is_current(self : Color) -> Bool {
  self.space is Current
}

///|
/// Substitute the colour that `currentcolor` stands for.
pub fn Color::resolve(self : Color, current : Color) -> Color {
  if self.space is Current {
    current
  } else {
    self
  }
}

///|
/// The hue in degrees, or NaN where the space has none.
pub fn Color::hue(self : Color) -> Double {
  match self.space {
    Hsl | Hsv | Hwb | Okhsv | Okhsl => self.x
    Lch | Oklch | Jzczhz => self.z
    _ => @double.not_a_number
  }
}

///|
/// The chroma, or NaN where the space has none.
pub fn Color::chroma(self : Color) -> Double {
  match self.space {
    Lch | Oklch | Jzczhz => self.y
    _ => @double.not_a_number
  }
}

///|
/// The lightness, or NaN where the space has none.
pub fn Color::lightness(self : Color) -> Double {
  match self.space {
    Lab | Lch | Oklab | Oklch | Jzazbz | Jzczhz => self.x
    Hsl | Hsv | Okhsv | Okhsl => self.z
    _ => @double.not_a_number
  }
}

///|
/// The saturation, or NaN where the space has none.
pub fn Color::saturation(self : Color) -> Double {
  match self.space {
    Hsl | Hsv | Okhsv | Okhsl => self.y
    _ => @double.not_a_number
  }
}
