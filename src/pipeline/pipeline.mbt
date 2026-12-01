///|
#derive(Debug)
pub suberror LoadError {
  Fetch(@source.FetchError)
  Decode(@decode.DecodeError)
  Process(@image.ImageError)
  UnsupportedFormat(@image.ImageFormat)
}

///|
pub struct ImagePipeline {
  priv fetcher : &@source.Fetcher
  priv disk : &@source.DiskStore
  priv memory : @cache.MemoryCache
  priv decoders : Array[&@decode.ImageDecoder]
}

///|
pub fn ImagePipeline::new(
  fetcher : &@source.Fetcher,
  disk : &@source.DiskStore,
  memory : @cache.MemoryCache,
  decoders : Array[&@decode.ImageDecoder],
) -> ImagePipeline {
  { fetcher, disk, memory, decoders, }
}

///|
pub async fn ImagePipeline::load(
  self : ImagePipeline,
  url : String,
  processor? : &@process.ImageProcessor,
) -> @image.PixelBuffer {
  let key = match processor {
    Some(p) => @image.ImageKey::new(url, p.identifier())
    None => @image.ImageKey::of_source(url)
  }
  if self.memory.get(key) is Some(cached) {
    return cached
  }
  let decoded = self.decode_raw(url)
  let result = match processor {
    Some(p) => p.process(decoded) catch { e => raise Process(e) }
    None => decoded
  }
  self.memory.set(key, result)
  result
}

///|
async fn ImagePipeline::decode_raw(
  self : ImagePipeline,
  url : String,
) -> @image.PixelBuffer {
  if self.disk.read(url) is Some(stored) {
    try self.decode_bytes(stored) catch {
      Decode(_) => self.disk.remove(url)
      e => raise e
    } noraise {
      decoded => return decoded
    }
  }
  let fetched = self.fetcher.fetch(url) catch { e => raise Fetch(e) }
  let decoded = self.decode_bytes(fetched)
  self.disk.write(url, fetched)
  decoded
}

///|
fn ImagePipeline::decode_bytes(
  self : ImagePipeline,
  data : Bytes,
) -> @image.PixelBuffer raise LoadError {
  let format = match @decode.detect_format(data) {
    Some(f) => f
    None => raise Decode(UnknownFormat)
  }
  for decoder in self.decoders {
    if decoder.format() == format {
      return decoder.decode(data) catch { e => raise Decode(e) }
    }
  }
  raise UnsupportedFormat(format)
}
