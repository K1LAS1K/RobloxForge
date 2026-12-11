# Local code library
Reviewed educational code and original standalone utilities, kept separate from runtime src/. Read the per-source license. Do not mass copy into Studio scripts. Use imports selectively and test in an isolated place.

- third-party/packt/Chapter03: three short, verbatim introductory examples (booleans, numbers, dictionaries). Static text review found no networking, asset loading, or dynamic execution. No runtime test performed.
- animation/PropSampler.luau: pure keyframe interpolation utility for positional and angular prop motion; not automatically installed or tested in Studio.

For new game mechanics, see the knowledge base, then add reusable server/client/shared modules with contracts and tests to src/.

Four additional original Packt Chapter03 examples are stored locally: Table, Vector, Instance and String. See Chapter03/README.md for context and review limitations. No imported example runs automatically.

## Current module index
[Registry](../registry.json) indexes 22 original independent modules with authority, paths, and test metadata. [Persistence](persistence/README.md), [UI](ui/README.md) and RemoteBudget in security/ are new reusable primitives. Reviewed Packt reference examples are under third-party/packt; five further files are documented in ADDITIONAL-EXAMPLES.md. CLI tests run only original explicitly selected modules; Roblox engine-dependent modules are compiled but not executed by CLI. Studio remains necessary for engine behavior.

## New modules
StoreAdapter connects ProfileState to a caller-provided DataStore-compatible object with bounded read retries, revision-aware writes and freeze on ambiguous outcomes. RemoteRouter bounds and validates flat payloads, using RemoteBudget; WavePlan schedules deterministic enemy waves. All three have CLI mock or pure specs. See persistence/ADAPTER.md and security/REMOTE-ROUTER.md. Registry: 25 modules. No live Roblox services tested.

[Gameplay kit](gameplay-kit/README.md): four independent modules and a pure Luau test candidate. [Packt game components](third-party/packt-game-components/README.md): five exact uploaded-source-matched reference files, not runtime dependencies.

[Sparse voxel grid](voxel/README.md) — bounded pure data structure with negative coordinates and allocation-free reads; CLI spec included.

[SoccerMatch](gameplay/SoccerMatch.luau): pure round-token guarded scoring, win state and restart module with CLI spec.

[Reviewed Packt references](third-party/packt-reviewed-reference/README.md): twelve additional exact uploaded source examples, inactive format with review notes.

[DesertTrip](gameplay/DesertTrip.luau): pure bounded vehicle trip simulation and CLI spec.

[Server-owned systems](systems/README.md): cooldowns, combo streaks and atomic resource transactions, with separate pure CLI specs. Select them using [Forge Pack](../tools/FORGE-PACK.md).

[Multiplayer and quest systems](systems/README.md): PartyRoster, MatchQueue, ObjectiveSet. Standalone Rojo starters can be generated with [Forge Project](../tools/FORGE-PROJECT.md).

[ResourceNode and ExpeditionState](systems/README.md): regenerating finite gathering nodes and a composed quest/reward example, used by the [Crystal Expedition template](../templates/crystal-expedition/README.md).

[Economy, equipment and skill progression](systems/README.md#economy-equipment-and-skill-progression): fixed catalog exchanges, inventory-backed equipment, skill graph validation and cross-module CLI integration.

[Combat and NPC primitives](combat/SYSTEMS.md): private vitality, timed effect stacking, bounded threat ranking and composition tests.

[RaceProgress and CropPlot](systems/README.md#racing-and-farming): ordered race gates/laps with timeout, and finite timestamp-driven crop growth. See [genre presets](../tools/FORGE-GENRE.md) for selection.

[Persistence helpers](persistence/README.md): bounded save scheduling and explicit sample schema migration. Live DataStore integration remains the game author's responsibility.

[Session and payload security](security/SESSION-SECURITY.md): schema validation, generation/sequence checks, recent-key window and RemoteRouter composition example.

[Team play and timed events](systems/README.md#team-play-and-timed-events): bounded roster, deterministic assignment, team score targets and event windows.

[World and navigation primitives](world/README.md): static grid shortest paths and bounded 2D entity radius queries.
