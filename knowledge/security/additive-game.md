# Additive Game — manual source review

Reviewed supplied roblox-additive-game-main.zip, SHA-256 06e92ddaa89916cc08a29dbabb64a198e023a04f59e7a428b2811bdc4c2fb815. No license file observed. No original source code imported here. Findings concern the reviewed snapshot, not a statement of malicious intent.

## High-priority issues

- src/ServerScriptService/PlayerDataManager.server.lua lines 33–47: failed GetAsync and a successful nil result share the same default-data branch. A transient read error can create a default profile and later overwrite existing state via SetAsync (lines 55–64). Treat failed reads as unavailable, block writes and retry with bounded backoff; preserve existing records and implement session ownership before production.
- Same file lines 192–194 passes client-supplied gameData from GameEnd.OnServerEvent directly to updatePlayerStats. Lines 74–100 use problemsAnswered, correctAnswers, finalScore and bestStreak to update persistent statistics, achievement checks and save. A client can influence trusted outcomes. Remove the client result payload path; maintain results in server memory and finalize exactly once using a server-side round state. Check finite bounded values, eligibility and award rules.
- GameManager.server.lua lines 158, 208, 323, 371: remote handlers for problems, answers, powerups and mode changes. Existing session checks are useful, but review action/mode allowlists, rate, payload type/size and replay behavior before production. Answer conversion alone is not a comprehensive schema validation.
- DataStore GetAsync is not an HTTP request; previous keyword flags are not proof of exfiltration. No numeric require or loadstring call matched in the 20 standalone Lua/Luau source files in this snapshot. That does not prove the binary game or all dependencies safe.

## Original reusable replacement
library/security/ResultSession.luau: server-only in-memory bounded score accumulator and single finalization; call record only after verifying gameplay on server. No remotes, data stores or client grants. No persistent session lock; persistence implementation remains separate. Studio/Luau execution pending.
