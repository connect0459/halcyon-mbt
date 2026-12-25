# connect0459/halcyon/decode

Format-independent decoding vocabulary.

| Item | Purpose |
| :--- | :--- |
| `ImageDecoder` | Trait with `format()` and `decode(bytes)`; format packages provide implementations. |
| `detect_format(bytes)` | Recognises PNG and JPEG from the leading bytes. |
| `DecodeError` | `UnknownFormat`, `Truncated`, `Malformed`, `Unsupported`, `LimitExceeded`. |
| `DecodeLimits` | Opt-in resource limit. The default admits up to 100,000,000 pixels and is checked before any pixel memory is allocated. |

## Example

```mbt check
///|
test "detecting a format from the leading bytes" {
  assert_eq(
    @decode.detect_format(b"\x89PNG\x0d\x0a\x1a\x0a"),
    Some(@image.ImageFormat::Png),
  )
  assert_eq(
    @decode.detect_format(b"\xff\xd8\xff\xe0"),
    Some(@image.ImageFormat::Jpeg),
  )
  assert_eq(@decode.detect_format(b"GIF89a"), None)
}

///|
test "refusing an image with too many pixels" {
  let limits = @decode.DecodeLimits::new(max_pixels=1_000_000)
  limits.check(1000, 1000)
  try limits.check(1001, 1000) catch {
    error => assert_eq(error, @decode.DecodeError::LimitExceeded(1001, 1000))
  } noraise {
    _ => fail("the size should have been refused")
  }
}
```
