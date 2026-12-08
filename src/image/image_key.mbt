///|
/// What identifies a cached image: where it came from and how it was processed.
///
/// The same source run through two processors is two keys, so a cache never
/// hands back a resize where a crop was asked for.
#derive(Eq, Hash, Debug)
pub struct ImageKey {
  priv source : String
  priv processor_id : String
}

///|
/// The key for `source` after the processor named `processor_id` has run.
pub fn ImageKey::new(source : String, processor_id : String) -> ImageKey {
  { source, processor_id, }
}

///|
/// The key for `source` as decoded, with no processing.
pub fn ImageKey::of_source(source : String) -> ImageKey {
  { source, processor_id: "", }
}

///|
/// Where the image came from, such as a URL.
pub fn ImageKey::source(self : ImageKey) -> String {
  self.source
}

///|
/// The identifier of the processor applied; empty when none was.
pub fn ImageKey::processor_id(self : ImageKey) -> String {
  self.processor_id
}

///|
/// The source, followed by `#` and the processor identifier when there is one.
pub impl Show for ImageKey with fn output(self, logger) {
  logger.write_string(self.source)
  if self.processor_id != "" {
    logger.write_string("#")
    logger.write_string(self.processor_id)
  }
}
