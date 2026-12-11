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

## RobloxForge 0.5 — reusable toolkit and offline module bundles

[Server-owned systems](library/systems/README.md) adds Cooldowns, ComboState and ResourceLedger: three independent, bounded mechanics with CLI specs (Studio pending). Registry now contains 35 modules. [Forge Pack](tools/FORGE-PACK.md) resolves selected modules and dependencies, checks authority boundaries, and exports a local ZIP with license and SHA-256 manifest. Example: `python tools/forge_pack.py remote-router store-adapter --output forge.zip`. No new place or archive coverage is claimed. [Reopened-source notes](knowledge/security/toolkit-source-review-2026-12.md).

## RobloxForge 0.6 — multiplayer primitives and standalone project generator

[Forge Project](tools/FORGE-PROJECT.md) creates a standalone Rojo starter ZIP with selected modules, dependency resolution, a baseplate/spawn and separate server/shared/client locations. [PartyRoster, MatchQueue and ObjectiveSet](library/systems/README.md) add bounded server-owned party membership, in-server FIFO matching and multi-objective progress. Registry: 38 modules. CLI test candidates included; Rojo build and Studio playtest pending. No new source-place imports.

## RobloxForge 0.7 — Crystal Expedition

[Crystal Expedition](templates/crystal-expedition/README.md) is an original Rojo source starter combining shared replenishing nodes, private objectives, resource exchange, cooldown and a replicated HUD. Two new original modules (ResourceNode and ExpeditionState) bring the registry to 40 entries. Build the selected template from its project file; Studio playtest pending. No new standalone place file or source intake mapping is claimed.

## RobloxForge 0.8 — economy, equipment and skill progression

[ShopCatalog, EquipmentLoadout and SkillTree](library/systems/README.md#economy-equipment-and-skill-progression) provide fixed server-owned resource exchanges, ownership-checked equipment selection and bounded acyclic skill prerequisites. Includes an integration spec for purchasing, equipping, selling and reconciling ownership. Registry: 43 modules. CI and Studio verification pending; no new place or archive import.

## RobloxForge 0.9 — combat and NPC state

[Combat state primitives](library/combat/SYSTEMS.md) add Vitality (health, shield, resistance), StatusEffects (bounded stacks, expiration and movement modifiers), and ThreatTable (bounded NPC threat ranking and target eligibility). Three pure specs and a CombatRules composition spec; 46 registry entries. CLI/Studio verification are distinct. No new source-place import or NPC runtime/pathfinding.

## RobloxForge 1.0 — genre starters and new simulation primitives

[Forge Genre](tools/FORGE-GENRE.md) selects from 13 curated genre presets and generates independent Rojo starter ZIPs using existing authority-aware tooling. Example: `python tools/forge_genre.py build rpg --output RPG.zip`. New RaceProgress and CropPlot modules include pure CLI specs; registry contains 48 entries. Version 1.0 identifies the library tooling milestone, not a production-ready game or runtime certification. No additional archive games imported.

## RobloxForge 1.1 — bundle verification and persistence helpers

[Forge Verify](tools/FORGE-VERIFY.md) verifies source ZIP integrity without extraction. [SaveSchedule and ProfileMigration](library/persistence/README.md) add bounded autosave scheduling and a pure example schema conversion. Registry: 50 entries. No automatic live DataStore writes or Studio runtime validation; no new archive imports.

## RobloxForge 1.2 — agent discovery and starter inspection

[Forge Discover and Forge Doctor](tools/FORGE-DISCOVERY.md) provide deterministic module discovery across all 50 original registered modules, with exact local paths, summaries, contract links, declared APIs, dependencies and genre membership. Doctor compares a pristine extracted starter to the current trusted generator and registry; it rejects unexpected or modified files. Nine Python tests added. No new runtime module or archive import, no Studio execution.

## RobloxForge 1.3 — complete declared API index and test-runner coverage

All 50 registered modules now have declared API signatures. Three original core specs cover Inventory, Progression and RateLimiter. The CLI runner validates registered source and test paths, executes shared specs once, and reports both unique specs and module coverage. 45 modules are associated with 43 pure CLI specs; engine-dependent tests are explicitly separated. New specs under src/server/Forge are excluded from the framework starter runtime. CI pending; no Studio verification or new archive imports.

## RobloxForge 1.4 — session and payload security

[Session security primitives](library/security/SESSION-SECURITY.md) add strict flat payload schemas, server-local session generation and ordered request handling, plus bounded recent-key deduplication. Three individual CLI specs and an original RemoteRouter composition spec; 53 registered modules. Not authentication, durable idempotency, or live transport certification. No new archive imports.

## RobloxForge 1.5 — team play and timed events

[TeamRoster, TeamScore and EventSchedule](library/systems/README.md#team-play-and-timed-events) add capacity-aware team assignment, finite score matches and explicit event windows. Three individual CLI specs and an original match composition spec. Registry: 56 entries; six existing genre presets expanded. No live match server or Studio certification; no new archive imports.

## RobloxForge 1.6 — Control Arena

[Control Arena](templates/control-arena/README.md) is an original two-team Rojo source template with a recurring match loop, team spawn pads, sampled capture-point occupancy, score-limit/timeout results and replicated HUD. CapturePoint joins the registry (57 modules), with a pure CLI spec and two source-wiring tests. Studio playtest and Rojo build pending; no new standalone place or archive import.

## RobloxForge 1.7 — standalone example exporter

[Forge Example](tools/FORGE-EXAMPLE.md) packages four original templates as independent Rojo source ZIPs with existing game scripts, module dependencies, original license, local model assets where needed, rewritten paths and SHA-256 manifests. Five Python tests; all four examples exported and verified in CI. No new modules or imported games, no Rojo/Studio runtime verification.

## RobloxForge 1.8 — one-command quick start

Use [the unified Forge CLI](tools/FORGE-CLI.md): `python forge.py list`, `python forge.py search QUERY`, `python forge.py wizard`, or `python forge.py build --example control-arena --output Arena.zip`. Windows users can launch the interactive menu by double-clicking forge-wizard.cmd. All exports remain offline and source-only. Six Python tests; no new runtime modules or imported games. Windows launcher and Studio execution remain unverified.

## RobloxForge 1.9 — reproducible original place builds

[Forge Place](tools/FORGE-PLACE.md) builds allowlisted original examples to .rbxlx with locally installed Rojo 7.6.1. The CI workflow verifies the official Linux release archive SHA-256 and builds all four examples. Five fixture tests cover output creation, version checks, invalid outputs and no overwrite. Rojo/CI results pending; Studio gameplay is a distinct test. No new runtime module or archive import.

## RobloxForge 2.0 — downloadable original example builds

[Download instructions](tools/FORGE-DIST.md): CI assembles four built Roblox XML places with matching standalone source ZIPs, checksums and license into a downloadable Actions artifact (30-day retention). Forge Dist reproduces and checks the distribution locally. The 1.9 CI run 48700798638 confirmed all four Rojo builds and original tests. Version 2.0 marks the build-distribution milestone, not production or Studio certification. Five distribution tests added; no new imported games or runtime modules.

## RobloxForge 2.1 — cross-platform build checks

Adds a Windows x64 and macOS build matrix using official pinned Rojo release digests, Python fixture tests, and an explicit Windows launcher cancellation smoke test. Distribution text output uses LF on every platform. The 2.0 build artifact is available from [Actions run 48701435480](https://github.com/K1LAS1K/RobloxForge/actions/runs/48701435480). New platform CI results pending; no new modules, imported games or Studio gameplay certification.

## RobloxForge 2.2 — branching dialogue and reputation

Two original server-owned systems support bounded NPC dialogue graphs, stale-choice rejection, limited session length and atomic faction reputation updates. RPG, social, open-world and horror presets expanded; 59 registered modules. Two pure specs and one composition spec added. 2.1 Linux and Windows jobs succeeded; macOS job was cancelled, not verified. No new archive imports or Studio playtests.

## RobloxForge 2.3 — grid navigation and spatial queries

[World primitives](library/world/README.md) add bounded deterministic shortest-path search and an entity spatial hash with radius queries. Two pure specs, six genre presets expanded, 61 registered modules. 2.2 Linux tests/build and Windows build succeeded; macOS was cancelled. 2.3 CI pending. No engine NPC controller, pathfinding service integration, imported games or Studio testing.

## RobloxForge 2.4 — NPC decisions and route progression

[World primitives](library/world/README.md) add WaypointCursor and NpcDecision for deterministic bounded route progression, stalled movement detection and six NPC decision states. Two pure specs and a four-module composition spec; 63 registered modules and five expanded genre presets. 2.3 Linux tests/build and Windows build succeeded; macOS cancelled. No engine NPC controller, movement implementation, imported games or Studio gameplay testing.

## RobloxForge 2.5 — Guard Escape example

[Guard Escape](templates/guard-escape/README.md) wires original grid navigation, waypoint cursor and NPC decisions into a server-controlled kinematic sentinel, wall visibility, damage, escape objective and HUD. Fifth allowlisted example; included by the exporter, wizard, Rojo build and distribution tools. Two new wiring tests, 63 registered modules unchanged. 2.4 Linux tests/build and Windows build succeeded; macOS cancelled. 2.5 Rojo and Studio gameplay verification pending; no new archive imports.

## RobloxForge 2.6 — in-memory trading and quest rewards

TradeLedger, TradeSession and QuestReward provide bounded atomic two-account exchange, revision-checked mutual consent and retryable fixed objective rewards. Three pure CLI specs and five expanded genre presets; 66 registered modules. 2.5 Linux tests/build and Windows build succeeded; macOS cancelled. Five-example artifact available. No persistent trading, real-money exchange, imported games or Studio testing.

## RobloxForge 2.7 — bounded trade coordination

TradeCoordinator adds exclusive participant membership, fixed expiry, monotonic session IDs, participant-scoped access and disconnect cleanup. TradeLedger account generations invalidate existing TradeSession objects after account removal/reopen. New pure coordinator spec and account-reuse regression; 67 registered modules. 2.6 Linux tests/build and Windows build passed; macOS cancelled. No persistent trading, cross-server settlement or Studio runtime verification.

## RobloxForge 2.8 — trade invitation consent

TradeInvites adds recipient-only acceptance and decline, sender withdrawal, one pending invitation per participant, expiry, account-incarnation checks and one-time handoff to TradeCoordinator. One integrated pure CLI spec, 68 registered modules, three expanded genre selections. 2.7 Linux tests/build and Windows build passed; macOS cancelled. No remote transport, persistent trading or Studio tests.

## RobloxForge 2.9 — Trade Plaza example

[Trade Plaza](templates/trade-plaza/README.md) integrates the original trade invitation, coordination, consent and ledger modules with bounded server RemoteEvent requests, proximity checks, fictional resources and a two-client HUD. Sixth allowlisted source example; distribution and Rojo build automatically include it. Two wiring tests and template script compilation. 68 registered modules unchanged. 2.8 Linux tests/build and Windows succeeded; macOS cancelled. Studio multiplayer verification pending; no archive import or real-money transactions.

## RobloxForge 3.0 — trade wire hardening and usability

Six original examples built successfully in 2.9 on Linux and Windows, with [downloadable output](https://github.com/K1LAS1K/RobloxForge/actions/runs/48706938555/artifacts/16483124789). macOS cancelled. 3.0 adds TradeProtocol (69 modules), exact scalar validation and malformed-request rate charging, invitation cleanup, countdowns, stable peer selection and unsent-offer confirmation guard. One pure protocol spec and updated wiring tests. Not Studio or production certification; no persistent trading or imported games.

## RobloxForge 3.1 — source-backed API evidence

`python forge.py api --check` compares declared module API names and argument counts against actual original Luau declarations, with exact source line numbers and parameter annotations. Reports missing or ambiguous matches; lists unlisted named declarations separately. Four Python tests and CI gate. 69 modules unchanged. 3.0 Linux/Windows passed; macOS cancelled. Static evidence is not type checking, export reachability or Studio validation.

## RobloxForge 3.2 — portable coding-agent context

`python forge.py context --modules trade-invites --output TradeContext.zip` packages exact original source, transitive dependencies, deduplicated contracts, MIT license and source-backed API evidence. Genre selection also supported. Deterministic offline reference ZIP, not a runnable project; no unreviewed archive material or tests executed. Five Python tests and CI export/verify. 69 modules unchanged. 3.1 Linux/Windows and 243 registered API checks passed; macOS cancelled. Studio remains pending.

## RobloxForge 3.3 — version and dependency impact reports

Forge Changes snapshots registered module metadata, source/contract/test hashes and genre membership. Compare snapshots or a baseline with the current checkout; report additions/removals, API edits, authority changes, affected dependent modules and genres. Optional conservative review gate. Six Python tests and CI roundtrip. 69 modules unchanged. 3.2 Linux/Windows passed; macOS cancelled. No behavioral compatibility or Studio guarantees.

## RobloxForge 3.4 — fixed-period rewards and recurring objectives

PeriodClock, DailyReward and RecurringObjectives add fixed UTC-compatible time windows, retryable in-memory reward claims, stale-period protection and objective resets. Three CLI specs; 72 registered modules and five expanded genre presets. 3.3 Linux tests/build and Windows passed; macOS cancelled. No durable daily rewards or Studio runtime validation.

## RobloxForge 3.5 — dedicated periodic reward persistence example

RewardRecord and RewardStore place fixed reward balance and period marker in one strict single-key UpdateAsync transform, with retry-safe callback, bounded in-flight operations and explicit unknown outcomes. Two mock/pure CLI specs, 74 modules. 3.4 Linux/Windows passed; macOS cancelled. Dedicated schema only; not integrated into existing profile balances, no live DataStore or Studio verification.

## RobloxForge 3.6 — reward outcome reconciliation

RewardStore adds an optional trusted cache-bypassing reader, detached balance observations and conservative period reconciliation. Reads and claims share the local per-key lock and 64-operation bound. Extended mock tests cover missing/corrupt data, read failures, concurrent operations, and lost-response verification. 74 modules unchanged. 3.5 Linux/Windows passed; macOS cancelled. No per-request receipt or live DataStore/Studio validation.

## RobloxForge 3.7 — statistics, achievements and scoreboards

PlayerStats, AchievementBook and Scoreboard add bounded atomic stat increments, fixed multi-stat milestones with retryable in-memory claims, and deterministic local score ordering. Three pure CLI specs, 77 registered modules and eight expanded genre selections. 3.6 Linux/Windows passed; macOS cancelled. No global leaderboard, BadgeService or durable reward integration; Studio pending.

## RobloxForge 3.8 — Checkpoint Rally

[Checkpoint Rally](templates/checkpoint-rally/README.md) is the seventh original Rojo example: timed two-lap on-foot course, ordered gates, local personal bests, finish counts, top five and HUD. Reuses RaceProgress, PlayerStats and Scoreboard. Two source wiring tests and script compilation; included in distribution. 77 modules unchanged. 3.7 Linux/Windows passed; macOS cancelled. Studio and competitive movement validation pending.

## RobloxForge 3.9 — race guard primitives and CLI regression fix

RaceMotion and RaceGateTiming add bounded sampled movement and gate interval checks to Checkpoint Rally; 79 modules, two pure CLI specs. Corrects the wizard test's hardcoded menu index after adding the seventh example. 3.8 seven-example Linux/Windows builds succeeded, Linux test failed on menu order; macOS cancelled. 3.9 verification pending. No competitive anti-cheat or Studio validation.

## RobloxForge 4.0 — wave and tower targeting primitives

WaveDirector and TowerTarget add bounded scheduled reservations, terminal outcome accounting and deterministic range/progress/health target selection. Two pure specs and one defense composition spec with WavePlan, Vitality and Cooldowns. 81 modules, expanded tower-defense/survival/racing presets. 3.9 Linux/Windows tests and seven builds passed; macOS cancelled. No engine tower-defense runtime or Studio certification.

## RobloxForge 4.1 — Crystal Defense

[Crystal Defense](templates/crystal-defense/README.md) is the eighth original Rojo example: cooperative fixed-pad turret purchases, shared currency, five deterministic waves, enemy health, base HP, automatic target selection, victory/defeat and reset. Six reusable modules, two wiring tests and CI compilation/distribution. 81 modules unchanged. 4.0 Linux/Windows passed; macOS cancelled. No Studio playtest or balancing certification.

## RobloxForge 4.2 — tower upgrades and target controls

TowerUpgrade adds bounded tier purchases, current-level validation, fixed damage/range and four target modes. Crystal Defense integrates three tiers and separate upgrade/target prompts, shared budget and reset-safe pad state. One new CLI spec, updated export tests, 82 modules. 4.1 Linux/Windows tests and eight example builds passed; macOS cancelled. Studio gameplay and balance pending.

## RobloxForge 4.3 — tower sales and enemy archetypes

TowerUpgrade adds revision-checked 50% sale refunds, cap-safe failure handling and rebuildable pads. Crystal Defense permits sales only between waves and uses EnemyProfile for armored/boss resistance, speed, base damage and reward. 83 modules, one new CLI spec, expanded sale tests and updated example wiring. 4.2 Linux/Windows and eight builds passed; macOS cancelled. Studio playtest and balance pending.

## RobloxForge 4.4 — area targeting and defense feedback

SplashTargets adds bounded deterministic secondary target selection, integrated into level-3 Crystal Defense turrets. Enemy health billboards, reusable neon shot visuals and resistance-aware splash damage improve feedback. 84 modules, one new pure CLI spec and updated wiring tests. 4.3 Linux/Windows and eight builds passed; macOS cancelled. Studio visual and gameplay validation pending.

## RobloxForge 4.5 — farming transactions and sessions

FarmPlot and FarmSession compose CropPlot, ResourceLedger and ShopCatalog into bounded private farm slots, seed debit, retryable capacity-safe harvest and fixed-price exchange. Two pure CLI specs, 86 modules and expanded farming/survival/open-world presets. 4.4 Linux/Windows tests and eight example builds passed; macOS cancelled. No durable/offline growth or engine farming example yet.

## RobloxForge 4.6 — Harvest Valley

[Harvest Valley](templates/harvest-valley/README.md) is the ninth original Rojo example: eight private farms, four beds per player, wheat/berry growth, seed purchases, produce sales, growing crop visuals and personal HUD. Five reusable modules, two static export tests and CI compilation/distribution. 86 modules unchanged. 4.5 Linux/Windows passed; macOS cancelled. No Studio gameplay or durable storage verification.

## RobloxForge 4.7 — watering and growth acceleration

CropPlot, FarmPlot and FarmSession support bounded trusted growth acceleration and one-time revision-checked watering with private resource debit. Harvest Valley adds a water well, water inventory, prompt and HUD updates. Expanded three existing CLI specs; 86 modules unchanged. 4.6 Linux/Windows and nine builds passed; macOS cancelled. No persistent/offline growth or Studio validation.

## RobloxForge 4.8 — sequential quests and farm progression

QuestChain provides bounded sequential objectives and capacity-safe rewards. Harvest Valley adds three verified-action quests, a quest board and HUD progress; one new pure CLI spec and updated example wiring. 87 modules and expanded RPG/farming/simulator/open-world presets. 4.7 Linux/Windows and nine builds passed; macOS cancelled. No durable quest or Studio verification.
