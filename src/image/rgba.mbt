///|
/// A color of four channels, each expected to be from 0 to 255.
///
/// The constructor does not check the range; only the colors read from a
/// `PixelBuffer` are guaranteed to be within it.
#derive(Eq, Debug)
pub struct Rgba {
  priv r : Int32
  priv g : Int32
  priv b : Int32
  priv a : Int32
}

///|
/// A color from its red, green, blue and alpha channels.
pub fn Rgba::new(r : Int32, g : Int32, b : Int32, a : Int32) -> Rgba {
  { r, g, b, a, }
}

///|
/// The red channel.
pub fn Rgba::r(self : Rgba) -> Int32 {
  self.r
}

///|
/// The green channel.
pub fn Rgba::g(self : Rgba) -> Int32 {
  self.g
}

///|
/// The blue channel.
pub fn Rgba::b(self : Rgba) -> Int32 {
  self.b
}

///|
/// The alpha channel; 255 is fully opaque.
pub fn Rgba::a(self : Rgba) -> Int32 {
  self.a
}
