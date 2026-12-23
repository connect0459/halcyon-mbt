# connect0459/halcyon/source

Abstractions for where image bytes come from and where they are kept on disk, plus in-memory implementations.

| Item | Purpose |
| :--- | :--- |
| `Fetcher` | Asynchronously retrieves the bytes behind a URL, raising `FetchError` on failure. |
| `DiskStore` | Asynchronously reads, writes, and removes raw bytes by key. A store that cannot serve a key reports a miss. |
| `FetchError` | `NotFound(url)` or `Failed(reason)`. |
| `MemoryFetcher` | A `Fetcher` serving registered bytes; counts requests. |
| `MemoryDiskStore` | A `DiskStore` backed by a map. |

The traits use MoonBit's `async fn`, which compiles on every backend. Running asynchronous code needs a runtime; `moonbitlang/core/async` does not support `wasm-gc`, so asynchronous tests run on `js`, `wasm`, and `native` only.

HTTP and file system implementations live in `source/net` and `source/file`.
