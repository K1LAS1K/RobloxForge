# Offline game place research

Scope: 61 direct place files attempted, 60 parsed. No scripts executed. Read class counts and string Source properties from LZ4-compressed Roblox binary INST/PROP chunks or XML Item/Properties. Counts below are static observations, not proof of feature correctness, security or playability. Unsupported source encodings, malformed XML and indirect calls can be missed. Pattern counts refer to scripts containing at least one matching expression, not number of unique systems. Broad patterns can yield false positives. No code or assets redistributed.

## Old Open Source Levels
31 direct places; 30 parsed. MIT license, copyright 2020 Roblox Corporation; per-asset rights still require review. Astroland failed on invalid XML character reference. Selected higher-value leads:

| Place | Script instances | Nonempty readable source | Selected signals (matching scripts) |
|---|---:|---:|---|
| Builderman's Vacation Sim! Relax to Survive! | 248 | 248 | NPC 22, economy 70, inventory 28, legacy 208 |
| Martian Invasion | 256 | 255 | combat 16, NPC 47, economy 26 |
| ROBLOX Base Wars FPS | 57 | 57 | combat 16, UI 24 |
| ROBLOX Battle | 126 | 126 | combat 27, rounds 4, UI 23, inventory 5, external/dynamic/HTTP 2 |
| Ro-Quake DM17 - The Longest Yard | 75 | 71 | combat 7, rounds 1, UI 8, external/dynamic/HTTP 39 |
| Zombie Murder - Random Level Gen | 20 | 20 | combat 5, NPC 2, UI 1; generation not verified by scan |
| Sword Fight in the Dark | 42 | 41 | combat 1, economy 1 |
| Pinball Wizards | 32 | 24 | legacy 24 |

Other parsed files: Castle Warfare, Chaos Canyon, Elemental Lake, Emerald Forest, Four Towers Bridge Battle, Ninjas vs. Samurai Pagoda Battle, Roblox HQ 2.0, Wishing Castle, Building with Friends, Community Construction, Crossroads, Glass Houses, Happy Home in Robloxia, ROBLOX World Headquarters, Rocket Arena, Dodge Stuff, Haunted Mansion, Rocket Fight Advanced, Timmy and the Killbots, Eagles Castle, Lost Thoughts Fortress, Pirates Heaven.

Research priorities: round lifecycle, spawn/arena layouts, NPC waves, progression loops, physics minigames, team scoring. These are candidate topics; inspect actual functions and hierarchy before extracting a design.

## RobloxGames
Five of five parsed; supplied MIT license.

| File | Scripts/readable | Selected signals |
|---|---:|---|
| BanglaBattlegrounds_20240706_01.rbxl | 27/27 | combat 3, network 8, UI 7 |
| BrokenPVPgame_20240713_01.rbxl | 163/163 | combat 22, NPC 14, data 2, network 20, UI 21, external/dynamic/HTTP 6 |
| DemonHunting_20240717_04.rbxl | 121/121 | combat 37, data 5, UI 49, network 6, inventory 7 |
| Photon_2.rbxl | 13/13 | combat 1, UI 2 |
| SaveHer.rbxl | 4/4 | data 1, economy 1, UI 1 |

Prioritize Broken for multiplayer service decomposition and DemonHunting for combat/UI/inventory integration, after full code review.

## Additive game
build/additive-game.rbxl: 17 scripts, 17 nonempty readable sources; persistence 1, UI 1, network 3, inventory 1. No license file found in supplied archive; reference-only. Existing source tree has shared/client/server separation. Verify code and permission before any import.

## Packt examples
ObbyDemo: 9/9 scripts, persistence 2, economy 4. BattleRoyaleDemo: 20/20 scripts, combat 4, rounds 1, persistence 2, network 2, inventory 2. See [semantic notes](packt-examples.md).

## Biggest Uncopylocked Roblox Games Library
775 direct place files (517 .rbxl, 258 .rbxlx). README claims 777 games; nested ZIP not scanned. No repository-wide license found. Sampled 22 smallest-by-uncompressed-size places, one per top-level folder (not representative); 753 direct files remain. All 22 parsed. Sampled names:

| Folder | File basename | Scripts/readable | Selected signals |
|---|---|---:|---|
| 2006 | crasher - Sandy Place | 0/0 | none |
| 2007 | Roblox - Community Construction | 3/3 | economy 1 |
| 2008 | LuigiFan - Anything | 4/4 | external/dynamic/HTTP 1 |
| 2009 | RobloxEmptyBaseplate - Empty Baseplate | 0/0 | none |
| 2010 | MrNicNac - GUI Follows Part Example | 1/1 | legacy 1 |
| 2011 | Shedletsky - Timmy and the Killbots | 15/15 | economy 1 |
| 2012 | Shedletsky - Sword Fight in the Dark | 42/41 | combat 1 |
| 2013 | erik.cassel - Menger Sponges | 1/1 | legacy 1 |
| 2014 | UristMcSparks - Data Store Sample | 3/3 | persistence 3 |
| 2015 | UristMcSparks - Base for Lesson 4 | 0/0 | none |
| 2016 | TheNexusAvenger - Unvaton Sorty Tanning Facety | 11/11 | legacy 11 |
| 2017 | BADGRAPHIX Creations (BADGRAPHIX) - Courtyard of Memories | 4/4 | legacy 4 |
| 2018 | RUST_010 - the sunken place | 1/1 | legacy 1 |
| 2019 | Aurarus - Scape Classic | 169/161 | combat 48, NPC 36, economy 42 |
| 2020 | Khanovich - Simple Solar System Simulation | 1/1 | no selected signals |
| 2021 | Reignwolf - Menu Test | 7/7 | legacy 7 |
| 2022 | GamerOkami - Trenches at home | 7/6 | data 2, network 2 |
| 2023 | TheNexusAvenger - Two-Handed VR Backpack | 13/13 | inventory 3, external/dynamic/HTTP 1 |
| 2024 | ScalewreckTeam - Tenfold | 27/27 | rounds 1, data 3, network 1 |
| 2026 | Fennichor - Editable Mesh Stuff | 9/9 | legacy 2 |
| Unknown | (2009) zapper | 9/9 | combat 1 |
| Unreleased | Shedletsky - Zombie Murder - Random Level Gen | 20/20 | combat 5, NPC 2 |

## Follow-up
Prioritize high-value modern systems; deduplicate repeated historical files by hash; preserve per-game evidence, source paths and review depth. Scan remaining direct files in bounded batches. Review scripts individually before deriving reusable patterns. Replace legacy APIs only after checking current alternatives. External/dynamic/HTTP signals require inspection, not automatic malware labeling.
