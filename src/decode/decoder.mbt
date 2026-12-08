///|
/// Why bytes could not be turned into an image.
#derive(Eq, Debug)
pub(all) suberror DecodeError {
  /// The bytes match no format this library knows.
  UnknownFormat
  /// The data ends before the image does.
  Truncated
  /// The data breaks its format's rules; the text says how.
  Malformed(String)
  /// The data is valid but uses a feature this decoder does not implement.
  Unsupported(String)
  /// The image has more pixels than `DecodeLimits` allow; holds its width and
  /// height.
  LimitExceeded(Int32, Int32)
}

///|
/// A decoder for one image format.
///
/// `ImagePipeline` picks the decoder whose `format` matches what
/// `detect_format` finds in the bytes.
pub(open) trait ImageDecoder {
  /// The format this decoder reads.
  fn format(Self) -> @image.ImageFormat
  /// Decode a whole file into 8-bit RGBA pixels, or say why it cannot be done.
  fn decode(Self, Bytes) -> @image.PixelBuffer raise DecodeError
}

///|
/// The format `data` claims to be, judged by its leading signature bytes alone.
///
/// `None` means no known signature; it does not mean the rest of the data is
/// sound, which only a decoder can tell.
pub fn detect_format(data : Bytes) -> @image.ImageFormat? {
  if data.length() >= 8 &&
    data[0] == b'\x89' &&
    data[1] == b'P' &&
    data[2] == b'N' &&
    data[3] == b'G' &&
    data[4] == b'\r' &&
    data[5] == b'\n' &&
    data[6] == b'\x1a' &&
    data[7] == b'\n' {
    return Some(Png)
  }
  if data.length() >= 3 &&
    data[0] == b'\xff' &&
    data[1] == b'\xd8' &&
    data[2] == b'\xff' {
    return Some(Jpeg)
  }
  None
}

///|
/// What a decoder accepts, so that a small file cannot demand a huge
/// allocation.
pub struct DecodeLimits {
  priv max_pixels : Int32
}

///|
/// Limits allowing at most `max_pixels` pixels (width times height) per image.
pub fn DecodeLimits::new(max_pixels~ : Int32) -> DecodeLimits {
  { max_pixels, }
}

///|
/// Limits of 100 million pixels.
pub fn DecodeLimits::default() -> DecodeLimits {
  { max_pixels: 100_000_000, }
}

///|
/// The most pixels one image may have.
pub fn DecodeLimits::max_pixels(self : DecodeLimits) -> Int32 {
  self.max_pixels
}

///|
/// Refuse an image of `width` by `height` that these limits do not allow.
///
/// Raises `Malformed` for a side that is not positive and `LimitExceeded` for
/// too many pixels.
pub fn DecodeLimits::check(
  self : DecodeLimits,
  width : Int32,
  height : Int32,
) -> Unit raise DecodeError {
  if width <= 0 || height <= 0 {
    raise Malformed("non-positive dimensions")
  }
  if width.to_int64() * height.to_int64() > self.max_pixels.to_int64() {
    raise LimitExceeded(width, height)
  }
}
