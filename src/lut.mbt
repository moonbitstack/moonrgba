// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// 1D and 3D colour lookup tables (`Lut1D`, `Lut3D`) with tetrahedral
// interpolation and `.cube` text codec.

///|
/// One-dimensional RGB lookup table with linear interpolation.
pub struct Lut1D {
  size : Int32
  data : Array[(Double, Double, Double)]
}

///|
/// Bake a `Lut1D` by evaluating `transform` across `[0, 1]`.
pub fn Lut1D::bake(size : Int32, transform : (Color) -> Color) -> Lut1D {
  let n = if size < 2 { 2 } else { size }
  let data : Array[(Double, Double, Double)] = []
  let denom = (n - 1).to_double()
  for i = 0; i < n; i = i + 1 {
    let t = i.to_double() / denom
    let c = transform(Color::srgb(t, t, t)).to_srgb()
    data.push((or_zero(c.x), or_zero(c.y), or_zero(c.z)))
  }
  { size: n, data, }
}

///|
fn lut1d_channel(
  data : Array[(Double, Double, Double)],
  size : Int32,
  ch : Int32,
  v : Double,
) -> Double {
  let x = clamp01(or_zero(v)) * (size - 1).to_double()
  let lo = @math.floor(x).to_int()
  let hi = if lo + 1 < size { lo + 1 } else { size - 1 }
  let f = x - lo.to_double()
  let a = match ch {
    0 => data[lo].0
    1 => data[lo].1
    _ => data[lo].2
  }
  let b = match ch {
    0 => data[hi].0
    1 => data[hi].1
    _ => data[hi].2
  }
  a + (b - a) * f
}

///|
#alias("_[_]")
pub fn Lut1D::apply(self : Lut1D, color : Color) -> Color {
  let s = color.to_srgb()
  Color::srgb(
    lut1d_channel(self.data, self.size, 0, s.x),
    lut1d_channel(self.data, self.size, 1, s.y),
    lut1d_channel(self.data, self.size, 2, s.z),
    alpha=s.alpha,
  )
}

///|
/// Three-dimensional RGB lookup table (`size^3`, R fastest as in `.cube`).
pub struct Lut3D {
  size : Int32
  data : Array[(Double, Double, Double)]
}

///|
/// Bake a `Lut3D` from any `(Color) -> Color` pipeline.
pub fn Lut3D::bake(size : Int32, transform : (Color) -> Color) -> Lut3D {
  let n = if size < 2 { 2 } else { size }
  let data : Array[(Double, Double, Double)] = []
  let denom = (n - 1).to_double()
  for b = 0; b < n; b = b + 1 {
    for g = 0; g < n; g = g + 1 {
      for r = 0; r < n; r = r + 1 {
        let c = transform(
          Color::srgb(
            r.to_double() / denom,
            g.to_double() / denom,
            b.to_double() / denom,
          ),
        ).to_srgb()
        data.push((or_zero(c.x), or_zero(c.y), or_zero(c.z)))
      }
    }
  }
  { size: n, data, }
}

///|
fn Lut3D::at(
  self : Lut3D,
  r : Int32,
  g : Int32,
  b : Int32,
) -> (Double, Double, Double) {
  self.data[(b * self.size + g) * self.size + r]
}

///|
fn lerp3(
  a : (Double, Double, Double),
  b : (Double, Double, Double),
  t : Double,
) -> (Double, Double, Double) {
  (a.0 + (b.0 - a.0) * t, a.1 + (b.1 - a.1) * t, a.2 + (b.2 - a.2) * t)
}

///|
/// Apply this 3D LUT using tetrahedral interpolation (exact on neutral axis).
#alias("_[_]")
pub fn Lut3D::apply(self : Lut3D, color : Color) -> Color {
  let s = color.to_srgb()
  let max_i = (self.size - 1).to_double()
  let fr = clamp01(or_zero(s.x)) * max_i
  let fg = clamp01(or_zero(s.y)) * max_i
  let fb = clamp01(or_zero(s.z)) * max_i
  let r0 = @math.floor(fr).to_int()
  let g0 = @math.floor(fg).to_int()
  let b0 = @math.floor(fb).to_int()
  let r1 = if r0 + 1 < self.size { r0 + 1 } else { r0 }
  let g1 = if g0 + 1 < self.size { g0 + 1 } else { g0 }
  let b1 = if b0 + 1 < self.size { b0 + 1 } else { b0 }
  let dr = fr - r0.to_double()
  let dg = fg - g0.to_double()
  let db = fb - b0.to_double()
  let c000 = self.at(r0, g0, b0)
  let c111 = self.at(r1, g1, b1)
  let (out_r, out_g, out_b) = if dr >= dg {
    if dg >= db {
      let c100 = self.at(r1, g0, b0)
      let c110 = self.at(r1, g1, b0)
      (
        c000.0 +
        (c100.0 - c000.0) * dr +
        (c110.0 - c100.0) * dg +
        (c111.0 - c110.0) * db,
        c000.1 +
        (c100.1 - c000.1) * dr +
        (c110.1 - c100.1) * dg +
        (c111.1 - c110.1) * db,
        c000.2 +
        (c100.2 - c000.2) * dr +
        (c110.2 - c100.2) * dg +
        (c111.2 - c110.2) * db,
      )
    } else if dr >= db {
      let c100 = self.at(r1, g0, b0)
      let c101 = self.at(r1, g0, b1)
      (
        c000.0 +
        (c100.0 - c000.0) * dr +
        (c111.0 - c101.0) * dg +
        (c101.0 - c100.0) * db,
        c000.1 +
        (c100.1 - c000.1) * dr +
        (c111.1 - c101.1) * dg +
        (c101.1 - c100.1) * db,
        c000.2 +
        (c100.2 - c000.2) * dr +
        (c111.2 - c101.2) * dg +
        (c101.2 - c100.2) * db,
      )
    } else {
      let c001 = self.at(r0, g0, b1)
      let c101 = self.at(r1, g0, b1)
      (
        c000.0 +
        (c101.0 - c001.0) * dr +
        (c111.0 - c101.0) * dg +
        (c001.0 - c000.0) * db,
        c000.1 +
        (c101.1 - c001.1) * dr +
        (c111.1 - c101.1) * dg +
        (c001.1 - c000.1) * db,
        c000.2 +
        (c101.2 - c001.2) * dr +
        (c111.2 - c101.2) * dg +
        (c001.2 - c000.2) * db,
      )
    }
  } else if db >= dg {
    let c001 = self.at(r0, g0, b1)
    let c011 = self.at(r0, g1, b1)
    (
      c000.0 +
      (c111.0 - c011.0) * dr +
      (c011.0 - c001.0) * dg +
      (c001.0 - c000.0) * db,
      c000.1 +
      (c111.1 - c011.1) * dr +
      (c011.1 - c001.1) * dg +
      (c001.1 - c000.1) * db,
      c000.2 +
      (c111.2 - c011.2) * dr +
      (c011.2 - c001.2) * dg +
      (c001.2 - c000.2) * db,
    )
  } else if db >= dr {
    let c010 = self.at(r0, g1, b0)
    let c011 = self.at(r0, g1, b1)
    (
      c000.0 +
      (c111.0 - c011.0) * dr +
      (c010.0 - c000.0) * dg +
      (c011.0 - c010.0) * db,
      c000.1 +
      (c111.1 - c011.1) * dr +
      (c010.1 - c000.1) * dg +
      (c011.1 - c010.1) * db,
      c000.2 +
      (c111.2 - c011.2) * dr +
      (c010.2 - c000.2) * dg +
      (c011.2 - c010.2) * db,
    )
  } else {
    let c010 = self.at(r0, g1, b0)
    let c110 = self.at(r1, g1, b0)
    (
      c000.0 +
      (c110.0 - c010.0) * dr +
      (c010.0 - c000.0) * dg +
      (c111.0 - c110.0) * db,
      c000.1 +
      (c110.1 - c010.1) * dr +
      (c010.1 - c000.1) * dg +
      (c111.1 - c110.1) * db,
      c000.2 +
      (c110.2 - c010.2) * dr +
      (c010.2 - c000.2) * dg +
      (c111.2 - c110.2) * db,
    )
  }
  Color::srgb(out_r, out_g, out_b, alpha=s.alpha)
}

///|
/// Apply this 3D LUT using trilinear interpolation.
pub fn Lut3D::apply_trilinear(self : Lut3D, color : Color) -> Color {
  let s = color.to_srgb()
  let max_i = (self.size - 1).to_double()
  let fr = clamp01(or_zero(s.x)) * max_i
  let fg = clamp01(or_zero(s.y)) * max_i
  let fb = clamp01(or_zero(s.z)) * max_i
  let r0 = @math.floor(fr).to_int()
  let g0 = @math.floor(fg).to_int()
  let b0 = @math.floor(fb).to_int()
  let r1 = if r0 + 1 < self.size { r0 + 1 } else { r0 }
  let g1 = if g0 + 1 < self.size { g0 + 1 } else { g0 }
  let b1 = if b0 + 1 < self.size { b0 + 1 } else { b0 }
  let dr = fr - r0.to_double()
  let dg = fg - g0.to_double()
  let db = fb - b0.to_double()
  let c00 = lerp3(self.at(r0, g0, b0), self.at(r1, g0, b0), dr)
  let c10 = lerp3(self.at(r0, g1, b0), self.at(r1, g1, b0), dr)
  let c01 = lerp3(self.at(r0, g0, b1), self.at(r1, g0, b1), dr)
  let c11 = lerp3(self.at(r0, g1, b1), self.at(r1, g1, b1), dr)
  let c0 = lerp3(c00, c10, dg)
  let c1 = lerp3(c01, c11, dg)
  let out = lerp3(c0, c1, db)
  Color::srgb(out.0, out.1, out.2, alpha=s.alpha)
}

///|
/// Serialise this 3D LUT in standard `.cube` text format.
pub fn Lut3D::encode_cube(self : Lut3D) -> String {
  let out = StringBuilder()
  out.write_string("LUT_3D_SIZE ")
  out.write_string(self.size.to_string())
  out.write_char('\n')
  for i = 0; i < self.data.length(); i = i + 1 {
    let (r, g, b) = self.data[i]
    out.write_string(decimal(r))
    out.write_char(' ')
    out.write_string(decimal(g))
    out.write_char(' ')
    out.write_string(decimal(b))
    out.write_char('\n')
  }
  out.to_string()
}

///|
/// Decode a 3D LUT from standard `.cube` text format.
pub fn Lut3D::decode_cube(text : StringView) -> Lut3D raise Refused {
  let mut size : Int32 = 0
  let data : Array[(Double, Double, Double)] = []
  let cursor = Cursor::new(text)
  while !cursor.done() {
    while !cursor.done() &&
          (
            is_space(cursor.peek()) ||
            cursor.peek() == 0x0A ||
            cursor.peek() == 0x0D
          ) {
      cursor.bump()
    }
    if cursor.done() {
      break
    }
    if cursor.peek() == 0x23 {
      while !cursor.done() && cursor.peek() != 0x0A {
        cursor.bump()
      }
      continue
    }
    if is_name_start(cursor.peek()) {
      let word = cursor.ident()
      if word.equal_ignore_ascii_case("LUT_3D_SIZE") {
        cursor.skip_spaces()
        size = parse_number(cursor).to_int()
      } else {
        while !cursor.done() && cursor.peek() != 0x0A {
          cursor.bump()
        }
      }
      continue
    }
    let r = parse_number(cursor)
    cursor.skip_spaces()
    let g = parse_number(cursor)
    cursor.skip_spaces()
    let b = parse_number(cursor)
    data.push((r, g, b))
  }
  if size < 2 || data.length() != size * size * size {
    raise Unexpected(
      at=0,
      got=data.length().to_string(),
      want="size^3 LUT entries",
    )
  }
  { size, data, }
}
