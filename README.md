# VIctory NVIDIA 8GB: WalkEmDownTony223's build

**An experimental fork of the [VIctory](https://github.com/Marvisak/VIctory) compatibility layer,
tuned toward 8 GB NVIDIA graphics cards.** VIctory runs an Xbox Series title natively on Windows.

| At a glance (2026-11-27) | |
|---|---|
| Speed | **About 20 fps at 1080p** in the opening prison section, up from 3.5 |
| Playable? | Not yet: black or missing textures and flickering shapes |
| Tested on | One PC: RTX 4060 Ti 8 GB, Ryzen 5 7600X, 32 GB RAM, Windows 11 |
| 30 fps | Not reached |

**Jump to:** [Results](#results) · [Known problems](#known-problems) · [Build and run](#build-and-run) ·
[Findings](docs/nvidia-findings.md) · [Credits](CREDITS.md)

**This repository contains no game files, code or assets.** You need your own copy of the
game. It is not affiliated with or endorsed by the game's developer or publisher.

Forked from VIctory-Belobug-AMD by Belobug, which was no longer online on 2026-11-27. Its
README is kept at [docs/README-Belobug-AMD.md](docs/README-Belobug-AMD.md).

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
| **Best with this repository's code:** full link-time optimization, current settings | **19.8** | 51 ms |
| In testing, not yet in this repository: best of four runs (the others 19.3-19.8) | 21.7 | 46 ms |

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
| Black or missing textures: faces, doors, tables, posters | The 8 GB card runs out of room; a fix is being tested ([details](docs/nvidia-findings.md#black-and-missing-textures)) |
| Broken or stretched shapes that flicker | Hidden only by turning shortcuts off, at less than half the speed |
| Wet or pink looking surfaces, dark blotches on clothes | Likely missing reflections; being tested |
| Smeared or speckled characters in front of windows | A fix is being tested |
| Blocky lighting | Cause not known |
| Some 64-lane compute programs are refused by the NVIDIA driver | Open |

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

The first run draws little until its graphics pipelines have been made.

## Credits and licence

Most of the fixes here are other people's work: see [CREDITS.md](CREDITS.md). The README of the
project this was forked from, with its own measurements and credits, is
[docs/README-Belobug-AMD.md](docs/README-Belobug-AMD.md). GPL-3.0-or-later, see
[LICENSE](LICENSE); the one file that is not covered is named in
[docs/asset-policy.md](docs/asset-policy.md).
