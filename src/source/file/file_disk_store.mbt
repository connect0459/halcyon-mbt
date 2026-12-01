///|
pub struct FileDiskStore {
  priv directory : String
}

///|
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
pub impl @source.DiskStore for FileDiskStore with fn read(self, key) {
  let path = self.path(key)
  if @fs.exists(path) {
    Some(@fs.read_file(path).binary())
  } else {
    None
  }
}

///|
pub impl @source.DiskStore for FileDiskStore with fn write(self, key, data) {
  @fs.mkdir(self.directory, recursive=true, allow_exist=true)
  let path = self.path(key)
  let staging = path + ".part"
  @fs.write_file(staging, data)
  @fs.rename(staging, path, replace=true)
}

///|
pub impl @source.DiskStore for FileDiskStore with fn remove(self, key) {
  @fs.remove(self.path(key), allow_missing=true)
}
