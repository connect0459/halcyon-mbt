///|
async test "a memory fetcher returns the bytes registered for a url" {
  let fetcher = @source.MemoryFetcher::new()
  fetcher.add("https://example.com/a.png", b"abc")
  let data = @source.Fetcher::fetch(fetcher, "https://example.com/a.png")
  assert_eq(data, b"abc")
}

///|
async test "a memory fetcher reports a missing url as not found" {
  let fetcher = @source.MemoryFetcher::new()
  try @source.Fetcher::fetch(fetcher, "https://example.com/missing.png") catch {
    @source.FetchError::NotFound(url) =>
      assert_eq(url, "https://example.com/missing.png")
    e => fail("unexpected error: \{repr(e)}")
  } noraise {
    _ => fail("a missing url should not be fetched")
  }
}

///|
async test "a memory fetcher counts every fetch request" {
  let fetcher = @source.MemoryFetcher::new()
  fetcher.add("u", b"x")
  ignore(@source.Fetcher::fetch(fetcher, "u"))
  ignore(@source.Fetcher::fetch(fetcher, "u"))
  assert_eq(fetcher.request_count(), 2)
}

///|
async test "a memory disk store returns what was written" {
  let store = @source.MemoryDiskStore::new()
  assert_eq(@source.DiskStore::read(store, "k"), None)
  @source.DiskStore::write(store, "k", b"abc")
  assert_eq(@source.DiskStore::read(store, "k"), Some(b"abc"))
}

///|
async test "writing an existing key replaces its data" {
  let store = @source.MemoryDiskStore::new()
  @source.DiskStore::write(store, "k", b"old")
  @source.DiskStore::write(store, "k", b"new")
  assert_eq(@source.DiskStore::read(store, "k"), Some(b"new"))
}

///|
async test "a removed key can no longer be read" {
  let store = @source.MemoryDiskStore::new()
  @source.DiskStore::write(store, "k", b"abc")
  @source.DiskStore::remove(store, "k")
  assert_eq(@source.DiskStore::read(store, "k"), None)
}
