// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Contrast solving in Oklch along the lightness axis and 11-step tonal palettes.

///|
/// Solve for a foreground colour keeping this colour's hue and chroma as close
/// as possible while meeting a minimum WCAG 2.1 contrast ratio against `bg`.
/// Falls back to black or white if neither pole reaches `ratio`.
pub fn Color::solve_wcag(self : Color, bg : Color, ratio? : Double) -> Color {
  let target = ratio.unwrap_or(4.5)
  let current = self.to_gamut(space=Srgb)
  if current.contrast(bg) >= target {
    return current
  }
  let ok = self.to_oklch()
  let hue = ok.z
  let chroma = or_zero(ok.y)
  let try_dir = fn(to_light : Bool) -> Color? {
    let pole = if to_light {
      Color::white().with_alpha(self.alpha)
    } else {
      Color::black().with_alpha(self.alpha)
    }
    if pole.contrast(bg) < target {
      return None
    }
    let mut lo = or_zero(ok.x)
    let mut hi = if to_light { 1.0 } else { 0.0 }
    let mut best = pole
    for _i = 0; _i < 24; _i = _i + 1 {
      let mid = (lo + hi) * 0.5
      let cand = Color::oklch(mid, chroma, hue, alpha=self.alpha).to_gamut(
        space=Srgb,
      )
      if cand.contrast(bg) >= target {
        best = cand
        hi = mid
      } else {
        lo = mid
      }
    }
    Some(best)
  }
  let lighter = try_dir(true)
  let darker = try_dir(false)
  match (lighter, darker) {
    (Some(l), Some(d)) =>
      if (l.to_oklch().x - ok.x).abs() <= (d.to_oklch().x - ok.x).abs() {
        l
      } else {
        d
      }
    (Some(l), None) => l
    (None, Some(d)) => d
    (None, None) => {
      let w = Color::white().with_alpha(self.alpha)
      let b = Color::black().with_alpha(self.alpha)
      if w.contrast(bg) >= b.contrast(bg) {
        w
      } else {
        b
      }
    }
  }
}

///|
/// Solve for a foreground colour keeping this colour's hue and chroma as close
/// as possible while meeting a minimum APCA `|Lc|` contrast against `bg`.
pub fn Color::solve_apca(self : Color, bg : Color, lc? : Double) -> Color {
  let target = lc.unwrap_or(60.0).abs()
  let current = self.to_gamut(space=Srgb)
  if current.apca(bg).abs() >= target {
    return current
  }
  let ok = self.to_oklch()
  let hue = ok.z
  let chroma = or_zero(ok.y)
  let try_dir = fn(to_light : Bool) -> Color? {
    let pole = if to_light {
      Color::white().with_alpha(self.alpha)
    } else {
      Color::black().with_alpha(self.alpha)
    }
    if pole.apca(bg).abs() < target {
      return None
    }
    let mut lo = or_zero(ok.x)
    let mut hi = if to_light { 1.0 } else { 0.0 }
    let mut best = pole
    for _i = 0; _i < 24; _i = _i + 1 {
      let mid = (lo + hi) * 0.5
      let cand = Color::oklch(mid, chroma, hue, alpha=self.alpha).to_gamut(
        space=Srgb,
      )
      if cand.apca(bg).abs() >= target {
        best = cand
        hi = mid
      } else {
        lo = mid
      }
    }
    Some(best)
  }
  let lighter = try_dir(true)
  let darker = try_dir(false)
  match (lighter, darker) {
    (Some(l), Some(d)) =>
      if (l.to_oklch().x - ok.x).abs() <= (d.to_oklch().x - ok.x).abs() {
        l
      } else {
        d
      }
    (Some(l), None) => l
    (None, Some(d)) => d
    (None, None) => {
      let w = Color::white().with_alpha(self.alpha)
      let b = Color::black().with_alpha(self.alpha)
      if w.apca(bg).abs() >= b.apca(bg).abs() {
        w
      } else {
        b
      }
    }
  }
}

///|
/// Generate an 11-step perceptual tonal palette (50, 100, ..., 900, 950)
/// anchored to `seed`'s Oklch hue and chroma, gamut-mapped to sRGB.
pub fn tonal_palette(seed : Color) -> Array[Color] {
  let ok = seed.to_oklch()
  let hue = ok.z
  let base_c = or_zero(ok.y)
  let stops : Array[Double] = [
    0.97, 0.93, 0.86, 0.77, 0.67, 0.57, 0.48, 0.39, 0.31, 0.24, 0.17,
  ]
  let chroma_scales : Array[Double] = [
    0.22, 0.36, 0.58, 0.80, 0.96, 1.00, 0.94, 0.82, 0.68, 0.52, 0.38,
  ]
  let out : Array[Color] = []
  for i = 0; i < stops.length(); i = i + 1 {
    out.push(
      Color::oklch(stops[i], base_c * chroma_scales[i], hue, alpha=seed.alpha).to_gamut(
        space=Srgb,
      ),
    )
  }
  out
}

///|
/// Rotate a colour's Oklch hue by `degrees`.
pub fn Color::rotate(self : Color, degrees : Double) -> Color {
  let ok = self.to_oklch()
  if ok.z.is_nan() {
    return ok
  }
  ok.with_components(ok.x, ok.y, hue_of(ok.z + degrees))
}

///|
/// Complementary colour (180 degrees hue rotation in Oklch).
pub fn Color::complement(self : Color) -> Color {
  self.rotate(180.0)
}

///|
/// Analogous palette: `[-30°, 0°, +30°]` around this colour in Oklch.
pub fn Color::analogous(self : Color) -> Array[Color] {
  [self.rotate(-30.0), self.to_oklch(), self.rotate(30.0)]
}

///|
/// Triadic palette: `[0°, +120°, +240°]` around this colour in Oklch.
pub fn Color::triadic(self : Color) -> Array[Color] {
  [self.to_oklch(), self.rotate(120.0), self.rotate(240.0)]
}

///|
/// Split-complementary palette: `[0°, +150°, +210°]` around this colour in Oklch.
pub fn Color::split_complementary(self : Color) -> Array[Color] {
  [self.to_oklch(), self.rotate(150.0), self.rotate(210.0)]
}
