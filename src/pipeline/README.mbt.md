# connect0459/halcyon/pipeline

Loads an image from a URL through a memory cache, a disk store, a fetcher, a decoder, and an optional processor.

| Item | Purpose |
| :--- | :--- |
| `ImagePipeline::new(fetcher, disk, memory, decoders)` | Builds a pipeline from abstractions only. |
| `ImagePipeline::load(url, processor?)` | Returns the decoded, processed image. |
| `LoadError` | `Fetch`, `Decode`, `Process`, or `UnsupportedFormat`. |

## Order of work

1. The memory cache is consulted under a key made of the URL and the processor identifier.
2. On a miss, raw bytes are read from the disk store. Bytes that no longer decode are removed.
3. If the disk store has nothing usable, the fetcher retrieves the bytes, which are written to disk once they decode.
4. The decoder registered for the detected format decodes the bytes.
5. The processor is applied and the result is stored in the memory cache.

Raw data on disk is shared by every processor; only the memory cache distinguishes processed variants.

## Example

```mbt check
///|
let readme_png : Bytes = b"\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\x0d\x49\x44\x41\x54\x78\x9c\x63\xf8\xcf\xc0\xf0\x1f\x00\x05\x00\x01\xff\x89\x99\x3d\x1d\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82"

///|
async test "loading, processing, and reusing a cached image" {
  let url = "https://example.com/red.png"
  let fetcher = @source.MemoryFetcher::new()
  fetcher.add(url, readme_png)
  let pipeline = @pipeline.ImagePipeline::new(
    fetcher,
    @source.MemoryDiskStore::new(),
    @cache.MemoryCache::new(@cache.ManualClock::new(0L), 1024),
    [@png.PngDecoder::new()],
  )
  let resize = @process.Resize::new(2, 2)
  let image = pipeline.load(url, processor=resize)
  assert_eq(image.width(), 2)
  assert_eq(image.height(), 2)
  assert_eq(pipeline.load(url, processor=resize), image)
  assert_eq(pipeline.load(url).width(), 1)
  assert_eq(fetcher.request_count(), 1)
}
```
