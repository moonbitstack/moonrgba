// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "custom ColorSpace ACEScg and ACES2065-1 round-trip" {
  let acg = @moonrgba.aces_cg()
  let a0 = @moonrgba.aces_2065()
  let red = @moonrgba.Color::srgb(0.8, 0.25, 0.1)
  let back_cg = red.to_space(acg).to_srgb()
  assert_true((back_cg.x - red.x).abs() < 1.0e-5)
  assert_true((back_cg.y - red.y).abs() < 1.0e-5)
  assert_true((back_cg.z - red.z).abs() < 1.0e-5)
  let back_a0 = red.to_space(a0).to_srgb()
  assert_true((back_a0.x - red.x).abs() < 1.0e-5)
  assert_true((back_a0.y - red.y).abs() < 1.0e-5)
  assert_true((back_a0.z - red.z).abs() < 1.0e-5)
  assert_eq(acg.code(), "acescg")
  assert_eq(a0.code(), "aces2065-1")
}

///|
test "Okhsv and Okhsl round-trip and gamut property" {
  let c = @moonrgba.Color::rgb(64, 156, 224)
  let back_hsv = c.to_okhsv().to_srgb()
  assert_true((back_hsv.x - c.x).abs() < 1.0e-4)
  assert_true((back_hsv.y - c.y).abs() < 1.0e-4)
  assert_true((back_hsv.z - c.z).abs() < 1.0e-4)
  let back_hsl = c.to_okhsl().to_srgb()
  assert_true((back_hsl.x - c.x).abs() < 1.0e-4)
  assert_true((back_hsl.y - c.y).abs() < 1.0e-4)
  assert_true((back_hsl.z - c.z).abs() < 1.0e-4)
  // Rotating hue at fixed Okhsl L stays inside sRGB gamut
  for h = 0; h < 360; h = h + 30 {
    let s = @moonrgba.Color::okhsl(h.to_double(), 0.9, 0.6)
    assert_true(s.in_gamut(space=Srgb))
  }
}

///|
test "HDR Jzazbz Jzczhz ICtCp and Delta Jz HyAb" {
  let c = @moonrgba.Color::rgb(200, 100, 50)
  let back_jz = c.to_jzazbz().to_srgb()
  assert_true((back_jz.x - c.x).abs() < 1.0e-4)
  assert_true((back_jz.y - c.y).abs() < 1.0e-4)
  assert_true((back_jz.z - c.z).abs() < 1.0e-4)
  let back_jzcz = c.to_jzczhz().to_srgb()
  assert_true((back_jzcz.x - c.x).abs() < 1.0e-4)
  assert_true((back_jzcz.y - c.y).abs() < 1.0e-4)
  assert_true((back_jzcz.z - c.z).abs() < 1.0e-4)
  let back_ic = c.to_ictcp().to_srgb()
  assert_true((back_ic.x - c.x).abs() < 1.0e-4)
  assert_true((back_ic.y - c.y).abs() < 1.0e-4)
  assert_true((back_ic.z - c.z).abs() < 1.0e-4)
  let white = @moonrgba.Color::white()
  let black = @moonrgba.Color::black()
  assert_true(white.delta_e(black, delta=Jz) > 0.1)
  assert_true(white.delta_e(black, delta=HyAb) > 99.0)
  assert_eq(c.delta_e(c, delta=Jz), 0.0)
  assert_eq(c.delta_e(c, delta=HyAb), 0.0)
}

///|
test "CSS Color 5 decode_with: color-mix, light-dark, device-cmyk, relative" {
  let mixed = @moonrgba.Color::decode_with("color-mix(in oklch, red 30%, blue)")
  assert_eq(mixed.space, @moonrgba.Space::Oklch)
  let light = @moonrgba.Color::decode_with("light-dark(#ffffff, #000000)", options={
    scheme: Light,
    current: None,
  })
  assert_eq(light.encode(format=Hex), "#fff")
  let dark = @moonrgba.Color::decode_with("light-dark(#ffffff, #000000)", options={
    scheme: Dark,
    current: None,
  })
  assert_eq(dark.encode(format=Hex), "#000")
  let cmyk = @moonrgba.Color::decode_with("device-cmyk(0 1 1 0)")
  assert_eq(cmyk.encode(format=Hex), "#f00")
  let rel = @moonrgba.Color::decode_with(
    "oklch(from #ff0000 calc(l + 0.1) c h / 0.5)",
  )
  assert_eq(rel.space, @moonrgba.Space::Oklch)
  assert_true((rel.alpha - 0.5).abs() < 1.0e-6)
}

///|
test "WCAG and APCA contrast solving and tonal palette" {
  let bg = @moonrgba.Color::rgb(250, 250, 250)
  let fg = @moonrgba.Color::rgb(200, 200, 200)
  let solved_w = fg.solve_wcag(bg, ratio=4.5)
  assert_true(solved_w.contrast(bg) >= 4.5)
  assert_true(solved_w.in_gamut(space=Srgb))
  let solved_a = fg.solve_apca(bg, lc=60.0)
  assert_true(solved_a.apca(bg).abs() >= 60.0)
  let pal = @moonrgba.tonal_palette(@moonrgba.Color::rgb(59, 130, 246))
  assert_eq(pal.length(), 11)
  for i = 0; i < pal.length(); i = i + 1 {
    assert_true(pal[i].in_gamut(space=Srgb))
  }
  assert_eq(@moonrgba.Color::rgb(59, 130, 246).analogous().length(), 3)
  assert_eq(@moonrgba.Color::rgb(59, 130, 246).triadic().length(), 3)
  assert_eq(
    @moonrgba.Color::rgb(59, 130, 246).split_complementary().length(),
    3,
  )
}

///|
test "CVD simulation severity=0 identity and Daltonization" {
  let c = @moonrgba.Color::rgb(220, 40, 40)
  let id = c.simulate_cvd(Deutan, severity=0.0)
  assert_true((id.x - c.x).abs() < 1.0e-9)
  assert_true((id.y - c.y).abs() < 1.0e-9)
  assert_true((id.z - c.z).abs() < 1.0e-9)
  let d = c.simulate_cvd(Deutan, severity=1.0)
  assert_true(d.delta_e(c, delta=Ok) > 0.05)
  let comp = c.daltonize(Deutan, severity=1.0)
  assert_true(comp.in_gamut(space=Srgb))
}

///|
test "Porter-Duff 12 ops, W3C blend modes, and Rgba8 packing" {
  let src = @moonrgba.Color::srgb(1.0, 0.0, 0.0, alpha=0.5)
  let dst = @moonrgba.Color::srgb(0.0, 0.0, 1.0, alpha=1.0)
  let over = src.composite(dst, op=SourceOver)
  assert_true((over.alpha - 1.0).abs() < 1.0e-6)
  let clear = src.composite(dst, op=Clear)
  assert_eq(clear.alpha, 0.0)
  let mult = @moonrgba.Color::white().blend(dst, mode=Multiply).to_srgb()
  assert_true((mult.z - 1.0).abs() < 1.0e-6)
  let p = @moonrgba.Rgba8::of(12, 34, 56, a=200)
  assert_eq(@moonrgba.Rgba8::unpack_rgba8(p.pack_rgba8()), p)
  assert_eq(@moonrgba.Rgba8::unpack_bgra8(p.pack_bgra8()), p)
  assert_eq(@moonrgba.Rgba8::unpack_abgr8(p.pack_abgr8()), p)
}

///|
test "ColorScale presets and Lut1D / Lut3D cube round-trip" {
  let v = @moonrgba.viridis()
  assert_eq(v.samples(5).length(), 5)
  let bez = @moonrgba.ColorScale::of(
    [
      @moonrgba.Color::black(),
      @moonrgba.Color::rgb(200, 50, 50),
      @moonrgba.Color::white(),
    ],
    curve=Bezier,
  )
  assert_true(bez[0.5].to_oklab().x > 0.2)
  let lut1 = @moonrgba.Lut1D::bake(17, fn(c) { c })
  let c = @moonrgba.Color::srgb(0.25, 0.5, 0.75)
  let b1 = lut1[c]
  assert_true((b1.x - c.x).abs() < 1.0e-6)
  assert_true((b1.y - c.y).abs() < 1.0e-6)
  assert_true((b1.z - c.z).abs() < 1.0e-6)
  // Identity 3D LUT tetrahedral interpolation must be exact on neutral axis
  let lut3 = @moonrgba.Lut3D::bake(9, fn(x) { x })
  let grey = @moonrgba.Color::srgb(0.37, 0.37, 0.37)
  let bg = lut3[grey]
  assert_true((bg.x - 0.37).abs() < 1.0e-12)
  assert_true((bg.y - 0.37).abs() < 1.0e-12)
  assert_true((bg.z - 0.37).abs() < 1.0e-12)
  let cube_txt = lut3.encode_cube()
  let decoded = @moonrgba.Lut3D::decode_cube(cube_txt)
  assert_eq(decoded.size, 9)
  assert_eq(decoded.data.length(), 729)
}
