# Build original examples into Roblox place files

Install a trusted Rojo 7.6.1 CLI from https://github.com/rojo-rbx/rojo/releases/tag/v7.6.1.

    python forge.py place --example control-arena --output ControlArena.rbxlx

Use --rojo PATH if the executable is not on PATH. The tool requires the selected CLI to report Rojo 7.6.1. It never downloads or installs tools, runs game scripts, or publishes an experience. It generates an allowlisted source project in a temporary directory, calls Rojo without a shell, checks the output's basic Roblox XML structure, and creates a new .rbxlx without overwriting existing files. Trust the executable you select; the version string alone is not authentication.

Open the resulting file in Roblox Studio for gameplay testing. The CI build job uses the official Linux x86_64 release ZIP, pinned to its published SHA-256 digest a9542a713036897fdbd0173e7a105ea409658333133c949025fcb6f1a7ca909d. It builds all seven original templates. A successful build is a serialization check, not evidence of playable multiplayer or Studio compatibility. Local Windows execution remains separate.

Supported examples: framework-starter, grid-world, crystal-expedition, control-arena, guard-escape, trade-plaza, checkpoint-rally. Arbitrary source ZIPs and third-party games are not accepted.

Verification update: Actions run [48700798638](https://github.com/K1LAS1K/RobloxForge/actions/runs/48700798638) successfully built all four original examples with Rojo 7.6.1. Studio gameplay remains unverified. For downloadable distributions see [Forge Dist](FORGE-DIST.md).

Version 4.1 adds `crystal-defense` as the eighth original example.

Version 4.6 adds `harvest-valley` as the ninth original example.
