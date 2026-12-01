///|
test "an absolute location replaces the base URL" {
  assert_eq(
    resolve_location("http://a.test/x/y", "https://b.test/z"),
    "https://b.test/z",
  )
}

///|
test "a scheme-relative location keeps the base scheme" {
  assert_eq(
    resolve_location("https://a.test/x", "//b.test/z"),
    "https://b.test/z",
  )
}

///|
test "an absolute-path location keeps the base origin" {
  assert_eq(
    resolve_location("http://a.test:8080/x/y?q=1", "/z"),
    "http://a.test:8080/z",
  )
}

///|
test "a relative-path location is resolved against the base directory" {
  assert_eq(
    resolve_location("http://a.test/x/y?q=1#f", "z.png"),
    "http://a.test/x/z.png",
  )
}

///|
test "a relative-path location against a base without a path uses the root" {
  assert_eq(resolve_location("http://a.test", "z.png"), "http://a.test/z.png")
}
