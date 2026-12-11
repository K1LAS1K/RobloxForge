# Multiplayer Studio acceptance checks

Use isolated local server and two clients; no live DataStores, HTTP, purchases or published production place. Run `python tools/verify_archive_restorations.py` first. The static verifier is not a substitute for Studio execution.

- Rocket Arena: check all eight lava parts, respawn/death count, server-facing shot, cooldown, obstruction, lethal hit KO, two players, bridge reset after 300 seconds and no duplicated tools.
- Haunted Mansion: validate cauldron cooldown and heal cap, color restoration, room scores per life, three reset groups and slow atmosphere transition; confirm no old external sounds or weapons are enabled.
- Timmy and the Killbots: ensure map spawn is accessible, cap of eight bots, no stuck or out-of-bounds bots, survival score, three hits per bot, death/respawn, leave/rejoin and multiple players. No legacy projectile or pathfinding fidelity claimed.
- Review Studio Output for exceptions, engine deprecation and physics issues; record actual results before marking any variant runtime verified. No guarantee of virus-free status.
