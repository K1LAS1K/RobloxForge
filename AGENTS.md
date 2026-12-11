# RobloxForge agent guide

## Workflow
1. Read registry.json and docs/modules.md. Only entries marked implemented exist; check verification status separately.
2. Locate the server/shared/client boundary in the selected game's or template's project file; the root is a library, not a game. Choose the smallest compatible modules; do not invent paths or APIs.
3. Implement game-specific composition in a separate project or example, not by hardcoding gameplay into generic modules.
4. Treat all RemoteEvent/RemoteFunction data as hostile. Validate type, bounds, ownership, authorization, distance where applicable, and rate. Never accept client-provided currency, damage, XP or inventory state.
5. Keep private state and write operations on the server. Replicate only required views. Clean up player state and connections on removal.
6. Test happy paths and invalid inputs; run Rojo build and Studio server/client tests. Report exact commands and results. A build is not a gameplay test.
7. Do not import unreviewed Roblox place files, scripts, numeric require calls or asset IDs. Follow docs/source-research.md and preserve license notices.
8. Update registry, API documentation and tests together. Avoid destructive operations or publishing games without explicit approval.

## Definition of done
An implemented module has a narrow API, documented authority and failure modes, a reproducible smoke test, and no undocumented external dependencies. Mark verification as pending until executed.

## Knowledge intake (standing project workflow)
For each user-supplied source or game archive, inspect the actual contents before publishing findings. Read [knowledge/README.md](knowledge/README.md), [knowledge/sources.json](knowledge/sources.json), and [knowledge/intake.md](knowledge/intake.md). Preserve useful facts, source paths, licenses, review depth, limitations and implementation ideas. Separate verified facts, static signals, untested candidates and implemented modules. Never execute unknown place scripts or treat a license claim as proof that every asset is redistributable. Do not upload raw archives, credentials or unreviewed source. Update the knowledge index in the same commit. Continue from existing evidence rather than repeat work.

## Local-first collection policy
Maintain actual reusable files under assets/ and library/ wherever redistribution rights and technical safety permit. Prefer offline, dependency-free implementations and examples over link lists. For game imports, inventory and parse without executing, then semantically review scripts and external dependencies; remove or replace risky components, and reconstruct static models from allowlisted geometry/property data where licensing permits. Never label a keyword scan or script removal as proof of safety. Preserve provenance and third-party notices. Do not install or execute unreviewed content; keep it outside shipped runtime. A missing license is not permission. Do not present Git LFS pointer text as a usable asset. Record exclusions and reasons. Distinguish actual local files from asset ID references, which can be private, moderated or require owner permission. Add genre-neutral metadata, versioned APIs, tests, and exact paths for both humans and agents.

## Game collection policy
Keep independent ready-to-open place files, game-specific source, provenance and verification status under games/. Keep original licensed models and other reusable assets separately under assets/, reusable systems under library/ or src/, and starting templates under templates/. Never require a consumer to open the repository root in Studio. Preserve original game content when rights and review allow; label partial restorations and gameplay rewrites honestly. Never call a reconstruction the original complete game or claim virus-free status. Prefer reviewed local payloads to links. Original scripts that cannot be safely retained may be replaced with locally authored implementations and a documented behavior comparison.

## Full game backlog
Use games/intake/index.json and its per-source files to track every uploaded game/place entry, not just the published examples. Never report a sampled subset as completion. Update a source row only after verifying the actual output and rights/review status. Distinguish static scan, semantic review, preserved environment, playable adaptation and runtime validation. Archive-level licensing alone does not clear embedded third-party assets.

## Verification
Use `python tools/test_luau.py --luau /path/to/luau --compiler /path/to/luau-compile` for explicitly registered original CLI test candidates and syntax checks. Do not execute imported game scripts or third-party snippets. Report CLI, structural and Studio verification separately; a compile check is not a runtime or semantic security clearance.

## Expanded corpus review and independent gameplay kit
Run `tools/audit_archives.py` on local authorized ZIPs to reproduce structural findings. Never interpret flags or absence of flags as malware verdicts. Use `library/gameplay-kit/README.md` and `games/restored/catalog.json` to locate independent modules and restored variants. Do not count multiple variants as new source coverage. Verify exact asset/game paths through the local catalog before copying.

For native animation reuse, consult knowledge/security/embedded-animation-inventory.json. A KeyframeSequence can be local data rather than an AnimationId, but imported or third-party-themed sequences require individual rights review. Use tools/extract_native_animation.py only for authorized files; don't publish its output without clearance.

## Prioritize remaining intake
Use `tools/review_queue.py` on the complete local audit to group exact file aliases before manual review. Scriptless candidates are rights-first, not automatically approved. See `knowledge/security/scriptless-source-candidates.json` for 25 source-reopened entries; mapped and unmapped entries distinguished. Preserve source SHA-256 and do not treat title similarity as byte identity.

## Select and export an original module bundle
Use `python tools/forge_pack.py MODULE_ID ...` to resolve dependencies and inspect authority and paths before copying. Optional `--output bundle.zip` produces a source-only ZIP with manifest and license. It does not install anything in Studio. Check module-specific contracts and test selected code; do not confuse CLI specs with runtime verification.

For a fresh game project, use `python tools/forge_project.py MODULE_ID ... --output Starter.zip`. Extract in a new directory, run Rojo build, inspect exact instance locations and implement game-specific server/client composition. Never automatically expose private modules to clients.

Use [Crystal Expedition](templates/crystal-expedition/README.md) as a small composition example for server-owned gathering, cooldown and quest rewards. Its Studio acceptance checklist is separate from pure-module and source-wiring checks; do not reuse it as production persistence or anti-cheat.

For inventory-based shops use ShopCatalog with a private ResourceLedger; reconcile EquipmentLoadout after successful inventory changes before applying character stats. SkillTree grants and unlocks are server-owned and non-persistent. See economy integration spec; do not trust prices, ownership or skill points from client payloads.

When composing combat, select Vitality, StatusEffects and ThreatTable from the [combat contracts](library/combat/SYSTEMS.md). Do not treat state utilities as hit verification, movement enforcement or an NPC runtime. Apply server-authorized actions and use one authoritative health state.

For genre-first development, use `python tools/forge_genre.py list` and `python tools/forge_genre.py plan GENRE`. Build a source starter with `python tools/forge_genre.py build GENRE --output Starter.zip`. Select only what the target game needs, review the missing features and test composition; presets do not claim full playable games.

Verify generated ZIPs with `python tools/forge_verify.py Starter.zip` before extraction; a consistent manifest is not a signature or safety clearance. For persistence use explicit SaveSchedule ticket completion and quarantine ambiguous outcomes. ProfileMigration is a pure schema preview, not a live migration.

Start module selection with `python tools/forge_discover.py QUERY`, optionally filter by genre, category or authority. Read the returned contract and exact module source before integration; registered APIs may be incomplete. Verify a freshly extracted starter with `python tools/forge_doctor.py DIRECTORY` before editing. Doctor is not a general project linter or runtime validator.

Registry API metadata is now populated for all modules. Read implementation for semantics. The CLI runner distinguishes unique test files and registered module coverage; shared specs are executed once. Engine-dependent specs require a separate appropriate host, and neither CLI result is Studio verification.

Use PayloadSchema for trusted flat request definitions, SessionGate for explicitly ordered session protocols, and ReplayWindow for bounded recent-key duplicate suppression. Derive identity from the server Player, rate-limit and authorize actions separately. Do not confuse router success with action acceptance or replay suppression with durable idempotency.

For team games, use TeamRoster for bounded membership and TeamScore per round, with EventSchedule for explicit timed windows. Derive score from trusted gameplay events, validate round identity and eligibility before mutation, and do not treat event status as reward authorization. Genre presets include selected modules but not runtime composition.

Use [Control Arena](templates/control-arena/README.md) as a casual team-mode integration example. Server-observed occupancy is not proof of legitimate movement. Do not treat syntax checks as a playable Studio verification or claim competitive anti-cheat.

For an authored playable-source example rather than a blank genre starter, use `python tools/forge_example.py list` and `python tools/forge_example.py build EXAMPLE --output Example.zip`. Verify with Forge Verify and build in a fresh directory. The explicit source allowlist is not a generic importer; do not extend it to unreviewed assets. No Studio validation is implied.

Use the [unified Forge CLI](tools/FORGE-CLI.md) for common workflows. `python forge.py plan --genre GENRE` is read-only; `build` requires a new output ZIP. The wizard never publishes or installs tools. Preserve the existing individual command interfaces.

Use `python forge.py place --example EXAMPLE --output Game.rbxlx` with trusted Rojo 7.6.1 for original example builds. Report actual build success separately from Studio playtests. Never execute or publish unreviewed imported places.

Use Forge Dist to assemble only allowlisted original example builds. Record build logs separately from Studio acceptance, and distinguish temporary CI artifacts from permanent releases. Never publish a Roblox experience without explicit approval.

DialogueSession choice IDs are not action authorization. Validate current player/NPC/session, proximity, rate and quest prerequisites before accepting; keep action execution server-owned. FactionReputation applies bounded atomic changes within one reputation object only. Do not claim cross-module durability or Studio validation.

Use GridPath only for bounded uniform-cost static grids and distinguish budget exhaustion from unreachable goals. SpatialIndex contains caller-owned 2D positions; update and remove actors explicitly. Validate server gameplay, line of sight, height and engine path traversal separately. Profile before scaling; no runtime performance claims from CLI tests.

WaypointCursor reports sampled route progress or lack of improvement; it does not validate traversal or move an actor. NpcDecision emits intent only. Keep hit validation, movement, cooldowns, perception and target eligibility in trusted engine integration. Do not claim working NPC AI from pure state tests alone.

Guard Escape illustrates original server-owned kinematic sentinel navigation. It is not a general Humanoid controller or competitive anti-cheat. Use its local Studio acceptance checklist and distinguish actual gameplay verification from Rojo compilation.

TradeLedger is a single authoritative in-memory multi-account object, separate from ResourceLedger. Cancel sessions before account removal/reuse; bind session generation and identity, validate consent and rate limits. QuestReward assumes the original private non-yielding ObjectiveSet and ResourceLedger contracts. Neither system is a persistent or real-money transaction service.

Use one private TradeCoordinator per TradeLedger. Its monotonic session IDs and revisions are not authentication. Authorize invitation consent before open, derive actor from server connection, validate eligibility and rate limits; call disconnect before removing account and periodically purge via count(now). Account generations invalidate old TradeSession objects, but do not provide persistent exactly-once settlement.

For player trading use a single TradeInvites/TradeCoordinator/TradeLedger chain and shared monotonic clock. Authenticate the sender/recipient action from server context, check eligibility on both send and accept, and enforce rate limits and invite preferences. Do not expose coordinator.open directly to clients or replicate activeSnapshot. No persistent guarantees.

Trade Plaza is a fictional-resource in-memory demonstration. Actor identity comes from the actual server Player, not client payloads. Preserve bounded scalar requests, membership/revision checks, proximity and rate limits. Do not claim durable or production-safe settlement or Studio runtime validation.

TradeProtocol is a fixed demo decoder, not authorization. Charge all admitted-player requests before parsing. Keep actor server-derived and retain eligibility, revision and ledger validation. UI checks are not security boundaries.

Run `python forge.py api --check` before relying on registry signatures; optionally select module IDs. Read matched source lines and contracts before use. Name/arity evidence is not a Luau parser, type checker, runtime or complete export analysis. Explicit self is omitted in instance-call metadata. Never treat unlisted declarations as documented API.

Use `python forge.py context --modules MODULE ... --output Context.zip` or `--genre GENRE` for a bounded offline reference packet. Read context-index.json and actual source/contracts; test paths refer to the full repository. Reference ZIPs are not installable projects or type/runtime verification. Never execute imported third-party code or assume documentation links outside the packet are included.

Use `python forge.py snapshot --output baseline.json` before modifying a trusted checkout and `python forge.py diff baseline.json --check` afterwards. Review source/hash changes even if no structural flags fire. Dependency impact follows declared edges in both snapshots only; no runtime compatibility guarantee. Snapshots are untrusted data when supplied externally; do not use them to locate or execute files.

Use trusted integer Unix time for PeriodClock. DailyReward and RecurringObjectives must remain private per actor/track, with verified gameplay events and non-yielding original ledger. Never claim persistence or reconnect-safe rewards from these in-memory utilities. Production reward markers and balances require atomic durable storage.

RewardStore uses a separate dedicated record and injected original RewardRecord/PeriodClock. Never combine its balance with a separate authoritative cached profile, expose arbitrary keys, or treat unknown-outcome as failed. Reconcile with storage and test actual DataStore behavior before production integration.

RewardStore readFresh must be a server-injected cache-bypassing reader (DataStoreGetOptions.UseCache=false). Reconciliation reports observed periods, not request identity or final outcome proof. Never automatically refund or grant on earlier-period/absent results or treat failed reads as zero balances. Respect storage budgets.

PlayerStats and Scoreboard changes must derive from trusted server events. AchievementBook assumes the original private PlayerStats and ResourceLedger; claim markers are in memory and resetting the object can repeat rewards. Do not claim global leaderboards, Roblox badges or durable settlement.

Checkpoint Rally is a casual server-sampled position demo. Do not claim legitimate movement verification, persistent ranking or Studio gameplay from source wiring/serialization tests.

RaceMotion/RaceGateTiming are sampled timing heuristics, not movement proof. Cancel only the attempt on invalid observations; do not ban players based on these checks. Calibrate in Studio. Wizard tests should select examples by current menu identity, not fixed index.

Use WaveDirector reservations only within their owning wave; resolve every spawn, including failures, and clean engine instances on cancel. TowerTarget accepts server-built eligible candidates, not raw client data. Recheck target eligibility, line of sight and cooldown before damage. Finished wave accounting is not victory or reward authorization.

Crystal Defense is an open-lane, fixed-pad cooperative in-memory example. Keep tower purchases, damage, enemy positions and team currency server-owned; no arbitrary client positions or economy writes. Shared spending and balance tuning need Studio tests before production use.

TowerUpgrade is private per pad, uses the original non-yielding coins ledger and never authorizes gameplay on its own. Validate actor, pad, phase and request budget; reset state with the owning match. Crystal Defense target and spending controls are shared team decisions, not individual ownership.

TowerUpgrade sale requires current level/revision and a verified phase; engine cleanup follows successful ledger mutation. Revision is scoped to the state instance, not a global request token. EnemyProfile is fixed trusted configuration, not client input. No live balance or durable settlement guarantee.

SplashTargets only selects authorized secondary IDs from trusted server-built candidates; recheck actual hit eligibility and apply each target's resistance. Keep cosmetic effects bounded and independent of damage decisions. Do not claim Studio or performance validation from compilation.

FarmPlot/FarmSession require original private non-yielding CropPlot and ResourceLedger. Validate actor, session, slot, proximity and request budget before actions; revisions are instance-scoped. Configure only intended shop exchanges. Capacity failures must leave crops ready; no durable or offline farming claims.

Harvest Valley uses private per-player in-memory farm state and fixed market offers. Verify assignment, current character, proximity and shared action budget before mutations; never authorize using client attributes. Disconnect discards progress and frees the farm. No offline growth, persistence or Studio certification.

CropPlot.accelerate is a trusted primitive, not a payment or repeat guard. Prefer FarmPlot/FarmSession watering for one-use per plant and resource debit; derive time/boost from server config. Well refill must validate actor and proximity and use bounded private balance. No persistence or Studio certification.

QuestChain must receive exactly-once verified server gameplay events, not raw client counters. Rewards are instance-local; use the original private non-yielding modules and do not reset the chain to retry claims. No durable or reconnect-safe guarantee.
