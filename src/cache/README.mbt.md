# connect0459/halcyon/cache

In-memory cache for processed images.

| Item | Purpose |
| :--- | :--- |
| `MemoryCache` | LRU cache bounded by total byte size, with an optional time to live measured from the moment of storing. |
| `Clock` | Abstraction over the current time in milliseconds, injected into the cache. |
| `SystemClock` | A `Clock` backed by the wall-clock time of the host, in milliseconds since the Unix epoch. It is not monotonic: if the host adjusts its clock backwards, entries stored earlier live longer than their time to live. Available on every backend. |
| `ManualClock` | A `Clock` that only moves when `advance` is called, for tests. |

An image larger than the whole cost limit is never stored.

## Example

```mbt check
///|
test "evicting the least recently used image and expiring the rest" {
  let clock = @cache.ManualClock::new(0L)
  let cache = @cache.MemoryCache::new(clock, 8, ttl_millis=1000L)
  let pixel = @image.PixelBuffer::new(1, 1, b"\xff\x00\x00\xff")
  let a = @image.ImageKey::of_source("a")
  let b = @image.ImageKey::of_source("b")
  let c = @image.ImageKey::of_source("c")
  cache.set(a, pixel)
  cache.set(b, pixel)
  ignore(cache.get(a))
  cache.set(c, pixel)
  assert_eq(cache.get(b), None)
  assert_eq(cache.get(a), Some(pixel))
  assert_eq(cache.total_cost(), 8)
  clock.advance(1000L)
  assert_eq(cache.get(a), None)
  assert_eq(cache.count(), 1)
}
```
