// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// HDR perceptual spaces: Jzazbz / Jzczhz (Safdar et al. 2017) and
// ITU-R BT.2100 ICtCp, both using the SMPTE ST 2084 PQ transfer curve.

///|
let pq_m1 : Double = 2610.0 / 16384.0

///|
let pq_m2 : Double = 2523.0 / 4096.0 * 128.0

///|
let pq_c1 : Double = 3424.0 / 4096.0

///|
let pq_c2 : Double = 2413.0 / 4096.0 * 32.0

///|
let pq_c3 : Double = 2392.0 / 4096.0 * 32.0

///|
fn pq_encode(v : Double) -> Double {
  let sign = if v < 0.0 { -1.0 } else { 1.0 }
  let x = v.abs() / 10000.0
  let p = @math.pow(x, pq_m1)
  sign * @math.pow((pq_c1 + pq_c2 * p) / (1.0 + pq_c3 * p), pq_m2)
}

///|
fn pq_decode(v : Double) -> Double {
  let sign = if v < 0.0 { -1.0 } else { 1.0 }
  let p = @math.pow(v.abs(), 1.0 / pq_m2)
  let num = if p - pq_c1 > 0.0 { p - pq_c1 } else { 0.0 }
  let den = pq_c2 - pq_c3 * p
  sign * 10000.0 * @math.pow(num / den, 1.0 / pq_m1)
}

///|
/// Reference white luminance in cd/m^2 for mapping relative XYZ (Y=1) to HDR.
let sdr_white_nits : Double = 203.0

///|
fn xyz_d65_to_jzazbz(
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double, Double) {
  let x = x * sdr_white_nits
  let y = y * sdr_white_nits
  let z = z * sdr_white_nits
  let b_ = 1.15
  let g_ = 0.66
  let xp = b_ * x - (b_ - 1.0) * z
  let yp = g_ * y - (g_ - 1.0) * x
  let l = pq_encode(0.41478972 * xp + 0.579999 * yp + 0.014648 * z)
  let m = pq_encode(-0.20151 * xp + 1.120649 * yp + 0.0531008 * z)
  let s = pq_encode(-0.0166008 * xp + 0.2648 * yp + 0.6684799 * z)
  let iz = 0.5 * (l + m)
  let az = 3.524 * l - 4.066708 * m + 0.542708 * s
  let bz = 0.199076 * l + 1.096799 * m - 1.295875 * s
  let c1 = 0.003703703703703704
  let d = -0.56
  let d0 = 1.6295499532821566e-11
  let jz = (1.0 + d) * iz / (1.0 + d * iz) - d0
  let _ = c1
  (jz, az, bz)
}

///|
fn jzazbz_to_xyz_d65(
  jz : Double,
  az : Double,
  bz : Double,
) -> (Double, Double, Double) {
  let d = -0.56
  let d0 = 1.6295499532821566e-11
  let jzd = jz + d0
  let iz = jzd / (1.0 + d - d * jzd)
  let l = pq_decode(iz + 0.1386050432715393 * az + 0.05804731615611886 * bz)
  let m = pq_decode(iz - 0.1386050432715393 * az - 0.05804731615611886 * bz)
  let s = pq_decode(iz - 0.09601924202631895 * az - 0.811891896056039 * bz)
  let xp = 1.9242264357876067 * l -
    1.0047923125953657 * m +
    0.037651404030618 * s
  let yp = 0.35031676209499907 * l +
    0.7264811939316552 * m -
    0.06538442294808501 * s
  let z = -0.09098281098284756 * l -
    0.312728290523074 * m +
    1.5227665613052603 * s
  let b_ = 1.15
  let g_ = 0.66
  let x = (xp + (b_ - 1.0) * z) / b_
  let y = (yp + (g_ - 1.0) * x) / g_
  (x / sdr_white_nits, y / sdr_white_nits, z / sdr_white_nits)
}

///|
fn xyz_d65_to_ictcp(
  x : Double,
  y : Double,
  z : Double,
) -> (Double, Double, Double) {
  let (r, g, b) = xyz_to_lin_2020(x, y, z)
  let rn = r * sdr_white_nits
  let gn = g * sdr_white_nits
  let bn = b * sdr_white_nits
  let l = pq_encode((1688.0 * rn + 2146.0 * gn + 262.0 * bn) / 4096.0)
  let m = pq_encode((683.0 * rn + 2951.0 * gn + 462.0 * bn) / 4096.0)
  let s = pq_encode((99.0 * rn + 309.0 * gn + 3688.0 * bn) / 4096.0)
  let i = 0.5 * l + 0.5 * m
  let ct = (6610.0 * l - 13613.0 * m + 7003.0 * s) / 4096.0
  let cp = (17933.0 * l - 17390.0 * m - 543.0 * s) / 4096.0
  (i, ct, cp)
}

///|
fn ictcp_to_xyz_d65(
  i : Double,
  ct : Double,
  cp : Double,
) -> (Double, Double, Double) {
  let l = pq_decode(i + 0.00860903703793281 * ct + 0.11102962500302595 * cp)
  let m = pq_decode(i - 0.00860903703793281 * ct - 0.11102962500302595 * cp)
  let s = pq_decode(i + 0.5600313357106791 * ct - 0.3206271749873188 * cp)
  let r = (
      3.4366066943330793 * l - 2.5064521186562705 * m + 0.0698454243231915 * s
    ) /
    sdr_white_nits
  let g = (
      -0.7913295555989289 * l + 1.9836004517922909 * m - 0.192270896193362 * s
    ) /
    sdr_white_nits
  let b = (
      -0.0259498996905927 * l - 0.0989137147117265 * m + 1.1248636144023192 * s
    ) /
    sdr_white_nits
  lin_2020_to_xyz(r, g, b)
}
