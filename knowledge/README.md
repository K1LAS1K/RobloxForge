# RobloxForge knowledge base

A durable, English-language reference for humans and coding agents. This complements the executable module registry; it does not promise that reference systems are installed.

| Need | Start here |
|---|---|
| Review a new upload | [Intake protocol](intake.md) |
| Know exactly what was inspected | [Source registry](sources.json) |
| Roblox engine architecture and safety | [Creator Docs study](engine/creator-docs.md) |
| Community tools and libraries | [Tool discovery](resources/community-tools.md) |
| Learn from existing games | [Static place audit](games/place-audit.md) |
| Obby and battle royale | [Packt examples](games/packt-examples.md) |
| Choose systems to implement | [Mechanic candidates](mechanics.json) |

Priority: authoritative API documentation first, original implementations with tests second, community references third. Never equate a keyword match with a working feature. All snapshots are user-provided; upstream freshness and live links were not checked. No third-party code or assets copied in this update.

## Updated coverage
[Full static game survey](games/full-static-scan.md) now supersedes the earlier sampling counts: 814 direct places parsed using two approaches. No blanket safety clearance. [Local assets](../assets/README.md), [code library](../library/README.md) and [genre cookbook](game-development.md) are the primary local-first resources.

## Offline official documentation
[Creator Docs local snapshot](offline/creator-docs/README.md): full selected API YAML and guides, not only links. Use the two manifests to see exact archive-matched files. See [security source review](security/additive-game.md) for concrete issues and safe original replacements.

## Expanded local reference
- [Literal asset ID index](asset-id-references.json): 161 unique references with source paths, separate from curated asset IDs; examples and unverified IDs must not be automatically loaded.
- [Crossroads semantic review](security/crossroads.md): behavior removed from four reconstructed models.
- [Nested game inventory](games/nested-archive.md): four additional places, internals pending.

## Nested archives and reusable replacements
[Review coverage](games/review-coverage.md): 818 place entries including four nested binary places; selected dangerous external execution and debug HTTP behavior reviewed. [Packt round and loot review](security/packt-round-loot.md): original safe primitives in library/gameplay. [Offline API snapshot](offline/creator-docs/) contains 25 selected full documents, with exact source blob manifests. [Tools](../tools/README.md) includes actual binary and XML review utilities and a primitive geometry reconstruction tool.

## Re-review of the seven supplied archives
[Source rescan](security/source-rescan.md): all seven ZIP identities rechecked, 59 standalone scripts rescanned, selected code read in full. Two more historical geometry models and four educational examples are stored locally. Offline Creator Docs now contains 32 complete guides/API files, with manifests 01–05. Static results are not runtime clearance.

## Documentation expansion
46 full selected official documents are stored in the repository after manifest 07. The exact uploaded snapshot contains 2,269 English .md/.yaml documents (1,039 Markdown and 1,230 YAML) plus two licenses. The tested bulk importer in tools/import_creator_docs.py materializes these locally from the supplied archive. The remaining documents have not been pushed. See the media review below.

## Game asset property index
[Game asset references](game-asset-references.json) contains 761 distinct IDs extracted from 39 actual places, across audio, animations, VFX, UI, decals and selected meshes. Full local scan found 4,668 IDs; the rest are not yet committed. See [method and caveats](security/place-asset-review.md). All remote asset permissions and content remain unverified. Three more reconstructed geometry files, including a script-stripped trampoline, are in assets/models/legacy-crossroads.

## Material and world generation expansion
The game asset index now has 1387 distinct IDs from the 39-place scan; additional PBR surface maps, clothing, tool icons, beam/trail and skybox properties. See [Zombie source review](security/zombie-levelgen.md), [grid world starter](../templates/grid-world/README.md) and [source revisions](source-revisions.json). The complete 2,271-file Creator Docs archive manifest matched the upstream pinned tree by count, size and aggregate hash, but the attempted cross-repository Git blob transfer failed with HTTP 422; the prior 46 vendored documents remain the verified local collection. No claim of full import.

## Current complete offline indexes
The full supplied Creator Docs English text snapshot is now committed: 2,269 documents, two licenses, two credential-shaped URL redactions with provenance. All five game-containing archives now have complete direct-place asset reference indexes under [game-index](game-index/README.md): 814 direct places, zero parse errors. Per-source distinct IDs: old-levels 514, RobloxGames 4,144, Packt 36, Additive 0, historical library 43,297 (overlap across sources possible). The 4 nested places were separately reviewed for script signals, not part of these asset indexes. None of the remote references are downloaded asset payloads.

A bulk MIT historical primitive geometry extractor has been tested on the original uploaded archive. See tools/bulk_geometry.py; local run reconstructed 62 models, 4,568 Parts, 16 duplicate candidates and removed 31 script instances across selected models (overlap in nested model scope possible). The actual package is available in assets/models/legacy-pack only after the vendoring workflow commits it. Some geometries overlap earlier hand-curated models. No original gameplay or Studio verification.

## Archive re-review and gameplay restoration pass
Current catalog: 58 standalone places, 51 source-derived physical files including variants; 70/818 represented source entries, 748 unmapped. Three new original-map variants: Rocket Arena, Haunted Mansion, Timmy and the Killbots. See [review](../knowledge/games/archive-restoration-pass.md). These are partial original-mechanic adaptations, not full original restorations; Studio pending.

## Creator-authorized recovery
[Six partial source-associated adaptations](games/scalewreck-rights-review.md): 76/818 source-derived rows or aliases, 16 separate counterparts, 92/818 combined, 726 remaining; 80 physical places on branch. Not full restorations. Studio pending.
