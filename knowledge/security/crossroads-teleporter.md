# Crossroads teleporters — selected semantic review

Source: supplied MIT-licensed Old-Open-Source-Levels-master.zip, ROBLOX/Miscellaneous/Crossroads.rbxl. Inspected both exact Models named Teleporter and read all six Script/LocalScript Source values. Each contains SignScript, TouchScript and TeleportScript.

- SignScript (318 and 345 characters): sets a decal's Texture to a legacy Roblox thumbnail URL constructed from a place ID. This is a remote visual dependency, not evidence of arbitrary code execution.
- TouchScript (2145 and 2005 characters): detects a touched Humanoid and Torso, stores shared character state, moves/immobilizes the character with legacy BodyGyro and BodyVelocity, creates Fire, waits over 180 iterations, then hardcodes WalkSpeed to 16. It clones and enables a teleport LocalScript, with mutable shared state and waits. Concurrent characters, disconnects and errors can leave inconsistent state. No per-player explicit authorization or modern rig handling. These are historical gameplay behaviors, not a confirmed malware finding.
- TeleportScript (381 and 376 characters): uses the legacy Teleport/TeleportToSpawnByName path, with place and spawn values in cloned scripts. Replace with an explicit server-owned destination list and a deliberate validated interaction, current teleport API, failure handling and cancellation.

The first source model contains 24 Parts, 16 WedgeParts, 81 ManualWelds, 2 Scripts, 1 LocalScript, 2 Decals, 3 CylinderMeshes, 1 SpawnLocation, 2 StringValues and 1 IntValue. The second also contains 24 Parts, 16 WedgeParts, 81 ManualWelds and three scripts, with a slightly different metadata set.

## Local extraction
assets/models/legacy-crossroads/teleporter-frame.rbxmx contains 21 selected primitive parts from the first source model, excluding the three tall beam parts and all non-Part descendants. Position/size values rounded; nearly axis-aligned rotation matrices snapped to their axis-aligned equivalents. No source scripts, URLs, place IDs, joints, meshes or textures retained. This is an incomplete decorative frame, not a faithful whole model or working teleporter. In particular, roof elements may appear unsupported because the beam and wedge geometry is omitted. Studio import/rendering not tested.

## Safe alternative
library/gameplay/PortalRules.luau is original server-only validation for an in-world portal interaction. It does not perform a teleport. The caller obtains the player's actual current position and a server-owned portal definition, enforces rate limits, validates character state and applies movement on the server. Use current APIs from local docs for cross-place teleportation; do not let client input determine a destination.
