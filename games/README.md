# Independent Roblox games

This is the standalone game collection, separate from the asset and code libraries. Each game has its own place file, code, source provenance and security/verification record. Open only the specific game you want to examine. Do not treat the root as a game.

| Game | Category | Gameplay |
|---|---|---|
| Crossroads Arena | Adaptation of MIT historical Crossroads | Explore original primitive map geometry and score at rotating capture points |
| Dodge Stuff | Adaptation of MIT historical Dodge Stuff | Climb a bounded slope and dodge falling blocks |
| Astroland | Adaptation of MIT historical Astroland | Survive a bounded meteor shower |
| Zombie Murder | Adaptation of MIT historical Zombie Murder - Random Level Gen | Explore seeded historical tiles and survive chasing enemies |

These are independent adaptations, not identical original games: original executable scripts are excluded, and new server-only scripts replace selected gameplay. No original third-party remote assets, old admin grants, tools or external code loading are retained. The four generated .rbxlx files are committed; see [catalog.json](catalog.json) for exact paths and verification. Studio runtime verification is pending. The original source archives remain separate and are not automatically shipped. See [review notes](legacy-review.md).

Future full restorations should retain audited original code when rights and safety allow. An incomplete source review must not be presented as a clean original game. Models used by these games are also independently exported to assets/models/game-restorations.

## Preserved original binary place derivatives
[Preserved collection](preserved/README.md): Eagles Castle, Lost Thoughts Fortress and Pirates Heaven. This category retains original binary hierarchy, geometry and most properties, with documented media and script changes. All three actual Game.rbxl files are committed; see [preserved/catalog.json](preserved/catalog.json) for exact paths and verification. Not runtime tested.

## Direct files

| File | Review classification |
|---|---|
| [Crossroads Arena](legacy/crossroads-arena/Game.rbxlx) | Original map geometry, rewritten gameplay |
| [Dodge Stuff](legacy/dodge-stuff/Game.rbxlx) | Reconstructed game with rewritten gameplay |
| [Astroland](legacy/astroland/Game.rbxlx) | Reconstructed meteor survival gameplay |
| [Zombie Murder](legacy/zombie-murder/Game.rbxlx) | Original tile geometry, rewritten gameplay |
| [Eagles Castle](preserved/eagles-castle/Game.rbxl) | Preserved historical map, no source scripts |
| [Lost Thoughts Fortress](preserved/lost-thoughts-fortress/Game.rbxl) | Preserved map, one rewritten script |
| [Pirates Heaven](preserved/pirates-heaven/Game.rbxl) | Preserved map, one retained reviewed script |

All seven place files were verified in the committed Git tree. None have been opened or playtested in Studio. The three preserved places are historical environments, not necessarily complete gameplay experiences.

## Entire uploaded collection
[All 818 source place entries](intake/README.md) now have individual intake records and release status. Seven actual published derivatives are only the first subset; 811 entries remain unpublished. 38 entries have archive-level MIT license evidence, including the seven published derivatives. The other 780 have no confirmed blanket redistribution license.
