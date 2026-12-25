# connect0459/halcyon/image

Value objects shared by every other halcyon package. This package has no dependencies.

| Item | Purpose |
| :--- | :--- |
| `PixelBuffer` | Immutable-by-convention RGBA8 bitmap in row-major order. `PixelBuffer::new(width, height, data)` validates dimensions and data length. |
| `Rgba` | One pixel read with `PixelBuffer::pixel(x, y)`, which returns `None` outside the bitmap. |
| `ImageFormat` | `Png` or `Jpeg`. |
| `ImageKey` | Cache identity made of a source and a processor identifier. |
| `ImageError` | `InvalidDimensions`, `DataLengthMismatch`, `RegionOutOfBounds`. |

## Example

```mbt check
///|
test "reading pixels from a buffer" {
  let buffer = @image.PixelBuffer::new(
    2, 1, b"\xff\x00\x00\xff\x00\x00\xff\x80",
  )
  assert_eq(buffer.byte_size(), 8)
  assert_eq(buffer.pixel(1, 0), Some(@image.Rgba::new(0, 0, 255, 128)))
  assert_eq(buffer.pixel(2, 0), None)
}

///|
test "data that does not match the dimensions is rejected" {
  try @image.PixelBuffer::new(2, 2, b"\xff\x00\x00\xff") catch {
    error => assert_eq(error, @image.ImageError::DataLengthMismatch(16, 4))
  } noraise {
    _ => fail("the buffer should have been rejected")
  }
}
```
