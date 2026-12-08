///|
/// Why bytes could not be fetched.
#derive(Eq, Debug)
pub(all) suberror FetchError {
  /// There is nothing at the location; holds it.
  NotFound(String)
  /// The fetch failed for any other reason; the text says why.
  Failed(String)
}

///|
/// Something that can fetch the bytes at a location, such as over HTTP.
pub(open) trait Fetcher {
  /// The bytes at the given location, or `FetchError` if there are none.
  async fn fetch(Self, String) -> Bytes raise FetchError
}

///|
/// A persistent store of fetched bytes, keyed by location.
///
/// It holds the encoded file, not the decoded pixels, so a later run can skip
/// the network.
pub(open) trait DiskStore {
  /// The bytes stored under the key, or `None`.
  async fn read(Self, String) -> Bytes?
  /// Store the bytes under the key, replacing what was there.
  async fn write(Self, String, Bytes) -> Unit
  /// Delete what is stored under the key; absent is not an error.
  async fn remove(Self, String) -> Unit
}
