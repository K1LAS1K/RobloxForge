# Re-review of historical interactions

Exact source: Old-Open-Source-Levels-master.zip, verified MIT archive. Reopened binary source, names and parent hierarchy. Full source bodies read for selected pinball bumpers/controls/score forwarding, sword plate and heal scripts, and Happy Home TV and HouseDoor.

Pinball bumpers have their intended Ball-only check commented out; they assign velocity to arbitrary touched parts, increment shared score, and wait without per-ball cooldown. Original launcher clones balls without a total cap; old flippers use BodyForce. The old score watcher clones IntValues for display. Replacement uses a capped server-owned ball folder, per-ball per-bumper cooldown, original score weights, bounded lifetimes and local score state. Original digit display is not restored.

Sword plates use a 10% chance every 2 seconds, a warning, 1s fade and 5s disappearance. Heal pad refills to MaxHealth, with recharge checked by a periodic 30s loop; original check accepts any Humanoid. Replacement retains the timing and validates actual living player character and pad distance; practice sword uses server raycasts, fixed damage and equipped ownership. No original weapon code kept.

Happy Home TV preloads two external image URLs and alternates them for 3s. HouseDoor waits without bounds for many named children, uses old BodyPosition/Weld physics and owner/friend/group modes. Replacement uses local color flicker and explicitly PUBLIC visual door, not the old permission contract. Door stays open when obstructed. Vehicle and other door scripts remain disabled. These are code review and adaptation decisions, not a malware finding.

See games/heritage/interaction-slots.json for exact hash, parent and count constraints; games/heritage/interactions for actual reusable script code. Static validation only; Studio pending.
