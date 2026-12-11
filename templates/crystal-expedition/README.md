# Crystal Expedition

An original multiplayer gathering starter (MIT), not a restored third-party place. Four shared resource stations replenish eight seconds after depletion; each player independently collects 3 crystals and 2 ore, then exchanges them for 25 coins at the green desk. A HUD displays progress. No persistence, external assets, purchases or custom remotes.

From the RobloxForge root:

    rojo build templates/crystal-expedition/default.project.json -o CrystalExpedition.rbxlx

Open the generated place in Roblox Studio. Use Test > Start with two players to check contention, cooldowns, respawn, and claim isolation. Do not move the private modules to replicated storage. Source is dependent on the repo's original library modules; the root is not a playable project.

## Studio acceptance checklist (pending)

- Each player sees independent progress and exactly one reward; a premature claim is rejected.
- A full node supplies four units, then refills eight seconds after depletion; competing players share stock.
- Repeated interactions cannot bypass the per-player cooldown; out-of-range/dead-player prompts are rejected by server checks.
- Respawn preserves the current session; leaving/rejoining resets it. No claim survives server restart.
- On touch/gamepad, the native prompt and HUD are usable; no overlapping GUI.
- A server-controlled distance check is not full movement anti-cheat. This small open map has no walls; do not generalize to competitive games without additional validation.

The pure modules have CLI specs. CI checks source wiring and script compilation; a real Rojo build and Studio acceptance test are not claimed by those checks.
