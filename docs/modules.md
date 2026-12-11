# Module contracts

All modules are server-only, dependency-free and in-memory. They do not create remotes or persist state. Import from ServerScriptService.Forge.

## Inventory
`Inventory.new(capacity)` accepts an integer 1..1e9. Call `inv:add(id, amount)`, `inv:remove(id, amount)`, and `inv:snapshot()`. Item IDs are 1–64 alphanumeric/underscore/hyphen characters. Mutations return true, or false and an error code (invalid_input, capacity, insufficient). Failed operations leave state unchanged; snapshots are detached. The game must validate item IDs against its own catalog and authorize grants.

## Progression
`levelForXP(xp)` returns floor(xp/100)+1. `grant(xp, amount)` returns new XP and level, clamped to 1e9 XP. Inputs must be nonnegative integers <=1e9; invalid values raise errors. Award amounts must originate from server logic, not client requests.

## RateLimiter
`new(rate, burst, clock?)` creates a limiter; rate is tokens/second, burst is maximum token count (>=1). `allow(userId, action)` consumes one token if possible. Use only server-defined bounded action identifiers. `clear(userId)` must be called on PlayerRemoving. This is a traffic control, not authorization or exploit prevention on its own.

## Verification
Open the Rojo-built place in Studio and press Play. SmokeTest checks valid and invalid inputs, independent player/action buckets, refill and snapshots. The tests have not yet been executed in Studio.

## Gameplay kit (independent examples)
The four modules in [library/gameplay-kit](../library/gameplay-kit/README.md) are separate from the server Forge framework; select server/client authority as documented. The WeightedPool, CheckpointState and SpectatorRoster pure specs run together, while CosmeticEffects requires Roblox Studio.

## Server-owned systems (independent examples)
See [contracts and integration](../library/systems/README.md) for Cooldowns, ComboState and ResourceLedger. Each is isolated in-memory state; trusted inputs and game-specific authorization remain the caller's responsibility. CLI specs registered; Studio pending.

[Multiplayer and objective contracts](../library/systems/README.md#multiplayer-and-objective-primitives): party, FIFO matching and multi-objective progress. In-server only; invitation, teleport and persistence integration are game-specific.

[ResourceNode and ExpeditionState](../library/systems/README.md#gathering-and-composed-quest-example) expose server-only bounded resource replenishment and an in-memory fixed quest/reward composition. The caller owns eligibility and scheduling.

[Economy, equipment and skills](../library/systems/README.md#economy-equipment-and-skill-progression): server fixed-price exchanges, ownership-backed selections and prerequisite graph; see caller authorization and reconciliation requirements.

[Combat/NPC contracts](../library/combat/SYSTEMS.md): Vitality, StatusEffects and ThreatTable. Integrate only after server authorization; exact expiry, bounded state and detached snapshots are specified.

[Racing and farming contracts](../library/systems/README.md#racing-and-farming) describe race gate order, timeout and crop growth/harvest. Caller owns physical gate verification and plot/inventory authorization.

[Save scheduling and migration](../library/persistence/README.md#save-scheduling-and-migration) provides pure scheduling tickets and explicit example schema validation; no automatic DataStore operations.

## Registry API index and CLI coverage
All original registered modules now have API signature metadata in registry.json. Discover exact files and declared methods with forge_discover.py; read source for complete behavior. Inventory, Progression and RateLimiter now have pure CLI specs. RateLimiter remains dependent on a fixed server-defined action allowlist and caller cleanup; it is not the bounded RemoteBudget implementation. Engine datatype specs require an appropriate Roblox host and are not executed by the standard CLI.

[Session security contracts](../library/security/SESSION-SECURITY.md): PayloadSchema, SessionGate and ReplayWindow. Server identity and action authorization remain caller responsibilities; no durable exactly-once guarantee.

[Team play and event contracts](../library/systems/README.md#team-play-and-timed-events): team membership, score match, explicit event windows. Server authorization and engine integration remain game-specific.

[CapturePoint](../library/systems/README.md#control-point-capture) handles sampled exclusive capture and scoring; integrate with TeamRoster and TeamScore as in Control Arena.

[Dialogue and reputation](../library/systems/README.md#dialogue-and-reputation): bounded branching NPC conversations and server-owned faction scores. No NPC engine, text filtering service integration, persistence or durable rewards.

[GridPath and SpatialIndex](../library/world/README.md) supply bounded pure navigation and entity lookup; no engine controller or physics verification.

[WaypointCursor and NpcDecision](../library/world/README.md#npc-decisions-and-route-progression) are bounded pure state utilities for navigation and NPC intent. The caller implements actual movement, perception and combat authorization.

[In-memory trading and quest rewards](../library/systems/README.md#in-memory-trading-and-quest-rewards) provide a separate multi-account ledger, revision-checked consent, and fixed objective reward delivery. No durable cross-player or cross-server transaction.

[TradeCoordinator](../library/systems/README.md#in-memory-trading-and-quest-rewards): one trade per participant, bounded session lifetime and account-incarnation checks; server-local only.

[TradeInvites](../library/systems/README.md#trade-invitation-consent): recipient-authorized ephemeral invitation consent and bounded coordination, separate from network authentication or persistent transfers.

[TradeProtocol](../library/security/TRADE-PROTOCOL.md): exact-arity bounded scalar decoder specific to Trade Plaza, not authorization.

[PeriodClock, DailyReward and RecurringObjectives](../library/systems/PERIOD-REWARDS.md): fixed-duration windows, one in-memory claim per period and stale objective-event rejection.

[RewardRecord and RewardStore](../library/persistence/REWARD-STORE.md): strict single-key periodic reward transform and injected UpdateAsync example; separate schema and mock-only testing.

RewardStore 3.6 exposes read and reconcile with an injected cache-bypassing reader; observations do not establish per-request receipts or runtime guarantees.

[PlayerStats, AchievementBook and Scoreboard](../library/systems/ACHIEVEMENTS.md): bounded stat batches, fixed milestone rewards and deterministic local rank ordering.

[RaceMotion and RaceGateTiming](../library/systems/RACE-GUARDS.md): sampled horizontal movement budget and ordered gate timing, not competitive anti-cheat.

[WaveDirector and TowerTarget](../library/systems/DEFENSE.md): scheduled bounded reservations and deterministic eligible target selection; engine composition remains separate.

[TowerUpgrade](../library/systems/DEFENSE.md): fixed tiers, shared ledger purchase and four target modes.

[EnemyProfile and TowerUpgrade sales](../library/systems/DEFENSE.md): fixed enemy archetypes and revision-checked partial refunds.

[SplashTargets](../library/systems/DEFENSE.md): bounded deterministic secondary target selection, no damage or engine side effects.

[FarmPlot and FarmSession](../library/systems/FARMING.md): bounded seed debit, retryable harvest and multi-plot shop composition.

[4.7 watering](../library/systems/FARMING.md): trusted crop acceleration, revision-checked once-per-plant water debit and farm slot delegation.

[QuestChain](../library/systems/QUEST-CHAIN.md): sequential verified-event objectives and capacity-safe in-memory stage rewards.
