///|
/// Why a pixel buffer or a region of one was refused.
#derive(Eq, Debug)
pub(all) suberror ImageError {
  /// A width or height that is not positive; holds both.
  InvalidDimensions(Int32, Int32)
  /// The data is not four bytes per pixel; holds the expected and the actual
  /// length.
  DataLengthMismatch(Int32, Int32)
  /// The region reaches outside the image; holds x, y, width and height.
  RegionOutOfBounds(Int32, Int32, Int32, Int32)
}

///|
/// A decoded image: 8-bit RGBA pixels in row-major order, four bytes each.
///
/// Every buffer has positive dimensions and exactly the bytes they imply, so
/// code holding one never has to check either.
#derive(Eq, Debug)
pub struct PixelBuffer {
  priv width : Int32
  priv height : Int32
  priv data : Bytes
}

///|
/// A buffer of `width` by `height` pixels over `data`.
///
/// Raises `InvalidDimensions` unless both sides are positive, and
/// `DataLengthMismatch` unless `data` holds exactly `width * height * 4` bytes.
pub fn PixelBuffer::new(
  width : Int32,
  height : Int32,
  data : Bytes,
) -> PixelBuffer raise ImageError {
  if width <= 0 || height <= 0 {
    raise InvalidDimensions(width, height)
  }
  let expected = width * height * 4
  if data.length() != expected {
    raise DataLengthMismatch(expected, data.length())
  }
  { width, height, data, }
}

///|
/// The width in pixels.
pub fn PixelBuffer::width(self : PixelBuffer) -> Int32 {
  self.width
}

///|
/// The height in pixels.
pub fn PixelBuffer::height(self : PixelBuffer) -> Int32 {
  self.height
}

///|
/// The pixel bytes, as R, G, B, A for each pixel, row by row from the top left.
pub fn PixelBuffer::data(self : PixelBuffer) -> Bytes {
  self.data
}

///|
/// The length of the pixel data in bytes, which is what `MemoryCache` counts.
pub fn PixelBuffer::byte_size(self : PixelBuffer) -> Int32 {
  self.data.length()
}

///|
/// The pixel at column `x`, row `y`, or `None` outside the image.
pub fn PixelBuffer::pixel(self : PixelBuffer, x : Int32, y : Int32) -> Rgba? {
  if x < 0 || y < 0 || x >= self.width || y >= self.height {
    return None
  }
  let offset = (y * self.width + x) * 4
  Some(
    Rgba::new(
      self.data[offset].to_int(),
      self.data[offset + 1].to_int(),
      self.data[offset + 2].to_int(),
      self.data[offset + 3].to_int(),
    ),
  )
}
