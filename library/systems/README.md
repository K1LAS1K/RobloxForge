# Server-owned systems

Three independent original Luau modules (MIT), no Roblox services, external assets, or network calls. Copy only selected modules; use one instance per player/actor and discard on removal. CLI specs are registered; Studio and live gameplay are pending.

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
