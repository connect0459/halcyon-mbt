# connect0459/halcyon/pipeline

Loads an image from a URL through a memory cache, a disk store, a fetcher, a decoder, and an optional processor.

| Item | Purpose |
| :--- | :--- |
| `ImagePipeline::new(fetcher, disk, memory, decoders)` | Builds a pipeline from abstractions only. |
| `ImagePipeline::load(url, processor?)` | Returns the decoded, processed image. |
| `LoadError` | `Fetch`, `Decode`, `Process`, or `UnsupportedFormat`. |

## Order of work

1. The memory cache is consulted under a key made of the URL and the processor identifier.
2. On a miss, raw bytes are read from the disk store. Bytes that no longer decode are removed.
3. If the disk store has nothing usable, the fetcher retrieves the bytes, which are written to disk once they decode.
4. The decoder registered for the detected format decodes the bytes.
5. The processor is applied and the result is stored in the memory cache.

Raw data on disk is shared by every processor; only the memory cache distinguishes processed variants.
