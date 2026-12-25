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

## Example

```mbt check
///|
async test "serving and storing bytes in memory" {
  let fetcher = @source.MemoryFetcher::new()
  fetcher.add("https://example.com/a.png", b"abc")
  let store = @source.MemoryDiskStore::new()
  let data = @source.Fetcher::fetch(fetcher, "https://example.com/a.png")
  @source.DiskStore::write(store, "a", data)
  assert_eq(@source.DiskStore::read(store, "a"), Some(b"abc"))
  try @source.Fetcher::fetch(fetcher, "https://example.com/b.png") catch {
    error =>
      assert_eq(
        error,
        @source.FetchError::NotFound("https://example.com/b.png"),
      )
  } noraise {
    _ => fail("nothing is registered for this url")
  }
  assert_eq(fetcher.request_count(), 2)
}
```
