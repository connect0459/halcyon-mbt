# connect0459/halcyon/source/net

A `Fetcher` that retrieves images over HTTP(S) with `moonbitlang/core/async/http`.

| Item | Purpose |
| :--- | :--- |
| `HttpFetcher::new(max_redirects?)` | Fetches a URL with a `GET` request, following up to `max_redirects` redirects (default 5). |

| Response | Result |
| :--- | :--- |
| 2xx | The response body. |
| 301, 302, 303, 307, 308 | The redirect target is fetched. A missing `Location` header, or more redirects than `max_redirects`, is a `FetchError::Failed`. |
| 404 | `FetchError::NotFound(url)` |
| anything else, or a connection failure | `FetchError::Failed(reason)` |

Available on `native`, `wasm`, and `js`. The package is empty on `wasm-gc`. Tests start a local server and therefore run on `native` and `wasm` only.

## Example

```mbt check
///|
#cfg(any(target="native", target="wasm", target="js"))
async test "a URL that cannot be requested is reported as a failure" {
  let fetcher = @net.HttpFetcher::new(max_redirects=2)
  try @source.Fetcher::fetch(fetcher, "ftp://example.com/a.png") catch {
    @source.FetchError::Failed(_) => ()
    error => fail("unexpected error: \{repr(error)}")
  } noraise {
    _ => fail("only HTTP(S) URLs can be fetched")
  }
}
```
