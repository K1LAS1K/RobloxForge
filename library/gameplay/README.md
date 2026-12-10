# Gameplay primitives

ClaimOnce is an original server-only, in-memory claim state for single-consumer loot, quest rewards and pickup models. It does not perform distance or permission checks and does not award currency or change health. Call only after server-side validation; do not expose directly to remotes. No persistence, cross-server synchronization or automatic reset. If granting can fail, the caller must design a transactional/recovery policy. The accompanying Luau test is not yet executed.

This is a small replacement building block for the reviewed legacy armor stand. For modern gameplay, combine with a bounded rate limiter, catalog and authoritative inventory. Do not copy the legacy contact script.

## Additional independent modules
RoundState: server-only elimination state with round generation, eligible roster, spawn-count check, deadline, winner/draw, explicit reset. Caller owns countdown, spawn selection, callbacks, cleanup and reward transactions. WeightedLoot: bounded weighted selection from a dense trusted catalog, injected random unit interval [0,1). Does not grant inventory or validate proximity. Both include test scripts, not yet executed in Luau or Studio.

LaunchPadRules: server-only pure Vector3 velocity target helper, retaining horizontal speed and refusing invalid/nonfinite values or ineligible requests. Caller validates actual touch, living character, cooldown, network ownership and configured speed. Not an event binding or force application; Roblox Studio test pending.

GridPlan provides exact-size seeded grass/forest/tower placement, capped at 1,024 cells. SpawnBudget reserves unique active IDs up to a configured limit and releases them on destruction or failure; does not itself instantiate NPCs. See templates/grid-world for the independent local tile starter. Tests added, execution pending.

## Education, crafting and progression
QuizSession: one server-owned pending question, id, deadline, replay rejection, session score. CraftingRules: atomic copy-on-success inventory transformation from a trusted recipe; no persistence. QuestProgress: one-objective bounded progress and one-time claim; grant must be coordinated with caller-owned transaction. TycoonLedger: bounded passive production with fractional carry and server-owned upgrade pricing, no offline income or persistence. Each has a standalone test file; Studio/Luau execution pending. Actual examples in games/original.
