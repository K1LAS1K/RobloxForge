# Reference intake — initial audit

Three user-supplied ZIP snapshots were inspected by file inventory and README/license text. No place file was executed, no third-party code or asset was copied. Counts exclude directory entries.

| Snapshot | Observed contents | License evidence | Use |
|---|---|---|---|
| roblox-additive-game-main | 34 files, including 20 Lua/Luau scripts, Rojo project and one binary place | No license file found in supplied snapshot | Reference only; no code redistribution until explicit permission |
| RobloxGames-main | 5 binary .rbxl places, README and LICENSE | MIT, copyright (c) 2024 Dewan Mukto | Candidate for selective review; preserve license notices and verify asset rights separately |
| Biggest_Uncopylocked_Roblox_Games_Library-main | 778 files, including 775 direct .rbxl/.rbxlx place files; README claims 777 games | No repository-wide license file found; README warns of old dumps and infected scripts | Historical reference only; do not import or redistribute without per-item rights and security review |

## Design opportunities
- Additive game: game-mode configuration, rewards, combo, power-ups, audio/effects, UI and persistent progress. The snapshot includes separate shared managers, client controller and server managers. Useful as a reference for module boundaries, not a claim of code quality.
- RobloxGames: README describes Broken (PvP arena with rounds, map selection, shop, menu and NPCs), Demon Hunting Paradise, Bangla Battlegrounds (unfinished combat/abilities), Photon and Save Her. Binary internals have not been reviewed.
- Uncopylocked archive: useful for studying game loop diversity and legacy migration. The README warns most pre-mid-2018 games are broken and some files come from old forum dumps. Uncopylocked is not a blanket redistribution license.

## Intake gate
1. Record source URL, immutable revision or archive hash, author, license and exact file paths.
2. Verify rights to code, models, sound, textures and other assets separately. No license means reference-only, not MIT.
3. Inspect place files offline before opening or running them. Review external require(assetId), HTTP, dynamic code loading, inserted assets, suspicious scripts and obfuscation.
4. Extract small reusable systems, remove game-specific coupling, review server authority, write tests and keep required notices.
5. Record any import in THIRD_PARTY_NOTICES.md. Never upload full archives as a substitute for modular code.

## Source links
- https://github.com/awsdataarchitect/roblox-additive-game
- https://github.com/dwmk/RobloxGames
- https://github.com/KH0DIN/Biggest_Uncopylocked_Roblox_Games_Library

Links identify likely upstreams based on archive names; the supplied snapshots, not live upstream revisions, were inspected.
