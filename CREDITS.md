# Credits for the NVIDIA fork

This fork is mostly other people's work. The credits of the projects it builds on stay in
the [original project's README](docs/README-Belobug-AMD.md#credits). Licence: GPL-3.0-or-later, as VIctory ([LICENSE](LICENSE)).

The Belobug, robtacconelli and avatarmanz repositories named here were no longer online on
2026-11-27, so they are not linked.

## Base

- [VIctory](https://github.com/Marvisak/VIctory) by Marvisak and its contributors.
- Belobug/VIctory-Belobug-AMD at
  `4eb6cfd`, by Belobug and the people it credits, including the keyboard and mouse
  controls it carries.

## Code added on top

| Source | By | What |
|---|---|---|
| VIctory-IOptimized, commit 0240106 | robtacconelli, porting from the cool_fox low-VRAM work | 8 GB memory changes |
| VIctory-Belobug-AMD PR 578 | pr0vId3nce | 16-bit buffer accesses keep their bits |
| [victory-fork PR 927](https://github.com/fxceless/victory-fork/pull/927) | tippythetaidum | the original of that 16-bit fix |
| VIctory-Belobug-AMD PR 577 | pr0vId3nce | one more compute program on 32-lane hosts |
| VIctory-7900XTX PR 431 | LeonardoS11, crediting ScarlettPort | instruction decoding and format size |
| [victory-fork PR 1264](https://github.com/fxceless/victory-fork/pull/1264) | UwUCammie | skin bake textures uploaded before the bake |

## Added after the first version

Added to the code on 2026-11-28, and still being judged ([findings](docs/nvidia-findings.md)).
"Off" means the code is there but the usual settings do not use it.

| Source | By | What |
|---|---|---|
| [victory-fork PR 907](https://github.com/fxceless/victory-fork/pull/907) | SpaghettiMaster545 | pixel programs the console depth-tests first declare early depth |
| BC7 rotation fix, by way of [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) | fxceless | BC7 rotation only in modes 4 and 5 |
| Helper thread priority, by the same way | Indy2l | the submitting thread's helpers run at its priority |
| [victory-fork PR 1324](https://github.com/fxceless/victory-fork/pull/1324), brought to that fork by wike1701, adapted by hand | CwWwWwW | descriptor slots given back only to their own heap |
| [victory-fork PR 1487](https://github.com/fxceless/victory-fork/pull/1487) | CwWwWwW | an aliased texture is held while a copy uses it |
| [victory-fork PR 1425](https://github.com/fxceless/victory-fork/pull/1425) | ByFxbian, adapted from TaynanGT/Vice-Tay, originally DoubleGhosty/cool_fox | texture retry times kept after a wait for card memory |
| [VIctory PR 3198](https://github.com/Marvisak/VIctory/pull/3198), by way of fxceless/victory-fork and [CuteBooty/victory-8gb](https://github.com/CuteBooty/victory-8gb) | kotekompotek | a texture refused for lack of room is tried again |
| [CuteBooty/victory-8gb](https://github.com/CuteBooty/victory-8gb) | CuteBooty | small textures let onto a full card (off: it stalled frames here) |
| [victory-fork PR 1266](https://github.com/fxceless/victory-fork/pull/1266), as carried in CuteBooty's fork and foxhound | lichenlang89 | raw buffer views shortened to their buffer (off) |
| [victory-fork PR 1421](https://github.com/fxceless/victory-fork/pull/1421) and part of [PR 1427](https://github.com/fxceless/victory-fork/pull/1427) | DoktorTK | less work when merging what shaders wrote |
| [trustno1-coder/VIctory-NVIDIA PR 280](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/280) | Mikey970 | a moved texture is kept on screen only if its bytes match (off) |
| [readmet3xt-lab/foxhound](https://github.com/readmet3xt-lab/foxhound) at `3d52ac8` | readmet3xt-lab and its contributors | stand-in for reflections; clearing unused bytes of placed views (part of their memory leak fix); skipping the heat-haze pass (off) |
| The same, after Belobug | Ahyildiz | violet leftovers dropped from the light estimate |

From [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA), by
commit or open pull request number there, and from other forks:

| Source | By | What |
|---|---|---|
| Commit 89fd9361 | trustno1-coder's fork | a cap on view entries nothing releases (long sessions) |
| Parts of commit 64d4931b | trustno1-coder; memory stack by skornuta | the texture sweep skips copies already let go; letting go of idle textures (off) |
| Commit c1d81790 | Caasares (Diego Casares) | the right mask bit for lanes 32-63 in programs run as two halves |
| Commit feb90ade | nawnie | division fix-up with NaN inputs |
| Commit 0745a5de | krofty | bounds kept for single-dword loads |
| Commit a12e0ae2, a port of VIctory-7900XTX 325 | illuminatedfellow | a crash in shader translation |
| Commit 1d3b4143, a port of [victory-fork PR 1320](https://github.com/fxceless/victory-fork/pull/1320) | CwWwWwW | split submissions give their descriptor slots back |
| [Pull request 33](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/33) | Ahyildiz | a late upload no longer overwrites what the card wrote into a texture |
| [Pull request 686](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/686), a port of [victory-fork PR 1376](https://github.com/fxceless/victory-fork/pull/1376) | kibagami-nc, from spk-c | a texture read back again after its memory is reused |
| Commits eeb17cca, 4f497097, 89cfae29 | readmet3xt-lab | water and other 64-lane programs on 32-lane cards |
| Commit 854f57ff, a port of Vice-Tay c125c0c ([victory-fork 1243](https://github.com/fxceless/victory-fork/issues/1243)) | regiumlepidi | thread numbering in groups of several waves |
| Translator part of commit 64d4931b | trustno1-coder, carrying [foxhound](https://github.com/readmet3xt-lab/foxhound) work | dark patches on water: loops, shared memory bounds and set-up |
| Part of commit 8fc22547 | trustno1-coder | the underwater program translates again |
| [Pull request 560](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/560) | kibagami-nc | a loop retry that no longer hides what widening needs |
| Commits 50c15a14, 2f81d0c8 | readmet3xt-lab | shader writes into write-combined memory kept on the card (off) |
| [ToLIManl/VIctory-Hydra](https://github.com/ToLIManl/VIctory-Hydra) | ToLIManl and its contributors | the memory limits of its 4 GB profile (a setting, not in the usual ones) |
| [Pull request 631](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/631), from Steenax6/VIctory-NVID 20315a5 | KhryptorGraphics, from Steenax6 | writes land before the game remaps their pages |
| [Pull request 664](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/664), a port of VIctory PR 1324 | kibagami-nc | a shader cache entry another thread just published is taken |
| [Pull request 745](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/745), after VIctory PR 3124 | GaussianGuaicai | sign extension of 16-bit shader results |
| [Pull request 646](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/646), a port of VIctory PR 2449 by makmatvey | kibagami-nc | a null constant buffer view clears its slot |
| [Pull request 388](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/388) | fromrivertothesea | two decal compute programs on 32-lane cards |
| [Pull request 996](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/996) | invismann | mesh draws the console gives only a width for |
| [Pull request 1019](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1019) | invismann | a lane exchange on 32-lane cards |
| [Pull request 894](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/894) | Starchaser1024 | barriers around uneven 64-lane loops and writes by address |
| [Pull request 534](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/534) | Wiktorxd-1, from aki-gta6/aki-runtime by way of ProjectLeonida/mandy | no black specks from invalid numbers; HDR values bounded |
| [Pull request 1111](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1111) | ghptc | depth-plane views that are not overwritten while in use |
| [Pull request 1095](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1095) | bentsignal | the texture pass stops sooner on a full card |
| [Pull request 800](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/800) | oVolkra | dropped draws named with the reason |
| [Pull request 1098](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1098) | ballsimulation | scripted key times counted from when the world appears |
| Commit 69e7e009 | xss3009 | water transmission tiles on 32-lane cards |
| Commit 2b028ead | ballsimulation | four more 64-thread programs on 32-lane cards |
| Commit e399f154 | compaccount1-coder | a lane mask held as a number keeps the console's lanes |
| Commit dad477db | Kyle Soderlund | a texture lookup loop recognised by its shape |
| Commit e99e1e1f | RVZO6 | a thread number asked for at the start of the program |
| Commit 9b1cb458, a30a2281 | uiliannn (VItoriaBr a51c1ea, 18df163) | a restored lane mask; texture detail level of arrays |
| Commit cfa18bfb | seabed-dev | small writable textures get host copies with their views |
| Commit 906f6565, bfb37497 | CristianCiubancan | vertex data read past the end of a 4 MiB window |
| Commit 71add4c9 | CristianCiubancan | small neighbouring textures no longer blank each other |
| Commit 9eb44fa6 | Victorywillbeours222 | shared memory of the face programs |
| Commit a45bea7d | JoeY54 | the light stand-in reads depth in a valid state |
| Commit 3e803d88 | Wiktorxd-1 | invalid numbers removed from the light stand-in channel by channel |
| Commit 759f05c1 | wike1701, from fxceless/victory-fork a918163 | shared memory set up before a barrier |
| Commits 8d5f456f (from [victory-fork PR 1312](https://github.com/fxceless/victory-fork/pull/1312)), 923e38cc, 88244e8d | fxceless, trustno1-coder | a dispatch waits for its compute pipeline, within a cap per frame |
| Commit 9790ba0c, from Marvisak/VIctory 1095 | ghptc, from ESAT586 | signed scalar add and subtract keep their carry |
| Commit 532127a7 | Melow-code | scalar minimum and maximum set their flag |
| Commit c8c89138, after Marvisak/VIctory 3124 | GaussianGuaicai | sign extension of 16-bit results |
| Commit 16d9c75c, a port of Marvisak/VIctory 1582 | Capt-Speed | lanes that are off in lane-swizzle instructions |
| Commit 8b718587 | trustno1-coder | pixel quad reads inside divergent branches translate |
| Commit 85c425a9 | 0xkn0wh3r3 | a list's write into a fence's value wakes its waiters |
| Commit b02c8334 | Nazzgy | the real number of mip levels counted when a view is made |
| Commit 17949795 | brunofgmag (Bruno Magalhães) | a program's constant table starts after its instructions |
| [Pull request 1939](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1939), a port of Marvisak/VIctory 3619 | futurepro62, from notquiteog | an atomic subtraction on shared memory that NVIDIA's compiler refuses |
| [Pull request 1504](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1504), its wave64 commit | aventureroestelar-source | wave64 programs rewritten exactly for 32-lane cards (`docs/wave64-folded.md`) |
| [Pull request 892](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/892), a port of DoubleGhosty/cool_fox d9f3ea6f8 | kibagami-nc, from DoubleGhosty | the ocean's height map is tiled when read back |
| [Pull requests 902](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/902) and [903](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/903) | wildheathen | texture layouts: mips in the tail, modes the console does not allow |
| [Pull request 1285](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1285) | ghptc | byte and halfword loads from constant buffers keep their width and sign |
| trustno1-coder/VIctory-NVIDIA commit fc0a4836 | Jake, after AvatarManz pull request 434 | late-write learning for card steps (off) |
| trustno1-coder/VIctory-NVIDIA commit 8622dc37 | 101Leafy | skinned pipelines waited for (off) |
| [miranda](https://github.com/OBERON-gg/miranda) commits a1cf47cf and ce4b45d9 | rrxlb | slots wait for their texture's first upload; the copying list keeps its upload |
| [Pull request 1793](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1793), by way of miranda commit 68fcc064 | 101Leafy | partly loaded textures read again after a write |
| trustno1-coder/VIctory-NVIDIA commit e530c003, rewritten in part | aventureroestelar-source, from ScarlettPort | copies reach views placed over a texture |

Written for this fork (night of 2026-11-29): the 12 s cap on waits for compute pipelines,
keeping a moved texture on screen for up to two frames, the numbers overlay in screenshots, the
flash recorder reading the shown picture, and the fix for timed screenshots.

Written for this fork (2026-11-29): tiny textures made on a full card, which fixes walls drawn
black in some launches; ranges of texture slots in the replay; the flash recorder switched on by a
file; later the same day, mouse buttons in scripted keys and slot replacements read from a file,
the haze pass reading distances so the sky keeps its light, and the limit on texture blocks.

Written for this fork: a gray stand-in for textures not loaded yet (off), skin and clothing
assembly waiting for its textures, a report of empty texture slots in recorded frames, a fix to
frame replay, textures cut from free parts of memory blocks on a full card (off) and a card
memory line in the log.

The score on the front page uses the published method of
[PortWatch VI](https://portwatch-vi.xyz/#method).

Settings learned from others: `VICTORY_PLACED_ORDER=1` (trustno1-coder/VIctory-NVIDIA);
`VICTORY_LEVELS_ON_DEMAND` for cards under 11 GB (foxhound's launcher; it did not help here).

## Tried and taken out

The two shader fixes below were removed together with other changes when uniforms came out dark
red. The fault came back without them, so neither is known to be at fault.

| Source | By | What |
|---|---|---|
| [trustno1-coder/VIctory-NVIDIA PR 222](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/222) | mutlusinan, with work ported from uiliannn/VItoriaBr | level-of-detail, wave mask and interpolation shader fixes |
| [trustno1-coder/VIctory-NVIDIA PR 35](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/35) | wike1701 | shared-memory initialisation shader fix |

Written for this fork and removed: showing the textures of the skin and clothing assembly at
once. It did not give a correct picture
([findings](docs/nvidia-findings.md#dark-red-shiny-clothes-and-broken-walls)).

## Texture decoding (2026-11-30)

The BCPack decoder, its BC2 tables, test cases and notes are taken as they stand in
[trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) at commit
84bd61e2. Third-party notices: [docs/bcpack-third-party.md](docs/bcpack-third-party.md).

| Commits | By | What |
|---|---|---|
| f9de61c5 | its author there signs as "local" | BC7 dictionary indices read as Microsoft's decoder reads them |
| b5327115, after [Mandy pull request 2567](https://github.com/ProjectLeonida/mandy/pull/2567) and Xbox2Windows | wish131400 | BC2, lane ends of cut-short streams, test cases made against Microsoft's decoder |
| b075af8d (from Vice-Tay), 08abcb7b, 309905a9 | mint17, FIocker | faster decoding |
| be0ba3b7, 85dd7a7e | Cannnabis, erax4193 | the reference decoder in the tests follows |

## Detail fades and texture copies (2026-11-30)

| Source | By | What |
|---|---|---|
| [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) commit 0938dd9 | its author there signs as "local" | draws under `OMSetSampleMaskX` discard the pixels it leaves out |
| [ProjectLeonida/mandy](https://github.com/ProjectLeonida/mandy) commits 0807f9cba and 599ea355a | NotRexed | corrections to that: the row the position is read from, the title shader's hash kept, the mask reset by a graphics pipeline |
| mandy commit 2ba139390, after edsuuu/VI-BR-PORT 7377418 | NotRexed, edsuuu | texture copies cut to their destination level, with its test |

Written for this fork: the switch `VICTORY_SAMPLE_MASK=0`, and `victory warm` naming the programs
the driver refuses.

## Stutter fixes (2026-12-01)

Written for this fork: the overflow texture blocks, letting readers of game memory in between
remappings, waiting for new memory side by side, and the per-frame log.

## Settings and findings taken from others

- robtacconelli: the 8 GB settings profile (`scripts/play-8gb.ps1` of VIctory-IOptimized).
- [victory-fork issue 1268](https://github.com/fxceless/victory-fork/issues/1268), by
  Proudnoob4, with measurements and reports from d0dev, loftymocha, Danigamer05 and
  Victorywillbeours222: `TEXTURE_NO_WAIT`, `CARD_STEPS` and the small card buffer size.
- VIctory-Belobug-AMD issue 346,
  by ToolxMaster: the ambient settings.
- VIctory-Belobug-AMD PR 379,
  by TuxiKhan: what stops other output sizes on Series S.

## Read, with nothing taken

- valouddsite/VIctory-Belobug-Nvidia
- stellarr-studio/kelvaroq
- aphamtech/nova-foxhound-nvidia
- DexNom/VIctory
- FQY55kai/ZJOU-VICTORY
- uiliannn/VItoriaBr (except as part of the pull request under "Tried and taken out")

## Tools

The original changes, the hand merge and these notes were made with
[Claude Code](https://claude.com/claude-code). Ported commits and pull requests were in
several cases written with Claude models too, as their authors note.
