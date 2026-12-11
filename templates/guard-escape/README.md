# Guard Escape

Original MIT source example: evade a server-controlled spherical sentinel and reach the green exit. Eight static obstacles on a 9x9 grid. The sentinel patrols, detects living players using range and wall raycasts, chases, searches the last known grid cell, returns home beyond its leash, and deals 12 damage at most once every 1.2 seconds when close and visible. A successful exit prompt counts once per character life and removes that character from target selection until respawn. HUD shows sentinel state and escape count. No custom remotes, persistent scores or external assets.

Build: `python forge.py place --example guard-escape --output GuardEscape.rbxlx`. Open in Studio and test with one or more players.

Movement is fixed-height, anchored, kinematic XZ stepping along static grid waypoints, not a Humanoid or Roblox PathfindingService controller. Walls are authored to match grid obstacles; moving geometry, vertical navigation, swept collision and network movement anti-cheat are not supported. The sight ray checks only the authored walls. The exit checks server-observed distance; this is a casual demo, not a competitive reward system. All stats reset on server leave.

Studio acceptance pending: patrol and wall avoidance, chase and search transitions, close-range damage, respawn, exit once per life, HUD updates, and multiplayer target selection. Rojo serialization and CLI tests do not prove gameplay correctness.
