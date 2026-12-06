# Changelog

<!--
When cutting a new release, update THREE places in this file:

1. Rename [Unreleased] to [X.Y.Z] with today's date (above), and add a fresh empty [Unreleased] section above it.
2. Update the reference links at the very bottom of this file:
    - Change [Unreleased] to compare the new tag against HEAD.
    - Add [X.Y.Z] comparing the new tag against the previous tag.
3. Push the release tag:

    ```console
    git tag vX.Y.Z && git push origin vX.Y.Z
    ```

   Pushing the tag triggers `.github/workflows/publish.yml`, which extracts this file's `[X.Y.Z]` section and creates the GitHub Release from it automatically. Do not run `gh release create` manually; it would create the Release with hand-pasted notes instead of the CHANGELOG-derived ones.
-->

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-06

### Added

- `image`, `process`, and `cache` packages: pixel buffers, image formats, identity-based cache keys, composable processors, and a memory cache with `SystemClock` and `ManualClock`
- `internal/inflate` and `decode/png`: a pure MoonBit DEFLATE decompressor and PNG decoder
- `decode/jpeg`: a pure MoonBit baseline and progressive JPEG decoder that matches libjpeg-turbo output exactly
- `decode`: the decoder trait, format detection, and decoding limits
- `source` and `pipeline`: `Fetcher` / `DiskStore` abstractions with in-memory implementations, and `ImagePipeline`
- `source/net`: `HttpFetcher` with redirect following (`native`, `wasm`, `js`)
- `source/file`: `FileDiskStore` (`native`, `wasm`)
- The root package re-exporting the pure, all-backend API

[Unreleased]: <https://github.com/connect0459/halcyon-mbt/compare/v0.1.0...HEAD>
[0.1.0]: <https://github.com/connect0459/halcyon-mbt/releases/tag/v0.1.0>
