# connect0459/halcyon/decode/jpeg

A JPEG decoder written in MoonBit with no codec dependency. The output is always 8-bit RGBA with an opaque alpha channel.

## Supported

- Baseline and extended sequential Huffman JPEG, 8-bit samples
- Progressive JPEG: spectral selection and successive approximation
- Grayscale and three-component images (YCbCr or RGB)
- Any integral sampling ratio; 4:4:4, 4:2:2, 4:4:0 and 4:2:0 use fancy upsampling
- 8-bit and 16-bit quantization tables, restart intervals, optimized Huffman tables

## Not supported

Reported as `DecodeError::Unsupported`: arithmetic coding, lossless and hierarchical processes, 12-bit samples, two- and four-component images (including CMYK and YCCK), and non-integral sampling ratios.

## Exactness

Decoding is arithmetically identical to libjpeg-turbo configured with the accurate integer DCT and fancy upsampling: every test image decodes to exactly the same pixels, with a maximum per-channel difference of zero.

## Usage

`JpegDecoder::new(limits?)` creates a decoder. `JpegDecoder::decode(bytes)` returns a `PixelBuffer` or raises `DecodeError`. Pixel limits are checked from the frame header, before coefficient memory is allocated.

## Example

```mbt check
///|
let gray_pixel_jpeg : Bytes = b"\xff\xd8\xff\xdb\x00\x43\x00" +
  Bytes::make(64, b'\x01') +
  b"\xff\xc0\x00\x0b\x08\x00\x01\x00\x01\x01\x01\x11\x00" +
  b"\xff\xc4\x00\x14\x00\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00" +
  b"\xff\xc4\x00\x14\x10\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00" +
  b"\xff\xda\x00\x08\x01\x01\x00\x00\x3f\x00\x3f\xff\xd9"

///|
test "decoding a grayscale JPEG into opaque RGBA pixels" {
  let image = @jpeg.JpegDecoder::new().decode(gray_pixel_jpeg)
  assert_eq(image.width(), 1)
  assert_eq(image.height(), 1)
  assert_eq(image.data(), b"\x80\x80\x80\xff")
}
```
