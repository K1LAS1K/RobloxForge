# Server-owned systems

Three independent original Luau modules (MIT), no Roblox services, external assets, or network calls. Copy only selected modules; use one instance per player/actor and discard on removal. CLI specs are registered; Studio and live gameplay are pending.

| Module | API | Purpose |
|---|---|---|
| [Cooldowns](Cooldowns.luau) | new(durations), gate.tryUse(id, now), gate.remaining(id, now) | Bounded per-ability cooldowns with rollback rejection; duration in seconds. Unknown ability or invalid clock returns false/nil. |
| [ComboState](ComboState.luau) | new(window, maximum), combo.hit(now), combo.get(now), combo.reset(now) | Capped streaks with expiry at the exact window boundary; invalid/backward times rejected. |
| [ResourceLedger](ResourceLedger.luau) | new(caps, initial?), ledger.apply(deltas), ledger.snapshot() | Atomic single-actor integer currency/material updates; invalid input, insufficient resources or capacity errors leave all balances unchanged. |

Server integration: authenticate the player, validate the action and ownership, check the game's actual distance/target and rate limits, then use a trusted server clock. Only server code chooses ability IDs, costs, deltas, and eligible combo hits. Never pass a client payload straight to apply or hit. Cooldowns are not authorization; do not consume one before all other eligibility checks unless that is intended. These objects are in-memory, not cross-server or durable. For persistence see ../persistence/README.md.

Example: construct a ledger with caps {coins = 1000, ore = 100} and initial {coins = 50}; a server-approved purchase can apply {coins = -10, ore = 1} in one non-yielding call. Replicate a detached snapshot, not the ledger object.
