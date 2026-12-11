# Combat and NPC state primitives

Original MIT, pure non-yielding Luau, independent of Roblox services. All state is private and server-owned. These modules complement CombatRules; they do not implement weapons, networking, hitboxes, pathfinding or authoritative movement.

| Module | Constructor and methods | Contract |
|---|---|---|
| [Vitality](Vitality.luau) | new(maxHealth,maxShield), damage(amount,resistance), heal(amount), restoreShield(amount), snapshot() | Resistance in [0,1], shield absorbs remaining damage first, health clamps to zero. Damage returns health lost, shield absorbed, newly died. Invalid inputs return nil/nil/false. Healing cannot revive. Recreate state on authorized respawn. |
| [StatusEffects](StatusEffects.luau) | new(definitions), apply(id,now), remove(id,now), snapshot(now), speedMultiplier(now) | Up to 64 known effects, duration 0.1–3600 seconds, 1–16 stacks. Reapply refreshes the whole stack expiry; expiry is inclusive at deadline. Additive speed modifiers clamp to [0,3]. Invalid/backward time rejects. |
| [ThreatTable](ThreatTable.luau) | new(capacity,lifetime), add(id,amount,now), remove(id), best(now,eligible), snapshot(now), clear() | Up to 256 distinct positive user IDs per NPC, score saturates at 1e9. Refresh expiry on positive threat; expire exactly at deadline. Highest eligible score wins, ties favor smaller ID. Full table rejects new IDs; no eviction. |

## Integration

1. Use server-verified ownership, target identity, team, distance, line of sight, movement policy and cooldown before applying damage.
2. Apply Vitality and update the engine health display from server state only; never maintain two independently authoritative health values.
3. Apply effects only for validated hits; recompute movement from a trusted base speed rather than multiplying the previous WalkSpeed. StatusEffects supplies a multiplier, not actual engine movement enforcement.
4. Add threat from trusted damage or other game-defined events. Build the eligible set server-side from alive, nearby, appropriate targets. Recheck before acting, remove departing players, and discard each NPC's state on destruction. ThreatTable is not an NPC pathfinder.
5. Use a monotonic server clock in seconds (e.g. time() in a single server session); never accept client clocks. No persistence, respawn scheduler, periodic damage or cross-server state.

All snapshots are detached. Individual specs and CombatComposition.spec.luau cover shield/resistance, death, stacking, exact expiry, tie-breaking, capacity, invalid inputs and an example of composition with CombatRules. CLI compilation and tests are distinct from Roblox Studio or multiplayer verification.

TowerTarget selects from bounded server-built XZ candidates; see [defense contracts](../systems/DEFENSE.md). Selection is not hit verification.
