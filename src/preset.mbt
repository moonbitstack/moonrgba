// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Perceptually uniform scientific colourmap presets (Matplotlib / Google Turbo).

///|
fn preset_scale(stops : Array[(Int32, Int32, Int32)]) -> ColorScale {
  let colors : Array[Color] = []
  for i = 0; i < stops.length(); i = i + 1 {
    let (r, g, b) = stops[i]
    colors.push(Color::rgb(r, g, b))
  }
  ColorScale::of(colors, space=Oklab)
}

///|
pub fn viridis() -> ColorScale {
  preset_scale([
    (68, 1, 84),
    (71, 44, 122),
    (59, 81, 139),
    (44, 113, 142),
    (33, 144, 141),
    (39, 173, 129),
    (92, 200, 99),
    (170, 220, 50),
    (253, 231, 37),
  ])
}

///|
pub fn magma() -> ColorScale {
  preset_scale([
    (0, 0, 4),
    (28, 16, 68),
    (79, 18, 123),
    (129, 37, 129),
    (181, 54, 122),
    (229, 80, 100),
    (251, 135, 97),
    (254, 194, 135),
    (252, 253, 191),
  ])
}

///|
pub fn inferno() -> ColorScale {
  preset_scale([
    (0, 0, 4),
    (31, 12, 72),
    (85, 15, 109),
    (136, 34, 106),
    (186, 54, 85),
    (227, 89, 51),
    (249, 140, 10),
    (249, 201, 50),
    (252, 255, 164),
  ])
}

///|
pub fn plasma() -> ColorScale {
  preset_scale([
    (13, 8, 135),
    (75, 3, 161),
    (125, 3, 168),
    (168, 34, 150),
    (203, 70, 121),
    (229, 107, 93),
    (248, 148, 65),
    (253, 195, 40),
    (240, 249, 33),
  ])
}

///|
pub fn cividis() -> ColorScale {
  preset_scale([
    (0, 32, 77),
    (0, 52, 110),
    (65, 77, 107),
    (101, 104, 112),
    (124, 123, 120),
    (158, 150, 119),
    (194, 179, 107),
    (228, 207, 83),
    (253, 234, 69),
  ])
}

///|
pub fn turbo() -> ColorScale {
  preset_scale([
    (48, 18, 59),
    (65, 69, 171),
    (40, 133, 224),
    (24, 188, 192),
    (70, 224, 123),
    (164, 242, 60),
    (234, 203, 55),
    (251, 126, 33),
    (186, 30, 10),
  ])
}

///|
pub fn coolwarm() -> ColorScale {
  preset_scale([
    (59, 76, 192),
    (98, 130, 234),
    (141, 176, 254),
    (184, 208, 249),
    (221, 221, 221),
    (245, 196, 173),
    (244, 154, 123),
    (222, 96, 77),
    (180, 4, 38),
  ])
}
