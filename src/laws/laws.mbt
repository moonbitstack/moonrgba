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
