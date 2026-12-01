///|
pub struct MemoryFetcher {
  priv entries : Map[String, Bytes]
  priv mut requests : Int32
}

///|
pub fn MemoryFetcher::new() -> MemoryFetcher {
  { entries: {}, requests: 0, }
}

///|
pub fn MemoryFetcher::add(
  self : MemoryFetcher,
  url : String,
  data : Bytes,
) -> Unit {
  self.entries[url] = data
}

///|
pub fn MemoryFetcher::request_count(self : MemoryFetcher) -> Int32 {
  self.requests
}

///|
pub impl Fetcher for MemoryFetcher with fn fetch(self, url) {
  self.requests += 1
  match self.entries.get(url) {
    Some(data) => data
    None => raise NotFound(url)
  }
}

///|
pub struct MemoryDiskStore {
  priv entries : Map[String, Bytes]
}

///|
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
