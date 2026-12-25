# connect0459/halcyon/decode/png

A PNG decoder written in MoonBit with no codec dependency. The output is always 8-bit RGBA.

## Supported

- All color types and bit depths defined by the specification (1, 2, 4, 8 and 16 bits)
- Adam7 interlacing
- Palette, `tRNS` transparency for every color type
- Multiple `IDAT` chunks, chunk checksum verification

## Conversion rules

- Samples below 8 bits are scaled to the full 0-255 range.
- 16-bit samples are scaled with `(v * 255 + 32895) >> 16`, the same rounding as libpng.
- Gamma, color profiles, and other ancillary chunks are ignored.

## Usage

`PngDecoder::new(limits?)` creates a decoder. `PngDecoder::decode(bytes)` returns a `PixelBuffer` or raises `DecodeError`.

## Verification

The test suite decodes every image of PngSuite and compares the result with libpng. See `testdata/png/README.md`.

## Example

```mbt check
///|
let red_pixel_png : Bytes = b"\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\x0d\x49\x44\x41\x54\x78\x9c\x63\xf8\xcf\xc0\xf0\x1f\x00\x05\x00\x01\xff\x89\x99\x3d\x1d\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82"

///|
test "decoding a PNG into RGBA pixels" {
  let image = @png.PngDecoder::new().decode(red_pixel_png)
  assert_eq(image.width(), 1)
  assert_eq(image.height(), 1)
  assert_eq(image.data(), b"\xff\x00\x00\xff")
}
```
