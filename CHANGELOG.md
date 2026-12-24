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

## [0.2.0] - 2026-12-24

### Changed

#### Async runtime (`connect0459/halcyon/source/net`, `connect0459/halcyon/source/file`, `connect0459/halcyon/pipeline`)

- **breaking**: when a file operation fails, `FileDiskStore` raises, and `ImagePipeline::load` passes through, `OsError(kind, raw_code~, context~)` from `moonbitlang/core/async/os_error` in place of `OSError(code, context~)` from `moonbitlang/async/os_error`; callers that match on the old error must match on the new one (#13)
- **toolchain**: the module uses `moonbitlang/core/async` in place of `moonbitlang/async` 0.22.11 and has no external dependencies; signatures are unchanged, but the toolchain must ship `async` in its core library (#13)
- **note**: an application that stays on `moonbitlang/async` can still call `HttpFetcher` and `FileDiskStore` on `native` and `wasm`; only code that matches on the file error type has to change

### Miscellaneous

- **docs**: add docstrings to the public API, restructure `ARCHITECTURE.md` to the architecture.md template, and update the agent instructions and the todo document (#5, #6, #7, #8)
- **refactor**: declare the types that hide all their fields as abstract types, which clears a warning that the current toolchain reports when the module is built directly and that fails `moon check --deny-warn`; they expose the type name only, as before (#11)
- **ci**: bump `softprops/action-gh-release` from 3.0.4 to 3.0.5 and `hustcer/setup-moonbit` from 1.26 to 1.27, and fail the CI gate on any result other than success or skipped (#9, #10, #12)
- **note**: the sources are written for the current toolchain (`moon` 0.1.20261218), which CI installs as `latest`; older toolchains are not covered and may fail to build them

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

---

[Unreleased]: <https://github.com/connect0459/halcyon-mbt/compare/v0.2.0...HEAD>
[0.2.0]: <https://github.com/connect0459/halcyon-mbt/compare/v0.1.0...v0.2.0>
[0.1.0]: <https://github.com/connect0459/halcyon-mbt/releases/tag/v0.1.0>
