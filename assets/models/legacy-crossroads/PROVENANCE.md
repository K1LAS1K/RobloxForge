# Crossroads geometry extraction

Source archive: Old-Open-Source-Levels-master.zip, ROBLOX/Miscellaneous/Crossroads.rbxl (XML despite .rbxl extension), upstream RobloxLabs/Old-Open-Source-Levels. Source license MIT, copyright (c) 2020 Roblox Corporation. License included locally.

Selected the first matching source Model of each name with only Model and Part descendants. Reconstructed geometry from a narrow allowlist: part Size, CFrame translation/rotation, BrickColor, shape, transparency and collision. Set anchored true, assigned new references/names, translated positions relative to first part, rounded numerical values. No copied source scripts, other object classes, external asset references, packages, constraints, tags, terrain or metadata.

| Source model | Local file | Parts |
|---|---|---:|
| RuinRock | ruin-rock.rbxmx | 6 |
| Column | column.rbxmx | 9 |
| Ladder | ladder.rbxmx | 7 |
| SecretStair | secret-stair.rbxmx | 4 |
| Ramp Section | ramp-section.rbxmx | 5 |

These are geometry-only reconstructions, not full original games. Ground alignment, surface behavior, climb mechanics and Studio rendering/import have not been tested. Legacy BrickColor and shape serialization require Studio verification.

## Additional extraction
- Young Tree: young-tree.rbxmx, 2 parts; same geometry-only allowlist and license. Original origin translated to first part; anchoring and collisions standardized.
- Climb Ramp: climb-ramp.rbxmx, 5 parts; same geometry-only allowlist and license. Original origin translated to first part; anchoring and collisions standardized.
- SecretPassage: secret-passage.rbxmx, 3 parts; same geometry-only allowlist and license. Original origin translated to first part; anchoring and collisions standardized.
- Grill: grill.rbxmx, 7 parts; same geometry-only allowlist and license. Original origin translated to first part; anchoring and collisions standardized.
- SecretWall: secret-wall.rbxmx, 14 parts; same geometry-only allowlist and license. Original origin translated to first part; anchoring and collisions standardized.

## Script-bearing and external-content models reconstructed
- TeamBeacon Red: team-beacon-red.rbxmx, 7 parts; excluded Script, BodyPosition, BodyVelocity.
- BattleArmorStand: battle-armor-stand.rbxmx, 3 parts; excluded Script.
- Billboard: billboard-blank.rbxmx, 5 parts; excluded Decal.
- Room: arena-room.rbxmx, 13 parts; excluded no extra classes.
All models are static visual geometry, not the original gameplay. See knowledge/security/crossroads.md for the reviewed scripts and original replacement approach.
