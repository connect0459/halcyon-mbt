# halcyon-mbt

[![CI](https://github.com/connect0459/halcyon-mbt/actions/workflows/ci.yml/badge.svg)](https://github.com/connect0459/halcyon-mbt/actions/workflows/ci.yml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](https://github.com/connect0459/halcyon-mbt/blob/main/LICENSE)
[![docs](https://img.shields.io/badge/docs-mooncakes.io-green)](https://mooncakes.io/docs/connect0459/halcyon)

An image loading, decoding, processing, and caching library for [MoonBit](https://moonbitlang.com).

PNG and JPEG (baseline and progressive) are decoded in pure MoonBit, with no codec dependency. A loading pipeline separates fetching, caching, decoding, and processing behind abstract types.

## Packages

| Package | Description |
| :--- | :--- |
| `connect0459/halcyon` | Re-exports the pure, all-backend API of the packages below |
| `connect0459/halcyon/image` | `PixelBuffer`, `Rgba`, `ImageFormat`, `ImageKey`, `ImageError` |
| `connect0459/halcyon/decode` | `ImageDecoder` trait, `detect_format`, `DecodeError`, `DecodeLimits` |
| `connect0459/halcyon/decode/png` | `PngDecoder` |
| `connect0459/halcyon/decode/jpeg` | `JpegDecoder` (baseline and progressive) |
| `connect0459/halcyon/process` | `ImageProcessor` trait, `Resize`, `Crop`, `Compose`, `key_for` |
| `connect0459/halcyon/cache` | `MemoryCache` (LRU with cost and TTL), `Clock`, `SystemClock`, `ManualClock` |
| `connect0459/halcyon/source` | `Fetcher` and `DiskStore` traits with in-memory implementations |
| `connect0459/halcyon/source/net` | `HttpFetcher` (`native`, `wasm`, `js`) |
| `connect0459/halcyon/source/file` | `FileDiskStore` (`native`, `wasm`) |
| `connect0459/halcyon/pipeline` | `ImagePipeline`: memory cache, disk store, fetcher, decoder, processor |

## Installation

```sh
moon add connect0459/halcyon
```

Then declare the packages you need in your `moon.pkg`:

```mbt nocheck
///|
import {
  "connect0459/halcyon", // pure API: types, decoders, processors, caches, pipeline
  "connect0459/halcyon/source/net", // HttpFetcher
  "connect0459/halcyon/source/file", // FileDiskStore
}
```

## Usage

Build a pipeline from a fetcher, a disk store, a memory cache, and decoders, then load an image by URL:

```mbt nocheck
///|
async fn load_thumbnail() -> @halcyon.PixelBuffer {
  let pipeline = @halcyon.ImagePipeline::new(
    @net.HttpFetcher::new(),
    @file.FileDiskStore::new("/tmp/halcyon"),
    @halcyon.MemoryCache::new(
      @halcyon.SystemClock::new(),
      32 * 1024 * 1024,
      ttl_millis=60_000L,
    ),
    [@halcyon.PngDecoder::new(), @halcyon.JpegDecoder::new()],
  )
  pipeline.load(
    "https://example.com/photo.jpg",
    processor=@halcyon.Resize::new(128, 128),
  )
}
```

Raw bytes on disk are shared by every processor; the memory cache keeps one entry per URL and processor identifier. Cached images expire after `ttl_millis`, measured with the given `Clock`.

`MemoryFetcher` and `MemoryDiskStore` run the same pipeline without network or file access:

```mbt check
///|
let readme_png : Bytes = b"\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\x0d\x49\x44\x41\x54\x78\x9c\x63\xf8\xcf\xc0\xf0\x1f\x00\x05\x00\x01\xff\x89\x99\x3d\x1d\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82"

///|
async test "loading a resized image from memory" {
  let url = "https://example.com/red.png"
  let fetcher = @halcyon.MemoryFetcher::new()
  fetcher.add(url, readme_png)
  let pipeline = @halcyon.ImagePipeline::new(
    fetcher,
    @halcyon.MemoryDiskStore::new(),
    @halcyon.MemoryCache::new(@halcyon.ManualClock::new(0L), 1024),
    [@halcyon.PngDecoder::new()],
  )
  let image = pipeline.load(url, processor=@halcyon.Resize::new(2, 2))
  assert_eq(image.width(), 2)
  assert_eq(image.height(), 2)
}
```

## Compatibility

- The pure API is tested on the `js`, `wasm`, `wasm-gc`, and `native` backends.
- While the major version is `0`, a minor release may contain breaking changes to the public API.
- Backend support for `HttpFetcher` and `FileDiskStore` follows `moonbitlang/core/async`; see [docs/todo.md](https://github.com/connect0459/halcyon-mbt/blob/main/docs/todo.md).

## Documentation

Each public package has a `README.mbt.md` with an overview of its key types and usage. Start with `pipeline` for the main entry point.

- [ARCHITECTURE.md](https://github.com/connect0459/halcyon-mbt/blob/main/docs/ARCHITECTURE.md): Architecture overview

## Contributing

See [CONTRIBUTING.md](https://github.com/connect0459/halcyon-mbt/blob/main/CONTRIBUTING.md).

## License

[Apache-2.0](https://github.com/connect0459/halcyon-mbt/blob/main/LICENSE)
