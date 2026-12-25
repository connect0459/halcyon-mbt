# connect0459/halcyon/source/file

A `DiskStore` that keeps raw image bytes as files in a directory.

| Item | Purpose |
| :--- | :--- |
| `FileDiskStore::new(directory)` | Stores each key as one file under `directory`, creating the directory on first write. |

- Keys are percent-encoded into file names. A name longer than 200 bytes is shortened and suffixed with a 64-bit FNV-1a digest of the full key.
- Writes go to a temporary file that is renamed into place, so a reader never sees a partial file.
- Removing a missing key is a no-op.

Available on `native` and `wasm`, the targets supported by `moonbitlang/core/async/fs`. The package is empty on `js` and `wasm-gc`.

## Example

```mbt check
///|
#cfg(any(target="native", target="wasm"))
async test "keeping bytes in a directory" {
  let directory = @fs.tmpdir(prefix="halcyon-readme")
  defer @fs.remove(directory, recursive=true, allow_missing=true)
  let store = @file.FileDiskStore::new(directory)
  let key = "https://example.com/a.png"
  @source.DiskStore::write(store, key, b"abc")
  assert_eq(@source.DiskStore::read(store, key), Some(b"abc"))
  @source.DiskStore::remove(store, key)
  assert_eq(@source.DiskStore::read(store, key), None)
}
```
