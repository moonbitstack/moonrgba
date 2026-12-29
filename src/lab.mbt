// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// CIE Lab (D50) and Oklab (D65) conversions plus polar helper.

///|
let d50 : (Double, Double, Double) = (
  0.9642956764295677, 1.0, 0.8251046025104602,
)

///|
fn xyz_d50_to_lab(
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double, Double) {
  let epsilon = 216.0 / 24389.0
  let kappa = 24389.0 / 27.0
  let f = fn(v : Double) {
    if v > epsilon {
      @math.cbrt(v)
    } else {
      (kappa * v + 16.0) / 116.0
    }
  }
  let fx = f(x / d50.0)
  let fy = f(y / d50.1)
  let fz = f(z / d50.2)
  (116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))
}

///|
fn lab_to_xyz_d50(
  l : Double,
  a : Double,
  b : Double,
) -> (Double, Double, Double) {
  let kappa = 24389.0 / 27.0
  let epsilon = 216.0 / 24389.0
  let lightness = l / 116.0
  let fy = lightness + 16.0 / 116.0
  let fx = fy + a / 500.0
  let fz = fy - b / 200.0
  let x = if fx * fx * fx > epsilon {
    fx * fx * fx
  } else {
    (lightness + a / 500.0) * (116.0 / kappa)
  }
  let y = if l > kappa * epsilon { fy * fy * fy } else { l / kappa }
  let z = if fz * fz * fz > epsilon {
    fz * fz * fz
  } else {
    (lightness - b / 200.0) * (116.0 / kappa)
  }
  (x * d50.0, y * d50.1, z * d50.2)
}

///|
fn xyz_d65_to_oklab(
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double, Double) {
  let l = 0.819022437996703 * x +
    0.3619062600528904 * y -
    0.1288737815209879 * z
  let m = 0.0329836539323885 * x +
    0.9292868615863434 * y +
    0.0361446663506424 * z
  let s = 0.0481771893596242 * x +
    0.2642395317527308 * y +
    0.6335478284694309 * z
  let l = @math.cbrt(l)
  let m = @math.cbrt(m)
  let s = @math.cbrt(s)
  (
    0.210454268309314 * l + 0.7936177747023054 * m - 0.0040720430116193 * s,
    1.9779985324311684 * l - 2.4285922420485799 * m + 0.450593709617411 * s,
    0.0259040424655478 * l + 0.7827717124575296 * m - 0.8086757549230774 * s,
  )
}

///|
fn oklab_to_xyz_d65(
  l : Double,
  a : Double,
  b : Double,
) -> (Double, Double, Double) {
  let long = l + 0.3963377773761749 * a + 0.2158037573099136 * b
  let medium = l - 0.1055613458156586 * a - 0.0638541728258133 * b
  let short = l - 0.0894841775298119 * a - 1.2914855480194092 * b
  let long = long * long * long
  let medium = medium * medium * medium
  let short = short * short * short
  (
    1.2268798758459243 * long -
    0.5578149944602171 * medium +
    0.2813910456659647 * short,
    -0.0405757452148008 * long +
    1.112286803280317 * medium -
    0.0717110580655164 * short,
    -0.0763729366746601 * long -
    0.4214933324022432 * medium +
    1.5869240198367816 * short,
  )
}

///|
/// Chroma and hue angle in degrees; grey reports NaN hue.
fn polar_of(a : Double, b : Double, epsilon : Double) -> (Double, Double) {
  let chroma = @math.hypot(a, b)
  let hue = if chroma <= epsilon {
    @double.not_a_number
  } else {
    let degrees = @math.atan2(b, a) * 180.0 / @math.PI
    if degrees < 0.0 {
      degrees + 360.0
    } else {
      degrees
    }
  }
  (chroma, hue)
}
