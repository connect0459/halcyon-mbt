# todo - halcyon

Current state: **phase 4 complete** (no file system `DiskStore` on `js` yet).

---

## Decisions

- **Scope**: image loading pipeline in the spirit of Kingfisher, built from small packages (see `ARCHITECTURE.md`). Display is out of scope.
- **Targets**: all four backends (`js`, `wasm`, `wasm-gc`, `native`) from the start.
- **Decoders**: PNG and JPEG (baseline, then progressive) are implemented in this repository, with no codec dependency.
- **Test oracle**: expectations come from fixed fixtures under `testdata/`, produced by a reference decoder (libpng / libjpeg-turbo) by scripts under `tools/`. Each fixture records its provenance. The test suite never depends on another MoonBit codec at run time.
- **JPEG comparison**: the reference configuration is libjpeg-turbo with the `islow` DCT, fancy upsampling, and no block smoothing. The decoder reproduces that arithmetic, so the allowed maximum per-channel difference is zero.
- **Coverage goal**: every reachable line. Provably unreachable lines are documented.
- **Asynchrony**: `Fetcher` and `DiskStore` use `async fn`, which compiles on all four backends. `moonbitlang/async` does not support `wasm-gc`, so asynchronous tests run on `js`, `wasm`, and `native`, and `wasm-gc` is checked for compilation only.
- **Naming**: module `connect0459/halcyon`, repository `halcyon-mbt`.

---

## Phases

Each phase follows Red → Green → Refactor.

- [x] **Phase 1 — Pure logic**: `image`, `process`, `cache`
- [x] **Phase 2 — PNG**: `internal/inflate`, `decode`, `decode/png`, with PngSuite-based fixtures
- [x] **Phase 3 — JPEG**: baseline, then progressive
- [x] **Phase 4 — Pipeline and I/O**: `source`, `pipeline`, `source/net` (`native`, `wasm`, `js`), `source/file` (`native`, `wasm`)

---

## Backlog

- [ ] `DiskStore` for `js` (`moonbitlang/async/fs` does not support it)
- [ ] HTTP and file system implementations for `wasm-gc` (blocked on `moonbitlang/async`)
- [ ] Follow redirects in `HttpFetcher`
- [ ] Facade package `connect0459/halcyon` re-exporting the public API

---

## Infrastructure

- [x] Community standard docs, `AGENTS.md` / `CLAUDE.md`, pre-commit, CI, publish workflows replicated from `urllib-mbt`
- [ ] Run `apm install` to generate `apm.lock.yaml` and deploy agent skills
- [ ] Create the GitHub repository and configure branch protection on the `gate` job
- [ ] Configure the `MOONCAKES_CREDENTIALS` secret before the first release
