# Independent world-system patterns

Five standalone original implementations informed by the owner's separate game project. No donor code, assets, private repository links, game-specific IDs or secrets are included. Each module is opt-in, dependency-free, and includes a pure Luau CLI spec registered in `registry.json`. Status: authored and statically reviewed; CLI and Roblox Studio runs pending.

| Module | Authority | Contract |
| --- | --- | --- |
| [action-fence](../../library/combat/ActionFence.luau) | server | Prevent late, duplicate or superseded combat impacts and delayed callbacks. |
| [spatial-index](../../library/gameplay/SpatialIndex.luau) | shared | Bounded exact-radius search for world prompts, pickups, NPC candidates and streamed objects. |
| [barter-session](../../library/gameplay/BarterSession.luau) | server | Revision-aware two-party offers, stale confirmation rejection, and all-or-nothing in-memory inventory exchange. |
| [session-lease](../../library/persistence/SessionLease.luau) | server | Pure ownership predicates and immutable top-level lease transforms; not integrated with StoreAdapter. |
| [proximity-gate](../../library/security/ProximityGate.luau) | server | Fail-closed server-side 3D proximity, life and readiness predicate. |

## Integration rules

- **ActionFence:** one active ticket per action channel/entity. Call begin using server monotonic time; consume at impact, execute only on resolve. Cancel on death, despawn, stun, replacement or round change. A wait result can be rescheduled; an expired ticket is discarded. Never transmit the ticket to clients.
- **SpatialIndex:** coordinates are X/Z only. Update on movement, remove on destruction/stream-out, and use the returned IDs only as candidates. Maximum query radius is 16 cells, maximum stored entries are configured at construction. For server actions re-check live 3D positions, eligibility and line of sight.
- **BarterSession:** server creates distinct participants, item catalog and TTL. Display offers/revision to clients; validate participants, proximity, ownership, and rate before each request. Acceptance is revision-bound; settlement revalidates current inventory and changes both tables without yielding. Use only ordinary mutable server inventory tables, not remote payloads. Do not present this as a durable cross-profile transaction: crash recovery, atomic persistence across keys, escrow and disconnect policies are not implemented. Cancel on disconnect or invalid context.
- **SessionLease:** generate a unique server-only token per ownership attempt; call acquire/renew/release in the same UpdateAsync callback as schema checks and authorized writes. Pass a common server wall-clock time, not client time or process-local monotonic time across servers. Check confirmed ownership and a safety margin before mutations. Freeze on ambiguous service outcomes. Validate/migrate the surrounding profile separately; the module does not check schema versions and shallow copies the outer record only. It is deliberately separate from StoreAdapter, whose current ProfileState format does not preserve lease fields.
- **ProximityGate:** compute offsets from live server instances, and combine this predicate with target identity, ownership, permissions, line of sight and a bounded RemoteRouter. Client prompt text or a client-supplied position is not proof of presence.

## Validation

Run `python tools/test_luau.py --luau /path/to/luau --compiler /path/to/luau-compile`. The runner compiles registered modules and runs pure specs. Engine integration requires isolated Studio multiplayer tests (late hit/respawn, streaming, simultaneous trade requests, disconnect, DataStore contention and clock skew). No live services or asset loading are performed by these modules.
