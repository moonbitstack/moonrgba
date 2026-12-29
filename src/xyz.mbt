// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// PCS hub routing through CIE XYZ D65 and Bradford D65 <-> D50 adaptation.

///|
fn d65_to_d50(x : Double, y : Double, z : Double) -> (Double, Double, Double) {
  (
    1.0479297925449969 * x + 0.022946870601609652 * y - 0.05019226628920524 * z,
    0.02962780877005599 * x + 0.9904344267538799 * y - 0.017073799063418826 * z,
    -0.009243040646204504 * x +
    0.015055191490298152 * y +
    0.7518742814281371 * z,
  )
}

///|
fn d50_to_d65(x : Double, y : Double, z : Double) -> (Double, Double, Double) {
  (
    0.955473421488075 * x - 0.02309845494876471 * y + 0.06325924320057072 * z,
    -0.0283697093338637 * x + 1.0099953980813041 * y + 0.021041441191917323 * z,
    0.012314014864481998 * x - 0.020507649298898964 * y + 1.330365926242124 * z,
  )
}

///|
fn Color::linear_srgb(self : Color) -> (Double, Double, Double) {
  match self.space {
    Srgb => (srgb_decode(self.x), srgb_decode(self.y), srgb_decode(self.z))
    SrgbLinear => (self.x, self.y, self.z)
    Hsl => {
      let (r, g, b) = hsl_to_srgb(self.x, self.y, self.z)
      (srgb_decode(r), srgb_decode(g), srgb_decode(b))
    }
    Hsv => {
      let (r, g, b) = hsv_to_srgb(self.x, self.y, self.z)
      (srgb_decode(r), srgb_decode(g), srgb_decode(b))
    }
    Hwb => {
      let (r, g, b) = hwb_to_srgb(self.x, self.y, self.z)
      (srgb_decode(r), srgb_decode(g), srgb_decode(b))
    }
    YCbCr(luma) => {
      let (r, g, b) = ycbcr_to_srgb(self.x, self.y, self.z, luma)
      (srgb_decode(r), srgb_decode(g), srgb_decode(b))
    }
    _ => {
      let (x, y, z) = self.xyz65()
      xyz_to_lin_srgb(x, y, z)
    }
  }
}

///|
fn Color::xyz65(self : Color) -> (Double, Double, Double) {
  match self.space {
    XyzD65 => (self.x, self.y, self.z)
    XyzD50 => d50_to_d65(self.x, self.y, self.z)
    Lab => {
      let (x, y, z) = lab_to_xyz_d50(
        or_zero(self.x),
        or_zero(self.y),
        or_zero(self.z),
      )
      d50_to_d65(x, y, z)
    }
    Lch => {
      let (l, c, h) = (or_zero(self.x), or_zero(self.y), hue_of(self.z))
      let rad = h * @math.PI / 180.0
      let (x, y, z) = lab_to_xyz_d50(l, c * @math.cos(rad), c * @math.sin(rad))
      d50_to_d65(x, y, z)
    }
    Oklab => oklab_to_xyz_d65(or_zero(self.x), or_zero(self.y), or_zero(self.z))
    Oklch => {
      let (l, c, h) = (or_zero(self.x), or_zero(self.y), hue_of(self.z))
      let rad = h * @math.PI / 180.0
      oklab_to_xyz_d65(l, c * @math.cos(rad), c * @math.sin(rad))
    }
    Okhsv => {
      let (l, a, b) = okhsv_to_oklab(self.x, self.y, self.z)
      oklab_to_xyz_d65(l, a, b)
    }
    Okhsl => {
      let (l, a, b) = okhsl_to_oklab(self.x, self.y, self.z)
      oklab_to_xyz_d65(l, a, b)
    }
    Jzazbz =>
      jzazbz_to_xyz_d65(or_zero(self.x), or_zero(self.y), or_zero(self.z))
    Jzczhz => {
      let (jz, cz, hz) = (or_zero(self.x), or_zero(self.y), hue_of(self.z))
      let rad = hz * @math.PI / 180.0
      jzazbz_to_xyz_d65(jz, cz * @math.cos(rad), cz * @math.sin(rad))
    }
    Ictcp => ictcp_to_xyz_d65(or_zero(self.x), or_zero(self.y), or_zero(self.z))
    DisplayP3 =>
      lin_p3_to_xyz(
        srgb_decode(or_zero(self.x)),
        srgb_decode(or_zero(self.y)),
        srgb_decode(or_zero(self.z)),
      )
    DisplayP3Linear =>
      lin_p3_to_xyz(or_zero(self.x), or_zero(self.y), or_zero(self.z))
    Rec2020 =>
      lin_2020_to_xyz(
        rec2020_decode(or_zero(self.x)),
        rec2020_decode(or_zero(self.y)),
        rec2020_decode(or_zero(self.z)),
      )
    Rec2020Linear =>
      lin_2020_to_xyz(or_zero(self.x), or_zero(self.y), or_zero(self.z))
    A98Rgb =>
      lin_a98_to_xyz(
        a98_decode(or_zero(self.x)),
        a98_decode(or_zero(self.y)),
        a98_decode(or_zero(self.z)),
      )
    A98RgbLinear =>
      lin_a98_to_xyz(or_zero(self.x), or_zero(self.y), or_zero(self.z))
    ProPhoto => {
      let (x, y, z) = lin_prophoto_to_xyz(
        prophoto_decode(or_zero(self.x)),
        prophoto_decode(or_zero(self.y)),
        prophoto_decode(or_zero(self.z)),
      )
      d50_to_d65(x, y, z)
    }
    Srgb | SrgbLinear | Hsl | Hsv | Hwb | YCbCr(_) => {
      let (r, g, b) = self.linear_srgb()
      lin_srgb_to_xyz(r, g, b)
    }
    Custom(cs) =>
      cs.to_xyz_d65(or_zero(self.x), or_zero(self.y), or_zero(self.z))
    Current => (0.0, 0.0, 0.0)
  }
}

///|
fn of_xyz_d65(
  space : Space,
  x : Double,
  y : Double,
  z : Double,
  alpha : Double,
) -> Color {
  match space {
    XyzD65 => { space, x, y, z, alpha, }
    XyzD50 => {
      let (x, y, z) = d65_to_d50(x, y, z)
      { space: XyzD50, x, y, z, alpha, }
    }
    Lab => {
      let (x, y, z) = d65_to_d50(x, y, z)
      let (l, a, b) = xyz_d50_to_lab(x, y, z)
      { space: Lab, x: l, y: a, z: b, alpha, }
    }
    Lch => {
      let (x, y, z) = d65_to_d50(x, y, z)
      let (l, a, b) = xyz_d50_to_lab(x, y, z)
      let (c, h) = polar_of(a, b, 0.0015)
      { space: Lch, x: l, y: c, z: h, alpha, }
    }
    Oklab => {
      let (l, a, b) = xyz_d65_to_oklab(x, y, z)
      { space: Oklab, x: l, y: a, z: b, alpha, }
    }
    Oklch => {
      let (l, a, b) = xyz_d65_to_oklab(x, y, z)
      let (c, h) = polar_of(a, b, 0.000004)
      { space: Oklch, x: l, y: c, z: h, alpha, }
    }
    Okhsv => {
      let (l, a, b) = xyz_d65_to_oklab(x, y, z)
      let (h, s, v) = oklab_to_okhsv(l, a, b)
      { space: Okhsv, x: h, y: s, z: v, alpha, }
    }
    Okhsl => {
      let (l, a, b) = xyz_d65_to_oklab(x, y, z)
      let (h, s, ll) = oklab_to_okhsl(l, a, b)
      { space: Okhsl, x: h, y: s, z: ll, alpha, }
    }
    Jzazbz => {
      let (jz, az, bz) = xyz_d65_to_jzazbz(x, y, z)
      { space: Jzazbz, x: jz, y: az, z: bz, alpha, }
    }
    Jzczhz => {
      let (jz, az, bz) = xyz_d65_to_jzazbz(x, y, z)
      let (cz, hz) = polar_of(az, bz, 1.0e-6)
      { space: Jzczhz, x: jz, y: cz, z: hz, alpha, }
    }
    Ictcp => {
      let (i, ct, cp) = xyz_d65_to_ictcp(x, y, z)
      { space: Ictcp, x: i, y: ct, z: cp, alpha, }
    }
    DisplayP3Linear => {
      let (r, g, b) = xyz_to_lin_p3(x, y, z)
      { space: DisplayP3Linear, x: r, y: g, z: b, alpha, }
    }
    DisplayP3 => {
      let (r, g, b) = xyz_to_lin_p3(x, y, z)
      {
        space: DisplayP3,
        x: srgb_encode(r),
        y: srgb_encode(g),
        z: srgb_encode(b),
        alpha,
      }
    }
    Rec2020Linear => {
      let (r, g, b) = xyz_to_lin_2020(x, y, z)
      { space: Rec2020Linear, x: r, y: g, z: b, alpha, }
    }
    Rec2020 => {
      let (r, g, b) = xyz_to_lin_2020(x, y, z)
      {
        space: Rec2020,
        x: rec2020_encode(r),
        y: rec2020_encode(g),
        z: rec2020_encode(b),
        alpha,
      }
    }
    A98RgbLinear => {
      let (r, g, b) = xyz_to_lin_a98(x, y, z)
      { space: A98RgbLinear, x: r, y: g, z: b, alpha, }
    }
    A98Rgb => {
      let (r, g, b) = xyz_to_lin_a98(x, y, z)
      {
        space: A98Rgb,
        x: a98_encode(r),
        y: a98_encode(g),
        z: a98_encode(b),
        alpha,
      }
    }
    ProPhoto => {
      let (x, y, z) = d65_to_d50(x, y, z)
      let (r, g, b) = xyz_to_lin_prophoto(x, y, z)
      {
        space: ProPhoto,
        x: prophoto_encode(r),
        y: prophoto_encode(g),
        z: prophoto_encode(b),
        alpha,
      }
    }
    Srgb | SrgbLinear => {
      let (r, g, b) = xyz_to_lin_srgb(x, y, z)
      if space is Srgb {
        {
          space: Srgb,
          x: srgb_encode(r),
          y: srgb_encode(g),
          z: srgb_encode(b),
          alpha,
        }
      } else {
        { space: SrgbLinear, x: r, y: g, z: b, alpha, }
      }
    }
    Hsl => {
      let (r, g, b) = xyz_to_lin_srgb(x, y, z)
      let (h, s, l) = srgb_to_hsl(
        srgb_encode(r),
        srgb_encode(g),
        srgb_encode(b),
      )
      { space: Hsl, x: h, y: s, z: l, alpha, }
    }
    Hsv => {
      let (r, g, b) = xyz_to_lin_srgb(x, y, z)
      let (h, s, v) = srgb_to_hsv(
        srgb_encode(r),
        srgb_encode(g),
        srgb_encode(b),
      )
      { space: Hsv, x: h, y: s, z: v, alpha, }
    }
    Hwb => {
      let (r, g, b) = xyz_to_lin_srgb(x, y, z)
      let (h, w, bl) = srgb_to_hwb(
        srgb_encode(r),
        srgb_encode(g),
        srgb_encode(b),
      )
      { space: Hwb, x: h, y: w, z: bl, alpha, }
    }
    YCbCr(luma) => {
      let (r, g, b) = xyz_to_lin_srgb(x, y, z)
      let (y, cb, cr) = srgb_to_ycbcr(
        srgb_encode(r),
        srgb_encode(g),
        srgb_encode(b),
        luma,
      )
      { space: YCbCr(luma), x: y, y: cb, z: cr, alpha, }
    }
    Custom(cs) => {
      let (a, b, c) = cs.from_xyz_d65(x, y, z)
      { space: Custom(cs), x: a, y: b, z: c, alpha, }
    }
    Current => { space: Current, x: 0.0, y: 0.0, z: 0.0, alpha: 1.0, }
  }
}

///|
/// Convert this colour to another space.
pub fn Color::to_space(self : Color, space : Space) -> Color {
  if self.space is Current || space is Current {
    return self
  }
  if self.space == space {
    return self
  }
  match (self.space, space) {
    (Hsl | Hsv | Hwb | YCbCr(_), Hsl | Hsv | Hwb | YCbCr(_)) =>
      self.to_space(Srgb).to_space(space)
    _ => {
      let (x, y, z) = self.xyz65()
      of_xyz_d65(space, x, y, z, self.alpha)
    }
  }
}
