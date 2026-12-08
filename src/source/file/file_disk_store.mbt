///|
/// A disk store that keeps one file per key in a directory.
///
/// A key is written into a file name with every byte outside `[A-Za-z0-9._-]`
/// percent-encoded, and a long name is cut short and given a hash of the whole
/// key, so a location such as a URL maps to a name the file system accepts.
///
/// Keys are not checked beyond that: `.` and `..` name directories, and a key
/// ending in `.part` can collide with the temporary file of another key.
pub struct FileDiskStore {
  priv directory : String
}

///|
/// A store under `directory`, which is created on the first write.
pub fn FileDiskStore::new(directory : String) -> FileDiskStore {
  { directory, }
}

///|
const MAX_NAME_LENGTH : Int32 = 200

///|
fn fnv1a64(data : Bytes) -> UInt64 {
  let mut hash = 14695981039346656037UL
  for byte in data {
    hash = (hash ^ byte.to_uint64()) * 1099511628211UL
  }
  hash
}

///|
fn is_plain(byte : Byte) -> Bool {
  (byte >= b'a' && byte <= b'z') ||
  (byte >= b'A' && byte <= b'Z') ||
  (byte >= b'0' && byte <= b'9') ||
  byte == b'-' ||
  byte == b'_' ||
  byte == b'.'
}

///|
fn encode_name(key : String) -> String {
  let bytes = @utf8.encode(key)
  let sb = StringBuilder()
  for byte in bytes {
    if is_plain(byte) {
      sb.write_char(byte.to_int().unsafe_to_char())
    } else {
      sb.write_string("%")
      sb.write_string(byte.to_int().to_string(radix=16).pad_start(2, '0'))
    }
  }
  let name = sb.to_string()
  if name.length() <= MAX_NAME_LENGTH {
    return name
  }
  let digest = fnv1a64(bytes).to_string(radix=16).pad_start(16, '0')
  name[:MAX_NAME_LENGTH - 17].to_owned() + "~" + digest
}

///|
fn FileDiskStore::path(self : FileDiskStore, key : String) -> String {
  self.directory + "/" + encode_name(key)
}

///|
/// The file's bytes, or `None` if there is no file for the key.
pub impl @source.DiskStore for FileDiskStore with fn read(self, key) {
  let path = self.path(key)
  if @fs.exists(path) {
    Some(@fs.read_file(path).binary())
  } else {
    None
  }
}

///|
/// Write the file through a temporary name and rename it into place, so a
/// reader never sees a half-written file.
pub impl @source.DiskStore for FileDiskStore with fn write(self, key, data) {
  @fs.mkdir(self.directory, recursive=true, allow_exist=true)
  let path = self.path(key)
  let staging = path + ".part"
  @fs.write_file(staging, data)
  @fs.rename(staging, path, replace=true)
}

///|
/// Delete the file, if there is one.
pub impl @source.DiskStore for FileDiskStore with fn remove(self, key) {
  @fs.remove(self.path(key), allow_missing=true)
}
