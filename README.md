# RobloxForge

**A local-first Roblox development library for humans and AI agents. Not a Roblox game.**

Use this repository to build many different Roblox experiences, not to launch RobloxForge as an experience. It contains reusable actual files, independent games and maps, source code, engine documentation, and research indexes. You do not need Roblox Studio to browse or search the library.

## Find what you need

| Collection | Local entry point |
|---|---|
| Standalone game examples and restored games | [games/](games/README.md) |
| Reusable models, meshes, textures, sound and animation data | [assets/](assets/README.md), [historical model pack](assets/models/legacy-pack/README.md) |
| Reusable code and educational samples | [library/](library/README.md), [module registry](registry.json) |
| Empty game starting points and focused demos | [templates/](templates/README.md) |
| Official Roblox API and development guides | [Offline Creator Docs](knowledge/offline/creator-docs/README.md) |
| Historical asset ID references | [Game indexes](knowledge/game-index/README.md) |
| Genre recipes, review results and provenance | [Knowledge base](knowledge/README.md) |
| Local search, import and auditing tools | [tools/](tools/README.md) |

## For humans and AI

1. Clone or download the repository.
2. Search locally: `python tools/search_local.py inventory`, or browse the indexes above.
3. For an AI agent, read [AGENTS.md](AGENTS.md). Select the smallest relevant game, model, module or documented API. Copy only what the target project needs.
4. Open an individual game in Studio only when you want to inspect or play that game. Build a specific template only if you choose it. The root is not a Rojo game project.

The library currently includes 47 standalone place files (44 source derivatives and three original examples: 22 gameplay/interaction adaptations, 22 historical environments, three original examples), 1,522 independently exported game-derived geometry models across six bulk packs, and the complete 2,269-document English text snapshot from the supplied Creator Docs archive, individually curated assets, and asset-reference indexes for 814 direct historical place entries. The asset IDs are unverified references, not local audio or model payloads. The actual local model/audio/texture files are separate.

## Review labels

Original third-party games, sanitized geometry, and original gameplay rewrites are different categories. Do not describe any file as virus-free or production-ready merely because static review passed. Each game records what was retained, removed, rewritten and tested. Studio playtesting is pending unless explicitly recorded. Preserve per-source licenses and attribution; do not redistribute unlicensed content. See [third-party notices](THIRD_PARTY_NOTICES.md) and [intake protocol](knowledge/intake.md).

MIT applies to original RobloxForge material. Vendored documentation and third-party material have their own notices.

The [complete game intake catalog](games/intake/README.md) tracks all 818 supplied place entries individually, including release status and rights blockers. The 44 available derivatives represent 70 of 818 source entries, including 26 exact source duplicates. All 38 archive-level MIT entries have a derivative, plus four Ruddev and two creator-associated adaptations supported by source-specific evidence. 748 entries remain unmapped pending rights and review. Original gameplay restoration and runtime verification remain incomplete.

[Reusable combat examples](library/combat/README.md) include server-owned hit validation and bounded combat/round runtime. Four source-derived game files now contain these independently authored combat arenas, not complete original gameplay ports.

[Historical interactions](games/heritage/interactions/README.md) provides separately reusable pinball, platform, heal, sword, television and door scripts, embedded in three source-derived historical places.

[Ruddev source-associated recovery](games/ruddev/README.md): four local place files, 133 standalone model shards, 87,354 retained primitive parts. [Original R6 clips](assets/animations/ORIGINAL-R6.md) and [original sound effects](assets/audio/ORIGINAL-COMBAT.md) are separate local files. No original licensed Ruddev audio or animation copied.

[Creator-associated examples](games/creator-examples/README.md) adds two places and five geometry models. [Exact source extracts](library/third-party/source-match-2026-12.json) identify reviewed MIT modules, including Nexus Battles game-mode/armor data and a cleanup utility. Search asset references offline with `python tools/find_asset.py --id 3270017` or `python tools/find_asset.py --category audio`.

[Original game examples](games/original/README.md): Math Challenge and Workshop Simulator, with separately reusable quiz, crafting, quest and production modules. Original examples do not increase source archive coverage.

[Persistence](library/persistence/README.md), bounded remote budget and [UI binding](library/ui/README.md) are original independent utilities. The 22-module registry distinguishes Luau CLI test candidates from Studio-only code. `tools/test_luau.py` runs selected pure specs and compiles all registered original modules with an installed official Luau CLI; it never executes imported third-party code. The original example payload and asset lookup verification workflows from the previous batch passed.

[Original Tower Defense](games/original/tower-defense/Game.rbxlx) is a cooperative wave/defense example with server-owned tower purchases, upgrades and a bounded enemy pool. [Genre props](assets/models/genre-props/README.md) adds five native static models. Registry now contains 25 modules including StoreAdapter, RemoteRouter and WavePlan. No new source-archive derivative in this batch.

## One local catalog
Use `python tools/library_catalog.py --kind asset turret`, `python tools/library_catalog.py --kind module --category security`, or `python tools/library_catalog.py --intake Nexus`. [Catalog guide](tools/LIBRARY-CATALOG.md). The tool checks actual local paths and optionally recorded hashes. [Source-matched VR backpack subset](library/third-party/nexus-vr-backpack/README.md) includes four exact historical modules and a locally adapted text-only icon. No external texture loading in the adapted icon; no VR runtime testing.

[Historical binary models](assets/models/legacy-binary/README.md): 1,301 new standalone models containing 41,614 source parts from 27 historical binary places. Duplicate geometry groups are recorded separately. Studio import pending; source game coverage unchanged.

## Gameplay component recovery kit
[Five exact Packt game component files](library/third-party/packt-game-components/README.md) are retained as static educational references. [Independent gameplay kit](library/gameplay-kit/README.md) provides weighted loot selection, sequential checkpoints, spectator roster cycling and bounded cosmetic effects. [New source candidates](knowledge/security/next-source-candidates-2026-12.md) distinguish candidate licenses from actual permission. No new source-place coverage is claimed by this batch.

## Expanded archive analysis and Community Construction
[Expanded static audit](knowledge/security/archive-audit-2026-12.md) covers all 818 actual supplied places, including nested Ruddev; 217,605 script instances and 9,260,879 total instances inventoried, not certified safe. [Community Construction original-mechanic variant](games/restored/community-construction/README.md) adds an independent binary place with three modern replacements for the original reset, spawn and leaderboard scripts. This is a second variant of an already represented source. [Original effect props](assets/models/effect-props/README.md) and [gameplay audio](assets/audio/gameplay/README.md) are independent local assets. Studio testing pending.

Current local catalog: 48 independent place files (45 source-derived physical variants, three original examples; 70 of 818 distinct intake entries represented including exact aliases), 29 registered original modules. The new offline `tools/audit_archives.py` produces a detailed per-place audit from local ZIPs without executing scripts. The committed tool wrapper and Luau specs still need independent test execution.

## New external game: FLIPFALL
[FLIPFALL](games/external/flipfall/README.md) includes all six game scripts, the Rojo project and a generated standalone XML place. Original MIT course generation with bounded flip requests and sequential checkpoint fixes. Runtime pending. Local catalog: 49 physical places; original 818-entry intake coverage unchanged.

[Historical native effects](assets/models/legacy-effects/README.md): 18 source-derived reusable models from 172 source effect instances (four licensed legacy games). Exact source SHA-256 and class indices preserved; no third-party texture or script copied.

[Packt particle presets](assets/models/packt-particles/README.md): six source-derived models representing 12 effect instances, plus three original replacement PNG textures. External texture IDs are not shipped as active references.

[FLIPFALL course props](assets/models/flipfall/README.md) add ten standalone source-shaped parts. Three [original R6 animation clips](assets/animations/ORIGINAL-R6.md) add jump preparation, landing and idle. Static generation only; no Studio test.

[Original obby audio kit](assets/audio/obby-kit/README.md): five independently synthesized WAV cues; no remote audio copied.

[Modern native lighting](assets/models/modern-lighting/README.md): 60 source-derived presets covering 975 effect instances across all five RobloxGames places. No remote assets.

[MineStuff-inspired finite mining game](games/external/minestuff-adaptation/README.md) adds a standalone 720-block bounded mining example; upstream unfinished code reviewed, exact BasicBlocks dictionary preserved separately. [Sparse voxel grid](library/voxel/README.md) is an independent original module. Total 50 physical places; 30 modules. Studio pending.

[Wishing Castle regeneration variant](games/restored/wishing-castle/README.md): original map derivative with five periodic structure resets restored; 11 source script slots reviewed, two linked sources and legacy tools remain inactive. Total 51 physical places; 70/818 source entries still mapped, no new unique archive coverage.

[Embedded animation inventory](knowledge/security/embedded-animation-inventory.md): 28 actual source animation trees inventoried by path and frame/pose count; individual rights not cleared. A local opt-in native animation extractor supports authorized binary sources without executing code or resolving external assets.

[Happy Home interaction restoration](games/restored/happy-home-interactions/README.md): six original slots reviewed, Jeep cosmetic feedback and both SpaceHatches restored alongside existing TV/door adaptations. Destructive vehicle script inactive. 52 physical places; Studio pending.

[Soccer minigame](games/external/soccer-minigame/README.md): complete newly authored field/match adaptation of an MIT script collection, two exact inactive source references and independent tested-candidate score state. Total 53 physical places, 31 modules; Studio pending.

[Source sound presets](assets/sound-presets/legacy/README.md) and [Packt presets](assets/sound-presets/packt/README.md): 73 native Sound configurations derived from 142 source instances, with empty SoundId. Not original audio media.

[Deduplicated source review queue](tools/review_queue.py) joins the full 818-entry audit with intake: 789 unique file hashes, 29 duplicate aliases. [Scriptless source candidates](knowledge/security/scriptless-source-candidates.json) records 25 reread large-archive entries, 24 currently unmapped. Rights review still required.

[Packt Obby original-layout restoration](games/restored/packt-obby-original-layout/README.md): actual uploaded binary hierarchy preserved, nine embedded scripts inspected, local replacement mechanics; 54 place files. No Studio runtime test.

[Packt Battle Royale UI pack](assets/ui/packt-battle-royale/README.md): eight actual source UI nodes split into four independent native GUI assets (full, HUD, spectator, mobile variant). No executable scripts.

[Binary restoration verifier](tools/verify_restoration.py): offline source/payload integrity checks with exact allowed changed properties; CI verifies committed Packt Obby data without running Roblox scripts.

[Coastal Worldgen prop kit](assets/models/coastal-worldgen/README.md): 27 independent source-shaped models, 118 parts and 13 lights; trees, wildlife, shop, landmarks and collectibles, no scripts or remote assets. MIT pinned source.

[Brick Building geometry kit](assets/models/brick-building/README.md): 86 standard source-dimension brick models, 168 parts and 49 palette entries; native wedges, rounds, plates and corner pieces. No external textures.

[Packt Obby independent parts](assets/models/packt-obby-parts/README.md): 9 native files from actual source geometry and gameplay values, including Spring Potion and the ten-pad layout.

[Desert Bus exact native models](assets/models/desert-bus/README.md): original bus, lobby and road segment, three byte-identical MIT source model files with local welds and lights.

[Desert Bus standalone game](games/external/desert-bus-adaptation/README.md): three exact source models embedded in a newly authored finite multiplayer driving adaptation. 55 places, 32 modules; Studio pending.

[Modern Beam/Trail presets](assets/models/modern-beams-trails/README.md): 29 source-native effect profiles from all 74 Beam/Trail objects in two supplied maps, local attachments and blank media references.

[BanglaBattlegrounds particles](assets/models/bangla-particles/README.md): 15 native profiles from all 27 original emitters, no source media or scripts.

[pvp particle pack](assets/models/pvp-particles/README.md): 55 profiles covering 92 source objects decoded from matched binary.

[demon particle pack](assets/models/demon-particles/README.md): 326 profiles covering 572 source objects decoded from matched binary.

## Archive re-review and gameplay restoration pass
Current catalog: 58 standalone places, 51 source-derived physical files including variants; 70/818 represented source entries, 748 unmapped. Three new original-map variants: Rocket Arena, Haunted Mansion, Timmy and the Killbots. See [review](knowledge/games/archive-restoration-pass.md). These are partial original-mechanic adaptations, not full original restorations; Studio pending.

## Archive coverage pass 02
[Independent counterpart catalog](games/counterparts/README.md): 16 independent mechanic examples plus 70 source-derived records or aliases = 86 of 818 associated with local place files; 732 have neither. 74 physical places in this branch. These counts do not imply original-game fidelity or Studio verification. Use `python tools/library_catalog.py --intake --limit 10000` to see both release and counterpart status separately.

## Creator-authorized recovery
[Six partial source-associated adaptations](games/scalewreck/README.md): 76/818 source-derived rows or aliases, 16 separate counterparts, 92/818 combined, 726 remaining; 80 physical places on branch. Not full restorations. Studio pending.

## Creator source review and math / locomotion examples
[New review](knowledge/games/nexus-source-review.md): 78 source-derived rows or aliases and 18 independent counterparts, 96/818 combined. 722 have neither. 84 places in this branch. No Studio runtime test or complete original restoration claim.

## Showcase and puzzle review
[Official showcase adaptations](games/official-showcases/README.md) and [independent examples](games/counterparts/README.md): 80 original-derived records or aliases + 20 independent counterparts = 100/818 combined. 718 remain; 88 places in this branch. Not complete original restorations.

## Archive-wide audit and four independent examples
[Static security survey](knowledge/security/archive-audit.md) hashed all 779 large-library records (756 parsed, 23 failed). [Counterpart catalog](games/counterparts/README.md): 80 source-derived/alias records + 24 independent counterparts = 104/818; 714 remaining, 92 physical files. No Studio clearance or full original-game restoration.

## GamerKreep source recovery
[Three partial source-associated adaptations](games/gamerkreep/README.md): 83 source-derived/alias rows and 24 independent counterparts, 107/818 combined, 711 remaining. 95 physical files. Studio pending.

## GamerKreep second recovery pass
[Six source-associated partial adaptations](games/gamerkreep/README.md); 86 source-derived/alias rows + 24 counterparts = 110/818. 708 remaining, 98 physical places. Studio pending.

## Expanded source geometry recovery
Six more [GamerKreep partial adaptations](games/gamerkreep/README.md) preserve 590 selected original blocks, omit 3,931 original executable slots and use new code. 92 source-derived/alias records + 24 independent counterparts = 116/818 combined; 702 have neither, 104 physical places. Studio pending, not full restorations.

## Rotation-preserving recovery
Four additional [GamerKreep partial source adaptations](games/gamerkreep/README.md): 195 selected blocks, including original rotations; 1,560 original executable slots excluded. 96 source-derived/alias entries + 24 independent counterparts = 120/818. 698 have neither; 108 physical places. Studio and full original restorations pending.

## Community creator releases
[Five new partial source adaptations](games/community-releases/README.md): 101 source-derived/alias rows + 24 independent counterparts = 125/818; 693 remaining; 113 places. Studio pending.
