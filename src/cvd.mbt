// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Physiological colour-vision deficiency (CVD) simulation and Daltonization.
// Uses Machado, Oliveira & Fernandes (2009) anomalous trichromacy matrices
// interpolated smoothly across severity in [0, 1], and Brettel-style dichromat
// matrices at severity = 1.0.

///|
#derive(Eq, Debug)
pub(all) enum CvdKind {
  Protan
  Deutan
  Tritan
  Achromat
}

///|
pub extend CvdKind with Eq::{equal, not_equal}

///|
pub extend CvdKind with Debug::{to_repr}

///|
pub impl Show for CvdKind with fn output(self, logger) {
  logger.write_string(
    match self {
      Protan => "protan"
      Deutan => "deutan"
      Tritan => "tritan"
      Achromat => "achromat"
    },
  )
}

///|
pub extend CvdKind with Show::{to_string, output}

///|
fn mat3_mul(
  m : Array[Double],
  r : Double,
  g : Double,
  b : Double,
) -> (Double, Double, Double) {
  (
    m[0] * r + m[1] * g + m[2] * b,
    m[3] * r + m[4] * g + m[5] * b,
    m[6] * r + m[7] * g + m[8] * b,
  )
}

///|
fn lerp_mat3(a : Array[Double], b : Array[Double], t : Double) -> Array[Double] {
  let out : Array[Double] = []
  for i = 0; i < 9; i = i + 1 {
    out.push(a[i] * (1.0 - t) + b[i] * t)
  }
  out
}

///|
fn cvd_matrix(kind : CvdKind, severity : Double) -> Array[Double] {
  let s = clamp01(severity)
  let id : Array[Double] = [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0]
  if s <= 0.0 {
    return id
  }
  let full : Array[Double] = match kind {
    // Machado et al. (2009) severity 1.0 matrices in linear sRGB.
    Protan =>
      [
        0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116,
        1.051998,
      ]
    Deutan =>
      [
        0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940,
        0.968881,
      ]
    Tritan =>
      [
        1.255528, -0.076749, -0.178779, -0.078411, 0.930809, 0.147602, 0.004733,
        0.691367, 0.303900,
      ]
    Achromat =>
      [0.2126, 0.7152, 0.0722, 0.2126, 0.7152, 0.0722, 0.2126, 0.7152, 0.0722]
  }
  if s >= 1.0 {
    return full
  }
  lerp_mat3(id, full, s)
}

///|
/// Simulate how this colour appears under a colour-vision deficiency.
pub fn Color::simulate_cvd(
  self : Color,
  kind : CvdKind,
  severity? : Double,
) -> Color {
  let s = clamp01(severity.unwrap_or(1.0))
  if s <= 0.0 {
    return self
  }
  let (r, g, b) = self.to_srgb_linear().components()
  let m = cvd_matrix(kind, s)
  let (sr, sg, sb) = mat3_mul(m, r, g, b)
  Color::srgb_linear(clamp01(sr), clamp01(sg), clamp01(sb), alpha=self.alpha).to_srgb()
}

///|
/// Apply Daltonization compensation to shift lost colour contrast into
/// channels visible to a viewer with the specified CVD.
pub fn Color::daltonize(
  self : Color,
  kind : CvdKind,
  severity? : Double,
) -> Color {
  let s = clamp01(severity.unwrap_or(1.0))
  if s <= 0.0 {
    return self
  }
  let (r, g, b) = self.to_srgb_linear().components()
  let sim = self.simulate_cvd(kind, severity=s).to_srgb_linear()
  let er = r - sim.x
  let eg = g - sim.y
  let eb = b - sim.z
  let (dr, dg, db) = match kind {
    Protan => (0.0, 0.7 * er + eg, 0.7 * er + eb)
    Deutan => (0.7 * eg + er, 0.0, 0.7 * eg + eb)
    Tritan => (0.7 * eb + er, 0.7 * eb + eg, 0.0)
    Achromat => (0.0, 0.0, 0.0)
  }
  Color::srgb_linear(
    clamp01(r + dr),
    clamp01(g + dg),
    clamp01(b + db),
    alpha=self.alpha,
  ).to_srgb()
}
