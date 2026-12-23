# Architecture Overview

halcyon is an image loading library for MoonBit in the spirit of Kingfisher, built from small packages. Display is out of scope. PNG and JPEG decoders are implemented in this repository with no codec dependency.

## 1. Project Structure

```text
halcyon-mbt/
├── src/
│   ├── image/      # PixelBuffer, ImageFormat, ImageKey, geometry value objects
│   ├── decode/     # ImageDecoder trait, DecodeError, format detection
│   │   ├── png/    # PNG decoder
│   │   └── jpeg/   # JPEG decoder
│   ├── process/    # ImageProcessor trait, Resize / Crop / Compose
│   ├── cache/      # MemoryCache (LRU, cost, TTL), injected Clock
│   ├── source/     # Fetcher / DiskStore traits, in-memory implementations
│   │   ├── net/    # HttpFetcher
│   │   └── file/   # FileDiskStore
│   ├── pipeline/   # ImageKey → memory → Fetcher → disk → decode → process
│   ├── internal/inflate/  # DEFLATE / zlib decompression, hidden from consumers
│   └── halcyon.mbt        # Facade: public re-exports
├── testdata/       # Fixed fixtures (png, jpeg) with recorded provenance
├── tools/          # Fixture generators and C reference decoders
├── docs/           # ARCHITECTURE.md, todo.md
└── justfile        # Developer commands
```

## 2. High-Level System Diagram

### Package graph

```text
connect0459/halcyon/internal/inflate   no deps         [internal]  DEFLATE / zlib decompression
connect0459/halcyon/image              no deps                     PixelBuffer, ImageFormat, ImageKey, geometry value objects
        │
        ├── connect0459/halcyon/decode          deps: @image            ImageDecoder trait, DecodeError, format detection
        │         │
        │         ├── connect0459/halcyon/decode/png   deps: @decode, @inflate
        │         └── connect0459/halcyon/decode/jpeg  deps: @decode
        │
        ├── connect0459/halcyon/process         deps: @image            ImageProcessor trait, Resize / Crop / Compose
        ├── connect0459/halcyon/cache           deps: @image            MemoryCache (LRU, cost, TTL), injected Clock
        └── connect0459/halcyon/source          deps: @image            Fetcher / DiskStore traits, in-memory implementations
                  │
                  ├── connect0459/halcyon/source/net    deps: @source   HttpFetcher       [native, wasm, js]
                  └── connect0459/halcyon/source/file   deps: @source   FileDiskStore     [native, wasm]

connect0459/halcyon/pipeline           deps: all of the above          ImageKey → memory → Fetcher → disk → decode → process
connect0459/halcyon                    facade                          public re-exports
```

`internal/inflate` is hidden from consumers through MoonBit's `internal` package convention.

## 3. Core Components

### 3.1. Frontend

Not applicable. halcyon is a library with no user interface.

### 3.2. Library Packages

Each package's role is listed in the package graph in section 2. Cross-cutting design rules follow.

#### 3.2.1. Layer boundaries

- `source` defines `Fetcher` and `DiskStore` as `async fn` traits, with in-memory implementations only. HTTP and file system implementations are separate packages (`source/net`, `source/file`) whose files are restricted to the targets the underlying library supports, so the core stays pure and compiles on all four backends. `moonbitlang/core/async` does not support `wasm-gc`, so asynchronous tests run on `js`, `wasm`, and `native`.
- `pipeline` depends on abstractions, never on a concrete decoder or store.
- Time is injected through a `Clock` abstraction so cache expiry is testable without sleeping.

#### 3.2.2. Design lineage

| Concern | Borrowed from | Form here |
| :--- | :--- | :--- |
| Pipeline decomposition | Coil | Each stage declines work it does not own and delegates to the next |
| Two-layer cache | Nuke | Memory holds processed images; disk holds raw data with LRU eviction |
| Cache identity | Nuke | A processor exposes an `identifier` that is part of the cache key |
| Decoder abstraction | Rust `image` | `ImageDecoder` trait per format, opt-in resource limits |

## 4. Data Stores

- **Memory cache**: `MemoryCache` in `src/cache` holds processed images with LRU eviction, cost and TTL. Time comes from an injected `Clock`.
- **Disk store**: the `DiskStore` trait in `src/source` holds raw data with LRU eviction. `FileDiskStore` (`src/source/file`) is the file system implementation for `native` and `wasm`. There is no file system implementation on `js` yet.

## 5. External Integrations / APIs

- **HTTP servers**: `HttpFetcher` (`src/source/net`) fetches image data on `native`, `wasm` and `js`.
- **`moonbitlang/core/async`**: the asynchronous runtime behind the `Fetcher` and `DiskStore` traits. It does not support `wasm-gc`.
- **Reference decoders (test time only)**: libpng and libjpeg-turbo produce the fixtures under `testdata/` through scripts in `tools/`. The test suite never depends on them or on another MoonBit codec at run time.

## 6. Deployment & Infrastructure

- **Distribution**: published to mooncakes as `connect0459/halcyon` by `.github/workflows/publish.yml`, after verifying that the tag matches the module version and running `moon check` and `moon test` on all targets.
- **Targets**: `js`, `wasm`, `wasm-gc` and `native`.
- **CI/CD**: GitHub Actions (`.github/workflows/ci.yml`) checks formatting, runs `moon check --deny-warn --target all`, verifies that generated interfaces (`moon info`) are current and runs `moon test --target all`. `publish-dry-run.yml` rehearses the release.
- **Monitoring and logging**: not applicable.

## 7. Security Considerations

- **Untrusted input**: the decoders parse image bytes from the network or disk. `ImageDecoder` accepts opt-in resource limits.
- **Authentication, authorization and encryption**: not applicable to the library. Callers own credentials for the sources they fetch from.
- **Reporting**: see `SECURITY.md`.

## 8. Development & Testing Environment

- **Local setup**: `just setup` runs `moon update` and installs the pre-commit hooks. See `CONTRIBUTING.md`.
- **Testing**: expectations come from fixed fixtures under `testdata/`. Each fixture records its provenance. For JPEG, the reference is libjpeg-turbo with the `islow` DCT, fancy upsampling and no block smoothing, and the allowed per-channel difference is zero. `just test-target <target>` runs one target.
- **Coverage**: the goal is every reachable line (`just coverage`). Provably unreachable lines are documented.
- **Code quality**: `moon fmt --check`, `moon check --deny-warn` on every target, and a check that `moon info` leaves the generated interfaces unchanged. `just verify` covers formatting and every target; the interface check runs in CI only.

## 9. Future Considerations / Roadmap

Decisions, phases and the backlog live in `docs/todo.md`.

## 10. Project Identification

| Item | Detail |
| --- | --- |
| **Project name** | halcyon (module `connect0459/halcyon`) |
| **Repository** | <https://github.com/connect0459/halcyon-mbt> |
| **Language** | MoonBit |
| **Last updated** | 2026-12-07 |
| **Maintainer** | [connect0459](https://github.com/connect0459) |

## 11. Glossary / Acronyms

| Term | Description |
| --- | --- |
| **Fetcher** | The trait that obtains raw image data from a source such as HTTP |
| **DiskStore** | The trait that persists raw image data |
| **ImageKey** | The identity of an image in the caches: the source URL plus the processor `identifier`, so a processed variant has its own entry |
| **DEFLATE / zlib** | The compression used inside PNG, implemented in `internal/inflate` |
| **LRU** | Least recently used, the eviction policy of both caches |
| **TTL** | Time to live of a memory cache entry |
| **mooncakes** | The MoonBit package registry |
| **wasm-gc** | The WebAssembly GC backend of MoonBit |
