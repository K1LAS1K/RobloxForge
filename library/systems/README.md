# Server-owned systems

Original Luau modules (MIT), no Roblox services, external assets, or network calls. Copy only selected modules; use one instance per player/actor and discard on removal. CLI specs are registered; Studio and live gameplay are pending.

| Module | API | Purpose |
|---|---|---|
| [Cooldowns](Cooldowns.luau) | new(durations), gate.tryUse(id, now), gate.remaining(id, now) | Bounded per-ability cooldowns with rollback rejection; duration in seconds. Unknown ability or invalid clock returns false/nil. |
| [ComboState](ComboState.luau) | new(window, maximum), combo.hit(now), combo.get(now), combo.reset(now) | Capped streaks with expiry at the exact window boundary; invalid/backward times rejected. |
| [ResourceLedger](ResourceLedger.luau) | new(caps, initial?), ledger.apply(deltas), ledger.snapshot() | Atomic single-actor integer currency/material updates; invalid input, insufficient resources or capacity errors leave all balances unchanged. |

Server integration: authenticate the player, validate the action and ownership, check the game's actual distance/target and rate limits, then use a trusted server clock. Only server code chooses ability IDs, costs, deltas, and eligible combo hits. Never pass a client payload straight to apply or hit. Cooldowns are not authorization; do not consume one before all other eligibility checks unless that is intended. These objects are in-memory, not cross-server or durable. For persistence see ../persistence/README.md.

Example: construct a ledger with caps {coins = 1000, ore = 100} and initial {coins = 50}; a server-approved purchase can apply {coins = -10, ore = 1} in one non-yielding call. Replicate a detached snapshot, not the ledger object.

## Multiplayer and objective primitives

- [PartyRoster](PartyRoster.luau): `new(owner,capacity)`, leader-only add/transfer, self-leave or leader remove, deterministic oldest-member succession. Empty parties are closed. The game must verify invitations/consent, player identities and exclusive membership across parties; discard empty rosters. Positive real user IDs only.
- [MatchQueue](MatchQueue.luau): `new(capacity)`, join/leave/count/snapshot/take(size). FIFO, duplicate prevention, all-or-nothing insufficient batch, bounded 1000 players. The caller must check eligibility, remove disconnected players and handle assignment failures; no cross-server MemoryStore or teleporting.
- [ObjectiveSet](ObjectiveSet.luau): `new(targets)`, record/snapshot/complete/claim/isClaimed. Up to 64 objectives with capped positive integer increments, completion and in-memory one-time claim. Only use trusted validated events. Claim does not grant rewards; integrate a transactional/idempotent persistent reward flow separately. No durable exactly-once guarantee.

All three expose detached snapshots, no external dependencies, and independent pure Luau specs. Studio runtime is pending.

## Gathering and composed quest example

- [ResourceNode](ResourceNode.luau): `new(capacity,refillSeconds)`, `take(now)` consumes one unit if available, `snapshot(now)` returns stock and seconds until refill (nil/nil for invalid or backward timestamps). Refills to full at the depletion deadline, not incrementally. Use a trusted monotonic server clock. No scheduler or player authorization.
- [ExpeditionState](ExpeditionState.luau): `new(Ledger,Objectives)` injects ResourceLedger and ObjectiveSet; `canCollect(kind)`, `collect(kind)`, `claim()`, `snapshot()`. Fixed 3 crystal / 2 ore goal and 25-coin exchange, one reward per in-memory session. Non-yielding private composition, not a persistent transaction. The game owns node/distance/cooldown checks and never forwards untrusted amounts. See the Crystal Expedition template for integration.

## Economy, equipment and skill progression

- [ShopCatalog](ShopCatalog.luau): `new(offers)`, `quote(id,side,quantity)` returns cost or nil and reason; `exchange(ledger,id,side,quantity)` applies trusted fixed prices to a private ResourceLedger. Offer fields: currency, item, buy, sell (zero sell disables selling). Quantity 1–100. Prices copied, resource pairs unique, sell <= buy for the same offer. A multi-currency/multi-offer economy still needs game-wide arbitrage review; not a stock or real-money system. Server must validate access to the shop, permitted offer IDs and rate limits.
- [EquipmentLoadout](EquipmentLoadout.luau): `new(slots,itemSlots)`, `equip(item,owned)`, `unequip(slot)`, `reconcile(owned)`, `snapshot()`. One selected item type per slot; pass a trusted detached inventory snapshot. The game must reconcile immediately after every inventory change (e.g. sale), then recompute stats from server-owned definitions. No inventory transfer, equip animation or character attachment is performed. Do not trust client ownership tables.
- [SkillTree](SkillTree.luau): `new(definitions,initial,cap)`, `grant(amount)`, `unlock(id)`, `snapshot()`. Definitions use {cost,requires}; max 128 skills, 32 prerequisites per skill, reject duplicates, missing nodes and cycles. Unlock once, only after prerequisite completion and sufficient points; grants reject overflow. No persistent unlock or respec. Only trusted server events grant points.

[EconomyIntegration.spec.luau](EconomyIntegration.spec.luau) exercises buy/equip/sell/reconcile and skill unlocking using the original modules. It is run explicitly in the original-module CI workflow. These examples are in-memory and non-yielding, not durable transactions. Roblox Studio and production integration are separate checks.

## Racing and farming

- [RaceProgress](RaceProgress.luau): `new(gates,laps,start,timeout)`, `pass(gate,now)`, `snapshot(now)`. Sequential gate IDs start at 1; crossing the final gate completes a lap. Timeout is inclusive, finish duration is frozen, and backwards/invalid timestamps reject. The caller must validate actual gate overlaps, minimum travel time, race generation, vehicle and player eligibility. No leaderboard or vehicle controller.
- [CropPlot](CropPlot.luau): `new(definitions)`, `plant(id,now)`, `snapshot(now)`, `harvest(now)`. Fixed crop duration and yield copied from trusted definitions; one crop per plot; ready at exact deadline, one harvest. Authorize plot ownership and distance, check inventory capacity and seed cost before mutation, deliver harvest in the same non-yielding trusted operation. Not a persistent transaction; no offline growth or real-money economy.

## Team play and timed events

- [TeamRoster](TeamRoster.luau): new(definitions) accepts 2–16 named teams with capacities 1–100. assign(id,name) atomically moves a player if the destination has room; autoAssign(id) picks lowest fill fraction, alphabetic ties, or returns existing team. teamOf, remove, snapshot. Caller validates membership permissions, disconnect and team switching policy; no Roblox Teams objects or skill matchmaking.
- [TeamScore](TeamScore.luau): new(teams,target,start,duration), add(team,points,now), snapshot(now). Score target ends match immediately; at inclusive timeout highest unique score wins, ties draw. Snapshots copy scores; elapsed freezes at finish. Rejects post-finish awards and backward time. Instantiate one match per round and validate server-authorized score events and round identity; no rewards or player stats.
- [EventSchedule](EventSchedule.luau): new(definitions) accepts up to 128 explicitly configured windows, each active on [start,finish). status(id,now), active(now) in alphabetical order, nextBoundary(now) returns earliest strictly future boundary or nil. Uses a trusted monotonic clock; no recurring calendar, tasks, live operations or persistent event reward claims. Multiple simultaneous windows are allowed.

TeamMatchComposition.spec.luau demonstrates the three modules together, not a complete Roblox match implementation. Server must validate actual gameplay events before awarding points; never allow arbitrary client score input. The arena, RPG, open-world, puzzle, social and racing module presets have been expanded accordingly. Studio playtesting remains separate from CLI checks.

## Control point capture

[CapturePoint](CapturePoint.luau): new(teams,captureSeconds,scoreSeconds), step(occupancy,dt) returns scoring team (or nil), whole points and phase; snapshot returns detached owner/challenger/progress/phase. Trusted occupancy counts, 2–16 teams, dt 0–1 second. Exclusive occupancy captures over continuous sampled time; contested/empty resets progress and score carry, not ownership. No score on capture step. Once held, exclusive presence accumulates points. Invalid inputs leave state unchanged. Caller must verify positions, alive status, team membership, elapsed time and game rules; not physics or movement anti-cheat. See Control Arena for integration.

## Dialogue and reputation

- [DialogueSession](DialogueSession.luau): compile(definitions) copies a graph of at most 128 nodes, up to 8 choices per node. Nodes use {text,choices}; choices use {id,text,next?,action?}. open(start,maxSteps) creates a private per-conversation state, allowing cycles only within the bounded step count. snapshot exposes text and choice IDs, never next/action. choose(expectedRevision,id) rejects stale or unavailable choices, advances once and returns an optional trusted action ID. A terminal choice or step exhaustion closes the conversation; a zero-choice node can be closed explicitly. close() ends it. Revision is session-local, not an authentication token: validate NPC identity, session generation, player proximity, availability and rate limits separately. Only trusted static text is supported; filter user-authored text separately. Action execution and quest/reward authorization are caller responsibilities, not automatically triggered by the graph.
- [FactionReputation](FactionReputation.luau): new(definitions) configures up to 64 factions with integer minimum, maximum and initial scores in [-1000000,1000000]. get, meets, apply and snapshot. apply validates every delta before mutating any faction; out-of-bounds changes reject the entire transaction. No persistent state or automatic faction effects. Use server-defined changes and check quest eligibility before applying.

DialogueComposition.spec.luau illustrates a private dialogue leading to an ObjectiveSet update and reputation increase in a fixed non-yielding example. Not a general cross-module atomic transaction or durable reward delivery. Validate authorization before advancing a dialogue choice and design explicit failure handling for real gameplay effects.

## In-memory trading and quest rewards

- [TradeLedger](TradeLedger.luau): new(caps,capacity), open(id,initial), snapshot(id), remove(id), exchange(a,b,fromA,fromB). One private server-owned object, up to 1000 positive integer account IDs, 128 resource types. Exchange checks gross outgoing ownership and both post-exchange capacities before committing either account. Positive quantities only; no partial changes. Separate from ResourceLedger: do not maintain two authoritative balances for the same inventory. Removing an account discards its state; cancel its sessions before removal or ID reuse. generation(id) returns a unique account incarnation within this ledger; TradeSession rejects removed/reopened accounts.
- [TradeSession](TradeSession.luau): new(ledger,a,b), snapshot(), setOffer(id,expected,raw), accept(id,expected), cancel(id). Each successful offer edit increments a session-local revision and clears both approvals. A second approval on the same revision invokes the original TradeLedger synchronously. Failure closes the session; a completed session cannot repeat. At most 9999 edits. The original ledger's generation is captured at construction and checked before snapshot/offer/accept; a removed or reopened account cancels the session. The caller validates identities, invitation consent, distance, session generation, timeout, disconnect, item restrictions and rate limits. Do not expose arbitrary IDs or raw ledger methods. No escrow, account locking, durable exactly-once, cross-server transfer or real-money trading.
- [QuestReward](QuestReward.luau): new(objectives,ledger,rewards), claim(). Inject the original private ObjectiveSet and ResourceLedger, both non-yielding. Fixed copied positive reward amounts; incomplete or claimed objectives reject. Capacity failure leaves the objective unclaimed and can be retried. Successful grant immediately marks that same objective set claimed. The caller validates player/quest ownership and eligibility; never mix arbitrary injected implementations or expose either underlying state for independent mutation. No persistent transaction or recovery across crashes.

These are pure in-memory systems, not production trading or durable reward services. Server integration, abuse testing, persistence design and Studio acceptance remain separate.

[TradeCoordinator](TradeCoordinator.luau): new(ledger,Session,capacity,ttl) injects original private TradeLedger and TradeSession module. At most 500 active sessions, fixed 1–600 second lifetime from creation (inclusive expiry), monotonic server-local clock, one active trade per participant. open returns a unique increasing session ID, snapshot is participant-scoped, setOffer and accept require participant ID, session ID and current offer revision. Terminal sessions release both participants; cancel and disconnect clean up, count(now) purges expired or invalidated sessions. Expiry is lazy on calls; schedule count from a bounded server loop if needed. No completed receipt history, session persistence or cross-server uniqueness. The caller must authenticate actor IDs, require invitation consent before open, validate distance/item restrictions and rate-limit all operations; use only one coordinator per ledger and never bypass it for concurrent sessions. No Roblox RemoteEvent adapter or live integration.

## Trade invitation consent

[TradeInvites](TradeInvites.luau): new(ledger,coordinator,capacity,ttl) uses the original private ledger and one original coordinator. Up to 500 pending invitations, one per participant (incoming or outgoing), 1–120 second lifetime, monotonic server clock shared with coordinator. send, participant-scoped snapshot, recipient-only accept/decline, sender-only withdraw, disconnect and count. Only acceptance creates a trade session; it consumes the invitation even if the coordinator is full. Pending invites expire at the deadline or upon account removal/reuse or active trade creation. disconnect clears pending invitation and active trade. The coordinator now exposes activeSession(actor,now) and a detached server-only activeSnapshot(now) for composition. Never replicate the full membership map. The caller must authenticate actor from the server connection, check proximity/eligibility at send and accept, enforce invite preferences/block lists and per-sender rate limits, and avoid directly opening trades outside the invitation flow. One pending invite is a deliberately simple policy; no offline delivery, anti-spam guarantees, persistent receipts or cross-server identity. All injected objects must be the original non-yielding implementations. The CLI spec exercises invitation through settlement, expiry, consent, account reuse and cleanup. Studio and RemoteEvent integration remain pending.

[Fixed-period rewards and objectives](PERIOD-REWARDS.md): PeriodClock, DailyReward and RecurringObjectives. Server time, private in-memory state, explicit period checks and reward capacity handling. No durable claim guarantees.

[Statistics, achievements and scoreboards](ACHIEVEMENTS.md): PlayerStats, AchievementBook and Scoreboard. Server-only bounded local state; no persistent rewards or global ranking.

[Race guard primitives](RACE-GUARDS.md): bounded sampled horizontal motion and gate timing, private per attempt.

[Wave and tower targeting](DEFENSE.md): WaveDirector plus TowerTarget and pure defense composition test.

TowerUpgrade adds bounded tier purchase and target-mode selection to the [defense contracts](DEFENSE.md).

[Farming transactions and sessions](FARMING.md): private FarmPlot and FarmSession modules with fixed-price shop integration.

[QuestChain](QUEST-CHAIN.md): private sequential quest stages and reward composition.
