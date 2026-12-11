# Crystal Defense

Original MIT cooperative fixed-pad tower defense example. One team per server, 105 starting coins, eight purchasable turret pads (35 coins each), 15-second initial build phase, five deterministic waves with eight-second intermissions, 20 base HP, six coins per defeated enemy and 20 between waves. Turrets automatically target the furthest-progressed living enemy within XZ range. The fifth wave includes a boss. Victory/defeat resets after 12 seconds; an empty server resets the match. All state is in memory.

Build: `python forge.py place --example crystal-defense --output CrystalDefense.rbxlx`.

Reuses WavePlan, WaveDirector, TowerTarget, Vitality, ResourceLedger and Cooldowns. The server owns anchored NPC positions, turret placement, shared economy, hit resolution and wave accounting. ProximityPrompt purchase requires an alive nearby player, local rate limit, unoccupied fixed pad and sufficient funds. No arbitrary placement, client-supplied damage, RemoteEvents, free-form navigation, individual ownership, persistence or real-money purchases. Shared team spending is intentionally cooperative; a teammate can spend the common budget. Movement is sampled kinematic motion, and target range is horizontal; no terrain occlusion in this open course. No balancing or gameplay verification claimed.

Studio acceptance pending: purchase from correct distance, repeated purchase and inadequate balance, two players competing for one pad, enemy movement and health, wave transitions, base damage, defeat/victory/reset, empty server cleanup and HUD. Rojo/source wiring checks are not Studio playtests.

4.2 adds three tower tiers (build 35, upgrade 45, upgrade 65 coins), damage 18/28/42 and horizontal range 27/31/36 studs. All towers retain a 0.65s firing cooldown. A separate Q / gamepad Y proximity prompt cycles first, last, nearest and strongest targeting. Both prompts share a player rate limit; server checks alive/proximity, current pad state and match phase. Reset replaces pad state and shared ledger. Shared spending and targeting are deliberately team-wide, no individual tower ownership. Pricing, visual prompt overlap and balance require Studio testing.
