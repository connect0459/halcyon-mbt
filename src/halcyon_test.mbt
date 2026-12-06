///|
let red_pixel_png : Bytes = b"\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\x0d\x49\x44\x41\x54\x78\x9c\x63\xf8\xcf\xc0\xf0\x1f\x00\x05\x00\x01\xff\x89\x99\x3d\x1d\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82"

///|
async test "an image is loaded and processed using only the facade package" {
  let fetcher = @halcyon.MemoryFetcher::new()
  fetcher.add("https://example.com/red.png", red_pixel_png)
  let memory = @halcyon.MemoryCache::new(@halcyon.ManualClock::new(0L), 1024)
  let pipeline = @halcyon.ImagePipeline::new(
    fetcher,
    @halcyon.MemoryDiskStore::new(),
    memory,
    [@halcyon.PngDecoder::new(), @halcyon.JpegDecoder::new()],
  )
  let image = pipeline.load(
    "https://example.com/red.png",
    processor=@halcyon.Resize::new(2, 2),
  )
  assert_eq(image.width(), 2)
  assert_eq(image.pixel(1, 1), Some(@halcyon.Rgba::new(255, 0, 0, 255)))
}

///|
test "image format detection is available from the facade package" {
  assert_eq(
    @halcyon.detect_format(red_pixel_png),
    Some(@halcyon.ImageFormat::Png),
  )
}

///|
test "processor identity contributes to the cache key through the facade" {
  let key = @halcyon.key_for("u", @halcyon.Resize::new(2, 2))
  assert_eq(key.source(), "u")
}

///|
test "the facade exposes every error type" {
  let load_error : @halcyon.LoadError? = None
  assert_true(load_error is None)
  let _ : Array[Error] = [
    @halcyon.FetchError::NotFound("u"),
    @halcyon.DecodeError::Truncated,
    @halcyon.ImageError::InvalidDimensions(0, 0),
  ]
}

///|
test "the system clock is available from the facade package" {
  let clock = @halcyon.SystemClock::new()
  assert_true(@halcyon.Clock::now_millis(clock) > 0L)
}
