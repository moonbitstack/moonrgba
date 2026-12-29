// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// Open colour space contract anchored to CIE XYZ D65 as Profile Connection
/// Space (PCS). External packages can implement this trait and pass
/// `Space::Custom(&my_space)` to reuse gamut mapping, mixing, delta-E, scales,
/// and 3D LUTs without modifying this library.
pub(open) trait ColorSpace {
  fn id(Self) -> String
  fn is_polar(Self) -> Bool
  fn has_gamut(Self) -> Bool
  fn to_xyz_d65(Self, Double, Double, Double) -> (Double, Double, Double)
  fn from_xyz_d65(Self, Double, Double, Double) -> (Double, Double, Double)
  fn in_gamut(Self, Double, Double, Double) -> Bool
}

///|
/// The space a colour's three components are read in.
///
/// Component ranges match each specification directly: `Lab` lightness is
/// 0–100 while `Oklab` lightness is 0–1. Out-of-gamut values are preserved until
/// `to_gamut` or `clip` is called.
pub(all) enum Space {
  /// Gamma-encoded sRGB, components 0–1.
  Srgb
  /// Linear-light sRGB, components 0–1.
  SrgbLinear
  /// Hue in degrees, saturation and lightness 0–1.
  Hsl
  /// Hue in degrees, saturation and value 0–1.
  Hsv
  /// Hue in degrees, whiteness and blackness 0–1.
  Hwb
  /// CIE Lab, D50. Lightness 0–100, a and b roughly ±125.
  Lab
  /// CIE LCh, D50: Lab in polar form, hue in degrees.
  Lch
  /// Oklab. Lightness 0–1, a and b roughly ±0.4.
  Oklab
  /// OkLCh: Oklab in polar form, hue in degrees.
  Oklch
  /// Okhsv perceptual picker space: hue in degrees, saturation and value 0–1.
  Okhsv
  /// Okhsl perceptual picker space: hue in degrees, saturation and lightness 0–1.
  Okhsl
  /// HDR perceptual space Jzazbz (SMPTE ST 2084 PQ).
  Jzazbz
  /// Polar form of Jzazbz: lightness Jz, chroma Cz, hue in degrees.
  Jzczhz
  /// ITU-R BT.2100 ICtCp (PQ) perceptual space.
  Ictcp
  /// CIE XYZ relative to D50, Y = 1 for white.
  XyzD50
  /// CIE XYZ relative to D65, Y = 1 for white.
  XyzD65
  /// Display P3, components 0–1, sRGB transfer curve.
  DisplayP3
  /// Linear-light Display P3.
  DisplayP3Linear
  /// Rec. 2020, components 0–1.
  Rec2020
  /// Linear-light Rec. 2020.
  Rec2020Linear
  /// Adobe RGB (1998), components 0–1.
  A98Rgb
  /// Linear-light Adobe RGB (1998).
  A98RgbLinear
  /// ProPhoto RGB, components 0–1, D50 white.
  ProPhoto
  /// Luma/chroma pair as BT.601, BT.709 or BT.2020 define it.
  YCbCr(Luma)
  /// User-defined colour space connected via CIE XYZ D65.
  Custom(&ColorSpace)
  /// The `currentcolor` keyword; resolve with `Color::resolve` before converting.
  Current
}

///|
/// Which luma coefficients a `YCbCr` colour uses.
#derive(Eq, Debug)
pub(all) enum Luma {
  /// BT.601: SD television.
  Bt601
  /// BT.709: HD television / sRGB.
  Bt709
  /// BT.2020: UHD television.
  Bt2020
}

///|
pub extend Luma with Eq::{equal, not_equal}

///|
pub extend Luma with Debug::{to_repr}

///|
pub impl Eq for Space with fn equal(self, other) {
  match (self, other) {
    (Srgb, Srgb)
    | (SrgbLinear, SrgbLinear)
    | (Hsl, Hsl)
    | (Hsv, Hsv)
    | (Hwb, Hwb)
    | (Lab, Lab)
    | (Lch, Lch)
    | (Oklab, Oklab)
    | (Oklch, Oklch)
    | (Okhsv, Okhsv)
    | (Okhsl, Okhsl)
    | (Jzazbz, Jzazbz)
    | (Jzczhz, Jzczhz)
    | (Ictcp, Ictcp)
    | (XyzD50, XyzD50)
    | (XyzD65, XyzD65)
    | (DisplayP3, DisplayP3)
    | (DisplayP3Linear, DisplayP3Linear)
    | (Rec2020, Rec2020)
    | (Rec2020Linear, Rec2020Linear)
    | (A98Rgb, A98Rgb)
    | (A98RgbLinear, A98RgbLinear)
    | (ProPhoto, ProPhoto)
    | (Current, Current) => true
    (YCbCr(a), YCbCr(b)) => a == b
    (Custom(a), Custom(b)) => a.id() == b.id()
    _ => false
  }
}

///|
pub extend Space with Eq::{equal, not_equal}

///|
pub impl Show for Space with fn output(self, logger) {
  logger.write_string(self.code())
}

///|
pub extend Space with Show::{to_string, output}

///|
pub impl Debug for Space with fn to_repr(self) {
  @debug.Repr::literal(self.code())
}

///|
pub extend Space with Debug::{to_repr}

///|
/// Whether the space carries a hue angle.
pub fn Space::is_polar(self : Space) -> Bool {
  match self {
    Hsl | Hsv | Hwb | Lch | Oklch | Okhsv | Okhsl | Jzczhz => true
    Custom(cs) => cs.is_polar()
    _ => false
  }
}

///|
/// The identifier this space is written with in CSS, or the library identifier
/// where CSS has no syntax for it.
pub fn Space::code(self : Space) -> String {
  match self {
    Srgb => "srgb"
    SrgbLinear => "srgb-linear"
    Hsl => "hsl"
    Hsv => "hsv"
    Hwb => "hwb"
    Lab => "lab"
    Lch => "lch"
    Oklab => "oklab"
    Oklch => "oklch"
    Okhsv => "okhsv"
    Okhsl => "okhsl"
    Jzazbz => "jzazbz"
    Jzczhz => "jzczhz"
    Ictcp => "ictcp"
    XyzD50 => "xyz-d50"
    XyzD65 => "xyz-d65"
    DisplayP3 => "display-p3"
    DisplayP3Linear => "display-p3-linear"
    Rec2020 => "rec2020"
    Rec2020Linear => "rec2020-linear"
    A98Rgb => "a98-rgb"
    A98RgbLinear => "a98-rgb-linear"
    ProPhoto => "prophoto-rgb"
    YCbCr(luma) =>
      match luma {
        Bt601 => "ycbcr-601"
        Bt709 => "ycbcr-709"
        Bt2020 => "ycbcr-2020"
      }
    Custom(cs) => cs.id()
    Current => "currentcolor"
  }
}

///|
/// The built-in space an identifier names, if any.
pub fn Space::of(code : StringView) -> Space? {
  match code.to_lower() {
    "srgb" => Some(Srgb)
    "srgb-linear" => Some(SrgbLinear)
    "hsl" => Some(Hsl)
    "hsv" => Some(Hsv)
    "hwb" => Some(Hwb)
    "lab" => Some(Lab)
    "lch" => Some(Lch)
    "oklab" => Some(Oklab)
    "oklch" => Some(Oklch)
    "okhsv" => Some(Okhsv)
    "okhsl" => Some(Okhsl)
    "jzazbz" => Some(Jzazbz)
    "jzczhz" => Some(Jzczhz)
    "ictcp" => Some(Ictcp)
    "xyz" | "xyz-d65" => Some(XyzD65)
    "xyz-d50" => Some(XyzD50)
    "display-p3" => Some(DisplayP3)
    "display-p3-linear" => Some(DisplayP3Linear)
    "rec2020" => Some(Rec2020)
    "rec2020-linear" => Some(Rec2020Linear)
    "a98-rgb" => Some(A98Rgb)
    "a98-rgb-linear" => Some(A98RgbLinear)
    "prophoto-rgb" => Some(ProPhoto)
    "ycbcr-601" => Some(YCbCr(Bt601))
    "ycbcr-709" => Some(YCbCr(Bt709))
    "ycbcr-2020" => Some(YCbCr(Bt2020))
    "currentcolor" => Some(Current)
    _ => None
  }
}

///|
/// Whether this space can be written inside CSS's `color()`.
pub fn Space::is_predefined(self : Space) -> Bool {
  match self {
    Srgb
    | SrgbLinear
    | DisplayP3
    | DisplayP3Linear
    | Rec2020
    | A98Rgb
    | ProPhoto
    | XyzD50
    | XyzD65 => true
    _ => false
  }
}
