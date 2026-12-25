# connect0459/halcyon/process

Pure transformations from one `PixelBuffer` to another.

| Item | Purpose |
| :--- | :--- |
| `ImageProcessor` | Trait with `identifier()` and `process(buffer)`. The identifier is part of the cache key. |
| `Resize` | Nearest-neighbour resize to a fixed size. |
| `Crop` | Extracts a rectangular region; raises when the region leaves the image. |
| `Compose` | Applies processors in order; its identifier joins the parts with `\|`. |
| `key_for(source, processor)` | Builds the `ImageKey` for a processed image. |

## Example

```mbt check
///|
test "cropping and then resizing" {
  let source = @image.PixelBuffer::new(
    2, 1, b"\xff\x00\x00\xff\x00\x00\xff\xff",
  )
  let processor = @process.Compose::new([
    @process.Crop::new(1, 0, 1, 1),
    @process.Resize::new(2, 1),
  ])
  let result = processor.process(source)
  assert_eq(result.data(), b"\x00\x00\xff\xff\x00\x00\xff\xff")
  assert_eq(processor.identifier(), "crop(1,0,1x1)|resize(2x1)")
  assert_eq(
    @process.key_for("photo.png", processor),
    @image.ImageKey::new("photo.png", "crop(1,0,1x1)|resize(2x1)"),
  )
}
```
