# Coding Roblox Games Made Easy — selected code review

Source: [PacktPublishing/Coding-Roblox-Games-Made-Easy](https://github.com/PacktPublishing/Coding-Roblox-Games-Made-Easy), supplied snapshot, MIT, copyright 2020 Packt. 39 Lua files, two place demos, 55 images. Both places received static scan. Selected source excerpts examined; full source audit pending. The notes below are original design recommendations, not copied code.

## Chapter 3–4: learning map
File inventory shows examples of booleans, numbers, strings, tables/dictionaries, vectors, CFrame, events/methods, instances, conditionals, loops and functions, then modules, local scripts, services, remotes and body movers. Use as a learning sequence. BodyMoverExamples.lua is a historical reference; consult current physics APIs.

## Chapter 5: obby
- Server/Data.lua: in-memory per-player state, defaults for Coins and Stage, deep-copy function and datastore load. Observed recursive retry on failure: replace with bounded retries/backoff and distinguish missing data from failed load. Test shutdown, load failure and concurrent sessions.
- Server/PartFunctions.lua: character/player lookup from touched parts, lethal/damage hazards and stage spawn handlers. Observed shared debounce in damage handler; use per-player/per-hazard cooldown if gameplay requires independent hits. Validate character/humanoid existence and stage authorization.
- Server/Monetization.lua: sample asset insertion and product dispatch with placeholder ID. Use server-owned allowlisted assets, audit asset content and implement verified idempotent receipts before production. No monetization integration claimed.

## Chapter 6: battle royale
- Server/GameRunner.lua: competitor list, minimum player threshold, intermission, round duration, reward amount, replicated message/remaining and player-spawn flow. Derive explicit Idle/Lobby/Countdown/Playing/Results/Cleanup state machine. Test disconnects, resets, timeout, ties and empty spawn lists.
- Server/Loot.lua: enumerates loot spawn points, removes prior model, randomly clones a weapon and converts parts into an anchored display. Derive server-owned loot table with validated pickup, single-consumer claim and cleanup. Handle empty pool and missing models.
- Server/Weapons.lua: server receives hit/replication remotes and checks range, nonzero direction and angular alignment. This is not complete hit validation. Add server-derived origin/weapon stats, equip/ownership/ammo/fire cadence, finite values, line-of-sight, team/alive rules and rate limit. Test adversarial inputs; never award damage based solely on claimed target.
- Server/Data.lua: default Coins, Wins, Kills, session cache and recursive load retry. Same persistence improvements as chapter 5.
- Client file inventory includes Display, LocalHandler, Replication, Settings, Spectate, ToolHandler, UIHandler. Inspect full implementation before integrating UI or spectator behavior.

## Suggested RobloxForge deliverables
Reusable checkpoint service, hazard service, round controller, spawn selector, weighted loot service, authoritative combat validation, spectator state and profile persistence. All planned candidates, not implementations or runtime-tested ports.
