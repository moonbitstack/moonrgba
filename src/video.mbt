// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Video YCbCr (BT.601/709/2020) and arithmetic print CMYK.

///|
fn luma_weights(luma : Luma) -> (Double, Double, Double) {
  match luma {
    Bt601 => (0.299, 0.587, 0.114)
    Bt709 => (0.2126, 0.7152, 0.0722)
    Bt2020 => (0.2627, 0.678, 0.0593)
  }
}

///|
fn srgb_to_ycbcr(
  r : Double,
  g : Double,
  b : Double,
  luma : Luma,
) -> (Double, Double, Double) {
  let (kr, kg, kb) = luma_weights(luma)
  let y = kr * r + kg * g + kb * b
  let cb = (b - y) / (2.0 * (1.0 - kb))
  let cr = (r - y) / (2.0 * (1.0 - kr))
  (y, cb, cr)
}

///|
fn ycbcr_to_srgb(
  y : Double,
  cb : Double,
  cr : Double,
  luma : Luma,
) -> (Double, Double, Double) {
  let (kr, kg, kb) = luma_weights(luma)
  let r = y + 2.0 * (1.0 - kr) * cr
  let b = y + 2.0 * (1.0 - kb) * cb
  let g = (y - kr * r - kb * b) / kg
  (r, g, b)
}

///|
/// CMYK for print, as four inks in 0–1 (arithmetic, not ICC-profiled).
#derive(Eq, Debug)
pub(all) struct Cmyk {
  c : Double
  m : Double
  y : Double
  k : Double
}

///|
pub extend Cmyk with Eq::{equal, not_equal}

///|
pub extend Cmyk with Debug::{to_repr}

///|
/// Four inks; `to_color` clamps on conversion back to sRGB.
pub fn Cmyk::of(c : Double, m : Double, y : Double, k : Double) -> Cmyk {
  { c, m, y, k, }
}

///|
/// Convert to CMYK taking as much key (K) as possible.
pub fn Color::to_cmyk(self : Color) -> Cmyk {
  let (r, g, b) = self.to_srgb().components()
  let (r, g, b) = (
    clamp01(or_zero(r)),
    clamp01(or_zero(g)),
    clamp01(or_zero(b)),
  )
  let k = 1.0 -
    (if r > g { if r > b { r } else { b } } else if g > b { g } else { b })
  if k >= 1.0 {
    return { c: 0.0, m: 0.0, y: 0.0, k: 1.0, }
  }
  {
    c: (1.0 - r - k) / (1.0 - k),
    m: (1.0 - g - k) / (1.0 - k),
    y: (1.0 - b - k) / (1.0 - k),
    k,
  }
}

///|
/// Convert CMYK inks to sRGB.
pub fn Cmyk::to_color(self : Cmyk, alpha? : Double) -> Color {
  let k = clamp01(or_zero(self.k))
  let channel = fn(ink : Double) { (1.0 - clamp01(or_zero(ink))) * (1.0 - k) }
  Color::srgb(channel(self.c), channel(self.m), channel(self.y), alpha?)
}
