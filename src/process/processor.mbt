///|
/// A step that turns one pixel buffer into another, such as a resize or a crop.
///
/// `identifier` must tell apart any two processors that could give different
/// output, because `ImagePipeline` caches results under it.
pub(open) trait ImageProcessor {
  /// A stable name for this processor and its parameters.
  fn identifier(Self) -> String
  /// Apply the step, leaving the source untouched.
  fn process(Self, @image.PixelBuffer) -> @image.PixelBuffer raise @image.ImageError
}

///|
/// The cache key for `source` after `processor` has run.
pub fn[P : ImageProcessor] key_for(
  source : String,
  processor : P,
) -> @image.ImageKey {
  @image.ImageKey::new(source, processor.identifier())
}
