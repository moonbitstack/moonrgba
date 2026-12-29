// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Porter-Duff (SIGGRAPH 1984) 12 compositing operators and typestate
// premultiplied linear sRGB colour (`PremulF32`).

///|
/// Linear-light sRGB colour with premultiplied alpha (`0 <= c <= a <= 1`).
#derive(Eq, Debug)
pub(all) struct PremulF32 {
  r : Double
  g : Double
  b : Double
  a : Double
}

///|
pub extend PremulF32 with Eq::{equal, not_equal}

///|
pub extend PremulF32 with Debug::{to_repr}

///|
pub fn PremulF32::of(color : Color) -> PremulF32 {
  let lin = color.to_srgb_linear()
  let a = clamp01(or_zero(lin.alpha))
  {
    r: clamp01(or_zero(lin.x)) * a,
    g: clamp01(or_zero(lin.y)) * a,
    b: clamp01(or_zero(lin.z)) * a,
    a,
  }
}

///|
pub fn PremulF32::to_color(self : PremulF32) -> Color {
  let a = clamp01(or_zero(self.a))
  if a <= 0.0 {
    return Color::srgb_linear(0.0, 0.0, 0.0, alpha=0.0)
  }
  Color::srgb_linear(
    clamp01(self.r / a),
    clamp01(self.g / a),
    clamp01(self.b / a),
    alpha=a,
  )
}

///|
/// The 12 Porter-Duff alpha compositing operators.
#derive(Eq, Debug)
pub(all) enum PorterDuff {
  Clear
  Source
  Dest
  SourceOver
  DestOver
  SourceIn
  DestIn
  SourceOut
  DestOut
  SourceAtop
  DestAtop
  Xor
}

///|
pub extend PorterDuff with Eq::{equal, not_equal}

///|
pub extend PorterDuff with Debug::{to_repr}

///|
pub impl Show for PorterDuff with fn output(self, logger) {
  logger.write_string(
    match self {
      Clear => "clear"
      Source => "source"
      Dest => "dest"
      SourceOver => "source-over"
      DestOver => "dest-over"
      SourceIn => "source-in"
      DestIn => "dest-in"
      SourceOut => "source-out"
      DestOut => "dest-out"
      SourceAtop => "source-atop"
      DestAtop => "dest-atop"
      Xor => "xor"
    },
  )
}

///|
pub extend PorterDuff with Show::{to_string, output}

///|
fn porter_factors(
  op : PorterDuff,
  sa : Double,
  da : Double,
) -> (Double, Double) {
  match op {
    Clear => (0.0, 0.0)
    Source => (1.0, 0.0)
    Dest => (0.0, 1.0)
    SourceOver => (1.0, 1.0 - sa)
    DestOver => (1.0 - da, 1.0)
    SourceIn => (da, 0.0)
    DestIn => (0.0, sa)
    SourceOut => (1.0 - da, 0.0)
    DestOut => (0.0, 1.0 - sa)
    SourceAtop => (da, 1.0 - sa)
    DestAtop => (1.0 - da, sa)
    Xor => (1.0 - da, 1.0 - sa)
  }
}

///|
/// Composite `src` over `dst` in premultiplied linear sRGB.
pub fn PremulF32::composite(
  self : PremulF32,
  dst : PremulF32,
  op? : PorterDuff,
) -> PremulF32 {
  let (fa, fb) = porter_factors(op.unwrap_or(SourceOver), self.a, dst.a)
  let a = clamp01(self.a * fa + dst.a * fb)
  let r = clamp01(self.r * fa + dst.r * fb)
  let g = clamp01(self.g * fa + dst.g * fb)
  let b = clamp01(self.b * fa + dst.b * fb)
  {
    r: if r > a {
      a
    } else {
      r
    },
    g: if g > a {
      a
    } else {
      g
    },
    b: if b > a {
      a
    } else {
      b
    },
    a,
  }
}

///|
/// Composite this colour (source) onto `backdrop` (destination) using a
/// Porter-Duff operator in linear sRGB.
pub fn Color::composite(
  self : Color,
  backdrop : Color,
  op? : PorterDuff,
) -> Color {
  PremulF32::of(self).composite(PremulF32::of(backdrop), op?).to_color()
}
