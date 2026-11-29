# VIctory NVIDIA 8GB: WalkEmDownTony223's build

**An experimental fork of the [VIctory](https://github.com/Marvisak/VIctory) compatibility layer,
tuned toward 8 GB NVIDIA graphics cards.** VIctory runs an Xbox Series title natively on Windows.

| At a glance (2026-11-28) | |
|---|---|
| Speed | **About 28 fps at 1080p** in a scripted walk through the opening, up from 3.5 |
| Score | **65.8%** on [PortWatch VI's method](#score), self-assessed |
| Picture | Much better, not right yet: a brown haze in some rooms, dark shadows, flickering shapes |
| Tested on | One PC: RTX 4060 Ti 8 GB, Ryzen 5 7600X, 32 GB RAM, Windows 11 |
| 30 fps | Not reached |

**Jump to:** [Score](#score) · [Results](#results) · [Known problems](#known-problems) · [Build and run](#build-and-run) ·
[Findings](docs/nvidia-findings.md) · [Credits](CREDITS.md)

**This repository contains no game files, code or assets.** You need your own copy of the
game. It is not affiliated with or endorsed by the game's developer or publisher.

Forked from VIctory-Belobug-AMD by Belobug, which was no longer online on 2026-11-27. Its
README is kept at [docs/README-Belobug-AMD.md](docs/README-Belobug-AMD.md).

## Score

**65.8%**, worked out with the scoring method of
[PortWatch VI](https://portwatch-vi.xyz/#method) (its `scoring.js` as read on 2026-11-28).
**This is our own assessment. PortWatch has not reviewed, listed or verified this fork.**

On that scale a build is worth 50% once it is *Playable* (you control a character in the world,
with the HUD working). Four tracks fill the other 50%:

| Track | Weight | Rating used | Value | Points |
|---|---|---|---|---|
| Playable | | Character moved with keyboard and mouse in the world, HUD prompts shown | | 50.0 |
| Story progress | 35% | Stuck in the opening: nothing past it has been tried | 0 | 0.0 |
| Rendering | 25% | Lit, but major effects missing: no ray tracing, some broken shapes | 0.5 | 6.3 |
| Performance | 20% | 28.6 fps on the [test machine](#test-machine), divided by 30 | 0.95 | 9.5 |
| Stability | 20% | Unknown: only runs of a few minutes have been made | 0 | 0.0 |
| **Total** | | | | **65.8** |

- Score = 50 + 50 x (0.35 x story + 0.25 x rendering + 0.20 x performance + 0.20 x stability).
- The speed is the average of a two-minute scripted walk (cell, hallway, day room) on the
  normal build with the usual settings. Busier places later in the game have not been measured.
- Stability counts as nothing until long sessions have been tried. The recent short runs ended
  without errors; some earlier ones with experimental settings froze or crashed.

## Test machine

| Part | Used |
|---|---|
| Graphics card | NVIDIA GeForce RTX 4060 Ti, 8 GB |
| Graphics driver | 621.40 |
| Processor | AMD Ryzen 5 7600X |
| Memory | 32 GB RAM |
| System | Windows 11; Resizable BAR on in the later runs |

## Results

Series S profile, which renders below the output size and upscales.

### 1920x1080 output

| Step | Average fps | Average frame |
|---|---|---|
| Unchanged code, pipelines warmed | 3.5 | 285 ms |
| View copy lock fix (diagnostics build) | 4.3 | 233 ms |
| ...and the title's own upscaler (diagnostics build) | 4.8 | 208 ms |
| 8 GB memory code and settings, native CPU build | 17.4 | 58 ms |
| ...and 16-bit buffer fixes (mouths move) | 16.6 | 60 ms |
| Skin fix, full link-time optimization, `CARD_STEPS=1` | 16.0 | 62 ms |
| Profile-guided build, small card buffers from 1 MB | 15.0 | 67 ms |
| Profile-guided build (no clear gain, more stalls) | 19.1 | 52 ms |
| Best of 2026-11-27's first code: full link-time optimization | **19.8** | 51 ms |
| Further fixes of 2026-11-27: best of four runs (the others 19.3-19.8) | 21.7 | 46 ms |
| 2026-11-28 code, settings of the day before, one run | 19.1 | 52 ms |
| Scripted walk, later code, previous settings | 23.2 | 43 ms |
| **Scripted walk, block fill, 4 MB blocks, fast writes (usual settings now)** | **28.6** | 35 ms |
| 2026-11-28 code, 256 MB of buffer copies (better picture) | 5.5 | 181 ms |

### 1280x720 output

| Step | Average fps | Average frame |
|---|---|---|
| 8 GB memory code and 16-bit buffer fixes | **19.9** | 50 ms |
| ...with renderer ports 6 and 7 (no gain) | 18.5 | 54 ms |
| Current settings and build (processor-limited) | 19.8 | 51 ms |

### Reading the numbers

- Averages come from the log's 5-second frame lines in the world (over 1,000 draws, no
  pipelines still being made), without loading hitches over twice the median.
- Each row is **one short run** over a similar but not identical path, and several things often
  changed between rows. Differences of a few frames a second may be noise.
- The `CARD_STEPS=1` row and the 1 MB row were each held back by a setting that made the
  processor wait about 25 ms a frame for the graphics card.
- All runs, with the picture faults seen in each: [findings](docs/nvidia-findings.md#runs).

## What changed

| Result | Change |
|---|---|
| Faster | View copies no longer wait on one global lock |
| Faster | 8 GB memory work and settings, from another fork |
| Characters' mouths move | 16-bit buffer accesses keep their bits |
| Speckled skin on arms gone | A character's skin textures are uploaded before the game combines them, with changed settings |

Details and settings: [NVIDIA.md](NVIDIA.md).

## Known problems

| Problem | Notes |
|---|---|
| Black or dark red surfaces: faces, doors, tables, clothes | The 8 GB card runs out of room. Using the empty space inside texture blocks cured most of it in the tested places ([details](docs/nvidia-findings.md#empty-space-in-texture-blocks-2026-11-28)) |
| Multicolour speckled patches on some walls and objects | Seen before; cause not known |
| Broken or stretched shapes that flicker | Hidden only by turning shortcuts off, at less than half the speed |
| Brown haze in the day room, which footage of the game running natively does not show | Cause found; `VICTORY_HAZE` weakens it ([details](docs/nvidia-findings.md#brown-haze-in-the-day-room-2026-11-28)) |
| Shadows darker than the native game, clearest with the haze reduced | Indirect light is estimated, not traced; raising the estimate barely helps |
| Wet or pink looking surfaces, dark blotches on clothes | Likely missing reflections; being tested |
| Smeared or speckled characters in front of windows | A fix is being tested |
| Blocky lighting | Cause not known |
| Speckled dark patches on clothes in places | Cause not known |
| The graphics driver reset with the first version of `VICTORY_HAZE` | Fixed on 2026-11-28; few runs since ([details](docs/nvidia-findings.md#the-driver-reset-with-the-first-version-and-the-fix)) |
| Two 64-lane compute programs are refused by the NVIDIA driver | Open |
| A run can end while loading with "memory allocation failed" | The game needs about 21 GB; other programs left too little of the 32 GB PC |

`VICTORY_VIEW_BYTES=1` drew black faces here and was much slower. Details of every run:
[findings](docs/nvidia-findings.md).

## Build and run

Windows 11, Rust (the version in `rust-toolchain.toml`) with the MSVC tools.

```powershell
git clone https://github.com/WalkEmDownTony223/VIctory-NVIDIA-8GB-WalkEmDownTony223
cd VIctory-NVIDIA-8GB-WalkEmDownTony223
Copy-Item victory.example.toml victory.toml   # then set game_dir to your own copy
$env:RUSTFLAGS = '-C target-cpu=native'
$env:CARGO_PROFILE_RELEASE_LTO = 'fat'
cargo build --locked --release -p victory
.\target\release\victory.exe shaders "<your game folder>"
```

Then set the variables in [NVIDIA.md](NVIDIA.md#settings-used) and start the title:

```powershell
.\target\release\victory.exe run "<your game folder>\<the title's .exe>" --execute --console series-s
```

The first run draws little until its graphics pipelines have been made. After updating, the
first runs build them again for several minutes; if one ends with "memory allocation failed",
set `VICTORY_PIPELINE_WORKERS=3` until they are done.

## Credits and licence

Most of the fixes here are other people's work: see [CREDITS.md](CREDITS.md). The README of the
project this was forked from, with its own measurements and credits, is
[docs/README-Belobug-AMD.md](docs/README-Belobug-AMD.md). GPL-3.0-or-later, see
[LICENSE](LICENSE); the one file that is not covered is named in
[docs/asset-policy.md](docs/asset-policy.md).
