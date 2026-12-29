// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// HSL, HSV, and HWB conversions defined on gamma-encoded sRGB.

///|
fn hsl_to_srgb(h : Double, s : Double, l : Double) -> (Double, Double, Double) {
  let h = hue_of(h)
  let s = clamp01(or_zero(s))
  let l = clamp01(or_zero(l))
  let a = s * (if l < 0.5 { l } else { 1.0 - l })
  let channel : (Double) -> Double = fn(n) {
    let k = (n + h / 30.0) % 12.0
    let m = if k - 3.0 < 9.0 - k { k - 3.0 } else { 9.0 - k }
    let m = if m < 1.0 { m } else { 1.0 }
    let m = if m > -1.0 { m } else { -1.0 }
    l - a * m
  }
  (channel(0.0), channel(8.0), channel(4.0))
}

///|
fn srgb_to_hsl(r : Double, g : Double, b : Double) -> (Double, Double, Double) {
  let maximum = max3(r, g, b)
  let minimum = min3(r, g, b)
  let lightness = (minimum + maximum) / 2.0
  let delta = maximum - minimum
  if delta <= grey_epsilon {
    return (@double.not_a_number, 0.0, lightness)
  }
  let half = if lightness < 0.5 { lightness } else { 1.0 - lightness }
  let mut saturation = if lightness == 0.0 || lightness == 1.0 {
    0.0
  } else {
    (maximum - lightness) / half
  }
  let mut hue = if maximum == r {
    (g - b) / delta + (if g < b { 6.0 } else { 0.0 })
  } else if maximum == g {
    (b - r) / delta + 2.0
  } else {
    (r - g) / delta + 4.0
  }
  hue = hue * 60.0
  if saturation < 0.0 {
    hue = hue + 180.0
    saturation = -saturation
  }
  if hue >= 360.0 {
    hue = hue - 360.0
  }
  (hue, saturation, lightness)
}

///|
fn hsv_to_srgb(h : Double, s : Double, v : Double) -> (Double, Double, Double) {
  let s = clamp01(or_zero(s))
  let v = clamp01(or_zero(v))
  let (r, g, b) = hsl_to_srgb(h, 1.0, 0.5)
  let chroma = v * s
  let lift = v - chroma
  (r * chroma + lift, g * chroma + lift, b * chroma + lift)
}

///|
fn srgb_to_hsv(r : Double, g : Double, b : Double) -> (Double, Double, Double) {
  let maximum = max3(r, g, b)
  let minimum = min3(r, g, b)
  let delta = maximum - minimum
  let saturation = if maximum == 0.0 || delta <= grey_epsilon {
    0.0
  } else {
    delta / maximum
  }
  let hue = if delta <= grey_epsilon {
    @double.not_a_number
  } else if maximum == r {
    ((g - b) / delta + (if g < b { 6.0 } else { 0.0 })) * 60.0
  } else if maximum == g {
    ((b - r) / delta + 2.0) * 60.0
  } else {
    ((r - g) / delta + 4.0) * 60.0
  }
  (hue, saturation, maximum)
}

///|
fn hwb_to_srgb(h : Double, w : Double, b : Double) -> (Double, Double, Double) {
  let w = clamp01(or_zero(w))
  let b = clamp01(or_zero(b))
  if w + b >= 1.0 {
    let grey = w / (w + b)
    return (grey, grey, grey)
  }
  let (r, g, bl) = hsl_to_srgb(h, 1.0, 0.5)
  let scale = 1.0 - w - b
  (r * scale + w, g * scale + w, bl * scale + w)
}

///|
fn srgb_to_hwb(r : Double, g : Double, b : Double) -> (Double, Double, Double) {
  let (hue, _, _) = srgb_to_hsl(r, g, b)
  (hue, min3(r, g, b), 1.0 - max3(r, g, b))
}
