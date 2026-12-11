# Reopened source snapshots — reusable toolkit

All seven supplied ZIP central directories were inspected, root READMEs read, and available root licenses opened. Counts below exclude directories; direct place counts use .rbxl/.rbxlx suffix only, not nested archives or documentation examples. Hashes identify the exact supplied ZIP bytes, not upstream current state.

| Archive | Files | SHA-256 |
|---|---:|---|
| Biggest_Uncopylocked_Roblox_Games_Library-main.zip | 778 | 4b2d030780e5d6bfd7fcf59a3ddc2689af471d5d037970a50c8009c921c58778 |
| Coding-Roblox-Games-Made-Easy-main.zip | 98 | 0c4d0d841f2afe25c01726a3cf6d4f7933273e65bb645120375208ce97c28ce4 |
| Old-Open-Source-Levels-master.zip | 35 | b21a9cf2d05105a303c76d2b4499232a1b556c973fe847475780f3d413a5bccc |
| RobloxGames-main.zip | 7 | f5ca61e87579c5830fa20d5917e9a29df403a7a32d2f714460ac6c6e3bdca157 |
| creator-docs-main.zip | 9535 | 902d6954ebdcf6bec15baede2140982b386f094be848e4494b9717505ef001c4 |
| roblox-additive-game-main.zip | 34 | 06e92ddaa89916cc08a29dbabb64a198e023a04f59e7a428b2811bdc4c2fb815 |
| useful-roblox-resources-main.zip | 5 | 0e6a52bdc876146d5fadb04374f1ff0465104982550bad5f42a993ff129f41d3 |

Targeted design evidence:
- Creator Docs content/en-us/scripting/events/remote.md and scripting/security/client-server-boundary.md openings distinguish client/server communication and abuse risk. New modules take trusted server inputs; no remotes installed.
- Additive README and openings of src/ReplicatedStorage/SharedModules/ComboManager.lua and GameModeManager.lua illustrate streak thresholds and game-mode sessions. No root license found. New ComboState is independent, not a port: monotonic injected timestamps, bounded streak and no engine calls.
- Packt and Old-Open-Source-Levels and RobloxGames have root MIT notices. This pass did not clear additional individual embedded content. No game assets or third-party code copied.
- Large historical archive README acknowledges old FilteringEnabled incompatibilities and forum dumps; no root license observed. Community resources is a discovery list, not a license for downstream code. No additional releases authorized by this pass.

No archive scripts executed, no new semantic place audit, no new intake mappings. See existing full audit and source registry for earlier coverage. New toolkit modules are independently authored.
