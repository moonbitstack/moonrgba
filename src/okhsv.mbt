// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Björn Ottosson's Okhsv and Okhsl perceptual colour picker spaces (2021).
// Guarantees uniform perceived lightness across hues within the sRGB gamut.

///|
fn toe(x : Double) -> Double {
  let k1 = 0.206
  let k2 = 0.03
  let k3 = (1.0 + k1) / (1.0 + k2)
  0.5 *
  (k3 * x - k1 + ((k3 * x - k1) * (k3 * x - k1) + 4.0 * k2 * k3 * x).sqrt())
}

///|
fn toe_inv(x : Double) -> Double {
  let k1 = 0.206
  let k2 = 0.03
  let k3 = (1.0 + k1) / (1.0 + k2)
  (x * x + k1 * x) / (k3 * (x + k2))
}

///|
fn oklab_to_linear_srgb_fast(
  l : Double,
  a : Double,
  b : Double,
) -> (Double, Double, Double) {
  let (x, y, z) = oklab_to_xyz_d65(l, a, b)
  xyz_to_lin_srgb(x, y, z)
}

///|
fn find_max_saturation(a : Double, b : Double) -> Double {
  let mut k0 = 0.0
  let mut k1 = 0.0
  let mut k2 = 0.0
  let mut k3 = 0.0
  let mut k4 = 0.0
  let mut wl = 0.0
  let mut wm = 0.0
  let mut ws = 0.0
  if -1.88170328 * a - 0.80936493 * b > 1.0 {
    k0 = 1.19086277
    k1 = 1.76576728
    k2 = 0.59662641
    k3 = 0.75515197
    k4 = 0.56771245
    wl = 4.0767416621
    wm = -3.3077115913
    ws = 0.2309699292
  } else if 1.81444104 * a - 1.19445276 * b > 1.0 {
    k0 = 0.73956515
    k1 = -0.45954404
    k2 = 0.08285427
    k3 = 0.12541070
    k4 = 0.14503204
    wl = -1.2684380046
    wm = 2.6097574011
    ws = -0.3413193965
  } else {
    k0 = 1.35733652
    k1 = -0.00915799
    k2 = -1.15130210
    k3 = -0.50559606
    k4 = 0.00692167
    wl = -0.0041960863
    wm = -0.7034186147
    ws = 1.7076147010
  }
  let mut s = k0 + k1 * a + k2 * b + k3 * a * a + k4 * a * b
  let kl = 0.3963377774 * a + 0.2158037573 * b
  let km = -0.1055613458 * a - 0.0638541728 * b
  let ks = -0.0894841775 * a - 1.2914855480 * b
  for _i = 0; _i < 1; _i = _i + 1 {
    let l = 1.0 + s * kl
    let m = 1.0 + s * km
    let sh = 1.0 + s * ks
    let l3 = l * l * l
    let m3 = m * m * m
    let s3 = sh * sh * sh
    let ld = 3.0 * kl * l * l
    let md = 3.0 * km * m * m
    let sd = 3.0 * ks * sh * sh
    let ldd = 6.0 * kl * kl * l
    let mdd = 6.0 * km * km * m
    let sdd = 6.0 * ks * ks * sh
    let f = wl * l3 + wm * m3 + ws * s3
    let fd = wl * ld + wm * md + ws * sd
    let fdd = wl * ldd + wm * mdd + ws * sdd
    s = s - f * fd / (fd * fd - 0.5 * f * fdd)
  }
  s
}

///|
fn find_cusp(a : Double, b : Double) -> (Double, Double) {
  let s_cusp = find_max_saturation(a, b)
  let (r, g, bl) = oklab_to_linear_srgb_fast(1.0, s_cusp * a, s_cusp * b)
  let l_cusp = @math.cbrt(1.0 / max3(r, g, bl))
  (l_cusp, l_cusp * s_cusp)
}

///|
fn find_gamut_intersection(
  a : Double,
  b : Double,
  l1 : Double,
  c1 : Double,
  l0 : Double,
  cusp : (Double, Double),
) -> Double {
  let (lc, cc) = cusp
  if (l1 - l0) * cc - (lc - l0) * c1 <= 0.0 {
    return cc * l0 / (c1 * lc + cc * (l0 - l1))
  }
  let mut t = cc * (l0 - 1.0) / (c1 * (lc - 1.0) + cc * (l0 - l1))
  let dl = l1 - l0
  let dc = c1
  let kl = 0.3963377774 * a + 0.2158037573 * b
  let km = -0.1055613458 * a - 0.0638541728 * b
  let ks = -0.0894841775 * a - 1.2914855480 * b
  let ld = dl + dc * kl
  let md = dl + dc * km
  let sd = dl + dc * ks
  let l = l0 * (1.0 - t) + t * l1
  let c = t * c1
  let l_ = l + c * kl
  let m_ = l + c * km
  let s_ = l + c * ks
  let l3 = l_ * l_ * l_
  let m3 = m_ * m_ * m_
  let s3 = s_ * s_ * s_
  let ldt = 3.0 * ld * l_ * l_
  let mdt = 3.0 * md * m_ * m_
  let sdt = 3.0 * sd * s_ * s_
  let ldt2 = 6.0 * ld * ld * l_
  let mdt2 = 6.0 * md * md * m_
  let sdt2 = 6.0 * sd * sd * s_
  let r = 4.0767416621 * l3 - 3.3077115913 * m3 + 0.2309699292 * s3 - 1.0
  let r1 = 4.0767416621 * ldt - 3.3077115913 * mdt + 0.2309699292 * sdt
  let r2 = 4.0767416621 * ldt2 - 3.3077115913 * mdt2 + 0.2309699292 * sdt2
  let ur = r1 / (r1 * r1 - 0.5 * r * r2)
  let mut tr = if ur >= 0.0 { -r * ur } else { 1.0e9 }
  let g = -1.2684380046 * l3 + 2.6097574011 * m3 - 0.3413193965 * s3 - 1.0
  let g1 = -1.2684380046 * ldt + 2.6097574011 * mdt - 0.3413193965 * sdt
  let g2 = -1.2684380046 * ldt2 + 2.6097574011 * mdt2 - 0.3413193965 * sdt2
  let ug = g1 / (g1 * g1 - 0.5 * g * g2)
  let tg = if ug >= 0.0 { -g * ug } else { 1.0e9 }
  let bl = -0.0041960863 * l3 - 0.7034186147 * m3 + 1.7076147010 * s3 - 1.0
  let bl1 = -0.0041960863 * ldt - 0.7034186147 * mdt + 1.7076147010 * sdt
  let bl2 = -0.0041960863 * ldt2 - 0.7034186147 * mdt2 + 1.7076147010 * sdt2
  let ub = bl1 / (bl1 * bl1 - 0.5 * bl * bl2)
  let tb = if ub >= 0.0 { -bl * ub } else { 1.0e9 }
  tr = if tg < tr { tg } else { tr }
  tr = if tb < tr { tb } else { tr }
  t = t + tr
  t
}

///|
fn st_mid_for_cs(a : Double, b : Double) -> (Double, Double) {
  let s = 0.11516993 +
    1.0 /
    (
      7.44778970 +
      4.15901240 * b +
      a *
      (
        -2.19557347 +
        1.75198401 * b +
        a *
        (
          -2.13704948 -
          10.02301043 * b +
          a * (-4.24894561 + 5.38770819 * b + 4.69891013 * a)
        )
      )
    )
  let t = 0.11239642 +
    1.0 /
    (
      1.61320320 -
      0.68124379 * b +
      a *
      (
        0.40370612 +
        0.90148123 * b +
        a *
        (
          -0.27087943 +
          0.61223990 * b +
          a * (0.00299215 - 0.45399568 * b - 0.14661872 * a)
        )
      )
    )
  (s, t)
}

///|
fn get_cs(l : Double, a : Double, b : Double) -> (Double, Double, Double) {
  let cusp = find_cusp(a, b)
  let c_max = find_gamut_intersection(a, b, l, 1.0, l, cusp)
  let (s_max, t_max) = (cusp.1 / cusp.0, cusp.1 / (1.0 - cusp.0))
  let k = c_max /
    (if l * s_max < (1.0 - l) * t_max { l * s_max } else { (1.0 - l) * t_max })
  let (s_mid, t_mid) = st_mid_for_cs(a, b)
  let ca = l * s_mid
  let cb = (1.0 - l) * t_mid
  let c_mid = 0.9 *
    k *
    (1.0 / (1.0 / (ca * ca * ca * ca) + 1.0 / (cb * cb * cb * cb)))
    .sqrt()
    .sqrt()
  let ca0 = l * 0.4
  let cb0 = (1.0 - l) * 0.8
  let c0 = (1.0 / (1.0 / (ca0 * ca0) + 1.0 / (cb0 * cb0))).sqrt()
  (c0, c_mid, c_max)
}

///|
fn okhsv_to_oklab(
  h : Double,
  s : Double,
  v : Double,
) -> (Double, Double, Double) {
  let s = clamp01(or_zero(s))
  let v = clamp01(or_zero(v))
  let rad = hue_of(h) * @math.PI / 180.0
  let a_ = @math.cos(rad)
  let b_ = @math.sin(rad)
  let cusp = find_cusp(a_, b_)
  let (s_max, t_max) = (cusp.1 / cusp.0, cusp.1 / (1.0 - cusp.0))
  let s0 = 0.5
  let k = 1.0 - s0 / s_max
  let lv = 1.0 - s * s0 / (s0 + t_max - t_max * k * s)
  let cv = s * t_max * s0 / (s0 + t_max - t_max * k * s)
  let mut l = v * lv
  let mut c = v * cv
  let lvt = toe_inv(lv)
  let cvt = cv * lvt / lv
  let l_new = toe_inv(l)
  c = if l > 0.0 { c * l_new / l } else { 0.0 }
  l = l_new
  let (r, g, bl) = oklab_to_linear_srgb_fast(lvt, a_ * cvt, b_ * cvt)
  let scale_l = @math.cbrt(
    1.0 / (if max3(r, g, bl) > 0.0 { max3(r, g, bl) } else { 1.0 }),
  )
  l = l * scale_l
  c = c * scale_l
  (l, c * a_, c * b_)
}

///|
fn oklab_to_okhsv(
  l : Double,
  a : Double,
  b : Double,
) -> (Double, Double, Double) {
  let c = @math.hypot(a, b)
  if l <= 1.0e-9 {
    return (@double.not_a_number, 0.0, 0.0)
  }
  if c <= 1.0e-9 {
    return (@double.not_a_number, 0.0, toe(l))
  }
  let a_ = a / c
  let b_ = b / c
  let mut h = @math.atan2(b, a) * 180.0 / @math.PI
  if h < 0.0 {
    h = h + 360.0
  }
  let cusp = find_cusp(a_, b_)
  let (s_max, t_max) = (cusp.1 / cusp.0, cusp.1 / (1.0 - cusp.0))
  let s0 = 0.5
  let k = 1.0 - s0 / s_max
  let t = t_max / (c + l * t_max)
  let lv = t * l
  let cv = t * c
  let lvt = toe_inv(lv)
  let cvt = cv * lvt / lv
  let (r, g, bl) = oklab_to_linear_srgb_fast(lvt, a_ * cvt, b_ * cvt)
  let scale_l = @math.cbrt(
    1.0 / (if max3(r, g, bl) > 0.0 { max3(r, g, bl) } else { 1.0 }),
  )
  let ln = l / scale_l
  let cn = c / scale_l
  let lt = toe(ln)
  let ct = if ln > 0.0 { cn * lt / ln } else { 0.0 }
  let v = lt / lv
  let s = (s0 + t_max) * cv / (t_max * s0 + t_max * k * cv)
  let _ = ct
  (h, clamp01(s), clamp01(v))
}

///|
fn okhsl_to_oklab(
  h : Double,
  s : Double,
  l : Double,
) -> (Double, Double, Double) {
  let s = clamp01(or_zero(s))
  let l = clamp01(or_zero(l))
  if l >= 1.0 {
    return (1.0, 0.0, 0.0)
  }
  if l <= 0.0 {
    return (0.0, 0.0, 0.0)
  }
  let rad = hue_of(h) * @math.PI / 180.0
  let a_ = @math.cos(rad)
  let b_ = @math.sin(rad)
  let ok_l = toe_inv(l)
  let (c0, c_mid, c_max) = get_cs(ok_l, a_, b_)
  let mid = 0.8
  let mid_inv = 1.25
  let c = if s < mid {
    let t = mid_inv * s
    let k1 = mid * c0
    let k2 = 1.0 - k1 / c_mid
    t * k1 / (1.0 - k2 * t)
  } else {
    let t = (s - mid) / (1.0 - mid)
    let k0 = c_mid
    let k1 = (1.0 - mid) * c_mid * c_mid * mid_inv * mid_inv / c0
    let k2 = 1.0 - k1 / (c_max - c_mid)
    k0 + t * k1 / (1.0 - k2 * t)
  }
  (ok_l, c * a_, c * b_)
}

///|
fn oklab_to_okhsl(
  l : Double,
  a : Double,
  b : Double,
) -> (Double, Double, Double) {
  if l >= 1.0 - 1.0e-9 {
    return (@double.not_a_number, 0.0, 1.0)
  }
  if l <= 1.0e-9 {
    return (@double.not_a_number, 0.0, 0.0)
  }
  let c = @math.hypot(a, b)
  if c <= 1.0e-9 {
    return (@double.not_a_number, 0.0, toe(l))
  }
  let a_ = a / c
  let b_ = b / c
  let mut h = @math.atan2(b, a) * 180.0 / @math.PI
  if h < 0.0 {
    h = h + 360.0
  }
  let (c0, c_mid, c_max) = get_cs(l, a_, b_)
  let mid = 0.8
  let mid_inv = 1.25
  let s = if c < c_mid {
    let k1 = mid * c0
    let k2 = 1.0 - k1 / c_mid
    let t = c / (k1 + k2 * c)
    t * mid
  } else {
    let k0 = c_mid
    let k1 = (1.0 - mid) * c_mid * c_mid * mid_inv * mid_inv / c0
    let k2 = 1.0 - k1 / (c_max - c_mid)
    let t = (c - k0) / (k1 + k2 * (c - k0))
    mid + (1.0 - mid) * t
  }
  (h, clamp01(s), clamp01(toe(l)))
}
