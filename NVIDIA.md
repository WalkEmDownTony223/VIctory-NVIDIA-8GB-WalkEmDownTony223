# NVIDIA fork notes

A fork of [VIctory-Belobug-AMD](https://github.com/Belobug/VIctory-Belobug-AMD) (from
commit `4eb6cfd`), tuned toward 8 GB NVIDIA cards. Experimental: it still has visible
rendering faults. See [CREDITS.md](CREDITS.md) for whose work this is.

## Test machine

- NVIDIA GeForce RTX 4060 Ti, 8 GB (driver 621.40), Resizable BAR on in the later runs
- AMD Ryzen 5 7600X
- 32 GB RAM
- Windows 11

## Changes

| Change | Kind | Effect seen here |
|---|---|---|
| Per-view buffer copies made without holding one global lock | original | faster with view copies on |
| 8 GB memory work (texture pool, resource room rules, card copy lists) | ported | used with the settings below |
| 16-bit buffer accesses keep their bits | ported | characters' mouths move |
| One more compute program runs on 32-lane hosts | ported | some are still refused |
| `v_nop`-family decoding, size of format 191 | ported | did not fix the speckled arms here |
| Skin bake uploads its own textures first | ported, merged by hand | with changed settings, speckled arms gone |
| Profile written at exit in a recording build (`--cfg pgo_record`) | original | for profile-guided builds |

## Settings used

Environment variables, not defaults in the code. Series S profile.

```text
VICTORY_VIEW_BYTES=0
VICTORY_CARD_BUFFERS_MB=1024
VICTORY_CARD_BUFFERS_MIN_KB=1024      (64 in earlier runs)
VICTORY_FETCH_CHECK=1
VICTORY_POOL_BLOCK_MB=16
VICTORY_POOL_NO_GROW=1
VICTORY_POOL_FULLEST=1
VICTORY_SLOT_CHUNKS=1
VICTORY_CLEAN_STAMP=1
VICTORY_PIPELINE_BOOK=1
VICTORY_UPSCALER=6
VICTORY_TEXTURE_NO_WAIT=0
VICTORY_CARD_STEPS=2
VICTORY_AMBIENT=0.8
VICTORY_AMBIENT_AIR=1.4
VICTORY_FRAME_INTERVAL_MS=16.667
```

They go on top of the other settings of [scripts/play.ps1](scripts/play.ps1)'s non-safe
set. Build: `RUSTFLAGS=-C target-cpu=native`, `CARGO_PROFILE_RELEASE_LTO=fat`,
`cargo build --locked --release -p victory`.

## Average frame rate

In-world scenes of the opening prison section, from the log's 5-second frame lines with
more than 1,000 draws and no pipelines still being made. Lines over twice the median
(loading hitches) are left out. Each row is one short run on a similar but not identical
path, and several things often changed at once, so small differences mean little. Output
is 1920x1080 unless said; the Series S profile renders lower and upscales.

| Run | Build | Average fps | Average frame |
|---|---|---|---|
| Start: unchanged code, pipelines warmed | release | 3.5 | 285 ms |
| View copy lock fix | diagnostics | 4.3 | 233 ms |
| ...and the title's own upscaler | diagnostics | 4.8 | 208 ms |
| ...and 8 GB memory code and settings, no renderer ports | release, native CPU | 17.4 | 58 ms |
| ...and 16-bit buffer fixes | release, native CPU | 16.6 | 60 ms |
| Same at 1280x720 output | release, native CPU | 19.9 | 50 ms |
| 720p with renderer ports 6 and 7 | release, native CPU | 18.5 | 54 ms |
| 1080p, skin fix, `CARD_STEPS=1` | release, full LTO | 16.0 | 62 ms |
| 1080p, recording build for profile-guided optimization | instrumented | 13.9 | 72 ms |

The profile-guided build itself has not been measured yet. `CARD_STEPS=1` made each frame
wait about 22 ms for the card, so 2 is used again.

## Known problems

- Broken, stretched or black shapes are still drawn at times; lighting is sometimes blocky.
- Some 64-lane compute programs are refused by the driver.
- View copies (`VICTORY_VIEW_BYTES=1`) drew black faces here and were much slower.
