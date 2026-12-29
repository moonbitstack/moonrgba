// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// Compact 8-bit per channel sRGB pixel packing (`Rgba8`).

///|
/// Four 8-bit sRGB channels in `[0, 255]`.
#derive(Eq, Debug)
pub(all) struct Rgba8 {
  r : Int32
  g : Int32
  b : Int32
  a : Int32
}

///|
pub extend Rgba8 with Eq::{equal, not_equal}

///|
pub extend Rgba8 with Debug::{to_repr}

///|
pub fn Rgba8::of(r : Int32, g : Int32, b : Int32, a? : Int32) -> Rgba8 {
  let c = fn(v : Int32) { if v < 0 { 0 } else if v > 255 { 255 } else { v } }
  { r: c(r), g: c(g), b: c(b), a: c(a.unwrap_or(255)), }
}

///|
pub fn Rgba8::of_color(color : Color) -> Rgba8 {
  let srgb = color.to_srgb()
  {
    r: byte_of(srgb.x),
    g: byte_of(srgb.y),
    b: byte_of(srgb.z),
    a: byte_of(srgb.alpha),
  }
}

///|
pub fn Rgba8::to_color(self : Rgba8) -> Color {
  Color::rgb(self.r, self.g, self.b, alpha=self.a.to_double() / 255.0)
}

///|
/// Pack as `0xRRGGBBAA`.
pub fn Rgba8::pack_rgba8(self : Rgba8) -> UInt32 {
  (self.r.reinterpret_as_uint() << 24) |
  (self.g.reinterpret_as_uint() << 16) |
  (self.b.reinterpret_as_uint() << 8) |
  self.a.reinterpret_as_uint()
}

///|
/// Pack as `0xBBGGRRAA`.
pub fn Rgba8::pack_bgra8(self : Rgba8) -> UInt32 {
  (self.b.reinterpret_as_uint() << 24) |
  (self.g.reinterpret_as_uint() << 16) |
  (self.r.reinterpret_as_uint() << 8) |
  self.a.reinterpret_as_uint()
}

///|
/// Pack as `0xAABBGGRR`.
pub fn Rgba8::pack_abgr8(self : Rgba8) -> UInt32 {
  (self.a.reinterpret_as_uint() << 24) |
  (self.b.reinterpret_as_uint() << 16) |
  (self.g.reinterpret_as_uint() << 8) |
  self.r.reinterpret_as_uint()
}

///|
/// Unpack from `0xRRGGBBAA`.
pub fn Rgba8::unpack_rgba8(v : UInt32) -> Rgba8 {
  {
    r: ((v >> 24) & 0xFFU).reinterpret_as_int(),
    g: ((v >> 16) & 0xFFU).reinterpret_as_int(),
    b: ((v >> 8) & 0xFFU).reinterpret_as_int(),
    a: (v & 0xFFU).reinterpret_as_int(),
  }
}

///|
/// Unpack from `0xBBGGRRAA`.
pub fn Rgba8::unpack_bgra8(v : UInt32) -> Rgba8 {
  {
    b: ((v >> 24) & 0xFFU).reinterpret_as_int(),
    g: ((v >> 16) & 0xFFU).reinterpret_as_int(),
    r: ((v >> 8) & 0xFFU).reinterpret_as_int(),
    a: (v & 0xFFU).reinterpret_as_int(),
  }
}

///|
/// Unpack from `0xAABBGGRR`.
pub fn Rgba8::unpack_abgr8(v : UInt32) -> Rgba8 {
  {
    a: ((v >> 24) & 0xFFU).reinterpret_as_int(),
    b: ((v >> 16) & 0xFFU).reinterpret_as_int(),
    g: ((v >> 8) & 0xFFU).reinterpret_as_int(),
    r: (v & 0xFFU).reinterpret_as_int(),
  }
}

///|
/// Convert to compact `Rgba8`.
pub fn Color::to_rgba8(self : Color) -> Rgba8 {
  Rgba8::of_color(self)
}
