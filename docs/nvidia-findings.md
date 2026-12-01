# Findings on an RTX 4060 Ti 8 GB (2026-11-27)

What has been measured and seen on one PC, running the opening prison section at 1920x1080
output on the Series S profile unless said. Test machine: see the
[README](../README.md#test-machine).

**How much to trust this:** each setup was run once, for a few minutes, over a similar but
not identical path. Speed figures come from the log. Picture faults are what the player saw.
Faults that come and go need more runs than this to settle.

## Stutter in the opening cutscenes (night of 2026-12-01)

`VICTORY_FRAME_LOG=<file>` (new) writes a line for every frame with what it waited for. Runs
below are the opening cutscenes from a new game, nothing skipped, compared over the same 270
seconds. The PC's other large programs were closed from the fourth texture-block pair on.

**Where the time went before the changes.** The usual frame took about 27 ms. About half of
the time was spent in frames over 50 ms:

- frames of 50-100 ms: the largest part of them waiting for the graphics card;
- frames over a quarter second: 400 to 2,200 textures made one at a time, each with calls that
  are waited for (up to 370 ms of one frame), or the game remapping its memory hundreds to
  thousands of times while other threads waited to read it.

**Changes.**

- Overflow blocks (`VICTORY_POOL_SPILL_MB`, 1; 0 off): a texture of up to a quarter of a block
  that gets no part of the ordinary texture blocks is cut from a small block of its own pool.
  Four pairs: time spent making memory 37 s a run against 45 s, calls about halved; frame rate
  and long frames did not differ clearly on their own. Blocks of 4 MB were tried first and
  wasted too much (788 MB held about 450 MB of textures), leaving textures smaller for longer.
- A remapping stands back for up to 2 ms while readers wait (`VICTORY_READERS_FIRST`, on). Each
  change of mapping is short (at most about 20 ms seen), but they came back to back and readers
  did not get in. Three pairs: waiting fell from 36 s to 27 s a run, copying game data from
  51 s to 47 s; frame rate 24.8 against 24.3.
- Waits for new memory to be mapped now run side by side (`VICTORY_MAPPED_ASIDE`, on). One
  pair showed no difference.

**All three together against all three off, three runs each:**

| | With | Without |
|---|---|---|
| Average frame rate | 24.5 fps (24.0-25.0) | 23.8 fps (23.7-23.9) |
| Frames over 100 ms | 636 | 734 |
| Frames over 250 ms | 25 | 41 |
| Time making graphics memory, per run | 33 s | 42 s |
| Time threads waited to read game memory, per run | 28 s | 37 s |

**Capping at 30 fps** (`VICTORY_FRAME_INTERVAL_MS=33.333`, `play-nvidia.ps1 -Cap30`; three runs,
against the three runs with the changes above and no cap):

| | Capped at 30 | Not capped |
|---|---|---|
| Average frame rate | 22.6 fps | 24.5 fps |
| Seconds with 27 or more frames | 37% | 38% |
| Seconds with 27 or more frames and none over 45 ms | 29% | 10% |
| Usual change in frame time from one frame to the next | 3 ms | 13 ms |

So the cap removes the unevenness of frames faster than 33 ms and lowers the average by that;
it does not make slow stretches faster. **Warning:** of the first three capped runs one ended in
a crash of the game's own code (a read through a null pointer, never seen before) and one in a
graphics card loss. Four more capped runs later that night had neither: 21.4 to 22.3 fps, with
24 to 27% of seconds steady (no uncapped run was made beside them, and all four had more long
frames than the first three). Whether the cap has to do with the crash or the loss is not
known, so it is not the default.

**Tried and not adopted:** a lower internal render size (`VICTORY_RENDER_SCALE=0.58` and `0.5`,
one run each) gained only 1 to 2 fps. `VICTORY_CARD_AWAKE=0` over four pairs: 23.4 against
23.7 fps, no gain.

## Card losses and the detail-fade fix (evening of 2026-11-30)

**Card losses.** 36 unattended runs of the opening cutscenes from a new game, about seven minutes
each, on a copy of the profile without the story save. 17 ended with the graphics card removed,
between 169 and 357 seconds after the world appeared.

- 17 of the 24 runs up to about 19:40 lost it; none of the 12 timed runs after that did. Two
  recordings with screenshots later the same evening both lost it. Why it comes and goes is not
  known.
- It happened with the normal settings and with each of these changed: a smaller output size,
  larger card buffers, a larger texture block limit, the pipeline library not mapped
  (`VICTORY_LIBRARY_MAP=0`), the card not kept awake (`VICTORY_CARD_AWAKE=0`). Runs with the haze
  correction off came only in the later, quiet stretch, as did runs with it on: it showed no
  difference.
- Windows logged no driver reset. In a lost run with fault recording on
  (`VICTORY_D3D12_DRED=faults`, diagnostics build) no bad memory access was reported.
- At the three losses for which the card's readings were logged it was at 76 C or less and under
  its power limit. Its memory runs above the
  rated speed on this PC; whether that is the reason has not been tested.
- A copy of the same program under another file name ran slower (about 23-27 ms a frame spent
  copying against 9-11), so builds are compared only under the usual name. Why is not known.

**Speed settings tried, none clearly faster:** `VICTORY_CARD_AWAKE=0`, `VICTORY_INDIRECT_BATCH=4`
(slower), `VICTORY_PORT_GUARD=1`, `VICTORY_CARD_BUFFERS_MB=512` (about 10 fps against 23).

**Detail fades (`OMSetSampleMaskX`).** The game fades between the detail levels of an object by
drawing both with complementary sample masks. The call was ignored, so both drew every pixel. A
draw under such a mask now takes a second form of its pixel program that discards the pixels the
mask leaves out (`VICTORY_SAMPLE_MASK=0`: as before).

- The game makes the call in the opening (the log says so once).
- Three timed runs with it ran at 21.7 to 23.3 fps, two without at 21.3 and 23.8; none lost the
  card. Earlier runs that seemed slower and failed sooner used a renamed program file in the bad
  stretch of the evening.
- In screenshots of the cutscenes with it on and off no difference was seen. Flickering plants or
  doubled models, which it is meant for, have not been looked for in motion.

**Texture copies larger than their destination** are now cut to what fits (`VICTORY_COPY_CLIP=0`:
as before). The case did not come up in these runs.

## Texture decoding fix and cutscene recordings (2026-11-30)

**Compressed textures were decoded wrongly.** The game streams textures through DirectStorage, part
of them packed with BCPack, which this layer unpacks on the processor. The decoder here was the
older one this fork started from. Against 1,076 test cases whose expected output comes from
Microsoft's decoder ([how they were made](bcpack.md)):

| Format | Cases | Old: exact | Old: wrong | Old: refused |
|---|---|---|---|---|
| BC1 | 49 | 24 | 0 | 25 |
| BC2 | 49 | 0 | 0 | 49 |
| BC3 | 49 | 49 | 0 | 0 |
| BC4 | 49 | 24 | 0 | 25 |
| BC5 | 49 | 49 | 0 | 0 |
| BC6H | 497 | 497 | 0 | 0 |
| BC7 | 334 | 14 | 320 | 0 |

The decoder taken from trustno1-coder/VIctory-NVIDIA gets all 1,076 exact. In a two-minute run with
both decoders side by side on the game's own requests, **2,741,308 of 4,331,776 BC7 blocks (63%)
differed**; none of the BC1 (50,869,760), BC3, BC5 or BC6H blocks did, and the old one refused no
request. The pictures have not been compared side by side.

**The opening cutscenes**, recorded whole from a new game four times (diagnostics build,
`VICTORY_HAZE=0.15`), measured over their first 390 seconds or so:

| Run | Frame clock | Average fps | Waits for effects being built | Ended |
|---|---|---|---|---|
| 1 | 60 | 20.5 | 6, 24 s in all | by the script |
| 2 | 60 | 20.3 (320 s) | 3, 12 s | graphics card lost after about 6 minutes |
| 3 | 60 | 22.6 | none | by the script |
| 4 | 30, the game's own | 20.5 | none | by the script |

- The graphics card was 80-98% busy through much of them, so they are mostly limited by it.
- The 3 to 5 second freezes are effects being built the first time; later runs have them.
- The game's own 30 fps clock (`VICTORY_FRAME_INTERVAL_MS=33.333`) was not faster; 60 stays.
- Quick montage shots showed crude stand-in characters (a boat shot in runs 1 and 3, a club shot in
  run 3). Likely their detailed models were not loaded in time; not shown. One shot of run 1 showed
  black ground under floating trees.
- The card loss: the device reported itself removed while nothing of ours was running on the card;
  Windows logged no driver reset and crash tracing was off. Two later runs with tracing on did not
  repeat it. Cause unknown.

## Memory saver and speed settings (2026-11-30)

**Memory saver on.** `VICTORY_RESIDENCY=1` against the same settings without it, two pairs of runs
from one boat view and two pairs from a new game through the prison (diagnostics build; one value
per run; frame rates over busy frame lines):

| | Without | With |
|---|---|---|
| Boat view, frames a second | 27.4, 26.6 | 28.8, 29.3 |
| Boat view, memory committed (GB) | 21.5, 21.7 | 21.3, 20.3 |
| Boat view, card memory in use (MB) | 7,151, 7,142 | 7,026, 6,873 |
| Prison, frames a second | 26.7, 27.6 | 28.0, 28.9 |
| Prison, memory committed (GB) | 22.5, 22.6 | 21.0, 21.0 |
| Prison, card memory in use (MB) | 7,024, 6,957 | 6,967, 6,828 |

On average textures arrived about as soon; in both prison runs with it the slowest 1 % took longer
(under 16 seconds against under 8). The guard and prisoners looked right in both. In one run on
2026-11-29 with it a guard wore the wrong clothes; the cause is not known. The boat view runs used a
test build that also had the texture limit change described below as not taken, on both sides.

**Speed settings with no gain.** Switched on and off during a run, from one boat view (about 37 ms a
frame): `VICTORY_ASK_SPREAD`, `VICTORY_UP_QUEUE`, `VICTORY_JOIN_BARRIERS`, `VICTORY_ASK_NORESET` and
`VICTORY_COPY_BESIDE` changed nothing; `VICTORY_LANE_CORE=1` was about 1.7 ms a frame slower. All
stay off.

## White water traced (2026-11-30)

A frame recorded while the sea drew white replays white offline. The water's colour is painted
white where a foam amount is high, and that amount comes from a map of the boats' wake foam
(512x512 texels, about 256 m around the boat). In the recorded frame that map held foam over most of
its area. **With only that map emptied in the replay, the same frame draws teal water.**

The one program that adds foam to the map is
`water_interaction_foam:CS_DisturbersContribution` (hash `1a61a99e8379f7d6`), which stamps the boats
into it. Why the map fills over such a wide area is not known.

`VICTORY_LEAVE_OUT` with that hash keeps the map empty (add it to any hashes already listed). In one
test run with it the water was clear from the start and the boat still left a wake; the run before,
without it, began with white water for about 10 seconds. Five later runs without it did not turn
white either (three of them with a trial fix since dropped), so **how often it prevents the fault is
not measured**. Cost: boats no longer stamp their foam into that map.

**Tried and not taken: more shared texture memory.** Many textures find no free part of the 2 GB
of shared blocks while driving. With 2.5 GB they were shown sooner (average 89 to 217 ms against
155 to 371 ms over four pairs of runs on the water, and 340 to 384 ms against 415 to 519 ms over
two pairs from a new game). But in the prison the card then stood near 94 % of its budget, and in
one of the two runs textures were made no larger than 256 px for 96 % of the play, which looks
blurred. The limit stays at 2 GB.

## Sky flashes from running out of descriptor slots (2026-11-30)

Recordings of every frame while the boat crashed into the shore showed faults that last one frame:
the sky solid black or without clouds, and the whole picture tinted pink or darker. With the
timing shortcuts off and the camera still among trees, the sky changed between clouds, none and
black from one frame to the next.

**Cause of the sky faults.** This card takes view heaps of at most 1,000,000 slots (tested: one
more is refused), and 262,144 of them are kept for descriptor tables made afresh. Crowded views ran
out: hundreds of tables were refused in a few seconds and their draws skipped. Every bad sky frame
checked, in two recordings, fell in such a stretch.

**Fix.** A table that finds no free slots now waits for the submissions in the air to finish,
which gives their slots back, and tries again (`VICTORY_SLOT_WAIT=0`: skipped as before). In one
crash run: about 256 waits, 241 of them then found slots, 4.5 s waited in all, no one-frame change
of the whole picture, no hang, 22.3 fps. The run without it did not run short, so it is not a
direct comparison. The pink tint is not explained and did not fall in such stretches.

**Also:** textures now shrink to 256 pixels only from four points over the refusal line, as the
player saw pixelation; **every scripted boat run before 2026-11-29 22:30 held only the stick, not
the throttle**, so the boat drifted: the boat frame rates and "white water did not come back" from
those runs say nothing about a moving boat.

## Correction: a ported fix caused black skin (2026-11-29)

The log counts, for the steps that assemble a character's skin and clothing, how many sample a
texture that is not shown yet.

| Test runs | Steps reading a missing texture |
|---|---|
| Before the texture upload ports below | mostly 0 to 2%, a few up to 7% |
| Every run with them on | 19 to 68% (486 of 1,045 in the longer play) |
| Five boat runs with `VICTORY_SHOW_UPLOADED=0` | **0 of 768** |

So holding a slot until its texture's first upload had run (`VICTORY_SHOW_UPLOADED`) broke skin
assembly, which reads such slots. It is now off unless set to 1. The statements here that the four
ports showed no new fault were wrong: the count was there and was not looked at. The black skin in
the longer play below came mainly from this, not only from the full card. The other three changes
stay on.

## Smaller textures before refusals, and a longer play (2026-11-29)

**The play.** About 18 minutes from a Chapter 1 save (release build, RTX 4060 Ti 8 GB), through the
boat into the swamp until the character died. The player saw: skin and legs drawn black, black walls
and tyres, faulty textures through the binoculars, a lower frame rate (median 20 fps in the busy
lines), spells of "not responding", and water near the boat drawn solid white.

**What the log showed**

- The card was out of texture room: "room for new textures: no" in 95 of 197 memory lines, the 2 GB
  of shared blocks nearly full, 6.3 of 6.9 GB in use.
- 486 of 1,045 steps that assemble a character's skin read a texture that was not there.
- 23 stalls of more than a second, 86 seconds in all, the longest about 5; most while graphics
  programs were built for the first time (457 in the play). They are kept for later launches.
- The processor's preparation took 23 to 34 ms of frames of 38 to 59 ms (medians by load).

**A cause of the black surfaces, fixed.** Textures were refused from 90% of the budget but made
smaller only from 92%, so refusals held the card under 92% and full-size textures kept being
refused (84 of the 95 lines stood at 90 to 92%). They are now made no larger than 512 pixels from
85% and 256 from 90%, and grow back three points lower. `VICTORY_TEXTURE_SHRINK=0` is the old way.

| Chapter 1 boat start, 330 s, one run each | Before | With the change |
|---|---|---|
| Askings on a full card that no free part of a block could take | 23,869 | 8,824 |
| Skin assembly steps that read a missing texture | 83 of 164 | 36 of 128 |
| Texture shown after (mean) | 263 ms | 170 ms |
| Median frame rate | 26.8 | 26.0 |

Some blur in crowded places is the price; the size limit changed 16 times in six minutes in one
run. **The swamp was not reached by the test runs**, so whether the black surfaces seen there are
gone is not known.

**White water, cause unknown.** In two test runs it covered the near water as the boat drive began
and cleared after about ten seconds; one of them was a run from before the texture upload fixes described below.
Leaving out the two water-light programs (`5dc3b25986622949`, `6f225b641c5b0708`) turned the water
dark blue, which looks wrong, and the one run did not show whether it stops the white.

## Texture upload and second-view fixes (2026-11-29)

Four changes against wrong, noisy or black textures:

1. **A slot waits for its texture's first upload** (`VICTORY_SHOW_UPLOADED`; **later turned off**,
   [see the correction](#correction-a-ported-fix-caused-black-skin-2026-11-29)). Before, a draw
   could read a texture whose contents had not arrived, and find what its memory held before. From
   [miranda](https://github.com/OBERON-gg/miranda), whose author saw speckled walls from it.
2. **The list that copies into a texture keeps its own upload** (`VICTORY_WRITER_UPLOAD`, on).
   That upload fills what the copy leaves alone; it was being left out. From miranda.
3. **Copies reach second views** (`VICTORY_PLACED_COPIED`, on). The game copies into a texture and
   has a view of another block format over the same memory; that view's texture was filled from the
   game's memory, which the copy never reached. A temporary log in one run from a new game found
   about 20 clear pairs (a BC3 texture of 1024x1024 with a BC7 view over it among them). After an
   idea in trustno1-coder/VIctory-NVIDIA, rewritten smaller.
4. **Partly loaded textures are read again after a write** (`VICTORY_PARTIAL_WRITTEN=1`), instead of
   up to 30 frames later. From the same fork, by way of miranda.

**Test, all four on, one run each** (diagnostics build, from a new game to the day room, then the
boat from a Chapter 1 save):

| Run | Median fps | Texture shown after (mean) | Slots held for an upload | Shown without one after all |
|---|---|---|---|---|
| New game to the day room | 27.8 | 506 ms | 30,198 | 769 |
| Boat | 28.0 | 163 ms | 28,151 | 431 |

Neither run crashed, and 8 to 9 second views received copies in each. Overviews of the screenshots
showed no new fault. The case of change 2 did not come up. **Whether black or noisy textures and
faces are gone has not been judged by eye**, and no change was tested alone. 499 graphics tests and
the replay test pass; five tests of the upload check, run on the card with their settings, fail the
same way with and without these changes.

## Texture speed, memory and the haze fix (2026-11-29)

**Haze that spares the sky.** The image `VICTORY_HAZE` thins also holds the sky's and clouds'
light. The pass now reads the distance along the view that the gathering program marches to (the
second channel of its two-channel float texture) and keeps the setting's share where
the view ends within 40 m, all of the light from 120 m on, rising between the two. In test runs the
day room was clear, the boat's clouds bright and the sky through the cell window kept.

**Textures.** Giving every texture memory of its own (`VICTORY_TEXTURE_POOL=0`, recommended here
for a few hours) made textures show late. On this PC making one takes about 0.2 to 0.3 ms, making
it resident about 0.27 ms and waiting until it is mapped about 0.12 ms; a piece of a shared block
takes about 0.005 ms. Without a limit the blocks grew to about 4 GB,
up to half of it empty, and the card stood over its budget. `VICTORY_POOL_CAP_MB` limits them; textures that fit in none get memory of
their own.

| From a new game to the day room | Texture shown after (mean) | Memory log lines over budget | Lines with room for new textures |
|---|---|---|---|
| Blocks, no limit | 169 ms | 109 of 119 | 7 of 119 |
| No blocks | 2,154 ms | 0 of 58 | 49 of 58 |
| Limit 3,072 MB | 267 ms | 0 of 61 | 15 of 61 |
| **Limit 2,048 MB** | **484 ms** | **0 of 56** | **49 of 56** |

| Boat from a Chapter 1 save | Texture shown after (mean) | Frame rate |
|---|---|---|
| Blocks, no limit | 62 ms | 25.8 fps |
| Limit 3,072 MB | 157 ms | 28.2 fps |
| **Limit 2,048 MB** | **135 ms** | **26.3 fps** |

"Texture shown after" counts textures whose memory was already there when the game asked for them.
One run each line; frame rates differ by a few percent between identical runs. Whether black or late
textures show less often on screen has not been judged by eye.

**Memory on open water**, one or two runs each: with blocks 25.9 and 27.1 fps, 23.3 GB committed,
card at 7.2 GB; without blocks 28.3 fps, 21.7 GB, 6.2 GB; without blocks and with the memory saver
(`VICTORY_RESIDENCY=1`) 29.0 and 29.5 fps, 21.3 GB, 6.1 GB. In the one prison run with the saver the
guard wore yellow trousers and a dark vest instead of the grey uniform; a repeat without it looked
normal. The saver is left off.

**From other forks.** Two changes from
[trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) are in the code,
both off: late-write learning for card steps (about a quarter slower here) and waiting for skinned
pipelines. Its larger default of temporary descriptor slots on capped cards was **not** taken: this
title uses view slots up to 737,855, which that default would cut off.

**Seen, not explained:** packages in a car boot drawn solid black in the first frames after a scene
change, while thousands of textures still waited for the game's own loading.

## Into Chapter 1 (2026-11-29)

Two long test runs from a new game (diagnostics build, keys scripted and checked against
screenshots) went through the day room and the interview into the robbery flashback; the second
played the whole prologue and drove the boat in Chapter 1. The water, the boat's wake, a bridge
and the corner map drew properly, at about 21 to 28 fps. No shader or pipeline failed that had not
before. The robbery ran at only 6 to 12 fps for the few minutes the second run stayed in it. That
second run had the reflection stand-in switched off, to compare.

**What the player saw in it, and why**

- **Clouds far too dark** (fixed later that day, [see above](#texture-speed-memory-and-the-haze-fix-2026-11-29)). Cause: `VICTORY_HAZE`. The image it thins also holds the light of the
  sky: in a recorded frame the sky's texels held 4 to 6 where the dim cell's held under 0.01, and
  at 0.15 they were cut to 15%. A run without it drew bright clouds. **It was not
  recommended until that fix**; without the setting the day room's brown haze returns.
- **Wet-looking floors and glowing eyes, glasses and lamps.** These came with the reflection
  stand-in off; the same places with it on looked normal. Keep `VICTORY_AMBIENT_SPECULAR=1`.
- **Textures popping in and choppy cutscenes.** The card stood over its memory budget for most of
  the prologue, with 1.4 to 2 GB reserved in texture blocks and empty, and new textures were
  refused. The screenshots the test build saves every few seconds probably added to the
  choppiness.

| From a new game to the day room | Memory log lines over budget | Lines with room for new textures | Median fps |
|---|---|---|---|
| Shared texture blocks on | 109 of 119 (by 380 MB on average) | 7 of 119 | 27.3 |
| `VICTORY_TEXTURE_POOL=0` | 0 of 58 | 49 of 58 | 26.8 |

One run each, and the first ran longer. From a Chapter 1 save, both ways stayed within budget at
the same speed. Whether the pop-in is gone has not been judged by eye.

**Another fault:** at one scene change in the second long run, temporary descriptor slots ran out
and about 370 draws a frame were skipped for some 7 seconds. It did not happen at the same place
in the first. Not fixed.

## Black walls in some launches (2026-11-29)

In 4 of about 60 test runs, the cell walls, the window frame and the bunk were drawn black from
start to end. **Cause found and fixed.**

- Frames recorded from a black run and a good one were replayed. The draw that writes the wall's
  surface colour wrote near black, (2, 2, 2) of 255, where the good run had (179, 176, 169).
- Tinted surfaces take their colour from palettes: textures one row high, of a few kilobytes,
  which the shader picks by slot number. In the black run the wall's slot was empty. With a
  palette put into it in the replay, the wall had its colour.
- On a full card with `VICTORY_SMALL_TEXTURE_KB=0` (the setting recommended below, against a
  stutter), a new texture is only made if it fits a free part of a texture block, and those
  blocks take 2D textures only. A palette first asked for after the card had filled was held for
  the whole run.
- **Fix:** textures of 64 KB or less are now made on a full card whatever that setting says
  (`VICTORY_TINY_TEXTURE_KB`, 0 turns it off).

| Recorded frame | One-row palettes never loaded | Wall-type materials without a colour |
|---|---|---|
| Before, a run that looked right | about 900 | 60 |
| Before, a black run | about 1,200 | 242 |
| With the fix | 0 | 1 |

One recording each. Frame rates from the same view, one figure per run:

| Build | With the fix | Switched off |
|---|---|---|
| Diagnostics | 27.5, 26.0 fps | 27.8, 27.6 fps (one of these two runs drew black walls) |
| Normal | 25.9, 26.6 fps | 26.9 fps |

No stall and no clear cost; a cost of about 1 fps could be hidden in that spread. The runs with
the fix are too few to show that black walls cannot come back, and whether it cures other black
objects has not been checked. Some other small textures are still left unloaded, with the fix and
without; not looked into.

## Night of 2026-11-28 to 29

Test walks from the cell to the day room and past it, diagnostics build unless said. Single
runs; speed differences of a few frames a second may be noise.

**Wave64 programs on 32 lanes.** With the rewrite of
[pull request 1504](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1504), each host lane
runs two console lanes. Of the title's shaders 195 do not translate (198 before), the two compute
programs the driver refused now build, and the shader tests pass (361, none failing). The
exact form is slow to build: two shadow programs and one lighting program took the driver
21 to 41 s the first time. A frame now waits at most 12 s for compute pipelines, one under way
included, so a first run does not trip the game's 30 s freeze limit; their dispatches are left
out until they are built. In a first walk three pipelines passed that wait and the game went on.

One change from the other fork was left out (the guard around loops reached with no lane left):
without that fork's later fallback it made five working programs, among them the cascaded shadow
classification, ask for 64 lanes again. Its follow-up for pixel reads in divergent branches was
needed with the lane rules: without it 5,785 shaders did not translate.

**One-frame black textures.** Recording every presented frame showed a table, a poster and once a
character's whole shirt black for a single frame. The title moves textures about as it streams,
and on a full card the slot was blanked until the new copy existed. A moved or resized texture's
old copy now stays for up to two frames. In one recording each: 109 blinking blocks against
123 to 335 without it, and the table and door did not blink.

**A full card and large textures.** With 4 MB texture blocks, textures over 2 MB never fit the
free parts of blocks: 72,000 to 112,000 requests in a walk, among them layered 512x512 sets that
may be wall grime. With 16 MB blocks none were turned away, a walk ran at 28.0 fps against 24.9,
and the walls past the day room were drawn properly. Ragged black strips on those walls were
seen once with 4 MB blocks and did not appear in a second such run, so the link is not proven.

**Still seen:** a soft shadow thrown across the cell ceiling for one frame, and flicker on walls
while the camera moves.

The normal build (no diagnostics) with all of the above then ran a seven-minute scripted walk
with no crash and no refused pipeline.

Three texture layout fixes were added afterwards (pull requests 892, 902 and 903). One walk with
them ran at 26.5 fps with nothing new seen, and the one warning about a texture that could not
be tiled on read-back did not appear.

Then byte and halfword loads from constant buffers (pull request 1285): 361 shader tests pass,
the same 195 shaders do not translate, and one walk ran at 27.4 fps with nothing new seen.

## Brown haze in the day room (2026-11-28)

**Correction, 2026-11-29:** the setting described here also darkens the sky and clouds by the same
share, which went unnoticed in the indoor views it was tuned on. See
[into Chapter 1](#into-chapter-1-2026-11-29).

The day room is drawn under a brown veil, with the people near the camera almost black. Footage
of the game running natively shows clear air there: teal walls, orange uniforms, a sharp
corridor behind the bars.

Found by recording one frame there and replaying it with parts changed (the recording holds game
data and is not published):

| Step of the frame | Program | What it does here |
|---|---|---|
| Gather | `CS_Gather_Classified_*` | adds up the fog's light along each view ray, at half size. **The haze's colour is made here** |
| Blend | `CS_ReconstructRaymarchClassified*` | mixes it with earlier frames |
| Apply | `CS_ApplyCombinedDeferred` | puts it on the picture |

- At the traced spots the picture is close to black before the last step, and nearly all their
  colour comes from the fog.
- `VICTORY_AMBIENT_AIR`, the limit meant for this veil, acts on the volume of
  `CS_AccumulateLocalLightInscatteringVolume`. Wiping that volume changed no pixel of the replayed
  frame by more than 2 of 255, so it cannot cure this veil (an older note,
  [fork-ray-tracing.md](fork-ray-tracing.md), says the veil stays with it).
- Replaying the frame without the fog's light gave a clear corridor and teal walls, with shadows
  near black, darker than the native game. That is with the fog removed entirely, not weakened
  (measurements below).
- Likely cause, not proven: without ray tracing the light probes hold the sky's light indoors.

**`VICTORY_HAZE=<0 to 1>`** (off unless set) keeps that share of the gathered light. At
`VICTORY_HAZE=0.15` the cell, the doorway, the hallway and the day room are drawn with the veil
mostly gone and colours closer to the native footage. Raising the light stand-in
(`VICTORY_AMBIENT` from 0.8 to 1.5) barely changed the picture.

**Correction:** earlier versions of these pages said the shadows were darker than the native
game's. That was judged by eye, and measuring does not support it. Brightness of whole pictures
from footage of the native game and from test screenshots (0-255; the median is the middle
pixel). The camera positions are only roughly alike, so read this loosely:

| Day room | Darkest 5% | Median | Brightest 5% |
|---|---|---|---|
| Native, seen from the entrance | 3 | 15-17 | 94-110 |
| Native, by the phones | 9-10 | 35-37 | 107-121 |
| Here, `VICTORY_HAZE=0.07` (one walk) | 4-5 | 20-27 | 65-74 |
| Here, `VICTORY_HAZE=0.15` | 6-13 | 22-26 | 68-81 |
| Here, haze not reduced | 20-25 | 44-46 | 107-125 |

With the haze reduced, the dark and middle tones fall within or near the native range, and the
brightest areas measure dimmer. The numbers do not show which of 0.07 and 0.15 is closer. The
hallway measured close to the footage at 0.15.

### Driver resets in test runs (correction, 2026-11-28)

An earlier version of this page blamed two graphics driver resets on the first version of the
haze setting. **That was wrong.** Six more followed with later versions, and the cause was in
the timed screenshots that unattended runs take (`VICTORY_CAPTURE_EVERY_S`, diagnostics
builds):

- Each frame asked twice whether it was due for a screenshot: once to decide whether to wait for
  the card, once to decide whether to copy the picture.
- When the interval ran out between the two, the copy went into work that was not waited for.
  The picture was saved at once, before the card had drawn into it, and its memory was freed.
- The card then wrote into freed memory, and the driver reset.

All 8 resets in the logs happened in runs with timed screenshots, and each of those runs saved a
nearly empty picture just before. Windows' crash data, recorded for one of them, shows the card
stopping at a texture copy, with a fault in freed memory. The question is now asked once per
frame.

The haze setting still moves the fog's image to a writable state before changing it, and back,
which is needed in any case:

| Version | Where it acts | Haze |
|---|---|---|
| First | after the lamps' light, whatever the image's state | thinned |
| Waiting for the game's barrier | never ran: this title changes states elsewhere | no effect |
| First, skipped when not writable | the log showed it skipping in every walk | thinned only part of the time |
| **Now** | before the first program that reads the image (`CS_ReconstructRaymarch*`), moving it to a writable state and back | thinned in every picture |

## Grainy dark patches on clothes (2026-11-28)

A recorded hallway frame shows soft dark patches with grainy edges on a guard's trousers and on
a person behind a window. Replaying it, the darkness is set where the surface is lit, and the
patches sit where a body would shade itself. The grain is probably noise from soft shadows on
moving characters that the game's own smoothing over frames does not remove. That is not
proven, and the characters' motion data was not checked. Nothing was changed.

## Fifteen later fixes (2026-11-28, evening)

Ported from the main branch of trustno1-coder/VIctory-NVIDIA at `d4b5d517`
([CREDITS](../CREDITS.md#added-after-the-first-version)). What their authors say they cure,
**not confirmed here**: black far buildings, stretched slabs on vehicles, a repeating ground
texture by water, faces drawn as eyes and teeth only, and several 32-lane shader faults.

- Tests: 329 shader tests pass with the same 3 old failures; graphics, system and format tests
  pass; the same 198 of 25,787 shaders do not translate.
- A walk with the usual settings (no `VICTORY_HAZE`) went from the cell to the day room with
  no crash and no new fault seen, mostly at 26-31 fps.
- **Left out:** a sixteenth (a dispatch waits for its compute pipeline until it is made) froze
  the game while loading after the shader update, until the title's own freeze detector ended
  it: pipelines take seconds each here at first.
- After such an update the game builds its pipelines for about ten minutes, and two runs ran
  out of memory meanwhile. With `VICTORY_PIPELINE_WORKERS=3` they finished.

## Newer fixes from other forks (2026-11-28)

Six more pull requests of trustno1-coder/VIctory-NVIDIA were ported
([CREDITS](../CREDITS.md#added-after-the-first-version)). From the same view at the window the
build with them gave 27.5 and 28.9 fps against 27.0 and 28.1 before: **no measurable speed
change**. One further pull request (845) passed its own tests but made 5,587 of the game's
25,787 shaders fail to translate, so it is left out: count the shaders after porting.

An earlier comparison that showed 31 against 26 fps was wrong: the runs ended in different
places.

## Empty space in texture blocks (2026-11-28)

The new card memory line showed why textures were turned away: the blocks textures are packed
into took about 4 GB, with **2.1-2.3 GB of that empty**, while no new texture was let in.

Test runs without a player (scripted keys: skip the cutscene, walk to the cell door, follow the
guard to the day room). Same view at the window for the first table, test (diagnostics) build:

| Setup | fps | Texture data held | Picture |
|---|---|---|---|
| Before (16 MB blocks) | 21.9, 22.8 | 1.8 GB | dark red uniform, black walls |
| 4 MB blocks | 22.6 | 1.8 GB | the same faults |
| Block fill (`VICTORY_BLOCK_FILL=1`) | 23.2, 23.0 | 2.1 GB | uniform orange, walls drawn |
| **Block fill and 4 MB blocks** | 21.9 | 2.1 GB | the best picture, card within its budget |

Normal build, same window view:

| Setup | fps |
|---|---|
| Block fill and 4 MB blocks | 24.3, 24.9 |
| ...and fast writes (`VICTORY_WC_NO_BACK=1`, from 1 MB) | **27.9, 27.2** |
| ...at 1280x720 output instead of fast writes | 25.9 |
| Previous settings | 24.3, 23.1 |

Scripted walk, normal build, 90-215 s: **28.6 fps** with block fill, 4 MB blocks and fast
writes, against **23.2** with the previous settings. One run each; no errors. Screenshots of the
walk with fast writes matched the runs without it.

Still seen: an occasional stretched triangle. None of these runs froze, but each had to be ended
by force at the end, as the window did not close within 30 seconds of being asked.

Fixes ported the same night from open pull requests of
[trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) (see
[CREDITS](../CREDITS.md#added-after-the-first-version)); their own effect was not measured.
One earlier claim made while testing, that block fill alone was 16% faster, was wrong: the runs
ended in different places.

## Black and dark red surfaces: a full card (2026-11-28)

**The main cause found so far: the 8 GB card runs out of room, and textures that do not fit
leave their surfaces black or wrong.**

- A recorded frame showed why uniforms came out dark red and shiny: the shirt's pixel program
  read a slot of the game's view heap that held an empty view, for all of its material layers.
  Replaying the frame with that slot filled from the one beside it drew the uniforms orange.
  Which textures end up missing differs from launch to launch.
- Replaying that frame first lost the graphics device: the replay made its resources with the
  host's "created not resident" heap flag and never made them resident. Fixed.
- A later run limited the card's copies of the game's buffers to 256 MB, from 4 MB up
  (`VICTORY_CARD_BUFFERS_MB=256`, `VICTORY_CARD_BUFFERS_MIN_KB=4096`,
  `VICTORY_D3D12_BACKGROUND=0`, taken from VIctory-Hydra's 4 GB profile). The table, walls,
  faces and orange uniforms in the player's screenshot were drawn properly.

| Same build, busy scenes | Usual settings | 256 MB of buffer copies |
|---|---|---|
| Speed | about 19 fps | **about 5.5 fps** |
| Texture data uploaded | 2,299 MB | 3,827 MB |
| Loaded textures refreshed on a full card (a log count) | 27,500 | 3,500 |
| Buffer copies turned down | 69 | 0 |

One run each, a few minutes long. The limit is not usable for play: every frame waited about
120 ms for the card. What is wanted is the same room without that cost; not found yet.

Still open in that run: **multicolour speckled patches** on some wall decorations and objects,
**spikes of broken geometry** that flicker, and speed.

### Other changes since the last update

- **Water.** Compute programs for water and the underwater view asked for 64-lane waves, which
  this driver refuses. They are now translated for 32-lane waves, with the related fixes from
  other forks. Programs without a host pipeline fell from 6 to 3. No underwater scene has
  been tried.
- A texture upload could overwrite what the game's skin and clothing assembly had just written,
  depending on thread timing. Fixed from an open pull request; on its own it did not cure the
  faults above.
- Two speed changes (smaller jobs for the descriptor records; leaving out a decal clean-up
  program) showed **no clear gain**: about 50 ms a frame against 56, with fewer draws.
- Textures cut from free parts of memory blocks on a full card are in the code but **off**
  (`VICTORY_BLOCK_FILL=1` turns them on): the one run with them froze while the world loaded,
  with another game also running, so the cause is not known.
- The log now has a card memory line every few seconds, to see what takes the room.

## Latest tests (later on 2026-11-27)

These runs used further fixes, added to this repository on 2026-11-28 (sources in
[CREDITS.md](../CREDITS.md#added-after-the-first-version)).
All at 1920x1080, Series S profile, with `VICTORY_AMBIENT_AIR=1.4`.

| Setup | Average fps | Average frame | What the player's screenshots showed |
|---|---|---|---|
| Early depth fix, three small fixes, `VICTORY_PLACED_ORDER=1` | **21.7** | 46 ms | black table and hands, dark blotches on clothes |
| ...plus the reflection stand-in, heat-haze pass left out, view cleanup | 19.8 | 50 ms | dark blotches, one large smear in a corridor |
| The same with the reflection stand-in and haze skip off | 19.6 | 51 ms | pink, wet-looking patches; near-black faces |
| Both on, plus `VICTORY_LEVELS_ON_DEMAND=1` and `VICTORY_RESIDENCY=1` | 19.3 | 52 ms | **much worse**: black doors, posters, faces and guard |

- With `VICTORY_PLACED_ORDER=1`, "submissions refused and waited" fell from about 0.34 a
  frame to 0.00-0.05.
- The reflection stand-in and the haze skip showed no consistent speed cost: runs differ by
  about 10% on their own.
- The pink "wet" look is likely the sky reflected onto indoor surfaces where traced rays find
  nothing, which the stand-in replaces. One run each way, so not proven. The earlier suspects
  below may not be the cause.
- The windows into rooms looked clean in the screenshots after the early depth fix; this has
  not been confirmed against the same views.

## Black and missing textures

**Update, 2026-11-28:** see [a full card](#black-and-dark-red-surfaces-a-full-card-2026-11-28).

Where it stood on 2026-11-27: **much better than before, not solved.** Cell furniture, doors, posters and
characters are usually drawn properly now; some faces, a guard's uniform or a window surround
still come out black in places.

Causes found so far:

- **The card runs out of room on 8 GB.** It sits at its budget (about 6.8-7.1 GB) and thousands
  of textures wait. Past a floor of up to 2 GB of textures, no new one is queued once 96% of
  the budget is in use. Late in two runs about 1.6 GB of the blocks that textures are packed
  into held no texture, with the card past that line.
- **Skin and clothing are assembled before some of their textures are visible.** The log's
  `sampled_wrong_so_far` counts this: 61-67 in earlier runs, 13 in one run of the fourth setup below,
  where a black face and a black guard uniform were seen. **Still open.** A local change that
  showed those textures at once brought the count to 0-3 but did not give a correct picture and
  has been removed (see below).
- **A texture refused once stayed black for the whole run.** It is now tried again. No texture
  was refused in the runs measured since, so the effect has not been shown.

Settings, from runs that went wrong:

- Keep card copies of the game's buffers at 1 GB (`VICTORY_CARD_BUFFERS_MB=1024`). At 512 MB
  every frame waited about 54 ms for the card.
- Letting small textures onto a full card (`VICTORY_SMALL_TEXTURE_KB`) made busy frames wait
  30-40 ms for the game's memory remaps, against 0-3 ms without it. **Left off**
  (`VICTORY_SMALL_TEXTURE_KB=0`). **Correction, 2026-11-29:** on its own this setting also kept
  colour palettes from loading, which drew walls black in some launches. Textures of 64 KB or less
  are now loaded in spite of it ([black walls](#black-walls-in-some-launches-2026-11-29)).
- `VICTORY_LEVELS_ON_DEMAND=1` switches off the shrinking of large textures. In its one run,
  34 GB of texture data was uploaded (5.5 GB in the run before) and far more surfaces were
  black. **Leave it off.**
- A 512-pixel texture limit (`VICTORY_TEXTURE_MAX=512`) helped textures fit but blurred the
  loading screens. Without it the build shrinks textures as the card fills (1024, then 512,
  then 256 pixels), which can look slightly blurry.
- A gray stand-in for textures not loaded yet is off: it did not cause the fault below, and
  its own effect was not judged.

## Dark red, shiny clothes and broken walls

**Update, 2026-11-28:** the dark red uniforms come from textures missing from their slots, and
were gone in the run that gave textures more room
([a full card](#black-and-dark-red-surfaces-a-full-card-2026-11-28)). What follows is how it
looked before that was known.

Orange uniforms come out dark red with white shiny patches, and in some runs the walls of the
cell and corridor are mostly dark or garbled.

- It differs from launch to launch, with identical settings: one run was clean and the next,
  on the same setup, showed both faults.
- It showed in four of the six runs with a known picture since the later texture changes. It
  was not clearly seen in the five runs before them (a pink, wet look once), though wet-looking
  clothes were reported earlier too.
- An earlier version of this page blamed a local change that showed the assembly's textures at
  once. **That was wrong, or at least not the whole cause:** the faults came back without it.
- Single runs cannot settle which change matters, and no counter in the logs separates the good
  runs from the bad ones.

## Later runs with the texture changes

Same machine, 1920x1080, Series S profile. Each row is one run of 3-6 minutes; these use code
added to this repository on 2026-11-28. The fourth setup was clean once and broken once.

| Setup | Average fps | Average frame | What was seen |
|---|---|---|---|
| Textures at most 512 px, 512 MB of buffer copies, 4 MB texture blocks, gray stand-in | 8.1 | 124 ms | black surfaces largely gone; red shiny uniforms; blurry loading screen |
| Buffer copies back to 1 GB, no texture limit, no gray | 14.2 | 70 ms | textures fine; uniforms still red; long stalls |
| Two shader fixes removed; show-at-once change, raw view clamp and moved-texture check off; haze pass running again | 13.1 | 76 ms | uniforms orange; stalls remain |
| The same, small textures no longer let onto a full card | **21.4** | 47 ms | stalls gone; some black faces and a black guard back |
| The same, plus showing the assembly's textures at once | 16.0 | 63 ms | garbled walls, black face; change removed |
| The fourth setup again, rebuilt without that change | 18.9 | 53 ms | red shiny clothes and broken corridor walls |

## Warping shape in the corridor

A large, striped, stair-like shape hangs beside a cell door in the corridor. It was seen in
early runs too, comes and goes, and is not solved. Finding the draw behind it needs a captured
frame.

## Runs

"Defaults" are the settings in [NVIDIA.md](../NVIDIA.md#settings-used) with a full
link-time optimized, native-CPU build.

| Setup | Average fps | Average frame | Broken shapes ("spazzing") | Other faults seen |
|---|---|---|---|---|
| Defaults | **19.8** | 51 ms | present | some black skin and surfaces |
| Defaults at 1280x720 output | 19.8 | 51 ms | present | smeared, speckled edges on characters in front of windows |
| Safe set (`play.ps1`'s) | 18.6 | 54 ms | weaker, still present | blotches on clothing |
| Safe set, `VICTORY_RELAY=1` | 14.2 | 70 ms | present | wet-looking clothes |
| `VICTORY_CARD_STEPS=0` | 15.3 | 66 ms | present | black patches on walls |
| Safe set, `VICTORY_RELAY=0`, `VICTORY_CARD_STEPS=0` | 8.6 | 116 ms | **not seen** | large black wall patches |
| Profile-guided build | 19.1 | 52 ms | present | wet-looking clothes, black skin, more stalls |
| Profile-guided build, `VICTORY_CARD_BUFFERS_MIN_KB=1024` | 15.0 | 67 ms | reported weaker | black skin |
| `VICTORY_CARD_STEPS=1` (earlier settings, small card buffers 64 KB) | 16.0 | 62 ms | present | none new |

## Broken shapes

- Not seen only in the one run with the safe set, the relay off and card steps off, at less
  than half the speed.
- The safe set alone made them weaker at almost no cost in speed.
- Card steps off alone did not remove them, nor did the relay's first stage.
- So they depend on how much the processor and the card work ahead of each other. Which part
  is not known. Because card steps need the relay, the clean run is largely "safe set plus
  relay off".

## Wet-looking clothes and black skin

- Seen in some launches and not others, with both the ordinary and the profile-guided build.
  An earlier guess that the profile-guided build caused them was wrong.
- They did not follow the log's counts of textures short of room or waiting.
- Suspects, neither shown: the hand-merged skin bake fix (its `sampled_wrong_so_far` count
  does not stay at zero as it does upstream), and `VICTORY_TEXTURE_NO_WAIT=0`, both new when
  these reports began.
- Video memory was close to its budget (6.6 of 6.8 GB in the in-game overlay), so textures
  missing for lack of room may add to it.

## Windows and other see-through surfaces

- Characters in front of window panes are drawn with smeared, speckled or see-through patches.
- [victory-fork PR 907](https://github.com/fxceless/victory-fork/pull/907) describes such a fault
  (the console tests depth before certain pixel programs run, and the translation did not) and
  fixes it. It is in this repository since 2026-11-28 (see Latest tests); the speckled patches near
  windows and posters are not shown to be gone. Its comments include one report of a hard system crash on Windows 10 with another card
  and driver; none happened here.

## Speed

Busy scenes (over 3,000 draws), medians per frame:

| | 1920x1080 | 1280x720 | 30 fps needs |
|---|---|---|---|
| Whole frame | 49 ms | 46 ms | 33 ms |
| Submitting thread at work | 46 ms | 44 ms | under 33 ms |
| Card at work | about 43 ms | about 33 ms | under 33 ms |

- At 1080p the processor and the card are both over a 30 fps frame. At 720p the card is about
  at it and the processor is well over: the average did not rise (19.8 fps at both). Settings
  alone are not expected to reach 30 fps here.
- A profile-guided build showed no clear gain.
- Keeping only buffers from 1 MB in card memory made each frame wait about 25 ms for the
  card.
- `VICTORY_CARD_STEPS` at 0 or 1 made each frame wait about 22-33 ms for the card.

## Fixed here

- Characters' mouths move (16-bit buffer accesses keep their bits).
- Speckled skin on arms is gone (skin bake textures uploaded first, with changed settings).
