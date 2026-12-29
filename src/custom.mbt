// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Reference `ColorSpace` implementations for ACEScg (AP1) and ACES2065-1 (AP0).
// Precomposed with Bradford D60 <-> D65 chromatic adaptation to exact inverse.

///|
/// ACEScg (Academy Color Encoding System CG, AP1 primaries, linear).
pub(all) struct AcesCg {}

///|
/// ACES2065-1 (AP0 primaries, linear archival space).
pub(all) struct Aces2065 {}

///|
/// Built-in ACEScg space handle for `Space::Custom`.
pub fn aces_cg() -> Space {
  let cs : &ColorSpace = AcesCg::{ }
  Custom(cs)
}

///|
/// Built-in ACES2065-1 space handle for `Space::Custom`.
pub fn aces_2065() -> Space {
  let cs : &ColorSpace = Aces2065::{ }
  Custom(cs)
}

///|
pub impl ColorSpace for AcesCg with fn id(_self) {
  "acescg"
}

///|
pub impl ColorSpace for AcesCg with fn is_polar(_self) {
  false
}

///|
pub impl ColorSpace for AcesCg with fn has_gamut(_self) {
  false
}

///|
pub impl ColorSpace for AcesCg with fn to_xyz_d65(_self, r, g, b) {
  (
    0.651903530184837 * r + 0.127786767788882 * g + 0.171585127816309 * b,
    0.268017058708285 * r + 0.677822770580122 * g + 0.054621979598053 * b,
    -0.005731176893608 * r + 0.002655548730244 * g + 1.10164704432924 * b,
  )
}

///|
pub impl ColorSpace for AcesCg with fn from_xyz_d65(_self, x, y, z) {
  (
    1.660113303918925 * x - 0.312021025882214 * y - 0.24309741374166 * z,
    -0.65724697738244 * x + 1.599129187451098 * y + 0.023080173364351 * z,
    0.010220836557766 * x - 0.005477991529276 * y + 0.906411432168259 * z,
  )
}

///|
pub impl ColorSpace for AcesCg with fn in_gamut(_self, _r, _g, _b) {
  true
}

///|
pub impl ColorSpace for Aces2065 with fn id(_self) {
  "aces2065-1"
}

///|
pub impl ColorSpace for Aces2065 with fn is_polar(_self) {
  false
}

///|
pub impl ColorSpace for Aces2065 with fn has_gamut(_self) {
  false
}

///|
pub impl ColorSpace for Aces2065 with fn to_xyz_d65(_self, r, g, b) {
  (
    0.937842782148661 * r - 0.004910678028162 * g + 0.018343321572591 * b,
    0.337574850121633 * r + 0.733556854899733 * g - 0.07066989613377 * b,
    0.00063971259931 * r - 0.002166610234288 * g + 1.100098313909706 * b,
  )
}

///|
pub impl ColorSpace for Aces2065 with fn from_xyz_d65(_self, x, y, z) {
  (
    1.063743748979529 * x + 0.007070014519624 * y - 0.017282961191921 * z,
    -0.489675752904882 * x + 1.360224995281417 * y + 0.095545314094134 * z,
    -0.00158297377095 * x + 0.002674810588417 * y + 0.90920788891008 * z,
  )
}

///|
pub impl ColorSpace for Aces2065 with fn in_gamut(_self, _r, _g, _b) {
  true
}
