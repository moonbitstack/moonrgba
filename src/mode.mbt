// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// W3C Compositing and Blending Level 1: 12 separable + 4 non-separable modes.

///|
#derive(Eq, Debug)
pub(all) enum BlendMode {
  Normal
  Multiply
  Screen
  Overlay
  Darken
  Lighten
  ColorDodge
  ColorBurn
  HardLight
  SoftLight
  Difference
  Exclusion
  Hue
  Saturation
  Color
  Luminosity
}

///|
pub extend BlendMode with Eq::{equal, not_equal}

///|
pub extend BlendMode with Debug::{to_repr}

///|
pub impl Show for BlendMode with fn output(self, logger) {
  logger.write_string(
    match self {
      Normal => "normal"
      Multiply => "multiply"
      Screen => "screen"
      Overlay => "overlay"
      Darken => "darken"
      Lighten => "lighten"
      ColorDodge => "color-dodge"
      ColorBurn => "color-burn"
      HardLight => "hard-light"
      SoftLight => "soft-light"
      Difference => "difference"
      Exclusion => "exclusion"
      Hue => "hue"
      Saturation => "saturation"
      Color => "color"
      Luminosity => "luminosity"
    },
  )
}

///|
pub extend BlendMode with Show::{to_string, output}

///|
fn blend_channel(mode : BlendMode, cb : Double, cs : Double) -> Double {
  match mode {
    Normal => cs
    Multiply => cb * cs
    Screen => cb + cs - cb * cs
    Overlay => blend_channel(HardLight, cs, cb)
    Darken => if cb < cs { cb } else { cs }
    Lighten => if cb > cs { cb } else { cs }
    ColorDodge =>
      if cb == 0.0 {
        0.0
      } else if cs == 1.0 {
        1.0
      } else {
        clamp01(cb / (1.0 - cs))
      }
    ColorBurn =>
      if cb == 1.0 {
        1.0
      } else if cs == 0.0 {
        0.0
      } else {
        1.0 - clamp01((1.0 - cb) / cs)
      }
    HardLight =>
      if cs <= 0.5 {
        2.0 * cb * cs
      } else {
        let s = 2.0 * cs - 1.0
        cb + s - cb * s
      }
    SoftLight =>
      if cs <= 0.5 {
        cb - (1.0 - 2.0 * cs) * cb * (1.0 - cb)
      } else {
        let d = if cb <= 0.25 {
          ((16.0 * cb - 12.0) * cb + 4.0) * cb
        } else {
          cb.sqrt()
        }
        cb + (2.0 * cs - 1.0) * (d - cb)
      }
    Difference => (cb - cs).abs()
    Exclusion => cb + cs - 2.0 * cb * cs
    _ => cs
  }
}

///|
fn lum_w3c(r : Double, g : Double, b : Double) -> Double {
  0.3 * r + 0.59 * g + 0.11 * b
}

///|
fn clip_color(r : Double, g : Double, b : Double) -> (Double, Double, Double) {
  let l = lum_w3c(r, g, b)
  let n = min3(r, g, b)
  let x = max3(r, g, b)
  let mut cr = r
  let mut cg = g
  let mut cb = b
  if n < 0.0 {
    let s = l / (l - n)
    cr = l + (cr - l) * s
    cg = l + (cg - l) * s
    cb = l + (cb - l) * s
  }
  if x > 1.0 {
    let s = (1.0 - l) / (x - l)
    cr = l + (cr - l) * s
    cg = l + (cg - l) * s
    cb = l + (cb - l) * s
  }
  (clamp01(cr), clamp01(cg), clamp01(cb))
}

///|
fn set_lum(
  r : Double,
  g : Double,
  b : Double,
  l : Double,
) -> (Double, Double, Double) {
  let d = l - lum_w3c(r, g, b)
  clip_color(r + d, g + d, b + d)
}

///|
fn sat_w3c(r : Double, g : Double, b : Double) -> Double {
  max3(r, g, b) - min3(r, g, b)
}

///|
fn set_sat(
  r : Double,
  g : Double,
  b : Double,
  s : Double,
) -> (Double, Double, Double) {
  let mx = max3(r, g, b)
  let mn = min3(r, g, b)
  if mx <= mn {
    return (0.0, 0.0, 0.0)
  }
  let scale = fn(v : Double) { (v - mn) * s / (mx - mn) }
  (scale(r), scale(g), scale(b))
}

///|
fn blend_rgb(
  mode : BlendMode,
  br : Double,
  bg : Double,
  bb : Double,
  sr : Double,
  sg : Double,
  sb : Double,
) -> (Double, Double, Double) {
  match mode {
    Hue => {
      let (r, g, b) = set_sat(sr, sg, sb, sat_w3c(br, bg, bb))
      set_lum(r, g, b, lum_w3c(br, bg, bb))
    }
    Saturation => {
      let (r, g, b) = set_sat(br, bg, bb, sat_w3c(sr, sg, sb))
      set_lum(r, g, b, lum_w3c(br, bg, bb))
    }
    Color => set_lum(sr, sg, sb, lum_w3c(br, bg, bb))
    Luminosity => set_lum(br, bg, bb, lum_w3c(sr, sg, sb))
    _ =>
      (
        blend_channel(mode, br, sr),
        blend_channel(mode, bg, sg),
        blend_channel(mode, bb, sb),
      )
  }
}

///|
/// Blend this colour (source) over `backdrop` using a W3C Compositing-1 mode
/// in sRGB with source-over alpha compositing.
pub fn Color::blend(self : Color, backdrop : Color, mode? : BlendMode) -> Color {
  let m = mode.unwrap_or(Normal)
  let s = self.to_srgb()
  let b = backdrop.to_srgb()
  let sa = clamp01(or_zero(s.alpha))
  let ba = clamp01(or_zero(b.alpha))
  let (sr, sg, sb) = (
    clamp01(or_zero(s.x)),
    clamp01(or_zero(s.y)),
    clamp01(or_zero(s.z)),
  )
  let (br, bg, bb) = (
    clamp01(or_zero(b.x)),
    clamp01(or_zero(b.y)),
    clamp01(or_zero(b.z)),
  )
  let (cr, cg, cb) = blend_rgb(m, br, bg, bb, sr, sg, sb)
  let out_a = sa + ba * (1.0 - sa)
  if out_a <= 0.0 {
    return Color::transparent()
  }
  let mix_ch = fn(bc : Double, sc : Double, bc_sc : Double) {
    ((1.0 - sa) * ba * bc + (1.0 - ba) * sa * sc + sa * ba * bc_sc) / out_a
  }
  Color::srgb(
    clamp01(mix_ch(br, sr, cr)),
    clamp01(mix_ch(bg, sg, cg)),
    clamp01(mix_ch(bb, sb, cb)),
    alpha=out_a,
  )
}
