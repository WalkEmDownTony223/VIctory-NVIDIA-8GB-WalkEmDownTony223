# VIctory NVIDIA 8GB: WalkEmDownTony223's build

**An experimental fork of the [VIctory](https://github.com/Marvisak/VIctory) compatibility layer,
tuned toward 8 GB NVIDIA graphics cards.** VIctory runs an Xbox Series title natively on Windows.

| At a glance (2026-11-30) | |
|---|---|
| Score | **69.5%** on [PortWatch VI's method](#score), self-assessed |
| Speed | **About 27 fps at 1080p** in the opening, up from 3.5 |
| Picture | Much closer than at the start; compressed textures are now [decoded correctly](docs/nvidia-findings.md#texture-decoding-fix-and-cutscene-recordings-2026-11-30) (not yet judged by eye); stand-in characters in some cutscene shots, textures popping in, and some one-frame shadow errors left |
| How far | The prologue, then into Chapter 1: the boat and the swamp, in a play to the character's death |
| Stability | Crashes often in the opening cutscenes: 17 of 36 test runs on the evening of 2026-11-30 lost the graphics card (cause unknown; [details](#stability)) |
| Tested on | One PC: RTX 4060 Ti 8 GB, Ryzen 5 7600X, 32 GB RAM, Windows 11 |
| 30 fps | Not reached |

**Jump to:** [Score](#score) · [Stability](#stability) · [Results](#results) · [Known problems](#known-problems) · [Build and run](#build-and-run) ·
[Findings](docs/nvidia-findings.md) · [Credits](CREDITS.md)

**This repository contains no game files, code or assets.** You need your own copy of the
game. It is not affiliated with or endorsed by the game's developer or publisher.

Forked from VIctory-Belobug-AMD by Belobug, which was no longer online on 2026-11-27. Its
README is kept at [docs/README-Belobug-AMD.md](docs/README-Belobug-AMD.md).

## Score

**69.5%**, worked out with the scoring method of
[PortWatch VI](https://portwatch-vi.xyz/#method) (its `assets/js/scoring.js` as read on
2026-11-29). **This is our own assessment. PortWatch has not reviewed, listed or verified this
fork.**

On that scale a build is worth 50% once it is *Playable* (you control a character in the world,
with the HUD working). Four tracks fill the other 50%:

| Track | Weight | Rating used | Value | Points |
|---|---|---|---|---|
| Playable | | Character moved with keyboard and mouse in the world, HUD prompts shown | | 50.0 |
| Story progress | 35% | Prologue cleared: Chapter 1 reached and its boat driven | 0.1 | 1.75 |
| Rendering | 25% | Lit, but major effects missing: no ray tracing | 0.5 | 6.25 |
| Performance | 20% | 27.1 fps on the [test machine](#test-machine), divided by 30 | 0.90 | 9.0 |
| Stability | 20% | Crashes often ([why](#stability)) | 0.25 | 2.5 |
| **Total** | | | | **69.5** |

- Score = 50 + 50 x (0.35 x story + 0.25 x rendering + 0.20 x performance + 0.20 x stability).
- The speed is the average of the busy stretches (over 3,000 draws) of an eight-minute run of
  the normal build with `VICTORY_HAZE=0.15`. Busier places later in the game have not been
  measured.
- The score before this one was 72.5. It fell on 2026-11-30 because the stability rating did; the
  other ratings were not measured again. The one before that was 70.8. That rise came only because
  the prologue was cleared. That was
  done on 2026-11-29 in a test run (diagnostics build, key presses scripted and checked against
  screenshots), with the indoor reflection stand-in switched off for a comparison; later runs saw
  the boat in Chapter 1 again with it on. The speed and stability ratings were not measured
  again.

## Stability

Counted from the logs of the test runs made on 2026-11-28, most of them unattended walks
through the opening:

| | Runs | How they ended |
|---|---|---|
| All finished runs that day, up to the last fix | 107, about 7.5 hours in all | 94 without a failure, 13 with one |
| Failures | 8 | graphics driver reset, from a fault in the timed screenshots these test runs take (found and fixed that night) |
| | 3 | out of memory while loading: the PC had too little free for the game's 21 GB |
| | 2 | freeze while loading, from a ported fix that has since been removed |
| Since that fix, to the early hours of 2026-11-29 | 17, 100 minutes | no failure |
| Recordings of the opening cutscenes, 2026-11-30 morning | 4, about 8 minutes each | 1 graphics card loss, cause unknown ([details](docs/nvidia-findings.md#texture-decoding-fix-and-cutscene-recordings-2026-11-30)) |
| Opening cutscenes, evening of 2026-11-30 | 36, about 7 minutes each, various settings and builds | 17 graphics card losses, cause unknown ([details](docs/nvidia-findings.md#card-losses-and-the-detail-fade-fix-evening-of-2026-11-30)) |
| Opening cutscenes, night of 2026-11-30 to 12-01 | 40, about 7 minutes each, various settings and builds | 3 graphics card losses, and 1 crash of the game itself in a run capped at 30 fps ([details](docs/nvidia-findings.md#stutter-in-the-opening-cutscenes-night-of-2026-12-01)) |

**Correction:** an earlier version of this page blamed two of the driver resets on the first
version of the haze setting. They came from the screenshot fault, which only the diagnostics
build with `VICTORY_CAPTURE_EVERY_S` set can reach
([details](docs/nvidia-findings.md#driver-resets-in-test-runs-correction-2026-11-28)).

- Rated **Crashes often** since 2026-11-30: about half of that evening's cutscene runs lost the
  card within six minutes. The test PC's card runs its memory above the rated speed, which may be
  the reason; that is not shown. Long sessions are untried.
- Automated runs are ended by a script; the game window has not closed within 30 seconds of
  being asked.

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
| Evening build with the later fixes, 8-minute run, `VICTORY_HAZE=0.15` | 27.1 | 37 ms |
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
| Much faster | View copies no longer wait on one global lock; 8 GB memory work and settings; shader writes kept on the card |
| Most black and dark red surfaces gone in the tested places | Textures are packed into the empty space of the card's texture blocks |
| Characters' mouths move | 16-bit buffer accesses keep their bits |
| Speckled skin on arms gone | A character's skin textures are uploaded before the game combines them, with changed settings |
| Brown haze in rooms can be weakened, with the sky left alone | Setting `VICTORY_HAZE` thins the fog only where the view ends near ([details](docs/nvidia-findings.md#texture-speed-memory-and-the-haze-fix-2026-11-29)) |
| Graphics card stays within its memory budget and textures arrive far sooner than without shared blocks (one test run each) | Shared texture blocks capped at 2 GB (`VICTORY_POOL_CAP_MB=2048`, [details](docs/nvidia-findings.md#texture-speed-memory-and-the-haze-fix-2026-11-29)) |
| All compute programs met in these tests run on a 32-lane card | Wave64 programs rewritten for 32 lanes, with other shader fixes from other forks ([night of 2026-11-29](docs/nvidia-findings.md#night-of-2026-11-28-to-29)) |
| Walls, window frames and bunk no longer left black for a whole run (seen in 4 of about 60 test runs before) | Textures of 64 KB or less, the colour palettes among them, are loaded even on a full card ([details](docs/nvidia-findings.md#black-walls-in-some-launches-2026-11-29)) |
| Fewer textures and characters blinking black for one frame | A texture the game moves stays on screen for up to two frames while its new copy is made |
| Fewer textures and skin pieces missing on a full card (one test run each way) | Textures are made smaller from 85% of the memory budget, before they are refused at 90% ([details](docs/nvidia-findings.md#smaller-textures-before-refusals-and-a-longer-play-2026-11-29)) |
| The game's copies into a texture reach second views of it, and two smaller upload fixes (not yet judged by eye) | Ported and rewritten from other forks ([details](docs/nvidia-findings.md#texture-upload-and-second-view-fixes-2026-11-29)). A fourth was [turned off again](docs/nvidia-findings.md#correction-a-ported-fix-caused-black-skin-2026-11-29) |
| Black skin from skin and clothing assembly reading textures not shown yet | The ported fix that caused it is off ([correction](docs/nvidia-findings.md#correction-a-ported-fix-caused-black-skin-2026-11-29)) |
| Sky turning black or cloudless for single frames in crowded views (one test run) | When temporary descriptor slots run out, wait for earlier work to give them back instead of skipping the draw ([details](docs/nvidia-findings.md#sky-flashes-from-running-out-of-descriptor-slots-2026-11-30)) |
| Textures larger than 2 MB load on a full card | Texture memory blocks of 16 MB instead of 4 MB |
| Fewer long stutters in the opening cutscenes, and about 3% more frames (three runs each way) | Small textures that fit no block share small overflow blocks, and threads waiting to read game memory go before the next remapping ([details](docs/nvidia-findings.md#stutter-in-the-opening-cutscenes-night-of-2026-12-01)) |
| Steadier frames if wanted, at a lower average | `scripts\play-nvidia.ps1 -Cap30` caps the game at 30 fps ([figures and a warning](docs/nvidia-findings.md#stutter-in-the-opening-cutscenes-night-of-2026-12-01)) |
| Many other fixes | Ported from other forks, credited in [CREDITS.md](CREDITS.md) |

Details and settings: [NVIDIA.md](NVIDIA.md).

## Known problems

| Problem | Notes |
|---|---|
| No ray tracing | Left off |
| Brown haze in the day room, which footage of the game running natively does not show | `VICTORY_HAZE=0.15` (in the [settings](NVIDIA.md#settings-used) since 2026-11-30) thins it in rooms; since the later fix of 2026-11-29 the sky and clouds keep their light |
| Crude stand-in characters in some quick shots of the opening cutscenes | Likely the detailed models not loaded in time (not shown) |
| The opening cutscenes run at about 22 to 25 fps and stutter | The graphics card is close to full load through much of them; frames over a tenth of a second still take about a tenth of the time ([details](docs/nvidia-findings.md#stutter-in-the-opening-cutscenes-night-of-2026-12-01)) |
| The graphics card is lost partway through the opening cutscenes, in some runs | Cause unknown: Windows logs nothing, and a run with fault recording on showed no bad memory access ([details](docs/nvidia-findings.md#card-losses-and-the-detail-fade-fix-evening-of-2026-11-30)) |
| Textures popping in, or black right after a scene change (seen by the player) | Less waiting with the 2 GB block limit in test logs, still slower than with unlimited blocks; [later fixes](docs/nvidia-findings.md#texture-upload-and-second-view-fixes-2026-11-29) not judged by eye |
| A guard drawn in the wrong clothes | Seen once with the memory saver (`VICTORY_RESIDENCY=1`) on, not in two prison runs with it on 2026-11-30; cause not proven, the saver is now part of the settings ([details](docs/nvidia-findings.md#memory-saver-and-speed-settings-2026-11-30)) |
| Some drawing skipped for a few seconds at a scene change | Temporary descriptor slots ran out (one of two long runs on 2026-11-29, and one on 2026-11-28) |
| Wet-looking floors, glowing eyes and glasses indoors | Happens with `VICTORY_AMBIENT_SPECULAR` off: keep it at 1 |
| Grainy edges where shadows fall on clothes | Probably noise in soft shadows on moving characters; not shown to be a fault ([details](docs/nvidia-findings.md#grainy-dark-patches-on-clothes-2026-11-28)) |
| Broken or stretched shapes that flicker | Seen less lately; not confirmed cured |
| Black walls and tyres in a busy area (seen by the player, with black skin) | The card ran out of texture room; [a fix](docs/nvidia-findings.md#smaller-textures-before-refusals-and-a-longer-play-2026-11-29) cut the shortage in a test run but the busy area has not been replayed. The black skin had [another main cause](docs/nvidia-findings.md#correction-a-ported-fix-caused-black-skin-2026-11-29) |
| Water near the boat drawn solid white | Worked around by leaving out the program that stamps the boats' foam (`VICTORY_LEAVE_OUT`); why the foam map fills is not known ([details](docs/nvidia-findings.md#white-water-traced-2026-11-30)) |
| Freezes of up to about 5 seconds, "not responding" | Mostly graphics programs built the first time an area needs them ([details](docs/nvidia-findings.md#smaller-textures-before-refusals-and-a-longer-play-2026-11-29)) |
| Black or dark red surfaces when the 8 GB card runs out of room | Mostly cured in the tested places ([details](docs/nvidia-findings.md#empty-space-in-texture-blocks-2026-11-28)); the [black walls](docs/nvidia-findings.md#black-walls-in-some-launches-2026-11-29) of some launches fixed 2026-11-29 |
| Speckled patches on some walls and objects, smeared characters in front of windows, wet-looking surfaces, blocky lighting | Seen in earlier builds; not rechecked one by one |
| A shadow thrown across the cell ceiling for a single frame, now and then | Open; seen in recorded frames |
| Flicker on walls while the camera moves | Seen by the player; not yet captured frame by frame |
| Ragged black strips along walls past the day room | Seen in one run with 4 MB blocks; not seen with 16 MB (one run) |
| Some shadow programs take the driver up to 40 s to build the first time | Their effect is missing until then; later runs have them cached |
| A run can end while loading with "memory allocation failed" | The game needs about 21 GB; close other programs on a 32 GB PC |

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

Then start the title with this fork's settings and the Series S profile:

```powershell
scripts\play-nvidia.ps1 -Exe "<your game folder>\<the title's .exe>"
```

It sets everything listed in [NVIDIA.md](NVIDIA.md#settings-used) and keeps a log of the run in
`%LOCALAPPDATA%\victory\logs`.

### The first start looks broken, and is not

The menus show normally, but in the game, until its graphics programs are built, the screen stays
**black, with only subtitles and credits**, at under one frame a second. In a test from an empty
cache on a Ryzen 5 7600X the opening cutscene was black for about five minutes, and ran slowly for
some minutes after. A slower processor takes longer. Let it run: what is built is kept.

After that first session (and after an update) close the game and build what it asked for in one
go, then start again. This builds the programs it drew with and every compute program it asked for;
on this PC the compute part alone was about 7 minutes for 1,468 programs:

```powershell
scripts\play-nvidia.ps1 -Exe "<your game folder>\<the title's .exe>" -Warm
```

To also translate every shader first, use `scripts\precompile-nvidia.ps1 -Exe "<...>"` (shaders, then the step above).
**Warning:** it uses most of your cores and memory for a long time (tens of minutes; `-Everything`, every program the
title ever made, takes hours and grows the driver's shader cache by many GB). Close the game and other programs first. The
script header lists the details.

If a run ends with "memory allocation failed", add `-More @{VICTORY_PIPELINE_WORKERS='3'}` until
the programs are built.

### Reporting a problem

Send the two files the script names when the game ends (they list your card, driver, settings and
the run's log, and can contain your folder names), and say what you saw and after how long.

## Credits and licence

Most of the fixes here are other people's work: see [CREDITS.md](CREDITS.md). The README of the
project this was forked from, with its own measurements and credits, is
[docs/README-Belobug-AMD.md](docs/README-Belobug-AMD.md). GPL-3.0-or-later, see
[LICENSE](LICENSE); the one file that is not covered is named in
[docs/asset-policy.md](docs/asset-policy.md).
