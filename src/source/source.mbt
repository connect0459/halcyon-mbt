///|
#derive(Eq, Debug)
pub(all) suberror FetchError {
  NotFound(String)
  Failed(String)
}

///|
pub(open) trait Fetcher {
  async fn fetch(Self, String) -> Bytes raise FetchError
}

///|
pub(open) trait DiskStore {
  async fn read(Self, String) -> Bytes?
  async fn write(Self, String, Bytes) -> Unit
  async fn remove(Self, String) -> Unit
}
