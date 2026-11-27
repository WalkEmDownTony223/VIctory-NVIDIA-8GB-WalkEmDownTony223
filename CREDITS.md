# Credits for the NVIDIA fork

This fork is mostly other people's work. The credits of the projects it builds on stay in
the [original project's README](docs/README-Belobug-AMD.md#credits). Licence: GPL-3.0-or-later, as VIctory ([LICENSE](LICENSE)).

## Base

- [VIctory](https://github.com/Marvisak/VIctory) by Marvisak and its contributors.
- [Belobug/VIctory-Belobug-AMD](https://github.com/Belobug/VIctory-Belobug-AMD) at
  `4eb6cfd`, by Belobug and the people it credits, including the keyboard and mouse
  controls it carries.

## Code added on top

| Source | By | What |
|---|---|---|
| [VIctory-IOptimized, commit 0240106](https://github.com/robtacconelli/VIctory-IOptimized/commit/0240106) | robtacconelli, porting from the cool_fox low-VRAM work | 8 GB memory changes |
| [VIctory-Belobug-AMD PR 578](https://github.com/Belobug/VIctory-Belobug-AMD/pull/578) | pr0vId3nce | 16-bit buffer accesses keep their bits |
| [victory-fork PR 927](https://github.com/fxceless/victory-fork/pull/927) | tippythetaidum | the original of that 16-bit fix |
| [VIctory-Belobug-AMD PR 577](https://github.com/Belobug/VIctory-Belobug-AMD/pull/577) | pr0vId3nce | one more compute program on 32-lane hosts |
| [VIctory-7900XTX PR 431](https://github.com/avatarmanz/VIctory-7900XTX/pull/431) | LeonardoS11, crediting ScarlettPort | instruction decoding and format size |
| [victory-fork PR 1264](https://github.com/fxceless/victory-fork/pull/1264) | UwUCammie | skin bake textures uploaded before the bake |

## In testing, not yet in this repository's code

Applied locally on 2026-11-27 and still being judged ([findings](docs/nvidia-findings.md)).

| Source | By | What |
|---|---|---|
| [victory-fork PR 907](https://github.com/fxceless/victory-fork/pull/907) | SpaghettiMaster545 | pixel programs the console depth-tests first declare early depth |
| BC7 rotation fix, by way of [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) | fxceless | BC7 rotation only in modes 4 and 5 |
| Helper thread priority, by the same way | Indy2l | the submitting thread's helpers run at its priority |
| [victory-fork PR 1324](https://github.com/fxceless/victory-fork/pull/1324), by the same way, adapted by hand | wike1701 | descriptor slots given back only to their own heap |
| [readmet3xt-lab/foxhound](https://github.com/readmet3xt-lab/foxhound) at `3d52ac8` | readmet3xt-lab and its contributors | stand-in for reflections; skipping the heat-haze pass; clearing unused bytes of placed views (part of their memory leak fix) |
| The same, after Belobug | Ahyildiz | violet leftovers dropped from the light estimate |

Settings learned from others: `VICTORY_PLACED_ORDER=1` (trustno1-coder/VIctory-NVIDIA);
`VICTORY_LEVELS_ON_DEMAND` for cards under 11 GB (foxhound's launcher; it did not help here).

## Settings and findings taken from others

- robtacconelli: the 8 GB settings profile (`scripts/play-8gb.ps1` of VIctory-IOptimized).
- [victory-fork issue 1268](https://github.com/fxceless/victory-fork/issues/1268), by
  Proudnoob4, with measurements and reports from d0dev, loftymocha, Danigamer05 and
  Victorywillbeours222: `TEXTURE_NO_WAIT`, `CARD_STEPS` and the small card buffer size.
- [VIctory-Belobug-AMD issue 346](https://github.com/Belobug/VIctory-Belobug-AMD/issues/346),
  by ToolxMaster: the ambient settings.
- [VIctory-Belobug-AMD PR 379](https://github.com/Belobug/VIctory-Belobug-AMD/pull/379),
  by TuxiKhan: what stops other output sizes on Series S.

## Read, with nothing taken

- valouddsite/VIctory-Belobug-Nvidia
- stellarr-studio/kelvaroq

## Tools

The original changes, the hand merge and these notes were made with
[Claude Code](https://claude.com/claude-code). Ported commits and pull requests were in
several cases written with Claude models too, as their authors note.
