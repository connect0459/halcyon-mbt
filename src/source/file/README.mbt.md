# connect0459/halcyon/source/file

A `DiskStore` that keeps raw image bytes as files in a directory.

| Item | Purpose |
| :--- | :--- |
| `FileDiskStore::new(directory)` | Stores each key as one file under `directory`, creating the directory on first write. |

- Keys are percent-encoded into file names. A name longer than 200 bytes is shortened and suffixed with a 64-bit FNV-1a digest of the full key.
- Writes go to a temporary file that is renamed into place, so a reader never sees a partial file.
- Removing a missing key is a no-op.

Available on `native` and `wasm`, the targets supported by `moonbitlang/core/async/fs`. The package is empty on `js` and `wasm-gc`.
