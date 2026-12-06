# connect0459/halcyon/cache

In-memory cache for processed images.

| Item | Purpose |
| :--- | :--- |
| `MemoryCache` | LRU cache bounded by total byte size, with an optional time to live measured from the moment of storing. |
| `Clock` | Abstraction over the current time in milliseconds, injected into the cache. |
| `SystemClock` | A `Clock` backed by the wall-clock time of the host, in milliseconds since the Unix epoch. It is not monotonic: if the host adjusts its clock backwards, entries stored earlier live longer than their time to live. Available on every backend. |
| `ManualClock` | A `Clock` that only moves when `advance` is called, for tests. |

An image larger than the whole cost limit is never stored.
