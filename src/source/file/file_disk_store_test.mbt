///|
async fn with_directory(body : async (String) -> Unit) -> Unit {
  let dir = @fs.tmpdir(prefix="halcyon-file-store")
  defer @fs.remove(dir, recursive=true, allow_missing=true)
  body(dir)
}

///|
async test "a key that was never written reads as a miss" {
  with_directory(async fn(dir) {
    let store = @file.FileDiskStore::new(dir)
    assert_eq(@source.DiskStore::read(store, "k"), None)
  })
}

///|
async test "written data can be read back" {
  with_directory(async fn(dir) {
    let store = @file.FileDiskStore::new(dir)
    @source.DiskStore::write(store, "k", b"abc")
    assert_eq(@source.DiskStore::read(store, "k"), Some(b"abc"))
  })
}

///|
async test "written data is visible to another store on the same directory" {
  with_directory(async fn(dir) {
    @source.DiskStore::write(@file.FileDiskStore::new(dir), "k", b"abc")
    let other = @file.FileDiskStore::new(dir)
    assert_eq(@source.DiskStore::read(other, "k"), Some(b"abc"))
  })
}

///|
async test "writing an existing key replaces its data" {
  with_directory(async fn(dir) {
    let store = @file.FileDiskStore::new(dir)
    @source.DiskStore::write(store, "k", b"old data")
    @source.DiskStore::write(store, "k", b"new")
    assert_eq(@source.DiskStore::read(store, "k"), Some(b"new"))
  })
}

///|
async test "a removed key reads as a miss and removing a missing key is harmless" {
  with_directory(async fn(dir) {
    let store = @file.FileDiskStore::new(dir)
    @source.DiskStore::write(store, "k", b"abc")
    @source.DiskStore::remove(store, "k")
    @source.DiskStore::remove(store, "k")
    assert_eq(@source.DiskStore::read(store, "k"), None)
  })
}

///|
async test "urls that differ only in punctuation are stored separately" {
  with_directory(async fn(dir) {
    let store = @file.FileDiskStore::new(dir)
    @source.DiskStore::write(store, "https://a/b", b"1")
    @source.DiskStore::write(store, "https://a_b", b"2")
    @source.DiskStore::write(store, "https://a%2Fb", b"3")
    assert_eq(@source.DiskStore::read(store, "https://a/b"), Some(b"1"))
    assert_eq(@source.DiskStore::read(store, "https://a_b"), Some(b"2"))
    assert_eq(@source.DiskStore::read(store, "https://a%2Fb"), Some(b"3"))
  })
}

///|
async test "very long keys that share a prefix are stored separately" {
  with_directory(async fn(dir) {
    let store = @file.FileDiskStore::new(dir)
    let prefix = "https://example.com/" + "x".repeat(400)
    @source.DiskStore::write(store, prefix + "1", b"1")
    @source.DiskStore::write(store, prefix + "2", b"2")
    assert_eq(@source.DiskStore::read(store, prefix + "1"), Some(b"1"))
    assert_eq(@source.DiskStore::read(store, prefix + "2"), Some(b"2"))
  })
}

///|
async test "non-ascii keys are supported" {
  with_directory(async fn(dir) {
    let store = @file.FileDiskStore::new(dir)
    @source.DiskStore::write(store, "https://例.jp/画像.png", b"z")
    assert_eq(
      @source.DiskStore::read(store, "https://例.jp/画像.png"),
      Some(b"z"),
    )
  })
}
