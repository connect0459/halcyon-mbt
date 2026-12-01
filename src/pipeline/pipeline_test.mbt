///|
let red_pixel_png : Bytes = b"\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\x0d\x49\x44\x41\x54\x78\x9c\x63\xf8\xcf\xc0\xf0\x1f\x00\x05\x00\x01\xff\x89\x99\x3d\x1d\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82"

///|
let url : String = "https://example.com/red.png"

///|
struct Fixture {
  fetcher : @source.MemoryFetcher
  disk : @source.MemoryDiskStore
  memory : @cache.MemoryCache
  pipeline : @pipeline.ImagePipeline
}

///|
fn Fixture::new() -> Fixture {
  let fetcher = @source.MemoryFetcher::new()
  fetcher.add(url, red_pixel_png)
  let disk = @source.MemoryDiskStore::new()
  let memory = @cache.MemoryCache::new(@cache.ManualClock::new(0L), 1024)
  let pipeline = @pipeline.ImagePipeline::new(fetcher, disk, memory, [
    @png.PngDecoder::new(),
  ])
  { fetcher, disk, memory, pipeline, }
}

///|
fn red() -> @image.PixelBuffer raise {
  @image.PixelBuffer::new(1, 1, b"\xff\x00\x00\xff")
}

///|
async test "loading a url fetches and decodes the image" {
  let f = Fixture::new()
  let image = f.pipeline.load(url)
  assert_eq(image, red())
}

///|
async test "a repeated load is served from the memory cache without fetching" {
  let f = Fixture::new()
  ignore(f.pipeline.load(url))
  ignore(f.pipeline.load(url))
  assert_eq(f.fetcher.request_count(), 1)
}

///|
async test "fetched data is written to the disk store" {
  let f = Fixture::new()
  ignore(f.pipeline.load(url))
  assert_eq(@source.DiskStore::read(f.disk, url), Some(red_pixel_png))
}

///|
async test "data already on disk is used without fetching" {
  let f = Fixture::new()
  @source.DiskStore::write(f.disk, url, red_pixel_png)
  let image = f.pipeline.load(url)
  assert_eq(image, red())
  assert_eq(f.fetcher.request_count(), 0)
}

///|
async test "corrupted data on disk is discarded and fetched again" {
  let f = Fixture::new()
  @source.DiskStore::write(f.disk, url, b"not an image")
  let image = f.pipeline.load(url)
  assert_eq(image, red())
  assert_eq(f.fetcher.request_count(), 1)
  assert_eq(@source.DiskStore::read(f.disk, url), Some(red_pixel_png))
}

///|
async test "a processor is applied to the decoded image" {
  let f = Fixture::new()
  let image = f.pipeline.load(url, processor=@process.Resize::new(2, 2))
  assert_eq((image.width(), image.height()), (2, 2))
}

///|
async test "processed and unprocessed results are cached separately and share the raw data" {
  let f = Fixture::new()
  let resize = @process.Resize::new(2, 2)
  let plain = f.pipeline.load(url)
  let resized = f.pipeline.load(url, processor=resize)
  assert_eq(plain.width(), 1)
  assert_eq(resized.width(), 2)
  assert_eq(f.fetcher.request_count(), 1)
  assert_eq(f.memory.count(), 2)
}

///|
async test "a fetch failure is reported as a load error" {
  let f = Fixture::new()
  try f.pipeline.load("https://example.com/missing.png") catch {
    @pipeline.LoadError::Fetch(@source.FetchError::NotFound(missing)) =>
      assert_eq(missing, "https://example.com/missing.png")
    e => fail("unexpected error: \{repr(e)}")
  } noraise {
    _ => fail("a missing url should not load")
  }
}

///|
async test "data of an unknown format is reported as a decode error" {
  let f = Fixture::new()
  f.fetcher.add("junk", b"not an image")
  try f.pipeline.load("junk") catch {
    @pipeline.LoadError::Decode(@decode.DecodeError::UnknownFormat) => ()
    e => fail("unexpected error: \{repr(e)}")
  } noraise {
    _ => fail("junk should not load")
  }
}

///|
async test "a format without a registered decoder is reported as unsupported" {
  let f = Fixture::new()
  f.fetcher.add("jpeg", b"\xff\xd8\xff\xe0")
  try f.pipeline.load("jpeg") catch {
    @pipeline.LoadError::UnsupportedFormat(@image.ImageFormat::Jpeg) => ()
    e => fail("unexpected error: \{repr(e)}")
  } noraise {
    _ => fail("an unregistered format should not load")
  }
}

///|
async test "a processor failure is reported as a load error" {
  let f = Fixture::new()
  try f.pipeline.load(url, processor=@process.Crop::new(0, 0, 5, 5)) catch {
    @pipeline.LoadError::Process(_) => ()
    e => fail("unexpected error: \{repr(e)}")
  } noraise {
    _ => fail("an out of bounds crop should not load")
  }
}
