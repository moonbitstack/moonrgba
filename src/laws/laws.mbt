///|
/// Clamps an 8-bit channel component into the inclusive `[0, 255]` byte range.
pub fn clamp_u8(
  v : Int32,
) -> Int32 where {
  proof_ensure: r => r >= 0 && r <= 255,
} {
  if v < 0 {
    0
  } else if v > 255 {
    255
  } else {
    v
  }
}

///|
/// Maps 6x6x6 ANSI cube coordinates (`0..5`) into the `[16, 231]` palette range.
pub fn ansi_cube_index(
  r : Int32,
  g : Int32,
  b : Int32,
) -> Int32 where {
  proof_require: r >= 0 && r <= 5 && g >= 0 && g <= 5 && b >= 0 && b <= 5,
  proof_ensure: idx => idx >= 16 && idx <= 231,
} {
  16 + 36 * r + 6 * g + b
}

///|
/// Maps 24-step grayscale ramp coordinates (`0..23`) into `[232, 255]`.
pub fn ansi_gray_index(
  step : Int32,
) -> Int32 where {
  proof_require: step >= 0 && step <= 23,
  proof_ensure: idx => idx >= 232 && idx <= 255,
} {
  232 + step
}

///|
/// Normalizes an integer hue angle in degrees into `[0, 360)`.
pub fn normalize_hue_deg(
  deg : Int32,
) -> Int32 where {
  proof_ensure: r => r >= 0 && r < 360,
} {
  let rem = deg % 360
  if rem < 0 {
    rem + 360
  } else {
    rem
  }
}

///|
/// Porter-Duff premultiplied channel invariant: `0 <= out <= alpha <= 255`.
pub fn premul_clamp_channel(
  c : Int32,
  a : Int32,
) -> Int32 where {
  proof_require: a >= 0 && a <= 255,
  proof_ensure: r => r >= 0 && r <= a && r <= 255,
} {
  if c <= 0 {
    0
  } else if c >= a {
    a
  } else {
    c
  }
}

///|
/// Premultiplied source-over alpha in fixed-point `[0, 255]` stays bounded.
pub fn porter_over_alpha(
  sa : Int32,
  da : Int32,
) -> Int32 where {
  proof_require: sa >= 0 && sa <= 255 && da >= 0 && da <= 255,
  proof_ensure: r => r >= sa && r >= da && r <= 255,
} {
  let out = sa + (da * (255 - sa) + 127) / 255
  if out > 255 {
    255
  } else if out < sa {
    sa
  } else if out < da {
    da
  } else {
    out
  }
}

///|
/// 8-bit RGBA arithmetic pack/unpack round-trip extracts the exact red byte.
pub fn pack_unpack_red(
  r : Int32,
  g : Int32,
  b : Int32,
  a : Int32,
) -> Int32 where {
  proof_require: r >= 0 &&
  r <= 255 &&
  g >= 0 &&
  g <= 255 &&
  b >= 0 &&
  b <= 255 &&
  a >= 0 &&
  a <= 255,
  proof_ensure: out => out == r,
} {
  let packed = r * 16777216 + g * 65536 + b * 256 + a
  packed / 16777216 % 256
}

///|
/// 8-bit RGBA arithmetic pack/unpack round-trip extracts the exact green byte.
pub fn pack_unpack_green(
  r : Int32,
  g : Int32,
  b : Int32,
  a : Int32,
) -> Int32 where {
  proof_require: r >= 0 &&
  r <= 255 &&
  g >= 0 &&
  g <= 255 &&
  b >= 0 &&
  b <= 255 &&
  a >= 0 &&
  a <= 255,
  proof_ensure: out => out == g,
} {
  let packed = r * 16777216 + g * 65536 + b * 256 + a
  packed / 65536 % 256
}

///|
/// 8-bit RGBA arithmetic pack/unpack round-trip extracts the exact blue byte.
pub fn pack_unpack_blue(
  r : Int32,
  g : Int32,
  b : Int32,
  a : Int32,
) -> Int32 where {
  proof_require: r >= 0 &&
  r <= 255 &&
  g >= 0 &&
  g <= 255 &&
  b >= 0 &&
  b <= 255 &&
  a >= 0 &&
  a <= 255,
  proof_ensure: out => out == b,
} {
  let packed = r * 16777216 + g * 65536 + b * 256 + a
  packed / 256 % 256
}

///|
/// 8-bit RGBA arithmetic pack/unpack round-trip extracts the exact alpha byte.
pub fn pack_unpack_alpha(
  r : Int32,
  g : Int32,
  b : Int32,
  a : Int32,
) -> Int32 where {
  proof_require: r >= 0 &&
  r <= 255 &&
  g >= 0 &&
  g <= 255 &&
  b >= 0 &&
  b <= 255 &&
  a >= 0 &&
  a <= 255,
  proof_ensure: out => out == a,
} {
  let packed = r * 16777216 + g * 65536 + b * 256 + a
  packed % 256
}

///|
/// 3D LUT linear lattice index is always strictly inside `[0, size^3)`.
pub fn lut3d_index(
  size : Int32,
  r : Int32,
  g : Int32,
  b : Int32,
) -> Int32 where {
  proof_require: size >= 2 &&
  size <= 65 &&
  r >= 0 &&
  r < size &&
  g >= 0 &&
  g < size &&
  b >= 0 &&
  b < size,
  proof_ensure: idx => idx >= 0 && idx < size * size * size,
} {
  (b * size + g) * size + r
}

///|
/// Discrete scale class quantization maps any bin into `[0, classes - 1]`.
pub fn scale_class_bin(
  idx : Int32,
  classes : Int32,
) -> Int32 where {
  proof_require: classes >= 1,
  proof_ensure: bin => bin >= 0 && bin < classes,
} {
  if idx < 0 {
    0
  } else if idx >= classes {
    classes - 1
  } else {
    idx
  }
}

///|
/// Integer WCAG luminance ordering helper is symmetric (`max >= min >= 0`).
pub fn wcag_max_luma(
  a : Int32,
  b : Int32,
) -> Int32 where {
  proof_require: a >= 0 && b >= 0,
  proof_ensure: r => r >= a && r >= b && r >= 0,
} {
  if a >= b {
    a
  } else {
    b
  }
}
