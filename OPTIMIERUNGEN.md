# Optimization backlog — status 12.12.2026

Measured with `start.ps1 -Measure` (cinematic camera round, XeSS-FG 2×, FSR Performance, internal
1920×1088) on the reference machine of the original build: Radeon RX 7900 XT (20 GB),
Intel i7-13700KF (16C/24T), 96 GB RAM, NVMe. Evaluated via `dt_us`
(title interval) of the frame logs.

The measurement logs themselves are **not** part of this package; your own runs are produced with
`start.cmd -Measure` in `logs\frames-*.csv`.

## Measured values (title frames, not presented images)

| Run | fps | median | p90 | p95 | p99 | >33,4 ms | >40 ms |
|---|---|---|---|---|---|---|---|
| without FG (reference) | 28,8 | 33,34 | 39,18 | 42,95 | 54,07 | 46,75 % | 8,56 % |
| XeSS-FG + DRED | 29,8 | 33,50 | 40,00 | 44,08 | 53,33 | 53,94 % | 10,05 % |
| **XeSS-FG, DRED off** | 29,3 | **33,38** | **38,31** | **41,92** | **51,00** | **49,24 %** | **7,03 %** |

- XeSS-FG costs practically no title fps and delivers 30 presents → 60 pictures (2×).
- `gpu_wait_us` 0,00 ms in all frames: the layer never waits for the card. The title is
  GPU-bound — every quality increase extends exactly the frames that hurt.
- `LARP_D3D12_DRED=set` was expensive: `dred_on()` only checks presence, then every
  draw/dispatch does `format!` + UTF-16 alloc + `SetMarker` + a global mutex
  (`host.rs:11538-11557`, 6 call sites in `draw.rs`). **Removed** → p95 −2,16 ms.
  That is why the switch in `config\user.env` is present only as a comment.

## Open levers, ordered by proven effect

1. **`descriptor/stage.rs`: CHANGES log 4096 → 1<<18** + indexed window (`changes_from`)
   + `MET_LOOK=4096`. On streaming bursts (14 000–16 000 buffers/frame) the log overflows,
   then a full pass over 83 000–95 000 slots ("takes 0.1 s at best"). Largest single item.
2. **Sweep batching** (`stage.rs`): `retire()` per entry → one `retire_all`; today 64
   mutex rounds per sweep even without an end, the reaper path (threshold 32) never fires.
3. **`draw.rs`: QueryInterface per mesh dispatch/depth bounds** — the list is already
   `ID3D12GraphicsCommandList7`. 0,1–0,3 ms.
4. **`draw.rs`: heap pass** — 520 of 1 640 slots unchanged, yet removed and re-inserted
   by 5 maps. 0,3–0,6 ms. (`Picked::same`)
5. **`draw.rs`: root constants** — send only the changed span (`constant_span`).
   0,2–0,6 ms.
6. **`pipeline/make.rs`: priority inversion** — worker at LOWEST, render thread waits up to
   4 s; a later revision raises it while waiting (`boost_maker`, `boost_on_pop`).
7. **`pipeline/make.rs`: 4 ms budget** not to be spent on PSOs that are still queued
   (`waiting() > 32` → do not wait).
8. **`larp-shader`: `LARP_UNIFORM_LOADS`** — 872 lines from a later revision, compiled in a
   copy and 11/11 exactness tests green. On RX 7900 XT: 198 → 192 VGPR, 7 → 8 waves.
   Cost: one-off 253 s retranslation (155 replacement shaders).
9. **`rt.rs`: 256 threads/group** instead of 64 in five compute passes (AMD guidance for RDNA3).
10. **`poolheap.rs: gone()`** — early exit as in `member()` (free).

## Config notes

- `LARP_ASYNC_COMPUTE` does not exist (0 matches in the binary); async compute is
  hard-patched to 0 in `subrender.rs:794`.
- `LARP_PIPELINE_WAIT_MS=4` is exactly the compiled default (`make.rs:624`); the switch
  sits in `config\user.env` anyway, because then it also applies to future binaries.
- `LARP_COMPILE_ASYNC=1` exists in the code (`make.rs:717`) but is documented nowhere:
  draws then do not wait for PSRs. A/B candidate, not set.
- `LARP_DSTORAGE_WORKERS=8` is deliberately set against the default (24 = all threads).
- `LARP_PRELOAD_THREADS=16` and `LARP_KEPT_MIPS_MB=3072` depend on the reference hardware
  and are therefore present in `config\user.env` only as commented-out examples.

## Binary

Exactly one binary is shipped: `bin\larp.exe`
(14 405 632 B, SHA-256 `0b7ebc6e…`, see `BUILD.txt`). The variants additionally present
in the development branch (baseline without patches, older revisions) are **not**
included; anyone who needs them builds them from the source tree (see `NOTICE.md`).
