# connect0459/halcyon/source/net

A `Fetcher` that retrieves images over HTTP(S) with `moonbitlang/async/http`.

| Item | Purpose |
| :--- | :--- |
| `HttpFetcher::new()` | Fetches a URL with a `GET` request. |

| Response | Result |
| :--- | :--- |
| 2xx | The response body. |
| 404 | `FetchError::NotFound(url)` |
| anything else, or a connection failure | `FetchError::Failed(reason)` |

Redirects are not followed.

Available on `native`, `wasm`, and `js`. The package is empty on `wasm-gc`. Tests start a local server and therefore run on `native` and `wasm` only.
