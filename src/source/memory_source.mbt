///|
/// A fetcher that serves bytes registered in memory, and counts its requests.
/// Meant for tests.
pub struct MemoryFetcher {
  priv entries : Map[String, Bytes]
  priv mut requests : Int32
}

///|
/// A fetcher with nothing registered.
pub fn MemoryFetcher::new() -> MemoryFetcher {
  { entries: {}, requests: 0, }
}

///|
/// Serve `data` for `url`, replacing any earlier registration.
pub fn MemoryFetcher::add(
  self : MemoryFetcher,
  url : String,
  data : Bytes,
) -> Unit {
  self.entries[url] = data
}

///|
/// How many fetches have been made, whether or not they found anything.
pub fn MemoryFetcher::request_count(self : MemoryFetcher) -> Int32 {
  self.requests
}

///|
/// The bytes registered for the URL, or `NotFound`.
pub impl Fetcher for MemoryFetcher with fn fetch(self, url) {
  self.requests += 1
  match self.entries.get(url) {
    Some(data) => data
    None => raise NotFound(url)
  }
}

///|
/// A disk store kept in memory, lost when the program ends. Meant for tests.
pub struct MemoryDiskStore {
  priv entries : Map[String, Bytes]
}

///|
/// An empty store.
pub fn MemoryDiskStore::new() -> MemoryDiskStore {
  { entries: {}, }
}

///|
pub impl DiskStore for MemoryDiskStore with fn read(self, key) {
  self.entries.get(key)
}

///|
pub impl DiskStore for MemoryDiskStore with fn write(self, key, data) {
  self.entries[key] = data
}

///|
pub impl DiskStore for MemoryDiskStore with fn remove(self, key) {
  self.entries.remove(key)
}
