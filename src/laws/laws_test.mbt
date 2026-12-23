// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "color law invariants" {
  assert_eq(@laws.clamp_u8(-10), 0)
  assert_eq(@laws.clamp_u8(128), 128)
  assert_eq(@laws.clamp_u8(300), 255)
  assert_eq(@laws.ansi_cube_index(0, 0, 0), 16)
  assert_eq(@laws.ansi_cube_index(5, 5, 5), 231)
  assert_eq(@laws.ansi_gray_index(0), 232)
  assert_eq(@laws.ansi_gray_index(23), 255)
  assert_eq(@laws.normalize_hue_deg(-30), 330)
  assert_eq(@laws.normalize_hue_deg(390), 30)
}
