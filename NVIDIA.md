# NVIDIA fork notes

A fork of VIctory-Belobug-AMD (from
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
| Water and other 64-lane programs on 32-lane cards, shader and texture fixes from other forks (2026-11-28) | ported | refused programs 6 to 3 |
| The rest of pull request 388: `CS_CollectTriangles_Meshlets` on 32-lane cards (2026-11-28; the first push here had only part of it) | ported | refused programs 3 to 2; no visible change, same speed |
| Card memory line in the log, empty-slot report in recorded frames, replay fix (2026-11-28) | original | for finding faults |
| Scripted keys in every build, timed screenshots (2026-11-28) | original | unattended test runs |
| A timed screenshot no longer frees memory the card is still writing (diagnostics builds, 2026-11-28) | original | ends the driver resets seen in test runs |
| Eleven fixes from other forks: compute pipeline waits, signed shader results, lane rules, texture sizes, fences, constant tables (2026-11-29) | ported | tests pass |
| Wave64 compute programs rewritten exactly for 32-lane cards (trustno1-coder pull request 1504) | ported | no compute program refused in test walks (2 were before); 3 more shaders translate |
| A frame waits at most 12 s for slow compute pipelines, one under way included (2026-11-29) | original | a first run with 40 s pipelines does not trip the game's 30 s freeze limit |
| A moved texture stays on screen up to two frames on a full card (`VICTORY_KEEP_FRAMES`, 2026-11-29) | original | fewer one-frame black textures in recordings |
| Screenshots can carry the numbers overlay; the flash recorder sees the picture shown (diagnostics, 2026-11-29) | original | for finding faults |
| Textures of 64 KB or less, colour palettes among them, are made on a full card (`VICTORY_TINY_TEXTURE_KB`, 2026-11-29) | original | fixes walls, window frames and bunk drawn black in some launches ([findings](docs/nvidia-findings.md#black-walls-in-some-launches-2026-11-29)) |
| The replay can fill a range of texture slots from another; the flash recorder can be switched on while the game runs (diagnostics, `VICTORY_POP_WHILE`, 2026-11-29) | original | for finding faults |
| `VICTORY_HAZE=<0 to 1>`: the share of a room fog's light that is kept (off unless set); since 2026-11-29 only where the view ends within 40 m, all of it from 120 m on | original | weakens the brown haze without darkening the sky |
| `VICTORY_POOL_CAP_MB=<n>`: a limit on the shared texture blocks (2026-11-29) | original | within the card's memory, textures shown far sooner than without blocks |
| `victory warm --compute` builds every compute pipeline the title has ever created (runs with `VICTORY_PIPELINE_BOOK=1` list them), ahead of play (2026-11-29) | original | meant to cut the freezes when an area first needs one; the effect is not measured yet |
| A table that finds no free descriptor slots waits for the submissions in the air, then tries again (`VICTORY_SLOT_WAIT`, on; 2026-11-30; the retry is trustno1-coder/VIctory-NVIDIA's) | ported | no sky flashes in one test run; waits added about 4.5 s over 7 minutes |
| Streamed textures are made no larger than 512 pixels from 85% of the memory budget and 256 from 94% (90% before 2026-11-30) (`VICTORY_TEXTURE_SHRINK`, on; 2026-11-29) | original | fewer black surfaces on a full card, more blur |
| A texture slot waits for the texture's first upload (`VICTORY_SHOW_UPLOADED=1`; **off** since late 2026-11-29: it caused black skin) | ported | do not turn on for this title |
| The list that copies into a texture keeps its own upload of it (`VICTORY_WRITER_UPLOAD`, on; 2026-11-29) | ported | the case did not come up in the test runs here |
| The game's copies into a texture also reach views placed over the same memory (`VICTORY_PLACED_COPIED`, on; 2026-11-29) | ported, rewritten | such views were found in a test run; meant for faces in noise or without make-up |
| `VICTORY_PARTIAL_WRITTEN=1`: a partly loaded texture is read again the frame after the game writes it (2026-11-29) | ported | not measured separately |
| `VICTORY_CARD_STEPS_LEARN=1` (off): fills wait where the title writes a constant buffer after sending (2026-11-29) | ported | reported to end stretched characters; here about a quarter slower (21.9 against 29 fps), so off |
| `VICTORY_CHARACTER_WAIT=1` (off): skinned meshes wait for their pipelines (2026-11-29) | ported | not measured here |
| Scripted keys can press the mouse buttons (`LMB`, `RMB`, with `VICTORY_KBM_GTA`); the replay takes slot replacements from a file (`@<file>`) (2026-11-29) | original | test runs got through the robbery; finds surfaces drawn from missing textures |
| Compressed (BCPack) textures are decoded as Microsoft's decoder does: BC7 blocks right, BC2 added, cut-short BC1 and BC4 streams accepted (2026-11-30) | ported | 63% of the game's BC7 blocks came out differently before; [not yet judged by eye](docs/nvidia-findings.md#texture-decoding-fix-and-cutscene-recordings-2026-11-30) |
| Textures that fit no texture block share small overflow blocks (`VICTORY_POOL_SPILL_MB`, 1; 2026-12-01) | original | [fewer and cheaper memory calls](docs/nvidia-findings.md#stutter-in-the-opening-cutscenes-night-of-2026-12-01) |
| Threads waiting to read game memory go before the next remapping (`VICTORY_READERS_FIRST`, on), and waits for new memory run side by side (`VICTORY_MAPPED_ASIDE`, on) (2026-12-01) | original | [less waiting](docs/nvidia-findings.md#stutter-in-the-opening-cutscenes-night-of-2026-12-01); the second showed no difference by itself |
| A log of every frame and what it waited for (`VICTORY_FRAME_LOG`; 2026-12-01) | original | for finding stutter |
| Draws under the game's sample mask discard the pixels it leaves out, so a fade between detail levels does not draw both in full (`VICTORY_SAMPLE_MASK`, on; 2026-11-30) | ported | the game uses it; [no visible difference seen yet](docs/nvidia-findings.md#card-losses-and-the-detail-fade-fix-evening-of-2026-11-30) |
| A texture copy larger than its destination level is cut to what fits (`VICTORY_COPY_CLIP`, on; 2026-11-30) | ported | the case did not come up in the test runs here |
| Six more fixes from pull requests (mesh dispatches, 32-lane shaders, HDR clamps, depth-plane views, a cap on put-off textures) (2026-11-28) | ported | tests pass; no measurable speed change |
| Why draws are dropped, in the log; counts of textures refused on a full card (2026-11-28) | ported and original | for finding faults |
| Key times counted from when the world appears; keys read from a file while running (2026-11-28) | ported and original | test runs that follow the screenshots |
| Fifteen later fixes from the same fork: stale and missing textures, vertex data cut at a window's end, 32-lane shader programs, the light stand-in (2026-11-28) | ported | tests pass; no new fault seen; no particular fault shown to be cured |

## Settings used

Environment variables, not defaults in the code. Series S profile. These are the usual
settings, used for the 28.6 fps scripted walk of 2026-11-28 (with 4 MB texture blocks then).

```text
VICTORY_AMBIENT=0.8
VICTORY_AMBIENT_AIR=0.8
VICTORY_AMBIENT_SPECULAR=1
VICTORY_BLOCK_FILL=1
VICTORY_CARD_AWAKE=1
VICTORY_CARD_BUFFERS_MB=1024
VICTORY_CARD_BUFFERS_MIN_KB=64
VICTORY_CARD_REHASH_RUNS=1
VICTORY_CARD_STEPS=2
VICTORY_CLEAN_STAMP=1
VICTORY_FETCH_CHECK=1
VICTORY_FRAME_INTERVAL_MS=16.667
VICTORY_HAZE=0.15
VICTORY_INDIRECT_BATCH=2
VICTORY_INDIRECT_WINDOW=1
VICTORY_JOIN_COPIES=1
VICTORY_JOIN_PARTS=8
VICTORY_LEAVE_OUT=02384a60fda6f2d0,1a61a99e8379f7d6
VICTORY_MAP_THREADS=1
VICTORY_PARTIAL_WRITTEN=1
VICTORY_PIPELINE_BOOK=1
VICTORY_PLACED_ORDER=1
VICTORY_POOL_CAP_MB=2048
VICTORY_POOL_BLOCK_MB=16
VICTORY_POOL_FULLEST=1
VICTORY_POOL_NO_GROW=1
VICTORY_RAW_VIEW_CLAMP=0
VICTORY_RELAY=2
VICTORY_RELAY_COPY=1
VICTORY_RESIDENCY=1
VICTORY_SHOW_AFTER=1
VICTORY_SLOT_CHUNKS=1
VICTORY_SMALL_TEXTURE_KB=0
VICTORY_STALE_TEXTURES=0
VICTORY_SYNC_FINE=1
VICTORY_TEXTURE_NO_WAIT=0
VICTORY_THIN=1
VICTORY_TITLE_PRIORITIES=0
VICTORY_UPLOAD_AHEAD=1
VICTORY_UPSCALER=6
VICTORY_VIEW_BYTES=0
VICTORY_WC_NO_BACK=1
VICTORY_WC_NO_BACK_MIN_KB=1024
VICTORY_WIDE_BACK=1
```

`VICTORY_SMALL_TEXTURE_KB=0` avoids a stutter on a full card. Use it only with a build that has
the tiny-texture rule (added 2026-11-29): without that rule this setting drew walls black in some
launches.

`VICTORY_POOL_CAP_MB=2048` (added later on 2026-11-29) caps the shared texture blocks. An earlier
version of this page recommended `VICTORY_TEXTURE_POOL=0` (no blocks) instead; **that made textures
show seconds late** and is replaced. The frame rates above were measured with uncapped blocks.

`VICTORY_HAZE=0.15` (part of the settings since 2026-11-30) thins the brown haze in rooms; leave
it out for the game's own fog, or try other values between 0 and 1. Builds before the later fix of
2026-11-29 darken the sky and clouds with it.

`VICTORY_RESIDENCY=1` (smaller memory budgets, added 2026-11-30) uses less memory and ran a little
faster here. A guard wore the wrong clothes in one prison run with it; two later prison runs looked
right. Leave it out if you see that ([measurements](docs/nvidia-findings.md#memory-saver-and-speed-settings-2026-11-30)).

Texture changes of 2026-12-01 (on by default; each has an off switch): a texture that needs a new card copy on a full
card is first made small (`VICTORY_LOW_TEXTURE_KB=0` off) and whole once there is room; slots that need no card memory are no
longer held and counted as refused (`VICTORY_FULL_CARD_ALL=1` restores); the texture pool takes the tightest hole
(`VICTORY_POOL_TIGHT=0` off); full-size textures can live in PC memory when the card is full (`VICTORY_PC_TEXTURE_MB`, 1024 in
`play-fast.ps1`, 0 off); NVIDIA exact float forms for max/min/med3 (`VICTORY_HOST_FLOAT=0` off; translator 22: run
`victory shaders` and `victory warm --used` after updating). In four opening-cutscene A/B pairs the woman's face was
drawn black in 3 of 4 old runs and 0 of 4 new ones; frame rate was unchanged (22-24 fps). Ideas from foxhound, mandy and
trustno1; see CREDITS.md.

`VICTORY_D3D12_BACKGROUND=0` (the driver does no shader work in the background; added 2026-12-01): on the
test PC (RTX 4060 Ti 8 GB, driver 621.40) release runs of the opening cutscenes lost the graphics card
("device removed") about 270 s in, in roughly 9 of 11 runs; with this setting 6 of 6 runs lasted the
full 385 s at 22-24 fps. Small sample, one PC; with it off the loss came back. The worker threads that
build pipelines now also get a 64 MiB stack (`VICTORY_PIPELINE_STACK_MIB`, idea from ProjectLeonida/mandy#2929).

The five renderer ports (`VICTORY_PORT_CONSTANTS`, `_DESCRIPTORS`, `_CBV`, `_GUARD`,
`_JOURNAL`) are **not** part of these settings. An earlier version of this page said they were on;
that was wrong: none of them was set in any test run of 2026-11-28 or 29. `VICTORY_KBM_GTA=1` gives
keyboard and mouse. `VICTORY_PARTIAL_WRITTEN=1` was added late on 2026-11-29, after the frame rates
above. Every setting name needs its `VICTORY_` prefix.

`VICTORY_WC_NO_BACK=1` keeps shader writes into large write-combined buffers on the card; by
design the game can read older data there. The one run with `VICTORY_BLOCK_FILL=1` that froze
had another game open; it has not frozen in the many runs since.

### Test runs without a player

For measuring and screenshots: `VICTORY_KEYS="8:Shift,40-43:Shift,105-106.5:W,..."` presses or
holds keys (letters, digits, `Enter`, `Esc`, `Shift`, `Ctrl`, `Space`, arrows, and `LMB` and `RMB` for the triggers) at times in
seconds from the start; a time written `+5` counts from when the world appears. With
`VICTORY_KEYS_FILE=<file>`, lines added to the file while the game runs (`<key> [<hold s>
[<after s>]]`) are pressed. In a diagnostics build, `VICTORY_CAPTURE=<folder>` with
`VICTORY_CAPTURE_EVERY_S=3` saves screenshots (they show the game: keep them private).

Build: `RUSTFLAGS=-C target-cpu=native`, `CARGO_PROFILE_RELEASE_LTO=fat`,
`cargo build --locked --release -p victory`.

Known problems are listed in the [README](README.md#known-problems).
