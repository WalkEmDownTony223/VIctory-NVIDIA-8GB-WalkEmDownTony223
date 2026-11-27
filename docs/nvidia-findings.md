# Findings on an RTX 4060 Ti 8 GB (2026-11-27)

What has been measured and seen on one PC, running the opening prison section at 1920x1080
output on the Series S profile unless said. Test machine: see the
[README](../README.md#test-machine).

**How much to trust this:** each setup was run once, for a few minutes, over a similar but
not identical path. Speed figures come from the log. Picture faults are what the player saw.
Faults that come and go need more runs than this to settle.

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
  fixes it. It is **not applied here yet**. Its comments include one report of a hard system
  crash on Windows 10 with another card and driver.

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
