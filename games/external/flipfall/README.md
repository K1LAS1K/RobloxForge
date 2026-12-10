# FLIPFALL — Gravity Flip Obby (reviewed source adaptation)
Original: [Soup / supdinals/flipfall-obby](https://github.com/supdinals/flipfall-obby/tree/23a4c63db3623c1d9d0bf8d4e804f03bea603bef), MIT, license included.
All six runtime scripts and the Rojo project are local. Open Game.rbxlx in Roblox Studio or run `rojo build default.project.json -o Flipfall.rbxl` from this directory. Course geometry is generated on Play. F or the on-screen button flips gravity. No external asset IDs. The contest grader, account metadata and original live place link are not runtime dependencies and are omitted.
## Review and changes
- Read all six source scripts. No numeric require, HTTP or loadstring found; requires point at local modules.
- Corrected invalid Model:GetMass and crate BasePart lookup; uses assembly mass, server-owned crates.
- Rate-limited flip requests and rejected payloads; constrained shared crate flips to gate vicinity; cleaned per-player state.
- Require ordered checkpoints, nearby checkpoint/finish/flip-pad contact and stage 8 before finish; guard stale respawn character; handle current players.
- Changed moving platform to traverse the gap along Z; removed deprecated Lighting Technology setting from Rojo config.
## Limits
This is a complete source-based game adaptation with the original course design, not a verified complete playthrough. Native humanoid inverted locomotion, moving platforms, shared crate interference and route gaps need isolated Studio tests. No claim of exploit-proof gameplay. Best time is session-only, not persistent. Rojo build and Studio runtime not executed. See manifest for original Git blobs and modified files.
