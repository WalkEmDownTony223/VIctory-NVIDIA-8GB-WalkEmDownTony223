# NVIDIA fork notes

A fork of [VIctory-Belobug-AMD](https://github.com/Belobug/VIctory-Belobug-AMD) (from
commit `4eb6cfd`), tuned toward 8 GB NVIDIA cards. Experimental: it still has visible
rendering faults. See [CREDITS.md](CREDITS.md) for whose work this is.

Test machine and frame rates: [README](README.md#results).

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
VICTORY_CARD_BUFFERS_MIN_KB=64        (1024 was tried: slower, same broken shapes)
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

Known problems are listed in the [README](README.md#known-problems).
