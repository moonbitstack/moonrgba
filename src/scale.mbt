// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Multi-stop continuous and classed colour scales (`ColorScale`).

///|
/// Interpolation curve used by `ColorScale`.
#derive(Eq, Debug)
pub(all) enum Curve {
  Linear
  Bezier
}

///|
pub extend Curve with Eq::{equal, not_equal}

///|
pub extend Curve with Debug::{to_repr}

///|
/// A multi-stop colour gradient with optional domain remapping, clamping,
/// Bezier smoothing, and discrete class quantization.
pub struct ColorScale {
  stops : Array[Color]
  space : Space
  hue : Hue
  curve : Curve
  domain_min : Double
  domain_max : Double
  clamped : Bool
  classes : Int32
}

///|
/// Build a colour scale from an ordered list of stops.
pub fn ColorScale::of(
  stops : Array[Color],
  space? : Space,
  hue? : Hue,
  curve? : Curve,
  domain? : (Double, Double),
  clamped? : Bool,
  classes? : Int32,
) -> ColorScale {
  let (dmin, dmax) = domain.unwrap_or((0.0, 1.0))
  {
    stops,
    space: space.unwrap_or(Oklab),
    hue: hue.unwrap_or(Shorter),
    curve: curve.unwrap_or(Linear),
    domain_min: dmin,
    domain_max: dmax,
    clamped: clamped.unwrap_or(true),
    classes: classes.unwrap_or(0),
  }
}

///|
/// Return a scale with a new domain.
pub fn ColorScale::with_domain(
  self : ColorScale,
  min : Double,
  max : Double,
) -> ColorScale {
  { ..self, domain_min: min, domain_max: max, }
}

///|
/// Return a scale quantized into `n` discrete classes (`0` disables).
pub fn ColorScale::with_classes(self : ColorScale, n : Int32) -> ColorScale {
  { ..self, classes: if n < 0 { 0 } else { n }, }
}

///|
fn de_casteljau(
  pts : Array[(Double, Double, Double, Double)],
  t : Double,
) -> (Double, Double, Double, Double) {
  let n = pts.length()
  let work : Array[(Double, Double, Double, Double)] = []
  for i = 0; i < n; i = i + 1 {
    work.push(pts[i])
  }
  for k = 1; k < n; k = k + 1 {
    for i = 0; i < n - k; i = i + 1 {
      let a = work[i]
      let b = work[i + 1]
      work[i] = (
        a.0 + (b.0 - a.0) * t,
        a.1 + (b.1 - a.1) * t,
        a.2 + (b.2 - a.2) * t,
        a.3 + (b.3 - a.3) * t,
      )
    }
  }
  work[0]
}

///|
/// Sample the colour scale at `value` in its configured domain.
#alias("_[_]")
pub fn ColorScale::sample(self : ColorScale, value : Double) -> Color {
  let count = self.stops.length()
  if count == 0 {
    return Color::black()
  }
  if count == 1 {
    return self.stops[0].to_space(self.space)
  }
  let span = self.domain_max - self.domain_min
  let mut t = if span == 0.0 { 0.0 } else { (value - self.domain_min) / span }
  if self.clamped {
    t = clamp01(t)
  }
  if self.classes > 1 {
    let n = self.classes.to_double()
    let idx = @math.floor(clamp01(t) * n)
    let bin = if idx >= n { n - 1.0 } else { idx }
    t = bin / (n - 1.0)
  }
  if self.curve is Bezier && count >= 3 {
    let pts : Array[(Double, Double, Double, Double)] = []
    for i = 0; i < count; i = i + 1 {
      let c = self.stops[i].to_space(self.space)
      pts.push((or_zero(c.x), or_zero(c.y), or_zero(c.z), or_zero(c.alpha)))
    }
    let (x, y, z, a) = de_casteljau(pts, t)
    return Color::of(self.space, x, y, z, alpha=a)
  }
  let scaled = t * (count - 1).to_double()
  let mut lo = @math.floor(scaled).to_int()
  if lo < 0 {
    lo = 0
  }
  if lo >= count - 1 {
    lo = count - 2
  }
  let local_t = scaled - lo.to_double()
  self.stops[lo].mix(
    self.stops[lo + 1],
    space=self.space,
    hue=self.hue,
    weight=1.0 - local_t,
  )
}

///|
/// Sample `steps` evenly spaced colours across the domain.
pub fn ColorScale::samples(self : ColorScale, steps : Int32) -> Array[Color] {
  if steps <= 0 {
    return []
  }
  if steps == 1 {
    return [self.sample(self.domain_min)]
  }
  let out : Array[Color] = []
  let span = self.domain_max - self.domain_min
  let denom = (steps - 1).to_double()
  for i = 0; i < steps; i = i + 1 {
    let v = self.domain_min + span * i.to_double() / denom
    out.push(self.sample(v))
  }
  out
}
