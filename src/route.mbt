// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Named conversion convenience methods delegating to `Color::to_space`.

///|
pub fn Color::to_srgb(self : Color) -> Color {
  self.to_space(Srgb)
}

///|
pub fn Color::to_srgb_linear(self : Color) -> Color {
  self.to_space(SrgbLinear)
}

///|
pub fn Color::to_hsl(self : Color) -> Color {
  self.to_space(Hsl)
}

///|
pub fn Color::to_hsv(self : Color) -> Color {
  self.to_space(Hsv)
}

///|
pub fn Color::to_hwb(self : Color) -> Color {
  self.to_space(Hwb)
}

///|
pub fn Color::to_lab(self : Color) -> Color {
  self.to_space(Lab)
}

///|
pub fn Color::to_lch(self : Color) -> Color {
  self.to_space(Lch)
}

///|
pub fn Color::to_oklab(self : Color) -> Color {
  self.to_space(Oklab)
}

///|
pub fn Color::to_oklch(self : Color) -> Color {
  self.to_space(Oklch)
}

///|
pub fn Color::to_okhsv(self : Color) -> Color {
  self.to_space(Okhsv)
}

///|
pub fn Color::to_okhsl(self : Color) -> Color {
  self.to_space(Okhsl)
}

///|
pub fn Color::to_jzazbz(self : Color) -> Color {
  self.to_space(Jzazbz)
}

///|
pub fn Color::to_jzczhz(self : Color) -> Color {
  self.to_space(Jzczhz)
}

///|
pub fn Color::to_ictcp(self : Color) -> Color {
  self.to_space(Ictcp)
}

///|
pub fn Color::to_xyz_d65(self : Color) -> Color {
  self.to_space(XyzD65)
}

///|
pub fn Color::to_xyz_d50(self : Color) -> Color {
  self.to_space(XyzD50)
}

///|
pub fn Color::to_display_p3(self : Color) -> Color {
  self.to_space(DisplayP3)
}

///|
pub fn Color::to_display_p3_linear(self : Color) -> Color {
  self.to_space(DisplayP3Linear)
}

///|
pub fn Color::to_rec2020(self : Color) -> Color {
  self.to_space(Rec2020)
}

///|
pub fn Color::to_rec2020_linear(self : Color) -> Color {
  self.to_space(Rec2020Linear)
}

///|
pub fn Color::to_a98_rgb(self : Color) -> Color {
  self.to_space(A98Rgb)
}

///|
pub fn Color::to_a98_rgb_linear(self : Color) -> Color {
  self.to_space(A98RgbLinear)
}

///|
pub fn Color::to_prophoto(self : Color) -> Color {
  self.to_space(ProPhoto)
}

///|
pub fn Color::to_ycbcr(self : Color, luma~ : Luma) -> Color {
  self.to_space(YCbCr(luma))
}
