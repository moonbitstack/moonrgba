// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// RGB transfer curves and linear-light primary matrices to/from CIE XYZ D65.
// Constants match CSS Color 4 sample code.

///|
let grey_epsilon : Double = 1.0e-9

///|
fn or_zero(value : Double) -> Double {
  if value.is_nan() {
    0.0
  } else {
    value
  }
}

///|
fn clamp01(value : Double) -> Double {
  if value < 0.0 {
    0.0
  } else if value > 1.0 {
    1.0
  } else {
    value
  }
}

///|
fn hue_of(value : Double) -> Double {
  let wrapped = or_zero(value) % 360.0
  if wrapped < 0.0 {
    wrapped + 360.0
  } else {
    wrapped
  }
}

///|
fn max3(a : Double, b : Double, c : Double) -> Double {
  let largest = if a > b { a } else { b }
  if c > largest {
    c
  } else {
    largest
  }
}

///|
fn min3(a : Double, b : Double, c : Double) -> Double {
  let smallest = if a < b { a } else { b }
  if c < smallest {
    c
  } else {
    smallest
  }
}

///|
fn srgb_decode(value : Double) -> Double {
  let magnitude = value.abs()
  let sign = if value < 0.0 { -1.0 } else { 1.0 }
  if magnitude <= 0.04045 {
    value / 12.92
  } else {
    sign * @math.pow((magnitude + 0.055) / 1.055, 2.4)
  }
}

///|
fn srgb_encode(value : Double) -> Double {
  let magnitude = value.abs()
  let sign = if value < 0.0 { -1.0 } else { 1.0 }
  if magnitude > 0.0031308 {
    sign * (1.055 * @math.pow(magnitude, 1.0 / 2.4) - 0.055)
  } else {
    12.92 * value
  }
}

///|
fn prophoto_decode(value : Double) -> Double {
  let magnitude = value.abs()
  let sign = if value < 0.0 { -1.0 } else { 1.0 }
  if magnitude <= 16.0 / 512.0 {
    value / 16.0
  } else {
    sign * @math.pow(magnitude, 1.8)
  }
}

///|
fn prophoto_encode(value : Double) -> Double {
  let magnitude = value.abs()
  let sign = if value < 0.0 { -1.0 } else { 1.0 }
  if magnitude >= 1.0 / 512.0 {
    sign * @math.pow(magnitude, 1.0 / 1.8)
  } else {
    16.0 * value
  }
}

///|
fn rec2020_decode(value : Double) -> Double {
  let magnitude = value.abs()
  let sign = if value < 0.0 { -1.0 } else { 1.0 }
  sign * @math.pow(magnitude, 2.4)
}

///|
fn rec2020_encode(value : Double) -> Double {
  let magnitude = value.abs()
  let sign = if value < 0.0 { -1.0 } else { 1.0 }
  sign * @math.pow(magnitude, 1.0 / 2.4)
}

///|
fn a98_decode(value : Double) -> Double {
  let magnitude = value.abs()
  let sign = if value < 0.0 { -1.0 } else { 1.0 }
  sign * @math.pow(magnitude, 563.0 / 256.0)
}

///|
fn a98_encode(value : Double) -> Double {
  let magnitude = value.abs()
  let sign = if value < 0.0 { -1.0 } else { 1.0 }
  sign * @math.pow(magnitude, 256.0 / 563.0)
}

///|
fn lin_srgb_to_xyz(
  r : Double,
  g : Double,
  b : Double,
) -> (Double, Double, Double) {
  (
    0.4123907992659595 * r + 0.35758433938387796 * g + 0.1804807884018343 * b,
    0.21263900587151036 * r + 0.7151686787677559 * g + 0.07219231536073371 * b,
    0.01933081871559185 * r + 0.11919477979462599 * g + 0.9505321522496606 * b,
  )
}

///|
fn xyz_to_lin_srgb(
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double, Double) {
  (
    3.2409699419045213 * x - 1.5373831775700935 * y - 0.4986107602930033 * z,
    -0.9692436362808798 * x + 1.8759675015077206 * y + 0.04155505740717561 * z,
    0.05563007969699361 * x - 0.20397695888897657 * y + 1.0569715142428786 * z,
  )
}

///|
fn lin_p3_to_xyz(
  r : Double,
  g : Double,
  b : Double,
) -> (Double, Double, Double) {
  (
    0.48657094864821626 * r + 0.26566769316909294 * g + 0.1982172852343625 * b,
    0.22897456406974884 * r + 0.6917385218365062 * g + 0.079286914093745 * b,
    0.045113381858902575 * g + 1.0439443689009757 * b,
  )
}

///|
fn xyz_to_lin_p3(
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double, Double) {
  (
    2.4934969119414245 * x - 0.9313836179191236 * y - 0.40271078445071684 * z,
    -0.829488969561575 * x + 1.7626640603183468 * y + 0.02362468584194359 * z,
    0.035845830243784335 * x - 0.07617238926804171 * y + 0.9568845240076873 * z,
  )
}

///|
fn lin_2020_to_xyz(
  r : Double,
  g : Double,
  b : Double,
) -> (Double, Double, Double) {
  (
    0.6369580483012913 * r + 0.14461690358620838 * g + 0.16888097516417205 * b,
    0.26270021201126703 * r + 0.677998071518871 * g + 0.059301716469861945 * b,
    0.028072693049087508 * g + 1.0609850577107909 * b,
  )
}

///|
fn xyz_to_lin_2020(
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double, Double) {
  (
    1.7166511879712676 * x - 0.3556707837763924 * y - 0.2533662813736598 * z,
    -0.666684351832489 * x + 1.616481236634939 * y + 0.01576854581391113 * z,
    0.017639857445310915 * x - 0.042770613257808655 * y + 0.942103121235474 * z,
  )
}

///|
fn lin_a98_to_xyz(
  r : Double,
  g : Double,
  b : Double,
) -> (Double, Double, Double) {
  (
    0.5766690429101308 * r + 0.18555823790654627 * g + 0.18822864623499472 * b,
    0.29734497525053616 * r + 0.627363566255466 * g + 0.07529145849399789 * b,
    0.027031361386412378 * r + 0.07068885253582714 * g + 0.9913375368376389 * b,
  )
}

///|
fn xyz_to_lin_a98(
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double, Double) {
  (
    2.041587903810746 * x - 0.5650069742788596 * y - 0.3447313507783295 * z,
    -0.9692436362808798 * x + 1.8759675015077206 * y + 0.04155505740717561 * z,
    0.013444280632031024 * x - 0.11836239223101824 * y + 1.0151749943912054 * z,
  )
}

///|
fn lin_prophoto_to_xyz(
  r : Double,
  g : Double,
  b : Double,
) -> (Double, Double, Double) {
  (
    0.7977666449006423 * r + 0.13518129740053308 * g + 0.0313477341283922 * b,
    0.2880748288194013 * r + 0.711835234241873 * g + 0.00008993693872564 * b,
    0.8251046025104602 * b,
  )
}

///|
fn xyz_to_lin_prophoto(
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double, Double) {
  (
    1.3457868816471583 * x - 0.25557208737979464 * y - 0.05110186497554526 * z,
    -0.5446307051249019 * x + 1.5082477428451468 * y + 0.02052744743642139 * z,
    1.2119675456389452 * z,
  )
}
