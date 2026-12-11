# Local developer tools

Python 3.10+; standard library only. Run from the clone:

- python tools/search_local.py inventory
- python tools/search_local.py RemoteEvent security
- python tools/verify_offline.py

Search is local text search, not a semantic index or an installer. The verification tool checks actual local bytes against archive-derived Git blob hashes. Neither tool executes Roblox code. Local execution of these scripts in the cloned repo has not yet been performed.

## XML place review
Run `python tools/review_xml.py file.rbxmx` or `python tools/review_xml.py archive.zip --member exact/path.rbxl`. The tool rejects binary places, oversized inputs, Git LFS pointers and DTD/entity declarations; it never extracts a ZIP member to disk. Results are inspection leads, not safe-to-execute decisions. Run tests with `python tools/test_review_xml.py`.

Local smoke check on the uploaded Crossroads XML: 48 script instances (all three script classes counted), 45 distinct instance classes, six scripts with legacy physics signals and no matches for the other four patterns. The numeric-require synthetic assertion also passed. This count uses a different method from the earlier report; no runtime testing, binary parsing, full source review, or complete security certification implied. Full unit test file added, not yet run as a suite.

## Binary place audit and geometry extraction
- `python tools/review_binary.py place.rbxl` — Linux native liblz4 and libzstd required; reads only class metadata and string properties for scripts; no execution. The audit core was exercised on four nested battle royale places (446 readable scripts). See knowledge/games/nested-archive.md. Native decoders should be run in an isolated environment. No complete binary format support or safety clearance.
- `python tools/extract_geometry.py source.zip "TeamBeacon Blue" clean.rbxmx --member "Old-Open-Source-Levels-master/ROBLOX/Miscellaneous/Crossroads.rbxl"` — reconstructs a named XML Model using fresh Part instances and a small geometry allowlist. Exact source model selection, finite values, bounded sizes, rotation validation, no copied scripts or external references. Refuses existing output file. This is not a general model sanitizer: meshes, rigging, nonprimitive geometry, textures, joints and functionality are omitted. Confirm redistribution rights separately. Three Crossroads outputs passed local structural assertions; missing model rejection passed; Studio import pending.

## Bulk offline documentation import
Python 3.11+. Run `python tools/import_creator_docs.py creator-docs-main.zip` for dry run; append `--apply` to write. Accepts only the exact reviewed archive SHA-256, copies English Markdown/YAML and the two licenses byte-for-byte, rejects traversal/duplicates/LFS pointers and differing existing files. Does not execute snippets or fetch remote media. Tested in an empty temporary directory: 2,271 source files (18,589,999 bytes including licenses), 2,272 outputs including manifest. Repeated dry run reported zero new files. This creates local files only; commit/push separately. The full 2,269-document collection is not yet in GitHub.

## Asset reference extraction
`python tools/asset_scan.py archive1.zip archive2.zip > asset-index.json` — scans direct binary/XML places for literal asset URLs in selected string properties, including script Source. Requires the same native decoders as review_binary.py. Does not download or resolve IDs or execute scripts. Initial local scanner ran on 39 places without errors and found 4,668 distinct IDs; repository variant adds bounds and DTD rejection. The full output is local only; selected 761 IDs are checked into knowledge/game-asset-references.json. No full security clearance. Nested archives and non-string binary content encodings not handled.

## Expanded corpus inventory
Install lxml in an isolated Python environment and ensure native liblz4/libzstd are available. Run `python tools/audit_archives.py /path/to/archive1.zip /path/to/archive2.zip --output local-audit.json`. The output must not exist. Includes per-place class counts, script counts, heuristic signals, original SHA-256, LFS pointers, archive-level file extension counts and explicit errors. Reads only direct Roblox place/model entries and the identified nested Ruddev ZIP; does not unpack, download or execute games. Legacy invalid XML control character references are normalized only for static inventory, never for source publication. See knowledge/security/archive-audit-2026-12.md. The local analysis precursor ran on all supplied places; the committed wrapper has not been independently executed in this environment.

## Native animation extraction
`python tools/extract_native_animation.py RobloxGames-main.zip --member RobloxGames-main/SaveHer.rbxl` lists the native sequences. To export one you own or have permission to reuse, add `--index 0 --expected-sha256 <exact source hash> --rights-confirmed --output owned-clip.rbxmx`. Output is a local script-free KeyframeSequence XML file, not a hosted AnimationId. No game execution. Restricted to normal Pose/Keyframe trees with orientation encodings 0 and 2; unsupported formats fail closed. The source inventory was decoded separately; committed extractor and tests await independent execution.

## Deduplicated review queue
Run `python tools/review_queue.py local-audit.json --tier rights-first-scriptless --limit 25 --output review-queue.json` after the complete local archive audit. Strictly joins all intake entries, checks recorded hashes, groups exact SHA-256 aliases, and separates mapped, scriptless-rights-first, unreadable and script-review cases. Does not approve or publish anything. See knowledge/security/scriptless-source-candidates.json for the actual reread 25 large-archive candidates. The entire source corpus contains 818 files, 789 unique hashes and 29 duplicate aliases. Unit test included; full join against local audit not yet run on the committed tool.

## Binary restoration verification
`python tools/verify_restoration.py` checks the committed Packt Obby binary against exact source files, active/disabled slots, all linked sources, HTTP and cleared media, original part count and Git blob. Add `--archive /path/to/Coding-Roblox-Games-Made-Easy-main.zip` to verify uploaded source identity and require exactly the eight declared changes while preserving every other raw chunk and the header. This compares serialized data only and does not prove runtime compatibility or complete security. CI runs output verification and synthetic property-change tests.

## Native source asset checks
`python -m unittest discover -s tools -p test_native_source_packs.py` validates the 86 brick and nine Packt Obby models: XML class/property allowlist, counts, finite positive dimensions, proper rotation matrices, non-touchable parts, unique source dimensions, five original gameplay folder names and exact Git hashes of seven inactive references. No game execution or Studio import is implied.

## Native ParticleEmitter extraction
`python tools/extract_native_particles.py RobloxGames-main.zip output-particles --confirm-rights` reads original binary native settings, deduplicates profiles, creates standalone local `.rbxmx` previews and records all source indices and hashes. No source scripts, remote requests or textures, all emitters disabled and emission bounds enforced. Output is local only, requires rights confirmation; never automatically publish. The earlier local scan found 691 instances and 396 profiles across the three modern source games. All 396 source profiles now have committed native assets. Two infinite source rates and two duplicate-time source sequences were preserved in manifests and bounded/normalized in output. The generalized extractor has synthetic CI tests and published-payload checks; exact end-to-end CLI execution against the supplied ZIP and Studio rendering remain pending.

[Forge Pack](FORGE-PACK.md): dependency-aware, authority-checked export of selected original module sources with license and integrity manifest; dry-run by default. Run its fixture tests with `python -m unittest discover -s tools -p test_forge_pack.py`.

[Forge Project](FORGE-PROJECT.md): generate a standalone Rojo ZIP from selected modules, with separated runtime authority and baseplate/spawn. Python fixture tests included.

[Forge Genre](FORGE-GENRE.md): list, plan and build curated module starters for 13 genres, with optional extra module IDs.

[Forge Verify](FORGE-VERIFY.md): verify generated ZIP member names, counts, sizes and hashes offline without extracting or executing content.

[Forge Discover and Forge Doctor](FORGE-DISCOVERY.md): offline ranked module metadata search and exact pristine starter inspection against the trusted local registry.

The original Luau runner validates the full dependency graph and local test paths before executing anything, deduplicates shared specs, and reports module coverage separately from unique spec count. Test its orchestration with `python -m unittest discover -s tools -p test_luau_runner.py`.

[Forge Example](FORGE-EXAMPLE.md): export four original wired example projects as independent source ZIPs with local dependencies and hash manifests.

[Unified Forge CLI](FORGE-CLI.md): one entry point for listing, discovery, planning, export and verification, with a Windows interactive launcher.

[Forge Place](FORGE-PLACE.md): use a trusted Rojo CLI to build an original example into a local .rbxlx; no publishing or game execution.

[Forge Dist](FORGE-DIST.md): assemble and verify original example distributions with source ZIPs, compiled places and checksums; CI uploads a downloadable artifact.

CI-only `ci_fetch_rojo.py` verifies an official platform-specific pinned Rojo archive before extracting exactly the executable. Cross-platform tests use Windows x64 and macOS runners; no user-facing automatic installer.

`python tools/forge_api.py [MODULE ...] --check` audits declared names/arity against original source; exact declaration lines, annotations, unlisted functions and mismatches in JSON. Also available as `python forge.py api --check`. Narrow static scanner only; does not verify types, optionality, dynamic exports or gameplay.

[Forge Context](FORGE-CONTEXT.md) packages selected original source, dependencies, exact API evidence and deduplicated contracts for coding agents without executing code.

[Forge Changes](FORGE-CHANGES.md): deterministic module snapshots and conservative API, authority, source hash and dependency impact comparisons.
