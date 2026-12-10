# Crossroads — manual review of selected script-bearing models

Source: Old-Open-Source-Levels-master.zip, ROBLOX/Miscellaneous/Crossroads.rbxl, MIT Copyright (c) 2020 Roblox Corporation. Reviewed the first TeamBeacon Red and BattleArmorStand model scripts in the supplied XML. No evidence of external require, HTTP or dynamic code evaluation in these two scripts; this is a limited source review, not a malware guarantee.

## TeamBeacon
Uses a legacy BodyPosition/BodyVelocity assembly, Touched handlers on seven parts, a global heal cooldown, custom Color3Value team on a Humanoid and R6 limb assumptions. Opposing-team contact sets Health to zero. Periodically repositions parts and remakes joints. The code assumes character structure and uses misspelled nill checks. This is intended game behavior but unsuitable as a generic modern model: it changes player appearance/health and physics immediately on contact, and lacks explicit modern team/eligibility checks.
Reconstructed all seven Parts as a static model; omitted the Script and both body movers. Original replacement contract: select team membership server-side; use current Player.Team, validate character and distance, apply per-player cooldown, clamp healing to MaxHealth, and avoid automatic lethal effects in a generic utility.

## BattleArmorStand
Uses Touched, assumes Torso, checks MaxHealth > 100, sets MaxHealth to 200, removes stand from parent, and displays legacy Message instances. Comment promises healing but function only sets MaxHealth; do not preserve that inconsistency. Global debounce and unparenting are game-specific. Reconstructed three Parts, omitting Script. Original replacement should require server-owned pickup authorization, distance, claim-once state and explicit configurable health behavior, compatible with R6/R15. Do not expose a remote for arbitrary health grants.

## Billboard and Room
Billboard's Decal excluded to avoid an unverified remote asset; five structural parts retained. Room contains 13 primitive parts; reconstructed as anchored arena geometry.

## Local files
See assets/models/legacy-crossroads/ and provenance. No original executable code from these models is shipped. No Studio runtime tests performed. This is a selective semantic review and geometry extraction, not a full review of every script in Crossroads.
