# Game development cookbook (original implementation guidance)
Start with a playable loop, an authoritative server state, an input/presentation client, configuration data, and a test place. These are recipes and module design targets, not claims of installed functionality. Keep generic systems independent of a specific genre.

| Genre | Core loop | Reusable systems |
|---|---|---|
| Obby | reach checkpoint, avoid hazards, finish | checkpoint, hazard cooldown, respawn, timed leaderboard |
| RPG | explore, fight, loot, upgrade | inventory, stats, XP, NPC behavior, quests, equipment |
| Survival | gather, craft, build, survive | resource nodes, recipes, placement validation, weather, save |
| Tycoon | earn, purchase, expand | currency ledger, plot ownership, purchase validation, upgrades |
| Simulator | repeat action, upgrade, unlock area | progression curves, cooldowns, storage, gates, economy |
| FPS / arena | join match, fight, score | round state, spawn, teams, weapon validation, spectator |
| Tower defense | place towers, defeat waves | wave scheduler, target selection, placement, economy |
| Racing | drive, pass ordered gates, finish | vehicle controls, race state, checkpoint order, timing |
| Horror | explore, solve, evade | interaction, puzzles, NPC perception, sound, lighting |
| Social / roleplay | customize, interact, socialize | emotes, cosmetics, permissions, safe chat, persistence |
| Farming | plant, wait, harvest, trade | growth timestamps, plot ownership, harvest validation |
| Puzzle / party | solve or compete in rounds | board state, turn timers, minigame registry, scoring |
| Open world | explore and discover | streaming-safe state, resource distribution, navigation |

## Common contracts
- Use a server-owned catalog with stable IDs. Clients request actions, never final rewards.
- Save schema version and migrate validated data; distinguish failed load from new data.
- Model game states explicitly. Disconnect and timeout paths must end or clean up correctly.
- Keep assets modular and tagged; separate visuals from collision and gameplay triggers.
- Pool effects if profiling shows allocation spikes; limit remote traffic and per-frame work.
- Use local UI previews and touch/gamepad bindings; provide readable text, configurable volume and visual feedback.
- Test with two clients, invalid inputs, repeated requests, missing instances, lag, device emulation, and simulated save failures.
- Use assets/manifest.json and knowledge/asset-ids.json to discover local vs remote resources. Import actual files manually or through reviewed tooling; do not assume IDs grant permission.

## Curated module selections
The 13 genres above now have concrete registered module selections in [genre-presets.json](../templates/genre-presets.json). Use [Forge Genre](../tools/FORGE-GENRE.md) to inspect dependencies and export a starter. The selections are original implementation guidance, not evidence that all genre features are complete. Each preset description identifies important missing game-specific composition.
